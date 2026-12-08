module JobRequestsHelper
  # Normalize a (mostly Romanian) phone number to the digits-only international
  # form that wa.me expects: "0765 241 900" → "40765241900", "+40765241900" →
  # "40765241900". Leaves already-prefixed numbers alone; returns "" if empty.
  def wa_phone(phone)
    digits = phone.to_s.gsub(/\D/, "")
    return "" if digits.blank?

    digits = "40#{digits[1..]}" if digits.start_with?("0")
    digits
  end

  # Compact, plain-text fișă summary for WhatsApp prefill / native share.
  def fisa_share_text(job_request)
    lines = ["🔧 #{job_request.titlu_scurt.presence || job_request.problem_text.truncate(60)}"]

    meta = ["Risc: #{job_request.nivel_risc}"]
    meta << "~#{job_request.timp_estimat_minute} min" if job_request.timp_estimat_minute.to_i.positive?
    meta << job_request.category if job_request.category.present?
    lines << meta.join(" · ")

    lines << "\n#{job_request.rezumat_tehnic}" if job_request.rezumat_tehnic.present?
    lines << "Piese: #{job_request.piese_probabile.join(", ")}" if job_request.piese_probabile.any?
    lines << "\nClient: #{job_request.contact_name.presence || "—"} · #{job_request.contact_phone}"
    lines << "\n— fișă Cum Dreg"

    lines.join("\n")
  end
end
