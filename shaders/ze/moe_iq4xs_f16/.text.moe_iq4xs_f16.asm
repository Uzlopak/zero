// moe_iq4xs_f16(words, weights, counts, order, starts, y, k, n, capacity): a batch's IQ4_XS expert products on the
// matrix engine, grouped by expert. Group (x, y, e): token tiles 4x .. 4x + 3 of expert e's list (8 tokens each),
// rows 128y .. + 127 (subgroup s of 8: rows 128y + 16s .. + 15 as two row tiles of 8, lane = row). The weights are
// interleaved in groups of eight rows (see the baseline). Per 32 values of k it decodes both row tiles' B operands
// once (two FP16 codebook values per SLM gather of pairs[byte]), then for each live token tile block-reads its A
// operands (lo, hi) and runs two dpas.8x8 per row tile; the product is scaled by d * (scale - 32) in FP32.
// The compiler keeps part of the state in scratch (the hword scratch block reads and writes).
// Registers: r4/r5 arguments (r5.4 k, r5.6 n); r54 = the dpas product; r102/r94 and r86/r78 = the B operands
// (lo, hi) of row tiles 0 and 1; r118/r122 = a tile's A lo, r110/r114 = its A hi. Baseline ../moe_iq4xs_f16.cl.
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
(W)     mov (8|M0)               r2.0<1>:ud    r0.0<1;1,0>:ud                   {$0.dst}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     and (1|M0)               r5.7<1>:ud    r2.5<0;1,0>:ud    0xFFFFFC00:ud              {I@1}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (1|M0)               r83.0<1>:d    r2.7<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r126.3<1>:d   r2.1<0;1,0>:d     5:w              
(W)     shl (1|M0)               r126.0<1>:d   r83.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r83.1<1>:ud   r83.0<0;1,0>:ud   30:w              
        sync.nop                             null                             {Compacted,$1.dst}
(W)     addc (1|M0)              r3.0<1>:ud    r126.0<0;1,0>:ud  r4.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r126.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r127.0<2>:f   r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r127.1<2>:ud  r126.0<0;0>:ud    r83.1<0;0>:ud     r4.5<0>:ud       {I@1}
// send: load counts[e], the length of expert e's list.
(W)     send.ugm (1|M0)          r65      r127    null:0  0x0            0x02108580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mov (8|M0)               r64.0<1>:f    r65.0<1;1,0>:f                   {Compacted,$3.dst}
// send: spill to scratch.
(W)     send.dc0 (8|M0)          null     r2      r65:1   0x0            0x020F000B           {$4} // wr:1h+1, rd:0; hword scratch block write x1
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r126.3<0;1,0>:ud  r64.0<0;1,0>:ud  {F@1}
// A group past its expert's list leaves (uniform across the work-group).
(~f0.0) goto (8|M0)                          L24120                  L24120                
L496:
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0x100:uw             
// Work-items 0..255 of the table: pairs[i] = (codebook[i & 15], codebook[i >> 4]) as two FP16 halves.
(~f1.1) goto (8|M0)                          L1552                  L1552                
L528:
        and (8|M0)               r116.0<1>:w   r1.0<1;1,0>:w     15:w              
(W)     mov (1|M0)               r104.4<1>:f   5.310016e-16:f                              
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r116.0<1;1,0>:uw  0xC:uw              {I@1}
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r116.0<1;1,0>:uw  0x8:uw             
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r116.0<1;1,0>:uw  0x4:uw             
        shr (8|M0)               r104.0<1>:uw  r1.0<1;1,0>:uw    1:w              
(W)     mov (1|M0)               r126.0<1>:hf  0x18:hf                             
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0xC0:uw             
(f0.0)  sel (8|M0)               r125.0<1>:d   r104.4<0;1,0>:d   1901675829:d               {F@2}
(f1.0)  mov (8|M0)               r125.0<1>:f   0xF6EADDCF:f                               {I@1}
(f0.1)  mov (8|M0)               r125.0<1>:f   0xBFAD9881:f                              
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r1.0<1;1,0>:uw    0x80:uw              {F@2}
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0x40:uw              {F@1}
        shl (8|M0)               r85.0<1>:w    r1.0<1;1,0>:w     3:w              
        bfn.0x78 (8|M0)          r10.0<1>:uw   r104.0<1;0>:uw    r126.0<0;0>:w     24:w               // (~s0|~s1)^~s2
(f1.1)  sel (8|M0)               r124.0<1>:d   r104.4<0;1,0>:d   1901675829:d              
        bfn.0x78 (8|M0)          r12.0<1>:uw   r85.0<1;0>:uw     r126.0<0;0>:w     24:w               {I@3} // (~s0|~s1)^~s2
(f1.0)  mov (8|M0)               r124.0<1>:f   0xF6EADDCF:f                               {I@2}
        mov (8|M0)               r100.0<1>:d   r10.0<1;1,0>:uw                 
(f0.1)  mov (8|M0)               r124.0<1>:f   0xBFAD9881:f                              
        shl (8|M0)               r125.0<1>:d   r125.0<1;1,0>:d   r12.0<1;1,0>:uw  {I@2}
        shl (8|M0)               r124.0<1>:d   r124.0<1;1,0>:d   r100.0<1;1,0>:d  {Compacted,A@1}
        asr (8|M0)               r125.0<1>:d   r125.0<1;1,0>:d   24:w               {Compacted,I@2}
        asr (8|M0)               r124.0<1>:d   r124.0<1;1,0>:d   24:w               {Compacted,I@2}
        mov (8|M0)               r11.0<1>:f    r125.0<1;1,0>:d                  {Compacted,I@2}
        mov (8|M0)               r9.0<1>:f     r124.0<1;1,0>:d                  {Compacted,I@1}
        shl (8|M0)               r23.0<1>:w    r1.0<1;1,0>:w     2:w              
        mov (8|M0)               r81.0<1>:hf   r11.0<1;1,0>:f                   {F@2}
        mov (8|M0)               r127.0<2>:hf  r9.0<1;1,0>:f                    {F@2}
        mov (8|M0)               r8.0<1>:ud    r23.0<1;1,0>:uw                  {I@1}
        mov (8|M0)               r43.1<2>:uw   r127.0<2;1,0>:uw                 {F@1}
        mov (8|M0)               r43.0<2>:uw   r81.0<1;1,0>:uw                 
        mov (8|M0)               r6.8<1>:hf    r81.8<1;1,0>:hf                 
// send: store a pairs[] entry to SLM.
        send.slm (8|M0)          null     r8      r43:1   0x0            0x02000504           {A@1,$5} // wr:1+1, rd:0; store.slm.d32.a32
(~f1.1) goto (8|M0)                          L1552                  L1552                
L1048:
(W)     mov (1|M0)               r126.0<1>:f   5.310016e-16:f                              
        mov (8|M0)               r124.0<1>:d   r23.0<1;1,0>:uw                 
(f1.0)  sel (8|M0)               r127.0<1>:d   r126.0<0;1,0>:d   1901675829:d               {F@1}
(f0.1)  mov (8|M0)               r127.0<1>:f   0xF6EADDCF:f                               {I@1}
        add (8|M0)               r6.0<1>:d     r124.0<1;1,0>:d   256:w               {Compacted}
        shl (8|M0)               r127.0<1>:d   r127.0<1;1,0>:d   r100.0<1;1,0>:d  {Compacted,F@1}
        mov (8|M0)               r3.8<1>:hf    r81.8<1;1,0>:hf                 
        asr (8|M0)               r127.0<1>:d   r127.0<1;1,0>:d   24:w               {Compacted,I@1}
        mov (8|M0)               r7.0<1>:f     r127.0<1;1,0>:d                  {Compacted,I@1}
        mov (8|M0)               r127.0<2>:hf  r7.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r42.1<2>:uw   r127.0<2;1,0>:uw                 {F@1}
        mov (8|M0)               r42.0<2>:uw   r81.0<1;1,0>:uw                 
// send: store a pairs[] entry to SLM.
        send.slm (8|M0)          null     r6      r42:1   0x0            0x02000504           {A@1,$6} // wr:1+1, rd:0; store.slm.d32.a32
(~f1.0) goto (8|M0)                          L1552                  L1552                
L1240:
(W)     mov (1|M0)               r126.0<1>:f   5.310016e-16:f                              
        or (8|M0)                r3.0<1>:d     r124.0<1;1,0>:d   512:w               {Compacted}
(f0.1)  sel (8|M0)               acc0.0<1>:d   r126.0<0;1,0>:d   1901675829:d               {F@1}
        shl (8|M0)               r12.0<1>:d    acc0.0<1;1,0>:d   r100.0<1;1,0>:d 
        shr (8|M0)               r12.0<1>:ud   r12.0<1;1,0>:ud   24:w               {I@1}
        mov (8|M0)               r127.0<2>:hf  r12.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r120.1<2>:uw  r127.0<2;1,0>:uw                 {F@1}
        mov (8|M0)               r120.0<2>:uw  r81.0<1;1,0>:uw                 
        mov (8|M0)               r127.8<1>:hf  r81.8<1;1,0>:hf                  {I@2}
        sync.nop                             null                             {Compacted,I@1}
// send: store a pairs[] entry to SLM.
        send.slm (8|M0)          null     r3      r120:1  0x0            0x02000504           {$7} // wr:1+1, rd:0; store.slm.d32.a32
(~f0.1) goto (8|M0)                          L1552                  L1552                
L1416:
(W)     mov (1|M0)               r126.0<1>:f   0x71594535:f                              
        or (8|M0)                r118.0<1>:d   r124.0<1;1,0>:d   768:w               {Compacted}
        shl (8|M0)               r99.0<1>:d    r126.0<0;1,0>:d   r100.0<1;1,0>:d  {Compacted,F@1}
        mov (8|M0)               r110.0<2>:uw  r81.0<1;1,0>:uw                 
        shr (8|M0)               r99.0<1>:ud   r99.0<1;1,0>:ud   24:w               {I@2}
        sync.nop                             null                             {Compacted,$7.src}
        mov (8|M0)               r3.0<2>:hf    r99.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r81.8<1>:uw   r3.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r110.1<2>:uw  r81.8<1;1,0>:uw                  {I@1}
// send: store a pairs[] entry to SLM.
        send.slm (8|M0)          null     r118    r110:1  0x0            0x02000504           {A@1,$8} // wr:1+1, rd:0; store.slm.d32.a32
L1552:
        join (8|M0)                          L24120                                
L1568:
// SLM fence and work-group barrier: the table is complete.
(W)     send.slm (1|M0)          r113     r2      null:0  0x0            0x0210001F           {$9} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r80.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r80.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r113.0<1;1,0>:ud                 {$9.dst}
// send: signal the work-group barrier; sync.bar waits for it.
(W)     send.gtwy (1|M0)         null     r80     null:0  0x0            0x02000004           {A@2,$10} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     shl (1|M0)               r127.0<1>:d   r83.0<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r126.0<1>:ud  r83.0<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r106.0<1>:ud  r127.0<0;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,I@2}
// Base of the group's token tiles (starts[e]), the live tile count, and the group block of row tile 0.
// send: reload spilled state from scratch.
(W)     send.dc0 (16|M0)         r45      r2      null:0  0x0            0x021C000B           {$11} // wr:1h+0, rd:1; hword scratch block read x1
(W)     mov (1|M0)               r105.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r83.0<0;1,0>:ud   r5.12<0;1,0>:uw 
(W)     add3 (1|M0)              r126.1<2>:ud  r105.0<0;0>:ud    r126.0<0;0>:ud    r5.1<0>:ud       {I@2}
(W)     mov (1|M0)               r126.0<2>:f   r106.0<0;1,0>:f                  {Compacted,I@1}
(W)     mach (1|M0)              r117.0<1>:ud  r83.0<0;1,0>:ud   r5.6<0;1,0>:ud   {AccWrEn}
        sync.nop                             null                             {Compacted,F@1}
// send: load starts[e], the first tile of the list.
(W)     send.ugm (1|M0)          r105     r126    null:0  0x0            0x02108580           {$12} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mov (1|M0)               r116.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     shr (1|M0)               r126.0<1>:ud  r5.4<0;1,0>:ud    1:w               {$12.src}
(W)     addc (1|M0)              r127.0<1>:ud  r116.0<0;1,0>:ud  r126.3<0;1,0>:ud {AccWrEn,I@2}
(W)     mov (1|M0)               r43.0<1>:f    r4.0<0;1,0>:f                    {Compacted,$5.src}
(W)     mov (1|M0)               r67.0<1>:f    r127.0<0;1,0>:f                  {Compacted,I@1}
(W)     mov (1|M0)               r127.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted,F@1}
(W)     shr (1|M0)               r4.0<1>:ud    r5.4<0;1,0>:ud    8:w              
(W)     shl (1|M0)               r70.0<1>:d    r2.6<0;1,0>:d     7:w               {Compacted}
(W)     shl (1|M0)               r71.0<1>:d    r2.8<0;1,0>:ub    4:w              
(W)     shr (1|M0)               r127.1<1>:ud  r5.4<0;1,0>:ud    5:w              
(W)     mov (1|M0)               r73.0<1>:d    r4.6<0;1,0>:d                   
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r127.1<0;1,0>:d   0:w               {I@2}
(W)     mov (1|M0)               r66.0<1>:d    r4.7<0;1,0>:d                   
(W)     mov (1|M0)               r44.0<1>:d    r4.1<0;1,0>:d                   
(W)     add (1|M0)               r68.0<1>:ud   r127.0<0;1,0>:ud  r117.0<0;1,0>:ud {Compacted}
// send: spill to scratch.
(W)     send.dc0 (16|M0)         null     r2      r43:2   0x0            0x020F100C           {A@2,$13} // wr:1h+2, rd:0; hword scratch block write x2
(W)     add3 (1|M0)              r72.0<1>:d    r45.0<0;0>:d      -r126.3<0;0>:d    7:w               {$11.dst}
(W)     add (1|M0)               r126.4<1>:d   r45.0<0;1,0>:d    -r126.3<0;1,0>:d
// send: spill to scratch.
(W)     send.dc0 (16|M0)         null     r2      r70:4   0x0            0x020F2000           {A@2,$14} // wr:1h+4, rd:0; hword scratch block write x4
(W)     addc (1|M0)              r36.0<1>:ud   r105.0<0;1,0>:ud  r126.3<0;1,0>:ud {AccWrEn,$12.dst}
(W)     mov (1|M0)               r38.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r36.0<0;1,0>:ud   r126.0<0;1,0>:uw {I@2}
(W)     mach (1|M0)              r91.0<1>:ud   r36.0<0;1,0>:ud   r126.0<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0)               r90.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r126.0<0;1,0>:ud  r38.0<0;1,0>:uw  {I@4}
(W)     mach (1|M0)              r126.0<1>:d   r126.0<0;1,0>:ud  r38.0<0;1,0>:d  
(W)     mul (1|M0)               acc0.0<1>:ud  r4.0<0;1,0>:ud    0x440:uw             
(W)     mach (1|M0)              r23.0<1>:ud   r4.0<0;1,0>:ud    0x440:ud              {AccWrEn}
(W)     mov (1|M0)               r69.0<1>:f    r90.0<0;1,0>:f                   {Compacted,I@5}
(W)     mov (1|M0)               r22.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r83.0<0;1,0>:ud   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r60.0<1>:ud   r83.0<0;1,0>:ud   r5.5<0;1,0>:ud   {AccWrEn}
(W)     mov (16|M0)              r82.0<1>:f    r70.0<1;1,0>:f                   {Compacted,I@1}
(W)     mov (1|M0)               r59.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r4.0<1>:d     r82.0<0;1,0>:d    r83.0<0;1,0>:d   {Compacted,F@1}
(W)     mov (1|M0)               r126.6<1>:ud  r22.0<0;1,0>:ud                 
(W)     addc (1|M0)              r4.0<1>:ud    r59.0<0;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r126.7<1>:d   r23.0<0;1,0>:d                  
(W)     mov (1|M0)               r102.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     shr (1|M0)               r101.0<1>:ud  r4.0<0;1,0>:ud    3:w               {I@3}
(W)     add (1|M0)               r35.0<1>:ud   r102.0<0;1,0>:ud  r60.0<0;1,0>:ud  {Compacted,I@2}
(W)     add (1|M0)               r105.0<1>:d   r91.0<0;1,0>:d    r126.0<0;1,0>:d  {Compacted}
(W)     shl (1|M0)               r101.2<1>:d   r35.0<0;1,0>:d    29:w               {Compacted,I@2}
(W)     shr (1|M0)               r101.1<1>:ud  r35.0<0;1,0>:ud   3:w              
(W)     or (1|M0)                r102.0<1>:d   r101.0<0;1,0>:d   r101.2<0;1,0>:d  {Compacted,I@2}
// send: spill to scratch.
(W)     send.dc0 (16|M0)         null     r2      r66:4   0x0            0x020F2004           {$15} // wr:1h+4, rd:0; hword scratch block write x4
(W)     mul (1|M0)               acc0.0<1>:ud  r102.0<0;1,0>:ud  r126.12<0;1,0>:uw {I@1}
(W)     mach (1|M0)              r62.0<1>:ud   r102.0<0;1,0>:ud  r126.6<0;1,0>:ud {AccWrEn}
// send: spill to scratch.
(W)     send.dc0 (8|M0)          null     r2      r105:1  0x0            0x020F0008           {$0} // wr:1h+1, rd:0; hword scratch block write x1
(W)     mov (1|M0)               r61.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r102.0<0;1,0>:ud  r126.14<0;1,0>:uw
(W)     mach (1|M0)              r7.0<1>:d     r102.0<0;1,0>:ud  r126.7<0;1,0>:d 
(W)     mul (1|M0)               acc0.0<1>:d   r126.6<0;1,0>:ud  r101.2<0;1,0>:uw
(W)     add (1|M0)               r103.0<1>:d   r62.0<0;1,0>:d    r7.0<0;1,0>:d    {Compacted,I@2}
(W)     mach (1|M0)              r7.0<1>:d     r126.6<0;1,0>:ud  r101.1<0;1,0>:d 
(W)     addc (1|M0)              r102.0<1>:ud  r61.0<0;1,0>:ud   r4.2<0;1,0>:ud   {AccWrEn}
(W)     add (1|M0)               r104.0<1>:d   r103.0<0;1,0>:d   r7.0<0;1,0>:d    {Compacted,I@2}
(W)     mov (1|M0)               r100.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
// send: spill to scratch.
(W)     send.dc0 (8|M0)          null     r2      r102:1  0x0            0x020F0009           {A@3,$1} // wr:1h+1, rd:0; hword scratch block write x1
(W)     add3 (1|M0)              r59.0<1>:ud   r100.0<0;0>:ud    r104.0<0;0>:ud    r4.3<0>:ud       {I@1}
// send: spill to scratch.
(W)     send.dc0 (8|M0)          null     r2      r59:1   0x0            0x020F000E           {A@1,$2} // wr:1h+1, rd:0; hword scratch block write x1
// Zero the sums of the four token tiles and two row tiles.
(~f0.0) goto (8|M0)                          L3400                  L3400                
L2616:
        mov (8|M0)               r46.0<1>:ud   0x0:ud                             
        mov (8|M0)               r47.0<1>:ud   0x0:ud                             
        mov (8|M0)               r48.0<1>:ud   0x0:ud                             
        mov (8|M0)               r49.0<1>:ud   0x0:ud                             
        mov (8|M0)               r50.0<1>:ud   0x0:ud                             
        mov (8|M0)               r51.0<1>:ud   0x0:ud                             
        mov (8|M0)               r52.0<1>:ud   0x0:ud                             
        mov (8|M0)               r53.0<1>:ud   0x0:ud                             
        mov (8|M0)               r38.0<1>:ud   0x0:ud                             
        mov (8|M0)               r39.0<1>:ud   0x0:ud                             
        mov (8|M0)               r40.0<1>:ud   0x0:ud                             
        mov (8|M0)               r41.0<1>:ud   0x0:ud                             
        mov (8|M0)               r42.0<1>:ud   0x0:ud                              {$6.src}
        mov (8|M0)               r43.0<1>:ud   0x0:ud                              {$13.src}
        mov (8|M0)               r44.0<1>:ud   0x0:ud                             
        mov (8|M0)               r45.0<1>:ud   0x0:ud                             
        mov (8|M0)               r30.0<1>:ud   0x0:ud                             
        mov (8|M0)               r31.0<1>:ud   0x0:ud                             
        mov (8|M0)               r32.0<1>:ud   0x0:ud                             
        mov (8|M0)               r33.0<1>:ud   0x0:ud                             
        mov (8|M0)               r34.0<1>:ud   0x0:ud                             
        mov (8|M0)               r35.0<1>:ud   0x0:ud                             
        mov (8|M0)               r36.0<1>:ud   0x0:ud                             
        mov (8|M0)               r37.0<1>:ud   0x0:ud                             
        mov (8|M0)               r22.0<1>:ud   0x0:ud                             
        mov (8|M0)               r23.0<1>:ud   0x0:ud                             
        mov (8|M0)               r24.0<1>:ud   0x0:ud                             
        mov (8|M0)               r25.0<1>:ud   0x0:ud                             
        mov (8|M0)               r26.0<1>:ud   0x0:ud                             
        mov (8|M0)               r27.0<1>:ud   0x0:ud                             
        mov (8|M0)               r28.0<1>:ud   0x0:ud                             
        mov (8|M0)               r29.0<1>:ud   0x0:ud                             
        mov (8|M0)               r14.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r15.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r16.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r17.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r18.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r19.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r20.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r21.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r6.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r7.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r8.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r9.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r10.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r11.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r12.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r13.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r62.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r63.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r64.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r65.0<1>:f    0.0:f                               {Compacted,$4.src}
        mov (8|M0)               r66.0<1>:f    0.0:f                               {Compacted,$15.src}
        mov (8|M0)               r67.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r68.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r69.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r70.0<1>:f    0.0:f                               {Compacted,$14.src}
        mov (8|M0)               r71.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r72.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r73.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r74.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r75.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r76.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r77.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L3400                  L10216                
L3400:
        join (8|M0)                          L10216                                
