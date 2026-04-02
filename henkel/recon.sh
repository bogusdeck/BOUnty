#!/bin/bash

# Henkel VDP - Automated Reconnaissance Script
# This script automates the reconnaissance phase for bug bounty testing

set -e

# Configuration
SCOPE_FILE="scopes_for_henkel_vdp_at_2026-04-01_09_34_52_UTC.csv"
DOMAINS_FILE="domains.txt"
OUTPUT_DIR="recon_results"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}[*] Henkel VDP Automated Reconnaissance${NC}"
echo -e "${GREEN}[*] Started at: $(date)${NC}"
echo ""

# Create output directory
mkdir -p "$OUTPUT_DIR"
mkdir -p "$OUTPUT_DIR/subdomains"
mkdir -p "$OUTPUT_DIR/alive"
mkdir -p "$OUTPUT_DIR/tech"
mkdir -p "$OUTPUT_DIR/wayback"
mkdir -p "$OUTPUT_DIR/js"
mkdir -p "$OUTPUT_DIR/api"

# Step 1: Extract domains from scope
echo -e "${YELLOW}[1] Extracting domains from scope file...${NC}"
if [ -f "$SCOPE_FILE" ]; then
    tail -n +2 "$SCOPE_FILE" | cut -d',' -f1 | sed 's/\*\.//g' | sed 's/\.$//g' | sed 's/\/$//g' | sort -u > "$DOMAINS_FILE"
    DOMAIN_COUNT=$(wc -l < "$DOMAINS_FILE")
    echo -e "${GREEN}[+] Extracted $DOMAIN_COUNT unique domains${NC}"
else
    echo -e "${RED}[!] Scope file not found: $SCOPE_FILE${NC}"
    exit 1
fi

# Step 2: Subdomain enumeration
echo -e "${YELLOW}[2] Running subdomain enumeration...${NC}"
if command -v subfinder &> /dev/null; then
    echo -e "${GREEN}[*] Running subfinder...${NC}"
    subfinder -dL "$DOMAINS_FILE" -o "$OUTPUT_DIR/subdomains/subfinder.txt" -silent
    echo -e "${GREEN}[+] Subfinder completed${NC}"
else
    echo -e "${YELLOW}[!] subfinder not found, skipping...${NC}"
fi

if command -v amass &> /dev/null; then
    echo -e "${GREEN}[*] Running amass...${NC}"
    amass enum -df "$DOMAINS_FILE" -o "$OUTPUT_DIR/subdomains/amass.txt" -passive 2>/dev/null || true
    echo -e "${GREEN}[+] Amass completed${NC}"
else
    echo -e "${YELLOW}[!] amass not found, skipping...${NC}"
fi

# Combine and deduplicate subdomains
echo -e "${GREEN}[*] Combining subdomain results...${NC}"
cat "$OUTPUT_DIR/subdomains/"*.txt 2>/dev/null | sort -u > "$OUTPUT_DIR/subdomains/all_subdomains.txt"
SUBDOMAIN_COUNT=$(wc -l < "$OUTPUT_DIR/subdomains/all_subdomains.txt")
echo -e "${GREEN}[+] Found $SUBDOMAIN_COUNT unique subdomains${NC}"

# Step 3: HTTP probing
echo -e "${YELLOW}[3] Probing for alive hosts...${NC}"
if command -v httpx &> /dev/null; then
    httpx -l "$OUTPUT_DIR/subdomains/all_subdomains.txt" -o "$OUTPUT_DIR/alive/alive.txt" -status-code -title -tech -silent
    ALIVE_COUNT=$(wc -l < "$OUTPUT_DIR/alive/alive.txt")
    echo -e "${GREEN}[+] Found $ALIVE_COUNT alive hosts${NC}"
else
    echo -e "${YELLOW}[!] httpx not found, skipping...${NC}"
fi

# Step 4: Technology stack identification
echo -e "${YELLOW}[4] Identifying technology stacks...${NC}"
if [ -f "$OUTPUT_DIR/alive/alive.txt" ]; then
    cut -d' ' -f1 "$OUTPUT_DIR/alive/alive.txt" > "$OUTPUT_DIR/alive/hosts.txt"
    if command -v wappalyzer &> /dev/null; then
        wappalyzer "$OUTPUT_DIR/alive/hosts.txt" > "$OUTPUT_DIR/tech/tech_stack.txt" 2>/dev/null || true
        echo -e "${GREEN}[+] Technology stack identification completed${NC}"
    else
        echo -e "${YELLOW}[!] wappalyzer not found, skipping...${NC}"
    fi
fi

# Step 5: Wayback machine data
echo -e "${YELLOW}[5] Fetching Wayback machine data...${NC}"
if command -v waybackurls &> /dev/null; then
    cat "$OUTPUT_DIR/subdomains/all_subdomains.txt" | waybackurls > "$OUTPUT_DIR/wayback/wayback.txt"
    WAYBACK_COUNT=$(wc -l < "$OUTPUT_DIR/wayback/wayback.txt")
    echo -e "${GREEN}[+] Found $WAYBACK_COUNT historical URLs${NC}"
else
    echo -e "${YELLOW}[!] waybackurls not found, skipping...${NC}"
fi

# Step 6: JavaScript file discovery
echo -e "${YELLOW}[6] Discovering JavaScript files...${NC}"
if [ -f "$OUTPUT_DIR/alive/alive.txt" ]; then
    grep -E '\.js(\?.*)?$' "$OUTPUT_DIR/wayback/wayback.txt" 2>/dev/null | sort -u > "$OUTPUT_DIR/js/js_files.txt" || true
    JS_COUNT=$(wc -l < "$OUTPUT_DIR/js/js_files.txt" 2>/dev/null || echo "0")
    echo -e "${GREEN}[+] Found $JS_COUNT JavaScript files${NC}"
