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
(W)     mov (8|M0)               r73.0<1>:ud   r0.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     cmp (1|M0)    (eq)f1.1   null<1>:d     r7.0<0;1,0>:d     3:w               {A@1}
(W)     mov (1|M0)               r4.6<1>:hf    0x600:hf
(W)     cmp (1|M0)    (eq)f1.0   null<1>:d     r7.0<0;1,0>:d     1:w
(W)     mov (1|M0)               r76.1<1>:d    r2.0<0;1,0>:uw                   {$0.dst}
(W&f1.1) sel (1|M0)              r5.0<1>:d     r4.6<0;1,0>:w     512:w               {F@1}
(W)     shl (1|M0)               r76.2<1>:d    r76.1<0;1,0>:d    2:w               {I@2}
(W&~f1.0) sel (1|M0)             r76.0<1>:d    r5.0<0;1,0>:d     1024:w               {I@2}
(W)     shl (1|M0)               r3.0<1>:d     r73.1<0;1,0>:d    3:w               {Compacted,$1.dst}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r76.2<0;1,0>:ud   r76.0<0;1,0>:ud  {I@2}
        mov (8|M0)               r74.0<1>:d    r1.0<1;1,0>:uw
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r7.0<0;1,0>:d     0:w
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r7.0<0;1,0>:d     2:w
        add3 (8|M0)              r75.0<1>:d    r3.0<0;0>:d       r74.0<1;0>:d      r4.0<0>:d        {I@3}
(f1.1)  goto (8|M0)                          L728                  L728
L520:
        mov (8|M0)               r77.0<1>:ud   0x0:ud
        mov (8|M0)               r78.0<1>:ud   0x0:ud
        mov (8|M0)               r79.0<1>:ud   0x0:ud
        mov (8|M0)               r80.0<1>:ud   0x0:ud
        mov (8|M0)               r81.0<1>:ud   0x0:ud
        mov (8|M0)               r82.0<1>:ud   0x0:ud
        mov (8|M0)               r84.0<1>:ud   0x0:ud
        mov (8|M0)               r88.0<1>:ud   0x0:ud
        mov (8|M0)               r83.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r85.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r86.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r87.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r89.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r90.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r91.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r92.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L728                  L1800
L728:
        join (8|M0)                          L1800
L744:
(W)     mov (1|M0)               r3.0<1>:w     6144:w
(W)     shl (1|M0)               r5.0<1>:w     r2.0<0;1,0>:w     8:w
(W&f0.0) sel (1|M0)              r4.3<1>:d     r3.0<0;1,0>:w     1024:w               {I@2}
(W)     and (1|M0)               r6.0<1>:w     r5.0<0;1,0>:w     768:w               {I@2}
        and (8|M0)               r93.0<1>:d    r75.0<1;1,0>:d    268435392:d
        and (8|M0)               r94.0<1>:d    r75.0<1;1,0>:d    63:w               {Compacted}
        mov (8|M0)               r88.0<1>:ud   0x0:ud
        mov (8|M0)               r84.0<1>:ud   0x0:ud
        mov (8|M0)               r82.0<1>:ud   0x0:ud
        mov (8|M0)               r81.0<1>:ud   0x0:ud
        mov (8|M0)               r80.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r79.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r78.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r77.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r92.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r91.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r90.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r89.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r87.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r86.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r85.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r83.0<1>:f    0.0:f                               {Compacted}
