create_database()
{
    local db_name

    db_name=$(gui_entry "Enter a name for the new database.\nUse letters, numbers, and underscore.\nThe name must start with a letter." \
        "Database name") || return 1

    if ! is_valid_name "$db_name"
    then
        gui_error "Invalid name.\nUse letters, numbers, and _ only.\nIt must start with a letter."
        return 1
    fi

    if [[ -e "$DATABASES_DIR/$db_name" ]]
    then
        gui_error "Database <b>$db_name</b> already exists."
        return 1
    fi

    mkdir -- "$DATABASES_DIR/$db_name"
    gui_info "Database <b>$db_name</b> was created successfully."
}
