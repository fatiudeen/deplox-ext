# Changelog

Public release history for Deplox server agent (`deploxd`) releases. Stable releases are mirrored automatically alongside `install/install-deploxd.sh`, `install/VERSION`, and `install/SHA256SUMS`.

See [GitHub Releases](https://github.com/fatiudeen/deplox-ext/releases) for downloadable checksums and installer snapshots.

## v0.1.0 (2027-01-02)

### Added
- **Release channels & prerelease guards:** Added `stable`, `rc`, and `dev` update channels so production servers tracking `stable` automatically refuse prerelease builds.
- **Chunked CLI source & static uploads:** Added host-side staged uploads with size limits, checksum verification, service-ownership checks, confined archive extraction, automatic cleanup of abandoned uploads, local-context container builds, and atomic static site publishing.
- **Forced fresh image pulls:** Supported pulling fresh container images on explicit image redeploys so mutable tags do not reuse stale cached layers.

### Release Artifacts

- Published `deploxd` `v0.1.0` (`linux/amd64`, `linux/arm64`) to `https://get.deplox.cloud/releases/v0.1.0/`.
- Updated `install/install-deploxd.sh`, `install/VERSION`, and `install/SHA256SUMS`.
- See the [v0.1.0 release](https://github.com/fatiudeen/deplox-ext/releases/tag/v0.1.0) for verification checksums.

## v0.0.12 (2026-12-30)

### Added
- **Host-Enforced Agent Kill-Switches:** Added local-only switches (`DEPLOX_ALLOW_HOST_TERMINAL`, `DEPLOX_ALLOW_CONTAINER_EXEC`, `DEPLOX_ALLOW_AUTO_UPDATE`, `DEPLOX_ALLOW_FILE_INSPECT`, `DEPLOX_ALLOW_HOST_REBOOT`) in the agent environment configuration and `--strict-trust` / `--disable-*` installer flags so server owners can lock remote operations locally.
- **VPS-Local Secret Files:** Added confined loading of local `.env` secret files directly on the server during container launch so secrets never need to leave the server; blocked remote file browsing of local secrets and vault credential directories.

### Release Artifacts

- Published `deploxd` `v0.0.12` (`linux/amd64`, `linux/arm64`) to `https://get.deplox.cloud/releases/v0.0.12/`.
- Updated `install/install-deploxd.sh`, `install/VERSION`, and `install/SHA256SUMS`.
- See the [v0.0.12 release](https://github.com/fatiudeen/deplox-ext/releases/tag/v0.0.12) for verification checksums.

## v0.0.11 (2026-12-28)

### Added
- **Expanded Linux distribution support:** Added RHEL/DNF-based distribution support in the `deploxd` installer and host capability manager.
- **Agent crash diagnostics:** Added scrubbed crash reporting on daemon restart to surface unexpected agent exits to platform operators.
- **Scoped volume files & read-only host disk insights:** Added kernel-confined volume file operations (including safe `.zip` and `.tar.gz` extraction and optional hard quota enforcement), bounded disk usage scans, diagnostic flags (oversized logs, world-writable files, broken symlinks, root-owned entries), and a strictly read-only host disk inspector with sensitive runtime file protection.

### Security
- **EdgeProxy anti-probe hardening:** Dropped unknown-host traffic, blocked common vulnerability scanner paths, enforced proxy security headers (`X-Content-Type-Options: nosniff`), and restricted trusted forwarded-IP headers to configured proxy CIDRs.
- **Static site path-traversal protection:** Hardened static site and public folder serving with kernel-enforced root confinement to block encoded path traversal and escaping symlinks.
- **Archive extraction hardening:** Blocked zip-slip paths, absolute entries, symlinks, special device nodes, and excessive decompression ratios during volume archive extraction.
- **Container runtime & egress hardening:** Enforced `no-new-privileges`, dropped default Linux capabilities, container PID limits, host bind-mount restrictions, and outbound SSRF protection for HTTP cron jobs and S3 backup transfers.
- **Two-tier host capability taxonomy:** Separated automatic baseline hardening (`sysctl`, Fail2ban, log cleanup, security updates without auto-reboot) from consent-required firewall and SSH changes.
- **Networking dependency updates:** Updated Go networking libraries to remediate reported CVEs.

### Release Artifacts

- Published `deploxd` `v0.0.11` (`linux/amd64`, `linux/arm64`) to `https://get.deplox.cloud/releases/v0.0.11/`.
- Updated `install/install-deploxd.sh`, `install/VERSION`, and `install/SHA256SUMS`.
- See the [v0.0.11 release](https://github.com/fatiudeen/deplox-ext/releases/tag/v0.0.11) for verification checksums.

## v0.0.10 (2026-12-28)

### Added
- **Expanded Linux distribution support:** Added RHEL/DNF-based distribution support in the `deploxd` installer and host capability manager.
- **Agent crash diagnostics:** Added scrubbed crash reporting on daemon restart to surface unexpected agent exits to platform operators.
- **Scoped volume files & read-only host disk insights:** Added kernel-confined volume file operations (including safe `.zip` and `.tar.gz` extraction and optional hard quota enforcement), bounded disk usage scans, diagnostic flags (oversized logs, world-writable files, broken symlinks, root-owned entries), and a strictly read-only host disk inspector with sensitive runtime file protection.

### Security
- **EdgeProxy anti-probe hardening:** Dropped unknown-host traffic, blocked common vulnerability scanner paths, enforced proxy security headers (`X-Content-Type-Options: nosniff`), and restricted trusted forwarded-IP headers to configured proxy CIDRs.
- **Static site path-traversal protection:** Hardened static site and public folder serving with kernel-enforced root confinement to block encoded path traversal and escaping symlinks.
- **Archive extraction hardening:** Blocked zip-slip paths, absolute entries, symlinks, special device nodes, and excessive decompression ratios during volume archive extraction.
- **Container runtime & egress hardening:** Enforced `no-new-privileges`, dropped default Linux capabilities, container PID limits, host bind-mount restrictions, and outbound SSRF protection for HTTP cron jobs and S3 backup transfers.
- **Two-tier host capability taxonomy:** Separated automatic baseline hardening (`sysctl`, Fail2ban, log cleanup, security updates without auto-reboot) from consent-required firewall and SSH changes.
- **Networking dependency updates:** Updated Go networking libraries to remediate reported CVEs.

### Release Artifacts

- Published `deploxd` `v0.0.10` (`linux/amd64`, `linux/arm64`) to `https://get.deplox.cloud/releases/v0.0.10/`.
- Updated `install/install-deploxd.sh`, `install/VERSION`, and `install/SHA256SUMS`.
- See the [v0.0.10 release](https://github.com/fatiudeen/deplox-ext/releases/tag/v0.0.10) for verification checksums.

## v0.0.9 (2026-12-28)

### Added
- **Expanded Linux distribution support:** Added RHEL/DNF-based distribution support in the `deploxd` installer and host capability manager.
- **Agent crash diagnostics:** Added scrubbed crash reporting on daemon restart to surface unexpected agent exits to platform operators.

### Security
- **EdgeProxy anti-probe hardening:** Dropped unknown-host traffic, blocked common vulnerability scanner paths, enforced proxy security headers (`X-Content-Type-Options: nosniff`), and restricted trusted forwarded-IP headers to configured proxy CIDRs.
- **Static site path-traversal protection:** Hardened static site serving to block encoded path traversal attempts.
- **Container runtime & egress hardening:** Enforced `no-new-privileges`, dropped default Linux capabilities, container PID limits, host bind-mount restrictions, and outbound SSRF protection for HTTP cron jobs and S3 backup transfers.
- **Two-tier host capability taxonomy:** Separated automatic baseline hardening (`sysctl`, Fail2ban, log cleanup, security updates without auto-reboot) from consent-required firewall and SSH changes.
- **Networking dependency updates:** Updated Go networking libraries to remediate reported CVEs.

### Release Artifacts

- Published `deploxd` `v0.0.9` (`linux/amd64`, `linux/arm64`) to `https://get.deplox.cloud/releases/v0.0.9/`.
- Updated `install/install-deploxd.sh`, `install/VERSION`, and `install/SHA256SUMS`.
- See the [v0.0.9 release](https://github.com/fatiudeen/deplox-ext/releases/tag/v0.0.9) for verification checksums.

## v0.0.8 (2026-12-28)

### Added
- **Phoenix Restore:** 1-click server resurrection, cold workspace restore, and non-destructive DR drills from encrypted S3 snapshots.
- **Synthetic Uptime Monitoring & Public Status Pages:** Built-in HTTP/TCP endpoint probes, 90-day daily uptime history, automated incidents, maintenance windows, and shareable `/status/<slug>` pages with JSON Feeds.
- **Expanded Linux distribution support:** Added RHEL/DNF-based distribution support in the `deploxd` installer and host capability manager.
- **Agent crash diagnostics:** Added scrubbed crash reporting on daemon restart to surface unexpected agent exits to platform operators.

### Security
- **EdgeProxy anti-probe hardening:** Dropped unknown-host traffic, blocked common vulnerability scanner paths, and enforced API/proxy security headers and strict CORS/WebSocket origin validation.
- **Container runtime & egress hardening:** Enforced `no-new-privileges`, dropped default Linux capabilities, container PID limits, host bind-mount restrictions, and outbound SSRF protection across webhooks, S3 destinations, and uptime monitors.
- **Two-tier server security consent:** Separated automatic baseline host hardening (`sysctl`, Fail2ban, log cleanup, security updates without auto-reboot) from consent-required firewall/SSH changes with bounded snooze-only reminders.
- **Dependency & base-image updates:** Updated container base images and networking libraries to remediate reported CVEs.

### Fixed
- Improved dashboard accessibility, WCAG contrast, form controls, and live-refresh stability across Phoenix Restore, Uptime Monitoring, and public status pages.

### Release Artifacts

- Published `deploxd` `v0.0.8` (`linux/amd64`, `linux/arm64`) to `https://get.deplox.cloud/releases/v0.0.8/`.
- Updated `install/install-deploxd.sh`, `install/VERSION`, and `install/SHA256SUMS`.
- See the [v0.0.8 release](https://github.com/fatiudeen/deplox-ext/releases/tag/v0.0.8) for verification checksums.

## v0.0.7 (2026-12-26)

- Published `deploxd` `v0.0.7` (`linux/amd64`, `linux/arm64`) to `https://get.deplox.cloud/releases/v0.0.7/`.
- Updated `install/install-deploxd.sh`, `install/VERSION`, and `install/SHA256SUMS`.
- See the [v0.0.7 release](https://github.com/fatiudeen/deplox-ext/releases/tag/v0.0.7) for verification checksums.

## v0.0.6 (2026-12-26)

- Published `deploxd` `v0.0.6` (`linux/amd64`, `linux/arm64`) to `https://get.deplox.cloud/releases/v0.0.6/`.
- Updated `install/install-deploxd.sh`, `install/VERSION`, and `install/SHA256SUMS`.
- See the [v0.0.6 release](https://github.com/fatiudeen/deplox-ext/releases/tag/v0.0.6) for verification checksums.

## v0.0.5 (2026-12-25)

- Published `deploxd` `v0.0.5` (`linux/amd64`, `linux/arm64`) to `https://get.deplox.cloud/releases/v0.0.5/`.
- Updated `install/install-deploxd.sh`, `install/VERSION`, and `install/SHA256SUMS`.
- See the [v0.0.5 release](https://github.com/fatiudeen/deplox-ext/releases/tag/v0.0.5) for verification checksums.

## v0.0.4 (2026-12-25)

- Published `deploxd` `v0.0.4` (`linux/amd64`, `linux/arm64`) to `https://get.deplox.cloud/releases/v0.0.4/`.
- Updated `install/install-deploxd.sh`, `install/VERSION`, and `install/SHA256SUMS`.
- See the [v0.0.4 release](https://github.com/fatiudeen/deplox-ext/releases/tag/v0.0.4) for verification checksums.

