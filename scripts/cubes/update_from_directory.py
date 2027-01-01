"""Finds what the solutions directory of sumofthreecubes.com has that the site lacks, for the
category (3, 3; N), and writes the migration that adds it.

Run from the repository root:

    python3 -I scripts/cubes/update_from_directory.py --download            # report only
    python3 -I scripts/cubes/update_from_directory.py --download --write    # and write the migration
    python3 -I scripts/cubes/update_from_directory.py                       # newest downloaded list

It reads the local D1 database only, and never touches the production one. After --write:
    npm run db:migrate:local && npm run check:database

The rules it applies:
  * every row of the list is checked in exact arithmetic;
  * N is at most 2500;
  * for N a cube or twice a cube, only terms of at most FORMULA_TARGET_MAX_DIGITS digits
    (src/lib/cube-formulas.ts);
  * a primitive solution is credited to the contributor the directory names, with the date it
    was submitted and a date note that says so;
  * a multiple gets the contributor, date and sources of the solution it is a multiple of, and
    no date note. Every multiple with N at most 2500 is added, whether the directory lists it
    or not;
  * solutions under 00Pottus00 or Pottus are credited to Jeffrey Banks.

The downloads are untrusted data: they are parsed as text and numbers, nothing in them is run.
They go to to-contribute/cubes/directory-and-lowcator/input/, which git ignores.
"""

import argparse
import csv
import datetime
import glob
import html
import json
import os
import re
import sqlite3
import subprocess
import sys
from collections import Counter, defaultdict
from math import gcd

INPUT = 'to-contribute/cubes/directory-and-lowcator/input/'
LIST_URL = 'https://sumofthreecubes.com/?scd_export=csv&scd_set=searchable&scd_group=all'
NEWS_URL = 'https://sumofthreecubes.com/whats-new/'
DIRECTORY_URL = 'https://sumofthreecubes.com/sum-of-three-cubes-solutions-list/'
DIRECTORY_TITLE = 'Sum of Three Cubes: solutions directory'
DATABASES = '.wrangler/state/v3/d1/miniflare-D1DatabaseObject/*.sqlite'
CATEGORY = '3-3-n'
TARGET_MAX = 2500
SAFE = 2**53 - 1
NOTE = ('The date it was submitted to the solutions directory of sumofthreecubes.com, '
        'which gives no date of discovery.')
CREDIT_AS = {'00Pottus00': 'Jeffrey Banks', 'Pottus': 'Jeffrey Banks'}
MONTHS = ['january', 'february', 'march', 'april', 'may', 'june', 'july', 'august',
          'september', 'october', 'november', 'december']


def canon(terms):
    return tuple(sorted(terms, key=lambda v: (-abs(v), -v)))


def content(terms):
    return gcd(gcd(abs(terms[0]), abs(terms[1])), abs(terms[2]))


def digits(terms):
    return len(str(max(abs(v) for v in terms)))


def is_cube(n):
    root = round(n ** (1 / 3))
    return any((root + d) ** 3 == n for d in (-1, 0, 1))


