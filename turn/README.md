# Oracle VM coturn (ICE server)

This folder provides a **coturn** setup for WebRTC ICE (STUN/TURN), intended for:
- `turn:TURN_DOMAIN:3478?transport=udp`
- `turns:TURN_DOMAIN:443?transport=tcp` (host 443 -> container 5349)

## What is what

- **Signaling server (`SIGNALING_WS_URL`)**: WebSocket endpoint for SDP/ICE candidate exchange (your app’s signaling server).
- **ICE server (this)**: TURN/STUN server used by WebRTC for NAT traversal.

They are different.

## Oracle Cloud networking (required)

Open these **ingress** ports in Oracle Cloud (Security List / NSG) AND on the VM firewall:

- **UDP 3478**: TURN over UDP
- **TCP 443**: turns (TURN over TLS)
- **UDP 49160-49200**: relay ports (matches `min-port`/`max-port` in `turnserver.conf`)

## DNS + TLS (Let’s Encrypt)

1. Create an **A record**:
   - `TURN_DOMAIN` -> your VM public IP
2. Ensure **TCP 80** is temporarily open for cert issuance (standalone).

On the VM:

```bash
cd oracle-vm/turn/scripts
sudo ./install_certbot.sh
sudo ./issue_cert.sh turn.example.com you@example.com
```

Optional auto-renew deploy hook:

```bash
sudo certbot renew --deploy-hook "$(pwd)/renew_hook.sh"
```

## Configure coturn

Edit `turnserver.conf` and replace placeholders:

- `TURN_DOMAIN`
- `PUBLIC_IP/PRIVATE_IP`
- `TURN_USER:TURN_PASS`

## Start coturn (Docker)

This compose uses `network_mode: host` (simplifies TURN).

```bash
cd oracle-vm/turn
docker compose up -d
docker compose logs -f
```

## Next.js config example (`ICE_SERVERS_JSON`)

Put this into your Next app `.env.local`:

```bash
ICE_SERVERS_JSON=[{"urls":["stun:turn.example.com:3478"]},{"urls":["turn:turn.example.com:3478?transport=udp"],"username":"TURN_USER","credential":"TURN_PASS"},{"urls":["turns:turn.example.com:443?transport=tcp"],"username":"TURN_USER","credential":"TURN_PASS"}]
```

Or use:

```bash
TURN_HOST=turn.example.com
TURN_USERNAME=TURN_USER
TURN_PASSWORD=TURN_PASS
```

## Notes / gotchas

- **Relay ports**: if you change `min-port`/`max-port`, update Oracle NSG + VM firewall.
- **turns on 443**: host 443 maps to coturn `tls-listening-port=5349`.
- For production security, consider **ephemeral TURN credentials** (HMAC-based) instead of static users.

