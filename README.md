# Bitstream

**English** | [Português](README.pt-BR.md) | [Español](README.es.md)

Bitstream is a panel to run IPTV and streaming: live channels, movies, series,
radio, lines, resellers and streaming servers (nodes). Players connect
through an Xtream compatible API.

## Install

On a fresh server, as root:

```bash
curl -fsSL https://raw.githubusercontent.com/bitstreamott/bitstream/main/deploy/install.sh | sudo bash -s -- --role both
```

The installer downloads the binaries and the panel from the
[Releases](https://github.com/bitstreamott/bitstream/releases) of this
repository and checks each file against the release `SHA256SUMS`. Use
`--version v1.2.0` for a given release and `--dry-run` to print the URLs it
would fetch, without changing anything. `--role control`, `--role node` and
`--node --join <token> --control <url>` keep the panel and the streaming
servers apart. See every option with `--help`.

## Requirements

- Ubuntu 22.04, Ubuntu 24.04 or Debian 12, on amd64 or arm64. Tested end to end on Ubuntu 24.04.
- Root access and internet on the server.
- A domain on Cloudflare and an API token (Zone:Zone:Read and Zone:DNS:Edit) for the setup wizard.

## Links

- Docs: https://bitstreamott.github.io/docs/ ([install tutorial](https://bitstreamott.github.io/docs/tutorials/install))
- Web panel (open source): https://github.com/bitstreamott/web
- API contracts: https://github.com/bitstreamott/spec
- Examples: `deploy/compose` (Docker Compose, images on `ghcr.io/bitstreamott`) and `deploy/helm` (Kubernetes, control only).

## How releases are made

Bitstream lives in five repositories under [bitstreamott](https://github.com/bitstreamott):
`bitstream` (this one: installer, examples, releases), `web`, `docs`, `spec`
(public) and `core` (the Go services, private). A release starts with a tag
in core. Its CI builds `bs-control`, `bs-node` and `bs-license` for
linux-amd64 and linux-arm64, the panel from a pinned web tag, writes
`SHA256SUMS` and publishes everything as a Release here, plus images on
`ghcr.io/bitstreamott/{control,node,license}`. Binaries are never committed
to any repository. Changes are listed in [CHANGELOG.md](CHANGELOG.md).

## License

The code in this repository is under the GNU Affero General Public License v3.0 only (see [LICENSE](LICENSE)).
The release binaries follow the terms in [TERMS.md](TERMS.md).
