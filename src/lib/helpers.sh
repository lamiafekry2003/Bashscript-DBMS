# Make sure the user is connected to a database
check_connection()
{
    if [[ -z "$CURRENT_DB" ]]; then
        echo "Error: connect to a database first."
        return 1
    fi
}
