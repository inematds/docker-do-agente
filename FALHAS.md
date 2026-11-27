# FALHAS

| data | o que quebrou | menor correção | prompt \| infra |
|---|---|---|---|
| 2026-11-27 | Demo na imagem python:3.12 acusou GPG_KEY (chave pública) como senha e deixou a caixa fechada "aberta" | GPG_KEY, *_KEY_ID e *PUBLIC_KEY* fora da lista + teste | prompt |
