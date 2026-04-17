# DNS Checklist for Private Mail

Replace example.com and IP values with real production values.

## Required records

A      mail.example.com   -> SERVER_IP
A      smtp.example.com   -> SERVER_IP
A      imap.example.com   -> SERVER_IP
MX     example.com        -> mail.example.com (priority 10)
TXT    example.com        -> v=spf1 mx a ip4:SERVER_IP -all
TXT    _dmarc.example.com -> v=DMARC1; p=quarantine; rua=mailto:dmarc@example.com
TXT    <selector>._domainkey.example.com -> DKIM public key from mail server

## Provider-side requirement
- PTR / rDNS for SERVER_IP must resolve to mail.example.com

## Verification commands

```bash
dig MX example.com +short
dig TXT example.com +short
dig TXT _dmarc.example.com +short
dig -x SERVER_IP +short
```

## Deliverability checklist
- PTR/rDNS set correctly
- SPF valid
- DKIM enabled and signing
- DMARC present
- TLS certificate valid
- test send to Gmail / Outlook / Yahoo
