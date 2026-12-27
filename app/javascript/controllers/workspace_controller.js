import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["menu", "query", "results"]

  connect() {
    this.mobile = window.matchMedia("(max-width: 767px)")
    this.reset = () => this.expand(!this.mobile.matches)
    this.mobile.addEventListener("change", this.reset)
    this.reset()
    this.reveal()
  }

  reveal() {
    const target = document.getElementById(window.location.hash.slice(1))
    if (target?.matches("details.pc-directory")) target.open = true
  }

  disconnect() {
    this.mobile.removeEventListener("change", this.reset)
  }

  expand(open) {
    this.element.classList.toggle("pc-closed", !open)
    this.menuTarget.setAttribute("aria-expanded", open)
  }

  toggle() {
    this.expand(this.element.classList.contains("pc-closed"))
  }

  close() {
    this.resultsTarget.hidden = true
    this.queryTarget.value = ""
    if (this.mobile.matches) this.expand(false)
  }

  dismiss(event) {
    if (this.mobile.matches && !event.target.closest(".pc-sidebar, [data-workspace-target=menu]"))
      this.expand(false)
    if (!event.target.closest(".pc-search")) this.resultsTarget.hidden = true
  }

  navigate(event) {
    if (event.target.closest("a")) this.close()
  }

  search() {
    const term = this.queryTarget.value.trim().toLocaleLowerCase()
    const panel = this.resultsTarget
    panel.hidden = !term
    panel.replaceChildren()
    if (!term) return
    this.element.querySelectorAll("main [data-search]").forEach((item) => {
      if (item.hidden) return
      const label = item.dataset.search
      if (!label.toLocaleLowerCase().includes(term)) return
      const link = document.createElement("a")
      link.href = "#" + item.id
      link.textContent = label
      link.addEventListener("click", () => this.close())
      panel.append(link)
    })
    if (!panel.childElementCount) panel.textContent = "Sin resultados"
  }
}
