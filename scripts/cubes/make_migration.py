import json, sys, collections
S, out_path, mode = sys.argv[1], sys.argv[2], sys.argv[3]   # mode: smallest | rest | rest2
import gzip, os
# In the repository the solutions come with their credits already assigned
# (solutions.json.gz, written by this script's 'dump' mode from the working
# data); the steps that assign them are then skipped.
FINAL = os.path.join(S, 'solutions.json.gz')
PRECREDITED = os.path.exists(FINAL)
rows = json.load(gzip.open(FINAL, 'rt')) if PRECREDITED else json.load(open(S + '/normalised.json'))
q = lambda t: "'" + t.replace("'", "''") + "'"

NAMES = {
 'Gardiner, Lazarus and Stein': 'V. L. Gardiner, R. B. Lazarus and P. R. Stein',
 'Miller and Woollett': 'J. C. P. Miller and M. F. C. Woollett',
 'Koyama': 'Kenji Koyama',
 'Koyama, Tsuruoka and Sekigawa': 'Kenji Koyama, Yukio Tsuruoka and Hiroshi Sekigawa',
 'Bernstein': 'D. J. Bernstein',
 'Elsenhans and Jahnel': 'Andreas-Stephan Elsenhans and Jörg Jahnel',
 'Huisman': 'Sander G. Huisman',
 'Booker': 'Andrew R. Booker',
 'Booker and Sutherland': 'Andrew R. Booker and Andrew V. Sutherland',
 'Heath-Brown, Lioen and te Riele': 'D. R. Heath-Brown, W. M. Lioen and H. J. J. te Riele',
 'Beck, Pine, Tarrant and Yarbrough Jensen': 'Michael Beck, Eric Pine, Wayne Tarrant and Kim Yarbrough Jensen',
 'Conn and Vaserstein': 'W. Conn and L. N. Vaserstein',
 # Lukes and Jagy as D. J. Bernstein's summary writes them; Bremner as he is
 # already named in the archive; every other name as on the paper (Crossref),
 # on Wikipedia or on the author's own page.
 'Bremner': 'Andrew Bremner', 'Lukes': 'R. F. Lukes', 'Jagy': 'W. Jagy',
 'Mahler': 'Kurt Mahler', 'Verebrusov': 'A. S. Verebrusov', 'Mishima': 'Hisanori Mishima',
 'trivial': 'Joris Perrenet', None: 'Unknown', 'Centrinia': 'Centrinia', 'archive search': 'Joris Perrenet',
 'Tomita or Stevenson': 'Seiji Tomita or Frank A. Stevenson', 'Jeffrey Banks': 'Jeffrey Banks',
}
TITLES = {
 'https://doi.org/10.1090/S0025-5718-1964-0175843-9': 'Gardiner, Lazarus and Stein, Solutions of the Diophantine equation x^3 + y^3 = z^3 - d, Math. Comp. 18 (1964)',
 'http://www.asahi-net.or.jp/~KC2H-MSM/mathland/math04/cube01.htm': 'Hisanori Mishima, n = x^3 + y^3 + z^3: table of smallest solutions',
 'https://doi.org/10.1112/jlms/s1-30.1.101': 'Miller and Woollett, Solutions of the Diophantine equation x^3 + y^3 + z^3 = k, J. London Math. Soc. 30 (1955)',
 'https://doi.org/10.2307/2153554': 'Koyama, Tables of solutions of the Diophantine equation x^3 + y^3 + z^3 = n, Math. Comp. 62 (1994)',
 'https://cr.yp.to/threecubes/19990801': 'D. J. Bernstein, threecubes: list of solutions (1 August 1999)',
 'https://wwwuser.gwdguser.de/~jjahnel/Arbeiten/Liste/threecubes_20070419.txt': 'Elsenhans and Jahnel, List of solutions of x^3 + y^3 + z^3 = n for n < 1000 (19 April 2007)',
 'https://cr.yp.to/threecubes/20010729': 'D. J. Bernstein, threecubes: list of solutions (29 July 2001)',
 'https://doi.org/10.1090/S0025-5718-97-00830-2': 'Koyama, Tsuruoka and Sekigawa, On searching for solutions of the Diophantine equation x^3 + y^3 + z^3 = n, Math. Comp. 66 (1997)',
 'https://en.wikipedia.org/wiki/Sums_of_three_cubes': 'Wikipedia: Sums of three cubes',
 'https://warwick.ac.uk/fac/sci/maths/people/staff/visser/sumsofthreecubes.pdf': 'Robin Visser, Sums of three cubes (slides with a timeline of the searches)',
 'https://arxiv.org/abs/1604.07746': 'Huisman, Newer sums of three cubes, arXiv:1604.07746 (2016)',
 'https://cr.yp.to/threecubes.html': 'D. J. Bernstein, threecubes',
 'https://arxiv.org/abs/2007.01209': 'Booker and Sutherland, On a question of Mordell, arXiv:2007.01209',
 'https://doi.org/10.1090/S0025-5718-1993-1202610-5': 'Heath-Brown, Lioen and te Riele, On solving the Diophantine equation x^3 + y^3 + z^3 = k on a vector computer, Math. Comp. 61 (1993)',
 'https://doi.org/10.1090/S0025-5718-07-01947-3': 'Beck, Pine, Tarrant and Yarbrough Jensen, New integer representations as the sum of three cubes, Math. Comp. 76 (2007)',
 'https://arxiv.org/abs/1903.04284': 'Booker, Cracking the problem with 33, arXiv:1903.04284',
 'https://doi.org/10.1090/conm/166/01628': 'Conn and Vaserstein, On sums of three integral cubes, Contemp. Math. 166 (1994)',
}
TITLES['http://www.maroon.dti.ne.jp/fermat/dioph145e.html'] = 'Seiji Tomita, n = x^3 + y^3 + z^3: new solutions for n up to 10000'
TITLES['https://gist.github.com/Centrinia/51789c2ebdbc74098faefc7cdf68e1a4'] = 'Centrinia, threecubes.txt: solutions of x^3 + y^3 + z^3 = k for k < 10000 (GitHub gist, September 2019)'
SKIP_SOURCES = {'https://en.wikipedia.org/wiki/Talk:Sums_of_three_cubes'}

