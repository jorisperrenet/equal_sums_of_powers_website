-- Research section: notes (wiki articles), news posts and open problems,
-- written by invited editors. Purely additive: five new tables.
--
--   editors          one row per invited editor; only a SHA-256 hash of the
--                    access token is stored. Revoking sets revoked_at.
--   posts            a note, news post or open problem. `state` controls
--                    visibility: draft (editors only), pending (public
--                    submission awaiting approval), published.
--   post_revisions   every save is a new row and is never changed, so each
--                    post has a complete public history. posts.current_revision_id
--                    points at the one shown.
--   post_categories  optional links from a post to archive categories.
--   post_files       attached source code, stored as text and never executed.
--
-- Size limits are enforced here as well as in the application.

CREATE TABLE editors (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL UNIQUE CHECK (length(name) BETWEEN 2 AND 80),
  token_hash TEXT NOT NULL UNIQUE CHECK (length(token_hash) = 64),
  role TEXT NOT NULL DEFAULT 'editor' CHECK (role IN ('editor', 'admin')),
  email TEXT,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  revoked_at TEXT
);

CREATE TABLE posts (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  slug TEXT NOT NULL UNIQUE CHECK (length(slug) BETWEEN 3 AND 80 AND slug NOT GLOB '*[^a-z0-9-]*'),
  kind TEXT NOT NULL CHECK (kind IN ('note', 'news', 'problem')),
  state TEXT NOT NULL DEFAULT 'draft' CHECK (state IN ('draft', 'pending', 'published')),
  problem_status TEXT CHECK (problem_status IN ('open', 'partial', 'solved')),
  submitted_by TEXT CHECK (submitted_by IS NULL OR length(submitted_by) <= 80),
  current_revision_id INTEGER,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  published_at TEXT
);

CREATE INDEX posts_by_kind_state ON posts(kind, state, published_at DESC);

CREATE TABLE post_revisions (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  post_id INTEGER NOT NULL REFERENCES posts(id) ON DELETE CASCADE,
  editor_id INTEGER REFERENCES editors(id),
  author_name TEXT NOT NULL CHECK (length(author_name) BETWEEN 2 AND 80),
  title TEXT NOT NULL CHECK (length(title) BETWEEN 3 AND 200),
  body TEXT NOT NULL CHECK (length(body) <= 200000),
  sources TEXT NOT NULL DEFAULT '' CHECK (length(sources) <= 50000),
  further TEXT NOT NULL DEFAULT '' CHECK (length(further) <= 50000),
  comment TEXT NOT NULL DEFAULT '' CHECK (length(comment) <= 300),
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX post_revisions_by_post ON post_revisions(post_id, id DESC);

CREATE TABLE post_categories (
  post_id INTEGER NOT NULL REFERENCES posts(id) ON DELETE CASCADE,
  category_id TEXT NOT NULL REFERENCES categories(id) ON DELETE CASCADE,
  PRIMARY KEY (post_id, category_id)
);

CREATE INDEX post_categories_by_category ON post_categories(category_id);

CREATE TABLE post_files (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  post_id INTEGER NOT NULL REFERENCES posts(id) ON DELETE CASCADE,
  filename TEXT NOT NULL CHECK (length(filename) BETWEEN 1 AND 120 AND filename NOT GLOB '*[^A-Za-z0-9._-]*'),
  content TEXT NOT NULL CHECK (length(content) <= 1000000),
  editor_id INTEGER REFERENCES editors(id),
  author_name TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  removed_at TEXT
);

CREATE INDEX post_files_by_post ON post_files(post_id);