L3416:
// send: reload spilled state from scratch.
(W)     send.dc0 (16|M0)         r101     r2      null:0  0x0            0x021C0002           {$3} // wr:1h+0, rd:1; hword scratch block read x1
// send: reload spilled state from scratch.
(W)     send.dc0 (16|M0)         r58      r2      null:0  0x0            0x021C000B           {$5} // wr:1h+0, rd:1; hword scratch block read x1
(W)     mul (1|M0)               acc0.0<1>:ud  r5.4<0;1,0>:ud    0x30:uw             
(W)     mach (1|M0)              r107.0<1>:ud  r5.4<0;1,0>:ud    0x30:ud              {AccWrEn}
(W)     shl (1|M0)               r127.7<1>:d   r5.4<0;1,0>:d     4:w              
(W)     mov (1|M0)               r106.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     shr (1|M0)               r127.6<1>:ud  r5.4<0;1,0>:ud    28:w              
(W)     shl (1|M0)               r127.5<1>:d   r5.4<0;1,0>:d     5:w              
(W)     shr (1|M0)               r127.4<1>:ud  r5.4<0;1,0>:ud    27:w              
(W)     mov (1|M0)               r126.0<1>:d   252645135:d                              
(W)     mov (1|M0)               r126.5<1>:d   15:w                              
        sync.nop                             null                             {Compacted,$14.src}
        mov (8|M0)               r70.0<1>:ud   0x0:ud                              {F@7}
        mov (8|M0)               r71.0<1>:ud   0x0:ud                              {F@7}
        mov (8|M0)               r72.0<1>:ud   0x0:ud                              {F@6}
        mov (8|M0)               r73.0<1>:ud   0x0:ud                              {F@5}
        mov (8|M0)               r74.0<1>:ud   0x0:ud                              {F@4}
        mov (8|M0)               r75.0<1>:ud   0x0:ud                              {F@3}
        mov (8|M0)               r76.0<1>:ud   0x0:ud                              {F@2}
        mov (8|M0)               r77.0<1>:ud   0x0:ud                              {F@1}
        mov (8|M0)               r62.0<1>:ud   0x0:ud                             
        mov (8|M0)               r63.0<1>:ud   0x0:ud                             
        mov (8|M0)               r64.0<1>:ud   0x0:ud                             
        mov (8|M0)               r65.0<1>:ud   0x0:ud                              {$4.src}
        mov (8|M0)               r66.0<1>:ud   0x0:ud                              {$15.src}
        mov (8|M0)               r67.0<1>:ud   0x0:ud                             
        mov (8|M0)               r68.0<1>:ud   0x0:ud                             
        mov (8|M0)               r69.0<1>:ud   0x0:ud                             
        mov (8|M0)               r6.0<1>:ud    0x0:ud                              {$6.src}
        mov (8|M0)               r7.0<1>:ud    0x0:ud                             
        mov (8|M0)               r8.0<1>:ud    0x0:ud                             
        mov (8|M0)               r9.0<1>:ud    0x0:ud                             
        mov (8|M0)               r10.0<1>:ud   0x0:ud                             
        mov (8|M0)               r11.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r12.0<1>:f    0.0:f                               {Compacted}
(W)     shr (1|M0)               r127.0<1>:ud  r101.0<0;1,0>:ud  3:w               {$3.dst}
        mov (8|M0)               r13.0<1>:f    0.0:f                               {Compacted}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r127.0<0;1,0>:d   0:w               {I@1}
(W)     add3 (1|M0)              r127.0<1>:d   r58.0<0;0>:d      -r126.3<0;0>:d    7:w               {$5.dst}
        mov (8|M0)               r14.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r15.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r100.0<1>:uw  f0.0<0;1,0>:uw                   {Compacted}
        mov (8|M0)               r16.0<1>:f    0.0:f                               {Compacted}
        sync.nop                             null                             {Compacted,I@1}
// send: spill to scratch.
(W)     send.dc0 (8|M0)          null     r2      r100:1  0x0            0x020F000A           {$9} // wr:1h+1, rd:0; hword scratch block write x1
        mov (8|M0)               r17.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r18.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r19.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r20.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r21.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r22.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r23.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r24.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r25.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r26.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r27.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r28.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r29.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r30.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r31.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r32.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r33.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r34.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r35.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r36.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r37.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r46.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r47.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r48.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r49.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r50.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r51.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r52.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r53.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r38.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r39.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r40.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r41.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r42.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r43.0<1>:f    0.0:f                               {Compacted,$13.src}
        mov (8|M0)               r44.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r45.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r126.2<1>:d   0:w                              
(W)     mov (1|M0)               r127.2<1>:d   r107.0<0;1,0>:d                 
(W)     mov (1|M0)               r127.3<1>:ud  r106.0<0;1,0>:ud                
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r127.0<0;1,0>:ud  0xF:uw             
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r127.0<0;1,0>:ud  0x17:uw             
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r127.0<0;1,0>:ud  0x1F:uw             
// Loop over k in steps of 32 values (sub-block j = step % 8 of block step / 8).
L4448:
(W)     shr (1|M0)               r99.0<1>:ud   r126.2<0;1,0>:ud  3:w               {I@6}
// send: reload spilled state from scratch.
(W)     send.dc0 (16|M0)         r57      r2      null:0  0x0            0x021C000E           {$4} // wr:1h+0, rd:1; hword scratch block read x1
(W)     mul (1|M0)               r86.0<1>:d    r99.0<0;1,0>:d    1088:w               {Compacted,I@1}
// send: reload spilled state from scratch.
(W)     send.dc0 (16|M0)         r99      r2      null:0  0x0            0x021C0009           {A@1,$10} // wr:1h+0, rd:1; hword scratch block read x1
        sync.nop                             null                             {Compacted,$6.dst}
(W)     and (1|M0)               r3.4<1>:d     r126.2<0;1,0>:d   7:w               {$7.src}
(W)     shl (1|M0)               r3.5<1>:d     r3.4<0;1,0>:d     7:w               {I@1}
(W)     addc (1|M0)              r99.0<1>:ud   r99.0<0;1,0>:ud   r86.0<0;1,0>:ud  {AccWrEn,$10.dst}
(W)     mov (1|M0)               r87.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$7.src}
(W)     mov (1|M0)               r98.0<2>:f    r99.0<0;1,0>:f                   {Compacted,I@2}
        sync.nop                             null                             {Compacted,$4.dst}
(W)     add (1|M0)               r98.2<1>:ud   r87.0<0;1,0>:ud   r57.0<0;1,0>:ud  {Compacted,I@1}
(W)     mov (1|M0)               r98.1<2>:d    r98.2<0;1,0>:d                   {I@1}
// send: load the eight rows' d[8] of row tile 0 (uniform; lane l's half is element l).
(W)     send.ugm (1|M0)          r4       r98     null:0  0x0            0x0210B580           {A@1,$12} // wr:1+0, rd:1; load.ugm.d32x4t.a64
(W)     addc (1|M0)              r98.0<1>:ud   r99.0<0;1,0>:ud   0x10:ud              {AccWrEn,$12.src}
(W)     mov (1|M0)               r97.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r101.0<1>:ud  r99.0<0;1,0>:ud   0x20:ud              {AccWrEn}
(W)     mov (1|M0)               r99.2<2>:d    r98.0<0;1,0>:d                   {I@3}
(W)     mov (1|M0)               r95.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r103.0<1>:ud  r99.0<0;1,0>:ud   0x40:ud              {AccWrEn}
(W)     add (1|M0)               r99.3<2>:ud   r97.0<0;1,0>:ud   r98.2<0;1,0>:ud  {I@5}
(W)     mov (1|M0)               r93.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$0.src}
(W)     addc (1|M0)              r105.0<1>:ud  r103.0<0;1,0>:ud  r3.5<0;1,0>:ud   {AccWrEn,I@3}
(W)     add (1|M0)               r106.0<1>:ud  r93.0<0;1,0>:ud   r98.2<0;1,0>:ud  {Compacted,I@2}
(W)     mov (1|M0)               r92.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r108.0<1>:ud  r99.0<0;1,0>:ud   r126.6<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0)               r100.0<2>:f   r101.0<0;1,0>:f                  {Compacted,$9.src}
(W)     mov (1|M0)               r90.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r109.0<1>:ud  r108.0<0;1,0>:ud  0x10:ud              {AccWrEn,I@2}
(W)     add3 (1|M0)              r107.0<1>:ud  r90.0<0;0>:ud     r98.2<0;0>:ud     r126.7<0>:ud     {I@2}
(W)     mov (1|M0)               r88.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r112.0<1>:ud  r108.0<0;1,0>:ud  0x20:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,$1.src}
(W)     mov (1|M0)               r102.1<2>:d   r107.0<0;1,0>:d                  {I@3}
(W)     mov (1|M0)               r86.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r111.0<1>:ud  r108.0<0;1,0>:ud  0x40:ud              {AccWrEn}
(W)     add (1|M0)               r104.1<2>:ud  r88.0<0;1,0>:ud   r107.0<0;1,0>:ud {Compacted,I@5}
(W)     mov (1|M0)               r84.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r105.1<2>:ud  r86.0<0;1,0>:ud   r107.0<0;1,0>:ud {Compacted,I@4}
        sync.nop                             null                             {Compacted,$8.src}
(W)     add (1|M0)               r110.0<1>:ud  r84.0<0;1,0>:ud   r107.0<0;1,0>:ud {Compacted,I@2}
(W)     addc (1|M0)              r107.0<1>:ud  r111.0<0;1,0>:ud  r3.5<0;1,0>:ud   {AccWrEn}
(W)     add (1|M0)               r100.1<2>:ud  r95.0<0;1,0>:ud   r98.2<0;1,0>:ud 
(W)     mov (1|M0)               r83.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r101.1<2>:ud  r92.0<0;1,0>:ud   r106.0<0;1,0>:ud {Compacted}
(W)     mov (1|M0)               r101.0<2>:f   r105.0<0;1,0>:f                  {Compacted}
(W)     mov (1|M0)               r102.0<2>:f   r108.0<0;1,0>:f                  {Compacted}
(W)     mov (1|M0)               r104.0<2>:f   r109.0<0;1,0>:f                  {Compacted}
(W)     mov (1|M0)               r103.0<2>:f   r107.0<0;1,0>:f                  {Compacted,I@4}
(W)     add (1|M0)               r103.1<2>:ud  r83.0<0;1,0>:ud   r110.0<0;1,0>:ud {Compacted,I@2}
(W)     mov (1|M0)               r105.0<2>:f   r112.0<0;1,0>:f                  {Compacted}
(W)     mov (2|M0)               r96.0<1>:ud   r99.2<1;1,0>:ud                  {$3.src}
        sync.nop                             null                             {Compacted,$5.src}
(W)     mov (2|M0)               r94.0<1>:f    r100.0<1;1,0>:f                  {Compacted,F@6}
(W)     mov (2|M0)               r91.0<1>:f    r101.0<1;1,0>:f                  {Compacted,A@3}
(W)     mov (2|M0)               r89.0<1>:f    r102.0<1;1,0>:f                  {Compacted,F@6}
(W)     mov (2|M0)               r87.0<1>:f    r104.0<1;1,0>:f                  {Compacted,F@6}
(W)     mov (2|M0)               r82.0<1>:f    r103.0<1;1,0>:f                  {Compacted,A@2}
        sync.nop                             null                             {Compacted,$11.src}
(W)     mov (2|M0)               r85.0<1>:f    r105.0<1;1,0>:f                  {Compacted,F@6}
        sync.nop                             null                             {Compacted,I@1}
        sync.nop                             null                             {Compacted,$10.src}
