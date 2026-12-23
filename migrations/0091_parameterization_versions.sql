-- What the pages show of a parameterization changes with its grade and its
-- shapes (migration 0089), so research_version (migration 0055) rises with
-- them, as it does with the page itself. Created after the first families are
-- in (migration 0090), which raise it through their pages.

CREATE TRIGGER research_version_after_post_parameterizations_insert AFTER INSERT ON post_parameterizations
BEGIN UPDATE research_version SET version = version + 1 WHERE id = 1; END;

CREATE TRIGGER research_version_after_post_parameterizations_update AFTER UPDATE ON post_parameterizations
BEGIN UPDATE research_version SET version = version + 1 WHERE id = 1; END;

CREATE TRIGGER research_version_after_post_parameterizations_delete AFTER DELETE ON post_parameterizations
BEGIN UPDATE research_version SET version = version + 1 WHERE id = 1; END;

CREATE TRIGGER research_version_after_parameterization_shapes_insert AFTER INSERT ON parameterization_shapes
BEGIN UPDATE research_version SET version = version + 1 WHERE id = 1; END;

CREATE TRIGGER research_version_after_parameterization_shapes_update AFTER UPDATE ON parameterization_shapes
BEGIN UPDATE research_version SET version = version + 1 WHERE id = 1; END;

CREATE TRIGGER research_version_after_parameterization_shapes_delete AFTER DELETE ON parameterization_shapes
BEGIN UPDATE research_version SET version = version + 1 WHERE id = 1; END;
