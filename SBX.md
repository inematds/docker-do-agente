# Docker Sandboxes (`sbx`) — cola oficial

Fonte: docs.docker.com/ai/sandboxes e docker.com/products/docker-sandboxes, lidas em 27/11/2026.
**Não testado neste kit** (ver LIMITES.md): confira no seu `sbx --help`.

## O que é
- Cada agente roda numa **microVM** com kernel próprio, Docker próprio, arquivos e rede próprios. O que ele instala,
  baixa ou sobe fica lá dentro; `sbx rm` descarta tudo.
- CLI própria, **não precisa do Docker Desktop**. Local é grátis; nuvem é cobrada por segundo (de US$ 0,07/h com
  1 vCPU e 2 GB a US$ 1,12/h com 16 vCPU e 32 GB).
- Agentes citados pela Docker: Claude Code, Codex, Gemini, Kiro, Cursor, GitHub Copilot, Warp, NanoClaw.

## Instalar
| sistema | comando |
|---|---|
| macOS | `brew trust docker/tap && brew install docker/tap/sbx` |
| Windows | `winget install Docker.sbx` |
| Linux | `curl -fsSL https://get.docker.com \| sudo SBX=1 sh` (mexe no Docker da máquina: leia antes) |

## Usar
```bash
cd ~/meu-projeto
sbx policy init balanced          # rede: bloqueia tudo e libera o básico (APIs de IA, pacotes, GitHub…)
sbx run --name loja claude        # ou: sbx run codex
sbx run --name loja claude -- "rode os testes e corrija"
sbx policy ls                     # o que está liberado
sbx policy allow network registry.npmjs.org   # libera um endereço
sbx rm loja                       # apaga a caixa e tudo o que ficou nela
```

## Os três jeitos da rede
| preset | valor | o que faz |
|---|---|---|
| Aberta | `allow-all` | libera tudo |
| Equilibrada | `balanced` | bloqueia por padrão e libera a lista básica |
| Fechada | `deny-all` | não libera nada; você libera endereço por endereço |

## Chaves
- Guarde no seu computador: `sbx secret set <serviço>`. Um proxy do lado de fora coloca a chave no pedido; lá dentro o
  agente só vê `proxy-managed`.
- Claude Code por assinatura (Max, Team ou Enterprise, palavras da doc): `/login` dentro do sandbox; o token fica no host.
- Codex: `sbx secret set openai --oauth`.

## O furo que o teste da fronteira pega
Rodando `sbx run` na pasta do projeto, **a pasta entra na caixa para leitura e escrita**: o agente vê os mesmos arquivos
que você, inclusive o `.env`. A caixa protege o resto do computador, não a pasta que você entregou. Rode o
`fronteira.sh` lá dentro antes de soltar o agente.
