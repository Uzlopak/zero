L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x80:ud              {I@2}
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
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x024844FD           {A@1,$2} // wr:1h+0, rd:4; oword aligned block read x8
(W)     mov (8|M0)               r56.0<1>:ud   r0.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($0,$2)
(W)     mov (2|M0)               r2.0<1>:f     r6.0<1;1,0>:f                    {Compacted,A@1}
(W)     mov (1|M0)               r72.1<1>:d    r56.6<0;1,0>:d                   {I@2}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r23      r2      null:0  0x0            0x02109580           {$3} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r23.0<0;1,0>:ud   r6.6<0;1,0>:ud   {$3.dst}
(W&~f0.0) cmp (16|M0) (ge)f0.0   null<1>:d     r72.1<0;1,0>:ud   r23.1<0;1,0>:ud  {I@2}
(W&~f0.0) cmp (16|M0) (gt)f0.0   null<1>:d     r23.1<0;1,0>:ud   r6.7<0;1,0>:ud
(f0.0)  goto (16|M0)                         L22448                  L22448
L424:
(W)     add (1|M0)               r2.0<1>:d     r23.0<0;1,0>:d    -r6.6<0;1,0>:d   {Compacted}
(W)     add (1|M0)               r2.1<1>:d     r6.7<0;1,0>:d     -r23.1<0;1,0>:d
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r2.0<0;1,0>:ud    r2.1<0;1,0>:ud   {I@1}
(f0.0)  goto (16|M0)                         L22448                  L22448
L480:
(W)     mov (1|M0)               r23.3<1>:d    r56.1<0;1,0>:d
(W)     shr (1|M0)               r23.2<1>:ud   r6.2<0;1,0>:ud    3:w
(W)     mov (1|M0)               a0.0<1>:ud    r8.3<0;1,0>:d                    {A@1}
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r23.3<0;1,0>:ud   r23.2<0;1,0>:ud  {I@2}
(W)     shl (1|M0)               r68.2<1>:d    r23.3<0;1,0>:d    3:w
(W)     add (1|M0)               r2.0<1>:d     r23.3<0;1,0>:d    -r23.2<0;1,0>:d
(W)     cmp (1|M0)    (lt)f1.1   r3.0<1>:ud    r23.3<0;1,0>:ud   r23.2<0;1,0>:ud  {$1.dst}
(W&f1.0) sel (1|M0)              r57.4<1>:d    r68.2<0;1,0>:d    r2.0<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r2.0<1>:ud    8:w
(W&f1.0) sel (1|M0)              r4.6<1>:d     r6.2<0;1,0>:d     r6.3<0;1,0>:d
(W)     shl (1|M0)               r57.0<1>:d    r6.4<0;1,0>:d     -r3.0<0;1,0>:d   {Compacted,I@4}
(W)     send.ugm (1|M0)          r3       r2      null:0  a0.0        0x22109500           {ExBSO,A@1,$4} // wr:1+0, rd:1; load.ugm.d32x2t.a32.bss[a0.0]
(W)     mov (8|M0)               r25.0<1>:w    0x76543210:v
(W)     mul (1|M0)               acc0.0<1>:d   r72.1<0;1,0>:d    r4.12<0;1,0>:uw
(W)     mach (1|M0)              r68.0<1>:d    r72.1<0;1,0>:d    r4.6<0;1,0>:d
(W)     mov (1|M0)               r72.12<1>:w   r25.0<0;1,0>:w                   {I@3}
(W)     add (1|M0)               r68.6<1>:d    r68.0<0;1,0>:d    r57.4<0;1,0>:d   {I@2}
        mov (16|M0)              r30.0<1>:d    r1.0<1;1,0>:uw
(W)     mov (1|M0)               r57.1<1>:d    r72.12<0;1,0>:uw                 {I@3}
(W)     mul (1|M0)               acc0.0<1>:d   r68.6<0;1,0>:d    r57.0<0;1,0>:uw  {Compacted,I@3}
(W)     add (1|M0)               r23.4<1>:d    r30.0<0;1,0>:d    -r57.1<0;1,0>:d  {I@2}
(W)     mach (1|M0)              r73.0<1>:d    r68.6<0;1,0>:d    r57.0<0;1,0>:d   {Compacted}
(W)     add (8|M0)               r25.8<1>:w    r25.0<1;1,0>:w    8:w
(W)     add (1|M0)               r23.5<1>:d    r73.0<0;1,0>:d    r23.4<0;1,0>:d   {I@2}
(W)     mov (2|M0)               r24.0<1>:f    r3.0<1;1,0>:f                    {Compacted,$4.dst}
(f1.0)  goto (16|M0)                         L960                  L960
L864:
(W)     shl (1|M0)               r2.0<1>:d     r23.5<0;1,0>:d    2:w               {Compacted,I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r7.7<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.0<1>:d     r2.0<0;1,0>:d     512:w               {Compacted}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r26      r3      null:0  a0.0        0x2220D500           {ExBSO,$5} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r46      r6      null:0  a0.0        0x2220D500           {ExBSO,A@1,$6} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        goto (16|M0)                         L960                  L1880
L960:
        join (16|M0)                         L1880
L976:
(W)     add3 (1|M0)              r2.0<1>:d     r68.0<0;0>:d      r57.4<0;0>:d      1:w
(W)     add3 (1|M0)              r2.1<1>:d     r68.0<0;0>:d      r57.4<0;0>:d      2:w
(W)     add3 (1|M0)              r2.2<1>:d     r68.0<0;0>:d      r57.4<0;0>:d      3:w
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r57.0<0;1,0>:uw  {Compacted,I@3}
(W)     add3 (1|M0)              r3.1<1>:d     r68.0<0;0>:d      r57.4<0;0>:d      4:w               {$5.src}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r57.0<0;1,0>:d   {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.1<0;1,0>:d     r57.0<0;1,0>:uw  {Compacted,I@5}
(W)     add3 (1|M0)              r3.2<1>:d     r68.0<0;0>:d      r57.4<0;0>:d      5:w
(W)     mach (1|M0)              r6.0<1>:d     r2.1<0;1,0>:d     r57.0<0;1,0>:d   {Compacted,$6.src}
(W)     mul (1|M0)               acc0.0<1>:d   r2.2<0;1,0>:d     r57.0<0;1,0>:uw  {Compacted,I@7}
(W)     add3 (1|M0)              r3.3<1>:d     r68.0<0;0>:d      r57.4<0;0>:d      6:w
(W)     mach (1|M0)              r9.0<1>:d     r2.2<0;1,0>:d     r57.0<0;1,0>:d   {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r3.1<0;1,0>:d     r57.0<0;1,0>:uw  {Compacted,I@7}
(W)     add3 (1|M0)              r4.6<1>:d     r68.0<0;0>:d      r57.4<0;0>:d      7:w
(W)     mach (1|M0)              r10.0<1>:d    r3.1<0;1,0>:d     r57.0<0;1,0>:d   {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r3.2<0;1,0>:d     r57.0<0;1,0>:uw  {Compacted,I@7}
(W)     mach (1|M0)              r11.0<1>:d    r3.2<0;1,0>:d     r57.0<0;1,0>:d   {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r3.3<0;1,0>:d     r57.0<0;1,0>:uw  {Compacted,I@7}
(W)     mach (1|M0)              r12.0<1>:d    r3.3<0;1,0>:d     r57.0<0;1,0>:d   {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r4.6<0;1,0>:d     r57.0<0;1,0>:uw  {Compacted,I@6}
(W)     mach (1|M0)              r13.0<1>:d    r4.6<0;1,0>:d     r57.0<0;1,0>:d   {Compacted}
(W)     add (1|M0)               r5.2<1>:d     r3.0<0;1,0>:d     r23.4<0;1,0>:d
(W)     add (1|M0)               r2.0<1>:d     r6.0<0;1,0>:d     r23.4<0;1,0>:d   {Compacted}
(W)     add (1|M0)               r2.1<1>:d     r9.0<0;1,0>:d     r23.4<0;1,0>:d
(W)     add (1|M0)               r2.2<1>:d     r10.0<0;1,0>:d    r23.4<0;1,0>:d   {I@7}
(W)     add (1|M0)               r2.3<1>:d     r11.0<0;1,0>:d    r23.4<0;1,0>:d   {I@7}
(W)     add (1|M0)               r2.4<1>:d     r12.0<0;1,0>:d    r23.4<0;1,0>:d   {I@7}
(W)     add (1|M0)               r2.5<1>:d     r13.0<0;1,0>:d    r23.4<0;1,0>:d   {I@7}
(W)     shl (1|M0)               r2.6<1>:d     r23.5<0;1,0>:d    2:w
(W)     mov (1|M0)               a0.0<1>:ud    r7.3<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r2.7<1>:d     r5.2<0;1,0>:d     2:w               {I@7}
(W)     shl (1|M0)               r8.3<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@7}
(W)     shl (1|M0)               r8.4<1>:d     r2.1<0;1,0>:d     2:w               {I@7}
(W)     shl (1|M0)               r4.6<1>:d     r2.2<0;1,0>:d     2:w               {I@7}
(W)     shl (1|M0)               r3.0<1>:d     r2.3<0;1,0>:d     2:w               {Compacted,I@7}
(W)     shl (1|M0)               r3.1<1>:d     r2.4<0;1,0>:d     2:w               {I@7}
(W)     shl (1|M0)               r3.2<1>:d     r2.5<0;1,0>:d     2:w               {I@7}
(W)     mov (1|M0)               r6.0<1>:ud    r2.6<0;1,0>:ud                   {I@7}
(W)     add (1|M0)               r9.0<1>:d     r2.6<0;1,0>:d     512:w               {Compacted}
(W)     mov (1|M0)               r10.0<1>:ud   r2.7<0;1,0>:ud                   {I@7}
(W)     add (1|M0)               r11.0<1>:d    r2.7<0;1,0>:d     512:w               {Compacted}
(W)     mov (1|M0)               r12.0<1>:ud   r8.3<0;1,0>:ud                   {I@7}
(W)     add (1|M0)               r13.0<1>:d    r8.3<0;1,0>:d     512:w               {Compacted}
(W)     mov (1|M0)               r14.0<1>:ud   r8.4<0;1,0>:ud                   {I@7}
(W)     add (1|M0)               r15.0<1>:d    r8.4<0;1,0>:d     512:w               {Compacted}
(W)     mov (1|M0)               r16.0<1>:ud   r4.6<0;1,0>:ud
(W)     add (1|M0)               r17.0<1>:d    r4.6<0;1,0>:d     512:w               {Compacted}
(W)     mov (1|M0)               r18.0<1>:f    r3.0<0;1,0>:f                    {Compacted}
(W)     add (1|M0)               r19.0<1>:d    r3.0<0;1,0>:d     512:w               {Compacted}
(W)     mov (1|M0)               r20.0<1>:ud   r3.1<0;1,0>:ud
(W)     add (1|M0)               r21.0<1>:d    r3.1<0;1,0>:d     512:w               {Compacted}
(W)     mov (1|M0)               r22.0<1>:ud   r3.2<0;1,0>:ud
(W)     add (1|M0)               r2.0<1>:d     r3.2<0;1,0>:d     512:w               {Compacted}
(W)     send.ugm (1|M0)          r26      r6      null:0  a0.0        0x2220D500           {ExBSO,$5} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r46      r9      null:0  a0.0        0x2220D500           {ExBSO,$6} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r78      r10     null:0  a0.0        0x2220D500           {ExBSO,$7} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r48      r11     null:0  a0.0        0x2220D500           {ExBSO,$8} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r42      r12     null:0  a0.0        0x2220D500           {ExBSO,A@7,$9} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r50      r13     null:0  a0.0        0x2220D500           {ExBSO,A@7,$10} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r74      r14     null:0  a0.0        0x2220D500           {ExBSO,A@7,$11} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r52      r15     null:0  a0.0        0x2220D500           {ExBSO,A@7,$12} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r38      r16     null:0  a0.0        0x2220D500           {ExBSO,A@7,$13} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r54      r17     null:0  a0.0        0x2220D500           {ExBSO,A@6,$14} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r70      r18     null:0  a0.0        0x2220D500           {ExBSO,$15} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r60      r19     null:0  a0.0        0x2220D500           {ExBSO,A@5,$0} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r58      r20     null:0  a0.0        0x2220D500           {ExBSO,A@4,$1} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r64      r21     null:0  a0.0        0x2220D500           {ExBSO,A@3,$2} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r62      r22     null:0  a0.0        0x2220D500           {ExBSO,A@2,$3} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r66      r2      null:0  a0.0        0x2220D500           {ExBSO,A@1,$4} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
L1880:
        join (16|M0)                         L22448
L1896:
        mul (16|M0)              acc0.0<1>:f   r46.0<1;1,0>:f    r46.0<1;1,0>:f   {Compacted,$6.dst}
        cmp (16|M0)   (eq)f0.0   null<1>:w     r25.0<1;1,0>:w    0:w
        sync.allrd                           ($7,$8)
        mad (16|M0)              r10.0<1>:f    acc0.0<1;0>:f     r26.0<1;0>:f      r26.0<1>:f       {$5.dst}
(W)     shl (1|M0)               r13.4<1>:d    r56.8<0;1,0>:ub   2:w               {$10.src}
// Query SLM word 8*subgroup+head. The KV path retains its one-head stride.
(W&f1.0) shl (1|M0)             r13.4<1>:d    r13.4<0;1,0>:d    3:w {I@1}
// Gather alternate words as integers. FP additions use aligned regions,
// keeping the same odd/even pairs at every level of the sum16 tree.
(W)     mov (8|M0)               r90.0<1>:ud   r10.0<2;1,0>:ud                  {F@1}
(W)     mov (8|M0)               r91.0<1>:ud   r10.1<2;1,0>:ud
(W)     add (8|M0)               r92.0<1>:f    r90.0<1;1,0>:f    r91.0<1;1,0>:f   {I@1}
        sync.nop                             null                             {$9.src}
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (4|M0)               r90.0<1>:ud   r92.0<2;1,0>:ud                  {F@1}
(W)     mov (4|M0)               r91.0<1>:ud   r92.1<2;1,0>:ud
(W)     add (4|M0)               r92.0<1>:f    r90.0<1;1,0>:f    r91.0<1;1,0>:f   {I@1}
(W)     add (1|M0)               r5.2<1>:f     r92.0<0;1,0>:f    r92.1<0;1,0>:f   {F@1}
(W)     add (1|M0)               r9.0<1>:f    r92.2<0;1,0>:f    r92.3<0;1,0>:f
// A uniform subgroup always has lane zero. Collect one sum per head
// in r101, then publish the whole SIMD8 row in one SLM store.
(W)     add (1|M0)               r101.0<1>:f   r5.2<0;1,0>:f    r9.0<0;1,0>:f {F@1}
(W&f1.0) jmpi L2328
(W)     mov (1|M0)               r10.0<1>:ud   r13.4<0;1,0>:ud
(W)     send.slm (1|M0)          null     r10     r101:1   0x0            0x02008504           {A@1,$6}
(W)     jmpi L4896
L2328:
        mul (16|M0)              acc0.0<1>:f   r48.0<1;1,0>:f    r48.0<1;1,0>:f   {Compacted,$8.dst}
        sync.nop                             null                             {Compacted,$6.src}
        mad (16|M0)              r10.0<1>:f    acc0.0<1;0>:f     r78.0<1;0>:f      r78.0<1>:f       {$7.dst}
(W)     mov (8|M0)               r90.0<1>:ud   r10.0<2;1,0>:ud                  {F@1}
(W)     mov (8|M0)               r91.0<1>:ud   r10.1<2;1,0>:ud
(W)     add (8|M0)               r92.0<1>:f    r90.0<1;1,0>:f    r91.0<1;1,0>:f   {I@1}
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (4|M0)               r90.0<1>:ud   r92.0<2;1,0>:ud                  {F@1}
(W)     mov (4|M0)               r91.0<1>:ud   r92.1<2;1,0>:ud
(W)     add (4|M0)               r92.0<1>:f    r90.0<1;1,0>:f    r91.0<1;1,0>:f   {I@1}
(W)     add (1|M0)               r5.2<1>:f     r92.0<0;1,0>:f    r92.1<0;1,0>:f   {F@1}
(W)     add (1|M0)               r9.0<1>:f    r92.2<0;1,0>:f    r92.3<0;1,0>:f
(W)     add (1|M0)               r101.1<1>:f     r5.2<0;1,0>:f     r9.0<0;1,0>:f    {F@1}
L2696:
        mul (16|M0)              acc0.0<1>:f   r50.0<1;1,0>:f    r50.0<1;1,0>:f   {Compacted,$10.dst}
        sync.nop                             null                             {Compacted,$5.src}
        mad (16|M0)              r10.0<1>:f    acc0.0<1;0>:f     r42.0<1;0>:f      r42.0<1>:f       {$9.dst}
(W)     mov (8|M0)               r90.0<1>:ud   r10.0<2;1,0>:ud                  {F@1}
(W)     mov (8|M0)               r91.0<1>:ud   r10.1<2;1,0>:ud
(W)     add (8|M0)               r92.0<1>:f    r90.0<1;1,0>:f    r91.0<1;1,0>:f   {I@1}
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (4|M0)               r90.0<1>:ud   r92.0<2;1,0>:ud                  {F@1}
(W)     mov (4|M0)               r91.0<1>:ud   r92.1<2;1,0>:ud
(W)     add (4|M0)               r92.0<1>:f    r90.0<1;1,0>:f    r91.0<1;1,0>:f   {I@1}
(W)     add (1|M0)               r5.2<1>:f     r92.0<0;1,0>:f    r92.1<0;1,0>:f   {F@1}
(W)     add (1|M0)               r9.0<1>:f    r92.2<0;1,0>:f    r92.3<0;1,0>:f
(W)     add (1|M0)               r101.2<1>:f     r5.2<0;1,0>:f     r9.0<0;1,0>:f    {F@1}
L3064:
        mul (16|M0)              acc0.0<1>:f   r52.0<1;1,0>:f    r52.0<1;1,0>:f   {Compacted,$12.dst}
        sync.nop                             null                             {Compacted,$7.src}
        mad (16|M0)              r10.0<1>:f    acc0.0<1;0>:f     r74.0<1;0>:f      r74.0<1>:f       {$11.dst}
(W)     mov (8|M0)               r90.0<1>:ud   r10.0<2;1,0>:ud                  {F@1}
(W)     mov (8|M0)               r91.0<1>:ud   r10.1<2;1,0>:ud
(W)     add (8|M0)               r92.0<1>:f    r90.0<1;1,0>:f    r91.0<1;1,0>:f   {I@1}
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (4|M0)               r90.0<1>:ud   r92.0<2;1,0>:ud                  {F@1}
(W)     mov (4|M0)               r91.0<1>:ud   r92.1<2;1,0>:ud
(W)     add (4|M0)               r92.0<1>:f    r90.0<1;1,0>:f    r91.0<1;1,0>:f   {I@1}
(W)     add (1|M0)               r5.2<1>:f     r92.0<0;1,0>:f    r92.1<0;1,0>:f   {F@1}
(W)     add (1|M0)               r9.0<1>:f    r92.2<0;1,0>:f    r92.3<0;1,0>:f
(W)     add (1|M0)               r101.3<1>:f     r5.2<0;1,0>:f     r9.0<0;1,0>:f    {F@1}
L3432:
        mul (16|M0)              acc0.0<1>:f   r54.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted,$14.dst}
        sync.nop                             null                             {Compacted,$8.src}
        mad (16|M0)              r10.0<1>:f    acc0.0<1;0>:f     r38.0<1;0>:f      r38.0<1>:f       {$13.dst}
(W)     mov (8|M0)               r90.0<1>:ud   r10.0<2;1,0>:ud                  {F@1}
(W)     mov (8|M0)               r91.0<1>:ud   r10.1<2;1,0>:ud
(W)     add (8|M0)               r92.0<1>:f    r90.0<1;1,0>:f    r91.0<1;1,0>:f   {I@1}
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (4|M0)               r90.0<1>:ud   r92.0<2;1,0>:ud                  {F@1}
(W)     mov (4|M0)               r91.0<1>:ud   r92.1<2;1,0>:ud
(W)     add (4|M0)               r92.0<1>:f    r90.0<1;1,0>:f    r91.0<1;1,0>:f   {I@1}
(W)     add (1|M0)               r5.2<1>:f     r92.0<0;1,0>:f    r92.1<0;1,0>:f   {F@1}
(W)     add (1|M0)               r9.0<1>:f    r92.2<0;1,0>:f    r92.3<0;1,0>:f
(W)     add (1|M0)               r101.4<1>:f     r5.2<0;1,0>:f     r9.0<0;1,0>:f    {F@1}
L3800:
        mul (16|M0)              acc0.0<1>:f   r60.0<1;1,0>:f    r60.0<1;1,0>:f   {Compacted,$0.dst}
        sync.nop                             null                             {Compacted,$9.src}
        mad (16|M0)              r10.0<1>:f    acc0.0<1;0>:f     r70.0<1;0>:f      r70.0<1>:f       {$15.dst}
(W)     mov (8|M0)               r90.0<1>:ud   r10.0<2;1,0>:ud                  {F@1}
(W)     mov (8|M0)               r91.0<1>:ud   r10.1<2;1,0>:ud
(W)     add (8|M0)               r92.0<1>:f    r90.0<1;1,0>:f    r91.0<1;1,0>:f   {I@1}
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (4|M0)               r90.0<1>:ud   r92.0<2;1,0>:ud                  {F@1}
(W)     mov (4|M0)               r91.0<1>:ud   r92.1<2;1,0>:ud
(W)     add (4|M0)               r92.0<1>:f    r90.0<1;1,0>:f    r91.0<1;1,0>:f   {I@1}
(W)     add (1|M0)               r5.2<1>:f     r92.0<0;1,0>:f    r92.1<0;1,0>:f   {F@1}
(W)     add (1|M0)               r9.0<1>:f    r92.2<0;1,0>:f    r92.3<0;1,0>:f
(W)     add (1|M0)               r101.5<1>:f     r5.2<0;1,0>:f     r9.0<0;1,0>:f    {F@1}
L4168:
        mul (16|M0)              acc0.0<1>:f   r64.0<1;1,0>:f    r64.0<1;1,0>:f   {Compacted,$2.dst}
        sync.nop                             null                             {Compacted,$10.src}
        mad (16|M0)              r10.0<1>:f    acc0.0<1;0>:f     r58.0<1;0>:f      r58.0<1>:f       {$1.dst}
(W)     mov (8|M0)               r90.0<1>:ud   r10.0<2;1,0>:ud                  {F@1}
(W)     mov (8|M0)               r91.0<1>:ud   r10.1<2;1,0>:ud
(W)     add (8|M0)               r92.0<1>:f    r90.0<1;1,0>:f    r91.0<1;1,0>:f   {I@1}
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (4|M0)               r90.0<1>:ud   r92.0<2;1,0>:ud                  {F@1}
(W)     mov (4|M0)               r91.0<1>:ud   r92.1<2;1,0>:ud
(W)     add (4|M0)               r92.0<1>:f    r90.0<1;1,0>:f    r91.0<1;1,0>:f   {I@1}
(W)     add (1|M0)               r5.2<1>:f     r92.0<0;1,0>:f    r92.1<0;1,0>:f   {F@1}
(W)     add (1|M0)               r9.0<1>:f    r92.2<0;1,0>:f    r92.3<0;1,0>:f
(W)     add (1|M0)               r101.6<1>:f     r5.2<0;1,0>:f     r9.0<0;1,0>:f    {F@1}
L4536:
        mul (16|M0)              acc0.0<1>:f   r66.0<1;1,0>:f    r66.0<1;1,0>:f   {Compacted,$4.dst}
        sync.nop                             null                             {Compacted,$11.src}
        mad (16|M0)              r10.0<1>:f    acc0.0<1;0>:f     r62.0<1;0>:f      r62.0<1>:f       {$3.dst}
(W)     mov (8|M0)               r90.0<1>:ud   r10.0<2;1,0>:ud                  {F@1}
(W)     mov (8|M0)               r91.0<1>:ud   r10.1<2;1,0>:ud
(W)     add (8|M0)               r92.0<1>:f    r90.0<1;1,0>:f    r91.0<1;1,0>:f   {I@1}
(W)     mov (4|M0)               r90.0<1>:ud   r92.0<2;1,0>:ud                  {F@1}
(W)     mov (4|M0)               r91.0<1>:ud   r92.1<2;1,0>:ud
(W)     add (4|M0)               r92.0<1>:f    r90.0<1;1,0>:f    r91.0<1;1,0>:f   {I@1}
(W)     add (1|M0)               r5.2<1>:f     r92.0<0;1,0>:f    r92.1<0;1,0>:f   {F@1}
(W)     add (1|M0)               r9.0<1>:f    r92.2<0;1,0>:f    r92.3<0;1,0>:f
(W)     add (1|M0)               r101.7<1>:f     r5.2<0;1,0>:f     r9.0<0;1,0>:f    {F@1}
(W)     mov (1|M0)               r10.0<1>:ud   r13.4<0;1,0>:ud
(W)     send.slm (1|M0)          null     r10     r101:1   0x0            0x0200C504           {A@1,$12}
L4896:
        sync.allrd                           ($4,$5,$7,$8,$9,$10,$11,$12)
(W)     send.slm (1|M0)          r2       r56     null:0  0x0            0x0210001F           {$6} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:ud    0x0:ud
(W)     mov (2|M0)               r3.10<1>:ub   r56.11<0;1,0>:ub
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$6.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$5} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     mov (1|M0)               r6.0<1>:ud    0x0:uw
(W)     mov (1|M0)               r2.1<1>:f     r6.4<0;1,0>:ud                   {I@2}
        sync.nop                             null                             {Compacted,I@1}
(W&f1.0) jmpi Ltile
(W)     send.slm (1|M0)          r9       r6      null:0  0x0            0x0210C500           {$6} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     math.inv (1|M0)          r23.4<1>:f    r2.1<0;1,0>:f                    {@1,$13}
(W)     add (1|M0)               r4.6<1>:f     r9.0<0;1,0>:f     0.0:f               {Compacted,$6.dst}
(W)     add (1|M0)               r5.2<1>:f     r4.6<0;1,0>:f     r9.1<0;1,0>:f    {F@1}
(W)     add (1|M0)               r8.3<1>:f     r5.2<0;1,0>:f     r9.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r10.0<1>:f    r8.3<0;1,0>:f     r9.3<0;1,0>:f    {F@1}
(W)     add (1|M0)               r11.0<1>:f    r10.0<0;1,0>:f    r9.4<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.0<1>:f     r11.0<0;1,0>:f    r9.5<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r12.0<1>:f    r2.0<0;1,0>:f     r9.6<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r13.0<1>:f    r12.0<0;1,0>:f    r9.7<0;1,0>:f    {Compacted,F@1}
        sync.nop                             null                             {Compacted,$13.dst}
        sync.nop                             null                             {Compacted,$5.src}
(W)     mad (1|M0)               r3.0<1>:f     r24.0<0;0>:f      r23.4<0;0>:f      r13.0<0>:f       {Compacted,F@1}
(W)     math.rsqt (1|M0)         r68.4<1>:f    r3.0<0;1,0>:f                    {@1,$6}
(W)     mov (2|M0)               r57.2<1>:ud   r5.0<1;1,0>:ud
(W)     mov (2|M0)               r57.6<1>:ud   r4.4<1;1,0>:ud
(W)     jmpi L6664
Ltile:
// Each native SIMD8 lane sums one head. Consecutive head words use
// consecutive SLM banks. Preserve the eight logical subgroup sums in order.
(W)     mov (1|M0)               r89.0<1>:d    128:w
(W)     send.slm (1|M0)          r90      r6      null:0  0x0            0x0240E500           {A@1,$6}
(W)     send.slm (1|M0)          r94      r89     null:0  0x0            0x0240E500           {A@1,$7}
(W)     math.inv (1|M0)          r23.4<1>:f    r2.1<0;1,0>:f                    {@1,$13}
(W)     add (8|M0)               r98.0<1>:f    r90.0<1;1,0>:f    0.0:f {$6.dst}
(W)     add (8|M0)               r98.0<1>:f    r98.0<1;1,0>:f    r91.0<1;1,0>:f {F@1}
(W)     add (8|M0)               r98.0<1>:f    r98.0<1;1,0>:f    r92.0<1;1,0>:f {F@1}
(W)     add (8|M0)               r98.0<1>:f    r98.0<1;1,0>:f    r93.0<1;1,0>:f {F@1}
        sync.nop                             null                             {$7.dst}
(W)     add (8|M0)               r98.0<1>:f    r98.0<1;1,0>:f    r94.0<1;1,0>:f {F@1}
(W)     add (8|M0)               r98.0<1>:f    r98.0<1;1,0>:f    r95.0<1;1,0>:f {F@1}
(W)     add (8|M0)               r98.0<1>:f    r98.0<1;1,0>:f    r96.0<1;1,0>:f {F@1}
(W)     add (8|M0)               r98.0<1>:f    r98.0<1;1,0>:f    r97.0<1;1,0>:f {F@1}
        sync.nop                             null                             {$13.dst}
(W)     mad (8|M0)               r99.0<1>:f    r24.0<0;0>:f    r23.4<0;0>:f    r98.0<1>:f {F@1}
(W)     math.rsqt (8|M0)         r100.0<1>:f   r99.0<1;1,0>:f {@1,$12}
(W)     mov (2|M0)               r57.2<1>:ud   r4.0<1;1,0>:ud
(W)     mov (2|M0)               r57.6<1>:ud   r4.2<1;1,0>:ud
        sync.nop                             null                             {$12.dst}
(W)     mov (1|M0)               r68.4<1>:ud   r100.0<0;1,0>:ud
(W)     mov (1|M0)               r68.7<1>:ud   r100.1<0;1,0>:ud
(W)     mov (1|M0)               r69.1<1>:ud   r100.2<0;1,0>:ud
(W)     mov (1|M0)               r69.2<1>:ud   r100.3<0;1,0>:ud
(W)     mov (1|M0)               r69.3<1>:ud   r100.4<0;1,0>:ud
(W)     mov (1|M0)               r69.4<1>:ud   r100.5<0;1,0>:ud
(W)     mov (1|M0)               r69.7<1>:ud   r100.6<0;1,0>:ud
(W)     mov (1|M0)               r72.0<1>:ud   r100.7<0;1,0>:ud
        sync.nop                             null                             {I@1}
L6664:
        sync.nop                             null                             {Compacted,$12.dst}
(W)     add3 (1|M0)              r3.0<1>:d     r23.0<0;0>:d      r72.1<0;0>:d      -r6.6<0>:d       {$6.src}
(W)     mov (1|M0)               r2.1<1>:f     r6.5<0;1,0>:ud                   {$7.src}
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r6.6<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r4.0<1>:d     r3.0<0;1,0>:d     r6.3<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r72.1<0;1,0>:d    r6.4<0;1,0>:uw
(W)     add (1|M0)               r2.0<1>:d     r23.0<0;1,0>:d    r72.1<0;1,0>:d   {Compacted,$5.src}
(W)     math.log (1|M0)          r72.2<1>:f    r24.1<0;1,0>:f                   {$13}
(W)     mov (1|M0)               r68.3<1>:d    r30.0<0;1,0>:d
        sync.nop                             null                             {Compacted,F@1}
(W)     math.inv (1|M0)          r72.3<1>:f    r2.1<0;1,0>:f                    {$6}
        sync.nop                             null                             {Compacted,$6.dst}
(W)     mach (1|M0)              r69.0<1>:d    r72.1<0;1,0>:d    r6.2<0;1,0>:d    {$13.dst}
(W)     shr (1|M0)               r68.5<1>:ud   r6.5<0;1,0>:ud    1:w
(W)     mov (1|M0)               r68.1<1>:d    -r72.12<0;1,0>:uw
(W)     add3 (1|M0)              r72.5<1>:d    r4.0<0;0>:d       r23.3<0;0>:d      -r23.2<0>:d      {I@7}
(W)     mov (1|M0)               r72.4<1>:f    r2.0<0;1,0>:ud                   {Compacted,I@6}
        sync.nop                             null                             {Compacted,$5.dst}
(W)     add (1|M0)               r6.0<1>:d     r68.3<0;1,0>:d    -r57.1<0;1,0>:d  {I@5}
        sync.allwr                           ($7,$8,$9,$10,$11)
(W)     add (1|M0)               r72.1<1>:d    r69.0<0;1,0>:d    r68.2<0;1,0>:d   {I@5}
(f1.0)  goto (16|M0)                         L7024                  L7024
L6952:
(W)     mov (1|M0)               a0.0<1>:ud    r7.5<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r2.0<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,A@1}
        sync.allrd                           ($13,$14)
(W)     send.ugm (1|M0)          r16      r2      null:0  a0.0        0x2220D500           {ExBSO,A@1,$5} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        goto (16|M0)                         L7024                  L7096
L7024:
        join (16|M0)                         L7096
L7040:
(W)     mov (1|M0)               a0.0<1>:ud    r7.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r2.0<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,$5.src}
        sync.allrd                           ($13,$14)
(W)     send.ugm (1|M0)          r16      r2      null:0  a0.0        0x2220D500           {ExBSO,A@1,$5} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
L7096:
        join (16|M0)                         L22448
L7112:
        mul (16|M0)              acc0.0<1>:f   r78.0<1;1,0>:f    r68.7<0;1,0>:f   {Compacted,$7.dst}
        mul (16|M0)              acc2.0<1>:f   r42.0<1;1,0>:f    r69.1<0;1,0>:f   {Compacted,$9.dst}
        mul (16|M0)              r2.0<1>:f     r26.0<1;1,0>:f    r68.4<0;1,0>:f   {Compacted,$5.src}
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted,$5.dst}
        mul (16|M0)              acc2.0<1>:f   acc2.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted}
        mul (16|M0)              r12.0<1>:f    r74.0<1;1,0>:f    r69.2<0;1,0>:f   {Compacted,$11.dst}
        sync.nop                             null                             {Compacted,$13.dst}
        mul (16|M0)              r14.0<1>:f    r38.0<1;1,0>:f    r69.3<0;1,0>:f   {Compacted,$12.src}
        cmp (16|M0)   (gt)f1.1   null<1>:d     r6.5<0;1,0>:ud    r30.0<1;1,0>:ud
        mul (16|M0)              r26.0<1>:f    r2.0<1;1,0>:f     r16.0<1;1,0>:f   {Compacted,F@5}
