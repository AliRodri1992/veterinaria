import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    this.element
      .querySelector("[data-validation-alert], .is-invalid:is(input, select, textarea)")
      ?.focus()
  }

  clear({ target }) {
    this.element.querySelector("[data-validation-alert]")?.remove()
    if (!target.classList.contains("is-invalid")) return

    target.classList.remove("is-invalid")
    target.closest(".pc-credential")?.classList.remove("is-invalid")
    target.setAttribute("aria-invalid", "false")
    target.removeAttribute("aria-describedby")
    document.getElementById(`${target.id}-error`)?.remove()
  }
}
