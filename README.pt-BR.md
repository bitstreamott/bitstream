# Bitstream

[English](README.md) | **Português** | [Español](README.es.md)

Bitstream é um painel para gerenciar IPTV e streaming: canais ao vivo, filmes,
séries, rádio, linhas, revendedores e servidores de streaming (nodes). Os
players se conectam por uma API compatível com Xtream.

## Instalar

Em um servidor novo, como root:

```bash
curl -fsSL https://raw.githubusercontent.com/bitstreamott/bitstream/main/deploy/install.sh | sudo bash -s -- --role both
```

O instalador baixa os binários e o painel dos [Releases](https://github.com/bitstreamott/bitstream/releases)
deste repositório e confere cada arquivo com o `SHA256SUMS` do release. Use
`--version v1.2.0` para um release específico e `--dry-run` para ver os
endereços que ele vai baixar, sem mudar nada. `--role control`, `--role node`
e `--node --join <token> --control <url>` separam o painel dos servidores de
streaming. Veja todas as opções com `--help`.

## Requisitos

- Ubuntu 22.04, Ubuntu 24.04 ou Debian 12, em amd64 ou arm64. Testado de ponta a ponta no Ubuntu 24.04.
- Acesso root e internet no servidor.
- Um domínio na Cloudflare e um token de API (Zone:Zone:Read e Zone:DNS:Edit) para o assistente de configuração.

## Links

- Documentação: https://bitstreamott.github.io/docs/ ([tutorial de instalação](https://bitstreamott.github.io/docs/pt-BR/tutorials/install))
- Painel web (código aberto): https://github.com/bitstreamott/web
- Contratos da API: https://github.com/bitstreamott/spec
- Exemplos: `deploy/compose` (Docker Compose, imagens em `ghcr.io/bitstreamott`) e `deploy/helm` (Kubernetes, só o control).

## Como os releases são feitos

O Bitstream fica em cinco repositórios em [bitstreamott](https://github.com/bitstreamott):
`bitstream` (este: instalador, exemplos, releases), `web`, `docs`, `spec`
(públicos) e `core` (os serviços em Go, privado). Um release começa com uma
tag no core. O CI dele compila `bs-control`, `bs-node` e `bs-license` para
linux-amd64 e linux-arm64, gera o painel a partir de uma tag fixa do web,
escreve o `SHA256SUMS` e publica tudo como um Release aqui, além das imagens
em `ghcr.io/bitstreamott/{control,node,license}`. Nenhum binário é commitado
em repositório nenhum. As mudanças ficam no [CHANGELOG.md](CHANGELOG.md).

## Licença

O código deste repositório está sob a GNU Affero General Public License v3.0 only (veja [LICENSE](LICENSE)).
Os binários dos releases seguem os termos em [TERMS.md](TERMS.md).
