#!/usr/bin/env bash
set -euo pipefail

# Wrapper ringan resmi i3status (JSON i3bar) untuk menyisipkan persentase kecerahan layar.
# Membaca langsung dari /sys/class/backlight agar cepat tanpa dependensi tambahan.

get_brightness_block() {
    local bl_dir
    for bl_dir in /sys/class/backlight/*; do
        [ -d "$bl_dir" ] || continue
        if [ -r "$bl_dir/brightness" ] && [ -r "$bl_dir/max_brightness" ]; then
            local cur max pct
            cur=$(<"$bl_dir/brightness")
            max=$(<"$bl_dir/max_brightness")
            if [ "${max:-0}" -gt 0 ]; then
                pct=$(( (cur * 100 + max / 2) / max ))
                printf '{"name":"brightness","full_text":"󰃠 %d%%","color":"#f9e2af"},' "$pct"
                return 0
            fi
        fi
    done
}

i3status | while IFS= read -r line; do
    if [[ "$line" == ',['* ]]; then
        printf ',[%s%s\n' "$(get_brightness_block)" "${line#,[}" || exit 1
    elif [[ "$line" == '['* ]] && [ "$line" != "[" ]; then
        printf '[%s%s\n' "$(get_brightness_block)" "${line#[}" || exit 1
    else
        printf '%s\n' "$line" || exit 1
    fi
done