(f1.0)  sel (16|M0)              r44.0<1>:f    acc0.0<1;1,0>:f   0.0:f               {Compacted}
(f1.0)  sel (16|M0)              r42.0<1>:f    acc2.0<1;1,0>:f   0.0:f               {Compacted}
        mul (16|M0)              acc0.0<1>:f   r70.0<1;1,0>:f    r69.4<0;1,0>:f   {Compacted,$15.dst}
        mul (16|M0)              acc2.0<1>:f   r58.0<1;1,0>:f    r69.7<0;1,0>:f   {Compacted,$1.dst}
        mul (16|M0)              r10.0<1>:f    r62.0<1;1,0>:f    r72.0<0;1,0>:f   {Compacted,$3.dst}
(W)     and (1|M0)               r6.0<1>:d     r6.5<0;1,0>:d     30:w               {Compacted}
        mul (16|M0)              r12.0<1>:f    r12.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted,F@7}
        mul (16|M0)              r14.0<1>:f    r14.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted,F@7}
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted}
        mul (16|M0)              acc2.0<1>:f   acc2.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted}
        mul (16|M0)              r10.0<1>:f    r10.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted,F@5}
(W)     mov (1|M0)               r69.5<1>:d    8:w
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r6.0<0;1,0>:d     0:w               {I@2}
(f1.0)  sel (16|M0)              r40.0<1>:f    r12.0<1;1,0>:f    0.0:f               {Compacted,F@5}
(f1.0)  sel (16|M0)              r38.0<1>:f    r14.0<1;1,0>:f    0.0:f               {Compacted,F@5}
(f1.0)  sel (16|M0)              r36.0<1>:f    acc0.0<1;1,0>:f   0.0:f               {Compacted}
(f1.0)  sel (16|M0)              r34.0<1>:f    acc2.0<1;1,0>:f   0.0:f               {Compacted}
(f1.0)  sel (16|M0)              r32.0<1>:f    r10.0<1;1,0>:f    0.0:f               {Compacted,F@5}
(~f1.1) goto (16|M0)                         L11296                  L11296
L7376:
        cmp (16|M0)   (gt)f1.1   null<1>:d     r68.5<0;1,0>:ud   r30.0<1;1,0>:ud
        add (16|M0)              r2.0<1>:d     r30.0<1;1,0>:d    -r68.5<0;1,0>:d  {Compacted}
(f1.1)  sel (16|M0)              r4.0<1>:d     r30.0<1;1,0>:d    r2.0<1;1,0>:d    {Compacted,I@1}
        mov (16|M0)              r12.0<1>:f    r4.0<1;1,0>:ud                   {Compacted,I@1}
        mul (16|M0)              acc0.0<1>:f   r12.0<1;1,0>:f    -2.0:f               {Compacted,F@1}
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r72.3<0;1,0>:f   {Compacted}
        mul (16|M0)              r12.0<1>:f    acc0.0<1;1,0>:f   r72.2<0;1,0>:f   {Compacted}
        math.exp (16|M0)         r14.0<1>:f    r12.0<1;1,0>:f                   {@1,$6}
        add (16|M0)              r10.0<1>:d    r68.5<0;1,0>:d    r30.0<1;1,0>:d   {Compacted}
(f1.1)  sel (16|M0)              r24.0<1>:d    r10.0<1;1,0>:d    r2.0<1;1,0>:d    {Compacted,I@1}
        sync.nop                             null                             {Compacted,$6.dst}
        mul (16|M0)              r20.0<1>:f    r14.0<1;1,0>:f    r72.4<0;1,0>:f   {Compacted,$2.src}
