-- The 80 multigrades that Matej Veselovac sent on 30 December 2026 name how they were found,
-- in his words of 31 December 2026: lattice reduction, for a specific multigrade pattern and
-- a fixed radius, so not an exhaustive search. The row already carries his name and the date.

UPDATE multigrades
SET tool_text = 'Lattice reduction'
WHERE tool_text = 'Search for multigrade solutions by Matej Veselovac, sent on 30 December 2026';
