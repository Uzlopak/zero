L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     sync.nop                             null                             {Compacted,I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x022843FD           {$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r1.0<1>:ud    r0.0<1;1,0>:ud                  
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (1|M0)               r125.0<1>:d   r1.7<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               r125.1<1>:d   r1.1<0;1,0>:d     24:w               {Compacted}
(W)     shl (1|M0)               r2.0<1>:d     r1.6<0;1,0>:d     7:w               {Compacted}
(W)     shl (1|M0)               r2.1<1>:d     r1.8<0;1,0>:ub    4:w              
(W)     add (1|M0)               r125.2<1>:d   r2.0<0;1,0>:d     r2.1<0;1,0>:d    {I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r3.2<0;1,0>:d                   
(W)     shl (1|M0)               r121.0<1>:d   r125.0<0;1,0>:d   2:w               {Compacted,I@6}
(W)     sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r122     r121    null:0  a0.0        0x22108500           {ExBSO,$0} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mov (1|M0)               r125.3<1>:d   r122.0<0;1,0>:d                  {$0.dst}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r125.1<0;1,0>:ud  r125.3<0;1,0>:ud {I@1}
(W&~f0.0) jmpi                               L14800                                
L296:
(W)     add (1|M0)               r2.0<1>:d     r125.3<0;1,0>:d   -r125.1<0;1,0>:d
(W)     add (1|M0)               r2.0<1>:d     r2.0<0;1,0>:d     7:w               {Compacted,I@1}
(W)     shr (1|M0)               r2.0<1>:ud    r2.0<0;1,0>:ud    3:w               {I@1}
(W)     sel (1|M0)    (lt)f0.0   r125.4<1>:ud  r2.0<0;1,0>:ud    3:w               {I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r3.4<0;1,0>:d                   
(W)     sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r122     r121    null:0  a0.0        0x22108500           {ExBSO,$0} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     add (1|M0)               r2.0<1>:d     r122.0<0;1,0>:d   r125.1<0;1,0>:d  {Compacted,$0.dst}
(W)     shl (1|M0)               r3.7<1>:d     r2.4<0;1,0>:d     1:w              
(W)     mul (1|M0)               r127.0<1>:d   r2.0<0;1,0>:d     r3.14<0;1,0>:uw  {I@1}
(W)     mul (1|M0)               r127.1<1>:d   r2.0<0;1,0>:d     r3.15<0;1,0>:uw 
(W)     shl (1|M0)               r127.1<1>:d   r127.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r125.7<1>:d   r127.0<0;1,0>:d   r127.1<0;1,0>:d  {I@1}
(W)     shl (1|M0)               r3.6<1>:d     r2.4<0;1,0>:d     4:w              
(W)     shr (1|M0)               r126.0<1>:ud  r2.4<0;1,0>:ud    8:w              
(W)     mul (1|M0)               r126.0<1>:d   r126.0<0;1,0>:d   1152:w               {Compacted,I@1}
(W)     mul (1|M0)               r127.0<1>:d   r125.0<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mul (1|M0)               r127.1<1>:d   r125.0<0;1,0>:d   r2.11<0;1,0>:uw 
(W)     shl (1|M0)               r127.1<1>:d   r127.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r2.0<1>:d     r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r2.0<1>:d     r2.0<0;1,0>:d     r125.2<0;1,0>:d  {Compacted,I@1}
(W)     shr (1|M0)               r2.0<1>:ud    r2.0<0;1,0>:ud    3:w               {I@1}
(W)     mul (1|M0)               r127.0<1>:d   r2.0<0;1,0>:d     r126.0<0;1,0>:uw {I@1}
(W)     mul (1|M0)               r127.1<1>:d   r2.0<0;1,0>:d     r126.1<0;1,0>:uw
(W)     shl (1|M0)               r127.1<1>:d   r127.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r126.1<1>:d   r127.0<0;1,0>:d   r127.1<0;1,0>:d  {I@1}
(W)     add (1|M0)               r126.1<1>:d   r126.1<0;1,0>:d   r2.7<0;1,0>:d    {I@1}
(W)     mul (1|M0)               r127.0<1>:d   r125.0<0;1,0>:d   r2.12<0;1,0>:uw 
(W)     mul (1|M0)               r127.1<1>:d   r125.0<0;1,0>:d   r2.13<0;1,0>:uw 
(W)     shl (1|M0)               r127.1<1>:d   r127.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r2.0<1>:d     r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r2.0<1>:d     r2.0<0;1,0>:d     r125.1<0;1,0>:d  {Compacted,I@1}
(W)     shl (1|M0)               r126.2<1>:d   r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shl (1|M0)               r126.3<1>:d   r2.5<0;1,0>:d     2:w              
(W)     shr (1|M0)               r125.5<1>:ud  r2.4<0;1,0>:ud    5:w              
(W)     mov (1|M0)               r125.6<1>:d   0:w                              
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                   
(W)     mov (1|M0)               a0.1<1>:ud    r3.1<0;1,0>:d                   
(W)     mov (1|M0)               a0.2<1>:ud    r3.3<0;1,0>:d                   
(W)     mov (1|M0)               a0.3<1>:ud    r3.5<0;1,0>:d                   
(W)     mov (8|M0)               r100.0<1>:ud  0x3C003C00:ud                             
        mov (8|M0)               r101.0<1>:ud  r100.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r102.0<1>:ud  r100.0<1;1,0>:ud                
        mov (8|M0)               r103.0<1>:ud  r100.0<1;1,0>:ud                
        mov (8|M0)               r104.0<1>:ud  r100.0<1;1,0>:ud                
        mov (8|M0)               r105.0<1>:ud  r100.0<1;1,0>:ud                
        mov (8|M0)               r106.0<1>:ud  r100.0<1;1,0>:ud                
        mov (8|M0)               r107.0<1>:ud  r100.0<1;1,0>:ud                
        mov (8|M0)               r4.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r5.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r6.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r7.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r8.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r9.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r10.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r11.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r12.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r13.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r14.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r15.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r16.0<1>:f    0.0:f                               {Compacted}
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
        mov (8|M0)               r38.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r39.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r40.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r41.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r42.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r43.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r44.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r45.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r46.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r47.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r48.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r49.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r50.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r51.0<1>:f    0.0:f                               {Compacted}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:ud    r125.5<0;1,0>:ud  0:w              
(W&f0.0) jmpi                                L7352                                
L1376:
(W)     and (1|M0)               r126.4<1>:d   r125.6<0;1,0>:d   7:w              
(W)     shr (1|M0)               r2.0<1>:ud    r125.6<0;1,0>:ud  3:w              
(W)     mul (1|M0)               r2.0<1>:d     r2.0<0;1,0>:d     1152:w               {Compacted,I@1}
(W)     add (1|M0)               r2.0<1>:d     r2.0<0;1,0>:d     r126.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     r126.0<0;1,0>:d  {Compacted,I@1}
(W)     shr (1|M0)               r2.2<1>:ud    r126.4<0;1,0>:ud  1:w               {I@5}
(W)     shl (1|M0)               r2.2<1>:d     r2.2<0;1,0>:d     8:w               {I@1}
(W)     add (1|M0)               r2.2<1>:d     r2.2<0;1,0>:d     128:w               {I@1}
(W)     and (1|M0)               r126.5<1>:d   r126.4<0;1,0>:d   1:w              
(W)     shl (1|M0)               r126.5<1>:d   r126.5<0;1,0>:d   2:w               {I@1}
(W)     shl (1|M0)               r2.3<1>:d     r125.6<0;1,0>:d   9:w              
(W)     add (1|M0)               r2.3<1>:d     r2.3<0;1,0>:d     r125.7<0;1,0>:d  {I@1}
(W)     mov (1|M0)               r121.0<1>:d   r2.0<0;1,0>:d                   
(W)     add (1|M0)               r122.0<1>:d   r2.0<0;1,0>:d     32:w               {Compacted}
(W)     add (1|M0)               r123.0<1>:d   r2.0<0;1,0>:d     64:w               {Compacted}
(W)     add (1|M0)               r124.0<1>:d   r2.0<0;1,0>:d     96:w               {Compacted}
(W)     sync.nop                             null                             {Compacted,I@4}
(W)     send.ugm (1|M0)          r108     r121    null:0  a0.1        0x2210C500           {ExBSO,$0} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.1]
(W)     sync.nop                             null                             {Compacted,I@3}
(W)     send.ugm (1|M0)          r109     r122    null:0  a0.1        0x2210C500           {ExBSO,$1} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.1]
(W)     sync.nop                             null                             {Compacted,I@2}
(W)     send.ugm (1|M0)          r110     r123    null:0  a0.1        0x2210C500           {ExBSO,$2} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.1]
(W)     sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r111     r124    null:0  a0.1        0x2210C500           {ExBSO,$3} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.1]
(W)     sync.nop                             null                             {Compacted,$0.src}
(W)     add (1|M0)               r121.0<1>:d   r2.0<0;1,0>:d     r2.2<0;1,0>:d    {Compacted,I@7}
(W)     sync.nop                             null                             {Compacted,$1.src}
(W)     add (1|M0)               r122.0<1>:d   r121.0<0;1,0>:d   128:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          r52      r121    null:0  a0.1        0x2240E500           {ExBSO,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.1]
(W)     sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r56      r122    null:0  a0.1        0x2240E500           {ExBSO,$5} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.1]
(W)     mov (1|M0)               r121.0<1>:d   r2.1<0;1,0>:d                    {$4.src}
(W)     add (1|M0)               r122.0<1>:d   r2.1<0;1,0>:d     32:w               {Compacted,$5.src}
(W)     add (1|M0)               r123.0<1>:d   r2.1<0;1,0>:d     64:w               {Compacted,$2.src}
(W)     add (1|M0)               r124.0<1>:d   r2.1<0;1,0>:d     96:w               {Compacted,$3.src}
(W)     sync.nop                             null                             {Compacted,I@4}
(W)     send.ugm (1|M0)          r112     r121    null:0  a0.1        0x2210C500           {ExBSO,$6} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.1]
(W)     sync.nop                             null                             {Compacted,I@3}
(W)     send.ugm (1|M0)          r113     r122    null:0  a0.1        0x2210C500           {ExBSO,$7} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.1]
(W)     sync.nop                             null                             {Compacted,I@2}
(W)     send.ugm (1|M0)          r114     r123    null:0  a0.1        0x2210C500           {ExBSO,$8} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.1]
(W)     sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r115     r124    null:0  a0.1        0x2210C500           {ExBSO,$9} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.1]
(W)     add (1|M0)               r121.0<1>:d   r2.1<0;1,0>:d     r2.2<0;1,0>:d    {$6.src}
(W)     sync.nop                             null                             {Compacted,$7.src}
(W)     add (1|M0)               r122.0<1>:d   r121.0<0;1,0>:d   128:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          r68      r121    null:0  a0.1        0x2240E500           {ExBSO,$10} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.1]
(W)     sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r72      r122    null:0  a0.1        0x2240E500           {ExBSO,$11} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.1]
(W)     add (1|M0)               r126.6<1>:d   r126.4<0;1,0>:d   -4:w              
(W)     shl (1|M0)               r126.6<1>:d   r126.6<0;1,0>:d   3:w               {I@1}
(W)     add (1|M0)               r126.7<1>:d   r126.6<0;1,0>:d   6:w               {I@1}
(W)     shl (1|M0)               r2.3<1>:d     r126.4<0;1,0>:d   3:w              
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r126.4<0;1,0>:ud  4:w              
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
(W&~f0.1) jmpi                               L2168                                
L2088:
        shr (8|M0)               r117.0<1>:ud  r109.0<1;1,0>:ud  r2.3<0;1,0>:d    {I@3}
        shr (8|M0)               r118.0<1>:ud  r110.0<1;1,0>:ud  r2.3<0;1,0>:d   
        and (8|M0)               r117.0<1>:ud  r117.0<1;1,0>:ud  63:w               {I@2}
        and (8|M0)               r118.0<1>:ud  r118.0<1;1,0>:ud  63:w               {I@2}
