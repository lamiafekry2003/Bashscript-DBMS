select_record()
{
    check_connection || return 1
    ask_table || return 1

    local check_args=()
    local k
    local chosen
    local n
    local cols=""
    local selected_cols=()
    local rows
    local yad_data=()
    local line
    local cells
    local row_count
    local found_idx
    local existing

    # --checklist  first column is a tick box (TRUE/FALSE)
    # --print-column=2  return the column name of ticked rows
    for ((k = 0; k < ${#COL_NAMES[@]}; k++))
    do
        check_args+=(TRUE "${COL_NAMES[$k]}" "${COL_TYPES[$k]}")
    done

    chosen=$(yad_window --list --checklist --width=520 --height=380 \
        --text="Choose columns to display.\nLeave all ticked to show every column." \
        --column="Show" \
        --column="Column" \
        --column="Type" \
        --print-column=2 \
        --separator=$'\n' \
        --button="Next!gtk-ok:0" \
        --button="Cancel!gtk-cancel:1" \
        "${check_args[@]}") || return 1

    COL_TITLES=()

    if [[ -z "$chosen" ]]
    then
        for ((k = 0; k < ${#COL_NAMES[@]}; k++))
        do
            selected_cols+=("$((k + 1))")
            COL_TITLES+=("${COL_NAMES[$k]}")
        done
    else
        while IFS= read -r n
        do
            n="${n%%|}"
            [[ -z "$n" ]] && continue

            for existing in "${selected_cols[@]}"
            do
                if [[ "${COL_NAMES[$((existing - 1))]}" == "$n" ]]
                then
                    gui_error "Duplicate column selection."
                    return 1
                fi
            done

            found_idx=0
            for ((k = 0; k < ${#COL_NAMES[@]}; k++))
            do
                if [[ "${COL_NAMES[$k]}" == "$n" ]]
                then
                    found_idx=$((k + 1))
                fi
            done

            if [[ "$found_idx" -eq 0 ]]
            then
                gui_error "Invalid column number."
                return 1
            fi

            selected_cols+=("$found_idx")
            COL_TITLES+=("$n")
        done <<< "$chosen"
    fi

    cols=""
    for n in "${selected_cols[@]}"
    do
        cols="${cols}${cols:+,}${n}"
    done

    COND_IDX=0
    COND_OP=""
    COND_VAL=""
    COND_TYPE=""

    if gui_confirm "Filter rows with a WHERE condition?"
    then
        ask_condition || return 1
    fi

    if [[ ! -f "$TABLE_PATH/data" ]]
    then
        gui_error "Data file not found."
        return 1
    fi

    rows=$(awk -F'|' -v cols="$cols" -v i="$COND_IDX" -v op="$COND_OP" -v v="$COND_VAL" -v t="$COND_TYPE" \
        "$AWK_MATCH"'
        BEGIN { n = split(cols, c, ",") }
        {
            if (i > 0 && !matches($i, op, v, t)) next
            line = ""
            for (k = 1; k <= n; k++) line = line (k > 1 ? "|" : "") $(c[k])
            print line
        }' "$TABLE_PATH/data")

    if [[ -z "$rows" ]]
    then
        gui_info "No records found."
        return
    fi

    while IFS= read -r line
    do
        [[ -z "$line" ]] && continue
        IFS='|' read -ra cells <<< "$line"
        yad_data+=("${cells[@]}")
    done <<< "$rows"

    row_count=$(printf '%s\n' "$rows" | grep -c .)
    gui_show_table "<b>$TABLE_NAME</b> — $row_count row(s)" "${yad_data[@]}"
}
