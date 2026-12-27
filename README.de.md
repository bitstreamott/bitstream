<p align="center"><img src=".github/assets/banner.png" alt="Bitstream: OTT-Streaming-Panel" width="100%"></p>

# Bitstream

[English](README.md) | [Português](README.pt-BR.md) | [Español](README.es.md) | [Русский](README.ru.md) | [简体中文](README.zh-CN.md) | [日本語](README.ja.md) | [العربية](README.ar.md) | [हिन्दी](README.hi.md) | [Bahasa Indonesia](README.id.md) | [Français](README.fr.md) | **Deutsch** | [Türkçe](README.tr.md)

<p align="center"><a href="https://bitstreamott.com/get-license"><img src="https://img.shields.io/badge/Get%20your%20free%20license-bitstreamott.com-1e5a43?style=for-the-badge" alt="Holen Sie sich Ihre kostenlose Lizenz" height="36"></a> <a href="https://t.me/bitstreamott"><img src="https://img.shields.io/badge/Join%20the%20group-Telegram-229ED9?style=for-the-badge&logo=telegram&logoColor=white" alt="Der Telegram-Gruppe beitreten" height="36"></a></p>

> [!WARNING]
> **Beta, in aktiver Entwicklung.** Bitstream funktioniert auf unseren Testservern vollständig, ist aber noch nicht Version 1.0.
> Rechnen Sie mit Änderungen zwischen den Versionen und lesen Sie das [CHANGELOG](CHANGELOG.md), bevor Sie aktualisieren. Testen Sie es, bevor Sie echte Kunden darauf umziehen.

Bitstream ist ein Panel für den Betrieb von OTT-Streaming: Live-Kanäle, Filme, Serien,
Radio, Lines, Reseller und Streaming-Server (Nodes). Player verbinden sich
über eine Xtream-kompatible API.

<p align="center"><img src=".github/assets/dashboard.jpg" alt="Bitstream-Dashboard mit Beispieldaten" width="100%"></p>
<p align="center"><sub>Das Dashboard, mit Beispieldaten.</sub></p>

## Warum Bitstream

Die meisten Streaming-Panels dieser Art stammen heute von Xtream Codes ab, das 2019 eingestellt wurde. XUI.one und ähnliche Panels
behalten dessen Aufbau: PHP und MySQL im Anfragepfad, nginx vor allem, und Code, der geschlossen
oder schwer zu prüfen ist. Dieser Aufbau zeigt sein Alter:

- **Sicherheit.** Geschlossener PHP-Code auf jedem Server ist schwer zu prüfen, und Korrekturen hängen von einem einzigen Anbieter ab.
- **Alte Technik.** Er wurde für die Hardware und die Player der 2010er Jahre gebaut, nicht für Nodes mit 10 bis 25 Gbps.
- **Schwer zu betreiben.** Logs, Limits und Fehler verteilen sich auf viele einzelne Teile.

Bitstream ist eine unabhängige Neuentwicklung (Clean Room) mit demselben Umfang. Es behält die Xtream-kompatible Client-API, sodass die
Player, die Ihre Kunden bereits nutzen, weiter funktionieren, und ändert, was darunter liegt:

