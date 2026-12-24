zmodload -F zsh/files b:zf_mkdir

zf_mkdir -p \
  "${XDG_CACHE_HOME}/zsh" \
  "${XDG_DATA_HOME}/zsh/completions" \
  "${XDG_STATE_HOME}/zsh"

ZSH_COMPDUMP="${XDG_CACHE_HOME}/zsh/zcompdump"

_gen_completion() {
  local cmd="$1"
  local target="$2"
  shift 2
  (( $+commands[${cmd}] )) || return 0
  local dir="${XDG_DATA_HOME}/zsh/completions"
  local dist="${dir}/${target}"
  if [[ ! -f "${dist}" || "${commands[${cmd}]}" -nt "${dist}" ]]; then
    if "$@" > "${dist}.tmp"; then
      mv -f "${dist}.tmp" "${dist}"
      rm -f "${ZSH_COMPDUMP}"
    else
      rm -f "${dist}.tmp"
    fi
  fi
}

_gen_completion rustup _rustup rustup completions zsh
_gen_completion rustup _cargo rustup completions zsh cargo

unfunction _gen_completion

typeset -U fpath

fpath=(
  "${XDG_DATA_HOME}/zsh/completions"
  "${XDG_DATA_HOME}/zsh/functions"
  ${fpath}
)

autoload -Uz zpk

zpk lo https://github.com/zsh-users/zsh-completions
zpk ll https://github.com/zsh-users/zsh-syntax-highlighting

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

PROMPT='%B%F{green}${ZMX_SESSION:+[zmx:${ZMX_SESSION}]}${CURRENT_PATH}%f%b %# '

autoload -Uz compinit
() {
  local -a fresh=(${ZSH_COMPDUMP}(N.mh-24))
  if (( ${#fresh} )); then
    compinit -C -d "${ZSH_COMPDUMP}"
  else
    compinit -d "${ZSH_COMPDUMP}"
    touch "${ZSH_COMPDUMP}"
    zcompile "${ZSH_COMPDUMP}"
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

_select_history() {
  setopt local_options extended_glob
  local selected="$(history -r 1 | sk --reverse -d '^[[:space:]]*|[[:space:]]+' --with-nth 3..)"
  if [[ -n "${selected}" ]]; then
    local num=${${${=selected}[1]}%\*}
    BUFFER="${history[${num}]:-${selected##[[:space:]]#<->[* ] }}"
    CURSOR=${#BUFFER}
  fi
  zle reset-prompt
}
zle -N _select_history
bindkey '^r' _select_history

_cd_repo() {
  local repo="$(ghq list | sk --reverse --typos)"
  if [[ -z "${repo}" ]]; then
    zle redisplay
    return 0
  fi
  repo="$(ghq list -p --exact ${repo})"
  BUFFER="cd ${repo/#$HOME/~}"
  zle accept-line
  zle clear-screen
}
zle -N _cd_repo
bindkey '^]' _cd_repo

[[ -f "${HOME}/.zshrc.local" ]] && source "${HOME}/.zshrc.local"
