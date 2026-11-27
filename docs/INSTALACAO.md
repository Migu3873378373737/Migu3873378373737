# 🚀 Instalação e Execução

Guia para colocar o AstraBot NG em funcionamento no Android/Termux ou Linux.

---

## 1. Requisitos

### Obrigatórios

| Dependência | Para quê |
|---|---|
| `git` | Clonar/versionar o projeto |
| `clang` + `make` | Compilar a engine NG em C11 |
| `openssl` | TLS/WSS, criptografia do `@wacore` |
| `zlib` | Compressão no protocolo (`@zap`) |

### Recomendados

| Dependência | Para quê |
|---|---|
| `libcurl` | Cliente HTTP(S) nativo (`@http`) |
| `sqlite` | Módulo `@sqlite` (não usado pelo bot, mas pela engine) |
| `libsodium` | XEdDSA/Curve25519 no pareamento Signal |
| `lua5.4` | Camada de compatibilidade embutida (opcional) |
| `termux-api` | Bateria no `.ping` (Android) |
| `coreutils` | `timeout`, `nproc`, `uptime -p` |

### Instalação no Termux

```bash
pkg update
pkg install git clang make openssl libcurl sqlite zlib libsodium termux-api coreutils
```

> O pacote `libsodium` é opcional, mas recomendado para o pareamento Signal.

### Instalação no Debian/Ubuntu

```bash
sudo apt update
sudo apt install git build-essential libssl-dev zlib1g-dev libcurl4-openssl-dev \
                 libsqlite3-dev libsodium-dev lua5.4
```

---

## 2. Obter o projeto

```bash
git clone <URL-DO-SEU-REPOSITORIO> bot-ng
cd bot-ng
```

Se você já tem a pasta local:

```bash
cd /storage/emulated/0/bot-ng
```

---

## 3. Compilar a engine

```bash
bash compilar-ng.sh
```

O script:

1. Instala dependências via `pkg` (ignora falhas).
2. Roda `make clean`.
3. Compila com `clang -Os -flto`.
4. Instala o binário em `$PREFIX/bin/ng`.

Compilação manual:

```bash
cd ng-engine
make clean
make -j"$(nproc 2>/dev/null || echo 2)"
install -m 755 bin/ng "$PREFIX/bin/ng"
```

Verifique:

```bash
ng versao
```

### Sobre o `/storage` no Android

O Android normalmente monta `/storage` com `noexec`. O script `ng.sh` detecta isso e copia o binário para `$PREFIX/tmp/ng-run` antes de executar. Sempre use `bash ng.sh ...` no Termux se o binário estiver em `/storage`.

---

## 4. Configurar o bot (opcional)

O bot cria `dados/config.json` automaticamente na primeira execução. Para começar com um modelo:

```bash
mkdir -p dados
cp dados/config.exemplo.json dados/config.json
```

Edite:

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

> `dono` deve ser o número completo (DDI + DDD + número), sem `+`, espaços ou `@s.whatsapp.net`. Apenas o dono pode usar `setname`, `setprefix` e `toggle`.

---

## 5. Iniciar o bot

```bash
bash iniciar.sh
```

Saída esperada:

```text
==========================================================
🌌 ASTRABOT NG - WHATSAPP BOT
Linguagem: NG Language (C11 Native Runtime)
Protocolo: WhatsApp Web Nativo (@wacore)
==========================================================
[WhatsApp] Iniciando runtime nativo (@wacore, C/OpenSSL)...
```

### Pareamento por QR Code

1. O QR aparece no terminal.
2. Também é salvo em `qr.png` e `qr.svg`.
3. No celular: **WhatsApp → Configurações → Aparelhos conectados → Conectar um aparelho**.
4. Aponte a câmera.

O QR é renovado automaticamente a cada ~20 s. Se expirar, aguarde o próximo.

### Forçar novo pareamento

Use quando trocar de número ou quiser invalidar a sessão salva:

```bash
bash iniciar.sh --forcar-qr
```

Equivalente:

```bash
ASTRA_QR_FORCAR=1 bash ng.sh executar bot.ng
```

### Parar

`Ctrl+C` no terminal.

---

## 6. Modo lote (sem WhatsApp)

Útil para testar comandos e integrar com outros processos:

```bash
bash iniciar.sh --lote
```

Ou:

```bash
ASTRA_MODO=lote bash ng.sh executar bot.ng
```

Entrada (`dados/entrada.json`):

```json
[
  {
    "chat": "5511999999999@s.whatsapp.net",
    "id": "TESTE1",
    "remetente": "5511999999999@s.whatsapp.net",
    "nome": "Tester",
    "texto": ".ping",
    "grupo": false,
    "admin": true,
    "botAdmin": true,
    "mencionados": []
  }
]
```

