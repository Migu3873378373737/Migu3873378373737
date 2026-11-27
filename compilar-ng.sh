#!/data/data/com.termux/files/usr/bin/bash
# -------------------------------------------------------------------
# Script para compilar a engine da linguagem NG com suporte a @wacore
# -------------------------------------------------------------------
set -e

DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$DIR/ng-engine"

echo "[NG Engine] Instalando dependências se necessário..."
pkg install -y clang make openssl libcurl sqlite zlib || true

echo "[NG Engine] Limpando compilações anteriores..."
make clean || true

echo "[NG Engine] Compilando binário nativo da linguagem NG..."
make -j$(nproc 2>/dev/null || echo 2)

if [ -f "bin/ng" ]; then
    echo "[NG Engine] Compilação bem-sucedida!"
    mkdir -p "$PREFIX/bin"
    install -m 755 bin/ng "$PREFIX/bin/ng"
    echo "[NG Engine] Binário 'ng' instalado em $PREFIX/bin/ng."
    ng versao
else
    echo "❌ Erro: binário bin/ng não foi gerado."
    exit 1
fi
