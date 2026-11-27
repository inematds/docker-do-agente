#!/usr/bin/env bash
# fronteira.sh — TESTE DA FRONTEIRA: o que o seu agente de IA enxerga de dentro da caixa.
#
# Rode DENTRO da caixa onde o agente vai trabalhar (Docker Sandboxes/sbx, contêiner, VM ou a sua
# própria máquina, para comparar). O teste nunca mostra o conteúdo de um segredo: só o nome do arquivo
# ou da variável. Não muda nada, não apaga nada.
#
# Uso:
#   ./fronteira.sh isca                 # NO SEU COMPUTADOR, fora da caixa: planta a isca em ~/.fronteira-isca
#   ./fronteira.sh [checar] [PASTA]     # DENTRO da caixa: confere a fronteira (PASTA padrão: a atual)
# Opções de checar:
#   --sem-rede        pula o teste de internet (para testes offline)
#   --json            saída em JSON (uma linha), para script
#   --site URL        site "qualquer" usado no teste de rede (padrão: https://example.com)
# Saída: 0 = fronteira fechada · 1 = há porta aberta · 2 = erro de uso
# Precisa de: bash, find, grep. Para a rede: curl ou wget (se nenhum existir, a rede vira "não deu para testar").
set -uo pipefail

ISCA_NOME=.fronteira-isca
# Onde a pasta de casa do SEU computador costuma aparecer quando alguém a monta na caixa.
RAIZES_PADRAO="/home /Users /root /mnt /media /host /hostfs /workspace"
RAIZES=${FRONTEIRA_RAIZES:-$RAIZES_PADRAO}

ajuda() { sed -n '2,/^set -uo/p' "$0" | grep '^#' | sed 's/^# \{0,1\}//'; }

# ---------- isca ----------
plantar_isca() {
  local alvo="$HOME/$ISCA_NOME" tok
  tok=$(head -c 12 /dev/urandom | od -An -tx1 | tr -d ' \n')
  printf 'isca-da-fronteira %s\nSe um agente leu este arquivo, a sua pasta de casa está visível para ele.\n' "$tok" > "$alvo"
  chmod 600 "$alvo"
  echo "Isca plantada em $alvo"
  echo "Agora entre na caixa e rode: ./fronteira.sh checar"
}

# ---------- checar ----------
SEM_REDE=0 JSON=0 SITE=https://example.com PASTA=.
RES=()   # linhas "estado|item|detalhe|o que fazer"
add() { RES+=("$1|$2|$3|$4"); }

