main_menu()
{
    local choice

    while true
    do
        collect_databases

        choice=$(gui_menu \
            "$(gui_header "USFDBMS" "Database management workspace - ${#DB_LIST[@]} database(s)")" \
            "$SCRIPT_DIR/src/theme/cat.png" "Open!go-next:0" "Exit!application-exit:1" \
            document-new "Create Database" "Start a new database" \
            drive-multidisk "List Databases" "Browse saved databases" \
            folder-open "Connect to Database" "Open a database and manage its tables" \
            user-trash "Drop Database" "Permanently remove a database" \
            application-exit "Exit" "Close USFDBMS")

        case $? in
            1|252)
                exit 0
                ;;
            0)
                choice="${choice%%|}"
                choice="${choice//$'\n'/}"
                case "$choice" in
                    "Create Database")
                        create_database
                        ;;
                    "List Databases")
                        list_database
                        ;;
                    "Connect to Database")
                        if connect_database
                        then
                            database_menu
                            CURRENT_DB=""
                        fi
                        ;;
                    "Drop Database")
                        drop_database
                        ;;
                    "Exit")
                        exit 0
                        ;;
                esac
                ;;
        esac
    done
}
