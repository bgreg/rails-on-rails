import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { url: String, interval: { type: Number, default: 5000 } }
  static targets = ["svc"]

  connect() {
    this.poll()
    this.timer = setInterval(() => this.poll(), this.intervalValue)
  }

  disconnect() {
    if (this.timer) clearInterval(this.timer)
  }

  async poll() {
    try {
      const res = await fetch(this.urlValue, { headers: { Accept: "application/json" } })
      const data = await res.json()
      this.svcTargets.forEach((el) => this.paint(el, data[el.dataset.key] === true))
    } catch {
      this.svcTargets.forEach((el) => this.paint(el, false))
    }
  }

  paint(el, up) {
    el.classList.remove("is-unknown")
    el.classList.toggle("is-up", up)
    el.classList.toggle("is-down", !up)
  }
}
