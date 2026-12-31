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
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mov (2|M0)               r6.0<1>:ud    r5.2<1;1,0>:ud                   {A@1}
(W)     send.ugm (1|M0)          r3       r6      null:0  0x0            0x02108580           {A@1,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     add (1|M0)               r3.1<1>:d     r3.0<0;1,0>:d     r2.6<0;1,0>:d    {$1.dst}
(W)     shl (1|M0)               r3.2<1>:d     r3.1<0;1,0>:d     4:w               {I@1}
(W)     shr (1|M0)               r3.3<1>:ud    r3.1<0;1,0>:ud    28:w
(W)     addc (1|M0)              r7.0<1>:ud    r3.2<0;1,0>:ud    r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     or (1|M0)                r10.0<2>:d    r7.0<0;1,0>:d     12:w               {I@2}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r3.3<0;0>:ud      r5.1<0>:ud       {I@2}
(W)     send.ugm (1|M0)          r9       r10     null:0  0x0            0x02108580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r9.0<0;1,0>:d     0:w               {$3.dst}
(f1.0)  goto (8|M0)                          L992                  L992
L488:
(W)     add (1|M0)               r3.5<1>:d     r9.0<0;1,0>:d     -1:w               {Compacted}
(W)     shl (1|M0)               r3.4<1>:d     r2.1<0;1,0>:d     7:w
        mov (8|M0)               r11.0<1>:d    r1.0<1;1,0>:uw
(W)     mul (1|M0)               acc0.0<1>:d   r3.5<0;1,0>:d     r5.8<0;1,0>:uw   {I@3}
        add (8|M0)               r11.0<1>:d    r3.4<0;1,0>:d     r11.0<1;1,0>:d   {Compacted,I@2}
(W)     mach (1|M0)              r12.0<1>:d    r3.5<0;1,0>:d     r5.4<0;1,0>:d
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r5.5<0;1,0>:d     0:w
        add3 (8|M0)              r14.0<1>:d    r12.0<0;0>:d      r11.0<1;0>:d      r4.0<0>:d        {I@2}
        shl (8|M0)               r13.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@1}
        shr (8|M0)               r14.0<1>:ud   r14.0<1;1,0>:ud   30:w
        addc (8|M0)              r15.0<1>:ud   r13.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        add3 (8|M0)              r16.0<1>:ud   acc0.0<1;0>:ud    r14.0<1;0>:ud     r4.7<0>:ud       {I@2}
(f0.1)  goto (8|M0)                          L992                  L992
L664:
        mov (8|M0)               r17.0<2>:d    r15.0<1;1,0>:d                   {I@3}
        mov (8|M0)               r17.1<2>:d    r16.0<1;1,0>:d                   {I@3}
(W)     mul (1|M0)               acc0.0<1>:d   r2.6<0;1,0>:d     r5.10<0;1,0>:uw
        send.ugm (8|M0)          r19      r17     null:0  0x0            0x04100580           {A@2,$4} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     mov (1|M0)               r3.6<1>:d     r4.4<0;1,0>:d
(W)     mov (1|M0)               r3.7<1>:d     r4.5<0;1,0>:d
(W)     mov (1|M0)               r4.3<1>:d     0:w
(W)     mach (1|M0)              r20.0<1>:d    r2.6<0;1,0>:d     r5.5<0;1,0>:d
// The loop's bound is compared from r27: r5.5 lies in r4.3's bank.
(W)     mov (1|M0)               r27.0<1>:ud   r5.5<0;1,0>:ud
L792:
(W)     add (1|M0)               r5.6<1>:d     r20.0<0;1,0>:d    r4.3<0;1,0>:d    {I@1}
(W)     add (1|M0)               r4.3<1>:d     r4.3<0;1,0>:d     1:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r5.6<0;1,0>:d     r5.8<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r21.0<1>:d    r5.6<0;1,0>:d     r5.4<0;1,0>:d
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r4.3<0;1,0>:ud    r27.0<0;1,0>:ud  {I@3}
        add3 (8|M0)              r24.0<1>:d    r21.0<0;0>:d      r11.0<1;0>:d      r4.0<0>:d        {I@2}
        shl (8|M0)               r22.0<1>:d    r24.0<1;1,0>:d    2:w               {Compacted,I@1}
        shr (8|M0)               r24.0<1>:ud   r24.0<1;1,0>:ud   30:w
        addc (8|M0)              r23.0<1>:ud   r22.0<1;1,0>:ud   r3.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r30.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
        add3 (8|M0)              r25.1<2>:ud   r30.0<1;0>:ud     r24.0<1;0>:ud     r3.7<0>:ud       {I@1}
        mov (8|M0)               r25.0<2>:d    r23.0<1;1,0>:d
        send.ugm (8|M0)          null     r25     r19:1   0x0            0x04000584           {A@1,$4} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.0)  goto.b (8|M0)                        L992                  L792
L992:
        join (8|M0)                          L1008
L1008:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L1032:
(W)     mov (16|M0)              null<1>:ud    0xF28FC590:ud
(W)     mov (16|M0)              null<1>:ud    0xBA022B92:ud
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
