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
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     7:w               {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add3 (8|M0)              r6.0<1>:d     r3.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@2}
(W)     mov (1|M0)               r4.3<1>:f     0xBF317200:f
        shl (8|M0)               r7.0<1>:d     r6.0<1;1,0>:d     2:w               {Compacted,I@1}
(W)     mov (1|M0)               r4.4<1>:f     0xB5BFBE8E:f
(W)     mul (8|M0)               acc0.0<1>:ud  r7.0<1;1,0>:ud    0xAAAB:uw              {I@1}
        mach (8|M0)              r8.0<1>:ud    r7.0<1;1,0>:ud    0xAAAAAAAB:ud              {AccWrEn}
(W)     mov (1|M0)               r3.12<1>:hf   0x1:hf
        shr (8|M0)               r12.0<1>:ud   r8.0<1;1,0>:ud    11:w               {I@1}
(W)     mov (1|M0)               r3.5<1>:f     0x4F800000:f                               {Compacted}
        mad (8|M0)               r7.0<1>:d     r7.0<1;0>:d       r12.0<1;0>:d      -3072:w               {I@1}
(W)     mov (1|M0)               a0.2<1>:ud    r5.3<0;1,0>:d                    {A@1}
        mad (8|M0)               r7.0<1>:d     r7.0<1;0>:d       r12.0<1;0>:d      6144:w               {I@2}
        shl (8|M0)               r32.0<1>:d    r6.0<1;1,0>:d     3:w               {Compacted}
        shl (8|M0)               r9.0<1>:d     r7.0<1;1,0>:d     1:w               {Compacted,I@2}
        add (8|M0)               r31.0<1>:d    r5.1<0;1,0>:d     r32.0<1;1,0>:d   {Compacted,I@2}
        add (8|M0)               r10.0<1>:d    r5.0<0;1,0>:d     r9.0<1;1,0>:d    {Compacted,I@2}
        add3 (8|M0)              r25.0<1>:d    r5.0<0;0>:d       r9.0<1;0>:d       6144:w
        send.ugm (8|M0)          r11      r10     null:0  a0.0        0x22100B00           {ExBSO,A@2,$3} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        send.ugm (8|M0)          r26      r25     null:0  a0.0        0x22100B00           {ExBSO,A@1,$4} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        or (8|M0)                acc2.0<1>:d   r9.0<1;1,0>:d     2:w               {Compacted}
        add3 (8|M0)              r49.0<1>:d    r5.0<0;0>:d       r9.0<1;0>:d       6146:w
        add (8|M0)               r35.0<1>:d    r5.0<0;1,0>:d     acc2.0<1;1,0>:d
        add3 (8|M0)              r55.0<1>:d    r5.1<0;0>:d       r32.0<1;0>:d      2:w
        or (8|M0)                acc2.0<1>:d   r9.0<1;1,0>:d     4:w               {Compacted}
        add3 (8|M0)              r73.0<1>:d    r5.0<0;0>:d       r9.0<1;0>:d       6148:w
        add (8|M0)               r57.0<1>:d    r5.0<0;1,0>:d     acc2.0<1;1,0>:d
        add3 (8|M0)              r78.0<1>:d    r5.1<0;0>:d       r32.0<1;0>:d      4:w
        or (8|M0)                acc2.0<1>:d   r9.0<1;1,0>:d     6:w               {Compacted}
        add3 (8|M0)              r95.0<1>:d    r5.0<0;0>:d       r9.0<1;0>:d       6150:w
        add (8|M0)               r80.0<1>:d    r5.0<0;1,0>:d     acc2.0<1;1,0>:d
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
        add3 (8|M0)              r101.0<1>:d   r5.1<0;0>:d       r32.0<1;0>:d      6:w
        mov (8|M0)               acc2.0<1>:d   r11.0<2;1,0>:uw                  {$3.dst}
        mov (8|M0)               r27.0<1>:d    r26.0<2;1,0>:uw                  {$4.dst}
        shl (8|M0)               r13.0<1>:d    acc2.0<1;1,0>:d   16:w
        shl (8|M0)               r27.0<1>:d    r27.0<1;1,0>:d    16:w               {Compacted,I@2}
        mul (8|M0)               acc2.0<1>:f   r13.0<1;1,0>:f    -1.442695e+00:f               {I@2}
        cmp (8|M0)    (gt)f1.1   null<1>:f     r13.0<1;1,0>:f    105.0:f
        rndz (8|M0)              r18.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        cmp (8|M0)    (lt)f1.0   null<1>:f     r13.0<1;1,0>:f    -105.0:f
        mad (8|M0)               acc2.0<1>:f   -r13.0<1;0>:f     r18.0<1;0>:f      r4.3<0>:f        {Compacted,F@2}
        math.exp (8|M0)          r16.0<1>:f    r18.0<1;1,0>:f                   {$5}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r18.0<1;0>:f      r4.4<0>:f        {Compacted}
        mul (8|M0)               r15.0<1>:f    acc2.0<1;1,0>:f   1.442695e+00:f
        math.exp (8|M0)          r17.0<1>:f    r15.0<1;1,0>:f                   {@1,$6}
        sync.nop                             null                             {Compacted,$6.dst}
        mul (8|M0)               acc2.0<1>:f   r16.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,$5.dst}
        add (8|M0)               r16.0<1>:f    acc2.0<1;1,0>:f   1.0:f               {Compacted}
