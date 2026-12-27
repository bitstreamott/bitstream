<p align="center"><img src=".github/assets/banner.png" alt="Bitstream: painel de streaming OTT" width="100%"></p>

# Bitstream

[English](README.md) | **Português** | [Español](README.es.md) | [Русский](README.ru.md) | [简体中文](README.zh-CN.md) | [日本語](README.ja.md) | [العربية](README.ar.md) | [हिन्दी](README.hi.md) | [Bahasa Indonesia](README.id.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | [Türkçe](README.tr.md)

<p align="center"><a href="https://bitstreamott.com/get-license"><img src="https://img.shields.io/badge/Pegue%20sua%20licença%20grátis-bitstreamott.com-1e5a43?style=for-the-badge" alt="Pegue sua licença grátis" height="36"></a> <a href="https://t.me/bitstreamott"><img src="https://img.shields.io/badge/Entre%20no%20grupo-Telegram-229ED9?style=for-the-badge&logo=telegram&logoColor=white" alt="Entre no grupo do Telegram" height="36"></a></p>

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

**Quantos espectadores um servidor aguenta**, a 3 Mb/s por espectador (um canal comum):

| Placa de rede | 1 Gb/s | 10 Gb/s | 25 Gb/s |
|---|---|---|---|
| Espectadores, cerca de | 330 | 3.300 | 8.300 |

A placa de rede acaba primeiro. No nosso teste em loopback, 2 núcleos de CPU enviaram 14,5 Gb/s de canais ao vivo sem nenhum espectador cair ou ficar para trás.
A 3 Mb/s, isso dá cerca de 4.800 espectadores. Esses números são uma estimativa a partir desse teste. Um novo teste a 3 Mb/s vai confirmá-los.

**Um servidor real em produção** (dezembro de 2026): 64 núcleos de CPU, 187 GB de memória, uma placa de rede de 10 Gb/s,
canais reais e espectadores reais, medido durante 10 segundos:

| Medido | Valor |
|---|---|
| Canais rodando | 286 |
| Espectadores conectados | cerca de 227 |
| Download das origens | 903 Mb/s, cerca de 3,2 Mb/s por canal |
| Upload para os espectadores | 701 Mb/s, cerca de 3,1 Mb/s por espectador |
| CPU, servidor inteiro | cerca de 3 % (cerca de 2 de 64 núcleos), cerca de 0,008 de um núcleo por canal |
| Memória | 13 GB de 187 GB em uso: cerca de 4 GB sem canais, mais cerca de 30 MB por canal |

Com esses números, deixando 20 % dos 10 Gb/s de folga, este servidor aguenta cerca de **2.500 canais rodando ao
mesmo tempo** (lado do download) e cerca de **2.500 espectadores** (lado do upload). Esses 2.500 canais usariam cerca de
20 núcleos e cerca de 80 GB de memória. A placa de rede acaba primeiro. Canais sob demanda só contam enquanto alguém
assiste, então você pode cadastrar muitos mais. Com bitrates maiores, os números caem na mesma proporção: a
6 Mb/s por canal, cerca de 1.300 canais. Isto é uma estimativa a partir de uma medição, não um teste de carga até o limite.

**CPU comparada ao nginx**, 1.000 espectadores de filmes a 5 Mb/s em HTTP: o Bitstream usa **15 % de um núcleo por Gb/s**,
igual ao nginx, sem nenhuma reconexão. Os canais ao vivo caíram de 62 % para **32 %** de um núcleo por Gb/s depois de
agrupar as escritas. O proxy do painel (`bs-edge`) roda com **14 a 19 MB** de memória.

**Comparado a um painel da era Xtream Codes, dois servidores reais** (dezembro de 2026). Os dois atendem canais reais e
espectadores reais numa placa de rede de 10 Gb/s. Medimos os dois no mesmo momento, durante 10 segundos, sem adicionar
tráfego de teste:

| Medido | XUI One | Bitstream |
|---|---|---|
| CPU | 24 núcleos, Xeon E5-2650 v4 | 64 núcleos, Xeon Gold 6142 |
| Canais rodando (ffmpeg) | 357 | 287 |
| Download das origens | 1.028 Mb/s | 901 Mb/s |
| Upload para os espectadores | 569 Mb/s | 702 Mb/s |
| CPU em uso | 21 % de 24 núcleos, cerca de **5,0 núcleos** | 2,5 % de 64 núcleos, cerca de **1,6 núcleo** |
| CPU por Gb/s de tráfego (download mais upload) | cerca de **3,2 núcleos** | cerca de **1,0 núcleo** |
| CPU por canal rodando | cerca de 0,014 de um núcleo | cerca de 0,006 de um núcleo |
| Versão do ffmpeg | 4.0 (2018) | 8.x |
| Memória do ffmpeg de cada canal (não compartilhada) | cerca de **4,5 MB** | cerca de **14 MB** |
| Segmentos ao vivo guardados em memória | cerca de **63 MB** por canal (segmentos de 10 s na RAM) | cerca de **16 MB** por canal (buffer do node) |
| Memória do painel e da entrega | PHP cerca de **8,3 GB** | painel cerca de **0,4 GB**, node cerca de **4,7 GB** |
| Memória do banco de dados | MySQL cerca de **10 GB** | PostgreSQL cerca de **0,8 GB** |
| **Estimativa de memória para 1.000 canais ao vivo** | cerca de **85 GB** | cerca de **34 GB** |
| **Estimativa de CPU para 1.000 canais ao vivo** | cerca de **14 núcleos** | cerca de **6 núcleos** |

Para o mesmo tráfego, o Bitstream usou cerca de **3 vezes menos CPU**. O Gold 6142 é cerca de 20 % mais rápido por núcleo,
então uma diferença justa fica em cerca de 2,5 vezes. Fora o ffmpeg, o Bitstream usou menos da metade da memória: o painel é
um processo Go em vez de centenas de processos PHP. A memória compartilhada entre processos é contada uma vez.
As estimativas para 1.000 canais usam a CPU por canal acima vezes 1.000 e, para a memória, o que cada canal usa (ffmpeg mais os segmentos ao vivo dele) vezes 1.000,
mais o que o servidor usa sem canais (cerca de 20 GB no XUI One, cerca de 4 GB no Bitstream), com mais ou menos
o mesmo número de espectadores de hoje. Os segmentos do XUI One são a maior parte: ele guarda em memória 6 segmentos de
10 segundos de cada canal.

Isto não é um teste de laboratório: os servidores, os canais e os espectadores são diferentes, e é uma medição
curta. Ainda está planejado rodar os dois painéis no mesmo servidor, com os mesmos canais.

**Por que cada canal do Bitstream usa mais memória.** O programa ffmpeg e as bibliotecas dele são carregados uma vez e compartilhados
por todos os canais, então não entram na conta acima. O que cada canal soma sozinho é cerca de 14 MB com o ffmpeg 8.x
e cerca de 4,5 MB com o ffmpeg 4.0. Desde a versão 7, o ffmpeg lê a origem e escreve a saída em threads separadas,
com uma fila de pacotes entre elas: 3 threads por canal em vez de 1. Essas filas e threads são a maior parte
da diferença. Para 2.500 canais, isso dá cerca de 35 GB contra cerca de 11 GB.

**O que o ffmpeg 8.x dá em troca:**

- Uma saída lenta ou travada não para mais a leitura da origem, porque a leitura e a escrita rodam cada uma na sua
  própria thread. O canal mantém o buffer cheio.
- Sete anos de correções nos leitores de HLS, MPEG-TS e HTTP, que são as partes que um servidor só de cópia mais usa.
- Correções de segurança. O ffmpeg 4.0 não recebe mais essas correções, e ele abre streams de origens que você não controla.
- Formatos mais novos dentro do stream, como AV1 e perfis mais novos de HEVC e de áudio, passam sem mudanças.

Se a memória pesa mais do que esses pontos num servidor pequeno, cada canal pode usar outra versão instalada
(4.4, 5.1, 6.1 ou 7.1) nas configurações dele.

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

- Importar de outros painéis no estilo Xtream (linhas, revendas, canais e filmes).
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

Para ver de novo o endereço do painel, com o código de acesso, rode no servidor:

```bash
sudo bs-access code
```

O instalador baixa o release dos [Releases](https://github.com/bitstreamott/bitstream/releases)
deste repositório e confere cada arquivo com o `SHA256SUMS` do release. Ele tem
duas opções: `--version v1.2.0` para um release específico e `--dry-run` para
ver o que ele faria, sem mudar nada. Rode de novo em um servidor já instalado
para atualizar o Bitstream.

## Requisitos

- Ubuntu 22.04, Ubuntu 24.04 ou Debian 12, em amd64 ou arm64. Testado de ponta a ponta no Ubuntu 24.04. O Ubuntu 26.04 é aceito, mas ainda não foi testado.
- Acesso root e internet no servidor.
- Uma chave de licença grátis de [bitstreamott.com/get-license](https://bitstreamott.com/get-license). Uma chave vale para um painel.
- Um domínio na Cloudflare, numa conta usada só para este painel, e a Global API Key dessa conta para o assistente de configuração.

## Links

- Documentação: https://bitstreamott.github.io/docs/ ([tutorial de instalação](https://bitstreamott.github.io/docs/pt-BR/tutorials/install))
- Painel web (código aberto): https://github.com/bitstreamott/web
- Contratos da API: https://github.com/bitstreamott/spec

## Como os releases são feitos

O Bitstream fica em cinco repositórios em [bitstreamott](https://github.com/bitstreamott):
`bitstream` (este: instalador, releases), `web`, `docs`, `spec`
(públicos) e `core` (os serviços em Go, privado). Um release começa com uma
tag no core. O CI dele compila `bs-control`, `bs-node` e `bs-license` para
linux-amd64 e linux-arm64, gera o painel a partir de uma tag fixa do web,
escreve o `SHA256SUMS` e publica tudo como um Release aqui. Nenhum binário é
commitado em repositório nenhum. As mudanças ficam no [CHANGELOG.md](CHANGELOG.md).

## Licença

O código deste repositório está sob a GNU Affero General Public License v3.0 only (veja [LICENSE](LICENSE)).
Os binários dos releases seguem os termos em [TERMS.md](TERMS.md) (em inglês).
