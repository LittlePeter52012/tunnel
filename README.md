# tunnel

[![Shell](https://img.shields.io/badge/shell-zsh-blue)](https://www.zsh.org/)
[![Platform](https://img.shields.io/badge/platform-macOS%20|%20Linux-lightgrey)](https://github.com/LittlePeter52012/tunnel)
[![License](https://img.shields.io/badge/license-MIT-green)](LICENSE)

**Smart SSH port forwarding manager** with auto network detection and AI diagnostics.

[中文文档](README_CN.md)

---

## The Problem

You have a remote server. You need to access services running on it (dashboards, Jupyter, databases). Every time:

1. Am I on LAN or remote? → Different SSH hosts
2. Is the local port already taken? → Need to find another
3. SSH disconnected? → Manually reconnect
4. Something's broken? → Debug SSH configs manually

**tunnel** solves all of this automatically.

## Quick Start

Requirements: zsh and OpenSSH. macOS has both; on Linux, install zsh first.

### Install with Homebrew

```bash
brew install LittlePeter52012/tap/tunnel
```

Use the full name: Homebrew's own `tunnel` formula is a different tool. Upgrade with `brew upgrade LittlePeter52012/tap/tunnel`.

### Install from source

```bash
git clone https://github.com/LittlePeter52012/tunnel.git
cd tunnel && ./install.sh
```

To update later, run `git pull && ./install.sh` in the same folder.

### Configure

```bash
tunnel config
# Set your SSH hosts:
#   LAN_HOST=my-server
#   REMOTE_HOST=my-server-remote
#   LAN_PROBE=my-server.local
```

### Use

```bash
tunnel 8888              # Forward port 8888
tunnel jupyter           # Forward by service name
tunnel start jupyter     # Run in background
tunnel scan              # Discover remote ports
```

## Features

### 🔍 Auto Network Detection

tunnel detects whether you're on LAN or remote, and picks the right SSH host automatically.

```
$ tunnel jupyter
🔍 Detecting network...
🏠 LAN → my-server                    # On LAN
📡 localhost:8888 → remote:8888

$ tunnel jupyter
🔍 Detecting network...
🌐 Remote → my-server-remote           # Away from home
📡 localhost:8888 → remote:8888
```

No other SSH tunnel tool does this.

### ⚡ Port Conflict Resolution

If a local port is busy, tunnel automatically finds an alternative:

```
$ tunnel 8080
⚠ Port 8080 occupied by node (PID: 12345)
  Auto-remapped: localhost:18080 → remote:8080
```

### 🔄 Auto-Reconnect

Network dropped? tunnel reconnects with exponential backoff:

```
⚡ Disconnected. Reconnecting in 3s (1/10)...
🔍 Re-detecting network...
🏠 LAN → my-server
```

Configurable via `RECONNECT`, `RECONNECT_MAX`, `RECONNECT_DELAY`.

### 🚀 Background Daemon Mode

Run tunnels in the background without occupying a terminal:

```bash
tunnel start jupyter      # Start daemon
tunnel start 8080 3000    # Multiple ports
tunnel stop jupyter       # Stop
tunnel restart jupyter    # Restart
tunnel status             # Check status
```

### 🔎 Remote Port Discovery

Scan your server to find all listening services:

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

### 🧠 AI Diagnostics

When things go wrong, let AI analyze your connection:

```bash
$ tunnel diagnose 8888
🧠 Running AI diagnostics (gemini)...

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
🧠 AI Diagnosis
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

1. Root Cause: Remote port 8888 is not listening...
2. Fix: SSH to server and check the service...
3. Prevention: Use tunnel scan to verify before connecting
```

Supports multiple AI backends:

| Provider | Config | Cost |
|----------|--------|------|
| **Gemini** | `AI_PROVIDER=gemini` | Free (1500 req/day) |
| **OpenAI** | `AI_PROVIDER=openai` | Paid |
| **Ollama** | `AI_PROVIDER=ollama` | Free (local) |
| **Custom** | `AI_PROVIDER=custom` | Any OpenAI-compatible API |

### 📋 Service Aliases

Name your ports for easy access:

```bash
tunnel add jupyter 8888
tunnel add grafana 3000

tunnel jupyter             # Instead of tunnel 8888
tunnel jupyter grafana     # Forward multiple
```

## Usage

```
tunnel <service|port> [...]       Forward ports (foreground)
tunnel start <service|port> [...]  Forward ports (background daemon)
tunnel stop <service|port|all>    Stop background tunnels
tunnel restart <service|port>     Restart background tunnel
tunnel scan                       Discover remote listening ports
tunnel add <name> <port>          Register a service alias
tunnel remove <name>              Remove a service alias
tunnel list                       List registered services
tunnel status                     Show active tunnels
tunnel kill [port|service|all]    Close tunnels
tunnel diagnose [port]            AI-powered diagnostics
tunnel config                     Open config file
tunnel version                    Show version
```

## Configuration

Config file: `~/.config/tunnel/tunnel.conf`

```ini
# SSH hosts (must match ~/.ssh/config entries)
LAN_HOST=my-server
REMOTE_HOST=my-server-remote

# LAN detection (mDNS / Bonjour)
LAN_PROBE=my-server.local

# Auto-reconnect
RECONNECT=true          # Enable/disable
RECONNECT_MAX=10        # Max retry attempts
RECONNECT_DELAY=3       # Initial delay (seconds, exponential backoff)

# AI diagnostics
AI_PROVIDER=gemini      # gemini / openai / ollama / custom
AI_API_KEY=your-key     # Not needed for ollama
AI_MODEL=gemini-2.5-flash
AI_API_URL=             # Auto-set per provider, override for custom
```

### Environment Variables

Environment variables take highest priority:

```bash
export TUNNEL_LAN_HOST=my-server
export TUNNEL_REMOTE_HOST=my-server-remote
export TUNNEL_AI_KEY=your-api-key
export TUNNEL_AI_PROVIDER=gemini
```

### Keep the API key in the macOS Keychain

If neither `TUNNEL_AI_KEY` nor `AI_API_KEY` is set, tunnel reads the key from the Keychain, so it never has to be written to `tunnel.conf`:

```bash
security add-generic-password -a "$USER" -s tunnel-ai-api-key -w   # prompts for the key
```

### AI Backend Setup

<details>
<summary><b>Gemini (recommended, free)</b></summary>

1. Get a free API key at https://aistudio.google.com/apikey
2. Configure:
```ini
AI_PROVIDER=gemini
AI_API_KEY=your-key
AI_MODEL=gemini-2.5-flash
```
Free tier: 15 requests/min, 1500 requests/day.
</details>

<details>
<summary><b>Ollama (local, free)</b></summary>

1. Install Ollama: https://ollama.com
2. Pull a model: `ollama pull llama3.2`
3. Configure:
```ini
AI_PROVIDER=ollama
AI_API_URL=http://localhost:11434
AI_MODEL=llama3.2
```
Fully offline, no API key needed.
</details>

<details>
<summary><b>OpenAI</b></summary>

```ini
AI_PROVIDER=openai
AI_API_KEY=sk-xxx
AI_MODEL=gpt-4o-mini
```
</details>

<details>
<summary><b>Custom (OpenAI-compatible)</b></summary>

```ini
AI_PROVIDER=custom
AI_API_URL=https://your-endpoint.com/v1
AI_API_KEY=your-key
AI_MODEL=your-model
```
</details>

## How It Works

```
┌─────────────────────────────────────────────────────┐
│                    tunnel CLI                        │
├──────────┬──────────┬──────────┬──────────┬─────────┤
│  Network │   Port   │   SSH    │  Service │   AI    │
│  Detect  │ Conflict │ Manager  │ Registry │  Diag   │
│  ┌─────┐ │ ┌──────┐ │ ┌──────┐│ ┌──────┐ │ ┌─────┐ │
│  │ping │ │ │lsof  │ │ │ssh-N ││ │.conf │ │ │API  │ │
│  │ nc  │ │ │remap │ │ │nohup ││ │      │ │ │call │ │
│  └─────┘ │ └──────┘ │ └──────┘│ └──────┘ │ └─────┘ │
├──────────┴──────────┴──────────┴──────────┴─────────┤
│            ~/.config/tunnel/                         │
│   tunnel.conf  services.conf  pids/  logs/          │
└─────────────────────────────────────────────────────┘
```

## Comparison

| Feature | tunnel | boring | autossh | sshuttle | Mole |
|---------|--------|--------|---------|----------|------|
| Auto network detection | ✅ | ❌ | ❌ | ❌ | ❌ |
| AI diagnostics | ✅ | ❌ | ❌ | ❌ | ❌ |
| Port conflict resolution | ✅ | ❌ | ❌ | ❌ | ✅ |
| Auto-reconnect | ✅ | ✅ | ✅ | ❌ | ✅ |
| Service aliases | ✅ | ✅ | ❌ | ❌ | ✅ |
| Background daemon | ✅ | ✅ | ✅ | ❌ | ❌ |
| Remote port scan | ✅ | ❌ | ❌ | ❌ | ❌ |
| Zero dependencies | ✅ | ❌ (Go) | ❌ (C) | ❌ (Python) | ❌ (Go) |
| Zsh completions | ✅ | ❌ | ❌ | ❌ | ❌ |

## Roadmap

- [ ] Persistent background daemon (survives reboots via launchd/systemd)
- [ ] Multiple server profiles
- [ ] Reverse tunnel support
- [ ] Web UI dashboard
- [ ] Raycast / Warp integration
- [ ] Linux compatibility testing

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines.

## License

MIT © [LittlePeter52012](https://github.com/LittlePeter52012)
