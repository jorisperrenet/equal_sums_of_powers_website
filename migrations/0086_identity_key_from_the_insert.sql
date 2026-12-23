-- Fewer writes per new solution.
--
-- Every insert into submissions was followed by two updates of the same row:
-- one to store its largest term and its date in stored form (migration 0030),
-- one to store its identity key (migration 0025). Each update writes the row
-- again and every index entry that holds a changed column, and Cloudflare
-- counts each of those against the daily limit of rows written.
--
-- The site now sends all three values with the insert. The first update was
-- already skipped when they are present; this makes the second one skip too.
-- A row inserted without an identity key (an import by migration, say) gets it
-- from the trigger exactly as before.

DROP TRIGGER submissions_identity_key_after_insert;

CREATE TRIGGER submissions_identity_key_after_insert
AFTER INSERT ON submissions
WHEN NEW.identity_key IS NULL
BEGIN
  UPDATE submissions
  SET identity_key = (SELECT k.identity_key FROM submission_identity_keys k WHERE k.id = NEW.id)
  WHERE id = NEW.id;
END;
