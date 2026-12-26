L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r3.0<1>:ud    r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
// Two threads a group: thread t takes key tile 2 * group_y + t, the last tile again when their number is odd (the same
// values are then stored twice). Both share the eight query rows: thread 0 loads rows 0-3, thread 1 rows 4-7 (dpasw).
(W)     and (1|M0)               r60.0<1>:d    r3.8<0;1,0>:ub    1:uw                {A@1}
(W)     mad (1|M0)               r60.1<1>:d    r60.0<0;0>:d      r3.6<0;0>:d       2:w                  {I@1}
(W)     add (1|M0)               r60.2<1>:d    r1.6<0;1,0>:d     -1:w
(W)     sel (1|M0)    (lt)f0.0   r60.1<1>:ud   r60.1<0;1,0>:ud   r60.2<0;1,0>:ud     {I@1}
        sync.nop                             null                             {Compacted,A@1}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r1.7<0;1,0>:d     0:w               {A@1}
(~f0.1) goto (8|M0)                          L240                  L240
L128:
        mov (8|M0)               r4.0<1>:ud    0x0:ud                             
        mov (8|M0)               r5.0<1>:ud    0x0:ud                             
        mov (8|M0)               r6.0<1>:ud    0x0:ud                             
        mov (8|M0)               r7.0<1>:ud    0x0:ud                             
        mov (8|M0)               r8.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r9.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r10.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r11.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L240                  L728                
L240:
        join (8|M0)                          L728                                
L256:
(W)     mul (1|M0)               acc0.0<1>:d   r3.1<0;1,0>:d     r1.14<0;1,0>:uw  {I@7}
(W)     mach (1|M0)              r12.0<1>:d    r3.1<0;1,0>:d     r1.7<0;1,0>:d   
(W)     mul (1|M0)               acc0.0<1>:d   r60.1<0;1,0>:d    r1.14<0;1,0>:uw
(W)     mov (1|M0)               r2.7<1>:d     0:w                               {$0.dst}
        mov (8|M0)               r4.0<1>:ud    0x0:ud                             
        mov (8|M0)               r5.0<1>:f     0.0:f                               {Compacted,I@7}
        mov (8|M0)               r6.0<1>:f     0.0:f                               {Compacted,I@7}
        mov (8|M0)               r7.0<1>:f     0.0:f                               {Compacted,I@7}
        mov (8|M0)               r8.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r9.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r10.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r11.0<1>:f    0.0:f                               {Compacted}
(W)     mach (1|M0)              r13.0<1>:d    r60.1<0;1,0>:d    r1.7<0;1,0>:d
// The odd thread's four rows of the query tile start 128 bytes in.
(W)     mad (1|M0)               r60.3<1>:d    r2.1<0;0>:d       r60.0<0;0>:d      128:w
L408:
(W)     add (1|M0)               r12.1<1>:d    r12.0<0;1,0>:d    r2.7<0;1,0>:d    {I@3}
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r12.2<1>:d    r12.1<0;1,0>:d    8:w               {I@2}
(W)     add (1|M0)               r12.3<1>:d    r13.0<0;1,0>:d    r2.7<0;1,0>:d   
(W)     add (1|M0)               r22.0<1>:d    r60.3<0;1,0>:d    r12.2<0;1,0>:d   {I@2}
(W)     shl (1|M0)               r12.4<1>:d    r12.3<0;1,0>:d    8:w               {I@2}
        sync.nop                             null                             {Compacted,$1.src}
