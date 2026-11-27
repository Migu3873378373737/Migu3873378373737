# 📋 Catálogo de Comandos

O prefixo padrão é `.` e pode ser alterado com `.setprefix`. Por compatibilidade, o bot também aceita `!` e `/`.

Legenda de permissões:

| Símbolo | Significado |
|---|---|
| 👤 | Qualquer usuário |
| 👑 | Somente o dono (`CFG.dono`) |
| 🛡️ | Administrador do grupo ou dono |
| 🤖 | O bot precisa ser administrador do grupo |

---

## 🧭 Menus e navegação

| Comando | Aliases | Permissão | Descrição |
|---|---|---|---|
| `.menu` | `ajuda`, `help` | 👤 | Menu principal com botões |
| `.menu diversao` | `.menu fun`, `.menu brincadeiras` | 👤 | Submenu de diversão |
| `.menu admin` | — | 👤 | Submenu de administração |
| `.menu downloads` | `.menu download` | 👤 | Submenu de downloads |
| `.menu ia` | `.menu ai` | 👤 | Submenu de IA |
| `.menu config` | — | 👤 | Submenu de configuração |
| `.menu sistema` | — | 👤 | Submenu de sistema |
| `.voltar` | `back` | 👤 | Retorna ao menu principal |
| `.botoes` | `botao`, `button` | 👤 | Central de botões nativos |
| `.menu antigo` | `menuantigo`, `menu_antigo`, `helptext` | 👤 | Catálogo completo em texto |

---

## ⚙️ Configuração (somente dono)

| Comando | Permissão | Descrição |
|---|---|---|
| `.painel` (`settings`, `config`) | 👤 | Exibe nome, prefixo e status dos módulos |
| `.setname <nome>` | 👑 | Altera o nome do bot |
| `.setprefix <prefixo>` | 👑 | Altera o prefixo de comandos |
| `.toggle <fun\|admin\|downloader>` | 👑 | Liga/desliga um módulo funcional |

Módulos desligáveis: `fun`, `admin`, `downloader`. Os módulos `menus`, `config`, `ia` e `sistema` permanecem sempre ativos.

---

## 🎲 Diversão

| Comando | Aliases | Descrição |
|---|---|---|
| `.ship <nome1> e <nome2>` | `casal`, `shippar` | Compatibilidade do casal + lua de mel |
| `.nivel` | `xp`, `rank`, `patente`, `treinar` | Ficha de serviço com XP, nível e patente |
| `.treinar` | alias de `nivel` | Ganha XP (cooldown de 5 minutos) |
| `.casar <@user>` | — | Pedido de casamento |
| `.divorcio` | — | Assina o divórcio |
| `.beijar <@user>` | — | Envia beijo |
| `.abracar` | — | Envia abraço |
| `.tapa` | — | Aplica um tapão |
| `.gado` | — | Medidor de "gado" |
| `.gay` | — | Medidor arco-íris |
| `.lindo` | — | Medidor de beleza |
| `.feio` | — | Medidor de feiura |
| `.rico` | — | Chance de enriquecer |
| `.dado` | — | Rola um dado de 1 a 6 |
| `.moeda` | — | Cara ou coroa |
| `.roleta` | — | Roleta russa |
| `.8ball <pergunta>` | — | Bola mágica |

### Brincadeiras extras (97)

Respondem com uma mensagem genérica de ação. Exemplos:

`fofoca`, `segredo`, `cantada`, `piada`, `charada`, `conselho`, `elogio`, `xingamento`, `signo`, `futuro`, `sorte`, `azar`, `meme`, `frase`, `desafio`, `verdade`, `consequencia`, `doxx`, `hackear`, `curar`, `abencoar`, `amaldiçoar`, `roubar`, `prender`, `soltar`, `beber`, `fumar`, `dancar`, `cantar`, `chorar`, `rir`, `dormir`, `acordar`, `sonhar`, `viajar`, `trabalhar`, `estudar`, `fugir`, `esconder`, `lutar`, `aplaudir`, `vaiar`, `duelo`, `batalha`, `apostar`, `mega-sena`, `loteria`, `pescar`, `cacar`, `cozinhar`, `comer`, `fome`, `sede`, `medo`, `coragem`, `paz`, `guerra`, `festa`, `balada`, `churrasco`, `pizza`, `hamburguer`, `cafe`, `cerveja`, `agua`, `doce`, `treino`, `academia`, `corrida`, `maratona`, `banho`, `cheiroso`, `fedido`, `fantasma`, `alien`, `zumbi`, `vampiro`, `lobisomem`, `mago`, `guerreiro`, `ninja`, `pirata`, `robo`, `heroi`, `vilao`, `clonado`, `ilusao`, `hipnose`, `teletransporte`, `voar`, `invisivel`, `superforca`, `velocidade`, `congelar`, `queimar`, `explodir`, `reviver`.

---

## 🛡️ Administração de grupos

