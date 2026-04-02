#!/bin/bash

# Henkel VDP - Tool Installation Script
# Installs all required tools for reconnaissance

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${GREEN}[*] Henkel VDP - Tool Installation${NC}"
echo ""

# Check for Go
if ! command -v go &> /dev/null; then
    echo -e "${RED}[!] Go is not installed${NC}"
    echo -e "${YELLOW}[!] Please install Go from https://golang.org/dl/${NC}"
    exit 1
fi

echo -e "${GREEN}[+] Go is installed: $(go version)${NC}"
echo ""

# Check for Node.js
if ! command -v npm &> /dev/null; then
    echo -e "${YELLOW}[!] npm is not installed. Some tools may not work.${NC}"
    echo -e "${YELLOW}[!] Please install Node.js from https://nodejs.org/${NC}"
else
    echo -e "${GREEN}[+] npm is installed: $(npm --version)${NC}"
fi

echo ""
echo -e "${YELLOW}[*] Installing Go tools...${NC}"

# Install Go tools
echo -e "${GREEN}[+] Installing subfinder...${NC}"
go install -v github.com/projectdiscovery/subfinder/v2/cmd/subfinder@latest

echo -e "${GREEN}[+] Installing amass...${NC}"
go install -v github.com/owasp-amass/amass/v4/cmd/amass@latest

echo -e "${GREEN}[+] Installing httpx...${NC}"
go install -v github.com/projectdiscovery/httpx/cmd/httpx@latest

echo -e "${GREEN}[+] Installing waybackurls...${NC}"
go install -v github.com/tomnomnom/waybackurls@latest

echo -e "${GREEN}[+] Installing nuclei...${NC}"
go install -v github.com/projectdiscovery/nuclei/v3/cmd/nuclei@latest

echo -e "${GREEN}[+] Installing katana...${NC}"
go install -v github.com/projectdiscovery/katana/cmd/katana@latest

echo -e "${GREEN}[+] Installing ffuf...${NC}"
go install -v github.com/ffuf/ffuf/v2@latest

echo -e "${GREEN}[+] Installing assetfinder...${NC}"
go install -v github.com/projectdiscovery/assetfinder/cmd/assetfinder@latest

echo -e "${GREEN}[+] Installing dnsx...${NC}"
go install -v github.com/projectdiscovery/dnsx/cmd/dnsx@latest

echo -e "${GREEN}[+] Installing naabu...${NC}"
go install -v github.com/projectdiscovery/naabu/v2/cmd/naabu@latest

echo ""
echo -e "${YELLOW}[*] Installing Node.js tools...${NC}"

if command -v npm &> /dev/null; then
    echo -e "${GREEN}[+] Installing wappalyzer...${NC}"
    npm install -g wappalyzer
else
    echo -e "${YELLOW}[!] Skipping Node.js tools (npm not found)${NC}"
fi

echo ""
echo -e "${GREEN}[*] Checking PATH configuration...${NC}"

# Check if GOPATH/bin is in PATH
if [[ ":$PATH:" != *":$HOME/go/bin:"* ]]; then
    echo -e "${YELLOW}[!] Adding \$HOME/go/bin to PATH${NC}"
    echo 'export PATH=$PATH:$HOME/go/bin' >> ~/.zshrc
    echo 'export PATH=$PATH:$HOME/go/bin' >> ~/.bashrc 2>/dev/null || true
    echo -e "${YELLOW}[!] Please run: source ~/.zshrc${NC}"
    echo -e "${YELLOW}[!] Or restart your terminal${NC}"
else
    echo -e "${GREEN}[+] PATH is correctly configured${NC}"
fi

echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}Installation Complete!${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""
echo -e "${YELLOW}Installed Tools:${NC}"
echo -e "  subfinder - Subdomain enumeration"
echo -e "  amass - DNS enumeration"
echo -e "  httpx - HTTP probing"
echo -e "  waybackurls - Wayback machine"
echo -e "  nuclei - Vulnerability scanning"
echo -e "  katana - Web crawling"
echo -e "  ffuf - Fuzzing"
echo -e "  assetfinder - Asset discovery"
echo -e "  dnsx - DNS enumeration"
echo -e "  naabu - Port scanning"
echo -e "  wappalyzer - Technology identification"
echo ""
echo -e "${YELLOW}Next Steps:${NC}"
echo -e "  1. Make scripts executable: chmod +x *.sh"
echo -e "  2. Run reconnaissance: ./recon.sh"
echo -e "  3. Check RECON_README.md for details"
echo ""
echo -e "${GREEN}Happy hunting!${NC}"
