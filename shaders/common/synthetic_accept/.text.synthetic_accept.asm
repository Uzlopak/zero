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
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     3:w               {Compacted,A@1}
        add3 (8|M0)              r6.0<1>:d     r3.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@1}
        sync.nop                             null                             {Compacted,$2.dst}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r6.0<1;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L1296                  L1296
L368:
        add (8|M0)               r7.0<1>:d     r6.0<1;1,0>:d     r5.1<0;1,0>:d    {Compacted}
(W)     mov (2|M0)               r13.0<1>:ud   r4.4<1;1,0>:ud
        shr (8|M0)               r8.0<1>:ud    r7.0<1;1,0>:ud    16:w               {I@2}
(W)     send.ugm (1|M0)          r12      r13     null:0  0x0            0x0210B580           {A@2,$3} // wr:1+0, rd:1; load.ugm.d32x4t.a64
        xor (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     r7.0<1;1,0>:d    {Compacted,I@1}
(W)     mov (1|M0)               r3.2<1>:hf    -qnan(0x1FF):hf
(W)     mul (8|M0)               acc0.0<1>:d   r8.0<1;1,0>:d     0x352D:uw              {I@1}
        mach (8|M0)              r8.0<1>:d     r8.0<1;1,0>:d     2146121005:d
        shl (8|M0)               r27.0<1>:d    r6.0<1;1,0>:d     3:w               {Compacted}
        shr (8|M0)               r9.0<1>:ud    r8.0<1;1,0>:ud    15:w               {I@2}
        shr (8|M0)               r30.0<1>:ud   r6.0<1;1,0>:ud    29:w
        xor (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     r8.0<1;1,0>:d    {Compacted,I@2}
(W)     mul (8|M0)               acc0.0<1>:d   r9.0<1;1,0>:d     0xA68B:uw              {I@1}
        mach (8|M0)              r9.0<1>:d     r9.0<1;1,0>:d     -2073254261:d
(W)     addc (1|M0)              r14.0<1>:ud   r4.4<0;1,0>:ud    0x10:ud              {AccWrEn}
        shr (8|M0)               acc2.0<1>:ud  r9.0<1;1,0>:ud    16:w               {I@2}
(W)     mov (1|M0)               r15.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r16.0<2>:f    r14.0<0;1,0>:f                   {Compacted,I@3}
(W)     add (1|M0)               r16.1<2>:ud   r15.0<0;1,0>:ud   r4.5<0;1,0>:ud   {I@1}
        bfn.0x96 (8|M0)          r9.0<1>:ud    acc2.0<1;0>:ud    r5.2<0;0>:ud      r9.0<1>:ud       // s0^s1^s2
(W)     send.ugm (1|M0)          r17      r16     null:0  0x0            0x0210A580           {A@1,$4} // wr:1+0, rd:1; load.ugm.d32x3t.a64
        shr (8|M0)               r11.0<1>:ud   r9.0<1;1,0>:ud    8:w               {I@1}
        addc (8|M0)              r28.0<1>:ud   r27.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r32.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r33.1<2>:ud   r32.0<1;0>:ud     r30.0<1;0>:ud     r4.7<0>:ud       {I@1}
        mov (8|M0)               r33.0<2>:d    r28.0<1;1,0>:d
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r11.0<1;1,0>:ud   r12.1<0;1,0>:ud  {$3.dst}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r11.0<1;1,0>:ud   r12.0<0;1,0>:ud
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r11.0<1;1,0>:ud   r12.2<0;1,0>:ud
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r11.0<1;1,0>:ud   r12.3<0;1,0>:ud
(f0.0)  sel (8|M0)               r19.0<2>:b    r3.2<0;1,0>:w     0:w
(f1.1)  sel (8|M0)               r18.0<2>:b    r3.2<0;1,0>:w     0:w
        mov (8|M0)               r3.8<1>:w     -r19.0<2;1,0>:b                  {I@2}
(f1.0)  sel (8|M0)               r21.0<2>:b    r3.2<0;1,0>:w     0:w
(f0.1)  sel (8|M0)               r22.0<2>:b    r3.2<0;1,0>:w     0:w
        add (8|M0)               r20.0<2>:b    -r18.0<2;1,0>:b   r3.8<1;1,0>:w    {I@3}
        mov (8|M0)               r5.8<1>:w     -r21.0<2;1,0>:b                  {I@3}
        mov (8|M0)               r12.8<1>:w    -r22.0<2;1,0>:b                  {I@3}
        add (8|M0)               r20.0<2>:b    r20.0<2;1,0>:b    r5.8<1;1,0>:w    {I@2}
        add (8|M0)               r20.0<2>:b    r20.0<2;1,0>:b    r12.8<1;1,0>:w   {I@1}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r11.0<1;1,0>:ud   r17.0<0;1,0>:ud  {$4.dst}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r11.0<1;1,0>:ud   r17.1<0;1,0>:ud
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r11.0<1;1,0>:ud   r17.2<0;1,0>:ud
(f1.1)  sel (8|M0)               r23.0<2>:b    r3.2<0;1,0>:w     0:w
(f1.0)  sel (8|M0)               r24.0<2>:b    r3.2<0;1,0>:w     0:w
        mov (8|M0)               r13.8<1>:w    -r23.0<2;1,0>:b                  {I@2}
(f0.1)  sel (8|M0)               r25.0<2>:b    r3.2<0;1,0>:w     0:w
        mov (8|M0)               r14.8<1>:w    -r24.0<2;1,0>:b                  {I@3}
        add (8|M0)               r20.0<2>:b    r20.0<2;1,0>:b    r13.8<1;1,0>:w   {I@3}
        mov (8|M0)               r15.8<1>:w    -r25.0<2;1,0>:b                  {I@3}
        add (8|M0)               r20.0<2>:b    r20.0<2;1,0>:b    r14.8<1;1,0>:w   {I@2}
        add (8|M0)               r20.0<2>:b    r20.0<2;1,0>:b    r15.8<1;1,0>:w   {I@1}
        cmp (8|M0)    (ne)f0.0   r26.0<2>:b    r20.0<2;1,0>:b    0:w               {I@1}
        sel (8|M0)    (lt)f0.0   r36.0<4>:ub   r20.0<2;1,0>:ub   0x4:uw
        sel (8|M0)    (lt)f0.0   r36.1<4>:ub   r20.0<2;1,0>:ub   0x5:uw
        sel (8|M0)    (lt)f0.0   r36.2<4>:ub   r20.0<2;1,0>:ub   0x6:uw
        mov (8|M0)               r35.1<4>:b    -r26.0<2;1,0>:b                  {I@4}
        sel (8|M0)    (lt)f0.0   r36.3<4>:ub   r20.0<2;1,0>:ub   0x7:uw
        sel (8|M0)    (lt)f0.0   r35.2<4>:ub   r20.0<2;1,0>:ub   0x2:uw
        sel (8|M0)    (lt)f0.0   r35.3<4>:ub   r20.0<2;1,0>:ub   0x3:uw
        mov (8|M0)               r35.0<4>:b    0:w
        send.ugm (8|M0)          null     r33     r35:2   0x0            0x04001584           {A@1,$5} // wr:2+2, rd:0; store.ugm.d32x2.a64
L1296:
        join (8|M0)                          L1312
L1312:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L1336:
(W)     mov (16|M0)              null<1>:ud    0x49673387:ud
(W)     mov (16|M0)              null<1>:ud    0xD7F52418:ud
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