Saída (`dados/saida.json`):

```json
[
  {
    "tipo": "texto",
    "chat": "5511999999999@s.whatsapp.net",
    "texto": "🏓 Pong! ..."
  }
]
```

O arquivo de entrada é apagado após a leitura. O `saida.json` é sobrescrito a cada execução.

---

## 7. Testes automatizados

```bash
bash testar.sh
```

O script cobre menus, botões, diversão, sistema, painel e IA. Ele usa o modo lote, portanto **não envia mensagens reais** nem precisa de conexão com o WhatsApp.

Saída esperada:

```text
✅ OK
...
🎉 TODOS OS TESTES PASSARAM COM SUCESSO!
```

---

## 8. Modo Lua legado (opcional)

O modo nativo `@wacore` é o padrão. O conector Lua/luvit ainda existe para compatibilidade:

```bash
ASTRA_MODO=lua bash ng.sh executar bot.ng
```

Requer `luvit` no `PATH` e os arquivos em `NG-modulos/whatsapp/`. Se o `luvit` não existir, o bot avisa e continua apenas com a ponte de arquivos (`entrada.json`/`saida.json`).

> O modo Lua é legado e não é necessário para o funcionamento normal.

---

## 9. Variáveis de ambiente

| Variável | Valores | Efeito |
|---|---|---|
| `ASTRA_MODO` | vazio, `lote`, `lua` | Seleciona o modo de execução |
| `ASTRA_QR_FORCAR` | `1` | Força novo QR, ignorando a sessão |
| `ASTRA_IA_URL` | URL | Endpoint de IA (`GET ?texto=...`) |
| `NG_OUTBUF_DISABLE` | `1` | Já definido no bot; saída imediata no terminal |
| `NG_WACORE_DEBUG` | `1` | Logs detalhados do protocolo (diagnóstico) |
| `NG_JIT_DISABLE` | `1` | Já definido no `ng.sh`; evita JIT no Android |

---

## 10. Atualizar o projeto

```bash
cd bot-ng
git pull
bash compilar-ng.sh   # apenas se a engine mudou
bash montar.sh        # apenas se src/ mudou
bash testar.sh
bash iniciar.sh
```

> `bot.ng` é gerado. Se você editou `src/`, rode `bash montar.sh` antes de iniciar.

---

## 11. Solução de problemas

### `ng: command not found`

A engine não foi compilada/instalada:

```bash
bash compilar-ng.sh
```

Ou use diretamente:

```bash
bash ng.sh executar bot.ng
```

### `Permission denied` ao executar o binário

O `/storage` está com `noexec`. Use `bash ng.sh`, que copia o binário para `$PREFIX/tmp`.

### QR não aparece / conexão não avança

- Confira se há internet.
- Tente `bash iniciar.sh --forcar-qr`.
- Apague a sessão antiga (isto desloga o bot):

```bash
rm -rf dados/whatsapp_sessao
bash iniciar.sh --forcar-qr
```

- Rode com logs:

```bash
NG_WACORE_DEBUG=1 bash ng.sh executar bot.ng
```

### `luvit` não encontrado (modo Lua)

Instale o `luvit` ou use o modo nativo (padrão). O bot continua funcionando via modo lote mesmo sem ele.

### `.ping` mostra `N/D` em algum campo

Alguns dados são restritos pelo Android (por exemplo `/proc/uptime` e `/proc/stat` em versões recentes). O comando usa alternativas (`uptime`, `top`, `termux-api`) e mostra `N/D` apenas quando realmente não há fonte disponível.

### Bateria não aparece

No Android, instale o app **Termux:API** e o pacote `termux-api`:

```bash
pkg install termux-api
```

No Linux, o fallback lê `/sys/class/power_supply/BAT0/`.

### `[NG-101] Token Invalido` ao executar

Há um erro de sintaxe em `bot.ng`. Edite apenas `src/`, rode `bash montar.sh` e verifique a linha indicada. Palavras reservadas comuns: `Fim`, `Se`, `Senao`, `Enquanto`, `Função`, `Loop`.

### Sessão comprometida

Se `dados/whatsapp_sessao/` vazar, qualquer pessoa pode assumir a sessão. Remova a pasta, gere um novo QR e revise o `.gitignore` antes de publicar qualquer coisa.

---

## 12. Checklist de primeira execução

- [ ] Dependências instaladas
- [ ] `bash compilar-ng.sh` concluído
- [ ] `ng versao` responde
- [ ] `dados/config.json` com o número do dono correto
- [ ] `bash testar.sh` passando
- [ ] `bash iniciar.sh` exibindo QR
- [ ] WhatsApp pareado
- [ ] `.menu` respondendo no chat
- [ ] `dados/` fora do Git
