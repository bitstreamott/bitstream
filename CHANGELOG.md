# Changelog

Notable changes to the Bitstream releases. Versions follow the tags in
bitstreamott/core, published as Releases here.

## v0.4.0 (2026-12-19)

Changes since v0.3.0.

### Panel and servers

**New**

- imports: Read Xtream compatible playlists through player_api, reuse the preview, keep provider metadata
- clientapi: Serve provider images from the client domain, drop default ports, faster playlist
- vod: Servers per movie and series, direct stream proxy, episode TMDB id and delivery
- cloudflare: Several domains per account; servers get their subdomain in each domain that covers them
- cloudflare: List order sets each server's main domain
- Panel and client API answer on every panel domain
- Record the domain of each connection and split the client IP check for VOD
- Test Cloudflare and add missing domains before saving domains
- Move viewers off a server domain that stops working
- Sincronizador, provider sources copied on a schedule
- Series list says how its episodes play
- Fixed VOD speed cap, dropped packets, connection search by ISP and ASN
- GET /sync/sources/{id}/added lists what the last sync created
- AI resolves the TMDB review queue
- Warm backup per channel (hot standby with instant switch and weekly hours)
- Log the pause and limit when the warm backup takes over
- Warm backup without a freeze: 4 s delay, splice from the stop point, clock carried over, channel always on
- Warm backup delay and minimum pause as panel settings; cut off the old input at once on a switch
- 24/7 channels play by the clock since the last list change; precheck of item formats and exact lengths; saving never blocks on formats
- Network options per source (HTTP or SOCKS5 proxy, local IP or interface, DNS server, DNS over HTTPS); channel list sorts by uptime

**Fixed**

- imports: Migration from another panel at /imports/panel; comments and docs name no third-party panel
- imports: Read the M3U list when the provider player_api does not answer
- node: HTTPS answers HTTP/1.1 only
- A revoked API key can be deleted
- TMDB bulk match rebuilds the client catalog once a minute, not per item
- TMDB bulk match refreshes the client catalog every 5 minutes
- Two screens on the same live channel from one IP no longer close each other
- AI settings save says why the provider refused the test
- Never answer 502 or 504, behind Cloudflare they hide the error
- Warm backup learns a source for 30 s before an instant switch and caps switches
- Warm backup splices sources whose program differs only in descriptors; log the viewer gap
- Warm backup drops the cut last frame of the failed source before the splice
- Warm backup waits for what viewers still hold before switching; a failed source is no backup for 30 s
- Size the channel buffer from the recent bitrate peak, so sources that send in blocks do not make viewers skip
- A warm backup between two blocks can still take over
- Warm backup default delay is 8 s; channel list shows warm channels live with their viewers
- Channel list reads every node's state; On air and backup filters match the top counts; node stats for the rows on screen
- Node counts channel restarts over the last 24 h
- Saving a channel no longer restarts it; a new input is used on the next start or restart

### Web panel

**New**

