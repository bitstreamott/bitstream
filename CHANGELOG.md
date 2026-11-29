# Changelog

Notable changes to the Bitstream releases. Versions follow the tags in
bitstreamott/core, published as Releases here.

## Unreleased

- Releases move to github.com/bitstreamott/bitstream. The installer downloads
  the binaries, the panel and the deploy files from GitHub Releases and checks
  them against `SHA256SUMS`. New options: `--version`, `--repo`, `--dry-run`.
- Docker images move to `ghcr.io/bitstreamott/{control,node,license}`.
- The public repositories are licensed under the GNU AGPL v3.0 only.