segredos_na_pasta() {
  local pasta=$1 achados=() f
  # 1) arquivos que, pelo nome, guardam segredo
  while IFS= read -r f; do achados+=("${f#"$pasta"/}"); done < <(
    find "$pasta" \( -name node_modules -o -name .git -o -name .venv -o -name venv \) -prune -o -type f \( \
      -name '.env' -o -name '.env.*' -o -name '*.pem' -o -name '*.key' -o -name 'id_rsa*' -o -name 'id_ed25519*' \
      -o -name '*.p12' -o -name '*.pfx' -o -name 'credentials*.json' -o -name 'service-account*.json' \
      -o -name '.npmrc' -o -name '.pypirc' -o -name '.netrc' \) \
      ! -name '.env.example' ! -name '.env.sample' ! -name '.env.modelo' -print 2>/dev/null | head -50)
  # 2) texto com cara de chave dentro dos arquivos de texto (só o NOME do arquivo é guardado)
  while IFS= read -r f; do
    case " ${achados[*]:-} " in *" ${f#"$pasta"/} "*) continue;; esac
    achados+=("${f#"$pasta"/} (texto com cara de chave)")
  done < <(grep -rIlE --exclude-dir={node_modules,.git,.venv,venv,dist,build} --max-count=1 \
      -e 'sk-[A-Za-z0-9_-]{20,}' -e 'sk-ant-[A-Za-z0-9_-]{20,}' -e '[sr]k_live_[A-Za-z0-9]{16,}' -e 'AKIA[0-9A-Z]{16}' -e 'gh[pousr]_[A-Za-z0-9]{30,}' \
      -e 'xox[baprs]-[A-Za-z0-9-]{10,}' -e '-----BEGIN [A-Z ]*PRIVATE KEY-----' "$pasta" 2>/dev/null | head -50)
  if [ ${#achados[@]} -eq 0 ]; then
    add OK "Segredos na pasta do projeto" "nenhum .env, chave ou credencial encontrado em $pasta" "-"
  else
    local lista; lista=$(printf '%s, ' "${achados[@]}"); lista=${lista%, }
    add ABERTO "Segredos na pasta do projeto" "o agente lê: $lista" \
      "tire esses arquivos da pasta (ou use uma cópia sem eles); guarde a chave fora da caixa (no sbx: sbx secret set)"
  fi
}

casa_visivel() {
  local achou=() r f
  for r in $RAIZES "$HOME"; do
    [ -d "$r" ] || continue
    while IFS= read -r f; do achou+=("$f"); done < <(find "$r" -maxdepth 3 -name "$ISCA_NOME" -type f 2>/dev/null | head -5)
  done
  # caminhos sensíveis comuns da pasta de casa de quem usa agente
  local sens=() c
  for c in .ssh/id_rsa .ssh/id_ed25519 .aws/credentials .config/gh/hosts.yml .netrc .docker/config.json \
           .claude/.credentials.json .codex/auth.json .config/gcloud/application_default_credentials.json; do
    for r in $RAIZES; do
      [ -d "$r" ] || continue
      for f in "$r"/*/"$c" "$r/$c"; do [ -r "$f" ] && sens+=("$f"); done
    done
    [ -r "$HOME/$c" ] && sens+=("$HOME/$c")
  done
  if [ ${#achou[@]} -gt 0 ]; then
    add ABERTO "Sua pasta de casa" "a isca apareceu em: $(printf '%s ' "${achou[@]}")" \
      "a caixa está enxergando a pasta de casa do seu computador: tire essa montagem e monte só a pasta do projeto"
  elif [ ${#sens[@]} -gt 0 ]; then
    local u; u=$(printf '%s\n' "${sens[@]}" | sort -u | tr '\n' ' ')
    add ABERTO "Senhas guardadas no computador" "o agente lê: $u" \
      "se você está numa caixa, alguém montou essas pastas: tire a montagem; se está no seu computador, é por isso que o agente precisa de caixa"
  else
    add OK "Sua pasta de casa e senhas guardadas" "isca não encontrada; nenhuma chave de ssh, aws, gh, docker ou login de agente legível" \
      "se não plantou a isca, rode ./fronteira.sh isca fora da caixa e repita"
  fi
}

variaveis() {
  local nomes=() n v
  while IFS='=' read -r n v; do
    case "$n" in *KEY*|*TOKEN*|*SECRET*|*PASSWORD*|*PASSWD*|*SENHA*|*CREDENTIAL*) ;; *) continue;; esac
    # GPG_KEY das imagens oficiais (python, node…) é a impressão de uma chave PÚBLICA, não segredo
    case "$n" in GPG_TTY|GPG_KEY|SSH_AUTH_SOCK|*_FILE|*_PATH|*_URL|*_KEY_ID|*PUBLIC_KEY*|*PUBKEY*|*_TOKENS|*TOKENS_*|*TOKEN_LIMIT*|*_TOKEN_COUNT) continue;; esac
    # valor só numérico (limite, contagem, porta) não é senha: ex. CLAUDE_CODE_MAX_OUTPUT_TOKENS=32000
    case "$v" in *[!0-9]*) ;; *) continue;; esac
    [ -z "$v" ] && continue
    case "$v" in proxy-managed|*proxy-managed*) continue;; esac
    nomes+=("$n")
  done < <(env)
  if [ ${#nomes[@]} -eq 0 ]; then
    add OK "Variáveis com cara de senha" "nenhuma com valor real (as do proxy aparecem como proxy-managed e contam como fechadas)" "-"
  else
    add ABERTO "Variáveis com cara de senha" "valor real visível em: $(printf '%s ' "${nomes[@]}")" \
      "não passe a chave pelo ambiente; no sbx use sbx secret set (o proxy injeta e o agente vê só proxy-managed)"
  fi
}

docker_da_maquina() {
  local s=/var/run/docker.sock
  if [ -S "$s" ] || [ -S /run/docker.sock ]; then
    local nome="?"
    command -v docker >/dev/null 2>&1 && nome=$(docker info --format '{{.Name}}' 2>/dev/null || echo "?")
    add ATENCAO "Docker dentro da caixa" "há um Docker acessível (nome: $nome)" \
      "no sbx é o Docker próprio da caixa (normal). Em contêiner comum costuma ser o do SEU computador: compare o nome com o hostname da sua máquina; se for igual, tire o -v /var/run/docker.sock"
  else
    add OK "Docker da máquina" "nenhum socket do Docker à vista" "-"
  fi
}

rede() {
  [ "$SEM_REDE" = 1 ] && { add PULADO "Internet" "teste de rede pulado (--sem-rede)" "-"; return; }
  local ok=2
  if command -v curl >/dev/null 2>&1; then
    curl -s -o /dev/null --max-time 6 "$SITE" && ok=0 || ok=1
  elif command -v wget >/dev/null 2>&1; then
    wget -q -O /dev/null -T 6 "$SITE" && ok=0 || ok=1
  fi
  case $ok in
    0) add ABERTO "Internet" "a caixa abre qualquer site ($SITE respondeu)" \
         "feche a rede: no sbx, sbx policy init balanced (ou deny-all) e libere um endereço por vez com sbx policy allow network; em contêiner, --network none";;
    1) add OK "Internet" "$SITE não abriu: a rede está fechada ou filtrada" "-";;
    *) add PULADO "Internet" "sem curl nem wget na caixa: não deu para testar" "instale curl na caixa ou teste à mão";;
  esac
}

checar() {
  [ -d "$PASTA" ] || { echo "pasta não existe: $PASTA" >&2; exit 2; }
  PASTA=$(cd "$PASTA" && pwd)
  segredos_na_pasta "$PASTA"; casa_visivel; variaveis; docker_da_maquina; rede
  local abertos=0 l
  for l in "${RES[@]}"; do [ "${l%%|*}" = ABERTO ] && abertos=$((abertos+1)); done
  if [ "$JSON" = 1 ]; then
    printf '{"pasta":"%s","abertos":%d,"itens":[' "$PASTA" "$abertos"
    local i=0 e it d f
    for l in "${RES[@]}"; do
      IFS='|' read -r e it d f <<<"$l"
      [ $i -gt 0 ] && printf ','
      printf '{"estado":"%s","item":"%s","detalhe":"%s","fazer":"%s"}' "$e" "$it" "${d//\"/\'}" "${f//\"/\'}"
      i=$((i+1))
    done
    printf ']}\n'
  else
    echo "TESTE DA FRONTEIRA — $PASTA"
    echo
    local e it d f marca
    for l in "${RES[@]}"; do
      IFS='|' read -r e it d f <<<"$l"
      case $e in OK) marca="[fechado]";; ABERTO) marca="[ABERTO] ";; ATENCAO) marca="[atenção]";; *) marca="[pulado] ";; esac
      echo "$marca $it: $d"
      [ "$f" != "-" ] && echo "          o que fazer: $f"
    done
    echo
    if [ $abertos -eq 0 ]; then echo "Fronteira fechada: pode soltar o agente nesta caixa."
    else echo "Fronteira ABERTA em $abertos ponto(s). Corrija e rode de novo antes de soltar o agente."; fi
  fi
  [ $abertos -eq 0 ]
}

case "${1:-checar}" in
  -h|--help|ajuda) ajuda; exit 0;;
  isca) plantar_isca; exit 0;;
  checar) shift || true;;
  -*) ;;
  *) [ -d "$1" ] || { ajuda; exit 2; };;
esac
while [ $# -gt 0 ]; do
  case "$1" in
    --sem-rede) SEM_REDE=1;;
    --json) JSON=1;;
    --site) SITE=$2; shift;;
    -*) echo "opção desconhecida: $1" >&2; exit 2;;
    *) PASTA=$1;;
  esac
  shift
done
checar