// send: load the eight rows' high scale bits of a row tile (uniform).
(W)     send.ugm (1|M0)          r80      r96     null:0  0x0            0x0210B580           {$3} // wr:1+0, rd:1; load.ugm.d32x4t.a64
// send: load the eight rows' low scale nibbles of a row tile (uniform; lane l's word is element l).
(W)     send.ugm (1|M0)          r81      r94     null:0  0x0            0x0210C580           {A@6,$5} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// send: load nibble words 4j..4j+3 of the eight rows of a row tile (128 bytes, uniform).
(W)     send.ugm (1|M0)          r54      r91     null:0  0x0            0x0240E580           {A@5,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a64
// send: load d[8] or the high scale bits of a row tile (uniform).
(W)     send.ugm (1|M0)          r3       r89     null:0  0x0            0x0210B580           {A@4,$6} // wr:1+0, rd:1; load.ugm.d32x4t.a64
// send: load d[8] or the high scale bits of a row tile (uniform).
(W)     send.ugm (1|M0)          r78      r87     null:0  0x0            0x0210B580           {A@3,$7} // wr:1+0, rd:1; load.ugm.d32x4t.a64
        sync.nop                             null                             {Compacted,$2.src}
// send: load nibble words 4j..4j+3 of the eight rows of the other row tile.
(W)     send.ugm (1|M0)          r58      r82     null:0  0x0            0x0240E580           {A@2,$8} // wr:1+0, rd:4; load.ugm.d32x32t.a64
// send: load the low scale nibbles of the other row tile.
(W)     send.ugm (1|M0)          r79      r85     null:0  0x0            0x0210C580           {A@1,$11} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// send: reload spilled state from scratch.
(W)     send.dc0 (16|M0)         r98      r2      null:0  0x0            0x021C000A           {$9} // wr:1h+0, rd:1; hword scratch block read x1
(W)     mov (1|M0)               f1.1<1>:uw    r98.0<0;1,0>:uw                  {$9.dst}
// Decode the B operands: per nibble byte, pairs[] gives two FP16 weights; lo = values 0..15, hi = 16..31.
(f1.1)  goto (8|M0)                          L10152                  L10152                
L5304:
(W)     shl (1|M0)               r3.5<1>:d     r3.4<0;1,0>:d     2:w               {$6.dst}
        mov (8|M0)               r80.0<1>:d    r80.0<1;1,0>:uw                  {$3.dst}
(W)     shl (1|M0)               r3.4<1>:d     r3.4<0;1,0>:d     1:w              
        sync.nop                             null                             {Compacted,$5.dst}
        shr (8|M0)               acc0.0<1>:ud  r81.0<1;1,0>:ud   r3.5<0;1,0>:d    {I@3}
        shr (8|M0)               r80.0<1>:ud   r80.0<1;1,0>:ud   r3.4<0;1,0>:d    {I@2}
        and (8|M0)               r86.0<1>:d    r55.0<1;1,0>:d    252645135:d               {$4.dst}
        shl (8|M0)               r80.0<1>:d    r80.0<1;1,0>:d    4:w               {Compacted,I@2}
        and (8|M0)               r85.0<1>:d    r56.0<1;1,0>:d    252645135:d               {$11.src}
        and (8|M0)               r80.0<1>:d    r80.0<1;1,0>:d    48:w               {Compacted,I@2}
        and (8|M0)               r82.0<1>:d    r54.0<1;1,0>:d    252645135:d               {$8.src}
        bfn.0xF8 (8|M0)          r80.0<1>:ud   acc0.0<1;0>:ud    r126.5<0;0>:ud    r80.0<1>:ud      {I@2} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  r86.0<1;1,0>:ud   4:w              
        shr (8|M0)               acc2.0<1>:ud  r85.0<1;1,0>:ud   4:w              
        add (8|M0)               r80.0<1>:d    r80.0<1;1,0>:d    -32:w               {Compacted,I@3}
        shr (8|M0)               r82.0<1>:ud   r82.0<1;1,0>:ud   4:w              
        bfn.0xEA (8|M0)          r86.0<1>:ud   acc0.0<1;0>:ud    r55.0<1;0>:ud     r126.0<0>:ud     // s0|s1&s2
        bfn.0xEA (8|M0)          r85.0<1>:ud   acc2.0<1;0>:ud    r56.0<1;0>:ud     r126.0<0>:ud     // s0|s1&s2
        mov (8|M0)               r104.0<1>:f   r80.0<1;1,0>:d                   {Compacted,I@4}
        sync.nop                             null                             {Compacted,$12.dst}
        mov (8|M0)               acc0.0<1>:f   r4.0<1;1,0>:hf                   {I@2}
        shr (8|M0)               r87.0<1>:ud   r55.0<1;1,0>:ud   4:w               {$7.src}
        bfn.0xEA (8|M0)          r82.0<1>:ud   r82.0<1;0>:ud     r54.0<1;0>:ud     r126.0<0>:ud     // s0|s1&s2
        shl (8|M0)               r83.0<1>:d    r86.0<1;1,0>:d    2:w               {Compacted}
        shl (8|M0)               r81.0<1>:d    r85.0<1;1,0>:d    2:w               {Compacted,I@4}
        mul (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r104.0<1;1,0>:f  {Compacted,F@2}
        shr (8|M0)               r86.0<1>:ud   r86.0<1;1,0>:ud   14:w              
        shr (8|M0)               r85.0<1>:ud   r85.0<1;1,0>:ud   14:w              
        shr (8|M0)               r80.0<1>:ud   r54.0<1;1,0>:ud   4:w              
// send: reload spilled state from scratch.
(W)     send.dc0 (16|M0)         r54      r2      null:0  0x0            0x022C1007           {A@1,$9} // wr:1h+0, rd:2; hword scratch block read x2
        shl (8|M0)               r115.0<1>:d   r82.0<1;1,0>:d    2:w               {Compacted}
        and (8|M0)               r86.0<1>:d    r86.0<1;1,0>:d    1020:w               {Compacted}
        and (8|M0)               r85.0<1>:d    r85.0<1;1,0>:d    1020:w               {Compacted}
        and (8|M0)               r113.0<1>:d   r80.0<1;1,0>:d    252645135:d              
        shr (8|M0)               r82.0<1>:ud   r82.0<1;1,0>:ud   14:w              
// send: SLM gather pairs[] of one nibble byte per lane: two FP16 weights of the B operand.
        send.slm (8|M0)          r105     r86     null:0  0x0            0x02100500           {A@4,$13} // wr:1+0, rd:1; load.slm.d32.a32
// send: SLM gather pairs[] of one nibble byte per lane: two FP16 weights of the B operand.
        send.slm (8|M0)          r107     r85     null:0  0x0            0x02100500           {A@3,$14} // wr:1+0, rd:1; load.slm.d32.a32
        and (8|M0)               r84.0<1>:d    r87.0<1;1,0>:d    252645135:d              
        shr (8|M0)               acc0.0<1>:ud  r113.0<1;1,0>:ud  4:w               {A@1}
        and (8|M0)               r82.0<1>:d    r82.0<1;1,0>:d    1020:w               {Compacted,I@3}
        shr (8|M0)               r86.0<1>:ud   r56.0<1;1,0>:ud   4:w               {$13.src}
        shr (8|M0)               r85.0<1>:ud   r57.0<1;1,0>:ud   4:w               {$14.src}
// send: SLM gather pairs[] of one nibble byte per lane: two FP16 weights of the B operand.
        send.slm (8|M0)          r103     r82     null:0  0x0            0x02100500           {A@3,$15} // wr:1+0, rd:1; load.slm.d32.a32
        and (8|M0)               r81.0<1>:d    r81.0<1;1,0>:d    1020:w               {Compacted}
        shr (8|M0)               acc2.0<1>:ud  r84.0<1;1,0>:ud   4:w              
        bfn.0xEA (8|M0)          r90.0<1>:ud   acc0.0<1;0>:ud    r80.0<1;0>:ud     r126.0<0>:ud     // s0|s1&s2
        sync.nop                             null                             {Compacted,$15.src}
        and (8|M0)               r82.0<1>:d    r86.0<1;1,0>:d    252645135:d               {I@5}
        and (8|M0)               r80.0<1>:d    r85.0<1;1,0>:d    252645135:d               {I@5}
// send: SLM gather pairs[] of one nibble byte per lane: two FP16 weights of the B operand.
        send.slm (8|M0)          r106     r81     null:0  0x0            0x02100500           {A@5,$0} // wr:1+0, rd:1; load.slm.d32.a32
        and (8|M0)               r83.0<1>:d    r83.0<1;1,0>:d    1020:w               {Compacted}
        bfn.0xEA (8|M0)          r89.0<1>:ud   acc2.0<1;0>:ud    r87.0<1;0>:ud     r126.0<0>:ud     // s0|s1&s2
        shr (8|M0)               acc0.0<1>:ud  r82.0<1;1,0>:ud   4:w               {I@4}
        shr (8|M0)               acc2.0<1>:ud  r80.0<1;1,0>:ud   4:w               {I@4}
        sync.nop                             null                             {Compacted,$0.src}
        mov (8|M0)               r81.0<1>:d    r78.0<1;1,0>:uw                  {$7.dst}
        and (8|M0)               r84.0<1>:d    r57.0<1;1,0>:d    252645135:d              
// send: SLM gather pairs[] of one nibble byte per lane: two FP16 weights of the B operand.
        send.slm (8|M0)          r104     r83     null:0  0x0            0x02100500           {A@6,$1} // wr:1+0, rd:1; load.slm.d32.a32
        bfn.0xEA (8|M0)          r88.0<1>:ud   acc0.0<1;0>:ud    r86.0<1;0>:ud     r126.0<0>:ud     // s0|s1&s2
        shr (8|M0)               r81.0<1>:ud   r81.0<1;1,0>:ud   r3.4<0;1,0>:d    {I@3}
        shr (8|M0)               acc0.0<1>:ud  r84.0<1;1,0>:ud   4:w               {I@3}
        bfn.0xEA (8|M0)          r83.0<1>:ud   acc2.0<1;0>:ud    r85.0<1;0>:ud     r126.0<0>:ud     {$1.src} // s0|s1&s2
        shr (8|M0)               r82.0<1>:ud   r58.0<1;1,0>:ud   4:w               {$8.dst}
        shr (8|M0)               r119.0<1>:ud  r88.0<1;1,0>:ud   14:w               {I@5}
        shl (8|M0)               r81.0<1>:d    r81.0<1;1,0>:d    4:w               {Compacted,I@5}
        bfn.0xEA (8|M0)          r84.0<1>:ud   acc0.0<1;0>:ud    r57.0<1;0>:ud     r126.0<0>:ud     // s0|s1&s2
        shr (8|M0)               r116.0<1>:ud  r83.0<1;1,0>:ud   14:w               {I@5}
        and (8|M0)               r114.0<1>:d   r82.0<1;1,0>:d    252645135:d               {I@5}
        shr (8|M0)               acc0.0<1>:ud  r79.0<1;1,0>:ud   r3.5<0;1,0>:d    {$11.dst}
        shl (8|M0)               r123.0<1>:d   r89.0<1;1,0>:d    2:w               {Compacted}
        and (8|M0)               r119.0<1>:d   r119.0<1;1,0>:d   1020:w               {Compacted,I@7}
        and (8|M0)               r81.0<1>:d    r81.0<1;1,0>:d    48:w               {Compacted,I@7}
        shl (8|M0)               r118.0<1>:d   r84.0<1;1,0>:d    2:w               {Compacted,I@7}
        and (8|M0)               r116.0<1>:d   r116.0<1;1,0>:d   1020:w               {Compacted,I@7}
        shr (8|M0)               acc2.0<1>:ud  r114.0<1;1,0>:ud  4:w               {I@7}
// send: SLM gather pairs[] of one nibble byte per lane: two FP16 weights of the B operand.
        send.slm (8|M0)          r99      r119    null:0  0x0            0x02100500           {A@5,$2} // wr:1+0, rd:1; load.slm.d32.a32
// send: SLM gather pairs[] of one nibble byte per lane: two FP16 weights of the B operand.
        send.slm (8|M0)          r101     r116    null:0  0x0            0x02100500           {A@2,$10} // wr:1+0, rd:1; load.slm.d32.a32
        and (8|M0)               r115.0<1>:d   r115.0<1;1,0>:d   1020:w               {Compacted}
        and (8|M0)               r123.0<1>:d   r123.0<1;1,0>:d   1020:w               {Compacted}
        bfn.0xF8 (8|M0)          r81.0<1>:ud   acc0.0<1;0>:ud    r126.5<0;0>:ud    r81.0<1>:ud      // s0&s1|s2
        and (8|M0)               r118.0<1>:d   r118.0<1;1,0>:d   1020:w               {Compacted}
        bfn.0xEA (8|M0)          r119.0<1>:ud  acc2.0<1;0>:ud    r82.0<1;0>:ud     r126.0<0>:ud     {$2.src} // s0|s1&s2
        shr (8|M0)               r116.0<1>:ud  r59.0<1;1,0>:ud   4:w               {$10.src}
// send: SLM gather pairs[] of one nibble byte per lane: two FP16 weights of the B operand.
        send.slm (8|M0)          r102     r115    null:0  0x0            0x02100500           {A@6,$12} // wr:1+0, rd:1; load.slm.d32.a32
// send: SLM gather pairs[] of one nibble byte per lane: two FP16 weights of the B operand.
        send.slm (8|M0)          r96      r123    null:0  0x0            0x02100500           {A@5,$3} // wr:1+0, rd:1; load.slm.d32.a32
// send: SLM gather pairs[] of one nibble byte per lane: two FP16 weights of the B operand.
        send.slm (8|M0)          r108     r118    null:0  0x0            0x02100500           {A@3,$5} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r81.0<1>:d    r81.0<1;1,0>:d    -32:w               {Compacted}
        sync.nop                             null                             {Compacted,$12.src}
        shr (8|M0)               r115.0<1>:ud  r119.0<1;1,0>:ud  14:w               {I@3}
        sync.nop                             null                             {Compacted,$3.src}
        and (8|M0)               r123.0<1>:d   r116.0<1;1,0>:d   252645135:d               {I@3}
        shl (8|M0)               r118.0<1>:d   r119.0<1;1,0>:d   2:w               {Compacted,$5.src}
        shr (8|M0)               r121.0<1>:ud  r90.0<1;1,0>:ud   14:w              
        mov (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:hf                  
        shl (8|M0)               r117.0<1>:d   r83.0<1;1,0>:d    2:w               {Compacted}
        mov (8|M0)               r110.0<1>:f   r81.0<1;1,0>:d                   {Compacted,I@6}
        and (8|M0)               r115.0<1>:d   r115.0<1;1,0>:d   1020:w               {Compacted,I@5}
        shr (8|M0)               acc2.0<1>:ud  r123.0<1;1,0>:ud  4:w               {I@5}
        and (8|M0)               r118.0<1>:d   r118.0<1;1,0>:d   1020:w               {Compacted,I@5}
// send: SLM gather pairs[] of one nibble byte per lane: two FP16 weights of the B operand.
        send.slm (8|M0)          r79      r115    null:0  0x0            0x02100500           {A@3,$4} // wr:1+0, rd:1; load.slm.d32.a32
        and (8|M0)               r121.0<1>:d   r121.0<1;1,0>:d   1020:w               {Compacted}
        and (8|M0)               r117.0<1>:d   r117.0<1;1,0>:d   1020:w               {Compacted}
        mul (8|M0)               r3.0<1>:f     acc0.0<1;1,0>:f   r110.0<1;1,0>:f  {Compacted,F@1}
// send: SLM gather pairs[] of one nibble byte per lane: two FP16 weights of the B operand.
        send.slm (8|M0)          r78      r118    null:0  0x0            0x02100500           {A@3,$6} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               r115.0<1>:ud  r60.0<1;1,0>:ud   4:w               {$4.src}
        bfn.0xEA (8|M0)          r118.0<1>:ud  acc2.0<1;0>:ud    r116.0<1;0>:ud    r126.0<0>:ud     {$6.src} // s0|s1&s2
// send: SLM gather pairs[] of one nibble byte per lane: two FP16 weights of the B operand.
        send.slm (8|M0)          r95      r121    null:0  0x0            0x02100500           {A@4,$7} // wr:1+0, rd:1; load.slm.d32.a32
// send: SLM gather pairs[] of one nibble byte per lane: two FP16 weights of the B operand.
        send.slm (8|M0)          r100     r117    null:0  0x0            0x02100500           {A@3,$8} // wr:1+0, rd:1; load.slm.d32.a32
        and (8|M0)               r83.0<1>:d    r58.0<1;1,0>:d    252645135:d              
        shr (8|M0)               r114.0<1>:ud  r118.0<1;1,0>:ud  14:w               {I@2}
        and (8|M0)               r121.0<1>:d   r115.0<1;1,0>:d   252645135:d               {$7.src}
        shl (8|M0)               r117.0<1>:d   r118.0<1;1,0>:d   2:w               {Compacted,$8.src}
        shr (8|M0)               acc0.0<1>:ud  r83.0<1;1,0>:ud   4:w               {A@1}
        and (8|M0)               r114.0<1>:d   r114.0<1;1,0>:d   1020:w               {Compacted,I@4}
        shr (8|M0)               acc2.0<1>:ud  r121.0<1;1,0>:ud  4:w               {I@4}
        and (8|M0)               r117.0<1>:d   r117.0<1;1,0>:d   1020:w               {Compacted,I@4}
// send: SLM gather pairs[] of one nibble byte per lane: two FP16 weights of the B operand.
        send.slm (8|M0)          r81      r114    null:0  0x0            0x02100500           {A@3,$11} // wr:1+0, rd:1; load.slm.d32.a32
// send: SLM gather pairs[] of one nibble byte per lane: two FP16 weights of the B operand.
        send.slm (8|M0)          r80      r117    null:0  0x0            0x02100500           {A@1,$9} // wr:1+0, rd:1; load.slm.d32.a32
        bfn.0xEA (8|M0)          r83.0<1>:ud   acc0.0<1;0>:ud    r58.0<1;0>:ud     r126.0<0>:ud     // s0|s1&s2
        shr (8|M0)               r114.0<1>:ud  r61.0<1;1,0>:ud   4:w               {$11.src}
        bfn.0xEA (8|M0)          r117.0<1>:ud  acc2.0<1;0>:ud    r115.0<1;0>:ud    r126.0<0>:ud     {$9.src} // s0|s1&s2
        shl (8|M0)               r125.0<1>:d   r83.0<1;1,0>:d    2:w               {Compacted,I@3}
        and (8|M0)               r119.0<1>:d   r114.0<1;1,0>:d   252645135:d               {I@3}
        shr (8|M0)               r83.0<1>:ud   r83.0<1;1,0>:ud   14:w              
        shr (8|M0)               r113.0<1>:ud  r117.0<1;1,0>:ud  14:w               {I@4}
        shr (8|M0)               acc0.0<1>:ud  r119.0<1;1,0>:ud  4:w               {I@3}
        and (8|M0)               r83.0<1>:d    r83.0<1;1,0>:d    1020:w               {Compacted,I@3}
        and (8|M0)               r113.0<1>:d   r113.0<1;1,0>:d   1020:w               {Compacted,I@3}
// send: SLM gather pairs[] of one nibble byte per lane: two FP16 weights of the B operand.
        send.slm (8|M0)          r87      r83     null:0  0x0            0x02100500           {A@2,$13} // wr:1+0, rd:1; load.slm.d32.a32
// send: SLM gather pairs[] of one nibble byte per lane: two FP16 weights of the B operand.
        send.slm (8|M0)          r83      r113    null:0  0x0            0x02100500           {A@1,$14} // wr:1+0, rd:1; load.slm.d32.a32
        and (8|M0)               r111.0<1>:d   r60.0<1;1,0>:d    252645135:d              
        bfn.0xEA (8|M0)          r113.0<1>:ud  acc0.0<1;0>:ud    r114.0<1;0>:ud    r126.0<0>:ud     {$14.src} // s0|s1&s2
(W)     shl (1|M0)               r114.0<1>:d   r126.2<0;1,0>:d   7:w               {Compacted}
        shl (8|M0)               r116.0<1>:d   r117.0<1;1,0>:d   2:w               {Compacted}
        shr (8|M0)               r111.0<1>:ud  r111.0<1;1,0>:ud  4:w               {I@4}
        sync.nop                             null                             {Compacted,$9.dst}
(W)     addc (1|M0)              r56.0<1>:ud   r54.0<0;1,0>:ud   r114.0<0;1,0>:ud {AccWrEn,I@3}
        and (8|M0)               r116.0<1>:d   r116.0<1;1,0>:d   1020:w               {Compacted,I@3}
        bfn.0xEA (8|M0)          r111.0<1>:ud  r111.0<1;0>:ud    r60.0<1;0>:ud     r126.0<0>:ud     {I@3} // s0|s1&s2
(W)     mov (1|M0)               r60.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
// send: SLM gather pairs[] of one nibble byte per lane: two FP16 weights of the B operand.
        send.slm (8|M0)          r82      r116    null:0  0x0            0x02100500           {A@3,$15} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$15.src}
(W)     add (1|M0)               r116.0<1>:ud  r60.0<0;1,0>:ud   r55.0<0;1,0>:ud  {Compacted,I@1}
// send: reload spilled state from scratch.
(W)     send.dc0 (16|M0)         r54      r2      null:0  0x0            0x022C100C           {A@1,$0} // wr:1h+0, rd:2; hword scratch block read x2
        shr (8|M0)               r120.0<1>:ud  r89.0<1;1,0>:ud   14:w              
        and (8|M0)               r112.0<1>:d   r59.0<1;1,0>:d    252645135:d              
        and (8|M0)               r120.0<1>:d   r120.0<1;1,0>:d   1020:w               {Compacted,I@2}
(W)     shl (1|M0)               r118.0<1>:d   r56.0<0;1,0>:d    2:w               {Compacted}
// send: SLM gather pairs[] of one nibble byte per lane: two FP16 weights of the B operand.
        send.slm (8|M0)          r97      r120    null:0  0x0            0x02100500           {A@2,$1} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               acc0.0<1>:ud  r112.0<1;1,0>:ud  4:w              
        shl (8|M0)               r120.0<1>:d   r111.0<1;1,0>:d   2:w               {Compacted,$1.src}
        shr (8|M0)               r111.0<1>:ud  r111.0<1;1,0>:ud  14:w              
(W)     shr (1|M0)               r115.0<1>:ud  r56.0<0;1,0>:ud   30:w              
        bfn.0xEA (8|M0)          r112.0<1>:ud  acc0.0<1;0>:ud    r59.0<1;0>:ud     r126.0<0>:ud     // s0|s1&s2
        and (8|M0)               r111.0<1>:d   r111.0<1;1,0>:d   1020:w               {Compacted,I@3}
(W)     shl (1|M0)               r59.0<1>:d    r116.0<0;1,0>:d   2:w               {Compacted}
// send: SLM gather pairs[] of one nibble byte per lane: two FP16 weights of the B operand.
        send.slm (8|M0)          r91      r111    null:0  0x0            0x02100500           {A@2,$2} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               r84.0<1>:ud   r84.0<1;1,0>:ud   14:w              
        shl (8|M0)               r111.0<1>:d   r113.0<1;1,0>:d   2:w               {Compacted,$2.src}
(W)     or (1|M0)                r117.0<1>:d   r59.0<0;1,0>:d    r115.0<0;1,0>:d  {Compacted,I@3}
        and (8|M0)               r84.0<1>:d    r84.0<1;1,0>:d    1020:w               {Compacted,I@3}
        and (8|M0)               r111.0<1>:d   r111.0<1;1,0>:d   1020:w               {Compacted,I@3}
// send: SLM gather pairs[] of one nibble byte per lane: two FP16 weights of the B operand.
        send.slm (8|M0)          r109     r84     null:0  0x0            0x02100500           {A@2,$10} // wr:1+0, rd:1; load.slm.d32.a32
// send: SLM gather pairs[] of one nibble byte per lane: two FP16 weights of the B operand.
        send.slm (8|M0)          r84      r111    null:0  0x0            0x02100500           {A@1,$12} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r122.0<1>:d   r88.0<1;1,0>:d    2:w               {Compacted}
        and (8|M0)               r110.0<1>:d   r61.0<1;1,0>:d    252645135:d              
        and (8|M0)               r120.0<1>:d   r120.0<1;1,0>:d   1020:w               {Compacted}
        and (8|M0)               r122.0<1>:d   r122.0<1;1,0>:d   1020:w               {Compacted,I@3}
        shl (8|M0)               r124.0<1>:d   r90.0<1;1,0>:d    2:w               {Compacted}
// send: SLM gather pairs[] of one nibble byte per lane: two FP16 weights of the B operand.
        send.slm (8|M0)          r98      r122    null:0  0x0            0x02100500           {A@2,$3} // wr:1+0, rd:1; load.slm.d32.a32
// send: SLM gather pairs[] of one nibble byte per lane: two FP16 weights of the B operand.
        send.slm (8|M0)          r90      r120    null:0  0x0            0x02100500           {A@1,$5} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               acc0.0<1>:ud  r110.0<1;1,0>:ud  4:w              
        shl (8|M0)               r122.0<1>:d   r112.0<1;1,0>:d   2:w               {Compacted,$3.src}
        shr (8|M0)               r112.0<1>:ud  r112.0<1;1,0>:ud  14:w              
        and (8|M0)               r125.0<1>:d   r125.0<1;1,0>:d   1020:w               {Compacted}
        and (8|M0)               r124.0<1>:d   r124.0<1;1,0>:d   1020:w               {Compacted}
        bfn.0xEA (8|M0)          r110.0<1>:ud  acc0.0<1;0>:ud    r61.0<1;0>:ud     r126.0<0>:ud     // s0|s1&s2
        and (8|M0)               r122.0<1>:d   r122.0<1;1,0>:d   1020:w               {Compacted,I@5}
(W)     addc (1|M0)              r127.0<1>:ud  r118.0<0;1,0>:ud  r54.0<0;1,0>:ud  {AccWrEn,$0.dst}
        and (8|M0)               r112.0<1>:d   r112.0<1;1,0>:d   1020:w               {Compacted,I@6}
(W)     mov (1|M0)               r58.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$12.src}
(W)     mov (1|M0)               r111.0<2>:f   r127.0<0;1,0>:f                  {Compacted,I@3}
(W)     add3 (1|M0)              r126.1<1>:ud  r58.0<0;0>:ud     r117.0<0;0>:ud    r55.0<0>:ud      {I@1}
// send: SLM gather pairs[] of one nibble byte per lane: two FP16 weights of the B operand.
        send.slm (8|M0)          r86      r125    null:0  0x0            0x02100500           {$4} // wr:1+0, rd:1; load.slm.d32.a32
(W)     mov (1|M0)               r111.1<2>:f   r126.1<0;1,0>:f                  {Compacted,I@1}
// send: SLM gather pairs[] of one nibble byte per lane: two FP16 weights of the B operand.
        send.slm (8|M0)          r94      r124    null:0  0x0            0x02100500           {$6} // wr:1+0, rd:1; load.slm.d32.a32
(W)     mov (2|M0)               r55.0<1>:f    r111.0<1;1,0>:f                  {Compacted,F@1}
// send: SLM gather pairs[] of one nibble byte per lane: two FP16 weights of the B operand.
        send.slm (8|M0)          r88      r122    null:0  0x0            0x02100500           {$7} // wr:1+0, rd:1; load.slm.d32.a32
(W)     addc (1|M0)              r54.0<1>:ud   r55.0<0;1,0>:ud   0x80:ud              {AccWrEn,F@1}
        sync.nop                             null                             {Compacted,$5.src}
// Token tile 0: A lo and hi (two block reads each), then per row tile two dpas into r54 and sums += r54 * scale.
// send: block-read 128 bytes of a token tile's A operand (uniform).
(W)     send.ugm (1|M0)          r118     r55     null:0  0x0            0x0240E580           {$8} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r55.0<1>:ud   acc0.0<0;1,0>:ud  r55.1<0;1,0>:ud  {$8.src}
// send: SLM gather pairs[] of one nibble byte per lane: two FP16 weights of the B operand.
        send.slm (8|M0)          r89      r112    null:0  0x0            0x02100500           {$11} // wr:1+0, rd:1; load.slm.d32.a32
(W)     mov (1|M0)               r55.1<1>:ud   r55.0<0;1,0>:ud                  {I@1}
(W)     mov (1|M0)               r55.0<1>:f    r54.0<0;1,0>:f                   {Compacted,I@1}
(W)     addc (1|M0)              r54.0<1>:ud   r127.0<0;1,0>:ud  0x100:ud              {AccWrEn,F@1}
        sync.allrd                           ($4,$6,$7)                
// send: block-read 128 bytes of a token tile's A operand (uniform).
(W)     send.ugm (1|M0)          r122     r55     null:0  0x0            0x0240E580           {$9} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        shl (8|M0)               r112.0<1>:d   r110.0<1;1,0>:d   2:w               {Compacted,$11.src}
(W)     mov (1|M0)               r55.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$9.src}
        shr (8|M0)               r110.0<1>:ud  r110.0<1;1,0>:ud  14:w              
(W)     mov (1|M0)               r54.2<2>:d    r54.0<0;1,0>:d                   {I@4}
(W)     add (1|M0)               r54.3<2>:ud   r55.0<0;1,0>:ud   r126.1<0;1,0>:ud {I@3}
        and (8|M0)               r110.0<1>:d   r110.0<1;1,0>:d   1020:w               {Compacted,I@3}
(W)     mov (2|M0)               r55.0<1>:ud   r54.2<1;1,0>:ud                  {I@2}
// send: SLM gather pairs[] of one nibble byte per lane: two FP16 weights of the B operand.
        send.slm (8|M0)          r93      r110    null:0  0x0            0x02100500           {A@2,$13} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               r110.0<1>:ud  r113.0<1;1,0>:ud  14:w               {$13.src}
        and (8|M0)               r112.0<1>:d   r112.0<1;1,0>:d   1020:w               {Compacted}
(W)     addc (1|M0)              r54.0<1>:ud   r55.0<0;1,0>:ud   0x80:ud              {AccWrEn,I@3}
        and (8|M0)               r110.0<1>:d   r110.0<1;1,0>:d   1020:w               {Compacted,I@3}
// send: SLM gather pairs[] of one nibble byte per lane: two FP16 weights of the B operand.
        send.slm (8|M0)          r92      r112    null:0  0x0            0x02100500           {A@3,$14} // wr:1+0, rd:1; load.slm.d32.a32
// send: SLM gather pairs[] of one nibble byte per lane: two FP16 weights of the B operand.
        send.slm (8|M0)          r85      r110    null:0  0x0            0x02100500           {A@1,$15} // wr:1+0, rd:1; load.slm.d32.a32
        sync.allrd                           ($14,$15)                
