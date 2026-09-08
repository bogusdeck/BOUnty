# Newfold Digital Bug Bounty Programs - Complete Reference

**Date:** 2026-07-30  
**Parent Company:** Newfold Digital (formerly Web.com Group + Endurance Web Presence)  
**Brands:** Web.com, Bluehost, HostGator, Network Solutions, Register.com, Domain.com, Crazy Domains, SnapNames, NameJet, MarkMonitor, BigRock, iPage, HostMonster, FatCow, Yoast, YITH, and more

---

## ⚠️ WEB.COM PROGRAM - WHAT YOU FOUND IS OUT OF SCOPE

The **Web.com Bug Bounty** program (`https://bugcrowd.com/engagements/webdotcom`) explicitly **EXCLUDES** all `*.web.com` subdomains:

| In Scope (3 targets) | Out of Scope |
|---|---|
| `https://www.networksolutions.com` | `*.web.com` (ALL subdomains) |
| `https://www.bluehost.com/` | `*.register.com` (ALL subdomains) |
| `https://www.hostgator.com/` | `*.networksolutions.com` (ALL subdomains) |
| | `https://app.gator.com/` |
| | `*.bluehost.com` (ALL subdomains) |
| | `*.hostgator.com` (ALL subdomains) |
| | `https://app.web.com` |

**Your 1,175 subdomains on `*.web.com` are 100% out of scope for cash bounties.**  
Submit to VDP only (no rewards): NetworkSolutions VDP, HostGator VDP, Bluehost VDP

---

## ✅ ACTIVE CASH BOUNTY PROGRAMS (Bugcrowd)

### 1. SnapNames Bug Bounty
**URL:** `https://bugcrowd.com/engagements/snapnames`  
**Max Payout:** $2,000  
**Started:** Jan 14, 2021 | **Status:** Active

| In Scope (2 targets) | Out of Scope |
|---|---|
| `https://snapnames.com/` | `*.snapnames.com` (ALL subdomains) |
| `https://www.namejet.com/` | `*.namejet.com` (ALL subdomains) |
| | `*.buydomains.com` (ALL subdomains) |

**Live Subdomains Found:**
| Subdomain | Status | Tech Stack |
|---|---|---|
| `atlas.snapnames.com` | 200 OK | IIS 10.0, ASP.NET 4.0.30319, Windows Server |
| `maintenance.snapnames.com` | 200 OK | **Apache, PHP 5.3.3** (EOL 2014!) |

**High Priority Targets:**
- `maintenance.snapnames.com` - Ancient PHP 5.3.3 (multiple CVEs)
- `atlas.snapnames.com` - Legacy ASP.NET on IIS

---

### 2. HostGator LATAM Bug Bounty
**URL:** `https://bugcrowd.com/engagements/hostgator-latam-bb`  
**Scope:** Brazil (.com.br) only

| In Scope (2 targets) | Out of Scope |
|---|---|
| `https://www.hostgator.com.br/` | `https://carrinho.hostgator.com.br/` (cart) |
| `https://financeiro.hostgator.com.br` (billing) | `https://www.academy.hostgator.com` |
| | `*.hostgator.com.br` (wildcard) |
| | `*.hostgator.mx` (Mexico) |

---

## 📋 VULNERABILITY DISCLOSURE PROGRAMS (VDP - No Cash Rewards)

| Program | Platform | Scope | URL |
|---|---|---|---|
| **NetworkSolutions VDP** | Bugcrowd | `*.networksolutions.com` | https://bugcrowd.com/engagements/networksolutions-vdp |
| **HostGator VDP** | Bugcrowd | `*.hostgator.com` | https://bugcrowd.com/engagements/hostgator-vdp |
| **Bluehost VDP** | Bugcrowd | `*.bluehost.com` | https://bugcrowd.com/engagements/bluehost-vdp |
| **SnapNames VDP** | Bugcrowd | `*.snapnames.com` | https://bugcrowd.com/engagements/snapnames-vdp |
| **Newfold Builder VDP** | Bugcrowd | `builder.newfold.com` | https://bugcrowd.com/newfold-builder-vdp |

**Note:** VDPs offer "Thank you" / Hall of Fame / Swag only - NO monetary rewards

---

## 🎯 RECOMMENDED TARGETS FOR CASH BOUNTIES

