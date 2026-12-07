// attn_g8: attention of one token, 8 query heads per KV head, width 256. Group x = KV head, y = run of
// 64-key chunks (attn_merge joins the runs), z = token of a prompt chunk (decode runs z = 1); 128 work-items =
// 16 subgroups. Source of truth (bootstrapped from ../attn_g8.cl). SIMD8, stateless 64-bit addressing, no scratch.
// SLM: query [8 heads][64 float4], coeff [64 keys][8 heads], peak/total/keep [8].
// Registers in the loops: r16..r19 = four key components per lane, r22..r57 = the eight queries' float4s,
// acc0..acc3 and r7..r15 = the partial dot products, r103..r123 = value sums per head (moved to r61..r76 to store).
// A run past the visible keys (begin >= end) writes only its peak (-inf) and total (0) and exits: attn_merge
// reads no sums of a run whose peak is -inf.
L0:
// Prologue: block reads of local ids and arguments from the indirect payload.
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
(W)     mov (8|M0)               r77.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (2|M0)               r78.0<1>:d    r77.6<1;1,0>:d                   {A@1}
(W)     mov (1|M0)               r78.2<1>:d    r77.1<0;1,0>:d                  
        sync.nop                             null                             {Compacted,$2.dst}
// Token z: q advances by kv_heads * 8 * 64 float4, partials by kv_heads * 8 * runs * 258 floats, step by 4 words.
(W)     mul (1|M0)               acc0.0<1>:ud  r78.1<0;1,0>:ud   r5.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r3.0<1>:ud    r78.1<0;1,0>:ud   r5.2<0;1,0>:ud   {AccWrEn,$1.dst}
(W)     mov (8|M0)               r17.0<1>:w    0x76543210:v                              
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$0.dst}
(W)     shl (1|M0)               r9.2<1>:d     r3.0<0;1,0>:d     3:w               {Compacted,I@3}
(W)     shl (1|M0)               r5.6<1>:d     r2.0<0;1,0>:d     13:w               {Compacted,I@2}
(W)     shl (1|M0)               r9.0<1>:d     r2.0<0;1,0>:d     3:w               {Compacted}
(W)     addc (1|M0)              r20.0<1>:ud   r5.6<0;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     shr (1|M0)               r9.1<1>:ud    r2.0<0;1,0>:ud    29:w              
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r9.0<0;1,0>:ud    r5.8<0;1,0>:uw   {I@4}
(W)     mach (1|M0)              r12.0<1>:ud   r9.0<0;1,0>:ud    r5.4<0;1,0>:ud   {AccWrEn}
(W)     shl (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     13:w               {Compacted}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    19:w              
(W)     or (1|M0)                r10.0<1>:d    r9.2<0;1,0>:d     r9.1<0;1,0>:d    {I@6}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     or (1|M0)                r7.0<1>:d     r6.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted,I@3}
(W)     mul (1|M0)               acc0.0<1>:d   r5.4<0;1,0>:ud    r10.0<0;1,0>:uw  {I@3}
(W)     mach (1|M0)              r6.0<1>:d     r5.4<0;1,0>:ud    r10.0<0;1,0>:d  
(W)     mul (1|M0)               acc0.0<1>:ud  r11.0<0;1,0>:ud   0x408:uw              {I@4}
(W)     add3 (1|M0)              r17.5<1>:ud   r8.0<0;0>:ud      r7.0<0;0>:ud      r4.1<0>:ud       {I@4}
(W)     mach (1|M0)              r8.0<1>:ud    r11.0<0;1,0>:ud   0x408:ud              {AccWrEn}
(W)     shl (1|M0)               r9.0<1>:d     r78.1<0;1,0>:d    2:w               {Compacted}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r9.1<1>:d     r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     addc (1|M0)              r79.0<1>:ud   r7.0<0;1,0>:ud    r4.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     add (1|M0)               r5.6<1>:d     r12.0<0;1,0>:d    r6.0<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r6.0<1>:ud    r9.1<0;1,0>:ud    r5.0<0;1,0>:ud   {AccWrEn,I@4}
(W)     shr (1|M0)               r10.0<1>:ud   r9.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r6.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r12.1<2>:ud   r14.0<0;0>:ud     r10.0<0;0>:ud     r5.1<0>:ud       {I@1}
(W)     mul (1|M0)               r13.0<1>:d    r5.6<0;1,0>:d     0x408:uw             
// send: load step[4 * token], the token's position.
(W)     send.ugm (1|M0)          r86      r12     null:0  0x0            0x02108580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     add (1|M0)               r2.0<1>:d     r8.0<0;1,0>:d     r13.0<0;1,0>:d   {Compacted,I@1}
(W)     mov (1|M0)               r8.0<1>:f     -qnan(0x3FFFFF):f                               {I@1}
(W)     add3 (1|M0)              r78.3<1>:ud   r3.0<0;0>:ud      r2.0<0;0>:ud      r4.3<0>:ud      
(W)     add (1|M0)               r5.6<1>:d     r86.0<0;1,0>:d    64:w               {Compacted,$3.dst}
(W)     shr (1|M0)               r17.6<1>:ud   r5.6<0;1,0>:ud    6:w               {I@1}
(W)     addc (1|M0)              r2.0<1>:ud    r17.6<0;1,0>:ud   r5.4<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r19.0<1>:ud   r2.0<0;1,0>:ud    0xFFFFFFFF:ud              {AccWrEn,I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r17.4<1>:ud   r7.0<0;0>:ud      r3.0<0;0>:ud      r8.0<0>:ud       {A@1}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r17.4<0;1,0>:ud   0x1:uw              {I@1}
(f1.1)  goto (8|M0)                          L2184                  L2184                
// Visible keys = position + 1; chunks, chunks per run, and this run's [begin, end).
L928:
(W)     shr (1|M0)               r2.0<1>:ud    r5.4<0;1,0>:ud    20:w              
(W)     and (1|M0)               r3.2<1>:d     r5.4<0;1,0>:d     1048575:d              
(W)     mov (1|M0)               r6.1<1>:ud    0x49800000:ud                             
(W)     mov (1|M0)               r3.1<1>:f     r2.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r6.0<1>:f     r3.2<0;1,0>:ud                   {Compacted,I@2}
(W)     shr (1|M0)               r6.3<1>:ud    r17.4<0;1,0>:ud   8:w              
(W)     mad (1|M0)               r5.6<1>:f     r6.0<0;0>:f       r6.1<0;0>:f       r3.1<0>:f        {A@1}
(W)     mov (1|M0)               r7.0<1>:ud    0xB4E00000:ud                             
(W)     add (1|M0)               r6.2<1>:f     r5.6<0;1,0>:f     0.0:f               {F@1}
(W)     mov (1|M0)               r8.0<1>:f     r6.3<0;1,0>:ud                   {Compacted,I@2}
(W)     math.inv (1|M0)          r8.1<1>:f     r6.2<0;1,0>:f                    {@2,$4}
        sync.nop                             null                             {Compacted,$4.dst}
(W)     mad (1|M0)               r9.0<1>:f     r8.1<0;0>:f       r7.0<0;0>:f       r8.1<0>:f        {I@1}
(W)     shr (1|M0)               r13.1<1>:ud   r19.0<0;1,0>:ud   20:w              
(W)     shl (1|M0)               r3.2<1>:d     r17.4<0;1,0>:d    12:w              
(W)     mul (1|M0)               r9.1<1>:f     r9.0<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r10.0<1>:d    1044480:d                              
(W)     or (1|M0)                r5.6<1>:d     r13.1<0;1,0>:d    r3.2<0;1,0>:d    {I@2}
(W)     rndd (1|M0)              r2.0<1>:f     r9.1<0;1,0>:f                    {Compacted,F@1}
(W)     mul (1|M0)               r12.0<1>:f    r3.1<0;1,0>:f     -1.048576e+06:f               {Compacted}
(W)     bfn.0xF8 (1|M0)          r6.2<1>:ud    r5.6<0;0>:ud      r10.0<0;0>:d      r13.1<0>:ud      {I@1} // s0&s1|s2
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
(W)     mad (1|M0)               r8.0<1>:f     r13.0<0;0>:f      r9.4<0;0>:f       -r3.1<0>:f      
(W)     rndd (1|M0)              r3.2<1>:f     r2.2<0;1,0>:f                    {F@2}
(W)     mad (1|M0)               r2.0<1>:f     r8.0<0;0>:f       r14.0<0;0>:f      r9.4<0>:f        {Compacted,F@2}
(W)     mad (1|M0)               r9.1<1>:f     -r3.2<0;0>:f      r2.1<0;0>:f       r9.4<0>:f        {F@2}
(W)     mov (1|M0)               r7.2<1>:ud    0x53800000:ud                             
(W)     mad (1|M0)               r5.7<1>:f     r11.0<0;0>:f      -r6.1<0;0>:f      r9.1<0>:f        {F@1}
(W)     add (1|M0)               r5.6<1>:f     r2.0<0;1,0>:f     -r3.2<0;1,0>:f  
(W)     mad (1|M0)               r7.1<1>:f     r7.0<0;0>:f       r6.1<0;0>:f       r5.7<0>:f        {F@2}
(W)     mul (1|M0)               r3.4<1>:f     r3.1<0;1,0>:f     9.536743e-07:f              
(W)     mad (1|M0)               r10.0<1>:f    r7.1<0;0>:f       r7.2<0;0>:f       r5.6<0>:f        {A@1}
(W)     mov (1|M0)               r3.0<1>:ud    0x0:ud                             
(W)     mul (1|M0)               r8.0<1>:f     r9.0<0;1,0>:f     r10.0<0;1,0>:f   {Compacted,F@1}
(W)     rndd (1|M0)              r9.5<1>:f     r8.0<0;1,0>:f                    {Compacted,F@1}
(W)     mov (1|M0)               r8.0<1>:d     r9.4<0;1,0>:f                    {Compacted,F@1}
(W)     mul (1|M0)               r12.1<1>:f    r2.1<0;1,0>:f     r9.5<0;1,0>:f   
(W)     mul (1|M0)               r3.5<1>:f     r3.4<0;1,0>:f     r9.5<0;1,0>:f   
(W)     rndd (1|M0)              r13.0<1>:f    r12.1<0;1,0>:f                   {Compacted,F@2}
(W)     rndd (1|M0)              r6.2<1>:f     r3.5<0;1,0>:f                    {F@2}
(W)     mad (1|M0)               r12.0<1>:f    r5.6<0;0>:f       r14.0<0;0>:f      r9.5<0>:f       
(W)     add (1|M0)               r3.2<1>:f     r5.7<0;1,0>:f     -r13.0<0;1,0>:f  {F@3}
(W)     mad (1|M0)               r9.1<1>:f     -r6.2<0;0>:f      r3.4<0;0>:f       r9.5<0>:f        {F@3}
(W)     mad (1|M0)               r13.1<1>:f    -r13.0<0;0>:f     r2.1<0;0>:f       r9.5<0>:f       
(W)     add (1|M0)               r16.0<1>:f    r12.0<0;1,0>:f    -r6.2<0;1,0>:f   {Compacted,F@4}
(W)     mad (1|M0)               r16.1<1>:f    r3.2<0;0>:f       -r6.1<0;0>:f      r9.1<0>:f        {F@3}
(W)     mad (1|M0)               r3.3<1>:f     r7.0<0;0>:f       -r6.1<0;0>:f      r13.1<0>:f       {F@3}
(W)     mad (1|M0)               r8.2<1>:f     r16.1<0;0>:f      r6.1<0;0>:f       r16.0<0>:f       {F@2}
(W)     mov (1|M0)               r8.1<1>:d     r9.5<0;1,0>:f                   
(W)     mad (1|M0)               r2.0<1>:f     r3.3<0;0>:f       r6.1<0;0>:f       r8.2<0>:f        {F@1}
(W)     mul (1|M0)               r5.6<1>:f     r9.0<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     rndd (1|M0)              r13.0<1>:f    r5.6<0;1,0>:f                    {Compacted,F@1}
(W)     mad (2|M0)               r7.0<1>:f     r16.0<1;0>:f      r3.0<1;0>:f       -r13.0<0>:f      {A@1}
(W)     mad (1|M0)               r7.2<1>:f     r3.3<0;0>:f       r6.0<0;0>:f       -r13.0<0>:f     
(W)     mul (1|M0)               r9.0<1>:f     r7.0<0;1,0>:f     0x2F800000:f               {Compacted,F@2}
(W)     mov (1|M0)               r3.0<1>:ud    0xCF800000:ud                             
(W)     rndz (1|M0)              r12.0<1>:f    r9.0<0;1,0>:f                    {Compacted,F@1}
(W)     mov (1|M0)               r10.1<1>:d    r7.1<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r10.2<1>:d    r7.2<0;1,0>:f                   
(W)     mad (1|M0)               r6.0<1>:f     r7.0<0;0>:f       r3.0<0;0>:f       r12.0<0>:f       {Compacted,A@1}
(W)     mov (1|M0)               r7.3<1>:d     r13.0<0;1,0>:f                   {Compacted}
(W)     asr (1|M0)               r10.3<1>:d    r10.1<0;1,0>:d    31:w               {I@3}
(W)     shl (1|M0)               r10.4<1>:d    r10.1<0;1,0>:d    20:w              
(W)     mov (1|M0)               r11.0<1>:ud   r6.0<0;1,0>:f                    {F@1}
(W)     addc (1|M0)              r13.0<1>:ud   r10.2<0;1,0>:ud   0x0:ud              {AccWrEn,I@5}
(W)     shr (1|M0)               r8.2<1>:ud    r10.1<0;1,0>:ud   12:w              
(W)     asr (1|M0)               r5.7<1>:d     r10.2<0;1,0>:d    31:w              
(W)     shl (1|M0)               r2.0<1>:d     r10.3<0;1,0>:d    20:w               {Compacted,I@6}
(W)     shl (1|M0)               r14.0<1>:d    r11.0<0;1,0>:d    8:w               {Compacted,I@5}
(W)     mov (1|M0)               r15.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r16.0<1>:ud   r13.0<0;1,0>:ud   r10.4<0;1,0>:ud  {AccWrEn,I@6}
(W)     or (1|M0)                r5.6<1>:d     r2.0<0;1,0>:d     r8.2<0;1,0>:d    {I@4}
(W)     add3 (1|M0)              r18.0<1>:ud   r15.0<0;0>:ud     r14.0<0;0>:ud     r5.7<0>:ud       {I@3}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     cmp (8|M0)    (ge)f1.1   null<1>:ud    r16.0<0;1,0>:ud   r5.4<0;1,0>:ud   {I@4}
(W)     add3 (1|M0)              r8.2<1>:ud    r2.0<0;0>:ud      r18.0<0;0>:ud     r5.6<0>:ud       {I@2}
(W)     mov (1|M0)               r3.0<1>:w     -1:w                              
(W)     shl (1|M0)               r16.1<1>:d    r8.0<0;1,0>:d     20:w               {Compacted}
(W&f1.1) cmp (8|M0)   (eq)f1.1   null<1>:d     r8.2<0;1,0>:d     0:w               {I@3}
(W)     add (1|M0)               r10.0<1>:d    r7.3<0;1,0>:d     r8.1<0;1,0>:d   
(W&~f1.1) cmp (8|M0)  (gt)f1.1   null<1>:ud    r8.2<0;1,0>:ud    0x0:uw             
(W&f1.1) sel (1|M0)              r9.0<1>:d     r3.0<0;1,0>:w     0:w               {I@5}
(W)     add3 (1|M0)              r17.4<1>:d    r16.1<0;0>:d      r10.0<0;0>:d      -r9.0<0>:d       {I@1}
        goto (8|M0)                          L2184                  L2640                
L2184:
        join (8|M0)                          L2640                                
L2200:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r5.4<0;1,0>:d     0:w              
(~f1.0) goto (8|M0)                          L2264                  L2264                
L2232:
(W)     mov (1|M0)               r17.4<1>:d    -1:w                              
        goto (8|M0)                          L2264                  L2640                
L2264:
        join (8|M0)                          L2640                                
L2280:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r5.6<1>:f     r5.4<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r3.3<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r5.7<1>:f     r5.6<0;1,0>:f                    {@2,$5}
(W)     mov (1|M0)               r3.2<1>:f     r19.0<0;1,0>:ud                  {Compacted}
        sync.nop                             null                             {Compacted,$5.dst}
(W)     mad (1|M0)               r6.0<1>:f     r5.7<0;0>:f       r3.3<0;0>:f       r5.7<0>:f        {F@2}
(W)     mov (1|M0)               r2.0<1>:ud    r5.6<0;1,0>:f                   
(W)     mov (1|M0)               r6.2<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r6.1<1>:f     r3.2<0;1,0>:f     r6.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r5.4<0;1,0>:d     -r2.0<0;1,0>:d   {Compacted,I@2}
(W)     add (1|M0)               r3.1<1>:d     r19.0<0;1,0>:d    -r6.2<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    r6.1<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r8.0<1>:f     r3.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r8.1<1>:f     r3.1<0;1,0>:ud                   {Compacted,I@2}
(W)     mov (1|M0)               r7.1<1>:f     r7.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r2.0<1>:f     r3.2<0;0>:f       r7.1<0;0>:f       -r5.6<0>:f       {F@1}
(W)     mad (1|M0)               r2.1<1>:f     r8.1<0;0>:f       r7.1<0;0>:f       -r8.0<0>:f      
(W)     add (1|M0)               r9.0<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r10.0<1>:f    r6.0<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r11.0<1>:ud   r10.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r11.1<1>:d    r11.0<0;1,0>:d    r7.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r11.1<0;1,0>:d    r5.8<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r12.0<1>:d    r11.1<0;1,0>:d    r5.4<0;1,0>:d   
(W)     add (1|M0)               r13.0<1>:d    r19.0<0;1,0>:d    -r12.0<0;1,0>:d  {Compacted,I@1}
(W)     cmp (1|M0)    (ge)f0.0   r16.0<1>:ud   r13.0<0;1,0>:ud   r5.4<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r17.4<1>:d    r11.0<0;0>:d      r7.0<0;0>:d       -r16.0<0>:d      {I@1}
L2640:
        join (8|M0)                          L2656                                
L2656:
(W)     mul (1|M0)               acc0.0<1>:d   r78.0<0;1,0>:d    r17.8<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r85.0<1>:d    r78.0<0;1,0>:d    r17.4<0;1,0>:d   {Compacted}
        mov (8|M0)               r84.0<1>:d    r1.0<1;1,0>:uw                  
(W)     add (1|M0)               r2.0<1>:d     r85.0<0;1,0>:d    r17.4<0;1,0>:d   {Compacted,I@2}
(W)     sel (1|M0)    (lt)f0.0   r79.1<1>:ud   r17.6<0;1,0>:ud   r2.0<0;1,0>:ud   {I@1}
// Empty run: work-items 0..7 store their head's peak (-inf) and total (0), then all exit (L12984).
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r85.0<0;1,0>:ud   r79.1<0;1,0>:ud  {I@1}
(f0.1)  goto (8|M0)                          L3000                  L3000                
L2744:
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0x8:uw             
(~f0.0) goto (8|M0)                          L3000                  L12984                
L2776:
(W)     shl (1|M0)               r2.0<1>:d     r78.2<0;1,0>:d    3:w               {Compacted}
(W)     mov (1|M0)               r3.0<1>:d     256:w                              
        or (8|M0)                r8.0<1>:d     r2.0<0;1,0>:d     r84.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r14.0<1>:f    -inf:f                               {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r8.0<1;1,0>:d     r5.8<0;1,0>:uw   {Compacted,I@1}
        mach (8|M0)              r8.0<1>:d     r8.0<1;1,0>:d     r5.4<0;1,0>:d    {Compacted}
        mov (8|M0)               r15.0<1>:d    0:w                              
        add (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     r78.0<0;1,0>:d   {Compacted,I@2}
        mad (8|M0)               r9.0<1>:d     r3.0<0;0>:w       r8.0<1;0>:d       258:w               {I@1}
        shl (8|M0)               r6.0<1>:d     r9.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r9.0<1>:ud    r9.0<1;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r79.0<0;1,0>:ud   r6.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r11.0<1>:ud   acc0.0<1;0>:ud    r78.3<0;0>:ud     r9.0<1>:ud       {I@3}
        mov (8|M0)               r12.1<2>:ud   r11.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r12.0<2>:d    r7.0<1;1,0>:d                   
// send: store partials[head][run][256..257] = (-inf, 0).
        send.ugm (8|M0)          null     r12     r14:2   0x0            0x04001584           {A@1,$6} // wr:2+2, rd:0; store.ugm.d32x2.a64
        goto (8|M0)                          L3000                  L12984                
L3000:
        join (8|M0)                          L12984                                
// Setup: copy this KV head's eight queries to SLM, four float4 slices at a time.
L3016:
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0x200:uw             
(~f1.1) goto (8|M0)                          L4088                  L4088                
L3048:
(W)     shl (1|M0)               r5.0<1>:d     r78.2<0;1,0>:d    9:w               {Compacted}
        shl (8|M0)               r9.0<1>:w     r1.0<1;1,0>:w     4:w              
        or (8|M0)                r8.0<1>:d     r5.0<0;1,0>:d     r84.0<1;1,0>:d   {Compacted,I@2}
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r1.0<1;1,0>:uw    0x180:uw             
        shl (8|M0)               r2.0<1>:d     r8.0<1;1,0>:d     4:w               {Compacted,I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    28:w              
        addc (8|M0)              r3.0<1>:ud    r20.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r16.0<1>:ud   r9.0<1;1,0>:uw                  
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r7.0<1>:ud    acc0.0<1;0>:ud    r17.5<0;0>:ud     r8.0<1>:ud       {I@4}
        mov (8|M0)               r10.1<2>:ud   r7.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r10.0<2>:d    r3.0<1;1,0>:d                   
// send: load queries (d32x4) and store them to SLM.
        send.ugm (8|M0)          r12      r10     null:0  0x0            0x04403580           {A@1,$7} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.slm (8|M0)          null     r16     r12:4   0x0            0x02003504           {$7} // wr:1+4, rd:0; store.slm.d32x4.a32
(~f1.0) goto (8|M0)                          L3832                  L3832                
L3256:
        add (8|M0)               acc0.0<1>:d   r84.0<1;1,0>:d    128:w               {Compacted}
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0x100:uw             
        or (8|M0)                r8.0<1>:d     acc0.0<1;1,0>:d   r5.0<0;1,0>:d   
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   4:w              
        shl (8|M0)               r3.0<1>:d     r8.0<1;1,0>:d     4:w               {Compacted,I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    28:w              
        addc (8|M0)              r6.0<1>:ud    r20.0<0;1,0>:ud   r3.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r9.0<1>:ud    acc0.0<1;0>:ud    r17.5<0;0>:ud     r8.0<1>:ud       {I@3}
        mov (8|M0)               r10.1<2>:ud   r9.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
        sync.nop                             null                             {Compacted,$7.src}
        send.ugm (8|M0)          r12      r10     null:0  0x0            0x04403580           {A@1,$8} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.slm (8|M0)          null     r2      r12:4   0x0            0x02003504           {$8} // wr:1+4, rd:0; store.slm.d32x4.a32
(~f0.1) goto (8|M0)                          L3832                  L3832                
L3464:
        add (8|M0)               acc0.0<1>:d   r84.0<1;1,0>:d    256:w               {Compacted}
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0x80:uw             
        or (8|M0)                r8.0<1>:d     acc0.0<1;1,0>:d   r5.0<0;1,0>:d   
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   4:w               {$8.src}
        shl (8|M0)               r3.0<1>:d     r8.0<1;1,0>:d     4:w               {Compacted,I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    28:w              
        addc (8|M0)              r6.0<1>:ud    r20.0<0;1,0>:ud   r3.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r9.0<1>:ud    acc0.0<1;0>:ud    r17.5<0;0>:ud     r8.0<1>:ud       {I@3}
        mov (8|M0)               r10.1<2>:ud   r9.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
        send.ugm (8|M0)          r12      r10     null:0  0x0            0x04403580           {A@1,$9} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.slm (8|M0)          null     r2      r12:4   0x0            0x02003504           {$9} // wr:1+4, rd:0; store.slm.d32x4.a32
(~f0.0) goto (8|M0)                          L3832                  L3832                
L3664:
        add (8|M0)               acc0.0<1>:d   r84.0<1;1,0>:d    384:w               {Compacted}
        or (8|M0)                r8.0<1>:d     acc0.0<1;1,0>:d   r5.0<0;1,0>:d   
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   4:w               {$9.src}
        shl (8|M0)               r3.0<1>:d     r8.0<1;1,0>:d     4:w               {Compacted,I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    28:w              
        addc (8|M0)              r6.0<1>:ud    r20.0<0;1,0>:ud   r3.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r9.0<1>:ud    acc0.0<1;0>:ud    r17.5<0;0>:ud     r8.0<1>:ud       {I@3}
        mov (8|M0)               r10.1<2>:ud   r9.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
        send.ugm (8|M0)          r12      r10     null:0  0x0            0x04403580           {A@1,$10} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.slm (8|M0)          null     r2      r12:4   0x0            0x02003504           {$10} // wr:1+4, rd:0; store.slm.d32x4.a32
// peak = -inf, total = 0, keep = 1 for the eight heads.
L3832:
        join (8|M0)                          L4088                                
L3848:
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0x8:uw             
(~f1.1) goto (8|M0)                          L4088                  L4088                
L3880:
        sync.allrd                           ($9,$10)                
        shl (8|M0)               r2.0<1>:w     r1.0<1;1,0>:w     2:w               {$8.src}
        mov (8|M0)               r7.0<1>:f     -inf:f                               {Compacted}
        or (8|M0)                r3.0<1>:w     r2.0<1;1,0>:w     10240:w               {I@1}
        or (8|M0)                r8.0<1>:w     r2.0<1;1,0>:w     10272:w              
        or (8|M0)                r2.0<1>:w     r2.0<1;1,0>:w     10304:w              
        mov (8|M0)               r10.0<1>:f    0.0:f                               {Compacted}
        sync.nop                             null                             {Compacted,$7.src}
        mov (8|M0)               r12.0<1>:f    1.0:f                               {Compacted,$6.src}
        mov (8|M0)               r6.0<1>:ud    r3.0<1;1,0>:uw                   {I@3}
        mov (8|M0)               r9.0<1>:ud    r8.0<1;1,0>:uw                   {I@3}
        mov (8|M0)               r11.0<1>:ud   r2.0<1;1,0>:uw                   {I@3}
// send: SLM stores of peak, total, keep.
        send.slm (8|M0)          null     r6      r7:1    0x0            0x02000504           {A@3,$11} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r9      r10:1   0x0            0x02000504           {A@2,$12} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r11     r12:1   0x0            0x02000504           {A@1,$13} // wr:1+1, rd:0; store.slm.d32.a32
L4088:
        join (8|M0)                          L12984                                
L4104:
(W)     add (1|M0)               r78.7<1>:d    r86.0<0;1,0>:d    1:w               {Compacted}
        sync.allrd                           ($8,$9,$10)                
// send: SLM fence, then work-group barrier.
(W)     send.slm (1|M0)          r2       r77     null:0  0x0            0x0210001F           {$14} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r77.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$14.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$15} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     mov (1|M0)               r78.6<1>:d    r77.8<0;1,0>:ub                 
        mov (8|M0)               r80.0<1>:d    r17.0<1;1,0>:uw                 
(W)     shl (1|M0)               r78.5<1>:d    r78.6<0;1,0>:d    2:w               {I@2}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r17.0<1;1,0>:w    0:w              
(W)     cmp (8|M0)    (lt)f0.0   null<1>:uw    r77.8<0;1,0>:ub   0x8:uw             
(W)     mov (1|M0)               r78.4<1>:d    r4.4<0;1,0>:d                   
(W)     mov (1|M0)               r79.3<1>:d    r4.5<0;1,0>:d                   
(W)     mov (1|M0)               r79.2<1>:d    r4.6<0;1,0>:d                   
(W)     mov (1|M0)               r79.6<1>:d    r4.7<0;1,0>:d                   
        mov (8|M0)               r75.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r76.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r73.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r74.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r71.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r72.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r69.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r70.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r67.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r68.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r65.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r66.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r63.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r64.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r61.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r62.0<1>:f    0.0:f                               {Compacted}
        shl (8|M0)               r87.0<1>:d    r80.0<1;1,0>:d    4:w               {Compacted,I@7}
(W)     or (1|M0)                r83.0<1>:d    r78.5<0;1,0>:d    10240:w               {I@7}
(W)     add (1|M0)               r82.0<1>:d    r78.5<0;1,0>:d    10304:w              
(W)     add (1|M0)               r81.0<1>:d    r78.5<0;1,0>:d    10272:w              
// Chunk loop.
L4544:
(W)     shl (1|M0)               r79.5<1>:d    r85.0<0;1,0>:d    6:w               {Compacted}
(W)     add3 (1|M0)              r81.2<1>:d    r86.0<0;0>:d      -r79.5<0;0>:d     1:w               {I@1}
(W)     sel (1|M0)    (lt)f0.0   r79.4<1>:ud   r81.2<0;1,0>:ud   0x40:uw              {I@1}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r79.4<0;1,0>:ud   r78.6<0;1,0>:ud  {I@1}
(~f1.0) goto (8|M0)                          L7352                  L7352                
L4616:
(W)     mov (1|M0)               r81.1<1>:d    r78.6<0;1,0>:d                  
L4632:
        sync.nop                             null                             {Compacted,$2.src}
(W)     add (1|M0)               r2.0<1>:d     r79.5<0;1,0>:d    r81.1<0;1,0>:d   {I@1}
        mov (8|M0)               r95.0<1>:f    0.0:f                               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.4<0;1,0>:uw   {Compacted,I@1}
        sync.nop                             null                             {Compacted,$1.src}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.2<0;1,0>:d    {Compacted,$15.src}
        mov (8|M0)               r94.0<1>:f    0.0:f                               {Compacted}
(W)     add (1|M0)               r5.6<1>:d     r3.0<0;1,0>:d     r78.2<0;1,0>:d   {I@1}
        mov (8|M0)               r93.0<1>:f    0.0:f                               {Compacted}
        sync.nop                             null                             {Compacted,$11.src}
(W)     shl (1|M0)               r6.0<1>:d     r5.6<0;1,0>:d     6:w               {Compacted,I@1}
        mov (8|M0)               r92.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r91.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r90.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r89.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r88.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r79.7<1>:d    0:w                              
        or (8|M0)                r96.0<1>:d    r6.0<0;1,0>:d     r80.0<1;1,0>:d   {Compacted,I@2}
// Key loop: subgroup S takes keys S, S+16, ... of the chunk; eight parts of 32 columns each.
L4800:
(W)     shl (1|M0)               r2.0<1>:d     r79.7<0;1,0>:d    3:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.6<1>:d     r79.7<0;1,0>:d    7:w              
        add (8|M0)               r8.0<1>:d     r96.0<1;1,0>:d    r2.0<0;1,0>:d    {Compacted,I@2}
(W)     or (1|M0)                r5.7<1>:d     r5.6<0;1,0>:d     1024:w               {I@2}
        shl (8|M0)               r3.0<1>:d     r8.0<1;1,0>:d     4:w               {Compacted,I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    28:w              
        addc (8|M0)              r6.0<1>:ud    r3.0<1;1,0>:ud    r78.4<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r7.0<1>:d     r5.6<0;1,0>:d     2048:w              
        sync.nop                             null                             {Compacted,$7.src}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$6.src}
(W)     or (1|M0)                r7.1<1>:d     r5.6<0;1,0>:d     3072:w              
        sync.allrd                           ($12,$13)                
        add3 (8|M0)              r10.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r79.3<0>:ud      {I@2}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
(W)     or (1|M0)                r2.0<1>:d     r5.6<0;1,0>:d     4096:w              
// send: load one float4 of the key per lane.
        send.ugm (8|M0)          r16      r10     null:0  0x0            0x04403580           {A@2,$3} // wr:2+0, rd:4; load.ugm.d32x4.a64
(W)     or (1|M0)                r2.1<1>:d     r5.6<0;1,0>:d     5120:w              
(W)     or (1|M0)                r2.2<1>:d     r5.6<0;1,0>:d     6144:w              
(W)     or (1|M0)                r2.3<1>:d     r5.6<0;1,0>:d     7168:w              
        add (8|M0)               r9.0<1>:d     r87.0<1;1,0>:d    r5.7<0;1,0>:d    {Compacted}
        add (8|M0)               r3.0<1>:d     r87.0<1;1,0>:d    r5.6<0;1,0>:d    {Compacted}
        add (8|M0)               r8.0<1>:d     r87.0<1;1,0>:d    r7.0<0;1,0>:d    {Compacted}
        add (8|M0)               r6.0<1>:d     r87.0<1;1,0>:d    r7.1<0;1,0>:d    {Compacted}
        sync.nop                             null                             {Compacted,$3.src}
        add (8|M0)               r10.0<1>:d    r87.0<1;1,0>:d    r2.0<0;1,0>:d    {Compacted,I@7}
        add (8|M0)               r11.0<1>:d    r87.0<1;1,0>:d    r2.1<0;1,0>:d    {Compacted,I@7}
        add (8|M0)               r12.0<1>:d    r87.0<1;1,0>:d    r2.2<0;1,0>:d    {Compacted,I@7}
        add (8|M0)               r13.0<1>:d    r87.0<1;1,0>:d    r2.3<0;1,0>:d    {Compacted,I@7}
// send: eight SLM loads, the matching float4 of each query.
        send.slm (8|M0)          r26      r9      null:0  0x0            0x02403500           {A@7,$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r22      r3      null:0  0x0            0x02403500           {A@7,$5} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r30      r8      null:0  0x0            0x02403500           {A@6,$8} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r34      r6      null:0  0x0            0x02403500           {A@5,$9} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r38      r10     null:0  0x0            0x02403500           {A@4,$10} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r42      r11     null:0  0x0            0x02403500           {A@3,$14} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r46      r12     null:0  0x0            0x02403500           {A@2,$1} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r54      r13     null:0  0x0            0x02403500           {A@1,$6} // wr:1+0, rd:4; load.slm.d32x4.a32
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r79.7<0;1,0>:ud   0x7:uw             
        sync.nop                             null                             {Compacted,$5.dst}
        mul (8|M0)               acc0.0<1>:f   r19.0<1;1,0>:f    r25.0<1;1,0>:f   {Compacted,$3.dst}
        mul (8|M0)               acc1.0<1>:f   r19.0<1;1,0>:f    r29.0<1;1,0>:f   {Compacted,$4.dst}
        mul (8|M0)               acc2.0<1>:f   r19.0<1;1,0>:f    r33.0<1;1,0>:f   {Compacted,$8.dst}
        mul (8|M0)               acc3.0<1>:f   r19.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,$9.dst}
        mul (8|M0)               r2.0<1>:f     r19.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted,$10.dst}
        mul (8|M0)               r3.0<1>:f     r19.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted,$14.dst}
        mul (8|M0)               r9.0<1>:f     r19.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted,$1.dst}
        mul (8|M0)               r8.0<1>:f     r19.0<1;1,0>:f    r57.0<1;1,0>:f   {Compacted,$6.dst}
// Four components times eight heads: the partial dot products.
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:f      r18.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r28.0<1;0>:f      r18.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r18.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r36.0<1;0>:f      r18.0<1>:f      
        mad (8|M0)               r13.0<1>:f    r2.0<1;0>:f       r40.0<1;0>:f      r18.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r21.0<1>:f    r3.0<1;0>:f       r44.0<1;0>:f      r18.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r50.0<1>:f    r9.0<1;0>:f       r48.0<1;0>:f      r18.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r58.0<1>:f    r8.0<1;0>:f       r56.0<1;0>:f      r18.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r23.0<1;0>:f      r17.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r27.0<1;0>:f      r17.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r31.0<1;0>:f      r17.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r35.0<1;0>:f      r17.0<1>:f      
        mad (8|M0)               r60.0<1>:f    r13.0<1;0>:f      r39.0<1;0>:f      r17.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r14.0<1>:f    r21.0<1;0>:f      r43.0<1;0>:f      r17.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r7.0<1>:f     r50.0<1;0>:f      r47.0<1;0>:f      r17.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r15.0<1>:f    r58.0<1;0>:f      r55.0<1;0>:f      r17.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r16.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r26.0<1;0>:f      r16.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r16.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r16.0<1>:f      
        mad (8|M0)               r9.0<1>:f     r60.0<1;0>:f      r38.0<1;0>:f      r16.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r10.0<1>:f    r14.0<1;0>:f      r42.0<1;0>:f      r16.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r11.0<1>:f    r7.0<1;0>:f       r46.0<1;0>:f      r16.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r12.0<1>:f    r15.0<1;0>:f      r54.0<1;0>:f      r16.0<1>:f       {Compacted,F@7}
        add (8|M0)               r88.0<1>:f    r88.0<1;1,0>:f    acc0.0<1;1,0>:f 
        add (8|M0)               r89.0<1>:f    r89.0<1;1,0>:f    acc1.0<1;1,0>:f 
        add (8|M0)               r90.0<1>:f    r90.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               r91.0<1>:f    r91.0<1;1,0>:f    acc3.0<1;1,0>:f 
        add (8|M0)               r92.0<1>:f    r92.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,F@7}
        add (8|M0)               r93.0<1>:f    r93.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r94.0<1>:f    r94.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r95.0<1>:f    r95.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,F@7}
(~f1.0) goto (8|M0)                          L5776                  L5776                
L5744:
(W)     add (1|M0)               r79.7<1>:d    r79.7<0;1,0>:d    1:w              
(W)     jmpi                                 L4800                                
L5776:
        join (8|M0)                          L7352                                
L5792:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                             
        mov (8|M0)               r2.0<1>:ud    r88.0<1;1,0>:ud                  {F@7}
(W)     shl (1|M0)               r79.7<1>:d    r81.1<0;1,0>:d    5:w              
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@2}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r5.6<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.7<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r5.0<1>:f     r5.6<0;1,0>:f     r5.7<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L5976                  L5976                
L5936:
(W)     mul (1|M0)               r2.0<1>:f     r5.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r79.7<0;1,0>:d    8192:w              
// Sum over lanes, scale by 1/16, and lane 0 stores coeff[key][head] (one block per head).
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$3} // wr:1+1, rd:0; store.slm.d32x1t.a32
L5976:
        join (8|M0)                          L7352                                
