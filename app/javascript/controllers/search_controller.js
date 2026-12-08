import { Controller } from "@hotwired/stimulus"

// Unified landing search: a text question and/or a photo go to /search,
// which returns an AI answer (always) and, when confident, a matching guide.
export default class extends Controller {
  static targets = ["query", "file", "preview", "result", "spinner", "submit", "consent", "consentCheck"]
  static values = { consented: Boolean }

  fileChanged() {
    const file = this.fileTarget.files[0]
    if (!file) return

    if (this.hasPreviewTarget) {
      this.previewTarget.src = URL.createObjectURL(file)
      this.previewTarget.classList.remove("hidden")
    }

    // Read into memory now — on iOS the camera UI can invalidate the FileList
    // by the time submit fires.
    const reader = new FileReader()
    reader.onload = () => {
      this._blob = new Blob([reader.result], { type: file.type || "image/jpeg" })
      this._fileName = file.name || "photo.jpg"
    }
    reader.readAsArrayBuffer(file)
  }

  useSuggestion(event) {
    event.preventDefault()
    this.queryTarget.value = event.currentTarget.dataset.query || event.currentTarget.textContent.trim()
    this.submit(event)
  }

  async submit(event) {
    event.preventDefault()

    const query = this.queryTarget.value.trim()
    const hasFile = this._blob || (this.hasFileTarget && this.fileTarget.files[0])
    if (!query && !hasFile) {
      this.showError("Scrie o întrebare sau adaugă o fotografie.")
      return
    }

    // Require AI consent on first use.
    if (!this.consentedValue) {
      if (this.hasConsentTarget) this.consentTarget.classList.remove("hidden")
      return
    }

    await this.performSearch(query, hasFile)
  }

  async giveConsent(event) {
    event.preventDefault()
    if (this.hasConsentCheckTarget && !this.consentCheckTarget.checked) return

    try {
      await fetch("/ai_consent", {
        method: "POST",
        headers: { "X-CSRF-Token": this.csrfToken, "Accept": "application/json" }
      })
    } catch { /* non-blocking: cookie best-effort */ }

    this.consentedValue = true
    if (this.hasConsentTarget) this.consentTarget.classList.add("hidden")

    const query = this.queryTarget.value.trim()
    const hasFile = this._blob || (this.hasFileTarget && this.fileTarget.files[0])
    if (query || hasFile) await this.performSearch(query, hasFile)
  }

  async performSearch(query, hasFile) {
    this.setLoading(true)
    this.resultTarget.classList.add("hidden")

    const data = new FormData()
    if (query) data.append("query", query)
    if (this._blob) {
      data.append("image", this._blob, this._fileName)
    } else if (hasFile) {
      data.append("image", this.fileTarget.files[0])
    }

    try {
      const response = await fetch("/search", {
        method: "POST",
        headers: { "X-CSRF-Token": this.csrfToken },
        body: data
      })

      if (response.status === 402) {
        const url = response.headers.get("X-Upgrade-Url")
        const body = await response.json().catch(() => ({}))
        this.showError(body.error || "Ai nevoie de credite.", body.upgrade_url || url)
        return
      }

      const result = await response.json()
      if (result.error) {
        this.showError(result.error, result.upgrade_url)
      } else {
        this.showResult(result)
      }
    } catch {
      this.showError("Eroare de rețea. Încearcă din nou.")
    } finally {
      this.setLoading(false)
    }
  }

  showResult(data) {
    const isOk = data.status === "ok"
    const answer = data.message
      ? `
      <div class="p-3 rounded-xl border ${isOk ? "bg-white border-slate-200" : "bg-amber-50 border-amber-100"}">
        <div class="flex gap-2 items-start">
          <span class="text-xl shrink-0">${isOk ? "🔧" : "💬"}</span>
          <p class="${isOk ? "text-slate-800" : "text-amber-900"} text-sm leading-relaxed">${this.formatMessage(data.message)}</p>
        </div>
      </div>`
      : ""

    const guide = data.guide ? this.guideCard(data.guide) : ""

    const saved = data.saved
      ? `<p class="text-xs text-slate-400 text-center">💾 Salvat în <a href="/intrebarile-mele" class="underline">întrebările tale</a></p>`
      : ""

    // Conversion CTA: hand the problem to a verified specialist, carrying the
    // typed problem so the send-form can prefill it.
    const problem = encodeURIComponent(((this.hasQueryTarget && this.queryTarget.value) || "").trim())
    const specialistCta = data.message
      ? `<a href="/specialisti${problem ? `?problem=${problem}` : ""}" class="block p-3 rounded-xl border border-amber-200 bg-amber-50 hover:bg-amber-100 transition-colors text-sm text-amber-900">
          🔧 Pare prea complicat? <span class="font-semibold underline">Trimite problema unui specialist din zona ta →</span>
        </a>`
      : ""

    const el = this.resultTarget
    el.className = "mt-3 space-y-3"
    el.classList.remove("hidden")
    el.innerHTML = answer + guide + specialistCta + saved
  }

  guideCard(g) {
    const meta = [
      g.estimated_time ? `⏱ ${g.estimated_time} min` : "",
      g.difficulty ? `📊 ${this.escapeHtml(g.difficulty)}` : "",
      g.steps_count ? `🔢 ${g.steps_count} pași` : ""
    ].filter(Boolean).join(" · ")

    return `
      <a href="${g.url}" class="block p-3 rounded-xl border border-amber-200 bg-amber-50 hover:bg-amber-100 transition-colors">
        <p class="text-xs font-semibold text-amber-700 mb-1">🔧 Avem un ghid pentru asta</p>
        <p class="font-bold text-slate-900 leading-snug">${this.escapeHtml(g.title)}</p>
        <p class="text-xs text-slate-500 font-medium mt-1">${meta}</p>
      </a>`
  }

  showError(message, upgradeUrl) {
    const el = this.resultTarget
    el.className = "mt-3"
    el.classList.remove("hidden")
    const btn = upgradeUrl
      ? `<a href="${upgradeUrl}" class="inline-block mt-2 text-xs font-medium text-blue-600 underline">${upgradeUrl.includes("registration") ? "Creează cont gratuit →" : "Cumpără credite →"}</a>`
      : ""
    el.innerHTML = `<div class="p-3 bg-red-50 rounded-xl border border-red-100"><p class="text-red-600 text-sm font-medium">⚠ ${this.escapeHtml(message)}</p>${btn}</div>`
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
    return String(str)
      .replace(/&/g, "&amp;")
      .replace(/</g, "&lt;")
      .replace(/>/g, "&gt;")
      .replace(/"/g, "&quot;")
  }

  get csrfToken() {
    return document.querySelector('meta[name="csrf-token"]')?.content ?? ""
  }
}
