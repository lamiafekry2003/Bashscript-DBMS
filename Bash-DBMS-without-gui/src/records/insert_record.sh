insert_record()
{
    check_connection || return 1
    ask_table || return 1

    local record=""
    local value

    for ((k = 0; k < ${#COL_NAMES[@]}; k++))
    do
        read -r -p "Enter ${COL_NAMES[$k]} (${COL_TYPES[$k]}): " value
        # datatype check
        validate_value "${COL_TYPES[$k]}" "$value" || return 1

        # pk check
        if (( k + 1 == PK_INDEX )); then
            if awk -F'|' -v pk="$PK_INDEX" -v nv="$value" '$pk == nv { found = 1 } END { exit !found }' "$TABLE_PATH/data"; then
                echo "Error: primary key already exists."
                return 1
            fi
        fi
        record="${record}${record:+|}${value}"
    done
    echo "$record" >> "$TABLE_PATH/data"
    echo "Record inserted successfully."
}