// send: block-read 128 bytes of a token tile's A operand (uniform).
(W)     send.ugm (1|M0)          r110     r55     null:0  0x0            0x0240E580           {$0} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r55.0<1>:ud   acc0.0<0;1,0>:ud  r55.1<0;1,0>:ud  {$0.src}
(W)     mov (1|M0)               r55.1<1>:ud   r55.0<0;1,0>:ud                  {I@1}
(W)     mov (1|M0)               r55.0<1>:f    r54.0<0;1,0>:f                   {Compacted,I@1}
// send: block-read 128 bytes of a token tile's A operand (uniform).
(W)     send.ugm (1|M0)          r114     r55     null:0  0x0            0x0240E580           {A@1,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        sync.allwr                           ($0,$1,$5,$8,$9,$12,$13,$14,$15)                
// dpas: row tile 0, A lo x B lo.
        dpas.8x8 (8|M0)          r54:f         null:f            r102:hf           r118.0:hf        {$10}
        sync.allwr                           ($2,$6,$7,$10)                
// dpas: row tile 0, accumulate A hi x B hi.
        dpas.8x8 (8|M0)          r54:f         r54:f             r94:hf            r110.0:hf        {$3}
        mad (8|M0)               r38.0<1>:f    r38.0<1;0>:f      r4.0<1;0>:f       r54.0<1>:f       {Compacted,$3.dst}
        mad (8|M0)               r39.0<1>:f    r39.0<1;0>:f      r4.0<1;0>:f       r55.0<1>:f       {Compacted}
        mad (8|M0)               r40.0<1>:f    r40.0<1;0>:f      r4.0<1;0>:f       r56.0<1>:f       {Compacted}
        mad (8|M0)               r41.0<1>:f    r41.0<1;0>:f      r4.0<1;0>:f       r57.0<1>:f       {Compacted}
        mad (8|M0)               r42.0<1>:f    r42.0<1;0>:f      r4.0<1;0>:f       r58.0<1>:f       {Compacted}
        mad (8|M0)               r43.0<1>:f    r43.0<1;0>:f      r4.0<1;0>:f       r59.0<1>:f       {Compacted}
        mad (8|M0)               r44.0<1>:f    r44.0<1;0>:f      r4.0<1;0>:f       r60.0<1>:f       {Compacted}
        mad (8|M0)               r45.0<1>:f    r45.0<1;0>:f      r4.0<1;0>:f       r61.0<1>:f       {Compacted}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($4,$11)                
// dpas: row tile 1, A lo x B lo.
        dpas.8x8 (8|M0)          r54:f         null:f            r86:hf            r118.0:hf        {$5}
        sync.nop                             null                             {Compacted,$5.dst}
// dpas: row tile 1, accumulate A hi x B hi.
        dpas.8x8 (8|M0)          r54:f         r54:f             r78:hf            r110.0:hf        {$15}
        mad (8|M0)               r46.0<1>:f    r46.0<1;0>:f      r3.0<1;0>:f       r54.0<1>:f       {Compacted,$15.dst}
        mad (8|M0)               r47.0<1>:f    r47.0<1;0>:f      r3.0<1;0>:f       r55.0<1>:f       {Compacted}
        mad (8|M0)               r48.0<1>:f    r48.0<1;0>:f      r3.0<1;0>:f       r56.0<1>:f       {Compacted}
        mad (8|M0)               r49.0<1>:f    r49.0<1;0>:f      r3.0<1;0>:f       r57.0<1>:f       {Compacted}
        mad (8|M0)               r50.0<1>:f    r50.0<1;0>:f      r3.0<1;0>:f       r58.0<1>:f       {Compacted}
        mad (8|M0)               r51.0<1>:f    r51.0<1;0>:f      r3.0<1;0>:f       r59.0<1>:f       {Compacted}
        mad (8|M0)               r52.0<1>:f    r52.0<1;0>:f      r3.0<1;0>:f       r60.0<1>:f       {Compacted}
        mad (8|M0)               r53.0<1>:f    r53.0<1;0>:f      r3.0<1;0>:f       r61.0<1>:f       {Compacted}
// Token tile 1 if live.
(~f1.0) goto (8|M0)                          L10152                  L10152                
L8432:
(W)     addc (1|M0)              r55.0<1>:ud   r127.0<0;1,0>:ud  r127.7<0;1,0>:ud {AccWrEn,F@7}
(W)     mov (1|M0)               r57.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,F@5}
(W)     mov (1|M0)               r113.0<2>:f   r55.0<0;1,0>:f                   {Compacted,I@2}
(W)     add3 (1|M0)              r54.1<1>:ud   r57.0<0;0>:ud     r126.1<0;0>:ud    r127.6<0>:ud     {I@1}
(W)     mov (1|M0)               r113.1<2>:f   r54.1<0;1,0>:f                   {Compacted,I@1}
(W)     mov (2|M0)               r56.0<1>:f    r113.0<1;1,0>:f                  {Compacted,F@1}
(W)     addc (1|M0)              r54.0<1>:ud   r56.0<0;1,0>:ud   0x80:ud              {AccWrEn,F@1}
// send: block-read 128 bytes of a token tile's A operand (uniform).
(W)     send.ugm (1|M0)          r118     r56     null:0  0x0            0x0240E580           {$9} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r56.0<1>:ud   acc0.0<0;1,0>:ud  r56.1<0;1,0>:ud  {$9.src}
(W)     addc (1|M0)              r55.0<1>:ud   r55.0<0;1,0>:ud   0x100:ud              {AccWrEn}
(W)     mov (1|M0)               r56.1<1>:ud   r56.0<0;1,0>:ud                  {I@2}
(W)     mov (1|M0)               r56.0<1>:ud   r54.0<0;1,0>:ud                 
(W)     mov (1|M0)               r54.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
// send: block-read 128 bytes of a token tile's A operand (uniform).
(W)     send.ugm (1|M0)          r122     r56     null:0  0x0            0x0240E580           {A@2,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (1|M0)               r55.2<2>:d    r55.0<0;1,0>:d                  
(W)     add (1|M0)               r55.3<2>:ud   r54.0<0;1,0>:ud   r54.1<0;1,0>:ud  {I@2}
(W)     mov (2|M0)               r55.0<1>:ud   r55.2<1;1,0>:ud                  {I@1}
(W)     addc (1|M0)              r54.0<1>:ud   r55.0<0;1,0>:ud   0x80:ud              {AccWrEn,I@1}
// send: block-read 128 bytes of a token tile's A operand (uniform).
(W)     send.ugm (1|M0)          r110     r55     null:0  0x0            0x0240E580           {$12} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r55.0<1>:ud   acc0.0<0;1,0>:ud  r55.1<0;1,0>:ud  {$12.src}
(W)     mov (1|M0)               r55.1<1>:ud   r55.0<0;1,0>:ud                  {I@1}
(W)     mov (1|M0)               r55.0<1>:ud   r54.0<0;1,0>:ud                 
// send: block-read 128 bytes of a token tile's A operand (uniform).
(W)     send.ugm (1|M0)          r114     r55     null:0  0x0            0x0240E580           {A@1,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        sync.nop                             null                             {Compacted,$2.dst}
        sync.nop                             null                             {Compacted,$4.src}
        dpas.8x8 (8|M0)          r54:f         null:f            r102:hf           r118.0:hf        {$9}
        sync.allwr                           ($4,$9)                
        dpas.8x8 (8|M0)          r54:f         r54:f             r94:hf            r110.0:hf        {$12}
        mad (8|M0)               r30.0<1>:f    r30.0<1;0>:f      r4.0<1;0>:f       r54.0<1>:f       {Compacted,$12.dst}
        mad (8|M0)               r31.0<1>:f    r31.0<1;0>:f      r4.0<1;0>:f       r55.0<1>:f       {Compacted}
        mad (8|M0)               r32.0<1>:f    r32.0<1;0>:f      r4.0<1;0>:f       r56.0<1>:f       {Compacted}
        mad (8|M0)               r33.0<1>:f    r33.0<1;0>:f      r4.0<1;0>:f       r57.0<1>:f       {Compacted}
        mad (8|M0)               r34.0<1>:f    r34.0<1;0>:f      r4.0<1;0>:f       r58.0<1>:f       {Compacted}
        mad (8|M0)               r35.0<1>:f    r35.0<1;0>:f      r4.0<1;0>:f       r59.0<1>:f       {Compacted}
        mad (8|M0)               r36.0<1>:f    r36.0<1;0>:f      r4.0<1;0>:f       r60.0<1>:f       {Compacted}
        mad (8|M0)               r37.0<1>:f    r37.0<1;0>:f      r4.0<1;0>:f       r61.0<1>:f       {Compacted}
        sync.nop                             null                             {Compacted,A@1}
        dpas.8x8 (8|M0)          r54:f         null:f            r86:hf            r118.0:hf        {$9}
        dpas.8x8 (8|M0)          r54:f         r54:f             r78:hf            r110.0:hf        {$9}
        mad (8|M0)               r22.0<1>:f    r22.0<1;0>:f      r3.0<1;0>:f       r54.0<1>:f       {Compacted,$9.dst}
        mad (8|M0)               r23.0<1>:f    r23.0<1;0>:f      r3.0<1;0>:f       r55.0<1>:f       {Compacted}
        mad (8|M0)               r24.0<1>:f    r24.0<1;0>:f      r3.0<1;0>:f       r56.0<1>:f       {Compacted}
        mad (8|M0)               r25.0<1>:f    r25.0<1;0>:f      r3.0<1;0>:f       r57.0<1>:f       {Compacted}
        mad (8|M0)               r26.0<1>:f    r26.0<1;0>:f      r3.0<1;0>:f       r58.0<1>:f       {Compacted}
        mad (8|M0)               r27.0<1>:f    r27.0<1;0>:f      r3.0<1;0>:f       r59.0<1>:f       {Compacted}
        mad (8|M0)               r28.0<1>:f    r28.0<1;0>:f      r3.0<1;0>:f       r60.0<1>:f       {Compacted}
        mad (8|M0)               r29.0<1>:f    r29.0<1;0>:f      r3.0<1;0>:f       r61.0<1>:f       {Compacted}
// Token tile 2 if live.
(~f0.1) goto (8|M0)                          L10152                  L10152                
L9008:
(W)     addc (1|M0)              r55.0<1>:ud   r127.0<0;1,0>:ud  r127.5<0;1,0>:ud {AccWrEn,F@7}
(W)     mov (1|M0)               r56.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,F@6}
(W)     mov (1|M0)               r112.0<2>:f   r55.0<0;1,0>:f                   {Compacted,I@2}
(W)     add3 (1|M0)              r54.1<1>:ud   r56.0<0;0>:ud     r126.1<0;0>:ud    r127.4<0>:ud     {I@1}
(W)     mov (1|M0)               r112.1<2>:f   r54.1<0;1,0>:f                   {Compacted,I@1}
(W)     mov (2|M0)               r56.0<1>:f    r112.0<1;1,0>:f                  {Compacted,F@1}
(W)     addc (1|M0)              r54.0<1>:ud   r56.0<0;1,0>:ud   0x80:ud              {AccWrEn,F@1}
// send: block-read 128 bytes of a token tile's A operand (uniform).
(W)     send.ugm (1|M0)          r118     r56     null:0  0x0            0x0240E580           {$9} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r56.0<1>:ud   acc0.0<0;1,0>:ud  r56.1<0;1,0>:ud  {$9.src}
(W)     addc (1|M0)              r55.0<1>:ud   r55.0<0;1,0>:ud   0x100:ud              {AccWrEn}
(W)     mov (1|M0)               r56.1<1>:ud   r56.0<0;1,0>:ud                  {I@2}
(W)     mov (1|M0)               r56.0<1>:ud   r54.0<0;1,0>:ud                 
(W)     mov (1|M0)               r54.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
// send: block-read 128 bytes of a token tile's A operand (uniform).
(W)     send.ugm (1|M0)          r122     r56     null:0  0x0            0x0240E580           {A@2,$6} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (1|M0)               r55.2<2>:d    r55.0<0;1,0>:d                  
(W)     add (1|M0)               r55.3<2>:ud   r54.0<0;1,0>:ud   r54.1<0;1,0>:ud  {I@2}
(W)     mov (2|M0)               r55.0<1>:ud   r55.2<1;1,0>:ud                  {I@1}
(W)     addc (1|M0)              r54.0<1>:ud   r55.0<0;1,0>:ud   0x80:ud              {AccWrEn,I@1}
// send: block-read 128 bytes of a token tile's A operand (uniform).
(W)     send.ugm (1|M0)          r110     r55     null:0  0x0            0x0240E580           {$7} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r55.0<1>:ud   acc0.0<0;1,0>:ud  r55.1<0;1,0>:ud  {$7.src}
(W)     mov (1|M0)               r55.1<1>:ud   r55.0<0;1,0>:ud                  {I@1}
(W)     mov (1|M0)               r55.0<1>:ud   r54.0<0;1,0>:ud                 
// send: block-read 128 bytes of a token tile's A operand (uniform).
(W)     send.ugm (1|M0)          r114     r55     null:0  0x0            0x0240E580           {A@1,$8} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        sync.nop                             null                             {Compacted,$6.dst}
        sync.nop                             null                             {Compacted,$8.src}
        dpas.8x8 (8|M0)          r54:f         null:f            r102:hf           r118.0:hf        {$9}
        sync.allwr                           ($8,$9)                
        dpas.8x8 (8|M0)          r54:f         r54:f             r94:hf            r110.0:hf        {$7}
        mad (8|M0)               r14.0<1>:f    r14.0<1;0>:f      r4.0<1;0>:f       r54.0<1>:f       {Compacted,$7.dst}
        mad (8|M0)               r15.0<1>:f    r15.0<1;0>:f      r4.0<1;0>:f       r55.0<1>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r16.0<1;0>:f      r4.0<1;0>:f       r56.0<1>:f       {Compacted}
        mad (8|M0)               r17.0<1>:f    r17.0<1;0>:f      r4.0<1;0>:f       r57.0<1>:f       {Compacted}
        mad (8|M0)               r18.0<1>:f    r18.0<1;0>:f      r4.0<1;0>:f       r58.0<1>:f       {Compacted}
        mad (8|M0)               r19.0<1>:f    r19.0<1;0>:f      r4.0<1;0>:f       r59.0<1>:f       {Compacted}
        mad (8|M0)               r20.0<1>:f    r20.0<1;0>:f      r4.0<1;0>:f       r60.0<1>:f       {Compacted}
        mad (8|M0)               r21.0<1>:f    r21.0<1;0>:f      r4.0<1;0>:f       r61.0<1>:f       {Compacted}
        sync.nop                             null                             {Compacted,A@1}
        dpas.8x8 (8|M0)          r54:f         null:f            r86:hf            r118.0:hf        {$9}
        dpas.8x8 (8|M0)          r54:f         r54:f             r78:hf            r110.0:hf        {$9}
        mad (8|M0)               r6.0<1>:f     r6.0<1;0>:f       r3.0<1;0>:f       r54.0<1>:f       {Compacted,$9.dst}
        mad (8|M0)               r7.0<1>:f     r7.0<1;0>:f       r3.0<1;0>:f       r55.0<1>:f       {Compacted}
        mad (8|M0)               r8.0<1>:f     r8.0<1;0>:f       r3.0<1;0>:f       r56.0<1>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     r9.0<1;0>:f       r3.0<1;0>:f       r57.0<1>:f       {Compacted}
        mad (8|M0)               r10.0<1>:f    r10.0<1;0>:f      r3.0<1;0>:f       r58.0<1>:f       {Compacted}
        mad (8|M0)               r11.0<1>:f    r11.0<1;0>:f      r3.0<1;0>:f       r59.0<1>:f       {Compacted}
        mad (8|M0)               r12.0<1>:f    r12.0<1;0>:f      r3.0<1;0>:f       r60.0<1>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r13.0<1;0>:f      r3.0<1;0>:f       r61.0<1>:f       {Compacted}
// Token tile 3 if live.
(~f0.0) goto (8|M0)                          L10152                  L10152                
L9584:
(W)     addc (1|M0)              r127.0<1>:ud  r127.0<0;1,0>:ud  r127.3<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0)               r54.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,F@7}
(W)     mov (1|M0)               r110.0<2>:f   r127.0<0;1,0>:f                  {Compacted,I@2}
(W)     add3 (1|M0)              r54.1<1>:ud   r54.0<0;0>:ud     r126.1<0;0>:ud    r127.2<0>:ud     {I@1}
(W)     mov (1|M0)               r110.1<2>:f   r54.1<0;1,0>:f                   {Compacted,I@1}
(W)     mov (2|M0)               r55.0<1>:f    r110.0<1;1,0>:f                  {Compacted,F@1}
(W)     addc (1|M0)              r54.0<1>:ud   r55.0<0;1,0>:ud   0x80:ud              {AccWrEn,F@1}
// send: block-read 128 bytes of a token tile's A operand (uniform).
(W)     send.ugm (1|M0)          r118     r55     null:0  0x0            0x0240E580           {$9} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r55.0<1>:ud   acc0.0<0;1,0>:ud  r55.1<0;1,0>:ud  {$9.src}
(W)     addc (1|M0)              r127.0<1>:ud  r127.0<0;1,0>:ud  0x100:ud              {AccWrEn}
(W)     mov (1|M0)               r55.1<1>:ud   r55.0<0;1,0>:ud                  {I@2}
(W)     mov (1|M0)               r55.0<1>:ud   r54.0<0;1,0>:ud                 
(W)     mov (1|M0)               r54.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
// send: block-read 128 bytes of a token tile's A operand (uniform).
(W)     send.ugm (1|M0)          r122     r55     null:0  0x0            0x0240E580           {A@2,$11} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (1|M0)               r114.0<2>:d   r127.0<0;1,0>:d                 
(W)     add (1|M0)               r114.1<2>:ud  r54.0<0;1,0>:ud   r54.1<0;1,0>:ud  {I@2}
        sync.nop                             null                             {Compacted,$11.src}
(W)     mov (2|M0)               r55.0<1>:ud   r114.0<1;1,0>:ud                 {I@1}
(W)     addc (1|M0)              r54.0<1>:ud   r55.0<0;1,0>:ud   0x80:ud              {AccWrEn,I@1}
// send: block-read 128 bytes of a token tile's A operand (uniform).
(W)     send.ugm (1|M0)          r110     r55     null:0  0x0            0x0240E580           {$13} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r55.0<1>:ud   acc0.0<0;1,0>:ud  r55.1<0;1,0>:ud  {$13.src}
(W)     mov (1|M0)               r55.1<1>:ud   r55.0<0;1,0>:ud                  {I@1}
(W)     mov (1|M0)               r55.0<1>:ud   r54.0<0;1,0>:ud                 
// send: block-read 128 bytes of a token tile's A operand (uniform).
(W)     send.ugm (1|M0)          r114     r55     null:0  0x0            0x0240E580           {A@1,$14} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        sync.nop                             null                             {Compacted,$11.dst}
        sync.nop                             null                             {Compacted,$14.src}
        dpas.8x8 (8|M0)          r54:f         null:f            r102:hf           r118.0:hf        {$9}
        sync.allwr                           ($9,$14)                
        dpas.8x8 (8|M0)          r54:f         r54:f             r94:hf            r110.0:hf        {$13}
        mad (8|M0)               r62.0<1>:f    r62.0<1;0>:f      r4.0<1;0>:f       r54.0<1>:f       {Compacted,$13.dst}
        mad (8|M0)               r63.0<1>:f    r63.0<1;0>:f      r4.0<1;0>:f       r55.0<1>:f       {Compacted}
        mad (8|M0)               r64.0<1>:f    r64.0<1;0>:f      r4.0<1;0>:f       r56.0<1>:f       {Compacted}
        mad (8|M0)               r65.0<1>:f    r65.0<1;0>:f      r4.0<1;0>:f       r57.0<1>:f       {Compacted}
        mad (8|M0)               r66.0<1>:f    r66.0<1;0>:f      r4.0<1;0>:f       r58.0<1>:f       {Compacted}
        mad (8|M0)               r67.0<1>:f    r67.0<1;0>:f      r4.0<1;0>:f       r59.0<1>:f       {Compacted}
        mad (8|M0)               r68.0<1>:f    r68.0<1;0>:f      r4.0<1;0>:f       r60.0<1>:f       {Compacted}
        mad (8|M0)               r69.0<1>:f    r69.0<1;0>:f      r4.0<1;0>:f       r61.0<1>:f       {Compacted}
        sync.nop                             null                             {Compacted,A@1}
        dpas.8x8 (8|M0)          r54:f         null:f            r86:hf            r118.0:hf        {$9}
        dpas.8x8 (8|M0)          r54:f         r54:f             r78:hf            r110.0:hf        {$9}
        mad (8|M0)               r70.0<1>:f    r70.0<1;0>:f      r3.0<1;0>:f       r54.0<1>:f       {Compacted,$9.dst}
        mad (8|M0)               r71.0<1>:f    r71.0<1;0>:f      r3.0<1;0>:f       r55.0<1>:f       {Compacted}
        mad (8|M0)               r72.0<1>:f    r72.0<1;0>:f      r3.0<1;0>:f       r56.0<1>:f       {Compacted}
        mad (8|M0)               r73.0<1>:f    r73.0<1;0>:f      r3.0<1;0>:f       r57.0<1>:f       {Compacted}
        mad (8|M0)               r74.0<1>:f    r74.0<1;0>:f      r3.0<1;0>:f       r58.0<1>:f       {Compacted}
        mad (8|M0)               r75.0<1>:f    r75.0<1;0>:f      r3.0<1;0>:f       r59.0<1>:f       {Compacted}
        mad (8|M0)               r76.0<1>:f    r76.0<1;0>:f      r3.0<1;0>:f       r60.0<1>:f       {Compacted}
        mad (8|M0)               r77.0<1>:f    r77.0<1;0>:f      r3.0<1;0>:f       r61.0<1>:f       {Compacted}
L10152:
        join (8|M0)                          L10216                                
L10168:
(W)     add (1|M0)               r126.2<1>:d   r126.2<0;1,0>:d   1:w              
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r126.2<0;1,0>:ud  r127.1<0;1,0>:ud {I@1}
// Next 32 values of k.
(f1.1)  goto.b (8|M0)                        L10216                  L4448                
L10216:
        join (8|M0)                          L24120                                
L10232:
// Store: per live token tile, the list's ids order[tile * 8 + lane]; id i broadcast to all lanes outside
// the per-lane branches; then y[id * n + row] for each of the tile's live tokens, row tile 0 then 1.
// send: reload spilled state from scratch.
(W)     send.dc0 (16|M0)         r95      r2      null:0  0x0            0x021C0002           {$9} // wr:1h+0, rd:1; hword scratch block read x1
(W)     shr (1|M0)               r127.0<1>:ud  r95.0<0;1,0>:ud   3:w               {$9.dst}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r127.0<0;1,0>:d   0:w               {I@1}
(f1.1)  goto (8|M0)                          L24120                  L24120                
L10296:
        sync.nop                             null                             {Compacted,$4.dst}
// send: reload spilled state from scratch.
(W)     send.dc0 (16|M0)         r54      r2      null:0  0x0            0x024C2003           {A@5,$9} // wr:1h+0, rd:4; hword scratch block read x4
(W)     mov (8|M0)               r84.0<1>:w    0x76543210:v                              
// send: reload spilled state from scratch.
(W)     send.dc0 (16|M0)         r90      r2      null:0  0x0            0x021C0000           {$0} // wr:1h+0, rd:1; hword scratch block read x1
        sync.nop                             null                             {Compacted,$7.src}
        mov (8|M0)               r120.0<1>:d   r84.0<1;1,0>:uw                  {I@1}
(W)     mov (1|M0)               r126.0<1>:f   r56.0<0;1,0>:f                   {Compacted,$9.dst}
        sync.nop                             null                             {Compacted,$8.dst}
        addc (8|M0)              r58.0<1>:ud   r126.0<0;1,0>:ud  r120.0<1;1,0>:ud {AccWrEn,Compacted,A@1}
        shl (8|M0)               r121.0<1>:d   r58.0<1;1,0>:d    2:w               {Compacted,I@1}
        add (8|M0)               r103.0<1>:ud  acc0.0<1;1,0>:ud  r57.0<0;1,0>:ud 
        sync.nop                             null                             {Compacted,$12.dst}
        addc (8|M0)              r4.0<1>:ud    r121.0<1;1,0>:ud  r54.0<0;1,0>:ud  {AccWrEn,Compacted,I@2}
