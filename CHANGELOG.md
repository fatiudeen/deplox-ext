# Changelog

Public release history for Deplox server agent (`deploxd`) releases. Stable releases are mirrored automatically alongside `install/install-deploxd.sh`, `install/VERSION`, and `install/SHA256SUMS`.

See [GitHub Releases](https://github.com/fatiudeen/deplox-ext/releases) for downloadable checksums and installer snapshots.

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