# Notes are kept for the few rows that have a story of their own: a named first
# discovery, or a credit that is an inference. The general rules (credit to the
# earliest search covering a solution, 'Unknown' above N = 1000) are explained
# once on the category page instead of on thousands of rows.
def note_for(r):
    c, n = r['credit'], (r['note'] or '')
    if c in RANGE_CREDIT or c is None or c == 'trivial': 
        return ('Attribution inferred: ' + n.split('Attribution of this particular triple is inferred: ')[1])[:300] if 'is inferred' in n else None
    return n.replace(' Non-primitive: gcd of terms is', ' The terms share the factor')[:300] or None

# The smallest solution of each N and every row with a named first discoverer go
# first; the second and third smallest follow in a later migration.
RANGE_CREDIT = {'Centrinia','archive search','Tomita or Stevenson','Mahler','Verebrusov','Gardiner, Lazarus and Stein','Miller and Woollett','Koyama','Koyama, Tsuruoka and Sekigawa','Bernstein','Elsenhans and Jahnel','Mishima','Huisman'}
RANGE = {'Centrinia','archive search','Tomita or Stevenson','Mahler','Verebrusov','Gardiner, Lazarus and Stein','Miller and Woollett','Koyama','Koyama, Tsuruoka and Sekigawa','Bernstein','Elsenhans and Jahnel','Mishima','trivial',None,'Huisman'}
# ---- contributors and dates for rows without a documented first discoverer
import re
GIST = 'https://gist.github.com/Centrinia/51789c2ebdbc74098faefc7cdf68e1a4'
def canon(t): return tuple(sorted(t, key=lambda v: (abs(v), v)))
gist = collections.defaultdict(set); _n = None
for l in ([] if PRECREDITED else open(S + '/downloads2/centrinia.txt')):
    m = re.match(r'^(\d+) =\s*$', l)
    if m: _n = int(m.group(1)); continue
    m = re.match(r'^\s*= (-?\d+)\^3 \+ (-?\d+)\^3 \+ (-?\d+)\^3', l)
    if m and _n: gist[_n].add(canon(tuple(int(m.group(i)) for i in (1, 2, 3))))
