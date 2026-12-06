// attn1: causal grouped-query attention over one segment of the keys (port of shaders/qwen35_attn.comp; source shaders/ze/attn1.cl,
// generated from shaders/ze/attn_body.clh). A group owns one KV head, 1 token(s) and the query heads sharing that KV head (at most four);
// 128 work-items = 16 subgroups of 8 (native SIMD8: vector instructions are (8|M0)). Group x = token group, y = KV head, z = a run of 64-key chunks.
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
(W)     mov (8|M0)               r20.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($0,$2)                
(W)     mov (2|M0)               r2.0<1>:f     r5.0<1;1,0>:f                    {Compacted,A@1}
(W)     mov (1|M0)               r21.0<1>:d    r20.1<0;1,0>:d                   {I@2}
        sync.nop                             null                             {Compacted,F@1}
// fetch step.position and step.tokens (step* + 0, 8 bytes)
(W)     send.ugm (1|M0)          r38      r2      null:0  0x0            0x02109580           {$3} // wr:1+0, rd:1; load.ugm.d32x2t.a64
        sync.nop                             null                             {Compacted,$3.dst}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r21.0<0;1,0>:ud   r38.1<0;1,0>:ud  {I@1}
(~f1.1) goto (8|M0)                          L10008                  L10008                
L400:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r5.3<0;1,0>:d     0:w              
(W)     mov (8|M0)               r39.0<1>:w    0x76543210:v                              
(W)     add (1|M0)               r38.2<1>:d    r38.0<0;1,0>:d    r21.0<0;1,0>:d   {Compacted}
(W)     add3 (1|M0)              r21.1<1>:d    r38.0<0;0>:d      r21.0<0;0>:d      1:w              
(~f1.0) goto (8|M0)                          L504                  L504                
L472:
(W)     mov (1|M0)               r21.2<1>:d    -1:w                              
        goto (8|M0)                          L504                  L880                
L504:
        join (8|M0)                          L880                                
L520:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r5.7<1>:f     r5.3<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r3.3<1>:f     0xB4C00000:f                               {Compacted,$1.dst}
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
(W)     cmp (1|M0)    (ge)f0.0   r16.0<1>:ud   r13.0<0;1,0>:ud   r5.3<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r21.2<1>:d    r8.0<0;0>:d       r7.0<0;0>:d       -r16.0<0>:d      {I@1}
L880:
        join (8|M0)                          L10008                                
