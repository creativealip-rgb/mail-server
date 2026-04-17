# Client-Ready Roadmap for Private Mail Platform

Goal:
Turn the current working MVP into a private webmail platform for ~500 users, with internal mail on the platform and external outbound mail sent through an SMTP relay.

## Current foundation already working
- Webmail UI is live
- Login works
- Inbox / compose / reply work
- Internal mail between users works
- User creation and password reset scripts exist
- Public webmail URL works

## Recommended target architecture
- Webmail/UI: SnappyMail
- Mail server / local mailboxes: Stalwart
- Reverse proxy / HTTPS: existing setup
- Internal email: local delivery inside Stalwart
- External outbound email: SMTP relay
- Admin controls: user create/reset/suspend + per-user limits

## Phase 1 — Make current MVP usable for client demo
1. Replace demo branding with client brand
2. Create final client demo accounts
3. Clean demo leftovers and old local.test artifacts
4. Add clearer admin/user onboarding notes
5. Confirm stable internal mail flow for same-domain users

Outcome:
A private branded mail website that works for internal messaging.

## Phase 2 — Add external send via SMTP relay
1. Choose relay provider
   - easiest options: SMTP2GO / Mailgun
2. Add relay route to Stalwart
3. Configure SPF for relay provider
4. Configure provider DKIM
5. Add DMARC (start with p=none)
6. Test outbound to Gmail / Outlook / Yahoo
7. Monitor bounces and complaints

Outcome:
Users can send mail outside the platform reliably.

## Phase 3 — Add controls so the platform does not get abused
1. Per-user daily send limits
2. Per-message recipient limits
3. Rate limits per minute/hour
4. Ability to suspend/disable users
5. Basic activity logging
6. Flag unusual sender behavior

Suggested starting policy for 500-user private network:
- 100 to 200 outbound emails per user per day
- 25 to 50 recipients per email
- stricter limits for new accounts

Outcome:
Much lower risk of spam complaints, account abuse, or relay suspension.

## Phase 4 — Admin operations
1. Simple admin workflow for:
   - create user
   - reset password
   - suspend user
   - restore user
2. Export / backup procedures
3. Delivery troubleshooting notes
4. Basic monitoring checklist

Outcome:
Platform can be operated without manual hacking every time.

## Phase 5 — Optional product polish
1. Better branding and landing/login text
2. User profile settings
3. Shared signature templates
4. Contact import/export
5. Mobile UX polish
6. Optional PWA feel

## Most important product decision
Do NOT rebuild from scratch.
Use the existing working stack and upgrade it in phases.

## Best implementation order
1. Finalize branding and demo accounts
2. Integrate SMTP relay
3. Add DNS records for relay
4. Add sending limits and abuse controls
5. Improve admin tools

## Practical model for the client
- Same-domain friend-to-friend email: handled internally on the platform
- External email to Gmail/Yahoo/etc: sent through SMTP relay
- Gmail is no longer the main sending engine

## Immediate next step
Chosen direction: SMTP relay first. Current selected provider for this project: Resend.
Wire outbound mail through Resend first, then add sending limits and admin controls.
