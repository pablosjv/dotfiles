#!/usr/bin/env bash

DOTFILES_ROOT=$(pwd -P)
# shellcheck source=../../scripts/tools
. "$DOTFILES_ROOT/scripts/tools"

# Kiri bundles the docker CLI. The scripts do not load exports.sh, so add its folder here.
export PATH="$HOME/.kiri/bin:$PATH"

# Install Completions
if command -v docker >/dev/null 2>&1; then
    info "Installing docker completions"
    docker completion zsh >"$ZSH_GENERATED_COMPLETIONS/_docker"
    success "docker completions installed."
else
    warning "docker command not found. Skipping completion installation."
fi
