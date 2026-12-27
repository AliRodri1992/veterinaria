import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["step", "marker", "result"]

  get activeStep() {
    return this.stepTargets.find((step) => !step.hidden)
  }

  enter(event) {
    if (event.target.tagName !== "INPUT" || event.isComposing) return
    event.preventDefault()
    this.advance()
  }

  advance() {
    const step = this.activeStep
    const invalid = Array.from(step.querySelectorAll("input")).filter(
      (field) => !this.validate(field),
    )
    if (invalid.length) return invalid[0].focus()
    const next = this.stepTargets.indexOf(step) + 1
    if (next < this.stepTargets.length) this.showStep(next)
    else this.resultTarget.hidden = false
  }

  back() {
    this.showStep(this.stepTargets.indexOf(this.activeStep) - 1)
  }

  showStep(index, focus = true) {
    this.resultTarget.hidden = true
    this.stepTargets.forEach((step, position) => {
      step.hidden = index !== position
    })
    this.markerTargets.forEach((marker, position) => {
      if (position === index) marker.setAttribute("aria-current", "step")
      else marker.removeAttribute("aria-current")
    })
    if (focus) this.activeStep.querySelector("input").focus()
  }

  edit({ target }) {
    this.resultTarget.hidden = true
    if (target.hasAttribute("aria-invalid")) this.validate(target)
  }

  validate(field) {
    let message = ""
    if (!field.value.trim()) message = "Completa este campo."
    else if (field.validity.typeMismatch)
      message = "Escribe un correo válido, por ejemplo nombre@ejemplo.com."
    this.showError(field, message)
    return !message
  }

  showError(field, message) {
    const error = document.getElementById(field.getAttribute("aria-describedby"))
    error.textContent = message
    error.hidden = !message
    if (message) field.setAttribute("aria-invalid", "true")
    else field.removeAttribute("aria-invalid")
  }

  reset() {
    this.element
      .querySelectorAll("input[aria-invalid]")
      .forEach((field) => this.showError(field, ""))
    this.showStep(0, false)
  }
}
