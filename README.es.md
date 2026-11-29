# Bitstream

[English](README.md) | [Português](README.pt-BR.md) | **Español**

Bitstream es un panel para gestionar IPTV y streaming: canales en vivo,
películas, series, radio, líneas, revendedores y servidores de streaming
(nodes). Los reproductores se conectan por una API compatible con Xtream.

## Instalar

En un servidor nuevo, como root:

```bash
curl -fsSL https://raw.githubusercontent.com/bitstreamott/bitstream/main/deploy/install.sh | sudo bash -s -- --role both
```

El instalador descarga los binarios y el panel desde los [Releases](https://github.com/bitstreamott/bitstream/releases)
de este repositorio y verifica cada archivo con el `SHA256SUMS` del release.
Usa `--version v1.2.0` para un release concreto y `--dry-run` para ver las
direcciones que va a descargar, sin cambiar nada. `--role control`,
`--role node` y `--node --join <token> --control <url>` separan el panel de
los servidores de streaming. Ve todas las opciones con `--help`.

## Requisitos

- Ubuntu 22.04, Ubuntu 24.04 o Debian 12, en amd64 o arm64. Probado de punta a punta en Ubuntu 24.04.
- Acceso root e internet en el servidor.
- Un dominio en Cloudflare y un token de API (Zone:Zone:Read y Zone:DNS:Edit) para el asistente de configuración.

## Enlaces

- Documentación: https://bitstreamott.github.io/docs/ ([tutorial de instalación](https://bitstreamott.github.io/docs/tutorials/install), en inglés)
- Panel web (código abierto): https://github.com/bitstreamott/web
- Contratos de la API: https://github.com/bitstreamott/spec
- Ejemplos: `deploy/compose` (Docker Compose, imágenes en `ghcr.io/bitstreamott`) y `deploy/helm` (Kubernetes, solo el control).

## Cómo se hacen los releases

Bitstream vive en cinco repositorios en [bitstreamott](https://github.com/bitstreamott):
`bitstream` (este: instalador, ejemplos, releases), `web`, `docs`, `spec`
(públicos) y `core` (los servicios en Go, privado). Un release empieza con un
tag en core. Su CI compila `bs-control`, `bs-node` y `bs-license` para
linux-amd64 y linux-arm64, genera el panel desde un tag fijo de web, escribe
el `SHA256SUMS` y publica todo como un Release aquí, además de las imágenes en
`ghcr.io/bitstreamott/{control,node,license}`. Ningún binario se sube a
ningún repositorio. Los cambios están en [CHANGELOG.md](CHANGELOG.md).

## Licencia

El código de este repositorio está bajo la GNU Affero General Public License v3.0 only (ver [LICENSE](LICENSE)).
Los binarios de los releases siguen los términos de [TERMS.md](TERMS.md).
