main_menu()
{
  while true
  do
    echo "================================"
        echo "       Welcome to DBMS"
        echo "================================"
        echo "1. Create Database"
        echo "2. List Databases"
        echo "3. Connect To Database"
        echo "4. Drop Database"
        echo "5. Exit"
        echo "================================"
        
        read -r -p "Enter your choice: " choice || exit 0
        case $choice in
        1) create_database ;;
        2) list_database ;;
        3) 
           if connect_database;
           then
                database_menu
                CURRENT_DB=""
           fi
           ;;
        4) drop_database ;;
        5) echo "Goodbye!"; exit 0 ;;
        *) echo "Invalid choice!" ;;
   esac
   echo
 done
}