| Comando | Aliases | Permissão | Descrição |
|---|---|---|---|
| `.ban <@user>` | `banir` | 🛡️🤖 | Bane um membro |
| `.kick <@user>` | `expulsar` | 🛡️🤖 | Remove um membro |
| `.promover <@user>` | `promote` | 🛡️🤖 | Promove a administrador |
| `.rebaixar <@user>` | `demote` | 🛡️🤖 | Remove de administrador |
| `.fechar` | `close` | 🛡️🤖 | Fecha o grupo (só admins falam) |
| `.abrir` | `open` | 🛡️🤖 | Abre o grupo |
| `.trancar` | — | 🛡️🤖 | Tranca as configurações do grupo |
| `.destrancar` | — | 🛡️🤖 | Destranca as configurações |
| `.setnome <nome>` | — | 🛡️🤖 | Altera o nome do grupo |
| `.setdesc <desc>` | — | 🛡️🤖 | Altera a descrição |
| `.linkgrupo` | `link` | 🛡️🤖 | Obtém o link de convite |
| `.revogarlink` | `resetlink` | 🛡️🤖 | Revoga o link de convite |
| `.tagall [msg]` | `marcartodos`, `todos` | 🛡️ | Marca todos |
| `.admins` | `marcaradmins` | 🛡️ | Marca os administradores |
| `.hidetag <msg>` | — | 🛡️ | Marca todos com mensagem |
| `.delete` | `del`, `apagar` | 🛡️ | Apagar mensagem (ainda não ligado ao ID citado) |
| `.limpar` | `clear` | 🛡️ | Envia várias quebras de linha |
| `.infogrupo` | — | 🛡️ | Dados do grupo pelo conector |

### Extras de administração (36)

Registrados, porém ainda não ligados ao conector nesta versão. Respondem informando que não estão disponíveis:

`mute`, `unmute`, `warn`, `unwarn`, `warnlist`, `resetwarns`, `slowmode`, `antitoxic`, `antilink`, `antifake`, `antispam`, `autoreply`, `bemvindo`, `adeus`, `setwelcome`, `setleave`, `filter`, `unfilter`, `blacklist`, `whitelist`, `autosticker`, `blockcmd`, `unblockcmd`, `silenciar`, `dessilenciar`, `banfake`, `kickghosts`, `ghostlist`, `sorteio`, `resetrank`, `topativos`, `lockaudio`, `lockvideo`, `lockphoto`, `locksticker`, `locklinks`.

---

## 📥 Downloads

| Comando | Aliases | Descrição |
|---|---|---|
| `.tiktok <link>` | `tt`, `tiktokdl` | Vídeo do TikTok |
| `.youtube <link>` | `yt`, `ytmp4` | Vídeo/música do YouTube |
| `.instagram <link>` | `ig`, `reels` | Reels/post do Instagram |
| `.twitter <link>` | `x`, `ttvideo` | Mídia do X/Twitter |
| `.facebook <link>` | `fb`, `fbvideo` | Vídeo do Facebook |

Os links são validados e o pedido é enfileirado como `baixar_midia` para o conector. O download em si não é feito pela NG.

---

## 🧠 Inteligência Artificial

| Comando | Aliases | Descrição |
|---|---|---|
| `.ia <pergunta>` | `gpt`, `gemini`, `ai`, `bot` | Consulta a IA configurada |

Configuração:

```bash
export ASTRA_IA_URL="https://sua-api.example/ia"
```

O bot envia `GET {ASTRA_IA_URL}?texto=<pergunta>` e espera texto puro na resposta. Sem a variável ou em caso de falha, usa respostas locais de contingência.

---

## 🖥️ Sistema e diagnóstico

| Comando | Aliases | Descrição |
|---|---|---|
| `.ping` | `p`, `status`, `deviceinfo`, `sysinfo`, `hardware`, `specs` | Relatório completo do dispositivo |
| `.info` | `device`, `cpu`, `sistema`, `servidor` | Mesmo relatório do `.ping` |

O relatório inclui:

- Latência ICMP e tempo de coleta
- Modelo, sistema, arquitetura, kernel, host e IP local
- CPU: modelo, núcleos, frequência atual/máxima e carga média
- GPU: modelo, API e chipset
- RAM total/em uso/livre, swap e memória do processo
- Armazenamento usado/total
- Uptime do sistema e do processo do bot
- Temperatura máxima
- Bateria (nível, estado, saúde e fonte)
- Engine, diretório e horário do servidor

Funciona em Android/Termux e Linux, com fallbacks quando um dado não está disponível.

---

## 🔘 Botões nativos

Os botões não são comandos digitáveis; são atalhos com IDs internos:

| ID | Comando equivalente |
|---|---|
| `ASTRA_MENU_HOME` | `.menu` |
| `ASTRA_MENU_FUN` | `.menu diversao` |
| `ASTRA_MENU_ADMIN` | `.menu admin` |
| `ASTRA_MENU_DOWNLOADS` | `.menu downloads` |
| `ASTRA_MENU_CONFIG` | `.menu config` |
| `ASTRA_MENU_IA` | `.menu ia` |
| `ASTRA_MENU_SISTEMA` | `.menu sistema` |
| `ASTRA_MENU_LEGACY` | `.menu antigo` |
| `🔙 Voltar` | `.menu` |

---

## ➕ Adicionando comandos

Veja o passo a passo em [DESENVOLVIMENTO.md](DESENVOLVIMENTO.md). Em resumo:

1. Implemente `Cmd_SeuComando(Ctx)` em `src/modulos/`.
2. Adicione a entrada em `REGISTRO` (`src/nucleo/registro.ng`).
3. Ligue o ID no `Rotear_*` do módulo.
4. Rode `bash montar.sh` e `bash testar.sh`.
