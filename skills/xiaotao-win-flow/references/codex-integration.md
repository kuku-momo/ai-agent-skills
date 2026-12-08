# Codex integration

This skill runs in Codex Desktop or CLI on Windows.

## Naming

The canonical skill ID is the lowercase, hyphenated folder and frontmatter
name: `xiaotao-win-flow`. The optional `agents/openai.yaml` display name is
kept identical so UI surfaces that show either field remain consistent. Keep
the ID stable because prompts and cross-skill handoffs use `$xiaotao-win-flow`.

## Project anchor

The separate installer identifies the Codex configuration directory before
installing the two skills and places the bundled `chishi\AGENTS.md` there as
the global `AGENTS.md`. Skill execution then reads the active project normally.
Once the target path is known, run `scripts/ensure-codex-anchor.ps1` before scan
or analysis.
It creates or merges `<target-dir>\AGENTS.md` and preserves user-authored
instructions. The managed block is project-scoped and contains only durable
state and relative skill references; it must not be replaced by a global Codex
instruction file.

After compaction or a new task, reread the target `AGENTS.md` and the target's
`<target>-attempts.md` before acting. Update both immediately after every
write-back trigger listed in the anchor.

## Tool and GUI ownership

Codex may run read-only PowerShell/CLI checks and drive connected MCP methods.
The user opens IDA, x32dbg/x64dbg, Reqable, jadx-gui, and the target process.
Before an MCP-backed step, inspect the current tool list and stop if the
required server is absent. Do not silently install missing tools.

## Paths and references

Resolve paths relative to the skill root or target directory. Keep temporary
scripts, logs, and injected source in an ASCII-only scratch directory when a
toolchain is sensitive to non-ASCII paths. Read only the reference documents
needed for the selected route.

## Bundled MCP connection request

When the user explicitly asks to connect xiaotao MCP (for example, “接mcp”), use the toolkit root from `XIAOTAO_TOOLKIT_ROOT` or `$CODEX_HOME/xiaotao-toolkit.json` (default Codex directory: `%USERPROFILE%/.codex`). Run its `Connect-MCP.ps1` to configure IDA, x64dbg, and JSHook using bundled runtimes. This connection request authorizes the setup script to start tool GUIs for connection only; it does not authorize opening or running an analysis target. The package also contains `Setup.ps1` for restoring skills after the directory moves.

Verify client tool availability and handshakes afterward. Configuration, process startup, or a listening port alone does not prove an active MCP connection. IDA still needs an open database and its MCP plugin loaded; a client that has not reloaded the updated configuration may need a refresh. Keep these states explicit.
