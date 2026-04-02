#!/bin/bash

# Henkel VDP - High-Priority Target Scanner
# Focuses on dev/test environments and API endpoints

set -e

OUTPUT_DIR="recon_results"
HIGH_PRIORITY_FILE="$OUTPUT_DIR/high_priority_targets.txt"

echo -e "${GREEN}[*] Scanning for high-priority targets...${NC}"

# Create output directory
mkdir -p "$OUTPUT_DIR"

# Extract high-priority targets from all subdomains
if [ -f "$OUTPUT_DIR/subdomains/all_subdomains.txt" ]; then
    echo -e "${YELLOW}[+] Identifying development environments...${NC}"
    grep -E '\-dev\.|dev\.' "$OUTPUT_DIR/subdomains/all_subdomains.txt" > "$OUTPUT_DIR/dev_targets.txt" 2>/dev/null || true

    echo -e "${YELLOW}[+] Identifying QA environments...${NC}"
    grep -E '\-qa\.|qa\.' "$OUTPUT_DIR/subdomains/all_subdomains.txt" > "$OUTPUT_DIR/qa_targets.txt" 2>/dev/null || true

    echo -e "${YELLOW}[+] Identifying UAT environments...${NC}"
    grep -E '^uat\-|uat\.' "$OUTPUT_DIR/subdomains/all_subdomains.txt" > "$OUTPUT_DIR/uat_targets.txt" 2>/dev/null || true

    echo -e "${YELLOW}[+] Identifying API endpoints...${NC}"
    grep -E '\-api\.|api\.' "$OUTPUT_DIR/subdomains/all_subdomains.txt" > "$OUTPUT_DIR/api_targets.txt" 2>/dev/null || true

    echo -e "${YELLOW}[+] Identifying test environments...${NC}"
    grep -E '\-test\.|test\.' "$OUTPUT_DIR/subdomains/all_subdomains.txt" > "$OUTPUT_DIR/test_targets.txt" 2>/dev/null || true

    echo -e "${YELLOW}[+] Identifying staging environments...${NC}"
    grep -E '\-staging\.|staging\.' "$OUTPUT_DIR/subdomains/all_subdomains.txt" > "$OUTPUT_DIR/staging_targets.txt" 2>/dev/null || true

    # Combine all high-priority targets
    cat "$OUTPUT_DIR/dev_targets.txt" "$OUTPUT_DIR/qa_targets.txt" "$OUTPUT_DIR/uat_targets.txt" \
        "$OUTPUT_DIR/api_targets.txt" "$OUTPUT_DIR/test_targets.txt" "$OUTPUT_DIR/staging_targets.txt" 2>/dev/null | \
        sort -u > "$HIGH_PRIORITY_FILE"

    TOTAL=$(wc -l < "$HIGH_PRIORITY_FILE" 2>/dev/null || echo "0")
    DEV=$(wc -l < "$OUTPUT_DIR/dev_targets.txt" 2>/dev/null || echo "0")
    QA=$(wc -l < "$OUTPUT_DIR/qa_targets.txt" 2>/dev/null || echo "0")
    UAT=$(wc -l < "$OUTPUT_DIR/uat_targets.txt" 2>/dev/null || echo "0")
    API=$(wc -l < "$OUTPUT_DIR/api_targets.txt" 2>/dev/null || echo "0")
    TEST=$(wc -l < "$OUTPUT_DIR/test_targets.txt" 2>/dev/null || echo "0")
    STAGING=$(wc -l < "$OUTPUT_DIR/staging_targets.txt" 2>/dev/null || echo "0")

    echo -e "${GREEN}[+] High-priority target analysis complete${NC}"
    echo ""
    echo -e "${YELLOW}Summary:${NC}"
    echo -e "  Development: $DEV"
    echo -e "  QA: $QA"
    echo -e "  UAT: $UAT"
    echo -e "  API: $API"
    echo -e "  Test: $TEST"
    echo -e "  Staging: $STAGING"
    echo -e "  ${GREEN}Total: $TOTAL${NC}"
    echo ""
    echo -e "${GREEN}[*] High-priority targets saved to: $HIGH_PRIORITY_FILE${NC}"

else
    echo -e "${RED}[!] Subdomain file not found. Run recon.sh first${NC}"
    exit 1
fi
