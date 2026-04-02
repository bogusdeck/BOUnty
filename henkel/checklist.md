# Henkel VDP - Testing Checklist

## Phase 1: Reconnaissance

### Subdomain Enumeration
- [ ] Run subfinder on all wildcard domains
- [ ] Run amass for additional subdomains
- [ ] Check DNS records for each domain
- [ ] Identify alive hosts using httpx
- [ ] Save results to `subdomains.txt` and `alive.txt`

### Technology Stack Identification
- [ ] Run Wappalyzer/BuiltWith on main domains
- [ ] Identify web servers (Apache, Nginx, IIS)
- [ ] Detect frameworks (React, Angular, Vue, etc.)
- [ ] Find CMS platforms (WordPress, AEM, etc.)
- [ ] Note JavaScript libraries and versions

### Endpoint Discovery
- [ ] Crawl websites for hidden endpoints
- [ ] Check robots.txt files
- [ ] Analyze sitemap.xml files
- [ ] Extract URLs from JavaScript files
- [ ] Check wayback machine for historical endpoints
- [ ] Look for API documentation

### JavaScript Analysis
- [ ] Download all JavaScript files
- [ ] Search for API endpoints in JS files
- [ ] Look for hardcoded credentials/tokens
- [ ] Find hidden parameters and endpoints
- [ ] Check for debug/development code

## Phase 2: Authentication & Authorization

### Login Flows
- [ ] Test all login forms across domains
- [ ] Check for SQL injection in login
- [ ] Test username enumeration
- [ ] Verify password strength requirements
- [ ] Check for account lockout mechanisms
- [ ] Test remember me functionality

### Authentication Bypass
- [ ] Test for missing authentication on sensitive endpoints
- [ ] Check for session fixation
- [ ] Test session hijacking scenarios
- [ ] Verify session timeout configuration
- [ ] Check for concurrent session limits

### Password Reset
- [ ] Test password reset flows
- [ ] Check for token predictability
- [ ] Verify token expiration
- [ ] Test host header injection in reset emails
- [ ] Check for user enumeration in reset flow

### Two-Factor Authentication
- [ ] Test 2FA implementation (if present)
- [ ] Check for 2FA bypass methods
- [ ] Verify backup code functionality
- [ ] Test 2FA enforcement on sensitive actions

### Session Management
- [ ] Test session invalidation on logout
- [ ] Check session fixation protection
- [ ] Verify secure cookie flags
- [ ] Test session timeout behavior
- [ ] Check for session sharing across subdomains

## Phase 3: API Testing

### API Discovery
- [ ] Enumerate all API endpoints
- [ ] Document API versions
- [ ] Identify authentication methods
- [ ] Check for API documentation
- [ ] Test for unauthenticated endpoints

### Authentication & Authorization
- [ ] Test API authentication mechanisms
- [ ] Check for missing authentication
- [ ] Test API key validation
- [ ] Verify JWT token validation
- [ ] Check for authorization bypasses

### IDOR Testing
- [ ] Test user ID manipulation
- [ ] Check for object ID enumeration
- [ ] Test access to other users' data
- [ ] Verify permission checks on all endpoints
- [ ] Test horizontal/vertical privilege escalation

### Input Validation
- [ ] Test SQL injection in API parameters
- [ ] Check for command injection
- [ ] Test XSS in API responses
- [ ] Verify file upload validation
- [ ] Test parameter pollution

### SSRF Testing
- [ ] Identify SSRF-prone parameters
- [ ] Test internal network access
- [ ] Check for cloud metadata access
- [ ] Test DNS rebinding attacks
- [ ] Verify impact demonstration

## Phase 4: Business Logic

### E-commerce Flows
- [ ] Test product purchase flow
- [ ] Check for price manipulation
- [ ] Test coupon/discount code abuse
- [ ] Verify inventory validation
- [ ] Test payment amount manipulation

### User Roles & Permissions
- [ ] Test admin panel access
- [ ] Check for privilege escalation
- [ ] Verify role-based access controls
- [ ] Test permission bypasses
- [ ] Check for hidden admin features

### File Operations
- [ ] Test file upload functionality
- [ ] Check for file type validation
- [ ] Test file size limits
- [ ] Verify file storage location
- [ ] Test for file inclusion vulnerabilities

### Workflow Testing
- [ ] Test multi-step workflows
- [ ] Check for state manipulation
- [ ] Test race conditions
- [ ] Verify transaction integrity
- [ ] Test for logic bypasses

## Phase 5: Injection Vulnerabilities

### SQL Injection
- [ ] Test all input fields for SQLi
- [ ] Check for error-based SQLi
- [ ] Test blind SQLi (time-based)
- [ ] Verify parameterized queries
- [ ] Test UNION-based SQLi

### XSS Testing
- [ ] Test reflected XSS in all parameters
- [ ] Check for stored XSS in user inputs
- [ ] Test DOM-based XSS
- [ ] Verify CSP implementation
- [ ] Document business impact for any findings

### Command Injection
- [ ] Test OS command injection
- [ ] Check for eval() usage
- [ ] Test template injection
- [ ] Verify input sanitization
- [ ] Check for code injection

### Other Injections
- [ ] Test LDAP injection
- [ ] Check for XPath injection
- [ ] Test NoSQL injection
- [ ] Verify header injection
- [ ] Test for CRLF injection

## Phase 6: Configuration & Information Disclosure

