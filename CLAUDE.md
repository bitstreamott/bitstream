# CLAUDE.md (bitstreamott/bitstream, public)

The repo a person installs from: README, `deploy/install.sh`, `deploy/systemd`,
`deploy/ffmpeg`, `deploy/ffmpeg-manifest.json`, `deploy/compose`, `deploy/helm`.
Workspace layout: see `../CLAUDE.md`.

- Binaries only come from GitHub Releases, published by the core release workflow (`../core/docs/RELEASING.md`). Never commit binaries, `dist/`, or env files (examples end in `.example`).
- `deploy/` is packed into the `bitstream-deploy.tar.gz` release asset by `../core/deploy/build.sh`, so installer and units always match the binaries of the same release.
- Check the installer with `bash -n deploy/install.sh` and `deploy/install.sh --dry-run --role both`.
- User-facing text: plain human language, short sentences, no em dashes. ffmpeg is copy-only.
- License: AGPL v3 only (`LICENSE`); binary terms in `TERMS.md`.