(W)     mov (1|M0)               r6.0<1>:f     r24.0<0;1,0>:f                   {Compacted,I@1}
(f0.1)  goto (16|M0)                         L7680                  L7680
L7512:
        shl (16|M0)              r2.0<1>:d     r24.0<1;1,0>:d    2:w               {Compacted}
        addc (8|M0)              r10.0<1>:ud   r2.0<1;1,0>:ud    r57.6<0;1,0>:ud  {AccWrEn,Compacted,I@1}
        shr (16|M0)              r4.0<1>:ud    r24.0<1;1,0>:ud   30:w
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r3.0<1;1,0>:ud    r57.6<0;1,0>:ud  {AccWrEn}
        add3 (8|M0)              r13.1<2>:ud   r12.0<1;0>:ud     r4.0<1;0>:ud      r57.7<0>:ud      {A@2}
        mov (8|M8)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r13.0<2>:d    r10.0<1;1,0>:d
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M8)              r15.1<2>:ud   r18.0<1;0>:ud     r5.0<1;0>:ud      r57.7<0>:ud      {I@2}
        mov (8|M8)               r15.0<2>:d    r11.0<1;1,0>:d
        send.ugm (16|M0)         r58      r13     null:0  0x0            0x08200580           {A@1,$7} // wr:4+0, rd:2; load.ugm.d32.a64
        goto (16|M0)                         L7680                  L7832
L7680:
        join (16|M0)                         L7832
L7696:
(W)     add (1|M0)               r6.0<1>:d     r6.0<0;1,0>:d     -r57.1<0;1,0>:d  {Compacted,F@1}
(f1.0)  goto (16|M0)                         L7776                  L7776
L7720:
(W)     mov (1|M0)               a0.0<1>:ud    r7.5<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r2.0<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     send.ugm (1|M0)          r58      r2      null:0  a0.0        0x2220D500           {ExBSO,A@1,$7} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        goto (16|M0)                         L7776                  L7832
L7776:
        join (16|M0)                         L7832
L7792:
(W)     mov (1|M0)               a0.0<1>:ud    r7.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r2.0<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,$7.src}
(W)     send.ugm (1|M0)          r58      r2      null:0  a0.0        0x2220D500           {ExBSO,A@1,$7} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
L7832:
        join (16|M0)                         L11296
L7848:
        math.cos (16|M0)         r28.0<1>:f    r20.0<1;1,0>:f                   {$9}
        add (16|M0)              r4.0<1>:d     r73.0<0;1,0>:d    r24.0<1;1,0>:d   {Compacted}
        math.sin (16|M0)         r22.0<1>:f    r20.0<1;1,0>:f                   {$11}
(W)     mov (1|M0)               r6.0<1>:f     r4.0<0;1,0>:f                    {Compacted,I@1}
(f0.1)  goto (16|M0)                         L8160                  L8160
L7912:
        shl (16|M0)              r2.0<1>:d     r4.0<1;1,0>:d     2:w               {Compacted,$7.src}
        addc (8|M0)              r10.0<1>:ud   r2.0<1;1,0>:ud    r57.2<0;1,0>:ud  {AccWrEn,Compacted,I@1}
        shr (16|M0)              r4.0<1>:ud    r4.0<1;1,0>:ud    30:w               {F@1}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r3.0<1;1,0>:ud    r57.2<0;1,0>:ud  {AccWrEn}
        add3 (8|M0)              r13.1<2>:ud   r12.0<1;0>:ud     r4.0<1;0>:ud      r57.3<0>:ud      {I@2}
        mov (8|M8)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r13.0<2>:d    r10.0<1;1,0>:d
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M8)              r15.1<2>:ud   r18.0<1;0>:ud     r5.0<1;0>:ud      r57.3<0>:ud      {I@2}
        mov (8|M8)               r15.0<2>:d    r11.0<1;1,0>:d
        sync.nop                             null                             {Compacted,$11.src}
        send.ugm (16|M0)         r20      r13     null:0  0x0            0x08200580           {A@1,$15} // wr:4+0, rd:2; load.ugm.d32.a64
        mul (16|M0)              acc0.0<1>:f   r20.0<1;1,0>:f    r68.4<0;1,0>:f   {Compacted,$15.dst}
        mul (16|M0)              r20.0<1>:f    acc0.0<1;1,0>:f   r58.0<1;1,0>:f   {Compacted,$7.dst}
(f1.1)  mov (16|M0)              r20.0<1>:f    -r20.0<1;1,0>:f                  {Compacted,F@1}
        sync.nop                             null                             {Compacted,$11.dst}
        mul (16|M0)              acc0.0<1>:f   r20.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,F@1}
        mad (16|M0)              r26.0<1>:f    acc0.0<1;0>:f     r28.0<1;0>:f      r26.0<1>:f       {$9.dst}
(~f1.0) goto (16|M0)                         L8160                  L11328
L8144:
        goto (16|M0)                         L8160                  L8432
L8160:
        join (16|M0)                         L8432
L8176:
(W)     add (1|M0)               r6.0<1>:d     r6.0<0;1,0>:d     -r57.1<0;1,0>:d  {Compacted}
(f1.0)  goto (16|M0)                         L8320                  L8320
L8200:
(W)     mov (1|M0)               a0.0<1>:ud    r7.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$7.src}
(W)     shl (1|M0)               r2.0<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     send.ugm (1|M0)          r3       r2      null:0  a0.0        0x2220D500           {ExBSO,A@1,$1} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        mul (16|M0)              acc0.0<1>:f   r3.0<1;1,0>:f     r68.4<0;1,0>:f   {Compacted,$1.dst}
        mul (16|M0)              r10.0<1>:f    acc0.0<1;1,0>:f   r58.0<1;1,0>:f   {Compacted,$7.dst}
(f1.1)  mov (16|M0)              r10.0<1>:f    -r10.0<1;1,0>:f                  {Compacted,F@1}
        sync.nop                             null                             {Compacted,$11.dst}
        mul (16|M0)              acc0.0<1>:f   r10.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,F@1}
        mad (16|M0)              r26.0<1>:f    acc0.0<1;0>:f     r28.0<1;0>:f      r26.0<1>:f       {$9.dst}
        goto (16|M0)                         L8320                  L11328
L8320:
        join (16|M0)                         L8432
L8336:
(W)     mov (1|M0)               a0.0<1>:ud    r7.3<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r2.0<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,$7.src}
(W)     send.ugm (1|M0)          r3       r2      null:0  a0.0        0x2220D500           {ExBSO,A@1,$3} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        mul (16|M0)              acc0.0<1>:f   r3.0<1;1,0>:f     r68.4<0;1,0>:f   {Compacted,$3.dst}
        mul (16|M0)              r10.0<1>:f    acc0.0<1;1,0>:f   r58.0<1;1,0>:f   {Compacted,$7.dst}
(f1.1)  mov (16|M0)              r10.0<1>:f    -r10.0<1;1,0>:f                  {Compacted,F@1}
        sync.nop                             null                             {Compacted,$11.dst}
        mul (16|M0)              acc0.0<1>:f   r10.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,F@1}
        mad (16|M0)              r26.0<1>:f    acc0.0<1;0>:f     r28.0<1;0>:f      r26.0<1>:f       {$9.dst}
L8432:
        join (16|M0)                         L11296
L8448:
(W)     add3 (1|M0)              r2.0<1>:d     r68.0<0;0>:d      r57.4<0;0>:d      1:w               {$7.src}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r57.0<0;1,0>:uw  {Compacted,A@1}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r57.0<0;1,0>:d   {Compacted}
        add (16|M0)              r4.0<1>:d     r3.0<0;1,0>:d     r24.0<1;1,0>:d   {Compacted,I@1}
(W)     mov (1|M0)               r6.0<1>:f     r4.0<0;1,0>:f                    {Compacted,I@1}
(f0.1)  goto (16|M0)                         L8704                  L8704
L8512:
        shl (16|M0)              r2.0<1>:d     r4.0<1;1,0>:d     2:w               {Compacted}
        addc (8|M0)              r10.0<1>:ud   r2.0<1;1,0>:ud    r57.2<0;1,0>:ud  {AccWrEn,Compacted,I@1}
        shr (16|M0)              r4.0<1>:ud    r4.0<1;1,0>:ud    30:w               {F@1}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r3.0<1;1,0>:ud    r57.2<0;1,0>:ud  {AccWrEn}
        sync.nop                             null                             {Compacted,$7.src}
        add3 (8|M0)              r13.1<2>:ud   r12.0<1;0>:ud     r4.0<1;0>:ud      r57.3<0>:ud      {I@2}
        mov (8|M8)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r13.0<2>:d    r10.0<1;1,0>:d
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M8)              r15.1<2>:ud   r18.0<1;0>:ud     r5.0<1;0>:ud      r57.3<0>:ud      {I@2}
        mov (8|M8)               r15.0<2>:d    r11.0<1;1,0>:d
        sync.allrd                           ($0,$11)
        send.ugm (16|M0)         r19      r13     null:0  0x0            0x08200580           {A@1,$5} // wr:4+0, rd:2; load.ugm.d32.a64
        goto (16|M0)                         L8704                  L8784
L8704:
        join (16|M0)                         L8784
