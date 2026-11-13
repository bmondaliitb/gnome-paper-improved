#!/bin/bash
set -euo pipefail

app=papers
if [[ $# -eq 2 && "$1" == --app && ( "$2" == papers || "$2" == atril || "$2" == okular ) ]]; then
    app=$2
elif [[ $# -ne 0 ]]; then
    echo 'Usage: ./remove.sh [--app papers|atril|okular]' >&2
    exit 2
fi
: "${HOME:?HOME must be set}"

apps="$HOME/.local/share/applications"
config="${XDG_CONFIG_HOME:-$HOME/.config}/$app-bold"
rm -f -- "$HOME/.local/bin/$app-bold" \
    "$apps/$app-bold.desktop" \
    "$HOME/.local/src/$app-bold/ft-pdf-bold.c" \
    "$HOME/.local/lib/$app-bold/ft-pdf-bold.so" \
    "$config/weight"

# Remove empty installation directories, preserving any extra user files.
for dir in "$HOME/.local/src/$app-bold" "$HOME/.local/lib/$app-bold" "$config"; do
    if [[ -d "$dir" && ! -L "$dir" ]]; then
        if ! rmdir -- "$dir"; then
            echo "Kept directory: $dir" >&2
        fi
    fi
done

if [[ -d "$apps" ]] && command -v update-desktop-database >/dev/null; then
    update-desktop-database "$apps"
fi
echo "Removed $app enhanced text. Close and reopen $app to use normal rendering."
