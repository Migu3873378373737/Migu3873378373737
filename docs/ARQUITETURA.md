# 🏗️ Arquitetura do AstraBot NG

Este documento explica como o bot funciona por dentro: camadas, fluxo de mensagens, registro de comandos, fila de saída, integração com o WhatsApp e persistência.

---

## 1. Visão geral

O AstraBot NG é um **processo único** que executa um script NG (`bot.ng`) interpretado pela engine `ng`, escrita em C11. O script contém todo o bot: núcleo, menus e módulos de comando.

Existem três camadas principais:

```mermaid
flowchart TB
    subgraph APP["Aplicação (NG)"]
        A1["src/principal.ng\nloop principal"]
        A2["src/nucleo/*\ndespacho, contexto, config"]
        A3["src/modulos/*\ncomandos"]
    end

    subgraph RT["Runtime nativo (C11)"]
        B1["engine NG\nlexer, parser, interprete"]
        B2["@wacore\nWhatsApp Web"]
        B3["@ws / @zap\nWebSocket + Noise"]
        B4["libs nativas\nfs, json, http, qr..."]
    end

    subgraph DATA["Estado local"]
        C1[("dados/config.json")]
        C2[("dados/xp_db.json")]
        C3[("dados/whatsapp_sessao/*")]
        C4[("dados/entrada.json\ndados/saida.json")]
    end

    A1 --> B1
    A2 --> B1
    A3 --> B1
    B1 --> B2
    B2 --> B3
    B1 --> B4
    A2 <--> C1
    A3 <--> C2
    B2 <--> C3
    A1 <--> C4
```

| Camada | Responsabilidade |
|---|---|
| **Engine NG** (`ng-engine/`) | Interpreta a linguagem, expõe módulos nativos (`@fs`, `@json`, `@http`, `@wacore`...) |
| **Núcleo do bot** (`src/nucleo/`) | Transporte, contexto, configuração, utilitários, registro e despacho |
| **Módulos** (`src/modulos/`) | Implementação dos comandos por categoria |
| **Dados** (`dados/`) | Sessão do WhatsApp, configuração, XP e filas do modo lote |

---

## 2. Ponto de entrada e modos de execução

O arquivo `src/principal.ng` inicializa a pasta `dados/`, carrega a configuração e escolhe o modo:

```mermaid
flowchart TD
    START["principal.ng"] --> CFG["Config_Carregar()\ncria config/xp se faltar"]
    CFG --> MODE{"ASTRA_MODO?"}
    MODE -->|"lote"| LOTE["Processar_Lote()\nlê entrada.json\nescreve saida.json"]
    MODE -->|"lua"| LUA["Conexao_Iniciar()\nloop com conector luvit"]
    MODE -->|"vazio / outro"| NAT["Nativo_Iniciar()\nloop @wacore"]
    NAT --> NLOOP["Enquanto 1:\nNativo_Atualizar()\nsleep 50ms"]
    LUA --> LLOOP["Enquanto 1:\nConexao_Atualizar()\nProcessar_Lote()\nsleep 500ms"]
```

### Modo nativo (padrão)

- `Nativo_Iniciar()` cria `dados/whatsapp_sessao/` e chama `Wacore.Iniciar(dir, forcar)`.
- O loop chama `Nativo_Atualizar()` a cada 50 ms.
- Esse método:
  1. Consulta `Wacore.Estado()` e imprime mudanças de estado.
  2. Consulta `Wacore.Erro()` e conta falhas.
  3. Se ainda não pareado, obtém `Wacore.QR()`, renderiza no terminal e salva PNG/SVG.
  4. Chama `Wacore.Atualizar(250)` para processar rede, handshake, mensagens e fila de envio.
  5. Obtém `Wacore.Mensagens()`, converte cada item com `Nativo_Mensagem()` e chama `Despachar()`.
  6. Executa `Nativo_Enviar_Fila()` para entregar as respostas.

### Modo lote

Usado por `testar.sh` e integrações externas:

1. `Ler_Entrada()` lê e apaga `dados/entrada.json`.
2. Cada mensagem passa pelo mesmo `Despachar()` do modo nativo.
3. As ações geradas são gravadas em `dados/saida.json`.
4. O processo termina. Não há conexão com o WhatsApp.

Formato da entrada:

```json
[
  {
    "chat": "5511999999999@s.whatsapp.net",
    "id": "ABC123",
    "remetente": "5511999999999@s.whatsapp.net",
    "nome": "Fulano",
    "texto": ".ping",
    "grupo": false,
    "admin": true,
    "botAdmin": true,
    "mencionados": []
  }
]
```

### Modo Lua (legado)

Define `ASTRA_MODO=lua`. Usa `src/nucleo/conexao.ng`, que inicia `luvit NG-modulos/whatsapp/conector.lua` e lê `dados/status.json`, `dados/qr.txt` e `dados/conector.log`. O conector traduz o protocolo e usa os mesmos arquivos `entrada.json`/`saida.json`. O modo nativo não depende mais dele.

### WhatsApp Business (alternativo)

`src/native_whatsapp.ng` implementa um webhook HTTP (`/webhook`) usando `@http` e a Graph API. Ele **não é inicializado** pelo `principal.ng` na configuração atual; é uma base para quem quiser operar via API oficial.

---

## 3. Fluxo de uma mensagem

```mermaid
sequenceDiagram
    participant WA as WhatsApp Web
    participant WC as @wacore
    participant NA as nativo.ng
    participant DE as despachante.ng
    participant RE as registro.ng
    participant MD as módulo
    participant OU as fila de saída
    participant CFG as config.json

    WA->>WC: Evento de mensagem
    WC->>NA: Wacore.Mensagens()
    NA->>DE: Despachar(msg convertida)
    DE->>DE: Id_Para_Comando() ou Corpo_Comando()
    DE->>RE: Achar_Comando(nome)
    RE-->>DE: {nome, aliases, modulo, id}
    DE->>CFG: Modulo_Ativo(modulo)?
    CFG-->>DE: true/false
    DE->>MD: Rotear(modulo, id, Ctx)
    MD->>OU: Responder() / Responder_Botoes() / Acao_Grupo()
    NA->>WC: Nativo_Enviar_Fila()
    WC->>WA: Wacore.Enviar / EnviarBotoes
```

### 3.1 Conversão da mensagem

`Nativo_Mensagem()` transforma a tabela do `@wacore` no formato interno:

| Campo | Origem |
|---|---|
| `chat` | Conversa (individual ou grupo) |
| `id` | ID da mensagem |
| `remetente` | Autor real em grupos (`M.autor`), ou `M.de` |
| `nome` | Nome exibido |
| `texto` | Texto; se for clique de botão, usa `M.botao_id` |
| `grupo` | `M.grupo == true` |
| `admin` / `botAdmin` | Flags de permissão |
| `mencionados` | Lista de JIDs mencionados |

### 3.2 Contexto

`Criar_Contexto(Msg)` (`src/nucleo/contexto.ng`) cria o objeto `Ctx` com:

```json
{
  "chat": "...",
  "remetente": "...",
  "nome": "...",
  "grupo": true,
  "admin": false,
  "botAdmin": false,
  "dono": false,
  "mencoes": [],
  "texto": ".ban @fulano",
  "prefixo": ".",
  "comando": "ban",
  "args": ["@fulano"]
}
```

`Ctx.dono` é calculado comparando `remetente` com `CFG.dono`.

### 3.3 Detecção do comando

O despachante aceita:

1. **IDs de botões nativos** (`ASTRA_MENU_HOME`, `ASTRA_MENU_FUN`, etc.) via `Id_Para_Comando()`.
2. **Texto com prefixo configurado** (`CFG.prefixo`, normalmente `.`).
3. **Prefixos alternativos** `!` e `/` por compatibilidade.

Depois de remover o prefixo, a mensagem é dividida em palavras. O primeiro token é o nome do comando; o restante vira `Ctx.args`. O caso especial `menu antigo` é normalizado para uma única entrada.

### 3.4 Registro e roteamento

