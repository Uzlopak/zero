# Replace blanket A@1 waits of in-order instructions by the wait their registers need. usage: tighten.py IN.asm [OUT.asm]
import re,sys
SZ={'ub':1,'b':1,'uw':2,'w':2,'hf':2,'bf':2,'ud':4,'d':4,'f':4,'uq':8,'q':8,'df':8,'v':4,'uv':4,'vf':4}
INS=re.compile(r'^\s*(?:\(([^)]*)\)\s*)?([a-z][\w.]*)\s*\((\d+)\|M(\d+)\)\s*(.*?)\s*(?:\{([^}]*)\})?\s*$')
OPD=re.compile(r'(?:\(abs\))?[-~]?(?:\(abs\))?\b(r|acc|f|a|cr|sr|ce|tm)(\d+)(?:\.(\d+))?(?:<([^>]*)>)?(?::([a-z]+))?')
def regs(kind,n,sub,region,ty,ex,dst):
    if kind!='r': return {f'{kind}{n}'}
    sz=SZ.get(ty,4); base=n*32+(sub or 0)*sz; region=region or ('1' if dst else '0')
    if dst: off=[i*int(region) for i in range(ex)]
    elif ',' in region:
        v,r=region.split(';'); w,h=r.split(','); v,w,h=int(v),int(w),int(h); off=[(i//w)*v+(i%w)*h for i in range(ex)]
    elif ';' in region:
        v,h=map(int,region.split(';')); w=max(1,v//h) if h and v else (1 if v else ex); off=[(i//w)*v+(i%w)*h for i in range(ex)]
    else: off=[i*int(region) for i in range(ex)]
    return {base+o*sz+k for o in off for k in range(sz)}
class I: pass
def parse(l,k):
    m=INS.match(l.split('//')[0]); 
    if not m: return None
    x=I(); x.k=k; x.pred,x.op,ex,_,rest,tags=m.groups(); x.ex=int(ex); x.tags=[t.strip() for t in (tags or '').split(',') if t.strip()]
    x.ooo=x.op.startswith(('send','dpas','math','sync')) ; x.wr=set(); x.rd=set(); ty=[]; x.odd='r[' in rest
    if x.op=='jmpi' or x.op.startswith('sync'): x.pipe=None; return x
    if x.pred: 
        for a in re.findall(r'f(\d)',x.pred): x.rd.add('f'+a)
    fm=re.match(r'^((?:\([a-z]+\))\s*f(\d)\.\d)\s+',rest); 
    if fm: x.wr.add('f'+fm[2]); rest=rest[fm.end():]
    x.odd=x.odd or x.op.startswith(('send','dpas')); rest=re.sub(r'\((?:sat|eq|ne|lt|gt|le|ge|abs)\)','',rest)
    if x.op.startswith('send') or x.op.startswith('dpas'): x.pipe=None; x.odd=True; return x
    # An indirect operand r[a0.n] reads the pointer, also as a destination: whoever moves the pointer in the other unit must wait for it.
    if 'r[a0' in rest: x.rd.add('a0')
    parts=rest.split(); first=True
    for p in parts:
        t=re.search(r':([a-z]+)$',p); 
        if t: ty.append(t[1])
        m=OPD.search(p) if re.match(r'^[-~(]*(?:abs\))?(r|acc|f|a|cr|sr|ce|tm)\d',p) else None
        if m: (x.wr if first else x.rd).update(regs(m[1],int(m[2]),int(m[3] or 0),m[4],m[5],x.ex,first))
        first=False
    if x.op in('mach','addc','subb') or any('AccWrEn' in t for t in x.tags): x.wr.add('acc0')
    fl={'f','hf','bf','vf'}; big={'uq','q','df'}
    T=set(ty); x.pipe='?' if T&big else 'F' if T<=fl or (ty and ty[0] in fl) else 'I' if not T&fl else '?'
    # An immediate zero or float literal does not change the unit; a mixed list is ambiguous.
    if x.op.startswith('math'): x.pipe=None
    return x
def dist(t):
    m=re.match(r'^([AFIL]?)@(\d)$',t); return (m[1],int(m[2])) if m else None
def run(L,change):
    ins=[parse(l,k) for k,l in enumerate(L)]; blocks=[]; cur=[]
    for k,l in enumerate(L):
        s=l.strip()
        if re.match(r'^\w+:$',s) : blocks.append(cur); cur=[]; continue
        if ins[k]: cur.append(ins[k])
        elif s and not s.startswith('//'): blocks.append(cur); cur=[]
        if ins[k] and (ins[k].op=='jmpi' or 'EOT' in ins[k].tags): blocks.append(cur); cur=[]
    blocks.append(cur); lint=[]; out=list(L); st=dict(relaxed=0,dropped=0,added=0,kept=0)
    for b in blocks:
        full=[i for i,x in enumerate(b) if any(dist(t) and dist(t)[1]==1 and dist(t)[0]=='A' for t in x.tags)]
        if len(full)<2: continue
        lo,hi=full[0],full[-1]; pinned=set()
        while True:
            res={}; wrote={}; read={}; sync={'I':-1,'F':-1,'?':-1}; bad=None; order=[]; notes=[]; loc=dict(relaxed=0,dropped=0,added=0,kept=0)
            for i in range(lo,hi+1):
                x=b[i]; own=next((dist(t) for t in x.tags if dist(t)),None); tok=[t for t in x.tags if '$' in t]
                needs=set()
                # Loads, stores and dpas are not parsed: whatever they relied on, the last full wait before them stays.
                if x.odd and own!=('A',1) and change:
                    c=[q for q in full if q<i]
                    if c and c[-1] not in pinned and c[-1] not in (lo,hi): bad=c[-1]; break
                if x.pipe or x.op.startswith('math'):
                    for r in x.rd|x.wr:
                        if r in wrote and (r in x.rd or b[wrote[r]].pipe!=x.pipe or x.pipe=='?'): needs.add(wrote[r])
                    for r in x.wr:
                        for q in read.get(r,()):
                            if b[q].pipe!=x.pipe or x.pipe=='?': needs.add(q)
                def ok(p,S): 
                    pp=b[p].pipe
                    if pp is None: return True  # math: waited for by its $ token, which stays
                    return p<=S['?'] or (S[pp]>=p if pp in 'IF' else (S['I']>=p and S['F']>=p))
                def cnt(P,p): return sum(1 for q in range(p,i) if b[q].pipe==P)
                def app(S,tag):
                    S=dict(S)
                    if tag:
                        a,n=tag
                        if a=='A' and n==1: return {'I':i-1,'F':i-1,'?':i-1}
                        for P in 'IF':
                            if a==P or a=='A' or (a=='' and x.pipe in(P,None,'?')):
                                qs=[q for q in range(lo,i) if b[q].pipe==P]
                                if len(qs)>=n: S[P]=max(S[P],qs[-n])
                    return S
                gr={p for p in needs if any(not isinstance(r,str) or r=='a0' for r in (b[p].wr|b[p].rd)&(x.rd|x.wr))}
                if x.pipe and own==('A',1) and change and not tok and i not in(lo,hi) and i not in pinned and not x.odd:
                    un=[p for p in needs if not ok(p,sync)]
                    if not un: new=None
                    else:
                        P={b[p].pipe for p in un}
                        if '?' in P: new=('A',1)
                        elif len(P)==1: q=P.pop(); new=(q,min(7,cnt(q,max(un))))
                        else: new=('A',min(7,min(cnt(b[p].pipe,p) for p in un)))
                    res[i]=new; loc['kept' if new==('A',1) else 'relaxed' if new else 'dropped']+=1; sync=app(sync,new)
                else:
                    S=app(sync,own); un=[p for p in gr if not ok(p,S)]
                    if un and not change: notes.append((x.k,L[x.k],L[b[min(un)].k]))
                    if un and change:
                        # The original relied on a wait we relaxed.
                        if own is None and not tok:
                            P={b[p].pipe for p in un}
                            new=('A',1) if '?' in P else (lambda q:(q,min(7,cnt(q,max(un)))))(next(iter(P))) if len(P)==1 else ('A',min(7,min(cnt(b[p].pipe,p) for p in un)))
                            res[i]=new; loc['added']+=1; S=app(sync,new)
                        else:
                            c=[q for q in full if min(un)<q<=i and q not in pinned and q not in (lo,hi)]
                            if c: bad=c[-1]; break
                            notes.append((x.k,L[x.k],L[b[min(un)].k]))
                    sync=S
                    if x.op.startswith('sync') and own is None: pass
                for r in x.rd: read.setdefault(r,set()).add(i)
                if x.pipe:
                    for r in x.wr: wrote[r]=i; read[r]=set()
            if bad is None: break
            pinned.add(bad)
        lint+=notes
        for k in st: st[k]+=loc[k]
        for i,t in res.items():
            x=b[i]; l=L[x.k]; keep=[q for q in x.tags if not dist(q)]; keep+=[f'{t[0]}@{t[1]}'] if t else []
            body=l[:l.index('{')].rstrip() if '{' in l else l.rstrip()
            out[x.k]=body+(' {'+','.join(keep)+'}' if keep else '')
    return out,lint,st
if __name__=='__main__':
    L=open(sys.argv[1]).read().split('\n'); _,lint,_=run(L,False); out,l2,st=run(L,True)
    n=sys.argv[1].split('.text.')[-1][:-4]; print(f"{n:28} original flagged {len(lint):4}  relaxed {st['relaxed']:4} dropped {st['dropped']:4} added {st['added']:4} kept {st['kept']:4}  new flagged {len(l2)-len(lint)}")
    if len(sys.argv)>3:
        for k,a,p in lint[:int(sys.argv[3])]: print('   ',k+1,a.strip(),' <- ',p.strip())
    if len(sys.argv)>2 and sys.argv[2]!='-': open(sys.argv[2],'w').write('\n'.join(out))
