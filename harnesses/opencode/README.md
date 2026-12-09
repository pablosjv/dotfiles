# OpenCode harness

> Point-in-time assumptions: 2026-08-11, OpenCode (`opencode` Homebrew formula).

This directory manages the global OpenCode configuration linked into `~/.config/opencode/`:

- [`opencode.jsonc`](./opencode.jsonc): MCP servers.

OpenCode loads `AGENTS.md` from the working directory and parent folders at startup.

## Install

OpenCode is installed via Homebrew (`opencode` in [`os/mac/brew/Brewfile`](../../os/mac/brew/Brewfile)).

```bash
dotfiles install   # brew bundle
```

Or directly:

```bash
brew install opencode
```

## Auth

ChatGPT Plus/Pro uses the built-in OpenAI provider. Do not install `opencode-openai-codex-auth`; it overrides the native OAuth flow and prompts for an API key.

```bash
opencode
/connect
```

Select **OpenAI**, then **ChatGPT Plus/Pro** (browser OAuth). See [OpenCode providers](https://opencode.ai/docs/providers/#openai).

Credentials are stored in `~/.local/share/opencode/auth.json` and are not managed by dotfiles.

## MCP servers

Global MCP servers are declared in [`opencode.jsonc`](./opencode.jsonc). Authenticate OAuth servers on first use:

```bash
opencode mcp auth linear
opencode mcp auth notion
```

## Runtime state

OpenCode writes session data and caches under `~/.config/opencode/` and `~/.cache/opencode/`. Only `opencode.jsonc` is version-controlled from this harness.

## Sources

- [OpenCode config](https://opencode.ai/docs/config/)
- [OpenCode providers](https://opencode.ai/docs/providers/)
