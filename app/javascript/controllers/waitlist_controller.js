import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["dialog"]

  connect() {
    this.initial = this.dialogTarget.querySelector("turbo-frame").cloneNode(true)
  }

  open({ params }) {
    const dialog = this.dialogTarget
    dialog.querySelector("select").value = params.plan || ""
    dialog.showModal()
    dialog.querySelector("#waitlist-full_name").focus()
  }

  close() {
    this.dialogTarget.close()
  }

  focus() {
    this.dialogTarget.querySelector('[role="status"]')?.focus()
  }

  reset() {
    this.dialogTarget.querySelector("turbo-frame").replaceWith(this.initial.cloneNode(true))
  }
}
