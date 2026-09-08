# Moovit Bug Bounty - Master TODO & Checklist

## Program Rules Reminder
- **Test Email:** `matarchor@bugcrowdninja.com`
- **NO Automated Scanners** (Burp Scanner, Acunetix, ZAP auto)
- **Manual Testing Only**
- **Personal Accounts Only**
- **Strict NDA** - No public disclosure

## Phase 1: Setup & Recon (Week 1)

### Android Setup
- [ ] Download Moovit APK (com.tranzmate) from Play Store/APKMirror
- [ ] Set up analysis environment (jadx, apktool, Frida, Objection)
- [ ] Configure Burp Suite for mobile interception
- [ ] Install CA certificate on test device/emulator
- [ ] Root emulator or use physical device for Frida
- [ ] Create test account with `matarchor@bugcrowdninja.com`

### iOS Setup
- [ ] Obtain Moovit IPA (App Store, Corellium, or jailbroken device)
- [ ] Set up analysis environment (class-dump, Hopper/Ghidra, Frida)
- [ ] Configure network interception
- [ ] Create test account with `matarchor@bugcrowdninja.com`

### WayFinder Setup
- [ ] Verify WayFinder access in Moovit iOS app
- [ ] Identify ARKit implementation
- [ ] Map WayFinder-specific API endpoints

## Phase 2: Static Analysis (Week 1-2)

### Android (com.tranzmate)
- [ ] APK basic info (aapt, package name, version, permissions)
- [ ] Decompile with jadx and apktool
- [ ] Analyze AndroidManifest.xml (exported components, permissions)
- [ ] Extract network_security_config.xml
- [ ] Find all API endpoints (grep for URLs, Retrofit interfaces)
- [ ] Analyze Firebase configuration (google-services.json)
- [ ] Check for hardcoded secrets/keys
- [ ] Identify certificate pinning implementation
- [ ] Map deep links / app links / intent filters
- [ ] Analyze authentication flow code
- [ ] Check Moovit+ subscription validation logic
- [ ] Analyze local data storage (SQLite, SharedPrefs, KeyStore)
- [ ] Check native libraries (.so files)
- [ ] Document exported activities/services/receivers/providers

### iOS (Moovit)
- [ ] Extract IPA and analyze Info.plist
- [ ] Check entitlements and provisioning profile
- [ ] Run class-dump for headers
- [ ] Extract strings and search for URLs/secrets
- [ ] Analyze GoogleService-Info.plist (Firebase)
- [ ] Map URL schemes and Universal Links
- [ ] Identify certificate pinning (TrustKit, Alamofire, custom)
- [ ] Analyze Keychain usage for tokens
- [ ] Check ATS configuration
- [ ] Analyze authentication flow
- [ ] Check Moovit+ subscription validation (StoreKit)
- [ ] Analyze local storage (CoreData, UserDefaults, Keychain)

### WayFinder (iOS)
- [ ] Identify ARKit/RealityKit classes
- [ ] Map AR session lifecycle code
- [ ] Find WayFinder API endpoints
- [ ] Analyze offline data format
- [ ] Check premium gating for AR features
- [ ] Analyze camera/location permission usage

### API Endpoints (Both Platforms)
- [ ] Compile master list of all discovered endpoints
- [ ] Categorize by function (auth, transit, navigation, premium, user, etc.)
- [ ] Document request/response formats
- [ ] Identify authentication requirements per endpoint
- [ ] Map IDOR candidates (user_id, stop_id, route_id, trip_id, etc.)

## Phase 3: Dynamic Analysis (Week 2-3)

### Network Interception (Manual Only)
- [ ] Configure Burp proxy on test devices
- [ ] Bypass certificate pinning (Frida scripts)
- [ ] Capture all API traffic from both apps
- [ ] Map actual runtime endpoints vs static discovery
- [ ] Document request/response for each endpoint
- [ ] Test authentication token handling
- [ ] Check for sensitive data in transit

### Android Dynamic
- [ ] Frida/Objection exploration
- [ ] Hook authentication methods
- [ ] Hook crypto operations
- [ ] Test deep link handling
- [ ] Test exported component access
- [ ] Test SSL pinning bypass
- [ ] Test root detection bypass
- [ ] Analyze Firebase database/storage access (if misconfigured)

### iOS Dynamic
- [ ] Frida/Objection exploration (Corellium/jailbroken)
- [ ] Hook authentication/Keychain
- [ ] Hook crypto (CommonCrypto)
- [ ] Hook NSURLSession for API inspection
- [ ] Test URL scheme handling
- [ ] Test Universal Links
- [ ] Test SSL pinning bypass
- [ ] Test jailbreak detection bypass
- [ ] Analyze In-App Purchase validation

### WayFinder Dynamic
- [ ] Hook ARKit session methods
- [ ] Test anchor injection
- [ ] Test location spoofing in AR
- [ ] Intercept WayFinder API calls
- [ ] Test offline data loading
- [ ] Test premium feature gating

## Phase 4: Vulnerability Testing (Week 3-4)

### High Priority (P1-P2 Targets)

