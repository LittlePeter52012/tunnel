#!/bin/zsh
# tunnel 安装脚本

set -euo pipefail

GREEN='\033[0;32m'
CYAN='\033[0;36m'
BOLD='\033[1m'
DIM='\033[2m'
NC='\033[0m'

INSTALL_DIR="${HOME}/.local/bin"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "${CYAN}${BOLD}🚇 安装 tunnel${NC}"
echo ""

# 确保目标目录存在
mkdir -p "$INSTALL_DIR"

# 复制脚本
cp "${SCRIPT_DIR}/bin/tunnel" "${INSTALL_DIR}/tunnel"
chmod +x "${INSTALL_DIR}/tunnel"

echo "${GREEN}✓ 已安装到 ${INSTALL_DIR}/tunnel${NC}"

# 检查 PATH
if [[ ":$PATH:" != *":${INSTALL_DIR}:"* ]]; then
    echo ""
    echo "${CYAN}⚠ ${INSTALL_DIR} 不在 PATH 中${NC}"
    echo "${DIM}请添加以下行到 ~/.zshrc:${NC}"
    echo ""
    echo "  export PATH=\"${INSTALL_DIR}:\$PATH\""
    echo ""
else
    echo "${GREEN}✓ ${INSTALL_DIR} 已在 PATH 中${NC}"
fi

echo ""
echo "${GREEN}${BOLD}安装完成！${NC}"
echo ""
echo "运行 ${CYAN}tunnel help${NC} 查看使用说明"
echo "运行 ${CYAN}tunnel <端口号>${NC} 开始转发"