(W&~f0.1) sel (1|M0)             r76.3<1>:d    r4.3<0;1,0>:d     4096:w               {I@7}
(W)     mov (1|M0)               r95.0<1>:d    r6.0<0;1,0>:uw                   {I@7}
// Initial tile and descriptor setup. Each trip advances 32 BF16 pairs,
// or two packed input tiles of 16 words per output channel.
(W)     shr (1|M0)               r3.0<1>:ud    r76.2<0;1,0>:ud   4:w
(W)     shl (1|M0)               r11.0<1>:d    r76.2<0;1,0>:d    2:w
(W)     mul (1|M0)               r5.0<1>:d     r3.0<0;1,0>:uw    r76.6<0;1,0>:uw  {I@2}
(W)     shl (1|M0)               r10.0<1>:d    r76.3<0;1,0>:d    7:w
        add (8|M0)               r9.0<1>:d     r5.0<0;1,0>:d     r93.0<1;1,0>:d   {I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r7.7<0;1,0>:d
        shl (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     4:w               {I@2}
(W)     mov (2|M0)               a0.2<1>:ud    r8.0<1;1,0>:d
        bfn.0xFE (8|M0)          r9.0<1>:ud    r9.0<1;0>:ud      r94.0<1;0>:ud     r95.0<0>:ud      {I@2}
        shl (8|M0)               r12.0<1>:d    r9.0<1;1,0>:d     2:w               {I@1}
L1024:
(W)     send.ugm (1|M0)          r13      r11     null:0  a0.0        0x2210B500           {ExBSO,A@1,$3}
(W)     send.ugm (1|M0)          r14      r11     null:0  a0.2        0x2210B500           {ExBSO,$4}
(W)     add (1|M0)               r76.2<1>:d    r76.2<0;1,0>:d    32:w
        or (8|M0)                r15.0<1>:d    r12.0<1;1,0>:d    256:w               {I@2}
        or (8|M0)                r16.0<1>:d    r12.0<1;1,0>:d    512:w
        or (8|M0)                r17.0<1>:d    r12.0<1;1,0>:d    768:w
        send.ugm (8|M0)          r18      r12     null:0  a0.3        0x22100500           {ExBSO,$5}
        send.ugm (8|M0)          r19      r15     null:0  a0.3        0x22100500           {ExBSO,A@3,$6}
        send.ugm (8|M0)          r20      r16     null:0  a0.3        0x22100500           {ExBSO,A@2,$7}
        send.ugm (8|M0)          r21      r17     null:0  a0.3        0x22100500           {ExBSO,A@1,$8}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r76.2<0;1,0>:ud   r76.0<0;1,0>:ud
(W)     mov (4|M0)               r22.0<1>:f    r13.0<1;1,0>:f                   {$3.dst}
(W)     shl (1|M0)               r28.0<1>:d    r22.0<0;1,0>:d    16:w               {Compacted,F@1}
(W)     and (1|M0)               r29.0<1>:d    r22.0<0;1,0>:d    -65536:d
(W)     shl (1|M0)               r36.0<1>:d    r22.1<0;1,0>:d    16:w               {Compacted}
(W)     and (1|M0)               r37.0<1>:d    r22.1<0;1,0>:d    -65536:d
(W)     mov (4|M0)               r23.0<1>:f    r14.0<1;1,0>:f                   {$4.dst}
(W)     shl (1|M0)               r44.0<1>:d    r22.2<0;1,0>:d    16:w               {Compacted}
(W)     and (1|M0)               r45.0<1>:d    r22.2<0;1,0>:d    -65536:d
(W)     shl (1|M0)               r52.0<1>:d    r22.3<0;1,0>:d    16:w               {Compacted}
(W)     and (1|M0)               r53.0<1>:d    r22.3<0;1,0>:d    -65536:d
(W)     shl (1|M0)               r32.0<1>:d    r23.0<0;1,0>:d    16:w               {Compacted,F@1}
(W)     and (1|M0)               r33.0<1>:d    r23.0<0;1,0>:d    -65536:d
(W)     shl (1|M0)               r40.0<1>:d    r23.1<0;1,0>:d    16:w               {Compacted}
(W)     and (1|M0)               r41.0<1>:d    r23.1<0;1,0>:d    -65536:d
(W)     shl (1|M0)               r48.0<1>:d    r23.2<0;1,0>:d    16:w               {Compacted}
(W)     and (1|M0)               r49.0<1>:d    r23.2<0;1,0>:d    -65536:d
(W)     shl (1|M0)               r56.0<1>:d    r23.3<0;1,0>:d    16:w               {Compacted}
(W)     and (1|M0)               r57.0<1>:d    r23.3<0;1,0>:d    -65536:d
        shl (8|M0)               r26.0<1>:d    r18.0<1;1,0>:d    16:w               {Compacted,$5.dst}
        and (8|M0)               r27.0<1>:d    r18.0<1;1,0>:d    -65536:d
        shl (8|M0)               r34.0<1>:d    r19.0<1;1,0>:d    16:w               {Compacted,$6.dst}
        and (8|M0)               r35.0<1>:d    r19.0<1;1,0>:d    -65536:d
        shl (8|M0)               r42.0<1>:d    r20.0<1;1,0>:d    16:w               {Compacted,$7.dst}
        and (8|M0)               r43.0<1>:d    r20.0<1;1,0>:d    -65536:d
        shl (8|M0)               r50.0<1>:d    r21.0<1;1,0>:d    16:w               {Compacted,$8.dst}
        and (8|M0)               r51.0<1>:d    r21.0<1;1,0>:d    -65536:d
        mad (8|M0)               r83.0<1>:f    r83.0<1;0>:f      r26.0<1;0>:f      r28.0<0>:f       {Compacted,I@7}
        mad (8|M0)               r77.0<1>:f    r77.0<1;0>:f      r26.0<1;0>:f      r32.0<0>:f       {Compacted}
        mad (8|M0)               r85.0<1>:f    r85.0<1;0>:f      r27.0<1;0>:f      r29.0<0>:f       {Compacted,I@7}
        mad (8|M0)               r78.0<1>:f    r78.0<1;0>:f      r27.0<1;0>:f      r33.0<0>:f       {Compacted}
        mad (8|M0)               r86.0<1>:f    r86.0<1;0>:f      r34.0<1;0>:f      r36.0<0>:f       {Compacted,I@6}
        mad (8|M0)               r79.0<1>:f    r79.0<1;0>:f      r34.0<1;0>:f      r40.0<0>:f       {Compacted}
        mad (8|M0)               r87.0<1>:f    r87.0<1;0>:f      r35.0<1;0>:f      r37.0<0>:f       {Compacted,I@5}
        mad (8|M0)               r80.0<1>:f    r80.0<1;0>:f      r35.0<1;0>:f      r41.0<0>:f       {Compacted}
        mad (8|M0)               r89.0<1>:f    r89.0<1;0>:f      r42.0<1;0>:f      r44.0<0>:f       {Compacted,I@4}
        mad (8|M0)               r81.0<1>:f    r81.0<1;0>:f      r42.0<1;0>:f      r48.0<0>:f       {Compacted}
        mad (8|M0)               r90.0<1>:f    r90.0<1;0>:f      r43.0<1;0>:f      r45.0<0>:f       {Compacted,I@3}
        mad (8|M0)               r82.0<1>:f    r82.0<1;0>:f      r43.0<1;0>:f      r49.0<0>:f       {Compacted}
        mad (8|M0)               r91.0<1>:f    r91.0<1;0>:f      r50.0<1;0>:f      r52.0<0>:f       {Compacted,I@2}
        mad (8|M0)               r84.0<1>:f    r84.0<1;0>:f      r50.0<1;0>:f      r56.0<0>:f       {Compacted}
        mad (8|M0)               r92.0<1>:f    r92.0<1;0>:f      r51.0<1;0>:f      r53.0<0>:f       {Compacted,I@1}
        mad (8|M0)               r88.0<1>:f    r88.0<1;0>:f      r51.0<1;0>:f      r57.0<0>:f       {Compacted}
(W)     add (1|M0)               r11.0<1>:d    r11.0<0;1,0>:d    128:w
        add (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    r10.0<0;1,0>:d
(f1.1)  goto.b (8|M0)                        L1800                  L1024
L1800:
        join (8|M0)                          L1816
L1816:
(W)     shl (1|M0)               r4.3<1>:d     r76.1<0;1,0>:d    8:w
        shl (8|M0)               r98.0<1>:d    r74.0<1;1,0>:d    2:w               {Compacted}
(W)     add (1|M0)               r5.0<1>:d     r4.3<0;1,0>:d     2048:w               {I@2}
        add (8|M0)               r9.0<1>:d     r4.3<0;1,0>:d     r98.0<1;1,0>:d   {Compacted,I@2}
        add3 (8|M0)              r10.0<1>:d    r4.3<0;0>:d       r98.0<1;0>:d      2048:w
        add3 (8|M0)              r11.0<1>:d    r4.3<0;0>:d       r98.0<1;0>:d      32:w
        add3 (8|M0)              r13.0<1>:d    r4.3<0;0>:d       r98.0<1;0>:d      64:w
        add3 (8|M0)              r15.0<1>:d    r4.3<0;0>:d       r98.0<1;0>:d      96:w
        add3 (8|M0)              r17.0<1>:d    r4.3<0;0>:d       r98.0<1;0>:d      128:w
        add3 (8|M0)              r19.0<1>:d    r4.3<0;0>:d       r98.0<1;0>:d      160:w
        add3 (8|M0)              r21.0<1>:d    r4.3<0;0>:d       r98.0<1;0>:d      192:w
        add3 (8|M0)              r23.0<1>:d    r4.3<0;0>:d       r98.0<1;0>:d      224:w
        add3 (8|M0)              r12.0<1>:d    r5.0<0;0>:d       r98.0<1;0>:d      32:w               {I@7}
        add3 (8|M0)              r14.0<1>:d    r5.0<0;0>:d       r98.0<1;0>:d      64:w
        add3 (8|M0)              r16.0<1>:d    r5.0<0;0>:d       r98.0<1;0>:d      96:w
        add3 (8|M0)              r18.0<1>:d    r5.0<0;0>:d       r98.0<1;0>:d      128:w
        add3 (8|M0)              r20.0<1>:d    r5.0<0;0>:d       r98.0<1;0>:d      160:w
        add3 (8|M0)              r22.0<1>:d    r5.0<0;0>:d       r98.0<1;0>:d      192:w
        add3 (8|M0)              r24.0<1>:d    r5.0<0;0>:d       r98.0<1;0>:d      224:w
        send.slm (8|M0)          null     r9      r83:1   0x0            0x02000504           {$9} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r10     r77:1   0x0            0x02000504           {$10} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r11     r85:1   0x0            0x02000504           {$11} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r12     r78:1   0x0            0x02000504           {A@7,$12} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r13     r86:1   0x0            0x02000504           {$13} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r14     r79:1   0x0            0x02000504           {A@6,$14} // wr:1+1, rd:0; store.slm.d32.a32
        sync.nop                             null                             {Compacted,F@7}
        send.slm (8|M0)          null     r15     r87:1   0x0            0x02000504           {$15} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r16     r80:1   0x0            0x02000504           {A@5,$0} // wr:1+1, rd:0; store.slm.d32.a32
        sync.nop                             null                             {Compacted,F@7}
        send.slm (8|M0)          null     r17     r89:1   0x0            0x02000504           {$1} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r18     r81:1   0x0            0x02000504           {A@4,$2} // wr:1+1, rd:0; store.slm.d32.a32
        sync.nop                             null                             {Compacted,F@6}
        send.slm (8|M0)          null     r19     r90:1   0x0            0x02000504           {$3} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r20     r82:1   0x0            0x02000504           {A@3,$4} // wr:1+1, rd:0; store.slm.d32.a32
        sync.nop                             null                             {Compacted,F@4}
        send.slm (8|M0)          null     r21     r91:1   0x0            0x02000504           {$5} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r22     r84:1   0x0            0x02000504           {A@2,$6} // wr:1+1, rd:0; store.slm.d32.a32
        sync.nop                             null                             {Compacted,F@2}
        send.slm (8|M0)          null     r23     r92:1   0x0            0x02000504           {$7} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r24     r88:1   0x0            0x02000504           {A@1,$8} // wr:1+1, rd:0; store.slm.d32.a32
(W)     send.slm (1|M0)          r25      r73     null:0  0x0            0x0210001F           {$9} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r26.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r26.10<1>:ub  r73.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r25.0<1;1,0>:ud                  {$9.dst}
(W)     send.gtwy (1|M0)         null     r26     null:0  0x0            0x02000004           {A@2,$10} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     shl (1|M0)               r28.0<1>:d    r76.1<0;1,0>:d    5:w               {Compacted}
(W)     add (1|M0)               r29.0<1>:d    r28.0<0;1,0>:d    2048:w               {I@1}
        add (8|M0)               r30.0<1>:d    r28.0<0;1,0>:d    r98.0<1;1,0>:d   {Compacted}
        add3 (8|M0)              r31.0<1>:d    r28.0<0;0>:d      r98.0<1;0>:d      2048:w
        add3 (8|M0)              r32.0<1>:d    r28.0<0;0>:d      r98.0<1;0>:d      256:w
        add3 (8|M0)              r34.0<1>:d    r28.0<0;0>:d      r98.0<1;0>:d      512:w
        add3 (8|M0)              r36.0<1>:d    r28.0<0;0>:d      r98.0<1;0>:d      768:w
        add3 (8|M0)              r38.0<1>:d    r28.0<0;0>:d      r98.0<1;0>:d      1024:w
        add3 (8|M0)              r40.0<1>:d    r28.0<0;0>:d      r98.0<1;0>:d      1280:w
        add3 (8|M0)              r42.0<1>:d    r28.0<0;0>:d      r98.0<1;0>:d      1536:w
        add3 (8|M0)              r44.0<1>:d    r28.0<0;0>:d      r98.0<1;0>:d      1792:w
        add3 (8|M0)              r33.0<1>:d    r29.0<0;0>:d      r98.0<1;0>:d      256:w               {I@7}
        add3 (8|M0)              r35.0<1>:d    r29.0<0;0>:d      r98.0<1;0>:d      512:w
        add3 (8|M0)              r37.0<1>:d    r29.0<0;0>:d      r98.0<1;0>:d      768:w
        add3 (8|M0)              r39.0<1>:d    r29.0<0;0>:d      r98.0<1;0>:d      1024:w
        add3 (8|M0)              r41.0<1>:d    r29.0<0;0>:d      r98.0<1;0>:d      1280:w
        add3 (8|M0)              r43.0<1>:d    r29.0<0;0>:d      r98.0<1;0>:d      1536:w
        add3 (8|M0)              r45.0<1>:d    r29.0<0;0>:d      r98.0<1;0>:d      1792:w
        send.slm (8|M0)          r46      r30     null:0  0x0            0x02100500           {$11} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r47      r31     null:0  0x0            0x02100500           {$12} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r48      r32     null:0  0x0            0x02100500           {$13} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r50      r34     null:0  0x0            0x02100500           {$14} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r52      r36     null:0  0x0            0x02100500           {$15} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r54      r38     null:0  0x0            0x02100500           {A@7,$0} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r56      r40     null:0  0x0            0x02100500           {A@7,$1} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r58      r42     null:0  0x0            0x02100500           {A@7,$2} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r60      r44     null:0  0x0            0x02100500           {A@7,$3} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r49      r33     null:0  0x0            0x02100500           {A@7,$4} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r51      r35     null:0  0x0            0x02100500           {A@6,$5} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r53      r37     null:0  0x0            0x02100500           {A@5,$6} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r55      r39     null:0  0x0            0x02100500           {A@4,$7} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r57      r41     null:0  0x0            0x02100500           {A@3,$8} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r59      r43     null:0  0x0            0x02100500           {A@2,$9} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r61      r45     null:0  0x0            0x02100500           {A@1,$10} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$0.dst}
        add (8|M0)               r62.0<1>:f    r46.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted,$11.dst}
        sync.nop                             null                             {Compacted,$1.dst}
        add (8|M0)               r63.0<1>:f    r48.0<1;1,0>:f    r56.0<1;1,0>:f   {Compacted,$13.dst}
        sync.nop                             null                             {Compacted,$2.dst}
        add (8|M0)               r64.0<1>:f    r50.0<1;1,0>:f    r58.0<1;1,0>:f   {Compacted,$14.dst}
        sync.nop                             null                             {Compacted,$3.dst}
        add (8|M0)               r60.0<1>:f    r52.0<1;1,0>:f    r60.0<1;1,0>:f   {Compacted,$15.dst}
        sync.nop                             null                             {Compacted,$7.dst}
        add (8|M0)               r65.0<1>:f    r47.0<1;1,0>:f    r55.0<1;1,0>:f   {Compacted,$12.dst}
        sync.nop                             null                             {Compacted,$8.dst}
        add (8|M0)               acc1.0<1>:f   r49.0<1;1,0>:f    r57.0<1;1,0>:f   {Compacted,$4.dst}
        sync.nop                             null                             {Compacted,$9.dst}
        add (8|M0)               acc2.0<1>:f   r51.0<1;1,0>:f    r59.0<1;1,0>:f   {Compacted,$5.dst}
        sync.nop                             null                             {Compacted,$10.dst}
        add (8|M0)               acc3.0<1>:f   r53.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted,$6.dst}
        add (8|M0)               r62.0<1>:f    r62.0<1;1,0>:f    r64.0<1;1,0>:f   {Compacted,F@6}
        add (8|M0)               acc0.0<1>:f   r63.0<1;1,0>:f    r60.0<1;1,0>:f   {Compacted,F@6}
        add (8|M0)               acc2.0<1>:f   r65.0<1;1,0>:f    acc2.0<1;1,0>:f  {F@6}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc3.0<1;1,0>:f
        add3 (8|M0)              r69.0<1>:d    r28.0<0;0>:d      r98.0<1;0>:d      4096:w
        add3 (8|M0)              r70.0<1>:d    r28.0<0;0>:d      r98.0<1;0>:d      4352:w
        add (8|M0)               r62.0<1>:f    r62.0<1;1,0>:f    acc0.0<1;1,0>:f  {F@4}
        add (8|M0)               r65.0<1>:f    acc2.0<1;1,0>:f   acc1.0<1;1,0>:f
        send.slm (8|M0)          null     r69     r62:1   0x0            0x02000504           {A@2,$11} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r70     r65:1   0x0            0x02000504           {A@1,$12} // wr:1+1, rd:0; store.slm.d32.a32
