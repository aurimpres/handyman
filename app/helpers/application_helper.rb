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

  # Compact helpfulness badge: "👍 85% · 20" when there's feedback, else a muted
  # placeholder. `light` tints it for dark backgrounds (hero/footer).
  def helpful_badge(guide, light: false)
    if guide.reviews_count.to_i.positive?
      tone = light ? "text-white/80" : "text-slate-500"
      content_tag(:span, class: "inline-flex items-center gap-1 text-xs font-semibold #{tone}") do
        "👍 #{guide.helpful_percentage}% · #{guide.reviews_count}"
      end
    else
      tone = light ? "text-white/50" : "text-slate-300"
      content_tag(:span, "Fără feedback", class: "text-[11px] font-medium #{tone}")
    end
  end
end
