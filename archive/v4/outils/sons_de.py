"""Les sons du dé et du duel."""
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

def toc(f, d=.09, a=1): t = T(d); return a*(np.sin(TAU*f*t)*np.exp(-t*70)+filtre(bruitb(len(t)), lo=900, hi=5200)*np.exp(-t*110)*1.3)
r = np.random.default_rng(4); l = [(0, toc(420, a=.5))]; x = .05
for i in range(11): l.append((x, toc(r.uniform(300, 620), a=.45+.05*i))); x += .045+.011*i
sort('de', mix(*l), .7)
sort('de_ok', mix((0, celesta(79, .4)[:int(SR*.7)]), (.07, celesta(84, .4)[:int(SR*.7)]), (.14, celesta(91, .5)[:int(SR*.9)])), .7)
t = T(.9); f = 70+50*t; sort('tension', np.sin(TAU*np.cumsum(f)/SR)*(t/.9)**1.6*.8+filtre(bruitb(len(t)), lo=200, hi=900)*(t/.9)**2*.5, .4)
t = T(.3); sort('bat', mix((0, toc(180, .2, 1.2)), (.03, harpe(67, .4)[:int(SR*.5)]), (.09, harpe(74, .4)[:int(SR*.5)])), .75)
