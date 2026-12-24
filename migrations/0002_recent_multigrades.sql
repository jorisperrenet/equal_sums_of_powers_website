-- Recent Results lists the newest multigrades without a category beside the
-- newest solutions of categories. This index gives the 30 newest multigrades
-- without reading the table: 30 rows read where it was every row twice.

CREATE INDEX multigrades_by_date ON multigrades(discovered_at DESC, id DESC);
