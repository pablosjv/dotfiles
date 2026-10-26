#!/usr/bin/env sh

set -e

DOTFILES_ROOT=$(pwd -P)
# shellcheck source=../../scripts/tools
. "$DOTFILES_ROOT/scripts/tools"

if ! command -v pi >/dev/null 2>&1; then
    warning "pi not found; skipping Pi extension install"
    exit 0
fi

# Managed Pi packages. `pi install` is idempotent and updates settings.json.
PI_PACKAGES="
npm:pi-web-access@0.37.0
npm:@juicesharp/rpiv-ask-user-question@2.12.0
npm:@juicesharp/rpiv-todo@2.12.0
npm:pi-subagents@0.76.1
npm:pi-background-tasks@2.6.9
npm:pi-lens@4.3.0
npm:pi-powerline-footer@0.19.1
"

info "Installing Pi packages..."
for package in $PI_PACKAGES; do
    info "pi install $package"
    PI_SKIP_VERSION_CHECK=1 pi install "$package"
done

success "Pi packages installed"
