# Moovit Managed Bug Bounty Program - Recon Notes

## Program Overview
- **Platform:** Bugcrowd
- **Program:** Moovit Managed Bug Bounty Program
- **URL:** https://bugcrowd.com/engagements/moovit-mbb-og
- **Status:** Public since April 2025
- **Avg Payout:** ~$550
- **Validation:** 6 days (75% acceptance rate)
- **Vulns Rewarded:** 14+
- **NDA:** Strict - No public disclosure without written permission

## In-Scope Targets
| Target | Package/ID | Platform |
|--------|------------|----------|
| Moovit Android App | `com.tranzmate` | Android (Java, Firebase) |
| Moovit iOS App | `id498477945` | iOS (Firebase) |
| WayFinder | AR Helper (iPhone only) | iOS |

## Out of Scope (STRICT)
- ALL web apps (moovitapp.com, moovit.com)
- WebViews within mobile apps
- Any non-Moovit apps

## Rewards
- P1 Critical: $2,000 - $3,500
- P2 High: $1,000 - $2,000
- P3 Medium: $250 - $750
- P4 Low: $100 - $250

## High-Value Focus Areas
1. Authentication & Authorization (tokens, password reset, sessions)
2. Unrestricted API Access (IDORs, parameter tampering, exposed endpoints)
3. Privacy & Data Protection (transit history, location, account details)
4. Moovit+ Subscription Logic (SafeRide, Compare Routes, Arrival Updates bypasses)

## Rules
- Test email: `matarchor@bugcrowdninja.com`
- NO automated scanners (Burp Scanner, Acunetix, ZAP auto)
- Personal accounts only
- No endless account creation
- No disruptive attacks
- Root cause deduplication

## Non-Eligible
- SSL/TLS config issues
- Brute force, DoS/DDoS
- Automated scanner outputs
- Physical access required
- Social engineering/phishing
- Tab-nabbing without severe impact
- Password policy issues
- Info disclosure (full path, verbose)
- CSRF on unauthenticated
- Missing security headers
- MiTM required
- Web issues on moovit.com
- Best practices without impact

## Recon Strategy
### Android (com.tranzmate)
- Download APK from Play Store
- Static analysis: Jadx, APKTool, MobSF
- Dynamic analysis: Frida, Objection
- Network interception: Burp Suite (manual only)
- Firebase config analysis
- Deep link / intent analysis
- Certificate pinning bypass

### iOS (id498477945)
- IPA analysis (if jailbroken device or Corellium)
- Static: class-dump, Hopper, Ghidra
- Dynamic: Frida, Objection
- Network interception
- Keychain analysis
- Universal links / URL schemes

### WayFinder (iOS AR)
- ARKit implementation review
- Camera/location permission handling
- Offline data storage

### API Endpoints
- Intercept traffic from both apps
- Map all API endpoints
- Test auth tokens, IDORs, rate limits
- Check for broken object-level authorization