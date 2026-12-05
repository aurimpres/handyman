import { Controller } from "@hotwired/stimulus"

// Like/dislike voting for a public shared Q&A. One vote per visitor is enforced
// server-side (session); here we just reflect the new counts and lock the buttons.
export default class extends Controller {
  static values = { url: String }
  static targets = ["like", "dislike", "likeCount", "dislikeCount"]

  like() { this.vote("like") }
  dislike() { this.vote("dislike") }

  async vote(kind) {
    this.disable()
    try {
      const res = await fetch(this.urlValue, {
        method: "POST",
        headers: {
          "X-CSRF-Token": this.csrfToken,
          "Accept": "application/json",
          "Content-Type": "application/json"
        },
        body: JSON.stringify({ kind })
      })
      const data = await res.json()
      if (res.ok) {
        if (this.hasLikeCountTarget) this.likeCountTarget.textContent = data.likes
        if (this.hasDislikeCountTarget) this.dislikeCountTarget.textContent = data.dislikes
        if (data.hidden) this.element.classList.add("opacity-50")
      } else {
        this.enable() // let them retry on a soft error other than "already voted"
        if (data.error !== "Ai votat deja.") return
      }
    } catch {
      this.enable()
    }
  }

  disable() {
    if (this.hasLikeTarget) this.likeTarget.disabled = true
    if (this.hasDislikeTarget) this.dislikeTarget.disabled = true
  }

  enable() {
    if (this.hasLikeTarget) this.likeTarget.disabled = false
    if (this.hasDislikeTarget) this.dislikeTarget.disabled = false
  }

  get csrfToken() {
    return document.querySelector('meta[name="csrf-token"]')?.content ?? ""
  }
}
