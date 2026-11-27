# 🛠️ Guia de Desenvolvimento

Este guia explica como trabalhar no código, adicionar comandos e evitar as armadilhas da linguagem NG.

---

## 1. Fluxo de trabalho

```text
1. Editar arquivos em src/
2. bash montar.sh          # regenera bot.ng
3. bash testar.sh          # valida em modo lote
4. bash iniciar.sh         # testa no WhatsApp real
```

**Nunca edite `bot.ng` diretamente.** Ele é gerado e qualquer alteração será perdida no próximo `montar.sh`.

Se alterar a engine em `ng-engine/`, recompile:

```bash
bash compilar-ng.sh
```

---

## 2. Ordem de concatenação

`montar.sh` monta `bot.ng` nesta ordem:

1. `src/00_base.ng`
2. `src/nucleo/utilitarios.ng`
3. `src/nucleo/configuracao.ng`
4. `src/nucleo/transporte.ng`
5. `src/nucleo/conexao.ng`
6. `src/nativo.ng`
7. `src/native_whatsapp.ng`
8. `src/nucleo/registro.ng`
9. `src/nucleo/contexto.ng`
10. `src/nucleo/despachante.ng`
11. `src/modulos/menus.ng`
12. `src/modulos/painel.ng`
13. `src/modulos/diversao.ng`
14. `src/modulos/admin.ng`
15. `src/modulos/download.ng`
16. `src/modulos/ia.ng`
17. `src/modulos/sistema.ng`
18. `src/principal.ng`

A ordem importa:

- Funções e constantes precisam existir antes de serem usadas em tempo de execução.
- `principal.ng` contém código executável e deve ser o último.
- Se adicionar um novo módulo, inclua-o no array `ARQUIVOS` de `montar.sh`, **antes** de `principal.ng`.

---

## 3. Sintaxe essencial da NG

### Funções e retorno

```ng
Função Minha_Funcao(A, B) [
    Resultado = A + B
    Y = Resultado
]
```

- Toda função retorna o valor da variável global `Y`.
- `Y` deve ser a última atribuição, pois chamadas de função também mexem em `Y`.
- Funções são globais, mesmo definidas em arquivos diferentes.

### Condicionais

```ng
Se Id == "ping" [
    Cmd_Ping(Ctx)
] Senao [
    Responder(Ctx, "desconhecido")
]
```

### Laços

```ng
Loop Item in Lista [
    Print Item
]

Enquanto K < 10 [
    K = K + 1
]
```

A NG **não tem `break`**. Use flags:

```ng
Achou = false
Loop Item in Lista [
    Se Achou == false [
        Se Item == Procurado [
            Achou = true
        ]
    ]
]
```

### Strings

Não há biblioteca de strings. O padrão é indexar bytes:

```ng
Tam = Tamanho_Texto(Txt)
Primeira = Txt[0]
Parte = Subtexto(Txt, 2, 5)
```

Funções úteis em `src/nucleo/utilitarios.ng`:

| Função | Uso |
|---|---|
| `Tamanho_Texto(Txt)` | Comprimento em bytes |
| `Subtexto(Txt, Inicio, Qtd)` | Fatia de texto |
| `Minusculo`, `Maiusculo` | Caixa |
| `Dividir_Palavras(Txt)` | Divide por espaços |
| `Juntar_Trecho(Lista, Ini, Fim)` | Junta palavras com espaço |
| `Pertence(Lista, Item)` | Verifica item em lista |
| `Num(Valor)` | Número → texto |
| `Barra(Atual, Total)` | Barra de progresso |
| `Estado_Texto(bool)` | ✅/❌ |

### Listas e JSON

Listas são arrays NG obtidos de `JSON.Parse`:

```ng
Lista = JSON.Parse("[]")
Lista = JSON.Parse("[1,2,3]")
Tamanho = JSON.Tamanho(Lista)
Item = Lista[0]
```

Não existe `push`. Para adicionar, reconstrua a lista:

```ng
Partes = ""
Qtd = 0
Loop Item in Lista [
    Partes = Partes + Virgula(Qtd) + JSON.Stringify(Item)
    Qtd = Qtd + 1
]

Novo = JSON.Parse("{}")
Novo.nome = "Teste"
Partes = Partes + Virgula(Qtd) + JSON.Stringify(Novo)
Lista = JSON.Parse("[" + Partes + "]")
```

### Nomes de variáveis

- **MAIÚSCULAS**: estado global / constantes (`CFG`, `REGISTRO`, `SAIDA_TXT`).
- **minúsculas/CamelCase**: locais dentro de funções.

Isso é importante porque atribuir a um nome que já existe no escopo global **altera o global** na NG. Evite nomes como `Texto`, `Lista` ou `Total` em funções se eles já forem globais.

### Palavras reservadas

Evite usar como identificador:

`Print`, `G`, `Y`, `Se`, `Senao`, `Enquanto`, `Função`, `Importar`, `como`, `true`, `false`, `null`, `Fim`, `Loop`, `in`.