(f1.1)  mov (8|M0)               r16.0<1>:f    1.0:f
(~f1.0) sel (8|M0)               r19.0<1>:f    r16.0<1;1,0>:f    inf:f               {F@1}
        and (8|M0)    (eq)f1.0   r21.0<1>:d    r19.0<1;1,0>:d    2139095040:d               {F@1}
        and (8|M0)    (eq)f0.0   null<1>:d     r19.0<1;1,0>:d    8388607:d
        cmp (8|M0)    (eq)f1.1   null<1>:d     r21.0<1;1,0>:d    0:w               {I@2}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r21.0<1;1,0>:ud   0x64000000:ud
(f0.0)  sel (8|M0)               r110.0<1>:uw  r3.12<0;1,0>:uw   0x0:uw
(f1.0)  sel (8|M0)               r22.0<1>:f    r3.5<0;1,0>:f     1.0:f
(f1.1)  sel (8|M0)               r109.0<1>:uw  r3.12<0;1,0>:uw   0x0:uw
(f0.1)  mov (8|M0)               r22.0<1>:f    0x2F800000:f
        or (8|M0)     (ne)f1.1   null<1>:uw    r109.0<1;1,0>:uw  r110.0<1;1,0>:uw {I@1}
        mul (8|M0)               r24.0<1>:f    r19.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,F@1}
        math.inv (8|M0)          r24.0<1>:f    r24.0<1;1,0>:f                   {@1,$7}
(W)     not (1|M0)               f1.1<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r24.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$7.dst}
        mul (8|M0)               r24.0<1>:f    acc2.0<1;1,0>:f   r22.0<1;1,0>:f   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     r13.0<1;1,0>:f    r19.0<1;1,0>:f   {I@1}
(f1.1)  mov (8|M0)               r24.0<1>:f    1.0:f
// Xe reciprocal rounds this single finite BF16 gate across the SiLU midpoint.
        cmp (8|M0)    (eq)f1.1   null<1>:f     r13.0<1;1,0>:f    5.9375:f
