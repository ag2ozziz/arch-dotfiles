#!/usr/bin/env bash
# Arch Linux 终端环境一键安装
# 用法：bash install.sh
# 做的事：安装依赖 → 备份旧配置 → 建立软链接 → 检查字体

set -uo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

info()  { printf '\033[34m==>\033[0m %s\n' "$*"; }
ok()    { printf '\033[32m  ✓\033[0m %s\n' "$*"; }
warn()  { printf '\033[33m  !\033[0m %s\n' "$*"; }

# ---------- 1. 依赖 ----------
info "检查依赖"
missing=()
for pkg in zsh starship ghostty; do
  command -v "$pkg" >/dev/null 2>&1 || missing+=("$pkg")
done

if ((${#missing[@]})); then
  warn "缺少：${missing[*]}"
  if command -v pacman >/dev/null 2>&1; then
    read -r -p "用 pacman 安装这些包？[y/N] " ans
    if [[ "${ans,,}" == "y" ]]; then
      sudo pacman -S --needed --noconfirm zsh starship ghostty
    fi
  fi
else
  ok "zsh / starship / ghostty 都已安装"
fi

# ---------- 2. 字体 ----------
info "检查 Nerd Font"
if fc-list 2>/dev/null | grep -qi "JetBrainsMono Nerd Font"; then
  ok "JetBrainsMono Nerd Font 已安装"
else
  warn "未找到 JetBrainsMono Nerd Font，图标会显示成方块"
  warn "安装：sudo pacman -S ttf-jetbrains-mono-nerd"
fi

# ---------- 3. 备份并链接 ----------
link() {
  local src="$1" dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [[ -e "$dst" && ! -L "$dst" ]]; then
    mkdir -p "$BACKUP"
    mv "$dst" "$BACKUP/"
    warn "已备份旧文件：$dst → $BACKUP/"
  fi
  ln -sfn "$src" "$dst"
  ok "$dst → $src"
}

info "链接配置文件"
link "$REPO/config/starship.toml" "$HOME/.config/starship.toml"
link "$REPO/config/ghostty"       "$HOME/.config/ghostty/config"
link "$REPO/config/zshrc"         "$HOME/.zshrc"

# ---------- 4. 完成 ----------
info "完成"
echo
echo "  1. 新开一个终端看效果"
echo "  2. 如果提示符没变，执行：exec zsh"
echo "  3. 旧配置备份在：$BACKUP"
echo
echo "  想撤销：rm ~/.config/starship.toml ~/.config/ghostty/config ~/.zshrc"
echo "          再把 $BACKUP 里的文件移回去"
