# Bitstream

[English](README.md) | [Português](README.pt-BR.md) | **Español**

<p align="center"><a href="https://bitstreamott.com/get-license"><img src="https://img.shields.io/badge/Obtén%20tu%20licencia%20gratis-bitstreamott.com-1e5a43?style=for-the-badge" alt="Obtén tu licencia gratis" height="36"></a></p>

> [!WARNING]
> **Beta, en desarrollo activo.** Bitstream funciona de punta a punta en nuestros servidores de prueba, pero aún no llegó a la versión 1.0.
> Puede haber cambios entre versiones: lee el [CHANGELOG](CHANGELOG.md) antes de actualizar. Pruébalo antes de llevar clientes reales.

Bitstream es un panel para gestionar streaming OTT: canales en vivo,
películas, series, radio, líneas, revendedores y servidores de streaming
(nodes). Los reproductores se conectan por una API compatible con Xtream.

<p align="center"><img src=".github/assets/dashboard.jpg" alt="Dashboard de Bitstream con datos de ejemplo" width="100%"></p>
<p align="center"><sub>El dashboard, con datos de ejemplo.</sub></p>

## Por qué Bitstream

Casi todos los paneles de este tipo hoy vienen de Xtream Codes, que fue cerrado en 2019. XUI.one y paneles
parecidos mantienen el mismo diseño: PHP y MySQL en cada petición, nginx delante de todo y código cerrado o
difícil de auditar. Ese diseño muestra su edad:

- **Seguridad.** Código PHP cerrado en cada servidor es difícil de revisar, y las correcciones dependen de un solo proveedor.
- **Tecnología antigua.** Se hizo para el hardware y los reproductores de los años 2010, no para servidores de 10 a 25 Gbps.
- **Difícil de operar.** Logs, límites y fallos quedan repartidos en muchas partes.

Bitstream se reescribió desde cero, con el mismo alcance. Mantiene la API de clientes compatible con Xtream,
así que los reproductores que tus clientes ya usan siguen funcionando, y cambia lo que hay debajo:

