#!/usr/bin/env bash
_hudy_setup() {
    local URL="https://raw.githubusercontent.com/huuduydz/AutoSam_TpHome/main/rj_v2"
    local DST="$HOME/hudy.py"
    local BIN="${PREFIX:-/usr}/bin/hudy"

    echo "[*] HuDy Rejoin Setup..."

    if ! command -v python >/dev/null 2>&1 || ! command -v curl >/dev/null 2>&1; then
        export DEBIAN_FRONTEND=noninteractive
        apt-get update -y && \
        apt-get install -y \
            -o Dpkg::Options::="--force-confdef" \
            -o Dpkg::Options::="--force-confnew" \
            python curl || return 1
    fi

    if ! python -c "import requests" >/dev/null 2>&1; then
        pip install --no-cache-dir -q requests >/dev/null 2>&1 || true
    fi

    echo "[*] Đang tải bản mới nhất..."
    curl -fsSL "${URL}?t=$(date +%s)" -o "$DST" || {
        echo "[!] Tải tool thất bại, kiểm tra mạng!"
        return 1
    }

    if [ -w "$(dirname "$BIN")" ]; then
        cat > "$BIN" <<EOF
#!/usr/bin/env bash
curl -fsSL "${URL}?t=\$(date +%s)" -o "$DST" 2>/dev/null
exec python "$DST" "\$@"
EOF
        chmod +x "$BIN"
    fi

    echo "[✓] Cài xong! Lần sau chỉ cần gõ: hudy"
    python "$DST"
}

_hudy_setup
unset -f _hudy_setup
