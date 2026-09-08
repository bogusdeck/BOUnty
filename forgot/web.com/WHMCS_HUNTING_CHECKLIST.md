# Vulnerability Hunting Checklist - Newfold Digital Targets

## Target: financeiro.hostgator.com.br (WHMCS) - HostGator LATAM Bug Bounty
**Program:** https://bugcrowd.com/engagements/hostgator-latam-bb
**Scope:** `https://www.hostgator.com.br/`, `https://financeiro.hostgator.com.br`
**Out of Scope:** `*.hostgator.com.br` (wildcard), `https://carrinho.hostgator.com.br/`, `https://www.academy.hostgator.com`, `*.hostgator.mx`

---

## Phase 1: WHMCS Recon & Mapping (30-60 min)

### 1.1 Application Fingerprinting
- [ ] Identify WHMCS version (check `/includes/version.php`, meta tags, JS comments)
- [ ] Check for custom templates (`/templates/six-hgbr/`, `/templates/portal/`)
- [ ] Map all entry points from `gau_financeiro.txt` (4,231 URLs)
- [ ] Register test account → trace full auth flow (login → 2FA → clientarea → logout)

### 1.2 Critical Endpoints from GAU
- [ ] `/includes/api.php` - WHMCS API (test auth bypass)
- [ ] `/dologin.php` - Login handler (hash analysis)
- [ ] `/index.php?action=2fa` - 2FA flow (token reuse)
- [ ] `/cart.php` - Shopping cart (SQLi, logic)
- [ ] `/upgrade.php` - Upgrade packages (IDOR)
- [ ] `/viewinvoice.php` - Invoice view (IDOR)
- [ ] `/modules/gateways/boleto/boleto.php` - Payment gateway
- [ ] `/oauth/authorize.php` - OAuth flow
- [ ] `/admin/licenseerror.php` - Admin panel leak

---

## Phase 2: Authentication & Session Testing (1-2 hrs)

### 2.1 Login & 2FA
- [ ] Test `dologin.php` hash algorithm (extract all hashes from gau)
- [ ] Test 2FA token (`fp=`) reuse without password
- [ ] Test 2FA bypass: skip `step=validate`, direct to clientarea
- [ ] Test remember-me / session fixation
- [ ] Test password reset flow (`/password/passrecovery_form.php`)

### 2.2 Session Management
- [ ] Check session cookie flags (HttpOnly, Secure, SameSite)
- [ ] Test session ID regeneration on login
- [ ] Test concurrent sessions limit
- [ ] Test logout → back button cache

---

## Phase 3: IDOR / Access Control (2-3 hrs) - HIGHEST ROI

### 3.1 Sequential ID Enumeration (from gau_financeiro.txt)
```bash
# Invoice IDs (200+ found)
viewinvoice.php?id=3361393 → test 3361392, 3361394, etc.

# Package/Upgrade IDs (200+ found)
upgrade.php?type=package&id=3361393 → test adjacent

# Client IDs (from 2FA URLs)
index.php?action=2fa&id=1141832 → test other IDs

# Boleto Invoice IDs
/modules/gateways/boleto/boleto.php?invoiceid=1590808 → test others
```

### 3.2 Cross-User Data Access
- [ ] Ticket system: `/viewticket.php?id=` → other users' tickets
- [ ] Invoice download: `/download.php?type=invoice&id=`
- [ ] Service details: `/clientarea.php?action=details&id=`
- [ ] Domain management: `/clientarea.php?action=domaindetails&id=`

### 3.3 Admin/Reseller Panel
- [ ] Test `/admin/` access with client credentials
- [ ] Test reseller endpoints: `/reseller/`, `/api/` with client API creds

---

## Phase 4: Input Validation & Injection (2-3 hrs)

### 4.1 SQL Injection
- [ ] `cart.php?a=add&pid=5` - test `pid` parameter
- [ ] `cart.php?a=add&pid=5&billingcycle=annually` - test `billingcycle`
- [ ] `upgrade.php?type=package&id=3361393` - test `id`
- [ ] `viewinvoice.php?id=3361393` - test `id`
- [ ] Search endpoints: `/support/kb/search/`, `/clientarea.php?action=search`

### 4.2 XSS
- [ ] Reflected: search, error pages, redirect params
- [ ] Stored: ticket replies, contact form, domain WHOIS
- [ ] DOM-based: check JS in `/templates/six-hgbr/js/`

### 4.3 Template Injection (Smarty)
- [ ] Check `/templates_c/` for compiled templates
- [ ] Test Smarty delimiters in user inputs (`{$smarty.version}`)
- [ ] Check custom template variables

---

## Phase 5: WHMCS-Specific Attacks (1-2 hrs)

### 5.1 API Abuse
```bash
# Test without auth
action=GetClients
action=GetInvoices
action=GetProducts
action=GetTickets
action=SendEmail
action=AddClient
action=UpdateClient
```

