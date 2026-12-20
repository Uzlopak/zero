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
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r4.4<0;1,0>:ud    r3.0<1;1,0>:ud   {I@1}
(f0.0)  goto (8|M0)                          L368                  L368                
L336:
        mov (8|M0)               r5.0<1>:d     0:w                              
        goto (8|M0)                          L368                  L584                
L368:
        join (8|M0)                          L584                                
L384:
        mov (8|M0)               r6.0<1>:f     r3.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r5.0<1>:d     0:w                              
L408:
(W)     mov (1|M0)               a0.0<1>:ud    r4.5<0;1,0>:d                    {A@1}
        shl (8|M0)               r7.0<1>:d     r6.0<1;1,0>:d     2:w               {Compacted,F@1}
        add (8|M0)               r11.0<1>:d    r6.0<1;1,0>:d     256:w               {Compacted}
        send.ugm (8|M0)          r8       r7      null:0  a0.0        0x22100500           {ExBSO,A@2,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r11.0<1;1,0>:ud   r4.4<0;1,0>:ud   {I@1}
        and (8|M0)               r9.0<1>:d     r8.0<1;1,0>:d     2139095040:d               {$2.dst}
        cmp (8|M0)    (eq)f0.1   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {I@1}
        mov (8|M0)               acc0.0<1>:d   -r10.0<1;1,0>:d                  {I@1}
        or (8|M0)                r5.0<1>:d     r5.0<1;1,0>:d     acc0.0<1;1,0>:d 
(~f1.1) goto (8|M0)                          L584                  L584                
L552:
        mov (8|M0)               r6.0<1>:d     r11.0<1;1,0>:d                  
(W)     jmpi                                 L408                                
L584:
        join (8|M0)                          L600                                
L600:
        shl (8|M0)               r12.0<1>:d    r3.0<1;1,0>:d     2:w               {Compacted}
        send.slm (8|M0)          null     r12     r5:1    0x0            0x02000504           {A@1,$3} // wr:1+1, rd:0; store.slm.d32.a32
(W)     send.slm (1|M0)          r13      r2      null:0  0x0            0x0210001F           {$4} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r14.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r14.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r13.0<1;1,0>:ud                  {$4.dst}
(W)     send.gtwy (1|M0)         null     r14     null:0  0x0            0x02000004           {A@2,$5} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r1.0<1;1,0>:uw    0x80:uw             
(~f1.0) goto (8|M0)                          L816                  L816                
L744:
        or (8|M0)                r15.0<1>:d    r12.0<1;1,0>:d    512:w               {Compacted}
        send.slm (8|M0)          r17      r12     null:0  0x0            0x02100500           {$6} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r16      r15     null:0  0x0            0x02100500           {A@1,$7} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$7.dst}
        or (8|M0)                r17.0<1>:d    r17.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,$6.dst}
        send.slm (8|M0)          null     r12     r17:1   0x0            0x02000504           {A@1,$8} // wr:1+1, rd:0; store.slm.d32.a32
L816:
        join (8|M0)                          L832                                
L832:
(W)     send.slm (1|M0)          r18      r2      null:0  0x0            0x0210001F           {$9} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r19.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r19.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r18.0<1;1,0>:ud                  {$9.dst}
(W)     send.gtwy (1|M0)         null     r19     null:0  0x0            0x02000004           {A@2,$10} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0x40:uw             
(~f0.1) goto (8|M0)                          L1024                  L1024                
L952:
        or (8|M0)                r20.0<1>:d    r12.0<1;1,0>:d    256:w               {Compacted}
        send.slm (8|M0)          r22      r12     null:0  0x0            0x02100500           {$11} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r21      r20     null:0  0x0            0x02100500           {A@1,$12} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$12.dst}
        or (8|M0)                r22.0<1>:d    r22.0<1;1,0>:d    r21.0<1;1,0>:d   {Compacted,$11.dst}
        send.slm (8|M0)          null     r12     r22:1   0x0            0x02000504           {A@1,$13} // wr:1+1, rd:0; store.slm.d32.a32
