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
| `docs/speed-log.md` | 测速日志：同一服务器 24 小时 5 个时间点的实测数据 |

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

## 实现原理

这一节讲「怎么做到的」，照着改就能做出自己的版本。

### 1. 渐变的原理

Starship 的分段配色靠 `format` 里的**两个颜色配对**：

```toml
# 分隔符：fg 是前一段的背景色，bg 是后一段的背景色
[](fg:#1A0B2E bg:#2A1050)\
$directory\
[](fg:#2A1050 bg:#3B1478)\
$git_branch\
```

关键在于**相邻两段共享同一个色值**：

```
段1 背景 #1A0B2E
分隔符 fg=#1A0B2E  bg=#2A1050
段2 背景 #2A1050
```

分隔符左半边画成前一段的颜色、右半边画成后一段的颜色，视觉上就"接"上了。
把 6 段依次串起来，就是一条连续渐变。

> 分隔符是 Nerd Font 的 Powerline 字符：左圆角 `U+E0B6`、右箭头 `U+E0B0`。
> 字体没装 Nerd Font 时会显示成方块。

首尾还要"封口"：

```toml
# 左边起点：只有一个颜色
[](#1A0B2E)\
...
# 右边终点：只填 fg
[ ](fg:#6D28D9)\
```

### 2. 色阶怎么排

6 个色值从深到浅，对应 6 个功能段：

| 段 | 颜色 | 十六进制 |
|---|---|---|
| 用户名 | 深紫黑 | `#1A0B2E` |
| 目录 | 深紫 | `#2A1050` |
| git | 紫 | `#3B1478` |
| 语言（前半） | 亮紫 | `#4C1D95` |
| 语言（后半） | 紫罗兰 | `#5B21B6` |
| docker / 结尾 | 紫霞 | `#6D28D9` |

**改配色只改这 6 个值**，但要同时改两处：

- `format` 里的分隔符配对
- 各模块的 `style = "bg:#xxxxxx"`

批量替换（把旧紫色换成新紫色）：

```bash
sed -i 's/#2E1065/#1A0B2E/g; s/#4C1D95/#2A1050/g' ~/.config/starship.toml
```

### 3. 删掉不想要的模块

两步：

**① 从 `format` 里删掉对应的 `$变量`**

```toml
# 删掉 $time 这一行，以及它前面的分隔符
[](fg:#5B21B6 bg:#6D28D9)\
$time\          ← 删这一行
```

**② 模块段落可以留着**，不引用的模块不会渲染；想彻底禁用就加：

```toml
[time]
disabled = true
```

### 4. 路径只显示最后一级

```toml
[directory]
truncation_length = 1     # 只保留最后 1 级目录
truncation_symbol = "…/"  # 被截断时显示的前缀，可改成 "" 完全隐藏
home_symbol = ""          # 家目录显示为空（不显示 ~）
```

三级目录的效果对比：

```
truncation_length = 1  →  …/default-workspace
truncation_length = 2  →  …/deepseek-harness/default-workspace
truncation_length = 3  →  …/Documents/deepseek-harness/default-workspace
```

### 5. 终端背景和第一段同色

提示符第一段是 `#1A0B2E`，把终端背景也设成这个色，段与背景就融在一起：

```ini
# ~/.config/ghostty/config
background = 1A0B2E
foreground = ffffff
```

如果想让第一段有存在感，背景调暗一档（比如 `#0F0618`）即可。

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
