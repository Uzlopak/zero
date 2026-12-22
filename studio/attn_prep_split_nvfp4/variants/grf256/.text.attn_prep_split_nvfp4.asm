// Variant grf256: the shipped attn_prep_split_nvfp4.cl compiled with -cl-intel-256-GRF-per-thread (ocloc disasm, not hand-edited).
L0:
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r255.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x80:ud              {I@2}
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mad (1|M0)               r255.2<1>:ud  r255.2<0;0>:ud    r255.0<0;0>:uw    0x60:uw              {I@1}
(W)     mov (8|M0)               r4.0<1>:ud    r1.0<1;1,0>:ud                  
(W)     send.dc0 (8|M0)          r1       r255    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x40:uw              {$0.src}
(W)     send.dc0 (8|M0)          r3       r255    null:0  0x0            0x021842FD           {A@1,$1} // wr:1h+0, rd:1; oword aligned block read x2
        nop                    
        nop                    
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud                              {$1.src}
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r5       r255    null:0  0x0            0x024844FD           {A@1,$2} // wr:1h+0, rd:4; oword aligned block read x8
(W)     mov (8|M0)               r29.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r8.3<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r2.0<1>:ud    4:w                               {$0.dst}
(W)     mov (1|M0)               r42.0<1>:d    r29.6<0;1,0>:d                   {I@4}
(W)     send.ugm (1|M0)          r3       r2      null:0  a0.0        0x22108500           {ExBSO,A@2,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mov (1|M0)               r41.0<1>:f    r3.0<0;1,0>:f                    {Compacted,$1.dst}
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r42.0<0;1,0>:ud   r41.0<0;1,0>:ud  {A@1}
(~f0.1) goto (16|M0)                         L5912                  L5912                
L408:
(W)     mov (2|M0)               r2.0<1>:f     r6.0<1;1,0>:f                    {Compacted}
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r41.0<0;1,0>:ud   r6.7<0;1,0>:ud  
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r43      r2      null:0  0x0            0x02108580           {$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W&~f0.0) cmp (16|M0) (lt)f0.0   null<1>:d     r43.0<0;1,0>:ud   r6.6<0;1,0>:ud   {$3.dst}
(f0.0)  goto (16|M0)                         L5912                  L5912                
L488:
(W)     add (1|M0)               r2.0<1>:d     r43.0<0;1,0>:d    -r6.6<0;1,0>:d   {Compacted}
(W)     add (1|M0)               r3.0<1>:d     r6.7<0;1,0>:d     -r41.0<0;1,0>:d  {Compacted}
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r2.0<0;1,0>:ud    r3.0<0;1,0>:ud   {I@1}
(f0.0)  goto (16|M0)                         L5912                  L5912                
L536:
(W)     mov (1|M0)               a0.0<1>:ud    r8.3<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r2.0<1>:ud    8:w                              
(W)     mov (1|M0)               r41.1<1>:f    r29.1<0;1,0>:f                   {Compacted}
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r41.1<0;1,0>:ud   r6.2<0;1,0>:ud   {F@1}
(W)     send.ugm (1|M0)          r3       r2      null:0  a0.0        0x22109500           {ExBSO,A@2,$4} // wr:1+0, rd:1; load.ugm.d32x2t.a32.bss[a0.0]
(W)     mov (2|M0)               r46.0<1>:f    r3.0<1;1,0>:f                    {Compacted,$4.dst}
(f0.1)  goto (16|M0)                         L680                  L680                
L632:
(W)     mul (1|M0)               acc0.0<1>:d   r42.0<0;1,0>:d    r6.6<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r9.0<1>:d     r42.0<0;1,0>:d    r6.3<0;1,0>:d    {Compacted}
(W)     add3 (1|M0)              r41.2<1>:d    r9.0<0;0>:d       r41.1<0;0>:d      -r6.2<0>:d       {I@1}
        goto (16|M0)                         L680                  L728                
L680:
        join (16|M0)                         L728                                
L696:
(W)     mul (1|M0)               acc0.0<1>:d   r42.0<0;1,0>:d    r6.4<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r42.0<0;1,0>:d    r6.2<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     r41.1<0;1,0>:d   {Compacted,A@1}
(W)     shl (1|M0)               r41.2<1>:d    r3.0<0;1,0>:d     1:w               {Compacted,I@1}
L728:
        join (16|M0)                         L5912                                
L744:
(W)     mov (8|M0)               r56.0<1>:w    0x76543210:v                              
(W)     mul (1|M0)               acc0.0<1>:d   r41.2<0;1,0>:d    r6.8<0;1,0>:uw   {I@3}
        mov (16|M0)              r54.0<1>:d    r1.0<1;1,0>:uw                  
(W)     mach (1|M0)              r47.0<1>:d    r41.2<0;1,0>:d    r6.4<0;1,0>:d   
(W)     mov (1|M0)               r41.3<1>:d    r56.0<0;1,0>:uw                  {I@4}
(W)     add (8|M0)               r56.8<1>:w    r56.0<1;1,0>:w    8:w              
(W)     add3 (1|M0)              r41.4<1>:d    r47.0<0;0>:d      r54.0<0;0>:d      -r41.3<0>:d      {I@2}
(f0.1)  goto (16|M0)                         L968                  L968                
L872:
(W)     shl (1|M0)               r2.0<1>:d     r41.4<0;1,0>:d    2:w               {Compacted,I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r7.7<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r9.0<1>:d     r2.0<0;1,0>:d     512:w               {Compacted}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r58      r3      null:0  a0.0        0x2220D500           {ExBSO,$5} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r60      r9      null:0  a0.0        0x2220D500           {ExBSO,A@1,$6} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        goto (16|M0)                         L968                  L1072                
L968:
        join (16|M0)                         L1072                                
L984:
(W)     shl (1|M0)               r2.0<1>:d     r41.4<0;1,0>:d    2:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r7.3<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$5.src}
(W)     mov (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r9.0<1>:d     r2.0<0;1,0>:d     512:w               {Compacted,$6.src}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r58      r3      null:0  a0.0        0x2220D500           {ExBSO,$5} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r60      r9      null:0  a0.0        0x2220D500           {ExBSO,A@1,$6} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
L1072:
        join (16|M0)                         L5912                                
L1088:
        mul (16|M0)              acc0.0<1>:f   r60.0<1;1,0>:f    r60.0<1;1,0>:f   {Compacted,$6.dst}
        cmp (16|M0)   (eq)f0.0   null<1>:w     r56.0<1;1,0>:w    0:w              
        mad (16|M0)              r14.0<1>:f    acc0.0<1;0>:f     r58.0<1;0>:f      r58.0<1>:f       {$5.dst}
(W)     mov (4|M0)               r57.0<1>:ud   r14.0<1;1,0>:ud                  {F@1}
(W)     mov (4|M0)               r57.4<1>:ud   r14.4<1;1,0>:ud                 
(W)     mov (4|M0)               r92.0<1>:f    r15.0<1;1,0>:f                  
(W)     mov (4|M0)               r92.4<1>:ud   r15.4<1;1,0>:ud                 
(~f0.0) goto (16|M0)                         L1416                  L1416                
L1208:
(W)     add (1|M0)               r2.0<1>:f     r57.0<0;1,0>:f    r57.1<0;1,0>:f   {Compacted,I@4}
(W)     add (1|M0)               r3.0<1>:f     r57.2<0;1,0>:f    r57.3<0;1,0>:f  
(W)     add (1|M0)               r5.2<1>:f     r57.4<0;1,0>:f    r57.5<0;1,0>:f   {I@3}
(W)     add (1|M0)               r8.4<1>:f     r57.6<0;1,0>:f    r57.7<0;1,0>:f  
(W)     add (1|M0)               r11.0<1>:f    r92.0<0;1,0>:f    r92.1<0;1,0>:f   {Compacted,F@5}
(W)     add (1|M0)               r12.0<1>:f    r92.2<0;1,0>:f    r92.3<0;1,0>:f  
(W)     add (1|M0)               r14.0<1>:f    r92.4<0;1,0>:f    r92.5<0;1,0>:f   {I@2}
(W)     add (1|M0)               r15.0<1>:f    r92.6<0;1,0>:f    r92.7<0;1,0>:f  
(W)     add (1|M0)               r4.6<1>:f     r2.0<0;1,0>:f     r3.0<0;1,0>:f    {Compacted,F@7}
(W)     add (1|M0)               r9.0<1>:f     r5.2<0;1,0>:f     r8.4<0;1,0>:f    {F@6}
(W)     add (1|M0)               r13.0<1>:f    r11.0<0;1,0>:f    r12.0<0;1,0>:f   {Compacted,F@5}
(W)     shl (1|M0)               r19.0<1>:d    r29.8<0;1,0>:ub   2:w              
(W)     add (1|M0)               r16.0<1>:f    r14.0<0;1,0>:f    r15.0<0;1,0>:f   {Compacted,F@4}
(W)     add (1|M0)               r10.0<1>:f    r4.6<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r17.0<1>:f    r13.0<0;1,0>:f    r16.0<0;1,0>:f   {Compacted,F@2}
(W)     add (1|M0)               r18.0<1>:f    r10.0<0;1,0>:f    r17.0<0;1,0>:f   {Compacted,F@1}
(W)     send.slm (1|M0)          null     r19     r18:1   0x0            0x02008504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32x1t.a32
L1416:
        join (16|M0)                         L5912                                
L1432:
(W)     send.slm (1|M0)          r2       r29     null:0  0x0            0x0210001F           {$8} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r29.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$8.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$9} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (16|M0)   (gt)f1.1   null<1>:d     r6.4<0;1,0>:ud    r54.0<1;1,0>:ud 
(~f1.1) goto (16|M0)                         L5912                  L5912                
L1552:
(W)     mov (1|M0)               r2.0<1>:ud    0x0:uw                             
(W)     add3 (1|M0)              r19.0<1>:d    r43.0<0;0>:d      r42.0<0;0>:d      -r6.6<0>:d       {$7.src}
(W)     mov (1|M0)               r14.0<1>:f    r6.4<0;1,0>:ud                   {Compacted}
(W)     and (1|M0)               r26.0<1>:d    r6.5<0;1,0>:d     30:w               {Compacted}
(W)     mov (1|M0)               r18.0<1>:f    r6.5<0;1,0>:ud                   {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x0210C500           {A@3,$10} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     mul (1|M0)               acc0.0<1>:d   r19.0<0;1,0>:d    r6.6<0;1,0>:uw   {Compacted,I@2}
        sync.nop                             null                             {Compacted,F@2}
(W)     math.inv (1|M0)          r15.0<1>:f    r14.0<0;1,0>:f                   {$11}
(W)     mach (1|M0)              r20.0<1>:d    r19.0<0;1,0>:d    r6.3<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r42.0<0;1,0>:d    r6.4<0;1,0>:uw   {Compacted}
(W)     cmp (16|M0)   (eq)f1.0   null<1>:d     r26.0<0;1,0>:d    0:w               {I@4}
(W)     mach (1|M0)              r22.0<1>:d    r42.0<0;1,0>:d    r6.2<0;1,0>:d    {Compacted}
(W)     add3 (1|M0)              r21.0<1>:d    r20.0<0;0>:d      r41.1<0;0>:d      -r6.2<0>:d       {I@4}
(W)     add (1|M0)               r17.0<1>:d    r43.0<0;1,0>:d    r42.0<0;1,0>:d   {Compacted}
(W)     math.log (1|M0)          r42.2<1>:f    r46.1<0;1,0>:f                   {$12}
(W)     add (1|M0)               r4.6<1>:f     r3.0<0;1,0>:f     0.0:f               {Compacted,$10.dst}
(W)     add (1|M0)               r23.0<1>:d    r22.0<0;1,0>:d    r41.1<0;1,0>:d   {Compacted,I@3}
(W)     mul (1|M0)               r42.7<1>:d    r21.0<0;1,0>:d    144:w               {Compacted,I@3}
        sync.nop                             null                             {Compacted,F@2}
(W)     math.inv (1|M0)          r41.7<1>:f    r18.0<0;1,0>:f                   {$13}
(W)     add (1|M0)               r5.2<1>:f     r4.6<0;1,0>:f     r3.1<0;1,0>:f    {F@1}
(W)     mul (1|M0)               acc0.0<1>:d   r23.0<0;1,0>:d    r6.8<0;1,0>:uw   {Compacted,I@2}
(W)     shr (1|M0)               r41.5<1>:ud   r6.5<0;1,0>:ud    1:w              
(W&f0.1) sel (1|M0)              r42.3<1>:d    r4.0<0;1,0>:d     r5.0<0;1,0>:d   
(W)     mach (1|M0)              r24.0<1>:d    r23.0<0;1,0>:d    r6.4<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r8.4<1>:f     r5.2<0;1,0>:f     r3.2<0;1,0>:f    {F@1}
(W&f0.1) sel (1|M0)              r42.4<1>:d    r4.1<0;1,0>:d     r5.1<0;1,0>:d   
(W&f0.1) sel (1|M0)              r42.5<1>:d    r4.2<0;1,0>:d     r4.4<0;1,0>:d   
(W&f0.1) sel (1|M0)              r42.6<1>:d    r4.3<0;1,0>:d     r4.5<0;1,0>:d   
(W)     shl (1|M0)               r25.0<1>:d    r24.0<0;1,0>:d    2:w               {Compacted,I@4}
(W)     add (1|M0)               r9.0<1>:f     r8.4<0;1,0>:f     r3.3<0;1,0>:f    {F@1}
(W)     shl (1|M0)               r43.2<1>:d    r41.3<0;1,0>:d    2:w               {$13.dst}
(W)     mov (1|M0)               r43.4<1>:d    8:w                              
(W)     mov (1|M0)               r47.10<1>:uw  f1.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               r42.1<1>:f    r17.0<0;1,0>:ud                  {Compacted}
(W)     add (1|M0)               r10.0<1>:f    r9.0<0;1,0>:f     r3.4<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r43.3<1>:d    r42.7<0;1,0>:d    128:w               {$12.dst}
(W)     add (1|M0)               r43.1<1>:d    r7.0<0;1,0>:d     r25.0<0;1,0>:d   {Compacted,I@5}
(W)     add (1|M0)               r11.0<1>:f    r10.0<0;1,0>:f    r3.5<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r12.0<1>:f    r11.0<0;1,0>:f    r3.6<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r13.0<1>:f    r12.0<0;1,0>:f    r3.7<0;1,0>:f    {Compacted,F@1}
        sync.nop                             null                             {Compacted,$11.dst}
(W)     mad (1|M0)               r16.0<1>:f    r46.0<0;0>:f      r15.0<0;0>:f      r13.0<0>:f       {Compacted,F@1}
(W)     math.rsqt (1|M0)         r41.6<1>:f    r16.0<0;1,0>:f                   {@1,$14}
L2080:
        cmp (16|M0)   (lt)f1.0   null<1>:d     r54.0<1;1,0>:ud   0x80:uw             
(W)     mov (1|M0)               r43.5<1>:d    r54.0<0;1,0>:d                  
        sync.nop                             null                             {Compacted,$14.dst}
(W)     add (1|M0)               r43.6<1>:d    r43.5<0;1,0>:d    -r41.3<0;1,0>:d  {I@1}
(f1.0)  sel (16|M0)              acc0.0<1>:f   r58.0<1;1,0>:f    r60.0<1;1,0>:f   {Compacted}
        mul (16|M0)              r62.0<1>:f    acc0.0<1;1,0>:f   r41.6<0;1,0>:f   {Compacted}
(f0.1)  goto (16|M0)                         L2224                  L2224                
L2168:
(W)     mov (1|M0)               a0.0<1>:ud    r7.5<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r2.0<1>:d     r43.6<0;1,0>:d    2:w               {Compacted,I@3}
(W)     send.ugm (1|M0)          r64      r2      null:0  a0.0        0x2220D500           {ExBSO,A@1,$6} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        goto (16|M0)                         L2224                  L2280                
L2224:
        join (16|M0)                         L2280                                
L2240:
(W)     mov (1|M0)               a0.0<1>:ud    r7.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r2.0<1>:d     r43.6<0;1,0>:d    2:w               {Compacted,$6.src}
(W)     send.ugm (1|M0)          r64      r2      null:0  a0.0        0x2220D500           {ExBSO,A@1,$6} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
L2280:
        join (16|M0)                         L5912                                
L2296:
        cmp (16|M0)   (lt)f1.1   null<1>:d     r54.0<1;1,0>:ud   r6.5<0;1,0>:ud  
        sync.nop                             null                             {Compacted,$6.dst}
        sync.nop                             null                             {Compacted,$1.src}
        mul (16|M0)              r66.0<1>:f    r62.0<1;1,0>:f    r64.0<1;1,0>:f   {Compacted,F@1}
(~f1.1) goto (16|M0)                         L3264                  L3264                
L2352:
        cmp (16|M0)   (lt)f1.0   null<1>:d     r54.0<1;1,0>:ud   r41.5<0;1,0>:ud 
        add (16|M0)              r2.0<1>:d     r54.0<1;1,0>:d    -r41.5<0;1,0>:d  {Compacted,$2.src}
        sync.nop                             null                             {Compacted,$0.src}
        add (16|M0)              r11.0<1>:d    r54.0<1;1,0>:d    r41.5<0;1,0>:d   {Compacted,$5.src}
(W)     mov (1|M0)               f1.1<1>:uw    r47.10<0;1,0>:uw                
        sync.nop                             null                             {Compacted,$3.src}
(f1.0)  sel (16|M0)              r9.0<1>:d     r54.0<1;1,0>:d    r2.0<1;1,0>:d    {Compacted,I@3}
(f1.0)  sel (16|M0)              r68.0<1>:d    r11.0<1;1,0>:d    r2.0<1;1,0>:d    {Compacted,I@3}
        mov (16|M0)              r13.0<1>:f    r9.0<1;1,0>:ud                   {Compacted,I@2}
        add (16|M0)              r72.0<1>:d    r47.0<0;1,0>:d    r68.0<1;1,0>:d   {Compacted,I@1}
(W)     mov (1|M0)               r43.7<1>:d    r68.0<0;1,0>:d                  
        mul (16|M0)              acc0.0<1>:f   r13.0<1;1,0>:f    -2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r46.2<1>:d    r72.0<0;1,0>:d                   {I@2}
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r41.7<0;1,0>:f   {Compacted}
        mul (16|M0)              r13.0<1>:f    acc0.0<1;1,0>:f   r42.2<0;1,0>:f   {Compacted}
        sync.allrd                           ($4,$15)                
        math.exp (16|M0)         r15.0<1>:f    r13.0<1;1,0>:f                   {@1,$7}
        mul (16|M0)              r70.0<1>:f    r15.0<1;1,0>:f    r42.1<0;1,0>:f   {Compacted,$7.dst}
(f1.1)  goto (16|M0)                         L2880                  L2880                
L2560:
        shl (16|M0)              r2.0<1>:d     r72.0<1;1,0>:d    2:w               {Compacted}
        shl (16|M0)              r11.0<1>:d    r68.0<1;1,0>:d    2:w               {Compacted}
        shr (16|M0)              r20.0<1>:ud   r72.0<1;1,0>:ud   30:w              
        addc (8|M0)              r9.0<1>:ud    r2.0<1;1,0>:ud    r42.3<0;1,0>:ud  {AccWrEn,Compacted,I@3}
        shr (16|M0)              r24.0<1>:ud   r68.0<1;1,0>:ud   30:w              
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r10.0<1>:ud   r3.0<1;1,0>:ud    r42.3<0;1,0>:ud  {AccWrEn}
        sync.nop                             null                             {Compacted,$2.src}
        add3 (8|M0)              r31.1<2>:ud   r14.0<1;0>:ud     r20.0<1;0>:ud     r42.4<0>:ud      {I@2}
        mov (8|M8)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,F@1}
        addc (8|M0)              r16.0<1>:ud   r11.0<1;1,0>:ud   r42.5<0;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r31.0<2>:d    r9.0<1;1,0>:d                   
        add3 (8|M8)              r33.1<2>:ud   r15.0<1;0>:ud     r21.0<1;0>:ud     r42.4<0>:ud      {I@3}
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r17.0<1>:ud   r12.0<1;1,0>:ud   r42.5<0;1,0>:ud  {AccWrEn}
        mov (8|M8)               r33.0<2>:d    r10.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,$3.src}
        add3 (8|M0)              r35.1<2>:ud   r18.0<1;0>:ud     r24.0<1;0>:ud     r42.6<0>:ud      {I@3}
        mov (8|M8)               r30.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r35.0<2>:d    r16.0<1;1,0>:d                  
        send.ugm (16|M0)         r74      r31     null:0  0x0            0x08200580           {A@4,$2} // wr:4+0, rd:2; load.ugm.d32.a64
        add3 (8|M8)              r37.1<2>:ud   r30.0<1;0>:ud     r25.0<1;0>:ud     r42.6<0>:ud      {I@2}
        mov (8|M8)               r37.0<2>:d    r17.0<1;1,0>:d                  
        send.ugm (16|M0)         r76      r35     null:0  0x0            0x08200580           {A@1,$3} // wr:4+0, rd:2; load.ugm.d32.a64
        goto (16|M0)                         L2880                  L3160                
