# External Mail Enablement for nggawe.web.id

Current target:
- Mail hostname: `mail.nggawe.web.id`
- Public IP: `168.144.37.19`
- Mail domain: `nggawe.web.id`

## Current live status
Working now:
- Webmail UI: `https://mail.nggawe.web.id`
- Local/internal send-receive between demo users
- SMTP listeners answer on ports 25 / 587 / 465
- IMAP listeners answer on ports 143 / 993

Missing / blocking external delivery right now:
1. No MX record for `nggawe.web.id`
2. No SPF record
3. No DMARC record
4. No DKIM record/config published
5. SMTP TLS on port 465 is still self-signed (`rcgen self signed cert`)
6. PTR/rDNS for `168.144.37.19` is still `ubuntu-s-2vcpu-8gb-160gb-intel-sgp1-01`, not `mail.nggawe.web.id`
7. Outbound connection test from this VPS to Gmail MX on TCP/25 failed with `Network is unreachable`

Because of point 7, external outbound delivery will not work reliably until the VPS/provider allows outbound port 25 or you use an SMTP relay/smarthost.

## DNS records to add in Cloudflare
Add these first:

1. Host A records
- Type: A
- Name: mail
- Content: 168.144.37.19
- Proxy: DNS only

- Type: A
- Name: smtp
- Content: 168.144.37.19
- Proxy: DNS only

- Type: A
- Name: imap
- Content: 168.144.37.19
- Proxy: DNS only

2. MX record
- Type: MX
- Name: @
- Mail server: mail.nggawe.web.id
- Priority: 10

3. SPF record
- Type: TXT
- Name: @
- Content: v=spf1 mx a:mail.nggawe.web.id ip4:168.144.37.19 -all

4. DMARC record
- Type: TXT
- Name: _dmarc
- Content: v=DMARC1; p=none; rua=mailto:postmaster@nggawe.web.id; adkim=s; aspf=s

## Required provider-side action
Set PTR / reverse DNS for:
- IP: `168.144.37.19`
- PTR target: `mail.nggawe.web.id`

Without correct PTR/rDNS, Gmail/Outlook will distrust or reject mail more often.

## Server-side work still needed
1. Install a trusted certificate into Stalwart for SMTP/IMAP
   - current SMTP/IMAP cert is self-signed
   - target cert hostname should include `mail.nggawe.web.id`

2. Enable DKIM signing in Stalwart
   - publish DKIM TXT after key generation
   - recommended selector: `rsa`
   - resulting DNS name usually: `rsa._domainkey.nggawe.web.id`

3. Confirm outbound TCP/25 policy
   - if provider blocks outbound 25, choose one:
     - ask provider to open outbound 25
     - move to VPS/provider that allows outbound 25
     - use SMTP relay/smarthost for outbound mail

## Recommended fastest path
If you want the fastest path to working outbound mail:
1. Add DNS records above
2. Ask VPS provider to set PTR -> `mail.nggawe.web.id`
3. Ask provider whether outbound port 25 is blocked
4. If blocked, decide whether to:
   - use external SMTP relay, or
   - move to mail-friendly VPS
5. After that, enable DKIM + trusted SMTP cert in Stalwart
6. Send test mail to Gmail and Outlook

## Verification commands
Run after DNS is added:
```bash
dig +short A mail.nggawe.web.id
dig +short MX nggawe.web.id
dig +short TXT nggawe.web.id
dig +short TXT _dmarc.nggawe.web.id
dig -x 168.144.37.19 +short
```

## What was verified during this session
- `mail.nggawe.web.id` resolves to `168.144.37.19`
- `nggawe.web.id` currently has no MX/TXT mail records
- SMTP banner advertises `mail.nggawe.web.id`
- Port 465 currently presents self-signed cert
- Outbound socket test to `gmail-smtp-in.l.google.com:25` failed
