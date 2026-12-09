# ccline

Status line for Claude Code ([ccline](https://github.com/Haleclipse/CCometixLine), a Rust binary). It replaced `ccstatusline`. `ccline` starts in about 4 ms. `ccstatusline` needs about 75 to 160 ms for each refresh.

## Files

- `config.toml`: layout. Dotbot links it to `~/.claude/ccline/config.toml`.
- `claude-extra-usage`: prints the monthly extra usage, for example `€18.17`. Dotbot links it to `~/.local/bin/`.
- `linear-issue`: prints the Linear issue key of the current branch, for example `ENG-1234`. It reads the key from the branch name (`user/eng-1234-title` or `eng-1234-title`) and makes no network calls. Dotbot links it to `~/.local/bin/`.

> [!WARNING]
> The `ccline` TUI (`ccline -c`) replaces the symlink with a regular file. Copy its output into `config.toml`, or edit `config.toml` by hand.

## Priorities

1. How much extra usage (overage) I spend this month, against the cap.
2. How fast the session uses my plan. The session cost and today's cost are the proxy.
3. Whether I will hit a limit soon (`quota.eta`, `quota.7d`).

## Layout

Two lines. Numbers only, no bars. The left side is "what I do". The right side is "how close I am to the limits".

```text
model · context · cost · today        extra · quota.eta · 7d
branch · issue · PR                                                     cache
```

- `quota.spend` is not used. Claude Code sends it only behind a Claude apps gateway.
- `quota.eta` hides when I am not on track to hit a limit.
- Items are short, so line 1 fits one row: no `cost.rate`, no reset time on `quota.7d`, and no word "extra".
- The branch replaces `worktree`. It tells me more.
- The cache is always visible. It shows the time until cold and the hit ratio.

## `claude-extra-usage`

`ccline` has no overage metric. The script calls the undocumented `/api/oauth/usage` endpoint with the Claude Code token (macOS Keychain, or `~/.claude/.credentials.json`). It never prints the token.

- It caches the result for 5 minutes in `~/.cache/claude-extra-usage/`. The endpoint returns HTTP 429 when called too often.
- After a failed call, it waits for the TTL and keeps the last good value.
- `claude-extra-usage --raw` prints the cached JSON.
- Amounts are in minor units. The script scales them with `decimal_places`.

### API response

`claude-extra-usage --raw` prints the `extra_usage` object:

```json
{ "is_enabled": true, "monthly_limit": 10000, "used_credits": 1817.0,
  "utilization": 18.17, "currency": "EUR", "decimal_places": 2,
  "spend_limit_reached": false }
```

- `used_credits`: extra usage spent this month, in minor units. `1817` with `decimal_places: 2` is €18.17.
- `monthly_limit`: the monthly cap, in the same unit. `10000` is €100.00.
- `utilization`: `used_credits` as a percentage of `monthly_limit`.
- `spend_limit_reached`: `true` when the cap is hit. The status line then adds ` (max)`.

### Why only the amount

The status line shows `€18.17`, not `€18.17/€100` and not `18%`. The cap does not change during the month, so it only costs width. The percentage hides the real spend. The amount is the number I act on. The cap still shows up as `(max)` when I reach it.
