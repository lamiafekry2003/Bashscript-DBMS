#!/bin/bash


[ -n "$BASH_VERSION" ] || exec bash "$0" "$@"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DATABASES_DIR="$SCRIPT_DIR/databases"
CURRENT_DB=""

mkdir -p "$DATABASES_DIR"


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
