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
(W)     cmp (1|M0)    (lt)f0.1   null<1>:ud    r2.1<0;1,0>:ud    r5.0<0;1,0>:ud   {A@1}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r5.2<0;1,0>:d     2:w
(W&~f0.1) cmp (1|M0)  (ne)f0.1   null<1>:d     r5.2<0;1,0>:d     0:w
(W&~f0.1) sel (1|M0)             r3.0<1>:d     r5.1<0;1,0>:d     0:w               {$1.dst}
(W)     add (1|M0)               r3.1<1>:d     r2.1<0;1,0>:d     r3.0<0;1,0>:d    {Compacted,I@1}
(W&f1.0) sel (1|M0)              r3.2<1>:d     r5.0<0;1,0>:d     r3.1<0;1,0>:d    {I@1}
(W)     cmp (8|M0)    (ge)f0.0   null<1>:ud    r3.2<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(W)     add (1|M0)               r3.3<1>:d     r3.2<0;1,0>:d     -r5.0<0;1,0>:d
(W&f0.0) cmp (8|M0)   (eq)f0.0   null<1>:d     r5.2<0;1,0>:d     1:w
(W&f0.0) cmp (8|M0)   (lt)f0.0   null<1>:ud    r3.3<0;1,0>:ud    r5.1<0;1,0>:ud   {I@2}
(~f0.0) goto (8|M0)                          L592                  L592
L472:
(W)     shl (1|M0)               r3.4<1>:d     r3.3<0;1,0>:d     9:w
(W)     shl (1|M0)               r3.5<1>:d     r3.4<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r4.0<1>:ud    r3.4<0;1,0>:ud    30:w
(W)     addc (1|M0)              r6.0<1>:ud    r4.4<0;1,0>:ud    r3.5<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r3.6<2>:d     r6.0<0;1,0>:d                    {I@2}
(W)     add3 (1|M0)              r3.7<2>:ud    r7.0<0;0>:ud      r4.5<0;0>:ud      r4.0<0>:ud       {I@2}
        goto (8|M0)                          L592                  L856
L592:
        join (8|M0)                          L856
L608:
(f1.0)  goto (8|M0)                          L704                  L704
L624:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r8.0<1>:ud    r3.1<0;1,0>:d     2:w
(W)     send.ugm (1|M0)          r9       r8      null:0  a0.0        0x22108500           {ExBSO,A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mov (1|M0)               r4.1<1>:d     r9.0<0;1,0>:d                    {$3.dst}
        goto (8|M0)                          L704                  L736
L704:
        join (8|M0)                          L736
L720:
(W)     mov (1|M0)               r4.1<1>:d     r5.3<0;1,0>:d
L736:
        join (8|M0)                          L856
L752:
(W)     shl (1|M0)               r4.6<1>:d     r4.1<0;1,0>:d     9:w               {I@2}
(W)     shl (1|M0)               r4.7<1>:d     r4.6<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r5.6<1>:ud    r4.6<0;1,0>:ud    30:w
(W)     addc (1|M0)              r10.0<1>:ud   r4.2<0;1,0>:ud    r4.7<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r3.6<2>:d     r10.0<0;1,0>:d                   {I@2}
(W)     add3 (1|M0)              r3.7<2>:ud    r11.0<0;0>:ud     r4.3<0;0>:ud      r5.6<0>:ud       {I@2}
L856:
        join (8|M0)                          L872
L872:
        mov (8|M0)               r12.0<1>:d    r1.0<1;1,0>:uw
(W)     shl (1|M0)               r5.7<1>:d     r3.2<0;1,0>:d     11:w
        shl (8|M0)               r13.0<1>:d    r12.0<1;1,0>:d    4:w               {Compacted,I@2}
        shr (8|M0)               r12.0<1>:ud   r12.0<1;1,0>:ud   28:w
        addc (8|M0)              r14.0<1>:ud   r13.0<1;1,0>:ud   r3.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
        add3 (8|M0)              r15.1<2>:ud   r18.0<1;0>:ud     r12.0<1;0>:ud     r3.7<0>:ud       {I@1}
        mov (8|M0)               r15.0<2>:d    r14.0<1;1,0>:d
        add (8|M0)               r17.0<1>:d    r5.7<0;1,0>:d     r13.0<1;1,0>:d   {Compacted}
        send.ugm (8|M0)          r19      r15     null:0  0x0            0x04403580           {A@2,$4} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          null     r17     r19:4   a0.0        0x22003504           {ExBSO,A@1,$4} // wr:1+4, rd:0; store.ugm.d32x4.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,F@1}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT} // wr:1+0, rd:0; end of thread
L1064:
(W)     mov (16|M0)              null<1>:ud    0xC9BDC9E9:ud
(W)     mov (16|M0)              null<1>:ud    0x65A56D10:ud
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
