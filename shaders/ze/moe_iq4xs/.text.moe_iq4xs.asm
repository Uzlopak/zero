// moe_iq4xs(x, gate, up, routes, act, k, n): one token's IQ4_XS gate and up expert rows joined by SiLU,
// act[slot][r] = silu(gate_e[r] . x) * (up_e[r] . x), e = routes[slot]. Native SIMD8, 16 subgroups of 8 per
// group: subgroup s takes rows first = 128 * group + 8s .. + 7, lane = row. The weights are interleaved in groups
// of eight rows (qwen4_ze_interleave_iq4xs): per group and block, 1088 bytes of d[8], high scale bits[8], low
// scale nibbles[8], then nibble word w of row l at 64 + 32w + 4l, so each field is one uniform load of the eight
// rows. pairs[byte] in SLM = the two FP16 codebook values of a byte. Grid (n / 128, used). Baseline ../moe_iq4xs.cl.
// Registers: r4.0:1 x, r4.2:3 gate, r4.4:5 up, r4.6:7 routes, r5.0:1 act, r5.2 k, r5.3 n; r73.1 = first,
// r73.3 = blocks; r101.5 / r101.4 = the gate / up group block; r89.4 = block b, r92.6 = sub-block j;
// r100 / r93 = the lane's gate / up sum.
L0:
// Prologue block reads: local ids, then the arguments.
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x20:ud              {I@2}
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mad (1|M0)               r127.2<1>:ud  r127.2<0;0>:ud    r127.0<0;0>:uw    0x60:uw              {I@1}
(W)     mov (8|M0)               r4.0<1>:ud    r1.0<1;1,0>:ud                  
// send: the per-thread payload (local ids).
(W)     send.dc0 (8|M0)          r1       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:uw              {$0.src}
// send: the kernel arguments.
(W)     send.dc0 (8|M0)          r3       r127    null:0  0x0            0x021842FD           {A@1,$1} // wr:1h+0, rd:1; oword aligned block read x2
        nop                    
        nop                    
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                              {$1.src}
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
// send: the remaining arguments.
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x021842FD           {A@1,$2} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r65.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
// Work-items 0..255 of the table (two per work-item): pairs[e] = (codebook[e & 15], codebook[e >> 4]) as FP16.
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r1.0<1;1,0>:uw    0x100:uw              {A@1}
(W)     mov (1|M0)               r73.0<1>:d    r65.1<0;1,0>:d                   {I@3}
(~f1.0) goto (8|M0)                          L1048                  L1048                
L352:
        and (8|M0)               r2.0<1>:w     r1.0<1;1,0>:w     15:w              
(W)     mov (1|M0)               r7.0<1>:f     5.310016e-16:f                              
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r2.0<1;1,0>:uw    0xC:uw              {I@1}
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r2.0<1;1,0>:uw    0x8:uw             
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r2.0<1;1,0>:uw    0x4:uw             
        shr (8|M0)               r6.0<1>:uw    r1.0<1;1,0>:uw    1:w              
(W)     mov (1|M0)               r9.0<1>:hf    0x18:hf                             
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0xC0:uw             
(f1.0)  sel (8|M0)               r8.0<1>:d     r7.0<0;1,0>:d     1901675829:d               {F@2}
(f0.1)  mov (8|M0)               r8.0<1>:f     0xF6EADDCF:f                               {I@1}
(f0.0)  mov (8|M0)               r8.0<1>:f     0xBFAD9881:f                              
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0x80:uw              {F@2}
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0x40:uw              {F@1}
        shl (8|M0)               r3.0<1>:w     r1.0<1;1,0>:w     3:w               {$1.dst}
        bfn.0x78 (8|M0)          r13.0<1>:uw   r6.0<1;0>:uw      r9.0<0;0>:w       24:w               // (~s0|~s1)^~s2
(f1.1)  sel (8|M0)               r12.0<1>:d    r7.0<0;1,0>:d     1901675829:d              
        bfn.0x78 (8|M0)          r10.0<1>:uw   r3.0<1;0>:uw      r9.0<0;0>:w       24:w               {I@3} // (~s0|~s1)^~s2
(f0.1)  mov (8|M0)               r12.0<1>:f    0xF6EADDCF:f                               {I@2}
        mov (8|M0)               r77.0<1>:d    r13.0<1;1,0>:uw                 
