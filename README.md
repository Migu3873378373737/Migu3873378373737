# 🌌 AstraBot NG

Bot completo de WhatsApp escrito **100% na linguagem NG**, com runtime nativo em **C11**, conexão direta ao WhatsApp Web via WebSocket/TLS, criptografia de ponta a ponta e um motor de comandos modular.

Sem Node.js, sem Baileys, sem API Business: o protocolo do WhatsApp roda dentro do binário `ng` através do módulo nativo `@wacore`.

---

## ✨ Destaques

- **Runtime nativo:** engine NG em C11 (`ng-engine/`) compilada localmente.
- **WhatsApp Web nativo:** WebSocket + Noise XX + Signal (X3DH/double ratchet) + AES-GCM em `@wacore`.
- **Arquitetura modular:** núcleo (despacho, contexto, config) separado dos módulos de comando.
- **Menus e botões nativos:** navegação por texto e por botões interativos do WhatsApp.
- **100+ comandos:** diversão, administração de grupos, downloads, IA e diagnóstico do dispositivo.
- **Persistência simples:** arquivos JSON em `dados/` (configuração, XP e sessão).
- **Modo lote/teste:** processa `dados/entrada.json` e gera `dados/saida.json`, sem conectar ao WhatsApp.
- **Diagnóstico real do hardware:** `.ping` mostra CPU, GPU, RAM, disco, uptime, temperatura e bateria.

---

## 🧭 Arquitetura em 30 segundos

```mermaid
flowchart LR
    WA[WhatsApp Web] <-->|WebSocket/TLS + Noise + Signal| WC["@wacore (C11)"]
    WC -->|"Wacore.Mensagens()"| NAT["src/nativo.ng"]
    NAT --> DISP["Despachante"]
    DISP --> REG["Registro de comandos"]
    REG --> MOD["Módulos (menus, admin, fun, ia...)"]
    MOD --> OUT["Fila de saída"]
    OUT -->|"Wacore.Enviar / EnviarBotoes"| WC
    MOD <--> DATA[("dados/*.json")]
```

O bot é um único processo:

1. O loop principal (`src/principal.ng`) chama `Nativo_Atualizar()`.
2. O `@wacore` atualiza a rede, retorna mensagens e o estado da conexão.
3. Cada mensagem é convertida em contexto e enviada ao **despachante**.
4. O despachante identifica prefixo → comando → módulo → `Cmd_*`.
5. O comando grava uma ou mais ações na **fila de saída**.
6. A fila é entregue ao `@wacore`, que envia texto ou botões ao WhatsApp.

> Documentação detalhada: **[docs/ARQUITETURA.md](docs/ARQUITETURA.md)**

---

## 🚀 Início rápido (Termux / Linux)

### Dependências

```bash
pkg install clang make openssl libcurl sqlite zlib git
# opcionais: libsodium (assinatura XEdDSA), lua5.4 (camadas legadas)
```

### Compilar a engine

```bash
bash compilar-ng.sh
```

### Iniciar o bot

```bash
bash iniciar.sh
```

O QR Code aparece no terminal e também é salvo em `qr.png` / `qr.svg`.
No WhatsApp: **Aparelhos conectados → Conectar um aparelho**.

Para forçar um novo pareamento:

```bash
bash iniciar.sh --forcar-qr
```

### Modo lote (sem WhatsApp)

```bash
bash iniciar.sh --lote      # lê dados/entrada.json e grava dados/saida.json
bash testar.sh              # bateria de testes automatizados
```

Passo a passo completo: **[docs/INSTALACAO.md](docs/INSTALACAO.md)**

---

## 📋 Comandos principais

| Comando | O que faz |
|---|---|
| `.menu` | Central de navegação com botões nativos |
| `.menu diversao` | Jogos, ship, RPG, XP e brincadeiras |
| `.menu admin` | Moderação de grupos |
| `.menu downloads` | TikTok, YouTube, Instagram, X e Facebook |
| `.menu ia` | Chatbot com IA |
| `.menu config` | Painel, nome, prefixo e módulos |
| `.menu sistema` | Diagnóstico da engine e do dispositivo |
| `.ping` / `.info` | Relatório completo de CPU, GPU, RAM, disco, uptime, temperatura e bateria |
| `.painel` | Status e configurações atuais |
| `.setname`, `.setprefix`, `.toggle` | Personalização (somente dono) |

Catálogo completo: **[docs/COMANDOS.md](docs/COMANDOS.md)**

---

## 📁 Estrutura do repositório

