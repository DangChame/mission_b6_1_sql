#!/bin/bash
# DB를 새로 만들고 쿼리 15개를 차례로 실행해 results/ 에 저장한다.
set -e
cd "$(dirname "$0")"
DB=library.db
rm -f "$DB" results/*.txt
sqlite3 -bail "$DB" < sql/01_schema.sql
sqlite3 -bail "$DB" < sql/02_data.sql

for n in 01 02 03 04 05 06 07 08 09 10 11 12 13 14 15; do
    # [Qnn] 표시부터 다음 표시 전까지가 쿼리 하나
    query=$(awk -v tag="[Q$n]" '/^-- \[Q/ { on = index($0, tag) > 0 } on' sql/03_queries.sql)
    {
        echo "$query"
        echo
        echo "----- 실행 결과 -----"
        printf 'PRAGMA foreign_keys = ON;\n%s\n' "$query" | sqlite3 -bail -header -column "$DB"
    } > "results/q$n.txt"
    cat "results/q$n.txt"
    echo
done

# 없는 회원(999)을 참조하면 막혀야 한다
bad="INSERT INTO rental (member_id, book_id, rented_at, due_at, status) VALUES (999, 1, '2026-12-22', '2027-01-05', 'rented');"
echo "$bad" > results/fk_check.txt
if printf 'PRAGMA foreign_keys = ON;\n%s\n' "$bad" | sqlite3 -bail "$DB" >> results/fk_check.txt 2>&1; then
    echo "FK가 동작하지 않음" >&2
    exit 1
fi
cat results/fk_check.txt
