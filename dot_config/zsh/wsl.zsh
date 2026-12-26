
# WSL : for Windows Subsystem for Linux

# '^a' copy-line() - 入力中の文字列をコピー
# [TODO]
# wayland, wsl のみ wl-copy を install
# xfce は wl-copy を使えないよう……

copy-line() {
    if (( $+commands[wl-copy] )); then
        print -rn -- "$BUFFER" | wl-copy && BUFFER=''
    elif (( $+commands[xclip] )) && [[ -n "$DISPLAY" ]]; then
        print -rn -- "$BUFFER" | xclip -selection clipboard && BUFFER=''
    fi

    zle reset-prompt
}

zle -N copy-line
bindkey '^a' copy-line

# WSL のみ
[[ -z "$WSL_DISTRO_NAME" ]] && return 1

alias start=explorer.exe

# }}}

# WSL Ubuntu のみ
[[ "$WSL_DISTRO_NAME" != "Ubuntu-24.04" ]] && return 1

### add Homebrew {{{

if [[ -x /home/linuxbrew/.linuxbrew/bin/brew ]]; then
    eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
else
    echo "Homebrew が見つかりません。インストールします..."

    sudo apt update
    sudo apt install -y build-essential procps curl file git
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
fi

# }}}
### add Starship {{{

if [[ ! -a /usr/local/bin/starship ]]; then
    echo "Starship が見つかりません。インストールします..."

    curl -sS https://starship.rs/install.sh | sh

    if command -v starship >/dev/null 2>&1; then
        :
    else
        warn "  FAILED TO INSTALL: Starship"
        echo
    fi
fi

### }}}

