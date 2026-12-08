# env.nu: runs before config.nu. Environment + generated tool integrations.
# Integrations are regenerated each start into the user vendor-autoload dir
# (~/.local/share/nushell/vendor/autoload), which nu sources AFTER config.nu,
# in file-name order: fzf (10) must load before atuin (20) so atuin owns Ctrl-R.

# PATH (nu may be started directly from the terminal, without fish's env)
use std/util "path add"
path add "/usr/local/bin"
path add ($env.HOME | path join ".cargo/bin")
path add ($env.HOME | path join ".local/bin")
$env.PATH = ($env.PATH | uniq)

$env.EDITOR = "nvim"
$env.VISUAL = "nvim"

# carapace: fall back to fish/zsh/bash completions for commands it doesn't know
$env.CARAPACE_BRIDGES = "fish,zsh,bash"

# fzf (same behaviour as fish): fd for listing, previews via bat/eza
let fd = if (which fd | is-not-empty) { "fd" } else if (which fdfind | is-not-empty) { "fdfind" } else { null }
if $fd != null {
    $env.FZF_DEFAULT_COMMAND = $"($fd) --type f --hidden --follow --exclude .git"
    $env.FZF_CTRL_T_COMMAND = $"($fd) --hidden --follow --exclude .git"
    $env.FZF_ALT_C_COMMAND = $"($fd) --type d --hidden --follow --exclude .git"
}
let bat = if (which bat | is-not-empty) {
    "bat --style=numbers --color=always --line-range :200"
} else if (which batcat | is-not-empty) {
    "batcat --style=numbers --color=always --line-range :200"
} else { "head -100" }
$env.FZF_DEFAULT_OPTS = "--height=40% --layout=reverse --border --info=inline --cycle --bind=ctrl-/:toggle-preview"
$env.FZF_CTRL_T_OPTS = $"--preview 'test -d {} && eza --tree --level=2 --color=always --icons=always {} || ($bat) {}'"
$env.FZF_ALT_C_OPTS = "--preview 'eza --tree --level=2 --color=always --icons=always {}'"
$env.FZF_CTRL_R_COMMAND = ""   # Ctrl-R belongs to atuin

# Generate integrations (skipped quietly when a tool is missing)
let autoload = ($nu.data-dir | path join "vendor/autoload")
mkdir $autoload
if (which fzf | is-not-empty) { fzf --nushell | save -f ($autoload | path join "10-fzf.nu") }
if (which atuin | is-not-empty) { atuin init nu | save -f ($autoload | path join "20-atuin.nu") }
if (which zoxide | is-not-empty) { zoxide init nushell --cmd cd | save -f ($autoload | path join "30-zoxide.nu") }
if (which carapace | is-not-empty) { carapace _carapace nushell | save -f ($autoload | path join "40-carapace.nu") }
if (which starship | is-not-empty) { starship init nu | save -f ($autoload | path join "50-starship.nu") }
