<p align="center"><img src=".github/assets/banner.png" alt="Bitstream：OTT 流媒体面板" width="100%"></p>

# Bitstream

[English](README.md) | [Português](README.pt-BR.md) | [Español](README.es.md) | [Русский](README.ru.md) | **简体中文** | [日本語](README.ja.md) | [العربية](README.ar.md) | [हिन्दी](README.hi.md) | [Bahasa Indonesia](README.id.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | [Türkçe](README.tr.md)

<p align="center"><a href="https://bitstreamott.com/get-license"><img src="https://img.shields.io/badge/Get%20your%20free%20license-bitstreamott.com-1e5a43?style=for-the-badge" alt="获取免费许可证" height="36"></a> <a href="https://t.me/bitstreamott"><img src="https://img.shields.io/badge/Join%20the%20group-Telegram-229ED9?style=for-the-badge&logo=telegram&logoColor=white" alt="加入 Telegram 群组" height="36"></a></p>

> [!WARNING]
> **Beta 版，正在积极开发中。** Bitstream 在我们的测试服务器上可以完整运行，但还不是 1.0 版本。
> 不同版本之间可能会有变化，升级前请阅读 [CHANGELOG](CHANGELOG.md)。在把真实客户迁移过来之前，请先进行测试。

Bitstream 是一个运营 OTT 流媒体的面板：直播频道、电影、剧集、
电台、线路（lines）、代理商（resellers）和流媒体服务器（节点）。播放器通过
兼容 Xtream 的 API 连接。

<p align="center"><img src=".github/assets/dashboard.jpg" alt="带有示例数据的 Bitstream 仪表盘" width="100%"></p>
<p align="center"><sub>仪表盘，使用示例数据。</sub></p>

## 为什么选择 Bitstream

目前大多数此类流媒体面板都源自 Xtream Codes，该项目已于 2019 年关闭。XUI.one 和类似面板
沿用了它的设计：每个请求都经过 PHP 和 MySQL，所有组件前面都是 nginx，代码是闭源的
或难以审计。这种设计已经过时：

- **安全。** 每台服务器上的闭源 PHP 代码难以审查，修复依赖单一供应商。
- **陈旧的技术栈。** 它是为 2010 年代的硬件和播放器设计的，而不是为 10 到 25 Gbps 的节点设计的。
- **难以运维。** 日志、限制和故障分散在众多组件中。

Bitstream 是一次净室（clean-room）重写，功能范围相同。它保留兼容 Xtream 的客户端 API，因此
客户已经在用的播放器可以继续使用，改变的是底层：

| | Xtream Codes 时代的面板（XUI.one 及其分支） | Bitstream |
|---|---|---|
| 代码 | 闭源或难以审计 | 面板、安装程序、文档和 API 契约均开源（AGPL-3.0） |
| 后端 | PHP + MySQL | Go、PostgreSQL 和 Redis |
| 视频分发 | 每个请求经过 nginx 和 PHP | 每台服务器一个 Go 进程，文件使用零拷贝 `sendfile` |
| 频道 | ffmpeg，带转码选项 | 仅 ffmpeg copy（不重新编码，CPU 占用低），ffmpeg 4.4 到 8.x |
| 服务 | 每台服务器一套共享栈 | 每个服务一个系统用户，运行时不使用 root |
| 面板 | 服务器端渲染的 PHP 页面 | 快速的单页应用，支持英语、葡萄牙语和西班牙语 |
| 价格 | 付费许可证 | 免费，线路、频道和服务器数量不限（[获取免费许可证](https://bitstreamott.com/get-license)） |

## 实测性能

数据来自我们自己的测试。工具和方法都在仓库中，您可以在自己的
服务器上运行。

**直播频道启动**（在 VLC 3.0.21 中出现第一帧画面的时间，10 次运行的中位数，真实频道）：

| 场景 | 优化前 | Bitstream 现在 |
|---|---|---|
| MPEG-TS | 1.72 s | **0.99 s** |
| HLS，频道已在运行 | 2.23 s | **0.91 s** |
| HLS，频道冷启动 | 约 5.5 s | **1.27 s** |
| 按需频道（第一位观众到达时启动） | | **3.06 s** |

面板在约 1 ms 内响应播放请求，服务器在约 90 ms 内发送第一个字节。
每位观众都从关键帧开始播放，数据来自内存中保留的一段短缓冲。

**一台服务器能承载多少观众**，按每位观众 3 Mb/s 计算（典型频道）：

| 网卡 | 1 Gb/s | 10 Gb/s | 25 Gb/s |
|---|---|---|---|
| 观众，约 | 330 | 3,300 | 8,300 |

网卡最先达到上限。在我们的回环（loopback）测试中，2 个 CPU 核心发送了 14.5 Gb/s 的直播频道，没有观众掉线或落后。
按 3 Mb/s 计算约为 4,800 位观众。这些数字是根据该测试得出的估算。新的 3 Mb/s 测试将对其进行确认。

**一台生产环境中的真实服务器**（2026 年 12 月）：64 个 CPU 核心，187 GB 内存，10 Gb/s 网卡，
真实频道和真实观众，测量时长 10 秒：

| 测量项 | 数值 |
|---|---|
| 运行中的频道 | 286 |
| 已连接的观众 | 约 227 |
| 从源下载 | 903 Mb/s，每个频道约 3.2 Mb/s |
| 上传给观众 | 701 Mb/s，每位观众约 3.1 Mb/s |
| CPU，整台服务器 | 约 3 %（64 核中约 2 核），每个频道约 0.008 个核心 |
| 内存 | 187 GB 中已用 13 GB：无频道时约 4 GB，另加每个频道约 30 MB |

根据这些数字，保留 10 Gb/s 中的 20 % 作为余量，这台服务器可以承载约 **2,500 个同时运行的
频道**（下载侧）和约 **2,500 位观众**（上传侧）。这 2,500 个频道大约需要
20 个核心和约 80 GB 内存。网卡最先达到上限。按需频道只在有人观看时
才计入，因此可以登记更多频道。码率更高时，数字按相同比例下降：
每个频道 6 Mb/s 时约为 1,300 个频道。这是基于一次测量的估算，而不是压到极限的负载测试。

**与 nginx 的 CPU 对比**，1,000 位观众通过 HTTP 观看 5 Mb/s 的电影：Bitstream 使用 **每 Gb/s 15 % 的单核**，
与 nginx 相同，重连次数为 0。直播频道在批量写入之后，从每 Gb/s 62 % 的单核降到 **32 %**。
面板代理（`bs-edge`）运行时占用 **14 到 19 MB** 内存。

**与 Xtream Codes 时代面板的对比，两台真实服务器**（2026 年 12 月）。两台服务器都在 10 Gb/s 网卡上为真实频道和真实
观众提供服务。我们在同一时刻对两者进行了 10 秒的测量，没有添加测试
流量：

| 测量项 | XUI One | Bitstream |
|---|---|---|
| CPU | 24 核，Xeon E5-2650 v4 | 64 核，Xeon Gold 6142 |
| 运行中的频道（ffmpeg） | 357 | 287 |
| 从源下载 | 1,028 Mb/s | 901 Mb/s |
| 上传给观众 | 569 Mb/s | 702 Mb/s |
| CPU 使用 | 24 核的 21 %，约 **5.0 核** | 64 核的 2.5 %，约 **1.6 核** |
| 每 Gb/s 流量的 CPU（下载加上传） | 约 **3.2 核** | 约 **1.0 核** |
| 每个运行中频道的 CPU | 约 0.014 个核心 | 约 0.006 个核心 |
| ffmpeg 版本 | 4.0（2018） | 8.x |
| 每个频道自身 ffmpeg 的内存（非共享） | 约 **4.5 MB** | 约 **14 MB** |
| 内存中保留的直播分片 | 每个频道约 **63 MB**（RAM 中的 10 s 分片） | 每个频道约 **16 MB**（节点缓冲） |
| 面板和分发的内存 | PHP 约 **8.3 GB** | 面板约 **0.4 GB**，节点约 **4.7 GB** |
| 数据库的内存 | MySQL 约 **10 GB** | PostgreSQL 约 **0.8 GB** |
| **1,000 个直播频道的内存估算** | 约 **85 GB** | 约 **34 GB** |
| **1,000 个直播频道的 CPU 估算** | 约 **14 核** | 约 **6 核** |

在相同流量下，Bitstream 使用的 CPU 约为对方的 **三分之一**。Gold 6142 的单核性能约快 20 %，
因此公平的差距约为 2.5 倍。除 ffmpeg 外，Bitstream 使用的内存不到一半：面板是
一个 Go 进程，而不是数百个 PHP 进程。进程间共享的内存只计算一次。
1,000 个频道的估算方法：CPU 为上表中每个频道的 CPU 乘以 1,000；内存为每个频道的用量（ffmpeg 加上其直播分片）乘以 1,000，
再加上服务器在没有频道时的用量（XUI One 约 20 GB，Bitstream 约 4 GB），观众数量
与现在大致相同。XUI One 的分片是最大的部分：它在内存中为每个频道保留 6 个
10 秒的分片。

这不是实验室测试：服务器、频道和观众都不同，而且只是一次短时
测量。在同一台服务器上用相同频道运行两个面板的测试仍在计划中。

**为什么 Bitstream 的每个频道使用更多内存。** ffmpeg 程序及其库只加载一次，由所有频道
共享，因此上面没有计入。每个频道自身增加的内存在 ffmpeg 8.x 下约为 14 MB，
在 ffmpeg 4.0 下约为 4.5 MB。从版本 7 开始，ffmpeg 在不同的线程中读取源和写入输出，
两者之间有一个数据包队列：每个频道 3 个线程，而不是 1 个。这些队列和线程占了
差距的大部分。对于 2,500 个频道，约为 35 GB 对比约 11 GB。

**ffmpeg 8.x 带来的好处：**

- 输出变慢或卡住时不再阻止读取源，因为读取和写入在各自的
  线程中运行。频道的缓冲保持充满。
- HLS、MPEG-TS 和 HTTP 读取模块七年的修复，这些正是仅 copy 的服务器最常用的部分。
- 安全修复。ffmpeg 4.0 已不再获得安全修复，而它会打开来自您无法控制的源的流。
- 流中的较新格式，例如 AV1 以及较新的 HEVC 和音频 profile，可以原样通过。

如果在小型服务器上内存比这些因素更重要，可以在每个频道的设置中选择其他已安装的版本
（4.4、5.1、6.1 或 7.1）。

## 一台服务器能承载多少

按 **每位观众 3 Mb/s** 规划，服务器从源下载的每个频道也按 3 Mb/s 计算。
1 Gb/s 的上传可服务约 **300 位观众**（保留 20 % 余量时约 266 位）。

| 每个 | 占用 |
|---|---|
| 观众 | 3 Mb/s 上传，约 50 KB 内存 |
| 频道 | 3 Mb/s 下载，约 50 MB 内存（ffmpeg 及其缓冲），一个核心的一小部分 |
| 一个 CPU 核心 | 约 1,000 位 3 Mb/s 的观众 |

在小型 VPS 上，内存最先用完，主要是频道占用。设置向导和节点页面会在
服务器上运行测试（CPU、内存、磁盘、网卡和测速），并显示它能承载多少观众和频道。
这个数字会成为服务器的观众上限。当面板、PostgreSQL 和 Redis 运行在同一台
服务器上时，会先为它们预留内存。电影和电视回看存档所用的磁盘不计入。
达到该观众上限或实测上传的 80 % 时，面板会发出警告。面板从不拒绝观众或频道。

## 目前可用的功能

- 使用 ffmpeg copy 或低延迟按需（LLOD）的直播频道，备用源并可自动切回主源，按需启动和停止。
- 以 MPEG-TS、HLS 和自适应 HLS 分发，用 Go 实现，从关键帧快速起播。
- 电影、剧集和单集、电台，以及用您自己的电影和剧集制作的 24/7 频道。
- 兼容 Xtream 的客户端 API：`player_api.php`、`get.php`（m3u 和 m3u_plus）和 `xmltv.php`。
- 带连接数限制的线路、试用、套餐、节目包（bouquets）、成人内容控制和实时踢出。
- 代理商和下级代理商，带积分、套餐和适合手机使用的独立面板。
- 实时连接、连接历史和频道打开时间（平均值和 p95）。
- 多服务器：节点、隐藏节点的代理节点、服务器树，以及通过 SSH 一键安装。
- 面板代理（`bs-edge`）位于 Cloudflare 之后，因此没有人能找到面板的真实 IP。
- M3U 导入（每个频道可有多个源）、EPG 导入和映射，以及 TMDB 数据。
- 工具：批量编辑和批量删除、频道排序、在源中查找和替换。
- 仪表盘：服务检查，每台机器的 CPU、内存和带宽，以及每台机器上的所有进程。
- 安全：2FA、角色和权限、审计日志、API 密钥和签名的播放令牌。
- 备份、插件、用于日志的 AI 助手，以及设置向导。
- 面板支持英语、葡萄牙语（巴西）和西班牙语，提供浅色和深色主题。

## 路线图

- 从其他 Xtream 类面板导入（线路、代理商、频道和电影）。
- 在同一台服务器上与 Xtream Codes 时代面板进行并排基准测试。
- 为每个频道提供回看（catch-up）和时移（timeshift）。
- MAG 和 Enigma2 设备，以及 RTMP 输入。
- 监视文件夹，自动添加带 TMDB 数据的电影和剧集。
- 为非常繁忙的 HTTPS 电影服务器提供带内核 TLS 的 nginx。
- 在全新服务器上进行更多测试（加入第二台机器、完整备份恢复），然后发布 1.0 版本。

## 安装

1. 在 **[bitstreamott.com/get-license](https://bitstreamott.com/get-license)** 获取免费许可证密钥。只需一分钟，设置向导会要求输入。密钥只能从我们的网站获取，绝不会在面板内生成。
2. 在一台全新的服务器上，以 root 身份运行：

```bash
curl -fsSL https://raw.githubusercontent.com/bitstreamott/bitstream/main/deploy/install.sh | sudo bash
```

3. 打开它输出的地址，按照设置向导操作。向导会安装
数据库和 Redis（或连接您已有的），根据您的选择在这台服务器上启用流媒体，
开启防火墙并连接 Cloudflare。每一步它都会解释各个
选项。之后可以在面板中添加更多服务器。

要再次查看面板地址及其访问码，请在服务器上运行：

```bash
sudo bs-access code
```

安装程序从本仓库的
[Releases](https://github.com/bitstreamott/bitstream/releases)
下载发布版本，并根据发布版本的 `SHA256SUMS` 校验每个文件。它有两个
选项：`--version v1.2.0` 用于指定发布版本，`--dry-run` 用于查看它
将执行的操作而不做任何更改。在已安装的服务器上再次运行即可
更新 Bitstream。

## 系统要求

- Ubuntu 22.04、Ubuntu 24.04 或 Debian 12，amd64 或 arm64 架构。已在 Ubuntu 24.04 上完整测试。Ubuntu 26.04 可以使用，但尚未测试。
- 服务器上的 root 权限和互联网连接。
- 来自 [bitstreamott.com/get-license](https://bitstreamott.com/get-license) 的免费许可证密钥。一个密钥用于一个面板。
- 一个托管在 Cloudflare 上的域名，所在账户仅用于此面板，以及该账户的 Global API Key，供设置向导使用。

## 链接

- 文档：https://bitstreamott.github.io/docs/ （[安装教程](https://bitstreamott.github.io/docs/tutorials/install)）
- Web 面板（开源）：https://github.com/bitstreamott/web
- API 契约：https://github.com/bitstreamott/spec

## 如何发布版本

Bitstream 由 [bitstreamott](https://github.com/bitstreamott) 下的五个仓库组成：
`bitstream`（本仓库：安装程序、发布版本）、`web`、`docs`、`spec`
（公开）和 `core`（Go 服务，私有）。发布从 core 中的一个标签
开始。它的 CI 为 linux-amd64 和 linux-arm64 构建 `bs-control`、`bs-node` 和 `bs-license`，
从固定的 web 标签构建面板，生成
`SHA256SUMS`，并将所有内容作为 Release 发布到这里。二进制文件从不
提交到任何仓库。变更记录在 [CHANGELOG.md](CHANGELOG.md) 中。

## 许可证

本仓库中的代码仅采用 GNU Affero General Public License v3.0 许可（见 [LICENSE](LICENSE)）。
发布的二进制文件遵循 [TERMS.md](TERMS.md) 中的条款。
