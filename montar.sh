#!/data/data/com.termux/files/usr/bin/bash
# -------------------------------------------------------------------
# Script para montar o arquivo consolidado bot.ng a partir de src/
# -------------------------------------------------------------------
set -e

DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$DIR"

SAIDA="bot.ng"

echo "[Montar] Gerando $SAIDA a partir dos módulos em src/..."

cat << 'HEADER' > "$SAIDA"
# ============================================================
# AstraBot NG - WhatsApp Bot Completo em NG Language
# Arquivo compilado automaticamente por montar.sh.
# Engine: NG Language (C11 Native Runtime)
# ============================================================

HEADER

ARQUIVOS=(
    "src/00_base.ng"
    "src/nucleo/utilitarios.ng"
    "src/nucleo/configuracao.ng"
    "src/nucleo/transporte.ng"
    "src/nucleo/conexao.ng"
    "src/nativo.ng"
    "src/native_whatsapp.ng"
    "src/nucleo/registro.ng"
    "src/nucleo/contexto.ng"
    "src/nucleo/despachante.ng"
    "src/modulos/menus.ng"
    "src/modulos/painel.ng"
    "src/modulos/diversao.ng"
    "src/modulos/admin.ng"
    "src/modulos/download.ng"
    "src/modulos/ia.ng"
    "src/modulos/sistema.ng"
    "src/principal.ng"
)

for arq in "${ARQUIVOS[@]}"; do
    if [ -f "$arq" ]; then
        echo "" >> "$SAIDA"
        echo "# ----- $arq -----" >> "$SAIDA"
        cat "$arq" >> "$SAIDA"
    else
        echo "ERRO: Arquivo $arq não encontrado!"
        exit 1
    fi
done

echo "[Montar] Concluído com sucesso! Arquivo gerado: $SAIDA ($(wc -l < "$SAIDA") linhas)"
