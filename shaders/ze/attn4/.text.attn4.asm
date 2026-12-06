// attn4: causal grouped-query attention over one segment of the keys (port of shaders/qwen35_attn.comp; source shaders/ze/attn4.cl,
// generated from shaders/ze/attn_body.clh). A group owns one KV head, 4 token(s) and the query heads sharing that KV head (at most four);
// 256 work-items = 32 subgroups of 8 (native SIMD8: vector instructions are (8|M0)). Group x = token group, y = KV head, z = a run of 64-key chunks.
// Baseline from `ocloc compile -device arl-h -cl-intel-greater-than-4GB-buffer-required`; hand-kept from here on.
// Tokens: {$n} send scoreboard waits, {I@n}/{F@n}/{A@n} distance to the producing instruction.
//
// Arguments (inferred from use): q4*, partials*, keys*, values*, step*, heads, kv_heads. Scalar prologue: token range, count_of[t] = keys token t sees,
// chunk range [begin, end) of this segment (integer divisions by float reciprocal with a correction step).
// Shared local memory: query 16 slots x 64 float4 (16 KB), coeff[64 keys][16 slots] floats, peak/total/keep[16]; a slot is one (token, head).
// Per chunk of 64 keys: (1) scores: each subgroup takes keys, lane L loads float4 column part*8+L of the key and of each query; the score is a chain of
// fused multiply-adds from .w down to .x over the 8 parts, then the lane sum ((a0+a1)+(a2+a3))+((a4+a5)+(a6+a7)) times 1/16, written to coeff;
// barrier; (2) online softmax, one subgroup per slot: running peak (max), weights exp2((score - peak) * log2 e), total = total * decay + sum; barrier;
// (3) accumulate weight * value into the lane's channel accumulators after scaling them by the decay; barrier. Finally the accumulators, peak and total
// are stored as partials[(((token*heads + head) * segments + segment) * 258) + ...]: 256 sums, the peak, the total.
// Bit parity with Vulkan (see attn_body.clh): fma chains and sum order as the Vulkan compiler emits them.

// Prologue (compiler boilerplate): read the per-thread and cross-thread payload with block reads.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x20:ud              {I@2}
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mad (1|M0)               r127.2<1>:ud  r127.2<0;0>:ud    r127.0<0;0>:uw    0x60:uw              {I@1}
(W)     mov (8|M0)               r4.0<1>:ud    r1.0<1;1,0>:ud                  
(W)     send.dc0 (8|M0)          r1       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:uw              {$0.src}
(W)     send.dc0 (8|M0)          r3       r127    null:0  0x0            0x021842FD           {A@1,$1} // wr:1h+0, rd:1; oword aligned block read x2
        nop                    
        nop                    
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                              {$1.src}
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x021842FD           {A@1,$2} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r74.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($0,$2)                
(W)     mov (2|M0)               r2.0<1>:f     r5.0<1;1,0>:f                    {Compacted,A@1}
(W)     shl (1|M0)               r76.6<1>:d    r74.1<0;1,0>:d    2:w               {I@2}
(W)     send.ugm (1|M0)          r76      r2      null:0  0x0            0x02109580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r76.6<0;1,0>:ud   r76.1<0;1,0>:ud  {$3.dst}
(~f0.1) goto (8|M0)                          L20264                  L20264                
L384:
(W)     add (1|M0)               r76.4<1>:d    r76.6<0;1,0>:d    1:w              
(W)     add (1|M0)               r76.2<1>:d    r76.6<0;1,0>:d    2:w              
(W)     add (1|M0)               r75.6<1>:d    r76.6<0;1,0>:d    3:w              
(W)     cmp (1|M0)    (lt)f0.0   r2.1<1>:ud    r76.4<0;1,0>:ud   r76.1<0;1,0>:ud  {I@3}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     cmp (1|M0)    (lt)f1.1   r3.1<1>:ud    r76.2<0;1,0>:ud   r76.1<0;1,0>:ud  {I@3}
(W)     cmp (1|M0)    (lt)f1.0   r6.0<1>:ud    r75.6<0;1,0>:ud   r76.1<0;1,0>:ud  {I@3}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r5.3<0;1,0>:d     0:w              
(W)     add3 (1|M0)              r2.0<1>:d     r76.0<0;0>:d      r76.6<0;0>:d      2:w              
(W)     add3 (1|M0)              r3.0<1>:d     r76.0<0;0>:d      r76.6<0;0>:d      3:w              
(W)     add3 (1|M0)              r5.7<1>:d     r76.0<0;0>:d      r76.6<0;0>:d      4:w              
(W)     mov (8|M0)               r18.0<1>:w    0x76543210:v                              
(W)     add3 (1|M0)              r76.5<1>:d    r76.0<0;0>:d      r76.6<0;0>:d      1:w              
(W)     and (1|M0)               r76.3<1>:d    r2.0<0;1,0>:d     r2.1<0;1,0>:d    {I@5}
(W)     and (1|M0)               r75.7<1>:d    r3.0<0;1,0>:d     r3.1<0;1,0>:d    {I@5}
(W)     and (1|M0)               r75.5<1>:d    r5.7<0;1,0>:d     r6.0<0;1,0>:d    {I@5}
(~f0.0) goto (8|M0)                          L680                  L680                
L648:
(W)     mov (1|M0)               r75.4<1>:d    -1:w                              
        goto (8|M0)                          L680                  L1056                
L680:
        join (8|M0)                          L1056                                
L696:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r5.7<1>:f     r5.3<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r3.3<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r8.0<1>:f     r5.7<0;1,0>:f                    {@2,$4}
(W)     mov (1|M0)               r3.2<1>:f     r5.2<0;1,0>:ud                  
        sync.nop                             null                             {Compacted,$4.dst}