L896:
(W)     add (1|M0)               r2.0<1>:d     r21.0<0;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               r9.0<1>:f     -qnan(0x3FFFFF):f                              
(W)     sel (1|M0)    (lt)f0.0   r5.7<1>:ud    r2.0<0;1,0>:ud    r38.1<0;1,0>:ud  {I@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     add3 (1|M0)              r3.0<1>:d     r38.0<0;0>:d      r5.7<0;0>:d       63:w               {I@1}
(W)     add (1|M0)               r21.3<1>:d    r38.0<0;1,0>:d    r5.7<0;1,0>:d   
(W)     shr (1|M0)               r21.4<1>:ud   r3.0<0;1,0>:ud    6:w               {I@2}
(W)     addc (1|M0)              r6.0<1>:ud    r21.4<0;1,0>:ud   r5.6<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r40.0<1>:ud   r6.0<0;1,0>:ud    0xFFFFFFFF:ud              {AccWrEn,I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r21.5<1>:ud   r8.0<0;0>:ud      r7.0<0;0>:ud      r9.0<0>:ud       {A@1}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r21.5<0;1,0>:ud   0x1:uw              {I@1}
(f0.1)  goto (8|M0)                          L2344                  L2344                
L1088:
(W)     shr (1|M0)               r2.0<1>:ud    r5.6<0;1,0>:ud    20:w              
(W)     and (1|M0)               r3.2<1>:d     r5.6<0;1,0>:d     1048575:d              
(W)     mov (1|M0)               r6.1<1>:ud    0x49800000:ud                             
(W)     mov (1|M0)               r3.1<1>:f     r2.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r6.0<1>:f     r3.2<0;1,0>:ud                   {Compacted,I@2}
(W)     shr (1|M0)               r6.3<1>:ud    r21.5<0;1,0>:ud   8:w              
(W)     mad (1|M0)               r5.7<1>:f     r6.0<0;0>:f       r6.1<0;0>:f       r3.1<0>:f        {A@1}
(W)     mov (1|M0)               r7.0<1>:ud    0xB4E00000:ud                             
(W)     add (1|M0)               r6.2<1>:f     r5.7<0;1,0>:f     0.0:f               {F@1}
(W)     mov (1|M0)               r8.0<1>:f     r6.3<0;1,0>:ud                   {Compacted,I@2}
(W)     math.inv (1|M0)          r8.1<1>:f     r6.2<0;1,0>:f                    {@2,$5}
        sync.nop                             null                             {Compacted,$5.dst}
(W)     mad (1|M0)               r9.0<1>:f     r8.1<0;0>:f       r7.0<0;0>:f       r8.1<0>:f        {I@1}
(W)     shr (1|M0)               r13.1<1>:ud   r40.0<0;1,0>:ud   20:w              
(W)     shl (1|M0)               r3.2<1>:d     r21.5<0;1,0>:d    12:w              
(W)     mul (1|M0)               r9.1<1>:f     r9.0<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r10.0<1>:d    1044480:d                              
(W)     or (1|M0)                r5.7<1>:d     r13.1<0;1,0>:d    r3.2<0;1,0>:d    {I@2}
(W)     rndd (1|M0)              r2.0<1>:f     r9.1<0;1,0>:f                    {Compacted,F@1}
(W)     mul (1|M0)               r12.0<1>:f    r3.1<0;1,0>:f     -1.048576e+06:f               {Compacted}
(W)     bfn.0xF8 (1|M0)          r6.2<1>:ud    r5.7<0;0>:ud      r10.0<0;0>:d      r13.1<0>:ud      {I@1} // s0&s1|s2
(W)     mad (1|M0)               r2.1<1>:f     r8.0<0;0>:f       r2.0<0;0>:f       -r6.0<0>:f       {F@2}
(W)     mov (1|M0)               r11.0<1>:f    r6.2<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r13.0<1>:f    r2.1<0;0>:f       r2.0<0;0>:f       r12.0<0>:f       {Compacted,F@2}
(W)     mul (1|M0)               r2.1<1>:f     r6.0<0;1,0>:f     9.536743e-07:f               {Compacted}
(W)     mad (1|M0)               r7.0<1>:f     r11.0<0;0>:f      r6.1<0;0>:f       r13.0<0>:f       {Compacted,F@2}
(W)     mov (1|M0)               r14.0<1>:ud   0x80000000:ud                             
(W)     mul (1|M0)               r11.1<1>:f    r9.0<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@1}
(W)     and (1|M0)               r6.2<1>:d     r40.0<0;1,0>:d    1048575:d              
(W)     rndd (1|M0)              r9.4<1>:f     r11.1<0;1,0>:f                   {F@1}
(W)     mov (1|M0)               r7.0<1>:f     r6.2<0;1,0>:ud                   {Compacted,I@1}
(W)     mul (1|M0)               r2.2<1>:f     r2.1<0;1,0>:f     r9.4<0;1,0>:f    {F@2}
(W)     mad (1|M0)               r8.0<1>:f     r13.0<0;0>:f      r9.4<0;0>:f       -r3.1<0>:f      
(W)     rndd (1|M0)              r3.2<1>:f     r2.2<0;1,0>:f                    {F@2}
(W)     mad (1|M0)               r2.0<1>:f     r8.0<0;0>:f       r14.0<0;0>:f      r9.4<0>:f        {Compacted,F@2}
(W)     mad (1|M0)               r9.1<1>:f     -r3.2<0;0>:f      r2.1<0;0>:f       r9.4<0>:f        {F@2}
(W)     mov (1|M0)               r7.2<1>:ud    0x53800000:ud                             
(W)     mad (1|M0)               r12.0<1>:f    r11.0<0;0>:f      -r6.1<0;0>:f      r9.1<0>:f        {F@1}
(W)     add (1|M0)               r5.7<1>:f     r2.0<0;1,0>:f     -r3.2<0;1,0>:f  
(W)     mad (1|M0)               r7.1<1>:f     r7.0<0;0>:f       r6.1<0;0>:f       r12.0<0>:f       {F@2}
(W)     mul (1|M0)               r3.4<1>:f     r3.1<0;1,0>:f     9.536743e-07:f              
(W)     mad (1|M0)               r10.0<1>:f    r7.1<0;0>:f       r7.2<0;0>:f       r5.7<0>:f        {A@1}
(W)     mov (1|M0)               r3.0<1>:ud    0x0:ud                             
(W)     mul (1|M0)               r8.0<1>:f     r9.0<0;1,0>:f     r10.0<0;1,0>:f   {Compacted,F@1}
(W)     rndd (1|M0)              r9.5<1>:f     r8.0<0;1,0>:f                    {Compacted,F@1}
(W)     mov (1|M0)               r8.0<1>:d     r9.4<0;1,0>:f                    {Compacted,F@1}
(W)     mul (1|M0)               r12.2<1>:f    r2.1<0;1,0>:f     r9.5<0;1,0>:f   
(W)     mul (1|M0)               r3.5<1>:f     r3.4<0;1,0>:f     r9.5<0;1,0>:f   
(W)     rndd (1|M0)              r13.0<1>:f    r12.2<0;1,0>:f                   {Compacted,F@2}
(W)     rndd (1|M0)              r6.2<1>:f     r3.5<0;1,0>:f                    {F@2}
(W)     mad (1|M0)               r12.1<1>:f    r5.7<0;0>:f       r14.0<0;0>:f      r9.5<0>:f       
(W)     add (1|M0)               r3.2<1>:f     r12.0<0;1,0>:f    -r13.0<0;1,0>:f  {Compacted,F@3}
(W)     mad (1|M0)               r9.1<1>:f     -r6.2<0;0>:f      r3.4<0;0>:f       r9.5<0>:f        {F@3}
(W)     mad (1|M0)               r13.1<1>:f    -r13.0<0;0>:f     r2.1<0;0>:f       r9.5<0>:f       
(W)     add (1|M0)               r16.0<1>:f    r12.1<0;1,0>:f    -r6.2<0;1,0>:f   {F@4}
(W)     mad (1|M0)               r16.1<1>:f    r3.2<0;0>:f       -r6.1<0;0>:f      r9.1<0>:f        {F@3}
(W)     mad (1|M0)               r3.3<1>:f     r7.0<0;0>:f       -r6.1<0;0>:f      r13.1<0>:f       {F@3}
(W)     mad (1|M0)               r5.7<1>:f     r16.1<0;0>:f      r6.1<0;0>:f       r16.0<0>:f       {F@2}
(W)     mov (1|M0)               r8.1<1>:d     r9.5<0;1,0>:f                   
(W)     mad (1|M0)               r2.0<1>:f     r3.3<0;0>:f       r6.1<0;0>:f       r5.7<0>:f        {F@1}
(W)     mul (1|M0)               r8.2<1>:f     r9.0<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     rndd (1|M0)              r13.0<1>:f    r8.2<0;1,0>:f                    {Compacted,F@1}
(W)     mad (2|M0)               r7.0<1>:f     r16.0<1;0>:f      r3.0<1;0>:f       -r13.0<0>:f      {A@1}
(W)     mad (1|M0)               r7.2<1>:f     r3.3<0;0>:f       r6.0<0;0>:f       -r13.0<0>:f     
(W)     mul (1|M0)               r8.4<1>:f     r7.0<0;1,0>:f     0x2F800000:f               {Compacted,F@2}
(W)     mov (1|M0)               r3.0<1>:ud    0xCF800000:ud                             
(W)     rndz (1|M0)              r9.0<1>:f     r8.4<0;1,0>:f                    {Compacted,F@1}
(W)     mov (1|M0)               r10.1<1>:d    r7.1<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r10.2<1>:d    r7.2<0;1,0>:f                   
(W)     mad (1|M0)               r6.0<1>:f     r7.0<0;0>:f       r3.0<0;0>:f       r9.0<0>:f        {Compacted,A@1}
(W)     asr (1|M0)               r10.3<1>:d    r10.1<0;1,0>:d    31:w               {I@2}
(W)     shl (1|M0)               r10.4<1>:d    r10.1<0;1,0>:d    20:w              
(W)     addc (1|M0)              r12.0<1>:ud   r10.2<0;1,0>:ud   0x0:ud              {AccWrEn,I@3}
(W)     mov (1|M0)               r11.0<1>:ud   r6.0<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r7.3<1>:d     r13.0<0;1,0>:f                   {Compacted}
(W)     shr (1|M0)               r5.7<1>:ud    r10.1<0;1,0>:ud   12:w              
(W)     asr (1|M0)               r8.3<1>:d     r10.2<0;1,0>:d    31:w              
(W)     shl (1|M0)               r2.0<1>:d     r10.3<0;1,0>:d    20:w               {Compacted,I@7}
(W)     shl (1|M0)               r14.0<1>:d    r11.0<0;1,0>:d    8:w               {Compacted,I@5}
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r16.0<1>:ud   r12.0<0;1,0>:ud   r10.4<0;1,0>:ud  {AccWrEn}
(W)     or (1|M0)                r8.2<1>:d     r2.0<0;1,0>:d     r5.7<0;1,0>:d    {I@4}
(W)     add3 (1|M0)              r15.0<1>:ud   r13.0<0;0>:ud     r14.0<0;0>:ud     r8.3<0>:ud       {I@3}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     cmp (8|M0)    (ge)f1.1   null<1>:ud    r16.0<0;1,0>:ud   r5.6<0;1,0>:ud   {I@4}
(W)     add3 (1|M0)              r5.7<1>:ud    r2.0<0;0>:ud      r15.0<0;0>:ud     r8.2<0>:ud       {I@2}
(W)     mov (1|M0)               r3.0<1>:w     -1:w                              
(W)     shl (1|M0)               r16.1<1>:d    r8.0<0;1,0>:d     20:w               {Compacted}
(W&f1.1) cmp (8|M0)   (eq)f1.1   null<1>:d     r5.7<0;1,0>:d     0:w               {I@3}
(W)     add (1|M0)               r10.0<1>:d    r7.3<0;1,0>:d     r8.1<0;1,0>:d   
(W&~f1.1) cmp (8|M0)  (gt)f1.1   null<1>:ud    r5.7<0;1,0>:ud    0x0:uw             
(W&f1.1) sel (1|M0)              r9.0<1>:d     r3.0<0;1,0>:w     0:w               {I@5}
(W)     add3 (1|M0)              r21.6<1>:d    r16.1<0;0>:d      r10.0<0;0>:d      -r9.0<0>:d       {I@1}
        goto (8|M0)                          L2344                  L2792                
L2344:
        join (8|M0)                          L2792                                
L2360:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r5.6<0;1,0>:d     0:w              
(~f0.0) goto (8|M0)                          L2424                  L2424                
L2392:
(W)     mov (1|M0)               r21.6<1>:d    -1:w                              
        goto (8|M0)                          L2424                  L2792                
L2424:
        join (8|M0)                          L2792                                
L2440:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r5.7<1>:f     r5.6<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r3.3<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r8.0<1>:f     r5.7<0;1,0>:f                    {@2,$6}
(W)     mov (1|M0)               r3.2<1>:f     r40.0<0;1,0>:ud                  {Compacted}
        sync.nop                             null                             {Compacted,$6.dst}
(W)     mad (1|M0)               r6.0<1>:f     r8.0<0;0>:f       r3.3<0;0>:f       r8.0<0>:f        {Compacted,F@2}
(W)     mov (1|M0)               r2.0<1>:ud    r5.7<0;1,0>:f                   
(W)     mov (1|M0)               r6.2<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r6.1<1>:f     r3.2<0;1,0>:f     r6.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r5.6<0;1,0>:d     -r2.0<0;1,0>:d   {Compacted,I@2}
(W)     add (1|M0)               r3.1<1>:d     r40.0<0;1,0>:d    -r6.2<0;1,0>:d   {I@2}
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
(W)     add (1|M0)               r13.0<1>:d    r40.0<0;1,0>:d    -r12.0<0;1,0>:d  {Compacted,I@1}
(W)     cmp (1|M0)    (ge)f1.1   r16.0<1>:ud   r13.0<0;1,0>:ud   r5.6<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r21.6<1>:d    r8.0<0;0>:d       r7.0<0;0>:d       -r16.0<0>:d      {I@1}
L2792:
        join (8|M0)                          L10008                                
L2808:
(W)     mov (2|M0)               r43.4<1>:d    r20.6<1;1,0>:d                  
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0x400:uw             
(W)     mul (1|M0)               acc0.0<1>:d   r43.5<0;1,0>:d    r21.12<0;1,0>:uw {I@2}
(W)     mach (1|M0)              r41.0<1>:d    r43.5<0;1,0>:d    r21.6<0;1,0>:d  
        mov (8|M0)               r42.0<1>:d    r1.0<1;1,0>:uw                  
(W)     add (1|M0)               r2.0<1>:d     r41.0<0;1,0>:d    r21.6<0;1,0>:d   {Compacted,I@2}
(W)     sel (1|M0)    (lt)f0.0   r21.7<1>:ud   r21.4<0;1,0>:ud   r2.0<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L3776                  L3776                
L2928:
(W)     mul (1|M0)               acc0.0<1>:d   r21.0<0;1,0>:d    r5.4<0;1,0>:uw   {Compacted}
        and (8|M0)               r2.0<1>:w     r1.0<1;1,0>:w     63:w              
(W)     mach (1|M0)              r43.0<1>:d    r21.0<0;1,0>:d    r5.2<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r43.4<0;1,0>:d    r21.4<0;1,0>:uw 
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r21.1<0;1,0>:d    0:w              
(W)     mov (1|M0)               r38.3<1>:d    r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r38.4<1>:d    r4.1<0;1,0>:d                   
        mov (8|M0)               r45.0<1>:f    r42.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r44.0<1>:d    r2.0<1;1,0>:uw                   {I@6}
(W)     mach (1|M0)              r46.0<1>:d    r43.4<0;1,0>:d    r21.2<0;1,0>:d  
L3064:
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r45.0<1;1,0>:ud   0xFF:uw              {F@1}
(W)     mov (1|M0)               r3.0<1>:hf    0x1:hf                             
        shr (8|M0)               r48.0<1>:ud   r45.0<1;1,0>:ud   6:w              
        sync.nop                             null                             {Compacted,$7.src}
(f0.1)  sel (8|M0)               r7.0<1>:uw    r3.0<0;1,0>:uw    0x0:uw              {F@1}
(f0.0)  sel (8|M0)               r6.0<1>:uw    r3.0<0;1,0>:uw    0x0:uw             
        and (8|M0)               r2.0<1>:d     r48.0<1;1,0>:d    3:w               {Compacted,I@3}
        or (8|M0)     (ne)f0.0   null<1>:uw    r6.0<1;1,0>:uw    r7.0<1;1,0>:uw   {I@2}
(~f0.0) cmp (8|M0)    (ge)f0.0   null<1>:ud    r2.0<1;1,0>:ud    r21.2<0;1,0>:ud  {I@2}
(~f0.0) goto (8|M0)                          L3272                  L3272                
L3208:
        mov (8|M0)               r49.0<1>:ud   0x0:ud                             
        mov (8|M0)               r50.0<1>:ud   0x0:ud                             
        mov (8|M0)               r51.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r52.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L3272                  L3416                
L3272:
        join (8|M0)                          L3416                                
L3288:
        add3 (8|M0)              acc0.0<1>:d   r43.0<0;0>:d      r46.0<0;0>:d      r48.0<1>:d      
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   6:w              
        or (8|M0)                r8.0<1>:d     r8.0<1;1,0>:d     r44.0<1;1,0>:d   {Compacted,I@1}
        shl (8|M0)               r2.0<1>:d     r8.0<1;1,0>:d     4:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    28:w              
        addc (8|M0)              r3.0<1>:ud    r2.0<1;1,0>:ud    r38.3<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r10.1<2>:ud   r6.0<1;0>:ud      r8.0<1;0>:ud      r38.4<0>:ud      {I@1}
        mov (8|M0)               r10.0<2>:d    r3.0<1;1,0>:d                   
// query fill (first use of this load shape): q4[((first_token + t) * heads + kv * group + h) * 64 + i % 64] into the shared query tile
        send.ugm (8|M0)          r49      r10     null:0  0x0            0x04403580           {A@1,$8} // wr:2+0, rd:4; load.ugm.d32x4.a64
L3416:
        join (8|M0)                          L3544                                
L3432:
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r45.0<1;1,0>:ud   0x380:uw             
        mov (8|M0)               r6.0<1>:f     r49.0<1;1,0>:f                   {Compacted,$8.dst}
        mov (8|M0)               r7.0<1>:f     r50.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r8.0<1>:f     r51.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r9.0<1>:f     r52.0<1;1,0>:f                   {Compacted}
        shl (8|M0)               r2.0<1>:d     r45.0<1;1,0>:d    4:w               {Compacted}
        send.slm (8|M0)          null     r2      r6:4    0x0            0x02003504           {A@1,$7} // wr:1+4, rd:0; store.slm.d32x4.a32
(~f1.0) goto (8|M0)                          L3544                  L3544                
L3520:
        add (8|M0)               r45.0<1>:d    r45.0<1;1,0>:d    128:w               {Compacted}
(W)     jmpi                                 L3064                                
L3544:
        join (8|M0)                          L3776                                
L3560:
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0x10:uw             
(~f0.1) goto (8|M0)                          L3776                  L3776                
L3592:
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
L3776:
        join (8|M0)                          L10008                                
L3792:
        sync.nop                             null                             {Compacted,$7.src}
(W)     send.slm (1|M0)          r2       r20     null:0  0x0            0x0210001F           {$12} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r20.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$12.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$13} // wr:1+0, rd:0; signal barrier
// Barrier 1: the query tile and the peak/total/keep initialization are visible to all subgroups. The chunk loop follows.
(W)     sync.bar                             null                            
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r41.0<0;1,0>:ud   r21.7<0;1,0>:ud 
(f0.0)  goto (8|M0)                          L4032                  L4032                
L3920:
        mov (8|M0)               r53.0<1>:ud   0x0:ud                             
        mov (8|M0)               r54.0<1>:ud   0x0:ud                             
        mov (8|M0)               r55.0<1>:ud   0x0:ud                             
        mov (8|M0)               r56.0<1>:ud   0x0:ud                             
        mov (8|M0)               r57.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r58.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r59.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r60.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L4032                  L8632                