(W)     jmpi                                 L2344                                
L2168:
        shr (8|M0)               r116.0<1>:ud  r111.0<1;1,0>:ud  r126.6<0;1,0>:d 
        and (8|M0)               r116.0<1>:ud  r116.0<1;1,0>:ud  255:w               {I@1}
        and (8|M0)               r117.0<1>:ud  r116.0<1;1,0>:ud  15:w               {I@1}
        shr (8|M0)               r118.0<1>:ud  r116.0<1;1,0>:ud  4:w              
        shr (8|M0)               r116.0<1>:ud  r109.0<1;1,0>:ud  r126.7<0;1,0>:d 
        and (8|M0)               r116.0<1>:ud  r116.0<1;1,0>:ud  3:w               {I@1}
        shl (8|M0)               r116.0<1>:ud  r116.0<1;1,0>:ud  4:w               {I@1}
        or (8|M0)                r117.0<1>:ud  r117.0<1;1,0>:ud  r116.0<1;1,0>:ud {Compacted,I@1}
        shr (8|M0)               r116.0<1>:ud  r110.0<1;1,0>:ud  r126.7<0;1,0>:d 
        and (8|M0)               r116.0<1>:ud  r116.0<1;1,0>:ud  3:w               {I@1}
        shl (8|M0)               r116.0<1>:ud  r116.0<1;1,0>:ud  4:w               {I@1}
        or (8|M0)                r118.0<1>:ud  r118.0<1;1,0>:ud  r116.0<1;1,0>:ud {Compacted,I@1}
L2344:
        mov (8|M0)               r117.0<1>:f   r117.0<1;1,0>:ud                 {Compacted,I@5}
        mov (8|M0)               r118.0<1>:f   r118.0<1;1,0>:ud                 {Compacted,I@1}
        mov (8|M0)               r116.0<1>:f   r108.0<1;1,0>:hf                
        mul (8|M0)               r117.0<1>:f   r117.0<1;1,0>:f   r116.0<1;1,0>:f  {Compacted,F@1}
        mov (8|M0)               r116.0<1>:f   -r108.8<1;1,0>:hf               
        mul (8|M0)               r118.0<1>:f   r118.0<1;1,0>:f   r116.0<1;1,0>:f  {Compacted,F@1}
        shr (8|M0)               r116.0<1>:ud  r59.0<1;1,0>:ud   r126.5<0;1,0>:d  {F@1}
        and (8|M0)               r116.0<1>:ud  r116.0<1;1,0>:ud  0xF0F0F0F:ud              {I@1}
        mov (8|M0)               r121.0<4>:ub  r116.1<4;1,0>:ub                 {I@1}
        mov (8|M0)               r122.0<4>:ub  r116.2<4;1,0>:ub                
        mov (8|M0)               r123.0<4>:ub  r116.3<4;1,0>:ub                
        mov (8|M0)               r66.0<2>:hf   r116.0<4;1,0>:ub                
        mov (8|M0)               r124.0<2>:hf  r121.0<4;1,0>:ub                 {I@3}
        mov (8|M0)               r67.0<2>:hf   r122.0<4;1,0>:ub                 {I@2}
        mov (8|M0)               r121.0<2>:hf  r123.0<4;1,0>:ub                 {I@1}
        mov (8|M0)               r66.1<2>:uw   r124.0<2;1,0>:uw                 {F@3}
        mov (8|M0)               r67.1<2>:uw   r121.0<2;1,0>:uw                 {F@1}
        shr (8|M0)               r116.0<1>:ud  r58.0<1;1,0>:ud   r126.5<0;1,0>:d  {F@4}
        and (8|M0)               r116.0<1>:ud  r116.0<1;1,0>:ud  0xF0F0F0F:ud              {I@1}
        mov (8|M0)               r121.0<4>:ub  r116.1<4;1,0>:ub                 {I@1}
        mov (8|M0)               r122.0<4>:ub  r116.2<4;1,0>:ub                 {F@2}
        mov (8|M0)               r123.0<4>:ub  r116.3<4;1,0>:ub                
        mov (8|M0)               r64.0<2>:hf   r116.0<4;1,0>:ub                
        mov (8|M0)               r124.0<2>:hf  r121.0<4;1,0>:ub                 {I@3}
        mov (8|M0)               r65.0<2>:hf   r122.0<4;1,0>:ub                 {I@2}
        mov (8|M0)               r121.0<2>:hf  r123.0<4;1,0>:ub                 {I@1}
        mov (8|M0)               r64.1<2>:uw   r124.0<2;1,0>:uw                 {F@3}
        mov (8|M0)               r65.1<2>:uw   r121.0<2;1,0>:uw                 {F@1}
        shr (8|M0)               r116.0<1>:ud  r57.0<1;1,0>:ud   r126.5<0;1,0>:d  {F@4}
        and (8|M0)               r116.0<1>:ud  r116.0<1;1,0>:ud  0xF0F0F0F:ud              {I@1}
        mov (8|M0)               r121.0<4>:ub  r116.1<4;1,0>:ub                 {I@1}
        mov (8|M0)               r122.0<4>:ub  r116.2<4;1,0>:ub                 {F@2}
        mov (8|M0)               r123.0<4>:ub  r116.3<4;1,0>:ub                
        mov (8|M0)               r62.0<2>:hf   r116.0<4;1,0>:ub                
        mov (8|M0)               r124.0<2>:hf  r121.0<4;1,0>:ub                 {I@3}
        mov (8|M0)               r63.0<2>:hf   r122.0<4;1,0>:ub                 {I@2}
        mov (8|M0)               r121.0<2>:hf  r123.0<4;1,0>:ub                 {I@1}
        mov (8|M0)               r62.1<2>:uw   r124.0<2;1,0>:uw                 {F@3}
        mov (8|M0)               r63.1<2>:uw   r121.0<2;1,0>:uw                 {F@1}
        shr (8|M0)               r116.0<1>:ud  r56.0<1;1,0>:ud   r126.5<0;1,0>:d  {F@4}
        and (8|M0)               r116.0<1>:ud  r116.0<1;1,0>:ud  0xF0F0F0F:ud              {I@1}
        mov (8|M0)               r121.0<4>:ub  r116.1<4;1,0>:ub                 {I@1}
        mov (8|M0)               r122.0<4>:ub  r116.2<4;1,0>:ub                 {F@2}
        mov (8|M0)               r123.0<4>:ub  r116.3<4;1,0>:ub                
        mov (8|M0)               r60.0<2>:hf   r116.0<4;1,0>:ub                
        mov (8|M0)               r124.0<2>:hf  r121.0<4;1,0>:ub                 {I@3}
        mov (8|M0)               r61.0<2>:hf   r122.0<4;1,0>:ub                 {I@2}
        mov (8|M0)               r121.0<2>:hf  r123.0<4;1,0>:ub                 {I@1}
        mov (8|M0)               r60.1<2>:uw   r124.0<2;1,0>:uw                 {F@3}
        mov (8|M0)               r61.1<2>:uw   r121.0<2;1,0>:uw                 {F@1}
        shr (8|M0)               r116.0<1>:ud  r55.0<1;1,0>:ud   r126.5<0;1,0>:d  {F@4}
        and (8|M0)               r116.0<1>:ud  r116.0<1;1,0>:ud  0xF0F0F0F:ud              {I@1}
        mov (8|M0)               r121.0<4>:ub  r116.1<4;1,0>:ub                 {I@1}
        mov (8|M0)               r122.0<4>:ub  r116.2<4;1,0>:ub                 {F@2}
        mov (8|M0)               r123.0<4>:ub  r116.3<4;1,0>:ub                
        mov (8|M0)               r58.0<2>:hf   r116.0<4;1,0>:ub                
        mov (8|M0)               r124.0<2>:hf  r121.0<4;1,0>:ub                 {I@3}
        mov (8|M0)               r59.0<2>:hf   r122.0<4;1,0>:ub                 {I@2}
        mov (8|M0)               r121.0<2>:hf  r123.0<4;1,0>:ub                 {I@1}
        mov (8|M0)               r58.1<2>:uw   r124.0<2;1,0>:uw                 {F@3}
        mov (8|M0)               r59.1<2>:uw   r121.0<2;1,0>:uw                 {F@1}
        shr (8|M0)               r116.0<1>:ud  r54.0<1;1,0>:ud   r126.5<0;1,0>:d  {F@4}
        and (8|M0)               r116.0<1>:ud  r116.0<1;1,0>:ud  0xF0F0F0F:ud              {I@1}
        mov (8|M0)               r121.0<4>:ub  r116.1<4;1,0>:ub                 {I@1}
        mov (8|M0)               r122.0<4>:ub  r116.2<4;1,0>:ub                 {F@2}
        mov (8|M0)               r123.0<4>:ub  r116.3<4;1,0>:ub                
        mov (8|M0)               r56.0<2>:hf   r116.0<4;1,0>:ub                
        mov (8|M0)               r124.0<2>:hf  r121.0<4;1,0>:ub                 {I@3}
        mov (8|M0)               r57.0<2>:hf   r122.0<4;1,0>:ub                 {I@2}
        mov (8|M0)               r121.0<2>:hf  r123.0<4;1,0>:ub                 {I@1}
        mov (8|M0)               r56.1<2>:uw   r124.0<2;1,0>:uw                 {F@3}
        mov (8|M0)               r57.1<2>:uw   r121.0<2;1,0>:uw                 {F@1}
        shr (8|M0)               r116.0<1>:ud  r53.0<1;1,0>:ud   r126.5<0;1,0>:d  {F@4}
        and (8|M0)               r116.0<1>:ud  r116.0<1;1,0>:ud  0xF0F0F0F:ud              {I@1}
        mov (8|M0)               r121.0<4>:ub  r116.1<4;1,0>:ub                 {I@1}
        mov (8|M0)               r122.0<4>:ub  r116.2<4;1,0>:ub                 {F@2}
        mov (8|M0)               r123.0<4>:ub  r116.3<4;1,0>:ub                
        mov (8|M0)               r54.0<2>:hf   r116.0<4;1,0>:ub                
        mov (8|M0)               r124.0<2>:hf  r121.0<4;1,0>:ub                 {I@3}
        mov (8|M0)               r55.0<2>:hf   r122.0<4;1,0>:ub                 {I@2}
        mov (8|M0)               r121.0<2>:hf  r123.0<4;1,0>:ub                 {I@1}
        mov (8|M0)               r54.1<2>:uw   r124.0<2;1,0>:uw                 {F@3}
        mov (8|M0)               r55.1<2>:uw   r121.0<2;1,0>:uw                 {F@1}
        shr (8|M0)               r116.0<1>:ud  r52.0<1;1,0>:ud   r126.5<0;1,0>:d  {F@4}
        and (8|M0)               r116.0<1>:ud  r116.0<1;1,0>:ud  0xF0F0F0F:ud              {I@1}
        mov (8|M0)               r121.0<4>:ub  r116.1<4;1,0>:ub                 {I@1}
        mov (8|M0)               r122.0<4>:ub  r116.2<4;1,0>:ub                 {F@2}
        mov (8|M0)               r123.0<4>:ub  r116.3<4;1,0>:ub                
        mov (8|M0)               r52.0<2>:hf   r116.0<4;1,0>:ub                
        mov (8|M0)               r124.0<2>:hf  r121.0<4;1,0>:ub                 {I@3}
        mov (8|M0)               r53.0<2>:hf   r122.0<4;1,0>:ub                 {I@2}
        mov (8|M0)               r121.0<2>:hf  r123.0<4;1,0>:ub                 {I@1}
        mov (8|M0)               r52.1<2>:uw   r124.0<2;1,0>:uw                 {F@3}
        mov (8|M0)               r53.1<2>:uw   r121.0<2;1,0>:uw                 {F@1}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r126.4<0;1,0>:ud  4:w              
