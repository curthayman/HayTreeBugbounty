# 🎯 HayTree Bug Bounty Toolkit

> **A streamlined, passive reconnaissance toolkit designed for bug bounty hunters.**
> Fast, efficient, and won't kill your internet connection.

[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/platform-macOS%20%7C%20Linux-lightgrey.svg)]()
[![Version](https://img.shields.io/badge/version-1.0.0-green.svg)]()

---

## 📋 Table of Contents

- [Features](#-features)
- [Quick Start](#-quick-start)
- [Installation](#-installation)
- [Usage](#-usage)
- [Custom Nuclei Templates](#-custom-nuclei-templates)
- [Documentation](#-documentation)
- [Examples](#-examples)
- [Contributing](#-contributing)
- [Credits](#-credits)
- [License](#-license)

---

## ✨ Features

### 🚀 Passive Reconnaissance Tool
- **Three scan modes**: Quick (2-5 min), Normal (5-15 min), Deep (15-30 min)
- **Smart findings detection**: Automatically highlights high-value targets
- **Network-friendly**: Conservative rate limiting, won't overwhelm your connection
- **macOS optimized**: Fully compatible with BSD utilities
- **Clean output**: Organized results by domain and timestamp

### 🔍 Custom Nuclei Templates (9 templates)
- ✅ **Zero false positives** - Properly validates status codes
- 🎯 **Bug bounty focused** - Targets common web vulnerabilities
- 🔴 Critical/High severity templates for maximum impact
- 📊 Easy to customize and extend

### 📚 Complete Documentation
- Step-by-step usage guides
- Bug report templates (CRLF injection included)
- Visual guides for verification
- Troubleshooting section

---

## 🚀 Quick Start

```bash
# Clone the repository
git clone https://github.com/curthayman/HayTreeBugbounty.git
cd HayTreeBugbounty

# Install dependencies
./install_tools.sh

# Verify installation
./check_requirements.sh

# Run your first scan
./passive_recon.sh --quick example.com
```

---

## 📦 Installation

### Prerequisites
- **Go** (1.19+)
- **curl**, **jq**
- **macOS** or **Linux**

### Automated Installation

```bash
# Install all required tools
./install_tools.sh

# Verify everything is installed
./check_requirements.sh
```

### Manual Installation

See [REQUIREMENTS.md](REQUIREMENTS.md) for detailed installation instructions.

### Required Tools

- [subfinder](https://github.com/projectdiscovery/subfinder) - Subdomain enumeration
- [assetfinder](https://github.com/tomnomnom/assetfinder) - Additional subdomain discovery
- [httpx](https://github.com/projectdiscovery/httpx) - HTTP probing
- [waybackurls](https://github.com/tomnomnom/waybackurls) - URL discovery from archives
- [gau](https://github.com/lc/gau) - GetAllURLs from multiple sources
- [nuclei](https://github.com/projectdiscovery/nuclei) - Vulnerability scanning

**Optional:** hakrawler, qsreplace, ffuf

---

## 💡 Usage

### Basic Commands

```bash
# Show help
./passive_recon.sh --help

# Quick scan (subdomains + live hosts only)
./passive_recon.sh --quick target.com

# Normal scan (full passive recon)
./passive_recon.sh target.com

# Deep scan (includes crawling)
./passive_recon.sh --deep target.com

# Custom output directory
./passive_recon.sh -o /custom/path target.com
```

### Scan Modes

| Mode | Time | What It Does |
|------|------|--------------|
| **Quick** (`-q`) | 2-5 min | Subdomains + Live hosts only |
| **Normal** (default) | 5-15 min | Full passive recon with URLs |
| **Deep** (`-d`) | 15-30 min | Normal + extra crawling |

### Shell Alias (Optional)

Add to your `~/.zshrc` or `~/.bashrc`:

```bash
alias recon='~/Tools/HayTreeBugbounty/passive_recon.sh'
```

Then use:
```bash
recon target.com
```

---

## 🎯 Custom Nuclei Templates

This toolkit includes **9 custom templates** designed specifically for bug bounty hunting:

### High/Critical Severity
- **api-key-exposure.yaml** - Detects API keys, secrets, tokens (Stripe, AWS, Google)
- **backup-file-exposure.yaml** - Finds exposed backups (.sql, .zip, .git)
- **subdomain-takeover.yaml** - Detects takeover vulnerabilities
- **cors-misconfiguration.yaml** - Identifies permissive CORS policies

### Medium Severity
- **debug-endpoints.yaml** - Finds debug/dev endpoints
- **open-redirect.yaml** - Detects open redirect vulnerabilities
- **custom-idor.yaml** - Tests for IDOR vulnerabilities

### Info/Low Severity
- **custom-admin-panel.yaml** - Discovers admin panels
- **directory-listing.yaml** - Finds directory listings

### Usage

```bash
# Run custom templates only
nuclei -l targets.txt -t custom-nuclei-templates/

# Combine with official templates
nuclei -l targets.txt \
       -t ~/nuclei-templates/ \
       -t custom-nuclei-templates/ \
       -severity critical,high,medium
```

---

## 📚 Documentation

- **[PASSIVE_RECON_GUIDE.md](PASSIVE_RECON_GUIDE.md)** - Complete usage guide
- **[REQUIREMENTS.md](REQUIREMENTS.md)** - Installation & dependencies
- **[CRLF_Quick_Report.md](CRLF_Quick_Report.md)** - Bug report template
- **[HOW_TO_FIND_CRLF.md](HOW_TO_FIND_CRLF.md)** - Vulnerability verification guide

---

## 🔥 Examples

### Example 1: Full Passive Recon Workflow

```bash
# Run passive recon
./passive_recon.sh target.com

# Scan with custom templates
nuclei -l recon_results/target.com_*/subdomains/live_urls.txt \
       -t custom-nuclei-templates/ \
       -o findings.txt

# Review findings
cat findings.txt
```

### Example 2: Quick Reconnaissance

```bash
# Quick scan for fast results
./passive_recon.sh --quick target.com

# Check interesting subdomains
cat recon_results/target.com_*/subdomains/all_subdomains.txt | grep -iE '(dev|stage|test|admin)'
```

### Example 3: Deep Scan with Full Nuclei

```bash
# Deep recon scan
./passive_recon.sh --deep target.com

# Full nuclei scan (all templates)
nuclei -l recon_results/target.com_*/subdomains/live_urls.txt \
       -t ~/nuclei-templates/ \
       -t custom-nuclei-templates/ \
       -severity critical,high,medium \
       -o vulnerabilities.txt
```

---

## 📊 Output Structure

```
recon_results/
└── target.com_20251103_175427/
    ├── subdomains/
    │   ├── all_subdomains.txt      # All discovered subdomains
    │   ├── live_hosts.txt          # Live hosts with details
    │   └── live_urls.txt           # Just the URLs
    ├── urls/
    │   ├── wayback.txt             # Wayback Machine URLs
    │   ├── gau.txt                 # GAU URLs
    │   └── all_urls.txt            # Combined unique URLs
    ├── endpoints/
    │   ├── urls_with_params.txt    # Parameterized URLs (HIGH VALUE)
    │   ├── api_endpoints.txt       # API endpoints
    │   └── js_files.txt            # JavaScript files
    └── technologies/
        └── tech_summary.txt        # Technology stack info
```

---

## 🛡️ Key Differences from Other Tools

### Why Not Amass?
- **Amass is too aggressive** - Can overwhelm network connections
- **This toolkit is passive-first** - Conservative rate limiting
- **Better for bug bounty** - Focus on quality over quantity
- **Faster results** - No waiting for aggressive scans

### Advantages
- ✅ Network-friendly (won't kill your internet)
- ✅ Smart findings detection
- ✅ Clean, organized output
- ✅ Zero false positives in templates
- ✅ Ready-to-submit bug reports
- ✅ Actively maintained

---

## 🤝 Contributing

Contributions are welcome! Here's how you can help:

1. **Fork the repository**
2. **Create a feature branch** (`git checkout -b feature/amazing-feature`)
3. **Commit your changes** (`git commit -m 'Add amazing feature'`)
4. **Push to the branch** (`git push origin feature/amazing-feature`)
5. **Open a Pull Request**

### Ideas for Contributions
- Additional nuclei templates
- New recon tools integration
- Performance improvements
- Bug fixes
- Documentation improvements

---

## 🙏 Credits

### Tools Used
- [ProjectDiscovery](https://projectdiscovery.io/) - subfinder, httpx, nuclei
- [TomNomNom](https://github.com/tomnomnom) - assetfinder, waybackurls
- [lc](https://github.com/lc) - gau
- [hakluke](https://github.com/hakluke) - hakrawler

### Inspiration
- OWASP Testing Guide
- Bug Bounty Methodology by various researchers
- Community feedback from bug bounty hunters

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## ⚠️ Disclaimer

**This toolkit is for authorized security testing only.**

- Only test systems you have permission to test
- Respect bug bounty program scopes
- Follow responsible disclosure practices
- Don't be malicious

**The authors are not responsible for misuse of this toolkit.**

---

## 📞 Contact

- **GitHub**: [@curthayman](https://github.com/curthayman)
- **Issues**: [GitHub Issues](https://github.com/curthayman/HayTreeBugbounty/issues)

---

## 🌟 Show Your Support

If this toolkit helped you find bugs, consider:
- ⭐ Starring this repository
- 🐛 Reporting issues
- 🤝 Contributing improvements
- 📢 Sharing with other bug bounty hunters

---

**Happy Hunting! 🎯**

Made with ❤️ for the bug bounty community
