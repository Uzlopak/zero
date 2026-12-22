// Four scalar loads a lane in flight per step (indices i, i+256, i+512, i+768), then the tail one at a time. Handles any count. As ocloc compiled it from a throwaway .cl; not hand-edited.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@2}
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
(W)     mov (8|M0)               r2.0<1>:ud    r0.0<1;1,0>:ud                   {$0.dst}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$1.dst}
        mov (8|M0)               r3.0<1>:d     r1.0<1;1,0>:uw                   {A@1}
        add (8|M0)               r5.0<1>:d     r3.0<1;1,0>:d     768:w               {Compacted,I@1}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.0<1;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
(f0.1)  goto (8|M0)                          L384                  L384                
L344:
        mov (8|M0)               r6.0<1>:d     0:w                              
        mov (8|M0)               r7.0<1>:f     r3.0<1;1,0>:f                    {Compacted}
        goto (8|M0)                          L384                  L808                
L384:
        join (8|M0)                          L808                                
L400:
        mov (8|M0)               r8.0<1>:f     r3.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r6.0<1>:d     0:w                              
L424:
        shl (8|M0)               r9.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r4.5<0;1,0>:d                    {A@1}
        add (8|M0)               r11.0<1>:d    r9.0<1;1,0>:d     1024:w               {Compacted,I@2}
        shl (8|M0)               r14.0<1>:d    r5.0<1;1,0>:d     2:w               {Compacted}
        add (8|M0)               r5.0<1>:d     r8.0<1;1,0>:d     1792:w               {Compacted}
        send.ugm (8|M0)          r12      r11     null:0  a0.0        0x22100500           {ExBSO,A@3,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r10      r9      null:0  a0.0        0x22100500           {ExBSO,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     2048:w               {$3.src}
        send.ugm (8|M0)          r15      r14     null:0  a0.0        0x22100500           {ExBSO,A@3,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r13      r9      null:0  a0.0        0x22100500           {ExBSO,A@1,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               r4.12<1>:hf   0x1:hf                             
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.0<1;1,0>:ud    r4.4<0;1,0>:ud  
        add (8|M0)               r21.0<1>:d    r8.0<1;1,0>:d     1024:w               {Compacted}
        mov (8|M0)               r7.0<1>:f     r21.0<1;1,0>:f                   {Compacted,I@1}
        and (8|M0)               r17.0<1>:d    r12.0<1;1,0>:d    2139095040:d               {$2.dst}
        and (8|M0)               r16.0<1>:d    r10.0<1;1,0>:d    2139095040:d               {$3.dst}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r17.0<1;1,0>:d    2139095040:d               {I@2}
        and (8|M0)               r19.0<1>:d    r15.0<1;1,0>:d    2139095040:d               {$4.dst}
        and (8|M0)               r18.0<1>:d    r13.0<1;1,0>:d    2139095040:d               {$5.dst}
(~f1.0) cmp (8|M0)    (eq)f1.0   null<1>:d     r16.0<1;1,0>:d    2139095040:d               {I@4}
(~f1.0) cmp (8|M0)    (eq)f1.0   null<1>:d     r18.0<1;1,0>:d    2139095040:d               {I@2}
(~f1.0) cmp (8|M0)    (eq)f1.0   null<1>:d     r19.0<1;1,0>:d    2139095040:d              
(f1.0)  sel (8|M0)               acc0.0<1>:d   r4.12<0;1,0>:w    0:w               {F@2}
        or (8|M0)                r6.0<1>:d     r6.0<1;1,0>:d     acc0.0<1;1,0>:d 
(~f1.1) goto (8|M0)                          L808                  L808                
L776:
        mov (8|M0)               r8.0<1>:d     r21.0<1;1,0>:d                  
(W)     jmpi                                 L424                                
L808:
        join (8|M0)                          L824                                
L824:
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r7.0<1;1,0>:ud    r4.4<0;1,0>:ud   {F@1}
(~f0.0) goto (8|M0)                          L1000                  L1000                
L856:
(W)     mov (1|M0)               a0.0<1>:ud    r4.5<0;1,0>:d                    {A@1}
        shl (8|M0)               r22.0<1>:d    r7.0<1;1,0>:d     2:w               {Compacted}
        add (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     256:w               {Compacted}
        send.ugm (8|M0)          r23      r22     null:0  a0.0        0x22100500           {ExBSO,A@2,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r7.0<1;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
        and (8|M0)               r24.0<1>:d    r23.0<1;1,0>:d    2139095040:d               {$6.dst}
        cmp (8|M0)    (eq)f0.0   r25.0<1>:d    r24.0<1;1,0>:d    2139095040:d               {I@1}
        mov (8|M0)               acc0.0<1>:d   -r25.0<1;1,0>:d                  {I@1}
        or (8|M0)                r6.0<1>:d     r6.0<1;1,0>:d     acc0.0<1;1,0>:d 
(f1.1)  goto.b (8|M0)                        L1000                  L856                
L1000:
        join (8|M0)                          L1016                                
L1016:
        shl (8|M0)               r26.0<1>:d    r3.0<1;1,0>:d     2:w               {Compacted}
        send.slm (8|M0)          null     r26     r6:1    0x0            0x02000504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32.a32
(W)     send.slm (1|M0)          r27      r2      null:0  0x0            0x0210001F           {$8} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r28.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r28.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r27.0<1;1,0>:ud                  {$8.dst}
(W)     send.gtwy (1|M0)         null     r28     null:0  0x0            0x02000004           {A@2,$9} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r1.0<1;1,0>:uw    0x80:uw             
(~f1.0) goto (8|M0)                          L1232                  L1232                
L1160:
        or (8|M0)                r29.0<1>:d    r26.0<1;1,0>:d    512:w               {Compacted}
        send.slm (8|M0)          r31      r26     null:0  0x0            0x02100500           {$10} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r30      r29     null:0  0x0            0x02100500           {A@1,$11} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$11.dst}
        or (8|M0)                r31.0<1>:d    r31.0<1;1,0>:d    r30.0<1;1,0>:d   {Compacted,$10.dst}
        send.slm (8|M0)          null     r26     r31:1   0x0            0x02000504           {A@1,$12} // wr:1+1, rd:0; store.slm.d32.a32
L1232:
        join (8|M0)                          L1248                                
L1248:
(W)     send.slm (1|M0)          r32      r2      null:0  0x0            0x0210001F           {$13} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r33.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r33.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r32.0<1;1,0>:ud                  {$13.dst}
(W)     send.gtwy (1|M0)         null     r33     null:0  0x0            0x02000004           {A@2,$14} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0x40:uw             
(~f0.1) goto (8|M0)                          L1440                  L1440                
L1368:
        or (8|M0)                r34.0<1>:d    r26.0<1;1,0>:d    256:w               {Compacted}
        send.slm (8|M0)          r36      r26     null:0  0x0            0x02100500           {$15} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r35      r34     null:0  0x0            0x02100500           {A@1,$0} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$0.dst}
        or (8|M0)                r36.0<1>:d    r36.0<1;1,0>:d    r35.0<1;1,0>:d   {Compacted,$15.dst}
        send.slm (8|M0)          null     r26     r36:1   0x0            0x02000504           {A@1,$1} // wr:1+1, rd:0; store.slm.d32.a32
L1440:
        join (8|M0)                          L1456                                
L1456:
(W)     send.slm (1|M0)          r37      r2      null:0  0x0            0x0210001F           {$2} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r38.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r38.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r37.0<1;1,0>:ud                  {$2.dst}
(W)     send.gtwy (1|M0)         null     r38     null:0  0x0            0x02000004           {A@2,$3} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0x20:uw             
(~f0.0) goto (8|M0)                          L1648                  L1648                
L1576:
        or (8|M0)                r39.0<1>:d    r26.0<1;1,0>:d    128:w               {Compacted}
        send.slm (8|M0)          r41      r26     null:0  0x0            0x02100500           {$4} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r40      r39     null:0  0x0            0x02100500           {A@1,$5} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$5.dst}
        or (8|M0)                r41.0<1>:d    r41.0<1;1,0>:d    r40.0<1;1,0>:d   {Compacted,$4.dst}
        send.slm (8|M0)          null     r26     r41:1   0x0            0x02000504           {A@1,$6} // wr:1+1, rd:0; store.slm.d32.a32
L1648:
        join (8|M0)                          L1664                                
L1664:
(W)     send.slm (1|M0)          r42      r2      null:0  0x0            0x0210001F           {$8} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r43.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r43.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r42.0<1;1,0>:ud                  {$8.dst}
(W)     send.gtwy (1|M0)         null     r43     null:0  0x0            0x02000004           {A@2,$10} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0x10:uw             
(~f1.1) goto (8|M0)                          L1856                  L1856                
L1784:
        or (8|M0)                r44.0<1>:d    r26.0<1;1,0>:d    64:w               {Compacted}
        send.slm (8|M0)          r46      r26     null:0  0x0            0x02100500           {$11} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r45      r44     null:0  0x0            0x02100500           {A@1,$13} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$13.dst}
        or (8|M0)                r46.0<1>:d    r46.0<1;1,0>:d    r45.0<1;1,0>:d   {Compacted,$11.dst}
        send.slm (8|M0)          null     r26     r46:1   0x0            0x02000504           {A@1,$15} // wr:1+1, rd:0; store.slm.d32.a32
L1856:
        join (8|M0)                          L1872                                
L1872:
(W)     send.slm (1|M0)          r47      r2      null:0  0x0            0x0210001F           {$0} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r48.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r48.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r47.0<1;1,0>:ud                  {$0.dst}
(W)     send.gtwy (1|M0)         null     r48     null:0  0x0            0x02000004           {A@2,$2} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r1.0<1;1,0>:uw    0x8:uw             
(~f1.0) goto (8|M0)                          L2064                  L2064                
L1992:
        or (8|M0)                r49.0<1>:d    r26.0<1;1,0>:d    32:w               {Compacted}
        send.slm (8|M0)          r51      r26     null:0  0x0            0x02100500           {$4} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r50      r49     null:0  0x0            0x02100500           {A@1,$5} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$5.dst}
        or (8|M0)                r51.0<1>:d    r51.0<1;1,0>:d    r50.0<1;1,0>:d   {Compacted,$4.dst}
        send.slm (8|M0)          null     r26     r51:1   0x0            0x02000504           {A@1,$8} // wr:1+1, rd:0; store.slm.d32.a32
L2064:
        join (8|M0)                          L2080                                
L2080:
(W)     send.slm (1|M0)          r52      r2      null:0  0x0            0x0210001F           {$11} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r53.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r53.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r52.0<1;1,0>:ud                  {$11.dst}
(W)     send.gtwy (1|M0)         null     r53     null:0  0x0            0x02000004           {A@2,$13} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0x4:uw             
(~f0.1) goto (8|M0)                          L2272                  L2272                
L2200:
        or (8|M0)                r54.0<1>:d    r26.0<1;1,0>:d    16:w               {Compacted}
        send.slm (8|M0)          r56      r26     null:0  0x0            0x02100500           {$0} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r55      r54     null:0  0x0            0x02100500           {A@1,$4} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$4.dst}
        or (8|M0)                r56.0<1>:d    r56.0<1;1,0>:d    r55.0<1;1,0>:d   {Compacted,$0.dst}
        send.slm (8|M0)          null     r26     r56:1   0x0            0x02000504           {A@1,$5} // wr:1+1, rd:0; store.slm.d32.a32
