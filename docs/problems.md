# 排障记录

真实遇到过的系统与网络问题，按「现象 → 测量 → 判断 → 解决」记录。

写这个文件的原因：**命令会忘，判据不会**。下次遇到同类问题，
看的是「当初凭什么这么判断」，而不是「当时敲了什么」。

---

## 1. 装完 Arch 后网速明显变慢

**现象**：Wi-Fi 图标正常，网页能开但明显慢，下载只有几 MB/s。之前用其他系统时很快。

**测量**

```
iw dev wlo1 link          → VHT-MCS 9 80MHz, 433 Mbps, signal -47 dBm
iw dev wlo1 get power_save → on
ping -c 20 192.168.2.1    → avg 38.7ms, max 124ms, mdev 37.6
```

**判断**

- 链路速率 433Mbps、信号 -47dBm，物理层没问题 → 排除信号/驱动
- 但到网关（局域网内）延迟 38ms、抖动 37ms → **不是带宽问题，是排队/省电**
- `power_save: on` 是关键证据：NetworkManager 默认开启 Wi-Fi 省电，
  数据包被缓冲到信标周期才发送

**解决**

```bash
# /etc/NetworkManager/conf.d/99-wifi-powersave-off.conf
[connection]
wifi.powersave = 2
```

重启 NetworkManager 后：延迟 2.3ms，抖动 0.29ms，吞吐 255 Mbps。

**关键判据**：**到局域网网关的延迟和抖动**。外网延迟高可能是运营商，
但到自家路由器的延迟高，一定是本地链路问题。

---

## 2. 连的是「同名但不同设备」的 AP

**现象**：同一个 SSID，有时快有时慢，信号强度在 59 和 77 之间跳变。

**测量**

```
nmcli -f IN-USE,SSID,BSSID,CHAN,RATE,SIGNAL dev wifi list
→ zzz_5G  62:A6:C5:40:25:50  ch36  270 Mbps  59   ← 连的这个
→ zzz_5G  22:8C:86:4A:80:88  ch36  270 Mbps  75   ← 另一个更强
ip neigh show 192.168.2.1  → 60:a6:c5:40:25:43
```

**判断**

- 网关 MAC 是 `60:a6:c5:40:25:43`，对应 BSSID `62:a6:c5:40:25:50`
- 当前连的却是 `22:8C:...` 那台 → **流量要多经过一跳无线回程**
- 两台的速率都是 270 Mbps → 说明都是 40MHz 的 802.11n，不是 80MHz ac

**解决**

连回网关所在的那台 AP 后：

```
HT40 270 Mbps → VHT80 433 Mbps
网关延迟 38ms → 2.3ms
```

**关键判据**：**对比 BSSID 和网关 MAC**。同名 SSID 可能对应多台设备
（mesh、AP 面板），连错节点会平白多一跳。

---

## 3. 录屏文件过大

**现象**：OBS 录网课，2 分钟 200MB。

**计算**

```
200MB / 120s = 1.7 MB/s ≈ 13.6 Mbps
```

**判断**

固定码率 12000 kbps 对「大部分时间画面不动」的课件是浪费。
固定码率不管画面复杂度，永远按设定写入。

**解决**

改用 CQP（质量优先）模式，CQP 26：

```
2 分钟 30–45MB（原来的 1/5），肉眼几乎无差别
```

**关键判据**：**先算「字节数 ÷ 时长 = 实际码率」**，再对照设定值。
如果对得上，说明是设置问题，不是软件 bug。

---

## 4. 本地服务端口被占用

**现象**

```
dsh: startup failed: 2 required plugins did not activate
Error: listen EADDRINUSE: address already in use 127.0.0.1:3080
```

**判断**：不是配置错误，是同一个服务已经被 systemd 启动了一份。

```
systemctl --user status <服务名>
ss -tlnp | grep 3080
```

**关键判据**：`EADDRINUSE` 永远先查「是不是已经有一个实例在跑」。

---

## 5. SSH 密码登录被拒绝，但密码确认正确

**现象**：`Permission denied (publickey,password)`，重试三次仍然失败。

**判断与排查顺序**

1. 密码是否有特殊字符、复制是否完整（`Ctrl+Shift+V` 而非 `Ctrl+V`）
2. 用云厂商的网页控制台验证同一密码 → 能进说明密码对
3. 能进控制台但 SSH 不行 → **sshd 禁用了密码登录**，需要加公钥

**加公钥后关闭密码登录**

Debian/Ubuntu 的云镜像里，`/etc/ssh/sshd_config.d/50-cloud-init.conf`
会设 `PasswordAuthentication yes`。而 sshd 的规则是 **先匹配先生效**，
文件按字典序加载：

```
50-cloud-init.conf   → yes   ← 先生效
99-no-password.conf  → no    ← 被忽略
```

所以配置文件名必须排在前面：

```bash
mv /etc/ssh/sshd_config.d/99-no-password.conf \
   /etc/ssh/sshd_config.d/00-no-password.conf
systemctl restart ssh
```

验证：

```bash
sshd -T | grep -i passwordauthentication   # 应为 no
```

**关键判据**：**sshd 是 first-match-wins，不是 last-wins**。
这和大多数配置文件的行为相反，是最容易踩的坑之一。
