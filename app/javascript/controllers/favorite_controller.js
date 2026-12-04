import { Controller } from "@hotwired/stimulus"

// Toggles a guide favorite for the current user (logged-in).
export default class extends Controller {
  static values = { url: String, faved: Boolean }
  static targets = ["label"]

  async toggle() {
    const method = this.favedValue ? "DELETE" : "POST"
    try {
      const res = await fetch(this.urlValue, {
        method,
        headers: { "X-CSRF-Token": this.csrfToken, "Accept": "application/json" }
      })
      const data = await res.json()
      this.favedValue = data.favorited
      this.element.classList.toggle("fav-btn--on", data.favorited)
      if (this.hasLabelTarget) this.labelTarget.textContent = data.favorited ? "Salvat" : "Salvează"
    } catch { /* ignore */ }
  }

  get csrfToken() {
    return document.querySelector('meta[name="csrf-token"]')?.content ?? ""
  }
}