L2880:
        join (16|M0)                         L3160                                
L2896:
(W)     add (1|M0)               r46.3<1>:d    r46.2<0;1,0>:d    -r41.3<0;1,0>:d 
(f0.1)  goto (16|M0)                         L3040                  L3040                
L2928:
(W)     mov (1|M0)               a0.0<1>:ud    r7.7<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.0<1>:d     r46.3<0;1,0>:d    2:w               {Compacted,I@3}
(W)     add (1|M0)               r2.0<1>:d     r43.7<0;1,0>:d    -r41.3<0;1,0>:d 
(W)     shl (1|M0)               r9.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          r74      r3      null:0  a0.0        0x2220D500           {ExBSO,$2} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r7.5<0;1,0>:d                    {A@1}
(W)     send.ugm (1|M0)          r76      r9      null:0  a0.0        0x2220D500           {ExBSO,A@2,$3} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        goto (16|M0)                         L3040                  L3160                
L3040:
        join (16|M0)                         L3160                                
L3056:
(W)     mov (1|M0)               a0.0<1>:ud    r7.3<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.0<1>:d     r46.3<0;1,0>:d    2:w               {Compacted,$2.src}
(W)     add (1|M0)               r2.0<1>:d     r43.7<0;1,0>:d    -r41.3<0;1,0>:d 
        sync.nop                             null                             {Compacted,$3.src}
