database_menu()
{
    while true
    do
        echo "================================"
        echo " Database: $(basename "$CURRENT_DB")"
        echo "================================"
        echo "1. Create Table"
        echo "2. List Tables"
        echo "3. Drop Table"
        echo "4. Insert Into Table"
        echo "5. Select From Table"
        echo "6. Delete From Table"
        echo "7. Update Table"
        echo "8. Back To Main Menu"
        echo "================================"

        read -r -p "Enter your choice: " choice || return

        case $choice in
            1) create_table ;;
            2) list_tables ;;
            3) drop_table ;;
            4) insert_record ;;
            5) select_record ;;
            6) delete_record ;;
            7) update_record ;;
            8) return ;;
            *) echo "Invalid choice!" ;;
        esac

        echo
    done
}
