# Passive Recon Workflow Guide

## Quick Start

```bash
# Run the full passive workflow
./passive_recon.sh target.com
```

That's it! The script handles everything automatically.

---

## What This Workflow Does (Without Killing Your Internet)

### Phase 1: Subdomain Enumeration
- **Subfinder**: Queries 15+ passive sources (crt.sh, VirusTotal, SecurityTrails, etc.)
- **Assetfinder**: Additional passive sources
- **crt.sh**: Direct Certificate Transparency lookup
- **Result**: List of all discovered subdomains

### Phase 2: Live Host Validation
- **httpx**: Checks which subdomains are actually live/responding
- Detects HTTP/HTTPS, status codes, titles, technologies
- **Result**: Only live hosts (saves time on dead subdomains)

### Phase 3: URL Discovery
- **Wayback Machine**: Historical URLs from web archives
- **GAU**: Fetches URLs from multiple archive sources
- **Result**: Thousands of potential endpoints to test

### Phase 4: Endpoint Analysis
- Extracts URLs with parameters (XSS, SQLi, IDOR targets)
- Finds API endpoints (often less tested)
- Identifies JavaScript files (secrets, API keys, logic flaws)
- **Result**: High-value targets for testing

### Phase 5: Technology Detection
- Summarizes tech stacks from httpx
- **Result**: Know what you're attacking (frameworks, versions, etc.)

---

## Output Structure

```
recon_results/target.com_20250303_120000/
├── subdomains/
│   ├── all_subdomains.txt     # All discovered subdomains
│   ├── live_hosts.txt          # Live hosts with details
│   └── live_urls.txt           # Just the URLs
├── urls/
│   ├── wayback.txt             # URLs from Wayback
│   ├── gau.txt                 # URLs from GAU
│   └── all_urls.txt            # Combined unique URLs
├── endpoints/
│   ├── urls_with_params.txt    # Parameterized URLs (HIGH VALUE)
│   ├── api_endpoints.txt       # API endpoints
│   └── js_files.txt            # JavaScript files
└── technologies/
    └── tech_summary.txt        # Technology stack info
```

---

## Individual Commands (If You Want Granular Control)

### 1. Subdomain Discovery Only
```bash
# Fast subdomain enum
subfinder -d target.com -all -o subs.txt

# Or just crt.sh
curl -s "https://crt.sh/?q=%25.target.com&output=json" | jq -r '.[].name_value' | sort -u
```

### 2. Check Live Hosts
```bash
cat subdomains.txt | httpx -silent -title -tech-detect -status-code -o live.txt
```

### 3. URL Discovery
```bash
# Wayback only
cat live.txt | waybackurls > urls.txt

# Or GAU (multiple sources)
echo target.com | gau --threads 5 > urls.txt
```

### 4. Find Interesting Endpoints
```bash
# URLs with parameters
cat urls.txt | grep '?.*=' > params.txt

# API endpoints
cat urls.txt | grep -iE '(api|v1|v2|graphql)' > apis.txt

# JavaScript files
cat urls.txt | grep '\.js$' > js_files.txt
```

---

## Next Steps After Passive Recon

### 1. Vulnerability Scanning (Still Passive!)
```bash
# Scan live hosts with Nuclei
nuclei -l recon_results/target.com_*/subdomains/live_urls.txt \
       -severity critical,high,medium \
       -o vulnerabilities.txt
```

### 2. JavaScript Analysis (Find Secrets)
```bash
# Download and search JS files for secrets
cat recon_results/target.com_*/endpoints/js_files.txt | \
    while read url; do
        curl -s "$url" | grep -iE '(api_key|apikey|secret|token|password|aws_access)'
    done
```

### 3. Parameter Fuzzing (IF ALLOWED IN SCOPE)
```bash
# Test parameters for XSS/SQLi
cat recon_results/target.com_*/endpoints/urls_with_params.txt | \
    qsreplace "FUZZ" | \
    httpx -silent -match-regex "error|exception|sql"
```

### 4. Content Discovery (IF ALLOWED IN SCOPE)
```bash
# Directory brute forcing on interesting hosts
cat recon_results/target.com_*/subdomains/live_urls.txt | \
    head -5 | \
    while read url; do
        ffuf -u "$url/FUZZ" -w /path/to/wordlist.txt -mc 200,301,302,403
    done
```

---

## Tips for Bug Bounty

### High-Value Targets to Look For:
1. **Forgotten/Old Subdomains** - dev.*, test.*, staging.*, old.*, legacy.*
2. **URLs with Parameters** - Most bugs found here (XSS, SQLi, IDOR)
3. **API Endpoints** - Often less tested, authentication issues
4. **JavaScript Files** - Hardcoded secrets, API keys, endpoints
5. **Admin Panels** - admin.*, portal.*, dashboard.*

### What to Search in Results:
```bash
# Find admin/login panels
grep -iE '(admin|login|panel|dashboard|portal)' subdomains/all_subdomains.txt

# Find staging/dev environments
grep -iE '(dev|test|stg|staging|uat|demo)' subdomains/all_subdomains.txt

# Find potential IDOR endpoints
grep -iE '(user|id|uid|account|profile|view|get)' endpoints/urls_with_params.txt

# Find file upload endpoints
grep -iE '(upload|file|image|avatar|document)' urls/all_urls.txt
```

---

## Why This Workflow Won't Kill Your Internet

1. **No brute forcing** - Only passive data sources
2. **Reasonable rate limits** - Tools have built-in delays
3. **No concurrent chaos** - One phase at a time
4. **Filtering** - Excludes images/CSS/fonts to reduce data
5. **Timeout controls** - Won't hang on slow responses

---

## Troubleshooting

### If a phase fails:
The script uses `|| true` to continue even if a command fails. Check:
```bash
# Test individual tools
subfinder -version
httpx -version
waybackurls -h
gau -h
```

### If you want even MORE conservative:
Edit the script and reduce threads:
- Line 56: Change `httpx -threads 50` to `httpx -threads 10`
- Line 77: Change `gau --threads 5` to `gau --threads 2`

---

## Example Full Workflow

```bash
# 1. Run passive recon
./passive_recon.sh hackerone.com

# 2. Review the results
cd recon_results/hackerone.com_*
ls -lah */*

# 3. Check for interesting findings
head -20 endpoints/urls_with_params.txt
head -20 endpoints/api_endpoints.txt

# 4. Run nuclei on live hosts (passive templates only)
nuclei -l subdomains/live_urls.txt -severity critical,high -o ../nuclei_findings.txt

# 5. Look for secrets in JS files
cat endpoints/js_files.txt | head -10 | xargs -I {} curl -s {} | grep -iE 'api[_-]?key'
```

---

## Time Estimates

- **Small Target** (< 50 subdomains): 2-5 minutes
- **Medium Target** (50-500 subdomains): 5-15 minutes
- **Large Target** (500+ subdomains): 15-30 minutes

The script will tell you progress along the way!

---

## Pro Tips

1. **Run overnight for big targets** - No need to watch it
2. **Compare results over time** - Track new subdomains/endpoints
3. **Focus on parameterized URLs** - That's where bugs are
4. **Don't skip old URLs** - Wayback often reveals forgotten endpoints
5. **Always read the scope** - Some programs don't allow certain subdomains

Happy hunting! 🎯
