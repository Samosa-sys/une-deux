"""Petit orchestre numpy : instruments, réverbération circulaire (boucles parfaites), mixage."""
import numpy as np,os,subprocess,re
SR=44100;TAU=2*np.pi;rng=np.random.default_rng(7)
NOMS={'C':0,'D':2,'E':4,'F':5,'G':7,'A':9,'B':11}
def midi(s):
    if not isinstance(s,str):return s
    m=re.match(r'([A-G])([#b]*)(-?\d)',s);return NOMS[m[1]]+m[2].count('#')-m[2].count('b')+12*(int(m[3])+1)
hz=lambda m:440*2**((m-69)/12)
TN=2048;_tab={}
def table(kind,nh):
    k=(kind,nh)
    if k not in _tab:
        x=np.arange(TN)/TN*TAU;t=np.zeros(TN)
        for h in range(1,nh+1):
            a={'scie':1/h,'carre':(1/h if h%2 else 0),'tri':((-1)**(h//2)/h**2 if h%2 else 0),'orgue':[0,1,.6,.35,.4,0,.18,0,.2][h] if h<9 else 0,'souffle':[0,1,.12,.22,.03,.06][h] if h<6 else 0,'cuivre':(1/h**.8)*np.exp(-h*.09)}[kind];t+=a*np.sin(x*h)
        _tab[k]=np.append(t/np.abs(t).max(),0);_tab[k][-1]=_tab[k][0]
    return _tab[k]
def osc(kind,f,n,vib=0,vf=5.2,ph=None,bright=5000):
    nh=max(1,min(40,int(bright/np.mean(f))));t=np.arange(n)/SR;ph=rng.random() if ph is None else ph
    if vib:p=ph+f*t+f*vib/(TAU*vf)*-np.cos(TAU*vf*t)*np.clip(t/.5,0,1)
    else:p=ph+f*t
    p=(p%1)*TN;i=p.astype(int);fr=p-i;tb=table(kind,nh);return tb[i]*(1-fr)+tb[np.minimum(i+1,TN)]*fr
def env(n,a,r,hold=None):
    a=max(1,int(a*SR));r=max(1,int(r*SR));e=np.ones(n);a=min(a,n);r=min(r,n);e[:a]*=np.sin(np.linspace(0,np.pi/2,a))**1.5;e[n-r:]*=np.cos(np.linspace(0,np.pi/2,r))**1.5;return e
def filtre(x,lo=None,hi=None,o=2):
    X=np.fft.rfft(x);f=np.fft.rfftfreq(len(x),1/SR);
    if hi:X*=1/(1+(f/hi)**(2*o))
    if lo:X*=1-1/(1+(f/lo)**(2*o))
    return np.fft.irfft(X,len(x))
def bruitb(n):return rng.standard_normal(n)*.3
# --- instruments : f(m, durée_s) -> mono
def boite(m,d):
    n=int(SR*2.6);t=np.arange(n)/SR;f=hz(m);x=sum(a*np.sin(TAU*f*k*t+p)*np.exp(-t*q) for k,a,q,p in((1,1,1.7,0),(2.01,.12,3,1),(4.02,.3,6,.3),(6.8,.12,13,.6),(10.9,.05,24,0)))
    x[:260]+=bruitb(260)*.35*np.linspace(1,0,260);return x*.5*env(n,.001,.4)
def piano(m,d):
    n=int(SR*(min(d,5)+1.6));t=np.arange(n)/SR;f=hz(m);x=0
    for k in range(1,10):
        fk=f*k*np.sqrt(1+.0004*k*k)
        if fk>9000:break
        x=x+np.exp(-k*.42)*(np.sin(TAU*fk*t+k)+.5*np.sin(TAU*fk*1.0012*t))*np.exp(-t*(.55+.35*k+f/700))
    x[:900]+=filtre(bruitb(900),hi=900)*.5*np.linspace(1,0,900);return x*.42*env(n,.006,.9 if d<n/SR-1 else .5)
def nappe(m,d,br=1500):
    n=int(SR*(d+1.6));f=hz(m);x=sum(osc('scie',f*2**(c/1200),n,bright=br) for c in(-9,-3,4,10))
    return filtre(x,hi=br*.7,o=1)*.17*env(n,min(1.4,d*.45),1.6)
def choeur(m,d):
    n=int(SR*(d+1.3));f=hz(m);x=sum(osc('scie',f*2**(c/1200),n,vib=.006,vf=4.6+c*.03,bright=3600) for c in(-8,0,9));X=np.fft.rfft(x);q=np.fft.rfftfreq(n,1/SR)
    H=sum(a*np.exp(-((q-c)/w)**2) for c,w,a in((480,170,1),(820,190,.6),(2500,420,.12)))+.05*np.exp(-q/700);return np.fft.irfft(X*H,n)*.42*env(n,min(.7,d*.4),1.2)
def cordes(m,d,br=3200):
    n=int(SR*(d+.5));f=hz(m);x=sum(osc('scie',f*2**(c/1200),n,vib=.005,vf=5.1+c*.05,bright=br) for c in(-7,2,8));return filtre(x,lo=90,hi=br*.7,o=1)*.2*env(n,min(.16,d*.3),.45)
def stac(m,d):
    n=int(SR*.34);t=np.arange(n)/SR;f=hz(m);x=osc('scie',f*.998,n,bright=4200)+osc('scie',f*1.004,n,bright=4200);x[:500]+=bruitb(500)*.5*np.linspace(1,0,500);return filtre(x,lo=90,hi=2600,o=1)*np.exp(-t*11)*.42*env(n,.004,.08)
def basse(m,d):
    n=int(SR*(d+.15));t=np.arange(n)/SR;f=hz(m);x=np.sin(TAU*f*t)+.35*np.sin(TAU*2*f*t)*np.exp(-t*3)+.15*osc('scie',f,n,bright=700);return np.tanh(x*1.4)*.42*np.exp(-t*.5)*env(n,.008,.14)
def harpe(m,d):
    n=int(SR*2.);t=np.arange(n)/SR;f=hz(m);x=sum(np.exp(-k*.75)*np.sin(TAU*f*k*t)*np.exp(-t*(1.6+k*1.3+f/500)) for k in range(1,7));return x*.75*env(n,.002,.4)
def cloche(m,d):
    n=int(SR*3.6);t=np.arange(n)/SR;f=hz(m);x=np.sin(TAU*f*t+2.2*np.exp(-t*2.4)*np.sin(TAU*f*3.51*t))*np.exp(-t*1.2)+.4*np.sin(TAU*f*2.76*t)*np.exp(-t*2.6);return x*.36*env(n,.002,.6)
def celesta(m,d):
    n=int(SR*1.7);t=np.arange(n)/SR;f=hz(m);x=np.sin(TAU*f*t)*np.exp(-t*3)+.35*np.sin(TAU*f*4*t)*np.exp(-t*8)+.1*np.sin(TAU*f*8*t)*np.exp(-t*20);return x*.5*env(n,.001,.3)
def flute(m,d):
    n=int(SR*(d+.25));f=hz(m);x=osc('souffle',f,n,vib=.007,vf=5)+filtre(bruitb(n),lo=f*.9,hi=f*3)*.14;return x*.36*env(n,.07,.22)
def puce(m,d):
    n=int(SR*(d*.95+.06));f=hz(m);x=osc('carre',f,n,vib=.006,vf=6,bright=5200);t=np.arange(n)/SR;return filtre(x,hi=3800,o=1)*(.65+.35*np.exp(-t*7))*.25*env(n,.004,.05)
def orgue(m,d):
    n=int(SR*(d+.3));f=hz(m);x=osc('orgue',f,n)+.6*osc('orgue',f*1.003,n)+.4*osc('orgue',f*.5,n);return x*.2*env(n,.03,.28)
def cuivre(m,d):
    n=int(SR*(d+.18));f=hz(m);t=np.arange(n)/SR;x=osc('cuivre',f*.999,n,vib=.003,bright=3600)+osc('cuivre',f*1.004,n,bright=3600);b=osc('cuivre',f,n,bright=900);k=np.clip(t/.09,0,1)*np.exp(-t*.5);return (x*k*.6+b*.7)*.22*env(n,.03,.16)
def tri(m,d):
    n=int(SR*(d*.95+.05));return osc('tri',hz(m),n,vib=.004)*.4*env(n,.004,.05)
# percussions
def grosse(m=0,d=0):
    n=int(SR*.55);t=np.arange(n)/SR;return np.sin(TAU*(46*t+70*(1-np.exp(-t*26))/26))*np.exp(-t*7)*.95+np.pad(filtre(bruitb(500),hi=2500)*np.linspace(1,0,500),(0,n-500))*.5
def taiko(m=0,d=0):
    n=int(SR*1.1);t=np.arange(n)/SR;return (np.sin(TAU*(62*t+44*(1-np.exp(-t*18))/18))*np.exp(-t*4.4)+filtre(bruitb(n),hi=420)*np.exp(-t*16)*2.4)*.85
def caisse(m=0,d=0):
    n=int(SR*.3);t=np.arange(n)/SR;return (filtre(bruitb(n),lo=900,hi=7500)*np.exp(-t*17)*1.5+np.sin(TAU*185*t)*np.exp(-t*26)*.5)*.62
def charley(m=0,d=0):
    n=int(SR*.09);t=np.arange(n)/SR;return filtre(bruitb(n),lo=6500)*np.exp(-t*55)*.7
def shaker(m=0,d=0):
    n=int(SR*.14);t=np.arange(n)/SR;return filtre(bruitb(n),lo=3800,hi=9500)*np.sin(np.clip(t/.14,0,1)*np.pi)**2*.5
def metal(m=60,d=0):
    n=int(SR*.9);t=np.arange(n)/SR;f=hz(m)*4;x=sum(np.sin(TAU*f*k*t+k)*np.exp(-t*q) for k,q in((1,9),(1.48,12),(2.09,8),(2.77,15),(3.9,20)));return (x*.16+filtre(bruitb(n),lo=2000)*np.exp(-t*60)*.7)*.55
def piston(m=0,d=0):
    n=int(SR*.42);t=np.arange(n)/SR;return filtre(bruitb(n),lo=300,hi=3200)*(np.exp(-((t-.12)/.07)**2)+.6*np.exp(-t*40))*.75
def coeur(m=0,d=0):
    n=int(SR*.7);t=np.arange(n)/SR;f=lambda q:np.where(t>q,np.sin(TAU*48*(t-q))*np.exp(-np.clip(t-q,0,9)*13),0);return (f(0)+.7*f(.22))*1.1
def tic(m=0,d=0):
    n=int(SR*.05);t=np.arange(n)/SR;return (np.sin(TAU*2300*t)*np.exp(-t*160)+bruitb(n)*np.exp(-t*300))*.4
def bip(m=81,d=0):
    n=int(SR*.12);t=np.arange(n)/SR;return np.sin(TAU*hz(m)*t)*env(n,.005,.03)*.25
def vent(m,d):
    n=int(SR*d);t=np.arange(n)/SR;x=filtre(bruitb(n),lo=140,hi=520)+.4*filtre(bruitb(n),lo=700,hi=1100);l=.55+.45*np.sin(TAU*t/d*2)*np.sin(TAU*t/d*3+1);return x*l*env(n,d*.2,d*.2)*1.2
def bourdon(m,d):
    n=int(SR*(d+1));t=np.arange(n)/SR;f=hz(m);x=sum(np.sin(TAU*f*k*(1+c)*t+k)*a*(1+.4*np.sin(TAU*t*(.07+.05*k))) for k,a,c in((1,1,0),(1,.7,.004),(2,.35,.002),(3,.2,-.001),(5,.06,.003)));return x*.3*env(n,1.2,1.2)
def souffle_bande(m,d):
    n=int(SR*d);return filtre(bruitb(n),lo=2500,hi=8000,o=1)*.05*env(n,.5,.5)
ENVOI=dict(boite=.5,piano=.38,nappe=.45,choeur=.65,cordes=.4,stac=.25,basse=.05,harpe=.45,cloche=.7,celesta=.5,flute=.5,puce=.2,orgue=.35,cuivre=.35,tri=.1,grosse=.08,taiko=.35,caisse=.22,charley=.08,shaker=.12,metal=.45,piston=.35,coeur=.2,tic=.4,bip=.55,vent=.3,bourdon=.2,souffle_bande=0)
def ri(sec,seed=1,hi=5200):
    r=np.random.default_rng(seed);n=int(SR*sec*1.3);t=np.arange(n)/SR;o=[]
    for c in range(2):
        x=r.standard_normal(n)*np.exp(-t*6.9/sec);x[:int(.012*SR)]=0;o.append(filtre(x,lo=160,hi=hi,o=1))
    o=np.array(o);return o/np.sqrt((o**2).sum(1,keepdims=True))
class Morceau:
    def __init__(s,bpm,temps,rev=2.6,queue=0.,hi=5200):
        s.b=60/bpm;s.N=int(SR*(temps*s.b+queue));s.boucle=queue==0;s.d=np.zeros((2,s.N));s.w=np.zeros((2,s.N));s.rev=rev;s.hi=hi;s._c={}
    def note(s,inst,beat,m,dur=1,vel=.7,pan=0,env_=None,hum=.006):
        m=midi(m);k=(inst.__name__,m,round(dur*s.b,3))
        if k not in s._c:s._c[k]=inst(m,dur*s.b)
        x=s._c[k]*vel*(1+rng.uniform(-.06,.06));i=int((beat*s.b+(rng.uniform(0,hum) if hum else 0))*SR)
        e=ENVOI[inst.__name__] if env_ is None else env_;gl,gr=np.cos((pan+1)*np.pi/4),np.sin((pan+1)*np.pi/4)
        while len(x):
            i%=s.N if s.boucle else 10**12
            if i>=s.N:break
            n=min(len(x),s.N-i);v=np.array([x[:n]*gl,x[:n]*gr]);s.d[:,i:i+n]+=v*(1-e*.5);s.w[:,i:i+n]+=v*e;x=x[n:];i+=n
            if not s.boucle:break
    def mel(s,inst,txt,beat=0,tr=0,vel=.7,pan=0,f=None,env_=None,rep=1):
        for _ in range(rep):
            for tok in txt.replace('|',' ').split():
                n,_,d=tok.partition(':');d=float(d or 1)
                if n!='-':
                    for q in n.split('+'):
                        m=midi(q);m=f(m) if f else m;s.note(inst,beat,m+tr,d,vel,pan,env_)
                beat+=d
        return beat
    def accords(s,inst,acc,temps,beat=0,vel=.5,pan=0,oct=0,arp=None,etale=.0):
        """acc : liste de listes de notes. arp : liste (décalage, index, durée, vel)"""
        for a in acc:
            ms=[midi(q)+12*oct for q in (a.split('+') if isinstance(a,str) else a)]
            if arp is None:
                for j,m in enumerate(ms):s.note(inst,beat+j*etale,m,temps,vel,pan+(j-len(ms)/2)*.18)
            else:
                for o,i,d,v in arp:s.note(inst,beat+o,ms[i%len(ms)]+12*(i//len(ms)),d,vel*v,pan+.3*np.sin(o*2.1))
            beat+=temps
    def rythme(s,inst,motif,pas,beat=0,mesures=1,vel=.7,pan=0,m=60):
        for k in range(mesures):
            for i,c in enumerate(motif):
                if c!='.':s.note(inst,beat+(k*len(motif)+i)*pas,m,.5,vel*{'x':1,'o':.6,'-':.35}[c],pan)
    def rendu(s,fichier,rms=-19,lf=0,wow=0):
        R=ri(s.rev,hi=s.hi);n=s.N if s.boucle else s.N;W=np.array([np.fft.irfft(np.fft.rfft(s.w[c],n if s.boucle else 2*n)*np.fft.rfft(R[c][:n],n if s.boucle else 2*n),n if s.boucle else 2*n)[:n] for c in(0,1)])
        x=s.d+W*1.15
        if lf:x=np.array([filtre(c,hi=lf,o=1) for c in x])
        if wow:
            t=np.arange(n)/SR;T=n/SR;k=max(1,round(T*.45));k2=max(1,round(T*1.7));p=np.arange(n)+wow*SR*(np.sin(TAU*k*t/T)+.35*np.sin(TAU*k2*t/T));x=np.array([np.interp(p,np.arange(n),c,period=n) for c in x])
        x=np.array([filtre(c,lo=28,o=2) for c in x]);r=np.sqrt((x**2).mean());x*=10**(rms/20)/r;x=np.tanh(x*1.15)/1.15;pk=np.abs(x).max();x*=min(1,.94/pk)
        if not s.boucle:x[:,-SR//2:]*=np.linspace(1,0,SR//2)
        q=(x.T*32767).astype('<i2').tobytes();out=os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))),'assets/musique',fichier+'.ogg')
        subprocess.run(['ffmpeg','-y','-loglevel','error','-f','s16le','-ar',str(SR),'-ac','2','-i','-','-c:a','libvorbis','-q:a','4',out],input=q,check=True)
        c=np.corrcoef(x[0],x[1])[0,1];saut=np.abs(x[:,0]-x[:,-1]).max();print(f'{fichier:18s} {n/SR:6.1f}s  crête {np.abs(x).max():.2f}  rms {20*np.log10(np.sqrt((x**2).mean())):.1f} dB  corr {c:.2f}  raccord {saut:.3f}',flush=True)