L5992:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$3.src}
        mov (8|M0)               r2.0<1>:ud    r89.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r5.6<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.7<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r5.0<1>:f     r5.6<0;1,0>:f     r5.7<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L6160                  L6160                
L6120:
(W)     mul (1|M0)               r2.0<1>:f     r5.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r79.7<0;1,0>:d    8196:w              
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$4} // wr:1+1, rd:0; store.slm.d32x1t.a32
L6160:
        join (8|M0)                          L7352                                
L6176:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$4.src}
        mov (8|M0)               r2.0<1>:ud    r90.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r5.6<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.7<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r5.0<1>:f     r5.6<0;1,0>:f     r5.7<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L6344                  L6344                
L6304:
(W)     mul (1|M0)               r2.0<1>:f     r5.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r79.7<0;1,0>:d    8200:w              
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$5} // wr:1+1, rd:0; store.slm.d32x1t.a32
L6344:
        join (8|M0)                          L7352                                
L6360:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$5.src}
        mov (8|M0)               r2.0<1>:ud    r91.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r5.6<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.7<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r5.0<1>:f     r5.6<0;1,0>:f     r5.7<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L6528                  L6528                
L6488:
(W)     mul (1|M0)               r2.0<1>:f     r5.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r79.7<0;1,0>:d    8204:w              
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$8} // wr:1+1, rd:0; store.slm.d32x1t.a32
L6528:
        join (8|M0)                          L7352                                