L8720:
(W)     add (1|M0)               r2.0<1>:d     r6.0<0;1,0>:d     -r57.1<0;1,0>:d  {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r7.3<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
        sync.allrd                           ($0,$11)
(W)     send.ugm (1|M0)          r19      r3      null:0  a0.0        0x2220D500           {ExBSO,A@1,$5} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
L8784:
        join (16|M0)                         L11296
L8800:
        mul (16|M0)              acc0.0<1>:f   r19.0<1;1,0>:f    r68.7<0;1,0>:f   {Compacted,$5.dst}
(W)     add3 (1|M0)              r4.0<1>:d     r68.0<0;0>:d      r57.4<0;0>:d      2:w
        mul (16|M0)              r2.0<1>:f     acc0.0<1;1,0>:f   r58.0<1;1,0>:f   {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r4.0<0;1,0>:d     r57.0<0;1,0>:uw  {Compacted,A@1}
(f1.1)  mov (16|M0)              r2.0<1>:f     -r2.0<1;1,0>:f                   {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r4.0<0;1,0>:d     r57.0<0;1,0>:d   {Compacted}
        mul (16|M0)              acc0.0<1>:f   r2.0<1;1,0>:f     r22.0<1;1,0>:f   {Compacted,A@1}
        add (16|M0)              r10.0<1>:d    r5.0<0;1,0>:d     r24.0<1;1,0>:d   {Compacted}
        mad (16|M0)              r44.0<1>:f    acc0.0<1;0>:f     r28.0<1;0>:f      r44.0<1>:f
(W)     mov (1|M0)               r6.0<1>:d     r10.0<0;1,0>:d                   {I@1}
(f0.1)  goto (16|M0)                         L9112                  L9112
L8920:
        shl (16|M0)              r2.0<1>:d     r10.0<1;1,0>:d    2:w               {Compacted,F@2}
        shr (16|M0)              r4.0<1>:ud    r10.0<1;1,0>:ud   30:w
        addc (8|M0)              r10.0<1>:ud   r2.0<1;1,0>:ud    r57.2<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r3.0<1;1,0>:ud    r57.2<0;1,0>:ud  {AccWrEn}
        sync.nop                             null                             {Compacted,$7.src}
        add3 (8|M0)              r13.1<2>:ud   r12.0<1;0>:ud     r4.0<1;0>:ud      r57.3<0>:ud      {I@2}
        mov (8|M8)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r13.0<2>:d    r10.0<1;1,0>:d
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M8)              r15.1<2>:ud   r18.0<1;0>:ud     r5.0<1;0>:ud      r57.3<0>:ud      {I@2}
        mov (8|M8)               r15.0<2>:d    r11.0<1;1,0>:d
        sync.allrd                           ($0,$11)
        send.ugm (16|M0)         r19      r13     null:0  0x0            0x08200580           {A@1,$6} // wr:4+0, rd:2; load.ugm.d32.a64
        goto (16|M0)                         L9112                  L9192
L9112:
        join (16|M0)                         L9192
L9128:
(W)     add (1|M0)               r2.0<1>:d     r6.0<0;1,0>:d     -r57.1<0;1,0>:d  {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r7.3<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
        sync.allrd                           ($0,$11)
(W)     send.ugm (1|M0)          r19      r3      null:0  a0.0        0x2220D500           {ExBSO,A@1,$6} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
L9192:
        join (16|M0)                         L11296
L9208:
        mul (16|M0)              acc0.0<1>:f   r19.0<1;1,0>:f    r69.1<0;1,0>:f   {Compacted,$6.dst}
(W)     add3 (1|M0)              r4.0<1>:d     r68.0<0;0>:d      r57.4<0;0>:d      3:w
        mul (16|M0)              r2.0<1>:f     acc0.0<1;1,0>:f   r58.0<1;1,0>:f   {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r4.0<0;1,0>:d     r57.0<0;1,0>:uw  {Compacted,A@1}
(f1.1)  mov (16|M0)              r2.0<1>:f     -r2.0<1;1,0>:f                   {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r4.0<0;1,0>:d     r57.0<0;1,0>:d   {Compacted}
        mul (16|M0)              acc0.0<1>:f   r2.0<1;1,0>:f     r22.0<1;1,0>:f   {Compacted,A@1}
        add (16|M0)              r10.0<1>:d    r5.0<0;1,0>:d     r24.0<1;1,0>:d   {Compacted}
        mad (16|M0)              r42.0<1>:f    acc0.0<1;0>:f     r28.0<1;0>:f      r42.0<1>:f
(W)     mov (1|M0)               r6.0<1>:d     r10.0<0;1,0>:d                   {I@1}
(f0.1)  goto (16|M0)                         L9520                  L9520
L9328:
        shl (16|M0)              r2.0<1>:d     r10.0<1;1,0>:d    2:w               {Compacted,F@2}
        shr (16|M0)              r4.0<1>:ud    r10.0<1;1,0>:ud   30:w
        addc (8|M0)              r10.0<1>:ud   r2.0<1;1,0>:ud    r57.2<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r3.0<1;1,0>:ud    r57.2<0;1,0>:ud  {AccWrEn}
        sync.nop                             null                             {Compacted,$7.src}
        add3 (8|M0)              r13.1<2>:ud   r12.0<1;0>:ud     r4.0<1;0>:ud      r57.3<0>:ud      {I@2}
        mov (8|M8)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r13.0<2>:d    r10.0<1;1,0>:d
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M8)              r15.1<2>:ud   r18.0<1;0>:ud     r5.0<1;0>:ud      r57.3<0>:ud      {I@2}
        mov (8|M8)               r15.0<2>:d    r11.0<1;1,0>:d
        sync.allrd                           ($0,$11)
        send.ugm (16|M0)         r19      r13     null:0  0x0            0x08200580           {A@1,$15} // wr:4+0, rd:2; load.ugm.d32.a64
        goto (16|M0)                         L9520                  L9600
L9520:
        join (16|M0)                         L9600
L9536:
(W)     add (1|M0)               r2.0<1>:d     r6.0<0;1,0>:d     -r57.1<0;1,0>:d  {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r7.3<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
        sync.allrd                           ($0,$11)
(W)     send.ugm (1|M0)          r19      r3      null:0  a0.0        0x2220D500           {ExBSO,A@1,$15} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
L9600:
        join (16|M0)                         L11296
L9616:
        mul (16|M0)              acc0.0<1>:f   r19.0<1;1,0>:f    r69.2<0;1,0>:f   {Compacted,$15.dst}
(W)     add3 (1|M0)              r4.0<1>:d     r68.0<0;0>:d      r57.4<0;0>:d      4:w
        mul (16|M0)              r2.0<1>:f     acc0.0<1;1,0>:f   r58.0<1;1,0>:f   {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r4.0<0;1,0>:d     r57.0<0;1,0>:uw  {Compacted,A@1}
(f1.1)  mov (16|M0)              r2.0<1>:f     -r2.0<1;1,0>:f                   {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r4.0<0;1,0>:d     r57.0<0;1,0>:d   {Compacted}
        mul (16|M0)              acc0.0<1>:f   r2.0<1;1,0>:f     r22.0<1;1,0>:f   {Compacted,A@1}
        add (16|M0)              r10.0<1>:d    r5.0<0;1,0>:d     r24.0<1;1,0>:d   {Compacted}
        mad (16|M0)              r40.0<1>:f    acc0.0<1;0>:f     r28.0<1;0>:f      r40.0<1>:f
(W)     mov (1|M0)               r6.0<1>:d     r10.0<0;1,0>:d                   {I@1}
(f0.1)  goto (16|M0)                         L9928                  L9928
L9736:
        shl (16|M0)              r2.0<1>:d     r10.0<1;1,0>:d    2:w               {Compacted,F@2}
        shr (16|M0)              r4.0<1>:ud    r10.0<1;1,0>:ud   30:w
        addc (8|M0)              r10.0<1>:ud   r2.0<1;1,0>:ud    r57.2<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r3.0<1;1,0>:ud    r57.2<0;1,0>:ud  {AccWrEn}
        sync.nop                             null                             {Compacted,$7.src}
        add3 (8|M0)              r13.1<2>:ud   r12.0<1;0>:ud     r4.0<1;0>:ud      r57.3<0>:ud      {I@2}
        mov (8|M8)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r13.0<2>:d    r10.0<1;1,0>:d
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M8)              r15.1<2>:ud   r18.0<1;0>:ud     r5.0<1;0>:ud      r57.3<0>:ud      {I@2}
        mov (8|M8)               r15.0<2>:d    r11.0<1;1,0>:d
        sync.allrd                           ($0,$11)
        send.ugm (16|M0)         r19      r13     null:0  0x0            0x08200580           {A@1,$1} // wr:4+0, rd:2; load.ugm.d32.a64
        goto (16|M0)                         L9928                  L10008
L9928:
        join (16|M0)                         L10008
L9944:
(W)     add (1|M0)               r2.0<1>:d     r6.0<0;1,0>:d     -r57.1<0;1,0>:d  {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r7.3<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
        sync.allrd                           ($0,$11)
(W)     send.ugm (1|M0)          r19      r3      null:0  a0.0        0x2220D500           {ExBSO,A@1,$1} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
L10008:
        join (16|M0)                         L11296
L10024:
        mul (16|M0)              acc0.0<1>:f   r19.0<1;1,0>:f    r69.3<0;1,0>:f   {Compacted,$1.dst}
(W)     add3 (1|M0)              r4.0<1>:d     r68.0<0;0>:d      r57.4<0;0>:d      5:w
        mul (16|M0)              r2.0<1>:f     acc0.0<1;1,0>:f   r58.0<1;1,0>:f   {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r4.0<0;1,0>:d     r57.0<0;1,0>:uw  {Compacted,A@1}
(f1.1)  mov (16|M0)              r2.0<1>:f     -r2.0<1;1,0>:f                   {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r4.0<0;1,0>:d     r57.0<0;1,0>:d   {Compacted}
        mul (16|M0)              acc0.0<1>:f   r2.0<1;1,0>:f     r22.0<1;1,0>:f   {Compacted,A@1}
        add (16|M0)              r10.0<1>:d    r5.0<0;1,0>:d     r24.0<1;1,0>:d   {Compacted}
        mad (16|M0)              r38.0<1>:f    acc0.0<1;0>:f     r28.0<1;0>:f      r38.0<1>:f
(W)     mov (1|M0)               r6.0<1>:d     r10.0<0;1,0>:d                   {I@1}
(f0.1)  goto (16|M0)                         L10336                  L10336
L10144:
        shl (16|M0)              r2.0<1>:d     r10.0<1;1,0>:d    2:w               {Compacted,F@2}
        shr (16|M0)              r4.0<1>:ud    r10.0<1;1,0>:ud   30:w
        addc (8|M0)              r10.0<1>:ud   r2.0<1;1,0>:ud    r57.2<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r3.0<1;1,0>:ud    r57.2<0;1,0>:ud  {AccWrEn}
        sync.nop                             null                             {Compacted,$7.src}
        add3 (8|M0)              r13.1<2>:ud   r12.0<1;0>:ud     r4.0<1;0>:ud      r57.3<0>:ud      {I@2}
        mov (8|M8)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r13.0<2>:d    r10.0<1;1,0>:d
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M8)              r15.1<2>:ud   r18.0<1;0>:ud     r5.0<1;0>:ud      r57.3<0>:ud      {I@2}
        mov (8|M8)               r15.0<2>:d    r11.0<1;1,0>:d
        sync.allrd                           ($0,$11)
        send.ugm (16|M0)         r19      r13     null:0  0x0            0x08200580           {A@1,$3} // wr:4+0, rd:2; load.ugm.d32.a64
        goto (16|M0)                         L10336                  L10416
L10336:
        join (16|M0)                         L10416
L10352:
(W)     add (1|M0)               r2.0<1>:d     r6.0<0;1,0>:d     -r57.1<0;1,0>:d  {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r7.3<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
        sync.allrd                           ($0,$11)
(W)     send.ugm (1|M0)          r19      r3      null:0  a0.0        0x2220D500           {ExBSO,A@1,$3} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
L10416:
        join (16|M0)                         L11296
L10432:
        mul (16|M0)              acc0.0<1>:f   r19.0<1;1,0>:f    r69.4<0;1,0>:f   {Compacted,$3.dst}
(W)     add3 (1|M0)              r4.0<1>:d     r68.0<0;0>:d      r57.4<0;0>:d      6:w
        mul (16|M0)              r2.0<1>:f     acc0.0<1;1,0>:f   r58.0<1;1,0>:f   {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r4.0<0;1,0>:d     r57.0<0;1,0>:uw  {Compacted,A@1}
(f1.1)  mov (16|M0)              r2.0<1>:f     -r2.0<1;1,0>:f                   {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r4.0<0;1,0>:d     r57.0<0;1,0>:d   {Compacted}
        mul (16|M0)              acc0.0<1>:f   r2.0<1;1,0>:f     r22.0<1;1,0>:f   {Compacted,A@1}
        add (16|M0)              r10.0<1>:d    r5.0<0;1,0>:d     r24.0<1;1,0>:d   {Compacted}
        mad (16|M0)              r36.0<1>:f    acc0.0<1;0>:f     r28.0<1;0>:f      r36.0<1>:f
(W)     mov (1|M0)               r6.0<1>:d     r10.0<0;1,0>:d                   {I@1}
(f0.1)  goto (16|M0)                         L10744                  L10744
L10552:
        shl (16|M0)              r2.0<1>:d     r10.0<1;1,0>:d    2:w               {Compacted,F@2}
        shr (16|M0)              r4.0<1>:ud    r10.0<1;1,0>:ud   30:w
        addc (8|M0)              r10.0<1>:ud   r2.0<1;1,0>:ud    r57.2<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r3.0<1;1,0>:ud    r57.2<0;1,0>:ud  {AccWrEn}
        sync.nop                             null                             {Compacted,$7.src}
        add3 (8|M0)              r13.1<2>:ud   r12.0<1;0>:ud     r4.0<1;0>:ud      r57.3<0>:ud      {I@2}
        mov (8|M8)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r13.0<2>:d    r10.0<1;1,0>:d
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M8)              r15.1<2>:ud   r18.0<1;0>:ud     r5.0<1;0>:ud      r57.3<0>:ud      {I@2}
        mov (8|M8)               r15.0<2>:d    r11.0<1;1,0>:d
        sync.allrd                           ($0,$11)
        send.ugm (16|M0)         r19      r13     null:0  0x0            0x08200580           {A@1,$14} // wr:4+0, rd:2; load.ugm.d32.a64
        goto (16|M0)                         L10744                  L10824
L10744:
        join (16|M0)                         L10824
L10760:
(W)     add (1|M0)               r2.0<1>:d     r6.0<0;1,0>:d     -r57.1<0;1,0>:d  {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r7.3<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
        sync.allrd                           ($0,$11)
(W)     send.ugm (1|M0)          r19      r3      null:0  a0.0        0x2220D500           {ExBSO,A@1,$14} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
L10824:
        join (16|M0)                         L11296
L10840:
        mul (16|M0)              acc0.0<1>:f   r19.0<1;1,0>:f    r69.7<0;1,0>:f   {Compacted,$14.dst}
(W)     add3 (1|M0)              r4.0<1>:d     r68.0<0;0>:d      r57.4<0;0>:d      7:w
        mul (16|M0)              r2.0<1>:f     acc0.0<1;1,0>:f   r58.0<1;1,0>:f   {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r4.0<0;1,0>:d     r57.0<0;1,0>:uw  {Compacted,A@1}
(f1.1)  mov (16|M0)              r2.0<1>:f     -r2.0<1;1,0>:f                   {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r4.0<0;1,0>:d     r57.0<0;1,0>:d   {Compacted}
        mul (16|M0)              acc0.0<1>:f   r2.0<1;1,0>:f     r22.0<1;1,0>:f   {Compacted,A@1}
        add (16|M0)              r10.0<1>:d    r5.0<0;1,0>:d     r24.0<1;1,0>:d   {Compacted}
        mad (16|M0)              r34.0<1>:f    acc0.0<1;0>:f     r28.0<1;0>:f      r34.0<1>:f
(W)     mov (1|M0)               r6.0<1>:d     r10.0<0;1,0>:d                   {I@1}
(f0.1)  goto (16|M0)                         L11144                  L11144
L10960:
        shl (16|M0)              r2.0<1>:d     r10.0<1;1,0>:d    2:w               {Compacted,F@2}
        shr (16|M0)              r4.0<1>:ud    r10.0<1;1,0>:ud   30:w
        addc (8|M0)              r10.0<1>:ud   r2.0<1;1,0>:ud    r57.2<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r3.0<1;1,0>:ud    r57.2<0;1,0>:ud  {AccWrEn}
        sync.nop                             null                             {Compacted,$7.src}
        add3 (8|M0)              r13.1<2>:ud   r12.0<1;0>:ud     r4.0<1;0>:ud      r57.3<0>:ud      {I@2}
        mov (8|M8)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r13.0<2>:d    r10.0<1;1,0>:d
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M8)              r15.1<2>:ud   r18.0<1;0>:ud     r5.0<1;0>:ud      r57.3<0>:ud      {I@2}
        mov (8|M8)               r15.0<2>:d    r11.0<1;1,0>:d
        sync.nop                             null                             {Compacted,$11.src}
        send.ugm (16|M0)         r19      r13     null:0  0x0            0x08200580           {A@1,$0} // wr:4+0, rd:2; load.ugm.d32.a64
        goto (16|M0)                         L11144                  L11216
L11144:
        join (16|M0)                         L11216
L11160:
(W)     add (1|M0)               r2.0<1>:d     r6.0<0;1,0>:d     -r57.1<0;1,0>:d  {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r7.3<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$11.src}
(W)     send.ugm (1|M0)          r19      r3      null:0  a0.0        0x2220D500           {ExBSO,A@1,$0} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
L11216:
        join (16|M0)                         L11296
L11232:
        mul (16|M0)              acc0.0<1>:f   r19.0<1;1,0>:f    r72.0<0;1,0>:f   {Compacted,$0.dst}
        mul (16|M0)              r2.0<1>:f     acc0.0<1;1,0>:f   r58.0<1;1,0>:f   {Compacted}
(f1.1)  mov (16|M0)              r2.0<1>:f     -r2.0<1;1,0>:f                   {Compacted,F@1}
        mul (16|M0)              acc0.0<1>:f   r2.0<1;1,0>:f     r22.0<1;1,0>:f   {Compacted,F@1}
        mad (16|M0)              r32.0<1>:f    acc0.0<1;0>:f     r28.0<1;0>:f      r32.0<1>:f
        goto (16|M0)                         L11296                  L13976
L11296:
        join (16|M0)                         L11328
L11312:
(f1.0)  goto (16|M0)                         L11328                  L13976
L11328:
        join (16|M0)                         L13976
L11344:
        cmp (16|M0)   (ne)f1.1   null<1>:f     r26.0<1;1,0>:f    r26.0<1;1,0>:f
(W)     mul (1|M0)               r73.2<1>:d    r72.5<0;1,0>:d    144:w
        sync.allrd                           ($0,$1,$3,$5,$6,$7,$14,$15)
(~f1.1) shr (16|M0)              r2.0<1>:ud    r26.0<1;1,0>:ud   16:w               {F@3}
(~f1.1) and (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     1:w               {I@1}
(~f1.1) add3 (16|M0)             r4.0<1>:d     r2.0<1;0>:d       r26.0<1;0>:d      32767:w               {I@1}
(~f1.1) and (16|M0)              r26.0<1>:d    r4.0<1;1,0>:d     -65536:d               {A@1}
        cmp (16|M0)   (ne)f1.1   null<1>:f     r26.0<1;1,0>:f    r26.0<1;1,0>:f   {I@1}
(W)     mov (16|M0)              r2.0<1>:ud    0xFF800000:ud
(~f1.1) sel (16|M0)              r2.0<1>:f     (abs)r26.0<1;1,0>:f  inf:f            {I@1}
(W)     sel (8|M0)    (ge)f0.0   r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {F@1}
(W)     mov (4|M0)               r5.0<1>:ud    r4.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r6.0<1>:f     r4.0<1;1,0>:f     r5.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r9.0<1>:ud    r6.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r10.0<1>:f    r6.0<1;1,0>:f     r9.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r73.1<1>:f    r10.0<0;1,0>:f    r10.1<0;1,0>:f   {F@1}
(W)     mul (1|M0)               r8.3<1>:f     r73.1<0;1,0>:f    0x3E2AAAAB:f               {F@1}
(W)     sel (1|M0)    (ge)f0.0   r11.0<1>:f    r8.3<0;1,0>:f     1.953125e-03:f               {F@1}
(W)     sel (1|M0)    (lt)f0.0   r8.3<1>:f     r11.0<0;1,0>:f    448.0:f               {F@1}
(W)     cmp (16|M0)   (lt)f1.1   null<1>:f     r8.3<0;1,0>:f     0.015625:f               {F@1}
(f1.1)  goto (16|M0)                         L11776                  L11776
L11680:
(W)     shr (1|M0)               r2.0<1>:ud    r8.3<0;1,0>:ud    20:w
(W)     mov (1|M0)               r4.0<1>:f     7.34683e-40:f
(W)     and (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     1:w               {Compacted,I@1}
(W)     add3 (1|M0)              r5.0<1>:d     r3.0<0;0>:d       r8.3<0;0>:d       r4.0<0>:d        {A@1}
(W)     shr (1|M0)               r6.0<1>:ud    r5.0<0;1,0>:ud    20:w               {I@1}
(W)     add (1|M0)               r72.7<1>:d    r6.0<0;1,0>:d     -960:w               {Compacted,I@1}
        goto (16|M0)                         L11776                  L11824
L11776:
        join (16|M0)                         L11824
L11792:
(W)     mul (1|M0)               r2.0<1>:f     r8.3<0;1,0>:f     512.0:f               {Compacted}
(W)     rnde (1|M0)              r3.0<1>:f     r2.0<0;1,0>:f                    {Compacted,F@1}
(W)     mov (1|M0)               r72.7<1>:ud   r3.0<0;1,0>:f                    {F@1}
L11824:
        join (16|M0)                         L13976
L11840:
(W)     cmp (16|M0)   (lt)f1.1   null<1>:d     r72.7<0;1,0>:ud   0x8:uw              {I@2}
(f1.1)  goto (16|M0)                         L11912                  L11912
L11872:
(W)     shl (1|M0)               r2.0<1>:d     r72.7<0;1,0>:d    20:w               {Compacted}
(W)     add (1|M0)               r72.6<1>:d    r2.0<0;1,0>:d     1006632960:d               {I@1}
        goto (16|M0)                         L11912                  L11944
L11912:
        join (16|M0)                         L11944
L11928:
(W)     mov (1|M0)               r2.0<1>:f     r72.7<0;1,0>:ud                  {Compacted,I@3}
(W)     mul (1|M0)               r72.6<1>:f    r2.0<0;1,0>:f     1.953125e-03:f               {Compacted,F@1}
L11944:
        join (16|M0)                         L13976
L11960:
(W)     mul (1|M0)               r2.0<1>:f     r72.6<0;1,0>:f    0.25:f               {Compacted,F@1}
(W)     mul (1|M0)               r3.0<1>:f     r72.6<0;1,0>:f    0.75:f               {Compacted}
(W)     mul (1|M0)               r6.0<1>:f     r72.6<0;1,0>:f    1.25:f               {Compacted}
(W)     mul (1|M0)               r8.3<1>:f     r72.6<0;1,0>:f    1.75:f
(W)     mul (1|M0)               r9.0<1>:f     r72.6<0;1,0>:f    2.5:f               {Compacted}
        cmp (16|M0)   (gt)f1.1   r4.0<1>:f     (abs)r26.0<1;1,0>:f  r2.0<0;1,0>:f {F@5}
        cmp (16|M0)   (ge)f1.1   r10.0<1>:f    (abs)r26.0<1;1,0>:f  r3.0<0;1,0>:f {F@5}
        sync.allrd                           ($0,$1,$3,$5,$6,$7,$14,$15)
        cmp (16|M0)   (gt)f1.1   r12.0<1>:f    (abs)r26.0<1;1,0>:f  r6.0<0;1,0>:f {F@5}
(W)     mul (1|M0)               r22.0<1>:f    r72.6<0;1,0>:f    3.5:f               {Compacted,$11.dst}
(W)     mul (1|M0)               r2.0<1>:f     r72.6<0;1,0>:f    5.0:f               {Compacted}
        sync.nop                             null                             {Compacted,$13.src}
        cmp (16|M0)   (ge)f1.1   r16.0<1>:f    (abs)r26.0<1;1,0>:f  r8.3<0;1,0>:f {F@7}
        sync.allwr                           ($0,$1,$3,$5,$6,$14,$15)
        sync.nop                             null                             {Compacted,$2.src}
        cmp (16|M0)   (gt)f1.1   r20.0<1>:f    (abs)r26.0<1;1,0>:f  r9.0<0;1,0>:f {F@7}
        add3 (16|M0)             r14.0<1>:d    -r4.0<1;0>:d      -r10.0<1;0>:d     -r12.0<1>:d      {A@5}
        cmp (16|M0)   (ge)f1.1   r24.0<1>:f    (abs)r26.0<1;1,0>:f  r22.0<0;1,0>:f {F@4}
        sync.nop                             null                             {Compacted,$9.dst}
        cmp (16|M0)   (gt)f1.1   r28.0<1>:f    (abs)r26.0<1;1,0>:f  r2.0<0;1,0>:f {F@4}
        add3 (16|M0)             r18.0<1>:d    r14.0<1;0>:d      -r16.0<1;0>:d     -r20.0<1>:d      {A@1}
        shr (16|M0)              r26.0<1>:ud   r26.0<1;1,0>:ud   28:w               {F@1}
        add3 (16|M0)             r12.0<1>:d    r18.0<1;0>:d      -r24.0<1;0>:d     -r28.0<1>:d      {I@2}
        and (16|M0)   (eq)f1.1   null<1>:d     r30.0<1;1,0>:d    1:w
        bfn.0xEA (16|M0)         r4.0<1>:ud    r12.0<1;0>:ud     r26.0<1;0>:ud     r69.5<0>:ud      {I@2} // s0|s1&s2
(W)     mov (8|M0)               r10.0<2>:d    r4.1<2;1,0>:d                    {I@1}
(W)     mov (8|M0)               r10.1<2>:d    r4.0<2;1,0>:d
        and (16|M0)              r16.0<1>:d    r26.0<1;1,0>:d    8:w               {Compacted}
(W)     mov (1|M0)               r73.6<1>:uw   f1.1<0;1,0>:uw
        mov (16|M0)              r2.0<1>:d     r10.0<1;1,0>:d                   {I@3}
(~f1.1) goto (16|M0)                         L12480                  L12480
L12376:
        shl (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     4:w               {Compacted,I@2}
        shr (16|M0)              r4.0<1>:ud    r30.0<1;1,0>:ud   1:w
(W)     mov (1|M0)               a0.0<1>:ud    r8.1<0;1,0>:d                    {A@1}
        bfn.0xFE (16|M0)         r2.0<1>:ud    r2.0<1;0>:ud      r12.0<1;0>:ud     r16.0<1>:ud      {I@3} // s0|s1|s2
        add3 (16|M0)             r10.0<1>:d    r7.1<0;0>:d       r73.2<0;0>:d      r4.0<1>:d        {I@3}
        mov (16|M0)              r12.0<1>:ud   r2.0<4;1,0>:ub                   {I@2}
        send.ugm (16|M0)         null     r10     r12:2   a0.0        0x24000904           {ExBSO,A@1,$2} // wr:2+2, rd:0; store.ugm.d8u32.a32.bss[a0.0]
L12480:
        join (16|M0)                         L13976
L12496:
(~f0.0) goto (16|M0)                         L12648                  L12648
L12512:
(W)     cmp (1|M0)    (eq)f1.1   null<1>:f     r73.1<0;1,0>:f    inf:f
        shr (16|M0)              r12.0<1>:ud   r30.0<1;1,0>:ud   4:w               {$2.src}
(W)     mov (1|M0)               a0.0<1>:ud    r8.1<0;1,0>:d                    {A@1}
(W&~f1.1) cmp (1|M0)  (ne)f1.1   null<1>:f     r73.1<0;1,0>:f    r73.1<0;1,0>:f
        add (16|M0)              r12.0<1>:d    r73.2<0;1,0>:d    r12.0<1;1,0>:d   {Compacted,I@2}
        add3 (16|M0)             r4.0<1>:d     r7.1<0;0>:d       r12.0<1;0>:d      128:w               {I@1}
(W&~f1.1) sel (1|M0)             r2.0<2>:b     r72.28<0;1,0>:b   127:w
        mov (16|M0)              r10.0<1>:ud   r2.0<0;1,0>:ub                   {I@1}
        send.ugm (16|M0)         null     r4      r10:2   a0.0        0x24000904           {ExBSO,A@1,$4} // wr:2+2, rd:0; store.ugm.d8u32.a32.bss[a0.0]
L12648:
        join (16|M0)                         L13976
L12664:
(W)     mul (1|M0)               acc0.0<1>:d   r68.6<0;1,0>:d    r6.8<0;1,0>:uw
(W)     mach (1|M0)              r4.0<1>:d     r68.6<0;1,0>:d    r6.4<0;1,0>:d    {$4.src}
(W)     mov (1|M0)               a0.0<1>:ud    r8.0<0;1,0>:d                    {A@1}
(W)     add3 (1|M0)              r2.0<1>:d     r4.0<0;0>:d       r68.3<0;0>:d      -r57.1<0>:d      {I@2}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$7.dst}
(W)     send.ugm (1|M0)          r58      r3      null:0  a0.0        0x2220D500           {ExBSO,A@1,$8} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        cmp (16|M0)   (ne)f1.1   null<1>:f     r58.0<1;1,0>:f    r58.0<1;1,0>:f   {$8.dst}
(~f1.1) shr (16|M0)              r2.0<1>:ud    r58.0<1;1,0>:ud   16:w
(~f1.1) and (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     1:w               {I@1}
(~f1.1) add3 (16|M0)             r4.0<1>:d     r2.0<1;0>:d       r58.0<1;0>:d      32767:w               {I@1}
(~f1.1) and (16|M0)              r58.0<1>:d    r4.0<1;1,0>:d     -65536:d               {A@1}
        cmp (16|M0)   (ne)f1.1   null<1>:f     r58.0<1;1,0>:f    r58.0<1;1,0>:f   {I@1}
(W)     mov (16|M0)              r2.0<1>:f     -inf:f                               {Compacted}
(~f1.1) sel (16|M0)              r2.0<1>:f     (abs)r58.0<1;1,0>:f  inf:f
(W)     sel (8|M0)    (ge)f0.0   r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {F@1}
(W)     mov (4|M0)               r5.0<1>:ud    r4.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r6.0<1>:f     r4.0<1;1,0>:f     r5.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r9.0<1>:ud    r6.2<1;1,0>:ud                   {F@1}
        sync.nop                             null                             {Compacted,$2.src}
(W)     sel (2|M0)    (ge)f0.0   r10.0<1>:f    r6.0<1;1,0>:f     r9.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r73.1<1>:f    r10.0<0;1,0>:f    r10.1<0;1,0>:f   {F@1}
(W)     mul (1|M0)               r8.3<1>:f     r73.1<0;1,0>:f    0x3E2AAAAB:f               {F@1}
(W)     sel (1|M0)    (ge)f0.0   r11.0<1>:f    r8.3<0;1,0>:f     1.953125e-03:f               {F@1}
(W)     sel (1|M0)    (lt)f0.0   r8.3<1>:f     r11.0<0;1,0>:f    448.0:f               {F@1}
(W)     cmp (16|M0)   (lt)f1.1   null<1>:f     r8.3<0;1,0>:f     0.015625:f               {F@1}
(f1.1)  goto (16|M0)                         L13160                  L13160
L13064:
(W)     shr (1|M0)               r2.0<1>:ud    r8.3<0;1,0>:ud    20:w
(W)     mov (1|M0)               r4.0<1>:f     7.34683e-40:f
(W)     and (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     1:w               {Compacted,I@1}
(W)     add3 (1|M0)              r5.0<1>:d     r3.0<0;0>:d       r8.3<0;0>:d       r4.0<0>:d        {A@1}
(W)     shr (1|M0)               r6.0<1>:ud    r5.0<0;1,0>:ud    20:w               {I@1}
(W)     add (1|M0)               r72.7<1>:d    r6.0<0;1,0>:d     -960:w               {Compacted,I@1}
        goto (16|M0)                         L13160                  L13208
L13160:
        join (16|M0)                         L13208
L13176:
(W)     mul (1|M0)               r2.0<1>:f     r8.3<0;1,0>:f     512.0:f               {Compacted}
(W)     rnde (1|M0)              r3.0<1>:f     r2.0<0;1,0>:f                    {Compacted,F@1}
(W)     mov (1|M0)               r72.7<1>:ud   r3.0<0;1,0>:f                    {F@1}
L13208:
        join (16|M0)                         L13976
L13224:
(W)     cmp (16|M0)   (lt)f1.1   null<1>:d     r72.7<0;1,0>:ud   0x8:uw              {I@2}
(f1.1)  goto (16|M0)                         L13296                  L13296
L13256:
(W)     shl (1|M0)               r2.0<1>:d     r72.7<0;1,0>:d    20:w               {Compacted}
(W)     add (1|M0)               r72.6<1>:d    r2.0<0;1,0>:d     1006632960:d               {I@1}
        goto (16|M0)                         L13296                  L13328
L13296:
        join (16|M0)                         L13328
L13312:
(W)     mov (1|M0)               r2.0<1>:f     r72.7<0;1,0>:ud                  {Compacted,I@3}
(W)     mul (1|M0)               r72.6<1>:f    r2.0<0;1,0>:f     1.953125e-03:f               {Compacted,F@1}
L13328:
        join (16|M0)                         L13976
L13344:
(W)     mul (1|M0)               r2.0<1>:f     r72.6<0;1,0>:f    0.25:f               {Compacted,F@1}
(W)     mul (1|M0)               r3.0<1>:f     r72.6<0;1,0>:f    0.75:f               {Compacted}
(W)     mul (1|M0)               r6.0<1>:f     r72.6<0;1,0>:f    1.25:f               {Compacted}
(W)     mul (1|M0)               r8.3<1>:f     r72.6<0;1,0>:f    1.75:f
(W)     mul (1|M0)               r9.0<1>:f     r72.6<0;1,0>:f    2.5:f               {Compacted}
        cmp (16|M0)   (gt)f1.1   r4.0<1>:f     (abs)r58.0<1;1,0>:f  r2.0<0;1,0>:f {F@5}
        cmp (16|M0)   (ge)f1.1   r10.0<1>:f    (abs)r58.0<1;1,0>:f  r3.0<0;1,0>:f {F@5}
        cmp (16|M0)   (gt)f1.1   r12.0<1>:f    (abs)r58.0<1;1,0>:f  r6.0<0;1,0>:f {F@5}
(W)     mul (1|M0)               r22.0<1>:f    r72.6<0;1,0>:f    3.5:f               {Compacted}
(W)     mul (1|M0)               r2.0<1>:f     r72.6<0;1,0>:f    5.0:f               {Compacted}
        cmp (16|M0)   (ge)f1.1   r16.0<1>:f    (abs)r58.0<1;1,0>:f  r8.3<0;1,0>:f {F@7}
        cmp (16|M0)   (gt)f1.1   r20.0<1>:f    (abs)r58.0<1;1,0>:f  r9.0<0;1,0>:f {F@7}
        add3 (16|M0)             r14.0<1>:d    -r4.0<1;0>:d      -r10.0<1;0>:d     -r12.0<1>:d      {A@5}
        cmp (16|M0)   (ge)f1.1   r24.0<1>:f    (abs)r58.0<1;1,0>:f  r22.0<0;1,0>:f {F@4}
        cmp (16|M0)   (gt)f1.1   r28.0<1>:f    (abs)r58.0<1;1,0>:f  r2.0<0;1,0>:f {F@4}
        add3 (16|M0)             r18.0<1>:d    r14.0<1;0>:d      -r16.0<1;0>:d     -r20.0<1>:d      {A@1}
        shr (16|M0)              r26.0<1>:ud   r58.0<1;1,0>:ud   28:w
        add3 (16|M0)             r12.0<1>:d    r18.0<1;0>:d      -r24.0<1;0>:d     -r28.0<1>:d      {A@1}
(W)     mov (1|M0)               f1.1<1>:uw    r73.6<0;1,0>:uw
        bfn.0xEA (16|M0)         r4.0<1>:ud    r12.0<1;0>:ud     r26.0<1;0>:ud     r69.5<0>:ud      {I@2} // s0|s1&s2
(W)     mov (8|M0)               r10.0<2>:d    r4.1<2;1,0>:d                    {I@1}
(W)     mov (8|M0)               r10.1<2>:d    r4.0<2;1,0>:d
        and (16|M0)              r16.0<1>:d    r26.0<1;1,0>:d    8:w               {Compacted}
        mov (16|M0)              r2.0<1>:d     r10.0<1;1,0>:d                   {I@2}
(~f1.1) goto (16|M0)                         L13792                  L13792
L13688:
        shl (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     4:w               {Compacted,I@2}
        shr (16|M0)              r4.0<1>:ud    r30.0<1;1,0>:ud   1:w
(W)     mov (1|M0)               a0.0<1>:ud    r8.2<0;1,0>:d                    {A@1}
        bfn.0xFE (16|M0)         r2.0<1>:ud    r2.0<1;0>:ud      r12.0<1;0>:ud     r16.0<1>:ud      {I@3} // s0|s1|s2
        add3 (16|M0)             r10.0<1>:d    r7.2<0;0>:d       r73.2<0;0>:d      r4.0<1>:d        {I@3}
        mov (16|M0)              r12.0<1>:ud   r2.0<4;1,0>:ub                   {I@2}
        send.ugm (16|M0)         null     r10     r12:2   a0.0        0x24000904           {ExBSO,A@1,$10} // wr:2+2, rd:0; store.ugm.d8u32.a32.bss[a0.0]
L13792:
        join (16|M0)                         L13976
L13808:
(~f0.0) goto (16|M0)                         L13976                  L14728
L13824:
(W)     cmp (1|M0)    (eq)f1.1   null<1>:f     r73.1<0;1,0>:f    inf:f
        shr (16|M0)              r12.0<1>:ud   r30.0<1;1,0>:ud   4:w               {$10.src}
(W)     mov (1|M0)               a0.0<1>:ud    r8.2<0;1,0>:d                    {A@1}
(W&~f1.1) cmp (1|M0)  (ne)f1.1   null<1>:f     r73.1<0;1,0>:f    r73.1<0;1,0>:f
        add (16|M0)              r12.0<1>:d    r73.2<0;1,0>:d    r12.0<1;1,0>:d   {Compacted,I@2}
        add3 (16|M0)             r4.0<1>:d     r7.2<0;0>:d       r12.0<1;0>:d      128:w               {I@1}
(W&~f1.1) sel (1|M0)             r2.0<2>:b     r72.28<0;1,0>:b   127:w
        mov (16|M0)              r10.0<1>:ud   r2.0<0;1,0>:ub                   {I@1}
        send.ugm (16|M0)         null     r4      r10:2   a0.0        0x24000904           {ExBSO,A@1,$12} // wr:2+2, rd:0; store.ugm.d8u32.a32.bss[a0.0]
        goto (16|M0)                         L13976                  L14728
L13976:
        join (16|M0)                         L14728
L13992:
(W)     mul (1|M0)               acc0.0<1>:d   r72.1<0;1,0>:d    r6.8<0;1,0>:uw
(W)     add3 (1|M0)              r6.0<1>:d     r69.0<0;0>:d      r68.2<0;0>:d      1:w
        sync.nop                             null                             {Compacted,$12.src}
(W)     mach (1|M0)              r4.0<1>:d     r72.1<0;1,0>:d    r6.4<0;1,0>:d    {$4.src}
(W)     mul (1|M0)               acc0.0<1>:d   r6.0<0;1,0>:d     r6.8<0;1,0>:uw   {Compacted,I@2}
        sync.nop                             null                             {Compacted,$7.src}
(W)     add3 (1|M0)              r2.0<1>:d     r68.3<0;0>:d      r68.1<0;0>:d      r4.0<0>:d        {I@2}
(W)     add3 (1|M0)              r4.0<1>:d     r69.0<0;0>:d      r68.2<0;0>:d      2:w
(W)     mach (1|M0)              r9.0<1>:d     r6.0<0;1,0>:d     r6.4<0;1,0>:d    {Compacted}
(W)     add3 (1|M0)              r6.0<1>:d     r69.0<0;0>:d      r68.2<0;0>:d      3:w
(W)     mul (1|M0)               acc0.0<1>:d   r4.0<0;1,0>:d     r6.8<0;1,0>:uw   {Compacted,I@3}
        sync.nop                             null                             {Compacted,$10.src}
(W)     mach (1|M0)              r12.0<1>:d    r4.0<0;1,0>:d     r6.4<0;1,0>:d    {Compacted,$2.src}
(W)     mul (1|M0)               acc0.0<1>:d   r6.0<0;1,0>:d     r6.8<0;1,0>:uw   {Compacted,I@3}
(W)     add3 (1|M0)              r4.0<1>:d     r69.0<0;0>:d      r68.2<0;0>:d      4:w
(W)     add3 (1|M0)              r8.3<1>:d     r68.3<0;0>:d      r68.1<0;0>:d      r9.0<0>:d
(W)     mach (1|M0)              r9.0<1>:d     r6.0<0;1,0>:d     r6.4<0;1,0>:d    {Compacted}
(W)     add3 (1|M0)              r6.0<1>:d     r69.0<0;0>:d      r68.2<0;0>:d      5:w
(W)     mul (1|M0)               acc0.0<1>:d   r4.0<0;1,0>:d     r6.8<0;1,0>:uw   {Compacted,I@4}
        sync.allrd                           ($0,$1,$3,$6,$14,$15)
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,$5.src}
(W)     add3 (1|M0)              r2.0<1>:d     r68.3<0;0>:d      r68.1<0;0>:d      r12.0<0>:d
(W)     mach (1|M0)              r12.0<1>:d    r4.0<0;1,0>:d     r6.4<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r6.0<0;1,0>:d     r6.8<0;1,0>:uw   {Compacted,I@5}
(W)     add3 (1|M0)              r4.0<1>:d     r69.0<0;0>:d      r68.2<0;0>:d      6:w
(W)     shl (1|M0)               r10.0<1>:d    r8.3<0;1,0>:d     2:w               {Compacted}
(W)     add3 (1|M0)              r8.3<1>:d     r68.3<0;0>:d      r68.1<0;0>:d      r9.0<0>:d
(W)     mach (1|M0)              r9.0<1>:d     r6.0<0;1,0>:d     r6.4<0;1,0>:d    {Compacted}
(W)     add3 (1|M0)              r6.0<1>:d     r69.0<0;0>:d      r68.2<0;0>:d      7:w
(W)     mov (1|M0)               a0.0<1>:ud    r7.6<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r4.0<0;1,0>:d     r6.8<0;1,0>:uw   {Compacted,I@6}
(W)     add (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted}
(W)     add3 (1|M0)              r2.0<1>:d     r68.3<0;0>:d      r68.1<0;0>:d      r12.0<0>:d
(W)     mach (1|M0)              r12.0<1>:d    r4.0<0;1,0>:d     r6.4<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r6.0<0;1,0>:d     r6.8<0;1,0>:uw   {Compacted,I@7}
(W)     add (1|M0)               r11.0<1>:d    r10.0<0;1,0>:d    r7.0<0;1,0>:d    {Compacted}
(W)     shl (1|M0)               r10.0<1>:d    r8.3<0;1,0>:d     2:w               {Compacted}
(W)     add3 (1|M0)              r8.3<1>:d     r68.3<0;0>:d      r68.1<0;0>:d      r9.0<0>:d
(W)     mach (1|M0)              r9.0<1>:d     r6.0<0;1,0>:d     r6.4<0;1,0>:d    {Compacted}
(W)     send.ugm (1|M0)          null     r5      r26:2   a0.0        0x2200C704           {ExBSO,A@7,$13} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r11     r44:2   a0.0        0x2200C704           {ExBSO,A@4,$7} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
(W)     add (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted,$13.src}
        sync.nop                             null                             {Compacted,$7.src}
(W)     add (1|M0)               r11.0<1>:d    r10.0<0;1,0>:d    r7.0<0;1,0>:d    {Compacted,I@4}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted}
(W)     shl (1|M0)               r10.0<1>:d    r8.3<0;1,0>:d     2:w               {Compacted,I@5}
(W)     add3 (1|M0)              r2.0<1>:d     r68.3<0;0>:d      r68.1<0;0>:d      r12.0<0>:d
(W)     add3 (1|M0)              r8.3<1>:d     r68.3<0;0>:d      r68.1<0;0>:d      r9.0<0>:d        {I@6}
(W)     send.ugm (1|M0)          null     r5      r42:2   a0.0        0x2200C704           {ExBSO,A@6,$9} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r11     r40:2   a0.0        0x2200C704           {ExBSO,A@5,$11} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$9.src}
(W)     add (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted,I@4}
        sync.nop                             null                             {Compacted,$11.src}
(W)     add (1|M0)               r11.0<1>:d    r10.0<0;1,0>:d    r7.0<0;1,0>:d    {Compacted,I@4}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@4}
(W)     shl (1|M0)               r10.0<1>:d    r8.3<0;1,0>:d     2:w               {Compacted,I@4}
(W)     send.ugm (1|M0)          null     r5      r38:2   a0.0        0x2200C704           {ExBSO,A@4,$5} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r11     r36:2   a0.0        0x2200C704           {ExBSO,A@3,$6} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$5.src}
(W)     add (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted,I@2}
        sync.nop                             null                             {Compacted,$6.src}
(W)     add (1|M0)               r11.0<1>:d    r10.0<0;1,0>:d    r7.0<0;1,0>:d    {Compacted,I@2}
(W)     send.ugm (1|M0)          null     r5      r34:2   a0.0        0x2200C704           {ExBSO,A@2,$15} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r11     r32:2   a0.0        0x2200C704           {ExBSO,A@1,$1} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
L14728:
        join (16|M0)                         L22448
L14744:
        add (16|M0)              r28.0<1>:d    r30.0<1;1,0>:d    128:w               {Compacted,$9.dst}
(W)     mov (1|M0)               r69.6<1>:d    r28.0<0;1,0>:d                   {I@1}
(W)     add (1|M0)               r6.0<1>:d     r69.6<0;1,0>:d    -r57.1<0;1,0>:d  {I@1}
(f1.0)  goto (16|M0)                         L14880                  L14880
L14800:
(W)     mov (1|M0)               a0.0<1>:ud    r7.5<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$7.src}
(W)     shl (1|M0)               r2.0<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,I@3}
        sync.allrd                           ($0,$1,$5,$6,$13,$14,$15)
(W)     send.ugm (1|M0)          r16      r2      null:0  a0.0        0x2220D500           {ExBSO,A@1,$3} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        goto (16|M0)                         L14880                  L14960
L14880:
        join (16|M0)                         L14960
L14896:
(W)     mov (1|M0)               a0.0<1>:ud    r7.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$3.src}
(W)     shl (1|M0)               r2.0<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,$7.src}
        sync.allrd                           ($0,$1,$5,$6,$13,$14,$15)
(W)     send.ugm (1|M0)          r16      r2      null:0  a0.0        0x2220D500           {ExBSO,A@1,$3} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
L14960:
        join (16|M0)                         L22448
L14976:
        mul (16|M0)              acc0.0<1>:f   r48.0<1;1,0>:f    r68.7<0;1,0>:f   {Compacted,$8.dst}
        mul (16|M0)              acc2.0<1>:f   r50.0<1;1,0>:f    r69.1<0;1,0>:f   {Compacted,$10.dst}
        sync.allrd                           ($0,$1,$3,$5,$6,$14,$15)
        mul (16|M0)              r2.0<1>:f     r46.0<1;1,0>:f    r68.4<0;1,0>:f   {Compacted,$7.src}
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted,$3.dst}
        mul (16|M0)              acc2.0<1>:f   acc2.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted}
        sync.allrd                           ($2,$10)
        mul (16|M0)              r12.0<1>:f    r52.0<1;1,0>:f    r69.2<0;1,0>:f   {Compacted,$12.dst}
        mul (16|M0)              r14.0<1>:f    r54.0<1;1,0>:f    r69.3<0;1,0>:f   {Compacted,$14.dst}
        cmp (16|M0)   (lt)f1.1   null<1>:d     r28.0<1;1,0>:ud   r6.5<0;1,0>:ud   {F@7}
        mul (16|M0)              r26.0<1>:f    r2.0<1;1,0>:f     r16.0<1;1,0>:f   {Compacted,F@5}
(f1.0)  sel (16|M0)              r22.0<1>:f    acc0.0<1;1,0>:f   r44.0<1;1,0>:f   {Compacted,$11.dst}
(f1.0)  sel (16|M0)              r24.0<1>:f    acc2.0<1;1,0>:f   r42.0<1;1,0>:f   {Compacted}
        mul (16|M0)              acc0.0<1>:f   r60.0<1;1,0>:f    r69.4<0;1,0>:f   {Compacted,$0.dst}
        mul (16|M0)              acc2.0<1>:f   r64.0<1;1,0>:f    r69.7<0;1,0>:f   {Compacted,$2.dst}
        sync.nop                             null                             {Compacted,$12.src}
        mul (16|M0)              r10.0<1>:f    r66.0<1;1,0>:f    r72.0<0;1,0>:f   {Compacted,$4.dst}
        mul (16|M0)              r12.0<1>:f    r12.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted,F@7}
        mul (16|M0)              r14.0<1>:f    r14.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted,F@7}
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted}
        mul (16|M0)              acc2.0<1>:f   acc2.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted}
        mul (16|M0)              r10.0<1>:f    r10.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted,F@5}
(f1.0)  sel (16|M0)              r40.0<1>:f    r12.0<1;1,0>:f    r40.0<1;1,0>:f   {Compacted,F@5}
(f1.0)  sel (16|M0)              r38.0<1>:f    r14.0<1;1,0>:f    r38.0<1;1,0>:f   {Compacted,F@5}
(f1.0)  sel (16|M0)              r36.0<1>:f    acc0.0<1;1,0>:f   r36.0<1;1,0>:f   {Compacted}
(f1.0)  sel (16|M0)              r34.0<1>:f    acc2.0<1;1,0>:f   r34.0<1;1,0>:f   {Compacted}
(f1.0)  sel (16|M0)              r32.0<1>:f    r10.0<1;1,0>:f    r32.0<1;1,0>:f   {Compacted,F@5}
(~f1.1) goto (16|M0)                         L19080                  L19080
L15232:
        cmp (16|M0)   (lt)f1.1   null<1>:d     r28.0<1;1,0>:ud   r68.5<0;1,0>:ud
        add3 (16|M0)             r2.0<1>:d     r30.0<1;0>:d      -r68.5<0;0>:d     128:w
(f1.1)  sel (16|M0)              r4.0<1>:d     r28.0<1;1,0>:d    r2.0<1;1,0>:d    {Compacted,I@1}
        mov (16|M0)              r12.0<1>:f    r4.0<1;1,0>:ud                   {Compacted,I@1}
        mul (16|M0)              acc0.0<1>:f   r12.0<1;1,0>:f    -2.0:f               {Compacted,F@1}
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r72.3<0;1,0>:f   {Compacted}
        mul (16|M0)              r12.0<1>:f    acc0.0<1;1,0>:f   r72.2<0;1,0>:f   {Compacted}
        math.exp (16|M0)         r14.0<1>:f    r12.0<1;1,0>:f                   {@1,$9}
        add3 (16|M0)             r10.0<1>:d    r30.0<1;0>:d      r68.5<0;0>:d      128:w
(f1.1)  sel (16|M0)              r42.0<1>:d    r10.0<1;1,0>:d    r2.0<1;1,0>:d    {Compacted,I@1}
        sync.allwr                           ($0,$1,$3,$5,$6,$9,$14,$15)
        mul (16|M0)              r20.0<1>:f    r14.0<1;1,0>:f    r72.4<0;1,0>:f   {Compacted,$11.src}
(W)     mov (1|M0)               r6.0<1>:f     r42.0<0;1,0>:f                   {Compacted,I@1}
(f0.1)  goto (16|M0)                         L15560                  L15560
L15392:
        shl (16|M0)              r2.0<1>:d     r42.0<1;1,0>:d    2:w               {Compacted}
        addc (8|M0)              r10.0<1>:ud   r2.0<1;1,0>:ud    r57.6<0;1,0>:ud  {AccWrEn,Compacted,I@1}
        shr (16|M0)              r4.0<1>:ud    r42.0<1;1,0>:ud   30:w
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r3.0<1;1,0>:ud    r57.6<0;1,0>:ud  {AccWrEn}
        add3 (8|M0)              r13.1<2>:ud   r12.0<1;0>:ud     r4.0<1;0>:ud      r57.7<0>:ud      {A@2}
        mov (8|M8)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r13.0<2>:d    r10.0<1;1,0>:d
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M8)              r15.1<2>:ud   r18.0<1;0>:ud     r5.0<1;0>:ud      r57.7<0>:ud      {I@2}
        mov (8|M8)               r15.0<2>:d    r11.0<1;1,0>:d
        send.ugm (16|M0)         r48      r13     null:0  0x0            0x08200580           {A@1,$10} // wr:4+0, rd:2; load.ugm.d32.a64
        goto (16|M0)                         L15560                  L15712
