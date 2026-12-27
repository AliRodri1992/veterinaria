import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["row", "dialog", "title", "description"]

  filter({ target }) {
    this.rowTargets.forEach((row) => {
      row.hidden = Boolean(target.value && row.dataset.state !== target.value)
    })
  }

  preview({ currentTarget }) {
    const row = this.rowTargets[Number(currentTarget.dataset.index)]
    this.show(row.querySelector("button[data-description]"))
  }

  open({ currentTarget }) {
    this.show(currentTarget)
  }

  show(currentTarget) {
    this.titleTarget.textContent = currentTarget.dataset.title
    this.descriptionTarget.textContent = currentTarget.dataset.description
    this.dialogTarget.showModal()
  }
}
