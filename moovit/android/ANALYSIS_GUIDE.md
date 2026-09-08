# Moovit Android App (com.tranzmate) - Recon & Analysis Guide

## APK Download Options

### Option 1: Manual Download (Recommended)
1. Visit: https://play.google.com/store/apps/details?id=com.tranzmate
2. Use APKMirror: https://apkmirror.com/?s=moovit
3. Use APKPure: https://apkpure.com/moovit/com.tranzmate
4. Save APK to: `/Users/bogusdeck/Projects/bug/moovit/android/moovit.apk`

### Option 2: gplaycli (requires Google account)
```bash
cd /Users/bogusdeck/Projects/bug/moovit/android
gplaycli -d com.tranzmate -c <config_file>
```

### Option 3: adb from device
```bash
adb shell pm path com.tranzmate
adb pull /data/app/.../base.apk moovit.apk
```

## Static Analysis Commands

### 1. Basic APK Info
```bash
cd /Users/bogusdeck/Projects/bug/moovit/android
aapt dump badging moovit.apk
apktool d moovit.apk -o moovit_decoded
```

### 2. Decompile with Jadx
```bash
jadx -d moovit_jadx moovit.apk
```

### 3. MobSF Scan (if available)
```bash
# Run MobSF docker container
docker run -it -p 8000:8000 opensecurity/mobile-security-framework-mobsf
# Upload APK at http://localhost:8000
```

## Key Areas to Analyze

### Network Security
- [ ] Certificate pinning implementation
- [ ] Network security config (res/xml/network_security_config.xml)
- [ ] Cleartext traffic permits
- [ ] API endpoints enumeration
- [ ] Request/response logging

### Authentication & Authorization
- [ ] Login flow analysis
- [ ] Token storage (SharedPreferences, KeyStore, Firebase)
- [ ] Session management
- [ ] OAuth/SSO flows
- [ ] Password reset mechanism
- [ ] Biometric authentication

### Firebase Configuration
- [ ] google-services.json analysis
- [ ] Firebase project ID
- [ ] Database rules (if accessible)
- [ ] Auth providers
- [ ] Cloud Functions endpoints
- [ ] FCM token handling

### Data Storage
- [ ] SQLite databases
- [ ] SharedPreferences
- [ ] Internal/External storage
- [ ] KeyStore/Keymaster usage
- [ ] Encryption implementation

### Components
- [ ] Exported activities, services, receivers, providers
- [ ] Deep links / App Links
- [ ] Intent filters
- [ ] Content providers permissions

### Code Quality
- [ ] Obfuscation level (ProGuard/R8)
- [ ] Hardcoded secrets/keys
- [ ] Logging (Log.d, Timber, etc.)
- [ ] Debug flags
- [ ] Native libraries (.so files)

## Dynamic Analysis Setup

### Frida/Objection
```bash
# Check if app is debuggable
objection -g com.tranzmate explore

# If not debuggable, use Frida gadget injection
# or use a rooted device/emulator
```

### Network Interception
```bash
# Burp Suite setup
# 1. Install Burp CA cert on device
# 2. Configure proxy
# 3. Bypass certificate pinning with Frida:
frida -U -f com.tranzmate -l bypass_ssl_pinning.js
```

## Moovit-Specific Targets

### API Endpoints to Map
- User authentication APIs
- Transit data APIs
- Route planning APIs
- Real-time arrival APIs
- Moovit+ subscription APIs
- WayFinder/AR APIs
- User profile/data APIs

### Premium Features (Moovit+)
- SafeRide
- Compare Routes
- Arrival Updates
- Offline maps
- Ad-free experience

### Privacy/Sensitive Data
- Location history
- Transit history
- Home/work addresses
- Payment info (if stored)
- Device identifiers

## Frida Scripts for Common Bypasses

### SSL Pinning Bypass
```javascript
// bypass_ssl_pinning.js
Java.perform(function() {
    // OkHttp
    var OkHttpClient = Java.use("okhttp3.OkHttpClient");
    OkHttpClient.prototype.setCertificatePinner.implementation = function(certPinner) {
        console.log("[+] Bypassing OkHttp Certificate Pinning");
        return this;
    };
    
    // TrustManager
    var TrustManager = Java.use("javax.net.ssl.TrustManager");
    // ... additional bypasses
});
```

### Root Detection Bypass
```javascript
// bypass_root.js
Java.perform(function() {
    var RootPackages = [
        "com.noshufou.android.su",
        "com.noshufou.android.su.elite",
        "eu.chainfire.supersu",
        // ... more
    ];
    var PackageManager = Java.use("android.content.pm.PackageManager");
    PackageManager.getPackageInfo.overload('java.lang.String', 'int').implementation = function(pkg, flags) {
        if (RootPackages.indexOf(pkg) !== -1) {
            throw Java.use("android.content.pm.PackageManager$NameNotFoundException").$new();
        }
        return this.getPackageInfo(pkg, flags);
    };
});
```

## File Structure for Analysis
```
/Users/bogusdeck/Projects/bug/moovit/android/
├── moovit.apk                    # Original APK
├── moovit_decoded/               # apktool output
│   ├── AndroidManifest.xml
│   ├── res/
│   ├── smali/
│   └── ...
├── moovit_jadx/                  # Jadx decompiled source
│   ├── com/
│   ├── resources/
│   └── ...
├── analysis/
│   ├── api_endpoints.txt
│   ├── firebase_config.json
│   ├── exported_components.txt
│   ├── hardcoded_secrets.txt
│   ├── network_config.xml
│   └── permissions.txt
└── frida_scripts/
    ├── bypass_ssl_pinning.js
    ├── bypass_root.js
    ├── hook_auth.js
    └── hook_crypto.js
```

## Next Steps
1. [ ] Download APK manually
2. [ ] Run static analysis (apktool, jadx)
3. [ ] Extract and analyze Firebase config
4. [ ] Map all API endpoints
5. [ ] Test authentication flows
6. [ ] Check for IDORs in API calls
7. [ ] Analyze Moovit+ subscription logic
8. [ ] Dynamic analysis with Frida/Objection
9. [ ] Network interception with Burp
10. [ ] Document findings