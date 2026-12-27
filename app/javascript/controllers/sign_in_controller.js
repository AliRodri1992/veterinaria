import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["field", "toggle", "remember"]

  toggleVisibility() {
    this.setVisible(!this.toggleTarget.classList.contains("is-visible"))
  }

  setVisible(visible) {
    const button = this.toggleTarget
    const password = this.fieldTargets.find(
      (field) => field.id === button.getAttribute("aria-controls"),
    )
    password.type = visible ? "text" : "password"
    button.setAttribute("aria-label", visible ? "Ocultar contraseña" : "Mostrar contraseña")
    button.classList.toggle("is-visible", visible)
  }

  reset() {
    if (this.hasToggleTarget) this.setVisible(false)
    this.fieldTargets.forEach((field) => {
      field.value = ""
    })
    if (this.hasRememberTarget) this.rememberTarget.checked = false
  }
}
