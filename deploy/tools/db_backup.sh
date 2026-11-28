#!/bin/bash
set -u
BK=/www/backup/db
mkdir -p "$BK"
STAMP=$(date +%Y%m%d_%H%M)
OUT="$BK/jiaoyipan_${STAMP}.sql.gz"
ERR=/tmp/dbdump_$$.err
/www/server/mysql/bin/mysqldump --defaults-file=/root/.my.cnf \
  --single-transaction --quick --routines --triggers \
  jiaoyipan 2>"$ERR" | gzip -c > "$OUT"
rc=$?
if [ $rc -ne 0 ] || [ ! -s "$OUT" ]; then
  echo "$(date '+%F %T') DB BACKUP FAILED rc=$rc $(tail -3 "$ERR" | tr '\n' ' ')"
  rm -f "$OUT"
  exit 1
fi
gzip -t "$OUT" || { echo "$(date '+%F %T') DB BACKUP GZIP TEST FAILED"; exit 1; }
SIZE=$(stat -c%s "$OUT")
if [ "$SIZE" -lt 1000000 ]; then echo "$(date '+%F %T') DB BACKUP TOO SMALL ($SIZE)"; exit 1; fi
find "$BK" -name 'jiaoyipan_*.sql.gz' -mtime +30 -delete
echo "$(date '+%F %T') DB BACKUP OK size=$SIZE file=$OUT"
