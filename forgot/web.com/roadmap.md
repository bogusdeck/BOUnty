# Bug Bounty Roadmap & Tool Guide

This document outlines the theoretical mechanics of how common security tools are used in the standard phases of a security assessment.

## 1. Reconnaissance (Mapping the Attack Surface)
The goal of this phase is to discover as much of the target's infrastructure as possible.

*   **Subdomain Enumeration:** Tools like **`subfinder`** and **`amass`** are used to find subdomains (e.g., `api.example.com`, `staging.example.com`). This helps expand the scope of what can be tested.
*   **Probing:** Once a list of potential subdomains is gathered, **`httpx`** is often used to filter the list and determine which of those subdomains are actually resolving and hosting active web servers.

## 2. Content Discovery & Enumeration
After identifying live web servers, researchers try to understand what applications and content are hosted on them.

*   **URL Discovery:** Tools like **`gau`** (Get All URLs) fetch known URLs from passive sources (like the Wayback Machine or AlienVault OTX). This can reveal hidden endpoints or historical paths that might still be accessible.
*   **Directory & File Fuzzing:** **`ffuf`** (Fuzz Faster U Fool) is a web fuzzer. It takes a list of common directory and file names (often from **`SecLists`**) and rapidly requests them from the server to find unlinked or hidden administrative panels, configuration files, or API endpoints.

## 3. Vulnerability Discovery
Once the application's structure is understood, researchers look for specific flaws.

*   **Template-Based Scanning:** **`nuclei`** is a fast vulnerability scanner that uses community-curated templates to check for known misconfigurations, exposed panels, or specific CVEs across the discovered attack surface.
*   **Targeted Scanning:**
    *   **`sqlmap`** is specialized for detecting and exploiting SQL injection vulnerabilities in database-backed applications.
    *   **`dalfox`** is a tool specifically designed to automate the discovery of Cross-Site Scripting (XSS) vulnerabilities.

## Recommended Next Steps
Practice using these tools in safe, authorized environments before using them on live bug bounty targets. Platforms like PortSwigger Web Security Academy, Hack The Box, or TryHackMe offer excellent, legal environments to understand how these vulnerabilities work and how the tools identify them.
