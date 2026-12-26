"""Bruitages d'Une-Deux, tous synthétisés."""
import wave
from synthe import *
D = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'assets/sons'); os.makedirs(D, exist_ok=True)
def sort(n, x, crete=.8, stereo=False):
    x = np.atleast_2d(np.asarray(x, float)); x = x-x.mean(1, keepdims=True); x *= crete/np.abs(x).max(); k = min(400, x.shape[1]//4)
    if n[-5:] != 'foule': x[:, -k:] *= np.linspace(1, 0, k)
    w = wave.open(f'{D}/{n}.wav', 'wb'); w.setnchannels(len(x)); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x.T*32767).astype('<i2').tobytes()); w.close(); print(f'{n} {x.shape[1]/SR:.2f}s', end=' | ')
T = lambda d: np.arange(int(SR*d))/SR
def mix(*l):
    N = max(int(o*SR)+len(x) for o, x in l); y = np.zeros(N)
    for o, x in l: i = int(o*SR); y[i:i+len(x)] += x
    return y
def voix(n, f0, seed):      # une voix de foule, « oh »
    r = np.random.default_rng(seed); t = np.arange(n)/SR; f = f0*(1+.02*np.sin(TAU*r.uniform(3, 6)*t+r.random()*6)); x = osc('scie', f, n, bright=2600); X = np.fft.rfft(x); q = np.fft.rfftfreq(n, 1/SR); H = sum(a*np.exp(-((q-c)/w)**2) for c, w, a in ((480, 150, 1), (900, 200, .55), (2500, 400, .08))); return np.fft.irfft(X*H, n)
def foule(d, chaud, seed=3, nb=26):
    n = int(SR*d); r = np.random.default_rng(seed); o = []
    for c in range(2):
        x = filtre(r.standard_normal(n), lo=250, hi=1500, o=1)*.5+filtre(r.standard_normal(n), lo=1500, hi=4500, o=1)*.18*chaud
        for i in range(nb): x = x+voix(n, r.uniform(110, 330)*(1+.15*chaud), seed*100+i+c*50)*r.uniform(.1, .3)*chaud
        o.append(x)
    return np.array(o)
