# Pi harness

> Point-in-time assumptions: 2026-10-05, Pi coding agent (`pi-coding-agent` Homebrew formula).

This directory manages the global Pi configuration linked into `~/.pi/agent/`:

- [`settings.json`](./settings.json): default model, theme, and editor preferences.
- [`mcp.json`](./mcp.json): global servers for Pi's built-in MCP client.
- [`pi-lens.json`](./pi-lens.json): machine-wide quiet defaults for pi-lens, selected through `PI_LENS_CONFIG_PATH`.

Pi loads `AGENTS.md` from the working directory and parent folders at startup.

## Install

Pi is installed via Homebrew (`pi-coding-agent` in [`os/mac/brew/Brewfile`](../../os/mac/brew/Brewfile)).

```bash
dotfiles install   # brew bundle + harness hooks
```

Or directly:

```bash
brew install pi-coding-agent
```

## Packages

Pi packages are installed by [`configure.sh`](./configure.sh) during `dotfiles configure`:

- `pi-web-access`: web search, content extraction, and source checking.
- `pi-subagents`: foreground and background child-agent workflows.
- `pi-background-tasks`: durable background shell jobs, delegated investigations, and multi-model Fusion workflows.
- `pi-lens`: code intelligence and diagnostics, configured globally for quiet operation.
- `pi-powerline-footer`: configurable Powerline-style status footer.
- `@juicesharp/rpiv-ask-user-question`: structured interactive questions.
- `@juicesharp/rpiv-todo`: persistent in-session task lists.

Versions are pinned in both [`settings.json`](./settings.json) and the configure hook for reproducibility. Pi's built-in MCP client replaces the former `pi-mcp-adapter` package.

```bash
dotfiles configure
```

Or run the hook directly:

```bash
./harnesses/pi/configure.sh
```

`pi-background-tasks` requires Node.js 22.19 or newer. Use `/bg`, `/jobs`, and `/logs` for ordinary background jobs; its delegate and Fusion tools are available for specialized investigations and synthesis. Background shell commands run with your normal user permissions and are not sandboxed.

## Auth

Pi stores credentials in `~/.pi/agent/auth.json`. That file is local-only and is not managed by dotfiles.

Authenticate on first run:

```bash
pi
/login
```

Or set provider API keys in `auth.json` / environment variables. See [Pi providers](https://github.com/earendil-works/pi/blob/main/packages/coding-agent/docs/providers.md).

## MCP servers

Global Pi MCP servers are declared in [`mcp.json`](./mcp.json) and use Pi's built-in MCP client. Linear is enabled by default; authenticate it on first run and verify enabled servers:

```bash
pi mcp login linear
pi mcp list
```

Notion and Slack remain declared but disabled to avoid startup warnings while workspace access is unavailable:

- Notion requires the workspace admin to allow-list Pi before `pi mcp login notion` can succeed.
- Slack does not support dynamic client registration. It requires an approved Marketplace or internal Slack app with its own OAuth client ID and secret; another client's ID (for example Cursor's) cannot be reused because its redirect URI will not match.

After approval, add service-specific OAuth configuration if needed, enable the entry through `/mcp`, and run `pi mcp login <server>`. For a custom Slack app, register Pi's fixed loopback callback and configure it as shown below; provide the secret through the environment rather than committing it:

```json
"oauth": {
  "clientId": "YOUR_SLACK_APP_CLIENT_ID",
  "clientSecret": "${SLACK_MCP_CLIENT_SECRET}",
  "callbackPort": 8765
}
```

Register `http://127.0.0.1:8765/callback` as the Slack app's redirect URL.

Project-local `.pi/mcp.json` files can add or override servers for a trusted repository.

## pi-lens

[`pi-lens.json`](./pi-lens.json) is linked to `~/.pi/agent/pi-lens.json`. [`exports.sh`](./exports.sh) points `PI_LENS_CONFIG_PATH` at that file, keeping Pi-related configuration together under `~/.pi/agent/`. It keeps pi-lens tools available on demand while disabling automatic context injection, the diagnostics widget, and the LSP footer status. Project `.pi-lens.json` files can still tune supported project-scoped behavior.

## Runtime state

Pi writes session history and other runtime data under `~/.pi/agent/` (for example `sessions/`, `trust.json`). Only the files linked from this directory are version-controlled.

`settings.json` may pick up runtime fields such as `lastChangelogVersion` after Pi updates. Keep only stable preferences in git; remove runtime fields if they cause version skew between install methods.

## Troubleshooting

### `pi` does not start or hangs on first launch

1. **Check which binary runs.** Homebrew warns when another `pi` shadows it (common with a leftover npm/mise install):

   ```bash
   which pi
   brew --prefix pi-coding-agent
   ```

   Fix:

   ```bash
   mise exec node -- npm uninstall -g @earendil-works/pi-coding-agent
   hash -r
   command -v pi   # should be /opt/homebrew/bin/pi
   ```

2. **Avoid version skew in `settings.json`.** Pi writes `lastChangelogVersion` for the binary that last ran. If another Pi installation writes a newer value, remove `lastChangelogVersion` from `harnesses/pi/settings.json`.

3. **Authenticate before prompting.** Fresh installs need provider auth:

   ```bash
   pi
   /login
   ```

4. **Reinstall Pi packages.** Run `dotfiles configure` or `./harnesses/pi/configure.sh`.

### Invalid model warnings

`enabledModels` must match models available to your logged-in providers. If you only use OpenAI Codex, keep `openai-codex/*` entries and drop `anthropic/*` patterns until Anthropic is configured in Pi.

## Sources

- [Pi coding agent README](https://github.com/earendil-works/pi/blob/main/packages/coding-agent/README.md)
- [Settings reference](https://github.com/earendil-works/pi/blob/main/packages/coding-agent/docs/settings.md)
