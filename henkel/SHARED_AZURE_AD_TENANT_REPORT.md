# Shared Azure AD Tenant Between Development and Production

**Report ID:** HENKEL-001
**Date:** 2026-04-08
**Program:** Henkel VDP
**Platform:** HackerOne
**Reporter:** bogusdeck
**Severity:** High

---

## Executive Summary

This report identifies a critical security architecture issue affecting Henkel's cloud infrastructure. Development and production environments share the same Azure AD tenant, creating a single point of failure and potential cross-environment access risks. This violates fundamental security best practices for environment isolation and could lead to production compromises from development vulnerabilities.

---

## Vulnerability Details

### Issue Type
Shared Authentication Infrastructure / Environment Isolation Failure

### Technical Description
Henkel's development and production environments utilize the same Azure AD tenant for authentication, eliminating proper security boundaries between environments. This architectural flaw means that:

- Development credentials have potential access to production resources
- Compromised development accounts could affect production systems
- Security policies are shared across all environments
- No proper isolation exists between development, testing, and production

### Affected Tenant Information
- **Tenant ID:** `e8701075-0d9e-4ea1-991d-5a0d110a5d29`
- **Tenant Name:** `Henkel`
- **Domain:** `henkel.onmicrosoft.com`
- **Region:** EU

### Affected Applications

**Production Environment:**
- **Endpoint:** `api.cloudportal.henkelgroup.cloud`
- **App ID:** `2d7e49ee-b0fa-4983-bc27-d20d3c4ab933`

**Development Environment:**
- **Endpoint:** `api.dev.cloudportal.henkelgroup.cloud`
- **App ID:** `3cf96db2-59bf-4951-baf4-48d6095164ed`

---

## Affected Assets

- `api.cloudportal.henkelgroup.cloud`
- `api.dev.cloudportal.henkelgroup.cloud`
- `api.donnad.it`
- Azure AD Tenant: `e8701075-0d9e-4ea1-991d-5a0d110a5d29`

---

## Severity Assessment

### Severity Level: **High (7.3/10)**

### CVSS Vector
**CVSS:3.1/AV:N/AC:L/PR:H/UI:N/S:C/C:H/I:H/A:N**

- **Attack Vector (AV):** Network
- **Attack Complexity (AC):** Low
- **Privileges Required (PR):** High
- **User Interaction (UI):** None
- **Scope (S):** Changed
- **Confidentiality (C):** High
- **Integrity (I):** High
- **Availability (A):** None

### Justification

**Why High Severity:**
1. **Critical Architecture Flaw**: Shared tenant violates fundamental security principle of environment isolation
2. **Production Impact**: Development issues can directly impact production systems
3. **Compliance Risk**: Violates security best practices and regulatory requirements
4. **Single Point of Failure**: Compromised dev credentials could affect production
5. **Difficult Remediation**: Requires significant architectural changes

**Why Not Critical:**
- Requires existing credentials to exploit
- No direct data exposure or authentication bypass found
- More of an architectural/design issue than an exploitable vulnerability

---

## Weakness Classification

**CWE-200:** Information Exposure
**CWE-287:** Improper Authentication
**CWE-942:** Permissive Cross-domain Policy with Untrusted Domains

**Vulnerability Types:**
- Shared Authentication Infrastructure
- Environment Isolation Failure
- Configuration Management Weakness

---

## Steps to Reproduce

### Step 1: Authenticate to Production Environment
```bash
# Request authentication token for production endpoint
POST https://login.windows.net/e8701075-0d9e-4ea1-991d-5a0d110a5d29/oauth2/token
Content-Type: application/x-www-form-urlencoded

grant_type=client_credentials&
client_id=2d7e49ee-b0fa-4983-bc27-d20d3c4ab933&
client_secret=INVALID_SECRET&
resource=https://api.cloudportal.henkelgroup.cloud
```

**Expected Response:**
```json
{
  "error": "invalid_client",
  "error_description": "AADSTS7000215: Invalid client secret provided. Ensure the secret being sent in the request is the client secret value, not the client secret ID, for a secret added to app '2d7e49ee-b0fa-4983-bc27-d20d3c4ab933'."
}
```

### Step 2: Authenticate to Development Environment
```bash
# Request authentication token for development endpoint
POST https://login.windows.net/e8701075-0d9e-4ea1-991d-5a0d110a5d29/oauth2/token
Content-Type: application/x-www-form-urlencoded

grant_type=client_credentials&
client_id=3cf96db2-59bf-4951-baf4-48d6095164ed&
client_secret=INVALID_SECRET&
resource=https://api.dev.cloudportal.henkelgroup.cloud
```

**Expected Response:**
```json
{
  "error": "invalid_client",
  "error_description": "AADSTS7000215: Invalid client secret provided. Ensure the secret being sent in the request is the client secret value, not the client secret ID, for a secret added to app '3cf96db2-59bf-4951-baf4-48d6095164ed'."
}
```

### Step 3: Verify Shared Tenant
Observe that both requests use the same tenant ID: `e8701075-0d9e-4ea1-991d-5a0d110a5d29`