(W&~f0.1) jmpi                               L3928                                
L3848:
        shr (8|M0)               r119.0<1>:ud  r113.0<1;1,0>:ud  r2.3<0;1,0>:d   
        shr (8|M0)               r120.0<1>:ud  r114.0<1;1,0>:ud  r2.3<0;1,0>:d   
        and (8|M0)               r119.0<1>:ud  r119.0<1;1,0>:ud  63:w               {I@2}
        and (8|M0)               r120.0<1>:ud  r120.0<1;1,0>:ud  63:w               {I@2}
(W)     jmpi                                 L4104                                
L3928:
        shr (8|M0)               r116.0<1>:ud  r115.0<1;1,0>:ud  r126.6<0;1,0>:d  {F@4}
        and (8|M0)               r116.0<1>:ud  r116.0<1;1,0>:ud  255:w               {I@1}
        and (8|M0)               r119.0<1>:ud  r116.0<1;1,0>:ud  15:w               {I@1}
        shr (8|M0)               r120.0<1>:ud  r116.0<1;1,0>:ud  4:w              
        shr (8|M0)               r116.0<1>:ud  r113.0<1;1,0>:ud  r126.7<0;1,0>:d 
        and (8|M0)               r116.0<1>:ud  r116.0<1;1,0>:ud  3:w               {I@1}
        shl (8|M0)               r116.0<1>:ud  r116.0<1;1,0>:ud  4:w               {I@1}
        or (8|M0)                r119.0<1>:ud  r119.0<1;1,0>:ud  r116.0<1;1,0>:ud {Compacted,I@1}
        shr (8|M0)               r116.0<1>:ud  r114.0<1;1,0>:ud  r126.7<0;1,0>:d 
        and (8|M0)               r116.0<1>:ud  r116.0<1;1,0>:ud  3:w               {I@1}
        shl (8|M0)               r116.0<1>:ud  r116.0<1;1,0>:ud  4:w               {I@1}
        or (8|M0)                r120.0<1>:ud  r120.0<1;1,0>:ud  r116.0<1;1,0>:ud {Compacted,I@1}
L4104:
        mov (8|M0)               r119.0<1>:f   r119.0<1;1,0>:ud                 {Compacted,I@5}
        mov (8|M0)               r120.0<1>:f   r120.0<1;1,0>:ud                 {Compacted,I@1}
        mov (8|M0)               r116.0<1>:f   r112.0<1;1,0>:hf                
        mul (8|M0)               r119.0<1>:f   r119.0<1;1,0>:f   r116.0<1;1,0>:f  {Compacted,F@1}
        mov (8|M0)               r116.0<1>:f   -r112.8<1;1,0>:hf               
        mul (8|M0)               r120.0<1>:f   r120.0<1;1,0>:f   r116.0<1;1,0>:f  {Compacted,F@1}
        shr (8|M0)               r116.0<1>:ud  r75.0<1;1,0>:ud   r126.5<0;1,0>:d  {F@1}
        and (8|M0)               r116.0<1>:ud  r116.0<1;1,0>:ud  0xF0F0F0F:ud              {I@1}
        mov (8|M0)               r121.0<4>:ub  r116.1<4;1,0>:ub                 {I@1}
        mov (8|M0)               r122.0<4>:ub  r116.2<4;1,0>:ub                 {F@7}
        mov (8|M0)               r123.0<4>:ub  r116.3<4;1,0>:ub                
        mov (8|M0)               r82.0<2>:hf   r116.0<4;1,0>:ub                
        mov (8|M0)               r124.0<2>:hf  r121.0<4;1,0>:ub                 {I@3}
        mov (8|M0)               r83.0<2>:hf   r122.0<4;1,0>:ub                 {I@2}
        mov (8|M0)               r121.0<2>:hf  r123.0<4;1,0>:ub                 {I@1}
        mov (8|M0)               r82.1<2>:uw   r124.0<2;1,0>:uw                 {F@3}
        mov (8|M0)               r83.1<2>:uw   r121.0<2;1,0>:uw                 {F@1}
        shr (8|M0)               r116.0<1>:ud  r74.0<1;1,0>:ud   r126.5<0;1,0>:d  {F@4}
        and (8|M0)               r116.0<1>:ud  r116.0<1;1,0>:ud  0xF0F0F0F:ud              {I@1}
        mov (8|M0)               r121.0<4>:ub  r116.1<4;1,0>:ub                 {I@1}
        mov (8|M0)               r122.0<4>:ub  r116.2<4;1,0>:ub                 {F@2}
        mov (8|M0)               r123.0<4>:ub  r116.3<4;1,0>:ub                
        mov (8|M0)               r80.0<2>:hf   r116.0<4;1,0>:ub                
        mov (8|M0)               r124.0<2>:hf  r121.0<4;1,0>:ub                 {I@3}
        mov (8|M0)               r81.0<2>:hf   r122.0<4;1,0>:ub                 {I@2}
        mov (8|M0)               r121.0<2>:hf  r123.0<4;1,0>:ub                 {I@1}
        mov (8|M0)               r80.1<2>:uw   r124.0<2;1,0>:uw                 {F@3}
        mov (8|M0)               r81.1<2>:uw   r121.0<2;1,0>:uw                 {F@1}
        shr (8|M0)               r116.0<1>:ud  r73.0<1;1,0>:ud   r126.5<0;1,0>:d  {F@4}
        and (8|M0)               r116.0<1>:ud  r116.0<1;1,0>:ud  0xF0F0F0F:ud              {I@1}
        mov (8|M0)               r121.0<4>:ub  r116.1<4;1,0>:ub                 {I@1}
        mov (8|M0)               r122.0<4>:ub  r116.2<4;1,0>:ub                 {F@2}
        mov (8|M0)               r123.0<4>:ub  r116.3<4;1,0>:ub                
        mov (8|M0)               r78.0<2>:hf   r116.0<4;1,0>:ub                
        mov (8|M0)               r124.0<2>:hf  r121.0<4;1,0>:ub                 {I@3}
        mov (8|M0)               r79.0<2>:hf   r122.0<4;1,0>:ub                 {I@2}
        mov (8|M0)               r121.0<2>:hf  r123.0<4;1,0>:ub                 {I@1}
        mov (8|M0)               r78.1<2>:uw   r124.0<2;1,0>:uw                 {F@3}
        mov (8|M0)               r79.1<2>:uw   r121.0<2;1,0>:uw                 {F@1}
        shr (8|M0)               r116.0<1>:ud  r72.0<1;1,0>:ud   r126.5<0;1,0>:d  {F@4}
        and (8|M0)               r116.0<1>:ud  r116.0<1;1,0>:ud  0xF0F0F0F:ud              {I@1}
        mov (8|M0)               r121.0<4>:ub  r116.1<4;1,0>:ub                 {I@1}
        mov (8|M0)               r122.0<4>:ub  r116.2<4;1,0>:ub                 {F@2}
        mov (8|M0)               r123.0<4>:ub  r116.3<4;1,0>:ub                
        mov (8|M0)               r76.0<2>:hf   r116.0<4;1,0>:ub                
        mov (8|M0)               r124.0<2>:hf  r121.0<4;1,0>:ub                 {I@3}
        mov (8|M0)               r77.0<2>:hf   r122.0<4;1,0>:ub                 {I@2}
        mov (8|M0)               r121.0<2>:hf  r123.0<4;1,0>:ub                 {I@1}
        mov (8|M0)               r76.1<2>:uw   r124.0<2;1,0>:uw                 {F@3}
        mov (8|M0)               r77.1<2>:uw   r121.0<2;1,0>:uw                 {F@1}
        shr (8|M0)               r116.0<1>:ud  r71.0<1;1,0>:ud   r126.5<0;1,0>:d  {F@4}
        and (8|M0)               r116.0<1>:ud  r116.0<1;1,0>:ud  0xF0F0F0F:ud              {I@1}
        mov (8|M0)               r121.0<4>:ub  r116.1<4;1,0>:ub                 {I@1}
        mov (8|M0)               r122.0<4>:ub  r116.2<4;1,0>:ub                 {F@2}
        mov (8|M0)               r123.0<4>:ub  r116.3<4;1,0>:ub                
        mov (8|M0)               r74.0<2>:hf   r116.0<4;1,0>:ub                
        mov (8|M0)               r124.0<2>:hf  r121.0<4;1,0>:ub                 {I@3}
        mov (8|M0)               r75.0<2>:hf   r122.0<4;1,0>:ub                 {I@2}
        mov (8|M0)               r121.0<2>:hf  r123.0<4;1,0>:ub                 {I@1}
        mov (8|M0)               r74.1<2>:uw   r124.0<2;1,0>:uw                 {F@3}
        mov (8|M0)               r75.1<2>:uw   r121.0<2;1,0>:uw                 {F@1}
        shr (8|M0)               r116.0<1>:ud  r70.0<1;1,0>:ud   r126.5<0;1,0>:d  {F@4}
        and (8|M0)               r116.0<1>:ud  r116.0<1;1,0>:ud  0xF0F0F0F:ud              {I@1}
        mov (8|M0)               r121.0<4>:ub  r116.1<4;1,0>:ub                 {I@1}
        mov (8|M0)               r122.0<4>:ub  r116.2<4;1,0>:ub                 {F@2}
        mov (8|M0)               r123.0<4>:ub  r116.3<4;1,0>:ub                
        mov (8|M0)               r72.0<2>:hf   r116.0<4;1,0>:ub                
        mov (8|M0)               r124.0<2>:hf  r121.0<4;1,0>:ub                 {I@3}
        mov (8|M0)               r73.0<2>:hf   r122.0<4;1,0>:ub                 {I@2}
        mov (8|M0)               r121.0<2>:hf  r123.0<4;1,0>:ub                 {I@1}
        mov (8|M0)               r72.1<2>:uw   r124.0<2;1,0>:uw                 {F@3}
        mov (8|M0)               r73.1<2>:uw   r121.0<2;1,0>:uw                 {F@1}
        shr (8|M0)               r116.0<1>:ud  r69.0<1;1,0>:ud   r126.5<0;1,0>:d  {F@4}
        and (8|M0)               r116.0<1>:ud  r116.0<1;1,0>:ud  0xF0F0F0F:ud              {I@1}
        mov (8|M0)               r121.0<4>:ub  r116.1<4;1,0>:ub                 {I@1}
        mov (8|M0)               r122.0<4>:ub  r116.2<4;1,0>:ub                 {F@2}
        mov (8|M0)               r123.0<4>:ub  r116.3<4;1,0>:ub                
        mov (8|M0)               r70.0<2>:hf   r116.0<4;1,0>:ub                
        mov (8|M0)               r124.0<2>:hf  r121.0<4;1,0>:ub                 {I@3}
        mov (8|M0)               r71.0<2>:hf   r122.0<4;1,0>:ub                 {I@2}
        mov (8|M0)               r121.0<2>:hf  r123.0<4;1,0>:ub                 {I@1}
        mov (8|M0)               r70.1<2>:uw   r124.0<2;1,0>:uw                 {F@3}
        mov (8|M0)               r71.1<2>:uw   r121.0<2;1,0>:uw                 {F@1}
        shr (8|M0)               r116.0<1>:ud  r68.0<1;1,0>:ud   r126.5<0;1,0>:d  {F@4}
        and (8|M0)               r116.0<1>:ud  r116.0<1;1,0>:ud  0xF0F0F0F:ud              {I@1}
        mov (8|M0)               r121.0<4>:ub  r116.1<4;1,0>:ub                 {I@1}
        mov (8|M0)               r122.0<4>:ub  r116.2<4;1,0>:ub                 {F@2}
        mov (8|M0)               r123.0<4>:ub  r116.3<4;1,0>:ub                
        mov (8|M0)               r68.0<2>:hf   r116.0<4;1,0>:ub                
        mov (8|M0)               r124.0<2>:hf  r121.0<4;1,0>:ub                 {I@3}
        mov (8|M0)               r69.0<2>:hf   r122.0<4;1,0>:ub                 {I@2}
        mov (8|M0)               r121.0<2>:hf  r123.0<4;1,0>:ub                 {I@1}
        mov (8|M0)               r68.1<2>:uw   r124.0<2;1,0>:uw                 {F@3}
        mov (8|M0)               r69.1<2>:uw   r121.0<2;1,0>:uw                 {F@1}
