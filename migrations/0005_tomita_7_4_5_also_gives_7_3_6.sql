-- Tomita's (7, 4, 5) family (from Choudhry's theorem) also gives (7, 3, 6), a
-- category that had no family: for an odd power a negative term moves to the
-- other side, and in two intervals of the parameter the terms fall three against
-- six. Nothing about the identity is new; only this range of the parameter had
-- not been recorded. Checked in exact arithmetic at 80 rational values of the
-- parameter in the two intervals: 80 distinct primitive solutions, each with nine
-- distinct terms. One row is added to the shapes of the existing page.

INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
SELECT id, ',7,', 3, 6, NULL, NULL,
  'For $R<a^7<Q/2$ the terms $a^7-P$, $2a^7-Q$ and $2a^7-S$ are negative and move across, and the identity reads
$$(a^7+P)^7+(2a^7+Q)^7+(S-2a^7)^7=(a^7+R)^7+(a^7-R)^7+(2a^7+S)^7+(Ta)^7+(P-a^7)^7+(Q-2a^7)^7.$$
For $S/2<a^7<P$ only $a^7-P$ is negative:
$$(a^7+P)^7+(2a^7+Q)^7+(2a^7-Q)^7=(a^7+R)^7+(a^7-R)^7+(2a^7+S)^7+(2a^7-S)^7+(Ta)^7+(P-a^7)^7.$$
The parameter $a$ is rational, so each interval holds infinitely many values, and different values give different primitive solutions. The intervals are about $5.034\cdot10^{32}<a<5.318\cdot10^{32}$ and $5.322\cdot10^{32}<a<5.486\cdot10^{32}$; the terms have about 230 digits.'
FROM posts
WHERE slug = 'family-tomita-7-4-5-choudhry-theorem'
  AND NOT EXISTS (
    SELECT 1 FROM parameterization_shapes s
    WHERE s.post_id = posts.id AND s.powers = ',7,' AND s.left_count = 3 AND s.right_count = 6
  );
