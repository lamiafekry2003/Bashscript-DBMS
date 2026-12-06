
create_table()
{
    check_connection || return 1

    read -r -p "Enter table name: " table_name

    if ! is_valid_name "$table_name"; then
        echo "Error: invalid table name."
        return 1
    fi

    if [[ -e "$CURRENT_DB/$table_name" ]]; then
        echo "Error: table already exists."
        return 1
    fi

    read -r -p "Number of columns: " count

    if [[ ! "$count" =~ ^[1-9][0-9]?$ ]] || (( count > 15 )); then
        echo "Error: number of columns must be a number from 1 to 15."
        return 1
    fi

    local names=()
    local types=()

    for ((i = 1; i <= count; i++))
    do
        read -r -p "Column $i name: " cname

        if ! is_valid_name "$cname"; then
            echo "Error: invalid column name."
            return 1
        fi

        for old in "${names[@]}"
        do
            if [[ "$old" == "$cname" ]]; then
                echo "Error: duplicate column name."
                return 1
            fi
        done

        read -r -p "Column $i type (INT/FLOAT/VARCHAR/DATE): " ctype
        ctype="${ctype^^}"

        if [[ ! "$ctype" =~ ^(INT|FLOAT|VARCHAR|DATE)$ ]]; then
            echo "Error: invalid data type."
            return 1
        fi

        names+=("$cname")
        types+=("$ctype")
    done

    echo "Choose the primary key:"
    for ((i = 0; i < count; i++))
    do
        echo "$((i + 1)). ${names[$i]}"
    done

    read -r -p "Primary key number: " pk

    if [[ ! "$pk" =~ ^[1-9][0-9]*$ ]] || (( pk > count )); then
        echo "Error: invalid primary key choice."
        return 1
    fi

    # Everything is valid -> now create the files
    mkdir -- "$CURRENT_DB/$table_name"
    touch "$CURRENT_DB/$table_name/data"

    for ((i = 0; i < count; i++))
    do
        if (( i == pk - 1 )); then
            echo "${names[$i]} ${types[$i]} PRIMARY_KEY" >> "$CURRENT_DB/$table_name/metadata"
        else
            echo "${names[$i]} ${types[$i]} NONE" >> "$CURRENT_DB/$table_name/metadata"
        fi
    done

    echo "Table created successfully."
}
