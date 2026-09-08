# Moovit iOS App (id498477945) - Recon & Analysis Guide

## IPA Download Options

### Option 1: App Store (requires macOS + Apple ID)
- Download via App Store on macOS
- Use `ipatool` or similar to extract IPA

### Option 2: Corellium / Cloud Device
- Use Corellium for cloud-based iOS analysis
- Install app and extract IPA

### Option 3: Jailbroken Device
```bash
# On jailbroken device
ssh root@<device_ip>
ipainstaller -b com.tranzmate
# Or use Frida to dump
frida-ps -Uai | grep moovit
```

### Option 4: TestFlight (if available)
- Check for TestFlight beta

## Static Analysis Commands

### 1. Basic IPA Info
```bash
cd /Users/bogusdeck/Projects/bug/moovit/ios
unzip -l Moovit.ipa
unzip Moovit.ipa -d Moovit_extracted
```

### 2. Binary Analysis
```bash
# Check architectures
lipo -info Moovit_extracted/Payload/Moovit.app/Moovit

# Class dump
class-dump Moovit_extracted/Payload/Moovit.app/Moovit -H -o class_dump

# Strings
strings Moovit_extracted/Payload/Moovit.app/Moovit > strings.txt

# Check for Swift
otool -L Moovit_extracted/Payload/Moovit.app/Moovit | grep swift
```

### 3. Info.plist Analysis
```bash
plutil -p Moovit_extracted/Payload/Moovit.app/Info.plist
# Check:
# - CFBundleURLTypes (URL schemes)
# - NSAppTransportSecurity
# - ITSAppUsesNonExemptEncryption
# - UIFileSharingEnabled
# - LSSupportsOpeningDocumentsInPlace
```

### 4. Entitlements
```bash
codesign -d --entitlements :- Moovit_extracted/Payload/Moovit.app/Moovit
```

### 5. Mobile Provision
```bash
security cms -D -i Moovit_extracted/Payload/Moovit.app/embedded.mobileprovision
```

### 6. Hopper/Ghidra Analysis
```bash
# Open binary in Hopper or Ghidra for deeper analysis
```

## Key Areas to Analyze

### Network Security
- [ ] ATS (App Transport Security) configuration
- [ ] Certificate pinning (TrustKit, Alamofire, custom)
- [ ] API endpoints enumeration
- [ ] Request/response encryption

### Authentication & Authorization
- [ ] Keychain usage (SecItemAdd, SecItemCopyMatching)
- [ ] Token storage (JWT, OAuth tokens)
- [ ] Session management
- [ ] Biometric auth (FaceID/TouchID - LAContext)
- [ ] SSO/OAuth flows
- [ ] Password reset

### Data Storage
- [ ] Keychain items
- [ ] UserDefaults
- [ ] Core Data / SQLite
- [ ] File system (Documents, Library, Caches)
- [ ] iCloud sync (if enabled)

### Firebase Configuration
- [ ] GoogleService-Info.plist
- [ ] Firebase project ID
- [ ] Auth providers
- [ ] Database/Storage references
- [ ] Analytics events

### Components & Inter-App Communication
- [ ] URL Schemes (CFBundleURLTypes)
- [ ] Universal Links (associated domains)
- [ ] App Groups
- [ ] Extensions (Share, Today, etc.)
- [ ] XPC services

### Code Quality
- [ ] Swift vs Objective-C ratio
- [ ] Obfuscation (stripped symbols)
- [ ] Hardcoded secrets/keys
- [ ] Logging (NSLog, os_log, SwiftyBeaver)
- [ ] Debug symbols

## Moovit iOS Specific Targets

### API Endpoints to Map
- Same as Android + iOS-specific endpoints
- APNs (push notifications)
- Device registration

### Premium Features (Moovit+)
- Same as Android
- In-app purchase validation
- Receipt validation (local vs server)

### WayFinder (AR Feature)
- ARKit session handling
- Camera/location permissions
- Offline AR data
- World tracking configuration

