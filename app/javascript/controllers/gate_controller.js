import { Controller } from "@hotwired/stimulus"

// Two-step safety gate for high-risk (electric) steps. The confirm button stays
// disabled until every acknowledgement checkbox is ticked, so the user can't
// advance past a life-threatening step with a single reflex tap.
export default class extends Controller {
  static targets = ["check", "submit"]

  connect() {
    this.refresh()
  }

  refresh() {
    const allChecked = this.checkTargets.every((c) => c.checked)
    this.submitTarget.disabled = !allChecked
    this.submitTarget.classList.toggle("opacity-40", !allChecked)
    this.submitTarget.classList.toggle("cursor-not-allowed", !allChecked)
  }
}
