// Joint ABI: argument 3 is up weights. Its arena view offset occupies r5.6;
// the gate offset stays in r5.7. Unused capacity is carried at payload offset 88.
// r5.0 keeps the padded entry origin for the packed output after starts is read.
// Scalar bookkeeping stays in r6.6 (expert) and, after local IDs die, r1.0..7:
// count-base+7, K/32, tile start, weight row offset, empty-tile flag,
// second, third and fourth tile offsets. No scratch or extra GRFs.
// Setup copies need explicit fixed-pipe waits: removing the spill sends changes
// instruction distances, including the predicates that guard partial tiles.
L0:
(W)     mov (8|M0)               r96.0<1>:ud  0x0:ud
(W)     and (1|M0)               r96.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     and (1|M0)               r96.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw
(W)     add (1|M0)               r96.2<1>:ud  r96.2<0;1,0>:ud  0x40:ud              {I@2}
(W)     add (1|M0)               r96.2<1>:ud  r96.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mad (1|M0)               r96.2<1>:ud  r96.2<0;0>:ud    r96.0<0;0>:uw    0x60:uw              {I@1}
(W)     mov (8|M0)               r4.0<1>:ud    r1.0<1;1,0>:ud
(W)     send.dc0 (8|M0)          r1       r96    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     add (1|M0)               r96.2<1>:ud  r96.2<0;1,0>:ud  0x40:uw              {$0.src}
(W)     send.dc0 (8|M0)          r3       r96    null:0  0x0            0x021842FD           {A@1,$1} // wr:1h+0, rd:1; oword aligned block read x2
        nop
        nop
