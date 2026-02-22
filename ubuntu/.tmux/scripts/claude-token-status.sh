#!/data/data/com.termux/files/usr/bin/bash
# Claude Usage for tmux status bar
# Runs in NATIVE Termux context (tmux server is outside proot)

export PATH="/data/data/com.termux/files/usr/bin:$PATH"

CACHE_FILE="/data/data/com.termux/files/usr/tmp/.claude_usage_cache"
CACHE_MAX_AGE=300

# Return cached if fresh
if [ -f "$CACHE_FILE" ]; then
    CACHE_AGE=$(( $(date +%s) - $(stat -c %Y "$CACHE_FILE" 2>/dev/null || echo 0) ))
    if [ "$CACHE_AGE" -lt "$CACHE_MAX_AGE" ]; then
        cat "$CACHE_FILE"
        exit 0
    fi
fi

# Auth file locations - proot (fresher token) first, then Termux home
PROOT_ROOT="/data/data/com.termux/files/usr/var/lib/proot-distro/installed-rootfs/ubuntu/root"
AUTH_FILE=""
for f in \
    "${PROOT_ROOT}/.pi/agent/auth.json" \
    "${PROOT_ROOT}/.local/share/opencode/auth.json" \
    "/data/data/com.termux/files/home/.pi/agent/auth.json" \
    "/data/data/com.termux/files/home/.local/share/opencode/auth.json"; do
    if [ -f "$f" ]; then
        AUTH_FILE="$f"
        break
    fi
done

if [ -z "$AUTH_FILE" ]; then
    echo "#[fg=#fab387]⚡no-auth#[fg=default]" > "$CACHE_FILE"
    cat "$CACHE_FILE"
    exit 0
fi

ACCESS=$(jq -r '.anthropic.access // empty' "$AUTH_FILE" 2>/dev/null)
if [ -z "$ACCESS" ]; then
    echo "#[fg=#fab387]⚡no-key#[fg=default]" > "$CACHE_FILE"
    cat "$CACHE_FILE"
    exit 0
fi

RESPONSE=$(curl -s --connect-timeout 5 --max-time 10 \
    "https://api.anthropic.com/api/oauth/usage" \
    -H "Authorization: Bearer $ACCESS" \
    -H "anthropic-beta: oauth-2025-04-20" 2>/dev/null)

if [ -z "$RESPONSE" ] || echo "$RESPONSE" | jq -e '.error' > /dev/null 2>&1; then
    echo "#[fg=#f38ba8]⚡err#[fg=default]" > "$CACHE_FILE"
    cat "$CACHE_FILE"
    exit 0
fi

FIVE_H=$(echo "$RESPONSE" | jq -r '.five_hour.utilization // 0')
FIVE_H_RESET=$(echo "$RESPONSE" | jq -r '.five_hour.resets_at // empty')
SEVEN_D=$(echo "$RESPONSE" | jq -r '.seven_day.utilization // 0')

TIMER=""
if [ -n "$FIVE_H_RESET" ] && [ "$FIVE_H_RESET" != "null" ]; then
    RESET_EPOCH=$(date -d "$FIVE_H_RESET" +%s 2>/dev/null)
    if [ -n "$RESET_EPOCH" ]; then
        NOW=$(date +%s)
        DIFF=$((RESET_EPOCH - NOW))
        if [ "$DIFF" -gt 0 ]; then
            H=$((DIFF / 3600))
            M=$(( (DIFF % 3600) / 60 ))
            if [ "$H" -gt 0 ]; then TIMER="${H}h${M}m"; else TIMER="${M}m"; fi
        else
            TIMER="now"
        fi
    fi
fi

FI=${FIVE_H%.*}; SI=${SEVEN_D%.*}

if [ "$FI" -ge 80 ] 2>/dev/null; then C5="#f38ba8"
elif [ "$FI" -ge 50 ] 2>/dev/null; then C5="#fab387"
else C5="#a6e3a1"; fi

if [ "$SI" -ge 80 ] 2>/dev/null; then C7="#f38ba8"
elif [ "$SI" -ge 50 ] 2>/dev/null; then C7="#fab387"
else C7="#a6e3a1"; fi

OUT="#[fg=${C5}]5h:${FI}%#[fg=default] #[fg=${C7}]7d:${SI}%#[fg=default]"
[ -n "$TIMER" ] && OUT="${OUT} #[fg=#89b4fa]⏱${TIMER}#[fg=default]"

echo "$OUT" > "$CACHE_FILE"
cat "$CACHE_FILE"
