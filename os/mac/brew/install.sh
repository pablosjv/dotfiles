#!/usr/bin/env sh

DOTFILES_ROOT=$(pwd -P)
# shellcheck source=../../../scripts/tools
. "$DOTFILES_ROOT/scripts/tools"

[ "$(uname -s)" != "Darwin" ] && exit 0
if ! command -v brew >/dev/null 2>&1; then
    info "Installing Homebrew"
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    command -v brew >/dev/null 2>&1 || fail "brew not found after the Homebrew install."
fi

if ! brew bundle check --global --verbose 2>&1; then
    info "Installing Homebrew packages from Brewfile"
    brew bundle install \
        --verbose \
        --global \
        --no-upgrade
fi

# brew bundle install no longer accepts --cleanup. Remove the packages that are not in the Brewfile.
info "Removing Homebrew packages that are not in the Brewfile"
brew bundle cleanup --global --force
