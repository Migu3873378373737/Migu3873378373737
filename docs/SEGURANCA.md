# 🔐 Segurança

Este documento descreve os limites de segurança e as práticas que devem ser respeitadas no AstraBot NG.

---

## 1. Dados sensíveis — NUNCA versionar

Estes arquivos estão no `.gitignore` e não devem aparecer no repositório:

```text
dados/whatsapp_sessao/   # credenciais, signal.bin, sender.bin (sessão WhatsApp)
dados/config.json         # configuração com número do dono
dados/xp_db.json          # banco de XP
dados/entrada.json        # fila de mensagens em modo lote
dados/saida.json          # fila de ações em modo lote
dados/status.json         # status da conexão
dados/qr.txt              # texto do QR
dados/conector.log
dados/*.log, *.pid
qr.png, qr.svg            # QR gerado
```

### O que expõe a sessão do WhatsApp

`dados/whatsapp_sessao/` contém os artefatos criptográficos do pareamento. Se vazar:

- A conta pode ser usada pelo bot (e por quem tiver os arquivos).
- O número real pode ser bloqueado pelo WhatsApp.
- A contas sem acesso não consegue fazer nada, mas o risco é real.

### Boas práticas

- Configure um **número dedicado** ao bot.
- Não rode no mesmo aparelho pessoal que gerencia o projeto, se possível.
- Revogue o bot do WhatsApp se houver suspeita de roubo/abuso.
- Remova a sessão ao trocar de número ou ao resetar o pareamento:

```bash
rm -rf dados/whatsapp_sessao
bash iniciar.sh --forcar-qr
```

---

## 2. Segredos em código

- Não coloque tokens, senhas, `ASTRA_IA_URL` com credenciais reais ou chaves em arquivos versionados.
- Endpoints de IA, se usados em público, devem ser descritores ou com tokens seguros.

---

## 3. Escopo de confiança

O bot **não** deve ter acesso irrestrito:

- O despachante responde apenas com prefixo reconhecido.
- A autorização se baseia em `admin`, `botAdmin` e `dono`.
- Os módulos verificam permissões antes de executar ações.

Porém, qualquer usuário que conhecer o prefixo pode:

- Usar jogos/brincadeiras (inofensivo).
- Em grupos com bot admin, usar moderação.
- Dependendo da permissão concedida ao autor, ter poder de administração.

Portanto:

- Não anuncie comandos sensíveis no grupo aberto.
- Restrinja `dono` ao seu número real.
- Revisar permissões em `src/modulos/admin.ng`.

---

## 4. Criptografia

A camada de protocolo (`@wacore`) usa:

- WebSocket/TLS.
- Noise XX + AES-GCM para transporte.
- Signal X3DH + double ratchet para mensagens E2E.

Os dados binários do protocolo trafegam como hex texto dentro da NG (não há transmissão binária na interop).

---

## 5. Políticas externas

- WhatsApp ToS: usar número dedicado, sem spam automatizado agressivo.
- Facebook/Meta: se usar WhatsApp Business via webhook, respeitar rate limits e políticas oficiais.

---

## 6. Checklist para o colaborador

- [ ] Não versionar `dados/`.
- [ ] Não versionar segredos em `*.ng`, `*.json`, scripts.
- [ ] `.env.example` com variáveis documentadas; `.env` ignorado.
- [ ] Ao adicionar arquivo novo, manter no `.gitignore` se contiver segredos.
- [ ] Validar que `git status` não mostra arquivos sensíveis antes do commit.

---

## 7. Avisos conhecidos

- A sessão é a fonte principal de autenticação do bot; perda = reset completo do pareamento.
- O modo nativo ainda não implementa `grupo` action completo; restringir comandos até a conclusão.
- Não use o bot para atividades antiéticas (spam, phishing, etc.).

---

## 8. Cobertura de vulnerabilidades

Em caso de descoberta de vulnerabilidade:

1. Não abrir publicamente um exploit.
2. Reportar o mais breve possível.
3. Remover segredos/segunda sessão.
4. Publicar advisory depois de mitigação.
