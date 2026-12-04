class Current < ActiveSupport::CurrentAttributes
  attribute :auth_session
  attribute :host
  delegate :user, to: :auth_session, allow_nil: true

  PRODUCTION_HOSTS = %w[cumdreg.ro www.cumdreg.ro].freeze

  # cumdreg.ro = production; handyman.aurim-dev.space = staging.
  def self.production_host?
    PRODUCTION_HOSTS.include?(host)
  end
end
