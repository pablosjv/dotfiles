# Customization

## Private shell overrides

Use `~/.localrc` for machine-local or secret settings.

It is sourced by `shell/init.sh` after consolidated aliases/exports/functions, so local values can override repo defaults.

## Git customization

The setup uses layered git config with conditional includes:

- Global file: `~/.gitconfig`
- Dotfiles-managed shared config: `~/.gitconfig.local` (linked from `git/.gitconfig.local`)
- Per-project-group config files (included by path rules), for example:
  - `~/projects/github.com/.gitconfig`
  - `~/projects/gitlab.com/.gitconfig`
  - `~/projects/<company>.gitlab.com/.gitconfig`

The `~/.gitconfig` should includes patterns like:

- `[includeIf "gitdir:/Users/pablosjv/projects/github.com/"]`
- `[includeIf "gitdir:/Users/pablosjv/projects/gitlab.com/"]`

This follows the repository-organization rule: mirror remote hosting domains and URL paths under `~/projects` (for example `~/projects/github.com/org/repo`), which makes repository location predictable and allows identity/config switching by directory.

### Per-Project-Group Configs (Automatic)

The [`git/configure.sh`](/Users/pablosanjose/.dotfiles/git/configure.sh) script manages per-project-group configs automatically:

- It scans `~/projects/*/` for existing group directories.
- It creates `<group>/.gitconfig` when missing.
- It adds `includeIf.gitdir:<abs_group_path>/.path=<abs_group_path>/.gitconfig` to global git config when missing.

In practice, this means you only need to:

1. Create the project-group directory (for example `~/projects/github.com`).
2. Run `dotfiles configure` (or `dotfiles apply`).
3. Edit that group `.gitconfig` with the identity/settings you want.

Verify effective config in a repository:

```console
git config --show-origin --get user.name
git config --show-origin --get user.email
```

If multiple `includeIf` rules match, later includes can override earlier values.

## Global npm packages

Global npm CLIs are declared only in [`tools/mise/config.toml`](../tools/mise/config.toml) with the mise `npm:` backend, for example `"npm:typescript" = "latest"`.

- Add or remove a package by editing that file, then run `mise install`. Exact versions are pinned in `tools/mise/mise.lock`.
- Do not use `npm install -g`. Those packages are tied to one Node version and disappear when Node changes.
- Do not add `npm` entries to the Brewfile. `os/mac/brew/update.sh` dumps with `--no-npm`, and `brew bundle` runs npm with a sanitized `PATH` that breaks mise's npm wrapper.
- `etc/.default-npm-packages` (linked to `~/.default-npm-packages`) is intentionally empty. mise would install its entries into each new Node version, creating a second list.

### Custom completions

- `shell/zsh/completions/`: Handcrafted completions, tracked in git.
- `shell/zsh/completions/generated/`: Tool-generated completions, not tracked as completion payloads (directory is kept with `.gitkeep`).

Use tracked completions for maintained wrappers (for example `_dotfiles`, `_brew`) and generated completions for ephemeral/refreshable outputs from tooling.
