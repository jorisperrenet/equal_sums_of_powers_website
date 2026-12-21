#!/bin/sh
# Replace the local D1 database with a copy of production.
# Production is only read (wrangler d1 export); nothing remote is changed.
# Run it in an interactive terminal so wrangler can use your login.
set -eu

cd "$(dirname "$0")/.."
dump="$(mktemp -t manifold-production).sql"

echo "Exporting production (read-only) to $dump"
npx wrangler d1 export manifold --remote --output "$dump"

echo "Removing the local database"
rm -rf .wrangler/state/v3/d1

echo "Loading the export into a fresh local database"
# The export creates categories after the tables that reference it; move it first.
python3 scripts/reorder-d1-dump.py "$dump" > "$dump.ordered"
# wrangler creates the empty database file; sqlite3 then loads the export,
# because wrangler refuses statements above 100 kB and the stored research
# pages (post_renderings) are longer than that.
npx wrangler d1 execute manifold --local --command "SELECT 1" > /dev/null
database="$(ls .wrangler/state/v3/d1/miniflare-D1DatabaseObject/*.sqlite | grep -v metadata | head -1)"
sqlite3 "$database" < "$dump.ordered"

echo "Applying any migrations that production does not have yet"
CI=1 npx wrangler d1 migrations apply manifold --local

rm -f "$dump" "$dump.ordered"
# Cached query results are keyed by site_version, which the new copy may reuse.
rm -rf .wrangler/state/v3/cache
echo "Local database now matches production. Restart the dev server if it is running."
