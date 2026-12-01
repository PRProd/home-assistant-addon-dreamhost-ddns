# DreamHost DDNS Add-on for Home Assistant

![Home Assistant Add-on](https://img.shields.io/badge/Home%20Assistant-Addon-blue)
![DNS](https://img.shields.io/badge/DNS-Dynamic%20DNS-orange)
![DreamHost](https://img.shields.io/badge/Provider-DreamHost-lightgrey)
[![License: GPL v3](https://img.shields.io/badge/License-GPL%20v3-blue.svg)](https://www.gnu.org/licenses/gpl-3.0)

A lightweight Home Assistant add-on that keeps a DreamHost **DNS A** and **DNS AAAA** record updated with your current WAN IP.

Perfect for:
- Remote access to Home Assistant
- Dynamic IP home internet users
- Self-hosted services with changing IPs
- Anyone who uses DreamHost for DNS hosting

---

## Features

- Automatically updates DreamHost A and AAAA records when your IP changes  
- Safe updates using DreamHost's native DNS record update operation  
- Automatic DNS zone discovery  
- Optional authoritative DNS verification  
- Choose update interval and IP address family from within the add-on UI  
- Logging with adjustable verbosity  
- Designed specifically for Home Assistant environments  
- Works standalone or within Home Assistant

---

## Upgrading to Version 2.0.0

Version 2.0.0 uses the new DreamHost v1 REST API. **Legacy API keys no longer work.**

1. Create a new [DreamHost API key](https://panel.dreamhost.com/?tree=api.dashboard) with `dns:read` and `dns:write` permissions.
2. Replace the `api_key` in your add-on configuration with the new key.
3. Save your configuration and start or restart the add-on.

Your existing DNS hostname, update interval, IP mode and log level settings can be retained. Version 2.0.0 supports amd64 and aarch64 Home Assistant systems. ARMv7 is still available as a [standalone binary](https://github.com/PRProd/dreamhost-ddns/tree/main/binaries/linux-rpi-armv7).

---

## Installation

1. In Home Assistant, go to **Settings → Apps → Install App**  
2. Click the ⋮ menu → **Repositories**  
3. Add this URL: https://github.com/PRProd/home-assistant-addon-dreamhost-ddns
4. Click **Add**  
5. Install **DreamHost DDNS**  
6. Configure and start the add-on  

> Make sure you are on a Supervisor-managed system that supports add-ons.

---

## Configuration

### Required Values

| Setting       | Description                                     | Type     |
|---------------|-------------------------------------------------|----------|
| `api_key`     | Your [DreamHost v1 API key](https://panel.dreamhost.com/?tree=api.dashboard) (with DNS read and write permissions) | password |
| `dns_record`  | DNS hostname to update (e.g., `ha.example.com`) | string   |

### Optional Values

| Setting       | Description                                              | Type  | Default |
|---------------|----------------------------------------------------------|-------|---------|
| `interval`    | Seconds between completed checks and the next check (173–8675309) | int | 300 |
| `ip_mode`     | Address family to update (both, ipv4, ipv6)              | enum  | both    |
| `log_level`   | Log verbosity (trace, debug, info, warn, error)         | enum  | info    |
| `verify_dns`  | Verify authoritative DNS publication after API confirmation | bool | false |
| `dns_zone`    | Explicit DreamHost DNS zone; normally leave unset for automatic discovery | string | unset |

`dns_zone` is an advanced option available under **Show unused optional configuration options**. For example, `ha.example.com` normally belongs to the `example.com` zone.

### Example

```yaml
api_key: "YOUR_DREAMHOST_V1_API_KEY"
dns_record: "ha.example.com"
interval: 300
ip_mode: both
log_level: info
verify_dns: false
```

### How It Works
1. Detects your current public WAN IP using multiple online services
2. Fetches the current DNS record from DreamHost
3. If the record is missing or the IP has changed:
   - Checks the public DNS delegation
   - Creates the missing record or updates the existing record using the DreamHost API
   - Waits for the API task to complete and confirms the result with a fresh API read
4. If `verify_dns` is enabled, also checks authoritative DNS publication, including when the record is already up to date

Existing records are preserved if WAN IP detection fails. By default, unchanged records do not require authoritative DNS checks. Public DNS may take additional time to reflect a confirmed API update. Optional verification checks all discovered authoritative nameservers twice consecutively, but does not guarantee global DNS convergence.

---

## Logs

Logs are accessible from the add-on UI. Use the ``log_level`` setting to control verbosity:

| Level | Output Shows                |
|-------|-----------------------------|
| error | Only errors                 |
| warn  | Errors + warnings           |
| info  | Normal operations (default) |
| debug | Detailed debug info         |
| trace | Most verbose, very detailed |

---

## Start, Stop & Restart
 - Click Start to begin periodic updates
 - Use Stop to halt updates
 - Restart applies any updated configuration

The add-on waits for each update to finish before starting the configured interval. Updates do not overlap within the add-on.

---

## Tips & Best Practices
 - Ensure your [DreamHost API key](https://panel.dreamhost.com/?tree=api.dashboard) has DNS read and write permissions
 - For frequent IP changes, lower interval values (e.g., 173s) may help
 - Choose `ipv4` if you only want to update your A record, or `ipv6` if you only want to update your AAAA record
 - Leave `verify_dns` disabled for routine updates unless you specifically need to check authoritative DNS publication
 - Use only one updater per hostname and address family
 - Test your configuration with the add-on logs before leaving it running

---

## Common Issues
If Home Assistant reports "_failed to start_", or the logs report an update failure, check:
 - [API key](https://panel.dreamhost.com/?tree=api.dashboard) and record are correct
 - Network connectivity
 - Firewall or proxy is not blocking outgoing HTTPS or direct DNS requests (UDP/TCP port 53)

### Recovering an Unresolved Mutation

If an API update cannot be confirmed, the add-on retains a `.pending` file under `/data/dreamhost-ddns` to prevent another live update for that hostname and address family. Stop the add-on and disable its watchdog before investigating. Do not delete the marker until the previous API operation has been conclusively reconciled.

See [Recovering an Unresolved Mutation](https://github.com/PRProd/dreamhost-ddns#recovering-an-unresolved-mutation) for instructions. A public DNS verification timeout after API confirmation does not leave a pending marker.

---

## Related Projects

[dreamhost-ddns Rust CLI](https://github.com/PRProd/dreamhost-ddns) - the standalone binary used by this add-on

---

## Feedback & Support
 - Open an Issue on GitHub
 - Star the repository ⭐ to show support
 - Share feedback in the Home Assistant community forum

Please do not include API keys in issue reports. Live IPv4 updates have been validated; live AAAA mutations have not yet been validated.
