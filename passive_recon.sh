#!/bin/bash

# Passive Recon Workflow - Optimized for Bug Bounty
# No aggressive scanning, won't kill your internet
# Usage: ./passive_recon.sh target.com

VERSION="1.0.0"

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Default settings
SCAN_MODE="normal"
CUSTOM_OUTPUT=""

# Help function
show_help() {
    echo -e "${BLUE}Passive Recon Workflow v${VERSION}${NC}"
    echo ""
    echo "Usage: $0 [OPTIONS] <domain>"
    echo ""
    echo "Options:"
    echo "  -h, --help          Show this help message"
    echo "  -v, --version       Show version information"
    echo "  -q, --quick         Quick mode (subdomains + live hosts only)"
    echo "  -d, --deep          Deep mode (includes more thorough scanning)"
    echo "  -o, --output DIR    Custom output directory"
    echo ""
    echo "Examples:"
    echo "  $0 target.com                    # Normal scan"
    echo "  $0 --quick target.com            # Quick scan (faster)"
    echo "  $0 --deep target.com             # Deep scan (more thorough)"
    echo "  $0 -o /path/to/output target.com # Custom output location"
    echo ""
    echo "Scan Modes:"
    echo "  quick  - Only subdomain discovery and validation (2-5 min)"
    echo "  normal - Full passive recon with URL discovery (5-15 min)"
    echo "  deep   - Normal + additional JS analysis and crawling (15-30 min)"
    echo ""
}

# Parse arguments
DOMAIN=""
while [[ $# -gt 0 ]]; do
    case $1 in
        -h|--help)
            show_help
            exit 0
            ;;
        -v|--version)
            echo "Passive Recon Workflow v${VERSION}"
            exit 0
            ;;
        -q|--quick)
            SCAN_MODE="quick"
            shift
            ;;
        -d|--deep)
            SCAN_MODE="deep"
            shift
            ;;
        -o|--output)
            CUSTOM_OUTPUT="$2"
            shift 2
            ;;
        -*)
            echo -e "${RED}[!] Unknown option: $1${NC}"
            echo -e "${YELLOW}[i] Use --help for usage information${NC}"
            exit 1
            ;;
        *)
            DOMAIN="$1"
            shift
            ;;
    esac
done

# Check if domain provided
if [ -z "$DOMAIN" ]; then
    echo -e "${RED}[!] Error: No domain specified${NC}"
    echo ""
    show_help
    exit 1
fi

# Set output directory
if [ -n "$CUSTOM_OUTPUT" ]; then
    OUTPUT_DIR="$CUSTOM_OUTPUT"
else
    OUTPUT_DIR="recon_results/${DOMAIN}_$(date +%Y%m%d_%H%M%S)"
fi
mkdir -p "$OUTPUT_DIR"/{subdomains,urls,endpoints,technologies,screenshots}

echo -e "${BLUE}"
echo "╔═══════════════════════════════════════════════════════╗"
echo "║       Passive Recon Workflow - Bug Bounty Edition    ║"
echo "║              No Internet-Killing Allowed!             ║"
echo "╚═══════════════════════════════════════════════════════╝"
echo -e "${NC}"
echo -e "${GREEN}[+] Target: ${DOMAIN}${NC}"
echo -e "${GREEN}[+] Mode: ${SCAN_MODE}${NC}"
echo -e "${GREEN}[+] Output: ${OUTPUT_DIR}${NC}"
echo ""

# ============================================================================
# PHASE 1: SUBDOMAIN ENUMERATION (Passive Sources Only)
# ============================================================================
echo -e "${BLUE}[*] Phase 1: Subdomain Enumeration${NC}"

# Subfinder - Fast and comprehensive
echo -e "${YELLOW}[>] Running subfinder (passive sources)...${NC}"
subfinder -d "$DOMAIN" -all -silent -o "$OUTPUT_DIR/subdomains/subfinder.txt" 2>/dev/null || true

# Assetfinder - Quick additional findings
echo -e "${YELLOW}[>] Running assetfinder...${NC}"
assetfinder --subs-only "$DOMAIN" > "$OUTPUT_DIR/subdomains/assetfinder.txt" 2>/dev/null || true

