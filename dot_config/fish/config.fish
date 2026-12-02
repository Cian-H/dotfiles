set -U fish_greeting

if status is-interactive
    # --- Vi Mode Settings ---
    fish_vi_key_bindings
    set fish_cursor_default block blink
    set fish_cursor_insert line blink
    set fish_cursor_replace_one underscore blink
    set fish_cursor_visual block

    # --- Plugin Initializations ---
    set -gx CARAPACE_BRIDGES 'zsh,fish,bash,inshellisense'
    if type -q carapace
        carapace _carapace fish | source
    end

    if type -q starship
        starship init fish | source
    end

    if type -q atuin
        atuin init fish | source

        # Keep the existing '?' shortcut for Atuin's inline AI mode.
        function _atuin_ai_question_mark
            set -l buf (commandline -b)
            if test -z "$buf" -o "$buf" = "?"
                commandline -r ""
                set -l output (atuin ai inline --hook 3>&1 1>&2 2>&3 | string collect)
                if string match --quiet '__atuin_ai_print__:*' "$output"
                    echo (string replace "__atuin_ai_print__:" "" -- "$output" | string collect)
                    commandline -f repaint
                else if test "$output" = "__atuin_ai_cancel__"
                    commandline -f repaint
                else if string match --quiet '__atuin_ai_execute__:*' "$output"
                    commandline -r (string replace "__atuin_ai_execute__:" "" -- "$output" | string collect)
                    commandline -f repaint
                    commandline -f execute
                else if string match --quiet '__atuin_ai_insert__:*' "$output"
                    commandline -r (string replace "__atuin_ai_insert__:" "" -- "$output" | string collect)
                    commandline -f repaint
                else if test -n "$output"
                    commandline -r "$output"
                    commandline -f repaint
                else
                    commandline -f repaint
                end
            else
                commandline -i "?"
            end
        end
        bind "?" _atuin_ai_question_mark
    end

    if type -q navi
        navi widget fish | source
    end

    if type -q direnv
        direnv hook fish | source
    end

    if type -q rbw
        rbw gen-completions fish | source
    end

end
