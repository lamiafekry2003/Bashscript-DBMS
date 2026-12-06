insert_record()
{
    check_connection || return 1
    ask_table || return 1

    local yad_fields=()
    local k
    local label
    local chosen
    local values=()
    local value
    local record=""

    for ((k = 0; k < ${#COL_NAMES[@]}; k++))
    do
        label="${COL_NAMES[$k]} (${COL_TYPES[$k]})"
        if (( k + 1 == PK_INDEX ))
        then
            label="$label [Primary Key]"
        fi

       
        if [[ "${COL_TYPES[$k]}" == "DATE" ]]
        then
            yad_fields+=(--field="$label:DT" "")
        else
            yad_fields+=(--field="$label:" "")
        fi
    done

    chosen=$(yad_window --form --width=500 \
        --text="Insert a record into <b>$TABLE_NAME</b>" \
        --separator=$'\n' \
        --button="Insert!gtk-ok:0" \
        --button="Cancel!gtk-cancel:1" \
        "${yad_fields[@]}") || return 1

    k=0
    while IFS= read -r value
    do
        values[k]="$value"
        k=$((k + 1))
    done <<< "$chosen"

    for ((k = 0; k < ${#COL_NAMES[@]}; k++))
    do
        value="${values[$k]}"

        gui_validate_value "${COL_TYPES[$k]}" "$value" || return 1

        if (( k + 1 == PK_INDEX ))
        then
           if awk -F'|' -v pk="$PK_INDEX" -v nv="$value" '$pk == nv { found = 1 } END { exit !found }' "$TABLE_PATH/data"
             then
                gui_error "Primary key <b>$value</b> already exists."
                return 1
            fi
        fi

        record="${record}${record:+|}${value}"
    done

    echo "$record" >> "$TABLE_PATH/data"
    gui_info "Record inserted into <b>$TABLE_NAME</b>."
}
