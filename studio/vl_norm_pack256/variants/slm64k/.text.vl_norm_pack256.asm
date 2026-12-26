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
(W)     mov (8|M0)               r51.0<1>:ud   r0.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (8|M0)               r52.0<1>:w    0x76543210:v                               {A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     and (1|M0)               r2.0<1>:ud    sr0.0<0;1,0>:ud   16383:w               {A@1}
        mov (8|M0)               r53.0<1>:d    r1.0<1;1,0>:uw                   {A@1}
(W)     mul (1|M0)               r52.5<1>:d    r51.1<0;1,0>:d    1152:w               {I@5}
        shr (8|M0)               r55.0<1>:ud   r53.0<1;1,0>:ud   3:w               {I@2}
        and (8|M0)               r54.0<1>:d    r53.0<1;1,0>:d    7:w               {Compacted}
        shl (8|M0)               r56.0<1>:d    r55.0<1;1,0>:d    4:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        or (8|M0)                acc0.0<1>:d   r56.0<1;1,0>:d    r54.0<1;1,0>:d   {I@2}
(W)     and (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    63:w
        add (8|M0)               acc0.0<1>:d   r52.5<0;1,0>:d    acc0.0<1;1,0>:d
(W)     asr (1|M0)               r6.0<1>:ud    r2.0<0;1,0>:ud    1:w
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w
(W)     mov (1|M0)               r7.0<1>:d     -64:w
        send.ugm (8|M0)          r57      r4      null:0  a0.0        0x22100500           {ExBSO,A@2,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        or (8|M0)                r4.0<1>:d     r4.0<1;1,0>:d     32:w               {Compacted,$3.src}
(W)     bfn.0xF8 (1|M0)          r2.0<1>:ud    r6.0<0;0>:ud      r7.0<0;0>:ud      r5.7<0>:ud       {I@2} // s0&s1|s2
        send.ugm (8|M0)          r58      r4      null:0  a0.0        0x22100500           {ExBSO,A@2,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               r11.0<1>:d    -8:w
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r1.0<1;1,0>:uw    0x40:uw
(W)     and (1|M0)               r8.0<1>:ud    r2.0<0;1,0>:ud    7:w               {I@3}
(W)     asr (1|M0)               r9.0<1>:ud    r2.0<0;1,0>:ud    1:w
(W)     bfn.0xF8 (1|M0)          r2.0<1>:ud    r9.0<0;0>:ud      r11.0<0;0>:ud     r8.0<0>:ud       {I@1} // s0&s1|s2
(W)     mov (1|M0)               r52.4<1>:ud   r2.0<0;1,0>:ud                   {I@1}
        mul (8|M0)               r59.0<1>:f    r57.0<1;1,0>:f    r57.0<1;1,0>:f   {Compacted,$3.dst}
        mul (8|M0)               r60.0<1>:f    r58.0<1;1,0>:f    r58.0<1;1,0>:f   {Compacted,$4.dst}
(~f1.0) goto (8|M0)                          L840                  L840
L696:
        bfn.0xFE (8|M0)          r2.0<1>:ud    r56.0<1;0>:ud     r54.0<1;0>:ud     r52.5<0>:ud      // s0|s1|s2
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        shl (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$1.dst}
        add (8|M0)               r3.0<1>:d     r2.0<1;1,0>:d     4096:w               {I@1}
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     4128:w
        send.ugm (8|M0)          r4       r3      null:0  a0.0        0x22100500           {ExBSO,A@2,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@1,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r57.0<1>:f    r57.0<1;1,0>:f    r4.0<1;1,0>:f    {Compacted,$5.dst}
        mad (8|M0)               r59.0<1>:f    r59.0<1;0>:f      r4.0<1;0>:f       r4.0<1>:f        {Compacted,F@3}
        add (8|M0)               r58.0<1>:f    r58.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted,$6.dst}
        mad (8|M0)               r60.0<1>:f    r60.0<1;0>:f      r6.0<1;0>:f       r6.0<1>:f        {Compacted,F@4}
L840:
        join (8|M0)                          L856
L856:
        add (8|M0)               r2.0<1>:f     r57.0<1;1,0>:f    r58.0<1;1,0>:f   {Compacted,F@2}
        sync.nop                             null                             {Compacted,$1.dst}
        add (8|M0)               r3.0<1>:f     r59.0<1;1,0>:f    r60.0<1;1,0>:f   {Compacted,F@2}
(W)     mov (4|M0)               r4.0<1>:ud    r2.4<1;1,0>:ud                   {F@2}
(W)     mov (4|M0)               r4.4<1>:ud    r2.0<1;1,0>:ud
(W)     mov (4|M0)               r6.0<1>:ud    r3.4<1;1,0>:ud                   {F@1}
(W)     mov (4|M0)               r6.4<1>:ud    r3.0<1;1,0>:ud
        add (8|M0)               r2.0<1>:f     r2.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,A@3}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     r6.0<1;1,0>:f    {Compacted,A@1}
(W)     mov (2|M0)               r7.0<4>:ud    r2.2<4;1,0>:ud                   {F@2}
(W)     mov (2|M0)               r7.2<4>:ud    r2.0<4;1,0>:ud
(W)     mov (2|M0)               r8.0<4>:ud    r3.2<4;1,0>:ud                   {F@1}
(W)     mov (2|M0)               r7.1<4>:ud    r2.3<4;1,0>:ud
(W)     mov (2|M0)               r8.2<4>:ud    r3.0<4;1,0>:ud
(W)     mov (2|M0)               r7.3<4>:ud    r2.1<4;1,0>:ud
(W)     mov (2|M0)               r8.1<4>:ud    r3.3<4;1,0>:ud
(W)     mov (2|M0)               r8.3<4>:ud    r3.1<4;1,0>:ud
        cmp (8|M0)    (eq)f0.0   null<1>:d     r54.0<1;1,0>:d    0:w               {Compacted}
        add (8|M0)               r61.0<1>:f    r2.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,A@4}
        add (8|M0)               r62.0<1>:f    r3.0<1;1,0>:f     r8.0<1;1,0>:f    {Compacted,I@2}
(W)     mov (4|M0)               r9.0<2>:ud    r61.1<2;1,0>:ud                  {F@2}
(W)     mov (4|M0)               r9.1<2>:ud    r61.0<2;1,0>:ud
(W)     mov (4|M0)               r10.0<2>:ud   r62.1<2;1,0>:ud                  {F@1}
(W)     mov (4|M0)               r10.1<2>:ud   r62.0<2;1,0>:ud
(W)     mov (8|M0)               r63.0<1>:f    r9.0<1;1,0>:f                    {Compacted,A@3}
(W)     mov (8|M0)               r64.0<1>:f    r10.0<1;1,0>:f                   {Compacted,A@1}
(~f0.0) goto (8|M0)                          L1256                  L1256
L1208:
        add (8|M0)               r2.0<1>:f     r61.0<1;1,0>:f    r63.0<1;1,0>:f   {Compacted,F@2}
        add (8|M0)               r3.0<1>:f     r62.0<1;1,0>:f    r64.0<1;1,0>:f   {Compacted,F@2}
        mov (8|M0)               r4.0<1>:ud    r1.0<1;1,0>:uw
        send.slm (8|M0)          null     r4      r2:2    0x0            0x02001504           {A@1,$7} // wr:1+2, rd:0; store.slm.d32x2.a32
L1256:
        join (8|M0)                          L1272
L1272:
        add (8|M0)               r65.0<1>:d    r55.0<1;1,0>:d    32:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$7.src}
        shl (8|M0)               r2.0<1>:d     r65.0<1;1,0>:d    4:w               {Compacted,I@2}
        or (8|M0)                acc0.0<1>:d   r2.0<1;1,0>:d     r54.0<1;1,0>:d   {I@1}
        add (8|M0)               acc0.0<1>:d   r52.5<0;1,0>:d    acc0.0<1;1,0>:d
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w
        send.ugm (8|M0)          r3       r2      null:0  a0.0        0x22100500           {ExBSO,A@1,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     32:w               {Compacted,$8.src}
        send.ugm (8|M0)          r4       r2      null:0  a0.0        0x22100500           {ExBSO,A@1,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r8.0<1>:f     r4.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,$9.dst}
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,$8.dst}
        // Round both squares before the XOR-8 sum, as in the two-SIMD8 reference.
        mul (8|M0) r3.0<1>:f r3.0<1;1,0>:f r3.0<1;1,0>:f
        add (8|M0) r8.0<1>:f r8.0<1;1,0>:f r3.0<1;1,0>:f {F@1}
(W)     mov (4|M0)               r10.0<1>:ud   r9.4<1;1,0>:ud                   {F@2}
(W)     mov (4|M0)               r10.4<1>:ud   r9.0<1;1,0>:ud
(W)     mov (4|M0)               r11.0<1>:ud   r8.4<1;1,0>:ud                   {F@1}
(W)     mov (4|M0)               r11.4<1>:ud   r8.0<1;1,0>:ud
        add (8|M0)               r9.0<1>:f     r9.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,A@3}
        add (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     r11.0<1;1,0>:f   {Compacted,A@1}
(W)     mov (2|M0)               r12.0<4>:ud   r9.2<4;1,0>:ud                   {F@2}
(W)     mov (2|M0)               r12.2<4>:ud   r9.0<4;1,0>:ud
(W)     mov (2|M0)               r13.0<4>:ud   r8.2<4;1,0>:ud                   {F@1}
(W)     mov (2|M0)               r12.1<4>:ud   r9.3<4;1,0>:ud
(W)     mov (2|M0)               r13.2<4>:ud   r8.0<4;1,0>:ud
(W)     mov (2|M0)               r12.3<4>:ud   r9.1<4;1,0>:ud
(W)     mov (2|M0)               r13.1<4>:ud   r8.3<4;1,0>:ud
(W)     mov (2|M0)               r13.3<4>:ud   r8.1<4;1,0>:ud
        add (8|M0)               r66.0<1>:f    r9.0<1;1,0>:f     r12.0<1;1,0>:f   {Compacted,A@3}
        add (8|M0)               r67.0<1>:f    r8.0<1;1,0>:f     r13.0<1;1,0>:f   {Compacted,I@1}
(W)     mov (4|M0)               r14.0<2>:ud   r66.1<2;1,0>:ud                  {F@2}
(W)     mov (4|M0)               r14.1<2>:ud   r66.0<2;1,0>:ud
(W)     mov (4|M0)               r15.0<2>:ud   r67.1<2;1,0>:ud                  {F@1}
(W)     mov (4|M0)               r15.1<2>:ud   r67.0<2;1,0>:ud
(W)     mov (8|M0)               r68.0<1>:f    r14.0<1;1,0>:f                   {Compacted,A@3}
(W)     mov (8|M0)               r69.0<1>:f    r15.0<1;1,0>:f                   {Compacted,A@1}
(~f0.0) goto (8|M0)                          L1784                  L1784
L1744:
        add (8|M0)               r2.0<1>:f     r66.0<1;1,0>:f    r68.0<1;1,0>:f   {Compacted,F@2}
        add (8|M0)               r3.0<1>:f     r67.0<1;1,0>:f    r69.0<1;1,0>:f   {Compacted,F@2}
        shl (8|M0)               r4.0<1>:d     r65.0<1;1,0>:d    3:w               {Compacted}
        send.slm (8|M0)          null     r4      r2:2    0x0            0x02001504           {A@1,$10} // wr:1+2, rd:0; store.slm.d32x2.a32
L1784:
        join (8|M0)                          L1800
L1800:
        sync.nop                             null                             {Compacted,$10.src}
(W)     send.slm (1|M0)          r2       r51     null:0  0x0            0x0210001F           {$11} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r51.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$11.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$12} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
        shl (8|M0)               r4.0<1>:d     r54.0<1;1,0>:d    3:w               {Compacted}
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0x480:uw
        or (8|M0)                r6.0<1>:d     r4.0<1;1,0>:d     64:w               {Compacted,I@2}
        send.slm (8|M0)          r7       r4      null:0  0x0            0x02201500           {$13} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r9       r6      null:0  0x0            0x02201500           {A@1,$14} // wr:1+0, rd:2; load.slm.d32x2.a32
        or (8|M0)                r11.0<1>:d    r4.0<1;1,0>:d     128:w               {Compacted}
        or (8|M0)                r12.0<1>:d    r4.0<1;1,0>:d     192:w               {Compacted}
        send.slm (8|M0)          r13      r11     null:0  0x0            0x02201500           {A@2,$15} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r15      r12     null:0  0x0            0x02201500           {A@1,$0} // wr:1+0, rd:2; load.slm.d32x2.a32
        or (8|M0)                r17.0<1>:d    r4.0<1;1,0>:d     256:w               {Compacted}
        or (8|M0)                r18.0<1>:d    r4.0<1;1,0>:d     320:w               {Compacted}
        send.slm (8|M0)          r19      r17     null:0  0x0            0x02201500           {A@2,$1} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r21      r18     null:0  0x0            0x02201500           {A@1,$2} // wr:1+0, rd:2; load.slm.d32x2.a32
        or (8|M0)                r23.0<1>:d    r4.0<1;1,0>:d     384:w               {Compacted}
        or (8|M0)                r24.0<1>:d    r4.0<1;1,0>:d     448:w               {Compacted}
        send.slm (8|M0)          r29      r23     null:0  0x0            0x02201500           {A@2,$3} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r31      r24     null:0  0x0            0x02201500           {A@1,$4} // wr:1+0, rd:2; load.slm.d32x2.a32
        add (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     0.0:f               {Compacted,$13.dst}
        add (8|M0)               acc1.0<1>:f   r8.0<1;1,0>:f     0.0:f               {Compacted}
        add (8|M0)               acc2.0<1>:f   r9.0<1;1,0>:f     0.0:f               {Compacted,$14.dst}
        add (8|M0)               acc3.0<1>:f   r10.0<1;1,0>:f    0.0:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted,$15.dst}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted,$0.dst}
        add (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r19.0<1;1,0>:f   {Compacted,$1.dst}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r20.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r21.0<1;1,0>:f   {Compacted,$2.dst}
        add (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r22.0<1;1,0>:f   {Compacted}
        add (8|M0)               r41.0<1>:f    acc0.0<1;1,0>:f   r29.0<1;1,0>:f   {Compacted,$3.dst}
        add (8|M0)               r42.0<1>:f    acc1.0<1;1,0>:f   r30.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r31.0<1;1,0>:f   {Compacted,$4.dst}
        add (8|M0)               acc1.0<1>:f   acc3.0<1;1,0>:f   r32.0<1;1,0>:f   {Compacted}
        add (8|M0)               r41.0<1>:f    r41.0<1;1,0>:f    acc0.0<1;1,0>:f  {F@4}
        add (8|M0)               r42.0<1>:f    r42.0<1;1,0>:f    acc1.0<1;1,0>:f  {F@4}
(W)     mov (4|M0)               r45.0<1>:ud   r41.4<1;1,0>:ud                  {F@2}
(W)     mov (4|M0)               r45.4<1>:ud   r41.0<1;1,0>:ud
(W)     mov (4|M0)               r46.0<1>:ud   r42.4<1;1,0>:ud                  {F@1}
(W)     mov (4|M0)               r46.4<1>:ud   r42.0<1;1,0>:ud
        add (8|M0)               r41.0<1>:f    r41.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted,A@3}
        add (8|M0)               r42.0<1>:f    r42.0<1;1,0>:f    r46.0<1;1,0>:f   {Compacted,A@1}
(W)     mov (2|M0)               r47.0<4>:ud   r41.2<4;1,0>:ud                  {F@2}
(W)     mov (2|M0)               r47.2<4>:ud   r41.0<4;1,0>:ud
(W)     mov (2|M0)               r48.0<4>:ud   r42.2<4;1,0>:ud                  {F@1}
(W)     mov (2|M0)               r47.1<4>:ud   r41.3<4;1,0>:ud
(W)     mov (2|M0)               r48.2<4>:ud   r42.0<4;1,0>:ud
(W)     mov (2|M0)               r47.3<4>:ud   r41.1<4;1,0>:ud
(W)     mov (2|M0)               r48.1<4>:ud   r42.3<4;1,0>:ud
(W)     mov (2|M0)               r48.3<4>:ud   r42.1<4;1,0>:ud
        add (8|M0)               r70.0<1>:f    r41.0<1;1,0>:f    r47.0<1;1,0>:f   {Compacted,A@3}
        add (8|M0)               r71.0<1>:f    r42.0<1;1,0>:f    r48.0<1;1,0>:f   {Compacted,I@1}
(W)     mov (4|M0)               r49.0<2>:ud   r70.1<2;1,0>:ud                  {F@2}
(W)     mov (4|M0)               r49.1<2>:ud   r70.0<2;1,0>:ud
(W)     mov (4|M0)               r50.0<2>:ud   r71.1<2;1,0>:ud                  {F@1}
(W)     mov (4|M0)               r50.1<2>:ud   r71.0<2;1,0>:ud
(W)     mov (8|M0)               r72.0<1>:f    r49.0<1;1,0>:f                   {Compacted,A@3}
(W)     mov (8|M0)               r73.0<1>:f    r50.0<1;1,0>:f                   {Compacted,A@1}
(~f0.1) goto (8|M0)                          L4512                  L4512
L2584:
        add (8|M0)               r2.0<1>:d     r52.5<0;1,0>:d    r53.0<1;1,0>:d   {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$12.src}
        shl (8|M0)               r3.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@2}
        shl (8|M0)               r78.0<1>:w    r1.0<1;1,0>:w     2:w
        add (8|M0)               r74.0<1>:f    r70.0<1;1,0>:f    r72.0<1;1,0>:f   {Compacted,F@2}
        send.ugm (8|M0)          r4       r3      null:0  a0.0        0x22100500           {ExBSO,A@2,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        mov (8|M0)               r6.0<1>:d     r78.0<1;1,0>:uw                  {I@2}
        mul (8|M0)               r8.0<1>:f     r74.0<1;1,0>:f    0x3A638E39:f               {F@1}
        add (8|M0)               acc3.0<1>:f   r71.0<1;1,0>:f    r73.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r7       r6      null:0  a0.0        0x22100500           {ExBSO,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               r52.6<1>:f    0x3A638E39:f
        mul (8|M0)               acc2.0<1>:f   r8.0<1;1,0>:f     r8.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc2.0<1>:f   -acc2.0<1;0>:f    acc3.0<1;0>:f     r52.6<0>:f       {F@2}
        add (8|M0)               r13.0<1>:f    acc2.0<1;1,0>:f   1e-06:f
        sync.nop                             null                             {Compacted,F@1}
        math.rsqt (8|M0)         r75.0<1>:f    r13.0<1;1,0>:f                   {$7}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0x380:uw
        shl (8|M0)               r24.0<1>:d    r2.0<1;1,0>:d     1:w               {Compacted}
        add (8|M0)               r24.0<1>:d    r5.2<0;1,0>:d     r24.0<1;1,0>:d   {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   r4.0<1;0>:f       -r74.0<1;0>:f     r52.6<0>:f       {Compacted,$5.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r75.0<1;1,0>:f   {Compacted,$7.dst}
        // Keep the separately rounded FP32 scale in a GRF through the bias add.
        mul (8|M0)               r20.0<1>:f    acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,$6.dst}
        send.ugm (8|M0)          r21      r6      null:0  a0.0        0x22100500           {ExBSO,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        sync.nop                             null                             {F@1}
        add (8|M0)               r22.0<1>:f    r20.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,$9.dst}
        mov (8|M0)               r23.0<1>:hf   r22.0<1;1,0>:f                   {F@1}
        mov (8|M0)               r25.0<1>:ud   r23.0<1;1,0>:uw                  {F@1}
        send.ugm (8|M0)          null     r24     r25:1   a0.0        0x22000B04           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L4512                  L4512
L3120:
        add3 (8|M0)              acc0.0<1>:d   r52.5<0;0>:d      r53.0<1;0>:d      256:w
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w
        add (8|M0)               r6.0<1>:w     r78.0<1;1,0>:w    1024:w
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0x280:uw
        send.ugm (8|M0)          r4       r3      null:0  a0.0        0x22100500           {ExBSO,A@3,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        mov (8|M0)               r7.0<1>:d     r6.0<1;1,0>:uw                   {I@3}
        shl (8|M0)               r13.0<1>:d    acc0.0<1;1,0>:d   1:w
        send.ugm (8|M0)          r8       r7      null:0  a0.0        0x22100500           {ExBSO,A@2,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        add (8|M0)               r13.0<1>:d    r5.2<0;1,0>:d     r13.0<1;1,0>:d   {Compacted,I@2}
        mad (8|M0)               acc0.0<1>:f   r4.0<1;0>:f       -r74.0<1;0>:f     r52.6<0>:f       {Compacted,$12.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r75.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r9.0<1>:f     acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,$13.dst}
        send.ugm (8|M0)          r10      r7      null:0  a0.0        0x22100500           {ExBSO,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        sync.nop                             null                             {F@1}
        add (8|M0)               r11.0<1>:f    r9.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,$15.dst}
        mov (8|M0)               r12.0<1>:hf   r11.0<1;1,0>:f                   {F@1}
        mov (8|M0)               r14.0<1>:ud   r12.0<1;1,0>:uw                  {F@1}
        send.ugm (8|M0)          null     r13     r14:1   a0.0        0x22000B04           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
(~f1.1) goto (8|M0)                          L4512                  L4512
L3472:
        add3 (8|M0)              acc0.0<1>:d   r52.5<0;0>:d      r53.0<1;0>:d      512:w
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w
        add (8|M0)               r6.0<1>:w     r78.0<1;1,0>:w    2048:w
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r1.0<1;1,0>:uw    0x180:uw
        send.ugm (8|M0)          r4       r3      null:0  a0.0        0x22100500           {ExBSO,A@3,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        mov (8|M0)               r7.0<1>:d     r6.0<1;1,0>:uw                   {I@3}
        shl (8|M0)               r13.0<1>:d    acc0.0<1;1,0>:d   1:w               {$1.src}
        send.ugm (8|M0)          r8       r7      null:0  a0.0        0x22100500           {ExBSO,A@2,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        add (8|M0)               r13.0<1>:d    r5.2<0;1,0>:d     r13.0<1;1,0>:d   {Compacted,I@2}
        mad (8|M0)               acc0.0<1>:f   r4.0<1;0>:f       -r74.0<1;0>:f     r52.6<0>:f       {Compacted,$2.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r75.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$3.dst}
        mul (8|M0)               r9.0<1>:f     acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,$14.src}
        send.ugm (8|M0)          r10      r7      null:0  a0.0        0x22100500           {ExBSO,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        sync.nop                             null                             {F@1}
        add (8|M0)               r11.0<1>:f    r9.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,$5.dst}
        mov (8|M0)               r12.0<1>:hf   r11.0<1;1,0>:f                   {F@1}
        mov (8|M0)               r14.0<1>:ud   r12.0<1;1,0>:uw                  {F@1}
        send.ugm (8|M0)          null     r13     r14:1   a0.0        0x22000B04           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L4512                  L4512
L3832:
        add3 (8|M0)              acc0.0<1>:d   r52.5<0;0>:d      r53.0<1;0>:d      768:w
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w
        add (8|M0)               r6.0<1>:w     r78.0<1;1,0>:w    3072:w
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0x80:uw
        send.ugm (8|M0)          r4       r3      null:0  a0.0        0x22100500           {ExBSO,A@3,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        mov (8|M0)               r7.0<1>:d     r6.0<1;1,0>:uw                   {I@3}
        shl (8|M0)               r13.0<1>:d    acc0.0<1;1,0>:d   1:w               {$7.src}
        send.ugm (8|M0)          r8       r7      null:0  a0.0        0x22100500           {ExBSO,A@2,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        add (8|M0)               r13.0<1>:d    r5.2<0;1,0>:d     r13.0<1;1,0>:d   {Compacted,I@2}
        mad (8|M0)               acc0.0<1>:f   r4.0<1;0>:f       -r74.0<1;0>:f     r52.6<0>:f       {Compacted,$9.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r75.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$10.dst}
        mul (8|M0)               r9.0<1>:f     acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,$4.src}
        send.ugm (8|M0)          r10      r7      null:0  a0.0        0x22100500           {ExBSO,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        sync.nop                             null                             {F@1}
        add (8|M0)               r11.0<1>:f    r9.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,$13.dst}
        mov (8|M0)               r12.0<1>:hf   r11.0<1;1,0>:f                   {F@1}
        mov (8|M0)               r14.0<1>:ud   r12.0<1;1,0>:uw                  {F@1}
        send.ugm (8|M0)          null     r13     r14:1   a0.0        0x22000B04           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
(~f0.1) goto (8|M0)                          L4512                  L4512
L4192:
        or (8|M0)                acc0.0<1>:d   r53.0<1;1,0>:d    1024:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        add (8|M0)               acc2.0<1>:d   r52.5<0;1,0>:d    acc0.0<1;1,0>:d
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w
        shl (8|M0)               r4.0<1>:d     acc2.0<1;1,0>:d   2:w
        shl (8|M0)               r12.0<1>:d    acc2.0<1;1,0>:d   1:w
        send.ugm (8|M0)          r6       r4      null:0  a0.0        0x22100500           {ExBSO,A@2,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        add (8|M0)               r12.0<1>:d    r5.2<0;1,0>:d     r12.0<1;1,0>:d   {Compacted,I@2}
        send.ugm (8|M0)          r7       r2      null:0  a0.0        0x22100500           {ExBSO,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:f   r6.0<1;0>:f       -r74.0<1;0>:f     r52.6<0>:f       {Compacted,$1.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r75.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r8.0<1>:f     acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,$2.dst}
        send.ugm (8|M0)          r9       r2      null:0  a0.0        0x22100500           {ExBSO,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        sync.nop                             null                             {F@1}
        add (8|M0)               r10.0<1>:f    r8.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,$5.dst}
        mov (8|M0)               r11.0<1>:hf   r10.0<1;1,0>:f                   {F@1}
        sync.nop                             null                             {Compacted,$0.src}
        mov (8|M0)               r13.0<1>:ud   r11.0<1;1,0>:uw                  {F@1}
        send.ugm (8|M0)          null     r12     r13:1   a0.0        0x22000B04           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L4512:
        join (8|M0)                          L4528
L4528:
(W)     mov (8|M0)               r127.0<1>:f   r51.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L4552:
(W)     mov (16|M0)              null<1>:ud    0x8675288B:ud
(W)     mov (16|M0)              null<1>:ud    0x6D74883C:ud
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
