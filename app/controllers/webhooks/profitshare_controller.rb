module Webhooks
  # Profitshare server-to-server conversion postback. Profitshare calls this URL
  # on each conversion. Postbacks are unsigned, so we gate on a secret token in the
  # query string (PROFITSHARE_POSTBACK_TOKEN). Accepts GET or POST; always 200s fast
  # and is idempotent on (network, external_id) since postbacks can repeat.
  class ProfitshareController < ApplicationController
    skip_before_action :verify_authenticity_token

    def create
      return head(:unauthorized) unless valid_token?

      external_id = param(:commission_id, :transaction_id, :id).presence
      return head(:ok) if external_id.blank? # nothing to key on; ack so profitshare stops retrying

      conversion = AffiliateConversion.find_or_initialize_by(network: "profitshare", external_id: external_id)
      conversion.order_id          = param(:order_id)
      conversion.commission_amount = param(:commission, :amount, :commission_amount)
      conversion.currency          = param(:currency).presence || "RON"
      conversion.status            = param(:status)
      conversion.advertiser        = param(:advertiser, :advertiser_name)
      conversion.converted_at    ||= Time.current
      conversion.raw               = request.query_parameters.merge(request.request_parameters)
      conversion.save!

      head :ok
    rescue ActiveRecord::RecordInvalid => e
      Rails.logger.warn "Profitshare postback save failed: #{e.message}"
      head :ok
    end

    private

    def valid_token?
      token = ENV["PROFITSHARE_POSTBACK_TOKEN"]
      token.present? && ActiveSupport::SecurityUtils.secure_compare(params[:token].to_s, token)
    end

    # First present value among the given param keys.
    def param(*keys)
      keys.filter_map { |k| params[k].presence }.first
    end
  end
end
