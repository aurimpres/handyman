import { Controller } from "@hotwired/stimulus"

// "Cheamă acum" button: records the click server-side (call tracking) and then,
// on mobile, dials the number (tel:); on desktop — where tel: does nothing — it
// reveals the number in place so the visitor can call it. Keeping the number out
// of the initial HTML also reduces scraping.
export default class extends Controller {
  static values = { url: String }

  async call(event) {
    event.preventDefault()
    try {
      const res = await fetch(this.urlValue, {
        method: "POST",
        headers: { "X-CSRF-Token": this.csrfToken, "Accept": "application/json" }
      })
      if (!res.ok) return
      const data = await res.json().catch(() => ({}))
      if (!data.phone) return

      if (this.isMobile) {
        window.location.href = `tel:${data.phone}`
      } else {
        this.reveal(data.phone)
      }
    } catch {
      // network hiccup — user can retry
    }
  }

  reveal(phone) {
    this.element.textContent = `📞 ${phone}`
    this.element.disabled = true
    this.element.classList.add("cursor-default")
    this.element.setAttribute("aria-live", "polite")
  }

  get isMobile() {
    return window.matchMedia("(hover: none) and (pointer: coarse)").matches ||
      /Android|iPhone|iPad|iPod|Mobile|Opera Mini|IEMobile/i.test(navigator.userAgent)
  }

  get csrfToken() {
    return document.querySelector('meta[name="csrf-token"]')?.content ?? ""
  }
}