### Security Headers
- [ ] Check for missing security headers
- [ ] Verify CSP configuration
- [ ] Test HSTS implementation
- [ ] Check X-Frame-Options
- [ ] Verify X-Content-Type-Options

### Information Disclosure
- [ ] Check for verbose error messages
- [ ] Test for debug endpoints
- [ ] Verify server version disclosure
- [ ] Check for stack traces
- [ ] Test for sensitive data in comments

### CORS Configuration
- [ ] Test CORS misconfiguration
- [ ] Check for wildcard origins
- [ ] Verify credential handling
- [ ] Test for CORS bypass
- [ ] Check for sensitive data exposure

### Admin Panels
- [ ] Search for exposed admin interfaces
- [ ] Test default credentials
- [ ] Check for admin panel access
- [ ] Verify authentication requirements
- [ ] Test for admin functionality

## Phase 7: Dev/Test Environment Specific

### Development Servers
- [ ] Test all `-dev` subdomains
- [ ] Check for debug endpoints
- [ ] Test for weaker authentication
- [ ] Look for test data exposure
- [ ] Check for development tools

### QA/Staging Environments
- [ ] Test all `-qa` subdomains
- [ ] Check for staging data exposure
- [ ] Test for production data access
- [ ] Verify environment separation
- [ ] Look for test credentials

### UAT Environments
- [ ] Test all `uat-` subdomains
- [ ] Check for UAT-specific vulnerabilities
- [ ] Test for production access
- [ ] Verify UAT data isolation
- [ ] Look for test accounts

## Phase 8: AI/ML Services

### AI Service Testing
- [ ] Test `aigc.henkel.cn` for vulnerabilities
- [ ] Check `aigc.magic-mirror.cn` for issues
- [ ] Test input validation in AI endpoints
- [ ] Check for prompt injection
- [ ] Verify output sanitization

### Magic Mirror Service
- [ ] Test `magic-mirror.cn` endpoints
- [ ] Check API endpoints for auth issues
- [ ] Test console access controls
- [ ] Verify data handling
- [ ] Check for model extraction

## Phase 9: Regional & Brand-Specific Testing

### Regional Sites
- [ ] Test authentication across regional domains
- [ ] Check for SSO implementation
- [ ] Test for region-specific vulnerabilities
- [ ] Verify data localization
- [ ] Check for regional API differences

### Brand-Specific Features
- [ ] Test brand-specific functionality
- [ ] Check for brand-specific APIs
- [ ] Test for cross-brand vulnerabilities
- [ ] Verify brand isolation
- [ ] Check for shared components

## Phase 10: Reporting & Documentation

### Vulnerability Documentation
- [ ] Document all findings with screenshots
- [ ] Create reproducible steps for each issue
- [ ] Estimate severity and impact
- [ ] Verify findings are in scope
- [ ] Check for duplicates

### Report Preparation
- [ ] Write clear, detailed reports
- [ ] Include proof-of-concept code
- [ ] Demonstrate business impact
- [ ] Follow disclosure policy
- [ ] Submit one vulnerability per report

### Quality Check
- [ ] Verify report meets program requirements
- [ ] Check for AI-generated content issues
- [ ] Ensure reproducibility
- [ ] Demonstrate real impact
- [ ] Follow HackerOne guidelines

## Priority Targets

### Immediate Testing (High Priority)
1. All `-dev` subdomains
2. All `-qa` subdomains
3. All `uat-` subdomains
4. API endpoints
5. Authentication systems
6. AI/ML services

### Secondary Testing (Medium Priority)
1. Main corporate domains
2. Consumer brand websites
3. Regional sites
4. E-commerce functionality
5. User account features

### Ongoing Testing (Low Priority)
1. Marketing sites
2. Static content pages
3. Public documentation
4. Blog sites
5. Social media links

## Tools & Commands

### Reconnaissance
```bash
# Subdomain enumeration
subfinder -dL domains.txt -o subdomains.txt
amass enum -df domains.txt -o amass_results.txt

# HTTP probing
httpx -l subdomains.txt -o alive.txt -status-code

# Technology identification
wappalyzer domains.txt > tech_stack.txt

# Wayback machine
waybackurls domains.txt > wayback.txt
```

### Vulnerability Scanning
```bash
# Nuclei scanning
nuclei -l alive.txt -t nuclei-templates/ -o findings.txt

# Custom scanning
nuclei -l alive.txt -t custom-templates/ -o custom_findings.txt
```

### API Testing
```bash
# API endpoint discovery
katana -u alive.txt -d 5 -o api_endpoints.txt

# API testing
ffuf -u https://target.com/api/FUZZ -w wordlist.txt
```

## Notes

### Important Reminders
- Add `X-HackerOne-Research: [H1 username]` header to all requests
- Use HackerOne alias for account creation
- Only test on in-scope assets
- Do NOT test out-of-scope vulnerabilities
- Provide detailed, reproducible reports
- Demonstrate business impact
- One vulnerability per report

### Out of Scope (Do NOT Report)
- XSS without demonstrated business impact
- Missing security headers
- Missing cookie flags
- CSRF with low/no impact
- Best practices violations
- Clickjacking without impact
- Username enumeration
- Email bombing
- Banner grabbing
- Version disclosure
- SSL/TLS misconfigurations
- And all other items listed in program rules

### Success Criteria
- Find vulnerabilities with clear business impact
- Provide detailed reproduction steps
- Demonstrate real-world exploitability
- Follow all program rules
- Submit high-quality reports

---

**Last Updated**: 2026-04-01
**Program**: Henkel VDP
**Platform**: HackerOne
