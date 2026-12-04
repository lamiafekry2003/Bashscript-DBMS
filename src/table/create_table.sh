create_table()
{
    check_connection || return 1

    local table_name
    local count
    local names=()
    local types=()
    local i
    local cname
    local ctype
    local old
    local pk_name
    local pk=0
    local summary
    local chosen

    table_name=$(gui_entry "Enter a name for the new table.\nUse letters, numbers, and underscore.\nThe name must start with a letter." \
        "Table name") || return 1

    if ! is_valid_name "$table_name"
    then
        gui_error "Invalid table name.\nUse letters, numbers, and _ only.\nIt must start with a letter."
        return 1
    fi

    if [[ -e "$CURRENT_DB/$table_name" ]]
    then
        gui_error "Table <b>$table_name</b> already exists."
        return 1
    fi

    # :NUM is a spin box. Format: start!min..max!step
    chosen=$(yad_window --form --width=460 \
        --text="How many columns should <b>$table_name</b> have?" \
        --field="Number of columns:NUM" "2!1..15!1" \
        --button="Next:0" \
        --button="Cancel:1") || return 1

    count="${chosen%%|*}"
    count="${count%%.*}"

    # Older YAD versions may not support :NUM. Ask with a text box instead.
    if [[ ! "$count" =~ ^[1-9][0-9]*$ ]]
    then
        count=$(gui_entry "Enter the number of columns (1 to 15)." "Columns") || return 1
    fi

    if [[ ! "$count" =~ ^[1-9][0-9]*$ ]] || (( count > 15 ))
    then
        gui_error "Number of columns must be a number from 1 to 15."
        return 1
    fi

    for ((i = 1; i <= count; i++))
    do
        # :CB is a combo box (drop-down).
        # --item-separator=@  so we can list INT@FLOAT@VARCHAR@DATE
        # --separator=$'\n'   one field per line in the result
        chosen=$(yad_window --form --width=480 \
            --text="Column <b>$i</b> of <b>$count</b>" \
            --separator=$'\n' \
            --item-separator="@" \
            --field="Column name:" "" \
            --field="Data type:CB" "INT@FLOAT@VARCHAR@DATE" \
            --button="Next:0" \
            --button="Cancel:1") || return 1

        cname=$(echo "$chosen" | sed -n '1p')
        ctype=$(echo "$chosen" | sed -n '2p')
        ctype="${ctype^^}"

        if ! is_valid_name "$cname"
        then
            gui_error "Invalid column name: <b>$cname</b>"
            return 1
        fi

        for old in "${names[@]}"
        do
            if [[ "$old" == "$cname" ]]
            then
                gui_error "Duplicate column name: <b>$cname</b>"
                return 1
            fi
        done

        if [[ ! "$ctype" =~ ^(INT|FLOAT|VARCHAR|DATE)$ ]]
        then
            gui_error "Invalid data type."
            return 1
        fi

        names+=("$cname")
        types+=("$ctype")
    done

    pk_name=$(gui_pick_one "Choose the primary key column:" "Column" "${names[@]}") || return 1

    for ((i = 0; i < count; i++))
    do
        if [[ "${names[$i]}" == "$pk_name" ]]
        then
            pk=$((i + 1))
        fi
    done

    if [[ ! "$pk" =~ ^[1-9][0-9]*$ ]] || (( pk > count ))
    then
        gui_error "Invalid primary key choice."
        return 1
    fi

    summary="Create table <b>$table_name</b>?\n\n"
    for ((i = 0; i < count; i++))
    do
        if (( i == pk - 1 ))
        then
            summary="${summary}• ${names[$i]} (${types[$i]}) — primary key\n"
        else
            summary="${summary}• ${names[$i]} (${types[$i]})\n"
        fi
    done

    gui_confirm "$summary" || {
        gui_info "Table creation cancelled."
        return 1
    }

    mkdir -- "$CURRENT_DB/$table_name"
    touch "$CURRENT_DB/$table_name/data"

    for ((i = 0; i < count; i++))
    do
        if (( i == pk - 1 ))
        then
            echo "${names[$i]} ${types[$i]} PRIMARY_KEY" >> "$CURRENT_DB/$table_name/metadata"
        else
            echo "${names[$i]} ${types[$i]} NONE" >> "$CURRENT_DB/$table_name/metadata"
        fi
    done

    gui_info "Table <b>$table_name</b> was created successfully."
}
