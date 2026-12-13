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

Create and verify the migration locally with:

```sh
npx wrangler d1 migrations create manifold descriptive_name
npm run db:migrate:local
npm run check:database
```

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
