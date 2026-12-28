// Runs the ticket gate on pi's events, with the hook payloads it reads from the other agents.
import { spawnSync } from "node:child_process";
import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";

const GATE = '<hook-gate>';

function gate(command: string, cwd: string, payload: object = {}) {
  return spawnSync("bash", ["-c", `${GATE} ${command}`], {
    cwd,
    input: JSON.stringify({ cwd, ...payload }),
    encoding: "utf8",
  });
}

export default function (pi: ExtensionAPI) {
  let listed = false;
  let asked = false;

  pi.on("session_start", () => {
    listed = false;
  });

  pi.on("before_agent_start", (_event, ctx) => {
    asked = false;
    if (listed) return;
    listed = true;
    const content = gate("list", ctx.cwd).stdout;
    if (content) return { message: { customType: "ticket-gate", content, display: true } };
  });

  pi.on("tool_call", (event, ctx) => {
    const command = { edit: "edit", write: "edit", bash: "bash" }[event.toolName];
    if (!command) return;
    const result = gate(command, ctx.cwd, { tool_input: event.input });
    if (result.status === 2) return { block: true, reason: result.stderr };
  });

  pi.on("agent_before_settle", (event, ctx) => {
    const output = gate("stop", ctx.cwd, { stop_hook_active: asked }).stdout;
    if (!output) return;
    asked = true;
    return {
      entries: [
        ...event.entries,
        { type: "custom_message", customType: "ticket-gate", content: JSON.parse(output).reason, display: true },
      ],
      continue: true,
    };
  });
}
