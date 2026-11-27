import { Controller } from "@hotwired/stimulus"

// Auto-dismiss flash messages after 4 seconds
export default class extends Controller {
  connect() {
    this.timeout = setTimeout(() => this.element.remove(), 4000)
  }
  disconnect() {
    clearTimeout(this.timeout)
  }
}
