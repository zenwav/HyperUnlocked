#!/bin/sh
# Copyright (C) 2025-2026 ukriu (Contact: contact@ukriu.com)
# Read LICENSE_NOTICE.txt for further info.
. ./utils.sh

check_supported
bypass_hyperos_restrict true
add_qs_tiles
credits

echo
sleep 1 # let the masses read
exit 0

# EOF