(W)     shl (1|M0)               r9.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          r74      r3      null:0  a0.0        0x2220D500           {ExBSO,$2} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r7.4<0;1,0>:d                    {A@1}
(W)     send.ugm (1|M0)          r76      r9      null:0  a0.0        0x2220D500           {ExBSO,A@2,$3} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
L3160:
        join (16|M0)                         L3264                                
L3176:
        mul (16|M0)              acc0.0<1>:f   r74.0<1;1,0>:f    r41.6<0;1,0>:f   {Compacted,$2.dst}
        math.sin (16|M0)         r14.0<1>:f    r70.0<1;1,0>:f                   {$8}
        mul (16|M0)              r2.0<1>:f     acc0.0<1;1,0>:f   r76.0<1;1,0>:f   {Compacted,$3.dst}
        math.cos (16|M0)         r12.0<1>:f    r70.0<1;1,0>:f                   {$9}
(f1.0)  mov (16|M0)              r2.0<1>:f     -r2.0<1;1,0>:f                   {Compacted,F@1}
        sync.nop                             null                             {Compacted,$8.dst}
        mul (16|M0)              acc0.0<1>:f   r2.0<1;1,0>:f     r14.0<1;1,0>:f   {Compacted,F@1}
        mad (16|M0)              r66.0<1>:f    acc0.0<1;0>:f     r12.0<1;0>:f      r66.0<1>:f       {$9.dst}
