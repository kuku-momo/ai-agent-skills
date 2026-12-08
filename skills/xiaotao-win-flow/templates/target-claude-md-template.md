# Legacy compatibility note

This Claude-specific target template has been superseded by the Codex anchor.
Use `templates/target-agents-md-template.md` and run
`scripts/ensure-codex-anchor.ps1 -TargetDir <target-dir>`.

The durable target state, shell map, progress, and mechanical write-back rules
now live in the target's `AGENTS.md`.
