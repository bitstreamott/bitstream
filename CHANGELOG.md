# Changelog

Notable changes to the Bitstream releases. Versions follow the tags in
bitstreamott/core, published as Releases here.

## v0.8.0 (2026-12-30)

Changes since v0.7.1.

### Panel and servers

**New**

- The 10 users with the most connections of a VOD login
- Statistics of a client: traffic, time online, engagement and chance of renewal
- Pricing tool, what each client and distributor plan costs and should sell for
- Pricing asks how many active clients an app bundle covers and shows its cost per end client
- Distributor prices follow the peak of each account, at least 80% of the plan
- Who uses a VOD login shows all that each user has in use, channels too

**Fixed**

- A line above its limit is cut within seconds, and a panel restart no longer counts viewers twice
- Shorter list of who uses a VOD login

### Web panel

**New**

- The 10 users with the most connections of a VOD login ([b73a62e](https://github.com/bitstreamott/web/commit/b73a62e894cb68f8b0f8c89436d84dd4f7590f3b))
- Statistics of a client: traffic, time online, engagement and chance of renewal ([3dc33a8](https://github.com/bitstreamott/web/commit/3dc33a86c7d2ec9ffda0357631ca91da5a31fffc))
- Pricing tool, what each client and distributor plan costs and should sell for ([16d0cab](https://github.com/bitstreamott/web/commit/16d0cab7906d9f3570121008b0b085dc4b4e7da0))
- Pricing asks how many active clients an app bundle covers and shows its cost per end client ([b8c6f7d](https://github.com/bitstreamott/web/commit/b8c6f7dcdb062e4f1f1ad16a4d0056c10f51b62a))
- Distributor prices follow the peak of each account, at least 80% of the plan ([4e6bca5](https://github.com/bitstreamott/web/commit/4e6bca50e1e476eb40a1fb2deba6fb306001b9bb))
- Use spec v0.77.0 ([19071c8](https://github.com/bitstreamott/web/commit/19071c8f3ffc8df21aae51e4e57f5df0f74aa804))
- Who uses a VOD login shows all that each user has in use, channels too ([e9df17c](https://github.com/bitstreamott/web/commit/e9df17c005d337d73baa4d5a0f1d87bfc364d911))
- Use spec v0.78.0 ([54f8619](https://github.com/bitstreamott/web/commit/54f86195e3a9406d38c3837da08be50db81fb9e8))

**Fixed**

- The lost password page names the command that exists ([4cd6a49](https://github.com/bitstreamott/web/commit/4cd6a4961686c43418998d49679b9466c9caa03d))
- Shorter list of who uses a VOD login ([b4106e9](https://github.com/bitstreamott/web/commit/b4106e92fcd300cad62f37deda7d94c82cf1b338))

### Installer

**New**

- Bs-access password gives an admin who lost the password a temporary one ([0152c98](https://github.com/bitstreamott/bitstream/commit/0152c9882b8ae516a1816d4e73c202f19d09c159))

### API contracts

**New**

- The 10 users with the most connections of a VOD login ([70370a4](https://github.com/bitstreamott/spec/commit/70370a4d9bec242d16cfc0f874c3bfa605a73d00))
- Statistics of a client: traffic, time online, engagement and chance of renewal ([286e8c1](https://github.com/bitstreamott/spec/commit/286e8c1789bf23f2efda61e95b4c7ac58f3b2ab3))
- Pricing tool, what each client and distributor plan costs and should sell for ([54c19cf](https://github.com/bitstreamott/spec/commit/54c19cfc27588b559f03d03785eaa2ca03534b69))
- Pricing asks how many active clients an app bundle covers and shows its cost per end client ([fa19712](https://github.com/bitstreamott/spec/commit/fa19712fa0ddb7c83bf0718c37fb143493beb0a2))
- Distributor prices follow the peak of each account, at least 80% of the plan ([cd7bdf7](https://github.com/bitstreamott/spec/commit/cd7bdf71e030a5b77f52286932143aea5b022449))
- Who uses a VOD login shows all that each user has in use, channels too ([240d13b](https://github.com/bitstreamott/spec/commit/240d13b216c0bc0e2c8ea7dfe0c538545a9b2e19))

**Fixed**

- Shorter list of who uses a VOD login ([83a52b5](https://github.com/bitstreamott/spec/commit/83a52b5e5e5e5c06988303d9f3641c41fa340cbe))

### Docs

**New**

- How to get back in after losing the admin password ([61b8481](https://github.com/bitstreamott/docs/commit/61b848142b11b7832ef91b811d109bdc3c2b139e))


## v0.7.1 (2026-12-29)

Changes since v0.7.0.

### Web panel

**New**

- Notice videos, a generator and the choice per channel ([1f13253](https://github.com/bitstreamott/web/commit/1f13253aa1ae2b7bf52552a2eb8078822920dc14))

**Fixed**

- Panel uses the contract v0.76.0 ([05c4199](https://github.com/bitstreamott/web/commit/05c4199535866f31f926430dfb653a27c7f189c9))

### API contracts

**New**

- Notice videos ([e6f54d1](https://github.com/bitstreamott/spec/commit/e6f54d1b7bcd1952a7d54f9d5668ed4cf9f87861))

**Fixed**

- Size of the glow layer of a notice video ([9cce785](https://github.com/bitstreamott/spec/commit/9cce785d3632f27846913577e8611b86e61eeca8))


## v0.7.0 (2026-12-29)

Changes since v0.6.0.

### Panel and servers

**New**

- Restore a backup on another server with only the license key
- Any panel restores a backup with nothing but the file
- Each channel can use its own FFmpeg version, and the panel installs more versions on a server
- Scheduled restart per channel, with a queue and an FFmpeg process swap that keeps viewers connected
- Search channels by the source they use now, and count viewers of both versions during a gradual update
- A movie or episode source that fails a viewer is logged with the reason
- Adding a server checks it, installs it, creates its domains and tests it before viewers go there
- New servers go behind the Cloudflare proxy by default
- A new address keeps the old one working, and domains of every Cloudflare account are used where they are
- Several logins of one VOD source, movies move to the next one when connections run low
- A VOD login can be saved without a test when the provider does not answer
- Allow -allowed_extensions and -extension_picky in the channel's FFmpeg input options
- HLS sources play one quality, with a choice of quality and audio
- HLS sources with unusual segment names get their FFmpeg options from the source test
- Notice videos, stored designs and uploads, and the choice per panel and channel
- Notice videos are encoded on a server
- A channel off the air shows its notice video and returns on its own
- Banned, expired and kicked viewers see a notice video
- Built-in notice videos, and a kicked HLS player no longer takes the connection back

**Fixed**

- Testing a DASH source goes through the proxy set on it
- A slow playlist download no longer holds the panel for 90 seconds when it restarts
- A client whose plan ends while watching is disconnected within a minute
- An https source works through a proxy, in the source test and on air
- The channel search finds any part of the source host
- A source is tested on the server of its channel, with the FFmpeg version of the channel
- Show the time on air of channels still played by the old bs-node during a gradual update
- Say when a VOD source blocks the address of the server
- A direct VOD viewer counts once per title and keeps its login
- The source test (ffprobe) uses the FFmpeg input options of the channel
- Notice videos after a zap, on older servers, for restreamers and on slow sources

### Web panel

**New**

- Backups need no key file, only the license key ([cac2548](https://github.com/bitstreamott/web/commit/cac2548f36b2a753dd161ec74e49beb663cb8534))
- Backups need no password and no key ([37082a9](https://github.com/bitstreamott/web/commit/37082a97bd00c10424258340bf9619a297a4ad82))
- FFmpeg version per channel, install FFmpeg versions on the server page ([2d26720](https://github.com/bitstreamott/web/commit/2d26720ba77ff0fc1cf80045991e899e13bc9d58))
- Search channels by name or source address (contract v0.67.0) ([9a1c488](https://github.com/bitstreamott/web/commit/9a1c488e351502246599d40d530b093076c18477))
- Logs has a tab with the movies and episodes whose source failed (contract v0.68.0) ([e21a0e0](https://github.com/bitstreamott/web/commit/e21a0e0d694d6c750f3bc7dcd5d371461f20b6f7))
- Add a server with its address and login, the panel does the rest ([4095016](https://github.com/bitstreamott/web/commit/4095016368e5a8a4d59487892b59fd0c4742718d))
- Add server hides the IP of the server by default (orange cloud) ([61bcc7d](https://github.com/bitstreamott/web/commit/61bcc7d992cb756e1c6e4faa97b414a85f8c73a1))
- Domains screen shows each address, if it works and one button to change it ([6fb4ed8](https://github.com/bitstreamott/web/commit/6fb4ed88019f756b5296440ac9db98165a186438))
- VOD multi account page in Tools ([31469f1](https://github.com/bitstreamott/web/commit/31469f1ee534c9018f8e317162fb9545d5af5fe8))
- A VOD login can be saved without a test when the provider does not answer ([9632426](https://github.com/bitstreamott/web/commit/9632426983d68337a23de98d8efeaa36bda4cf6f))
- Choose the quality and the audio of an HLS source ([f2c041a](https://github.com/bitstreamott/web/commit/f2c041a253390daa35e313ab135363371fdbfeb8))
- The source test fills in the FFmpeg options for unusual HLS segment names ([757160a](https://github.com/bitstreamott/web/commit/757160a183a0e7073cf5f32d6db384356ad8f59f))

**Fixed**

- Russia is no longer drawn across the whole viewers map ([11738a8](https://github.com/bitstreamott/web/commit/11738a822f674478f98b0250f25fcd06d4da8fde))
- The servers list no longer breaks its texts into several lines ([6a19941](https://github.com/bitstreamott/web/commit/6a19941786aafe3b1336a104323ae58087112a15))
- A source is tested on the server chosen for the channel (contract v0.69.0) ([08a74d1](https://github.com/bitstreamott/web/commit/08a74d17910c7b15d5e838163e711b9d3eec0096))
- Adding a server no longer asks to compare the SSH key, and shows only the domains in Cloudflare ([8e8756f](https://github.com/bitstreamott/web/commit/8e8756f3401c87d09f2d20ea1e8b8a63d1ae40ca))
- Type of the new permissions box ([02bb14e](https://github.com/bitstreamott/web/commit/02bb14e434746c323c8ab87c8572b7ff2acf39e0))
- The apps address is called Apps DNS ([019678f](https://github.com/bitstreamott/web/commit/019678f8136fd9ea9ece3dc5f5f4e78fa2130c07))
- The domains menu is called Domains and Cloudflare ([7c904ae](https://github.com/bitstreamott/web/commit/7c904aea48a12fe9e474493003b9f311d44259a8))
- Say when a VOD source blocks the address of the server ([7b46169](https://github.com/bitstreamott/web/commit/7b46169a2d1e9cead0dec48d178c6c4c591fff0e))

### Installer

**New**

- Other FFmpeg versions can be installed from the panel ([247dacc](https://github.com/bitstreamott/bitstream/commit/247dacc462439ed38faeb17aad11ee46e1d20701))
- Button to join the Telegram group ([4f5e01f](https://github.com/bitstreamott/bitstream/commit/4f5e01f60425e705976b6134b3b81ae6d57950ed))
- The ffmpeg helper can remove a version ([39f781a](https://github.com/bitstreamott/bitstream/commit/39f781a9ad02649ae943f0780cfc5377e4d23fee))

### API contracts

**New**

- Backups open with the license key ([0c70c3a](https://github.com/bitstreamott/spec/commit/0c70c3ae60c5cab6b78173e6c5b8778bc2f54a49))
- Any panel opens a backup with nothing but the file ([ae70447](https://github.com/bitstreamott/spec/commit/ae704470aa469bd971539136330c1c937d68ef9e))
- FFmpeg version per channel and installing versions on a server ([c6c5ab4](https://github.com/bitstreamott/spec/commit/c6c5ab4fb6838c5a2bf1f9cc733b3aea8dc8a972))
- Restart many channels by id or category, filter channels by viewers ([67db85e](https://github.com/bitstreamott/spec/commit/67db85e4268b33895f9206ec491f38d22336a713))
- The channel search also finds channels by the address of their source ([f7e457e](https://github.com/bitstreamott/spec/commit/f7e457e646b3978623771416f8f9339fdd879e45))
- The channel search matches any part of a source host; log event client.vod_fail ([8059d17](https://github.com/bitstreamott/spec/commit/8059d1794aad61af2c50c22571f6d4764c94cb4d))
- A source test says which server ran it, and node_offline when the server of the channel is off ([3fcdede](https://github.com/bitstreamott/spec/commit/3fcdedefd9a780872d3bf6bfb4cbcb6a25c2c1db))
- Check a server over SSH and follow its setup (DNS, certificates, outside test) ([5cea6d7](https://github.com/bitstreamott/spec/commit/5cea6d783f20e4ddd63e70ea572cbd32d55fdd96))
- New servers hide their IP behind Cloudflare by default ([8157d59](https://github.com/bitstreamott/spec/commit/8157d592d69a7225fbe4fdc63f6059fdd35d1e5d))
- Several logins of one VOD source ([7a97121](https://github.com/bitstreamott/spec/commit/7a97121313f24bb8874bd6fda6dc0058c5aa2005))
- A VOD login can be saved without a test when the provider does not answer ([69bb584](https://github.com/bitstreamott/spec/commit/69bb584905f11de5cbc5bacd52bd8bd0db391285))
- Qualities and audio tracks also for HLS sources ([9c5926c](https://github.com/bitstreamott/spec/commit/9c5926c159b64ee362464e41a93a7dd94e92a278))
- The source test says which input options the source needs ([8b43d4a](https://github.com/bitstreamott/spec/commit/8b43d4a86cf3f3cd3b36f83e9dba976f01196839))

**Fixed**

- Name the block of the server address when adding a VOD login ([2b44801](https://github.com/bitstreamott/spec/commit/2b4480196fb0788ff6950a24c5ad79ff083b3df0))


## v0.6.0 (2026-12-26)

Changes since v0.5.0.

### Panel and servers

**New**

- Live connections filter by line kind (restreamer or end client) and by state
- The home page lists dead channels, unstable channels and outages of the last 6 hours
- Channel health page with the likely cause, providers, falls over time and AI analysis
- The panel lists the clients that keep freezing, with the likely cause, their apps and TVs and AI analysis
- Each drop of a freezing client shows what was recorded at that moment, and the node measures how live playback went
- Servers update without cutting viewers, two versions run while they move over
- A newer server version takes the place of one that still waits, or is kept until the update in progress ends
- Live format per client, and an automatic mode that tries HLS on apps that keep reopening in TS
- Apps that keep reopening live TS can get empty packets while the channel is silent, taken away when it does not help
- The next server version can start its update by itself, once
- Watch a channel in the panel, through the panel login
- Live connections say which lines feed other panels, no tip about panel proxies when there are none
- Sources keep the DASH qualities found by the last test
- Choose the audio track of a DASH source; a broken subtitle no longer stops the channel
- A DASH source plays one video and one audio, or no sound when the audio is off
- Top 10 channels, movies and series by period, cached in Redis
- The panel finds new versions on GitHub and updates itself, viewers stay connected
- Automatic backups are also sent to S3, SFTP, Google Drive, OneDrive or Dropbox

**Fixed**

- A port speed typed in the panel is no longer dropped by the node's next inventory report
- New LG TVs no longer go black every few seconds on live TS, a second look at the channel does not cut the player
- During a server update, domains that force https send viewers to the new version over https
- During a server update both versions keep the certificates of the server
- The dashboard no longer warns about channels on the panel machine
- The source test shows the bitrate of the best quality of a DASH source
- A DASH channel shows its picture size to viewers who join later
- A DASH source with long segments no longer falls behind
- Channels show the source in use during a gradual update, also after a disabled source

**Faster**

- The restream detection no longer compares every connection of an IP with each other

### Web panel

**New**

- Live connections page filters by line type (restreamer or end client) and by state ([02fab40](https://github.com/bitstreamott/web/commit/02fab4093bdfdc0a1065664ffa5ca2d391635a37))
- The home page lists dead channels, unstable channels and outages of the last 6 hours ([8a98e6c](https://github.com/bitstreamott/web/commit/8a98e6cdcc5d6a31ab061ea284a04a31f2eacd1f))
- Channel health page with the likely cause, providers, falls over time and AI analysis ([1fa0c30](https://github.com/bitstreamott/web/commit/1fa0c305b4581e4780944f609c87fb9dbf757404))
- Freezing clients on the home page and on their own page, with the likely cause, apps and TVs, and AI analysis ([4d9a447](https://github.com/bitstreamott/web/commit/4d9a447a90d463c04edbc1beb827e85df3c59876))
- Freezing clients open to each drop, with its time, app, channel and what happened ([42f9c2c](https://github.com/bitstreamott/web/commit/42f9c2cc3032792980a2e6dc147db0faf70e09a5))
- Gradual server update on the server page, with progress and a time for the last viewers ([21940fb](https://github.com/bitstreamott/web/commit/21940fb0e388389c9aed7768690b1853c16bf861))
- Gradual server update has one option with a final time you can set ([d7b39d7](https://github.com/bitstreamott/web/commit/d7b39d79ddfd0bc682aaa6201411d299819561b9))
- Live format on the client page, with the apps that were tried in HLS ([99a8eb4](https://github.com/bitstreamott/web/commit/99a8eb44bf08bee005c3f154d9cbcced15292679))
- Setting to keep the connection of an app during channel pauses ([bfa546b](https://github.com/bitstreamott/web/commit/bfa546b6fc9e0d45e1fd1abdeacd9662c68fde07))
- Floating channel player, channel guide by day, simpler channel list ([2fda8ce](https://github.com/bitstreamott/web/commit/2fda8ceffb72553b984bd22d4c8b0f8812ba0a2c))
- Channel health and freezing clients are one screen with two tabs ([8b354d7](https://github.com/bitstreamott/web/commit/8b354d7e1e1a80b2dd51ed021e007859c3ef2f39))
- Long connections in orange and purple, lists open with the last sort used ([eb348b4](https://github.com/bitstreamott/web/commit/eb348b40c1bc1d34f610b432799fb056a80f616b))
- Compact choice of qualities for DASH sources ([5c65741](https://github.com/bitstreamott/web/commit/5c65741bb8f9ea0368c92dda76b779abd3a407e6))
- A protected DASH source shows its qualities and says it will not play ([b054ebe](https://github.com/bitstreamott/web/commit/b054ebe75655e43e6e057ac9618de1b0f92160b6))
- The dashboard numbers and alerts share one card, alerts are smaller and below ([1369d9c](https://github.com/bitstreamott/web/commit/1369d9cfbaf310e99ec1d198c903e06ca2607ce9))
- Choose the audio track of a DASH source ([e553771](https://github.com/bitstreamott/web/commit/e55377116b8804d82e262b2a90a5d44d3ccf6e34))
- Video, audio and subtitle lists side by side on DASH sources, with audio off ([8cd7fad](https://github.com/bitstreamott/web/commit/8cd7fad2f2f101d1a60d4d0fc3ced039cbc4945c))
- Logs of one client: connections, events, IPs, changes, credits and detections, from the client page and the list ([e811916](https://github.com/bitstreamott/web/commit/e811916618abc02de5a47f06ce67daa13804ea62))
- Client logs open inside the client page, starting with the live connection time ([991edc9](https://github.com/bitstreamott/web/commit/991edc99dc05d22a8ec956cd321142c3b51dfb74))
- Top 10 channels, movies and series, with 1 and 3 day periods ([430ea29](https://github.com/bitstreamott/web/commit/430ea29ea9bc56b9751e9340ad226aec572d8f93))
- The dashboard says when a new version is out and updates the panel ([158ea12](https://github.com/bitstreamott/web/commit/158ea12cf9719a6f12a3bd8de18da38bd2c1516b))
- Up to 3 places outside the server for the automatic backups ([45b8f7e](https://github.com/bitstreamott/web/commit/45b8f7ed6a0f1a31537d6f1222df8c0bc8aa185e))

**Fixed**

- Cache flush names the catalog target as channels, movies, series and bouquets ([6df74ce](https://github.com/bitstreamott/web/commit/6df74cee466a1bed844348db0d22810f589a51d2))
- Node port speed saves on its own once typing stops ([ce7b68b](https://github.com/bitstreamott/web/commit/ce7b68b557d9d28c493ee176159f822f104372a2))
- The home card Online clients counts unique clients, with the connections below ([3c3dcaf](https://github.com/bitstreamott/web/commit/3c3dcafaa5a0d4996badfd5d6916df5903e41b89))
- Channel player icon in its own column, next to the viewers ([08a2df3](https://github.com/bitstreamott/web/commit/08a2df34fb6da57db585d48e8d4c6035b132010b))
- The dashboard no longer warns about channels on the panel machine ([b09ea1d](https://github.com/bitstreamott/web/commit/b09ea1dd34b83807acfe04fde4059298af0fdaaf))
- Shorter message for encrypted sources ([666ff8f](https://github.com/bitstreamott/web/commit/666ff8f2ceaa2c372c775c8f1e62a616d5a7b2ca))
- The channel form saves every field of a source, the DASH quality stays visible ([936a667](https://github.com/bitstreamott/web/commit/936a667cbf77550bf234f9205a570de8c4eb7b55))
- A refresh no longer erases unsaved changes in the channel, movie, series, line and settings forms ([ef8d98e](https://github.com/bitstreamott/web/commit/ef8d98ec0450602ee3675597b1ffb409306ae24e))
- Client logs show the whole IP with the player below, and say in words what happened ([2a3a27e](https://github.com/bitstreamott/web/commit/2a3a27efb32a0411d5c698abfec38709078bf36a))
- The viewers map takes the full width of the dashboard, and the servers list drops the channel error count ([6827823](https://github.com/bitstreamott/web/commit/6827823ef26567146ab54f9a123935b426c8837c))

### Installer

**New**

- An upgrade starts the new bs-node next to the running one instead of restarting it ([c136769](https://github.com/bitstreamott/bitstream/commit/c136769a49b1ad52949df3d942391be4dc107920))
- An upgrade during a server update replaces the waiting version or waits its turn ([8a821a2](https://github.com/bitstreamott/bitstream/commit/8a821a28fc60272f0619051e21999849c49f2d69))
- The installer can update Bitstream without touching the system packages ([353b137](https://github.com/bitstreamott/bitstream/commit/353b1374688d590731854b0bd26f136e85406ee9))
- The installer adds rclone to the panel server ([dea69a6](https://github.com/bitstreamott/bitstream/commit/dea69a6a2c4476d845cf5d2d5c365ec30981135f))

### API contracts

**New**

- Live connections filter by line kind (restreamer or end client) and by state ([b41fa1e](https://github.com/bitstreamott/spec/commit/b41fa1e51ce85ca4f4d957aa2ae79951dd20dccc))
- The home page lists dead channels, unstable channels and outages of the last 6 hours ([c07a929](https://github.com/bitstreamott/spec/commit/c07a9296e7797d78e6cba909ff0a1bd9a001bc2b))
- Channel health page with the likely cause, providers, falls over time and AI analysis ([b0ec2e5](https://github.com/bitstreamott/spec/commit/b0ec2e500667d5703a9cd3301b24996dc08550b7))
- Client health, the clients that keep freezing on live channels ([36e4b73](https://github.com/bitstreamott/spec/commit/36e4b739d23e41ec2f291726c24c11c87642e8fd))
- Client health tells what happened at each drop, with the sessions still going ([9aeede5](https://github.com/bitstreamott/spec/commit/9aeede58f1e6623614362a82c29e2482f320a311))
- Gradual update of a server, with a set time for the last viewers ([a7be791](https://github.com/bitstreamott/spec/commit/a7be791c23c04219c1d0e685f037f0beef5cbfe6))
- Live format of a line, and automatic HLS for apps that keep reopening ([7cdce17](https://github.com/bitstreamott/spec/commit/7cdce17bec554a4b2f70d0d82d008e7d2de931c5))
- Keepalive setting, empty packets while a live channel is silent ([85da601](https://github.com/bitstreamott/spec/commit/85da601e3b0cc838f252efdd43501c8099af4ed7))
- Panel player for a channel, time zone in the channel guide ([fc55996](https://github.com/bitstreamott/spec/commit/fc55996dd648b44b87ca244effd8b28c5ac60f02))
- Sources keep the DASH qualities found by the last test ([f22c158](https://github.com/bitstreamott/spec/commit/f22c15885935363c9dd396f822de273d6add0a0c))
- Choose the audio track of a DASH source, the test lists audio and subtitle tracks ([42e0a49](https://github.com/bitstreamott/spec/commit/42e0a49dcc2a2ffadbd36874389584ad8823b98f))
- Audio_variant none plays a DASH source without sound, empty plays the first audio ([943138a](https://github.com/bitstreamott/spec/commit/943138aa47e3d60cba0b2f3f6acac86084060f92))
- Backup destinations ([e9c3bb6](https://github.com/bitstreamott/spec/commit/e9c3bb66666dd9b396c1b47cd9fe6187e4d668cb))

**Fixed**

- Channel health dates that can be null follow OpenAPI 3.1 ([cdcec2e](https://github.com/bitstreamott/spec/commit/cdcec2ece2041aef13e3592de3c45736535c2409))


## v0.5.0 (2026-12-21)

Changes since v0.4.0.

### Panel and servers

**New**

- Sync sources with several Xtream accounts, balanced by connections and switched on expiry or failure
- Legacy admin API compatible with XUI and XC_VM clients such as Sigma, with its own access code, scoped keys and IP allowlist
- XUI reseller migration, XUI password hashes sign in once, legacy API accepts short reseller passwords with a forced change
- Admins only through Tailscale, panel without access code over Tailscale, per reseller panel login and XUI migration option
- Fractional credits (two decimals), install and connect Tailscale from the panel, neutral wording for legacy API clients
- Count 24/7 channels apart from live channels, list clients newest first
- 24/7 channels with AI through fixed catalog searches and validated proposals
- On_demand on mass tools items
- Switch a warm channel to its backup by hand
- List the viewers of a whole series on connections
- Player_api server_info says type Bitstream
- Player_api server_info shows panel Bitstream OTT and the real version
- Each legacy API key has its own access code, changed one key at a time
- Legacy API get_users, user state and delete, packages, single item reads, servers, user, activity and credit logs; reseller renew via edit_line; trials per day 0 is no limit
- Extra panel domains proxied by another Cloudflare account, checked by DNS and a probe through Cloudflare
- More Cloudflare accounts; DNS, Origin Rules and dns-01 certificates use each domain's account
- Sort lines by live connections
- Player_api answers the path form /player_api/{username}/{password} used by XUI stream providers; logs hide that login
- Lines list filters by type (restreamer or end client) and live connections (watching, not connected, all screens in use)

**Fixed**

- Setup mode answers unknown API paths with a JSON 404 (wizard buttons lost their colour)
- Imports never cut a character in half when shortening provider text (sync failed with invalid UTF-8)
- Log when a full server refuses viewers, typed port speed counts instead of the speed test
- Player_api no longer tells players which build runs the panel
- Dashboard counts match the channel list, legacy get_groups, upload uses the typed port, live viewers counted once playing and cut after 30 s without data
- Newest first orders series by their newest episode, like XUI
- Extra panel domains also answer the client API
- Legacy API answers on the client domain too
- Connection history keeps each session's end reason when a node reports many ends at once
- Live TS viewers reading at the stream's pace are no longer cut as no_data during a long send; the no-data clock follows the ring
- Client API answers paths with a doubled leading slash (//player_api.php), sent by apps whose server address ends in a slash

### Web panel

**New**

- Channel list shows the ID first and sorts newest first by default ([c9f327f](https://github.com/bitstreamott/web/commit/c9f327fb410c26226574b0e195c928148d033c86))
- Legacy API (XUI) keys and settings; sync sources with several Xtream accounts ([e4da9c0](https://github.com/bitstreamott/web/commit/e4da9c02cea1bb280006168ce19a2a2daab0cb86))
- Sync list shows what a running sync is doing, how far it got and for how long ([12b7e9f](https://github.com/bitstreamott/web/commit/12b7e9f3f30c676f486d9a0fa7166932f513bcb3))
- Graphite side menu with a colour per section and live counts on channels and connections ([f97a673](https://github.com/bitstreamott/web/commit/f97a6737dc4b2a267ff617abaf04e6b65178871b))
- XUI reseller migration page, forced new password screen, menu name without the white box ([e92bfae](https://github.com/bitstreamott/web/commit/e92bfaeec90a6dc218ffcfdd0eff02e87ba39fa9))
- Tailscale page in Security, per reseller panel login switch, XUI migration panel login option ([1e60b60](https://github.com/bitstreamott/web/commit/1e60b6077ff0689b73f5bc14a4695cd036a34df6))
- Fractional credits, install and connect Tailscale from the panel, loading skeletons on security pages ([6543e5e](https://github.com/bitstreamott/web/commit/6543e5ef735659167b75e75f407135a789042959))
- 24/7 channels on air in the live strip and menu, uptime clock on the 24/7 list, ID column on clients ([4c8e40d](https://github.com/bitstreamott/web/commit/4c8e40da8ae7f9bd1a39b454aac007cd381f0683))
- 24/7 channels with AI: create from a list, check, fix, new items, renew ([f5a43fa](https://github.com/bitstreamott/web/commit/f5a43fa8efd8860b54f80bf20edc57f1aaf0605d))
- Search inside list filters, filters on their own row, on air and viewers in mass edit ([68e1e38](https://github.com/bitstreamott/web/commit/68e1e387f1c38046af1be64194251c3b80671a9f))
- Mass edit rows select on click and show selection, status column removed ([461e8d2](https://github.com/bitstreamott/web/commit/461e8d27a509c6877791fdde3d82119eab0f6297))
- Mass edit status pill: on air, on demand or off air ([211a52e](https://github.com/bitstreamott/web/commit/211a52eafb7c7467aa3a9f199549d29d341ff5d9))
- Switch to backup on warm channels, 24/7 filters, drag and screen selection in mass tools ([cc7ad5f](https://github.com/bitstreamott/web/commit/cc7ad5f1a56e6752a8a13c08f5abb24f02becedd))
- Click a viewer count to see who is watching in a dialog ([efdcacf](https://github.com/bitstreamott/web/commit/efdcacf4781bcd2414f2598b0130e900046b40b6))
- Quick tools in tabs, with restart or stop of channels on air or failing ([abd2cfa](https://github.com/bitstreamott/web/commit/abd2cfa5a57feb3aca0191b37824cc69f7135da6))
- API keys in two equal blocks, Bitstream API and legacy API, and the legacy key shown apart from its URL ([b07eb32](https://github.com/bitstreamott/web/commit/b07eb32bfee4c96fe2bbf1252e990b465d2194d6))
- Each legacy key shows its own URL and can get a new access code ([52fc324](https://github.com/bitstreamott/web/commit/52fc324ae0827b14a4d07c83f66490c3dad8d2ae))
- Extra panel domains tab (spec v0.41.0) ([41e3849](https://github.com/bitstreamott/web/commit/41e38495716c7a0fc07f9658e985732fc064b64b))
- Connect more Cloudflare accounts (spec v0.42.0) ([6c31f05](https://github.com/bitstreamott/web/commit/6c31f050be9b586fad9d404e9a570831c6452ce4))
- Unique users online in the live strip ([ddcd8f6](https://github.com/bitstreamott/web/commit/ddcd8f6b792580e3d44d03457d1dde8ca2a9925f))
- Lines list sorts by active connections and screens; live strip bandwidth shows only the icon ([d33f239](https://github.com/bitstreamott/web/commit/d33f239f865d094e035c4c7a02fe043102ba3f23))
- Lines list shows online as a dot, status as a colored icon and expiry as date with time ([ee20a54](https://github.com/bitstreamott/web/commit/ee20a54c7253d958f6e5b93b8e47688af664ca24))
- Live connection counts as a green pill; a line's count opens its connections ([52a90d5](https://github.com/bitstreamott/web/commit/52a90d51dcf05127f33d7e0e38a3475d4339a590))
- Lines list filters by type and live connections ([f4d27fe](https://github.com/bitstreamott/web/commit/f4d27fe557ba63eff67c19b51260e0fd4d8f0f4c))

**Fixed**

- Setup keeps the theme colours; failed certificates offer try again and continue by IP ([211830b](https://github.com/bitstreamott/web/commit/211830b17b71505d8ccbe08fdc40caaa3a4aea58))
- Going back from an editor restores the list search, filters and page ([143274d](https://github.com/bitstreamott/web/commit/143274df11eae5c9150316618700adaba8fd5a99))
- The typed port speed counts instead of the speed test ([ee72037](https://github.com/bitstreamott/web/commit/ee72037a761d0bf2c7b6529853be7a3c2355a384))
- Drag selection follows the mouse wheel and never skips rows ([4399338](https://github.com/bitstreamott/web/commit/4399338121b659aeeb2df49e8d53b81c7eb544a2))
- List the oldest viewer first in the watchers dialog ([423ab5c](https://github.com/bitstreamott/web/commit/423ab5cfe13b9a4cf9c4af653fc9789432ad504f))
- Legacy API keys can be created again ([962b430](https://github.com/bitstreamott/web/commit/962b430ed3fb3e5fff0ea239064c07e9c69d85fd))
- Legacy API texts name only XUI ([d65911c](https://github.com/bitstreamott/web/commit/d65911cc090ca4a95768ed82c871c513b1a7420e))
- Dashboard alerts for channels off air or on a backup source come from the server, with full counts and filtered links ([214073f](https://github.com/bitstreamott/web/commit/214073fa034c6981b3bd2a3d0a02bfb34724de19))
- Trials per day 0 means no limit (spec v0.40.0) ([fb7fea5](https://github.com/bitstreamott/web/commit/fb7fea58d239c63d8c345787c0e6a4427fdd9f82))
- Saving the Cloudflare domain list also writes the records and Origin Rules ([878ea90](https://github.com/bitstreamott/web/commit/878ea90460ab1437cccafebb3573bc14a984da85))
- Mass tools show a skeleton while air status loads and a Starting state; filters open centered on the current choice ([0961efd](https://github.com/bitstreamott/web/commit/0961efdc7c619617e0733c7bfd118b681cdc6160))

### Installer

**New**

- Bs-access tailscale off turns admin only Tailscale access off ([37582de](https://github.com/bitstreamott/bitstream/commit/37582dea02490373ba44e8376d68286f81a256b4))

### API contracts

**New**

- Lines list filters kind (restreamer, client) and live (online, offline, full) ([7c3ed27](https://github.com/bitstreamott/spec/commit/7c3ed272398020829756be55829d571224f7270e))

**New**

- More Cloudflare accounts, each domain synced with its own account ([6eaebde](https://github.com/bitstreamott/spec/commit/6eaebdece426479fca6a0d2956f59256412c7f8d))

**New**

- Extra panel domains proxied by a Cloudflare account the panel does not manage ([d4c6956](https://github.com/bitstreamott/spec/commit/d4c695661632cb8576ee4b8a4cd3e66f090fcc67))

**New**

- Legacy API reseller, log, server and single item actions; trials per day 0 means no limit ([d325ad0](https://github.com/bitstreamott/spec/commit/d325ad0c57bd56bb4c93ce5a9ca9f79ed33ebdc5))

**New**

- Legacy get_groups and get_group; dashboard alert streams_backup ([fa5992d](https://github.com/bitstreamott/spec/commit/fa5992dedb5b0fda80f5c0259a5cfd6dce331ba1))

**New**

- Each legacy API key has its own access code ([e0e3206](https://github.com/bitstreamott/spec/commit/e0e3206c43715f62379056e34a9c40665122f4f8))

**New**

- Server_info.type ([3592448](https://github.com/bitstreamott/spec/commit/3592448ef502861cff1a66e54abc20a2d3f26ada))
- Server_info.panel and the real version ([cf5f999](https://github.com/bitstreamott/spec/commit/cf5f99954bc435142f68a41b4ad63332e76e6f02))

**Fixed**

- Server_info.version is a fixed value ([d83edda](https://github.com/bitstreamott/spec/commit/d83edda633c328aa55984f223a98ef7987d3fb90))

**New**

- Series_id filter on connections ([24974ef](https://github.com/bitstreamott/spec/commit/24974ef5fceb8f1b5f50d854f172150a07185903))

**New**

- Streaming settings for start wait, slow viewers and default probe ([360e0f0](https://github.com/bitstreamott/spec/commit/360e0f0788ab8fcdd16e6956717fde76284ef83a))

**New**

- Switch a warm channel to its backup, health filter on 24/7 channels ([1eb6b8e](https://github.com/bitstreamott/spec/commit/1eb6b8ee4e77ed2f14fe68635be2a12928f5bca6))

**New**

- On_demand on mass tools items ([ac89d38](https://github.com/bitstreamott/spec/commit/ac89d38a023460dd90cf46087141f1ecd2766441))

**New**

- 24/7 channels with AI (plan, revise, verify) and ai.tools_model ([9dfa51f](https://github.com/bitstreamott/spec/commit/9dfa51f8cb1a8e0b28c398db74fd62943d6eed3b))

**New**

- 24/7 channels counted apart in the live summary, lines sorted newest first ([10d1323](https://github.com/bitstreamott/spec/commit/10d1323a0a0a80cdff9d77d085f8d25f4834fbb2))

**New**

- Fractional credits, Tailscale install and connect from the panel ([5d7dce4](https://github.com/bitstreamott/spec/commit/5d7dce4001ad3b8134d5b893c14fd5905a057262))

**New**

- Tailscale status, admins only through Tailscale, per reseller panel login ([6ca374b](https://github.com/bitstreamott/spec/commit/6ca374bec6e4dfd92cd293c8697144bfc42fc7dd))

**New**

- Forced password change flag and XUI reseller migration ([27b7603](https://github.com/bitstreamott/spec/commit/27b7603ec361358a0045c8bf2de9dd58487c5436))

**New**

- Legacy API (XUI compatible) keys and endpoints; sync sources with several Xtream accounts ([9101ea7](https://github.com/bitstreamott/spec/commit/9101ea76a5dee7d7df60f6cec6bfe4fd36558857))

### Docs

**New**

- Legacy API (XUI) reference ([16c20c4](https://github.com/bitstreamott/docs/commit/16c20c4510fbc565d0023b85dc9f9a3afd64162c))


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
