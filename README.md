# Deplox Community & Support

Public companion repository for **[Deplox](https://www.deplox.cloud)** (`app.deplox.cloud`) — deploy and manage web apps, static sites, databases, background workers, and scheduled jobs on your own Linux VPS servers.

This repository hosts community issue tracking, public release notes, checksums, and a mirror of the server agent installer script. The core platform source code is kept in a private repository.

## Quick Links

- **Website:** [www.deplox.cloud](https://www.deplox.cloud)
- **Dashboard:** [app.deplox.cloud](https://app.deplox.cloud)
- **Documentation:** [docs.deplox.cloud](https://docs.deplox.cloud)
- **Bug Reports & Feature Requests:** [Issues](https://github.com/fatiudeen/deplox-ext/issues)
- **Releases & Changelog:** [Releases](https://github.com/fatiudeen/deplox-ext/releases)
- **Security Policy:** [SECURITY.md](./SECURITY.md)

## Server Agent Installer

Connect a Linux VPS (Ubuntu 22.04+, Ubuntu 24.04, Debian 12+) using a scoped server token created inside your Deplox dashboard:

```bash
curl -fsSL https://get.deplox.cloud/deploxd | sudo sh -s -- --token <token>
```

You can inspect the live installer script directly at [https://get.deplox.cloud/deploxd](https://get.deplox.cloud/deploxd) or review the mirrored files under [`install/`](./install/):

- `install/install-deploxd.sh` — latest stable installer script
- `install/VERSION` — latest stable release version (updated automatically on release)
- `install/SHA256SUMS` — SHA-256 checksums for released binaries and installer script

To verify a downloaded installer or binary against the published checksums:

```bash
curl -fsSL https://get.deplox.cloud/releases/latest/SHA256SUMS -o SHA256SUMS
sha256sum -c --ignore-missing SHA256SUMS
```

## Reporting Issues

- For bugs and feature requests, please use the [issue templates](https://github.com/fatiudeen/deplox-ext/issues/new/choose).
- **Never** paste tokens, passwords, private keys, or unredacted environment variables in public issues.
- For security vulnerabilities, follow [SECURITY.md](./SECURITY.md) for private disclosure.
