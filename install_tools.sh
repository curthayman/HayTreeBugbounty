#!/bin/bash

# HayTree Bug Bounty Toolkit - Tool Installation Script
# Installs all required tools for passive reconnaissance

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}"
echo "╔═══════════════════════════════════════════════════════╗"
echo "║    HayTree Bug Bounty Toolkit - Tool Installer       ║"
echo "╚═══════════════════════════════════════════════════════╝"
echo -e "${NC}"

# Check if Go is installed
if ! command -v go &> /dev/null; then
    echo -e "${RED}[!] Go is not installed. Installing via Homebrew...${NC}"
    if command -v brew &> /dev/null; then
        brew install go
    else
        echo -e "${RED}[!] Homebrew not found. Please install Go manually: https://golang.org/dl/${NC}"
        exit 1
    fi
else
    echo -e "${GREEN}[✓] Go is already installed: $(go version)${NC}"
fi

# Ensure Go bin is in PATH
export PATH=$PATH:~/go/bin
mkdir -p ~/go/bin

echo ""
echo -e "${BLUE}[*] Installing recon tools...${NC}"
echo ""

# Function to install Go tool
install_go_tool() {
    local tool_name=$1
    local tool_path=$2

    if command -v "$tool_name" &> /dev/null; then
        echo -e "${YELLOW}[~] $tool_name already installed, updating...${NC}"
    else
        echo -e "${BLUE}[*] Installing $tool_name...${NC}"
    fi

    go install "$tool_path@latest"

    if command -v "$tool_name" &> /dev/null; then
        echo -e "${GREEN}[✓] $tool_name installed successfully${NC}"
    else
        echo -e "${RED}[!] Failed to install $tool_name${NC}"
    fi
}

# Install core tools
echo -e "${BLUE}=== Core Tools ===${NC}"
install_go_tool "subfinder" "github.com/projectdiscovery/subfinder/v2/cmd/subfinder"
install_go_tool "assetfinder" "github.com/tomnomnom/assetfinder"
install_go_tool "httpx" "github.com/projectdiscovery/httpx/cmd/httpx"
install_go_tool "waybackurls" "github.com/tomnomnom/waybackurls"
install_go_tool "gau" "github.com/lc/gau/v2/cmd/gau"
install_go_tool "nuclei" "github.com/projectdiscovery/nuclei/v3/cmd/nuclei"

echo ""
echo -e "${BLUE}=== Optional Tools ===${NC}"
install_go_tool "hakrawler" "github.com/hakluke/hakrawler"
install_go_tool "qsreplace" "github.com/tomnomnom/qsreplace"

echo ""
echo -e "${BLUE}[*] Installing system utilities...${NC}"

# Check for jq
if command -v jq &> /dev/null; then
    echo -e "${GREEN}[✓] jq already installed${NC}"
else
    echo -e "${BLUE}[*] Installing jq...${NC}"
    if command -v brew &> /dev/null; then
        brew install jq
    else
        echo -e "${YELLOW}[!] Please install jq manually${NC}"
    fi
fi

# Check for curl
if command -v curl &> /dev/null; then
    echo -e "${GREEN}[✓] curl already installed${NC}"
else
    echo -e "${YELLOW}[!] curl not found, please install it${NC}"
fi

echo ""
echo -e "${BLUE}[*] Updating Nuclei templates...${NC}"
nuclei -update-templates -silent

echo ""
echo -e "${BLUE}[*] Configuring shell aliases...${NC}"

# Detect shell
if [ -n "$ZSH_VERSION" ]; then
    SHELL_RC="$HOME/.zshrc"
elif [ -n "$BASH_VERSION" ]; then
    SHELL_RC="$HOME/.bashrc"
else
    SHELL_RC="$HOME/.profile"
fi

# Add Go path to shell config if not already there
if ! grep -q "export PATH=\$PATH:~/go/bin" "$SHELL_RC" 2>/dev/null; then
    echo "" >> "$SHELL_RC"
    echo "# Go bin path" >> "$SHELL_RC"
    echo "export PATH=\$PATH:~/go/bin" >> "$SHELL_RC"
    echo -e "${GREEN}[✓] Added Go path to $SHELL_RC${NC}"
fi

# Add recon alias if not already there
if ! grep -q "alias recon=" "$SHELL_RC" 2>/dev/null; then
    echo "" >> "$SHELL_RC"
    echo "# Bug Bounty Recon Aliases" >> "$SHELL_RC"
    echo "alias recon='$HOME/Tools/HayTreeBugbounty/passive_recon.sh'" >> "$SHELL_RC"
    echo "alias passive-recon='$HOME/Tools/HayTreeBugbounty/passive_recon.sh'" >> "$SHELL_RC"
    echo -e "${GREEN}[✓] Added recon aliases to $SHELL_RC${NC}"
fi

echo ""
echo -e "${GREEN}╔═══════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║            Installation Complete! ✓                   ║${NC}"
echo -e "${GREEN}╚═══════════════════════════════════════════════════════╝${NC}"
echo ""

echo -e "${BLUE}Installed Tools:${NC}"
command -v subfinder &> /dev/null && echo -e "  ${GREEN}✓${NC} subfinder"
command -v assetfinder &> /dev/null && echo -e "  ${GREEN}✓${NC} assetfinder"
command -v httpx &> /dev/null && echo -e "  ${GREEN}✓${NC} httpx"
command -v waybackurls &> /dev/null && echo -e "  ${GREEN}✓${NC} waybackurls"
command -v gau &> /dev/null && echo -e "  ${GREEN}✓${NC} gau"
command -v nuclei &> /dev/null && echo -e "  ${GREEN}✓${NC} nuclei"
command -v hakrawler &> /dev/null && echo -e "  ${GREEN}✓${NC} hakrawler (optional)"
command -v qsreplace &> /dev/null && echo -e "  ${GREEN}✓${NC} qsreplace (optional)"
command -v jq &> /dev/null && echo -e "  ${GREEN}✓${NC} jq"
command -v curl &> /dev/null && echo -e "  ${GREEN}✓${NC} curl"

echo ""
echo -e "${YELLOW}Next Steps:${NC}"
echo -e "  1. Reload your shell: ${BLUE}source $SHELL_RC${NC}"
echo -e "  2. Test the toolkit: ${BLUE}recon --help${NC}"
echo -e "  3. Run your first scan: ${BLUE}recon --quick example.com${NC}"
echo ""
echo -e "${GREEN}Happy Hunting! 🎯${NC}"
