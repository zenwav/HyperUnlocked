#!/bin/sh
# Copyright (C) 2025-2026 ukriu (Contact: contact@ukriu.com)
# Read LICENSE_NOTICE.txt for further info.

. ./utils.sh
MODDIR="${MODPATH:-/data/adb/modules/HyperUnlocked}"

usage() {
    cat <<EOF
Usage:
  sh webui.sh extra_tiles all|custom (key)
  sh webui.sh status
EOF
}

read_module_prop() {
    key="$1"
    module_prop_path="$MODDIR/module.prop"

    if [ ! -f "$module_prop_path" ]; then
        return 1
    fi

    awk -F'=' -v k="$key" '$1==k{print substr($0, index($0, "=")+1); exit}' "$module_prop_path"
}

status_cmd() {
    module_version="$(read_module_prop version 2>/dev/null)"
    module_version_code="$(read_module_prop versionCode 2>/dev/null)"

    # coulf be that user running script outside the module maybe
    [ -n "$module_version" ] && echo "version=$module_version"
    [ -n "$module_version_code" ] && echo "versionCode=$module_version_code"
}

command="$1"
shift 2>/dev/null

case "$command" in
    extra_tiles)
        add_qs_tiles "$1" "$2"
        ;;
    status)
        status_cmd
        ;;
    *)
        usage
        exit 1
        ;;
esac
