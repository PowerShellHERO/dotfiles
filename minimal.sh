#!/usr/bin/env bash
set -euo pipefail

# root 用に，最低限の設定ファイル (vim, bash) を配置する
# curl -fsSL https://raw.githubusercontent.com/PowerShellHERO/dotfiles/main/minimal.sh | bash

## 仕様
## 設定ファイル `.config/...` が存在しないなら github から DL
## root でも /root/.config/... を作成
## そこから symlink を root に作成

## 備考
# usr が起動した時，設定ファイルの所有者も権限も usr に。
# usr 起動時は、symlink 作成時に sudo の認証を求める。
# root から直接起動した場合は /root 内で完結。

main() {
    # Target user
    if [ "$EUID" -eq 0 ] && [ -n "${SUDO_USER:-}" ] && [ "$SUDO_USER" != root ]; then
        TARGET_USER="$SUDO_USER"
    else
        TARGET_USER="$(id -un)"
    fi

    TARGET_HOME="$(getent passwd "$TARGET_USER" | cut -d: -f6)"
    TARGET_UID="$(id -u "$TARGET_USER")"
    TARGET_GID="$(id -g "$TARGET_USER")"

    CONFIG_DIR="$TARGET_HOME/.config"
    REPO_URL="https://raw.githubusercontent.com/PowerShellHERO/dotfiles/main/dot_config"

    setup "$REPO_URL/vim/vimrc"        "$CONFIG_DIR/vim/vimrc"     "/root/.vimrc"
    setup "$REPO_URL/bash/dot_bashrc"  "$CONFIG_DIR/bash/.bashrc"  "/root/.bashrc"
    setup "$REPO_URL/bash/dot_inputrc" "$CONFIG_DIR/bash/.inputrc" "/root/.inputrc"
}

# root ならそのまま、そうでなければ sudo で実行
as_root() {
    if [ "$EUID" -eq 0 ]; then
        "$@"
    elif command -v sudo >/dev/null 2>&1; then
        sudo "$@"
    else
        echo "error: root 権限も sudo も無い" >&2
        exit 1
    fi
}

# setup <URL> <config file> <symlink destination>
setup() {
    local url="$1" src="$2" link="$3"
    local dir tmp
    dir="$(dirname "$src")"

    # ~/.config と dir を実行者の所有に
    mkdir -p "$dir"
    if [ "$EUID" -eq 0 ]; then
        chown "$TARGET_UID:$TARGET_GID" "$CONFIG_DIR" "$dir"
    fi

    # Download if missing
    if [ ! -e "$src" ]; then
        echo ""
        echo "download: github -> $src"
        tmp="$(mktemp "${src}.XXXXXX")"
        if curl -fsSL "$url" -o "$tmp"; then
            chmod 644 "$tmp"
            if [ "$EUID" -eq 0 ]; then
                chown "$TARGET_UID:$TARGET_GID" "$tmp"
            fi
            mv "$tmp" "$src"
        else
            rm -f "$tmp"
            echo "failed: $url" >&2
            exit 1
        fi
    fi

    as_root ln -sfnT "$src" "$link"
    echo "link    : $link -> $src"
}

main "$@"


