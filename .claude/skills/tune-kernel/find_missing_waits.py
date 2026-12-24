# List register uses within 11 instructions that no wait covers. A distance of 8 has failed (dense_q5k_gdn_verify, 1 in 10,000 runs). Intel's compiler also covers 11 and no more. Stops at labels and jumps, so it proves nothing across them.
# usage, from the repository root: find_missing_waits.py [FILE.asm ...]   (default: all of shaders/)
import re,sys,os,glob
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); import tighten_waits as t
fs=sys.argv[1:] or sorted(glob.glob('shaders/**/.text*.asm',recursive=True)); total=0; bad=0
for f in fs:
    L=open(f).read().split('\n'); q={'I':[],'F':[]}; cov={'I':0,'F':0}; hits=[]; issued=0
    def reset():
        for P in 'IF': q[P]=[]; cov[P]=0
    def apply(own,pipe):
        for P in 'IF':
            if own[0] in (P,'A') or (own[0]=='' and (pipe==P or pipe is None)): cov[P]=max(cov[P],len(q[P])-own[1]+1)
    for k,l in enumerate(L):
        s=l.split('//')[0].strip()
        if re.match(r'^\w+:$',s) or re.search(r'\b(jmpi|goto|goto\.b|join|while|if|else|endif|illegal)\b',s): reset(); continue
        tags=re.search(r'\{([^}]*)\}\s*$',s); own=next((t.dist(x.strip()) for x in (tags[1].split(',') if tags else []) if t.dist(x.strip())),None)
        x=t.parse(l,k)
        if x is None or 'sync' in s or x.op.startswith(('send','dpas')):
            if own: apply(own,None)
            continue
        if x.pipe=='?' and re.search(r'^\S*\.?\S*:(ud|d|uw|w|ub|b)$',(re.sub(r'^.*?\|M\d+\)\s*(\([a-z]+\)\S+\s+)?','',s).split() or [''])[0]): x.pipe='I'
        if own: apply(own,x.pipe)
        issued+=1; x.at=issued
        rd={r for r in x.rd if not isinstance(r,str)}; wr={r for r in x.wr if not isinstance(r,str)}
        for P in 'IF':
            for i in range(cov[P],len(q[P])):
                y=q[P][i]; d=len(q[P])-i
                if issued-y.at>11: continue
                yw={r for r in y.wr if not isinstance(r,str)}; yr={r for r in y.rd if not isinstance(r,str)}
                kind='read-after-write' if yw&rd else 'write-after-write' if yw&wr and y.pipe!=x.pipe else 'write-after-read' if yr&wr and y.pipe!=x.pipe and x.pipe else None
                if kind and not any(yw&rd and (yw&rd)<=z.wr for z in q[P][i+1:]): hits.append((kind,k+1,issued-y.at,y.pipe,x.pipe,s[:120],y.k+1,L[y.k].split('//')[0].strip()[:110]))
        if x.pipe in q: q[x.pipe].append(x); 
        elif x.pipe=='?': q['I'].append(x); 
    total+=1
    if hits:
        bad+=1; print(os.path.basename(f)[6:-4],len(hits),{h[0] for h in hits})
        for h in hits[:2]: print('    ',h[1],'d%d'%h[2],h[3],h[4],re.sub(' +',' ',h[5]),' <- ',h[6],re.sub(' +',' ',h[7]))
print(total,'kernels,',bad,'with hits')