# Certificate Transparency - crt.sh (huge source)
echo -e "${YELLOW}[>] Querying crt.sh (Certificate Transparency)...${NC}"
curl -s "https://crt.sh/?q=%25.${DOMAIN}&output=json" 2>/dev/null | \
    jq -r '.[].name_value' 2>/dev/null | \
    sed 's/\*\.//g' | \
    sort -u > "$OUTPUT_DIR/subdomains/crtsh.txt" || true

# Combine all subdomains
echo -e "${YELLOW}[>] Combining and deduplicating subdomains...${NC}"
cat "$OUTPUT_DIR/subdomains/"*.txt 2>/dev/null | \
    sort -u | \
    grep -v '*' > "$OUTPUT_DIR/subdomains/all_subdomains.txt" || true

TOTAL_SUBS=$(wc -l < "$OUTPUT_DIR/subdomains/all_subdomains.txt" | tr -d ' ')
echo -e "${GREEN}[✓] Found ${TOTAL_SUBS} unique subdomains${NC}"
echo ""

# ============================================================================
# PHASE 2: SUBDOMAIN VALIDATION (Check which are alive)
# ============================================================================
echo -e "${BLUE}[*] Phase 2: Validating Live Subdomains${NC}"

echo -e "${YELLOW}[>] Running httpx to find live hosts...${NC}"
cat "$OUTPUT_DIR/subdomains/all_subdomains.txt" | \
    httpx -silent -threads 50 -timeout 10 -no-color \
    -title -tech-detect -status-code \
    -o "$OUTPUT_DIR/subdomains/live_hosts.txt" || true

LIVE_HOSTS=$(wc -l < "$OUTPUT_DIR/subdomains/live_hosts.txt" | tr -d ' ')
echo -e "${GREEN}[✓] Found ${LIVE_HOSTS} live hosts${NC}"

# Extract just the URLs for next phase
cat "$OUTPUT_DIR/subdomains/live_hosts.txt" | \
    awk '{print $1}' > "$OUTPUT_DIR/subdomains/live_urls.txt" || true
echo ""

# ============================================================================
# PHASE 3: URL DISCOVERY (Historical URLs from archives)
# ============================================================================
TOTAL_URLS=0
if [ "$SCAN_MODE" != "quick" ]; then
    echo -e "${BLUE}[*] Phase 3: URL Discovery from Archives${NC}"

    # Wayback URLs
    echo -e "${YELLOW}[>] Fetching URLs from Wayback Machine...${NC}"
    cat "$OUTPUT_DIR/subdomains/live_urls.txt" | \
        waybackurls 2>/dev/null | \
        sort -u > "$OUTPUT_DIR/urls/wayback.txt" || true

    # GAU (GetAllURLs) - Multiple sources
    echo -e "${YELLOW}[>] Running GAU (fetching from multiple archives)...${NC}"
    echo "$DOMAIN" | \
        gau --threads 5 --timeout 10 --blacklist ttf,woff,svg,png,jpg,jpeg,gif,css 2>/dev/null | \
        sort -u > "$OUTPUT_DIR/urls/gau.txt" || true

    # Combine URL sources
    echo -e "${YELLOW}[>] Combining URL sources...${NC}"
    cat "$OUTPUT_DIR/urls/"*.txt 2>/dev/null | \
        sort -u > "$OUTPUT_DIR/urls/all_urls.txt" || true

    TOTAL_URLS=$(wc -l < "$OUTPUT_DIR/urls/all_urls.txt" | tr -d ' ')
    echo -e "${GREEN}[✓] Found ${TOTAL_URLS} unique URLs${NC}"
    echo ""
else
    echo -e "${YELLOW}[!] Skipping URL discovery (quick mode)${NC}"
    echo ""
fi

