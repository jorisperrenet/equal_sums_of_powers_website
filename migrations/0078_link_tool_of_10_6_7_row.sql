-- A (10, 6, 7) solution was contributed on 22 December 2026 with the address of
-- a reference on this site typed into the field for the tool's name:
--   https://powersums.jorisperrenet.com/references/#reference-192
-- so the row shows that address as plain text instead of the tool. Reference 192
-- is "gpu meet in the middle" (https://github.com/cavedave/diophantine).
--
-- This links the row to that reference as its tool and clears the text. The
-- solution, its contributor and its date are untouched. It matches by the text
-- and by the address of the reference, so it does nothing on a database that
-- has no such row.

INSERT OR IGNORE INTO submission_resources (submission_id, resource_id, role)
SELECT s.id, r.id, 'tool'
FROM submissions s
JOIN resources r ON r.url = 'https://github.com/cavedave/diophantine/tree/main/equal-sums'
WHERE s.tool_text LIKE '%/references/#reference-192';

UPDATE submissions SET tool_text = NULL
WHERE tool_text LIKE '%/references/#reference-192'
  AND EXISTS (
    SELECT 1 FROM submission_resources sr
    JOIN resources r ON r.id = sr.resource_id
    WHERE sr.submission_id = submissions.id AND sr.role = 'tool'
      AND r.url = 'https://github.com/cavedave/diophantine/tree/main/equal-sums'
  );
