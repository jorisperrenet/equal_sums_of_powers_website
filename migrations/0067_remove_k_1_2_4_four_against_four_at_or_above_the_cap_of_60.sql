-- The cap of ((k=1,2,4), 4, 4) was lowered from 100 to 60 (migration 0066), and ((k=2,4; +-1), 4, 4)
-- takes the same cap. This removes the solutions of those two cells with a term of 60 or more, all
-- from the family search of 2 January 2027 and credited to Joris Perrenet: 99 of ((k=1,2,4), 4, 4)
-- from migration 0058 and 77 of ((k=2,4; +-1), 4, 4) from migration 0057. None is linked to a
-- resource. The triggers take them out of the counts.

DELETE FROM multigrades
WHERE left_count = 4 AND right_count = 4
  AND max_term >= 60
  AND exponents IN (',1,2,4,', ',1s,2,4,')
  AND (id LIKE 'family-20270102-p%' OR id LIKE 'family-20270102-s%')
  AND contributor_id = (SELECT id FROM contributors WHERE name = 'Joris Perrenet');
