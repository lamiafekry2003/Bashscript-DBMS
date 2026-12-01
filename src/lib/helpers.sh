
check_connection()
{
    if [[ -z "$CURRENT_DB" ]]; then
        echo "Error: connect to a database first."
        return 1
    fi
}


ask_table()
{
    read -r -p "Enter table name: " TABLE_NAME

    if ! is_valid_name "$TABLE_NAME"; then
        echo "Error: invalid table name."
        return 1
    fi

    TABLE_PATH="$CURRENT_DB/$TABLE_NAME"

    if [[ ! -d "$TABLE_PATH" ]]; then
        echo "Error: table does not exist."
        return 1
    fi

    COL_NAMES=()
    COL_TYPES=()
    PK_INDEX=0
    local n=0

    while read -r name type key
    do
        n=$((n + 1))
        COL_NAMES+=("$name")
        COL_TYPES+=("$type")
        if [[ "$key" == "PRIMARY_KEY" ]]; then
            PK_INDEX=$n
        fi
    done < "$TABLE_PATH/metadata"
}


ask_condition()
{
    echo "Columns: ${COL_NAMES[*]}"
    read -r -p "Condition column: " cname

    COND_IDX=0
    for ((k = 0; k < ${#COL_NAMES[@]}; k++))
    do
        if [[ "${COL_NAMES[$k]}" == "$cname" ]]; then
            COND_IDX=$((k + 1))
            COND_TYPE="${COL_TYPES[$k]}"
        fi
    done

    if [[ $COND_IDX -eq 0 ]]; then
        echo "Error: column does not exist."
        return 1
    fi

    
    local allowed="= != > < >= <="
    if [[ "$COND_TYPE" == "VARCHAR" ]]; then
        allowed="= !="
    fi

    read -r -p "Operator ($allowed): " COND_OP

    case " $allowed " in
        *" $COND_OP "*) ;;
        *)
            echo "Error: invalid operator."
            return 1
            ;;
    esac

    read -r -p "Value: " COND_VAL
    validate_value "$COND_TYPE" "$COND_VAL" || return 1
}


AWK_MATCH='
function matches(a, op, b, t,   x, y) {
    if (t == "INT" || t == "FLOAT") { x = a + 0; y = b + 0 }
    else                            { x = a ""; y = b "" }
    if (op == "=")  return x == y
    if (op == "!=") return x != y
    if (op == ">")  return x > y
    if (op == "<")  return x < y
    if (op == ">=") return x >= y
    if (op == "<=") return x <= y
    return 0
}
'
