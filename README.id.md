<p align="center"><img src=".github/assets/banner.png" alt="Bitstream: panel streaming OTT" width="100%"></p>

# Bitstream

[English](README.md) | [Português](README.pt-BR.md) | [Español](README.es.md) | [Русский](README.ru.md) | [简体中文](README.zh-CN.md) | [日本語](README.ja.md) | [العربية](README.ar.md) | [हिन्दी](README.hi.md) | **Bahasa Indonesia** | [Français](README.fr.md) | [Deutsch](README.de.md) | [Türkçe](README.tr.md)

<p align="center"><a href="https://bitstreamott.com/get-license"><img src="https://img.shields.io/badge/Get%20your%20free%20license-bitstreamott.com-1e5a43?style=for-the-badge" alt="Dapatkan lisensi gratis Anda" height="36"></a> <a href="https://t.me/bitstreamott"><img src="https://img.shields.io/badge/Join%20the%20group-Telegram-229ED9?style=for-the-badge&logo=telegram&logoColor=white" alt="Gabung ke grup Telegram" height="36"></a></p>

> [!WARNING]
> **Beta, dalam pengembangan aktif.** Bitstream berjalan penuh dari awal sampai akhir di server uji kami, tetapi belum versi 1.0.
> Akan ada perubahan antar rilis. Baca [CHANGELOG](CHANGELOG.md) sebelum melakukan upgrade. Uji dulu sebelum memindahkan klien sungguhan.

Bitstream adalah panel untuk menjalankan streaming OTT: channel live, film, serial,
radio, line, reseller dan server streaming (node). Player terhubung
melalui API yang kompatibel dengan Xtream.

<p align="center"><img src=".github/assets/dashboard.jpg" alt="Dashboard Bitstream dengan data contoh" width="100%"></p>
<p align="center"><sub>Dashboard, dengan data contoh.</sub></p>

## Mengapa Bitstream

Sebagian besar panel streaming jenis ini saat ini berasal dari Xtream Codes, yang ditutup pada 2019. XUI.one dan panel serupa
mempertahankan desainnya: PHP dan MySQL di jalur setiap request, nginx di depan semuanya, dan kode yang tertutup
atau sulit diaudit. Desain itu sudah menua:

- **Keamanan.** Kode PHP tertutup di setiap server sulit ditinjau, dan perbaikannya bergantung pada satu vendor.
- **Stack lama.** Dibuat untuk perangkat keras dan player tahun 2010an, bukan untuk node 10 sampai 25 Gbps.
- **Sulit dioperasikan.** Log, batas dan kegagalan tersebar di banyak komponen.

Bitstream adalah penulisan ulang clean-room dengan cakupan yang sama. API klien yang kompatibel dengan Xtream tetap ada, jadi
player yang sudah dipakai klien Anda tetap berfungsi, sementara bagian di bawahnya berubah:

| | Panel era Xtream Codes (XUI.one dan fork) | Bitstream |
|---|---|---|
| Kode | Tertutup atau sulit diaudit | Panel, installer, dokumentasi dan kontrak API terbuka (AGPL-3.0) |
| Backend | PHP + MySQL | Go, PostgreSQL dan Redis |
| Pengiriman video | nginx dan PHP per request | Satu proses Go per server, `sendfile` zero-copy untuk file |
| Channel | ffmpeg, dengan opsi transcoding | Hanya ffmpeg copy (tanpa re-encoding, CPU rendah), ffmpeg 4.4 sampai 8.x |
| Layanan | Satu stack bersama per server | Satu user sistem per layanan, tanpa root saat berjalan |
| Panel | Halaman PHP yang dirender di server | Aplikasi satu halaman yang cepat dalam bahasa Inggris, Portugis dan Spanyol |
| Harga | Lisensi berbayar | Gratis, tanpa batas line, channel atau server ([dapatkan lisensi gratis](https://bitstreamott.com/get-license)) |

## Kinerja terukur

Angka dari pengujian kami sendiri. Alat dan metodenya ada di repositori, sehingga Anda bisa menjalankannya di
server Anda.

**Mulai channel live** (waktu sampai gambar pertama di VLC 3.0.21, median dari 10 kali percobaan, channel sungguhan):

| Kasus | Sebelum penyetelan | Bitstream sekarang |
|---|---|---|
| MPEG-TS | 1.72 s | **0.99 s** |
| HLS, channel sudah berjalan | 2.23 s | **0.91 s** |
| HLS, channel mulai dari nol | sekitar 5.5 s | **1.27 s** |
| Channel on-demand (mulai saat penonton pertama datang) | | **3.06 s** |

Panel menjawab permintaan putar dalam sekitar 1 ms dan server mengirim byte pertama dalam sekitar 90 ms.
Setiap penonton mulai dari keyframe, dari buffer pendek yang disimpan di memori.

**Berapa banyak penonton yang bisa dilayani satu server**, pada 3 Mb/s per penonton (channel biasa):

| Kartu jaringan | 1 Gb/s | 10 Gb/s | 25 Gb/s |
|---|---|---|---|
| Penonton, sekitar | 330 | 3,300 | 8,300 |

Kartu jaringan habis lebih dulu. Dalam uji loopback kami, 2 core CPU mengirim 14.5 Gb/s channel live tanpa ada penonton yang terputus atau tertinggal.
Pada 3 Mb/s itu setara sekitar 4,800 penonton. Angka ini adalah perkiraan dari uji tersebut. Uji baru pada 3 Mb/s akan mengonfirmasinya.

**Server sungguhan di produksi** (Desember 2026): 64 core CPU, memori 187 GB, kartu jaringan 10 Gb/s,
channel sungguhan dan penonton sungguhan, diukur selama 10 detik:

| Diukur | Nilai |
|---|---|
| Channel berjalan | 286 |
| Penonton terhubung | sekitar 227 |
| Download dari sumber | 903 Mb/s, sekitar 3.2 Mb/s per channel |
| Upload ke penonton | 701 Mb/s, sekitar 3.1 Mb/s per penonton |
| CPU, seluruh server | sekitar 3 % (sekitar 2 dari 64 core), sekitar 0.008 dari satu core per channel |
| Memori | 13 GB dari 187 GB terpakai: sekitar 4 GB tanpa channel, ditambah sekitar 30 MB per channel |

Dari angka ini, dengan menyisakan 20 % dari 10 Gb/s sebagai cadangan, server ini bisa menjalankan sekitar **2,500 channel
secara bersamaan** (sisi download) dan sekitar **2,500 penonton** (sisi upload). 2,500 channel itu akan memakai sekitar
20 core dan sekitar 80 GB memori. Kartu jaringan habis lebih dulu. Channel on-demand hanya dihitung saat ada yang
menonton, jadi Anda bisa mendaftarkan jauh lebih banyak. Dengan bitrate lebih tinggi, angkanya turun dengan proporsi yang sama: pada
6 Mb/s per channel, sekitar 1,300 channel. Ini perkiraan dari satu pengukuran, bukan uji beban sampai batas.

**CPU dibandingkan nginx**, 1,000 penonton film pada 5 Mb/s melalui HTTP: Bitstream memakai **15 % dari satu core per Gb/s**,
sama dengan nginx, dengan 0 reconnect. Channel live turun dari 62 % ke **32 %** dari satu core per Gb/s setelah
penulisan dikelompokkan (batching). Proxy panel (`bs-edge`) berjalan dengan memori **14 sampai 19 MB**.

**Dibandingkan panel era Xtream Codes, dua server sungguhan** (Desember 2026). Keduanya melayani channel sungguhan dan penonton
sungguhan dengan kartu jaringan 10 Gb/s. Kami mengukur keduanya pada saat yang sama, selama 10 detik, tanpa menambah trafik
uji:

| Diukur | XUI One | Bitstream |
|---|---|---|
| CPU | 24 core, Xeon E5-2650 v4 | 64 core, Xeon Gold 6142 |
| Channel berjalan (ffmpeg) | 357 | 287 |
| Download dari sumber | 1,028 Mb/s | 901 Mb/s |
| Upload ke penonton | 569 Mb/s | 702 Mb/s |
| CPU terpakai | 21 % dari 24 core, sekitar **5.0 core** | 2.5 % dari 64 core, sekitar **1.6 core** |
| CPU per Gb/s trafik (download ditambah upload) | sekitar **3.2 core** | sekitar **1.0 core** |
| CPU per channel berjalan | sekitar 0.014 dari satu core | sekitar 0.006 dari satu core |
| Versi ffmpeg | 4.0 (2018) | 8.x |
| Memori ffmpeg milik tiap channel (tidak dibagi) | sekitar **4.5 MB** | sekitar **14 MB** |
| Segmen live yang disimpan di memori | sekitar **63 MB** per channel (segmen 10 s di RAM) | sekitar **16 MB** per channel (buffer node) |
| Memori panel dan pengiriman | PHP sekitar **8.3 GB** | panel sekitar **0.4 GB**, node sekitar **4.7 GB** |
| Memori database | MySQL sekitar **10 GB** | PostgreSQL sekitar **0.8 GB** |
| **Perkiraan memori untuk 1,000 channel live** | sekitar **85 GB** | sekitar **34 GB** |
| **Perkiraan CPU untuk 1,000 channel live** | sekitar **14 core** | sekitar **6 core** |

Untuk trafik yang sama, Bitstream memakai sekitar **3 kali lebih sedikit CPU**. Gold 6142 sekitar 20 % lebih cepat per core,
jadi selisih yang adil sekitar 2.5 kali. Di luar ffmpeg, Bitstream memakai kurang dari separuh memori: panelnya
satu proses Go, bukan ratusan proses PHP. Memori yang dibagi antar proses dihitung satu kali.
Perkiraan untuk 1,000 channel memakai CPU per channel di atas dikali 1,000, dan untuk memori, apa yang dipakai tiap channel (ffmpeg ditambah segmen live-nya) dikali 1,000,
ditambah apa yang dipakai server tanpa channel (sekitar 20 GB untuk XUI One, sekitar 4 GB untuk Bitstream), dengan jumlah
penonton kurang lebih sama seperti sekarang. Segmen XUI One adalah bagian terbesar: ia menyimpan 6 segmen
10 detik dari setiap channel di memori.

Ini bukan uji laboratorium: server, channel dan penontonnya berbeda, dan ini satu pengukuran
singkat. Pengujian kedua panel di server yang sama, dengan channel yang sama, masih direncanakan.

**Mengapa setiap channel Bitstream memakai lebih banyak memori.** Program ffmpeg dan library-nya dimuat satu kali dan dibagi
oleh semua channel, jadi tidak dihitung di atas. Yang ditambahkan tiap channel sendiri adalah sekitar 14 MB dengan ffmpeg 8.x
dan sekitar 4.5 MB dengan ffmpeg 4.0. Sejak versi 7, ffmpeg membaca sumber dan menulis output di thread
terpisah, dengan antrean paket di antaranya: 3 thread per channel, bukan 1. Antrean dan thread itulah sebagian besar
selisihnya. Untuk 2,500 channel itu sekitar 35 GB dibandingkan sekitar 11 GB.

**Yang diberikan ffmpeg 8.x sebagai gantinya:**

- Output yang lambat atau macet tidak lagi menghentikan pembacaan sumber, karena pembacaan dan penulisan berjalan di
  thread masing-masing. Channel menjaga buffernya tetap penuh.
- Tujuh tahun perbaikan pada pembaca HLS, MPEG-TS dan HTTP, yaitu bagian yang paling banyak dipakai server copy-only.
- Perbaikan keamanan. ffmpeg 4.0 tidak lagi mendapatkannya, padahal ia membuka stream dari sumber yang tidak Anda kendalikan.
- Format yang lebih baru di dalam stream, seperti AV1 serta profil HEVC dan audio yang lebih baru, diteruskan tanpa perubahan.

Jika di server kecil memori lebih penting daripada poin-poin ini, setiap channel bisa memakai versi lain yang terinstal
(4.4, 5.1, 6.1 atau 7.1) di pengaturannya.

## Kapasitas satu server

Rencanakan dengan **3 Mb/s per penonton**, dan 3 Mb/s untuk setiap channel yang diunduh server dari sumbernya.
Upload 1 Gb/s melayani sekitar **300 penonton** (sekitar 266 dengan 20 % yang kami sisakan sebagai cadangan).

| Setiap | Memakai |
|---|---|
| Penonton | Upload 3 Mb/s, memori sekitar 50 KB |
| Channel | Download 3 Mb/s, memori sekitar 50 MB (ffmpeg dan buffernya), sebagian kecil dari satu core |
| Satu core CPU | sekitar 1,000 penonton pada 3 Mb/s |

Di VPS kecil, memori habis lebih dulu, terutama karena channel. Setup wizard dan halaman node menjalankan uji
di server (CPU, memori, disk, kartu jaringan dan speed test) dan menunjukkan berapa penonton dan channel yang
bisa dilayani. Angka itu menjadi batas penonton server. Jika panel, PostgreSQL dan Redis berjalan di server
yang sama, memorinya disisihkan lebih dulu. Disk untuk film dan arsip TV tidak dihitung.
Pada 80 % dari batas penonton itu, atau dari upload yang diukur, panel memberi peringatan. Panel tidak pernah menolak penonton atau channel.

## Yang sudah berfungsi saat ini

- Channel live dengan ffmpeg copy atau low latency on demand (LLOD), sumber cadangan dengan kembali otomatis ke sumber utama, serta mulai dan berhenti on-demand.
- Pengiriman sebagai MPEG-TS, HLS dan HLS adaptif, dibuat dengan Go, dengan mulai cepat dari keyframe.
- Film, serial dan episode, radio, dan channel 24/7 yang dibuat dari film dan episode Anda sendiri.
- API klien yang kompatibel dengan Xtream: `player_api.php`, `get.php` (m3u dan m3u_plus) dan `xmltv.php`.
- Line dengan batas koneksi, trial, paket, bouquet, kontrol konten dewasa dan kick langsung.
- Reseller dan sub-reseller dengan kredit, paket dan panel sendiri yang nyaman di ponsel.
- Koneksi live, riwayat koneksi dan waktu buka channel (rata-rata dan p95).
- Banyak server: node, node proxy yang menyembunyikan node, pohon server, dan instalasi satu klik melalui SSH.
- Proxy panel (`bs-edge`) di belakang Cloudflare, sehingga tidak ada yang menemukan IP asli panel.
- Impor M3U dengan beberapa sumber per channel, impor dan pemetaan EPG, serta data TMDB.
- Alat: edit massal dan hapus massal, urutan channel, cari dan ganti di sumber.
- Dashboard dengan pemeriksaan layanan, CPU, memori dan bandwidth per mesin, serta setiap proses di tiap mesin.
- Keamanan: 2FA, peran dan izin, log audit, API key dan token putar bertanda tangan.
- Backup, plugin, asisten AI untuk log, dan setup wizard.
- Panel dalam bahasa Inggris, Portugis (Brasil) dan Spanyol, mode terang dan gelap.

## Roadmap

- Impor dari panel bergaya Xtream lain (line, reseller, channel dan film).
- Benchmark berdampingan dengan panel era Xtream Codes di server yang sama.
- Catch-up dan timeshift untuk setiap channel.
- Perangkat MAG dan Enigma2, serta input RTMP.
- Folder pantau yang menambahkan film dan serial dengan data TMDB.
- nginx dengan kernel TLS untuk server film HTTPS yang sangat sibuk.
- Lebih banyak uji di server baru (penggabungan mesin kedua, pemulihan backup penuh), lalu versi 1.0.

## Instalasi

1. Dapatkan license key gratis Anda di **[bitstreamott.com/get-license](https://bitstreamott.com/get-license)**. Prosesnya sekitar satu menit, dan setup wizard akan memintanya. Key hanya berasal dari situs kami, tidak pernah dari dalam panel.
2. Di server baru, sebagai root:

```bash
curl -fsSL https://raw.githubusercontent.com/bitstreamott/bitstream/main/deploy/install.sh | sudo bash
```

3. Buka alamat yang ditampilkan dan ikuti setup wizard. Wizard menginstal
database dan Redis (atau menghubungkan milik Anda), memasang streaming di server ini jika
Anda mau, menyalakan firewall dan menghubungkan Cloudflare. Wizard menjelaskan setiap
pilihan selama proses. Tambahkan server lain nanti dari panel.

Untuk melihat lagi alamat panel beserta kode aksesnya, jalankan di server:

```bash
sudo bs-access code
```

Installer mengunduh rilis dari
[Releases](https://github.com/bitstreamott/bitstream/releases) repositori
ini dan memeriksa setiap file terhadap `SHA256SUMS` rilis. Ada dua
opsi: `--version v1.2.0` untuk rilis tertentu dan `--dry-run` untuk melihat apa yang
akan dilakukan, tanpa mengubah apa pun. Jalankan lagi di server yang sudah terinstal untuk
memperbarui Bitstream.

## Persyaratan

- Ubuntu 22.04, Ubuntu 24.04 atau Debian 12, pada amd64 atau arm64. Diuji penuh di Ubuntu 24.04. Ubuntu 26.04 diterima tetapi belum diuji.
- Akses root dan internet di server.
- License key gratis dari [bitstreamott.com/get-license](https://bitstreamott.com/get-license). Satu key berlaku untuk satu panel.
- Domain di Cloudflare, dalam akun yang hanya dipakai untuk panel ini, dan Global API Key akun tersebut untuk setup wizard.

## Tautan

- Dokumentasi: https://bitstreamott.github.io/docs/ ([tutorial instalasi](https://bitstreamott.github.io/docs/tutorials/install))
- Panel web (open source): https://github.com/bitstreamott/web
- Kontrak API: https://github.com/bitstreamott/spec

## Cara rilis dibuat

Bitstream terdiri dari lima repositori di bawah [bitstreamott](https://github.com/bitstreamott):
`bitstream` (repositori ini: installer, rilis), `web`, `docs`, `spec`
(publik) dan `core` (layanan Go, privat). Rilis dimulai dengan tag
di core. CI-nya membangun `bs-control`, `bs-node` dan `bs-license` untuk
linux-amd64 dan linux-arm64, panel dari tag web yang dipatok, menulis
`SHA256SUMS` dan menerbitkan semuanya sebagai Release di sini. Binary tidak pernah
di-commit ke repositori mana pun. Perubahan dicatat di [CHANGELOG.md](CHANGELOG.md).

## Lisensi

Kode di repositori ini berada di bawah GNU Affero General Public License v3.0 only (lihat [LICENSE](LICENSE)).
Binary rilis mengikuti ketentuan di [TERMS.md](TERMS.md).