L4032:
        join (8|M0)                          L8632                                
L4048:
(W)     and (1|M0)               r2.0<2>:b     r20.8<0;1,0>:b    3:w              
(W)     mov (1|M0)               r38.5<1>:d    r20.8<0;1,0>:ub                 
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r2.0<0;1,0>:ub    r21.2<0;1,0>:ud  {I@2}
        mov (8|M0)               r63.0<1>:d    r39.0<1;1,0>:uw                 
(W)     shl (1|M0)               r38.6<1>:d    r38.5<0;1,0>:d    2:w               {I@3}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r39.0<1;1,0>:w    0:w              
(W)     mov (1|M0)               r38.7<1>:d    r4.4<0;1,0>:d                   
(W)     mov (1|M0)               r39.4<1>:d    r4.5<0;1,0>:d                   
(W)     mov (1|M0)               r39.5<1>:d    r4.6<0;1,0>:d                   
(W)     mov (1|M0)               r39.6<1>:d    r4.7<0;1,0>:d                   
        mov (8|M0)               r53.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r54.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r55.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r56.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r57.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r58.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r59.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r60.0<1>:f    0.0:f                               {Compacted}
        shl (8|M0)               r64.0<1>:d    r63.0<1;1,0>:d    4:w               {Compacted,I@7}
