// ocloc compile of a 4-words-a-thread kernel: vload8/vstore4 over the whole group, the per-word guarded path for the tail. Not hand-edited.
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
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     7:w               {Compacted,A@1}
        add3 (8|M0)              r6.0<1>:d     r3.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@1}
        shl (8|M0)               r7.0<1>:d     r6.0<1;1,0>:d     2:w               {Compacted,I@1}
        add (8|M0)               r8.0<1>:d     r7.0<1;1,0>:d     4:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$2.dst}
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r8.0<1;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(f0.0)  goto (8|M0)                          L712                  L712                
L384:
(W)     mov (1|M0)               a0.0<1>:ud    r5.1<0;1,0>:d                    {A@1}
        shl (8|M0)               r9.0<1>:d     r6.0<1;1,0>:d     5:w               {Compacted}
        shl (8|M0)               r26.0<1>:d    r6.0<1;1,0>:d     4:w               {Compacted}
        send.ugm (8|M0)          r10      r9      null:0  a0.0        0x22804500           {ExBSO,A@2,$3} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        mov (8|M0)               r50.0<2>:hf   r11.0<1;1,0>:f                   {$3.dst}
        mov (8|M0)               r51.0<2>:hf   r13.0<1;1,0>:f                  
        mov (8|M0)               r52.0<2>:hf   r15.0<1;1,0>:f                  
        mov (8|M0)               r53.0<2>:hf   r17.0<1;1,0>:f                  
        mov (8|M0)               r18.0<2>:hf   r10.0<1;1,0>:f                  
        mov (8|M0)               r19.0<2>:hf   r12.0<1;1,0>:f                  
        mov (8|M0)               r20.0<2>:hf   r14.0<1;1,0>:f                  
        mov (8|M0)               r21.0<2>:hf   r16.0<1;1,0>:f                  
        mov (8|M0)               r18.1<2>:uw   r50.0<2;1,0>:uw                  {A@4}
        mov (8|M0)               r19.1<2>:uw   r51.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r20.1<2>:uw   r52.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r21.1<2>:uw   r53.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r22.0<1>:f    r18.0<1;1,0>:f                   {Compacted,I@4}
        mov (8|M0)               r23.0<1>:f    r19.0<1;1,0>:f                   {Compacted,I@3}
        mov (8|M0)               r24.0<1>:f    r20.0<1;1,0>:f                   {Compacted,I@2}
        mov (8|M0)               r25.0<1>:d    r21.0<1;1,0>:d                   {I@1}
        send.ugm (8|M0)          null     r26     r22:4   a0.0        0x22003504           {ExBSO,A@1,$4} // wr:1+4, rd:0; store.ugm.d32x4.a32.bss[a0.0]
        goto (8|M0)                          L712                  L1464                
L712:
        join (8|M0)                          L1464                                
L728:
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r7.0<1;1,0>:ud    r5.0<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L888                  L888                
L760:
(W)     mov (1|M0)               a0.0<1>:ud    r5.1<0;1,0>:d                    {A@1}
        shl (8|M0)               r27.0<1>:d    r6.0<1;1,0>:d     5:w               {Compacted}
        shl (8|M0)               r30.0<1>:d    r6.0<1;1,0>:d     4:w               {Compacted}
        send.ugm (8|M0)          r28      r27     null:0  a0.0        0x22201500           {ExBSO,A@2,$5} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        mov (8|M0)               r54.0<2>:hf   r29.0<1;1,0>:f                   {$5.dst}
        mov (8|M0)               r31.0<2>:hf   r28.0<1;1,0>:f                  
        mov (8|M0)               r31.1<2>:uw   r54.0<2;1,0>:uw                  {A@1}
        send.ugm (8|M0)          null     r30     r31:1   a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L888:
        join (8|M0)                          L1464                                
L904:
        add (8|M0)               r32.0<1>:d    r7.0<1;1,0>:d     1:w               {Compacted}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r32.0<1;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L1080                  L1080                
L944:
(W)     mov (1|M0)               a0.0<1>:ud    r5.1<0;1,0>:d                    {A@1}
        shl (8|M0)               r33.0<1>:d    r32.0<1;1,0>:d    3:w               {Compacted}
        shl (8|M0)               r36.0<1>:d    r6.0<1;1,0>:d     4:w               {Compacted}
        send.ugm (8|M0)          r34      r33     null:0  a0.0        0x22201500           {ExBSO,A@2,$7} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               r36.0<1>:d    r36.0<1;1,0>:d    4:w               {Compacted,I@2}
        mov (8|M0)               r55.0<2>:hf   r35.0<1;1,0>:f                   {$7.dst}
        mov (8|M0)               r37.0<2>:hf   r34.0<1;1,0>:f                  
        mov (8|M0)               r37.1<2>:uw   r55.0<2;1,0>:uw                  {A@1}
        send.ugm (8|M0)          null     r36     r37:1   a0.0        0x22000504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L1080:
        join (8|M0)                          L1464                                
L1096:
        add (8|M0)               r38.0<1>:d    r7.0<1;1,0>:d     2:w               {Compacted}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r38.0<1;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L1272                  L1272                
L1136:
(W)     mov (1|M0)               a0.0<1>:ud    r5.1<0;1,0>:d                    {A@1}
        shl (8|M0)               r39.0<1>:d    r38.0<1;1,0>:d    3:w               {Compacted}
        shl (8|M0)               r42.0<1>:d    r6.0<1;1,0>:d     4:w               {Compacted}
        send.ugm (8|M0)          r40      r39     null:0  a0.0        0x22201500           {ExBSO,A@2,$9} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               r42.0<1>:d    r42.0<1;1,0>:d    8:w               {Compacted,I@2}
        mov (8|M0)               r56.0<2>:hf   r41.0<1;1,0>:f                   {$9.dst}
        mov (8|M0)               r43.0<2>:hf   r40.0<1;1,0>:f                  
        mov (8|M0)               r43.1<2>:uw   r56.0<2;1,0>:uw                  {A@1}
        send.ugm (8|M0)          null     r42     r43:1   a0.0        0x22000504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L1272:
        join (8|M0)                          L1464                                
L1288:
        add (8|M0)               r44.0<1>:d    r7.0<1;1,0>:d     3:w               {Compacted}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r44.0<1;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L1464                  L1464                
L1328:
(W)     mov (1|M0)               a0.0<1>:ud    r5.1<0;1,0>:d                    {A@1}
        shl (8|M0)               r45.0<1>:d    r44.0<1;1,0>:d    3:w               {Compacted}
        shl (8|M0)               r48.0<1>:d    r6.0<1;1,0>:d     4:w               {Compacted}
        send.ugm (8|M0)          r46      r45     null:0  a0.0        0x22201500           {ExBSO,A@2,$11} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               r48.0<1>:d    r48.0<1;1,0>:d    12:w               {Compacted,I@2}
        mov (8|M0)               r57.0<2>:hf   r47.0<1;1,0>:f                   {$11.dst}
        mov (8|M0)               r49.0<2>:hf   r46.0<1;1,0>:f                  
        mov (8|M0)               r49.1<2>:uw   r57.0<2;1,0>:uw                  {A@1}
        send.ugm (8|M0)          null     r48     r49:1   a0.0        0x22000504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L1464:
        join (8|M0)                          L1480                                
L1480:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L1504:
(W)     mov (16|M0)              null<1>:ud    0xC5E53CE:ud                             
(W)     mov (16|M0)              null<1>:ud    0x2C3781B6:ud                             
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
