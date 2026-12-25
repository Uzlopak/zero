L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r4.0<1>:ud    r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r3.2<1>:d     r4.1<0;1,0>:d     3:w               {A@1}
(W)     add (1|M0)               r3.3<1>:d     r3.2<0;1,0>:d     8:w               {I@1}
(W)     sel (1|M0)    (lt)f0.0   r3.4<1>:ud    r1.6<0;1,0>:ud    r3.3<0;1,0>:ud   {I@1}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r3.2<0;1,0>:ud    r3.4<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L2040                  L2040                
L192:
(W)     cmp (1|M0)    (eq)f0.0   r3.5<1>:d     r2.4<0;1,0>:d     3:w              
(W)     add (1|M0)               r7.0<1>:d     r4.6<0;1,0>:d     1:w               {Compacted}
(W)     shl (1|M0)               r7.1<1>:d     r2.3<0;1,0>:d     4:w              
(W)     add (1|M0)               r7.4<1>:d     r2.4<0;1,0>:d     -1:w              
(W)     shr (1|M0)               r3.6<1>:ud    r4.6<0;1,0>:ud    -r3.5<0;1,0>:d   {I@4}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r2.3<0;1,0>:d     0:w              
(W)     add (1|M0)               r3.7<1>:d     r3.6<0;1,0>:d     1:w               {I@2}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r2.4<0;1,0>:d     2:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r3.7<0;1,0>:ud    r1.14<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r6.0<1>:ud    r3.7<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r7.2<1>:f     r7.1<0;1,0>:ud                  
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r7.0<0;1,0>:d     r2.2<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r8.0<1>:d     r7.0<0;1,0>:d     r2.1<0;1,0>:d    {Compacted}
(W)     addc (1|M0)              r9.0<1>:ud    r5.0<0;1,0>:ud    0x1:ud              {AccWrEn,I@3}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r7.4<0;1,0>:ud    0x2:uw             
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r7.3<1>:ud    r10.0<0;1,0>:ud   r6.0<0;1,0>:ud   {Compacted,I@1}
L432:
(W)     shr (1|M0)               r7.5<1>:ud    r3.2<0;1,0>:ud    -r3.5<0;1,0>:d  
(W)     mov (1|M0)               r32.2<1>:hf   0.0:hf                             
        sync.nop                             null                             {Compacted,$2.dst}
(W)     addc (1|M0)              r11.0<1>:ud   r7.5<0;1,0>:ud    r9.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r7.6<1>:ud    r14.0<0;0>:ud     r32.2<0;0>:uw     r7.3<0>:ud       {A@1}
(f0.0)  goto (8|M0)                          L552                  L552                
L528:
(W)     mov (1|M0)               r7.7<1>:f     1.0:f                               {Compacted}
        goto (8|M0)                          L552                  L1280                
L552:
        join (8|M0)                          L1280                                
L568:
(f1.0)  goto (8|M0)                          L872                  L872                
L584:
(W)     mov (1|M0)               r8.1<1>:d     0:w                              
        mov (8|M0)               r15.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r18.0<1>:f    0.0:f                               {Compacted}
L616:
(W)     mul (1|M0)               acc0.0<1>:ud  r8.1<0;1,0>:ud    r2.0<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r13.0<1>:ud   r8.1<0;1,0>:ud    r2.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r8.1<1>:d     r8.1<0;1,0>:d     1:w               {Compacted}
(W)     add (1|M0)               r8.3<1>:d     r12.0<0;1,0>:d    r11.0<0;1,0>:d   {Compacted,I@2}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r8.1<0;1,0>:ud    r2.3<0;1,0>:ud   {I@2}
(W)     shl (1|M0)               r8.4<1>:d     r8.3<0;1,0>:d     6:w               {I@2}
(W)     mov (1|M0)               r8.2<1>:d     r13.0<0;1,0>:d                  
(W)     add (1|M0)               r19.0<1>:d    r2.5<0;1,0>:d     r8.4<0;1,0>:d    {I@2}
(W)     send.ugm (1|M0)          r16      r19     null:0  a0.0        0x2220C700           {ExBSO,A@1,$3} // wr:1+0, rd:2; load.ugm.d64x8t.a32.bss[a0.0]
        mov (8|M0)               r44.0<1>:ud   r16.0<2;1,0>:ud                  {$3.dst}
        mov (8|M0)               r52.0<1>:ud   r16.1<2;1,0>:ud                 
        mad (8|M0)               r18.0<1>:f    r18.0<1;0>:f      r44.0<1;0>:f      r44.0<1>:f       {Compacted,A@1}
        mad (8|M0)               r15.0<1>:f    r15.0<1;0>:f      r52.0<1;0>:f      r52.0<1>:f       {Compacted,I@1}
