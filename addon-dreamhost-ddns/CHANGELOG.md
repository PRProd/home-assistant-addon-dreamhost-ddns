# 2.0.0

- Migrate to the DreamHost v1 REST API. **A new API key with DNS read and write permissions is required.**
- Create and update DNS records using native API operations and confirm task completion.
- Add automatic DNS zone discovery and optional authoritative DNS verification.
- Preserve existing DNS records when WAN IP detection fails and protect against unresolved API updates.
- Update HTTP, TLS and DNS dependencies.
- Update the Home Assistant base image configuration and retain amd64 and aarch64 support. ARMv7 remains available as a standalone binary.

Live IPv4 updates have been validated. Live AAAA mutations have not yet been validated.
