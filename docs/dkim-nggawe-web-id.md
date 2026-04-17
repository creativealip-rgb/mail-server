# DKIM records for nggawe.web.id

Current Stalwart signing behavior uses two selectors for `nggawe.web.id`:

- RSA selector: `202604r`
- Ed25519 selector: `202604e`

Add these DNS TXT records:

## RSA
- Name: `202604r._domainkey`
- Type: `TXT`
- Value: `v=DKIM1; k=rsa; p=MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAvADo7XJbwCo6Me2GAxoY9J1EydvP6MW6R4Vi7fcNiCg0Nol0kbG7ODVydU8+krwFaTJBDSMVNTZare41CDVZjuhEqcLZRLVQbRSXJZ4B6TycmOD3RPs/x74xRfNgvufiAjc/pAE63OOdHYRhWat6qNfb5R//LW/LTTuZ3ao5AuGXpkT31hvV9ttXz2O4MIesmBS3rZpiZqcMkOQiN2oUoAxPgSvq2lezYNeUvZv/vEEb8xoJCAhZloqur9Q4bL2oV6vhe26hXRotOsKXjRergo6MwQcwtWpNv/gpG7u8DDQHo5/4x7r6bRuliIsGuxT6lns8WiqqT/wSgwDZBr9+QwIDAQAB`

## Ed25519
- Name: `202604e._domainkey`
- Type: `TXT`
- Value: `v=DKIM1; k=ed25519; p=AD5UMdU9i6A0tzl06DdhpieO7+XM9ytdpReYeR3xEtU=`

Notes:
- Stalwart is currently dual-signing outbound mail with both selectors.
- Existing local-file DKIM override was removed to avoid extra config warning noise.
- After adding DNS, verify with:
  - `dig +short TXT 202604r._domainkey.nggawe.web.id`
  - `dig +short TXT 202604e._domainkey.nggawe.web.id`
