# mise first: starship, zoxide, fzf etc. are installed by mise
eval "$(mise activate zsh)"
eval "$(starship init zsh)"

# Alias
alias j="z"
alias vi="nvim"
alias cx="codex"
alias cc="claude"
cw() { (cd ~/workspace && claude agents --cwd ~/workspace --add-dir ~/workspace "$@") }
alias gof="onefetch"
# 3.x renamed --no-color-palette; the Intel Mac is pinned to 2.20 (config.intel.toml)
onefetch() {
  local flag=--no-color-blocks
  [[ $MISE_ENV == *intel* ]] && flag=--no-color-palette
  command onefetch $flag "$@"
}
alias glr="git pull --rebase"
alias myip="ipconfig getifaddr en0"
alias cfonts="system_profiler SPFontsDataType >> fonts.txt"

# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
plugins=(
  git
  zsh-autosuggestions
  zsh-syntax-highlighting
)
source $ZSH/oh-my-zsh.sh

# Onefetch: show repo info when entering a new repository
# chpwd covers cd, z, pushd/popd; -t 1 skips non-tty shells (e.g. agent tool shells)
last_repository=
check_directory_for_new_repository() {
	[[ -t 1 ]] || return
	local current_repository=$(git rev-parse --show-toplevel 2> /dev/null)

	if [[ -n $current_repository && $current_repository != $last_repository ]]; then
		onefetch
	fi
	last_repository=$current_repository
}
autoload -Uz add-zsh-hook
add-zsh-hook chpwd check_directory_for_new_repository
check_directory_for_new_repository

# WSL (WezTerm on Windows): report the cwd via OSC 7 so new splits/tabs open in the same directory.
# kitty on the Mac tracks it through its own shell integration.
if [[ -n $WSL_DISTRO_NAME ]]; then
  __report_cwd() { printf '\e]7;file://%s%s\e\\' "$HOST" "${PWD// /%20}" }
  add-zsh-hook precmd __report_cwd
fi

# Zoxide
eval "$(zoxide init zsh --hook pwd)"

# Check the weather
tq() {
  local location="${1:-chengdu}"
  curl "wttr.in/${location}"
}

# fzf
# Set up fzf key bindings and fuzzy completion
eval "$(fzf --zsh)"

# git branch commands: with args, pass through to git; without, pick via fzf
# (local branches, recent commit first, current branch excluded)
__gbr_pick() {
  git branch --sort=-committerdate --format='%(refname:short)' 2>/dev/null \
    | grep -vx "$(git branch --show-current)" \
    | fzf --height 40% --reverse --border \
          --preview 'git log --oneline --graph --color=always -20 {}' "$@"
}
__gbr_delete() {
  local flag=$1; shift
  if (( $# )); then
    git branch "$flag" "$@"
    return
  fi
  local branches
  branches=$(__gbr_pick --multi) || return
  [[ -z $branches ]] && return
  git branch "$flag" ${(f)branches}
}

unalias gco gbd gbD 2>/dev/null
gco() {
  if (( $# )); then
    git checkout "$@"
    return
  fi
  local branch
  branch=$(__gbr_pick) || return
  [[ -z $branch ]] && return
  git switch "$branch"
}
gbd() { __gbr_delete -d "$@"; }
gbD() { __gbr_delete -D "$@"; }

# Keybindings
## autosuggest
bindkey '^[[Z' autosuggest-accept  # shift+tab

# kitty-only: ssh via kitten (ships terminfo)
[[ $TERM == xterm-kitty ]] && alias ssh="kitten ssh"

# Only sessions started under ~/workspace may enter agent view (left arrow, /bg, --bg).
# leftArrowOpensAgents is global-only, so it can't be scoped to a directory.
claude() {
  local -a off
  [[ $PWD/ == $HOME/workspace/* ]] || off=(CLAUDE_CODE_DISABLE_AGENT_VIEW=1)
  env $off claude "$@"
  local rc=$?
  # restore kitty's keyboard protocol after Claude Code exits
  [[ $TERM == xterm-kitty ]] && printf '\e[<100u' >/dev/tty
  return $rc
}
