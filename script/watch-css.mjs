import { spawnSync } from "node:child_process"
import { statSync } from "node:fs"
import { watch } from "chokidar"

function build() {
  const result = spawnSync("yarn", ["build:css"], { stdio: "inherit" })
  if (result.error) throw result.error
  if (result.status !== 0) console.error("CSS build failed. Waiting for changes.")
}

// Compose starts this watcher after web builds the stylesheet. Catch edits
// made during startup without repeating that build on every container start.
const builtAt = process.argv.includes("--if-stale")
  ? statSync("app/assets/builds/application.css", { throwIfNoEntry: false })?.mtimeMs
  : undefined
let needsBuild = !builtAt
let ready = false
const watcher = watch("app/assets/stylesheets", {
  ignoreInitial: false,
  usePolling: true,
  interval: 300,
})
let timer
watcher.once("ready", () => {
  ready = true
  if (needsBuild) build()
})
watcher.on("all", (event, path, stats) => {
  if (!path.endsWith(".scss")) return
  if (!ready) {
    if (event !== "add" || !stats || stats.mtimeMs > builtAt) needsBuild = true
    return
  }
  clearTimeout(timer)
  timer = setTimeout(build, 150)
})