L3264:
        join (16|M0)                         L5912                                
L3280:
(f0.1)  goto (16|M0)                         L5768                  L5768                
L3296:
        cmp (16|M0)   (ne)f1.0   null<1>:f     r66.0<1;1,0>:f    r66.0<1;1,0>:f   {F@1}
(W)     mov (16|M0)              r2.0<1>:ud    0xFF800000:ud                              {$2.src}
        sync.nop                             null                             {Compacted,$0.src}
(~f1.0) shr (16|M0)              r12.0<1>:ud   r66.0<1;1,0>:ud   16:w               {$5.src}
(~f1.0) and (16|M0)              r12.0<1>:d    r12.0<1;1,0>:d    1:w               {I@1}
(~f1.0) add3 (16|M0)             r14.0<1>:d    r12.0<1;0>:d      r66.0<1;0>:d      32767:w               {I@1}
(~f1.0) and (16|M0)              r66.0<1>:d    r14.0<1;1,0>:d    -65536:d               {A@1}
        cmp (16|M0)   (ne)f1.1   null<1>:f     r66.0<1;1,0>:f    r66.0<1;1,0>:f   {I@1}
(~f1.1) sel (16|M0)              r2.0<1>:f     (abs)r66.0<1;1,0>:f  inf:f           
        sync.nop                             null                             {Compacted,$3.src}
