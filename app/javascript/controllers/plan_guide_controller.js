import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["option", "card", "result"]

  connect() {
    this.recommend()
  }

  recommend() {
    const selected = this.optionTargets.findIndex((option) => option.checked)
    this.cardTargets.forEach((card, index) => {
      card.classList.toggle("is-suggested", index === selected)
      if (index === selected)
        this.resultTarget.textContent = card.querySelector("[data-plan-name]").textContent
    })
  }
}
