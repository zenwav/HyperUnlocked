#!/bin/sh
# Copyright (C) 2025-2026 ukriu (Contact: contact@ukriu.com)
# Read LICENSE_NOTICE.txt for further info.

PATH=/data/adb/ap/bin:/data/adb/ksu/bin:/data/adb/magisk:$PATH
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
    if [ -n "$(getprop ro.mi.os.version.name)" ]; then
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
            REQ="reduce_brightness,saver,taplus_tile,custom_GMS,mictoggle,cameratoggle,custom(com.miui.securitycenter/com.miui.permcenter.settings.InvisibleModeTileService)"
            ;;
        "")
            REQ="reduce_brightness,saver,taplus_tile,custom_GMS,mictoggle,cameratoggle,custom(com.miui.securitycenter/com.miui.permcenter.settings.InvisibleModeTileService)"
            ;;
        custom)
            REQ="$2"
            ;;
        *)
            log "use the func correctly"
            return 1
            ;;
    esac
    CURRENT="$(settings get secure sysui_qs_tiles)"
    UPDATED="$CURRENT"
    MISSING=""
    for T in ${REQ//,/ }; do
        echo "$CURRENT" | grep -q "$T" || MISSING="$MISSING,$T"
    done
    [ -z "$MISSING" ] && {
        log "Extra QS tiles already present."
        return
    }
    MISSING="${MISSING#,}"
    if echo "$CURRENT" | grep -q ",edit"; then
        UPDATED="$(echo "$CURRENT" | sed "s|,edit|,$MISSING,edit|")"
    else
        UPDATED="$CURRENT,$MISSING"
    fi
    settings put secure sysui_qs_tiles "$UPDATED"
    log "Added unavailable QS tiles."
}

qs_choice() {
    warn "(default) option will be selected if no key presses are found in 10 seconds."
    echo
    echo "[?] Do you want to add extra QS Tiles?"
    echo "[.] Tiles like Mic/Camera Toggle, Extra Dim, GMS Toggle, etc. will be added."
    log "VOL UP [+]: YES (default)"
    log "VOL DN [-]: NO"
    echo
    if detect_key_press; then
        add_qs_tiles
    else
        log "Skipped Extra QS tiles."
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
