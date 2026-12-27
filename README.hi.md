<p align="center"><img src=".github/assets/banner.png" alt="Bitstream: OTT स्ट्रीमिंग पैनल" width="100%"></p>

# Bitstream

[English](README.md) | [Português](README.pt-BR.md) | [Español](README.es.md) | [Русский](README.ru.md) | [简体中文](README.zh-CN.md) | [日本語](README.ja.md) | [العربية](README.ar.md) | **हिन्दी** | [Bahasa Indonesia](README.id.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | [Türkçe](README.tr.md)

<p align="center"><a href="https://bitstreamott.com/get-license"><img src="https://img.shields.io/badge/Get%20your%20free%20license-bitstreamott.com-1e5a43?style=for-the-badge" alt="अपना मुफ़्त लाइसेंस लें" height="36"></a> <a href="https://t.me/bitstreamott"><img src="https://img.shields.io/badge/Join%20the%20group-Telegram-229ED9?style=for-the-badge&logo=telegram&logoColor=white" alt="Telegram ग्रुप से जुड़ें" height="36"></a></p>

> [!WARNING]
> **बीटा, सक्रिय विकास में.** Bitstream हमारे टेस्ट सर्वरों पर शुरू से अंत तक काम करता है, लेकिन यह अभी 1.0 नहीं है।
> रिलीज़ के बीच बदलाव होंगे। अपग्रेड करने से पहले [CHANGELOG](CHANGELOG.md) पढ़ें। असली क्लाइंट को इस पर ले जाने से पहले इसे टेस्ट करें।

Bitstream OTT स्ट्रीमिंग चलाने का एक पैनल है: लाइव चैनल, फ़िल्में, सीरीज़,
रेडियो, लाइनें, रीसेलर और स्ट्रीमिंग सर्वर (नोड)। प्लेयर
Xtream संगत API से जुड़ते हैं।

<p align="center"><img src=".github/assets/dashboard.jpg" alt="सैंपल डेटा के साथ Bitstream डैशबोर्ड" width="100%"></p>
<p align="center"><sub>डैशबोर्ड, सैंपल डेटा के साथ.</sub></p>

## Bitstream क्यों

आज इस तरह के ज़्यादातर स्ट्रीमिंग पैनल Xtream Codes से निकले हैं, जो 2019 में बंद हो गया था। XUI.one और ऐसे ही पैनल
उसी डिज़ाइन पर चलते हैं: हर request के रास्ते में PHP और MySQL, सबसे आगे nginx, और ऐसा कोड जो बंद है
या जिसका ऑडिट करना कठिन है। यह डिज़ाइन अब पुराना हो चुका है:

- **सुरक्षा.** हर सर्वर पर बंद PHP कोड की समीक्षा करना कठिन है, और सुधार एक ही vendor पर निर्भर रहते हैं।
- **पुराना stack.** इसे 2010 के दशक के हार्डवेयर और प्लेयर के लिए बनाया गया था, 10 से 25 Gbps के नोड के लिए नहीं।
- **चलाना कठिन.** लॉग, सीमाएँ और विफलताएँ कई अलग अलग हिस्सों में बिखरी रहती हैं।

Bitstream उसी दायरे के साथ एक clean-room पुनर्लेखन है। यह Xtream संगत client API रखता है, इसलिए
आपके क्लाइंट जो प्लेयर पहले से इस्तेमाल करते हैं वे काम करते रहते हैं, और नीचे की परतें बदलता है:

| | Xtream Codes दौर के पैनल (XUI.one और उसके fork) | Bitstream |
|---|---|---|
| कोड | बंद या ऑडिट करना कठिन | पैनल, installer, दस्तावेज़ और API contracts खुले हैं (AGPL-3.0) |
| Backend | PHP + MySQL | Go, PostgreSQL और Redis |
| वीडियो डिलीवरी | हर request पर nginx और PHP | हर सर्वर पर एक Go process, फ़ाइलों के लिए zero-copy `sendfile` |
| चैनल | ffmpeg, transcoding विकल्पों के साथ | केवल ffmpeg copy (कोई re-encoding नहीं, कम CPU), ffmpeg 4.4 से 8.x |
| सेवाएँ | हर सर्वर पर एक साझा stack | हर सेवा के लिए एक system user, चलते समय root नहीं |
| पैनल | सर्वर पर render होने वाले PHP पेज | अंग्रेज़ी, पुर्तगाली और स्पेनिश में तेज़ single page app |
| कीमत | पेड लाइसेंस | मुफ़्त, लाइनों, चैनलों या सर्वरों की कोई सीमा नहीं ([मुफ़्त लाइसेंस लें](https://bitstreamott.com/get-license)) |

## मापा गया प्रदर्शन

ये आँकड़े हमारे अपने टेस्ट से हैं। टूल और तरीका repositories में हैं, ताकि आप इन्हें अपने
सर्वरों पर चला सकें।

**लाइव चैनल शुरू होना** (VLC 3.0.21 में पहली तस्वीर आने तक का समय, 10 रन का median, असली चैनल):

| स्थिति | ट्यूनिंग से पहले | Bitstream अब |
|---|---|---|
| MPEG-TS | 1.72 s | **0.99 s** |
| HLS, चैनल पहले से चल रहा है | 2.23 s | **0.91 s** |
| HLS, चैनल शुरू से (cold) | लगभग 5.5 s | **1.27 s** |
| On-demand चैनल (पहला दर्शक आने पर शुरू होता है) | | **3.06 s** |

पैनल play request का जवाब लगभग 1 ms में देता है और सर्वर पहला byte लगभग 90 ms में भेजता है।
हर दर्शक memory में रखे एक छोटे buffer से, keyframe पर शुरू होता है।

**एक सर्वर कितने दर्शक संभाल सकता है**, हर दर्शक के लिए 3 Mb/s पर (एक सामान्य चैनल):

| नेटवर्क कार्ड | 1 Gb/s | 10 Gb/s | 25 Gb/s |
|---|---|---|---|
| दर्शक, लगभग | 330 | 3,300 | 8,300 |

नेटवर्क कार्ड सबसे पहले भर जाता है। हमारे loopback टेस्ट में 2 CPU cores ने 14.5 Gb/s लाइव चैनल भेजे, और कोई दर्शक न कटा, न पीछे रहा।
3 Mb/s पर यह लगभग 4,800 दर्शक हैं। ये आँकड़े उसी टेस्ट से निकाला गया अनुमान हैं। 3 Mb/s पर एक नया टेस्ट इनकी पुष्टि करेगा।

**प्रोडक्शन में एक असली सर्वर** (दिसंबर 2026): 64 CPU cores, 187 GB memory, 10 Gb/s नेटवर्क कार्ड,
असली चैनल और असली दर्शक, 10 सेकंड तक मापा गया:

| मापा गया | मान |
|---|---|
| चल रहे चैनल | 286 |
| जुड़े हुए दर्शक | लगभग 227 |
| सोर्स से download | 903 Mb/s, हर चैनल लगभग 3.2 Mb/s |
| दर्शकों को upload | 701 Mb/s, हर दर्शक लगभग 3.1 Mb/s |
| CPU, पूरा सर्वर | लगभग 3 % (64 में से लगभग 2 cores), हर चैनल एक core का लगभग 0.008 |
| Memory | 187 GB में से 13 GB इस्तेमाल में: चैनलों के बिना लगभग 4 GB, और हर चैनल लगभग 30 MB |

इन आँकड़ों से, 10 Gb/s का 20 % खाली रखते हुए, यह सर्वर लगभग **2,500 चैनल एक साथ
चला सकता है** (download की तरफ़) और लगभग **2,500 दर्शक** (upload की तरफ़)। वे 2,500 चैनल लगभग
20 cores और लगभग 80 GB memory इस्तेमाल करेंगे। नेटवर्क कार्ड सबसे पहले भर जाता है। On-demand चैनल तभी गिने जाते हैं जब कोई
देख रहा हो, इसलिए आप इससे कहीं ज़्यादा चैनल रजिस्टर कर सकते हैं। ज़्यादा bitrate पर आँकड़े उसी अनुपात में घटते हैं:
हर चैनल 6 Mb/s पर, लगभग 1,300 चैनल। यह एक माप से निकाला गया अनुमान है, सीमा तक किया गया load test नहीं।

**nginx के मुक़ाबले CPU**, HTTP पर 5 Mb/s पर फ़िल्में देखने वाले 1,000 दर्शक: Bitstream **हर Gb/s पर एक core का 15 %** इस्तेमाल करता है,
nginx के बराबर, 0 reconnect के साथ। writes को batch करने के बाद लाइव चैनल हर Gb/s पर एक core के 62 % से घटकर **32 %** पर आ गए।
पैनल proxy (`bs-edge`) **14 से 19 MB** memory में चलता है।

**Xtream Codes दौर के एक पैनल के मुक़ाबले, दो असली सर्वर** (दिसंबर 2026)। दोनों 10 Gb/s नेटवर्क कार्ड पर असली चैनल और असली
दर्शकों को सेवा देते हैं। हमने दोनों को एक ही समय पर, 10 सेकंड तक, बिना कोई टेस्ट traffic जोड़े
मापा:

| मापा गया | XUI One | Bitstream |
|---|---|---|
| CPU | 24 cores, Xeon E5-2650 v4 | 64 cores, Xeon Gold 6142 |
| चल रहे चैनल (ffmpeg) | 357 | 287 |
| सोर्स से download | 1,028 Mb/s | 901 Mb/s |
| दर्शकों को upload | 569 Mb/s | 702 Mb/s |
| इस्तेमाल में CPU | 24 cores का 21 %, लगभग **5.0 cores** | 64 cores का 2.5 %, लगभग **1.6 cores** |
| traffic के हर Gb/s पर CPU (download और upload मिलाकर) | लगभग **3.2 cores** | लगभग **1.0 core** |
| हर चल रहे चैनल पर CPU | एक core का लगभग 0.014 | एक core का लगभग 0.006 |
| ffmpeg version | 4.0 (2018) | 8.x |
| हर चैनल के अपने ffmpeg की memory (साझा नहीं) | लगभग **4.5 MB** | लगभग **14 MB** |
| memory में रखे लाइव segments | हर चैनल लगभग **63 MB** (RAM में 10 s के segments) | हर चैनल लगभग **16 MB** (node buffer) |
| पैनल और डिलीवरी की memory | PHP लगभग **8.3 GB** | पैनल लगभग **0.4 GB**, node लगभग **4.7 GB** |
| database की memory | MySQL लगभग **10 GB** | PostgreSQL लगभग **0.8 GB** |
| **1,000 लाइव चैनलों के लिए memory का अनुमान** | लगभग **85 GB** | लगभग **34 GB** |
| **1,000 लाइव चैनलों के लिए CPU का अनुमान** | लगभग **14 cores** | लगभग **6 cores** |

उतने ही traffic के लिए Bitstream ने लगभग **3 गुना कम CPU** इस्तेमाल किया। Gold 6142 हर core पर लगभग 20 % तेज़ है,
इसलिए उचित अंतर लगभग 2.5 गुना है। ffmpeg के बाहर Bitstream ने आधे से कम memory इस्तेमाल की: पैनल
सैकड़ों PHP processes की जगह एक Go process है। processes के बीच साझा memory एक बार गिनी गई है।
1,000 चैनलों के अनुमान में CPU के लिए ऊपर दिया गया हर चैनल का CPU गुणा 1,000 लिया गया है, और memory के लिए हर चैनल का इस्तेमाल (ffmpeg और उसके लाइव segments) गुणा 1,000,
और साथ में वह memory जो सर्वर चैनलों के बिना इस्तेमाल करता है (XUI One के लिए लगभग 20 GB, Bitstream के लिए लगभग 4 GB), और दर्शकों की संख्या
लगभग आज जितनी। XUI One के segments सबसे बड़ा हिस्सा हैं: यह हर चैनल के 10 सेकंड के 6 segments
memory में रखता है।

यह lab test नहीं है: सर्वर, चैनल और दर्शक अलग हैं, और यह एक छोटा
माप है। दोनों पैनलों को एक ही सर्वर पर, एक ही चैनलों के साथ चलाने की योजना अभी बाकी है।

**Bitstream का हर चैनल ज़्यादा memory क्यों लेता है.** ffmpeg प्रोग्राम और उसकी libraries एक बार load होती हैं और सभी चैनल
उन्हें साझा करते हैं, इसलिए वे ऊपर नहीं गिनी गईं। हर चैनल अपनी तरफ़ से जो जोड़ता है वह ffmpeg 8.x के साथ लगभग 14 MB
और ffmpeg 4.0 के साथ लगभग 4.5 MB है। version 7 से ffmpeg सोर्स को पढ़ने और output लिखने का काम अलग अलग
threads में करता है, और उनके बीच एक packet queue होती है: हर चैनल के लिए 1 की जगह 3 threads। ये queues और threads ही
अंतर का ज़्यादातर हिस्सा हैं। 2,500 चैनलों के लिए यह लगभग 35 GB बनाम लगभग 11 GB है।

**बदले में ffmpeg 8.x क्या देता है:**

- धीमा या अटका हुआ output अब सोर्स को पढ़ना नहीं रोकता, क्योंकि पढ़ना और लिखना अपने अपने
  threads में चलते हैं। चैनल अपना buffer भरा रखता है।
- HLS, MPEG-TS और HTTP readers में सात साल के सुधार, और यही वे हिस्से हैं जिन्हें copy-only सर्वर सबसे ज़्यादा इस्तेमाल करता है।
- सुरक्षा सुधार। ffmpeg 4.0 को अब ये नहीं मिलते, और यह उन सोर्स से streams खोलता है जो आपके नियंत्रण में नहीं हैं।
- stream के अंदर नए formats, जैसे AV1 और नए HEVC और audio profiles, बिना बदलाव के आगे जाते हैं।

अगर किसी छोटे सर्वर पर इन बातों से ज़्यादा memory मायने रखती है, तो हर चैनल अपनी settings में कोई दूसरा installed version
(4.4, 5.1, 6.1 या 7.1) इस्तेमाल कर सकता है।

## एक सर्वर कितना संभाल सकता है

**हर दर्शक के लिए 3 Mb/s** मानकर योजना बनाएँ, और हर उस चैनल के लिए 3 Mb/s जिसे सर्वर उसके सोर्स से download करता है।
1 Gb/s upload लगभग **300 दर्शकों** को सेवा देता है (हम जो 20 % खाली रखते हैं उसके साथ लगभग 266)।

| हर एक | इस्तेमाल करता है |
|---|---|
| दर्शक | 3 Mb/s upload, लगभग 50 KB memory |
| चैनल | 3 Mb/s download, लगभग 50 MB memory (ffmpeg और उसका buffer), एक core का छोटा हिस्सा |
| एक CPU core | 3 Mb/s पर लगभग 1,000 दर्शक |

छोटे VPS पर memory सबसे पहले ख़त्म होती है, ज़्यादातर चैनलों की वजह से। setup wizard और node पेज सर्वर पर एक टेस्ट
चलाते हैं (CPU, memory, disk, नेटवर्क कार्ड और एक speed test) और दिखाते हैं कि यह कितने दर्शक और चैनल
संभाल सकता है। वही संख्या सर्वर की दर्शक सीमा बन जाती है। जब पैनल, PostgreSQL और Redis उसी सर्वर पर
चलते हैं, तो उनकी memory पहले अलग रखी जाती है। फ़िल्मों और TV archive की disk नहीं गिनी जाती।
उस दर्शक सीमा के 80 % पर, या मापे गए upload के 80 % पर, पैनल आपको चेतावनी देता है। यह कभी दर्शकों या चैनलों को मना नहीं करता।

## आज क्या काम करता है

- ffmpeg copy या low latency on demand (LLOD) के साथ लाइव चैनल, मुख्य सोर्स पर अपने आप लौटने वाले backup सोर्स, और on-demand शुरू और बंद।
- MPEG-TS, HLS और adaptive HLS के रूप में डिलीवरी, Go में बनी, keyframe पर तेज़ शुरुआत के साथ।
- फ़िल्में, सीरीज़ और एपिसोड, रेडियो, और आपकी अपनी फ़िल्मों और एपिसोड से बने 24/7 चैनल।
- Xtream संगत client API: `player_api.php`, `get.php` (m3u और m3u_plus) और `xmltv.php`.
- connection सीमा, trial, plans, bouquets, adult content नियंत्रण और live kick के साथ लाइनें।
- credits, plans और फ़ोन पर आसानी से चलने वाले अपने पैनल के साथ रीसेलर और सब रीसेलर।
- लाइव connections, connection history और चैनल खुलने का समय (औसत और p95)।
- कई सर्वर: नोड, नोड को छिपाने वाले proxy नोड, server tree, और SSH पर एक क्लिक में install।
- Cloudflare के पीछे पैनल proxy (`bs-edge`), ताकि कोई पैनल का असली IP न ढूँढ सके।
- हर चैनल के कई सोर्स के साथ M3U import, EPG import और mapping, और TMDB डेटा।
- टूल: एक साथ कई चीज़ें edit और delete करना, चैनल क्रम, सोर्स में find and replace।
- सेवा जाँच, हर मशीन का CPU, memory और bandwidth, और हर मशीन की हर process के साथ डैशबोर्ड।
- सुरक्षा: 2FA, roles और permissions, audit log, API keys और signed play tokens।
- Backups, plugins, लॉग के लिए एक AI assistant, और setup wizard।
- अंग्रेज़ी, पुर्तगाली (ब्राज़ील) और स्पेनिश में पैनल, light और dark।

## Roadmap

- दूसरे Xtream शैली के पैनलों से import (लाइनें, रीसेलर, चैनल और फ़िल्में)।
- उसी सर्वर पर Xtream Codes दौर के एक पैनल के साथ आमने सामने benchmark।
- हर चैनल के लिए catch-up और timeshift।
- MAG और Enigma2 डिवाइस, और RTMP input।
- Watch folders जो TMDB डेटा के साथ फ़िल्में और सीरीज़ जोड़ते हैं।
- बहुत व्यस्त HTTPS फ़िल्म सर्वरों के लिए kernel TLS के साथ nginx।
- नए सर्वरों पर और टेस्ट (दूसरी मशीन का जुड़ना, पूरा backup restore), फिर version 1.0।

## Install

1. अपनी मुफ़्त license key **[bitstreamott.com/get-license](https://bitstreamott.com/get-license)** पर लें। इसमें एक मिनट लगता है, और setup wizard इसे माँगता है। Keys केवल हमारी साइट से मिलती हैं, कभी किसी पैनल के अंदर से नहीं।
2. एक नए सर्वर पर, root के रूप में:

```bash
curl -fsSL https://raw.githubusercontent.com/bitstreamott/bitstream/main/deploy/install.sh | sudo bash
```

3. जो पता यह दिखाए उसे खोलें और setup wizard का पालन करें। wizard
database और Redis install करता है (या आपके वाले से जोड़ता है), आप चाहें तो इसी सर्वर पर
streaming लगाता है, firewall चालू करता है और Cloudflare जोड़ता है। यह आगे बढ़ते हुए हर
विकल्प समझाता है। बाद में पैनल से और सर्वर जोड़ें।

पैनल का पता उसके access code के साथ फिर से देखने के लिए, सर्वर पर चलाएँ:

```bash
sudo bs-access code
```

installer इस repository के
[Releases](https://github.com/bitstreamott/bitstream/releases) से
release download करता है और हर फ़ाइल को release के `SHA256SUMS` से जाँचता है। इसके दो
विकल्प हैं: किसी ख़ास release के लिए `--version v1.2.0` और यह देखने के लिए `--dry-run` कि यह
क्या करेगा, बिना कुछ बदले। Bitstream को update करने के लिए इसे installed सर्वर पर
फिर से चलाएँ।

## आवश्यकताएँ

- Ubuntu 22.04, Ubuntu 24.04 या Debian 12, amd64 या arm64 पर। Ubuntu 24.04 पर शुरू से अंत तक टेस्ट किया गया। Ubuntu 26.04 स्वीकार है लेकिन अभी टेस्ट नहीं हुआ।
- सर्वर पर root access और internet।
- [bitstreamott.com/get-license](https://bitstreamott.com/get-license) से एक मुफ़्त license key। एक key एक पैनल पर काम करती है।
- Cloudflare पर एक domain, ऐसे account में जो केवल इसी पैनल के लिए इस्तेमाल हो, और setup wizard के लिए उस account की Global API Key।

## Links

- दस्तावेज़: https://bitstreamott.github.io/docs/ ([install tutorial](https://bitstreamott.github.io/docs/tutorials/install))
- वेब पैनल (open source): https://github.com/bitstreamott/web
- API contracts: https://github.com/bitstreamott/spec

## Releases कैसे बनते हैं

Bitstream [bitstreamott](https://github.com/bitstreamott) के अंतर्गत पाँच repositories में है:
`bitstream` (यह वाली: installer, releases), `web`, `docs`, `spec`
(public) और `core` (Go services, private)। एक release core में एक tag से
शुरू होती है। उसका CI linux-amd64 और linux-arm64 के लिए `bs-control`, `bs-node` और `bs-license`
build करता है, एक pinned web tag से पैनल बनाता है,
`SHA256SUMS` लिखता है और सब कुछ यहाँ एक Release के रूप में publish करता है। Binaries कभी किसी
repository में commit नहीं की जातीं। बदलाव [CHANGELOG.md](CHANGELOG.md) में दर्ज हैं।

## लाइसेंस

इस repository का कोड केवल GNU Affero General Public License v3.0 के अंतर्गत है (देखें [LICENSE](LICENSE))।
release binaries [TERMS.md](TERMS.md) की शर्तों का पालन करती हैं।
