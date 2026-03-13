#!/usr/bin/env bash
# File: cfagard_backend/docker/start.sh
set -euo pipefail

export POSTGRES_DB="${POSTGRES_DB:-cfagard}"
export POSTGRES_USER="${POSTGRES_USER:-cfagard}"
export POSTGRES_PASSWORD="${POSTGRES_PASSWORD:-cfagard}"
export POSTGRES_HOST="${POSTGRES_HOST:-127.0.0.1}"
export POSTGRES_PORT="${POSTGRES_PORT:-5432}"
export REDIS_URL="${REDIS_URL:-redis://127.0.0.1:6379/1}"

PGDATA="${PGDATA:-/var/lib/postgresql/data}"
mkdir -p "$PGDATA"
chown -R postgres:postgres "$PGDATA"

PG_BIN_DIR="$(dirname "$(find /usr/lib/postgresql -type f -name initdb | sort | tail -n1)")"
if [[ -z "${PG_BIN_DIR}" || "${PG_BIN_DIR}" == "." ]]; then
  echo "PostgreSQL binaries not found"
  exit 1
fi
export PATH="${PG_BIN_DIR}:$PATH"

if [[ ! -s "$PGDATA/PG_VERSION" ]]; then
  su postgres -c "initdb -D '$PGDATA'"
fi

su postgres -c "pg_ctl -D '$PGDATA' -o \"-c listen_addresses='127.0.0.1' -p ${POSTGRES_PORT}\" -w start"

su postgres -c "psql -v ON_ERROR_STOP=1 --username postgres <<SQL
DO
\$\$
BEGIN
   IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = '${POSTGRES_USER}') THEN
      CREATE ROLE ${POSTGRES_USER} LOGIN PASSWORD '${POSTGRES_PASSWORD}';
   END IF;
END
\$\$;
SQL"

su postgres -c "psql -v ON_ERROR_STOP=1 --username postgres <<SQL
SELECT 'CREATE DATABASE ${POSTGRES_DB} OWNER ${POSTGRES_USER}'
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = '${POSTGRES_DB}')
\\gexec
SQL"

redis-server --save '' --appendonly no --daemonize yes

python manage.py migrate --noinput

exec gunicorn cfagard_backend.wsgi:application --bind 0.0.0.0:8000
