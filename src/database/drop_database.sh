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

        case "$confirm" in
        y|Y)
            rm -r -- "$DATABASES_DIR/$db_name"
            echo "Database deleted."
            ;;
        n|N)
            echo "Cancelled."
            ;;
        *)
            echo "Invalid choice. Please enter y or n."
            ;;
    esac
} 
