# Henkel VDP - Reconnaissance Tools

## Required Tools

Install these tools to run the reconnaissance scripts:

### Core Tools
```bash
# Subdomain enumeration
go install -v github.com/projectdiscovery/subfinder/v2/cmd/subfinder@latest
go install -v github.com/owasp-amass/amass/v4/cmd/amass@latest

# HTTP probing
go install -v github.com/projectdiscovery/httpx/cmd/httpx@latest

# Technology identification
npm install -g wappalyzer

# Wayback machine
go install -v github.com/tomnomnom/waybackurls@latest

# Vulnerability scanning
go install -v github.com/projectdiscovery/nuclei/v3/cmd/nuclei@latest

# Web crawling
go install -v github.com/projectdiscovery/katana/cmd/katana@latest

# Fuzzing
go install -v github.com/ffuf/ffuf/v2@latest
```

### Optional Tools
```bash
# Additional subdomain tools
go install -v github.com/projectdiscovery/assetfinder/cmd/assetfinder@latest

# DNS enumeration
go install -v github.com/projectdiscovery/dnsx/cmd/dnsx@latest

# Port scanning
go install -v github.com/projectdiscovery/naabu/v2/cmd/naabu@latest
```

## Quick Start

### 1. Install Required Tools
```bash
# Install Go if you don't have it
brew install go  # macOS
# or visit https://golang.org/dl/

# Install Node.js if you don't have it
brew install node  # macOS
# or visit https://nodejs.org/

# Install all tools
./install_tools.sh
```

### 2. Make Scripts Executable
```bash
chmod +x *.sh
```

### 3. Run Full Reconnaissance
```bash
./recon.sh
```

### 4. Run High-Priority Target Scanner
```bash
./high_priority_scan.sh
```

### 5. Analyze JavaScript Files
```bash
./js_analyzer.sh
```

## Script Descriptions

### recon.sh
Main reconnaissance script that performs:
- Domain extraction from scope file
- Subdomain enumeration (subfinder, amass)
- HTTP probing (httpx)
- Technology stack identification
- Wayback machine data collection
- JavaScript file discovery
- API endpoint discovery
- Summary report generation

### high_priority_scan.sh
Identifies high-priority targets:
- Development environments
- QA environments
- UAT environments
- API endpoints
- Test environments
- Staging environments

### js_analyzer.sh
Analyzes JavaScript files for:
- API endpoints
- Potential API keys
- Hidden endpoints
- Internal URLs
- Debug/development code

## Output Structure

```
recon_results/
├── subdomains/
│   ├── subfinder.txt
│   ├── amass.txt
│   └── all_subdomains.txt
├── alive/
│   ├── alive.txt
│   └── hosts.txt
├── tech/
│   └── tech_stack.txt
├── wayback/
│   └── wayback.txt
├── js/
│   └── js_files.txt
├── api/
│   └── api_endpoints.txt
├── js_analysis/
│   ├── api_endpoints.txt
│   ├── potential_keys.txt
│   ├── hidden_endpoints.txt
│   ├── internal_urls.txt
│   └── debug_code.txt
├── dev_targets.txt
├── qa_targets.txt
├── uat_targets.txt
├── api_targets.txt
├── test_targets.txt
├── staging_targets.txt
├── high_priority_targets.txt
└── recon_summary_TIMESTAMP.txt
```

## Customization

### Add Custom Subdomain Sources
Edit `recon.sh` and add your tools:
```bash
# Add after subfinder/amass sections
your-tool -dL "$DOMAINS_FILE" -o "$OUTPUT_DIR/subdomains/your-tool.txt"
```

### Add Custom Analysis
Create new scripts in the same format:
```bash
#!/bin/bash
set -e
OUTPUT_DIR="recon_results"
# Your analysis code here
```

## Tips

1. **Run reconnaissance periodically** - New subdomains may appear
2. **Focus on high-priority targets first** - Dev/test environments are often vulnerable
3. **Review JavaScript files carefully** - They often contain hidden endpoints
4. **Check API endpoints** - Authentication/authorization issues are common
5. **Document your findings** - Use the checklist.md for tracking

## Troubleshooting

### Tool Not Found
If you see "tool not found" errors:
1. Ensure Go is installed: `go version`
2. Ensure $GOPATH/bin is in your PATH
3. Reinstall the tool

### Permission Denied
If you get permission errors:
```bash
chmod +x *.sh
```

### No Results
If reconnaissance returns no results:
1. Check if scope file exists
2. Verify internet connection
3. Check tool installation

## Next Steps

After running reconnaissance:

1. **Review the summary report** - `recon_results/recon_summary_*.txt`
2. **Test high-priority targets** - `recon_results/high_priority_targets.txt`
3. **Analyze JavaScript findings** - `recon_results/js_analysis/`
4. **Run vulnerability scanners** - Use nuclei on alive hosts
5. **Manual testing** - Follow checklist.md

## Important Notes

- Add `X-HackerOne-Research: [H1 username]` header to all manual requests
- Only test on in-scope assets
- Follow program rules and disclosure policy
- Provide detailed, reproducible reports
- Demonstrate business impact

## Support

For issues or questions:
1. Check tool documentation
2. Review program rules
3. Refer to checklist.md
4. Check startpoint.md for scope information

---

**Last Updated**: 2026-04-01
**Program**: Henkel VDP
**Platform**: HackerOne
