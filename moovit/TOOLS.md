# Installed Tools & Quick Commands

## Mobile Analysis Tools (Installed)

### Java/APK Tools
- `jadx` - Java decompiler (install: `brew install jadx`)
- `apktool` - APK decoder (install: `brew install apktool`)
- `aapt` / `aapt2` - Android asset packaging tool (in build-tools)

### Frida Ecosystem (Python)
```bash
# Already installed via pip:
# frida==17.16.4
# frida-tools==14.10.4
# objection==1.12.5

# Usage:
frida-ps -Uai                    # List iOS apps
frida-ps -Ua                     # List Android apps
objection -g com.tranzmate explore  # Android exploration
objection -g "Moovit" explore       # iOS exploration (needs jailbreak/Corellium)
frida -U -f com.tranzmate -l script.js  # Frida script injection
```

### iOS Tools (Need macOS)
```bash
# Install on macOS:
brew install class-dump
# Or use class-dump-dyld for newer iOS

# Hopper Disassembler (GUI) - https://www.hopperapp.com/
# Ghidra (free) - https://ghidra-sre.org/
```

### Network Tools
```bash
# Burp Suite Community/Pro - Manual testing only
# mitmproxy
pip3 install mitmproxy

# Charles Proxy (GUI)
```

### APK Download
```bash
# gplaycli (configured but needs Google account)
gplaycli -d com.tranzmate -c config_file

# Manual: APKMirror, APKPure, Play Store (with device)
```

## Quick Analysis Commands

### Android Static
```bash
cd /Users/bogusdeck/Projects/bug/moovit/android

# APK info
aapt dump badging moovit.apk

# Decode with apktool
apktool d moovit.apk -o moovit_decoded

# Decompile with jadx
jadx -d moovit_jadx moovit.apk

# Find URLs
grep -r "https\?://" moovit_jadx/ --include="*.java" | grep -oE 'https?://[^"\s]+' | sort -u

# Find API endpoints
grep -r "api\." moovit_jadx/ --include="*.java" | sort -u

# Find Firebase
grep -r "firebase\|google-services" moovit_jadx/ --include="*.java" -i

# Find secrets
grep -r "api[_-]key\|secret\|password\|token" moovit_jadx/ --include="*.java" -i

# Exported components
grep -A5 "exported=\"true\"" moovit_decoded/AndroidManifest.xml
```

### iOS Static
```bash
cd /Users/bogusdeck/Projects/bug/moovit/ios

# Extract IPA
unzip Moovit.ipa -d Moovit_extracted

# Info.plist
plutil -p Moovit_extracted/Payload/Moovit.app/Info.plist

# Entitlements
codesign -d --entitlements :- Moovit_extracted/Payload/Moovit.app/Moovit

# Provisioning profile
security cms -D -i Moovit_extracted/Payload/Moovit.app/embedded.mobileprovision

# Class dump
class-dump Moovit_extracted/Payload/Moovit.app/Moovit -H -o class_dump

# Strings
strings Moovit_extracted/Payload/Moovit.app/Moovit > strings.txt

# Find URLs
grep -r "https\?://" class_dump/ --include="*.h" | grep -oE 'https?://[^"\s]+' | sort -u

# Find Firebase
grep -r "firebase\|GoogleService" class_dump/ --include="*.h" -i
```

### Frida Scripts Location
```
/Users/bogusdeck/Projects/bug/moovit/android/frida_scripts/
/Users/bogusdeck/Projects/bug/moovit/ios/frida_scripts/
/Users/bogusdeck/Projects/bug/moovit/wayfinder/frida_scripts/
```

### Objection Commands
```bash
# Android
objection -g com.tranzmate explore

# Inside objection:
# android hooking list classes
# android hooking watch class_method
# android keystore list
# android prefs list
# android sqlite list
# android filesystem list

# iOS (jailbroken/Corellium)
objection -g "Moovit" explore

# Inside objection:
# ios hooking list classes
# ios hooking watch class_method
# ios keychain dump
# ios cookies list
# ios plist cat Info.plist
```

## Frida Script Templates

