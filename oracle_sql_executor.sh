#!/bin/bash

# Oracle database connection details
DB_USER="ILES"
DB_PASS="landspwd"
DB_CONNECT_STRING="localhost:1521/iles_yin"

# Check if sqlplus is available
if ! command -v sqlplus &> /dev/null; then
    echo "Error: sqlplus command not found"
    exit 1
fi

# Count .sql files first
sql_files=(*.sql)
if [[ ! -f "${sql_files[0]}" ]]; then
    echo "No .sql files found in current directory"
    exit 0
fi

# Loop through all .sql files
for sql_file in *.sql; do
    if [ -f "$sql_file" ]; then
        echo "Executing SQL script: $sql_file"

        sqlplus -S "$DB_USER/$DB_PASS@$DB_CONNECT_STRING" <<EOF
@$sql_file
COMMIT;
EXIT;
EOF

        if [ $? -eq 0 ]; then
            echo "✓ Successfully executed $sql_file"
        else
            echo "✗ Error executing $sql_file"
        fi
        echo "---"
    fi
done

echo "All SQL scripts processed."
