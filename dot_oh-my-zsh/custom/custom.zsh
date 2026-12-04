ZSH_THEME="gruvbox"
SOLARIZED_THEME="dark"

autoload -Uz compinit && compinit

# fzf
[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh
source <(fzf --zsh)

export PATH="/usr/local/opt/python/libexec/bin:$PATH"
export PATH="$HOME/bin:$PATH"
export PATH="${PATH}:${HOME}/.krew/bin"

# pipx
export PATH="$PATH:/Users/tranta/.local/bin"
autoload -U bashcompinit
bashcompinit

# aliases
alias curl='noglob curl'

# runtimes: ruby, node, python and friends. Replaces chruby, whose auto.sh
# hooked chpwd on .ruby-version; mise hooks chpwd too, so running both raced on
# every cd. mise also reads mise.toml, which is how our repos pin.
# Guarded because run_once_30 is what installs mise, and this file is sourced
# before that on a fresh machine.
command -v mise >/dev/null && eval "$(mise activate zsh)"

# tenv
export TENV_AUTO_INSTALL=true
export TF_PLUGIN_CACHE_DIR=~/.terraform.d/plugin-cache
export TF_PLUGIN_CACHE_MAY_BREAK_DEPENDENCY_LOCK_FILE=true

# 1Password completion
eval "$(op completion zsh)"; compdef _op op

# Fix resolving the main branch
function git_main_branch() {
  def=`git remote show origin | sed -n '/HEAD branch/s/.*: //p'`
  echo $def
}
#
# The following lines have been added by Docker Desktop to enable Docker CLI completions.
fpath=(/Users/tranta/.docker/completions $fpath)
autoload -Uz compinit
compinit
# End of Docker CLI completions
