# Private Mail Starter Kit

Starter kit for a private branded email platform MVP.

Recommended stack:
- Stalwart Mail Server
- SnappyMail
- Caddy
- Docker Compose

## Folder layout
- `docker-compose.yml` -> main services
- `.env.example` -> environment template
- `caddy/Caddyfile` -> reverse proxy config
- `docs/dns-checklist.md` -> DNS + deliverability checklist
- `scripts/` -> admin/backup helper scripts
- `stalwart/` -> mail server data/config mounts
- `snappymail/` -> webmail data mount
- `backups/` -> backup output

## Quick start
1. Copy env template
```bash
cp .env.example .env
```
2. Edit `.env`
3. Review `docs/dns-checklist.md`
4. Start stack
```bash
docker compose up -d
```
5. Check logs
```bash
docker compose ps
docker compose logs --tail=100 stalwart
docker compose logs --tail=100 snappymail
docker compose logs --tail=100 caddy
```

## Notes
- This is a starter skeleton, not a full production-ready mail configuration.
- Stalwart admin/bootstrap setup still needs to be completed with real domain, auth, DKIM, mailbox, and policy config.
- Lock down exposed admin ports before production launch.
- Test deliverability before onboarding real users.

## Current local demo status
A local VPS demo is already verified and usable for internal mail testing.

Endpoints:
- Webmail: `http://127.0.0.1:8889`
- Stalwart admin: `http://127.0.0.1:8080`
- Caddy HTTPS test endpoint: `https://localhost:8443`

Helpful files:
- `docs/local-demo.md` -> local demo instructions and current demo credentials
- `docs/branding-notes.md` -> current local branding setup and asset locations
- `scripts/test-mail-flow.sh` -> automated SMTP + IMAP roundtrip test
- `scripts/healthcheck.sh` -> quick service/endpoint health checks + storage permission repair
- `scripts/create-user.sh` -> create a new Stalwart mailbox + SnappyMail identity/storage
- `scripts/reset-password.sh` -> reset a mailbox password through Stalwart API and verify login
- `scripts/fix-snappymail-storage-perms.sh` -> normalize SnappyMail storage ownership/permissions
- `scripts/render-smtp2go-relay-config.sh` -> render a Stalwart relay config block from `.env` values (works for Resend/custom relay too)
