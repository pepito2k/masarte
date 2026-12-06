import { Controller } from "@hotwired/stimulus"

const money = new Intl.NumberFormat("es-UY", { minimumFractionDigits: 0, maximumFractionDigits: 2 })

export default class extends Controller {
  static targets = ["line", "qty", "total"]

  connect() {
    this.recalc()
  }

  increment(event) {
    this.step(event, 1)
  }

  decrement(event) {
    this.step(event, -1)
  }

  step(event, delta) {
    const input = event.currentTarget.closest("[data-order-form-target=line]").querySelector("input[type=number]")
    const next = Math.max(0, (parseFloat(input.value) || 0) + delta)
    input.value = next === 0 ? "" : next
    this.recalc()
  }

  recalc() {
    let total = 0
    this.lineTargets.forEach((line) => {
      const qty = parseFloat(line.querySelector("input[type=number]").value) || 0
      total += qty * parseFloat(line.dataset.price || 0)
      line.classList.toggle("has-qty", qty > 0)
    })
    this.totalTarget.textContent = `$ ${money.format(total)}`
  }
}