### SSL Pinning Bypass (Android)
```javascript
// bypass_ssl_android.js
Java.perform(function() {
    // OkHttp 3.x
    try {
        var OkHttpClient = Java.use("okhttp3.OkHttpClient");
        OkHttpClient.prototype.setCertificatePinner.implementation = function(certPinner) {
            console.log("[+] Bypassing OkHttp Certificate Pinning");
            return this;
        };
    } catch(e) {}
    
    // OkHttp 4.x
    try {
        var OkHttpClient = Java.use("okhttp3.OkHttpClient");
        OkHttpClient.Builder.prototype.certificatePinner.implementation = function(certPinner) {
            console.log("[+] Bypassing OkHttp Certificate Pinning (Builder)");
            return this;
        };
    } catch(e) {}
    
    // TrustManager
    var TrustManager = Java.use("javax.net.ssl.TrustManager");
    // ... more bypasses
});
```

### SSL Pinning Bypass (iOS)
```javascript
// bypass_ssl_ios.js
// TrustKit
if (ObjC.classes.TrustKit) {
    var TrustKit = ObjC.classes.TrustKit;
    var sharedInstance = TrustKit.sharedInstance();
    sharedInstance.pinningDelegate = null;
    console.log("[+] TrustKit pinning disabled");
}

// Alamofire / NSURLSession
var NSURLSession = ObjC.classes.NSURLSession;
// Hook delegate method: URLSession:task:didReceiveChallenge:completionHandler:
```

### Root/Jailbreak Bypass (Android)
```javascript
// bypass_root.js
Java.perform(function() {
    var RootPackages = [
        "com.noshufou.android.su",
        "com.noshufou.android.su.elite",
        "eu.chainfire.supersu",
        "com.koushikdutta.superuser",
        "com.thirdparty.superuser",
        "com.yellowes.su",
        "com.topjohnwu.magisk",
        "com.koushikdutta.rommanager",
        "com.koushikdutta.rommanager.license"
    ];
    
    var PackageManager = Java.use("android.content.pm.PackageManager");
    PackageManager.getPackageInfo.overload('java.lang.String', 'int').implementation = function(pkg, flags) {
        if (RootPackages.indexOf(pkg) !== -1) {
            throw Java.use("android.content.pm.PackageManager$NameNotFoundException").$new();
        }
        return this.getPackageInfo(pkg, flags);
    };
    
    // Also check for su binary
    var File = Java.use("java.io.File");
    File.exists.implementation = function() {
        var path = this.getAbsolutePath();
        if (path.indexOf("su") !== -1 || path.indexOf("magisk") !== -1) {
            return false;
        }
        return this.exists();
    };
});
```

## Directory Structure
```
/Users/bogusdeck/Projects/bug/moovit/
├── PROGRAM_SUMMARY.md          # Program overview & rules
├── TODO.md                     # Master checklist & progress
├── TOOLS.md                    # This file
├── android/
│   ├── ANALYSIS_GUIDE.md       # Android analysis guide
│   ├── moovit.apk              # (download here)
│   ├── moovit_decoded/         # apktool output
│   ├── moovit_jadx/            # jadx output
│   ├── analysis/               # Analysis outputs
│   └── frida_scripts/          # Frida scripts
├── ios/
│   ├── ANALYSIS_GUIDE.md       # iOS analysis guide
│   ├── Moovit.ipa              # (download here)
│   ├── Moovit_extracted/       # Unzipped IPA
│   ├── class_dump/             # class-dump headers
│   ├── analysis/               # Analysis outputs
│   └── frida_scripts/          # Frida scripts
├── wayfinder/
│   ├── ANALYSIS_GUIDE.md       # WayFinder analysis guide
│   ├── analysis/               # Analysis outputs
│   └── frida_scripts/          # Frida scripts
├── api/
│   └── API_ANALYSIS_GUIDE.md   # API endpoints guide
├── reports/                    # Vulnerability reports
├── tools/                      # Custom tools/scripts
└── notes/                      # General notes
```

## Next Steps
1. Download APK/IPA manually
2. Run static analysis commands above
3. Set up Frida/Objection on test devices
4. Begin dynamic analysis
5. Document findings in respective analysis/ folders