(W)     mad (1|M0)               r6.0<1>:f     r8.0<0;0>:f       r3.3<0;0>:f       r8.0<0>:f        {Compacted,F@2}
(W)     mov (1|M0)               r2.0<1>:ud    r5.7<0;1,0>:f                   
(W)     mov (1|M0)               r6.2<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r6.1<1>:f     r3.2<0;1,0>:f     r6.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r5.3<0;1,0>:d     -r2.0<0;1,0>:d   {Compacted,I@2}
(W)     add (1|M0)               r3.1<1>:d     r5.2<0;1,0>:d     -r6.2<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    r6.1<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r9.0<1>:f     r3.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r9.1<1>:f     r3.1<0;1,0>:ud                   {Compacted,I@2}
(W)     mov (1|M0)               r7.1<1>:f     r7.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r2.0<1>:f     r3.2<0;0>:f       r7.1<0;0>:f       -r5.7<0>:f       {F@1}
(W)     mad (1|M0)               r2.1<1>:f     r9.1<0;0>:f       r7.1<0;0>:f       -r9.0<0>:f      
(W)     add (1|M0)               r10.0<1>:f    r2.0<0;1,0>:f     r2.1<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r11.0<1>:f    r6.0<0;1,0>:f     r10.0<0;1,0>:f   {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r8.0<1>:ud    r11.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r8.1<1>:d     r8.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r8.1<0;1,0>:d     r5.6<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r12.0<1>:d    r8.1<0;1,0>:d     r5.3<0;1,0>:d   
(W)     add (1|M0)               r13.0<1>:d    r5.2<0;1,0>:d     -r12.0<0;1,0>:d  {Compacted,I@1}
(W)     cmp (1|M0)    (ge)f0.1   r16.0<1>:ud   r13.0<0;1,0>:ud   r5.3<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r75.4<1>:d    r8.0<0;0>:d       r7.0<0;0>:d       -r16.0<0>:d      {I@1}
L1056:
        join (8|M0)                          L20264                                
L1072:
(W)     add (1|M0)               r2.0<1>:d     r76.6<0;1,0>:d    4:w               {Compacted}
(W)     mov (1|M0)               r9.0<1>:f     -qnan(0x3FFFFF):f                              
(W)     sel (1|M0)    (lt)f0.0   r5.7<1>:ud    r2.0<0;1,0>:ud    r76.1<0;1,0>:ud  {I@1}
(W)     add3 (1|M0)              r3.0<1>:d     r76.0<0;0>:d      r5.7<0;0>:d       63:w               {I@1}
(W)     add (1|M0)               r75.3<1>:d    r76.0<0;1,0>:d    r5.7<0;1,0>:d   
(W)     shr (1|M0)               r18.5<1>:ud   r3.0<0;1,0>:ud    6:w               {I@2}
(W)     mov (1|M0)               r76.0<1>:f    0.0:f                               {Compacted,I@2}
(W)     addc (1|M0)              r6.0<1>:ud    r18.5<0;1,0>:ud   r5.6<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r19.0<1>:ud   r6.0<0;1,0>:ud    0xFFFFFFFF:ud              {AccWrEn,I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r18.4<1>:ud   r8.0<0;0>:ud      r7.0<0;0>:ud      r9.0<0>:ud       {A@1}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r18.4<0;1,0>:ud   0x1:uw              {I@1}
(f0.0)  goto (8|M0)                          L2480                  L2480                
L1264:
(W)     shr (1|M0)               r2.0<1>:ud    r5.6<0;1,0>:ud    20:w              
(W)     and (1|M0)               r3.0<1>:d     r5.6<0;1,0>:d     1048575:d              
(W)     mov (1|M0)               r6.1<1>:ud    0x49800000:ud                             
(W)     mov (1|M0)               r76.1<1>:f    r2.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r6.0<1>:f     r3.0<0;1,0>:ud                   {Compacted,I@2}
(W)     shr (1|M0)               r6.3<1>:ud    r18.4<0;1,0>:ud   8:w              
(W)     mad (1|M0)               r5.7<1>:f     r6.0<0;0>:f       r6.1<0;0>:f       r76.1<0>:f       {A@1}
(W)     mov (1|M0)               r7.0<1>:ud    0xB4E00000:ud                             
(W)     add (1|M0)               r6.2<1>:f     r5.7<0;1,0>:f     0.0:f               {F@1}
(W)     mov (1|M0)               r8.0<1>:f     r6.3<0;1,0>:ud                   {Compacted,I@2}
(W)     math.inv (1|M0)          r8.1<1>:f     r6.2<0;1,0>:f                    {@2,$5}
        sync.nop                             null                             {Compacted,$5.dst}
(W)     mad (1|M0)               r9.0<1>:f     r8.1<0;0>:f       r7.0<0;0>:f       r8.1<0>:f        {I@1}
(W)     shr (1|M0)               r13.1<1>:ud   r19.0<0;1,0>:ud   20:w              
(W)     shl (1|M0)               r3.0<1>:d     r18.4<0;1,0>:d    12:w               {Compacted}
(W)     mul (1|M0)               r9.1<1>:f     r9.0<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r10.0<1>:d    1044480:d                              
(W)     or (1|M0)                r5.7<1>:d     r13.1<0;1,0>:d    r3.0<0;1,0>:d    {I@2}
(W)     rndd (1|M0)              r2.0<1>:f     r9.1<0;1,0>:f                    {Compacted,F@1}
(W)     mul (1|M0)               r12.0<1>:f    r76.1<0;1,0>:f    -1.048576e+06:f               {Compacted}
(W)     bfn.0xF8 (1|M0)          r6.2<1>:ud    r5.7<0;0>:ud      r10.0<0;0>:d      r13.1<0>:ud      {I@1} // s0&s1|s2
(W)     mad (1|M0)               r2.1<1>:f     r8.0<0;0>:f       r2.0<0;0>:f       -r6.0<0>:f       {F@2}
(W)     mov (1|M0)               r11.0<1>:f    r6.2<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r13.0<1>:f    r2.1<0;0>:f       r2.0<0;0>:f       r12.0<0>:f       {Compacted,F@2}
(W)     mul (1|M0)               r2.1<1>:f     r6.0<0;1,0>:f     9.536743e-07:f               {Compacted}
(W)     mad (1|M0)               r7.0<1>:f     r11.0<0;0>:f      r6.1<0;0>:f       r13.0<0>:f       {Compacted,F@2}
(W)     mov (1|M0)               r14.0<1>:ud   0x80000000:ud                             
(W)     mul (1|M0)               r11.1<1>:f    r9.0<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@1}
(W)     and (1|M0)               r6.2<1>:d     r19.0<0;1,0>:d    1048575:d              
(W)     rndd (1|M0)              r9.4<1>:f     r11.1<0;1,0>:f                   {F@1}
(W)     mov (1|M0)               r7.0<1>:f     r6.2<0;1,0>:ud                   {Compacted,I@1}
(W)     mul (1|M0)               r2.2<1>:f     r2.1<0;1,0>:f     r9.4<0;1,0>:f    {F@2}
(W)     mad (1|M0)               r8.0<1>:f     r13.0<0;0>:f      r9.4<0;0>:f       -r76.1<0>:f     
(W)     rndd (1|M0)              r3.0<1>:f     r2.2<0;1,0>:f                    {Compacted,F@2}
(W)     mad (1|M0)               r2.0<1>:f     r8.0<0;0>:f       r14.0<0;0>:f      r9.4<0>:f        {Compacted,F@2}
(W)     mad (1|M0)               r9.1<1>:f     -r3.0<0;0>:f      r2.1<0;0>:f       r9.4<0>:f        {F@2}
(W)     mov (1|M0)               r7.2<1>:ud    0x53800000:ud                             
(W)     mad (1|M0)               r12.0<1>:f    r11.0<0;0>:f      -r6.1<0;0>:f      r9.1<0>:f        {F@1}
(W)     add (1|M0)               r5.7<1>:f     r2.0<0;1,0>:f     -r3.0<0;1,0>:f   {Compacted}
(W)     mad (1|M0)               r7.1<1>:f     r7.0<0;0>:f       r6.1<0;0>:f       r12.0<0>:f       {F@2}
(W)     mul (1|M0)               r3.2<1>:f     r76.1<0;1,0>:f    9.536743e-07:f              
(W)     mad (1|M0)               r10.0<1>:f    r7.1<0;0>:f       r7.2<0;0>:f       r5.7<0>:f        {A@1}
(W)     mul (1|M0)               r8.0<1>:f     r9.0<0;1,0>:f     r10.0<0;1,0>:f   {Compacted,F@1}
(W)     rndd (1|M0)              r9.5<1>:f     r8.0<0;1,0>:f                    {Compacted,F@1}
(W)     mov (1|M0)               r8.0<1>:d     r9.4<0;1,0>:f                    {Compacted,F@1}
(W)     mul (1|M0)               r12.2<1>:f    r2.1<0;1,0>:f     r9.5<0;1,0>:f   
(W)     mul (1|M0)               r3.3<1>:f     r3.2<0;1,0>:f     r9.5<0;1,0>:f   
(W)     rndd (1|M0)              r13.0<1>:f    r12.2<0;1,0>:f                   {Compacted,F@2}
(W)     rndd (1|M0)              r6.2<1>:f     r3.3<0;1,0>:f                    {F@2}
(W)     mad (1|M0)               r12.1<1>:f    r5.7<0;0>:f       r14.0<0;0>:f      r9.5<0>:f       
(W)     add (1|M0)               r3.0<1>:f     r12.0<0;1,0>:f    -r13.0<0;1,0>:f  {Compacted,F@3}
(W)     mad (1|M0)               r9.1<1>:f     -r6.2<0;0>:f      r3.2<0;0>:f       r9.5<0>:f        {F@3}
(W)     mad (1|M0)               r13.1<1>:f    -r13.0<0;0>:f     r2.1<0;0>:f       r9.5<0>:f       
(W)     add (1|M0)               r16.0<1>:f    r12.1<0;1,0>:f    -r6.2<0;1,0>:f   {F@4}
(W)     mad (1|M0)               r16.1<1>:f    r3.0<0;0>:f       -r6.1<0;0>:f      r9.1<0>:f        {F@3}
(W)     mad (1|M0)               r3.1<1>:f     r7.0<0;0>:f       -r6.1<0;0>:f      r13.1<0>:f       {F@3}
(W)     mad (1|M0)               r5.7<1>:f     r16.1<0;0>:f      r6.1<0;0>:f       r16.0<0>:f       {F@2}
(W)     mov (1|M0)               r3.0<1>:ud    0xCF800000:ud                             
(W)     mad (1|M0)               r2.0<1>:f     r3.1<0;0>:f       r6.1<0;0>:f       r5.7<0>:f        {F@1}
(W)     mov (1|M0)               r8.1<1>:d     r9.5<0;1,0>:f                   
(W)     mul (1|M0)               r8.2<1>:f     r9.0<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     rndd (1|M0)              r13.0<1>:f    r8.2<0;1,0>:f                    {Compacted,F@1}
(W)     mad (2|M0)               r7.0<1>:f     r16.0<1;0>:f      r76.0<1;0>:f      -r13.0<0>:f      {F@1}
(W)     mad (1|M0)               r7.2<1>:f     r3.1<0;0>:f       r6.0<0;0>:f       -r13.0<0>:f     
(W)     mul (1|M0)               r2.0<1>:f     r7.0<0;1,0>:f     0x2F800000:f               {Compacted,F@2}
(W)     mov (1|M0)               r10.1<1>:d    r7.1<0;1,0>:f                    {Compacted}
(W)     rndz (1|M0)              r8.3<1>:f     r2.0<0;1,0>:f                    {Compacted,F@1}
(W)     mov (1|M0)               r10.2<1>:d    r7.2<0;1,0>:f                   
(W)     mad (1|M0)               r6.0<1>:f     r7.0<0;0>:f       r3.0<0;0>:f       r8.3<0>:f        {Compacted,A@1}
(W)     asr (1|M0)               r10.3<1>:d    r10.1<0;1,0>:d    31:w               {I@2}
(W)     shl (1|M0)               r10.4<1>:d    r10.1<0;1,0>:d    20:w              
(W)     addc (1|M0)              r12.0<1>:ud   r10.2<0;1,0>:ud   0x0:ud              {AccWrEn,I@3}
(W)     mov (1|M0)               r9.1<1>:ud    r6.0<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r7.3<1>:d     r13.0<0;1,0>:f                   {Compacted}
(W)     shr (1|M0)               r11.0<1>:ud   r10.1<0;1,0>:ud   12:w              
(W)     asr (1|M0)               r8.2<1>:d     r10.2<0;1,0>:d    31:w              
(W)     shl (1|M0)               r5.7<1>:d     r10.3<0;1,0>:d    20:w               {I@7}
(W)     shl (1|M0)               r14.0<1>:d    r9.1<0;1,0>:d     8:w               {Compacted,I@5}
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r16.0<1>:ud   r12.0<0;1,0>:ud   r10.4<0;1,0>:ud  {AccWrEn}
(W)     or (1|M0)                r9.0<1>:d     r5.7<0;1,0>:d     r11.0<0;1,0>:d   {Compacted,I@4}
(W)     add3 (1|M0)              r15.0<1>:ud   r13.0<0;0>:ud     r14.0<0;0>:ud     r8.2<0>:ud       {I@3}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     cmp (8|M0)    (ge)f0.0   null<1>:ud    r16.0<0;1,0>:ud   r5.6<0;1,0>:ud   {I@4}
(W)     add3 (1|M0)              r5.7<1>:ud    r11.0<0;0>:ud     r15.0<0;0>:ud     r9.0<0>:ud       {I@2}
(W)     mov (1|M0)               r2.0<1>:w     -1:w                              
(W)     shl (1|M0)               r16.1<1>:d    r8.0<0;1,0>:d     20:w               {Compacted}
(W&f0.0) cmp (8|M0)   (eq)f0.0   null<1>:d     r5.7<0;1,0>:d     0:w               {I@3}
(W)     add (1|M0)               r10.0<1>:d    r7.3<0;1,0>:d     r8.1<0;1,0>:d   
(W&~f0.0) cmp (8|M0)  (gt)f0.0   null<1>:ud    r5.7<0;1,0>:ud    0x0:uw             
(W&f0.0) sel (1|M0)              r17.0<1>:d    r2.0<0;1,0>:w     0:w               {I@5}
(W)     add3 (1|M0)              r18.4<1>:d    r16.1<0;0>:d      r10.0<0;0>:d      -r17.0<0>:d      {I@1}
        goto (8|M0)                          L2480                  L2928                
L2480:
        join (8|M0)                          L2928                                
L2496:
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r5.6<0;1,0>:d     0:w              
(~f1.1) goto (8|M0)                          L2560                  L2560                
L2528:
(W)     mov (1|M0)               r18.4<1>:d    -1:w                              
        goto (8|M0)                          L2560                  L2928                
L2560:
        join (8|M0)                          L2928                                
L2576:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r5.7<1>:f     r5.6<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r3.3<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r8.0<1>:f     r5.7<0;1,0>:f                    {@2,$6}
(W)     mov (1|M0)               r3.2<1>:f     r19.0<0;1,0>:ud                  {Compacted}
        sync.nop                             null                             {Compacted,$6.dst}
(W)     mad (1|M0)               r6.0<1>:f     r8.0<0;0>:f       r3.3<0;0>:f       r8.0<0>:f        {Compacted,F@2}
(W)     mov (1|M0)               r2.0<1>:ud    r5.7<0;1,0>:f                   
(W)     mov (1|M0)               r6.2<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r6.1<1>:f     r3.2<0;1,0>:f     r6.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r5.6<0;1,0>:d     -r2.0<0;1,0>:d   {Compacted,I@2}
(W)     add (1|M0)               r3.1<1>:d     r19.0<0;1,0>:d    -r6.2<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    r6.1<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r9.0<1>:f     r3.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r9.1<1>:f     r3.1<0;1,0>:ud                   {Compacted,I@2}
(W)     mov (1|M0)               r7.1<1>:f     r7.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r2.0<1>:f     r3.2<0;0>:f       r7.1<0;0>:f       -r5.7<0>:f       {F@1}
(W)     mad (1|M0)               r2.1<1>:f     r9.1<0;0>:f       r7.1<0;0>:f       -r9.0<0>:f      
(W)     add (1|M0)               r10.0<1>:f    r2.0<0;1,0>:f     r2.1<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r11.0<1>:f    r6.0<0;1,0>:f     r10.0<0;1,0>:f   {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r8.0<1>:ud    r11.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r8.1<1>:d     r8.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r8.1<0;1,0>:d     r5.12<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r12.0<1>:d    r8.1<0;1,0>:d     r5.6<0;1,0>:d   
(W)     add (1|M0)               r13.0<1>:d    r19.0<0;1,0>:d    -r12.0<0;1,0>:d  {Compacted,I@1}
(W)     cmp (1|M0)    (ge)f0.0   r16.0<1>:ud   r13.0<0;1,0>:ud   r5.6<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r18.4<1>:d    r8.0<0;0>:d       r7.0<0;0>:d       -r16.0<0>:d      {I@1}
L2928:
        join (8|M0)                          L20264                                
L2944:
(W)     mov (2|M0)               r75.0<1>:d    r74.6<1;1,0>:d                  
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r1.0<1;1,0>:uw    0x400:uw             
(W)     mul (1|M0)               acc0.0<1>:d   r75.1<0;1,0>:d    r18.8<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r78.0<1>:d    r75.1<0;1,0>:d    r18.4<0;1,0>:d  
        mov (8|M0)               r77.0<1>:d    r1.0<1;1,0>:uw                  
(W)     add (1|M0)               r2.0<1>:d     r78.0<0;1,0>:d    r18.4<0;1,0>:d   {Compacted,I@2}
(W)     sel (1|M0)    (lt)f0.0   r75.2<1>:ud   r18.5<0;1,0>:ud   r2.0<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L4000                  L4000                
L3064:
        shr (8|M0)               r87.0<1>:ud   r77.0<1;1,0>:ud   6:w              
        and (8|M0)               r2.0<1>:w     r1.0<1;1,0>:w     63:w              
        and (8|M0)               r87.0<1>:d    r87.0<1;1,0>:d    3:w               {Compacted,I@2}
(W)     mul (1|M0)               acc0.0<1>:d   r75.0<0;1,0>:d    r75.8<0;1,0>:uw  {Compacted}
(W)     mov (1|M0)               r18.5<1>:d    r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r18.4<1>:d    r4.1<0;1,0>:d                   
        mov (8|M0)               r85.0<1>:f    r77.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r88.0<1>:d    r2.0<1;1,0>:uw                   {I@5}
(W)     mach (1|M0)              r12.0<1>:d    r75.0<0;1,0>:d    r75.4<0;1,0>:d   {Compacted}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r87.0<1;1,0>:ud   r75.4<0;1,0>:ud  {I@6}
L3192:
        shr (8|M0)    (eq)f0.1   r86.0<1>:ud   r85.0<1;1,0>:ud   8:w               {F@1}
(W)     mov (1|M0)               r5.14<1>:hf   0x1:hf                             
        sync.nop                             null                             {Compacted,$7.src}
(f1.1)  sel (8|M0)               r9.0<1>:uw    r5.14<0;1,0>:uw   0x0:uw              {F@1}
        cmp (8|M0)    (eq)f0.0   r2.0<1>:d     r86.0<1;1,0>:d    1:w               {Compacted,I@2}
(f0.1)  sel (8|M0)               r8.0<1>:d     r76.5<0;1,0>:d    0:w              
        cmp (8|M0)    (eq)f1.0   r3.0<1>:d     r86.0<1;1,0>:d    2:w              
        cmp (8|M0)    (eq)f0.1   r6.0<1>:d     r86.0<1;1,0>:d    3:w              
        bfn.0xD8 (8|M0)          r8.0<1>:ud    r2.0<1;0>:ud      r76.3<0;0>:ud     r8.0<1>:ud       {I@3} // s0&s1|~s0&s2
        bfn.0xD8 (8|M0)          r8.0<1>:ud    r3.0<1;0>:ud      r75.7<0;0>:ud     r8.0<1>:ud       {I@1} // s0&s1|~s0&s2
        bfn.0xD8 (8|M0)          r8.0<1>:ud    r6.0<1;0>:ud      r75.5<0;0>:ud     r8.0<1>:ud       {I@1} // s0&s1|~s0&s2
        cmp (8|M0)    (ne)f0.0   null<1>:d     r8.0<1;1,0>:d     0:w               {I@1}
(f0.0)  sel (8|M0)               r7.0<1>:uw    r5.14<0;1,0>:uw   0x0:uw             
        and (8|M0)    (ne)f0.0   null<1>:uw    r7.0<1;1,0>:uw    r9.0<1;1,0>:uw   {I@1}
(f0.0)  goto (8|M0)                          L3480                  L3480                
L3416:
        mov (8|M0)               r70.0<1>:ud   0x0:ud                             
        mov (8|M0)               r71.0<1>:ud   0x0:ud                             
        mov (8|M0)               r72.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r73.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L3480                  L3640                
L3480:
        join (8|M0)                          L3640                                
L3496:
        or (8|M0)                r8.0<1>:d     r76.6<0;1,0>:d    r86.0<1;1,0>:d   {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r8.0<1;1,0>:d     r5.4<0;1,0>:uw   {Compacted,I@1}
        mach (8|M0)              r8.0<1>:d     r8.0<1;1,0>:d     r5.2<0;1,0>:d    {Compacted}
        add3 (8|M0)              r8.0<1>:d     r8.0<1;0>:d       r12.0<0;0>:d      r87.0<1>:d       {I@1}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     6:w               {Compacted,I@1}
        or (8|M0)                r8.0<1>:d     r8.0<1;1,0>:d     r88.0<1;1,0>:d   {Compacted,I@1}
        shl (8|M0)               r2.0<1>:d     r8.0<1;1,0>:d     4:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    28:w              
        addc (8|M0)              r3.0<1>:ud    r2.0<1;1,0>:ud    r18.5<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r10.1<2>:ud   r6.0<1;0>:ud      r8.0<1;0>:ud      r18.4<0>:ud      {I@1}
        mov (8|M0)               r10.0<2>:d    r3.0<1;1,0>:d                   
// query fill (first use of this load shape): q4[((first_token + t) * heads + kv * group + h) * 64 + i % 64] into the shared query tile
        send.ugm (8|M0)          r70      r10     null:0  0x0            0x04403580           {A@1,$8} // wr:2+0, rd:4; load.ugm.d32x4.a64
L3640:
        join (8|M0)                          L3768                                
L3656:
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r85.0<1;1,0>:ud   0x300:uw             
        mov (8|M0)               r6.0<1>:f     r70.0<1;1,0>:f                   {Compacted,$8.dst}
        mov (8|M0)               r7.0<1>:f     r71.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r8.0<1>:f     r72.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r9.0<1>:f     r73.0<1;1,0>:f                   {Compacted}
        shl (8|M0)               r2.0<1>:d     r85.0<1;1,0>:d    4:w               {Compacted}
        send.slm (8|M0)          null     r2      r6:4    0x0            0x02003504           {A@1,$7} // wr:1+4, rd:0; store.slm.d32x4.a32
(~f0.0) goto (8|M0)                          L3768                  L3768                
L3744:
        add (8|M0)               r85.0<1>:d    r85.0<1;1,0>:d    256:w               {Compacted}
(W)     jmpi                                 L3192                                
L3768:
        join (8|M0)                          L4000                                
L3784:
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r1.0<1;1,0>:uw    0x10:uw             
(~f1.0) goto (8|M0)                          L4000                  L4000                
L3816:
        shl (8|M0)               r2.0<1>:w     r1.0<1;1,0>:w     2:w               {$7.src}
        mov (8|M0)               r7.0<1>:f     -inf:f                               {Compacted}
        or (8|M0)                r3.0<1>:w     r2.0<1;1,0>:w     20480:w               {I@1}
        or (8|M0)                r8.0<1>:w     r2.0<1;1,0>:w     20544:w              
        or (8|M0)                r2.0<1>:w     r2.0<1;1,0>:w     20608:w              
        mov (8|M0)               r10.0<1>:f    0.0:f                               {Compacted,$8.src}
        mov (8|M0)               r12.0<1>:f    1.0:f                               {Compacted}
        mov (8|M0)               r6.0<1>:ud    r3.0<1;1,0>:uw                   {I@3}
        mov (8|M0)               r9.0<1>:ud    r8.0<1;1,0>:uw                   {I@3}
        mov (8|M0)               r11.0<1>:ud   r2.0<1;1,0>:uw                   {I@3}
        send.slm (8|M0)          null     r6      r7:1    0x0            0x02000504           {A@3,$9} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r9      r10:1   0x0            0x02000504           {A@2,$10} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r11     r12:1   0x0            0x02000504           {A@1,$11} // wr:1+1, rd:0; store.slm.d32.a32
L4000:
        join (8|M0)                          L20264                                
L4016:
        sync.nop                             null                             {Compacted,$7.src}
(W)     send.slm (1|M0)          r2       r74     null:0  0x0            0x0210001F           {$12} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r74.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$12.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$13} // wr:1+0, rd:0; signal barrier
// Barrier 1: the query tile and the peak/total/keep initialization are visible to all subgroups. The chunk loop follows.
(W)     sync.bar                             null                            
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r78.0<0;1,0>:ud   r75.2<0;1,0>:ud 
(f0.1)  goto (8|M0)                          L4544                  L4544                
L4144:
        mov (8|M0)               r68.0<1>:ud   0x0:ud                             
        mov (8|M0)               r69.0<1>:ud   0x0:ud                             
        mov (8|M0)               r66.0<1>:ud   0x0:ud                             
        mov (8|M0)               r67.0<1>:ud   0x0:ud                             
        mov (8|M0)               r64.0<1>:ud   0x0:ud                             
        mov (8|M0)               r65.0<1>:ud   0x0:ud                             
        mov (8|M0)               r62.0<1>:ud   0x0:ud                             
        mov (8|M0)               r63.0<1>:ud   0x0:ud                             
        mov (8|M0)               r60.0<1>:ud   0x0:ud                             
        mov (8|M0)               r61.0<1>:ud   0x0:ud                             
        mov (8|M0)               r58.0<1>:ud   0x0:ud                             
        mov (8|M0)               r59.0<1>:ud   0x0:ud                             
        mov (8|M0)               r56.0<1>:ud   0x0:ud                             
        mov (8|M0)               r57.0<1>:ud   0x0:ud                             
        mov (8|M0)               r54.0<1>:ud   0x0:ud                             
        mov (8|M0)               r55.0<1>:ud   0x0:ud                             
        mov (8|M0)               r52.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r53.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r50.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r51.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r48.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r49.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r46.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r47.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r44.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r45.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r42.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r43.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r40.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r41.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r38.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r39.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L4544                  L14856                
L4544:
        join (8|M0)                          L14856                                
L4560:
(W)     mov (1|M0)               r70.2<1>:d    r74.8<0;1,0>:ub                  {$8.dst}
(W)     and (1|M0)               r2.0<2>:b     r74.8<0;1,0>:b    3:w              
        sync.nop                             null                             {Compacted,$13.src}
(W)     shr (1|M0)    (eq)f1.1   r3.0<1>:ud    r70.2<0;1,0>:ud   2:w               {I@2}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r2.0<0;1,0>:ub    r75.4<0;1,0>:ud  {I@2}
        mov (8|M0)               r80.0<1>:d    r18.0<1;1,0>:uw                 
(W)     shl (1|M0)               r70.1<1>:d    r70.2<0;1,0>:d    2:w              
(W&f1.1) sel (1|M0)              r5.7<1>:d     r76.5<0;1,0>:d    0:w              
(W)     cmp (1|M0)    (eq)f1.1   r2.0<1>:d     r3.0<0;1,0>:d     1:w               {I@5}
(W)     cmp (1|M0)    (eq)f0.0   r3.1<1>:d     r3.0<0;1,0>:d     2:w               {Compacted}
(W)     cmp (1|M0)    (eq)f1.1   r6.0<1>:d     r3.0<0;1,0>:d     3:w               {$9.src}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r18.0<1;1,0>:w    0:w              
(W)     bfn.0xD8 (1|M0)          r8.0<1>:ud    r2.0<0;0>:ud      r76.3<0;0>:ud     r5.7<0>:ud       {I@4} // s0&s1|~s0&s2
(W)     mov (1|M0)               r76.7<1>:d    r4.4<0;1,0>:d                   
        sync.nop                             null                             {Compacted,$10.src}
(W)     bfn.0xD8 (1|M0)          r9.0<1>:ud    r3.1<0;0>:ud      r75.7<0;0>:ud     r8.0<0>:ud       {I@2} // s0&s1|~s0&s2
(W)     mov (1|M0)               r70.5<1>:d    r4.5<0;1,0>:d                   
(W)     mov (1|M0)               r70.3<1>:d    r4.6<0;1,0>:d                   
(W)     mov (1|M0)               r4.1<1>:d     r4.7<0;1,0>:d                   
        mov (8|M0)               r68.0<1>:ud   0x0:ud                             
        mov (8|M0)               r69.0<1>:ud   0x0:ud                             
        mov (8|M0)               r66.0<1>:ud   0x0:ud                             
        mov (8|M0)               r67.0<1>:ud   0x0:ud                             
        mov (8|M0)               r64.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r65.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r62.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r63.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r60.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r61.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r58.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r59.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r56.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r57.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r54.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r55.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r52.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r53.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r50.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r51.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r48.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r49.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r46.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r47.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r44.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r45.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r42.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r43.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r40.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r41.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r38.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r39.0<1>:f    0.0:f                               {Compacted}
        shl (8|M0)               r79.0<1>:d    r80.0<1;1,0>:d    4:w               {Compacted}
(W&f0.1) cmp (8|M0)   (lt)f0.1   null<1>:uw    r74.8<0;1,0>:ub   0x10:uw             
(W)     or (1|M0)                r72.0<1>:d    r70.1<0;1,0>:d    20480:w              
(W)     add (1|M0)               r71.0<1>:d    r70.1<0;1,0>:d    20608:w              
(W)     add (1|M0)               r70.0<1>:d    r70.1<0;1,0>:d    20544:w              
(W)     bfn.0xD8 (1|M0)          r70.4<1>:ud   r6.0<0;0>:ud      r75.5<0;0>:ud     r9.0<0>:ud       // s0&s1|~s0&s2
L5216:
(W)     shl (1|M0)               r4.4<1>:d     r78.0<0;1,0>:d    6:w               {Compacted}
(W)     add (1|M0)               r2.0<1>:d     r75.3<0;1,0>:d    -r4.4<0;1,0>:d   {I@1}
(W)     sel (1|M0)    (lt)f0.0   r4.0<1>:ud    r2.0<0;1,0>:ud    0x40:uw              {I@1}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r4.0<0;1,0>:ud    r70.2<0;1,0>:ud  {I@1}
(~f0.0) goto (8|M0)                          L11296                  L11296                
L5288:
(W)     mov (1|M0)               r4.6<1>:d     r70.2<0;1,0>:d                  
L5304:
(W)     add (1|M0)               r2.0<1>:d     r4.4<0;1,0>:d     r4.6<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r4.5<1>:d     r4.6<0;1,0>:d     6:w              
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.6<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.3<0;1,0>:d    {Compacted,$14.src}
        mov (8|M0)               r100.0<1>:f   0.0:f                               {Compacted}
(W)     add (1|M0)               r5.7<1>:d     r3.0<0;1,0>:d     r75.0<0;1,0>:d   {Compacted,I@1}
        mov (8|M0)               r96.0<1>:f    0.0:f                               {Compacted}
(W)     shl (1|M0)               r6.0<1>:d     r5.7<0;1,0>:d     6:w               {Compacted,I@1}
        mov (8|M0)               r92.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r88.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r4.7<1>:d     0:w                              
        or (8|M0)                r81.0<1>:d    r6.0<0;1,0>:d     r80.0<1;1,0>:d   {Compacted,I@2}
L5424:
(W)     shl (1|M0)               r2.0<1>:d     r4.7<0;1,0>:d     3:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.7<1>:d     r4.7<0;1,0>:d     7:w              
        sync.allrd                           ($1,$2,$3,$4)                
        add (8|M0)               r8.0<1>:d     r81.0<1;1,0>:d    r2.0<0;1,0>:d    {Compacted,I@2}
(W)     or (1|M0)                r7.0<1>:d     r5.7<0;1,0>:d     1024:w               {Compacted,I@2}
        shl (8|M0)               r3.0<1>:d     r8.0<1;1,0>:d     4:w               {Compacted,I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    28:w              
        addc (8|M0)              r6.0<1>:ud    r3.0<1;1,0>:ud    r76.7<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r7.1<1>:d     r5.7<0;1,0>:d     2048:w              
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     or (1|M0)                r7.2<1>:d     r5.7<0;1,0>:d     3072:w              
        sync.allrd                           ($0,$8,$11)                
        add3 (8|M0)              r10.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r70.5<0>:ud      {I@2}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
        add (8|M0)               r2.0<1>:d     r79.0<1;1,0>:d    r5.7<0;1,0>:d    {Compacted}
// key / query-part loads for the score chain: keys[base + part * 8] (float4 per lane); the mad chain below is the score update
        send.ugm (8|M0)          r16      r10     null:0  0x0            0x04403580           {A@2,$5} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r9.0<1>:d     r79.0<1;1,0>:d    r7.0<0;1,0>:d    {Compacted}
        add (8|M0)               r3.0<1>:d     r79.0<1;1,0>:d    r7.1<0;1,0>:d    {Compacted}
        add (8|M0)               r12.0<1>:d    r79.0<1;1,0>:d    r7.2<0;1,0>:d    {Compacted,$15.src}
        send.slm (8|M0)          r22      r2      null:0  0x0            0x02403500           {A@4,$6} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r26      r9      null:0  0x0            0x02403500           {A@3,$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r30      r3      null:0  0x0            0x02403500           {A@2,$12} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r34      r12     null:0  0x0            0x02403500           {A@1,$14} // wr:1+0, rd:4; load.slm.d32x4.a32
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r4.7<0;1,0>:ud    0x7:uw             
        sync.allwr                           ($5,$6)                
        mad (8|M0)               acc0.0<1>:f   r88.0<1;0>:f      r25.0<1;0>:f      r19.0<1>:f       {Compacted,F@1}
        mad (8|M0)               acc1.0<1>:f   r92.0<1;0>:f      r29.0<1;0>:f      r19.0<1>:f       {Compacted,$7.dst}
        mad (8|M0)               acc2.0<1>:f   r96.0<1;0>:f      r33.0<1;0>:f      r19.0<1>:f       {Compacted,$12.dst}
        mad (8|M0)               acc3.0<1>:f   r100.0<1;0>:f     r37.0<1;0>:f      r19.0<1>:f       {Compacted,$14.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:f      r18.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r28.0<1;0>:f      r18.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r18.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r36.0<1;0>:f      r18.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r23.0<1;0>:f      r17.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r27.0<1;0>:f      r17.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r31.0<1;0>:f      r17.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r35.0<1;0>:f      r17.0<1>:f      
        mad (8|M0)               r88.0<1>:f    acc0.0<1;0>:f     r22.0<1;0>:f      r16.0<1>:f      
        mad (8|M0)               r92.0<1>:f    acc1.0<1;0>:f     r26.0<1;0>:f      r16.0<1>:f      
        mad (8|M0)               r96.0<1>:f    acc2.0<1;0>:f     r30.0<1;0>:f      r16.0<1>:f      
        mad (8|M0)               r100.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r16.0<1>:f      
(~f0.0) goto (8|M0)                          L6016                  L6016                
L5984:
(W)     add (1|M0)               r4.7<1>:d     r4.7<0;1,0>:d     1:w              
(W)     jmpi                                 L5424                                
L6016:
        join (8|M0)                          L11296                                
L6032:
(W)     mov (4|M0)               r9.0<1>:f     r88.0<1;1,0>:f                   {F@4}
(W)     mov (4|M0)               r71.4<1>:ud   r88.4<1;1,0>:ud                 
(~f1.0) goto (8|M0)                          L6208                  L6208                
L6080:
(W)     add (1|M0)               r2.0<1>:f     r9.0<0;1,0>:f     r9.1<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.1<1>:f     r9.2<0;1,0>:f     r9.3<0;1,0>:f   
(W)     add (1|M0)               r3.1<1>:f     r71.4<0;1,0>:f    r71.5<0;1,0>:f   {I@2}
(W)     add (1|M0)               r3.2<1>:f     r71.6<0;1,0>:f    r71.7<0;1,0>:f  
(W)     add (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r5.7<1>:f     r3.1<0;1,0>:f     r3.2<0;1,0>:f    {F@2}
(W)     add (1|M0)               r8.0<1>:d     r4.5<0;1,0>:d     16384:w              
(W)     add (1|M0)               r6.0<1>:f     r3.0<0;1,0>:f     r5.7<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r7.0<1>:f     r6.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     send.slm (1|M0)          null     r8      r7:1    0x0            0x02008504           {A@1,$5} // wr:1+1, rd:0; store.slm.d32x1t.a32
L6208:
        join (8|M0)                          L11296                                
L6224:
(W)     mov (4|M0)               r9.0<1>:f     r92.0<1;1,0>:f                  
(W)     mov (4|M0)               r71.4<1>:ud   r92.4<1;1,0>:ud                 
(~f1.0) goto (8|M0)                          L6400                  L6400                
L6272:
(W)     add (1|M0)               r2.0<1>:f     r9.0<0;1,0>:f     r9.1<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.1<1>:f     r9.2<0;1,0>:f     r9.3<0;1,0>:f   
(W)     add (1|M0)               r3.1<1>:f     r71.4<0;1,0>:f    r71.5<0;1,0>:f   {I@2}
(W)     add (1|M0)               r3.2<1>:f     r71.6<0;1,0>:f    r71.7<0;1,0>:f  
(W)     add (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r5.7<1>:f     r3.1<0;1,0>:f     r3.2<0;1,0>:f    {F@2}
(W)     add (1|M0)               r8.0<1>:d     r4.5<0;1,0>:d     16388:w               {$5.src}
(W)     add (1|M0)               r6.0<1>:f     r3.0<0;1,0>:f     r5.7<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r7.0<1>:f     r6.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     send.slm (1|M0)          null     r8      r7:1    0x0            0x02008504           {A@1,$6} // wr:1+1, rd:0; store.slm.d32x1t.a32
L6400:
        join (8|M0)                          L11296                                
L6416:
(W)     mov (4|M0)               r9.0<1>:f     r96.0<1;1,0>:f                  
(W)     mov (4|M0)               r71.4<1>:ud   r96.4<1;1,0>:ud                 
(~f1.0) goto (8|M0)                          L6600                  L6600                
L6464:
(W)     add (1|M0)               r2.0<1>:f     r9.0<0;1,0>:f     r9.1<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.1<1>:f     r9.2<0;1,0>:f     r9.3<0;1,0>:f   
(W)     add (1|M0)               r3.1<1>:f     r71.4<0;1,0>:f    r71.5<0;1,0>:f   {I@2}
(W)     add (1|M0)               r3.2<1>:f     r71.6<0;1,0>:f    r71.7<0;1,0>:f  
(W)     add (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r5.7<1>:f     r3.1<0;1,0>:f     r3.2<0;1,0>:f    {F@2}
        sync.nop                             null                             {Compacted,$6.src}
(W)     add (1|M0)               r8.0<1>:d     r4.5<0;1,0>:d     16392:w               {$5.src}
(W)     add (1|M0)               r6.0<1>:f     r3.0<0;1,0>:f     r5.7<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r7.0<1>:f     r6.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     send.slm (1|M0)          null     r8      r7:1    0x0            0x02008504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32x1t.a32
L6600:
        join (8|M0)                          L11296                                
L6616:
(W)     mov (4|M0)               r9.0<1>:f     r100.0<1;1,0>:f                 
(W)     mov (4|M0)               r71.4<1>:ud   r100.4<1;1,0>:ud                
(~f1.0) goto (8|M0)                          L6808                  L6808                
L6664:
(W)     add (1|M0)               r2.0<1>:f     r9.0<0;1,0>:f     r9.1<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.1<1>:f     r9.2<0;1,0>:f     r9.3<0;1,0>:f   
(W)     add (1|M0)               r3.1<1>:f     r71.4<0;1,0>:f    r71.5<0;1,0>:f   {I@2}
(W)     add (1|M0)               r3.2<1>:f     r71.6<0;1,0>:f    r71.7<0;1,0>:f  
(W)     add (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r5.7<1>:f     r3.1<0;1,0>:f     r3.2<0;1,0>:f    {F@2}
        sync.allrd                           ($6,$7)                
(W)     add (1|M0)               r8.0<1>:d     r4.5<0;1,0>:d     16396:w               {$5.src}
(W)     add (1|M0)               r6.0<1>:f     r3.0<0;1,0>:f     r5.7<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r7.0<1>:f     r6.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     send.slm (1|M0)          null     r8      r7:1    0x0            0x02008504           {A@1,$12} // wr:1+1, rd:0; store.slm.d32x1t.a32
L6808:
        join (8|M0)                          L11296                                
L6824:
        mov (8|M0)               r103.0<1>:ud  0x0:ud                             
        mov (8|M0)               r99.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r95.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r91.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r4.7<1>:d     0:w                              
L6880:
(W)     shl (1|M0)               r2.0<1>:d     r4.7<0;1,0>:d     3:w               {Compacted,I@1}
(W)     shl (1|M0)               r5.7<1>:d     r4.7<0;1,0>:d     7:w              
        sync.allrd                           ($5,$6,$7,$12)                
        add (8|M0)               r8.0<1>:d     r81.0<1;1,0>:d    r2.0<0;1,0>:d    {Compacted,I@2}
(W)     or (1|M0)                r7.0<1>:d     r5.7<0;1,0>:d     4096:w               {I@2}
        shl (8|M0)               r3.0<1>:d     r8.0<1;1,0>:d     4:w               {Compacted,I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    28:w              
        addc (8|M0)              r6.0<1>:ud    r3.0<1;1,0>:ud    r76.7<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r7.1<1>:d     r5.7<0;1,0>:d     5120:w              
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     or (1|M0)                r7.2<1>:d     r5.7<0;1,0>:d     6144:w              
        add3 (8|M0)              r10.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r70.5<0>:ud      {I@2}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
(W)     or (1|M0)                r2.0<1>:d     r5.7<0;1,0>:d     7168:w              
// key / query-part loads for the score chain: keys[base + part * 8] (float4 per lane); the mad chain below is the score update
        send.ugm (8|M0)          r16      r10     null:0  0x0            0x04403580           {A@2,$15} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r9.0<1>:d     r79.0<1;1,0>:d    r7.0<0;1,0>:d    {Compacted}
        add (8|M0)               r3.0<1>:d     r79.0<1;1,0>:d    r7.1<0;1,0>:d    {Compacted}
        add (8|M0)               r12.0<1>:d    r79.0<1;1,0>:d    r7.2<0;1,0>:d    {Compacted}
        add (8|M0)               r13.0<1>:d    r79.0<1;1,0>:d    r2.0<0;1,0>:d    {Compacted,I@4}
        send.slm (8|M0)          r22      r9      null:0  0x0            0x02403500           {A@4,$0} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r26      r3      null:0  0x0            0x02403500           {A@3,$9} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r30      r12     null:0  0x0            0x02403500           {A@2,$10} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r34      r13     null:0  0x0            0x02403500           {A@1,$11} // wr:1+0, rd:4; load.slm.d32x4.a32
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r4.7<0;1,0>:ud    0x7:uw             
        sync.allwr                           ($0,$15)                
        mad (8|M0)               acc0.0<1>:f   r91.0<1;0>:f      r25.0<1;0>:f      r19.0<1>:f       {Compacted,F@1}
        mad (8|M0)               acc1.0<1>:f   r95.0<1;0>:f      r29.0<1;0>:f      r19.0<1>:f       {Compacted,$9.dst}
        mad (8|M0)               acc2.0<1>:f   r99.0<1;0>:f      r33.0<1;0>:f      r19.0<1>:f       {Compacted,$10.dst}
        mad (8|M0)               acc3.0<1>:f   r103.0<1;0>:f     r37.0<1;0>:f      r19.0<1>:f       {Compacted,$11.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:f      r18.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r28.0<1;0>:f      r18.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r18.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r36.0<1;0>:f      r18.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r23.0<1;0>:f      r17.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r27.0<1;0>:f      r17.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r31.0<1;0>:f      r17.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r35.0<1;0>:f      r17.0<1>:f      
        mad (8|M0)               r91.0<1>:f    acc0.0<1;0>:f     r22.0<1;0>:f      r16.0<1>:f      
        mad (8|M0)               r95.0<1>:f    acc1.0<1;0>:f     r26.0<1;0>:f      r16.0<1>:f      
        mad (8|M0)               r99.0<1>:f    acc2.0<1;0>:f     r30.0<1;0>:f      r16.0<1>:f      
        mad (8|M0)               r103.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r16.0<1>:f      
(~f1.1) goto (8|M0)                          L7480                  L7480                
L7448:
(W)     add (1|M0)               r4.7<1>:d     r4.7<0;1,0>:d     1:w              
(W)     jmpi                                 L6880                                
L7480:
        join (8|M0)                          L11296                                
L7496:
(W)     mov (4|M0)               r9.0<1>:f     r91.0<1;1,0>:f                   {F@4}
(W)     mov (4|M0)               r71.4<1>:ud   r91.4<1;1,0>:ud                 
(~f1.0) goto (8|M0)                          L7672                  L7672                
L7544:
(W)     add (1|M0)               r2.0<1>:f     r9.0<0;1,0>:f     r9.1<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.1<1>:f     r9.2<0;1,0>:f     r9.3<0;1,0>:f   
(W)     add (1|M0)               r3.1<1>:f     r71.4<0;1,0>:f    r71.5<0;1,0>:f   {I@2}
(W)     add (1|M0)               r3.2<1>:f     r71.6<0;1,0>:f    r71.7<0;1,0>:f  
(W)     add (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r5.7<1>:f     r3.1<0;1,0>:f     r3.2<0;1,0>:f    {F@2}
(W)     add (1|M0)               r8.0<1>:d     r4.5<0;1,0>:d     16400:w              
(W)     add (1|M0)               r6.0<1>:f     r3.0<0;1,0>:f     r5.7<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r7.0<1>:f     r6.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     send.slm (1|M0)          null     r8      r7:1    0x0            0x02008504           {A@1,$13} // wr:1+1, rd:0; store.slm.d32x1t.a32
L7672:
        join (8|M0)                          L11296                                
L7688:
(W)     mov (4|M0)               r9.0<1>:f     r95.0<1;1,0>:f                  
(W)     mov (4|M0)               r71.4<1>:ud   r95.4<1;1,0>:ud                 
(~f1.0) goto (8|M0)                          L7864                  L7864                
L7736:
(W)     add (1|M0)               r2.0<1>:f     r9.0<0;1,0>:f     r9.1<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.1<1>:f     r9.2<0;1,0>:f     r9.3<0;1,0>:f   
(W)     add (1|M0)               r3.1<1>:f     r71.4<0;1,0>:f    r71.5<0;1,0>:f   {I@2}
(W)     add (1|M0)               r3.2<1>:f     r71.6<0;1,0>:f    r71.7<0;1,0>:f  
(W)     add (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r5.7<1>:f     r3.1<0;1,0>:f     r3.2<0;1,0>:f    {F@2}
(W)     add (1|M0)               r8.0<1>:d     r4.5<0;1,0>:d     16404:w               {$13.src}
(W)     add (1|M0)               r6.0<1>:f     r3.0<0;1,0>:f     r5.7<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r7.0<1>:f     r6.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     send.slm (1|M0)          null     r8      r7:1    0x0            0x02008504           {A@1,$8} // wr:1+1, rd:0; store.slm.d32x1t.a32
L7864:
        join (8|M0)                          L11296                                
L7880:
(W)     mov (4|M0)               r9.0<1>:f     r99.0<1;1,0>:f                  
(W)     mov (4|M0)               r71.4<1>:ud   r99.4<1;1,0>:ud                 
(~f1.0) goto (8|M0)                          L8064                  L8064                
L7928:
(W)     add (1|M0)               r2.0<1>:f     r9.0<0;1,0>:f     r9.1<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.1<1>:f     r9.2<0;1,0>:f     r9.3<0;1,0>:f   
(W)     add (1|M0)               r3.1<1>:f     r71.4<0;1,0>:f    r71.5<0;1,0>:f   {I@2}
(W)     add (1|M0)               r3.2<1>:f     r71.6<0;1,0>:f    r71.7<0;1,0>:f  
(W)     add (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r5.7<1>:f     r3.1<0;1,0>:f     r3.2<0;1,0>:f    {F@2}
        sync.nop                             null                             {Compacted,$8.src}
(W)     add (1|M0)               r8.0<1>:d     r4.5<0;1,0>:d     16408:w               {$13.src}
(W)     add (1|M0)               r6.0<1>:f     r3.0<0;1,0>:f     r5.7<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r7.0<1>:f     r6.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     send.slm (1|M0)          null     r8      r7:1    0x0            0x02008504           {A@1,$14} // wr:1+1, rd:0; store.slm.d32x1t.a32
L8064:
        join (8|M0)                          L11296                                
L8080:
(W)     mov (4|M0)               r9.0<1>:f     r103.0<1;1,0>:f                 
(W)     mov (4|M0)               r71.4<1>:ud   r103.4<1;1,0>:ud                
(~f1.0) goto (8|M0)                          L8272                  L8272                
L8128:
(W)     add (1|M0)               r2.0<1>:f     r9.0<0;1,0>:f     r9.1<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.1<1>:f     r9.2<0;1,0>:f     r9.3<0;1,0>:f   
(W)     add (1|M0)               r3.1<1>:f     r71.4<0;1,0>:f    r71.5<0;1,0>:f   {I@2}
(W)     add (1|M0)               r3.2<1>:f     r71.6<0;1,0>:f    r71.7<0;1,0>:f  
(W)     add (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r5.7<1>:f     r3.1<0;1,0>:f     r3.2<0;1,0>:f    {F@2}
        sync.allrd                           ($8,$14)                
(W)     add (1|M0)               r8.0<1>:d     r4.5<0;1,0>:d     16412:w               {$13.src}
(W)     add (1|M0)               r6.0<1>:f     r3.0<0;1,0>:f     r5.7<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r7.0<1>:f     r6.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     send.slm (1|M0)          null     r8      r7:1    0x0            0x02008504           {A@1,$15} // wr:1+1, rd:0; store.slm.d32x1t.a32
L8272:
        join (8|M0)                          L11296                                
L8288:
        mov (8|M0)               r102.0<1>:ud  0x0:ud                             
        mov (8|M0)               r98.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r94.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r90.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r4.7<1>:d     0:w                              
L8344:
(W)     shl (1|M0)               r2.0<1>:d     r4.7<0;1,0>:d     3:w               {Compacted,I@1}
(W)     shl (1|M0)               r5.7<1>:d     r4.7<0;1,0>:d     7:w              
        sync.allrd                           ($8,$13,$14,$15)                
        add (8|M0)               r8.0<1>:d     r81.0<1;1,0>:d    r2.0<0;1,0>:d    {Compacted,I@2}
(W)     or (1|M0)                r7.0<1>:d     r5.7<0;1,0>:d     8192:w               {I@2}
        shl (8|M0)               r3.0<1>:d     r8.0<1;1,0>:d     4:w               {Compacted,I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    28:w              
        addc (8|M0)              r6.0<1>:ud    r3.0<1;1,0>:ud    r76.7<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r7.1<1>:d     r5.7<0;1,0>:d     9216:w              
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     or (1|M0)                r7.2<1>:d     r5.7<0;1,0>:d     10240:w              
        add3 (8|M0)              r10.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r70.5<0>:ud      {I@2}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
(W)     or (1|M0)                r2.0<1>:d     r5.7<0;1,0>:d     11264:w              
// key / query-part loads for the score chain: keys[base + part * 8] (float4 per lane); the mad chain below is the score update
        send.ugm (8|M0)          r16      r10     null:0  0x0            0x04403580           {A@2,$0} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r9.0<1>:d     r79.0<1;1,0>:d    r7.0<0;1,0>:d    {Compacted}
        add (8|M0)               r3.0<1>:d     r79.0<1;1,0>:d    r7.1<0;1,0>:d    {Compacted}
        add (8|M0)               r12.0<1>:d    r79.0<1;1,0>:d    r7.2<0;1,0>:d    {Compacted}
        add (8|M0)               r13.0<1>:d    r79.0<1;1,0>:d    r2.0<0;1,0>:d    {Compacted,I@4}
        send.slm (8|M0)          r22      r9      null:0  0x0            0x02403500           {A@4,$9} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r26      r3      null:0  0x0            0x02403500           {A@3,$10} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r30      r12     null:0  0x0            0x02403500           {A@2,$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r34      r13     null:0  0x0            0x02403500           {A@1,$4} // wr:1+0, rd:4; load.slm.d32x4.a32
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r4.7<0;1,0>:ud    0x7:uw             
        sync.allwr                           ($0,$9)                
        mad (8|M0)               acc0.0<1>:f   r90.0<1;0>:f      r25.0<1;0>:f      r19.0<1>:f       {Compacted,F@1}
        mad (8|M0)               acc1.0<1>:f   r94.0<1;0>:f      r29.0<1;0>:f      r19.0<1>:f       {Compacted,$10.dst}
        mad (8|M0)               acc2.0<1>:f   r98.0<1;0>:f      r33.0<1;0>:f      r19.0<1>:f       {Compacted,$11.dst}
        mad (8|M0)               acc3.0<1>:f   r102.0<1;0>:f     r37.0<1;0>:f      r19.0<1>:f       {Compacted,$4.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:f      r18.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r28.0<1;0>:f      r18.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r18.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r36.0<1;0>:f      r18.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r23.0<1;0>:f      r17.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r27.0<1;0>:f      r17.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r31.0<1;0>:f      r17.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r35.0<1;0>:f      r17.0<1>:f      
        mad (8|M0)               r90.0<1>:f    acc0.0<1;0>:f     r22.0<1;0>:f      r16.0<1>:f      
        mad (8|M0)               r94.0<1>:f    acc1.0<1;0>:f     r26.0<1;0>:f      r16.0<1>:f      
        mad (8|M0)               r98.0<1>:f    acc2.0<1;0>:f     r30.0<1;0>:f      r16.0<1>:f      
        mad (8|M0)               r102.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r16.0<1>:f      
(~f0.0) goto (8|M0)                          L8944                  L8944                
L8912:
(W)     add (1|M0)               r4.7<1>:d     r4.7<0;1,0>:d     1:w              
(W)     jmpi                                 L8344                                
L8944:
        join (8|M0)                          L11296                                
L8960:
(W)     mov (4|M0)               r9.0<1>:f     r90.0<1;1,0>:f                   {F@4}
(W)     mov (4|M0)               r71.4<1>:ud   r90.4<1;1,0>:ud                 
(~f1.0) goto (8|M0)                          L9136                  L9136                
L9008:
(W)     add (1|M0)               r2.0<1>:f     r9.0<0;1,0>:f     r9.1<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.1<1>:f     r9.2<0;1,0>:f     r9.3<0;1,0>:f   
(W)     add (1|M0)               r3.1<1>:f     r71.4<0;1,0>:f    r71.5<0;1,0>:f   {I@2}
(W)     add (1|M0)               r3.2<1>:f     r71.6<0;1,0>:f    r71.7<0;1,0>:f  
(W)     add (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r5.7<1>:f     r3.1<0;1,0>:f     r3.2<0;1,0>:f    {F@2}
(W)     add (1|M0)               r8.0<1>:d     r4.5<0;1,0>:d     16416:w              
(W)     add (1|M0)               r6.0<1>:f     r3.0<0;1,0>:f     r5.7<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r7.0<1>:f     r6.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     send.slm (1|M0)          null     r8      r7:1    0x0            0x02008504           {A@1,$9} // wr:1+1, rd:0; store.slm.d32x1t.a32
L9136:
        join (8|M0)                          L11296                                
L9152:
(W)     mov (4|M0)               r9.0<1>:f     r94.0<1;1,0>:f                  
(W)     mov (4|M0)               r71.4<1>:ud   r94.4<1;1,0>:ud                 
(~f1.0) goto (8|M0)                          L9328                  L9328                
L9200:
(W)     add (1|M0)               r2.0<1>:f     r9.0<0;1,0>:f     r9.1<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.1<1>:f     r9.2<0;1,0>:f     r9.3<0;1,0>:f   
(W)     add (1|M0)               r3.1<1>:f     r71.4<0;1,0>:f    r71.5<0;1,0>:f   {I@2}
(W)     add (1|M0)               r3.2<1>:f     r71.6<0;1,0>:f    r71.7<0;1,0>:f  
(W)     add (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r5.7<1>:f     r3.1<0;1,0>:f     r3.2<0;1,0>:f    {F@2}
(W)     add (1|M0)               r8.0<1>:d     r4.5<0;1,0>:d     16420:w               {$9.src}
(W)     add (1|M0)               r6.0<1>:f     r3.0<0;1,0>:f     r5.7<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r7.0<1>:f     r6.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     send.slm (1|M0)          null     r8      r7:1    0x0            0x02008504           {A@1,$0} // wr:1+1, rd:0; store.slm.d32x1t.a32
L9328:
        join (8|M0)                          L11296                                
L9344:
(W)     mov (4|M0)               r9.0<1>:f     r98.0<1;1,0>:f                  
(W)     mov (4|M0)               r71.4<1>:ud   r98.4<1;1,0>:ud                 
(~f1.0) goto (8|M0)                          L9528                  L9528                
L9392:
(W)     add (1|M0)               r2.0<1>:f     r9.0<0;1,0>:f     r9.1<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.1<1>:f     r9.2<0;1,0>:f     r9.3<0;1,0>:f   
(W)     add (1|M0)               r3.1<1>:f     r71.4<0;1,0>:f    r71.5<0;1,0>:f   {I@2}
(W)     add (1|M0)               r3.2<1>:f     r71.6<0;1,0>:f    r71.7<0;1,0>:f  
(W)     add (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r5.7<1>:f     r3.1<0;1,0>:f     r3.2<0;1,0>:f    {F@2}
        sync.nop                             null                             {Compacted,$0.src}
(W)     add (1|M0)               r8.0<1>:d     r4.5<0;1,0>:d     16424:w               {$9.src}
(W)     add (1|M0)               r6.0<1>:f     r3.0<0;1,0>:f     r5.7<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r7.0<1>:f     r6.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     send.slm (1|M0)          null     r8      r7:1    0x0            0x02008504           {A@1,$10} // wr:1+1, rd:0; store.slm.d32x1t.a32
L9528:
        join (8|M0)                          L11296                                
L9544:
(W)     mov (4|M0)               r9.0<1>:f     r102.0<1;1,0>:f                 
(W)     mov (4|M0)               r71.4<1>:ud   r102.4<1;1,0>:ud                
(~f1.0) goto (8|M0)                          L9736                  L9736                
L9592:
(W)     add (1|M0)               r2.0<1>:f     r9.0<0;1,0>:f     r9.1<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.1<1>:f     r9.2<0;1,0>:f     r9.3<0;1,0>:f   
(W)     add (1|M0)               r3.1<1>:f     r71.4<0;1,0>:f    r71.5<0;1,0>:f   {I@2}
(W)     add (1|M0)               r3.2<1>:f     r71.6<0;1,0>:f    r71.7<0;1,0>:f  
(W)     add (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r5.7<1>:f     r3.1<0;1,0>:f     r3.2<0;1,0>:f    {F@2}
        sync.allrd                           ($0,$10)                
(W)     add (1|M0)               r8.0<1>:d     r4.5<0;1,0>:d     16428:w               {$9.src}
(W)     add (1|M0)               r6.0<1>:f     r3.0<0;1,0>:f     r5.7<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r7.0<1>:f     r6.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     send.slm (1|M0)          null     r8      r7:1    0x0            0x02008504           {A@1,$11} // wr:1+1, rd:0; store.slm.d32x1t.a32
L9736:
        join (8|M0)                          L11296                                
L9752:
        mov (8|M0)               r101.0<1>:ud  0x0:ud                             
        mov (8|M0)               r97.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r93.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r89.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r4.7<1>:d     0:w                              
L9808:
(W)     shl (1|M0)               r2.0<1>:d     r4.7<0;1,0>:d     3:w               {Compacted,I@1}
(W)     shl (1|M0)               r5.7<1>:d     r4.7<0;1,0>:d     7:w              
        sync.allrd                           ($0,$9,$10,$11)                
        add (8|M0)               r8.0<1>:d     r81.0<1;1,0>:d    r2.0<0;1,0>:d    {Compacted,I@2}
(W)     or (1|M0)                r7.0<1>:d     r5.7<0;1,0>:d     12288:w               {I@2}
        shl (8|M0)               r3.0<1>:d     r8.0<1;1,0>:d     4:w               {Compacted,I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    28:w              
        addc (8|M0)              r6.0<1>:ud    r3.0<1;1,0>:ud    r76.7<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r7.1<1>:d     r5.7<0;1,0>:d     13312:w              
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     or (1|M0)                r7.2<1>:d     r5.7<0;1,0>:d     14336:w              
        add3 (8|M0)              r10.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r70.5<0>:ud      {I@2}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
(W)     or (1|M0)                r2.0<1>:d     r5.7<0;1,0>:d     15360:w              
// key / query-part loads for the score chain: keys[base + part * 8] (float4 per lane); the mad chain below is the score update
        send.ugm (8|M0)          r16      r10     null:0  0x0            0x04403580           {A@2,$5} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r9.0<1>:d     r79.0<1;1,0>:d    r7.0<0;1,0>:d    {Compacted}
        add (8|M0)               r3.0<1>:d     r79.0<1;1,0>:d    r7.1<0;1,0>:d    {Compacted}
        add (8|M0)               r12.0<1>:d    r79.0<1;1,0>:d    r7.2<0;1,0>:d    {Compacted}
        add (8|M0)               r13.0<1>:d    r79.0<1;1,0>:d    r2.0<0;1,0>:d    {Compacted,I@4}
        send.slm (8|M0)          r22      r9      null:0  0x0            0x02403500           {A@4,$6} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r26      r3      null:0  0x0            0x02403500           {A@3,$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r30      r12     null:0  0x0            0x02403500           {A@2,$12} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r34      r13     null:0  0x0            0x02403500           {A@1,$13} // wr:1+0, rd:4; load.slm.d32x4.a32
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r4.7<0;1,0>:ud    0x7:uw             
        sync.allwr                           ($5,$6)                
        mad (8|M0)               acc0.0<1>:f   r89.0<1;0>:f      r25.0<1;0>:f      r19.0<1>:f       {Compacted,F@1}
        mad (8|M0)               acc1.0<1>:f   r93.0<1;0>:f      r29.0<1;0>:f      r19.0<1>:f       {Compacted,$7.dst}
        mad (8|M0)               acc2.0<1>:f   r97.0<1;0>:f      r33.0<1;0>:f      r19.0<1>:f       {Compacted,$12.dst}
        mad (8|M0)               acc3.0<1>:f   r101.0<1;0>:f     r37.0<1;0>:f      r19.0<1>:f       {Compacted,$13.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:f      r18.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r28.0<1;0>:f      r18.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r18.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r36.0<1;0>:f      r18.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r23.0<1;0>:f      r17.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r27.0<1;0>:f      r17.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r31.0<1;0>:f      r17.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r35.0<1;0>:f      r17.0<1>:f      
        mad (8|M0)               r89.0<1>:f    acc0.0<1;0>:f     r22.0<1;0>:f      r16.0<1>:f      
        mad (8|M0)               r93.0<1>:f    acc1.0<1;0>:f     r26.0<1;0>:f      r16.0<1>:f      
        mad (8|M0)               r97.0<1>:f    acc2.0<1;0>:f     r30.0<1;0>:f      r16.0<1>:f      
        mad (8|M0)               r101.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r16.0<1>:f      
(~f1.1) goto (8|M0)                          L10408                  L10408                
L10376:
(W)     add (1|M0)               r4.7<1>:d     r4.7<0;1,0>:d     1:w              
(W)     jmpi                                 L9808                                
L10408:
        join (8|M0)                          L11296                                
L10424:
(W)     mov (4|M0)               r9.0<1>:f     r89.0<1;1,0>:f                   {F@4}
(W)     mov (4|M0)               r71.4<1>:ud   r89.4<1;1,0>:ud                 
(~f1.0) goto (8|M0)                          L10600                  L10600                
L10472:
(W)     add (1|M0)               r2.0<1>:f     r9.0<0;1,0>:f     r9.1<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.1<1>:f     r9.2<0;1,0>:f     r9.3<0;1,0>:f   
(W)     add (1|M0)               r3.1<1>:f     r71.4<0;1,0>:f    r71.5<0;1,0>:f   {I@2}
(W)     add (1|M0)               r3.2<1>:f     r71.6<0;1,0>:f    r71.7<0;1,0>:f  
(W)     add (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r5.7<1>:f     r3.1<0;1,0>:f     r3.2<0;1,0>:f    {F@2}
(W)     add (1|M0)               r8.0<1>:d     r4.5<0;1,0>:d     16432:w              
(W)     add (1|M0)               r6.0<1>:f     r3.0<0;1,0>:f     r5.7<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r7.0<1>:f     r6.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     send.slm (1|M0)          null     r8      r7:1    0x0            0x02008504           {A@1,$3} // wr:1+1, rd:0; store.slm.d32x1t.a32
L10600:
        join (8|M0)                          L11296                                
L10616:
(W)     mov (4|M0)               r9.0<1>:f     r93.0<1;1,0>:f                  
(W)     mov (4|M0)               r71.4<1>:ud   r93.4<1;1,0>:ud                 
(~f1.0) goto (8|M0)                          L10792                  L10792                
L10664:
(W)     add (1|M0)               r2.0<1>:f     r9.0<0;1,0>:f     r9.1<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.1<1>:f     r9.2<0;1,0>:f     r9.3<0;1,0>:f   
(W)     add (1|M0)               r3.1<1>:f     r71.4<0;1,0>:f    r71.5<0;1,0>:f   {I@2}
(W)     add (1|M0)               r3.2<1>:f     r71.6<0;1,0>:f    r71.7<0;1,0>:f  
(W)     add (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r5.7<1>:f     r3.1<0;1,0>:f     r3.2<0;1,0>:f    {F@2}
(W)     add (1|M0)               r8.0<1>:d     r4.5<0;1,0>:d     16436:w               {$3.src}
(W)     add (1|M0)               r6.0<1>:f     r3.0<0;1,0>:f     r5.7<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r7.0<1>:f     r6.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     send.slm (1|M0)          null     r8      r7:1    0x0            0x02008504           {A@1,$1} // wr:1+1, rd:0; store.slm.d32x1t.a32
L10792:
        join (8|M0)                          L11296                                
L10808:
(W)     mov (4|M0)               r9.0<1>:f     r97.0<1;1,0>:f                  
(W)     mov (4|M0)               r71.4<1>:ud   r97.4<1;1,0>:ud                 
(~f1.0) goto (8|M0)                          L10992                  L10992                
L10856:
(W)     add (1|M0)               r2.0<1>:f     r9.0<0;1,0>:f     r9.1<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.1<1>:f     r9.2<0;1,0>:f     r9.3<0;1,0>:f   
(W)     add (1|M0)               r3.1<1>:f     r71.4<0;1,0>:f    r71.5<0;1,0>:f   {I@2}
(W)     add (1|M0)               r3.2<1>:f     r71.6<0;1,0>:f    r71.7<0;1,0>:f  
(W)     add (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r5.7<1>:f     r3.1<0;1,0>:f     r3.2<0;1,0>:f    {F@2}
        sync.nop                             null                             {Compacted,$1.src}
(W)     add (1|M0)               r8.0<1>:d     r4.5<0;1,0>:d     16440:w               {$3.src}
(W)     add (1|M0)               r6.0<1>:f     r3.0<0;1,0>:f     r5.7<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r7.0<1>:f     r6.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     send.slm (1|M0)          null     r8      r7:1    0x0            0x02008504           {A@1,$2} // wr:1+1, rd:0; store.slm.d32x1t.a32
L10992:
        join (8|M0)                          L11296                                
L11008:
(W)     mov (4|M0)               r9.0<1>:f     r101.0<1;1,0>:f                 
(W)     mov (4|M0)               r71.4<1>:ud   r101.4<1;1,0>:ud                
(~f1.0) goto (8|M0)                          L11200                  L11200                
L11056:
(W)     add (1|M0)               r2.0<1>:f     r9.0<0;1,0>:f     r9.1<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.1<1>:f     r9.2<0;1,0>:f     r9.3<0;1,0>:f   
(W)     add (1|M0)               r3.1<1>:f     r71.4<0;1,0>:f    r71.5<0;1,0>:f   {I@2}
(W)     add (1|M0)               r3.2<1>:f     r71.6<0;1,0>:f    r71.7<0;1,0>:f  
(W)     add (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r5.7<1>:f     r3.1<0;1,0>:f     r3.2<0;1,0>:f    {F@2}
        sync.allrd                           ($1,$2)                
(W)     add (1|M0)               r8.0<1>:d     r4.5<0;1,0>:d     16444:w               {$3.src}
(W)     add (1|M0)               r6.0<1>:f     r3.0<0;1,0>:f     r5.7<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r7.0<1>:f     r6.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     send.slm (1|M0)          null     r8      r7:1    0x0            0x02008504           {A@1,$4} // wr:1+1, rd:0; store.slm.d32x1t.a32
L11200:
        join (8|M0)                          L11296                                
L11216:
(W)     add (1|M0)               r4.5<1>:d     r4.6<0;1,0>:d     32:w              
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r4.5<0;1,0>:ud    r4.0<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L11296                  L11296                
L11264:
(W)     mov (1|M0)               r4.6<1>:d     r4.5<0;1,0>:d                   
(W)     jmpi                                 L5304                                
L11296:
        join (8|M0)                          L14856                                
L11312:
(W)     send.slm (1|M0)          r2       r74     null:0  0x0            0x0210001F           {$8} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$14.src}
(W)     mov (2|M0)               r3.10<1>:ub   r74.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$8.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$5} // wr:1+0, rd:0; signal barrier
// Barrier 2: all scores of this chunk are in coeff.
(W)     sync.bar                             null                            
(~f0.1) goto (8|M0)                          L12776                  L12776                
L11416:
(W)     add (1|M0)               r2.0<1>:d     r70.4<0;1,0>:d    -r4.4<0;1,0>:d  
(W)     cmp (1|M0)    (gt)f1.1   r3.1<1>:ud    r70.4<0;1,0>:ud   r4.4<0;1,0>:ud   {$5.src}
(W)     sel (1|M0)    (lt)f0.0   r3.0<1>:ud    r2.0<0;1,0>:ud    0x40:uw              {I@2}
(W)     and (1|M0)               r4.5<1>:d     r3.0<0;1,0>:d     r3.1<0;1,0>:d    {I@1}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r4.5<0;1,0>:d     0:w               {I@1}
(~f0.0) goto (8|M0)                          L11568                  L11568                
L11512:
(~f1.0) goto (8|M0)                          L11568                  L12600                
L11528:
(W)     mov (1|M0)               r2.0<1>:f     1.0:f                               {Compacted}
(W)     send.slm (1|M0)          null     r71     r2:1    0x0            0x02008504           {A@1,$6} // wr:1+1, rd:0; store.slm.d32x1t.a32
        goto (8|M0)                          L11568                  L12600                
L11568:
        join (8|M0)                          L12600                                
L11584:
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r4.5<0;1,0>:ud    r80.0<1;1,0>:ud 
(f0.0)  goto (8|M0)                          L11640                  L11640                
L11616:
        mov (8|M0)               r110.0<1>:f   -inf:f                               {Compacted}
        goto (8|M0)                          L11640                  L11832                
L11640:
        join (8|M0)                          L11832                                
L11656:
        mov (8|M0)               r105.0<1>:d   r80.0<1;1,0>:d                  
        mov (8|M0)               r110.0<1>:f   -inf:f                               {Compacted}
L11680:
        sync.nop                             null                             {Compacted,$6.src}
        shl (8|M0)               r2.0<1>:d     r105.0<1;1,0>:d   6:w               {Compacted,I@1}
        add (8|M0)               r107.0<1>:d   r105.0<1;1,0>:d   8:w               {Compacted}
        or (8|M0)                acc0.0<1>:d   r2.0<1;1,0>:d     r70.1<0;1,0>:d   {I@2}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r107.0<1;1,0>:ud  r4.5<0;1,0>:ud   {I@2}
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   16384:w              
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@1,$9} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$9.dst}
        sel (8|M0)    (ge)f0.0   r110.0<1>:f   r110.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@1}
(~f1.1) goto (8|M0)                          L11832                  L11832                
L11800:
        mov (8|M0)               r105.0<1>:d   r107.0<1;1,0>:d                 
(W)     jmpi                                 L11680                                
L11832:
        join (8|M0)                          L12600                                
L11848:
(W)     mov (8|M0)               r2.0<1>:ud    0xFF800000:ud                              {$6.src}
        mov (8|M0)               r2.0<1>:f     r110.0<1;1,0>:f                  {Compacted,A@1}
(W)     send.slm (1|M0)          r13      r72     null:0  0x0            0x02108500           {$7} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
        sync.allrd                           null                            
(W)     mov (2|M0)               r7.0<1>:ud    r6.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r5.7<1>:f     r8.0<0;1,0>:f     r8.1<0;1,0>:f    {F@1}
        sync.nop                             null                             {Compacted,$7.dst}
(W)     sel (1|M0)    (ge)f0.0   r12.0<1>:f    r13.0<0;1,0>:f    r5.7<0;1,0>:f    {F@1}
(f0.0)  goto (8|M0)                          L12048                  L12048                
L12024:
        mov (8|M0)               r109.0<1>:f   0.0:f                               {Compacted}
        goto (8|M0)                          L12048                  L12304                
L12048:
        join (8|M0)                          L12304                                
L12064:
        mov (8|M0)               r106.0<1>:d   r80.0<1;1,0>:d                  
        mov (8|M0)               r109.0<1>:f   0.0:f                               {Compacted}
L12088:
        sync.nop                             null                             {Compacted,$10.src}
        shl (8|M0)               r2.0<1>:d     r106.0<1;1,0>:d   6:w               {Compacted,I@1}
        add (8|M0)               r108.0<1>:d   r106.0<1;1,0>:d   8:w               {Compacted}
        or (8|M0)                acc0.0<1>:d   r2.0<1;1,0>:d     r70.1<0;1,0>:d   {I@2}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r108.0<1;1,0>:ud  r4.5<0;1,0>:ud   {I@2}
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   16384:w              
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@1,$11} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$11.dst}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -r12.0<0;1,0>:f  {Compacted,F@3}
        mul (8|M0)               r3.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f              
// softmax weight: exp2((score - next) * log2 e) (math.exp = native exp2), 8 lanes at a time
        math.exp (8|M0)          r6.0<1>:f     r3.0<1;1,0>:f                    {@1,$14}
        sync.nop                             null                             {Compacted,$14.dst}
        send.slm (8|M0)          null     r2      r6:1    0x0            0x02000504           {$10} // wr:1+1, rd:0; store.slm.d32.a32
        add (8|M0)               r109.0<1>:f   r109.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted}
(~f0.0) goto (8|M0)                          L12304                  L12304                
L12272:
        mov (8|M0)               r106.0<1>:d   r108.0<1;1,0>:d                 
(W)     jmpi                                 L12088                                
L12304:
        join (8|M0)                          L12600                                
L12320:
        sync.nop                             null                             {Compacted,$8.src}
(W)     mov (4|M0)               r11.0<1>:f    r109.0<1;1,0>:f                  {F@1}
(W)     mov (4|M0)               r71.4<1>:ud   r109.4<1;1,0>:ud                 {$0.src}
(~f1.0) goto (8|M0)                          L12600                  L12600                
L12376:
(W)     add (1|M0)               r6.1<1>:f     r13.0<0;1,0>:f    -r12.0<0;1,0>:f  {Compacted,$10.src}
(W)     add (1|M0)               r2.0<1>:f     r11.0<0;1,0>:f    r11.1<0;1,0>:f   {Compacted,F@2}
(W)     mul (1|M0)               r7.0<1>:f     r6.1<0;1,0>:f     1.442695e+00:f               {F@2}
(W)     add (1|M0)               r2.1<1>:f     r11.2<0;1,0>:f    r11.3<0;1,0>:f  
// decay = exp2((old peak - next peak) * log2 e), lane 0 only
(W)     math.exp (1|M0)          r10.0<1>:f    r7.0<0;1,0>:f                    {@2,$12}
        sync.nop                             null                             {Compacted,I@2}
        sync.nop                             null                             {Compacted,$12.dst}
(W)     send.slm (1|M0)          null     r71     r10:1   0x0            0x02008504           {$0} // wr:1+1, rd:0; store.slm.d32x1t.a32
(W)     add (1|M0)               r3.1<1>:f     r71.4<0;1,0>:f    r71.5<0;1,0>:f  
(W)     add (1|M0)               r3.2<1>:f     r71.6<0;1,0>:f    r71.7<0;1,0>:f  
(W)     add (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r5.7<1>:f     r3.1<0;1,0>:f     r3.2<0;1,0>:f    {F@2}
(W)     add (1|M0)               r6.0<1>:f     r3.0<0;1,0>:f     r5.7<0;1,0>:f    {Compacted,F@1}
(W)     send.slm (1|M0)          r8       r70     null:0  0x0            0x02108500           {$13} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$13.dst}
(W)     mad (1|M0)               r9.0<1>:f     r6.0<0;0>:f       r10.0<0;0>:f      r8.0<0>:f        {Compacted,F@1}
(W)     send.slm (1|M0)          null     r70     r9:1    0x0            0x02008504           {A@1,$3} // wr:1+1, rd:0; store.slm.d32x1t.a32
(W)     send.slm (1|M0)          null     r72     r12:1   0x0            0x02008504           {$15} // wr:1+1, rd:0; store.slm.d32x1t.a32
L12600:
        join (8|M0)                          L12776                                
L12616:
        add (8|M0)               r104.0<1>:d   r4.5<0;1,0>:d     r80.0<1;1,0>:d   {Compacted}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r104.0<1;1,0>:ud  r4.0<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L12776                  L12776                
L12656:
        sync.allrd                           ($1,$10)                
        shl (8|M0)               r2.0<1>:d     r104.0<1;1,0>:d   6:w               {Compacted,$6.src}
        add (8|M0)               r104.0<1>:d   r104.0<1;1,0>:d   8:w               {Compacted}
        or (8|M0)                acc0.0<1>:d   r2.0<1;1,0>:d     r70.1<0;1,0>:d   {I@2}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r104.0<1;1,0>:ud  r4.0<0;1,0>:ud   {I@2}
        mov (8|M0)               r3.0<1>:f     0.0:f                               {Compacted}
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   16384:w              
        send.slm (8|M0)          null     r2      r3:1    0x0            0x02000504           {A@1,$1} // wr:1+1, rd:0; store.slm.d32.a32
(f0.0)  goto.b (8|M0)                        L12776                  L12656                
L12776:
        join (8|M0)                          L14856                                
L12792:
        sync.allrd                           ($1,$6,$10)                
(W)     send.slm (1|M0)          r2       r74     null:0  0x0            0x0210001F           {$2} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:ud    0x0:ud                              {$5.src}
(W)     mov (2|M0)               r3.10<1>:ub   r74.11<0;1,0>:ub                
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$2.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$4} // wr:1+0, rd:0; signal barrier
// Barrier 3: the softmax weights, peaks and decays are published.
(W)     sync.bar                             null                            
(W)     mov (1|M0)               r6.0<1>:ud    0x5080:uw                             
        sync.allrd                           ($0,$2,$3,$4,$7,$8,$9,$11,$12,$13,$14,$15)                
(W)     mov (1|M0)               r7.0<1>:ud    0x50A0:uw                              {$5.src}
(W)     send.slm (1|M0)          r8       r6      null:0  0x0            0x0210C500           {A@2,$9} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     send.slm (1|M0)          r9       r7      null:0  0x0            0x0210C500           {A@1,$11} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r75.3<0;1,0>:d    r4.4<0;1,0>:d   
        mul (8|M0)               r84.0<1>:f    r38.0<1;1,0>:f    r8.0<0;1,0>:f    {Compacted,$9.dst}
        mul (8|M0)               r81.0<1>:f    r39.0<1;1,0>:f    r8.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r73.0<1>:f    r40.0<1;1,0>:f    r8.1<0;1,0>:f    {Compacted}
        mul (8|M0)               r37.0<1>:f    r41.0<1;1,0>:f    r8.1<0;1,0>:f    {Compacted}
        mul (8|M0)               r36.0<1>:f    r42.0<1;1,0>:f    r8.2<0;1,0>:f    {Compacted}
        mul (8|M0)               r35.0<1>:f    r43.0<1;1,0>:f    r8.2<0;1,0>:f    {Compacted}
        mul (8|M0)               r34.0<1>:f    r44.0<1;1,0>:f    r8.3<0;1,0>:f    {Compacted}
        mul (8|M0)               r33.0<1>:f    r45.0<1;1,0>:f    r8.3<0;1,0>:f    {Compacted}
        mul (8|M0)               r32.0<1>:f    r46.0<1;1,0>:f    r8.4<0;1,0>:f    {Compacted}
        mul (8|M0)               r31.0<1>:f    r47.0<1;1,0>:f    r8.4<0;1,0>:f    {Compacted}
        mul (8|M0)               r30.0<1>:f    r48.0<1;1,0>:f    r8.5<0;1,0>:f    {Compacted}
        mul (8|M0)               r29.0<1>:f    r49.0<1;1,0>:f    r8.5<0;1,0>:f    {Compacted}
        mul (8|M0)               r28.0<1>:f    r50.0<1;1,0>:f    r8.6<0;1,0>:f    {Compacted}
        mul (8|M0)               r27.0<1>:f    r51.0<1;1,0>:f    r8.6<0;1,0>:f    {Compacted}
        mul (8|M0)               r26.0<1>:f    r52.0<1;1,0>:f    r8.7<0;1,0>:f    {Compacted}
        mul (8|M0)               r25.0<1>:f    r53.0<1;1,0>:f    r8.7<0;1,0>:f    {Compacted}
        mul (8|M0)               r24.0<1>:f    r54.0<1;1,0>:f    r9.0<0;1,0>:f    {Compacted,$11.dst}
        mul (8|M0)               r23.0<1>:f    r55.0<1;1,0>:f    r9.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r22.0<1>:f    r56.0<1;1,0>:f    r9.1<0;1,0>:f    {Compacted}
        mul (8|M0)               r127.0<1>:f   r57.0<1;1,0>:f    r9.1<0;1,0>:f    {Compacted}
        mul (8|M0)               r126.0<1>:f   r58.0<1;1,0>:f    r9.2<0;1,0>:f    {Compacted}
        mul (8|M0)               r125.0<1>:f   r59.0<1;1,0>:f    r9.2<0;1,0>:f    {Compacted}
        mul (8|M0)               r124.0<1>:f   r60.0<1;1,0>:f    r9.3<0;1,0>:f    {Compacted}
        mul (8|M0)               r123.0<1>:f   r61.0<1;1,0>:f    r9.3<0;1,0>:f    {Compacted}
        mul (8|M0)               r122.0<1>:f   r62.0<1;1,0>:f    r9.4<0;1,0>:f    {Compacted}
        mul (8|M0)               r121.0<1>:f   r63.0<1;1,0>:f    r9.4<0;1,0>:f    {Compacted}
        mul (8|M0)               r120.0<1>:f   r64.0<1;1,0>:f    r9.5<0;1,0>:f    {Compacted}
        mul (8|M0)               r119.0<1>:f   r65.0<1;1,0>:f    r9.5<0;1,0>:f    {Compacted}
        mul (8|M0)               r118.0<1>:f   r66.0<1;1,0>:f    r9.6<0;1,0>:f    {Compacted}
        mul (8|M0)               r117.0<1>:f   r67.0<1;1,0>:f    r9.6<0;1,0>:f    {Compacted}
        mul (8|M0)               r116.0<1>:f   r68.0<1;1,0>:f    r9.7<0;1,0>:f    {Compacted}
        mul (8|M0)               r112.0<1>:f   r69.0<1;1,0>:f    r9.7<0;1,0>:f    {Compacted}
(f1.1)  goto (8|M0)                          L14312                  L14312                
L13272:
(W)     mul (1|M0)               acc0.0<1>:d   r4.4<0;1,0>:d     r5.6<0;1,0>:uw  
(W)     mach (1|M0)              r13.0<1>:d    r4.4<0;1,0>:d     r5.3<0;1,0>:d   
(W)     mov (1|M0)               r4.4<1>:d     0:w                              
L13320:
(W)     mul (1|M0)               acc0.0<1>:d   r4.4<0;1,0>:d     r5.6<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r8.0<1>:d     r4.4<0;1,0>:d     r5.3<0;1,0>:d   
(W)     shl (1|M0)               r5.7<1>:d     r4.4<0;1,0>:d     6:w              
(W)     add3 (1|M0)              r2.0<1>:d     r13.0<0;0>:d      r75.0<0;0>:d      r8.0<0>:d        {I@2}
        sync.allrd                           ($11,$15)                
(W)     add (1|M0)               r12.0<1>:d    r5.7<0;1,0>:d     16384:w               {I@2}
        sync.nop                             null                             {Compacted,$4.src}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     8:w               {Compacted,I@2}
(W)     add (1|M0)               r8.0<1>:d     r5.7<0;1,0>:d     16416:w              
        add (8|M0)               r9.0<1>:d     r3.0<0;1,0>:d     r77.0<1;1,0>:d   {Compacted,A@1}
(W)     send.slm (1|M0)          r20      r12     null:0  0x0            0x0210C500           {$10} // wr:1+0, rd:1; load.slm.d32x8t.a32
        shl (8|M0)               r6.0<1>:d     r9.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r9.0<1>:ud    r9.0<1;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r6.0<1;1,0>:ud    r70.3<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     send.slm (1|M0)          r21      r8      null:0  0x0            0x0210C500           {$8} // wr:1+0, rd:1; load.slm.d32x8t.a32
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r4.4<1>:d     r4.4<0;1,0>:d     1:w              
        sync.allrd                           ($0,$8)                
        add3 (8|M0)              r10.1<2>:ud   r14.0<1;0>:ud     r9.0<1;0>:ud      r4.1<0>:ud       {I@2}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r4.4<0;1,0>:ud    r4.0<0;1,0>:ud   {I@3}
        send.ugm (8|M0)          r15      r10     null:0  0x0            0x04100580           {A@2,$5} // wr:2+0, rd:1; load.ugm.d32.a64
        mad (8|M0)               r81.0<1>:f    r81.0<1;0>:f      r76.0<0;0>:f      r20.0<0>:f       {Compacted,$10.dst}
        mad (8|M0)               r37.0<1>:f    r37.0<1;0>:f      r76.0<0;0>:f      r20.1<0>:f       {Compacted}
        mad (8|M0)               r35.0<1>:f    r35.0<1;0>:f      r76.0<0;0>:f      r20.2<0>:f       {Compacted}
        mad (8|M0)               r33.0<1>:f    r33.0<1;0>:f      r76.0<0;0>:f      r20.3<0>:f       {Compacted}
        mad (8|M0)               r31.0<1>:f    r31.0<1;0>:f      r76.0<0;0>:f      r20.4<0>:f       {Compacted}
        mad (8|M0)               r29.0<1>:f    r29.0<1;0>:f      r76.0<0;0>:f      r20.5<0>:f       {Compacted}
        mad (8|M0)               r27.0<1>:f    r27.0<1;0>:f      r76.0<0;0>:f      r20.6<0>:f       {Compacted}
        mad (8|M0)               r25.0<1>:f    r25.0<1;0>:f      r76.0<0;0>:f      r20.7<0>:f       {Compacted}
        mad (8|M0)               r23.0<1>:f    r23.0<1;0>:f      r76.0<0;0>:f      r21.0<0>:f       {Compacted,$8.dst}
        mad (8|M0)               r127.0<1>:f   r127.0<1;0>:f     r76.0<0;0>:f      r21.1<0>:f       {Compacted}
        mad (8|M0)               r125.0<1>:f   r125.0<1;0>:f     r76.0<0;0>:f      r21.2<0>:f       {Compacted}
        mad (8|M0)               r123.0<1>:f   r123.0<1;0>:f     r76.0<0;0>:f      r21.3<0>:f       {Compacted}
        mad (8|M0)               r121.0<1>:f   r121.0<1;0>:f     r76.0<0;0>:f      r21.4<0>:f       {Compacted}
        mad (8|M0)               r119.0<1>:f   r119.0<1;0>:f     r76.0<0;0>:f      r21.5<0>:f       {Compacted}
        mad (8|M0)               r117.0<1>:f   r117.0<1;0>:f     r76.0<0;0>:f      r21.6<0>:f       {Compacted}
        mad (8|M0)               r112.0<1>:f   r112.0<1;0>:f     r76.0<0;0>:f      r21.7<0>:f       {Compacted}
        mad (8|M0)               r84.0<1>:f    r84.0<1;0>:f      r15.0<1;0>:f      r20.0<0>:f       {Compacted,$5.dst}
        mad (8|M0)               r73.0<1>:f    r73.0<1;0>:f      r15.0<1;0>:f      r20.1<0>:f       {Compacted}
        mad (8|M0)               r36.0<1>:f    r36.0<1;0>:f      r15.0<1;0>:f      r20.2<0>:f       {Compacted}
        mad (8|M0)               r34.0<1>:f    r34.0<1;0>:f      r15.0<1;0>:f      r20.3<0>:f       {Compacted}
        mad (8|M0)               r32.0<1>:f    r32.0<1;0>:f      r15.0<1;0>:f      r20.4<0>:f       {Compacted}
        mad (8|M0)               r30.0<1>:f    r30.0<1;0>:f      r15.0<1;0>:f      r20.5<0>:f       {Compacted}
        mad (8|M0)               r28.0<1>:f    r28.0<1;0>:f      r15.0<1;0>:f      r20.6<0>:f       {Compacted}
        mad (8|M0)               r26.0<1>:f    r26.0<1;0>:f      r15.0<1;0>:f      r20.7<0>:f       {Compacted}
        mad (8|M0)               r24.0<1>:f    r24.0<1;0>:f      r15.0<1;0>:f      r21.0<0>:f       {Compacted}
        mad (8|M0)               r22.0<1>:f    r22.0<1;0>:f      r15.0<1;0>:f      r21.1<0>:f       {Compacted}
        mad (8|M0)               r126.0<1>:f   r126.0<1;0>:f     r15.0<1;0>:f      r21.2<0>:f       {Compacted}
        mad (8|M0)               r124.0<1>:f   r124.0<1;0>:f     r15.0<1;0>:f      r21.3<0>:f       {Compacted}
        mad (8|M0)               r122.0<1>:f   r122.0<1;0>:f     r15.0<1;0>:f      r21.4<0>:f       {Compacted}
        mad (8|M0)               r120.0<1>:f   r120.0<1;0>:f     r15.0<1;0>:f      r21.5<0>:f       {Compacted}
        mad (8|M0)               r118.0<1>:f   r118.0<1;0>:f     r15.0<1;0>:f      r21.6<0>:f       {Compacted}
        mad (8|M0)               r116.0<1>:f   r116.0<1;0>:f     r15.0<1;0>:f      r21.7<0>:f       {Compacted}
(f1.1)  goto.b (8|M0)                        L13896                  L13320                
L13896:
        join (8|M0)                          L14312                                
L13912:
        mov (8|M0)               r38.0<1>:ud   r84.0<1;1,0>:ud                 
        mov (8|M0)               r39.0<1>:ud   r81.0<1;1,0>:ud                 
        mov (8|M0)               r40.0<1>:ud   r73.0<1;1,0>:ud                 
        mov (8|M0)               r41.0<1>:ud   r37.0<1;1,0>:ud                 
        mov (8|M0)               r42.0<1>:ud   r36.0<1;1,0>:ud                 
        mov (8|M0)               r43.0<1>:ud   r35.0<1;1,0>:ud                 
        mov (8|M0)               r44.0<1>:ud   r34.0<1;1,0>:ud                 
        mov (8|M0)               r45.0<1>:ud   r33.0<1;1,0>:ud                 
        mov (8|M0)               r46.0<1>:ud   r32.0<1;1,0>:ud                 
        mov (8|M0)               r47.0<1>:ud   r31.0<1;1,0>:ud                 
        mov (8|M0)               r48.0<1>:ud   r30.0<1;1,0>:ud                  {F@7}
        mov (8|M0)               r49.0<1>:ud   r29.0<1;1,0>:ud                 
        mov (8|M0)               r50.0<1>:ud   r28.0<1;1,0>:ud                  {F@7}
        mov (8|M0)               r51.0<1>:ud   r27.0<1;1,0>:ud                 
        mov (8|M0)               r52.0<1>:ud   r26.0<1;1,0>:ud                  {F@7}
        mov (8|M0)               r53.0<1>:ud   r25.0<1;1,0>:ud                 
        mov (8|M0)               r54.0<1>:f    r24.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r55.0<1>:f    r23.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r56.0<1>:f    r22.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r57.0<1>:f    r127.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r58.0<1>:f    r126.0<1;1,0>:f                  {Compacted,F@7}
        mov (8|M0)               r59.0<1>:f    r125.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r60.0<1>:f    r124.0<1;1,0>:f                  {Compacted,F@7}
        mov (8|M0)               r61.0<1>:f    r123.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r62.0<1>:f    r122.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r63.0<1>:f    r121.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r64.0<1>:f    r120.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r65.0<1>:f    r119.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r66.0<1>:f    r118.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r67.0<1>:f    r117.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r68.0<1>:f    r116.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r69.0<1>:f    r112.0<1;1,0>:f                  {Compacted}
        goto (8|M0)                          L14312                  L14712                
L14312:
        join (8|M0)                          L14712                                
L14328:
        mov (8|M0)               r38.0<1>:ud   r84.0<1;1,0>:ud                 
        mov (8|M0)               r39.0<1>:ud   r81.0<1;1,0>:ud                 
        mov (8|M0)               r40.0<1>:ud   r73.0<1;1,0>:ud                 
        mov (8|M0)               r41.0<1>:ud   r37.0<1;1,0>:ud                 
        mov (8|M0)               r42.0<1>:ud   r36.0<1;1,0>:ud                 
        mov (8|M0)               r43.0<1>:ud   r35.0<1;1,0>:ud                 
        mov (8|M0)               r44.0<1>:ud   r34.0<1;1,0>:ud                 
        mov (8|M0)               r45.0<1>:ud   r33.0<1;1,0>:ud                 
        mov (8|M0)               r46.0<1>:ud   r32.0<1;1,0>:ud                 
        mov (8|M0)               r47.0<1>:ud   r31.0<1;1,0>:ud                 
        mov (8|M0)               r48.0<1>:ud   r30.0<1;1,0>:ud                 
        mov (8|M0)               r49.0<1>:ud   r29.0<1;1,0>:ud                 
        mov (8|M0)               r50.0<1>:ud   r28.0<1;1,0>:ud                 
        mov (8|M0)               r51.0<1>:ud   r27.0<1;1,0>:ud                 
        mov (8|M0)               r52.0<1>:ud   r26.0<1;1,0>:ud                 
        mov (8|M0)               r53.0<1>:ud   r25.0<1;1,0>:ud                 
        mov (8|M0)               r54.0<1>:f    r24.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r55.0<1>:f    r23.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r56.0<1>:f    r22.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r57.0<1>:f    r127.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r58.0<1>:f    r126.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r59.0<1>:f    r125.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r60.0<1>:f    r124.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r61.0<1>:f    r123.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r62.0<1>:f    r122.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r63.0<1>:f    r121.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r64.0<1>:f    r120.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r65.0<1>:f    r119.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r66.0<1>:f    r118.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r67.0<1>:f    r117.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r68.0<1>:f    r116.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r69.0<1>:f    r112.0<1;1,0>:f                  {Compacted}
L14712:
        join (8|M0)                          L14856                                
L14728:
(W)     send.slm (1|M0)          r2       r74     null:0  0x0            0x0210001F           {$1} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$4.src}
(W)     mov (2|M0)               r3.10<1>:ub   r74.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$1.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$14} // wr:1+0, rd:0; signal barrier
// Barrier 4: every weight is consumed before the next chunk reuses coeff.
(W)     sync.bar                             null                            
(W)     add (1|M0)               r78.0<1>:d    r78.0<0;1,0>:d    1:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r78.0<0;1,0>:ud   r75.2<0;1,0>:ud  {I@1}
(f1.1)  goto.b (8|M0)                        L14856                  L5216                
L14856:
        join (8|M0)                          L20264                                
L14872:
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r76.5<0;1,0>:d    0:w              
(W)     mul (1|M0)               acc0.0<1>:d   r75.0<0;1,0>:d    r75.8<0;1,0>:uw  {Compacted}
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r75.4<0;1,0>:ud   r77.0<1;1,0>:ud 
(W)     mov (1|M0)               r4.1<1>:d     256:w                              
(W)     mach (1|M0)              r4.0<1>:d     r75.0<0;1,0>:d    r75.4<0;1,0>:d   {Compacted}
(f0.1)  goto (8|M0)                          L16224                  L16224                
L14952:
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r5.3<0;1,0>:ud    r5.2<0;1,0>:ud  
(W)     mul (1|M0)               acc0.0<1>:d   r76.6<0;1,0>:d    r5.4<0;1,0>:uw  
(W)     mach (1|M0)              r76.0<1>:d    r76.6<0;1,0>:d    r5.2<0;1,0>:d   
(W)     add (1|M0)               r4.4<1>:d     r76.0<0;1,0>:d    r4.0<0;1,0>:d    {Compacted,I@1}
(f0.1)  goto (8|M0)                          L15208                  L15208                
L15024:
(W)     mul (1|M0)               acc0.0<1>:d   r4.4<0;1,0>:d     r5.12<0;1,0>:uw  {I@2}
        sync.allrd                           ($1,$10)                
(W)     mach (1|M0)              r2.0<1>:d     r4.4<0;1,0>:d     r5.6<0;1,0>:d    {$6.src}
(W)     add (1|M0)               r5.7<1>:d     r2.0<0;1,0>:d     r75.1<0;1,0>:d   {I@1}
        sync.allrd                           ($0,$2,$3,$4,$5,$6,$7,$8,$9,$11,$12,$13,$14,$15)                
        mad (8|M0)               r8.0<1>:d     r1.0<1;0>:uw      r5.7<0;0>:d       258:w               {I@1}
        shl (8|M0)               r3.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r3.0<1;1,0>:ud    r4.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r10.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r4.3<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r10     r38:1   0x0            0x04000584           {A@1,$6} // wr:2+1, rd:0; store.ugm.d32.a64
L15208:
        join (8|M0)                          L16224                                
L15224:
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r75.4<0;1,0>:ud   0x1:uw             
(~f1.1) goto (8|M0)                          L15456                  L15456                
L15256:
        sync.allrd                           ($1,$10)                
(W)     add3 (1|M0)              r2.0<1>:d     r76.0<0;0>:d      r4.0<0;0>:d       1:w               {$6.src}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@1}
        sync.allrd                           ($4,$5,$14)                
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.6<0;1,0>:d    {Compacted,$13.src}
(W)     add (1|M0)               r5.7<1>:d     r3.0<0;1,0>:d     r75.1<0;1,0>:d   {I@1}
        sync.allrd                           ($0,$2,$3,$6,$7,$8,$9,$11,$12,$15)                
        mad (8|M0)               r8.0<1>:d     r1.0<1;0>:uw      r5.7<0;0>:d       258:w               {I@1}
        shl (8|M0)               r6.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r6.0<1;1,0>:ud    r4.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r10.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r4.3<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r10     r40:1   0x0            0x04000584           {A@1,$10} // wr:2+1, rd:0; store.ugm.d32.a64
L15456:
        join (8|M0)                          L16224                                
L15472:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r75.4<0;1,0>:ud   0x2:uw             
(~f1.0) goto (8|M0)                          L15704                  L15704                
L15504:
        sync.allrd                           ($1,$10)                
(W)     add3 (1|M0)              r2.0<1>:d     r76.0<0;0>:d      r4.0<0;0>:d       2:w               {$6.src}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@1}
        sync.allrd                           ($4,$5,$14)                
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.6<0;1,0>:d    {Compacted,$13.src}
(W)     add (1|M0)               r5.7<1>:d     r3.0<0;1,0>:d     r75.1<0;1,0>:d   {I@1}
        sync.allrd                           ($0,$2,$3,$6,$7,$8,$9,$11,$12,$15)                
        mad (8|M0)               r8.0<1>:d     r1.0<1;0>:uw      r5.7<0;0>:d       258:w               {I@1}
        shl (8|M0)               r6.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r6.0<1;1,0>:ud    r4.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r10.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r4.3<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r10     r42:1   0x0            0x04000584           {A@1,$8} // wr:2+1, rd:0; store.ugm.d32.a64
L15704:
        join (8|M0)                          L16224                                
L15720:
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r75.4<0;1,0>:ud   0x3:uw             
(~f0.1) goto (8|M0)                          L15952                  L15952                
L15752:
        sync.allrd                           ($1,$10)                
(W)     add3 (1|M0)              r2.0<1>:d     r76.0<0;0>:d      r4.0<0;0>:d       3:w               {$6.src}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@1}
        sync.allrd                           ($4,$5,$14)                
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.6<0;1,0>:d    {Compacted,$13.src}
(W)     add (1|M0)               r5.7<1>:d     r3.0<0;1,0>:d     r75.1<0;1,0>:d   {I@1}
        sync.allrd                           ($0,$2,$3,$6,$7,$8,$9,$11,$12,$15)                
        mad (8|M0)               r8.0<1>:d     r1.0<1;0>:uw      r5.7<0;0>:d       258:w               {I@1}
        shl (8|M0)               r6.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r6.0<1;1,0>:ud    r4.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r10.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r4.3<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r10     r44:1   0x0            0x04000584           {A@1,$5} // wr:2+1, rd:0; store.ugm.d32.a64
L15952:
        join (8|M0)                          L16224                                
L15968:
(~f0.0) goto (8|M0)                          L16224                  L16224                
L15984:
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        add (8|M0)               r8.0<1>:d     r4.4<0;1,0>:d     r77.0<1;1,0>:d   {Compacted,$5.src}
        shl (8|M0)               r2.0<1>:d     r77.0<1;1,0>:d    2:w               {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r8.0<1;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@2}
        mach (8|M0)              r8.0<1>:d     r8.0<1;1,0>:d     r5.6<0;1,0>:d    {Compacted}
        add (8|M0)               r6.0<1>:d     r2.0<1;1,0>:d     20480:w               {I@3}
        add (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     r75.1<0;1,0>:d   {Compacted,I@2}
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     20544:w              
        mad (8|M0)               r9.0<1>:d     r4.2<0;0>:w       r8.0<1;0>:d       258:w               {I@2}
        sync.nop                             null                             {Compacted,$5.src}
        send.slm (8|M0)          r10      r6      null:0  0x0            0x02100500           {$7} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r3.0<1>:d     r9.0<1;1,0>:d     2:w               {Compacted,I@1}
        send.slm (8|M0)          r11      r2      null:0  0x0            0x02100500           {$12} // wr:1+0, rd:1; load.slm.d32.a32
        addc (8|M0)              r7.0<1>:ud    r3.0<1;1,0>:ud    r4.2<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (8|M0)               r9.0<1>:ud    r9.0<1;1,0>:ud    30:w              
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r12.1<2>:ud   r14.0<1;0>:ud     r9.0<1;0>:ud      r4.3<0>:ud       {I@1}
        mov (8|M0)               r12.0<2>:d    r7.0<1;1,0>:d                   
        sync.nop                             null                             {Compacted,$12.dst}
        send.ugm (8|M0)          null     r12     r10:2   0x0            0x04001584           {A@1,$7} // wr:2+2, rd:0; store.ugm.d32x2.a64
L16224:
        join (8|M0)                          L20264                                
L16240:
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r76.3<0;1,0>:d    0:w              
(f1.1)  goto (8|M0)                          L17560                  L17560                
L16272:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r5.3<0;1,0>:ud    r5.2<0;1,0>:ud  
(W)     mul (1|M0)               acc0.0<1>:d   r76.4<0;1,0>:d    r5.4<0;1,0>:uw  
(W)     mach (1|M0)              r76.0<1>:d    r76.4<0;1,0>:d    r5.2<0;1,0>:d   
(W)     add (1|M0)               r4.4<1>:d     r76.0<0;1,0>:d    r4.0<0;1,0>:d    {Compacted,I@1}
(f1.0)  goto (8|M0)                          L16528                  L16528                
L16344:
(W)     mul (1|M0)               acc0.0<1>:d   r4.4<0;1,0>:d     r5.12<0;1,0>:uw  {I@2}
        sync.allrd                           ($1,$10)                
(W)     mach (1|M0)              r2.0<1>:d     r4.4<0;1,0>:d     r5.6<0;1,0>:d    {$6.src}
(W)     add (1|M0)               r5.7<1>:d     r2.0<0;1,0>:d     r75.1<0;1,0>:d   {I@1}
        sync.allrd                           ($0,$2,$3,$4,$5,$6,$7,$8,$9,$11,$12,$13,$14,$15)                
        mad (8|M0)               r8.0<1>:d     r1.0<1;0>:uw      r5.7<0;0>:d       258:w               {I@1}
        shl (8|M0)               r3.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r3.0<1;1,0>:ud    r4.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r10.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r4.3<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r10     r46:1   0x0            0x04000584           {A@1,$0} // wr:2+1, rd:0; store.ugm.d32.a64
L16528:
        join (8|M0)                          L17560                                
L16544:
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r75.4<0;1,0>:ud   0x1:uw             
(~f0.1) goto (8|M0)                          L16776                  L16776                
L16576:
        sync.allrd                           ($1,$10)                
(W)     add3 (1|M0)              r2.0<1>:d     r76.0<0;0>:d      r4.0<0;0>:d       1:w               {$6.src}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@1}
        sync.allrd                           ($4,$5,$14)                
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.6<0;1,0>:d    {Compacted,$13.src}
(W)     add (1|M0)               r5.7<1>:d     r3.0<0;1,0>:d     r75.1<0;1,0>:d   {I@1}
        sync.allrd                           ($0,$2,$3,$6,$7,$8,$9,$11,$12,$15)                
        mad (8|M0)               r8.0<1>:d     r1.0<1;0>:uw      r5.7<0;0>:d       258:w               {I@1}
        shl (8|M0)               r6.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r6.0<1;1,0>:ud    r4.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r10.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r4.3<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r10     r48:1   0x0            0x04000584           {A@1,$13} // wr:2+1, rd:0; store.ugm.d32.a64
L16776:
        join (8|M0)                          L17560                                
L16792:
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r75.4<0;1,0>:ud   0x2:uw             
(~f1.1) goto (8|M0)                          L17032                  L17032                
L16824:
        sync.allrd                           ($1,$10)                
(W)     add3 (1|M0)              r2.0<1>:d     r76.0<0;0>:d      r4.0<0;0>:d       2:w               {$6.src}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@1}
        sync.allrd                           ($4,$5,$14)                
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.6<0;1,0>:d    {Compacted,$13.src}
(W)     add (1|M0)               r5.7<1>:d     r3.0<0;1,0>:d     r75.1<0;1,0>:d   {I@1}
        sync.allrd                           ($0,$2,$3,$6,$7,$8,$9,$11,$12,$15)                
        mad (8|M0)               r8.0<1>:d     r1.0<1;0>:uw      r5.7<0;0>:d       258:w               {I@1}
        shl (8|M0)               r6.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r6.0<1;1,0>:ud    r4.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M0)              r10.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r4.3<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r10     r50:1   0x0            0x04000584           {A@1,$3} // wr:2+1, rd:0; store.ugm.d32.a64
L17032:
        join (8|M0)                          L17560                                
L17048:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r75.4<0;1,0>:ud   0x3:uw             
(~f1.0) goto (8|M0)                          L17288                  L17288                
L17080:
        sync.allrd                           ($1,$10)                
(W)     add3 (1|M0)              r2.0<1>:d     r76.0<0;0>:d      r4.0<0;0>:d       3:w               {$6.src}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@1}
        sync.allrd                           ($4,$5,$14)                
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.6<0;1,0>:d    {Compacted,$13.src}
(W)     add (1|M0)               r5.7<1>:d     r3.0<0;1,0>:d     r75.1<0;1,0>:d   {I@1}
        sync.allrd                           ($0,$2,$3,$6,$7,$8,$9,$11,$12,$15)                
        mad (8|M0)               r8.0<1>:d     r1.0<1;0>:uw      r5.7<0;0>:d       258:w               {I@1}
        shl (8|M0)               r6.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r6.0<1;1,0>:ud    r4.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M0)              r10.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r4.3<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r10     r52:1   0x0            0x04000584           {A@1,$15} // wr:2+1, rd:0; store.ugm.d32.a64
L17288:
        join (8|M0)                          L17560                                
L17304:
(~f0.0) goto (8|M0)                          L17560                  L17560                
L17320:
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        add (8|M0)               r8.0<1>:d     r4.4<0;1,0>:d     r77.0<1;1,0>:d   {Compacted,$5.src}
        shl (8|M0)               r2.0<1>:d     r77.0<1;1,0>:d    2:w               {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r8.0<1;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@2}
        mach (8|M0)              r8.0<1>:d     r8.0<1;1,0>:d     r5.6<0;1,0>:d    {Compacted}
        add (8|M0)               r6.0<1>:d     r2.0<1;1,0>:d     20496:w               {I@3}
        add (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     r75.1<0;1,0>:d   {Compacted,I@2}
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     20560:w              
        mad (8|M0)               r9.0<1>:d     r4.2<0;0>:w       r8.0<1;0>:d       258:w               {I@2}
        sync.nop                             null                             {Compacted,$5.src}
        send.slm (8|M0)          r10      r6      null:0  0x0            0x02100500           {$2} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r3.0<1>:d     r9.0<1;1,0>:d     2:w               {Compacted,I@1}
        send.slm (8|M0)          r11      r2      null:0  0x0            0x02100500           {$4} // wr:1+0, rd:1; load.slm.d32.a32
        addc (8|M0)              r7.0<1>:ud    r3.0<1;1,0>:ud    r4.2<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (8|M0)               r9.0<1>:ud    r9.0<1;1,0>:ud    30:w              
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r12.1<2>:ud   r14.0<1;0>:ud     r9.0<1;0>:ud      r4.3<0>:ud       {I@1}
        mov (8|M0)               r12.0<2>:d    r7.0<1;1,0>:d                   
        sync.nop                             null                             {Compacted,$4.dst}
        send.ugm (8|M0)          null     r12     r10:2   0x0            0x04001584           {A@1,$2} // wr:2+2, rd:0; store.ugm.d32x2.a64
L17560:
        join (8|M0)                          L20264                                
L17576:
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r75.7<0;1,0>:d    0:w              
(f0.1)  goto (8|M0)                          L18912                  L18912                
L17608:
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r5.3<0;1,0>:ud    r5.2<0;1,0>:ud  
(W)     mul (1|M0)               acc0.0<1>:d   r76.2<0;1,0>:d    r5.4<0;1,0>:uw  
        sync.nop                             null                             {Compacted,$3.src}
(W)     mach (1|M0)              r9.0<1>:d     r76.2<0;1,0>:d    r5.2<0;1,0>:d    {$10.src}
(W)     add (1|M0)               r4.4<1>:d     r9.0<0;1,0>:d     r4.0<0;1,0>:d    {Compacted,I@1}
(f1.1)  goto (8|M0)                          L17872                  L17872                
L17688:
(W)     mul (1|M0)               acc0.0<1>:d   r4.4<0;1,0>:d     r5.12<0;1,0>:uw  {I@2}
        sync.allrd                           ($1,$10)                
(W)     mach (1|M0)              r2.0<1>:d     r4.4<0;1,0>:d     r5.6<0;1,0>:d    {$6.src}
(W)     add (1|M0)               r5.7<1>:d     r2.0<0;1,0>:d     r75.1<0;1,0>:d   {I@1}
        sync.allrd                           ($0,$2,$3,$4,$5,$6,$7,$8,$9,$11,$12,$13,$14,$15)                
        mad (8|M0)               r8.0<1>:d     r1.0<1;0>:uw      r5.7<0;0>:d       258:w               {I@1}
        shl (8|M0)               r3.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r3.0<1;1,0>:ud    r4.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r10.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r4.3<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r10     r54:1   0x0            0x04000584           {A@1,$9} // wr:2+1, rd:0; store.ugm.d32.a64
L17872:
        join (8|M0)                          L18912                                
L17888:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r75.4<0;1,0>:ud   0x1:uw             
(~f1.0) goto (8|M0)                          L18128                  L18128                
L17920:
        sync.allrd                           ($1,$10)                
(W)     add3 (1|M0)              r2.0<1>:d     r9.0<0;0>:d       r4.0<0;0>:d       1:w               {$6.src}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@1}
        sync.allrd                           ($4,$5,$14)                
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.6<0;1,0>:d    {Compacted,$13.src}
(W)     add (1|M0)               r5.7<1>:d     r3.0<0;1,0>:d     r75.1<0;1,0>:d   {I@1}
        sync.allrd                           ($0,$2,$3,$6,$7,$8,$9,$11,$12,$15)                
        mad (8|M0)               r8.0<1>:d     r1.0<1;0>:uw      r5.7<0;0>:d       258:w               {I@1}
        shl (8|M0)               r6.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r6.0<1;1,0>:ud    r4.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M0)              r10.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r4.3<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r10     r56:1   0x0            0x04000584           {A@1,$11} // wr:2+1, rd:0; store.ugm.d32.a64
L18128:
        join (8|M0)                          L18912                                
L18144:
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r75.4<0;1,0>:ud   0x2:uw             
(~f0.1) goto (8|M0)                          L18384                  L18384                
L18176:
        sync.allrd                           ($1,$10)                
(W)     add3 (1|M0)              r2.0<1>:d     r9.0<0;0>:d       r4.0<0;0>:d       2:w               {$6.src}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@1}
        sync.allrd                           ($4,$5,$14)                
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.6<0;1,0>:d    {Compacted,$13.src}
(W)     add (1|M0)               r5.7<1>:d     r3.0<0;1,0>:d     r75.1<0;1,0>:d   {I@1}
        sync.allrd                           ($0,$2,$3,$6,$7,$8,$9,$11,$12,$15)                
        mad (8|M0)               r8.0<1>:d     r1.0<1;0>:uw      r5.7<0;0>:d       258:w               {I@1}
        shl (8|M0)               r6.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r6.0<1;1,0>:ud    r4.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M0)              r10.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r4.3<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r10     r58:1   0x0            0x04000584           {A@1,$1} // wr:2+1, rd:0; store.ugm.d32.a64
L18384:
        join (8|M0)                          L18912                                
L18400:
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r75.4<0;1,0>:ud   0x3:uw             
(~f1.1) goto (8|M0)                          L18640                  L18640                
L18432:
        sync.allrd                           ($1,$10)                
(W)     add3 (1|M0)              r2.0<1>:d     r9.0<0;0>:d       r4.0<0;0>:d       3:w               {$6.src}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@1}
        sync.allrd                           ($4,$5,$14)                
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.6<0;1,0>:d    {Compacted,$13.src}
(W)     add (1|M0)               r5.7<1>:d     r3.0<0;1,0>:d     r75.1<0;1,0>:d   {I@1}
        sync.allrd                           ($0,$2,$3,$6,$7,$8,$9,$11,$12,$15)                
        mad (8|M0)               r8.0<1>:d     r1.0<1;0>:uw      r5.7<0;0>:d       258:w               {I@1}
        shl (8|M0)               r6.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r6.0<1;1,0>:ud    r4.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M0)              r10.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r4.3<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r10     r60:1   0x0            0x04000584           {A@1,$14} // wr:2+1, rd:0; store.ugm.d32.a64
L18640:
        join (8|M0)                          L18912                                
L18656:
(~f0.0) goto (8|M0)                          L18912                  L18912                
L18672:
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        add (8|M0)               r8.0<1>:d     r4.4<0;1,0>:d     r77.0<1;1,0>:d   {Compacted,$5.src}
        shl (8|M0)               r2.0<1>:d     r77.0<1;1,0>:d    2:w               {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r8.0<1;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@2}
        mach (8|M0)              r8.0<1>:d     r8.0<1;1,0>:d     r5.6<0;1,0>:d    {Compacted}
        add (8|M0)               r6.0<1>:d     r2.0<1;1,0>:d     20512:w               {I@3}
        add (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     r75.1<0;1,0>:d   {Compacted,I@2}
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     20576:w              
        mad (8|M0)               r9.0<1>:d     r4.2<0;0>:w       r8.0<1;0>:d       258:w               {I@2}
        sync.nop                             null                             {Compacted,$5.src}
        send.slm (8|M0)          r10      r6      null:0  0x0            0x02100500           {$6} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r3.0<1>:d     r9.0<1;1,0>:d     2:w               {Compacted,I@1}
        send.slm (8|M0)          r11      r2      null:0  0x0            0x02100500           {$10} // wr:1+0, rd:1; load.slm.d32.a32
        addc (8|M0)              r7.0<1>:ud    r3.0<1;1,0>:ud    r4.2<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (8|M0)               r9.0<1>:ud    r9.0<1;1,0>:ud    30:w              
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r12.1<2>:ud   r14.0<1;0>:ud     r9.0<1;0>:ud      r4.3<0>:ud       {I@1}
        mov (8|M0)               r12.0<2>:d    r7.0<1;1,0>:d                   
        sync.nop                             null                             {Compacted,$10.dst}
        send.ugm (8|M0)          null     r12     r10:2   0x0            0x04001584           {A@1,$6} // wr:2+2, rd:0; store.ugm.d32x2.a64
L18912:
        join (8|M0)                          L20264                                
L18928:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r75.5<0;1,0>:d    0:w              
(f1.0)  goto (8|M0)                          L20264                  L20264                
L18960:
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r5.3<0;1,0>:ud    r5.2<0;1,0>:ud  
(W)     mul (1|M0)               acc0.0<1>:d   r75.6<0;1,0>:d    r5.4<0;1,0>:uw  
        sync.nop                             null                             {Compacted,$3.src}
(W)     mach (1|M0)              r9.0<1>:d     r75.6<0;1,0>:d    r5.2<0;1,0>:d    {$10.src}
(W)     add (1|M0)               r4.4<1>:d     r9.0<0;1,0>:d     r4.0<0;1,0>:d    {Compacted,I@1}
(f0.1)  goto (8|M0)                          L19224                  L19224                
L19040:
(W)     mul (1|M0)               acc0.0<1>:d   r4.4<0;1,0>:d     r5.12<0;1,0>:uw  {I@2}
        sync.allrd                           ($1,$10)                
(W)     mach (1|M0)              r2.0<1>:d     r4.4<0;1,0>:d     r5.6<0;1,0>:d    {$6.src}
(W)     add (1|M0)               r5.7<1>:d     r2.0<0;1,0>:d     r75.1<0;1,0>:d   {I@1}
        sync.allrd                           ($0,$2,$3,$4,$5,$6,$7,$8,$9,$11,$12,$13,$14,$15)                
        mad (8|M0)               r8.0<1>:d     r1.0<1;0>:uw      r5.7<0;0>:d       258:w               {I@1}
        shl (8|M0)               r3.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r3.0<1;1,0>:ud    r4.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r10.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r4.3<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r10     r62:1   0x0            0x04000584           {A@1,$8} // wr:2+1, rd:0; store.ugm.d32.a64
L19224:
        join (8|M0)                          L20264                                
L19240:
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r75.4<0;1,0>:ud   0x1:uw             
(~f1.1) goto (8|M0)                          L19480                  L19480                
L19272:
        sync.allrd                           ($1,$10)                
(W)     add3 (1|M0)              r2.0<1>:d     r9.0<0;0>:d       r4.0<0;0>:d       1:w               {$6.src}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@1}
        sync.allrd                           ($4,$5,$14)                
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.6<0;1,0>:d    {Compacted,$13.src}
(W)     add (1|M0)               r5.7<1>:d     r3.0<0;1,0>:d     r75.1<0;1,0>:d   {I@1}
        sync.allrd                           ($0,$2,$3,$6,$7,$8,$9,$11,$12,$15)                
        mad (8|M0)               r8.0<1>:d     r1.0<1;0>:uw      r5.7<0;0>:d       258:w               {I@1}
        shl (8|M0)               r6.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r6.0<1;1,0>:ud    r4.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M0)              r10.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r4.3<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r10     r64:1   0x0            0x04000584           {A@1,$5} // wr:2+1, rd:0; store.ugm.d32.a64
L19480:
        join (8|M0)                          L20264                                
L19496:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r75.4<0;1,0>:ud   0x2:uw             
(~f1.0) goto (8|M0)                          L19736                  L19736                
L19528:
        sync.allrd                           ($1,$10)                
(W)     add3 (1|M0)              r2.0<1>:d     r9.0<0;0>:d       r4.0<0;0>:d       2:w               {$6.src}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@1}
        sync.allrd                           ($4,$5,$14)                
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.6<0;1,0>:d    {Compacted,$13.src}
(W)     add (1|M0)               r5.7<1>:d     r3.0<0;1,0>:d     r75.1<0;1,0>:d   {I@1}
        sync.allrd                           ($0,$2,$3,$6,$7,$8,$9,$11,$12,$15)                
        mad (8|M0)               r8.0<1>:d     r1.0<1;0>:uw      r5.7<0;0>:d       258:w               {I@1}
        shl (8|M0)               r6.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r6.0<1;1,0>:ud    r4.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M0)              r10.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r4.3<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r10     r66:1   0x0            0x04000584           {A@1,$12} // wr:2+1, rd:0; store.ugm.d32.a64
L19736:
        join (8|M0)                          L20264                                
L19752:
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r75.4<0;1,0>:ud   0x3:uw             
(~f0.1) goto (8|M0)                          L19992                  L19992                
L19784:
        sync.allrd                           ($1,$10)                
(W)     add3 (1|M0)              r2.0<1>:d     r9.0<0;0>:d       r4.0<0;0>:d       3:w               {$6.src}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@1}
        sync.allrd                           ($4,$5,$14)                
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.6<0;1,0>:d    {Compacted,$13.src}
(W)     add (1|M0)               r5.7<1>:d     r3.0<0;1,0>:d     r75.1<0;1,0>:d   {I@1}
        sync.allrd                           ($0,$2,$3,$6,$7,$8,$9,$11,$12,$15)                
        mad (8|M0)               r8.0<1>:d     r1.0<1;0>:uw      r5.7<0;0>:d       258:w               {I@1}
        shl (8|M0)               r6.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r6.0<1;1,0>:ud    r4.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M0)              r10.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r4.3<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r10     r68:1   0x0            0x04000584           {A@1,$7} // wr:2+1, rd:0; store.ugm.d32.a64
L19992:
        join (8|M0)                          L20264                                
L20008:
(~f0.0) goto (8|M0)                          L20264                  L20264                
L20024:
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        add (8|M0)               r8.0<1>:d     r4.4<0;1,0>:d     r77.0<1;1,0>:d   {Compacted,$5.src}
        shl (8|M0)               r2.0<1>:d     r77.0<1;1,0>:d    2:w               {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r8.0<1;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@2}
        mach (8|M0)              r8.0<1>:d     r8.0<1;1,0>:d     r5.6<0;1,0>:d    {Compacted}
        add (8|M0)               r6.0<1>:d     r2.0<1;1,0>:d     20528:w               {I@3}
        add (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     r75.1<0;1,0>:d   {Compacted,I@2}
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     20592:w              
        mad (8|M0)               r9.0<1>:d     r4.2<0;0>:w       r8.0<1;0>:d       258:w               {I@2}
        sync.nop                             null                             {Compacted,$5.src}
        send.slm (8|M0)          r10      r6      null:0  0x0            0x02100500           {$0} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r3.0<1>:d     r9.0<1;1,0>:d     2:w               {Compacted,I@1}
        send.slm (8|M0)          r11      r2      null:0  0x0            0x02100500           {$1} // wr:1+0, rd:1; load.slm.d32.a32
        addc (8|M0)              r7.0<1>:ud    r3.0<1;1,0>:ud    r4.2<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (8|M0)               r9.0<1>:ud    r9.0<1;1,0>:ud    30:w              
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r12.1<2>:ud   r14.0<1;0>:ud     r9.0<1;0>:ud      r4.3<0>:ud       {I@1}
        mov (8|M0)               r12.0<2>:d    r7.0<1;1,0>:d                   
        sync.nop                             null                             {Compacted,$1.dst}
        send.ugm (8|M0)          null     r12     r10:2   0x0            0x04001584           {A@1,$0} // wr:2+2, rd:0; store.ugm.d32x2.a64
L20264:
        join (8|M0)                          L20280                                
L20280:
(W)     mov (8|M0)               r127.0<1>:f   r74.0<1;1,0>:f                   {Compacted}
// Exit: the thread ends.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
// Trailer after the thread ends: compiler marker words and illegal-instruction padding.
L20304:
(W)     mov (16|M0)              null<1>:ud    0x5DABD0DD:ud                             
(W)     mov (16|M0)              null<1>:ud    0xBFB7EBFE:ud                             
(W)     mov (16|M0)              null<1>:ud    0x0:ud                             
(W)     mov (16|M0)              null<1>:ud    0x1:ud                             
        illegal                
        illegal                
        illegal                
        illegal                
        illegal                
        illegal                
        illegal                
        illegal                
        illegal                
        illegal                
        illegal                
