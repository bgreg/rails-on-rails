import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { url: String, interval: { type: Number, default: 5000 } }
  static targets = ["svc", "corpus", "disk"]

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
      this.render(await res.json())
    } catch {
      this.svcTargets.forEach((el) => this.paint(el, {}))
    }
  }

  render(data) {
    const services = data.services || {}
    this.svcTargets.forEach((el) => this.paint(el, services[el.dataset.key] || {}))

    if (this.hasCorpusTarget && data.corpus) {
      const versions = (data.corpus.versions || []).map((v) => `Rails ${v}`).join(", ")
      const chunks = (data.corpus.chunks || 0).toLocaleString()
      this.corpusTarget.textContent = versions ? `${chunks} chunks · ${versions}` : `${chunks} chunks`
    }

    if (this.hasDiskTarget && data.disk) {
      const gb = data.disk.free_gb
      this.diskTarget.textContent = gb == null ? "disk —" : `disk ${gb} GB`
      this.diskTarget.dataset.level = data.disk.level || "unknown"
    }
  }

  paint(el, svc) {
    const up = svc.up === true
    el.classList.remove("is-unknown")
    el.classList.toggle("is-up", up)
    el.classList.toggle("is-down", !up)

    const ms = el.querySelector(".svc__ms")
    if (ms) ms.textContent = up ? (svc.ms != null ? `${svc.ms}ms` : "") : "down"
    if (svc.model) el.title = svc.model
  }
}
