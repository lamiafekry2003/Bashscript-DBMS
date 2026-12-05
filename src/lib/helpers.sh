# this file contain chk_conn(db) & collect_db_and_tables & retrieve metadata-choose condition 
check_connection()
{
    if [[ -z "$CURRENT_DB" ]]; then
        gui_error "Connect to a database first."
        return 1
    fi
}

collect_databases()
{
    DB_LIST=()
    local db

    for db in "$DATABASES_DIR"/*
    do
        if [[ -d "$db" ]]; then
            DB_LIST+=("$(basename "$db")")
        fi
    done
}

collect_tables()
{
    TABLE_LIST=()
    local table

    for table in "$CURRENT_DB"/*
    do
        if [[ -d "$table" ]]; then
            TABLE_LIST+=("$(basename "$table")")
        fi
    done
}


load_table_metadata()
{
    TABLE_NAME="$1"
    TABLE_PATH="$CURRENT_DB/$TABLE_NAME"
    COL_NAMES=()
    COL_TYPES=()
    PK_INDEX=0
    local n=0
    local name
    local type
    local key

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

ask_table() # retrieve table name from collect taable then use load_tsble_metadata
{
    collect_tables

    if [[ ${#TABLE_LIST[@]} -eq 0 ]]; then
        gui_error "This database has no tables yet."
        return 1
    fi

    TABLE_NAME=$(gui_pick_one "Choose a table:" "Table" "${TABLE_LIST[@]}") || return 1

    if [[ ! -d "$CURRENT_DB/$TABLE_NAME" ]]; then
        gui_error "Table does not exist."
        return 1
    fi

    load_table_metadata "$TABLE_NAME"
}


ask_condition()
{
    local col_items
    local chosen
    local cname
    local op_items
    local op_label
    local k

  
    col_items=$(IFS='@'; echo "${COL_NAMES[*]}")

 
    chosen=$(yad_window --form --width=460 \
        --text="Which column do you want to use?" \
        --separator=$'\n' \
        --item-separator="@" \
        --field="Column:CB" "$col_items" \
        --button="Next!gtk-ok:0" \
        --button="Cancel!gtk-cancel:1") || return 1

    cname=$(echo "$chosen" | sed -n '1p')
    cname="${cname%%|}"

    COND_IDX=0
    for ((k = 0; k < ${#COL_NAMES[@]}; k++))
    do
        if [[ "${COL_NAMES[$k]}" == "$cname" ]]; then
            COND_IDX=$((k + 1))
            COND_TYPE="${COL_TYPES[$k]}"
        fi
    done

    if [[ $COND_IDX -eq 0 ]]; then
        gui_error "Column does not exist."
        return 1
    fi

    if [[ "$COND_TYPE" == "VARCHAR" ]]; then
        op_items="equals@not equals"
    else
        op_items="equals@not equals@greater than@less than@greater or equal@less or equal"
    fi

   
    if [[ "$COND_TYPE" == "DATE" ]]; then
        chosen=$(yad_window --form --width=460 \
            --date-format=%Y-%m-%d \
            --text="Condition for <b>$cname</b> ($COND_TYPE)" \
            --separator=$'\n' \
            --item-separator="@" \
            --field="Operator:CB" "$op_items" \
            --field="Value:DT" "" \
            --button="OK!gtk-ok:0" \
            --button="Cancel!gtk-cancel:1") || return 1
    else
        chosen=$(yad_window --form --width=460 \
            --text="Condition for <b>$cname</b> ($COND_TYPE)" \
            --separator=$'\n' \
            --item-separator="@" \
            --field="Operator:CB" "$op_items" \
            --field="Value:" "" \
            --button="OK!gtk-ok:0" \
            --button="Cancel!gtk-cancel:1") || return 1
    fi


    op_label=$(echo "$chosen" | sed -n '1p')
    COND_VAL=$(echo "$chosen" | sed -n '2p')
    COND_OP=$(operator_from_label "$op_label")

    if [[ -z "$COND_OP" ]]; then
        gui_error "Invalid operator."
        return 1
    fi

    gui_validate_value "$COND_TYPE" "$COND_VAL" || return 1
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