(f1.1)  goto.b (8|M0)                        L832                  L616                
L832:
        join (8|M0)                          L872                                
L848:
        add (8|M0)               r20.0<1>:f    r18.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,F@1}
        goto (8|M0)                          L872                  L896                
L872:
        join (8|M0)                          L896                                
L888:
        mov (8|M0)               r20.0<1>:f    0.0:f                               {Compacted}
L896:
        join (8|M0)                          L1280                                
L912:
(W)     and (1|M0)    (eq)f1.1   r9.1<1>:d     r7.2<0;1,0>:d     2139095040:d              
(W)     mov (1|M0)               r11.2<1>:ud   0x4F800000:ud                             
(W)     mov (8|M0)               r21.0<1>:ud   0x0:ud                             
        mov (8|M0)               r21.0<1>:ud   r20.0<1;1,0>:ud                  {F@1}
(W&f1.1) sel (1|M0)              r9.2<1>:f     r11.2<0;1,0>:f    1.0:f               {I@3}
(W)     cmp (1|M0)    (ge)f1.1   null<1>:ud    r9.1<0;1,0>:ud    0x64000000:ud              {F@1}
(W)     mov (4|M0)               r42.0<1>:ud   r21.4<1;1,0>:ud                  {I@2}
(W)     add (4|M0)               r22.0<1>:f    r21.0<1;1,0>:f    r42.0<1;1,0>:f   {I@1}
(W&~f1.1) sel (1|M0)             r9.3<1>:f     r9.2<0;1,0>:f     0x2F800000:f              
(W)     and (1|M0)    (eq)f1.1   null<1>:d     r7.2<0;1,0>:d     8388607:d               {F@1}
(W)     mul (1|M0)               r9.4<1>:f     r7.2<0;1,0>:f     r9.3<0;1,0>:f   
(W)     add (1|M0)               r8.6<1>:f     r22.0<0;1,0>:f    r22.2<0;1,0>:f  
(W)     add (1|M0)               r8.7<1>:f     r22.1<0;1,0>:f    r22.3<0;1,0>:f  
(W&~f1.1) cmp (1|M0)  (eq)f1.1   null<1>:d     r9.1<0;1,0>:d     0:w              
(W)     math.inv (1|M0)          r9.5<1>:f     r9.4<0;1,0>:f                    {@3,$4}
(W)     not (1|M0)               f1.1<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
(W)     add (1|M0)               r8.5<1>:f     r8.6<0;1,0>:f     r8.7<0;1,0>:f    {F@1}
        sync.nop                             null                             {Compacted,$4.dst}
(W)     mul (1|M0)               r9.6<1>:f     r9.5<0;1,0>:f     r8.5<0;1,0>:f    {F@1}
(W&f1.1) cmp (1|M0)   (eq)f1.1   null<1>:f     r8.5<0;1,0>:f     r7.2<0;1,0>:f    {I@1}
(W)     mul (1|M0)               r9.7<1>:f     r9.6<0;1,0>:f     r9.3<0;1,0>:f    {F@2}
(W&~f1.1) sel (1|M0)             r10.1<1>:f    r9.7<0;1,0>:f     1.0:f               {F@1}
(W)     add (1|M0)               r10.2<1>:f    r10.1<0;1,0>:f    1e-12:f               {F@1}
(W)     math.rsqt (1|M0)         r7.7<1>:f     r10.2<0;1,0>:f                   {@1,$2}
L1280:
        join (8|M0)                          L2040                                
L1296:
(f1.0)  goto (8|M0)                          L1976                  L1976                
L1312:
(W)     mov (1|M0)               r10.3<1>:d    0:w                              
L1328:
(W)     mul (1|M0)               acc0.0<1>:ud  r10.3<0;1,0>:ud   r2.0<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r24.0<1>:ud   r10.3<0;1,0>:ud   r2.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r23.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.4<1>:d    r24.0<0;1,0>:d                   {I@3}
(W)     add (1|M0)               r10.5<1>:d    r23.0<0;1,0>:d    r11.0<0;1,0>:d   {Compacted,I@2}
(W)     shl (1|M0)               r10.6<1>:d    r10.5<0;1,0>:d    6:w               {I@1}
(W)     add (1|M0)               r27.0<1>:d    r2.5<0;1,0>:d     r10.6<0;1,0>:d   {I@1}
(W)     send.ugm (1|M0)          r25      r27     null:0  a0.0        0x2220C700           {ExBSO,A@1,$5} // wr:1+0, rd:2; load.ugm.d64x8t.a32.bss[a0.0]
        mov (8|M0)               r28.0<1>:d    r25.0<2;1,0>:d                   {$5.dst}
        mov (8|M0)               r29.0<1>:d    r25.1<2;1,0>:d                  
