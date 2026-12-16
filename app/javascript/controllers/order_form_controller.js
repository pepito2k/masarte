import { Controller } from "@hotwired/stimulus"

const formatter = (digits) => new Intl.NumberFormat("es-UY", { minimumFractionDigits: digits, maximumFractionDigits: digits })
const money = { format: (n) => formatter(Math.round(n * 100) % 100 === 0 ? 0 : 2).format(n) }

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
    const input = event.currentTarget.closest("[data-order-form-target=line]").querySelector("[data-order-form-target=qty]")
    const next = Math.max(0, (parseFloat(input.value) || 0) + delta)
    input.value = next === 0 ? "" : next
    this.recalc()
  }

  recalc() {
    let total = 0
    this.lineTargets.forEach((line) => {
      const qty = parseFloat(line.querySelector("[data-order-form-target=qty]").value) || 0
      const special = line.querySelector("[data-role=price]")
      const price = special && special.value !== "" ? parseFloat(special.value) || 0 : parseFloat(line.dataset.price || 0)
      const bonus = parseFloat(line.querySelector("[data-role=bonus]")?.value) || 0
      total += qty * price
      line.classList.toggle("has-qty", qty > 0 || bonus > 0)
      line.classList.toggle("has-special", !!special && special.value !== "" && price < parseFloat(line.dataset.price || 0))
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
