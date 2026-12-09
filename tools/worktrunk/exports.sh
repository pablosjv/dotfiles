#!/usr/bin/env zsh

# Worktrunk shell integration: lets `wt switch` cd the current shell, plus completions.
if command -v wt >/dev/null 2>&1; then
    eval "$(wt config shell init zsh)"
fi
