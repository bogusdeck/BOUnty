#!/bin/bash

# Henkel VDP - JavaScript Analyzer
# Analyzes JavaScript files for hidden endpoints, API keys, and sensitive data

set -e

OUTPUT_DIR="recon_results"
JS_FILE="$OUTPUT_DIR/js/js_files.txt"
ANALYSIS_DIR="$OUTPUT_DIR/js_analysis"

echo -e "${GREEN}[*] Analyzing JavaScript files...${NC}"

# Create analysis directory
mkdir -p "$ANALYSIS_DIR"

if [ ! -f "$JS_FILE" ]; then
    echo -e "${RED}[!] JavaScript files list not found. Run recon.sh first${NC}"
    exit 1
fi

echo -e "${YELLOW}[+] Extracting API endpoints from JavaScript...${NC}"
grep -hEo '(https?://[^"'\'' ]+/api/[^"'\'' ]*)' "$JS_FILE" 2>/dev/null | sort -u > "$ANALYSIS_DIR/api_endpoints.txt" || true

echo -e "${YELLOW}[+] Extracting potential API keys...${NC}"
grep -hEi '(api[_-]?key|apikey|access[_-]?token|auth[_-]?token|secret[_-]?key|private[_-]?key)[[:space:]]*[:=][[:space:]]*["\'']?[a-zA-Z0-9_\-]{16,}' "$JS_FILE" 2>/dev/null > "$ANALYSIS_DIR/potential_keys.txt" || true

echo -e "${YELLOW}[+] Extracting hidden endpoints...${NC}"
grep -hEo '["\''][/][a-zA-Z0-9_\-/]+["\'']' "$JS_FILE" 2>/dev/null | grep -vE '["\''][/][/]' | sort -u > "$ANALYSIS_DIR/hidden_endpoints.txt" || true

echo -e "${YELLOW}[+] Extracting internal URLs...${nc}"
grep -hEo '(https?://(?:localhost|127\.0\.0\.1|10\.|172\.(1[6-9]|2[0-9]|3[0-1])\.|192\.168\.)[^"'\'' ]*)' "$JS_FILE" 2>/dev/null | sort -u > "$ANALYSIS_DIR/internal_urls.txt" || true

echo -e "${YELLOW}[+] Extracting debug/development code...${NC}"
grep -hEi '(console\.log|console\.debug|console\.warn|debugger|TODO|FIXME|XXX)' "$JS_FILE" 2>/dev/null > "$ANALYSIS_DIR/debug_code.txt" || true

# Count results
API_ENDPOINTS=$(wc -l < "$ANALYSIS_DIR/api_endpoints.txt" 2>/dev/null || echo "0")
POTENTIAL_KEYS=$(wc -l < "$ANALYSIS_DIR/potential_keys.txt" 2>/dev/null || echo "0")
HIDDEN_ENDPOINTS=$(wc -l < "$ANALYSIS_DIR/hidden_endpoints.txt" 2>/dev/null || echo "0")
INTERNAL_URLS=$(wc -l < "$ANALYSIS_DIR/internal_urls.txt" 2>/dev/null || echo "0")
DEBUG_CODE=$(wc -l < "$ANALYSIS_DIR/debug_code.txt" 2>/dev/null || echo "0")

echo -e "${GREEN}[+] JavaScript analysis complete${NC}"
echo ""
echo -e "${YELLOW}Results:${NC}"
echo -e "  API endpoints: $API_ENDPOINTS"
echo -e "  Potential keys: $POTENTIAL_KEYS"
echo -e "  Hidden endpoints: $HIDDEN_ENDPOINTS"
echo -e "  Internal URLs: $INTERNAL_URLS"
echo -e "  Debug code instances: $DEBUG_CODE"
echo ""
echo -e "${GREEN}[*] Analysis results saved to: $ANALYSIS_DIR${NC}"
