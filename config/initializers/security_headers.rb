# Content-Security-Policy. All JS is vendored/importmap-pinned (served from self),
# the only external resources are Google Fonts; Active Storage images are
# same-origin. `unsafe_inline` is kept for the inline importmap script and the few
# inline style attributes. Buying credits POSTs to /checkouts, which then 302s to
# Stripe's hosted checkout — `form-action` governs that redirect target too, so
# checkout.stripe.com must be allowed or the browser silently blocks the hop.
Rails.application.configure do
  config.content_security_policy do |policy|
    policy.default_src     :self
    policy.script_src      :self, :unsafe_inline
    policy.style_src       :self, :unsafe_inline, "https://fonts.googleapis.com"
    policy.font_src        :self, "https://fonts.gstatic.com"
    policy.img_src         :self, :data, :blob
    policy.connect_src     :self
    policy.object_src      :none
    policy.base_uri        :self
    policy.frame_ancestors :self
    policy.form_action     :self, "https://checkout.stripe.com"
  end
end

# Headers not covered by Rails' defaults (which already set X-Frame-Options and
# X-Content-Type-Options).
Rails.application.config.action_dispatch.default_headers.merge!(
  "Referrer-Policy"    => "strict-origin-when-cross-origin",
  "Permissions-Policy" => "camera=(self), microphone=(), geolocation=()"
)
