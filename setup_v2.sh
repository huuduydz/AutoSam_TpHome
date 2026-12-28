#!/usr/bin/env bash
_hudy_setup() {
    local URL="https://raw.githubusercontent.com/huuduydz/AutoSam_TpHome/main/rj_v2"
    local DST="$HOME/hudy.py"
    local PFX="${PREFIX:-/data/data/com.termux/files/usr}"
    local BIN="$PFX/bin/hudy"

    echo "[*] HuDy Rejoin Setup..."

    if ! command -v python >/dev/null 2>&1 || ! command -v curl >/dev/null 2>&1; then
        export DEBIAN_FRONTEND=noninteractive
        # Gỡ kẹt nếu phiên apt/dpkg trước đó bị treo ngầm (trên Android hiện là linker64)
        pkill -9 -f 'files/usr/bin/apt' 2>/dev/null || true
        pkill -9 -f 'files/usr/bin/dpkg' 2>/dev/null || true
        rm -f "$PFX/var/lib/dpkg/lock-frontend" "$PFX/var/lib/dpkg/lock" "$PFX/var/cache/apt/archives/lock" 2>/dev/null || true
        dpkg --configure -a --force-confdef --force-confnew >/dev/null 2>&1 || true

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
