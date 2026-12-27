import os
__file__ = os.path.abspath(__file__)
exec(open(os.path.join(os.path.dirname(__file__), 'run.py')).read().split('shapes = [')[0])
from emu import Emu
V=R+'studio/dflash2_bf16/variants/'
emus['nw']=(Emu(V+'prefetch-acts-d1-narrow-weights-converted/.text.dflash2_bf16.asm'),8,True)
def groups(name,m,k,n,tiles,blocks):
    e,threads,sw=emus[name]
    buf={'x':m*k*4,'w':n*k*2,'y':m*n*4}; y={}; orders=set(); pfw=[]
    for t in tiles:
        for r in blocks:
            gx,gy=(t,r) if sw else (r,t)
            for tid in range(threads):
                tr=[]
                e.run_thread(buf,(m,k,n),gx,gy,tid,tr)
                for s in tr:
                    if s[0]=='store': assert s[2] not in y; y[s[2]]=s[3]
                    elif s[0]=='order': orders.add(s[1])
                    elif s[0]=='pf' and s[1]=='w': pfw.append(1)
    assert len(y)==sum(min(8,m-8*t) for t in tiles)*16*len(blocks)
    return y,orders,len(pfw)
def check(m,k,n,allg=False):
    tiles=list(range((m+7)//8)) if allg else sorted({0,(m+7)//8-1})
    blocks=list(range(n//16)) if allg else sorted({0,n//16-1})
    a,oa,_=groups('shipped',m,k,n,tiles,blocks)
    b,ob,pf=groups('nw',m,k,n,tiles,blocks)
    assert a==b and oa==ob=={'xw'},(m,k,n,oa,ob)
    assert (pf>0)==(n<=512 and k>128),('prefetch',m,k,n,pf)
for m in (1,2,7,8,9,16,17,33,64,65):
    for k,n in ((64,16),(128,32),(192,48),(320,16),(704,32),(256,528)):
        check(m,k,n,n<=48)
    print('small m',m,'ok',flush=True)
for m in range(1,65):
    check(m,2048,256)
print('kv m 1..64 ok',flush=True)
for s in ((7,2048,256),(8,2048,512),(8,2048,528)):
    check(*s,allg=True); print('engine all groups ok',s,flush=True)
for s in ((8,2048,2048),(8,2048,6144),(8,6144,2048),(1,10240,2048),(8,10240,2048),(64,10240,2048)):
    check(*s); print('engine ok',s,flush=True)
