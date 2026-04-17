# Resend DNS records for nggawe.web.id

Generated from the Resend API on 2026-04-12.
Domain ID: `5275ba74-7dbf-45e9-8fc5-ee5c34b7b326`
Current status: `not_started`

Add these exact records in Cloudflare for `nggawe.web.id`:

## 1) DKIM
- Type: `TXT`
- Name: `resend._domainkey`
- Content: `p=MIGfMA0GCSqGSIb3DQEBAQUAA4GNADCBiQKBgQDLVIb80bpaUG8YZCiFlHtrVA9ZQ74cMqoZ/nYCl4SpEQ1a2VSQ3qopAcQIIL/wX2L7kategi9RgnrC6HgBS0JPjEjwXkoTyDXynctDoVgFXXyx9kE184v+3cLVZmVgqX/u+VQUJGUYHDftZH56LiPoqJJNhxS3949Elc3MhNp31wIDAQAB`
- TTL: `Auto`

## 2) Return-path / feedback MX
- Type: `MX`
- Name: `send`
- Mail server: `feedback-smtp.us-east-1.amazonses.com`
- Priority: `10`
- TTL: `Auto`

## 3) SPF for the send subdomain
- Type: `TXT`
- Name: `send`
- Content: `v=spf1 include:amazonses.com ~all`
- TTL: `Auto`

## Notes
- These records are for Resend outbound sending only.
- Keep the existing `mail.nggawe.web.id -> 168.144.37.19` A record for the private webmail UI.
- After DNS propagation, re-check the Resend domain status until it becomes `verified`.
- On this VPS, SMTP relay to Resend worked on port `2587` and timed out on `587`/`465`, so Stalwart is configured to use `smtp.resend.com:2587`.
