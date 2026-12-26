"""Icônes vectorielles blanches, teintées dans le jeu."""
import os, math
D = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'assets/icones')
F = 'fill="#fff"'; S = lambda w=9: f'fill="none" stroke="#fff" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round"'
et = ' '.join(f'{48+(40 if i%2==0 else 17)*math.sin(i*math.pi/5):.1f},{50-(40 if i%2==0 else 17)*math.cos(i*math.pi/5):.1f}' for i in range(10))
pent = lambda r, a=0, x=48, y=48: ' '.join(f'{x+r*math.sin(a+i*2*math.pi/5):.1f},{y-r*math.cos(a+i*2*math.pi/5):.1f}' for i in range(5))
dents = ''.join(f'<rect x="41" y="6" width="14" height="20" rx="4" {F} transform="rotate({i*45} 48 48)"/>' for i in range(8))
I = {
 'tacle': f'<path d="M14 22 L40 18 L52 46 L84 58 Q92 62 90 72 L88 78 L26 78 Q16 78 16 66 Z" {F}/><g {F}><rect x="28" y="80" width="9" height="11" rx="3"/><rect x="48" y="80" width="9" height="11" rx="3"/><rect x="68" y="80" width="9" height="11" rx="3"/></g>',
 'pressing': f'<g {S(10)}><path d="M8 48 H34 M24 36 L36 48 L24 60"/><path d="M88 48 H62 M72 36 L60 48 L72 60"/><path d="M48 14 V28 M48 82 V68"/></g>',
 'faute': f'<circle cx="38" cy="56" r="26" {F}/><path d="M38 30 H84 Q90 30 90 36 V46 Q90 50 84 50 H60" {F}/><circle cx="38" cy="56" r="10" fill="#0005"/><path d="M20 14 L26 24 M38 10 V22 M56 14 L50 24" {S(7)}/>',
 'vent': f'<g {S(9)}><path d="M10 36 H56 Q70 36 70 25 Q70 15 60 15 Q52 15 51 23"/><path d="M10 52 H76 Q88 52 88 41 Q88 32 79 32"/><path d="M10 68 H52 Q64 68 64 78 Q64 87 55 87 Q48 87 47 80"/></g>',
 'poste_D': f'<path d="M48 8 L82 20 V46 Q82 74 48 90 Q14 74 14 46 V20 Z" {F}/>', 'bouclier': f'<path d="M48 8 L82 20 V46 Q82 74 48 90 Q14 74 14 46 V20 Z" {F}/>',
 'poste_M': f'<g {S(11)}><path d="M16 34 H76 M60 18 L78 34 L60 50"/><path d="M80 64 H20 M36 48 L18 64 L36 80"/></g>',
 'poste_A': f'<path d="M52 6 L20 54 H44 L36 90 L78 38 H52 Z" {F}/>',
 'piece': f'<circle cx="48" cy="48" r="40" {F}/><circle cx="48" cy="48" r="29" fill="none" stroke="#0004" stroke-width="6"/><polygon points="{pent(15)}" fill="#0004"/>',
 'etoile': f'<polygon points="{et}" {F} stroke="#fff" stroke-width="5" stroke-linejoin="round"/>',
 'ballon': f'<circle cx="48" cy="48" r="40" {F}/><polygon points="{pent(15)}" fill="#0009"/>'+''.join(f'<path d="M{48+15*math.sin(a):.1f} {48-15*math.cos(a):.1f} L{48+29*math.sin(a):.1f} {48-29*math.cos(a):.1f}" stroke="#0009" stroke-width="4"/><polygon points="{pent(10,a+math.pi,48+37*math.sin(a),48-37*math.cos(a))}" fill="#0009"/>' for a in [i*2*math.pi/5 for i in range(5)]),
 'maillot': f'<path d="M34 12 Q48 24 62 12 L88 26 L78 46 L70 42 V84 H26 V42 L18 46 L8 26 Z" {F}/>',
 'haltere': f'<g {F}><rect x="8" y="32" width="12" height="32" rx="5"/><rect x="22" y="22" width="13" height="52" rx="5"/><rect x="61" y="22" width="13" height="52" rx="5"/><rect x="76" y="32" width="12" height="32" rx="5"/><rect x="34" y="42" width="28" height="12"/></g>',
 'double': f'<rect x="12" y="10" width="44" height="60" rx="8" {S(8)}/><rect x="38" y="26" width="46" height="62" rx="8" {F}/>',
 'valise': f'<rect x="10" y="30" width="76" height="54" rx="9" {F}/><path d="M34 30 V20 Q34 14 40 14 H56 Q62 14 62 20 V30" {S(8)}/><path d="M34 57 H60 M52 48 L62 57 L52 66" stroke="#0007" stroke-width="7" fill="none" stroke-linecap="round" stroke-linejoin="round"/>',
 'reglages': f'{dents}<circle cx="48" cy="48" r="28" {F}/><circle cx="48" cy="48" r="12" fill="#0007"/>',
 'album': f'<path d="M12 18 Q32 10 46 20 V84 Q32 74 12 82 Z" {F}/><path d="M84 18 Q64 10 50 20 V84 Q64 74 84 82 Z" {F}/>',
 'defi': f'<rect x="12" y="20" width="72" height="66" rx="10" {F}/><path d="M30 10 V28 M66 10 V28" {S(8)}/><polygon points="{pent(18,0,48,58)}" fill="#0007"/>',
 'croix': f'<path d="M24 24 L72 72 M72 24 L24 72" {S(13)}/>', 'pause': f'<g {F}><rect x="24" y="20" width="17" height="56" rx="6"/><rect x="55" y="20" width="17" height="56" rx="6"/></g>',
 'changer': f'<g {S(10)}><path d="M20 40 A30 30 0 0 1 74 34 M76 16 V36 H56"/><path d="M76 56 A30 30 0 0 1 22 62 M20 80 V60 H40"/></g>',
 'gauche': f'<path d="M60 18 L28 48 L60 78" {S(13)}/>', 'droite': f'<path d="M36 18 L68 48 L36 78" {S(13)}/>', 'cadenas': f'<rect x="18" y="42" width="60" height="44" rx="9" {F}/><path d="M30 42 V30 Q30 12 48 12 Q66 12 66 30 V42" {S(9)}/>',
 # version 4 : contres, talents, objets et course
 'flamme': f'<path d="M50 6 Q56 24 70 36 Q84 50 80 66 Q74 90 48 90 Q20 90 16 64 Q14 48 28 36 Q30 48 38 50 Q34 26 50 6 Z" {F}/><path d="M48 58 Q60 68 58 76 Q56 84 48 84 Q38 84 38 74 Q38 66 48 58 Z" fill="#0005"/>',
 'masque': f'<path d="M8 32 Q48 18 88 32 Q90 60 70 66 Q56 68 48 54 Q40 68 26 66 Q6 60 8 32 Z" {F}/><ellipse cx="29" cy="45" rx="10" ry="7" fill="#000a"/><ellipse cx="67" cy="45" rx="10" ry="7" fill="#000a"/>',
 'ciseaux': f'<g {S(9)}><circle cx="24" cy="74" r="12"/><circle cx="72" cy="74" r="12"/><path d="M32 64 L68 12 M64 64 L28 12"/></g>',
 'chevrons': f'<path d="M18 48 L48 20 L78 48 M18 78 L48 50 L78 78" {S(13)}/>',
 'relais': f'<g {F}><rect x="8" y="62" width="20" height="26" rx="5"/><rect x="38" y="40" width="20" height="48" rx="5"/><rect x="68" y="16" width="20" height="72" rx="5"/></g><path d="M12 44 L44 16" {S(8)}/><path d="M28 12 H48 V32" {S(8)}/>',
 'cible': f'<circle cx="48" cy="48" r="38" {S(9)}/><circle cx="48" cy="48" r="21" {S(9)}/><circle cx="48" cy="48" r="7" {F}/>',
 'tornade': f'<g {S(10)}><path d="M12 18 H84 M20 36 H78 M30 54 H70 M40 72 H62 M48 88 H54"/></g>',
 'retour': f'<path d="M22 30 H58 A24 24 0 0 1 58 78 H26 M38 12 L20 30 L38 48" {S(12)}/>',
 'monte': f'<path d="M48 86 V16 M18 44 L48 14 L78 44" {S(14)}/>',
 'escalier': f'<path d="M8 88 V70 H30 V50 H52 V30 H74 V10 H90 V88 Z" {F}/>',
 'coeur': f'<path d="M48 86 Q8 58 8 34 Q8 12 28 12 Q42 12 48 26 Q54 12 68 12 Q88 12 88 34 Q88 58 48 86 Z" {F}/>',
 'oeil': f'<path d="M6 48 Q48 4 90 48 Q48 92 6 48 Z" {S(9)}/><circle cx="48" cy="48" r="14" {F}/>',
 'craie': f'<path d="M60 10 L84 34 L36 82 L10 88 L14 60 Z" {F}/><path d="M52 20 L74 42" stroke="#0006" stroke-width="7"/>',
 'gant': f'<path d="M26 88 V60 L12 44 Q8 36 16 34 L28 42 V18 Q28 10 35 10 Q42 10 42 18 V12 Q42 6 49 6 Q56 6 56 12 V18 Q56 12 63 12 Q70 12 70 20 V30 Q70 24 77 24 Q84 24 84 32 V60 L76 88 Z" {F}/><circle cx="55" cy="54" r="10" fill="#0007"/>',
 'goutte': f'<path d="M48 6 Q80 46 80 62 Q80 90 48 90 Q16 90 16 62 Q16 46 48 6 Z" {F}/>',
 'tunnel': f'<path d="M8 88 V50 Q8 10 48 10 Q88 10 88 50 V88 H68 V52 Q68 32 48 32 Q28 32 28 52 V88 Z" {F}/><path d="M36 88 V60 Q36 44 48 44 Q60 44 60 60 V88 Z" fill="#fff6"/>',
 'basse': f'<path d="M48 10 V62 M22 40 L48 66 L74 40 M14 86 H82" {S(12)}/>',
 'coupe': f'<path d="M26 10 H70 V34 Q70 58 48 58 Q26 58 26 34 Z" {F}/><path d="M26 18 H12 Q10 40 28 42 M70 18 H84 Q86 40 68 42" {S(7)}/><path d="M42 56 H54 V72 H68 V86 H28 V72 H42 Z" {F}/>',
 # version 5 : effectif réduit
 'cinq': f'<path fill-rule="evenodd" d="M27 6 H69 Q80 6 80 17 V79 Q80 90 69 90 H27 Q16 90 16 79 V17 Q16 6 27 6 Z M33 22 H63 V33 H44 V42 H63 V74 H33 V63 H52 V53 H33 Z" {F}/>',
 'banc': f'<g {F}><rect x="6" y="46" width="84" height="13" rx="5"/><rect x="16" y="56" width="11" height="28" rx="4"/><rect x="69" y="56" width="11" height="28" rx="4"/><circle cx="32" cy="24" r="12"/></g><circle cx="64" cy="24" r="10" fill="none" stroke="#fff" stroke-width="5" stroke-dasharray="6 5"/>',
 'liste': f'<path fill-rule="evenodd" d="M25 8 H71 Q80 8 80 17 V79 Q80 88 71 88 H25 Q16 88 16 79 V17 Q16 8 25 8 Z M30 24 V34 H66 V24 Z M30 43 V53 H66 V43 Z M30 62 V72 H54 V62 Z" {F}/>',
}
for k, v in I.items(): open(f'{D}/{k}.svg', 'w').write(f'<svg xmlns="http://www.w3.org/2000/svg" width="128" height="128" viewBox="0 0 96 96">{v}</svg>')
print(len(I), 'icônes')
# pastilles posées au-dessus des adversaires spéciaux : fond de couleur, symbole blanc
for n, k, c in [('vigile', 'bouclier', '#1f6fb5'), ('jaloux', 'flamme', '#d12f5c'), ('copieur', 'masque', '#0f8f78'), ('saboteur', 'ciseaux', '#c9661a')]:
    open(f'{D}/p_{n}.svg', 'w').write(f'<svg xmlns="http://www.w3.org/2000/svg" width="128" height="128" viewBox="0 0 96 96"><circle cx="48" cy="48" r="45" fill="{c}" stroke="#fff8ea" stroke-width="6"/><g transform="translate(20 20) scale(.583)">{I[k]}</g></svg>')