L6544:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$8.src}
        mov (8|M0)               r2.0<1>:ud    r92.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r5.6<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.7<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r5.0<1>:f     r5.6<0;1,0>:f     r5.7<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L6712                  L6712                
L6672:
(W)     mul (1|M0)               r2.0<1>:f     r5.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r79.7<0;1,0>:d    8208:w              
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$9} // wr:1+1, rd:0; store.slm.d32x1t.a32
L6712:
        join (8|M0)                          L7352                                
L6728:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$9.src}
        mov (8|M0)               r2.0<1>:ud    r93.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r5.6<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.7<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r5.0<1>:f     r5.6<0;1,0>:f     r5.7<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L6896                  L6896                
L6856:
(W)     mul (1|M0)               r2.0<1>:f     r5.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r79.7<0;1,0>:d    8212:w              
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$10} // wr:1+1, rd:0; store.slm.d32x1t.a32
L6896:
        join (8|M0)                          L7352                                
L6912:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$10.src}
        mov (8|M0)               r2.0<1>:ud    r94.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r5.6<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.7<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r5.0<1>:f     r5.6<0;1,0>:f     r5.7<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L7080                  L7080                
L7040:
(W)     mul (1|M0)               r2.0<1>:f     r5.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r79.7<0;1,0>:d    8216:w              
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$14} // wr:1+1, rd:0; store.slm.d32x1t.a32
L7080:
        join (8|M0)                          L7352                                
