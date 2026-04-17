# Progress Report — Private Mail Starter

Tanggal: 2026-04-12
Project: /root/private-mail-starter
Domain utama: nggawe.web.id
Host mail/webmail: mail.nggawe.web.id

## Status umum
Stack private mail sudah jalan end-to-end dan usable.

Yang sudah beres:
- Internal mail domain -> domain berjalan
- Inbound external -> domain berjalan
- Outbound domain -> external (via Resend relay) berjalan
- Webmail bisa diakses dan login normal
- TLS valid untuk mail services
- SPF, DKIM, DMARC sudah aktif dan tervalidasi
- Gmail menunjukkan SPF PASS, DKIM PASS, DMARC PASS

## Infrastruktur dan routing
- Stalwart dipakai sebagai mail server utama
- Outbound external tetap via Resend SMTP relay
- Routing lokal vs external sudah dibetulkan
  - recipient local domain => local delivery
  - recipient external => relay-out
- Config path Stalwart sudah dirapikan agar source of truth jelas:
  - host config: ./stalwart/config/config.toml
  - mounted live: /opt/stalwart/etc/config.toml

## DNS / auth domain
DNS penting domain nggawe.web.id sudah beres:
- A root -> 168.144.37.19
- A mail -> 168.144.37.19
- MX -> mail.nggawe.web.id
- SPF aktif
- DMARC aktif
- DKIM aktif dengan selector:
  - 202604r
  - 202604e

Verifikasi final ke Gmail:
- SPF: PASS
- DKIM: PASS
- DMARC: PASS

## Webmail / SnappyMail
- Branding dasar sudah diubah ke CircleMail
- Login page sudah lebih proper/premium dibanding default
- Inbox layout sempat rusak karena custom CSS salah asumsi struktur DOM live
- Root cause ditemukan:
  - struktur .messageListItem live berbeda dari asumsi CSS
  - SnappyMail meng-inline theme ke cache HTML di:
    /var/lib/snappymail/_data_/_default_/cache/
  - akibatnya edit CSS tidak langsung tampil kalau cache belum dibersihkan

### Fix UI yang sudah dilakukan
- CSS inbox row dibetulkan agar tidak collapse/vertikal
- Sender, subject, dan time sekarang tampil lebih normal/horizontal
- Size disembunyikan di inbox list agar lebih lega
- Cache theme SnappyMail dibersihkan
- Container SnappyMail direstart

### Threading / conversation
Masalah user: balasan email masih muncul sebagai item terpisah dan terlihat numpuk.
Akar masalah ditemukan di config SnappyMail:
- sebelumnya: mail_use_threads = Off
- sekarang: mail_use_threads = On

File yang diubah:
- /root/private-mail-starter/snappymail/data/_data_/_default_/configs/application.ini

Catatan penting:
- Conversation/thread tidak hanya ditentukan dari subject
- Agar tergabung sebagai satu thread, email harus reply dengan header email yang benar (In-Reply-To / References), bukan sekadar subject sama
- Perlu test ulang end-to-end dengan skenario reply asli dari UI untuk memastikan threading benar-benar terasa sesuai ekspektasi user

## File penting yang sudah disentuh
- /root/private-mail-starter/docker-compose.yml
- /root/private-mail-starter/stalwart/config/config.toml
- /root/private-mail-starter/stalwart/certs/mail.nggawe.web.id.fullchain.pem
- /root/private-mail-starter/stalwart/certs/mail.nggawe.web.id.privkey.pem
- /root/private-mail-starter/snappymail/data/_data_/_default_/configs/application.ini
- /root/private-mail-starter/snappymail/themes/circlemail/styles.css
- /root/private-mail-starter/docs/dkim-nggawe-web-id.md
- /root/private-mail-starter/docs/branding-notes.md

## Skill/prosedur yang disimpan
Dibuat skill baru untuk jebakan cache theme SnappyMail:
- snappymail-custom-theme-cache-fix

Inti skill:
- edit theme file
- clear /var/lib/snappymail/_data_/_default_/cache/*
- restart container bila perlu
- verify inline #app-theme-style di browser

## Next step yang disarankan saat balik ke project ini
1. Test threading/conversation end-to-end
   - kirim email
   - balas via tombol Reply
   - balas lagi dari lawan bicara
   - cek apakah tetap satu conversation

2. Kalau masih pecah:
   - inspeksi header email reply (In-Reply-To, References, Message-ID)
   - cek apakah SnappyMail hanya UI-threading atau butuh dukungan header/IMAP tertentu

3. Setelah threading fix, polish UI lagi:
   - subject + snippet lebih Gmail-like
   - hover/selected/unread state
   - toolbar dan reading pane refinement

4. Opsional bisnis:
   - buat paket maintenance / support untuk client
   - definisikan batas user, support scope, dan fair usage

## Catatan komunikasi/client
- Biaya maintenance yang terlalu murah berisiko kalau user banyak
- Saran pricing maintenance:
  - mulai jangan di bawah Rp1 juta/bulan kalau user sudah lumayan
  - lebih aman pakai tier berdasarkan jumlah user dan scope support
