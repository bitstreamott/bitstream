<p align="center"><img src=".github/assets/banner.png" alt="Bitstream: OTT yayın paneli" width="100%"></p>

# Bitstream

[English](README.md) | [Português](README.pt-BR.md) | [Español](README.es.md) | [Русский](README.ru.md) | [简体中文](README.zh-CN.md) | [日本語](README.ja.md) | [العربية](README.ar.md) | [हिन्दी](README.hi.md) | [Bahasa Indonesia](README.id.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | **Türkçe**

<p align="center"><a href="https://bitstreamott.com/get-license"><img src="https://img.shields.io/badge/Get%20your%20free%20license-bitstreamott.com-1e5a43?style=for-the-badge" alt="Ücretsiz lisansınızı alın" height="36"></a> <a href="https://t.me/bitstreamott"><img src="https://img.shields.io/badge/Join%20the%20group-Telegram-229ED9?style=for-the-badge&logo=telegram&logoColor=white" alt="Telegram grubuna katılın" height="36"></a></p>

> [!WARNING]
> **Beta, aktif geliştirme aşamasında.** Bitstream test sunucularımızda baştan sona çalışıyor, ancak henüz 1.0 sürümü değil.
> Sürümler arasında değişiklik olabilir. Güncellemeden önce [CHANGELOG](CHANGELOG.md) dosyasını okuyun. Gerçek müşterileri taşımadan önce test edin.

Bitstream, OTT yayını yönetmek için bir paneldir: canlı kanallar, filmler, diziler,
radyo, hatlar, bayiler ve yayın sunucuları (node). Oynatıcılar
Xtream uyumlu bir API üzerinden bağlanır.

<p align="center"><img src=".github/assets/dashboard.jpg" alt="Örnek verilerle Bitstream kontrol paneli" width="100%"></p>
<p align="center"><sub>Örnek verilerle kontrol paneli.</sub></p>

## Neden Bitstream

Bu türdeki yayın panellerinin çoğu bugün, 2019'da kapatılan Xtream Codes'tan türemiştir. XUI.one ve benzeri paneller
onun tasarımını korur: istek yolunda PHP ve MySQL, her şeyin önünde nginx ve kapalı
ya da denetlenmesi zor bir kod. Bu tasarım yaşını gösteriyor:

- **Güvenlik.** Her sunucudaki kapalı PHP kodunu incelemek zordur ve düzeltmeler tek bir sağlayıcıya bağlıdır.
- **Eski altyapı.** 10 ila 25 Gbps node'lar için değil, 2010'ların donanımı ve oynatıcıları için yapılmıştır.
- **Yönetmesi zor.** Kayıtlar, limitler ve arızalar birçok parçaya dağılmıştır.

Bitstream, aynı kapsamla sıfırdan ve bağımsız olarak (clean room) yeniden yazılmıştır. Xtream uyumlu istemci API'sini korur, böylece
müşterilerinizin zaten kullandığı oynatıcılar çalışmaya devam eder, ve alttaki yapıyı değiştirir:

| | Xtream Codes dönemi panelleri (XUI.one ve türevleri) | Bitstream |
|---|---|---|
| Kod | Kapalı ya da denetlenmesi zor | Panel, kurulum aracı, belgeler ve API sözleşmeleri açık (AGPL-3.0) |
| Arka uç | PHP + MySQL | Go, PostgreSQL ve Redis |
| Video dağıtımı | İstek başına nginx ve PHP | Sunucu başına tek Go süreci, dosyalar için zero-copy `sendfile` |
| Kanallar | Transcoding seçenekleriyle ffmpeg | Yalnızca ffmpeg copy (yeniden kodlama yok, düşük CPU), ffmpeg 4.4 ile 8.x arası |
| Hizmetler | Sunucu başına tek ortak yapı | Hizmet başına bir sistem kullanıcısı, çalışma sırasında root yok |
| Panel | Sunucuda oluşturulan PHP sayfaları | İngilizce, Portekizce ve İspanyolca hızlı tek sayfa uygulama |
| Fiyat | Ücretli lisanslar | Ücretsiz, hat, kanal veya sunucu limiti yok ([ücretsiz lisans alın](https://bitstreamott.com/get-license)) |

## Ölçülen performans

Rakamlar kendi testlerimizden alınmıştır. Araçlar ve yöntem depolarda bulunur, böylece bunları kendi
sunucularınızda çalıştırabilirsiniz.

**Canlı kanal başlangıcı** (VLC 3.0.21'de ilk görüntüye kadar geçen süre, 10 denemenin medyanı, gerçek kanal):

| Durum | İyileştirmeden önce | Bitstream şimdi |
|---|---|---|
| MPEG-TS | 1,72 s | **0,99 s** |
| HLS, kanal zaten çalışıyor | 2,23 s | **0,91 s** |
| HLS, kanal soğuk başlıyor | yaklaşık 5,5 s | **1,27 s** |
| İsteğe bağlı kanal (ilk izleyici geldiğinde başlar) | | **3,06 s** |

Panel oynatma isteğine yaklaşık 1 ms'de yanıt verir ve sunucu ilk baytı yaklaşık 90 ms'de gönderir.
Her izleyici, bellekte tutulan kısa bir tampondan, bir anahtar karede başlar.

**Bir sunucu kaç izleyici alabilir**, izleyici başına 3 Mb/s ile (tipik bir kanal):

| Ağ kartı | 1 Gb/s | 10 Gb/s | 25 Gb/s |
|---|---|---|---|
| İzleyici, yaklaşık | 330 | 3.300 | 8.300 |

İlk sınıra ulaşan ağ kartıdır. Loopback testimizde 2 CPU çekirdeği 14,5 Gb/s canlı kanal gönderdi, hiçbir izleyici düşmedi veya geride kalmadı.
3 Mb/s ile bu yaklaşık 4.800 izleyici eder. Bu rakamlar o testten çıkan bir tahmindir. 3 Mb/s ile yapılacak yeni bir test bunları doğrulayacak.

**Üretimdeki gerçek bir sunucu** (Aralık 2026): 64 CPU çekirdeği, 187 GB bellek, 10 Gb/s ağ kartı,
gerçek kanallar ve gerçek izleyiciler, 10 saniye boyunca ölçüldü:

| Ölçülen | Değer |
|---|---|
| Çalışan kanallar | 286 |
| Bağlı izleyiciler | yaklaşık 227 |
| Kaynaklardan indirme | 903 Mb/s, kanal başına yaklaşık 3,2 Mb/s |
| İzleyicilere yükleme | 701 Mb/s, izleyici başına yaklaşık 3,1 Mb/s |
| CPU, tüm sunucu | yaklaşık %3 (64 çekirdeğin yaklaşık 2'si), kanal başına bir çekirdeğin yaklaşık 0,008'i |
| Bellek | 187 GB'ın 13 GB'ı kullanımda: kanallar olmadan yaklaşık 4 GB, artı kanal başına yaklaşık 30 MB |

Bu rakamlara göre, 10 Gb/s'nin %20'sini yedek tutarak bu sunucu **aynı anda çalışan yaklaşık 2.500
kanal** (indirme tarafı) ve yaklaşık **2.500 izleyici** (yükleme tarafı) alabilir. Bu 2.500 kanal yaklaşık
20 çekirdek ve yaklaşık 80 GB bellek kullanır. İlk sınıra ulaşan ağ kartıdır. İsteğe bağlı kanallar yalnızca biri
izlerken sayılır, bu yüzden çok daha fazlasını kaydedebilirsiniz. Daha yüksek bit hızlarında rakamlar aynı oranda düşer:
kanal başına 6 Mb/s ile yaklaşık 1.300 kanal. Bu tek bir ölçümden çıkan bir tahmindir, sınıra kadar yapılmış bir yük testi değildir.

**nginx ile CPU karşılaştırması**, HTTP üzerinden 5 Mb/s ile film izleyen 1.000 izleyici: Bitstream **Gb/s başına bir çekirdeğin %15'ini** kullanır,
nginx ile aynı, 0 yeniden bağlanma ile. Canlı kanallar, yazmalar gruplandıktan sonra Gb/s başına bir çekirdeğin %62'sinden **%32'sine** indi.
Panel proxy'si (`bs-edge`) **14 ila 19 MB** bellekle çalışır.

**Xtream Codes dönemi bir panele karşı, iki gerçek sunucu** (Aralık 2026). İkisi de 10 Gb/s ağ kartı üzerinden gerçek kanalları gerçek
izleyicilere sunuyor. İkisini aynı anda, 10 saniye boyunca, test trafiği eklemeden
ölçtük:

| Ölçülen | XUI One | Bitstream |
|---|---|---|
| CPU | 24 çekirdek, Xeon E5-2650 v4 | 64 çekirdek, Xeon Gold 6142 |
| Çalışan kanallar (ffmpeg) | 357 | 287 |
| Kaynaklardan indirme | 1.028 Mb/s | 901 Mb/s |
| İzleyicilere yükleme | 569 Mb/s | 702 Mb/s |
| Kullanılan CPU | 24 çekirdeğin %21'i, yaklaşık **5,0 çekirdek** | 64 çekirdeğin %2,5'i, yaklaşık **1,6 çekirdek** |
| Gb/s trafik başına CPU (indirme artı yükleme) | yaklaşık **3,2 çekirdek** | yaklaşık **1,0 çekirdek** |
| Çalışan kanal başına CPU | bir çekirdeğin yaklaşık 0,014'ü | bir çekirdeğin yaklaşık 0,006'sı |
| ffmpeg sürümü | 4.0 (2018) | 8.x |
| Her kanalın kendi ffmpeg belleği (paylaşılmayan) | yaklaşık **4,5 MB** | yaklaşık **14 MB** |
| Bellekte tutulan canlı segmentler | kanal başına yaklaşık **63 MB** (RAM'de 10 s'lik segmentler) | kanal başına yaklaşık **16 MB** (node tamponu) |
| Panel ve dağıtım belleği | PHP yaklaşık **8,3 GB** | panel yaklaşık **0,4 GB**, node yaklaşık **4,7 GB** |
| Veritabanı belleği | MySQL yaklaşık **10 GB** | PostgreSQL yaklaşık **0,8 GB** |
| **1.000 canlı kanal için bellek tahmini** | yaklaşık **85 GB** | yaklaşık **34 GB** |
| **1.000 canlı kanal için CPU tahmini** | yaklaşık **14 çekirdek** | yaklaşık **6 çekirdek** |

Aynı trafik için Bitstream yaklaşık **3 kat daha az CPU** kullandı. Gold 6142 çekirdek başına yaklaşık %20 daha hızlıdır,
bu yüzden adil fark yaklaşık 2,5 kattır. ffmpeg dışında Bitstream belleğin yarısından azını kullandı: panel
yüzlerce PHP süreci yerine tek bir Go sürecidir. Süreçler arasında paylaşılan bellek bir kez sayılır.
1.000 kanal tahminleri, yukarıdaki kanal başına CPU'yu 1.000 ile çarpar. Bellek için her kanalın kullandığını (ffmpeg artı canlı segmentleri) 1.000 ile çarpar,
buna sunucunun kanallar olmadan kullandığını ekler (XUI One için yaklaşık 20 GB, Bitstream için yaklaşık 4 GB). İzleyici sayısı
bugünküyle yaklaşık aynı kabul edilir. En büyük kısım XUI One segmentleridir: her kanalın 10 saniyelik
6 segmentini bellekte tutar.

Bu bir laboratuvar testi değildir: sunucular, kanallar ve izleyiciler farklıdır ve tek bir kısa
ölçümdür. İki panelin aynı sunucuda, aynı kanallarla çalıştırılması hâlâ planlanmaktadır.

**Her Bitstream kanalı neden daha fazla bellek kullanır.** ffmpeg programı ve kütüphaneleri bir kez yüklenir ve
tüm kanallar tarafından paylaşılır, bu yüzden yukarıda sayılmazlar. Her kanalın kendi başına eklediği bellek ffmpeg 8.x ile yaklaşık 14 MB,
ffmpeg 4.0 ile yaklaşık 4,5 MB'dir. ffmpeg, 7 sürümünden beri kaynağı okumayı ve çıktıyı yazmayı ayrı
iş parçacıklarında yapar ve aralarında bir paket kuyruğu bulunur: kanal başına 1 yerine 3 iş parçacığı. Farkın büyük bölümü bu kuyruklardan
ve iş parçacıklarından gelir. 2.500 kanal için bu, yaklaşık 11 GB'a karşı yaklaşık 35 GB eder.

**ffmpeg 8.x karşılığında ne sağlar:**

- Yavaş ya da takılmış bir çıktı artık kaynağın okunmasını durdurmaz, çünkü okuma ve yazma kendi
  iş parçacıklarında çalışır. Kanal tamponunu dolu tutar.
- HLS, MPEG-TS ve HTTP okuyucularında yedi yıllık düzeltmeler. Bunlar yalnızca copy kullanan bir sunucunun en çok kullandığı kısımlardır.
- Güvenlik düzeltmeleri. ffmpeg 4.0 artık bunları almıyor ve kontrol etmediğiniz kaynaklardan gelen yayınları açıyor.
- Yayın içindeki daha yeni biçimler, örneğin AV1 ile daha yeni HEVC ve ses profilleri, değişmeden geçer.

Küçük bir sunucuda bellek bu noktalardan daha önemliyse, her kanal kendi ayarlarında kurulu başka bir sürümü
(4.4, 5.1, 6.1 veya 7.1) kullanabilir.

## Bir sunucu ne kadar alabilir

**İzleyici başına 3 Mb/s** ile ve sunucunun kaynağından indirdiği her kanal için 3 Mb/s ile planlayın.
1 Gb/s yükleme yaklaşık **300 izleyiciye** hizmet verir (yedek tuttuğumuz %20 ile yaklaşık 266).

| Her biri | Kullanır |
|---|---|
| İzleyici | 3 Mb/s yükleme, yaklaşık 50 KB bellek |
| Kanal | 3 Mb/s indirme, yaklaşık 50 MB bellek (ffmpeg ve tamponu), bir çekirdeğin küçük bir kısmı |
| Bir CPU çekirdeği | 3 Mb/s ile yaklaşık 1.000 izleyici |

Küçük bir VPS'te önce bellek biter, çoğunlukla kanallar yüzünden. Kurulum sihirbazı ve node sayfası sunucuda bir test
çalıştırır (CPU, bellek, disk, ağ kartı ve hız testi) ve sunucunun kaç izleyici ve kanal
alabileceğini gösterir. Bu sayı sunucunun izleyici limiti olur. Panel, PostgreSQL ve Redis aynı
sunucuda çalıştığında önce onların belleği ayrılır. Filmler ve TV arşivi için disk sayılmaz.
Bu izleyici limitinin veya ölçülen yüklemenin %80'inde panel sizi uyarır. İzleyicileri veya kanalları asla reddetmez.

## Bugün çalışanlar

- ffmpeg copy veya isteğe bağlı düşük gecikme (LLOD) ile canlı kanallar, ana kaynağa otomatik dönüşlü yedek kaynaklar, isteğe bağlı başlatma ve durdurma.
- Go ile yazılmış MPEG-TS, HLS ve uyarlanabilir HLS dağıtımı, anahtar karede hızlı başlangıç ile.
- Filmler, diziler ve bölümler, radyo ve kendi film ve bölümlerinizden oluşturulan 7/24 kanallar.
- Xtream uyumlu istemci API'si: `player_api.php`, `get.php` (m3u ve m3u_plus) ve `xmltv.php`.
- Bağlantı limitleri, denemeler, paketler, buketler, yetişkin içerik denetimi ve canlı atma özellikli hatlar.
- Kredi, paket ve kendi telefon uyumlu paneline sahip bayiler ve alt bayiler.
- Canlı bağlantılar, bağlantı geçmişi ve kanal açılış süreleri (ortalama ve p95).
- Birden çok sunucu: node'lar, node'ları gizleyen proxy node'lar, sunucu ağacı ve SSH üzerinden tek tıkla kurulum.
- Cloudflare arkasında panel proxy'si (`bs-edge`), böylece kimse panelin gerçek IP'sini bulamaz.
- Kanal başına birden çok kaynakla M3U içe aktarma, EPG içe aktarma ve eşleme, ve TMDB verileri.
- Araçlar: toplu düzenleme ve toplu silme, kanal sırası, kaynaklarda bul ve değiştir.
- Hizmet kontrolleri, makine başına CPU, bellek ve bant genişliği ve her makinedeki tüm süreçleri gösteren kontrol paneli.
- Güvenlik: 2FA, roller ve izinler, denetim kaydı, API anahtarları ve imzalı oynatma belirteçleri.
- Yedekler, eklentiler, kayıtlar için bir yapay zekâ asistanı ve bir kurulum sihirbazı.
- İngilizce, Portekizce (Brezilya) ve İspanyolca panel, açık ve koyu tema.

## Yol haritası

- Diğer Xtream tarzı panellerden içe aktarma (hatlar, bayiler, kanallar ve filmler).
- Aynı sunucuda Xtream Codes dönemi bir panele karşı yan yana bir benchmark.
- Tüm kanallar için catch-up ve timeshift.
- MAG ve Enigma2 cihazları ve RTMP girişi.
- TMDB verileriyle film ve dizi ekleyen izlenen klasörler.
- Çok yoğun HTTPS film sunucuları için kernel TLS ile nginx.
- Yeni sunucularda daha fazla test (ikinci makinenin katılması, tam yedek geri yükleme), ardından 1.0 sürümü.

## Kurulum

1. Ücretsiz lisans anahtarınızı **[bitstreamott.com/get-license](https://bitstreamott.com/get-license)** adresinden alın. Bir dakika sürer ve kurulum sihirbazı bunu ister. Anahtarlar yalnızca sitemizden gelir, asla bir panelin içinden gelmez.
2. Yeni bir sunucuda, root olarak:

```bash
curl -fsSL https://raw.githubusercontent.com/bitstreamott/bitstream/main/deploy/install.sh | sudo bash
```

3. Yazdırdığı adresi açın ve kurulum sihirbazını izleyin. Sihirbaz
veritabanını ve Redis'i kurar (veya sizinkine bağlanır), isterseniz yayını bu sunucuya
yerleştirir, güvenlik duvarını açar ve Cloudflare'i bağlar. Her seçimi
ilerledikçe açıklar. Daha fazla sunucuyu daha sonra panelden ekleyin.

Panel adresini erişim koduyla tekrar görmek için sunucuda şunu çalıştırın:

```bash
sudo bs-access code
```

Kurulum aracı sürümü bu deponun
[Releases](https://github.com/bitstreamott/bitstream/releases) bölümünden indirir ve
her dosyayı sürümün `SHA256SUMS` dosyasıyla doğrular. İki
seçeneği vardır: belirli bir sürüm için `--version v1.2.0` ve hiçbir şeyi değiştirmeden
ne yapacağını görmek için `--dry-run`. Bitstream'i güncellemek için kurulu bir sunucuda
tekrar çalıştırın.

## Gereksinimler

- amd64 veya arm64 üzerinde Ubuntu 22.04, Ubuntu 24.04 veya Debian 12. Ubuntu 24.04 üzerinde baştan sona test edildi. Ubuntu 26.04 kabul edilir ancak henüz test edilmedi.
- Sunucuda root erişimi ve internet.
- [bitstreamott.com/get-license](https://bitstreamott.com/get-license) adresinden ücretsiz bir lisans anahtarı. Bir anahtar tek bir panelde çalışır.
- Cloudflare'de, yalnızca bu panel için kullanılan bir hesapta bir alan adı ve kurulum sihirbazı için o hesabın Global API Key'i.

## Bağlantılar

- Belgeler: https://bitstreamott.github.io/docs/ ([kurulum eğitimi](https://bitstreamott.github.io/docs/tutorials/install))
- Web paneli (açık kaynak): https://github.com/bitstreamott/web
- API sözleşmeleri: https://github.com/bitstreamott/spec

## Sürümler nasıl hazırlanır

Bitstream, [bitstreamott](https://github.com/bitstreamott) altındaki beş depodan oluşur:
`bitstream` (bu depo: kurulum aracı, sürümler), `web`, `docs`, `spec`
(açık) ve `core` (Go hizmetleri, özel). Bir sürüm core'da bir tag ile
başlar. Onun CI'ı linux-amd64 ve linux-arm64 için `bs-control`, `bs-node` ve `bs-license` derler,
paneli sabitlenmiş bir web tag'inden oluşturur,
`SHA256SUMS` dosyasını yazar ve her şeyi burada bir Release olarak yayınlar. İkili dosyalar hiçbir
depoya asla eklenmez. Değişiklikler [CHANGELOG.md](CHANGELOG.md) dosyasında listelenir.

## Lisans

Bu depodaki kod yalnızca GNU Affero General Public License v3.0 kapsamındadır ([LICENSE](LICENSE) dosyasına bakın).
Sürüm ikili dosyaları [TERMS.md](TERMS.md) içindeki koşullara tabidir.
