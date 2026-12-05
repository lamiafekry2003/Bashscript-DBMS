connect_database()
{
    local db_name

    collect_databases

    if [[ ${#DB_LIST[@]} -eq 0 ]]
    then
        gui_error "No databases found.\nCreate a database first."
        return 1
    fi

    db_name=$(gui_pick_one "Select a database to connect:" "Database" "${DB_LIST[@]}") || return 1

    if ! is_valid_name "$db_name" || [[ ! -d "$DATABASES_DIR/$db_name" ]]
    then
        gui_error "Database does not exist."
        return 1
    fi

    CURRENT_DB="$DATABASES_DIR/$db_name"
    return 0
}
