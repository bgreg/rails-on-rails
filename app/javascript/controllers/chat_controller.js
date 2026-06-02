import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["form", "input", "submit", "pending"]

  send(event) {
    if ((event.metaKey || event.ctrlKey) && event.key === "Enter") {
      event.preventDefault()
      this.formTarget.requestSubmit()
    }
  }

  start() {
    if (this.hasPendingTarget) this.pendingTarget.classList.add("is-active")
    if (this.hasSubmitTarget) {
      this.submitTarget.disabled = true
      this.submitTarget.value = "Consulting the source…"
    }
  }

  use(event) {
    this.inputTarget.value = event.currentTarget.dataset.prompt
    this.inputTarget.focus()
  }
}
