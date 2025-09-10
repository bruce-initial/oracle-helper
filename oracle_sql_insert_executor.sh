#!/bin/bash

DB_USER="ILES"
DB_PASS="landspwd"
DB_CONNECT_STRING="localhost:1521/iles_stg"

for sql_file in *.sql; do
    if [ -f "$sql_file" ]; then
        echo "Processing: $sql_file"

        # Extract INSERT statements with better filtering
        temp_file=$(mktemp)

        # Remove comments and extract INSERT statements only
        sed 's/--.*$//' "$sql_file" | \
        awk 'BEGIN{IGNORECASE=1; stmt=""}
             {stmt=stmt " " $0}
             /;/ {
                if (match(stmt, /^[[:space:]]*INSERT[[:space:]]/)) {
                    print stmt
                }
                stmt=""
             }' > "$temp_file"

        if [ -s "$temp_file" ]; then
            echo "Executing INSERT statements:"
            cat "$temp_file"
            echo "---"

            sqlplus -S "$DB_USER/$DB_PASS@$DB_CONNECT_STRING" <<EOF
$(cat "$temp_file")
COMMIT;
EXIT;
EOF

            if [ $? -eq 0 ]; then
                echo "✓ Success: $sql_file"
            else
                echo "✗ Error: $sql_file"
            fi
        else
            echo "No INSERT statements found"
        fi

        rm -f "$temp_file"
    fi
done
