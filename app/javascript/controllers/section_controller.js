import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    this.sync()
  }

  sync() {
    const current = window.location.hash || "#overview"
    this.element.querySelectorAll("a").forEach((link) => {
      if (link.hash === current) link.setAttribute("aria-current", "location")
      else link.removeAttribute("aria-current")
    })
  }
}