(W)     send.slm (1|M0)          r71      r73     null:0  0x0            0x0210001F           {$13} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r72.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r72.10<1>:ub  r73.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r71.0<1;1,0>:ud                  {$13.dst}
(W)     send.gtwy (1|M0)         null     r72     null:0  0x0            0x02000004           {A@2,$14} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     cmp (8|M0)    (eq)f1.0   null<1>:w     r2.0<1;1,0>:w     0:w
(~f1.0) goto (8|M0)                          L5840                  L5840
L3408:
        add (8|M0)               r3.0<1>:d     r98.0<1;1,0>:d    4096:w
        add (8|M0)               r5.0<1>:d     r98.0<1;1,0>:d    4128:w
        add (8|M0)               r9.0<1>:d     r98.0<1;1,0>:d    4160:w               {$9.src}
        add (8|M0)               r10.0<1>:d    r98.0<1;1,0>:d    4192:w               {$10.src}
        add (8|M0)               r11.0<1>:d    r98.0<1;1,0>:d    4224:w               {$11.src}
        add (8|M0)               r12.0<1>:d    r98.0<1;1,0>:d    4256:w               {$12.src}
        add (8|M0)               r13.0<1>:d    r98.0<1;1,0>:d    4288:w               {$13.src}
        add (8|M0)               r14.0<1>:d    r98.0<1;1,0>:d    4320:w               {$14.src}
        send.slm (8|M0)          r15      r3      null:0  0x0            0x02100500           {A@7,$9} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r16      r5      null:0  0x0            0x02100500           {A@7,$13} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r17      r9      null:0  0x0            0x02100500           {A@6,$15} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r18      r10     null:0  0x0            0x02100500           {A@5,$0} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r19      r11     null:0  0x0            0x02100500           {A@4,$1} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r20      r12     null:0  0x0            0x02100500           {A@3,$2} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r21      r13     null:0  0x0            0x02100500           {A@2,$3} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r22      r14     null:0  0x0            0x02100500           {A@1,$4} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r31.0<1>:d    r98.0<1;1,0>:d    4352:w
        add (8|M0)               r32.0<1>:d    r98.0<1;1,0>:d    4384:w
        add (8|M0)               r33.0<1>:d    r98.0<1;1,0>:d    4416:w
        sync.nop                             null                             {Compacted,$1.dst}
        add (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    r19.0<1;1,0>:f   {Compacted,$9.dst}
        sync.nop                             null                             {Compacted,$2.dst}
        add (8|M0)               acc1.0<1>:f   r16.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted,$13.dst}
        sync.nop                             null                             {Compacted,$3.dst}
        add (8|M0)               acc2.0<1>:f   r17.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,$15.dst}
        sync.nop                             null                             {Compacted,$4.dst}
        add (8|M0)               acc3.0<1>:f   r18.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,$0.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc3.0<1;1,0>:f
        add (8|M0)               r34.0<1>:d    r98.0<1;1,0>:d    4448:w
        add (8|M0)               r24.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f  {$8.src}
        add (8|M0)               r35.0<1>:d    r98.0<1;1,0>:d    4480:w
        add (8|M0)               r36.0<1>:d    r98.0<1;1,0>:d    4512:w
        add (8|M0)               r37.0<1>:d    r98.0<1;1,0>:d    4544:w
        add (8|M0)               r38.0<1>:d    r98.0<1;1,0>:d    4576:w
        shr (8|M0)               r30.0<1>:ud   r24.0<1;1,0>:ud   16:w               {F@1}
        sync.nop                             null                             {Compacted,I@7}
        send.slm (8|M0)          r96      r31     null:0  0x0            0x02100500           {$9} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,I@7}
        send.slm (8|M0)          r97      r32     null:0  0x0            0x02100500           {$13} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,I@7}
        send.slm (8|M0)          r99      r33     null:0  0x0            0x02100500           {$8} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r100     r34     null:0  0x0            0x02100500           {A@6,$5} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r101     r35     null:0  0x0            0x02100500           {A@5,$6} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r102     r36     null:0  0x0            0x02100500           {A@4,$7} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r103     r37     null:0  0x0            0x02100500           {A@3,$10} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r104     r38     null:0  0x0            0x02100500           {A@2,$11} // wr:1+0, rd:1; load.slm.d32.a32
        and (8|M0)               acc0.0<1>:d   r30.0<1;1,0>:d    1:w               {Compacted,I@1}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:d     r7.0<0;1,0>:d     2:w
        add3 (8|M0)              r105.0<1>:d   acc0.0<1;0>:d     r24.0<1;0>:d      32767:w
