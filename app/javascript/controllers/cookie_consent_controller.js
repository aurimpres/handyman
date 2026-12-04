import { Controller } from "@hotwired/stimulus"

// Essential-only cookie notice. Stores the choice in a functional cookie.
export default class extends Controller {
  accept() { this.save("all") }
  reject() { this.save("essential") }

  save(value) {
    document.cookie = `cookie_consent=${value}; path=/; max-age=${60 * 60 * 24 * 365}; samesite=lax`
    this.element.remove()
  }
}
