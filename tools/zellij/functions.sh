#!/usr/bin/env zsh

# Give Zellij panes useful fallback titles. Applications that emit their own
# terminal title sequence (for example, editors) still override these titles.
if [[ -n ${ZELLIJ:-} ]]; then
    _zellij_pane_title() {
        printf '\033]2;%s\007' "$1"
    }

    _zellij_pane_title_context() {
        local root context
        root=$(git rev-parse --show-toplevel 2>/dev/null)
        context=${root:t}
        _zellij_pane_title "${context:-${PWD:t}} · $1"
    }

    _zellij_pane_title_prompt() {
        _zellij_pane_title_context zsh
    }

    _zellij_pane_title_command() {
        local -a words
        local word command_name

        # preexec receives the command line; use its leading command as a
        # concise fallback for programs that do not set their own title.
        # shellcheck disable=SC2206,SC2296 # Zsh's ${(z)...} performs shell-aware splitting.
        words=(${(z)1})
        for word in "${words[@]}"; do
            case "$word" in
            [[:alpha:]_][[:alnum:]_]*=*) continue ;;
            *)
                command_name=${word:t}
                break
                ;;
            esac
        done

        _zellij_pane_title_context "${command_name:-zsh}"
    }

    autoload -Uz add-zsh-hook
    add-zsh-hook precmd _zellij_pane_title_prompt
    add-zsh-hook preexec _zellij_pane_title_command
fi
