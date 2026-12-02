drop_database()
{
    read -r -p "Enter database name: " db_name

    if ! is_valid_name "$db_name"; then
        echo "Error: invalid database name."
        return 1
    fi

    if [[ ! -d "$DATABASES_DIR/$db_name" ]]; then
        echo "Error: database does not exist."
        return 1
    fi

    read -r -p "Are you sure you want to delete '$db_name'? (y/n): " confirm

    if [[ "$confirm" == "y"  "$confirm" == "Y" ]]; then
    if rm -r -- "$DATABASES_DIR/$db_name"; then
        echo "Database deleted."
    else
        echo "Error: failed to delete database."
    fi

elif [[ "$confirm" == "n"  "$confirm" == "N" ]]; then
    echo "Cancelled."

else
    echo "Invalid choice. Please enter y or n."
fi
} 
