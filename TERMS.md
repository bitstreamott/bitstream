# Bitstream Terms of Use

Last updated: 2026-11-29

These terms explain what you may and may not do with Bitstream. By downloading,
installing or using Bitstream you accept them. If you do not accept them, do not
use Bitstream.

## 1. What these terms cover

Bitstream is made of two kinds of software:

| Part | Where it lives | License |
|---|---|---|
| **Open source parts**: installer and deploy files, web panel, documentation, API contracts | Public repositories at [github.com/bitstreamott](https://github.com/bitstreamott) (`bitstream`, `web`, `docs`, `spec`) | The `LICENSE` file of each repository (GNU AGPL v3.0 only, unless that file says otherwise) |
| **Closed parts**: the compiled services `bs-control`, `bs-node`, `bs-edge` and `bs-license` | Only as binaries in the [Releases](https://github.com/bitstreamott/bitstream/releases) of this repository. Their source code is private. | These terms |

For the open source parts, their own license comes first. Nothing in these terms
takes away a right that license gives you. Sections 3 to 12 apply to the closed
parts and to Bitstream as a whole service.

## 2. Copyright and ownership

Bitstream, including the closed binaries, their source code, the design of the
panel, the documentation, the name "Bitstream" and the Bitstream logo, is
copyright © 2026 the Bitstream authors (bitstreamott). All rights not given to
you in these terms or in an open source license are reserved.

You get a license to use Bitstream. You do not buy it, and you get no ownership
of it.

## 3. What you may do

As long as you follow these terms, you may, at no cost:

- **Install and run** the binaries on as many servers as you want.
- **Use Bitstream commercially**, for example to run your own streaming service
  and charge your own clients for it.
- **Create any number** of lines, channels, movies, series, resellers and nodes.
  Bitstream has no usage limits.
- **Configure and automate** Bitstream through its panel, its admin API and its
  plugin system.
- **Modify the open source parts** (for example the web panel) under their own
  license, including changing its look for your own service.
- **Make backups** of the binaries for your own use.
- **Publish** honest reviews, benchmarks and tutorials about Bitstream.

## 4. What you may not do

You may not, and may not help or allow anyone else to:

1. **Sell, rent, lease, sublicense or redistribute the closed binaries**, alone
   or bundled with other software, hardware or services, including "preinstalled"
   or "managed panel" offers that hand the binaries to someone else. Each server
   must get the binaries from the official Releases. Offering your own streaming
   service to your clients is allowed.
2. **Present Bitstream as your own product**, or remove or change the copyright
   notices, the license notices or the "Bitstream" attribution in the software.
3. **Reverse engineer, decompile or disassemble** the closed binaries, or try to
   rebuild their source code, except where the law allows it even though a
   contract says otherwise.
4. **Modify or patch the closed binaries**, or build tools that do.
5. **Bypass, disable or fake the license system**, including pointing a panel at
   a license server other than the official one, sharing or reusing license keys
   across panels, or faking the answers of the license server.
6. **Attack or overload** the license server, the GitHub repositories or any
   other Bitstream service, or use them in a way that harms other users.
7. **Use Bitstream for illegal purposes**, including streaming, selling or
   distributing content you do not have the rights to (see section 5).
8. **Use Bitstream to remove or get around DRM** or any other technical
   protection of content.
9. **Use the name "Bitstream" or the Bitstream logo** in a way that suggests your
   product or service is made, endorsed or supported by the Bitstream authors
   (see section 7).

## 5. Content and copyright of what you stream

Bitstream is software only. It does not come with any channels, movies, series,
playlists, EPG data or other content, and the Bitstream authors do not provide,
host, choose, check or control any content you use with it.

- **You are fully responsible for the content** you add, stream, sell or share
  with Bitstream, and for your clients and resellers.
- **You must hold all rights and licenses** needed for that content in every
  country where you offer it, including rights from broadcasters, studios, sports
  leagues and collecting societies.
- **Pirated content is forbidden.** Restreaming third-party TV channels, IPTV
  lists or paid services without permission is a breach of these terms.
- **You must follow the law** in every country where you or your clients are,
  including copyright, consumer protection, data protection and tax law.
- The Bitstream authors may act on reports of illegal use, for example by
  revoking the license key of the panel involved (see section 6).

## 6. License key

- **The license key is free.** The setup wizard asks the official Bitstream
  license server (`license.bitstreamott.com`) for a key, and setup does not
  finish without one. This address is fixed in the software and cannot be
  changed.
- **What the panel sends:** a random panel ID, the panel address, the Bitstream
  version, and an email address only if you type one. No content, client data,
  passwords or viewing data is sent.
- **Revocation.** The Bitstream authors may revoke a key for abuse, illegal use,
  or a breach of these terms. A revoked panel cannot create new lines or new
  channels. Lines and channels that already exist keep working, so your clients
  are not cut off without warning.
- **Offline is fine.** A panel that cannot reach the license server for a while
  keeps working as before.
- Keys are personal to one panel. You may not sell or transfer them.

## 7. Trademarks

"Bitstream" and the Bitstream logo identify this project. You may use the name
to say, truthfully, that your service runs on Bitstream, or to refer to it in
reviews, tutorials and comparisons. You may not use them as the name or logo of
your own product, service, company or domain, or in a way that could confuse
people about who made or supports your service.

## 8. Third-party software

Bitstream uses third-party software, such as ffmpeg (downloaded separately by
the installer), PostgreSQL, Redis and open source Go and JavaScript libraries.
Each one keeps its own license, and you must follow those licenses too. These
terms give you no rights over third-party software.

## 9. No warranty

Bitstream is in beta and is provided **"as is" and "as available"**, without any
warranty of any kind, express or implied, including warranties of
merchantability, fitness for a particular purpose, non-infringement, uptime or
freedom from errors. You use it at your own risk. Test it before you rely on it,
and keep your own backups.

## 10. Limitation of liability

To the maximum extent the law allows, the Bitstream authors are not liable for
any damages of any kind arising from Bitstream or these terms, including lost
profits, lost revenue, lost data, service outages, claims from your clients or
resellers, or claims about content you streamed. Bitstream is free, and you
accept this limit as part of getting it for free. Some countries do not allow
some of these limits, in which case they apply only as far as the law allows.

## 11. Indemnity

You agree to defend and hold harmless the Bitstream authors against any claim,
loss or cost (including reasonable legal fees) that comes from your use of
Bitstream, the content you stream, your clients or resellers, or your breach of
these terms or of the law.

## 12. Ending these terms

Your rights under these terms end automatically if you break them. When they
end, you must stop using the closed binaries and delete them. The Bitstream
authors may also revoke your license key (section 6). Sections 2, 4, 5 and 9 to
13 stay in force after the end.

## 13. Changes and general terms

- These terms may be updated. The new version is published in this file with a
  new date, and applies to releases published after that date. Keep using a
  release under the terms that came with it, or update and accept the new ones.
- If a part of these terms cannot be enforced, the rest stays in force.
- Not enforcing a part of these terms right away does not mean giving it up.
- These terms, together with the open source licenses in section 1, are the
  whole agreement about Bitstream.

## Contact

Questions about these terms, licensing or reports of illegal use: open an issue
at [github.com/bitstreamott/bitstream](https://github.com/bitstreamott/bitstream/issues).