L1024:
        join (8|M0)                          L1040                                
L1040:
(W)     send.slm (1|M0)          r23      r2      null:0  0x0            0x0210001F           {$14} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r24.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r24.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r23.0<1;1,0>:ud                  {$14.dst}
(W)     send.gtwy (1|M0)         null     r24     null:0  0x0            0x02000004           {A@2,$15} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0x20:uw             
(~f0.0) goto (8|M0)                          L1232                  L1232                
L1160:
        or (8|M0)                r25.0<1>:d    r12.0<1;1,0>:d    128:w               {Compacted}
        send.slm (8|M0)          r27      r12     null:0  0x0            0x02100500           {$0} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r26      r25     null:0  0x0            0x02100500           {A@1,$1} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$1.dst}
        or (8|M0)                r27.0<1>:d    r27.0<1;1,0>:d    r26.0<1;1,0>:d   {Compacted,$0.dst}
        send.slm (8|M0)          null     r12     r27:1   0x0            0x02000504           {A@1,$2} // wr:1+1, rd:0; store.slm.d32.a32
L1232:
        join (8|M0)                          L1248                                
L1248:
(W)     send.slm (1|M0)          r28      r2      null:0  0x0            0x0210001F           {$4} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r29.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r29.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r28.0<1;1,0>:ud                  {$4.dst}
(W)     send.gtwy (1|M0)         null     r29     null:0  0x0            0x02000004           {A@2,$6} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0x10:uw             
(~f1.1) goto (8|M0)                          L1440                  L1440                
L1368:
        or (8|M0)                r30.0<1>:d    r12.0<1;1,0>:d    64:w               {Compacted}
        send.slm (8|M0)          r32      r12     null:0  0x0            0x02100500           {$7} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r31      r30     null:0  0x0            0x02100500           {A@1,$9} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$9.dst}
        or (8|M0)                r32.0<1>:d    r32.0<1;1,0>:d    r31.0<1;1,0>:d   {Compacted,$7.dst}
        send.slm (8|M0)          null     r12     r32:1   0x0            0x02000504           {A@1,$11} // wr:1+1, rd:0; store.slm.d32.a32
L1440:
        join (8|M0)                          L1456                                
L1456:
(W)     send.slm (1|M0)          r33      r2      null:0  0x0            0x0210001F           {$12} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r34.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r34.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r33.0<1;1,0>:ud                  {$12.dst}
(W)     send.gtwy (1|M0)         null     r34     null:0  0x0            0x02000004           {A@2,$14} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r1.0<1;1,0>:uw    0x8:uw             
(~f1.0) goto (8|M0)                          L1648                  L1648                
L1576:
        or (8|M0)                r35.0<1>:d    r12.0<1;1,0>:d    32:w               {Compacted}
        send.slm (8|M0)          r37      r12     null:0  0x0            0x02100500           {$0} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r36      r35     null:0  0x0            0x02100500           {A@1,$1} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$1.dst}
        or (8|M0)                r37.0<1>:d    r37.0<1;1,0>:d    r36.0<1;1,0>:d   {Compacted,$0.dst}
        send.slm (8|M0)          null     r12     r37:1   0x0            0x02000504           {A@1,$4} // wr:1+1, rd:0; store.slm.d32.a32
L1648:
        join (8|M0)                          L1664                                
L1664:
(W)     send.slm (1|M0)          r38      r2      null:0  0x0            0x0210001F           {$7} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r39.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r39.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r38.0<1;1,0>:ud                  {$7.dst}
(W)     send.gtwy (1|M0)         null     r39     null:0  0x0            0x02000004           {A@2,$9} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0x4:uw             
(~f0.1) goto (8|M0)                          L1856                  L1856                
L1784:
        or (8|M0)                r40.0<1>:d    r12.0<1;1,0>:d    16:w               {Compacted}
        send.slm (8|M0)          r42      r12     null:0  0x0            0x02100500           {$12} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r41      r40     null:0  0x0            0x02100500           {A@1,$0} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$0.dst}
        or (8|M0)                r42.0<1>:d    r42.0<1;1,0>:d    r41.0<1;1,0>:d   {Compacted,$12.dst}
        send.slm (8|M0)          null     r12     r42:1   0x0            0x02000504           {A@1,$1} // wr:1+1, rd:0; store.slm.d32.a32
