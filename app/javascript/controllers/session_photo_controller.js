import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input"]

  fileChanged() {
    const file = this.inputTarget.files[0]
    if (!file) return

    const reader = new FileReader()
    reader.onload = () => {
      this._blob = new Blob([reader.result], { type: file.type || "image/jpeg" })
      this._fileName = file.name || "photo.jpg"
      this.upload()
    }
    reader.readAsArrayBuffer(file)
  }

  async upload() {
    const data = new FormData()
    data.append("image", this._blob, this._fileName)

    const uploadUrl = this.element.action
    const sessionUrl = uploadUrl.replace("/upload_photo", "")

    try {
      await fetch(uploadUrl, {
        method: "POST",
        headers: { "X-CSRF-Token": this.csrfToken },
        body: data
      })
      Turbo.visit(sessionUrl, { action: "replace" })
    } catch {
      Turbo.visit(sessionUrl, { action: "replace" })
    }
  }

  get csrfToken() {
    return document.querySelector('meta[name="csrf-token"]')?.content ?? ""
  }
}