### 5.2 Module/Gateway Abuse
- [ ] Boleto gateway: `/modules/gateways/boleto/boleto.php`
- [ ] GatorPay gateway: `/modules/gateways/gatorpay/`
- [ ] Test callback/notify URLs for SSRF
- [ ] Test webhook endpoints

### 5.3 File Upload / Deserialization
- [ ] Ticket attachments → RCE via phar:// (if PHP < 7.4)
- [ ] Logo upload in client profile
- [ ] Support form attachments

---

## Phase 6: Business Logic (1-2 hrs)

### 6.1 Pricing/Payment Manipulation
- [ ] Cart: negative quantities, zero price, PID swap
- [ ] Upgrade: downgrade pricing, free upgrades
- [ ] Coupon codes: brute force, reuse, stack
- [ ] Currency manipulation: BRL → USD conversion

### 6.2 Account Takeover
- [ ] Email change without password confirmation
- [ ] 2FA disable without 2FA code
- [ ] Password reset token prediction
- [ ] Subdomain takeover via domain management

---

## Phase 7: PHP 5.3.3 - maintenance.snapnames.com (SnapNames $2K)

### 7.1 Known CVEs to Test
- [ ] CVE-2015-0231: `unserialize()` RCE via `phar://`
- [ ] CVE-2015-4024: `exif_read_data()` buffer overflow
- [ ] CVE-2015-4598: `multipart/form-data` DoS
- [ ] CVE-2015-6834-6838: Various `unserialize()` issues

### 7.2 Attack Vectors
- [ ] Find file upload → upload phar → trigger deserialization
- [ ] Find `unserialize()` in endpoints (check JSP/Struts params from gau)
- [ ] Test `/apps/offer.jsp`, `/domain/*.action` for deserialization

---

## Phase 8: ASP.NET - atlas.snapnames.com (SnapNames $2K)

### 8.1 ViewState & Config
- [ ] Check `__VIEWSTATE` for MAC validation
- [ ] Test ViewState deserialization (if MAC disabled)
- [ ] Check `machineKey` in config (if exposed)
- [ ] Test padding oracle on encrypted cookies

### 8.2 ASP.NET Specific
- [ ] Check `trace.axd`, `elmah.axd` exposure
- [ ] Test `__VIEWSTATEGENERATOR` prediction
- [ ] Check for `debug=true` in web.config

---

## Tools & Commands Reference

```bash
# WHMCS API test
curl -X POST https://financeiro.hostgator.com.br/includes/api.php \
  -d "action=GetClients&username=admin&password=test" -v

# IDOR automation
for i in {3361390..3361400}; do
  curl -s "https://financeiro.hostgator.com.br/viewinvoice.php?id=$i" \
    -H "Cookie: WHMCSInstanceID=...; whmcs_session=..." \
    | grep -c "Invoice #" && echo "FOUND: $i"
done

# SQLMap on cart
sqlmap -u "https://financeiro.hostgator.com.br/cart.php?a=add&pid=5*" \
  --cookie="WHMCSInstanceID=...; whmcs_session=..." --batch

# 2FA token test
curl "https://financeiro.hostgator.com.br/index.php?action=2fa&id=1141832&fp=ab7767dbf96905480b42e526ab129524&step=validate"

# Nuclei WHMCS templates
nuclei -u https://financeiro.hostgator.com.br -t ~/WHMCS-Exploits/ -o whmcs_custom.txt

# PHP 5.3.3 CVE check
nuclei -u https://maintenance.snapnames.com -t ~/nuclei-templates/ -tags php -o php_cves.txt
```

---

## Priority Order (Start Here)

1. **Phase 3: IDOR** - Highest success rate, easiest to prove impact
2. **Phase 2: 2FA/Session** - Real user data exposed in gau
3. **Phase 5: WHMCS API** - Known bypasses exist
4. **Phase 4: SQLi/XSS** - Time-consuming, WAF heavy
5. **Phase 7: PHP 5.3.3** - If maintenance mode allows
6. **Phase 8: ASP.NET** - Lowest probability

---

## Files in Workspace
- `gau_financeiro.txt` - 4,231 historical endpoints
- `gau_maintenance.txt` - 36 legacy JSP endpoints  
- `ffuf_financeiro_hostgator.json` - 50+ live endpoints
- `ffuf_maintenance_snapnames.json` - 4 directories
- `nuclei_snapnames_php.txt` - Confirms PHP 5.3.3
- `nuclei_atlas.txt` - Confirms ASP.NET MVC 5.2 / IIS 10

---

## Notes
- All testing MUST stay within `financeiro.hostgator.com.br` and `www.hostgator.com.br`
- Cloudflare WAF active - test manually, not just automated tools
- Document everything for Bugcrowd submission (PoC, impact, reproduction steps)
- Check program exclusions: No DoS, no open redirect, no self-XSS, no missing headers