L2272:
        join (8|M0)                          L2288                                
L2288:
(W)     send.slm (1|M0)          r57      r2      null:0  0x0            0x0210001F           {$11} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r58.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r58.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r57.0<1;1,0>:ud                  {$11.dst}
(W)     send.gtwy (1|M0)         null     r58     null:0  0x0            0x02000004           {A@2,$0} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0x2:uw             
(~f0.0) goto (8|M0)                          L2448                  L2448                
L2408:
        send.slm (8|M0)          r59      r26     null:0  0x0            0x02302500           {$4} // wr:1+0, rd:3; load.slm.d32x3.a32
        or (8|M0)                r62.0<1>:d    r59.0<1;1,0>:d    r61.0<1;1,0>:d   {Compacted,$4.dst}
        send.slm (8|M0)          null     r26     r62:1   0x0            0x02000504           {A@1,$11} // wr:1+1, rd:0; store.slm.d32.a32
L2448:
        join (8|M0)                          L2464                                
L2464:
(W)     send.slm (1|M0)          r63      r2      null:0  0x0            0x0210001F           {$4} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r64.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r64.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r63.0<1;1,0>:ud                  {$4.dst}
(W)     send.gtwy (1|M0)         null     r64     null:0  0x0            0x02000004           {A@2,$4} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (8|M0)    (eq)f0.1   null<1>:w     r1.0<1;1,0>:w     0:w              
(~f0.1) goto (8|M0)                          L2664                  L2664                
L2584:
(W)     mov (1|M0)               r4.0<1>:ud    0x4:uw                             
        send.slm (8|M0)          r66      r26     null:0  0x0            0x02100500           {$7} // wr:1+0, rd:1; load.slm.d32.a32
