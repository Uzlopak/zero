// Two rows a subgroup (SIMD8), each x pair loaded once for both rows, 9 groups per token. Not hand-edited: ocloc output of a throwaway .cl.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r3.0<1>:ud    r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.0<1>:d     r3.1<0;1,0>:d     5:w               {Compacted,A@1}
(W)     shl (1|M0)               r2.1<1>:d     r3.8<0;1,0>:ub    1:w              
(W)     add (1|M0)               r2.5<1>:d     r2.0<0;1,0>:d     r2.1<0;1,0>:d    {I@1}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r2.5<0;1,0>:ud    0x100:uw              {I@1}
(f0.1)  goto (8|M0)                          L1480                  L1480                
L184:
(W)     shl (1|M0)               r4.4<1>:d     r2.5<0;1,0>:d     12:w              
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r2.5<0;1,0>:d     256:w              
(W)     addc (1|M0)              r6.0<1>:ud    r1.2<0;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r2.6<1>:f     r3.6<0;1,0>:f                   
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r8.0<1>:ud    r6.0<0;1,0>:ud    0x1000:ud              {AccWrEn,I@2}
(W)     add (1|M0)               r4.5<1>:ud    r7.0<0;1,0>:ud    r1.3<0;1,0>:ud   {I@2}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (8|M0)               r4.0<1>:w     0x76543210:v                              
(W)     add (1|M0)               r4.6<1>:ud    r9.0<0;1,0>:ud    r4.5<0;1,0>:ud   {I@2}
        mov (8|M0)               r10.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r11.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r12.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r13.0<1>:f    0.0:f                               {Compacted}
(W)     shl (1|M0)               r2.7<1>:d     r2.6<0;1,0>:d     13:w               {F@5}
(W&f1.1) sel (1|M0)              r4.7<1>:d     r1.4<0;1,0>:d     r6.0<0;1,0>:d   
(W&f1.1) sel (1|M0)              r6.2<1>:d     r1.4<0;1,0>:d     r8.0<0;1,0>:d   
(W&f1.1) sel (1|M0)              r6.1<1>:d     r1.5<0;1,0>:d     r4.5<0;1,0>:d   
        mov (8|M0)               r5.0<1>:d     r4.0<1;1,0>:uw                   {I@6}
