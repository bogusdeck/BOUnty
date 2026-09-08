# WayFinder (AR Feature) - Analysis Guide

## Overview
- **Platform:** iOS only (iPhone with ARKit support)
- **Feature:** Augmented Reality helper to find transit stops
- **Access:** Through Moovit iOS app
- **Tech Stack:** ARKit, CoreLocation, SceneKit/RealityKit

## Attack Surface

### 1. ARKit Session Management
- `ARWorldTrackingConfiguration`
- `ARSession` lifecycle (run, pause, stop)
- World mapping & persistence
- Plane detection (horizontal/vertical)
- Image tracking (if used for stop markers)

### 2. Camera & Sensor Access
- Camera feed processing
- Motion data (accelerometer, gyroscope)
- Location data (GPS, compass)
- LiDAR (on supported devices)

### 3. Data Flow
```
User Location + Camera → ARKit → Stop Detection → Overlay Rendering → User View
                ↓
         Backend API (stop positions, metadata)
```

### 4. Offline Data
- Pre-downloaded stop positions
- 3D models/markers
- Map tiles for AR
- Cached sessions

## Static Analysis Targets

### Info.plist Permissions
```xml
<key>NSCameraUsageDescription</key>
<string>...</string>
<key>NSLocationWhenInUseUsageDescription</key>
<string>...</string>
<key>NSLocationAlwaysAndWhenInUseUsageDescription</key>
<string>...</string>
<key>NSMotionUsageDescription</key>
<string>...</string>
<key>UIRequiredDeviceCapabilities</key>
<array>
    <string>arkit</string>
</array>
```

### Entitlements
- `com.apple.developer.arkit` (if required)
- Location permissions
- Camera permissions

### Code Analysis (class-dump/Ghidra)
Search for:
- `ARSCNView`, `ARSKView`, `ARView` (RealityKit)
- `ARSession`, `ARConfiguration`
- `ARWorldTrackingConfiguration`
- `ARAnchor`, `ARPlaneAnchor`, `ARImageAnchor`
- `CLLocationManager`
- `CMMotionManager`
- Custom AR delegates

## Dynamic Analysis

### Frida Hooks for ARKit
```javascript
// hook_arkit.js
// ARSession
var ARSession = ObjC.classes.ARSession;
if (ARSession) {
    // Hook runWithConfiguration
    var runConfig = ARSession["- runWithConfiguration:"];
    Interceptor.attach(runConfig.implementation, {
        onEnter: function(args) {
            var config = args[2];
            console.log("[+] ARSession runWithConfiguration:", config);
            // Inspect configuration
        }
    });
    
    // Hook delegate methods
    // session:didAddAnchors:
    // session:didUpdateAnchors:
    // session:didRemoveAnchors:
    // session:cameraDidChangeTrackingState:
}

// ARWorldTrackingConfiguration
var ARWorldTrackingConfig = ObjC.classes.ARWorldTrackingConfiguration;
if (ARWorldTrackingConfig) {
    // Check plane detection settings
    // Check environment texturing
    // Check frame semantics
}

// ARAnchor / Custom Anchors (for stops)
var ARAnchor = ObjC.classes.ARAnchor;
Interceptor.attach(ARAnchor["- initWithTransform:"].implementation, {
    onEnter: function(args) {
        var transform = args[2];
        console.log("[+] ARAnchor created:", transform);
    }
});
```

### Location Hooking
```javascript
// hook_location.js
var CLLocationManager = ObjC.classes.CLLocationManager;
var startUpdatingLocation = CLLocationManager["- startUpdatingLocation"];
Interceptor.attach(startUpdatingLocation.implementation, {
    onEnter: function(args) {
        console.log("[+] startUpdatingLocation called");
    }
});

var delegate = ObjC.protocols.CLLocationManagerDelegate;
// Hook locationManager:didUpdateLocations:
```

