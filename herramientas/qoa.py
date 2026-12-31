import sys,os,struct,wave,array
from concurrent.futures import ProcessPoolExecutor
RT=[1,7,21,45,84,138,211,304,421,562,731,928,1157,1419,1715,2048];D=[.75,-.75,2.5,-2.5,4.5,-4.5,7,-7]
def rnd(x): return int(x+.5) if x>=0 else -int(-x+.5)
DQ=[[rnd(s*d) for d in D] for s in RT]
def dec(b):
    assert b[:4]==b'qoaf';total=struct.unpack('>I',b[4:8])[0];p=8;out=None;done=0
    while done<total:
        ch=b[p];rate=int.from_bytes(b[p+1:p+4],'big');fs,sz=struct.unpack('>HH',b[p+4:p+8]);p+=8
        if out is None: out=[array.array('h') for _ in range(ch)]
        H=[];W=[]
        for c in range(ch):
            H.append(list(struct.unpack('>4h',b[p:p+8])));W.append(list(struct.unpack('>4h',b[p+8:p+16])));p+=16
        for st in range(0,fs,20):
            for c in range(ch):
                v=int.from_bytes(b[p:p+8],'big');p+=8;t=DQ[v>>60];h=H[c];w=W[c];o=out[c]
                for i in range(min(20,fs-st)):
                    r=t[(v>>(57-3*i))&7];q=(h[0]*w[0]+h[1]*w[1]+h[2]*w[2]+h[3]*w[3])>>13
                    s=max(-32768,min(32767,q+r));o.append(s);dl=r>>4
                    for k in range(4): w[k]+= -dl if h[k]<0 else dl
                    h[0],h[1],h[2],h[3]=h[1],h[2],h[3],s
        done+=fs
    return ch,rate,out
def job(a):
    f,src,dst=a;n,fmt,rate,_=f.rsplit('.',3);b=open(os.path.join(src,f),'rb').read()
    if fmt=='3':
        ch,rate,o=dec(b);x=array.array('h',[0])*(len(o[0])*ch)
        for c in range(ch): x[c::ch]=o[c]
        raw=x.tobytes()
    elif fmt=='1': ch,raw=1,b
    else: return f
    q=os.path.join(dst,n.replace('__','/'));os.makedirs(os.path.dirname(q),exist_ok=True)
    w=wave.open(q,'wb');w.setnchannels(ch);w.setsampwidth(2);w.setframerate(int(rate));w.writeframes(raw);w.close()
if __name__=='__main__':
    s,d=sys.argv[1:]
    with ProcessPoolExecutor(4) as e: r=list(e.map(job,[(f,s,d) for f in os.listdir(s)]))
    print('sonidos',r.count(None),'pendientes',[x for x in r if x])
