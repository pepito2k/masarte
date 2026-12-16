import { Controller } from "@hotwired/stimulus"

// Comparte un link con el menú del celular; si el navegador no lo permite, lo copia.
export default class extends Controller {
  static targets = ["label"]
  static values = { url: String, title: String }

  async share() {
    if (navigator.share) {
      try {
        await navigator.share({ title: this.titleValue, url: this.urlValue })
        return
      } catch (error) {
        if (error.name === "AbortError") return
      }
    }
    try {
      await navigator.clipboard.writeText(this.urlValue)
      this.flash("Copiado")
    } catch {
      window.prompt("Copiá el link:", this.urlValue)
    }
  }

  flash(text) {
    const original = this.labelTarget.textContent
    this.labelTarget.textContent = text
    setTimeout(() => { this.labelTarget.textContent = original }, 2000)
  }
}
