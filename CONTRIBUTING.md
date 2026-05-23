# Contributing to tunnel

Thank you for your interest in contributing! Here's how you can help.

## Getting Started

1. Fork and clone the repo
2. Make your changes in `bin/tunnel`
3. Test locally: `./bin/tunnel version`
4. Submit a PR

## Development Setup

```bash
git clone https://github.com/YOUR_USERNAME/tunnel.git
cd tunnel

# Run directly without installing
./bin/tunnel version
./bin/tunnel help

# Or install locally for testing
./install.sh
```

## Code Style

- **Shell**: zsh (not bash/sh — we use zsh-specific features like glob qualifiers `(N)`)
- **Comments**: English in code, section headers use `# ━━━` dividers
- **Variables**: `UPPER_CASE` for config, `lower_case` for locals
- **Functions**: `cmd_*()` for user commands, descriptive names for helpers
- **Error output**: Use `>&2` for errors/warnings, color codes for emphasis

## Adding a New AI Backend

AI backends are handled in the `ai_call()` function. To add a new provider:

1. Add a new case in `ai_call()`:
```zsh
your_provider)
    # Build request body
    local body
    body=$(python3 -c "..." 2>/dev/null)
    # Make API call
    response=$(curl -s ... 2>&1)
    # Parse response
    echo "$response" | python3 -c "..." 2>/dev/null
    ;;
```

2. Add default URL in `init_config()`:
```zsh
your_provider) AI_API_URL="https://..." ;;
```

3. Update the help text in `cmd_diagnose()` and README docs.

## Adding a New Command

1. Create a `cmd_yourcommand()` function
2. Add it to the `case` statement in the entry point
3. Add aliases if appropriate (e.g., `"yourcommand"|"yc"`)
4. Update `cmd_help()` with usage info
5. Update `completions/_tunnel` with completion support

## Pull Request Process

1. Create a feature branch: `git checkout -b feature/your-feature`
2. Make your changes with clear commit messages
3. Test all commands still work
4. Update `CHANGELOG.md` under `[Unreleased]`
5. Submit PR with description of what and why

## Reporting Issues

Please include:
- macOS/Linux version
- zsh version (`zsh --version`)
- Output of `tunnel version`
- Steps to reproduce
- `tunnel diagnose` output (if applicable)

## License

By contributing, you agree that your contributions will be licensed under the MIT License.
