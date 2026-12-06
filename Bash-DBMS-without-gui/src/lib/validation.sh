
is_valid_name()
{
    [[ "$1" =~ ^[a-zA-Z][a-zA-Z0-9_]{0,63}$ ]]
}


validate_value()
{
    local type="$1"
    local value="$2"

    if [[ -z "$value" ]]; then
        echo "Error: value cannot be empty."
        return 1
    fi

    if [[ "$value" == *"|"* ]]; then
        echo "Error: the character | is not allowed."
        return 1
    fi

    if [[ "$value" == *"\\"* ]]; then
        echo "Error: the character \\ is not allowed."
        return 1
    fi

    case "$type" in
        INT)
            if [[ ! "$value" =~ ^-?[0-9]+$ ]]; then
                echo "Error: value must be an integer."
                return 1
            fi
            ;;
        FLOAT)
            if [[ ! "$value" =~ ^-?[0-9]+(\.[0-9]+)?$ ]]; then
                echo "Error: value must be a number."
                return 1
            fi
            ;;
        DATE)
            if [[ ! "$value" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]] || ! date -d "$value" >/dev/null 2>&1; then
                echo "Error: date must be valid and in YYYY-MM-DD format."
                return 1
            fi
            ;;
    esac

    return 0
}
