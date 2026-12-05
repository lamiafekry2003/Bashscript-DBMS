drop_table()
{
    check_connection || return 1

    read -r -p "Enter table name: " table_name

    if ! is_valid_name "$table_name" || [[ ! -d "$CURRENT_DB/$table_name" ]]; then
        echo "Error: table does not exist."
        return 1
    fi

    read -r -p "Are you sure you want to drop '$table_name'? (y/n): " confirm

    if [[ "$confirm" == "y" || "$confirm" == "Y" ]]; then
        rm -r -- "$CURRENT_DB/$table_name"
        echo "Table dropped."
    else
        echo "Cancelled."
    fi
}
