#!/bin/bash

# HayTree Bug Bounty Toolkit - Requirements Checker
# Verifies all required tools are installed and configured

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}"
echo "╔═══════════════════════════════════════════════════════╗"
echo "║      HayTree Bug Bounty Toolkit - Requirements       ║"
echo "║                  Verification                         ║"
echo "╚═══════════════════════════════════════════════════════╝"
echo -e "${NC}"

MISSING_TOOLS=0

# Function to check if command exists
check_tool() {
    local tool_name=$1
    local required=$2

    if command -v "$tool_name" &> /dev/null; then
        echo -e "${GREEN}[✓]${NC} $tool_name installed"
        return 0
    else
        if [ "$required" = "required" ]; then
            echo -e "${RED}[✗]${NC} $tool_name - MISSING (required)"
            ((MISSING_TOOLS++))
        else
            echo -e "${YELLOW}[~]${NC} $tool_name - not installed (optional)"
        fi
        return 1
    fi
}

echo -e "${BLUE}=== Core Requirements ===${NC}"
check_tool "go" "required"
check_tool "curl" "required"
check_tool "jq" "required"

echo ""
echo -e "${BLUE}=== Recon Tools ===${NC}"
check_tool "subfinder" "required"
check_tool "assetfinder" "required"
check_tool "httpx" "required"
check_tool "waybackurls" "required"
check_tool "gau" "required"
check_tool "nuclei" "required"

echo ""
echo -e "${BLUE}=== Optional Tools ===${NC}"
check_tool "hakrawler" "optional"
check_tool "qsreplace" "optional"
check_tool "ffuf" "optional"

echo ""
echo -e "${BLUE}=== Nuclei Templates ===${NC}"
if [ -d ~/nuclei-templates ]; then
    TEMPLATE_COUNT=$(find ~/nuclei-templates -name "*.yaml" -type f | wc -l | tr -d ' ')
    echo -e "${GREEN}[✓]${NC} Nuclei templates: $TEMPLATE_COUNT templates"
else
    echo -e "${YELLOW}[~]${NC} Nuclei templates not found. Run: nuclei -update-templates"
fi

echo ""
echo -e "${BLUE}=== Custom Templates ===${NC}"
if [ -d ~/Tools/HayTreeBugbounty/custom-nuclei-templates ]; then
    CUSTOM_COUNT=$(find ~/Tools/HayTreeBugbounty/custom-nuclei-templates -name "*.yaml" -type f | wc -l | tr -d ' ')
    echo -e "${GREEN}[✓]${NC} Custom templates: $CUSTOM_COUNT templates"
else
    echo -e "${RED}[✗]${NC} Custom templates not found"
fi

echo ""
echo -e "${BLUE}=== Shell Configuration ===${NC}"

# Detect shell
if [ -n "$ZSH_VERSION" ]; then
    SHELL_RC="$HOME/.zshrc"
    SHELL_NAME="zsh"
elif [ -n "$BASH_VERSION" ]; then
    SHELL_RC="$HOME/.bashrc"
    SHELL_NAME="bash"
else
    SHELL_RC="$HOME/.profile"
    SHELL_NAME="unknown"
fi

echo -e "${BLUE}[i]${NC} Shell: $SHELL_NAME"
echo -e "${BLUE}[i]${NC} Config: $SHELL_RC"

# Check Go path
if echo $PATH | grep -q "$HOME/go/bin"; then
    echo -e "${GREEN}[✓]${NC} Go bin in PATH"
else
    echo -e "${YELLOW}[~]${NC} Go bin not in PATH. Add: export PATH=\$PATH:~/go/bin"
fi

# Check recon alias
if alias recon &> /dev/null 2>&1 || grep -q "alias recon=" "$SHELL_RC" 2>/dev/null; then
    echo -e "${GREEN}[✓]${NC} Recon alias configured"
else
    echo -e "${YELLOW}[~]${NC} Recon alias not configured"
fi

echo ""
echo -e "${BLUE}=== Toolkit Files ===${NC}"
if [ -f ~/Tools/HayTreeBugbounty/passive_recon.sh ]; then
    echo -e "${GREEN}[✓]${NC} passive_recon.sh found"
else
    echo -e "${RED}[✗]${NC} passive_recon.sh not found"
fi

if [ -f ~/Tools/HayTreeBugbounty/PASSIVE_RECON_GUIDE.md ]; then
    echo -e "${GREEN}[✓]${NC} Documentation found"
else
    echo -e "${YELLOW}[~]${NC} Documentation not found"
fi

echo ""
echo -e "${BLUE}╔═══════════════════════════════════════════════════════╗${NC}"

if [ $MISSING_TOOLS -eq 0 ]; then
    echo -e "${GREEN}║          All Required Tools Installed! ✓             ║${NC}"
    echo -e "${GREEN}╚═══════════════════════════════════════════════════════╝${NC}"
    echo ""
    echo -e "${GREEN}You're ready to start bug hunting!${NC}"
    echo ""
    echo -e "${BLUE}Quick Start:${NC}"
    echo -e "  recon --help"
    echo -e "  recon --quick target.com"
else
    echo -e "${RED}║        Missing $MISSING_TOOLS Required Tool(s)                    ║${NC}"
    echo -e "${RED}╚═══════════════════════════════════════════════════════╝${NC}"
    echo ""
    echo -e "${YELLOW}To install missing tools, run:${NC}"
    echo -e "  ${BLUE}./install_tools.sh${NC}"
fi

echo ""