(W)     shl (1|M0)               r2.3<1>:d     r125.6<0;1,0>:d   9:w              
(W)     add (1|M0)               r2.3<1>:d     r2.3<0;1,0>:d     r125.7<0;1,0>:d  {I@1}
(W)     mov (1|M0)               r121.0<1>:d   r2.3<0;1,0>:d                    {I@1}
(W)     add (1|M0)               r122.0<1>:d   r2.3<0;1,0>:d     128:w               {Compacted,F@2}
(W)     add (1|M0)               r123.0<1>:d   r2.3<0;1,0>:d     256:w               {Compacted}
(W)     add (1|M0)               r124.0<1>:d   r2.3<0;1,0>:d     384:w               {Compacted}
(W)     sync.nop                             null                             {Compacted,I@4}
(W)     send.ugm (1|M0)          r84      r121    null:0  a0.0        0x2240E500           {ExBSO,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     sync.nop                             null                             {Compacted,I@3}
(W)     send.ugm (1|M0)          r88      r122    null:0  a0.0        0x2240E500           {ExBSO,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     sync.nop                             null                             {Compacted,I@2}
(W)     send.ugm (1|M0)          r92      r123    null:0  a0.0        0x2240E500           {ExBSO,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r96      r124    null:0  a0.0        0x2240E500           {ExBSO,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     sync.nop                             null                             {Compacted,$1.dst}
        dpas.8x8 (8|M0)          r108:f        null:f            r52:hf            r84.0:hf         {$0}
(W)     sync.nop                             null                             {Compacted,$2.dst}
(W)     sync.nop                             null                             {Compacted,$3.dst}
        dpas.8x8 (8|M0)          r108:f        r108:f            r60:hf            r92.0:hf         {$0}
        mad (8|M0)               r4.0<1>:f     r4.0<1;0>:f       r117.0<1;0>:f     r108.0<1>:f      {Compacted,$0.dst}
        mad (8|M0)               r5.0<1>:f     r5.0<1;0>:f       r117.0<1;0>:f     r109.0<1>:f      {Compacted}
        mad (8|M0)               r6.0<1>:f     r6.0<1;0>:f       r117.0<1;0>:f     r110.0<1>:f      {Compacted}
        mad (8|M0)               r7.0<1>:f     r7.0<1;0>:f       r117.0<1;0>:f     r111.0<1>:f      {Compacted}
        mad (8|M0)               r8.0<1>:f     r8.0<1;0>:f       r117.0<1;0>:f     r112.0<1>:f      {Compacted}
        mad (8|M0)               r9.0<1>:f     r9.0<1;0>:f       r117.0<1;0>:f     r113.0<1>:f      {Compacted}
        mad (8|M0)               r10.0<1>:f    r10.0<1;0>:f      r117.0<1;0>:f     r114.0<1>:f      {Compacted}
        mad (8|M0)               r11.0<1>:f    r11.0<1;0>:f      r117.0<1;0>:f     r115.0<1>:f      {Compacted}
(W)     sync.nop                             null                             {Compacted,A@1}
        dpas.8x8 (8|M0)          r108:f        null:f            r68:hf            r84.0:hf         {$0}
        dpas.8x8 (8|M0)          r108:f        r108:f            r76:hf            r92.0:hf         {$0}
        mad (8|M0)               r12.0<1>:f    r12.0<1;0>:f      r119.0<1;0>:f     r108.0<1>:f      {Compacted,$0.dst}
        mad (8|M0)               r13.0<1>:f    r13.0<1;0>:f      r119.0<1;0>:f     r109.0<1>:f      {Compacted}
        mad (8|M0)               r14.0<1>:f    r14.0<1;0>:f      r119.0<1;0>:f     r110.0<1>:f      {Compacted}
        mad (8|M0)               r15.0<1>:f    r15.0<1;0>:f      r119.0<1;0>:f     r111.0<1>:f      {Compacted}
        mad (8|M0)               r16.0<1>:f    r16.0<1;0>:f      r119.0<1;0>:f     r112.0<1>:f      {Compacted}
        mad (8|M0)               r17.0<1>:f    r17.0<1;0>:f      r119.0<1;0>:f     r113.0<1>:f      {Compacted}
        mad (8|M0)               r18.0<1>:f    r18.0<1;0>:f      r119.0<1;0>:f     r114.0<1>:f      {Compacted}
        mad (8|M0)               r19.0<1>:f    r19.0<1;0>:f      r119.0<1;0>:f     r115.0<1>:f      {Compacted}
(W)     sync.nop                             null                             {Compacted,F@1}
        dpas.8x8 (8|M0)          r108:f        null:f            r100:hf           r84.0:hf         {$0}
        dpas.8x8 (8|M0)          r108:f        r108:f            r100:hf           r92.0:hf         {$0}
        mad (8|M0)               r4.0<1>:f     r4.0<1;0>:f       r118.0<1;0>:f     r108.0<1>:f      {Compacted,$0.dst}
        mad (8|M0)               r5.0<1>:f     r5.0<1;0>:f       r118.0<1;0>:f     r109.0<1>:f      {Compacted}
        mad (8|M0)               r6.0<1>:f     r6.0<1;0>:f       r118.0<1;0>:f     r110.0<1>:f      {Compacted}
        mad (8|M0)               r7.0<1>:f     r7.0<1;0>:f       r118.0<1;0>:f     r111.0<1>:f      {Compacted}
        mad (8|M0)               r8.0<1>:f     r8.0<1;0>:f       r118.0<1;0>:f     r112.0<1>:f      {Compacted}
        mad (8|M0)               r9.0<1>:f     r9.0<1;0>:f       r118.0<1;0>:f     r113.0<1>:f      {Compacted}
        mad (8|M0)               r10.0<1>:f    r10.0<1;0>:f      r118.0<1;0>:f     r114.0<1>:f      {Compacted}
        mad (8|M0)               r11.0<1>:f    r11.0<1;0>:f      r118.0<1;0>:f     r115.0<1>:f      {Compacted}
        mad (8|M0)               r12.0<1>:f    r12.0<1;0>:f      r120.0<1;0>:f     r108.0<1>:f      {Compacted}
        mad (8|M0)               r13.0<1>:f    r13.0<1;0>:f      r120.0<1;0>:f     r109.0<1>:f      {Compacted}
        mad (8|M0)               r14.0<1>:f    r14.0<1;0>:f      r120.0<1;0>:f     r110.0<1>:f      {Compacted}
        mad (8|M0)               r15.0<1>:f    r15.0<1;0>:f      r120.0<1;0>:f     r111.0<1>:f      {Compacted}
        mad (8|M0)               r16.0<1>:f    r16.0<1;0>:f      r120.0<1;0>:f     r112.0<1>:f      {Compacted}
        mad (8|M0)               r17.0<1>:f    r17.0<1;0>:f      r120.0<1;0>:f     r113.0<1>:f      {Compacted}
        mad (8|M0)               r18.0<1>:f    r18.0<1;0>:f      r120.0<1;0>:f     r114.0<1>:f      {Compacted}
        mad (8|M0)               r19.0<1>:f    r19.0<1;0>:f      r120.0<1;0>:f     r115.0<1>:f      {Compacted}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r125.4<0;1,0>:ud  1:w              
(W&~f0.1) jmpi                               L7304                                
L6168:
(W)     add (1|M0)               r2.3<1>:d     r2.3<0;1,0>:d     r3.6<0;1,0>:d   
(W)     mov (1|M0)               r121.0<1>:d   r2.3<0;1,0>:d                    {I@1}
(W)     add (1|M0)               r122.0<1>:d   r2.3<0;1,0>:d     128:w               {Compacted}
(W)     add (1|M0)               r123.0<1>:d   r2.3<0;1,0>:d     256:w               {Compacted}
(W)     add (1|M0)               r124.0<1>:d   r2.3<0;1,0>:d     384:w               {Compacted}
(W)     sync.nop                             null                             {Compacted,I@4}
(W)     send.ugm (1|M0)          r84      r121    null:0  a0.0        0x2240E500           {ExBSO,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     sync.nop                             null                             {Compacted,I@3}
(W)     send.ugm (1|M0)          r88      r122    null:0  a0.0        0x2240E500           {ExBSO,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     sync.nop                             null                             {Compacted,I@2}
(W)     send.ugm (1|M0)          r92      r123    null:0  a0.0        0x2240E500           {ExBSO,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r96      r124    null:0  a0.0        0x2240E500           {ExBSO,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     sync.nop                             null                             {Compacted,$1.dst}
(W)     sync.nop                             null                             {Compacted,F@1}
        dpas.8x8 (8|M0)          r108:f        null:f            r52:hf            r84.0:hf         {$0}
(W)     sync.nop                             null                             {Compacted,$2.dst}
(W)     sync.nop                             null                             {Compacted,$3.dst}
        dpas.8x8 (8|M0)          r108:f        r108:f            r60:hf            r92.0:hf         {$0}
        mad (8|M0)               r20.0<1>:f    r20.0<1;0>:f      r117.0<1;0>:f     r108.0<1>:f      {Compacted,$0.dst}
        mad (8|M0)               r21.0<1>:f    r21.0<1;0>:f      r117.0<1;0>:f     r109.0<1>:f      {Compacted}
        mad (8|M0)               r22.0<1>:f    r22.0<1;0>:f      r117.0<1;0>:f     r110.0<1>:f      {Compacted}
        mad (8|M0)               r23.0<1>:f    r23.0<1;0>:f      r117.0<1;0>:f     r111.0<1>:f      {Compacted}
        mad (8|M0)               r24.0<1>:f    r24.0<1;0>:f      r117.0<1;0>:f     r112.0<1>:f      {Compacted}
        mad (8|M0)               r25.0<1>:f    r25.0<1;0>:f      r117.0<1;0>:f     r113.0<1>:f      {Compacted}
        mad (8|M0)               r26.0<1>:f    r26.0<1;0>:f      r117.0<1;0>:f     r114.0<1>:f      {Compacted}
        mad (8|M0)               r27.0<1>:f    r27.0<1;0>:f      r117.0<1;0>:f     r115.0<1>:f      {Compacted}
(W)     sync.nop                             null                             {Compacted,F@1}
        dpas.8x8 (8|M0)          r108:f        null:f            r68:hf            r84.0:hf         {$0}
        dpas.8x8 (8|M0)          r108:f        r108:f            r76:hf            r92.0:hf         {$0}
        mad (8|M0)               r28.0<1>:f    r28.0<1;0>:f      r119.0<1;0>:f     r108.0<1>:f      {Compacted,$0.dst}
        mad (8|M0)               r29.0<1>:f    r29.0<1;0>:f      r119.0<1;0>:f     r109.0<1>:f      {Compacted}
        mad (8|M0)               r30.0<1>:f    r30.0<1;0>:f      r119.0<1;0>:f     r110.0<1>:f      {Compacted}
        mad (8|M0)               r31.0<1>:f    r31.0<1;0>:f      r119.0<1;0>:f     r111.0<1>:f      {Compacted}
        mad (8|M0)               r32.0<1>:f    r32.0<1;0>:f      r119.0<1;0>:f     r112.0<1>:f      {Compacted}
        mad (8|M0)               r33.0<1>:f    r33.0<1;0>:f      r119.0<1;0>:f     r113.0<1>:f      {Compacted}
        mad (8|M0)               r34.0<1>:f    r34.0<1;0>:f      r119.0<1;0>:f     r114.0<1>:f      {Compacted}
        mad (8|M0)               r35.0<1>:f    r35.0<1;0>:f      r119.0<1;0>:f     r115.0<1>:f      {Compacted}
(W)     sync.nop                             null                             {Compacted,F@1}
        dpas.8x8 (8|M0)          r108:f        null:f            r100:hf           r84.0:hf         {$0}
        dpas.8x8 (8|M0)          r108:f        r108:f            r100:hf           r92.0:hf         {$0}
        mad (8|M0)               r20.0<1>:f    r20.0<1;0>:f      r118.0<1;0>:f     r108.0<1>:f      {Compacted,$0.dst}
        mad (8|M0)               r21.0<1>:f    r21.0<1;0>:f      r118.0<1;0>:f     r109.0<1>:f      {Compacted}
        mad (8|M0)               r22.0<1>:f    r22.0<1;0>:f      r118.0<1;0>:f     r110.0<1>:f      {Compacted}
        mad (8|M0)               r23.0<1>:f    r23.0<1;0>:f      r118.0<1;0>:f     r111.0<1>:f      {Compacted}
        mad (8|M0)               r24.0<1>:f    r24.0<1;0>:f      r118.0<1;0>:f     r112.0<1>:f      {Compacted}
        mad (8|M0)               r25.0<1>:f    r25.0<1;0>:f      r118.0<1;0>:f     r113.0<1>:f      {Compacted}
        mad (8|M0)               r26.0<1>:f    r26.0<1;0>:f      r118.0<1;0>:f     r114.0<1>:f      {Compacted}
        mad (8|M0)               r27.0<1>:f    r27.0<1;0>:f      r118.0<1;0>:f     r115.0<1>:f      {Compacted}
        mad (8|M0)               r28.0<1>:f    r28.0<1;0>:f      r120.0<1;0>:f     r108.0<1>:f      {Compacted}
        mad (8|M0)               r29.0<1>:f    r29.0<1;0>:f      r120.0<1;0>:f     r109.0<1>:f      {Compacted}
        mad (8|M0)               r30.0<1>:f    r30.0<1;0>:f      r120.0<1;0>:f     r110.0<1>:f      {Compacted}
        mad (8|M0)               r31.0<1>:f    r31.0<1;0>:f      r120.0<1;0>:f     r111.0<1>:f      {Compacted}
        mad (8|M0)               r32.0<1>:f    r32.0<1;0>:f      r120.0<1;0>:f     r112.0<1>:f      {Compacted}
        mad (8|M0)               r33.0<1>:f    r33.0<1;0>:f      r120.0<1;0>:f     r113.0<1>:f      {Compacted}
        mad (8|M0)               r34.0<1>:f    r34.0<1;0>:f      r120.0<1;0>:f     r114.0<1>:f      {Compacted}
        mad (8|M0)               r35.0<1>:f    r35.0<1;0>:f      r120.0<1;0>:f     r115.0<1>:f      {Compacted}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r125.4<0;1,0>:ud  2:w              
(W&~f0.1) jmpi                               L7304                                
L6752:
(W)     add (1|M0)               r2.3<1>:d     r2.3<0;1,0>:d     r3.6<0;1,0>:d   
(W)     mov (1|M0)               r121.0<1>:d   r2.3<0;1,0>:d                    {I@1}
(W)     add (1|M0)               r122.0<1>:d   r2.3<0;1,0>:d     128:w               {Compacted}
(W)     add (1|M0)               r123.0<1>:d   r2.3<0;1,0>:d     256:w               {Compacted}
(W)     add (1|M0)               r124.0<1>:d   r2.3<0;1,0>:d     384:w               {Compacted}
(W)     sync.nop                             null                             {Compacted,I@4}
(W)     send.ugm (1|M0)          r84      r121    null:0  a0.0        0x2240E500           {ExBSO,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     sync.nop                             null                             {Compacted,I@3}
(W)     send.ugm (1|M0)          r88      r122    null:0  a0.0        0x2240E500           {ExBSO,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     sync.nop                             null                             {Compacted,I@2}
(W)     send.ugm (1|M0)          r92      r123    null:0  a0.0        0x2240E500           {ExBSO,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r96      r124    null:0  a0.0        0x2240E500           {ExBSO,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     sync.nop                             null                             {Compacted,$1.dst}
(W)     sync.nop                             null                             {Compacted,F@1}
        dpas.8x8 (8|M0)          r108:f        null:f            r52:hf            r84.0:hf         {$0}
(W)     sync.nop                             null                             {Compacted,$2.dst}
(W)     sync.nop                             null                             {Compacted,$3.dst}
        dpas.8x8 (8|M0)          r108:f        r108:f            r60:hf            r92.0:hf         {$0}
        mad (8|M0)               r36.0<1>:f    r36.0<1;0>:f      r117.0<1;0>:f     r108.0<1>:f      {Compacted,$0.dst}
        mad (8|M0)               r37.0<1>:f    r37.0<1;0>:f      r117.0<1;0>:f     r109.0<1>:f      {Compacted}
        mad (8|M0)               r38.0<1>:f    r38.0<1;0>:f      r117.0<1;0>:f     r110.0<1>:f      {Compacted}
        mad (8|M0)               r39.0<1>:f    r39.0<1;0>:f      r117.0<1;0>:f     r111.0<1>:f      {Compacted}
        mad (8|M0)               r40.0<1>:f    r40.0<1;0>:f      r117.0<1;0>:f     r112.0<1>:f      {Compacted}
        mad (8|M0)               r41.0<1>:f    r41.0<1;0>:f      r117.0<1;0>:f     r113.0<1>:f      {Compacted}
        mad (8|M0)               r42.0<1>:f    r42.0<1;0>:f      r117.0<1;0>:f     r114.0<1>:f      {Compacted}
        mad (8|M0)               r43.0<1>:f    r43.0<1;0>:f      r117.0<1;0>:f     r115.0<1>:f      {Compacted}
(W)     sync.nop                             null                             {Compacted,F@1}
        dpas.8x8 (8|M0)          r108:f        null:f            r68:hf            r84.0:hf         {$0}
        dpas.8x8 (8|M0)          r108:f        r108:f            r76:hf            r92.0:hf         {$0}
        mad (8|M0)               r44.0<1>:f    r44.0<1;0>:f      r119.0<1;0>:f     r108.0<1>:f      {Compacted,$0.dst}
        mad (8|M0)               r45.0<1>:f    r45.0<1;0>:f      r119.0<1;0>:f     r109.0<1>:f      {Compacted}
        mad (8|M0)               r46.0<1>:f    r46.0<1;0>:f      r119.0<1;0>:f     r110.0<1>:f      {Compacted}
        mad (8|M0)               r47.0<1>:f    r47.0<1;0>:f      r119.0<1;0>:f     r111.0<1>:f      {Compacted}
        mad (8|M0)               r48.0<1>:f    r48.0<1;0>:f      r119.0<1;0>:f     r112.0<1>:f      {Compacted}
        mad (8|M0)               r49.0<1>:f    r49.0<1;0>:f      r119.0<1;0>:f     r113.0<1>:f      {Compacted}
        mad (8|M0)               r50.0<1>:f    r50.0<1;0>:f      r119.0<1;0>:f     r114.0<1>:f      {Compacted}
        mad (8|M0)               r51.0<1>:f    r51.0<1;0>:f      r119.0<1;0>:f     r115.0<1>:f      {Compacted}
(W)     sync.nop                             null                             {Compacted,F@1}
        dpas.8x8 (8|M0)          r108:f        null:f            r100:hf           r84.0:hf         {$0}
        dpas.8x8 (8|M0)          r108:f        r108:f            r100:hf           r92.0:hf         {$0}
        mad (8|M0)               r36.0<1>:f    r36.0<1;0>:f      r118.0<1;0>:f     r108.0<1>:f      {Compacted,$0.dst}
        mad (8|M0)               r37.0<1>:f    r37.0<1;0>:f      r118.0<1;0>:f     r109.0<1>:f      {Compacted}
        mad (8|M0)               r38.0<1>:f    r38.0<1;0>:f      r118.0<1;0>:f     r110.0<1>:f      {Compacted}
        mad (8|M0)               r39.0<1>:f    r39.0<1;0>:f      r118.0<1;0>:f     r111.0<1>:f      {Compacted}
        mad (8|M0)               r40.0<1>:f    r40.0<1;0>:f      r118.0<1;0>:f     r112.0<1>:f      {Compacted}
        mad (8|M0)               r41.0<1>:f    r41.0<1;0>:f      r118.0<1;0>:f     r113.0<1>:f      {Compacted}
        mad (8|M0)               r42.0<1>:f    r42.0<1;0>:f      r118.0<1;0>:f     r114.0<1>:f      {Compacted}
        mad (8|M0)               r43.0<1>:f    r43.0<1;0>:f      r118.0<1;0>:f     r115.0<1>:f      {Compacted}
        mad (8|M0)               r44.0<1>:f    r44.0<1;0>:f      r120.0<1;0>:f     r108.0<1>:f      {Compacted}
        mad (8|M0)               r45.0<1>:f    r45.0<1;0>:f      r120.0<1;0>:f     r109.0<1>:f      {Compacted}
        mad (8|M0)               r46.0<1>:f    r46.0<1;0>:f      r120.0<1;0>:f     r110.0<1>:f      {Compacted}
        mad (8|M0)               r47.0<1>:f    r47.0<1;0>:f      r120.0<1;0>:f     r111.0<1>:f      {Compacted}
        mad (8|M0)               r48.0<1>:f    r48.0<1;0>:f      r120.0<1;0>:f     r112.0<1>:f      {Compacted}
        mad (8|M0)               r49.0<1>:f    r49.0<1;0>:f      r120.0<1;0>:f     r113.0<1>:f      {Compacted}
        mad (8|M0)               r50.0<1>:f    r50.0<1;0>:f      r120.0<1;0>:f     r114.0<1>:f      {Compacted}
        mad (8|M0)               r51.0<1>:f    r51.0<1;0>:f      r120.0<1;0>:f     r115.0<1>:f      {Compacted}
L7304:
(W)     add (1|M0)               r125.6<1>:d   r125.6<0;1,0>:d   1:w              
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r125.6<0;1,0>:ud  r125.5<0;1,0>:ud {I@1}
(W&f0.0) jmpi                                L1376                                
L7352:
        mov (8|M0)               r121.0<1>:w   0x76543210:v                              
        mov (8|M0)               r121.0<1>:d   r121.0<1;1,0>:w                  {I@1}
        shl (8|M0)               r121.0<1>:d   r121.0<1;1,0>:d   2:w               {Compacted,I@1}
        add (8|M0)               r121.0<1>:d   r121.0<1;1,0>:d   r126.2<0;1,0>:d  {Compacted,I@1}
        add (8|M0)               r121.0<1>:d   r121.0<1;1,0>:d   0:w               {Compacted,I@1}
(W)     sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r122     r121    null:0  a0.2        0x22100500           {ExBSO,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
(W)     add (1|M0)               r2.0<1>:d     r125.3<0;1,0>:d   -r125.1<0;1,0>:d
(W)     add (1|M0)               r2.0<1>:d     r2.0<0;1,0>:d     0:w               {Compacted,I@1}
(W)     sel (1|M0)    (lt)f0.0   r2.1<1>:ud    r2.0<0;1,0>:ud    8:w               {I@1}
(W)     shl (1|M0)               r2.2<1>:d     r125.2<0;1,0>:d   2:w              
(W)     add (1|M0)               r2.3<1>:d     r2.2<0;1,0>:d     32:w               {I@1}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.1<0;1,0>:ud    0:w               {I@3}
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
(W&~f1.0) jmpi                               L7680                                
L7568:
(W)     mul (1|M0)               r127.0<1>:d   r122.0<0;1,0>:d   r126.6<0;1,0>:uw
(W)     mul (1|M0)               r127.1<1>:d   r122.0<0;1,0>:d   r126.7<0;1,0>:uw
(W)     shl (1|M0)               r127.1<1>:d   r127.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r123.0<0;1,0>:d   r2.2<0;1,0>:d    {Compacted,I@1}
(W)     sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r123    r4:1    a0.3        0x2200B704           {ExBSO,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.3]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
L7680:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.1<0;1,0>:ud    1:w              
(W&~f1.0) jmpi                               L7824                                
L7712:
(W)     mul (1|M0)               r127.0<1>:d   r122.1<0;1,0>:d   r126.6<0;1,0>:uw
(W)     mul (1|M0)               r127.1<1>:d   r122.1<0;1,0>:d   r126.7<0;1,0>:uw
(W)     shl (1|M0)               r127.1<1>:d   r127.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r123.0<0;1,0>:d   r2.2<0;1,0>:d    {Compacted,I@1}
(W)     sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r123    r5:1    a0.3        0x2200B704           {ExBSO,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.3]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
L7824:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.1<0;1,0>:ud    2:w              
(W&~f1.0) jmpi                               L7968                                
L7856:
(W)     mul (1|M0)               r127.0<1>:d   r122.2<0;1,0>:d   r126.6<0;1,0>:uw
(W)     mul (1|M0)               r127.1<1>:d   r122.2<0;1,0>:d   r126.7<0;1,0>:uw
(W)     shl (1|M0)               r127.1<1>:d   r127.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r123.0<0;1,0>:d   r2.2<0;1,0>:d    {Compacted,I@1}
(W)     sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r123    r6:1    a0.3        0x2200B704           {ExBSO,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.3]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
L7968:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.1<0;1,0>:ud    3:w              
(W&~f1.0) jmpi                               L8112                                
L8000:
(W)     mul (1|M0)               r127.0<1>:d   r122.3<0;1,0>:d   r126.6<0;1,0>:uw
(W)     mul (1|M0)               r127.1<1>:d   r122.3<0;1,0>:d   r126.7<0;1,0>:uw
(W)     shl (1|M0)               r127.1<1>:d   r127.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r123.0<0;1,0>:d   r2.2<0;1,0>:d    {Compacted,I@1}
(W)     sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r123    r7:1    a0.3        0x2200B704           {ExBSO,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.3]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
L8112:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.1<0;1,0>:ud    4:w              
(W&~f1.0) jmpi                               L8256                                
L8144:
(W)     mul (1|M0)               r127.0<1>:d   r122.4<0;1,0>:d   r126.6<0;1,0>:uw
(W)     mul (1|M0)               r127.1<1>:d   r122.4<0;1,0>:d   r126.7<0;1,0>:uw
(W)     shl (1|M0)               r127.1<1>:d   r127.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r123.0<0;1,0>:d   r2.2<0;1,0>:d    {Compacted,I@1}
(W)     sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r123    r8:1    a0.3        0x2200B704           {ExBSO,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.3]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
L8256:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.1<0;1,0>:ud    5:w              
(W&~f1.0) jmpi                               L8400                                
L8288:
(W)     mul (1|M0)               r127.0<1>:d   r122.5<0;1,0>:d   r126.6<0;1,0>:uw
(W)     mul (1|M0)               r127.1<1>:d   r122.5<0;1,0>:d   r126.7<0;1,0>:uw
(W)     shl (1|M0)               r127.1<1>:d   r127.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r123.0<0;1,0>:d   r2.2<0;1,0>:d    {Compacted,I@1}
(W)     sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r123    r9:1    a0.3        0x2200B704           {ExBSO,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.3]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
L8400:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.1<0;1,0>:ud    6:w              
(W&~f1.0) jmpi                               L8544                                
L8432:
(W)     mul (1|M0)               r127.0<1>:d   r122.6<0;1,0>:d   r126.6<0;1,0>:uw
(W)     mul (1|M0)               r127.1<1>:d   r122.6<0;1,0>:d   r126.7<0;1,0>:uw
(W)     shl (1|M0)               r127.1<1>:d   r127.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r123.0<0;1,0>:d   r2.2<0;1,0>:d    {Compacted,I@1}
(W)     sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r123    r10:1   a0.3        0x2200B704           {ExBSO,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.3]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
L8544:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.1<0;1,0>:ud    7:w              
(W&~f1.0) jmpi                               L8688                                
L8576:
(W)     mul (1|M0)               r127.0<1>:d   r122.7<0;1,0>:d   r126.6<0;1,0>:uw
(W)     mul (1|M0)               r127.1<1>:d   r122.7<0;1,0>:d   r126.7<0;1,0>:uw
(W)     shl (1|M0)               r127.1<1>:d   r127.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r123.0<0;1,0>:d   r2.2<0;1,0>:d    {Compacted,I@1}
(W)     sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r123    r11:1   a0.3        0x2200B704           {ExBSO,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.3]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
L8688:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.1<0;1,0>:ud    0:w              
(W&~f1.0) jmpi                               L8832                                
L8720:
(W)     mul (1|M0)               r127.0<1>:d   r122.0<0;1,0>:d   r126.6<0;1,0>:uw
(W)     mul (1|M0)               r127.1<1>:d   r122.0<0;1,0>:d   r126.7<0;1,0>:uw
(W)     shl (1|M0)               r127.1<1>:d   r127.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r123.0<0;1,0>:d   r2.3<0;1,0>:d    {Compacted,I@1}
(W)     sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r123    r12:1   a0.3        0x2200B704           {ExBSO,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.3]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
L8832:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.1<0;1,0>:ud    1:w              
(W&~f1.0) jmpi                               L8976                                
L8864:
(W)     mul (1|M0)               r127.0<1>:d   r122.1<0;1,0>:d   r126.6<0;1,0>:uw
(W)     mul (1|M0)               r127.1<1>:d   r122.1<0;1,0>:d   r126.7<0;1,0>:uw
(W)     shl (1|M0)               r127.1<1>:d   r127.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r123.0<0;1,0>:d   r2.3<0;1,0>:d    {Compacted,I@1}
(W)     sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r123    r13:1   a0.3        0x2200B704           {ExBSO,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.3]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
L8976:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.1<0;1,0>:ud    2:w              
(W&~f1.0) jmpi                               L9120                                
L9008:
(W)     mul (1|M0)               r127.0<1>:d   r122.2<0;1,0>:d   r126.6<0;1,0>:uw
(W)     mul (1|M0)               r127.1<1>:d   r122.2<0;1,0>:d   r126.7<0;1,0>:uw
(W)     shl (1|M0)               r127.1<1>:d   r127.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r123.0<0;1,0>:d   r2.3<0;1,0>:d    {Compacted,I@1}
(W)     sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r123    r14:1   a0.3        0x2200B704           {ExBSO,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.3]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
L9120:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.1<0;1,0>:ud    3:w              
(W&~f1.0) jmpi                               L9264                                
L9152:
(W)     mul (1|M0)               r127.0<1>:d   r122.3<0;1,0>:d   r126.6<0;1,0>:uw
(W)     mul (1|M0)               r127.1<1>:d   r122.3<0;1,0>:d   r126.7<0;1,0>:uw
(W)     shl (1|M0)               r127.1<1>:d   r127.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r123.0<0;1,0>:d   r2.3<0;1,0>:d    {Compacted,I@1}
(W)     sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r123    r15:1   a0.3        0x2200B704           {ExBSO,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.3]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
L9264:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.1<0;1,0>:ud    4:w              
(W&~f1.0) jmpi                               L9408                                
L9296:
(W)     mul (1|M0)               r127.0<1>:d   r122.4<0;1,0>:d   r126.6<0;1,0>:uw
(W)     mul (1|M0)               r127.1<1>:d   r122.4<0;1,0>:d   r126.7<0;1,0>:uw
(W)     shl (1|M0)               r127.1<1>:d   r127.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r123.0<0;1,0>:d   r2.3<0;1,0>:d    {Compacted,I@1}
(W)     sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r123    r16:1   a0.3        0x2200B704           {ExBSO,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.3]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
L9408:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.1<0;1,0>:ud    5:w              
(W&~f1.0) jmpi                               L9552                                
L9440:
(W)     mul (1|M0)               r127.0<1>:d   r122.5<0;1,0>:d   r126.6<0;1,0>:uw
(W)     mul (1|M0)               r127.1<1>:d   r122.5<0;1,0>:d   r126.7<0;1,0>:uw
(W)     shl (1|M0)               r127.1<1>:d   r127.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r123.0<0;1,0>:d   r2.3<0;1,0>:d    {Compacted,I@1}
(W)     sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r123    r17:1   a0.3        0x2200B704           {ExBSO,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.3]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
L9552:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.1<0;1,0>:ud    6:w              
(W&~f1.0) jmpi                               L9696                                
L9584:
(W)     mul (1|M0)               r127.0<1>:d   r122.6<0;1,0>:d   r126.6<0;1,0>:uw
(W)     mul (1|M0)               r127.1<1>:d   r122.6<0;1,0>:d   r126.7<0;1,0>:uw
(W)     shl (1|M0)               r127.1<1>:d   r127.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r123.0<0;1,0>:d   r2.3<0;1,0>:d    {Compacted,I@1}
(W)     sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r123    r18:1   a0.3        0x2200B704           {ExBSO,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.3]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
L9696:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.1<0;1,0>:ud    7:w              
(W&~f1.0) jmpi                               L9840                                
L9728:
(W)     mul (1|M0)               r127.0<1>:d   r122.7<0;1,0>:d   r126.6<0;1,0>:uw
(W)     mul (1|M0)               r127.1<1>:d   r122.7<0;1,0>:d   r126.7<0;1,0>:uw
(W)     shl (1|M0)               r127.1<1>:d   r127.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r123.0<0;1,0>:d   r2.3<0;1,0>:d    {Compacted,I@1}
(W)     sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r123    r19:1   a0.3        0x2200B704           {ExBSO,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.3]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
L9840:
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r125.4<0;1,0>:ud  1:w              
(W&~f0.1) jmpi                               L14800                                
L9872:
        mov (8|M0)               r121.0<1>:w   0x76543210:v                              
        mov (8|M0)               r121.0<1>:d   r121.0<1;1,0>:w                  {I@1}
        shl (8|M0)               r121.0<1>:d   r121.0<1;1,0>:d   2:w               {Compacted,I@1}
        add (8|M0)               r121.0<1>:d   r121.0<1;1,0>:d   r126.2<0;1,0>:d  {Compacted,I@1}
        add (8|M0)               r121.0<1>:d   r121.0<1;1,0>:d   32:w               {Compacted,I@1}
(W)     sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r122     r121    null:0  a0.2        0x22100500           {ExBSO,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
(W)     add (1|M0)               r2.0<1>:d     r125.3<0;1,0>:d   -r125.1<0;1,0>:d
(W)     add (1|M0)               r2.0<1>:d     r2.0<0;1,0>:d     -8:w               {Compacted,I@1}
(W)     sel (1|M0)    (lt)f0.0   r2.1<1>:ud    r2.0<0;1,0>:ud    8:w               {I@1}
(W)     shl (1|M0)               r2.2<1>:d     r125.2<0;1,0>:d   2:w              
(W)     add (1|M0)               r2.3<1>:d     r2.2<0;1,0>:d     32:w               {I@1}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.1<0;1,0>:ud    0:w               {I@3}
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
(W&~f1.0) jmpi                               L10200                                
L10088:
(W)     mul (1|M0)               r127.0<1>:d   r122.0<0;1,0>:d   r126.6<0;1,0>:uw
(W)     mul (1|M0)               r127.1<1>:d   r122.0<0;1,0>:d   r126.7<0;1,0>:uw
(W)     shl (1|M0)               r127.1<1>:d   r127.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r123.0<0;1,0>:d   r2.2<0;1,0>:d    {Compacted,I@1}
(W)     sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r123    r20:1   a0.3        0x2200B704           {ExBSO,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.3]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
L10200:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.1<0;1,0>:ud    1:w              
(W&~f1.0) jmpi                               L10344                                
L10232:
(W)     mul (1|M0)               r127.0<1>:d   r122.1<0;1,0>:d   r126.6<0;1,0>:uw
(W)     mul (1|M0)               r127.1<1>:d   r122.1<0;1,0>:d   r126.7<0;1,0>:uw
(W)     shl (1|M0)               r127.1<1>:d   r127.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r123.0<0;1,0>:d   r2.2<0;1,0>:d    {Compacted,I@1}
(W)     sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r123    r21:1   a0.3        0x2200B704           {ExBSO,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.3]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
L10344:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.1<0;1,0>:ud    2:w              
(W&~f1.0) jmpi                               L10488                                
L10376:
(W)     mul (1|M0)               r127.0<1>:d   r122.2<0;1,0>:d   r126.6<0;1,0>:uw
(W)     mul (1|M0)               r127.1<1>:d   r122.2<0;1,0>:d   r126.7<0;1,0>:uw
(W)     shl (1|M0)               r127.1<1>:d   r127.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r123.0<0;1,0>:d   r2.2<0;1,0>:d    {Compacted,I@1}
(W)     sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r123    r22:1   a0.3        0x2200B704           {ExBSO,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.3]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
L10488:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.1<0;1,0>:ud    3:w              
(W&~f1.0) jmpi                               L10632                                
L10520:
(W)     mul (1|M0)               r127.0<1>:d   r122.3<0;1,0>:d   r126.6<0;1,0>:uw
(W)     mul (1|M0)               r127.1<1>:d   r122.3<0;1,0>:d   r126.7<0;1,0>:uw
(W)     shl (1|M0)               r127.1<1>:d   r127.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r123.0<0;1,0>:d   r2.2<0;1,0>:d    {Compacted,I@1}
(W)     sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r123    r23:1   a0.3        0x2200B704           {ExBSO,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.3]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
L10632:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.1<0;1,0>:ud    4:w              
(W&~f1.0) jmpi                               L10776                                
L10664:
(W)     mul (1|M0)               r127.0<1>:d   r122.4<0;1,0>:d   r126.6<0;1,0>:uw
(W)     mul (1|M0)               r127.1<1>:d   r122.4<0;1,0>:d   r126.7<0;1,0>:uw
(W)     shl (1|M0)               r127.1<1>:d   r127.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r123.0<0;1,0>:d   r2.2<0;1,0>:d    {Compacted,I@1}
(W)     sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r123    r24:1   a0.3        0x2200B704           {ExBSO,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.3]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
L10776:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.1<0;1,0>:ud    5:w              
(W&~f1.0) jmpi                               L10920                                
L10808:
(W)     mul (1|M0)               r127.0<1>:d   r122.5<0;1,0>:d   r126.6<0;1,0>:uw
(W)     mul (1|M0)               r127.1<1>:d   r122.5<0;1,0>:d   r126.7<0;1,0>:uw
(W)     shl (1|M0)               r127.1<1>:d   r127.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r123.0<0;1,0>:d   r2.2<0;1,0>:d    {Compacted,I@1}
(W)     sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r123    r25:1   a0.3        0x2200B704           {ExBSO,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.3]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
L10920:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.1<0;1,0>:ud    6:w              
(W&~f1.0) jmpi                               L11064                                
L10952:
(W)     mul (1|M0)               r127.0<1>:d   r122.6<0;1,0>:d   r126.6<0;1,0>:uw
(W)     mul (1|M0)               r127.1<1>:d   r122.6<0;1,0>:d   r126.7<0;1,0>:uw
(W)     shl (1|M0)               r127.1<1>:d   r127.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r123.0<0;1,0>:d   r2.2<0;1,0>:d    {Compacted,I@1}
(W)     sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r123    r26:1   a0.3        0x2200B704           {ExBSO,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.3]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
L11064:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.1<0;1,0>:ud    7:w              
(W&~f1.0) jmpi                               L11208                                
L11096:
(W)     mul (1|M0)               r127.0<1>:d   r122.7<0;1,0>:d   r126.6<0;1,0>:uw
(W)     mul (1|M0)               r127.1<1>:d   r122.7<0;1,0>:d   r126.7<0;1,0>:uw
(W)     shl (1|M0)               r127.1<1>:d   r127.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r123.0<0;1,0>:d   r2.2<0;1,0>:d    {Compacted,I@1}
(W)     sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r123    r27:1   a0.3        0x2200B704           {ExBSO,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.3]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
L11208:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.1<0;1,0>:ud    0:w              
(W&~f1.0) jmpi                               L11352                                
L11240:
(W)     mul (1|M0)               r127.0<1>:d   r122.0<0;1,0>:d   r126.6<0;1,0>:uw
(W)     mul (1|M0)               r127.1<1>:d   r122.0<0;1,0>:d   r126.7<0;1,0>:uw
(W)     shl (1|M0)               r127.1<1>:d   r127.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r123.0<0;1,0>:d   r2.3<0;1,0>:d    {Compacted,I@1}
(W)     sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r123    r28:1   a0.3        0x2200B704           {ExBSO,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.3]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
L11352:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.1<0;1,0>:ud    1:w              
(W&~f1.0) jmpi                               L11496                                
L11384:
(W)     mul (1|M0)               r127.0<1>:d   r122.1<0;1,0>:d   r126.6<0;1,0>:uw
(W)     mul (1|M0)               r127.1<1>:d   r122.1<0;1,0>:d   r126.7<0;1,0>:uw
(W)     shl (1|M0)               r127.1<1>:d   r127.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r123.0<0;1,0>:d   r2.3<0;1,0>:d    {Compacted,I@1}
(W)     sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r123    r29:1   a0.3        0x2200B704           {ExBSO,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.3]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
L11496:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.1<0;1,0>:ud    2:w              
(W&~f1.0) jmpi                               L11640                                
L11528:
(W)     mul (1|M0)               r127.0<1>:d   r122.2<0;1,0>:d   r126.6<0;1,0>:uw
(W)     mul (1|M0)               r127.1<1>:d   r122.2<0;1,0>:d   r126.7<0;1,0>:uw
(W)     shl (1|M0)               r127.1<1>:d   r127.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r123.0<0;1,0>:d   r2.3<0;1,0>:d    {Compacted,I@1}
(W)     sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r123    r30:1   a0.3        0x2200B704           {ExBSO,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.3]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
L11640:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.1<0;1,0>:ud    3:w              
(W&~f1.0) jmpi                               L11784                                
L11672:
(W)     mul (1|M0)               r127.0<1>:d   r122.3<0;1,0>:d   r126.6<0;1,0>:uw
(W)     mul (1|M0)               r127.1<1>:d   r122.3<0;1,0>:d   r126.7<0;1,0>:uw
(W)     shl (1|M0)               r127.1<1>:d   r127.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r123.0<0;1,0>:d   r2.3<0;1,0>:d    {Compacted,I@1}
(W)     sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r123    r31:1   a0.3        0x2200B704           {ExBSO,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.3]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
L11784:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.1<0;1,0>:ud    4:w              
(W&~f1.0) jmpi                               L11928                                
L11816:
(W)     mul (1|M0)               r127.0<1>:d   r122.4<0;1,0>:d   r126.6<0;1,0>:uw
(W)     mul (1|M0)               r127.1<1>:d   r122.4<0;1,0>:d   r126.7<0;1,0>:uw
(W)     shl (1|M0)               r127.1<1>:d   r127.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r123.0<0;1,0>:d   r2.3<0;1,0>:d    {Compacted,I@1}
(W)     sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r123    r32:1   a0.3        0x2200B704           {ExBSO,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.3]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
L11928:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.1<0;1,0>:ud    5:w              
(W&~f1.0) jmpi                               L12072                                
L11960:
(W)     mul (1|M0)               r127.0<1>:d   r122.5<0;1,0>:d   r126.6<0;1,0>:uw
(W)     mul (1|M0)               r127.1<1>:d   r122.5<0;1,0>:d   r126.7<0;1,0>:uw
(W)     shl (1|M0)               r127.1<1>:d   r127.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r123.0<0;1,0>:d   r2.3<0;1,0>:d    {Compacted,I@1}
(W)     sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r123    r33:1   a0.3        0x2200B704           {ExBSO,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.3]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
L12072:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.1<0;1,0>:ud    6:w              
(W&~f1.0) jmpi                               L12216                                
L12104:
(W)     mul (1|M0)               r127.0<1>:d   r122.6<0;1,0>:d   r126.6<0;1,0>:uw
(W)     mul (1|M0)               r127.1<1>:d   r122.6<0;1,0>:d   r126.7<0;1,0>:uw
(W)     shl (1|M0)               r127.1<1>:d   r127.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r123.0<0;1,0>:d   r2.3<0;1,0>:d    {Compacted,I@1}
(W)     sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r123    r34:1   a0.3        0x2200B704           {ExBSO,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.3]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
L12216:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.1<0;1,0>:ud    7:w              
(W&~f1.0) jmpi                               L12360                                
L12248:
(W)     mul (1|M0)               r127.0<1>:d   r122.7<0;1,0>:d   r126.6<0;1,0>:uw
(W)     mul (1|M0)               r127.1<1>:d   r122.7<0;1,0>:d   r126.7<0;1,0>:uw
(W)     shl (1|M0)               r127.1<1>:d   r127.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r123.0<0;1,0>:d   r2.3<0;1,0>:d    {Compacted,I@1}
(W)     sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r123    r35:1   a0.3        0x2200B704           {ExBSO,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.3]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
L12360:
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r125.4<0;1,0>:ud  2:w              
(W&~f0.1) jmpi                               L14800                                
L12392:
        mov (8|M0)               r121.0<1>:w   0x76543210:v                              
        mov (8|M0)               r121.0<1>:d   r121.0<1;1,0>:w                  {I@1}
        shl (8|M0)               r121.0<1>:d   r121.0<1;1,0>:d   2:w               {Compacted,I@1}
        add (8|M0)               r121.0<1>:d   r121.0<1;1,0>:d   r126.2<0;1,0>:d  {Compacted,I@1}
        add (8|M0)               r121.0<1>:d   r121.0<1;1,0>:d   64:w               {Compacted,I@1}
(W)     sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r122     r121    null:0  a0.2        0x22100500           {ExBSO,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
(W)     add (1|M0)               r2.0<1>:d     r125.3<0;1,0>:d   -r125.1<0;1,0>:d
(W)     add (1|M0)               r2.0<1>:d     r2.0<0;1,0>:d     -16:w               {Compacted,I@1}
(W)     sel (1|M0)    (lt)f0.0   r2.1<1>:ud    r2.0<0;1,0>:ud    8:w               {I@1}
(W)     shl (1|M0)               r2.2<1>:d     r125.2<0;1,0>:d   2:w              
(W)     add (1|M0)               r2.3<1>:d     r2.2<0;1,0>:d     32:w               {I@1}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.1<0;1,0>:ud    0:w               {I@3}
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
(W&~f1.0) jmpi                               L12720                                
L12608:
(W)     mul (1|M0)               r127.0<1>:d   r122.0<0;1,0>:d   r126.6<0;1,0>:uw
(W)     mul (1|M0)               r127.1<1>:d   r122.0<0;1,0>:d   r126.7<0;1,0>:uw
(W)     shl (1|M0)               r127.1<1>:d   r127.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r123.0<0;1,0>:d   r2.2<0;1,0>:d    {Compacted,I@1}
(W)     sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r123    r36:1   a0.3        0x2200B704           {ExBSO,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.3]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
L12720:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.1<0;1,0>:ud    1:w              
(W&~f1.0) jmpi                               L12864                                
L12752:
(W)     mul (1|M0)               r127.0<1>:d   r122.1<0;1,0>:d   r126.6<0;1,0>:uw
(W)     mul (1|M0)               r127.1<1>:d   r122.1<0;1,0>:d   r126.7<0;1,0>:uw
(W)     shl (1|M0)               r127.1<1>:d   r127.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r123.0<0;1,0>:d   r2.2<0;1,0>:d    {Compacted,I@1}
(W)     sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r123    r37:1   a0.3        0x2200B704           {ExBSO,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.3]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
L12864:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.1<0;1,0>:ud    2:w              
(W&~f1.0) jmpi                               L13008                                
L12896:
(W)     mul (1|M0)               r127.0<1>:d   r122.2<0;1,0>:d   r126.6<0;1,0>:uw
(W)     mul (1|M0)               r127.1<1>:d   r122.2<0;1,0>:d   r126.7<0;1,0>:uw
(W)     shl (1|M0)               r127.1<1>:d   r127.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r123.0<0;1,0>:d   r2.2<0;1,0>:d    {Compacted,I@1}
(W)     sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r123    r38:1   a0.3        0x2200B704           {ExBSO,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.3]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
L13008:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.1<0;1,0>:ud    3:w              
(W&~f1.0) jmpi                               L13152                                
L13040:
(W)     mul (1|M0)               r127.0<1>:d   r122.3<0;1,0>:d   r126.6<0;1,0>:uw
(W)     mul (1|M0)               r127.1<1>:d   r122.3<0;1,0>:d   r126.7<0;1,0>:uw
(W)     shl (1|M0)               r127.1<1>:d   r127.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r123.0<0;1,0>:d   r2.2<0;1,0>:d    {Compacted,I@1}
(W)     sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r123    r39:1   a0.3        0x2200B704           {ExBSO,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.3]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
L13152:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.1<0;1,0>:ud    4:w              
(W&~f1.0) jmpi                               L13296                                
L13184:
(W)     mul (1|M0)               r127.0<1>:d   r122.4<0;1,0>:d   r126.6<0;1,0>:uw
(W)     mul (1|M0)               r127.1<1>:d   r122.4<0;1,0>:d   r126.7<0;1,0>:uw
(W)     shl (1|M0)               r127.1<1>:d   r127.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r123.0<0;1,0>:d   r2.2<0;1,0>:d    {Compacted,I@1}
(W)     sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r123    r40:1   a0.3        0x2200B704           {ExBSO,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.3]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
L13296:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.1<0;1,0>:ud    5:w              
(W&~f1.0) jmpi                               L13440                                
L13328:
(W)     mul (1|M0)               r127.0<1>:d   r122.5<0;1,0>:d   r126.6<0;1,0>:uw
(W)     mul (1|M0)               r127.1<1>:d   r122.5<0;1,0>:d   r126.7<0;1,0>:uw
(W)     shl (1|M0)               r127.1<1>:d   r127.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r123.0<0;1,0>:d   r2.2<0;1,0>:d    {Compacted,I@1}
(W)     sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r123    r41:1   a0.3        0x2200B704           {ExBSO,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.3]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
L13440:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.1<0;1,0>:ud    6:w              
(W&~f1.0) jmpi                               L13576                                
L13472:
(W)     mul (1|M0)               r127.0<1>:d   r122.6<0;1,0>:d   r126.6<0;1,0>:uw
(W)     mul (1|M0)               r127.1<1>:d   r122.6<0;1,0>:d   r126.7<0;1,0>:uw
(W)     shl (1|M0)               r127.1<1>:d   r127.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r123.0<0;1,0>:d   r2.2<0;1,0>:d    {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r123    r42:1   a0.3        0x2200B704           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.3]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
L13576:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.1<0;1,0>:ud    7:w              
(W&~f1.0) jmpi                               L13712                                
L13608:
(W)     mul (1|M0)               r127.0<1>:d   r122.7<0;1,0>:d   r126.6<0;1,0>:uw
(W)     mul (1|M0)               r127.1<1>:d   r122.7<0;1,0>:d   r126.7<0;1,0>:uw
(W)     shl (1|M0)               r127.1<1>:d   r127.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r123.0<0;1,0>:d   r2.2<0;1,0>:d    {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r123    r43:1   a0.3        0x2200B704           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.3]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
L13712:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.1<0;1,0>:ud    0:w              
(W&~f1.0) jmpi                               L13848                                
L13744:
(W)     mul (1|M0)               r127.0<1>:d   r122.0<0;1,0>:d   r126.6<0;1,0>:uw
(W)     mul (1|M0)               r127.1<1>:d   r122.0<0;1,0>:d   r126.7<0;1,0>:uw
(W)     shl (1|M0)               r127.1<1>:d   r127.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r123.0<0;1,0>:d   r2.3<0;1,0>:d    {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r123    r44:1   a0.3        0x2200B704           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.3]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
L13848:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.1<0;1,0>:ud    1:w              
(W&~f1.0) jmpi                               L13984                                
L13880:
(W)     mul (1|M0)               r127.0<1>:d   r122.1<0;1,0>:d   r126.6<0;1,0>:uw
(W)     mul (1|M0)               r127.1<1>:d   r122.1<0;1,0>:d   r126.7<0;1,0>:uw
(W)     shl (1|M0)               r127.1<1>:d   r127.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r123.0<0;1,0>:d   r2.3<0;1,0>:d    {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r123    r45:1   a0.3        0x2200B704           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.3]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
L13984:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.1<0;1,0>:ud    2:w              
(W&~f1.0) jmpi                               L14120                                
L14016:
(W)     mul (1|M0)               r127.0<1>:d   r122.2<0;1,0>:d   r126.6<0;1,0>:uw
(W)     mul (1|M0)               r127.1<1>:d   r122.2<0;1,0>:d   r126.7<0;1,0>:uw
(W)     shl (1|M0)               r127.1<1>:d   r127.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r123.0<0;1,0>:d   r2.3<0;1,0>:d    {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r123    r46:1   a0.3        0x2200B704           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.3]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
L14120:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.1<0;1,0>:ud    3:w              
(W&~f1.0) jmpi                               L14256                                
L14152:
(W)     mul (1|M0)               r127.0<1>:d   r122.3<0;1,0>:d   r126.6<0;1,0>:uw
(W)     mul (1|M0)               r127.1<1>:d   r122.3<0;1,0>:d   r126.7<0;1,0>:uw
(W)     shl (1|M0)               r127.1<1>:d   r127.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r123.0<0;1,0>:d   r2.3<0;1,0>:d    {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r123    r47:1   a0.3        0x2200B704           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.3]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
L14256:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.1<0;1,0>:ud    4:w              
(W&~f1.0) jmpi                               L14392                                
L14288:
(W)     mul (1|M0)               r127.0<1>:d   r122.4<0;1,0>:d   r126.6<0;1,0>:uw
(W)     mul (1|M0)               r127.1<1>:d   r122.4<0;1,0>:d   r126.7<0;1,0>:uw
(W)     shl (1|M0)               r127.1<1>:d   r127.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r123.0<0;1,0>:d   r2.3<0;1,0>:d    {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r123    r48:1   a0.3        0x2200B704           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.3]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
L14392:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.1<0;1,0>:ud    5:w              
(W&~f1.0) jmpi                               L14528                                
L14424:
(W)     mul (1|M0)               r127.0<1>:d   r122.5<0;1,0>:d   r126.6<0;1,0>:uw
(W)     mul (1|M0)               r127.1<1>:d   r122.5<0;1,0>:d   r126.7<0;1,0>:uw
(W)     shl (1|M0)               r127.1<1>:d   r127.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r123.0<0;1,0>:d   r2.3<0;1,0>:d    {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r123    r49:1   a0.3        0x2200B704           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.3]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
L14528:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.1<0;1,0>:ud    6:w              
(W&~f1.0) jmpi                               L14664                                
L14560:
(W)     mul (1|M0)               r127.0<1>:d   r122.6<0;1,0>:d   r126.6<0;1,0>:uw
(W)     mul (1|M0)               r127.1<1>:d   r122.6<0;1,0>:d   r126.7<0;1,0>:uw
(W)     shl (1|M0)               r127.1<1>:d   r127.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r123.0<0;1,0>:d   r2.3<0;1,0>:d    {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r123    r50:1   a0.3        0x2200B704           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.3]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
L14664:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.1<0;1,0>:ud    7:w              
(W&~f1.0) jmpi                               L14800                                
L14696:
(W)     mul (1|M0)               r127.0<1>:d   r122.7<0;1,0>:d   r126.6<0;1,0>:uw
(W)     mul (1|M0)               r127.1<1>:d   r122.7<0;1,0>:d   r126.7<0;1,0>:uw
(W)     shl (1|M0)               r127.1<1>:d   r127.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r123.0<1>:d   r123.0<0;1,0>:d   r2.3<0;1,0>:d    {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r123    r51:1   a0.3        0x2200B704           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.3]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
L14800:
(W)     mov (8|M0)               r127.0<1>:f   r1.0<1;1,0>:f                    {Compacted}
(W)     sync.nop                             null                             {Compacted,F@1}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,$0} // wr:1+0, rd:0; end of thread
L14832:
