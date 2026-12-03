require "net/http"

class PartIdentifier
  Error             = Class.new(StandardError)
  UnconfiguredError = Class.new(Error)
  ApiError          = Class.new(Error)

  def self.configured?
    ENV["WHATSAPP_AI_API_KEY"].present?
  end

  def initialize
    @api_key  = ENV["WHATSAPP_AI_API_KEY"]
    @base_url = ENV.fetch("WHATSAPP_AI_API_URL", "https://bot.aurim-dev.space")
    raise UnconfiguredError, "WHATSAPP_AI_API_KEY not configured" if @api_key.blank?
  end

  # Returns { "status" => "ok"|"unclear", "message" => "..." }
  def identify(image_file, caption: nil)
    t0       = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    boundary = "RailsBoundary#{SecureRandom.hex(16)}"
    body     = build_body(image_file, caption, boundary)
    uri      = URI("#{@base_url}/api/identify")

    http_response = Net::HTTP.start(uri.host, uri.port,
                                    use_ssl: uri.scheme == "https",
                                    read_timeout: 30, open_timeout: 10) do |http|
      req = Net::HTTP::Post.new(uri.request_uri)
      req["x-api-key"]    = @api_key
      req["Content-Type"] = "multipart/form-data; boundary=#{boundary}"
      req.body = body
      http.request(req)
    end

    ms = ((Process.clock_gettime(Process::CLOCK_MONOTONIC) - t0) * 1000).round
    log_call(ms: ms, status_code: http_response.code.to_i)

    case http_response.code.to_i
    when 200
      JSON.parse(http_response.body)
    when 400
      raise ApiError, "Imaginea lipsește din request"
    when 403
      raise ApiError, "API key invalid sau lipsă"
    else
      raise ApiError, "Eroare API (#{http_response.code})"
    end
  rescue JSON::ParserError
    raise ApiError, "Răspuns invalid de la serviciul de identificare"
  end

  # Returns { "status" => "ok"|"unclear", "message" => "..." }
  def ask_text(text)
    t0  = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    uri = URI("#{@base_url}/api/ask")

    http_response = Net::HTTP.start(uri.host, uri.port,
                                    use_ssl: uri.scheme == "https",
                                    read_timeout: 30, open_timeout: 10) do |http|
      req = Net::HTTP::Post.new(uri.request_uri)
      req["x-api-key"]    = @api_key
      req["Content-Type"] = "application/json"
      req.body = JSON.generate(text: text.to_s)
      http.request(req)
    end

    ms = ((Process.clock_gettime(Process::CLOCK_MONOTONIC) - t0) * 1000).round
    log_call(ms: ms, status_code: http_response.code.to_i, call_type: "ask")

    case http_response.code.to_i
    when 200
      JSON.parse(http_response.body)
    when 400
      raise ApiError, "Întrebarea lipsește din request"
    when 403
      raise ApiError, "API key invalid sau lipsă"
    else
      raise ApiError, "Eroare API (#{http_response.code})"
    end
  rescue JSON::ParserError
    raise ApiError, "Răspuns invalid de la serviciul AI"
  end

  private

  def build_body(image_file, caption, boundary)
    fname = File.basename(image_file.original_filename.to_s.presence || "photo.jpg")
    ctype = image_file.content_type.presence || "image/jpeg"
    data  = image_file.read

    body = "".b
    body << "--#{boundary}\r\n".b
    body << "Content-Disposition: form-data; name=\"image\"; filename=\"#{fname}\"\r\n".b
    body << "Content-Type: #{ctype}\r\n\r\n".b
    body << data.b
    body << "\r\n".b

    if caption.present?
      body << "--#{boundary}\r\n".b
      body << "Content-Disposition: form-data; name=\"caption\"\r\n\r\n".b
      body << caption.to_s.b
      body << "\r\n".b
    end

    body << "--#{boundary}--\r\n".b
    body
  end

  def log_call(ms:, status_code:, call_type: "identify")
    AiCall.create!(
      model:                "whatsapp-ai",
      call_type:            call_type,
      duration_ms:          ms,
      input_tokens:         0,
      output_tokens:        0,
      estimated_cost_cents: 0,
      response:             { "status_code" => status_code }
    )
  rescue => e
    Rails.logger.warn "PartIdentifier: AiCall logging failed: #{e.message}"
  end
end
