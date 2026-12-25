# Security Policy

## Reporting a Vulnerability

**Please do not report security vulnerabilities through public GitHub issues or discussions.**

Instead, report vulnerabilities privately using either:

1. **GitHub Private Vulnerability Reporting:** [Open a private security advisory](https://github.com/fatiudeen/deplox-ext/security/advisories/new)
2. **Email:** `security@deplox.cloud`

Please include:

- A description of the vulnerability and its potential impact.
- Steps to reproduce or a minimal proof of concept.
- Affected surface (dashboard, API, server agent, or installer) and version if known.

## Response Expectations

- We aim to acknowledge reports within **2 business days**.
- We will share status updates as we investigate, patch, and validate a fix.
- Please give us a reasonable window to resolve and release a fix before any public disclosure.

## Scope

In scope:

- `app.deplox.cloud`, `api.deplox.cloud`, `get.deplox.cloud`, and `docs.deplox.cloud`
- The Deplox server agent (`deploxd`) and installer script (`install/install-deploxd.sh`)

Out of scope:

- Third-party services, customer-deployed applications, or denial-of-service testing against live production infrastructure.