// send: reload spilled state from scratch.
(W)     send.dc0 (16|M0)         r54      r2      null:0  0x0            0x024C2001           {A@1,$9} // wr:1h+0, rd:4; hword scratch block read x4
        shr (8|M0)               r58.0<1>:ud   r58.0<1;1,0>:ud   30:w              
        shl (8|M0)               r103.0<1>:d   r103.0<1;1,0>:d   2:w               {Compacted}
        or (8|M0)                r103.0<1>:d   r103.0<1;1,0>:d   r58.0<1;1,0>:d   {Compacted,I@1}
        mov (8|M0)               r58.0<2>:d    r4.0<1;1,0>:d                    {$2.src}
        sync.allwr                           ($6,$9)                
        add3 (8|M0)              r3.0<1>:ud    acc0.0<1;0>:ud    r103.0<1;0>:ud    r57.0<0>:ud      {I@2}
(W)     add (1|M0)               r126.0<1>:d   r90.0<0;1,0>:d    r54.0<0;1,0>:d   {Compacted,$0.dst}
        mov (8|M0)               r58.1<2>:d    r3.0<1;1,0>:d                    {I@2}
// send: reload spilled state from scratch.
(W)     send.dc0 (16|M0)         r54      r2      null:0  0x0            0x021C000B           {A@2,$12} // wr:1h+0, rd:1; hword scratch block read x1
// send: load the token tile's list ids order[tile * 8 + lane].
        send.ugm (8|M0)          r120     r58     null:0  0x0            0x04100580           {A@1,$2} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r59.0<1>:d    r84.0<1;1,0>:uw                  {$2.src}
        add (8|M0)               r56.0<1>:d    r126.0<0;1,0>:d   r59.0<1;1,0>:d   {Compacted,I@1}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r54.0<0;1,0>:d    r126.3<0;1,0>:d  {$12.dst}
(W)     mov (4|M0)               r58.4<1>:d    r120.0<1;1,0>:d                  {$2.dst}
(W)     mov (4|M0)               r58.0<1>:d    r120.4<1;1,0>:d                 
(f1.0)  goto (8|M0)                          L13856                  L13856                
L10680:
(W)     mov (1|M0)               r126.0<1>:d   r5.2<0;1,0>:d                   
        shl (8|M0)               r122.0<1>:d   r56.0<1;1,0>:d    2:w               {Compacted,I@6}
(W)     mov (1|M0)               r127.0<1>:d   r5.3<0;1,0>:d                   
        shr (8|M0)               r123.0<1>:ud  r56.0<1;1,0>:ud   30:w              
        addc (8|M0)              r60.0<1>:ud   r122.0<1;1,0>:ud  r126.0<0;1,0>:ud {AccWrEn,Compacted,I@3}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r126.4<0;1,0>:ud  0x1:uw             
        add3 (8|M0)              r57.0<1>:ud   acc0.0<1;0>:ud    r123.0<1;0>:ud    r127.0<0>:ud     {I@3}
(W)     mul (1|M0)               acc0.0<1>:ud  r58.4<0;1,0>:ud   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r79.0<1>:ud   r58.4<0;1,0>:ud   r5.5<0;1,0>:ud   {AccWrEn,$11.dst}
(W)     mov (1|M0)               r78.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$7.dst}
(W)     shl (1|M0)               r126.2<1>:d   r79.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shl (1|M0)               r126.1<1>:d   r78.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r126.0<1>:ud  r78.0<0;1,0>:ud   30:w              
        addc (8|M0)              r82.0<1>:ud   r60.0<1;1,0>:ud   r126.1<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r126.5<1>:d   r126.2<0;1,0>:d   r126.0<0;1,0>:d  {I@2}
        mov (8|M0)               r127.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r54.1<2>:ud   r127.0<1;0>:ud    r57.0<1;0>:ud     r126.5<0>:ud     {I@1}
        mov (8|M0)               r54.0<2>:d    r82.0<1;1,0>:d                  
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r54     r38:1   0x0            0x04000584           {A@1,$9} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L12280                  L12280                
L10944:
(W)     mul (1|M0)               acc0.0<1>:ud  r58.5<0;1,0>:ud   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r93.0<1>:ud   r58.5<0;1,0>:ud   r5.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r126.4<0;1,0>:d   2:w              
(W)     mov (1|M0)               r92.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r126.5<1>:d   r93.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shl (1|M0)               r127.0<1>:d   r92.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r126.6<1>:ud  r92.0<0;1,0>:ud   30:w              
        sync.nop                             null                             {Compacted,$5.dst}
        addc (8|M0)              r81.0<1>:ud   r60.0<1;1,0>:ud   r127.0<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r126.5<1>:d   r126.5<0;1,0>:d   r126.6<0;1,0>:d  {I@2}
        mov (8|M0)               r127.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
        add3 (8|M0)              r54.1<2>:ud   r127.0<1;0>:ud    r57.0<1;0>:ud     r126.5<0>:ud     {I@1}
        mov (8|M0)               r54.0<2>:d    r81.0<1;1,0>:d                  
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r54     r39:1   0x0            0x04000584           {A@1,$12} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.1)  goto (8|M0)                          L12280                  L12280                
L11144:
(W)     mul (1|M0)               acc0.0<1>:ud  r58.6<0;1,0>:ud   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r91.0<1>:ud   r58.6<0;1,0>:ud   r5.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r126.4<0;1,0>:ud  0x3:uw             
(W)     mov (1|M0)               r90.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r126.5<1>:d   r91.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shl (1|M0)               r127.1<1>:d   r90.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r127.0<1>:ud  r90.0<0;1,0>:ud   30:w              
        sync.nop                             null                             {Compacted,$3.dst}
        sync.nop                             null                             {Compacted,$10.src}
        addc (8|M0)              r80.0<1>:ud   r60.0<1;1,0>:ud   r127.1<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r126.5<1>:d   r126.5<0;1,0>:d   r127.0<0;1,0>:d  {I@2}
        mov (8|M0)               r127.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$12.src}
        add3 (8|M0)              r54.1<2>:ud   r127.0<1;0>:ud    r57.0<1;0>:ud     r126.5<0>:ud     {I@1}
        mov (8|M0)               r54.0<2>:d    r80.0<1;1,0>:d                  
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r54     r40:1   0x0            0x04000584           {A@1,$2} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.0) goto (8|M0)                          L12280                  L12280                
L11352:
(W)     mul (1|M0)               acc0.0<1>:ud  r58.7<0;1,0>:ud   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r89.0<1>:ud   r58.7<0;1,0>:ud   r5.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r126.4<0;1,0>:d   4:w              
(W)     mov (1|M0)               r88.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r126.5<1>:d   r89.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shl (1|M0)               r127.0<1>:d   r88.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r126.6<1>:ud  r88.0<0;1,0>:ud   30:w              
        addc (8|M0)              r79.0<1>:ud   r60.0<1;1,0>:ud   r127.0<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r126.5<1>:d   r126.5<0;1,0>:d   r126.6<0;1,0>:d  {I@2}
        mov (8|M0)               r127.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$2.src}
        add3 (8|M0)              r54.1<2>:ud   r127.0<1;0>:ud    r57.0<1;0>:ud     r126.5<0>:ud     {I@1}
        mov (8|M0)               r54.0<2>:d    r79.0<1;1,0>:d                  
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r54     r41:1   0x0            0x04000584           {A@1,$1} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.0)  goto (8|M0)                          L12280                  L12280                
L11544:
(W)     mul (1|M0)               acc0.0<1>:ud  r58.0<0;1,0>:ud   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r87.0<1>:ud   r58.0<0;1,0>:ud   r5.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r126.4<0;1,0>:ud  0x5:uw             
(W)     mov (1|M0)               r86.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r126.5<1>:d   r87.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shl (1|M0)               r127.1<1>:d   r86.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r127.0<1>:ud  r86.0<0;1,0>:ud   30:w              
        addc (8|M0)              r78.0<1>:ud   r60.0<1;1,0>:ud   r127.1<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r126.5<1>:d   r126.5<0;1,0>:d   r127.0<0;1,0>:d  {I@2}
        mov (8|M0)               r127.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$1.src}
        add3 (8|M0)              r54.1<2>:ud   r127.0<1;0>:ud    r57.0<1;0>:ud     r126.5<0>:ud     {I@1}
        mov (8|M0)               r54.0<2>:d    r78.0<1;1,0>:d                  
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r54     r42:1   0x0            0x04000584           {A@1,$10} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L12280                  L12280                
L11736:
(W)     mul (1|M0)               acc0.0<1>:ud  r58.1<0;1,0>:ud   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r85.0<1>:ud   r58.1<0;1,0>:ud   r5.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r126.4<0;1,0>:d   6:w              
(W)     mov (1|M0)               r84.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r126.5<1>:d   r85.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shl (1|M0)               r127.0<1>:d   r84.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r126.6<1>:ud  r84.0<0;1,0>:ud   30:w              
        addc (8|M0)              r61.0<1>:ud   r60.0<1;1,0>:ud   r127.0<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r126.5<1>:d   r126.5<0;1,0>:d   r126.6<0;1,0>:d  {I@2}
        mov (8|M0)               r127.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$10.src}
        add3 (8|M0)              r54.1<2>:ud   r127.0<1;0>:ud    r57.0<1;0>:ud     r126.5<0>:ud     {I@1}
        mov (8|M0)               r54.0<2>:d    r61.0<1;1,0>:d                  
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r54     r43:1   0x0            0x04000584           {A@1,$3} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.0)  goto (8|M0)                          L12280                  L12280                
L11928:
(W)     mul (1|M0)               acc0.0<1>:ud  r58.2<0;1,0>:ud   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r83.0<1>:ud   r58.2<0;1,0>:ud   r5.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r126.4<0;1,0>:ud  0x7:uw             
(W)     mov (1|M0)               r82.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r126.5<1>:d   r83.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shl (1|M0)               r127.1<1>:d   r82.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r127.0<1>:ud  r82.0<0;1,0>:ud   30:w              
        addc (8|M0)              r125.0<1>:ud  r60.0<1;1,0>:ud   r127.1<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r126.5<1>:d   r126.5<0;1,0>:d   r127.0<0;1,0>:d  {I@2}
        mov (8|M0)               r127.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$3.src}
        add3 (8|M0)              r54.1<2>:ud   r127.0<1;0>:ud    r57.0<1;0>:ud     r126.5<0>:ud     {I@1}
        mov (8|M0)               r54.0<2>:d    r125.0<1;1,0>:d                 
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r54     r44:1   0x0            0x04000584           {A@1,$5} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L12280                  L12280                
L12120:
(W)     mul (1|M0)               acc0.0<1>:ud  r58.3<0;1,0>:ud   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r81.0<1>:ud   r58.3<0;1,0>:ud   r5.5<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r80.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r126.5<1>:d   r81.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shl (1|M0)               r126.7<1>:d   r80.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r126.6<1>:ud  r80.0<0;1,0>:ud   30:w              
        addc (8|M0)              r124.0<1>:ud  r60.0<1;1,0>:ud   r126.7<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r127.0<1>:d   r126.5<0;1,0>:d   r126.6<0;1,0>:d  {I@2}
        mov (8|M0)               r60.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$5.src}
        add3 (8|M0)              r54.1<2>:ud   r60.0<1;0>:ud     r57.0<1;0>:ud     r127.0<0>:ud     {I@1}
        mov (8|M0)               r54.0<2>:d    r124.0<1;1,0>:d                 
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r54     r45:1   0x0            0x04000584           {A@1,$15} // wr:2+1, rd:0; store.ugm.d32.a64
L12280:
        join (8|M0)                          L13856                                
L12296:
        sync.allwr                           ($3,$5)                
        sync.nop                             null                             {Compacted,$10.src}
// send: reload spilled state from scratch.
(W)     send.dc0 (16|M0)         r80      r2      null:0  0x0            0x022C1000           {$4} // wr:1h+0, rd:2; hword scratch block read x2
(W)     mov (1|M0)               r126.5<1>:d   r5.2<0;1,0>:d                   
(W)     or (1|M0)                r126.0<1>:d   r126.2<0;1,0>:d   r126.0<0;1,0>:d  {Compacted}
(W)     add (1|M0)               r127.0<1>:d   r80.0<0;1,0>:d    r81.0<0;1,0>:d   {Compacted,$4.dst}
(W)     or (1|M0)                r127.0<1>:d   r127.0<0;1,0>:d   8:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$9.src}
        add (8|M0)               r38.0<1>:d    r127.0<0;1,0>:d   r59.0<1;1,0>:d   {Compacted,I@1}
(W)     mov (1|M0)               r127.0<1>:d   r5.3<0;1,0>:d                   
        shl (8|M0)               r114.0<1>:d   r38.0<1;1,0>:d    2:w               {Compacted,I@2}
        shr (8|M0)               r117.0<1>:ud  r38.0<1;1,0>:ud   30:w              
        sync.nop                             null                             {Compacted,$6.src}
        addc (8|M0)              r42.0<1>:ud   r114.0<1;1,0>:ud  r126.5<0;1,0>:ud {AccWrEn,Compacted,I@2}
        sync.nop                             null                             {Compacted,$12.src}
        add3 (8|M0)              r39.0<1>:ud   acc0.0<1;0>:ud    r117.0<1;0>:ud    r127.0<0>:ud     {I@2}
        addc (8|M0)              r119.0<1>:ud  r42.0<1;1,0>:ud   r126.1<0;1,0>:ud {AccWrEn,Compacted,I@2}
        mov (8|M0)               r118.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted,$8.src}
        sync.allrd                           ($1,$2)                
        add3 (8|M0)              r40.1<2>:ud   r118.0<1;0>:ud    r39.0<1;0>:ud     r126.0<0>:ud     {I@1}
        mov (8|M0)               r40.0<2>:d    r119.0<1;1,0>:d                 
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r40     r46:1   0x0            0x04000584           {A@1,$6} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L13856                  L13936                
L12568:
(W)     mul (1|M0)               acc0.0<1>:ud  r58.5<0;1,0>:ud   r5.10<0;1,0>:uw 
        sync.nop                             null                             {Compacted,$5.src}
(W)     mach (1|M0)              r44.0<1>:ud   r58.5<0;1,0>:ud   r5.5<0;1,0>:ud   {AccWrEn,$13.src}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r126.4<0;1,0>:d   2:w              
(W)     mov (1|M0)               r43.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$3.src}
(W)     shl (1|M0)               r126.0<1>:d   r44.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shl (1|M0)               r127.1<1>:d   r43.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r127.0<1>:ud  r43.0<0;1,0>:ud   30:w              
        addc (8|M0)              r116.0<1>:ud  r42.0<1;1,0>:ud   r127.1<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r126.0<1>:d   r126.0<0;1,0>:d   r127.0<0;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r127.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$6.src}
        add3 (8|M0)              r40.1<2>:ud   r127.0<1;0>:ud    r39.0<1;0>:ud     r126.0<0>:ud     {I@1}
        mov (8|M0)               r40.0<2>:d    r116.0<1;1,0>:d                 
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r40     r47:1   0x0            0x04000584           {A@1,$8} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.1)  goto (8|M0)                          L13856                  L13936                
L12760:
(W)     mul (1|M0)               acc0.0<1>:ud  r58.6<0;1,0>:ud   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r41.0<1>:ud   r58.6<0;1,0>:ud   r5.5<0;1,0>:ud   {AccWrEn,$8.src}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r126.4<0;1,0>:ud  0x3:uw             
(W)     mov (1|M0)               r40.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r126.0<1>:d   r41.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shl (1|M0)               r127.0<1>:d   r40.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r126.1<1>:ud  r40.0<0;1,0>:ud   30:w              
        addc (8|M0)              r115.0<1>:ud  r42.0<1;1,0>:ud   r127.0<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r126.0<1>:d   r126.0<0;1,0>:d   r126.1<0;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r127.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r40.1<2>:ud   r127.0<1;0>:ud    r39.0<1;0>:ud     r126.0<0>:ud     {I@1}
        mov (8|M0)               r40.0<2>:d    r115.0<1;1,0>:d                 
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r40     r48:1   0x0            0x04000584           {A@1,$7} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.0) goto (8|M0)                          L13856                  L13936                
L12936:
(W)     mul (1|M0)               acc0.0<1>:ud  r58.7<0;1,0>:ud   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r125.0<1>:ud  r58.7<0;1,0>:ud   r5.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r126.4<0;1,0>:d   4:w              
(W)     mov (1|M0)               r124.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r126.0<1>:d   r125.0<0;1,0>:d   2:w               {Compacted,I@3}
(W)     shl (1|M0)               r58.5<1>:d    r124.0<0;1,0>:d   2:w               {Compacted,I@2}
(W)     shr (1|M0)               r58.4<1>:ud   r124.0<0;1,0>:ud  30:w              
        addc (8|M0)              r113.0<1>:ud  r42.0<1;1,0>:ud   r58.5<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r127.0<1>:d   r126.0<0;1,0>:d   r58.4<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r59.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$7.src}
        add3 (8|M0)              r40.1<2>:ud   r59.0<1;0>:ud     r39.0<1;0>:ud     r127.0<0>:ud     {I@1}
        mov (8|M0)               r40.0<2>:d    r113.0<1;1,0>:d                 
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r40     r49:1   0x0            0x04000584           {A@1,$11} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.1)  goto (8|M0)                          L13856                  L13936                
L13120:
(W)     mul (1|M0)               acc0.0<1>:ud  r58.0<0;1,0>:ud   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r123.0<1>:ud  r58.0<0;1,0>:ud   r5.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r126.4<0;1,0>:ud  0x5:uw             
(W)     mov (1|M0)               r122.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r58.4<1>:d    r123.0<0;1,0>:d   2:w               {Compacted,I@3}
(W)     shl (1|M0)               r126.0<1>:d   r122.0<0;1,0>:d   2:w               {Compacted,I@2}
(W)     shr (1|M0)               r127.0<1>:ud  r122.0<0;1,0>:ud  30:w              
        addc (8|M0)              r112.0<1>:ud  r42.0<1;1,0>:ud   r126.0<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r58.4<1>:d    r58.4<0;1,0>:d    r127.0<0;1,0>:d  {I@2}
        mov (8|M0)               r127.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$11.src}
        add3 (8|M0)              r40.1<2>:ud   r127.0<1;0>:ud    r39.0<1;0>:ud     r58.4<0>:ud      {I@1}
        mov (8|M0)               r40.0<2>:d    r112.0<1;1,0>:d                 
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r40     r50:1   0x0            0x04000584           {A@1,$14} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L13856                  L13936                
L13312:
(W)     mul (1|M0)               acc0.0<1>:ud  r58.1<0;1,0>:ud   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r121.0<1>:ud  r58.1<0;1,0>:ud   r5.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r126.4<0;1,0>:d   6:w              
(W)     mov (1|M0)               r120.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r126.0<1>:d   r121.0<0;1,0>:d   2:w               {Compacted,I@3}
(W)     shl (1|M0)               r126.2<1>:d   r120.0<0;1,0>:d   2:w               {Compacted,I@2}
(W)     shr (1|M0)               r126.1<1>:ud  r120.0<0;1,0>:ud  30:w              
        addc (8|M0)              r111.0<1>:ud  r42.0<1;1,0>:ud   r126.2<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r58.4<1>:d    r126.0<0;1,0>:d   r126.1<0;1,0>:d  {I@2}
        mov (8|M0)               r59.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$14.src}
        add3 (8|M0)              r40.1<2>:ud   r59.0<1;0>:ud     r39.0<1;0>:ud     r58.4<0>:ud      {I@1}
        mov (8|M0)               r40.0<2>:d    r111.0<1;1,0>:d                 
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r40     r51:1   0x0            0x04000584           {A@1,$13} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.1)  goto (8|M0)                          L13856                  L13936                
L13504:
(W)     mul (1|M0)               acc0.0<1>:ud  r58.2<0;1,0>:ud   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r119.0<1>:ud  r58.2<0;1,0>:ud   r5.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r126.4<0;1,0>:ud  0x7:uw             
(W)     mov (1|M0)               r118.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r58.4<1>:d    r119.0<0;1,0>:d   2:w               {Compacted,I@3}
(W)     shl (1|M0)               r127.0<1>:d   r118.0<0;1,0>:d   2:w               {Compacted,I@2}
(W)     shr (1|M0)               r58.5<1>:ud   r118.0<0;1,0>:ud  30:w              
        addc (8|M0)              r110.0<1>:ud  r42.0<1;1,0>:ud   r127.0<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r126.0<1>:d   r58.4<0;1,0>:d    r58.5<0;1,0>:d   {I@2}
        mov (8|M0)               r127.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M0)              r40.1<2>:ud   r127.0<1;0>:ud    r39.0<1;0>:ud     r126.0<0>:ud     {I@1}
        mov (8|M0)               r40.0<2>:d    r110.0<1;1,0>:d                 
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r40     r52:1   0x0            0x04000584           {A@1,$0} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.0) goto (8|M0)                          L13856                  L13936                
L13696:
(W)     mul (1|M0)               acc0.0<1>:ud  r58.3<0;1,0>:ud   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r112.0<1>:ud  r58.3<0;1,0>:ud   r5.5<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r111.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r126.0<1>:d   r112.0<0;1,0>:d   2:w               {Compacted,I@2}
(W)     shl (1|M0)               r127.0<1>:d   r111.0<0;1,0>:d   2:w               {Compacted,I@2}
(W)     shr (1|M0)               r126.1<1>:ud  r111.0<0;1,0>:ud  30:w              
        addc (8|M0)              r101.0<1>:ud  r42.0<1;1,0>:ud   r127.0<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r126.0<1>:d   r126.0<0;1,0>:d   r126.1<0;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r127.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r86.1<2>:ud   r127.0<1;0>:ud    r39.0<1;0>:ud     r126.0<0>:ud     {I@1}
        mov (8|M0)               r86.0<2>:d    r101.0<1;1,0>:d                 
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r86     r53:1   0x0            0x04000584           {A@1,$9} // wr:2+1, rd:0; store.ugm.d32.a64
        goto (8|M0)                          L13856                  L13936                
L13856:
        join (8|M0)                          L13936                                
