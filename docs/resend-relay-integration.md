# Resend relay integration for the private mail platform

Goal:
Keep the existing private webmail platform, but send outbound external mail through Resend so the client no longer depends on Gmail sending limits.

## What this changes
- Internal mail between users on the same domain stays local inside Stalwart.
- External outbound mail is relayed through Resend.
- Users still use the same webmail UI.

## Why this fits the client case
The client's pain is:
- Gmail sending limits
- Gmail temporary suspensions
- desire for a private webmail platform for about 500 users

Resend solves the outbound bottleneck much faster than building a full self-delivering mail platform from scratch.

## Resend SMTP settings from docs
- Host: `smtp.resend.com`
- Username: `resend`
- Password: your Resend API key
- STARTTLS ports: `25`, `587`, `2587`
- SMTPS ports: `465`, `2465`

Recommended default for this project:
- Host: `smtp.resend.com`
- Port: `2587`
- TLS implicit: `false`
- Username: `resend`
- Password: Resend API key

VPS note:
- outbound connections to `smtp.resend.com:587` and `:465` timed out from this server
- `smtp.resend.com:2587` and `:2465` worked
- use `2587` as the default on this host

## What the user needs to do in Resend
1. Create a Resend account
2. Create an API key
3. Verify sending domain: `nggawe.web.id`
4. Add the DNS records Resend gives for domain verification / DKIM

## What needs to be added in Cloudflare
There are two groups of DNS records:

### A. Records for the private mail platform itself
Keep / add:
- `mail.nggawe.web.id` -> `168.144.37.19` (A, DNS only)
- plus any local MX/SPF/DMARC records needed if you want full inbound mail on your server

### B. Records required by Resend
Resend will usually provide records for:
- domain verification
- DKIM signing
- sometimes SPF or return-path related config depending on setup

Important:
Use the exact values from the Resend dashboard. Do not guess these.

## Stalwart config blocks to add
Use the example file:
- `stalwart/config/smtp-relay-resend.example.toml`

The key idea is:
- set `queue.strategy.route` to `relay-out`
- define `queue.route."relay-out"` as a relay pointing to Resend

## Recommended rollout sequence
1. Open Resend account
2. Verify `nggawe.web.id` in Resend
3. Add Resend DNS records in Cloudflare
4. Put Resend API key into local config
5. Merge relay config into active Stalwart config
6. Restart Stalwart
7. Test SMTP auth from the VPS (2587 is the working port on this host)
8. Test send from webmail to:
   - Gmail
   - Outlook
   - Yahoo
9. Check Resend logs for delivery / bounce issues

## Important deliverability note
Using Resend reduces the chance of spam and sending-limit trouble, but does NOT guarantee inbox placement.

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
- External email to Gmail and others: Resend relay
- Per-user sending limits should still be enforced to reduce abuse risk

## Suggested initial platform policy
For a private network of around 500 users:
- 100 to 200 outbound emails per user per day
- 25 to 50 recipients per email
- tighter limits for new accounts
- ability to suspend users quickly