(W)     sel (8|M0)    (ge)f0.0   r9.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {F@1}
(W)     mov (4|M0)               r10.0<1>:ud   r9.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r11.0<1>:f    r9.0<1;1,0>:f     r10.0<1;1,0>:f   {I@1}
(W)     mov (2|M0)               r12.0<1>:ud   r11.2<1;1,0>:ud                  {F@1}
(W)     sel (2|M0)    (ge)f0.0   r13.0<1>:f    r11.0<1;1,0>:f    r12.0<1;1,0>:f   {I@1}
(W)     sel (1|M0)    (ge)f0.0   r46.4<1>:f    r13.0<0;1,0>:f    r13.1<0;1,0>:f   {F@1}
(W)     mul (1|M0)               r14.0<1>:f    r46.4<0;1,0>:f    0x3E2AAAAB:f               {F@1}
(W)     sel (1|M0)    (ge)f0.0   r15.0<1>:f    r14.0<0;1,0>:f    1.953125e-03:f               {F@1}
(W)     sel (1|M0)    (lt)f0.0   r46.5<1>:f    r15.0<0;1,0>:f    448.0:f               {F@1}
(W)     cmp (16|M0)   (lt)f1.1   null<1>:f     r46.5<0;1,0>:f    0.015625:f               {F@1}
(f1.1)  goto (16|M0)                         L3712                  L3712                
L3616:
(W)     shr (1|M0)               r2.0<1>:ud    r46.5<0;1,0>:ud   20:w              
(W)     mov (1|M0)               r9.0<1>:f     7.34683e-40:f                              
(W)     and (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     1:w               {Compacted,I@1}
(W)     add3 (1|M0)              r10.0<1>:d    r3.0<0;0>:d       r46.5<0;0>:d      r9.0<0>:d        {A@1}
(W)     shr (1|M0)               r11.0<1>:ud   r10.0<0;1,0>:ud   20:w               {I@1}
(W)     add (1|M0)               r46.6<1>:d    r11.0<0;1,0>:d    -960:w               {Compacted,I@1}
        goto (16|M0)                         L3712                  L3760                
L3712:
        join (16|M0)                         L3760                                
L3728:
(W)     mul (1|M0)               r2.0<1>:f     r46.5<0;1,0>:f    512.0:f               {Compacted}
(W)     rnde (1|M0)              r3.0<1>:f     r2.0<0;1,0>:f                    {Compacted,F@1}
(W)     mov (1|M0)               r46.6<1>:ud   r3.0<0;1,0>:f                    {F@1}
L3760:
        join (16|M0)                         L5768                                
L3776:
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r46.6<0;1,0>:ud   0x8:uw              {I@2}
(f1.0)  goto (16|M0)                         L3848                  L3848                
L3808:
(W)     shl (1|M0)               r2.0<1>:d     r46.6<0;1,0>:d    20:w               {Compacted}
(W)     add (1|M0)               r46.7<1>:d    r2.0<0;1,0>:d     1006632960:d               {I@1}
        goto (16|M0)                         L3848                  L3880                
L3848:
        join (16|M0)                         L3880                                
L3864:
(W)     mov (1|M0)               r2.0<1>:f     r46.6<0;1,0>:ud                  {Compacted,I@3}
(W)     mul (1|M0)               r46.7<1>:f    r2.0<0;1,0>:f     1.953125e-03:f               {Compacted,F@1}
L3880:
        join (16|M0)                         L5768                                
L3896:
(W)     mul (1|M0)               r2.0<1>:f     r46.7<0;1,0>:f    0.25:f               {Compacted,F@1}
(W)     mul (1|M0)               r11.0<1>:f    r46.7<0;1,0>:f    0.75:f               {Compacted}
        sync.nop                             null                             {Compacted,$15.src}
(W)     mul (1|M0)               r16.0<1>:f    r46.7<0;1,0>:f    1.25:f               {Compacted,$4.src}
(W)     mul (1|M0)               r24.0<1>:f    r46.7<0;1,0>:f    1.75:f               {Compacted}
(W)     mul (1|M0)               r28.0<1>:f    r46.7<0;1,0>:f    2.5:f               {Compacted}
        cmp (16|M0)   (gt)f1.0   r9.0<1>:f     (abs)r66.0<1;1,0>:f  r2.0<0;1,0>:f {F@5}
        cmp (16|M0)   (ge)f1.1   r14.0<1>:f    (abs)r66.0<1;1,0>:f  r11.0<0;1,0>:f {F@5}
        cmp (16|M0)   (gt)f1.0   r20.0<1>:f    (abs)r66.0<1;1,0>:f  r16.0<0;1,0>:f {F@5}
(W)     mul (1|M0)               r36.0<1>:f    r46.7<0;1,0>:f    3.5:f               {Compacted,$3.src}
(W)     mul (1|M0)               r40.0<1>:f    r46.7<0;1,0>:f    5.0:f               {Compacted}
        cmp (16|M0)   (ge)f1.1   r26.0<1>:f    (abs)r66.0<1;1,0>:f  r24.0<0;1,0>:f {F@7}
        sync.nop                             null                             {Compacted,$2.src}
        cmp (16|M0)   (gt)f1.0   r32.0<1>:f    (abs)r66.0<1;1,0>:f  r28.0<0;1,0>:f {F@7}
        add3 (16|M0)             r22.0<1>:d    -r9.0<1;0>:d      -r14.0<1;0>:d     -r20.0<1>:d      {A@5}
        cmp (16|M0)   (ge)f1.1   r38.0<1>:f    (abs)r66.0<1;1,0>:f  r36.0<0;1,0>:f {F@4}
        cmp (16|M0)   (gt)f1.0   r44.0<1>:f    (abs)r66.0<1;1,0>:f  r40.0<0;1,0>:f {F@4}
        add3 (16|M0)             r34.0<1>:d    r22.0<1;0>:d      -r26.0<1;0>:d     -r32.0<1>:d      {A@1}
        shr (16|M0)              r48.0<1>:ud   r66.0<1;1,0>:ud   28:w              
        and (16|M0)   (eq)f1.0   null<1>:d     r54.0<1;1,0>:d    1:w               {F@1}
        add3 (16|M0)             r84.0<1>:d    r34.0<1;0>:d      -r38.0<1;0>:d     -r44.0<1>:d      {I@3}
        and (16|M0)              r78.0<1>:d    r48.0<1;1,0>:d    8:w               {Compacted,I@3}
        bfn.0xEA (16|M0)         r50.0<1>:ud   r84.0<1;0>:ud     r48.0<1;0>:ud     r43.4<0>:ud      {I@2} // s0|s1&s2
(W)     mov (8|M0)               r52.0<2>:d    r50.1<2;1,0>:d                   {I@1}
(W)     mov (8|M0)               r52.1<2>:d    r50.0<2;1,0>:d                  
        mov (16|M0)              r80.0<1>:d    r52.0<1;1,0>:d                   {I@1}
(~f1.0) goto (16|M0)                         L4352                  L4352                
L4248:
        shl (16|M0)              r12.0<1>:d    r80.0<1;1,0>:d    4:w               {Compacted,I@2}
        shr (16|M0)              r16.0<1>:ud   r54.0<1;1,0>:ud   1:w              
(W)     mov (1|M0)               a0.0<1>:ud    r8.1<0;1,0>:d                    {A@1}
        bfn.0xFE (16|M0)         r12.0<1>:ud   r12.0<1;0>:ud     r84.0<1;0>:ud     r78.0<1>:ud      {I@3} // s0|s1|s2
        add3 (16|M0)             r16.0<1>:d    r16.0<1;0>:d      r42.7<0;0>:d      r7.1<0>:d        {I@3}
        mov (16|M0)              r18.0<1>:ud   r12.0<4;1,0>:ub                  {I@2}
        send.ugm (16|M0)         null     r16     r18:2   a0.0        0x24000904           {ExBSO,A@1,$4} // wr:2+2, rd:0; store.ugm.d8u32.a32.bss[a0.0]
L4352:
        join (16|M0)                         L5768                                
L4368:
(~f0.0) goto (16|M0)                         L4512                  L4512                
L4384:
(W)     cmp (1|M0)    (eq)f1.1   null<1>:f     r46.4<0;1,0>:f    inf:f              
        shr (16|M0)              r12.0<1>:ud   r54.0<1;1,0>:ud   4:w              
(W)     mov (1|M0)               a0.0<1>:ud    r8.1<0;1,0>:d                    {A@1}
        add3 (16|M0)             r12.0<1>:d    r12.0<1;0>:d      r43.3<0;0>:d      r7.1<0>:d        {I@2}
(W&~f1.1) cmp (1|M0)  (ne)f1.1   null<1>:f     r46.4<0;1,0>:f    r46.4<0;1,0>:f  
(W&~f1.1) sel (1|M0)             r2.0<2>:b     r46.24<0;1,0>:b   127:w              
        mov (16|M0)              r14.0<1>:ud   r2.0<0;1,0>:ub                   {I@1}
        send.ugm (16|M0)         null     r12     r14:2   a0.0        0x24000904           {ExBSO,A@1,$5} // wr:2+2, rd:0; store.ugm.d8u32.a32.bss[a0.0]
L4512:
        join (16|M0)                         L5768                                
L4528:
(W)     add3 (1|M0)              r2.0<1>:d     r47.0<0;0>:d      r43.5<0;0>:d      -r41.3<0>:d     
(W)     mov (1|M0)               a0.0<1>:ud    r8.0<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.ugm (1|M0)          r82      r3      null:0  a0.0        0x2220D500           {ExBSO,A@1,$10} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     mov (16|M0)              r2.0<1>:ud    0xFF800000:ud                              {$10.src}
        cmp (16|M0)   (ne)f1.1   null<1>:f     r82.0<1;1,0>:f    r82.0<1;1,0>:f   {$10.dst}
(~f1.1) shr (16|M0)              r12.0<1>:ud   r82.0<1;1,0>:ud   16:w               {$5.src}
(~f1.1) and (16|M0)              r12.0<1>:d    r12.0<1;1,0>:d    1:w               {I@1}
(~f1.1) add3 (16|M0)             r14.0<1>:d    r12.0<1;0>:d      r82.0<1;0>:d      32767:w               {I@1}
(~f1.1) and (16|M0)              r82.0<1>:d    r14.0<1;1,0>:d    -65536:d               {A@1}
        cmp (16|M0)   (ne)f1.1   null<1>:f     r82.0<1;1,0>:f    r82.0<1;1,0>:f   {I@1}
(~f1.1) sel (16|M0)              r2.0<1>:f     (abs)r82.0<1;1,0>:f  inf:f           
(W)     sel (8|M0)    (ge)f0.0   r9.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {F@1}
(W)     mov (4|M0)               r10.0<1>:ud   r9.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r11.0<1>:f    r9.0<1;1,0>:f     r10.0<1;1,0>:f   {I@1}
(W)     mov (2|M0)               r12.0<1>:ud   r11.2<1;1,0>:ud                  {F@1}
(W)     sel (2|M0)    (ge)f0.0   r13.0<1>:f    r11.0<1;1,0>:f    r12.0<1;1,0>:f   {I@1}
(W)     sel (1|M0)    (ge)f0.0   r47.1<1>:f    r13.0<0;1,0>:f    r13.1<0;1,0>:f   {F@1}
(W)     mul (1|M0)               r14.0<1>:f    r47.1<0;1,0>:f    0x3E2AAAAB:f               {F@1}
(W)     sel (1|M0)    (ge)f0.0   r15.0<1>:f    r14.0<0;1,0>:f    1.953125e-03:f               {F@1}
(W)     sel (1|M0)    (lt)f0.0   r47.2<1>:f    r15.0<0;1,0>:f    448.0:f               {F@1}
(W)     cmp (16|M0)   (lt)f1.1   null<1>:f     r47.2<0;1,0>:f    0.015625:f               {F@1}
(f1.1)  goto (16|M0)                         L4984                  L4984                
L4888:
(W)     shr (1|M0)               r2.0<1>:ud    r47.2<0;1,0>:ud   20:w              
(W)     mov (1|M0)               r9.0<1>:f     7.34683e-40:f                              
(W)     and (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     1:w               {Compacted,I@1}
(W)     add3 (1|M0)              r10.0<1>:d    r3.0<0;0>:d       r47.2<0;0>:d      r9.0<0>:d        {A@1}
(W)     shr (1|M0)               r11.0<1>:ud   r10.0<0;1,0>:ud   20:w               {I@1}
(W)     add (1|M0)               r47.3<1>:d    r11.0<0;1,0>:d    -960:w               {Compacted,I@1}
        goto (16|M0)                         L4984                  L5032                
L4984:
        join (16|M0)                         L5032                                
L5000:
(W)     mul (1|M0)               r2.0<1>:f     r47.2<0;1,0>:f    512.0:f               {Compacted}
(W)     rnde (1|M0)              r3.0<1>:f     r2.0<0;1,0>:f                    {Compacted,F@1}
(W)     mov (1|M0)               r47.3<1>:ud   r3.0<0;1,0>:f                    {F@1}
L5032:
        join (16|M0)                         L5768                                
L5048:
(W)     cmp (16|M0)   (lt)f1.1   null<1>:d     r47.3<0;1,0>:ud   0x8:uw              {I@2}
(f1.1)  goto (16|M0)                         L5120                  L5120                
L5080:
(W)     shl (1|M0)               r2.0<1>:d     r47.3<0;1,0>:d    20:w               {Compacted}
(W)     add (1|M0)               r47.4<1>:d    r2.0<0;1,0>:d     1006632960:d               {I@1}
        goto (16|M0)                         L5120                  L5152                
L5120:
        join (16|M0)                         L5152                                
L5136:
(W)     mov (1|M0)               r2.0<1>:f     r47.3<0;1,0>:ud                  {Compacted,I@3}
(W)     mul (1|M0)               r47.4<1>:f    r2.0<0;1,0>:f     1.953125e-03:f               {Compacted,F@1}
L5152:
        join (16|M0)                         L5768                                
L5168:
(W)     mul (1|M0)               r2.0<1>:f     r47.4<0;1,0>:f    0.25:f               {Compacted,F@1}
(W)     mul (1|M0)               r11.0<1>:f    r47.4<0;1,0>:f    0.75:f               {Compacted}
(W)     mul (1|M0)               r16.0<1>:f    r47.4<0;1,0>:f    1.25:f               {Compacted,$4.src}
(W)     mul (1|M0)               r24.0<1>:f    r47.4<0;1,0>:f    1.75:f               {Compacted}
(W)     mul (1|M0)               r28.0<1>:f    r47.4<0;1,0>:f    2.5:f               {Compacted}
        cmp (16|M0)   (gt)f1.1   r9.0<1>:f     (abs)r82.0<1;1,0>:f  r2.0<0;1,0>:f {F@5}
        cmp (16|M0)   (ge)f1.1   r14.0<1>:f    (abs)r82.0<1;1,0>:f  r11.0<0;1,0>:f {F@5}
        cmp (16|M0)   (gt)f1.1   r20.0<1>:f    (abs)r82.0<1;1,0>:f  r16.0<0;1,0>:f {F@5}
(W)     mul (1|M0)               r36.0<1>:f    r47.4<0;1,0>:f    3.5:f               {Compacted}
        cmp (16|M0)   (ge)f1.1   r26.0<1>:f    (abs)r82.0<1;1,0>:f  r24.0<0;1,0>:f {F@6}
(W)     mul (1|M0)               r40.0<1>:f    r47.4<0;1,0>:f    5.0:f               {Compacted}
        cmp (16|M0)   (gt)f1.1   r32.0<1>:f    (abs)r82.0<1;1,0>:f  r28.0<0;1,0>:f {F@7}
        add3 (16|M0)             r22.0<1>:d    -r9.0<1;0>:d      -r14.0<1;0>:d     -r20.0<1>:d      {A@5}
        cmp (16|M0)   (ge)f1.1   r38.0<1>:f    (abs)r82.0<1;1,0>:f  r36.0<0;1,0>:f {F@4}
        cmp (16|M0)   (gt)f1.1   r44.0<1>:f    (abs)r82.0<1;1,0>:f  r40.0<0;1,0>:f {F@3}
        add3 (16|M0)             r34.0<1>:d    r22.0<1;0>:d      -r26.0<1;0>:d     -r32.0<1>:d      {A@1}
        shr (16|M0)              r48.0<1>:ud   r82.0<1;1,0>:ud   28:w              
        add3 (16|M0)             r86.0<1>:d    r34.0<1;0>:d      -r38.0<1;0>:d     -r44.0<1>:d      {A@1}
        and (16|M0)              r90.0<1>:d    r48.0<1;1,0>:d    8:w               {Compacted,I@2}
        bfn.0xEA (16|M0)         r50.0<1>:ud   r86.0<1;0>:ud     r48.0<1;0>:ud     r43.4<0>:ud      {I@2} // s0|s1&s2
(W)     mov (8|M0)               r52.0<2>:d    r50.1<2;1,0>:d                   {I@1}
(W)     mov (8|M0)               r52.1<2>:d    r50.0<2;1,0>:d                  
        mov (16|M0)              r88.0<1>:d    r52.0<1;1,0>:d                   {I@1}
(~f1.0) goto (16|M0)                         L5592                  L5592                
L5488:
        shl (16|M0)              r12.0<1>:d    r88.0<1;1,0>:d    4:w               {Compacted,I@2}
        shr (16|M0)              r16.0<1>:ud   r54.0<1;1,0>:ud   1:w              
(W)     mov (1|M0)               a0.0<1>:ud    r8.2<0;1,0>:d                    {A@1}
        bfn.0xFE (16|M0)         r12.0<1>:ud   r12.0<1;0>:ud     r86.0<1;0>:ud     r90.0<1>:ud      {I@3} // s0|s1|s2
        add3 (16|M0)             r16.0<1>:d    r16.0<1;0>:d      r42.7<0;0>:d      r7.2<0>:d        {I@3}
        mov (16|M0)              r18.0<1>:ud   r12.0<4;1,0>:ub                  {I@2}
        send.ugm (16|M0)         null     r16     r18:2   a0.0        0x24000904           {ExBSO,A@1,$15} // wr:2+2, rd:0; store.ugm.d8u32.a32.bss[a0.0]
L5592:
        join (16|M0)                         L5768                                
L5608:
(~f0.0) goto (16|M0)                         L5768                  L5856                
L5624:
(W)     cmp (1|M0)    (eq)f1.0   null<1>:f     r47.1<0;1,0>:f    inf:f              
        shr (16|M0)              r12.0<1>:ud   r54.0<1;1,0>:ud   4:w              
(W)     mov (1|M0)               a0.0<1>:ud    r8.2<0;1,0>:d                    {A@1}
        add3 (16|M0)             r12.0<1>:d    r12.0<1;0>:d      r43.3<0;0>:d      r7.2<0>:d        {I@2}
(W&~f1.0) cmp (1|M0)  (ne)f1.0   null<1>:f     r47.1<0;1,0>:f    r47.1<0;1,0>:f  
(W&~f1.0) sel (1|M0)             r2.0<2>:b     r47.12<0;1,0>:b   127:w              
        mov (16|M0)              r14.0<1>:ud   r2.0<0;1,0>:ub                   {I@1}
        send.ugm (16|M0)         null     r12     r14:2   a0.0        0x24000904           {ExBSO,A@1,$0} // wr:2+2, rd:0; store.ugm.d8u32.a32.bss[a0.0]
        goto (16|M0)                         L5768                  L5856                
L5768:
        join (16|M0)                         L5856                                
L5784:
(W)     shl (1|M0)               r4.6<1>:d     r43.5<0;1,0>:d    2:w              
(W)     mov (1|M0)               a0.0<1>:ud    r7.6<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$3.src}
(W)     add3 (1|M0)              r9.0<1>:d     r43.1<0;0>:d      -r43.2<0;0>:d     r4.6<0>:d        {I@2}
(W)     send.ugm (1|M0)          null     r9      r66:2   a0.0        0x2200C704           {ExBSO,A@1,$1} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
L5856:
        join (16|M0)                         L5912                                
L5872:
        add (16|M0)              r54.0<1>:d    r54.0<1;1,0>:d    128:w               {Compacted}
        cmp (16|M0)   (lt)f1.1   null<1>:d     r54.0<1;1,0>:ud   r6.4<0;1,0>:ud   {I@1}
(f1.1)  goto.b (16|M0)                       L5912                  L2080                
L5912:
        join (16|M0)                         L5928                                
L5928:
(W)     mov (8|M0)               r255.0<1>:f   r29.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r255    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L5952:
(W)     mov (16|M0)              null<1>:ud    0x65324A15:ud                             
(W)     mov (16|M0)              null<1>:ud    0xBD71FD68:ud                             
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