L7096:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$14.src}
        mov (8|M0)               r2.0<1>:ud    r95.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r5.6<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.7<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r5.0<1>:f     r5.6<0;1,0>:f     r5.7<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L7264                  L7264                
L7224:
(W)     mul (1|M0)               r2.0<1>:f     r5.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r79.7<0;1,0>:d    8220:w              
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$2} // wr:1+1, rd:0; store.slm.d32x1t.a32
L7264:
        join (8|M0)                          L7352                                
L7280:
(W)     add (1|M0)               r5.0<1>:d     r81.1<0;1,0>:d    16:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.0<0;1,0>:ud    r79.4<0;1,0>:ud  {I@1}
(~f1.1) goto (8|M0)                          L7352                  L7352                
L7320:
(W)     mov (1|M0)               r81.1<1>:d    r5.0<0;1,0>:d                   
(W)     jmpi                                 L4632                                
L7352:
        join (8|M0)                          L9800                                
L7368:
        sync.allrd                           ($2,$3,$4,$5,$8,$9,$10,$14)                
// send: SLM fence and barrier: all scores of the chunk are written.
(W)     send.slm (1|M0)          r2       r77     null:0  0x0            0x0210001F           {$7} // wr:1+0, rd:1; fence.slm.none.group
        sync.nop                             null                             {Compacted,$1.src}
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$15.src}
(W)     mov (2|M0)               r3.10<1>:ub   r77.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$7.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$6} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(~f0.0) goto (8|M0)                          L8480                  L8480                
// Subgroups 0..7, one per head: running peak over the chunk (online softmax).
L7496:
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r81.2<0;1,0>:ud   r80.0<1;1,0>:ud 
(f1.1)  goto (8|M0)                          L7552                  L7552                
L7528:
        mov (8|M0)               r102.0<1>:f   -inf:f                               {Compacted}
        goto (8|M0)                          L7552                  L7744                
