# fzf key bindings + defaults (fzf >= 0.48 ships its own fish integration).
#   Ctrl-T  insert file/dir path(s) at the cursor (Tab to multi-select)
#   Alt-C   cd into a subdirectory
#   Ctrl-R  is NOT fzf here: atuin rebinds it later in config.fish (conf.d loads first)
# Existing custom binds kept: Ctrl-F (file + preview), Ctrl-P (fzf over fish history).
status is-interactive; or return
type -q fzf; or return

# Find files with fd (Debian names it fdfind); respects .gitignore, shows dotfiles, skips .git
set -l fd_cmd
if type -q fd
    set fd_cmd fd
else if type -q fdfind
    set fd_cmd fdfind
end
if test -n "$fd_cmd"
    set -gx FZF_DEFAULT_COMMAND "$fd_cmd --type f --hidden --follow --exclude .git"
    set -gx FZF_CTRL_T_COMMAND "$fd_cmd --hidden --follow --exclude .git"
    set -gx FZF_ALT_C_COMMAND "$fd_cmd --type d --hidden --follow --exclude .git"
end

# Previews: bat (Debian: batcat) if installed, else head; eza tree for directories
set -l bat_cmd 'head -100'
if type -q bat
    set bat_cmd 'bat --style=numbers --color=always --line-range :200'
else if type -q batcat
    set bat_cmd 'batcat --style=numbers --color=always --line-range :200'
end

set -gx FZF_DEFAULT_OPTS "--height=40% --layout=reverse --border --info=inline --cycle --bind=ctrl-/:toggle-preview"
set -gx FZF_CTRL_T_OPTS "--preview 'test -d {} && eza --tree --level=2 --color=always --icons=always {} || $bat_cmd {}'"
set -gx FZF_ALT_C_OPTS "--preview 'eza --tree --level=2 --color=always --icons=always {}'"

fzf --fish | source