(W)     shl (1|M0)               r40.0<1>:d    r6.6<0;1,0>:d     10:w               {Compacted}
        shr (8|M0)               r39.0<1>:ud   r105.0<1;1,0>:ud  16:w               {I@2}
        add (8|M0)               r107.0<1>:d   r40.0<0;1,0>:d    r75.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r106.0<1>:w   r39.0<2;1,0>:w                   {I@2}
(f1.0)  goto (8|M0)                          L4512                  L4512
L4176:
(~f0.0) goto (8|M0)                          L4512                  L4544
L4192:
        sync.nop                             null                             {Compacted,$6.dst}
        add (8|M0)               acc0.0<1>:f   r96.0<1;1,0>:f    r101.0<1;1,0>:f  {Compacted,$9.dst}
        sync.nop                             null                             {Compacted,$7.dst}
        add (8|M0)               acc1.0<1>:f   r97.0<1;1,0>:f    r102.0<1;1,0>:f  {Compacted,$13.dst}
        sync.nop                             null                             {Compacted,$10.dst}
        add (8|M0)               acc2.0<1>:f   r99.0<1;1,0>:f    r103.0<1;1,0>:f  {Compacted,$8.dst}
        sync.nop                             null                             {Compacted,$11.dst}
        add (8|M0)               acc3.0<1>:f   r100.0<1;1,0>:f   r104.0<1;1,0>:f  {Compacted,$5.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc3.0<1;1,0>:f
        shl (8|M0)               r3.0<1>:d     r75.0<1;1,0>:d    1:w               {Compacted}
        add (8|M0)               r12.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
(W)     mov (1|M0)               a0.0<1>:ud    r8.2<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$2.src}
        shr (8|M0)               r18.0<1>:ud   r12.0<1;1,0>:ud   16:w               {F@1}
        mov (8|M0)               r9.0<1>:ud    r106.0<1;1,0>:uw                 {I@6}
        and (8|M0)               acc0.0<1>:d   r18.0<1;1,0>:d    1:w               {Compacted,I@2}
        add (8|M0)               r5.0<1>:d     r7.1<0;1,0>:d     r3.0<1;1,0>:d    {Compacted}
        add3 (8|M0)              r19.0<1>:d    acc0.0<1;0>:d     r12.0<1;0>:d      32767:w               {$3.src}
        send.ugm (8|M0)          null     r5      r9:1    a0.0        0x22000B04           {ExBSO,A@2,$12} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
        shr (8|M0)               r19.0<1>:ud   r19.0<1;1,0>:ud   16:w               {I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r8.5<0;1,0>:d                    {A@1}
        add (8|M0)               r20.0<1>:d    r7.4<0;1,0>:d     r3.0<1;1,0>:d    {Compacted,$4.src}
        sync.nop                             null                             {Compacted,$5.src}
        mov (8|M0)               r21.0<1>:ud   r19.0<2;1,0>:uw                  {I@3}
        send.ugm (8|M0)          null     r20     r21:1   a0.0        0x22000B04           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
        goto (8|M0)                          L4512                  L5840
L4512:
        join (8|M0)                          L4544
L4528:
(f0.1)  goto (8|M0)                          L4544                  L5184
L4544:
        join (8|M0)                          L5184
L4560:
        shl (8|M0)               r3.0<1>:d     r107.0<1;1,0>:d   1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r8.3<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$12.src}
        add (8|M0)               r5.0<1>:d     r7.2<0;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@2}
        and (8|M0)               r11.0<1>:d    r105.0<1;1,0>:d   -65536:d
        sync.nop                             null                             {Compacted,$14.src}