L7552:
        join (8|M0)                          L7744                                
L7568:
        mov (8|M0)               r97.0<1>:d    r80.0<1;1,0>:d                  
        mov (8|M0)               r102.0<1>:f   -inf:f                               {Compacted}
L7592:
        shl (8|M0)               r2.0<1>:d     r97.0<1;1,0>:d    5:w               {Compacted,I@1}
        add (8|M0)               r99.0<1>:d    r97.0<1;1,0>:d    8:w               {Compacted}
        or (8|M0)                acc0.0<1>:d   r2.0<1;1,0>:d     r78.5<0;1,0>:d   {I@2}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r99.0<1;1,0>:ud   r79.4<0;1,0>:ud  {I@2}
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   8192:w              
        sync.nop                             null                             {Compacted,$6.src}
// send: SLM load of this head's scores.
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@1,$11} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$11.dst}
        sel (8|M0)    (ge)f0.0   r102.0<1>:f   r102.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@1}
(~f1.0) goto (8|M0)                          L7744                  L7744                
L7712:
        mov (8|M0)               r97.0<1>:d    r99.0<1;1,0>:d                  
(W)     jmpi                                 L7592                                
L7744:
        join (8|M0)                          L8480                                
L7760:
(W)     mov (8|M0)               r2.0<1>:ud    0xFF800000:ud                             
        mov (8|M0)               r2.0<1>:f     r102.0<1;1,0>:f                  {Compacted,A@1}
// send: SLM load of the previous peak.
(W)     send.slm (1|M0)          r9       r83     null:0  0x0            0x02108500           {$12} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$6.src}
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {F@1}
        sync.nop                             null                             {Compacted,$11.src}
(W)     sel (4|M0)    (ge)f0.0   r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r7.0<1>:ud    r6.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r5.6<1>:f     r8.0<0;1,0>:f     r8.1<0;1,0>:f    {F@1}
        sync.nop                             null                             {Compacted,$12.dst}
        sync.nop                             null                             {Compacted,$0.src}
(W)     sel (1|M0)    (ge)f0.0   r4.0<1>:f     r9.0<0;1,0>:f     r5.6<0;1,0>:f    {F@1}
(f1.1)  goto (8|M0)                          L7968                  L7968                
L7944:
        mov (8|M0)               r101.0<1>:f   0.0:f                               {Compacted}
        goto (8|M0)                          L7968                  L8224                
L7968:
        join (8|M0)                          L8224                                
L7984:
        mov (8|M0)               r98.0<1>:d    r80.0<1;1,0>:d                  
        mov (8|M0)               r101.0<1>:f   0.0:f                               {Compacted}
// Replace each score by exp(score - peak) and sum them.
L8008:
        sync.nop                             null                             {Compacted,$13.src}
        shl (8|M0)               r2.0<1>:d     r98.0<1;1,0>:d    5:w               {Compacted,I@1}
        add (8|M0)               r100.0<1>:d   r98.0<1;1,0>:d    8:w               {Compacted}
        or (8|M0)                acc0.0<1>:d   r2.0<1;1,0>:d     r78.5<0;1,0>:d   {I@2}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r100.0<1;1,0>:ud  r79.4<0;1,0>:ud  {I@2}
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   8192:w              
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@1,$15} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$15.dst}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -r4.0<0;1,0>:f   {Compacted,F@3}
        mul (8|M0)               r3.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r6.0<1>:f     r3.0<1;1,0>:f                    {@1,$3}
        sync.nop                             null                             {Compacted,$3.dst}
        send.slm (8|M0)          null     r2      r6:1    0x0            0x02000504           {$13} // wr:1+1, rd:0; store.slm.d32.a32
        add (8|M0)               r101.0<1>:f   r101.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted}
(~f1.1) goto (8|M0)                          L8224                  L8224                
L8192:
        mov (8|M0)               r98.0<1>:d    r100.0<1;1,0>:d                 
(W)     jmpi                                 L8008                                
L8224:
        join (8|M0)                          L8480                                