L15560:
        join (16|M0)                         L15712
L15576:
(W)     add (1|M0)               r6.0<1>:d     r6.0<0;1,0>:d     -r57.1<0;1,0>:d  {Compacted,F@1}
(f1.0)  goto (16|M0)                         L15656                  L15656
L15600:
(W)     mov (1|M0)               a0.0<1>:ud    r7.5<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r2.0<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     send.ugm (1|M0)          r48      r2      null:0  a0.0        0x2220D500           {ExBSO,A@1,$10} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        goto (16|M0)                         L15656                  L15712
L15656:
        join (16|M0)                         L15712
L15672:
(W)     mov (1|M0)               a0.0<1>:ud    r7.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r2.0<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,$10.src}
(W)     send.ugm (1|M0)          r48      r2      null:0  a0.0        0x2220D500           {ExBSO,A@1,$10} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
L15712:
        join (16|M0)                         L19080
L15728:
        math.cos (16|M0)         r44.0<1>:f    r20.0<1;1,0>:f                   {$12}
        add (16|M0)              r4.0<1>:d     r73.0<0;1,0>:d    r42.0<1;1,0>:d   {Compacted}
        math.sin (16|M0)         r46.0<1>:f    r20.0<1;1,0>:f                   {$2}
(W)     mov (1|M0)               r6.0<1>:f     r4.0<0;1,0>:f                    {Compacted,I@1}
(f0.1)  goto (16|M0)                         L16040                  L16040
L15792:
        shl (16|M0)              r2.0<1>:d     r4.0<1;1,0>:d     2:w               {Compacted,$10.src}
        addc (8|M0)              r10.0<1>:ud   r2.0<1;1,0>:ud    r57.2<0;1,0>:ud  {AccWrEn,Compacted,I@1}
        shr (16|M0)              r4.0<1>:ud    r4.0<1;1,0>:ud    30:w               {F@1}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r3.0<1;1,0>:ud    r57.2<0;1,0>:ud  {AccWrEn}
        add3 (8|M0)              r13.1<2>:ud   r12.0<1;0>:ud     r4.0<1;0>:ud      r57.3<0>:ud      {I@2}
        mov (8|M8)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r13.0<2>:d    r10.0<1;1,0>:d
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M8)              r15.1<2>:ud   r18.0<1;0>:ud     r5.0<1;0>:ud      r57.3<0>:ud      {I@2}
        mov (8|M8)               r15.0<2>:d    r11.0<1;1,0>:d
        sync.nop                             null                             {Compacted,$2.src}
        send.ugm (16|M0)         r20      r13     null:0  0x0            0x08200580           {A@1,$4} // wr:4+0, rd:2; load.ugm.d32.a64
        mul (16|M0)              acc0.0<1>:f   r20.0<1;1,0>:f    r68.4<0;1,0>:f   {Compacted,$4.dst}
        mul (16|M0)              r20.0<1>:f    acc0.0<1;1,0>:f   r48.0<1;1,0>:f   {Compacted,$10.dst}
