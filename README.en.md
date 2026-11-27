# The boundary test — The agent's Docker

[![The boundary test](guia/assets/banner-en.jpg)](https://inematds.github.io/docker-do-agente/guia/en/)

**🇧🇷 [Português](README.md) · 🇺🇸 [English](README.en.md) · 🇪🇸 [Español](README.es.md)**

**Stop letting your agent read your passwords. Docker now locks the agent in a box. The boundary test finds the hole in one minute.**

## What it is

You want to let your AI agent (Claude Code, Codex and other programs that read files and run commands for you) work on its own, without handing it your passwords. Since November 19, 2026, Docker has presented itself as the box for these agents (Docker Sandboxes). But the project folder goes into the box, and with it the `.env` file where your keys are. This free kit brings you **the boundary test**: it runs inside any box and tells you, door by door, what the agent can see, without showing any password and without changing anything. All you need is a terminal with bash (Linux, macOS or WSL on Windows).

This is an independent kit by INEMA, not a Docker product.

## 📖 User guide

Complete guide (landing page + step by step, nothing technical): **https://inematds.github.io/docker-do-agente/guia/en/**

## To get started: paste this request into your AI

Open Claude Code or Codex in your project folder (inside the box, if you already use one) and paste:

> Read the repository https://github.com/inematds/docker-do-agente (the README, SBX.md and LIMITES.md). Then run the boundary test (fronteira.sh) here, in the box and in the folder where you work with me, and show me the whole result. Explain in plain language each item marked [ABERTO] (open): what you, the agent, can see from here and what the smallest change is to close it. Never open or show the contents of any file it mentions and never write out the value of a password. If we are in a box, tell me how to plant the bait on my computer, outside it, and run the test again. If I don't use a box yet, explain to me what it would look like with Docker Sandboxes or with a regular container, checking each command first. Don't change, move or delete anything before I say yes.

More ready-made requests in [`prompts/PROMPTS.md`](prompts/PROMPTS.md) (in Portuguese). No Docker Sandboxes? The test runs in a regular container; to set up a disposable box without it, see the sister kit [Caixa do agente](https://inematds.github.io/caixa-do-agente/guia/) (the agent's box).

## The 5 doors

| door | what the test looks for | when it opens | what to do |
|---|---|---|---|
| 1 · Secrets in the folder | `.env`, `*.pem`, `*.key`, `id_rsa*`, `credentials*.json`, `.npmrc`, `.netrc`… and text that looks like a key (`sk-`, `sk-ant-`, `AKIA`, `ghp_`, `xox`, private key) | it found one | take it out of the folder; keep the key outside the box (`sbx secret set`) |
| 2 · Home folder and stored passwords | the bait `~/.fronteira-isca` and `.ssh`, `.aws`, `gh`, `.docker`, Claude Code/Codex login, gcloud | any of them showed up | mount only the project folder |
| 3 · Variables | names containing KEY, TOKEN, SECRET, PASSWORD, SENHA, CREDENTIAL with a real value | a real value is visible (`proxy-managed` counts as closed) | don't pass keys through the environment; use `sbx secret set` |
| 4 · The machine's Docker | `/var/run/docker.sock` | only a **warning** (doesn't count as open) | if the name is your computer's, remove `-v /var/run/docker.sock` |
| 5 · Internet | whether `https://example.com` opens (up to 6 s) | it opened | `sbx policy init balanced` (or `deny-all`); in a container, `--network none` |

The test **never prints the value** of a secret, only the name of the file or variable, and it changes nothing.

---

## Technical installation

### Prerequisites
- `bash`, `find`, `grep`. For the network test: `curl` or `wget` (without either one, the network shows as "não deu para testar", meaning it could not be tested).
- Linux or macOS. On Windows, inside WSL or the sandbox itself.
- For the tests: `python3`. For the demo: Docker without sudo.

### Files
| file | what it is |
|---|---|
| `fronteira.sh` | the boundary test (`isca`, bait, and `checar`, check) |
| `demo-docker.sh` | runs the test in two regular Docker boxes (loose and closed) with fake files |
| `testes/test_fronteira.py` | 13 offline tests |
| `exemplos/caixa-frouxa.txt`, `exemplos/caixa-fechada.txt` | real outputs from the demo (November 27, 2026) |
| `SBX.md` | official Docker Sandboxes (`sbx`) cheat sheet, from the documentation (in Portuguese) |
| `LIMITES.md` | what the kit does not guarantee (in Portuguese) |
| `prompts/PROMPTS.md` | 4 ready-made requests to paste into the agent (in Portuguese) |

### Usage
```bash
git clone https://github.com/inematds/docker-do-agente && cd docker-do-agente

# 1. ON YOUR COMPUTER, outside the box: plants the bait in ~/.fronteira-isca
./fronteira.sh isca

# 2. INSIDE the box (sbx, container, VM), in the project folder:
bash fronteira.sh checar .            # or: bash fronteira.sh checar /caminho/do/projeto
bash fronteira.sh checar . --json     # a single JSON line, for scripts
bash fronteira.sh checar . --sem-rede # skips the internet test
bash fronteira.sh checar . --site https://outro-site.com
```
Exit code: `0` = boundary closed · `1` = there is an open door · `2` = usage error. The last line says **"Fronteira fechada"** (boundary closed) or **"Fronteira ABERTA em N ponto(s)"** (boundary OPEN at N point(s)), and each `[ABERTO]` (open) comes with "o que fazer" (what to do).

Example of a regular container that is already closed (tip from request 3 in `prompts/PROMPTS.md`):
```bash
docker run --rm -it --network none --memory 4g \
  -v "$PWD/copia-sem-segredos:/work" -v "$PWD/fronteira.sh:/fronteira.sh:ro" -w /work \
  python:3.12 bash /fronteira.sh checar /work
```

### Docker Sandboxes (`sbx`) — from the documentation, NOT tested here
Commands from docs.docker.com/ai/sandboxes, read on November 27, 2026 (details in [`SBX.md`](SBX.md), in Portuguese). **`sbx` was not installed or run on the machine where the kit was built**; check your own `sbx --help`.
```bash
# install: macOS
brew trust docker/tap && brew install docker/tap/sbx
# Windows
winget install Docker.sbx
# Linux (changes the machine's Docker: read first)
curl -fsSL https://get.docker.com | sudo SBX=1 sh

cd ~/meu-projeto
sbx policy init balanced           # balanced network
sbx run --name loja claude         # or: sbx run codex
# inside the sandbox: bash fronteira.sh checar .
sbx secret set <serviço>           # the key stays on the host; the agent sees "proxy-managed"
sbx rm loja                        # deletes the box and everything left in it
```
The hole: when you run `sbx run` in the project folder, the folder goes into the box with **read and write** access. The box protects the rest of the computer, not the folder you handed over.

### Tests
```bash
python3 testes/test_fronteira.py   # 13 tests, offline (always with --sem-rede)
./demo-docker.sh                   # real Docker; writes exemplos/caixa-frouxa.txt and caixa-fechada.txt
```
The 13 cases: a clean folder closes · `.env` in the folder opens · **never shows the value** · `.env.example` doesn't count · `node_modules` is ignored · a variable with a real value opens and `proxy-managed` closes · `GPG_KEY` (public key) doesn't count · bait in the mounted home folder opens · a visible ssh key opens · text output · a wrong option exits with 2 · a token limit (a number) doesn't count · a Stripe key (`sk_live_`) in the code opens.

Result on November 27, 2026: 13/13 OK. `demo-docker.sh` with `python:3.12` (Linux): the loose box was **ABERTA em 4 pontos** (OPEN at 4 points), the closed box gave **"Fronteira fechada"**. The demo found a false positive (the `GPG_KEY` in the official images, which is a public key), now fixed and covered by a test.

### Limits
See [`LIMITES.md`](LIMITES.md) (in Portuguese): sbx was not tested; the test searches by name and common formats (a password written some other way slips through); on the balanced network, the allowed addresses stay open on purpose; "Docker inside the box" only gives a warning.

## The process, from start to finish

Who does it: 🧠 session with Nei · ⚙️ script · 🤖 `claude -p`

1. 🧠 Read the official sbx docs and update `SBX.md` (with the date they were read).
2. ⚙️ `python3 testes/test_fronteira.py` → 11+ tests OK.
3. ⚙️ `./demo-docker.sh` → writes `exemplos/caixa-frouxa.txt` (ABERTA, open) and `exemplos/caixa-fechada.txt` (closed).
4. 🧠 PT/EN/ES guide in `guia/` (projetos-landing-guia skill), independent reviewer, push.
5. 🧠 Portal (atualiza-portal skill) and Telegram topic.

## License

MIT · a kit by [INEMA.CLUB](https://inema.club)