(f1.1)  mov (8|M0)               r24.0<1>:f    5.90625:f
        shr (8|M0)               r30.0<1>:ud   r24.0<1;1,0>:ud   16:w               {F@1}
        and (8|M0)               acc2.0<1>:d   r30.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              acc2.0<1>:d   acc2.0<1;0>:d     r24.0<1;0>:d      32767:w
        and (8|M0)               r23.0<1>:d    acc2.0<1;1,0>:d   -65536:d
        mul (8|M0)               r28.0<1>:f    r23.0<1;1,0>:f    r27.0<1;1,0>:f   {Compacted,I@1}
        shr (8|M0)               r34.0<1>:ud   r28.0<1;1,0>:ud   16:w               {F@1}
        and (8|M0)               acc2.0<1>:d   r34.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              r29.0<1>:d    acc2.0<1;0>:d     r28.0<1;0>:d      32767:w
        shr (8|M0)               r29.0<1>:ud   r29.0<1;1,0>:ud   16:w               {I@1}
        mov (8|M0)               r33.0<1>:ud   r29.0<2;1,0>:uw                  {I@1}
        send.ugm (8|M0)          null     r31     r33:1   a0.2        0x22000B04           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.2]
        send.ugm (8|M0)          r36      r35     null:0  a0.0        0x22100B00           {ExBSO,$9} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        send.ugm (8|M0)          r50      r49     null:0  a0.0        0x22100B00           {ExBSO,$10} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               acc2.0<1>:d   r36.0<2;1,0>:uw                  {$9.dst}
        mov (8|M0)               r51.0<1>:d    r50.0<2;1,0>:uw                  {$10.dst}
        shl (8|M0)               r37.0<1>:d    acc2.0<1;1,0>:d   16:w
        shl (8|M0)               r51.0<1>:d    r51.0<1;1,0>:d    16:w               {Compacted,I@2}
        mul (8|M0)               acc2.0<1>:f   r37.0<1;1,0>:f    -1.442695e+00:f               {I@2}
        cmp (8|M0)    (gt)f0.1   null<1>:f     r37.0<1;1,0>:f    105.0:f
        rndz (8|M0)              r42.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        cmp (8|M0)    (lt)f0.0   null<1>:f     r37.0<1;1,0>:f    -105.0:f
        mad (8|M0)               acc2.0<1>:f   -r37.0<1;0>:f     r42.0<1;0>:f      r4.3<0>:f        {Compacted,F@2}
        math.exp (8|M0)          r40.0<1>:f    r42.0<1;1,0>:f                   {$11}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r42.0<1;0>:f      r4.4<0>:f        {Compacted}
        mul (8|M0)               r39.0<1>:f    acc2.0<1;1,0>:f   1.442695e+00:f
        math.exp (8|M0)          r41.0<1>:f    r39.0<1;1,0>:f                   {@1,$12}
        sync.nop                             null                             {Compacted,$12.dst}
        mul (8|M0)               acc2.0<1>:f   r40.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted,$11.dst}
        add (8|M0)               r40.0<1>:f    acc2.0<1;1,0>:f   1.0:f               {Compacted}
(f0.1)  mov (8|M0)               r40.0<1>:f    1.0:f
(~f0.0) sel (8|M0)               r43.0<1>:f    r40.0<1;1,0>:f    inf:f               {F@1}
        and (8|M0)    (eq)f1.1   r45.0<1>:d    r43.0<1;1,0>:d    2139095040:d               {F@1}
        and (8|M0)    (eq)f0.0   null<1>:d     r43.0<1;1,0>:d    8388607:d
        cmp (8|M0)    (eq)f1.0   null<1>:d     r45.0<1;1,0>:d    0:w               {I@2}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r45.0<1;1,0>:ud   0x64000000:ud
(f0.0)  sel (8|M0)               r108.0<1>:uw  r3.12<0;1,0>:uw   0x0:uw
(f1.1)  sel (8|M0)               r46.0<1>:f    r3.5<0;1,0>:f     1.0:f
(f1.0)  sel (8|M0)               r107.0<1>:uw  r3.12<0;1,0>:uw   0x0:uw
(f0.1)  mov (8|M0)               r46.0<1>:f    0x2F800000:f
        or (8|M0)     (ne)f1.0   null<1>:uw    r107.0<1;1,0>:uw  r108.0<1;1,0>:uw {I@1}
        mul (8|M0)               r48.0<1>:f    r43.0<1;1,0>:f    r46.0<1;1,0>:f   {Compacted,F@1}
        math.inv (8|M0)          r48.0<1>:f    r48.0<1;1,0>:f                   {@1,$13}
