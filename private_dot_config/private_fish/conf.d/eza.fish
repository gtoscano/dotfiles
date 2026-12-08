# eza as ls (interactive shells only; scripts and `command ls` still get real ls).
# Icons need a Nerd Font (ghostty/kitty use Inconsolata LGC Nerd Font).
status is-interactive; or return
type -q eza; or return

function ls --wraps eza --description 'eza instead of ls'
    eza --group-directories-first --icons=auto $argv
end

abbr -a l  "eza -lah --git --icons=auto --group-directories-first"
abbr -a la "eza -la --git --icons=auto --group-directories-first"
abbr -a ll "eza -l --git --icons=auto --group-directories-first"
abbr -a lt "eza --tree --level=2 --icons=auto --group-directories-first"
