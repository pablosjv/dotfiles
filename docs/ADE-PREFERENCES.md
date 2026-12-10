# ADE preferences and tool landscape

Notes from evaluating agent development environments (ADEs) for parallel coding-agent workflows. This is a personal reference for what to optimize for and which tools fit.

## Workflow profile


| Dimension       | Preference                                                                     |
| --------------- | ------------------------------------------------------------------------------ |
| Parallel agents | 2–4 at a time; parallel work 80–90% of sessions                                |
| Time split      | ~60–70% reviewing diffs, ~30% prompting, ~5–10% hands-on coding                |
| Issue tracking  | Linear (source of truth for tasks)                                             |
| Primary editor  | Zed (VS Code is legacy comfort, not the bar)                                   |
| Notifications   | macOS only; mobile is optional                                                 |
| Team            | Solo-first; multiplayer is nice-to-have                                        |
| OSS             | Preferred for the orchestrator (continuity, community), not a hard requirement |


## First principles

### 1. Three layers, not one app

No single product today owns planning, orchestration, and IDE-grade editing well. The workable model is composition:

```text
PLAN / TRACK    Linear (issues, priorities)
ORCHESTRATE     ADE (worktrees, agents, review, PR lifecycle)
EDIT / CODE     Zed (debugger, tests, file explorer, extensions)
```

The goal is not "one unified binary." It is **tight integration** between orchestrator and editor so context does not get lost when switching.

### 2. Terminal-first orchestration

Agents are provider CLIs (Claude Code, Codex, Cursor CLI, OpenCode, etc.). They expect a real terminal: TUI, permissions, MCP, hooks, scrollback, long-running output.

An ADE should **host the real CLI**, not wrap it in a custom chat surface. Terminal-first means:

- GPU-backed terminals (Ghostty-class), not reinterpreted output
- Existing harness configs and hooks keep working
- The agent's home is the ADE terminal; the IDE is for human editing and debugging

### 3. Review is the bottleneck

With parallel agents, implementation is cheap; **review and merge** dominate time. Tool choice should optimize:

- Diff visibility across worktrees
- Comment → send back to agent
- PR / CI / merge status in one place
- Worktree cleanup when a PR lands

A weak built-in editor is tolerable if review is strong. A weak review surface forces constant context-switching to Zed, which was the main pain with Orca.

### 4. Worktree lifecycle is non-negotiable

Multiplexing alone is insufficient. The orchestrator must own:

1. **Create** — branch + isolated checkout (ideally from a Linear issue)
2. **Bootstrap** — copy `.env*`, run setup (`mise install`, etc.)
3. **Associate** — link worktree to Linear ticket and GitHub PR
4. **Delete** — archive or remove when merged; do not leave orphan checkouts

### 5. GUI with discoverability

Prefer a graphical ADE over a terminal multiplexer with agent metadata (e.g. Herdr). Keyboard shortcuts are fine, but the UI should support mouse, tooltips, and obvious actions — similar to lazygit.

Terminal multiplexers (Zellij, Herdr) are the wrong category unless they add full worktree + review + issue lifecycle, not just a sidebar.

### 6. Editor handoff must be deliberate

The main friction with Orca + Zed was not "two apps" in the abstract. It was:

```text
Orca → Zed → find the right worktree window
```

Mitigations that matter:

- Open-in-editor from the active worktree (one action)
- Window title showing branch / workspace name
- Shell or CLI helpers (`dev focus`, `zed .`) tied to the current worktree

Zed remains the editor of record for debugging and hands-on coding. The ADE should make opening it **one step**, not a treasure hunt.

### 7. OSS is a trade, not a guarantee

Open source helps if you will fork and maintain. A funded, local-first proprietary ADE may outlast a community-maintained OSS project with no business model (see Vibe Kanban after Bloop shut down). Pragmatic rule: **local-first + no token proxy** matters more than license alone.

## What was tried and ruled out


| Tool                 | Verdict                                                                                                                               |
| -------------------- | ------------------------------------------------------------------------------------------------------------------------------------- |
| **Ghostty + Zellij** | Solid baseline; no agent fleet, worktree lifecycle, or review layer                                                                   |
| **Orca**             | Strong ADE; weak editor/diffs → constant Zed switching                                                                                |
| **Herdr**            | Slight upgrade over Zellij for agent status; lost worktree lifecycle; keybindings and Ghostty-dependent notifications; wrong category |


## Tool rundown (brief)


| Tool                       | Role                                                                    | Fit                                                                       |
| -------------------------- | ----------------------------------------------------------------------- | ------------------------------------------------------------------------- |
| **Orca**                   | GUI ADE, MIT, worktrees, Linear, mobile                                 | Current reference; editor/review weakness drives search                   |
| **Agentastic**             | Native macOS ADE, Ghostty terminals, built-in review, Linear, `dev` CLI | **Closest to Orca**; terminal-first; leading candidate to trial           |
| **Conductor**              | macOS ADE, issue→PR workflow, explicit Open in Cursor/VS Code           | Strong Linear + lifecycle; less terminal-native feel than Orca/Agentastic |
| **Vibe Kanban**            | Review/planning-first, Apache 2.0, community-maintained                 | Right thesis; company shut down; no native Linear; high continuity risk   |
| **Xirp**                   | Spotify Portal / institutional memory                                   | Enterprise context layer; not a personal ADE replacement                  |
| **Herdr**                  | Terminal multiplexer + agent sidebar                                    | Wrong category for this workflow                                          |
| **Zed / VS Code / Cursor** | IDE layer                                                               | Zed for edit/debug; not the orchestrator                                  |


## Current conclusion

**Target stack:**

```text
Linear  →  Agentastic  →  Zed when needed (`aaz` helper)
```

See [`tools/agentastic/README.md`](../tools/agentastic/README.md) for install and dotfiles wiring.

Agentastic matches Orca's terminal-first, worktree-per-agent model, adds native macOS + Ghostty + a programmable `dev` CLI, and ships Linear integration without a paid tier. The open question is whether its **review surface** is good enough for 60–70% of session time without reaching for Zed on every pass.

**Trial criteria (one real Linear ticket, end to end):**

- Terminal experience ≥ Orca
- Review tolerable without constant Zed switching
- Worktree create → bootstrap → PR → delete feels complete
- Opening the active worktree in Zed is one deliberate step

If Agentastic fails on review, fallback options are: stay on Orca and formalize the Zed bridge (window title + `zed` helper), or trial Conductor for issue-to-PR workflow with explicit external-editor handoff.

## Related dotfiles

- [`tools/worktrunk/`](../tools/worktrunk/README.md) — worktree layout and `wt` CLI (Worktrunk)
- [`tools/agentastic/`](../tools/agentastic/README.md) — Agentastic install, worktree bootstrap, `aaz`/`aaf` helpers
- [`tools/herdr/`](../tools/herdr/README.md) — minimal Herdr config (tried, not adopted)
- Harness hooks under [`harnesses/`](../harnesses/) — agent CLI config (Orca hooks may need updating per ADE)