(W)     shl (1|M0)               r21.0<1>:d    r6.7<0;1,0>:d     10:w               {Compacted,$5.src}
        send.ugm (8|M0)          r9       r5      null:0  a0.0        0x22100B00           {ExBSO,A@3,$15} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        add (8|M0)               acc0.0<1>:d   r21.0<0;1,0>:d    r75.0<1;1,0>:d   {I@1}
        sync.nop                             null                             {Compacted,$6.dst}
        add (8|M0)               acc2.0<1>:f   r96.0<1;1,0>:f    r101.0<1;1,0>:f  {Compacted,$9.dst}
        shl (8|M0)               r22.0<1>:d    acc0.0<1;1,0>:d   1:w
        sync.allwr                           ($7,$13)
        add (8|M0)               acc0.0<1>:f   r97.0<1;1,0>:f    r102.0<1;1,0>:f  {Compacted,A@1}
        add (8|M0)               r23.0<1>:d    r7.5<0;1,0>:d     r22.0<1;1,0>:d   {Compacted}
        sync.nop                             null                             {Compacted,$10.dst}
        add (8|M0)               acc1.0<1>:f   r99.0<1;1,0>:f    r103.0<1;1,0>:f  {Compacted,$8.dst}
        sync.nop                             null                             {Compacted,$11.dst}
        add (8|M0)               acc3.0<1>:f   r100.0<1;1,0>:f   r104.0<1;1,0>:f  {Compacted,$5.dst}
        add (8|M0)               acc1.0<1>:f   acc2.0<1;1,0>:f   acc1.0<1;1,0>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc3.0<1;1,0>:f
        add (8|M0)               r25.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f
        shr (8|M0)               r30.0<1>:ud   r25.0<1;1,0>:ud   16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r30.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              acc0.0<1>:d   acc0.0<1;0>:d     r25.0<1;0>:d      32767:w
        and (8|M0)               r31.0<1>:d    acc0.0<1;1,0>:d   -65536:d
        mov (8|M0)               acc0.0<1>:d   r9.0<2;1,0>:uw                   {$15.dst}
        shl (8|M0)               r10.0<1>:d    acc0.0<1;1,0>:d   16:w
        add (8|M0)               r12.0<1>:f    r10.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted,I@1}
        sync.nop                             null                             {Compacted,$2.src}
        shr (8|M0)               r18.0<1>:ud   r12.0<1;1,0>:ud   16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r18.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              r19.0<1>:d    acc0.0<1;0>:d     r12.0<1;0>:d      32767:w               {$3.src}
        shr (8|M0)               r19.0<1>:ud   r19.0<1;1,0>:ud   16:w               {I@1}
        sync.nop                             null                             {Compacted,$4.src}
        mov (8|M0)               r20.0<1>:ud   r19.0<2;1,0>:uw                  {I@1}
        send.ugm (8|M0)          null     r5      r20:1   a0.0        0x22000B04           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r8.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r24      r23     null:0  a0.0        0x22100B00           {ExBSO,$1} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               acc0.0<1>:d   r24.0<2;1,0>:uw                  {$1.dst}
        shl (8|M0)               r32.0<1>:d    acc0.0<1;1,0>:d   16:w
        add (8|M0)               r33.0<1>:f    r32.0<1;1,0>:f    r31.0<1;1,0>:f   {Compacted,I@1}
        shr (8|M0)               r38.0<1>:ud   r33.0<1;1,0>:ud   16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r38.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              r39.0<1>:d    acc0.0<1;0>:d     r33.0<1;0>:d      32767:w
        shr (8|M0)               r39.0<1>:ud   r39.0<1;1,0>:ud   16:w               {I@1}
        mov (8|M0)               r40.0<1>:ud   r39.0<2;1,0>:uw                  {I@1}
        send.ugm (8|M0)          null     r23     r40:1   a0.0        0x22000B04           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
        goto (8|M0)                          L5184                  L5840
