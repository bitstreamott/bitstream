# Bitstream

[English](README.md) | **Português** | [Español](README.es.md)

<p align="center"><a href="https://bitstreamott.com/get-license"><img src="https://img.shields.io/badge/Pegue%20sua%20licença%20grátis-bitstreamott.com-1e5a43?style=for-the-badge" alt="Pegue sua licença grátis" height="36"></a></p>

> [!WARNING]
> **Beta, em desenvolvimento ativo.** O Bitstream funciona de ponta a ponta nos nossos servidores de teste, mas ainda não chegou à versão 1.0.
> Pode haver mudanças entre versões: leia o [CHANGELOG](CHANGELOG.md) antes de atualizar. Teste antes de levar clientes reais.

Bitstream é um painel para gerenciar streaming OTT: canais ao vivo, filmes,
séries, rádio, linhas, revendedores e servidores de streaming (nodes). Os
players se conectam por uma API compatível com Xtream.

<p align="center"><img src=".github/assets/dashboard.jpg" alt="Dashboard do Bitstream com dados de exemplo" width="100%"></p>
<p align="center"><sub>O dashboard, com dados de exemplo.</sub></p>

## Por que o Bitstream

Quase todos os painéis desse tipo hoje vêm do Xtream Codes, que foi derrubado em 2019. O XUI.one e painéis
parecidos mantêm o mesmo desenho: PHP e MySQL em cada pedido, nginx na frente de tudo e código fechado ou
difícil de auditar. Esse desenho mostra a idade:

- **Segurança.** Código PHP fechado em cada servidor é difícil de revisar, e as correções dependem de um só fornecedor.
- **Tecnologia antiga.** Foi feito para o hardware e os players dos anos 2010, não para servidores de 10 a 25 Gbps.
- **Difícil de operar.** Logs, limites e falhas ficam espalhados em muitas partes.

O Bitstream foi reescrito do zero, com o mesmo escopo. Ele mantém a API de clientes compatível com Xtream,
então os players que seus clientes já usam continuam funcionando, e muda o que está por baixo:

| | Painéis da era Xtream Codes (XUI.one e derivados) | Bitstream |
|---|---|---|
| Código | Fechado ou difícil de auditar | Painel, instalador, documentação e contratos da API abertos (AGPL-3.0) |
| Backend | PHP + MySQL | Go, PostgreSQL e Redis |
| Entrega de vídeo | nginx e PHP a cada pedido | Um processo Go por servidor, `sendfile` sem cópia para arquivos |
| Canais | ffmpeg, com opções de transcodificação | ffmpeg só copiando (sem recodificar, pouca CPU), ffmpeg 4.4 a 8.x |
| Serviços | Uma pilha compartilhada por servidor | Um usuário de sistema por serviço, sem root rodando |
| Painel | Páginas PHP geradas no servidor | App de página única rápido, em inglês, português e espanhol |
| Preço | Licenças pagas | Grátis, sem limite de linhas, canais ou servidores ([pegue sua licença grátis](https://bitstreamott.com/get-license)) |

## Desempenho medido

Números dos nossos próprios testes. As ferramentas e o método estão nos repositórios, então você pode rodar
nos seus servidores.

**Abertura de canal ao vivo** (tempo até a primeira imagem no VLC 3.0.21, mediana de 10 testes, canal real):

| Caso | Antes do ajuste | Bitstream agora |
|---|---|---|
| MPEG-TS | 1,72 s | **0,99 s** |
| HLS, canal já rodando | 2,23 s | **0,91 s** |
| HLS, canal começando do zero | cerca de 5,5 s | **1,27 s** |
| Canal sob demanda (liga quando chega o primeiro espectador) | | **3,06 s** |

O painel responde ao pedido de reprodução em cerca de 1 ms, e o servidor manda o primeiro byte em cerca de 90 ms.
Todo espectador começa num quadro-chave, a partir de um pequeno buffer guardado em memória.

**Um servidor, 2 núcleos de CPU, teste em loopback** (conexões e CPU, não a placa de rede):

| Espectadores | 10.000 | 25.000 | 50.000 |
|---|---|---|---|
| TS ao vivo a 234 kb/s | 2,95 Gb/s | 7,20 Gb/s | 14,5 Gb/s |
| Filmes a 320 kb/s | 3,20 Gb/s | 8,08 Gb/s | 16,2 Gb/s |
| Espectadores que caíram ou ficaram para trás | 0 | 0 | 0 |
| Memória por espectador | 40 KB | 40 KB | 40 KB |

**CPU comparada ao nginx**, 1.000 espectadores de filmes a 5 Mb/s em HTTP: o Bitstream usa **15% de um núcleo por Gb/s**,
igual ao nginx, sem nenhuma reconexão. Os canais ao vivo caíram de 62% para **32%** de um núcleo por Gb/s depois de
agrupar as escritas. O proxy do painel (`bs-edge`) roda com **14 a 19 MB** de memória.

> Um teste lado a lado com um painel da era Xtream Codes, no mesmo servidor, está planejado. Até lá, a tabela
> acima compara os desenhos, e os números são nossos.

## Quanto um servidor aguenta

Planeje com **3 Mb/s por espectador**, e 3 Mb/s para cada canal que o servidor baixa da origem.
Um upload de 1 Gb/s atende cerca de **300 espectadores** (uns 266 com a folga de 20 % que deixamos).

| Cada | Usa |
|---|---|
| Espectador | 3 Mb/s de upload, cerca de 50 KB de memória |
| Canal | 3 Mb/s de download, cerca de 50 MB de memória (ffmpeg e o buffer dele), uma pequena parte de um núcleo |
| Um núcleo de CPU | cerca de 1.000 espectadores a 3 Mb/s |

Em uma VPS pequena a memória acaba primeiro, principalmente por causa dos canais. O assistente de
configuração e a página do servidor rodam um teste na máquina (CPU, memória, disco, placa de rede e um
teste de velocidade) e mostram quantos espectadores e canais ela aguenta. Esse número vira o limite de
espectadores do servidor. Quando o painel, o PostgreSQL e o Redis rodam no mesmo servidor, a memória deles
é reservada antes. O disco para filmes e para o arquivo de TV não entra na conta.
Ao chegar a 80 % desse limite de espectadores, ou do upload medido, o painel avisa. Ele nunca recusa espectadores nem canais.

## O que já funciona

- Canais ao vivo com ffmpeg copiando ou com baixa latência sob demanda (LLOD), fontes reserva com volta automática para a principal, e início e parada sob demanda.
- Entrega em MPEG-TS, HLS e HLS adaptativo, feita em Go, com início rápido num quadro-chave.
- Filmes, séries e episódios, rádio, e canais 24/7 montados com os seus próprios filmes e episódios.
- API de clientes compatível com Xtream: `player_api.php`, `get.php` (m3u e m3u_plus) e `xmltv.php`.
- Linhas com limite de conexões, testes, planos, bouquets, controle de conteúdo adulto e derrubada na hora.
- Revendas e sub-revendas com créditos, planos e um painel próprio que funciona bem no celular.
- Conexões ao vivo, histórico de conexões e tempo de abertura dos canais (média e p95).
- Vários servidores: nodes, nodes proxy que escondem os nodes, árvore de servidores e instalação por SSH com um clique.
- Proxy do painel (`bs-edge`) atrás da Cloudflare, para ninguém descobrir o IP real do painel.
- Importação de M3U com várias fontes por canal, importação e ligação de EPG, e dados do TMDB.
- Ferramentas: edição e exclusão em massa, ordem dos canais, localizar e substituir nas fontes.
- Dashboard com checagem do serviço, CPU, memória e banda por máquina, e todos os processos de cada máquina.
- Segurança: 2FA, papéis e permissões, registro de auditoria, chaves de API e tokens de reprodução assinados.
- Backups, plugins, assistente de IA para os logs e assistente de configuração.
- Painel em inglês, português (Brasil) e espanhol, nos temas claro e escuro.

## Próximas metas

- Importar de painéis XC_VM e XUI.one (linhas, revendas, canais e filmes).
- Um teste lado a lado com um painel da era Xtream Codes, no mesmo servidor.
- Catch-up e timeshift para todos os canais.
- Aparelhos MAG e Enigma2, e entrada RTMP.
- Pastas monitoradas que adicionam filmes e séries com dados do TMDB.
- nginx com TLS no kernel para servidores de filmes em HTTPS muito carregados.
- Mais testes em servidores novos (entrada de uma segunda máquina, restauração completa de backup) e depois a versão 1.0.

## Instalar

1. Pegue sua chave de licença grátis em **[bitstreamott.com/get-license](https://bitstreamott.com/get-license)**. Leva um minuto, e o assistente de configuração pede essa chave. As chaves vêm só do nosso site, nunca de dentro de um painel.
2. Em um servidor novo, como root:

```bash
curl -fsSL https://raw.githubusercontent.com/bitstreamott/bitstream/main/deploy/install.sh | sudo bash
```

3. Abra o endereço que ele mostra e siga o assistente de configuração. O
assistente instala o banco de dados e o Redis (ou conecta os seus), coloca o
streaming neste servidor se você quiser, liga o firewall e conecta o
Cloudflare. Ele explica cada escolha no caminho. Adicione mais servidores
depois, pelo painel.

O instalador baixa o release dos [Releases](https://github.com/bitstreamott/bitstream/releases)
deste repositório e confere cada arquivo com o `SHA256SUMS` do release. Ele tem
duas opções: `--version v1.2.0` para um release específico e `--dry-run` para
ver o que ele faria, sem mudar nada. Rode de novo em um servidor já instalado
para atualizar o Bitstream.

## Requisitos

- Ubuntu 22.04, Ubuntu 24.04 ou Debian 12, em amd64 ou arm64. Testado de ponta a ponta no Ubuntu 24.04.
- Acesso root e internet no servidor.
- Uma chave de licença grátis de [bitstreamott.com/get-license](https://bitstreamott.com/get-license). Uma chave vale para um painel.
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
Os binários dos releases seguem os termos em [TERMS.md](TERMS.md) (em inglês).