### Network Interception (WayFinder API)
```javascript
// Hook NSURLSession for WayFinder endpoints
var NSURLSession = ObjC.classes.NSURLSession;
var dataTask = NSURLSession["- dataTaskWithRequest:completionHandler:"];
Interceptor.attach(dataTask.implementation, {
    onEnter: function(args) {
        var request = args[2];
        var url = request.URL().absoluteString();
        if (url.indexOf("wayfinder") !== -1 || url.indexOf("ar") !== -1) {
            console.log("[+] WayFinder API request:", url);
            console.log("    Method:", request.HTTPMethod());
            if (request.HTTPBody()) {
                console.log("    Body:", request.HTTPBody().toString());
            }
        }
    }
});
```

## Testing Checklist

### AR Session Security
- [ ] Session hijacking (anchor injection)
- [ ] World map persistence/loading
- [ ] Configuration tampering (plane detection, etc.)
- [ ] Delegate method manipulation
- [ ] Camera feed access/recording

### Location & Sensor
- [ ] GPS spoofing detection
- [ ] Compass/heading manipulation
- [ ] Motion data injection
- [ ] Location permission bypass

### Data Privacy
- [ ] Camera feed upload (should not happen)
- [ ] AR world map data exposure
- [ ] Precise location tracking
- [ ] Sensor data logging

### API Endpoints
- [ ] `/wayfinder/config` - configuration download
- [ ] `/wayfinder/poi` - points of interest (stops)
- [ ] `/wayfinder/session` - session management
- [ ] `/wayfinder/offline-data` - offline cache
- [ ] IDOR on stop/POI IDs
- [ ] Rate limiting

### Offline Data
- [ ] Encrypted storage
- [ ] Integrity verification
- [ ] Tampering detection
- [ ] Cache poisoning

### Business Logic
- [ ] AR feature gating (premium vs free)
- [ ] Device capability checks
- [ ] Session limits
- [ ] Concurrent AR sessions

## Vulnerability Scenarios

### High Impact
1. **AR Anchor Injection** - Place fake stops/markers
2. **Location Spoofing** - Bypass location verification
3. **Camera Data Exfiltration** - Upload camera feed
4. **World Map Theft** - Extract mapped environment
5. **Premium Bypass** - Access AR features without subscription

### Medium Impact
1. **Information Disclosure** - Stop metadata exposure
2. **DoS via AR Session** - Resource exhaustion
3. **Offline Cache Poisoning** - Corrupt cached data
4. **Sensor Data Manipulation** - False positioning

### Low Impact
1. **UI Redressing** - Overlay manipulation
2. **Permission Bypass** - Access without consent
3. **Debug Info Leak** - AR session logs

## Tools

### Static
- `class-dump` / `class-dump-dyld`
- Hopper / Ghidra / IDA Pro
- `strings` on binary
- `plutil` for Info.plist

### Dynamic
- Frida (jailbroken/Corellium)
- Objection
- Xcode Debug View Hierarchy
- Console.app / `log stream`

### Network
- Burp Suite (manual)
- mitmproxy
- Charles Proxy

## File Structure
```
/Users/bogusdeck/Projects/bug/moovit/wayfinder/
├── analysis/
│   ├── info_plist_permissions.txt
│   ├── entitlements.txt
│   ├── arkit_classes.txt
│   ├── api_endpoints.txt
│   ├── offline_data_format.txt
│   └── premium_gating.txt
├── frida_scripts/
│   ├── hook_arkit.js
│   ├── hook_location.js
│   ├── hook_wayfinder_api.js
│   └── bypass_premium.js
└── notes/
    ├── ar_session_flow.md
    ├── data_flow.md
    └── attack_vectors.md
```

## Next Steps
1. [ ] Get Moovit iOS app with WayFinder
2. [ ] Extract and analyze WayFinder-related code
3. [ ] Map WayFinder API endpoints
4. [ ] Test AR session manipulation
5. [ ] Test location spoofing in AR context
6. [ ] Check offline data storage
7. [ ] Test premium gating for AR features
8. [ ] Document findings