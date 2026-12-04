#!/bin/zsh
# MAC ONLY. Double-click right before you copy the folder to another computer.
# Saves your current n8n "HS codes" table to n8n/hs_codes.csv
cd "$(dirname "$0")"
DB="$HOME/.n8n/database.sqlite"
ID=$(sqlite3 -readonly "$DB" "select id from data_table where name='HS codes';")
if [ -z "$ID" ]; then echo "HS codes table not found"; exit 1; fi
sqlite3 -readonly -header -csv "$DB" \
  "select pn,hs_code,description,status,source,usitc_check,added from data_table_user_$ID order by id;" > hs_codes.csv
echo "Saved $(( $(wc -l < hs_codes.csv) - 1 )) part numbers to n8n/hs_codes.csv"
