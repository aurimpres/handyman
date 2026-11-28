import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input", "caption", "result", "spinner", "submit", "preview"]

  fileChanged() {
    const file = this.inputTarget.files[0]
    if (!file) return

    if (this.hasPreviewTarget) {
      this.previewTarget.src = URL.createObjectURL(file)
      this.previewTarget.classList.remove("hidden")
    }

    // Read into memory immediately — on iOS, the camera UI backgrounds the page
    // and can invalidate the FileList by the time submit fires.
    const reader = new FileReader()
    reader.onload = () => {
      this._blob = new Blob([reader.result], { type: file.type || "image/jpeg" })
      this._fileName = file.name || "photo.jpg"
    }
    reader.readAsArrayBuffer(file)
  }

  async submit(event) {
    event.preventDefault()

    const hasFile = this._blob || this.inputTarget.files[0]
    if (!hasFile) {
      this.showResult({ error: "Te rog selectează o fotografie." })
      return
    }

    this.setLoading(true)
    this.resultTarget.classList.add("hidden")

    const data = new FormData()
    if (this._blob) {
      data.append("image", this._blob, this._fileName)
    } else {
      data.append("image", this.inputTarget.files[0])
    }

    const caption = this.hasCaptionTarget ? this.captionTarget.value.trim() : ""
    if (caption) data.append("caption", caption)

    try {
      const response = await fetch("/identify", {
        method: "POST",
        headers: { "X-CSRF-Token": this.csrfToken },
        body: data
      })
      const result = await response.json()
      this.showResult(result)
    } catch {
      this.showResult({ error: "Eroare de rețea. Încearcă din nou." })
    } finally {
      this.setLoading(false)
    }
  }

  showResult(data) {
    const el = this.resultTarget
    el.classList.remove("hidden")

    if (data.error) {
      el.className = "mt-3 p-3 bg-red-50 rounded-xl border border-red-100"
      const btn = data.upgrade_url
        ? `<a href="${data.upgrade_url}" class="inline-block mt-2 text-xs font-medium text-blue-600 underline">${data.upgrade_url.includes('registration') ? 'Creează cont gratuit →' : 'Cumpără credite →'}</a>`
        : ""
      el.innerHTML = `<p class="text-red-600 text-sm font-medium">⚠ ${this.escapeHtml(data.error)}</p>${btn}`
      return
    }

    const isOk = data.status === "ok"
    el.className = `mt-3 p-3 rounded-xl border ${isOk ? "bg-blue-50 border-blue-100" : "bg-amber-50 border-amber-100"}`
    el.innerHTML = `
      <div class="flex gap-2 items-start">
        <span class="text-xl shrink-0">${isOk ? "🔧" : "📸"}</span>
        <p class="${isOk ? "text-blue-800" : "text-amber-800"} text-sm leading-relaxed">${this.formatMessage(data.message || "")}</p>
      </div>
    `
  }

  setLoading(loading) {
    if (this.hasSpinnerTarget) this.spinnerTarget.classList.toggle("hidden", !loading)
    if (this.hasSubmitTarget) this.submitTarget.disabled = loading
  }

  formatMessage(str) {
    return this.escapeHtml(str)
      .replace(/\*(.*?)\*/g, "<strong>$1</strong>")
      .replace(/_(.*?)_/g, "<em>$1</em>")
      .replace(/\n/g, "<br>")
  }

  escapeHtml(str) {
    return str
      .replace(/&/g, "&amp;")
      .replace(/</g, "&lt;")
      .replace(/>/g, "&gt;")
      .replace(/"/g, "&quot;")
  }

  get csrfToken() {
    return document.querySelector('meta[name="csrf-token"]')?.content ?? ""
  }
}
