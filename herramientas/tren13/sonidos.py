# sonidos.py <carpeta>: sonidos propios del nivel, sintetizados (16 bit mono 32 kHz en crudo)
import numpy as np,sys
R=32000; rng=np.random.default_rng(7); o=sys.argv[1]
def t(s): return np.arange(int(R*s))/R
def env(x,a,r): n=len(x); e=np.ones(n); a=int(a*R); r=int(r*R); e[:a]=np.linspace(0,1,a); e[-r:]*=np.linspace(1,0,r)**2; return x*e
def bajo(x,k): # filtro simple
    from numpy.fft import rfft,irfft
    F=rfft(x); f=np.fft.rfftfreq(len(x),1/R); return irfft(F/(1+(f/k)**4),len(x))
def eco(x,ds,g):
    y=np.concatenate([x,np.zeros(int(R*1.1))])
    for d,k in zip(ds,g): i=int(d*R); y[i:i+len(x)]+=x*k
    return y
def sale(n,x,v=.85): x=x/np.abs(x).max()*v; (x*32767).astype('<i2').tofile(f'{o}/{n}.raw')
q=t(2.6); vib=1+.004*np.sin(2*np.pi*5.1*q)
s=sum(a*np.sin(2*np.pi*f*np.cumsum(vib)/R+a) for f,a in((311,1),(370,.9),(466,.8),(622,.35),(740,.25)))+bajo(rng.normal(size=len(q)),2400)*.9
p=np.where((q<.7)|(q>.95),1,0.0); p=np.convolve(p,np.ones(1600)/1600,'same')
sale('silbato',eco(env(s*p,.08,.7),(.21,.47,.83),(.3,.2,.12)))
q=t(7); s=bajo(rng.normal(size=len(q)),260)*2.4
for i in range(34):
    a=.25+i*(.13+i*.0022)
    for d in(0,.085):
        k=int((a+d)*R); 
        if k+3000<len(s): w=np.arange(3000)/R; s[k:k+3000]+=np.exp(-w*60)*(np.sin(2*np.pi*190*w)*1.6+rng.normal(size=3000)*.5)
f=np.zeros(len(q)); k=int(4.6*R); f[k:]=np.sin(2*np.pi*np.cumsum(np.linspace(2300,1500,len(q)-k)+60*rng.normal(size=len(q)-k))/R)*np.hanning(len(q)-k)*.5
sale('rieles',env(s+f,.9,1.2))
q=t(.9); sale('pulso',env(np.sin(2*np.pi*np.cumsum(900*np.exp(-q*3)+220)/R)*np.exp(-q*4)+.3*np.sin(2*np.pi*1760*q)*np.exp(-q*14),.004,.3),.7)
q=t(1.9); n=rng.normal(size=len(q)); h=np.repeat(rng.random(60),len(q)//60+1)[:len(q)]
sale('falla',env((n*.5*(h>.45)+np.sign(np.sin(2*np.pi*(90+500*h)*q))*.5*(h>.3))+.5*np.sin(2*np.pi*58*q),.01,.4),.75)
q=t(.34); n=bajo(rng.normal(size=len(q)),3000); sale('radio',env(n*np.exp(-q*16)+.4*np.sin(2*np.pi*1250*q)*(q<.07)+.4*np.sin(2*np.pi*940*q)*((q>.09)&(q<.16)),.003,.1),.6)
q=t(1.5); s=np.zeros(len(q))
for i in range(9):
    k=int(i*.14*R); w=np.arange(len(q)-k)/R; s[k:]+=np.exp(-w*18)*(np.sin(2*np.pi*2100*w)+np.sin(2*np.pi*3170*w)*.6)
sale('senuelo',env(s,.002,.3))
