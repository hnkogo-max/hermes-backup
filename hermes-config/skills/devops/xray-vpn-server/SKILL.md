---
title: Xray VLESS VPN Server Setup
name: xray-vpn-server
description: Deploy Xray-core with VLESS + Reality protocol for secure VPN access (v2box, Nekoray, V2RayNG clients)
trigger: ["vpn server", "xray", "vless", "reality", "v2box config", "setup vpn"]
---

# Xray VLESS VPN Server Setup

## Prerequisites
- Ubuntu/Debian server with root access
- Public IP address
- Port 443 available

## Installation Steps

### 1. Install Xray-Core
```bash
bash -c "$(curl -L https://github.com/XTLS/Xray-install/raw/main/install-release.sh)" @ install
```

### 2. Generate Credentials
```bash
# Generate UUID for client authentication
/usr/local/bin/xray uuid

# Generate X25519 keypair for Reality protocol
/usr/local/bin/xray x25519
```

Save the outputs:
- UUID → client `id`
- PrivateKey → server `realitySettings.privateKey`
- PublicKey (Password) → client `pbk` parameter

### 3. Create Server Configuration

Edit `/usr/local/etc/xray/config.json`:

```json
{
  "log": {
    "access": "/var/log/xray/access.log",
    "error": "/var/log/xray/error.log",
    "loglevel": "warning"
  },
  "inbounds": [
    {
      "port": 443,
      "protocol": "vless",
      "settings": {
        "clients": [
          {
            "id": "YOUR_UUID_HERE",
            "flow": "xtls-rprx-vision"
          }
        ],
        "decryption": "none"
      },
      "streamSettings": {
        "network": "tcp",
        "security": "reality",
        "realitySettings": {
          "show": false,
          "dest": "www.cloudflare.com:443",
          "xver": 0,
          "serverNames": [
            "www.cloudflare.com",
            "cloudflare.com"
          ],
          "privateKey": "YOUR_PRIVATE_KEY_HERE",
          "shortIds": ["", "01"]
        }
      },
      "sniffing": {
        "enabled": true,
        "destOverride": ["http", "tls", "quic"]
      }
    }
  ],
  "outbounds": [
    {
      "protocol": "freedom",
      "tag": "direct"
    }
  ]
}
```

### 4. Validate and Start
```bash
# Test configuration
/usr/local/bin/xray run -config /usr/local/etc/xray/config.json -test

# Start and enable service
systemctl restart xray
systemctl enable xray
systemctl status xray --no-pager
```

## Client Configuration (v2box)

**Connection URL format (with flow — for clients that support it):**
```
vless://UUID@SERVER_IP:443?security=reality&sni=www.cloudflare.com&fp=chrome&pbk=PUBLIC_KEY&sid=SHORT_ID&flow=xtls-rprx-vision&type=tcp#vpn-label
```

**Connection URL format (NO flow — for V2Box, Hiddify, and other clients that don't send flow):**
```
vless://UUID@SERVER_IP:443?encryption=none&security=reality&sni=www.cloudflare.com&fp=chrome&pbk=PUBLIC_KEY&type=tcp
```

**Parameters:**
- `security=reality` - Enables Reality protocol
- `sni` - Server Name Indication (must match server config)
- `fp=chrome` - Browser fingerprint
- `pbk` - Public key from x25519 generation
- `sid` - Short ID from server config
- `flow=xtls-rprx-vision` - Required for Reality

## Security Considerations

1. **Reality Protocol**: Uses real TLS handshake with a "decoy" destination (e.g., cloudflare.com) making traffic indistinguishable from regular HTTPS
2. **Firewall**: Ensure port 443 is open
3. **Short IDs**: Multiple short IDs provide flexibility
4. **Server Names**: Use widely-accessible domains as decoys

## Troubleshooting

- **Connection refused** — Check firewall/ufw: `ufw allow 443/tcp`
- **Config error** — Test with: `xray run -config /usr/local/etc/xray/config.json -test`
- **Service fails** — Check logs: `journalctl -u xray -n 50`
- **High latency** — Try different `dest` in realitySettings
- **V2Box "client flow is empty" rejection** — V2Box Android does NOT send the `flow` parameter. Remove `flow` from server client entry AND client URI. VLESS+Reality works without flow.
- **NekoRay 4.0.1 on Windows** — sing-box bug: `unknown version: 72` when testing VLESS+Reality. Won't connect. **Don't recommend NekoRay for Windows.**
- **Hiddify v4.1.1 on Windows** — works correctly with VLESS+Reality. Has Russian UI. Import URL directly. **This is the recommended Windows client.**

## Windows Client Recommendations

| Client | Status | Notes |
|--------|--------|-------|
| Hiddify v4.1.1 | ✅ Works | Russian UI, import URL, latest sing-box |
| NekoRay 4.0.1 | ❌ Broken | sing-box bug: `unknown version: 72` with Reality |
| v2rayN | ⚠️ English only | Works but no Russian, complex UI |

**Windows import URL (no flow):**
```
vless://UUID@SERVER_IP:443?encryption=none&security=reality&sni=www.cloudflare.com&fp=chrome&pbk=PUBLIC_KEY&type=tcp
```

## References
- `references/xray-config-template.json` - Full working configuration template
- Xray-core: https://github.com/XTLS/Xray-core
- VLESS protocol: https://github.com/XTLS/Xray-docs-next
