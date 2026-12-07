import { Controller } from "@hotwired/stimulus"

const money = new Intl.NumberFormat("es-UY", { minimumFractionDigits: 0, maximumFractionDigits: 2 })

export default class extends Controller {
  static targets = ["line", "qty", "total", "discount", "discountKind", "breakdown"]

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
    const subtotal = total
    const discount = this.discountFor(subtotal)
    this.totalTarget.textContent = `$ ${money.format(subtotal - discount)}`
    if (this.hasBreakdownTarget) {
      this.breakdownTarget.textContent = discount > 0
        ? `Subtotal $ ${money.format(subtotal)} · Descuento −$ ${money.format(discount)}`
        : ""
    }
  }

  discountFor(subtotal) {
    if (!this.hasDiscountTarget) return 0
    const value = parseFloat(this.discountTarget.value) || 0
    const kind = this.discountKindTargets.find((r) => r.checked)?.value || "porcentaje"
    const amount = kind === "porcentaje" ? Math.round(subtotal * value) / 100 : value
    return Math.min(Math.max(amount, 0), subtotal)
  }
}