(W)     send.ugm (1|M0)          r14      r22     null:0  a0.0        0x2240E500           {ExBSO,A@1,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r32.0<1>:d    r2.2<0;1,0>:d     r12.4<0;1,0>:d  
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r33.0<1>:ud   r32.0<0;1,0>:ud   0x80:uw              {I@2}
(W)     add (1|M0)               r2.7<1>:d     r2.7<0;1,0>:d     1:w              
(W)     send.ugm (1|M0)          r24      r32     null:0  a0.0        0x2240E500           {ExBSO,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r28      r33     null:0  a0.0        0x2240E500           {ExBSO,A@2,$5} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r2.7<0;1,0>:ud    r1.7<0;1,0>:ud   {I@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($2,$4,$5)
        dpasw.8x8 (8|M0)         r4:f          r4:f              r24:hf            r14.0:hf         {$1}
(f0.0)  goto.b (8|M0)                        L728                  L408                
L728:
        join (8|M0)                          L744                                
L744:
(W)     shl (1|M0)               r12.5<1>:d    r3.1<0;1,0>:d     3:w              
(W)     shl (1|M0)               r12.6<1>:d    r1.6<0;1,0>:d     3:w              
(W)     add (1|M0)               r13.3<1>:d    r12.5<0;1,0>:d    1:w               {I@2}
(W)     add (1|M0)               r13.5<1>:d    r12.5<0;1,0>:d    2:w              
(W)     mul (1|M0)               acc0.0<1>:d   r12.6<0;1,0>:d    r12.10<0;1,0>:uw {I@3}
(W)     add (1|M0)               r13.7<1>:d    r12.5<0;1,0>:d    3:w              
(W)     mach (1|M0)              r42.0<1>:d    r12.6<0;1,0>:d    r12.5<0;1,0>:d  
(W)     mul (1|M0)               acc0.0<1>:d   r13.3<0;1,0>:d    r12.12<0;1,0>:uw {I@5}
(W)     add (1|M0)               r22.2<1>:d    r12.5<0;1,0>:d    4:w              
(W)     mach (1|M0)              r44.0<1>:d    r13.3<0;1,0>:d    r12.6<0;1,0>:d  
(W)     mul (1|M0)               acc0.0<1>:d   r13.5<0;1,0>:d    r12.12<0;1,0>:uw {I@7}
(W)     add (1|M0)               r22.4<1>:d    r12.5<0;1,0>:d    5:w              
(W)     mach (1|M0)              r46.0<1>:d    r13.5<0;1,0>:d    r12.6<0;1,0>:d  
(W)     mul (1|M0)               acc0.0<1>:d   r13.7<0;1,0>:d    r12.12<0;1,0>:uw {I@7}
(W)     add (1|M0)               r22.6<1>:d    r12.5<0;1,0>:d    6:w              
(W)     mach (1|M0)              r48.0<1>:d    r13.7<0;1,0>:d    r12.6<0;1,0>:d  
(W)     mul (1|M0)               acc0.0<1>:d   r22.2<0;1,0>:d    r12.12<0;1,0>:uw {I@7}
(W)     add (1|M0)               r23.1<1>:d    r12.5<0;1,0>:d    7:w              
(W)     mach (1|M0)              r50.0<1>:d    r22.2<0;1,0>:d    r12.6<0;1,0>:d  
(W)     mul (1|M0)               acc0.0<1>:d   r22.4<0;1,0>:d    r12.12<0;1,0>:uw {I@7}
(W)     mach (1|M0)              r52.0<1>:d    r22.4<0;1,0>:d    r12.6<0;1,0>:d  
(W)     mul (1|M0)               acc0.0<1>:d   r22.6<0;1,0>:d    r12.12<0;1,0>:uw {Compacted,I@7}
(W)     mach (1|M0)              r54.0<1>:d    r22.6<0;1,0>:d    r12.6<0;1,0>:d   {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r23.1<0;1,0>:d    r12.12<0;1,0>:uw {I@6}
(W)     shl (1|M0)               r12.7<1>:d    r60.1<0;1,0>:d    5:w
(W)     mach (1|M0)              r56.0<1>:d    r23.1<0;1,0>:d    r12.6<0;1,0>:d  
        sync.nop                             null                             {Compacted,$0.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r13.2<1>:d    r42.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r13.4<1>:d    r44.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r13.6<1>:d    r46.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r22.1<1>:d    r48.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r22.3<1>:d    r50.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r22.5<1>:d    r52.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r22.7<1>:d    r54.0<0;1,0>:d    2:w               {Compacted,I@7}
(W)     add (1|M0)               r13.1<1>:d    r2.3<0;1,0>:d     r12.7<0;1,0>:d   {I@7}
(W)     shl (1|M0)               r23.2<1>:d    r56.0<0;1,0>:d    2:w               {Compacted,I@7}
        mul (8|M0)               r34.0<1>:f    r4.0<1;1,0>:f     r2.0<0;1,0>:f    {Compacted,$1.dst}
        mul (8|M0)               r35.0<1>:f    r5.0<1;1,0>:f     r2.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r36.0<1>:f    r6.0<1;1,0>:f     r2.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r37.0<1>:f    r7.0<1;1,0>:f     r2.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r38.0<1>:f    r8.0<1;1,0>:f     r2.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r39.0<1>:f    r9.0<1;1,0>:f     r2.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r40.0<1>:f    r10.0<1;1,0>:f    r2.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r41.0<1>:f    r11.0<1;1,0>:f    r2.0<0;1,0>:f    {Compacted}
(W)     mov (8|M0)               r127.0<1>:f   r3.0<1;1,0>:f                    {Compacted}
(W)     add (1|M0)               r43.0<1>:d    r13.1<0;1,0>:d    r13.2<0;1,0>:d   {I@2}
(W)     add (1|M0)               r45.0<1>:d    r13.1<0;1,0>:d    r13.4<0;1,0>:d  
(W)     add (1|M0)               r47.0<1>:d    r13.1<0;1,0>:d    r13.6<0;1,0>:d  
(W)     add (1|M0)               r49.0<1>:d    r13.1<0;1,0>:d    r22.1<0;1,0>:d  
(W)     add (1|M0)               r51.0<1>:d    r13.1<0;1,0>:d    r22.3<0;1,0>:d  
(W)     add (1|M0)               r53.0<1>:d    r13.1<0;1,0>:d    r22.5<0;1,0>:d  
(W)     add (1|M0)               r55.0<1>:d    r13.1<0;1,0>:d    r22.7<0;1,0>:d  
(W)     add (1|M0)               r57.0<1>:d    r13.1<0;1,0>:d    r23.2<0;1,0>:d   {I@7}
(W)     send.ugm (1|M0)          null     r43     r34:1   a0.0        0x2200B704           {ExBSO,A@7,$6} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r45     r35:1   a0.0        0x2200B704           {ExBSO,A@7,$7} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r47     r36:1   a0.0        0x2200B704           {ExBSO,A@6,$8} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r49     r37:1   a0.0        0x2200B704           {ExBSO,A@5,$9} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r51     r38:1   a0.0        0x2200B704           {ExBSO,A@4,$10} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r53     r39:1   a0.0        0x2200B704           {ExBSO,A@3,$11} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r55     r40:1   a0.0        0x2200B704           {ExBSO,A@2,$12} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r57     r41:1   a0.0        0x2200B704           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,F@1}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT} // wr:1+0, rd:0; end of thread
L1600:
(W)     mov (16|M0)              null<1>:ud    0xAF23CD42:ud                             
(W)     mov (16|M0)              null<1>:ud    0x9ED56556:ud                             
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
