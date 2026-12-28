#!/usr/bin/env bash
_hudy_setup() {
    local URL="https://raw.githubusercontent.com/huuduydz/AutoSam_TpHome/main/rj_v2"
    local DST="$HOME/hudy.py"
    local PFX="${PREFIX:-/data/data/com.termux/files/usr}"
    local BIN="$PFX/bin/hudy"

    echo "[*] HuDy Rejoin Setup..."

    if ! command -v python >/dev/null 2>&1 || ! command -v curl >/dev/null 2>&1; then
        export DEBIAN_FRONTEND=noninteractive

        # Kill các tiến trình apt/dpkg bị treo ngầm bằng /proc thuần (không cần pkill)
        local p pid cmd
        for p in /proc/[0-9]*; do
            pid="${p#/proc/}"
            [ "$pid" = "$$" ] || [ "$pid" = "$PPID" ] && continue
            cmd=$(tr '\0' ' ' < "$p/cmdline" 2>/dev/null)
            case "$cmd" in
                apt\ *|*/apt\ *|apt-get\ *|*/apt-get\ *|dpkg\ *|*/dpkg\ *)
                    kill -9 "$pid" 2>/dev/null || true ;;
            esac
        done

        # Xóa sạch lock ở đúng cả 2 vị trí của Termux
        rm -f \
            "$PFX/var/lib/dpkg/lock-frontend" \
            "$PFX/var/lib/dpkg/lock" \
            "$PFX/var/cache/apt/archives/lock" \
            "/data/data/com.termux/cache/apt/archives/lock" 2>/dev/null || true

        dpkg --configure -a --force-confdef --force-confnew >/dev/null 2>&1 || true

        apt-get update -y && \
        apt-get install -y --no-install-recommends \
            -o Dpkg::Options::="--force-confdef" \
            -o Dpkg::Options::="--force-confnew" \
            python curl || return 1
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
