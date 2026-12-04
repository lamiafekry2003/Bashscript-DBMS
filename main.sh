#!/bin/bash
# ==========================================
#  DASH-DBMS - Simple Bash DBMS (YAD GUI)
#
#  Linux VM:
#    sudo apt-get update
#    sudo apt-get install yad
#    bash main.sh
# ==========================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DATABASES_DIR="$SCRIPT_DIR/databases"
CURRENT_DB=""

mkdir -p "$DATABASES_DIR"

if ! command -v yad >/dev/null 2>&1
then
    echo "YAD is not installed. This program needs YAD for its windows."
    echo
    echo "Ubuntu / Debian / Linux Mint:"
    echo "  sudo apt-get update"
    echo "  sudo apt-get install yad"
    echo
    echo "Fedora:"
    echo "  sudo dnf install yad"
    echo
    echo "Arch Linux:"
    echo "  sudo pacman -S yad"
    echo
    echo "You must run this inside a graphical desktop (not a text-only terminal)."
    echo "Check with:  echo \$DISPLAY"
    echo "If it is empty, open a terminal from the desktop menu and try again."
    exit 1
fi

if [[ -z "$DISPLAY" && -z "$WAYLAND_DISPLAY" ]]
then
    echo "No graphical display was found (DISPLAY is empty)."
    echo "Open a terminal from your Linux desktop and run:  bash main.sh"
    exit 1
fi

# Load every function file (one function per file)
for folder in lib database table records menus
do
    for file in "$SCRIPT_DIR/src/$folder"/*.sh
    do
        if [ -f "$file" ]
        then
            source "$file"
        fi
    done
done

main_menu