t = T(.16); sort('pose', filtre(bruitb(len(t)), hi=1800)*np.exp(-t*45)*2+np.sin(TAU*(150*t-260*t*t))*np.exp(-t*30), .75)
t = T(.05); sort('survol', np.sin(TAU*1500*t)*np.exp(-t*120)+bruitb(len(t))*np.exp(-t*220)*.4, .35)
t = T(.08); sort('clic', np.sin(TAU*(720*t+900*t*t))*np.exp(-t*60), .5)
sort('passe', mix((0, harpe(72, .3)[:int(SR*.8)]), (0, celesta(84, .3)[:int(SR*.8)]*.6)), .7)
sort('unedeux', mix((0, harpe(72, .3)[:int(SR*.8)]), (.09, harpe(79, .3)[:int(SR*.9)]), (.18, celesta(91, .4)[:int(SR*.9)]*.8)), .75)
t = T(.34); w = filtre(bruitb(len(t)), lo=300, hi=2600)*np.exp(-((t-.12)/.07)**2); sort('vent', w, .4)
t = T(.3); sort('retourne', filtre(bruitb(len(t)), lo=900, hi=6000)*(np.exp(-((t-.05)/.02)**2)+.8*np.exp(-((t-.13)/.02)**2)), .45)
t = T(.5); k = np.sin(TAU*(48*t+80*(1-np.exp(-t*30))/30))*np.exp(-t*12); sort('frappe', k+filtre(bruitb(len(t)), lo=400, hi=5000)*np.exp(-t*50)*1.4+filtre(bruitb(len(t)), lo=500, hi=2500)*np.exp(-((t-.16)/.1)**2)*.5, .9)
def sif(d, f=2350, trille=28): t = T(d); return (np.sin(TAU*f*t+3.2*np.sin(TAU*trille*t))+.5*np.sin(TAU*f*1.06*t+3*np.sin(TAU*trille*t+1)))*env(len(t), .012, .05)+bruitb(len(t))*.12*env(len(t), .01, .05)
sort('sifflet', filtre(sif(.42), lo=900), .42); sort('sifflet_fin', mix((0, filtre(sif(.22), lo=900)), (.32, filtre(sif(.22), lo=900)), (.64, filtre(sif(.75), lo=900))), .42)
t = T(.55); sort('tacle', np.sin(TAU*(60*t+120*(1-np.exp(-t*20))/20))*np.exp(-t*9)*1.1+filtre(bruitb(len(t)), lo=200, hi=3200)*np.exp(-t*13)*1.8+osc('scie', 110*np.exp(-t*1.6), len(t))*np.exp(-t*7)*.5, .9)
t = T(.3); sort('pressing', osc('tri', 220*np.exp(-t*2.2), len(t))*np.exp(-t*11)+np.sin(TAU*95*t)*np.exp(-t*16), .6)
sort('faute', mix((0, celesta(76, .3)[:int(SR*.7)]), (.08, celesta(80, .3)[:int(SR*.7)]), (.16, celesta(83, .3)[:int(SR*.8)]), (.24, celesta(88, .3)[:int(SR*.9)])), .6)
t = T(.045); sort('compte', np.sin(TAU*1050*t)*np.exp(-t*90), .4)
t = T(.5); sort('piece', (np.sin(TAU*1980*t)*np.exp(-t*30)+np.where(t > .06, np.sin(TAU*2637*(t-.06))*np.exp(-np.clip(t-.06, 0, 9)*11), 0))*.7, .45)
sort('achat', mix((0, metal(72)[:int(SR*.5)]*.6), (.06, celesta(84, .3)[:int(SR*.7)]), (.14, celesta(91, .3)[:int(SR*.8)])), .6)
t = T(.5); sort('pochette', filtre(bruitb(len(t)), lo=1200, hi=8000)*(.4+.6*np.abs(np.sin(TAU*17*t)))*np.exp(-((t-.2)/.16)**2), .5)
sort('refus', mix((0, tri(50, .1)), (.12, tri(46, .16))), .5)
F = foule(3.4, 1.0, 5); t = T(3.4)[:F.shape[1]]; F = F/np.abs(F).max()*np.clip(t/.18, 0, 1)*np.exp(-np.clip(t-1.3, 0, 9)*1.1); H = mix(*[(o, cuivre(m, d)) for o, m, d in ((0, 65, .16), (0, 69, .16), (.2, 65, .16), (.2, 69, .16), (.4, 72, .9), (.4, 69, .9), (.4, 77, .9))]); H = np.pad(H, (0, max(0, len(t)-len(H))))[:len(t)]; sort('but', F*.9+H*.55, .92)
o = foule(1.5, .9, 9); t = T(1.5)[:o.shape[1]]; n = np.arange(o.shape[1]); f = 1-.12*t/1.5; ph = np.cumsum(f); sort('oh', np.array([np.interp(ph, n, c) for c in o])*np.clip(t/.1, 0, 1)*np.exp(-np.clip(t-.35, 0, 9)*3.2), .6)
a = foule(8.0, .22, 12, 14); m = int(SR*1.0); L_ = a.shape[1]-m; r = np.linspace(0, 1, m); a[:, :m] = a[:, :m]*np.sqrt(r)+a[:, L_:]*np.sqrt(1-r); sort('ambiance_foule', a[:, :L_], .5)
sort('echelon', mix(*[(i*.13, cuivre(m, .16 if i < 4 else 1.0)) for i, m in enumerate((60, 65, 69, 72, 77))], (.52, cuivre(72, 1.0)), (.52, cuivre(69, 1.0)), (.52, caisse()), (.52, grosse()), *[(.6+i*.07, celesta(84+q, .3)*.5) for i, q in enumerate((0, 5, 9, 12, 17))]), .85)
sort('perdu', mix(*[(i*.26, cuivre(m, .24 if i < 3 else 1.1)) for i, m in enumerate((63, 62, 61, 56))]), .6)
sort('arret', mix((0, filtre(bruitb(int(SR*.12)), hi=1500)*np.linspace(1, 0, int(SR*.12))**2*3), (0, taiko()[:int(SR*.6)])), .75)
sort('magie', mix(*[(i*.045, celesta(76+q, .2)*.6) for i, q in enumerate((0, 3, 7, 10, 12, 15, 19))]), .5)
