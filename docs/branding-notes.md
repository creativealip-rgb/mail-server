# Local Demo Branding Notes

Current demo brand name:
- CircleMail Private

Brand assets:
- `/root/private-mail-starter/brand/logo.svg`
- `/root/private-mail-starter/brand/favicon.svg`

Current branding applied in SnappyMail:
- page title: `CircleMail Private Mail`
- loading text: `CircleMail untuk email private`
- favicon path: `/brand/favicon.svg`
- language default: `id`
- server signature: `CircleMail`

How branding is served:
- Caddy serves `/brand/*` from `/srv/brand`
- SnappyMail remains the main app behind the reverse proxy

Current best demo URLs:
- `http://127.0.0.1:8889` -> direct webmail access
- `https://localhost:8443` -> branded reverse-proxy path (local/self-signed cert)

If you want to rebrand later:
1. Replace the SVG files in `brand/`
2. Update `title` and `loading_description` in:
   - `snappymail/data/_data_/_default_/configs/application.ini`
3. Restart affected containers:
```bash
docker compose restart snappymail caddy
```
