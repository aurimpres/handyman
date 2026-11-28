class Checkout < ApplicationRecord
  belongs_to :user

  CREDIT_PACKS = {
    "starter"  => { name: "Starter",  credits: 10, amount: 900,  label: "10 analize" },
    "standard" => { name: "Standard", credits: 25, amount: 1900, label: "25 analize" },
    "pro"      => { name: "Pro",      credits: 60, amount: 3900, label: "60 analize" }
  }.freeze

  def self.fulfill!(stripe_session_id:, user_id:, credits:)
    transaction do
      checkout = find_or_initialize_by(stripe_session_id: stripe_session_id)
      return if checkout.fulfilled?

      checkout.assign_attributes(user_id: user_id, credits: credits)
      checkout.save!
      checkout.user.increment!(:credits, credits)
      checkout.update!(fulfilled: true)
    end
  end
end
