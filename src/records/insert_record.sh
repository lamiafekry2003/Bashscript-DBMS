insert_record()
{
    check_connection || return 1
    ask_table || return 1

    local record=""
    local value

    for ((k = 0; k < ${#COL_NAMES[@]}; k++))
    do
        read -r -p "Enter ${COL_NAMES[$k]} (${COL_TYPES[$k]}): " value
        # datatype checkk
        validate_value "${COL_TYPES[$k]}" "$value" || return 1

        # pk checkk
        if (( k + 1 == PK_INDEX )); then
            if cut -d'|' -f"$PK_INDEX" "$TABLE_PATH/data" | grep -Fxq -- "$value"; then
                echo "Error: primary key already exists."
                return 1
            fi
        fi
        record="${record}${record:+|}${value}"
    done
    echo "$record" >> "$TABLE_PATH/data"
    echo "Record inserted successfully."
}

