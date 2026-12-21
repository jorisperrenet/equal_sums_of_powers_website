import glob,json,os,re,sys,math
D=sys.argv[1]; DL=D+'/downloads/'
def canon(t): return tuple(sorted(t,key=lambda v:(abs(v),v)))
def M(t): return max(abs(v) for v in t)
def key(t): return tuple(sorted((abs(v) for v in t),reverse=True))+t
# ---------- load brute force
bf={}
def add(d,n,t):
    t=canon(t); assert sum(v**3 for v in t)==n,(n,t); d.setdefault(n,set()).add(t)
for l in open(D+'/bf_small.txt'):
    n,x,y,z=map(int,l.split()); add(bf,n,(x,y,z))
BOUND=120
for d,hi in [('bf_out',2000000),('bf_out2',5000000),('bf_out3',10000000)]:
    if d!='bf_out' and not os.path.exists(D+'/'+d+'/DONE'): break
    for f in glob.glob(D+'/'+d+'/p*.txt'):
        for l in open(f):
            s,a,b,c=map(int,l.split())
            if b==c: continue
            if s>0: add(bf,s,(a,b,-c))
            else: add(bf,-s,(-a,-b,c))
    BOUND=hi
print('brute-force bound',BOUND)
# ---------- literature lists
H={};J={};B={}
for l in open(DL+'huisman_x/anc/sumofthreecubes_20160426.txt'):
    p=l.split()
    if len(p)==4 and re.fullmatch(r'\d+',p[0]): add(H,int(p[0]),tuple(map(int,p[1:])))
for l in open(DL+'jahnel_list.txt'):
    p=l.split()
    if len(p)==5 and re.fullmatch(r'\d+',p[0]): add(J,int(p[0]),tuple(map(int,p[1:4])))
for f,tag in [('bernstein_19990726.txt','1999'),('bernstein_19990801.txt','1999'),('bernstein_20010729.txt','2001')]:
    for l in open(DL+f):
        p=l.split(); n,x,y,z=map(int,p[:4])
        if n<0: n,x,y,z=-n,-x,-y,-z
        t=canon((x,y,z)); assert sum(v**3 for v in t)==n
        B.setdefault((n,t),tag) if tag=='2001' else B.__setitem__((n,t),min(B.get((n,t),'1999'),'1999'))
Mi={}
for f in ['matb0111.htm','matb0112.htm']:
    for l in open(DL+'mishima/'+f,encoding='latin-1'):
        m=re.match(r'\s*(\d{4}) : (?:[^:]*: )?(-?\d+) , (-?\d+) , (-?\d+)',l)
        if m:
            n=int(m.group(1)); t=canon(tuple(int(m.group(i)) for i in (2,3,4)))
            assert sum(v**3 for v in t)==n,(n,t); Mi[n]=t
