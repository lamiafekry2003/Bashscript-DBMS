update_record()
{
    check_connection || return 1
    ask_table || return 1

    local set_name
    local set_idx=0
    local set_type
    local new_value
    local count
    local duplicate
    local temp_file
    local chosen
    local col_items
    local k

    ask_condition || return 1

    count=$(awk -F'|' \
        -v i="$COND_IDX" \
        -v op="$COND_OP" \
        -v v="$COND_VAL" \
        -v t="$COND_TYPE" \
        "$AWK_MATCH"'matches($i, op, v, t) { n++ }
        END { print n + 0 }' "$TABLE_PATH/data")

    if [[ "$count" -eq 0 ]]
    then
        gui_info "No matching records."
        return 1
    fi

    col_items=$(IFS='@'; echo "${COL_NAMES[*]}")

    chosen=$(yad_window --form --width=480 \
        --text="Found <b>$count</b> matching record(s).\nChoose the column to update." \
        --separator=$'\n' \
        --item-separator="@" \
        --field="Column:CB" "$col_items" \
        --button="Next!gtk-ok:0" \
        --button="Cancel!gtk-cancel:1") || return 1

    set_name=$(echo "$chosen" | sed -n '1p')
    set_name="${set_name%%|}"

    for ((k = 0; k < ${#COL_NAMES[@]}; k++))
    do
        if [[ "${COL_NAMES[$k]}" == "$set_name" ]]
        then
            set_idx=$((k + 1))
            set_type="${COL_TYPES[$k]}"
            break
        fi
    done

    if [[ $set_idx -eq 0 ]]
    then
        gui_error "Column does not exist."
        return 1
    fi

    if [[ "$set_type" == "DATE" ]]
    then
        chosen=$(yad_window --form --width=480 \
            --text="New value for <b>$set_name</b> ($set_type)" \
            --separator=$'\n' \
            --field="New value:DT" "" \
            --button="Update!gtk-ok:0" \
            --button="Cancel!gtk-cancel:1") || return 1
    else
        chosen=$(yad_window --form --width=480 \
            --text="New value for <b>$set_name</b> ($set_type)" \
            --separator=$'\n' \
            --field="New value:" "" \
            --button="Update!gtk-ok:0" \
            --button="Cancel!gtk-cancel:1") || return 1
    fi

    new_value=$(echo "$chosen" | sed -n '1p')
    new_value="${new_value%%|}"

    if [[ "$new_value" == *"|"* ]]
    then
        gui_error "Value cannot contain |."
        return 1
    fi

    gui_validate_value "$set_type" "$new_value" || return 1

    if [[ $set_idx -eq $PK_INDEX ]]
    then
        if [[ "$count" -gt 1 ]]
        then
            gui_error "Cannot give the same primary key to multiple records."
            return 1
        fi

        duplicate=$(awk -F'|' \
            -v pk="$PK_INDEX" \
            -v nv="$new_value" \
            -v i="$COND_IDX" \
            -v op="$COND_OP" \
            -v v="$COND_VAL" \
            -v t="$COND_TYPE" \
            "$AWK_MATCH"'
            !matches($i, op, v, t) && $pk == nv {
                found = 1
            }
            END { print found + 0 }' "$TABLE_PATH/data")

        if [[ "$duplicate" -eq 1 ]]
        then
            gui_error "Primary key already exists."
            return 1
        fi
    fi

    gui_confirm "Update <b>$count</b> record(s) in <b>$TABLE_NAME</b>?" || {
        gui_info "Update cancelled."
        return 1
    }

    temp_file="$TABLE_PATH/data.tmp"

    if ! awk -F'|' \
        -v OFS='|' \
        -v i="$COND_IDX" \
        -v op="$COND_OP" \
        -v v="$COND_VAL" \
        -v t="$COND_TYPE" \
        -v s="$set_idx" \
        -v nv="$new_value" \
        "$AWK_MATCH"'
        {
            if (matches($i, op, v, t))
                $s = nv

            print
        }' "$TABLE_PATH/data" > "$temp_file"
    then
        rm -f "$temp_file"
        gui_error "Update failed."
        return 1
    fi

    if ! mv -- "$temp_file" "$TABLE_PATH/data"
    then
        rm -f "$temp_file"
        gui_error "Could not save updated records."
        return 1
    fi

    gui_info "$count record(s) updated successfully."
}
