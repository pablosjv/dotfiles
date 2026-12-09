#!/usr/bin/env bash

[ "$(uname -s)" != "Darwin" ] && exit 0

DOTFILES_ROOT=$(pwd -P)
# shellcheck source=../../../scripts/tools
. "$DOTFILES_ROOT/scripts/tools"

info "Update Brewfile"
# VSCode extension sync is disabled (see Brewfile.vscode): --no-vscode
# npm globals are managed by mise (tools/mise/config.toml): --no-npm
brew bundle dump \
    --force \
    --install \
    --no-vscode \
    --no-go \
    --no-npm \
    --no-restart \
    --global

info "Filtering Brewfile"
"$DOTFILES_ROOT/scripts/brew" bundle-clean

info "Cleaning up"
brew bundle cleanup --global --force --zap
brew cleanup --prune=all
success "Done"