# ============================================================================
# PHASE 4: ENDPOINT & PARAMETER EXTRACTION
# ============================================================================
PARAMS=0
APIs=0
JS=0
if [ "$SCAN_MODE" != "quick" ]; then
    echo -e "${BLUE}[*] Phase 4: Extracting Interesting Endpoints${NC}"

    # Extract endpoints with parameters (potential for bugs)
    echo -e "${YELLOW}[>] Extracting URLs with parameters...${NC}"
    cat "$OUTPUT_DIR/urls/all_urls.txt" | \
        grep -E '\?.*=' | \
        sort -u > "$OUTPUT_DIR/endpoints/urls_with_params.txt" || true

    # Extract API endpoints
    echo -e "${YELLOW}[>] Finding API endpoints...${NC}"
    cat "$OUTPUT_DIR/urls/all_urls.txt" | \
        grep -iE '(api|v1|v2|v3|graphql|rest)' | \
        sort -u > "$OUTPUT_DIR/endpoints/api_endpoints.txt" || true

    # Extract JS files (for further analysis)
    echo -e "${YELLOW}[>] Extracting JavaScript files...${NC}"
    cat "$OUTPUT_DIR/urls/all_urls.txt" | \
        grep -iE '\.js($|\?)' | \
        grep -viE '(jquery|bootstrap|angular|react|vue)' | \
        sort -u > "$OUTPUT_DIR/endpoints/js_files.txt" || true

    PARAMS=$(wc -l < "$OUTPUT_DIR/endpoints/urls_with_params.txt" | tr -d ' ')
    APIs=$(wc -l < "$OUTPUT_DIR/endpoints/api_endpoints.txt" | tr -d ' ')
    JS=$(wc -l < "$OUTPUT_DIR/endpoints/js_files.txt" | tr -d ' ')

    echo -e "${GREEN}[✓] URLs with parameters: ${PARAMS}${NC}"
    echo -e "${GREEN}[✓] API endpoints: ${APIs}${NC}"
    echo -e "${GREEN}[✓] JavaScript files: ${JS}${NC}"
    echo ""

    # Deep mode: Additional crawling with hakrawler
    if [ "$SCAN_MODE" = "deep" ]; then
        echo -e "${BLUE}[*] Deep Mode: Additional Crawling${NC}"
        echo -e "${YELLOW}[>] Running hakrawler on live hosts...${NC}"
        cat "$OUTPUT_DIR/subdomains/live_urls.txt" | head -10 | \
            hakrawler -d 2 -t 10 2>/dev/null | \
            sort -u > "$OUTPUT_DIR/urls/hakrawler.txt" || true

        CRAWLED=$(wc -l < "$OUTPUT_DIR/urls/hakrawler.txt" | tr -d ' ')
        echo -e "${GREEN}[✓] Crawled ${CRAWLED} additional URLs${NC}"
        echo ""
    fi
else
    echo -e "${YELLOW}[!] Skipping endpoint extraction (quick mode)${NC}"
    echo ""
fi

# ============================================================================
# PHASE 5: TECHNOLOGY DETECTION
# ============================================================================
echo -e "${BLUE}[*] Phase 5: Technology Stack Detection${NC}"

echo -e "${YELLOW}[>] Analyzing technologies from httpx results...${NC}"
cat "$OUTPUT_DIR/subdomains/live_hosts.txt" | \
    grep -oE '\[[^]]*\]' | \
    sort | uniq -c | sort -rn > "$OUTPUT_DIR/technologies/tech_summary.txt" || true

echo -e "${GREEN}[✓] Technology analysis complete${NC}"
echo ""

# ============================================================================
# FINAL REPORT
# ============================================================================
echo -e "${BLUE}"
echo "╔═══════════════════════════════════════════════════════╗"
echo "║                  RECON COMPLETE!                      ║"
echo "╚═══════════════════════════════════════════════════════╝"
echo -e "${NC}"

echo -e "${GREEN}Summary:${NC}"
echo -e "  Total Subdomains: ${TOTAL_SUBS}"
echo -e "  Live Hosts: ${LIVE_HOSTS}"

if [ "$SCAN_MODE" != "quick" ]; then
    echo -e "  Total URLs: ${TOTAL_URLS}"
    echo -e "  URLs with Params: ${PARAMS}"
    echo -e "  API Endpoints: ${APIs}"
    echo -e "  JavaScript Files: ${JS}"
fi

echo ""
echo -e "${YELLOW}Results saved to: ${OUTPUT_DIR}${NC}"
echo ""

# ============================================================================
# INTERESTING FINDINGS (Auto-detected)
# ============================================================================
echo -e "${BLUE}🔍 Interesting Findings:${NC}"