#### Authentication & Authorization
- [ ] JWT token analysis (alg confusion, weak secrets, expiry)
- [ ] Session fixation/hijacking
- [ ] Password reset token brute force
- [ ] OAuth state parameter validation
- [ ] Multi-factor authentication bypass
- [ ] Token replay across endpoints
- [ ] Privilege escalation vectors

#### IDOR / Broken Access Control
- [ ] `/user/profile?user_id=X` - horizontal access
- [ ] `/user/trips/history?user_id=X` - data exposure
- [ ] `/transit/realtime/vehicle-positions?id=X` - vehicle tracking
- [ ] `/community/reports?id=X` - report access
- [ ] `/wayfinder/poi?id=X` - stop metadata
- [ ] `/subscription/status?user_id=X` - premium status
- [ ] `/device/register` - device spoofing

#### Moovit+ Subscription Logic
- [ ] Client-side feature flag validation
- [ ] Receipt validation (local vs server)
- [ ] Free trial manipulation
- [ ] Subscription restore bypass
- [ ] Feature unlock without payment
- [ ] SafeRide/Compare Routes/Arrival Updates bypass

#### Privacy & Data Protection
- [ ] Location history exposure
- [ ] Transit history exposure
- [ ] Home/work address leakage
- [ ] PII in API responses
- [ ] Firebase database rules (if accessible)
- [ ] Analytics data exposure

#### API Security
- [ ] Rate limiting bypass
- [ ] Parameter tampering (pricing, limits, etc.)
- [ ] Mass assignment in profile updates
- [ ] GraphQL complexity (if applicable)
- [ ] Webhook/callback SSRF

### Medium Priority (P3 Targets)

#### Input Validation
- [ ] Search/filter injection
- [ ] XSS in reflected parameters
- [ ] Path traversal
- [ ] XXE (if XML endpoints)
- [ ] NoSQL injection (Firebase)

#### Business Logic
- [ ] Referral/credit manipulation
- [ ] Coupon/promo code validation
- [ ] Offline map download limits
- [ ] Community report validation
- [ ] Crowdsource data integrity

#### Platform Specific
- [ ] Android: Exported component access
- [ ] Android: Deep link hijacking
- [ ] Android: Intent redirection
- [ ] iOS: URL scheme hijacking
- [ ] iOS: Universal Link takeover
- [ ] iOS: Keychain access by other apps
- [ ] iOS: Pasteboard data leakage

### WayFinder Specific
- [ ] AR anchor injection (fake stops)
- [ ] Location spoofing in AR context
- [ ] Camera feed exfiltration
- [ ] World map data theft
- [ ] Offline cache poisoning
- [ ] Premium AR feature bypass

### Low Priority (P4) / Informational
- [ ] Info disclosure (version, debug logs)
- [ ] Missing security headers (API)
- [ ] Cookie flags (if web views in scope - they're not)
- [ ] SSL/TLS configuration (out of scope per rules)
- [ ] Password policy (out of scope)

## Phase 5: Reporting (Week 4)

### Per Finding Documentation
- [ ] Clear title and severity (P1-P4)
- [ ] Affected target (Android/iOS/WayFinder/API)
- [ ] Steps to reproduce (detailed, manual)
- [ ] Proof of concept (screenshots, videos, logs)
- [ ] Impact assessment
- [ ] Root cause analysis
- [ ] Suggested remediation
- [ ] CVSS score justification

### Report Quality
- [ ] No automated scanner output
- [ ] Manual verification of each finding
- [ ] Business impact explained
- [ ] Moovit+ specific impact noted
- [ ] Privacy impact assessed

## Tracking

### Accounts
- Primary: `matarchor@bugcrowdninja.com`
- Secondary (if needed): Contact Bugcrowd support first

### Devices
- Android: Rooted emulator / physical device
- iOS: Corellium / jailbroken device / macOS for IPA

### Tools
- Static: jadx, apktool, class-dump, Hopper, Ghidra, MobSF
- Dynamic: Frida, Objection, Burp Suite (manual), Charles
- Network: Burp Suite, mitmproxy
- Scripts: Custom Frida scripts for bypasses/hooks

### Communication
- Bugcrowd platform for submissions
- 6-day validation SLA
- NDA compliance - no public disclosure

## Progress Tracking

| Phase | Status | Start Date | End Date | Notes |
|-------|--------|------------|----------|-------|
| 1. Setup & Recon | Pending | | | |
| 2. Static Analysis | Pending | | | |
| 3. Dynamic Analysis | Pending | | | |
| 4. Vuln Testing | Pending | | | |
| 5. Reporting | Pending | | | |

## High-Value Quick Wins to Check First
1. [ ] API endpoint enumeration + IDOR testing
2. [ ] Moovit+ subscription validation (client vs server)
3. [ ] Firebase configuration (database rules, storage)
4. [ ] Authentication token handling (JWT, refresh, storage)
5. [ ] Certificate pinning bypass + network interception
6. [ ] WayFinder API + AR session manipulation
7. [ ] Exported components / URL schemes / Universal Links

## Notes
- All testing MUST be manual per program rules
- Only test against own accounts
- Document everything for reports
- Focus on P1-P2: AuthZ, IDOR, Premium bypass, Privacy
- Web apps are OUT OF SCOPE
- WebViews in apps are OUT OF SCOPE