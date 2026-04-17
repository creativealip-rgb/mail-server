Private Email Platform Maintenance Package (±500 users)

1. Tujuan
Menjaga platform email private tetap stabil, aman, dan bisa dipakai harian tanpa client harus ngurus sisi teknis server/mail delivery sendiri.

2. Ruang lingkup maintenance
- Monitoring kesehatan VPS
- Monitoring status container/service mail
- Monitoring delivery email outbound
- Monitoring kapasitas disk mailbox
- Backup rutin
- Update keamanan sistem
- Bantuan incident handling
- Kontrol abuse dasar

3. Paket maintenance

A. Paket Minimum
Cocok untuk:
- client yang baru mulai
- volume email masih rendah
- kebutuhan support masih dasar

Isi layanan:
- Monitor server up/down
- Monitor disk usage dasar
- Cek service mail utama (Stalwart, webmail, reverse proxy)
- Backup harian otomatis
- Update keamanan bulanan
- Troubleshooting jika service mati atau email gagal kirim

SLA operasional yang disarankan:
- Pengecekan rutin 1x per hari
- Response issue normal: maksimal 1x24 jam
- Issue kritis (service down): secepatnya di jam kerja / best effort

B. Paket Normal
Cocok untuk:
- client yang benar-benar pakai platform
- user sekitar 500
- email internal dan external mulai aktif

Isi layanan:
- Semua isi Paket Minimum
- Monitor queue/delivery outbound
- Monitor bounce/error dari relay
- Review kapasitas mailbox mingguan
- Review log abuse/login gagal
- Reset password admin-side jika dibutuhkan
- Suspend/unsuspend user jika ada penyalahgunaan
- Monthly health report singkat
- Assist restore dari backup jika ada insiden

SLA operasional yang disarankan:
- Monitoring rutin harian
- Review mingguan
- Response issue normal: maksimal 12 jam
- Issue kritis: 2–6 jam best effort

C. Paket Advanced
Cocok untuk:
- client yang mau layanan lebih terkelola
- traffic aktif dan reputasi email harus dijaga
- butuh kontrol lebih ketat

Isi layanan:
- Semua isi Paket Normal
- Alert real-time ke Telegram/email admin
- Monitoring deliverability lebih detail
- Review policy limit kirim per user
- Audit keamanan ringan bulanan
- Capacity planning bulanan
- Log incident + rekomendasi perbaikan
- Koordinasi lebih aktif saat ada reputasi/spam issue

SLA operasional yang disarankan:
- Monitoring aktif + alert otomatis
- Response issue normal: 4–8 jam
- Issue kritis: best effort prioritas tinggi

4. Checklist monitoring yang dijalankan

Harian:
- VPS online
- CPU/RAM normal
- Disk tidak penuh
- Container berjalan normal
- Webmail bisa diakses
- SMTP/IMAP/service utama aktif
- Outbound relay aktif
- Tidak ada queue email yang nyangkut besar

Mingguan:
- Growth mailbox/storage
- Review bounce/reject/delivery error
- Review akun bermasalah atau login aneh
- Review abuse risk
- Review hasil backup

Bulanan:
- Update OS/security patches
- Update container/app bila aman
- Review kapasitas server
- Review limit policy per user
- Review kebutuhan upgrade resource

5. Backup policy yang disarankan
- Backup harian otomatis
- Simpan backup harian 7 hari
- Simpan backup mingguan 4 minggu
- Simpan backup bulanan 3–6 bulan
- Minimal 1 salinan offsite

Data yang dibackup:
- mailbox/data store
- config service
- akun/user data
- script operasional penting

6. Abuse control policy yang disarankan
Untuk private platform 500 user:
- limit awal 100 email outbound per user per hari
- limit 25–50 recipient per email
- akun baru dibatasi lebih ketat
- user bermasalah bisa disuspend cepat
- review manual jika ada complaint/pola aneh

7. Pembagian tanggung jawab yang disarankan
Pihak teknis:
- server
- mail delivery
- backup
- update
- incident teknis
- monitoring sistem

Pihak client/admin:
- permintaan pembuatan user
- permintaan reset password
- approval user internal
- kebijakan penggunaan akun
- laporan jika ada akun disalahgunakan

8. Rekomendasi paket untuk client ini
Untuk private mail platform sekitar 500 user, paket paling cocok adalah Paket Normal.

Alasan:
- user sudah cukup banyak
- butuh backup + monitoring delivery
- butuh kontrol abuse dasar
- tetap efisien tanpa overkill

9. Kalimat penawaran singkat ke client
Kami menyarankan maintenance bulanan level normal untuk platform email private ini. Layanan mencakup monitoring server dan layanan email, backup otomatis, update keamanan, pengecekan error pengiriman, serta bantuan penanganan akun bermasalah. Dengan skema ini, platform tetap stabil dipakai harian tanpa client harus menangani sisi teknis infrastruktur secara langsung.
