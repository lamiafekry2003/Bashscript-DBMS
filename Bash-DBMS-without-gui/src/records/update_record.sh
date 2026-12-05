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

    # ---- which rows ----
    echo "Which rows to update?"
    ask_condition || return 1

    # ---- find matching records ----
    count=$(awk -F'|' \
        -v i="$COND_IDX" \
        -v op="$COND_OP" \
        -v v="$COND_VAL" \
        -v t="$COND_TYPE" \
        "$AWK_MATCH"'matches($i, op, v, t) { n++ }
        END { print n + 0 }' "$TABLE_PATH/data")

    if [[ "$count" -eq 0 ]]; then
        echo "No matching records."
        return 1
    fi

    echo "Found $count matching record(s)."

    # ---- which column to change ----
    echo "Columns: ${COL_NAMES[*]}"
    read -r -p "Column to update: " set_name

    for ((k = 0; k < ${#COL_NAMES[@]}; k++))
    do
        if [[ "${COL_NAMES[$k]}" == "$set_name" ]]; then
            set_idx=$((k + 1))
            set_type="${COL_TYPES[$k]}"
            break
        fi
    done

    if [[ $set_idx -eq 0 ]]; then
        echo "Error: column does not exist."
        return 1
    fi

    # ---- enter and validate new value ----
    read -r -p "New value ($set_type): " new_value

    if [[ "$new_value" == *"|"* ]]; then
        echo "Error: value cannot contain |."
        return 1
    fi

    validate_value "$set_type" "$new_value" || return 1

    # ---- primary key checks ----
    if [[ $set_idx -eq $PK_INDEX ]]; then

        if [[ "$count" -gt 1 ]]; then
            echo "Error: cannot give the same primary key to multiple records."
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

        if [[ "$duplicate" -eq 1 ]]; then
            echo "Error: primary key already exists."
            return 1
        fi
    fi

    # ---- do the update ----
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
        }' "$TABLE_PATH/data" > "$temp_file"; then

        rm -f "$temp_file"
        echo "Error: update failed."
        return 1
    fi

    if ! mv -- "$temp_file" "$TABLE_PATH/data"; then
        rm -f "$temp_file"
        echo "Error: could not save updated records."
        return 1
    fi

    echo "$count record(s) updated successfully."
}



