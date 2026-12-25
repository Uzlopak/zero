// Each persistent row stores a live configuration count, a frame watermark
// and (pc, stack head) pairs. Prefix rows share immutable return frames.
// Mask workers use separate transient frames and a DFS alternative stack.
#define ROW 2050u
#define FRAMES 4194304u
#define SCRATCH 8192u
static uint contains_id(__global const uint *set, uint id) {
    for (uint j=0; j<set[0]; ++j)
        if (set[1+2*j]<=id && id<=set[2+2*j]) return 1;
    return 0;
}
static int advance(__global const ulong *control, __global const uint *src,
                   __global uint *dst, uint id, uint vocab, uint mask) {
    if (!mask) { dst[0]=0; dst[1]=src[1]; }
    if (id>=vocab || !src[0]) return 0;
    __global const uint *p=(__global const uint *)control[0];
    __global const uint *meta=(__global const uint *)control[1]+3*(size_t)id;
    __global const uchar *text=(__global const uchar *)control[2]+meta[0];
    __global uint *pool=(__global uint *)control[3]+1+9*ROW;
    __global uint *temp=pool+2*FRAMES+SCRATCH*get_global_id(0);
    __global uint *pending=temp+4096;
    uint kind=meta[2], n=meta[1], bytes=!kind && !contains_id(p+p[3],id);
    if (!kind && !n) return 0;
    uint base=src[1], cursor=base, steps=0, found=0;
    for (uint k=0; k<src[0]; ++k) {
        uint pc=src[2+2*k], head=src[3+2*k], pos=0, branches=0;
        for (;;) {
            if (++steps>65536) return -1;
            if ((kind!=1 && pos && pos>=n) || (kind==1 && !pc && !head)) {
                if (mask) return 1;
                uint j=0;
                for (; j<found; ++j)
                    if (dst[2+2*j]==pc && dst[3+2*j]==head) break;
                if (j==found) {
                    if (found==1024) return -1;
                    dst[2+2*j]=pc; dst[3+2*j]=head;
                    ++found;
                }
            } else if (!pc) {
                if (head) {
                    __global uint *frame=mask && head>base ? temp+2*(head-base-1) : pool+2*(head-1);
                    pc=frame[0]; head=frame[1];
                    continue;
                }
            } else if (p[pc]==1) {
                if (branches>=4096) return -1;
                pending[branches]=p[pc+2]; pending[branches+1]=head;
                pending[branches+2]=pos; branches+=4;
                pc=p[pc+1];
                continue;
            } else if (p[pc]==2) {
                uint after=p[pc+2];
                if (after) {
                    if (mask ? cursor-base>=2048 : cursor>=FRAMES) return -1;
                    __global uint *frame=mask ? temp+2*(cursor-base) : pool+2*cursor;
                    frame[0]=after; frame[1]=head; head=++cursor;
                }
                pc=p[pc+1];
                continue;
            } else if (p[pc]==3) {
                // A terminal is one character class or one fixed literal.
                // Its accepting state has no further byte transitions.
                if (p[pc+1]!=0xffffffffu) { pc=p[pc+1]; continue; }
                if (bytes && pos<n) {
                    pc=p[pc+2+text[pos++]];
                    if (pc) continue;
                }
            } else if (kind!=1 && !pos && (contains_id(p+pc+3,id)!=p[pc+2])) {
                pc=p[pc+1]; pos=max(1u,n);
                continue;
            }
            if (!branches) break;
            branches-=4; pc=pending[branches]; head=pending[branches+1]; pos=pending[branches+2];
        }
    }
    if (!mask) { dst[0]=found; dst[1]=cursor; }
    return found!=0;
}

__attribute__((intel_reqd_sub_group_size(8)))
__attribute__((reqd_work_group_size(128,1,1)))
__kernel void grammar_stack(__global const ulong *control, __global const uint *ids, __global float *logits,
                            __global int *greedy, __global int *sampled, __global const uint *sampling,
                            uint vocab, uint count, uint mode) {
    __global uint *work=(__global uint *)control[3], *live=work+1, *rows=live+ROW;
    uint lane=get_global_id(0);
    if (mode==1) {
        for (size_t i=lane; i<(size_t)vocab*count; i+=get_global_size(0)) {
            int ok=advance(control,rows+ROW*(i/vocab),live,i%vocab,vocab,1);
            if (ok<=0) logits[i]=-INFINITY;
            if (ok<0) atomic_or(work,1u);
        }
        return;
    }
    if (lane) return;
    if (!mode) {
        *work=0;
        for (uint i=0;i<2+2*live[0];++i) rows[i]=live[i];
        for (uint i=1;i<count;++i)
            if (advance(control,rows+ROW*(i-1),rows+ROW*i,ids[i],vocab,0)<0) *work=1;
    } else {
        __global int *picks=*sampling ? sampled : greedy;
        uint stride=*sampling ? 4 : 16, row=0;
        while (row+1<count && picks[row*stride]>=0 && (uint)picks[row*stride]==ids[row+1]) ++row;
        greedy[9]=row;
        // Reuse the accepted row's watermark. Rejected frames can be overwritten.
        if (*work || advance(control,rows+ROW*row,live,(uint)picks[row*stride],vocab,0)<=0) {
            greedy[9]=-1; picks[0]=-1;
        }
    }
}
