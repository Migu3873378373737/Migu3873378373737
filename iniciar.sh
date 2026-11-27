#!/data/data/com.termux/files/usr/bin/bash
# -------------------------------------------------------------------
# AstraBot NG - Script de Inicialização para Termux / Linux
# Inicia o bot conectado ao WhatsApp Web via runtime nativo C11 (@wacore)
# -------------------------------------------------------------------

DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$DIR"

clear
echo "=========================================================="
echo "🌌 ASTRABOT NG - WHATSAPP BOT"
echo "Linguagem: NG Language (C11 Native Runtime)"
echo "Protocolo: WhatsApp Web Nativo (@wacore)"
echo "=========================================================="

# Criar pasta de dados se não existir
mkdir -p dados dados/whatsapp_sessao

# Verifica se deve forçar novo QR Code
if [ "$1" = "--forcar-qr" ] || [ "$1" = "qr" ]; then
    echo "[Info] Forçando geração de novo QR Code de pareamento..."
    export ASTRA_QR_FORCAR=1
fi

# Verifica se quer executar em lote / teste
if [ "$1" = "--lote" ] || [ "$1" = "lote" ]; then
    echo "[Info] Executando em modo lote (lendo dados/entrada.json)..."
    export ASTRA_MODO=lote
    bash ng.sh executar bot.ng
    exit 0
fi

# Inicia o bot no modo WhatsApp Web Nativo
echo "[Info] Iniciando bot..."
echo "[Dica] Escaneie o QR Code que surgirá na tela com o seu WhatsApp:"
echo "       WhatsApp > Configurações/Aparelhos conectados > Conectar aparelho"
echo ""

bash ng.sh executar bot.ng