(f0.0)  mov (8|M0)               r12.0<1>:f    0xBFAD9881:f                              
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     r10.0<1;1,0>:uw  {I@2}
        shl (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    r77.0<1;1,0>:d   {Compacted,A@1}
        asr (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     24:w               {Compacted,I@2}
        asr (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    24:w               {Compacted,I@2}
        mov (8|M0)               r11.0<1>:f    r8.0<1;1,0>:d                    {Compacted,I@2}
        mov (8|M0)               r14.0<1>:f    r12.0<1;1,0>:d                   {Compacted,I@1}
        shl (8|M0)               r89.0<1>:w    r1.0<1;1,0>:w     2:w              
        mov (8|M0)               r85.0<1>:hf   r11.0<1;1,0>:f                   {F@2}
        mov (8|M0)               r15.0<2>:hf   r14.0<1;1,0>:f                   {F@2}
        mov (8|M0)               r18.0<1>:ud   r89.0<1;1,0>:uw                  {I@1}
        mov (8|M0)               r16.1<2>:uw   r15.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r16.0<2>:uw   r85.0<1;1,0>:uw                 
        mov (8|M0)               r17.8<1>:hf   r85.8<1;1,0>:hf                 
// send: store pairs[e] to SLM.
        send.slm (8|M0)          null     r18     r16:1   0x0            0x02000504           {A@1,$3} // wr:1+1, rd:0; store.slm.d32.a32
(~f0.1) goto (8|M0)                          L1048                  L1048                
L872:
(W)     mov (1|M0)               r2.0<1>:f     5.310016e-16:f                              
        or (8|M0)                r7.0<1>:w     r89.0<1;1,0>:w    512:w              
(f0.0)  sel (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     1901675829:d               {F@1}
        mov (8|M0)               r9.0<2>:uw    r85.0<1;1,0>:uw                 
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   r77.0<1;1,0>:d  
        mov (8|M0)               r8.0<1>:ud    r7.0<1;1,0>:uw                   {I@4}
        shr (8|M0)               r3.0<1>:ud    r3.0<1;1,0>:ud    24:w               {I@2}
        mov (8|M0)               r6.0<2>:hf    r3.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r85.8<1>:uw   r6.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r9.1<2>:uw    r85.8<1;1,0>:uw                  {I@1}
// send: store pairs[e + 128] to SLM.
        send.slm (8|M0)          null     r8      r9:1    0x0            0x02000504           {A@1,$4} // wr:1+1, rd:0; store.slm.d32.a32
L1048:
        join (8|M0)                          L1064                                
L1064:
// SLM fence and work-group barrier: the table is complete.
(W)     send.slm (1|M0)          r2       r65     null:0  0x0            0x0210001F           {$5} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$1.dst}
(W)     mov (2|M0)               r3.10<1>:ub   r65.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$5.dst}
// send: signal the work-group barrier; sync.bar waits for it.
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$6} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
// first = 128 * group + 8 * subgroup; a subgroup past n leaves.
(W)     shl (1|M0)               r5.4<1>:d     r73.0<0;1,0>:d    7:w               {Compacted,$2.dst}
(W)     shl (1|M0)               r6.0<1>:d     r65.8<0;1,0>:ub   3:w              
(W)     add (1|M0)               r73.1<1>:d    r5.4<0;1,0>:d     r6.0<0;1,0>:d    {I@1}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r73.1<0;1,0>:ud   r5.3<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L8000                  L8000                
L1224:
(W)     mov (1|M0)               r73.2<1>:d    r65.6<0;1,0>:d                  
(W)     shr (1|M0)               r73.3<1>:ud   r5.2<0;1,0>:ud    8:w              
(W)     shl (1|M0)               r2.0<1>:d     r73.2<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r3.0<1>:ud    r73.2<0;1,0>:ud   30:w               {$6.src}
(W)     addc (1|M0)              r6.0<1>:ud    r2.0<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r73.3<0;1,0>:d    0:w              
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (1|M0)               r8.0<2>:f     r6.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r8.1<2>:ud    r7.0<0;0>:ud      r3.0<0;0>:ud      r4.7<0>:ud       {I@1}
(W)     mov (8|M0)               r92.0<1>:w    0x76543210:v                              
// send: load routes[slot], the expert.
(W)     send.ugm (1|M0)          r9       r8      null:0  0x0            0x02108580           {A@1,$7} // wr:1+0, rd:1; load.ugm.d32x1t.a64
// Group block (expert * n + first) / 8, times 1088 bytes, from gate (r73.4:r105.0) and up (r73.5:r105.1).
(W)     mul (1|M0)               acc0.0<1>:ud  r9.0<0;1,0>:ud    r5.6<0;1,0>:uw   {$7.dst}
(W)     mach (1|M0)              r11.0<1>:ud   r9.0<0;1,0>:ud    r5.3<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r12.0<1>:ud   r10.0<0;1,0>:ud   r73.1<0;1,0>:ud  {AccWrEn,I@1}
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shr (1|M0)               r17.0<1>:ud   r12.0<0;1,0>:ud   3:w               {I@2}
(W)     add (1|M0)               r14.0<1>:ud   r13.0<0;1,0>:ud   r11.0<0;1,0>:ud  {Compacted,I@2}
        sync.nop                             null                             {Compacted,$3.src}
(W)     shl (1|M0)               r16.0<1>:d    r14.0<0;1,0>:d    29:w               {Compacted,I@1}
(W)     shr (1|M0)               r15.0<1>:ud   r14.0<0;1,0>:ud   3:w              
(W)     or (1|M0)                r18.0<1>:d    r17.0<0;1,0>:d    r16.0<0;1,0>:d   {Compacted,I@2}
(W)     mul (1|M0)               acc0.0<1>:ud  r18.0<0;1,0>:ud   r73.6<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r20.0<1>:ud   r18.0<0;1,0>:ud   r73.3<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r19.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r73.3<0;1,0>:ud   r15.0<0;1,0>:uw 
(W)     mach (1|M0)              r21.0<1>:d    r73.3<0;1,0>:ud   r15.0<0;1,0>:d  
(W)     mul (1|M0)               acc0.0<1>:ud  r19.0<0;1,0>:ud   0x440:uw              {I@3}
(W)     mach (1|M0)              r24.0<1>:ud   r19.0<0;1,0>:ud   0x440:ud              {AccWrEn}
(W)     add (1|M0)               r22.0<1>:d    r20.0<0;1,0>:d    r21.0<0;1,0>:d   {Compacted,I@3}
(W)     mov (1|M0)               r23.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               r25.0<1>:d    r22.0<0;1,0>:d    0x440:uw              {I@2}
(W)     addc (1|M0)              r27.0<1>:ud   r23.0<0;1,0>:ud   r4.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     add (1|M0)               r26.0<1>:d    r24.0<0;1,0>:d    r25.0<0;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r28.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r105.0<1>:ud  r23.0<0;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r105.1<1>:ud  r27.0<0;1,0>:ud                  {I@4}
(W)     mov (1|M0)               r29.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r73.4<1>:ud   r28.0<0;0>:ud     r26.0<0;0>:ud     r4.3<0>:ud       {I@4}
(W)     add3 (1|M0)              r73.5<1>:ud   r29.0<0;0>:ud     r26.0<0;0>:ud     r4.5<0>:ud       {I@2}
(~f0.1) goto (8|M0)                          L1808                  L1808                
L1768:
        mov (8|M0)               r100.0<1>:ud  0x0:ud                             
        mov (8|M0)               r93.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L1808                  L7680                
L1808:
        join (8|M0)                          L7680                                
L1824:
(W)     mov (1|M0)               r73.6<1>:d    r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r73.7<1>:d    r4.1<0;1,0>:d                   
(W)     mov (1|M0)               r89.4<1>:d    0:w                              
        mov (8|M0)               r93.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r100.0<1>:f   0.0:f                               {Compacted,I@6}
(W)     mov (2|M0)               r101.4<1>:d   r105.0<1;1,0>:d                 
// Loop over the blocks b.
L1904:
(W)     addc (1|M0)              r2.0<1>:ud    r101.5<0;1,0>:ud  0x10:ud              {AccWrEn,I@1}
(W)     mov (1|M0)               r10.0<2>:d    r101.5<0;1,0>:d                 
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r6.0<1>:ud    r101.5<0;1,0>:ud  0x20:ud              {AccWrEn}
(W)     mov (1|M0)               r10.1<2>:d    r73.4<0;1,0>:d                  
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r8.0<1>:ud    r101.4<0;1,0>:ud  0x10:ud              {AccWrEn}
(W)     mov (1|M0)               r11.0<2>:d    r101.4<0;1,0>:d                 
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r11.1<2>:d    r73.5<0;1,0>:d                  
(W)     mov (1|M0)               r12.0<2>:f    r2.0<0;1,0>:f                    {Compacted,I@7}
(W)     add (1|M0)               r12.1<2>:ud   r3.0<0;1,0>:ud    r73.4<0;1,0>:ud  {I@7}
(W)     mov (1|M0)               r13.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@5}
(W)     add (1|M0)               r13.1<2>:ud   r9.0<0;1,0>:ud    r73.5<0;1,0>:ud  {I@3}
(W)     mov (2|M0)               r14.0<1>:f    r10.0<1;1,0>:f                   {Compacted}
(W)     mov (2|M0)               r16.0<1>:f    r11.0<1;1,0>:f                   {Compacted,I@3}
(W)     mov (2|M0)               r15.0<1>:f    r12.0<1;1,0>:f                   {Compacted,A@2}
(W)     mov (2|M0)               r17.0<1>:f    r13.0<1;1,0>:f                   {Compacted,A@1}
// send: load the gate block's d[8] (16 bytes, uniform; lane l's half is element l).
(W)     send.ugm (1|M0)          r18      r14     null:0  0x0            0x0210B580           {A@4,$8} // wr:1+0, rd:1; load.ugm.d32x4t.a64
// send: load the up block's d[8].
(W)     send.ugm (1|M0)          r20      r16     null:0  0x0            0x0210B580           {A@3,$9} // wr:1+0, rd:1; load.ugm.d32x4t.a64
// send: load the gate block's high scale bits[8].
(W)     send.ugm (1|M0)          r19      r15     null:0  0x0            0x0210B580           {A@2,$10} // wr:1+0, rd:1; load.ugm.d32x4t.a64
// send: load the up block's high scale bits[8].
(W)     send.ugm (1|M0)          r21      r17     null:0  0x0            0x0210B580           {A@1,$11} // wr:1+0, rd:1; load.ugm.d32x4t.a64
(W)     addc (1|M0)              r22.0<1>:ud   r101.4<0;1,0>:ud  0x20:ud              {AccWrEn}
(W)     mov (1|M0)               r24.0<2>:f    r6.0<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r23.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r101.0<1>:ud  r101.5<0;1,0>:ud  0x40:ud              {AccWrEn}
(W)     add (1|M0)               r24.1<2>:ud   r7.0<0;1,0>:ud    r73.4<0;1,0>:ud 
(W)     mov (1|M0)               r25.0<2>:f    r22.0<0;1,0>:f                   {Compacted,I@4}
(W)     add (1|M0)               r25.1<2>:ud   r23.0<0;1,0>:ud   r73.5<0;1,0>:ud  {I@3}
(W)     mov (1|M0)               r26.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r102.0<1>:ud  r101.4<0;1,0>:ud  0x40:ud              {AccWrEn}
(W)     mov (2|M0)               r27.0<1>:f    r24.0<1;1,0>:f                   {Compacted,A@2}
(W)     mov (2|M0)               r28.0<1>:f    r25.0<1;1,0>:f                   {Compacted,A@2}
(W)     mov (1|M0)               r29.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
// send: load the gate block's low scale nibbles[8] (32 bytes, uniform: lane l's word is element l).
(W)     send.ugm (1|M0)          r96      r27     null:0  0x0            0x0210C580           {A@2,$12} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        sync.nop                             null                             {Compacted,F@1}
// send: load the up block's low scale nibbles[8].
(W)     send.ugm (1|M0)          r99      r28     null:0  0x0            0x0210C580           {$13} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     shl (1|M0)               r89.5<1>:d    r89.4<0;1,0>:d    8:w              
(W)     mov (1|M0)               r92.4<1>:d    15:w                              
(W)     mov (1|M0)               r92.5<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r92.6<1>:d    0:w                              
(W)     add (1|M0)               r89.6<1>:ud   r26.0<0;1,0>:ud   r73.4<0;1,0>:ud  {I@6}
(W)     add (1|M0)               r89.7<1>:ud   r29.0<0;1,0>:ud   r73.5<0;1,0>:ud  {I@5}
        mov (8|M0)               r94.0<1>:f    r18.0<1;1,0>:hf                  {$8.dst}
        mov (8|M0)               r97.0<1>:f    r20.0<1;1,0>:hf                  {$9.dst}
        mov (8|M0)               r95.0<1>:d    r19.0<1;1,0>:uw                  {$10.dst}
        mov (8|M0)               r98.0<1>:d    r21.0<1;1,0>:uw                  {$11.dst}
