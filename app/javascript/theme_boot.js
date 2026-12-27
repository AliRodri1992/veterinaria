// Apply the saved preference before the first paint, including inside Lookbook.
const root = document.documentElement
let mode
try {
  mode = localStorage.getItem("pawcare.theme")
} catch {
  // Storage may be blocked in embedded previews.
}
root.dataset.bsTheme = ["light", "dark"].includes(mode)
  ? mode
  : window.matchMedia("(prefers-color-scheme: dark)").matches
    ? "dark"
    : "light"