L1856:
        join (8|M0)                          L1872                                
L1872:
(W)     send.slm (1|M0)          r43      r2      null:0  0x0            0x0210001F           {$7} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r44.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r44.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r43.0<1;1,0>:ud                  {$7.dst}
(W)     send.gtwy (1|M0)         null     r44     null:0  0x0            0x02000004           {A@2,$12} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0x2:uw             
(~f0.0) goto (8|M0)                          L2032                  L2032                
L1992:
        send.slm (8|M0)          r45      r12     null:0  0x0            0x02302500           {$0} // wr:1+0, rd:3; load.slm.d32x3.a32
        or (8|M0)                r48.0<1>:d    r45.0<1;1,0>:d    r47.0<1;1,0>:d   {Compacted,$0.dst}
        send.slm (8|M0)          null     r12     r48:1   0x0            0x02000504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32.a32
L2032:
        join (8|M0)                          L2048                                
L2048:
(W)     send.slm (1|M0)          r49      r2      null:0  0x0            0x0210001F           {$0} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r50.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r50.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r49.0<1;1,0>:ud                  {$0.dst}
(W)     send.gtwy (1|M0)         null     r50     null:0  0x0            0x02000004           {A@2,$0} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (8|M0)    (eq)f1.0   null<1>:w     r1.0<1;1,0>:w     0:w              
(~f1.0) goto (8|M0)                          L2248                  L2248                
L2168:
(W)     mov (1|M0)               r4.0<1>:ud    0x4:uw                             
        send.slm (8|M0)          r52      r12     null:0  0x0            0x02100500           {$3} // wr:1+0, rd:1; load.slm.d32.a32
(W)     send.slm (1|M0)          r51      r4      null:0  0x0            0x02108500           {A@1,$5} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$5.dst}
        or (8|M0)                r52.0<1>:d    r52.0<1;1,0>:d    r51.0<0;1,0>:d   {Compacted,$3.dst}
        send.slm (8|M0)          null     r12     r52:1   0x0            0x02000504           {A@1,$8} // wr:1+1, rd:0; store.slm.d32.a32
L2248:
        join (8|M0)                          L2264                                
L2264:
(W)     send.slm (1|M0)          r53      r2      null:0  0x0            0x0210001F           {$10} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r54.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r54.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r53.0<1;1,0>:ud                  {$10.dst}
(W)     send.gtwy (1|M0)         null     r54     null:0  0x0            0x02000004           {A@2,$13} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(~f1.0) goto (8|M0)                          L2464                  L2464                
L2368:
(W)     mov (1|M0)               r56.0<1>:ud   0x0:uw                             
(W)     mov (2|M0)               r57.0<1>:ud   r4.2<1;1,0>:ud                  
(W)     send.slm (1|M0)          r55      r56     null:0  0x0            0x02108500           {A@2,$15} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     cmp (1|M0)    (eq)f1.1   r4.1<1>:d     r55.0<0;1,0>:d    0:w               {$15.dst}
(W)     mov (1|M0)               r58.0<1>:d    -r4.1<0;1,0>:d                   {I@1}
(W)     send.ugm (1|M0)          null     r57     r58:1   0x0            0x02008584           {A@1,$2} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L2464:
        join (8|M0)                          L2480                                
L2480:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L2504:
(W)     mov (16|M0)              null<1>:ud    0xCD081260:ud                             
(W)     mov (16|M0)              null<1>:ud    0xE465B99A:ud                             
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