### Priority 1: SnapNames Bug Bounty ($2,000 max)
| Target | Risk | Reason |
|---|---|---|
| `maintenance.snapnames.com` | **CRITICAL** | PHP 5.3.3 (EOL 2014) - CVE-2014-3515, CVE-2014-3587, CVE-2015-0231, CVE-2015-0232, CVE-2015-0273, CVE-2015-2305, CVE-2015-3329, CVE-2015-3330, CVE-2015-4024, CVE-2015-4158, CVE-2015-4598, CVE-2015-4643, CVE-2015-4644, CVE-2015-5589, CVE-2015-5590, CVE-2015-6538, CVE-2015-6834, CVE-2015-6835, CVE-2015-6836, CVE-2015-6837, CVE-2015-6838 |
| `atlas.snapnames.com` | **HIGH** | Legacy ASP.NET on IIS 10 - ViewState deserialization, padding oracle |
| `snapnames.com` (main) | MEDIUM | Cloudflare protected - test WAF bypass, rate limits |
| `namejet.com` (main) | MEDIUM | Cloudflare protected |

### Priority 2: HostGator LATAM
| Target | Risk | Reason |
|---|---|---|
| `financeiro.hostgator.com.br` | **HIGH** | **LIVE 200 OK** - Billing portal (Bootstrap, Cloudflare, Google Sign-in, reCAPTCHA, jQuery) - IDOR, auth bypass, PII exposure |
| `www.hostgator.com.br` | MEDIUM | Main marketing site - XSS, open redirect, info disclosure |

---

## 🔍 RECON COMMANDS FOR IN-SCOPE TARGETS

```bash
# SnapNames - Main targets
subfinder -d snapnames.com -silent | httpx -silent -status-code -tech-detect -o snapnames_live.txt
subfinder -d namejet.com -silent | httpx -silent -status-code -tech-detect -o namejet_live.txt

# HostGator Brazil
subfinder -d hostgator.com.br -silent | httpx -silent -status-code -tech-detect -o hostgator_br_live.txt

# Directory fuzzing on priority targets
ffuf -u https://maintenance.snapnames.com/FUZZ -w ~/SecLists/Discovery/Web-Content/raft-medium-directories.txt -mc 200,301,302,403
ffuf -u https://financeiro.hostgator.com.br/FUZZ -w ~/SecLists/Discovery/Web-Content/raft-medium-directories.txt -mc 200,301,302,403

# Nuclei scans
nuclei -l snapnames_live.txt -t ~/nuclei-templates/ -severity critical,high,medium -o nuclei_snapnames.txt
nuclei -l hostgator_br_live.txt -t ~/nuclei-templates/ -severity critical,high,medium -o nuclei_hostgator_br.txt

# Historical URLs
gau snapnames.com --subs | uro | tee gau_snapnames.txt
gau namejet.com --subs | uro | tee gau_namejet.txt
gau hostgator.com.br --subs | uro | tee gau_hostgator_br.txt
```

---

## 🚫 EXCLUDED VULN TYPES (All Newfold Programs)

Per program rules - **NO rewards for:**
- DoS/DDoS
- Email spoofing / DMARC/SPF issues
- Open redirects
- Clickjacking / Unauthenticated CSRF
- Self-XSS / Website builder XSS
- Verbose errors / stack traces / info.php without exploit
- Missing security headers / missing Secure flags
- CAPTCHA bypass / Rate limiting / Brute force
- 3rd party vulnerable components without working exploit
- Leaked creds from breach aggregators (Dehashed, IntelX)
- Zero-days < 30 days old
- Chatbot/widget testing
- Subdomain takeovers (report via VDP only)

---

## 📁 FILES IN THIS DIRECTORY

| File | Description |
|---|---|
| `subdomain-enum-report.md` | Your original web.com enumeration (all out of scope) |
| `subdomains_subfinder.txt` | 1,175 web.com subdomains from subfinder |
| `live_subdomains.txt` | 413 live web.com subdomains with tech |
| `snapnames_live.txt` | Live snapnames.com subdomains |
| `namejet_live.txt` | Live namejet.com subdomains |
| `hostgator_br_live.txt` | Live hostgator.com.br subdomains |
| `markmonitor_live.txt` | Live markmonitor.com subdomains (reference) |

---

## 🎯 NEXT STEPS

1. **Focus on SnapNames Bug Bounty** - Only program with significant attack surface and $2K max
2. **Test `maintenance.snapnames.com` first** - Ancient PHP 5.3.3 is a goldmine
3. **Test `financeiro.hostgator.com.br`** - Financial portal = high impact vulns
4. **Avoid all `*.web.com`** - Waste of time for cash bounties
5. **Check VDPs only for practice/reputation** - No money

---

## 🔗 USEFUL LINKS

- [SnapNames Bug Bounty](https://bugcrowd.com/engagements/snapnames)
- [HostGator LATAM Bug Bounty](https://bugcrowd.com/engagements/hostgator-latam-bb)
- [Web.com Bug Bounty (reference - shows exclusions)](https://bugcrowd.com/engagements/webdotcom)
- [Newfold Disclosure Page](https://www.newfold.com/disclosure)
- [Bugcrowd Newfold Featured](https://bugcrowd.com/engagements/featured/newfold)