```text
bot-ng/
├── bot.ng                  # Monólito gerado por montar.sh (executável pelo ng)
├── src/                    # Código-fonte NG modular (fonte da verdade)
│   ├── 00_base.ng          # Imports nativos, constantes e estado global
│   ├── nucleo/             # Utilitários, config, transporte, contexto, despacho
│   ├── modulos/            # menus, painel, diversao, admin, download, ia, sistema
│   ├── nativo.ng           # Ponte com o @wacore (WhatsApp Web nativo)
│   ├── native_whatsapp.ng  # Webhook alternativo (WhatsApp Business/HTTP)
│   └── principal.ng        # Ponto de entrada e loops de execução
├── ng-engine/              # Engine NG em C11
│   ├── include/            # Headers da engine e módulos nativos
│   ├── src/                # Lexer, parser, interpretador, HTTP, WS, @wacore...
│   ├── libs/               # Módulos NG puros (fs, json, time, qr, etc.)
│   └── Makefile
├── dados/                  # Dados locais (sessão, XP, config) — ignorados pelo Git
├── docs/                   # Arquitetura, comandos, instalação e desenvolvimento
├── montar.sh               # Concatena src/ em bot.ng
├── compilar-ng.sh          # Compila e instala a engine
├── iniciar.sh              # Inicializa o bot
├── ng.sh                   # Wrapper de execução (contorna noexec no Android)
└── testar.sh               # Testes automatizados em modo lote
```

---

## 🔄 Fluxo de desenvolvimento

```text
editar src/**.ng  →  bash montar.sh  →  bash testar.sh  →  bash iniciar.sh
                         │
                         └─ gera bot.ng concatenando os módulos na ordem fixa
```

Nunca edite `bot.ng` diretamente: ele é regenerado. A fonte da verdade é `src/`.

Guia para criar novos comandos: **[docs/DESENVOLVIMENTO.md](docs/DESENVOLVIMENTO.md)**

---

## ⚙️ Configuração

`dados/config.json` (criado automaticamente):

```json
{
  "nome": "AstraBot",
  "prefixo": ".",
  "dono": "5511999999999",
  "funcionalidades": {
    "fun": true,
    "admin": true,
    "downloader": true,
    "ia": true,
    "sistema": true
  }
}
```

Variáveis de ambiente:

| Variável | Efeito |
|---|---|
| `ASTRA_MODO=lote` | Processa a fila `dados/entrada.json` e encerra |
| `ASTRA_MODO=lua` | Usa o conector legado em Lua/luvit |
| `ASTRA_QR_FORCAR=1` | Ignora a sessão salva e gera novo QR |
| `ASTRA_IA_URL` | Endpoint externo de IA (`GET ?texto=...`) |

---

## 🔐 Segurança

**Nunca comite** `dados/whatsapp_sessao/`, `dados/config.json`, `qr.png`, `qr.svg` ou logs. Esses arquivos dão acesso à sua conta do WhatsApp e já estão no `.gitignore`.

Use um número dedicado para o bot e leia **[docs/SEGURANCA.md](docs/SEGURANCA.md)** antes de publicar o repositório.

---

## 🧪 Testes

```bash
bash testar.sh
```

O script injeta mensagens em `dados/entrada.json`, executa em `ASTRA_MODO=lote` e valida se `dados/saida.json` recebeu respostas.

---

## 📚 Documentação

| Documento | Conteúdo |
|---|---|
| [docs/ARQUITETURA.md](docs/ARQUITETURA.md) | Camadas, fluxo de mensagens, despacho, fila, @wacore, persistência |
| [docs/COMANDOS.md](docs/COMANDOS.md) | Catálogo de comandos, aliases e permissões |
| [docs/INSTALACAO.md](docs/INSTALACAO.md) | Dependências, build, execução, QR e solução de problemas |
| [docs/DESENVOLVIMENTO.md](docs/DESENVOLVIMENTO.md) | Guia da linguagem NG, convenções e como adicionar comandos |
| [docs/SEGURANCA.md](docs/SEGURANCA.md) | Sessão, segredos, escopo de confiança e boas práticas |
| [CONTRIBUTING.md](CONTRIBUTING.md) | Fluxo de contribuição e padrões de código |

---

## ⚠️ Aviso

Este projeto usa o protocolo não oficial do WhatsApp Web. Automatizar contas pode violar os Termos de Serviço do WhatsApp e resultar em bloqueio. Use por sua conta e risco, preferencialmente com um número dedicado e sem spam.

---

Feito com **NG Language** + **C11** + 🩵.
# Migu3873378373737
