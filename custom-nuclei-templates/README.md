# Custom Nuclei Templates for Bug Bounty

These are custom templates specifically designed for bug bounty hunting.

## 📁 Templates (9 total)

### High/Critical Severity
1. **api-key-exposure.yaml** - Detects API keys, secrets, tokens in responses
2. **backup-file-exposure.yaml** - Finds exposed backup files (.sql, .zip, .git)
3. **subdomain-takeover.yaml** - Detects subdomain takeover vulnerabilities
4. **cors-misconfiguration.yaml** - Finds permissive CORS policies

### Medium Severity
5. **debug-endpoints.yaml** - Finds debug/dev endpoints (phpinfo, swagger, graphql)
6. **open-redirect.yaml** - Detects open redirect vulnerabilities
7. **custom-idor.yaml** - Tests for IDOR vulnerabilities

### Low/Info Severity
8. **custom-admin-panel.yaml** - Discovers admin panels
9. **directory-listing.yaml** - Finds directories with listing enabled

---

## 🚀 How to Use

### Run Custom Templates Only
```bash
nuclei -u https://target.com -t ~/Tools/HayTreeBugbounty/custom-nuclei-templates/
```

### Run on Multiple Targets
```bash
nuclei -l targets.txt -t ~/Tools/HayTreeBugbounty/custom-nuclei-templates/
```

### Run Specific Template
```bash
nuclei -u https://target.com -t ~/Tools/HayTreeBugbounty/custom-nuclei-templates/api-key-exposure.yaml
```

### Combine with Official Templates
```bash
# Custom + Official CVE templates
nuclei -l targets.txt \
  -t ~/Tools/HayTreeBugbounty/custom-nuclei-templates/ \
  -t ~/nuclei-templates/http/cves/ \
  -severity critical,high
```

---

## 🎯 Use with Passive Recon Results

After running `passive_recon.sh`, use nuclei on your results:

```bash
# Basic scan with custom templates
nuclei -l recon_results/target.com_*/subdomains/live_urls.txt \
      -t ~/Tools/HayTreeBugbounty/custom-nuclei-templates/

# Full scan with official + custom templates
nuclei -l recon_results/target.com_*/subdomains/live_urls.txt \
      -t ~/nuclei-templates/ \
      -t ~/Tools/HayTreeBugbounty/custom-nuclei-templates/ \
      -severity critical,high,medium \
      -o vulnerabilities.txt
```

---

## 📊 What Each Template Checks

### api-key-exposure.yaml
- API keys in responses
- Stripe keys (sk_live_)
- Google API keys (AIza)
- AWS keys (AKIA)
- Generic secrets/tokens

### backup-file-exposure.yaml
- .sql files
- .zip/.tar.gz backups
- .git directory
- .svn directory
- composer.json/package.json

### debug-endpoints.yaml
- /debug, /test, /console
- .env files
- phpinfo.php
- Swagger/GraphQL playgrounds
- Error logs

### subdomain-takeover.yaml
- GitHub Pages
- AWS S3 buckets
- Heroku apps
- Shopify stores
- Tumblr blogs

### cors-misconfiguration.yaml
- Wildcard origins (*)
- Reflected origins
- Credentials enabled

### open-redirect.yaml
- Common redirect parameters
- Login/logout redirects
- ?next, ?return, ?continue params

### custom-idor.yaml
- User ID enumeration
- API endpoints with IDs

### custom-admin-panel.yaml
- /admin, /administrator
- /wp-admin
- Admin login pages

### directory-listing.yaml
- /uploads, /files, /media
- /backup, /static
- Parent Directory exposure

---

## 🔥 Pro Tips

1. **Always test custom templates first:**
   ```bash
   nuclei -u https://target.com -t custom-admin-panel.yaml -debug
   ```

2. **Update official templates regularly:**
   ```bash
   nuclei -update-templates
   ```

3. **Use rate limiting to avoid detection:**
   ```bash
   nuclei -l targets.txt -t custom-templates/ -rate-limit 10
   ```

4. **Focus on high-value findings:**
   ```bash
   nuclei -l targets.txt -t custom-templates/ -severity critical,high
   ```

5. **Export results in different formats:**
   ```bash
   nuclei -l targets.txt -t custom-templates/ -json -o results.json
   ```

---

## 📝 Adding Your Own Templates

Copy any template and modify it:

```yaml
id: my-custom-check

info:
  name: My Custom Check
  author: YourName
  severity: medium
  description: What this checks for
  tags: custom,bugbounty

http:
  - method: GET
    path:
      - "{{BaseURL}}/custom-endpoint"

    matchers:
      - type: status
        status:
          - 200
```

Save it in this directory and nuclei will pick it up!

---

**Total Custom Templates:** 9
**Official Templates:** 11,650+
**Combined Power:** Maximum bug hunting capability! 🎯
