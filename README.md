<p align="center">
  <img src="docs/logo.svg" width="120" alt="tunnel logo">
</p>

<h1 align="center">🚇 tunnel</h1>

<p align="center">
  <strong>智能 SSH 端口转发管理器</strong><br>
  自动检测网络环境 · 一条命令建立隧道 · 支持 AI 智能诊断
</p>

<p align="center">
  <img src="https://img.shields.io/badge/shell-zsh-blue?style=flat-square" alt="zsh">
  <img src="https://img.shields.io/badge/platform-macOS-lightgrey?style=flat-square" alt="macOS">
  <img src="https://img.shields.io/badge/license-MIT-green?style=flat-square" alt="MIT">
</p>

---

## 这是什么？

`tunnel` 是一个 macOS 上的命令行工具（shell 脚本），解决一个常见痛点：

> 你有一台远程服务器（比如 Mac Mini），上面跑了一些 Web 服务（Dashboard、Jupyter、Dev Server...），你需要在本地浏览器访问它们。

传统做法是手动执行 `ssh -L 9119:127.0.0.1:9119 user@host -N`，既难记又要判断走局域网还是外网。

**`tunnel` 让这一切变成一条命令：**

```bash
tunnel hermes        # 就这么简单
```

它会自动：
1. 🔍 **检测你在局域网还是外网**（ping mDNS / TCP 探测）
2. 🔀 **选择最优连接方式**（局域网直连 or Cloudflare Tunnel）
3. 📡 **建立端口转发**
4. ⚡ **处理端口冲突**（自动映射到替代端口）
5. 🧠 **AI 诊断连接问题**（可选，需配置 API Key）

## 快速开始

### 安装

```bash
# 克隆仓库
git clone https://github.com/LittlePeter52012/tunnel.git
cd tunnel

# 一键安装
./install.sh
```

或者手动安装：

```bash
cp bin/tunnel ~/.local/bin/tunnel
chmod +x ~/.local/bin/tunnel
# 确保 ~/.local/bin 在 PATH 中
```

### 首次配置

安装后需要配置你的 SSH 连接信息：

```bash
# 编辑配置文件（首次运行时自动创建）
vim ~/.config/tunnel/tunnel.conf
```

```ini
# SSH 连接配置
LAN_HOST=macmini               # 局域网 SSH Host（对应 ~/.ssh/config）
REMOTE_HOST=macmini-remote      # 外网 SSH Host（对应 ~/.ssh/config）
LAN_PROBE=mac-mini.local        # 局域网检测地址（mDNS）
```

> **前提条件**：你需要在 `~/.ssh/config` 中配置好对应的 Host。

### 基本用法

```bash
# 转发指定端口
tunnel 9119

# 使用服务别名（更好记）
tunnel hermes

# 同时转发多个端口
tunnel 8080 3000 hermes

# 查看帮助
tunnel help
```

## 完整命令参考

### 建立隧道

```bash
tunnel <服务名|端口号> [服务名|端口号...]
```

支持混合使用服务名和端口号：

```bash
tunnel hermes 3000 jupyter       # hermes=9119, jupyter=8888, 加上 3000
```

### 服务管理

服务是"端口号的别名"，让你不用记端口号：

```bash
# 注册新服务
tunnel add jupyter 8888
tunnel add devserver 3000
tunnel add grafana 3001

# 查看已注册服务
tunnel list

# 移除服务
tunnel remove jupyter
```

注册后就可以用名字代替端口号：
```bash
tunnel jupyter                   # 等同于 tunnel 8888
```

服务配置保存在 `~/.config/tunnel/services.conf`，你也可以直接编辑：

```ini
# ~/.config/tunnel/services.conf
hermes=9119
jupyter=8888
devserver=3000
grafana=3001
```

### 隧道管理

```bash
# 查看活跃隧道
tunnel status

# 关闭指定隧道
tunnel kill 9119
tunnel kill hermes               # 也支持服务名

# 关闭所有隧道
tunnel kill all
```

## 智能特性

### 🔍 自动网络检测

