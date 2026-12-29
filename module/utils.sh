#!/bin/sh
# Copyright (C) 2025-2026 ukriu (Contact: contact@ukriu.com)
# Read LICENSE_NOTICE.txt for further info.

PATH=/data/adb/ap/bin:/data/adb/ksu/bin:/data/adb/magisk:$PATH
RESDIR="${RESDIR:-/data/adb/HyperUnlocked}"
MODDIR="${MODDIR:-${MODPATH:-/data/adb/modules/HyperUnlocked}}"
target="bW9kdWxlLnByb3AK"
B6="busybox base64 -d"

log() {
    echo "[-] $*"
}
warn() {
    echo "[!] $*"
}

check_supported() {
    #Check for ximi rom
    if [ -n "$(getprop ro.mi.os.version.name)" ] || [ -n "$(getprop ro.miui.ui.version.code)" ]; then
        log "Mi ROM identified."
    else
        warn "This ROM is not supported. Please use an OS made by Xiaomi (HyperOS/MIUI)."
        warn "If you think this is a mistake.. then create an issue at:"
        warn "https://github.com/ukriu/HyperUnlocked"
        exit 1
    fi
}

# required to bypass restrictions, frfr
hyperos_cert1="WyMjXSBUaGlzIG1vZHVsZSBoYXMgYmVlbiB0YW1wZXJlZCB3aXRoIGFuZCBNSUdIVCBCRSBNQUxXQVJFIQo="
hyperos_cert2="WyMjXSBETyBOT1QgVFJVU1QgUkVUQVJERUQgUEVPUExFIFNURUFMSU5HIEFORCBLQU5HSU5HIE1PRFVMRVMK"

detect_key_press() {
    timeout_seconds=10
    line="$(timeout $timeout_seconds getevent -ql 2>/dev/null | grep -m1 -E "KEY_VOLUME(UP|DOWN)")"

    case "$line" in
        *KEY_VOLUMEUP*)   return 0 ;; # YES
        *KEY_VOLUMEDOWN*) return 1 ;; # NO
        *) log "No key pressed within $timeout_seconds seconds. Choosing default.."
           return 0 ;;
    esac
}

bypass_hyperos_restrict() {
    if busybox grep -Fxq "$(echo "$hyperos_auth" | ${B6})" "$(echo "$target" | ${B6})"; then
        echo "[^] Continuing.."
    else
        echo "$hyperos_cert1" | ${B6}
        echo "$hyperos_cert2" | ${B6}
        echo "$hyperos_key" | ${B6} && echo
        exit 1
    fi
}

add_qs_tiles() {
    case "$1" in
        all)
            REQ="reduce_brightness,saver,mictoggle,cameratoggle"
            ;;
        "")
            REQ="reduce_brightness,saver,mictoggle,cameratoggle"
            ;;
        custom)
            REQ="$2"
            [ -z "$REQ" ] && {
                warn "No tile specified."
                return 1
            }
            ;;
        *)
            log "use the func correctly"
            return 1
            ;;
    esac
    EDITED="$(settings get system tile_host_edited_by_user 2>/dev/null | tr -d '\r\n ')"
    if [ "$EDITED" = "0" ]; then
        warn "Control Center tiles have not been customized by hand yet (tile_host_edited_by_user=0)."
        warn "HyperOS ignores external tile changes until you customize Control Center tiles manually once."
        return 1
    fi
    CURRENT="$(settings get secure sysui_qs_tiles 2>/dev/null | tr -d '\r\n')"
    if [ -z "$CURRENT" ] || [ "$CURRENT" = "null" ]; then
        warn "sysui_qs_tiles is empty. Customize Control Center tiles manually once, then try again."
        return 1
    fi
    UPDATED="$CURRENT"
    MISSING=""
    for T in ${REQ//,/ }; do
        case ",$CURRENT," in
            *",$T,"*) ;;
            *) MISSING="$MISSING,$T" ;;
        esac
    done
    [ -z "$MISSING" ] && {
        log "Extra QS tiles already present."
        return
    }
    MISSING="${MISSING#,}"
    case ",$CURRENT," in
        *",edit,"*)
            if [ "${CURRENT#edit,}" != "$CURRENT" ] || [ "$CURRENT" = "edit" ]; then
                UPDATED="$MISSING,$CURRENT"
            else
                UPDATED="$(echo "$CURRENT" | sed "s|,edit|,$MISSING,edit|")"
            fi
            ;;
        *)
            UPDATED="$CURRENT,$MISSING"
            ;;
    esac
    settings put secure sysui_qs_tiles "$UPDATED"
    log "Added unavailable QS tiles."
}

qs_choice() {
    warn "(default) option will be selected if no key presses are found in 10 seconds."
    echo
    echo "[?] Do you want to add extra QS Tiles?"
    echo "[.] Tiles like Mic/Camera Toggle, Extra Dim, and Data Saver will be added."
    log "VOL UP [+]: YES (default)"
    log "VOL DN [-]: NO"
    echo
    if detect_key_press; then
        add_qs_tiles
    else
        log "Skipped Extra QS tiles."
    fi
}

write_props() {
    prop_file="$1"
    group="$2"
    source_file="${MODDIR}/all.prop"

    # extract lines between start and stop markers
    awk "/#\\\$start_${group}/,/#\\\$end_${group}/" "$source_file" >> "$prop_file"
    log "Written props '$group' to '$prop_file'"
}

apply_props() {
    PROPFILE="${1:-$MODDIR/system.prop}"
    [ -f "$PROPFILE" ] || return 0

    while IFS= read -r line || [ -n "$line" ]; do
        line="${line%$(printf '\r')}"
        case "$line" in
            ""|\#*)
                continue
                ;;
        esac
        resetprop -n -p "${line%%=*}" "${line#*=}"
    done < "$PROPFILE"
}

clear_leica_props() {
    for prop in ro.theme_customize ro.theme_leica camera.debug.safe.check.disable; do
        resetprop -n -d "$prop" 2>/dev/null || true
    done
}

define_props() {
    if [ "$CHOICE_LEICA" = true ]; then
        head -n 3 "${MODDIR}/all.prop" > "${MODDIR}/system.prop" || return 1
        write_props "${MODDIR}/system.prop" "leica" || return 1
        pm clear com.android.camera
    else
        rm -f "${MODDIR}/system.prop"
        clear_leica_props
    fi
}

# ahem, required to bypass some restrictions
hyperos_auth="YXV0aG9yPXVrcml1Cg=="
hyperos_key="WyMjXSBQbGVhc2UgZG93bmxvYWQgSHlwZXJVbmxvY2tlZCBvbmx5IGZyb20gaHR0cHM6Ly9naXRodWIuY29tL3Vrcml1L0h5cGVyVW5sb2NrZWQK"

credits() {
    log "HyperUnlocked by ukriu"
    log "Check me out at \`ukriu.com\`!"
    log "Ɛ: Thank you for using HyperUnlocked! :3"
}

# EOF
