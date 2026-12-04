list_tables()
{
    check_connection || return 1
    collect_tables
    gui_show_list "Tables in this database" "Table" "${TABLE_LIST[@]}"
}
