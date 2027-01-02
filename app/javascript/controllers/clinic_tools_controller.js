import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["language", "option", "notice", "count", "empty"]

  connect() {
    if (!this.hasLanguageTarget) return
    this.updateCount()
    try {
      this.selectLanguage(localStorage.getItem("pawcare.language") || "ES")
    } catch {
      this.selectLanguage("ES")
    }
  }

  selectLanguage(code) {
    for (const option of this.optionTargets) {
      const active = option.dataset.code === code
      option.classList.toggle("active", active)
      option.setAttribute("aria-pressed", String(active))
      if (active) this.languageTarget.textContent = code
    }
  }

  choose({ currentTarget }) {
    const code = currentTarget.dataset.code
    this.selectLanguage(code)
    try {
      localStorage.setItem("pawcare.language", code)
    } catch {
      // The preference remains available until the page is reloaded.
    }
  }

  open({ currentTarget }) {
    document.getElementById(currentTarget.getAttribute("aria-controls")).showModal()
  }

  read({ currentTarget }) {
    currentTarget.hidden = true
    this.updateCount()
  }

  updateCount() {
    const unread = this.noticeTargets.filter((notice) => !notice.hidden).length
    this.countTarget.hidden = !unread
    this.countTarget.textContent = unread
    this.emptyTarget.hidden = unread > 0
  }

  showBlank(input) {
    input.focus()
    if (input.classList.contains("is-invalid")) return

    const message = document.createElement("div")
    message.id = `${input.id}-error`
    message.className = "invalid-feedback d-block"
    message.setAttribute("role", "alert")
    message.textContent = input.dataset.blank
    input.classList.add("is-invalid")
    input.setAttribute("aria-invalid", "true")
    input.setAttribute("aria-describedby", message.id)
    input.parentElement.querySelector(".pc-field-feedback").append(message)
  }

  send(event) {
    event.preventDefault()
    const form = event.currentTarget
    const input = form.querySelector("input[data-blank]")
    const text = input.value.trim()
    if (!text) {
      this.showBlank(input)
      return
    }
    const dialog = form.closest("dialog")
    const log = dialog.querySelector('[role="log"]')
    const message = document.createElement("p")
    message.textContent = "Tú · " + text
    log.append(message)
    if (dialog.id === "tool-sparkles") {
      const reply = document.createElement("p")
      const visits = Array.from(document.querySelectorAll("#agenda [data-search]"))
      const matches = /pendiente/i.test(text)
        ? visits.filter((row) => row.dataset.state === "Pendiente")
        : visits.slice(0, 1)
      reply.textContent = matches.map((row) => row.dataset.search).join(" / ") || "Sin citas"
      log.append(reply)
    }
    input.value = ""
    input.focus()
    log.scrollTop = log.scrollHeight
  }
}
