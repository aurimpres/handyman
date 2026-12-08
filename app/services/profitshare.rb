require "net/http"
require "openssl"
require "uri"
require "erb"

# Thin client for the Profitshare (2Performant) affiliate API.
# Auth is HMAC-SHA1 over "METHOD + endpoint + '/?' + query_string + '/' + api_user + date"
# signed with the API key; see doc.profitshare.com/affiliates. For POST the signed
# query_string is empty (POST params are not part of the signature).
#
# Modeled on PartIdentifier: network calls time out fast and never raise into the
# host request — callers get nil and the page renders unchanged.
#
# Profitshare's product endpoint is a bulk feed (not keyword search), so we don't
# use it. Keyword monetization instead converts an advertiser SEARCH URL into a
# tracking link (default eMAG, the approved advertiser). `affiliate_link` converts
# any approved advertiser URL (used by admin convert-on-paste). Results are cached
# because each conversion otherwise mints a brand-new tracking id.
class Profitshare
  Error             = Class.new(StandardError)
  UnconfiguredError = Class.new(Error)
  ApiError          = Class.new(Error)

  API_URL = ENV.fetch("PROFITSHARE_API_URL", "http://api.profitshare.ro").freeze
  # %{q} is replaced with the URL-encoded query. eMAG by default; override per advertiser.
  SEARCH_URL_TEMPLATE = ENV.fetch("PROFITSHARE_SEARCH_URL_TEMPLATE", "https://www.emag.ro/search/%{q}").freeze

  def self.configured?
    ENV["PROFITSHARE_API_KEY"].present? && ENV["PROFITSHARE_API_USER"].present?
  end

  def initialize
    @api_user = ENV["PROFITSHARE_API_USER"]
    @api_key  = ENV["PROFITSHARE_API_KEY"]
    raise UnconfiguredError, "PROFITSHARE_API_KEY / PROFITSHARE_API_USER not configured" unless self.class.configured?
  end

  # Convert a normal advertiser product URL into a Profitshare tracking link.
  # Returns the tracking URL string, or nil on any failure. Cached per URL.
  def affiliate_link(url, name: nil)
    return nil if url.blank?
    return url if already_affiliate?(url)

    Rails.cache.fetch(["ps:link", url], expires_in: 30.days, skip_nil: true) do
      result = post("affiliate-links", { "url" => url, "name" => name.presence || "cumdreg" })
      extract_link(result)
    end
  rescue StandardError => e
    # Never let affiliate enrichment break the host flow (admin save, generation).
    Rails.logger.warn "Profitshare#affiliate_link failed: #{e.class}: #{e.message}"
    nil
  end

  # Affiliate tracking link to an advertiser's SEARCH results for `query`
  # (eMAG by default). The user lands on relevant products and picks one.
  def search_link(query)
    q = query.to_s.strip
    return nil if q.blank?

    affiliate_link(format(SEARCH_URL_TEMPLATE, q: ERB::Util.url_encode(q)), name: "cauta-#{q.parameterize}")
  end

  private

  def already_affiliate?(url)
    url.include?("profitshare.ro") || url.include?("psid=")
  end

  def request(endpoint, params, type)
    # GET: query string is the urldecoded form-encoding of the params, part of both
    # the URL and the signature (matches the reference client). POST: empty.
    query_string = (type == "GET" && params.any?) ? ps_query(params) : ""
    uri  = URI("#{API_URL}/#{endpoint}/?#{query_string.gsub(' ', '%20')}")
    date = Time.now.utc.strftime("%a, %d %b %Y %H:%M:%S GMT")

    signature_string = "#{type}#{endpoint}/?#{query_string}/#{@api_user}#{date}"
    auth = OpenSSL::HMAC.hexdigest("sha1", @api_key, signature_string)

    req = (type == "POST" ? Net::HTTP::Post : Net::HTTP::Get).new(uri)
    req["Date"]        = date
    req["X-PS-Client"] = @api_user
    req["X-PS-Accept"] = "json"
    req["X-PS-Auth"]   = auth
    req.set_form_data(params) if type == "POST"

    response = Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == "https",
                               open_timeout: 5, read_timeout: 8) do |http|
      http.request(req)
    end

    parse(response)
  rescue Net::OpenTimeout, Net::ReadTimeout, SocketError, Errno::ECONNREFUSED => e
    raise ApiError, "network error: #{e.class}"
  end

  def post(endpoint, params)
    request(endpoint, params, "POST")
  end

  def parse(response)
    body = JSON.parse(response.body.to_s)
    if body.is_a?(Hash) && (body["error"] || response.code.to_i >= 400)
      raise ApiError, (body.dig("error", "message").presence || "HTTP #{response.code}")
    end

    body.is_a?(Hash) ? body["result"] : body
  rescue JSON::ParserError
    raise ApiError, "invalid JSON (HTTP #{response.code})"
  end

  # PHP http_build_query + urldecode, so nested hashes become filters[name]=... and
  # the string matches what the API signs on its side.
  def ps_query(params)
    encoded = flatten_params(params).map do |k, v|
      "#{URI.encode_www_form_component(k)}=#{URI.encode_www_form_component(v)}"
    end.join("&")
    URI.decode_www_form_component(encoded)
  end

  def flatten_params(params, prefix = nil)
    params.flat_map do |key, value|
      composed = prefix ? "#{prefix}[#{key}]" : key.to_s
      value.is_a?(Hash) ? flatten_params(value, composed) : [[composed, value.to_s]]
    end
  end

  # affiliate-links returns [{ "ps_url" => "https://l.profitshare.ro/l/ID", "final_url" => ... }]
  def extract_link(result)
    entry = result.is_a?(Array) ? result.first : result
    return nil unless entry.is_a?(Hash)

    link = entry["ps_url"].presence || entry["final_url"].presence
    link&.start_with?("//") ? "https:#{link}" : link
  end
end
