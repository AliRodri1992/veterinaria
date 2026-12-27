import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["row", "dialog", "title", "description"]

  filter({ target }) {
    this.rowTargets.forEach((row) => {
      row.hidden = Boolean(target.value && row.dataset.state !== target.value)
    })
  }

  open({ currentTarget }) {
    this.titleTarget.textContent = currentTarget.dataset.title
    this.descriptionTarget.textContent = currentTarget.dataset.description
    this.dialogTarget.showModal()
  }
}
