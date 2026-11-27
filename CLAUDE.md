# CLAUDE.md — docker-do-agente

Kit: o TESTE DA FRONTEIRA (`fronteira.sh`) mostra o que um agente de IA enxerga de dentro da caixa
(Docker Sandboxes/sbx, contêiner, VM). Leia README.md, SBX.md e LIMITES.md antes de mexer.
Fatos do Docker só de docs.docker.com / docker.com (SBX.md tem a fonte e a data); nada de número sem fonte.
O `fronteira.sh` nunca imprime o valor de um segredo, só o nome: qualquer mudança mantém isso (teste `test_nunca_mostra_valor`).

- Testes: `python3 testes/test_fronteira.py` (offline) e `./demo-docker.sh` (Docker real, arquivos de mentira).
- Commits: autor `inematds <inematds@gmail.com>`. Guia em `guia/` (PT + en/ + es/).

## O processo, do início ao fim
1. 🧠 Ler a doc oficial do sbx e atualizar SBX.md (data da leitura).
2. ⚙️ `python3 testes/test_fronteira.py` → 11+ testes OK.
3. ⚙️ `./demo-docker.sh` → grava `exemplos/caixa-frouxa.txt` (ABERTA) e `exemplos/caixa-fechada.txt` (fechada).
4. 🧠 Guia PT/EN/ES em `guia/` (skill projetos-landing-guia), revisor independente, push.
5. 🧠 Portal (skill atualiza-portal) e tópico no INEMA.DEV.

## Self-learning

When I correct you, or you catch yourself making a mistake: before continuing, add the lesson as a one-line rule under ## Lessons, so it never happens again.

## Lessons
- A variável GPG_KEY das imagens oficiais (python, node) é impressão de chave pública: não é segredo (falso positivo achado no demo, 27/11/2026).
