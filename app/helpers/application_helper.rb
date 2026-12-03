module ApplicationHelper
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

  # Renders 5 stars filled up to the rounded rating value.
  def rating_stars(value, size: "text-sm")
    filled = value.to_f.round
    stars = (1..5).map do |i|
      on = i <= filled
      content_tag(:span, on ? "★" : "☆", class: on ? "text-amber-400" : "text-slate-300")
    end
    content_tag(:span, safe_join(stars), class: "#{size} leading-none")
  end
end