def in_formula_family(n):
    return is_cube(n) or (n % 2 == 0 and is_cube(n // 2))


def formula_max_digits():
    source = open('src/lib/cube-formulas.ts').read()
    return int(re.search(r'FORMULA_TARGET_MAX_DIGITS\s*=\s*(\d+)', source).group(1))


def stored(terms):
    return '[' + ','.join(f'"{v}"' if abs(v) > SAFE else str(v) for v in terms) + ']'


def stored_max(terms):
    largest = max(abs(v) for v in terms)
    return f"'{len(str(largest)):03d}:{largest}'" if largest > SAFE else str(largest)


def quote(text):
    return "'" + text.replace("'", "''") + "'"


def download(url, path):
    subprocess.run(['curl', '-sS', '--fail', '-m', '150', '-A', 'Mozilla/5.0', '-o', path, url],
                   check=True)


def newest(pattern, before=None):
    paths = sorted((p for p in glob.glob(INPUT + pattern) if p != before), key=os.path.getmtime)
    return paths[-1] if paths else None


def read_list(path):
    """The list as {(N, terms): row}; every row is checked to sum exactly."""
    rows = {}
    for row in csv.DictReader(open(path, encoding='utf-8-sig')):
        n = int(row['n'])
        terms = canon([int(row['x']), int(row['y']), int(row['z'])])
        assert sum(v**3 for v in terms) == n, f'does not sum: {row}'
        rows[(n, terms)] = row
    return rows


def read_news(path):
    """The solutions the What's New page prints, as {(N, terms): heading they stand under}."""
    text = open(path, encoding='utf-8').read()
    text = re.sub(r'<sup>\s*3\s*</sup>', '³', text)
    text = re.sub(r'<h[1-4][^>]*>(.*?)</h[1-4]>', r'\n@@\1\n', text, flags=re.S)
    text = html.unescape(re.sub(r'<(?!/?(p|li|br|div)\b)[^>]*>', '', text))
    text = re.sub(r'<[^>]*>', '\n', text).replace('−', '-').replace('–', '-')
    printed, heading = {}, ''
    for line in text.split('\n'):
        if line.startswith('@@'):
            heading = ' '.join(line[2:].split())
        for match in re.finditer(r'((?:\(\s*-?[\d,]+\s*\)\s*³\s*\+?\s*){3})=\s*([\d,]+)', line):
            terms = [int(v.replace(',', '')) for v in re.findall(r'-?\d[\d,]*', match.group(1))]
            n = int(match.group(2).replace(',', ''))
            if sum(v**3 for v in terms) == n:
                printed.setdefault((n, canon(terms)), heading)
    return printed


def read_site(database):
    """The site's solutions as {(N, terms): id}, and the last number used in the ids of each N."""
    site, last = {}, Counter()
    for identifier, left, right in database.execute(
            'SELECT id, left_terms, right_terms FROM submissions WHERE category_id = ?', (CATEGORY,)):
        n = int(json.loads(right)[0])
        site[(n, canon(int(v) for v in json.loads(left)))] = identifier
        if identifier.startswith(f'cubes-n{n:04d}-'):
            last[n] = max(last[n], int(identifier.rsplit('-', 1)[1]))
    return site, last


def multiples(key):
    n, terms = key
    k = 2
    while n > 0 and k**3 * n <= TARGET_MAX:
        yield k**3 * n, tuple(v * k for v in terms)
        k += 1


def values(rows):
    return ',\n'.join('  (' + ', '.join(r) + ')' for r in rows)


def main():
    parser = argparse.ArgumentParser(description=__doc__.split('\n\n')[0])
    parser.add_argument('--download', action='store_true',
                        help="fetch the searchable list and the What's New page first")
    parser.add_argument('--write', action='store_true', help='write the migration')
    parser.add_argument('--list', help='the list to read instead of the newest downloaded one')
    parser.add_argument('--database', help='the SQLite file to compare with instead of the local D1')
    parser.add_argument('--out', help='where to write the migration instead of migrations/')
    args = parser.parse_args()

    if args.download:
        os.makedirs(INPUT, exist_ok=True)
        stamp = datetime.datetime.now().strftime('%Y-%m-%d-%H%M')
        download(LIST_URL, f'{INPUT}sumofthreecubes-searchable-{stamp}.csv')
        download(NEWS_URL, f'{INPUT}whats-new-{stamp}.html')
    path = args.list or newest('sumofthreecubes-searchable-*.csv')
    if not path:
        sys.exit('No list found; run with --download.')
    rows = read_list(path)
    print(f'List: {path}, {len(rows)} solutions, all sum exactly.')

    previous = newest('sumofthreecubes-searchable-*.csv', before=path)
    if previous:
        old = read_list(previous)
        print(f'Since {os.path.basename(previous)}: {len(rows.keys() - old.keys())} added, '
              f'{len(old.keys() - rows.keys())} removed.')
    news_path = newest('whats-new-*.html')
    printed = read_news(news_path) if news_path else {}
    if news_path:
        print(f"What's New: {news_path}, {len(printed)} solutions printed.")

    database = sqlite3.connect(args.database or sorted(glob.glob(DATABASES))[0])
    site, last = read_site(database)
    max_digits = formula_max_digits()

    skipped = Counter()
    candidates = {}
    for key, row in rows.items():
        n, terms = key
        if key in site:
            skipped['on the site already'] += 1
        elif n < 0 or n > TARGET_MAX:
            skipped[f'N above {TARGET_MAX} or negative'] += 1
        elif in_formula_family(n) and digits(terms) > max_digits:
            skipped[f'N a cube or twice a cube, terms over {max_digits} digits'] += 1
        else:
            candidates[key] = row
    for reason, count in skipped.most_common():
        print(f'  {count:6d}  {reason}')
    print(f'  {len(candidates):6d}  missing from the site')

    # A primitive solution stands by itself. A multiple hangs under its primitive solution,
    # which must be on the site or among the primitive solutions found here.
    originals = {}  # key -> (contributor, date)
    for key, row in candidates.items():
        if content(key[1]) == 1:
            name = CREDIT_AS.get(row['Contributor'].strip(), row['Contributor'].strip())
            assert re.fullmatch(r'\d{4}-\d\d-\d\d', row['Date Submitted']), row
            originals[key] = (name, row['Date Submitted'])
    problems = []
    for key in candidates:
        g = content(key[1])
        if g > 1:
            base = (key[0] // g**3, tuple(v // g for v in key[1]))
            if base not in site and base not in originals:
                problems.append(f'  multiple without its primitive solution: {key}, {g} times {base}')

    copies = {}  # key -> key of the solution it is a multiple of
    for base in list(originals) + list(site):
        if content(base[1]) != 1:
            continue
        for key in multiples(base):
            if key in site:
                continue
            if in_formula_family(key[0]) and digits(key[1]) > max_digits:
                continue
            if base in originals or key in candidates:
                copies[key] = base
    missing_elsewhere = sum(
        1 for base in site if content(base[1]) == 1
        for key in multiples(base)
        if key not in site and key not in copies
        and not (in_formula_family(key[0]) and digits(key[1]) > max_digits))
    if missing_elsewhere:
        print(f'Note: {missing_elsewhere} multiples of solutions on the site are on neither the '
              'site nor the list; they are left alone.')

    print(f'\nTo add: {len(originals)} primitive and {len(copies)} scaled.')
    groups = defaultdict(list)
    for key, credit in originals.items():
        groups[credit].append(key)
    for (name, date), keys in sorted(groups.items()):
        print(f'  {name}, submitted {date}: N = {", ".join(str(n) for n, _ in sorted(keys))}')
        for key in sorted(keys):
            where = printed.get(key)
            print(f'    {key[0]:5d}  {key[1]}  '
                  + (f"[What's New: {where}]" if where else "[not printed on What's New]"))
    for key, base in sorted(copies.items()):
        listed = 'listed' if key in rows else 'not listed'
        print(f'  {key[0]:5d} = {round((key[0] // base[0]) ** (1 / 3))} times the solution of '
              f'{base[0]} {base[1]} ({listed} in the directory)')
    if problems:
        print('\nProblems, nothing written:')
        print('\n'.join(problems))
        sys.exit(1)
    if not originals and not copies:
        print('Nothing to add.')
        return
    if not args.write:
        print("\nCheck the credits against the What's New page, then run again with --write.")
        return

    identifiers = dict(site)
    for key in sorted(originals) + sorted(copies):
        last[key[0]] += 1
        identifiers[key] = f'cubes-n{key[0]:04d}-{last[key[0]]:04d}'
        assert identifiers[key] not in site.values()

    def row(key):
        n, terms = key
        assert sum(v**3 for v in terms) == n
        return [quote(identifiers[key]), quote(stored(terms)), quote(f'[{n}]'), stored_max(terms),
                quote(f'{",".join(map(str, terms))}={n}')]

    names = sorted({name for name, _ in originals.values()})
    dates = sorted({date for _, date in originals.values()})
    today = datetime.date.today()
    credits = '; '.join(
        f'{len(keys)} by {name}, submitted {date}' for (name, date), keys in sorted(groups.items()))
    comment = [f'-- {len(originals) + len(copies)} solutions of (3, 3; N) from the solutions '
               'directory of sumofthreecubes.com.', '--']
    if originals:
        comment += [
            f'-- {len(originals)} primitive solutions: {credits}.',
            '--   The directory names who contributed a solution and gives the date it was',
            '--   submitted, not a date of discovery. Read on '
            f'{today.day} {MONTHS[today.month - 1].capitalize()} {today.year} and checked in exact',
            '--   arithmetic.']
    if copies:
        comment += [
            f'-- {len(copies)} multiple{"s" if len(copies) != 1 else ""}, for every factor that keeps N at most {TARGET_MAX}. A multiple carries the',
            '--   contributor, date and source of the solution it is a multiple of, and no date note.']
    comment += ['--', '-- Written by scripts/cubes/update_from_directory.py.']
    sql = '\n'.join(comment) + '\n\n'
    if originals:
        sql += ''.join(f'INSERT OR IGNORE INTO contributors (name) VALUES ({quote(n)});\n' for n in names)
        sql += f"""INSERT OR IGNORE INTO resources (title, url) VALUES ({quote(DIRECTORY_TITLE)}, {quote(DIRECTORY_URL)});

INSERT OR IGNORE INTO submissions
  (id, category_id, contributor_id, left_terms, right_terms, max_term, identity_key,
   date_note, discovered_at)
SELECT v.column1, '{CATEGORY}', c.id, v.column2, v.column3, v.column4, v.column5,
       {quote(NOTE)}, v.column6
FROM (VALUES
{values([row(k) + [quote(originals[k][1] + 'T00:00:00Z'), quote(originals[k][0])] for k in sorted(originals)])}
) AS v
JOIN contributors c ON c.name = v.column7;

INSERT OR IGNORE INTO submission_resources (submission_id, resource_id, role)
SELECT v.column1, r.id, 'source'
FROM (VALUES
{values([[quote(identifiers[k])] for k in sorted(originals)])}
) AS v
JOIN resources r ON r.url = {quote(DIRECTORY_URL)}
JOIN submissions s ON s.id = v.column1;
"""
    if copies:
        copy_rows = [row(k) + [quote(identifiers[b])] for k, b in sorted(copies.items())]
        sql += f"""
INSERT OR IGNORE INTO submissions
  (id, category_id, contributor_id, left_terms, right_terms, max_term, identity_key,
   date_note, discovered_at)
SELECT v.column1, '{CATEGORY}', b.contributor_id, v.column2, v.column3, v.column4, v.column5,
       NULL, b.discovered_at
FROM (VALUES
{values(copy_rows)}
) AS v
JOIN submissions b ON b.id = v.column6;

INSERT OR IGNORE INTO submission_resources (submission_id, resource_id, role)
SELECT v.column1, sr.resource_id, sr.role
FROM (VALUES
{values([[r[0], r[5]] for r in copy_rows])}
) AS v
JOIN submissions s ON s.id = v.column1
JOIN submission_resources sr ON sr.submission_id = v.column2;
"""
    out = args.out
    if not out:
        number = max(int(os.path.basename(p)[:4]) for p in glob.glob('migrations/[0-9]*.sql')) + 1
        day = datetime.date.fromisoformat(dates[-1]) if dates else today
        out = (f'migrations/{number:04d}_solutions_from_the_three_cubes_directory_of_'
               f'{day.day}_{MONTHS[day.month - 1]}.sql')
    with open(out, 'x') as handle:
        handle.write(sql)
    print(f'\nWrote {out}. Next: npm run db:migrate:local && npm run check:database')


if __name__ == '__main__':
    main()
