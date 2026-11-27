#!/data/data/com.termux/files/usr/bin/bash

# Script wrapper para executar NG contornando a proteção noexec de /storage no Android.
PROJ="$(cd "$(dirname "$0")" && pwd)"
RUN="$PREFIX/tmp/ng-run"

mkdir -p "$PREFIX/tmp"

# 1. Procura binário instalado no PATH
if command -v ng >/dev/null 2>&1; then
    NG_BIN="$(command -v ng)"
elif [ -f "$PROJ/bin/ng" ]; then
    NG_BIN="$PROJ/bin/ng"
elif [ -f "$PROJ/ng-engine/bin/ng" ]; then
    NG_BIN="$PROJ/ng-engine/bin/ng"
else
    echo "[NG] Binário 'ng' não encontrado no sistema nem em bin/ng."
    echo "[NG] Compile executando: cd ng-engine && make"
    exit 1
fi

export NG_JIT_DISABLE=1

# Se o binário estiver em /storage, copia para $PREFIX/tmp com permissão de execução
case "$NG_BIN" in
    /storage/*|/sdcard/*)
        cp "$NG_BIN" "$RUN"
        chmod +x "$RUN"
        exec "$RUN" "$@"
        ;;
    *)
        exec "$NG_BIN" "$@"
        ;;
esac