(f1.1)  mov (16|M0)              r20.0<1>:f    -r20.0<1;1,0>:f                  {Compacted,F@1}
        sync.nop                             null                             {Compacted,$2.dst}
        mul (16|M0)              acc0.0<1>:f   r20.0<1;1,0>:f    r46.0<1;1,0>:f   {Compacted,F@1}
        mad (16|M0)              r26.0<1>:f    acc0.0<1;0>:f     r44.0<1;0>:f      r26.0<1>:f       {$12.dst}
(~f1.0) goto (16|M0)                         L16040                  L19112
L16024:
        goto (16|M0)                         L16040                  L16312
L16040:
        join (16|M0)                         L16312
L16056:
(W)     add (1|M0)               r6.0<1>:d     r6.0<0;1,0>:d     -r57.1<0;1,0>:d  {Compacted}
(f1.0)  goto (16|M0)                         L16200                  L16200
L16080:
(W)     mov (1|M0)               a0.0<1>:ud    r7.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$10.src}
(W)     shl (1|M0)               r2.0<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     send.ugm (1|M0)          r3       r2      null:0  a0.0        0x2220D500           {ExBSO,A@1,$7} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        mul (16|M0)              acc0.0<1>:f   r3.0<1;1,0>:f     r68.4<0;1,0>:f   {Compacted,$7.dst}
        mul (16|M0)              r10.0<1>:f    acc0.0<1;1,0>:f   r48.0<1;1,0>:f   {Compacted,$10.dst}
(f1.1)  mov (16|M0)              r10.0<1>:f    -r10.0<1;1,0>:f                  {Compacted,F@1}
        sync.nop                             null                             {Compacted,$2.dst}
        mul (16|M0)              acc0.0<1>:f   r10.0<1;1,0>:f    r46.0<1;1,0>:f   {Compacted,F@1}
        mad (16|M0)              r26.0<1>:f    acc0.0<1;0>:f     r44.0<1;0>:f      r26.0<1>:f       {$12.dst}
        goto (16|M0)                         L16200                  L19112
L16200:
        join (16|M0)                         L16312
L16216:
(W)     mov (1|M0)               a0.0<1>:ud    r7.3<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r2.0<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,$10.src}
(W)     send.ugm (1|M0)          r3       r2      null:0  a0.0        0x2220D500           {ExBSO,A@1,$8} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        mul (16|M0)              acc0.0<1>:f   r3.0<1;1,0>:f     r68.4<0;1,0>:f   {Compacted,$8.dst}
        mul (16|M0)              r10.0<1>:f    acc0.0<1;1,0>:f   r48.0<1;1,0>:f   {Compacted,$10.dst}
(f1.1)  mov (16|M0)              r10.0<1>:f    -r10.0<1;1,0>:f                  {Compacted,F@1}
        sync.nop                             null                             {Compacted,$2.dst}
        mul (16|M0)              acc0.0<1>:f   r10.0<1;1,0>:f    r46.0<1;1,0>:f   {Compacted,F@1}
        mad (16|M0)              r26.0<1>:f    acc0.0<1;0>:f     r44.0<1;0>:f      r26.0<1>:f       {$12.dst}
L16312:
        join (16|M0)                         L19080
L16328:
(W)     add3 (1|M0)              r2.0<1>:d     r68.0<0;0>:d      r57.4<0;0>:d      1:w               {$10.src}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r57.0<0;1,0>:uw  {Compacted,A@1}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r57.0<0;1,0>:d   {Compacted}
        add (16|M0)              r4.0<1>:d     r3.0<0;1,0>:d     r42.0<1;1,0>:d   {Compacted,I@1}
(W)     mov (1|M0)               r6.0<1>:f     r4.0<0;1,0>:f                    {Compacted,I@1}
(f0.1)  goto (16|M0)                         L16576                  L16576
L16392:
        shl (16|M0)              r2.0<1>:d     r4.0<1;1,0>:d     2:w               {Compacted}
        addc (8|M0)              r10.0<1>:ud   r2.0<1;1,0>:ud    r57.2<0;1,0>:ud  {AccWrEn,Compacted,I@1}
        shr (16|M0)              r4.0<1>:ud    r4.0<1;1,0>:ud    30:w               {F@1}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r3.0<1;1,0>:ud    r57.2<0;1,0>:ud  {AccWrEn}
        sync.nop                             null                             {Compacted,$10.src}
        add3 (8|M0)              r13.1<2>:ud   r12.0<1;0>:ud     r4.0<1;0>:ud      r57.3<0>:ud      {I@2}
        mov (8|M8)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r13.0<2>:d    r10.0<1;1,0>:d
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M8)              r15.1<2>:ud   r18.0<1;0>:ud     r5.0<1;0>:ud      r57.3<0>:ud      {I@2}
        mov (8|M8)               r15.0<2>:d    r11.0<1;1,0>:d
        sync.nop                             null                             {Compacted,$2.src}
        send.ugm (16|M0)         r19      r13     null:0  0x0            0x08200580           {A@1,$9} // wr:4+0, rd:2; load.ugm.d32.a64
        goto (16|M0)                         L16576                  L16648
L16576:
        join (16|M0)                         L16648
L16592:
(W)     add (1|M0)               r2.0<1>:d     r6.0<0;1,0>:d     -r57.1<0;1,0>:d  {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r7.3<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$2.src}
(W)     send.ugm (1|M0)          r19      r3      null:0  a0.0        0x2220D500           {ExBSO,A@1,$9} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
L16648:
        join (16|M0)                         L19080
L16664:
        mul (16|M0)              acc0.0<1>:f   r19.0<1;1,0>:f    r68.7<0;1,0>:f   {Compacted,$9.dst}
