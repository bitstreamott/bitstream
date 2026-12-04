# Changelog

Notable changes to the Bitstream releases. Versions follow the tags in
bitstreamott/core, published as Releases here.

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
