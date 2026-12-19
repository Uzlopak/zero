L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x60:ud              {I@2}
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
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x022843FD           {A@1,$2} // wr:1h+0, rd:2; oword aligned block read x4
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:uw              {$2.src}
(W)     send.dc0 (8|M0)          r7       r127    null:0  0x0            0x021842FD           {A@1,$3} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r50.0<1>:ud   r0.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r7.2<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     shl (1|M0)               r3.0<1>:ud    r50.6<0;1,0>:d    4:w               {I@3}
(W)     mul (1|M0)               acc0.0<1>:d   r50.6<0;1,0>:d    r6.0<0;1,0>:uw   {Compacted,$2.dst}
(W)     mach (1|M0)              r13.0<1>:d    r50.6<0;1,0>:d    r6.0<0;1,0>:d    {Compacted}
(W)     send.ugm (1|M0)          r2       r3      null:0  a0.0        0x22108500           {ExBSO,A@3,$0} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r6.5<0;1,0>:d     0:w
(W)     shl (1|M0)               r7.3<1>:d     r13.0<0;1,0>:d    3:w               {Compacted,I@2}
(W)     mov (1|M0)               r4.7<1>:d     r50.1<0;1,0>:d
(W)     mul (1|M0)               acc0.0<1>:d   r7.3<0;1,0>:d     r6.10<0;1,0>:uw  {I@2}
(W)     mov (1|M0)               r7.4<1>:d     r50.7<0;1,0>:d
(W)     mach (1|M0)              r83.0<1>:d    r7.3<0;1,0>:d     r6.5<0;1,0>:d
(W)     add (1|M0)               r7.2<1>:d     r2.0<0;1,0>:d     1:w               {Compacted,$0.dst}
(W)     sel (1|M0)    (lt)f0.0   r7.5<1>:ud    r7.2<0;1,0>:ud    r5.7<0;1,0>:ud   {I@1}
(W)     add (1|M0)               r5.2<1>:d     r7.5<0;1,0>:d     63:w               {I@1}
(W)     shr (1|M0)               r2.4<1>:ud    r5.2<0;1,0>:ud    6:w               {I@1}
(~f1.0) goto (8|M0)                          L600                  L600
L568:
(W)     mov (1|M0)               r2.1<1>:d     -1:w
        goto (8|M0)                          L600                  L1056
L600:
        join (8|M0)                          L1056
L616:
(W)     add (1|M0)               r2.7<1>:d     r2.4<0;1,0>:d     r6.5<0;1,0>:d    {I@5}
(W)     add3 (1|M0)              r5.3<1>:d     r2.4<0;0>:d       r6.5<0;0>:d       -1:w
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r2.2<1>:f     r6.5<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r2.0<1>:f     r5.3<0;1,0>:ud                   {Compacted,I@2}
(W)     mov (1|M0)               r5.2<1>:ud    r2.2<0;1,0>:f                    {F@2}
(W)     math.inv (1|M0)          r2.3<1>:f     r2.2<0;1,0>:f                    {$4}
(W)     add (1|M0)               r83.4<1>:d    r6.5<0;1,0>:d     -r5.2<0;1,0>:d   {I@1}
(W)     mov (1|M0)               r5.2<1>:f     0xB4C00000:f                               {Compacted,I@1}
(W)     mov (1|M0)               r5.4<1>:f     r83.4<0;1,0>:ud
        sync.nop                             null                             {Compacted,$4.dst}
(W)     mad (1|M0)               r2.6<1>:f     r2.3<0;0>:f       r5.2<0;0>:f       r2.3<0>:f        {F@2}
(W)     mov (1|M0)               r5.2<1>:ud    r2.0<0;1,0>:f                    {F@1}
(W)     mul (1|M0)               r5.3<1>:f     r2.0<0;1,0>:f     r2.6<0;1,0>:f
(W)     add3 (1|M0)              r83.5<1>:d    r2.7<0;0>:d       -r5.2<0;0>:d      -1:w               {I@1}
(W)     mov (1|M0)               r2.3<1>:ud    r5.3<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r5.5<1>:f     r83.5<0;1,0>:ud                  {I@2}
(W)     mov (1|M0)               r2.5<1>:f     r2.3<0;1,0>:ud                   {I@1}
(W)     mad (1|M0)               r5.3<1>:f     r2.0<0;0>:f       r2.5<0;0>:f       -r2.2<0>:f       {F@1}
(W)     mad (1|M0)               r5.2<1>:f     r5.5<0;0>:f       r2.5<0;0>:f       -r5.4<0>:f
(W)     add (1|M0)               r5.2<1>:f     r5.3<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     mul (1|M0)               r5.2<1>:f     r2.6<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r2.2<1>:ud    r5.2<0;1,0>:f                    {A@1}
(W)     add (1|M0)               r2.0<1>:d     r2.2<0;1,0>:d     r2.3<0;1,0>:d    {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r6.10<0;1,0>:uw  {Compacted,I@1}
(W)     mach (1|M0)              r2.0<1>:d     r2.0<0;1,0>:d     r6.5<0;1,0>:d    {Compacted}
(W)     add3 (1|M0)              r5.2<1>:d     r2.7<0;0>:d       -r2.0<0;0>:d      -1:w               {I@1}
(W)     cmp (1|M0)    (ge)f1.1   r5.2<1>:ud    r5.2<0;1,0>:ud    r6.5<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r2.1<1>:d     r2.2<0;0>:d       r2.3<0;0>:d       -r5.2<0>:d       {I@1}
L1056:
        join (8|M0)                          L1072
L1072:
(W)     mul (1|M0)               acc0.0<1>:d   r7.4<0;1,0>:d     r2.2<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r84.0<1>:d    r7.4<0;1,0>:d     r2.1<0;1,0>:d
        mov (8|M0)               r51.0<1>:d    r1.0<1;1,0>:uw
(W)     add (1|M0)               r5.2<1>:d     r84.0<0;1,0>:d    r2.1<0;1,0>:d    {I@2}
(W)     sel (1|M0)    (lt)f0.0   r75.4<1>:ud   r2.4<0;1,0>:ud    r5.2<0;1,0>:ud   {I@1}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r84.0<0;1,0>:ud   r75.4<0;1,0>:ud  {I@1}
(f0.1)  goto (8|M0)                          L1376                  L1376
L1184:
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0x8:uw
(~f0.0) goto (8|M0)                          L1376                  L29832
L1216:
(W)     shl (1|M0)               r5.2<1>:d     r4.7<0;1,0>:d     3:w
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
        or (8|M0)                r12.0<1>:d    r5.2<0;1,0>:d     r51.0<1;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r5.2<1>:d     1024:w
(W)     mul (8|M0)               acc0.0<1>:d   r12.0<1;1,0>:d    r6.10<0;1,0>:uw  {Compacted,I@2}
        mach (8|M0)              r12.0<1>:d    r12.0<1;1,0>:d    r6.5<0;1,0>:d    {Compacted}
        mov (8|M0)               r2.0<1>:f     -inf:f                               {Compacted}
        add3 (8|M0)              r8.0<1>:d     r83.0<0;0>:d      r12.0<1;0>:d      r7.4<0>:d        {I@1}
        mov (8|M0)               r3.0<1>:d     0:w
        mad (8|M0)               r8.0<1>:d     r5.4<0;0>:w       r8.0<1;0>:d       1032:w               {I@2}
        send.ugm (8|M0)          null     r8      r2:2    a0.0        0x22001504           {ExBSO,A@1,$5} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
        goto (8|M0)                          L1376                  L29832
L1376:
        join (8|M0)                          L29832
L1392:
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0x200:uw
(W)     mov (8|M0)               r75.0<1>:w    0x76543210:v
(~f1.1) goto (8|M0)                          L1960                  L1960
L1440:
        shl (8|M0)               r2.0<1>:w     r1.0<1;1,0>:w     3:w               {$5.src}
        and (8|M0)               r2.0<1>:w     r2.0<1;1,0>:w     56:w               {I@1}
        mov (8|M0)               r16.0<1>:d    r2.0<1;1,0>:uw                   {I@1}
        shr (8|M0)               r2.0<1>:ud    r51.0<1;1,0>:ud   3:w
        and (8|M0)               r14.0<1>:d    r2.0<1;1,0>:d     7:w               {Compacted,I@1}
        mov (8|M0)               r2.0<1>:f     r51.0<1;1,0>:f                   {Compacted,I@1}
L1520:
(W)     add (1|M0)               r5.2<1>:d     r13.0<0;1,0>:d    r4.7<0;1,0>:d
        sync.nop                             null                             {Compacted,$6.src}
        shl (8|M0)               r3.0<1>:d     r2.0<1;1,0>:d     4:w               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r5.2<1>:d     r5.2<0;1,0>:d     13:w               {I@3}
        and (8|M0)               r8.0<1>:d     r2.0<1;1,0>:d     448:w               {Compacted}
        or (8|M0)                r3.0<1>:d     r5.2<0;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@2}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r2.0<1;1,0>:ud    0x180:uw
        send.ugm (8|M0)          r9       r3      null:0  a0.0        0x22403500           {ExBSO,A@2,$7} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        bfn.0xFE (8|M0)          r3.0<1>:ud    r8.0<1;0>:ud      r16.0<1;0>:ud     r14.0<1>:ud      {$7.src} // s0|s1|s2
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     4:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$7.dst}
        send.slm (8|M0)          null     r3      r9:4    0x0            0x02003504           {A@1,$6} // wr:1+4, rd:0; store.slm.d32x4.a32
(~f1.0) goto (8|M0)                          L1720                  L1720
L1696:
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     128:w               {Compacted}
(W)     jmpi                                 L1520
L1720:
        join (8|M0)                          L1960
L1736:
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0x8:uw
(~f0.1) goto (8|M0)                          L1960                  L1960
L1768:
        shl (8|M0)               r3.0<1>:w     r1.0<1;1,0>:w     2:w               {$6.src}
        or (8|M0)                r2.0<1>:w     r3.0<1;1,0>:w     10240:w               {I@1}
        mov (8|M0)               r8.0<1>:ud    r2.0<1;1,0>:uw                   {I@1}
        mov (8|M0)               r2.0<1>:f     -inf:f                               {Compacted,I@1}
        send.slm (8|M0)          null     r8      r2:1    0x0            0x02000504           {A@1,$8} // wr:1+1, rd:0; store.slm.d32.a32
        or (8|M0)                r2.0<1>:w     r3.0<1;1,0>:w     10272:w               {$8.src}
        or (8|M0)                r3.0<1>:w     r3.0<1;1,0>:w     10304:w
        mov (8|M0)               r8.0<1>:ud    r2.0<1;1,0>:uw                   {I@2}
        mov (8|M0)               r2.0<1>:f     0.0:f                               {Compacted,I@1}
        mov (8|M0)               r3.0<1>:ud    r3.0<1;1,0>:uw
        sync.nop                             null                             {Compacted,F@1}
        send.slm (8|M0)          null     r8      r2:1    0x0            0x02000504           {$9} // wr:1+1, rd:0; store.slm.d32.a32
        mov (8|M0)               r2.0<1>:f     1.0:f                               {Compacted,$9.src}
        send.slm (8|M0)          null     r3      r2:1    0x0            0x02000504           {A@1,$10} // wr:1+1, rd:0; store.slm.d32.a32
L1960:
        join (8|M0)                          L29832
L1976:
(W)     mov (1|M0)               r75.20<2>:b   r50.8<0;1,0>:b
(W)     mul (1|M0)               r4.1<1>:d     r6.0<0;1,0>:d     144:w               {Compacted}
        sync.allrd                           ($5,$10)
(W)     send.slm (1|M0)          r2       r50     null:0  0x0            0x0210001F           {$11} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$11.dst}
(W)     mov (1|M0)               r2.2<1>:ud    0x0:ud
(W)     mov (2|M0)               r2.10<1>:ub   r50.11<0;1,0>:ub
(W)     send.gtwy (1|M0)         null     r2      null:0  0x0            0x02000004           {A@1,$12} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     mov (1|M0)               r5.4<1>:d     r75.20<0;1,0>:ub
        mov (8|M0)               r79.0<1>:d    r75.0<1;1,0>:uw
        mov (8|M0)               r20.0<1>:ud   0x0:ud
        mov (8|M0)               r21.0<1>:ud   0x0:ud
        mov (8|M0)               r18.0<1>:ud   0x0:ud
        mov (8|M0)               r19.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r16.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r17.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r14.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r15.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r12.0<1>:f    0.0:f                               {Compacted,$6.src}
        mov (8|M0)               r13.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r10.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r11.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r8.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r9.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r2.0<1>:f     0.0:f                               {Compacted,$12.src}
        mov (8|M0)               r3.0<1>:f     0.0:f                               {Compacted}
(W)     mov (1|M0)               r7.2<1>:d     0:w
(W)     mov (1|M0)               r5.7<1>:d     r84.0<0;1,0>:d
L2328:
(W)     add (1|M0)               r7.3<1>:d     r84.0<0;1,0>:d    r7.2<0;1,0>:d    {I@2}
(W)     shl (1|M0)               r4.2<1>:d     r5.7<0;1,0>:d     6:w               {I@2}
(W)     shl (1|M0)               r7.6<1>:d     r7.3<0;1,0>:d     6:w               {I@2}
(W)     add (1|M0)               r5.5<1>:d     r7.5<0;1,0>:d     -r4.2<0;1,0>:d   {I@2}
(W)     add (1|M0)               r75.6<1>:d    r5.6<0;1,0>:d     -r4.2<0;1,0>:d
(W)     add (1|M0)               r7.3<1>:d     r7.5<0;1,0>:d     -r7.6<0;1,0>:d   {I@3}
(W)     sel (1|M0)    (lt)f0.0   r5.2<1>:ud    r5.5<0;1,0>:ud    0x40:uw              {I@3}
(W)     add (1|M0)               r7.6<1>:d     r5.6<0;1,0>:d     -r7.6<0;1,0>:d
(W)     cmp (1|M0)    (gt)f1.1   null<1>:ud    r75.6<0;1,0>:ud   r5.6<0;1,0>:ud   {I@4}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r5.2<0;1,0>:ud    r5.4<0;1,0>:ud   {I@3}
(W)     cmp (1|M0)    (gt)f0.0   null<1>:ud    r7.6<0;1,0>:ud    r5.6<0;1,0>:ud   {I@3}
(W)     mov (1|M0)               r4.0<1>:f     -7.052966e-38:f                               {Compacted}
(W&~f1.1) sel (1|M0)             r4.6<1>:d     r75.6<0;1,0>:d    0:w
(W&~f0.0) sel (1|M0)             r7.7<1>:d     r7.6<0;1,0>:d     0:w
(W)     sel (1|M0)    (lt)f0.0   r7.6<1>:ud    r5.2<0;1,0>:ud    r4.6<0;1,0>:ud   {I@2}
(~f1.0) goto (8|M0)                          L12832                  L12832
L2576:
(W)     mov (1|M0)               r5.3<1>:f     7.052966e-38:f                               {Compacted}
(W)     mov (1|M0)               r4.3<1>:d     r5.4<0;1,0>:d
L2600:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r4.6<0;1,0>:ud    r4.3<0;1,0>:ud   {I@1}
        sync.nop                             null                             {Compacted,$13.src}
(W)     mul (1|M0)               r22.2<1>:d    r4.7<0;1,0>:d     144:w               {$14.src}
(W)     add (1|M0)               r22.1<1>:d    r4.2<0;1,0>:d     r4.3<0;1,0>:d
(f1.0)  goto (8|M0)                          L2792                  L2792
L2672:
(W)     add3 (1|M0)              r75.6<1>:d    r4.2<0;0>:d       r4.3<0;0>:d       -r5.6<0>:d
(W)     mul (1|M0)               acc0.0<1>:d   r75.6<0;1,0>:d    r4.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r22.0<1>:d    r75.6<0;1,0>:d    r4.1<0;1,0>:d
(W)     add (1|M0)               r75.6<1>:d    r22.2<0;1,0>:d    r22.0<0;1,0>:d   {I@1}
(W)     addc (1|M0)              r25.0<1>:ud   r5.0<0;1,0>:ud    r75.6<0;1,0>:ud  {AccWrEn,I@1}
(W)     mov (1|M0)               r22.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r75.7<1>:ud   r22.0<0;1,0>:ud   r5.1<0;1,0>:ud   {I@1}
        goto (8|M0)                          L2792                  L2896
L2792:
        join (8|M0)                          L2896
L2808:
(W)     mul (1|M0)               acc0.0<1>:d   r22.1<0;1,0>:d    r4.2<0;1,0>:uw
(W)     mach (1|M0)              r22.0<1>:d    r22.1<0;1,0>:d    r4.1<0;1,0>:d
(W)     add (1|M0)               r75.6<1>:d    r22.2<0;1,0>:d    r22.0<0;1,0>:d   {I@1}
(W)     addc (1|M0)              r25.0<1>:ud   r4.4<0;1,0>:ud    r75.6<0;1,0>:ud  {AccWrEn,I@1}
(W)     mov (1|M0)               r22.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r75.7<1>:ud   r22.0<0;1,0>:ud   r4.5<0;1,0>:ud   {I@1}
L2896:
        join (8|M0)                          L12832
L2912:
        shl (8|M0)               r22.0<1>:w    r75.0<1;1,0>:w    4:w
        mov (8|M0)               r24.0<1>:d    r75.0<1;1,0>:uw
        mov (8|M0)               r22.0<1>:d    r22.0<1;1,0>:uw                  {I@2}
        addc (8|M0)              r28.0<1>:ud   r25.0<0;1,0>:ud   r22.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        shl (8|M0)               r22.0<1>:d    r24.0<1;1,0>:d    1:w               {Compacted}
        mov (8|M0)               r23.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r25.0<1>:ud   r25.0<0;1,0>:ud   0x80:ud              {AccWrEn}
        shr (8|M0)               r24.0<1>:ud   r24.0<1;1,0>:ud   31:w
