# Henkel VDP - Quick Start Guide

## Setup (One-Time)

### 1. Install Required Tools
```bash
./install_tools.sh
```

This will install all necessary reconnaissance tools.

### 2. Verify Installation
```bash
# Check if tools are installed
which subfinder
which httpx
which nuclei
```

## Daily Workflow

### Step 1: Run Full Reconnaissance
```bash
./recon.sh
```

This will:
- Extract domains from scope
- Enumerate subdomains
- Probe for alive hosts
- Identify technology stacks
- Collect Wayback machine data
- Discover JavaScript files
- Find API endpoints
- Generate summary report

### Step 2: Identify High-Priority Targets
```bash
./high_priority_scan.sh
```

This will identify:
- Development environments
- QA environments
- UAT environments
- API endpoints
- Test environments
- Staging environments

### Step 3: Analyze JavaScript Files
```bash
./js_analyzer.sh
```

This will find:
- API endpoints in JavaScript
- Potential API keys
- Hidden endpoints
- Internal URLs
- Debug code

### Step 4: Review Results
```bash
# View summary report
cat recon_results/recon_summary_*.txt

# View high-priority targets
cat recon_results/high_priority_targets.txt

# View alive hosts
cat recon_results/alive/alive.txt
```

### Step 5: Start Manual Testing
Use the checklist.md to guide your testing:
```bash
# Open checklist
cat checklist.md
```

## Quick Commands

### Check Results
```bash
# Count total subdomains found
wc -l recon_results/subdomains/all_subdomains.txt

# Count alive hosts
wc -l recon_results/alive/alive.txt

# Count high-priority targets
wc -l recon_results/high_priority_targets.txt

# View development environments
cat recon_results/dev_targets.txt

# View API endpoints
cat recon_results/api_targets.txt
```

### Run Vulnerability Scanning
```bash
# Scan all alive hosts
nuclei -l recon_results/alive/hosts.txt -o nuclei_results.txt

# Scan only high-priority targets
nuclei -l recon_results/high_priority_targets.txt -o nuclei_high_priority.txt

# Scan with specific templates
nuclei -l recon_results/alive/hosts.txt -t cves/ -o cve_results.txt
```

### Manual Testing Examples
```bash
# Test a specific target with custom header
curl -H "X-HackerOne-Research: [your-username]" https://target.com

# Fuzz for hidden endpoints
ffuf -u https://target.com/FUZZ -w wordlist.txt -H "X-HackerOne-Research: [your-username]"

# Test API endpoints
curl -H "X-HackerOne-Research: [your-username]" https://api.target.com/v1/users
```

## File Structure

```
/Users/bogusdeck/Projects/bug/
├── scopes_for_henkel_vdp_at_2026-04-01_09_34_52_UTC.csv  # Original scope file
├── domains.txt                                            # Extracted domains
├── startpoint.md                                          # Scope analysis
├── checklist.md                                           # Testing checklist
├── RECON_README.md                                        # Reconnaissance documentation
├── QUICKSTART.md                                          # This file
├── install_tools.sh                                       # Tool installation script
├── recon.sh                                               # Main reconnaissance script
├── high_priority_scan.sh                                  # High-priority target scanner
├── js_analyzer.sh                                         # JavaScript analyzer
└── recon_results/                                         # Reconnaissance results
    ├── subdomains/
    ├── alive/
    ├── tech/
    ├── wayback/
    ├── js/
    ├── api/
    ├── js_analysis/
    ├── dev_targets.txt
    ├── qa_targets.txt
    ├── uat_targets.txt
    ├── api_targets.txt
    ├── test_targets.txt
    ├── staging_targets.txt
    ├── high_priority_targets.txt
    └── recon_summary_TIMESTAMP.txt
```

## Important Reminders

### Before Testing
- Add `X-HackerOne-Research: [H1 username]` to all requests
- Use HackerOne alias for account creation
- Verify targets are in scope

### During Testing
- Only test on in-scope assets
- Avoid destructive actions
- Document all findings
- Demonstrate business impact

### After Testing
- Submit detailed, reproducible reports
- One vulnerability per report
- Follow disclosure policy
- Check for duplicates

## Common Workflows

### Finding Authentication Issues
```bash
# 1. Get high-priority targets
./high_priority_scan.sh

# 2. Test authentication endpoints
cat recon_results/api_targets.txt | while read target; do
    echo "Testing: $target"
    curl -H "X-HackerOne-Research: [username]" "$target/login"
done
```

### Finding API Vulnerabilities
```bash
# 1. Get API endpoints
cat recon_results/api/api_endpoints.txt

# 2. Test for IDOR
# Manually test each endpoint with different user IDs

# 3. Test for SSRF
# Look for parameters that accept URLs
```

### Finding Hidden Endpoints
```bash
# 1. Analyze JavaScript files
./js_analyzer.sh

# 2. Review hidden endpoints
cat recon_results/js_analysis/hidden_endpoints.txt

# 3. Test each endpoint
cat recon_results/js_analysis/hidden_endpoints.txt | while read endpoint; do
    echo "Testing: $endpoint"
    # Add your testing logic here
done
```

## Troubleshooting

### Tools Not Found
```bash
# Reinstall tools
./install_tools.sh

# Check PATH
echo $PATH

# Add GOPATH to PATH (if needed)
export PATH=$PATH:$HOME/go/bin
```

### No Results
```bash
# Check if scope file exists
ls -la scopes_for_henkel_vdp_at_2026-04-01_09_34_52_UTC.csv

# Check internet connection
ping -c 3 google.com

# Run reconnaissance again
./recon.sh
```

### Permission Denied
```bash
# Make scripts executable
chmod +x *.sh
```

## Next Steps

1. **Install tools** - Run `./install_tools.sh`
2. **Run reconnaissance** - Run `./recon.sh`
3. **Review results** - Check `recon_results/recon_summary_*.txt`
4. **Start testing** - Use `checklist.md` as guide
5. **Submit findings** - Follow program rules

## Resources

- **Scope Information**: `startpoint.md`
- **Testing Checklist**: `checklist.md`
- **Reconnaissance Guide**: `RECON_README.md`
- **Program Rules**: https://hackerone.com/henkel_vdp
- **HackerOne Guidelines**: https://www.hackerone.com/disclosure-guidelines

## Support

For help:
1. Check this guide
2. Review RECON_README.md
3. Check tool documentation
4. Refer to program rules

---

**Last Updated**: 2026-04-01
**Program**: Henkel VDP
**Platform**: HackerOne
