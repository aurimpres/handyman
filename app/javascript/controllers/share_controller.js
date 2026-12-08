import { Controller } from "@hotwired/stimulus"

// Share a fișă via the native share sheet (which includes WhatsApp, email, etc.
// on mobile). Falls back to copying the text to the clipboard on desktop /
// unsupported browsers.
export default class extends Controller {
  static values = { text: String, title: String }

  async share(event) {
    event.preventDefault()
    const text = this.textValue

    if (navigator.share) {
      try {
        await navigator.share({ title: this.titleValue || "Cerere de lucrare", text })
      } catch {
        // user dismissed the sheet — nothing to do
      }
      return
    }

    try {
      await navigator.clipboard.writeText(text)
      alert("Fișa a fost copiată. O poți lipi oriunde (WhatsApp, email).")
    } catch {
      alert(text)
    }
  }
}