fi

# Step 7: API endpoint discovery
echo -e "${YELLOW}[7] Discovering API endpoints...${NC}"
if [ -f "$OUTPUT_DIR/wayback/wayback.txt" ]; then
    grep -iE '/api/|/v1/|/v2/|graphql|rest' "$OUTPUT_DIR/wayback/wayback.txt" 2>/dev/null | sort -u > "$OUTPUT_DIR/api/api_endpoints.txt" || true
    API_COUNT=$(wc -l < "$OUTPUT_DIR/api/api_endpoints.txt" 2>/dev/null || echo "0")
    echo -e "${GREEN}[+] Found $API_COUNT potential API endpoints${NC}"
fi

# Step 8: Generate summary report
echo -e "${YELLOW}[8] Generating summary report...${NC}"
cat > "$OUTPUT_DIR/recon_summary_$TIMESTAMP.txt" << EOF
Henkel VDP Reconnaissance Summary
==================================
Date: $(date)
Timestamp: $TIMESTAMP

Scope Information:
- Total domains in scope: $DOMAIN_COUNT
- Total subdomains found: $SUBDOMAIN_COUNT
- Total alive hosts: $ALIVE_COUNT
- Total historical URLs: $WAYBACK_COUNT
- Total JavaScript files: $JS_COUNT
- Total API endpoints: $API_COUNT

Files Generated:
- $OUTPUT_DIR/subdomains/all_subdomains.txt
- $OUTPUT_DIR/alive/alive.txt
- $OUTPUT_DIR/tech/tech_stack.txt
- $OUTPUT_DIR/wayback/wayback.txt
- $OUTPUT_DIR/js/js_files.txt
- $OUTPUT_DIR/api/api_endpoints.txt

Next Steps:
1. Review alive hosts for manual testing
2. Analyze JavaScript files for hidden endpoints
3. Test API endpoints for vulnerabilities
4. Check technology stack for known vulnerabilities
5. Focus on dev/test environments first

High-Priority Targets:
EOF

# Add high-priority targets to summary
echo "" >> "$OUTPUT_DIR/recon_summary_$TIMESTAMP.txt"
echo "Development Environments:" >> "$OUTPUT_DIR/recon_summary_$TIMESTAMP.txt"
grep -E '\-dev\.|dev\.' "$OUTPUT_DIR/subdomains/all_subdomains.txt" 2>/dev/null >> "$OUTPUT_DIR/recon_summary_$TIMESTAMP.txt" || echo "None found" >> "$OUTPUT_DIR/recon_summary_$TIMESTAMP.txt"

echo "" >> "$OUTPUT_DIR/recon_summary_$TIMESTAMP.txt"
echo "QA Environments:" >> "$OUTPUT_DIR/recon_summary_$TIMESTAMP.txt"
grep -E '\-qa\.|qa\.' "$OUTPUT_DIR/subdomains/all_subdomains.txt" 2>/dev/null >> "$OUTPUT_DIR/recon_summary_$TIMESTAMP.txt" || echo "None found" >> "$OUTPUT_DIR/recon_summary_$TIMESTAMP.txt"

echo "" >> "$OUTPUT_DIR/recon_summary_$TIMESTAMP.txt"
echo "UAT Environments:" >> "$OUTPUT_DIR/recon_summary_$TIMESTAMP.txt"
grep -E '^uat\-|uat\.' "$OUTPUT_DIR/subdomains/all_subdomains.txt" 2>/dev/null >> "$OUTPUT_DIR/recon_summary_$TIMESTAMP.txt" || echo "None found" >> "$OUTPUT_DIR/recon_summary_$TIMESTAMP.txt"

echo "" >> "$OUTPUT_DIR/recon_summary_$TIMESTAMP.txt"
echo "API Endpoints:" >> "$OUTPUT_DIR/recon_summary_$TIMESTAMP.txt"
grep -E '\-api\.|api\.' "$OUTPUT_DIR/subdomains/all_subdomains.txt" 2>/dev/null >> "$OUTPUT_DIR/recon_summary_$TIMESTAMP.txt" || echo "None found" >> "$OUTPUT_DIR/recon_summary_$TIMESTAMP.txt"

echo -e "${GREEN}[+] Summary report generated${NC}"

# Final summary
echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}Reconnaissance Complete!${NC}"
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}Results saved to: $OUTPUT_DIR${NC}"
echo -e "${GREEN}Summary report: $OUTPUT_DIR/recon_summary_$TIMESTAMP.txt${NC}"
echo ""
echo -e "${YELLOW}Statistics:${NC}"
echo -e "  Domains: $DOMAIN_COUNT"
echo -e "  Subdomains: $SUBDOMAIN_COUNT"
echo -e "  Alive hosts: $ALIVE_COUNT"
echo -e "  Historical URLs: $WAYBACK_COUNT"
echo -e "  JavaScript files: $JS_COUNT"
echo -e "  API endpoints: $API_COUNT"
echo ""
echo -e "${YELLOW}Next steps:${NC}"
echo -e "  1. Review the summary report"
echo -e "  2. Start manual testing on high-priority targets"
echo -e "  3. Run vulnerability scanners on alive hosts"
echo -e "  4. Analyze JavaScript files for hidden endpoints"
echo ""
echo -e "${GREEN}Happy hunting!${NC}"