L8240:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$13.src}
        mov (8|M0)               r2.0<1>:ud    r101.0<1;1,0>:ud                 {F@1}
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r5.6<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.7<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r4.1<1>:f     r5.6<0;1,0>:f     r5.7<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L8480                  L8480                
L8368:
(W)     add (1|M0)               r2.0<1>:f     r9.0<0;1,0>:f     -r4.0<0;1,0>:f   {Compacted}
(W)     mul (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     1.442695e+00:f               {F@1}
// keep = exp(old peak - peak); total = total * keep + sum; store keep, total and peak.
(W)     math.exp (1|M0)          r6.0<1>:f     r3.0<0;1,0>:f                    {@1,$4}
(W)     send.slm (1|M0)          null     r82     r6:1    0x0            0x02008504           {$4} // wr:1+1, rd:0; store.slm.d32x1t.a32
(W)     send.slm (1|M0)          r8       r81     null:0  0x0            0x02108500           {$5} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mad (1|M0)               r7.0<1>:f     r4.1<0;0>:f       r6.0<0;0>:f       r8.0<0>:f        {Compacted,$5.dst}
(W)     send.slm (1|M0)          null     r81     r7:1    0x0            0x02008504           {A@1,$8} // wr:1+1, rd:0; store.slm.d32x1t.a32
(W)     send.slm (1|M0)          null     r83     r4:1    0x0            0x02008504           {$0} // wr:1+1, rd:0; store.slm.d32x1t.a32
L8480:
        join (8|M0)                          L9800                                
L8496:
        sync.nop                             null                             {Compacted,$13.src}
// send: SLM fence and barrier: coefficients are ready.
(W)     send.slm (1|M0)          r2       r77     null:0  0x0            0x0210001F           {$9} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:ud    0x0:ud                              {$6.src}
(W)     mov (2|M0)               r3.10<1>:ub   r77.11<0;1,0>:ub                
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$9.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$10} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (1|M0)               r6.0<1>:ud    0x2840:uw                              {$11.src}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r78.7<0;1,0>:d    r79.5<0;1,0>:d  
        sync.nop                             null                             {Compacted,$8.src}
// send: SLM load keep[0..7]; scale the accumulators by it.
(W)     send.slm (1|M0)          r7       r6      null:0  0x0            0x0210C500           {A@2,$14} // wr:1+0, rd:1; load.slm.d32x8t.a32
        mul (8|M0)               r123.0<1>:f   r61.0<1;1,0>:f    r7.0<0;1,0>:f    {Compacted,$14.dst}
        mul (8|M0)               r122.0<1>:f   r62.0<1;1,0>:f    r7.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r121.0<1>:f   r63.0<1;1,0>:f    r7.1<0;1,0>:f    {Compacted}
        mul (8|M0)               r120.0<1>:f   r64.0<1;1,0>:f    r7.1<0;1,0>:f    {Compacted}
        mul (8|M0)               r119.0<1>:f   r65.0<1;1,0>:f    r7.2<0;1,0>:f    {Compacted}
        mul (8|M0)               r118.0<1>:f   r66.0<1;1,0>:f    r7.2<0;1,0>:f    {Compacted}
        mul (8|M0)               r117.0<1>:f   r67.0<1;1,0>:f    r7.3<0;1,0>:f    {Compacted}
        mul (8|M0)               r116.0<1>:f   r68.0<1;1,0>:f    r7.3<0;1,0>:f    {Compacted}
        mul (8|M0)               r110.0<1>:f   r69.0<1;1,0>:f    r7.4<0;1,0>:f    {Compacted}
        mul (8|M0)               r109.0<1>:f   r70.0<1;1,0>:f    r7.4<0;1,0>:f    {Compacted}
        mul (8|M0)               r108.0<1>:f   r71.0<1;1,0>:f    r7.5<0;1,0>:f    {Compacted}
        mul (8|M0)               r107.0<1>:f   r72.0<1;1,0>:f    r7.5<0;1,0>:f    {Compacted}
        mul (8|M0)               r106.0<1>:f   r73.0<1;1,0>:f    r7.6<0;1,0>:f    {Compacted}
        mul (8|M0)               r105.0<1>:f   r74.0<1;1,0>:f    r7.6<0;1,0>:f    {Compacted}
        mul (8|M0)               r104.0<1>:f   r75.0<1;1,0>:f    r7.7<0;1,0>:f    {Compacted}
        mul (8|M0)               r103.0<1>:f   r76.0<1;1,0>:f    r7.7<0;1,0>:f    {Compacted}
(f1.0)  goto (8|M0)                          L9448                  L9448                
L8808:
(W)     mov (1|M0)               r79.7<1>:d    0:w                              
// Value loop over the chunk's keys.
L8824:
(W)     add (1|M0)               r2.0<1>:d     r79.5<0;1,0>:d    r79.7<0;1,0>:d   {I@1}
        sync.allrd                           ($7,$13)                
(W)     shl (1|M0)               r12.0<1>:d    r79.7<0;1,0>:d    5:w               {Compacted,$6.src}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.4<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.2<0;1,0>:d    {Compacted,$10.src}
(W)     add (1|M0)               r2.0<1>:d     r12.0<0;1,0>:d    8192:w               {I@3}
(W)     add (1|M0)               r5.6<1>:d     r3.0<0;1,0>:d     r78.2<0;1,0>:d   {I@2}
// send: SLM block load of the eight heads' coefficients for this key.
(W)     send.slm (1|M0)          r13      r2      null:0  0x0            0x0210C500           {A@2,$2} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     shl (1|M0)               r6.0<1>:d     r5.6<0;1,0>:d     7:w               {Compacted,I@1}
(W)     add (1|M0)               r79.7<1>:d    r79.7<0;1,0>:d    1:w              
        add (8|M0)               r8.0<1>:d     r6.0<0;1,0>:d     r84.0<1;1,0>:d   {Compacted,I@2}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r79.7<0;1,0>:ud   r79.4<0;1,0>:ud  {I@2}
        shl (8|M0)               r7.0<1>:d     r8.0<1;1,0>:d     3:w               {Compacted,A@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    29:w              
        sync.nop                             null                             {Compacted,$12.src}
        addc (8|M0)              r9.0<1>:ud    r7.0<1;1,0>:ud    r79.2<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r10.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r79.6<0>:ud      {I@1}
        mov (8|M0)               r10.0<2>:d    r9.0<1;1,0>:d                   
// send: load two value channels per work-item (2*tid, 2*tid+1).
        send.ugm (8|M0)          r18      r10     null:0  0x0            0x04201580           {A@1,$11} // wr:2+0, rd:2; load.ugm.d32x2.a64
        sync.nop                             null                             {Compacted,$11.dst}
// acc[head] += coeff * value.
        mad (8|M0)               r123.0<1>:f   r123.0<1;0>:f     r18.0<1;0>:f      r13.0<0>:f       {Compacted,$2.dst}
        mad (8|M0)               r122.0<1>:f   r122.0<1;0>:f     r19.0<1;0>:f      r13.0<0>:f       {Compacted}
        mad (8|M0)               r121.0<1>:f   r121.0<1;0>:f     r18.0<1;0>:f      r13.1<0>:f       {Compacted}
        mad (8|M0)               r120.0<1>:f   r120.0<1;0>:f     r19.0<1;0>:f      r13.1<0>:f       {Compacted}
        mad (8|M0)               r119.0<1>:f   r119.0<1;0>:f     r18.0<1;0>:f      r13.2<0>:f       {Compacted}
        mad (8|M0)               r118.0<1>:f   r118.0<1;0>:f     r19.0<1;0>:f      r13.2<0>:f       {Compacted}
        mad (8|M0)               r117.0<1>:f   r117.0<1;0>:f     r18.0<1;0>:f      r13.3<0>:f       {Compacted}
        mad (8|M0)               r116.0<1>:f   r116.0<1;0>:f     r19.0<1;0>:f      r13.3<0>:f       {Compacted}
        mad (8|M0)               r110.0<1>:f   r110.0<1;0>:f     r18.0<1;0>:f      r13.4<0>:f       {Compacted}
        mad (8|M0)               r109.0<1>:f   r109.0<1;0>:f     r19.0<1;0>:f      r13.4<0>:f       {Compacted}
        mad (8|M0)               r108.0<1>:f   r108.0<1;0>:f     r18.0<1;0>:f      r13.5<0>:f       {Compacted}
        mad (8|M0)               r107.0<1>:f   r107.0<1;0>:f     r19.0<1;0>:f      r13.5<0>:f       {Compacted}
        mad (8|M0)               r106.0<1>:f   r106.0<1;0>:f     r18.0<1;0>:f      r13.6<0>:f       {Compacted}
        mad (8|M0)               r105.0<1>:f   r105.0<1;0>:f     r19.0<1;0>:f      r13.6<0>:f       {Compacted}
        mad (8|M0)               r104.0<1>:f   r104.0<1;0>:f     r18.0<1;0>:f      r13.7<0>:f       {Compacted}
        mad (8|M0)               r103.0<1>:f   r103.0<1;0>:f     r19.0<1;0>:f      r13.7<0>:f       {Compacted}
(f1.1)  goto.b (8|M0)                        L9224                  L8824                
L9224:
        join (8|M0)                          L9448                                
L9240:
        mov (8|M0)               r61.0<1>:ud   r123.0<1;1,0>:ud                
        mov (8|M0)               r62.0<1>:ud   r122.0<1;1,0>:ud                
        mov (8|M0)               r63.0<1>:ud   r121.0<1;1,0>:ud                
        mov (8|M0)               r64.0<1>:ud   r120.0<1;1,0>:ud                
        mov (8|M0)               r65.0<1>:ud   r119.0<1;1,0>:ud                
        mov (8|M0)               r66.0<1>:ud   r118.0<1;1,0>:ud                 {F@7}
        mov (8|M0)               r67.0<1>:ud   r117.0<1;1,0>:ud                 {F@7}
        mov (8|M0)               r68.0<1>:ud   r116.0<1;1,0>:ud                 {F@7}
        mov (8|M0)               r69.0<1>:f    r110.0<1;1,0>:f                  {Compacted,F@7}
        mov (8|M0)               r70.0<1>:f    r109.0<1;1,0>:f                  {Compacted,F@7}
        mov (8|M0)               r71.0<1>:f    r108.0<1;1,0>:f                  {Compacted,F@7}
        mov (8|M0)               r72.0<1>:f    r107.0<1;1,0>:f                  {Compacted,F@7}
        mov (8|M0)               r73.0<1>:f    r106.0<1;1,0>:f                  {Compacted,F@7}
        mov (8|M0)               r74.0<1>:f    r105.0<1;1,0>:f                  {Compacted,F@7}
        mov (8|M0)               r75.0<1>:f    r104.0<1;1,0>:f                  {Compacted,F@7}
        mov (8|M0)               r76.0<1>:f    r103.0<1;1,0>:f                  {Compacted,F@7}
        goto (8|M0)                          L9448                  L9656                
L9448:
        join (8|M0)                          L9656                                
L9464:
        mov (8|M0)               r61.0<1>:ud   r123.0<1;1,0>:ud                
        mov (8|M0)               r62.0<1>:ud   r122.0<1;1,0>:ud                
        mov (8|M0)               r63.0<1>:ud   r121.0<1;1,0>:ud                
        mov (8|M0)               r64.0<1>:ud   r120.0<1;1,0>:ud                
        mov (8|M0)               r65.0<1>:ud   r119.0<1;1,0>:ud                
        mov (8|M0)               r66.0<1>:ud   r118.0<1;1,0>:ud                
        mov (8|M0)               r67.0<1>:ud   r117.0<1;1,0>:ud                
        mov (8|M0)               r68.0<1>:ud   r116.0<1;1,0>:ud                
        mov (8|M0)               r69.0<1>:f    r110.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r70.0<1>:f    r109.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r71.0<1>:f    r108.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r72.0<1>:f    r107.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r73.0<1>:f    r106.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r74.0<1>:f    r105.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r75.0<1>:f    r104.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r76.0<1>:f    r103.0<1;1,0>:f                  {Compacted}
L9656:
        join (8|M0)                          L9800                                
L9672:
// send: SLM fence and barrier before coeff is overwritten by the next chunk.
(W)     send.slm (1|M0)          r2       r77     null:0  0x0            0x0210001F           {$15} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$10.src}
(W)     mov (2|M0)               r3.10<1>:ub   r77.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$15.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$1} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     add (1|M0)               r85.0<1>:d    r85.0<0;1,0>:d    1:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r85.0<0;1,0>:ud   r79.1<0;1,0>:ud  {I@1}
(f1.0)  goto.b (8|M0)                        L9800                  L4544                
// Write the partials: for each head, 256 sums, and work-item `head` adds peak and total.
L9800:
        join (8|M0)                          L12984                                
