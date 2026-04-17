# Local VPS Demo Guide

This stack is currently verified for local demo/testing on the VPS.

## Verified local endpoints
- Webmail: `http://127.0.0.1:8889`
- Stalwart admin: `http://127.0.0.1:8080`
- Caddy proxied webmail: `https://localhost:8443` (self-signed/local cert; use `curl -k` or trust the local CA)

## Current local demo accounts
- `alice` / `AliceLocal123!`
- `bob` / `BobLocal123!`

Primary mailbox addresses now use the public testing domain directly:
- `alice@nggawe.web.id`
- `bob@nggawe.web.id`

Important:
- For SnappyMail login, use the short username (`alice`, `bob`). The mailbox identity itself is now `@nggawe.web.id`.
- The configured default domain is `nggawe.web.id`, so the whole UI/login flow now matches the testing domain.
- This is still for demo/testing only, not production mail.

## Quick test
Manual:
1. Open `https://mail.nggawe.web.id`
2. Log in as `alice`
3. Send a message to `bob@nggawe.web.id`
4. Log in as `bob` and verify the message arrived

Automated:
```bash
cd /root/private-mail-starter
bash scripts/test-mail-flow.sh
```

## Notes about current local config
- SnappyMail talks to Stalwart over the Docker network hostname `stalwart`
- IMAP uses port `993` with TLS
- SMTP uses port `587` with STARTTLS and authentication
- `default_domain` is set to `nggawe.web.id`
- Demo aliases exist for `alice@nggawe.web.id` and `bob@nggawe.web.id`

## Not production-ready yet
Before public launch, still needed:
- real domain
- MX / SPF / DKIM / DMARC
- PTR / rDNS
- hardened TLS / reverse proxy setup
- rate limits / abuse prevention
- mailbox lifecycle automation
- backups + restore drills