(W&f0.0) cmp (8|M0)   (lt)f0.0   null<1>:uw    r20.8<0;1,0>:ub   0x4:uw             
(W)     or (1|M0)                r47.0<1>:d    r38.6<0;1,0>:d    20480:w               {I@7}
(W)     add (1|M0)               r61.0<1>:d    r38.6<0;1,0>:d    20608:w              
(W)     add (1|M0)               r62.0<1>:d    r38.6<0;1,0>:d    20544:w              
L4344:
(W)     shl (1|M0)               r40.1<1>:d    r41.0<0;1,0>:d    6:w               {Compacted}
(W)     add (1|M0)               r2.0<1>:d     r21.3<0;1,0>:d    -r40.1<0;1,0>:d  {I@1}
(W)     sel (1|M0)    (lt)f0.0   r39.7<1>:ud   r2.0<0;1,0>:ud    0x40:uw              {I@1}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r39.7<0;1,0>:ud   r38.5<0;1,0>:ud  {I@1}
(~f1.1) goto (8|M0)                          L6056                  L6056                
L4416:
(W)     mov (1|M0)               r40.2<1>:d    r38.5<0;1,0>:d                  
L4432:
(W)     add (1|M0)               r2.0<1>:d     r40.1<0;1,0>:d    r40.2<0;1,0>:d   {I@1}
(W)     shl (1|M0)               r40.3<1>:d    r40.2<0;1,0>:d    6:w              
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.6<0;1,0>:uw   {Compacted,I@2}
        sync.nop                             null                             {Compacted,$0.src}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.3<0;1,0>:d    {Compacted,$13.src}
        mov (8|M0)               r68.0<1>:f    0.0:f                               {Compacted}
