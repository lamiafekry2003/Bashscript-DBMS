drop_table()
{
    check_connection || return 1
    ask_table || return 1

    gui_confirm "Drop table <b>$TABLE_NAME</b> and all of its records?\n\nThis cannot be undone." || {
        gui_info "Drop cancelled."
        return 1
    }

    rm -r -- "$CURRENT_DB/$TABLE_NAME"
    gui_info "Table <b>$TABLE_NAME</b> was dropped."
}
