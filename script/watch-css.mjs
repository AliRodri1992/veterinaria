import { spawnSync } from "node:child_process"
import { watch } from "chokidar"

function build() {
  const result = spawnSync("yarn", ["build:css"], { stdio: "inherit" })
  if (result.error) throw result.error
  if (result.status !== 0) console.error("CSS build failed. Waiting for changes.")
}

const watcher = watch("app/assets/stylesheets", {
  ignoreInitial: true,
  usePolling: true,
  interval: 300,
})
let timer
watcher.once("ready", build)
watcher.on("all", (_event, path) => {
  if (!path.endsWith(".scss")) return
  clearTimeout(timer)
  timer = setTimeout(build, 150)
})