(W)     add (1|M0)               r5.7<1>:d     r3.0<0;1,0>:d     r43.4<0;1,0>:d   {I@1}
        mov (8|M0)               r66.0<1>:f    0.0:f                               {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
(W)     shl (1|M0)               r6.0<1>:d     r5.7<0;1,0>:d     6:w               {Compacted,I@1}
        mov (8|M0)               r67.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r69.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r40.4<1>:d    0:w                              
        or (8|M0)                r65.0<1>:d    r6.0<0;1,0>:d     r63.0<1;1,0>:d   {Compacted,I@2}
L4576:
(W)     shl (1|M0)               r2.0<1>:d     r40.4<0;1,0>:d    3:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.7<1>:d     r40.4<0;1,0>:d    7:w              
        sync.allrd                           ($2,$3,$4,$5)                
        add (8|M0)               r8.0<1>:d     r65.0<1;1,0>:d    r2.0<0;1,0>:d    {Compacted,I@2}
(W)     or (1|M0)                r7.0<1>:d     r5.7<0;1,0>:d     1024:w               {Compacted,I@2}
        shl (8|M0)               r3.0<1>:d     r8.0<1;1,0>:d     4:w               {Compacted,I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    28:w              
        addc (8|M0)              r6.0<1>:ud    r3.0<1;1,0>:ud    r38.7<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r7.1<1>:d     r5.7<0;1,0>:d     2048:w              
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     or (1|M0)                r7.2<1>:d     r5.7<0;1,0>:d     3072:w              
        sync.allrd                           ($1,$8,$10,$11)                
        add3 (8|M0)              r10.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r39.4<0>:ud      {I@2}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
        add (8|M0)               r2.0<1>:d     r64.0<1;1,0>:d    r5.7<0;1,0>:d    {Compacted}
// key / query-part loads for the score chain: keys[base + part * 8] (float4 per lane); the mad chain below is the score update
        send.ugm (8|M0)          r16      r10     null:0  0x0            0x04403580           {A@2,$6} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r9.0<1>:d     r64.0<1;1,0>:d    r7.0<0;1,0>:d    {Compacted,$14.src}
        add (8|M0)               r3.0<1>:d     r64.0<1;1,0>:d    r7.1<0;1,0>:d    {Compacted}
        add (8|M0)               r12.0<1>:d    r64.0<1;1,0>:d    r7.2<0;1,0>:d    {Compacted}
        send.slm (8|M0)          r22      r2      null:0  0x0            0x02403500           {A@4,$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r26      r9      null:0  0x0            0x02403500           {A@3,$12} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r30      r3      null:0  0x0            0x02403500           {A@2,$0} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r34      r12     null:0  0x0            0x02403500           {A@1,$15} // wr:1+0, rd:4; load.slm.d32x4.a32
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r40.4<0;1,0>:ud   0x7:uw             
        sync.allwr                           ($6,$7)                
        mad (8|M0)               acc0.0<1>:f   r69.0<1;0>:f      r25.0<1;0>:f      r19.0<1>:f       {Compacted,F@1}
        mad (8|M0)               acc1.0<1>:f   r67.0<1;0>:f      r29.0<1;0>:f      r19.0<1>:f       {Compacted,$12.dst}
        mad (8|M0)               acc2.0<1>:f   r66.0<1;0>:f      r33.0<1;0>:f      r19.0<1>:f       {Compacted,$0.dst}
        mad (8|M0)               acc3.0<1>:f   r68.0<1;0>:f      r37.0<1;0>:f      r19.0<1>:f       {Compacted,$15.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:f      r18.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r28.0<1;0>:f      r18.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r18.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r36.0<1;0>:f      r18.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r23.0<1;0>:f      r17.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r27.0<1;0>:f      r17.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r31.0<1;0>:f      r17.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r35.0<1;0>:f      r17.0<1>:f      
        mad (8|M0)               r69.0<1>:f    acc0.0<1;0>:f     r22.0<1;0>:f      r16.0<1>:f      
        mad (8|M0)               r67.0<1>:f    acc1.0<1;0>:f     r26.0<1;0>:f      r16.0<1>:f      
        mad (8|M0)               r66.0<1>:f    acc2.0<1;0>:f     r30.0<1;0>:f      r16.0<1>:f      
        mad (8|M0)               r68.0<1>:f    acc3.0<1;0>:f     r34.0<1;0>:f      r16.0<1>:f      
(~f1.0) goto (8|M0)                          L5168                  L5168                
L5136:
(W)     add (1|M0)               r40.4<1>:d    r40.4<0;1,0>:d    1:w              
(W)     jmpi                                 L4576                                
L5168:
        join (8|M0)                          L6056                                
L5184:
(W)     mov (4|M0)               r95.0<1>:f    r69.0<1;1,0>:f                   {F@4}
(W)     mov (4|M0)               r41.4<1>:ud   r69.4<1;1,0>:ud                 
(~f0.1) goto (8|M0)                          L5360                  L5360                
L5232:
(W)     add (1|M0)               r2.0<1>:f     r95.0<0;1,0>:f    r95.1<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r2.1<1>:f     r95.2<0;1,0>:f    r95.3<0;1,0>:f  
(W)     add (1|M0)               r3.1<1>:f     r41.4<0;1,0>:f    r41.5<0;1,0>:f   {I@2}
(W)     add (1|M0)               r3.2<1>:f     r41.6<0;1,0>:f    r41.7<0;1,0>:f  
(W)     add (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r5.7<1>:f     r3.1<0;1,0>:f     r3.2<0;1,0>:f    {F@2}
(W)     add (1|M0)               r8.0<1>:d     r40.3<0;1,0>:d    16384:w              
(W)     add (1|M0)               r6.0<1>:f     r3.0<0;1,0>:f     r5.7<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r7.0<1>:f     r6.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     send.slm (1|M0)          null     r8      r7:1    0x0            0x02008504           {A@1,$2} // wr:1+1, rd:0; store.slm.d32x1t.a32
L5360:
        join (8|M0)                          L6056                                
L5376:
(W)     mov (4|M0)               r96.0<1>:f    r67.0<1;1,0>:f                  
(W)     mov (4|M0)               r46.4<1>:ud   r67.4<1;1,0>:ud                 
(~f0.1) goto (8|M0)                          L5552                  L5552                
L5424:
(W)     add (1|M0)               r2.0<1>:f     r96.0<0;1,0>:f    r96.1<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r2.1<1>:f     r96.2<0;1,0>:f    r96.3<0;1,0>:f  
(W)     add (1|M0)               r3.1<1>:f     r46.4<0;1,0>:f    r46.5<0;1,0>:f   {I@2}
(W)     add (1|M0)               r3.2<1>:f     r46.6<0;1,0>:f    r46.7<0;1,0>:f  
(W)     add (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r5.7<1>:f     r3.1<0;1,0>:f     r3.2<0;1,0>:f    {F@2}
(W)     add (1|M0)               r8.0<1>:d     r40.3<0;1,0>:d    16388:w               {$2.src}
(W)     add (1|M0)               r6.0<1>:f     r3.0<0;1,0>:f     r5.7<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r7.0<1>:f     r6.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     send.slm (1|M0)          null     r8      r7:1    0x0            0x02008504           {A@1,$3} // wr:1+1, rd:0; store.slm.d32x1t.a32
L5552:
        join (8|M0)                          L6056                                
L5568:
(W)     mov (4|M0)               r97.0<1>:f    r66.0<1;1,0>:f                  
(W)     mov (4|M0)               r47.4<1>:ud   r66.4<1;1,0>:ud                  {$15.src}
(~f0.1) goto (8|M0)                          L5752                  L5752                
L5616:
(W)     add (1|M0)               r2.0<1>:f     r97.0<0;1,0>:f    r97.1<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r2.1<1>:f     r97.2<0;1,0>:f    r97.3<0;1,0>:f  
(W)     add (1|M0)               r3.1<1>:f     r47.4<0;1,0>:f    r47.5<0;1,0>:f   {I@2}
(W)     add (1|M0)               r3.2<1>:f     r47.6<0;1,0>:f    r47.7<0;1,0>:f  
(W)     add (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r5.7<1>:f     r3.1<0;1,0>:f     r3.2<0;1,0>:f    {F@2}
        sync.nop                             null                             {Compacted,$3.src}
(W)     add (1|M0)               r8.0<1>:d     r40.3<0;1,0>:d    16392:w               {$2.src}
(W)     add (1|M0)               r6.0<1>:f     r3.0<0;1,0>:f     r5.7<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r7.0<1>:f     r6.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     send.slm (1|M0)          null     r8      r7:1    0x0            0x02008504           {A@1,$4} // wr:1+1, rd:0; store.slm.d32x1t.a32
L5752:
        join (8|M0)                          L6056                                
L5768:
(W)     mov (4|M0)               r98.0<1>:f    r68.0<1;1,0>:f                  
(W)     mov (4|M0)               r61.4<1>:ud   r68.4<1;1,0>:ud                 
(~f0.1) goto (8|M0)                          L5960                  L5960                
L5816:
(W)     add (1|M0)               r2.0<1>:f     r98.0<0;1,0>:f    r98.1<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r2.1<1>:f     r98.2<0;1,0>:f    r98.3<0;1,0>:f  
(W)     add (1|M0)               r3.1<1>:f     r61.4<0;1,0>:f    r61.5<0;1,0>:f   {I@2}
(W)     add (1|M0)               r3.2<1>:f     r61.6<0;1,0>:f    r61.7<0;1,0>:f  
(W)     add (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r5.7<1>:f     r3.1<0;1,0>:f     r3.2<0;1,0>:f    {F@2}
        sync.allrd                           ($3,$4)                
(W)     add (1|M0)               r8.0<1>:d     r40.3<0;1,0>:d    16396:w               {$2.src}
(W)     add (1|M0)               r6.0<1>:f     r3.0<0;1,0>:f     r5.7<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r7.0<1>:f     r6.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     send.slm (1|M0)          null     r8      r7:1    0x0            0x02008504           {A@1,$5} // wr:1+1, rd:0; store.slm.d32x1t.a32
L5960:
        join (8|M0)                          L6056                                
L5976:
(W)     add (1|M0)               r40.5<1>:d    r40.2<0;1,0>:d    16:w              
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r40.5<0;1,0>:ud   r39.7<0;1,0>:ud  {I@1}
(~f1.0) goto (8|M0)                          L6056                  L6056                
L6024:
(W)     mov (1|M0)               r40.2<1>:d    r40.5<0;1,0>:d                  
(W)     jmpi                                 L4432                                
L6056:
        join (8|M0)                          L8632                                
L6072:
(W)     send.slm (1|M0)          r2       r20     null:0  0x0            0x0210001F           {$6} // wr:1+0, rd:1; fence.slm.none.group
        sync.nop                             null                             {Compacted,$0.src}
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$13.src}
(W)     mov (2|M0)               r3.10<1>:ub   r20.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$6.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$7} // wr:1+0, rd:0; signal barrier
// Barrier 2: all scores of this chunk are in coeff.
(W)     sync.bar                             null                            
(~f0.0) goto (8|M0)                          L7560                  L7560                
L6184:
(W)     add3 (1|M0)              r2.0<1>:d     r38.2<0;0>:d      -r40.1<0;0>:d     1:w              
(W)     cmp (1|M0)    (gt)f1.0   r3.1<1>:ud    r21.1<0;1,0>:ud   r40.1<0;1,0>:ud  {$7.src}
(W)     sel (1|M0)    (lt)f0.0   r3.0<1>:ud    r2.0<0;1,0>:ud    0x40:uw              {I@2}
(W)     and (1|M0)               r40.6<1>:d    r3.0<0;1,0>:d     r3.1<0;1,0>:d    {I@1}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r40.6<0;1,0>:d    0:w               {I@1}
(~f1.1) goto (8|M0)                          L6336                  L6336                
L6280:
(~f0.1) goto (8|M0)                          L6336                  L7384                
L6296:
(W)     mov (1|M0)               r2.0<1>:f     1.0:f                               {Compacted}
(W)     send.slm (1|M0)          null     r61     r2:1    0x0            0x02008504           {A@1,$12} // wr:1+1, rd:0; store.slm.d32x1t.a32
        goto (8|M0)                          L6336                  L7384                
L6336:
        join (8|M0)                          L7384                                
L6352:
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r40.6<0;1,0>:ud   r63.0<1;1,0>:ud 
(f1.1)  goto (8|M0)                          L6408                  L6408                
L6384:
        mov (8|M0)               r70.0<1>:f    -inf:f                               {Compacted}
        goto (8|M0)                          L6408                  L6600                
L6408:
        join (8|M0)                          L6600                                
L6424:
        mov (8|M0)               r71.0<1>:d    r63.0<1;1,0>:d                  
        mov (8|M0)               r70.0<1>:f    -inf:f                               {Compacted}
L6448:
        sync.nop                             null                             {Compacted,$12.src}
        shl (8|M0)               r2.0<1>:d     r71.0<1;1,0>:d    6:w               {Compacted,I@1}
        add (8|M0)               r72.0<1>:d    r71.0<1;1,0>:d    8:w               {Compacted}
        or (8|M0)                acc0.0<1>:d   r2.0<1;1,0>:d     r38.6<0;1,0>:d   {I@2}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r72.0<1;1,0>:ud   r40.6<0;1,0>:ud  {I@2}
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   16384:w              
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@1,$6} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$6.dst}
        sel (8|M0)    (ge)f0.0   r70.0<1>:f    r70.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,F@1}
(~f1.0) goto (8|M0)                          L6600                  L6600                
L6568:
        mov (8|M0)               r71.0<1>:d    r72.0<1;1,0>:d                  
(W)     jmpi                                 L6448                                
L6600:
        join (8|M0)                          L7384                                
L6616:
(W)     mov (8|M0)               r2.0<1>:ud    0xFF800000:ud                              {$12.src}
        mov (8|M0)               r2.0<1>:f     r70.0<1;1,0>:f                   {Compacted,A@1}
(W)     send.slm (1|M0)          r73      r47     null:0  0x0            0x02108500           {$6} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {F@1}
        sync.nop                             null                             {Compacted,$9.src}
(W)     sel (4|M0)    (ge)f0.0   r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
        sync.allrd                           ($2,$3,$4,$5)                
(W)     mov (2|M0)               r7.0<1>:ud    r6.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r5.7<1>:f     r8.0<0;1,0>:f     r8.1<0;1,0>:f    {F@1}
        sync.nop                             null                             {Compacted,$6.dst}
        sync.nop                             null                             {Compacted,$15.src}
(W)     sel (1|M0)    (ge)f0.0   r74.0<1>:f    r73.0<0;1,0>:f    r5.7<0;1,0>:f    {F@1}
(f1.1)  goto (8|M0)                          L6832                  L6832                
L6808:
        mov (8|M0)               r75.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L6832                  L7088                
L6832:
        join (8|M0)                          L7088                                
L6848:
        mov (8|M0)               r76.0<1>:d    r63.0<1;1,0>:d                  
        mov (8|M0)               r75.0<1>:f    0.0:f                               {Compacted}
L6872:
        sync.nop                             null                             {Compacted,$6.src}
        shl (8|M0)               r2.0<1>:d     r76.0<1;1,0>:d    6:w               {Compacted,I@1}
        add (8|M0)               r77.0<1>:d    r76.0<1;1,0>:d    8:w               {Compacted}
        or (8|M0)                acc0.0<1>:d   r2.0<1;1,0>:d     r38.6<0;1,0>:d   {I@2}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r77.0<1;1,0>:ud   r40.6<0;1,0>:ud  {I@2}
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   16384:w              
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@1,$9} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$9.dst}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -r74.0<0;1,0>:f  {Compacted,F@3}
        mul (8|M0)               r3.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f              
// softmax weight: exp2((score - next) * log2 e) (math.exp = native exp2), 8 lanes at a time
        math.exp (8|M0)          r6.0<1>:f     r3.0<1;1,0>:f                    {@1,$10}
        sync.nop                             null                             {Compacted,$10.dst}
        send.slm (8|M0)          null     r2      r6:1    0x0            0x02000504           {$6} // wr:1+1, rd:0; store.slm.d32.a32
        add (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted}
(~f1.1) goto (8|M0)                          L7088                  L7088                
L7056:
        mov (8|M0)               r76.0<1>:d    r77.0<1;1,0>:d                  
(W)     jmpi                                 L6872                                
L7088:
        join (8|M0)                          L7384                                
L7104:
(W)     mov (4|M0)               r99.0<1>:f    r75.0<1;1,0>:f                   {F@1}
(W)     mov (4|M0)               r62.4<1>:ud   r75.4<1;1,0>:ud                  {$14.src}
(~f0.1) goto (8|M0)                          L7384                  L7384                
L7152:
(W)     add (1|M0)               r6.1<1>:f     r73.0<0;1,0>:f    -r74.0<0;1,0>:f  {Compacted,$6.src}
(W)     add (1|M0)               r2.0<1>:f     r99.0<0;1,0>:f    r99.1<0;1,0>:f   {Compacted,F@2}
(W)     mul (1|M0)               r7.0<1>:f     r6.1<0;1,0>:f     1.442695e+00:f               {F@2}
(W)     add (1|M0)               r2.1<1>:f     r99.2<0;1,0>:f    r99.3<0;1,0>:f  
        sync.allrd                           ($1,$10)                
// decay = exp2((old peak - next peak) * log2 e), lane 0 only
(W)     math.exp (1|M0)          r10.0<1>:f    r7.0<0;1,0>:f                    {@2,$8}
        sync.nop                             null                             {Compacted,$8.dst}
(W)     send.slm (1|M0)          null     r61     r10:1   0x0            0x02008504           {$1} // wr:1+1, rd:0; store.slm.d32x1t.a32
(W)     add (1|M0)               r3.1<1>:f     r62.4<0;1,0>:f    r62.5<0;1,0>:f   {I@2}
(W)     add (1|M0)               r3.2<1>:f     r62.6<0;1,0>:f    r62.7<0;1,0>:f  
(W)     add (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r5.7<1>:f     r3.1<0;1,0>:f     r3.2<0;1,0>:f    {F@2}
(W)     add (1|M0)               r6.0<1>:f     r3.0<0;1,0>:f     r5.7<0;1,0>:f    {Compacted,F@1}
(W)     send.slm (1|M0)          r8       r62     null:0  0x0            0x02108500           {$11} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$11.dst}
(W)     mad (1|M0)               r9.0<1>:f     r6.0<0;0>:f       r10.0<0;0>:f      r8.0<0>:f        {Compacted,F@1}
(W)     send.slm (1|M0)          null     r62     r9:1    0x0            0x02008504           {A@1,$14} // wr:1+1, rd:0; store.slm.d32x1t.a32
(W)     send.slm (1|M0)          null     r47     r74:1   0x0            0x02008504           {$15} // wr:1+1, rd:0; store.slm.d32x1t.a32
L7384:
        join (8|M0)                          L7560                                
L7400:
        add (8|M0)               r78.0<1>:d    r40.6<0;1,0>:d    r63.0<1;1,0>:d   {Compacted}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r78.0<1;1,0>:ud   r39.7<0;1,0>:ud  {I@1}
(~f1.0) goto (8|M0)                          L7560                  L7560                
L7440:
        sync.allrd                           ($6,$13)                
        shl (8|M0)               r2.0<1>:d     r78.0<1;1,0>:d    6:w               {Compacted,$12.src}
        add (8|M0)               r78.0<1>:d    r78.0<1;1,0>:d    8:w               {Compacted}
        or (8|M0)                acc0.0<1>:d   r2.0<1;1,0>:d     r38.6<0;1,0>:d   {I@2}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r78.0<1;1,0>:ud   r39.7<0;1,0>:ud  {I@2}
        mov (8|M0)               r3.0<1>:f     0.0:f                               {Compacted}
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   16384:w              
        send.slm (8|M0)          null     r2      r3:1    0x0            0x02000504           {A@1,$13} // wr:1+1, rd:0; store.slm.d32.a32
(f1.1)  goto.b (8|M0)                        L7560                  L7440                
L7560:
        join (8|M0)                          L8632                                
L7576:
        sync.allrd                           ($6,$12,$13)                
(W)     send.slm (1|M0)          r2       r20     null:0  0x0            0x0210001F           {$2} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:ud    0x0:ud                              {$7.src}
(W)     mov (2|M0)               r3.10<1>:ub   r20.11<0;1,0>:ub                
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$2.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$3} // wr:1+0, rd:0; signal barrier
// Barrier 3: the softmax weights, peaks and decays are published.
(W)     sync.bar                             null                            
(W)     mov (1|M0)               r6.0<1>:ud    0x5080:uw                              {$9.src}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r21.3<0;1,0>:d    r40.1<0;1,0>:d  
        sync.allrd                           ($2,$3,$5)                
