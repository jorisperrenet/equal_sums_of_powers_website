# Equal Sums of Like Powers

A public archive of the known solutions of

    a_1^k + a_2^k + ... + a_m^k = b_1^k + b_2^k + ... + b_n^k

in positive whole numbers: the solutions themselves, the infinite families that produce them, and
notes on the theory. Every solution is recomputed in exact integer arithmetic before it is listed,
and is credited to whoever found it. The site is at <https://powersums.jorisperrenet.com>.

## Contributing

Most contributions need no code and are made on the site itself.

- **A solution.** Open the page of its category, for example `(6, 3, 3)`, and choose
  "Contribute a result". Enter one equation per line, up to 100 at a time. Each line is checked in
  exact arithmetic, for a common factor and against the solutions already there, and a line that
  passes is listed at once under the name you give. Solutions that hold for several powers are
  found on the [Multigrade page](https://powersums.jorisperrenet.com/multigrade/) as well.
- **A completed search.** If you searched a category up to some bound and found nothing new, report
  it on the [Search coverage page](https://powersums.jorisperrenet.com/research/search-coverage/),
  so that others know where to continue.
- **An infinite family.** Polynomial families and families on a conic or an elliptic curve go in
  through [Add a parameterization](https://powersums.jorisperrenet.com/research/parameterizations/submit/).
  Give the identity, its source and one worked example.
- **An open problem.** Anyone can
  [submit one](https://powersums.jorisperrenet.com/research/submit-problem/); it appears after an
  editor approves it.
- **A research note.** Notes are written by invited editors, and every edit is kept in a public
  history. Open an issue if you would like to write or correct one.
- **A correction.** A wrong credit, date or source is worth reporting: open an issue with the
  page and the reference that shows it.

## Changing the code

Create a branch, make and test the change locally, and open a pull request.

```sh
npm install
npm run dev
```

The site is built with SvelteKit and Tailwind CSS and runs on Cloudflare Workers with a D1
database. Local development uses a database under `.wrangler/`; it never connects to or changes the
production database, and it starts without solutions.

Before opening a pull request, run:

```sh
npm run check
npm test
npm run lint
```

To propose a change to the database, add a new migration in `migrations/` and include it in the
pull request; do not edit a migration that has already been applied. It is reviewed and applied
after the pull request is approved. [`database/README.md`](database/README.md) and
[`database/schema.sql`](database/schema.sql) describe the tables and their triggers.

Notes on running the site are in [MAINTAINING.md](MAINTAINING.md).