`REGISTRO` (`src/nucleo/registro.ng`) é um array JSON com:

```json
{ "nome": "ban", "aliases": ["banir"], "modulo": "admin", "id": "ban" }
```

- `nome`: comando digitado.
- `aliases`: nomes alternativos.
- `modulo`: categoria funcional. Apenas `fun`, `admin` e `downloader` podem ser desligadas por configuração.
- `id`: qual função interna executar.

`Achar_Comando()` procura primeiro pelos nomes e depois pelos aliases. Se encontrar, verifica `Modulo_Ativo()` e chama `Rotear()`, que encaminha para o roteador da categoria:

| Módulo | Roteador | Arquivo |
|---|---|---|
| `menus` | `Rotear_Menus` | `src/modulos/menus.ng` |
| `config` | `Rotear_Painel` | `src/modulos/painel.ng` |
| `fun` | `Rotear_Diversao` | `src/modulos/diversao.ng` |
| `admin` | `Rotear_Admin` | `src/modulos/admin.ng` |
| `downloader` | `Rotear_Download` | `src/modulos/download.ng` |
| `ia` | `Rotear_IA` | `src/modulos/ia.ng` |
| `sistema` | `Rotear_Sistema` | `src/modulos/sistema.ng` |

### 3.5 Execução e resposta

Os comandos não enviam nada diretamente ao WhatsApp. Eles **enfileiram ações**:

| Função | Ação gerada |
|---|---|
| `Responder(Ctx, texto)` | `{tipo:"texto", chat, texto}` |
| `Responder_Botoes(Ctx, texto, botoes)` | `{tipo:"botoes", chat, texto, botoes}` |
| `Acao_Grupo(Ctx, acao, alvo, valor)` | `{tipo:"grupo", chat, acao, alvo, valor}` |
| `Baixar_Midia(Ctx, plataforma, url)` | `{tipo:"baixar_midia", chat, plataforma, url}` |

A fila é mantida em duas globais:

- `SAIDA_TXT`: string com os objetos JSON separados por vírgula.
- `SAIDA_QTD`: contador de ações.

A NG não possui `push`, então `Adicionar_Saida()` concatena o JSON manualmente. No modo nativo, `Nativo_Enviar_Fila()`:

1. Reconstrói o array: `JSON.Parse("[" + SAIDA_TXT + "]")`.
2. Percorre as ações.
3. Envia `texto` com `Wacore.Enviar()` e `botoes` com `Wacore.EnviarBotoes()`.
4. Limpa a fila.

No modo lote, `Gravar_Saida()` escreve o array em `dados/saida.json`.

> Importante: hoje a fila nativa implementa `texto` e `botoes`. Ações `grupo` e `baixar_midia` são consumidas pelo conector Lua legado; no modo nativo elas ainda não são executadas.

---

## 4. Botões interativos

O WhatsApp permite enviar botões; o toque retorna um ID de texto em vez da mensagem digitada. O bot usa esse mecanismo para navegação:

1. `Botao_Item(id, titulo, comando)` cria a estrutura do botão.
2. O ID segue o padrão `ASTRA_MENU_*`.
3. Ao tocar, o `@wacore` entrega `botao_id`.
4. `Nativo_Mensagem()` substitui `texto` por esse ID.
5. `Id_Para_Comando()` converte o ID no comando equivalente (`.menu`, `.menu diversao`...).
6. O fluxo continua no mesmo despachante dos comandos digitados.

Não existe um sistema paralelo para botões: o clique vira comando e passa pelo mesmo registro/roteamento.

---

## 5. Integração com o WhatsApp (`@wacore`)

`@wacore` é um módulo nativo C11 registrado em `ng-engine/src/ng_wacore.c` e declarado em `ng-engine/include/ng_wacore.h`. Ele encapsula:

- WebSocket/TLS (`ng_ws.c`).
- Codec binário de nós do WhatsApp e Noise XX (`ng_zap.c`).
- Credenciais, pareamento por QR, Signal (X3DH + double ratchet), sessões, mensagens e botões (`ng_wacore.c`).
- Persistência binária em `dados/whatsapp_sessao/` (`creds.json`, `signal.bin`, `sender.bin`).

