import { Controller } from "@hotwired/stimulus"

// Adds and removes nested rows (e.g. guide steps) in a form.
// New rows come from a <template>; removing a persisted row flags it for
// deletion via its hidden _destroy field instead of dropping it from the DOM.
export default class extends Controller {
  static targets = ["list", "template"]

  add(event) {
    event.preventDefault()
    const html = this.templateTarget.innerHTML.replaceAll("NEW_RECORD", new Date().getTime().toString())
    this.listTarget.insertAdjacentHTML("beforeend", html)
  }

  remove(event) {
    event.preventDefault()
    const row = event.target.closest("[data-nested-form-target='row']")
    if (!row) return

    if (row.dataset.persisted === "true") {
      row.querySelector("input[name*='[_destroy]']").value = "1"
      row.hidden = true
    } else {
      row.remove()
    }
  }
}