(W&f1.1) sel (1|M0)              r6.3<1>:d     r1.5<0;1,0>:d     r4.6<0;1,0>:d    {I@6}
L456:
        shl (8|M0)               r17.0<1>:d    r5.0<1;1,0>:d     1:w               {Compacted,I@2}
        shr (8|M0)               r20.0<1>:ud   r5.0<1;1,0>:ud    31:w              
        addc (8|M0)              r21.0<1>:ud   r4.7<0;1,0>:ud    r17.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
        shl (8|M0)               r16.0<1>:d    r5.0<1;1,0>:d     2:w               {Compacted}
        add3 (8|M0)              r22.0<1>:ud   acc0.0<1;0>:ud    r6.1<0;0>:ud      r20.0<1>:ud      {I@3}
        addc (8|M0)              r26.0<1>:ud   r21.0<1;1,0>:ud   0x10:ud              {AccWrEn,Compacted,I@3}
        mov (8|M0)               r23.0<2>:d    r21.0<1;1,0>:d                  
        mov (8|M0)               r27.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r31.0<1>:ud   r6.2<0;1,0>:ud    r17.0<1;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r23.1<2>:d    r22.0<1;1,0>:d                   {I@5}
        add3 (8|M0)              r32.0<1>:ud   acc0.0<1;0>:ud    r6.3<0;0>:ud      r20.0<1>:ud     
        addc (8|M0)              r36.0<1>:ud   r31.0<1;1,0>:ud   0x10:ud              {AccWrEn,Compacted,I@3}
        add (8|M0)               r28.1<2>:ud   r27.0<1;1,0>:ud   r22.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r37.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r33.0<2>:d    r31.0<1;1,0>:d                  
        mov (8|M0)               r28.0<2>:d    r26.0<1;1,0>:d                  
        mov (8|M0)               r33.1<2>:d    r32.0<1;1,0>:d                   {I@6}
        add (8|M0)               r38.1<2>:ud   r37.0<1;1,0>:ud   r32.0<1;1,0>:ud  {Compacted,I@4}
        mov (8|M0)               r38.0<2>:d    r36.0<1;1,0>:d                  
        send.ugm (8|M0)          r25      r23     null:0  0x0            0x04100B80           {$1} // wr:2+0, rd:1; load.ugm.d16u32.a64
        send.ugm (8|M0)          r30      r28     null:0  0x0            0x04100B80           {A@4,$2} // wr:2+0, rd:1; load.ugm.d16u32.a64
        send.ugm (8|M0)          r35      r33     null:0  0x0            0x04100B80           {A@3,$3} // wr:2+0, rd:1; load.ugm.d16u32.a64
        send.ugm (8|M0)          r40      r38     null:0  0x0            0x04100B80           {A@1,$4} // wr:2+0, rd:1; load.ugm.d16u32.a64
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               r14.0<1>:d    r2.7<0;1,0>:d     r16.0<1;1,0>:d   {Compacted}
        add3 (8|M0)              r15.0<1>:d    r2.7<0;0>:d       r16.0<1;0>:d      32:w              
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.0<1;1,0>:ud    0x7F0:uw             
        send.ugm (8|M0)          r18      r14     null:0  a0.0        0x22100500           {ExBSO,A@3,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r19      r15     null:0  a0.0        0x22100500           {ExBSO,A@2,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mov (8|M0)               acc0.0<1>:d   r25.0<2;1,0>:uw                  {$1.dst}
        mov (8|M0)               acc2.0<1>:d   r30.0<2;1,0>:uw                  {$2.dst}
        mov (8|M0)               r45.0<1>:d    r35.0<2;1,0>:uw                  {$3.dst}
        mov (8|M0)               r56.0<1>:d    r40.0<2;1,0>:uw                  {$4.dst}
        shl (8|M0)               r41.0<1>:d    acc0.0<1;1,0>:d   16:w              
        shl (8|M0)               r44.0<1>:d    acc2.0<1;1,0>:d   16:w              
        shl (8|M0)               r45.0<1>:d    r45.0<1;1,0>:d    16:w               {Compacted,I@4}
        shl (8|M0)               r56.0<1>:d    r56.0<1;1,0>:d    16:w               {Compacted,I@4}
        sync.nop                             null                             {Compacted,$5.dst}
        mad (8|M0)               r13.0<1>:f    r13.0<1;0>:f      r18.0<1;0>:f      r41.0<1>:f       {Compacted,A@1}
        mad (8|M0)               r11.0<1>:f    r11.0<1;0>:f      r18.0<1;0>:f      r45.0<1>:f       {Compacted,I@2}
        mad (8|M0)               r12.0<1>:f    r12.0<1;0>:f      r19.0<1;0>:f      r44.0<1>:f       {Compacted,$6.dst}
        mad (8|M0)               r10.0<1>:f    r10.0<1;0>:f      r19.0<1;0>:f      r56.0<1>:f       {Compacted,I@1}
(~f1.0) goto (8|M0)                          L1024                  L1024                
L1000:
        add (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     16:w               {Compacted}
(W)     jmpi                                 L456                                
L1024:
        join (8|M0)                          L1480                                
L1040:
(W)     mov (8|M0)               r42.0<1>:ud   0x0:ud                             
(W)     mov (8|M0)               r46.0<1>:ud   0x0:ud                             
        add (8|M0)               r42.0<1>:f    r13.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,A@2}
        add (8|M0)               r46.0<1>:f    r11.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,A@1}
(W)     mov (4|M0)               r54.0<1>:ud   r42.4<1;1,0>:ud                  {F@2}
(W)     mov (4|M0)               r55.0<1>:ud   r46.4<1;1,0>:ud                  {F@1}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r4.0<1;1,0>:w     0:w              
(W)     add (4|M0)               r43.0<1>:f    r42.0<1;1,0>:f    r54.0<1;1,0>:f   {I@3}
(W)     add (4|M0)               r47.0<1>:f    r46.0<1;1,0>:f    r55.0<1;1,0>:f   {I@2}
(W)     add (1|M0)               r6.4<1>:f     r43.0<0;1,0>:f    r43.2<0;1,0>:f   {F@2}
(W)     add (1|M0)               r6.5<1>:f     r43.1<0;1,0>:f    r43.3<0;1,0>:f  
(W)     add (1|M0)               r6.6<1>:f     r47.0<0;1,0>:f    r47.2<0;1,0>:f   {F@3}
(W)     add (1|M0)               r6.7<1>:f     r47.1<0;1,0>:f    r47.3<0;1,0>:f  
(W)     add (1|M0)               r53.0<1>:f    r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@3}
(W)     add (1|M0)               r53.1<1>:f    r6.6<0;1,0>:f     r6.7<0;1,0>:f    {F@2}
(~f0.0) goto (8|M0)                          L1480                  L1480                
L1280:
(f1.1)  goto (8|M0)                          L1408                  L1408                
L1296:
(W)     shl (1|M0)               r7.1<1>:d     r2.6<0;1,0>:d     10:w              
(W)     shl (1|M0)               r7.2<1>:d     r2.5<0;1,0>:d     2:w              
(W)     mov (2|M0)               r48.0<1>:f    r53.0<1;1,0>:f                   {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r49.0<1>:ud   r7.1<0;1,0>:d     r7.2<0;1,0>:d    {I@2}
(W)     mov (2|M0)               r50.0<1>:f    r48.0<1;1,0>:f                   {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r49     r50:1   a0.0        0x22009504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
        goto (8|M0)                          L1408                  L1480                
L1408:
        join (8|M0)                          L1480                                
L1424:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r51.0<1>:ud   r2.6<0;1,0>:d     6:w              
(W)     mov (1|M0)               r52.0<1>:f    r53.0<0;1,0>:f                   {Compacted}
(W)     send.ugm (1|M0)          null     r51     r52:1   a0.0        0x22008504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L1480:
        join (8|M0)                          L1496                                
L1496:
(W)     mov (8|M0)               r127.0<1>:f   r3.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L1520:
(W)     mov (16|M0)              null<1>:ud    0x7146E4BB:ud                             
(W)     mov (16|M0)              null<1>:ud    0xB2A3BAF3:ud                             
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
