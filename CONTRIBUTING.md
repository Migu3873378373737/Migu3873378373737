# 🤝 Contribuindo com o AstraBot NG

Obrigado pelo interesse! Este documento descreve o fluxo de contribuição.

---

## 1. Código de conduta

Seja respeitoso, claro e objetivo. Discussões técnicas com foco no produto.

---

## 2. Como contribuir

### Reportar bugs

Ao abrir issue, inclua:

- Versão da engine (`ng versao` / commit).
- Sistema operacional (`uname -a`, Termux ou Linux).
- Passos de reprodução.
- Saída do modo lote: `bash testar.sh`.
- Trecho relevante de `dados/saida.json`.

### Pull requests

1. Fork do projeto.
2. Branch descritivo: `feat/eco-comando`.
3. Altere `src/` (nunca edite `bot.ng`).
4. Rode:

```bash
bash montar.sh
bash testar.sh
```

5. Atualize documentação: `docs/`, README, se aplicável.
6. Commit e push; abra PR com descrição do comportamento.

### Padrões

- Manter estilo NG usado nos módulos (funções com docstring curta em comentário).
- Prefixos de globais em MAIÚSCULAS; locais em minúsculas/CamelCase.
- Retornar sempre com `Y = ...`.
- Usar utilitários existentes de `src/nucleo/utilitarios.ng` antes de criar duplicação.
- Preferir dados via `dados/*.json`, não in-memory solto para estado persistente.
- Atualizar `docs/COMANDOS.md` para qualquer novo comando.

### Testes

- Novos comandos: adicionar `executar_teste` no `testar.sh`.
- Novos módulos: garantir inclusão no `montar.sh` e roteador.
- Modificações de config: validar `docs/INSTALACAO.md` e `docs/SEGURANCA.md`.

---

## 3. Regras da linguagem NG (resumo)

Veja [docs/DESENVOLVIMENTO.md](docs/DESENVOLVIMENTO.md#2-sintaxeessencial-da-ng) para o detalhe.

Resumo rápido:

- Funções terminam com `Y = ...`.
- Condicionais: `Se ... [ ... ] Senao [ ... ]`.
- Laços: `Enquanto`, `Loop X in Lista`.
- Sem `break` → use flags.
- Strings indexadas por byte; sem manipulação nativa.
- Listas via JSON.Parse; sem push.
- Evitar identificadores reservados (`Fim`, `Se`, `Y`, etc.).
- Evitar shadowing global por uso do mesmo nome em escopo local.

---

## 4. Commits

Mensagens descritivas:

```text
feat(sistema): relatorio completo de hardware no comando ping

docs: adiciona guia de instalacao e arquitetura
test: cobre aliases de ping/info
```

---

## 5. Licença e uso comercial

Por padrão, o código é publicado como software de uso pessoal. Consulte o proprietário antes de sublicenciar.

---

## 6. Publicação

Após merge, o repositório pode ser publicado.

```bash
git add -A
git commit -m "chore: preparacao inicial"
git branch -M main
git push -u origin main
```
