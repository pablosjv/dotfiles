# Codex harness

> Point-in-time assumptions: 2026-07-13, Codex CLI 0.144.1.

This directory manages the global Codex configuration linked into `~/.codex`:

- [`config.toml`](./config.toml) defines the sandbox and approval posture.
- [`rules/default.rules`](./rules/default.rules) controls commands that request execution outside the sandbox.

## Permission model

- `workspace-write` lets routine commands run without approval while limiting writes to the workspace and temporary directories.
- Network access is enabled inside that sandbox. This lets tools such as `pnpm` use the network, but applies to every sandboxed command—not only package managers.
- `on-request` allows Codex to request access beyond the sandbox boundary.
- `auto_review` sends eligible requests to a reviewer agent instead of prompting the user immediately. It does not expand the sandbox. Denied risky actions must use a safer path or return to the user for direction.

Execution rules apply when Codex requests to run a command outside the sandbox:

- `allow`: run without an approval prompt.
- `prompt`: send the request through the configured approval flow.
- `forbidden`: block the request.

When several rules match, the most restrictive decision wins. Keep `allow` rules narrow because they authorize execution outside the sandbox.

## Sources

- [Configuration reference](https://developers.openai.com/codex/config-reference/)
- [Agent approvals and security](https://developers.openai.com/codex/agent-approvals-security/)
- [Auto-review](https://learn.chatgpt.com/docs/sandboxing/auto-review)
- [Execution rules](https://developers.openai.com/codex/exec-policy/)
