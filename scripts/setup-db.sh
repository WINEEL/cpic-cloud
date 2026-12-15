#!/usr/bin/env bash
# Creates (or re-creates) the `cpic` database, its app user and the demo data.
# Usage:  scripts/setup-db.sh            (uses: mysql -u root)
#         scripts/setup-db.sh -p         (any extra arguments are passed to mysql, e.g. -p for a password prompt)
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"

MYSQL="$(command -v mysql || true)"
if [[ -z "$MYSQL" ]] && command -v brew >/dev/null; then
  MYSQL="$(brew --prefix mysql@8.4 2>/dev/null)/bin/mysql"
fi
[[ -x "$MYSQL" ]] || { echo "mysql client not found. Install MySQL 8.4 (see README)." >&2; exit 1; }

echo "This drops and re-creates the 'cpic' database."
"$MYSQL" -u "${MYSQL_ADMIN_USER:-root}" "$@" < "$ROOT/database/schema.sql"
"$MYSQL" -u "${MYSQL_ADMIN_USER:-root}" "$@" < "$ROOT/database/seed.sql"
echo "Database ready."
