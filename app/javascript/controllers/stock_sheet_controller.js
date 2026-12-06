import { Controller } from "@hotwired/stimulus"

const fmt = new Intl.NumberFormat("es-UY", { maximumFractionDigits: 2 })

export default class extends Controller {
  static targets = ["line", "result", "count", "submit"]
  static values = { mode: String }

  connect() {
    this.recalc()
  }

  increment(event) { this.step(event, 1) }
  decrement(event) { this.step(event, -1) }

  step(event, delta) {
    const line = event.currentTarget.closest("[data-stock-sheet-target=line]")
    const input = line.querySelector("input")
    const current = parseFloat(line.dataset.current) || 0
    const base = input.value === "" ? (this.isCount ? Math.max(current, 0) : 0) : parseFloat(input.value) || 0
    const next = Math.max(0, base + delta)
    input.value = (!this.isCount && next === 0) ? "" : next
    this.recalc()
  }

  recalc() {
    let changed = 0
    this.lineTargets.forEach((line, i) => {
      const input = line.querySelector("input")
      const result = this.resultTargets[i]
      const current = parseFloat(line.dataset.current) || 0
      const value = parseFloat(input.value)
      let text = ""
      let active = false
      if (!isNaN(value)) {
        if (this.isCount) {
          const diff = value - current
          active = diff !== 0
          text = active ? `→ ${fmt.format(value)} (${diff > 0 ? "+" : "−"}${fmt.format(Math.abs(diff))})` : "sin cambios"
        } else if (value > 0) {
          active = true
          text = `→ ${fmt.format(current + value)}`
        }
      }
      result.textContent = text
      line.classList.toggle("has-qty", active)
      if (active) changed++
    })
    this.countTarget.textContent = `${changed} ${changed === 1 ? "producto" : "productos"}`
    this.submitTarget.disabled = changed === 0
  }

  get isCount() {
    return this.modeValue === "conteo"
  }
}
