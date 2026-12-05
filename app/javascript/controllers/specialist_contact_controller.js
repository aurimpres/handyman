import { Controller } from "@hotwired/stimulus"

// "Cheamă acum" button: records the click server-side (call tracking) and only
// then reveals + dials the number. Keeping the number out of the initial HTML
// also reduces scraping.
export default class extends Controller {
  static values = { url: String }

  async call(event) {
    event.preventDefault()
    try {
      const res = await fetch(this.urlValue, {
        method: "POST",
        headers: { "X-CSRF-Token": this.csrfToken, "Accept": "application/json" }
      })
      if (res.ok) {
        const data = await res.json().catch(() => ({}))
        if (data.phone) window.location.href = `tel:${data.phone}`
      }
    } catch {
      // network hiccup — nothing to reveal, user can retry
    }
  }

  get csrfToken() {
    return document.querySelector('meta[name="csrf-token"]')?.content ?? ""
  }
}