L9816:
        mov (8|M0)               r8.0<1>:d     r1.0<1;1,0>:uw                  
(W)     shl (1|M0)               r78.2<1>:d    r78.2<0;1,0>:d    3:w              
        sync.allrd                           ($2,$3,$4,$5,$8,$9,$10,$13,$14)                
        shl (8|M0)               r2.0<1>:d     r8.0<1;1,0>:d     3:w               {Compacted,I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    29:w              
        addc (8|M0)              r125.0<1>:ud  r79.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r1.0<1;1,0>:w     0:w              
        add3 (8|M0)              r124.0<1>:ud  acc0.0<1;0>:ud    r78.3<0;0>:ud     r8.0<1>:ud       {I@3}
(W)     mul (1|M0)               acc0.0<1>:d   r78.2<0;1,0>:d    r5.8<0;1,0>:uw  
        sync.allrd                           ($1,$6)                
(W)     mach (1|M0)              r3.0<1>:d     r78.2<0;1,0>:d    r5.4<0;1,0>:d    {$15.src}
(W)     add (1|M0)               r5.6<1>:d     r3.0<0;1,0>:d     r78.0<0;1,0>:d   {Compacted,I@1}
(W)     mul (1|M0)               r78.4<1>:d    r5.6<0;1,0>:d     258:w               {I@1}
        sync.nop                             null                             {Compacted,$11.src}
(W)     shl (1|M0)               r6.0<1>:d     r78.4<0;1,0>:d    2:w               {Compacted,I@1}
(W)     shr (1|M0)               r9.0<1>:ud    r78.4<0;1,0>:ud   30:w               {$12.src}
        addc (8|M0)              r7.0<1>:ud    r125.0<1;1,0>:ud  r6.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$7.src}
        add3 (8|M0)              r12.1<2>:ud   r10.0<1;0>:ud     r124.0<1;0>:ud    r9.0<0>:ud       {I@1}
        mov (8|M0)               r12.0<2>:d    r7.0<1;1,0>:d                   
// send: store the two channels of head 0; the same pattern repeats for heads 1..7.
        send.ugm (8|M0)          null     r12     r61:2   0x0            0x04001584           {A@1,$3} // wr:2+2, rd:0; store.ugm.d32x2.a64
(~f0.1) goto (8|M0)                          L10304                  L10304                
L10120:
(W)     mov (1|M0)               r3.0<1>:ud    0x2820:uw                             
(W)     add (1|M0)               r2.0<1>:d     r78.4<0;1,0>:d    256:w               {Compacted}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$4} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x2800:uw                             
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.slm (1|M0)          r9       r7      null:0  0x0            0x02108500           {A@2,$5} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     addc (1|M0)              r8.0<1>:ud    r79.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r5.6<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$3.src}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@3}
        sync.nop                             null                             {Compacted,$5.dst}
(W)     mov (1|M0)               r9.1<1>:f     r6.0<0;1,0>:f                    {Compacted,$4.dst}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r78.3<0;0>:ud     r5.6<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r12     r9:1    0x0            0x02009584           {A@1,$6} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L10304:
        join (8|M0)                          L12984                                
L10320:
(W)     add (1|M0)               r2.0<1>:d     r78.2<0;1,0>:d    1:w               {Compacted}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r1.0<1;1,0>:w     1:w              
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.8<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.4<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r5.6<1>:d     r3.0<0;1,0>:d     r78.0<0;1,0>:d   {Compacted,I@1}
(W)     mul (1|M0)               r78.4<1>:d    r5.6<0;1,0>:d     258:w               {I@1}
(W)     shl (1|M0)               r6.0<1>:d     r78.4<0;1,0>:d    2:w               {Compacted,I@1}
(W)     shr (1|M0)               r8.0<1>:ud    r78.4<0;1,0>:ud   30:w              
        addc (8|M0)              r7.0<1>:ud    r125.0<1;1,0>:ud  r6.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($3,$6)                
        add3 (8|M0)              r12.1<2>:ud   r10.0<1;0>:ud     r124.0<1;0>:ud    r8.0<0>:ud       {I@1}
        mov (8|M0)               r12.0<2>:d    r7.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r12     r63:2   0x0            0x04001584           {A@1,$7} // wr:2+2, rd:0; store.ugm.d32x2.a64
(~f0.0) goto (8|M0)                          L10688                  L10688                
L10504:
(W)     mov (1|M0)               r3.0<1>:ud    0x2824:uw                             
(W)     add (1|M0)               r2.0<1>:d     r78.4<0;1,0>:d    256:w               {Compacted}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$8} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x2804:uw                             
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.slm (1|M0)          r9       r7      null:0  0x0            0x02108500           {A@2,$9} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     addc (1|M0)              r8.0<1>:ud    r79.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r5.6<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$7.src}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@3}
        sync.nop                             null                             {Compacted,$9.dst}
(W)     mov (1|M0)               r9.1<1>:f     r6.0<0;1,0>:f                    {Compacted,$8.dst}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r78.3<0;0>:ud     r5.6<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r12     r9:1    0x0            0x02009584           {A@1,$10} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L10688:
        join (8|M0)                          L12984                                
L10704:
(W)     add (1|M0)               r2.0<1>:d     r78.2<0;1,0>:d    2:w               {Compacted}
        cmp (8|M0)    (eq)f1.1   null<1>:w     r1.0<1;1,0>:w     2:w              
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.8<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.4<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r5.6<1>:d     r3.0<0;1,0>:d     r78.0<0;1,0>:d   {Compacted,I@1}
(W)     mul (1|M0)               r78.4<1>:d    r5.6<0;1,0>:d     258:w               {I@1}
(W)     shl (1|M0)               r6.0<1>:d     r78.4<0;1,0>:d    2:w               {Compacted,I@1}
(W)     shr (1|M0)               r8.0<1>:ud    r78.4<0;1,0>:ud   30:w              
        addc (8|M0)              r7.0<1>:ud    r125.0<1;1,0>:ud  r6.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($7,$10)                
        add3 (8|M0)              r12.1<2>:ud   r10.0<1;0>:ud     r124.0<1;0>:ud    r8.0<0>:ud       {I@1}
        mov (8|M0)               r12.0<2>:d    r7.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r12     r65:2   0x0            0x04001584           {A@1,$11} // wr:2+2, rd:0; store.ugm.d32x2.a64
(~f1.1) goto (8|M0)                          L11072                  L11072                
L10888:
(W)     mov (1|M0)               r3.0<1>:ud    0x2828:uw                             
(W)     add (1|M0)               r2.0<1>:d     r78.4<0;1,0>:d    256:w               {Compacted}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$12} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x2808:uw                             
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.slm (1|M0)          r9       r7      null:0  0x0            0x02108500           {A@2,$13} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     addc (1|M0)              r8.0<1>:ud    r79.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r5.6<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$11.src}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@3}
        sync.nop                             null                             {Compacted,$13.dst}
(W)     mov (1|M0)               r9.1<1>:f     r6.0<0;1,0>:f                    {Compacted,$12.dst}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r78.3<0;0>:ud     r5.6<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r12     r9:1    0x0            0x02009584           {A@1,$14} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L11072:
        join (8|M0)                          L12984                                
