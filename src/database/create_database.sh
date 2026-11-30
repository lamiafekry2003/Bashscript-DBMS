create_database()
{
     read -r -p "Enter database name: " db_name
     
     if ! is_valid_name "$db_name";
     then
     echo "Error: invalid name (letters, numbers, _ only; start with a letter)."
        return 1
    fi
    
    if [[ -e "$DATABASES_DIR/$db_name" ]]; 
    then
        echo "Error: database already exists."
        return 1
    fi
    
    mkdir -- "$DATABASES_DIR/$db_name" && echo "Database created successfully"
}
