#!/bin/sh
set -eu
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
MYSQL_BIN=${MYSQL_BIN:-/usr/local/mysql/bin/mysql}
MYSQLADMIN_BIN=${MYSQLADMIN_BIN:-/usr/local/mysql/bin/mysqladmin}
MYSQL_SOCKET=${MYSQL_SOCKET:-/tmp/mysql.sock}
MYSQL_USER=${MYSQL_USER:-root}
RESULT_DIR="$SCRIPT_DIR/results"
OUTPUT_PATH="$RESULT_DIR/experiment_output.txt"
VERIFY_PATH="$RESULT_DIR/verification.txt"
mkdir -p "$RESULT_DIR"
if [ -n "${MYSQL_PASSWORD:-}" ]; then export MYSQL_PWD=$MYSQL_PASSWORD; fi
set -- --no-defaults --protocol=SOCKET "--socket=$MYSQL_SOCKET" "--user=$MYSQL_USER"
if ! "$MYSQLADMIN_BIN" "$@" ping >/dev/null 2>&1; then
  echo "MySQL 服务不可用：socket=$MYSQL_SOCKET user=$MYSQL_USER" >&2
  echo "请先启动 MySQL Server，或通过 MYSQL_SOCKET/MYSQL_USER/MYSQL_PASSWORD 指定连接。" >&2
  exit 2
fi
{
  echo "Experiment 1 SQL execution record"
  "$MYSQL_BIN" "$@" --batch --raw -e "SELECT VERSION() mysql_version,CURRENT_USER() current_user,NOW() executed_at;"
  for sql_file in "$SCRIPT_DIR"/sql/*.sql; do
    echo; echo "===== $(basename "$sql_file") ====="
    "$MYSQL_BIN" "$@" --batch --raw --verbose < "$sql_file"
  done
} > "$OUTPUT_PATH" 2>&1
"$MYSQL_BIN" "$@" --batch --raw --skip-column-names < "$SCRIPT_DIR/verify.sql" > "$VERIFY_PATH"
if awk 'NF >= 3 && $2 != $3 { bad=1 } END { exit bad }' "$VERIFY_PATH"; then
  echo "ALL CHECKS PASSED"
  echo "Execution log: $OUTPUT_PATH"
  echo "Verification log: $VERIFY_PATH"
else
  echo "VERIFICATION FAILED" >&2; cat "$VERIFY_PATH" >&2; exit 1
fi
