import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["field", "toggle", "remember", "guide", "strength", "rating", "match"]

  connect() {
    this.update()
  }

  toggleVisibility({ currentTarget }) {
    this.setVisible(currentTarget, !currentTarget.classList.contains("is-visible"))
  }

  setVisible(button, visible) {
    const password = this.fieldTargets.find(
      (field) => field.id === button.getAttribute("aria-controls"),
    )
    password.type = visible ? "text" : "password"
    button.setAttribute("aria-label", visible ? button.dataset.hide : button.dataset.show)
    button.classList.toggle("is-visible", visible)
  }

  caps(event) {
    const indicator = event.target.closest(".pc-credential")?.querySelector(".pc-caps")
    if (indicator) indicator.hidden = !event.getModifierState("CapsLock")
  }

  update() {
    if (!this.hasGuideTarget) return
    const { password, password_confirmation: confirmation } = this.element.elements
    this.updateStrength(password.value)
    const match = this.matchTarget
    const same = confirmation.value === password.value
    match.dataset.matches = String(same)
    match.textContent = confirmation.value
      ? same
        ? match.dataset.match
        : match.dataset.mismatch
      : ""
  }

  updateStrength(value) {
    const guide = this.guideTarget
    const progress = this.strengthTarget
    guide.querySelector("#password-hint").classList.toggle("visually-hidden", Boolean(value))
    progress.hidden = !value
    const length = Array.from(value).length
    const labels = progress.dataset
    const tooLong = new TextEncoder().encode(value).length > Number(guide.dataset.maximum)
    const short = length < Number(guide.dataset.minimum)
    const varied = new Set(value.toLowerCase()).size
    const score = short || tooLong ? 0 : varied < 7 ? 1 : length < 20 || varied < 10 ? 2 : 3
    const strength = [
      tooLong ? labels.long : labels.short,
      labels.weak,
      labels.medium,
      labels.strong,
    ]
    const meter = progress.querySelector('[role="meter"]')
    meter.setAttribute("aria-valuenow", score)
    meter.setAttribute("aria-valuetext", strength[score])
    this.ratingTarget.textContent = value ? strength[score] : ""
  }

  submit(event) {
    const button = this.element.querySelector("[data-busy]")
    if (!button || event.defaultPrevented) return
    if (button.disabled) return event.preventDefault()
    button.dataset.label = button.textContent
    button.textContent = button.dataset.busy
    button.setAttribute("aria-busy", "true")
    button.disabled = true
  }

  reset() {
    this.toggleTargets.forEach((button) => this.setVisible(button, false))
    this.fieldTargets.forEach((field) => {
      field.value = ""
    })
    if (this.hasRememberTarget) this.rememberTarget.checked = false
    this.element.querySelectorAll(".pc-caps").forEach((indicator) => (indicator.hidden = true))
    const button = this.element.querySelector("[data-busy][disabled]")
    if (button) {
      button.textContent = button.dataset.label
      button.setAttribute("aria-busy", "false")
      button.disabled = false
    }
    this.update()
  }
}
