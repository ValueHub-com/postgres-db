#!/bin/sh
set -e

echo "shared_preload_libraries = 'timescaledb,age'" >> "$PGDATA/postgresql.conf"
