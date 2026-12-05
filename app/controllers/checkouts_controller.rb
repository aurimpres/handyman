class CheckoutsController < ApplicationController
  before_action :require_authentication, :require_email_verified

  def new
    @packs = Checkout::CREDIT_PACKS
  end

  def create
    pack_key = params[:pack]
    pack = Checkout::CREDIT_PACKS[pack_key]
    return redirect_to new_checkout_path, alert: "Pachet invalid." unless pack

    stripe_session = Stripe::Checkout::Session.create(
      mode: "payment",
      customer_email: current_user.email_address,
      line_items: [{
        price_data: {
          currency: "ron",
          product_data: { name: "Cum Dreg — #{pack[:name]} (#{pack[:label]})", tax_code: "txcd_10000000" },
          unit_amount: pack[:amount]
        },
        quantity: 1
      }],
      success_url: "#{success_checkouts_url(pack: pack_key)}&session_id={CHECKOUT_SESSION_ID}",
      cancel_url: new_checkout_url,
      metadata: { user_id: current_user.id, pack: pack_key, credits: pack[:credits] }
    )

    redirect_to stripe_session.url, allow_other_host: true
  rescue Stripe::StripeError => e
    redirect_to new_checkout_path, alert: "Eroare Stripe: #{e.message}"
  end

  def success
    stripe_session = Stripe::Checkout::Session.retrieve(params[:session_id])

    if stripe_session.payment_status == "paid"
      pack = Checkout::CREDIT_PACKS[stripe_session.metadata["pack"]]
      if pack
        Checkout.fulfill!(
          stripe_session_id: stripe_session.id,
          user_id: current_user.id,
          credits: pack[:credits]
        )
        @credits_added = pack[:credits]
      end
    end
  rescue Stripe::StripeError => e
    Rails.logger.error "Stripe success error: #{e.message}"
    redirect_to root_path, alert: "Eroare la verificarea plății. Contactează suportul."
  end
end