L13872:
        sync.allwr                           ($7,$11)                
// send: reload spilled state from scratch.
(W)     send.dc0 (16|M0)         r78      r2      null:0  0x0            0x022C1000           {$12} // wr:1h+0, rd:2; hword scratch block read x2
(W)     add (1|M0)               r127.0<1>:d   r78.0<0;1,0>:d    r79.0<0;1,0>:d   {Compacted,$12.dst}
(W)     or (1|M0)                r126.0<1>:d   r127.0<0;1,0>:d   8:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$9.src}
        add (8|M0)               r38.0<1>:d    r126.0<0;1,0>:d   r59.0<1;1,0>:d   {Compacted,I@1}
L13936:
        join (8|M0)                          L24120                                
L13952:
// send: reload spilled state from scratch.
(W)     send.dc0 (16|M0)         r84      r2      null:0  0x0            0x021C0002           {$2} // wr:1h+0, rd:1; hword scratch block read x1
(W)     shr (1|M0)               r126.0<1>:ud  r84.0<0;1,0>:ud   3:w               {$2.dst}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r126.0<0;1,0>:d   1:w               {I@1}
(f1.1)  goto (8|M0)                          L24120                  L24120                
L14016:
        addc (8|M0)              r98.0<1>:ud   r4.0<1;1,0>:ud    0x20:ud              {AccWrEn,Compacted}
        sync.nop                             null                             {Compacted,$9.src}
// send: reload spilled state from scratch.
(W)     send.dc0 (16|M0)         r53      r2      null:0  0x0            0x021C000B           {$1} // wr:1h+0, rd:1; hword scratch block read x1
        mov (8|M0)               r84.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r81.0<1>:d    r126.3<0;1,0>:d   8:w               {Compacted,$5.dst}
        add (8|M0)               r122.1<2>:ud  r84.0<1;1,0>:ud   r3.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r122.0<2>:d   r98.0<1;1,0>:d                  
// send: load the token tile's list ids order[tile * 8 + lane].
        send.ugm (8|M0)          r117     r122    null:0  0x0            0x04100580           {A@1,$10} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r53.0<0;1,0>:d    r81.0<0;1,0>:d   {$1.dst}
        sync.nop                             null                             {Compacted,$10.dst}
(W)     mov (4|M0)               r39.4<1>:d    r117.0<1;1,0>:d                  {$12.src}
(W)     mov (4|M0)               r126.4<1>:f   r117.4<1;1,0>:f                 
(f1.0)  goto (8|M0)                          L17288                  L17288                
L14176:
        sync.nop                             null                             {Compacted,$10.src}
(W)     mov (1|M0)               r42.2<1>:f    r5.2<0;1,0>:f                    {$6.src}
        shl (8|M0)               r99.0<1>:d    r56.0<1;1,0>:d    2:w               {Compacted}
(W)     mov (1|M0)               r42.1<1>:d    r5.3<0;1,0>:d                   
        shr (8|M0)               r100.0<1>:ud  r56.0<1;1,0>:ud   30:w              
        sync.allrd                           ($5,$13)                
        addc (8|M0)              r44.0<1>:ud   r99.0<1;1,0>:ud   r42.2<0;1,0>:ud  {AccWrEn,Compacted,A@1}
(W)     mov (8|M0)               r52.0<1>:f    r53.0<1;1,0>:f                   {Compacted,$0.src}
        sync.nop                             null                             {Compacted,$3.src}
        add3 (8|M0)              r43.0<1>:ud   acc0.0<1;0>:ud    r100.0<1;0>:ud    r42.1<0>:ud      {I@2}
(W)     mul (1|M0)               acc0.0<1>:ud  r39.4<0;1,0>:ud   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r102.0<1>:ud  r39.4<0;1,0>:ud   r5.5<0;1,0>:ud   {AccWrEn,$1.src}
(W)     add3 (1|M0)              r39.0<1>:d    r52.0<0;0>:d      -r126.3<0;0>:d    -8:w               {F@1}
(W)     mov (1|M0)               r101.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r42.4<1>:ud   r101.0<0;1,0>:ud                 {I@1}
(W)     shl (1|M0)               r83.0<1>:d    r102.0<0;1,0>:d   2:w               {Compacted}
(W)     shl (1|M0)               r42.3<1>:d    r42.4<0;1,0>:d    2:w               {I@2}
(W)     shr (1|M0)               r83.1<1>:ud   r42.4<0;1,0>:ud   30:w              
        addc (8|M0)              r104.0<1>:ud  r44.0<1;1,0>:ud   r42.3<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r39.0<0;1,0>:ud   0x1:uw             
(W)     or (1|M0)                r42.0<1>:d    r83.0<0;1,0>:d    r83.1<0;1,0>:d   {Compacted,I@3}
        mov (8|M0)               r82.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($1,$2,$6,$7,$8,$11,$14)                
        add3 (8|M0)              r40.1<2>:ud   r82.0<1;0>:ud     r43.0<1;0>:ud     r42.0<0>:ud      {I@1}
        mov (8|M0)               r40.0<2>:d    r104.0<1;1,0>:d                 
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r40     r30:1   0x0            0x04000584           {A@1,$12} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.1)  goto (8|M0)                          L14680                  L14680                
L14528:
        addc (8|M0)              r118.0<1>:ud  r42.4<0;1,0>:ud   r38.0<1;1,0>:ud  {AccWrEn,Compacted,$8.src}
        add (8|M0)               r96.0<1>:ud   acc0.0<1;1,0>:ud  r102.0<0;1,0>:ud {$3.src}
        shl (8|M0)               r93.0<1>:d    r118.0<1;1,0>:d   2:w               {Compacted,I@2}
        shr (8|M0)               r118.0<1>:ud  r118.0<1;1,0>:ud  30:w              
        shl (8|M0)               r96.0<1>:d    r96.0<1;1,0>:d    2:w               {Compacted,I@3}
        addc (8|M0)              r97.0<1>:ud   r93.0<1;1,0>:ud   r42.2<0;1,0>:ud  {AccWrEn,Compacted,I@3}
        or (8|M0)                r96.0<1>:d    r96.0<1;1,0>:d    r118.0<1;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r81.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$12.src}
        add3 (8|M0)              r40.1<2>:ud   r81.0<1;0>:ud     r96.0<1;0>:ud     r42.1<0>:ud      {I@1}
        mov (8|M0)               r40.0<2>:d    r97.0<1;1,0>:d                  
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r40     r22:1   0x0            0x04000584           {A@1,$3} // wr:2+1, rd:0; store.ugm.d32.a64
        goto (8|M0)                          L14680                  L17288                
L14680:
        join (8|M0)                          L17288                                
L14696:
(W)     mul (1|M0)               acc0.0<1>:ud  r39.5<0;1,0>:ud   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r115.0<1>:ud  r39.5<0;1,0>:ud   r5.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r39.0<0;1,0>:d    2:w              
(W)     mov (1|M0)               r114.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$3.dst}
        sync.nop                             null                             {Compacted,$10.src}
(W)     shl (1|M0)               r80.0<1>:d    r115.0<0;1,0>:d   2:w               {Compacted,I@3}
(W)     shl (1|M0)               r42.5<1>:d    r114.0<0;1,0>:d   2:w               {Compacted,I@2}
(W)     shr (1|M0)               r84.0<1>:ud   r114.0<0;1,0>:ud  30:w              
        addc (8|M0)              r103.0<1>:ud  r44.0<1;1,0>:ud   r42.5<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r42.4<1>:d    r80.0<0;1,0>:d    r84.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r79.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$11.dst}
        sync.nop                             null                             {Compacted,$12.src}
        add3 (8|M0)              r40.1<2>:ud   r79.0<1;0>:ud     r43.0<1;0>:ud     r42.4<0>:ud      {I@1}
        mov (8|M0)               r40.0<2>:d    r103.0<1;1,0>:d                 
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r40     r31:1   0x0            0x04000584           {A@1,$5} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.0)  goto (8|M0)                          L15992                  L15992                
L14896:
(W)     mul (1|M0)               acc0.0<1>:ud  r39.6<0;1,0>:ud   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r58.0<1>:ud   r39.6<0;1,0>:ud   r5.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r39.0<0;1,0>:ud   0x3:uw             
(W)     mov (1|M0)               r57.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$7.dst}
(W)     shl (1|M0)               r78.0<1>:d    r58.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shl (1|M0)               r93.0<1>:d    r57.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r90.0<1>:ud   r57.0<0;1,0>:ud   30:w              
        addc (8|M0)              r109.0<1>:ud  r44.0<1;1,0>:ud   r93.0<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r92.0<1>:d    r78.0<0;1,0>:d    r90.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r61.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$5.src}
        add3 (8|M0)              r40.1<2>:ud   r61.0<1;0>:ud     r43.0<1;0>:ud     r92.0<0>:ud      {I@1}
        mov (8|M0)               r40.0<2>:d    r109.0<1;1,0>:d                 
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r40     r32:1   0x0            0x04000584           {A@1,$15} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.0) goto (8|M0)                          L15992                  L15992                
L15088:
(W)     mul (1|M0)               acc0.0<1>:ud  r39.7<0;1,0>:ud   r5.10<0;1,0>:uw 
        sync.nop                             null                             {Compacted,$15.src}
(W)     mach (1|M0)              r54.0<1>:ud   r39.7<0;1,0>:ud   r5.5<0;1,0>:ud   {AccWrEn,$9.src}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r39.0<0;1,0>:d    4:w              
(W)     mov (1|M0)               r53.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r60.0<1>:d    r54.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shl (1|M0)               r91.0<1>:d    r53.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r89.0<1>:ud   r53.0<0;1,0>:ud   30:w              
        addc (8|M0)              r108.0<1>:ud  r44.0<1;1,0>:ud   r91.0<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r90.0<1>:d    r60.0<0;1,0>:d    r89.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r59.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r40.1<2>:ud   r59.0<1;0>:ud     r43.0<1;0>:ud     r90.0<0>:ud      {I@1}
        mov (8|M0)               r40.0<2>:d    r108.0<1;1,0>:d                 
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r40     r33:1   0x0            0x04000584           {A@1,$4} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.1)  goto (8|M0)                          L15992                  L15992                
L15272:
(W)     mul (1|M0)               acc0.0<1>:ud  r126.4<0;1,0>:ud  r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r52.0<1>:ud   r126.4<0;1,0>:ud  r5.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r39.0<0;1,0>:ud   0x5:uw             
(W)     mov (1|M0)               r51.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r58.0<1>:d    r52.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shl (1|M0)               r89.0<1>:d    r51.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r88.0<1>:ud   r51.0<0;1,0>:ud   30:w              
        addc (8|M0)              r107.0<1>:ud  r44.0<1;1,0>:ud   r89.0<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r88.0<1>:d    r58.0<0;1,0>:d    r88.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r57.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
        add3 (8|M0)              r40.1<2>:ud   r57.0<1;0>:ud     r43.0<1;0>:ud     r88.0<0>:ud      {I@1}
        mov (8|M0)               r40.0<2>:d    r107.0<1;1,0>:d                 
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r40     r34:1   0x0            0x04000584           {A@1,$6} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L15992                  L15992                
L15456:
(W)     mul (1|M0)               acc0.0<1>:ud  r126.5<0;1,0>:ud  r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r50.0<1>:ud   r126.5<0;1,0>:ud  r5.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r39.0<0;1,0>:d    6:w              
(W)     mov (1|M0)               r49.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r55.0<1>:d    r50.0<0;1,0>:d    2:w               {Compacted,I@3}
        sync.nop                             null                             {Compacted,$7.src}
(W)     shl (1|M0)               r87.1<1>:d    r49.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r87.0<1>:ud   r49.0<0;1,0>:ud   30:w              
        addc (8|M0)              r106.0<1>:ud  r44.0<1;1,0>:ud   r87.1<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r55.0<1>:d    r55.0<0;1,0>:d    r87.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r54.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$6.src}
        add3 (8|M0)              r40.1<2>:ud   r54.0<1;0>:ud     r43.0<1;0>:ud     r55.0<0>:ud      {I@1}
        mov (8|M0)               r40.0<2>:d    r106.0<1;1,0>:d                 
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r40     r35:1   0x0            0x04000584           {A@1,$8} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.0)  goto (8|M0)                          L15992                  L15992                
L15648:
(W)     mul (1|M0)               acc0.0<1>:ud  r126.6<0;1,0>:ud  r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r48.0<1>:ud   r126.6<0;1,0>:ud  r5.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r39.0<0;1,0>:ud   0x7:uw             
(W)     mov (1|M0)               r47.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r53.0<1>:d    r48.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shl (1|M0)               r53.1<1>:d    r47.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r86.0<1>:ud   r47.0<0;1,0>:ud   30:w              
        sync.nop                             null                             {Compacted,$0.src}
        addc (8|M0)              r105.0<1>:ud  r44.0<1;1,0>:ud   r53.1<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r45.0<1>:d    r53.0<0;1,0>:d    r86.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r52.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$8.src}
        add3 (8|M0)              r40.1<2>:ud   r52.0<1;0>:ud     r43.0<1;0>:ud     r45.0<0>:ud      {I@1}
        mov (8|M0)               r40.0<2>:d    r105.0<1;1,0>:d                 
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r40     r36:1   0x0            0x04000584           {A@1,$7} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L15992                  L15992                
L15840:
(W)     mul (1|M0)               acc0.0<1>:ud  r126.7<0;1,0>:ud  r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r46.0<1>:ud   r126.7<0;1,0>:ud  r5.5<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r45.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r51.0<1>:d    r46.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shl (1|M0)               r42.6<1>:d    r45.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r85.0<1>:ud   r45.0<0;1,0>:ud   30:w               {$11.src}
        addc (8|M0)              r102.0<1>:ud  r44.0<1;1,0>:ud   r42.6<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r127.0<1>:d   r51.0<0;1,0>:d    r85.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r50.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$7.src}
        add3 (8|M0)              r40.1<2>:ud   r50.0<1;0>:ud     r43.0<1;0>:ud     r127.0<0>:ud     {I@1}
        mov (8|M0)               r40.0<2>:d    r102.0<1;1,0>:d                 
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r40     r37:1   0x0            0x04000584           {A@1,$11} // wr:2+1, rd:0; store.ugm.d32.a64
L15992:
        join (8|M0)                          L17288                                
L16008:
        shl (8|M0)               r94.0<1>:d    r38.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r96.0<1>:ud   r38.0<1;1,0>:ud   30:w              
        addc (8|M0)              r53.0<1>:ud   r94.0<1;1,0>:ud   r42.2<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        sync.allrd                           ($9,$15)                
        add3 (8|M0)              r54.0<1>:ud   acc0.0<1;0>:ud    r96.0<1;0>:ud     r42.1<0>:ud      {I@2}
        addc (8|M0)              r95.0<1>:ud   r53.0<1;1,0>:ud   r42.3<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r49.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r92.0<1>:ud   r53.0<1;1,0>:ud   r42.5<0;1,0>:ud  {AccWrEn,Compacted}
        add3 (8|M0)              r58.1<2>:ud   r49.0<1;0>:ud     r54.0<1;0>:ud     r42.0<0>:ud      {I@2}
        mov (8|M0)               r48.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r58.0<2>:d    r95.0<1;1,0>:d                  
        sync.allrd                           ($4,$5,$6,$7,$8,$11)                
        add3 (8|M0)              r40.1<2>:ud   r48.0<1;0>:ud     r54.0<1;0>:ud     r42.4<0>:ud      {I@2}
        mov (8|M0)               r40.0<2>:d    r92.0<1;1,0>:d                  
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r58     r22:1   0x0            0x04000584           {A@3,$14} // wr:2+1, rd:0; store.ugm.d32.a64
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r40     r23:1   0x0            0x04000584           {A@1,$13} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.0)  goto (8|M0)                          L17288                  L17288                
L16232:
(W)     mul (1|M0)               acc0.0<1>:ud  r39.6<0;1,0>:ud   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r89.0<1>:ud   r39.6<0;1,0>:ud   r5.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r39.0<0;1,0>:ud   0x3:uw             
(W)     mov (1|M0)               r88.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r47.0<1>:d    r89.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shl (1|M0)               r80.0<1>:d    r88.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r78.0<1>:ud   r88.0<0;1,0>:ud   30:w               {$7.dst}
        addc (8|M0)              r91.0<1>:ud   r53.0<1;1,0>:ud   r80.0<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r79.0<1>:d    r47.0<0;1,0>:d    r78.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r46.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r36.1<2>:ud   r46.0<1;0>:ud     r54.0<1;0>:ud     r79.0<0>:ud      {I@1}
        mov (8|M0)               r36.0<2>:d    r91.0<1;1,0>:d                  
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r36     r24:1   0x0            0x04000584           {A@1,$0} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L17288                  L17288                
L16408:
(W)     mul (1|M0)               acc0.0<1>:ud  r39.7<0;1,0>:ud   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r85.0<1>:ud   r39.7<0;1,0>:ud   r5.5<0;1,0>:ud   {AccWrEn,$11.src}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r39.0<0;1,0>:d    4:w              
(W)     mov (1|M0)               r84.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r45.0<1>:d    r85.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shl (1|M0)               r61.0<1>:d    r84.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r50.0<1>:ud   r84.0<0;1,0>:ud   30:w              
        addc (8|M0)              r90.0<1>:ud   r53.0<1;1,0>:ud   r61.0<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r60.0<1>:d    r45.0<0;1,0>:d    r50.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r44.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r34.1<2>:ud   r44.0<1;0>:ud     r54.0<1;0>:ud     r60.0<0>:ud      {I@1}
        mov (8|M0)               r34.0<2>:d    r90.0<1;1,0>:d                  
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r34     r25:1   0x0            0x04000584           {A@1,$9} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.1)  goto (8|M0)                          L17288                  L17288                
L16584:
(W)     mul (1|M0)               acc0.0<1>:ud  r126.4<0;1,0>:ud  r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r83.0<1>:ud   r126.4<0;1,0>:ud  r5.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r39.0<0;1,0>:ud   0x5:uw             
(W)     mov (1|M0)               r82.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r43.0<1>:d    r83.0<0;1,0>:d    2:w               {Compacted,I@3}
        sync.nop                             null                             {Compacted,$14.src}
(W)     shl (1|M0)               r59.0<1>:d    r82.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r49.0<1>:ud   r82.0<0;1,0>:ud   30:w              
        addc (8|M0)              r89.0<1>:ud   r53.0<1;1,0>:ud   r59.0<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r58.0<1>:d    r43.0<0;1,0>:d    r49.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r42.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r32.1<2>:ud   r42.0<1;0>:ud     r54.0<1;0>:ud     r58.0<0>:ud      {I@1}
        mov (8|M0)               r32.0<2>:d    r89.0<1;1,0>:d                  
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r32     r26:1   0x0            0x04000584           {A@1,$2} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.0) goto (8|M0)                          L17288                  L17288                
L16768:
(W)     mul (1|M0)               acc0.0<1>:ud  r126.5<0;1,0>:ud  r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r81.0<1>:ud   r126.5<0;1,0>:ud  r5.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r39.0<0;1,0>:d    6:w              
(W)     mov (1|M0)               r80.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$13.src}
(W)     shl (1|M0)               r41.0<1>:d    r81.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shl (1|M0)               r57.0<1>:d    r80.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r48.0<1>:ud   r80.0<0;1,0>:ud   30:w              
        addc (8|M0)              r88.0<1>:ud   r53.0<1;1,0>:ud   r57.0<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r55.0<1>:d    r41.0<0;1,0>:d    r48.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r40.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r30.1<2>:ud   r40.0<1;0>:ud     r54.0<1;0>:ud     r55.0<0>:ud      {I@1}
        mov (8|M0)               r30.0<2>:d    r88.0<1;1,0>:d                  
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r30     r27:1   0x0            0x04000584           {A@1,$1} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.1)  goto (8|M0)                          L17288                  L17288                
L16952:
(W)     mul (1|M0)               acc0.0<1>:ud  r126.6<0;1,0>:ud  r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r79.0<1>:ud   r126.6<0;1,0>:ud  r5.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r39.0<0;1,0>:ud   0x7:uw             
(W)     mov (1|M0)               r78.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r39.1<1>:d    r79.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shl (1|M0)               r52.0<1>:d    r78.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r47.0<1>:ud   r78.0<0;1,0>:ud   30:w              
        sync.nop                             null                             {Compacted,$7.src}
        addc (8|M0)              r87.0<1>:ud   r53.0<1;1,0>:ud   r52.0<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r51.0<1>:d    r39.1<0;1,0>:d    r47.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r127.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r124.1<2>:ud  r127.0<1;0>:ud    r54.0<1;0>:ud     r51.0<0>:ud      {I@1}
        mov (8|M0)               r124.0<2>:d   r87.0<1;1,0>:d                  
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r124    r28:1   0x0            0x04000584           {A@1,$10} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L17288                  L17288                
L17136:
(W)     mul (1|M0)               acc0.0<1>:ud  r126.7<0;1,0>:ud  r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r58.0<1>:ud   r126.7<0;1,0>:ud  r5.5<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r57.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r126.0<1>:d   r58.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shl (1|M0)               r127.0<1>:d   r57.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r126.1<1>:ud  r57.0<0;1,0>:ud   30:w              
        addc (8|M0)              r58.0<1>:ud   r53.0<1;1,0>:ud   r127.0<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r126.0<1>:d   r126.0<0;1,0>:d   r126.1<0;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r52.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$8.src}
        add3 (8|M0)              r118.1<2>:ud  r52.0<1;0>:ud     r54.0<1;0>:ud     r126.0<0>:ud     {I@1}
        mov (8|M0)               r118.0<2>:d   r58.0<1;1,0>:d                  
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r118    r29:1   0x0            0x04000584           {A@1,$12} // wr:2+1, rd:0; store.ugm.d32.a64
L17288:
        join (8|M0)                          L24120                                
L17304:
        sync.nop                             null                             {Compacted,$13.src}