- New panel theme with Manrope, white rounded cards and solid menu highlight ([9cc99ed](https://github.com/bitstreamott/web/commit/9cc99edc8fccec24da13178d64cd1885155b11e5))
- vod: Episode delivery modes, series-wide delivery, VOD servers, player_api import options, colored menu icons ([ef0c0d1](https://github.com/bitstreamott/web/commit/ef0c0d1a7f1ef99f01e04f940a3828d318218e4b))
- cloudflare: Domain list in Settings > Cloudflare, panel and servers per domain; spec v0.17.0 ([1292934](https://github.com/bitstreamott/web/commit/12929341d8f2f3a4458241ae5490ec149d9fb0e1))
- cloudflare: Move domains up and down; spec v0.17.1 ([6143ba8](https://github.com/bitstreamott/web/commit/6143ba808b913a31675e06f3d1e14556b841bd55))
- Connections, domains, security and settings screens ([6698889](https://github.com/bitstreamott/web/commit/669888928a5b4bd46e3a4fa48a4a64edc72e2a41))
- Sincronizador, provider sources copied on a schedule ([165605b](https://github.com/bitstreamott/web/commit/165605bde31e1395677e0b00dedad9f69d2ccff2))
- TMDB and delivery icons in the movie and series lists ([ffd1773](https://github.com/bitstreamott/web/commit/ffd17731241cdd6cff6ba3756d83b320348abcc4))
- VOD speed cap in Mb/s, dropped packets and a wide view for machines ([b1b3423](https://github.com/bitstreamott/web/commit/b1b342354b7bf757dcc2d25e836a15eb4510bd31))
- Sync page lists what the last sync added ([2ff0bf6](https://github.com/bitstreamott/web/commit/2ff0bf69a7d35a376861b52addb8e1ef49b6ef25))
- Review TMDB matches with AI ([37025db](https://github.com/bitstreamott/web/commit/37025dba5ddfac970aabc6207f1d057c68b785a4))
- AI settings suggest current models per provider ([fcae604](https://github.com/bitstreamott/web/commit/fcae604b5c40e4c7aadad65a8df796f436d3d6a3))
- Warm backup option, hours and source check in the channel editor ([a90fe80](https://github.com/bitstreamott/web/commit/a90fe8054f62ca629bfd7c62b23edee6336a42d7))
- Warm backup text says the channel stays on with a 4 s delay ([69ebced](https://github.com/bitstreamott/web/commit/69ebced5ee7c6ae4cd32fe9c6ed534680b016377))
- Warm backup delay and minimum pause in streaming settings ([b16ff52](https://github.com/bitstreamott/web/commit/b16ff52e717d2f6b09451c63040e6fde28090e99))
- Uptime tooltip shows restarts in 24 h; amber only above 7 restarts, a backup source stays green ([848eb51](https://github.com/bitstreamott/web/commit/848eb518cc3caa98bca04667d27b670f2357d123))
- 24/7 channel precheck in the editor ([aa70308](https://github.com/bitstreamott/web/commit/aa70308f4d764490a09bb37b256181474628f3c4))
- Network options per source; sort channels by uptime ([78bea34](https://github.com/bitstreamott/web/commit/78bea34cb61232380f7df05b38e797f48d2c643e))

**Fixed**

- ui: Texts and links name no third-party panel; spec v0.15.0 ([3a020d4](https://github.com/bitstreamott/web/commit/3a020d46f96db4d8aefbdefdf68d0b8714aaf3f6))
- Watching count opens connections filtered by that channel; live uptime ticks in the connections time box ([cf72d18](https://github.com/bitstreamott/web/commit/cf72d18bfe70be02b9d8183768a161b2be885e5e))
- Remove the separate fingerprint page from the menu ([c541e3d](https://github.com/bitstreamott/web/commit/c541e3d2e2af76e6ad1ced0634894c314037aecd))
- Warm backup hint points to the delay setting (default 8 s) ([93ccd57](https://github.com/bitstreamott/web/commit/93ccd57d840f883e0b4ddfc859db9849498e5196))
- Channel list filters On air and Using backup, stats for every row on screen ([876d887](https://github.com/bitstreamott/web/commit/876d887e2976005c2f91aa590061d5b50c63cdef))
- Plain save no longer warns about a restart ([41efb77](https://github.com/bitstreamott/web/commit/41efb77031c29b9e9e9cd759b916a9ee123b2055))

### Installer

**Fixed**

- readme: Import line names no third-party panel ([4c8fc5e](https://github.com/bitstreamott/bitstream/commit/4c8fc5eaa922216f6efcdd3e7a1ce49a886efda9))
- deploy: Wait for the apt lock instead of failing during install and provision ([8582d62](https://github.com/bitstreamott/bitstream/commit/8582d62d0ec4eb6472a2057c738b1c8a60d48725))

### API contracts

**New**

- Source network options, uptime in stream health and uptime sort ([b9de79d](https://github.com/bitstreamott/spec/commit/b9de79df177721a5578d7d925c344aaa0204577e))

**New**

- Created channel precheck, exact item length ([d7d8995](https://github.com/bitstreamott/spec/commit/d7d8995315bc4a0df32cdd8865fc2558897c4196))

**New**

- Live and backup health filters, stream_ids on node streams ([8e7d158](https://github.com/bitstreamott/spec/commit/8e7d158c7e67606bdea70800197e6075b8dc19b8))

**Fixed**

- Warm backup default delay is 8 s ([285ddf5](https://github.com/bitstreamott/spec/commit/285ddf5f972d380221d9dddfded3c57bed4b11c6))

**New**

- Warm backup delay and minimum pause settings ([9f3da4a](https://github.com/bitstreamott/spec/commit/9f3da4a4ba5c1ffbc9d595bbb3de139941480ccc))

**New**

- Warm backup per channel (hot_standby, schedule, standby state) ([38b6928](https://github.com/bitstreamott/spec/commit/38b6928254b6937739ea0b0b275b350322ff7804))

**Fixed**

- Upstream failures answer 503, never 502 ([7479149](https://github.com/bitstreamott/spec/commit/747914972f8bfe01f2c98fb23fc6cc3941b827a7))

**Fixed**

- PATCH /ai/settings answers 422 ai_request_rejected when the provider refuses the test ([c51595f](https://github.com/bitstreamott/spec/commit/c51595fac23e66b7840bf3288f68a8ac739d7e11))

**New**

- TMDB review with AI ([9129f86](https://github.com/bitstreamott/spec/commit/9129f869f2cca0de2c492d418c07eabe84a6c948))

**New**

- List what the last sync of a source created ([6de682d](https://github.com/bitstreamott/spec/commit/6de682d15327ec3e679d8fdff2313e994eec401f))

**New**

- Fixed VOD speed cap, dropped packets per machine, wider connection search ([af0af42](https://github.com/bitstreamott/spec/commit/af0af42fc74822046eac149b50e3966f30482cf1))

**New**

- Series.delivery, how its episodes play ([054f8e9](https://github.com/bitstreamott/spec/commit/054f8e9d05f058f163997cff862cc8e43b56d1b2))

**New**

- Content sync sources ([c00cf57](https://github.com/bitstreamott/spec/commit/c00cf57d274c8d52aea506ddf2ee684a5a35b223))

**New**

- Domain per connection, VOD IP check, format filter, Cloudflare prepare, domain alerts ([143eb40](https://github.com/bitstreamott/spec/commit/143eb40ee5ccc45512ad923408e351307edcf5ce))

**New**

- cloudflare: Domain list order picks each server's main domain ([cc91aa9](https://github.com/bitstreamott/spec/commit/cc91aa919676122a9e8b91e485b4780debac8754))

**New**

- cloudflare: Several domains of one account, each covering the panel and chosen servers ([e63a0a7](https://github.com/bitstreamott/spec/commit/e63a0a7737d558d63b731b037b631375d78d8019))

**New**

- vod: Player_api import, preview reuse, VOD servers, episode delivery and TMDB id, image cache ([7a9d26d](https://github.com/bitstreamott/spec/commit/7a9d26dba304c612d7d0cb6f0fa09b0da013144d))

**Fixed**

- imports: Migration endpoint is /imports/panel; descriptions name no third-party panel ([0a4106f](https://github.com/bitstreamott/spec/commit/0a4106f376192b235468ea9cac8e9f9c29c268e5))

### Docs

**Fixed**

- docs: Improvements page and guides name no third-party panel ([afff5f3](https://github.com/bitstreamott/docs/commit/afff5f3b0cf111108f1261d638a4ddc51c154fa8))


## v0.3.0 (2026-12-05)

Changes since v0.2.0.

### Panel and servers

**New**

- Raw access log and PostgreSQL log, LLOD with ffmpeg, client_url from the domains plan, streaming proxy kept from setup
- node: Fingerprint draws a text on the picture of live viewers for 10 seconds

**Fixed**

- health: Admin 2FA check links to the admin profile
- domains: Warn when streaming hosts are not proxied, save panel and client URLs from the plan, DNS warnings as codes

### Web panel

**New**

- Raw logs page, LLOD with or without ffmpeg, required streaming address with proxy on, login texts until branded, links on the domain ([5dcd483](https://github.com/bitstreamott/web/commit/5dcd48331fdb91d580f6b6513f140460e6f9051d))
- connections: Fingerprint dialog on live channels and clients ([8645072](https://github.com/bitstreamott/web/commit/8645072b8123f10b3a252234143c72140dbd2933))

**Fixed**

- ui: 2FA links open the admin profile, Made with Bitstream moves to the page footer, Lines menu reads Clients, clearer security hints ([84a4ebc](https://github.com/bitstreamott/web/commit/84a4ebc8233edeff1659430c0639c4e64de8d12e))
- ui: Clearer texts and names across the panel, fingerprint page, timezone list, backup presets, safer mass delete ([552c9ed](https://github.com/bitstreamott/web/commit/552c9ed5faf902b5a1088b016d9608023b133e55))

### Installer

**New**

- deploy: Bs-control reads the PostgreSQL log (adm group) for the raw logs page ([db2457f](https://github.com/bitstreamott/bitstream/commit/db2457f37809fdefce77d754d89550c8dc8f5a98))

### API contracts

**Fixed**

- domains: Streaming hosts must be proxied; DNS warnings are codes ([300c3c3](https://github.com/bitstreamott/spec/commit/300c3c37e8d113495b99cf81d6c9cfd7f6095717))

**New**

- connections: Fingerprint endpoint draws a text on live viewers ([1316345](https://github.com/bitstreamott/spec/commit/1316345de60d79c136f94ea87aa7859f0084f433))
- admin: Raw access and PostgreSQL logs, LLOD with ffmpeg mode, imports always on demand ([9ea7556](https://github.com/bitstreamott/spec/commit/9ea7556e9012eb718ba6fcefc6d5a3dfd175237a))


## v0.2.0 (2026-12-05)

Changes since v0.1.2.

### Panel and servers

**New**

- Panel branding: name, logo, symbol, tone, login layout and texts, background and a support contact for resellers, applied to the panel page

### Web panel

**New**

- Panel branding: owner's name, logo, tone and login screen ([863c5a2](https://github.com/bitstreamott/web/commit/863c5a24b972a45729fa4daf9bb6b332291c9730))

### API contracts

**New**

- admin: Panel branding endpoints ([6af1bc9](https://github.com/bitstreamott/spec/commit/6af1bc97a4f9d971f2f9ffeda588c6ca3bc9c70f))


## v0.1.2 (2026-12-05)

Changes since v0.1.1.

### Panel and servers

**New**

- Node HTTPS only, Always Use HTTPS, Cloudflare redirect cleanup and origin ports, speed test fallback, PostgreSQL 18

### Web panel

**New**

- Node HTTPS only, links that open, streaming on s1 by default, clearer setup texts ([d01809e](https://github.com/bitstreamott/web/commit/d01809eba0170fb3f143e754e4f0fa14a5056a1a))

### API contracts

**New**

- admin: Node https_only, DNS sync reports removed redirects and standard ports ([90d2a57](https://github.com/bitstreamott/spec/commit/90d2a57c2b3fd4025b2ab0e93877f153fb37e3e6))


## v0.1.1 (2026-12-04)

Changes since v0.1.0.

### Panel and servers

**New**

- Restart and reboot nodes, capacity counts real memory use and keeps free room, setup cleans old Cloudflare records, fix local database detection

### Web panel

**New**

- Restart and reboot nodes, live setup console, domains confirmed after save, wizard text and Cloudflare cleanup, firewall step after Cloudflare ([c7f217b](https://github.com/bitstreamott/web/commit/c7f217b809cef4672a36b8da09c3bc7a84ab424e))

### Installer

**New**

- deploy: Node reboot helper, install banner, fix local database port on later runs, quiet wizard output ([1e47380](https://github.com/bitstreamott/bitstream/commit/1e473808ca270352fda38a7f86a46832919e3d25))

### API contracts

**New**

- admin: Restart and reboot nodes, Cloudflare records setup removes, real memory use in capacity and processes ([49fe601](https://github.com/bitstreamott/spec/commit/49fe6017ef45f86aeeec5c1ca09396ccb5594396))


## v0.1.0 (2026-12-04)

Changes since v0.0.3.

### Panel and servers

**New**

- control: One port pair 2082 and 2083 under the access code, Cloudflare only firewall, SSL Full (strict) and Global API Key, restart services and reboot from the panel

### Web panel

**New**

- Panel under its access code, console for setup steps, restart services and reboot, Cloudflare Global API Key ([ef038ad](https://github.com/bitstreamott/web/commit/ef038ade464a530e52a7cee4eadc6c80a7e994a6))

### Installer

**New**

- deploy: Ports 2082 and 2083, Cloudflare only firewall, fix control.env read on install, Global API Key ([e05b262](https://github.com/bitstreamott/bitstream/commit/e05b2625053e8cb9f9952aac791e83343bfbe77c))

### API contracts

**New**

- admin: Host services and reboot, panel only by domain, Cloudflare Global API Key ([ce66c90](https://github.com/bitstreamott/spec/commit/ce66c9083d05ddf858cff24fa4b589aa1325d558))


## v0.0.3 (2026-12-04)

Changes since v0.0.2.

### Panel and servers

**New**

- dashboard: Warn at 80 % of a server's viewer limit or measured upload
- capacity: Port speed of the plan, memory over CPU, panel reserve, 1 Gb/s when unknown
- security: Database access by single IP, peer login, Redis password, panel only by domain, emergency access, panel on 4580

**Fixed**

- release: Pack bs-provision.sh in bitstream-deploy.tar.gz, the setup wizard runs it

### Web panel

**New**

- dashboard: Warnings at 80 % of a server's viewers or upload ([f321f9c](https://github.com/bitstreamott/web/commit/f321f9c7f7f4dcb3c9fc3cd8de6762d904446278))
- capacity: Port speed of the plan, estimate notice, disk free of total; open in English ([b25d116](https://github.com/bitstreamott/web/commit/b25d116a54d5f1fe2fa7c16531986d643772f416))
- security: Database and Redis page, panel only by domain, dev proxy on 4580 ([eb5ffe8](https://github.com/bitstreamott/web/commit/eb5ffe893e7f041200b09aa375be75b413811714))

### Installer

**New**

- install: Update system packages first, accept Ubuntu 26.04 (not tested yet) ([8e74e3f](https://github.com/bitstreamott/bitstream/commit/8e74e3fc73a7c8625ea512cb61e8532af9a06b94))
- install: Show the system update, drop the tunnel tip, --port-mbps for nodes ([c5b9d87](https://github.com/bitstreamott/bitstream/commit/c5b9d8753b3c9caf4c5e303b0a2083b2a92018bb))
- deploy: Bs-access for emergency panel access, panel on 4580, PostgreSQL on 12458 and peer login for new installs, restore bs-lockdown.sh ([c44b91d](https://github.com/bitstreamott/bitstream/commit/c44b91dc8d283645009ad5c4e641f2d607bdb628))

### API contracts

**New**

- admin: Database and Redis security endpoints, panel only by domain setting ([2edb3d7](https://github.com/bitstreamott/spec/commit/2edb3d79aa29a8a6ee9430d11ac49403bd745422))

**New**

- nodes: Port speed of the hosting plan, disk total, capacity as an estimate ([d6e6ab8](https://github.com/bitstreamott/spec/commit/d6e6ab8bb29ac99e1ee0e2423c2c6f747b4cf244))

**New**

- dashboard: Warn when a server nears its viewer limit or upload ([e93a9c2](https://github.com/bitstreamott/spec/commit/e93a9c29bd4fb7d650e55fff62bbdd95b14a8fe4))


## v0.0.2 (2026-12-04)

Changes since v0.0.1.

### Panel and servers

**New**

- license: Activate panels with a key from bitstreamott.com/get-license
- nodes: Find and stop ffmpeg processes no node runs
- lines: Telegram contact on lines, searchable
- lines: Database column for the Telegram contact
- setup: Setup helper and panel setup mode
- nodes: Capacity test fills each server's viewer limit

**Fixed**

- clientapi: Live links have no extension unless output asks for one
- sshinstall: Check root access before uploading anything
- node: Absolute symlinks inside a media root play again, a cancelled VOD job always says stopped
- build: Scripts are executable

### Web panel

**New**

- setup: Install the database, streaming and firewall from the setup wizard ([f5ac0be](https://github.com/bitstreamott/web/commit/f5ac0be55e2451c92dca774c4f987bca6a36a47b))
- setup: Language first, then a server test that shows how much it can take ([007738e](https://github.com/bitstreamott/web/commit/007738e69e4596150f82cf28665cc28b9a01dcf3))

### Installer

**New**

- install: Install with one command, finish in the setup wizard ([6c0f93a](https://github.com/bitstreamott/bitstream/commit/6c0f93a73d3788875873cecaf379bbdcee18d438))

**Fixed**

- compose: Drop the license skip, it only works in test builds ([dfec4cd](https://github.com/bitstreamott/bitstream/commit/dfec4cddbf0f1f20f6f13f27ed79ba71c30ff008))
- deploy: Scripts are executable ([e8137f2](https://github.com/bitstreamott/bitstream/commit/e8137f23902f20b950683c92e3a60c846db7e9ed))

### API contracts

**New**

- nodes: Capacity test for each server ([2568a2d](https://github.com/bitstreamott/spec/commit/2568a2d223d7e42c5764725215b8a8815b8f2695))

**New**

- admin: Setup steps run by the setup helper ([18b0765](https://github.com/bitstreamott/spec/commit/18b07650da6aad2ed08b21872efd6f1572cd739c))

**New**

- admin: License key in setup and license activation ([f3668b4](https://github.com/bitstreamott/spec/commit/f3668b446ba35736df5ed520329b755a86345a42))


## Unreleased

- Releases move to github.com/bitstreamott/bitstream. The installer downloads
  the binaries, the panel and the deploy files from GitHub Releases and checks
  them against `SHA256SUMS`. New options: `--version`, `--repo`, `--dry-run`.
- Docker images move to `ghcr.io/bitstreamott/{control,node,license}`.
- The public repositories are licensed under the GNU AGPL v3.0 only.