L5184:
        join (8|M0)                          L5840
L5200:
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r75.0<1;1,0>:ud   0xBFF:uw
(f0.0)  goto (8|M0)                          L5320                  L5320
L5232:
        shl (8|M0)               r3.0<1>:d     r75.0<1;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r8.2<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$0.src}
        mov (8|M0)               r5.0<1>:ud    r106.0<1;1,0>:uw                 {$12.src}
        add (8|M0)               r3.0<1>:d     r7.1<0;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@3}
        send.ugm (8|M0)          null     r3      r5:1    a0.0        0x22000B04           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
        goto (8|M0)                          L5320                  L5408
L5320:
        join (8|M0)                          L5408
L5336:
        shl (8|M0)               r12.0<1>:d    r107.0<1;1,0>:d   1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r8.4<0;1,0>:d                    {A@1}
        mov (8|M0)               r14.0<1>:ud   r106.0<1;1,0>:uw
        add3 (8|M0)              r13.0<1>:d    r7.3<0;0>:d       r12.0<1;0>:d      -6144:w               {I@3}
        send.ugm (8|M0)          null     r13     r14:1   a0.0        0x22000B04           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L5408:
        join (8|M0)                          L5840
L5424:
        sync.nop                             null                             {Compacted,$6.dst}
        add (8|M0)               acc0.0<1>:f   r96.0<1;1,0>:f    r101.0<1;1,0>:f  {Compacted,$9.dst}
        sync.nop                             null                             {Compacted,$7.dst}
        add (8|M0)               acc1.0<1>:f   r97.0<1;1,0>:f    r102.0<1;1,0>:f  {Compacted,$13.dst}
        sync.nop                             null                             {Compacted,$10.dst}
        add (8|M0)               acc2.0<1>:f   r99.0<1;1,0>:f    r103.0<1;1,0>:f  {Compacted,$8.dst}
        sync.nop                             null                             {Compacted,$11.dst}
        add (8|M0)               acc3.0<1>:f   r100.0<1;1,0>:f   r104.0<1;1,0>:f  {Compacted,$5.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc3.0<1;1,0>:f
        sync.allrd                           ($0,$3)
        add (8|M0)               r5.0<1>:f     acc0.0<1;1,0>:f   acc1.0<1;1,0>:f  {$12.src}
        sync.nop                             null                             {Compacted,$4.src}
        shr (8|M0)               r14.0<1>:ud   r5.0<1;1,0>:ud    16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r14.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              r15.0<1>:d    acc0.0<1;0>:d     r5.0<1;0>:d       32767:w               {$15.src}
        shr (8|M0)               r15.0<1>:ud   r15.0<1;1,0>:ud   16:w               {I@1}
        mov (8|M0)               r108.0<1>:w   r15.0<2;1,0>:w                   {I@1}
(f0.0)  goto (8|M0)                          L5728                  L5728
L5648:
        shl (8|M0)               r3.0<1>:d     r75.0<1;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r8.5<0;1,0>:d                    {A@1}
        mov (8|M0)               r5.0<1>:ud    r108.0<1;1,0>:uw                 {I@4}
        add (8|M0)               r3.0<1>:d     r7.4<0;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@3}
        send.ugm (8|M0)          null     r3      r5:1    a0.0        0x22000B04           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
        goto (8|M0)                          L5728                  L5840
L5728:
        join (8|M0)                          L5840
L5744:
(W)     shl (1|M0)               r3.0<1>:d     r6.7<0;1,0>:d     11:w               {Compacted,$9.src}
        shl (8|M0)               r12.0<1>:d    r75.0<1;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r8.7<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r12.0<1;1,0>:d   {I@2}
        mov (8|M0)               r14.0<1>:ud   r108.0<1;1,0>:uw
        add3 (8|M0)              r13.0<1>:d    r7.6<0;0>:d       acc0.0<1;0>:d     -6144:w
        send.ugm (8|M0)          null     r13     r14:1   a0.0        0x22000B04           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L5840:
        join (8|M0)                          L5856
L5856:
(W)     mov (8|M0)               r127.0<1>:f   r73.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L5880:
(W)     mov (16|M0)              null<1>:ud    0x96AA5A74:ud
(W)     mov (16|M0)              null<1>:ud    0x8715E8F8:ud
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
