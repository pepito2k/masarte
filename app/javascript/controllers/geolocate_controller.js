import { Controller } from "@hotwired/stimulus"

// Toma la ubicación actual del celular y la pone en los campos del formulario.
// Con data-geolocate-submit-value="true" además envía el formulario.
export default class extends Controller {
  static targets = ["latitude", "longitude", "accuracy", "status", "button", "preview"]
  static values = { submit: Boolean, confirm: String }

  locate() {
    if (this.hasConfirmValue && this.confirmValue && !window.confirm(this.confirmValue)) return

    if (!window.isSecureContext) {
      return this.show("El celular sólo comparte la ubicación si la app se abre con https://.", true)
    }
    if (!("geolocation" in navigator)) {
      return this.show("Este navegador no permite obtener la ubicación.", true)
    }

    this.busy(true)
    this.show("Buscando ubicación…")
    navigator.geolocation.getCurrentPosition(
      (position) => this.found(position),
      (error) => this.failed(error),
      { enableHighAccuracy: true, timeout: 20000, maximumAge: 0 }
    )
  }

  clear() {
    this.latitudeTarget.value = ""
    this.longitudeTarget.value = ""
    if (this.hasAccuracyTarget) this.accuracyTarget.value = ""
    if (this.hasPreviewTarget) this.previewTarget.textContent = "Sin ubicación guardada"
    this.show("La ubicación se quita al guardar.")
  }

  found({ coords }) {
    const lat = coords.latitude.toFixed(7)
    const lng = coords.longitude.toFixed(7)
    const accuracy = Math.round(coords.accuracy)
    this.latitudeTarget.value = lat
    this.longitudeTarget.value = lng
    if (this.hasAccuracyTarget) this.accuracyTarget.value = accuracy
    if (this.hasPreviewTarget) this.previewTarget.textContent = `${parseFloat(lat)}, ${parseFloat(lng)}`

    const warning = accuracy > 100 ? " Es poco precisa, probá al aire libre." : ""
    if (this.submitValue) {
      this.show(`Ubicación encontrada (±${accuracy} m). Guardando…`)
      this.element.requestSubmit()
    } else {
      this.busy(false)
      this.show(`Ubicación encontrada (±${accuracy} m).${warning} Tocá "Guardar cambios" para guardarla.`, accuracy > 100)
    }
  }

  failed(error) {
    this.busy(false)
    const messages = {
      1: "No diste permiso para usar la ubicación. Habilitalo en los ajustes del navegador.",
      2: "No se pudo obtener la ubicación. Revisá que el GPS esté prendido.",
      3: "Tardó demasiado en encontrar la ubicación. Probá de nuevo."
    }
    this.show(messages[error.code] || "No se pudo obtener la ubicación.", true)
  }

  busy(on) {
    if (this.hasButtonTarget) this.buttonTarget.disabled = on
  }

  show(message, isError = false) {
    if (!this.hasStatusTarget) return
    this.statusTarget.textContent = message
    this.statusTarget.classList.toggle("geo-status--error", isError)
    this.statusTarget.hidden = false
  }
}
