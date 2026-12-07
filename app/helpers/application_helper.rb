module ApplicationHelper
  # Site-wide notice shown when the SITE_NOTICE env var is set (its value is the
  # message). Blank/unset = nothing. The site stays fully usable either way.
  def site_notice
    ENV["SITE_NOTICE"].presence
  end

  def btn_style(color)
    "background:#{color};color:#fff;border:0;padding:3px 7px;border-radius:4px;cursor:pointer;font-size:10px;font-family:monospace;"
  end

  # Which bottom-nav section the current page belongs to.
  def current_section
    case controller_name
    when "guides"
      action_name == "index" ? :home : :ghiduri
    when "sessions", "registrations", "passwords", "email_verifications",
         "password_resets", "checkouts"
      :cont
    end
  end

  # Compact helpfulness badge: "👍 85% · 20" once a guide has enough feedback to
  # be meaningful. Below the threshold we show nothing rather than a discouraging
  # "Fără feedback" / "0% · 1" placeholder. `light` tints it for dark backgrounds.
  def helpful_badge(guide, light: false)
    return unless guide.feedback_displayable?

    tone = light ? "text-white/80" : "text-slate-500"
    content_tag(:span, class: "inline-flex items-center gap-1 text-xs font-semibold #{tone}") do
      "👍 #{guide.helpful_percentage}% · #{guide.reviews_count}"
    end
  end
end
