# Requirements & Dependencies

Complete list of tools and dependencies for HayTree Bug Bounty Toolkit.

---

## 📦 Required Tools

### Core Recon Tools (Required)

These tools are **essential** for the passive recon workflow:

```bash
# Subdomain enumeration
subfinder          # https://github.com/projectdiscovery/subfinder
assetfinder        # https://github.com/tomnomnom/assetfinder

# Live host validation
httpx              # https://github.com/projectdiscovery/httpx

# URL discovery
waybackurls        # https://github.com/tomnomnom/waybackurls
gau                # https://github.com/lc/gau

# Vulnerability scanning
nuclei             # https://github.com/projectdiscovery/nuclei
```

### Optional Tools (Recommended)

These enhance your recon capabilities:

```bash
# Additional crawling (for --deep mode)
hakrawler          # https://github.com/hakluke/hakrawler

# Parameter fuzzing
qsreplace          # https://github.com/tomnomnom/qsreplace

# Content discovery
ffuf               # https://github.com/ffuf/ffuf

# JavaScript analysis
subjs              # https://github.com/lc/subjs
```

---

## 🛠️ System Requirements

### Operating System
- **macOS** (tested and optimized)
- **Linux** (should work)
- **Windows WSL** (untested)

### Shell
- `zsh` or `bash`
- `curl` (for API requests)
- `jq` (for JSON parsing)
- `grep`, `sed`, `awk` (standard utilities)

---

## ✅ Installation Guide

### Method 1: Homebrew (macOS - Recommended)

```bash
# Install Go (required for most tools)
brew install go

# Install recon tools
brew install subfinder httpx nuclei

# Install from Go
go install github.com/tomnomnom/assetfinder@latest
go install github.com/tomnomnom/waybackurls@latest
go install github.com/lc/gau/v2/cmd/gau@latest
go install github.com/hakluke/hakrawler@latest
go install github.com/tomnomnom/qsreplace@latest

# Install utilities
brew install jq curl
```

### Method 2: Manual Installation (All Platforms)

```bash
# Create Go bin directory
mkdir -p ~/go/bin
export PATH=$PATH:~/go/bin

# Install tools
go install github.com/projectdiscovery/subfinder/v2/cmd/subfinder@latest
go install github.com/tomnomnom/assetfinder@latest
go install github.com/projectdiscovery/httpx/cmd/httpx@latest
go install github.com/tomnomnom/waybackurls@latest
go install github.com/lc/gau/v2/cmd/gau@latest
go install github.com/projectdiscovery/nuclei/v3/cmd/nuclei@latest
go install github.com/hakluke/hakrawler@latest
```

### Method 3: Quick Install Script

See `install_tools.sh` (created below)

---

## 🔍 Verify Installation

Check all tools are installed:

```bash
which subfinder assetfinder httpx waybackurls gau nuclei hakrawler jq curl
```

Check versions:

```bash
subfinder -version
httpx -version
nuclei -version
```

---

## 📥 Nuclei Templates

### Official Templates (11,650+ templates)

```bash
# Update nuclei templates
nuclei -update-templates

# Templates location
~/nuclei-templates/
```

### Custom Templates (9 templates)

Already included in this toolkit:
```
~/Tools/HayTreeBugbounty/custom-nuclei-templates/
```

---

## 🐚 Shell Configuration

Add to your `~/.zshrc` or `~/.bashrc`:

```bash
# Go path (if not already set)
export PATH=$PATH:~/go/bin

# Recon alias
alias recon='/Users/chayman/Tools/HayTreeBugbounty/passive_recon.sh'
alias passive-recon='/Users/chayman/Tools/HayTreeBugbounty/passive_recon.sh'
```

Reload shell:
```bash
source ~/.zshrc
```

---

## 📊 Disk Space Requirements

- **Tools**: ~500 MB
- **Nuclei Templates**: ~100 MB
- **Recon Results**: Varies (100 MB - 1 GB per target)

**Recommended**: 5 GB free space

---

## 🌐 Network Requirements

### Passive Mode (Default):
- **Bandwidth**: Low to Medium
- **API Calls**: Moderate (passive sources only)
- **Rate Limiting**: Built-in delays

### Deep Mode:
- **Bandwidth**: Medium
- **API Calls**: Higher (includes crawling)
- **Rate Limiting**: Recommended

**Note:** This toolkit is designed to NOT kill your internet (unlike amass!)

---

## 🔑 Optional API Keys

Enhance subdomain enumeration with API keys:

### Subfinder API Keys

Create `~/.config/subfinder/provider-config.yaml`:

```yaml
binaryedge:
  - YOUR_API_KEY_HERE
censys:
  - YOUR_API_KEY_HERE
certspotter:
  - YOUR_API_KEY_HERE
chaos:
  - YOUR_API_KEY_HERE
fofa:
  - YOUR_EMAIL_HERE
  - YOUR_API_KEY_HERE
github:
  - YOUR_API_KEY_HERE
hunter:
  - YOUR_API_KEY_HERE
intelx:
  - YOUR_API_KEY_HERE
passivetotal:
  - YOUR_EMAIL_HERE
  - YOUR_API_KEY_HERE
redhuntlabs:
  - YOUR_API_KEY_HERE
securitytrails:
  - YOUR_API_KEY_HERE
shodan:
  - YOUR_API_KEY_HERE
virustotal:
  - YOUR_API_KEY_HERE
zoomeye:
  - YOUR_API_KEY_HERE
```

**Note:** API keys are optional but improve results significantly!

---

## ✅ Quick Verification Checklist

- [ ] Go installed (`go version`)
- [ ] subfinder installed (`subfinder -version`)
- [ ] httpx installed (`httpx -version`)
- [ ] nuclei installed (`nuclei -version`)
- [ ] waybackurls installed (`which waybackurls`)
- [ ] gau installed (`which gau`)
- [ ] jq installed (`jq --version`)
- [ ] curl installed (`curl --version`)
- [ ] Nuclei templates updated (`nuclei -update-templates`)
- [ ] Shell alias configured (`which recon`)
- [ ] Toolkit location correct (`ls ~/Tools/HayTreeBugbounty/`)

---

## 🐛 Troubleshooting

### "command not found: recon"
```bash
source ~/.zshrc
# or
source ~/.bashrc
```

### "subfinder: command not found"
```bash
export PATH=$PATH:~/go/bin
echo 'export PATH=$PATH:~/go/bin' >> ~/.zshrc
```

### "nuclei templates not found"
```bash
nuclei -update-templates
```

### "permission denied"
```bash
chmod +x ~/Tools/HayTreeBugbounty/passive_recon.sh
```

---

## 📚 Additional Resources

- ProjectDiscovery Tools: https://projectdiscovery.io/
- TomNomNom Tools: https://github.com/tomnomnom
- Nuclei Templates: https://github.com/projectdiscovery/nuclei-templates
- Bug Bounty Methodology: https://github.com/KathanP19/HowToHunt

---

## 🔄 Keeping Tools Updated

```bash
# Update Go tools
go install github.com/projectdiscovery/subfinder/v2/cmd/subfinder@latest
go install github.com/projectdiscovery/httpx/cmd/httpx@latest
go install github.com/projectdiscovery/nuclei/v3/cmd/nuclei@latest

# Update nuclei templates
nuclei -update-templates

# Update Homebrew tools
brew upgrade
```

---

**Last Updated:** November 2025
**Toolkit Version:** 1.0.0
