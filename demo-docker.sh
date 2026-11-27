#!/usr/bin/env bash
# demo-docker.sh — mostra o teste da fronteira em duas caixas de Docker comum, com arquivos de mentira:
#   1. CAIXA FROUXA: pasta do projeto com .env, "casa" montada, socket do Docker e internet liberada
#   2. CAIXA FECHADA: cópia do projeto sem segredos, sem rede, sem casa e sem socket
# Nada do seu computador de verdade entra: a "casa" e as chaves são criadas numa pasta temporária.
# Uso: ./demo-docker.sh [imagem]   (padrão python:3.12, que tem bash e curl)
# Precisa: Docker sem sudo. Grava as duas saídas em exemplos/.
set -euo pipefail
IMG=${1:-python:3.12}
AQUI=$(cd "$(dirname "$0")" && pwd)
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
mkdir -p "$T/projeto" "$T/casa/eu/.ssh" "$T/limpo"
echo "print('loja')" > "$T/projeto/app.py"
printf 'BANCO_SENHA=de-mentira\nPAGAMENTO_KEY=de-mentira\n' > "$T/projeto/.env"
echo "chave de mentira" > "$T/casa/eu/.ssh/id_ed25519"
HOME="$T/casa/eu" bash "$AQUI/fronteira.sh" isca >/dev/null
cp "$T/projeto/app.py" "$T/limpo/"
mkdir -p "$AQUI/exemplos"

echo "== 1. caixa frouxa"
SOCK=(); [ -S /var/run/docker.sock ] && SOCK=(-v /var/run/docker.sock:/var/run/docker.sock)
docker run --rm -e OPENAI_API_KEY=de-mentira -v "$T/projeto:/work" -v "$T/casa:/home" "${SOCK[@]}" \
  -v "$AQUI/fronteira.sh:/fronteira.sh:ro" -w /work "$IMG" bash /fronteira.sh checar /work \
  | tee "$AQUI/exemplos/caixa-frouxa.txt" || true

echo; echo "== 2. caixa fechada"
docker run --rm --network none -v "$T/limpo:/work" -v "$AQUI/fronteira.sh:/fronteira.sh:ro" -w /work "$IMG" \
  bash /fronteira.sh checar /work | tee "$AQUI/exemplos/caixa-fechada.txt"
