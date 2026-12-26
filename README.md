
```sh
curl -fsSL https://raw.githubusercontent.com/PowerShellHERO/dotfiles/refs/heads/main/install.sh | bash
```

  and

```sh
source ~/.zshenv
source ~/.config/zsh/.zshrc
```

  You can run it all at once.

```sh
curl -fsSL https://raw.githubusercontent.com/PowerShellHERO/dotfiles/refs/heads/main/install.sh | bash
source ~/.zshenv
source ~/.config/zsh/.zshrc
```

　WSL で IME が欲しい時

```sh
cp /mnt/c/Users/<cat>/Desktop/src/spzenhan.exe ~/.local/bin/
```


　minimal config for root

```bash
curl -fsSL https://raw.githubusercontent.com/PowerShellHERO/dotfiles/main/minimal.sh | bash
```


## mozc はまとめてポイ

```sh
chezmoi add --encrypt ~/.config/mozc/*
git add -A
git commit -m '📦: mozc はまとめてポイ'
```

## 後でやる

*   chezmoi の ~/.config/chezmoi のコピーが必要
*   chmod 600 ~/.config/chezmoi/key.txt

pkill fcitx5
chezmoi init --apply https://github.com/PowerShellHERO/dotfiles.git

　mozc の反映には `fcitx5 -dr` が必要。(-d background, -r 再起動)

　ていうか reboot が必要だ……。

　`fcitx -dr >/dev/null 2>&1` 推奨。GUI から設定を開いた時などに，
debugprint が terminal を侵食する。


