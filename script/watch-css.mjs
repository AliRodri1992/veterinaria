import { spawn } from "node:child_process"
import { mkdirSync, rmSync, writeFileSync } from "node:fs"
import { watch } from "chokidar"

const output = "app/assets/builds/application.css"
const readyFile = "tmp/css-ready"
mkdirSync("tmp", { recursive: true })
mkdirSync("app/assets/builds", { recursive: true })
rmSync(readyFile, { force: true })

let building = false
let pending = false
let timer

function schedule() {
  clearTimeout(timer)
  timer = setTimeout(build, 150)
}

function build() {
  if (building) {
    pending = true
    return
  }

  building = true
  console.log("[css] Building stylesheets…")
  const child = spawn("yarn", ["build:css"], { stdio: "inherit" })
  child.on("error", (error) => console.error(error))
  child.once("close", (code) => {
    building = false
    if (code === 0) {
      writeFileSync(readyFile, "ready\n")
      console.log("[css] Ready. Watching app/assets/stylesheets")
    } else {
      console.error("[css] Build failed. Fix the stylesheet and save to retry.")
    }
    if (pending) {
      pending = false
      schedule()
    }
  })
}

// Poll bind-mounted files on Docker Desktop. Start listening before the
// initial build so that saves made during compilation are never lost.
const watcher = watch(["app/assets/stylesheets", "app/assets/builds"], {
  ignoreInitial: true,
  usePolling: true,
  interval: 300,
})
watcher.once("ready", build)
watcher.on("all", (event, path) => {
  if (/\.(scss|sass|css)$/.test(path) && path.startsWith("app/assets/stylesheets/")) schedule()
  if (event === "unlink" && path === output) schedule()
})
