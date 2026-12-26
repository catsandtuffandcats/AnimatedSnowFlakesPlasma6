#!/bin/sh
set -eu

ROOT="$(CDPATH= cd -- "$(dirname "$0")" && pwd)"
DEST="${HOME}/.local/share/plasma/wallpapers/com.local.fallingsnow"

chmod +x "${ROOT}/contents/code/tree_animation.sh"
mkdir -p "${HOME}/.local/share/plasma/wallpapers"
rm -rf "${DEST}"
cp -a "${ROOT}" "${DEST}"

echo "Installed to ${DEST}"
echo ""
echo "To use:"
echo "  1. Right-click desktop → Configure Desktop and Wallpaper…"
echo "  2. Choose wallpaper type: \"Falling Snow\""
echo ""
echo "If it does not appear:"
echo "  kbuildsycoca6 --noincremental"
echo "  systemctl --user restart plasma-plasmashell.service"
echo ""
echo "To uninstall: rm -rf \"${DEST}\""