# Check for dev/staging subdomains
DEV_SUBS=$(grep -iE '(dev|test|stg|staging|uat|demo|old|legacy)' "$OUTPUT_DIR/subdomains/all_subdomains.txt" 2>/dev/null | wc -l | tr -d ' ')
if [ "$DEV_SUBS" -gt 0 ]; then
    echo -e "${YELLOW}  ⚠️  Found ${DEV_SUBS} dev/staging subdomains (often less secure!)${NC}"
    grep -iE '(dev|test|stg|staging|uat|demo|old|legacy)' "$OUTPUT_DIR/subdomains/all_subdomains.txt" 2>/dev/null | head -5 | while read sub; do
        echo -e "      - $sub"
    done
    [ "$DEV_SUBS" -gt 5 ] && echo -e "      ... and $(($DEV_SUBS - 5)) more"
fi

# Check for old CGI scripts (if not quick mode)
if [ "$SCAN_MODE" != "quick" ]; then
    CGI_COUNT=$(grep -i 'cgi-bin' "$OUTPUT_DIR/urls/all_urls.txt" 2>/dev/null | wc -l | tr -d ' ')
    if [ "$CGI_COUNT" -gt 0 ]; then
        echo -e "${RED}  🚨 Found ${CGI_COUNT} old CGI scripts (likely vulnerable!)${NC}"
    fi

    # Check for login/admin endpoints
    ADMIN_COUNT=$(grep -iE '(admin|login|panel|dashboard|wp-admin)' "$OUTPUT_DIR/urls/all_urls.txt" 2>/dev/null | wc -l | tr -d ' ')
    if [ "$ADMIN_COUNT" -gt 0 ]; then
        echo -e "${YELLOW}  🔐 Found ${ADMIN_COUNT} admin/login endpoints${NC}"
    fi

    # Check for file upload endpoints
    UPLOAD_COUNT=$(grep -iE '(upload|file)' "$OUTPUT_DIR/endpoints/urls_with_params.txt" 2>/dev/null | wc -l | tr -d ' ')
    if [ "$UPLOAD_COUNT" -gt 0 ]; then
        echo -e "${YELLOW}  📤 Found ${UPLOAD_COUNT} potential file upload endpoints${NC}"
    fi

    # Highlight if lots of parameterized URLs
    if [ "$PARAMS" -gt 1000 ]; then
        echo -e "${GREEN}  💎 ${PARAMS} parameterized URLs (great for bug hunting!)${NC}"
    fi

    # Check for API endpoints
    if [ "$APIs" -gt 50 ]; then
        echo -e "${GREEN}  🔌 ${APIs} API endpoints found (often less tested)${NC}"
    fi
fi

echo ""
echo -e "${BLUE}Next Steps:${NC}"

if [ "$SCAN_MODE" = "quick" ]; then
    echo -e "  1. Run nuclei on live hosts: nuclei -l ${OUTPUT_DIR}/subdomains/live_urls.txt"
    echo -e "  2. Run full scan for more details: recon ${DOMAIN}"
    echo -e "  3. Manually check interesting subdomains"
elif [ "$SCAN_MODE" = "deep" ]; then
    echo -e "  1. Review all endpoints: ${OUTPUT_DIR}/endpoints/"
    echo -e "  2. Analyze JS files for secrets: cat ${OUTPUT_DIR}/endpoints/js_files.txt"
    echo -e "  3. Check crawled URLs: cat ${OUTPUT_DIR}/urls/hakrawler.txt"
    echo -e "  4. Run nuclei: nuclei -l ${OUTPUT_DIR}/subdomains/live_urls.txt -severity critical,high"
else
    echo -e "  1. Review interesting endpoints: ${OUTPUT_DIR}/endpoints/"
    echo -e "  2. Check technologies: ${OUTPUT_DIR}/technologies/tech_summary.txt"
    echo -e "  3. Analyze JS files for secrets: cat ${OUTPUT_DIR}/endpoints/js_files.txt"
    echo -e "  4. Run nuclei on live hosts: nuclei -l ${OUTPUT_DIR}/subdomains/live_urls.txt"
fi

echo ""
echo -e "${GREEN}Happy Hunting! 🎯${NC}"
