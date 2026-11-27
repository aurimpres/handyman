import "@hotwired/turbo-rails"
import "controllers"

// Register service worker for PWA
if ("serviceWorker" in navigator) {
  navigator.serviceWorker.register("/service-worker.js", { scope: "/" })
    .catch((err) => console.warn("SW registration failed:", err))
}
