"""Move the categories table to the front of a `wrangler d1 export` dump.

Migration 0028 recreated `categories`, so the export creates it after the
tables that reference it, and local D1 rejects their rows on the foreign key.
Usage: python3 scripts/reorder-d1-dump.py dump.sql > fixed.sql
"""
import sys

lines = open(sys.argv[1], encoding='utf-8').read().split('\n')
start = next(i for i, l in enumerate(lines) if l.startswith('CREATE TABLE categories'))
end = start + 1
while end < len(lines) and not lines[end].startswith(('CREATE ', 'DELETE FROM sqlite_sequence')):
    end += 1
block = lines[start:end]
rest = lines[:start] + lines[end:]
first_table = next(
    i for i, l in enumerate(rest)
    if l.startswith('CREATE TABLE') and 'd1_migrations' not in l and '_cf_' not in l
)
sys.stdout.write('\n'.join(rest[:first_table] + block + rest[first_table:]))
