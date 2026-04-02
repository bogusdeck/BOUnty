# Henkel VDP - Bug Bounty Starting Point

## Scope Overview
- **Total Assets**: 239 in-scope assets
- **Unique Domains**: 236
- **Asset Types**: Wildcard domains and specific URLs
- **Max Severity**: Critical
- **Bounty Eligible**: No (VDP only - submissions accepted but no bounty)

## High-Priority Targets

### Development & Test Environments
These are often less secure and good starting points:

```
aliportal-dev.henkel.cn
aliyunportal-dev.henkel.cn
base-qa.henkel-consumer-brands.cn
fc-qa.henkel-consumer-brands.cn
tpm-qa.henkel-consumer-brands.cn
uat-smc-analyzer.henkel-consumer-brands.cn
uat.ipad.shrndconsumer.henkel-consumer-brands.cn
uat.www.shrndconsumer.henkel-consumer-brands.cn
test-api.ar.magic-mirror.cn
test-api.mini.magic-mirror.cn
test-console.ar.magic-mirror.cn
```

### API Endpoints
```
api.ar.magic-mirror.cn
api.mini.magic-mirror.cn
scrm-weconnect-api.schwarzkopfclub.com.cn
```

### Authentication Systems
```
auth.eshop-henkel-adhesives.cn
```

### AI/ML Services
```
aigc.henkel.cn
aigc.magic-mirror.cn
magic-mirror.cn
console.ar.magic-mirror.cn
```

## Domain Categories

### Main Corporate Domains
- `henkel.com`
- `henkel.cn`
- `henkel-adhesives.com`
- `henkel-adhesives.cn`
- `henkelgroup.cloud`
- `henkelgroup.net`

### Consumer Brands
- `loctite.com` (and 50+ regional variants)
- `schwarzkopf.de` (and wildcard `*.schwarzkopf.*`)
- `persil.de`
- `syoss.de`
- `got2b.com`
- `prittworld.com`
- `pattex.com`
- `somat.*`
- `perwoll.*`
- `taft.*`
- `teroson.*`
- `ceresit.*`
- `indola.*`
- `silan.*`

### Hair Care Brands
- `joico.com` (and regional variants)
- `devacurl.com`
- `devacurlpro.com`
- `pravana.com`
- `kenraprofessional.com`
- `sexyhair.com`
- `alternahaircare.com`
- `colorsmith.ie`
- `mydentitycolor.com`

### Regional Sites
- 50+ country-specific domains
- Multiple TLDs per brand (.com, .de, .it, .es, .fr, .nl, .be, etc.)

## Testing Strategy

### Focus Areas (Based on Out-of-Scope List)

#### High-Impact Vulnerabilities
1. **SSRF with proven impact** (not just blind pingbacks)
2. **IDOR on sensitive endpoints**
3. **Authentication bypass** on dev environments
4. **Business logic flaws** in e-commerce flows
5. **Privilege escalation** in admin panels
6. **SQL Injection** with data exfiltration
7. **Stored XSS** with demonstrated business impact

#### Target Areas
- **Dev/Test environments**: Often have weaker security controls
- **API endpoints**: Look for authentication/authorization issues
- **AI/ML services**: May have input validation issues
- **Authentication systems**: Critical for account takeover
- **E-commerce flows**: Business logic vulnerabilities

### Out of Scope (Do NOT Report)
- POST/GET XSS without demonstrated business impact
- Social Media Link Hijacking
- API key disclosure without proven impact
- AEM Information disclosure (public data only)
- WordPress usernames disclosure
- CAPTCHA abuse without proven exploitation
- Pre-Auth Account takeover/OAuth squatting
- Self-XSS
- Verbose messages without sensitive information
- CORS misconfiguration on non-sensitive endpoints
- Missing cookie flags
- Missing security headers
- CSRF with no or low impact
- Autocomplete attribute presence
- Reverse tabnabbing
- Rate-limit bypasses
- Best practices violations
- Clickjacking without proven impact
- CSV Injection
- Session invalidation issues
- Token leakage to third parties
- Email spoofing, SPF, DMARC, DKIM issues
- HTML Content injection (HTMLi)
- Username/email enumeration
- Email bombing
- HTTP Request smuggling without impact
- Homograph attacks
- XMLRPC enabled
- Banner grabbing/Version disclosure
- Metadata issues
- Same-site scripting
- Subdomain takeover without actual takeover
- Arbitrary file upload without proof
- Blind SSRF without business impact
- Google Maps API key issues
- Host header injection without impact
- Open redirect without impact
- PHPinfo without sensitive info
- SSL/TLS misconfigurations

