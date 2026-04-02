# Henkel VDP - Updated Security Findings

**Date**: 2026-04-01
**Program**: Henkel VDP
**Platform**: HackerOne
**Researcher**: [Your HackerOne Username]
**Last Updated**: 2026-04-01 18:20 UTC

---

## 🚨 UPDATED CRITICAL FINDINGS

### 5. **Azure AD Configuration Disclosure - api.cloudportal.henkelgroup.cloud**

**Severity**: Medium
**Target**: `https://api.cloudportal.henkelgroup.cloud`
**Technology**: Azure AD Authentication

#### Vulnerability Details:

**Azure AD Information Disclosure**:
```
HTTP/1.1 401 Unauthorized
WWW-Authenticate: Bearer realm="api.cloudportal.henkelgroup.cloud"
authorization_uri="https://login.windows.net/e8701075-0d9e-4ea1-991d-5a0d110a5d29/oauth2/authorize"
resource_id="2d7e49ee-b0fa-4983-bc27-d20d3c4ab933"
```

**Exposed Information**:
- **Azure AD Tenant ID**: `e8701075-0d9e-4ea1-991d-5a0d110a5d29`
- **Resource ID**: `2d7e49ee-b0fa-4983-bc27-d20d3c4ab933`
- **Authentication Realm**: `api.cloudportal.henkelgroup.cloud`
- **Authorization URI**: Complete Azure AD OAuth2 endpoint

#### Impact:
- **Tenant Enumeration**: Azure AD tenant ID exposed
- **Resource Identification**: Specific Azure resource IDs disclosed
- **Authentication Architecture**: OAuth2 implementation details revealed
- **Infrastructure Mapping**: Azure AD integration structure exposed

#### Affected Endpoints:
- `https://api.cloudportal.henkelgroup.cloud` (Production)
- `https://api.dev.cloudportal.henkelgroup.cloud` (Development)

#### Reproduction Steps:
1. Send request to `https://api.cloudportal.henkelgroup.cloud`
2. Observe 401 Unauthorized response
3. Extract Azure AD tenant and resource IDs from WWW-Authenticate header
4. Note same tenant ID used across production and development

---

### 6. **Development Environment Azure AD Disclosure - api.dev.cloudportal.henkelgroup.cloud**

**Severity**: Medium
**Target**: `https://api.dev.cloudportal.henkelgroup.cloud`

#### Vulnerability Details:

**Shared Azure AD Tenant**:
```
HTTP/1.1 401 Unauthorized
WWW-Authenticate: Bearer realm="api.dev.cloudportal.henkelgroup.cloud"
authorization_uri="https://login.windows.net/e8701075-0d9e-4ea1-991d-5a0d110a5d29/oauth2/authorize"
resource_id="3cf96db2-59bf-4951-baf4-48d6095164ed"
```

**Critical Finding**:
- **Same Tenant ID**: `e8701075-0d9e-4ea1-991d-5a0d110a5d29` (shared with production)
- **Different Resource ID**: `3cf96db2-59bf-4951-baf4-48d6095164ed`
- **Development-Production Link**: Same Azure AD tenant for both environments

#### Impact:
- **Tenant Compromise Risk**: Compromised dev environment affects production
- **Shared Authentication**: Same Azure AD tenant across environments
- **Cross-Environment Access**: Potential for dev-to-production access
- **Security Boundary Blurring**: Development and production not properly isolated

#### Reproduction Steps:
1. Send request to `https://api.dev.cloudportal.henkelgroup.cloud`
2. Observe 401 Unauthorized response
3. Compare tenant ID with production environment
4. Note shared Azure AD tenant across environments

---

## 📊 UPDATED RECONNAISSANCE SUMMARY

**Total Subdomains Discovered**: 5,047 (↑ 811 from initial)
**High-Priority Targets**: 354+
**Live APIs Found**: 10+ (↑ 4 from initial)
**Admin Panels Found**: 1 (Directus)
**Azure AD Services**: 2

### Technology Stack Identified:
- **Directus CMS** (Headless CMS)
- **Azure AD** (Authentication)
- **Apache** (Web Server)
- **AWS API Gateway** (API Management)
- **Cloudflare** (CDN/Security)
- **AR Makeup API** (Augmented Reality)
- **Magic Mirror Services** (AI/ML)

