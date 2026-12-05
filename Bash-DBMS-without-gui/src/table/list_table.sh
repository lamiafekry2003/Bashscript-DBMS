list_tables()
{
    check_connection || return 1

    echo "Tables:"
    local found=0

    for table in "$CURRENT_DB"/*
    do
        if [[ -d "$table" ]]; then
            echo "- $(basename "$table")"
            found=1
        fi
    done

    if [[ $found -eq 0 ]]; then
        echo "No tables found."
    fi
}