print('lists: Huisman',sum(map(len,H.values())),'Jahnel',sum(map(len,J.values())),'Bernstein',len(B),'Mishima',len(Mi))
# ---------- cross-checks
iscube=lambda n: round(n**(1/3))**3==n
special=lambda n: iscube(n) or (n%2==0 and iscube(n//2))
miss=[(n,t) for n in bf if n<1000 and not special(n) for t in bf[n] if t not in H.get(n,())]
print('brute-force sols (n<1000, non-cube, non-2cube) missing from Huisman list:',len(miss),miss[:5])
missH=[(n,t) for n in H for t in H[n] if M(t)<=BOUND and t not in bf.get(n,())]
print('Huisman sols <=bound missing from brute force:',len(missH),missH[:5])
print('Jahnel not in Huisman:',sum(1 for n in J for t in J[n] if t not in H.get(n,())))
mm=[(n,Mi[n]) for n in Mi if n<=2500 and min(bf[n],key=key)!=Mi[n]]
print('Mishima entries (1000..2500) differing from brute-force minimum:',len(mm),mm[:8])
# ---------- pool
TOM={}
for n,v in json.load(open(D+'/tomita145.json')).items():
    for t in v: TOM.setdefault(int(n),set()).add(canon(tuple(t)))
TSM={}
for n,v in json.load(open(D+'/tomita_smallest.json')).items():
    for t in v: TSM.setdefault(int(n),set()).add(canon(tuple(t)))
pool={}
for src in (TOM,TSM):
    for n in src:
        if 1<=n<=2500: pool.setdefault(n,set()).update(src[n])
for src in (bf,H):
    for n in src:
        if 1<=n<=2500: pool.setdefault(n,set()).update(src[n])
U={'wiki':'https://en.wikipedia.org/wiki/Sums_of_three_cubes','bern':'https://cr.yp.to/threecubes.html',
 'mw':'https://doi.org/10.1112/jlms/s1-30.1.101','gls':'https://doi.org/10.1090/S0025-5718-1964-0175843-9',
 'koy94':'https://doi.org/10.2307/2153554','kts':'https://doi.org/10.1090/S0025-5718-97-00830-2',
 'visser':'https://warwick.ac.uk/fac/sci/maths/people/staff/visser/sumsofthreecubes.pdf',
 'hlr':'https://doi.org/10.1090/S0025-5718-1993-1202610-5','cv':'https://doi.org/10.1090/conm/166/01628',
 'beck':'https://doi.org/10.1090/S0025-5718-07-01947-3','ej':'https://wwwuser.gwdguser.de/~jjahnel/Arbeiten/Liste/threecubes_20070419.txt',
 'hui':'https://arxiv.org/abs/1604.07746','b33':'https://arxiv.org/abs/1903.04284','bs':'https://arxiv.org/abs/2007.01209',
 'mish':'http://www.asahi-net.or.jp/~KC2H-MSM/mathland/math04/cube01.htm','b99':'https://cr.yp.to/threecubes/19990801','b01':'https://cr.yp.to/threecubes/20010729',
 'talk':'https://en.wikipedia.org/wiki/Talk:Sums_of_three_cubes'}
INF=' Attribution of this particular triple is inferred: it is the smallest known solution for this n, and D. J. Bernstein\'s literature summary names this author as first to publish a solution for n.'
named={ # (n, canonical terms) -> credit, year, url, note
 (3,canon((4,4,-5))):(None,None,U['wiki'],'Classical solution, already quoted by Mordell in 1953; discoverer not documented. Rediscovered by every computer search since Miller and Woollett (1955).'),
 (3,canon((569936821221962380720,-569936821113563493509,-472715493453327032))):('Booker and Sutherland',2019,U['bs'],'Third known solution of 3, answering Mordell\'s 1953 question; found September 2019 on Charity Engine, published PNAS 2021.'),
 (2,canon((1214928,3480205,-3528875))):('Heath-Brown, Lioen and te Riele',1993,U['hlr'],'First solution of 2 not in the parametric family (1+6c^3, 1-6c^3, -6c^2); Math. Comp. 61 (1993).'),
 (2,canon((37404275617,-25282289375,-33071554596))):('Bernstein',2001,U['b01'],'Second non-parametric solution of 2; appears in D. J. Bernstein\'s list of 29 July 2001 (Elkies\'s method).'),
 (2,canon((3737830626090,1490220318001,-3815176160999))):(None,None,U['wiki'],'Third non-parametric solution of 2 as listed on Wikipedia; the discoverer could not be documented (Wikipedia cites Heath-Brown-Lioen-te Riele 1993, whose abstract mentions only the first one).'),
 (39,canon((117367,134476,-159380))):('Heath-Brown, Lioen and te Riele',1991,U['hlr'],'First solution for 39; found 1991 according to Bernstein\'s summary (Visser\'s timeline says March 1992), published Math. Comp. 61 (1993).'),
 (84,canon((41639611,-41531726,-8241191))):('Conn and Vaserstein',1992,U['cv'],'First solution for 84; found July 1992 (per Visser\'s timeline), published Contemp. Math. 166 (1994).'),
 (75,canon((4381159,435203083,-435203231))):('Bremner',1995,U['bern'],'First solution for 75; A. Bremner, On sums of three cubes, CMS Conf. Proc. 15 (1995); found 1993-94. Also found by Koyama, Tsuruoka and Sekigawa (1997).'),
 (110,canon((109938919,16540290030,-16540291649))):('Lukes',1995,U['bern'],'First solution for 110; R. F. Lukes, 1995 (per Bernstein\'s summary and Visser\'s timeline, Sep 1995).'),
 (30,canon((-283059965,-2218888517,2220422932))):('Beck, Pine, Tarrant and Yarbrough Jensen',1999,U['beck'],'First solution for 30; found July 1999, published Math. Comp. 76 (2007). Found independently by D. J. Bernstein in 1999 with Elkies\'s method.'),
 (30,canon((3982933876681,-636600549515,-3977505554546))):('Elsenhans and Jahnel',2007,U['ej'],'Second solution for 30; list dated 19 April 2007, paper Math. Comp. 78 (2009).'),
 (52,canon((60702901317,23961292454,-61922712865))):('Beck, Pine, Tarrant and Yarbrough Jensen',2000,U['beck'],'First solution for 52; found February 2000 (per Visser\'s timeline), published Math. Comp. 76 (2007).'),
 (74,canon((-284650292555885,66229832190556,283450105697727))):('Huisman',2016,U['hui'],'First solution for 74.'),
 (33,canon((8866128975287528,-8778405442862239,-2736111468807040))):('Booker',2019,U['b33'],'First solution for 33; Res. Number Theory 5 (2019).'),
 (795,canon((-14219049725358227,14197965759741571,2337348783323923))):('Booker',2019,U['b33'],'First solution for 795, found in the same computation as 33.'),
 (42,canon((-80538738812075974,80435758145817515,12602123297335631))):('Booker and Sutherland',2019,U['bs'],'First solution for 42; found September 2019 on Charity Engine, published PNAS 2021.'),
 (165,canon((-385495523231271884,383344975542639445,98422560467622814))):('Booker and Sutherland',2019,U['bs'],'First solution for 165; found 2019 on Charity Engine, published PNAS 2021.'),
 (906,canon((-74924259395610397,72054089679353378,35961979615356503))):('Booker and Sutherland',2019,U['bs'],'First solution for 906; found 2019 on Charity Engine, published PNAS 2021.'),
 (579,canon((143075750505019222645,-143070303858622169975,-6941531883806363291))):('Booker and Sutherland',2021,U['bs'],'First solution for 579; found January 2021 on Charity Engine.'),
 (192,canon((2642071652785051,-2641770614653715,-184725770857094))):(None,None,U['talk'],'Primitive solution of 192 added to Wikipedia in November 2026 by user JeffreyBanks, who states he found it on 13 Nov 2026; unpublished and tagged citation-needed there, so no credit is assigned. Arithmetic verified here. Beyond the 10^15 bound of Huisman\'s list.'),
}
inferred={600:('Bremner',1995,' Also found by Koyama, Tsuruoka and Sekigawa (1997).'),435:('Lukes',1995,' Also found by Koyama, Tsuruoka and Sekigawa (1997).'),
 478:('Jagy',1995,' Reported in Koyama, Tsuruoka and Sekigawa (1997) as found by W. Jagy in 1995; Sutherland\'s timeline also names Lukes.'),
 501:('Koyama, Tsuruoka and Sekigawa',1997,''),912:('Koyama, Tsuruoka and Sekigawa',1997,'')}
def family(n,t):
    if iscube(n):
        s=round(n**(1/3))
        if all(v%s==0 for v in t):
            u=sorted(v//s for v in t)
            for b in range(-60,61):
                if b and sorted((9*b**4,3*b-9*b**4,1-9*b**3))==u: return ('Mahler',1936,'Member (b=%d, scaled by %d) of Mahler\'s parametric family (9b^4, 3b-9b^4, 1-9b^3) for 1; small cases were known earlier.'%(b,s))
    if n%2==0 and iscube(n//2):
        s=round((n//2)**(1/3))
        if all(v%s==0 for v in t):
            u=sorted(v//s for v in t)
            for c in range(-200,201):
                if c and sorted((1+6*c**3,1-6*c**3,-6*c*c))==u: return ('Verebrusov',1908,'Member (c=%d, scaled by %d) of the parametric family (1+6c^3, 1-6c^3, -6c^2) for 2 (Verebrusov 1908, quoted by Mordell 1942).'%(c,s))
    return None
def credit(n,t,is_min):
    m=M(t)
    if (n,t) in named: return named[(n,t)]
    if m<=3: return ('trivial',None,None,'')
    fam=family(n,t)
    if fam: return (fam[0],fam[1],U['wiki'],fam[2])
    if is_min and n in inferred:
        c,y,x=inferred[n]; return (c,y,U['bern'],INF.strip()+x)
    if n<=100 and m<=3200: return ('Miller and Woollett',1955,U['mw'],'Within the range of the EDSAC search of Miller and Woollett (n <= 100, max|term| <= 3200; J. London Math. Soc. 30, 1955).')
    if n<=999 and special(n):
        return (None,None,None,'n is a cube or twice a cube and this solution is not in the Mahler/Verebrusov parametric families; such n are excluded from the published lists (Bernstein, Elsenhans-Jahnel, Huisman) and coverage by the early searches could not be verified. Computed here by brute force (complete for max|term| <= %d).'%BOUND)
    if n<=999:
        if m<=65536: return ('Gardiner, Lazarus and Stein',1964,U['gls'],'Within the range of the search of Gardiner, Lazarus and Stein (n < 1000, max|term| <= 2^16; Math. Comp. 18, 1964).')
        if m<=2097151: return ('Koyama',1994,U['koy94'],'Within the range of Koyama\'s tables (n <= 1000, max|term| <= 2^21-1; Math. Comp. 62, 1994).')
        if m<=3414387: return ('Koyama',1995,U['visser'],'Within the range of Koyama\'s extended search (n <= 1000, max|term| <= 3414387, March 1995), as reported in Visser\'s and Sutherland\'s timelines.')
        if m<=20000000: return ('Koyama, Tsuruoka and Sekigawa',1997,U['kts'],'Within the range of Koyama, Tsuruoka and Sekigawa (n < 1000, max|term| <= 2*10^7; Math. Comp. 66, 1997); Elkies (1996) independently covered max|term| <= 10^7.')
        if (n,t) in B:
            y=int(B[(n,t)]); return ('Bernstein',y,U['b99'] if y==1999 else U['b01'],'Listed in D. J. Bernstein\'s %d threecubes list (Elkies\'s method); no earlier individual discoverer documented.'%y)
        if t in J.get(n,()): return ('Elsenhans and Jahnel',2007,U['ej'],'New in the Elsenhans-Jahnel list of 19 April 2007 (search bound 10^14; paper Math. Comp. 78, 2009); not in Bernstein\'s 1999/2001 lists.')
        if t in H.get(n,()): return ('Huisman',2016,U['hui'],'New in Huisman\'s 2016 list (search bound 10^15).')
    if n>=1000:
        if t in TOM.get(n,()): return ('Tomita or Stevenson',2019,'http://www.maroon.dti.ne.jp/fermat/dioph145e.html','Among the new solutions on Seiji Tomita\'s page (lattice reduction, 2014 and 2019), which also includes solutions sent by Frank A. Stevenson on 23 March 2019; the page does not say which rows are whose.')
        if Mi.get(n)==t: return ('Mishima',None,U['mish'],'Listed in Hisanori Mishima\'s table of smallest solutions (1 <= n <= 10000, |z| <= 10^6); the table is undated (page last modified 2008) and an earlier source cannot be excluded.')
        extra=(' It lies within the stated range of Mishima\'s search (|z| <= 10^6) but is not printed in his table'+(', which gives one solution per n.' if n in Mi else ', which is blank for this n (one of six gaps found in that table).')) if m<=10**6 else ''
        return (None,None,None,'No published source located for n > 1000 at this size. Computed by brute force for this dataset (complete for max|term| <= %d).'%BOUND+extra)
    return (None,None,None,'Source not documented.')
rows=[];excl=[]
ok=[n for n in range(1,2501) if n%9 not in (4,5)]
notable={}
for (n,t) in named: notable.setdefault(n,[]).append(t)
for n in ok:
    cand=sorted(pool.get(n,()),key=key)
    two0=[(0,0,round(n**(1/3)))] if iscube(n) else []
    for t in two0: excl.append({'n':n,'terms':[str(v) for v in t],'reason':'two zero terms (0 and -0 cancel); n is a perfect cube'})
    cand=[t for t in cand if t not in two0]
    chosen=list(cand)
    for t in notable.get(n,[]):
        if t not in chosen: chosen.append(t)
    chosen.sort(key=key)
    for i,t in enumerate(chosen):
        assert sum(v**3 for v in t)==n and len(t)==3
        assert t[0]+t[1]!=0 and t[0]+t[2]!=0 and t[1]+t[2]!=0
        g=math.gcd(math.gcd(abs(t[0]),abs(t[1])),abs(t[2]))
        c,y,u,note=credit(n,t,cand and t==cand[0])
        if g>1 and c is None and (n,t) not in named:
            n0=n//g**3; t0=canon(tuple(v//g for v in t))
            c,y,u,note0=credit(n0,t0,False)
            note=('Non-primitive: %d times the solution (%s) of %d, whose credit is used here. '%(g,', '.join(map(str,t0)),n0)+note0).strip()
        elif g>1: note=(note+' Non-primitive: gcd of terms is %d.'%g).strip()
        if n<1000 and not special(n) and M(t)>BOUND and t in H.get(n,()): pass
        if c is None and 'credit' not in note.lower(): note=(note+' Credit left null: first discoverer not documented.').strip()
        rows.append({'n':n,'terms':[str(v) for v in t],'credit':c,'year':y,'source_url':u,'note':note})
with open(D+'/solutions_all.jsonl','w') as f:
    for r in rows: f.write(json.dumps(r,ensure_ascii=False)+'\n')
with open(D+'/excluded_two_zeros_all.jsonl','w') as f:
    for r in excl: f.write(json.dumps(r)+'\n')
cov=sorted(set(r['n'] for r in rows)); unc=[n for n in ok if n not in cov]
print('eligible N',len(ok),'covered',len(cov),'rows',len(rows),'with credit',sum(1 for r in rows if r['credit']),'excluded two-zero rows',len(excl))
print('uncovered <1000',[n for n in unc if n<1000]); print('uncovered >=1000',len([n for n in unc if n>=1000]),[n for n in unc if n>=1000])
from collections import Counter
print(Counter((r['credit'],r['year']) for r in rows).most_common())
print('N with <3 rows:',sum(1 for n,c in Counter(r['n'] for r in rows).items() if c<3))