U_MW, U_GLS, U_K94 = 'https://doi.org/10.1112/jlms/s1-30.1.101', 'https://doi.org/10.1090/S0025-5718-1964-0175843-9', 'https://doi.org/10.2307/2153554'
U_VIS, U_KTS = 'https://warwick.ac.uk/fac/sci/maths/people/staff/visser/sumsofthreecubes.pdf', 'https://doi.org/10.1090/S0025-5718-97-00830-2'
for r in ([] if PRECREDITED else rows):
    if r['credit'] == 'Mishima': r['year'] = 2008          # the table's last revision
    if r['credit'] is not None or r['note'] is None or 'Classical' in r['note'] or 'Third non-parametric' in r['note']: continue
    n, m = r['n'], int(r['max'])
    terms = canon(tuple(int(x) for x in json.loads(r['left'].replace('"', ''))))
    if n < 1000:
        # Cubes and twice cubes outside the parametric families: the same rule as
        # every other N below 1000, the earliest search whose range covers the row.
        if n <= 100 and m <= 3200: r.update(credit='Miller and Woollett', year=1955, source=U_MW)
        elif m <= 65536: r.update(credit='Gardiner, Lazarus and Stein', year=1964, source=U_GLS)
        elif m <= 2097151: r.update(credit='Koyama', year=1994, source=U_K94)
        elif m <= 3414387: r.update(credit='Koyama', year=1995, source=U_VIS)
        else: r.update(credit='Koyama, Tsuruoka and Sekigawa', year=1997, source=U_KTS)
    elif terms in gist[n]: r.update(credit='Centrinia', year=2019, source=GIST)
    else: r.update(credit='archive search', year=2026, source=None)
    r['note'] = None
by_n = collections.defaultdict(list)
for r in rows:
    # The primitive solution of 192: credited to Jeffrey Banks at the site owner's
    # direction (21 December 2026), from the statement on Wikipedia.
    if r['n'] == 192 and 'Wikipedia in November 2026' in (r['note'] or ''):
        r.update(credit='Jeffrey Banks', year=2026, source='https://en.wikipedia.org/wiki/Sums_of_three_cubes',
                 note='Reported on Wikipedia in November 2026 as found by Jeffrey Banks (13 November 2026); no published source yet. The arithmetic is verified here.')
    by_n[r['n']].append(r)
first, rest = [], []
for n in sorted(by_n):
    group = sorted(by_n[n], key=lambda r: (int(r['max']), r['left']))
    for i, r in enumerate(group):
        (first if i == 0 or r['credit'] not in RANGE else rest).append(r)
PART = 2800   # identities per later file: about 84,000 rows written, under D1's daily 100,000
rest.sort(key=lambda r: (r['n'] > 1000, int(r['max']) > 10**6, r['n'], int(r['max'])))
parts = [rest[i:i+PART] for i in range(0, len(rest), PART)]
if mode == 'count': print(len(first), len(rest), len(parts)); sys.exit()
if mode == 'dump': json.dump(rows, gzip.open(out_path, 'wt'), separators=(',', ':')); sys.exit()
chosen = first if mode == 'smallest' else parts[int(mode)]
table = 'import_cubes_' + ('first' if mode == 'smallest' else 'part')

CATEGORY_REFERENCES = '''
-- The sources of the category, for its page and the reference list.
INSERT OR IGNORE INTO resources (title, url) VALUES
''' + (',' + chr(10)).join('  (' + q(t) + ', ' + q(u) + ')' for u, t in TITLES.items()) + ''';

INSERT OR IGNORE INTO category_resources (category_id, resource_id)
SELECT '3-3-n', id FROM resources WHERE url IN (
''' + (',' + chr(10)).join('  ' + q(u) for u in TITLES) + '''
);
'''

