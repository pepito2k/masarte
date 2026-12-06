import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    if (this.element.classList.contains("flash--notice")) {
      this.timeout = setTimeout(() => this.element.classList.add("is-hiding"), 3500)
    }
  }

  disconnect() {
    clearTimeout(this.timeout)
  }
}
