#!/data/data/com.termux/files/usr/bin/bash
LAST_CLIP=""
while true; do
    # Ambil isi clipboard dari X11 (xclip)
    CURRENT_X=$(DISPLAY=:0 xclip -o -selection clipboard 2>/dev/null)
    if [ -n "$CURRENT_X" ] && [ "$CURRENT_X" != "$LAST_CLIP" ]; then
        LAST_CLIP="$CURRENT_X"
        # Sinkronkan ke clipboard Android jika termux-api terpasang
        command -v termux-clipboard-set >/dev/null && printf "%s" "$CURRENT_X" | termux-clipboard-set
    fi
    sleep 1
done