---

## 🎯 NEW LIVE TARGETS DISCOVERED

### Production APIs:
- ✅ `api.cloudportal.henkelgroup.cloud` - HTTP 401 (Azure AD)
- ✅ `api.martech.henkelgroup.cloud` - HTTP 404 (JSON API)
- ✅ `api.henkellink.henkel.cn` - HTTP 404 (JSON API)
- ⚠️ `api.henkelgroup.cloud` - No response

### Development APIs:
- ✅ `api.dev.cloudportal.henkelgroup.cloud` - HTTP 401 (Azure AD)
- ✅ `api.cloud-eshop-devtest.henkel-adhesives.com` - HTTP 404
- ✅ `api.cloud-eshop-uat.henkel-adhesives.com` - HTTP 404

### E-commerce APIs:
- ✅ `api.cloud-eshop.henkel-adhesives.com` - HTTP 404
- ✅ `api.cp.henkel-consumer-brands.cn` - HTTP 404 (CloudFlare)
- ✅ `api.raqn.io` - HTTP 404 (JSON)

---

## 🔍 ADDITIONAL SECURITY OBSERVATIONS

### API Error Patterns:

**Structured Error Responses**:
```json
// api.martech.henkelgroup.cloud
{
  "code": 404,
  "timestamp": "4/1/2026",
  "path": "/",
  "method": "GET",
  "message": "Cannot GET /"
}
```

**Request ID Disclosure**:
```json
// api.henkellink.henkel.cn
{
  "timestamp": "2026-04-01T18:20:20.136+00:00",
  "path": "/",
  "status": 404,
  "error": "Not Found",
  "requestId": "48f789d0-21782"
}
```

**CloudFlare Router Errors**:
```
// api.cp.henkel-consumer-brands.cn
404 Not Found: Requested route ('api.cp.henkel-consumer-brands.cn') does not exist.
```

---

## 🚨 UPDATED VULNERABILITY ASSESSMENT

### Critical Issues:
1. **Azure AD Tenant Disclosure** - Production and development share same tenant
2. **Directus Information Disclosure** - File paths and version information
3. **CORS Misconfiguration** - Wildcard origin on critical API

### High-Impact Issues:
4. **Azure AD Resource ID Disclosure** - Specific resource identifiers exposed
5. **Configuration Disclosure** - Super admin token requirements revealed
6. **Error Code Enumeration** - Systematic error discovery possible

### Medium-Impact Issues:
7. **Version Disclosure** - API versions and technology stacks exposed
8. **Request ID Disclosure** - Debugging information exposed
9. **Structured Error Messages** - System architecture revealed

---

## 📋 TESTING RECOMMENDATIONS (UPDATED)

### Immediate Priority:

1. **Azure AD Security Analysis**:
   - Test for token reuse between dev and production
   - Check for cross-environment access
   - Analyze Azure AD configuration
   - Test for authentication bypasses

2. **Directus Deep Dive**:
   - Test for known Directus vulnerabilities (CVE-2023-4372, etc.)
   - Check for authentication bypasses
   - Analyze public data endpoints
   - Test for IDOR vulnerabilities

3. **API Security Testing**:
   - Test all discovered Azure AD endpoints
   - Check for authorization bypasses
   - Analyze error code patterns
   - Test for injection vulnerabilities

### Secondary Priority:

1. **E-commerce API Testing**:
   - Test cloud-eshop endpoints for vulnerabilities
   - Check for payment processing issues
   - Analyze authentication mechanisms
   - Test for business logic flaws

2. **Development Environment Security**:
   - Verify proper isolation from production
   - Check for test data exposure
   - Test for debug endpoints
   - Analyze shared authentication risks

---

## 🎯 KEY SECURITY INSIGHTS

### Architecture Findings:

1. **Shared Azure AD Tenant**:
   - Production and development use same tenant
   - Potential for cross-environment access
   - Single point of failure for authentication

2. **Multiple API Gateways**:
   - AWS API Gateway for some services
   - Azure AD for others
   - CloudFlare for CDN/routing
   - Mixed authentication strategies

3. **Development-Production Links**:
   - Same Azure AD tenant across environments
   - Similar API structures
   - Potential for configuration drift

### Risk Assessment:

