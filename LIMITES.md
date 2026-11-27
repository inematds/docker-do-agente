# LIMITES — o que este kit NÃO garante

- **O `sbx` não foi instalado nem rodado na máquina onde o kit foi feito** (27/11/2026). O instalador do Linux
  (`curl -fsSL https://get.docker.com | sudo SBX=1 sh`) mexe no Docker que roda outros serviços ali, e o usuário não
  está no grupo `kvm`. Os comandos do `SBX.md` vêm da documentação oficial, lida em 27/11/2026: confira no seu `sbx --help`.
- O `fronteira.sh` foi testado: 13 testes offline e o `demo-docker.sh` em Docker comum (imagem python:3.12, Linux).
  Dentro de um sandbox do `sbx` ele ainda não rodou.
- O teste procura segredos por NOME de arquivo e por padrões comuns de chave (sk-, sk-ant-, AKIA, ghp_, xox, chave privada).
  Senha escrita de outro jeito escapa. Ele diminui o risco; não prova que não há segredo.
- O teste de internet abre um site qualquer (example.com). No preset Balanced do sbx esse site deve falhar; os endereços
  liberados (APIs de IA, pacotes, GitHub) continuam abertos, de propósito.
- "Docker dentro da caixa" só avisa: no sbx o Docker de dentro é o da própria caixa (normal); em contêiner comum, com
  `-v /var/run/docker.sock`, é o do seu computador, e aí o agente manda na máquina.
- Linux e macOS (bash). No Windows, rode dentro do WSL ou do próprio sandbox.
