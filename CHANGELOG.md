# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [2.1.0] - 2026-12-13

### Added
- **Keychain support**: on macOS, AI diagnostics read the API key from the Keychain item `tunnel-ai-api-key` when neither `TUNNEL_AI_KEY` nor `AI_API_KEY` is set, so the key does not have to sit in `tunnel.conf`.

### Security
- The Gemini and OpenAI API keys are passed to curl through stdin as a header instead of on the command line, so other local users cannot read them from the process list. Gemini now uses the `x-goog-api-key` header rather than a `?key=` URL parameter.

## [2.0.0] - 2026-05-23

### Added
- **Auto-reconnect**: Automatic reconnection with exponential backoff when SSH disconnects. Re-detects network on each retry (LAN ↔ remote switch). Configurable via `RECONNECT`, `RECONNECT_MAX`, `RECONNECT_DELAY`.
- **Background daemon mode**: `tunnel start`, `tunnel stop`, `tunnel restart` commands for running tunnels as background daemons with `nohup`.
- **Remote port discovery**: `tunnel scan` command to discover all listening ports on the remote server via `ss` or `lsof`.
- **Multi AI backend**: Support for Gemini (default, free), OpenAI, Ollama (local, free), and custom OpenAI-compatible endpoints. Configurable via `AI_PROVIDER`.
- **Zsh completions**: Full tab completion for all commands, service names, and active tunnels.
- **`tunnel config`**: Quick command to open config file in `$EDITOR`.
- **`tunnel restart`**: Convenience command to stop + start a tunnel.
- **Color auto-detection**: Colors automatically disabled when output is not a terminal (piped or redirected).
- **First-run guided setup**: New users see a helpful configuration guide instead of cryptic errors.
- **Bilingual documentation**: Complete English README and Chinese README_CN.
- **SSH keepalive**: `ServerAliveInterval=30` and `ServerAliveCountMax=3` for better connection stability.
- **`ExitOnForwardFailure=yes`**: SSH fails fast if port forwarding can't be established.

### Changed
- **Privacy**: Removed hardcoded personal hostnames from default config. New installs use empty defaults with guided setup.
- **Portable sed**: `sed` commands now work on both macOS (BSD) and Linux (GNU).
- **OS detection**: `sw_vers` calls are now conditional, falling back to `uname` on Linux.
- **Refactored forwarding logic**: Extracted `build_forward_args()` helper to reduce code duplication between foreground and daemon modes.
- **Interface language**: CLI output changed to English for international accessibility. Chinese documentation available via README_CN.md.
- **Status display**: Shows `[fg]` or `[daemon]` mode indicator for active tunnels.
- **Version**: Bumped to 2.0.0.

### Fixed
- `pkill` no longer runs with empty host patterns when `LAN_HOST` or `REMOTE_HOST` is unset.
- PID cleanup now also removes `.daemon` marker files.

## [1.0.0] - 2026-05-21

### Added
- Initial release.
- Smart network detection (LAN vs remote) via ping/mDNS and TCP probe.
- Service alias registry (`tunnel add <name> <port>`).
- Port conflict auto-resolution (remap to port+10000).
- PID-based tunnel management (`tunnel status`, `tunnel kill`).
- AI diagnostics via Google Gemini API.
- Configuration via `~/.config/tunnel/tunnel.conf`.
- Daily log rotation in `~/.config/tunnel/logs/`.