### Privacy/Sensitive Data
- Location history (CoreLocation)
- Transit history
- Home/work addresses (MapKit/Contacts)
- Payment info (StoreKit)
- Device identifiers (IDFV, IDFA)

## Frida/Objection for iOS

### Setup (Jailbroken or Corellium)
```bash
# Objection
objection -g "Moovit" explore

# Frida
frida -U -f com.tranzmate -l script.js
```

### Common Hooks

#### SSL Pinning Bypass
```javascript
// bypass_ssl_ios.js
// TrustKit
if (ObjC.classes.TrustKit) {
    var TrustKit = ObjC.classes.TrustKit;
    var sharedInstance = TrustKit.sharedInstance();
    var pinningDelegate = sharedInstance.pinningDelegate;
    // Disable pinning
}

// Alamofire
var SessionDelegate = ObjC.classes.SessionDelegate;
if (SessionDelegate) {
    // Hook URLSession delegate methods
}

// NSURLSession
var NSURLSession = ObjC.classes.NSURLSession;
var delegate = NSURLSession.delegate;
// Hook didReceiveChallenge
```

#### Keychain Hooking
```javascript
// hook_keychain.js
var SecItemAdd = Module.findExportByName(null, "SecItemAdd");
var SecItemCopyMatching = Module.findExportByName(null, "SecItemCopyMatching");
var SecItemUpdate = Module.findExportByName(null, "SecItemUpdate");
var SecItemDelete = Module.findExportByName(null, "SecItemDelete");

Interceptor.attach(SecItemAdd, {
    onEnter: function(args) {
        console.log("[+] SecItemAdd called");
        // Log keychain data
    }
});
```

#### Crypto Hooking
```javascript
// hook_crypto.js
// CommonCrypto
var CCCrypt = Module.findExportByName(null, "CCCrypt");
Interceptor.attach(CCCrypt, {
    onEnter: function(args) {
        console.log("[+] CCCrypt called");
        // Log key, IV, data
    }
});
```

#### Jailbreak Detection Bypass
```javascript
// bypass_jailbreak.js
// Common checks
var fopen = Module.findExportByName(null, "fopen");
Interceptor.attach(fopen, {
    onEnter: function(args) {
        var path = args[0].readCString();
        if (path.indexOf("/Applications/Cydia.app") !== -1 ||
            path.indexOf("/bin/bash") !== -1 ||
            path.indexOf("/usr/sbin/sshd") !== -1) {
            args[0].ptr(""); // Return empty path
        }
    }
});
```

## File Structure for Analysis
```
/Users/bogusdeck/Projects/bug/moovit/ios/
├── Moovit.ipa                    # Original IPA
├── Moovit_extracted/             # Unzipped IPA
│   └── Payload/
│       └── Moovit.app/
├── class_dump/                   # class-dump headers
├── analysis/
│   ├── info_plist.json
│   ├── entitlements.plist
│   ├── mobileprovision.plist
│   ├── url_schemes.txt
│   ├── universal_links.txt
│   ├── api_endpoints.txt
│   ├── firebase_config.json
│   ├── keychain_items.txt
│   ├── hardcoded_secrets.txt
│   └── strings.txt
└── frida_scripts/
    ├── bypass_ssl_ios.js
    ├── bypass_jailbreak.js
    ├── hook_keychain.js
    ├── hook_crypto.js
    └── hook_auth.js
```

## Next Steps
1. [ ] Obtain IPA (App Store, Corellium, or jailbroken device)
2. [ ] Extract and analyze Info.plist, entitlements, provision profile
3. [ ] Run class-dump and strings analysis
4. [ ] Extract Firebase config (GoogleService-Info.plist)
5. [ ] Map all API endpoints from binary
6. [ ] Analyze URL schemes and Universal Links
7. [ ] Check Keychain usage for token storage
8. [ ] Test In-App Purchase validation (Moovit+)
9. [ ] Dynamic analysis with Frida/Objection
10. [ ] Network interception with Burp
11. [ ] Document findings