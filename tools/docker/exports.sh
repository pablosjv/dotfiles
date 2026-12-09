#!/usr/bin/env bash

# Kiri container runtime: bundled docker CLI (+ compose/buildx plugins) and kiri CLI.
# Move to the front so it wins over stale docker binaries (e.g. /usr/local/bin/docker),
# even if Kiri's installer already appended it in ~/.zprofile.
if [ -d "$HOME/.kiri/bin" ]; then
    _kiri_path=":$PATH:"
    _kiri_path="${_kiri_path//:$HOME\/.kiri\/bin:/:}"
    _kiri_path="${_kiri_path#:}"
    export PATH="$HOME/.kiri/bin:${_kiri_path%:}"
    unset _kiri_path
fi
