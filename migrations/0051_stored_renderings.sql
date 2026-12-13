-- Rendered research pages are stored, so that a visit does not typeset the
-- page again. Rendering a long note (hundreds of formulas, 2 MB of HTML) on
-- every request exceeded the Worker's CPU limit (Cloudflare error 1102).
--
-- post_renderings holds the HTML of a revision in pieces (a D1 value may not
-- exceed 2 MB): part 'html' (the text), 'sources', 'further', and 'meta' (a
-- small JSON with the headings and the description). `version` is the
-- renderer version (RENDER_VERSION in src/lib/render-core.ts); rows of an
-- older version are ignored and replaced.
--
-- The title and teaser shown in lists are short and live on the revision.

CREATE TABLE IF NOT EXISTS post_renderings (
	revision_id INTEGER NOT NULL REFERENCES post_revisions(id),
	part TEXT NOT NULL CHECK (part IN ('html', 'sources', 'further', 'meta')),
	seq INTEGER NOT NULL,
	version INTEGER NOT NULL,
	chunk TEXT NOT NULL,
	PRIMARY KEY (revision_id, part, seq)
);

ALTER TABLE post_revisions ADD COLUMN title_html TEXT;
ALTER TABLE post_revisions ADD COLUMN excerpt_html TEXT;
ALTER TABLE post_revisions ADD COLUMN render_version INTEGER;