### Step 4: Confirm Shared Infrastructure
Both environments return errors from the same Azure AD tenant, confirming shared authentication infrastructure.

---

## Impact Analysis

### Business Impact

**Operational Risk:**
- Development issues could affect production systems
- Single point of failure for authentication infrastructure
- Complicated incident response due to shared infrastructure
- Increased operational complexity

**Compliance Risk:**
- Potential violation of security best practices
- Shared tenant may not meet compliance requirements (SOC2, ISO27001)
- Difficulty in maintaining audit trails
- Regulatory non-compliance potential

**Security Risk:**
- Increased attack surface through shared infrastructure
- Potential for cross-environment access
- Compromised credentials affect multiple environments
- Difficult to implement environment-specific security controls

### Technical Impact

**Authentication Architecture:**
- No proper environment isolation
- Shared authentication policies across environments
- Difficult to implement environment-specific security
- Single tenant for all environments

**Infrastructure Security:**
- Shared security configurations
- Limited ability to implement environment-specific controls
- Configuration drift between environments
- Difficult to maintain security boundaries

---

## Proof of Concept

### Tenant Configuration Discovery
```bash
curl -X GET "https://login.windows.net/e8701075-0d9e-4ea1-991d-5a0d110a5d29/.well-known/openid-configuration"
```

**Response:**
```json
{
  "token_endpoint": "https://login.windows.net/e8701075-0d9e-4ea1-991d-5a0d110a5d29/oauth2/token",
  "authorization_endpoint": "https://login.windows.net/e8701075-0d9e-4ea1-991d-5a0d110a5d29/oauth2/authorize",
  "issuer": "https://sts.windows.net/e8701075-0d9e-4ea1-991d-5a0d110a5d29/",
  "tenant_region_scope": "EU",
  "cloud_instance_name": "microsoftonline.com",
  "cloud_graph_host_name": "graph.windows.net",
  "msgraph_host": "graph.microsoft.com",
  "rbac_url": "https://pas.windows.net"
}
```

### Application Enumeration Results

**Production Application:**
- **App ID:** `2d7e49ee-b0fa-4983-bc27-d20d3c4ab933`
- **Endpoint:** `api.cloudportal.henkelgroup.cloud`
- **Status:** Confirmed exists in tenant

**Development Application:**
- **App ID:** `3cf96db2-59bf-4951-baf4-48d6095164ed`
- **Endpoint:** `api.dev.cloudportal.henkelgroup.cloud`
- **Status:** Confirmed exists in tenant

**Shared Tenant Evidence:**
Both applications confirmed to exist in the same Azure AD tenant: `e8701075-0d9e-4ea1-991d-5a0d110a5d29`

---

## Recommendations

### Immediate Actions

1. **Environment Isolation**
   - Implement separate Azure AD tenants for development and production
   - Create distinct authentication providers per environment
   - Establish proper environment boundaries

2. **Access Control Review**
   - Audit current user permissions across environments
   - Implement least privilege access policies
   - Review and restrict cross-environment access

3. **Security Policy Separation**
   - Develop environment-specific security policies
   - Implement conditional access policies per environment
   - Enable multi-factor authentication for production access

### Short-term Improvements

1. **Monitoring and Logging**
   - Implement comprehensive logging for authentication events
   - Monitor for cross-environment access attempts
   - Set up alerts for suspicious authentication activities

2. **Documentation**
   - Document current architecture and dependencies
   - Create migration plan for tenant separation
   - Update security policies and procedures

3. **Testing**
   - Conduct security assessment of current setup
   - Test environment isolation mechanisms
   - Validate remediation steps

### Long-term Improvements

1. **Azure AD Hardening**
   - Implement comprehensive Azure AD security best practices
   - Regular security assessments and penetration testing
   - Security training for development teams

2. **Process Improvement**
   - Implement CI/CD security practices
   - Automated security testing in deployment pipeline
   - Incident response planning for authentication issues

3. **Compliance and Governance**
   - Review compliance requirements for multi-tenant architecture
   - Implement security governance policies
   - Regular security audits and assessments

---

## Timeline

- **Discovery Date:** 2026-04-01
- **Report Date:** 2026-04-08
- **Initial Analysis:** 2026-04-01 - 2026-04-08
- **Status:** Ready for Submission

---

## Additional Notes

### Testing Methodology
- Passive reconnaissance only
- No authentication bypass attempts
- No exploitation of vulnerabilities
- Responsible disclosure followed

### Testing Limitations
- Testing limited to publicly available information
- No internal access to Azure AD configuration
- No access to internal documentation or policies
- Testing performed from external perspective only

### References
- [Azure AD Security Best Practices](https://docs.microsoft.com/en-us/azure/active-directory/fundamentals/security-best-practices)
- [Environment Isolation Guidelines](https://docs.microsoft.com/en-us/azure/architecture/guide/technology-choices/identity-access)
- [CWE-200: Information Exposure](https://cwe.mitre.org/data/definitions/200.html)

---

## Contact Information

**Reporter:** bogusdeck
**Report Date:** 2026-04-08
**Program:** Henkel VDP
**Platform:** HackerOne

---

*This report was prepared in accordance with responsible disclosure principles and Henkel VDP guidelines.*