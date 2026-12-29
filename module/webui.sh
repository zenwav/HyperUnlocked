#!/bin/sh
# Copyright (C) 2025-2026 ukriu (Contact: contact@ukriu.com)
# Read LICENSE_NOTICE.txt for further info.

. ./utils.sh
CONFIG_FILE="$RESDIR/config"

usage() {
    cat <<EOF
Usage:
  sh webui.sh set <setting> <value>
  sh webui.sh extra_tiles all|custom (key)
  sh webui.sh apply
  sh webui.sh status
  sh webui.sh clear
  sh webui.sh soft_restart

Settings:
  leica true|false
EOF
}

is_bool() {
    [ "$1" = "true" ] || [ "$1" = "false" ]
}

set_config_entry() {
    key="$1"
    value="$2"

    mkdir -p "$RESDIR" || return 1
    touch "$CONFIG_FILE" || return 1

    tmp_file="${CONFIG_FILE}.tmp"
    awk -F'=' -v k="$key" -v v="$value" '
        BEGIN { updated = 0 }
        $1 == k { print k "=" v; updated = 1; next }
        { print }
        END { if (!updated) print k "=" v }
    ' "$CONFIG_FILE" > "$tmp_file" || return 1

    mv "$tmp_file" "$CONFIG_FILE" || return 1
    return 0
}

get_config_entry() {
    key="$1"
    default_value="$2"

    if [ ! -f "$CONFIG_FILE" ]; then
        echo "$default_value"
        return
    fi

    value="$(awk -F'=' -v k="$key" '$1==k{print substr($0, index($0, "=")+1)}' "$CONFIG_FILE" | tail -n 1)"
    if [ -n "$value" ]; then
        echo "$value"
    else
        echo "$default_value"
    fi
}

detect_current_leica() {
    if [ -f "$MODDIR/system.prop" ] && grep -q "\$start_leica" "$MODDIR/system.prop"; then
        echo "true"
    else
        echo "false"
    fi
}

read_module_prop() {
    key="$1"
    module_prop_path="$MODDIR/module.prop"

    if [ ! -f "$module_prop_path" ]; then
        return 1
    fi

    awk -F'=' -v k="$key" '$1==k{print substr($0, index($0, "=")+1); exit}' "$module_prop_path"
}

set_value_cmd() {
    setting="$1"
    value="$2"

    if [ -z "$setting" ] || [ -z "$value" ]; then
        usage
        return 1
    fi

    case "$setting" in
        leica)
            if ! is_bool "$value"; then
                warn "Invalid value '$value' for '$setting'. Use true/false."
                return 1
            fi
            staged_value="$value"
            ;;
        *)
            warn "Unknown setting '$setting'."
            usage
            return 1
            ;;
    esac

    if ! set_config_entry "$setting" "$staged_value"; then
        warn "Failed writing config file: $CONFIG_FILE"
        return 1
    fi

    log "Queued: $setting=$staged_value"
    return 0
}

apply_cmd() {
    if [ ! -f "$CONFIG_FILE" ] || [ ! -s "$CONFIG_FILE" ]; then
        log "No pending config found at $CONFIG_FILE"
        return 0
    fi

    current_leica="$(detect_current_leica)"
    leica="$(get_config_entry leica "$current_leica")"
    if ! is_bool "$leica"; then
        warn "Invalid staged leica value."
        return 1
    fi

    if [ "$leica" = "true" ]; then
        CHOICE_LEICA=true
        log "Leica Spoof: enabled"
    else
        CHOICE_LEICA=false
        log "Leica Spoof: disabled"
    fi

    if ! define_props; then
        warn "Failed updating system.prop."
        return 1
    fi

    rm -f "$CONFIG_FILE"
    log "Applied successfully."
    if [ "$CHOICE_LEICA" = true ]; then
        log "Applying props for this runtime session.."
        apply_props
    fi
    log "Do a Soft Restart to see the prop changes!"
    log "A full reboot is still required for some changes."
    return 0
}

status_cmd() {
    module_version="$(read_module_prop version 2>/dev/null)"
    module_version_code="$(read_module_prop versionCode 2>/dev/null)"
    current_leica="$(detect_current_leica)"

    # coulf be that user running script outside the module maybe
    [ -n "$module_version" ] && echo "version=$module_version"
    [ -n "$module_version_code" ] && echo "versionCode=$module_version_code"
    echo "current.leica=$current_leica"

    if [ -f "$CONFIG_FILE" ] && [ -s "$CONFIG_FILE" ]; then
        echo "pending.config=true"
        while IFS= read -r line; do
            [ -n "$line" ] && echo "pending.$line"
        done < "$CONFIG_FILE"
    else
        echo "pending.config=false"
    fi
}

clear_cmd() {
    if rm -f "$CONFIG_FILE"; then
        log "Cleared staged config."
        return 0
    fi

    warn "Failed clearing staged config."
    return 1
}

soft_restart_cmd() {
    packages="com.android.camera com.android.systemui com.miui.home com.mi.android.globallauncher"
    for pkg in $packages; do
        if killall "$pkg" 2>/dev/null; then
            log "Killed $pkg"
        else
            warn "$pkg not running"
        fi
    done
}

command="$1"
shift 2>/dev/null

case "$command" in
    set)
        set_value_cmd "$1" "$2"
        ;;
    extra_tiles)
        add_qs_tiles "$1" "$2"
        ;;
    apply)
        apply_cmd
        ;;
    status)
        status_cmd
        ;;
    clear)
        clear_cmd
        ;;
    soft_restart)
        soft_restart_cmd
        ;;
    *)
        usage
        exit 1
        ;;
esac