(~f0.0) goto (8|M0)                          L1760                  L1760                
L1504:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r32.0<1>:d    r10.3<0;1,0>:d    6:w               {Compacted}
(W)     send.ugm (1|M0)          r30      r32     null:0  a0.0        0x2220C700           {ExBSO,A@1,$6} // wr:1+0, rd:2; load.ugm.d64x8t.a32.bss[a0.0]
        mov (8|M0)               r43.0<1>:ud   r30.0<2;1,0>:ud                  {$6.dst}
        mov (8|M0)               r45.0<1>:ud   r30.1<2;1,0>:ud                 
        sync.nop                             null                             {Compacted,$2.dst}
        mul (8|M0)               acc0.0<1>:f   r7.7<0;1,0>:f     r43.0<1;1,0>:f   {Compacted,I@2}
        mul (8|M0)               acc1.0<1>:f   r7.7<0;1,0>:f     r45.0<1;1,0>:f   {Compacted,I@1}
        mul (8|M0)               r28.0<1>:f    acc0.0<1;1,0>:f   r28.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r29.0<1>:f    acc1.0<1;1,0>:f   r29.0<1;1,0>:f   {Compacted}
(~f0.1) goto (8|M0)                          L1760                  L1760                
L1632:
        mul (8|M0)               r35.0<1>:f    r28.0<1;1,0>:f    -1.442695e+00:f               {F@2}
        mul (8|M0)               r37.0<1>:f    r29.0<1;1,0>:f    -1.442695e+00:f               {F@2}
        math.exp (8|M0)          r36.0<1>:f    r35.0<1;1,0>:f                   {@2,$7}
        math.exp (8|M0)          r38.0<1>:f    r37.0<1;1,0>:f                   {@1,$8}
        add (8|M0)               r36.0<1>:f    r36.0<1;1,0>:f    1.0:f               {Compacted,$7.dst}
        add (8|M0)               r38.0<1>:f    r38.0<1;1,0>:f    1.0:f               {Compacted,$8.dst}
        math.inv (8|M0)          r36.0<1>:f    r36.0<1;1,0>:f                   {@2,$9}
        math.inv (8|M0)          r38.0<1>:f    r38.0<1;1,0>:f                   {@1,$10}
        mul (8|M0)               r28.0<1>:f    r28.0<1;1,0>:f    r36.0<1;1,0>:f   {Compacted,$9.dst}
        mul (8|M0)               r29.0<1>:f    r29.0<1;1,0>:f    r38.0<1;1,0>:f   {Compacted,$10.dst}
L1760:
        join (8|M0)                          L1976                                
L1776:
(W)     mul (1|M0)               acc0.0<1>:d   r10.3<0;1,0>:d    r2.4<0;1,0>:uw  
(W)     mach (1|M0)              r40.0<1>:d    r10.3<0;1,0>:d    r2.2<0;1,0>:d   
(W)     add (1|M0)               r10.3<1>:d    r10.3<0;1,0>:d    1:w               {Compacted}
(W)     add3 (1|M0)              r10.7<1>:d    r8.0<0;0>:d       r3.2<0;0>:d       r40.0<0>:d       {I@2}
        mov (8|M0)               r46.0<2>:hf   r29.0<1;1,0>:f                   {F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r10.3<0;1,0>:ud   r2.3<0;1,0>:ud   {I@3}
(W)     shl (1|M0)               r11.1<1>:d    r10.7<0;1,0>:d    5:w               {I@3}
        mov (8|M0)               r39.0<2>:hf   r28.0<1;1,0>:f                   {$1.src}
(W)     add3 (1|M0)              r41.0<1>:d    r11.1<0;0>:d      r2.6<0;0>:d       32:w               {I@1}
        mov (8|M0)               r39.1<2>:uw   r46.0<2;1,0>:uw                  {A@1}
(W)     send.ugm (1|M0)          null     r41     r39:1   a0.0        0x2200B704           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(f1.1)  goto.b (8|M0)                        L1976                  L1328                
L1976:
        join (8|M0)                          L2040                                
L1992:
(W)     add (1|M0)               r3.2<1>:d     r3.2<0;1,0>:d     1:w              
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r3.2<0;1,0>:ud    r3.4<0;1,0>:ud   {I@1}
(f1.1)  goto.b (8|M0)                        L2040                  L432                
L2040:
        join (8|M0)                          L2056                                
L2056:
(W)     mov (8|M0)               r127.0<1>:f   r4.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L2080:
(W)     mov (16|M0)              null<1>:ud    0x31E4BB28:ud                             
(W)     mov (16|M0)              null<1>:ud    0xA9842C57:ud                             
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
