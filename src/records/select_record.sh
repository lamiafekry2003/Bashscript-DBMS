select_record()
{
    check_connection || return 1
    ask_table || return 1

    # ---- choose columns ----
    echo "Columns:"
    for ((k = 0; k < ${#COL_NAMES[@]}; k++))
    do
        echo "$((k + 1)). ${COL_NAMES[$k]}"
    done

    read -r -p "Column numbers separated by space (Enter = all): " input

    local cols=""
    local header=""
    local selected_cols=()

    if [[ -z "$input" ]]; then
        for ((k = 1; k <= ${#COL_NAMES[@]}; k++)); do input="$input $k"; done
    fi

    for n in $input
    do
        if [[ ! "$n" =~ ^[0-9]+$ ]] || (( n < 1 || n > ${#COL_NAMES[@]} )); then
            echo "Error: invalid column number."
            return 1
        fi
    # Check for duplicate columns
    for existing in "${selected_cols[@]}"
    do
        if [[ "$existing" == "$n" ]]; then
            echo "Error: duplicate column selection."
            return 1
        fi
    done
    # Store selected column
    selected_cols+=("$n")
    # Build columns and header
        cols="${cols}${cols:+,}${n}"
        header="${header}${header:+|}${COL_NAMES[$((n - 1))]}"
    done

    # ---- optional WHERE ----
    COND_IDX=0
    COND_OP=""
    COND_VAL=""
    COND_TYPE=""

    read -r -p "Use WHERE? (y/n): " use_where

    case "$use_where" in
    y|Y)
        ask_condition || return 1
        ;;
    n|N)
        ;;
    *)
        echo "Error: enter y or n."
        return 1
        ;;
    esac

    # ---- get rows (awk) ----
     # ----Check if data file exists ----
    if [[ ! -f "$TABLE_PATH/data" ]]; then
     echo "Error: data file not found."
     return 1
    fi
    rows=$(awk -F'|' -v cols="$cols" -v i="$COND_IDX" -v op="$COND_OP" -v v="$COND_VAL" -v t="$COND_TYPE" \
        "$AWK_MATCH"'
        BEGIN { n = split(cols, c, ",") }
        {
            if (i > 0 && !matches($i, op, v, t)) next
            line = ""
            for (k = 1; k <= n; k++) line = line (k > 1 ? "|" : "") $(c[k])
            print line
        }' "$TABLE_PATH/data")

    if [[ -z "$rows" ]]; then
        echo "No records found."
        return
    fi

    # ---- print as a nice table (header + separator + rows) ----
    echo
    printf "%s\n%s\n" "$header" "$rows" | awk -F'|' '
    {
        for (i = 1; i <= NF; i++) {
            cell[NR, i] = $i
            if (length($i) > width[i]) width[i] = length($i)
        }
        if (NF > cols) cols = NF
        total = NR
    }
    END {
        for (r = 1; r <= total; r++) {
            line = ""
            for (i = 1; i <= cols; i++) line = line sprintf("%-" width[i] "s   ", cell[r, i])
            print line
            if (r == 1) {
                sep = line
                gsub(/[^ ]/, "-", sep)
                print sep
            }
        }
    }'
    echo
    echo "($(echo "$rows" | wc -l) row(s))"
}
