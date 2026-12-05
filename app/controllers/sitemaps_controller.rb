class SitemapsController < ApplicationController
  # Public XML sitemap listing the static pages and every guide, so search
  # engines and AI crawlers can discover all guides without wasting crawl budget
  # on per-user repair sessions (which are Disallowed in robots.txt).
  def index
    @base   = "https://#{Current::PRODUCTION_HOSTS.first}"
    @guides = Guide.order(updated_at: :desc)
    @specialists = SpecialistProfile.approved.order(updated_at: :desc)
    @static_paths = [
      root_path,
      catalog_path,
      how_to_path,
      pricing_path,
      shared_questions_path,
      specialists_path,
      *Guide.categories.keys.map { |cat| catalog_path(category: cat) }
    ]

    expires_in 6.hours, public: true
    fresh_when(last_modified: @guides.maximum(:updated_at), public: true)
  end
end