(W)     send.slm (1|M0)          r7       r6      null:0  0x0            0x0210B500           {A@2,$4} // wr:1+0, rd:1; load.slm.d32x4t.a32
        mul (8|M0)               r84.0<1>:f    r59.0<1;1,0>:f    r7.0<0;1,0>:f    {Compacted,$4.dst}
        mul (8|M0)               r85.0<1>:f    r60.0<1;1,0>:f    r7.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r86.0<1>:f    r57.0<1;1,0>:f    r7.1<0;1,0>:f    {Compacted}
        mul (8|M0)               r87.0<1>:f    r58.0<1;1,0>:f    r7.1<0;1,0>:f    {Compacted}
        mul (8|M0)               r88.0<1>:f    r55.0<1;1,0>:f    r7.2<0;1,0>:f    {Compacted}
        mul (8|M0)               r89.0<1>:f    r56.0<1;1,0>:f    r7.2<0;1,0>:f    {Compacted}
        mul (8|M0)               r90.0<1>:f    r53.0<1;1,0>:f    r7.3<0;1,0>:f    {Compacted}
        mul (8|M0)               r91.0<1>:f    r54.0<1;1,0>:f    r7.3<0;1,0>:f    {Compacted}
(f1.0)  goto (8|M0)                          L8376                  L8376                
L7832:
(W)     mul (1|M0)               acc0.0<1>:d   r40.1<0;1,0>:d    r5.6<0;1,0>:uw  
(W)     mov (1|M0)               r40.7<1>:d    0:w                              
(W)     mach (1|M0)              r79.0<1>:d    r40.1<0;1,0>:d    r5.3<0;1,0>:d   
L7880:
(W)     mul (1|M0)               acc0.0<1>:d   r40.7<0;1,0>:d    r5.6<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r8.0<1>:d     r40.7<0;1,0>:d    r5.3<0;1,0>:d   
(W)     shl (1|M0)               r5.7<1>:d     r40.7<0;1,0>:d    6:w              
(W)     add3 (1|M0)              r2.0<1>:d     r79.0<0;0>:d      r43.4<0;0>:d      r8.0<0>:d        {I@2}
        sync.nop                             null                             {Compacted,$11.src}
