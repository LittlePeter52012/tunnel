#!/bin/zsh
# tunnel installer
set -euo pipefail

INSTALL_DIR="${HOME}/.local/bin"
COMPLETIONS_DIR="${HOME}/.local/share/zsh/site-functions"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "🔧 Installing tunnel..."

# Install binary
mkdir -p "$INSTALL_DIR"
cp "${SCRIPT_DIR}/bin/tunnel" "${INSTALL_DIR}/tunnel"
chmod +x "${INSTALL_DIR}/tunnel"
echo "  ✓ Installed to ${INSTALL_DIR}/tunnel"

# Install zsh completions
if [[ -d "${SCRIPT_DIR}/completions" ]]; then
    mkdir -p "$COMPLETIONS_DIR"
    cp "${SCRIPT_DIR}/completions/_tunnel" "${COMPLETIONS_DIR}/_tunnel"
    echo "  ✓ Zsh completions installed to ${COMPLETIONS_DIR}/_tunnel"
fi

# Check PATH
if [[ ":${PATH}:" != *":${INSTALL_DIR}:"* ]]; then
    echo ""
    echo "⚠  ${INSTALL_DIR} is not in your PATH."
    echo "   Add this to your ~/.zshrc:"
    echo ""
    echo "   export PATH=\"${INSTALL_DIR}:\$PATH\""
    echo ""
fi

# Check completions path
if [[ ! " ${fpath[*]} " =~ " ${COMPLETIONS_DIR} " ]]; then
    echo "💡 For tab completions, add to ~/.zshrc:"
    echo ""
    echo "   fpath=(${COMPLETIONS_DIR} \$fpath)"
    echo "   autoload -Uz compinit && compinit"
    echo ""
fi

echo ""
echo "✅ tunnel v$(${INSTALL_DIR}/tunnel version | cut -d' ' -f2) installed!"
echo ""
echo "Next steps:"
echo "  1. Run 'tunnel config' to set up your SSH hosts"
echo "  2. Run 'tunnel add <name> <port>' to register services"
echo "  3. Run 'tunnel <name>' to start forwarding"