// send: reload spilled state from scratch.
(W)     send.dc0 (16|M0)         r51      r2      null:0  0x0            0x021C000B           {$3} // wr:1h+0, rd:1; hword scratch block read x1
(W)     add3 (1|M0)              r127.0<1>:d   r51.0<0;0>:d      -r126.3<0;0>:d    7:w               {$3.dst}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r127.0<0;1,0>:ud  0x17:uw              {I@1}
(~f0.1) goto (8|M0)                          L24120                  L24120                
L17376:
        addc (8|M0)              r39.0<1>:ud   r4.0<1;1,0>:ud    0x40:ud              {AccWrEn,Compacted}
        sync.nop                             null                             {Compacted,$14.src}
// send: reload spilled state from scratch.
(W)     send.dc0 (16|M0)         r50      r2      null:0  0x0            0x021C000B           {$5} // wr:1h+0, rd:1; hword scratch block read x1
        mov (8|M0)               r51.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
(W)     add (1|M0)               r34.0<1>:d    r126.3<0;1,0>:d   16:w               {Compacted,$6.src}
        add (8|M0)               r100.1<2>:ud  r51.0<1;1,0>:ud   r3.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r100.0<2>:d   r39.0<1;1,0>:d                  
// send: load the token tile's list ids order[tile * 8 + lane].
        send.ugm (8|M0)          r115     r100    null:0  0x0            0x04100580           {A@1,$15} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r50.0<0;1,0>:d    r34.0<0;1,0>:d   {$5.dst}
        sync.nop                             null                             {Compacted,$15.dst}
(W)     mov (4|M0)               r22.4<1>:d    r115.0<1;1,0>:d                  {$3.src}
(W)     mov (4|M0)               r126.4<1>:f   r115.4<1;1,0>:f                 
(f0.0)  goto (8|M0)                          L20696                  L20696                
L17544:
(W)     mov (1|M0)               r23.2<1>:f    r5.2<0;1,0>:f                    {$13.src}
        sync.allrd                           ($0,$4,$5,$6,$7,$8,$11,$12,$15)                
        shl (8|M0)               r40.0<1>:d    r56.0<1;1,0>:d    2:w               {Compacted,$2.src}
(W)     mov (1|M0)               r23.0<1>:d    r5.3<0;1,0>:d                   
        shr (8|M0)               r57.0<1>:ud   r56.0<1;1,0>:ud   30:w              
        addc (8|M0)              r25.0<1>:ud   r40.0<1;1,0>:ud   r23.2<0;1,0>:ud  {AccWrEn,Compacted,A@1}
(W)     mov (8|M0)               r49.0<1>:f    r50.0<1;1,0>:f                   {Compacted}
        add3 (8|M0)              r24.0<1>:ud   acc0.0<1;0>:ud    r57.0<1;0>:ud     r23.0<0>:ud      {I@2}
(W)     mul (1|M0)               acc0.0<1>:ud  r22.4<0;1,0>:ud   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r98.0<1>:ud   r22.4<0;1,0>:ud   r5.5<0;1,0>:ud   {AccWrEn}
(W)     add3 (1|M0)              r22.0<1>:d    r49.0<0;0>:d      -r126.3<0;0>:d    -16:w               {F@1}
(W)     mov (1|M0)               r97.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r46.0<1>:f    r98.0<0;1,0>:f                   {Compacted,I@3}
(W)     mov (1|M0)               r37.0<1>:f    r97.0<0;1,0>:f                   {Compacted,I@1}
(W)     shl (1|M0)               r50.0<1>:d    r46.0<0;1,0>:d    2:w               {Compacted,F@2}
(W)     shl (1|M0)               r23.3<1>:d    r37.0<0;1,0>:d    2:w               {Compacted,F@1}
(W)     shr (1|M0)               r37.1<1>:ud   r37.0<0;1,0>:ud   30:w              
        addc (8|M0)              r61.0<1>:ud   r25.0<1;1,0>:ud   r23.3<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r22.0<0;1,0>:ud   0x1:uw             
(W)     or (1|M0)                r23.1<1>:d    r50.0<0;1,0>:d    r37.1<0;1,0>:d   {I@3}
        mov (8|M0)               r49.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r50.1<2>:ud   r49.0<1;0>:ud     r24.0<1;0>:ud     r23.1<0>:ud      {I@1}
        mov (8|M0)               r50.0<2>:d    r61.0<1;1,0>:d                  
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r50     r14:1   0x0            0x04000584           {A@1,$4} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.1)  goto (8|M0)                          L18032                  L18032                
L17864:
        addc (8|M0)              r108.0<1>:ud  r37.0<0;1,0>:ud   r38.0<1;1,0>:ud  {AccWrEn,Compacted}
        add (8|M0)               r95.0<1>:ud   acc0.0<1;1,0>:ud  r46.0<0;1,0>:ud 
        sync.nop                             null                             {Compacted,$2.src}
        shl (8|M0)               r33.0<1>:d    r108.0<1;1,0>:d   2:w               {Compacted,I@2}
        shr (8|M0)               r108.0<1>:ud  r108.0<1;1,0>:ud  30:w              
        shl (8|M0)               r95.0<1>:d    r95.0<1;1,0>:d    2:w               {Compacted,I@3}
        addc (8|M0)              r37.0<1>:ud   r33.0<1;1,0>:ud   r23.2<0;1,0>:ud  {AccWrEn,Compacted,I@3}
        or (8|M0)                r95.0<1>:d    r95.0<1;1,0>:d    r108.0<1;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r48.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($5,$13,$15)                
        add3 (8|M0)              r44.1<2>:ud   r48.0<1;0>:ud     r95.0<1;0>:ud     r23.0<0>:ud      {I@1}
        mov (8|M0)               r44.0<2>:d    r37.0<1;1,0>:d                  
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r44     r6:1    0x0            0x04000584           {A@1,$6} // wr:2+1, rd:0; store.ugm.d32.a64
        goto (8|M0)                          L18032                  L20696                
L18032:
        join (8|M0)                          L20696                                
L18048:
(W)     mul (1|M0)               acc0.0<1>:ud  r22.5<0;1,0>:ud   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r87.0<1>:ud   r22.5<0;1,0>:ud   r5.5<0;1,0>:ud   {AccWrEn,$7.src}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r22.0<0;1,0>:d    2:w              
(W)     mov (1|M0)               r86.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r47.0<1>:d    r87.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shl (1|M0)               r23.5<1>:d    r86.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r47.1<1>:ud   r86.0<0;1,0>:ud   30:w              
        addc (8|M0)              r60.0<1>:ud   r25.0<1;1,0>:ud   r23.5<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r23.4<1>:d    r47.0<0;1,0>:d    r47.1<0;1,0>:d   {I@2}
        mov (8|M0)               r46.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r48.1<2>:ud   r46.0<1;0>:ud     r24.0<1;0>:ud     r23.4<0>:ud      {I@1}
        mov (8|M0)               r48.0<2>:d    r60.0<1;1,0>:d                  
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r48     r15:1   0x0            0x04000584           {A@1,$8} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.1)  goto (8|M0)                          L19376                  L19376                
L18232:
(W)     mul (1|M0)               acc0.0<1>:ud  r22.6<0;1,0>:ud   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r103.0<1>:ud  r22.6<0;1,0>:ud   r5.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r22.0<0;1,0>:ud   0x3:uw             
(W)     mov (1|M0)               r102.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted,$1.src}
        sync.allrd                           ($6,$15)                
(W)     shl (1|M0)               r45.0<1>:d    r103.0<0;1,0>:d   2:w               {Compacted,I@3}
(W)     shl (1|M0)               r46.0<1>:d    r102.0<0;1,0>:d   2:w               {Compacted,I@2}
(W)     shr (1|M0)               r45.1<1>:ud   r102.0<0;1,0>:ud  30:w              
        addc (8|M0)              r86.0<1>:ud   r25.0<1;1,0>:ud   r46.0<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r45.0<1>:d    r45.0<0;1,0>:d    r45.1<0;1,0>:d   {Compacted,I@2}
        sync.nop                             null                             {Compacted,$5.src}
        mov (8|M0)               r44.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$13.src}
        sync.nop                             null                             {Compacted,$11.src}
        add3 (8|M0)              r84.1<2>:ud   r44.0<1;0>:ud     r24.0<1;0>:ud     r45.0<0>:ud      {I@1}
        mov (8|M0)               r84.0<2>:d    r86.0<1;1,0>:d                  
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r84     r16:1   0x0            0x04000584           {A@1,$7} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L19376                  L19376                
L18440:
(W)     mul (1|M0)               acc0.0<1>:ud  r22.7<0;1,0>:ud   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r101.0<1>:ud  r22.7<0;1,0>:ud   r5.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r22.0<0;1,0>:d    4:w              
(W)     mov (1|M0)               r100.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$3.src}
(W)     shl (1|M0)               r43.0<1>:d    r101.0<0;1,0>:d   2:w               {Compacted,I@3}
(W)     shl (1|M0)               r44.0<1>:d    r100.0<0;1,0>:d   2:w               {Compacted,I@2}
(W)     shr (1|M0)               r43.1<1>:ud   r100.0<0;1,0>:ud  30:w              
        sync.nop                             null                             {Compacted,$7.src}
        addc (8|M0)              r84.0<1>:ud   r25.0<1;1,0>:ud   r44.0<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r43.0<1>:d    r43.0<0;1,0>:d    r43.1<0;1,0>:d   {Compacted,I@2}
        sync.nop                             null                             {Compacted,$10.src}
        mov (8|M0)               r42.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$6.src}
        add3 (8|M0)              r82.1<2>:ud   r42.0<1;0>:ud     r24.0<1;0>:ud     r43.0<0>:ud      {I@1}
        mov (8|M0)               r82.0<2>:d    r84.0<1;1,0>:d                  
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r82     r17:1   0x0            0x04000584           {A@1,$11} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.0)  goto (8|M0)                          L19376                  L19376                
L18640:
(W)     mul (1|M0)               acc0.0<1>:ud  r126.4<0;1,0>:ud  r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r99.0<1>:ud   r126.4<0;1,0>:ud  r5.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r22.0<0;1,0>:ud   0x5:uw             
(W)     mov (1|M0)               r98.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$1.src}
(W)     shl (1|M0)               r41.0<1>:d    r99.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shl (1|M0)               r42.0<1>:d    r98.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r41.1<1>:ud   r98.0<0;1,0>:ud   30:w              
        sync.nop                             null                             {Compacted,$11.src}
        addc (8|M0)              r82.0<1>:ud   r25.0<1;1,0>:ud   r42.0<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r41.0<1>:d    r41.0<0;1,0>:d    r41.1<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r40.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$3.dst}
        sync.nop                             null                             {Compacted,$10.src}
        add3 (8|M0)              r80.1<2>:ud   r40.0<1;0>:ud     r24.0<1;0>:ud     r41.0<0>:ud      {I@1}
        mov (8|M0)               r80.0<2>:d    r82.0<1;1,0>:d                  
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r80     r18:1   0x0            0x04000584           {A@1,$14} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L19376                  L19376                
L18848:
(W)     mul (1|M0)               acc0.0<1>:ud  r126.5<0;1,0>:ud  r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r97.0<1>:ud   r126.5<0;1,0>:ud  r5.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r22.0<0;1,0>:d    6:w              
(W)     mov (1|M0)               r96.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r39.0<1>:d    r97.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shl (1|M0)               r40.0<1>:d    r96.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r39.1<1>:ud   r96.0<0;1,0>:ud   30:w              
        sync.nop                             null                             {Compacted,$14.src}
        addc (8|M0)              r80.0<1>:ud   r25.0<1;1,0>:ud   r40.0<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r39.0<1>:d    r39.0<0;1,0>:d    r39.1<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r37.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.allwr                           ($7,$11)                
        add3 (8|M0)              r78.1<2>:ud   r37.0<1;0>:ud     r24.0<1;0>:ud     r39.0<0>:ud      {I@1}
        mov (8|M0)               r78.0<2>:d    r80.0<1;1,0>:d                  
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r78     r19:1   0x0            0x04000584           {A@1,$13} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.0)  goto (8|M0)                          L19376                  L19376                
L19048:
(W)     mul (1|M0)               acc0.0<1>:ud  r126.6<0;1,0>:ud  r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r95.0<1>:ud   r126.6<0;1,0>:ud  r5.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r22.0<0;1,0>:ud   0x7:uw             
(W)     mov (1|M0)               r94.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r36.0<1>:d    r95.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shl (1|M0)               r37.0<1>:d    r94.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r23.6<1>:ud   r94.0<0;1,0>:ud   30:w              
        sync.nop                             null                             {Compacted,$13.src}
        addc (8|M0)              r78.0<1>:ud   r25.0<1;1,0>:ud   r37.0<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r36.0<1>:d    r36.0<0;1,0>:d    r23.6<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r35.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r60.1<2>:ud   r35.0<1;0>:ud     r24.0<1;0>:ud     r36.0<0>:ud      {I@1}
        mov (8|M0)               r60.0<2>:d    r78.0<1;1,0>:d                  
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r60     r20:1   0x0            0x04000584           {A@1,$0} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.0) goto (8|M0)                          L19376                  L19376                
L19232:
(W)     mul (1|M0)               acc0.0<1>:ud  r126.7<0;1,0>:ud  r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r93.0<1>:ud   r126.7<0;1,0>:ud  r5.5<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r92.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r34.0<1>:d    r93.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shl (1|M0)               r34.1<1>:d    r92.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r127.0<1>:ud  r92.0<0;1,0>:ud   30:w              
        addc (8|M0)              r59.0<1>:ud   r25.0<1;1,0>:ud   r34.1<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r23.6<1>:d    r34.0<0;1,0>:d    r127.0<0;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r33.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$2.src}
        add3 (8|M0)              r46.1<2>:ud   r33.0<1;0>:ud     r24.0<1;0>:ud     r23.6<0>:ud      {I@1}
        mov (8|M0)               r46.0<2>:d    r59.0<1;1,0>:d                  
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r46     r21:1   0x0            0x04000584           {A@1,$9} // wr:2+1, rd:0; store.ugm.d32.a64
L19376:
        join (8|M0)                          L20696                                
L19392:
        shl (8|M0)               r34.0<1>:d    r38.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r36.0<1>:ud   r38.0<1;1,0>:ud   30:w              
        sync.nop                             null                             {Compacted,$8.src}
        addc (8|M0)              r48.0<1>:ud   r34.0<1;1,0>:ud   r23.2<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        add3 (8|M0)              r49.0<1>:ud   acc0.0<1;0>:ud    r36.0<1;0>:ud     r23.0<0>:ud      {I@2}
        addc (8|M0)              r35.0<1>:ud   r48.0<1;1,0>:ud   r23.3<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r32.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$2.src}
        add3 (8|M0)              r116.1<2>:ud  r32.0<1;0>:ud     r49.0<1;0>:ud     r23.1<0>:ud      {I@1}
        addc (8|M0)              r32.0<1>:ud   r48.0<1;1,0>:ud   r23.5<0;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r116.0<2>:d   r35.0<1;1,0>:d                  
        mov (8|M0)               r31.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$1.src}
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r116    r6:1    0x0            0x04000584           {A@2,$2} // wr:2+1, rd:0; store.ugm.d32.a64
        add3 (8|M0)              r114.1<2>:ud  r31.0<1;0>:ud     r49.0<1;0>:ud     r23.4<0>:ud      {I@1}
        mov (8|M0)               r114.0<2>:d   r32.0<1;1,0>:d                  
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r114    r7:1    0x0            0x04000584           {A@1,$1} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.1)  goto (8|M0)                          L20696                  L20696                
L19592:
(W)     mul (1|M0)               acc0.0<1>:ud  r22.6<0;1,0>:ud   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r52.0<1>:ud   r22.6<0;1,0>:ud   r5.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r22.0<0;1,0>:ud   0x3:uw             
(W)     mov (1|M0)               r51.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$4.src}
(W)     shl (1|M0)               r30.0<1>:d    r52.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shl (1|M0)               r33.0<1>:d    r51.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r31.0<1>:ud   r51.0<0;1,0>:ud   30:w              
(W)     or (1|M0)                r32.0<1>:d    r30.0<0;1,0>:d    r31.0<0;1,0>:d   {Compacted,I@1}
        addc (8|M0)              r30.0<1>:ud   r48.0<1;1,0>:ud   r33.0<0;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r29.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$12.src}
        add3 (8|M0)              r112.1<2>:ud  r29.0<1;0>:ud     r49.0<1;0>:ud     r32.0<0>:ud      {I@1}
        mov (8|M0)               r112.0<2>:d   r30.0<1;1,0>:d                  
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r112    r8:1    0x0            0x04000584           {A@1,$10} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L20696                  L20696                
L19768:
(W)     mul (1|M0)               acc0.0<1>:ud  r22.7<0;1,0>:ud   r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r46.0<1>:ud   r22.7<0;1,0>:ud   r5.5<0;1,0>:ud   {AccWrEn,$9.src}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r22.0<0;1,0>:d    4:w              
        sync.nop                             null                             {Compacted,$6.src}
(W)     mov (1|M0)               r45.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$15.src}
        sync.nop                             null                             {Compacted,$10.src}
(W)     shl (1|M0)               r28.0<1>:d    r46.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shl (1|M0)               r30.0<1>:d    r45.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r28.1<1>:ud   r45.0<0;1,0>:ud   30:w              
(W)     or (1|M0)                r29.0<1>:d    r28.0<0;1,0>:d    r28.1<0;1,0>:d   {Compacted,I@1}
        addc (8|M0)              r28.0<1>:ud   r48.0<1;1,0>:ud   r30.0<0;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r27.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r108.1<2>:ud  r27.0<1;0>:ud     r49.0<1;0>:ud     r29.0<0>:ud      {I@1}
        mov (8|M0)               r108.0<2>:d   r28.0<1;1,0>:d                  
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r108    r9:1    0x0            0x04000584           {A@1,$12} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.0)  goto (8|M0)                          L20696                  L20696                
L19960:
(W)     mul (1|M0)               acc0.0<1>:ud  r126.4<0;1,0>:ud  r5.10<0;1,0>:uw 
        sync.nop                             null                             {Compacted,$5.src}
(W)     mach (1|M0)              r44.0<1>:ud   r126.4<0;1,0>:ud  r5.5<0;1,0>:ud   {AccWrEn,$13.src}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r22.0<0;1,0>:ud   0x5:uw             
(W)     mov (1|M0)               r43.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$3.src}
(W)     shl (1|M0)               r26.0<1>:d    r44.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shl (1|M0)               r27.0<1>:d    r43.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r26.1<1>:ud   r43.0<0;1,0>:ud   30:w              
        addc (8|M0)              r27.0<1>:ud   r48.0<1;1,0>:ud   r27.0<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r26.0<1>:d    r26.0<0;1,0>:d    r26.1<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r25.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r106.1<2>:ud  r25.0<1;0>:ud     r49.0<1;0>:ud     r26.0<0>:ud      {I@1}
        mov (8|M0)               r106.0<2>:d   r27.0<1;1,0>:d                  
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r106    r10:1   0x0            0x04000584           {A@1,$3} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L20696                  L20696                
L20144:
(W)     mul (1|M0)               acc0.0<1>:ud  r126.5<0;1,0>:ud  r5.10<0;1,0>:uw 
        sync.nop                             null                             {Compacted,$10.src}
(W)     mach (1|M0)              r42.0<1>:ud   r126.5<0;1,0>:ud  r5.5<0;1,0>:ud   {AccWrEn,$6.src}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r22.0<0;1,0>:d    6:w              
(W)     mov (1|M0)               r41.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$1.src}
(W)     shl (1|M0)               r24.0<1>:d    r42.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shl (1|M0)               r24.1<1>:d    r41.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r22.1<1>:ud   r41.0<0;1,0>:ud   30:w              
        addc (8|M0)              r26.0<1>:ud   r48.0<1;1,0>:ud   r24.1<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r22.1<1>:d    r24.0<0;1,0>:d    r22.1<0;1,0>:d   {I@2}
        mov (8|M0)               r23.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$0.src}
        add3 (8|M0)              r104.1<2>:ud  r23.0<1;0>:ud     r49.0<1;0>:ud     r22.1<0>:ud      {I@1}
        mov (8|M0)               r104.0<2>:d   r26.0<1;1,0>:d                  
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r104    r11:1   0x0            0x04000584           {A@1,$5} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.0)  goto (8|M0)                          L20696                  L20696                
L20344:
(W)     mul (1|M0)               acc0.0<1>:ud  r126.6<0;1,0>:ud  r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r40.0<1>:ud   r126.6<0;1,0>:ud  r5.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r22.0<0;1,0>:ud   0x7:uw             
(W)     mov (1|M0)               r39.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r22.1<1>:d    r40.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shl (1|M0)               r127.1<1>:d   r39.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r127.0<1>:ud  r39.0<0;1,0>:ud   30:w              
        addc (8|M0)              r25.0<1>:ud   r48.0<1;1,0>:ud   r127.1<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r29.0<1>:d    r22.1<0;1,0>:d    r127.0<0;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r127.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$1.src}
        add3 (8|M0)              r102.1<2>:ud  r127.0<1;0>:ud    r49.0<1;0>:ud     r29.0<0>:ud      {I@1}
        mov (8|M0)               r102.0<2>:d   r25.0<1;1,0>:d                  
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r102    r12:1   0x0            0x04000584           {A@1,$15} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L20696                  L20696                
L20528:
(W)     mul (1|M0)               acc0.0<1>:ud  r126.7<0;1,0>:ud  r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r37.0<1>:ud   r126.7<0;1,0>:ud  r5.5<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r36.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r126.0<1>:d   r37.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shl (1|M0)               r126.2<1>:d   r36.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r126.1<1>:ud  r36.0<0;1,0>:ud   30:w              
        addc (8|M0)              r24.0<1>:ud   r48.0<1;1,0>:ud   r126.2<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r127.0<1>:d   r126.0<0;1,0>:d   r126.1<0;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r36.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.allwr                           ($7,$11)                
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M0)              r78.1<2>:ud   r36.0<1;0>:ud     r49.0<1;0>:ud     r127.0<0>:ud     {I@1}
        mov (8|M0)               r78.0<2>:d    r24.0<1;1,0>:d                  
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r78     r13:1   0x0            0x04000584           {A@1,$4} // wr:2+1, rd:0; store.ugm.d32.a64
L20696:
        join (8|M0)                          L24120                                
L20712:
        sync.allrd                           ($7,$8)                
