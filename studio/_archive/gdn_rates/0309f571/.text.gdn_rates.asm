L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r3.0<1>:ud    r0.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.3<1>:d     r3.1<0;1,0>:d     3:w               {A@1}
        mov (8|M0)               r5.8<1>:w     0x76543210:v
        add (8|M0)               r4.0<1>:d     r2.3<0;1,0>:d     r5.8<1;1,0>:w    {I@1}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r4.0<1;1,0>:ud    r2.2<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L984                  L984
L192:
(W)     addc (1|M0)              r5.0<1>:ud    r2.0<0;1,0>:ud    0x4:ud              {AccWrEn}
(W)     shl (1|M0)               r2.4<1>:d     r3.6<0;1,0>:d     4:w
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r5.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r8.1<2>:ud    r6.0<0;1,0>:ud    r2.1<0;1,0>:ud   {I@1}
(W)     add (1|M0)               r2.5<1>:d     r3.8<0;1,0>:ub    r2.4<0;1,0>:d
(W)     send.ugm (1|M0)          r7       r8      null:0  0x0            0x02108580           {A@1,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        sync.nop                             null                             {Compacted,$1.dst}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r2.5<0;1,0>:ud    r7.0<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L984                  L984
L328:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.5<0;1,0>:ud    r2.4<0;1,0>:uw
(W)     mach (1|M0)              r10.0<1>:ud   r2.5<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
        shl (8|M0)               r20.0<1>:d    r4.0<1;1,0>:d     2:w               {Compacted}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        shr (8|M0)               r21.0<1>:ud   r4.0<1;1,0>:ud    30:w
        addc (8|M0)              r11.0<1>:ud   r9.0<0;1,0>:ud    r4.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        shl (8|M0)               r13.0<1>:d    r11.0<1;1,0>:d    2:w               {Compacted,I@1}
        add (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud  r10.0<0;1,0>:ud
        addc (8|M0)              r15.0<1>:ud   r13.0<1;1,0>:ud   r1.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        shr (8|M0)               r11.0<1>:ud   r11.0<1;1,0>:ud   30:w
        shl (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r22.0<1>:ud   r20.0<1;1,0>:ud   r1.4<0;1,0>:ud   {AccWrEn,Compacted}
        or (8|M0)                r14.0<1>:d    r12.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@3}
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r17.1<2>:ud   r16.0<1;0>:ud     r14.0<1;0>:ud     r1.1<0>:ud       {I@2}
        mov (8|M0)               r17.0<2>:d    r15.0<1;1,0>:d
        add3 (8|M0)              r23.1<2>:ud   r26.0<1;0>:ud     r21.0<1;0>:ud     r1.5<0>:ud       {I@3}
        mov (8|M0)               r23.0<2>:d    r22.0<1;1,0>:d
        send.ugm (8|M0)          r19      r17     null:0  0x0            0x04100580           {A@3,$2} // wr:2+0, rd:1; load.ugm.d32.a64
        send.ugm (8|M0)          r25      r23     null:0  0x0            0x04100580           {A@1,$3} // wr:2+0, rd:1; load.ugm.d32.a64
        addc (8|M0)              r27.0<1>:ud   r13.0<1;1,0>:ud   r1.2<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r28.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r29.1<2>:ud   r28.0<1;0>:ud     r14.0<1;0>:ud     r1.3<0>:ud       {I@1}
        mov (8|M0)               r29.0<2>:d    r27.0<1;1,0>:d
        send.ugm (8|M0)          r31      r29     null:0  0x0            0x04100580           {A@1,$4} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$3.dst}
        add (8|M0)               r32.0<1>:f    r19.0<1;1,0>:f    r25.0<1;1,0>:f   {Compacted,$2.dst}
        cmp (8|M0)    (gt)f1.0   null<1>:f     r32.0<1;1,0>:f    20.0:f               {F@1}
(f1.0)  goto (8|M0)                          L768                  L768
L696:
        mul (8|M0)               r33.0<1>:f    r32.0<1;1,0>:f    1.442695e+00:f
        math.exp (8|M0)          r34.0<1>:f    r33.0<1;1,0>:f                   {@1,$5}
        add (8|M0)               r34.0<1>:f    r34.0<1;1,0>:f    1.0:f               {Compacted,$5.dst}
        math.log (8|M0)          r35.0<1>:f    r34.0<1;1,0>:f                   {@1,$6}
        mul (8|M0)               r32.0<1>:f    r35.0<1;1,0>:f    6.931472e-01:f               {$6.dst}
L768:
        join (8|M0)                          L984
L784:
        addc (8|M0)              r37.0<1>:ud   r20.0<1;1,0>:ud   r1.6<0;1,0>:ud   {AccWrEn,Compacted}
        mul (8|M0)               r43.0<1>:f    r31.0<1;1,0>:f    -1.442695e+00:f               {$4.dst}
        mov (8|M0)               r38.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,F@1}
        math.exp (8|M0)          r44.0<1>:f    r43.0<1;1,0>:f                   {$7}
        add3 (8|M0)              r39.1<2>:ud   r38.0<1;0>:ud     r21.0<1;0>:ud     r1.7<0>:ud       {I@1}
        mov (8|M0)               r39.0<2>:d    r37.0<1;1,0>:d
        mul (8|M0)               acc0.0<1>:f   r32.0<1;1,0>:f    1.442695e+00:f
        send.ugm (8|M0)          r41      r39     null:0  0x0            0x04100580           {A@1,$8} // wr:2+0, rd:1; load.ugm.d32.a64
        add (8|M0)               r44.0<1>:f    r44.0<1;1,0>:f    1.0:f               {Compacted,$7.dst}
        math.inv (8|M0)          r44.0<1>:f    r44.0<1;1,0>:f                   {@1,$9}
        mul (8|M0)               r36.0<1>:f    acc0.0<1;1,0>:f   r41.0<1;1,0>:f   {Compacted,$8.dst}
        math.exp (8|M0)          r42.0<1>:f    r36.0<1;1,0>:f                   {@1,$10}
        send.ugm (8|M0)          null     r17     r42:1   0x0            0x04000584           {$10} // wr:2+1, rd:0; store.ugm.d32.a64
        send.ugm (8|M0)          null     r29     r44:1   0x0            0x04000584           {$9} // wr:2+1, rd:0; store.ugm.d32.a64
L984:
        join (8|M0)                          L1000
L1000:
(W)     mov (8|M0)               r127.0<1>:f   r3.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L1024:
(W)     mov (16|M0)              null<1>:ud    0x7B3D9E40:ud
(W)     mov (16|M0)              null<1>:ud    0x4F092541:ud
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
