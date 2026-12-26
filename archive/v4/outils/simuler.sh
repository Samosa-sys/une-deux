#!/bin/bash
# [Q="humain malin"] [G="1 2 3 4"] simuler.sh [secondes] [force] [course] [base] : trois sortes de joueurs, trois processus chacun
cd "$(dirname "$0")/.."; T=$(mktemp -d); t=${1:-20}; shift
for q in ${Q:-presse humain malin}; do for g in ${G:-1 2 3}; do timeout 58 godot --headless -s outils/simuler.gd -- $q 400 $g $t "$@" > $T/${q}_$g 2>&1 & done; done; wait
python3 - $T "$@" <<'P'
import json,glob,sys; E=set(); co='course' in sys.argv
for q in ('presse','humain','malin'):
    if not glob.glob(f'{sys.argv[1]}/{q}_*'): continue
    A={k:{} for k in 'jglp'}; B={};C={};n=0;tg=tt=ng=0;pl=[]
    for f in glob.glob(f'{sys.argv[1]}/{q}_*'):
        for l in open(f):
            if l.startswith('BRUT'):
                d=json.loads(l[5:]); n+=d['n']; tg=max(tg,d['tg']); tt+=d['tt']; ng+=d['ng']; pl+=d['pl']
                for z in 'jglp':
                    for k,v in d[z].items(): A[z][int(k)]=A[z].get(int(k),0)+v
                for k,v in d['b'].items(): B.setdefault(int(k),[]).extend(v)
                for k,v in d['c'].items(): C.setdefault(int(k),[]).extend(v)
            elif 'rror' in l and l not in E: E.add(l); print(q,l.strip()[:150])
    med=lambda l: sorted(l)[len(l)//2]; nom=(lambda k: f"{k//5+1}.{k%5+1}") if co else (lambda k: f"{k//2+1}.{k%2+1}")
    print(q,n,'parties, génération moyenne',tt//max(1,ng),'max',tg,'ms'); print('  ',' '.join(f"{nom(k)}:{100*A['g'].get(k,0)//A['j'][k]}%" for k in sorted(A['j'])))
    if q!='presse' and not co: print('   1er coup',' '.join(f"{100*A['p'].get(k,0)//A['j'][k]}" for k in sorted(A['j'])),'| lucarne',' '.join(f"{100*A['l'].get(k,0)//A['j'][k]}" for k in sorted(A['j'])))
    if q=='malin': print('   meilleur médian',' '.join(str(med(B[k])) for k in sorted(B)),'| cible',' '.join(str(med(C[k])) for k in sorted(C)))
    if pl: print('   étape atteinte',sorted(x[0]+1 for x in pl)[::max(1,len(pl)//15)],'place',sorted(x[1] for x in pl)[::max(1,len(pl)//15)])
P
rm -r $T
