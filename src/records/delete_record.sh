delete_record()
{
    check_connection || return 1
    ask_table || return 1
    ask_condition || return 1

    local count

    count=$(awk -F'|' -v i="$COND_IDX" -v op="$COND_OP" -v v="$COND_VAL" -v t="$COND_TYPE" \
        "$AWK_MATCH"'matches($i, op, v, t) { n++ } END { print n + 0 }' "$TABLE_PATH/data")

    if [[ "$count" -eq 0 ]]
    then
        gui_info "No matching records."
        return
    fi

    gui_confirm "Delete <b>$count</b> record(s) from <b>$TABLE_NAME</b>?" || {
        gui_info "Delete cancelled."
        return
    }

    awk -F'|' -v i="$COND_IDX" -v op="$COND_OP" -v v="$COND_VAL" -v t="$COND_TYPE" \
        "$AWK_MATCH"'!matches($i, op, v, t)' "$TABLE_PATH/data" > "$TABLE_PATH/data.tmp"

    mv -- "$TABLE_PATH/data.tmp" "$TABLE_PATH/data"
    gui_info "$count record(s) deleted."
}
