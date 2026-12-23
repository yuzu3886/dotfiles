export LANG="en_US.UTF-8"
export LC_COLLATE="C"

export EDITOR="nvim"
export VISUAL="${EDITOR}"

export XDG_CONFIG_HOME="${HOME}/.config"
export XDG_CACHE_HOME="${HOME}/.cache"
export XDG_DATA_HOME="${HOME}/.local/share"
export XDG_STATE_HOME="${HOME}/.local/state"

export RUSTUP_HOME="${XDG_DATA_HOME}/rustup"
export CARGO_HOME="${XDG_DATA_HOME}/cargo"

typeset -U path
path=(
  "${CARGO_HOME}/bin"
  "${HOME}/go/bin"
  "${HOME}/.local/bin"
  ${path}
)

if [[ -x /opt/homebrew/bin/brew ]]; then
  () {
    local brew="/opt/homebrew/bin/brew"
    local cache="${XDG_CACHE_HOME}/zsh/brew_shellenv.zsh"
    if [[ ! -f "${cache}" || "${brew}" -nt "${cache}" ]]; then
      mkdir -p "${cache:h}"
      "${brew}" shellenv > "${cache}"
    fi
    source "${cache}"
  }
fi

if [[ -z "${SSH_AUTH_SOCK}" && -n "${XDG_RUNTIME_DIR}" ]]; then
  export SSH_AUTH_SOCK="${XDG_RUNTIME_DIR}/ssh-agent.socket"
fi