无需手动选择连接方式，`tunnel` 自动判断：

```
在家（局域网）             在外（互联网）
     │                         │
     ▼                         ▼
 ping mac-mini.local       ping 失败
     │                         │
     ▼                         ▼
  macmini 直连          macmini-remote
  (SSH 直连)            (Cloudflare Tunnel)
```

检测流程：
1. **mDNS 探测**：`ping -W 1 mac-mini.local`（<1秒）
2. **TCP 回退**：`nc -z -w 2 mac-mini.local 22`（防火墙挡 ICMP 的情况）
3. 都失败 → 判定为外网，走 Cloudflare Tunnel

### ⚡ 端口冲突自动处理

| 场景 | 行为 |
|------|------|
| 端口空闲 | 正常映射 `localhost:9119 → remote:9119` |
| 已有活跃隧道 | 复用，不重复建立 |
| 被其他程序占用 | 自动映射到 `端口+10000`（如 `19119 → 9119`） |

### 🧠 AI 智能诊断（可选）

当连接出问题时，`tunnel` 可以调用大模型分析原因并给出建议：

```bash
# 启用 AI 诊断
export TUNNEL_AI_KEY="your-api-key"

# 或写入配置
echo 'AI_API_KEY=your-api-key' >> ~/.config/tunnel/tunnel.conf
echo 'AI_MODEL=gemini-2.5-flash' >> ~/.config/tunnel/tunnel.conf
```

AI 能帮你：
- 分析 SSH 错误日志，给出人话解释
- 检测远端服务是否在运行
- 建议排查步骤
- 自动尝试修复常见问题

## 工作原理

```
本地 MacBook                           远程 Mac Mini
┌──────────────────┐                  ┌──────────────────┐
│                  │    SSH Tunnel    │                  │
│  浏览器           │◄────────────────►│  Hermes :9119    │
│  localhost:9119  │                  │  Jupyter :8888   │
│                  │  自动选择:        │  DevServer :3000 │
│  tunnel 命令      │  🏠 LAN 直连     │                  │
│                  │  🌐 Cloudflare   │                  │
└──────────────────┘                  └──────────────────┘
```

`tunnel` 本质上是对 `ssh -L` 的智能封装：

1. **检测网络** → 选 SSH Host
2. **解析服务名** → 查表得到端口号
3. **检查冲突** → 确定本地端口
4. **建立连接** → `ssh -L local:127.0.0.1:remote host -N`
5. **记录 PID** → 用于状态查询和优雅关闭

## 文件结构

```
~/.config/tunnel/
├── tunnel.conf          # 全局配置（SSH Host、AI Key 等）
├── services.conf        # 服务注册表（名称=端口）
└── pids/                # 活跃隧道 PID 文件
    ├── 9119.pid
    └── 8888.pid
```

## 常见问题

### Q: 支持 Linux 吗？

目前针对 macOS 优化（`ping -W` 参数、`lsof` 等）。Linux 支持计划中，主要是调整几个系统命令的参数差异。

### Q: 支持多台远程服务器吗？

当前版本针对单台服务器设计。多服务器支持在 Roadmap 中。

### Q: 端口转发后浏览器打不开？

检查清单：
1. 远端服务是否在运行？
2. `tunnel status` 是否显示活跃？
3. 浏览器用的是 `http://` 还是 `https://`？（通常应该是 `http://`）
4. 试试 `curl http://localhost:端口号`

### Q: Cloudflare Tunnel 连接慢？

这是正常的，Cloudflare Tunnel 会增加约 100-300ms 延迟。在局域网内会自动走直连，不受影响。

## Roadmap

- [x] 自动网络检测（LAN / Cloudflare）
- [x] 服务别名注册
- [x] 端口冲突自动处理
- [x] PID 管理与隧道状态查询
- [ ] AI 智能诊断
- [ ] 后台守护模式（自动重连）
- [ ] 多服务器支持
- [ ] Linux 兼容
- [ ] 自动发现远端运行中的服务
- [ ] Homebrew 安装支持

## License

MIT
