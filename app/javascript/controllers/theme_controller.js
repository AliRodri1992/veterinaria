import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["toggle"]

  toggleTargetConnected(button) {
    button.setAttribute("aria-pressed", this.element.dataset.bsTheme === "dark")
  }

  switch() {
    const mode = this.element.dataset.bsTheme === "dark" ? "light" : "dark"
    this.element.dataset.bsTheme = mode
    this.toggleTargets.forEach((button) => this.toggleTargetConnected(button))
    try {
      localStorage.setItem("pawcare.theme", mode)
    } catch {
      // The switch still works for this document.
    }
  }
}