L11088:
(W)     add (1|M0)               r2.0<1>:d     r78.2<0;1,0>:d    3:w               {Compacted}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r1.0<1;1,0>:w     3:w              
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.8<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.4<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r5.6<1>:d     r3.0<0;1,0>:d     r78.0<0;1,0>:d   {Compacted,I@1}
(W)     mul (1|M0)               r78.4<1>:d    r5.6<0;1,0>:d     258:w               {I@1}
(W)     shl (1|M0)               r6.0<1>:d     r78.4<0;1,0>:d    2:w               {Compacted,I@1}
(W)     shr (1|M0)               r8.0<1>:ud    r78.4<0;1,0>:ud   30:w              
        addc (8|M0)              r7.0<1>:ud    r125.0<1;1,0>:ud  r6.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($11,$14)                
        add3 (8|M0)              r12.1<2>:ud   r10.0<1;0>:ud     r124.0<1;0>:ud    r8.0<0>:ud       {I@1}
        mov (8|M0)               r12.0<2>:d    r7.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r12     r67:2   0x0            0x04001584           {A@1,$15} // wr:2+2, rd:0; store.ugm.d32x2.a64
(~f1.0) goto (8|M0)                          L11456                  L11456                
L11272:
(W)     mov (1|M0)               r3.0<1>:ud    0x282C:uw                             
(W)     add (1|M0)               r2.0<1>:d     r78.4<0;1,0>:d    256:w               {Compacted}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$1} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x280C:uw                             
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.slm (1|M0)          r9       r7      null:0  0x0            0x02108500           {A@2,$2} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     addc (1|M0)              r8.0<1>:ud    r79.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r5.6<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$15.src}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@3}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mov (1|M0)               r9.1<1>:f     r6.0<0;1,0>:f                    {Compacted,$1.dst}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r78.3<0;0>:ud     r5.6<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r12     r9:1    0x0            0x02009584           {A@1,$3} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L11456:
        join (8|M0)                          L12984                                
L11472:
(W)     add (1|M0)               r2.0<1>:d     r78.2<0;1,0>:d    4:w               {Compacted}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r1.0<1;1,0>:w     4:w              
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.8<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.4<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r5.6<1>:d     r3.0<0;1,0>:d     r78.0<0;1,0>:d   {Compacted,I@1}
(W)     mul (1|M0)               r78.4<1>:d    r5.6<0;1,0>:d     258:w               {I@1}
(W)     shl (1|M0)               r6.0<1>:d     r78.4<0;1,0>:d    2:w               {Compacted,I@1}
(W)     shr (1|M0)               r8.0<1>:ud    r78.4<0;1,0>:ud   30:w              
        addc (8|M0)              r7.0<1>:ud    r125.0<1;1,0>:ud  r6.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($3,$15)                
        add3 (8|M0)              r12.1<2>:ud   r10.0<1;0>:ud     r124.0<1;0>:ud    r8.0<0>:ud       {I@1}
        mov (8|M0)               r12.0<2>:d    r7.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r12     r69:2   0x0            0x04001584           {A@1,$4} // wr:2+2, rd:0; store.ugm.d32x2.a64
(~f0.1) goto (8|M0)                          L11840                  L11840                
L11656:
(W)     mov (1|M0)               r3.0<1>:ud    0x2830:uw                             
(W)     add (1|M0)               r2.0<1>:d     r78.4<0;1,0>:d    256:w               {Compacted}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$5} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x2810:uw                             
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.slm (1|M0)          r9       r7      null:0  0x0            0x02108500           {A@2,$6} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     addc (1|M0)              r8.0<1>:ud    r79.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r5.6<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@3}
        sync.nop                             null                             {Compacted,$6.dst}
(W)     mov (1|M0)               r9.1<1>:f     r6.0<0;1,0>:f                    {Compacted,$5.dst}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r78.3<0;0>:ud     r5.6<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r12     r9:1    0x0            0x02009584           {A@1,$7} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L11840:
        join (8|M0)                          L12984                                
L11856:
(W)     add (1|M0)               r2.0<1>:d     r78.2<0;1,0>:d    5:w               {Compacted}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r1.0<1;1,0>:w     5:w              
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.8<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.4<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r5.6<1>:d     r3.0<0;1,0>:d     r78.0<0;1,0>:d   {Compacted,I@1}
(W)     mul (1|M0)               r78.4<1>:d    r5.6<0;1,0>:d     258:w               {I@1}
(W)     shl (1|M0)               r6.0<1>:d     r78.4<0;1,0>:d    2:w               {Compacted,I@1}
(W)     shr (1|M0)               r8.0<1>:ud    r78.4<0;1,0>:ud   30:w              
        addc (8|M0)              r7.0<1>:ud    r125.0<1;1,0>:ud  r6.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($4,$7)                
        add3 (8|M0)              r12.1<2>:ud   r10.0<1;0>:ud     r124.0<1;0>:ud    r8.0<0>:ud       {I@1}
        mov (8|M0)               r12.0<2>:d    r7.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r12     r71:2   0x0            0x04001584           {A@1,$8} // wr:2+2, rd:0; store.ugm.d32x2.a64
(~f0.0) goto (8|M0)                          L12224                  L12224                
L12040:
(W)     mov (1|M0)               r3.0<1>:ud    0x2834:uw                             
(W)     add (1|M0)               r2.0<1>:d     r78.4<0;1,0>:d    256:w               {Compacted}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$9} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x2814:uw                             
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.slm (1|M0)          r9       r7      null:0  0x0            0x02108500           {A@2,$10} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     addc (1|M0)              r8.0<1>:ud    r79.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r5.6<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$8.src}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@3}
        sync.nop                             null                             {Compacted,$10.dst}
(W)     mov (1|M0)               r9.1<1>:f     r6.0<0;1,0>:f                    {Compacted,$9.dst}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r78.3<0;0>:ud     r5.6<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r12     r9:1    0x0            0x02009584           {A@1,$11} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L12224:
        join (8|M0)                          L12984                                
L12240:
(W)     add (1|M0)               r2.0<1>:d     r78.2<0;1,0>:d    6:w               {Compacted}
        cmp (8|M0)    (eq)f1.1   null<1>:w     r1.0<1;1,0>:w     6:w              
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.8<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.4<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r5.6<1>:d     r3.0<0;1,0>:d     r78.0<0;1,0>:d   {Compacted,I@1}
(W)     mul (1|M0)               r78.4<1>:d    r5.6<0;1,0>:d     258:w               {I@1}
(W)     shl (1|M0)               r6.0<1>:d     r78.4<0;1,0>:d    2:w               {Compacted,I@1}
(W)     shr (1|M0)               r8.0<1>:ud    r78.4<0;1,0>:ud   30:w              
        addc (8|M0)              r7.0<1>:ud    r125.0<1;1,0>:ud  r6.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($8,$11)                
        add3 (8|M0)              r12.1<2>:ud   r10.0<1;0>:ud     r124.0<1;0>:ud    r8.0<0>:ud       {I@1}
        mov (8|M0)               r12.0<2>:d    r7.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r12     r73:2   0x0            0x04001584           {A@1,$12} // wr:2+2, rd:0; store.ugm.d32x2.a64
(~f1.1) goto (8|M0)                          L12608                  L12608                
L12424:
(W)     mov (1|M0)               r3.0<1>:ud    0x2838:uw                             
(W)     add (1|M0)               r2.0<1>:d     r78.4<0;1,0>:d    256:w               {Compacted}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$13} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x2818:uw                             
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.slm (1|M0)          r9       r7      null:0  0x0            0x02108500           {A@2,$14} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     addc (1|M0)              r8.0<1>:ud    r79.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r5.6<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$12.src}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@3}
        sync.nop                             null                             {Compacted,$14.dst}
(W)     mov (1|M0)               r9.1<1>:f     r6.0<0;1,0>:f                    {Compacted,$13.dst}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r78.3<0;0>:ud     r5.6<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r12     r9:1    0x0            0x02009584           {A@1,$15} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L12608:
        join (8|M0)                          L12984                                
L12624:
(W)     add (1|M0)               r2.0<1>:d     r78.2<0;1,0>:d    7:w               {Compacted}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r1.0<1;1,0>:w     7:w              
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.8<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.4<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r5.6<1>:d     r3.0<0;1,0>:d     r78.0<0;1,0>:d   {Compacted,I@1}
(W)     mul (1|M0)               r78.0<1>:d    r5.6<0;1,0>:d     258:w               {Compacted,I@1}
(W)     shl (1|M0)               r6.0<1>:d     r78.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     shr (1|M0)               r8.0<1>:ud    r78.0<0;1,0>:ud   30:w              
        addc (8|M0)              r7.0<1>:ud    r125.0<1;1,0>:ud  r6.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($12,$15)                
        add3 (8|M0)              r12.1<2>:ud   r10.0<1;0>:ud     r124.0<1;0>:ud    r8.0<0>:ud       {I@1}
        mov (8|M0)               r12.0<2>:d    r7.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r12     r75:2   0x0            0x04001584           {A@1,$1} // wr:2+2, rd:0; store.ugm.d32x2.a64
(~f1.0) goto (8|M0)                          L12984                  L12984                
L12800:
(W)     mov (1|M0)               r3.0<1>:ud    0x283C:uw                             
(W)     add (1|M0)               r2.0<1>:d     r78.0<0;1,0>:d    256:w               {Compacted}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$2} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x281C:uw                             
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.slm (1|M0)          r9       r7      null:0  0x0            0x02108500           {A@2,$3} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     addc (1|M0)              r8.0<1>:ud    r79.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r5.6<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$1.src}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@3}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mov (1|M0)               r9.1<1>:f     r6.0<0;1,0>:f                    {Compacted,$2.dst}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r78.3<0;0>:ud     r5.6<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r12     r9:1    0x0            0x02009584           {A@1,$4} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L12984:
        join (8|M0)                          L13000                                
L13000:
(W)     mov (8|M0)               r127.0<1>:f   r77.0<1;1,0>:f                   {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L13024:
(W)     mov (16|M0)              null<1>:ud    0x5991B3A4:ud                             
(W)     mov (16|M0)              null<1>:ud    0x138C55D0:ud                             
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