(W)     send.slm (1|M0)          r65      r4      null:0  0x0            0x02108500           {A@1,$9} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$9.dst}
        or (8|M0)                r66.0<1>:d    r66.0<1;1,0>:d    r65.0<0;1,0>:d   {Compacted,$7.dst}
        send.slm (8|M0)          null     r26     r66:1   0x0            0x02000504           {A@1,$12} // wr:1+1, rd:0; store.slm.d32.a32
L2664:
        join (8|M0)                          L2680                                
L2680:
(W)     send.slm (1|M0)          r67      r2      null:0  0x0            0x0210001F           {$14} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r68.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r68.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r67.0<1;1,0>:ud                  {$14.dst}
(W)     send.gtwy (1|M0)         null     r68     null:0  0x0            0x02000004           {A@2,$1} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(~f0.1) goto (8|M0)                          L2880                  L2880                
L2784:
(W)     mov (1|M0)               r70.0<1>:ud   0x0:uw                             
(W)     mov (2|M0)               r71.0<1>:ud   r4.2<1;1,0>:ud                  
(W)     send.slm (1|M0)          r69      r70     null:0  0x0            0x02108500           {A@2,$3} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     cmp (1|M0)    (eq)f1.0   r4.1<1>:d     r69.0<0;1,0>:d    0:w               {$3.dst}
(W)     mov (1|M0)               r72.0<1>:d    -r4.1<0;1,0>:d                   {I@1}
(W)     send.ugm (1|M0)          null     r71     r72:1   0x0            0x02008584           {A@1,$6} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L2880:
        join (8|M0)                          L2896                                
L2896:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L2920:
(W)     mov (16|M0)              null<1>:ud    0xBC60B018:ud                             
(W)     mov (16|M0)              null<1>:ud    0xE0AE5153:ud                             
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
