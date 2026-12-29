// node call.mjs <tool> <json>: starts the released Desk server and prints one tool's answer.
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
  const r = await ask("tools/call", { name: process.argv[2], arguments: JSON.parse(process.argv[3]) })
  text = (r.result?.content ?? []).map(c => c.text).join("\n") || JSON.stringify(r)
  if (!/"admitting"/.test(text.slice(0, 600))) break
  await new Promise(r => setTimeout(r, 3000))
}
console.log(text.slice(0, 1500))
server.kill()
process.exit(0)
