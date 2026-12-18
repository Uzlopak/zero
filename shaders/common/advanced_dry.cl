// Look backwards from an end byte in a token, following preceding tokens
// when a custom UTF-8 separator straddles the tokenizer's byte boundaries.
static int ends_with(__global const uint *history, __global const uint *meta,
                     __global const uchar *bytes, uint vocab, uint pos, uint offset,
                     __global const uint *pattern, uint length) {
    for (uint j=length; j; --j) {
        while (!offset) {
            if (!pos) return 0;
            uint prev=history[--pos];
            if (prev>=vocab || !meta[3*prev+1]) return 0;
            offset=meta[3*prev+1];
        }
        if (bytes[meta[3*history[pos]]+(--offset)]!=pattern[j-1]) return 0;
    }
    return 1;
}
__attribute__((intel_reqd_sub_group_size(8)))
__attribute__((reqd_work_group_size(128,1,1)))
__kernel void advanced_dry(__global const uint *settings, __global const ulong *control,
                           __global const uint *meta, __global const uchar *bytes,
                           __global uint *lengths, uint vocab, uint rows, uint phase) {
    if (!settings[5]) return;
    __global const uint *history=(__global const uint *)control[0];
    __global uchar *breaks=(__global uchar *)control[1];
    __global const uint *patterns=(__global const uint *)control[2];
    const uint count=(uint)control[3], lane=get_global_id(0), stride=get_global_size(0);
    if (!phase) {
        for (size_t i=lane; i<(size_t)rows*vocab; i+=stride) lengths[i]=0;
        for (uint i=lane; i<count; i+=stride) {
            uint id=history[i];
            uint n=id<vocab ? meta[3*id+1] : 0;
            int stop=id>=vocab;
            uint cursor=1;
            for (uint b=0;b<patterns[0] && !stop;++b) {
                uint len=patterns[cursor++];
                for (uint off=1; off<=n && !stop; ++off)
                    stop=ends_with(history,meta,bytes,vocab,i,off,patterns+cursor,len);
                cursor+=len;
            }
            breaks[i]=(uchar)stop;
        }
        return;
    }
    // A row sees only the prompt, committed output and its own proposal prefix.
    uint row=get_group_id(1), end=count-(rows-row-1), start=end-min(end,settings[8]);
    uint allowed=settings[7];
    if (end-start<=allowed) return;
    lengths+=(size_t)row*vocab;
    for (uint i=start+allowed+lane; i<end; i+=stride) {
        uint next=history[i];
        if (next>=vocab || breaks[i]) continue;
        uint length=0, cap=min(i-start,settings[12]);
        while (length<cap) {
            uint left=i-1-length, right=end-1-length;
            if (breaks[left] || breaks[right] || history[left]!=history[right]) break;
            ++length;
        }
        if (length>=allowed) atomic_max(lengths+next,length);
    }
}
