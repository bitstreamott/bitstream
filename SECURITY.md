# Security

## Reporting a vulnerability

Please do not open a public issue. Use **Security, Report a vulnerability**
on this repository (GitHub private vulnerability reporting). That reaches the
team for every Bitstream repository, including the private core.

Include what you found, how to reproduce it and the version (the release
tag). We answer within 7 days and tell you when a fix is released.

## Supported versions

Only the latest release gets security fixes. Update by running the installer
again: it keeps your data and config.

## Verifying downloads

Every release has a `SHA256SUMS` file. The installer checks each download
against it. By hand: `sha256sum -c --ignore-missing SHA256SUMS`.
