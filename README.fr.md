<p align="center"><img src=".github/assets/banner.png" alt="Bitstream : panneau de streaming OTT" width="100%"></p>

# Bitstream

[English](README.md) | [Português](README.pt-BR.md) | [Español](README.es.md) | [Русский](README.ru.md) | [简体中文](README.zh-CN.md) | [日本語](README.ja.md) | [العربية](README.ar.md) | [हिन्दी](README.hi.md) | [Bahasa Indonesia](README.id.md) | **Français** | [Deutsch](README.de.md) | [Türkçe](README.tr.md)

<p align="center"><a href="https://bitstreamott.com/get-license"><img src="https://img.shields.io/badge/Get%20your%20free%20license-bitstreamott.com-1e5a43?style=for-the-badge" alt="Obtenez votre licence gratuite" height="36"></a> <a href="https://t.me/bitstreamott"><img src="https://img.shields.io/badge/Join%20the%20group-Telegram-229ED9?style=for-the-badge&logo=telegram&logoColor=white" alt="Rejoindre le groupe Telegram" height="36"></a></p>

> [!WARNING]
> **Bêta, en développement actif.** Bitstream fonctionne de bout en bout sur nos serveurs de test, mais ce n'est pas encore la version 1.0.
> Attendez-vous à des changements entre les versions et lisez le [CHANGELOG](CHANGELOG.md) avant de mettre à jour. Testez-le avant d'y transférer de vrais clients.

Bitstream est un panneau pour exploiter du streaming OTT : chaînes en direct, films, séries,
radio, lignes, revendeurs et serveurs de streaming (nœuds). Les lecteurs se connectent
via une API compatible Xtream.

<p align="center"><img src=".github/assets/dashboard.jpg" alt="Tableau de bord de Bitstream avec des données d'exemple" width="100%"></p>
<p align="center"><sub>Le tableau de bord, avec des données d'exemple.</sub></p>

## Pourquoi Bitstream

La plupart des panneaux de streaming de ce type descendent aujourd'hui de Xtream Codes, fermé en 2019. XUI.one et les panneaux similaires
gardent sa conception : PHP et MySQL dans le chemin des requêtes, nginx devant tout, et un code fermé
ou difficile à auditer. Cette conception montre son âge :

- **Sécurité.** Un code PHP fermé sur chaque serveur est difficile à vérifier, et les correctifs dépendent d'un seul éditeur.
- **Technologie ancienne.** Elle a été conçue pour le matériel et les lecteurs des années 2010, pas pour des nœuds de 10 à 25 Gbps.
- **Difficile à exploiter.** Les journaux, les limites et les pannes sont répartis entre de nombreux composants.

Bitstream est une réécriture indépendante (clean room) avec le même périmètre. Il garde l'API client compatible Xtream, donc les
lecteurs que vos clients utilisent déjà continuent de fonctionner, et il change ce qui se trouve en dessous :

