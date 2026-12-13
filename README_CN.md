# tunnel - 智能 SSH 隧道管理器

[![Shell](https://img.shields.io/badge/shell-zsh-blue)](https://www.zsh.org/)
[![Platform](https://img.shields.io/badge/platform-macOS%20|%20Linux-lightgrey)](https://github.com/LittlePeter52012/tunnel)
[![License](https://img.shields.io/badge/license-MIT-green)](LICENSE)

**自动检测网络环境 + AI 智能诊断**的 SSH 端口转发管理器。

[English](README.md)

---

## 这个工具解决什么问题？

你有一台远程服务器，上面跑着各种服务（Dashboard、Jupyter、数据库等）。每次想访问这些服务的时候，你需要：

1. **判断网络**：我在家（局域网）还是在外面？用哪个 SSH Host？
2. **处理端口冲突**：本地端口被占了怎么办？
3. **断线重连**：SSH 断了还得手动重连
4. **排查问题**：连不上的时候一头雾水

**tunnel 帮你自动搞定这一切。**

## 快速开始

环境要求：zsh 和 OpenSSH。macOS 自带；Linux 需要先装 zsh。

### 用 Homebrew 安装

```bash
brew install LittlePeter52012/tap/tunnel
```

请用完整名称：Homebrew 官方仓库里的 `tunnel` 是另一个工具。升级用 `brew upgrade LittlePeter52012/tap/tunnel`。

### 从源码安装

```bash
git clone https://github.com/LittlePeter52012/tunnel.git
cd tunnel && ./install.sh
```

以后更新：在同一目录运行 `git pull && ./install.sh`。

### 初始配置

```bash
tunnel config
```

在打开的编辑器中，设置你的 SSH 主机（需要先在 `~/.ssh/config` 中配置好）：

```ini
LAN_HOST=my-server           # 局域网 SSH Host
REMOTE_HOST=my-server-remote # 远程 SSH Host（如 Cloudflare Tunnel）
LAN_PROBE=my-server.local    # 用于检测是否在局域网（mDNS 地址）
```

### 开始使用

```bash
tunnel 8888              # 转发端口 8888
tunnel jupyter           # 用服务名转发
tunnel start jupyter     # 后台运行
tunnel scan              # 扫描远端端口
```

## 核心功能

### 🔍 自动检测网络环境

tunnel 会自动判断你在局域网还是外网，选择对应的 SSH Host：

```
# 在家（局域网）
$ tunnel jupyter
🔍 Detecting network...
🏠 LAN → my-server
📡 localhost:8888 → remote:8888

# 在外面（咖啡厅、出差）
$ tunnel jupyter
🔍 Detecting network...
🌐 Remote → my-server-remote
📡 localhost:8888 → remote:8888
```

**你不需要关心用哪个 Host，tunnel 帮你判断。**

### ⚡ 端口冲突自动处理

本地端口被占了？tunnel 自动找一个可用的：

```
$ tunnel 8080
⚠ Port 8080 occupied by node (PID: 12345)
  Auto-remapped: localhost:18080 → remote:8080
```

### 🔄 断线自动重连

网络抖动？SSH 断了？tunnel 自动重连，支持指数退避：

```
⚡ Disconnected. Reconnecting in 3s (1/10)...
🔍 Re-detecting network...          # 重连时重新检测网络
🏠 LAN → my-server                  # 可能你从外面回家了
```

配置项：
```ini
RECONNECT=true      # 开关
RECONNECT_MAX=10    # 最大重试次数
RECONNECT_DELAY=3   # 初始延迟（秒），之后指数增长
```

### 🚀 后台运行模式

不占终端，安静地在后台运行：

```bash
tunnel start jupyter      # 启动后台隧道
tunnel start 8080 3000    # 多端口同时后台
tunnel stop jupyter       # 停止
tunnel restart jupyter    # 重启
tunnel status             # 查看状态
```

输出示例：
```
Active Tunnels:

  ● jupyter (8888)  PID: 54321 [daemon]
  ● 8080           PID: 54322 [daemon]
```

### 🔎 远端端口扫描

不知道远端有什么服务？扫一下就知道了：

```bash
$ tunnel scan
🔍 Detecting network...
🏠 Scanning my-server for listening ports...

  PORT     SERVICE              STATUS
  ────────  ────────────────────  ──────────
  3000     (unregistered)       ○ available
  8080     (unregistered)       ○ available
  8888     jupyter              ● tunneled

Found 3 listening port(s). Use 'tunnel <port>' to connect.
```

### 🧠 AI 智能诊断

连不上？让 AI 帮你分析原因：

```bash
tunnel diagnose 8888
```

tunnel 会自动收集诊断信息（系统环境、SSH 配置、网络检测、端口状态、连接测试、最近日志），发给 AI 分析，给出：

1. **问题原因**（简明扼要）
2. **解决步骤**（可直接执行的命令）
3. **预防建议**

支持多种 AI 后端，**开源用户可自由选择**：

| 后端 | 配置 | 费用 | 适合 |
|------|------|------|------|
| **Gemini** | `AI_PROVIDER=gemini` | 免费（1500次/天） | 推荐，零成本 |
| **Ollama** | `AI_PROVIDER=ollama` | 免费（本地运行） | 隐私敏感用户 |
| **OpenAI** | `AI_PROVIDER=openai` | 付费 | ChatGPT 用户 |
| **自定义** | `AI_PROVIDER=custom` | 取决于你用的 API | 用自己的接口 |

### 📋 服务别名

给端口起名字，告别记数字：

```bash
tunnel add jupyter 8888    # 注册
tunnel add grafana 3000

tunnel jupyter             # 用名字访问
tunnel jupyter grafana     # 同时转发多个
tunnel list                # 查看所有服务
tunnel remove jupyter      # 移除
```

## 完整命令列表

```
tunnel <服务名|端口号> [...]        前台转发（Ctrl+C 关闭）
tunnel start <服务名|端口> [...]    后台转发（守护进程）
tunnel stop <服务名|端口|all>      停止后台隧道
tunnel restart <服务名|端口>       重启后台隧道
tunnel scan                       扫描远端监听端口
tunnel add <名称> <端口>           注册服务别名
tunnel remove <名称>              移除服务别名
tunnel list                       列出已注册服务
tunnel status                     查看活跃隧道
tunnel kill [端口|服务名|all]      关闭隧道
tunnel diagnose [端口]            AI 诊断
tunnel config                     打开配置文件
tunnel version                    显示版本
```

## 配置说明

配置文件：`~/.config/tunnel/tunnel.conf`

```ini
# ── SSH 连接 ──
LAN_HOST=my-server            # ~/.ssh/config 中的局域网 Host
REMOTE_HOST=my-server-remote  # ~/.ssh/config 中的远程 Host

# ── 网络检测 ──
LAN_PROBE=my-server.local     # mDNS / Bonjour 地址

# ── 自动重连 ──
RECONNECT=true                # true / false
RECONNECT_MAX=10              # 最大重试次数
RECONNECT_DELAY=3             # 初始延迟秒数

# ── AI 诊断 ──
AI_PROVIDER=gemini            # gemini / openai / ollama / custom
AI_API_KEY=your-key           # Ollama 不需要
AI_MODEL=gemini-2.5-flash     # 模型名称
AI_API_URL=                   # 自动设置，custom 时手动指定
```

### 环境变量（优先级最高）

```bash
export TUNNEL_LAN_HOST=my-server
export TUNNEL_REMOTE_HOST=my-server-remote
export TUNNEL_AI_KEY=your-api-key
export TUNNEL_AI_PROVIDER=gemini
```

### 把 API Key 存进 macOS 钥匙串

没有设置 `TUNNEL_AI_KEY` 和 `AI_API_KEY` 时，tunnel 会从钥匙串读取 Key，不用写进 `tunnel.conf`：

```bash
security add-generic-password -a "$USER" -s tunnel-ai-api-key -w   # 运行后按提示输入 Key
```

### AI 后端配置详解

#### Gemini（推荐）

1. 访问 https://aistudio.google.com/apikey 获取免费 API Key
2. 配置：
```ini
AI_PROVIDER=gemini
AI_API_KEY=你的Key
AI_MODEL=gemini-2.5-flash
```
免费额度：每分钟 15 次、每天 1500 次，完全够用。

#### Ollama（本地运行，完全免费）

1. 安装 Ollama：https://ollama.com
2. 下载模型：`ollama pull llama3.2`
3. 配置：
```ini
AI_PROVIDER=ollama
AI_API_URL=http://localhost:11434
AI_MODEL=llama3.2
```
完全离线运行，不需要 API Key，数据不出本机。

#### 自定义接口

支持任何 OpenAI 兼容的 API：
```ini
AI_PROVIDER=custom
AI_API_URL=https://your-endpoint.com/v1
AI_API_KEY=your-key
AI_MODEL=your-model
```

## 与同类工具对比

| 功能 | tunnel | boring | autossh | sshuttle | Mole |
|------|--------|--------|---------|----------|------|
| 自动检测网络 | ✅ **独有** | ❌ | ❌ | ❌ | ❌ |
| AI 诊断 | ✅ **独有** | ❌ | ❌ | ❌ | ❌ |
| 端口冲突处理 | ✅ | ❌ | ❌ | ❌ | ✅ |
| 自动重连 | ✅ | ✅ | ✅ | ❌ | ✅ |
| 服务别名 | ✅ | ✅ | ❌ | ❌ | ✅ |
| 后台守护 | ✅ | ✅ | ✅ | ❌ | ❌ |
| 远端端口扫描 | ✅ | ❌ | ❌ | ❌ | ❌ |
| 零依赖 | ✅ | ❌ (Go) | ❌ (C) | ❌ (Python) | ❌ (Go) |

## 常见问题

**Q: tunnel 检测网络不准怎么办？**
A: 确保 `LAN_PROBE` 设置正确（通常是你服务器的 mDNS 地址，如 `xxx.local`）。如果 ICMP 被防火墙拦截，tunnel 会自动改用 TCP 探测。

**Q: 可以同时转发多个端口吗？**
A: 可以：`tunnel 8080 3000 8888` 或 `tunnel jupyter grafana`。

**Q: 后台模式和前台模式有什么区别？**
A: 前台（`tunnel jupyter`）占终端，Ctrl+C 关闭。后台（`tunnel start jupyter`）不占终端，用 `tunnel stop` 关闭。

**Q: 支持 Linux 吗？**
A: 基本支持（需要 zsh）。部分功能（如 `sw_vers`）在 Linux 上会自动降级。

## 贡献

欢迎提交 Issue 和 PR！详见 [CONTRIBUTING.md](CONTRIBUTING.md)。

## 许可证

MIT © [LittlePeter52012](https://github.com/LittlePeter52012)
