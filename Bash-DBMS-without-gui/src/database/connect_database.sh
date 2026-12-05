connect_database()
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

    CURRENT_DB="$DATABASES_DIR/$db_name"
    echo "Connected to $db_name."
}
