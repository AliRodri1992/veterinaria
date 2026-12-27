import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["choice", "panel"]

  select({ currentTarget }) {
    this.choiceTargets.forEach((choice) => {
      choice.setAttribute("aria-pressed", String(choice === currentTarget))
    })
    this.panelTargets.forEach((panel) => {
      panel.hidden = panel.id !== currentTarget.getAttribute("aria-controls")
    })
  }
}