(W)     mov (8|M0)               r96.0<1>:ud  0x0:ud                              {$1.src}
(W)     and (1|M0)               r96.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     add (1|M0)               r96.2<1>:ud  r96.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r5       r96    null:0  0x0            0x022843FD           {A@1,$2} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r2.0<1>:ud    r0.0<1;1,0>:ud                   {$0.dst}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (1|M0)               r4.0<1>:d     r2.7<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     mov (8|M0)               r3.0<1>:f     r4.0<1;1,0>:f                    {Compacted,I@2}
(W)     shl (1|M0)               r96.2<1>:d   r2.1<0;1,0>:d     5:w
(W)     shl (1|M0)               r6.7<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,F@1}
(W)     mov (1|M0)               r6.6<1>:ud    r4.0<0;1,0>:ud
(W)     mov (1|M0)               r7.0<1>:ud    r6.7<0;1,0>:d                    {I@1}
(W)     send.ugm (1|M0)          r96     r7      null:0  a0.0        0x22108500           {ExBSO,A@1,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mov (1|M0)               r96.4<1>:d   r96.0<0;1,0>:d                  {$4.dst}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r96.2<0;1,0>:ud  r96.4<0;1,0>:ud {I@1}
(~f0.0) goto (8|M0)                          L17032                  L17032
L480:
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0x100:uw
(~f1.1) goto (8|M0)                          L1528                  L1528
L512:
        and (8|M0)               r97.0<1>:w    r1.0<1;1,0>:w     15:w
(W)     mov (1|M0)               r97.4<1>:f    5.310016e-16:f
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r97.0<1;1,0>:uw   0xC:uw              {I@1}
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r97.0<1;1,0>:uw   0x8:uw
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r97.0<1;1,0>:uw   0x4:uw
(W)     mov (1|M0)               r3.8<1>:hf    0x18:hf
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0xC0:uw
        shr (8|M0)               r3.0<1>:uw    r1.0<1;1,0>:uw    1:w
(f0.0)  sel (8|M0)               r95.0<1>:d   r97.4<0;1,0>:d    1901675829:d               {F@2}
(f1.0)  mov (8|M0)               r95.0<1>:f   0xF6EADDCF:f                               {I@1}
(f0.1)  mov (8|M0)               r95.0<1>:f   0xBFAD9881:f
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r1.0<1;1,0>:uw    0x80:uw              {F@2}
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0x40:uw              {F@1}
        shl (8|M0)               r86.0<1>:w    r1.0<1;1,0>:w     3:w
        bfn.0x78 (8|M0)          r12.0<1>:uw   r3.0<1;0>:uw      r3.8<0;0>:w       24:w               // (~s0|~s1)^~s2
(f1.1)  sel (8|M0)               r94.0<1>:d   r97.4<0;1,0>:d    1901675829:d
        bfn.0x78 (8|M0)          r14.0<1>:uw   r86.0<1;0>:uw     r3.8<0;0>:w       24:w               {I@3} // (~s0|~s1)^~s2
(f1.0)  mov (8|M0)               r94.0<1>:f   0xF6EADDCF:f                               {I@2}
        mov (8|M0)               r83.0<1>:d    r12.0<1;1,0>:uw
(f0.1)  mov (8|M0)               r94.0<1>:f   0xBFAD9881:f
        shl (8|M0)               r95.0<1>:d   r95.0<1;1,0>:d   r14.0<1;1,0>:uw  {I@2}
        shl (8|M0)               r94.0<1>:d   r94.0<1;1,0>:d   r83.0<1;1,0>:d   {Compacted,A@1}
        asr (8|M0)               r95.0<1>:d   r95.0<1;1,0>:d   24:w               {Compacted,I@2}
        asr (8|M0)               r94.0<1>:d   r94.0<1;1,0>:d   24:w               {Compacted,I@2}
        mov (8|M0)               r13.0<1>:f    r95.0<1;1,0>:d                  {Compacted,I@2}
        mov (8|M0)               r11.0<1>:f    r94.0<1;1,0>:d                  {Compacted,I@1}
        shl (8|M0)               r87.0<1>:w    r1.0<1;1,0>:w     2:w
        mov (8|M0)               r82.0<1>:hf   r13.0<1;1,0>:f                   {F@2}
        mov (8|M0)               r7.0<2>:hf    r11.0<1;1,0>:f                   {F@2}
        mov (8|M0)               r10.0<1>:ud   r87.0<1;1,0>:uw                  {I@1}
        mov (8|M0)               r93.1<2>:uw   r7.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r93.0<2>:uw   r82.0<1;1,0>:uw
        mov (8|M0)               r91.8<1>:hf   r82.8<1;1,0>:hf
        send.slm (8|M0)          null     r10     r93:1   0x0            0x02000504           {A@1,$5} // wr:1+1, rd:0; store.slm.d32.a32
(~f1.1) goto (8|M0)                          L1528                  L1528
L1032:
(W)     mov (1|M0)               r6.2<1>:f     5.310016e-16:f
        mov (8|M0)               r85.0<1>:d    r87.0<1;1,0>:uw
(f1.0)  sel (8|M0)               r3.0<1>:d     r6.2<0;1,0>:d     1901675829:d               {F@1}
(f0.1)  mov (8|M0)               r3.0<1>:f     0xF6EADDCF:f                               {I@1}
        add (8|M0)               r8.0<1>:d     r85.0<1;1,0>:d    256:w               {Compacted}
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     r83.0<1;1,0>:d   {Compacted,F@1}
        mov (8|M0)               r90.8<1>:hf   r82.8<1;1,0>:hf
        asr (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     24:w               {Compacted,I@1}
        mov (8|M0)               r9.0<1>:f     r3.0<1;1,0>:d                    {Compacted,I@1}
        mov (8|M0)               r3.0<2>:hf    r9.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r92.1<2>:uw   r3.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r92.0<2>:uw   r82.0<1;1,0>:uw
        send.slm (8|M0)          null     r8      r92:1   0x0            0x02000504           {A@1,$6} // wr:1+1, rd:0; store.slm.d32.a32
(~f1.0) goto (8|M0)                          L1528                  L1528
L1224:
(W)     mov (1|M0)               r96.0<1>:f   5.310016e-16:f
        mov (8|M0)               r89.8<1>:hf   r82.8<1;1,0>:hf
(f0.1)  sel (8|M0)               acc0.0<1>:d   r96.0<0;1,0>:d   1901675829:d               {F@2}
        shl (8|M0)               r94.0<1>:d   acc0.0<1;1,0>:d   r83.0<1;1,0>:d
        shr (8|M0)               r94.0<1>:ud  r94.0<1;1,0>:ud  24:w               {I@1}
        mov (8|M0)               r7.0<2>:hf    r94.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r91.1<2>:uw   r7.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r91.0<2>:uw   r82.0<1;1,0>:uw
        or (8|M0)                r7.0<1>:d     r85.0<1;1,0>:d    512:w               {Compacted}
        send.slm (8|M0)          null     r7      r91:1   0x0            0x02000504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32.a32
(~f0.1) goto (8|M0)                          L1528                  L1528
L1392:
(W)     mov (1|M0)               r6.2<1>:f     0x71594535:f
        or (8|M0)                r102.0<1>:d   r85.0<1;1,0>:d    768:w               {Compacted}
        shl (8|M0)               r84.0<1>:d    r6.2<0;1,0>:d     r83.0<1;1,0>:d   {Compacted,F@1}
        mov (8|M0)               r88.0<2>:uw   r82.0<1;1,0>:uw
        shr (8|M0)               r84.0<1>:ud   r84.0<1;1,0>:ud   24:w               {I@2}
        sync.nop                             null                             {Compacted,$3.src}
        mov (8|M0)               r4.0<2>:hf    r84.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r82.8<1>:uw   r4.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r88.1<2>:uw   r82.8<1;1,0>:uw                  {I@1}
        send.slm (8|M0)          null     r102    r88:1   0x0            0x02000504           {A@1,$8} // wr:1+1, rd:0; store.slm.d32.a32
L1528:
        join (8|M0)                          L17032
L1544:
        sync.nop                             null                             {Compacted,$8.src}
(W)     send.slm (1|M0)          r88      r2      null:0  0x0            0x0210001F           {$9} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r87.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r87.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r88.0<1;1,0>:ud                  {$9.dst}
(W)     send.gtwy (1|M0)         null     r87     null:0  0x0            0x02000004           {A@2,$10} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     shr (1|M0)               r9.0<1>:ud    r5.4<0;1,0>:ud    5:w
(W)     add3 (1|M0)              r8.0<1>:d     r96.4<0;0>:d     -r96.2<0;0>:d    7:w               {$6.src}
(W)     mov (8|M0)               r93.0<1>:f   r9.0<1;1,0>:f                    {Compacted,I@2}
(W)     shl (1|M0)               r96.0<1>:d   r2.6<0;1,0>:d     6:w               {Compacted}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r93.0<0;1,0>:d   0:w               {F@1}
(W)     shl (1|M0)               r6.2<1>:d     r2.8<0;1,0>:ub    3:w
(W)     mov (1|M0)               r1.0<1>:ud    r8.0<0;1,0>:ud                   {A@4}
(W)     mov (1|M0)               r1.1<1>:ud    r9.0<0;1,0>:ud
(W)     add (1|M0)               r96.3<1>:d   r96.4<0;1,0>:d   -r96.2<0;1,0>:d
(W)     add (1|M0)               r6.7<1>:d     r96.0<0;1,0>:d   r6.2<0;1,0>:d    {I@2}
(~f0.0) goto (8|M0)                          L2824                  L2824
L1784:
        mov (8|M0)               r31.0<1>:d    0:w
        mov (8|M0)               r32.0<1>:d    0:w
        mov (8|M0)               r33.0<1>:d    0:w
        mov (8|M0)               r34.0<1>:d    0:w
        mov (8|M0)               r35.0<1>:d    0:w
        mov (8|M0)               r36.0<1>:d    0:w
        mov (8|M0)               r37.0<1>:d    0:w
        mov (8|M0)               r38.0<1>:d    0:w
        mov (8|M0)               r23.0<1>:d    0:w
        mov (8|M0)               r24.0<1>:d    0:w
        mov (8|M0)               r25.0<1>:d    0:w
        mov (8|M0)               r26.0<1>:d    0:w
        mov (8|M0)               r27.0<1>:d    0:w
        mov (8|M0)               r28.0<1>:d    0:w
        mov (8|M0)               r29.0<1>:d    0:w
        mov (8|M0)               r30.0<1>:d    0:w
        mov (8|M0)               r15.0<1>:d    0:w
        mov (8|M0)               r16.0<1>:d    0:w
        mov (8|M0)               r17.0<1>:d    0:w
        mov (8|M0)               r18.0<1>:d    0:w
        mov (8|M0)               r19.0<1>:d    0:w
        mov (8|M0)               r20.0<1>:d    0:w
        mov (8|M0)               r21.0<1>:d    0:w
        mov (8|M0)               r22.0<1>:d    0:w
        mov (8|M0)               r7.0<1>:d     0:w                               {$7.src}
        mov (8|M0)               r8.0<1>:d     0:w                               {$11.src}
        mov (8|M0)               r9.0<1>:d     0:w
        mov (8|M0)               r10.0<1>:d    0:w                               {$5.src}
        mov (8|M0)               r11.0<1>:d    0:w
        mov (8|M0)               r12.0<1>:d    0:w
        mov (8|M0)               r13.0<1>:d    0:w
        mov (8|M0)               r14.0<1>:d    0:w
        mov (8|M0)               r39.0<1>:d    0:w
        mov (8|M0)               r40.0<1>:d    0:w
        mov (8|M0)               r41.0<1>:d    0:w
        mov (8|M0)               r42.0<1>:d    0:w
        mov (8|M0)               r43.0<1>:d    0:w
        mov (8|M0)               r44.0<1>:d    0:w
        mov (8|M0)               r45.0<1>:d    0:w
        mov (8|M0)               r46.0<1>:d    0:w
        mov (8|M0)               r47.0<1>:d    0:w
        mov (8|M0)               r48.0<1>:d    0:w
        mov (8|M0)               r49.0<1>:d    0:w
        mov (8|M0)               r50.0<1>:d    0:w
        mov (8|M0)               r51.0<1>:d    0:w
        mov (8|M0)               r52.0<1>:d    0:w
        mov (8|M0)               r53.0<1>:d    0:w
        mov (8|M0)               r54.0<1>:d    0:w
        mov (8|M0)               r55.0<1>:d    0:w
        mov (8|M0)               r56.0<1>:d    0:w
        mov (8|M0)               r57.0<1>:d    0:w
        mov (8|M0)               r58.0<1>:d    0:w
        mov (8|M0)               r59.0<1>:d    0:w
        mov (8|M0)               r60.0<1>:d    0:w
        mov (8|M0)               r61.0<1>:d    0:w
        mov (8|M0)               r62.0<1>:d    0:w
        mov (8|M0)               r63.0<1>:d    0:w
        mov (8|M0)               r64.0<1>:d    0:w
        mov (8|M0)               r65.0<1>:d    0:w
        mov (8|M0)               r66.0<1>:d    0:w
        mov (8|M0)               r67.0<1>:d    0:w
        mov (8|M0)               r68.0<1>:d    0:w
        mov (8|M0)               r69.0<1>:d    0:w
        mov (8|M0)               r70.0<1>:d    0:w
        goto (8|M0)                          L2824                  L8600
L2824:
        join (8|M0)                          L8600
L2840:
        sync.nop                             null                             {Compacted,$3.src}
        sync.nop                             null                             {A@1}
(W)     mov (1|M0)               r3.0<1>:ud    r6.6<0;1,0>:ud
(W)     mov (1|M0)               r4.0<1>:ud    r1.0<0;1,0>:ud
        sync.nop                             null                             {A@1}
        sync.nop                             null                             {I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r74.0<1>:d    r5.4<0;1,0>:d     4:w               {Compacted}
(W)     mov (1|M0)               r6.2<1>:d     252645135:d
(W)     mov (1|M0)               r96.7<1>:d   15:w
        mov (8|M0)               r63.0<1>:ud   0x0:ud
        mov (8|M0)               r64.0<1>:ud   0x0:ud
        mov (8|M0)               r65.0<1>:ud   0x0:ud
        mov (8|M0)               r66.0<1>:ud   0x0:ud
        mov (8|M0)               r67.0<1>:ud   0x0:ud
        mov (8|M0)               r68.0<1>:ud   0x0:ud
        mov (8|M0)               r69.0<1>:ud   0x0:ud
        mov (8|M0)               r70.0<1>:ud   0x0:ud
        mov (8|M0)               r55.0<1>:ud   0x0:ud
        mov (8|M0)               r56.0<1>:ud   0x0:ud
        mov (8|M0)               r57.0<1>:ud   0x0:ud
        mov (8|M0)               r58.0<1>:ud   0x0:ud
        mov (8|M0)               r59.0<1>:ud   0x0:ud
        mov (8|M0)               r60.0<1>:ud   0x0:ud
        mov (8|M0)               r61.0<1>:ud   0x0:ud
        mov (8|M0)               r62.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r47.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r48.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r49.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r50.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r51.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r52.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r53.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r54.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r39.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r40.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r41.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r42.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r43.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r44.0<1>:f    0.0:f                               {Compacted}
(W)     shl (1|M0)               r96.0<1>:d   r3.0<0;1,0>:d     2:w               {Compacted,$12.dst}
        mov (8|M0)               r45.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r71.0<1>:ud   r96.0<0;1,0>:d                  {I@1}
        mov (8|M0)               r46.0<1>:f    0.0:f                               {Compacted}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r96     r71     null:0  a0.0        0x22108500           {ExBSO,$13} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
        mov (8|M0)               r7.0<1>:f     0.0:f                               {Compacted,$7.src}
        mov (8|M0)               r8.0<1>:f     0.0:f                               {Compacted,$11.src}
        mov (8|M0)               r9.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r10.0<1>:f    0.0:f                               {Compacted,$5.src}
        mov (8|M0)               r11.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r12.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r13.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r14.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r15.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r16.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r17.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r18.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r19.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r20.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r21.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r22.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r31.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r32.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r33.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r34.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r35.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r36.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r37.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r38.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r23.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r24.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r25.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r26.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r27.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r28.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r29.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r30.0<1>:f    0.0:f                               {Compacted}
(W)     add (1|M0)               r96.1<1>:d   r96.0<0;1,0>:d   r96.2<0;1,0>:d  {$13.dst}
// Keep the padded entry origin after the input address replaces the starts binding.
(W)     mov (1|M0)               r5.0<1>:ud    r96.1<0;1,0>:ud                 {I@1}
(W)     shr (1|M0)               r96.0<1>:ud  r5.4<0;1,0>:ud    1:w
(W)     mul (1|M0)               acc0.0<1>:d   r96.1<0;1,0>:d   r96.0<0;1,0>:uw {Compacted,I@1}
(W)     mach (1|M0)              r96.0<1>:d   r96.1<0;1,0>:d   r96.0<0;1,0>:d  {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted}
(W)     mov (1|M0)               r71.0<1>:d    r96.0<0;1,0>:d                  {I@2}
(W)     shr (1|M0)               r96.0<1>:ud  r5.4<0;1,0>:ud    8:w
(W)     mul (1|M0)               r96.1<1>:d   r96.0<0;1,0>:d   1088:w               {Compacted,I@1}
(W)     mach (1|M0)              r96.0<1>:d   r3.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r5.4<0;1,0>:d     5:w               {Compacted}
(W)     add (1|M0)               r96.0<1>:d   r96.0<0;1,0>:d   r6.7<0;1,0>:d    {Compacted,I@2}
(W)     shr (1|M0)               r96.0<1>:ud  r96.0<0;1,0>:ud  3:w               {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r96.0<0;1,0>:d   r96.2<0;1,0>:uw {Compacted,I@1}
(W)     mach (1|M0)              r72.0<1>:d    r96.0<0;1,0>:d   r96.1<0;1,0>:d  {Compacted}
(W)     shr (1|M0)               r96.0<1>:ud  r4.0<0;1,0>:ud    3:w
(W)     mul (1|M0)               r4.0<1>:d     r5.4<0;1,0>:d     48:w               {Compacted}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r96.0<0;1,0>:d   0:w               {I@2}
(W)     add3 (1|M0)              r96.0<1>:d   r96.4<0;0>:d     -r96.2<0;0>:d    7:w
        sync.nop                             null                             {A@1}
(W)     mov (1|M0)               r1.6<1>:ud    r3.0<0;1,0>:ud                   {A@3}
(W)     mov (1|M0)               r1.7<1>:ud    r4.0<0;1,0>:ud
        sync.nop                             null                             {A@1}
(W)     mov (1|M0)               r73.0<1>:uw   f0.0<0;1,0>:uw                   {Compacted}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r96.0<0;1,0>:ud  0xF:uw              {I@2}
        sync.nop                             null                             {A@1}
(W)     mov (1|M0)               r1.2<1>:ud    r71.0<0;1,0>:ud                  {A@2}
(W)     mov (1|M0)               r1.3<1>:ud    r72.0<0;1,0>:ud
(W)     mov (1|M0)               r1.4<1>:ud    r73.0<0;1,0>:ud
(W)     mov (1|M0)               r1.5<1>:ud    r74.0<0;1,0>:ud
        sync.nop                             null                             {A@1}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r96.0<0;1,0>:ud  0x17:uw
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r96.0<0;1,0>:ud  0x1F:uw
(W)     mov (1|M0)               r96.0<1>:d   0:w
        sync.nop null {A@1}
(W)     sync.allwr null
(W)     sync.allrd null
// r0 keeps the K step, tile origin and count, two masks and the scale
// shifts. r1 holds the loop limit, row offset and byte strides for tiles 1..3.
(W)     mov (8|M0) r0.0<1>:ud r96.0<1;1,0>:ud
(W)     mov (1|M0) r0.1<1>:ud 0x0F000F00:ud {I@1}
(W)     mov (1|M0) r0.3<1>:ud 0x00F000F0:ud
(W)     shl (1|M0) r6.4<1>:ud r1.2<0;1,0>:ud 2:w
(W)     mov (1|M0) a0.0<1>:ud r6.0<0;1,0>:ud {A@1}
(W)     mov (1|M0) a0.1<1>:ud r6.1<0;1,0>:ud {A@1}
(W)     mov (1|M0) a0.2<1>:ud r6.3<0;1,0>:ud {A@1}
L3912:
// Each 1088-byte IQ4_XS block has a 64-byte header and eight 128-byte
// panels. Load gate and up from independent arena views, then issue the
// first activation reads while the subgroup decodes the weights.
(W)     shr (1|M0) r83.0<1>:ud r0.0<0;1,0>:ud 3:w {A@1}
(W)     and (1|M0) r84.0<1>:ud r0.0<0;1,0>:ud 7:w
(W)     mul (1|M0) r83.0<1>:ud r83.0<0;1,0>:ud 1088:w {I@2}
(W)     shl (1|M0) r85.0<1>:ud r84.0<0;1,0>:ud 7:w {I@2}
(W)     add3 (1|M0) r86.0<1>:d r5.7<0;0>:d r1.3<0;0>:d r83.0<0>:d {I@2}
(W)     add3 (1|M0) r87.0<1>:d r5.6<0;0>:d r1.3<0;0>:d r83.0<0>:d
(W)     send.ugm (1|M0) r79 r86 null:0 a0.1 0x2220D500 {ExBSO,A@2,$0}
(W)     send.ugm (1|M0) r81 r87 null:0 a0.2 0x2220D500 {ExBSO,A@1,$1}
(W)     add3 (1|M0) r88.0<1>:d r86.0<0;0>:d r85.0<0;0>:d 64:w
(W)     add3 (1|M0) r89.0<1>:d r87.0<0;0>:d r85.0<0;0>:d 64:w
(W)     send.ugm (1|M0) r71 r88 null:0 a0.1 0x2240E500 {ExBSO,A@2,$2}
(W)     send.ugm (1|M0) r75 r89 null:0 a0.2 0x2240E500 {ExBSO,A@1,$3}
(W)     mov (1|M0) r90.0<1>:ud r6.4<0;1,0>:ud
(W)     add (1|M0) r91.0<1>:ud r6.4<0;1,0>:ud 256:w
(W)     send.ugm (1|M0) r119 r90 null:0 a0.0 0x2280F500 {ExBSO,A@2,$14}
(W)     send.ugm (1|M0) r111 r91 null:0 a0.0 0x2280F500 {ExBSO,A@1,$15}
// The first header GRF holds d[8] and scales_h[8], the second scales_l[8].
// Combine two high and four low bits per panel before subtracting 32.
(W)     shl (1|M0) r0.5<1>:ud r84.0<0;1,0>:ud 2:w
(W)     shl (1|M0) r0.6<1>:ud r84.0<0;1,0>:ud 1:w
        sync.nop null {A@1}
        sync.allwr ($0,$1)
        sync.nop null {$2.src} // r88 becomes the up scale after the gate send reads its address.
        mov (8|M0) r83.0<1>:ud r79.8<1;1,0>:uw
        mov (8|M0) r84.0<1>:ud r81.8<1;1,0>:uw
        shr (8|M0) r85.0<1>:ud r80.0<1;1,0>:ud r0.5<0;1,0>:ud
        shr (8|M0) r86.0<1>:ud r82.0<1;1,0>:ud r0.5<0;1,0>:ud
        shr (8|M0) r83.0<1>:ud r83.0<1;1,0>:ud r0.6<0;1,0>:ud {I@4}
        shr (8|M0) r84.0<1>:ud r84.0<1;1,0>:ud r0.6<0;1,0>:ud {I@4}
        mov (8|M0) r87.0<1>:f r79.0<1;1,0>:hf
        mov (8|M0) r88.0<1>:f r81.0<1;1,0>:hf
        shl (8|M0) r83.0<1>:ud r83.0<1;1,0>:ud 4:w {I@2}
        shl (8|M0) r84.0<1>:ud r84.0<1;1,0>:ud 4:w {I@2}
        and (8|M0) r83.0<1>:ud r83.0<1;1,0>:ud 48:w {I@2}
        and (8|M0) r84.0<1>:ud r84.0<1;1,0>:ud 48:w {I@2}
        bfn.0xF8 (8|M0) r83.0<1>:ud r85.0<1;0>:ud r0.7<0;0>:ud r83.0<1>:ud {I@2}
        bfn.0xF8 (8|M0) r84.0<1>:ud r86.0<1;0>:ud r0.7<0;0>:ud r84.0<1>:ud {I@2}
        add (8|M0) r83.0<1>:d r83.0<1;1,0>:d -32:w {I@2}
        add (8|M0) r84.0<1>:d r84.0<1;1,0>:d -32:w {I@2}
        sync.nop null {A@1}
        mov (8|M0) r4.0<1>:f r83.0<1;1,0>:d {I@2}
        mov (8|M0) r3.0<1>:f r84.0<1;1,0>:d {I@2}
        sync.nop null {A@1}
        mul (8|M0) r4.0<1>:f r87.0<1;1,0>:f r4.0<1;1,0>:f {F@2}
        mul (8|M0) r3.0<1>:f r88.0<1;1,0>:f r3.0<1;1,0>:f {F@2}
        sync.allwr ($2,$3)
        sync.allrd ($14,$15)
        sync.nop null {A@1}
// Swap the middle nibbles in each 16-bit word. From least significant
// to most significant, [a,b,c,d] becomes [a,c,b,d]. The two selects
// replace bits 8..11 and 4..7, leaving the other nibbles untouched.
        shl (8|M0) r79.0<1>:ud r71.0<1;1,0>:ud 4:w
        shl (8|M0) r80.0<1>:ud r72.0<1;1,0>:ud 4:w
        shl (8|M0) r81.0<1>:ud r73.0<1;1,0>:ud 4:w
        shl (8|M0) r82.0<1>:ud r74.0<1;1,0>:ud 4:w
        shl (8|M0) r83.0<1>:ud r75.0<1;1,0>:ud 4:w
        shl (8|M0) r84.0<1>:ud r76.0<1;1,0>:ud 4:w
        shl (8|M0) r85.0<1>:ud r77.0<1;1,0>:ud 4:w
        shl (8|M0) r86.0<1>:ud r78.0<1;1,0>:ud 4:w
        shr (8|M0) r87.0<1>:ud r71.0<1;1,0>:ud 4:w
        shr (8|M0) r88.0<1>:ud r72.0<1;1,0>:ud 4:w
        shr (8|M0) r89.0<1>:ud r73.0<1;1,0>:ud 4:w
        shr (8|M0) r90.0<1>:ud r74.0<1;1,0>:ud 4:w
        shr (8|M0) r91.0<1>:ud r75.0<1;1,0>:ud 4:w
        shr (8|M0) r92.0<1>:ud r76.0<1;1,0>:ud 4:w
        shr (8|M0) r93.0<1>:ud r77.0<1;1,0>:ud 4:w
        shr (8|M0) r94.0<1>:ud r78.0<1;1,0>:ud 4:w
        bfn.0xCA (8|M0) r71.0<1>:ud r71.0<1;0>:ud r79.0<1;0>:ud r0.1<0>:ud {I@7}
        bfn.0xCA (8|M0) r72.0<1>:ud r72.0<1;0>:ud r80.0<1;0>:ud r0.1<0>:ud
        bfn.0xCA (8|M0) r73.0<1>:ud r73.0<1;0>:ud r81.0<1;0>:ud r0.1<0>:ud
        bfn.0xCA (8|M0) r74.0<1>:ud r74.0<1;0>:ud r82.0<1;0>:ud r0.1<0>:ud
        bfn.0xCA (8|M0) r75.0<1>:ud r75.0<1;0>:ud r83.0<1;0>:ud r0.1<0>:ud
        bfn.0xCA (8|M0) r76.0<1>:ud r76.0<1;0>:ud r84.0<1;0>:ud r0.1<0>:ud
        bfn.0xCA (8|M0) r77.0<1>:ud r77.0<1;0>:ud r85.0<1;0>:ud r0.1<0>:ud
        bfn.0xCA (8|M0) r78.0<1>:ud r78.0<1;0>:ud r86.0<1;0>:ud r0.1<0>:ud
        bfn.0xCA (8|M0) r71.0<1>:ud r71.0<1;0>:ud r87.0<1;0>:ud r0.3<0>:ud {I@7}
        bfn.0xCA (8|M0) r72.0<1>:ud r72.0<1;0>:ud r88.0<1;0>:ud r0.3<0>:ud
        bfn.0xCA (8|M0) r73.0<1>:ud r73.0<1;0>:ud r89.0<1;0>:ud r0.3<0>:ud
        bfn.0xCA (8|M0) r74.0<1>:ud r74.0<1;0>:ud r90.0<1;0>:ud r0.3<0>:ud
        bfn.0xCA (8|M0) r75.0<1>:ud r75.0<1;0>:ud r91.0<1;0>:ud r0.3<0>:ud
        bfn.0xCA (8|M0) r76.0<1>:ud r76.0<1;0>:ud r92.0<1;0>:ud r0.3<0>:ud
        bfn.0xCA (8|M0) r77.0<1>:ud r77.0<1;0>:ud r93.0<1;0>:ud r0.3<0>:ud
        bfn.0xCA (8|M0) r78.0<1>:ud r78.0<1;0>:ud r94.0<1;0>:ud r0.3<0>:ud
// Native SIMD8 lane l owns row first+l. A four-byte source stride picks
// the same byte of each lane's dword. Bytes 0 and 2 give low-plane pairs,
// 1 and 3 high-plane pairs. Each index selects one four-byte SLM word.
// Adjacent table indices occupy consecutive banks. The lookup is a gather.
        shl (8|M0) r79.0<1>:d r71.0<4;1,0>:ub 2:w {I@7}
        shl (8|M0) r80.0<1>:d r71.2<4;1,0>:ub 2:w
        shl (8|M0) r81.0<1>:d r72.0<4;1,0>:ub 2:w
        shl (8|M0) r82.0<1>:d r72.2<4;1,0>:ub 2:w
        shl (8|M0) r83.0<1>:d r73.0<4;1,0>:ub 2:w
        shl (8|M0) r84.0<1>:d r73.2<4;1,0>:ub 2:w
        shl (8|M0) r85.0<1>:d r74.0<4;1,0>:ub 2:w
        shl (8|M0) r86.0<1>:d r74.2<4;1,0>:ub 2:w
        send.slm (8|M0) r103 r79 null:0 0x0 0x02100500 {A@1,$0}
        send.slm (8|M0) r104 r80 null:0 0x0 0x02100500 {$1}
        send.slm (8|M0) r105 r81 null:0 0x0 0x02100500 {$2}
        send.slm (8|M0) r106 r82 null:0 0x0 0x02100500 {$3}
        send.slm (8|M0) r107 r83 null:0 0x0 0x02100500 {$4}
        send.slm (8|M0) r108 r84 null:0 0x0 0x02100500 {$5}
        send.slm (8|M0) r109 r85 null:0 0x0 0x02100500 {$6}
        send.slm (8|M0) r110 r86 null:0 0x0 0x02100500 {$7}
        sync.allrd ($0,$1,$2,$3,$4,$5,$6,$7)
        shl (8|M0) r79.0<1>:d r71.1<4;1,0>:ub 2:w {I@7}
        shl (8|M0) r80.0<1>:d r71.3<4;1,0>:ub 2:w
        shl (8|M0) r81.0<1>:d r72.1<4;1,0>:ub 2:w
        shl (8|M0) r82.0<1>:d r72.3<4;1,0>:ub 2:w
        shl (8|M0) r83.0<1>:d r73.1<4;1,0>:ub 2:w
        shl (8|M0) r84.0<1>:d r73.3<4;1,0>:ub 2:w
        shl (8|M0) r85.0<1>:d r74.1<4;1,0>:ub 2:w
        shl (8|M0) r86.0<1>:d r74.3<4;1,0>:ub 2:w
        sync.allwr ($14,$15) // Finish the activation reads before reusing their scoreboard IDs.
        send.slm (8|M0) r95 r79 null:0 0x0 0x02100500 {A@1,$8}
        send.slm (8|M0) r96 r80 null:0 0x0 0x02100500 {$9}
        send.slm (8|M0) r97 r81 null:0 0x0 0x02100500 {$10}
        send.slm (8|M0) r98 r82 null:0 0x0 0x02100500 {$11}
        send.slm (8|M0) r99 r83 null:0 0x0 0x02100500 {$12}
        send.slm (8|M0) r100 r84 null:0 0x0 0x02100500 {$13}
        send.slm (8|M0) r101 r85 null:0 0x0 0x02100500 {$14}
        send.slm (8|M0) r102 r86 null:0 0x0 0x02100500 {$15}
        sync.allwr ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)
        shl (8|M0) r79.0<1>:d r75.0<4;1,0>:ub 2:w {I@7}
        shl (8|M0) r80.0<1>:d r75.2<4;1,0>:ub 2:w
        shl (8|M0) r81.0<1>:d r76.0<4;1,0>:ub 2:w
        shl (8|M0) r82.0<1>:d r76.2<4;1,0>:ub 2:w
        shl (8|M0) r83.0<1>:d r77.0<4;1,0>:ub 2:w
        shl (8|M0) r84.0<1>:d r77.2<4;1,0>:ub 2:w
        shl (8|M0) r85.0<1>:d r78.0<4;1,0>:ub 2:w
        shl (8|M0) r86.0<1>:d r78.2<4;1,0>:ub 2:w
        send.slm (8|M0) r87 r79 null:0 0x0 0x02100500 {A@1,$0}
        send.slm (8|M0) r88 r80 null:0 0x0 0x02100500 {$1}
        send.slm (8|M0) r89 r81 null:0 0x0 0x02100500 {$2}
        send.slm (8|M0) r90 r82 null:0 0x0 0x02100500 {$3}
        send.slm (8|M0) r91 r83 null:0 0x0 0x02100500 {$4}
        send.slm (8|M0) r92 r84 null:0 0x0 0x02100500 {$5}
        send.slm (8|M0) r93 r85 null:0 0x0 0x02100500 {$6}
        send.slm (8|M0) r94 r86 null:0 0x0 0x02100500 {$7}
        sync.allrd ($0,$1,$2,$3,$4,$5,$6,$7)
        shl (8|M0) r79.0<1>:d r75.1<4;1,0>:ub 2:w {I@7}
        shl (8|M0) r80.0<1>:d r75.3<4;1,0>:ub 2:w
        shl (8|M0) r81.0<1>:d r76.1<4;1,0>:ub 2:w
        shl (8|M0) r82.0<1>:d r76.3<4;1,0>:ub 2:w
        shl (8|M0) r83.0<1>:d r77.1<4;1,0>:ub 2:w
        shl (8|M0) r84.0<1>:d r77.3<4;1,0>:ub 2:w
        shl (8|M0) r85.0<1>:d r78.1<4;1,0>:ub 2:w
        shl (8|M0) r86.0<1>:d r78.3<4;1,0>:ub 2:w
        send.slm (8|M0) r79 r79 null:0 0x0 0x02100500 {A@1,$8}
        send.slm (8|M0) r80 r80 null:0 0x0 0x02100500 {$9}
        send.slm (8|M0) r81 r81 null:0 0x0 0x02100500 {$10}
        send.slm (8|M0) r82 r82 null:0 0x0 0x02100500 {$11}
        send.slm (8|M0) r83 r83 null:0 0x0 0x02100500 {$12}
        send.slm (8|M0) r84 r84 null:0 0x0 0x02100500 {$13}
        send.slm (8|M0) r85 r85 null:0 0x0 0x02100500 {$14}
        send.slm (8|M0) r86 r86 null:0 0x0 0x02100500 {$15}
(W)     sync.allwr null
        dpas.8x8 (8|M0)          r71:f         null:f            r103:hf           r119.0:hf        {$3}
        sync.nop null {$3.dst}
        dpas.8x8 (8|M0)          r71:f         r71:f             r95:hf            r111.0:hf        {$11}
        mad (8|M0)               r23.0<1>:f    r23.0<1;0>:f      r4.0<1;0>:f       r71.0<1>:f       {Compacted,$11.dst}
        mad (8|M0)               r24.0<1>:f    r24.0<1;0>:f      r4.0<1;0>:f       r72.0<1>:f       {Compacted}
        mad (8|M0)               r25.0<1>:f    r25.0<1;0>:f      r4.0<1;0>:f       r73.0<1>:f       {Compacted}
        mad (8|M0)               r26.0<1>:f    r26.0<1;0>:f      r4.0<1;0>:f       r74.0<1>:f       {Compacted}
        mad (8|M0)               r27.0<1>:f    r27.0<1;0>:f      r4.0<1;0>:f       r75.0<1>:f       {Compacted}
        mad (8|M0)               r28.0<1>:f    r28.0<1;0>:f      r4.0<1;0>:f       r76.0<1>:f       {Compacted}
        mad (8|M0)               r29.0<1>:f    r29.0<1;0>:f      r4.0<1;0>:f       r77.0<1>:f       {Compacted}
        mad (8|M0)               r30.0<1>:f    r30.0<1;0>:f      r4.0<1;0>:f       r78.0<1>:f       {Compacted}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$4.dst}
        dpas.8x8 (8|M0)          r71:f         null:f            r87:hf            r119.0:hf        {$2}
        sync.nop                             null                             {Compacted,$2.dst}
        dpas.8x8 (8|M0)          r71:f         r71:f             r79:hf            r111.0:hf        {$12}
        mad (8|M0)               r31.0<1>:f    r31.0<1;0>:f      r3.0<1;0>:f       r71.0<1>:f       {Compacted,$12.dst}
        mad (8|M0)               r32.0<1>:f    r32.0<1;0>:f      r3.0<1;0>:f       r72.0<1>:f       {Compacted}
        mad (8|M0)               r33.0<1>:f    r33.0<1;0>:f      r3.0<1;0>:f       r73.0<1>:f       {Compacted}
        mad (8|M0)               r34.0<1>:f    r34.0<1;0>:f      r3.0<1;0>:f       r74.0<1>:f       {Compacted}
        mad (8|M0)               r35.0<1>:f    r35.0<1;0>:f      r3.0<1;0>:f       r75.0<1>:f       {Compacted}
        mad (8|M0)               r36.0<1>:f    r36.0<1;0>:f      r3.0<1;0>:f       r76.0<1>:f       {Compacted}
        mad (8|M0)               r37.0<1>:f    r37.0<1;0>:f      r3.0<1;0>:f       r77.0<1>:f       {Compacted}
        mad (8|M0)               r38.0<1>:f    r38.0<1;0>:f      r3.0<1;0>:f       r78.0<1>:f       {Compacted}
(~f1.0) goto (8|M0)                          L8504                  L8504
L7272:
        sync.nop null {A@1}
(W)     add (1|M0) r71.0<1>:ud r6.4<0;1,0>:ud r1.5<0;1,0>:ud
(W)     add (1|M0) r72.0<1>:ud r71.0<0;1,0>:ud 256:uw {I@1}
(W)     send.ugm (1|M0) r119 r71 null:0 a0.0 0x2280F500 {ExBSO,A@2,$0}
(W)     send.ugm (1|M0) r111 r72 null:0 a0.0 0x2280F500 {ExBSO,A@1,$13}
        sync.allwr ($0,$13)
        dpas.8x8 (8|M0)          r71:f         null:f            r103:hf           r119.0:hf        {$13}
        sync.allwr                           ($0,$13)
        dpas.8x8 (8|M0)          r71:f         r71:f             r95:hf            r111.0:hf        {$15}
        mad (8|M0)               r15.0<1>:f    r15.0<1;0>:f      r4.0<1;0>:f       r71.0<1>:f       {Compacted,$15.dst}
        mad (8|M0)               r16.0<1>:f    r16.0<1;0>:f      r4.0<1;0>:f       r72.0<1>:f       {Compacted}
        mad (8|M0)               r17.0<1>:f    r17.0<1;0>:f      r4.0<1;0>:f       r73.0<1>:f       {Compacted}
        mad (8|M0)               r18.0<1>:f    r18.0<1;0>:f      r4.0<1;0>:f       r74.0<1>:f       {Compacted}
        mad (8|M0)               r19.0<1>:f    r19.0<1;0>:f      r4.0<1;0>:f       r75.0<1>:f       {Compacted}
        mad (8|M0)               r20.0<1>:f    r20.0<1;0>:f      r4.0<1;0>:f       r76.0<1>:f       {Compacted}
        mad (8|M0)               r21.0<1>:f    r21.0<1;0>:f      r4.0<1;0>:f       r77.0<1>:f       {Compacted}
        mad (8|M0)               r22.0<1>:f    r22.0<1;0>:f      r4.0<1;0>:f       r78.0<1>:f       {Compacted}
        sync.nop                             null                             {Compacted,A@1}
        dpas.8x8 (8|M0)          r71:f         null:f            r87:hf            r119.0:hf        {$14}
        dpas.8x8 (8|M0)          r71:f         r71:f             r79:hf            r111.0:hf        {$14}
        mad (8|M0)               r7.0<1>:f     r7.0<1;0>:f       r3.0<1;0>:f       r71.0<1>:f       {Compacted,$14.dst}
        mad (8|M0)               r8.0<1>:f     r8.0<1;0>:f       r3.0<1;0>:f       r72.0<1>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     r9.0<1;0>:f       r3.0<1;0>:f       r73.0<1>:f       {Compacted}
        mad (8|M0)               r10.0<1>:f    r10.0<1;0>:f      r3.0<1;0>:f       r74.0<1>:f       {Compacted}
        mad (8|M0)               r11.0<1>:f    r11.0<1;0>:f      r3.0<1;0>:f       r75.0<1>:f       {Compacted}
        mad (8|M0)               r12.0<1>:f    r12.0<1;0>:f      r3.0<1;0>:f       r76.0<1>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r13.0<1;0>:f      r3.0<1;0>:f       r77.0<1>:f       {Compacted}
        mad (8|M0)               r14.0<1>:f    r14.0<1;0>:f      r3.0<1;0>:f       r78.0<1>:f       {Compacted}
(~f0.1) goto (8|M0)                          L8504                  L8504
L7688:
        sync.nop null {A@1}
(W)     add (1|M0) r71.0<1>:ud r6.4<0;1,0>:ud r1.6<0;1,0>:ud
(W)     add (1|M0) r72.0<1>:ud r71.0<0;1,0>:ud 256:uw {I@1}
(W)     send.ugm (1|M0) r119 r71 null:0 a0.0 0x2280F500 {ExBSO,A@2,$0}
(W)     send.ugm (1|M0) r111 r72 null:0 a0.0 0x2280F500 {ExBSO,A@1,$13}
        sync.allwr ($0,$13)
        dpas.8x8 (8|M0)          r71:f         null:f            r103:hf           r119.0:hf        {$0}
        sync.allwr                           ($0,$15)
        dpas.8x8 (8|M0)          r71:f         r71:f             r95:hf            r111.0:hf        {$14}
        mad (8|M0)               r39.0<1>:f    r39.0<1;0>:f      r4.0<1;0>:f       r71.0<1>:f       {Compacted,$14.dst}
        mad (8|M0)               r40.0<1>:f    r40.0<1;0>:f      r4.0<1;0>:f       r72.0<1>:f       {Compacted}
        mad (8|M0)               r41.0<1>:f    r41.0<1;0>:f      r4.0<1;0>:f       r73.0<1>:f       {Compacted}
        mad (8|M0)               r42.0<1>:f    r42.0<1;0>:f      r4.0<1;0>:f       r74.0<1>:f       {Compacted}
        mad (8|M0)               r43.0<1>:f    r43.0<1;0>:f      r4.0<1;0>:f       r75.0<1>:f       {Compacted}
        mad (8|M0)               r44.0<1>:f    r44.0<1;0>:f      r4.0<1;0>:f       r76.0<1>:f       {Compacted}
        mad (8|M0)               r45.0<1>:f    r45.0<1;0>:f      r4.0<1;0>:f       r77.0<1>:f       {Compacted}
        mad (8|M0)               r46.0<1>:f    r46.0<1;0>:f      r4.0<1;0>:f       r78.0<1>:f       {Compacted}
        sync.nop                             null                             {Compacted,A@1}
        dpas.8x8 (8|M0)          r71:f         null:f            r87:hf            r119.0:hf        {$13}
        dpas.8x8 (8|M0)          r71:f         r71:f             r79:hf            r111.0:hf        {$13}
        mad (8|M0)               r47.0<1>:f    r47.0<1;0>:f      r3.0<1;0>:f       r71.0<1>:f       {Compacted,$13.dst}
        mad (8|M0)               r48.0<1>:f    r48.0<1;0>:f      r3.0<1;0>:f       r72.0<1>:f       {Compacted}
        mad (8|M0)               r49.0<1>:f    r49.0<1;0>:f      r3.0<1;0>:f       r73.0<1>:f       {Compacted}
        mad (8|M0)               r50.0<1>:f    r50.0<1;0>:f      r3.0<1;0>:f       r74.0<1>:f       {Compacted}
        mad (8|M0)               r51.0<1>:f    r51.0<1;0>:f      r3.0<1;0>:f       r75.0<1>:f       {Compacted}
        mad (8|M0)               r52.0<1>:f    r52.0<1;0>:f      r3.0<1;0>:f       r76.0<1>:f       {Compacted}
        mad (8|M0)               r53.0<1>:f    r53.0<1;0>:f      r3.0<1;0>:f       r77.0<1>:f       {Compacted}
        mad (8|M0)               r54.0<1>:f    r54.0<1;0>:f      r3.0<1;0>:f       r78.0<1>:f       {Compacted}
(~f0.0) goto (8|M0)                          L8504                  L8504
L8104:
        sync.nop null {A@1}
(W)     add (1|M0) r71.0<1>:ud r6.4<0;1,0>:ud r1.7<0;1,0>:ud
(W)     add (1|M0) r72.0<1>:ud r71.0<0;1,0>:ud 256:uw {I@1}
(W)     send.ugm (1|M0) r119 r71 null:0 a0.0 0x2280F500 {ExBSO,A@2,$0}
(W)     send.ugm (1|M0) r111 r72 null:0 a0.0 0x2280F500 {ExBSO,A@1,$13}
        sync.allwr ($0,$13)
        dpas.8x8 (8|M0)          r71:f         null:f            r103:hf           r119.0:hf        {$15}
        sync.allwr                           ($14,$15)
        dpas.8x8 (8|M0)          r71:f         r71:f             r95:hf            r111.0:hf        {$13}
        mad (8|M0)               r55.0<1>:f    r55.0<1;0>:f      r4.0<1;0>:f       r71.0<1>:f       {Compacted,$13.dst}
        mad (8|M0)               r56.0<1>:f    r56.0<1;0>:f      r4.0<1;0>:f       r72.0<1>:f       {Compacted}
        mad (8|M0)               r57.0<1>:f    r57.0<1;0>:f      r4.0<1;0>:f       r73.0<1>:f       {Compacted}
        mad (8|M0)               r58.0<1>:f    r58.0<1;0>:f      r4.0<1;0>:f       r74.0<1>:f       {Compacted}
        mad (8|M0)               r59.0<1>:f    r59.0<1;0>:f      r4.0<1;0>:f       r75.0<1>:f       {Compacted}
        mad (8|M0)               r60.0<1>:f    r60.0<1;0>:f      r4.0<1;0>:f       r76.0<1>:f       {Compacted}
        mad (8|M0)               r61.0<1>:f    r61.0<1;0>:f      r4.0<1;0>:f       r77.0<1>:f       {Compacted}
        mad (8|M0)               r62.0<1>:f    r62.0<1;0>:f      r4.0<1;0>:f       r78.0<1>:f       {Compacted}
        sync.nop                             null                             {Compacted,A@1}
        dpas.8x8 (8|M0)          r71:f         null:f            r87:hf            r119.0:hf        {$0}
        dpas.8x8 (8|M0)          r71:f         r71:f             r79:hf            r111.0:hf        {$0}
        mad (8|M0)               r63.0<1>:f    r63.0<1;0>:f      r3.0<1;0>:f       r71.0<1>:f       {Compacted,$0.dst}
        mad (8|M0)               r64.0<1>:f    r64.0<1;0>:f      r3.0<1;0>:f       r72.0<1>:f       {Compacted}
        mad (8|M0)               r65.0<1>:f    r65.0<1;0>:f      r3.0<1;0>:f       r73.0<1>:f       {Compacted}
        mad (8|M0)               r66.0<1>:f    r66.0<1;0>:f      r3.0<1;0>:f       r74.0<1>:f       {Compacted}
        mad (8|M0)               r67.0<1>:f    r67.0<1;0>:f      r3.0<1;0>:f       r75.0<1>:f       {Compacted}
        mad (8|M0)               r68.0<1>:f    r68.0<1;0>:f      r3.0<1;0>:f       r76.0<1>:f       {Compacted}
        mad (8|M0)               r69.0<1>:f    r69.0<1;0>:f      r3.0<1;0>:f       r77.0<1>:f       {Compacted}
        mad (8|M0)               r70.0<1>:f    r70.0<1;0>:f      r3.0<1;0>:f       r78.0<1>:f       {Compacted}
L8504:
        join (8|M0)                          L8600
L8520:
        sync.nop                             null                             {Compacted,F@1}
(W)     add (1|M0) r0.0<1>:ud r0.0<0;1,0>:ud 1:w
(W)     add (1|M0) r6.4<1>:ud r6.4<0;1,0>:ud 512:w
(W)     cmp (8|M0) (lt)f1.1 null<1>:ud r0.0<0;1,0>:ud r1.1<0;1,0>:ud {I@2}
(f1.1)  goto.b (8|M0)                        L8600                  L3912
L8600:
        join (8|M0)                          L17032
L8616:
// The two retained CT accumulators now hold gate and up of the same eight channels.
// The matrix loop and its per-projection FMA order are unchanged. Retire its sends
// before reusing temporary registers for the exact SiLU and FP16 packing epilogue.
(W)     sync.allrd                           null
(W)     sync.allwr                           null
(W)     mov (1|M0)               r80.0<1>:ud   r5.0<0;1,0>:ud
(W)     shr (1|M0)               r81.0<1>:ud   r5.5<0;1,0>:ud    1:w
        sync.nop                             null                             {A@1}
(W)     mul (1|M0)               r80.0<1>:ud   r80.0<0;1,0>:ud   r81.0<0;1,0>:uw
(W)     shr (1|M0)               r82.0<1>:ud   r6.7<0;1,0>:ud    5:w
(W)     shr (1|M0)               r83.0<1>:ud   r6.7<0;1,0>:ud    4:w
(W)     and (1|M0)               r84.0<1>:ud   r6.7<0;1,0>:ud    15:ud
        sync.nop                             null                             {A@1}
(W)     shl (1|M0)               r82.0<1>:ud   r82.0<0;1,0>:ud   7:w
(W)     and (1|M0)               r83.0<1>:ud   r83.0<0;1,0>:ud   1:ud
(W)     shr (1|M0)               r84.0<1>:ud   r84.0<0;1,0>:ud   1:w
        sync.nop                             null                             {A@1}
(W)     shl (1|M0)               r83.0<1>:ud   r83.0<0;1,0>:ud   6:w
(W)     add (1|M0)               r80.0<1>:ud   r80.0<0;1,0>:ud   r82.0<0;1,0>:ud
        sync.nop                             null                             {A@1}
(W)     add3 (1|M0)              r80.0<1>:ud   r80.0<0;0>:ud     r83.0<0;0>:ud     r84.0<0>:ud
(W)     add (1|M0)               r85.0<1>:ud   r0.4<0;1,0>:ud  -r0.2<0;1,0>:ud
        sync.nop                             null                             {A@1}
(W)     shl (1|M0)               r80.0<1>:ud   r80.0<0;1,0>:ud   2:w
(W)     shl (1|M0)               r81.0<1>:ud   r5.5<0;1,0>:ud    4:w
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:ud
        sync.nop                             null                             {A@1}
// FP16 channel/2 is a dword index; channel&1 selects its half. A native SIMD8
// conversion packs eight adjacent channels into four dwords. Each entry advances
// eight dwords, and each 16-channel half advances 64: identical to the existing
// down operands. All eight entries are written, including the repeated input tail.
LJointTile0:
        mul (8|M0)               r71.0<1>:f    r23.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r23.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r31.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   0:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
        mul (8|M0)               r71.0<1>:f    r24.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r24.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r32.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   32:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
        mul (8|M0)               r71.0<1>:f    r25.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r25.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r33.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   64:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
        mul (8|M0)               r71.0<1>:f    r26.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r26.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r34.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   96:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
        mul (8|M0)               r71.0<1>:f    r27.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r27.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r35.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   128:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
        mul (8|M0)               r71.0<1>:f    r28.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r28.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r36.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   160:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
        mul (8|M0)               r71.0<1>:f    r29.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r29.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r37.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   192:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
        mul (8|M0)               r71.0<1>:f    r30.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r30.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r38.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   224:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
LJointTile1:
(W)     cmp (1|M0)    (gt)f0.0   null<1>:ud    r85.0<0;1,0>:ud   8:ud
(W&~f0.0) jmpi                              L17032
(W)     add (1|M0)               r80.0<1>:ud   r80.0<0;1,0>:ud   r81.0<0;1,0>:ud
        sync.nop                             null                             {I@1}
        mul (8|M0)               r71.0<1>:f    r15.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r15.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r7.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   0:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
        mul (8|M0)               r71.0<1>:f    r16.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r16.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r8.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   32:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
        mul (8|M0)               r71.0<1>:f    r17.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r17.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r9.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   64:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
        mul (8|M0)               r71.0<1>:f    r18.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r18.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r10.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   96:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
        mul (8|M0)               r71.0<1>:f    r19.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r19.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r11.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   128:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
        mul (8|M0)               r71.0<1>:f    r20.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r20.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r12.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   160:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
        mul (8|M0)               r71.0<1>:f    r21.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r21.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r13.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   192:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
        mul (8|M0)               r71.0<1>:f    r22.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r22.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r14.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   224:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
LJointTile2:
(W)     cmp (1|M0)    (gt)f0.0   null<1>:ud    r85.0<0;1,0>:ud   16:ud
(W&~f0.0) jmpi                              L17032
(W)     add (1|M0)               r80.0<1>:ud   r80.0<0;1,0>:ud   r81.0<0;1,0>:ud
        sync.nop                             null                             {I@1}
        mul (8|M0)               r71.0<1>:f    r39.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r39.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r47.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   0:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
        mul (8|M0)               r71.0<1>:f    r40.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r40.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r48.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   32:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
        mul (8|M0)               r71.0<1>:f    r41.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r41.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r49.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   64:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
        mul (8|M0)               r71.0<1>:f    r42.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r42.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r50.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   96:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
        mul (8|M0)               r71.0<1>:f    r43.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r43.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r51.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   128:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
        mul (8|M0)               r71.0<1>:f    r44.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r44.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r52.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   160:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
        mul (8|M0)               r71.0<1>:f    r45.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r45.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r53.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   192:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
        mul (8|M0)               r71.0<1>:f    r46.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r46.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r54.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   224:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
LJointTile3:
(W)     cmp (1|M0)    (gt)f0.0   null<1>:ud    r85.0<0;1,0>:ud   24:ud
(W&~f0.0) jmpi                              L17032
(W)     add (1|M0)               r80.0<1>:ud   r80.0<0;1,0>:ud   r81.0<0;1,0>:ud
        sync.nop                             null                             {I@1}
        mul (8|M0)               r71.0<1>:f    r55.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r55.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r63.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   0:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
        mul (8|M0)               r71.0<1>:f    r56.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r56.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r64.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   32:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
        mul (8|M0)               r71.0<1>:f    r57.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r57.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r65.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   64:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
        mul (8|M0)               r71.0<1>:f    r58.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r58.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r66.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   96:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
        mul (8|M0)               r71.0<1>:f    r59.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r59.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r67.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   128:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
        mul (8|M0)               r71.0<1>:f    r60.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r60.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r68.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   160:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
        mul (8|M0)               r71.0<1>:f    r61.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r61.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r69.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   192:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
        mul (8|M0)               r71.0<1>:f    r62.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r72.0<1>:f    r71.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r73.0<1>:f    r72.0<1;1,0>:f    1.0:f
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r74.0<1>:f    r73.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r75.0<1>:f    r62.0<1;1,0>:f    r74.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r70.0<1;1,0>:f
        sync.nop                             null                             {F@1}
        mov (8|M0)               r76.0<1>:hf   r75.0<1;1,0>:f
(W)     add (1|M0)               r77.0<1>:ud   r80.0<0;1,0>:ud   224:ud
        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r77     r76:1   a0.0        0x2200B504           {ExBSO,$2} // store.ugm.d32x4t.a32
        sync.nop                             null                             {$2.src}
L17032:
        join (8|M0)                          L17048
L17048:
(W)     mov (8|M0)               r112.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r112    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L17072:
(W)     mov (8|M0)              null<1>:ud    0xBA77EF6A:ud
(W)     mov (8|M0)              null<1>:ud    0x636F38F6:ud
(W)     mov (8|M0)              null<1>:ud    0x0:ud
(W)     mov (8|M0)              null<1>:ud    0x1:ud
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
