zsh_plugins=(subnixr/minimal)
oh_my_zsh_plugins=(zsh-fzf-history-search)

includes=(
  $HOME/.bun/_bun
  $HOME/.zgenom/zgenom.zsh
)

path=(
  $HOME/.bin
  $HOME/.bun/bin
  $HOME/.fzf/bin
  $HOME/.local/bin
  $path
)

_fzf_compgen_path() {
  rg --files --hidden --glob '!.git'
}

eval "$(fzf --zsh)"

unset HISTFILESIZE

export EDITOR="nvim"
export FZF_COMPLETION_TRIGGER="**"
export FZF_DEFAULT_COMMAND="rg --files --hidden --glob '!.git'"
export FZF_DEFAULT_OPTS="--exact --inline-info"
export GREP_COLORS="mt=1;32"
export HISTDUP=erase
export HISTFILE=~/.zsh_history
export HISTSIZE=10000000
export SAVEHIST=10000000
export VISUAL="nvim"
export ZGEN_RESET_ON_CHANGE=("$HOME/.zshrc")

# over ssh the terminal answers neovim's startup queries too late: it warns
# (E1568) and the late answers land in the buffer. See :help 'ttyfast'
[ -n "$SSH_CONNECTION" ] && export NVIM_NOTTYFAST=1

setopt appendhistory
setopt incappendhistory
setopt sharehistory

alias grep="grep --color=auto"
alias ls="eza --group-directories-first --git"
alias v="nvim"

bindkey -e

for i in "${includes[@]}"; do
  [ -f "$i" ] && source "$i"
done

zgenom autoupdate

if ! zgenom saved; then
  for i in "${zsh_plugins[@]}"; do
    zgenom load "$i"
  done

  for i in "${oh_my_zsh_plugins[@]}"; do
    zgenom ohmyzsh plugins "$i"
  done

  zgenom save
fi

source "$HOME/.bin/utilities/env"

if is_macos; then
  path=(
    $HOME/Library/Android/sdk/emulator
    $HOME/Library/Android/sdk/platform-tools
    /opt/homebrew/bin
    /opt/homebrew/opt/node@22/bin
    $path
  )

  fpath=(
    /opt/homebrew/share/zsh/site-functions
    $fpath
  )

  export ANDROID_HOME="$HOME/Library/Android/sdk"
  export HOMEBREW_NO_ENV_HINTS=1
  export JAVA_HOME="/Library/Java/JavaVirtualMachines/zulu-17.jdk/Contents/Home"
  export MANPATH="/usr/local/opt/coreutils/libexec/gnuman:$MANPATH"

  eval "$(brew shellenv)"
fi

if is_wsl; then
  if command -v usbipd.exe &>/dev/null; then
    yubikey_busid=$(usbipd.exe list 2>/dev/null | awk 'tolower($2) ~ /^1050:/ { gsub(/\r/, "", $1); print $1; exit }')

    if [[ -n "$yubikey_busid" ]]; then
      usbipd.exe attach --wsl --busid "$yubikey_busid" &>/dev/null || true
    fi

    unset yubikey_busid
  fi
fi

if (is_macos || is_wsl) && command -v gpgconf &>/dev/null; then
  export SSH_AUTH_SOCK="$(gpgconf --list-dirs agent-ssh-socket)"

  if [[ -t 0 && -t 1 ]]; then
    export GPG_TTY="$(tty)"
    command -v gpg-connect-agent &>/dev/null &&
      gpg-connect-agent updatestartuptty /bye &>/dev/null
  fi
fi