(W)     add3 (1|M0)              r4.0<1>:d     r68.0<0;0>:d      r57.4<0;0>:d      2:w
        mul (16|M0)              r2.0<1>:f     acc0.0<1;1,0>:f   r48.0<1;1,0>:f   {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r4.0<0;1,0>:d     r57.0<0;1,0>:uw  {Compacted,A@1}
(f1.1)  mov (16|M0)              r2.0<1>:f     -r2.0<1;1,0>:f                   {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r4.0<0;1,0>:d     r57.0<0;1,0>:d   {Compacted}
        mul (16|M0)              acc0.0<1>:f   r2.0<1;1,0>:f     r46.0<1;1,0>:f   {Compacted,A@1}
        add (16|M0)              r10.0<1>:d    r5.0<0;1,0>:d     r42.0<1;1,0>:d   {Compacted}
        mad (16|M0)              r22.0<1>:f    acc0.0<1;0>:f     r44.0<1;0>:f      r22.0<1>:f
(W)     mov (1|M0)               r6.0<1>:d     r10.0<0;1,0>:d                   {I@1}
(f0.1)  goto (16|M0)                         L16968                  L16968
L16784:
        shl (16|M0)              r2.0<1>:d     r10.0<1;1,0>:d    2:w               {Compacted,F@2}
        shr (16|M0)              r4.0<1>:ud    r10.0<1;1,0>:ud   30:w
        addc (8|M0)              r10.0<1>:ud   r2.0<1;1,0>:ud    r57.2<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r3.0<1;1,0>:ud    r57.2<0;1,0>:ud  {AccWrEn}
        sync.nop                             null                             {Compacted,$10.src}
        add3 (8|M0)              r13.1<2>:ud   r12.0<1;0>:ud     r4.0<1;0>:ud      r57.3<0>:ud      {I@2}
        mov (8|M8)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r13.0<2>:d    r10.0<1;1,0>:d
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M8)              r15.1<2>:ud   r18.0<1;0>:ud     r5.0<1;0>:ud      r57.3<0>:ud      {I@2}
        mov (8|M8)               r15.0<2>:d    r11.0<1;1,0>:d
        sync.nop                             null                             {Compacted,$2.src}
        send.ugm (16|M0)         r19      r13     null:0  0x0            0x08200580           {A@1,$12} // wr:4+0, rd:2; load.ugm.d32.a64
        goto (16|M0)                         L16968                  L17040
L16968:
        join (16|M0)                         L17040
L16984:
(W)     add (1|M0)               r2.0<1>:d     r6.0<0;1,0>:d     -r57.1<0;1,0>:d  {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r7.3<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$2.src}
(W)     send.ugm (1|M0)          r19      r3      null:0  a0.0        0x2220D500           {ExBSO,A@1,$12} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
L17040:
        join (16|M0)                         L19080
L17056:
        mul (16|M0)              acc0.0<1>:f   r19.0<1;1,0>:f    r69.1<0;1,0>:f   {Compacted,$12.dst}
(W)     add3 (1|M0)              r4.0<1>:d     r68.0<0;0>:d      r57.4<0;0>:d      3:w
        mul (16|M0)              r2.0<1>:f     acc0.0<1;1,0>:f   r48.0<1;1,0>:f   {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r4.0<0;1,0>:d     r57.0<0;1,0>:uw  {Compacted,A@1}
(f1.1)  mov (16|M0)              r2.0<1>:f     -r2.0<1;1,0>:f                   {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r4.0<0;1,0>:d     r57.0<0;1,0>:d   {Compacted}
        mul (16|M0)              acc0.0<1>:f   r2.0<1;1,0>:f     r46.0<1;1,0>:f   {Compacted,A@1}
        add (16|M0)              r10.0<1>:d    r5.0<0;1,0>:d     r42.0<1;1,0>:d   {Compacted}
        mad (16|M0)              r24.0<1>:f    acc0.0<1;0>:f     r44.0<1;0>:f      r24.0<1>:f
(W)     mov (1|M0)               r6.0<1>:d     r10.0<0;1,0>:d                   {I@1}
(f0.1)  goto (16|M0)                         L17360                  L17360
L17176:
        shl (16|M0)              r2.0<1>:d     r10.0<1;1,0>:d    2:w               {Compacted,F@2}
        shr (16|M0)              r4.0<1>:ud    r10.0<1;1,0>:ud   30:w
        addc (8|M0)              r10.0<1>:ud   r2.0<1;1,0>:ud    r57.2<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r3.0<1;1,0>:ud    r57.2<0;1,0>:ud  {AccWrEn}
        sync.nop                             null                             {Compacted,$10.src}
        add3 (8|M0)              r13.1<2>:ud   r12.0<1;0>:ud     r4.0<1;0>:ud      r57.3<0>:ud      {I@2}
        mov (8|M8)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r13.0<2>:d    r10.0<1;1,0>:d
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M8)              r15.1<2>:ud   r18.0<1;0>:ud     r5.0<1;0>:ud      r57.3<0>:ud      {I@2}
        mov (8|M8)               r15.0<2>:d    r11.0<1;1,0>:d
        sync.nop                             null                             {Compacted,$2.src}
        send.ugm (16|M0)         r19      r13     null:0  0x0            0x08200580           {A@1,$4} // wr:4+0, rd:2; load.ugm.d32.a64
        goto (16|M0)                         L17360                  L17432
L17360:
        join (16|M0)                         L17432
L17376:
(W)     add (1|M0)               r2.0<1>:d     r6.0<0;1,0>:d     -r57.1<0;1,0>:d  {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r7.3<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$2.src}
(W)     send.ugm (1|M0)          r19      r3      null:0  a0.0        0x2220D500           {ExBSO,A@1,$4} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
L17432:
        join (16|M0)                         L19080
L17448:
        mul (16|M0)              acc0.0<1>:f   r19.0<1;1,0>:f    r69.2<0;1,0>:f   {Compacted,$4.dst}
(W)     add3 (1|M0)              r4.0<1>:d     r68.0<0;0>:d      r57.4<0;0>:d      4:w
        mul (16|M0)              r2.0<1>:f     acc0.0<1;1,0>:f   r48.0<1;1,0>:f   {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r4.0<0;1,0>:d     r57.0<0;1,0>:uw  {Compacted,A@1}
(f1.1)  mov (16|M0)              r2.0<1>:f     -r2.0<1;1,0>:f                   {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r4.0<0;1,0>:d     r57.0<0;1,0>:d   {Compacted}
        mul (16|M0)              acc0.0<1>:f   r2.0<1;1,0>:f     r46.0<1;1,0>:f   {Compacted,A@1}
        add (16|M0)              r10.0<1>:d    r5.0<0;1,0>:d     r42.0<1;1,0>:d   {Compacted}
        mad (16|M0)              r40.0<1>:f    acc0.0<1;0>:f     r44.0<1;0>:f      r40.0<1>:f
(W)     mov (1|M0)               r6.0<1>:d     r10.0<0;1,0>:d                   {I@1}
(f0.1)  goto (16|M0)                         L17752                  L17752
L17568:
        shl (16|M0)              r2.0<1>:d     r10.0<1;1,0>:d    2:w               {Compacted,F@2}
        shr (16|M0)              r4.0<1>:ud    r10.0<1;1,0>:ud   30:w
        addc (8|M0)              r10.0<1>:ud   r2.0<1;1,0>:ud    r57.2<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r3.0<1;1,0>:ud    r57.2<0;1,0>:ud  {AccWrEn}
        sync.nop                             null                             {Compacted,$10.src}
        add3 (8|M0)              r13.1<2>:ud   r12.0<1;0>:ud     r4.0<1;0>:ud      r57.3<0>:ud      {I@2}
        mov (8|M8)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r13.0<2>:d    r10.0<1;1,0>:d
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M8)              r15.1<2>:ud   r18.0<1;0>:ud     r5.0<1;0>:ud      r57.3<0>:ud      {I@2}
        mov (8|M8)               r15.0<2>:d    r11.0<1;1,0>:d
        sync.nop                             null                             {Compacted,$2.src}
        send.ugm (16|M0)         r19      r13     null:0  0x0            0x08200580           {A@1,$7} // wr:4+0, rd:2; load.ugm.d32.a64
        goto (16|M0)                         L17752                  L17824
L17752:
        join (16|M0)                         L17824
L17768:
(W)     add (1|M0)               r2.0<1>:d     r6.0<0;1,0>:d     -r57.1<0;1,0>:d  {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r7.3<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$2.src}
(W)     send.ugm (1|M0)          r19      r3      null:0  a0.0        0x2220D500           {ExBSO,A@1,$7} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
L17824:
        join (16|M0)                         L19080
L17840:
        mul (16|M0)              acc0.0<1>:f   r19.0<1;1,0>:f    r69.3<0;1,0>:f   {Compacted,$7.dst}
(W)     add3 (1|M0)              r4.0<1>:d     r68.0<0;0>:d      r57.4<0;0>:d      5:w
        mul (16|M0)              r2.0<1>:f     acc0.0<1;1,0>:f   r48.0<1;1,0>:f   {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r4.0<0;1,0>:d     r57.0<0;1,0>:uw  {Compacted,A@1}
(f1.1)  mov (16|M0)              r2.0<1>:f     -r2.0<1;1,0>:f                   {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r4.0<0;1,0>:d     r57.0<0;1,0>:d   {Compacted}
        mul (16|M0)              acc0.0<1>:f   r2.0<1;1,0>:f     r46.0<1;1,0>:f   {Compacted,A@1}
        add (16|M0)              r10.0<1>:d    r5.0<0;1,0>:d     r42.0<1;1,0>:d   {Compacted}
        mad (16|M0)              r38.0<1>:f    acc0.0<1;0>:f     r44.0<1;0>:f      r38.0<1>:f
(W)     mov (1|M0)               r6.0<1>:d     r10.0<0;1,0>:d                   {I@1}
(f0.1)  goto (16|M0)                         L18144                  L18144
L17960:
        shl (16|M0)              r2.0<1>:d     r10.0<1;1,0>:d    2:w               {Compacted,F@2}
        shr (16|M0)              r4.0<1>:ud    r10.0<1;1,0>:ud   30:w
        addc (8|M0)              r10.0<1>:ud   r2.0<1;1,0>:ud    r57.2<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r3.0<1;1,0>:ud    r57.2<0;1,0>:ud  {AccWrEn}
        sync.nop                             null                             {Compacted,$10.src}
        add3 (8|M0)              r13.1<2>:ud   r12.0<1;0>:ud     r4.0<1;0>:ud      r57.3<0>:ud      {I@2}
        mov (8|M8)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r13.0<2>:d    r10.0<1;1,0>:d
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M8)              r15.1<2>:ud   r18.0<1;0>:ud     r5.0<1;0>:ud      r57.3<0>:ud      {I@2}
        mov (8|M8)               r15.0<2>:d    r11.0<1;1,0>:d
        sync.nop                             null                             {Compacted,$2.src}
        send.ugm (16|M0)         r19      r13     null:0  0x0            0x08200580           {A@1,$8} // wr:4+0, rd:2; load.ugm.d32.a64
        goto (16|M0)                         L18144                  L18216
L18144:
        join (16|M0)                         L18216
L18160:
(W)     add (1|M0)               r2.0<1>:d     r6.0<0;1,0>:d     -r57.1<0;1,0>:d  {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r7.3<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$2.src}
(W)     send.ugm (1|M0)          r19      r3      null:0  a0.0        0x2220D500           {ExBSO,A@1,$8} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
L18216:
        join (16|M0)                         L19080
L18232:
        mul (16|M0)              acc0.0<1>:f   r19.0<1;1,0>:f    r69.4<0;1,0>:f   {Compacted,$8.dst}
(W)     add3 (1|M0)              r4.0<1>:d     r68.0<0;0>:d      r57.4<0;0>:d      6:w
        mul (16|M0)              r2.0<1>:f     acc0.0<1;1,0>:f   r48.0<1;1,0>:f   {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r4.0<0;1,0>:d     r57.0<0;1,0>:uw  {Compacted,A@1}
(f1.1)  mov (16|M0)              r2.0<1>:f     -r2.0<1;1,0>:f                   {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r4.0<0;1,0>:d     r57.0<0;1,0>:d   {Compacted}
        mul (16|M0)              acc0.0<1>:f   r2.0<1;1,0>:f     r46.0<1;1,0>:f   {Compacted,A@1}
        add (16|M0)              r10.0<1>:d    r5.0<0;1,0>:d     r42.0<1;1,0>:d   {Compacted}
        mad (16|M0)              r36.0<1>:f    acc0.0<1;0>:f     r44.0<1;0>:f      r36.0<1>:f
(W)     mov (1|M0)               r6.0<1>:d     r10.0<0;1,0>:d                   {I@1}
(f0.1)  goto (16|M0)                         L18536                  L18536
L18352:
        shl (16|M0)              r2.0<1>:d     r10.0<1;1,0>:d    2:w               {Compacted,F@2}
        shr (16|M0)              r4.0<1>:ud    r10.0<1;1,0>:ud   30:w
        addc (8|M0)              r10.0<1>:ud   r2.0<1;1,0>:ud    r57.2<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r3.0<1;1,0>:ud    r57.2<0;1,0>:ud  {AccWrEn}
        sync.nop                             null                             {Compacted,$10.src}
        add3 (8|M0)              r13.1<2>:ud   r12.0<1;0>:ud     r4.0<1;0>:ud      r57.3<0>:ud      {I@2}
        mov (8|M8)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r13.0<2>:d    r10.0<1;1,0>:d
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M8)              r15.1<2>:ud   r18.0<1;0>:ud     r5.0<1;0>:ud      r57.3<0>:ud      {I@2}
        mov (8|M8)               r15.0<2>:d    r11.0<1;1,0>:d
        sync.nop                             null                             {Compacted,$2.src}
        send.ugm (16|M0)         r19      r13     null:0  0x0            0x08200580           {A@1,$14} // wr:4+0, rd:2; load.ugm.d32.a64
        goto (16|M0)                         L18536                  L18608
L18536:
        join (16|M0)                         L18608
L18552:
(W)     add (1|M0)               r2.0<1>:d     r6.0<0;1,0>:d     -r57.1<0;1,0>:d  {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r7.3<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$2.src}
(W)     send.ugm (1|M0)          r19      r3      null:0  a0.0        0x2220D500           {ExBSO,A@1,$14} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
L18608:
        join (16|M0)                         L19080
L18624:
        mul (16|M0)              acc0.0<1>:f   r19.0<1;1,0>:f    r69.7<0;1,0>:f   {Compacted,$14.dst}
(W)     add3 (1|M0)              r4.0<1>:d     r68.0<0;0>:d      r57.4<0;0>:d      7:w
        mul (16|M0)              r2.0<1>:f     acc0.0<1;1,0>:f   r48.0<1;1,0>:f   {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r4.0<0;1,0>:d     r57.0<0;1,0>:uw  {Compacted,A@1}
(f1.1)  mov (16|M0)              r2.0<1>:f     -r2.0<1;1,0>:f                   {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r4.0<0;1,0>:d     r57.0<0;1,0>:d   {Compacted}
        mul (16|M0)              acc0.0<1>:f   r2.0<1;1,0>:f     r46.0<1;1,0>:f   {Compacted,A@1}
        add (16|M0)              r10.0<1>:d    r5.0<0;1,0>:d     r42.0<1;1,0>:d   {Compacted}
        mad (16|M0)              r34.0<1>:f    acc0.0<1;0>:f     r44.0<1;0>:f      r34.0<1>:f
(W)     mov (1|M0)               r6.0<1>:d     r10.0<0;1,0>:d                   {I@1}
(f0.1)  goto (16|M0)                         L18928                  L18928
L18744:
        shl (16|M0)              r2.0<1>:d     r10.0<1;1,0>:d    2:w               {Compacted,F@2}
        shr (16|M0)              r4.0<1>:ud    r10.0<1;1,0>:ud   30:w
        addc (8|M0)              r10.0<1>:ud   r2.0<1;1,0>:ud    r57.2<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r3.0<1;1,0>:ud    r57.2<0;1,0>:ud  {AccWrEn}
        sync.nop                             null                             {Compacted,$10.src}
        add3 (8|M0)              r13.1<2>:ud   r12.0<1;0>:ud     r4.0<1;0>:ud      r57.3<0>:ud      {I@2}
        mov (8|M8)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r13.0<2>:d    r10.0<1;1,0>:d
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M8)              r15.1<2>:ud   r18.0<1;0>:ud     r5.0<1;0>:ud      r57.3<0>:ud      {I@2}
        mov (8|M8)               r15.0<2>:d    r11.0<1;1,0>:d
        sync.nop                             null                             {Compacted,$2.src}
        send.ugm (16|M0)         r19      r13     null:0  0x0            0x08200580           {A@1,$0} // wr:4+0, rd:2; load.ugm.d32.a64
        goto (16|M0)                         L18928                  L19000
L18928:
        join (16|M0)                         L19000
L18944:
(W)     add (1|M0)               r2.0<1>:d     r6.0<0;1,0>:d     -r57.1<0;1,0>:d  {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r7.3<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$2.src}
(W)     send.ugm (1|M0)          r19      r3      null:0  a0.0        0x2220D500           {ExBSO,A@1,$0} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
L19000:
        join (16|M0)                         L19080
L19016:
        mul (16|M0)              acc0.0<1>:f   r19.0<1;1,0>:f    r72.0<0;1,0>:f   {Compacted,$0.dst}
        mul (16|M0)              r2.0<1>:f     acc0.0<1;1,0>:f   r48.0<1;1,0>:f   {Compacted}
(f1.1)  mov (16|M0)              r2.0<1>:f     -r2.0<1;1,0>:f                   {Compacted,F@1}
        mul (16|M0)              acc0.0<1>:f   r2.0<1;1,0>:f     r46.0<1;1,0>:f   {Compacted,F@1}
        mad (16|M0)              r32.0<1>:f    acc0.0<1;0>:f     r44.0<1;0>:f      r32.0<1>:f
        goto (16|M0)                         L19080                  L21704
L19080:
        join (16|M0)                         L19112
L19096:
(f1.0)  goto (16|M0)                         L19112                  L21704
L19112:
        join (16|M0)                         L21704
L19128:
        cmp (16|M0)   (ne)f0.1   null<1>:f     r26.0<1;1,0>:f    r26.0<1;1,0>:f
(W)     mul (1|M0)               r57.4<1>:d    r72.5<0;1,0>:d    144:w
        sync.allrd                           ($0,$4,$7,$8,$9,$10,$12,$14)
(~f0.1) shr (16|M0)              r2.0<1>:ud    r26.0<1;1,0>:ud   16:w               {F@3}
(~f0.1) and (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     1:w               {I@1}
(~f0.1) add3 (16|M0)             r4.0<1>:d     r2.0<1;0>:d       r26.0<1;0>:d      32767:w               {I@1}
(~f0.1) and (16|M0)              r26.0<1>:d    r4.0<1;1,0>:d     -65536:d               {A@1}
        cmp (16|M0)   (ne)f0.1   null<1>:f     r26.0<1;1,0>:f    r26.0<1;1,0>:f   {I@1}
(W)     mov (16|M0)              r2.0<1>:ud    0xFF800000:ud
(~f0.1) sel (16|M0)              r2.0<1>:f     (abs)r26.0<1;1,0>:f  inf:f            {I@1}
(W)     sel (8|M0)    (ge)f0.0   r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {F@1}
(W)     mov (4|M0)               r5.0<1>:ud    r4.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r6.0<1>:f     r4.0<1;1,0>:f     r5.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r9.0<1>:ud    r6.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r10.0<1>:f    r6.0<1;1,0>:f     r9.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r57.3<1>:f    r10.0<0;1,0>:f    r10.1<0;1,0>:f   {F@1}
(W)     mul (1|M0)               r7.3<1>:f     r57.3<0;1,0>:f    0x3E2AAAAB:f               {F@1}
(W)     sel (1|M0)    (ge)f0.0   r8.3<1>:f     r7.3<0;1,0>:f     1.953125e-03:f               {F@1}
(W)     sel (1|M0)    (lt)f0.0   r7.3<1>:f     r8.3<0;1,0>:f     448.0:f               {F@1}
(W)     cmp (16|M0)   (lt)f1.1   null<1>:f     r7.3<0;1,0>:f     0.015625:f               {F@1}
(f1.1)  goto (16|M0)                         L19560                  L19560
L19464:
(W)     shr (1|M0)               r2.0<1>:ud    r7.3<0;1,0>:ud    20:w
(W)     mov (1|M0)               r4.0<1>:f     7.34683e-40:f
(W)     and (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     1:w               {Compacted,I@1}
(W)     add3 (1|M0)              r5.0<1>:d     r3.0<0;0>:d       r7.3<0;0>:d       r4.0<0>:d        {A@1}
(W)     shr (1|M0)               r6.0<1>:ud    r5.0<0;1,0>:ud    20:w               {I@1}
(W)     add (1|M0)               r57.2<1>:d    r6.0<0;1,0>:d     -960:w               {Compacted,I@1}
        goto (16|M0)                         L19560                  L19608
L19560:
        join (16|M0)                         L19608
L19576:
(W)     mul (1|M0)               r2.0<1>:f     r7.3<0;1,0>:f     512.0:f               {Compacted}
(W)     rnde (1|M0)              r3.0<1>:f     r2.0<0;1,0>:f                    {Compacted,F@1}
(W)     mov (1|M0)               r57.2<1>:ud   r3.0<0;1,0>:f                    {F@1}
L19608:
        join (16|M0)                         L21704
L19624:
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r57.2<0;1,0>:ud   0x8:uw              {I@2}
(f1.0)  goto (16|M0)                         L19696                  L19696
L19656:
(W)     shl (1|M0)               r2.0<1>:d     r57.2<0;1,0>:d    20:w               {Compacted}
(W)     add (1|M0)               r57.0<1>:d    r2.0<0;1,0>:d     1006632960:d               {I@1}
        goto (16|M0)                         L19696                  L19728
L19696:
        join (16|M0)                         L19728
L19712:
(W)     mov (1|M0)               r2.0<1>:f     r57.2<0;1,0>:ud                  {Compacted,I@3}
(W)     mul (1|M0)               r57.0<1>:f    r2.0<0;1,0>:f     1.953125e-03:f               {Compacted,F@1}
L19728:
        join (16|M0)                         L21704
L19744:
(W)     mul (1|M0)               r2.0<1>:f     r57.0<0;1,0>:f    0.25:f               {Compacted,F@1}
(W)     mul (1|M0)               r3.0<1>:f     r57.0<0;1,0>:f    0.75:f               {Compacted}
(W)     mul (1|M0)               r6.0<1>:f     r57.0<0;1,0>:f    1.25:f               {Compacted}
(W)     mul (1|M0)               r7.3<1>:f     r57.0<0;1,0>:f    1.75:f               {Compacted}
(W)     mul (1|M0)               r8.3<1>:f     r57.0<0;1,0>:f    2.5:f               {Compacted}
        cmp (16|M0)   (gt)f0.1   r4.0<1>:f     (abs)r26.0<1;1,0>:f  r2.0<0;1,0>:f {F@5}
        cmp (16|M0)   (ge)f1.1   r10.0<1>:f    (abs)r26.0<1;1,0>:f  r3.0<0;1,0>:f {F@5}
        sync.allrd                           ($0,$4,$7,$8,$9,$10,$12,$14)
        cmp (16|M0)   (gt)f1.0   r12.0<1>:f    (abs)r26.0<1;1,0>:f  r6.0<0;1,0>:f {F@5}
(W)     mul (1|M0)               r9.0<1>:f     r57.0<0;1,0>:f    3.5:f               {Compacted}
        sync.nop                             null                             {Compacted,$13.src}
        cmp (16|M0)   (ge)f0.1   r16.0<1>:f    (abs)r26.0<1;1,0>:f  r7.3<0;1,0>:f {F@6}
(W)     mul (1|M0)               r2.0<1>:f     r57.0<0;1,0>:f    5.0:f               {Compacted}
        sync.allwr                           ($0,$1,$3,$4,$5,$6,$7,$8,$9,$12,$14,$15)
        sync.allrd                           ($2,$11)
        cmp (16|M0)   (gt)f1.1   r20.0<1>:f    (abs)r26.0<1;1,0>:f  r8.3<0;1,0>:f {F@7}
        add3 (16|M0)             r14.0<1>:d    -r4.0<1;0>:d      -r10.0<1;0>:d     -r12.0<1>:d      {A@5}
        cmp (16|M0)   (ge)f1.0   r22.0<1>:f    (abs)r26.0<1;1,0>:f  r9.0<0;1,0>:f {F@4}
        cmp (16|M0)   (gt)f0.1   r24.0<1>:f    (abs)r26.0<1;1,0>:f  r2.0<0;1,0>:f {F@3}
        add3 (16|M0)             r18.0<1>:d    r14.0<1;0>:d      -r16.0<1;0>:d     -r20.0<1>:d      {A@1}
        shr (16|M0)              r26.0<1>:ud   r26.0<1;1,0>:ud   28:w               {F@1}
        add3 (16|M0)             r12.0<1>:d    r18.0<1;0>:d      -r22.0<1;0>:d     -r24.0<1>:d      {I@2}
        and (16|M0)   (eq)f1.1   null<1>:d     r30.0<1;1,0>:d    1:w
        bfn.0xEA (16|M0)         r4.0<1>:ud    r12.0<1;0>:ud     r26.0<1;0>:ud     r69.5<0>:ud      {I@2} // s0|s1&s2
(W)     mov (8|M0)               r10.0<2>:d    r4.1<2;1,0>:d                    {I@1}
(W)     mov (8|M0)               r10.1<2>:d    r4.0<2;1,0>:d
        and (16|M0)              r16.0<1>:d    r26.0<1;1,0>:d    8:w               {Compacted}
        mov (16|M0)              r2.0<1>:d     r10.0<1;1,0>:d                   {I@2}
(~f1.1) goto (16|M0)                         L20240                  L20240
L20136:
        shl (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     4:w               {Compacted,I@2}
        shr (16|M0)              r4.0<1>:ud    r28.0<1;1,0>:ud   1:w
(W)     mov (1|M0)               a0.0<1>:ud    r8.1<0;1,0>:d                    {A@1}
        bfn.0xFE (16|M0)         r2.0<1>:ud    r2.0<1;0>:ud      r12.0<1;0>:ud     r16.0<1>:ud      {I@3} // s0|s1|s2
        add3 (16|M0)             r10.0<1>:d    r7.1<0;0>:d       r57.4<0;0>:d      r4.0<1>:d        {I@3}
        mov (16|M0)              r12.0<1>:ud   r2.0<4;1,0>:ub                   {I@2}
        send.ugm (16|M0)         null     r10     r12:2   a0.0        0x24000904           {ExBSO,A@1,$5} // wr:2+2, rd:0; store.ugm.d8u32.a32.bss[a0.0]
L20240:
        join (16|M0)                         L21704
L20256:
(~f0.0) goto (16|M0)                         L20408                  L20408
L20272:
(W)     cmp (1|M0)    (eq)f1.0   null<1>:f     r57.3<0;1,0>:f    inf:f
        shr (16|M0)              r12.0<1>:ud   r28.0<1;1,0>:ud   4:w               {$5.src}
(W)     mov (1|M0)               a0.0<1>:ud    r8.1<0;1,0>:d                    {A@1}
(W&~f1.0) cmp (1|M0)  (ne)f1.0   null<1>:f     r57.3<0;1,0>:f    r57.3<0;1,0>:f
        add (16|M0)              r12.0<1>:d    r57.4<0;1,0>:d    r12.0<1;1,0>:d   {Compacted,I@2}
        add3 (16|M0)             r4.0<1>:d     r7.1<0;0>:d       r12.0<1;0>:d      128:w               {I@1}
(W&~f1.0) sel (1|M0)             r2.0<2>:b     r57.8<0;1,0>:b    127:w
        mov (16|M0)              r10.0<1>:ud   r2.0<0;1,0>:ub                   {I@1}
        send.ugm (16|M0)         null     r4      r10:2   a0.0        0x24000904           {ExBSO,A@1,$6} // wr:2+2, rd:0; store.ugm.d8u32.a32.bss[a0.0]
L20408:
        join (16|M0)                         L21704
L20424:
(W)     mul (1|M0)               acc0.0<1>:d   r68.6<0;1,0>:d    r6.8<0;1,0>:uw
(W)     mach (1|M0)              r4.0<1>:d     r68.6<0;1,0>:d    r6.4<0;1,0>:d    {$6.src}
(W)     mov (1|M0)               a0.0<1>:ud    r8.0<0;1,0>:d                    {A@1}
(W)     add3 (1|M0)              r2.0<1>:d     r4.0<0;0>:d       r69.6<0;0>:d      -r57.1<0>:d      {I@2}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.ugm (1|M0)          r30      r3      null:0  a0.0        0x2220D500           {ExBSO,A@1,$15} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        cmp (16|M0)   (ne)f0.1   null<1>:f     r30.0<1;1,0>:f    r30.0<1;1,0>:f   {$15.dst}
(~f0.1) shr (16|M0)              r2.0<1>:ud    r30.0<1;1,0>:ud   16:w
(~f0.1) and (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     1:w               {I@1}
(~f0.1) add3 (16|M0)             r4.0<1>:d     r2.0<1;0>:d       r30.0<1;0>:d      32767:w               {I@1}
(~f0.1) and (16|M0)              r30.0<1>:d    r4.0<1;1,0>:d     -65536:d               {A@1}
        cmp (16|M0)   (ne)f1.0   null<1>:f     r30.0<1;1,0>:f    r30.0<1;1,0>:f   {I@1}
(W)     mov (16|M0)              r2.0<1>:f     -inf:f                               {Compacted}
(~f1.0) sel (16|M0)              r2.0<1>:f     (abs)r30.0<1;1,0>:f  inf:f
(W)     sel (8|M0)    (ge)f0.0   r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {F@1}
(W)     mov (4|M0)               r5.0<1>:ud    r4.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r6.0<1>:f     r4.0<1;1,0>:f     r5.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r8.0<1>:ud    r6.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r9.0<1>:f     r6.0<1;1,0>:f     r8.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r68.4<1>:f    r9.0<0;1,0>:f     r9.1<0;1,0>:f    {F@1}
(W)     mul (1|M0)               r7.1<1>:f     r68.4<0;1,0>:f    0x3E2AAAAB:f               {F@1}
        sync.nop                             null                             {Compacted,$5.src}
(W)     sel (1|M0)    (ge)f0.0   r10.0<1>:f    r7.1<0;1,0>:f     1.953125e-03:f               {F@1}
(W)     sel (1|M0)    (lt)f0.0   r7.1<1>:f     r10.0<0;1,0>:f    448.0:f               {F@1}
(W)     cmp (16|M0)   (lt)f1.0   null<1>:f     r7.1<0;1,0>:f     0.015625:f               {F@1}
(f1.0)  goto (16|M0)                         L20912                  L20912
L20816:
(W)     shr (1|M0)               r2.0<1>:ud    r7.1<0;1,0>:ud    20:w
(W)     mov (1|M0)               r4.0<1>:f     7.34683e-40:f
(W)     and (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     1:w               {Compacted,I@1}
(W)     add3 (1|M0)              r5.0<1>:d     r3.0<0;0>:d       r7.1<0;0>:d       r4.0<0>:d        {A@1}
(W)     shr (1|M0)               r6.0<1>:ud    r5.0<0;1,0>:ud    20:w               {I@1}
(W)     add (1|M0)               r68.3<1>:d    r6.0<0;1,0>:d     -960:w               {Compacted,I@1}
        goto (16|M0)                         L20912                  L20960
L20912:
        join (16|M0)                         L20960
L20928:
(W)     mul (1|M0)               r2.0<1>:f     r7.1<0;1,0>:f     512.0:f               {Compacted}
(W)     rnde (1|M0)              r3.0<1>:f     r2.0<0;1,0>:f                    {Compacted,F@1}
(W)     mov (1|M0)               r68.3<1>:ud   r3.0<0;1,0>:f                    {F@1}
L20960:
        join (16|M0)                         L21704
L20976:
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r68.3<0;1,0>:ud   0x8:uw              {I@2}
(f0.1)  goto (16|M0)                         L21048                  L21048
L21008:
(W)     shl (1|M0)               r2.0<1>:d     r68.3<0;1,0>:d    20:w               {Compacted}
(W)     add (1|M0)               r68.0<1>:d    r2.0<0;1,0>:d     1006632960:d               {I@1}
        goto (16|M0)                         L21048                  L21080
L21048:
        join (16|M0)                         L21080
L21064:
(W)     mov (1|M0)               r2.0<1>:f     r68.3<0;1,0>:ud                  {Compacted,I@3}
(W)     mul (1|M0)               r68.0<1>:f    r2.0<0;1,0>:f     1.953125e-03:f               {Compacted,F@1}
L21080:
        join (16|M0)                         L21704
L21096:
(W)     mul (1|M0)               r2.0<1>:f     r68.0<0;1,0>:f    0.25:f               {Compacted,F@1}
(W)     mul (1|M0)               r3.0<1>:f     r68.0<0;1,0>:f    0.75:f               {Compacted}
(W)     mul (1|M0)               r6.0<1>:f     r68.0<0;1,0>:f    1.25:f               {Compacted}
(W)     mul (1|M0)               r7.1<1>:f     r68.0<0;1,0>:f    1.75:f               {Compacted}
(W)     mul (1|M0)               r8.0<1>:f     r68.0<0;1,0>:f    2.5:f               {Compacted}
        cmp (16|M0)   (gt)f0.1   r4.0<1>:f     (abs)r30.0<1;1,0>:f  r2.0<0;1,0>:f {F@5}
        cmp (16|M0)   (ge)f1.0   r10.0<1>:f    (abs)r30.0<1;1,0>:f  r3.0<0;1,0>:f {F@5}
        cmp (16|M0)   (gt)f0.1   r12.0<1>:f    (abs)r30.0<1;1,0>:f  r6.0<0;1,0>:f {F@5}
(W)     mul (1|M0)               r9.0<1>:f     r68.0<0;1,0>:f    3.5:f               {Compacted}
(W)     mul (1|M0)               r2.0<1>:f     r68.0<0;1,0>:f    5.0:f               {Compacted}
        cmp (16|M0)   (ge)f1.0   r16.0<1>:f    (abs)r30.0<1;1,0>:f  r7.1<0;1,0>:f {F@7}
        cmp (16|M0)   (gt)f0.1   r20.0<1>:f    (abs)r30.0<1;1,0>:f  r8.0<0;1,0>:f {F@7}
        add3 (16|M0)             r14.0<1>:d    -r4.0<1;0>:d      -r10.0<1;0>:d     -r12.0<1>:d      {A@5}
        cmp (16|M0)   (ge)f1.0   r22.0<1>:f    (abs)r30.0<1;1,0>:f  r9.0<0;1,0>:f {F@4}
        cmp (16|M0)   (gt)f0.1   r24.0<1>:f    (abs)r30.0<1;1,0>:f  r2.0<0;1,0>:f {F@4}
        add3 (16|M0)             r18.0<1>:d    r14.0<1;0>:d      -r16.0<1;0>:d     -r20.0<1>:d      {A@1}
        shr (16|M0)              r26.0<1>:ud   r30.0<1;1,0>:ud   28:w
        add3 (16|M0)             r12.0<1>:d    r18.0<1;0>:d      -r22.0<1;0>:d     -r24.0<1>:d      {A@1}
        bfn.0xEA (16|M0)         r4.0<1>:ud    r12.0<1;0>:ud     r26.0<1;0>:ud     r69.5<0>:ud      {I@1} // s0|s1&s2
(W)     mov (8|M0)               r10.0<2>:d    r4.1<2;1,0>:d                    {I@1}
(W)     mov (8|M0)               r10.1<2>:d    r4.0<2;1,0>:d
        and (16|M0)              r16.0<1>:d    r26.0<1;1,0>:d    8:w               {Compacted}
        mov (16|M0)              r2.0<1>:d     r10.0<1;1,0>:d                   {I@2}
(~f1.1) goto (16|M0)                         L21520                  L21520
L21416:
        shl (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     4:w               {Compacted,I@2}
        shr (16|M0)              r4.0<1>:ud    r28.0<1;1,0>:ud   1:w
(W)     mov (1|M0)               a0.0<1>:ud    r8.2<0;1,0>:d                    {A@1}
        bfn.0xFE (16|M0)         r2.0<1>:ud    r2.0<1;0>:ud      r12.0<1;0>:ud     r16.0<1>:ud      {I@3} // s0|s1|s2
        add3 (16|M0)             r10.0<1>:d    r7.2<0;0>:d       r57.4<0;0>:d      r4.0<1>:d        {I@3}
        mov (16|M0)              r12.0<1>:ud   r2.0<4;1,0>:ub                   {I@2}
        send.ugm (16|M0)         null     r10     r12:2   a0.0        0x24000904           {ExBSO,A@1,$1} // wr:2+2, rd:0; store.ugm.d8u32.a32.bss[a0.0]
L21520:
        join (16|M0)                         L21704
L21536:
(~f0.0) goto (16|M0)                         L21704                  L22448
L21552:
(W)     cmp (1|M0)    (eq)f0.1   null<1>:f     r68.4<0;1,0>:f    inf:f
        shr (16|M0)              r12.0<1>:ud   r28.0<1;1,0>:ud   4:w               {$1.src}
(W)     mov (1|M0)               a0.0<1>:ud    r8.2<0;1,0>:d                    {A@1}
(W&~f0.1) cmp (1|M0)  (ne)f0.1   null<1>:f     r68.4<0;1,0>:f    r68.4<0;1,0>:f
        add (16|M0)              r12.0<1>:d    r57.4<0;1,0>:d    r12.0<1;1,0>:d   {Compacted,I@2}
        add3 (16|M0)             r4.0<1>:d     r7.2<0;0>:d       r12.0<1;0>:d      128:w               {I@1}
(W&~f0.1) sel (1|M0)             r2.0<2>:b     r68.12<0;1,0>:b   127:w
        mov (16|M0)              r10.0<1>:ud   r2.0<0;1,0>:ub                   {I@1}
        send.ugm (16|M0)         null     r4      r10:2   a0.0        0x24000904           {ExBSO,A@1,$3} // wr:2+2, rd:0; store.ugm.d8u32.a32.bss[a0.0]
        goto (16|M0)                         L21704                  L22448
L21704:
        join (16|M0)                         L22448
L21720:
(W)     mul (1|M0)               acc0.0<1>:d   r72.1<0;1,0>:d    r6.8<0;1,0>:uw
(W)     add3 (1|M0)              r6.0<1>:d     r69.0<0;0>:d      r68.2<0;0>:d      1:w
        sync.nop                             null                             {Compacted,$3.src}
(W)     mach (1|M0)              r4.0<1>:d     r72.1<0;1,0>:d    r6.4<0;1,0>:d    {$6.src}
(W)     mul (1|M0)               acc0.0<1>:d   r6.0<0;1,0>:d     r6.8<0;1,0>:uw   {Compacted,I@2}
        sync.nop                             null                             {Compacted,$10.src}
(W)     add3 (1|M0)              r2.0<1>:d     r69.6<0;0>:d      r68.1<0;0>:d      r4.0<0>:d        {I@2}
(W)     add3 (1|M0)              r4.0<1>:d     r69.0<0;0>:d      r68.2<0;0>:d      2:w
(W)     mach (1|M0)              r8.0<1>:d     r6.0<0;1,0>:d     r6.4<0;1,0>:d    {Compacted}
(W)     add3 (1|M0)              r6.0<1>:d     r69.0<0;0>:d      r68.2<0;0>:d      3:w
(W)     mul (1|M0)               acc0.0<1>:d   r4.0<0;1,0>:d     r6.8<0;1,0>:uw   {Compacted,I@3}
        sync.nop                             null                             {Compacted,$1.src}
(W)     mach (1|M0)              r12.0<1>:d    r4.0<0;1,0>:d     r6.4<0;1,0>:d    {Compacted,$5.src}
(W)     mul (1|M0)               acc0.0<1>:d   r6.0<0;1,0>:d     r6.8<0;1,0>:uw   {Compacted,I@3}
(W)     add3 (1|M0)              r4.0<1>:d     r69.0<0;0>:d      r68.2<0;0>:d      4:w
(W)     add3 (1|M0)              r9.0<1>:d     r69.6<0;0>:d      r68.1<0;0>:d      r8.0<0>:d
(W)     mach (1|M0)              r8.0<1>:d     r6.0<0;1,0>:d     r6.4<0;1,0>:d    {Compacted}
(W)     add3 (1|M0)              r6.0<1>:d     r69.0<0;0>:d      r68.2<0;0>:d      5:w
(W)     mul (1|M0)               acc0.0<1>:d   r4.0<0;1,0>:d     r6.8<0;1,0>:uw   {Compacted,I@4}
        sync.allrd                           ($0,$4,$7,$8,$12,$14)
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,$9.src}
(W)     add3 (1|M0)              r2.0<1>:d     r69.6<0;0>:d      r68.1<0;0>:d      r12.0<0>:d
(W)     mach (1|M0)              r12.0<1>:d    r4.0<0;1,0>:d     r6.4<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r6.0<0;1,0>:d     r6.8<0;1,0>:uw   {Compacted,I@5}
(W)     add3 (1|M0)              r4.0<1>:d     r69.0<0;0>:d      r68.2<0;0>:d      6:w
(W)     add3 (1|M0)              r7.1<1>:d     r69.6<0;0>:d      r68.1<0;0>:d      r8.0<0>:d
(W)     mach (1|M0)              r8.0<1>:d     r6.0<0;1,0>:d     r6.4<0;1,0>:d    {Compacted}
(W)     add3 (1|M0)              r6.0<1>:d     r69.0<0;0>:d      r68.2<0;0>:d      7:w
(W)     mov (1|M0)               a0.0<1>:ud    r7.6<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r4.0<0;1,0>:d     r6.8<0;1,0>:uw   {Compacted,I@5}
(W)     add (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted}
(W)     add3 (1|M0)              r2.0<1>:d     r69.6<0;0>:d      r68.1<0;0>:d      r12.0<0>:d
(W)     mach (1|M0)              r12.0<1>:d    r4.0<0;1,0>:d     r6.4<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r6.0<0;1,0>:d     r6.8<0;1,0>:uw   {Compacted,I@7}
(W)     shl (1|M0)               r10.0<1>:d    r9.0<0;1,0>:d     2:w               {Compacted}
(W)     shl (1|M0)               r9.0<1>:d     r7.1<0;1,0>:d     2:w               {Compacted}
(W)     add3 (1|M0)              r7.1<1>:d     r69.6<0;0>:d      r68.1<0;0>:d      r8.0<0>:d
(W)     mach (1|M0)              r8.0<1>:d     r6.0<0;1,0>:d     r6.4<0;1,0>:d    {Compacted}
(W)     send.ugm (1|M0)          null     r5      r26:2   a0.0        0x2200C704           {ExBSO,A@7,$15} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
(W)     add (1|M0)               r11.0<1>:d    r10.0<0;1,0>:d    r7.0<0;1,0>:d    {Compacted,I@4}
(W)     add (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted,$15.src}
(W)     add (1|M0)               r10.0<1>:d    r9.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted,I@5}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted}
(W)     shl (1|M0)               r9.0<1>:d     r7.1<0;1,0>:d     2:w               {Compacted,I@6}
(W)     add3 (1|M0)              r2.0<1>:d     r69.6<0;0>:d      r68.1<0;0>:d      r12.0<0>:d
(W)     add3 (1|M0)              r7.1<1>:d     r69.6<0;0>:d      r68.1<0;0>:d      r8.0<0>:d        {I@7}
(W)     send.ugm (1|M0)          null     r11     r22:2   a0.0        0x2200C704           {ExBSO,A@7,$6} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r5      r24:2   a0.0        0x2200C704           {ExBSO,A@6,$13} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r10     r40:2   a0.0        0x2200C704           {ExBSO,A@5,$11} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$13.src}
(W)     add (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted,I@4}
        sync.nop                             null                             {Compacted,$11.src}
(W)     add (1|M0)               r10.0<1>:d    r9.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted,I@4}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@4}
(W)     shl (1|M0)               r9.0<1>:d     r7.1<0;1,0>:d     2:w               {Compacted,I@4}
(W)     send.ugm (1|M0)          null     r5      r38:2   a0.0        0x2200C704           {ExBSO,A@4,$3} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r10     r36:2   a0.0        0x2200C704           {ExBSO,A@3,$5} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$3.src}
(W)     add (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted,I@2}
        sync.nop                             null                             {Compacted,$5.src}
(W)     add (1|M0)               r10.0<1>:d    r9.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted,I@2}
(W)     send.ugm (1|M0)          null     r5      r34:2   a0.0        0x2200C704           {ExBSO,A@2,$1} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r10     r32:2   a0.0        0x2200C704           {ExBSO,A@1,$10} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
L22448:
        join (16|M0)                         L22464
L22464:
(W)     mov (8|M0)               r127.0<1>:f   r56.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L22488:
(W)     mov (16|M0)              null<1>:ud    0x1AA12B87:ud
(W)     mov (16|M0)              null<1>:ud    0x7715E95D:ud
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
