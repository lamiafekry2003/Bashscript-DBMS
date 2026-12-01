delete_record()
{
    check_connection || return 1
    ask_table || return 1
    ask_condition || return 1

    count=$(awk -F'|' -v i="$COND_IDX" -v op="$COND_OP" -v v="$COND_VAL" -v t="$COND_TYPE" \
        "$AWK_MATCH"'matches($i, op, v, t) { n++ } END { print n + 0 }' "$TABLE_PATH/data")

    if [[ "$count" -eq 0 ]]; then
        echo "No matching records."
        return
    fi

    read -r -p "Delete $count record(s)? (y/n): " confirm

    if [[ "$confirm" != "y" && "$confirm" != "Y" ]]; then
        echo "Cancelled."
        return
    fi

    awk -F'|' -v i="$COND_IDX" -v op="$COND_OP" -v v="$COND_VAL" -v t="$COND_TYPE" \
        "$AWK_MATCH"'!matches($i, op, v, t)' "$TABLE_PATH/data" > "$TABLE_PATH/data.tmp"

    mv -- "$TABLE_PATH/data.tmp" "$TABLE_PATH/data"
    echo "$count record(s) deleted."
}

