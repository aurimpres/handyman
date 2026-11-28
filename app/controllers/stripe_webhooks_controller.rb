class StripeWebhooksController < ApplicationController
  skip_before_action :verify_authenticity_token

  def create
    payload = request.body.read
    sig_header = request.env["HTTP_STRIPE_SIGNATURE"]

    event = Stripe::Webhook.construct_event(
      payload, sig_header, ENV["STRIPE_WEBHOOK_SECRET"]
    )

    if event.type == "checkout.session.completed"
      session = event.data.object
      pack = Checkout::CREDIT_PACKS[session.metadata["pack"]]
      if pack
        Checkout.fulfill!(
          stripe_session_id: session.id,
          user_id: session.metadata["user_id"].to_i,
          credits: pack[:credits]
        )
      end
    end

    head :ok
  rescue Stripe::SignatureVerificationError
    head :bad_request
  rescue JSON::ParserError
    head :bad_request
  end
end
