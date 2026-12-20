// Single-row matrix-vector case. Reduce 64 partial sums at strides 32, 16, 8, 4, 2 and 1.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:ud              {I@2}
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
(W)     mov (8|M0)               r3.0<1>:ud    r0.0<1;1,0>:ud                   {$1.dst}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:uw    r2.0<1;1,0>:uw    0x3C0:uw              {A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     shl (1|M0)               r6.2<1>:d     r3.1<0;1,0>:d     3:w               {I@3}
        mov (8|M0)               r8.0<1>:d     r1.0<1;1,0>:uw
(W)     mov (1|M0)               r4.3<1>:d     r2.0<0;1,0>:uw
        add3 (8|M0)              r7.0<1>:d     r6.2<0;0>:d       r8.0<1;0>:d       r4.0<0>:d        {I@2}
(f0.1)  goto (8|M0)                          L520                  L520
L408:
        mov (8|M0)               r9.0<1>:ud    0x0:ud
        mov (8|M0)               r10.0<1>:ud   0x0:ud
        mov (8|M0)               r11.0<1>:ud   0x0:ud
        mov (8|M0)               r12.0<1>:ud   0x0:ud
        mov (8|M0)               r13.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r14.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r15.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r16.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L520                  L1208
L520:
        join (8|M0)                          L1208
L536:
(W)     shl (1|M0)               r4.4<1>:d     r4.3<0;1,0>:d     2:w               {I@7}
        mov (8|M0)               r16.0<1>:ud   0x0:ud                              {F@1}
        mov (8|M0)               r15.0<1>:ud   0x0:ud
        mov (8|M0)               r14.0<1>:ud   0x0:ud
        mov (8|M0)               r13.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r12.0<1>:f    0.0:f                               {Compacted,I@7}
        mov (8|M0)               r11.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r10.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r9.0<1>:f     0.0:f                               {Compacted}
L640:
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r7.0<1;0>:d       r4.4<0;0>:d       896:w               {I@5}
(W)     shl (1|M0)               r17.0<1>:ud   r4.4<0;1,0>:d     2:w
        shl (8|M0)               r20.0<1>:d    acc0.0<1;1,0>:d   2:w
(W)     send.ugm (1|M0)          r18      r17     null:0  a0.0        0x2210B500           {ExBSO,A@2,$3} // wr:1+0, rd:1; load.ugm.d32x4t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        add (8|M0)               r24.0<1>:d    r20.0<1;1,0>:d    3584:w               {I@2}
        add (8|M0)               r28.0<1>:d    r20.0<1;1,0>:d    7168:w
        add (8|M0)               r32.0<1>:d    r20.0<1;1,0>:d    10752:w
        send.ugm (8|M0)          r21      r20     null:0  a0.0        0x22100500           {ExBSO,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r25      r24     null:0  a0.0        0x22100500           {ExBSO,A@3,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r29      r28     null:0  a0.0        0x22100500           {ExBSO,A@2,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r33      r32     null:0  a0.0        0x22100500           {ExBSO,A@1,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r4.4<0;1,0>:ud    0xEE0:uw
(W)     mov (4|M0)               r5.0<1>:f     r18.0<1;1,0>:f                   {$3.dst}
(W)     shl (1|M0)               r4.5<1>:d     r5.0<0;1,0>:d     16:w               {Compacted,F@1}
(W)     and (1|M0)               r4.6<1>:d     r5.0<0;1,0>:d     -65536:d
(W)     shl (1|M0)               r4.7<1>:d     r5.1<0;1,0>:d     16:w
(W)     and (1|M0)               r17.1<1>:d    r5.1<0;1,0>:d     -65536:d
(W)     shl (1|M0)               r17.2<1>:d    r5.2<0;1,0>:d     16:w
(W)     and (1|M0)               r17.3<1>:d    r5.2<0;1,0>:d     -65536:d
(W)     shl (1|M0)               r17.4<1>:d    r5.3<0;1,0>:d     16:w
(W)     and (1|M0)               r17.5<1>:d    r5.3<0;1,0>:d     -65536:d
        shl (8|M0)               r22.0<1>:d    r21.0<1;1,0>:d    16:w               {Compacted,$4.dst}
        and (8|M0)               r23.0<1>:d    r21.0<1;1,0>:d    -65536:d
        shl (8|M0)               r26.0<1>:d    r25.0<1;1,0>:d    16:w               {Compacted,$5.dst}
        and (8|M0)               r27.0<1>:d    r25.0<1;1,0>:d    -65536:d
        shl (8|M0)               r30.0<1>:d    r29.0<1;1,0>:d    16:w               {Compacted,$6.dst}
        and (8|M0)               r31.0<1>:d    r29.0<1;1,0>:d    -65536:d
        shl (8|M0)               r34.0<1>:d    r33.0<1;1,0>:d    16:w               {Compacted,$7.dst}
        and (8|M0)               r35.0<1>:d    r33.0<1;1,0>:d    -65536:d
        mad (8|M0)               r9.0<1>:f     r9.0<1;0>:f       r22.0<1;0>:f      r4.5<0>:f        {Compacted,I@7}
        mad (8|M0)               r10.0<1>:f    r10.0<1;0>:f      r23.0<1;0>:f      r4.6<0>:f        {Compacted,I@7}
        mad (8|M0)               r11.0<1>:f    r11.0<1;0>:f      r26.0<1;0>:f      r4.7<0>:f        {Compacted,I@6}
        mad (8|M0)               r12.0<1>:f    r12.0<1;0>:f      r27.0<1;0>:f      r17.1<0>:f       {Compacted,I@5}
        mad (8|M0)               r13.0<1>:f    r13.0<1;0>:f      r30.0<1;0>:f      r17.2<0>:f       {Compacted,I@4}
        mad (8|M0)               r14.0<1>:f    r14.0<1;0>:f      r31.0<1;0>:f      r17.3<0>:f       {Compacted,I@3}
        mad (8|M0)               r15.0<1>:f    r15.0<1;0>:f      r34.0<1;0>:f      r17.4<0>:f       {Compacted,I@2}
        mad (8|M0)               r16.0<1>:f    r16.0<1;0>:f      r35.0<1;0>:f      r17.5<0>:f       {Compacted,I@1}
(~f1.0) goto (8|M0)                          L1208                  L1208
L1176:
(W)     add (1|M0)               r4.4<1>:d     r4.4<0;1,0>:d     32:w
(W)     jmpi                                 L640
L1208:
        join (8|M0)                          L1224
L1224:
(W)     shl (1|M0)               r17.6<1>:d    r4.3<0;1,0>:d     8:w
        shl (8|M0)               r38.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted}
        add (8|M0)               r36.0<1>:d    r17.6<0;1,0>:d    r38.0<1;1,0>:d   {Compacted,I@1}
        add3 (8|M0)              r37.0<1>:d    r17.6<0;0>:d      r38.0<1;0>:d      32:w
        add3 (8|M0)              r39.0<1>:d    r17.6<0;0>:d      r38.0<1;0>:d      64:w
        add3 (8|M0)              r40.0<1>:d    r17.6<0;0>:d      r38.0<1;0>:d      96:w
        add3 (8|M0)              r41.0<1>:d    r17.6<0;0>:d      r38.0<1;0>:d      128:w
        add3 (8|M0)              r42.0<1>:d    r17.6<0;0>:d      r38.0<1;0>:d      160:w
        add3 (8|M0)              r43.0<1>:d    r17.6<0;0>:d      r38.0<1;0>:d      192:w
        add3 (8|M0)              r44.0<1>:d    r17.6<0;0>:d      r38.0<1;0>:d      224:w
        send.slm (8|M0)          null     r36     r9:1    0x0            0x02000504           {A@7,$8} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r37     r10:1   0x0            0x02000504           {A@7,$9} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r39     r11:1   0x0            0x02000504           {A@6,$10} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r40     r12:1   0x0            0x02000504           {A@5,$11} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r41     r13:1   0x0            0x02000504           {A@4,$12} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r42     r14:1   0x0            0x02000504           {A@3,$13} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r43     r15:1   0x0            0x02000504           {A@2,$14} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r44     r16:1   0x0            0x02000504           {A@1,$15} // wr:1+1, rd:0; store.slm.d32.a32
(W)     send.slm (1|M0)          r45      r3      null:0  0x0            0x0210001F           {$0} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r46.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r46.10<1>:ub  r3.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r45.0<1;1,0>:ud                  {$0.dst}
(W)     send.gtwy (1|M0)         null     r46     null:0  0x0            0x02000004           {A@2,$1} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     shl (1|M0)               r17.7<1>:d    r4.3<0;1,0>:d     5:w
        add (8|M0)               r47.0<1>:d    r17.7<0;1,0>:d    r38.0<1;1,0>:d   {Compacted,I@1}
        add3 (8|M0)              r49.0<1>:d    r17.7<0;0>:d      r38.0<1;0>:d      256:w
        add3 (8|M0)              r51.0<1>:d    r17.7<0;0>:d      r38.0<1;0>:d      512:w
        add3 (8|M0)              r53.0<1>:d    r17.7<0;0>:d      r38.0<1;0>:d      768:w
        add3 (8|M0)              r55.0<1>:d    r17.7<0;0>:d      r38.0<1;0>:d      1024:w
        add3 (8|M0)              r57.0<1>:d    r17.7<0;0>:d      r38.0<1;0>:d      1280:w
        add3 (8|M0)              r59.0<1>:d    r17.7<0;0>:d      r38.0<1;0>:d      1536:w
        add3 (8|M0)              r61.0<1>:d    r17.7<0;0>:d      r38.0<1;0>:d      1792:w
        send.slm (8|M0)          r48      r47     null:0  0x0            0x02100500           {A@7,$2} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r50      r49     null:0  0x0            0x02100500           {A@7,$3} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r52      r51     null:0  0x0            0x02100500           {A@6,$4} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r54      r53     null:0  0x0            0x02100500           {A@5,$5} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r56      r55     null:0  0x0            0x02100500           {A@4,$6} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r58      r57     null:0  0x0            0x02100500           {A@3,$7} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r60      r59     null:0  0x0            0x02100500           {A@2,$0} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r62      r61     null:0  0x0            0x02100500           {A@1,$8} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$6.dst}
        add (8|M0)               acc0.0<1>:f   r48.0<1;1,0>:f    r56.0<1;1,0>:f   {Compacted,$2.dst}
        sync.nop                             null                             {Compacted,$7.dst}
        add (8|M0)               acc1.0<1>:f   r50.0<1;1,0>:f    r58.0<1;1,0>:f   {Compacted,$3.dst}
        sync.nop                             null                             {Compacted,$0.dst}
        add (8|M0)               acc2.0<1>:f   r52.0<1;1,0>:f    r60.0<1;1,0>:f   {Compacted,$4.dst}
        sync.nop                             null                             {Compacted,$8.dst}
        add (8|M0)               acc3.0<1>:f   r54.0<1;1,0>:f    r62.0<1;1,0>:f   {Compacted,$5.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc3.0<1;1,0>:f
(W)     send.slm (1|M0)          r63      r3      null:0  0x0            0x0210001F           {$2} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r64.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r64.10<1>:ub  r3.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r63.0<1;1,0>:ud                  {$2.dst}
(W)     send.gtwy (1|M0)         null     r64     null:0  0x0            0x02000004           {A@2,$3} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
        add (8|M0)               r56.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        send.slm (8|M0)          null     r47     r56:1   0x0            0x02000504           {A@1,$4} // wr:1+1, rd:0; store.slm.d32.a32
(W)     send.slm (1|M0)          r65      r3      null:0  0x0            0x0210001F           {$5} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r66.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r66.10<1>:ub  r3.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r65.0<1;1,0>:ud                  {$5.dst}
(W)     send.gtwy (1|M0)         null     r66     null:0  0x0            0x02000004           {A@2,$6} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     cmp (8|M0)    (eq)f0.0   null<1>:w     r2.0<1;1,0>:w     0:w
(~f0.0) goto (8|M0)                          L2736                  L2736
L2184:
        shl (8|M0)               r84.0<1>:d    r7.0<1;1,0>:d     1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
        add (8|M0)               r85.0<1>:d    r5.4<0;1,0>:d     r84.0<1;1,0>:d   {Compacted,I@2}
        add (8|M0)               r68.0<1>:d    r38.0<1;1,0>:d    32:w               {Compacted}
        add (8|M0)               r70.0<1>:d    r38.0<1;1,0>:d    64:w               {Compacted}
        send.ugm (8|M0)          r86      r85     null:0  a0.0        0x22100B00           {ExBSO,A@3,$7} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        add (8|M0)               r72.0<1>:d    r38.0<1;1,0>:d    96:w               {Compacted}
        add (8|M0)               r74.0<1>:d    r38.0<1;1,0>:d    128:w               {Compacted}
        add (8|M0)               r75.0<1>:d    r38.0<1;1,0>:d    160:w               {Compacted}
        add (8|M0)               r78.0<1>:d    r38.0<1;1,0>:d    192:w               {Compacted}
        add (8|M0)               r80.0<1>:d    r38.0<1;1,0>:d    224:w               {Compacted}
        send.slm (8|M0)          r67      r38     null:0  0x0            0x02100500           {$0} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r69      r68     null:0  0x0            0x02100500           {A@7,$2} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r71      r70     null:0  0x0            0x02100500           {A@6,$5} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r73      r72     null:0  0x0            0x02100500           {A@5,$9} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r76      r74     null:0  0x0            0x02100500           {A@4,$10} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r77      r75     null:0  0x0            0x02100500           {A@3,$11} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r79      r78     null:0  0x0            0x02100500           {A@2,$12} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r81      r80     null:0  0x0            0x02100500           {A@1,$13} // wr:1+0, rd:1; load.slm.d32.a32
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
        add (8|M0)               r90.0<1>:d    r5.5<0;1,0>:d     r84.0<1;1,0>:d   {Compacted}
        sync.nop                             null                             {Compacted,$10.dst}
        add (8|M0)               acc0.0<1>:f   r67.0<1;1,0>:f    r76.0<1;1,0>:f   {Compacted,$0.dst}
        sync.nop                             null                             {Compacted,$11.dst}
        add (8|M0)               acc1.0<1>:f   r69.0<1;1,0>:f    r77.0<1;1,0>:f   {Compacted,$2.dst}
        sync.nop                             null                             {Compacted,$12.dst}
        add (8|M0)               acc2.0<1>:f   r71.0<1;1,0>:f    r79.0<1;1,0>:f   {Compacted,$5.dst}
        sync.nop                             null                             {Compacted,$13.dst}
        add (8|M0)               acc3.0<1>:f   r73.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted,$9.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc3.0<1;1,0>:f
        add (8|M0)               r76.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        shr (8|M0)               r82.0<1>:ud   r76.0<1;1,0>:ud   16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r82.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              acc0.0<1>:d   acc0.0<1;0>:d     r76.0<1;0>:d      32767:w
        and (8|M0)               r83.0<1>:d    acc0.0<1;1,0>:d   -65536:d
        mov (8|M0)               acc0.0<1>:d   r86.0<2;1,0>:uw                  {$7.dst}
        shl (8|M0)               r87.0<1>:d    acc0.0<1;1,0>:d   16:w
        add (8|M0)               r88.0<1>:f    r83.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted,A@1}
        shr (8|M0)               r94.0<1>:ud   r88.0<1;1,0>:ud   16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r94.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              r89.0<1>:d    acc0.0<1;0>:d     r88.0<1;0>:d      32767:w
        shr (8|M0)               r89.0<1>:ud   r89.0<1;1,0>:ud   16:w               {I@1}
        mov (8|M0)               r91.0<1>:ud   r89.0<2;1,0>:uw                  {I@1}
        send.ugm (8|M0)          null     r90     r91:1   a0.0        0x22000B04           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L2736:
        join (8|M0)                          L2752
L2752:
(W)     mov (8|M0)               r127.0<1>:f   r3.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L2776:
(W)     mov (16|M0)              null<1>:ud    0x232A0C84:ud
(W)     mov (16|M0)              null<1>:ud    0xF9EE2588:ud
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
