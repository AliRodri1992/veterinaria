import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["field", "toggle", "remember"]

  toggleVisibility({ currentTarget }) {
    this.setVisible(currentTarget, !currentTarget.classList.contains("is-visible"))
  }

  setVisible(button, visible) {
    const password = this.fieldTargets.find(
      (field) => field.id === button.getAttribute("aria-controls"),
    )
    password.type = visible ? "text" : "password"
    button.setAttribute("aria-label", visible ? "Ocultar contraseña" : "Mostrar contraseña")
    button.classList.toggle("is-visible", visible)
  }

  reset() {
    this.toggleTargets.forEach((button) => this.setVisible(button, false))
    this.fieldTargets.forEach((field) => {
      field.value = ""
    })
    if (this.hasRememberTarget) this.rememberTarget.checked = false
  }
}