| | Panels aus der Xtream-Codes-Zeit (XUI.one und Forks) | Bitstream |
|---|---|---|
| Code | Geschlossen oder schwer zu prüfen | Panel, Installer, Dokumentation und API-Verträge sind offen (AGPL-3.0) |
| Backend | PHP + MySQL | Go, PostgreSQL und Redis |
| Videoauslieferung | nginx und PHP pro Anfrage | Ein Go-Prozess pro Server, zero-copy `sendfile` für Dateien |
| Kanäle | ffmpeg, mit Transcoding-Optionen | ffmpeg nur im Copy-Modus (keine Neukodierung, wenig CPU), ffmpeg 4.4 bis 8.x |
| Dienste | Ein gemeinsamer Stack pro Server | Ein Systembenutzer pro Dienst, kein root zur Laufzeit |
| Panel | Serverseitig erzeugte PHP-Seiten | Schnelle Single-Page-App auf Englisch, Portugiesisch und Spanisch |
| Preis | Kostenpflichtige Lizenzen | Kostenlos, ohne Limits bei Lines, Kanälen oder Servern ([kostenlose Lizenz holen](https://bitstreamott.com/get-license)) |

## Gemessene Leistung

Zahlen aus unseren eigenen Tests. Die Werkzeuge und die Methode liegen in den Repositories, Sie können sie also auf Ihren
Servern ausführen.

**Start eines Live-Kanals** (Zeit bis zum ersten Bild in VLC 3.0.21, Median aus 10 Durchläufen, echter Kanal):

| Fall | Vor der Optimierung | Bitstream heute |
|---|---|---|
| MPEG-TS | 1,72 s | **0,99 s** |
| HLS, Kanal läuft bereits | 2,23 s | **0,91 s** |
| HLS, Kanal startet kalt | etwa 5,5 s | **1,27 s** |
| On-Demand-Kanal (startet, wenn der erste Zuschauer kommt) | | **3,06 s** |

Das Panel beantwortet die Wiedergabeanfrage in etwa 1 ms, und der Server sendet das erste Byte in etwa 90 ms.
Jeder Zuschauer startet auf einem Keyframe, aus einem kurzen Puffer im Speicher.

**Wie viele Zuschauer ein Server aufnehmen kann**, bei 3 Mb/s pro Zuschauer (ein typischer Kanal):

| Netzwerkkarte | 1 Gb/s | 10 Gb/s | 25 Gb/s |
|---|---|---|---|
| Zuschauer, etwa | 330 | 3.300 | 8.300 |

Die Netzwerkkarte stößt zuerst an ihre Grenze. In unserem Loopback-Test haben 2 CPU-Kerne 14,5 Gb/s Live-Kanäle gesendet, ohne dass ein Zuschauer getrennt wurde oder zurückfiel.
Bei 3 Mb/s sind das etwa 4.800 Zuschauer. Diese Zahlen sind eine Schätzung aus diesem Test. Ein neuer Test mit 3 Mb/s wird sie bestätigen.

**Ein echter Server im Produktivbetrieb** (Dezember 2026): 64 CPU-Kerne, 187 GB Speicher, eine 10-Gb/s-Netzwerkkarte,
echte Kanäle und echte Zuschauer, gemessen über 10 Sekunden:

| Gemessen | Wert |
|---|---|
| Laufende Kanäle | 286 |
| Verbundene Zuschauer | etwa 227 |
| Download von den Quellen | 903 Mb/s, etwa 3,2 Mb/s pro Kanal |
| Upload zu den Zuschauern | 701 Mb/s, etwa 3,1 Mb/s pro Zuschauer |
| CPU, gesamter Server | etwa 3 % (etwa 2 von 64 Kernen), etwa 0,008 eines Kerns pro Kanal |
| Speicher | 13 GB von 187 GB belegt: etwa 4 GB ohne Kanäle, plus etwa 30 MB pro Kanal |

Nach diesen Zahlen, mit 20 % der 10 Gb/s als Reserve, kann dieser Server etwa **2.500 gleichzeitig laufende
Kanäle** (Download-Seite) und etwa **2.500 Zuschauer** (Upload-Seite) aufnehmen. Diese 2.500 Kanäle würden etwa
20 Kerne und etwa 80 GB Speicher belegen. Die Netzwerkkarte stößt zuerst an ihre Grenze. On-Demand-Kanäle zählen nur, solange jemand
zuschaut, Sie können also viel mehr davon anlegen. Bei höheren Bitraten sinken die Zahlen im gleichen Verhältnis: bei
6 Mb/s pro Kanal etwa 1.300 Kanäle. Das ist eine Schätzung aus einer einzigen Messung, kein Lasttest bis zur Grenze.

**CPU im Vergleich zu nginx**, 1.000 Zuschauer von Filmen mit 5 Mb/s über HTTP: Bitstream nutzt **15 % eines Kerns pro Gb/s**,
genauso viel wie nginx, mit 0 Neuverbindungen. Live-Kanäle sanken nach dem Bündeln der Schreibvorgänge von 62 % auf **32 %**
eines Kerns pro Gb/s. Der Panel-Proxy (`bs-edge`) läuft mit **14 bis 19 MB** Speicher.

**Im Vergleich zu einem Panel aus der Xtream-Codes-Zeit, zwei echte Server** (Dezember 2026). Beide liefern echte Kanäle an echte
Zuschauer über eine 10-Gb/s-Netzwerkkarte. Wir haben beide zum selben Zeitpunkt über 10 Sekunden gemessen, ohne zusätzlichen
Testverkehr:

| Gemessen | XUI One | Bitstream |
|---|---|---|
| CPU | 24 Kerne, Xeon E5-2650 v4 | 64 Kerne, Xeon Gold 6142 |
| Laufende Kanäle (ffmpeg) | 357 | 287 |
| Download von den Quellen | 1.028 Mb/s | 901 Mb/s |
| Upload zu den Zuschauern | 569 Mb/s | 702 Mb/s |
| Genutzte CPU | 21 % von 24 Kernen, etwa **5,0 Kerne** | 2,5 % von 64 Kernen, etwa **1,6 Kerne** |
| CPU pro Gb/s Verkehr (Download plus Upload) | etwa **3,2 Kerne** | etwa **1,0 Kern** |
| CPU pro laufendem Kanal | etwa 0,014 eines Kerns | etwa 0,006 eines Kerns |
| ffmpeg-Version | 4.0 (2018) | 8.x |
| Eigener Speicher des ffmpeg jedes Kanals (nicht geteilt) | etwa **4,5 MB** | etwa **14 MB** |
| Live-Segmente im Speicher | etwa **63 MB** pro Kanal (10-s-Segmente im RAM) | etwa **16 MB** pro Kanal (Node-Puffer) |
| Speicher von Panel und Auslieferung | PHP etwa **8,3 GB** | Panel etwa **0,4 GB**, Node etwa **4,7 GB** |
| Speicher der Datenbank | MySQL etwa **10 GB** | PostgreSQL etwa **0,8 GB** |
| **Speicherschätzung für 1.000 Live-Kanäle** | etwa **85 GB** | etwa **34 GB** |
| **CPU-Schätzung für 1.000 Live-Kanäle** | etwa **14 Kerne** | etwa **6 Kerne** |

Bei gleichem Verkehr nutzte Bitstream etwa **3 Mal weniger CPU**. Der Gold 6142 ist pro Kern etwa 20 % schneller,
ein fairer Unterschied liegt also bei etwa 2,5 Mal. Außerhalb von ffmpeg nutzte Bitstream weniger als die Hälfte des Speichers: Das Panel ist
ein einziger Go-Prozess statt Hunderter PHP-Prozesse. Speicher, den sich Prozesse teilen, wird einmal gezählt.
Die Schätzungen für 1.000 Kanäle nehmen die CPU pro Kanal von oben mal 1.000 und für den Speicher das, was jeder Kanal nutzt (ffmpeg plus seine Live-Segmente), mal 1.000,
plus das, was der Server ohne Kanäle nutzt (etwa 20 GB bei XUI One, etwa 4 GB bei Bitstream), bei etwa
derselben Zahl an Zuschauern wie heute. Die Segmente von XUI One sind der größte Teil: Es hält 6 Segmente von
10 Sekunden jedes Kanals im Speicher.

Das ist kein Labortest: Die Server, die Kanäle und die Zuschauer sind verschieden, und es ist eine einzige kurze
Messung. Ein Durchlauf beider Panels auf demselben Server, mit denselben Kanälen, ist noch geplant.

**Warum jeder Bitstream-Kanal mehr Speicher nutzt.** Das Programm ffmpeg und seine Bibliotheken werden einmal geladen und von
allen Kanälen geteilt, daher sind sie oben nicht gezählt. Was jeder Kanal selbst hinzufügt, sind etwa 14 MB mit ffmpeg 8.x
und etwa 4,5 MB mit ffmpeg 4.0. Seit Version 7 liest ffmpeg die Quelle und schreibt die Ausgabe in getrennten
Threads, mit einer Paketwarteschlange dazwischen: 3 Threads pro Kanal statt 1. Diese Warteschlangen und Threads machen den größten
Teil des Unterschieds aus. Bei 2.500 Kanälen sind das etwa 35 GB gegenüber etwa 11 GB.

**Was ffmpeg 8.x im Gegenzug bietet:**

- Eine langsame oder hängende Ausgabe hält das Lesen der Quelle nicht mehr an, weil Lesen und Schreiben in eigenen
  Threads laufen. Der Kanal hält seinen Puffer voll.
- Sieben Jahre Korrekturen in den Lesern für HLS, MPEG-TS und HTTP, also den Teilen, die ein Server im reinen Copy-Modus am meisten nutzt.
- Sicherheitskorrekturen. ffmpeg 4.0 erhält keine mehr, und es öffnet Streams aus Quellen, die Sie nicht kontrollieren.
- Neuere Formate im Stream, etwa AV1 sowie neuere HEVC- und Audioprofile, laufen unverändert durch.

Wenn auf einem kleinen Server der Speicher wichtiger ist als diese Punkte, kann jeder Kanal in seinen Einstellungen eine andere installierte Version
(4.4, 5.1, 6.1 oder 7.1) nutzen.

## Wie viel ein Server aufnehmen kann

Planen Sie mit **3 Mb/s pro Zuschauer** und 3 Mb/s für jeden Kanal, den der Server von seiner Quelle herunterlädt.
Ein Upload von 1 Gb/s bedient etwa **300 Zuschauer** (etwa 266 mit den 20 %, die wir als Reserve halten).

| Jeder | Nutzt |
|---|---|
| Zuschauer | 3 Mb/s Upload, etwa 50 KB Speicher |
| Kanal | 3 Mb/s Download, etwa 50 MB Speicher (ffmpeg und sein Puffer), einen kleinen Teil eines Kerns |
| Ein CPU-Kern | etwa 1.000 Zuschauer bei 3 Mb/s |

Auf einem kleinen VPS geht zuerst der Speicher aus, vor allem durch Kanäle. Der Einrichtungsassistent und die Node-Seite führen einen Test
auf dem Server aus (CPU, Speicher, Festplatte, Netzwerkkarte und ein Geschwindigkeitstest) und zeigen, wie viele Zuschauer und Kanäle er
aufnehmen kann. Diese Zahl wird zum Zuschauerlimit des Servers. Wenn Panel, PostgreSQL und Redis auf demselben
Server laufen, wird ihr Speicher zuerst reserviert. Festplattenplatz für Filme und das TV-Archiv wird nicht gezählt.
Bei 80 % dieses Zuschauerlimits oder des gemessenen Uploads warnt das Panel Sie. Es lehnt nie Zuschauer oder Kanäle ab.

## Was heute funktioniert

- Live-Kanäle mit ffmpeg im Copy-Modus oder mit niedriger Latenz auf Abruf (LLOD), Ersatzquellen mit automatischer Rückkehr zur Hauptquelle, und Start und Stopp auf Abruf.
- Auslieferung als MPEG-TS, HLS und adaptives HLS, in Go gebaut, mit schnellem Start auf einem Keyframe.
- Filme, Serien und Episoden, Radio sowie 24/7-Kanäle aus Ihren eigenen Filmen und Episoden.
- Xtream-kompatible Client-API: `player_api.php`, `get.php` (m3u und m3u_plus) und `xmltv.php`.
- Lines mit Verbindungslimits, Testzugängen, Tarifen, Bouquets, Kontrolle von Inhalten für Erwachsene und Live-Kick.
- Reseller und Sub-Reseller mit Guthaben, Tarifen und ihrem eigenen handytauglichen Panel.
- Live-Verbindungen, Verbindungsverlauf und Öffnungszeiten der Kanäle (Mittelwert und p95).
- Mehrere Server: Nodes, Proxy-Nodes, die die Nodes verbergen, ein Serverbaum und Installation mit einem Klick über SSH.
- Panel-Proxy (`bs-edge`) hinter Cloudflare, sodass niemand die echte IP des Panels findet.
- M3U-Import mit mehreren Quellen pro Kanal, EPG-Import und Zuordnung sowie TMDB-Daten.
- Werkzeuge: Massenbearbeitung und Massenlöschung, Kanalreihenfolge, Suchen und Ersetzen in Quellen.
- Dashboard mit Dienstprüfungen, CPU, Speicher und Bandbreite pro Maschine sowie allen Prozessen auf jeder Maschine.
- Sicherheit: 2FA, Rollen und Berechtigungen, Audit-Log, API-Schlüssel und signierte Wiedergabe-Tokens.
- Backups, Plugins, ein KI-Assistent für Logs und ein Einrichtungsassistent.
- Panel auf Englisch, Portugiesisch (Brasilien) und Spanisch, hell und dunkel.

## Roadmap

- Import aus anderen Panels im Xtream-Stil (Lines, Reseller, Kanäle und Filme).
- Ein direkter Benchmark gegen ein Panel aus der Xtream-Codes-Zeit auf demselben Server.
- Catch-up und Timeshift für jeden Kanal.
- MAG- und Enigma2-Geräte sowie RTMP-Eingang.
- Überwachte Ordner, die Filme und Serien mit TMDB-Daten hinzufügen.
- nginx mit Kernel-TLS für stark ausgelastete HTTPS-Filmserver.
- Mehr Tests auf neuen Servern (Hinzufügen einer zweiten Maschine, vollständige Wiederherstellung eines Backups), danach Version 1.0.

## Installation

1. Holen Sie sich Ihren kostenlosen Lizenzschlüssel unter **[bitstreamott.com/get-license](https://bitstreamott.com/get-license)**. Das dauert eine Minute, und der Einrichtungsassistent fragt danach. Schlüssel gibt es nur auf unserer Website, nie innerhalb eines Panels.
2. Auf einem neuen Server, als root:

```bash
curl -fsSL https://raw.githubusercontent.com/bitstreamott/bitstream/main/deploy/install.sh | sudo bash
```

3. Öffnen Sie die angezeigte Adresse und folgen Sie dem Einrichtungsassistenten. Der Assistent installiert
die Datenbank und Redis (oder verbindet Ihre eigenen), richtet auf Wunsch Streaming auf diesem Server ein,
aktiviert die Firewall und verbindet Cloudflare. Er erklärt jede
Auswahl im Verlauf. Weitere Server fügen Sie später im Panel hinzu.

Um die Panel-Adresse mit ihrem Zugangscode erneut zu sehen, führen Sie auf dem Server aus:

```bash
sudo bs-access code
```

Der Installer lädt die Version aus den
[Releases](https://github.com/bitstreamott/bitstream/releases) dieses
Repositorys herunter und prüft jede Datei gegen die `SHA256SUMS` der Version. Er hat zwei
Optionen: `--version v1.2.0` für eine bestimmte Version und `--dry-run`, um zu sehen, was er
tun würde, ohne etwas zu ändern. Führen Sie ihn auf einem installierten Server erneut aus, um
Bitstream zu aktualisieren.

## Voraussetzungen

- Ubuntu 22.04, Ubuntu 24.04 oder Debian 12, auf amd64 oder arm64. Vollständig getestet auf Ubuntu 24.04. Ubuntu 26.04 wird akzeptiert, ist aber noch nicht getestet.
- Root-Zugang und Internet auf dem Server.
- Ein kostenloser Lizenzschlüssel von [bitstreamott.com/get-license](https://bitstreamott.com/get-license). Ein Schlüssel funktioniert auf einem Panel.
- Eine Domain bei Cloudflare, in einem Konto, das nur für dieses Panel genutzt wird, und der Global API Key dieses Kontos für den Einrichtungsassistenten.

## Links

- Dokumentation: https://bitstreamott.github.io/docs/ ([Installationsanleitung](https://bitstreamott.github.io/docs/tutorials/install))
- Web-Panel (Open Source): https://github.com/bitstreamott/web
- API-Verträge: https://github.com/bitstreamott/spec

## Wie Versionen entstehen

Bitstream besteht aus fünf Repositories unter [bitstreamott](https://github.com/bitstreamott):
`bitstream` (dieses: Installer, Versionen), `web`, `docs`, `spec`
(öffentlich) und `core` (die Go-Dienste, privat). Eine Version beginnt mit einem Tag
in core. Dessen CI baut `bs-control`, `bs-node` und `bs-license` für
linux-amd64 und linux-arm64, das Panel aus einem festgelegten web-Tag, schreibt
`SHA256SUMS` und veröffentlicht alles hier als Release. Binärdateien werden nie
in ein Repository eingecheckt. Änderungen stehen in [CHANGELOG.md](CHANGELOG.md).

## Lizenz

Der Code in diesem Repository steht ausschließlich unter der GNU Affero General Public License v3.0 (siehe [LICENSE](LICENSE)).
Für die Binärdateien der Versionen gelten die Bedingungen in [TERMS.md](TERMS.md).
