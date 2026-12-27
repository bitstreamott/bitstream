<p align="center"><img src=".github/assets/banner.png" alt="Bitstream: OTT streaming panel" width="100%"></p>

# Bitstream

**English** | [Português](README.pt-BR.md) | [Español](README.es.md) | [Русский](README.ru.md) | [简体中文](README.zh-CN.md) | [日本語](README.ja.md) | [العربية](README.ar.md) | [हिन्दी](README.hi.md) | [Bahasa Indonesia](README.id.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | [Türkçe](README.tr.md)

<p align="center"><a href="https://bitstreamott.com/get-license"><img src="https://img.shields.io/badge/Get%20your%20free%20license-bitstreamott.com-1e5a43?style=for-the-badge" alt="Get your free license" height="36"></a> <a href="https://t.me/bitstreamott"><img src="https://img.shields.io/badge/Join%20the%20group-Telegram-229ED9?style=for-the-badge&logo=telegram&logoColor=white" alt="Join the Telegram group" height="36"></a></p>

> [!WARNING]
> **Beta, in active development.** Bitstream works end to end on our test servers, but it is not 1.0 yet.
> Expect changes between releases and read the [CHANGELOG](CHANGELOG.md) before you upgrade. Test it before you move real clients to it.

Bitstream is a panel to run OTT streaming: live channels, movies, series,
radio, lines, resellers and streaming servers (nodes). Players connect
through an Xtream compatible API.

<p align="center"><img src=".github/assets/dashboard.jpg" alt="Bitstream dashboard with sample data" width="100%"></p>
<p align="center"><sub>The dashboard, with sample data.</sub></p>

## Why Bitstream

Most streaming panels of this kind today descend from Xtream Codes, which was shut down in 2019. XUI.one and similar panels
keep its design: PHP and MySQL in the request path, nginx in front of everything, and code that is closed
or hard to audit. That design shows its age:

- **Security.** Closed PHP code on every server is hard to review, and fixes depend on one vendor.
- **Old stack.** It was built for the hardware and players of the 2010s, not for 10 to 25 Gbps nodes.
- **Hard to run.** Logs, limits and failures are spread across many moving parts.

Bitstream is a clean-room rewrite with the same scope. It keeps the Xtream compatible client API, so the
players your clients already use keep working, and changes what is underneath:

| | Xtream Codes era panels (XUI.one and forks) | Bitstream |
|---|---|---|
| Code | Closed or hard to audit | Panel, installer, docs and API contracts are open (AGPL-3.0) |
| Backend | PHP + MySQL | Go, PostgreSQL and Redis |
| Video delivery | nginx and PHP per request | One Go process per server, zero-copy `sendfile` for files |
| Channels | ffmpeg, with transcoding options | ffmpeg copy only (no re-encoding, low CPU), ffmpeg 4.4 to 8.x |
| Services | One shared stack per server | One system user per service, no root at run time |
| Panel | Server-rendered PHP pages | Fast single page app in English, Portuguese and Spanish |
| Price | Paid licenses | Free, no limits on lines, channels or servers ([get a free license](https://bitstreamott.com/get-license)) |

## Measured performance

Numbers from our own tests. The tools and the method are in the repositories, so you can run them on your
servers.

**Live channel start** (time to the first picture in VLC 3.0.21, median of 10 runs, real channel):

| Case | Before tuning | Bitstream now |
|---|---|---|
| MPEG-TS | 1.72 s | **0.99 s** |
| HLS, channel already running | 2.23 s | **0.91 s** |
| HLS, channel starting cold | about 5.5 s | **1.27 s** |
| On-demand channel (starts when the first viewer arrives) | | **3.06 s** |

The panel answers the play request in about 1 ms and the server sends the first byte in about 90 ms.
Every viewer starts on a keyframe, from a short buffer kept in memory.

**How many viewers a server can take**, at 3 Mb/s per viewer (a typical channel):

| Network card | 1 Gb/s | 10 Gb/s | 25 Gb/s |
|---|---|---|---|
| Viewers, about | 330 | 3,300 | 8,300 |

The network card runs out first. In our loopback test, 2 CPU cores sent 14.5 Gb/s of live channels with no viewer dropped or behind.
At 3 Mb/s that is about 4,800 viewers. These numbers are an estimate from that test. A new test at 3 Mb/s will confirm them.

**A real server in production** (December 2026): 64 CPU cores, 187 GB of memory, a 10 Gb/s network card,
real channels and real viewers, measured over 10 seconds:

| Measured | Value |
|---|---|
| Channels running | 286 |
| Viewers connected | about 227 |
| Download from sources | 903 Mb/s, about 3.2 Mb/s per channel |
| Upload to viewers | 701 Mb/s, about 3.1 Mb/s per viewer |
| CPU, whole server | about 3 % (about 2 of 64 cores), about 0.008 of one core per channel |
| Memory | 13 GB of 187 GB in use: about 4 GB without channels, plus about 30 MB per channel |

From these numbers, keeping 20 % of the 10 Gb/s spare, this server can take about **2,500 channels running at the
same time** (download side) and about **2,500 viewers** (upload side). Those 2,500 channels would use about
20 cores and about 80 GB of memory. The network card runs out first. On-demand channels only count while someone
watches, so you can register many more. With higher bitrates the numbers go down in the same proportion: at
6 Mb/s per channel, about 1,300 channels. This is an estimate from one measurement, not a load test up to the limit.

**CPU against nginx**, 1,000 viewers of movies at 5 Mb/s over HTTP: Bitstream uses **15 % of one core per Gb/s**,
the same as nginx, with 0 reconnects. Live channels went from 62 % to **32 %** of one core per Gb/s after
batching writes. The panel proxy (`bs-edge`) runs in **14 to 19 MB** of memory.

**Against an Xtream Codes era panel, two real servers** (December 2026). Both serve real channels and real
viewers on a 10 Gb/s network card. We measured both at the same moment, over 10 seconds, without adding test
traffic:

| Measured | XUI One | Bitstream |
|---|---|---|
| CPU | 24 cores, Xeon E5-2650 v4 | 64 cores, Xeon Gold 6142 |
| Channels running (ffmpeg) | 357 | 287 |
| Download from sources | 1,028 Mb/s | 901 Mb/s |
| Upload to viewers | 569 Mb/s | 702 Mb/s |
| CPU in use | 21 % of 24 cores, about **5.0 cores** | 2.5 % of 64 cores, about **1.6 cores** |
| CPU per Gb/s of traffic (download plus upload) | about **3.2 cores** | about **1.0 core** |
| CPU per channel running | about 0.014 of one core | about 0.006 of one core |
| ffmpeg version | 4.0 (2018) | 8.x |
| Memory of each channel's own ffmpeg (not shared) | about **4.5 MB** | about **14 MB** |
| Live segments kept in memory | about **63 MB** per channel (10 s segments in RAM) | about **16 MB** per channel (node buffer) |
| Memory of the panel and delivery | PHP about **8.3 GB** | panel about **0.4 GB**, node about **4.7 GB** |
| Memory of the database | MySQL about **10 GB** | PostgreSQL about **0.8 GB** |
| **Memory estimate for 1,000 live channels** | about **85 GB** | about **34 GB** |
| **CPU estimate for 1,000 live channels** | about **14 cores** | about **6 cores** |

For the same traffic, Bitstream used about **3 times less CPU**. The Gold 6142 is about 20 % faster per core,
so a fair difference is about 2.5 times. Outside ffmpeg, Bitstream used less than half the memory: the panel is
one Go process instead of hundreds of PHP processes. Memory shared between processes is counted once.
The estimates for 1,000 channels take the CPU per channel above times 1,000, and for memory what each channel uses (ffmpeg plus its live segments) times 1,000,
plus what the server uses without channels (about 20 GB for XUI One, about 4 GB for Bitstream), with about
the same number of viewers as today. The XUI One segments are the largest part: it keeps 6 segments of
10 seconds of each channel in memory.

This is not a lab test: the servers, the channels and the viewers are different, and it is one short
measurement. A run of both panels on the same server, with the same channels, is still planned.

**Why each Bitstream channel uses more memory.** The ffmpeg program and its libraries are loaded once and shared
by every channel, so they are not counted above. What each channel adds on its own is about 14 MB with ffmpeg 8.x
and about 4.5 MB with ffmpeg 4.0. Since version 7, ffmpeg reads the source and writes the output in separate
threads, with a packet queue between them: 3 threads per channel instead of 1. Those queues and threads are most
of the difference. For 2,500 channels that is about 35 GB against about 11 GB.

**What ffmpeg 8.x gives in exchange:**

- A slow or stuck output no longer stops the reading of the source, because reading and writing run in their
  own threads. The channel keeps its buffer full.
- Seven years of fixes in the HLS, MPEG-TS and HTTP readers, which are the parts a copy-only server uses most.
- Security fixes. ffmpeg 4.0 no longer gets them, and it opens streams from sources you do not control.
- Newer formats inside the stream, such as AV1 and newer HEVC and audio profiles, pass through without changes.

If memory matters more than these points on a small server, each channel can use another installed version
(4.4, 5.1, 6.1 or 7.1) in its settings.

## How much a server can take

Plan with **3 Mb/s per viewer**, and 3 Mb/s for each channel the server downloads from its source.
A 1 Gb/s upload serves about **300 viewers** (about 266 with the 20 % we keep spare).

| Each | Uses |
|---|---|
| Viewer | 3 Mb/s of upload, about 50 KB of memory |
| Channel | 3 Mb/s of download, about 50 MB of memory (ffmpeg and its buffer), a small part of one core |
| One CPU core | about 1,000 viewers at 3 Mb/s |

On a small VPS memory runs out first, mostly from channels. The setup wizard and the node page run a test
on the server (CPU, memory, disk, network card and a speed test) and show how many viewers and channels it
can take. That number becomes the server's viewer limit. When the panel, PostgreSQL and Redis run on the same
server, their memory is set aside first. Disk for movies and the TV archive is not counted.
At 80 % of that viewer limit, or of the measured upload, the panel warns you. It never refuses viewers or channels.

## What works today

- Live channels with ffmpeg copy or low latency on demand (LLOD), backup sources with automatic return to the main one, and on-demand start and stop.
- Delivery as MPEG-TS, HLS and adaptive HLS, built in Go, with fast start on a keyframe.
- Movies, series and episodes, radio, and 24/7 channels made from your own movies and episodes.
- Xtream compatible client API: `player_api.php`, `get.php` (m3u and m3u_plus) and `xmltv.php`.
- Lines with connection limits, trials, plans, bouquets, adult content control and a live kick.
- Resellers and sub-resellers with credits, plans and their own phone friendly panel.
- Live connections, connection history and channel open times (average and p95).
- Many servers: nodes, proxy nodes that hide the nodes, a server tree, and one click install over SSH.
- Panel proxy (`bs-edge`) behind Cloudflare, so nobody finds the panel's real IP.
- M3U import with several sources per channel, EPG import and mapping, and TMDB data.
- Tools: mass edit and mass delete, channel order, find and replace in sources.
- Dashboard with service checks, CPU, memory and bandwidth per machine, and every process on each machine.
- Security: 2FA, roles and permissions, audit log, API keys and signed play tokens.
- Backups, plugins, an AI assistant for logs, and a setup wizard.
- Panel in English, Portuguese (Brazil) and Spanish, light and dark.

## Roadmap

- Import from other Xtream style panels (lines, resellers, channels and movies).
- A side by side benchmark against an Xtream Codes era panel on the same server.
- Catch-up and timeshift for every channel.
- MAG and Enigma2 devices, and RTMP input.
- Watch folders that add movies and series with TMDB data.
- nginx with kernel TLS for very busy HTTPS movie servers.
- More tests on fresh servers (second machine joins, full backup restore), then version 1.0.

## Install

1. Get your free license key at **[bitstreamott.com/get-license](https://bitstreamott.com/get-license)**. It takes a minute, and the setup wizard asks for it. Keys come only from our site, never from inside a panel.
2. On a fresh server, as root:

```bash
curl -fsSL https://raw.githubusercontent.com/bitstreamott/bitstream/main/deploy/install.sh | sudo bash
```

3. Open the address it prints and follow the setup wizard. The wizard installs
the database and Redis (or connects yours), puts streaming on this server if
you want, turns on the firewall and connects Cloudflare. It explains each
choice as you go. Add more servers later from the panel.

To see the panel address again, with its access code, run on the server:

```bash
sudo bs-access code
```

The installer downloads the release from the
[Releases](https://github.com/bitstreamott/bitstream/releases) of this
repository and checks each file against the release `SHA256SUMS`. It has two
options: `--version v1.2.0` for a given release and `--dry-run` to see what it
would do, without changing anything. Run it again on an installed server to
update Bitstream.

## Requirements

- Ubuntu 22.04, Ubuntu 24.04 or Debian 12, on amd64 or arm64. Tested end to end on Ubuntu 24.04. Ubuntu 26.04 is accepted but not tested yet.
- Root access and internet on the server.
- A free license key from [bitstreamott.com/get-license](https://bitstreamott.com/get-license). One key works on one panel.
- A domain on Cloudflare, in an account used only for this panel, and the Global API Key of that account for the setup wizard.

## Links

- Docs: https://bitstreamott.github.io/docs/ ([install tutorial](https://bitstreamott.github.io/docs/tutorials/install))
- Web panel (open source): https://github.com/bitstreamott/web
- API contracts: https://github.com/bitstreamott/spec

## How releases are made

Bitstream lives in five repositories under [bitstreamott](https://github.com/bitstreamott):
`bitstream` (this one: installer, releases), `web`, `docs`, `spec`
(public) and `core` (the Go services, private). A release starts with a tag
in core. Its CI builds `bs-control`, `bs-node` and `bs-license` for
linux-amd64 and linux-arm64, the panel from a pinned web tag, writes
`SHA256SUMS` and publishes everything as a Release here. Binaries are never
committed to any repository. Changes are listed in [CHANGELOG.md](CHANGELOG.md).

## License

The code in this repository is under the GNU Affero General Public License v3.0 only (see [LICENSE](LICENSE)).
The release binaries follow the terms in [TERMS.md](TERMS.md).
