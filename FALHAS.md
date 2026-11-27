# FALHAS

| data | o que quebrou | menor correção | prompt \| infra |
|---|---|---|---|
| 2026-11-27 | Banner EN saiu "THE TEST BOUNDARY" (destaque na palavra do meio inverteu a ordem) | `--destaque` na última palavra ("TEST") e reler a imagem | prompt |
| 2026-11-27 | Demo na imagem python:3.12 acusou GPG_KEY (chave pública) como senha e deixou a caixa fechada "aberta" | GPG_KEY, *_KEY_ID e *PUBLIC_KEY* fora da lista + teste | prompt |
| 2026-11-27 | Revisor: CLAUDE_CODE_MAX_OUTPUT_TOKENS (só número) saía como senha e abria a fronteira de quem usa Claude Code | nomes *_TOKENS e valor só numérico fora + teste; chave sk_live_ do Stripe entrou | prompt |
