-- Two additions that cut the rows the site reads. No data is changed.
--
-- 1. stored_results keeps finished results that every page needs (the list of
--    categories, the shapes of the families, the groups of the Multigrade
--    page) as one row each. The site's cache is one cache per Cloudflare data
--    center, and such a list was read in full again in each of them: two
--    thousand rows where one will do (src/lib/server/cache.ts). `name` is the
--    result, `stamp` the version of the code and the data it was computed
--    for; a newer result replaces the row, so the table stays small. Nothing
--    here is data of the archive: emptying the table only costs a recompute.
--
-- 2. An index on multigrade_powers by power, numbers of terms and list of
--    powers. A cell of the grid on the Multigrade page (?k=2,3&shape=9,10)
--    read every solution of one power, thousands of rows, to list the few
--    with those numbers of terms, and a pick with few solutions (?k=6,8,9)
--    did the same. The page knows from its counts which groups a pick has,
--    and with the index it reads the rows of those groups only. The index
--    holds what the page reads from the row, so the table itself is not
--    read. It costs one more row written for each power of a multigrade added.

CREATE TABLE IF NOT EXISTS stored_results (
  name TEXT PRIMARY KEY,
  stamp TEXT NOT NULL,
  value TEXT NOT NULL
) WITHOUT ROWID;

CREATE INDEX IF NOT EXISTS multigrade_powers_by_shape
  ON multigrade_powers(power, left_count, right_count, powers, max_term, discovered_at, id,
                       exponent, source);