## Testing Checklist

### Reconnaissance
- [ ] Subdomain enumeration for wildcard domains
- [ ] Technology stack identification
- [ ] Endpoint discovery
- [ ] API documentation hunting
- [ ] JavaScript file analysis

### Authentication & Authorization
- [ ] Test login flows on all domains
- [ ] Check for authentication bypasses
- [ ] Test session management
- [ ] Verify 2FA implementation
- [ ] Check password reset flows

### API Testing
- [ ] Enumerate API endpoints
- [ ] Test authentication/authorization
- [ ] Check for IDOR vulnerabilities
- [ ] Test input validation
- [ ] Look for SSRF opportunities

### Business Logic
- [ ] Test e-commerce flows
- [ ] Check payment processing
- [ ] Test coupon/discount codes
- [ ] Verify user role permissions
- [ ] Test file upload functionality

### Injection Vulnerabilities
- [ ] SQL injection testing
- [ ] XSS testing (with impact demonstration)
- [ ] Command injection
- [ ] Template injection

### Configuration Issues
- [ ] Check for exposed admin panels
- [ ] Test for information disclosure
- [ ] Verify CORS configuration
- [ ] Check security headers

## Tools Suggested

### Reconnaissance
- `subfinder` - Subdomain enumeration
- `amass` - DNS enumeration
- `httpx` - HTTP probing
- `nuclei` - Vulnerability scanning
- `waybackurls` - Historical URLs

### API Testing
- `burp suite` - Web application testing
- `postman` - API testing
- `swagger` - API documentation

### Automation
- Custom scripts for specific targets
- Workflow automation for repeated tests

## Important Notes

### Disclosure Policy
- Do NOT discuss this program or vulnerabilities outside the program
- Follow HackerOne disclosure guidelines
- Get express consent before any external discussion

### Program Rules
- Provide detailed reports with reproducible steps
- Submit one vulnerability per report (unless chaining required)
- First report received gets triaged (if reproducible)
- Multiple vulnerabilities from one issue = one report
- NO social engineering (phishing, vishing, smishing)
- Avoid privacy violations, data destruction, service interruption
- Only interact with accounts you own or have permission for
- **AI-generated reports without real testing will be closed as 'Not Applicable'**

### Testing Requirements
- Add header: `X-HackerOne-Research: [H1 username]`
- Use HackerOne alias for account creation
- No account licenses or expense refunds provided

## Next Steps

1. **Start with dev/test environments** - Lower security, higher chance of findings
2. **Focus on API endpoints** - Often have authentication/authorization issues
3. **Test authentication flows** - Critical for account takeover scenarios
4. **Look for business logic flaws** - High impact, often overlooked
5. **Document everything** - Detailed reports required for triage

## Quick Start Commands

```bash
# Extract domains from scope
tail -n +2 scopes_for_henkel_vdp_at_2026-04-01_09_34_52_UTC.csv | cut -d',' -f1 | sed 's/\*\.//g' | sed 's/\.$//g' | sed 's/\/$//g' | sort -u > domains.txt

# Subdomain enumeration (for wildcard domains)
subfinder -dL domains.txt -o subdomains.txt

# HTTP probing
httpx -l subdomains.txt -o alive.txt

# Vulnerability scanning
nuclei -l alive.txt -t nuclei-templates/ -o findings.txt
```

---

**Last Updated**: 2026-04-01
**Program**: Henkel VDP
**Platform**: HackerOne
