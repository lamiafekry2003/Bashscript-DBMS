database_menu()
{
    local db_label
    local choice

    db_label=$(basename "$CURRENT_DB")

    while true
    do
        collect_tables

        choice=$(gui_menu \
            "$(gui_header "$db_label" "Database workspace - ${#TABLE_LIST[@]} table(s)")" \
            "$SCRIPT_DIR/src/theme/cat.png" "Open!go-next:0" "Disconnect!go-previous:1" \
            document-new "Create Table" "Define columns, types, and a primary key" \
            x-office-spreadsheet "List Tables" "Browse tables in this database" \
            user-trash "Drop Table" "Permanently remove a table" \
            list-add "Insert Record" "Add a new row" \
            edit-find "Select Records" "Search and view rows" \
            edit-delete "Delete Records" "Remove rows that match a condition" \
            accessories-text-editor "Update Records" "Change values in matching rows")

        case $? in
            1|252)
                return
                ;;
            0)
                choice="${choice%%|}"
                choice="${choice//$'\n'/}"
                case "$choice" in
                    "Create Table")      create_table ;;
                    "List Tables")       list_tables ;;
                    "Drop Table")        drop_table ;;
                    "Insert Record")     insert_record ;;
                    "Select Records")    select_record ;;
                    "Delete Records")    delete_record ;;
                    "Update Records")    update_record ;;
                esac
                ;;
        esac
    done
}
