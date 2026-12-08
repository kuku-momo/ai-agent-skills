# x64dbg helper skills

This reference is used by Codex for x64dbg debugger automation through the
connected x64dbg MCP server or the bundled Python helpers.

In command examples, resolve `XIAOTAO_SKILL_ROOT` to this `references/x64dbg`
directory (or to the installed xiaotao-win-flow root when the helper is invoked
from the packaged skill).

## Available helpers

- `state-snapshot`: capture committed memory regions and registers.
- `state-diff`: compare two snapshots.
- `decompile`: decompile a function with angr.
- `yara-sigs`: scan snapshots with YARA signatures.
- `tracealyzer`: trace execution and analyze the instruction log.
- `shellcode-analyzer`: load and inspect shellcode.
- `find-oep`: locate an original entry point in a protected target.
- `vuln-hunter`: enumerate attack surface and test for bugs.

## Codex execution rules

- Confirm the x64dbg MCP methods are present before using them.
- The user opens x64dbg and loads or attaches the target; Codex drives only the
  connected debugger methods and read-only scripts unless the user has asked
  for a specific reversible change.
- Disconnect the MCP client before running a helper that opens its own
  `X64DbgClient`, then reconnect after the script completes.
- Represent addresses as hex strings and select `eip` for x86 or `rip` for x64.
- Preserve original snapshots and write derived reports to a separate output
  directory.

## Dependencies

- `x64dbg_automate[mcp]` for debugger helpers.
- `angr` for `decompile`.
- `yara-python` for `yara-sigs`.
- `lief` for `vuln-hunter`.
