# Web.com Bug Bounty Program - Key Takeaways

## 🎯 Scope
*   **In-Scope Primary Targets:**
    *   `https://www.networksolutions.com`
    *   `https://www.bluehost.com/`
    *   `https://www.hostgator.com/`
*   **In-Scope Subdomains:** Any subdomain accessed *after* user authentication (navigation flow must be clearly showcased).
*   **Out-of-Scope for Rewards (VDP only):** `*.web.com`, `*.register.com`, `*.networksolutions.com`, `https://app.gator.com/`, `*.bluehost.com`, `*.hostgator.com`, `https://app.web.com`. Subdomain takeovers are also VDP only.

## ⚙️ Testing Rules & Headers
*   **Required Headers (Automated & Manual):**
    ```http
    X-Request-Purpose: Research
    X-Bugcrowd-Ninja: [your_bugcrowd_username]
    ```
*   **Accounts:** Use your `@bugcrowdninja.com` email address for signups.
*   **Customer Data:** Interacting with real customer accounts/data is strictly forbidden.
*   **Reporting:** Group multiple vulnerable parameters on the same endpoint into a single report.
*   **Scanning:** Keep automated scanning minimal during regular PDT business hours.

## 💰 Rewards & Specific Restrictions
*   **XSS Cap:** All XSS findings are capped at a maximum of **P3 (Medium)**.
*   **Strict Nondisclosure:** Public release of vulnerabilities is prohibited.

## 🚫 Excluded Issues (Do NOT Report)
*   DoS / DDoS attacks.
*   DMARC / SPF misconfigurations or email spoofing.
*   Open Redirect vulnerabilities.
*   Clickjacking & Unauthenticated / Logout CSRF.
*   Self-XSS and XSS on user-controlled website builder pages.
*   Verbose Error Messages, stack traces, version disclosures, or `info.php` (unless exploitable).
*   Missing HTTP / SSL / TLS security headers or cookie flags without demonstrated impact.
*   Anti-automation bypasses (missing rate-limiting, CAPTCHA, brute-force).
*   Third-party component vulnerabilities without an exploit path.
*   Leaked Secrets / API keys from third-party aggregators (Dehashed, IntelX).
*   Recently disclosed zero-day vulnerabilities (<30 days).
*   Chatbox testing.
