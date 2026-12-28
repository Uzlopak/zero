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
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mul (1|M0)               acc0.0<1>:d   r50.6<0;1,0>:d    r6.2<0;1,0>:uw   {A@1}
(W)     mach (1|M0)              r13.0<1>:d    r50.6<0;1,0>:d    r6.1<0;1,0>:d
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r7.3<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r4.0<1>:d     r13.0<0;1,0>:d    3:w               {Compacted,I@2}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r6.6<0;1,0>:d     0:w
(W)     mul (1|M0)               acc0.0<1>:d   r4.0<0;1,0>:d     r6.12<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r83.0<1>:d    r4.0<0;1,0>:d     r6.6<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r50.6<0;1,0>:d    r6.0<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r84.0<1>:d    r50.6<0;1,0>:d    r6.0<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               r7.5<1>:d     r50.1<0;1,0>:d
(W)     shl (1|M0)               r4.0<1>:ud    r84.0<0;1,0>:d    2:w               {I@2}
(W)     mov (1|M0)               r7.4<1>:d     r50.7<0;1,0>:d
(W)     send.ugm (1|M0)          r2       r4      null:0  a0.0        0x22108500           {ExBSO,A@2,$0} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     add (1|M0)               r4.0<1>:d     r6.0<0;1,0>:d     -1:w               {Compacted,$0.src}
(W)     sel (1|M0)    (lt)f0.0   r4.0<1>:ud    r4.0<0;1,0>:ud    r5.7<0;1,0>:ud   {I@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     sel (1|M0)    (lt)f0.0   r7.7<1>:ud    r2.0<0;1,0>:ud    r4.0<0;1,0>:ud   {I@1}
(W)     add (1|M0)               r4.0<1>:d     r7.7<0;1,0>:d     63:w               {Compacted,I@1}
(W)     shr (1|M0)               r13.1<1>:ud   r4.0<0;1,0>:ud    6:w               {I@1}
(~f0.0) goto (8|M0)                          L632                  L632
L600:
(W)     mov (1|M0)               r4.2<1>:d     -1:w
        goto (8|M0)                          L632                  L1104
L632:
        join (8|M0)                          L1104
L648:
(W)     add (1|M0)               r13.4<1>:d    r13.1<0;1,0>:d    r6.6<0;1,0>:d    {I@5}
(W)     add3 (1|M0)              r4.1<1>:d     r13.1<0;0>:d      r6.6<0;0>:d       -1:w
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.6<1>:f     r6.6<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r4.3<1>:f     r4.1<0;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r4.0<1>:ud    r4.6<0;1,0>:f                    {F@2}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.inv (1|M0)          r4.1<1>:f     r4.6<0;1,0>:f                    {$4}
        sync.nop                             null                             {Compacted,$4.dst}
(W)     add (1|M0)               r83.4<1>:d    r6.6<0;1,0>:d     -r4.0<0;1,0>:d   {I@1}
(W)     mov (1|M0)               r4.0<1>:f     0xB4C00000:f                               {Compacted,I@1}
(W)     mad (1|M0)               r13.3<1>:f    r4.1<0;0>:f       r4.0<0;0>:f       r4.1<0>:f        {F@1}
(W)     mov (1|M0)               r4.0<1>:ud    r4.3<0;1,0>:f                    {F@1}
(W)     mul (1|M0)               r4.1<1>:f     r4.3<0;1,0>:f     r13.3<0;1,0>:f
(W)     add3 (1|M0)              r83.5<1>:d    r13.4<0;0>:d      -r4.0<0;0>:d      -1:w               {I@1}
(W)     mov (1|M0)               r4.7<1>:ud    r4.1<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r4.0<1>:f     r83.4<0;1,0>:ud                  {Compacted,I@2}
(W)     mov (1|M0)               r4.1<1>:f     r83.5<0;1,0>:ud                  {I@1}
(W)     mov (1|M0)               r13.2<1>:f    r4.7<0;1,0>:ud
(W)     mad (1|M0)               r13.5<1>:f    r4.3<0;0>:f       r13.2<0;0>:f      -r4.6<0>:f       {F@1}
(W)     mad (1|M0)               r4.0<1>:f     r4.1<0;0>:f       r13.2<0;0>:f      -r4.0<0>:f
(W)     add (1|M0)               r4.0<1>:f     r13.5<0;1,0>:f    r4.0<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r13.2<1>:f    r13.3<0;1,0>:f    r4.0<0;1,0>:f    {F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r13.3<1>:ud   r13.2<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r13.2<1>:d    r13.3<0;1,0>:d    r4.7<0;1,0>:d    {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r13.2<0;1,0>:d    r6.12<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r4.0<1>:d     r13.2<0;1,0>:d    r6.6<0;1,0>:d
(W)     add3 (1|M0)              r4.0<1>:d     r13.4<0;0>:d      -r4.0<0;0>:d      -1:w               {I@1}
(W)     cmp (1|M0)    (ge)f0.0   r4.0<1>:ud    r4.0<0;1,0>:ud    r6.6<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r4.2<1>:d     r13.3<0;0>:d      r4.7<0;0>:d       -r4.0<0>:d       {I@1}
L1104:
        join (8|M0)                          L1120
L1120:
(W)     mul (1|M0)               acc0.0<1>:d   r7.4<0;1,0>:d     r4.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r79.0<1>:d    r7.4<0;1,0>:d     r4.2<0;1,0>:d
        mov (8|M0)               r66.0<1>:d    r1.0<1;1,0>:uw
(W)     add (1|M0)               r4.0<1>:d     r79.0<0;1,0>:d    r4.2<0;1,0>:d    {Compacted,I@2}
(W)     sel (1|M0)    (lt)f0.0   r7.6<1>:ud    r13.1<0;1,0>:ud   r4.0<0;1,0>:ud   {I@1}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r79.0<0;1,0>:ud   r7.6<0;1,0>:ud   {I@1}
(f1.1)  goto (8|M0)                          L1408                  L1408
L1224:
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r1.0<1;1,0>:uw    0x8:uw
(~f1.0) goto (8|M0)                          L1408                  L23664
L1256:
(W)     shl (1|M0)               r4.0<1>:d     r7.5<0;1,0>:d     3:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
        or (8|M0)                r12.0<1>:d    r4.0<0;1,0>:d     r66.0<1;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r4.0<1>:d     1024:w
(W)     mul (8|M0)               acc0.0<1>:d   r12.0<1;1,0>:d    r6.12<0;1,0>:uw  {Compacted,I@2}
        mach (8|M0)              r12.0<1>:d    r12.0<1;1,0>:d    r6.6<0;1,0>:d    {Compacted}
        mov (8|M0)               r2.0<1>:f     -inf:f                               {Compacted}
        add3 (8|M0)              r8.0<1>:d     r83.0<0;0>:d      r12.0<1;0>:d      r7.4<0>:d        {I@1}
        mov (8|M0)               r3.0<1>:d     0:w                               {$1.dst}
        mad (8|M0)               r8.0<1>:d     r4.0<0;0>:w       r8.0<1;0>:d       1032:w               {I@2}
        send.ugm (8|M0)          null     r8      r2:2    a0.0        0x22001504           {ExBSO,A@1,$5} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
        goto (8|M0)                          L1408                  L23664
L1408:
        join (8|M0)                          L23664
L1424:
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0x200:uw
(W)     mov (8|M0)               r77.0<1>:w    0x76543210:v
(~f0.1) goto (8|M0)                          L1984                  L1984
L1472:
        shl (8|M0)               r4.0<1>:w     r1.0<1;1,0>:w     3:w
        shr (8|M0)               r2.0<1>:ud    r66.0<1;1,0>:ud   3:w               {$5.src}
        and (8|M0)               r4.0<1>:w     r4.0<1;1,0>:w     56:w               {I@2}
        and (8|M0)               r14.0<1>:d    r2.0<1;1,0>:d     7:w               {Compacted,I@2}
        mov (8|M0)               r16.0<1>:d    r4.0<1;1,0>:uw                   {I@2}
        mov (8|M0)               r2.0<1>:f     r66.0<1;1,0>:f                   {Compacted,I@2}
// The query, four pieces of 16 bytes a lane: a lane's piece k lies 2,048 bytes behind piece 0 in the query and in SLM, as
// its start r2 is below 128. All four are asked for before the first is waited for.
(W)     add (1|M0)               r4.0<1>:d     r13.0<0;1,0>:d    r7.5<0;1,0>:d    {Compacted}
        sync.nop                             null                             {Compacted,$1.dst}
        shl (8|M0)               r3.0<1>:d     r2.0<1;1,0>:d     4:w               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r4.0<1>:d     r4.0<0;1,0>:d     13:w               {Compacted,I@3}
        and (8|M0)               r12.0<1>:d    r2.0<1;1,0>:d     448:w               {Compacted}
        or (8|M0)                r3.0<1>:d     r4.0<0;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@2}
        add (8|M0)               r20.0<1>:d    r3.0<1;1,0>:d     2048:w             {I@1}
        add (8|M0)               r21.0<1>:d    r3.0<1;1,0>:d     4096:w             {I@2}
        add (8|M0)               r22.0<1>:d    r3.0<1;1,0>:d     6144:w             {I@3}
        send.ugm (8|M0)          r24      r3      null:0  a0.0        0x22403500           {ExBSO,A@1,$7} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r28      r20     null:0  a0.0        0x22403500           {ExBSO,$8} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r32      r21     null:0  a0.0        0x22403500           {ExBSO,$9} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r36      r22     null:0  a0.0        0x22403500           {ExBSO,$10} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        bfn.0xFE (8|M0)          r3.0<1>:ud    r12.0<1;0>:ud     r16.0<1;0>:ud     r14.0<1>:ud      {$7.src} // s0|s1|s2
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     4:w               {Compacted,I@1}
        add (8|M0)               r40.0<1>:d    r3.0<1;1,0>:d     2048:w             {I@1}
        add (8|M0)               r41.0<1>:d    r3.0<1;1,0>:d     4096:w             {I@2}
        add (8|M0)               r42.0<1>:d    r3.0<1;1,0>:d     6144:w             {I@3}
        sync.nop                             null                             {Compacted,$7.dst}
        send.slm (8|M0)          null     r3      r24:4   0x0            0x02003504           {A@1,$6} // wr:1+4, rd:0; store.slm.d32x4.a32
        sync.nop                             null                             {Compacted,$8.dst}
        send.slm (8|M0)          null     r40     r28:4   0x0            0x02003504           {A@1,$11} // wr:1+4, rd:0; store.slm.d32x4.a32
        sync.nop                             null                             {Compacted,$9.dst}
        send.slm (8|M0)          null     r41     r32:4   0x0            0x02003504           {A@1,$12} // wr:1+4, rd:0; store.slm.d32x4.a32
        sync.nop                             null                             {Compacted,$10.dst}
        send.slm (8|M0)          null     r42     r36:4   0x0            0x02003504           {A@1,$13} // wr:1+4, rd:0; store.slm.d32x4.a32
        sync.allrd                           ($6,$11,$12,$13)
L1744:
        join (8|M0)                          L1984
L1760:
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0x8:uw
(~f1.1) goto (8|M0)                          L1984                  L1984
L1792:
        shl (8|M0)               r3.0<1>:w     r1.0<1;1,0>:w     2:w               {$6.src}
        mov (8|M0)               r2.0<1>:f     -inf:f                               {Compacted,I@6}
        or (8|M0)                r4.0<1>:w     r3.0<1;1,0>:w     10240:w               {I@1}
        mov (8|M0)               r8.0<1>:ud    r4.0<1;1,0>:uw                   {I@1}
        or (8|M0)                r4.0<1>:w     r3.0<1;1,0>:w     10272:w
        send.slm (8|M0)          null     r8      r2:1    0x0            0x02000504           {A@1,$8} // wr:1+1, rd:0; store.slm.d32.a32
        or (8|M0)                r3.0<1>:w     r3.0<1;1,0>:w     10304:w
        sync.nop                             null                             {Compacted,$8.src}
        mov (8|M0)               r8.0<1>:ud    r4.0<1;1,0>:uw                   {I@2}
        mov (8|M0)               r2.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r3.0<1>:ud    r3.0<1;1,0>:uw                   {I@2}
        send.slm (8|M0)          null     r8      r2:1    0x0            0x02000504           {A@1,$9} // wr:1+1, rd:0; store.slm.d32.a32
        mov (8|M0)               r2.0<1>:f     1.0:f                               {Compacted,$9.src}
        send.slm (8|M0)          null     r3      r2:1    0x0            0x02000504           {A@1,$10} // wr:1+1, rd:0; store.slm.d32.a32
L1984:
        join (8|M0)                          L23664
L2000:
(W)     mov (1|M0)               r6.28<2>:b    r50.8<0;1,0>:b
(W)     mul (1|M0)               r6.1<1>:d     r6.1<0;1,0>:d     144:w               {Compacted}
        sync.allrd                           ($5,$10)
(W)     send.slm (1|M0)          r2       r50     null:0  0x0            0x0210001F           {$11} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$11.dst}
(W)     mov (1|M0)               r2.2<1>:ud    0x0:ud
(W)     mov (2|M0)               r2.10<1>:ub   r50.11<0;1,0>:ub
(W)     send.gtwy (1|M0)         null     r2      null:0  0x0            0x02000004           {A@1,$12} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     mov (1|M0)               r4.6<1>:d     r6.28<0;1,0>:ub
        mov (8|M0)               r78.0<1>:d    r77.0<1;1,0>:uw
        mov (8|M0)               r44.0<1>:ud   0x0:ud
        mov (8|M0)               r45.0<1>:ud   0x0:ud
        mov (8|M0)               r42.0<1>:ud   0x0:ud
        mov (8|M0)               r43.0<1>:ud   0x0:ud
        mov (8|M0)               r40.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r41.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r38.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r39.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r36.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r37.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r34.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r35.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r8.0<1>:f     0.0:f                               {Compacted,$6.src}
        mov (8|M0)               r9.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r2.0<1>:f     0.0:f                               {Compacted,$12.src}
        mov (8|M0)               r3.0<1>:f     0.0:f                               {Compacted,$1.dst}
L2328:
(W)     shl (1|M0)               r6.0<1>:d     r79.0<0;1,0>:d    6:w               {Compacted}
(W)     add (1|M0)               r4.7<1>:d     r7.7<0;1,0>:d     -r6.0<0;1,0>:d   {I@1}
(W)     sel (1|M0)    (lt)f0.0   r4.2<1>:ud    r4.7<0;1,0>:ud    0x40:uw              {I@1}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r4.2<0;1,0>:ud    r66.0<1;1,0>:ud  {I@1}
(~f1.0) goto (8|M0)                          L2904                  L2904
L2400:
        add3 (8|M0)              acc0.0<1>:d   r84.0<0;0>:d      r6.0<0;0>:d       r66.0<1>:d
(W)     mov (1|M0)               a0.0<1>:ud    r7.3<0;1,0>:d                    {A@1}
        shl (8|M0)               r12.0<1>:d    acc0.0<1;1,0>:d   2:w
(W)     add (1|M0)               r6.0<1>:d     r5.7<0;1,0>:d     -1:w               {Compacted}
        sync.nop                             null                             {Compacted,$13.src}
        add (8|M0)               r10.0<1>:d    r12.0<1;1,0>:d    4:w               {Compacted,I@2}
        send.ugm (8|M0)          r11      r10     null:0  a0.0        0x22100500           {ExBSO,A@1,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sel (8|M0)    (lt)f0.0   r11.0<1>:ud   r11.0<1;1,0>:ud   r6.0<0;1,0>:ud   {Compacted,$14.dst}
(W)     mul (1|M0)               r6.0<1>:d     r7.5<0;1,0>:d     144:w               {Compacted}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r11.0<1;1,0>:ud   r5.6<0;1,0>:ud   {I@2}
(~f0.0) sel (8|M0)               r10.0<1>:d    r5.6<0;1,0>:d     0:w
        add (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    -r10.0<1;1,0>:d  {Compacted,I@1}
        shl (8|M0)               r10.0<1>:d    r66.0<1;1,0>:d    2:w               {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r11.0<1;1,0>:d    r6.2<0;1,0>:uw   {Compacted,I@2}
        mach (8|M0)              r11.0<1>:d    r11.0<1;1,0>:d    r6.1<0;1,0>:d    {Compacted}
        add (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    268445792:d               {I@3}
        add (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    r6.0<0;1,0>:d    {Compacted,I@2}
        send.slm (8|M0)          null     r10     r11:1   0x0            0x02000504           {A@1,$15} // wr:1+1, rd:0; store.slm.d32.a32
(f0.0)  goto (8|M0)                          L2720                  L2720
L2624:
        cmp (8|M0)    (eq)f0.1   null<1>:w     r1.0<1;1,0>:w     0:w
(~f0.1) goto (8|M0)                          L2720                  L2904
L2656:
(W)     mov (1|M0)               r10.0<1>:ud   0x2960:uw                              {$15.src}
(W)     mov (1|M0)               r6.0<1>:d     0:w
(W)     send.slm (1|M0)          null     r10     r6:1    0x0            0x02008504           {A@1,$0} // wr:1+1, rd:0; store.slm.d32x1t.a32
        goto (8|M0)                          L2720                  L2904
L2720:
        join (8|M0)                          L2904
L2736:
        add (8|M0)               r11.0<1>:d    r66.0<1;1,0>:d    1:w               {Compacted,$15.src}
        cmp (8|M0)    (eq)f0.0   null<1>:d     r11.0<1;1,0>:d    r4.2<0;1,0>:d    {I@1}
(f0.0)  goto (8|M0)                          L2856                  L2856
L2776:
(W)     mov (1|M0)               a0.0<1>:ud    r7.3<0;1,0>:d                    {A@1}
        add (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    8:w               {Compacted}
        sync.nop                             null                             {Compacted,$0.src}
        send.ugm (8|M0)          r10      r12     null:0  a0.0        0x22100500           {ExBSO,A@1,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r10.0<1;1,0>:ud   r5.6<0;1,0>:ud   {$2.dst}
(f1.1)  goto (8|M0)                          L2856                  L2904
L2856:
        join (8|M0)                          L2904
L2872:
        mov (8|M0)               r10.0<1>:ud   0x2960:uw                              {$0.src}
        send.slm (8|M0)          null     r10     r11:1   0x0            0x02000504           {A@1,$3} // wr:1+1, rd:0; store.slm.d32.a32
L2904:
        join (8|M0)                          L21336
L2920:
        sync.allrd                           ($0,$3,$13,$15)
(W)     send.slm (1|M0)          r10      r50     null:0  0x0            0x0210001F           {$4} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (8|M0)               null<1>:ud    r10.0<1;1,0>:ud                  {$4.dst}
(W)     mov (1|M0)               r10.2<1>:f    0.0:f                               {Compacted,I@1}
(W)     mov (2|M0)               r10.10<1>:ub  r50.11<0;1,0>:ub                 {F@1}
(W)     send.gtwy (1|M0)         null     r10     null:0  0x0            0x02000004           {A@1,$5} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     mov (1|M0)               r10.0<1>:ud   0x2960:uw                              {$5.src}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r4.2<0;1,0>:ud    r4.6<0;1,0>:ud
(W)     send.slm (1|M0)          r6       r10     null:0  0x0            0x02108500           {A@2,$6} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r4.0<1>:f     -7.052966e-38:f                               {Compacted}
(~f1.1) goto (8|M0)                          L13176                  L13176
L3096:
(W)     mov (1|M0)               r4.3<1>:f     7.052966e-38:f                               {Compacted}
(W)     mov (1|M0)               r4.1<1>:d     r4.6<0;1,0>:d
// The cells of this thread's keys, asked for once: a thread takes keys r4.6, r4.6 + 16, ... of the chunk, four at most. They are kept in
// r0, which nothing reads after the start: the round's cell is r0.0, and every round's end moves the next one down.
(W)     shl (1|M0)               r18.0<1>:d    r4.6<0;1,0>:d     2:w               {I@1}
        and (8|M0)               r19.0<1>:d    r77.0<1;1,0>:uw   3:w
        shl (8|M0)               r19.0<1>:d    r19.0<1;1,0>:d    6:w               {I@1}
        add (8|M0)               r18.0<1>:d    r18.0<0;1,0>:d    r19.0<1;1,0>:d    {I@1}
        add (8|M0)               r18.0<1>:d    r18.0<1;1,0>:d    268445792:d       {I@1}
        send.slm (8|M0)          r0       r18     null:0  0x0            0x02100500           {A@1,$15} // wr:1+0, rd:1; load.slm.d32.a32
// The first round's key; the end of every round asks for the next one's.
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r4.1<0;1,0>:ud    r6.0<0;1,0>:ud   {$6.dst}
        sync.nop                             null                             {Compacted,$7.src}
        mov (8|M0)               r12.0<1>:d    r77.0<1;1,0>:uw
(W&f1.0) sel (1|M0)              r10.4<1>:d    r4.4<0;1,0>:d     r5.0<0;1,0>:d    {$8.src}
        shl (8|M0)               r10.0<1>:w    r77.0<1;1,0>:w    4:w
(W&f1.0) sel (1|M0)              r13.1<1>:d    r4.5<0;1,0>:d     r5.1<0;1,0>:d
        sync.nop                             null                             {Compacted,$8.dst}
        sync.nop                             null                             {Compacted,$15.dst}
(W)     addc (1|M0)              r13.0<1>:ud   r10.4<0;1,0>:ud   r0.0<0;1,0>:ud   {AccWrEn,I@3}
        mov (8|M0)               r10.0<1>:d    r10.0<1;1,0>:uw                  {I@3}
(W)     mov (1|M0)               r15.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r16.0<1>:ud   r13.0<0;1,0>:ud   r10.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
        shl (8|M0)               r10.0<1>:d    r12.0<1;1,0>:d    1:w               {Compacted}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r14.0<1>:ud   r13.0<0;1,0>:ud   0x80:ud              {AccWrEn}
(W)     add (1|M0)               r77.4<1>:ud   r15.0<0;1,0>:ud   r13.1<0;1,0>:ud  {I@5}
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r15.0<1>:ud   r14.0<0;1,0>:ud   r10.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
        shr (8|M0)               r12.0<1>:ud   r12.0<1;1,0>:ud   31:w
(W)     add (1|M0)               r77.5<1>:ud   r13.0<0;1,0>:ud   r77.4<0;1,0>:ud  {I@3}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud
        add3 (8|M0)              r14.0<1>:ud   acc0.0<1;0>:ud    r77.5<0;0>:ud     r12.0<1>:ud      {I@2}
        add (8|M0)               r12.1<2>:ud   r11.0<1;1,0>:ud   r77.4<0;1,0>:ud
        mov (8|M0)               r12.0<2>:d    r16.0<1;1,0>:d
        mov (8|M0)               r10.1<2>:ud   r14.0<1;1,0>:ud                  {I@3}
        mov (8|M0)               r10.0<2>:d    r15.0<1;1,0>:d
        send.ugm (8|M0)          r122     r12     null:0  0x0            0x04403580           {A@3,$3} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r126     r10     null:0  0x0            0x04100B80           {A@1,$13} // wr:2+0, rd:1; load.ugm.d16u32.a64
L3120:
        sync.nop                             null                             {Compacted,$7.src}
        sync.nop                             null                             {Compacted,$3.dst}
        mov (8|M0)               r22.0<1>:ud   r122.0<1;1,0>:ud
        mov (8|M0)               r23.0<1>:ud   r123.0<1;1,0>:ud
        mov (8|M0)               r24.0<1>:ud   r124.0<1;1,0>:ud
        mov (8|M0)               r25.0<1>:ud   r125.0<1;1,0>:ud
        sync.nop                             null                             {Compacted,$13.dst}
        mov (8|M0)               r15.0<1>:ud   r126.0<1;1,0>:ud
        sync.nop                             null                             {Compacted,I@1}
        shr (8|M0)               r12.0<1>:ud   r22.0<1;1,0>:ud   12:w
        and (8|M0)               r11.0<1>:d    r15.0<2;1,0>:uw   255:w
        shr (8|M0)               r13.0<1>:ud   r22.0<1;1,0>:ud   8:w
        and (8|M0)               acc0.0<1>:d   r12.0<1;1,0>:d    15:w               {Compacted,I@3}
        shl (8|M0)               r14.0<1>:d    r11.0<1;1,0>:d    20:w               {Compacted,I@3}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r11.0<1;1,0>:ud   0x7:uw
        shr (8|M0)               r16.0<1>:ud   r22.0<1;1,0>:ud   4:w
        mov (8|M0)               r10.0<1>:f    r11.0<1;1,0>:ud                  {Compacted}
        cmp (8|M0)    (eq)f0.1   null<1>:d     r11.0<1;1,0>:d    127:w
        and (8|M0)               acc2.0<1>:d   r13.0<1;1,0>:d    15:w               {Compacted,I@6}
        shl (8|M0)               r18.0<1>:d    acc0.0<1;1,0>:d   22:w
        add (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    1006632960:d               {I@6}
        shl (8|M0)               r12.0<1>:d    acc0.0<1;1,0>:d   28:w
        shr (8|M0)               r17.0<1>:ud   r23.0<1;1,0>:ud   12:w
        and (8|M0)               r32.0<1>:d    r22.0<1;1,0>:d    -2147483648:d
        shr (8|M0)               r20.0<1>:ud   r23.0<1;1,0>:ud   8:w
        and (8|M0)               acc0.0<1>:d   r16.0<1;1,0>:d    15:w               {Compacted,I@7}
        mul (8|M0)               r10.0<1>:f    r10.0<1;1,0>:f    1.953125e-03:f               {Compacted,F@1}
        shl (8|M0)               r19.0<1>:d    acc2.0<1;1,0>:d   22:w
        bfn.0xE0 (8|M0)          r11.0<1>:ud   r18.0<1;0>:ud     r12.0<1;0>:ud     r4.0<0>:ud       {I@6} // (s0|s1)&s2
(f1.0)  mov (8|M0)               r10.0<1>:ud   r14.0<1;1,0>:ud                  {F@1}
        shl (8|M0)               r13.0<1>:d    acc2.0<1;1,0>:d   28:w
        shr (8|M0)               r12.0<1>:ud   r22.0<1;1,0>:ud   20:w
        shr (8|M0)               r14.0<1>:ud   r22.0<1;1,0>:ud   6:w
        shr (8|M0)               r29.0<1>:ud   r22.0<1;1,0>:ud   24:w
        and (8|M0)               r33.0<1>:d    r22.0<1;1,0>:d    15:w               {Compacted}
        shr (8|M0)               r21.0<1>:ud   r23.0<1;1,0>:ud   4:w
        and (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    15:w               {Compacted}
        and (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    15:w               {Compacted}
        shl (8|M0)               r27.0<1>:d    acc0.0<1;1,0>:d   22:w
(~f0.1) sel (8|M0)               acc2.0<1>:f   r10.0<1;1,0>:f    qnan(0x3FFFFF):f               {A@7}
        bfn.0xE0 (8|M0)          r26.0<1>:ud   r19.0<1;0>:ud     r13.0<1;0>:ud     r4.0<0>:ud       // (s0|s1)&s2
        and (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    15:w               {Compacted,I@7}
        bfn.0xF8 (8|M0)          r32.0<1>:ud   r14.0<1;0>:ud     r4.3<0;0>:ud      r32.0<1>:ud      {I@7} // s0&s1|s2
        shl (8|M0)               r16.0<1>:d    acc0.0<1;1,0>:d   28:w
        mul (8|M0)               r19.0<1>:f    r11.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@4}
        shr (8|M0)               r13.0<1>:ud   r22.0<1;1,0>:ud   16:w
        shr (8|M0)               r28.0<1>:ud   r24.0<1;1,0>:ud   12:w
        shr (8|M0)               r18.0<1>:ud   r15.0<2;1,0>:uw   8:w
        shl (8|M0)               r46.0<1>:d    r33.0<1;1,0>:d    22:w               {Compacted}
        and (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    15:w               {Compacted}
        shl (8|M0)               r30.0<1>:d    r17.0<1;1,0>:d    22:w               {Compacted}
        shl (8|M0)               r47.0<1>:d    r20.0<1;1,0>:d    22:w               {Compacted}
        mul (8|M0)               r26.0<1>:f    r26.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        shl (8|M0)               r31.0<1>:d    r12.0<1;1,0>:d    22:w               {Compacted,I@7}
        bfn.0xE0 (8|M0)          r27.0<1>:ud   r27.0<1;0>:ud     r16.0<1;0>:ud     r4.0<0>:ud       {I@7} // (s0|s1)&s2
        shl (8|M0)               r22.0<1>:d    r29.0<1;1,0>:d    22:w               {Compacted}
        mul (8|M0)               r54.0<1>:f    r19.0<1;1,0>:f    acc2.0<1;1,0>:f  {F@2}
        and (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    15:w               {Compacted,I@7}
        shl (8|M0)               r33.0<1>:d    r33.0<1;1,0>:d    28:w               {Compacted}
        shl (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    28:w               {Compacted}
        shl (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    28:w               {Compacted}
        shl (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    28:w               {Compacted}
        shr (8|M0)               r16.0<1>:ud   r23.0<1;1,0>:ud   20:w
        shl (8|M0)               r29.0<1>:d    r29.0<1;1,0>:d    28:w               {Compacted}
        mul (8|M0)               r19.0<1>:f    r32.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        shr (8|M0)               r51.0<1>:ud   r23.0<1;1,0>:ud   6:w
        and (8|M0)               r48.0<1>:d    r23.0<1;1,0>:d    -2147483648:d
        cmp (8|M0)    (gt)f0.0   null<1>:uw    r15.0<2;1,0>:uw   0x7FF:uw
        and (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    15:w               {Compacted}
        shl (8|M0)               r14.0<1>:d    r18.0<1;1,0>:d    20:w               {Compacted}
        mul (8|M0)               r55.0<1>:f    r26.0<1;1,0>:f    acc2.0<1;1,0>:f  {F@3}
        bfn.0xE0 (8|M0)          r49.0<1>:ud   r46.0<1;0>:ud     r33.0<1;0>:ud     r4.0<0>:ud       {I@7} // (s0|s1)&s2
        and (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    15:w               {Compacted,I@7}
        bfn.0xE0 (8|M0)          r22.0<1>:ud   r22.0<1;0>:ud     r29.0<1;0>:ud     r4.0<0>:ud       {I@7} // (s0|s1)&s2
        shr (8|M0)               r32.0<1>:ud   r24.0<1;1,0>:ud   8:w               {F@2}
        bfn.0xE0 (8|M0)          r26.0<1>:ud   r31.0<1;0>:ud     r12.0<1;0>:ud     r4.0<0>:ud       {F@1} // (s0|s1)&s2
        mul (8|M0)               r33.0<1>:f    r27.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@5}
        mul (8|M0)               r46.0<1>:f    r19.0<1;1,0>:f    acc2.0<1;1,0>:f
        bfn.0xE0 (8|M0)          r29.0<1>:ud   r30.0<1;0>:ud     r17.0<1;0>:ud     r4.0<0>:ud       // (s0|s1)&s2
        and (8|M0)               r12.0<1>:d    r23.0<1;1,0>:d    15:w               {Compacted}
        shl (8|M0)               r27.0<1>:d    r21.0<1;1,0>:d    22:w               {Compacted,F@2}
        bfn.0xE0 (8|M0)          r19.0<1>:ud   r47.0<1;0>:ud     r20.0<1;0>:ud     r4.0<0>:ud       {F@1} // (s0|s1)&s2
        shr (8|M0)               r17.0<1>:ud   r23.0<1;1,0>:ud   24:w
        shl (8|M0)               r30.0<1>:d    r13.0<1;1,0>:d    22:w               {Compacted}
        shl (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    28:w               {Compacted}
        shl (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    28:w               {Compacted}
        shr (8|M0)               r20.0<1>:ud   r23.0<1;1,0>:ud   16:w
        mov (8|M0)               r11.0<1>:f    r18.0<1;1,0>:ud                  {Compacted}
        cmp (8|M0)    (eq)f1.1   null<1>:d     r18.0<1;1,0>:d    127:w
        bfn.0xF8 (8|M0)          r48.0<1>:ud   r51.0<1;0>:ud     r4.3<0;0>:ud      r48.0<1>:ud      // s0&s1|s2
        add (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    1006632960:d
        mul (8|M0)               r53.0<1>:f    r49.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        and (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    15:w               {Compacted}
        mul (8|M0)               r31.0<1>:f    r26.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        shl (8|M0)               r47.0<1>:d    r28.0<1;1,0>:d    22:w               {Compacted}
        shl (8|M0)               r23.0<1>:d    r17.0<1;1,0>:d    22:w               {Compacted,I@7}
        mul (8|M0)               r18.0<1>:f    r19.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@6}
        bfn.0xE0 (8|M0)          r49.0<1>:ud   r30.0<1;0>:ud     r13.0<1;0>:ud     r4.0<0>:ud       {F@3} // (s0|s1)&s2
        bfn.0xE0 (8|M0)          r26.0<1>:ud   r27.0<1;0>:ud     r21.0<1;0>:ud     r4.0<0>:ud       {F@2} // (s0|s1)&s2
        shl (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    28:w               {Compacted}
        shl (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    28:w               {Compacted}
        shl (8|M0)               r30.0<1>:d    r12.0<1;1,0>:d    22:w               {Compacted}
        shl (8|M0)               r27.0<1>:d    r16.0<1;1,0>:d    22:w               {Compacted}
        shl (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    28:w               {Compacted}
        shl (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    28:w               {Compacted}
        and (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    15:w               {Compacted}
        shr (8|M0)               r58.0<1>:ud   r24.0<1;1,0>:ud   6:w
        mul (8|M0)               r22.0<1>:f    r22.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        mul (8|M0)               r60.0<1>:f    r33.0<1;1,0>:f    acc2.0<1;1,0>:f
        mul (8|M0)               r15.0<1>:f    r29.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        mul (8|M0)               r11.0<1>:f    r11.0<1;1,0>:f    1.953125e-03:f               {Compacted}
        shl (8|M0)               r51.0<1>:d    r32.0<1;1,0>:d    22:w               {Compacted}
        mul (8|M0)               r13.0<1>:f    r48.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@7}
        mul (8|M0)               r67.0<1>:f    r18.0<1;1,0>:f    acc2.0<1;1,0>:f  {F@6}
        bfn.0xE0 (8|M0)          r47.0<1>:ud   r47.0<1;0>:ud     r28.0<1;0>:ud     r4.0<0>:ud       {I@7} // (s0|s1)&s2
        and (8|M0)               r33.0<1>:d    r24.0<1;1,0>:d    -2147483648:d               {F@5}
(f0.0)  mov (8|M0)               r11.0<1>:ud   r14.0<1;1,0>:ud                  {F@3}
        shl (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    28:w               {Compacted}
        bfn.0xE0 (8|M0)          r18.0<1>:ud   r27.0<1;0>:ud     r16.0<1;0>:ud     r4.0<0>:ud       {A@1} // (s0|s1)&s2
        bfn.0xE0 (8|M0)          r14.0<1>:ud   r23.0<1;0>:ud     r17.0<1;0>:ud     r4.0<0>:ud       // (s0|s1)&s2
        and (8|M0)               r16.0<1>:d    r24.0<1;1,0>:d    15:w               {Compacted}
        bfn.0xE0 (8|M0)          r23.0<1>:ud   r30.0<1;0>:ud     r12.0<1;0>:ud     r4.0<0>:ud       // (s0|s1)&s2
        shr (8|M0)               r12.0<1>:ud   r24.0<1;1,0>:ud   16:w
        shl (8|M0)               r30.0<1>:d    r20.0<1;1,0>:d    22:w               {Compacted}
        shl (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    28:w               {Compacted}
        mul (8|M0)               r85.0<1>:f    r53.0<1;1,0>:f    acc2.0<1;1,0>:f
        mul (8|M0)               r19.0<1>:f    r26.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        mul (8|M0)               r102.0<1>:f   r22.0<1;1,0>:f    acc2.0<1;1,0>:f
        shr (8|M0)               r29.0<1>:ud   r24.0<1;1,0>:ud   4:w
        mul (8|M0)               r64.0<1>:f    r15.0<1;1,0>:f    acc2.0<1;1,0>:f
        shr (8|M0)               r28.0<1>:ud   r24.0<1;1,0>:ud   24:w
        bfn.0xF8 (8|M0)          r33.0<1>:ud   r58.0<1;0>:ud     r4.3<0;0>:ud      r33.0<1>:ud      // s0&s1|s2
        shr (8|M0)               r17.0<1>:ud   r24.0<1;1,0>:ud   20:w
        and (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    15:w               {Compacted,I@7}
        mul (8|M0)               r73.0<1>:f    r13.0<1;1,0>:f    acc2.0<1;1,0>:f
(~f1.1) sel (8|M0)               acc0.0<1>:f   r11.0<1;1,0>:f    qnan(0x3FFFFF):f
        mul (8|M0)               r15.0<1>:f    r14.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        mul (8|M0)               r24.0<1>:f    r23.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@2}
        shr (8|M0)               r13.0<1>:ud   r25.0<1;1,0>:ud   4:w               {F@4}
        mul (8|M0)               r11.0<1>:f    r47.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        bfn.0xE0 (8|M0)          r14.0<1>:ud   r51.0<1;0>:ud     r32.0<1;0>:ud     r4.0<0>:ud       {F@3} // (s0|s1)&s2
        shl (8|M0)               r23.0<1>:d    r16.0<1;1,0>:d    22:w               {Compacted,F@2}
        shl (8|M0)               r51.0<1>:d    r78.0<1;1,0>:d    4:w               {Compacted}
        shl (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    28:w               {Compacted}
        bfn.0xE0 (8|M0)          r20.0<1>:ud   r30.0<1;0>:ud     r20.0<1;0>:ud     r4.0<0>:ud       // (s0|s1)&s2
        send.slm (8|M0)          r106     r51     null:0  0x0            0x02403500           {A@3,$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        shr (8|M0)               r21.0<1>:ud   r25.0<1;1,0>:ud   8:w
        mul (8|M0)               r65.0<1>:f    r19.0<1;1,0>:f    acc2.0<1;1,0>:f
        and (8|M0)               r29.0<1>:d    r29.0<1;1,0>:d    15:w               {Compacted}
        mul (8|M0)               r81.0<1>:f    r24.0<1;1,0>:f    acc2.0<1;1,0>:f
        and (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    15:w               {Compacted}
        mul (8|M0)               r62.0<1>:f    r11.0<1;1,0>:f    acc0.0<1;1,0>:f  {F@3}
        mul (8|M0)               r19.0<1>:f    r18.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        bfn.0xE0 (8|M0)          r24.0<1>:ud   r23.0<1;0>:ud     r16.0<1;0>:ud     r4.0<0>:ud       {A@3} // (s0|s1)&s2
        mul (8|M0)               r11.0<1>:f    r33.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        shl (8|M0)               r23.0<1>:d    r12.0<1;1,0>:d    22:w               {Compacted}
        shl (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    28:w               {Compacted}
        mul (8|M0)               r49.0<1>:f    r49.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        mul (8|M0)               r27.0<1>:f    r20.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@7}
        and (8|M0)               r16.0<1>:d    r25.0<1;1,0>:d    15:w               {Compacted}
        and (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    15:w               {Compacted}
        and (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    15:w               {Compacted,I@7}
        shl (8|M0)               r26.0<1>:d    r29.0<1;1,0>:d    22:w               {Compacted,I@7}
        mul (8|M0)               r69.0<1>:f    r19.0<1;1,0>:f    acc2.0<1;1,0>:f  {F@4}
        mul (8|M0)               r74.0<1>:f    r11.0<1;1,0>:f    acc0.0<1;1,0>:f  {F@4}
        shl (8|M0)               r29.0<1>:d    r29.0<1;1,0>:d    28:w               {Compacted}
        shl (8|M0)               r19.0<1>:d    r13.0<1;1,0>:d    22:w               {Compacted,A@2}
        bfn.0xE0 (8|M0)          r11.0<1>:ud   r23.0<1;0>:ud     r12.0<1;0>:ud     r4.0<0>:ud       {A@1} // (s0|s1)&s2
        shl (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    28:w               {Compacted}
        mul (8|M0)               acc1.0<1>:f   r31.0<1;1,0>:f    acc2.0<1;1,0>:f
        mul (8|M0)               r70.0<1>:f    r15.0<1;1,0>:f    acc2.0<1;1,0>:f
        shl (8|M0)               r47.0<1>:d    r28.0<1;1,0>:d    22:w               {Compacted}
        mul (8|M0)               acc3.0<1>:f   r49.0<1;1,0>:f    acc2.0<1;1,0>:f
        mul (8|M0)               r68.0<1>:f    r27.0<1;1,0>:f    acc2.0<1;1,0>:f
        shl (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    28:w               {Compacted}
        shl (8|M0)               r10.0<1>:d    r16.0<1;1,0>:d    22:w               {Compacted,I@7}
        shl (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    28:w               {Compacted}
        mul (8|M0)               r14.0<1>:f    r14.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        shl (8|M0)               r30.0<1>:d    r21.0<1;1,0>:d    22:w               {Compacted,I@7}
        bfn.0xE0 (8|M0)          r18.0<1>:ud   r26.0<1;0>:ud     r29.0<1;0>:ud     r4.0<0>:ud       {I@7} // (s0|s1)&s2
        mul (8|M0)               r11.0<1>:f    r11.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@7}
        bfn.0xE0 (8|M0)          r12.0<1>:ud   r19.0<1;0>:ud     r13.0<1;0>:ud     r4.0<0>:ud       {I@7} // (s0|s1)&s2
        shl (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    28:w               {Compacted}
        shl (8|M0)               r26.0<1>:d    r17.0<1;1,0>:d    22:w               {Compacted}
        shl (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    28:w               {Compacted}
        bfn.0xE0 (8|M0)          r15.0<1>:ud   r47.0<1;0>:ud     r28.0<1;0>:ud     r4.0<0>:ud       {A@5} // (s0|s1)&s2
        bfn.0xE0 (8|M0)          r10.0<1>:ud   r10.0<1;0>:ud     r16.0<1;0>:ud     r4.0<0>:ud       {I@7} // (s0|s1)&s2
        mul (8|M0)               r71.0<1>:f    r14.0<1;1,0>:f    acc0.0<1;1,0>:f  {F@2}
        mul (8|M0)               r97.0<1>:f    r11.0<1;1,0>:f    acc0.0<1;1,0>:f  {F@2}
        add (8|M0)               r13.0<1>:d    r51.0<1;1,0>:d    3072:w
        mul (8|M0)               r47.0<1>:f    r12.0<1;1,0>:f    8.507059e+37:f               {Compacted,A@3}
        bfn.0xE0 (8|M0)          r14.0<1>:ud   r26.0<1;0>:ud     r17.0<1;0>:ud     r4.0<0>:ud       {F@3} // (s0|s1)&s2
        add (8|M0)               r11.0<1>:d    r51.0<1;1,0>:d    1024:w               {Compacted,F@2}
        add (8|M0)               r12.0<1>:d    r51.0<1;1,0>:d    2048:w               {F@1}
        bfn.0xE0 (8|M0)          r17.0<1>:ud   r30.0<1;0>:ud     r21.0<1;0>:ud     r4.0<0>:ud       // (s0|s1)&s2
        add (8|M0)               r21.0<1>:d    r51.0<1;1,0>:d    4096:w
        shr (8|M0)               r56.0<1>:ud   r25.0<1;1,0>:ud   12:w
        mul (8|M0)               r20.0<1>:f    r18.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        mul (8|M0)               r18.0<1>:f    r15.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        mul (8|M0)               r15.0<1>:f    r24.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        mul (8|M0)               r24.0<1>:f    r10.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@7}
        mul (8|M0)               r10.0<1>:f    r54.0<1;1,0>:f    r109.0<1;1,0>:f  {Compacted,$11.dst}
        send.slm (8|M0)          r110     r13     null:0  0x0            0x02403500           {A@7,$12} // wr:1+0, rd:4; load.slm.d32x4.a32
        sync.nop                             null                             {Compacted,I@5}
        send.slm (8|M0)          r114     r11     null:0  0x0            0x02403500           {$14} // wr:1+0, rd:4; load.slm.d32x4.a32
        sync.nop                             null                             {Compacted,I@4}
        send.slm (8|M0)          r86      r12     null:0  0x0            0x02403500           {$1} // wr:1+0, rd:4; load.slm.d32x4.a32
        sync.nop                             null                             {Compacted,I@2}
        send.slm (8|M0)          r118     r21     null:0  0x0            0x02403500           {$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        and (8|M0)               r56.0<1>:d    r56.0<1;1,0>:d    15:w               {Compacted,I@1}
        mul (8|M0)               r72.0<1>:f    r20.0<1;1,0>:f    acc0.0<1;1,0>:f  {F@5}
        mad (8|M0)               acc2.0<1>:f   r10.0<1;0>:f      r55.0<1;0>:f      r108.0<1>:f      {Compacted,F@2}
        shl (8|M0)               r63.0<1>:d    r56.0<1;1,0>:d    22:w               {Compacted,I@1}
        shl (8|M0)               r56.0<1>:d    r56.0<1;1,0>:d    28:w               {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r60.0<1;0>:f      r107.0<1>:f
        and (8|M0)               r61.0<1>:d    r25.0<1;1,0>:d    -2147483648:d
        shr (8|M0)               r58.0<1>:ud   r25.0<1;1,0>:ud   6:w
        mul (8|M0)               r98.0<1>:f    r18.0<1;1,0>:f    acc0.0<1;1,0>:f
        bfn.0xE0 (8|M0)          r19.0<1>:ud   r63.0<1;0>:ud     r56.0<1;0>:ud     r4.0<0>:ud       {I@3} // (s0|s1)&s2
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r85.0<1;0>:f      r106.0<1>:f
        shr (8|M0)               r56.0<1>:ud   r25.0<1;1,0>:ud   24:w
        mul (8|M0)               r23.0<1>:f    r17.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        mul (8|M0)               r29.0<1>:f    r54.0<1;1,0>:f    r89.0<1;1,0>:f   {Compacted,$1.dst}
        sync.nop                             null                             {Compacted,$2.dst}
        mul (8|M0)               r13.0<1>:f    r54.0<1;1,0>:f    r121.0<1;1,0>:f  {Compacted,$12.src}
        bfn.0xF8 (8|M0)          r61.0<1>:ud   r58.0<1;0>:ud     r4.3<0;0>:ud      r61.0<1>:ud      {I@3} // s0&s1|s2
        mul (8|M0)               r59.0<1>:f    r19.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@3}
        mul (8|M0)               r10.0<1>:f    r54.0<1;1,0>:f    r113.0<1;1,0>:f  {Compacted,$12.dst}
        add (8|M0)               r58.0<1>:f    acc2.0<1;1,0>:f   0.0:f               {Compacted,I@1}
        shl (8|M0)               r19.0<1>:d    r56.0<1;1,0>:d    22:w               {Compacted,F@3}
        mul (8|M0)               acc2.0<1>:f   r54.0<1;1,0>:f    r117.0<1;1,0>:f  {Compacted,$14.dst}
        shl (8|M0)               r56.0<1>:d    r56.0<1;1,0>:d    28:w               {Compacted}
        mul (8|M0)               r14.0<1>:f    r14.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        shr (8|M0)               r21.0<1>:ud   r25.0<1;1,0>:ud   20:w
        shr (8|M0)               r20.0<1>:ud   r25.0<1;1,0>:ud   16:w
        bfn.0xE0 (8|M0)          r33.0<1>:ud   r19.0<1;0>:ud     r56.0<1;0>:ud     r4.0<0>:ud       {I@3} // (s0|s1)&s2
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r55.0<1;0>:f      r116.0<1>:f
        mad (8|M0)               r18.0<1>:f    r29.0<1;0>:f      r55.0<1;0>:f      r88.0<1>:f       {Compacted}
        mad (8|M0)               r17.0<1>:f    r10.0<1;0>:f      r55.0<1;0>:f      r112.0<1>:f      {Compacted,F@6}
        mad (8|M0)               r16.0<1>:f    r13.0<1;0>:f      r55.0<1;0>:f      r120.0<1>:f      {Compacted}
        mul (8|M0)               r96.0<1>:f    r14.0<1;1,0>:f    acc0.0<1;1,0>:f  {F@5}
        and (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    15:w               {Compacted,I@3}
        and (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    15:w               {Compacted,I@3}
        mad (8|M0)               r13.0<1>:f    acc2.0<1;0>:f     r60.0<1;0>:f      r115.0<1>:f
        mad (8|M0)               r12.0<1>:f    r18.0<1;0>:f      r60.0<1;0>:f      r87.0<1>:f       {Compacted,F@5}
        mad (8|M0)               r19.0<1>:f    r17.0<1;0>:f      r60.0<1;0>:f      r111.0<1>:f      {Compacted,A@3}
        mad (8|M0)               r18.0<1>:f    r16.0<1;0>:f      r60.0<1;0>:f      r119.0<1>:f      {Compacted,F@5}
        add (8|M0)               r14.0<1>:d    r51.0<1;1,0>:d    128:w               {Compacted,F@5}
        mul (8|M0)               acc2.0<1>:f   r15.0<1;1,0>:f    acc0.0<1;1,0>:f
        mul (8|M0)               r75.0<1>:f    r59.0<1;1,0>:f    acc0.0<1;1,0>:f
        shl (8|M0)               r63.0<1>:d    r20.0<1;1,0>:d    22:w               {Compacted,I@2}
        mad (8|M0)               r15.0<1>:f    r13.0<1;0>:f      r85.0<1;0>:f      r114.0<1>:f      {Compacted,F@6}
        mad (8|M0)               r13.0<1>:f    r12.0<1;0>:f      r85.0<1;0>:f      r86.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r12.0<1>:f    r19.0<1;0>:f      r85.0<1;0>:f      r110.0<1>:f      {Compacted,F@6}
        mad (8|M0)               r11.0<1>:f    r18.0<1;0>:f      r85.0<1;0>:f      r118.0<1>:f      {Compacted,F@6}
        send.slm (8|M0)          r86      r14     null:0  0x0            0x02403500           {A@2,$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        shl (8|M0)               r59.0<1>:d    r21.0<1;1,0>:d    22:w               {Compacted}
        shl (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    28:w               {Compacted}
        shl (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    28:w               {Compacted}
        mul (8|M0)               r99.0<1>:f    r23.0<1;1,0>:f    acc0.0<1;1,0>:f
        bfn.0xE0 (8|M0)          r17.0<1>:ud   r63.0<1;0>:ud     r20.0<1;0>:ud     r4.0<0>:ud       {I@2} // (s0|s1)&s2
        bfn.0xE0 (8|M0)          r23.0<1>:ud   r59.0<1;0>:ud     r21.0<1;0>:ud     r4.0<0>:ud       {A@1} // (s0|s1)&s2
        add (8|M0)               r26.0<1>:d    r51.0<1;1,0>:d    7168:w
        mul (8|M0)               r25.0<1>:f    r61.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        add (8|M0)               r14.0<1>:d    r51.0<1;1,0>:d    5120:w               {$4.src}
        add (8|M0)               r63.0<1>:f    r15.0<1;1,0>:f    0.0:f               {Compacted,I@4}
        mul (8|M0)               r21.0<1>:f    r33.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@3}
        mul (8|M0)               r10.0<1>:f    r17.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        mul (8|M0)               r16.0<1>:f    r23.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        add (8|M0)               r15.0<1>:d    r51.0<1;1,0>:d    6144:w               {F@4}
        sync.nop                             null                             {Compacted,I@3}
        send.slm (8|M0)          r110     r26     null:0  0x0            0x02403500           {$5} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r106     r15     null:0  0x0            0x02403500           {A@1,$8} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               r101.0<1>:f   r47.0<1;1,0>:f    acc0.0<1;1,0>:f
        mul (8|M0)               r100.0<1>:f   r24.0<1;1,0>:f    acc0.0<1;1,0>:f
        add (8|M0)               r59.0<1>:d    r51.0<1;1,0>:d    2176:w
        mul (8|M0)               r76.0<1>:f    r25.0<1;1,0>:f    acc0.0<1;1,0>:f
        mul (8|M0)               r82.0<1>:f    r21.0<1;1,0>:f    acc0.0<1;1,0>:f  {F@6}
        mul (8|M0)               r80.0<1>:f    r10.0<1;1,0>:f    acc0.0<1;1,0>:f  {F@6}
        mul (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    acc0.0<1;1,0>:f  {F@6}
        send.slm (8|M0)          r22      r14     null:0  0x0            0x02403500           {A@4,$9} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r26.0<1>:d    r51.0<1;1,0>:d    1152:w               {Compacted,$5.src}
        add (8|M0)               r61.0<1>:f    r13.0<1;1,0>:f    0.0:f               {Compacted}
        mul (8|M0)               r13.0<1>:f    r46.0<1;1,0>:f    r89.0<1;1,0>:f   {Compacted,$4.dst}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r30      r26     null:0  0x0            0x02403500           {$10} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r26      r59     null:0  0x0            0x02403500           {$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r56.0<1>:f    r12.0<1;1,0>:f    0.0:f               {Compacted}
        mad (8|M0)               r12.0<1>:f    r13.0<1;0>:f      r102.0<1;0>:f     r88.0<1>:f       {Compacted,F@2}
        add (8|M0)               r47.0<1>:f    r11.0<1;1,0>:f    0.0:f               {Compacted}
        mad (8|M0)               r12.0<1>:f    r12.0<1;0>:f      acc1.0<1;0>:f     r87.0<1>:f       {Compacted,F@2}
        mul (8|M0)               r18.0<1>:f    r54.0<1;1,0>:f    r113.0<1;1,0>:f  {Compacted,$5.dst}
        mul (8|M0)               r21.0<1>:f    r54.0<1;1,0>:f    r109.0<1;1,0>:f  {Compacted,$8.dst}
        mul (8|M0)               r11.0<1>:f    r54.0<1;1,0>:f    r25.0<1;1,0>:f   {Compacted,$9.dst}
        mad (8|M0)               r10.0<1>:f    r12.0<1;0>:f      acc3.0<1;0>:f     r86.0<1>:f       {Compacted,F@4}
        mad (8|M0)               r13.0<1>:f    r11.0<1;0>:f      r55.0<1;0>:f      r24.0<1>:f       {Compacted,F@2}
        mad (8|M0)               r12.0<1>:f    r21.0<1;0>:f      r55.0<1;0>:f      r108.0<1>:f      {Compacted}
        mad (8|M0)               r16.0<1>:f    r18.0<1;0>:f      r55.0<1;0>:f      r112.0<1>:f      {Compacted}
        mul (8|M0)               r15.0<1>:f    r46.0<1;1,0>:f    r29.0<1;1,0>:f   {Compacted,$11.dst}
        add (8|M0)               r58.0<1>:f    r58.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,F@5}
        mul (8|M0)               r19.0<1>:f    r46.0<1;1,0>:f    r33.0<1;1,0>:f   {Compacted,$10.dst}
        mad (8|M0)               r17.0<1>:f    r13.0<1;0>:f      r60.0<1;0>:f      r23.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r13.0<1>:f    r12.0<1;0>:f      r60.0<1;0>:f      r107.0<1>:f      {Compacted,F@6}
        mad (8|M0)               r16.0<1>:f    r16.0<1;0>:f      r60.0<1;0>:f      r111.0<1>:f      {Compacted,F@6}
        mad (8|M0)               r11.0<1>:f    r19.0<1;0>:f      r102.0<1;0>:f     r32.0<1>:f       {Compacted,F@4}
        mad (8|M0)               r10.0<1>:f    r15.0<1;0>:f      r102.0<1;0>:f     r28.0<1>:f       {Compacted}
        add (8|M0)               r14.0<1>:d    r51.0<1;1,0>:d    256:w               {Compacted}
        mad (8|M0)               r11.0<1>:f    r11.0<1;0>:f      acc1.0<1;0>:f     r31.0<1>:f       {Compacted,F@2}
        mad (8|M0)               r10.0<1>:f    r10.0<1;0>:f      acc1.0<1;0>:f     r27.0<1>:f       {Compacted,F@2}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r86      r14     null:0  0x0            0x02403500           {$12} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               r15.0<1>:f    r17.0<1;0>:f      r85.0<1;0>:f      r22.0<1>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r13.0<1;0>:f      r85.0<1;0>:f      r106.0<1>:f      {Compacted}
        mad (8|M0)               r12.0<1>:f    r16.0<1;0>:f      r85.0<1;0>:f      r110.0<1>:f      {Compacted}
        mad (8|M0)               r11.0<1>:f    r11.0<1;0>:f      acc3.0<1;0>:f     r30.0<1>:f       {Compacted,F@5}
        mad (8|M0)               r10.0<1>:f    r10.0<1;0>:f      acc3.0<1;0>:f     r26.0<1>:f       {Compacted,F@5}
        add (8|M0)               r14.0<1>:d    r51.0<1;1,0>:d    3200:w               {$12.src}
        add (8|M0)               r16.0<1>:d    r51.0<1;1,0>:d    5248:w               {F@3}
        add (8|M0)               r17.0<1>:d    r51.0<1;1,0>:d    6272:w
        add (8|M0)               r60.0<1>:f    r15.0<1;1,0>:f    0.0:f               {Compacted}
        add (8|M0)               r54.0<1>:f    r61.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,F@2}
        add (8|M0)               r15.0<1>:d    r51.0<1;1,0>:d    4224:w               {F@2}
        add (8|M0)               r61.0<1>:d    r51.0<1;1,0>:d    7296:w               {F@1}
        send.slm (8|M0)          r90      r14     null:0  0x0            0x02403500           {A@5,$14} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r106     r16     null:0  0x0            0x02403500           {A@4,$1} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r122     r17     null:0  0x0            0x02403500           {A@3,$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r118     r15     null:0  0x0            0x02403500           {A@2,$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r110     r61     null:0  0x0            0x02403500           {A@1,$5} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r59.0<1>:f    r13.0<1;1,0>:f    0.0:f               {Compacted}
        mul (8|M0)               r13.0<1>:f    r64.0<1;1,0>:f    r89.0<1;1,0>:f   {Compacted,$12.dst}
        add (8|M0)               r57.0<1>:f    r12.0<1;1,0>:f    0.0:f               {Compacted}
        mad (8|M0)               r12.0<1>:f    r13.0<1;0>:f      r67.0<1;0>:f      r88.0<1>:f       {Compacted,F@2}
        mul (8|M0)               r25.0<1>:f    r46.0<1;1,0>:f    r109.0<1;1,0>:f  {Compacted,$1.dst}
        mul (8|M0)               r13.0<1>:f    r46.0<1;1,0>:f    r93.0<1;1,0>:f   {Compacted,$14.dst}
        mul (8|M0)               r33.0<1>:f    r46.0<1;1,0>:f    r125.0<1;1,0>:f  {Compacted,$2.dst}
        mad (8|M0)               r12.0<1>:f    r12.0<1;0>:f      r65.0<1;0>:f      r87.0<1>:f       {Compacted,F@4}
        mul (8|M0)               r29.0<1>:f    r46.0<1;1,0>:f    r121.0<1;1,0>:f  {Compacted,$4.dst}
        mul (8|M0)               r21.0<1>:f    r46.0<1;1,0>:f    r113.0<1;1,0>:f  {Compacted,$5.dst}
        add (8|M0)               r55.0<1>:f    r63.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r11.0<1>:f    r12.0<1;0>:f      r81.0<1;0>:f      r86.0<1>:f       {Compacted,F@4}
        mad (8|M0)               r17.0<1>:f    r13.0<1;0>:f      r102.0<1;0>:f     r92.0<1>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r29.0<1;0>:f      r102.0<1;0>:f     r120.0<1>:f      {Compacted,F@5}
        mad (8|M0)               r12.0<1>:f    r25.0<1;0>:f      r102.0<1;0>:f     r108.0<1>:f      {Compacted}
        mad (8|M0)               r20.0<1>:f    r33.0<1;0>:f      r102.0<1;0>:f     r124.0<1>:f      {Compacted}
        mad (8|M0)               r10.0<1>:f    r21.0<1;0>:f      r102.0<1;0>:f     r112.0<1>:f      {Compacted,F@7}
        add (8|M0)               r58.0<1>:f    r58.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted,F@6}
        mad (8|M0)               r16.0<1>:f    r17.0<1;0>:f      acc1.0<1;0>:f     r91.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r13.0<1>:f    r13.0<1;0>:f      acc1.0<1;0>:f     r119.0<1>:f      {Compacted,F@6}
        mad (8|M0)               r12.0<1>:f    r12.0<1;0>:f      acc1.0<1;0>:f     r107.0<1>:f      {Compacted,F@6}
        mad (8|M0)               r11.0<1>:f    r20.0<1;0>:f      acc1.0<1;0>:f     r123.0<1>:f      {Compacted,F@6}
        mad (8|M0)               r10.0<1>:f    r10.0<1;0>:f      acc1.0<1;0>:f     r111.0<1>:f      {Compacted,F@6}
        add (8|M0)               r14.0<1>:d    r51.0<1;1,0>:d    5376:w
        mad (8|M0)               r15.0<1>:f    r16.0<1;0>:f      acc3.0<1;0>:f     r90.0<1>:f       {Compacted,F@5}
        mad (8|M0)               acc1.0<1>:f   r13.0<1;0>:f      acc3.0<1;0>:f     r118.0<1>:f      {Compacted,F@5}
        mad (8|M0)               r12.0<1>:f    r12.0<1;0>:f      acc3.0<1;0>:f     r106.0<1>:f      {Compacted,F@5}
        mad (8|M0)               r11.0<1>:f    r11.0<1;0>:f      acc3.0<1;0>:f     r122.0<1>:f      {Compacted,F@5}
        mad (8|M0)               acc3.0<1>:f   r10.0<1;0>:f      acc3.0<1;0>:f     r110.0<1>:f      {Compacted,F@5}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r124     r14     null:0  0x0            0x02403500           {$8} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r85.0<1>:f    r47.0<1;1,0>:f    acc1.0<1;1,0>:f
        add (8|M0)               r86.0<1>:f    r60.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,F@4}
        add (8|M0)               r87.0<1>:f    r59.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted,F@4}
        add (8|M0)               r57.0<1>:f    r57.0<1;1,0>:f    acc3.0<1;1,0>:f
        add (8|M0)               r13.0<1>:d    r51.0<1;1,0>:d    4352:w
        add (8|M0)               r12.0<1>:d    r51.0<1;1,0>:d    3328:w               {F@3}
        add (8|M0)               r60.0<1>:d    r51.0<1;1,0>:d    7424:w
        add (8|M0)               r11.0<1>:d    r51.0<1;1,0>:d    2304:w               {F@2}
        add (8|M0)               r59.0<1>:d    r51.0<1;1,0>:d    6400:w
        add (8|M0)               r10.0<1>:d    r51.0<1;1,0>:d    1280:w               {Compacted}
        send.slm (8|M0)          r114     r13     null:0  0x0            0x02403500           {A@6,$9} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r110     r12     null:0  0x0            0x02403500           {A@5,$10} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r102     r60     null:0  0x0            0x02403500           {A@4,$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r106     r11     null:0  0x0            0x02403500           {A@3,$12} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r120     r59     null:0  0x0            0x02403500           {A@2,$14} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r90      r10     null:0  0x0            0x02403500           {A@1,$1} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               r21.0<1>:f    r64.0<1;1,0>:f    r127.0<1;1,0>:f  {Compacted,$8.dst}
        mul (8|M0)               r25.0<1>:f    r64.0<1;1,0>:f    r117.0<1;1,0>:f  {Compacted,$9.dst}
        mul (8|M0)               r29.0<1>:f    r64.0<1;1,0>:f    r113.0<1;1,0>:f  {Compacted,$10.dst}
        mul (8|M0)               r13.0<1>:f    r64.0<1;1,0>:f    r105.0<1;1,0>:f  {Compacted,$11.dst}
        mul (8|M0)               acc3.0<1>:f   r64.0<1;1,0>:f    r109.0<1;1,0>:f  {Compacted,$12.dst}
        mul (8|M0)               r17.0<1>:f    r64.0<1;1,0>:f    r123.0<1;1,0>:f  {Compacted,$14.dst}
        mul (8|M0)               acc1.0<1>:f   r64.0<1;1,0>:f    r93.0<1;1,0>:f   {Compacted,$1.dst}
        add (8|M0)               r56.0<1>:f    r56.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r67.0<1;0>:f      r92.0<1>:f
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r67.0<1;0>:f      r108.0<1>:f
        mad (8|M0)               r28.0<1>:f    r29.0<1;0>:f      r67.0<1;0>:f      r112.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r24.0<1>:f    r25.0<1;0>:f      r67.0<1;0>:f      r116.0<1>:f      {Compacted}
        mad (8|M0)               r10.0<1>:f    r21.0<1;0>:f      r67.0<1;0>:f      r126.0<1>:f      {Compacted}
        mad (8|M0)               r20.0<1>:f    r17.0<1;0>:f      r67.0<1;0>:f      r122.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r12.0<1>:f    r13.0<1;0>:f      r67.0<1;0>:f      r104.0<1>:f      {Compacted}
        add (8|M0)               r14.0<1>:d    r51.0<1;1,0>:d    4480:w
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r65.0<1;0>:f      r91.0<1>:f
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r65.0<1;0>:f      r107.0<1>:f
        mad (8|M0)               r28.0<1>:f    r28.0<1;0>:f      r65.0<1;0>:f      r111.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r13.0<1>:f    r24.0<1;0>:f      r65.0<1;0>:f      r115.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r21.0<1>:f    r10.0<1;0>:f      r65.0<1;0>:f      r125.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r20.0<1>:f    r20.0<1;0>:f      r65.0<1;0>:f      r121.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r19.0<1>:f    r12.0<1;0>:f      r65.0<1;0>:f      r103.0<1>:f      {Compacted,F@7}
        add (8|M0)               r52.0<1>:d    r51.0<1;1,0>:d    7552:w
        mad (8|M0)               r17.0<1>:f    acc1.0<1;0>:f     r81.0<1;0>:f      r90.0<1>:f
        mad (8|M0)               r16.0<1>:f    acc3.0<1;0>:f     r81.0<1;0>:f      r106.0<1>:f
        mad (8|M0)               r15.0<1>:f    r28.0<1;0>:f      r81.0<1;0>:f      r110.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r13.0<1>:f    r13.0<1;0>:f      r81.0<1;0>:f      r114.0<1>:f      {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   r21.0<1;0>:f      r81.0<1;0>:f      r124.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r11.0<1>:f    r20.0<1;0>:f      r81.0<1;0>:f      r120.0<1>:f      {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   r19.0<1;0>:f      r81.0<1;0>:f      r102.0<1>:f      {Compacted,F@7}
        add (8|M0)               r29.0<1>:d    r51.0<1;1,0>:d    6528:w
        add (8|M0)               r59.0<1>:f    r86.0<1;1,0>:f    acc3.0<1;1,0>:f
        add (8|M0)               r86.0<1>:f    r57.0<1;1,0>:f    acc1.0<1;1,0>:f
        add (8|M0)               r10.0<1>:d    r51.0<1;1,0>:d    384:w               {Compacted}
        add (8|M0)               r61.0<1>:f    r56.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,F@7}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r90      r10     null:0  0x0            0x02403500           {$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r60.0<1>:f    r85.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r67.0<1>:f    r87.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted,F@6}
        add (8|M0)               r12.0<1>:d    r51.0<1;1,0>:d    2432:w
        add (8|M0)               r15.0<1>:d    r51.0<1;1,0>:d    5504:w               {F@3}
        add (8|M0)               r13.0<1>:d    r51.0<1;1,0>:d    3456:w               {F@2}
        add (8|M0)               r11.0<1>:d    r51.0<1;1,0>:d    1408:w               {Compacted,F@1}
        mul (8|M0)               acc3.0<1>:f   r73.0<1;1,0>:f    r93.0<1;1,0>:f   {Compacted,$2.dst}
        send.slm (8|M0)          r114     r14     null:0  0x0            0x02403500           {$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r122     r29     null:0  0x0            0x02403500           {$5} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r46      r12     null:0  0x0            0x02403500           {A@4,$8} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r110     r13     null:0  0x0            0x02403500           {A@2,$9} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r29      r52     null:0  0x0            0x02403500           {$10} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r64.0<1>:f    r55.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted}
        add (8|M0)               r63.0<1>:f    r54.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted}
        send.slm (8|M0)          r54      r11     null:0  0x0            0x02403500           {A@1,$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r70.0<1;0>:f      r92.0<1>:f
        send.slm (8|M0)          r92      r15     null:0  0x0            0x02403500           {A@1,$12} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r69.0<1;0>:f      r91.0<1>:f
        mul (8|M0)               r25.0<1>:f    r73.0<1;1,0>:f    r117.0<1;1,0>:f  {Compacted,$4.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r68.0<1;0>:f      r90.0<1>:f
        mul (8|M0)               r17.0<1>:f    r73.0<1;1,0>:f    r125.0<1;1,0>:f  {Compacted,$5.dst}
        mul (8|M0)               r27.0<1>:f    r73.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted,$8.dst}
        mul (8|M0)               r33.0<1>:f    r73.0<1;1,0>:f    r113.0<1;1,0>:f  {Compacted,$9.dst}
        mul (8|M0)               r13.0<1>:f    r73.0<1;1,0>:f    r32.0<1;1,0>:f   {Compacted,$10.dst}
        add (8|M0)               r52.0<1>:f    r58.0<1;1,0>:f    acc3.0<1;1,0>:f
        mul (8|M0)               acc3.0<1>:f   r73.0<1;1,0>:f    r95.0<1;1,0>:f   {Compacted,$12.dst}
        mul (8|M0)               acc1.0<1>:f   r73.0<1;1,0>:f    r57.0<1;1,0>:f   {Compacted,$11.dst}
        add (8|M0)               r14.0<1>:d    r51.0<1;1,0>:d    640:w               {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r70.0<1;0>:f      r56.0<1>:f
        mad (8|M0)               r22.0<1>:f    r27.0<1;0>:f      r70.0<1;0>:f      r48.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r26.0<1>:f    r33.0<1;0>:f      r70.0<1;0>:f      r112.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r10.0<1>:f    r25.0<1;0>:f      r70.0<1;0>:f      r116.0<1>:f      {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r70.0<1;0>:f      r94.0<1>:f
        mad (8|M0)               r20.0<1>:f    r17.0<1;0>:f      r70.0<1;0>:f      r124.0<1>:f      {Compacted}
        mad (8|M0)               r12.0<1>:f    r13.0<1;0>:f      r70.0<1;0>:f      r31.0<1>:f       {Compacted,F@7}
        add (8|M0)               r18.0<1>:d    r51.0<1;1,0>:d    4608:w
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r69.0<1;0>:f      r55.0<1>:f
        mad (8|M0)               r11.0<1>:f    r22.0<1;0>:f      r69.0<1;0>:f      r47.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r21.0<1>:f    r26.0<1;0>:f      r69.0<1;0>:f      r111.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r13.0<1>:f    r10.0<1;0>:f      r69.0<1;0>:f      r115.0<1>:f      {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r69.0<1;0>:f      r93.0<1>:f
        mad (8|M0)               r23.0<1>:f    r20.0<1;0>:f      r69.0<1;0>:f      r123.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r19.0<1>:f    r12.0<1;0>:f      r69.0<1;0>:f      r30.0<1>:f       {Compacted,F@7}
        add (8|M0)               r25.0<1>:d    r51.0<1;1,0>:d    6656:w               {F@4}
        mad (8|M0)               r17.0<1>:f    acc1.0<1;0>:f     r68.0<1;0>:f      r54.0<1>:f
        mad (8|M0)               r16.0<1>:f    r11.0<1;0>:f      r68.0<1;0>:f      r46.0<1>:f       {Compacted}
        mad (8|M0)               r15.0<1>:f    r21.0<1;0>:f      r68.0<1;0>:f      r110.0<1>:f      {Compacted}
        mad (8|M0)               r13.0<1>:f    r13.0<1;0>:f      r68.0<1;0>:f      r114.0<1>:f      {Compacted}
        mad (8|M0)               r12.0<1>:f    acc3.0<1;0>:f     r68.0<1;0>:f      r92.0<1>:f
        mad (8|M0)               acc3.0<1>:f   r23.0<1;0>:f      r68.0<1;0>:f      r122.0<1>:f      {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   r19.0<1;0>:f      r68.0<1;0>:f      r29.0<1>:f       {Compacted,F@7}
        send.slm (8|M0)          r90      r14     null:0  0x0            0x02403500           {A@3,$14} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r86.0<1>:f    r86.0<1;1,0>:f    acc1.0<1;1,0>:f
        add (8|M0)               r10.0<1>:d    r51.0<1;1,0>:d    512:w               {Compacted}
        add (8|M0)               r19.0<1>:d    r51.0<1;1,0>:d    5632:w               {F@2}
        send.slm (8|M0)          r102     r10     null:0  0x0            0x02403500           {A@2,$1} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r65.0<1>:f    r64.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted}
        add (8|M0)               r53.0<1>:f    r61.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted}
        add (8|M0)               r85.0<1>:f    r67.0<1;1,0>:f    acc3.0<1;1,0>:f
        add (8|M0)               r64.0<1>:f    r63.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted}
        add (8|M0)               r17.0<1>:d    r51.0<1;1,0>:d    3584:w               {F@4}
        add (8|M0)               r15.0<1>:d    r51.0<1;1,0>:d    1536:w               {Compacted,F@3}
        add (8|M0)               r67.0<1>:d    r51.0<1;1,0>:d    7680:w               {F@2}
        add (8|M0)               r16.0<1>:d    r51.0<1;1,0>:d    2560:w               {F@1}
        send.slm (8|M0)          r114     r18     null:0  0x0            0x02403500           {$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r118     r25     null:0  0x0            0x02403500           {$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r122     r19     null:0  0x0            0x02403500           {A@5,$5} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r46      r17     null:0  0x0            0x02403500           {A@4,$8} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r106     r67     null:0  0x0            0x02403500           {A@2,$9} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r54      r16     null:0  0x0            0x02403500           {A@1,$10} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r70.0<1>:f    r59.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted}
        add (8|M0)               r63.0<1>:f    r60.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted}
        send.slm (8|M0)          r58      r15     null:0  0x0            0x02403500           {A@1,$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               acc1.0<1>:f   r62.0<1;1,0>:f    r105.0<1;1,0>:f  {Compacted,$1.dst}
        mul (8|M0)               acc3.0<1>:f   r74.0<1;1,0>:f    r93.0<1;1,0>:f   {Compacted,$14.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r71.0<1;0>:f      r104.0<1>:f
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r98.0<1;0>:f      r92.0<1>:f
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r72.0<1;0>:f      r103.0<1>:f
        mul (8|M0)               r23.0<1>:f    r62.0<1;1,0>:f    r117.0<1;1,0>:f  {Compacted,$2.dst}
        mul (8|M0)               r33.0<1>:f    r62.0<1;1,0>:f    r121.0<1;1,0>:f  {Compacted,$4.dst}
        mul (8|M0)               r10.0<1>:f    r62.0<1;1,0>:f    r125.0<1;1,0>:f  {Compacted,$5.dst}
        mul (8|M0)               r22.0<1>:f    r62.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted,$8.dst}
        mul (8|M0)               r25.0<1>:f    r62.0<1;1,0>:f    r109.0<1;1,0>:f  {Compacted,$9.dst}
        mad (8|M0)               r13.0<1>:f    acc3.0<1;0>:f     r96.0<1;0>:f      r91.0<1>:f
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc2.0<1;0>:f     r102.0<1>:f
        mul (8|M0)               acc3.0<1>:f   r62.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted,$11.dst}
        mul (8|M0)               r11.0<1>:f    r62.0<1;1,0>:f    r57.0<1;1,0>:f   {Compacted,$10.dst}
        add (8|M0)               r52.0<1>:f    r52.0<1;1,0>:f    acc1.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   r13.0<1;0>:f      r97.0<1;0>:f      r90.0<1>:f       {Compacted,F@5}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r71.0<1;0>:f      r60.0<1>:f
        mad (8|M0)               r24.0<1>:f    r11.0<1;0>:f      r71.0<1;0>:f      r56.0<1>:f       {Compacted,F@4}
        mad (8|M0)               r22.0<1>:f    r22.0<1;0>:f      r71.0<1;0>:f      r48.0<1>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r23.0<1;0>:f      r71.0<1;0>:f      r116.0<1>:f      {Compacted}
        mad (8|M0)               r21.0<1>:f    r10.0<1;0>:f      r71.0<1;0>:f      r124.0<1>:f      {Compacted}
        mad (8|M0)               r11.0<1>:f    r33.0<1;0>:f      r71.0<1;0>:f      r120.0<1>:f      {Compacted}
        mad (8|M0)               r15.0<1>:f    r25.0<1;0>:f      r71.0<1;0>:f      r108.0<1>:f      {Compacted}
        add (8|M0)               r52.0<1>:f    r52.0<1;1,0>:f    acc1.0<1;1,0>:f  {F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r72.0<1;0>:f      r59.0<1>:f
        mad (8|M0)               acc1.0<1>:f   r24.0<1;0>:f      r72.0<1;0>:f      r55.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r20.0<1>:f    r22.0<1;0>:f      r72.0<1;0>:f      r47.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r13.0<1>:f    r13.0<1;0>:f      r72.0<1;0>:f      r115.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r12.0<1>:f    r21.0<1;0>:f      r72.0<1;0>:f      r123.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r11.0<1>:f    r11.0<1;0>:f      r72.0<1;0>:f      r119.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r16.0<1>:f    r15.0<1;0>:f      r72.0<1;0>:f      r107.0<1>:f      {Compacted,F@7}
        add (8|M0)               r14.0<1>:d    r51.0<1;1,0>:d    768:w               {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     acc2.0<1;0>:f     r58.0<1>:f
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc2.0<1;0>:f     r54.0<1>:f
        mad (8|M0)               r15.0<1>:f    r20.0<1;0>:f      acc2.0<1;0>:f     r46.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r13.0<1>:f    r13.0<1;0>:f      acc2.0<1;0>:f     r114.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r12.0<1>:f    r12.0<1;0>:f      acc2.0<1;0>:f     r122.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r11.0<1>:f    r11.0<1;0>:f      acc2.0<1;0>:f     r118.0<1>:f      {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   r16.0<1;0>:f      acc2.0<1;0>:f     r106.0<1>:f      {Compacted,F@7}
        add (8|M0)               r18.0<1>:d    r51.0<1;1,0>:d    5760:w
        add (8|M0)               r72.0<1>:f    r86.0<1;1,0>:f    acc2.0<1;1,0>:f
        send.slm (8|M0)          r86      r14     null:0  0x0            0x02403500           {A@1,$12} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r59.0<1>:d    r51.0<1;1,0>:d    7808:w
        add (8|M0)               r58.0<1>:d    r51.0<1;1,0>:d    6784:w
        add (8|M0)               r69.0<1>:f    r65.0<1;1,0>:f    acc3.0<1;1,0>:f
        add (8|M0)               r68.0<1>:f    r64.0<1;1,0>:f    acc1.0<1;1,0>:f
        add (8|M0)               r53.0<1>:f    r53.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted}
        add (8|M0)               r14.0<1>:d    r51.0<1;1,0>:d    1664:w               {Compacted,$12.src}
        add (8|M0)               r17.0<1>:d    r51.0<1;1,0>:d    4736:w
        add (8|M0)               r16.0<1>:d    r51.0<1;1,0>:d    3712:w
        add (8|M0)               r15.0<1>:d    r51.0<1;1,0>:d    2688:w               {F@1}
        send.slm (8|M0)          r114     r18     null:0  0x0            0x02403500           {A@7,$14} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r120     r59     null:0  0x0            0x02403500           {A@6,$1} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r102     r58     null:0  0x0            0x02403500           {A@5,$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r90      r14     null:0  0x0            0x02403500           {A@4,$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r110     r17     null:0  0x0            0x02403500           {A@3,$5} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r124     r16     null:0  0x0            0x02403500           {A@2,$8} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r106     r15     null:0  0x0            0x02403500           {A@1,$9} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r73.0<1>:d    r51.0<1;1,0>:d    2816:w
        add (8|M0)               r67.0<1>:f    r63.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r75.0<1;1,0>:f    r89.0<1;1,0>:f   {Compacted,$12.dst}
        add (8|M0)               r13.0<1>:d    r51.0<1;1,0>:d    1792:w               {Compacted,F@2}
        add (8|M0)               r70.0<1>:f    r70.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r62      r13     null:0  0x0            0x02403500           {$10} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r99.0<1;0>:f      r88.0<1>:f
        send.slm (8|M0)          r58      r73     null:0  0x0            0x02403500           {$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r71.0<1>:f    r85.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r57.0<1>:f    r74.0<1;1,0>:f    r117.0<1;1,0>:f  {Compacted,$14.dst}
        mul (8|M0)               r29.0<1>:f    r74.0<1;1,0>:f    r113.0<1;1,0>:f  {Compacted,$5.dst}
        mul (8|M0)               r49.0<1>:f    r74.0<1;1,0>:f    r109.0<1;1,0>:f  {Compacted,$9.dst}
// The next round's cell, 16 keys on; (f0.0): there is such a round.
(W)     add (1|M0)               r81.0<1>:ud   r4.1<0;1,0>:ud    16:uw
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r81.0<0;1,0>:ud   r4.2<0;1,0>:ud                   {I@1}
        sync.nop                             null                             {Compacted,$10.src}
        mul (8|M0)               r13.0<1>:f    r74.0<1;1,0>:f    r127.0<1;1,0>:f  {Compacted,$8.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r101.0<1;0>:f     r87.0<1>:f
        sync.nop                             null                             {Compacted,$11.src}
        mul (8|M0)               r73.0<1>:f    r74.0<1;1,0>:f    r123.0<1;1,0>:f  {Compacted,$1.dst}
        mul (8|M0)               acc2.0<1>:f   r74.0<1;1,0>:f    r93.0<1;1,0>:f   {Compacted,$4.dst}
        mul (8|M0)               acc1.0<1>:f   r74.0<1;1,0>:f    r105.0<1;1,0>:f  {Compacted,$2.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r100.0<1;0>:f     r86.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r98.0<1;0>:f      r92.0<1>:f
        mad (8|M0)               r25.0<1>:f    r49.0<1;0>:f      r98.0<1;0>:f      r108.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r21.0<1>:f    r13.0<1;0>:f      r98.0<1;0>:f      r126.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r17.0<1>:f    r29.0<1;0>:f      r98.0<1;0>:f      r112.0<1>:f      {Compacted}
        mad (8|M0)               r24.0<1>:f    r57.0<1;0>:f      r98.0<1;0>:f      r116.0<1>:f      {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r98.0<1;0>:f      r104.0<1>:f
        mad (8|M0)               r16.0<1>:f    r73.0<1;0>:f      r98.0<1;0>:f      r122.0<1>:f      {Compacted,F@7}
        mul (8|M0)               r12.0<1>:f    r75.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted,$11.dst}
        add (8|M0)               r22.0<1>:f    r52.0<1;1,0>:f    acc3.0<1;1,0>:f
        mad (8|M0)               r13.0<1>:f    acc2.0<1;0>:f     r96.0<1;0>:f      r91.0<1>:f
        mad (8|M0)               r28.0<1>:f    r25.0<1;0>:f      r96.0<1;0>:f      r107.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r25.0<1>:f    r21.0<1;0>:f      r96.0<1;0>:f      r125.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r17.0<1>:f    r17.0<1;0>:f      r96.0<1;0>:f      r111.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r24.0<1>:f    r24.0<1;0>:f      r96.0<1;0>:f      r115.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r21.0<1>:f    acc1.0<1;0>:f     r96.0<1;0>:f      r103.0<1>:f
        mad (8|M0)               r20.0<1>:f    r16.0<1;0>:f      r96.0<1;0>:f      r121.0<1>:f      {Compacted,F@7}
        mul (8|M0)               acc2.0<1>:f   r75.0<1;1,0>:f    r65.0<1;1,0>:f   {Compacted,$10.dst}
        add (8|M0)               r46.0<1>:d    r51.0<1;1,0>:d    7936:w
        mad (8|M0)               r16.0<1>:f    acc2.0<1;0>:f     r99.0<1;0>:f      r64.0<1>:f
        mad (8|M0)               r10.0<1>:f    r12.0<1;0>:f      r99.0<1;0>:f      r60.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r13.0<1>:f    r13.0<1;0>:f      r97.0<1;0>:f      r90.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   r28.0<1;0>:f      r97.0<1;0>:f      r106.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r19.0<1>:f    r25.0<1;0>:f      r97.0<1;0>:f      r124.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r17.0<1>:f    r17.0<1;0>:f      r97.0<1;0>:f      r110.0<1>:f      {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   r24.0<1;0>:f      r97.0<1;0>:f      r114.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r15.0<1>:f    r21.0<1;0>:f      r97.0<1;0>:f      r102.0<1>:f      {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   r20.0<1;0>:f      r97.0<1;0>:f      r120.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r11.0<1>:f    r16.0<1;0>:f      r101.0<1;0>:f     r63.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r21.0<1>:f    r10.0<1;0>:f      r101.0<1;0>:f     r59.0<1>:f       {Compacted,F@7}
        add (8|M0)               r12.0<1>:f    r68.0<1;1,0>:f    acc1.0<1;1,0>:f
        add (8|M0)               r68.0<1>:f    r70.0<1;1,0>:f    acc2.0<1;1,0>:f
        add (8|M0)               r70.0<1>:f    r72.0<1;1,0>:f    acc3.0<1;1,0>:f
        add (8|M0)               r14.0<1>:d    r51.0<1;1,0>:d    896:w               {Compacted}
        add (8|M0)               acc3.0<1>:f   r69.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r90      r14     null:0  0x0            0x02403500           {$12} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r67.0<1>:f    r67.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   r11.0<1;0>:f      r100.0<1;0>:f     r62.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   r21.0<1;0>:f      r100.0<1;0>:f     r58.0<1>:f       {Compacted,F@7}
        add (8|M0)               r16.0<1>:d    r51.0<1;1,0>:d    5888:w
        add (8|M0)               r69.0<1>:f    r71.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted}
        add (8|M0)               r14.0<1>:d    r51.0<1;1,0>:d    3840:w               {$12.src}
        add (8|M0)               r17.0<1>:d    r51.0<1;1,0>:d    6912:w               {F@4}
        add (8|M0)               r15.0<1>:d    r51.0<1;1,0>:d    4864:w               {F@1}
// The next round's key and scales, asked for now and moved down at the top of the loop. Its cell is r0.1. acc0 holds a weight here, so
// the carries come from compares: a sum below one of its terms wrapped. The sends run only if there is a next round.
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r81.0<0;1,0>:ud   r6.0<0;1,0>:ud
(W&f1.0) sel (1|M0)              r54.0<1>:ud   r4.4<0;1,0>:ud    r5.0<0;1,0>:ud
(W&f1.0) sel (1|M0)              r54.1<1>:ud   r4.5<0;1,0>:ud    r5.1<0;1,0>:ud
(W)     add (1|M0)               r55.0<1>:ud   r54.0<0;1,0>:ud   r0.1<0;1,0>:ud                   {I@2}
(W)     cmp (8|M0)    (lt)f1.0   r56.0<1>:ud   r55.0<0;1,0>:ud   r0.1<0;1,0>:ud                   {I@1}
(W)     add (1|M0)               r55.1<1>:d    r54.1<0;1,0>:d    -r56.0<0;1,0>:d                  {I@1}
        shl (8|M0)               r52.0<1>:d    r77.0<1;1,0>:uw   4:w
        add (8|M0)               r54.0<1>:ud   r55.0<0;1,0>:ud   r52.0<1;1,0>:ud                  {I@1}
        cmp (8|M0)    (lt)f1.0   r56.0<1>:ud   r54.0<1;1,0>:ud   r55.0<0;1,0>:ud                  {I@1}
        add (8|M0)               r56.0<1>:d    r55.1<0;1,0>:d    -r56.0<1;1,0>:d                  {I@1}
        mov (8|M0)               r110.0<2>:ud  r54.0<1;1,0>:ud                                    {I@3}
        mov (8|M0)               r110.1<2>:ud  r56.0<1;1,0>:ud                                    {I@2}
        shl (8|M0)               r52.0<1>:d    r77.0<1;1,0>:uw   1:w
        add (8|M0)               r52.0<1>:d    r52.0<1;1,0>:d    128:w                            {I@1}
        add (8|M0)               r54.0<1>:ud   r55.0<0;1,0>:ud   r52.0<1;1,0>:ud                  {I@1}
        cmp (8|M0)    (lt)f1.0   r56.0<1>:ud   r54.0<1;1,0>:ud   r55.0<0;1,0>:ud                  {I@1}
        add (8|M0)               r56.0<1>:d    r55.1<0;1,0>:d    -r56.0<1;1,0>:d                  {I@1}
        mov (8|M0)               r112.0<2>:ud  r54.0<1;1,0>:ud                                    {I@3}
        mov (8|M0)               r112.1<2>:ud  r56.0<1;1,0>:ud                                    {I@2}
(f0.0)  send.ugm (8|M0)          r122     r110    null:0  0x0            0x04403580           {A@1,$3} // wr:2+0, rd:4; load.ugm.d32x4.a64
(f0.0)  send.ugm (8|M0)          r126     r112    null:0  0x0            0x04100B80           {A@1,$13} // wr:2+0, rd:1; load.ugm.d16u32.a64
        send.slm (8|M0)          r114     r46     null:0  0x0            0x02403500           {$14} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r118     r16     null:0  0x0            0x02403500           {A@4,$1} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r86      r14     null:0  0x0            0x02403500           {A@3,$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r94      r17     null:0  0x0            0x02403500           {A@2,$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r106     r15     null:0  0x0            0x02403500           {A@1,$5} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r48.0<1>:d    r51.0<1;1,0>:d    3968:w
        add (8|M0)               r73.0<1>:d    r51.0<1;1,0>:d    4992:w
        add (8|M0)               r71.0<1>:f    acc3.0<1;1,0>:f   acc2.0<1;1,0>:f
        mul (8|M0)               acc3.0<1>:f   r76.0<1;1,0>:f    r93.0<1;1,0>:f   {Compacted,$12.dst}
        add (8|M0)               r46.0<1>:d    r51.0<1;1,0>:d    2944:w               {$14.src}
        add (8|M0)               r13.0<1>:d    r51.0<1;1,0>:d    1920:w               {Compacted}
        send.slm (8|M0)          r102     r48     null:0  0x0            0x02403500           {A@4,$8} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r58      r46     null:0  0x0            0x02403500           {A@2,$9} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r62      r13     null:0  0x0            0x02403500           {A@1,$10} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r72.0<1>:f    r12.0<1;1,0>:f    acc1.0<1;1,0>:f
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r82.0<1;0>:f      r92.0<1>:f
        send.slm (8|M0)          r46      r73     null:0  0x0            0x02403500           {$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               r29.0<1>:f    r75.0<1;1,0>:f    r117.0<1;1,0>:f  {Compacted,$14.dst}
        mul (8|M0)               r10.0<1>:f    r75.0<1;1,0>:f    r121.0<1;1,0>:f  {Compacted,$1.dst}
        mul (8|M0)               acc2.0<1>:f   r75.0<1;1,0>:f    r89.0<1;1,0>:f   {Compacted,$2.dst}
        mul (8|M0)               r23.0<1>:f    r75.0<1;1,0>:f    r97.0<1;1,0>:f   {Compacted,$4.dst}
        mul (8|M0)               acc1.0<1>:f   r75.0<1;1,0>:f    r109.0<1;1,0>:f  {Compacted,$5.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     acc0.0<1;0>:f     r91.0<1>:f
        mul (8|M0)               r15.0<1>:f    r76.0<1;1,0>:f    r105.0<1;1,0>:f  {Compacted,$8.dst}
        mul (8|M0)               r17.0<1>:f    r76.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted,$9.dst}
        mad (8|M0)               r21.0<1>:f    acc3.0<1;0>:f     r80.0<1;0>:f      r90.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r99.0<1;0>:f      r88.0<1>:f
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r99.0<1;0>:f      r108.0<1>:f
        mad (8|M0)               acc3.0<1>:f   r10.0<1;0>:f      r99.0<1;0>:f      r120.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r12.0<1>:f    r23.0<1;0>:f      r99.0<1;0>:f      r96.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r10.0<1>:f    r29.0<1;0>:f      r99.0<1;0>:f      r116.0<1>:f      {Compacted}
        mul (8|M0)               r11.0<1>:f    r76.0<1;1,0>:f    r65.0<1;1,0>:f   {Compacted,$10.dst}
        mul (8|M0)               r25.0<1>:f    r76.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r101.0<1;0>:f     r87.0<1>:f
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r101.0<1;0>:f     r107.0<1>:f
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r101.0<1;0>:f     r119.0<1>:f
        mad (8|M0)               r23.0<1>:f    r12.0<1;0>:f      r101.0<1;0>:f     r95.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r31.0<1>:f    r10.0<1;0>:f      r101.0<1;0>:f     r115.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r13.0<1>:f    r11.0<1;0>:f      r82.0<1;0>:f      r64.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r12.0<1>:f    r17.0<1;0>:f      r82.0<1;0>:f      r60.0<1>:f       {Compacted}
        mad (8|M0)               r11.0<1>:f    r15.0<1;0>:f      r82.0<1;0>:f      r104.0<1>:f      {Compacted}
        mad (8|M0)               r10.0<1>:f    r25.0<1;0>:f      r82.0<1;0>:f      r48.0<1>:f       {Compacted,F@7}
        add (8|M0)               r53.0<1>:f    r53.0<1;1,0>:f    r19.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r16.0<1>:f    acc2.0<1;0>:f     r100.0<1;0>:f     r86.0<1>:f
        mad (8|M0)               r15.0<1>:f    acc1.0<1;0>:f     r100.0<1;0>:f     r106.0<1>:f
        mad (8|M0)               r19.0<1>:f    acc3.0<1;0>:f     r100.0<1;0>:f     r118.0<1>:f
        mad (8|M0)               r17.0<1>:f    r23.0<1;0>:f      r100.0<1;0>:f     r94.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r14.0<1>:f    r31.0<1;0>:f      r100.0<1;0>:f     r114.0<1>:f      {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   r13.0<1;0>:f      acc0.0<1;0>:f     r63.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   r12.0<1;0>:f      acc0.0<1;0>:f     r59.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   r11.0<1;0>:f      acc0.0<1;0>:f     r103.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r23.0<1>:f    r10.0<1;0>:f      acc0.0<1;0>:f     r47.0<1>:f       {Compacted,F@7}
        add (8|M0)               r16.0<1>:f    r53.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r15.0<1>:f    r67.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               r13.0<1>:f    acc3.0<1;0>:f     r80.0<1;0>:f      r62.0<1>:f
        mad (8|M0)               r12.0<1>:f    acc2.0<1;0>:f     r80.0<1;0>:f      r58.0<1>:f
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r80.0<1;0>:f      r102.0<1>:f
        mad (8|M0)               acc3.0<1>:f   r23.0<1;0>:f      r80.0<1;0>:f      r46.0<1>:f       {Compacted,F@6}
        add (8|M0)               r18.0<1>:d    r51.0<1;1,0>:d    8064:w
        add (8|M0)               r24.0<1>:f    r16.0<1;1,0>:f    acc1.0<1;1,0>:f  {F@6}
        add (8|M0)               r31.0<1>:f    r15.0<1;1,0>:f    acc3.0<1;1,0>:f  {F@6}
        add (8|M0)               r11.0<1>:d    r51.0<1;1,0>:d    7040:w
        add (8|M0)               r10.0<1>:d    r51.0<1;1,0>:d    6016:w               {F@3}
        send.slm (8|M0)          r62      r18     null:0  0x0            0x02403500           {A@3,$12} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r58      r11     null:0  0x0            0x02403500           {A@2,$14} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r26      r10     null:0  0x0            0x02403500           {A@1,$1} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r32.0<1>:f    r68.0<1;1,0>:f    r19.0<1;1,0>:f   {Compacted}
        add (8|M0)               r30.0<1>:f    r69.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted}
(W)     mov (8|M0)               r18.0<1>:ud   0x0:ud                              {$12.src}
        add (8|M0)               r18.0<1>:f    r22.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,I@1}
        mul (8|M0)               acc1.0<1>:f   r76.0<1;1,0>:f    r65.0<1;1,0>:f   {Compacted,$12.dst}
        mul (8|M0)               acc3.0<1>:f   r76.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted,$14.dst}
        mul (8|M0)               acc2.0<1>:f   r76.0<1;1,0>:f    r29.0<1;1,0>:f   {Compacted,$1.dst}
        add (8|M0)               r22.0<1>:f    r71.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted}
        add (8|M0)               r23.0<1>:f    r72.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r82.0<1;0>:f      r28.0<1>:f
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r82.0<1;0>:f      r60.0<1>:f
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r82.0<1;0>:f      r64.0<1>:f
(W)     mov (4|M0)               r17.0<1>:ud   r18.4<1;1,0>:ud                  {F@7}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r77.0<1;1,0>:w    0:w
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     acc0.0<1;0>:f     r27.0<1>:f
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     acc0.0<1;0>:f     r59.0<1>:f
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r63.0<1>:f
(W)     add (4|M0)               r11.0<1>:f    r18.0<1;1,0>:f    r17.0<1;1,0>:f   {I@2}
        add (8|M0)               acc1.0<1>:f   r70.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r80.0<1;0>:f      r26.0<1>:f
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r80.0<1;0>:f      r58.0<1>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r80.0<1;0>:f      r62.0<1>:f
(W)     add (1|M0)               r11.4<1>:f    r11.0<0;1,0>:f    r11.2<0;1,0>:f   {F@5}
(W)     add (1|M0)               r11.5<1>:f    r11.1<0;1,0>:f    r11.3<0;1,0>:f
        add (8|M0)               r13.0<1>:f    r32.0<1;1,0>:f    acc2.0<1;1,0>:f
        add (8|M0)               r12.0<1>:f    r30.0<1;1,0>:f    acc3.0<1;1,0>:f
        add (8|M0)               r14.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f
(W)     add (1|M0)               r77.4<1>:f    r11.4<0;1,0>:f    r11.5<0;1,0>:f   {F@4}
(~f0.1) goto (8|M0)                          L11680                  L11680
L11624:
(W)     mul (1|M0)               r11.0<1>:f    r77.4<0;1,0>:f    0.0625:f               {Compacted,F@1}
(W)     shl (1|M0)               r77.4<1>:d    r4.1<0;1,0>:d     5:w               {F@1}
(W)     add (1|M0)               r10.0<1>:d    r77.4<0;1,0>:d    8192:w               {I@1}
(W)     send.slm (1|M0)          null     r10     r11:1   0x0            0x02008504           {A@1,$2} // wr:1+1, rd:0; store.slm.d32x1t.a32
L11680:
        join (8|M0)                          L13176
L11696:
(W)     mov (8|M0)               r17.0<1>:ud   0x0:ud                              {$2.src}
        mov (8|M0)               r17.0<1>:ud   r22.0<1;1,0>:ud
(W)     mov (4|M0)               r10.0<1>:ud   r17.4<1;1,0>:ud                  {I@1}
(W)     add (4|M0)               r10.0<1>:f    r17.0<1;1,0>:f    r10.0<1;1,0>:f   {I@1}
(W)     add (1|M0)               r10.4<1>:f    r10.0<0;1,0>:f    r10.2<0;1,0>:f   {F@1}
(W)     add (1|M0)               r10.5<1>:f    r10.1<0;1,0>:f    r10.3<0;1,0>:f
(W)     add (1|M0)               r77.4<1>:f    r10.4<0;1,0>:f    r10.5<0;1,0>:f   {F@1}
(~f0.1) goto (8|M0)                          L11880                  L11880
L11824:
(W)     mul (1|M0)               r11.0<1>:f    r77.4<0;1,0>:f    0.0625:f               {Compacted,F@1}
(W)     shl (1|M0)               r77.4<1>:d    r4.1<0;1,0>:d     5:w               {F@1}
(W)     add (1|M0)               r10.0<1>:d    r77.4<0;1,0>:d    8196:w               {I@1}
(W)     send.slm (1|M0)          null     r10     r11:1   0x0            0x02008504           {A@1,$4} // wr:1+1, rd:0; store.slm.d32x1t.a32
L11880:
        join (8|M0)                          L13176
L11896:
(W)     mov (8|M0)               r17.0<1>:ud   0x0:ud                              {$4.src}
        mov (8|M0)               r17.0<1>:ud   r23.0<1;1,0>:ud
(W)     mov (4|M0)               r10.0<1>:ud   r17.4<1;1,0>:ud                  {I@1}
(W)     add (4|M0)               r10.0<1>:f    r17.0<1;1,0>:f    r10.0<1;1,0>:f   {I@1}
(W)     add (1|M0)               r10.4<1>:f    r10.0<0;1,0>:f    r10.2<0;1,0>:f   {F@1}
(W)     add (1|M0)               r10.5<1>:f    r10.1<0;1,0>:f    r10.3<0;1,0>:f
(W)     add (1|M0)               r77.4<1>:f    r10.4<0;1,0>:f    r10.5<0;1,0>:f   {F@1}
(~f0.1) goto (8|M0)                          L12080                  L12080
L12024:
(W)     mul (1|M0)               r11.0<1>:f    r77.4<0;1,0>:f    0.0625:f               {Compacted,F@1}
(W)     shl (1|M0)               r77.4<1>:d    r4.1<0;1,0>:d     5:w               {F@1}
(W)     add (1|M0)               r10.0<1>:d    r77.4<0;1,0>:d    8200:w               {I@1}
(W)     send.slm (1|M0)          null     r10     r11:1   0x0            0x02008504           {A@1,$5} // wr:1+1, rd:0; store.slm.d32x1t.a32
L12080:
        join (8|M0)                          L13176
L12096:
(W)     mov (8|M0)               r17.0<1>:ud   0x0:ud                              {$5.src}
        mov (8|M0)               r17.0<1>:ud   r24.0<1;1,0>:ud
(W)     mov (4|M0)               r10.0<1>:ud   r17.4<1;1,0>:ud                  {I@1}
(W)     add (4|M0)               r10.0<1>:f    r17.0<1;1,0>:f    r10.0<1;1,0>:f   {I@1}
(W)     add (1|M0)               r10.4<1>:f    r10.0<0;1,0>:f    r10.2<0;1,0>:f   {F@1}
(W)     add (1|M0)               r10.5<1>:f    r10.1<0;1,0>:f    r10.3<0;1,0>:f
(W)     add (1|M0)               r77.4<1>:f    r10.4<0;1,0>:f    r10.5<0;1,0>:f   {F@1}
(~f0.1) goto (8|M0)                          L12280                  L12280
L12224:
(W)     mul (1|M0)               r11.0<1>:f    r77.4<0;1,0>:f    0.0625:f               {Compacted,F@1}
(W)     shl (1|M0)               r77.4<1>:d    r4.1<0;1,0>:d     5:w               {F@1}
(W)     add (1|M0)               r10.0<1>:d    r77.4<0;1,0>:d    8204:w               {I@1}
(W)     send.slm (1|M0)          null     r10     r11:1   0x0            0x02008504           {A@1,$8} // wr:1+1, rd:0; store.slm.d32x1t.a32
L12280:
        join (8|M0)                          L13176
L12296:
(W)     mov (8|M0)               r17.0<1>:ud   0x0:ud                              {$8.src}
        mov (8|M0)               r17.0<1>:ud   r31.0<1;1,0>:ud
(W)     mov (4|M0)               r10.0<1>:ud   r17.4<1;1,0>:ud                  {I@1}
(W)     add (4|M0)               r10.0<1>:f    r17.0<1;1,0>:f    r10.0<1;1,0>:f   {I@1}
(W)     add (1|M0)               r10.4<1>:f    r10.0<0;1,0>:f    r10.2<0;1,0>:f   {F@1}
(W)     add (1|M0)               r10.5<1>:f    r10.1<0;1,0>:f    r10.3<0;1,0>:f
(W)     add (1|M0)               r77.4<1>:f    r10.4<0;1,0>:f    r10.5<0;1,0>:f   {F@1}
(~f0.1) goto (8|M0)                          L12480                  L12480
L12424:
(W)     mul (1|M0)               r11.0<1>:f    r77.4<0;1,0>:f    0.0625:f               {Compacted,F@1}
(W)     shl (1|M0)               r77.4<1>:d    r4.1<0;1,0>:d     5:w               {F@1}
(W)     add (1|M0)               r10.0<1>:d    r77.4<0;1,0>:d    8208:w               {I@1}
(W)     send.slm (1|M0)          null     r10     r11:1   0x0            0x02008504           {A@1,$9} // wr:1+1, rd:0; store.slm.d32x1t.a32
L12480:
        join (8|M0)                          L13176
L12496:
(W)     mov (8|M0)               r17.0<1>:ud   0x0:ud                              {$9.src}
        mov (8|M0)               r17.0<1>:ud   r13.0<1;1,0>:ud
(W)     mov (4|M0)               r10.0<1>:ud   r17.4<1;1,0>:ud                  {I@1}
(W)     add (4|M0)               r10.0<1>:f    r17.0<1;1,0>:f    r10.0<1;1,0>:f   {I@1}
(W)     add (1|M0)               r10.4<1>:f    r10.0<0;1,0>:f    r10.2<0;1,0>:f   {F@1}
(W)     add (1|M0)               r10.5<1>:f    r10.1<0;1,0>:f    r10.3<0;1,0>:f
(W)     add (1|M0)               r77.4<1>:f    r10.4<0;1,0>:f    r10.5<0;1,0>:f   {F@1}
(~f0.1) goto (8|M0)                          L12680                  L12680
L12624:
(W)     mul (1|M0)               r11.0<1>:f    r77.4<0;1,0>:f    0.0625:f               {Compacted,F@1}
(W)     shl (1|M0)               r77.4<1>:d    r4.1<0;1,0>:d     5:w               {F@1}
(W)     add (1|M0)               r10.0<1>:d    r77.4<0;1,0>:d    8212:w               {I@1}
(W)     send.slm (1|M0)          null     r10     r11:1   0x0            0x02008504           {A@1,$10} // wr:1+1, rd:0; store.slm.d32x1t.a32
L12680:
        join (8|M0)                          L13176
L12696:
(W)     mov (8|M0)               r17.0<1>:ud   0x0:ud                              {$10.src}
        mov (8|M0)               r17.0<1>:ud   r12.0<1;1,0>:ud
(W)     mov (4|M0)               r10.0<1>:ud   r17.4<1;1,0>:ud                  {I@1}
(W)     add (4|M0)               r10.0<1>:f    r17.0<1;1,0>:f    r10.0<1;1,0>:f   {I@1}
(W)     add (1|M0)               r10.4<1>:f    r10.0<0;1,0>:f    r10.2<0;1,0>:f   {F@1}
(W)     add (1|M0)               r10.5<1>:f    r10.1<0;1,0>:f    r10.3<0;1,0>:f
(W)     add (1|M0)               r77.4<1>:f    r10.4<0;1,0>:f    r10.5<0;1,0>:f   {F@1}
(~f0.1) goto (8|M0)                          L12880                  L12880
L12824:
(W)     mul (1|M0)               r11.0<1>:f    r77.4<0;1,0>:f    0.0625:f               {Compacted,F@1}
(W)     shl (1|M0)               r77.4<1>:d    r4.1<0;1,0>:d     5:w               {F@1}
(W)     add (1|M0)               r10.0<1>:d    r77.4<0;1,0>:d    8216:w               {I@1}
(W)     send.slm (1|M0)          null     r10     r11:1   0x0            0x02008504           {A@1,$11} // wr:1+1, rd:0; store.slm.d32x1t.a32
L12880:
        join (8|M0)                          L13176
L12896:
(W)     mov (8|M0)               r17.0<1>:ud   0x0:ud                              {$11.src}
        mov (8|M0)               r17.0<1>:ud   r14.0<1;1,0>:ud
(W)     mov (4|M0)               r10.0<1>:ud   r17.4<1;1,0>:ud                  {I@1}
(W)     add (4|M0)               r10.0<1>:f    r17.0<1;1,0>:f    r10.0<1;1,0>:f   {I@1}
(W)     add (1|M0)               r10.4<1>:f    r10.0<0;1,0>:f    r10.2<0;1,0>:f   {F@1}
(W)     add (1|M0)               r10.5<1>:f    r10.1<0;1,0>:f    r10.3<0;1,0>:f
(W)     add (1|M0)               r77.4<1>:f    r10.4<0;1,0>:f    r10.5<0;1,0>:f   {F@1}
(~f0.1) goto (8|M0)                          L13080                  L13080
L13024:
(W)     mul (1|M0)               r11.0<1>:f    r77.4<0;1,0>:f    0.0625:f               {Compacted,F@1}
(W)     shl (1|M0)               r77.4<1>:d    r4.1<0;1,0>:d     5:w               {F@1}
(W)     add (1|M0)               r10.0<1>:d    r77.4<0;1,0>:d    8220:w               {I@1}
(W)     send.slm (1|M0)          null     r10     r11:1   0x0            0x02008504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32x1t.a32
L13080:
        join (8|M0)                          L13176
L13096:
(W)     mov (4|M0)               r0.0<1>:ud    r0.1<1;1,0>:ud
(W)     add (1|M0)               r77.4<1>:d    r4.1<0;1,0>:d     16:w
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r77.4<0;1,0>:ud   r4.2<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L13176                  L13176
L13144:
(W)     mov (1|M0)               r4.1<1>:d     r77.4<0;1,0>:d
(W)     jmpi                                 L3120
L13176:
        join (8|M0)                          L21336
L13192:
// No key load is open here, as the last round asks for none; the checker cannot tell that from the flag.
        sync.nop                             null                             {Compacted,$3.dst}
        sync.nop                             null                             {Compacted,$13.dst}
        sync.nop                             null                             {Compacted,$6.dst}
        sync.allrd                           ($2,$4,$5,$7,$8,$9,$10,$11)
(W)     send.slm (1|M0)          r10      r50     null:0  0x0            0x0210001F           {$12} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (8|M0)               null<1>:ud    r10.0<1;1,0>:ud                  {$12.dst}
(W)     mov (1|M0)               r10.2<1>:f    0.0:f                               {Compacted,I@1}
(W)     mov (2|M0)               r10.10<1>:ub  r50.11<0;1,0>:ub                 {F@1}
(W)     send.gtwy (1|M0)         null     r10     null:0  0x0            0x02000004           {A@1,$14} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     cmp (8|M0)    (lt)f0.1   null<1>:uw    r6.28<0;1,0>:ub   0x8:uw
(~f0.1) goto (8|M0)                          L14424                  L14424
L13336:
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r4.7<0;1,0>:ud    r78.0<1;1,0>:ud
(f0.1)  goto (8|M0)                          L13392                  L13392
L13368:
        mov (8|M0)               r13.0<1>:f    -inf:f                               {Compacted}
        goto (8|M0)                          L13392                  L13600
L13392:
        join (8|M0)                          L13600
L13408:
        mov (8|M0)               r12.0<1>:d    r78.0<1;1,0>:d
        mov (8|M0)               r13.0<1>:f    -inf:f                               {Compacted}
L13432:
        shl (8|M0)               r11.0<1>:d    r12.0<1;1,0>:d    5:w               {Compacted,I@1}
(W)     shl (1|M0)               r4.1<1>:d     r4.6<0;1,0>:d     2:w
        or (8|M0)                acc0.0<1>:d   r11.0<1;1,0>:d    r4.1<0;1,0>:d    {I@1}
        add (8|M0)               r11.0<1>:d    acc0.0<1;1,0>:d   8192:w
        sync.nop                             null                             {Compacted,$14.src}
        send.slm (8|M0)          r10      r11     null:0  0x0            0x02100500           {A@1,$1} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$1.dst}
        sel (8|M0)    (ge)f0.0   r13.0<1>:f    r13.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,F@1}
        add (8|M0)               r10.0<1>:d    r12.0<1;1,0>:d    8:w               {Compacted,F@1}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r10.0<1;1,0>:ud   r4.2<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L13600                  L13600
L13568:
        mov (8|M0)               r12.0<1>:d    r10.0<1;1,0>:d
(W)     jmpi                                 L13432
L13600:
        join (8|M0)                          L14424
L13616:
(W)     shl (1|M0)               r4.4<2>:b     r50.8<0;1,0>:b    2:w
(W)     mov (8|M0)               r11.0<1>:f    -inf:f                               {Compacted}
        mov (8|M0)               r11.0<1>:f    r13.0<1;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r4.3<1>:d     r4.4<0;1,0>:ub                   {I@1}
        sync.nop                             null                             {Compacted,$14.src}
(W)     mov (4|M0)               r10.0<1>:ud   r11.4<1;1,0>:ud                  {F@1}
(W)     or (1|M0)                r16.0<1>:d    r4.3<0;1,0>:d     10240:w               {I@2}
(W)     sel (4|M0)    (ge)f0.0   r11.0<1>:f    r11.0<1;1,0>:f    r10.0<1;1,0>:f   {I@2}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.slm (1|M0)          r48      r16     null:0  0x0            0x02108500           {$12} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (2|M0)               r10.0<1>:ud   r11.2<1;1,0>:ud                  {F@1}
(W)     sel (2|M0)    (ge)f0.0   r10.0<1>:f    r11.0<1;1,0>:f    r10.0<1;1,0>:f   {I@1}
(W)     sel (1|M0)    (ge)f0.0   r4.1<1>:f     r10.0<0;1,0>:f    r10.1<0;1,0>:f   {F@1}
        sync.nop                             null                             {Compacted,$12.dst}
(W)     sel (1|M0)    (ge)f0.0   r14.0<1>:f    r48.0<0;1,0>:f    r4.1<0;1,0>:f    {F@1}
(f0.1)  goto (8|M0)                          L13856                  L13856
L13832:
        mov (8|M0)               r13.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L13856                  L14104
L13856:
        join (8|M0)                          L14104
L13872:
        mov (8|M0)               r12.0<1>:d    r78.0<1;1,0>:d
        mov (8|M0)               r13.0<1>:f    0.0:f                               {Compacted}
L13896:
        shl (8|M0)               r10.0<1>:d    r12.0<1;1,0>:d    5:w               {Compacted,I@1}
(W)     shl (1|M0)               r4.1<1>:d     r4.6<0;1,0>:d     2:w               {F@3}
        or (8|M0)                acc0.0<1>:d   r10.0<1;1,0>:d    r4.1<0;1,0>:d    {I@1}
        add (8|M0)               r10.0<1>:d    acc0.0<1;1,0>:d   8192:w
        send.slm (8|M0)          r11      r10     null:0  0x0            0x02100500           {A@1,$1} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc0.0<1>:f   r11.0<1;1,0>:f    -r14.0<0;1,0>:f  {Compacted,$1.dst}
        mul (8|M0)               r11.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f
        math.exp (8|M0)          r11.0<1>:f    r11.0<1;1,0>:f                   {@1,$12}
        send.slm (8|M0)          null     r10     r11:1   0x0            0x02000504           {$12} // wr:1+1, rd:0; store.slm.d32.a32
        add (8|M0)               r10.0<1>:d    r12.0<1;1,0>:d    8:w               {Compacted,$12.src}
        add (8|M0)               r13.0<1>:f    r13.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r10.0<1;1,0>:ud   r4.2<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L14104                  L14104
L14072:
        mov (8|M0)               r12.0<1>:d    r10.0<1;1,0>:d
(W)     jmpi                                 L13896
L14104:
        join (8|M0)                          L14424
L14120:
(W)     mov (8|M0)               r17.0<1>:ud   0x0:ud                              {F@1}
        mov (8|M0)               r17.0<1>:ud   r13.0<1;1,0>:ud
        cmp (8|M0)    (eq)f1.0   null<1>:w     r77.0<1;1,0>:w    0:w
(W)     mov (4|M0)               r10.0<1>:ud   r17.4<1;1,0>:ud                  {I@2}
(W)     add (4|M0)               r10.0<1>:f    r17.0<1;1,0>:f    r10.0<1;1,0>:f   {I@1}
(W)     add (1|M0)               r10.4<1>:f    r10.0<0;1,0>:f    r10.2<0;1,0>:f   {F@1}
(W)     add (1|M0)               r10.5<1>:f    r10.1<0;1,0>:f    r10.3<0;1,0>:f
(W)     add (1|M0)               r4.7<1>:f     r10.4<0;1,0>:f    r10.5<0;1,0>:f   {F@1}
(~f1.0) goto (8|M0)                          L14424                  L14424
L14264:
(W)     add (1|M0)               r4.1<1>:f     r48.0<0;1,0>:f    -r14.0<0;1,0>:f  {Compacted}
(W)     or (1|M0)                r10.0<1>:d    r4.3<0;1,0>:d     10304:w
(W)     mul (1|M0)               r4.1<1>:f     r4.1<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     or (1|M0)                r11.0<1>:d    r4.3<0;1,0>:d     10272:w
        sync.nop                             null                             {Compacted,F@1}
(W)     math.exp (1|M0)          r49.0<1>:f    r4.1<0;1,0>:f                    {$1}
(W)     send.slm (1|M0)          null     r10     r49:1   0x0            0x02008504           {A@2,$1} // wr:1+1, rd:0; store.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$1.src}
(W)     send.slm (1|M0)          r10      r11     null:0  0x0            0x02108500           {A@1,$2} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mad (1|M0)               r10.0<1>:f    r4.7<0;0>:f       r49.0<0;0>:f      r10.0<0>:f       {Compacted,$2.dst}
(W)     send.slm (1|M0)          null     r11     r10:1   0x0            0x02008504           {A@1,$12} // wr:1+1, rd:0; store.slm.d32x1t.a32
(W)     send.slm (1|M0)          null     r16     r14:1   0x0            0x02008504           {$4} // wr:1+1, rd:0; store.slm.d32x1t.a32
L14424:
        join (8|M0)                          L21336
L14440:
        sync.allrd                           ($12,$14)
(W)     send.slm (1|M0)          r10      r50     null:0  0x0            0x0210001F           {$5} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (8|M0)               null<1>:ud    r10.0<1;1,0>:ud                  {$5.dst}
(W)     mov (1|M0)               r10.2<1>:ud   0x0:ud
(W)     mov (2|M0)               r10.10<1>:ub  r50.11<0;1,0>:ub
(W)     send.gtwy (1|M0)         null     r10     null:0  0x0            0x02000004           {A@1,$8} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     mov (1|M0)               r10.0<1>:ud   0x2840:uw                              {$8.src}
// The first iteration's scales and rows 0..3 of the loop for the prefix below, asked for before the head weights are
// scaled, where a full block of eight follows. Every later iteration finds them loaded: the one before asks for them.
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r6.0<0;1,0>:ud    0x8:uw                           {A@1}
(W&f1.0) jmpi                                 L14441
(W)     mov (1|M0)               a0.0<1>:ud      r7.1<0;1,0>:d                                    {A@1}
(W)     shr (1|M0)               r93.0<1>:d      r66.0<0;1,0>:ud    3:w                           {A@1}
        add (8|M0)               r94.0<1>:d      r66.0<1;1,0>:d    r6.2<0;1,0>:d                  {A@1}
(W)     add3 (1|M0)              r93.0<1>:d      r93.0<0;0>:d      r6.2<0;0>:d       128:w        {A@1}
(W)     mov (1|M0)               r101.0<1>:d     268445792:d                                      {A@1}
(W)     send.slm (1|M0)          r88             r101    null:0  0x0            0x0210C500    {A@1,$11}
        sync.nop                             null                             {$11.dst}
        add (8|M0)               r95.0<1>:d      r88.0<1;1,0>:d    r93.0<0;1,0>:d    {A@1}
        add (8|M0)               r96.0<1>:d      r94.0<1;1,0>:d    r88.0<0;1,0>:d
        add (8|M0)               r97.0<1>:d      r94.0<1;1,0>:d    r88.1<0;1,0>:d
        add (8|M0)               r98.0<1>:d      r94.0<1;1,0>:d    r88.2<0;1,0>:d
        add (8|M0)               r99.0<1>:d      r94.0<1;1,0>:d    r88.3<0;1,0>:d
        send.ugm (8|M0)          r100            r95     null:0  a0.0        0x22100900    {ExBSO,A@1,$3}
        send.ugm (8|M0)          r105            r96     null:0  a0.0        0x22100900    {ExBSO,A@1,$4}
        send.ugm (8|M0)          r106            r97     null:0  a0.0        0x22100900    {ExBSO,A@1,$5}
        send.ugm (8|M0)          r107            r98     null:0  a0.0        0x22100900    {ExBSO,A@1,$6}
        send.ugm (8|M0)          r108            r99     null:0  a0.0        0x22100900    {ExBSO,A@1,$7}
L14441:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r6.0<0;1,0>:ud    0x4:uw                           {A@1}
(W)     send.slm (1|M0)          r17      r10     null:0  0x0            0x0210C500           {A@2,$9} // wr:1+0, rd:1; load.slm.d32x8t.a32
        mul (8|M0)               r44.0<1>:f    r44.0<1;1,0>:f    r17.0<0;1,0>:f   {Compacted,$9.dst}
        mul (8|M0)               r45.0<1>:f    r45.0<1;1,0>:f    r17.0<0;1,0>:f   {Compacted}
        mul (8|M0)               r42.0<1>:f    r42.0<1;1,0>:f    r17.1<0;1,0>:f   {Compacted}
        mul (8|M0)               r43.0<1>:f    r43.0<1;1,0>:f    r17.1<0;1,0>:f   {Compacted}
        mul (8|M0)               r40.0<1>:f    r40.0<1;1,0>:f    r17.2<0;1,0>:f   {Compacted,$4.src}
        mul (8|M0)               r41.0<1>:f    r41.0<1;1,0>:f    r17.2<0;1,0>:f   {Compacted}
        mul (8|M0)               r38.0<1>:f    r38.0<1;1,0>:f    r17.3<0;1,0>:f   {Compacted}
        mul (8|M0)               r39.0<1>:f    r39.0<1;1,0>:f    r17.3<0;1,0>:f   {Compacted}
        mul (8|M0)               r36.0<1>:f    r36.0<1;1,0>:f    r17.4<0;1,0>:f   {Compacted}
        mul (8|M0)               r37.0<1>:f    r37.0<1;1,0>:f    r17.4<0;1,0>:f   {Compacted}
        mul (8|M0)               r34.0<1>:f    r34.0<1;1,0>:f    r17.5<0;1,0>:f   {Compacted}
        mul (8|M0)               r35.0<1>:f    r35.0<1;1,0>:f    r17.5<0;1,0>:f   {Compacted}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     r17.6<0;1,0>:f   {Compacted}
        mul (8|M0)               r9.0<1>:f     r9.0<1;1,0>:f     r17.6<0;1,0>:f   {Compacted}
        mul (8|M0)               r2.0<1>:f     r2.0<1;1,0>:f     r17.7<0;1,0>:f   {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     r17.7<0;1,0>:f   {Compacted}
(f1.0)  goto (8|M0)                          L17232                  L17232
L14744:
(W)     mov (1|M0)               r4.3<1>:d     0:w
(W)     mov (1|M0)               a0.0<1>:ud      r7.1<0;1,0>:d    {A@1}
(W)     shr (1|M0)               r93.0<1>:d      r66.0<0;1,0>:ud    3:w
        add (8|M0)               r94.0<1>:d      r66.0<1;1,0>:d    r6.2<0;1,0>:d
(W)     add3 (1|M0)              r93.0<1>:d      r93.0<0;0>:d      r6.2<0;0>:d       128:w    {I@2}
L14760:
// Eight rows per iteration. SIMD8 lane L reads code byte 8*subgroup+L
// from every row. The scale gather reads one byte per row. SLM supplies
// eight contiguous head weights per row in r26..29 and r124..127.
// Decode rows 4..7 into r113..120 only after rows 0..3 have accumulated.
(W)     add (1|M0)               r4.7<1>:d       r4.3<0;1,0>:d    8:w {I@1}
(W)     cmp (8|M0)               (gt)f1.0   null<1>:ud r4.7<0;1,0>:ud    r6.0<0;1,0>:ud    {I@1}
(W&f1.0) jmpi Lsingle1253
(W)     shl (1|M0)               r91.0<1>:d      r4.3<0;1,0>:d    2:w    {I@1}
(W)     shl (1|M0)               r92.0<1>:d      r4.3<0;1,0>:d    5:w
(W)     add (1|M0)               r91.0<1>:d      r91.0<0;1,0>:d    268445792:d    {I@2}
(W)     add (1|M0)               r92.0<1>:d      r92.0<0;1,0>:d    8192:w    {I@2}
(W)     send.slm (1|M0)          r90             r91     null:0  0x0            0x0210C500    {A@2,$1}
(W)     add (1|M0)               r56.0<1>:d    r92.0<0;1,0>:d    128:w {I@1}
(W)     send.slm (1|M0)          r26             r92     null:0  0x0            0x0240E500    {A@1,$2}
(W)     send.slm (1|M0)          r124            r56     null:0  0x0            0x0240E500    {A@1,$10}
// The next iteration's row offsets, for its loads below. r101.1 is the rows left behind a next full block of eight:
// negative without one, and then the list is read where it is, as the entries behind the last block lie outside SLM.
(W)     add (1|M0)               r101.1<1>:d     r4.3<0;1,0>:d     16:w                               {A@1}
(W)     add (1|M0)               r101.1<1>:d     r6.0<0;1,0>:d     -r101.1<0;1,0>:d                   {A@1}
(W)     cmp (8|M0)    (ge)f0.1   null<1>:d     r101.1<0;1,0>:d   0:w                              {A@1}
(W)     add (1|M0)               r101.0<1>:d     r91.0<0;1,0>:d    32:w                               {A@1}
(W&~f0.1) mov (1|M0)             r101.0<1>:d     r91.0<0;1,0>:d
(W)     send.slm (1|M0)          r88             r101    null:0  0x0            0x0210C500    {A@1,$11}
        sync.nop                             null                             {$1.dst}
        add (8|M0)               r46.0<1>:d      r94.0<1;1,0>:d    r90.4<0;1,0>:d    {A@1}
        add (8|M0)               r47.0<1>:d      r94.0<1;1,0>:d    r90.5<0;1,0>:d    {I@1}
        send.ugm (8|M0)          r85            r46     null:0  a0.0        0x22100900    {ExBSO,A@1,$12}
        add (8|M0)               r48.0<1>:d      r94.0<1;1,0>:d    r90.6<0;1,0>:d    {I@1}
        send.ugm (8|M0)          r86            r47     null:0  a0.0        0x22100900    {ExBSO,A@1,$13}
        add (8|M0)               r49.0<1>:d      r94.0<1;1,0>:d    r90.7<0;1,0>:d    {I@1}
        send.ugm (8|M0)          r87            r48     null:0  a0.0        0x22100900    {ExBSO,A@1,$14}
        send.ugm (8|M0)          r89            r49     null:0  a0.0        0x22100900    {ExBSO,A@1,$15}
        mov (8|M0)               r109.0<1>:d     r100.0<4;1,0>:ub    {$3.dst}
        mov (8|M0)               r110.0<1>:f     r100.0<4;1,0>:ub
        shl (8|M0)               r111.0<1>:d     r109.0<1;1,0>:d    20:w    {I@1}
        cmp (8|M0)               (gt)f0.1   null<1>:d r109.0<1;1,0>:d    7:w    {I@1}
        add (8|M0)               r111.0<1>:d     r111.0<1;1,0>:d    1006632960:d    {I@2}
        mul (8|M0)               r110.0<1>:f     r110.0<1;1,0>:f    1.953125e-03:f    {F@1}
        cmp (8|M0)               (eq)f1.1   null<1>:d r109.0<1;1,0>:d    127:w
(f0.1)  sel (8|M0)               r32.0<1>:f      r111.0<1;1,0>:f    r110.0<1;1,0>:f    {A@1}
(f1.1)  mov (8|M0)               r32.0<1>:ud     0x7FFFFFFF:ud    {F@1}
        mov (8|M0)               r105.0<1>:d     r105.0<4;1,0>:ub    {$4.dst}
        mov (8|M0)               r106.0<1>:d     r106.0<4;1,0>:ub    {$5.dst}
        shl (8|M0)               r113.0<1>:d     r105.0<1;1,0>:d    22:w    {I@2}
        shl (8|M0)               r115.0<1>:d     r106.0<1;1,0>:d    22:w    {I@2}
        shl (8|M0)               r121.0<1>:d     r105.0<1;1,0>:d    28:w
        shl (8|M0)               r109.0<1>:d     r106.0<1;1,0>:d    28:w
        shr (8|M0)               r122.0<1>:d     r105.0<1;1,0>:ud    4:w
        shr (8|M0)               r110.0<1>:d     r106.0<1;1,0>:ud    4:w    {F@1}
        bfn.0xE0 (8|M0)          r113.0<1>:ud    r113.0<1;0>:ud     r121.0<1;0>:ud     r4.0<0>:ud    {I@4}
        bfn.0xE0 (8|M0)          r115.0<1>:ud    r115.0<1;0>:ud     r109.0<1;0>:ud     r4.0<0>:ud    {I@4}
        shl (8|M0)               r114.0<1>:d     r122.0<1;1,0>:d    22:w    {I@4}
        shl (8|M0)               r116.0<1>:d     r110.0<1;1,0>:d    22:w    {I@4}
        shl (8|M0)               r123.0<1>:d     r122.0<1;1,0>:d    28:w
        shl (8|M0)               r111.0<1>:d     r110.0<1;1,0>:d    28:w
        mul (8|M0)               r113.0<1>:f     r113.0<1;1,0>:f    8.507059e+37:f    {I@6}
        mul (8|M0)               r115.0<1>:f     r115.0<1;1,0>:f    8.507059e+37:f    {I@5}
        bfn.0xE0 (8|M0)          r114.0<1>:ud    r114.0<1;0>:ud     r123.0<1;0>:ud     r4.0<0>:ud    {I@2}
        bfn.0xE0 (8|M0)          r116.0<1>:ud    r116.0<1;0>:ud     r111.0<1;0>:ud     r4.0<0>:ud    {I@2}
        mul (8|M0)               r114.0<1>:f     r114.0<1;1,0>:f    8.507059e+37:f    {I@2}
        mul (8|M0)               r116.0<1>:f     r116.0<1;1,0>:f    8.507059e+37:f    {I@1}
        mul (8|M0)               r113.0<1>:f     r113.0<1;1,0>:f    r32.0<0;1,0>:f     {F@4}
        mul (8|M0)               r115.0<1>:f     r115.0<1;1,0>:f    r32.1<0;1,0>:f     {F@4}
        mul (8|M0)               r114.0<1>:f     r114.0<1;1,0>:f    r32.0<0;1,0>:f     {F@4}
        mul (8|M0)               r116.0<1>:f     r116.0<1;1,0>:f    r32.1<0;1,0>:f     {F@4}
        mov (8|M0)               r107.0<1>:d     r107.0<4;1,0>:ub    {$6.dst}
        mov (8|M0)               r108.0<1>:d     r108.0<4;1,0>:ub    {$7.dst}
        shl (8|M0)               r117.0<1>:d     r107.0<1;1,0>:d    22:w    {I@2}
        shl (8|M0)               r119.0<1>:d     r108.0<1;1,0>:d    22:w    {I@2}
        shl (8|M0)               r121.0<1>:d     r107.0<1;1,0>:d    28:w
        shl (8|M0)               r109.0<1>:d     r108.0<1;1,0>:d    28:w
        shr (8|M0)               r122.0<1>:d     r107.0<1;1,0>:ud    4:w
        shr (8|M0)               r110.0<1>:d     r108.0<1;1,0>:ud    4:w
        bfn.0xE0 (8|M0)          r117.0<1>:ud    r117.0<1;0>:ud     r121.0<1;0>:ud     r4.0<0>:ud    {I@4}
        bfn.0xE0 (8|M0)          r119.0<1>:ud    r119.0<1;0>:ud     r109.0<1;0>:ud     r4.0<0>:ud    {I@4}
        shl (8|M0)               r118.0<1>:d     r122.0<1;1,0>:d    22:w    {I@4}
        shl (8|M0)               r120.0<1>:d     r110.0<1;1,0>:d    22:w    {I@4}
        shl (8|M0)               r123.0<1>:d     r122.0<1;1,0>:d    28:w
        shl (8|M0)               r111.0<1>:d     r110.0<1;1,0>:d    28:w
        mul (8|M0)               r117.0<1>:f     r117.0<1;1,0>:f    8.507059e+37:f    {I@6}
        mul (8|M0)               r119.0<1>:f     r119.0<1;1,0>:f    8.507059e+37:f    {I@5}
        bfn.0xE0 (8|M0)          r118.0<1>:ud    r118.0<1;0>:ud     r123.0<1;0>:ud     r4.0<0>:ud    {I@2}
        bfn.0xE0 (8|M0)          r120.0<1>:ud    r120.0<1;0>:ud     r111.0<1;0>:ud     r4.0<0>:ud    {I@2}
        mul (8|M0)               r118.0<1>:f     r118.0<1;1,0>:f    8.507059e+37:f    {I@2}
        mul (8|M0)               r120.0<1>:f     r120.0<1;1,0>:f    8.507059e+37:f    {I@1}
        mul (8|M0)               r117.0<1>:f     r117.0<1;1,0>:f    r32.2<0;1,0>:f     {F@4}
        mul (8|M0)               r119.0<1>:f     r119.0<1;1,0>:f    r32.3<0;1,0>:f     {F@4}
        mul (8|M0)               r118.0<1>:f     r118.0<1;1,0>:f    r32.2<0;1,0>:f     {F@4}
        mul (8|M0)               r120.0<1>:f     r120.0<1;1,0>:f    r32.3<0;1,0>:f     {F@4}
// The scales and rows 0..3 are decoded, so their registers take the next iteration's, which are then under way while
// this one adds its eight rows. Sent only where the loop comes round to another full block: nothing is in flight behind it.
(W)     cmp (8|M0)    (ge)f0.1   null<1>:d     r101.1<0;1,0>:d   0:w                              {A@1}
        sync.nop                             null                             {$11.dst}
        add (8|M0)               r95.0<1>:d      r88.0<1;1,0>:d    r93.0<0;1,0>:d    {A@1}
        add (8|M0)               r96.0<1>:d      r94.0<1;1,0>:d    r88.0<0;1,0>:d
        add (8|M0)               r97.0<1>:d      r94.0<1;1,0>:d    r88.1<0;1,0>:d
        add (8|M0)               r98.0<1>:d      r94.0<1;1,0>:d    r88.2<0;1,0>:d
        add (8|M0)               r99.0<1>:d      r94.0<1;1,0>:d    r88.3<0;1,0>:d
(f0.1)  send.ugm (8|M0)          r100            r95     null:0  a0.0        0x22100900    {ExBSO,A@1,$3}
(f0.1)  send.ugm (8|M0)          r105            r96     null:0  a0.0        0x22100900    {ExBSO,A@1,$4}
(f0.1)  send.ugm (8|M0)          r106            r97     null:0  a0.0        0x22100900    {ExBSO,A@1,$5}
(f0.1)  send.ugm (8|M0)          r107            r98     null:0  a0.0        0x22100900    {ExBSO,A@1,$6}
(f0.1)  send.ugm (8|M0)          r108            r99     null:0  a0.0        0x22100900    {ExBSO,A@1,$7}
        sync.nop                             null                             {F@1}
        sync.nop                             null                             {$2.dst}
        mad (8|M0)               r44.0<1>:f      r44.0<1;0>:f    r113.0<1;0>:f    r26.0<0>:f    {Compacted}
        mad (8|M0)               r42.0<1>:f      r42.0<1;0>:f    r113.0<1;0>:f    r26.1<0>:f    {Compacted}
        mad (8|M0)               r40.0<1>:f      r40.0<1;0>:f    r113.0<1;0>:f    r26.2<0>:f    {Compacted}
        mad (8|M0)               r38.0<1>:f      r38.0<1;0>:f    r113.0<1;0>:f    r26.3<0>:f    {Compacted}
        mad (8|M0)               r36.0<1>:f      r36.0<1;0>:f    r113.0<1;0>:f    r26.4<0>:f    {Compacted}
        mad (8|M0)               r34.0<1>:f      r34.0<1;0>:f    r113.0<1;0>:f    r26.5<0>:f    {Compacted}
        mad (8|M0)               r8.0<1>:f       r8.0<1;0>:f    r113.0<1;0>:f    r26.6<0>:f    {Compacted}
        mad (8|M0)               r2.0<1>:f       r2.0<1;0>:f    r113.0<1;0>:f    r26.7<0>:f    {Compacted}
        mad (8|M0)               r45.0<1>:f      r45.0<1;0>:f    r114.0<1;0>:f    r26.0<0>:f    {Compacted}
        mad (8|M0)               r43.0<1>:f      r43.0<1;0>:f    r114.0<1;0>:f    r26.1<0>:f    {Compacted}
        mad (8|M0)               r41.0<1>:f      r41.0<1;0>:f    r114.0<1;0>:f    r26.2<0>:f    {Compacted}
        mad (8|M0)               r39.0<1>:f      r39.0<1;0>:f    r114.0<1;0>:f    r26.3<0>:f    {Compacted}
        mad (8|M0)               r37.0<1>:f      r37.0<1;0>:f    r114.0<1;0>:f    r26.4<0>:f    {Compacted}
        mad (8|M0)               r35.0<1>:f      r35.0<1;0>:f    r114.0<1;0>:f    r26.5<0>:f    {Compacted}
        mad (8|M0)               r9.0<1>:f       r9.0<1;0>:f    r114.0<1;0>:f    r26.6<0>:f    {Compacted}
        mad (8|M0)               r3.0<1>:f       r3.0<1;0>:f    r114.0<1;0>:f    r26.7<0>:f    {Compacted}
        mad (8|M0)               r44.0<1>:f      r44.0<1;0>:f    r115.0<1;0>:f    r27.0<0>:f    {Compacted}
        mad (8|M0)               r42.0<1>:f      r42.0<1;0>:f    r115.0<1;0>:f    r27.1<0>:f    {Compacted}
        mad (8|M0)               r40.0<1>:f      r40.0<1;0>:f    r115.0<1;0>:f    r27.2<0>:f    {Compacted}
        mad (8|M0)               r38.0<1>:f      r38.0<1;0>:f    r115.0<1;0>:f    r27.3<0>:f    {Compacted}
        mad (8|M0)               r36.0<1>:f      r36.0<1;0>:f    r115.0<1;0>:f    r27.4<0>:f    {Compacted}
        mad (8|M0)               r34.0<1>:f      r34.0<1;0>:f    r115.0<1;0>:f    r27.5<0>:f    {Compacted}
        mad (8|M0)               r8.0<1>:f       r8.0<1;0>:f    r115.0<1;0>:f    r27.6<0>:f    {Compacted}
        mad (8|M0)               r2.0<1>:f       r2.0<1;0>:f    r115.0<1;0>:f    r27.7<0>:f    {Compacted}
        mad (8|M0)               r45.0<1>:f      r45.0<1;0>:f    r116.0<1;0>:f    r27.0<0>:f    {Compacted}
        mad (8|M0)               r43.0<1>:f      r43.0<1;0>:f    r116.0<1;0>:f    r27.1<0>:f    {Compacted}
        mad (8|M0)               r41.0<1>:f      r41.0<1;0>:f    r116.0<1;0>:f    r27.2<0>:f    {Compacted}
        mad (8|M0)               r39.0<1>:f      r39.0<1;0>:f    r116.0<1;0>:f    r27.3<0>:f    {Compacted}
        mad (8|M0)               r37.0<1>:f      r37.0<1;0>:f    r116.0<1;0>:f    r27.4<0>:f    {Compacted}
        mad (8|M0)               r35.0<1>:f      r35.0<1;0>:f    r116.0<1;0>:f    r27.5<0>:f    {Compacted}
        mad (8|M0)               r9.0<1>:f       r9.0<1;0>:f    r116.0<1;0>:f    r27.6<0>:f    {Compacted}
        mad (8|M0)               r3.0<1>:f       r3.0<1;0>:f    r116.0<1;0>:f    r27.7<0>:f    {Compacted}
        mad (8|M0)               r44.0<1>:f      r44.0<1;0>:f    r117.0<1;0>:f    r28.0<0>:f    {Compacted}
        mad (8|M0)               r42.0<1>:f      r42.0<1;0>:f    r117.0<1;0>:f    r28.1<0>:f    {Compacted}
        mad (8|M0)               r40.0<1>:f      r40.0<1;0>:f    r117.0<1;0>:f    r28.2<0>:f    {Compacted}
        mad (8|M0)               r38.0<1>:f      r38.0<1;0>:f    r117.0<1;0>:f    r28.3<0>:f    {Compacted}
        mad (8|M0)               r36.0<1>:f      r36.0<1;0>:f    r117.0<1;0>:f    r28.4<0>:f    {Compacted}
        mad (8|M0)               r34.0<1>:f      r34.0<1;0>:f    r117.0<1;0>:f    r28.5<0>:f    {Compacted}
        mad (8|M0)               r8.0<1>:f       r8.0<1;0>:f    r117.0<1;0>:f    r28.6<0>:f    {Compacted}
        mad (8|M0)               r2.0<1>:f       r2.0<1;0>:f    r117.0<1;0>:f    r28.7<0>:f    {Compacted}
        mad (8|M0)               r45.0<1>:f      r45.0<1;0>:f    r118.0<1;0>:f    r28.0<0>:f    {Compacted}
        mad (8|M0)               r43.0<1>:f      r43.0<1;0>:f    r118.0<1;0>:f    r28.1<0>:f    {Compacted}
        mad (8|M0)               r41.0<1>:f      r41.0<1;0>:f    r118.0<1;0>:f    r28.2<0>:f    {Compacted}
        mad (8|M0)               r39.0<1>:f      r39.0<1;0>:f    r118.0<1;0>:f    r28.3<0>:f    {Compacted}
        mad (8|M0)               r37.0<1>:f      r37.0<1;0>:f    r118.0<1;0>:f    r28.4<0>:f    {Compacted}
        mad (8|M0)               r35.0<1>:f      r35.0<1;0>:f    r118.0<1;0>:f    r28.5<0>:f    {Compacted}
        mad (8|M0)               r9.0<1>:f       r9.0<1;0>:f    r118.0<1;0>:f    r28.6<0>:f    {Compacted}
        mad (8|M0)               r3.0<1>:f       r3.0<1;0>:f    r118.0<1;0>:f    r28.7<0>:f    {Compacted}
        mad (8|M0)               r44.0<1>:f      r44.0<1;0>:f    r119.0<1;0>:f    r29.0<0>:f    {F@1}
        mad (8|M0)               r42.0<1>:f      r42.0<1;0>:f    r119.0<1;0>:f    r29.1<0>:f    {Compacted}
        mad (8|M0)               r40.0<1>:f      r40.0<1;0>:f    r119.0<1;0>:f    r29.2<0>:f    {Compacted}
        mad (8|M0)               r38.0<1>:f      r38.0<1;0>:f    r119.0<1;0>:f    r29.3<0>:f    {Compacted}
        mad (8|M0)               r36.0<1>:f      r36.0<1;0>:f    r119.0<1;0>:f    r29.4<0>:f    {Compacted}
        mad (8|M0)               r34.0<1>:f      r34.0<1;0>:f    r119.0<1;0>:f    r29.5<0>:f    {Compacted}
        mad (8|M0)               r8.0<1>:f       r8.0<1;0>:f    r119.0<1;0>:f    r29.6<0>:f    {Compacted}
        mad (8|M0)               r2.0<1>:f       r2.0<1;0>:f    r119.0<1;0>:f    r29.7<0>:f    {Compacted}
        mad (8|M0)               r45.0<1>:f      r45.0<1;0>:f    r120.0<1;0>:f    r29.0<0>:f    {F@1}
        mad (8|M0)               r43.0<1>:f      r43.0<1;0>:f    r120.0<1;0>:f    r29.1<0>:f    {Compacted}
        mad (8|M0)               r41.0<1>:f      r41.0<1;0>:f    r120.0<1;0>:f    r29.2<0>:f    {Compacted}
        mad (8|M0)               r39.0<1>:f      r39.0<1;0>:f    r120.0<1;0>:f    r29.3<0>:f    {Compacted}
        mad (8|M0)               r37.0<1>:f      r37.0<1;0>:f    r120.0<1;0>:f    r29.4<0>:f    {Compacted}
        mad (8|M0)               r35.0<1>:f      r35.0<1;0>:f    r120.0<1;0>:f    r29.5<0>:f    {Compacted}
        mad (8|M0)               r9.0<1>:f       r9.0<1;0>:f    r120.0<1;0>:f    r29.6<0>:f    {Compacted}
        mad (8|M0)               r3.0<1>:f       r3.0<1;0>:f    r120.0<1;0>:f    r29.7<0>:f    {Compacted}
        mov (8|M0)               r85.0<1>:d     r85.0<4;1,0>:ub    {$12.dst}
        mov (8|M0)               r86.0<1>:d     r86.0<4;1,0>:ub    {$13.dst}
        shl (8|M0)               r113.0<1>:d     r85.0<1;1,0>:d    22:w    {I@2}
        shl (8|M0)               r115.0<1>:d     r86.0<1;1,0>:d    22:w    {I@2}
        shl (8|M0)               r121.0<1>:d     r85.0<1;1,0>:d    28:w
        shl (8|M0)               r109.0<1>:d     r86.0<1;1,0>:d    28:w
        shr (8|M0)               r122.0<1>:d     r85.0<1;1,0>:ud    4:w
        shr (8|M0)               r110.0<1>:d     r86.0<1;1,0>:ud    4:w
        bfn.0xE0 (8|M0)          r113.0<1>:ud    r113.0<1;0>:ud     r121.0<1;0>:ud     r4.0<0>:ud    {I@4}
        bfn.0xE0 (8|M0)          r115.0<1>:ud    r115.0<1;0>:ud     r109.0<1;0>:ud     r4.0<0>:ud    {I@4}
        shl (8|M0)               r114.0<1>:d     r122.0<1;1,0>:d    22:w    {I@4}
        shl (8|M0)               r116.0<1>:d     r110.0<1;1,0>:d    22:w    {I@4}
        shl (8|M0)               r123.0<1>:d     r122.0<1;1,0>:d    28:w
        shl (8|M0)               r111.0<1>:d     r110.0<1;1,0>:d    28:w
        mul (8|M0)               r113.0<1>:f     r113.0<1;1,0>:f    8.507059e+37:f    {I@6}
        mul (8|M0)               r115.0<1>:f     r115.0<1;1,0>:f    8.507059e+37:f    {I@5}
        bfn.0xE0 (8|M0)          r114.0<1>:ud    r114.0<1;0>:ud     r123.0<1;0>:ud     r4.0<0>:ud    {I@2}
        bfn.0xE0 (8|M0)          r116.0<1>:ud    r116.0<1;0>:ud     r111.0<1;0>:ud     r4.0<0>:ud    {I@2}
        mul (8|M0)               r114.0<1>:f     r114.0<1;1,0>:f    8.507059e+37:f    {I@2}
        mul (8|M0)               r116.0<1>:f     r116.0<1;1,0>:f    8.507059e+37:f    {I@1}
        mul (8|M0)               r113.0<1>:f     r113.0<1;1,0>:f    r32.4<0;1,0>:f     {F@4}
        mul (8|M0)               r115.0<1>:f     r115.0<1;1,0>:f    r32.5<0;1,0>:f     {F@4}
        mul (8|M0)               r114.0<1>:f     r114.0<1;1,0>:f    r32.4<0;1,0>:f     {F@4}
        mul (8|M0)               r116.0<1>:f     r116.0<1;1,0>:f    r32.5<0;1,0>:f     {F@4}
        mov (8|M0)               r87.0<1>:d     r87.0<4;1,0>:ub    {$14.dst}
        mov (8|M0)               r89.0<1>:d     r89.0<4;1,0>:ub    {$15.dst}
        shl (8|M0)               r117.0<1>:d     r87.0<1;1,0>:d    22:w    {I@2}
        shl (8|M0)               r119.0<1>:d     r89.0<1;1,0>:d    22:w    {I@2}
        shl (8|M0)               r121.0<1>:d     r87.0<1;1,0>:d    28:w
        shl (8|M0)               r109.0<1>:d     r89.0<1;1,0>:d    28:w
        shr (8|M0)               r122.0<1>:d     r87.0<1;1,0>:ud    4:w
        shr (8|M0)               r110.0<1>:d     r89.0<1;1,0>:ud    4:w
        bfn.0xE0 (8|M0)          r117.0<1>:ud    r117.0<1;0>:ud     r121.0<1;0>:ud     r4.0<0>:ud    {I@4}
        bfn.0xE0 (8|M0)          r119.0<1>:ud    r119.0<1;0>:ud     r109.0<1;0>:ud     r4.0<0>:ud    {I@4}
        shl (8|M0)               r118.0<1>:d     r122.0<1;1,0>:d    22:w    {I@4}
        shl (8|M0)               r120.0<1>:d     r110.0<1;1,0>:d    22:w    {I@4}
        shl (8|M0)               r123.0<1>:d     r122.0<1;1,0>:d    28:w
        shl (8|M0)               r111.0<1>:d     r110.0<1;1,0>:d    28:w
        mul (8|M0)               r117.0<1>:f     r117.0<1;1,0>:f    8.507059e+37:f    {I@6}
        mul (8|M0)               r119.0<1>:f     r119.0<1;1,0>:f    8.507059e+37:f    {I@5}
        bfn.0xE0 (8|M0)          r118.0<1>:ud    r118.0<1;0>:ud     r123.0<1;0>:ud     r4.0<0>:ud    {I@2}
        bfn.0xE0 (8|M0)          r120.0<1>:ud    r120.0<1;0>:ud     r111.0<1;0>:ud     r4.0<0>:ud    {I@2}
        mul (8|M0)               r118.0<1>:f     r118.0<1;1,0>:f    8.507059e+37:f    {I@2}
        mul (8|M0)               r120.0<1>:f     r120.0<1;1,0>:f    8.507059e+37:f    {I@1}
        mul (8|M0)               r117.0<1>:f     r117.0<1;1,0>:f    r32.6<0;1,0>:f     {F@4}
        mul (8|M0)               r119.0<1>:f     r119.0<1;1,0>:f    r32.7<0;1,0>:f     {F@4}
        mul (8|M0)               r118.0<1>:f     r118.0<1;1,0>:f    r32.6<0;1,0>:f     {F@4}
        mul (8|M0)               r120.0<1>:f     r120.0<1;1,0>:f    r32.7<0;1,0>:f     {F@4}
        sync.nop                             null                             {F@1}
        sync.nop                             null                             {$10.dst}
        mad (8|M0)               r44.0<1>:f      r44.0<1;0>:f    r113.0<1;0>:f    r124.0<0>:f    {Compacted}
        mad (8|M0)               r42.0<1>:f      r42.0<1;0>:f    r113.0<1;0>:f    r124.1<0>:f    {Compacted}
        mad (8|M0)               r40.0<1>:f      r40.0<1;0>:f    r113.0<1;0>:f    r124.2<0>:f    {Compacted}
        mad (8|M0)               r38.0<1>:f      r38.0<1;0>:f    r113.0<1;0>:f    r124.3<0>:f    {Compacted}
        mad (8|M0)               r36.0<1>:f      r36.0<1;0>:f    r113.0<1;0>:f    r124.4<0>:f    {Compacted}
        mad (8|M0)               r34.0<1>:f      r34.0<1;0>:f    r113.0<1;0>:f    r124.5<0>:f    {Compacted}
        mad (8|M0)               r8.0<1>:f       r8.0<1;0>:f    r113.0<1;0>:f    r124.6<0>:f    {Compacted}
        mad (8|M0)               r2.0<1>:f       r2.0<1;0>:f    r113.0<1;0>:f    r124.7<0>:f    {Compacted}
        mad (8|M0)               r45.0<1>:f      r45.0<1;0>:f    r114.0<1;0>:f    r124.0<0>:f    {Compacted}
        mad (8|M0)               r43.0<1>:f      r43.0<1;0>:f    r114.0<1;0>:f    r124.1<0>:f    {Compacted}
        mad (8|M0)               r41.0<1>:f      r41.0<1;0>:f    r114.0<1;0>:f    r124.2<0>:f    {Compacted}
        mad (8|M0)               r39.0<1>:f      r39.0<1;0>:f    r114.0<1;0>:f    r124.3<0>:f    {Compacted}
        mad (8|M0)               r37.0<1>:f      r37.0<1;0>:f    r114.0<1;0>:f    r124.4<0>:f    {Compacted}
        mad (8|M0)               r35.0<1>:f      r35.0<1;0>:f    r114.0<1;0>:f    r124.5<0>:f    {Compacted}
        mad (8|M0)               r9.0<1>:f       r9.0<1;0>:f    r114.0<1;0>:f    r124.6<0>:f    {Compacted}
        mad (8|M0)               r3.0<1>:f       r3.0<1;0>:f    r114.0<1;0>:f    r124.7<0>:f    {Compacted}
        mad (8|M0)               r44.0<1>:f      r44.0<1;0>:f    r115.0<1;0>:f    r125.0<0>:f    {Compacted}
        mad (8|M0)               r42.0<1>:f      r42.0<1;0>:f    r115.0<1;0>:f    r125.1<0>:f    {Compacted}
        mad (8|M0)               r40.0<1>:f      r40.0<1;0>:f    r115.0<1;0>:f    r125.2<0>:f    {Compacted}
        mad (8|M0)               r38.0<1>:f      r38.0<1;0>:f    r115.0<1;0>:f    r125.3<0>:f    {Compacted}
        mad (8|M0)               r36.0<1>:f      r36.0<1;0>:f    r115.0<1;0>:f    r125.4<0>:f    {Compacted}
        mad (8|M0)               r34.0<1>:f      r34.0<1;0>:f    r115.0<1;0>:f    r125.5<0>:f    {Compacted}
        mad (8|M0)               r8.0<1>:f       r8.0<1;0>:f    r115.0<1;0>:f    r125.6<0>:f    {Compacted}
        mad (8|M0)               r2.0<1>:f       r2.0<1;0>:f    r115.0<1;0>:f    r125.7<0>:f    {Compacted}
        mad (8|M0)               r45.0<1>:f      r45.0<1;0>:f    r116.0<1;0>:f    r125.0<0>:f    {Compacted}
        mad (8|M0)               r43.0<1>:f      r43.0<1;0>:f    r116.0<1;0>:f    r125.1<0>:f    {Compacted}
        mad (8|M0)               r41.0<1>:f      r41.0<1;0>:f    r116.0<1;0>:f    r125.2<0>:f    {Compacted}
        mad (8|M0)               r39.0<1>:f      r39.0<1;0>:f    r116.0<1;0>:f    r125.3<0>:f    {Compacted}
        mad (8|M0)               r37.0<1>:f      r37.0<1;0>:f    r116.0<1;0>:f    r125.4<0>:f    {Compacted}
        mad (8|M0)               r35.0<1>:f      r35.0<1;0>:f    r116.0<1;0>:f    r125.5<0>:f    {Compacted}
        mad (8|M0)               r9.0<1>:f       r9.0<1;0>:f    r116.0<1;0>:f    r125.6<0>:f    {Compacted}
        mad (8|M0)               r3.0<1>:f       r3.0<1;0>:f    r116.0<1;0>:f    r125.7<0>:f    {Compacted}
        mad (8|M0)               r44.0<1>:f      r44.0<1;0>:f    r117.0<1;0>:f    r126.0<0>:f    {Compacted}
        mad (8|M0)               r42.0<1>:f      r42.0<1;0>:f    r117.0<1;0>:f    r126.1<0>:f    {Compacted}
        mad (8|M0)               r40.0<1>:f      r40.0<1;0>:f    r117.0<1;0>:f    r126.2<0>:f    {Compacted}
        mad (8|M0)               r38.0<1>:f      r38.0<1;0>:f    r117.0<1;0>:f    r126.3<0>:f    {Compacted}
        mad (8|M0)               r36.0<1>:f      r36.0<1;0>:f    r117.0<1;0>:f    r126.4<0>:f    {Compacted}
        mad (8|M0)               r34.0<1>:f      r34.0<1;0>:f    r117.0<1;0>:f    r126.5<0>:f    {Compacted}
        mad (8|M0)               r8.0<1>:f       r8.0<1;0>:f    r117.0<1;0>:f    r126.6<0>:f    {Compacted}
        mad (8|M0)               r2.0<1>:f       r2.0<1;0>:f    r117.0<1;0>:f    r126.7<0>:f    {Compacted}
        mad (8|M0)               r45.0<1>:f      r45.0<1;0>:f    r118.0<1;0>:f    r126.0<0>:f    {Compacted}
        mad (8|M0)               r43.0<1>:f      r43.0<1;0>:f    r118.0<1;0>:f    r126.1<0>:f    {Compacted}
        mad (8|M0)               r41.0<1>:f      r41.0<1;0>:f    r118.0<1;0>:f    r126.2<0>:f    {Compacted}
        mad (8|M0)               r39.0<1>:f      r39.0<1;0>:f    r118.0<1;0>:f    r126.3<0>:f    {Compacted}
        mad (8|M0)               r37.0<1>:f      r37.0<1;0>:f    r118.0<1;0>:f    r126.4<0>:f    {Compacted}
        mad (8|M0)               r35.0<1>:f      r35.0<1;0>:f    r118.0<1;0>:f    r126.5<0>:f    {Compacted}
        mad (8|M0)               r9.0<1>:f       r9.0<1;0>:f    r118.0<1;0>:f    r126.6<0>:f    {Compacted}
        mad (8|M0)               r3.0<1>:f       r3.0<1;0>:f    r118.0<1;0>:f    r126.7<0>:f    {Compacted}
        mad (8|M0)               r44.0<1>:f      r44.0<1;0>:f    r119.0<1;0>:f    r127.0<0>:f    {F@1}
        mad (8|M0)               r42.0<1>:f      r42.0<1;0>:f    r119.0<1;0>:f    r127.1<0>:f    {Compacted}
        mad (8|M0)               r40.0<1>:f      r40.0<1;0>:f    r119.0<1;0>:f    r127.2<0>:f    {Compacted}
        mad (8|M0)               r38.0<1>:f      r38.0<1;0>:f    r119.0<1;0>:f    r127.3<0>:f    {Compacted}
        mad (8|M0)               r36.0<1>:f      r36.0<1;0>:f    r119.0<1;0>:f    r127.4<0>:f    {Compacted}
        mad (8|M0)               r34.0<1>:f      r34.0<1;0>:f    r119.0<1;0>:f    r127.5<0>:f    {Compacted}
        mad (8|M0)               r8.0<1>:f       r8.0<1;0>:f    r119.0<1;0>:f    r127.6<0>:f    {Compacted}
        mad (8|M0)               r2.0<1>:f       r2.0<1;0>:f    r119.0<1;0>:f    r127.7<0>:f    {Compacted}
        mad (8|M0)               r45.0<1>:f      r45.0<1;0>:f    r120.0<1;0>:f    r127.0<0>:f    {F@1}
        mad (8|M0)               r43.0<1>:f      r43.0<1;0>:f    r120.0<1;0>:f    r127.1<0>:f    {Compacted}
        mad (8|M0)               r41.0<1>:f      r41.0<1;0>:f    r120.0<1;0>:f    r127.2<0>:f    {Compacted}
        mad (8|M0)               r39.0<1>:f      r39.0<1;0>:f    r120.0<1;0>:f    r127.3<0>:f    {Compacted}
        mad (8|M0)               r37.0<1>:f      r37.0<1;0>:f    r120.0<1;0>:f    r127.4<0>:f    {Compacted}
        mad (8|M0)               r35.0<1>:f      r35.0<1;0>:f    r120.0<1;0>:f    r127.5<0>:f    {Compacted}
        mad (8|M0)               r9.0<1>:f       r9.0<1;0>:f    r120.0<1;0>:f    r127.6<0>:f    {Compacted}
        mad (8|M0)               r3.0<1>:f       r3.0<1;0>:f    r120.0<1;0>:f    r127.7<0>:f    {Compacted}
(W)     add (1|M0)               r4.7<1>:d       r4.3<0;1,0>:d    12:w
(W)     cmp (8|M0)               (gt)f1.0   null<1>:ud r4.7<0;1,0>:ud    r6.0<0;1,0>:ud    {I@1}
(W)     add (1|M0)               r4.7<1>:d       r4.3<0;1,0>:d    8:w
(W)     mov (1|M0)               r4.1<1>:d       r4.7<0;1,0>:d    {I@1}
        sync.nop                             null                             {F@1}
(W) jmpi Lend1253
Lsingle1253:
// Four rows in flight. SIMD8 lane L reads code byte 8*subgroup+L.
// All lanes use the same scale within a row. Gather the four scale
// addresses together, repeating lanes 0..3 so the gather stays in bounds.
// SLM has eight contiguous head coefficients per row, one GRF per row.
(W)     shl (1|M0)               r91.0<1>:d      r4.3<0;1,0>:d    2:w    {I@1}
(W)     shl (1|M0)               r92.0<1>:d      r4.3<0;1,0>:d    5:w
(W)     add (1|M0)               r91.0<1>:d      r91.0<0;1,0>:d    268445792:d    {I@2}
(W)     add (1|M0)               r92.0<1>:d      r92.0<0;1,0>:d    8192:w    {I@2}
(W)     send.slm (1|M0)          r90             r91     null:0  0x0            0x0210B500    {A@2,$1}
(W)     send.slm (1|M0)          r26             r92     null:0  0x0            0x0240E500    {A@1,$2}
        sync.nop                             null                             {$1.dst}
        add (8|M0)               r95.0<1>:d      r90.0<0;4,1>:d    r93.0<0;1,0>:d    {I@1}
        add (8|M0)               r96.0<1>:d      r94.0<1;1,0>:d    r90.0<0;1,0>:d    {I@1}
        send.ugm (8|M0)          r100            r95     null:0  a0.0        0x22100900    {ExBSO,A@1,$3}
        add (8|M0)               r97.0<1>:d      r94.0<1;1,0>:d    r90.1<0;1,0>:d    {I@1}
        send.ugm (8|M0)          r105            r96     null:0  a0.0        0x22100900    {ExBSO,A@1,$4}
        add (8|M0)               r98.0<1>:d      r94.0<1;1,0>:d    r90.2<0;1,0>:d    {I@1}
        send.ugm (8|M0)          r106            r97     null:0  a0.0        0x22100900    {ExBSO,A@1,$5}
        add (8|M0)               r99.0<1>:d      r94.0<1;1,0>:d    r90.3<0;1,0>:d    {I@1}
        send.ugm (8|M0)          r107            r98     null:0  a0.0        0x22100900    {ExBSO,A@1,$6}
        send.ugm (8|M0)          r108            r99     null:0  a0.0        0x22100900    {ExBSO,A@1,$7}
        mov (8|M0)               r109.0<1>:d     r100.0<4;1,0>:ub    {$3.dst}
        mov (8|M0)               r110.0<1>:f     r100.0<4;1,0>:ub
        shl (8|M0)               r111.0<1>:d     r109.0<1;1,0>:d    20:w    {I@1}
        cmp (8|M0)               (gt)f0.1   null<1>:d r109.0<1;1,0>:d    7:w    {I@1}
        add (8|M0)               r111.0<1>:d     r111.0<1;1,0>:d    1006632960:d    {I@2}
        mul (8|M0)               r110.0<1>:f     r110.0<1;1,0>:f    1.953125e-03:f    {F@1}
        cmp (8|M0)               (eq)f1.1   null<1>:d r109.0<1;1,0>:d    127:w
(f0.1)  sel (8|M0)               r32.0<1>:f      r111.0<1;1,0>:f    r110.0<1;1,0>:f    {A@1}
(f1.1)  mov (8|M0)               r32.0<1>:ud     0x7FFFFFFF:ud    {F@1}
        mov (8|M0)               r105.0<1>:d     r105.0<4;1,0>:ub    {$4.dst}
        mov (8|M0)               r106.0<1>:d     r106.0<4;1,0>:ub    {$5.dst}
        shl (8|M0)               r113.0<1>:d     r105.0<1;1,0>:d    22:w    {I@2}
        shl (8|M0)               r115.0<1>:d     r106.0<1;1,0>:d    22:w    {I@2}
        shl (8|M0)               r121.0<1>:d     r105.0<1;1,0>:d    28:w
        shl (8|M0)               r109.0<1>:d     r106.0<1;1,0>:d    28:w
        shr (8|M0)               r122.0<1>:d     r105.0<1;1,0>:ud    4:w
        shr (8|M0)               r110.0<1>:d     r106.0<1;1,0>:ud    4:w    {F@1}
        bfn.0xE0 (8|M0)          r113.0<1>:ud    r113.0<1;0>:ud     r121.0<1;0>:ud     r4.0<0>:ud    {I@4}
        bfn.0xE0 (8|M0)          r115.0<1>:ud    r115.0<1;0>:ud     r109.0<1;0>:ud     r4.0<0>:ud    {I@4}
        shl (8|M0)               r114.0<1>:d     r122.0<1;1,0>:d    22:w    {I@4}
        shl (8|M0)               r116.0<1>:d     r110.0<1;1,0>:d    22:w    {I@4}
        shl (8|M0)               r123.0<1>:d     r122.0<1;1,0>:d    28:w
        shl (8|M0)               r111.0<1>:d     r110.0<1;1,0>:d    28:w
        mul (8|M0)               r113.0<1>:f     r113.0<1;1,0>:f    8.507059e+37:f    {I@6}
        mul (8|M0)               r115.0<1>:f     r115.0<1;1,0>:f    8.507059e+37:f    {I@5}
        bfn.0xE0 (8|M0)          r114.0<1>:ud    r114.0<1;0>:ud     r123.0<1;0>:ud     r4.0<0>:ud    {I@2}
        bfn.0xE0 (8|M0)          r116.0<1>:ud    r116.0<1;0>:ud     r111.0<1;0>:ud     r4.0<0>:ud    {I@2}
        mul (8|M0)               r114.0<1>:f     r114.0<1;1,0>:f    8.507059e+37:f    {I@2}
        mul (8|M0)               r116.0<1>:f     r116.0<1;1,0>:f    8.507059e+37:f    {I@1}
        mul (8|M0)               r113.0<1>:f     r113.0<1;1,0>:f    r32.0<0;1,0>:f     {F@4}
        mul (8|M0)               r115.0<1>:f     r115.0<1;1,0>:f    r32.1<0;1,0>:f     {F@4}
        mul (8|M0)               r114.0<1>:f     r114.0<1;1,0>:f    r32.0<0;1,0>:f     {F@4}
        mul (8|M0)               r116.0<1>:f     r116.0<1;1,0>:f    r32.1<0;1,0>:f     {F@4}
        mov (8|M0)               r107.0<1>:d     r107.0<4;1,0>:ub    {$6.dst}
        mov (8|M0)               r108.0<1>:d     r108.0<4;1,0>:ub    {$7.dst}
        shl (8|M0)               r117.0<1>:d     r107.0<1;1,0>:d    22:w    {I@2}
        shl (8|M0)               r119.0<1>:d     r108.0<1;1,0>:d    22:w    {I@2}
        shl (8|M0)               r121.0<1>:d     r107.0<1;1,0>:d    28:w
        shl (8|M0)               r109.0<1>:d     r108.0<1;1,0>:d    28:w
        shr (8|M0)               r122.0<1>:d     r107.0<1;1,0>:ud    4:w
        shr (8|M0)               r110.0<1>:d     r108.0<1;1,0>:ud    4:w
        bfn.0xE0 (8|M0)          r117.0<1>:ud    r117.0<1;0>:ud     r121.0<1;0>:ud     r4.0<0>:ud    {I@4}
        bfn.0xE0 (8|M0)          r119.0<1>:ud    r119.0<1;0>:ud     r109.0<1;0>:ud     r4.0<0>:ud    {I@4}
        shl (8|M0)               r118.0<1>:d     r122.0<1;1,0>:d    22:w    {I@4}
        shl (8|M0)               r120.0<1>:d     r110.0<1;1,0>:d    22:w    {I@4}
        shl (8|M0)               r123.0<1>:d     r122.0<1;1,0>:d    28:w
        shl (8|M0)               r111.0<1>:d     r110.0<1;1,0>:d    28:w
        mul (8|M0)               r117.0<1>:f     r117.0<1;1,0>:f    8.507059e+37:f    {I@6}
        mul (8|M0)               r119.0<1>:f     r119.0<1;1,0>:f    8.507059e+37:f    {I@5}
        bfn.0xE0 (8|M0)          r118.0<1>:ud    r118.0<1;0>:ud     r123.0<1;0>:ud     r4.0<0>:ud    {I@2}
        bfn.0xE0 (8|M0)          r120.0<1>:ud    r120.0<1;0>:ud     r111.0<1;0>:ud     r4.0<0>:ud    {I@2}
        mul (8|M0)               r118.0<1>:f     r118.0<1;1,0>:f    8.507059e+37:f    {I@2}
        mul (8|M0)               r120.0<1>:f     r120.0<1;1,0>:f    8.507059e+37:f    {I@1}
        mul (8|M0)               r117.0<1>:f     r117.0<1;1,0>:f    r32.2<0;1,0>:f     {F@4}
        mul (8|M0)               r119.0<1>:f     r119.0<1;1,0>:f    r32.3<0;1,0>:f     {F@4}
        mul (8|M0)               r118.0<1>:f     r118.0<1;1,0>:f    r32.2<0;1,0>:f     {F@4}
        mul (8|M0)               r120.0<1>:f     r120.0<1;1,0>:f    r32.3<0;1,0>:f     {F@4}
(W)     add (1|M0)               r4.7<1>:d       r4.3<0;1,0>:d    8:w
(W)     cmp (8|M0)               (gt)f1.0   null<1>:ud r4.7<0;1,0>:ud    r6.0<0;1,0>:ud    {I@1}
(W)     add (1|M0)               r4.7<1>:d       r4.3<0;1,0>:d    4:w
(W)     mov (1|M0)               r4.1<1>:d       r4.7<0;1,0>:d    {I@1}
        sync.nop                             null                             {F@1}
        sync.nop                             null                             {$2.dst}
        mad (8|M0)               r44.0<1>:f      r44.0<1;0>:f    r113.0<1;0>:f    r26.0<0>:f    {Compacted}
        mad (8|M0)               r42.0<1>:f      r42.0<1;0>:f    r113.0<1;0>:f    r26.1<0>:f    {Compacted}
        mad (8|M0)               r40.0<1>:f      r40.0<1;0>:f    r113.0<1;0>:f    r26.2<0>:f    {Compacted}
        mad (8|M0)               r38.0<1>:f      r38.0<1;0>:f    r113.0<1;0>:f    r26.3<0>:f    {Compacted}
        mad (8|M0)               r36.0<1>:f      r36.0<1;0>:f    r113.0<1;0>:f    r26.4<0>:f    {Compacted}
        mad (8|M0)               r34.0<1>:f      r34.0<1;0>:f    r113.0<1;0>:f    r26.5<0>:f    {Compacted}
        mad (8|M0)               r8.0<1>:f       r8.0<1;0>:f    r113.0<1;0>:f    r26.6<0>:f    {Compacted}
        mad (8|M0)               r2.0<1>:f       r2.0<1;0>:f    r113.0<1;0>:f    r26.7<0>:f    {Compacted}
        mad (8|M0)               r45.0<1>:f      r45.0<1;0>:f    r114.0<1;0>:f    r26.0<0>:f    {Compacted}
        mad (8|M0)               r43.0<1>:f      r43.0<1;0>:f    r114.0<1;0>:f    r26.1<0>:f    {Compacted}
        mad (8|M0)               r41.0<1>:f      r41.0<1;0>:f    r114.0<1;0>:f    r26.2<0>:f    {Compacted}
        mad (8|M0)               r39.0<1>:f      r39.0<1;0>:f    r114.0<1;0>:f    r26.3<0>:f    {Compacted}
        mad (8|M0)               r37.0<1>:f      r37.0<1;0>:f    r114.0<1;0>:f    r26.4<0>:f    {Compacted}
        mad (8|M0)               r35.0<1>:f      r35.0<1;0>:f    r114.0<1;0>:f    r26.5<0>:f    {Compacted}
        mad (8|M0)               r9.0<1>:f       r9.0<1;0>:f    r114.0<1;0>:f    r26.6<0>:f    {Compacted}
        mad (8|M0)               r3.0<1>:f       r3.0<1;0>:f    r114.0<1;0>:f    r26.7<0>:f    {Compacted}
        mad (8|M0)               r44.0<1>:f      r44.0<1;0>:f    r115.0<1;0>:f    r27.0<0>:f    {Compacted}
        mad (8|M0)               r42.0<1>:f      r42.0<1;0>:f    r115.0<1;0>:f    r27.1<0>:f    {Compacted}
        mad (8|M0)               r40.0<1>:f      r40.0<1;0>:f    r115.0<1;0>:f    r27.2<0>:f    {Compacted}
        mad (8|M0)               r38.0<1>:f      r38.0<1;0>:f    r115.0<1;0>:f    r27.3<0>:f    {Compacted}
        mad (8|M0)               r36.0<1>:f      r36.0<1;0>:f    r115.0<1;0>:f    r27.4<0>:f    {Compacted}
        mad (8|M0)               r34.0<1>:f      r34.0<1;0>:f    r115.0<1;0>:f    r27.5<0>:f    {Compacted}
        mad (8|M0)               r8.0<1>:f       r8.0<1;0>:f    r115.0<1;0>:f    r27.6<0>:f    {Compacted}
        mad (8|M0)               r2.0<1>:f       r2.0<1;0>:f    r115.0<1;0>:f    r27.7<0>:f    {Compacted}
        mad (8|M0)               r45.0<1>:f      r45.0<1;0>:f    r116.0<1;0>:f    r27.0<0>:f    {Compacted}
        mad (8|M0)               r43.0<1>:f      r43.0<1;0>:f    r116.0<1;0>:f    r27.1<0>:f    {Compacted}
        mad (8|M0)               r41.0<1>:f      r41.0<1;0>:f    r116.0<1;0>:f    r27.2<0>:f    {Compacted}
        mad (8|M0)               r39.0<1>:f      r39.0<1;0>:f    r116.0<1;0>:f    r27.3<0>:f    {Compacted}
        mad (8|M0)               r37.0<1>:f      r37.0<1;0>:f    r116.0<1;0>:f    r27.4<0>:f    {Compacted}
        mad (8|M0)               r35.0<1>:f      r35.0<1;0>:f    r116.0<1;0>:f    r27.5<0>:f    {Compacted}
        mad (8|M0)               r9.0<1>:f       r9.0<1;0>:f    r116.0<1;0>:f    r27.6<0>:f    {Compacted}
        mad (8|M0)               r3.0<1>:f       r3.0<1;0>:f    r116.0<1;0>:f    r27.7<0>:f    {Compacted}
        mad (8|M0)               r44.0<1>:f      r44.0<1;0>:f    r117.0<1;0>:f    r28.0<0>:f    {Compacted}
        mad (8|M0)               r42.0<1>:f      r42.0<1;0>:f    r117.0<1;0>:f    r28.1<0>:f    {Compacted}
        mad (8|M0)               r40.0<1>:f      r40.0<1;0>:f    r117.0<1;0>:f    r28.2<0>:f    {Compacted}
        mad (8|M0)               r38.0<1>:f      r38.0<1;0>:f    r117.0<1;0>:f    r28.3<0>:f    {Compacted}
        mad (8|M0)               r36.0<1>:f      r36.0<1;0>:f    r117.0<1;0>:f    r28.4<0>:f    {Compacted}
        mad (8|M0)               r34.0<1>:f      r34.0<1;0>:f    r117.0<1;0>:f    r28.5<0>:f    {Compacted}
        mad (8|M0)               r8.0<1>:f       r8.0<1;0>:f    r117.0<1;0>:f    r28.6<0>:f    {Compacted}
        mad (8|M0)               r2.0<1>:f       r2.0<1;0>:f    r117.0<1;0>:f    r28.7<0>:f    {Compacted}
        mad (8|M0)               r45.0<1>:f      r45.0<1;0>:f    r118.0<1;0>:f    r28.0<0>:f    {Compacted}
        mad (8|M0)               r43.0<1>:f      r43.0<1;0>:f    r118.0<1;0>:f    r28.1<0>:f    {Compacted}
        mad (8|M0)               r41.0<1>:f      r41.0<1;0>:f    r118.0<1;0>:f    r28.2<0>:f    {Compacted}
        mad (8|M0)               r39.0<1>:f      r39.0<1;0>:f    r118.0<1;0>:f    r28.3<0>:f    {Compacted}
        mad (8|M0)               r37.0<1>:f      r37.0<1;0>:f    r118.0<1;0>:f    r28.4<0>:f    {Compacted}
        mad (8|M0)               r35.0<1>:f      r35.0<1;0>:f    r118.0<1;0>:f    r28.5<0>:f    {Compacted}
        mad (8|M0)               r9.0<1>:f       r9.0<1;0>:f    r118.0<1;0>:f    r28.6<0>:f    {Compacted}
        mad (8|M0)               r3.0<1>:f       r3.0<1;0>:f    r118.0<1;0>:f    r28.7<0>:f    {Compacted}
        mad (8|M0)               r44.0<1>:f      r44.0<1;0>:f    r119.0<1;0>:f    r29.0<0>:f    {F@1}
        mad (8|M0)               r42.0<1>:f      r42.0<1;0>:f    r119.0<1;0>:f    r29.1<0>:f    {Compacted}
        mad (8|M0)               r40.0<1>:f      r40.0<1;0>:f    r119.0<1;0>:f    r29.2<0>:f    {Compacted}
        mad (8|M0)               r38.0<1>:f      r38.0<1;0>:f    r119.0<1;0>:f    r29.3<0>:f    {Compacted}
        mad (8|M0)               r36.0<1>:f      r36.0<1;0>:f    r119.0<1;0>:f    r29.4<0>:f    {Compacted}
        mad (8|M0)               r34.0<1>:f      r34.0<1;0>:f    r119.0<1;0>:f    r29.5<0>:f    {Compacted}
        mad (8|M0)               r8.0<1>:f       r8.0<1;0>:f    r119.0<1;0>:f    r29.6<0>:f    {Compacted}
        mad (8|M0)               r2.0<1>:f       r2.0<1;0>:f    r119.0<1;0>:f    r29.7<0>:f    {Compacted}
        mad (8|M0)               r45.0<1>:f      r45.0<1;0>:f    r120.0<1;0>:f    r29.0<0>:f    {F@1}
        mad (8|M0)               r43.0<1>:f      r43.0<1;0>:f    r120.0<1;0>:f    r29.1<0>:f    {Compacted}
        mad (8|M0)               r41.0<1>:f      r41.0<1;0>:f    r120.0<1;0>:f    r29.2<0>:f    {Compacted}
        mad (8|M0)               r39.0<1>:f      r39.0<1;0>:f    r120.0<1;0>:f    r29.3<0>:f    {Compacted}
        mad (8|M0)               r37.0<1>:f      r37.0<1;0>:f    r120.0<1;0>:f    r29.4<0>:f    {Compacted}
        mad (8|M0)               r35.0<1>:f      r35.0<1;0>:f    r120.0<1;0>:f    r29.5<0>:f    {Compacted}
        mad (8|M0)               r9.0<1>:f       r9.0<1;0>:f    r120.0<1;0>:f    r29.6<0>:f    {Compacted}
        mad (8|M0)               r3.0<1>:f       r3.0<1;0>:f    r120.0<1;0>:f    r29.7<0>:f    {Compacted}
        sync.nop                             null                             {F@1}
Lend1253:
(f1.0)  goto (8|M0)                          L17000                  L17000
L16968:
(W)     mov (1|M0)               r4.3<1>:d     r4.7<0;1,0>:d
(W)     jmpi                                 L14760
L17000:
        join (8|M0)                          L17232
L17016:
(W)     mov (1|M0)               r4.3<1>:d     r4.1<0;1,0>:d                    {I@3}
        goto (8|M0)                          L17232                  L17448
L17232:
        join (8|M0)                          L17448
L17248:
(W)     mov (1|M0)               r4.3<1>:d     0:w
L17448:
        join (8|M0)                          L21336
L17464:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r4.3<0;1,0>:ud    r6.0<0;1,0>:ud   {I@2}
(f0.1)  goto (8|M0)                          L17528                  L17528
L17496:
(W)     mov (1|M0)               r4.1<1>:d     r4.3<0;1,0>:d
        goto (8|M0)                          L17528                  L18224
L17528:
        join (8|M0)                          L18224
L17544:
(W)     mov (1|M0)               r4.7<1>:d     r4.3<0;1,0>:d
L17560:
(W)     shl (1|M0)               r4.3<1>:d     r4.7<0;1,0>:d     2:w               {I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r7.1<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r10.0<1>:d    r4.3<0;1,0>:d     268445792:d               {I@2}
        shr (8|M0)               r12.0<1>:ud   r66.0<1;1,0>:ud   3:w
(W)     send.slm (1|M0)          r11      r10     null:0  0x0            0x02108500           {A@2,$1} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     shl (1|M0)               r77.4<1>:d    r4.7<0;1,0>:d     5:w
(W)     add (1|M0)               r4.7<1>:d     r4.7<0;1,0>:d     1:w
(W)     add (1|M0)               r15.0<1>:d    r77.4<0;1,0>:d    8192:w               {I@2}
(W)     add (1|M0)               r11.1<1>:d    r6.2<0;1,0>:d     r11.0<0;1,0>:d   {$1.dst}
        add3 (8|M0)              r13.0<1>:d    r6.2<0;0>:d       r11.0<0;0>:d      r66.0<1>:d
        add3 (8|M0)              r10.0<1>:d    r11.1<0;0>:d      r12.0<1;0>:d      128:w               {I@2}
        send.ugm (8|M0)          r11      r13     null:0  a0.0        0x22100900           {ExBSO,A@1,$1} // wr:1+0, rd:1; load.ugm.d8u32.a32.bss[a0.0]
        send.ugm (8|M0)          r13      r10     null:0  a0.0        0x22100900           {ExBSO,$15} // wr:1+0, rd:1; load.ugm.d8u32.a32.bss[a0.0]
        mov (8|M0)               r12.0<1>:d    r11.0<4;1,0>:ub                  {$1.dst}
        mov (8|M0)               r11.0<1>:d    r13.0<4;1,0>:ub                  {$15.dst}
        shl (8|M0)               r14.0<1>:d    r12.0<1;1,0>:d    22:w               {Compacted,I@2}
        shl (8|M0)               r16.0<1>:d    r12.0<1;1,0>:d    28:w               {Compacted}
        shr (8|M0)               r12.0<1>:ud   r12.0<1;1,0>:ud   4:w
        cmp (8|M0)    (gt)f1.0   null<1>:uw    r13.0<4;1,0>:ub   0x7:uw
        shl (8|M0)               r18.0<1>:d    r12.0<1;1,0>:d    22:w               {Compacted,A@2}
        shl (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    28:w               {Compacted}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r13.0<4;1,0>:b    127:w
        shl (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    20:w               {Compacted}
        mov (8|M0)               r10.0<1>:f    r13.0<4;1,0>:ub                  {Compacted}
        bfn.0xE0 (8|M0)          r13.0<1>:ud   r14.0<1;0>:ud     r16.0<1;0>:ud     r4.0<0>:ud       {F@1} // (s0|s1)&s2
        bfn.0xE0 (8|M0)          r14.0<1>:ud   r18.0<1;0>:ud     r12.0<1;0>:ud     r4.0<0>:ud       {I@4} // (s0|s1)&s2
(W)     send.slm (1|M0)          r33      r15     null:0  0x0            0x0210C500          {A@1,$1} // wr:1+0, rd:1; load.slm.d32x8t.a32
        add (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    1006632960:d
        mul (8|M0)               r10.0<1>:f    r10.0<1;1,0>:f    1.953125e-03:f               {Compacted}
        mul (8|M0)               acc0.0<1>:f   r13.0<1;1,0>:f    8.507059e+37:f               {Compacted}
(f1.0)  mov (8|M0)               r10.0<1>:f    r11.0<1;1,0>:f                   {I@1}
        mul (8|M0)               acc1.0<1>:f   r14.0<1;1,0>:f    8.507059e+37:f               {Compacted}
(f0.1)  mov (8|M0)               r10.0<1>:f    qnan(0x3FFFFF):f
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r4.7<0;1,0>:ud    r6.0<0;1,0>:ud   {F@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r44.0<1>:f    r44.0<1;0>:f      acc0.0<1;0>:f     r33.0<0>:f       {Compacted,$1.dst}
        mad (8|M0)               r42.0<1>:f    r42.0<1;0>:f      acc0.0<1;0>:f     r33.1<0>:f       {Compacted}
        mad (8|M0)               r40.0<1>:f    r40.0<1;0>:f      acc0.0<1;0>:f     r33.2<0>:f       {Compacted}
        mad (8|M0)               r38.0<1>:f    r38.0<1;0>:f      acc0.0<1;0>:f     r33.3<0>:f       {Compacted}
        mad (8|M0)               r36.0<1>:f    r36.0<1;0>:f      acc0.0<1;0>:f     r33.4<0>:f       {Compacted}
        mad (8|M0)               r34.0<1>:f    r34.0<1;0>:f      acc0.0<1;0>:f     r33.5<0>:f       {Compacted}
        mad (8|M0)               r8.0<1>:f     r8.0<1;0>:f       acc0.0<1;0>:f     r33.6<0>:f       {Compacted}
        mad (8|M0)               r2.0<1>:f     r2.0<1;0>:f       acc0.0<1;0>:f     r33.7<0>:f       {Compacted}
        mad (8|M0)               r45.0<1>:f    r45.0<1;0>:f      acc1.0<1;0>:f     r33.0<0>:f       {Compacted}
        mad (8|M0)               r43.0<1>:f    r43.0<1;0>:f      acc1.0<1;0>:f     r33.1<0>:f       {Compacted}
        mad (8|M0)               r41.0<1>:f    r41.0<1;0>:f      acc1.0<1;0>:f     r33.2<0>:f       {Compacted}
        mad (8|M0)               r39.0<1>:f    r39.0<1;0>:f      acc1.0<1;0>:f     r33.3<0>:f       {Compacted}
        mad (8|M0)               r37.0<1>:f    r37.0<1;0>:f      acc1.0<1;0>:f     r33.4<0>:f       {Compacted}
        mad (8|M0)               r35.0<1>:f    r35.0<1;0>:f      acc1.0<1;0>:f     r33.5<0>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     r9.0<1;0>:f       acc1.0<1;0>:f     r33.6<0>:f       {Compacted}
        mad (8|M0)               r3.0<1>:f     r3.0<1;0>:f       acc1.0<1;0>:f     r33.7<0>:f       {Compacted}
(f0.1)  goto.b (8|M0)                        L18192                  L17560
L18192:
        join (8|M0)                          L18224
L18208:
(W)     mov (1|M0)               r4.1<1>:d     r6.0<0;1,0>:d
L18224:
        join (8|M0)                          L21336
L18240:
(W)     add (1|M0)               r4.3<1>:d     r4.1<0;1,0>:d     4:w               {I@2}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r4.3<0;1,0>:ud    r4.2<0;1,0>:ud   {I@1}
(f0.0)  goto (8|M0)                          L20488                  L20488
L18288:
(W)     mov (1|M0)               r4.7<1>:d     r4.1<0;1,0>:d
(W)     mov (1|M0)               a0.0<1>:ud      r7.2<0;1,0>:d    {A@1}
(W)     shr (1|M0)               r93.0<1>:d      r66.0<0;1,0>:ud    3:w
        add (8|M0)               r94.0<1>:d      r66.0<1;1,0>:d    r6.3<0;1,0>:d
(W)     add3 (1|M0)              r93.0<1>:d      r93.0<0;0>:d      r6.3<0;0>:d       128:w    {I@2}
// The first iteration's scales and rows 0..3, as before the loop for the prefix, where a full block of eight follows.
(W)     add (1|M0)               r101.1<1>:d     r4.7<0;1,0>:d     8:w                                {A@1}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r101.1<0;1,0>:ud  r4.2<0;1,0>:ud                   {A@1}
(W&f0.0) jmpi                                 L18304
(W)     shl (1|M0)               r101.0<1>:d     r4.7<0;1,0>:d     2:w                                {A@1}
(W)     add (1|M0)               r101.0<1>:d     r101.0<0;1,0>:d   268445792:d                        {I@1}
(W)     send.slm (1|M0)          r88             r101    null:0  0x0            0x0210C500    {A@1,$11}
        sync.nop                             null                             {$11.dst}
        add (8|M0)               r95.0<1>:d      r88.0<1;1,0>:d    r93.0<0;1,0>:d    {A@1}
        add (8|M0)               r96.0<1>:d      r94.0<1;1,0>:d    r88.0<0;1,0>:d
        add (8|M0)               r97.0<1>:d      r94.0<1;1,0>:d    r88.1<0;1,0>:d
        add (8|M0)               r98.0<1>:d      r94.0<1;1,0>:d    r88.2<0;1,0>:d
        add (8|M0)               r99.0<1>:d      r94.0<1;1,0>:d    r88.3<0;1,0>:d
        send.ugm (8|M0)          r100            r95     null:0  a0.0        0x22100900    {ExBSO,A@1,$3}
        send.ugm (8|M0)          r105            r96     null:0  a0.0        0x22100900    {ExBSO,A@1,$4}
        send.ugm (8|M0)          r106            r97     null:0  a0.0        0x22100900    {ExBSO,A@1,$5}
        send.ugm (8|M0)          r107            r98     null:0  a0.0        0x22100900    {ExBSO,A@1,$6}
        send.ugm (8|M0)          r108            r99     null:0  a0.0        0x22100900    {ExBSO,A@1,$7}
L18304:
// Eight rows per iteration. SIMD8 lane L reads code byte 8*subgroup+L
// from every row. The scale gather reads one byte per row. SLM supplies
// eight contiguous head weights per row in r26..29 and r124..127.
// Decode rows 4..7 into r113..120 only after rows 0..3 have accumulated.
(W)     add (1|M0)               r6.0<1>:d       r4.7<0;1,0>:d    8:w {I@1}
(W)     cmp (8|M0)               (gt)f0.0   null<1>:ud r6.0<0;1,0>:ud    r4.2<0;1,0>:ud    {I@1}
(W&f0.0) jmpi Lsingle1568
(W)     shl (1|M0)               r91.0<1>:d      r4.7<0;1,0>:d    2:w    {I@1}
(W)     shl (1|M0)               r92.0<1>:d      r4.7<0;1,0>:d    5:w
(W)     add (1|M0)               r91.0<1>:d      r91.0<0;1,0>:d    268445792:d    {I@2}
(W)     add (1|M0)               r92.0<1>:d      r92.0<0;1,0>:d    8192:w    {I@2}
(W)     send.slm (1|M0)          r90             r91     null:0  0x0            0x0210C500    {A@2,$1}
(W)     add (1|M0)               r56.0<1>:d    r92.0<0;1,0>:d    128:w {I@1}
(W)     send.slm (1|M0)          r26             r92     null:0  0x0            0x0240E500    {A@1,$2}
(W)     send.slm (1|M0)          r124            r56     null:0  0x0            0x0240E500    {A@1,$10}
// The next iteration's row offsets, as in the loop for the prefix above, with its cursor and its count.
(W)     add (1|M0)               r101.1<1>:d     r4.7<0;1,0>:d     16:w                               {A@1}
(W)     add (1|M0)               r101.1<1>:d     r4.2<0;1,0>:d     -r101.1<0;1,0>:d                   {A@1}
(W)     cmp (8|M0)    (ge)f0.1   null<1>:d     r101.1<0;1,0>:d   0:w                              {A@1}
(W)     add (1|M0)               r101.0<1>:d     r91.0<0;1,0>:d    32:w                               {A@1}
(W&~f0.1) mov (1|M0)             r101.0<1>:d     r91.0<0;1,0>:d
(W)     send.slm (1|M0)          r88             r101    null:0  0x0            0x0210C500    {A@1,$11}
        sync.nop                             null                             {$1.dst}
        add (8|M0)               r46.0<1>:d      r94.0<1;1,0>:d    r90.4<0;1,0>:d    {A@1}
        add (8|M0)               r47.0<1>:d      r94.0<1;1,0>:d    r90.5<0;1,0>:d    {I@1}
        send.ugm (8|M0)          r85            r46     null:0  a0.0        0x22100900    {ExBSO,A@1,$12}
        add (8|M0)               r48.0<1>:d      r94.0<1;1,0>:d    r90.6<0;1,0>:d    {I@1}
        send.ugm (8|M0)          r86            r47     null:0  a0.0        0x22100900    {ExBSO,A@1,$13}
        add (8|M0)               r49.0<1>:d      r94.0<1;1,0>:d    r90.7<0;1,0>:d    {I@1}
        send.ugm (8|M0)          r87            r48     null:0  a0.0        0x22100900    {ExBSO,A@1,$14}
        send.ugm (8|M0)          r89            r49     null:0  a0.0        0x22100900    {ExBSO,A@1,$15}
        mov (8|M0)               r109.0<1>:d     r100.0<4;1,0>:ub    {$3.dst}
        mov (8|M0)               r110.0<1>:f     r100.0<4;1,0>:ub
        shl (8|M0)               r111.0<1>:d     r109.0<1;1,0>:d    20:w    {I@1}
        cmp (8|M0)               (gt)f0.1   null<1>:d r109.0<1;1,0>:d    7:w    {I@1}
        add (8|M0)               r111.0<1>:d     r111.0<1;1,0>:d    1006632960:d    {I@2}
        mul (8|M0)               r110.0<1>:f     r110.0<1;1,0>:f    1.953125e-03:f    {F@1}
        cmp (8|M0)               (eq)f1.1   null<1>:d r109.0<1;1,0>:d    127:w
(f0.1)  sel (8|M0)               r32.0<1>:f      r111.0<1;1,0>:f    r110.0<1;1,0>:f    {A@1}
(f1.1)  mov (8|M0)               r32.0<1>:ud     0x7FFFFFFF:ud    {F@1}
        mov (8|M0)               r105.0<1>:d     r105.0<4;1,0>:ub    {$4.dst}
        mov (8|M0)               r106.0<1>:d     r106.0<4;1,0>:ub    {$5.dst}
        shl (8|M0)               r113.0<1>:d     r105.0<1;1,0>:d    22:w    {I@2}
        shl (8|M0)               r115.0<1>:d     r106.0<1;1,0>:d    22:w    {I@2}
        shl (8|M0)               r121.0<1>:d     r105.0<1;1,0>:d    28:w
        shl (8|M0)               r109.0<1>:d     r106.0<1;1,0>:d    28:w
        shr (8|M0)               r122.0<1>:d     r105.0<1;1,0>:ud    4:w
        shr (8|M0)               r110.0<1>:d     r106.0<1;1,0>:ud    4:w    {F@1}
        bfn.0xE0 (8|M0)          r113.0<1>:ud    r113.0<1;0>:ud     r121.0<1;0>:ud     r4.0<0>:ud    {I@4}
        bfn.0xE0 (8|M0)          r115.0<1>:ud    r115.0<1;0>:ud     r109.0<1;0>:ud     r4.0<0>:ud    {I@4}
        shl (8|M0)               r114.0<1>:d     r122.0<1;1,0>:d    22:w    {I@4}
        shl (8|M0)               r116.0<1>:d     r110.0<1;1,0>:d    22:w    {I@4}
        shl (8|M0)               r123.0<1>:d     r122.0<1;1,0>:d    28:w
        shl (8|M0)               r111.0<1>:d     r110.0<1;1,0>:d    28:w
        mul (8|M0)               r113.0<1>:f     r113.0<1;1,0>:f    8.507059e+37:f    {I@6}
        mul (8|M0)               r115.0<1>:f     r115.0<1;1,0>:f    8.507059e+37:f    {I@5}
        bfn.0xE0 (8|M0)          r114.0<1>:ud    r114.0<1;0>:ud     r123.0<1;0>:ud     r4.0<0>:ud    {I@2}
        bfn.0xE0 (8|M0)          r116.0<1>:ud    r116.0<1;0>:ud     r111.0<1;0>:ud     r4.0<0>:ud    {I@2}
        mul (8|M0)               r114.0<1>:f     r114.0<1;1,0>:f    8.507059e+37:f    {I@2}
        mul (8|M0)               r116.0<1>:f     r116.0<1;1,0>:f    8.507059e+37:f    {I@1}
        mul (8|M0)               r113.0<1>:f     r113.0<1;1,0>:f    r32.0<0;1,0>:f     {F@4}
        mul (8|M0)               r115.0<1>:f     r115.0<1;1,0>:f    r32.1<0;1,0>:f     {F@4}
        mul (8|M0)               r114.0<1>:f     r114.0<1;1,0>:f    r32.0<0;1,0>:f     {F@4}
        mul (8|M0)               r116.0<1>:f     r116.0<1;1,0>:f    r32.1<0;1,0>:f     {F@4}
        mov (8|M0)               r107.0<1>:d     r107.0<4;1,0>:ub    {$6.dst}
        mov (8|M0)               r108.0<1>:d     r108.0<4;1,0>:ub    {$7.dst}
        shl (8|M0)               r117.0<1>:d     r107.0<1;1,0>:d    22:w    {I@2}
        shl (8|M0)               r119.0<1>:d     r108.0<1;1,0>:d    22:w    {I@2}
        shl (8|M0)               r121.0<1>:d     r107.0<1;1,0>:d    28:w
        shl (8|M0)               r109.0<1>:d     r108.0<1;1,0>:d    28:w
        shr (8|M0)               r122.0<1>:d     r107.0<1;1,0>:ud    4:w
        shr (8|M0)               r110.0<1>:d     r108.0<1;1,0>:ud    4:w
        bfn.0xE0 (8|M0)          r117.0<1>:ud    r117.0<1;0>:ud     r121.0<1;0>:ud     r4.0<0>:ud    {I@4}
        bfn.0xE0 (8|M0)          r119.0<1>:ud    r119.0<1;0>:ud     r109.0<1;0>:ud     r4.0<0>:ud    {I@4}
        shl (8|M0)               r118.0<1>:d     r122.0<1;1,0>:d    22:w    {I@4}
        shl (8|M0)               r120.0<1>:d     r110.0<1;1,0>:d    22:w    {I@4}
        shl (8|M0)               r123.0<1>:d     r122.0<1;1,0>:d    28:w
        shl (8|M0)               r111.0<1>:d     r110.0<1;1,0>:d    28:w
        mul (8|M0)               r117.0<1>:f     r117.0<1;1,0>:f    8.507059e+37:f    {I@6}
        mul (8|M0)               r119.0<1>:f     r119.0<1;1,0>:f    8.507059e+37:f    {I@5}
        bfn.0xE0 (8|M0)          r118.0<1>:ud    r118.0<1;0>:ud     r123.0<1;0>:ud     r4.0<0>:ud    {I@2}
        bfn.0xE0 (8|M0)          r120.0<1>:ud    r120.0<1;0>:ud     r111.0<1;0>:ud     r4.0<0>:ud    {I@2}
        mul (8|M0)               r118.0<1>:f     r118.0<1;1,0>:f    8.507059e+37:f    {I@2}
        mul (8|M0)               r120.0<1>:f     r120.0<1;1,0>:f    8.507059e+37:f    {I@1}
        mul (8|M0)               r117.0<1>:f     r117.0<1;1,0>:f    r32.2<0;1,0>:f     {F@4}
        mul (8|M0)               r119.0<1>:f     r119.0<1;1,0>:f    r32.3<0;1,0>:f     {F@4}
        mul (8|M0)               r118.0<1>:f     r118.0<1;1,0>:f    r32.2<0;1,0>:f     {F@4}
        mul (8|M0)               r120.0<1>:f     r120.0<1;1,0>:f    r32.3<0;1,0>:f     {F@4}
// The scales and rows 0..3 are decoded, so their registers take the next iteration's, which are then under way while
// this one adds its eight rows. Sent only where the loop comes round to another full block: nothing is in flight behind it.
(W)     cmp (8|M0)    (ge)f0.1   null<1>:d     r101.1<0;1,0>:d   0:w                              {A@1}
        sync.nop                             null                             {$11.dst}
        add (8|M0)               r95.0<1>:d      r88.0<1;1,0>:d    r93.0<0;1,0>:d    {A@1}
        add (8|M0)               r96.0<1>:d      r94.0<1;1,0>:d    r88.0<0;1,0>:d
        add (8|M0)               r97.0<1>:d      r94.0<1;1,0>:d    r88.1<0;1,0>:d
        add (8|M0)               r98.0<1>:d      r94.0<1;1,0>:d    r88.2<0;1,0>:d
        add (8|M0)               r99.0<1>:d      r94.0<1;1,0>:d    r88.3<0;1,0>:d
(f0.1)  send.ugm (8|M0)          r100            r95     null:0  a0.0        0x22100900    {ExBSO,A@1,$3}
(f0.1)  send.ugm (8|M0)          r105            r96     null:0  a0.0        0x22100900    {ExBSO,A@1,$4}
(f0.1)  send.ugm (8|M0)          r106            r97     null:0  a0.0        0x22100900    {ExBSO,A@1,$5}
(f0.1)  send.ugm (8|M0)          r107            r98     null:0  a0.0        0x22100900    {ExBSO,A@1,$6}
(f0.1)  send.ugm (8|M0)          r108            r99     null:0  a0.0        0x22100900    {ExBSO,A@1,$7}
        sync.nop                             null                             {F@1}
        sync.nop                             null                             {$2.dst}
        mad (8|M0)               r44.0<1>:f      r44.0<1;0>:f    r113.0<1;0>:f    r26.0<0>:f    {Compacted}
        mad (8|M0)               r42.0<1>:f      r42.0<1;0>:f    r113.0<1;0>:f    r26.1<0>:f    {Compacted}
        mad (8|M0)               r40.0<1>:f      r40.0<1;0>:f    r113.0<1;0>:f    r26.2<0>:f    {Compacted}
        mad (8|M0)               r38.0<1>:f      r38.0<1;0>:f    r113.0<1;0>:f    r26.3<0>:f    {Compacted}
        mad (8|M0)               r36.0<1>:f      r36.0<1;0>:f    r113.0<1;0>:f    r26.4<0>:f    {Compacted}
        mad (8|M0)               r34.0<1>:f      r34.0<1;0>:f    r113.0<1;0>:f    r26.5<0>:f    {Compacted}
        mad (8|M0)               r8.0<1>:f       r8.0<1;0>:f    r113.0<1;0>:f    r26.6<0>:f    {Compacted}
        mad (8|M0)               r2.0<1>:f       r2.0<1;0>:f    r113.0<1;0>:f    r26.7<0>:f    {Compacted}
        mad (8|M0)               r45.0<1>:f      r45.0<1;0>:f    r114.0<1;0>:f    r26.0<0>:f    {Compacted}
        mad (8|M0)               r43.0<1>:f      r43.0<1;0>:f    r114.0<1;0>:f    r26.1<0>:f    {Compacted}
        mad (8|M0)               r41.0<1>:f      r41.0<1;0>:f    r114.0<1;0>:f    r26.2<0>:f    {Compacted}
        mad (8|M0)               r39.0<1>:f      r39.0<1;0>:f    r114.0<1;0>:f    r26.3<0>:f    {Compacted}
        mad (8|M0)               r37.0<1>:f      r37.0<1;0>:f    r114.0<1;0>:f    r26.4<0>:f    {Compacted}
        mad (8|M0)               r35.0<1>:f      r35.0<1;0>:f    r114.0<1;0>:f    r26.5<0>:f    {Compacted}
        mad (8|M0)               r9.0<1>:f       r9.0<1;0>:f    r114.0<1;0>:f    r26.6<0>:f    {Compacted}
        mad (8|M0)               r3.0<1>:f       r3.0<1;0>:f    r114.0<1;0>:f    r26.7<0>:f    {Compacted}
        mad (8|M0)               r44.0<1>:f      r44.0<1;0>:f    r115.0<1;0>:f    r27.0<0>:f    {Compacted}
        mad (8|M0)               r42.0<1>:f      r42.0<1;0>:f    r115.0<1;0>:f    r27.1<0>:f    {Compacted}
        mad (8|M0)               r40.0<1>:f      r40.0<1;0>:f    r115.0<1;0>:f    r27.2<0>:f    {Compacted}
        mad (8|M0)               r38.0<1>:f      r38.0<1;0>:f    r115.0<1;0>:f    r27.3<0>:f    {Compacted}
        mad (8|M0)               r36.0<1>:f      r36.0<1;0>:f    r115.0<1;0>:f    r27.4<0>:f    {Compacted}
        mad (8|M0)               r34.0<1>:f      r34.0<1;0>:f    r115.0<1;0>:f    r27.5<0>:f    {Compacted}
        mad (8|M0)               r8.0<1>:f       r8.0<1;0>:f    r115.0<1;0>:f    r27.6<0>:f    {Compacted}
        mad (8|M0)               r2.0<1>:f       r2.0<1;0>:f    r115.0<1;0>:f    r27.7<0>:f    {Compacted}
        mad (8|M0)               r45.0<1>:f      r45.0<1;0>:f    r116.0<1;0>:f    r27.0<0>:f    {Compacted}
        mad (8|M0)               r43.0<1>:f      r43.0<1;0>:f    r116.0<1;0>:f    r27.1<0>:f    {Compacted}
        mad (8|M0)               r41.0<1>:f      r41.0<1;0>:f    r116.0<1;0>:f    r27.2<0>:f    {Compacted}
        mad (8|M0)               r39.0<1>:f      r39.0<1;0>:f    r116.0<1;0>:f    r27.3<0>:f    {Compacted}
        mad (8|M0)               r37.0<1>:f      r37.0<1;0>:f    r116.0<1;0>:f    r27.4<0>:f    {Compacted}
        mad (8|M0)               r35.0<1>:f      r35.0<1;0>:f    r116.0<1;0>:f    r27.5<0>:f    {Compacted}
        mad (8|M0)               r9.0<1>:f       r9.0<1;0>:f    r116.0<1;0>:f    r27.6<0>:f    {Compacted}
        mad (8|M0)               r3.0<1>:f       r3.0<1;0>:f    r116.0<1;0>:f    r27.7<0>:f    {Compacted}
        mad (8|M0)               r44.0<1>:f      r44.0<1;0>:f    r117.0<1;0>:f    r28.0<0>:f    {Compacted}
        mad (8|M0)               r42.0<1>:f      r42.0<1;0>:f    r117.0<1;0>:f    r28.1<0>:f    {Compacted}
        mad (8|M0)               r40.0<1>:f      r40.0<1;0>:f    r117.0<1;0>:f    r28.2<0>:f    {Compacted}
        mad (8|M0)               r38.0<1>:f      r38.0<1;0>:f    r117.0<1;0>:f    r28.3<0>:f    {Compacted}
        mad (8|M0)               r36.0<1>:f      r36.0<1;0>:f    r117.0<1;0>:f    r28.4<0>:f    {Compacted}
        mad (8|M0)               r34.0<1>:f      r34.0<1;0>:f    r117.0<1;0>:f    r28.5<0>:f    {Compacted}
        mad (8|M0)               r8.0<1>:f       r8.0<1;0>:f    r117.0<1;0>:f    r28.6<0>:f    {Compacted}
        mad (8|M0)               r2.0<1>:f       r2.0<1;0>:f    r117.0<1;0>:f    r28.7<0>:f    {Compacted}
        mad (8|M0)               r45.0<1>:f      r45.0<1;0>:f    r118.0<1;0>:f    r28.0<0>:f    {Compacted}
        mad (8|M0)               r43.0<1>:f      r43.0<1;0>:f    r118.0<1;0>:f    r28.1<0>:f    {Compacted}
        mad (8|M0)               r41.0<1>:f      r41.0<1;0>:f    r118.0<1;0>:f    r28.2<0>:f    {Compacted}
        mad (8|M0)               r39.0<1>:f      r39.0<1;0>:f    r118.0<1;0>:f    r28.3<0>:f    {Compacted}
        mad (8|M0)               r37.0<1>:f      r37.0<1;0>:f    r118.0<1;0>:f    r28.4<0>:f    {Compacted}
        mad (8|M0)               r35.0<1>:f      r35.0<1;0>:f    r118.0<1;0>:f    r28.5<0>:f    {Compacted}
        mad (8|M0)               r9.0<1>:f       r9.0<1;0>:f    r118.0<1;0>:f    r28.6<0>:f    {Compacted}
        mad (8|M0)               r3.0<1>:f       r3.0<1;0>:f    r118.0<1;0>:f    r28.7<0>:f    {Compacted}
        mad (8|M0)               r44.0<1>:f      r44.0<1;0>:f    r119.0<1;0>:f    r29.0<0>:f    {F@1}
        mad (8|M0)               r42.0<1>:f      r42.0<1;0>:f    r119.0<1;0>:f    r29.1<0>:f    {Compacted}
        mad (8|M0)               r40.0<1>:f      r40.0<1;0>:f    r119.0<1;0>:f    r29.2<0>:f    {Compacted}
        mad (8|M0)               r38.0<1>:f      r38.0<1;0>:f    r119.0<1;0>:f    r29.3<0>:f    {Compacted}
        mad (8|M0)               r36.0<1>:f      r36.0<1;0>:f    r119.0<1;0>:f    r29.4<0>:f    {Compacted}
        mad (8|M0)               r34.0<1>:f      r34.0<1;0>:f    r119.0<1;0>:f    r29.5<0>:f    {Compacted}
        mad (8|M0)               r8.0<1>:f       r8.0<1;0>:f    r119.0<1;0>:f    r29.6<0>:f    {Compacted}
        mad (8|M0)               r2.0<1>:f       r2.0<1;0>:f    r119.0<1;0>:f    r29.7<0>:f    {Compacted}
        mad (8|M0)               r45.0<1>:f      r45.0<1;0>:f    r120.0<1;0>:f    r29.0<0>:f    {F@1}
        mad (8|M0)               r43.0<1>:f      r43.0<1;0>:f    r120.0<1;0>:f    r29.1<0>:f    {Compacted}
        mad (8|M0)               r41.0<1>:f      r41.0<1;0>:f    r120.0<1;0>:f    r29.2<0>:f    {Compacted}
        mad (8|M0)               r39.0<1>:f      r39.0<1;0>:f    r120.0<1;0>:f    r29.3<0>:f    {Compacted}
        mad (8|M0)               r37.0<1>:f      r37.0<1;0>:f    r120.0<1;0>:f    r29.4<0>:f    {Compacted}
        mad (8|M0)               r35.0<1>:f      r35.0<1;0>:f    r120.0<1;0>:f    r29.5<0>:f    {Compacted}
        mad (8|M0)               r9.0<1>:f       r9.0<1;0>:f    r120.0<1;0>:f    r29.6<0>:f    {Compacted}
        mad (8|M0)               r3.0<1>:f       r3.0<1;0>:f    r120.0<1;0>:f    r29.7<0>:f    {Compacted}
        mov (8|M0)               r85.0<1>:d     r85.0<4;1,0>:ub    {$12.dst}
        mov (8|M0)               r86.0<1>:d     r86.0<4;1,0>:ub    {$13.dst}
        shl (8|M0)               r113.0<1>:d     r85.0<1;1,0>:d    22:w    {I@2}
        shl (8|M0)               r115.0<1>:d     r86.0<1;1,0>:d    22:w    {I@2}
        shl (8|M0)               r121.0<1>:d     r85.0<1;1,0>:d    28:w
        shl (8|M0)               r109.0<1>:d     r86.0<1;1,0>:d    28:w
        shr (8|M0)               r122.0<1>:d     r85.0<1;1,0>:ud    4:w
        shr (8|M0)               r110.0<1>:d     r86.0<1;1,0>:ud    4:w
        bfn.0xE0 (8|M0)          r113.0<1>:ud    r113.0<1;0>:ud     r121.0<1;0>:ud     r4.0<0>:ud    {I@4}
        bfn.0xE0 (8|M0)          r115.0<1>:ud    r115.0<1;0>:ud     r109.0<1;0>:ud     r4.0<0>:ud    {I@4}
        shl (8|M0)               r114.0<1>:d     r122.0<1;1,0>:d    22:w    {I@4}
        shl (8|M0)               r116.0<1>:d     r110.0<1;1,0>:d    22:w    {I@4}
        shl (8|M0)               r123.0<1>:d     r122.0<1;1,0>:d    28:w
        shl (8|M0)               r111.0<1>:d     r110.0<1;1,0>:d    28:w
        mul (8|M0)               r113.0<1>:f     r113.0<1;1,0>:f    8.507059e+37:f    {I@6}
        mul (8|M0)               r115.0<1>:f     r115.0<1;1,0>:f    8.507059e+37:f    {I@5}
        bfn.0xE0 (8|M0)          r114.0<1>:ud    r114.0<1;0>:ud     r123.0<1;0>:ud     r4.0<0>:ud    {I@2}
        bfn.0xE0 (8|M0)          r116.0<1>:ud    r116.0<1;0>:ud     r111.0<1;0>:ud     r4.0<0>:ud    {I@2}
        mul (8|M0)               r114.0<1>:f     r114.0<1;1,0>:f    8.507059e+37:f    {I@2}
        mul (8|M0)               r116.0<1>:f     r116.0<1;1,0>:f    8.507059e+37:f    {I@1}
        mul (8|M0)               r113.0<1>:f     r113.0<1;1,0>:f    r32.4<0;1,0>:f     {F@4}
        mul (8|M0)               r115.0<1>:f     r115.0<1;1,0>:f    r32.5<0;1,0>:f     {F@4}
        mul (8|M0)               r114.0<1>:f     r114.0<1;1,0>:f    r32.4<0;1,0>:f     {F@4}
        mul (8|M0)               r116.0<1>:f     r116.0<1;1,0>:f    r32.5<0;1,0>:f     {F@4}
        mov (8|M0)               r87.0<1>:d     r87.0<4;1,0>:ub    {$14.dst}
        mov (8|M0)               r89.0<1>:d     r89.0<4;1,0>:ub    {$15.dst}
        shl (8|M0)               r117.0<1>:d     r87.0<1;1,0>:d    22:w    {I@2}
        shl (8|M0)               r119.0<1>:d     r89.0<1;1,0>:d    22:w    {I@2}
        shl (8|M0)               r121.0<1>:d     r87.0<1;1,0>:d    28:w
        shl (8|M0)               r109.0<1>:d     r89.0<1;1,0>:d    28:w
        shr (8|M0)               r122.0<1>:d     r87.0<1;1,0>:ud    4:w
        shr (8|M0)               r110.0<1>:d     r89.0<1;1,0>:ud    4:w
        bfn.0xE0 (8|M0)          r117.0<1>:ud    r117.0<1;0>:ud     r121.0<1;0>:ud     r4.0<0>:ud    {I@4}
        bfn.0xE0 (8|M0)          r119.0<1>:ud    r119.0<1;0>:ud     r109.0<1;0>:ud     r4.0<0>:ud    {I@4}
        shl (8|M0)               r118.0<1>:d     r122.0<1;1,0>:d    22:w    {I@4}
        shl (8|M0)               r120.0<1>:d     r110.0<1;1,0>:d    22:w    {I@4}
        shl (8|M0)               r123.0<1>:d     r122.0<1;1,0>:d    28:w
        shl (8|M0)               r111.0<1>:d     r110.0<1;1,0>:d    28:w
        mul (8|M0)               r117.0<1>:f     r117.0<1;1,0>:f    8.507059e+37:f    {I@6}
        mul (8|M0)               r119.0<1>:f     r119.0<1;1,0>:f    8.507059e+37:f    {I@5}
        bfn.0xE0 (8|M0)          r118.0<1>:ud    r118.0<1;0>:ud     r123.0<1;0>:ud     r4.0<0>:ud    {I@2}
        bfn.0xE0 (8|M0)          r120.0<1>:ud    r120.0<1;0>:ud     r111.0<1;0>:ud     r4.0<0>:ud    {I@2}
        mul (8|M0)               r118.0<1>:f     r118.0<1;1,0>:f    8.507059e+37:f    {I@2}
        mul (8|M0)               r120.0<1>:f     r120.0<1;1,0>:f    8.507059e+37:f    {I@1}
        mul (8|M0)               r117.0<1>:f     r117.0<1;1,0>:f    r32.6<0;1,0>:f     {F@4}
        mul (8|M0)               r119.0<1>:f     r119.0<1;1,0>:f    r32.7<0;1,0>:f     {F@4}
        mul (8|M0)               r118.0<1>:f     r118.0<1;1,0>:f    r32.6<0;1,0>:f     {F@4}
        mul (8|M0)               r120.0<1>:f     r120.0<1;1,0>:f    r32.7<0;1,0>:f     {F@4}
        sync.nop                             null                             {F@1}
        sync.nop                             null                             {$10.dst}
        mad (8|M0)               r44.0<1>:f      r44.0<1;0>:f    r113.0<1;0>:f    r124.0<0>:f    {Compacted}
        mad (8|M0)               r42.0<1>:f      r42.0<1;0>:f    r113.0<1;0>:f    r124.1<0>:f    {Compacted}
        mad (8|M0)               r40.0<1>:f      r40.0<1;0>:f    r113.0<1;0>:f    r124.2<0>:f    {Compacted}
        mad (8|M0)               r38.0<1>:f      r38.0<1;0>:f    r113.0<1;0>:f    r124.3<0>:f    {Compacted}
        mad (8|M0)               r36.0<1>:f      r36.0<1;0>:f    r113.0<1;0>:f    r124.4<0>:f    {Compacted}
        mad (8|M0)               r34.0<1>:f      r34.0<1;0>:f    r113.0<1;0>:f    r124.5<0>:f    {Compacted}
        mad (8|M0)               r8.0<1>:f       r8.0<1;0>:f    r113.0<1;0>:f    r124.6<0>:f    {Compacted}
        mad (8|M0)               r2.0<1>:f       r2.0<1;0>:f    r113.0<1;0>:f    r124.7<0>:f    {Compacted}
        mad (8|M0)               r45.0<1>:f      r45.0<1;0>:f    r114.0<1;0>:f    r124.0<0>:f    {Compacted}
        mad (8|M0)               r43.0<1>:f      r43.0<1;0>:f    r114.0<1;0>:f    r124.1<0>:f    {Compacted}
        mad (8|M0)               r41.0<1>:f      r41.0<1;0>:f    r114.0<1;0>:f    r124.2<0>:f    {Compacted}
        mad (8|M0)               r39.0<1>:f      r39.0<1;0>:f    r114.0<1;0>:f    r124.3<0>:f    {Compacted}
        mad (8|M0)               r37.0<1>:f      r37.0<1;0>:f    r114.0<1;0>:f    r124.4<0>:f    {Compacted}
        mad (8|M0)               r35.0<1>:f      r35.0<1;0>:f    r114.0<1;0>:f    r124.5<0>:f    {Compacted}
        mad (8|M0)               r9.0<1>:f       r9.0<1;0>:f    r114.0<1;0>:f    r124.6<0>:f    {Compacted}
        mad (8|M0)               r3.0<1>:f       r3.0<1;0>:f    r114.0<1;0>:f    r124.7<0>:f    {Compacted}
        mad (8|M0)               r44.0<1>:f      r44.0<1;0>:f    r115.0<1;0>:f    r125.0<0>:f    {Compacted}
        mad (8|M0)               r42.0<1>:f      r42.0<1;0>:f    r115.0<1;0>:f    r125.1<0>:f    {Compacted}
        mad (8|M0)               r40.0<1>:f      r40.0<1;0>:f    r115.0<1;0>:f    r125.2<0>:f    {Compacted}
        mad (8|M0)               r38.0<1>:f      r38.0<1;0>:f    r115.0<1;0>:f    r125.3<0>:f    {Compacted}
        mad (8|M0)               r36.0<1>:f      r36.0<1;0>:f    r115.0<1;0>:f    r125.4<0>:f    {Compacted}
        mad (8|M0)               r34.0<1>:f      r34.0<1;0>:f    r115.0<1;0>:f    r125.5<0>:f    {Compacted}
        mad (8|M0)               r8.0<1>:f       r8.0<1;0>:f    r115.0<1;0>:f    r125.6<0>:f    {Compacted}
        mad (8|M0)               r2.0<1>:f       r2.0<1;0>:f    r115.0<1;0>:f    r125.7<0>:f    {Compacted}
        mad (8|M0)               r45.0<1>:f      r45.0<1;0>:f    r116.0<1;0>:f    r125.0<0>:f    {Compacted}
        mad (8|M0)               r43.0<1>:f      r43.0<1;0>:f    r116.0<1;0>:f    r125.1<0>:f    {Compacted}
        mad (8|M0)               r41.0<1>:f      r41.0<1;0>:f    r116.0<1;0>:f    r125.2<0>:f    {Compacted}
        mad (8|M0)               r39.0<1>:f      r39.0<1;0>:f    r116.0<1;0>:f    r125.3<0>:f    {Compacted}
        mad (8|M0)               r37.0<1>:f      r37.0<1;0>:f    r116.0<1;0>:f    r125.4<0>:f    {Compacted}
        mad (8|M0)               r35.0<1>:f      r35.0<1;0>:f    r116.0<1;0>:f    r125.5<0>:f    {Compacted}
        mad (8|M0)               r9.0<1>:f       r9.0<1;0>:f    r116.0<1;0>:f    r125.6<0>:f    {Compacted}
        mad (8|M0)               r3.0<1>:f       r3.0<1;0>:f    r116.0<1;0>:f    r125.7<0>:f    {Compacted}
        mad (8|M0)               r44.0<1>:f      r44.0<1;0>:f    r117.0<1;0>:f    r126.0<0>:f    {Compacted}
        mad (8|M0)               r42.0<1>:f      r42.0<1;0>:f    r117.0<1;0>:f    r126.1<0>:f    {Compacted}
        mad (8|M0)               r40.0<1>:f      r40.0<1;0>:f    r117.0<1;0>:f    r126.2<0>:f    {Compacted}
        mad (8|M0)               r38.0<1>:f      r38.0<1;0>:f    r117.0<1;0>:f    r126.3<0>:f    {Compacted}
        mad (8|M0)               r36.0<1>:f      r36.0<1;0>:f    r117.0<1;0>:f    r126.4<0>:f    {Compacted}
        mad (8|M0)               r34.0<1>:f      r34.0<1;0>:f    r117.0<1;0>:f    r126.5<0>:f    {Compacted}
        mad (8|M0)               r8.0<1>:f       r8.0<1;0>:f    r117.0<1;0>:f    r126.6<0>:f    {Compacted}
        mad (8|M0)               r2.0<1>:f       r2.0<1;0>:f    r117.0<1;0>:f    r126.7<0>:f    {Compacted}
        mad (8|M0)               r45.0<1>:f      r45.0<1;0>:f    r118.0<1;0>:f    r126.0<0>:f    {Compacted}
        mad (8|M0)               r43.0<1>:f      r43.0<1;0>:f    r118.0<1;0>:f    r126.1<0>:f    {Compacted}
        mad (8|M0)               r41.0<1>:f      r41.0<1;0>:f    r118.0<1;0>:f    r126.2<0>:f    {Compacted}
        mad (8|M0)               r39.0<1>:f      r39.0<1;0>:f    r118.0<1;0>:f    r126.3<0>:f    {Compacted}
        mad (8|M0)               r37.0<1>:f      r37.0<1;0>:f    r118.0<1;0>:f    r126.4<0>:f    {Compacted}
        mad (8|M0)               r35.0<1>:f      r35.0<1;0>:f    r118.0<1;0>:f    r126.5<0>:f    {Compacted}
        mad (8|M0)               r9.0<1>:f       r9.0<1;0>:f    r118.0<1;0>:f    r126.6<0>:f    {Compacted}
        mad (8|M0)               r3.0<1>:f       r3.0<1;0>:f    r118.0<1;0>:f    r126.7<0>:f    {Compacted}
        mad (8|M0)               r44.0<1>:f      r44.0<1;0>:f    r119.0<1;0>:f    r127.0<0>:f    {F@1}
        mad (8|M0)               r42.0<1>:f      r42.0<1;0>:f    r119.0<1;0>:f    r127.1<0>:f    {Compacted}
        mad (8|M0)               r40.0<1>:f      r40.0<1;0>:f    r119.0<1;0>:f    r127.2<0>:f    {Compacted}
        mad (8|M0)               r38.0<1>:f      r38.0<1;0>:f    r119.0<1;0>:f    r127.3<0>:f    {Compacted}
        mad (8|M0)               r36.0<1>:f      r36.0<1;0>:f    r119.0<1;0>:f    r127.4<0>:f    {Compacted}
        mad (8|M0)               r34.0<1>:f      r34.0<1;0>:f    r119.0<1;0>:f    r127.5<0>:f    {Compacted}
        mad (8|M0)               r8.0<1>:f       r8.0<1;0>:f    r119.0<1;0>:f    r127.6<0>:f    {Compacted}
        mad (8|M0)               r2.0<1>:f       r2.0<1;0>:f    r119.0<1;0>:f    r127.7<0>:f    {Compacted}
        mad (8|M0)               r45.0<1>:f      r45.0<1;0>:f    r120.0<1;0>:f    r127.0<0>:f    {F@1}
        mad (8|M0)               r43.0<1>:f      r43.0<1;0>:f    r120.0<1;0>:f    r127.1<0>:f    {Compacted}
        mad (8|M0)               r41.0<1>:f      r41.0<1;0>:f    r120.0<1;0>:f    r127.2<0>:f    {Compacted}
        mad (8|M0)               r39.0<1>:f      r39.0<1;0>:f    r120.0<1;0>:f    r127.3<0>:f    {Compacted}
        mad (8|M0)               r37.0<1>:f      r37.0<1;0>:f    r120.0<1;0>:f    r127.4<0>:f    {Compacted}
        mad (8|M0)               r35.0<1>:f      r35.0<1;0>:f    r120.0<1;0>:f    r127.5<0>:f    {Compacted}
        mad (8|M0)               r9.0<1>:f       r9.0<1;0>:f    r120.0<1;0>:f    r127.6<0>:f    {Compacted}
        mad (8|M0)               r3.0<1>:f       r3.0<1;0>:f    r120.0<1;0>:f    r127.7<0>:f    {Compacted}
(W)     add (1|M0)               r6.0<1>:d       r4.7<0;1,0>:d    12:w
(W)     cmp (8|M0)               (gt)f0.0   null<1>:ud r6.0<0;1,0>:ud    r4.2<0;1,0>:ud    {I@1}
(W)     add (1|M0)               r6.0<1>:d       r4.7<0;1,0>:d    8:w
(W)     mov (1|M0)               r4.3<1>:d       r6.0<0;1,0>:d    {I@1}
        sync.nop                             null                             {F@1}
(W) jmpi Lend1568
Lsingle1568:
// Four rows in flight. SIMD8 lane L reads code byte 8*subgroup+L.
// All lanes use the same scale within a row. Gather the four scale
// addresses together, repeating lanes 0..3 so the gather stays in bounds.
// SLM has eight contiguous head coefficients per row, one GRF per row.
(W)     shl (1|M0)               r91.0<1>:d      r4.7<0;1,0>:d    2:w    {I@1}
(W)     shl (1|M0)               r92.0<1>:d      r4.7<0;1,0>:d    5:w
(W)     add (1|M0)               r91.0<1>:d      r91.0<0;1,0>:d    268445792:d    {I@2}
(W)     add (1|M0)               r92.0<1>:d      r92.0<0;1,0>:d    8192:w    {I@2}
(W)     send.slm (1|M0)          r90             r91     null:0  0x0            0x0210B500    {A@2,$1}
(W)     send.slm (1|M0)          r26             r92     null:0  0x0            0x0240E500    {A@1,$2}
        sync.nop                             null                             {$1.dst}
        add (8|M0)               r95.0<1>:d      r90.0<0;4,1>:d    r93.0<0;1,0>:d    {I@1}
        add (8|M0)               r96.0<1>:d      r94.0<1;1,0>:d    r90.0<0;1,0>:d    {I@1}
        send.ugm (8|M0)          r100            r95     null:0  a0.0        0x22100900    {ExBSO,A@1,$3}
        add (8|M0)               r97.0<1>:d      r94.0<1;1,0>:d    r90.1<0;1,0>:d    {I@1}
        send.ugm (8|M0)          r105            r96     null:0  a0.0        0x22100900    {ExBSO,A@1,$4}
        add (8|M0)               r98.0<1>:d      r94.0<1;1,0>:d    r90.2<0;1,0>:d    {I@1}
        send.ugm (8|M0)          r106            r97     null:0  a0.0        0x22100900    {ExBSO,A@1,$5}
        add (8|M0)               r99.0<1>:d      r94.0<1;1,0>:d    r90.3<0;1,0>:d    {I@1}
        send.ugm (8|M0)          r107            r98     null:0  a0.0        0x22100900    {ExBSO,A@1,$6}
        send.ugm (8|M0)          r108            r99     null:0  a0.0        0x22100900    {ExBSO,A@1,$7}
        mov (8|M0)               r109.0<1>:d     r100.0<4;1,0>:ub    {$3.dst}
        mov (8|M0)               r110.0<1>:f     r100.0<4;1,0>:ub
        shl (8|M0)               r111.0<1>:d     r109.0<1;1,0>:d    20:w    {I@1}
        cmp (8|M0)               (gt)f0.1   null<1>:d r109.0<1;1,0>:d    7:w    {I@1}
        add (8|M0)               r111.0<1>:d     r111.0<1;1,0>:d    1006632960:d    {I@2}
        mul (8|M0)               r110.0<1>:f     r110.0<1;1,0>:f    1.953125e-03:f    {F@1}
        cmp (8|M0)               (eq)f1.1   null<1>:d r109.0<1;1,0>:d    127:w
(f0.1)  sel (8|M0)               r32.0<1>:f      r111.0<1;1,0>:f    r110.0<1;1,0>:f    {A@1}
(f1.1)  mov (8|M0)               r32.0<1>:ud     0x7FFFFFFF:ud    {F@1}
        mov (8|M0)               r105.0<1>:d     r105.0<4;1,0>:ub    {$4.dst}
        mov (8|M0)               r106.0<1>:d     r106.0<4;1,0>:ub    {$5.dst}
        shl (8|M0)               r113.0<1>:d     r105.0<1;1,0>:d    22:w    {I@2}
        shl (8|M0)               r115.0<1>:d     r106.0<1;1,0>:d    22:w    {I@2}
        shl (8|M0)               r121.0<1>:d     r105.0<1;1,0>:d    28:w
        shl (8|M0)               r109.0<1>:d     r106.0<1;1,0>:d    28:w
        shr (8|M0)               r122.0<1>:d     r105.0<1;1,0>:ud    4:w
        shr (8|M0)               r110.0<1>:d     r106.0<1;1,0>:ud    4:w    {F@1}
        bfn.0xE0 (8|M0)          r113.0<1>:ud    r113.0<1;0>:ud     r121.0<1;0>:ud     r4.0<0>:ud    {I@4}
        bfn.0xE0 (8|M0)          r115.0<1>:ud    r115.0<1;0>:ud     r109.0<1;0>:ud     r4.0<0>:ud    {I@4}
        shl (8|M0)               r114.0<1>:d     r122.0<1;1,0>:d    22:w    {I@4}
        shl (8|M0)               r116.0<1>:d     r110.0<1;1,0>:d    22:w    {I@4}
        shl (8|M0)               r123.0<1>:d     r122.0<1;1,0>:d    28:w
        shl (8|M0)               r111.0<1>:d     r110.0<1;1,0>:d    28:w
        mul (8|M0)               r113.0<1>:f     r113.0<1;1,0>:f    8.507059e+37:f    {I@6}
        mul (8|M0)               r115.0<1>:f     r115.0<1;1,0>:f    8.507059e+37:f    {I@5}
        bfn.0xE0 (8|M0)          r114.0<1>:ud    r114.0<1;0>:ud     r123.0<1;0>:ud     r4.0<0>:ud    {I@2}
        bfn.0xE0 (8|M0)          r116.0<1>:ud    r116.0<1;0>:ud     r111.0<1;0>:ud     r4.0<0>:ud    {I@2}
        mul (8|M0)               r114.0<1>:f     r114.0<1;1,0>:f    8.507059e+37:f    {I@2}
        mul (8|M0)               r116.0<1>:f     r116.0<1;1,0>:f    8.507059e+37:f    {I@1}
        mul (8|M0)               r113.0<1>:f     r113.0<1;1,0>:f    r32.0<0;1,0>:f     {F@4}
        mul (8|M0)               r115.0<1>:f     r115.0<1;1,0>:f    r32.1<0;1,0>:f     {F@4}
        mul (8|M0)               r114.0<1>:f     r114.0<1;1,0>:f    r32.0<0;1,0>:f     {F@4}
        mul (8|M0)               r116.0<1>:f     r116.0<1;1,0>:f    r32.1<0;1,0>:f     {F@4}
        mov (8|M0)               r107.0<1>:d     r107.0<4;1,0>:ub    {$6.dst}
        mov (8|M0)               r108.0<1>:d     r108.0<4;1,0>:ub    {$7.dst}
        shl (8|M0)               r117.0<1>:d     r107.0<1;1,0>:d    22:w    {I@2}
        shl (8|M0)               r119.0<1>:d     r108.0<1;1,0>:d    22:w    {I@2}
        shl (8|M0)               r121.0<1>:d     r107.0<1;1,0>:d    28:w
        shl (8|M0)               r109.0<1>:d     r108.0<1;1,0>:d    28:w
        shr (8|M0)               r122.0<1>:d     r107.0<1;1,0>:ud    4:w
        shr (8|M0)               r110.0<1>:d     r108.0<1;1,0>:ud    4:w
        bfn.0xE0 (8|M0)          r117.0<1>:ud    r117.0<1;0>:ud     r121.0<1;0>:ud     r4.0<0>:ud    {I@4}
        bfn.0xE0 (8|M0)          r119.0<1>:ud    r119.0<1;0>:ud     r109.0<1;0>:ud     r4.0<0>:ud    {I@4}
        shl (8|M0)               r118.0<1>:d     r122.0<1;1,0>:d    22:w    {I@4}
        shl (8|M0)               r120.0<1>:d     r110.0<1;1,0>:d    22:w    {I@4}
        shl (8|M0)               r123.0<1>:d     r122.0<1;1,0>:d    28:w
        shl (8|M0)               r111.0<1>:d     r110.0<1;1,0>:d    28:w
        mul (8|M0)               r117.0<1>:f     r117.0<1;1,0>:f    8.507059e+37:f    {I@6}
        mul (8|M0)               r119.0<1>:f     r119.0<1;1,0>:f    8.507059e+37:f    {I@5}
        bfn.0xE0 (8|M0)          r118.0<1>:ud    r118.0<1;0>:ud     r123.0<1;0>:ud     r4.0<0>:ud    {I@2}
        bfn.0xE0 (8|M0)          r120.0<1>:ud    r120.0<1;0>:ud     r111.0<1;0>:ud     r4.0<0>:ud    {I@2}
        mul (8|M0)               r118.0<1>:f     r118.0<1;1,0>:f    8.507059e+37:f    {I@2}
        mul (8|M0)               r120.0<1>:f     r120.0<1;1,0>:f    8.507059e+37:f    {I@1}
        mul (8|M0)               r117.0<1>:f     r117.0<1;1,0>:f    r32.2<0;1,0>:f     {F@4}
        mul (8|M0)               r119.0<1>:f     r119.0<1;1,0>:f    r32.3<0;1,0>:f     {F@4}
        mul (8|M0)               r118.0<1>:f     r118.0<1;1,0>:f    r32.2<0;1,0>:f     {F@4}
        mul (8|M0)               r120.0<1>:f     r120.0<1;1,0>:f    r32.3<0;1,0>:f     {F@4}
(W)     add (1|M0)               r6.0<1>:d       r4.7<0;1,0>:d    8:w
(W)     cmp (8|M0)               (gt)f0.0   null<1>:ud r6.0<0;1,0>:ud    r4.2<0;1,0>:ud    {I@1}
(W)     add (1|M0)               r6.0<1>:d       r4.7<0;1,0>:d    4:w
(W)     mov (1|M0)               r4.3<1>:d       r6.0<0;1,0>:d    {I@1}
        sync.nop                             null                             {F@1}
        sync.nop                             null                             {$2.dst}
        mad (8|M0)               r44.0<1>:f      r44.0<1;0>:f    r113.0<1;0>:f    r26.0<0>:f    {Compacted}
        mad (8|M0)               r42.0<1>:f      r42.0<1;0>:f    r113.0<1;0>:f    r26.1<0>:f    {Compacted}
        mad (8|M0)               r40.0<1>:f      r40.0<1;0>:f    r113.0<1;0>:f    r26.2<0>:f    {Compacted}
        mad (8|M0)               r38.0<1>:f      r38.0<1;0>:f    r113.0<1;0>:f    r26.3<0>:f    {Compacted}
        mad (8|M0)               r36.0<1>:f      r36.0<1;0>:f    r113.0<1;0>:f    r26.4<0>:f    {Compacted}
        mad (8|M0)               r34.0<1>:f      r34.0<1;0>:f    r113.0<1;0>:f    r26.5<0>:f    {Compacted}
        mad (8|M0)               r8.0<1>:f       r8.0<1;0>:f    r113.0<1;0>:f    r26.6<0>:f    {Compacted}
        mad (8|M0)               r2.0<1>:f       r2.0<1;0>:f    r113.0<1;0>:f    r26.7<0>:f    {Compacted}
        mad (8|M0)               r45.0<1>:f      r45.0<1;0>:f    r114.0<1;0>:f    r26.0<0>:f    {Compacted}
        mad (8|M0)               r43.0<1>:f      r43.0<1;0>:f    r114.0<1;0>:f    r26.1<0>:f    {Compacted}
        mad (8|M0)               r41.0<1>:f      r41.0<1;0>:f    r114.0<1;0>:f    r26.2<0>:f    {Compacted}
        mad (8|M0)               r39.0<1>:f      r39.0<1;0>:f    r114.0<1;0>:f    r26.3<0>:f    {Compacted}
        mad (8|M0)               r37.0<1>:f      r37.0<1;0>:f    r114.0<1;0>:f    r26.4<0>:f    {Compacted}
        mad (8|M0)               r35.0<1>:f      r35.0<1;0>:f    r114.0<1;0>:f    r26.5<0>:f    {Compacted}
        mad (8|M0)               r9.0<1>:f       r9.0<1;0>:f    r114.0<1;0>:f    r26.6<0>:f    {Compacted}
        mad (8|M0)               r3.0<1>:f       r3.0<1;0>:f    r114.0<1;0>:f    r26.7<0>:f    {Compacted}
        mad (8|M0)               r44.0<1>:f      r44.0<1;0>:f    r115.0<1;0>:f    r27.0<0>:f    {Compacted}
        mad (8|M0)               r42.0<1>:f      r42.0<1;0>:f    r115.0<1;0>:f    r27.1<0>:f    {Compacted}
        mad (8|M0)               r40.0<1>:f      r40.0<1;0>:f    r115.0<1;0>:f    r27.2<0>:f    {Compacted}
        mad (8|M0)               r38.0<1>:f      r38.0<1;0>:f    r115.0<1;0>:f    r27.3<0>:f    {Compacted}
        mad (8|M0)               r36.0<1>:f      r36.0<1;0>:f    r115.0<1;0>:f    r27.4<0>:f    {Compacted}
        mad (8|M0)               r34.0<1>:f      r34.0<1;0>:f    r115.0<1;0>:f    r27.5<0>:f    {Compacted}
        mad (8|M0)               r8.0<1>:f       r8.0<1;0>:f    r115.0<1;0>:f    r27.6<0>:f    {Compacted}
        mad (8|M0)               r2.0<1>:f       r2.0<1;0>:f    r115.0<1;0>:f    r27.7<0>:f    {Compacted}
        mad (8|M0)               r45.0<1>:f      r45.0<1;0>:f    r116.0<1;0>:f    r27.0<0>:f    {Compacted}
        mad (8|M0)               r43.0<1>:f      r43.0<1;0>:f    r116.0<1;0>:f    r27.1<0>:f    {Compacted}
        mad (8|M0)               r41.0<1>:f      r41.0<1;0>:f    r116.0<1;0>:f    r27.2<0>:f    {Compacted}
        mad (8|M0)               r39.0<1>:f      r39.0<1;0>:f    r116.0<1;0>:f    r27.3<0>:f    {Compacted}
        mad (8|M0)               r37.0<1>:f      r37.0<1;0>:f    r116.0<1;0>:f    r27.4<0>:f    {Compacted}
        mad (8|M0)               r35.0<1>:f      r35.0<1;0>:f    r116.0<1;0>:f    r27.5<0>:f    {Compacted}
        mad (8|M0)               r9.0<1>:f       r9.0<1;0>:f    r116.0<1;0>:f    r27.6<0>:f    {Compacted}
        mad (8|M0)               r3.0<1>:f       r3.0<1;0>:f    r116.0<1;0>:f    r27.7<0>:f    {Compacted}
        mad (8|M0)               r44.0<1>:f      r44.0<1;0>:f    r117.0<1;0>:f    r28.0<0>:f    {Compacted}
        mad (8|M0)               r42.0<1>:f      r42.0<1;0>:f    r117.0<1;0>:f    r28.1<0>:f    {Compacted}
        mad (8|M0)               r40.0<1>:f      r40.0<1;0>:f    r117.0<1;0>:f    r28.2<0>:f    {Compacted}
        mad (8|M0)               r38.0<1>:f      r38.0<1;0>:f    r117.0<1;0>:f    r28.3<0>:f    {Compacted}
        mad (8|M0)               r36.0<1>:f      r36.0<1;0>:f    r117.0<1;0>:f    r28.4<0>:f    {Compacted}
        mad (8|M0)               r34.0<1>:f      r34.0<1;0>:f    r117.0<1;0>:f    r28.5<0>:f    {Compacted}
        mad (8|M0)               r8.0<1>:f       r8.0<1;0>:f    r117.0<1;0>:f    r28.6<0>:f    {Compacted}
        mad (8|M0)               r2.0<1>:f       r2.0<1;0>:f    r117.0<1;0>:f    r28.7<0>:f    {Compacted}
        mad (8|M0)               r45.0<1>:f      r45.0<1;0>:f    r118.0<1;0>:f    r28.0<0>:f    {Compacted}
        mad (8|M0)               r43.0<1>:f      r43.0<1;0>:f    r118.0<1;0>:f    r28.1<0>:f    {Compacted}
        mad (8|M0)               r41.0<1>:f      r41.0<1;0>:f    r118.0<1;0>:f    r28.2<0>:f    {Compacted}
        mad (8|M0)               r39.0<1>:f      r39.0<1;0>:f    r118.0<1;0>:f    r28.3<0>:f    {Compacted}
        mad (8|M0)               r37.0<1>:f      r37.0<1;0>:f    r118.0<1;0>:f    r28.4<0>:f    {Compacted}
        mad (8|M0)               r35.0<1>:f      r35.0<1;0>:f    r118.0<1;0>:f    r28.5<0>:f    {Compacted}
        mad (8|M0)               r9.0<1>:f       r9.0<1;0>:f    r118.0<1;0>:f    r28.6<0>:f    {Compacted}
        mad (8|M0)               r3.0<1>:f       r3.0<1;0>:f    r118.0<1;0>:f    r28.7<0>:f    {Compacted}
        mad (8|M0)               r44.0<1>:f      r44.0<1;0>:f    r119.0<1;0>:f    r29.0<0>:f    {F@1}
        mad (8|M0)               r42.0<1>:f      r42.0<1;0>:f    r119.0<1;0>:f    r29.1<0>:f    {Compacted}
        mad (8|M0)               r40.0<1>:f      r40.0<1;0>:f    r119.0<1;0>:f    r29.2<0>:f    {Compacted}
        mad (8|M0)               r38.0<1>:f      r38.0<1;0>:f    r119.0<1;0>:f    r29.3<0>:f    {Compacted}
        mad (8|M0)               r36.0<1>:f      r36.0<1;0>:f    r119.0<1;0>:f    r29.4<0>:f    {Compacted}
        mad (8|M0)               r34.0<1>:f      r34.0<1;0>:f    r119.0<1;0>:f    r29.5<0>:f    {Compacted}
        mad (8|M0)               r8.0<1>:f       r8.0<1;0>:f    r119.0<1;0>:f    r29.6<0>:f    {Compacted}
        mad (8|M0)               r2.0<1>:f       r2.0<1;0>:f    r119.0<1;0>:f    r29.7<0>:f    {Compacted}
        mad (8|M0)               r45.0<1>:f      r45.0<1;0>:f    r120.0<1;0>:f    r29.0<0>:f    {F@1}
        mad (8|M0)               r43.0<1>:f      r43.0<1;0>:f    r120.0<1;0>:f    r29.1<0>:f    {Compacted}
        mad (8|M0)               r41.0<1>:f      r41.0<1;0>:f    r120.0<1;0>:f    r29.2<0>:f    {Compacted}
        mad (8|M0)               r39.0<1>:f      r39.0<1;0>:f    r120.0<1;0>:f    r29.3<0>:f    {Compacted}
        mad (8|M0)               r37.0<1>:f      r37.0<1;0>:f    r120.0<1;0>:f    r29.4<0>:f    {Compacted}
        mad (8|M0)               r35.0<1>:f      r35.0<1;0>:f    r120.0<1;0>:f    r29.5<0>:f    {Compacted}
        mad (8|M0)               r9.0<1>:f       r9.0<1;0>:f    r120.0<1;0>:f    r29.6<0>:f    {Compacted}
        mad (8|M0)               r3.0<1>:f       r3.0<1;0>:f    r120.0<1;0>:f    r29.7<0>:f    {Compacted}
        sync.nop                             null                             {F@1}
Lend1568:
(f0.0)  goto (8|M0)                          L20488                  L20520
L20456:
(W)     mov (1|M0)               r4.7<1>:d     r6.0<0;1,0>:d
(W)     jmpi                                 L18304
L20488:
        join (8|M0)                          L20520
L20504:
(W)     mov (1|M0)               r4.3<1>:d     r4.1<0;1,0>:d
L20520:
        join (8|M0)                          L21336
L20536:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r4.3<0;1,0>:ud    r4.2<0;1,0>:ud   {I@2}
(~f1.1) goto (8|M0)                          L21192                  L21192
L20568:
(W)     shl (1|M0)               r4.1<1>:d     r4.3<0;1,0>:d     2:w
(W)     mov (1|M0)               a0.0<1>:ud    r7.2<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r6.0<1>:d     r4.1<0;1,0>:d     268445792:d               {I@2}
        shr (8|M0)               r12.0<1>:ud   r66.0<1;1,0>:ud   3:w               {F@2}
(W)     send.slm (1|M0)          r10      r6      null:0  0x0            0x02108500           {A@2,$1} // wr:1+0, rd:1; load.slm.d32x1t.a32
        add3 (8|M0)              r13.0<1>:d    r6.3<0;0>:d       r10.0<0;0>:d      r66.0<1>:d       {$1.dst}
(W)     add (1|M0)               r4.1<1>:d     r6.3<0;1,0>:d     r10.0<0;1,0>:d
        send.ugm (8|M0)          r11      r13     null:0  a0.0        0x22100900           {ExBSO,A@1,$1} // wr:1+0, rd:1; load.ugm.d8u32.a32.bss[a0.0]
        add3 (8|M0)              r10.0<1>:d    r4.1<0;0>:d       r12.0<1;0>:d      128:w               {I@1}
(W)     shl (1|M0)               r4.1<1>:d     r4.3<0;1,0>:d     5:w
        send.ugm (8|M0)          r13      r10     null:0  a0.0        0x22100900           {ExBSO,A@2,$5} // wr:1+0, rd:1; load.ugm.d8u32.a32.bss[a0.0]
(W)     add (1|M0)               r6.0<1>:d     r4.1<0;1,0>:d     8192:w               {I@1}
(W)     add (1|M0)               r4.3<1>:d     r4.3<0;1,0>:d     1:w               {Compacted}
        mov (8|M0)               r12.0<1>:d    r11.0<4;1,0>:ub                  {$1.dst}
        shl (8|M0)               r14.0<1>:d    r12.0<1;1,0>:d    22:w               {Compacted,I@1}
        shl (8|M0)               r16.0<1>:d    r12.0<1;1,0>:d    28:w               {Compacted}
        shr (8|M0)               r12.0<1>:ud   r12.0<1;1,0>:ud   4:w
        mov (8|M0)               r11.0<1>:d    r13.0<4;1,0>:ub                  {$5.dst}
        shl (8|M0)               r18.0<1>:d    r12.0<1;1,0>:d    22:w               {Compacted,I@2}
        shl (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    28:w               {Compacted}
        cmp (8|M0)    (gt)f0.0   null<1>:uw    r13.0<4;1,0>:ub   0x7:uw
        cmp (8|M0)    (eq)f1.1   null<1>:w     r13.0<4;1,0>:b    127:w
        shl (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    20:w               {Compacted,I@5}
        mov (8|M0)               r10.0<1>:f    r13.0<4;1,0>:ub                  {Compacted}
        bfn.0xE0 (8|M0)          r13.0<1>:ud   r14.0<1;0>:ud     r16.0<1;0>:ud     r4.0<0>:ud       {F@1} // (s0|s1)&s2
        bfn.0xE0 (8|M0)          r14.0<1>:ud   r18.0<1;0>:ud     r12.0<1;0>:ud     r4.0<0>:ud       {I@5} // (s0|s1)&s2
(W)     send.slm (1|M0)          r33      r6      null:0  0x0            0x0210C500          {A@1,$1} // wr:1+0, rd:1; load.slm.d32x8t.a32
        add (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    1006632960:d
        mul (8|M0)               r10.0<1>:f    r10.0<1;1,0>:f    1.953125e-03:f               {Compacted}
        mul (8|M0)               acc0.0<1>:f   r13.0<1;1,0>:f    8.507059e+37:f               {Compacted}
(f0.0)  mov (8|M0)               r10.0<1>:f    r11.0<1;1,0>:f                   {I@1}
        mul (8|M0)               acc1.0<1>:f   r14.0<1;1,0>:f    8.507059e+37:f               {Compacted}
(f1.1)  mov (8|M0)               r10.0<1>:f    qnan(0x3FFFFF):f
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r4.3<0;1,0>:ud    r4.2<0;1,0>:ud   {F@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r44.0<1>:f    r44.0<1;0>:f      acc0.0<1;0>:f     r33.0<0>:f       {Compacted,$1.dst}
        mad (8|M0)               r42.0<1>:f    r42.0<1;0>:f      acc0.0<1;0>:f     r33.1<0>:f       {Compacted}
        mad (8|M0)               r40.0<1>:f    r40.0<1;0>:f      acc0.0<1;0>:f     r33.2<0>:f       {Compacted}
        mad (8|M0)               r38.0<1>:f    r38.0<1;0>:f      acc0.0<1;0>:f     r33.3<0>:f       {Compacted}
        mad (8|M0)               r36.0<1>:f    r36.0<1;0>:f      acc0.0<1;0>:f     r33.4<0>:f       {Compacted}
        mad (8|M0)               r34.0<1>:f    r34.0<1;0>:f      acc0.0<1;0>:f     r33.5<0>:f       {Compacted}
        mad (8|M0)               r8.0<1>:f     r8.0<1;0>:f       acc0.0<1;0>:f     r33.6<0>:f       {Compacted}
        mad (8|M0)               r2.0<1>:f     r2.0<1;0>:f       acc0.0<1;0>:f     r33.7<0>:f       {Compacted}
        mad (8|M0)               r45.0<1>:f    r45.0<1;0>:f      acc1.0<1;0>:f     r33.0<0>:f       {Compacted}
        mad (8|M0)               r43.0<1>:f    r43.0<1;0>:f      acc1.0<1;0>:f     r33.1<0>:f       {Compacted}
        mad (8|M0)               r41.0<1>:f    r41.0<1;0>:f      acc1.0<1;0>:f     r33.2<0>:f       {Compacted}
        mad (8|M0)               r39.0<1>:f    r39.0<1;0>:f      acc1.0<1;0>:f     r33.3<0>:f       {Compacted}
        mad (8|M0)               r37.0<1>:f    r37.0<1;0>:f      acc1.0<1;0>:f     r33.4<0>:f       {Compacted}
        mad (8|M0)               r35.0<1>:f    r35.0<1;0>:f      acc1.0<1;0>:f     r33.5<0>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     r9.0<1;0>:f       acc1.0<1;0>:f     r33.6<0>:f       {Compacted}
        mad (8|M0)               r3.0<1>:f     r3.0<1;0>:f       acc1.0<1;0>:f     r33.7<0>:f       {Compacted}
(f1.1)  goto.b (8|M0)                        L21192                  L20568
L21192:
        join (8|M0)                          L21336
L21208:
(W)     send.slm (1|M0)          r10      r50     null:0  0x0            0x0210001F           {$1} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (8|M0)               null<1>:ud    r10.0<1;1,0>:ud                  {$1.dst}
(W)     mov (1|M0)               r10.2<1>:f    0.0:f                               {Compacted,I@1}
(W)     mov (2|M0)               r10.10<1>:ub  r50.11<0;1,0>:ub                 {F@1}
(W)     send.gtwy (1|M0)         null     r10     null:0  0x0            0x02000004           {A@1,$13} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     add (1|M0)               r79.0<1>:d    r79.0<0;1,0>:d    1:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r79.0<0;1,0>:ud   r7.6<0;1,0>:ud   {I@1}
(f1.0)  goto.b (8|M0)                        L21336                  L2328
L21336:
        join (8|M0)                          L23664
L21352:
        sync.nop                             null                             {Compacted,$6.dst}
(W)     shl (1|M0)               r6.1<1>:d     r7.5<0;1,0>:d     3:w               {$0.src}
        shl (8|M0)               r5.0<1>:d     r1.0<1;1,0>:uw    3:w
(W)     mul (1|M0)               acc0.0<1>:d   r6.1<0;1,0>:d     r6.12<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r6.0<1>:d     r6.1<0;1,0>:d     r6.6<0;1,0>:d
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
(W)     add3 (1|M0)              r6.0<1>:d     r83.0<0;0>:d      r6.0<0;0>:d       r7.4<0>:d        {I@2}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r1.0<1;1,0>:w     0:w
(W)     mul (1|M0)               r6.2<1>:d     r6.0<0;1,0>:d     1032:w               {Compacted,I@2}
        add (8|M0)               r4.0<1>:d     r6.2<0;1,0>:d     r5.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          null     r4      r44:2   a0.0        0x22001504           {ExBSO,A@1,$1} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
(~f0.1) goto (8|M0)                          L21672                  L21672
L21520:
(W)     mov (1|M0)               r6.0<1>:ud    0x2820:uw
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)
(W)     send.slm (1|M0)          r10      r6      null:0  0x0            0x02108500           {A@2,$0} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r6.0<1>:ud    0x2800:uw                              {$0.src}
        sync.nop                             null                             {Compacted,$1.src}
(W)     send.slm (1|M0)          r4       r6      null:0  0x0            0x02108500           {A@1,$8} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     add (1|M0)               r6.0<1>:ud    r6.2<0;1,0>:d     1024:w               {$8.src}
        sync.nop                             null                             {Compacted,$8.dst}
(W)     mov (1|M0)               r4.1<1>:f     r10.0<0;1,0>:f                   {Compacted,$0.dst}
(W)     send.ugm (1|M0)          null     r6      r4:1    a0.0        0x22009504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L21672:
        join (8|M0)                          L23664
L21688:
(W)     add (1|M0)               r6.0<1>:d     r6.1<0;1,0>:d     1:w               {Compacted,$0.src}
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r6.0<0;1,0>:d     r6.12<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r6.0<1>:d     r6.0<0;1,0>:d     r6.6<0;1,0>:d    {Compacted}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r1.0<1;1,0>:w     1:w
(W)     add3 (1|M0)              r6.0<1>:d     r83.0<0;0>:d      r6.0<0;0>:d       r7.4<0>:d        {I@2}
(W)     mul (1|M0)               r6.2<1>:d     r6.0<0;1,0>:d     1032:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$1.src}
        add (8|M0)               r4.0<1>:d     r6.2<0;1,0>:d     r5.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          null     r4      r42:2   a0.0        0x22001504           {ExBSO,A@1,$15} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L21960                  L21960
L21816:
(W)     mov (1|M0)               r6.0<1>:ud    0x2824:uw
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($2,$3,$4,$5,$6,$7,$8,$10,$11,$12,$13,$14,$15)
(W)     send.slm (1|M0)          r10      r6      null:0  0x0            0x02108500           {A@2,$9} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r6.0<1>:ud    0x2804:uw                              {$9.src}
(W)     send.slm (1|M0)          r4       r6      null:0  0x0            0x02108500           {A@1,$3} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     add (1|M0)               r6.0<1>:ud    r6.2<0;1,0>:d     1024:w               {$3.src}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mov (1|M0)               r4.1<1>:f     r10.0<0;1,0>:f                   {Compacted,$9.dst}
(W)     send.ugm (1|M0)          null     r6      r4:1    a0.0        0x22009504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L21960:
        join (8|M0)                          L23664
L21976:
(W)     add (1|M0)               r6.0<1>:d     r6.1<0;1,0>:d     2:w               {Compacted,$6.src}
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r6.0<0;1,0>:d     r6.12<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r6.0<1>:d     r6.0<0;1,0>:d     r6.6<0;1,0>:d    {Compacted}
        cmp (8|M0)    (eq)f1.1   null<1>:w     r1.0<1;1,0>:w     2:w
(W)     add3 (1|M0)              r6.0<1>:d     r83.0<0;0>:d      r6.0<0;0>:d       r7.4<0>:d        {I@2}
(W)     mul (1|M0)               r6.2<1>:d     r6.0<0;1,0>:d     1032:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$15.src}
        add (8|M0)               r4.0<1>:d     r6.2<0;1,0>:d     r5.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          null     r4      r40:2   a0.0        0x22001504           {ExBSO,A@1,$10} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
(~f1.1) goto (8|M0)                          L22248                  L22248
L22104:
(W)     mov (1|M0)               r6.0<1>:ud    0x2828:uw
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)
(W)     send.slm (1|M0)          r10      r6      null:0  0x0            0x02108500           {A@2,$11} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r6.0<1>:ud    0x2808:uw                              {$11.src}
(W)     send.slm (1|M0)          r4       r6      null:0  0x0            0x02108500           {A@1,$7} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     add (1|M0)               r6.0<1>:ud    r6.2<0;1,0>:d     1024:w               {$7.src}
        sync.nop                             null                             {Compacted,$7.dst}
(W)     mov (1|M0)               r4.1<1>:f     r10.0<0;1,0>:f                   {Compacted,$11.dst}
(W)     send.ugm (1|M0)          null     r6      r4:1    a0.0        0x22009504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L22248:
        join (8|M0)                          L23664
L22264:
(W)     add (1|M0)               r6.0<1>:d     r6.1<0;1,0>:d     3:w               {Compacted,$14.src}
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r6.0<0;1,0>:d     r6.12<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r6.0<1>:d     r6.0<0;1,0>:d     r6.6<0;1,0>:d    {Compacted}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r1.0<1;1,0>:w     3:w
(W)     add3 (1|M0)              r6.0<1>:d     r83.0<0;0>:d      r6.0<0;0>:d       r7.4<0>:d        {I@2}
(W)     mul (1|M0)               r6.2<1>:d     r6.0<0;1,0>:d     1032:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$10.src}
        add (8|M0)               r4.0<1>:d     r6.2<0;1,0>:d     r5.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          null     r4      r38:2   a0.0        0x22001504           {ExBSO,A@1,$2} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L22536                  L22536
L22392:
(W)     mov (1|M0)               r6.0<1>:ud    0x282C:uw
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)
(W)     send.slm (1|M0)          r10      r6      null:0  0x0            0x02108500           {A@2,$0} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r6.0<1>:ud    0x280C:uw                              {$0.src}
(W)     send.slm (1|M0)          r4       r6      null:0  0x0            0x02108500           {A@1,$1} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     add (1|M0)               r6.0<1>:ud    r6.2<0;1,0>:d     1024:w               {$1.src}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     mov (1|M0)               r4.1<1>:f     r10.0<0;1,0>:f                   {Compacted,$0.dst}
(W)     send.ugm (1|M0)          null     r6      r4:1    a0.0        0x22009504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L22536:
        join (8|M0)                          L23664
L22552:
(W)     add (1|M0)               r6.0<1>:d     r6.1<0;1,0>:d     4:w               {Compacted,$0.src}
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r6.0<0;1,0>:d     r6.12<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r6.0<1>:d     r6.0<0;1,0>:d     r6.6<0;1,0>:d    {Compacted}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r1.0<1;1,0>:w     4:w
(W)     add3 (1|M0)              r6.0<1>:d     r83.0<0;0>:d      r6.0<0;0>:d       r7.4<0>:d        {I@2}
(W)     mul (1|M0)               r6.2<1>:d     r6.0<0;1,0>:d     1032:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$2.src}
        add (8|M0)               r4.0<1>:d     r6.2<0;1,0>:d     r5.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          null     r4      r36:2   a0.0        0x22001504           {ExBSO,A@1,$1} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
(~f0.1) goto (8|M0)                          L22832                  L22832
L22680:
(W)     mov (1|M0)               r6.0<1>:ud    0x2830:uw
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$13,$14,$15)
(W)     send.slm (1|M0)          r10      r6      null:0  0x0            0x02108500           {A@2,$12} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r6.0<1>:ud    0x2810:uw                              {$12.src}
        sync.nop                             null                             {Compacted,$1.src}
(W)     send.slm (1|M0)          r4       r6      null:0  0x0            0x02108500           {A@1,$4} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     add (1|M0)               r6.0<1>:ud    r6.2<0;1,0>:d     1024:w               {$4.src}
        sync.nop                             null                             {Compacted,$4.dst}
(W)     mov (1|M0)               r4.1<1>:f     r10.0<0;1,0>:f                   {Compacted,$12.dst}
(W)     send.ugm (1|M0)          null     r6      r4:1    a0.0        0x22009504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L22832:
        join (8|M0)                          L23664
L22848:
(W)     add (1|M0)               r6.0<1>:d     r6.1<0;1,0>:d     5:w               {Compacted,$5.src}
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r6.0<0;1,0>:d     r6.12<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r6.0<1>:d     r6.0<0;1,0>:d     r6.6<0;1,0>:d    {Compacted}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r1.0<1;1,0>:w     5:w
(W)     add3 (1|M0)              r6.0<1>:d     r83.0<0;0>:d      r6.0<0;0>:d       r7.4<0>:d        {I@2}
(W)     mul (1|M0)               r6.2<1>:d     r6.0<0;1,0>:d     1032:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$1.src}
        add (8|M0)               r4.0<1>:d     r6.2<0;1,0>:d     r5.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          null     r4      r34:2   a0.0        0x22001504           {ExBSO,A@1,$13} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L23120                  L23120
L22976:
(W)     mov (1|M0)               r6.0<1>:ud    0x2834:uw
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($2,$3,$4,$5,$6,$7,$9,$10,$11,$12,$13,$14,$15)
(W)     send.slm (1|M0)          r10      r6      null:0  0x0            0x02108500           {A@2,$8} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r6.0<1>:ud    0x2814:uw                              {$8.src}
(W)     send.slm (1|M0)          r4       r6      null:0  0x0            0x02108500           {A@1,$15} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     add (1|M0)               r6.0<1>:ud    r6.2<0;1,0>:d     1024:w               {$15.src}
        sync.nop                             null                             {Compacted,$15.dst}
(W)     mov (1|M0)               r4.1<1>:f     r10.0<0;1,0>:f                   {Compacted,$8.dst}
(W)     send.ugm (1|M0)          null     r6      r4:1    a0.0        0x22009504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L23120:
        join (8|M0)                          L23664
L23136:
(W)     add (1|M0)               r6.0<1>:d     r6.1<0;1,0>:d     6:w               {Compacted,$9.src}
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r6.0<0;1,0>:d     r6.12<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r6.0<1>:d     r6.0<0;1,0>:d     r6.6<0;1,0>:d    {Compacted}
        cmp (8|M0)    (eq)f1.1   null<1>:w     r1.0<1;1,0>:w     6:w
(W)     add3 (1|M0)              r6.0<1>:d     r83.0<0;0>:d      r6.0<0;0>:d       r7.4<0>:d        {I@2}
(W)     mul (1|M0)               r6.2<1>:d     r6.0<0;1,0>:d     1032:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$13.src}
        add (8|M0)               r4.0<1>:d     r6.2<0;1,0>:d     r5.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          null     r4      r8:2    a0.0        0x22001504           {ExBSO,A@1,$3} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
(~f1.1) goto (8|M0)                          L23400                  L23400
L23264:
(W)     mov (1|M0)               r6.0<1>:ud    0x2838:uw
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$3.src}
(W)     send.slm (1|M0)          r8       r6      null:0  0x0            0x02108500           {A@2,$0} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r6.0<1>:ud    0x2818:uw                              {$0.src}
(W)     send.slm (1|M0)          r4       r6      null:0  0x0            0x02108500           {A@1,$6} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     add (1|M0)               r6.0<1>:ud    r6.2<0;1,0>:d     1024:w               {$6.src}
        sync.nop                             null                             {Compacted,$6.dst}
(W)     mov (1|M0)               r4.1<1>:f     r8.0<0;1,0>:f                    {Compacted,$0.dst}
(W)     send.ugm (1|M0)          null     r6      r4:1    a0.0        0x22009504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L23400:
        join (8|M0)                          L23664
L23416:
(W)     add (1|M0)               r6.0<1>:d     r6.1<0;1,0>:d     7:w               {Compacted,$10.src}
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r6.0<0;1,0>:d     r6.12<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r4.0<1>:d     r6.0<0;1,0>:d     r6.6<0;1,0>:d    {Compacted,$3.src}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r1.0<1;1,0>:w     7:w
(W)     add3 (1|M0)              r7.1<1>:d     r83.0<0;0>:d      r4.0<0;0>:d       r7.4<0>:d        {I@2}
(W)     mul (1|M0)               r7.1<1>:d     r7.1<0;1,0>:d     1032:w               {Compacted,I@1}
        add (8|M0)               r4.0<1>:d     r7.1<0;1,0>:d     r5.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          null     r4      r2:2    a0.0        0x22001504           {ExBSO,A@1,$1} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L23664                  L23664
L23536:
(W)     mov (1|M0)               r2.0<1>:ud    0x283C:uw                              {$1.src}
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
(W)     send.slm (1|M0)          r4       r2      null:0  0x0            0x02108500           {A@2,$0} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r2.0<1>:ud    0x281C:uw                              {$0.src}
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x02108500           {A@1,$11} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     add (1|M0)               r2.0<1>:ud    r7.1<0;1,0>:d     1024:w               {$11.src}
        sync.nop                             null                             {Compacted,$11.dst}
(W)     mov (1|M0)               r3.1<1>:f     r4.0<0;1,0>:f                    {Compacted,$0.dst}
(W)     send.ugm (1|M0)          null     r2      r3:1    a0.0        0x22009504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L23664:
        join (8|M0)                          L23680
L23680:
(W)     mov (8|M0)               r112.0<1>:f   r50.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r112    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L23704:
(W)     mov (16|M0)              null<1>:ud    0x5BF4F7C4:ud
(W)     mov (16|M0)              null<1>:ud    0xAAD92ECD:ud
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
