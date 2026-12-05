# Changelog

Notable changes to the Bitstream releases. Versions follow the tags in
bitstreamott/core, published as Releases here.

## v0.3.0 (2026-12-05)

Changes since v0.2.0.

### Panel and servers

**New**

- Raw access log and PostgreSQL log, LLOD with ffmpeg, client_url from the domains plan, streaming proxy kept from setup
- node: Fingerprint draws a text on one live viewer for 10 seconds, as XC_VM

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

**New**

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
