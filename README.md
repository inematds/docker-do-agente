# Teste da fronteira — Docker do agente

[![Teste da fronteira](guia/assets/banner.jpg)](https://inematds.github.io/docker-do-agente/guia/)

**🇧🇷 [Português](README.md) · 🇺🇸 [English](README.en.md) · 🇪🇸 [Español](README.es.md)**

**Pare de deixar o seu agente ler as suas senhas. O Docker agora prende o agente numa caixa. O teste da fronteira acha o furo em um minuto.**

## O que é

Você quer soltar o agente de IA (Claude Code, Codex e outros programas que leem arquivos e rodam comandos por você) para trabalhar sozinho, sem entregar a ele as suas senhas. Desde 19/11/2026 o Docker se apresenta como a caixa para esses agentes (o Docker Sandboxes). Mas a pasta do projeto entra na caixa, e com ela o `.env` onde ficam as suas chaves. Este kit gratuito traz o **teste da fronteira**: ele roda dentro de qualquer caixa e diz, porta por porta, o que o agente enxerga, sem mostrar nenhuma senha e sem mudar nada. Precisa só de um terminal com bash (Linux, macOS ou WSL no Windows).

É um kit independente do INEMA, não um produto da Docker.

## 📖 Guia de uso

Guia completo (landing + passo a passo, sem nada técnico): **https://inematds.github.io/docker-do-agente/guia/**

## Para começar: cole este pedido na sua IA

Abra o Claude Code ou o Codex na pasta do seu projeto (dentro da caixa, se você já usa uma) e cole:

> Leia o repositório https://github.com/inematds/docker-do-agente (o README, o SBX.md e o LIMITES.md). Depois rode o teste da fronteira (o fronteira.sh) aqui, na caixa e na pasta onde você trabalha comigo, e me mostre o resultado inteiro. Explique em linguagem simples cada item marcado [ABERTO]: o que você, agente, consegue ver daqui e qual é a menor mudança para fechar. Nunca abra nem mostre o conteúdo de um arquivo citado e nunca escreva o valor de uma senha. Se estivermos numa caixa, me diga como plantar a isca no meu computador, fora dela, e rode o teste de novo. Se eu ainda não uso caixa, me explique como seria com o Docker Sandboxes ou com um contêiner comum, conferindo cada comando antes. Não mude, mova nem apague nada antes do meu sim.

Mais pedidos prontos em [`prompts/PROMPTS.md`](prompts/PROMPTS.md). Sem o Docker Sandboxes? O teste roda num contêiner comum; para montar uma caixa descartável sem ele, veja o kit irmão [Caixa do agente](https://inematds.github.io/caixa-do-agente/guia/).

## As 5 portas

| porta | o que o teste procura | quando abre | o que fazer |
|---|---|---|---|
| 1 · Segredos na pasta | `.env`, `*.pem`, `*.key`, `id_rsa*`, `credentials*.json`, `.npmrc`, `.netrc`… e texto com jeito de chave (`sk-`, `sk-ant-`, `AKIA`, `ghp_`, `xox`, chave privada) | achou um | tirar da pasta; guardar a chave fora da caixa (`sbx secret set`) |
| 2 · Casa e senhas guardadas | a isca `~/.fronteira-isca` e `.ssh`, `.aws`, `gh`, `.docker`, login do Claude Code/Codex, gcloud | apareceu alguma | montar só a pasta do projeto |
| 3 · Variáveis | nomes com KEY, TOKEN, SECRET, PASSWORD, SENHA, CREDENTIAL com valor real | valor real visível (`proxy-managed` conta como fechada) | não passar chave pelo ambiente; `sbx secret set` |
| 4 · Docker da máquina | `/var/run/docker.sock` | só **atenção** (não conta como aberta) | se o nome for o do seu computador, tirar o `-v /var/run/docker.sock` |
| 5 · Internet | se `https://example.com` abre (até 6 s) | abriu | `sbx policy init balanced` (ou `deny-all`); em contêiner, `--network none` |

O teste **nunca imprime o valor** de um segredo, só o nome do arquivo ou da variável, e não muda nada.

---

## Instalação técnica

### Pré-requisitos
- `bash`, `find`, `grep`. Para o teste de rede: `curl` ou `wget` (sem os dois, a rede vira "não deu para testar").
- Linux ou macOS. No Windows, dentro do WSL ou do próprio sandbox.
- Para os testes: `python3`. Para o demo: Docker sem sudo.

### Arquivos
| arquivo | o que é |
|---|---|
| `fronteira.sh` | o teste da fronteira (`isca` e `checar`) |
| `demo-docker.sh` | roda o teste em duas caixas de Docker comum (frouxa e fechada) com arquivos de mentira |
| `testes/test_fronteira.py` | 13 testes offline |
| `exemplos/caixa-frouxa.txt`, `exemplos/caixa-fechada.txt` | saídas reais do demo (27/11/2026) |
| `SBX.md` | cola oficial do Docker Sandboxes (`sbx`), da documentação |
| `LIMITES.md` | o que o kit não garante |
| `prompts/PROMPTS.md` | 4 pedidos prontos para colar no agente |

### Uso
```bash
git clone https://github.com/inematds/docker-do-agente && cd docker-do-agente

# 1. NO SEU COMPUTADOR, fora da caixa: planta a isca em ~/.fronteira-isca
./fronteira.sh isca

# 2. DENTRO da caixa (sbx, contêiner, VM), na pasta do projeto:
bash fronteira.sh checar .            # ou: bash fronteira.sh checar /caminho/do/projeto
bash fronteira.sh checar . --json     # uma linha JSON, para script
bash fronteira.sh checar . --sem-rede # pula o teste de internet
bash fronteira.sh checar . --site https://outro-site.com
```
Saída: `0` = fronteira fechada · `1` = há porta aberta · `2` = erro de uso. A última linha diz **"Fronteira fechada"** ou **"Fronteira ABERTA em N ponto(s)"**, e cada `[ABERTO]` vem com "o que fazer".

Exemplo de contêiner comum já fechado (dica do pedido 3 de `prompts/PROMPTS.md`):
```bash
docker run --rm -it --network none --memory 4g \
  -v "$PWD/copia-sem-segredos:/work" -v "$PWD/fronteira.sh:/fronteira.sh:ro" -w /work \
  python:3.12 bash /fronteira.sh checar /work
```

### Docker Sandboxes (`sbx`) — da documentação, NÃO testado aqui
Comandos de docs.docker.com/ai/sandboxes, lidos em 27/11/2026 (detalhes em [`SBX.md`](SBX.md)). **O `sbx` não foi instalado nem rodado na máquina onde o kit foi feito**; confira no seu `sbx --help`.
```bash
# instalar: macOS
brew trust docker/tap && brew install docker/tap/sbx
# Windows
winget install Docker.sbx
# Linux (mexe no Docker da máquina: leia antes)
curl -fsSL https://get.docker.com | sudo SBX=1 sh

cd ~/meu-projeto
sbx policy init balanced           # rede equilibrada
sbx run --name loja claude         # ou: sbx run codex
# dentro do sandbox: bash fronteira.sh checar .
sbx secret set <serviço>           # chave fica no host; o agente vê "proxy-managed"
sbx rm loja                        # apaga a caixa e tudo o que ficou nela
```
O furo: rodando `sbx run` na pasta do projeto, a pasta entra na caixa para **leitura e escrita**. A caixa protege o resto do computador, não a pasta entregue.

### Testes
```bash
python3 testes/test_fronteira.py   # 13 testes, offline (sempre com --sem-rede)
./demo-docker.sh                   # Docker real; grava exemplos/caixa-frouxa.txt e caixa-fechada.txt
```
Os 13 casos: pasta limpa fecha · `.env` na pasta abre · **nunca mostra o valor** · `.env.example` não conta · `node_modules` é ignorado · variável com valor real abre e `proxy-managed` fecha · `GPG_KEY` (chave pública) não conta · isca na casa montada abre · chave ssh visível abre · saída em texto · opção errada sai com 2 · limite de tokens (número) não conta · chave do Stripe (`sk_live_`) no código abre.

Resultado em 27/11/2026: 13/13 OK. `demo-docker.sh` com `python:3.12` (Linux): caixa frouxa **ABERTA em 4 pontos**, caixa fechada **"Fronteira fechada"**. O demo achou um falso positivo (a `GPG_KEY` das imagens oficiais, que é chave pública), corrigido e coberto por teste.

### Limites
Ver [`LIMITES.md`](LIMITES.md): o sbx não foi testado; o teste procura por nome e formatos comuns (senha escrita de outro jeito escapa); na rede equilibrada os endereços liberados continuam abertos de propósito; "Docker dentro da caixa" só avisa.

## O processo, do início ao fim

Quem faz: 🧠 sessão com o Nei · ⚙️ script · 🤖 `claude -p`

1. 🧠 Ler a doc oficial do sbx e atualizar `SBX.md` (com a data da leitura).
2. ⚙️ `python3 testes/test_fronteira.py` → 11+ testes OK.
3. ⚙️ `./demo-docker.sh` → grava `exemplos/caixa-frouxa.txt` (ABERTA) e `exemplos/caixa-fechada.txt` (fechada).
4. 🧠 Guia PT/EN/ES em `guia/` (skill projetos-landing-guia), revisor independente, push.
5. 🧠 Portal (skill atualiza-portal) e tópico no Telegram.

## Licença

MIT · kit do [INEMA.CLUB](https://inema.club)