// Loop over the sub-blocks j (32 values each).
L2512:
(W)     shl (1|M0)               r2.0<1>:d     r92.6<0;1,0>:d    5:w               {Compacted,I@5}
(W)     shl (1|M0)               r16.0<1>:d    r92.6<0;1,0>:d    7:w               {Compacted}
(W)     addc (1|M0)              r3.0<1>:ud    r89.5<0;1,0>:ud   r2.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r92.6<0;1,0>:ud   0x7:uw             
(W)     shl (1|M0)               r5.4<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r7.0<1>:ud    r5.4<0;1,0>:ud    r73.6<0;1,0>:ud  {AccWrEn,I@2}
(W)     shr (1|M0)               r34.0<1>:ud   r3.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r11.0<1>:ud   r7.0<0;1,0>:ud    0x20:ud              {AccWrEn,I@3}
(W)     shl (1|M0)               r35.0<1>:d    r6.0<0;1,0>:d     2:w               {Compacted}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r13.0<1>:ud   r7.0<0;1,0>:ud    0x40:ud              {AccWrEn}
(W)     or (1|M0)                r36.0<1>:d    r35.0<0;1,0>:d    r34.0<0;1,0>:d   {Compacted,I@3}
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r15.0<1>:ud   r7.0<0;1,0>:ud    0x60:ud              {AccWrEn}
(W)     add3 (1|M0)              r37.0<1>:ud   r10.0<0;0>:ud     r36.0<0;0>:ud     r73.7<0>:ud      {I@3}
(W)     mov (1|M0)               r17.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r18.0<1>:ud   r101.0<0;1,0>:ud  r16.0<0;1,0>:ud  {AccWrEn,F@2}
(W)     mov (1|M0)               r38.0<2>:f    r7.0<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r19.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r20.0<1>:ud   r102.0<0;1,0>:ud  r16.0<0;1,0>:ud  {AccWrEn,F@2}
(W)     mov (1|M0)               r22.0<2>:f    r18.0<0;1,0>:f                   {Compacted,I@3}
(W)     mov (1|M0)               r21.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r22.1<2>:ud   r19.0<0;1,0>:ud   r89.6<0;1,0>:ud  {I@3}
(W)     mov (1|M0)               r23.0<2>:f    r20.0<0;1,0>:f                   {Compacted,I@3}
(W)     add (1|M0)               r23.1<2>:ud   r21.0<0;1,0>:ud   r89.7<0;1,0>:ud  {I@2}
(W)     mov (2|M0)               r24.0<1>:f    r22.0<1;1,0>:f                   {Compacted,A@2}
(W)     mov (2|M0)               r25.0<1>:f    r23.0<1;1,0>:f                   {Compacted,A@1}
        sync.allrd                           ($12,$13)                
// send: load gate nibble words 4j..4j+3 of the eight rows (128 bytes, uniform: word 4j+w of row l is r26+w element l).
(W)     send.ugm (1|M0)          r26      r24     null:0  0x0            0x0240E580           {A@2,$14} // wr:1+0, rd:4; load.ugm.d32x32t.a64
// send: load the up nibble words 4j..4j+3 (r30..r33).
(W)     send.ugm (1|M0)          r30      r25     null:0  0x0            0x0240E580           {A@1,$15} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (1|M0)               r38.1<2>:d    r37.0<0;1,0>:d                  
(W)     mov (1|M0)               r42.0<2>:f    r13.0<0;1,0>:f                   {Compacted}
        sync.nop                             null                             {Compacted,I@1}
// send: load eight of the sub-block's 32 values of x (uniform).
(W)     send.ugm (1|M0)          r40      r38     null:0  0x0            0x0210C580           {$0} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     add (1|M0)               r42.1<2>:ud   r14.0<0;1,0>:ud   r37.0<0;1,0>:ud  {Compacted}
(W)     mov (1|M0)               r48.0<2>:f    r11.0<0;1,0>:f                   {Compacted}
// send: load eight of the sub-block's 32 values of x (uniform).
(W)     send.ugm (1|M0)          r44      r42     null:0  0x0            0x0210C580           {A@1,$1} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     add (1|M0)               r48.1<2>:ud   r12.0<0;1,0>:ud   r37.0<0;1,0>:ud  {Compacted}
(W)     mov (1|M0)               r54.0<2>:f    r15.0<0;1,0>:f                   {Compacted}
// send: load eight of the sub-block's 32 values of x (uniform).
(W)     send.ugm (1|M0)          r53      r48     null:0  0x0            0x0210C580           {A@1,$2} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     add (1|M0)               r54.1<2>:ud   r17.0<0;1,0>:ud   r37.0<0;1,0>:ud  {Compacted}
// send: load eight of the sub-block's 32 values of x (uniform).
(W)     send.ugm (1|M0)          r56      r54     null:0  0x0            0x0210C580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// Decode: each nibble byte (values t and t + 16 of the sub-block) indexes pairs; the gate and up sums take
// value t times x[t] and value t + 16 times x[t + 16], byte by byte in order; scale_j = d * (6-bit scale - 32).
        shl (8|M0)               r45.0<1>:d    r26.0<1;1,0>:d    2:w               {Compacted,$14.dst}
        shl (8|M0)               r46.0<1>:d    r30.0<1;1,0>:d    2:w               {Compacted,$15.dst}
        and (8|M0)               r45.0<1>:d    r45.0<1;1,0>:d    1020:w               {Compacted,I@2}
        and (8|M0)               r46.0<1>:d    r46.0<1;1,0>:d    1020:w               {Compacted,I@2}
// send: SLM gather pairs[] of nibble byte 0 of the gate or the up row (a pair per byte: one each).
        send.slm (8|M0)          r49      r45     null:0  0x0            0x02100500           {A@2,$4} // wr:1+0, rd:1; load.slm.d32.a32
// send: SLM gather pairs[] of nibble byte 0 of the gate or the up row (a pair per byte: one each).
        send.slm (8|M0)          r50      r46     null:0  0x0            0x02100500           {A@1,$5} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               r51.0<1>:ud   r26.0<1;1,0>:ud   6:w              
        shr (8|M0)               r52.0<1>:ud   r30.0<1;1,0>:ud   6:w              
        and (8|M0)               r51.0<1>:d    r51.0<1;1,0>:d    1020:w               {Compacted,I@2}
        and (8|M0)               r52.0<1>:d    r52.0<1;1,0>:d    1020:w               {Compacted,I@2}
// send: SLM gather pairs[] of nibble byte 1 of the gate or the up row (a pair per byte: one each).
        send.slm (8|M0)          r57      r51     null:0  0x0            0x02100500           {A@2,$6} // wr:1+0, rd:1; load.slm.d32.a32
// send: SLM gather pairs[] of nibble byte 1 of the gate or the up row (a pair per byte: one each).
        send.slm (8|M0)          r58      r52     null:0  0x0            0x02100500           {A@1,$7} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               r59.0<1>:ud   r26.0<1;1,0>:ud   14:w              
        shr (8|M0)               r60.0<1>:ud   r30.0<1;1,0>:ud   14:w              
        and (8|M0)               r59.0<1>:d    r59.0<1;1,0>:d    1020:w               {Compacted,I@2}
        and (8|M0)               r60.0<1>:d    r60.0<1;1,0>:d    1020:w               {Compacted,I@2}
        mov (8|M0)               r61.0<1>:uw   r49.0<2;1,0>:uw                  {$4.dst}
        mov (8|M0)               r62.0<1>:uw   r50.0<2;1,0>:uw                  {$5.dst}
// send: SLM gather pairs[] of nibble byte 2 of the gate or the up row (a pair per byte: one each).
        send.slm (8|M0)          r68      r59     null:0  0x0            0x02100500           {A@4,$8} // wr:1+0, rd:1; load.slm.d32.a32
// send: SLM gather pairs[] of nibble byte 2 of the gate or the up row (a pair per byte: one each).
        send.slm (8|M0)          r69      r60     null:0  0x0            0x02100500           {A@3,$9} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               r70.0<1>:ud   r26.0<1;1,0>:ud   22:w              
        shr (8|M0)               r71.0<1>:ud   r30.0<1;1,0>:ud   22:w              
        mov (8|M0)               r64.0<1>:uw   r49.1<2;1,0>:uw                 
        mov (8|M0)               r67.0<1>:uw   r50.1<2;1,0>:uw                 
        mov (8|M0)               acc0.0<1>:f   r61.0<1;1,0>:hf                  {I@6}
        mov (8|M0)               acc1.0<1>:f   r62.0<1;1,0>:hf                  {I@5}
        and (8|M0)               r70.0<1>:d    r70.0<1;1,0>:d    1020:w               {Compacted,I@4}
        and (8|M0)               r71.0<1>:d    r71.0<1;1,0>:d    1020:w               {Compacted,I@4}
        mov (8|M0)               r83.0<1>:uw   r57.0<2;1,0>:uw                  {$6.dst}
        mov (8|M0)               r91.0<1>:uw   r58.0<2;1,0>:uw                  {$7.dst}
        mov (8|M0)               r82.0<1>:f    r64.0<1;1,0>:hf                  {I@6}
        mov (8|M0)               r90.0<1>:f    r67.0<1;1,0>:hf                  {I@5}
        mad (8|M0)               acc0.0<1>:f   r92.5<0;0>:f      acc0.0<1;0>:f     r40.0<0>:f       {Compacted,$0.dst}
        mad (8|M0)               acc1.0<1>:f   r92.5<0;0>:f      acc1.0<1;0>:f     r40.0<0>:f       {Compacted}
        sync.nop                             null                             {Compacted,I@4}
// send: SLM gather pairs[] of nibble byte 3 of the gate or the up row (a pair per byte: one each).
        send.slm (8|M0)          r16      r70     null:0  0x0            0x02100500           {$10} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,I@3}
