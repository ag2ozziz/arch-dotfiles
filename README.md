# arch-dotfiles

我的 Arch Linux 终端环境配置：**Ghostty + zsh + Starship**，Catppuccin Frappé 配色，深紫渐变提示符。

> 这套配置不是抄来的主题，是按自己的使用习惯一点点调出来的：去掉了不需要的模块、
> 压暗了配色、缩短了提示符长度。每个改动的原因都写在下面的「设计说明」里。

## 效果

```
ag2o   docs  ▶▶▶▶▶
```

- 背景：深紫 `#1A0B2E`（与提示符第一段同色，过渡自然）
- 提示符：6 段紫色渐变，从深到浅
- 文字：纯白，配合紫罗兰色提示符文字

## 包含内容

| 文件 | 说明 |
|---|---|
| `config/starship.toml` | 提示符配置：6 段渐变、无时间、路径只显示最后一级 |
| `config/ghostty` | Ghostty 终端：Catppuccin Frappé 主题、JetBrainsMono Nerd Font |
| `config/zshrc` | shell 初始化、代理开关、常用别名 |
| `install.sh` | 一键安装（含依赖检查、备份、软链接） |
| `docs/problems.md` | 排障记录：遇到过的真实问题与判断依据 |
| `docs/case-proxy-routing.md` | 案例：跨境线路绕行导致的速度异常，完整诊断过程 |

## 安装

```bash
git clone https://github.com/ag2ozziz/arch-dotfiles.git
cd arch-dotfiles
bash install.sh
```

脚本会：

1. 检查 `zsh` / `starship` / `ghostty` 是否安装，缺了会问你要不要装
2. 检查 Nerd Font（没有的话图标会变方块）
3. **备份**已有配置到 `~/.dotfiles-backup/<时间戳>/`
4. 用软链接指向仓库里的文件（改仓库即生效，无需复制）

## 设计说明

### 为什么提示符只用 6 段

Starship 默认模板有十几段，实际只会让提示符变长、挤占输入空间。
这套只保留：用户名 → 目录 → git → 语言 → docker → （结尾箭头）。

### 为什么路径只显示最后一级

`~/.config/ghostty/config` 这种路径在提示符里毫无信息量。
`truncation_length = 1` 只显示当前目录名，需要完整路径时敲 `pwd`。

### 为什么去掉时间模块

时间在提示符里几乎没被看过，但它占 8 个字符，而且破坏渐变的完整性。

### 为什么用渐变而不是单色

单色块看起来平淡，渐变的视觉引导性更强——从左到右由深到浅，
眼睛自然落在最右侧的输入位置。

## 依赖

- [Ghostty](https://ghostty.org/) ≥ 1.0（终端）
- [Starship](https://starship.rs/) ≥ 1.0（提示符）
- [JetBrainsMono Nerd Font](https://www.nerdfonts.com/)（图标）
- zsh ≥ 5.8

## 兼容性

在 Arch Linux + GNOME 51 + Wayland 下测试。

理论上适用于任何能用 Ghostty 的 Linux 发行版；如果不使用 Ghostty，
`config/starship.toml` 和 `config/zshrc` 仍然通用。

## 许可

MIT