| | Paneles de la era Xtream Codes (XUI.one y derivados) | Bitstream |
|---|---|---|
| Código | Cerrado o difícil de auditar | Panel, instalador, documentación y contratos de la API abiertos (AGPL-3.0) |
| Backend | PHP + MySQL | Go, PostgreSQL y Redis |
| Entrega de video | nginx y PHP en cada petición | Un proceso Go por servidor, `sendfile` sin copia para archivos |
| Canales | ffmpeg, con opciones de transcodificación | ffmpeg solo copiando (sin recodificar, poca CPU), ffmpeg 4.4 a 8.x |
| Servicios | Una pila compartida por servidor | Un usuario de sistema por servicio, sin root en ejecución |
| Panel | Páginas PHP generadas en el servidor | App de una sola página rápida, en inglés, portugués y español |
| Precio | Licencias pagas | Gratis, sin límite de líneas, canales o servidores ([obtén tu licencia gratis](https://bitstreamott.com/get-license)) |

## Rendimiento medido

Números de nuestras propias pruebas. Las herramientas y el método están en los repositorios, así que puedes
ejecutarlos en tus servidores.

**Apertura de canal en vivo** (tiempo hasta la primera imagen en VLC 3.0.21, mediana de 10 pruebas, canal real):

| Caso | Antes del ajuste | Bitstream ahora |
|---|---|---|
| MPEG-TS | 1,72 s | **0,99 s** |
| HLS, canal ya en marcha | 2,23 s | **0,91 s** |
| HLS, canal arrancando de cero | cerca de 5,5 s | **1,27 s** |
| Canal bajo demanda (arranca con el primer espectador) | | **3,06 s** |

El panel responde a la petición de reproducción en cerca de 1 ms, y el servidor envía el primer byte en cerca de 90 ms.
Cada espectador empieza en un fotograma clave, desde un pequeño búfer guardado en memoria.

**Cuántos espectadores aguanta un servidor**, a 3 Mb/s por espectador (un canal común):

| Tarjeta de red | 1 Gb/s | 10 Gb/s | 25 Gb/s |
|---|---|---|---|
| Espectadores, aproximadamente | 330 | 3.300 | 8.300 |

La tarjeta de red se agota primero. En nuestra prueba en loopback, 2 núcleos de CPU enviaron 14,5 Gb/s de canales en vivo sin ningún espectador caído o atrasado.
A 3 Mb/s, eso son unos 4.800 espectadores. Estos números son una estimación a partir de esa prueba. Una nueva prueba a 3 Mb/s los confirmará.

**CPU frente a nginx**, 1.000 espectadores de películas a 5 Mb/s por HTTP: Bitstream usa **15 % de un núcleo por Gb/s**,
igual que nginx, sin ninguna reconexión. Los canales en vivo bajaron de 62 % a **32 %** de un núcleo por Gb/s al
agrupar las escrituras. El proxy del panel (`bs-edge`) funciona con **14 a 19 MB** de memoria.

> Una prueba lado a lado con un panel de la era Xtream Codes, en el mismo servidor, está planeada. Hasta entonces,
> la tabla de arriba compara los diseños, y los números son nuestros.

## Cuánto aguanta un servidor

Planifica con **3 Mb/s por espectador**, y 3 Mb/s por cada canal que el servidor descarga de su origen.
Una subida de 1 Gb/s atiende unos **300 espectadores** (unos 266 con el 20 % de reserva que dejamos).

| Cada | Usa |
|---|---|
| Espectador | 3 Mb/s de subida, unos 50 KB de memoria |
| Canal | 3 Mb/s de bajada, unos 50 MB de memoria (ffmpeg y su búfer), una pequeña parte de un núcleo |
| Un núcleo de CPU | unos 1.000 espectadores a 3 Mb/s |

En un VPS pequeño la memoria se acaba primero, sobre todo por los canales. El asistente de configuración
y la página del servidor hacen una prueba en la máquina (CPU, memoria, disco, tarjeta de red y una prueba
de velocidad) y muestran cuántos espectadores y canales aguanta. Ese número pasa a ser el límite de
espectadores del servidor. Cuando el panel, PostgreSQL y Redis corren en el mismo servidor, su memoria se
reserva antes. El disco para películas y el archivo de TV no se cuenta.
Al llegar al 80 % de ese límite de espectadores, o de la subida medida, el panel avisa. Nunca rechaza espectadores ni canales.

## Lo que ya funciona

- Canales en vivo con ffmpeg copiando o con baja latencia bajo demanda (LLOD), fuentes de respaldo con vuelta automática a la principal, y arranque y parada bajo demanda.
- Entrega en MPEG-TS, HLS y HLS adaptativo, hecha en Go, con inicio rápido en un fotograma clave.
- Películas, series y episodios, radio, y canales 24/7 armados con tus propias películas y episodios.
- API de clientes compatible con Xtream: `player_api.php`, `get.php` (m3u y m3u_plus) y `xmltv.php`.
- Líneas con límite de conexiones, pruebas, planes, bouquets, control de contenido adulto y desconexión al instante.
- Revendedores y subrevendedores con créditos, planes y su propio panel que funciona bien en el celular.
- Conexiones en vivo, historial de conexiones y tiempo de apertura de los canales (media y p95).
- Varios servidores: nodes, nodes proxy que ocultan los nodes, árbol de servidores e instalación por SSH con un clic.
- Proxy del panel (`bs-edge`) detrás de Cloudflare, para que nadie descubra la IP real del panel.
- Importación de M3U con varias fuentes por canal, importación y asignación de EPG, y datos de TMDB.
- Herramientas: edición y borrado masivo, orden de canales, buscar y reemplazar en las fuentes.
- Dashboard con revisión del servicio, CPU, memoria y ancho de banda por máquina, y todos los procesos de cada máquina.
- Seguridad: 2FA, roles y permisos, registro de auditoría, claves de API y tokens de reproducción firmados.
- Backups, plugins, asistente de IA para los logs y asistente de configuración.
- Panel en inglés, portugués (Brasil) y español, en temas claro y oscuro.

## Próximas metas

- Importar desde otros paneles estilo Xtream (líneas, revendedores, canales y películas).
- Una prueba lado a lado con un panel de la era Xtream Codes, en el mismo servidor.
- Catch-up y timeshift para todos los canales.
- Dispositivos MAG y Enigma2, y entrada RTMP.
- Carpetas vigiladas que agregan películas y series con datos de TMDB.
- nginx con TLS en el kernel para servidores de películas por HTTPS muy cargados.
- Más pruebas en servidores nuevos (entrada de una segunda máquina, restauración completa de backup) y luego la versión 1.0.

## Instalar

1. Obtén tu clave de licencia gratis en **[bitstreamott.com/get-license](https://bitstreamott.com/get-license)**. Toma un minuto, y el asistente de configuración la pide. Las claves vienen solo de nuestro sitio, nunca desde un panel.
2. En un servidor nuevo, como root:

```bash
curl -fsSL https://raw.githubusercontent.com/bitstreamott/bitstream/main/deploy/install.sh | sudo bash
```

3. Abre la dirección que muestra y sigue el asistente de configuración. El
asistente instala la base de datos y Redis (o conecta los tuyos), pone el
streaming en este servidor si quieres, activa el firewall y conecta Cloudflare.
Explica cada opción en el camino. Agrega más servidores después, desde el panel.

El instalador descarga el release desde los [Releases](https://github.com/bitstreamott/bitstream/releases)
de este repositorio y verifica cada archivo con el `SHA256SUMS` del release.
Tiene dos opciones: `--version v1.2.0` para un release concreto y `--dry-run`
para ver lo que haría, sin cambiar nada. Ejecútalo de nuevo en un servidor ya
instalado para actualizar Bitstream.

## Requisitos

- Ubuntu 22.04, Ubuntu 24.04 o Debian 12, en amd64 o arm64. Probado de punta a punta en Ubuntu 24.04. Ubuntu 26.04 se acepta, pero aún no se ha probado.
- Acceso root e internet en el servidor.
- Una clave de licencia gratis de [bitstreamott.com/get-license](https://bitstreamott.com/get-license). Una clave sirve para un panel.
- Un dominio en Cloudflare, en una cuenta usada solo para este panel, y la Global API Key de esa cuenta para el asistente de configuración.

## Enlaces

- Documentación: https://bitstreamott.github.io/docs/ ([tutorial de instalación](https://bitstreamott.github.io/docs/tutorials/install), en inglés)
- Panel web (código abierto): https://github.com/bitstreamott/web
- Contratos de la API: https://github.com/bitstreamott/spec

## Cómo se hacen los releases

Bitstream vive en cinco repositorios en [bitstreamott](https://github.com/bitstreamott):
`bitstream` (este: instalador, releases), `web`, `docs`, `spec`
(públicos) y `core` (los servicios en Go, privado). Un release empieza con un
tag en core. Su CI compila `bs-control`, `bs-node` y `bs-license` para
linux-amd64 y linux-arm64, genera el panel desde un tag fijo de web, escribe
el `SHA256SUMS` y publica todo como un Release aquí. Ningún binario se sube
a ningún repositorio. Los cambios están en [CHANGELOG.md](CHANGELOG.md).

## Licencia

El código de este repositorio está bajo la GNU Affero General Public License v3.0 only (ver [LICENSE](LICENSE)).
Los binarios de los releases siguen los términos de [TERMS.md](TERMS.md) (en inglés).