`Fim` é reservado — use `FimTxt`, `FimLista`, etc.

---

## 4. Adicionando um comando

Exemplo: comando `.eco <texto>` no módulo de sistema.

### Passo 1 — Implementar

Em `src/modulos/sistema.ng`:

```ng
Função Cmd_Eco(Ctx) [
    Texto = Juntar_Trecho(Ctx.args, 0, 9999)
    Se Texto == "" [
        Responder(Ctx, "❌ Use: " + Ctx.prefixo + "eco <texto>")
    ] Senao [
        Responder(Ctx, "🔊 " + Texto)
    ]
    Y = true
]
```

### Passo 2 — Registrar

Em `src/nucleo/registro.ng`, dentro do JSON `REGISTRO`:

```json
{"nome":"eco","aliases":["repetir"],"modulo":"sistema","id":"eco"}
```

### Passo 3 — Rotear

No `Rotear_Sistema`:

```ng
Se Id == "eco" [
    Cmd_Eco(Ctx)
]
```

### Passo 4 — Montar e testar

```bash
bash montar.sh
bash testar.sh
```

E adicione um caso no `testar.sh`:

```bash
executar_teste "Comando Eco" ".eco olá mundo"
```

### Passo 5 — Documentar (opcional)

Adicione o comando em `docs/COMANDOS.md` e, se ele aparecer em menu, atualize `src/modulos/menus.ng`.

---

## 5. Contexto disponível

Todo comando recebe `Ctx`:

| Campo | Descrição |
|---|---|
| `Ctx.chat` | Conversa de origem |
| `Ctx.remetente` | JID do autor |
| `Ctx.nome` | Nome do autor |
| `Ctx.grupo` | `true` em grupos |
| `Ctx.admin` | Autor é admin do grupo |
| `Ctx.botAdmin` | Bot é admin do grupo |
| `Ctx.dono` | Autor é o dono |
| `Ctx.mencoes` | Lista de JIDs mencionados |
| `Ctx.texto` | Texto original |
| `Ctx.prefixo` | Prefixo ativo |
| `Ctx.comando` | Nome/alias usado |
| `Ctx.args` | Lista de argumentos |

Exemplo de resposta:

```ng
Responder(Ctx, "Olá, " + Ctx.nome + "!")
```

Botões:

```ng
Partes = Botao_Item("ASTRA_MENU_HOME", "🔙 Voltar", Ctx.prefixo + "menu")
Botoes = JSON.Parse("[" + Partes + "]")
Responder_Botoes(Ctx, "Escolha:", Botoes)
```

Ações de grupo:

```ng
Acao_Grupo(Ctx, "ban", Alvo, null)
```

> No modo nativo atual, o envio implementado é `texto` e `botoes`. Ações `grupo` e `baixar_midia` ainda dependem do conector Lua.

---

## 6. Módulos e permissões

Para criar uma categoria nova:

1. Crie `src/modulos/meumodulo.ng` com `Rotear_MeuModulo(Id, Ctx)`.
2. Adicione o arquivo em `montar.sh` antes de `principal.ng`.
3. Adicione a categoria em `CATEGORIAS` (`registro.ng`), se quiser que apareça no menu antigo.
4. Adicione o roteamento em `Rotear()` (`despachante.ng`):

```ng
Se Modulo == "meumodulo" [
    Rotear_MeuModulo(Id, Ctx)
]
```

Para módulos que podem ser desligados, inclua a chave em `Modulo_Ativo()` e `Alternar_Modulo()` (`configuracao.ng`).

---

## 7. Debug

### Ver a saída imediatamente

O bot já define `NG_OUTBUF_DISABLE=1` em `00_base.ng`. Sem isso, os `Print` ficam bufferizados e o terminal parece travado.

### Testar um comando isolado

Use o modo lote:

```bash
cat > dados/entrada.json <<'EOF'
[
  {
    "chat": "5511999999999@s.whatsapp.net",
    "id": "DEBUG",
    "remetente": "5511999999999@s.whatsapp.net",
    "nome": "Debug",
    "texto": ".eco teste",
    "grupo": false,
    "admin": true,
    "botAdmin": true,
    "mencionados": []
  }
]
EOF

ASTRA_MODO=lote bash ng.sh executar bot.ng
cat dados/saida.json
```

### Logs do WhatsApp

```bash
NG_WACORE_DEBUG=1 bash ng.sh executar bot.ng
```

### Erros de sintaxe

A engine aponta arquivo/linha/coluna. Como `bot.ng` é concatenado, a linha pode não corresponder ao arquivo original. Localize pelo trecho de código e corrija em `src/`.

---

## 8. Checklist antes de commitar

- [ ] `bash montar.sh` executado
- [ ] `bash testar.sh` passando
- [ ] Nenhum arquivo em `dados/` sensível staged
- [ ] `git status` revisado
- [ ] Documentação atualizada, se o comportamento mudou
- [ ] `bot.ng` regenerado incluído no commit (se versionado)
