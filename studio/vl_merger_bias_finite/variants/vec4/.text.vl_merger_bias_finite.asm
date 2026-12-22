// Variant vec4: ocloc output of a throwaway .cl (logical subgroup 16, 256 GRF, or four values a thread); not hand-edited.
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
(W)     mov (8|M0)               r2.0<1>:ud    r0.0<1;1,0>:ud                   {$0.dst}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     8:w               {Compacted,A@1}
        add3 (8|M0)              r6.0<1>:d     r3.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@1}
        shl (8|M0)               r7.0<1>:d     r6.0<1;1,0>:d     2:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$2.dst}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r7.0<1;1,0>:ud    r5.2<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L1368                  L1368                
L376:
        shl (8|M0)               r8.0<1>:d     r6.0<1;1,0>:d     4:w               {Compacted}
(W)     mov (1|M0)               a0.2<1>:ud    r5.3<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        and (8|M0)               r10.0<1>:d    r8.0<1;1,0>:d     8176:w               {I@3}
        send.ugm (8|M0)          r9       r8      null:0  a0.2        0x22100500           {ExBSO,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r11      r10     null:0  a0.0        0x22100500           {ExBSO,A@1,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$4.dst}
        add (8|M0)               r12.0<1>:f    r9.0<1;1,0>:f     r11.0<1;1,0>:f   {Compacted,$3.dst}
        cmp (8|M0)    (eq)f1.1   null<1>:f     (abs)r12.0<1;1,0>:f  inf:f            {F@1}
        send.ugm (8|M0)          null     r8      r12:1   a0.2        0x22000504           {ExBSO,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.2]
(~f1.1) cmp (8|M0)    (ne)f1.1   null<1>:f     (abs)r12.0<1;1,0>:f  (abs)r12.0<1;1,0>:f
(~f1.1) goto (8|M0)                          L584                  L584                
L544:
(W)     mov (2|M0)               r14.0<1>:f    r5.0<1;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r16.0<1>:d    0:w                              
(W)     send.ugm (1|M0)          null     r14     r16:1   0x0            0x04000598           {A@1,$6} // wr:2+1, rd:0; atomic_and.ugm.d32.a64
L584:
        join (8|M0)                          L1368                                
L600:
        add (8|M0)               r13.0<1>:d    r7.0<1;1,0>:d     1:w               {Compacted}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r13.0<1;1,0>:ud   r5.2<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L1368                  L1368                
L640:
        shl (8|M0)               r15.0<1>:d    r13.0<1;1,0>:d    2:w               {Compacted,$6.src}
(W)     mov (1|M0)               a0.2<1>:ud    r5.3<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        and (8|M0)               r18.0<1>:d    r15.0<1;1,0>:d    8180:w               {I@3}
        send.ugm (8|M0)          r17      r15     null:0  a0.2        0x22100500           {ExBSO,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r19      r18     null:0  a0.0        0x22100500           {ExBSO,A@1,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$8.dst}
        add (8|M0)               r20.0<1>:f    r17.0<1;1,0>:f    r19.0<1;1,0>:f   {Compacted,$7.dst}
        cmp (8|M0)    (eq)f1.0   null<1>:f     (abs)r20.0<1;1,0>:f  inf:f            {F@1}
        send.ugm (8|M0)          null     r15     r20:1   a0.2        0x22000504           {ExBSO,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.2]
(~f1.0) cmp (8|M0)    (ne)f1.0   null<1>:f     (abs)r20.0<1;1,0>:f  (abs)r20.0<1;1,0>:f
(~f1.0) goto (8|M0)                          L848                  L848                
L808:
(W)     mov (2|M0)               r22.0<1>:f    r5.0<1;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r24.0<1>:d    0:w                              
(W)     send.ugm (1|M0)          null     r22     r24:1   0x0            0x04000598           {A@1,$10} // wr:2+1, rd:0; atomic_and.ugm.d32.a64
L848:
        join (8|M0)                          L1368                                
L864:
        add (8|M0)               r21.0<1>:d    r7.0<1;1,0>:d     2:w               {Compacted}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r21.0<1;1,0>:ud   r5.2<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L1368                  L1368                
L904:
        shl (8|M0)               r23.0<1>:d    r21.0<1;1,0>:d    2:w               {Compacted,$10.src}
(W)     mov (1|M0)               a0.2<1>:ud    r5.3<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        and (8|M0)               r26.0<1>:d    r23.0<1;1,0>:d    8184:w               {I@3}
        send.ugm (8|M0)          r25      r23     null:0  a0.2        0x22100500           {ExBSO,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r27      r26     null:0  a0.0        0x22100500           {ExBSO,A@1,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$12.dst}
        add (8|M0)               r28.0<1>:f    r25.0<1;1,0>:f    r27.0<1;1,0>:f   {Compacted,$11.dst}
        cmp (8|M0)    (eq)f0.1   null<1>:f     (abs)r28.0<1;1,0>:f  inf:f            {F@1}
        send.ugm (8|M0)          null     r23     r28:1   a0.2        0x22000504           {ExBSO,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.2]
(~f0.1) cmp (8|M0)    (ne)f0.1   null<1>:f     (abs)r28.0<1;1,0>:f  (abs)r28.0<1;1,0>:f
(~f0.1) goto (8|M0)                          L1112                  L1112                
L1072:
(W)     mov (2|M0)               r30.0<1>:f    r5.0<1;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r32.0<1>:d    0:w                              
(W)     send.ugm (1|M0)          null     r30     r32:1   0x0            0x04000598           {A@1,$14} // wr:2+1, rd:0; atomic_and.ugm.d32.a64
L1112:
        join (8|M0)                          L1368                                
L1128:
        add (8|M0)               r29.0<1>:d    r7.0<1;1,0>:d     3:w               {Compacted}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r29.0<1;1,0>:ud   r5.2<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L1368                  L1368                
L1168:
        shl (8|M0)               r31.0<1>:d    r29.0<1;1,0>:d    2:w               {Compacted,$14.src}
(W)     mov (1|M0)               a0.2<1>:ud    r5.3<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        and (8|M0)               r34.0<1>:d    r31.0<1;1,0>:d    8188:w               {I@3}
        send.ugm (8|M0)          r33      r31     null:0  a0.2        0x22100500           {ExBSO,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r35      r34     null:0  a0.0        0x22100500           {ExBSO,A@1,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$0.dst}
        add (8|M0)               r36.0<1>:f    r33.0<1;1,0>:f    r35.0<1;1,0>:f   {Compacted,$15.dst}
        cmp (8|M0)    (eq)f0.0   null<1>:f     (abs)r36.0<1;1,0>:f  inf:f            {Compacted,F@1}
        send.ugm (8|M0)          null     r31     r36:1   a0.2        0x22000504           {ExBSO,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.2]
(~f0.0) cmp (8|M0)    (ne)f0.0   null<1>:f     (abs)r36.0<1;1,0>:f  (abs)r36.0<1;1,0>:f
(~f0.0) goto (8|M0)                          L1368                  L1368                
L1328:
(W)     mov (2|M0)               r38.0<1>:f    r5.0<1;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r40.0<1>:d    0:w                              
(W)     send.ugm (1|M0)          null     r38     r40:1   0x0            0x04000598           {A@1,$2} // wr:2+1, rd:0; atomic_and.ugm.d32.a64
L1368:
        join (8|M0)                          L1384                                
L1384:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L1408:
(W)     mov (16|M0)              null<1>:ud    0x70846C01:ud                             
(W)     mov (16|M0)              null<1>:ud    0xEC6B2738:ud                             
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
