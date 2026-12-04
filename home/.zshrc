zmodload -F zsh/files b:zf_mkdir

zf_mkdir -p \
  "${XDG_CACHE_HOME}/zsh" \
  "${XDG_DATA_HOME}/zsh/completions" \
  "${XDG_STATE_HOME}/zsh"

if (( $+commands[rustup] )); then
  () {
    local dir="${XDG_DATA_HOME}/zsh/completions"
    if [[ ! -f "${dir}/_rustup" || "${commands[rustup]}" -nt "${dir}/_rustup" ]]; then
      rustup completions zsh > "${dir}/_rustup"
      rustup completions zsh cargo > "${dir}/_cargo"
      rm -f "${XDG_CACHE_HOME}/zsh/zcompdump"
    fi
  }
fi

typeset -U fpath

fpath=(
  "${XDG_DATA_HOME}/zsh/functions"
  "${XDG_DATA_HOME}/zsh/completions"
  ${fpath}
)

HISTFILE="${XDG_STATE_HOME}/zsh/history"
HISTSIZE=10000
SAVEHIST=10000

setopt hist_ignore_all_dups
setopt hist_ignore_space
setopt hist_reduce_blanks
setopt hist_verify
setopt no_flow_control
setopt prompt_subst
setopt share_history

_update_current_path() {
  local -a parts=(${(s:/:)${(%):-%~}})
  local i

  for (( i = 1; i <= ${#parts} - 2; i++ )); do
    case "${parts[i]}" in
      ('~'|<->) ;;
      (.*) parts[i]="${parts[i][1,2]}" ;;
      (*) parts[i]="${parts[i][1]}" ;;
    esac
  done

  local dir="${(j:/:)parts}"
  [[ "${dir}" == '~'* ]] || dir="/${dir}"
  CURRENT_PATH="[${dir//\%/%%}]"
}

autoload -Uz add-zsh-hook
add-zsh-hook precmd _update_current_path

PROMPT='%B%F{green}${CURRENT_PATH}%f%b %# '

autoload -Uz compinit
() {
  local dump="${XDG_CACHE_HOME}/zsh/zcompdump"
  local -a fresh=(${dump}(N.mh-24))
  if (( ${#fresh} )); then
    compinit -C -d "${dump}"
  else
    compinit -d "${dump}"
    touch "${dump}"
    zcompile "${dump}"
  fi
}

zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'
zstyle ':completion:*' menu select=1

autoload -Uz select-word-style
select-word-style default
zstyle ':zle:*' word-chars " /=;@:{},|."
zstyle ':zle:*' word-style unspecified

bindkey -e

autoload -Uz history-search-end
zle -N history-beginning-search-backward-end history-search-end
zle -N history-beginning-search-forward-end history-search-end
bindkey '^p' history-beginning-search-backward-end
bindkey '^n' history-beginning-search-forward-end

_skim_select_history() {
  local selected="$(history -r -n 1 | sk --reverse)"
  if [[ -n "${selected}" ]]; then
    BUFFER="${selected}"
    CURSOR=${#BUFFER}
  fi
  zle reset-prompt
}
zle -N _skim_select_history
bindkey '^r' _skim_select_history

_skim_cd_repo() {
  local repo="$(ghq list | sk --reverse)"
  if [[ -z "${repo}" ]]; then
    zle redisplay
    return 0
  fi
  repo="$(ghq list -p --exact ${repo})"
  BUFFER="cd ${repo/#$HOME/~}"
  zle accept-line
  zle clear-screen
}
zle -N _skim_cd_repo
bindkey '^]' _skim_cd_repo

[[ -f "${HOME}/.zshrc.local" ]] && source "${HOME}/.zshrc.local"