(W)     add (1|M0)               r12.0<1>:d    r5.7<0;1,0>:d     16384:w               {I@2}
        sync.nop                             null                             {Compacted,$3.src}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     7:w               {Compacted,I@2}
(W)     send.slm (1|M0)          r8       r12     null:0  0x0            0x0210B500           {A@2,$5} // wr:1+0, rd:1; load.slm.d32x4t.a32
        sync.allrd                           ($10,$14)                
        add (8|M0)               r9.0<1>:d     r3.0<0;1,0>:d     r42.0<1;1,0>:d   {Compacted,I@1}
(W)     add (1|M0)               r40.7<1>:d    r40.7<0;1,0>:d    1:w              
        shl (8|M0)               r6.0<1>:d     r9.0<1;1,0>:d     3:w               {Compacted,I@2}
        shr (8|M0)               r9.0<1>:ud    r9.0<1;1,0>:ud    29:w              
        addc (8|M0)              r7.0<1>:ud    r6.0<1;1,0>:ud    r39.5<0;1,0>:ud  {AccWrEn,Compacted,A@1}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r40.7<0;1,0>:ud   r39.7<0;1,0>:ud 
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($1,$8)                
        add3 (8|M0)              r10.1<2>:ud   r14.0<1;0>:ud     r9.0<1;0>:ud      r39.6<0>:ud      {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
        send.ugm (8|M0)          r18      r10     null:0  0x0            0x04201580           {A@1,$9} // wr:2+0, rd:2; load.ugm.d32x2.a64
        sync.nop                             null                             {Compacted,$9.dst}
        mad (8|M0)               r84.0<1>:f    r84.0<1;0>:f      r18.0<1;0>:f      r8.0<0>:f        {Compacted,$5.dst}
        mad (8|M0)               r85.0<1>:f    r85.0<1;0>:f      r19.0<1;0>:f      r8.0<0>:f        {Compacted}
        mad (8|M0)               r86.0<1>:f    r86.0<1;0>:f      r18.0<1;0>:f      r8.1<0>:f        {Compacted}
        mad (8|M0)               r87.0<1>:f    r87.0<1;0>:f      r19.0<1;0>:f      r8.1<0>:f        {Compacted}
        mad (8|M0)               r88.0<1>:f    r88.0<1;0>:f      r18.0<1;0>:f      r8.2<0>:f        {Compacted}
        mad (8|M0)               r89.0<1>:f    r89.0<1;0>:f      r19.0<1;0>:f      r8.2<0>:f        {Compacted}
        mad (8|M0)               r90.0<1>:f    r90.0<1;0>:f      r18.0<1;0>:f      r8.3<0>:f        {Compacted}
        mad (8|M0)               r91.0<1>:f    r91.0<1;0>:f      r19.0<1;0>:f      r8.3<0>:f        {Compacted}
(f1.1)  goto.b (8|M0)                        L8248                  L7880                
L8248:
        join (8|M0)                          L8376                                
L8264:
        mov (8|M0)               r59.0<1>:ud   r84.0<1;1,0>:ud                  {F@7}
        mov (8|M0)               r60.0<1>:ud   r85.0<1;1,0>:ud                  {F@7}
        mov (8|M0)               r57.0<1>:ud   r86.0<1;1,0>:ud                  {F@6}
        mov (8|M0)               r58.0<1>:ud   r87.0<1;1,0>:ud                  {F@5}
        mov (8|M0)               r55.0<1>:f    r88.0<1;1,0>:f                   {Compacted,F@4}
        mov (8|M0)               r56.0<1>:f    r89.0<1;1,0>:f                   {Compacted,F@4}
        mov (8|M0)               r53.0<1>:f    r90.0<1;1,0>:f                   {Compacted,F@4}
        mov (8|M0)               r54.0<1>:f    r91.0<1;1,0>:f                   {Compacted,F@4}
        goto (8|M0)                          L8376                  L8488                
L8376:
        join (8|M0)                          L8488                                
L8392:
        mov (8|M0)               r59.0<1>:ud   r84.0<1;1,0>:ud                 
        mov (8|M0)               r60.0<1>:ud   r85.0<1;1,0>:ud                 
        mov (8|M0)               r57.0<1>:ud   r86.0<1;1,0>:ud                 
        mov (8|M0)               r58.0<1>:ud   r87.0<1;1,0>:ud                 
        mov (8|M0)               r55.0<1>:f    r88.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r56.0<1>:f    r89.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r53.0<1>:f    r90.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r54.0<1>:f    r91.0<1;1,0>:f                   {Compacted}
L8488:
        join (8|M0)                          L8632                                
L8504:
(W)     send.slm (1|M0)          r2       r20     null:0  0x0            0x0210001F           {$10} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$3.src}
(W)     mov (2|M0)               r3.10<1>:ub   r20.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$10.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$0} // wr:1+0, rd:0; signal barrier
// Barrier 4: every weight is consumed before the next chunk reuses coeff.
(W)     sync.bar                             null                            
(W)     add (1|M0)               r41.0<1>:d    r41.0<0;1,0>:d    1:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r41.0<0;1,0>:ud   r21.7<0;1,0>:ud  {I@1}
(f1.0)  goto.b (8|M0)                        L8632                  L4344                
L8632:
        join (8|M0)                          L10008                                
L8648:
(W)     mul (1|M0)               acc0.0<1>:d   r21.0<0;1,0>:d    r5.4<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r82.0<1>:d    r21.0<0;1,0>:d    r5.2<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r43.4<0;1,0>:d    r21.4<0;1,0>:uw 
(W)     mach (1|M0)              r80.0<1>:d    r43.4<0;1,0>:d    r21.2<0;1,0>:d  
        sync.allrd                           ($6,$13)                