(W)     mov (1|M0)               r26.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r27.0<1>:ud   r25.0<0;1,0>:ud   r22.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
(W)     add (1|M0)               r83.1<1>:ud   r26.0<0;1,0>:ud   r75.7<0;1,0>:ud  {I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud
        add3 (8|M0)              r26.0<1>:ud   acc0.0<1;0>:ud    r83.1<0;0>:ud     r24.0<1>:ud      {I@2}
        add (8|M0)               r24.1<2>:ud   r23.0<1;1,0>:ud   r75.7<0;1,0>:ud
        mov (8|M0)               r24.0<2>:d    r28.0<1;1,0>:d
        mov (8|M0)               r22.1<2>:ud   r26.0<1;1,0>:ud                  {I@3}
        mov (8|M0)               r22.0<2>:d    r27.0<1;1,0>:d
        send.ugm (8|M0)          r38      r24     null:0  0x0            0x04403580           {A@3,$15} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r27      r22     null:0  0x0            0x04100B80           {A@1,$0} // wr:2+0, rd:1; load.ugm.d16u32.a64
        shr (8|M0)               r24.0<1>:ud   r38.0<1;1,0>:ud   12:w               {$15.dst}
        and (8|M0)               r23.0<1>:d    r27.0<2;1,0>:uw   255:w               {$0.dst}
        shr (8|M0)               r25.0<1>:ud   r38.0<1;1,0>:ud   8:w
        and (8|M0)               acc0.0<1>:d   r24.0<1;1,0>:d    15:w               {Compacted,I@3}
        shl (8|M0)               r26.0<1>:d    r23.0<1;1,0>:d    20:w               {Compacted,I@3}
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r23.0<1;1,0>:ud   0x7:uw
        shr (8|M0)               r28.0<1>:ud   r38.0<1;1,0>:ud   4:w
        mov (8|M0)               r22.0<1>:f    r23.0<1;1,0>:ud                  {Compacted}
        cmp (8|M0)    (eq)f0.0   null<1>:d     r23.0<1;1,0>:d    127:w               {Compacted}
        and (8|M0)               acc2.0<1>:d   r25.0<1;1,0>:d    15:w               {Compacted,I@6}
        shl (8|M0)               r30.0<1>:d    acc0.0<1;1,0>:d   22:w
        add (8|M0)               r26.0<1>:d    r26.0<1;1,0>:d    1006632960:d               {I@6}
        shl (8|M0)               r24.0<1>:d    acc0.0<1;1,0>:d   28:w
        shr (8|M0)               r29.0<1>:ud   r39.0<1;1,0>:ud   12:w
        shr (8|M0)               r48.0<1>:ud   r38.0<1;1,0>:ud   24:w
        and (8|M0)               r52.0<1>:d    r38.0<1;1,0>:d    -2147483648:d
        shr (8|M0)               r32.0<1>:ud   r39.0<1;1,0>:ud   8:w
        and (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    15:w               {Compacted,I@7}
        mul (8|M0)               r22.0<1>:f    r22.0<1;1,0>:f    1.953125e-03:f               {Compacted,F@1}
        shl (8|M0)               r31.0<1>:d    acc2.0<1;1,0>:d   22:w
        bfn.0xE0 (8|M0)          r23.0<1>:ud   r30.0<1;0>:ud     r24.0<1;0>:ud     r4.0<0>:ud       {I@7} // (s0|s1)&s2
(f0.1)  mov (8|M0)               r22.0<1>:ud   r26.0<1;1,0>:ud                  {F@1}
        shl (8|M0)               r25.0<1>:d    acc2.0<1;1,0>:d   28:w
        shr (8|M0)               r26.0<1>:ud   r38.0<1;1,0>:ud   6:w
        and (8|M0)               acc2.0<1>:d   r29.0<1;1,0>:d    15:w               {Compacted,I@7}
        shr (8|M0)               r24.0<1>:ud   r38.0<1;1,0>:ud   20:w
        and (8|M0)               r49.0<1>:d    r38.0<1;1,0>:d    15:w               {Compacted}
        shr (8|M0)               r44.0<1>:ud   r39.0<1;1,0>:ud   4:w
        shl (8|M0)               r35.0<1>:d    r48.0<1;1,0>:d    22:w               {Compacted}
        and (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    15:w               {Compacted}
        shl (8|M0)               r34.0<1>:d    r28.0<1;1,0>:d    22:w               {Compacted}
        shr (8|M0)               r30.0<1>:ud   r27.0<2;1,0>:uw   8:w
(~f0.0) sel (8|M0)               acc0.0<1>:f   r22.0<1;1,0>:f    qnan(0x3FFFFF):f               {I@7}
        bfn.0xE0 (8|M0)          r31.0<1>:ud   r31.0<1;0>:ud     r25.0<1;0>:ud     r4.0<0>:ud       {I@7} // (s0|s1)&s2
        bfn.0xF8 (8|M0)          r52.0<1>:ud   r26.0<1;0>:ud     r5.3<0;0>:ud      r52.0<1>:ud      {I@7} // s0&s1|s2
        shl (8|M0)               r48.0<1>:d    r48.0<1;1,0>:d    28:w               {Compacted}
        shl (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    28:w               {Compacted}
        mul (8|M0)               r25.0<1>:f    r23.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@4}
        shr (8|M0)               r33.0<1>:ud   r38.0<1;1,0>:ud   16:w
        and (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    15:w               {Compacted}
        shl (8|M0)               r38.0<1>:d    acc2.0<1;1,0>:d   22:w
        shl (8|M0)               r29.0<1>:d    acc2.0<1;1,0>:d   28:w
        shr (8|M0)               r45.0<1>:ud   r40.0<1;1,0>:ud   12:w
        shr (8|M0)               r55.0<1>:ud   r39.0<1;1,0>:ud   6:w
        cmp (8|M0)    (gt)f1.1   null<1>:uw    r27.0<2;1,0>:uw   0x7FF:uw
        shl (8|M0)               r43.0<1>:d    r49.0<1;1,0>:d    22:w               {Compacted}
        and (8|M0)               r44.0<1>:d    r44.0<1;1,0>:d    15:w               {Compacted}
        shl (8|M0)               r47.0<1>:d    r32.0<1;1,0>:d    22:w               {Compacted}
        shl (8|M0)               r26.0<1>:d    r30.0<1;1,0>:d    20:w               {Compacted}
        mul (8|M0)               r36.0<1>:f    r31.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        bfn.0xE0 (8|M0)          r37.0<1>:ud   r34.0<1;0>:ud     r28.0<1;0>:ud     r4.0<0>:ud       // (s0|s1)&s2
        mul (8|M0)               r54.0<1>:f    r25.0<1;1,0>:f    acc0.0<1;1,0>:f  {F@2}
        shl (8|M0)               r49.0<1>:d    r49.0<1;1,0>:d    28:w               {Compacted}
        shl (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    28:w               {Compacted}
        mul (8|M0)               r31.0<1>:f    r52.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        bfn.0xE0 (8|M0)          r34.0<1>:ud   r35.0<1;0>:ud     r48.0<1;0>:ud     r4.0<0>:ud       // (s0|s1)&s2
        shr (8|M0)               r28.0<1>:ud   r39.0<1;1,0>:ud   20:w
        shr (8|M0)               r25.0<1>:ud   r40.0<1;1,0>:ud   8:w               {F@2}
        and (8|M0)               r48.0<1>:d    r39.0<1;1,0>:d    -2147483648:d
        shl (8|M0)               r42.0<1>:d    r24.0<1;1,0>:d    22:w               {Compacted}
        bfn.0xE0 (8|M0)          r35.0<1>:ud   r38.0<1;0>:ud     r29.0<1;0>:ud     r4.0<0>:ud       // (s0|s1)&s2
        shl (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    28:w               {Compacted}
        shr (8|M0)               r29.0<1>:ud   r39.0<1;1,0>:ud   24:w
        mov (8|M0)               r23.0<1>:f    r30.0<1;1,0>:ud                  {Compacted}
        and (8|M0)               r33.0<1>:d    r33.0<1;1,0>:d    15:w               {Compacted}
        and (8|M0)               r45.0<1>:d    r45.0<1;1,0>:d    15:w               {Compacted}
        add (8|M0)               r26.0<1>:d    r26.0<1;1,0>:d    1006632960:d
        bfn.0xE0 (8|M0)          r43.0<1>:ud   r43.0<1;0>:ud     r49.0<1;0>:ud     r4.0<0>:ud       // (s0|s1)&s2
        bfn.0xE0 (8|M0)          r27.0<1>:ud   r47.0<1;0>:ud     r32.0<1;0>:ud     r4.0<0>:ud       // (s0|s1)&s2
        shr (8|M0)               r52.0<1>:ud   r40.0<1;1,0>:ud   4:w               {F@2}
        mul (8|M0)               r46.0<1>:f    r31.0<1;1,0>:f    acc0.0<1;1,0>:f
        mul (8|M0)               r34.0<1>:f    r34.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        and (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    15:w               {Compacted}
        and (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    15:w               {Compacted}
        bfn.0xF8 (8|M0)          r48.0<1>:ud   r55.0<1;0>:ud     r5.3<0;0>:ud      r48.0<1>:ud      // s0&s1|s2
        and (8|M0)               r49.0<1>:d    r39.0<1;1,0>:d    15:w               {Compacted}
        shl (8|M0)               r31.0<1>:d    r44.0<1;1,0>:d    22:w               {Compacted,F@2}
        shl (8|M0)               r44.0<1>:d    r44.0<1;1,0>:d    28:w               {Compacted}
        mul (8|M0)               r110.0<1>:f   r36.0<1;1,0>:f    acc0.0<1;1,0>:f
        shr (8|M0)               r32.0<1>:ud   r39.0<1;1,0>:ud   16:w
        bfn.0xE0 (8|M0)          r36.0<1>:ud   r42.0<1;0>:ud     r24.0<1;0>:ud     r4.0<0>:ud       {F@1} // (s0|s1)&s2
        mul (8|M0)               r24.0<1>:f    r35.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@1}
        shl (8|M0)               r35.0<1>:d    r29.0<1;1,0>:d    22:w               {Compacted,F@1}
        shl (8|M0)               r29.0<1>:d    r29.0<1;1,0>:d    28:w               {Compacted}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r30.0<1;1,0>:d    127:w
        mul (8|M0)               r37.0<1>:f    r37.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        mul (8|M0)               r23.0<1>:f    r23.0<1;1,0>:f    1.953125e-03:f               {Compacted}
        shl (8|M0)               r38.0<1>:d    r33.0<1;1,0>:d    22:w               {Compacted}
        and (8|M0)               r52.0<1>:d    r52.0<1;1,0>:d    15:w               {Compacted}
        mul (8|M0)               r47.0<1>:f    r34.0<1;1,0>:f    acc0.0<1;1,0>:f
        mul (8|M0)               r55.0<1>:f    r43.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        bfn.0xE0 (8|M0)          r31.0<1>:ud   r31.0<1;0>:ud     r44.0<1;0>:ud     r4.0<0>:ud       // (s0|s1)&s2
        shl (8|M0)               r39.0<1>:d    r45.0<1;1,0>:d    22:w               {Compacted}
        shl (8|M0)               r42.0<1>:d    r49.0<1;1,0>:d    22:w               {Compacted}
        mul (8|M0)               r30.0<1>:f    r27.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@6}
(f1.1)  mov (8|M0)               r23.0<1>:ud   r26.0<1;1,0>:ud                  {F@4}
        shl (8|M0)               r33.0<1>:d    r33.0<1;1,0>:d    28:w               {Compacted}
        shl (8|M0)               r34.0<1>:d    r28.0<1;1,0>:d    22:w               {Compacted,F@3}
        shl (8|M0)               r43.0<1>:d    r25.0<1;1,0>:d    22:w               {Compacted,F@2}
        shl (8|M0)               r45.0<1>:d    r45.0<1;1,0>:d    28:w               {Compacted}
        shl (8|M0)               r49.0<1>:d    r49.0<1;1,0>:d    28:w               {Compacted}
        mul (8|M0)               r26.0<1>:f    r48.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@6}
        shl (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    28:w               {Compacted}
        shl (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    28:w               {Compacted}
        and (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    15:w               {Compacted}
        bfn.0xE0 (8|M0)          r27.0<1>:ud   r35.0<1;0>:ud     r29.0<1;0>:ud     r4.0<0>:ud       {F@2} // (s0|s1)&s2
        shr (8|M0)               r29.0<1>:ud   r40.0<1;1,0>:ud   20:w
        shr (8|M0)               r59.0<1>:ud   r40.0<1;1,0>:ud   6:w
        mul (8|M0)               r108.0<1>:f   r37.0<1;1,0>:f    acc0.0<1;1,0>:f
        mul (8|M0)               r31.0<1>:f    r31.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        mul (8|M0)               r82.0<1>:f    r30.0<1;1,0>:f    acc0.0<1;1,0>:f
        mul (8|M0)               r58.0<1>:f    r26.0<1;1,0>:f    acc0.0<1;1,0>:f  {F@4}
        bfn.0xE0 (8|M0)          r35.0<1>:ud   r42.0<1;0>:ud     r49.0<1;0>:ud     r4.0<0>:ud       {I@7} // (s0|s1)&s2
        bfn.0xE0 (8|M0)          r37.0<1>:ud   r38.0<1;0>:ud     r33.0<1;0>:ud     r4.0<0>:ud       {F@4} // (s0|s1)&s2
        bfn.0xE0 (8|M0)          r30.0<1>:ud   r34.0<1;0>:ud     r28.0<1;0>:ud     r4.0<0>:ud       {A@2} // (s0|s1)&s2
        bfn.0xE0 (8|M0)          r26.0<1>:ud   r43.0<1;0>:ud     r25.0<1;0>:ud     r4.0<0>:ud       {A@1} // (s0|s1)&s2
        mul (8|M0)               r33.0<1>:f    r36.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@3}
        shl (8|M0)               r34.0<1>:d    r52.0<1;1,0>:d    22:w               {Compacted}
        shr (8|M0)               r25.0<1>:ud   r40.0<1;1,0>:ud   16:w
        bfn.0xE0 (8|M0)          r36.0<1>:ud   r39.0<1;0>:ud     r45.0<1;0>:ud     r4.0<0>:ud       {F@1} // (s0|s1)&s2
        shl (8|M0)               r52.0<1>:d    r52.0<1;1,0>:d    28:w               {Compacted}
        and (8|M0)               r45.0<1>:d    r40.0<1;1,0>:d    -2147483648:d
        and (8|M0)               r29.0<1>:d    r29.0<1;1,0>:d    15:w               {Compacted}
        shl (8|M0)               r39.0<1>:d    r32.0<1;1,0>:d    22:w               {Compacted}
        shl (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    28:w               {Compacted}
        mul (8|M0)               r53.0<1>:f    r24.0<1;1,0>:f    acc0.0<1;1,0>:f
        shr (8|M0)               r44.0<1>:ud   r40.0<1;1,0>:ud   24:w
        mul (8|M0)               r81.0<1>:f    r31.0<1;1,0>:f    acc0.0<1;1,0>:f
(~f1.0) sel (8|M0)               acc1.0<1>:f   r23.0<1;1,0>:f    qnan(0x3FFFFF):f
        mul (8|M0)               r35.0<1>:f    r35.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        shr (8|M0)               r28.0<1>:ud   r41.0<1;1,0>:ud   4:w
        and (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    15:w               {Compacted,I@7}
        bfn.0xF8 (8|M0)          r45.0<1>:ud   r59.0<1;0>:ud     r5.3<0;0>:ud      r45.0<1>:ud      {I@7} // s0&s1|s2
        shr (8|M0)               r24.0<1>:ud   r41.0<1;1,0>:ud   8:w               {F@4}
        mul (8|M0)               r31.0<1>:f    r30.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        mul (8|M0)               r23.0<1>:f    r36.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        bfn.0xE0 (8|M0)          r30.0<1>:ud   r34.0<1;0>:ud     r52.0<1;0>:ud     r4.0<0>:ud       {F@2} // (s0|s1)&s2
        shl (8|M0)               r52.0<1>:d    r79.0<1;1,0>:d    4:w               {Compacted}
        bfn.0xE0 (8|M0)          r32.0<1>:ud   r39.0<1;0>:ud     r32.0<1;0>:ud     r4.0<0>:ud       {I@7} // (s0|s1)&s2
        shl (8|M0)               r34.0<1>:d    r29.0<1;1,0>:d    22:w               {Compacted}
        shl (8|M0)               r29.0<1>:d    r29.0<1;1,0>:d    28:w               {Compacted}
        send.slm (8|M0)          r86      r52     null:0  0x0            0x02403500           {A@4,$1} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               r27.0<1>:f    r27.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        shl (8|M0)               r42.0<1>:d    r44.0<1;1,0>:d    22:w               {Compacted}
        mul (8|M0)               r80.0<1>:f    r35.0<1;1,0>:f    acc0.0<1;1,0>:f
        and (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    15:w               {Compacted}
        and (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    15:w               {Compacted}
        mul (8|M0)               r63.0<1>:f    r23.0<1;1,0>:f    acc1.0<1;1,0>:f  {F@3}
        shl (8|M0)               r44.0<1>:d    r44.0<1;1,0>:d    28:w               {Compacted}
        shl (8|M0)               r35.0<1>:d    r25.0<1;1,0>:d    22:w               {Compacted,F@2}
        mul (8|M0)               r23.0<1>:f    r45.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        shl (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    28:w               {Compacted}
        mul (8|M0)               r37.0<1>:f    r37.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        mul (8|M0)               r113.0<1>:f   r31.0<1;1,0>:f    acc0.0<1;1,0>:f
        mul (8|M0)               r36.0<1>:f    r32.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@7}
        bfn.0xE0 (8|M0)          r31.0<1>:ud   r34.0<1;0>:ud     r29.0<1;0>:ud     r4.0<0>:ud       {A@2} // (s0|s1)&s2
        and (8|M0)               r29.0<1>:d    r41.0<1;1,0>:d    15:w               {Compacted}
        mul (8|M0)               r114.0<1>:f   r27.0<1;1,0>:f    acc0.0<1;1,0>:f
        mul (8|M0)               r67.0<1>:f    r23.0<1;1,0>:f    acc1.0<1;1,0>:f
        shl (8|M0)               r34.0<1>:d    r28.0<1;1,0>:d    22:w               {Compacted,I@7}
        mul (8|M0)               r27.0<1>:f    r26.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        bfn.0xE0 (8|M0)          r23.0<1>:ud   r35.0<1;0>:ud     r25.0<1;0>:ud     r4.0<0>:ud       {A@2} // (s0|s1)&s2
        shl (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    28:w               {Compacted}
        bfn.0xE0 (8|M0)          r26.0<1>:ud   r42.0<1;0>:ud     r44.0<1;0>:ud     r4.0<0>:ud       {F@1} // (s0|s1)&s2
        shl (8|M0)               r42.0<1>:d    r24.0<1;1,0>:d    22:w               {Compacted}
        shl (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    28:w               {Compacted}
        mul (8|M0)               acc3.0<1>:f   r55.0<1;1,0>:f    acc0.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   r33.0<1;1,0>:f    acc0.0<1;1,0>:f
        mul (8|M0)               r49.0<1>:f    r37.0<1;1,0>:f    acc0.0<1;1,0>:f
        mul (8|M0)               r112.0<1>:f   r36.0<1;1,0>:f    acc0.0<1;1,0>:f
        shl (8|M0)               r22.0<1>:d    r29.0<1;1,0>:d    22:w               {Compacted,I@7}
        shl (8|M0)               r29.0<1>:d    r29.0<1;1,0>:d    28:w               {Compacted}
        mul (8|M0)               r62.0<1>:f    r27.0<1;1,0>:f    acc1.0<1;1,0>:f
        mul (8|M0)               r25.0<1>:f    r31.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@7}
        mul (8|M0)               r23.0<1>:f    r23.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        bfn.0xE0 (8|M0)          r27.0<1>:ud   r42.0<1;0>:ud     r24.0<1;0>:ud     r4.0<0>:ud       {A@3} // (s0|s1)&s2
        bfn.0xE0 (8|M0)          r24.0<1>:ud   r34.0<1;0>:ud     r28.0<1;0>:ud     r4.0<0>:ud       // (s0|s1)&s2
        bfn.0xE0 (8|M0)          r22.0<1>:ud   r22.0<1;0>:ud     r29.0<1;0>:ud     r4.0<0>:ud       {I@3} // (s0|s1)&s2
        add (8|M0)               r37.0<1>:d    r52.0<1;1,0>:d    4096:w
        mul (8|M0)               r68.0<1>:f    r25.0<1;1,0>:f    acc1.0<1;1,0>:f  {F@2}
        mul (8|M0)               r69.0<1>:f    r23.0<1;1,0>:f    acc1.0<1;1,0>:f  {F@2}
        mul (8|M0)               r56.0<1>:f    r24.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@3}
        add (8|M0)               r25.0<1>:d    r52.0<1;1,0>:d    3072:w               {F@3}
        add (8|M0)               r23.0<1>:d    r52.0<1;1,0>:d    1024:w               {Compacted,F@2}
        add (8|M0)               r24.0<1>:d    r52.0<1;1,0>:d    2048:w               {F@1}
        shr (8|M0)               r57.0<1>:ud   r41.0<1;1,0>:ud   12:w
        and (8|M0)               r33.0<1>:d    r40.0<1;1,0>:d    15:w               {Compacted}
        mul (8|M0)               r40.0<1>:f    r22.0<1;1,0>:f    8.507059e+37:f               {Compacted,A@1}
        mul (8|M0)               r22.0<1>:f    r54.0<1;1,0>:f    r89.0<1;1,0>:f   {Compacted,$1.dst}
        send.slm (8|M0)          r102     r37     null:0  0x0            0x02403500           {$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r90      r25     null:0  0x0            0x02403500           {$3} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r42      r23     null:0  0x0            0x02403500           {$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r94      r24     null:0  0x0            0x02403500           {$5} // wr:1+0, rd:4; load.slm.d32x4.a32
        and (8|M0)               r57.0<1>:d    r57.0<1;1,0>:d    15:w               {Compacted}
        mad (8|M0)               r36.0<1>:f    r22.0<1;0>:f      r110.0<1;0>:f     r88.0<1>:f       {Compacted,F@1}
        shl (8|M0)               r39.0<1>:d    r33.0<1;1,0>:d    22:w               {Compacted}
        shl (8|M0)               r70.0<1>:d    r57.0<1;1,0>:d    22:w               {Compacted,I@2}
        shl (8|M0)               r33.0<1>:d    r33.0<1;1,0>:d    28:w               {Compacted}
        mad (8|M0)               r36.0<1>:f    r36.0<1;0>:f      r108.0<1;0>:f     r87.0<1>:f       {Compacted,F@1}
        shl (8|M0)               r57.0<1>:d    r57.0<1;1,0>:d    28:w               {Compacted}
        shr (8|M0)               r60.0<1>:ud   r41.0<1;1,0>:ud   24:w
        and (8|M0)               r61.0<1>:d    r41.0<1;1,0>:d    -2147483648:d
        shr (8|M0)               r55.0<1>:ud   r41.0<1;1,0>:ud   6:w
        bfn.0xE0 (8|M0)          r33.0<1>:ud   r39.0<1;0>:ud     r33.0<1;0>:ud     r4.0<0>:ud       {I@5} // (s0|s1)&s2
        mad (8|M0)               r34.0<1>:f    r36.0<1;0>:f      acc3.0<1;0>:f     r86.0<1>:f       {Compacted,F@1}
        bfn.0xE0 (8|M0)          r35.0<1>:ud   r70.0<1;0>:ud     r57.0<1;0>:ud     r4.0<0>:ud       {I@5} // (s0|s1)&s2
        shr (8|M0)               r57.0<1>:ud   r41.0<1;1,0>:ud   20:w
        shr (8|M0)               r41.0<1>:ud   r41.0<1;1,0>:ud   16:w
        mul (8|M0)               r32.0<1>:f    r30.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        sync.nop                             null                             {Compacted,$3.src}
        mul (8|M0)               r25.0<1>:f    r54.0<1;1,0>:f    r105.0<1;1,0>:f  {Compacted,$2.dst}
        mul (8|M0)               r29.0<1>:f    r54.0<1;1,0>:f    r93.0<1;1,0>:f   {Compacted,$3.dst}
        bfn.0xF8 (8|M0)          r61.0<1>:ud   r55.0<1;0>:ud     r5.3<0;0>:ud      r61.0<1>:ud      {I@5} // s0&s1|s2
        mul (8|M0)               r30.0<1>:f    r26.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        and (8|M0)               r41.0<1>:d    r41.0<1;1,0>:d    15:w               {Compacted,I@2}
        add (8|M0)               r55.0<1>:f    r34.0<1;1,0>:f    0.0:f               {Compacted,A@2}
        mul (8|M0)               r26.0<1>:f    r33.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        mul (8|M0)               r34.0<1>:f    r54.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted,$4.dst}
        mul (8|M0)               r33.0<1>:f    r54.0<1;1,0>:f    r97.0<1;1,0>:f   {Compacted,$5.dst}
        mul (8|M0)               r65.0<1>:f    r32.0<1;1,0>:f    acc1.0<1;1,0>:f  {F@7}
        shl (8|M0)               r59.0<1>:d    r41.0<1;1,0>:d    22:w               {Compacted,I@1}
        mad (8|M0)               r34.0<1>:f    r34.0<1;0>:f      r110.0<1;0>:f     r44.0<1>:f       {Compacted,F@3}
        mad (8|M0)               r32.0<1>:f    r33.0<1;0>:f      r110.0<1;0>:f     r96.0<1>:f       {Compacted,F@3}
        mad (8|M0)               r29.0<1>:f    r29.0<1;0>:f      r110.0<1;0>:f     r92.0<1>:f       {Compacted}
        mad (8|M0)               r28.0<1>:f    r25.0<1;0>:f      r110.0<1;0>:f     r104.0<1>:f      {Compacted}
        shl (8|M0)               r41.0<1>:d    r41.0<1;1,0>:d    28:w               {Compacted}
        mad (8|M0)               r25.0<1>:f    r34.0<1;0>:f      r108.0<1;0>:f     r43.0<1>:f       {Compacted,F@4}
        mad (8|M0)               r24.0<1>:f    r32.0<1;0>:f      r108.0<1;0>:f     r95.0<1>:f       {Compacted,F@4}
        mad (8|M0)               r32.0<1>:f    r29.0<1;0>:f      r108.0<1;0>:f     r91.0<1>:f       {Compacted,F@4}
        mad (8|M0)               r31.0<1>:f    r28.0<1;0>:f      r108.0<1;0>:f     r103.0<1>:f      {Compacted,F@4}
        bfn.0xE0 (8|M0)          r29.0<1>:ud   r59.0<1;0>:ud     r41.0<1;0>:ud     r4.0<0>:ud       {A@1} // (s0|s1)&s2
        and (8|M0)               r57.0<1>:d    r57.0<1;1,0>:d    15:w               {Compacted}
        mul (8|M0)               r22.0<1>:f    r29.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@2}
        mul (8|M0)               r36.0<1>:f    r35.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        shl (8|M0)               r71.0<1>:d    r57.0<1;1,0>:d    22:w               {Compacted,I@1}
        shl (8|M0)               r35.0<1>:d    r60.0<1;1,0>:d    22:w               {Compacted,F@1}
        mul (8|M0)               r72.0<1>:f    r22.0<1;1,0>:f    acc1.0<1;1,0>:f
        shl (8|M0)               r57.0<1>:d    r57.0<1;1,0>:d    28:w               {Compacted}
        shl (8|M0)               r60.0<1>:d    r60.0<1;1,0>:d    28:w               {Compacted}
        add (8|M0)               r22.0<1>:d    r52.0<1;1,0>:d    128:w               {Compacted,F@1}
        mul (8|M0)               r39.0<1>:f    r27.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r118     r22     null:0  0x0            0x02403500           {$6} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               r70.0<1>:f    r36.0<1;1,0>:f    acc1.0<1;1,0>:f
        bfn.0xE0 (8|M0)          r37.0<1>:ud   r71.0<1;0>:ud     r57.0<1;0>:ud     r4.0<0>:ud       // (s0|s1)&s2
        mad (8|M0)               r27.0<1>:f    r25.0<1;0>:f      acc3.0<1;0>:f     r42.0<1>:f       {Compacted}
        mad (8|M0)               r25.0<1>:f    r24.0<1;0>:f      acc3.0<1;0>:f     r94.0<1>:f       {Compacted}
        mad (8|M0)               r24.0<1>:f    r32.0<1;0>:f      acc3.0<1;0>:f     r90.0<1>:f       {Compacted}
        mad (8|M0)               r23.0<1>:f    r31.0<1;0>:f      acc3.0<1;0>:f     r102.0<1>:f      {Compacted}
        bfn.0xE0 (8|M0)          r36.0<1>:ud   r35.0<1;0>:ud     r60.0<1;0>:ud     r4.0<0>:ud       {F@5} // (s0|s1)&s2
        mul (8|M0)               r77.0<1>:f    r56.0<1;1,0>:f    acc1.0<1;1,0>:f
        add (8|M0)               r22.0<1>:d    r52.0<1;1,0>:d    5120:w               {$6.src}
        mul (8|M0)               r28.0<1>:f    r37.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@3}
        mul (8|M0)               r35.0<1>:f    r61.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@2}
        add (8|M0)               r57.0<1>:f    r24.0<1;1,0>:f    0.0:f               {Compacted,F@5}
        mul (8|M0)               r33.0<1>:f    r36.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        add (8|M0)               r56.0<1>:f    r23.0<1;1,0>:f    0.0:f               {Compacted,F@6}
        add (8|M0)               r24.0<1>:d    r52.0<1;1,0>:d    7168:w               {F@3}
        add (8|M0)               r23.0<1>:d    r52.0<1;1,0>:d    6144:w               {F@1}
        send.slm (8|M0)          r94      r24     null:0  0x0            0x02403500           {A@2,$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r90      r23     null:0  0x0            0x02403500           {A@1,$8} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               r76.0<1>:f    r40.0<1;1,0>:f    acc1.0<1;1,0>:f
        mul (8|M0)               r66.0<1>:f    r30.0<1;1,0>:f    acc1.0<1;1,0>:f
        mul (8|M0)               acc0.0<1>:f   r26.0<1;1,0>:f    acc1.0<1;1,0>:f
        mul (8|M0)               r78.0<1>:f    r39.0<1;1,0>:f    acc1.0<1;1,0>:f
        mul (8|M0)               r73.0<1>:f    r28.0<1;1,0>:f    acc1.0<1;1,0>:f
        mul (8|M0)               r74.0<1>:f    r35.0<1;1,0>:f    acc1.0<1;1,0>:f
        mul (8|M0)               acc1.0<1>:f   r33.0<1;1,0>:f    acc1.0<1;1,0>:f
        send.slm (8|M0)          r38      r22     null:0  0x0            0x02403500           {A@4,$9} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r59.0<1>:d    r52.0<1;1,0>:d    2176:w
        add (8|M0)               r22.0<1>:d    r52.0<1;1,0>:d    1152:w               {Compacted,$9.src}
        mul (8|M0)               r29.0<1>:f    r46.0<1;1,0>:f    r121.0<1;1,0>:f  {Compacted,$6.dst}
        send.slm (8|M0)          r34      r59     null:0  0x0            0x02403500           {A@2,$10} // wr:1+0, rd:4; load.slm.d32x4.a32
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r42      r22     null:0  0x0            0x02403500           {$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               r28.0<1>:f    r29.0<1;0>:f      r47.0<1;0>:f      r120.0<1>:f      {Compacted,F@1}
        add (8|M0)               r87.0<1>:f    r27.0<1;1,0>:f    0.0:f               {Compacted}
        mul (8|M0)               r33.0<1>:f    r54.0<1;1,0>:f    r97.0<1;1,0>:f   {Compacted,$7.dst}
        mul (8|M0)               r29.0<1>:f    r54.0<1;1,0>:f    r93.0<1;1,0>:f   {Compacted,$8.dst}
        mad (8|M0)               r28.0<1>:f    r28.0<1;0>:f      acc2.0<1;0>:f     r119.0<1>:f      {Compacted,F@4}
        mul (8|M0)               r27.0<1>:f    r54.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted,$9.dst}
        mad (8|M0)               r26.0<1>:f    r28.0<1;0>:f      r49.0<1;0>:f      r118.0<1>:f      {Compacted,F@2}
        mad (8|M0)               r28.0<1>:f    r27.0<1;0>:f      r110.0<1;0>:f     r40.0<1>:f       {Compacted,F@2}
        mad (8|M0)               r29.0<1>:f    r29.0<1;0>:f      r110.0<1;0>:f     r92.0<1>:f       {Compacted}
        mad (8|M0)               r32.0<1>:f    r33.0<1;0>:f      r110.0<1;0>:f     r96.0<1>:f       {Compacted}
        sync.nop                             null                             {Compacted,$10.src}
        add (8|M0)               r59.0<1>:f    r55.0<1;1,0>:f    r26.0<1;1,0>:f   {Compacted,F@4}
        mul (8|M0)               r27.0<1>:f    r46.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,$10.dst}
        mul (8|M0)               r26.0<1>:f    r46.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               r28.0<1>:f    r28.0<1;0>:f      r108.0<1;0>:f     r39.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r29.0<1>:f    r29.0<1;0>:f      r108.0<1;0>:f     r91.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r32.0<1>:f    r32.0<1;0>:f      r108.0<1;0>:f     r95.0<1>:f       {Compacted,F@6}
        add (8|M0)               r86.0<1>:f    r25.0<1;1,0>:f    0.0:f               {Compacted}
        mad (8|M0)               r25.0<1>:f    r26.0<1;0>:f      r47.0<1;0>:f      r44.0<1>:f       {Compacted,F@5}
        mad (8|M0)               r24.0<1>:f    r27.0<1;0>:f      r47.0<1;0>:f      r36.0<1>:f       {Compacted}
        mad (8|M0)               r28.0<1>:f    r28.0<1;0>:f      acc3.0<1;0>:f     r38.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r27.0<1>:f    r29.0<1;0>:f      acc3.0<1;0>:f     r90.0<1>:f       {Compacted,F@6}
        mad (8|M0)               acc3.0<1>:f   r32.0<1;0>:f      acc3.0<1;0>:f     r94.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r25.0<1>:f    r25.0<1;0>:f      acc2.0<1;0>:f     r43.0<1>:f       {Compacted,F@5}
        mad (8|M0)               r24.0<1>:f    r24.0<1;0>:f      acc2.0<1;0>:f     r35.0<1>:f       {Compacted,F@5}
        add (8|M0)               r60.0<1>:f    acc3.0<1;1,0>:f   0.0:f               {Compacted}
        add (8|M0)               r26.0<1>:d    r52.0<1;1,0>:d    256:w               {Compacted}
        mad (8|M0)               r23.0<1>:f    r25.0<1;0>:f      r49.0<1;0>:f      r42.0<1>:f       {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r24.0<1;0>:f      r49.0<1;0>:f      r34.0<1>:f       {Compacted,F@3}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r98      r26     null:0  0x0            0x02403500           {$12} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r29.0<1>:d    r52.0<1;1,0>:d    6272:w
        add (8|M0)               r85.0<1>:f    r28.0<1;1,0>:f    0.0:f               {Compacted}
        add (8|M0)               r61.0<1>:f    r27.0<1;1,0>:f    0.0:f               {Compacted}
        add (8|M0)               r54.0<1>:f    r86.0<1;1,0>:f    acc3.0<1;1,0>:f
        add (8|M0)               r26.0<1>:d    r52.0<1;1,0>:d    3200:w               {$12.src}
        add (8|M0)               r28.0<1>:d    r52.0<1;1,0>:d    5248:w               {F@3}
        add (8|M0)               r27.0<1>:d    r52.0<1;1,0>:d    4224:w               {F@2}
        add (8|M0)               r86.0<1>:d    r52.0<1;1,0>:d    7296:w               {F@1}
        send.slm (8|M0)          r106     r29     null:0  0x0            0x02403500           {A@5,$15} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r102     r26     null:0  0x0            0x02403500           {A@4,$0} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r118     r28     null:0  0x0            0x02403500           {A@3,$1} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r94      r27     null:0  0x0            0x02403500           {A@2,$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r124     r86     null:0  0x0            0x02403500           {A@1,$3} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               acc3.0<1>:f   r53.0<1;1,0>:f    r101.0<1;1,0>:f  {Compacted,$12.dst}
        add (8|M0)               r55.0<1>:f    r87.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r82.0<1;0>:f      r100.0<1>:f
        mul (8|M0)               r45.0<1>:f    r46.0<1;1,0>:f    r109.0<1;1,0>:f  {Compacted,$15.dst}
        mul (8|M0)               r25.0<1>:f    r46.0<1;1,0>:f    r105.0<1;1,0>:f  {Compacted,$0.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r81.0<1;0>:f      r99.0<1>:f
        mul (8|M0)               r37.0<1>:f    r46.0<1;1,0>:f    r121.0<1;1,0>:f  {Compacted,$1.dst}
        mul (8|M0)               r41.0<1>:f    r46.0<1;1,0>:f    r97.0<1;1,0>:f   {Compacted,$2.dst}
        mul (8|M0)               r33.0<1>:f    r46.0<1;1,0>:f    r127.0<1;1,0>:f  {Compacted,$3.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r80.0<1;0>:f      r98.0<1>:f
        mad (8|M0)               r29.0<1>:f    r25.0<1;0>:f      r47.0<1;0>:f      r104.0<1>:f      {Compacted,F@6}
        mad (8|M0)               r25.0<1>:f    r41.0<1;0>:f      r47.0<1;0>:f      r96.0<1>:f       {Compacted,F@4}
        mad (8|M0)               r24.0<1>:f    r37.0<1;0>:f      r47.0<1;0>:f      r120.0<1>:f      {Compacted}
        mad (8|M0)               r32.0<1>:f    r45.0<1;0>:f      r47.0<1;0>:f      r108.0<1>:f      {Compacted}
        mad (8|M0)               r22.0<1>:f    r33.0<1;0>:f      r47.0<1;0>:f      r126.0<1>:f      {Compacted,F@6}
        add (8|M0)               r59.0<1>:f    r59.0<1;1,0>:f    acc3.0<1;1,0>:f
        mad (8|M0)               acc3.0<1>:f   r29.0<1;0>:f      acc2.0<1;0>:f     r103.0<1>:f      {Compacted,F@6}
        mad (8|M0)               r25.0<1>:f    r25.0<1;0>:f      acc2.0<1;0>:f     r95.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r24.0<1>:f    r24.0<1;0>:f      acc2.0<1;0>:f     r119.0<1>:f      {Compacted,F@6}
        mad (8|M0)               r23.0<1>:f    r32.0<1;0>:f      acc2.0<1;0>:f     r107.0<1>:f      {Compacted,F@6}
        mad (8|M0)               r22.0<1>:f    r22.0<1;0>:f      acc2.0<1;0>:f     r125.0<1>:f      {Compacted,F@6}
        add (8|M0)               r26.0<1>:d    r52.0<1;1,0>:d    5376:w
        mad (8|M0)               r27.0<1>:f    acc3.0<1;0>:f     r49.0<1;0>:f      r102.0<1>:f
        mad (8|M0)               acc3.0<1>:f   r25.0<1;0>:f      r49.0<1;0>:f      r94.0<1>:f       {Compacted,F@5}
        mad (8|M0)               acc2.0<1>:f   r24.0<1;0>:f      r49.0<1;0>:f      r118.0<1>:f      {Compacted,F@5}
        mad (8|M0)               r23.0<1>:f    r23.0<1;0>:f      r49.0<1;0>:f      r106.0<1>:f      {Compacted,F@5}
        mad (8|M0)               r22.0<1>:f    r22.0<1;0>:f      r49.0<1;0>:f      r124.0<1>:f      {Compacted,F@5}
        send.slm (8|M0)          r122     r26     null:0  0x0            0x02403500           {A@1,$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r56.0<1>:f    r56.0<1;1,0>:f    acc3.0<1;1,0>:f
        add (8|M0)               r86.0<1>:f    r85.0<1;1,0>:f    acc2.0<1;1,0>:f
        add (8|M0)               r87.0<1>:f    r61.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted}
        add (8|M0)               r88.0<1>:f    r60.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted}
        add (8|M0)               r25.0<1>:d    r52.0<1;1,0>:d    4352:w
        add (8|M0)               r24.0<1>:d    r52.0<1;1,0>:d    3328:w
        add (8|M0)               r23.0<1>:d    r52.0<1;1,0>:d    2304:w               {F@2}
        add (8|M0)               r61.0<1>:d    r52.0<1;1,0>:d    7424:w
        add (8|M0)               r22.0<1>:d    r52.0<1;1,0>:d    1280:w               {Compacted,F@1}
        add (8|M0)               r60.0<1>:d    r52.0<1;1,0>:d    6400:w
        send.slm (8|M0)          r108     r25     null:0  0x0            0x02403500           {A@6,$5} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r94      r24     null:0  0x0            0x02403500           {A@5,$6} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r98      r23     null:0  0x0            0x02403500           {A@4,$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r118     r61     null:0  0x0            0x02403500           {A@3,$8} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r90      r22     null:0  0x0            0x02403500           {A@2,$9} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r102     r60     null:0  0x0            0x02403500           {A@1,$10} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               r33.0<1>:f    r53.0<1;1,0>:f    r125.0<1;1,0>:f  {Compacted,$4.dst}
        mul (8|M0)               r37.0<1>:f    r53.0<1;1,0>:f    r111.0<1;1,0>:f  {Compacted,$5.dst}
        mul (8|M0)               r41.0<1>:f    r53.0<1;1,0>:f    r97.0<1;1,0>:f   {Compacted,$6.dst}
        mul (8|M0)               acc3.0<1>:f   r53.0<1;1,0>:f    r101.0<1;1,0>:f  {Compacted,$7.dst}
        mul (8|M0)               r25.0<1>:f    r53.0<1;1,0>:f    r121.0<1;1,0>:f  {Compacted,$8.dst}
        mul (8|M0)               acc2.0<1>:f   r53.0<1;1,0>:f    r93.0<1;1,0>:f   {Compacted,$9.dst}
        mul (8|M0)               r29.0<1>:f    r53.0<1;1,0>:f    r105.0<1;1,0>:f  {Compacted,$10.dst}
        add (8|M0)               r57.0<1>:f    r57.0<1;1,0>:f    r27.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r82.0<1;0>:f      r92.0<1>:f
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r82.0<1;0>:f      r100.0<1>:f
        mad (8|M0)               r40.0<1>:f    r41.0<1;0>:f      r82.0<1;0>:f      r96.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r36.0<1>:f    r37.0<1;0>:f      r82.0<1;0>:f      r110.0<1>:f      {Compacted}
        mad (8|M0)               r33.0<1>:f    r33.0<1;0>:f      r82.0<1;0>:f      r124.0<1>:f      {Compacted}
        mad (8|M0)               r32.0<1>:f    r29.0<1;0>:f      r82.0<1;0>:f      r104.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r24.0<1>:f    r25.0<1;0>:f      r82.0<1;0>:f      r120.0<1>:f      {Compacted}
        add (8|M0)               r26.0<1>:d    r52.0<1;1,0>:d    4480:w
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r81.0<1;0>:f      r91.0<1>:f
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r81.0<1;0>:f      r99.0<1>:f
        mad (8|M0)               r40.0<1>:f    r40.0<1;0>:f      r81.0<1;0>:f      r95.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r25.0<1>:f    r36.0<1;0>:f      r81.0<1;0>:f      r109.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r33.0<1>:f    r33.0<1;0>:f      r81.0<1;0>:f      r123.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r32.0<1>:f    r32.0<1;0>:f      r81.0<1;0>:f      r103.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r31.0<1>:f    r24.0<1;0>:f      r81.0<1;0>:f      r119.0<1>:f      {Compacted,F@7}
        add (8|M0)               r53.0<1>:d    r52.0<1;1,0>:d    7552:w
        mad (8|M0)               r29.0<1>:f    acc2.0<1;0>:f     r80.0<1;0>:f      r90.0<1>:f
        mad (8|M0)               r28.0<1>:f    acc3.0<1;0>:f     r80.0<1;0>:f      r98.0<1>:f
        mad (8|M0)               acc3.0<1>:f   r40.0<1;0>:f      r80.0<1;0>:f      r94.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r25.0<1>:f    r25.0<1;0>:f      r80.0<1;0>:f      r108.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r24.0<1>:f    r33.0<1;0>:f      r80.0<1;0>:f      r122.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r23.0<1>:f    r32.0<1;0>:f      r80.0<1;0>:f      r102.0<1>:f      {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   r31.0<1;0>:f      r80.0<1;0>:f      r118.0<1>:f      {Compacted,F@7}
        add (8|M0)               r41.0<1>:d    r52.0<1;1,0>:d    6528:w
        add (8|M0)               r88.0<1>:f    r88.0<1;1,0>:f    acc2.0<1;1,0>:f
        add (8|M0)               r22.0<1>:d    r52.0<1;1,0>:d    384:w               {Compacted}
        add (8|M0)               r81.0<1>:f    r57.0<1;1,0>:f    acc3.0<1;1,0>:f
        send.slm (8|M0)          r94      r22     null:0  0x0            0x02403500           {A@1,$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r80.0<1>:f    r56.0<1;1,0>:f    r25.0<1;1,0>:f   {Compacted,F@6}
        add (8|M0)               r61.0<1>:f    r86.0<1;1,0>:f    r24.0<1;1,0>:f   {Compacted,F@6}
        add (8|M0)               r60.0<1>:f    r87.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted,F@6}
        add (8|M0)               r27.0<1>:d    r52.0<1;1,0>:d    5504:w
        add (8|M0)               r25.0<1>:d    r52.0<1;1,0>:d    3456:w               {F@3}
        add (8|M0)               r24.0<1>:d    r52.0<1;1,0>:d    2432:w               {F@2}
        add (8|M0)               r23.0<1>:d    r52.0<1;1,0>:d    1408:w               {Compacted,F@1}
        mul (8|M0)               acc3.0<1>:f   r58.0<1;1,0>:f    r97.0<1;1,0>:f   {Compacted,$11.dst}
        send.slm (8|M0)          r108     r26     null:0  0x0            0x02403500           {$12} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r102     r41     null:0  0x0            0x02403500           {$15} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r122     r27     null:0  0x0            0x02403500           {A@4,$0} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r98      r25     null:0  0x0            0x02403500           {A@3,$1} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r46      r24     null:0  0x0            0x02403500           {A@2,$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r90      r23     null:0  0x0            0x02403500           {$3} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r41      r53     null:0  0x0            0x02403500           {$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r114.0<1;0>:f     r96.0<1>:f
        add (8|M0)               r85.0<1>:f    r55.0<1;1,0>:f    r29.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r113.0<1;0>:f     r95.0<1>:f
        mul (8|M0)               r37.0<1>:f    r58.0<1;1,0>:f    r111.0<1;1,0>:f  {Compacted,$12.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r112.0<1;0>:f     r94.0<1>:f
        mul (8|M0)               r33.0<1>:f    r58.0<1;1,0>:f    r125.0<1;1,0>:f  {Compacted,$0.dst}
        mul (8|M0)               r29.0<1>:f    r58.0<1;1,0>:f    r105.0<1;1,0>:f  {Compacted,$15.dst}
        mul (8|M0)               r45.0<1>:f    r58.0<1;1,0>:f    r101.0<1;1,0>:f  {Compacted,$1.dst}
        mul (8|M0)               acc2.0<1>:f   r58.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted,$2.dst}
        add (8|M0)               r53.0<1>:f    r59.0<1;1,0>:f    acc3.0<1;1,0>:f  {$4.src}
        mul (8|M0)               r25.0<1>:f    r58.0<1;1,0>:f    r44.0<1;1,0>:f   {Compacted,$4.dst}
        mul (8|M0)               acc3.0<1>:f   r58.0<1;1,0>:f    r93.0<1;1,0>:f   {Compacted,$3.dst}
        add (8|M0)               r82.0<1>:f    r54.0<1;1,0>:f    r28.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r114.0<1;0>:f     r92.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r114.0<1;0>:f     r48.0<1>:f
        mad (8|M0)               r38.0<1>:f    r45.0<1;0>:f      r114.0<1;0>:f     r100.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r37.0<1>:f    r37.0<1;0>:f      r114.0<1;0>:f     r110.0<1>:f      {Compacted}
        mad (8|M0)               r33.0<1>:f    r33.0<1;0>:f      r114.0<1;0>:f     r124.0<1>:f      {Compacted}
        mad (8|M0)               r32.0<1>:f    r29.0<1;0>:f      r114.0<1;0>:f     r104.0<1>:f      {Compacted}
        mad (8|M0)               r24.0<1>:f    r25.0<1;0>:f      r114.0<1;0>:f     r43.0<1>:f       {Compacted,F@7}
        add (8|M0)               r26.0<1>:d    r52.0<1;1,0>:d    640:w               {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r113.0<1;0>:f     r91.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r113.0<1;0>:f     r47.0<1>:f
        mad (8|M0)               r36.0<1>:f    r38.0<1;0>:f      r113.0<1;0>:f     r99.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r25.0<1>:f    r37.0<1;0>:f      r113.0<1;0>:f     r109.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r33.0<1>:f    r33.0<1;0>:f      r113.0<1;0>:f     r123.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r32.0<1>:f    r32.0<1;0>:f      r113.0<1;0>:f     r103.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r31.0<1>:f    r24.0<1;0>:f      r113.0<1;0>:f     r42.0<1>:f       {Compacted,F@7}
        add (8|M0)               r89.0<1>:d    r52.0<1;1,0>:d    7680:w
        mad (8|M0)               r29.0<1>:f    acc3.0<1;0>:f     r112.0<1;0>:f     r90.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r112.0<1;0>:f     r46.0<1>:f
        mad (8|M0)               r27.0<1>:f    r36.0<1;0>:f      r112.0<1;0>:f     r98.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r25.0<1>:f    r25.0<1;0>:f      r112.0<1;0>:f     r108.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r24.0<1>:f    r33.0<1;0>:f      r112.0<1;0>:f     r122.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r23.0<1>:f    r32.0<1;0>:f      r112.0<1;0>:f     r102.0<1>:f      {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   r31.0<1;0>:f      r112.0<1;0>:f     r41.0<1>:f       {Compacted,F@7}
        send.slm (8|M0)          r98      r26     null:0  0x0            0x02403500           {A@2,$5} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r88.0<1>:f    r88.0<1;1,0>:f    acc3.0<1;1,0>:f
        add (8|M0)               r22.0<1>:d    r52.0<1;1,0>:d    512:w               {Compacted}
        add (8|M0)               r30.0<1>:d    r52.0<1;1,0>:d    4608:w
        send.slm (8|M0)          r90      r22     null:0  0x0            0x02403500           {A@2,$6} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r31.0<1>:d    r52.0<1;1,0>:d    5632:w               {F@2}
        add (8|M0)               r41.0<1>:d    r52.0<1;1,0>:d    6656:w
        add (8|M0)               r86.0<1>:f    r85.0<1;1,0>:f    r29.0<1;1,0>:f   {Compacted}
        add (8|M0)               r85.0<1>:f    r82.0<1;1,0>:f    acc2.0<1;1,0>:f
        add (8|M0)               r29.0<1>:d    r52.0<1;1,0>:d    3584:w               {F@2}
        add (8|M0)               r82.0<1>:f    r81.0<1;1,0>:f    r27.0<1;1,0>:f   {Compacted}
        add (8|M0)               r28.0<1>:d    r52.0<1;1,0>:d    2560:w
        add (8|M0)               r27.0<1>:d    r52.0<1;1,0>:d    1536:w               {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r63.0<1;1,0>:f    r93.0<1;1,0>:f   {Compacted,$6.dst}
        send.slm (8|M0)          r114     r89     null:0  0x0            0x02403500           {$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r94      r30     null:0  0x0            0x02403500           {A@6,$8} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r102     r31     null:0  0x0            0x02403500           {A@5,$9} // wr:1+0, rd:4; load.slm.d32x4.a32
        sync.nop                             null                             {Compacted,I@4}
        send.slm (8|M0)          r106     r41     null:0  0x0            0x02403500           {$10} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r46      r29     null:0  0x0            0x02403500           {A@3,$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r54      r28     null:0  0x0            0x02403500           {A@2,$12} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r87.0<1>:f    r60.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted}
        add (8|M0)               r81.0<1>:f    r80.0<1;1,0>:f    r25.0<1;1,0>:f   {Compacted}
        add (8|M0)               r80.0<1>:f    r61.0<1;1,0>:f    r24.0<1;1,0>:f   {Compacted}
        send.slm (8|M0)          r58      r27     null:0  0x0            0x02403500           {A@1,$15} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r62.0<1;0>:f      r92.0<1>:f
        mul (8|M0)               acc3.0<1>:f   r67.0<1;1,0>:f    r101.0<1;1,0>:f  {Compacted,$5.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r65.0<1;0>:f      r91.0<1>:f
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r66.0<1;0>:f      r100.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     acc0.0<1;0>:f     r90.0<1>:f
        sync.nop                             null                             {Compacted,$10.src}
        mul (8|M0)               r41.0<1>:f    r63.0<1;1,0>:f    r117.0<1;1,0>:f  {Compacted,$7.dst}
        mul (8|M0)               r45.0<1>:f    r63.0<1;1,0>:f    r97.0<1;1,0>:f   {Compacted,$8.dst}
        mul (8|M0)               r33.0<1>:f    r63.0<1;1,0>:f    r109.0<1;1,0>:f  {Compacted,$10.dst}
        mul (8|M0)               r39.0<1>:f    r63.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               r25.0<1>:f    acc3.0<1;0>:f     r68.0<1;0>:f      r99.0<1>:f
        mul (8|M0)               r40.0<1>:f    r63.0<1;1,0>:f    r105.0<1;1,0>:f  {Compacted,$9.dst}
        add (8|M0)               r53.0<1>:f    r53.0<1;1,0>:f    acc2.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   r63.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted,$15.dst}
        mul (8|M0)               acc3.0<1>:f   r63.0<1;1,0>:f    r57.0<1;1,0>:f   {Compacted,$12.dst}
        mad (8|M0)               r23.0<1>:f    r25.0<1;0>:f      r69.0<1;0>:f      r98.0<1>:f       {Compacted,F@5}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r62.0<1;0>:f      r60.0<1>:f
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r62.0<1;0>:f      r56.0<1>:f
        mad (8|M0)               r37.0<1>:f    r39.0<1;0>:f      r62.0<1;0>:f      r48.0<1>:f       {Compacted}
        mad (8|M0)               r25.0<1>:f    r45.0<1;0>:f      r62.0<1;0>:f      r96.0<1>:f       {Compacted}
        mad (8|M0)               r24.0<1>:f    r40.0<1;0>:f      r62.0<1;0>:f      r104.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r33.0<1>:f    r33.0<1;0>:f      r62.0<1;0>:f      r108.0<1>:f      {Compacted}
        mad (8|M0)               r22.0<1>:f    r41.0<1;0>:f      r62.0<1;0>:f      r116.0<1>:f      {Compacted}
        add (8|M0)               r26.0<1>:d    r52.0<1;1,0>:d    768:w               {Compacted}
        add (8|M0)               r53.0<1>:f    r53.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r65.0<1;0>:f      r59.0<1>:f
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r65.0<1;0>:f      r55.0<1>:f
        mad (8|M0)               r32.0<1>:f    r37.0<1;0>:f      r65.0<1;0>:f      r47.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r25.0<1>:f    r25.0<1;0>:f      r65.0<1;0>:f      r95.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r24.0<1>:f    r24.0<1;0>:f      r65.0<1;0>:f      r103.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r23.0<1>:f    r33.0<1;0>:f      r65.0<1;0>:f      r107.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r22.0<1>:f    r22.0<1;0>:f      r65.0<1;0>:f      r115.0<1>:f      {Compacted,F@7}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r98      r26     null:0  0x0            0x02403500           {$0} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     acc0.0<1;0>:f     r58.0<1>:f
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     acc0.0<1;0>:f     r54.0<1>:f
        mad (8|M0)               r27.0<1>:f    r32.0<1;0>:f      acc0.0<1;0>:f     r46.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r25.0<1>:f    r25.0<1;0>:f      acc0.0<1;0>:f     r94.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r24.0<1>:f    r24.0<1;0>:f      acc0.0<1;0>:f     r102.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r23.0<1>:f    r23.0<1;0>:f      acc0.0<1;0>:f     r106.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r22.0<1>:f    r22.0<1;0>:f      acc0.0<1;0>:f     r114.0<1>:f      {Compacted,F@7}
        add (8|M0)               r30.0<1>:d    r52.0<1;1,0>:d    5760:w
        add (8|M0)               r59.0<1>:d    r52.0<1;1,0>:d    7808:w
        add (8|M0)               r26.0<1>:d    r52.0<1;1,0>:d    1664:w               {Compacted,$0.src}
        add (8|M0)               r58.0<1>:d    r52.0<1;1,0>:d    6784:w               {F@7}
        add (8|M0)               r86.0<1>:f    r86.0<1;1,0>:f    acc2.0<1;1,0>:f
        add (8|M0)               r85.0<1>:f    r85.0<1;1,0>:f    acc3.0<1;1,0>:f
        add (8|M0)               r82.0<1>:f    r82.0<1;1,0>:f    r27.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r29.0<1>:d    r52.0<1;1,0>:d    4736:w
        add (8|M0)               r28.0<1>:d    r52.0<1;1,0>:d    3712:w
        add (8|M0)               r27.0<1>:d    r52.0<1;1,0>:d    2688:w               {F@1}
        send.slm (8|M0)          r110     r30     null:0  0x0            0x02403500           {A@7,$1} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r122     r59     null:0  0x0            0x02403500           {A@6,$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r106     r26     null:0  0x0            0x02403500           {A@5,$3} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r118     r58     null:0  0x0            0x02403500           {A@4,$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r114     r29     null:0  0x0            0x02403500           {A@3,$5} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r90      r28     null:0  0x0            0x02403500           {A@2,$6} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r94      r27     null:0  0x0            0x02403500           {A@1,$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r89.0<1>:d    r52.0<1;1,0>:d    2816:w
        add (8|M0)               r81.0<1>:f    r81.0<1;1,0>:f    r25.0<1;1,0>:f   {Compacted}
        add (8|M0)               r25.0<1>:d    r52.0<1;1,0>:d    1792:w               {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r70.0<1;1,0>:f    r101.0<1;1,0>:f  {Compacted,$0.dst}
        sync.nop                             null                             {Compacted,I@2}
        send.slm (8|M0)          r102     r89     null:0  0x0            0x02403500           {$8} // wr:1+0, rd:4; load.slm.d32x4.a32
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r62      r25     null:0  0x0            0x02403500           {$9} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r80.0<1>:f    r80.0<1;1,0>:f    r24.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r78.0<1;0>:f      r100.0<1>:f
        add (8|M0)               r87.0<1>:f    r87.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r49.0<1>:f    r67.0<1;1,0>:f    r113.0<1;1,0>:f  {Compacted,$1.dst}
        sync.nop                             null                             {Compacted,$5.src}
        mul (8|M0)               r29.0<1>:f    r67.0<1;1,0>:f    r125.0<1;1,0>:f  {Compacted,$2.dst}
        mul (8|M0)               r57.0<1>:f    r67.0<1;1,0>:f    r121.0<1;1,0>:f  {Compacted,$4.dst}
        mul (8|M0)               r41.0<1>:f    r67.0<1;1,0>:f    r117.0<1;1,0>:f  {Compacted,$5.dst}
        mul (8|M0)               r45.0<1>:f    r67.0<1;1,0>:f    r93.0<1;1,0>:f   {Compacted,$6.dst}
        mul (8|M0)               acc3.0<1>:f   r67.0<1;1,0>:f    r109.0<1;1,0>:f  {Compacted,$3.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r77.0<1;0>:f      r99.0<1>:f
        mul (8|M0)               acc0.0<1>:f   r67.0<1;1,0>:f    r97.0<1;1,0>:f   {Compacted,$7.dst}
        add (8|M0)               r88.0<1>:f    r88.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r76.0<1;0>:f      r98.0<1>:f
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r66.0<1;0>:f      r108.0<1>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r66.0<1;0>:f      r96.0<1>:f
        mad (8|M0)               r37.0<1>:f    r45.0<1;0>:f      r66.0<1;0>:f      r92.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r33.0<1>:f    r41.0<1;0>:f      r66.0<1;0>:f      r116.0<1>:f      {Compacted}
        mad (8|M0)               r36.0<1>:f    r49.0<1;0>:f      r66.0<1;0>:f      r112.0<1>:f      {Compacted}
        mad (8|M0)               r23.0<1>:f    r57.0<1;0>:f      r66.0<1;0>:f      r120.0<1>:f      {Compacted}
        mad (8|M0)               r29.0<1>:f    r29.0<1;0>:f      r66.0<1;0>:f      r124.0<1>:f      {Compacted}
        mul (8|M0)               r28.0<1>:f    r70.0<1;1,0>:f    r105.0<1;1,0>:f  {Compacted,$8.dst}
        add (8|M0)               r53.0<1>:f    r53.0<1;1,0>:f    acc2.0<1;1,0>:f
        mad (8|M0)               r25.0<1>:f    acc3.0<1;0>:f     r68.0<1;0>:f      r107.0<1>:f      {$9.src}
        mad (8|M0)               r24.0<1>:f    acc0.0<1;0>:f     r68.0<1;0>:f      r95.0<1>:f
        mad (8|M0)               acc2.0<1>:f   r37.0<1;0>:f      r68.0<1;0>:f      r91.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r40.0<1>:f    r33.0<1;0>:f      r68.0<1;0>:f      r115.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r36.0<1>:f    r36.0<1;0>:f      r68.0<1;0>:f      r111.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r33.0<1>:f    r23.0<1;0>:f      r68.0<1;0>:f      r119.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r32.0<1>:f    r29.0<1;0>:f      r68.0<1;0>:f      r123.0<1>:f      {Compacted,F@7}
        mul (8|M0)               acc3.0<1>:f   r70.0<1;1,0>:f    r65.0<1;1,0>:f   {Compacted,$9.dst}
        add (8|M0)               r46.0<1>:d    r52.0<1;1,0>:d    7936:w
        mad (8|M0)               r23.0<1>:f    acc3.0<1;0>:f     r78.0<1;0>:f      r64.0<1>:f
        mad (8|M0)               acc0.0<1>:f   r28.0<1;0>:f      r78.0<1;0>:f      r104.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r25.0<1>:f    r25.0<1;0>:f      r69.0<1;0>:f      r106.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r24.0<1>:f    r24.0<1;0>:f      r69.0<1;0>:f      r94.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r31.0<1>:f    acc2.0<1;0>:f     r69.0<1;0>:f      r90.0<1>:f
        mad (8|M0)               r29.0<1>:f    r40.0<1;0>:f      r69.0<1;0>:f      r114.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r28.0<1>:f    r36.0<1;0>:f      r69.0<1;0>:f      r110.0<1>:f      {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   r33.0<1;0>:f      r69.0<1;0>:f      r118.0<1>:f      {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   r32.0<1;0>:f      r69.0<1;0>:f      r122.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r23.0<1>:f    r23.0<1;0>:f      r77.0<1;0>:f      r63.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r77.0<1;0>:f      r103.0<1>:f
        add (8|M0)               r68.0<1>:f    r88.0<1;1,0>:f    acc3.0<1;1,0>:f
        add (8|M0)               r26.0<1>:d    r52.0<1;1,0>:d    896:w               {Compacted}
        add (8|M0)               acc3.0<1>:f   r86.0<1;1,0>:f    r25.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r69.0<1>:f    r87.0<1;1,0>:f    acc2.0<1;1,0>:f
        send.slm (8|M0)          r86      r26     null:0  0x0            0x02403500           {A@1,$10} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r67.0<1>:f    r81.0<1;1,0>:f    r29.0<1;1,0>:f   {Compacted}
        add (8|M0)               r80.0<1>:f    r80.0<1;1,0>:f    r28.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc2.0<1>:f   r23.0<1;0>:f      r76.0<1;0>:f      r62.0<1>:f       {Compacted}
        mad (8|M0)               r22.0<1>:f    acc0.0<1;0>:f     r76.0<1;0>:f      r102.0<1>:f
        add (8|M0)               r27.0<1>:d    r52.0<1;1,0>:d    4864:w
        add (8|M0)               r26.0<1>:d    r52.0<1;1,0>:d    3840:w               {$10.src}
        add (8|M0)               r29.0<1>:d    r52.0<1;1,0>:d    6912:w               {F@4}
        add (8|M0)               r28.0<1>:d    r52.0<1;1,0>:d    5888:w               {F@3}
        send.slm (8|M0)          r124     r46     null:0  0x0            0x02403500           {$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r98      r27     null:0  0x0            0x02403500           {A@4,$12} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r94      r26     null:0  0x0            0x02403500           {A@3,$15} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r106     r29     null:0  0x0            0x02403500           {A@2,$0} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r102     r28     null:0  0x0            0x02403500           {A@1,$1} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r48.0<1>:d    r52.0<1;1,0>:d    3968:w
        add (8|M0)               acc0.0<1>:f   r85.0<1;1,0>:f    r24.0<1;1,0>:f   {Compacted}
        add (8|M0)               r81.0<1>:f    acc3.0<1;1,0>:f   acc2.0<1;1,0>:f
        mul (8|M0)               acc3.0<1>:f   r74.0<1;1,0>:f    r89.0<1;1,0>:f   {Compacted,$10.dst}
        add (8|M0)               r46.0<1>:d    r52.0<1;1,0>:d    2944:w               {$11.src}
        add (8|M0)               r85.0<1>:d    r52.0<1;1,0>:d    4992:w               {F@3}
        add (8|M0)               r25.0<1>:d    r52.0<1;1,0>:d    1920:w               {Compacted}
        send.slm (8|M0)          r54      r48     null:0  0x0            0x02403500           {A@4,$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r58      r46     null:0  0x0            0x02403500           {A@3,$3} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r62      r25     null:0  0x0            0x02403500           {A@1,$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r66.0<1>:f    r82.0<1;1,0>:f    r31.0<1;1,0>:f   {Compacted}
        add (8|M0)               r82.0<1>:f    acc0.0<1;1,0>:f   r22.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     acc1.0<1;0>:f     r88.0<1>:f
        send.slm (8|M0)          r46      r85     null:0  0x0            0x02403500           {$5} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               r45.0<1>:f    r70.0<1;1,0>:f    r127.0<1;1,0>:f  {Compacted,$11.dst}
        mul (8|M0)               r23.0<1>:f    r70.0<1;1,0>:f    r97.0<1;1,0>:f   {Compacted,$15.dst}
        mul (8|M0)               r41.0<1>:f    r70.0<1;1,0>:f    r105.0<1;1,0>:f  {Compacted,$1.dst}
        mul (8|M0)               acc0.0<1>:f   r70.0<1;1,0>:f    r101.0<1;1,0>:f  {Compacted,$12.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r73.0<1;0>:f      r87.0<1>:f
        sync.nop                             null                             {Compacted,$5.src}
        mul (8|M0)               r85.0<1>:f    r70.0<1;1,0>:f    r109.0<1;1,0>:f  {Compacted,$0.dst}
        mul (8|M0)               r32.0<1>:f    r74.0<1;1,0>:f    r57.0<1;1,0>:f   {Compacted,$2.dst}
        mul (8|M0)               r28.0<1>:f    r74.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               r37.0<1>:f    acc3.0<1;0>:f     r72.0<1;0>:f      r86.0<1>:f
        mul (8|M0)               r36.0<1>:f    r74.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted,$5.dst}
        mad (8|M0)               acc3.0<1>:f   r23.0<1;0>:f      r78.0<1;0>:f      r96.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r78.0<1;0>:f      r100.0<1>:f
        mad (8|M0)               acc2.0<1>:f   r41.0<1;0>:f      r78.0<1;0>:f      r104.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r24.0<1>:f    r85.0<1;0>:f      r78.0<1;0>:f      r108.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r22.0<1>:f    r45.0<1;0>:f      r78.0<1;0>:f      r126.0<1>:f      {Compacted}
        mul (8|M0)               r23.0<1>:f    r74.0<1;1,0>:f    r65.0<1;1,0>:f   {Compacted,$4.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r77.0<1;0>:f      r95.0<1>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r77.0<1;0>:f      r99.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r77.0<1;0>:f      r103.0<1>:f
        mad (8|M0)               r24.0<1>:f    r24.0<1;0>:f      r77.0<1;0>:f      r107.0<1>:f      {Compacted,F@6}
        mad (8|M0)               r33.0<1>:f    r22.0<1;0>:f      r77.0<1;0>:f      r125.0<1>:f      {Compacted,F@6}
        mad (8|M0)               r23.0<1>:f    r23.0<1;0>:f      acc1.0<1;0>:f     r64.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r28.0<1>:f    r28.0<1;0>:f      acc1.0<1;0>:f     r60.0<1>:f       {Compacted}
        mad (8|M0)               r32.0<1>:f    r32.0<1;0>:f      acc1.0<1;0>:f     r56.0<1>:f       {Compacted}
        mad (8|M0)               r22.0<1>:f    r36.0<1;0>:f      acc1.0<1;0>:f     r48.0<1>:f       {Compacted}
        mad (8|M0)               r29.0<1>:f    acc3.0<1;0>:f     r76.0<1;0>:f      r94.0<1>:f
        mad (8|M0)               r27.0<1>:f    acc0.0<1;0>:f     r76.0<1;0>:f      r98.0<1>:f
        mad (8|M0)               r31.0<1>:f    acc2.0<1;0>:f     r76.0<1;0>:f      r102.0<1>:f
        mad (8|M0)               acc2.0<1>:f   r24.0<1;0>:f      r76.0<1;0>:f      r106.0<1>:f      {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   r33.0<1;0>:f      r76.0<1;0>:f      r124.0<1>:f      {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   r23.0<1;0>:f      r73.0<1;0>:f      r63.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r28.0<1>:f    r28.0<1;0>:f      r73.0<1;0>:f      r59.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r26.0<1>:f    r32.0<1;0>:f      r73.0<1;0>:f      r55.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r22.0<1>:f    r22.0<1;0>:f      r73.0<1;0>:f      r47.0<1>:f       {Compacted,F@7}
        add (8|M0)               r29.0<1>:f    r66.0<1;1,0>:f    r29.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r27.0<1>:f    r67.0<1;1,0>:f    r27.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r35.0<1>:f    r69.0<1;1,0>:f    acc2.0<1;1,0>:f
        add (8|M0)               r43.0<1>:f    r68.0<1;1,0>:f    acc3.0<1;1,0>:f
        mad (8|M0)               r25.0<1>:f    acc0.0<1;0>:f     r72.0<1;0>:f      r62.0<1>:f
        mad (8|M0)               acc2.0<1>:f   r28.0<1;0>:f      r72.0<1;0>:f      r58.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   r26.0<1;0>:f      r72.0<1;0>:f      r54.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   r22.0<1;0>:f      r72.0<1;0>:f      r46.0<1>:f       {Compacted,F@7}
        add (8|M0)               r38.0<1>:d    r52.0<1;1,0>:d    8064:w
        add (8|M0)               r42.0<1>:f    r29.0<1;1,0>:f    acc3.0<1;1,0>:f  {F@7}
        add (8|M0)               r36.0<1>:f    r27.0<1;1,0>:f    acc0.0<1;1,0>:f  {F@7}
        add (8|M0)               r23.0<1>:d    r52.0<1;1,0>:d    7040:w
        add (8|M0)               r22.0<1>:d    r52.0<1;1,0>:d    6016:w               {F@3}
        send.slm (8|M0)          r46      r38     null:0  0x0            0x02403500           {A@3,$6} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r54      r23     null:0  0x0            0x02403500           {A@2,$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r62      r22     null:0  0x0            0x02403500           {A@1,$8} // wr:1+0, rd:4; load.slm.d32x4.a32
(W)     mov (8|M0)               r38.0<1>:ud   0x0:ud                              {$6.src}
        add (8|M0)               r38.0<1>:f    r53.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,I@1}
        add (8|M0)               r40.0<1>:f    r81.0<1;1,0>:f    r25.0<1;1,0>:f   {Compacted}
        add (8|M0)               r41.0<1>:f    r82.0<1;1,0>:f    acc2.0<1;1,0>:f
        mul (8|M0)               acc0.0<1>:f   r74.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted,$6.dst}
        mul (8|M0)               acc2.0<1>:f   r74.0<1;1,0>:f    r57.0<1;1,0>:f   {Compacted,$7.dst}
        mul (8|M0)               acc3.0<1>:f   r74.0<1;1,0>:f    r65.0<1;1,0>:f   {Compacted,$8.dst}
        cmp (8|M0)    (eq)f1.1   null<1>:w     r75.0<1;1,0>:w    0:w
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     acc1.0<1;0>:f     r64.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     acc1.0<1;0>:f     r56.0<1>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r48.0<1>:f
(W)     mov (4|M0)               r29.0<1>:ud   r38.4<1;1,0>:ud                  {F@7}
        mad (8|M0)               acc1.0<1>:f   acc3.0<1;0>:f     r73.0<1;0>:f      r63.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r73.0<1;0>:f      r55.0<1>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r73.0<1;0>:f      r47.0<1>:f
(W)     add (4|M0)               r23.0<1>:f    r38.0<1;1,0>:f    r29.0<1;1,0>:f   {I@1}
        add (8|M0)               acc3.0<1>:f   r80.0<1;1,0>:f    r31.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r72.0<1;0>:f      r62.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r72.0<1;0>:f      r54.0<1>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r72.0<1;0>:f      r46.0<1>:f
(W)     add (1|M0)               r23.4<1>:f    r23.0<0;1,0>:f    r23.2<0;1,0>:f   {F@5}
(W)     add (1|M0)               r23.5<1>:f    r23.1<0;1,0>:f    r23.3<0;1,0>:f
        add (8|M0)               r25.0<1>:f    acc3.0<1;1,0>:f   acc1.0<1;1,0>:f
        add (8|M0)               r24.0<1>:f    r35.0<1;1,0>:f    acc2.0<1;1,0>:f
        add (8|M0)               r26.0<1>:f    r43.0<1;1,0>:f    acc0.0<1;1,0>:f
(W)     add (1|M0)               r75.6<1>:f    r23.4<0;1,0>:f    r23.5<0;1,0>:f   {F@4}
(~f1.1) goto (8|M0)                          L11336                  L11336
L11280:
(W)     mul (1|M0)               r23.0<1>:f    r75.6<0;1,0>:f    0.0625:f               {Compacted,F@1}
(W)     shl (1|M0)               r75.6<1>:d    r4.3<0;1,0>:d     5:w               {F@1}
(W)     add (1|M0)               r22.0<1>:d    r75.6<0;1,0>:d    8192:w               {I@1}
(W)     send.slm (1|M0)          null     r22     r23:1   0x0            0x02008504           {A@1,$9} // wr:1+1, rd:0; store.slm.d32x1t.a32
L11336:
        join (8|M0)                          L12832
L11352:
(W)     mov (8|M0)               r23.0<1>:ud   0x0:ud                              {$9.src}
        mov (8|M0)               r23.0<1>:ud   r40.0<1;1,0>:ud
(W)     mov (4|M0)               r22.0<1>:ud   r23.4<1;1,0>:ud                  {I@1}
(W)     add (4|M0)               r22.0<1>:f    r23.0<1;1,0>:f    r22.0<1;1,0>:f   {I@1}
(W)     add (1|M0)               r22.4<1>:f    r22.0<0;1,0>:f    r22.2<0;1,0>:f   {F@1}
(W)     add (1|M0)               r22.5<1>:f    r22.1<0;1,0>:f    r22.3<0;1,0>:f
(W)     add (1|M0)               r75.6<1>:f    r22.4<0;1,0>:f    r22.5<0;1,0>:f   {F@1}
(~f1.1) goto (8|M0)                          L11536                  L11536
L11480:
(W)     mul (1|M0)               r23.0<1>:f    r75.6<0;1,0>:f    0.0625:f               {Compacted,F@1}
(W)     shl (1|M0)               r75.6<1>:d    r4.3<0;1,0>:d     5:w               {F@1}
(W)     add (1|M0)               r22.0<1>:d    r75.6<0;1,0>:d    8196:w               {I@1}
(W)     send.slm (1|M0)          null     r22     r23:1   0x0            0x02008504           {A@1,$10} // wr:1+1, rd:0; store.slm.d32x1t.a32
L11536:
        join (8|M0)                          L12832
L11552:
(W)     mov (8|M0)               r23.0<1>:ud   0x0:ud                              {$10.src}
        mov (8|M0)               r23.0<1>:ud   r41.0<1;1,0>:ud
(W)     mov (4|M0)               r22.0<1>:ud   r23.4<1;1,0>:ud                  {I@1}
(W)     add (4|M0)               r22.0<1>:f    r23.0<1;1,0>:f    r22.0<1;1,0>:f   {I@1}
(W)     add (1|M0)               r22.4<1>:f    r22.0<0;1,0>:f    r22.2<0;1,0>:f   {F@1}
(W)     add (1|M0)               r22.5<1>:f    r22.1<0;1,0>:f    r22.3<0;1,0>:f
(W)     add (1|M0)               r75.6<1>:f    r22.4<0;1,0>:f    r22.5<0;1,0>:f   {F@1}
(~f1.1) goto (8|M0)                          L11736                  L11736
L11680:
(W)     mul (1|M0)               r23.0<1>:f    r75.6<0;1,0>:f    0.0625:f               {Compacted,F@1}
(W)     shl (1|M0)               r75.6<1>:d    r4.3<0;1,0>:d     5:w               {F@1}
(W)     add (1|M0)               r22.0<1>:d    r75.6<0;1,0>:d    8200:w               {I@1}
(W)     send.slm (1|M0)          null     r22     r23:1   0x0            0x02008504           {A@1,$11} // wr:1+1, rd:0; store.slm.d32x1t.a32
L11736:
        join (8|M0)                          L12832
L11752:
(W)     mov (8|M0)               r23.0<1>:ud   0x0:ud                              {$11.src}
        mov (8|M0)               r23.0<1>:ud   r42.0<1;1,0>:ud
(W)     mov (4|M0)               r22.0<1>:ud   r23.4<1;1,0>:ud                  {I@1}
(W)     add (4|M0)               r22.0<1>:f    r23.0<1;1,0>:f    r22.0<1;1,0>:f   {I@1}
(W)     add (1|M0)               r22.4<1>:f    r22.0<0;1,0>:f    r22.2<0;1,0>:f   {F@1}
(W)     add (1|M0)               r22.5<1>:f    r22.1<0;1,0>:f    r22.3<0;1,0>:f
(W)     add (1|M0)               r75.6<1>:f    r22.4<0;1,0>:f    r22.5<0;1,0>:f   {F@1}
(~f1.1) goto (8|M0)                          L11936                  L11936
L11880:
(W)     mul (1|M0)               r23.0<1>:f    r75.6<0;1,0>:f    0.0625:f               {Compacted,F@1}
(W)     shl (1|M0)               r75.6<1>:d    r4.3<0;1,0>:d     5:w               {F@1}
(W)     add (1|M0)               r22.0<1>:d    r75.6<0;1,0>:d    8204:w               {I@1}
(W)     send.slm (1|M0)          null     r22     r23:1   0x0            0x02008504           {A@1,$12} // wr:1+1, rd:0; store.slm.d32x1t.a32
L11936:
        join (8|M0)                          L12832
L11952:
(W)     mov (8|M0)               r23.0<1>:ud   0x0:ud                              {$12.src}
        mov (8|M0)               r23.0<1>:ud   r36.0<1;1,0>:ud
(W)     mov (4|M0)               r22.0<1>:ud   r23.4<1;1,0>:ud                  {I@1}
(W)     add (4|M0)               r22.0<1>:f    r23.0<1;1,0>:f    r22.0<1;1,0>:f   {I@1}
(W)     add (1|M0)               r22.4<1>:f    r22.0<0;1,0>:f    r22.2<0;1,0>:f   {F@1}
(W)     add (1|M0)               r22.5<1>:f    r22.1<0;1,0>:f    r22.3<0;1,0>:f
(W)     add (1|M0)               r75.6<1>:f    r22.4<0;1,0>:f    r22.5<0;1,0>:f   {F@1}
(~f1.1) goto (8|M0)                          L12136                  L12136
L12080:
(W)     mul (1|M0)               r23.0<1>:f    r75.6<0;1,0>:f    0.0625:f               {Compacted,F@1}
(W)     shl (1|M0)               r75.6<1>:d    r4.3<0;1,0>:d     5:w               {F@1}
(W)     add (1|M0)               r22.0<1>:d    r75.6<0;1,0>:d    8208:w               {I@1}
(W)     send.slm (1|M0)          null     r22     r23:1   0x0            0x02008504           {A@1,$15} // wr:1+1, rd:0; store.slm.d32x1t.a32
L12136:
        join (8|M0)                          L12832
L12152:
(W)     mov (8|M0)               r23.0<1>:ud   0x0:ud                              {$15.src}
        mov (8|M0)               r23.0<1>:ud   r25.0<1;1,0>:ud
(W)     mov (4|M0)               r22.0<1>:ud   r23.4<1;1,0>:ud                  {I@1}
(W)     add (4|M0)               r22.0<1>:f    r23.0<1;1,0>:f    r22.0<1;1,0>:f   {I@1}
(W)     add (1|M0)               r22.4<1>:f    r22.0<0;1,0>:f    r22.2<0;1,0>:f   {F@1}
(W)     add (1|M0)               r22.5<1>:f    r22.1<0;1,0>:f    r22.3<0;1,0>:f
(W)     add (1|M0)               r75.6<1>:f    r22.4<0;1,0>:f    r22.5<0;1,0>:f   {F@1}
(~f1.1) goto (8|M0)                          L12336                  L12336
L12280:
(W)     mul (1|M0)               r23.0<1>:f    r75.6<0;1,0>:f    0.0625:f               {Compacted,F@1}
(W)     shl (1|M0)               r75.6<1>:d    r4.3<0;1,0>:d     5:w               {F@1}
(W)     add (1|M0)               r22.0<1>:d    r75.6<0;1,0>:d    8212:w               {I@1}
(W)     send.slm (1|M0)          null     r22     r23:1   0x0            0x02008504           {A@1,$0} // wr:1+1, rd:0; store.slm.d32x1t.a32
L12336:
        join (8|M0)                          L12832
L12352:
(W)     mov (8|M0)               r23.0<1>:ud   0x0:ud                              {$0.src}
        mov (8|M0)               r23.0<1>:ud   r24.0<1;1,0>:ud
(W)     mov (4|M0)               r22.0<1>:ud   r23.4<1;1,0>:ud                  {I@1}
(W)     add (4|M0)               r22.0<1>:f    r23.0<1;1,0>:f    r22.0<1;1,0>:f   {I@1}
(W)     add (1|M0)               r22.4<1>:f    r22.0<0;1,0>:f    r22.2<0;1,0>:f   {F@1}
(W)     add (1|M0)               r22.5<1>:f    r22.1<0;1,0>:f    r22.3<0;1,0>:f
(W)     add (1|M0)               r75.6<1>:f    r22.4<0;1,0>:f    r22.5<0;1,0>:f   {F@1}
(~f1.1) goto (8|M0)                          L12536                  L12536
L12480:
(W)     mul (1|M0)               r23.0<1>:f    r75.6<0;1,0>:f    0.0625:f               {Compacted,F@1}
(W)     shl (1|M0)               r75.6<1>:d    r4.3<0;1,0>:d     5:w               {F@1}
(W)     add (1|M0)               r22.0<1>:d    r75.6<0;1,0>:d    8216:w               {I@1}
(W)     send.slm (1|M0)          null     r22     r23:1   0x0            0x02008504           {A@1,$1} // wr:1+1, rd:0; store.slm.d32x1t.a32
L12536:
        join (8|M0)                          L12832
L12552:
(W)     mov (8|M0)               r23.0<1>:ud   0x0:ud                              {$1.src}
        mov (8|M0)               r23.0<1>:ud   r26.0<1;1,0>:ud
(W)     mov (4|M0)               r22.0<1>:ud   r23.4<1;1,0>:ud                  {I@1}
(W)     add (4|M0)               r22.0<1>:f    r23.0<1;1,0>:f    r22.0<1;1,0>:f   {I@1}
(W)     add (1|M0)               r22.4<1>:f    r22.0<0;1,0>:f    r22.2<0;1,0>:f   {F@1}
(W)     add (1|M0)               r22.5<1>:f    r22.1<0;1,0>:f    r22.3<0;1,0>:f
(W)     add (1|M0)               r75.6<1>:f    r22.4<0;1,0>:f    r22.5<0;1,0>:f   {F@1}
(~f1.1) goto (8|M0)                          L12736                  L12736
L12680:
(W)     mul (1|M0)               r23.0<1>:f    r75.6<0;1,0>:f    0.0625:f               {Compacted,F@1}
(W)     shl (1|M0)               r75.6<1>:d    r4.3<0;1,0>:d     5:w               {F@1}
(W)     add (1|M0)               r22.0<1>:d    r75.6<0;1,0>:d    8220:w               {I@1}
(W)     send.slm (1|M0)          null     r22     r23:1   0x0            0x02008504           {A@1,$14} // wr:1+1, rd:0; store.slm.d32x1t.a32
L12736:
        join (8|M0)                          L12832
L12752:
(W)     add (1|M0)               r75.6<1>:d    r4.3<0;1,0>:d     16:w
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r75.6<0;1,0>:ud   r5.2<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L12832                  L12832
L12800:
(W)     mov (1|M0)               r4.3<1>:d     r75.6<0;1,0>:d
(W)     jmpi                                 L2600
L12832:
        join (8|M0)                          L27568
L12848:
        sync.allrd                           ($0,$1,$9,$10,$11,$12,$13,$14,$15)
(W)     send.slm (1|M0)          r22      r50     null:0  0x0            0x0210001F           {$2} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (8|M0)               null<1>:ud    r22.0<1;1,0>:ud                  {$2.dst}
(W)     mov (1|M0)               r22.2<1>:f    0.0:f                               {Compacted,I@1}
(W)     mov (2|M0)               r22.10<1>:ub  r50.11<0;1,0>:ub                 {F@1}
(W)     send.gtwy (1|M0)         null     r22     null:0  0x0            0x02000004           {A@1,$3} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     cmp (8|M0)    (lt)f0.0   null<1>:uw    r75.20<0;1,0>:ub  0x8:uw
(~f0.0) goto (8|M0)                          L14072                  L14072
L12984:
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r5.5<0;1,0>:ud    r79.0<1;1,0>:ud
(f0.0)  goto (8|M0)                          L13040                  L13040
L13016:
        mov (8|M0)               r25.0<1>:f    -inf:f                               {Compacted}
        goto (8|M0)                          L13040                  L13248
L13040:
        join (8|M0)                          L13248
L13056:
        mov (8|M0)               r24.0<1>:d    r79.0<1;1,0>:d
        mov (8|M0)               r25.0<1>:f    -inf:f                               {Compacted}
L13080:
        shl (8|M0)               r23.0<1>:d    r24.0<1;1,0>:d    5:w               {Compacted,I@1}
(W)     shl (1|M0)               r75.6<1>:d    r5.4<0;1,0>:d     2:w
        or (8|M0)                acc0.0<1>:d   r23.0<1;1,0>:d    r75.6<0;1,0>:d   {I@1}
        add (8|M0)               r23.0<1>:d    acc0.0<1;1,0>:d   8192:w
        sync.nop                             null                             {Compacted,$3.src}
        send.slm (8|M0)          r22      r23     null:0  0x0            0x02100500           {A@1,$4} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$4.dst}
        sel (8|M0)    (ge)f0.0   r25.0<1>:f    r25.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,F@1}
        add (8|M0)               r22.0<1>:d    r24.0<1;1,0>:d    8:w               {Compacted,F@1}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r22.0<1;1,0>:ud   r5.2<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L13248                  L13248
L13216:
        mov (8|M0)               r24.0<1>:d    r22.0<1;1,0>:d
(W)     jmpi                                 L13080
L13248:
        join (8|M0)                          L14072
L13264:
(W)     shl (1|M0)               r75.22<2>:b   r50.8<0;1,0>:b    2:w
(W)     mov (8|M0)               r23.0<1>:f    -inf:f                               {Compacted}
        mov (8|M0)               r23.0<1>:f    r25.0<1;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r26.1<1>:d    r75.22<0;1,0>:ub                 {I@1}
        sync.nop                             null                             {Compacted,$3.src}
(W)     mov (4|M0)               r22.0<1>:ud   r23.4<1;1,0>:ud                  {F@1}
(W)     or (1|M0)                r28.0<1>:d    r26.1<0;1,0>:d    10240:w               {I@2}
(W)     sel (4|M0)    (ge)f0.0   r23.0<1>:f    r23.0<1;1,0>:f    r22.0<1;1,0>:f   {I@2}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.slm (1|M0)          r27      r28     null:0  0x0            0x02108500           {$5} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (2|M0)               r22.0<1>:ud   r23.2<1;1,0>:ud                  {F@1}
(W)     sel (2|M0)    (ge)f0.0   r22.0<1>:f    r23.0<1;1,0>:f    r22.0<1;1,0>:f   {I@1}
(W)     sel (1|M0)    (ge)f0.0   r75.6<1>:f    r22.0<0;1,0>:f    r22.1<0;1,0>:f   {F@1}
        sync.nop                             null                             {Compacted,$5.dst}
(W)     sel (1|M0)    (ge)f0.0   r26.0<1>:f    r27.0<0;1,0>:f    r75.6<0;1,0>:f   {F@1}
(f0.0)  goto (8|M0)                          L13504                  L13504
L13480:
        mov (8|M0)               r25.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L13504                  L13752
L13504:
        join (8|M0)                          L13752
L13520:
        mov (8|M0)               r24.0<1>:d    r79.0<1;1,0>:d
        mov (8|M0)               r25.0<1>:f    0.0:f                               {Compacted}
L13544:
        shl (8|M0)               r22.0<1>:d    r24.0<1;1,0>:d    5:w               {Compacted,I@1}
(W)     shl (1|M0)               r75.6<1>:d    r5.4<0;1,0>:d     2:w               {F@3}
        or (8|M0)                acc0.0<1>:d   r22.0<1;1,0>:d    r75.6<0;1,0>:d   {I@1}
        add (8|M0)               r22.0<1>:d    acc0.0<1;1,0>:d   8192:w
        send.slm (8|M0)          r23      r22     null:0  0x0            0x02100500           {A@1,$6} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc0.0<1>:f   r23.0<1;1,0>:f    -r26.0<0;1,0>:f  {Compacted,$6.dst}
        mul (8|M0)               r23.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f
        math.exp (8|M0)          r23.0<1>:f    r23.0<1;1,0>:f                   {@1,$7}
        send.slm (8|M0)          null     r22     r23:1   0x0            0x02000504           {$7} // wr:1+1, rd:0; store.slm.d32.a32
        add (8|M0)               r22.0<1>:d    r24.0<1;1,0>:d    8:w               {Compacted,$7.src}
        add (8|M0)               r25.0<1>:f    r25.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r22.0<1;1,0>:ud   r5.2<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L13752                  L13752
L13720:
        mov (8|M0)               r24.0<1>:d    r22.0<1;1,0>:d
(W)     jmpi                                 L13544
L13752:
        join (8|M0)                          L14072
L13768:
(W)     mov (8|M0)               r23.0<1>:ud   0x0:ud                              {F@1}
        mov (8|M0)               r23.0<1>:ud   r25.0<1;1,0>:ud
        cmp (8|M0)    (eq)f0.1   null<1>:w     r75.0<1;1,0>:w    0:w
(W)     mov (4|M0)               r22.0<1>:ud   r23.4<1;1,0>:ud                  {I@2}
(W)     add (4|M0)               r22.0<1>:f    r23.0<1;1,0>:f    r22.0<1;1,0>:f   {I@1}
(W)     add (1|M0)               r22.4<1>:f    r22.0<0;1,0>:f    r22.2<0;1,0>:f   {F@1}
(W)     add (1|M0)               r22.5<1>:f    r22.1<0;1,0>:f    r22.3<0;1,0>:f
(W)     add (1|M0)               r22.1<1>:f    r22.4<0;1,0>:f    r22.5<0;1,0>:f   {F@1}
(~f0.1) goto (8|M0)                          L14072                  L14072
L13912:
(W)     add (1|M0)               r75.6<1>:f    r27.0<0;1,0>:f    -r26.0<0;1,0>:f  {Compacted}
(W)     or (1|M0)                r22.0<1>:d    r26.1<0;1,0>:d    10304:w
(W)     mul (1|M0)               r75.6<1>:f    r75.6<0;1,0>:f    1.442695e+00:f               {F@1}
(W)     or (1|M0)                r23.0<1>:d    r26.1<0;1,0>:d    10272:w
        sync.nop                             null                             {Compacted,F@1}
(W)     math.exp (1|M0)          r24.0<1>:f    r75.6<0;1,0>:f                   {$8}
(W)     send.slm (1|M0)          null     r22     r24:1   0x0            0x02008504           {A@2,$8} // wr:1+1, rd:0; store.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$8.src}
(W)     send.slm (1|M0)          r22      r23     null:0  0x0            0x02108500           {A@1,$2} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mad (1|M0)               r22.0<1>:f    r22.1<0;0>:f      r24.0<0;0>:f      r22.0<0>:f       {Compacted,$2.dst}
(W)     send.slm (1|M0)          null     r23     r22:1   0x0            0x02008504           {A@1,$4} // wr:1+1, rd:0; store.slm.d32x1t.a32
(W)     send.slm (1|M0)          null     r28     r26:1   0x0            0x02008504           {$5} // wr:1+1, rd:0; store.slm.d32x1t.a32
L14072:
        join (8|M0)                          L27568
L14088:
        sync.allrd                           ($3,$4)
(W)     send.slm (1|M0)          r22      r50     null:0  0x0            0x0210001F           {$6} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (8|M0)               null<1>:ud    r22.0<1;1,0>:ud                  {$6.dst}
(W)     mov (1|M0)               r22.2<1>:ud   0x0:ud
(W)     mov (2|M0)               r22.10<1>:ub  r50.11<0;1,0>:ub
(W)     send.gtwy (1|M0)         null     r22     null:0  0x0            0x02000004           {A@1,$7} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     mov (1|M0)               r22.0<1>:ud   0x2840:uw                              {$7.src}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r7.6<0;1,0>:d     0:w
(W)     send.slm (1|M0)          r23      r22     null:0  0x0            0x0210C500           {A@2,$9} // wr:1+0, rd:1; load.slm.d32x8t.a32
        mul (8|M0)               r38.0<1>:f    r20.0<1;1,0>:f    r23.0<0;1,0>:f   {Compacted,$9.dst}
        mul (8|M0)               r37.0<1>:f    r21.0<1;1,0>:f    r23.0<0;1,0>:f   {Compacted}
        mul (8|M0)               r36.0<1>:f    r18.0<1;1,0>:f    r23.1<0;1,0>:f   {Compacted}
        mul (8|M0)               r35.0<1>:f    r19.0<1;1,0>:f    r23.1<0;1,0>:f   {Compacted}
        mul (8|M0)               r34.0<1>:f    r16.0<1;1,0>:f    r23.2<0;1,0>:f   {Compacted}
        mul (8|M0)               r33.0<1>:f    r17.0<1;1,0>:f    r23.2<0;1,0>:f   {Compacted}
        mul (8|M0)               r32.0<1>:f    r14.0<1;1,0>:f    r23.3<0;1,0>:f   {Compacted}
        mul (8|M0)               r31.0<1>:f    r15.0<1;1,0>:f    r23.3<0;1,0>:f   {Compacted}
        mul (8|M0)               r30.0<1>:f    r12.0<1;1,0>:f    r23.4<0;1,0>:f   {Compacted}
        mul (8|M0)               r29.0<1>:f    r13.0<1;1,0>:f    r23.4<0;1,0>:f   {Compacted}
        mul (8|M0)               r28.0<1>:f    r10.0<1;1,0>:f    r23.5<0;1,0>:f   {Compacted,$5.src}
        mul (8|M0)               r27.0<1>:f    r11.0<1;1,0>:f    r23.5<0;1,0>:f   {Compacted}
        mul (8|M0)               r26.0<1>:f    r8.0<1;1,0>:f     r23.6<0;1,0>:f   {Compacted}
        mul (8|M0)               r25.0<1>:f    r9.0<1;1,0>:f     r23.6<0;1,0>:f   {Compacted}
        mul (8|M0)               r40.0<1>:f    r2.0<1;1,0>:f     r23.7<0;1,0>:f   {Compacted}
        mul (8|M0)               r41.0<1>:f    r3.0<1;1,0>:f     r23.7<0;1,0>:f   {Compacted}
        mov (8|M0)               r20.0<1>:ud   r38.0<1;1,0>:ud
        mov (8|M0)               r21.0<1>:ud   r37.0<1;1,0>:ud
        mov (8|M0)               r18.0<1>:ud   r36.0<1;1,0>:ud
        mov (8|M0)               r19.0<1>:ud   r35.0<1;1,0>:ud
        mov (8|M0)               r16.0<1>:ud   r34.0<1;1,0>:ud
        mov (8|M0)               r17.0<1>:ud   r33.0<1;1,0>:ud                  {F@7}
        mov (8|M0)               r14.0<1>:ud   r32.0<1;1,0>:ud                  {F@7}
        mov (8|M0)               r15.0<1>:ud   r31.0<1;1,0>:ud                  {F@7}
        mov (8|M0)               r12.0<1>:ud   r30.0<1;1,0>:ud                  {F@7}
        mov (8|M0)               r13.0<1>:ud   r29.0<1;1,0>:ud                  {F@7}
        mov (8|M0)               r10.0<1>:ud   r28.0<1;1,0>:ud                  {F@6}
        mov (8|M0)               r11.0<1>:ud   r27.0<1;1,0>:ud                  {F@5}
        mov (8|M0)               r8.0<1>:f     r26.0<1;1,0>:f                   {Compacted,F@4}
        mov (8|M0)               r9.0<1>:f     r25.0<1;1,0>:f                   {Compacted,F@4}
        mov (8|M0)               r2.0<1>:f     r40.0<1;1,0>:f                   {Compacted,F@4}
        mov (8|M0)               r3.0<1>:f     r41.0<1;1,0>:f                   {Compacted,F@4}
(~f0.1) goto (8|M0)                          L14648                  L14648
L14616:
(W)     mov (1|M0)               r75.6<1>:d    0:w
        goto (8|M0)                          L14648                  L20816
L14648:
        join (8|M0)                          L20816
L14664:
(W)     sel (1|M0)    (lt)f0.0   r7.6<1>:ud    r7.3<0;1,0>:ud    r7.7<0;1,0>:ud
(W)     sel (1|M0)    (lt)f0.0   r7.7<1>:ud    r7.6<0;1,0>:ud    0x40:uw              {I@1}
(W)     add (1|M0)               r83.1<1>:d    r7.7<0;1,0>:d     -1:w               {I@1}
(W)     and (1|M0)               r75.7<1>:d    r7.7<0;1,0>:d     7:w
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r83.1<0;1,0>:ud   0x7:uw              {I@2}
(~f0.0) goto (8|M0)                          L14792                  L14792
L14760:
(W)     mov (1|M0)               r7.6<1>:d     0:w
        goto (8|M0)                          L14792                  L20000
L14792:
        join (8|M0)                          L20000
L14808:
(W)     and (1|M0)               r7.7<1>:d     r7.7<0;1,0>:d     120:w
(W)     mov (2|M0)               r83.4<1>:d    0:w
// Each full group stays inside this span. Derive rows 4..7 by adding
// 4*row_stride, then advance by eight rows. Keep the full dword product for large positions.
(W)     add (1|M0)               r88.1<1>:d    r4.2<0;1,0>:d    r83.4<0;1,0>:d {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r88.1<0;1,0>:d    r4.2<0;1,0>:uw {A@1}
(W)     mach (1|M0)              r87.0<1>:d    r88.1<0;1,0>:d    r4.1<0;1,0>:d
(W)     mul (1|M0)               r88.1<1>:d    r4.7<0;1,0>:d    144:w
(W)     shl (1|M0)               r88.0<1>:d    r4.1<0;1,0>:d    2:w
(W)     add (1|M0)               r90.0<1>:d    r87.0<0;1,0>:d    r88.1<0;1,0>:d {I@2}
(W)     add (1|M0)               r90.1<1>:d    r90.0<0;1,0>:d    r4.1<0;1,0>:d {I@1}
(W)     add (1|M0)               r90.2<1>:d    r90.1<0;1,0>:d    r4.1<0;1,0>:d {I@1}
(W)     add (1|M0)               r90.3<1>:d    r90.2<0;1,0>:d    r4.1<0;1,0>:d {I@1}
(W)     mov (1|M0)               a0.0<1>:ud      r7.0<0;1,0>:d    {A@1}
(W)     shr (1|M0)               r93.0<1>:d      r51.0<0;1,0>:ud    3:w
        add (8|M0)               r94.0<1>:d      r51.0<1;1,0>:d    r6.1<0;1,0>:d
(W)     add3 (1|M0)              r93.0<1>:d      r93.0<0;0>:d      r6.1<0;0>:d       128:w    {I@2}
L14840:
// Eight rows per iteration. SIMD8 lane L reads code byte 8*subgroup+L
// from every row. The scale gather reads one byte per row. SLM supplies
// eight contiguous head weights per row in r101..104 and r124..127.
// Decode rows 4..7 into r113..120 only after rows 0..3 have accumulated.
(W)     shl (1|M0)               r92.0<1>:d    r83.4<0;1,0>:d    5:w {I@1}
(W)     add (1|M0)               r92.0<1>:d    r92.0<0;1,0>:d    8192:w {I@1}
(W)     add (4|M0)               r90.4<1>:d    r90.0<1;1,0>:d    r88.0<0;1,0>:d {I@1}
(W)     add (1|M0)               r56.0<1>:d    r92.0<0;1,0>:d    128:w {I@1}
(W)     send.slm (1|M0)          r101            r92     null:0  0x0            0x0240E500    {A@1,$2}
(W)     send.slm (1|M0)          r124            r56     null:0  0x0            0x0240E500    {A@1,$10}
        add (8|M0)               r95.0<1>:d      r90.0<1;1,0>:d    r93.0<0;1,0>:d    {I@1}
        add (8|M0)               r96.0<1>:d      r94.0<1;1,0>:d    r90.0<0;1,0>:d    {I@1}
        send.ugm (8|M0)          r100            r95     null:0  a0.0        0x22100900    {ExBSO,A@1,$3}
        add (8|M0)               r97.0<1>:d      r94.0<1;1,0>:d    r90.1<0;1,0>:d    {I@1}
        send.ugm (8|M0)          r105            r96     null:0  a0.0        0x22100900    {ExBSO,A@1,$4}
        add (8|M0)               r98.0<1>:d      r94.0<1;1,0>:d    r90.2<0;1,0>:d    {I@1}
        send.ugm (8|M0)          r106            r97     null:0  a0.0        0x22100900    {ExBSO,A@1,$5}
        add (8|M0)               r99.0<1>:d      r94.0<1;1,0>:d    r90.3<0;1,0>:d    {I@1}
        send.ugm (8|M0)          r107            r98     null:0  a0.0        0x22100900    {ExBSO,A@1,$6}
        send.ugm (8|M0)          r108            r99     null:0  a0.0        0x22100900    {ExBSO,A@1,$7}
        add (8|M0)               r52.0<1>:d      r94.0<1;1,0>:d    r90.4<0;1,0>:d    {I@1}
        add (8|M0)               r53.0<1>:d      r94.0<1;1,0>:d    r90.5<0;1,0>:d    {I@1}
        send.ugm (8|M0)          r85            r52     null:0  a0.0        0x22100900    {ExBSO,A@1,$12}
        add (8|M0)               r54.0<1>:d      r94.0<1;1,0>:d    r90.6<0;1,0>:d    {I@1}
        send.ugm (8|M0)          r86            r53     null:0  a0.0        0x22100900    {ExBSO,A@1,$13}
        add (8|M0)               r55.0<1>:d      r94.0<1;1,0>:d    r90.7<0;1,0>:d    {I@1}
        send.ugm (8|M0)          r87            r54     null:0  a0.0        0x22100900    {ExBSO,A@1,$14}
        send.ugm (8|M0)          r89            r55     null:0  a0.0        0x22100900    {ExBSO,A@1,$15}
        mov (8|M0)               r109.0<1>:d     r100.0<4;1,0>:ub    {$3.dst}
        mov (8|M0)               r110.0<1>:f     r100.0<4;1,0>:ub
        shl (8|M0)               r111.0<1>:d     r109.0<1;1,0>:d    20:w    {I@1}
        cmp (8|M0)               (gt)f0.1   null<1>:d r109.0<1;1,0>:d    7:w    {I@1}
        add (8|M0)               r111.0<1>:d     r111.0<1;1,0>:d    1006632960:d    {I@2}
        mul (8|M0)               r110.0<1>:f     r110.0<1;1,0>:f    1.953125e-03:f    {F@1}
        cmp (8|M0)               (eq)f1.1   null<1>:d r109.0<1;1,0>:d    127:w
(f0.1)  sel (8|M0)               r112.0<1>:f     r111.0<1;1,0>:f    r110.0<1;1,0>:f    {A@1}
(f1.1)  mov (8|M0)               r112.0<1>:ud    0x7FFFFFFF:ud    {F@1}
        mov (8|M0)               r105.0<1>:d     r105.0<4;1,0>:ub    {$4.dst}
        shl (8|M0)               r113.0<1>:d     r105.0<1;1,0>:d    22:w    {I@1}
        shl (8|M0)               r121.0<1>:d     r105.0<1;1,0>:d    28:w
        shr (8|M0)               r122.0<1>:d     r105.0<1;1,0>:ud    4:w
        bfn.0xE0 (8|M0)          r113.0<1>:ud    r113.0<1;0>:ud     r121.0<1;0>:ud     r4.0<0>:ud    {I@1}
        shl (8|M0)               r114.0<1>:d     r122.0<1;1,0>:d    22:w    {I@2}
        shl (8|M0)               r123.0<1>:d     r122.0<1;1,0>:d    28:w
        mul (8|M0)               r113.0<1>:f     r113.0<1;1,0>:f    8.507059e+37:f    {I@3}
        bfn.0xE0 (8|M0)          r114.0<1>:ud    r114.0<1;0>:ud     r123.0<1;0>:ud     r4.0<0>:ud    {I@1}
        mul (8|M0)               r114.0<1>:f     r114.0<1;1,0>:f    8.507059e+37:f    {I@1}
        mul (8|M0)               r113.0<1>:f     r113.0<1;1,0>:f    r112.0<0;1,0>:f    {F@2}
        mul (8|M0)               r114.0<1>:f     r114.0<1;1,0>:f    r112.0<0;1,0>:f    {F@2}
        mov (8|M0)               r106.0<1>:d     r106.0<4;1,0>:ub    {$5.dst}
        shl (8|M0)               r115.0<1>:d     r106.0<1;1,0>:d    22:w    {I@1}
        shl (8|M0)               r121.0<1>:d     r106.0<1;1,0>:d    28:w
        shr (8|M0)               r122.0<1>:d     r106.0<1;1,0>:ud    4:w
        bfn.0xE0 (8|M0)          r115.0<1>:ud    r115.0<1;0>:ud     r121.0<1;0>:ud     r4.0<0>:ud    {I@1}
        shl (8|M0)               r116.0<1>:d     r122.0<1;1,0>:d    22:w    {I@2}
        shl (8|M0)               r123.0<1>:d     r122.0<1;1,0>:d    28:w
        mul (8|M0)               r115.0<1>:f     r115.0<1;1,0>:f    8.507059e+37:f    {I@3}
        bfn.0xE0 (8|M0)          r116.0<1>:ud    r116.0<1;0>:ud     r123.0<1;0>:ud     r4.0<0>:ud    {I@1}
        mul (8|M0)               r116.0<1>:f     r116.0<1;1,0>:f    8.507059e+37:f    {I@1}
        mul (8|M0)               r115.0<1>:f     r115.0<1;1,0>:f    r112.1<0;1,0>:f    {F@2}
        mul (8|M0)               r116.0<1>:f     r116.0<1;1,0>:f    r112.1<0;1,0>:f    {F@2}
        mov (8|M0)               r107.0<1>:d     r107.0<4;1,0>:ub    {$6.dst}
        shl (8|M0)               r117.0<1>:d     r107.0<1;1,0>:d    22:w    {I@1}
        shl (8|M0)               r121.0<1>:d     r107.0<1;1,0>:d    28:w
        shr (8|M0)               r122.0<1>:d     r107.0<1;1,0>:ud    4:w
        bfn.0xE0 (8|M0)          r117.0<1>:ud    r117.0<1;0>:ud     r121.0<1;0>:ud     r4.0<0>:ud    {I@1}
        shl (8|M0)               r118.0<1>:d     r122.0<1;1,0>:d    22:w    {I@2}
        shl (8|M0)               r123.0<1>:d     r122.0<1;1,0>:d    28:w
        mul (8|M0)               r117.0<1>:f     r117.0<1;1,0>:f    8.507059e+37:f    {I@3}
        bfn.0xE0 (8|M0)          r118.0<1>:ud    r118.0<1;0>:ud     r123.0<1;0>:ud     r4.0<0>:ud    {I@1}
        mul (8|M0)               r118.0<1>:f     r118.0<1;1,0>:f    8.507059e+37:f    {I@1}
        mul (8|M0)               r117.0<1>:f     r117.0<1;1,0>:f    r112.2<0;1,0>:f    {F@2}
        mul (8|M0)               r118.0<1>:f     r118.0<1;1,0>:f    r112.2<0;1,0>:f    {F@2}
        mov (8|M0)               r108.0<1>:d     r108.0<4;1,0>:ub    {$7.dst}
        shl (8|M0)               r119.0<1>:d     r108.0<1;1,0>:d    22:w    {I@1}
        shl (8|M0)               r121.0<1>:d     r108.0<1;1,0>:d    28:w
        shr (8|M0)               r122.0<1>:d     r108.0<1;1,0>:ud    4:w
        bfn.0xE0 (8|M0)          r119.0<1>:ud    r119.0<1;0>:ud     r121.0<1;0>:ud     r4.0<0>:ud    {I@1}
        shl (8|M0)               r120.0<1>:d     r122.0<1;1,0>:d    22:w    {I@2}
        shl (8|M0)               r123.0<1>:d     r122.0<1;1,0>:d    28:w
        mul (8|M0)               r119.0<1>:f     r119.0<1;1,0>:f    8.507059e+37:f    {I@3}
        bfn.0xE0 (8|M0)          r120.0<1>:ud    r120.0<1;0>:ud     r123.0<1;0>:ud     r4.0<0>:ud    {I@1}
        mul (8|M0)               r120.0<1>:f     r120.0<1;1,0>:f    8.507059e+37:f    {I@1}
        mul (8|M0)               r119.0<1>:f     r119.0<1;1,0>:f    r112.3<0;1,0>:f    {F@2}
        mul (8|M0)               r120.0<1>:f     r120.0<1;1,0>:f    r112.3<0;1,0>:f    {F@2}
        sync.nop                             null                             {F@1}
        sync.nop                             null                             {$2.dst}
        mad (8|M0)               r38.0<1>:f      r38.0<1;0>:f    r113.0<1;0>:f    r101.0<0>:f    {Compacted}
        mad (8|M0)               r36.0<1>:f      r36.0<1;0>:f    r113.0<1;0>:f    r101.1<0>:f    {Compacted}
        mad (8|M0)               r34.0<1>:f      r34.0<1;0>:f    r113.0<1;0>:f    r101.2<0>:f    {Compacted}
        mad (8|M0)               r32.0<1>:f      r32.0<1;0>:f    r113.0<1;0>:f    r101.3<0>:f    {Compacted}
        mad (8|M0)               r30.0<1>:f      r30.0<1;0>:f    r113.0<1;0>:f    r101.4<0>:f    {Compacted}
        mad (8|M0)               r28.0<1>:f      r28.0<1;0>:f    r113.0<1;0>:f    r101.5<0>:f    {Compacted}
        mad (8|M0)               r26.0<1>:f      r26.0<1;0>:f    r113.0<1;0>:f    r101.6<0>:f    {Compacted}
        mad (8|M0)               r40.0<1>:f      r40.0<1;0>:f    r113.0<1;0>:f    r101.7<0>:f    {Compacted}
        mad (8|M0)               r37.0<1>:f      r37.0<1;0>:f    r114.0<1;0>:f    r101.0<0>:f    {Compacted}
        mad (8|M0)               r35.0<1>:f      r35.0<1;0>:f    r114.0<1;0>:f    r101.1<0>:f    {Compacted}
        mad (8|M0)               r33.0<1>:f      r33.0<1;0>:f    r114.0<1;0>:f    r101.2<0>:f    {Compacted}
        mad (8|M0)               r31.0<1>:f      r31.0<1;0>:f    r114.0<1;0>:f    r101.3<0>:f    {Compacted}
        mad (8|M0)               r29.0<1>:f      r29.0<1;0>:f    r114.0<1;0>:f    r101.4<0>:f    {Compacted}
        mad (8|M0)               r27.0<1>:f      r27.0<1;0>:f    r114.0<1;0>:f    r101.5<0>:f    {Compacted}
        mad (8|M0)               r25.0<1>:f      r25.0<1;0>:f    r114.0<1;0>:f    r101.6<0>:f    {Compacted}
        mad (8|M0)               r41.0<1>:f      r41.0<1;0>:f    r114.0<1;0>:f    r101.7<0>:f    {Compacted}
        mad (8|M0)               r38.0<1>:f      r38.0<1;0>:f    r115.0<1;0>:f    r102.0<0>:f    {Compacted}
        mad (8|M0)               r36.0<1>:f      r36.0<1;0>:f    r115.0<1;0>:f    r102.1<0>:f    {Compacted}
        mad (8|M0)               r34.0<1>:f      r34.0<1;0>:f    r115.0<1;0>:f    r102.2<0>:f    {Compacted}
        mad (8|M0)               r32.0<1>:f      r32.0<1;0>:f    r115.0<1;0>:f    r102.3<0>:f    {Compacted}
        mad (8|M0)               r30.0<1>:f      r30.0<1;0>:f    r115.0<1;0>:f    r102.4<0>:f    {Compacted}
        mad (8|M0)               r28.0<1>:f      r28.0<1;0>:f    r115.0<1;0>:f    r102.5<0>:f    {Compacted}
        mad (8|M0)               r26.0<1>:f      r26.0<1;0>:f    r115.0<1;0>:f    r102.6<0>:f    {Compacted}
        mad (8|M0)               r40.0<1>:f      r40.0<1;0>:f    r115.0<1;0>:f    r102.7<0>:f    {Compacted}
        mad (8|M0)               r37.0<1>:f      r37.0<1;0>:f    r116.0<1;0>:f    r102.0<0>:f    {Compacted}
        mad (8|M0)               r35.0<1>:f      r35.0<1;0>:f    r116.0<1;0>:f    r102.1<0>:f    {Compacted}
        mad (8|M0)               r33.0<1>:f      r33.0<1;0>:f    r116.0<1;0>:f    r102.2<0>:f    {Compacted}
        mad (8|M0)               r31.0<1>:f      r31.0<1;0>:f    r116.0<1;0>:f    r102.3<0>:f    {Compacted}
        mad (8|M0)               r29.0<1>:f      r29.0<1;0>:f    r116.0<1;0>:f    r102.4<0>:f    {Compacted}
        mad (8|M0)               r27.0<1>:f      r27.0<1;0>:f    r116.0<1;0>:f    r102.5<0>:f    {Compacted}
        mad (8|M0)               r25.0<1>:f      r25.0<1;0>:f    r116.0<1;0>:f    r102.6<0>:f    {Compacted}
        mad (8|M0)               r41.0<1>:f      r41.0<1;0>:f    r116.0<1;0>:f    r102.7<0>:f    {Compacted}
        mad (8|M0)               r38.0<1>:f      r38.0<1;0>:f    r117.0<1;0>:f    r103.0<0>:f    {Compacted}
        mad (8|M0)               r36.0<1>:f      r36.0<1;0>:f    r117.0<1;0>:f    r103.1<0>:f    {Compacted}
        mad (8|M0)               r34.0<1>:f      r34.0<1;0>:f    r117.0<1;0>:f    r103.2<0>:f    {Compacted}
        mad (8|M0)               r32.0<1>:f      r32.0<1;0>:f    r117.0<1;0>:f    r103.3<0>:f    {Compacted}
        mad (8|M0)               r30.0<1>:f      r30.0<1;0>:f    r117.0<1;0>:f    r103.4<0>:f    {Compacted}
        mad (8|M0)               r28.0<1>:f      r28.0<1;0>:f    r117.0<1;0>:f    r103.5<0>:f    {Compacted}
        mad (8|M0)               r26.0<1>:f      r26.0<1;0>:f    r117.0<1;0>:f    r103.6<0>:f    {Compacted}
        mad (8|M0)               r40.0<1>:f      r40.0<1;0>:f    r117.0<1;0>:f    r103.7<0>:f    {Compacted}
        mad (8|M0)               r37.0<1>:f      r37.0<1;0>:f    r118.0<1;0>:f    r103.0<0>:f    {Compacted}
        mad (8|M0)               r35.0<1>:f      r35.0<1;0>:f    r118.0<1;0>:f    r103.1<0>:f    {Compacted}
        mad (8|M0)               r33.0<1>:f      r33.0<1;0>:f    r118.0<1;0>:f    r103.2<0>:f    {Compacted}
        mad (8|M0)               r31.0<1>:f      r31.0<1;0>:f    r118.0<1;0>:f    r103.3<0>:f    {Compacted}
        mad (8|M0)               r29.0<1>:f      r29.0<1;0>:f    r118.0<1;0>:f    r103.4<0>:f    {Compacted}
        mad (8|M0)               r27.0<1>:f      r27.0<1;0>:f    r118.0<1;0>:f    r103.5<0>:f    {Compacted}
        mad (8|M0)               r25.0<1>:f      r25.0<1;0>:f    r118.0<1;0>:f    r103.6<0>:f    {Compacted}
        mad (8|M0)               r41.0<1>:f      r41.0<1;0>:f    r118.0<1;0>:f    r103.7<0>:f    {Compacted}
        mad (8|M0)               r38.0<1>:f      r38.0<1;0>:f    r119.0<1;0>:f    r104.0<0>:f    {F@1}
        mad (8|M0)               r36.0<1>:f      r36.0<1;0>:f    r119.0<1;0>:f    r104.1<0>:f    {Compacted}
        mad (8|M0)               r34.0<1>:f      r34.0<1;0>:f    r119.0<1;0>:f    r104.2<0>:f    {Compacted}
        mad (8|M0)               r32.0<1>:f      r32.0<1;0>:f    r119.0<1;0>:f    r104.3<0>:f    {Compacted}
        mad (8|M0)               r30.0<1>:f      r30.0<1;0>:f    r119.0<1;0>:f    r104.4<0>:f    {Compacted}
        mad (8|M0)               r28.0<1>:f      r28.0<1;0>:f    r119.0<1;0>:f    r104.5<0>:f    {Compacted}
        mad (8|M0)               r26.0<1>:f      r26.0<1;0>:f    r119.0<1;0>:f    r104.6<0>:f    {Compacted}
        mad (8|M0)               r40.0<1>:f      r40.0<1;0>:f    r119.0<1;0>:f    r104.7<0>:f    {Compacted}
        mad (8|M0)               r37.0<1>:f      r37.0<1;0>:f    r120.0<1;0>:f    r104.0<0>:f    {F@1}
        mad (8|M0)               r35.0<1>:f      r35.0<1;0>:f    r120.0<1;0>:f    r104.1<0>:f    {Compacted}
        mad (8|M0)               r33.0<1>:f      r33.0<1;0>:f    r120.0<1;0>:f    r104.2<0>:f    {Compacted}
        mad (8|M0)               r31.0<1>:f      r31.0<1;0>:f    r120.0<1;0>:f    r104.3<0>:f    {Compacted}
        mad (8|M0)               r29.0<1>:f      r29.0<1;0>:f    r120.0<1;0>:f    r104.4<0>:f    {Compacted}
        mad (8|M0)               r27.0<1>:f      r27.0<1;0>:f    r120.0<1;0>:f    r104.5<0>:f    {Compacted}
        mad (8|M0)               r25.0<1>:f      r25.0<1;0>:f    r120.0<1;0>:f    r104.6<0>:f    {Compacted}
        mad (8|M0)               r41.0<1>:f      r41.0<1;0>:f    r120.0<1;0>:f    r104.7<0>:f    {Compacted}
        mov (8|M0)               r85.0<1>:d     r85.0<4;1,0>:ub    {$12.dst}
        shl (8|M0)               r113.0<1>:d     r85.0<1;1,0>:d    22:w    {I@1}
        shl (8|M0)               r121.0<1>:d     r85.0<1;1,0>:d    28:w
        shr (8|M0)               r122.0<1>:d     r85.0<1;1,0>:ud    4:w
        bfn.0xE0 (8|M0)          r113.0<1>:ud    r113.0<1;0>:ud     r121.0<1;0>:ud     r4.0<0>:ud    {I@1}
        shl (8|M0)               r114.0<1>:d     r122.0<1;1,0>:d    22:w    {I@2}
        shl (8|M0)               r123.0<1>:d     r122.0<1;1,0>:d    28:w
        mul (8|M0)               r113.0<1>:f     r113.0<1;1,0>:f    8.507059e+37:f    {I@3}
        bfn.0xE0 (8|M0)          r114.0<1>:ud    r114.0<1;0>:ud     r123.0<1;0>:ud     r4.0<0>:ud    {I@1}
        mul (8|M0)               r114.0<1>:f     r114.0<1;1,0>:f    8.507059e+37:f    {I@1}
        mul (8|M0)               r113.0<1>:f     r113.0<1;1,0>:f    r112.4<0;1,0>:f    {F@2}
        mul (8|M0)               r114.0<1>:f     r114.0<1;1,0>:f    r112.4<0;1,0>:f    {F@2}
        mov (8|M0)               r86.0<1>:d     r86.0<4;1,0>:ub    {$13.dst}
        shl (8|M0)               r115.0<1>:d     r86.0<1;1,0>:d    22:w    {I@1}
        shl (8|M0)               r121.0<1>:d     r86.0<1;1,0>:d    28:w
        shr (8|M0)               r122.0<1>:d     r86.0<1;1,0>:ud    4:w
        bfn.0xE0 (8|M0)          r115.0<1>:ud    r115.0<1;0>:ud     r121.0<1;0>:ud     r4.0<0>:ud    {I@1}
        shl (8|M0)               r116.0<1>:d     r122.0<1;1,0>:d    22:w    {I@2}
        shl (8|M0)               r123.0<1>:d     r122.0<1;1,0>:d    28:w
        mul (8|M0)               r115.0<1>:f     r115.0<1;1,0>:f    8.507059e+37:f    {I@3}
        bfn.0xE0 (8|M0)          r116.0<1>:ud    r116.0<1;0>:ud     r123.0<1;0>:ud     r4.0<0>:ud    {I@1}
        mul (8|M0)               r116.0<1>:f     r116.0<1;1,0>:f    8.507059e+37:f    {I@1}
        mul (8|M0)               r115.0<1>:f     r115.0<1;1,0>:f    r112.5<0;1,0>:f    {F@2}
        mul (8|M0)               r116.0<1>:f     r116.0<1;1,0>:f    r112.5<0;1,0>:f    {F@2}
        mov (8|M0)               r87.0<1>:d     r87.0<4;1,0>:ub    {$14.dst}
        shl (8|M0)               r117.0<1>:d     r87.0<1;1,0>:d    22:w    {I@1}
        shl (8|M0)               r121.0<1>:d     r87.0<1;1,0>:d    28:w
        shr (8|M0)               r122.0<1>:d     r87.0<1;1,0>:ud    4:w
        bfn.0xE0 (8|M0)          r117.0<1>:ud    r117.0<1;0>:ud     r121.0<1;0>:ud     r4.0<0>:ud    {I@1}
        shl (8|M0)               r118.0<1>:d     r122.0<1;1,0>:d    22:w    {I@2}
        shl (8|M0)               r123.0<1>:d     r122.0<1;1,0>:d    28:w
        mul (8|M0)               r117.0<1>:f     r117.0<1;1,0>:f    8.507059e+37:f    {I@3}
        bfn.0xE0 (8|M0)          r118.0<1>:ud    r118.0<1;0>:ud     r123.0<1;0>:ud     r4.0<0>:ud    {I@1}
        mul (8|M0)               r118.0<1>:f     r118.0<1;1,0>:f    8.507059e+37:f    {I@1}
        mul (8|M0)               r117.0<1>:f     r117.0<1;1,0>:f    r112.6<0;1,0>:f    {F@2}
        mul (8|M0)               r118.0<1>:f     r118.0<1;1,0>:f    r112.6<0;1,0>:f    {F@2}
        mov (8|M0)               r89.0<1>:d     r89.0<4;1,0>:ub    {$15.dst}
        shl (8|M0)               r119.0<1>:d     r89.0<1;1,0>:d    22:w    {I@1}
        shl (8|M0)               r121.0<1>:d     r89.0<1;1,0>:d    28:w
        shr (8|M0)               r122.0<1>:d     r89.0<1;1,0>:ud    4:w
        bfn.0xE0 (8|M0)          r119.0<1>:ud    r119.0<1;0>:ud     r121.0<1;0>:ud     r4.0<0>:ud    {I@1}
        shl (8|M0)               r120.0<1>:d     r122.0<1;1,0>:d    22:w    {I@2}
        shl (8|M0)               r123.0<1>:d     r122.0<1;1,0>:d    28:w
        mul (8|M0)               r119.0<1>:f     r119.0<1;1,0>:f    8.507059e+37:f    {I@3}
        bfn.0xE0 (8|M0)          r120.0<1>:ud    r120.0<1;0>:ud     r123.0<1;0>:ud     r4.0<0>:ud    {I@1}
        mul (8|M0)               r120.0<1>:f     r120.0<1;1,0>:f    8.507059e+37:f    {I@1}
        mul (8|M0)               r119.0<1>:f     r119.0<1;1,0>:f    r112.7<0;1,0>:f    {F@2}
        mul (8|M0)               r120.0<1>:f     r120.0<1;1,0>:f    r112.7<0;1,0>:f    {F@2}
        sync.nop                             null                             {F@1}
        sync.nop                             null                             {$10.dst}
        mad (8|M0)               r38.0<1>:f      r38.0<1;0>:f    r113.0<1;0>:f    r124.0<0>:f    {Compacted}
        mad (8|M0)               r36.0<1>:f      r36.0<1;0>:f    r113.0<1;0>:f    r124.1<0>:f    {Compacted}
        mad (8|M0)               r34.0<1>:f      r34.0<1;0>:f    r113.0<1;0>:f    r124.2<0>:f    {Compacted}
        mad (8|M0)               r32.0<1>:f      r32.0<1;0>:f    r113.0<1;0>:f    r124.3<0>:f    {Compacted}
        mad (8|M0)               r30.0<1>:f      r30.0<1;0>:f    r113.0<1;0>:f    r124.4<0>:f    {Compacted}
        mad (8|M0)               r28.0<1>:f      r28.0<1;0>:f    r113.0<1;0>:f    r124.5<0>:f    {Compacted}
        mad (8|M0)               r26.0<1>:f      r26.0<1;0>:f    r113.0<1;0>:f    r124.6<0>:f    {Compacted}
        mad (8|M0)               r40.0<1>:f      r40.0<1;0>:f    r113.0<1;0>:f    r124.7<0>:f    {Compacted}
        mad (8|M0)               r37.0<1>:f      r37.0<1;0>:f    r114.0<1;0>:f    r124.0<0>:f    {Compacted}
        mad (8|M0)               r35.0<1>:f      r35.0<1;0>:f    r114.0<1;0>:f    r124.1<0>:f    {Compacted}
        mad (8|M0)               r33.0<1>:f      r33.0<1;0>:f    r114.0<1;0>:f    r124.2<0>:f    {Compacted}
        mad (8|M0)               r31.0<1>:f      r31.0<1;0>:f    r114.0<1;0>:f    r124.3<0>:f    {Compacted}
        mad (8|M0)               r29.0<1>:f      r29.0<1;0>:f    r114.0<1;0>:f    r124.4<0>:f    {Compacted}
        mad (8|M0)               r27.0<1>:f      r27.0<1;0>:f    r114.0<1;0>:f    r124.5<0>:f    {Compacted}
        mad (8|M0)               r25.0<1>:f      r25.0<1;0>:f    r114.0<1;0>:f    r124.6<0>:f    {Compacted}
        mad (8|M0)               r41.0<1>:f      r41.0<1;0>:f    r114.0<1;0>:f    r124.7<0>:f    {Compacted}
        mad (8|M0)               r38.0<1>:f      r38.0<1;0>:f    r115.0<1;0>:f    r125.0<0>:f    {Compacted}
        mad (8|M0)               r36.0<1>:f      r36.0<1;0>:f    r115.0<1;0>:f    r125.1<0>:f    {Compacted}
        mad (8|M0)               r34.0<1>:f      r34.0<1;0>:f    r115.0<1;0>:f    r125.2<0>:f    {Compacted}
        mad (8|M0)               r32.0<1>:f      r32.0<1;0>:f    r115.0<1;0>:f    r125.3<0>:f    {Compacted}
        mad (8|M0)               r30.0<1>:f      r30.0<1;0>:f    r115.0<1;0>:f    r125.4<0>:f    {Compacted}
        mad (8|M0)               r28.0<1>:f      r28.0<1;0>:f    r115.0<1;0>:f    r125.5<0>:f    {Compacted}
        mad (8|M0)               r26.0<1>:f      r26.0<1;0>:f    r115.0<1;0>:f    r125.6<0>:f    {Compacted}
        mad (8|M0)               r40.0<1>:f      r40.0<1;0>:f    r115.0<1;0>:f    r125.7<0>:f    {Compacted}
        mad (8|M0)               r37.0<1>:f      r37.0<1;0>:f    r116.0<1;0>:f    r125.0<0>:f    {Compacted}
        mad (8|M0)               r35.0<1>:f      r35.0<1;0>:f    r116.0<1;0>:f    r125.1<0>:f    {Compacted}
        mad (8|M0)               r33.0<1>:f      r33.0<1;0>:f    r116.0<1;0>:f    r125.2<0>:f    {Compacted}
        mad (8|M0)               r31.0<1>:f      r31.0<1;0>:f    r116.0<1;0>:f    r125.3<0>:f    {Compacted}
        mad (8|M0)               r29.0<1>:f      r29.0<1;0>:f    r116.0<1;0>:f    r125.4<0>:f    {Compacted}
        mad (8|M0)               r27.0<1>:f      r27.0<1;0>:f    r116.0<1;0>:f    r125.5<0>:f    {Compacted}
        mad (8|M0)               r25.0<1>:f      r25.0<1;0>:f    r116.0<1;0>:f    r125.6<0>:f    {Compacted}
        mad (8|M0)               r41.0<1>:f      r41.0<1;0>:f    r116.0<1;0>:f    r125.7<0>:f    {Compacted}
        mad (8|M0)               r38.0<1>:f      r38.0<1;0>:f    r117.0<1;0>:f    r126.0<0>:f    {Compacted}
        mad (8|M0)               r36.0<1>:f      r36.0<1;0>:f    r117.0<1;0>:f    r126.1<0>:f    {Compacted}
        mad (8|M0)               r34.0<1>:f      r34.0<1;0>:f    r117.0<1;0>:f    r126.2<0>:f    {Compacted}
        mad (8|M0)               r32.0<1>:f      r32.0<1;0>:f    r117.0<1;0>:f    r126.3<0>:f    {Compacted}
        mad (8|M0)               r30.0<1>:f      r30.0<1;0>:f    r117.0<1;0>:f    r126.4<0>:f    {Compacted}
        mad (8|M0)               r28.0<1>:f      r28.0<1;0>:f    r117.0<1;0>:f    r126.5<0>:f    {Compacted}
        mad (8|M0)               r26.0<1>:f      r26.0<1;0>:f    r117.0<1;0>:f    r126.6<0>:f    {Compacted}
        mad (8|M0)               r40.0<1>:f      r40.0<1;0>:f    r117.0<1;0>:f    r126.7<0>:f    {Compacted}
        mad (8|M0)               r37.0<1>:f      r37.0<1;0>:f    r118.0<1;0>:f    r126.0<0>:f    {Compacted}
        mad (8|M0)               r35.0<1>:f      r35.0<1;0>:f    r118.0<1;0>:f    r126.1<0>:f    {Compacted}
        mad (8|M0)               r33.0<1>:f      r33.0<1;0>:f    r118.0<1;0>:f    r126.2<0>:f    {Compacted}
        mad (8|M0)               r31.0<1>:f      r31.0<1;0>:f    r118.0<1;0>:f    r126.3<0>:f    {Compacted}
        mad (8|M0)               r29.0<1>:f      r29.0<1;0>:f    r118.0<1;0>:f    r126.4<0>:f    {Compacted}
        mad (8|M0)               r27.0<1>:f      r27.0<1;0>:f    r118.0<1;0>:f    r126.5<0>:f    {Compacted}
        mad (8|M0)               r25.0<1>:f      r25.0<1;0>:f    r118.0<1;0>:f    r126.6<0>:f    {Compacted}
        mad (8|M0)               r41.0<1>:f      r41.0<1;0>:f    r118.0<1;0>:f    r126.7<0>:f    {Compacted}
        mad (8|M0)               r38.0<1>:f      r38.0<1;0>:f    r119.0<1;0>:f    r127.0<0>:f    {F@1}
        mad (8|M0)               r36.0<1>:f      r36.0<1;0>:f    r119.0<1;0>:f    r127.1<0>:f    {Compacted}
        mad (8|M0)               r34.0<1>:f      r34.0<1;0>:f    r119.0<1;0>:f    r127.2<0>:f    {Compacted}
        mad (8|M0)               r32.0<1>:f      r32.0<1;0>:f    r119.0<1;0>:f    r127.3<0>:f    {Compacted}
        mad (8|M0)               r30.0<1>:f      r30.0<1;0>:f    r119.0<1;0>:f    r127.4<0>:f    {Compacted}
        mad (8|M0)               r28.0<1>:f      r28.0<1;0>:f    r119.0<1;0>:f    r127.5<0>:f    {Compacted}
        mad (8|M0)               r26.0<1>:f      r26.0<1;0>:f    r119.0<1;0>:f    r127.6<0>:f    {Compacted}
        mad (8|M0)               r40.0<1>:f      r40.0<1;0>:f    r119.0<1;0>:f    r127.7<0>:f    {Compacted}
        mad (8|M0)               r37.0<1>:f      r37.0<1;0>:f    r120.0<1;0>:f    r127.0<0>:f    {F@1}
        mad (8|M0)               r35.0<1>:f      r35.0<1;0>:f    r120.0<1;0>:f    r127.1<0>:f    {Compacted}
        mad (8|M0)               r33.0<1>:f      r33.0<1;0>:f    r120.0<1;0>:f    r127.2<0>:f    {Compacted}
        mad (8|M0)               r31.0<1>:f      r31.0<1;0>:f    r120.0<1;0>:f    r127.3<0>:f    {Compacted}
        mad (8|M0)               r29.0<1>:f      r29.0<1;0>:f    r120.0<1;0>:f    r127.4<0>:f    {Compacted}
        mad (8|M0)               r27.0<1>:f      r27.0<1;0>:f    r120.0<1;0>:f    r127.5<0>:f    {Compacted}
        mad (8|M0)               r25.0<1>:f      r25.0<1;0>:f    r120.0<1;0>:f    r127.6<0>:f    {Compacted}
        mad (8|M0)               r41.0<1>:f      r41.0<1;0>:f    r120.0<1;0>:f    r127.7<0>:f    {Compacted}
(W)     add (4|M0)               r90.0<1>:d    r90.4<1;1,0>:d    r88.0<0;1,0>:d
(W)     add (1|M0)               r7.6<1>:d     r83.4<0;1,0>:d    8:w
(W)     mov (1|M0)               r83.4<1>:d    r7.6<0;1,0>:d {I@1}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r7.6<0;1,0>:d     r7.7<0;1,0>:d {I@2}
        sync.nop                             null                             {F@1}
(~f1.1) goto.b (8|M0)                        L19768                  L14840
L19768:
        join (8|M0)                          L20000
L19784:
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r75.7<0;1,0>:d    0:w
        mov (8|M0)               r20.0<1>:ud   r38.0<1;1,0>:ud
        mov (8|M0)               r21.0<1>:ud   r37.0<1;1,0>:ud                  {A@7}
        mov (8|M0)               r18.0<1>:ud   r36.0<1;1,0>:ud
        mov (8|M0)               r19.0<1>:ud   r35.0<1;1,0>:ud                  {F@6}
        mov (8|M0)               r16.0<1>:ud   r34.0<1;1,0>:ud
        mov (8|M0)               r17.0<1>:ud   r33.0<1;1,0>:ud                  {F@5}
        mov (8|M0)               r14.0<1>:ud   r32.0<1;1,0>:ud                  {F@1}
        mov (8|M0)               r15.0<1>:f    r31.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r12.0<1>:f    r30.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r13.0<1>:f    r29.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r10.0<1>:f    r28.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r11.0<1>:f    r27.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r8.0<1>:f     r26.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r9.0<1>:f     r25.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r2.0<1>:f     r40.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r3.0<1>:f     r41.0<1;1,0>:f                   {Compacted}
(f1.1)  goto (8|M0)                          L20000                  L20784
L20000:
        join (8|M0)                          L20784
L20016:
(W)     mov (1|M0)               r83.1<1>:d    0:w
L20032:
(W)     add (1|M0)               r7.7<1>:d     r4.2<0;1,0>:d     r7.6<0;1,0>:d
(W)     mul (1|M0)               r22.1<1>:d    r4.7<0;1,0>:d     144:w
(W)     mul (1|M0)               acc0.0<1>:d   r7.7<0;1,0>:d     r4.2<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r22.0<1>:d    r7.7<0;1,0>:d     r4.1<0;1,0>:d
        shr (8|M0)               r24.0<1>:ud   r51.0<1;1,0>:ud   3:w
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r22.2<1>:d    r22.1<0;1,0>:d    r22.0<0;1,0>:d   {I@3}
(W)     add3 (1|M0)              r7.7<1>:d     r6.1<0;0>:d       r22.1<0;0>:d      r22.0<0>:d
        add3 (8|M0)              r25.0<1>:d    r6.1<0;0>:d       r22.2<0;0>:d      r51.0<1>:d       {A@2}
        add3 (8|M0)              r22.0<1>:d    r7.7<0;0>:d       r24.0<1;0>:d      128:w               {I@2}
        send.ugm (8|M0)          r23      r25     null:0  a0.0        0x22100900           {ExBSO,A@2,$2} // wr:1+0, rd:1; load.ugm.d8u32.a32.bss[a0.0]
        send.ugm (8|M0)          r25      r22     null:0  a0.0        0x22100900           {ExBSO,A@1,$6} // wr:1+0, rd:1; load.ugm.d8u32.a32.bss[a0.0]
(W)     shl (1|M0)               r7.7<1>:d     r7.6<0;1,0>:d     5:w
(W)     add (1|M0)               r83.1<1>:d    r83.1<0;1,0>:d    1:w               {Compacted}
(W)     add (1|M0)               r29.0<1>:d    r7.7<0;1,0>:d     8192:w               {I@2}
(W)     add (1|M0)               r27.0<1>:d    r7.7<0;1,0>:d     8208:w
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r83.1<0;1,0>:d    r75.7<0;1,0>:d   {I@3}
(W)     add (1|M0)               r7.6<1>:d     r7.6<0;1,0>:d     1:w
        mov (8|M0)               r24.0<1>:d    r23.0<4;1,0>:ub                  {$2.dst}
        mov (8|M0)               r23.0<1>:d    r25.0<4;1,0>:ub                  {$6.dst}
        cmp (8|M0)    (gt)f0.1   null<1>:uw    r25.0<4;1,0>:ub   0x7:uw
        shl (8|M0)               r26.0<1>:d    r24.0<1;1,0>:d    22:w               {Compacted,I@3}
        shl (8|M0)               r28.0<1>:d    r24.0<1;1,0>:d    28:w               {Compacted}
        shl (8|M0)               r23.0<1>:d    r23.0<1;1,0>:d    20:w               {Compacted,I@4}
        shr (8|M0)               r24.0<1>:ud   r24.0<1;1,0>:ud   4:w
        mov (8|M0)               r22.0<1>:f    r25.0<4;1,0>:ub                  {Compacted}
        add (8|M0)               r23.0<1>:d    r23.0<1;1,0>:d    1006632960:d               {I@2}
        shl (8|M0)               r30.0<1>:d    r24.0<1;1,0>:d    22:w               {Compacted,I@2}
        shl (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    28:w               {Compacted}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r25.0<4;1,0>:b    127:w
        mul (8|M0)               r22.0<1>:f    r22.0<1;1,0>:f    1.953125e-03:f               {Compacted,F@1}
        bfn.0xE0 (8|M0)          r25.0<1>:ud   r30.0<1;0>:ud     r24.0<1;0>:ud     r4.0<0>:ud       {I@2} // (s0|s1)&s2
(W)     send.slm (1|M0)          r24      r29     null:0  0x0            0x0210B500           {A@1,$7} // wr:1+0, rd:1; load.slm.d32x4t.a32
(f0.1)  mov (8|M0)               r22.0<1>:f    r23.0<1;1,0>:f
(W)     send.slm (1|M0)          r23      r27     null:0  0x0            0x0210B500           {A@1,$8} // wr:1+0, rd:1; load.slm.d32x4t.a32
        bfn.0xE0 (8|M0)          r26.0<1>:ud   r26.0<1;0>:ud     r28.0<1;0>:ud     r4.0<0>:ud       // (s0|s1)&s2
        mul (8|M0)               acc0.0<1>:f   r25.0<1;1,0>:f    8.507059e+37:f               {Compacted}
(f0.0)  mov (8|M0)               r22.0<1>:f    qnan(0x3FFFFF):f
        mul (8|M0)               acc1.0<1>:f   r26.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@1}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r22.0<1;1,0>:f   {Compacted,F@2}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r22.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r20.0<1>:f    r20.0<1;0>:f      acc1.0<1;0>:f     r24.0<0>:f       {Compacted,$7.dst}
        mad (8|M0)               r18.0<1>:f    r18.0<1;0>:f      acc1.0<1;0>:f     r24.1<0>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r16.0<1;0>:f      acc1.0<1;0>:f     r24.2<0>:f       {Compacted}
        mad (8|M0)               r14.0<1>:f    r14.0<1;0>:f      acc1.0<1;0>:f     r24.3<0>:f       {Compacted}
        mad (8|M0)               r12.0<1>:f    r12.0<1;0>:f      acc1.0<1;0>:f     r23.0<0>:f       {Compacted,$8.dst}
        mad (8|M0)               r10.0<1>:f    r10.0<1;0>:f      acc1.0<1;0>:f     r23.1<0>:f       {Compacted}
        mad (8|M0)               r8.0<1>:f     r8.0<1;0>:f       acc1.0<1;0>:f     r23.2<0>:f       {Compacted}
        mad (8|M0)               r2.0<1>:f     r2.0<1;0>:f       acc1.0<1;0>:f     r23.3<0>:f       {Compacted}
        mad (8|M0)               r21.0<1>:f    r21.0<1;0>:f      acc0.0<1;0>:f     r24.0<0>:f       {Compacted}
        mad (8|M0)               r19.0<1>:f    r19.0<1;0>:f      acc0.0<1;0>:f     r24.1<0>:f       {Compacted}
        mad (8|M0)               r17.0<1>:f    r17.0<1;0>:f      acc0.0<1;0>:f     r24.2<0>:f       {Compacted}
        mad (8|M0)               r15.0<1>:f    r15.0<1;0>:f      acc0.0<1;0>:f     r24.3<0>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r13.0<1;0>:f      acc0.0<1;0>:f     r23.0<0>:f       {Compacted}
        mad (8|M0)               r11.0<1>:f    r11.0<1;0>:f      acc0.0<1;0>:f     r23.1<0>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     r9.0<1;0>:f       acc0.0<1;0>:f     r23.2<0>:f       {Compacted}
        mad (8|M0)               r3.0<1>:f     r3.0<1;0>:f       acc0.0<1;0>:f     r23.3<0>:f       {Compacted}
(~f1.0) goto.b (8|M0)                        L20736                  L20032
L20736:
        join (8|M0)                          L20784
L20752:
(W)     mov (1|M0)               r75.6<1>:d    r7.6<0;1,0>:d
        goto (8|M0)                          L20784                  L20816
L20784:
        join (8|M0)                          L20816
L20800:
(W)     mov (1|M0)               r75.6<1>:d    r7.6<0;1,0>:d
L20816:
        join (8|M0)                          L27568
L20832:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r75.6<0;1,0>:ud   r5.2<0;1,0>:ud   {I@2}
(~f1.0) goto (8|M0)                          L27368                  L27368
L20864:
(W)     sel (1|M0)    (lt)f0.0   r29.3<1>:ud   r7.3<0;1,0>:ud    0x40:uw
(W)     add (1|M0)               r7.3<1>:d     r29.3<0;1,0>:d    -r75.6<0;1,0>:d  {I@1}
(W)     and (1|M0)               r29.1<1>:d    r7.3<0;1,0>:d     7:w               {I@1}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r29.1<0;1,0>:d    0:w               {I@1}
(f0.1)  goto (8|M0)                          L21816                  L21816
L20944:
(W)     mov (1|M0)               r7.7<1>:d     r75.6<0;1,0>:d
(W)     mov (1|M0)               r83.1<1>:d    0:w
L20976:
(W)     cmp (1|M0)    (gt)f0.0   null<1>:ud    r4.6<0;1,0>:ud    r7.7<0;1,0>:ud   {I@2}
(W)     mul (1|M0)               r22.1<1>:d    r4.7<0;1,0>:d     144:w
        shr (8|M0)               r24.0<1>:ud   r51.0<1;1,0>:ud   3:w               {A@5}
(W)     mov (1|M0)               a0.0<1>:ud    r7.1<0;1,0>:d                    {A@1}
(W&~f0.0) sel (1|M0)             r7.3<1>:d     r5.6<0;1,0>:d     0:w
(W)     add (1|M0)               r83.1<1>:d    r83.1<0;1,0>:d    1:w               {Compacted,I@6}
(W)     add3 (1|M0)              r75.7<1>:d    r4.2<0;0>:d       r7.7<0;0>:d       -r7.3<0>:d       {I@2}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r83.1<0;1,0>:d    r29.1<0;1,0>:d   {I@2}
(W)     mul (1|M0)               acc0.0<1>:d   r75.7<0;1,0>:d    r4.2<0;1,0>:uw   {A@1}
(W)     mach (1|M0)              r22.0<1>:d    r75.7<0;1,0>:d    r4.1<0;1,0>:d
(W)     add (1|M0)               r22.2<1>:d    r22.1<0;1,0>:d    r22.0<0;1,0>:d   {I@1}
(W)     add3 (1|M0)              r75.7<1>:d    r6.2<0;0>:d       r22.1<0;0>:d      r22.0<0>:d
        add3 (8|M0)              r25.0<1>:d    r6.2<0;0>:d       r22.2<0;0>:d      r51.0<1>:d       {I@2}
        add3 (8|M0)              r22.0<1>:d    r75.7<0;0>:d      r24.0<1;0>:d      128:w               {I@2}
        send.ugm (8|M0)          r23      r25     null:0  a0.0        0x22100900           {ExBSO,A@2,$2} // wr:1+0, rd:1; load.ugm.d8u32.a32.bss[a0.0]
        send.ugm (8|M0)          r25      r22     null:0  a0.0        0x22100900           {ExBSO,A@1,$6} // wr:1+0, rd:1; load.ugm.d8u32.a32.bss[a0.0]
(W)     shl (1|M0)               r75.7<1>:d    r7.7<0;1,0>:d     5:w
(W)     add (1|M0)               r29.0<1>:d    r75.7<0;1,0>:d    8192:w               {I@1}
(W)     add (1|M0)               r27.0<1>:d    r75.7<0;1,0>:d    8208:w
        mov (8|M0)               r24.0<1>:d    r23.0<4;1,0>:ub                  {$2.dst}
        mov (8|M0)               r23.0<1>:d    r25.0<4;1,0>:ub                  {$6.dst}
        cmp (8|M0)    (gt)f1.1   null<1>:uw    r25.0<4;1,0>:ub   0x7:uw
        shl (8|M0)               r26.0<1>:d    r24.0<1;1,0>:d    22:w               {Compacted,I@3}
        shl (8|M0)               r28.0<1>:d    r24.0<1;1,0>:d    28:w               {Compacted}
        shl (8|M0)               r23.0<1>:d    r23.0<1;1,0>:d    20:w               {Compacted,I@4}
        shr (8|M0)               r24.0<1>:ud   r24.0<1;1,0>:ud   4:w
        mov (8|M0)               r22.0<1>:f    r25.0<4;1,0>:ub                  {Compacted}
        add (8|M0)               r23.0<1>:d    r23.0<1;1,0>:d    1006632960:d               {I@2}
        shl (8|M0)               r30.0<1>:d    r24.0<1;1,0>:d    22:w               {Compacted,I@2}
        shl (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    28:w               {Compacted}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r25.0<4;1,0>:b    127:w
        mul (8|M0)               r22.0<1>:f    r22.0<1;1,0>:f    1.953125e-03:f               {Compacted,F@1}
        bfn.0xE0 (8|M0)          r25.0<1>:ud   r30.0<1;0>:ud     r24.0<1;0>:ud     r4.0<0>:ud       {I@2} // (s0|s1)&s2
(W)     send.slm (1|M0)          r24      r29     null:0  0x0            0x0210B500           {A@1,$7} // wr:1+0, rd:1; load.slm.d32x4t.a32
(f1.1)  mov (8|M0)               r22.0<1>:f    r23.0<1;1,0>:f
(W)     send.slm (1|M0)          r23      r27     null:0  0x0            0x0210B500           {A@1,$8} // wr:1+0, rd:1; load.slm.d32x4t.a32
        bfn.0xE0 (8|M0)          r26.0<1>:ud   r26.0<1;0>:ud     r28.0<1;0>:ud     r4.0<0>:ud       // (s0|s1)&s2
        mul (8|M0)               acc0.0<1>:f   r25.0<1;1,0>:f    8.507059e+37:f               {Compacted}
(f1.0)  mov (8|M0)               r22.0<1>:f    qnan(0x3FFFFF):f
        mul (8|M0)               acc1.0<1>:f   r26.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@1}
(W)     add (1|M0)               r23.4<1>:d    r7.7<0;1,0>:d     1:w               {$8.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r22.0<1;1,0>:f   {Compacted,F@2}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r22.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$7.src}
(W)     mov (1|M0)               r29.2<1>:d    r23.4<0;1,0>:d                   {I@1}
        mad (8|M0)               r20.0<1>:f    r20.0<1;0>:f      acc1.0<1;0>:f     r24.0<0>:f       {Compacted,$7.dst}
        mad (8|M0)               r18.0<1>:f    r18.0<1;0>:f      acc1.0<1;0>:f     r24.1<0>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r16.0<1;0>:f      acc1.0<1;0>:f     r24.2<0>:f       {Compacted}
        mad (8|M0)               r14.0<1>:f    r14.0<1;0>:f      acc1.0<1;0>:f     r24.3<0>:f       {Compacted}
        mad (8|M0)               r12.0<1>:f    r12.0<1;0>:f      acc1.0<1;0>:f     r23.0<0>:f       {Compacted}
        mad (8|M0)               r10.0<1>:f    r10.0<1;0>:f      acc1.0<1;0>:f     r23.1<0>:f       {Compacted}
        mad (8|M0)               r8.0<1>:f     r8.0<1;0>:f       acc1.0<1;0>:f     r23.2<0>:f       {Compacted}
        mad (8|M0)               r2.0<1>:f     r2.0<1;0>:f       acc1.0<1;0>:f     r23.3<0>:f       {Compacted}
        mad (8|M0)               r21.0<1>:f    r21.0<1;0>:f      acc0.0<1;0>:f     r24.0<0>:f       {Compacted}
        mad (8|M0)               r19.0<1>:f    r19.0<1;0>:f      acc0.0<1;0>:f     r24.1<0>:f       {Compacted}
        mad (8|M0)               r17.0<1>:f    r17.0<1;0>:f      acc0.0<1;0>:f     r24.2<0>:f       {Compacted}
        mad (8|M0)               r15.0<1>:f    r15.0<1;0>:f      acc0.0<1;0>:f     r24.3<0>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r13.0<1;0>:f      acc0.0<1;0>:f     r23.0<0>:f       {Compacted}
        mad (8|M0)               r11.0<1>:f    r11.0<1;0>:f      acc0.0<1;0>:f     r23.1<0>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     r9.0<1;0>:f       acc0.0<1;0>:f     r23.2<0>:f       {Compacted}
        mad (8|M0)               r3.0<1>:f     r3.0<1;0>:f       acc0.0<1;0>:f     r23.3<0>:f       {Compacted}
(f0.1)  goto (8|M0)                          L21768                  L21768
L21736:
(W)     mov (1|M0)               r7.7<1>:d     r23.4<0;1,0>:d
(W)     jmpi                                 L20976
L21768:
        join (8|M0)                          L21816
L21784:
(W)     mov (1|M0)               r7.7<1>:d     r29.2<0;1,0>:d                   {I@5}
        goto (8|M0)                          L21816                  L21848
L21816:
        join (8|M0)                          L21848
L21832:
(W)     mov (1|M0)               r7.7<1>:d     r75.6<0;1,0>:d
L21848:
        join (8|M0)                          L27368
L21864:
(W)     add (1|M0)               r7.3<1>:d     r75.6<0;1,0>:d    -r29.3<0;1,0>:d
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r7.3<0;1,0>:ud    0xFFFFFFF8:ud              {I@1}
(f1.1)  goto (8|M0)                          L27368                  L27368
L21912:
(W)     mov (1|M0)               r7.3<1>:d     r7.7<0;1,0>:d
// Each full group stays inside this span. Derive rows 4..7 by adding
// 4*row_stride, then advance by eight rows. Keep the full dword product for large positions.
(W)     add (1|M0)               r88.1<1>:d    r4.2<0;1,0>:d    r7.3<0;1,0>:d {I@1}
(W)     add (1|M0)               r88.1<1>:d    r88.1<0;1,0>:d   -r5.6<0;1,0>:d {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r88.1<0;1,0>:d    r4.2<0;1,0>:uw {A@1}
(W)     mach (1|M0)              r87.0<1>:d    r88.1<0;1,0>:d    r4.1<0;1,0>:d
(W)     mul (1|M0)               r88.1<1>:d    r4.7<0;1,0>:d    144:w
(W)     shl (1|M0)               r88.0<1>:d    r4.1<0;1,0>:d    2:w
(W)     add (1|M0)               r90.0<1>:d    r87.0<0;1,0>:d    r88.1<0;1,0>:d {I@2}
(W)     add (1|M0)               r90.1<1>:d    r90.0<0;1,0>:d    r4.1<0;1,0>:d {I@1}
(W)     add (1|M0)               r90.2<1>:d    r90.1<0;1,0>:d    r4.1<0;1,0>:d {I@1}
(W)     add (1|M0)               r90.3<1>:d    r90.2<0;1,0>:d    r4.1<0;1,0>:d {I@1}
(W)     mov (1|M0)               a0.0<1>:ud      r7.1<0;1,0>:d    {A@1}
(W)     shr (1|M0)               r93.0<1>:d      r51.0<0;1,0>:ud    3:w
        add (8|M0)               r94.0<1>:d      r51.0<1;1,0>:d    r6.2<0;1,0>:d
(W)     add3 (1|M0)              r93.0<1>:d      r93.0<0;0>:d      r6.2<0;0>:d       128:w    {I@2}
L21928:
// Eight rows per iteration. SIMD8 lane L reads code byte 8*subgroup+L
// from every row. The scale gather reads one byte per row. SLM supplies
// eight contiguous head weights per row in r101..104 and r124..127.
// Decode rows 4..7 into r113..120 only after rows 0..3 have accumulated.
(W)     shl (1|M0)               r92.0<1>:d    r7.3<0;1,0>:d    5:w {I@1}
(W)     add (1|M0)               r92.0<1>:d    r92.0<0;1,0>:d    8192:w {I@1}
(W)     add (4|M0)               r90.4<1>:d    r90.0<1;1,0>:d    r88.0<0;1,0>:d {I@1}
(W)     add (1|M0)               r56.0<1>:d    r92.0<0;1,0>:d    128:w {I@1}
(W)     send.slm (1|M0)          r101            r92     null:0  0x0            0x0240E500    {A@1,$2}
(W)     send.slm (1|M0)          r124            r56     null:0  0x0            0x0240E500    {A@1,$10}
        add (8|M0)               r95.0<1>:d      r90.0<1;1,0>:d    r93.0<0;1,0>:d    {I@1}
        add (8|M0)               r96.0<1>:d      r94.0<1;1,0>:d    r90.0<0;1,0>:d    {I@1}
        send.ugm (8|M0)          r100            r95     null:0  a0.0        0x22100900    {ExBSO,A@1,$3}
        add (8|M0)               r97.0<1>:d      r94.0<1;1,0>:d    r90.1<0;1,0>:d    {I@1}
        send.ugm (8|M0)          r105            r96     null:0  a0.0        0x22100900    {ExBSO,A@1,$4}
        add (8|M0)               r98.0<1>:d      r94.0<1;1,0>:d    r90.2<0;1,0>:d    {I@1}
        send.ugm (8|M0)          r106            r97     null:0  a0.0        0x22100900    {ExBSO,A@1,$5}
        add (8|M0)               r99.0<1>:d      r94.0<1;1,0>:d    r90.3<0;1,0>:d    {I@1}
        send.ugm (8|M0)          r107            r98     null:0  a0.0        0x22100900    {ExBSO,A@1,$6}
        send.ugm (8|M0)          r108            r99     null:0  a0.0        0x22100900    {ExBSO,A@1,$7}
        add (8|M0)               r52.0<1>:d      r94.0<1;1,0>:d    r90.4<0;1,0>:d    {I@1}
        add (8|M0)               r53.0<1>:d      r94.0<1;1,0>:d    r90.5<0;1,0>:d    {I@1}
        send.ugm (8|M0)          r85            r52     null:0  a0.0        0x22100900    {ExBSO,A@1,$12}
        add (8|M0)               r54.0<1>:d      r94.0<1;1,0>:d    r90.6<0;1,0>:d    {I@1}
        send.ugm (8|M0)          r86            r53     null:0  a0.0        0x22100900    {ExBSO,A@1,$13}
        add (8|M0)               r55.0<1>:d      r94.0<1;1,0>:d    r90.7<0;1,0>:d    {I@1}
        send.ugm (8|M0)          r87            r54     null:0  a0.0        0x22100900    {ExBSO,A@1,$14}
        send.ugm (8|M0)          r89            r55     null:0  a0.0        0x22100900    {ExBSO,A@1,$15}
        mov (8|M0)               r109.0<1>:d     r100.0<4;1,0>:ub    {$3.dst}
        mov (8|M0)               r110.0<1>:f     r100.0<4;1,0>:ub
        shl (8|M0)               r111.0<1>:d     r109.0<1;1,0>:d    20:w    {I@1}
        cmp (8|M0)               (gt)f0.1   null<1>:d r109.0<1;1,0>:d    7:w    {I@1}
        add (8|M0)               r111.0<1>:d     r111.0<1;1,0>:d    1006632960:d    {I@2}
        mul (8|M0)               r110.0<1>:f     r110.0<1;1,0>:f    1.953125e-03:f    {F@1}
        cmp (8|M0)               (eq)f1.1   null<1>:d r109.0<1;1,0>:d    127:w
(f0.1)  sel (8|M0)               r112.0<1>:f     r111.0<1;1,0>:f    r110.0<1;1,0>:f    {A@1}
(f1.1)  mov (8|M0)               r112.0<1>:ud    0x7FFFFFFF:ud    {F@1}
        mov (8|M0)               r105.0<1>:d     r105.0<4;1,0>:ub    {$4.dst}
        shl (8|M0)               r113.0<1>:d     r105.0<1;1,0>:d    22:w    {I@1}
        shl (8|M0)               r121.0<1>:d     r105.0<1;1,0>:d    28:w
        shr (8|M0)               r122.0<1>:d     r105.0<1;1,0>:ud    4:w
        bfn.0xE0 (8|M0)          r113.0<1>:ud    r113.0<1;0>:ud     r121.0<1;0>:ud     r4.0<0>:ud    {I@1}
        shl (8|M0)               r114.0<1>:d     r122.0<1;1,0>:d    22:w    {I@2}
        shl (8|M0)               r123.0<1>:d     r122.0<1;1,0>:d    28:w
        mul (8|M0)               r113.0<1>:f     r113.0<1;1,0>:f    8.507059e+37:f    {I@3}
        bfn.0xE0 (8|M0)          r114.0<1>:ud    r114.0<1;0>:ud     r123.0<1;0>:ud     r4.0<0>:ud    {I@1}
        mul (8|M0)               r114.0<1>:f     r114.0<1;1,0>:f    8.507059e+37:f    {I@1}
        mul (8|M0)               r113.0<1>:f     r113.0<1;1,0>:f    r112.0<0;1,0>:f    {F@2}
        mul (8|M0)               r114.0<1>:f     r114.0<1;1,0>:f    r112.0<0;1,0>:f    {F@2}
        mov (8|M0)               r106.0<1>:d     r106.0<4;1,0>:ub    {$5.dst}
        shl (8|M0)               r115.0<1>:d     r106.0<1;1,0>:d    22:w    {I@1}
        shl (8|M0)               r121.0<1>:d     r106.0<1;1,0>:d    28:w
        shr (8|M0)               r122.0<1>:d     r106.0<1;1,0>:ud    4:w
        bfn.0xE0 (8|M0)          r115.0<1>:ud    r115.0<1;0>:ud     r121.0<1;0>:ud     r4.0<0>:ud    {I@1}
        shl (8|M0)               r116.0<1>:d     r122.0<1;1,0>:d    22:w    {I@2}
        shl (8|M0)               r123.0<1>:d     r122.0<1;1,0>:d    28:w
        mul (8|M0)               r115.0<1>:f     r115.0<1;1,0>:f    8.507059e+37:f    {I@3}
        bfn.0xE0 (8|M0)          r116.0<1>:ud    r116.0<1;0>:ud     r123.0<1;0>:ud     r4.0<0>:ud    {I@1}
        mul (8|M0)               r116.0<1>:f     r116.0<1;1,0>:f    8.507059e+37:f    {I@1}
        mul (8|M0)               r115.0<1>:f     r115.0<1;1,0>:f    r112.1<0;1,0>:f    {F@2}
        mul (8|M0)               r116.0<1>:f     r116.0<1;1,0>:f    r112.1<0;1,0>:f    {F@2}
        mov (8|M0)               r107.0<1>:d     r107.0<4;1,0>:ub    {$6.dst}
        shl (8|M0)               r117.0<1>:d     r107.0<1;1,0>:d    22:w    {I@1}
        shl (8|M0)               r121.0<1>:d     r107.0<1;1,0>:d    28:w
        shr (8|M0)               r122.0<1>:d     r107.0<1;1,0>:ud    4:w
        bfn.0xE0 (8|M0)          r117.0<1>:ud    r117.0<1;0>:ud     r121.0<1;0>:ud     r4.0<0>:ud    {I@1}
        shl (8|M0)               r118.0<1>:d     r122.0<1;1,0>:d    22:w    {I@2}
        shl (8|M0)               r123.0<1>:d     r122.0<1;1,0>:d    28:w
        mul (8|M0)               r117.0<1>:f     r117.0<1;1,0>:f    8.507059e+37:f    {I@3}
        bfn.0xE0 (8|M0)          r118.0<1>:ud    r118.0<1;0>:ud     r123.0<1;0>:ud     r4.0<0>:ud    {I@1}
        mul (8|M0)               r118.0<1>:f     r118.0<1;1,0>:f    8.507059e+37:f    {I@1}
        mul (8|M0)               r117.0<1>:f     r117.0<1;1,0>:f    r112.2<0;1,0>:f    {F@2}
        mul (8|M0)               r118.0<1>:f     r118.0<1;1,0>:f    r112.2<0;1,0>:f    {F@2}
        mov (8|M0)               r108.0<1>:d     r108.0<4;1,0>:ub    {$7.dst}
        shl (8|M0)               r119.0<1>:d     r108.0<1;1,0>:d    22:w    {I@1}
        shl (8|M0)               r121.0<1>:d     r108.0<1;1,0>:d    28:w
        shr (8|M0)               r122.0<1>:d     r108.0<1;1,0>:ud    4:w
        bfn.0xE0 (8|M0)          r119.0<1>:ud    r119.0<1;0>:ud     r121.0<1;0>:ud     r4.0<0>:ud    {I@1}
        shl (8|M0)               r120.0<1>:d     r122.0<1;1,0>:d    22:w    {I@2}
        shl (8|M0)               r123.0<1>:d     r122.0<1;1,0>:d    28:w
        mul (8|M0)               r119.0<1>:f     r119.0<1;1,0>:f    8.507059e+37:f    {I@3}
        bfn.0xE0 (8|M0)          r120.0<1>:ud    r120.0<1;0>:ud     r123.0<1;0>:ud     r4.0<0>:ud    {I@1}
        mul (8|M0)               r120.0<1>:f     r120.0<1;1,0>:f    8.507059e+37:f    {I@1}
        mul (8|M0)               r119.0<1>:f     r119.0<1;1,0>:f    r112.3<0;1,0>:f    {F@2}
        mul (8|M0)               r120.0<1>:f     r120.0<1;1,0>:f    r112.3<0;1,0>:f    {F@2}
        sync.nop                             null                             {F@1}
        sync.nop                             null                             {$2.dst}
        mad (8|M0)               r20.0<1>:f      r20.0<1;0>:f    r113.0<1;0>:f    r101.0<0>:f    {Compacted}
        mad (8|M0)               r18.0<1>:f      r18.0<1;0>:f    r113.0<1;0>:f    r101.1<0>:f    {Compacted}
        mad (8|M0)               r16.0<1>:f      r16.0<1;0>:f    r113.0<1;0>:f    r101.2<0>:f    {Compacted}
        mad (8|M0)               r14.0<1>:f      r14.0<1;0>:f    r113.0<1;0>:f    r101.3<0>:f    {Compacted}
        mad (8|M0)               r12.0<1>:f      r12.0<1;0>:f    r113.0<1;0>:f    r101.4<0>:f    {Compacted}
        mad (8|M0)               r10.0<1>:f      r10.0<1;0>:f    r113.0<1;0>:f    r101.5<0>:f    {Compacted}
        mad (8|M0)               r8.0<1>:f       r8.0<1;0>:f    r113.0<1;0>:f    r101.6<0>:f    {Compacted}
        mad (8|M0)               r2.0<1>:f       r2.0<1;0>:f    r113.0<1;0>:f    r101.7<0>:f    {Compacted}
        mad (8|M0)               r21.0<1>:f      r21.0<1;0>:f    r114.0<1;0>:f    r101.0<0>:f    {Compacted}
        mad (8|M0)               r19.0<1>:f      r19.0<1;0>:f    r114.0<1;0>:f    r101.1<0>:f    {Compacted}
        mad (8|M0)               r17.0<1>:f      r17.0<1;0>:f    r114.0<1;0>:f    r101.2<0>:f    {Compacted}
        mad (8|M0)               r15.0<1>:f      r15.0<1;0>:f    r114.0<1;0>:f    r101.3<0>:f    {Compacted}
        mad (8|M0)               r13.0<1>:f      r13.0<1;0>:f    r114.0<1;0>:f    r101.4<0>:f    {Compacted}
        mad (8|M0)               r11.0<1>:f      r11.0<1;0>:f    r114.0<1;0>:f    r101.5<0>:f    {Compacted}
        mad (8|M0)               r9.0<1>:f       r9.0<1;0>:f    r114.0<1;0>:f    r101.6<0>:f    {Compacted}
        mad (8|M0)               r3.0<1>:f       r3.0<1;0>:f    r114.0<1;0>:f    r101.7<0>:f    {Compacted}
        mad (8|M0)               r20.0<1>:f      r20.0<1;0>:f    r115.0<1;0>:f    r102.0<0>:f    {Compacted}
        mad (8|M0)               r18.0<1>:f      r18.0<1;0>:f    r115.0<1;0>:f    r102.1<0>:f    {Compacted}
        mad (8|M0)               r16.0<1>:f      r16.0<1;0>:f    r115.0<1;0>:f    r102.2<0>:f    {Compacted}
        mad (8|M0)               r14.0<1>:f      r14.0<1;0>:f    r115.0<1;0>:f    r102.3<0>:f    {Compacted}
        mad (8|M0)               r12.0<1>:f      r12.0<1;0>:f    r115.0<1;0>:f    r102.4<0>:f    {Compacted}
        mad (8|M0)               r10.0<1>:f      r10.0<1;0>:f    r115.0<1;0>:f    r102.5<0>:f    {Compacted}
        mad (8|M0)               r8.0<1>:f       r8.0<1;0>:f    r115.0<1;0>:f    r102.6<0>:f    {Compacted}
        mad (8|M0)               r2.0<1>:f       r2.0<1;0>:f    r115.0<1;0>:f    r102.7<0>:f    {Compacted}
        mad (8|M0)               r21.0<1>:f      r21.0<1;0>:f    r116.0<1;0>:f    r102.0<0>:f    {Compacted}
        mad (8|M0)               r19.0<1>:f      r19.0<1;0>:f    r116.0<1;0>:f    r102.1<0>:f    {Compacted}
        mad (8|M0)               r17.0<1>:f      r17.0<1;0>:f    r116.0<1;0>:f    r102.2<0>:f    {Compacted}
        mad (8|M0)               r15.0<1>:f      r15.0<1;0>:f    r116.0<1;0>:f    r102.3<0>:f    {Compacted}
        mad (8|M0)               r13.0<1>:f      r13.0<1;0>:f    r116.0<1;0>:f    r102.4<0>:f    {Compacted}
        mad (8|M0)               r11.0<1>:f      r11.0<1;0>:f    r116.0<1;0>:f    r102.5<0>:f    {Compacted}
        mad (8|M0)               r9.0<1>:f       r9.0<1;0>:f    r116.0<1;0>:f    r102.6<0>:f    {Compacted}
        mad (8|M0)               r3.0<1>:f       r3.0<1;0>:f    r116.0<1;0>:f    r102.7<0>:f    {Compacted}
        mad (8|M0)               r20.0<1>:f      r20.0<1;0>:f    r117.0<1;0>:f    r103.0<0>:f    {Compacted}
        mad (8|M0)               r18.0<1>:f      r18.0<1;0>:f    r117.0<1;0>:f    r103.1<0>:f    {Compacted}
        mad (8|M0)               r16.0<1>:f      r16.0<1;0>:f    r117.0<1;0>:f    r103.2<0>:f    {Compacted}
        mad (8|M0)               r14.0<1>:f      r14.0<1;0>:f    r117.0<1;0>:f    r103.3<0>:f    {Compacted}
        mad (8|M0)               r12.0<1>:f      r12.0<1;0>:f    r117.0<1;0>:f    r103.4<0>:f    {Compacted}
        mad (8|M0)               r10.0<1>:f      r10.0<1;0>:f    r117.0<1;0>:f    r103.5<0>:f    {Compacted}
        mad (8|M0)               r8.0<1>:f       r8.0<1;0>:f    r117.0<1;0>:f    r103.6<0>:f    {Compacted}
        mad (8|M0)               r2.0<1>:f       r2.0<1;0>:f    r117.0<1;0>:f    r103.7<0>:f    {Compacted}
        mad (8|M0)               r21.0<1>:f      r21.0<1;0>:f    r118.0<1;0>:f    r103.0<0>:f    {Compacted}
        mad (8|M0)               r19.0<1>:f      r19.0<1;0>:f    r118.0<1;0>:f    r103.1<0>:f    {Compacted}
        mad (8|M0)               r17.0<1>:f      r17.0<1;0>:f    r118.0<1;0>:f    r103.2<0>:f    {Compacted}
        mad (8|M0)               r15.0<1>:f      r15.0<1;0>:f    r118.0<1;0>:f    r103.3<0>:f    {Compacted}
        mad (8|M0)               r13.0<1>:f      r13.0<1;0>:f    r118.0<1;0>:f    r103.4<0>:f    {Compacted}
        mad (8|M0)               r11.0<1>:f      r11.0<1;0>:f    r118.0<1;0>:f    r103.5<0>:f    {Compacted}
        mad (8|M0)               r9.0<1>:f       r9.0<1;0>:f    r118.0<1;0>:f    r103.6<0>:f    {Compacted}
        mad (8|M0)               r3.0<1>:f       r3.0<1;0>:f    r118.0<1;0>:f    r103.7<0>:f    {Compacted}
        mad (8|M0)               r20.0<1>:f      r20.0<1;0>:f    r119.0<1;0>:f    r104.0<0>:f    {F@1}
        mad (8|M0)               r18.0<1>:f      r18.0<1;0>:f    r119.0<1;0>:f    r104.1<0>:f    {Compacted}
        mad (8|M0)               r16.0<1>:f      r16.0<1;0>:f    r119.0<1;0>:f    r104.2<0>:f    {Compacted}
        mad (8|M0)               r14.0<1>:f      r14.0<1;0>:f    r119.0<1;0>:f    r104.3<0>:f    {Compacted}
        mad (8|M0)               r12.0<1>:f      r12.0<1;0>:f    r119.0<1;0>:f    r104.4<0>:f    {Compacted}
        mad (8|M0)               r10.0<1>:f      r10.0<1;0>:f    r119.0<1;0>:f    r104.5<0>:f    {Compacted}
        mad (8|M0)               r8.0<1>:f       r8.0<1;0>:f    r119.0<1;0>:f    r104.6<0>:f    {Compacted}
        mad (8|M0)               r2.0<1>:f       r2.0<1;0>:f    r119.0<1;0>:f    r104.7<0>:f    {Compacted}
        mad (8|M0)               r21.0<1>:f      r21.0<1;0>:f    r120.0<1;0>:f    r104.0<0>:f    {F@1}
        mad (8|M0)               r19.0<1>:f      r19.0<1;0>:f    r120.0<1;0>:f    r104.1<0>:f    {Compacted}
        mad (8|M0)               r17.0<1>:f      r17.0<1;0>:f    r120.0<1;0>:f    r104.2<0>:f    {Compacted}
        mad (8|M0)               r15.0<1>:f      r15.0<1;0>:f    r120.0<1;0>:f    r104.3<0>:f    {Compacted}
        mad (8|M0)               r13.0<1>:f      r13.0<1;0>:f    r120.0<1;0>:f    r104.4<0>:f    {Compacted}
        mad (8|M0)               r11.0<1>:f      r11.0<1;0>:f    r120.0<1;0>:f    r104.5<0>:f    {Compacted}
        mad (8|M0)               r9.0<1>:f       r9.0<1;0>:f    r120.0<1;0>:f    r104.6<0>:f    {Compacted}
        mad (8|M0)               r3.0<1>:f       r3.0<1;0>:f    r120.0<1;0>:f    r104.7<0>:f    {Compacted}
        mov (8|M0)               r85.0<1>:d     r85.0<4;1,0>:ub    {$12.dst}
        shl (8|M0)               r113.0<1>:d     r85.0<1;1,0>:d    22:w    {I@1}
        shl (8|M0)               r121.0<1>:d     r85.0<1;1,0>:d    28:w
        shr (8|M0)               r122.0<1>:d     r85.0<1;1,0>:ud    4:w
        bfn.0xE0 (8|M0)          r113.0<1>:ud    r113.0<1;0>:ud     r121.0<1;0>:ud     r4.0<0>:ud    {I@1}
        shl (8|M0)               r114.0<1>:d     r122.0<1;1,0>:d    22:w    {I@2}
        shl (8|M0)               r123.0<1>:d     r122.0<1;1,0>:d    28:w
        mul (8|M0)               r113.0<1>:f     r113.0<1;1,0>:f    8.507059e+37:f    {I@3}
        bfn.0xE0 (8|M0)          r114.0<1>:ud    r114.0<1;0>:ud     r123.0<1;0>:ud     r4.0<0>:ud    {I@1}
        mul (8|M0)               r114.0<1>:f     r114.0<1;1,0>:f    8.507059e+37:f    {I@1}
        mul (8|M0)               r113.0<1>:f     r113.0<1;1,0>:f    r112.4<0;1,0>:f    {F@2}
        mul (8|M0)               r114.0<1>:f     r114.0<1;1,0>:f    r112.4<0;1,0>:f    {F@2}
        mov (8|M0)               r86.0<1>:d     r86.0<4;1,0>:ub    {$13.dst}
        shl (8|M0)               r115.0<1>:d     r86.0<1;1,0>:d    22:w    {I@1}
        shl (8|M0)               r121.0<1>:d     r86.0<1;1,0>:d    28:w
        shr (8|M0)               r122.0<1>:d     r86.0<1;1,0>:ud    4:w
        bfn.0xE0 (8|M0)          r115.0<1>:ud    r115.0<1;0>:ud     r121.0<1;0>:ud     r4.0<0>:ud    {I@1}
        shl (8|M0)               r116.0<1>:d     r122.0<1;1,0>:d    22:w    {I@2}
        shl (8|M0)               r123.0<1>:d     r122.0<1;1,0>:d    28:w
        mul (8|M0)               r115.0<1>:f     r115.0<1;1,0>:f    8.507059e+37:f    {I@3}
        bfn.0xE0 (8|M0)          r116.0<1>:ud    r116.0<1;0>:ud     r123.0<1;0>:ud     r4.0<0>:ud    {I@1}
        mul (8|M0)               r116.0<1>:f     r116.0<1;1,0>:f    8.507059e+37:f    {I@1}
        mul (8|M0)               r115.0<1>:f     r115.0<1;1,0>:f    r112.5<0;1,0>:f    {F@2}
        mul (8|M0)               r116.0<1>:f     r116.0<1;1,0>:f    r112.5<0;1,0>:f    {F@2}
        mov (8|M0)               r87.0<1>:d     r87.0<4;1,0>:ub    {$14.dst}
        shl (8|M0)               r117.0<1>:d     r87.0<1;1,0>:d    22:w    {I@1}
        shl (8|M0)               r121.0<1>:d     r87.0<1;1,0>:d    28:w
        shr (8|M0)               r122.0<1>:d     r87.0<1;1,0>:ud    4:w
        bfn.0xE0 (8|M0)          r117.0<1>:ud    r117.0<1;0>:ud     r121.0<1;0>:ud     r4.0<0>:ud    {I@1}
        shl (8|M0)               r118.0<1>:d     r122.0<1;1,0>:d    22:w    {I@2}
        shl (8|M0)               r123.0<1>:d     r122.0<1;1,0>:d    28:w
        mul (8|M0)               r117.0<1>:f     r117.0<1;1,0>:f    8.507059e+37:f    {I@3}
        bfn.0xE0 (8|M0)          r118.0<1>:ud    r118.0<1;0>:ud     r123.0<1;0>:ud     r4.0<0>:ud    {I@1}
        mul (8|M0)               r118.0<1>:f     r118.0<1;1,0>:f    8.507059e+37:f    {I@1}
        mul (8|M0)               r117.0<1>:f     r117.0<1;1,0>:f    r112.6<0;1,0>:f    {F@2}
        mul (8|M0)               r118.0<1>:f     r118.0<1;1,0>:f    r112.6<0;1,0>:f    {F@2}
        mov (8|M0)               r89.0<1>:d     r89.0<4;1,0>:ub    {$15.dst}
        shl (8|M0)               r119.0<1>:d     r89.0<1;1,0>:d    22:w    {I@1}
        shl (8|M0)               r121.0<1>:d     r89.0<1;1,0>:d    28:w
        shr (8|M0)               r122.0<1>:d     r89.0<1;1,0>:ud    4:w
        bfn.0xE0 (8|M0)          r119.0<1>:ud    r119.0<1;0>:ud     r121.0<1;0>:ud     r4.0<0>:ud    {I@1}
        shl (8|M0)               r120.0<1>:d     r122.0<1;1,0>:d    22:w    {I@2}
        shl (8|M0)               r123.0<1>:d     r122.0<1;1,0>:d    28:w
        mul (8|M0)               r119.0<1>:f     r119.0<1;1,0>:f    8.507059e+37:f    {I@3}
        bfn.0xE0 (8|M0)          r120.0<1>:ud    r120.0<1;0>:ud     r123.0<1;0>:ud     r4.0<0>:ud    {I@1}
        mul (8|M0)               r120.0<1>:f     r120.0<1;1,0>:f    8.507059e+37:f    {I@1}
        mul (8|M0)               r119.0<1>:f     r119.0<1;1,0>:f    r112.7<0;1,0>:f    {F@2}
        mul (8|M0)               r120.0<1>:f     r120.0<1;1,0>:f    r112.7<0;1,0>:f    {F@2}
        sync.nop                             null                             {F@1}
        sync.nop                             null                             {$10.dst}
        mad (8|M0)               r20.0<1>:f      r20.0<1;0>:f    r113.0<1;0>:f    r124.0<0>:f    {Compacted}
        mad (8|M0)               r18.0<1>:f      r18.0<1;0>:f    r113.0<1;0>:f    r124.1<0>:f    {Compacted}
        mad (8|M0)               r16.0<1>:f      r16.0<1;0>:f    r113.0<1;0>:f    r124.2<0>:f    {Compacted}
        mad (8|M0)               r14.0<1>:f      r14.0<1;0>:f    r113.0<1;0>:f    r124.3<0>:f    {Compacted}
        mad (8|M0)               r12.0<1>:f      r12.0<1;0>:f    r113.0<1;0>:f    r124.4<0>:f    {Compacted}
        mad (8|M0)               r10.0<1>:f      r10.0<1;0>:f    r113.0<1;0>:f    r124.5<0>:f    {Compacted}
        mad (8|M0)               r8.0<1>:f       r8.0<1;0>:f    r113.0<1;0>:f    r124.6<0>:f    {Compacted}
        mad (8|M0)               r2.0<1>:f       r2.0<1;0>:f    r113.0<1;0>:f    r124.7<0>:f    {Compacted}
        mad (8|M0)               r21.0<1>:f      r21.0<1;0>:f    r114.0<1;0>:f    r124.0<0>:f    {Compacted}
        mad (8|M0)               r19.0<1>:f      r19.0<1;0>:f    r114.0<1;0>:f    r124.1<0>:f    {Compacted}
        mad (8|M0)               r17.0<1>:f      r17.0<1;0>:f    r114.0<1;0>:f    r124.2<0>:f    {Compacted}
        mad (8|M0)               r15.0<1>:f      r15.0<1;0>:f    r114.0<1;0>:f    r124.3<0>:f    {Compacted}
        mad (8|M0)               r13.0<1>:f      r13.0<1;0>:f    r114.0<1;0>:f    r124.4<0>:f    {Compacted}
        mad (8|M0)               r11.0<1>:f      r11.0<1;0>:f    r114.0<1;0>:f    r124.5<0>:f    {Compacted}
        mad (8|M0)               r9.0<1>:f       r9.0<1;0>:f    r114.0<1;0>:f    r124.6<0>:f    {Compacted}
        mad (8|M0)               r3.0<1>:f       r3.0<1;0>:f    r114.0<1;0>:f    r124.7<0>:f    {Compacted}
        mad (8|M0)               r20.0<1>:f      r20.0<1;0>:f    r115.0<1;0>:f    r125.0<0>:f    {Compacted}
        mad (8|M0)               r18.0<1>:f      r18.0<1;0>:f    r115.0<1;0>:f    r125.1<0>:f    {Compacted}
        mad (8|M0)               r16.0<1>:f      r16.0<1;0>:f    r115.0<1;0>:f    r125.2<0>:f    {Compacted}
        mad (8|M0)               r14.0<1>:f      r14.0<1;0>:f    r115.0<1;0>:f    r125.3<0>:f    {Compacted}
        mad (8|M0)               r12.0<1>:f      r12.0<1;0>:f    r115.0<1;0>:f    r125.4<0>:f    {Compacted}
        mad (8|M0)               r10.0<1>:f      r10.0<1;0>:f    r115.0<1;0>:f    r125.5<0>:f    {Compacted}
        mad (8|M0)               r8.0<1>:f       r8.0<1;0>:f    r115.0<1;0>:f    r125.6<0>:f    {Compacted}
        mad (8|M0)               r2.0<1>:f       r2.0<1;0>:f    r115.0<1;0>:f    r125.7<0>:f    {Compacted}
        mad (8|M0)               r21.0<1>:f      r21.0<1;0>:f    r116.0<1;0>:f    r125.0<0>:f    {Compacted}
        mad (8|M0)               r19.0<1>:f      r19.0<1;0>:f    r116.0<1;0>:f    r125.1<0>:f    {Compacted}
        mad (8|M0)               r17.0<1>:f      r17.0<1;0>:f    r116.0<1;0>:f    r125.2<0>:f    {Compacted}
        mad (8|M0)               r15.0<1>:f      r15.0<1;0>:f    r116.0<1;0>:f    r125.3<0>:f    {Compacted}
        mad (8|M0)               r13.0<1>:f      r13.0<1;0>:f    r116.0<1;0>:f    r125.4<0>:f    {Compacted}
        mad (8|M0)               r11.0<1>:f      r11.0<1;0>:f    r116.0<1;0>:f    r125.5<0>:f    {Compacted}
        mad (8|M0)               r9.0<1>:f       r9.0<1;0>:f    r116.0<1;0>:f    r125.6<0>:f    {Compacted}
        mad (8|M0)               r3.0<1>:f       r3.0<1;0>:f    r116.0<1;0>:f    r125.7<0>:f    {Compacted}
        mad (8|M0)               r20.0<1>:f      r20.0<1;0>:f    r117.0<1;0>:f    r126.0<0>:f    {Compacted}
        mad (8|M0)               r18.0<1>:f      r18.0<1;0>:f    r117.0<1;0>:f    r126.1<0>:f    {Compacted}
        mad (8|M0)               r16.0<1>:f      r16.0<1;0>:f    r117.0<1;0>:f    r126.2<0>:f    {Compacted}
        mad (8|M0)               r14.0<1>:f      r14.0<1;0>:f    r117.0<1;0>:f    r126.3<0>:f    {Compacted}
        mad (8|M0)               r12.0<1>:f      r12.0<1;0>:f    r117.0<1;0>:f    r126.4<0>:f    {Compacted}
        mad (8|M0)               r10.0<1>:f      r10.0<1;0>:f    r117.0<1;0>:f    r126.5<0>:f    {Compacted}
        mad (8|M0)               r8.0<1>:f       r8.0<1;0>:f    r117.0<1;0>:f    r126.6<0>:f    {Compacted}
        mad (8|M0)               r2.0<1>:f       r2.0<1;0>:f    r117.0<1;0>:f    r126.7<0>:f    {Compacted}
        mad (8|M0)               r21.0<1>:f      r21.0<1;0>:f    r118.0<1;0>:f    r126.0<0>:f    {Compacted}
        mad (8|M0)               r19.0<1>:f      r19.0<1;0>:f    r118.0<1;0>:f    r126.1<0>:f    {Compacted}
        mad (8|M0)               r17.0<1>:f      r17.0<1;0>:f    r118.0<1;0>:f    r126.2<0>:f    {Compacted}
        mad (8|M0)               r15.0<1>:f      r15.0<1;0>:f    r118.0<1;0>:f    r126.3<0>:f    {Compacted}
        mad (8|M0)               r13.0<1>:f      r13.0<1;0>:f    r118.0<1;0>:f    r126.4<0>:f    {Compacted}
        mad (8|M0)               r11.0<1>:f      r11.0<1;0>:f    r118.0<1;0>:f    r126.5<0>:f    {Compacted}
        mad (8|M0)               r9.0<1>:f       r9.0<1;0>:f    r118.0<1;0>:f    r126.6<0>:f    {Compacted}
        mad (8|M0)               r3.0<1>:f       r3.0<1;0>:f    r118.0<1;0>:f    r126.7<0>:f    {Compacted}
        mad (8|M0)               r20.0<1>:f      r20.0<1;0>:f    r119.0<1;0>:f    r127.0<0>:f    {F@1}
        mad (8|M0)               r18.0<1>:f      r18.0<1;0>:f    r119.0<1;0>:f    r127.1<0>:f    {Compacted}
        mad (8|M0)               r16.0<1>:f      r16.0<1;0>:f    r119.0<1;0>:f    r127.2<0>:f    {Compacted}
        mad (8|M0)               r14.0<1>:f      r14.0<1;0>:f    r119.0<1;0>:f    r127.3<0>:f    {Compacted}
        mad (8|M0)               r12.0<1>:f      r12.0<1;0>:f    r119.0<1;0>:f    r127.4<0>:f    {Compacted}
        mad (8|M0)               r10.0<1>:f      r10.0<1;0>:f    r119.0<1;0>:f    r127.5<0>:f    {Compacted}
        mad (8|M0)               r8.0<1>:f       r8.0<1;0>:f    r119.0<1;0>:f    r127.6<0>:f    {Compacted}
        mad (8|M0)               r2.0<1>:f       r2.0<1;0>:f    r119.0<1;0>:f    r127.7<0>:f    {Compacted}
        mad (8|M0)               r21.0<1>:f      r21.0<1;0>:f    r120.0<1;0>:f    r127.0<0>:f    {F@1}
        mad (8|M0)               r19.0<1>:f      r19.0<1;0>:f    r120.0<1;0>:f    r127.1<0>:f    {Compacted}
        mad (8|M0)               r17.0<1>:f      r17.0<1;0>:f    r120.0<1;0>:f    r127.2<0>:f    {Compacted}
        mad (8|M0)               r15.0<1>:f      r15.0<1;0>:f    r120.0<1;0>:f    r127.3<0>:f    {Compacted}
        mad (8|M0)               r13.0<1>:f      r13.0<1;0>:f    r120.0<1;0>:f    r127.4<0>:f    {Compacted}
        mad (8|M0)               r11.0<1>:f      r11.0<1;0>:f    r120.0<1;0>:f    r127.5<0>:f    {Compacted}
        mad (8|M0)               r9.0<1>:f       r9.0<1;0>:f    r120.0<1;0>:f    r127.6<0>:f    {Compacted}
        mad (8|M0)               r3.0<1>:f       r3.0<1;0>:f    r120.0<1;0>:f    r127.7<0>:f    {Compacted}
(W)     add (4|M0)               r90.0<1>:d    r90.4<1;1,0>:d    r88.0<0;1,0>:d
(W)     add (1|M0)               r7.6<1>:d     r7.3<0;1,0>:d    8:w
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r7.6<0;1,0>:ud    r5.2<0;1,0>:ud {I@1}
        sync.nop                             null                             {F@1}
(~f0.0) goto (8|M0)                          L27368                  L27368
L27336:
(W)     mov (1|M0)               r7.3<1>:d     r7.6<0;1,0>:d
(W)     jmpi                                 L21928
L27368:
        join (8|M0)                          L27568
L27384:
(W)     send.slm (1|M0)          r22      r50     null:0  0x0            0x0210001F           {$8} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (8|M0)               null<1>:ud    r22.0<1;1,0>:ud                  {$8.dst}
(W)     mov (1|M0)               r22.2<1>:f    0.0:f                               {Compacted,I@1}
(W)     mov (2|M0)               r22.10<1>:ub  r50.11<0;1,0>:ub                 {F@1}
(W)     send.gtwy (1|M0)         null     r22     null:0  0x0            0x02000004           {A@1,$13} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     add (1|M0)               r7.3<1>:d     r5.7<0;1,0>:d     1:w
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r7.3<0;1,0>:ud    r75.4<0;1,0>:ud  {I@1}
(~f1.0) goto (8|M0)                          L27568                  L27568
L27520:
(W)     add (1|M0)               r7.2<1>:d     r7.2<0;1,0>:d     1:w
(W)     mov (1|M0)               r5.7<1>:d     r7.3<0;1,0>:d
(W)     jmpi                                 L2328
L27568:
        join (8|M0)                          L29832
L27584:
(W)     shl (1|M0)               r7.1<1>:d     r4.7<0;1,0>:d     3:w
        shl (8|M0)               r5.0<1>:d     r1.0<1;1,0>:uw    3:w
(W)     mul (1|M0)               acc0.0<1>:d   r7.1<0;1,0>:d     r6.10<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r7.0<1>:d     r7.1<0;1,0>:d     r6.5<0;1,0>:d
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
(W)     add3 (1|M0)              r7.0<1>:d     r83.0<0;0>:d      r7.0<0;0>:d       r7.4<0>:d        {I@2}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r1.0<1;1,0>:w     0:w
(W)     mul (1|M0)               r7.2<1>:d     r7.0<0;1,0>:d     1032:w               {Compacted,I@2}
        add (8|M0)               r4.0<1>:d     r7.2<0;1,0>:d     r5.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          null     r4      r20:2   a0.0        0x22001504           {ExBSO,A@1,$2} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
(~f0.1) goto (8|M0)                          L27880                  L27880
L27744:
(W)     mov (1|M0)               r7.0<1>:ud    0x2820:uw
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$2.src}
(W)     send.slm (1|M0)          r20      r7      null:0  0x0            0x02108500           {A@2,$6} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x2800:uw                              {$6.src}
(W)     send.slm (1|M0)          r4       r7      null:0  0x0            0x02108500           {A@1,$7} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     add (1|M0)               r7.0<1>:ud    r7.2<0;1,0>:d     1024:w               {$7.src}
        sync.nop                             null                             {Compacted,$7.dst}
(W)     mov (1|M0)               r4.1<1>:f     r20.0<0;1,0>:f                   {Compacted,$6.dst}
(W)     send.ugm (1|M0)          null     r7      r4:1    a0.0        0x22009504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L27880:
        join (8|M0)                          L29832
L27896:
(W)     add (1|M0)               r7.0<1>:d     r7.1<0;1,0>:d     1:w               {Compacted,$8.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r7.0<0;1,0>:d     r6.10<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r7.0<1>:d     r7.0<0;1,0>:d     r6.5<0;1,0>:d    {Compacted}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r1.0<1;1,0>:w     1:w
(W)     add3 (1|M0)              r7.0<1>:d     r83.0<0;0>:d      r7.0<0;0>:d       r7.4<0>:d        {I@2}
(W)     mul (1|M0)               r7.2<1>:d     r7.0<0;1,0>:d     1032:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$2.src}
        add (8|M0)               r4.0<1>:d     r7.2<0;1,0>:d     r5.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          null     r4      r18:2   a0.0        0x22001504           {ExBSO,A@1,$6} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L28160                  L28160
L28024:
(W)     mov (1|M0)               r7.0<1>:ud    0x2824:uw
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$6.src}
(W)     send.slm (1|M0)          r18      r7      null:0  0x0            0x02108500           {A@2,$7} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x2804:uw                              {$7.src}
(W)     send.slm (1|M0)          r4       r7      null:0  0x0            0x02108500           {A@1,$0} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     add (1|M0)               r7.0<1>:ud    r7.2<0;1,0>:d     1024:w               {$0.src}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     mov (1|M0)               r4.1<1>:f     r18.0<0;1,0>:f                   {Compacted,$7.dst}
(W)     send.ugm (1|M0)          null     r7      r4:1    a0.0        0x22009504           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L28160:
        join (8|M0)                          L29832
L28176:
(W)     add (1|M0)               r7.0<1>:d     r7.1<0;1,0>:d     2:w               {Compacted,$1.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r7.0<0;1,0>:d     r6.10<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r7.0<1>:d     r7.0<0;1,0>:d     r6.5<0;1,0>:d    {Compacted}
        cmp (8|M0)    (eq)f1.1   null<1>:w     r1.0<1;1,0>:w     2:w
(W)     add3 (1|M0)              r7.0<1>:d     r83.0<0;0>:d      r7.0<0;0>:d       r7.4<0>:d        {I@2}
(W)     mul (1|M0)               r7.2<1>:d     r7.0<0;1,0>:d     1032:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$6.src}
        add (8|M0)               r4.0<1>:d     r7.2<0;1,0>:d     r5.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          null     r4      r16:2   a0.0        0x22001504           {ExBSO,A@1,$14} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
(~f1.1) goto (8|M0)                          L28440                  L28440
L28304:
(W)     mov (1|M0)               r7.0<1>:ud    0x2828:uw
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$14.src}
(W)     send.slm (1|M0)          r16      r7      null:0  0x0            0x02108500           {A@2,$3} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x2808:uw                              {$3.src}
(W)     send.slm (1|M0)          r4       r7      null:0  0x0            0x02108500           {A@1,$4} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     add (1|M0)               r7.0<1>:ud    r7.2<0;1,0>:d     1024:w               {$4.src}
        sync.nop                             null                             {Compacted,$4.dst}
(W)     mov (1|M0)               r4.1<1>:f     r16.0<0;1,0>:f                   {Compacted,$3.dst}
(W)     send.ugm (1|M0)          null     r7      r4:1    a0.0        0x22009504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L28440:
        join (8|M0)                          L29832
L28456:
(W)     add (1|M0)               r7.0<1>:d     r7.1<0;1,0>:d     3:w               {Compacted,$5.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r7.0<0;1,0>:d     r6.10<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r7.0<1>:d     r7.0<0;1,0>:d     r6.5<0;1,0>:d    {Compacted}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r1.0<1;1,0>:w     3:w
(W)     add3 (1|M0)              r7.0<1>:d     r83.0<0;0>:d      r7.0<0;0>:d       r7.4<0>:d        {I@2}
(W)     mul (1|M0)               r7.2<1>:d     r7.0<0;1,0>:d     1032:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$14.src}
        add (8|M0)               r4.0<1>:d     r7.2<0;1,0>:d     r5.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          null     r4      r14:2   a0.0        0x22001504           {ExBSO,A@1,$9} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L28720                  L28720
L28584:
(W)     mov (1|M0)               r7.0<1>:ud    0x282C:uw
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.src}
(W)     send.slm (1|M0)          r14      r7      null:0  0x0            0x02108500           {A@2,$8} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x280C:uw                              {$8.src}
(W)     send.slm (1|M0)          r4       r7      null:0  0x0            0x02108500           {A@1,$2} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     add (1|M0)               r7.0<1>:ud    r7.2<0;1,0>:d     1024:w               {$2.src}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mov (1|M0)               r4.1<1>:f     r14.0<0;1,0>:f                   {Compacted,$8.dst}
(W)     send.ugm (1|M0)          null     r7      r4:1    a0.0        0x22009504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L28720:
        join (8|M0)                          L29832
L28736:
(W)     add (1|M0)               r7.0<1>:d     r7.1<0;1,0>:d     4:w               {Compacted,$7.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r7.0<0;1,0>:d     r6.10<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r7.0<1>:d     r7.0<0;1,0>:d     r6.5<0;1,0>:d    {Compacted}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r1.0<1;1,0>:w     4:w
(W)     add3 (1|M0)              r7.0<1>:d     r83.0<0;0>:d      r7.0<0;0>:d       r7.4<0>:d        {I@2}
(W)     mul (1|M0)               r7.2<1>:d     r7.0<0;1,0>:d     1032:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$9.src}
        add (8|M0)               r4.0<1>:d     r7.2<0;1,0>:d     r5.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          null     r4      r12:2   a0.0        0x22001504           {ExBSO,A@1,$6} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
(~f0.1) goto (8|M0)                          L29000                  L29000
L28864:
(W)     mov (1|M0)               r7.0<1>:ud    0x2830:uw
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$6.src}
(W)     send.slm (1|M0)          r12      r7      null:0  0x0            0x02108500           {A@2,$8} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x2810:uw                              {$8.src}
(W)     send.slm (1|M0)          r4       r7      null:0  0x0            0x02108500           {A@1,$2} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     add (1|M0)               r7.0<1>:ud    r7.2<0;1,0>:d     1024:w               {$2.src}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mov (1|M0)               r4.1<1>:f     r12.0<0;1,0>:f                   {Compacted,$8.dst}
(W)     send.ugm (1|M0)          null     r7      r4:1    a0.0        0x22009504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L29000:
        join (8|M0)                          L29832
L29016:
(W)     add (1|M0)               r7.0<1>:d     r7.1<0;1,0>:d     5:w               {Compacted,$10.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r7.0<0;1,0>:d     r6.10<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r7.0<1>:d     r7.0<0;1,0>:d     r6.5<0;1,0>:d    {Compacted}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r1.0<1;1,0>:w     5:w
(W)     add3 (1|M0)              r7.0<1>:d     r83.0<0;0>:d      r7.0<0;0>:d       r7.4<0>:d        {I@2}
(W)     mul (1|M0)               r7.2<1>:d     r7.0<0;1,0>:d     1032:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$6.src}
        add (8|M0)               r4.0<1>:d     r7.2<0;1,0>:d     r5.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          null     r4      r10:2   a0.0        0x22001504           {ExBSO,A@1,$11} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L29280                  L29280
L29144:
(W)     mov (1|M0)               r7.0<1>:ud    0x2834:uw
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$11.src}
(W)     send.slm (1|M0)          r10      r7      null:0  0x0            0x02108500           {A@2,$12} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x2814:uw                              {$12.src}
(W)     send.slm (1|M0)          r4       r7      null:0  0x0            0x02108500           {A@1,$15} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     add (1|M0)               r7.0<1>:ud    r7.2<0;1,0>:d     1024:w               {$15.src}
        sync.nop                             null                             {Compacted,$15.dst}
(W)     mov (1|M0)               r4.1<1>:f     r10.0<0;1,0>:f                   {Compacted,$12.dst}
(W)     send.ugm (1|M0)          null     r7      r4:1    a0.0        0x22009504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L29280:
        join (8|M0)                          L29832
L29296:
(W)     add (1|M0)               r7.0<1>:d     r7.1<0;1,0>:d     6:w               {Compacted,$13.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r7.0<0;1,0>:d     r6.10<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r7.0<1>:d     r7.0<0;1,0>:d     r6.5<0;1,0>:d    {Compacted}
        cmp (8|M0)    (eq)f1.1   null<1>:w     r1.0<1;1,0>:w     6:w
(W)     add3 (1|M0)              r7.0<1>:d     r83.0<0;0>:d      r7.0<0;0>:d       r7.4<0>:d        {I@2}
(W)     mul (1|M0)               r7.2<1>:d     r7.0<0;1,0>:d     1032:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$11.src}
        add (8|M0)               r4.0<1>:d     r7.2<0;1,0>:d     r5.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          null     r4      r8:2    a0.0        0x22001504           {ExBSO,A@1,$0} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
(~f1.1) goto (8|M0)                          L29560                  L29560
L29424:
(W)     mov (1|M0)               r7.0<1>:ud    0x2838:uw
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$0.src}
(W)     send.slm (1|M0)          r8       r7      null:0  0x0            0x02108500           {A@2,$7} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x2818:uw                              {$7.src}
(W)     send.slm (1|M0)          r4       r7      null:0  0x0            0x02108500           {A@1,$8} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     add (1|M0)               r7.0<1>:ud    r7.2<0;1,0>:d     1024:w               {$8.src}
        sync.nop                             null                             {Compacted,$8.dst}
(W)     mov (1|M0)               r4.1<1>:f     r8.0<0;1,0>:f                    {Compacted,$7.dst}
(W)     send.ugm (1|M0)          null     r7      r4:1    a0.0        0x22009504           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L29560:
        join (8|M0)                          L29832
L29576:
(W)     add (1|M0)               r7.0<1>:d     r7.1<0;1,0>:d     7:w               {Compacted,$2.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r7.0<0;1,0>:d     r6.10<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r7.0<1>:d     r7.0<0;1,0>:d     r6.5<0;1,0>:d    {Compacted}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r1.0<1;1,0>:w     7:w
        sync.nop                             null                             {Compacted,$0.src}
(W)     add3 (1|M0)              r4.0<1>:d     r83.0<0;0>:d      r7.0<0;0>:d       r7.4<0>:d        {I@2}
(W)     mul (1|M0)               r7.0<1>:d     r4.0<0;1,0>:d     1032:w               {Compacted,I@1}
        add (8|M0)               r4.0<1>:d     r7.0<0;1,0>:d     r5.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          null     r4      r2:2    a0.0        0x22001504           {ExBSO,A@1,$6} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L29832                  L29832
L29704:
(W)     mov (1|M0)               r2.0<1>:ud    0x283C:uw                              {$6.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
(W)     send.slm (1|M0)          r4       r2      null:0  0x0            0x02108500           {A@2,$7} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r2.0<1>:ud    0x281C:uw                              {$7.src}
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x02108500           {A@1,$8} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     add (1|M0)               r2.0<1>:ud    r7.0<0;1,0>:d     1024:w               {$8.src}
        sync.nop                             null                             {Compacted,$8.dst}
(W)     mov (1|M0)               r3.1<1>:f     r4.0<0;1,0>:f                    {Compacted,$7.dst}
(W)     send.ugm (1|M0)          null     r2      r3:1    a0.0        0x22009504           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L29832:
        join (8|M0)                          L29848
L29848:
(W)     mov (8|M0)               r112.0<1>:f   r50.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r112    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L29872:
(W)     mov (16|M0)              null<1>:ud    0x552E7694:ud
(W)     mov (16|M0)              null<1>:ud    0xC6A8E8F8:ud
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
