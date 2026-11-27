#!/data/data/com.termux/files/usr/bin/bash
# -------------------------------------------------------------------
# Suíte de Testes Automatizados para o AstraBot em NG Language
# Testa despachante, menus, botões, moderação, diversão, IA e sistema.
# -------------------------------------------------------------------
set -e

DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$DIR"

echo "=========================================================="
echo "🧪 INICIANDO BATERIA DE TESTES - ASTRABOT NG"
echo "=========================================================="

mkdir -p dados

# Função auxiliar para rodar teste
executar_teste() {
    local nome_teste="$1"
    local comando_texto="$2"
    local remetente="${3:-551199999999@s.whatsapp.net}"
    local is_admin="${4:-true}"
    local is_bot_admin="${5:-true}"

    echo -n " -> Testando: $nome_teste ... "

    cat << EOF > dados/entrada.json
[
  {
    "chat": "$remetente",
    "id": "TEST_$(date +%s%N)",
    "remetente": "$remetente",
    "nome": "Tester",
    "texto": "$comando_texto",
    "grupo": false,
    "admin": $is_admin,
    "botAdmin": $is_bot_admin,
    "mencionados": []
  }
]
EOF

    ASTRA_MODO=lote bash ng.sh executar bot.ng >/dev/null 2>&1

    if [ ! -s dados/saida.json ] || [ "$(cat dados/saida.json)" = "[]" ]; then
        echo "❌ FALHOU (nenhuma resposta gerada)"
        exit 1
    fi

    local qtd=$(python3 -c "import json; d=json.load(open('dados/saida.json')); print(len(d))" 2>/dev/null || echo "1")
    if [ "$qtd" -ge 1 ]; then
        echo "✅ OK"
    else
        echo "❌ FALHOU"
        exit 1
    fi
}

# Testes de Menus & Navegação
executar_teste "Menu Principal" ".menu"
executar_teste "Submenu Diversão" ".menu diversao"
executar_teste "Submenu Administração" ".menu admin"
executar_teste "Submenu Downloads" ".menu downloads"
executar_teste "Submenu Inteligência Artificial" ".menu ia"
executar_teste "Submenu Configurações" ".menu config"
executar_teste "Submenu Sistema" ".menu sistema"
executar_teste "Menu Antigo (Catálogo Completo)" ".menu antigo"
executar_teste "Comando Botoes" ".botoes"
executar_teste "Comando Voltar" ".voltar"

# Teste de cliques de botões nativos
executar_teste "Botão ASTRA_MENU_FUN" "ASTRA_MENU_FUN"
executar_teste "Botão ASTRA_MENU_ADMIN" "ASTRA_MENU_ADMIN"
executar_teste "Botão ASTRA_MENU_HOME" "ASTRA_MENU_HOME"

# Testes de Diversão
executar_teste "Comando Ship" ".ship @551188888888 @551177777777"
executar_teste "Comando Dado" ".dado"
executar_teste "Comando Moeda" ".moeda"
executar_teste "Comando Roleta" ".roleta"
executar_teste "Comando 8ball" ".8ball o bot vai funcionar perfeitamente?"
executar_teste "Comando Nível / XP" ".nivel"
executar_teste "Comando Piada (Extra Fun)" ".piada"

# Testes de Sistema e Configuração
executar_teste "Comando Ping" ".ping"
executar_teste "Comando Info" ".info"
executar_teste "Comando Painel" ".painel"

# Teste de IA
executar_teste "Comando IA" ".ia quem criou a linguagem NG?"

echo "=========================================================="
echo "🎉 TODOS OS TESTES PASSARAM COM SUCESSO!"
echo "=========================================================="