// send: reload spilled state from scratch.
(W)     send.dc0 (16|M0)         r48      r2      null:0  0x0            0x021C000B           {$6} // wr:1h+0, rd:1; hword scratch block read x1
(W)     add3 (1|M0)              r126.0<1>:d   r48.0<0;0>:d      -r126.3<0;0>:d    7:w               {$6.dst}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r126.0<0;1,0>:ud  0x1F:uw              {I@1}
(~f1.0) goto (8|M0)                          L24120                  L24120                
L20792:
        addc (8|M0)              r14.0<1>:ud   r4.0<1;1,0>:ud    0x60:ud              {AccWrEn,Compacted,$4.src}
(W)     add (1|M0)               r104.0<1>:d   r126.3<0;1,0>:d   24:w               {Compacted,$5.src}
        mov (8|M0)               r35.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$8.src}
(W)     mov (8|M0)               r47.0<1>:f    r48.0<1;1,0>:f                   {Compacted,$9.src}
        sync.allrd                           ($10,$12)                
        add (8|M0)               r8.1<2>:ud    r35.0<1;1,0>:ud   r3.0<1;1,0>:ud   {Compacted,I@1}
        mov (8|M0)               r8.0<2>:d     r14.0<1;1,0>:d                  
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r47.0<0;1,0>:d    r104.0<0;1,0>:d  {F@1}
// send: load the token tile's list ids order[tile * 8 + lane].
        send.ugm (8|M0)          r106     r8      null:0  0x0            0x04100580           {A@2,$8} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     mov (4|M0)               r3.4<1>:d     r106.0<1;1,0>:d                  {$8.dst}
(W)     mov (4|M0)               r126.4<1>:f   r106.4<1;1,0>:f                 
(f0.1)  goto (8|M0)                          L24120                  L24120                
L20944:
        sync.nop                             null                             {Compacted,$6.src}
(W)     mov (1|M0)               r45.0<1>:d    r5.2<0;1,0>:d                    {$15.src}
        shl (8|M0)               r13.0<1>:d    r56.0<1;1,0>:d    2:w               {Compacted,$4.src}
(W)     mov (8|M0)               r46.0<1>:f    r47.0<1;1,0>:f                   {Compacted}
        sync.nop                             null                             {Compacted,$5.src}
(W)     mov (1|M0)               r44.0<1>:d    r5.3<0;1,0>:d                    {$13.src}
        shr (8|M0)               r12.0<1>:ud   r56.0<1;1,0>:ud   30:w               {$15.src}
        addc (8|M0)              r47.0<1>:ud   r13.0<1;1,0>:ud   r45.0<0;1,0>:ud  {AccWrEn,Compacted,A@1}
(W)     add3 (1|M0)              r3.0<1>:d     r46.0<0;0>:d      -r126.3<0;0>:d    -24:w              
        add3 (8|M0)              r50.0<1>:ud   acc0.0<1;0>:ud    r12.0<1;0>:ud     r44.0<0>:ud      {I@3}
(W)     mul (1|M0)               acc0.0<1>:ud  r3.4<0;1,0>:ud    r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r60.0<1>:ud   r3.4<0;1,0>:ud    r5.5<0;1,0>:ud   {AccWrEn,$0.src}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r3.0<0;1,0>:ud    0x1:uw              {I@4}
(W)     mov (1|M0)               r59.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$3.src}
(W)     mov (1|M0)               r43.0<1>:f    r60.0<0;1,0>:f                   {Compacted,I@3}
(W)     mov (1|M0)               r34.1<1>:ud   r59.0<0;1,0>:ud                  {I@1}
(W)     shl (1|M0)               r34.0<1>:d    r43.0<0;1,0>:d    2:w               {Compacted,F@1}
        sync.nop                             null                             {Compacted,$1.src}
(W)     shl (1|M0)               r102.0<1>:d   r34.1<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r106.0<1>:ud  r34.1<0;1,0>:ud   30:w              
        sync.nop                             null                             {Compacted,$11.src}
        addc (8|M0)              r17.0<1>:ud   r47.0<1;1,0>:ud   r102.0<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r103.0<1>:d   r34.0<0;1,0>:d    r106.0<0;1,0>:d  {Compacted,I@2}
        sync.nop                             null                             {Compacted,$2.src}
        mov (8|M0)               r33.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$4.src}
        sync.nop                             null                             {Compacted,$7.src}
        add3 (8|M0)              r86.1<2>:ud   r33.0<1;0>:ud     r50.0<1;0>:ud     r103.0<0>:ud     {I@1}
        mov (8|M0)               r86.0<2>:d    r17.0<1;1,0>:d                  
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r86     r62:1   0x0            0x04000584           {A@1,$7} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.0)  goto (8|M0)                          L21464                  L21464                
L21304:
        addc (8|M0)              r94.0<1>:ud   r34.1<0;1,0>:ud   r38.0<1;1,0>:ud  {AccWrEn,Compacted}
        sync.allrd                           ($1,$2,$10)                
        add (8|M0)               r55.0<1>:ud   acc0.0<1;1,0>:ud  r43.0<0;1,0>:ud  {$9.src}
        shl (8|M0)               r4.0<1>:d     r94.0<1;1,0>:d    2:w               {Compacted,I@2}
        shr (8|M0)               r94.0<1>:ud   r94.0<1;1,0>:ud   30:w              
        shl (8|M0)               r55.0<1>:d    r55.0<1;1,0>:d    2:w               {Compacted,I@3}
        addc (8|M0)              r11.0<1>:ud   r4.0<1;1,0>:ud    r45.0<0;1,0>:ud  {AccWrEn,Compacted,I@3}
        or (8|M0)                r55.0<1>:d    r55.0<1;1,0>:d    r94.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r32.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$15.src}
        add3 (8|M0)              r60.1<2>:ud   r32.0<1;0>:ud     r55.0<1;0>:ud     r44.0<0>:ud      {I@1}
        mov (8|M0)               r60.0<2>:d    r11.0<1;1,0>:d                  
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r60     r70:1   0x0            0x04000584           {A@1,$11} // wr:2+1, rd:0; store.ugm.d32.a64
        goto (8|M0)                          L21464                  L24120                
L21464:
        join (8|M0)                          L24120                                
L21480:
(W)     mul (1|M0)               acc0.0<1>:ud  r3.5<0;1,0>:ud    r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r21.0<1>:ud   r3.5<0;1,0>:ud    r5.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r3.0<0;1,0>:d     2:w              
(W)     mov (1|M0)               r20.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.allrd                           ($1,$5)                
(W)     shl (1|M0)               r31.0<1>:d    r21.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shl (1|M0)               r99.0<1>:d    r20.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r107.0<1>:ud  r20.0<0;1,0>:ud   30:w              
        sync.nop                             null                             {Compacted,$7.src}
        addc (8|M0)              r16.0<1>:ud   r47.0<1;1,0>:ud   r99.0<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r98.0<1>:d    r31.0<0;1,0>:d    r107.0<0;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r30.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$12.src}
        sync.nop                             null                             {Compacted,$11.src}
        add3 (8|M0)              r84.1<2>:ud   r30.0<1;0>:ud     r50.0<1;0>:ud     r98.0<0>:ud      {I@1}
        mov (8|M0)               r84.0<2>:d    r16.0<1;1,0>:d                  
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r84     r63:1   0x0            0x04000584           {A@1,$5} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.0)  goto (8|M0)                          L22768                  L22768                
L21688:
(W)     mul (1|M0)               acc0.0<1>:ud  r3.6<0;1,0>:ud    r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r35.0<1>:ud   r3.6<0;1,0>:ud    r5.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r3.0<0;1,0>:ud    0x3:uw             
(W)     mov (1|M0)               r34.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$12.src}
(W)     shl (1|M0)               r29.0<1>:d    r35.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shl (1|M0)               r109.0<1>:d   r34.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r29.1<1>:ud   r34.0<0;1,0>:ud   30:w              
        addc (8|M0)              r22.0<1>:ud   r47.0<1;1,0>:ud   r109.0<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r108.0<1>:d   r29.0<0;1,0>:d    r29.1<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r28.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$10.src}
        sync.nop                             null                             {Compacted,$3.src}
        add3 (8|M0)              r96.1<2>:ud   r28.0<1;0>:ud     r50.0<1;0>:ud     r108.0<0>:ud     {I@1}
        mov (8|M0)               r96.0<2>:d    r22.0<1;1,0>:d                  
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r96     r64:1   0x0            0x04000584           {A@1,$14} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L22768                  L22768                
L21880:
(W)     mul (1|M0)               acc0.0<1>:ud  r3.7<0;1,0>:ud    r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r33.0<1>:ud   r3.7<0;1,0>:ud    r5.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r3.0<0;1,0>:d     4:w              
(W)     mov (1|M0)               r32.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$15.src}
(W)     shl (1|M0)               r27.0<1>:d    r33.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shl (1|M0)               r107.0<1>:d   r32.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r27.1<1>:ud   r32.0<0;1,0>:ud   30:w              
        addc (8|M0)              r21.0<1>:ud   r47.0<1;1,0>:ud   r107.0<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r106.0<1>:d   r27.0<0;1,0>:d    r27.1<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r94.1<2>:ud   r26.0<1;0>:ud     r50.0<1;0>:ud     r106.0<0>:ud     {I@1}
        mov (8|M0)               r94.0<2>:d    r21.0<1;1,0>:d                  
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r94     r65:1   0x0            0x04000584           {A@1,$13} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.0)  goto (8|M0)                          L22768                  L22768                
L22056:
(W)     mul (1|M0)               acc0.0<1>:ud  r126.4<0;1,0>:ud  r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r31.0<1>:ud   r126.4<0;1,0>:ud  r5.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r3.0<0;1,0>:ud    0x5:uw             
(W)     mov (1|M0)               r30.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r25.0<1>:d    r31.0<0;1,0>:d    2:w               {Compacted,I@3}
        sync.nop                             null                             {Compacted,$0.src}
(W)     shl (1|M0)               r105.0<1>:d   r30.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r25.1<1>:ud   r30.0<0;1,0>:ud   30:w              
        addc (8|M0)              r20.0<1>:ud   r47.0<1;1,0>:ud   r105.0<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r104.0<1>:d   r25.0<0;1,0>:d    r25.1<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r92.1<2>:ud   r24.0<1;0>:ud     r50.0<1;0>:ud     r104.0<0>:ud     {I@1}
        mov (8|M0)               r92.0<2>:d    r20.0<1;1,0>:d                  
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r92     r66:1   0x0            0x04000584           {A@1,$0} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L22768                  L22768                
L22240:
(W)     mul (1|M0)               acc0.0<1>:ud  r126.5<0;1,0>:ud  r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r29.0<1>:ud   r126.5<0;1,0>:ud  r5.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r3.0<0;1,0>:d     6:w              
(W)     mov (1|M0)               r28.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$13.src}
(W)     shl (1|M0)               r23.0<1>:d    r29.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shl (1|M0)               r103.1<1>:d   r28.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r23.1<1>:ud   r28.0<0;1,0>:ud   30:w              
        addc (8|M0)              r19.0<1>:ud   r47.0<1;1,0>:ud   r103.1<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r102.1<1>:d   r23.0<0;1,0>:d    r23.1<0;1,0>:d   {I@2}
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r90.1<2>:ud   r22.0<1;0>:ud     r50.0<1;0>:ud     r102.1<0>:ud     {I@1}
        mov (8|M0)               r90.0<2>:d    r19.0<1;1,0>:d                  
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r90     r67:1   0x0            0x04000584           {A@1,$9} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.1)  goto (8|M0)                          L22768                  L22768                
L22432:
(W)     mul (1|M0)               acc0.0<1>:ud  r126.6<0;1,0>:ud  r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r27.0<1>:ud   r126.6<0;1,0>:ud  r5.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r3.0<0;1,0>:ud    0x7:uw             
(W)     mov (1|M0)               r26.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r21.0<1>:d    r27.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shl (1|M0)               r99.1<1>:d    r26.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r21.1<1>:ud   r26.0<0;1,0>:ud   30:w              
        sync.nop                             null                             {Compacted,$14.src}
        addc (8|M0)              r18.0<1>:ud   r47.0<1;1,0>:ud   r99.1<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r98.1<1>:d    r21.0<0;1,0>:d    r21.1<0;1,0>:d   {I@2}
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r88.1<2>:ud   r20.0<1;0>:ud     r50.0<1;0>:ud     r98.1<0>:ud      {I@1}
        mov (8|M0)               r88.0<2>:d    r18.0<1;1,0>:d                  
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r88     r68:1   0x0            0x04000584           {A@1,$2} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L22768                  L22768                
L22624:
(W)     mul (1|M0)               acc0.0<1>:ud  r126.7<0;1,0>:ud  r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r25.0<1>:ud   r126.7<0;1,0>:ud  r5.5<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r24.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r19.0<1>:d    r25.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shl (1|M0)               r45.1<1>:d    r24.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r127.0<1>:ud  r24.0<0;1,0>:ud   30:w              
        addc (8|M0)              r15.0<1>:ud   r47.0<1;1,0>:ud   r45.1<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r44.1<1>:d    r19.0<0;1,0>:d    r127.0<0;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r82.1<2>:ud   r18.0<1;0>:ud     r50.0<1;0>:ud     r44.1<0>:ud      {I@1}
        mov (8|M0)               r82.0<2>:d    r15.0<1;1,0>:d                  
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r82     r69:1   0x0            0x04000584           {A@1,$1} // wr:2+1, rd:0; store.ugm.d32.a64
L22768:
        join (8|M0)                          L24120                                
L22784:
        shl (8|M0)               r10.0<1>:d    r38.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r9.0<1>:ud    r38.0<1;1,0>:ud   30:w              
        sync.nop                             null                             {Compacted,$14.src}
        addc (8|M0)              r18.0<1>:ud   r10.0<1;1,0>:ud   r45.0<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M0)              r19.0<1>:ud   acc0.0<1;0>:ud    r9.0<1;0>:ud      r44.0<0>:ud      {I@2}
        addc (8|M0)              r8.0<1>:ud    r18.0<1;1,0>:ud   r102.0<0;1,0>:ud {AccWrEn,Compacted,I@2}
        mov (8|M0)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r127.0<1>:ud  r18.0<1;1,0>:ud   r99.0<0;1,0>:ud  {AccWrEn,Compacted}
        sync.allrd                           ($1,$2,$6)                
        add3 (8|M0)              r6.1<2>:ud    r17.0<1;0>:ud     r19.0<1;0>:ud     r103.0<0>:ud     {I@2}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r6.0<2>:d     r8.0<1;1,0>:d                   
        add3 (8|M0)              r122.1<2>:ud  r16.0<1;0>:ud     r19.0<1;0>:ud     r98.0<0>:ud      {I@2}
        mov (8|M0)               r122.0<2>:d   r127.0<1;1,0>:d                 
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r6      r70:1   0x0            0x04000584           {A@3,$6} // wr:2+1, rd:0; store.ugm.d32.a64
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r122    r71:1   0x0            0x04000584           {A@1,$10} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.0)  goto (8|M0)                          L24120                  L24120                
L23008:
(W)     mul (1|M0)               acc0.0<1>:ud  r3.6<0;1,0>:ud    r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r11.0<1>:ud   r3.6<0;1,0>:ud    r5.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r3.0<0;1,0>:ud    0x3:uw             
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r15.0<1>:d    r11.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shl (1|M0)               r101.0<1>:d   r10.0<0;1,0>:d    2:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$14.src}
(W)     shr (1|M0)               r96.0<1>:ud   r10.0<0;1,0>:ud   30:w               {$3.src}
        sync.nop                             null                             {Compacted,$10.src}
        addc (8|M0)              r125.0<1>:ud  r18.0<1;1,0>:ud   r101.0<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r100.0<1>:d   r15.0<0;1,0>:d    r96.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r120.1<2>:ud  r14.0<1;0>:ud     r19.0<1;0>:ud     r100.0<0>:ud     {I@1}
        mov (8|M0)               r120.0<2>:d   r125.0<1;1,0>:d                 
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r120    r72:1   0x0            0x04000584           {A@1,$12} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L24120                  L24120                
L23200:
(W)     mul (1|M0)               acc0.0<1>:ud  r3.7<0;1,0>:ud    r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r9.0<1>:ud    r3.7<0;1,0>:ud    r5.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r3.0<0;1,0>:d     4:w              
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r13.0<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@3}
        sync.nop                             null                             {Compacted,$13.src}
(W)     shl (1|M0)               r95.0<1>:d    r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r87.0<1>:ud   r8.0<0;1,0>:ud    30:w               {$7.src}
        addc (8|M0)              r124.0<1>:ud  r18.0<1;1,0>:ud   r95.0<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r94.0<1>:d    r13.0<0;1,0>:d    r87.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r116.1<2>:ud  r12.0<1;0>:ud     r19.0<1;0>:ud     r94.0<0>:ud      {I@1}
        mov (8|M0)               r116.0<2>:d   r124.0<1;1,0>:d                 
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r116    r73:1   0x0            0x04000584           {A@1,$3} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.0)  goto (8|M0)                          L24120                  L24120                
L23384:
(W)     mul (1|M0)               acc0.0<1>:ud  r126.4<0;1,0>:ud  r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r7.0<1>:ud    r126.4<0;1,0>:ud  r5.5<0;1,0>:ud   {AccWrEn,$6.src}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r3.0<0;1,0>:ud    0x5:uw             
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r11.0<1>:d    r7.0<0;1,0>:d     2:w               {Compacted,I@3}
        sync.nop                             null                             {Compacted,$0.src}
(W)     shl (1|M0)               r93.0<1>:d    r6.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r86.0<1>:ud   r6.0<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$10.src}
        addc (8|M0)              r123.0<1>:ud  r18.0<1;1,0>:ud   r93.0<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r92.0<1>:d    r11.0<0;1,0>:d    r86.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r114.1<2>:ud  r10.0<1;0>:ud     r19.0<1;0>:ud     r92.0<0>:ud      {I@1}
        mov (8|M0)               r114.0<2>:d   r123.0<1;1,0>:d                 
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r114    r74:1   0x0            0x04000584           {A@1,$15} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L24120                  L24120                
L23576:
(W)     mul (1|M0)               acc0.0<1>:ud  r126.5<0;1,0>:ud  r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r125.0<1>:ud  r126.5<0;1,0>:ud  r5.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r3.0<0;1,0>:d     6:w              
(W)     mov (1|M0)               r124.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r9.0<1>:d     r125.0<0;1,0>:d   2:w               {Compacted,I@3}
        sync.nop                             null                             {Compacted,$9.src}
(W)     shl (1|M0)               r91.0<1>:d    r124.0<0;1,0>:d   2:w               {Compacted,I@2}
(W)     shr (1|M0)               r85.0<1>:ud   r124.0<0;1,0>:ud  30:w               {$5.src}
        addc (8|M0)              r122.0<1>:ud  r18.0<1;1,0>:ud   r91.0<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r90.0<1>:d    r9.0<0;1,0>:d     r85.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r112.1<2>:ud  r8.0<1;0>:ud      r19.0<1;0>:ud     r90.0<0>:ud      {I@1}
        mov (8|M0)               r112.0<2>:d   r122.0<1;1,0>:d                 
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r112    r75:1   0x0            0x04000584           {A@1,$6} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.0)  goto (8|M0)                          L24120                  L24120                
L23760:
(W)     mul (1|M0)               acc0.0<1>:ud  r126.6<0;1,0>:ud  r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r123.0<1>:ud  r126.6<0;1,0>:ud  r5.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r3.0<0;1,0>:ud    0x7:uw             
(W)     mov (1|M0)               r122.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r7.0<1>:d     r123.0<0;1,0>:d   2:w               {Compacted,I@3}
        sync.nop                             null                             {Compacted,$2.src}
(W)     shl (1|M0)               r89.0<1>:d    r122.0<0;1,0>:d   2:w               {Compacted,I@2}
(W)     shr (1|M0)               r84.0<1>:ud   r122.0<0;1,0>:ud  30:w              
        sync.nop                             null                             {Compacted,$12.src}
        addc (8|M0)              r121.0<1>:ud  r18.0<1;1,0>:ud   r89.0<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r88.0<1>:d    r7.0<0;1,0>:d     r84.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$8.src}
        add3 (8|M0)              r110.1<2>:ud  r6.0<1;0>:ud      r19.0<1;0>:ud     r88.0<0>:ud      {I@1}
        mov (8|M0)               r110.0<2>:d   r121.0<1;1,0>:d                 
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r110    r76:1   0x0            0x04000584           {A@1,$5} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L24120                  L24120                
L23960:
(W)     mul (1|M0)               acc0.0<1>:ud  r126.7<0;1,0>:ud  r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r121.0<1>:ud  r126.7<0;1,0>:ud  r5.5<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r120.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r4.0<1>:d     r121.0<0;1,0>:d   2:w               {Compacted,I@2}
(W)     shl (1|M0)               r127.1<1>:d   r120.0<0;1,0>:d   2:w               {Compacted,I@2}
(W)     shr (1|M0)               r127.0<1>:ud  r120.0<0;1,0>:ud  30:w              
        sync.nop                             null                             {Compacted,$12.src}
        addc (8|M0)              r119.0<1>:ud  r18.0<1;1,0>:ud   r127.1<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r4.0<0;1,0>:d     r127.0<0;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$0.src}
        add3 (8|M0)              r104.1<2>:ud  r3.0<1;0>:ud      r19.0<1;0>:ud     r6.0<0>:ud       {I@1}
        mov (8|M0)               r104.0<2>:d   r119.0<1;1,0>:d                 
// send: store y[id * n + row] for one token of the tile (one row per lane).
        send.ugm (8|M0)          null     r104    r77:1   0x0            0x04000584           {A@1,$8} // wr:2+1, rd:0; store.ugm.d32.a64
L24120:
        join (8|M0)                          L24136                                
L24136:
        sync.nop                             null                             {Compacted,$6.src}
(W)     mov (8|M0)               r112.0<1>:f   r2.0<1;1,0>:f                    {Compacted,$10.src}
// End of thread.
(W)     send.gtwy (1|M0)         null     r112    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L24168:
(W)     mov (16|M0)              null<1>:ud    0xA984E995:ud                             
(W)     mov (16|M0)              null<1>:ud    0x6EE25E75:ud                             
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
