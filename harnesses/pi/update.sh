#!/usr/bin/env sh
#
# Move each npm package in settings.json to the newest exact version.
# `pi update --extensions` skips the packages that have an exact version.

set -e

DOTFILES_ROOT=$(pwd -P)
# shellcheck source=../../scripts/tools
. "$DOTFILES_ROOT/scripts/tools"

if ! command -v pi >/dev/null 2>&1; then
    warning "pi not found; skipping Pi package update"
    exit 0
fi

SETTINGS="${PI_CODING_AGENT_DIR:-$HOME/.pi/agent}/settings.json"

sources=$(jq -r '.packages[] | if type == "object" then .source else . end | select(startswith("npm:"))' "$SETTINGS")

for source in $sources; do
    # Remove the version, but keep the "@" of a scope.
    name=$(printf '%s\n' "${source#npm:}" | sed 's|@[^@/]*$||')
    version=$(npm view "$name" version)
    if [ "$source" != "npm:$name@$version" ]; then
        info "$source -> $version"
        pi install "npm:$name@$version"
    fi
done

# This command updates the git packages.
pi update --extensions

# Pi writes the file with an indent of 2. Restore the indent of this repository.
# Write through the link, because `mv` replaces the link with a file.
formatted=$(jq --indent 4 . "$SETTINGS")
printf '%s\n' "$formatted" >"$SETTINGS"

success "Pi packages updated"
