import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["button", "status"]
  static values = { seconds: Number }

  connect() {
    this.deadline = Date.now() + this.secondsValue * 1000
    this.tick()
  }

  tick() {
    const seconds = Math.ceil((this.deadline - Date.now()) / 1000)
    this.buttonTarget.disabled = seconds > 0
    this.statusTarget.textContent =
      seconds > 0 ? this.statusTarget.dataset.template.replace("SECONDS", seconds) : ""
    if (seconds > 0) this.timer = setTimeout(() => this.tick(), 1000)
  }

  disconnect() {
    clearTimeout(this.timer)
  }
}
