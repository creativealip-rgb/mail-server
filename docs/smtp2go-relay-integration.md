# SMTP2GO relay integration for the private mail platform

Goal:
Keep the existing private webmail platform, but send outbound external mail through SMTP2GO so the client no longer depends on Gmail sending limits.

## What this changes
- Internal mail between users on the same domain stays local inside Stalwart.
- External outbound mail is relayed through SMTP2GO.
- Users still use the same webmail UI.

## Why this fits the client case
The client's pain is:
- Gmail sending limits
- Gmail temporary suspensions
- desire for a private webmail platform for about 500 users

SMTP2GO solves the outbound bottleneck much faster than building a full self-delivering mail platform from scratch.

## SMTP settings commonly used for SMTP2GO
- Host: `mail.smtp2go.com`
- Port: `587`
- Security: `STARTTLS`
- Alternative ports often mentioned by SMTP2GO: `2525`, `8025`, `25`
- SSL ports: `465`, `8465`

For this project, the safest default is:
- Host: `mail.smtp2go.com`
- Port: `587`
- TLS implicit: `false`

## What the user needs to do in SMTP2GO
1. Create an SMTP2GO account
2. Add and verify sending domain: `nggawe.web.id`
3. Get SMTP username and password from the SMTP2GO dashboard
4. Add the DNS records SMTP2GO gives for sender verification / DKIM

## What needs to be added in Cloudflare
There are two groups of DNS records:

### A. Records for the private mail platform itself
Keep / add:
- `mail.nggawe.web.id` -> `168.144.37.19` (A, DNS only)
- plus any local MX/SPF/DMARC records needed if you want full inbound mail on your server

### B. Records required by SMTP2GO
SMTP2GO will usually provide records for:
- SPF authorization
- DKIM signing
- sometimes a return-path / bounce domain setup

Important:
Use the exact values from the SMTP2GO dashboard. Do not guess these.

## Stalwart config blocks to add
Use the example file:
- `stalwart/config/smtp-relay-smtp2go.example.toml`

The key idea is:
- set `queue.strategy.route` to `relay-out`
- define `queue.route."relay-out"` as a relay pointing to SMTP2GO

## Recommended rollout sequence
1. Open SMTP2GO account
2. Verify `nggawe.web.id` in SMTP2GO
3. Add SMTP2GO DNS records in Cloudflare
4. Put SMTP credentials into local config
5. Merge relay config into active Stalwart config
6. Restart Stalwart
7. Test send from webmail to:
   - Gmail
   - Outlook
   - Yahoo
8. Check SMTP2GO activity logs for delivery / bounce / spam issues

## Important deliverability note
Using SMTP2GO reduces the chance of spam and sending-limit trouble, but does NOT guarantee inbox placement.

Deliverability still depends on:
- verified domain
- SPF
- DKIM
- DMARC
- content quality
- complaint rate
- sender reputation

## Best operating model for this client
- Same-domain friend-to-friend email: local platform delivery
- External email to Gmail and others: SMTP2GO relay
- Per-user sending limits should still be enforced to reduce abuse risk

## Suggested initial platform policy
For a private network of around 500 users:
- 100 to 200 outbound emails per user per day
- 25 to 50 recipients per email
- tighter limits for new accounts
- ability to suspend users quickly

## What is still needed after relay is live
- per-user rate limits in the platform
- admin abuse controls
- cleaner branding / client-facing polish
- delivery monitoring workflow
