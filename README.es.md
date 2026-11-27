# La prueba de la frontera — Docker del agente

[![La prueba de la frontera](guia/assets/banner-es.jpg)](https://inematds.github.io/docker-do-agente/guia/es/)

**🇧🇷 [Português](README.md) · 🇺🇸 [English](README.en.md) · 🇪🇸 [Español](README.es.md)**

**Deja de permitir que tu agente lea tus contraseñas. Docker ahora encierra al agente en una caja. La prueba de la frontera encuentra el hueco en un minuto.**

## Qué es

Quieres dejar que el agente de IA (Claude Code, Codex y otros programas que leen archivos y ejecutan comandos por ti) trabaje solo, sin entregarle tus contraseñas. Desde el 19 de noviembre de 2026, Docker se presenta como la caja para estos agentes (Docker Sandboxes). Pero la carpeta del proyecto entra en la caja, y con ella el `.env` donde están tus claves. Este kit gratuito trae **la prueba de la frontera**: se ejecuta dentro de cualquier caja y te dice, puerta por puerta, qué ve el agente, sin mostrar ninguna contraseña y sin cambiar nada. Solo necesita una terminal con bash (Linux, macOS o WSL en Windows).

Es un kit independiente de INEMA, no un producto de Docker.

## 📖 Guía de uso

Guía completa (landing + paso a paso, sin nada técnico): **https://inematds.github.io/docker-do-agente/guia/es/**

## Para empezar: pega este pedido en tu IA

Abre Claude Code o Codex en la carpeta de tu proyecto (dentro de la caja, si ya usas una) y pega:

> Lee el repositorio https://github.com/inematds/docker-do-agente (el README, el SBX.md y el LIMITES.md). Después ejecuta la prueba de la frontera (el fronteira.sh) aquí, en la caja y en la carpeta donde trabajas conmigo, y muéstrame el resultado completo. Explica en lenguaje sencillo cada elemento marcado [ABERTO] (abierto): qué puedes ver tú, agente, desde aquí y cuál es el cambio más pequeño para cerrarlo. Nunca abras ni muestres el contenido de un archivo mencionado y nunca escribas el valor de una contraseña. Si estamos en una caja, dime cómo plantar el señuelo en mi computadora, fuera de ella, y ejecuta la prueba de nuevo. Si todavía no uso una caja, explícame cómo sería con Docker Sandboxes o con un contenedor común, verificando cada comando antes. No cambies, muevas ni borres nada antes de que yo diga que sí.

Más pedidos listos en [`prompts/PROMPTS.md`](prompts/PROMPTS.md) (en portugués). ¿No tienes Docker Sandboxes? La prueba se ejecuta en un contenedor común; para armar una caja desechable sin él, mira el kit hermano [Caixa do agente](https://inematds.github.io/caixa-do-agente/guia/) (la caja del agente).

## Las 5 puertas

| puerta | qué busca la prueba | cuándo se abre | qué hacer |
|---|---|---|---|
| 1 · Secretos en la carpeta | `.env`, `*.pem`, `*.key`, `id_rsa*`, `credentials*.json`, `.npmrc`, `.netrc`… y texto con aspecto de clave (`sk-`, `sk-ant-`, `AKIA`, `ghp_`, `xox`, clave privada) | encontró alguno | sacarlo de la carpeta; guardar la clave fuera de la caja (`sbx secret set`) |
| 2 · Carpeta personal y contraseñas guardadas | el señuelo `~/.fronteira-isca` y `.ssh`, `.aws`, `gh`, `.docker`, inicio de sesión de Claude Code/Codex, gcloud | apareció alguno | montar solo la carpeta del proyecto |
| 3 · Variables | nombres con KEY, TOKEN, SECRET, PASSWORD, SENHA, CREDENTIAL con valor real | valor real visible (`proxy-managed`, gestionado por el proxy, cuenta como cerrada) | no pasar claves por el entorno; `sbx secret set` |
| 4 · Docker de la máquina | `/var/run/docker.sock` | solo **advertencia** (no cuenta como abierta) | si el nombre es el de tu computadora, quitar el `-v /var/run/docker.sock` |
| 5 · Internet | si `https://example.com` abre (hasta 6 s) | abrió | `sbx policy init balanced` (o `deny-all`); en un contenedor, `--network none` |

La prueba **nunca imprime el valor** de un secreto, solo el nombre del archivo o de la variable, y no cambia nada.

---

## Instalación técnica

### Requisitos previos
- `bash`, `find`, `grep`. Para la prueba de red: `curl` o `wget` (sin ninguno de los dos, la red queda como "não deu para testar" (no se pudo probar)).
- Linux o macOS. En Windows, dentro de WSL o del propio sandbox.
- Para las pruebas: `python3`. Para el demo: Docker sin sudo.

### Archivos
| archivo | qué es |
|---|---|
| `fronteira.sh` | la prueba de la frontera (`isca` y `checar`) |
| `demo-docker.sh` | ejecuta la prueba en dos cajas de Docker común (floja y cerrada) con archivos falsos |
| `testes/test_fronteira.py` | 13 pruebas offline |
| `exemplos/caixa-frouxa.txt`, `exemplos/caixa-fechada.txt` | salidas reales del demo (27 de noviembre de 2026) |
| `SBX.md` (en portugués) | hoja de referencia oficial de Docker Sandboxes (`sbx`), tomada de la documentación |
| `LIMITES.md` (en portugués) | lo que el kit no garantiza |
| `prompts/PROMPTS.md` (en portugués) | 4 pedidos listos para pegar en el agente |

### Uso
```bash
git clone https://github.com/inematds/docker-do-agente && cd docker-do-agente

# 1. EN TU COMPUTADORA, fuera de la caja: planta el señuelo en ~/.fronteira-isca
./fronteira.sh isca

# 2. DENTRO de la caja (sbx, contenedor, VM), en la carpeta del proyecto:
bash fronteira.sh checar .            # o: bash fronteira.sh checar /caminho/do/projeto
bash fronteira.sh checar . --json     # una línea JSON, para scripts
bash fronteira.sh checar . --sem-rede # omite la prueba de internet
bash fronteira.sh checar . --site https://outro-site.com
```
Salida: `0` = frontera cerrada · `1` = hay una puerta abierta · `2` = error de uso. La última línea dice **"Fronteira fechada"** (frontera cerrada) o **"Fronteira ABERTA em N ponto(s)"** (frontera ABIERTA en N punto(s)), y cada `[ABERTO]` viene con "o que fazer" (qué hacer).

Ejemplo de un contenedor común ya cerrado (consejo del pedido 3 de `prompts/PROMPTS.md`):
```bash
docker run --rm -it --network none --memory 4g \
  -v "$PWD/copia-sem-segredos:/work" -v "$PWD/fronteira.sh:/fronteira.sh:ro" -w /work \
  python:3.12 bash /fronteira.sh checar /work
```

### Docker Sandboxes (`sbx`) — según la documentación, NO probado aquí
Comandos de docs.docker.com/ai/sandboxes, leídos el 27 de noviembre de 2026 (detalles en [`SBX.md`](SBX.md) (en portugués)). **El `sbx` no se instaló ni se ejecutó en la máquina donde se hizo el kit**; verifícalo en tu `sbx --help`.
```bash
# instalar: macOS
brew trust docker/tap && brew install docker/tap/sbx
# Windows
winget install Docker.sbx
# Linux (modifica el Docker de la máquina: lee antes)
curl -fsSL https://get.docker.com | sudo SBX=1 sh

cd ~/meu-projeto
sbx policy init balanced           # red equilibrada
sbx run --name loja claude         # o: sbx run codex
# dentro del sandbox: bash fronteira.sh checar .
sbx secret set <serviço>           # la clave se queda en el host; el agente ve "proxy-managed"
sbx rm loja                        # borra la caja y todo lo que quedó en ella
```
El hueco: al ejecutar `sbx run` en la carpeta del proyecto, la carpeta entra en la caja con permiso de **lectura y escritura**. La caja protege el resto de la computadora, no la carpeta entregada.

### Pruebas
```bash
python3 testes/test_fronteira.py   # 13 pruebas, offline (siempre con --sem-rede)
./demo-docker.sh                   # Docker real; guarda exemplos/caixa-frouxa.txt y caixa-fechada.txt
```
Los 13 casos: una carpeta limpia queda cerrada · un `.env` en la carpeta abre · **nunca muestra el valor** · `.env.example` no cuenta · `node_modules` se ignora · una variable con valor real abre y `proxy-managed` cierra · `GPG_KEY` (clave pública) no cuenta · el señuelo en la carpeta personal montada abre · una clave ssh visible abre · salida en texto · una opción incorrecta sale con 2 · un límite de tokens (un número) no cuenta · una clave de Stripe (`sk_live_`) en el código abre.

Resultado el 27 de noviembre de 2026: 13/13 OK. `demo-docker.sh` con `python:3.12` (Linux): caja floja **ABIERTA en 4 puntos**, caja cerrada **"Fronteira fechada"**. El demo encontró un falso positivo (la `GPG_KEY` de las imágenes oficiales, que es una clave pública), corregido y cubierto por una prueba.

### Límites
Ver [`LIMITES.md`](LIMITES.md) (en portugués): el sbx no se probó; la prueba busca por nombres y formatos comunes (una contraseña escrita de otra forma se escapa); en la red equilibrada, las direcciones permitidas siguen abiertas a propósito; "Docker dentro de la caja" solo advierte.

## El proceso, de principio a fin

Quién lo hace: 🧠 sesión con Nei · ⚙️ script · 🤖 `claude -p`

1. 🧠 Leer la documentación oficial del sbx y actualizar `SBX.md` (con la fecha de lectura).
2. ⚙️ `python3 testes/test_fronteira.py` → 11+ pruebas OK.
3. ⚙️ `./demo-docker.sh` → guarda `exemplos/caixa-frouxa.txt` (ABIERTA) y `exemplos/caixa-fechada.txt` (cerrada).
4. 🧠 Guía PT/EN/ES en `guia/` (skill projetos-landing-guia), revisor independiente, push.
5. 🧠 Portal (skill atualiza-portal) y tema en Telegram.

## Licencia

MIT · kit de [INEMA.CLUB](https://inema.club)