(W)     mov (1|M0)               r2.0<1>:d     256:w                               {$12.src}
(W)     add (1|M0)               r41.1<1>:d    r82.0<0;1,0>:d    r80.0<0;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r41.2<1>:f    r4.2<0;1,0>:f                   
        sync.allrd                           ($2,$3,$4,$5)                
        add (8|M0)               r8.0<1>:d     r41.1<0;1,0>:d    r42.0<1;1,0>:d   {Compacted,I@1}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r21.1<0;1,0>:d    0:w              
(W)     mul (8|M0)               acc0.0<1>:d   r8.0<1;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@2}
        mach (8|M0)              r8.0<1>:d     r8.0<1;1,0>:d     r5.6<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               r43.1<1>:d    r4.3<0;1,0>:d                   
        add (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     r43.5<0;1,0>:d   {Compacted,I@2}
        sync.allrd                           ($10,$14)                
        mad (8|M0)               r9.0<1>:d     r2.0<0;0>:w       r8.0<1;0>:d       258:w               {I@1}
        sync.allrd                           ($0,$7)                
        shl (8|M0)               r3.0<1>:d     r9.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r9.0<1>:ud    r9.0<1;1,0>:ud    30:w              
        addc (8|M0)              r81.0<1>:ud   r3.0<1;1,0>:ud    r41.2<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r83.0<1>:ud   acc0.0<1;0>:ud    r9.0<1;0>:ud      r43.1<0>:ud      {I@2}
(f1.1)  goto (8|M0)                          L10008                  L10008                
L8944:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r5.3<0;1,0>:ud    r5.2<0;1,0>:ud  
        shl (8|M0)               r94.0<1>:d    r42.0<1;1,0>:d    1:w               {Compacted}
        mov (8|M0)               r92.0<2>:d    r81.0<1;1,0>:d                   {I@5}
        mov (8|M0)               r92.1<2>:d    r83.0<1;1,0>:d                   {I@5}
(f1.0)  goto (8|M0)                          L9192                  L9192                
L9016:
(W)     mul (1|M0)               acc0.0<1>:d   r41.1<0;1,0>:d    r5.12<0;1,0>:uw 
(W)     mach (1|M0)              r2.0<1>:d     r41.1<0;1,0>:d    r5.6<0;1,0>:d   
(W)     add (1|M0)               r5.7<1>:d     r2.0<0;1,0>:d     r43.5<0;1,0>:d   {I@1}
        mad (8|M0)               r8.0<1>:d     r94.0<1;0>:d      r5.7<0;0>:d       258:w               {I@1}
        shl (8|M0)               r3.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$9.src}
        addc (8|M0)              r6.0<1>:ud    r3.0<1;1,0>:ud    r41.2<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$11.src}
        sync.allrd                           ($1,$8)                
        add3 (8|M0)              r10.1<2>:ud   r12.0<1;0>:ud     r8.0<1;0>:ud      r43.1<0>:ud      {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r10     r59:2   0x0            0x04001584           {A@1,$12} // wr:2+2, rd:0; store.ugm.d32x2.a64
L9192:
        join (8|M0)                          L10008                                
L9208:
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r21.2<0;1,0>:ud   0x1:uw             
(~f0.1) goto (8|M0)                          L9416                  L9416                
L9240:
(W)     add3 (1|M0)              r2.0<1>:d     r82.0<0;0>:d      r80.0<0;0>:d      1:w              
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@1}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.6<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r5.7<1>:d     r3.0<0;1,0>:d     r43.5<0;1,0>:d   {I@1}
        mad (8|M0)               r8.0<1>:d     r94.0<1;0>:d      r5.7<0;0>:d       258:w               {I@1}
        sync.nop                             null                             {Compacted,$9.src}
        shl (8|M0)               r6.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r6.0<1;1,0>:ud    r41.2<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$11.src}
        sync.allrd                           ($1,$8,$12)                
        add3 (8|M0)              r10.1<2>:ud   r12.0<1;0>:ud     r8.0<1;0>:ud      r43.1<0>:ud      {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r10     r57:2   0x0            0x04001584           {A@1,$13} // wr:2+2, rd:0; store.ugm.d32x2.a64
L9416:
        join (8|M0)                          L10008                                
L9432:
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r21.2<0;1,0>:ud   0x2:uw             
(~f0.0) goto (8|M0)                          L9640                  L9640                
L9464:
(W)     add3 (1|M0)              r2.0<1>:d     r82.0<0;0>:d      r80.0<0;0>:d      2:w              
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@1}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.6<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r5.7<1>:d     r3.0<0;1,0>:d     r43.5<0;1,0>:d   {I@1}
        mad (8|M0)               r8.0<1>:d     r94.0<1;0>:d      r5.7<0;0>:d       258:w               {I@1}
        sync.nop                             null                             {Compacted,$9.src}
        shl (8|M0)               r6.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r6.0<1;1,0>:ud    r41.2<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$11.src}
        sync.allrd                           ($1,$8,$12,$13)                
        add3 (8|M0)              r10.1<2>:ud   r12.0<1;0>:ud     r8.0<1;0>:ud      r43.1<0>:ud      {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r10     r55:2   0x0            0x04001584           {A@1,$14} // wr:2+2, rd:0; store.ugm.d32x2.a64
L9640:
        join (8|M0)                          L10008                                
L9656:
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r21.2<0;1,0>:ud   0x3:uw             
(~f1.1) goto (8|M0)                          L9864                  L9864                
L9688:
(W)     add3 (1|M0)              r2.0<1>:d     r82.0<0;0>:d      r80.0<0;0>:d      3:w              
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@1}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.6<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r5.7<1>:d     r3.0<0;1,0>:d     r43.5<0;1,0>:d   {I@1}
        mad (8|M0)               r8.0<1>:d     r94.0<1;0>:d      r5.7<0;0>:d       258:w               {I@1}
        sync.nop                             null                             {Compacted,$9.src}
        shl (8|M0)               r6.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r6.0<1;1,0>:ud    r41.2<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$11.src}
        sync.allrd                           ($1,$8,$12,$13,$14)                
        add3 (8|M0)              r10.1<2>:ud   r12.0<1;0>:ud     r8.0<1;0>:ud      r43.1<0>:ud      {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r10     r53:2   0x0            0x04001584           {A@1,$0} // wr:2+2, rd:0; store.ugm.d32x2.a64
L9864:
        join (8|M0)                          L10008                                
L9880:
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r21.2<0;1,0>:ud   r42.0<1;1,0>:ud 
(~f1.0) goto (8|M0)                          L10008                  L10008                
L9912:
        shl (8|M0)               r2.0<1>:d     r42.0<1;1,0>:d    2:w               {Compacted}
        add (8|M0)               r3.0<1>:d     r2.0<1;1,0>:d     20480:w               {I@1}
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     20544:w              
        send.slm (8|M0)          r6       r3      null:0  0x0            0x02100500           {A@2,$2} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r7       r2      null:0  0x0            0x02100500           {A@1,$3} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$3.dst}
// last partials store (peak / total words for the query heads)
        send.ugm (8|M0)          null     r92     r6:2    0x0            0x04001584           {$2} // wr:2+2, rd:0; store.ugm.d32x2.a64
L10008:
        join (8|M0)                          L10024                                
L10024:
(W)     mov (8|M0)               r127.0<1>:f   r20.0<1;1,0>:f                   {Compacted}
// Exit: the thread ends.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
// Trailer after the thread ends: compiler marker words and illegal-instruction padding.
L10048:
(W)     mov (16|M0)              null<1>:ud    0xD3C9246:ud                             
(W)     mov (16|M0)              null<1>:ud    0x8ECCA001:ud                             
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
