# Moovit API Endpoints - Analysis Guide

## Base URLs to Discover
- Primary API: Likely `api.moovitapp.com` or similar
- CDN/Assets: `cdn.moovitapp.com` or similar
- Firebase: `firebasedatabase.app`, `firestore.googleapis.com`
- Push: `fcm.googleapis.com`

## Authentication Flow
1. **Login/Register** - Email, phone, Google, Apple, Facebook
2. **Token Types** - JWT, Firebase ID tokens, custom tokens
3. **Token Storage** - Keychain (iOS), KeyStore/SharedPreferences (Android)
4. **Token Refresh** - Automatic or manual
5. **Session Management** - Expiry, invalidation, multi-device

## Key API Categories

### 1. User Management
```
POST   /auth/login
POST   /auth/register
POST   /auth/refresh
POST   /auth/logout
POST   /auth/forgot-password
POST   /auth/reset-password
GET    /user/profile
PUT    /user/profile
DELETE /user/account
GET    /user/preferences
PUT    /user/preferences
```

### 2. Transit Data
```
GET    /transit/agencies
GET    /transit/routes
GET    /transit/stops
GET    /transit/schedules
GET    /transit/realtime/arrivals
GET    /transit/realtime/vehicle-positions
GET    /transit/alerts
GET    /transit/trip-planner
```

### 3. Navigation & Routing
```
POST   /navigation/plan
GET    /navigation/routes/:id
GET    /navigation/directions
POST   /navigation/start
PUT    /navigation/update
POST   /navigation/arrival
GET    /navigation/history
```

### 4. Moovit+ (Premium)
```
GET    /subscription/status
POST   /subscription/purchase
POST   /subscription/restore
POST   /subscription/cancel
GET    /premium/features
GET    /premium/saferide
GET    /premium/compare-routes
GET    /premium/arrival-updates
GET    /premium/offline-maps
```

### 5. WayFinder (AR)
```
GET    /wayfinder/config
GET    /wayfinder/poi
POST   /wayfinder/session
GET    /wayfinder/offline-data
```

### 6. User Data & Privacy
```
GET    /user/trips/history
GET    /user/favorites
POST   /user/favorites
DELETE /user/favorites/:id
GET    /user/recent-stops
GET    /user/home-work
PUT    /user/home-work
GET    /user/notifications
PUT    /user/notifications/:id/read
```

### 7. Social / Community
```
GET    /community/reports
POST   /community/reports
GET    /community/crowdsource
POST   /community/validation
```

### 8. Device & Push
```
POST   /device/register
PUT    /device/update
DELETE /device/unregister
GET    /push/preferences
PUT    /push/preferences
```

## Testing Checklist

### Authentication & Authorization
- [ ] Token validation (expired, malformed, tampered)
- [ ] JWT algorithm confusion (none, RS256 vs HS256)
- [ ] Token replay across endpoints
- [ ] Privilege escalation (user -> admin)
- [ ] IDOR on user-specific endpoints
- [ ] Broken object-level authorization
- [ ] Session fixation
- [ ] Concurrent session limits
- [ ] Password reset token brute force
- [ ] OAuth state parameter validation

### Input Validation
- [ ] SQL injection in search/filter params
- [ ] NoSQL injection (Firebase)
- [ ] XSS in reflected endpoints
- [ ] Path traversal in file endpoints
- [ ] XXE in XML endpoints
- [ ] SSRF in webhook/callback URLs
- [ ] Mass assignment in profile updates
- [ ] Parameter pollution

### Rate Limiting & DoS
- [ ] Login/registration rate limits
- [ ] API rate limits per endpoint
- [ ] GraphQL complexity limits (if applicable)
- [ ] Large payload handling
- [ ] Pagination limits

### Data Exposure
- [ ] PII in API responses
- [ ] Location precision
- [ ] Trip history exposure
- [ ] Payment info leakage
- [ ] Internal IDs in responses
- [ ] Debug/info endpoints
- [ ] Swagger/OpenAPI exposure

### Business Logic
- [ ] Moovit+ bypass (feature flags)
- [ ] Subscription validation (client vs server)
- [ ] Free trial abuse
- [ ] Referral/credit manipulation
- [ ] Coupon/promo code validation
- [ ] Offline map download limits
- [ ] AR session limits

### Firebase Specific
- [ ] Database rules misconfiguration
- [ ] Storage bucket permissions
- [ ] Auth provider misconfiguration
- [ ] Functions endpoint exposure
- [ ] Analytics data exposure

## Tools for API Analysis

### Burp Suite (Manual Only - Per Program Rules)
- Proxy traffic from mobile apps
- Map all endpoints
- Test each endpoint manually
- Use Logger++ for tracking

### Postman/Insomnia
- Import collected endpoints
- Create test collections
- Automate regression tests

### Custom Scripts
```bash
# Extract endpoints from decompiled code
grep -r "api\." moovit_jadx/ --include="*.java" | grep -oE 'https?://[^"\s]+' | sort -u

# Find hardcoded URLs
grep -r "moovitapp\|moovit\.com" moovit_jadx/ --include="*.java" | sort -u
```

## Documentation Template

### Per Endpoint
```
Endpoint: GET /api/v1/user/profile
Auth: Bearer Token
Params: user_id (optional)
Response: {id, email, name, phone, preferences, created_at}
Tests:
  - [ ] Valid token returns own profile
  - [ ] Invalid token returns 401
  - [ ] Other user_id returns 403 (IDOR check)
  - [ ] Rate limited after X requests
  - [ ] PII exposure check
```

## Moovit-Specific Endpoints to Prioritize

1. **Subscription Validation** - `/subscription/status`, `/subscription/validate`
2. **Trip Planning** - `/navigation/plan` (parameter tampering)
3. **Real-time Data** - `/transit/realtime/*` (IDOR on vehicle/stop IDs)
4. **User Data** - `/user/*` (profile, history, favorites)
5. **Community Reports** - `/community/reports` (content injection)
6. **Push Registration** - `/device/register` (device spoofing)
7. **WayFinder** - `/wayfinder/*` (AR session manipulation)

## Next Steps
1. [ ] Intercept traffic from Android app
2. [ ] Intercept traffic from iOS app
3. [ ] Compare API versions between platforms
4. [ ] Document all discovered endpoints
5. [ ] Test authentication flows
6. [ ] Test IDOR/authorization on each endpoint
7. [ ] Test Moovit+ subscription logic
8. [ ] Test WayFinder API
9. [ ] Check Firebase configuration
10. [ ] Document findings