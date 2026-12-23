# Equal Sums of Like Powers

A public, machine-verified archive built with SvelteKit, Tailwind CSS, Cloudflare Workers,
and D1. The production site is available at <https://powersums.jorisperrenet.com>.

## Local development

```sh
npm install
npm run dev
```

`npm run dev` applies any missing local migrations before starting Vite. The migrations create the
normalized schema and import the verified reference tables.

Inspect the local database with:

```sh
npx wrangler d1 execute manifold --local --command "SELECT * FROM submissions LIMIT 20"
```

Local development uses a database under `.wrangler/`; it never connects to or changes the
production database.

## Contributing

Create a branch, make and test the change locally, and open a pull request.

## Database migrations

To propose an edit to the database, create a new migration in `migrations/` and include it in your
pull request. Do not edit a migration that has already been applied. The migration will be reviewed
and applied after the pull request is approved.

The first migration, `0001_baseline.sql`, is the whole schema as it stood on 23 December 2026; the
migrations before it were applied and collapsed into it. It holds no data: a fresh local database is
empty until `npm run db:pull` copies production into it (which needs access to the Cloudflare
account). Comments in the code that name a migration by an older number refer to one of those.

Create and verify the migration locally with:

```sh
npx wrangler d1 migrations create manifold descriptive_name
npm run db:migrate:local
npm run check:database
npm run db:describe
```

`npm run db:describe` replays the migrations into an empty database and writes what they add up to:
[`database/schema.sql`](database/schema.sql), every table with its indexes and triggers, and
[`database/README.md`](database/README.md), which lists for each kind of change the triggers it
fires and the tables they write. Read those two files, not the migrations, to see what the database
does; commit them with the migration. `npm run db:describe -- --check` fails when they are out of date.

### Importing many solutions

A migration that inserts solutions goes through the triggers row by row, and Cloudflare counts every
row they read and write. Measured on 500 rows of `(3, 3; N)` in local D1 (23 December 2026):

| How the rows are inserted                                              | Rows read per solution | Rows written per solution |
| ---------------------------------------------------------------------- | ---------------------- | ------------------------- |
| Terms only; triggers fill in `max_term` and `identity_key`             | 76                     | 27                        |
| With `max_term`, `identity_key` and the date as stored (`…T00:00:00Z`) | 35                     | 16                        |
| The same, counted once after the rows (see below)                      | 16                     | 11                        |

So an import should carry the derived columns in its rows: `max_term` as `maxTermKey` gives it
(`src/lib/terms.ts`) and `identity_key` as the site computes it (`src/lib/identity.ts`). Each one
left out makes a trigger write the row again.

For a large import the counting can be done once. Set `deferred_bookkeeping.active` to 1 before the
insert and back to 0 after it (migration 0088), then add the inserted rows to
`categories.submission_count`, `power_versions`, `target_coverage` and, for solutions that hold for
lower powers, `multigrade_groups`, and raise `site_version`. `npm run check:database` compares every
one of these with the solutions afterwards, so run it before the migration is applied anywhere else.

`scripts/generate-solution-import.mjs` writes such migrations from a file of verified solutions (one
JSON object per line, as in `to-contribute/multigrades/solutions.jsonl`): it computes every stored
value with the site's own functions, leaves out what the Multigrade page does not take or the local
database already has, and cuts the import into parts that each stay well below a day's limit of
rows written.

Valid public submissions are recomputed with exact `BigInt` arithmetic, checked for primitivity, deduplicated, and inserted automatically.

Triggers maintain the derived data that keeps page loads cheap: `categories.submission_count`,
`submissions.max_term`, canonical `discovered_at` timestamps, and the `target_coverage` table.
Migrations only need to insert, update, or delete submissions; `npm run check:database` verifies
that the derived data still matches.

## Quality checks

```sh
npm run check
npm test
npm run lint
```

## Research section

`/research/` holds notes on the theory, news posts and open problems, written in Markdown (with
`$…$` formulas) by invited editors. Every save is a revision, and each page has a public history.
Anyone can submit an open problem; it appears after an editor approves it.

Editors sign in with an access token. Only a hash of the token is stored.

```sh
npm run editor -- create "Name"            # local database
npm run editor -- create "Name" --remote   # production
npm run editor -- revoke "Name" --remote
npm run editor -- list --remote
```

The token is printed once; send it to the editor privately. Notes must list their sources and
credits before they can be published.

### Importing pages from Markdown files

Pages can also be written as Markdown files and loaded in bulk, for a first set of pages or for corrections to many
pages at once:

```sh
npm run research:import -- drafts/ --author "Name" --comment "What changed"            # local database
npm run research:import -- drafts/ --author "Name" --comment "What changed" --remote   # production
```

Each file starts with a front matter block (`title`, `slug`, optionally `categories` and, for problems, `asked_by`),
followed by the text and the optional sections `===SOURCES===` and `===FURTHER===`. A new page is created as a draft
(`--publish` publishes it); an existing page keeps its state and gets a new revision in its history; a file that
matches the page's current text changes nothing. `--kind news` or `--kind problem` sets the kind of new pages.

### Stored renderings

Typesetting a long note takes far more CPU time than a Cloudflare Worker may use per request, so every research page
is typeset once per version and stored in the database (`post_renderings`, migration 0051); visits read the stored
HTML. `npm run research:import` stores the pages it loads; a page edited on the site is typeset on its first visit.
After a change to the renderer (`src/lib/markdown.ts`), raise `RENDER_VERSION` in `src/lib/render-core.ts`, deploy,
and run `npm run research:render -- --remote` so that all pages are stored again.

### Search engines

Research pages carry article data, breadcrumbs and a last-modified date in the sitemap; archive categories are marked
as datasets with their CSV download; every identity also has a plain-text form (`422481^4 = …; terms 422481, …`) for
search engines and screen readers. When a page is published or edited, or results are added, the site notifies the
search engines that take part in IndexNow (Bing and others; Google does not) from `src/lib/server/indexnow.ts`. The
key file in `static/` is public by design and must stay in place.

### Notifications

Every change sends an email to the site owner: a research page created, edited, published, unpublished or restored, a
file attached or removed, an open problem submitted, and results or search claims added to the archive
(`src/lib/server/notify.ts`). Editors are not emailed. Sending happens after the response; if it fails, the change
still goes through and the error is logged.

Setup, once:

1. In the Cloudflare dashboard, enable Email Routing for `jorisperrenet.com` and add and verify the address that
   should receive the notifications as a destination address.
2. Store that address as a secret (it is not in the repository): `npx wrangler secret put NOTIFY_TO`.
3. Deploy. The sender is `NOTIFY_FROM` in `wrangler.jsonc`.

Without the secret nothing is sent.
