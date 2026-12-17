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
(W)     mov (8|M0)               r89.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     mov (16|M0)              a0.0<1>:uw    0x0:uw                              {A@1}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     mov (1|M0)               r90.0<1>:d    r89.6<0;1,0>:d                   {I@4}
// Each native SIMD8 subgroup expands the 16 signed IQ4_XS entries once.
// Local ID i writes the pairs for i and i+128 to adjacent FP32 words
// at 2*i and 2*i+256. Consecutive lanes cover consecutive pairs.
(W)     mov (1|M0) r32.0<1>:ud 0xBFAD9881:ud
(W)     mov (1|M0) r32.1<1>:ud 0xF6EADDCF:ud
(W)     mov (1|M0) r32.2<1>:ud 0x26190D01:ud
(W)     mov (1|M0) r32.3<1>:ud 0x71594535:ud
(W)     mov (8|M0) r33.0<1>:d r32.0<1;1,0>:b {A@1}
(W)     mov (8|M0) r34.0<1>:d r32.8<1;1,0>:b {A@1}
(W)     mov (8|M0) r35.0<1>:f r33.0<1;1,0>:d {A@1}
(W)     mov (8|M0) r36.0<1>:f r34.0<1;1,0>:d {I@2}
(W)     shl (8|M0) r37.0<1>:ud r1.0<1;1,0>:uw 3:w
(W)     and (8|M0) (ne)f0.0 null<1>:uw r1.0<1;1,0>:uw 8:uw
(f0.0)  sel (8|M0) r40.0<1>:f r36.0<1;1,0>:f r35.0<1;1,0>:f {A@1}
(W)     shr (1|M0) a0.0<1>:uw r1.0<0;1,0>:uw 4:uw
(W)     shl (1|M0) a0.0<1>:uw a0.0<0;1,0>:uw 2:uw {A@1}
(W)     add (1|M0) a0.0<1>:uw a0.0<0;1,0>:uw 1120:uw {A@1}
(W)     mov (8|M0) r41.0<1>:f r[a0.0]<0;1,0>:f {A@1}
(W)     add (8|M0) r38.0<1>:ud r37.0<1;1,0>:ud 1024:ud {A@1}
(W)     mov (8|M0) r42.0<1>:f r40.0<1;1,0>:f {A@1}
(W)     mov (8|M0) r43.0<1>:f r[a0.0,32]<0;1,0>:f {A@1}
(W)     send.slm (8|M0) null r37 r40:2 0x0 0x02001504 {A@1,$3} // store.slm.d32x2.a32
(W)     send.slm (8|M0) null r38 r42:2 0x0 0x02001504 {A@1,$4} // store.slm.d32x2.a32
(W)     sync.allrd ($3,$4)
(W)     send.slm (1|M0)          r2       r89     null:0  0x0            0x0210001F           {$5} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$1.dst}
(W)     mov (2|M0)               r3.10<1>:ub   r89.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$5.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$6} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     shl (1|M0)               r5.4<1>:d     r90.0<0;1,0>:d    7:w               {Compacted,$2.dst}
(W)     shl (1|M0)               r6.0<1>:d     r89.8<0;1,0>:ub   3:w              
(W)     add (1|M0)               r90.1<1>:d    r5.4<0;1,0>:d     r6.0<0;1,0>:d    {I@1}
// X selects the routed slot. Y and the SIMD8 subgroup select an eight-row vector.
// For 512 rows rotate its six-bit index right by two. Mask 0x1f8 keeps the
// row aligned to eight. Use this same row for the expert loads and the store.
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r5.3<0;1,0>:ud 512:uw {A@1}
(W)     shr (1|M0) r7.0<1>:ud r90.1<0;1,0>:ud 2:uw {A@1}
(W)     shl (1|M0) r8.0<1>:ud r90.1<0;1,0>:ud 4:uw
(W)     and (1|M0) r7.0<1>:ud r7.0<0;1,0>:ud 504:uw {A@1}
(W)     and (1|M0) r8.0<1>:ud r8.0<0;1,0>:ud 504:uw {A@1}
(W&f0.0) or (1|M0) r90.1<1>:ud r7.0<0;1,0>:ud r8.0<0;1,0>:ud {A@1}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r90.1<0;1,0>:ud   r5.3<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L5496                  L5496                
L1104:
(W)     mov (1|M0)               r90.2<1>:d    r89.1<0;1,0>:d
(W)     shr (1|M0)               r90.3<1>:ud   r5.2<0;1,0>:ud    8:w              
(W)     shl (1|M0)               r2.0<1>:d     r90.2<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r3.0<1>:ud    r90.2<0;1,0>:ud   30:w               {$6.src}
(W)     addc (1|M0)              r6.0<1>:ud    r2.0<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r90.3<0;1,0>:d    0:w              
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$4.src}
(W)     mov (1|M0)               r8.0<2>:f     r6.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r8.1<2>:ud    r7.0<0;0>:ud      r3.0<0;0>:ud      r4.7<0>:ud       {I@1}
(W)     mov (8|M0)               r95.0<1>:w    0x76543210:v                              
(W)     send.ugm (1|M0)          r9       r8      null:0  0x0            0x02108580           {A@1,$7} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r9.0<0;1,0>:ud    r5.6<0;1,0>:uw   {$7.dst}
(W)     mach (1|M0)              r11.0<1>:ud   r9.0<0;1,0>:ud    r5.3<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$3.src}
(W)     addc (1|M0)              r12.0<1>:ud   r10.0<0;1,0>:ud   r90.1<0;1,0>:ud  {AccWrEn,I@1}
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shr (1|M0)               r17.0<1>:ud   r12.0<0;1,0>:ud   3:w               {I@2}
(W)     add (1|M0)               r14.0<1>:ud   r13.0<0;1,0>:ud   r11.0<0;1,0>:ud  {Compacted,I@2}
(W)     shl (1|M0)               r16.0<1>:d    r14.0<0;1,0>:d    29:w               {Compacted,I@1}
(W)     shr (1|M0)               r15.0<1>:ud   r14.0<0;1,0>:ud   3:w              
(W)     or (1|M0)                r18.0<1>:d    r17.0<0;1,0>:d    r16.0<0;1,0>:d   {Compacted,I@2}
// Strip base in groups of eight. The low two bits select a group inside each K block.
(W)     and (1|M0) r17.0<1>:ud r18.0<0;1,0>:ud 3:uw {I@1}
(W)     and (1|M0) r18.0<1>:ud r18.0<0;1,0>:ud 0xfffffffc:ud
(W)     mul (1|M0)               acc0.0<1>:ud  r18.0<0;1,0>:ud   r90.6<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r20.0<1>:ud   r18.0<0;1,0>:ud   r90.3<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r19.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0) r1.7<1>:ud r17.0<0;1,0>:ud 6:w
(W)     mul (1|M0) r1.6<1>:ud r17.0<0;1,0>:ud 192:uw
(W)     add (1|M0) r1.6<1>:ud r1.6<0;1,0>:ud 256:uw {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r90.3<0;1,0>:ud   r15.0<0;1,0>:uw 
(W)     mach (1|M0)              r21.0<1>:d    r90.3<0;1,0>:ud   r15.0<0;1,0>:d  
(W)     mul (1|M0)               acc0.0<1>:ud  r19.0<0;1,0>:ud   0x440:uw              {I@3}
(W)     mach (1|M0)              r24.0<1>:ud   r19.0<0;1,0>:ud   0x440:ud              {AccWrEn}
(W)     add (1|M0)               r22.0<1>:d    r20.0<0;1,0>:d    r21.0<0;1,0>:d   {Compacted,I@3}
(W)     mov (1|M0)               r23.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     or (1|M0) r23.0<1>:ud r23.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     mul (1|M0)               r25.0<1>:d    r22.0<0;1,0>:d    0x440:uw              {I@2}
(W)     addc (1|M0)              r27.0<1>:ud   r23.0<0;1,0>:ud   r4.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     add (1|M0)               r26.0<1>:d    r24.0<0;1,0>:d    r25.0<0;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r28.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r113.0<1>:ud  r23.0<0;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r113.1<1>:ud  r27.0<0;1,0>:ud                  {I@4}
(W)     mov (1|M0)               r29.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r90.4<1>:ud   r28.0<0;0>:ud     r26.0<0;0>:ud     r4.3<0>:ud       {I@4}
(W)     add3 (1|M0)              r90.5<1>:ud   r29.0<0;0>:ud     r26.0<0;0>:ud     r4.5<0>:ud       {I@2}
(~f0.1) goto (8|M0)                          L1680                  L1680                
L1640:
        mov (8|M0)               r96.0<1>:ud   0x0:ud                             
        mov (8|M0)               r97.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L1680                  L5176                
L1680:
        join (8|M0)                          L5176                                
L1696:
        shr (8|M0)               r98.0<1>:ud   r95.0<1;1,0>:uw   1:w              
        shl (8|M0)               r2.0<1>:d     r95.0<1;1,0>:uw   4:w              
(W)     mov (1|M0)               r90.6<1>:d    0:w                              
        mov (8|M0)               r97.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r96.0<1>:f    0.0:f                               {Compacted,I@6}
(W)     mov (2|M0)               r95.4<1>:d    r113.0<1;1,0>:d                 
        add (8|M0)               r99.0<1>:d    r98.0<1;1,0>:d    4:w               {Compacted,I@4}
        and (8|M0)               r100.0<1>:d   r2.0<1;1,0>:d     16:w               {Compacted,I@4}
L1792:
(W)     mov (1|M0)               r2.0<2>:d     r95.5<0;1,0>:d                   {I@3}
(W)     mov (1|M0)               r2.1<2>:d     r90.4<0;1,0>:d                  
(W)     mov (1|M0)               r3.0<2>:d     r95.4<0;1,0>:d                  
(W)     mov (2|M0)               r7.0<1>:f     r2.0<1;1,0>:f                    {Compacted,A@2}
(W)     mov (1|M0)               r3.1<2>:d     r90.5<0;1,0>:d                  
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r101     r7      null:0  0x0            0x0220D580           {$8} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (2|M0)               r8.0<1>:f     r3.0<1;1,0>:f                    {Compacted,A@1}
        shl (8|M0)               r6.0<1>:uw    r98.0<2;1,0>:uw   0x2:uw              {Compacted}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r103     r8      null:0  0x0            0x0220D580           {$9} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r6.0<1;1,0>:uw    0xCA0:uw              {A@1}
        shl (8|M0)               r10.0<1>:uw   r99.0<2;1,0>:uw   0x2:uw              {Compacted}
(W)     addc (1|M0)              r109.0<1>:ud  r95.5<0;1,0>:ud   r1.6<0;1,0>:ud              {AccWrEn}
(W)     mov (1|M0)               r91.5<1>:d    15:w                              
(W)     mov (1|M0)               r16.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r110.0<1>:ud  r95.4<0;1,0>:ud   r1.6<0;1,0>:ud              {AccWrEn}
(W)     mov (1|M0)               r91.6<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r21.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r91.7<1>:d    0:w                              
(W)     add (1|M0)               r90.7<1>:ud   r16.0<0;1,0>:ud   r90.4<0;1,0>:ud  {I@4}
(W)     add (1|M0)               r91.4<1>:ud   r21.0<0;1,0>:ud   r90.5<0;1,0>:ud  {I@3}
        mov (8|M0)               r9.0<1>:d     r[a0.0]<1,0>:d                   {$8.dst}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r10.0<1;1,0>:uw   0xCA0:uw              {A@1}
        shr (8|M0)               r14.0<1>:ud   r9.0<1;1,0>:ud    r100.0<1;1,0>:d  {I@3}
        mov (8|M0)               r17.0<1>:w    r14.0<2;1,0>:w                   {I@1}
        mov (8|M0)               r11.0<1>:d    r[a0.0]<1,0>:d                  
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r6.0<1;1,0>:uw    0xCE0:uw              {A@1}
        shr (8|M0)               r19.0<1>:ud   r11.0<1;1,0>:ud   r100.0<1;1,0>:d  {I@3}
        mov (8|M0)               r105.0<1>:f   r17.0<1;1,0>:hf                 
        and (8|M0)               r107.0<1>:d   r19.0<1;1,0>:d    0xFFFF:uw              {I@1}
        mov (8|M0)               r12.0<1>:d    r[a0.0]<1,0>:d                   {$9.dst}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r10.0<1;1,0>:uw   0xCE0:uw              {A@1}
        shr (8|M0)               r15.0<1>:ud   r12.0<1;1,0>:ud   r100.0<1;1,0>:d  {I@3}
        mov (8|M0)               r18.0<1>:w    r15.0<2;1,0>:w                   {I@1}
        mov (8|M0)               r13.0<1>:d    r[a0.0]<1,0>:d                  
        shr (8|M0)               r20.0<1>:ud   r13.0<1;1,0>:ud   r100.0<1;1,0>:d  {I@1}
        mov (8|M0)               r106.0<1>:f   r18.0<1;1,0>:hf                 
        and (8|M0)               r108.0<1>:d   r20.0<1;1,0>:d    0xFFFF:uw              {I@1}
L2408:
// j is even on entry. Three 256-byte loads cover x (r112..119), gate (r19..26)
// and up (r120..127) for j and j+1. Both halves finish before the next loads.
// A packed byte selects two adjacent FP32 entries at byte offset 8*index.
// Each native SIMD8 lane owns one row. The two scale groups accumulate in order.
(W)     shl (1|M0)               r9.0<1>:d     r91.7<0;1,0>:d    9:w               {A@1}
(W)     send.ugm (1|M0) r112 r4 null:0 0x0 0x0280F580 {A@1,$10}
(W)     addc (1|M0)              r11.0<1>:ud   r109.0<0;1,0>:ud  r9.0<0;1,0>:ud   {AccWrEn,A@1}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r13.0<1>:ud   r110.0<0;1,0>:ud  r9.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r15.0<2>:f    r11.0<0;1,0>:f                   {Compacted,I@3}
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r15.1<2>:ud   r12.0<0;1,0>:ud   r90.7<0;1,0>:ud  {I@3}
(W)     mov (1|M0)               r16.0<2>:f    r13.0<0;1,0>:f                   {Compacted,I@3}
(W)     add (1|M0)               r16.1<2>:ud   r14.0<0;1,0>:ud   r91.4<0;1,0>:ud  {I@2}
(W)     mov (2|M0)               r17.0<1>:f    r15.0<1;1,0>:f                   {Compacted,A@2}
(W)     mov (2|M0)               r18.0<1>:f    r16.0<1;1,0>:f                   {Compacted,A@1}
(W)     send.ugm (1|M0) r19 r17 null:0 0x0 0x0280F580 {A@2,$11}
(W)     send.ugm (1|M0) r120 r18 null:0 0x0 0x0280F580 {A@1,$12}
(W)     shl (1|M0)               r72.0<1>:d    r91.7<0;1,0>:d    2:w               {A@1}
        shl (8|M0) r35.0<1>:d r19.0<4;1,0>:ub 3:w {$11.dst}
        shl (8|M0) r36.0<1>:d r120.0<4;1,0>:ub 3:w {$12.dst}
        send.slm (8|M0)          r42      r35     null:0  0x0            0x02201500           {A@1,$0} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r46      r36     null:0  0x0            0x02201500           {A@1,$1} // wr:1+0, rd:2; load.slm.d32x2.a32
        shl (8|M0) r48.0<1>:d r19.1<4;1,0>:ub 3:w
        shl (8|M0) r49.0<1>:d r120.1<4;1,0>:ub 3:w
        send.slm (8|M0)          r50      r48     null:0  0x0            0x02201500           {A@1,$2} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r54      r49     null:0  0x0            0x02201500           {A@1,$3} // wr:1+0, rd:2; load.slm.d32x2.a32
        shl (8|M0) r56.0<1>:d r19.2<4;1,0>:ub 3:w
        shl (8|M0) r57.0<1>:d r120.2<4;1,0>:ub 3:w
        sync.nop                             null                             {Compacted,$0.dst}
// Paired bytes return (x0,x1) then (x16,x17). Read the middle registers in reverse
// order to preserve the original x0,x16,x1,x17 FMA sequence.
        mad (8|M0)               acc0.0<1>:f   r91.6<0;0>:f      r42.0<1;0>:f      r112.0<0>:f       {Compacted,$10.dst}
        mad (8|M0)               acc1.0<1>:f   r91.6<0;0>:f      r46.0<1;0>:f      r112.0<0>:f       {Compacted,$1.dst}
        sync.nop                             null                             {Compacted,I@2}
        send.slm (8|M0)          r70      r56     null:0  0x0            0x02201500           {$4} // wr:1+0, rd:2; load.slm.d32x2.a32
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r74      r57     null:0  0x0            0x02201500           {$5} // wr:1+0, rd:2; load.slm.d32x2.a32
        shl (8|M0) r76.0<1>:d r19.3<4;1,0>:ub 3:w
        shl (8|M0) r77.0<1>:d r120.3<4;1,0>:ub 3:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r50.0<1;0>:f      r114.0<0>:f       {Compacted,$2.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r54.0<1;0>:f      r114.0<0>:f       {Compacted,$3.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r43.0<1;0>:f      r112.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r47.0<1;0>:f      r112.1<0>:f       {Compacted}
        sync.nop                             null                             {Compacted,I@2}
        send.slm (8|M0)          r82      r76     null:0  0x0            0x02201500           {$6} // wr:1+0, rd:2; load.slm.d32x2.a32
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r86      r77     null:0  0x0            0x02201500           {$7} // wr:1+0, rd:2; load.slm.d32x2.a32
        shl (8|M0) r88.0<1>:d r20.0<4;1,0>:ub 3:w
        shl (8|M0) r2.0<1>:d r121.0<4;1,0>:ub 3:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r51.0<1;0>:f      r114.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r55.0<1;0>:f      r114.1<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r70.0<1;0>:f      r112.2<0>:f       {Compacted,$4.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r74.0<1;0>:f      r112.2<0>:f       {Compacted,$5.dst}
        sync.nop                             null                             {Compacted,I@2}
        sync.nop                             null                             {Compacted,$15.src}
        send.slm (8|M0)          r38      r88     null:0  0x0            0x02201500           {$8} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r42      r2      null:0  0x0            0x02201500           {A@1,$9} // wr:1+0, rd:2; load.slm.d32x2.a32
        shl (8|M0) r44.0<1>:d r20.1<4;1,0>:ub 3:w
        shl (8|M0) r45.0<1>:d r121.1<4;1,0>:ub 3:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r82.0<1;0>:f      r114.2<0>:f       {Compacted,$6.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r86.0<1;0>:f      r114.2<0>:f       {Compacted,$7.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r71.0<1;0>:f      r112.3<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r75.0<1;0>:f      r112.3<0>:f       {Compacted}
        send.slm (8|M0)          r50      r44     null:0  0x0            0x02201500           {A@1,$10} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r54      r45     null:0  0x0            0x02201500           {A@1,$11} // wr:1+0, rd:2; load.slm.d32x2.a32
        shl (8|M0) r56.0<1>:d r20.2<4;1,0>:ub 3:w
        shl (8|M0) r57.0<1>:d r121.2<4;1,0>:ub 3:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r83.0<1;0>:f      r114.3<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r87.0<1;0>:f      r114.3<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r38.0<1;0>:f      r112.4<0>:f       {Compacted,$8.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r42.0<1;0>:f      r112.4<0>:f       {Compacted,$9.dst}
        send.slm (8|M0)          r70      r56     null:0  0x0            0x02201500           {A@1,$12} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r74      r57     null:0  0x0            0x02201500           {A@1,$13} // wr:1+0, rd:2; load.slm.d32x2.a32
        shl (8|M0) r76.0<1>:d r20.3<4;1,0>:ub 3:w
        shl (8|M0) r77.0<1>:d r121.3<4;1,0>:ub 3:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r50.0<1;0>:f      r114.4<0>:f       {Compacted,$10.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r54.0<1;0>:f      r114.4<0>:f       {Compacted,$11.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r39.0<1;0>:f      r112.5<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r43.0<1;0>:f      r112.5<0>:f       {Compacted}
        send.slm (8|M0)          r82      r76     null:0  0x0            0x02201500           {A@1,$0} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r86      r77     null:0  0x0            0x02201500           {A@1,$1} // wr:1+0, rd:2; load.slm.d32x2.a32
        shl (8|M0) r88.0<1>:d r21.0<4;1,0>:ub 3:w
        shl (8|M0) r2.0<1>:d r122.0<4;1,0>:ub 3:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r51.0<1;0>:f      r114.5<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r55.0<1;0>:f      r114.5<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r70.0<1;0>:f      r112.6<0>:f       {Compacted,$12.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r74.0<1;0>:f      r112.6<0>:f       {Compacted,$13.dst}
        sync.nop                             null                             {Compacted,I@2}
        send.slm (8|M0)          r30      r88     null:0  0x0            0x02201500           {$2} // wr:1+0, rd:2; load.slm.d32x2.a32
        sync.nop                             null                             {Compacted,I@1}
        sync.nop                             null                             {Compacted,$14.src}
        send.slm (8|M0)          r34      r2      null:0  0x0            0x02201500           {$3} // wr:1+0, rd:2; load.slm.d32x2.a32
        shl (8|M0) r36.0<1>:d r21.1<4;1,0>:ub 3:w
        shl (8|M0) r38.0<1>:d r122.1<4;1,0>:ub 3:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r82.0<1;0>:f      r114.6<0>:f       {Compacted,$0.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r86.0<1;0>:f      r114.6<0>:f       {Compacted,$1.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r71.0<1;0>:f      r112.7<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r75.0<1;0>:f      r112.7<0>:f       {Compacted}
        sync.nop                             null                             {Compacted,I@2}
        send.slm (8|M0)          r46      r36     null:0  0x0            0x02201500           {$4} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r50      r38     null:0  0x0            0x02201500           {A@1,$5} // wr:1+0, rd:2; load.slm.d32x2.a32
        shl (8|M0) r52.0<1>:d r21.2<4;1,0>:ub 3:w
        shl (8|M0) r53.0<1>:d r122.2<4;1,0>:ub 3:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r83.0<1;0>:f      r114.7<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r87.0<1;0>:f      r114.7<0>:f       {Compacted}
        sync.nop                             null                             {Compacted,$2.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r30.0<1;0>:f      r113.0<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r34.0<1;0>:f      r113.0<0>:f       {Compacted,$3.dst}
        sync.nop                             null                             {Compacted,I@2}
        send.slm (8|M0)          r58      r52     null:0  0x0            0x02201500           {$6} // wr:1+0, rd:2; load.slm.d32x2.a32
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r62      r53     null:0  0x0            0x02201500           {$7} // wr:1+0, rd:2; load.slm.d32x2.a32
        shl (8|M0) r64.0<1>:d r21.3<4;1,0>:ub 3:w
        shl (8|M0) r65.0<1>:d r122.3<4;1,0>:ub 3:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r46.0<1;0>:f      r115.0<0>:f       {Compacted,$4.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r50.0<1;0>:f      r115.0<0>:f       {Compacted,$5.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r31.0<1;0>:f      r113.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r35.0<1;0>:f      r113.1<0>:f       {Compacted}
        sync.nop                             null                             {Compacted,I@2}
        send.slm (8|M0)          r78      r64     null:0  0x0            0x02201500           {$8} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r82      r65     null:0  0x0            0x02201500           {A@1,$9} // wr:1+0, rd:2; load.slm.d32x2.a32
        shl (8|M0) r84.0<1>:d r22.0<4;1,0>:ub 3:w
        shl (8|M0) r85.0<1>:d r123.0<4;1,0>:ub 3:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r47.0<1;0>:f      r115.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r51.0<1;0>:f      r115.1<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r58.0<1;0>:f      r113.2<0>:f       {Compacted,$6.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r62.0<1;0>:f      r113.2<0>:f       {Compacted,$7.dst}
        sync.nop                             null                             {Compacted,I@2}
        send.slm (8|M0)          r14      r84     null:0  0x0            0x02201500           {$10} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r30      r85     null:0  0x0            0x02201500           {A@1,$11} // wr:1+0, rd:2; load.slm.d32x2.a32
        shl (8|M0) r33.0<1>:d r123.1<4;1,0>:ub 3:w
        shl (8|M0) r32.0<1>:d r22.1<4;1,0>:ub 3:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r78.0<1;0>:f      r115.2<0>:f       {Compacted,$8.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r82.0<1;0>:f      r115.2<0>:f       {Compacted,$9.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r59.0<1;0>:f      r113.3<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r63.0<1;0>:f      r113.3<0>:f       {Compacted}
        send.slm (8|M0)          r50      r33     null:0  0x0            0x02201500           {A@1,$12} // wr:1+0, rd:2; load.slm.d32x2.a32
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r46      r32     null:0  0x0            0x02201500           {$13} // wr:1+0, rd:2; load.slm.d32x2.a32
        shl (8|M0) r52.0<1>:d r22.2<4;1,0>:ub 3:w
        shl (8|M0) r53.0<1>:d r123.2<4;1,0>:ub 3:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r79.0<1;0>:f      r115.3<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r83.0<1;0>:f      r115.3<0>:f       {Compacted}
(W)     shl (1|M0)               r56.0<1>:d    r91.7<0;1,0>:d    1:w               {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r113.4<0>:f       {Compacted,$10.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r30.0<1;0>:f      r113.4<0>:f       {Compacted,$11.dst}
        send.slm (8|M0)          r62      r52     null:0  0x0            0x02201500           {A@1,$14} // wr:1+0, rd:2; load.slm.d32x2.a32
        sync.nop                             null                             {Compacted,I@2}
        send.slm (8|M0)          r66      r53     null:0  0x0            0x02201500           {$15} // wr:1+0, rd:2; load.slm.d32x2.a32
        shl (8|M0) r68.0<1>:d r22.3<4;1,0>:ub 3:w
        shl (8|M0) r69.0<1>:d r123.3<4;1,0>:ub 3:w
        shr (8|M0)               r60.0<1>:ud   r107.0<1;1,0>:ud  r56.0<0;1,0>:d   {A@1}
        shr (8|M0)               r61.0<1>:ud   r108.0<1;1,0>:ud  r56.0<0;1,0>:d
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r46.0<1;0>:f      r115.4<0>:f       {Compacted,$13.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r50.0<1;0>:f      r115.4<0>:f       {Compacted,$12.dst}
        shl (8|M0)               r60.0<1>:d    r60.0<1;1,0>:d    4:w               {Compacted,A@1}
        shl (8|M0)               r61.0<1>:d    r61.0<1;1,0>:d    4:w               {Compacted,A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r15.0<1;0>:f      r113.5<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r31.0<1;0>:f      r113.5<0>:f       {Compacted}
        send.slm (8|M0)          r82      r68     null:0  0x0            0x02201500           {A@4,$0} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r86      r69     null:0  0x0            0x02201500           {A@3,$1} // wr:1+0, rd:2; load.slm.d32x2.a32
        shr (8|M0)               acc2.0<1>:ud  r102.0<1;1,0>:ud  r72.0<0;1,0>:d
        shr (8|M0)               r78.0<1>:ud   r104.0<1;1,0>:ud  r72.0<0;1,0>:d
        and (8|M0)               r60.0<1>:d    r60.0<1;1,0>:d    48:w               {Compacted,A@1}
        and (8|M0)               r61.0<1>:d    r61.0<1;1,0>:d    48:w               {Compacted,A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r47.0<1;0>:f      r115.5<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r51.0<1;0>:f      r115.5<0>:f       {Compacted}
        bfn.0xF8 (8|M0)          r60.0<1>:ud   acc2.0<1;0>:ud    r91.5<0;0>:ud     r60.0<1>:ud      {A@1} // s0&s1|s2
        bfn.0xF8 (8|M0)          r61.0<1>:ud   r78.0<1;0>:ud     r91.5<0;0>:ud     r61.0<1>:ud      {A@1} // s0&s1|s2
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r62.0<1;0>:f      r113.6<0>:f       {Compacted,$14.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r66.0<1;0>:f      r113.6<0>:f       {Compacted,$15.dst}
        add (8|M0)               r60.0<1>:d    r60.0<1;1,0>:d    -32:w               {Compacted,I@2}
        add (8|M0)               r61.0<1>:d    r61.0<1;1,0>:d    -32:w               {Compacted,I@2}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     r82.0<1;0>:f      r115.6<0>:f       {Compacted,$0.dst}
        mad (8|M0)               r8.0<1>:f     acc1.0<1;0>:f     r86.0<1;0>:f      r115.6<0>:f       {Compacted,$1.dst}
(W)     addc (1|M0)              r15.0<1>:ud   r4.0<0;1,0>:ud    0x80:ud              {AccWrEn,A@1}
        mov (8|M0)               r11.0<1>:f    r60.0<1;1,0>:d                   {Compacted,I@3}
        mov (8|M0)               r14.0<1>:f    r61.0<1;1,0>:d                   {Compacted,I@2}
        mad (8|M0)               acc2.0<1>:f   r7.0<1;0>:f       r63.0<1;0>:f      r113.7<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r8.0<1;0>:f       r67.0<1;0>:f      r113.7<0>:f       {Compacted}
(W)     mov (1|M0)               r18.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        mul (8|M0)               r11.0<1>:f    r105.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,F@4}
        mul (8|M0)               r14.0<1>:f    r106.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,F@4}
        mad (8|M0)               acc0.0<1>:f   acc2.0<1;0>:f     r83.0<1;0>:f      r115.7<0>:f       {Compacted,A@1}
        mad (8|M0)               acc1.0<1>:f   acc3.0<1;0>:f     r87.0<1;0>:f      r115.7<0>:f       {Compacted}
(W)     mov (1|M0)               r4.0<2>:f     r15.0<0;1,0>:f                   {Compacted}
(W)     add (1|M0)               r4.1<2>:ud    r18.0<0;1,0>:ud   r4.1<0;1,0>:ud
        mad (8|M0)               r96.0<1>:f    r96.0<1;0>:f      acc0.0<1;0>:f     r11.0<1>:f       {Compacted,F@5}
        mad (8|M0)               r97.0<1>:f    r97.0<1;0>:f      acc1.0<1;0>:f     r14.0<1>:f       {Compacted,F@5}
// Reuse the upper four GRFs of each load with the next scale.
(W)     add (1|M0)               r91.7<1>:d    r91.7<0;1,0>:d    1:w
(W)     shl (1|M0)               r72.0<1>:d    r91.7<0;1,0>:d    2:w               {A@1}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r91.7<0;1,0>:ud   0x7:uw
        shl (8|M0) r35.0<1>:d r23.0<4;1,0>:ub 3:w
        shl (8|M0) r36.0<1>:d r124.0<4;1,0>:ub 3:w
        send.slm (8|M0)          r42      r35     null:0  0x0            0x02201500           {A@1,$0} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r46      r36     null:0  0x0            0x02201500           {A@1,$1} // wr:1+0, rd:2; load.slm.d32x2.a32
        shl (8|M0) r48.0<1>:d r23.1<4;1,0>:ub 3:w
        shl (8|M0) r49.0<1>:d r124.1<4;1,0>:ub 3:w
        send.slm (8|M0)          r50      r48     null:0  0x0            0x02201500           {A@1,$2} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r54      r49     null:0  0x0            0x02201500           {A@1,$3} // wr:1+0, rd:2; load.slm.d32x2.a32
        shl (8|M0) r56.0<1>:d r23.2<4;1,0>:ub 3:w
        shl (8|M0) r57.0<1>:d r124.2<4;1,0>:ub 3:w
        sync.nop                             null                             {Compacted,$0.dst}
        mad (8|M0)               acc0.0<1>:f   r91.6<0;0>:f      r42.0<1;0>:f      r116.0<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r91.6<0;0>:f      r46.0<1;0>:f      r116.0<0>:f       {Compacted,$1.dst}
        sync.nop                             null                             {Compacted,I@2}
        send.slm (8|M0)          r70      r56     null:0  0x0            0x02201500           {$4} // wr:1+0, rd:2; load.slm.d32x2.a32
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r74      r57     null:0  0x0            0x02201500           {$5} // wr:1+0, rd:2; load.slm.d32x2.a32
        shl (8|M0) r76.0<1>:d r23.3<4;1,0>:ub 3:w
        shl (8|M0) r77.0<1>:d r124.3<4;1,0>:ub 3:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r50.0<1;0>:f      r118.0<0>:f       {Compacted,$2.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r54.0<1;0>:f      r118.0<0>:f       {Compacted,$3.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r43.0<1;0>:f      r116.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r47.0<1;0>:f      r116.1<0>:f       {Compacted}
        sync.nop                             null                             {Compacted,I@2}
        send.slm (8|M0)          r82      r76     null:0  0x0            0x02201500           {$6} // wr:1+0, rd:2; load.slm.d32x2.a32
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r86      r77     null:0  0x0            0x02201500           {$7} // wr:1+0, rd:2; load.slm.d32x2.a32
        shl (8|M0) r88.0<1>:d r24.0<4;1,0>:ub 3:w
        shl (8|M0) r2.0<1>:d r125.0<4;1,0>:ub 3:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r51.0<1;0>:f      r118.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r55.0<1;0>:f      r118.1<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r70.0<1;0>:f      r116.2<0>:f       {Compacted,$4.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r74.0<1;0>:f      r116.2<0>:f       {Compacted,$5.dst}
        sync.nop                             null                             {Compacted,I@2}
        sync.nop                             null                             {Compacted,$15.src}
        send.slm (8|M0)          r38      r88     null:0  0x0            0x02201500           {$8} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r42      r2      null:0  0x0            0x02201500           {A@1,$9} // wr:1+0, rd:2; load.slm.d32x2.a32
        shl (8|M0) r44.0<1>:d r24.1<4;1,0>:ub 3:w
        shl (8|M0) r45.0<1>:d r125.1<4;1,0>:ub 3:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r82.0<1;0>:f      r118.2<0>:f       {Compacted,$6.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r86.0<1;0>:f      r118.2<0>:f       {Compacted,$7.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r71.0<1;0>:f      r116.3<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r75.0<1;0>:f      r116.3<0>:f       {Compacted}
        send.slm (8|M0)          r50      r44     null:0  0x0            0x02201500           {A@1,$10} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r54      r45     null:0  0x0            0x02201500           {A@1,$11} // wr:1+0, rd:2; load.slm.d32x2.a32
        shl (8|M0) r56.0<1>:d r24.2<4;1,0>:ub 3:w
        shl (8|M0) r57.0<1>:d r125.2<4;1,0>:ub 3:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r83.0<1;0>:f      r118.3<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r87.0<1;0>:f      r118.3<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r38.0<1;0>:f      r116.4<0>:f       {Compacted,$8.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r42.0<1;0>:f      r116.4<0>:f       {Compacted,$9.dst}
        send.slm (8|M0)          r70      r56     null:0  0x0            0x02201500           {A@1,$12} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r74      r57     null:0  0x0            0x02201500           {A@1,$13} // wr:1+0, rd:2; load.slm.d32x2.a32
        shl (8|M0) r76.0<1>:d r24.3<4;1,0>:ub 3:w
        shl (8|M0) r77.0<1>:d r125.3<4;1,0>:ub 3:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r50.0<1;0>:f      r118.4<0>:f       {Compacted,$10.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r54.0<1;0>:f      r118.4<0>:f       {Compacted,$11.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r39.0<1;0>:f      r116.5<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r43.0<1;0>:f      r116.5<0>:f       {Compacted}
        send.slm (8|M0)          r82      r76     null:0  0x0            0x02201500           {A@1,$0} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r86      r77     null:0  0x0            0x02201500           {A@1,$1} // wr:1+0, rd:2; load.slm.d32x2.a32
        shl (8|M0) r88.0<1>:d r25.0<4;1,0>:ub 3:w
        shl (8|M0) r2.0<1>:d r126.0<4;1,0>:ub 3:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r51.0<1;0>:f      r118.5<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r55.0<1;0>:f      r118.5<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r70.0<1;0>:f      r116.6<0>:f       {Compacted,$12.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r74.0<1;0>:f      r116.6<0>:f       {Compacted,$13.dst}
        sync.nop                             null                             {Compacted,I@2}
        send.slm (8|M0)          r30      r88     null:0  0x0            0x02201500           {$2} // wr:1+0, rd:2; load.slm.d32x2.a32
        sync.nop                             null                             {Compacted,I@1}
        sync.nop                             null                             {Compacted,$14.src}
        send.slm (8|M0)          r34      r2      null:0  0x0            0x02201500           {$3} // wr:1+0, rd:2; load.slm.d32x2.a32
        shl (8|M0) r36.0<1>:d r25.1<4;1,0>:ub 3:w
        shl (8|M0) r38.0<1>:d r126.1<4;1,0>:ub 3:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r82.0<1;0>:f      r118.6<0>:f       {Compacted,$0.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r86.0<1;0>:f      r118.6<0>:f       {Compacted,$1.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r71.0<1;0>:f      r116.7<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r75.0<1;0>:f      r116.7<0>:f       {Compacted}
        sync.nop                             null                             {Compacted,I@2}
        send.slm (8|M0)          r46      r36     null:0  0x0            0x02201500           {$4} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r50      r38     null:0  0x0            0x02201500           {A@1,$5} // wr:1+0, rd:2; load.slm.d32x2.a32
        shl (8|M0) r52.0<1>:d r25.2<4;1,0>:ub 3:w
        shl (8|M0) r53.0<1>:d r126.2<4;1,0>:ub 3:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r83.0<1;0>:f      r118.7<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r87.0<1;0>:f      r118.7<0>:f       {Compacted}
        sync.nop                             null                             {Compacted,$2.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r30.0<1;0>:f      r117.0<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r34.0<1;0>:f      r117.0<0>:f       {Compacted,$3.dst}
        sync.nop                             null                             {Compacted,I@2}
        send.slm (8|M0)          r58      r52     null:0  0x0            0x02201500           {$6} // wr:1+0, rd:2; load.slm.d32x2.a32
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r62      r53     null:0  0x0            0x02201500           {$7} // wr:1+0, rd:2; load.slm.d32x2.a32
        shl (8|M0) r64.0<1>:d r25.3<4;1,0>:ub 3:w
        shl (8|M0) r65.0<1>:d r126.3<4;1,0>:ub 3:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r46.0<1;0>:f      r119.0<0>:f       {Compacted,$4.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r50.0<1;0>:f      r119.0<0>:f       {Compacted,$5.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r31.0<1;0>:f      r117.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r35.0<1;0>:f      r117.1<0>:f       {Compacted}
        sync.nop                             null                             {Compacted,I@2}
        send.slm (8|M0)          r78      r64     null:0  0x0            0x02201500           {$8} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r82      r65     null:0  0x0            0x02201500           {A@1,$9} // wr:1+0, rd:2; load.slm.d32x2.a32
        shl (8|M0) r84.0<1>:d r26.0<4;1,0>:ub 3:w
        shl (8|M0) r85.0<1>:d r127.0<4;1,0>:ub 3:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r47.0<1;0>:f      r119.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r51.0<1;0>:f      r119.1<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r58.0<1;0>:f      r117.2<0>:f       {Compacted,$6.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r62.0<1;0>:f      r117.2<0>:f       {Compacted,$7.dst}
        sync.nop                             null                             {Compacted,I@2}
        send.slm (8|M0)          r14      r84     null:0  0x0            0x02201500           {$10} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r30      r85     null:0  0x0            0x02201500           {A@1,$11} // wr:1+0, rd:2; load.slm.d32x2.a32
        shl (8|M0) r33.0<1>:d r127.1<4;1,0>:ub 3:w
        shl (8|M0) r32.0<1>:d r26.1<4;1,0>:ub 3:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r78.0<1;0>:f      r119.2<0>:f       {Compacted,$8.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r82.0<1;0>:f      r119.2<0>:f       {Compacted,$9.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r59.0<1;0>:f      r117.3<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r63.0<1;0>:f      r117.3<0>:f       {Compacted}
        send.slm (8|M0)          r50      r33     null:0  0x0            0x02201500           {A@1,$12} // wr:1+0, rd:2; load.slm.d32x2.a32
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r46      r32     null:0  0x0            0x02201500           {$13} // wr:1+0, rd:2; load.slm.d32x2.a32
        shl (8|M0) r52.0<1>:d r26.2<4;1,0>:ub 3:w
        shl (8|M0) r53.0<1>:d r127.2<4;1,0>:ub 3:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r79.0<1;0>:f      r119.3<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r83.0<1;0>:f      r119.3<0>:f       {Compacted}
(W)     shl (1|M0)               r56.0<1>:d    r91.7<0;1,0>:d    1:w               {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r117.4<0>:f       {Compacted,$10.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r30.0<1;0>:f      r117.4<0>:f       {Compacted,$11.dst}
        send.slm (8|M0)          r62      r52     null:0  0x0            0x02201500           {A@1,$14} // wr:1+0, rd:2; load.slm.d32x2.a32
        sync.nop                             null                             {Compacted,I@2}
        send.slm (8|M0)          r66      r53     null:0  0x0            0x02201500           {$15} // wr:1+0, rd:2; load.slm.d32x2.a32
        shl (8|M0) r68.0<1>:d r26.3<4;1,0>:ub 3:w
        shl (8|M0) r69.0<1>:d r127.3<4;1,0>:ub 3:w
        shr (8|M0)               r60.0<1>:ud   r107.0<1;1,0>:ud  r56.0<0;1,0>:d   {A@1}
        shr (8|M0)               r61.0<1>:ud   r108.0<1;1,0>:ud  r56.0<0;1,0>:d
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r46.0<1;0>:f      r119.4<0>:f       {Compacted,$13.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r50.0<1;0>:f      r119.4<0>:f       {Compacted,$12.dst}
        shl (8|M0)               r60.0<1>:d    r60.0<1;1,0>:d    4:w               {Compacted,A@1}
        shl (8|M0)               r61.0<1>:d    r61.0<1;1,0>:d    4:w               {Compacted,A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r15.0<1;0>:f      r117.5<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r31.0<1;0>:f      r117.5<0>:f       {Compacted}
        send.slm (8|M0)          r82      r68     null:0  0x0            0x02201500           {A@4,$0} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r86      r69     null:0  0x0            0x02201500           {A@3,$1} // wr:1+0, rd:2; load.slm.d32x2.a32
        shr (8|M0)               acc2.0<1>:ud  r102.0<1;1,0>:ud  r72.0<0;1,0>:d
        shr (8|M0)               r78.0<1>:ud   r104.0<1;1,0>:ud  r72.0<0;1,0>:d
        and (8|M0)               r60.0<1>:d    r60.0<1;1,0>:d    48:w               {Compacted,A@1}
        and (8|M0)               r61.0<1>:d    r61.0<1;1,0>:d    48:w               {Compacted,A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r47.0<1;0>:f      r119.5<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r51.0<1;0>:f      r119.5<0>:f       {Compacted}
        bfn.0xF8 (8|M0)          r60.0<1>:ud   acc2.0<1;0>:ud    r91.5<0;0>:ud     r60.0<1>:ud      {A@1} // s0&s1|s2
        bfn.0xF8 (8|M0)          r61.0<1>:ud   r78.0<1;0>:ud     r91.5<0;0>:ud     r61.0<1>:ud      {A@1} // s0&s1|s2
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r62.0<1;0>:f      r117.6<0>:f       {Compacted,$14.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r66.0<1;0>:f      r117.6<0>:f       {Compacted,$15.dst}
        add (8|M0)               r60.0<1>:d    r60.0<1;1,0>:d    -32:w               {Compacted,I@2}
        add (8|M0)               r61.0<1>:d    r61.0<1;1,0>:d    -32:w               {Compacted,I@2}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     r82.0<1;0>:f      r119.6<0>:f       {Compacted,$0.dst}
        mad (8|M0)               r8.0<1>:f     acc1.0<1;0>:f     r86.0<1;0>:f      r119.6<0>:f       {Compacted,$1.dst}
(W)     addc (1|M0)              r15.0<1>:ud   r4.0<0;1,0>:ud    0x80:ud              {AccWrEn,A@1}
        mov (8|M0)               r11.0<1>:f    r60.0<1;1,0>:d                   {Compacted,I@3}
        mov (8|M0)               r14.0<1>:f    r61.0<1;1,0>:d                   {Compacted,I@2}
        mad (8|M0)               acc2.0<1>:f   r7.0<1;0>:f       r63.0<1;0>:f      r117.7<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r8.0<1;0>:f       r67.0<1;0>:f      r117.7<0>:f       {Compacted}
(W)     mov (1|M0)               r18.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        mul (8|M0)               r11.0<1>:f    r105.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,F@4}
        mul (8|M0)               r14.0<1>:f    r106.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,F@4}
        mad (8|M0)               acc0.0<1>:f   acc2.0<1;0>:f     r83.0<1;0>:f      r119.7<0>:f       {Compacted,A@1}
        mad (8|M0)               acc1.0<1>:f   acc3.0<1;0>:f     r87.0<1;0>:f      r119.7<0>:f       {Compacted}
(W)     mov (1|M0)               r4.0<2>:f     r15.0<0;1,0>:f                   {Compacted}
(W)     add (1|M0)               r4.1<2>:ud    r18.0<0;1,0>:ud   r4.1<0;1,0>:ud
        mad (8|M0)               r96.0<1>:f    r96.0<1;0>:f      acc0.0<1;0>:f     r11.0<1>:f       {Compacted,F@5}
        mad (8|M0)               r97.0<1>:f    r97.0<1;0>:f      acc1.0<1;0>:f     r14.0<1>:f       {Compacted,F@5}
(~f1.1) goto (8|M0)                          L4984                  L4984
L4952:
(W)     add (1|M0)               r91.7<1>:d    r91.7<0;1,0>:d    1:w
(W)     jmpi                                 L2408
L4984:
        join (8|M0)                          L5176                                
L5000:
(W)     add (1|M0)               r90.6<1>:d    r90.6<0;1,0>:d    1:w              
(W)     addc (1|M0)              r111.0<1>:ud  r95.5<0;1,0>:ud   0x1100:ud              {AccWrEn,A@1}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r90.6<0;1,0>:ud   r90.3<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r112.0<1>:ud  r95.4<0;1,0>:ud   0x1100:ud              {AccWrEn}
(W)     add (1|M0)               r90.4<1>:ud   r2.0<0;1,0>:ud    r90.4<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r90.5<1>:ud   r3.0<0;1,0>:ud    r90.5<0;1,0>:ud  {I@1}
(~f0.0) goto (8|M0)                          L5176                  L5176                
L5128:
(W)     mov (1|M0)               r95.4<1>:d    r112.0<0;1,0>:d                 
(W)     mov (1|M0)               r95.5<1>:d    r111.0<0;1,0>:d                 
(W)     jmpi                                 L1792                                
L5176:
        join (8|M0)                          L5496                                
L5192:
(W)     mul (1|M0)               acc0.0<1>:ud  r90.2<0;1,0>:ud   r5.6<0;1,0>:uw  
(W)     mach (1|M0)              r8.0<1>:ud    r90.2<0;1,0>:ud   r5.3<0;1,0>:ud   {AccWrEn}
        mul (8|M0)               r2.0<1>:f     r96.0<1;1,0>:f    -1.442695e+00:f              
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,A@1}
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {$2}
(W)     addc (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r90.1<0;1,0>:ud  {AccWrEn,I@1}
        mov (8|M0)               r12.0<1>:d    r95.0<1;1,0>:uw                 
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$2.dst}
        addc (8|M0)              r13.0<1>:ud   r9.0<0;1,0>:ud    r12.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     add (1|M0)               r11.0<1>:ud   r10.0<0;1,0>:ud   r8.0<0;1,0>:ud   {Compacted,I@2}
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {$3}
        shl (8|M0)               r15.0<1>:d    r13.0<1;1,0>:d    2:w               {Compacted,I@2}
        add (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud  r11.0<0;1,0>:ud  {I@2}
        shr (8|M0)               r13.0<1>:ud   r13.0<1;1,0>:ud   30:w              
        addc (8|M0)              r16.0<1>:ud   r15.0<1;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@3}
        mul (8|M0)               acc2.0<1>:f   r96.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$3.dst}
        mov (8|M0)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        or (8|M0)                r14.0<1>:d    r14.0<1;1,0>:d    r13.0<1;1,0>:d   {Compacted,I@2}
        mul (8|M0)               r6.0<1>:f     acc2.0<1;1,0>:f   r97.0<1;1,0>:f   {Compacted}
        add3 (8|M0)              r18.1<2>:ud   r17.0<1;0>:ud     r14.0<1;0>:ud     r5.1<0>:ud       {I@1}
        mov (8|M0)               r18.0<2>:d    r16.0<1;1,0>:d                  
        send.ugm (8|M0)          null     r18     r6:1    0x0            0x04000584           {A@1,$4} // wr:2+1, rd:0; store.ugm.d32.a64
L5496:
        join (8|M0)                          L5512                                
L5512:
(W)     mov (8|M0)               r127.0<1>:f   r89.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L5536:
(W)     mov (16|M0)              null<1>:ud    0x46F50258:ud                             
(W)     mov (16|M0)              null<1>:ud    0x9E61186B:ud                             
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