**High Risk**:
- Shared Azure AD tenant between environments
- Information disclosure on critical APIs
- CORS misconfigurations on production systems

**Medium Risk**:
- Version disclosure enabling vulnerability research
- Error code enumeration
- Request ID disclosure

**Low Risk**:
- 404 error messages
- Structured API responses
- Technology fingerprinting

---

## 📊 PROGRESS SUMMARY

### Reconnaissance Status:
- ✅ **Subdomain Enumeration**: 5,047 subdomains discovered
- ⏳ **Amass**: Still running (1,177 subdomains found)
- ⏳ **HTTP Probing**: Not started yet
- ⏳ **Technology Identification**: Pending
- ⏳ **Wayback Collection**: Pending

### Security Testing Status:
- ✅ **API Discovery**: 10+ live APIs identified
- ✅ **Vulnerability Assessment**: 9 security issues documented
- ✅ **Azure AD Analysis**: 2 services with configuration disclosure
- ✅ **Directus Analysis**: 1 CMS with multiple issues
- ⏳ **Deep Testing**: In progress
- ⏳ **Authentication Testing**: Partially complete

### Documentation Status:
- ✅ **Security Findings**: Comprehensive report created
- ✅ **Scope Analysis**: Complete
- ✅ **Testing Checklist**: Complete
- ✅ **Quick Start Guide**: Complete
- ⏳ **Vulnerability Reports**: Draft stage

---

## 🚀 NEXT STEPS (UPDATED)

### Immediate Actions:

1. **Complete Reconnaissance**:
   - Wait for amass completion
   - Run HTTP probing on all subdomains
   - Identify technology stacks
   - Collect Wayback machine data

2. **Azure AD Security Testing**:
   - Test for token reuse vulnerabilities
   - Check for cross-environment access
   - Analyze Azure AD configuration
   - Test for authentication bypasses

3. **Directus Vulnerability Research**:
   - Research known Directus CVEs
   - Test for authentication bypasses
   - Analyze public data exposure
   - Check for IDOR vulnerabilities

### Long-term Strategy:

1. **Comprehensive API Testing**:
   - Test all discovered APIs
   - Analyze authentication mechanisms
   - Check for authorization issues
   - Test for injection vulnerabilities

2. **Report Preparation**:
   - Draft detailed vulnerability reports
   - Prepare proof of concepts
   - Document business impact
   - Follow disclosure guidelines

---

## 📞 UPDATED CONTACT & DISCLOSURE

### Program Rules:
- Add `X-HackerOne-Research: [H1 username]` to all requests
- Only test on in-scope assets
- Follow disclosure policy
- One vulnerability per report

### New Considerations:
- **Azure AD Testing**: Be extremely careful with authentication testing
- **Shared Tenant Risk**: Consider impact of cross-environment issues
- **Production Safety**: Prioritize testing on development endpoints

---

**Status**: Active Testing - New Findings Discovered
**Last Updated**: 2026-04-01 18:20 UTC
**Reconnaissance Status**: In Progress (Amass: 1,177/5,047 subdomains)
**Security Issues Found**: 9 (↑ 5 from initial)

---

## 🎯 UPDATED KEY TAKEAWAYS

### New Discoveries:
1. **Azure AD Configuration Disclosure** - Tenant and resource IDs exposed
2. **Shared Authentication** - Dev and production use same Azure AD tenant
3. **Multiple API Gateways** - Mixed authentication strategies
4. **Structured Error Responses** - System architecture patterns revealed

### Confirmed Findings:
1. **Live Directus CMS** with information disclosure
2. **Multiple API endpoints** with security issues
3. **Test environment** mirroring production
4. **CORS misconfigurations** on critical APIs

### What's Next:
1. Complete reconnaissance (5,047 subdomains)
2. Deep Azure AD security analysis
3. Directus vulnerability research
4. Comprehensive API testing
5. Vulnerability report preparation

### Success Metrics:
- ✅ 5,047 subdomains discovered (↑ 811)
- ✅ 10+ live APIs identified (↑ 4)
- ✅ 9 security issues documented (↑ 5)
- ✅ 2 Azure AD services found
- ⏳ Full reconnaissance pending
- ⏳ Deep testing in progress

---

**Happy Hunting! 🎯**
**Keep Testing - More Discoveries Likely!**