### API exposta à NG

| Função | Uso |
|---|---|
| `Wacore.Iniciar(dir, forcarNovo)` | Carrega/cria sessão; `true` força novo QR |
| `Wacore.Atualizar(ms)` | Processa rede, QR, mensagens e fila; avança o tempo |
| `Wacore.Mensagens()` | Lista de mensagens recebidas desde a última chamada |
| `Wacore.QR()` | `{disponivel, texto, indice, total, estado}` |
| `Wacore.Estado()` | Estado textual da conexão |
| `Wacore.Pronto()` | `true` se o pareamento terminou |
| `Wacore.Erro()` | Último erro, ou `null` |
| `Wacore.Me()` | `{jid, lid, pareado}` |
| `Wacore.Enviar(chat, texto)` | Envia texto |
| `Wacore.EnviarBotoes(chat, texto, botoes)` | Envia texto com botões |
| `Wacore.Fechar()` | Encerra a conexão |

### Estado e QR

- A sessão é salva em `dados/whatsapp_sessao/`.
- O QR é renovado automaticamente; `Nativo_QR()` só imprime quando o texto muda.
- `ASTRA_QR_FORCAR=1` ignora a sessão e gera um novo pareamento.

---

## 6. Persistência

| Arquivo | Conteúdo | Versionado? |
|---|---|---|
| `dados/config.json` | Nome, prefixo, dono e módulos ativos | Não |
| `dados/xp_db.json` | XP, nível e histórico de treinos | Não |
| `dados/whatsapp_sessao/` | Credenciais e chaves Signal | **Nunca** |
| `dados/entrada.json` | Fila de mensagens do modo lote | Não |
| `dados/saida.json` | Ações geradas no modo lote | Não |
| `dados/config.exemplo.json` | Modelo de configuração | Sim |

A leitura/escrita usa `@fs` e `@json`. Não há banco de dados no bot; o módulo `@sqlite` existe na engine, mas não é usado pela aplicação.

---

## 7. Sistema de permissões

As permissões são calculadas no contexto e verificadas nos módulos:

| Condição | Significado |
|---|---|
| `Ctx.grupo` | Mensagem veio de grupo |
| `Ctx.admin` | Autor é administrador do grupo |
| `Ctx.botAdmin` | O bot é administrador do grupo |
| `Ctx.dono` | Autor é o dono configurado em `CFG.dono` |

- Comandos de configuração (`setname`, `setprefix`, `toggle`) exigem `Ctx.dono`.
- Comandos de grupo exigem grupo + autor admin (ou dono).
- Comandos em `PRECISA_BOT_ADMIN` também exigem que o bot seja admin.
- Módulos desativados são bloqueados antes de chegar ao roteador.

---

## 8. Pipeline de build

```text
src/00_base.ng
src/nucleo/utilitarios.ng
src/nucleo/configuracao.ng
src/nucleo/transporte.ng
src/nucleo/conexao.ng
src/nativo.ng
src/native_whatsapp.ng
src/nucleo/registro.ng
src/nucleo/contexto.ng
src/nucleo/despachante.ng
src/modulos/menus.ng
src/modulos/painel.ng
src/modulos/diversao.ng
src/modulos/admin.ng
src/modulos/download.ng
src/modulos/ia.ng
src/modulos/sistema.ng
src/principal.ng
        │
        ▼
   bash montar.sh
        │
        ▼
      bot.ng  (monólito executável)
```

`montar.sh` apenas concatena os arquivos na ordem acima, com cabeçalhos `# ----- arquivo -----`. A ordem importa: funções são globais e o corpo executável de `principal.ng` deve ficar no final.

A engine é compilada separadamente:

```bash
cd ng-engine && make -j$(nproc)
```

O binário final `ng-engine/bin/ng` (ou `ng` no `PATH`) interpreta `bot.ng`:

```bash
ng executar bot.ng
```

---

## 9. Convenções e limitações da linguagem NG

A engine é minimalista. O código do bot segue convenções para lidar com isso:

