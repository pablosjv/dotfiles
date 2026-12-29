# Pi harness

> Point-in-time assumptions: 2026-12-29, Pi 1.12.0 (`pi-coding-agent` Homebrew formula).

This directory holds the global Pi configuration. [`install.conf.yaml`](../../install.conf.yaml) links the files into `~/.pi/agent/`:

- [`settings.json`](./settings.json): model, interface preferences, and packages.
- [`mcp.json`](./mcp.json): MCP servers for the built-in client of Pi.
- [`pi-lens.json`](./pi-lens.json): settings for the `pi-lens` package.

All other files in `~/.pi/agent/` are local runtime state, for example `auth.json`, `sessions/`, and `trust.json`. Keep them out of git.

## Set up a new machine

1. Run `dotfiles apply` (`./scripts/bootstrap` on a fresh machine). It creates the links, and Homebrew installs Pi.
2. Start `pi` with a network connection. Pi installs the packages from `settings.json`.
3. Run `/login` in Pi to authenticate a model provider.
4. Run `pi mcp login linear`.
5. Run `pi mcp list`. The setup is complete when `linear` shows as connected.

## Packages

The `packages` list in `settings.json` is the only source for packages and versions. Pi applies the list at each start, so this topic has no configure hook.

| Package | Function |
|---|---|
| `pi-web-access` | Web search and content extraction |
| `pi-subagents` | Child agents in the foreground and background |
| `pi-background-tasks` | Background shell jobs (`/bg`, `/jobs`, `/logs`), delegation, and Fusion |
| `pi-lens` | Code intelligence and diagnostics |
| `pi-powerline-footer` | Status footer |
| `@juicesharp/rpiv-ask-user-question` | Structured questions to the user |
| `@juicesharp/rpiv-todo` | Task lists in a session |
| `mattpocock/skills` (git) | Engineering and productivity skills |

Packages run code with your user permissions, without a sandbox.

### Update the packages

1. Run `./harnesses/pi/update.sh` from the repository root. `dotfiles update` also runs it, together with the other updaters.
2. Review the new versions with `git diff harnesses/pi/settings.json`.
3. Start Pi and read the startup warnings.
4. Commit the new versions.

[`update.sh`](./update.sh) sets each npm package to the newest exact version, installs it, and updates the git packages. `pi update --extensions` alone skips the npm packages that have an exact version, and still exits 0.

To use a specific version, set it in `settings.json` and start Pi again. If an install fails, Pi continues without that package and tries again at the next start.

## Runtime fields in `settings.json`

Pi writes to `settings.json` through the link, so runtime fields show in `git diff`. Commit only the preferences. Leave `lastChangelogVersion` and `extensionChangelogVersions` out of the commit.

## MCP servers

- **Notion** is disabled. A workspace admin must allow Pi first. Then enable Notion with `/mcp` and run `pi mcp login notion`.
- **Slack** is not configured. Slack has no dynamic client registration, so Pi needs an approved Slack app with its own client ID and secret. The client ID of another tool fails, because its redirect URI does not match.

A trusted repository can add or override servers in `.pi/mcp.json`.

## pi-lens

[`exports.sh`](./exports.sh) sets `PI_LENS_CONFIG_PATH` to the linked `pi-lens.json`. The default path of `pi-lens` is outside `~/.pi/agent/`.

The configuration keeps the tools available and the interface quiet. It disables the automatic context injection, the diagnostics widget, and the LSP footer status. A project can change the supported settings in `.pi-lens.json`.

## Troubleshooting

### Pi does not start, or an unexpected version starts

Another `pi` can hide the Homebrew binary, usually from an old npm or mise install.

1. Run `command -v pi`. The correct result is `/opt/homebrew/bin/pi` on macOS with Apple silicon.
2. If the result is different, remove the npm install:

   ```bash
   mise exec node -- npm uninstall -g @earendil-works/pi-coding-agent
   hash -r
   ```

3. Run `command -v pi` again and compare the result.

## Sources

The documentation for the installed version is in `$(brew --prefix pi-coding-agent)/libexec/lib/node_modules/@earendil-works/pi-coding-agent/docs/`. Read `packages.md` for packages and `settings.md` for settings.