// send: SLM gather pairs[] of nibble byte 3 of the gate or the up row (a pair per byte: one each).
        send.slm (8|M0)          r17      r71     null:0  0x0            0x02100500           {$11} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r18.0<1>:d    r27.0<1;1,0>:d    2:w               {Compacted}
        shl (8|M0)               r19.0<1>:d    r31.0<1;1,0>:d    2:w               {Compacted}
        mov (8|M0)               r7.0<1>:uw    r57.1<2;1,0>:uw                 
        mov (8|M0)               r15.0<1>:uw   r58.1<2;1,0>:uw                 
        mov (8|M0)               acc2.0<1>:f   r83.0<1;1,0>:hf                  {I@6}
        mov (8|M0)               acc3.0<1>:f   r91.0<1;1,0>:hf                  {I@5}
        sync.nop                             null                             {Compacted,$1.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r82.0<1;0>:f      r44.0<0>:f       {Compacted,F@6}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r90.0<1;0>:f      r44.0<0>:f       {Compacted,F@6}
        and (8|M0)               r18.0<1>:d    r18.0<1;1,0>:d    1020:w               {Compacted,I@4}
        and (8|M0)               r19.0<1>:d    r19.0<1;1,0>:d    1020:w               {Compacted,I@4}
        mov (8|M0)               r35.0<1>:uw   r68.0<2;1,0>:uw                  {$8.dst}
        mov (8|M0)               r43.0<1>:uw   r69.0<2;1,0>:uw                  {$9.dst}
        mov (8|M0)               r34.0<1>:f    r7.0<1;1,0>:hf                   {I@6}
        mov (8|M0)               r42.0<1>:f    r15.0<1;1,0>:hf                  {I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r40.1<0>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc3.0<1;0>:f     r40.1<0>:f      
        sync.nop                             null                             {Compacted,I@4}
// send: SLM gather pairs[] of nibble byte 4 of the gate or the up row (a pair per byte: one each).
        send.slm (8|M0)          r60      r18     null:0  0x0            0x02100500           {$14} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,I@3}
// send: SLM gather pairs[] of nibble byte 4 of the gate or the up row (a pair per byte: one each).
        send.slm (8|M0)          r61      r19     null:0  0x0            0x02100500           {$15} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               r62.0<1>:ud   r27.0<1;1,0>:ud   6:w              
        shr (8|M0)               r63.0<1>:ud   r31.0<1;1,0>:ud   6:w              
        mov (8|M0)               r51.0<1>:uw   r68.1<2;1,0>:uw                 
        mov (8|M0)               r59.0<1>:uw   r69.1<2;1,0>:uw                 
        mov (8|M0)               acc2.0<1>:f   r35.0<1;1,0>:hf                  {I@6}
        mov (8|M0)               acc3.0<1>:f   r43.0<1;1,0>:hf                  {I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r34.0<1;0>:f      r44.1<0>:f       {Compacted,F@6}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r42.0<1;0>:f      r44.1<0>:f       {Compacted,F@6}
        and (8|M0)               r62.0<1>:d    r62.0<1;1,0>:d    1020:w               {Compacted,I@4}
        and (8|M0)               r63.0<1>:d    r63.0<1;1,0>:d    1020:w               {Compacted,I@4}
        sync.nop                             null                             {Compacted,$11.src}
        mov (8|M0)               r71.0<1>:uw   r16.0<2;1,0>:uw                  {$10.dst}
        mov (8|M0)               r83.0<1>:uw   r17.0<2;1,0>:uw                  {$11.dst}
        mov (8|M0)               r70.0<1>:f    r51.0<1;1,0>:hf                  {I@6}
        mov (8|M0)               r82.0<1>:f    r59.0<1;1,0>:hf                  {I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r40.2<0>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc3.0<1;0>:f     r40.2<0>:f      
        sync.nop                             null                             {Compacted,I@4}
// send: SLM gather pairs[] of nibble byte 5 of the gate or the up row (a pair per byte: one each).
        send.slm (8|M0)          r8       r62     null:0  0x0            0x02100500           {$0} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,I@3}
// send: SLM gather pairs[] of nibble byte 5 of the gate or the up row (a pair per byte: one each).
        send.slm (8|M0)          r9       r63     null:0  0x0            0x02100500           {$1} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               r10.0<1>:ud   r27.0<1;1,0>:ud   14:w              
        shr (8|M0)               r11.0<1>:ud   r31.0<1;1,0>:ud   14:w              
        mov (8|M0)               r91.0<1>:uw   r16.1<2;1,0>:uw                 
        mov (8|M0)               r7.0<1>:uw    r17.1<2;1,0>:uw                 
        mov (8|M0)               acc2.0<1>:f   r71.0<1;1,0>:hf                  {I@6}
        mov (8|M0)               acc3.0<1>:f   r83.0<1;1,0>:hf                  {I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r70.0<1;0>:f      r44.2<0>:f       {Compacted,F@6}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r82.0<1;0>:f      r44.2<0>:f       {Compacted,F@6}
        and (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    1020:w               {Compacted,I@4}
        and (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    1020:w               {Compacted,I@4}
        sync.nop                             null                             {Compacted,$15.src}
        mov (8|M0)               r19.0<1>:uw   r60.0<2;1,0>:uw                  {$14.dst}
        mov (8|M0)               r35.0<1>:uw   r61.0<2;1,0>:uw                  {$15.dst}
        mov (8|M0)               r18.0<1>:f    r91.0<1;1,0>:hf                  {I@6}
        mov (8|M0)               r34.0<1>:f    r7.0<1;1,0>:hf                   {I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r40.3<0>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc3.0<1;0>:f     r40.3<0>:f      
        sync.nop                             null                             {Compacted,I@4}
// send: SLM gather pairs[] of nibble byte 6 of the gate or the up row (a pair per byte: one each).
        send.slm (8|M0)          r57      r10     null:0  0x0            0x02100500           {$4} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,I@3}
// send: SLM gather pairs[] of nibble byte 6 of the gate or the up row (a pair per byte: one each).
        send.slm (8|M0)          r58      r11     null:0  0x0            0x02100500           {$5} // wr:1+0, rd:1; load.slm.d32.a32
        mov (8|M0)               r47.0<1>:uw   r60.1<2;1,0>:uw                 
        shr (8|M0)               r59.0<1>:ud   r27.0<1;1,0>:ud   22:w              
        shr (8|M0)               r60.0<1>:ud   r31.0<1;1,0>:ud   22:w              
        mov (8|M0)               r55.0<1>:uw   r61.1<2;1,0>:uw                 
        mov (8|M0)               acc2.0<1>:f   r19.0<1;1,0>:hf                  {I@6}
        mov (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:hf                  {I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r18.0<1;0>:f      r44.3<0>:f       {Compacted,F@6}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r34.0<1;0>:f      r44.3<0>:f       {Compacted,F@6}
        and (8|M0)               r59.0<1>:d    r59.0<1;1,0>:d    1020:w               {Compacted,I@3}
        and (8|M0)               r60.0<1>:d    r60.0<1;1,0>:d    1020:w               {Compacted,I@3}
        mov (8|M0)               r67.0<1>:uw   r8.0<2;1,0>:uw                   {$0.dst}
        mov (8|M0)               r75.0<1>:uw   r9.0<2;1,0>:uw                   {$1.dst}
        mov (8|M0)               r66.0<1>:f    r47.0<1;1,0>:hf                 
        mov (8|M0)               r74.0<1>:f    r55.0<1;1,0>:hf                  {I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r40.4<0>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc3.0<1;0>:f     r40.4<0>:f      
        sync.nop                             null                             {Compacted,I@4}
// send: SLM gather pairs[] of nibble byte 7 of the gate or the up row (a pair per byte: one each).
        send.slm (8|M0)          r2       r59     null:0  0x0            0x02100500           {$6} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,I@3}
// send: SLM gather pairs[] of nibble byte 7 of the gate or the up row (a pair per byte: one each).
        send.slm (8|M0)          r3       r60     null:0  0x0            0x02100500           {$7} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r7.0<1>:d     r32.0<1;1,0>:d    2:w               {Compacted}
        shl (8|M0)               r6.0<1>:d     r28.0<1;1,0>:d    2:w               {Compacted}
        mov (8|M0)               r83.0<1>:uw   r8.1<2;1,0>:uw                  
        mov (8|M0)               r91.0<1>:uw   r9.1<2;1,0>:uw                  
        mov (8|M0)               acc2.0<1>:f   r67.0<1;1,0>:hf                  {I@6}
        mov (8|M0)               acc3.0<1>:f   r75.0<1;1,0>:hf                  {I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r66.0<1;0>:f      r44.4<0>:f       {Compacted,F@6}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r74.0<1;0>:f      r44.4<0>:f       {Compacted,F@6}
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     1020:w               {Compacted,I@4}
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     1020:w               {Compacted,I@4}
        mov (8|M0)               r19.0<1>:uw   r57.0<2;1,0>:uw                  {$4.dst}
        mov (8|M0)               r35.0<1>:uw   r58.0<2;1,0>:uw                  {$5.dst}
        mov (8|M0)               r18.0<1>:f    r83.0<1;1,0>:hf                  {I@6}
        mov (8|M0)               r34.0<1>:f    r91.0<1;1,0>:hf                  {I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r40.5<0>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc3.0<1;0>:f     r40.5<0>:f      
        mov (8|M0)               r47.0<1>:uw   r57.1<2;1,0>:uw                 
// send: SLM gather pairs[] of nibble byte 8 of the gate or the up row (a pair per byte: one each).
        send.slm (8|M0)          r57      r6      null:0  0x0            0x02100500           {A@1,$8} // wr:1+0, rd:1; load.slm.d32.a32
        mov (8|M0)               r55.0<1>:uw   r58.1<2;1,0>:uw                 
// send: SLM gather pairs[] of nibble byte 8 of the gate or the up row (a pair per byte: one each).
        send.slm (8|M0)          r58      r7      null:0  0x0            0x02100500           {A@1,$9} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               r59.0<1>:ud   r28.0<1;1,0>:ud   6:w               {$6.src}
        shr (8|M0)               r60.0<1>:ud   r32.0<1;1,0>:ud   6:w               {$7.src}
        mov (8|M0)               acc2.0<1>:f   r19.0<1;1,0>:hf                 
        mov (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:hf                 
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r18.0<1;0>:f      r44.5<0>:f       {Compacted,F@6}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r34.0<1;0>:f      r44.5<0>:f       {Compacted,F@6}
        and (8|M0)               r59.0<1>:d    r59.0<1;1,0>:d    1020:w               {Compacted,I@2}
        and (8|M0)               r60.0<1>:d    r60.0<1;1,0>:d    1020:w               {Compacted,I@2}
        mov (8|M0)               r67.0<1>:uw   r2.0<2;1,0>:uw                   {$6.dst}
        mov (8|M0)               r75.0<1>:uw   r3.0<2;1,0>:uw                   {$7.dst}
        mov (8|M0)               r66.0<1>:f    r47.0<1;1,0>:hf                 
        mov (8|M0)               r74.0<1>:f    r55.0<1;1,0>:hf                 
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r40.6<0>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc3.0<1;0>:f     r40.6<0>:f      
        mov (8|M0)               r83.0<1>:uw   r2.1<2;1,0>:uw                  
// send: SLM gather pairs[] of nibble byte 9 of the gate or the up row (a pair per byte: one each).
        send.slm (8|M0)          r2       r59     null:0  0x0            0x02100500           {A@1,$10} // wr:1+0, rd:1; load.slm.d32.a32
        mov (8|M0)               r91.0<1>:uw   r3.1<2;1,0>:uw                  
// send: SLM gather pairs[] of nibble byte 9 of the gate or the up row (a pair per byte: one each).
        send.slm (8|M0)          r3       r60     null:0  0x0            0x02100500           {A@1,$11} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               r6.0<1>:ud    r28.0<1;1,0>:ud   14:w               {$8.src}
        shr (8|M0)               r7.0<1>:ud    r32.0<1;1,0>:ud   14:w               {$9.src}
        mov (8|M0)               acc2.0<1>:f   r67.0<1;1,0>:hf                 
        mov (8|M0)               acc3.0<1>:f   r75.0<1;1,0>:hf                 
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r66.0<1;0>:f      r44.6<0>:f       {Compacted,F@6}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r74.0<1;0>:f      r44.6<0>:f       {Compacted,F@6}
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     1020:w               {Compacted,I@2}
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     1020:w               {Compacted,I@2}
        mov (8|M0)               r19.0<1>:uw   r57.0<2;1,0>:uw                  {$8.dst}
        mov (8|M0)               r35.0<1>:uw   r58.0<2;1,0>:uw                  {$9.dst}
        mov (8|M0)               r18.0<1>:f    r83.0<1;1,0>:hf                 
        mov (8|M0)               r34.0<1>:f    r91.0<1;1,0>:hf                 
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r40.7<0>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc3.0<1;0>:f     r40.7<0>:f      
        sync.nop                             null                             {Compacted,I@4}
// send: SLM gather pairs[] of nibble byte 10 of the gate or the up row (a pair per byte: one each).
        send.slm (8|M0)          r52      r6      null:0  0x0            0x02100500           {$14} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,I@3}
        sync.nop                             null                             {Compacted,$3.src}
// send: SLM gather pairs[] of nibble byte 10 of the gate or the up row (a pair per byte: one each).
        send.slm (8|M0)          r54      r7      null:0  0x0            0x02100500           {$15} // wr:1+0, rd:1; load.slm.d32.a32
        mov (8|M0)               r43.0<1>:uw   r57.1<2;1,0>:uw                 
        shr (8|M0)               r55.0<1>:ud   r28.0<1;1,0>:ud   22:w              
        shr (8|M0)               r57.0<1>:ud   r32.0<1;1,0>:ud   22:w              
        mov (8|M0)               r51.0<1>:uw   r58.1<2;1,0>:uw                 
        mov (8|M0)               acc2.0<1>:f   r19.0<1;1,0>:hf                  {I@6}
        mov (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:hf                  {I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r18.0<1;0>:f      r44.7<0>:f       {Compacted,F@6}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r34.0<1;0>:f      r44.7<0>:f       {Compacted,F@6}
        and (8|M0)               r55.0<1>:d    r55.0<1;1,0>:d    1020:w               {Compacted,I@3}
        and (8|M0)               r57.0<1>:d    r57.0<1;1,0>:d    1020:w               {Compacted,I@3}
        mov (8|M0)               r63.0<1>:uw   r2.0<2;1,0>:uw                   {$10.dst}
        mov (8|M0)               r71.0<1>:uw   r3.0<2;1,0>:uw                   {$11.dst}
        mov (8|M0)               r62.0<1>:f    r43.0<1;1,0>:hf                 
        mov (8|M0)               r70.0<1>:f    r51.0<1;1,0>:hf                  {I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r53.0<0>:f       {$2.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc3.0<1;0>:f     r53.0<0>:f      
        mov (8|M0)               r79.0<1>:uw   r2.1<2;1,0>:uw                  
// send: SLM gather pairs[] of nibble byte 11 of the gate or the up row (a pair per byte: one each).
        send.slm (8|M0)          r2       r55     null:0  0x0            0x02100500           {A@1,$0} // wr:1+0, rd:1; load.slm.d32.a32
        mov (8|M0)               r91.0<1>:uw   r3.1<2;1,0>:uw                  
// send: SLM gather pairs[] of nibble byte 11 of the gate or the up row (a pair per byte: one each).
        send.slm (8|M0)          r3       r57     null:0  0x0            0x02100500           {A@1,$1} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r6.0<1>:d     r29.0<1;1,0>:d    2:w               {Compacted,$14.src}
        shl (8|M0)               r7.0<1>:d     r33.0<1;1,0>:d    2:w               {Compacted,$15.src}
        mov (8|M0)               acc2.0<1>:f   r63.0<1;1,0>:hf                 
        mov (8|M0)               acc3.0<1>:f   r71.0<1;1,0>:hf                 
        sync.nop                             null                             {Compacted,$3.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r62.0<1;0>:f      r56.0<0>:f       {Compacted,F@6}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r70.0<1;0>:f      r56.0<0>:f       {Compacted,F@6}
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     1020:w               {Compacted,I@2}
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     1020:w               {Compacted,I@2}
        mov (8|M0)               r15.0<1>:uw   r52.0<2;1,0>:uw                  {$14.dst}
        mov (8|M0)               r23.0<1>:uw   r54.0<2;1,0>:uw                  {$15.dst}
        mov (8|M0)               r14.0<1>:f    r79.0<1;1,0>:hf                 
        mov (8|M0)               r22.0<1>:f    r91.0<1;1,0>:hf                 
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r53.1<0>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc3.0<1;0>:f     r53.1<0>:f      
        sync.nop                             null                             {Compacted,I@4}
// send: SLM gather pairs[] of nibble byte 12 of the gate or the up row (a pair per byte: one each).
        send.slm (8|M0)          r44      r6      null:0  0x0            0x02100500           {$2} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,I@3}
// send: SLM gather pairs[] of nibble byte 12 of the gate or the up row (a pair per byte: one each).
        send.slm (8|M0)          r45      r7      null:0  0x0            0x02100500           {$3} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               r47.0<1>:ud   r33.0<1;1,0>:ud   6:w              
        shr (8|M0)               r46.0<1>:ud   r29.0<1;1,0>:ud   6:w              
        mov (8|M0)               r35.0<1>:uw   r52.1<2;1,0>:uw                 
        mov (8|M0)               r43.0<1>:uw   r54.1<2;1,0>:uw                 
        mov (8|M0)               acc2.0<1>:f   r15.0<1;1,0>:hf                  {I@6}
        mov (8|M0)               acc3.0<1>:f   r23.0<1;1,0>:hf                  {I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r56.1<0>:f       {Compacted,F@6}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r22.0<1;0>:f      r56.1<0>:f       {Compacted,F@6}
        and (8|M0)               r47.0<1>:d    r47.0<1;1,0>:d    1020:w               {Compacted,I@4}
        and (8|M0)               r46.0<1>:d    r46.0<1;1,0>:d    1020:w               {Compacted,I@4}
        mov (8|M0)               r55.0<1>:uw   r2.0<2;1,0>:uw                   {$0.dst}
        mov (8|M0)               r63.0<1>:uw   r3.0<2;1,0>:uw                   {$1.dst}
        mov (8|M0)               r54.0<1>:f    r35.0<1;1,0>:hf                  {A@5}
        mov (8|M0)               r62.0<1>:f    r43.0<1;1,0>:hf                 
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r53.2<0>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc3.0<1;0>:f     r53.2<0>:f      
        sync.nop                             null                             {Compacted,I@4}
// send: SLM gather pairs[] of nibble byte 13 of the gate or the up row (a pair per byte: one each).
        send.slm (8|M0)          r81      r47     null:0  0x0            0x02100500           {$4} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,I@3}
// send: SLM gather pairs[] of nibble byte 13 of the gate or the up row (a pair per byte: one each).
        send.slm (8|M0)          r80      r46     null:0  0x0            0x02100500           {$5} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               r83.0<1>:ud   r33.0<1;1,0>:ud   14:w              
        shr (8|M0)               r82.0<1>:ud   r29.0<1;1,0>:ud   14:w              
        mov (8|M0)               r71.0<1>:uw   r2.1<2;1,0>:uw                  
        mov (8|M0)               r79.0<1>:uw   r3.1<2;1,0>:uw                  
        mov (8|M0)               acc2.0<1>:f   r55.0<1;1,0>:hf                  {I@6}
        mov (8|M0)               acc3.0<1>:f   r63.0<1;1,0>:hf                  {I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r54.0<1;0>:f      r56.2<0>:f       {Compacted,F@6}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r62.0<1;0>:f      r56.2<0>:f       {Compacted,F@6}
        and (8|M0)               r83.0<1>:d    r83.0<1;1,0>:d    1020:w               {Compacted,I@4}
        and (8|M0)               r82.0<1>:d    r82.0<1;1,0>:d    1020:w               {Compacted,I@4}
        mov (8|M0)               r87.0<1>:uw   r44.0<2;1,0>:uw                  {$2.dst}
        mov (8|M0)               r91.0<1>:uw   r45.0<2;1,0>:uw                  {$3.dst}
        mov (8|M0)               r86.0<1>:f    r71.0<1;1,0>:hf                  {I@6}
        mov (8|M0)               r90.0<1>:f    r79.0<1;1,0>:hf                  {I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r53.3<0>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc3.0<1;0>:f     r53.3<0>:f      
        sync.nop                             null                             {Compacted,I@4}
// send: SLM gather pairs[] of nibble byte 14 of the gate or the up row (a pair per byte: one each).
        send.slm (8|M0)          r17      r83     null:0  0x0            0x02100500           {$6} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,I@3}
// send: SLM gather pairs[] of nibble byte 14 of the gate or the up row (a pair per byte: one each).
        send.slm (8|M0)          r16      r82     null:0  0x0            0x02100500           {$7} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               r19.0<1>:ud   r33.0<1;1,0>:ud   22:w              
        shr (8|M0)               r18.0<1>:ud   r29.0<1;1,0>:ud   22:w              
        mov (8|M0)               r7.0<1>:uw    r44.1<2;1,0>:uw                 
        mov (8|M0)               r15.0<1>:uw   r45.1<2;1,0>:uw                 
        mov (8|M0)               acc2.0<1>:f   r87.0<1;1,0>:hf                  {I@6}
        mov (8|M0)               acc3.0<1>:f   r91.0<1;1,0>:hf                  {I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r86.0<1;0>:f      r56.3<0>:f       {Compacted,F@6}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r90.0<1;0>:f      r56.3<0>:f       {Compacted,F@6}
        and (8|M0)               r19.0<1>:d    r19.0<1;1,0>:d    1020:w               {Compacted,I@4}
        and (8|M0)               r18.0<1>:d    r18.0<1;1,0>:d    1020:w               {Compacted,I@4}
(W)     shl (1|M0)               r40.0<1>:d    r92.6<0;1,0>:d    1:w               {Compacted}
        mov (8|M0)               r39.0<1>:uw   r81.0<2;1,0>:uw                  {$4.dst}
        mov (8|M0)               r31.0<1>:uw   r80.0<2;1,0>:uw                  {$5.dst}
        mov (8|M0)               r30.0<1>:f    r7.0<1;1,0>:hf                   {I@7}
        mov (8|M0)               r38.0<1>:f    r15.0<1;1,0>:hf                  {I@6}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r53.4<0>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc3.0<1;0>:f     r53.4<0>:f      
// send: SLM gather pairs[] of nibble byte 15 of the gate or the up row (a pair per byte: one each).
        send.slm (8|M0)          r63      r19     null:0  0x0            0x02100500           {A@5,$8} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,I@4}
// send: SLM gather pairs[] of nibble byte 15 of the gate or the up row (a pair per byte: one each).
        send.slm (8|M0)          r62      r18     null:0  0x0            0x02100500           {$9} // wr:1+0, rd:1; load.slm.d32.a32
        mov (8|M0)               r59.0<1>:uw   r81.1<2;1,0>:uw                 
        mov (8|M0)               r47.0<1>:uw   r80.1<2;1,0>:uw                 
        shr (8|M0)               r60.0<1>:ud   r95.0<1;1,0>:ud   r40.0<0;1,0>:d   {I@5}
        shr (8|M0)               r61.0<1>:ud   r98.0<1;1,0>:ud   r40.0<0;1,0>:d  
        mov (8|M0)               acc2.0<1>:f   r39.0<1;1,0>:hf                  {I@6}
        mov (8|M0)               acc3.0<1>:f   r31.0<1;1,0>:hf                  {I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r30.0<1;0>:f      r56.4<0>:f       {Compacted,F@6}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r56.4<0>:f       {Compacted,F@6}
        mov (8|M0)               r79.0<1>:uw   r17.0<2;1,0>:uw                  {$6.dst}
        mov (8|M0)               r71.0<1>:uw   r16.0<2;1,0>:uw                  {$7.dst}
        mov (8|M0)               r78.0<1>:f    r59.0<1;1,0>:hf                  {I@6}
(W)     shl (1|M0)               r80.0<1>:d    r92.6<0;1,0>:d    2:w               {Compacted}
        mov (8|M0)               r70.0<1>:f    r47.0<1;1,0>:hf                  {I@6}
        shl (8|M0)               r60.0<1>:d    r60.0<1;1,0>:d    4:w               {Compacted,I@5}
        shl (8|M0)               r61.0<1>:d    r61.0<1;1,0>:d    4:w               {Compacted,I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc3.0<1;0>:f     r53.5<0>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc2.0<1;0>:f     r53.5<0>:f      
        mov (8|M0)               r91.0<1>:uw   r16.1<2;1,0>:uw                 
        mov (8|M0)               r7.0<1>:uw    r17.1<2;1,0>:uw                 
        mov (8|M0)               r6.0<1>:f     r79.0<1;1,0>:hf                  {I@7}
        mov (8|M0)               r90.0<1>:f    r71.0<1;1,0>:hf                  {I@6}
        sync.nop                             null                             {Compacted,$12.dst}
        shr (8|M0)               r10.0<1>:ud   r96.0<1;1,0>:ud   r80.0<0;1,0>:d   {I@5}
        shr (8|M0)               r11.0<1>:ud   r99.0<1;1,0>:ud   r80.0<0;1,0>:d   {$13.dst}
        and (8|M0)               r60.0<1>:d    r60.0<1;1,0>:d    48:w               {Compacted,I@6}
        and (8|M0)               r61.0<1>:d    r61.0<1;1,0>:d    48:w               {Compacted,I@6}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r70.0<1;0>:f      r56.5<0>:f       {Compacted,F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r78.0<1;0>:f      r56.5<0>:f       {Compacted}
        sync.nop                             null                             {Compacted,$9.dst}
        mov (8|M0)               r19.0<1>:uw   r62.0<2;1,0>:uw                  {$8.src}
        mov (8|M0)               r31.0<1>:uw   r63.0<2;1,0>:uw                  {$8.dst}
        mov (8|M0)               r18.0<1>:f    r91.0<1;1,0>:hf                  {I@7}
        mov (8|M0)               r30.0<1>:f    r7.0<1;1,0>:hf                   {I@7}
        bfn.0xF8 (8|M0)          r60.0<1>:ud   r10.0<1;0>:ud     r92.4<0;0>:ud     r60.0<1>:ud      {I@4} // s0&s1|s2
        bfn.0xF8 (8|M0)          r61.0<1>:ud   r11.0<1;0>:ud     r92.4<0;0>:ud     r61.0<1>:ud      {I@4} // s0&s1|s2
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r90.0<1;0>:f      r53.6<0>:f       {Compacted,F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r6.0<1;0>:f       r53.6<0>:f       {Compacted}
        mov (8|M0)               r39.0<1>:uw   r62.1<2;1,0>:uw                 
        mov (8|M0)               r47.0<1>:uw   r63.1<2;1,0>:uw                 
        mov (8|M0)               r38.0<1>:f    r19.0<1;1,0>:hf                  {I@6}
        mov (8|M0)               r46.0<1>:f    r31.0<1;1,0>:hf                  {I@5}
        add (8|M0)               r60.0<1>:d    r60.0<1;1,0>:d    -32:w               {Compacted,I@4}
        add (8|M0)               r61.0<1>:d    r61.0<1;1,0>:d    -32:w               {Compacted,I@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r18.0<1;0>:f      r56.6<0>:f       {Compacted,F@6}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r30.0<1;0>:f      r56.6<0>:f       {Compacted,F@6}
        mov (8|M0)               acc2.0<1>:f   r39.0<1;1,0>:hf                  {I@4}
        mov (8|M0)               acc3.0<1>:f   r47.0<1;1,0>:hf                  {I@3}
        mov (8|M0)               r63.0<1>:f    r60.0<1;1,0>:d                   {Compacted,I@2}
        mov (8|M0)               r66.0<1>:f    r61.0<1;1,0>:d                   {Compacted,I@1}
// gate sum += sub-block dot * gate scale_j; up sum likewise.
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r38.0<1;0>:f      r53.7<0>:f       {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r46.0<1;0>:f      r53.7<0>:f       {Compacted,F@7}
        mul (8|M0)               r63.0<1>:f    r94.0<1;1,0>:f    r63.0<1;1,0>:f   {Compacted,F@4}
        mul (8|M0)               r66.0<1>:f    r97.0<1;1,0>:f    r66.0<1;1,0>:f   {Compacted,F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r56.7<0>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc3.0<1;0>:f     r56.7<0>:f      
        mad (8|M0)               r100.0<1>:f   r100.0<1;0>:f     acc0.0<1;0>:f     r63.0<1>:f       {Compacted,F@4}
        mad (8|M0)               r93.0<1>:f    r93.0<1;0>:f      acc1.0<1;0>:f     r66.0<1>:f       {Compacted,F@4}
// Next sub-block.
(~f1.1) goto (8|M0)                          L7488                  L7488                
L7456:
(W)     add (1|M0)               r92.6<1>:d    r92.6<0;1,0>:d    1:w              
(W)     jmpi                                 L2512                                
L7488:
        join (8|M0)                          L7680                                
L7504:
// Next block: advance both group blocks by 1088 bytes.
(W)     add (1|M0)               r89.4<1>:d    r89.4<0;1,0>:d    1:w              
(W)     addc (1|M0)              r103.0<1>:ud  r101.5<0;1,0>:ud  0x440:ud              {AccWrEn,A@1}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r89.4<0;1,0>:ud   r73.3<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r104.0<1>:ud  r101.4<0;1,0>:ud  0x440:ud              {AccWrEn}
(W)     add (1|M0)               r73.4<1>:ud   r2.0<0;1,0>:ud    r73.4<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r73.5<1>:ud   r3.0<0;1,0>:ud    r73.5<0;1,0>:ud  {I@1}
(~f0.0) goto (8|M0)                          L7680                  L7680                
L7632:
(W)     mov (1|M0)               r101.4<1>:d   r104.0<0;1,0>:d                 
(W)     mov (1|M0)               r101.5<1>:d   r103.0<0;1,0>:d                 
(W)     jmpi                                 L1904                                
L7680:
        join (8|M0)                          L8000                                
L7696:
// act[slot * n + first + lane] = g * rcp(1 + exp2(-g * log2 e)) * u.
(W)     mul (1|M0)               acc0.0<1>:ud  r73.2<0;1,0>:ud   r5.6<0;1,0>:uw  
(W)     mach (1|M0)              r8.0<1>:ud    r73.2<0;1,0>:ud   r5.3<0;1,0>:ud   {AccWrEn}
        mul (8|M0)               r2.0<1>:f     r100.0<1;1,0>:f   -1.442695e+00:f              
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,A@1}
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {$10}
(W)     addc (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r73.1<0;1,0>:ud  {AccWrEn,I@1}
        mov (8|M0)               r12.0<1>:d    r92.0<1;1,0>:uw                 
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$10.dst}
        addc (8|M0)              r13.0<1>:ud   r9.0<0;1,0>:ud    r12.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     add (1|M0)               r11.0<1>:ud   r10.0<0;1,0>:ud   r8.0<0;1,0>:ud   {Compacted,I@2}
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {$11}
        shl (8|M0)               r15.0<1>:d    r13.0<1;1,0>:d    2:w               {Compacted,I@2}
        add (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud  r11.0<0;1,0>:ud  {I@2}
        shr (8|M0)               r13.0<1>:ud   r13.0<1;1,0>:ud   30:w              
        addc (8|M0)              r16.0<1>:ud   r15.0<1;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@3}
        mul (8|M0)               acc2.0<1>:f   r100.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,$11.dst}
        mov (8|M0)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        or (8|M0)                r14.0<1>:d    r14.0<1;1,0>:d    r13.0<1;1,0>:d   {Compacted,I@2}
        mul (8|M0)               r6.0<1>:f     acc2.0<1;1,0>:f   r93.0<1;1,0>:f   {Compacted}
        add3 (8|M0)              r18.1<2>:ud   r17.0<1;0>:ud     r14.0<1;0>:ud     r5.1<0>:ud       {I@1}
        mov (8|M0)               r18.0<2>:d    r16.0<1;1,0>:d                  
// send: store act[slot][first + lane].
        send.ugm (8|M0)          null     r18     r6:1    0x0            0x04000584           {A@1,$12} // wr:2+1, rd:0; store.ugm.d32.a64
L8000:
        join (8|M0)                          L8016                                
L8016:
(W)     mov (8|M0)               r127.0<1>:f   r65.0<1;1,0>:f                   {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L8040:
(W)     mov (16|M0)              null<1>:ud    0x146A1284:ud                             
(W)     mov (16|M0)              null<1>:ud    0xA8212CF4:ud                             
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