| Restrição | Consequência no código |
|---|---|
| Não há `push`/append em listas | Listas JSON são reconstruídas concatenando strings |
| Não há funções de string prontas | `Tamanho_Texto`, `Subtexto`, `Dividir_Palavras` indexam bytes |
| `Fim` é palavra reservada | Variáveis usam `FimTxt`, nunca `Fim` |
| Não há `break` | Laços usam flags (`Procurando`, `Achou`) |
| Retorno é a variável global `Y` | Toda função termina com `Y = valor` |
| Atribuir a um global existente altera o global | Locais usam minúsculas/CamelCase; estado usa MAIÚSCULAS |
| Saída é bufferizada por padrão | `NG_OUTBUF_DISABLE=1` garante `Print` imediato |
| Sem formatação numérica nativa | Formatação é feita com `awk`/`printf` no shell (`sistema.ng`) |

Essas escolhas explicam por que o código parece verboso: a simplicidade da engine é compensada por utilitários explícitos.

---

## 10. Módulos em detalhe

### `menus.ng`

- Monta o menu principal e submenus (`diversao`, `admin`, `downloads`, `ia`, `config`, `sistema`).
- Gera botões nativos com IDs `ASTRA_MENU_*`.
- `menu antigo` percorre `REGISTRO` e imprime o catálogo em texto.

### `painel.ng`

- Exibe o status da configuração.
- `setname`, `setprefix` e `toggle` exigem o dono.
- Alterações são persistidas imediatamente em `config.json`.

### `diversao.ng`

- `ship`, medidores, jogos simples e mais de 90 brincadeiras genéricas.
- `nivel`/`treinar` mantém XP em `xp_db.json` com cooldown de 5 minutos e patentes por nível.

### `admin.ng`

- Valida grupo, autor admin/dono e bot admin.
- Converte comandos em ações `grupo` para o conector.
- Comandos ainda não suportados respondem explicitamente que não estão ligados, em vez de fingir sucesso.

### `download.ng`

- Valida o link e enfileira `baixar_midia` com a plataforma (TikTok, YouTube, Instagram, X, Facebook).

### `ia.ng`

- Usa `ASTRA_IA_URL` via `HTTP.Get`.
- Sem URL ou em caso de falha, responde com mensagens de contingência locais.

### `sistema.ng`

- `.ping` e `.info` compartilham o mesmo relatório.
- Coleta dados via `Process.Run` no Android/Termux e Linux:
  - CPU (`/proc/cpuinfo`, `cpufreq`), carga (`uptime`).
  - GPU (`/sys/class/kgsl`, `/sys/kernel/gpu`, `lspci`).
  - RAM (`/proc/meminfo`), disco (`df`), uptime (`uptime -p`).
  - Temperatura (`thermal_zone*/temp`).
  - Bateria (`termux-battery-status`, com fallback para `BAT0`).
  - Latência ICMP (`ping`) e tempo de coleta.

---

## 11. Testes

`testar.sh`:

1. Cria `dados/entrada.json` com uma mensagem simulada.
2. Executa `ASTRA_MODO=lote bash ng.sh executar bot.ng`.
3. Verifica se `dados/saida.json` contém ao menos uma resposta.

Cobre menus, botões, diversão, sistema, painel e IA. O modo lote usa exatamente o mesmo despachante do modo real, o que torna os testes representativos.

---

## 12. Limitações conhecidas e próximos passos

- Ações `grupo` e `baixar_midia` ainda dependem do conector Lua; o caminho nativo implementa texto e botões.
- `delete` não está ligado ao ID da mensagem citada.
- Comandos extras de administração existem no registro, mas respondem como "não ligados".
- O webhook de WhatsApp Business não é iniciado pelo `principal.ng`.
- Não há suporte nativo a mídia recebida (imagens/áudio) no fluxo de comandos.
- A sessão do WhatsApp é sensível: qualquer vazamento permite assumir a conta.

Para evoluir, os pontos mais naturais são: implementar ações de grupo no `@wacore`, adicionar mídia ao contexto e ligar o webhook Business como modo alternativo.
