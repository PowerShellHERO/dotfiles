
# WSL : for Windows Subsystem for Linux

# WSL のみ
[[ -z "$WSL_DISTRO_NAME" ]] && return 1

alias start=explorer.exe

# '^a' copy-line {{{

function copy-line() {
    echo -n $BUFFER | wl-copy
    BUFFER=''
    zle reset-prompt
}

zle -N copy-line
bindkey '^a' copy-line # 入力中の文字列をコピー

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

