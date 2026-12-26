#!/bin/bash
# simuler.sh [secondes] [force] : trois sortes de joueurs, trois processus chacun
cd "$(dirname "$0")/.."; T=$(mktemp -d)
for q in presse humain malin; do for g in 1 2 3; do timeout 58 godot --headless -s outils/simuler.gd -- $q 400 $g ${1:-20} $2 > $T/${q}_$g 2>&1 & done; done; wait
python3 - $T <<'P'
import json,glob,sys; E=set()
for q in ('presse','humain','malin'):
    A={k:{} for k in 'jglp'}; B={};C={};n=0;tg=0
    for f in glob.glob(f'{sys.argv[1]}/{q}_*'):
        for l in open(f):
            if l.startswith('BRUT'):
                d=json.loads(l[5:]); n+=d['n']; tg=max(tg,d['tg'])
                for z in 'jglp':
                    for k,v in d[z].items(): A[z][int(k)]=A[z].get(int(k),0)+v
                for k,v in d['b'].items(): B.setdefault(int(k),[]).extend(v)
                for k,v in d['c'].items(): C.setdefault(int(k),[]).extend(v)
            elif 'rror' in l and l not in E: E.add(l); print(q,l.strip()[:150])
    med=lambda l: sorted(l)[len(l)//2]
    print(q,n,'ascensions, génération max',tg,'ms'); print('  ',' '.join(f"{k//2+1}.{k%2+1}:{100*A['g'].get(k,0)//A['j'][k]}%" for k in sorted(A['j'])))
    if q!='presse': print('   1er coup',' '.join(f"{100*A['p'].get(k,0)//A['j'][k]}" for k in sorted(A['j'])),'| lucarne',' '.join(f"{100*A['l'].get(k,0)//A['j'][k]}" for k in sorted(A['j'])))
    if q=='malin' or sys.argv[-1]=='x': print('   meilleur médian',' '.join(str(med(B[k])) for k in sorted(B)),'| cible',' '.join(str(med(C[k])) for k in sorted(C)))
P
rm -r $T
