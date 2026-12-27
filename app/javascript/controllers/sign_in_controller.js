import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["password", "toggle", "remember", "email"]

  toggleVisibility() {
    this.setVisible(this.passwordTarget.type === "password")
  }

  setVisible(visible) {
    this.passwordTarget.type = visible ? "text" : "password"
    this.toggleTarget.setAttribute(
      "aria-label",
      visible ? "Ocultar contraseña" : "Mostrar contraseña",
    )
    this.toggleTarget.classList.toggle("is-visible", visible)
  }

  reset() {
    this.setVisible(false)
    this.passwordTarget.value = ""
    this.emailTarget.value = ""
    this.rememberTarget.checked = false
  }
}