# Ids count the solutions of one N from the smallest largest term up. The tables
# list an N by date and then by id, so rows that share a date (one search or
# one list) come out in order of size without a further index.
RANK = {}
for n, group in by_n.items():
    for i, r in enumerate(sorted(group, key=lambda r: (int(r['max']), r['left']))): RANK[(n, r['left'])] = i + 1
def ident(r): return 'cubes-n%04d-%04d' % (r['n'], RANK[(r['n'], r['left'])])
vals = []
for r in chosen:
    c = r['credit']
    date = '2026-12-21T00:00:00Z' if c in ('trivial', 'archive search') else '2019-09-20T00:00:00Z' if c == 'Centrinia' else '2026-11-13T00:00:00Z' if c == 'Jeffrey Banks' else ('%d-01-01T00:00:00Z' % r['year'] if r['year'] else '0001-01-01T00:00:00Z')
    src = r['source'] if r['source'] not in SKIP_SOURCES else None
    nt = note_for(r)
    vals.append("(%s, %s, %s, %s, %s, %s, %s, %s)" % (q(ident(r)), q(NAMES[c]), q(r['left']), q(r['right']), q('Trivial') if c == 'trivial' else q('Brute force') if c == 'archive search' else 'NULL', q(date), q(nt) if nt else 'NULL', q(src) if src else 'NULL'))
assert all(len(note_for(r) or '') <= 300 for r in chosen)
chunks = [vals[i:i+150] for i in range(0, len(vals), 150)]
names = sorted({NAMES[r['credit']] for r in chosen})
urls = sorted({r['source'] for r in chosen if r['source'] and r['source'] not in SKIP_SOURCES})
for u in urls: assert u in TITLES, u
head = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'header_%s.sql' % ('smallest' if mode == 'smallest' else 'rest'))).read().replace('{ROWS}', str(len(chosen))).replace('{NS}', str(len({r['n'] for r in chosen})))
sql = head + f"""
INSERT OR IGNORE INTO contributors (name) VALUES
{', '.join('(' + q(n) + ')' for n in names)};

INSERT OR IGNORE INTO resources (title, url) VALUES
{(',' + chr(10)).join('  (' + q(TITLES[u]) + ', ' + q(u) + ')' for u in urls)};

CREATE TABLE {table} (
  id TEXT PRIMARY KEY,
  contributor TEXT NOT NULL,
  left_terms TEXT NOT NULL,
  right_terms TEXT NOT NULL,
  tool_text TEXT,
  discovered_at TEXT NOT NULL,
  date_note TEXT,
  source_url TEXT
);

""" + '\n\n'.join(f"INSERT INTO {table} VALUES\n  " + ',\n  '.join(c) + ';' for c in chunks) + f"""

INSERT OR IGNORE INTO submissions
  (id, category_id, contributor_id, left_terms, right_terms, tool_text, discovered_at, date_note)
SELECT i.id, '3-3-n', c.id, i.left_terms, i.right_terms, i.tool_text, i.discovered_at, i.date_note
FROM {table} i
JOIN contributors c ON c.name = i.contributor
WHERE NOT EXISTS (
  SELECT 1 FROM submissions s
  WHERE s.category_id = '3-3-n' AND s.left_terms = i.left_terms AND s.right_terms = i.right_terms
);

INSERT OR IGNORE INTO submission_resources (submission_id, resource_id, role)
SELECT i.id, r.id, 'source'
FROM {table} i
JOIN submissions s ON s.id = i.id
JOIN resources r ON r.url = i.source_url;

DROP TABLE {table};
""" + (CATEGORY_REFERENCES if mode == 'smallest' else '')
open(out_path, 'w').write(sql)
print(mode, len(chosen), 'rows', len({r['n'] for r in chosen}), 'N', len(sql), 'bytes', 'longest insert', max(len(',\n  '.join(c)) for c in chunks))