(W)     not (1|M0)               f1.0<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r48.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,$13.dst}
        mul (8|M0)               r48.0<1>:f    acc2.0<1;1,0>:f   r46.0<1;1,0>:f   {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     r37.0<1;1,0>:f    r43.0<1;1,0>:f   {I@1}
(f1.0)  mov (8|M0)               r48.0<1>:f    1.0:f
// Xe reciprocal rounds this single finite BF16 gate across the SiLU midpoint.
        cmp (8|M0)    (eq)f1.0   null<1>:f     r37.0<1;1,0>:f    5.9375:f
(f1.0)  mov (8|M0)               r48.0<1>:f    5.90625:f
        shr (8|M0)               r54.0<1>:ud   r48.0<1;1,0>:ud   16:w               {F@1}
        and (8|M0)               acc2.0<1>:d   r54.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              acc2.0<1>:d   acc2.0<1;0>:d     r48.0<1;0>:d      32767:w
        and (8|M0)               r47.0<1>:d    acc2.0<1;1,0>:d   -65536:d
        mul (8|M0)               r52.0<1>:f    r47.0<1;1,0>:f    r51.0<1;1,0>:f   {Compacted,I@1}
        shr (8|M0)               r58.0<1>:ud   r52.0<1;1,0>:ud   16:w               {F@1}
        and (8|M0)               acc2.0<1>:d   r58.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              r53.0<1>:d    acc2.0<1;0>:d     r52.0<1;0>:d      32767:w
        shr (8|M0)               r53.0<1>:ud   r53.0<1;1,0>:ud   16:w               {I@1}
        mov (8|M0)               r56.0<1>:ud   r53.0<2;1,0>:uw                  {I@1}
        send.ugm (8|M0)          null     r55     r56:1   a0.2        0x22000B04           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.2]
        send.ugm (8|M0)          r59      r57     null:0  a0.0        0x22100B00           {ExBSO,$15} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        send.ugm (8|M0)          r74      r73     null:0  a0.0        0x22100B00           {ExBSO,$0} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               acc2.0<1>:d   r59.0<2;1,0>:uw                  {$15.dst}
        mov (8|M0)               r75.0<1>:d    r74.0<2;1,0>:uw                  {$0.dst}
        shl (8|M0)               r60.0<1>:d    acc2.0<1;1,0>:d   16:w
        shl (8|M0)               r75.0<1>:d    r75.0<1;1,0>:d    16:w               {Compacted,I@2}
        mul (8|M0)               acc2.0<1>:f   r60.0<1;1,0>:f    -1.442695e+00:f               {I@2}
        cmp (8|M0)    (gt)f1.1   null<1>:f     r60.0<1;1,0>:f    105.0:f
        rndz (8|M0)              r66.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        cmp (8|M0)    (lt)f1.0   null<1>:f     r60.0<1;1,0>:f    -105.0:f
        mad (8|M0)               acc2.0<1>:f   -r60.0<1;0>:f     r66.0<1;0>:f      r4.3<0>:f        {Compacted,F@2}
        math.exp (8|M0)          r64.0<1>:f    r66.0<1;1,0>:f                   {$1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r66.0<1;0>:f      r4.4<0>:f        {Compacted}
        mul (8|M0)               r63.0<1>:f    acc2.0<1;1,0>:f   1.442695e+00:f
        math.exp (8|M0)          r65.0<1>:f    r63.0<1;1,0>:f                   {@1,$2}
        sync.nop                             null                             {Compacted,$2.dst}
        mul (8|M0)               acc2.0<1>:f   r64.0<1;1,0>:f    r65.0<1;1,0>:f   {Compacted,$1.dst}
        add (8|M0)               r64.0<1>:f    acc2.0<1;1,0>:f   1.0:f               {Compacted}
(f1.1)  mov (8|M0)               r64.0<1>:f    1.0:f
(~f1.0) sel (8|M0)               r67.0<1>:f    r64.0<1;1,0>:f    inf:f               {F@1}
        and (8|M0)    (eq)f1.1   r68.0<1>:d    r67.0<1;1,0>:d    2139095040:d               {F@1}
        and (8|M0)    (eq)f0.0   null<1>:d     r67.0<1;1,0>:d    8388607:d
        cmp (8|M0)    (eq)f0.1   null<1>:d     r68.0<1;1,0>:d    0:w               {I@2}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r68.0<1;1,0>:ud   0x64000000:ud
(f0.0)  sel (8|M0)               r105.0<1>:uw  r3.12<0;1,0>:uw   0x0:uw
(f1.1)  sel (8|M0)               r69.0<1>:f    r3.5<0;1,0>:f     1.0:f
(f0.1)  sel (8|M0)               r104.0<1>:uw  r3.12<0;1,0>:uw   0x0:uw
(f1.0)  mov (8|M0)               r69.0<1>:f    0x2F800000:f
        or (8|M0)     (ne)f0.1   null<1>:uw    r104.0<1;1,0>:uw  r105.0<1;1,0>:uw {I@1}
        mul (8|M0)               r72.0<1>:f    r67.0<1;1,0>:f    r69.0<1;1,0>:f   {Compacted,F@1}
        math.inv (8|M0)          r72.0<1>:f    r72.0<1;1,0>:f                   {@1,$3}
(W)     not (1|M0)               f0.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r72.0<1;1,0>:f    r60.0<1;1,0>:f   {Compacted,$3.dst}
        mul (8|M0)               r72.0<1>:f    acc2.0<1;1,0>:f   r69.0<1;1,0>:f   {Compacted}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     r60.0<1;1,0>:f    r67.0<1;1,0>:f   {I@1}
(f0.1)  mov (8|M0)               r72.0<1>:f    1.0:f
// Xe reciprocal rounds this single finite BF16 gate across the SiLU midpoint.
        cmp (8|M0)    (eq)f0.1   null<1>:f     r60.0<1;1,0>:f    5.9375:f
(f0.1)  mov (8|M0)               r72.0<1>:f    5.90625:f
        shr (8|M0)               r70.0<1>:ud   r72.0<1;1,0>:ud   16:w               {F@1}
        and (8|M0)               acc2.0<1>:d   r70.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              acc2.0<1>:d   acc2.0<1;0>:d     r72.0<1;0>:d      32767:w
        and (8|M0)               r71.0<1>:d    acc2.0<1;1,0>:d   -65536:d
        mul (8|M0)               r76.0<1>:f    r71.0<1;1,0>:f    r75.0<1;1,0>:f   {Compacted,I@1}
        shr (8|M0)               r82.0<1>:ud   r76.0<1;1,0>:ud   16:w               {F@1}
        and (8|M0)               acc2.0<1>:d   r82.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              r77.0<1>:d    acc2.0<1;0>:d     r76.0<1;0>:d      32767:w
        shr (8|M0)               r77.0<1>:ud   r77.0<1;1,0>:ud   16:w               {I@1}
        mov (8|M0)               r79.0<1>:ud   r77.0<2;1,0>:uw                  {I@1}
        send.ugm (8|M0)          null     r78     r79:1   a0.2        0x22000B04           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.2]
        send.ugm (8|M0)          r81      r80     null:0  a0.0        0x22100B00           {ExBSO,$5} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        send.ugm (8|M0)          r96      r95     null:0  a0.0        0x22100B00           {ExBSO,$6} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               acc2.0<1>:d   r81.0<2;1,0>:uw                  {$5.dst}
        mov (8|M0)               r97.0<1>:d    r96.0<2;1,0>:uw                  {$6.dst}
        shl (8|M0)               r83.0<1>:d    acc2.0<1;1,0>:d   16:w
        shl (8|M0)               r97.0<1>:d    r97.0<1;1,0>:d    16:w               {Compacted,I@2}
        mul (8|M0)               acc2.0<1>:f   r83.0<1;1,0>:f    -1.442695e+00:f               {I@2}
        cmp (8|M0)    (gt)f0.1   null<1>:f     r83.0<1;1,0>:f    105.0:f
        rndz (8|M0)              r90.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        cmp (8|M0)    (lt)f0.0   null<1>:f     r83.0<1;1,0>:f    -105.0:f
        mad (8|M0)               acc2.0<1>:f   -r83.0<1;0>:f     r90.0<1;0>:f      r4.3<0>:f        {Compacted,F@2}
        math.exp (8|M0)          r87.0<1>:f    r90.0<1;1,0>:f                   {$7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r90.0<1;0>:f      r4.4<0>:f        {Compacted}
        mul (8|M0)               r86.0<1>:f    acc2.0<1;1,0>:f   1.442695e+00:f
        math.exp (8|M0)          r88.0<1>:f    r86.0<1;1,0>:f                   {@1,$8}
        sync.nop                             null                             {Compacted,$8.dst}
        mul (8|M0)               acc2.0<1>:f   r87.0<1;1,0>:f    r88.0<1;1,0>:f   {Compacted,$7.dst}
        add (8|M0)               r87.0<1>:f    acc2.0<1;1,0>:f   1.0:f               {Compacted}
(f0.1)  mov (8|M0)               r87.0<1>:f    1.0:f
(~f0.0) sel (8|M0)               r89.0<1>:f    r87.0<1;1,0>:f    inf:f               {F@1}
        and (8|M0)    (eq)f1.1   r91.0<1>:d    r89.0<1;1,0>:d    2139095040:d               {F@1}
        and (8|M0)    (eq)f0.1   null<1>:d     r89.0<1;1,0>:d    8388607:d
        cmp (8|M0)    (eq)f0.0   null<1>:d     r91.0<1;1,0>:d    0:w               {Compacted,I@2}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r91.0<1;1,0>:ud   0x64000000:ud
(f0.1)  sel (8|M0)               r103.0<1>:uw  r3.12<0;1,0>:uw   0x0:uw
(f1.1)  sel (8|M0)               r92.0<1>:f    r3.5<0;1,0>:f     1.0:f
(f0.0)  sel (8|M0)               r3.2<1>:uw    r3.12<0;1,0>:uw   0x0:uw
(f1.0)  mov (8|M0)               r92.0<1>:f    0x2F800000:f
        or (8|M0)     (ne)f0.0   null<1>:uw    r3.2<1;1,0>:uw    r103.0<1;1,0>:uw {I@1}
        mul (8|M0)               r93.0<1>:f    r89.0<1;1,0>:f    r92.0<1;1,0>:f   {Compacted,F@1}
        math.inv (8|M0)          r93.0<1>:f    r93.0<1;1,0>:f                   {@1,$9}
(W)     not (1|M0)               f0.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r93.0<1;1,0>:f    r83.0<1;1,0>:f   {Compacted,$9.dst}
        mul (8|M0)               r93.0<1>:f    acc2.0<1;1,0>:f   r92.0<1;1,0>:f   {Compacted}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     r83.0<1;1,0>:f    r89.0<1;1,0>:f   {I@1}
(f0.0)  mov (8|M0)               r93.0<1>:f    1.0:f
// Xe reciprocal rounds this single finite BF16 gate across the SiLU midpoint.
        cmp (8|M0)    (eq)f0.0   null<1>:f     r83.0<1;1,0>:f    5.9375:f
(f0.0)  mov (8|M0)               r93.0<1>:f    5.90625:f
        shr (8|M0)               r98.0<1>:ud   r93.0<1;1,0>:ud   16:w               {F@1}
        and (8|M0)               acc2.0<1>:d   r98.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              acc2.0<1>:d   acc2.0<1;0>:d     r93.0<1;0>:d      32767:w
        and (8|M0)               r94.0<1>:d    acc2.0<1;1,0>:d   -65536:d
        mul (8|M0)               r100.0<1>:f   r94.0<1;1,0>:f    r97.0<1;1,0>:f   {Compacted,I@1}
        shr (8|M0)               r106.0<1>:ud  r100.0<1;1,0>:ud  16:w               {F@1}
        and (8|M0)               acc2.0<1>:d   r106.0<1;1,0>:d   1:w               {Compacted,I@1}
        add3 (8|M0)              r99.0<1>:d    acc2.0<1;0>:d     r100.0<1;0>:d     32767:w
        shr (8|M0)               r99.0<1>:ud   r99.0<1;1,0>:ud   16:w               {I@1}
        mov (8|M0)               r102.0<1>:ud  r99.0<2;1,0>:uw                  {I@1}
        send.ugm (8|M0)          null     r101    r102:1  a0.2        0x22000B04           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.2]
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT} // wr:1+0, rd:0; end of thread
L3304:
(W)     mov (16|M0)              null<1>:ud    0xE7BF4C62:ud
(W)     mov (16|M0)              null<1>:ud    0x3B762F19:ud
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
