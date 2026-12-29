import { spawn } from "node:child_process"
import { createInterface } from "node:readline"
const server = spawn(process.execPath, [`${process.env.PLUGIN}/mcp/bootstrap.cjs`], { stdio: ["pipe", "pipe", "ignore"], cwd: process.env.DESK })
const waiting = new Map(); let id = 0
createInterface({ input: server.stdout }).on("line", line => { try { const m = JSON.parse(line); waiting.get(m.id)?.(m) } catch {} })
const send = m => server.stdin.write(JSON.stringify({ jsonrpc: "2.0", ...m }) + "\n")
const ask = (method, params) => new Promise(done => { waiting.set(++id, done); send({ id, method, params }) })
await ask("initialize", { protocolVersion: "2025-06-18", capabilities: {}, clientInfo: { name: "trial", version: "1" } })
send({ method: "notifications/initialized" })
let text = ""
for (let n = 0; n < 40; n++) {
  const r = await ask("tools/call", { name: "desk_doctor", arguments: {} })
  text = (r.result?.content ?? []).map(c => c.text).join("\n") || JSON.stringify(r)
  if (!/admitting/.test(text.slice(0, 600))) break
  await new Promise(r => setTimeout(r, 3000))
}
const lines = text.split(/\n|\\n/).filter(l => /maintenance\.lock|commit-graph/.test(l))
console.log(lines.length ? lines.map(l => l.slice(0, 700)).join("\n") : `(nothing about Git upkeep; reply starts: ${text.slice(0, 200)})`)
server.kill()
process.exit(0)
