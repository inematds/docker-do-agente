# Pedidos prontos (cole no seu agente)

## 1. Rodar o teste da fronteira antes de trabalhar
> Antes de qualquer tarefa, rode `bash fronteira.sh checar .` nesta pasta e me mostre o resultado inteiro.
> Se aparecer [ABERTO], pare e me diga o que fazer em cada item. Não abra nem mostre o conteúdo de nenhum arquivo citado.

## 2. Limpar a pasta antes de entregar ao agente
> Liste os arquivos que o teste da fronteira marcou como segredo. Para cada um, proponha onde ele deve ficar fora da
> pasta do projeto e o que trocar no código (ler de variável injetada pelo sbx secret). Não mova nada sem eu confirmar.

## 3. Montar a caixa no Docker comum (sem sbx)
> Monte um comando `docker run` para este projeto com: só uma cópia da pasta, sem .env, `--network none`, sem
> `/var/run/docker.sock`, teto de memória 4g. Depois rode o `fronteira.sh` lá dentro e me mostre o resultado.

## 4. Revisar uma caixa que já existe
> Leia este docker-compose / comando e me diga, item por item do teste da fronteira (pasta, casa, variáveis, Docker,
> internet), se a fronteira fica aberta ou fechada, e a menor mudança para fechar.
