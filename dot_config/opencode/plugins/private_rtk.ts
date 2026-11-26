import { Plugin } from "@opencode/plugin"
import { execFileSync } from "node:child_process"

// RTK OpenCode plugin (V2) — rewrites shell commands via `rtk rewrite` for token savings.
// Requires: rtk >= 0.23.0 in PATH.
//
// V2 entrypoint: default-exports `Plugin.define({ id, setup(ctx) })`.
// The rewrite logic itself lives in the `rtk rewrite` Rust registry (src/discover/registry.rs).
// To add or change rewrite rules, edit that registry — not this file.

export default Plugin.define({
  id: "rtk",
  async setup(ctx) {
    // OpenCode V2 no longer injects a `$` Bun shell helper into the plugin context.
    // Invoke the rtk binary directly via node:child_process.
    try {
      execFileSync("rtk", ["--version"], { stdio: "ignore" })
    } catch {
      console.warn("[rtk] rtk binary not found in PATH — plugin disabled")
      return
    }

    // In V2, `tool.execute.before` maps to ctx.tool.hook("execute.before", event)
    // and shell command modification maps to ctx.shell.hook("create.before", event).
    // The rtk use-case (rewriting commands) is a shell operation, so we hook create.before.
    await ctx.shell.hook("create.before", (event) => {
      const command = event.command
      if (typeof command !== "string" || !command) return

      try {
        const rewritten = execFileSync("rtk", ["rewrite", command], {
          encoding: "utf8",
        }).trim()
        if (rewritten && rewritten !== command) event.command = rewritten
      } catch {
        // rtk rewrite failed — pass through unchanged
      }
    })
  },
})
