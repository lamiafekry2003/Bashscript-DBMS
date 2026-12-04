drop_database()
{
    local db_name

    collect_databases

    if [[ ${#DB_LIST[@]} -eq 0 ]]
    then
        gui_error "No databases found."
        return 1
    fi

    db_name=$(gui_pick_one "Select a database to delete:" "Database" "${DB_LIST[@]}") || return 1

    if ! is_valid_name "$db_name" || [[ ! -d "$DATABASES_DIR/$db_name" ]]
    then
        gui_error "Database does not exist."
        return 1
    fi

    gui_confirm "Delete database <b>$db_name</b> and all of its tables?\n\nThis cannot be undone." || {
        gui_info "Delete cancelled."
        return 1
    }

    rm -r -- "$DATABASES_DIR/$db_name"
    gui_info "Database <b>$db_name</b> was deleted."
}
