import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["menu", "query", "results", "sections", "dismiss", "content"]

  connect() {
    this.mobile = window.matchMedia("(max-width: 767px)")
    this.reset = () => this.expand(!this.mobile.matches && !this.compact)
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
    const drawer = this.mobile.matches && open
    if (!this.mobile.matches) this.compact = !open
    this.element.classList.toggle("pc-compact", !this.mobile.matches && !open)
    this.element.classList.toggle("pc-drawer", drawer)
    this.contentTarget.inert = drawer
    this.menuTarget.setAttribute("aria-expanded", String(open))
    if (this.compact && !this.mobile.matches) {
      this.previousSectionsOpen ??= this.sectionsTarget.open
      this.sectionsTarget.open = true
    } else if (this.previousSectionsOpen !== undefined) {
      this.sectionsTarget.open = this.previousSectionsOpen
      this.previousSectionsOpen = undefined
    }
    if (drawer) this.dismissTarget.focus()
  }

  print() {
    window.print()
  }

  toggle() {
    this.expand(this.menuTarget.getAttribute("aria-expanded") !== "true")
  }

  close() {
    this.resultsTarget.hidden = true
    this.queryTarget.value = ""
    this.queryTarget.blur()
    if (this.element.classList.contains("pc-drawer")) {
      this.expand(false)
      this.menuTarget.focus({ preventScroll: true })
    }
  }

  dismiss(event) {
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