| | Panneaux de l'ère Xtream Codes (XUI.one et dérivés) | Bitstream |
|---|---|---|
| Code | Fermé ou difficile à auditer | Panneau, installateur, documentation et contrats d'API ouverts (AGPL-3.0) |
| Backend | PHP + MySQL | Go, PostgreSQL et Redis |
| Diffusion vidéo | nginx et PHP par requête | Un seul processus Go par serveur, `sendfile` zero-copy pour les fichiers |
| Chaînes | ffmpeg, avec options de transcodage | ffmpeg en copie uniquement (sans réencodage, peu de CPU), ffmpeg 4.4 à 8.x |
| Services | Une pile partagée par serveur | Un utilisateur système par service, pas de root à l'exécution |
| Panneau | Pages PHP générées par le serveur | Application monopage rapide en anglais, portugais et espagnol |
| Prix | Licences payantes | Gratuit, sans limite de lignes, de chaînes ou de serveurs ([obtenir une licence gratuite](https://bitstreamott.com/get-license)) |

## Performances mesurées

Chiffres issus de nos propres tests. Les outils et la méthode sont dans les dépôts, vous pouvez donc les exécuter sur vos
serveurs.

**Démarrage d'une chaîne en direct** (temps jusqu'à la première image dans VLC 3.0.21, médiane de 10 essais, chaîne réelle) :

| Cas | Avant optimisation | Bitstream aujourd'hui |
|---|---|---|
| MPEG-TS | 1,72 s | **0,99 s** |
| HLS, chaîne déjà en cours | 2,23 s | **0,91 s** |
| HLS, chaîne démarrée à froid | environ 5,5 s | **1,27 s** |
| Chaîne à la demande (démarre à l'arrivée du premier spectateur) | | **3,06 s** |

Le panneau répond à la demande de lecture en environ 1 ms et le serveur envoie le premier octet en environ 90 ms.
Chaque spectateur démarre sur une image clé, à partir d'un court tampon gardé en mémoire.

**Combien de spectateurs un serveur peut accepter**, à 3 Mb/s par spectateur (une chaîne typique) :

| Carte réseau | 1 Gb/s | 10 Gb/s | 25 Gb/s |
|---|---|---|---|
| Spectateurs, environ | 330 | 3 300 | 8 300 |

La carte réseau atteint sa limite en premier. Dans notre test en loopback, 2 cœurs CPU ont envoyé 14,5 Gb/s de chaînes en direct sans aucun spectateur déconnecté ni en retard.
À 3 Mb/s, cela fait environ 4 800 spectateurs. Ces chiffres sont une estimation tirée de ce test. Un nouveau test à 3 Mb/s les confirmera.

**Un vrai serveur en production** (décembre 2026) : 64 cœurs CPU, 187 GB de mémoire, une carte réseau de 10 Gb/s,
de vraies chaînes et de vrais spectateurs, mesuré sur 10 secondes :

| Mesure | Valeur |
|---|---|
| Chaînes en cours | 286 |
| Spectateurs connectés | environ 227 |
| Téléchargement depuis les sources | 903 Mb/s, environ 3,2 Mb/s par chaîne |
| Envoi vers les spectateurs | 701 Mb/s, environ 3,1 Mb/s par spectateur |
| CPU, serveur entier | environ 3 % (environ 2 des 64 cœurs), environ 0,008 d'un cœur par chaîne |
| Mémoire | 13 GB sur 187 GB utilisés : environ 4 GB sans chaînes, plus environ 30 MB par chaîne |

D'après ces chiffres, en gardant 20 % des 10 Gb/s en réserve, ce serveur peut accepter environ **2 500 chaînes en cours en
même temps** (côté téléchargement) et environ **2 500 spectateurs** (côté envoi). Ces 2 500 chaînes utiliseraient environ
20 cœurs et environ 80 GB de mémoire. La carte réseau atteint sa limite en premier. Les chaînes à la demande ne comptent que lorsque quelqu'un
les regarde, vous pouvez donc en enregistrer beaucoup plus. Avec des débits plus élevés, les chiffres baissent dans la même proportion : à
6 Mb/s par chaîne, environ 1 300 chaînes. C'est une estimation tirée d'une seule mesure, pas un test de charge jusqu'à la limite.

**CPU par rapport à nginx**, 1 000 spectateurs de films à 5 Mb/s en HTTP : Bitstream utilise **15 % d'un cœur par Gb/s**,
autant que nginx, avec 0 reconnexion. Les chaînes en direct sont passées de 62 % à **32 %** d'un cœur par Gb/s après
le regroupement des écritures. Le proxy du panneau (`bs-edge`) fonctionne avec **14 à 19 MB** de mémoire.

**Face à un panneau de l'ère Xtream Codes, deux vrais serveurs** (décembre 2026). Les deux servent de vraies chaînes et de vrais
spectateurs sur une carte réseau de 10 Gb/s. Nous avons mesuré les deux au même moment, sur 10 secondes, sans ajouter de trafic
de test :

| Mesure | XUI One | Bitstream |
|---|---|---|
| CPU | 24 cœurs, Xeon E5-2650 v4 | 64 cœurs, Xeon Gold 6142 |
| Chaînes en cours (ffmpeg) | 357 | 287 |
| Téléchargement depuis les sources | 1 028 Mb/s | 901 Mb/s |
| Envoi vers les spectateurs | 569 Mb/s | 702 Mb/s |
| CPU utilisé | 21 % de 24 cœurs, environ **5,0 cœurs** | 2,5 % de 64 cœurs, environ **1,6 cœur** |
| CPU par Gb/s de trafic (téléchargement plus envoi) | environ **3,2 cœurs** | environ **1,0 cœur** |
| CPU par chaîne en cours | environ 0,014 d'un cœur | environ 0,006 d'un cœur |
| Version de ffmpeg | 4.0 (2018) | 8.x |
| Mémoire propre au ffmpeg de chaque chaîne (non partagée) | environ **4,5 MB** | environ **14 MB** |
| Segments en direct gardés en mémoire | environ **63 MB** par chaîne (segments de 10 s en RAM) | environ **16 MB** par chaîne (tampon du nœud) |
| Mémoire du panneau et de la diffusion | PHP environ **8,3 GB** | panneau environ **0,4 GB**, nœud environ **4,7 GB** |
| Mémoire de la base de données | MySQL environ **10 GB** | PostgreSQL environ **0,8 GB** |
| **Estimation de mémoire pour 1 000 chaînes en direct** | environ **85 GB** | environ **34 GB** |
| **Estimation de CPU pour 1 000 chaînes en direct** | environ **14 cœurs** | environ **6 cœurs** |

Pour le même trafic, Bitstream a utilisé environ **3 fois moins de CPU**. Le Gold 6142 est environ 20 % plus rapide par cœur,
donc une différence juste est d'environ 2,5 fois. En dehors de ffmpeg, Bitstream a utilisé moins de la moitié de la mémoire : le panneau est
un seul processus Go au lieu de centaines de processus PHP. La mémoire partagée entre processus est comptée une seule fois.
Les estimations pour 1 000 chaînes prennent le CPU par chaîne ci-dessus multiplié par 1 000 et, pour la mémoire, ce que chaque chaîne utilise (ffmpeg plus ses segments en direct) multiplié par 1 000,
plus ce que le serveur utilise sans chaînes (environ 20 GB pour XUI One, environ 4 GB pour Bitstream), avec à peu près
le même nombre de spectateurs qu'aujourd'hui. Les segments de XUI One sont la plus grande part : il garde en mémoire 6 segments de
10 secondes de chaque chaîne.

Ce n'est pas un test en laboratoire : les serveurs, les chaînes et les spectateurs sont différents, et il s'agit d'une seule mesure
courte. Un essai des deux panneaux sur le même serveur, avec les mêmes chaînes, est encore prévu.

**Pourquoi chaque chaîne Bitstream utilise plus de mémoire.** Le programme ffmpeg et ses bibliothèques sont chargés une seule fois et partagés
par toutes les chaînes, ils ne sont donc pas comptés ci-dessus. Ce que chaque chaîne ajoute elle-même est d'environ 14 MB avec ffmpeg 8.x
et d'environ 4,5 MB avec ffmpeg 4.0. Depuis la version 7, ffmpeg lit la source et écrit la sortie dans des threads
séparés, avec une file de paquets entre eux : 3 threads par chaîne au lieu de 1. Ces files et ces threads représentent la plus grande
partie de la différence. Pour 2 500 chaînes, cela fait environ 35 GB contre environ 11 GB.

**Ce que ffmpeg 8.x apporte en échange :**

- Une sortie lente ou bloquée n'arrête plus la lecture de la source, car la lecture et l'écriture s'exécutent dans leurs
  propres threads. La chaîne garde son tampon plein.
- Sept ans de corrections dans les lecteurs HLS, MPEG-TS et HTTP, qui sont les parties qu'un serveur en copie uniquement utilise le plus.
- Des correctifs de sécurité. ffmpeg 4.0 n'en reçoit plus, et il ouvre des flux provenant de sources que vous ne contrôlez pas.
- Les formats plus récents à l'intérieur du flux, comme AV1 et les profils HEVC et audio plus récents, passent sans modification.

Si la mémoire compte plus que ces points sur un petit serveur, chaque chaîne peut utiliser une autre version installée
(4.4, 5.1, 6.1 ou 7.1) dans ses paramètres.

## Capacité d'un serveur

Prévoyez **3 Mb/s par spectateur**, et 3 Mb/s pour chaque chaîne que le serveur télécharge depuis sa source.
Un envoi de 1 Gb/s sert environ **300 spectateurs** (environ 266 avec les 20 % que nous gardons en réserve).

| Chaque | Utilise |
|---|---|
| Spectateur | 3 Mb/s d'envoi, environ 50 KB de mémoire |
| Chaîne | 3 Mb/s de téléchargement, environ 50 MB de mémoire (ffmpeg et son tampon), une petite partie d'un cœur |
| Un cœur CPU | environ 1 000 spectateurs à 3 Mb/s |

Sur un petit VPS, la mémoire s'épuise en premier, surtout à cause des chaînes. L'assistant d'installation et la page du nœud exécutent un test
sur le serveur (CPU, mémoire, disque, carte réseau et test de débit) et indiquent combien de spectateurs et de chaînes il
peut accepter. Ce nombre devient la limite de spectateurs du serveur. Quand le panneau, PostgreSQL et Redis tournent sur le même
serveur, leur mémoire est réservée en premier. Le disque pour les films et l'archive TV n'est pas compté.
À 80 % de cette limite de spectateurs, ou de l'envoi mesuré, le panneau vous avertit. Il ne refuse jamais de spectateurs ni de chaînes.

## Ce qui fonctionne aujourd'hui

- Chaînes en direct avec ffmpeg en copie ou en faible latence à la demande (LLOD), sources de secours avec retour automatique à la principale, et démarrage et arrêt à la demande.
- Diffusion en MPEG-TS, HLS et HLS adaptatif, écrite en Go, avec démarrage rapide sur une image clé.
- Films, séries et épisodes, radio, et chaînes 24/7 créées à partir de vos propres films et épisodes.
- API client compatible Xtream : `player_api.php`, `get.php` (m3u et m3u_plus) et `xmltv.php`.
- Lignes avec limites de connexions, essais, forfaits, bouquets, contrôle du contenu adulte et déconnexion en direct.
- Revendeurs et sous-revendeurs avec crédits, forfaits et leur propre panneau adapté au téléphone.
- Connexions en direct, historique des connexions et temps d'ouverture des chaînes (moyenne et p95).
- Plusieurs serveurs : nœuds, nœuds proxy qui masquent les nœuds, arborescence des serveurs et installation en un clic via SSH.
- Proxy du panneau (`bs-edge`) derrière Cloudflare, pour que personne ne trouve l'IP réelle du panneau.
- Import M3U avec plusieurs sources par chaîne, import et association d'EPG, et données TMDB.
- Outils : modification et suppression en masse, ordre des chaînes, recherche et remplacement dans les sources.
- Tableau de bord avec vérification des services, CPU, mémoire et bande passante par machine, et tous les processus de chaque machine.
- Sécurité : 2FA, rôles et permissions, journal d'audit, clés d'API et jetons de lecture signés.
- Sauvegardes, plugins, un assistant IA pour les journaux et un assistant d'installation.
- Panneau en anglais, portugais (Brésil) et espagnol, en clair et en sombre.

## Feuille de route

- Import depuis d'autres panneaux de type Xtream (lignes, revendeurs, chaînes et films).
- Un benchmark côte à côte avec un panneau de l'ère Xtream Codes sur le même serveur.
- Catch-up et timeshift pour toutes les chaînes.
- Appareils MAG et Enigma2, et entrée RTMP.
- Dossiers surveillés qui ajoutent des films et des séries avec les données TMDB.
- nginx avec TLS noyau (kernel TLS) pour les serveurs de films HTTPS très chargés.
- Plus de tests sur des serveurs neufs (ajout d'une deuxième machine, restauration complète d'une sauvegarde), puis la version 1.0.

## Installation

1. Obtenez votre clé de licence gratuite sur **[bitstreamott.com/get-license](https://bitstreamott.com/get-license)**. Cela prend une minute, et l'assistant d'installation la demande. Les clés viennent uniquement de notre site, jamais de l'intérieur d'un panneau.
2. Sur un serveur neuf, en tant que root :

```bash
curl -fsSL https://raw.githubusercontent.com/bitstreamott/bitstream/main/deploy/install.sh | sudo bash
```

3. Ouvrez l'adresse affichée et suivez l'assistant d'installation. L'assistant installe
la base de données et Redis (ou se connecte aux vôtres), place le streaming sur ce serveur si
vous le souhaitez, active le pare-feu et connecte Cloudflare. Il explique chaque
choix au fur et à mesure. Ajoutez d'autres serveurs plus tard depuis le panneau.

Pour revoir l'adresse du panneau, avec son code d'accès, exécutez sur le serveur :

```bash
sudo bs-access code
```

L'installateur télécharge la version depuis les
[Releases](https://github.com/bitstreamott/bitstream/releases) de ce
dépôt et vérifie chaque fichier avec le `SHA256SUMS` de la version. Il a deux
options : `--version v1.2.0` pour une version donnée et `--dry-run` pour voir ce qu'il
ferait, sans rien modifier. Exécutez-le à nouveau sur un serveur installé pour
mettre Bitstream à jour.

## Prérequis

- Ubuntu 22.04, Ubuntu 24.04 ou Debian 12, sur amd64 ou arm64. Testé de bout en bout sur Ubuntu 24.04. Ubuntu 26.04 est accepté mais pas encore testé.
- Accès root et internet sur le serveur.
- Une clé de licence gratuite depuis [bitstreamott.com/get-license](https://bitstreamott.com/get-license). Une clé fonctionne sur un seul panneau.
- Un domaine sur Cloudflare, dans un compte utilisé uniquement pour ce panneau, et la Global API Key de ce compte pour l'assistant d'installation.

## Liens

- Documentation : https://bitstreamott.github.io/docs/ ([tutoriel d'installation](https://bitstreamott.github.io/docs/tutorials/install))
- Panneau web (open source) : https://github.com/bitstreamott/web
- Contrats d'API : https://github.com/bitstreamott/spec

## Comment les versions sont publiées

Bitstream se compose de cinq dépôts sous [bitstreamott](https://github.com/bitstreamott) :
`bitstream` (celui-ci : installateur, versions), `web`, `docs`, `spec`
(publics) et `core` (les services Go, privé). Une version commence par un tag
dans core. Sa CI compile `bs-control`, `bs-node` et `bs-license` pour
linux-amd64 et linux-arm64, le panneau à partir d'un tag web fixé, écrit
`SHA256SUMS` et publie le tout comme Release ici. Les binaires ne sont jamais
ajoutés à un dépôt. Les changements sont listés dans [CHANGELOG.md](CHANGELOG.md).

## Licence

Le code de ce dépôt est sous licence GNU Affero General Public License v3.0 uniquement (voir [LICENSE](LICENSE)).
Les binaires des versions suivent les conditions de [TERMS.md](TERMS.md).
