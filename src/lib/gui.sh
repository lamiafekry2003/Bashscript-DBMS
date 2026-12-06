# ==========================================
#  YAD windows used by the whole program
# ==========================================

APP_NAME="BASH-DBMS"

# Colors used in Pango markup across all windows
COLOR_ACCENT="#6041C8"
COLOR_DANGER="#DC3545"
COLOR_SUCCESS="#24966D"
COLOR_MUTED="#77738A"
COLOR_TEXT="#25213D"

# Shared look for every window.
#   --center         put the window in the middle of the screen (good for VMs)
#   --borders        inner padding so text is not stuck to the edge
#   --title          same title on every window (like a real app)
#   --window-icon    icon in the window title bar
#   --date-format    YYYY-MM-DD for calendar fields
#   --image          small cat on every window (a later --image in "$@" wins)
# XDG_CONFIG_HOME makes GTK load src/theme/gtk-3.0/gtk.css (our colors)
# for YAD windows only. The user's own desktop settings are not touched.
# Extra arguments ("$@") are added by each helper below.
yad_window()
{
    local title="$APP_NAME"

    if [[ -n "$CURRENT_DB" ]]; then
        title="$APP_NAME - $(basename "$CURRENT_DB")"
    fi

    XDG_CONFIG_HOME="$SCRIPT_DIR/src/theme" \
    yad --center --borders=18 --title="$title" \
        --window-icon=drive-harddisk \
        --date-format=%Y-%m-%d \
        --image="$SCRIPT_DIR/src/theme/cat-small.png" \
        "$@"
}

# Big colored title with a smaller grey line under it.
gui_header()
{
    printf "<span size='x-large' weight='bold' foreground='%s'>%s</span>\n<span foreground='%s'>%s</span>" \
        "$COLOR_ACCENT" "$1" "$COLOR_MUTED" "$2"
}

# Launcher-style menu: icon + bold action + grey description on each row.
#   gui_menu HEADER IMAGE OK_BUTTON BACK_BUTTON  icon action description ...
# Column 2 (the plain action name) is hidden and is what gets printed.
gui_menu()
{
    local header="$1"
    local image="$2"
    local ok_button="$3"
    local back_button="$4"
    local rows=()
    shift 4

    while (( $# >= 3 ))
    do
        rows+=("$1" "$2" "<b>$2</b>"$'\n'"<span size='small' foreground='$COLOR_MUTED'>$3</span>")
        shift 3
    done

    yad_window --list --width=580 --height=$(( 190 + ${#rows[@]} / 3 * 40 )) \
        --image="$image" \
        --image-on-top \
        --text="$header" \
        --no-headers \
        --column=":IMG" \
        --column="Action" \
        --column="Description" \
        --hide-column=2 \
        --print-column=2 \
        --separator="" \
        --button="$ok_button" \
        --button="$back_button" \
        "${rows[@]}"
}

# Friendly error window.
#   --error     error dialog type
#   --text      Pango markup is allowed (<b>bold</b>)
#   --button    Label!gtk-icon:exit_code
gui_error()
{
    yad_window --error --width=460 \
        --text="<span size='large' weight='bold' foreground='$COLOR_DANGER'>Something went wrong</span>\n\n$1" \
        --button="OK!:0"
}

# Friendly success / information window.
gui_info()
{
    yad_window --info --width=460 \
        --text="$1" \
        --button="OK!:0"
}

# Yes / No question. Returns 0 if the user clicks Yes.
gui_confirm()
{
    yad_window --question --width=460 \
        --text="<span size='large' weight='bold'>Please confirm</span>\n\n$1" \
        --button="Yes!:0" \
        --button="No!:1"
}

# One-line text input. Prints the typed text.
#   --entry        single text field
#   --entry-label  label on the left of the field
gui_entry()
{
    local message="$1"
    local label="$2"
    local result

    result=$(yad_window --entry --width=460 \
        --text="$message" \
        --entry-label="$label" \
        --button="OK!:0" \
        --button="Cancel!cancel:1") || return 1

    result="${result%%|}"
    printf '%s' "$result"
}

# Let the user pick one row from a list.
#   --list           table-like window
#   --column         column title
#   --print-column=1 send only the first column to stdout
#   --separator=""   do not add extra | characters
gui_pick_one()
{
    local message="$1"
    local column_title="$2"
    local result
    shift 2

    if [[ $# -eq 0 ]]; then
        gui_error "The list is empty."
        return 1
    fi

    result=$(yad_window --list --width=460 --height=$(( 170 + $# * 30 > 420 ? 420 : 170 + $# * 30 )) \
        --text="<b>$message</b>" \
        --grid-lines=hor \
        --column="$column_title" \
        --print-column=1 \
        --separator="" \
        --button="Select!:0" \
        --button="Cancel!:1" \
        "$@") || return 1

    result="${result%%|}"
    result="${result//$'\n'/}"
    printf '%s' "$result"
}

# Show a read-only list (no need to select a row).
#   --no-selection   the user only reads the list
gui_show_list()
{
    local message="$1"
    local column_title="$2"
    shift 2

    if [[ $# -eq 0 ]]; then
        gui_info "$message\n\n<i>(nothing to display)</i>"
        return 0
    fi

    yad_window --list --width=460 --height=$(( 170 + $# * 30 > 420 ? 420 : 170 + $# * 30 )) \
        --text="<b>$message</b>  <span foreground='$COLOR_MUTED'>($# total)</span>" \
        --grid-lines=hor \
        --column="$column_title" \
        --no-selection \
        --button="Close!:0" \
        "$@"
}

# Show records as a table. Column titles are in COL_TITLES.
# Data values are passed as extra arguments (cell by cell, row by row).
gui_show_table()
{
    local message="$1"
    shift
    local yad_args=()
    local title
    #check first if found COL_TITLES
    if (( ${#COL_TITLES[@]} == 0 )); then
    gui_error "No columns available to display."
    return 1
     fi
    local height=$(( 170 + $# / ${#COL_TITLES[@]} * 26 ))

    for title in "${COL_TITLES[@]}"
    do
        yad_args+=(--column="$title")
    done

    yad_window --list --width=720 --height=$(( height > 520 ? 520 : height )) \
        --text="$message" \
        --grid-lines=both \
        --expand-column=0 \
        --no-selection \
        --button="Close!:0" \
        "${yad_args[@]}" \
        "$@"
}

# Run the existing validate_value() function and show its error in a window.
gui_validate_value()
{
    local err
    err=$(validate_value "$1" "$2") || {
        gui_error "$err"
        return 1
    }
}

# Map a friendly operator name to the real symbol.
# Combo boxes cannot safely use "=" and "!=" as items
# because YAD's default item separator is "!".
operator_from_label()
{
    case "$1" in
        "equals")            echo "=" ;;
        "not equals")        echo "!=" ;;
        "greater than")      echo ">" ;;
        "less than")         echo "<" ;;
        "greater or equal")  echo ">=" ;;
        "less or equal")     echo "<=" ;;
        *)                   echo "" ;;
    esac
}
