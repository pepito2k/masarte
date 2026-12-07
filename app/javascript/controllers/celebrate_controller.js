import { Controller } from "@hotwired/stimulus"

// Festejo con papelitos la primera vez que se ve el oro del día.
export default class extends Controller {
  static values = { key: String }

  connect() {
    const storageKey = `masarte:festejo:${this.keyValue}`
    if (localStorage.getItem(storageKey)) return
    localStorage.setItem(storageKey, "1")
    if (window.matchMedia("(prefers-reduced-motion: reduce)").matches) return
    this.burst()
  }

  burst() {
    const colors = ["#C9561A", "#E0782E", "#F2A14A", "#5D7434", "#4E2512", "#F4D35E"]
    const layer = document.createElement("div")
    layer.className = "confetti"
    layer.setAttribute("aria-hidden", "true")
    for (let i = 0; i < 90; i++) {
      const piece = document.createElement("span")
      piece.style.left = `${Math.random() * 100}%`
      piece.style.background = colors[i % colors.length]
      piece.style.animationDelay = `${Math.random() * 0.6}s`
      piece.style.animationDuration = `${2.2 + Math.random() * 1.6}s`
      piece.style.setProperty("--drift", `${(Math.random() - 0.5) * 220}px`)
      piece.style.setProperty("--spin", `${Math.random() * 720 - 360}deg`)
      layer.appendChild(piece)
    }
    document.body.appendChild(layer)
    setTimeout(() => layer.remove(), 4500)
  }
}
