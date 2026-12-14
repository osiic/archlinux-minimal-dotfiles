#!/usr/bin/env bash
set -euo pipefail

# Wrapper ringan i3status (JSON i3bar) dengan palet Catppuccin Mocha:
# - Menyisipkan persentase kecerahan layar (/sys/class/backlight)
# - Menyisipkan suhu CPU (/sys/class/thermal x86_pkg_temp / TCPU / thermal_zone0)
# - Memberi warna Catppuccin Mocha ke seluruh blok status

find_temp_path() {
    local z type
    for preferred in x86_pkg_temp TCPU acpitz; do
        for z in /sys/class/thermal/thermal_zone*; do
            [ -r "$z/type" ] && [ -r "$z/temp" ] || continue
            type=$(<"$z/type")
            if [ "$type" = "$preferred" ]; then
                printf '%s/temp' "$z"
                return 0
            fi
        done
    done
    [ -r /sys/class/thermal/thermal_zone0/temp ] && printf '/sys/class/thermal/thermal_zone0/temp'
}

TEMP_PATH="$(find_temp_path || true)"

get_brightness_block() {
    local bl_dir cur max pct
    for bl_dir in /sys/class/backlight/*; do
        [ -d "$bl_dir" ] || continue
        if [ -r "$bl_dir/brightness" ] && [ -r "$bl_dir/max_brightness" ]; then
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

get_temp_block() {
    if [ -n "$TEMP_PATH" ] && [ -r "$TEMP_PATH" ]; then
        local raw deg color="#94e2d5"
        raw=$(<"$TEMP_PATH")
        deg=$(( raw / 1000 ))
        if [ "$deg" -ge 75 ]; then
            color="#f38ba8"
        elif [ "$deg" -ge 60 ]; then
            color="#fab387"
        fi
        printf '{"name":"cpu_temp","full_text":" %d°C","color":"%s"},' "$deg" "$color"
    fi
}

colorize_blocks() {
    local s="$1"
    # Beri warna default Catppuccin Mocha pada blok yang belum memiliki field "color"
    s="${s//\"name\":\"cpu_usage\",\"markup\"/\"name\":\"cpu_usage\",\"color\":\"#cba6f7\",\"markup\"}"
    s="${s//\"name\":\"memory\",\"markup\"/\"name\":\"memory\",\"color\":\"#74c7ec\",\"markup\"}"
    s="${s//\"name\":\"disk_info\",\"instance\":\"\/\",\"markup\"/\"name\":\"disk_info\",\"instance\":\"\/\",\"color\":\"#f5c2e7\",\"markup\"}"
    s="${s//\"name\":\"tztime\",\"instance\":\"local\",\"markup\"/\"name\":\"tztime\",\"instance\":\"local\",\"color\":\"#b4befe\",\"markup\"}"
    # Volume saat unmuted (belum ada "color" dari i3status)
    s="${s//\"name\":\"volume\",\"instance\":\"pulse.Master.0\",\"markup\"/\"name\":\"volume\",\"instance\":\"pulse.Master.0\",\"color\":\"#89b4fa\",\"markup\"}"
    # Baterai normal vs sensor kosong (-nan%)
    s="${s//\"full_text\":\"󰁹 IDLE -nan%\"/\"full_text\":\"󰚥 AC\"}"
    s="${s//\"name\":\"battery\",\"instance\":\"\/sys\/class\/power_supply\/BAT0\/uevent\",\"markup\"/\"name\":\"battery\",\"instance\":\"\/sys\/class\/power_supply\/BAT0\/uevent\",\"color\":\"#f5e0dc\",\"markup\"}"
    printf '%s' "$s"
}

i3status | while IFS= read -r line; do
    if [[ "$line" == ',['* ]]; then
        body="$(colorize_blocks "${line#,[}")"
        printf ',[%s%s%s\n' "$(get_brightness_block)" "$(get_temp_block)" "$body" || exit 1
    elif [[ "$line" == '['* ]] && [ "$line" != "[" ]; then
        body="$(colorize_blocks "${line#[}")"
        printf '[%s%s%s\n' "$(get_brightness_block)" "$(get_temp_block)" "$body" || exit 1
    else
        printf '%s\n' "$line" || exit 1
    fi
done
