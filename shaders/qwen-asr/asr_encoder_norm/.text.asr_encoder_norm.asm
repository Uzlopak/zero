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
(W)     mov (8|M0)               r93.0<1>:ud   r0.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0x8:uw              {A@1}
        mov (8|M0)               r99.0<1>:d    r1.0<1;1,0>:uw
(W)     mov (1|M0)               r101.0<1>:ud  0x3E2AAAAB:ud
(W)     mov (1|M0)               r101.1<1>:ud  0x3E4CCCCD:ud
(W)     mov (1|M0)               r101.2<1>:f   0.125:f                               {Compacted}
(W)     mov (1|M0)               r101.3<1>:f   0x3E124925:f
(W)     mov (1|M0)               r101.4<1>:f   0.25:f                               {Compacted}
(W)     mov (1|M0)               r101.5<1>:f   0x3EAAAAAB:f
(W)     mov (1|M0)               r101.6<1>:f   0.5:f                               {Compacted}
(~f1.1) goto (8|M0)                          L14992                  L14992
L440:
        sync.nop                             null                             {Compacted,$2.dst}
(W)     add (1|M0)               r2.0<1>:d     r5.0<0;1,0>:d     r93.1<0;1,0>:d   {Compacted,I@7}
(W)     mov (1|M0)               r5.1<1>:f     0.0:f                               {Compacted}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     mul (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     896:w               {Compacted,I@1}
(W)     mov (1|M0)               r5.2<1>:f     16.0:f                               {Compacted}
        or (8|M0)                r8.0<1>:d     r3.0<0;1,0>:d     r99.0<1;1,0>:d   {Compacted,I@1}
(W)     mov (1|M0)               r5.3<1>:f     32.0:f                               {Compacted}
        shl (8|M0)               r6.0<1>:d     r8.0<1;1,0>:d     1:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    31:w
        addc (8|M0)              r7.0<1>:ud    r6.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     mov (1|M0)               r5.4<1>:f     48.0:f                               {Compacted}
        add3 (8|M0)              r9.0<1>:ud    acc0.0<1;0>:ud    r8.0<1;0>:ud      r4.1<0>:ud       {I@2}
        addc (8|M0)              r10.0<1>:ud   r7.0<1;1,0>:ud    0x10:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r72.0<2>:d    r7.0<1;1,0>:d
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r12.0<1>:ud   r7.0<1;1,0>:ud    0x20:ud              {AccWrEn,Compacted}
        mov (8|M0)               r72.1<2>:d    r9.0<1;1,0>:d                    {I@5}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r14.0<1>:ud   r7.0<1;1,0>:ud    0x30:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r74      r72     null:0  0x0            0x04100B80           {A@3,$3} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r2.0<1>:ud    r7.0<1;1,0>:ud    0x40:ud              {AccWrEn,Compacted}
        add (8|M0)               r78.1<2>:ud   r13.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,I@4}
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r16.0<1>:ud   r7.0<1;1,0>:ud    0x50:ud              {AccWrEn,Compacted}
        mov (8|M0)               r78.0<2>:d    r12.0<1;1,0>:d
        mov (8|M0)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r6.0<1>:ud    r7.0<1;1,0>:ud    0x60:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r80      r78     null:0  0x0            0x04100B80           {A@3,$4} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r18.0<1>:ud   r7.0<1;1,0>:ud    0x70:ud              {AccWrEn,Compacted}
        add (8|M0)               r76.1<2>:ud   r11.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r19.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r20.0<1>:ud   r7.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted}
        mov (8|M0)               r76.0<2>:d    r10.0<1;1,0>:d
        mov (8|M0)               r21.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r22.0<1>:ud   r7.0<1;1,0>:ud    0x90:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r75      r76     null:0  0x0            0x04100B80           {A@3,$5} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               r23.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r24.0<1>:ud   r7.0<1;1,0>:ud    0xA0:ud              {AccWrEn,Compacted}
        add (8|M0)               r82.1<2>:ud   r15.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r25.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r26.0<1>:ud   r7.0<1;1,0>:ud    0xB0:ud              {AccWrEn,Compacted}
        add (8|M0)               r84.1<2>:ud   r3.0<1;1,0>:ud    r9.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r27.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r28.0<1>:ud   r7.0<1;1,0>:ud    0xC0:ud              {AccWrEn,Compacted}
        mov (8|M0)               r82.0<2>:d    r14.0<1;1,0>:d
        mov (8|M0)               r29.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r30.0<1>:ud   r7.0<1;1,0>:ud    0xD0:ud              {AccWrEn,Compacted}
        mov (8|M0)               r84.0<2>:d    r2.0<1;1,0>:d
        mov (8|M0)               r31.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r32.0<1>:ud   r7.0<1;1,0>:ud    0xE0:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r81      r82     null:0  0x0            0x04100B80           {A@6,$6} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               r33.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r34.0<1>:ud   r7.0<1;1,0>:ud    0xF0:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r11      r84     null:0  0x0            0x04100B80           {A@5,$7} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               r35.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r36.0<1>:ud   r7.0<1;1,0>:ud    0x100:ud              {AccWrEn,Compacted}
        add (8|M0)               r72.1<2>:ud   r17.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,$3.src}
        mov (8|M0)               r37.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r38.0<1>:ud   r7.0<1;1,0>:ud    0x110:ud              {AccWrEn,Compacted}
        add (8|M0)               r76.1<2>:ud   r8.0<1;1,0>:ud    r9.0<1;1,0>:ud   {Compacted,$5.src}
        mov (8|M0)               r39.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r40.0<1>:ud   r7.0<1;1,0>:ud    0x120:ud              {AccWrEn,Compacted}
        mov (8|M0)               r72.0<2>:d    r16.0<1;1,0>:d
        mov (8|M0)               r41.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r42.0<1>:ud   r7.0<1;1,0>:ud    0x130:ud              {AccWrEn,Compacted}
        mov (8|M0)               r76.0<2>:d    r6.0<1;1,0>:d
        mov (8|M0)               r43.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r44.0<1>:ud   r7.0<1;1,0>:ud    0x140:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r12      r72     null:0  0x0            0x04100B80           {A@6,$8} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               r45.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r46.0<1>:ud   r7.0<1;1,0>:ud    0x150:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r3       r76     null:0  0x0            0x04100B80           {A@5,$9} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               r47.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r48.0<1>:ud   r7.0<1;1,0>:ud    0x160:ud              {AccWrEn,Compacted}
        add (8|M0)               r78.1<2>:ud   r19.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,$4.src}
        mov (8|M0)               r49.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r50.0<1>:ud   r7.0<1;1,0>:ud    0x170:ud              {AccWrEn,Compacted}
        mov (8|M0)               r78.0<2>:d    r18.0<1;1,0>:d
        mov (8|M0)               r51.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r52.0<1>:ud   r7.0<1;1,0>:ud    0x180:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r13      r78     null:0  0x0            0x04100B80           {A@3,$10} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               r53.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r54.0<1>:ud   r7.0<1;1,0>:ud    0x190:ud              {AccWrEn,Compacted}
        add (8|M0)               r82.1<2>:ud   r25.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,$6.src}
        mov (8|M0)               r55.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r56.0<1>:ud   r7.0<1;1,0>:ud    0x1A0:ud              {AccWrEn,Compacted}
        add (8|M0)               r72.1<2>:ud   r23.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,$8.src}
        mov (8|M0)               r57.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r58.0<1>:ud   r7.0<1;1,0>:ud    0x1B0:ud              {AccWrEn,Compacted}
        mov (8|M0)               r82.0<2>:d    r24.0<1;1,0>:d
        mov (8|M0)               r59.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r60.0<1>:ud   r7.0<1;1,0>:ud    0x1C0:ud              {AccWrEn,Compacted}
        mov (8|M0)               r72.0<2>:d    r22.0<1;1,0>:d
        mov (8|M0)               r61.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r62.0<1>:ud   r7.0<1;1,0>:ud    0x1D0:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r8       r82     null:0  0x0            0x04100B80           {A@6,$11} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               r63.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r64.0<1>:ud   r7.0<1;1,0>:ud    0x1E0:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r6       r72     null:0  0x0            0x04100B80           {A@5,$12} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               r65.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r66.0<1>:ud   r7.0<1;1,0>:ud    0x1F0:ud              {AccWrEn,Compacted}
        add (8|M0)               r18.1<2>:ud   r29.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r67.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r68.0<1>:ud   r7.0<1;1,0>:ud    0x200:ud              {AccWrEn,Compacted}
        mov (8|M0)               r18.0<2>:d    r28.0<1;1,0>:d
        mov (8|M0)               r69.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r70.0<1>:ud   r7.0<1;1,0>:ud    0x210:ud              {AccWrEn,Compacted}
        add (8|M0)               r86.1<2>:ud   r69.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r86.0<2>:d    r68.0<1;1,0>:d
        add (8|M0)               r68.1<2>:ud   r21.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r68.0<2>:d    r20.0<1;1,0>:d
        mov (8|M0)               r71.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r16      r68     null:0  0x0            0x04100B80           {A@2,$13} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r14.1<2>:ud   r71.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,I@1}
        mov (8|M0)               r14.0<2>:d    r70.0<1;1,0>:d
        send.ugm (8|M0)          r20      r18     null:0  0x0            0x04100B80           {$14} // wr:2+0, rd:1; load.ugm.d16u32.a64
        send.ugm (8|M0)          r2       r14     null:0  0x0            0x04100B80           {A@1,$15} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r14.1<2>:ud   r27.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,$15.src}
        mov (8|M0)               r14.0<2>:d    r26.0<1;1,0>:d
        add (8|M0)               r22.1<2>:ud   r33.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted}
        send.ugm (8|M0)          r17      r14     null:0  0x0            0x04100B80           {A@2,$0} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r68.1<2>:ud   r31.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,$13.src}
        mov (8|M0)               r22.0<2>:d    r32.0<1;1,0>:d
        mov (8|M0)               r68.0<2>:d    r30.0<1;1,0>:d
        send.ugm (8|M0)          r24      r22     null:0  0x0            0x04100B80           {A@2,$1} // wr:2+0, rd:1; load.ugm.d16u32.a64
        send.ugm (8|M0)          r21      r68     null:0  0x0            0x04100B80           {A@1,$2} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r70.1<2>:ud   r35.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted}
        add (8|M0)               r14.1<2>:ud   r37.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,$0.src}
        mov (8|M0)               r70.0<2>:d    r34.0<1;1,0>:d
        mov (8|M0)               r14.0<2>:d    r36.0<1;1,0>:d
        send.ugm (8|M0)          r25      r70     null:0  0x0            0x04100B80           {A@2,$3} // wr:2+0, rd:1; load.ugm.d16u32.a64
        send.ugm (8|M0)          r26      r14     null:0  0x0            0x04100B80           {A@1,$4} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r28.1<2>:ud   r41.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted}
        add (8|M0)               r18.1<2>:ud   r39.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,$14.src}
        mov (8|M0)               r28.0<2>:d    r40.0<1;1,0>:d
        mov (8|M0)               r18.0<2>:d    r38.0<1;1,0>:d
        send.ugm (8|M0)          r30      r28     null:0  0x0            0x04100B80           {A@2,$5} // wr:2+0, rd:1; load.ugm.d16u32.a64
        send.ugm (8|M0)          r27      r18     null:0  0x0            0x04100B80           {A@1,$6} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r32.1<2>:ud   r45.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted}
        add (8|M0)               r22.1<2>:ud   r43.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,$1.src}
        mov (8|M0)               r32.0<2>:d    r44.0<1;1,0>:d
        mov (8|M0)               r22.0<2>:d    r42.0<1;1,0>:d
        send.ugm (8|M0)          r34      r32     null:0  0x0            0x04100B80           {A@2,$7} // wr:2+0, rd:1; load.ugm.d16u32.a64
        send.ugm (8|M0)          r31      r22     null:0  0x0            0x04100B80           {A@1,$8} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r36.1<2>:ud   r49.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted}
        add (8|M0)               r14.1<2>:ud   r47.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,$4.src}
        mov (8|M0)               r36.0<2>:d    r48.0<1;1,0>:d
        mov (8|M0)               r14.0<2>:d    r46.0<1;1,0>:d
        send.ugm (8|M0)          r19      r36     null:0  0x0            0x04100B80           {A@2,$9} // wr:2+0, rd:1; load.ugm.d16u32.a64
        send.ugm (8|M0)          r35      r14     null:0  0x0            0x04100B80           {A@1,$10} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r28.1<2>:ud   r51.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,$5.src}
        mov (8|M0)               r28.0<2>:d    r50.0<1;1,0>:d
        add (8|M0)               r32.1<2>:ud   r53.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,$7.src}
        send.ugm (8|M0)          r23      r28     null:0  0x0            0x04100B80           {A@2,$11} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               r32.0<2>:d    r52.0<1;1,0>:d
        add (8|M0)               r40.1<2>:ud   r55.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted}
        send.ugm (8|M0)          r15      r32     null:0  0x0            0x04100B80           {A@2,$12} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r46.1<2>:ud   r57.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r40.0<2>:d    r54.0<1;1,0>:d
        mov (8|M0)               r46.0<2>:d    r56.0<1;1,0>:d
        send.ugm (8|M0)          r28      r40     null:0  0x0            0x04100B80           {A@2,$13} // wr:2+0, rd:1; load.ugm.d16u32.a64
        send.ugm (8|M0)          r32      r46     null:0  0x0            0x04100B80           {A@1,$14} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               acc0.0<1>:d   r74.0<2;1,0>:uw                  {$3.dst}
        mov (8|M0)               acc2.0<1>:d   r80.0<2;1,0>:uw                  {$4.dst}
        add (8|M0)               r48.1<2>:ud   r59.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted}
        add (8|M0)               r52.1<2>:ud   r61.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted}
        shl (8|M0)               r18.0<1>:d    acc0.0<1;1,0>:d   16:w               {$6.src}
        mov (8|M0)               r48.0<2>:d    r58.0<1;1,0>:d
        mov (8|M0)               r52.0<2>:d    r60.0<1;1,0>:d
        send.ugm (8|M0)          r40      r48     null:0  0x0            0x04100B80           {A@2,$15} // wr:2+0, rd:1; load.ugm.d16u32.a64
        send.ugm (8|M0)          r45      r52     null:0  0x0            0x04100B80           {A@1,$1} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               acc0.0<1>:d   r75.0<2;1,0>:uw                  {$5.dst}
        shl (8|M0)               r22.0<1>:d    acc2.0<1;1,0>:d   16:w               {$8.src}
        add (8|M0)               r39.0<1>:f    r18.0<1;1,0>:f    0.0:f               {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
        mov (8|M0)               r36.0<1>:d    r11.0<2;1,0>:uw                  {$7.dst}
        sync.nop                             null                             {Compacted,$10.src}
        mov (8|M0)               r14.0<1>:d    r81.0<2;1,0>:uw                  {$6.dst}
        add (8|M0)               r54.1<2>:ud   r63.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted}
        add (8|M0)               r60.1<2>:ud   r65.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted}
        shl (8|M0)               r38.0<1>:d    acc0.0<1;1,0>:d   16:w
        add (8|M0)               r44.0<1>:f    r22.0<1;1,0>:f    -r39.0<1;1,0>:f  {Compacted,A@1}
        mov (8|M0)               r54.0<2>:d    r62.0<1;1,0>:d
        mov (8|M0)               r60.0<2>:d    r64.0<1;1,0>:d
        send.ugm (8|M0)          r47      r54     null:0  0x0            0x04100B80           {A@2,$0} // wr:2+0, rd:1; load.ugm.d16u32.a64
        send.ugm (8|M0)          r49      r60     null:0  0x0            0x04100B80           {A@1,$2} // wr:2+0, rd:1; load.ugm.d16u32.a64
        shl (8|M0)               r36.0<1>:d    r36.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    16:w               {Compacted}
        add (8|M0)               r42.0<1>:f    r38.0<1;1,0>:f    0.0:f               {Compacted}
        mad (8|M0)               r43.0<1>:f    r39.0<1;0>:f      r44.0<1;0>:f      r101.6<0>:f      {Compacted,F@2}
        mov (8|M0)               r37.0<1>:d    r12.0<2;1,0>:uw                  {$8.dst}
        mov (8|M0)               r11.0<1>:d    r3.0<2;1,0>:uw                   {$9.dst}
        add (8|M0)               r62.1<2>:ud   r67.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted}
        sync.nop                             null                             {Compacted,$11.src}
        add (8|M0)               r29.0<1>:f    r14.0<1;1,0>:f    -r42.0<1;1,0>:f  {Compacted,A@2}
        sync.nop                             null                             {Compacted,$12.src}
        add (8|M0)               r33.0<1>:f    r36.0<1;1,0>:f    -r43.0<1;1,0>:f  {Compacted,F@2}
        mov (8|M0)               r62.0<2>:d    r66.0<1;1,0>:d
        shl (8|M0)               r37.0<1>:d    r37.0<1;1,0>:d    16:w               {Compacted,I@4}
        send.ugm (8|M0)          r53      r62     null:0  0x0            0x04100B80           {A@2,$3} // wr:2+0, rd:1; load.ugm.d16u32.a64
        shl (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               acc3.0<1>:f   r42.0<1;0>:f      r29.0<1;0>:f      r101.6<0>:f      {Compacted,F@2}
        mad (8|M0)               r51.0<1>:f    r43.0<1;0>:f      r33.0<1;0>:f      r101.5<0>:f      {Compacted,F@2}
        mov (8|M0)               r12.0<1>:d    r13.0<2;1,0>:uw                  {$10.dst}
        mov (8|M0)               r3.0<1>:d     r16.0<2;1,0>:uw                  {$13.dst}
        sync.nop                             null                             {Compacted,$13.src}
        add (8|M0)               r41.0<1>:f    r37.0<1;1,0>:f    -acc3.0<1;1,0>:f {I@4}
        add (8|M0)               r56.0<1>:f    r11.0<1;1,0>:f    -r51.0<1;1,0>:f  {Compacted,A@2}
        shl (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    16:w               {Compacted,I@2}
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     16:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$14.src}
        mad (8|M0)               r46.0<1>:f    acc3.0<1;0>:f     r41.0<1;0>:f      r101.5<0>:f      {Compacted,F@2}
        mad (8|M0)               r58.0<1>:f    r51.0<1;0>:f      r56.0<1;0>:f      r101.4<0>:f      {Compacted,F@2}
        sync.nop                             null                             {Compacted,$1.src}
        mov (8|M0)               r52.0<1>:d    r8.0<2;1,0>:uw                   {$11.dst}
        mov (8|M0)               r13.0<1>:d    r6.0<2;1,0>:uw                   {$12.dst}
        sync.nop                             null                             {Compacted,$15.src}
        add (8|M0)               r48.0<1>:f    r12.0<1;1,0>:f    -r46.0<1;1,0>:f  {Compacted,A@2}
        add (8|M0)               r16.0<1>:f    r3.0<1;1,0>:f     -r58.0<1;1,0>:f  {Compacted,A@2}
        shl (8|M0)               r52.0<1>:d    r52.0<1;1,0>:d    16:w               {Compacted,I@2}
        shl (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    16:w               {Compacted,I@2}
        mad (8|M0)               r59.0<1>:f    r46.0<1;0>:f      r48.0<1;0>:f      r101.4<0>:f      {Compacted,F@2}
        mad (8|M0)               r6.0<1>:f     r58.0<1;0>:f      r16.0<1;0>:f      r101.1<0>:f      {Compacted,F@2}
        mov (8|M0)               r54.0<1>:d    r17.0<2;1,0>:uw                  {$0.dst}
        sync.nop                             null                             {Compacted,$2.src}
        mov (8|M0)               r60.0<1>:d    r20.0<2;1,0>:uw                  {$14.dst}
        add (8|M0)               r68.0<1>:f    r13.0<1;1,0>:f    -r59.0<1;1,0>:f  {Compacted,A@2}
        add (8|M0)               r57.0<1>:f    r52.0<1;1,0>:f    -r6.0<1;1,0>:f   {Compacted,F@2}
        shl (8|M0)               r54.0<1>:d    r54.0<1;1,0>:d    16:w               {Compacted,I@2}
        shl (8|M0)               r60.0<1>:d    r60.0<1;1,0>:d    16:w               {Compacted,I@2}
        mad (8|M0)               acc2.0<1>:f   r59.0<1;0>:f      r68.0<1;0>:f      r101.1<0>:f      {Compacted,F@2}
        sync.nop                             null                             {Compacted,$3.src}
        mad (8|M0)               r70.0<1>:f    r6.0<1;0>:f       r57.0<1;0>:f      r101.0<0>:f      {Compacted,F@2}
        mov (8|M0)               r61.0<1>:d    r21.0<2;1,0>:uw                  {$2.dst}
        mov (8|M0)               r17.0<1>:d    r24.0<2;1,0>:uw                  {$1.dst}
        add (8|M0)               r8.0<1>:f     r54.0<1;1,0>:f    -acc2.0<1;1,0>:f {I@4}
        add (8|M0)               r64.0<1>:f    r60.0<1;1,0>:f    -r70.0<1;1,0>:f  {Compacted,A@2}
        shl (8|M0)               r61.0<1>:d    r61.0<1;1,0>:d    16:w               {Compacted,I@2}
        shl (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    16:w               {Compacted,I@2}
        mad (8|M0)               r62.0<1>:f    acc2.0<1;0>:f     r8.0<1;0>:f       r101.0<0>:f      {Compacted,F@2}
        mad (8|M0)               r63.0<1>:f    r70.0<1;0>:f      r64.0<1;0>:f      r101.3<0>:f      {Compacted,F@2}
        mov (8|M0)               r20.0<1>:d    r25.0<2;1,0>:uw                  {$3.dst}
        mov (8|M0)               r21.0<1>:d    r26.0<2;1,0>:uw                  {$4.dst}
        add (8|M0)               r65.0<1>:f    r61.0<1;1,0>:f    -r62.0<1;1,0>:f  {Compacted,A@2}
        add (8|M0)               r69.0<1>:f    r17.0<1;1,0>:f    -r63.0<1;1,0>:f  {Compacted,A@2}
        shl (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    16:w               {Compacted,I@2}
        shl (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    16:w               {Compacted,I@2}
        mad (8|M0)               r66.0<1>:f    r62.0<1;0>:f      r65.0<1;0>:f      r101.3<0>:f      {Compacted,F@2}
        mad (8|M0)               r67.0<1>:f    r63.0<1;0>:f      r69.0<1;0>:f      r101.2<0>:f      {Compacted,F@2}
(W)     mov (1|M0)               r74.0<1>:f    0x3DE38E39:f
        mov (8|M0)               r24.0<1>:d    r27.0<2;1,0>:uw                  {$6.dst}
        mov (8|M0)               r25.0<1>:d    r30.0<2;1,0>:uw                  {$5.dst}
        add (8|M0)               r72.0<1>:f    r20.0<1;1,0>:f    -r66.0<1;1,0>:f  {Compacted,A@3}
        add (8|M0)               r73.0<1>:f    r21.0<1;1,0>:f    -r67.0<1;1,0>:f  {Compacted,A@3}
        shl (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    16:w               {Compacted,I@2}
        shl (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    16:w               {Compacted,I@2}
        mad (8|M0)               r71.0<1>:f    r66.0<1;0>:f      r72.0<1;0>:f      r101.2<0>:f      {Compacted,F@2}
        mad (8|M0)               r75.0<1>:f    r67.0<1;0>:f      r73.0<1;0>:f      r74.0<0>:f       {Compacted,F@2}
        mov (8|M0)               r78.0<1>:d    r34.0<2;1,0>:uw                  {$7.dst}
        mov (8|M0)               r26.0<1>:d    r31.0<2;1,0>:uw                  {$8.dst}
(W)     mov (1|M0)               r27.0<1>:f    0.1:f
        add (8|M0)               r76.0<1>:f    r24.0<1;1,0>:f    -r71.0<1;1,0>:f  {Compacted,A@3}
        add (8|M0)               r80.0<1>:f    r25.0<1;1,0>:f    -r75.0<1;1,0>:f  {Compacted,A@3}
        add (8|M0)               acc1.0<1>:f   r18.0<1;1,0>:f    -r39.0<1;1,0>:f  {Compacted}
        add (8|M0)               acc0.0<1>:f   r38.0<1;1,0>:f    -r42.0<1;1,0>:f  {Compacted}
        shl (8|M0)               r78.0<1>:d    r78.0<1;1,0>:d    16:w               {Compacted,I@2}
        shl (8|M0)               r26.0<1>:d    r26.0<1;1,0>:d    16:w               {Compacted,I@2}
        mad (8|M0)               r77.0<1>:f    r71.0<1;0>:f      r76.0<1;0>:f      r74.0<0>:f       {Compacted,F@4}
        mad (8|M0)               r79.0<1>:f    r75.0<1;0>:f      r80.0<1;0>:f      r27.0<0>:f       {Compacted,F@4}
        send.ugm (8|M0)          r10      r86     null:0  0x0            0x04100B80           {$4} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               r82.0<1>:d    r19.0<2;1,0>:uw                  {$9.dst}
        add (8|M0)               r98.0<1>:f    r14.0<1;1,0>:f    -acc3.0<1;1,0>:f
(W)     mov (1|M0)               r27.1<1>:f    9.090909e-02:f
        mov (8|M0)               r30.0<1>:d    r35.0<2;1,0>:uw                  {$10.dst}
        mad (8|M0)               r34.0<1>:f    r5.1<0;0>:f       acc1.0<1;0>:f     r18.0<1>:f       {Compacted}
        add (8|M0)               r81.0<1>:f    r26.0<1;1,0>:f    -r77.0<1;1,0>:f  {Compacted,A@3}
        add (8|M0)               r85.0<1>:f    r78.0<1;1,0>:f    -r79.0<1;1,0>:f  {Compacted,F@5}
        add (8|M0)               r86.0<1>:f    r22.0<1;1,0>:f    -r43.0<1;1,0>:f  {Compacted,$4.src}
        mad (8|M0)               acc0.0<1>:f   r5.1<0;0>:f       acc0.0<1;0>:f     r38.0<1>:f       {Compacted}
        add (8|M0)               r94.0<1>:f    r36.0<1;1,0>:f    -r51.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r39.0<1>:d    r23.0<2;1,0>:uw                  {$11.dst}
        shl (8|M0)               r82.0<1>:d    r82.0<1;1,0>:d    16:w               {Compacted,I@3}
        shl (8|M0)               r30.0<1>:d    r30.0<1;1,0>:d    16:w               {Compacted,I@3}
        mad (8|M0)               r31.0<1>:f    r77.0<1;0>:f      r81.0<1;0>:f      r27.0<0>:f       {Compacted,F@5}
        mad (8|M0)               r35.0<1>:f    r79.0<1;0>:f      r85.0<1;0>:f      r27.1<0>:f       {Compacted,F@5}
        mad (8|M0)               acc1.0<1>:f   r34.0<1;0>:f      r86.0<1;0>:f      r44.0<1>:f       {Compacted,F@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r98.0<1;0>:f      r29.0<1>:f
        add (8|M0)               acc3.0<1>:f   r37.0<1;1,0>:f    -r46.0<1;1,0>:f  {Compacted}
(W)     mov (1|M0)               r18.0<1>:f    0x3DAAAAAB:f
        mov (8|M0)               r22.0<1>:d    r15.0<2;1,0>:uw                  {$12.dst}
        add (8|M0)               r38.0<1>:f    r11.0<1;1,0>:f    -r58.0<1;1,0>:f  {Compacted}
        add (8|M0)               r100.0<1>:f   r30.0<1;1,0>:f    -r31.0<1;1,0>:f  {Compacted,A@2}
        add (8|M0)               r84.0<1>:f    r82.0<1;1,0>:f    -r35.0<1;1,0>:f  {Compacted,F@7}
        add (8|M0)               r86.0<1>:f    r12.0<1;1,0>:f    -r59.0<1;1,0>:f  {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r94.0<1;0>:f      r33.0<1>:f
        mad (8|M0)               acc3.0<1>:f   acc0.0<1;0>:f     acc3.0<1;0>:f     r41.0<1>:f
        add (8|M0)               r90.0<1>:f    r3.0<1;1,0>:f     -r6.0<1;1,0>:f   {Compacted}
        add (8|M0)               r51.0<1>:f    r13.0<1;1,0>:f    -acc2.0<1;1,0>:f
        shl (8|M0)               r39.0<1>:d    r39.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    16:w               {Compacted,I@2}
        mad (8|M0)               r19.0<1>:f    r31.0<1;0>:f      r100.0<1;0>:f     r27.1<0>:f       {Compacted,F@7}
        mad (8|M0)               r14.0<1>:f    r35.0<1;0>:f      r84.0<1;0>:f      r18.0<0>:f       {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r56.0<1>:f
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r86.0<1;0>:f      r48.0<1>:f       {F@7}
        mov (8|M0)               r34.0<1>:d    r28.0<2;1,0>:uw                  {$13.dst}
(W)     mov (1|M0)               r11.0<1>:f    7.692308e-02:f
        add (8|M0)               acc0.0<1>:f   r54.0<1;1,0>:f    -r62.0<1;1,0>:f  {Compacted}
        sync.nop                             null                             {Compacted,$14.dst}
        mov (8|M0)               r33.0<1>:d    r32.0<2;1,0>:uw                  {F@7}
        add (8|M0)               acc2.0<1>:f   r52.0<1;1,0>:f    -r70.0<1;1,0>:f  {Compacted}
        add (8|M0)               r44.0<1>:f    r39.0<1;1,0>:f    -r19.0<1;1,0>:f  {Compacted,A@4}
        add (8|M0)               r29.0<1>:f    r22.0<1;1,0>:f    -r14.0<1;1,0>:f  {Compacted,A@3}
        mad (8|M0)               r46.0<1>:f    acc1.0<1;0>:f     r90.0<1;0>:f      r16.0<1>:f
        mad (8|M0)               r6.0<1>:f     acc3.0<1;0>:f     r51.0<1;0>:f      r68.0<1>:f
        add (8|M0)               r38.0<1>:f    r60.0<1;1,0>:f    -r63.0<1;1,0>:f  {Compacted}
        add (8|M0)               r43.0<1>:f    r61.0<1;1,0>:f    -r66.0<1;1,0>:f  {Compacted}
        shl (8|M0)               r34.0<1>:d    r34.0<1;1,0>:d    16:w               {Compacted,I@2}
        shl (8|M0)               r33.0<1>:d    r33.0<1;1,0>:d    16:w               {Compacted,I@2}
        mad (8|M0)               r15.0<1>:f    r19.0<1;0>:f      r44.0<1;0>:f      r18.0<0>:f       {Compacted,F@6}
        mad (8|M0)               r12.0<1>:f    r14.0<1;0>:f      r29.0<1;0>:f      r11.0<0>:f       {Compacted,F@6}
        mad (8|M0)               acc2.0<1>:f   r46.0<1;0>:f      acc2.0<1;0>:f     r57.0<1>:f       {Compacted,F@6}
        mad (8|M0)               acc0.0<1>:f   r6.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@6}
(W)     mov (1|M0)               r11.1<1>:f    0x3D924925:f
        mov (8|M0)               r3.0<1>:d     r40.0<2;1,0>:uw                  {$15.dst}
        mov (8|M0)               r13.0<1>:d    r45.0<2;1,0>:uw                  {$1.dst}
        add (8|M0)               acc3.0<1>:f   r17.0<1;1,0>:f    -r67.0<1;1,0>:f  {Compacted}
        add (8|M0)               acc1.0<1>:f   r20.0<1;1,0>:f    -r71.0<1;1,0>:f  {Compacted}
        add (8|M0)               r28.0<1>:f    r34.0<1;1,0>:f    -r15.0<1;1,0>:f  {Compacted,A@4}
        add (8|M0)               r16.0<1>:f    r33.0<1;1,0>:f    -r12.0<1;1,0>:f  {Compacted,A@3}
        mad (8|M0)               r41.0<1>:f    acc2.0<1;0>:f     r38.0<1;0>:f      r64.0<1>:f
        mad (8|M0)               r46.0<1>:f    acc0.0<1;0>:f     r43.0<1;0>:f      r65.0<1>:f
        add (8|M0)               r54.0<1>:f    r21.0<1;1,0>:f    -r75.0<1;1,0>:f  {Compacted}
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     16:w               {Compacted,I@2}
        shl (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    16:w               {Compacted,I@2}
        mad (8|M0)               acc0.0<1>:f   r15.0<1;0>:f      r28.0<1;0>:f      r11.0<0>:f       {Compacted,F@5}
        mad (8|M0)               r40.0<1>:f    r12.0<1;0>:f      r16.0<1;0>:f      r11.1<0>:f       {Compacted,F@5}
        add (8|M0)               acc2.0<1>:f   r24.0<1;1,0>:f    -r77.0<1;1,0>:f  {Compacted}
        mad (8|M0)               acc3.0<1>:f   r41.0<1;0>:f      acc3.0<1;0>:f     r69.0<1>:f       {Compacted,F@6}
        mad (8|M0)               acc1.0<1>:f   r46.0<1;0>:f      acc1.0<1;0>:f     r72.0<1>:f       {Compacted,F@6}
(W)     mov (1|M0)               r11.2<1>:f    6.666667e-02:f
        add (8|M0)               r55.0<1>:f    r26.0<1;1,0>:f    -r31.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r42.0<1>:d    r47.0<2;1,0>:uw                  {$0.dst}
        mov (8|M0)               r8.0<1>:d     r49.0<2;1,0>:uw                  {$2.dst}
        add (8|M0)               r43.0<1>:f    r25.0<1;1,0>:f    -r79.0<1;1,0>:f  {Compacted}
        add (8|M0)               r37.0<1>:f    r3.0<1;1,0>:f     -acc0.0<1;1,0>:f {I@4}
        add (8|M0)               r45.0<1>:f    r13.0<1;1,0>:f    -r40.0<1;1,0>:f  {Compacted,A@3}
        mad (8|M0)               r23.0<1>:f    acc3.0<1;0>:f     r54.0<1;0>:f      r73.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc1.0<1;0>:f     acc2.0<1;0>:f     r76.0<1>:f
        add (8|M0)               r50.0<1>:f    r30.0<1;1,0>:f    -r19.0<1;1,0>:f  {Compacted}
        add (8|M0)               r47.0<1>:f    r78.0<1;1,0>:f    -r35.0<1;1,0>:f  {Compacted,I@2}
        shl (8|M0)               r42.0<1>:d    r42.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     16:w               {Compacted,I@2}
        mad (8|M0)               acc3.0<1>:f   acc0.0<1;0>:f     r37.0<1;0>:f      r11.1<0>:f       {Compacted,F@6}
        mad (8|M0)               r20.0<1>:f    r40.0<1;0>:f      r45.0<1;0>:f      r11.2<0>:f       {Compacted,F@6}
        mad (8|M0)               r41.0<1>:f    r23.0<1;0>:f      r43.0<1;0>:f      r80.0<1>:f       {Compacted,F@6}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r55.0<1;0>:f      r81.0<1>:f
(W)     mov (1|M0)               r11.3<1>:f    0.0625:f                               {Compacted}
        add (8|M0)               r58.0<1>:f    r82.0<1;1,0>:f    -r14.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r21.0<1>:d    r53.0<2;1,0>:uw                  {$3.dst}
        add (8|M0)               r35.0<1>:f    r39.0<1;1,0>:f    -r15.0<1;1,0>:f  {Compacted}
        add (8|M0)               r52.0<1>:f    r42.0<1;1,0>:f    -acc3.0<1;1,0>:f {I@3}
        add (8|M0)               r24.0<1>:f    r8.0<1;1,0>:f     -r20.0<1;1,0>:f  {Compacted,A@2}
        mad (8|M0)               r48.0<1>:f    r41.0<1;0>:f      r47.0<1;0>:f      r85.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r26.0<1>:f    acc2.0<1;0>:f     r50.0<1;0>:f      r100.0<1>:f
        add (8|M0)               r38.0<1>:f    r22.0<1;1,0>:f    -r12.0<1;1,0>:f  {Compacted}
        add (8|M0)               r19.0<1>:f    r34.0<1;1,0>:f    -acc0.0<1;1,0>:f
        shl (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    16:w               {Compacted,I@1}
        mad (8|M0)               r46.0<1>:f    acc3.0<1;0>:f     r52.0<1;0>:f      r11.2<0>:f       {Compacted,F@6}
        mad (8|M0)               r23.0<1>:f    r20.0<1;0>:f      r24.0<1;0>:f      r11.3<0>:f       {Compacted,F@6}
        mad (8|M0)               r31.0<1>:f    r48.0<1;0>:f      r58.0<1;0>:f      r84.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r36.0<1>:f    r26.0<1;0>:f      r35.0<1;0>:f      r44.0<1>:f       {Compacted,F@6}
        add (8|M0)               r14.0<1>:f    r33.0<1;1,0>:f    -r40.0<1;1,0>:f  {Compacted}
        add (8|M0)               r15.0<1>:f    r3.0<1;1,0>:f     -acc3.0<1;1,0>:f
        add (8|M0)               r17.0<1>:f    r21.0<1;1,0>:f    -r46.0<1;1,0>:f  {Compacted,A@1}
        add (8|M0)               r34.0<1>:f    r8.0<1;1,0>:f     -r23.0<1;1,0>:f  {Compacted,F@6}
        mad (8|M0)               r41.0<1>:f    r31.0<1;0>:f      r38.0<1;0>:f      r29.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r25.0<1>:f    r36.0<1;0>:f      r19.0<1;0>:f      r28.0<1>:f       {Compacted,F@6}
        addc (8|M0)              r8.0<1>:ud    r7.0<1;1,0>:ud    0x220:ud              {AccWrEn,Compacted,F@3}
        add (8|M0)               r22.0<1>:f    r13.0<1;1,0>:f    -r20.0<1;1,0>:f  {Compacted}
        add (8|M0)               r49.0<1>:f    r23.0<1;1,0>:f    0.0:f               {Compacted}
        mad (8|M0)               acc3.0<1>:f   r46.0<1;0>:f      r17.0<1;0>:f      r11.3<0>:f       {Compacted}
        add (8|M0)               r31.0<1>:f    r42.0<1;1,0>:f    -r46.0<1;1,0>:f  {Compacted}
        mad (8|M0)               r47.0<1>:f    r41.0<1;0>:f      r14.0<1;0>:f      r16.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r39.0<1>:f    r25.0<1;0>:f      r15.0<1;0>:f      r37.0<1>:f       {Compacted,F@6}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,F@2}
        addc (8|M0)              r15.0<1>:ud   r7.0<1;1,0>:ud    0x230:ud              {AccWrEn,Compacted,F@1}
        add (8|M0)               r30.0<1>:f    r21.0<1;1,0>:f    -acc3.0<1;1,0>:f
        mad (8|M0)               r26.0<1>:f    r47.0<1;0>:f      r22.0<1;0>:f      r45.0<1>:f       {Compacted}
        mad (8|M0)               r32.0<1>:f    r39.0<1;0>:f      r31.0<1;0>:f      r52.0<1>:f       {Compacted}
        add (8|M0)               r43.0<1>:f    acc3.0<1;1,0>:f   -r49.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r19.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r20.0<1>:ud   r7.0<1;1,0>:ud    0x240:ud              {AccWrEn,Compacted}
        mul (8|M0)               r23.0<1>:f    r23.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc2.0<1>:f   r26.0<1;0>:f      r34.0<1;0>:f      r24.0<1>:f       {Compacted,F@4}
        mad (8|M0)               r16.0<1>:f    r32.0<1;0>:f      r30.0<1;0>:f      r17.0<1>:f       {Compacted,F@4}
        mad (8|M0)               r12.0<1>:f    r49.0<1;0>:f      r43.0<1;0>:f      r101.6<0>:f      {Compacted,F@4}
        mov (8|M0)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,F@2}
        mul (8|M0)               r43.0<1>:f    r43.0<1;1,0>:f    r43.0<1;1,0>:f   {Compacted}
        addc (8|M0)              r21.0<1>:ud   r7.0<1;1,0>:ud    0x250:ud              {AccWrEn,Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r23.0<1;0>:f      r5.1<0>:f        {Compacted}
        mul (8|M0)               acc3.0<1>:f   r43.0<1;1,0>:f    0.5:f               {Compacted,F@2}
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r23.0<1>:ud   r7.0<1;1,0>:ud    0x260:ud              {AccWrEn,Compacted,F@2}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               acc3.0<1>:f   r16.0<1;0>:f      acc3.0<1;0>:f     r5.2<0>:f        {Compacted}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r16.0<1>:ud   r7.0<1;1,0>:ud    0x270:ud              {AccWrEn,Compacted,F@1}
        add (8|M0)               r13.0<1>:f    acc2.0<1;1,0>:f   acc3.0<1;1,0>:f
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r6.0<1>:ud    r7.0<1;1,0>:ud    0x280:ud              {AccWrEn,Compacted}
        add (8|M0)               r84.1<2>:ud   r14.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r25.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r26.0<1>:ud   r7.0<1;1,0>:ud    0x290:ud              {AccWrEn,Compacted}
        mov (8|M0)               r84.0<2>:d    r8.0<1;1,0>:d
        mov (8|M0)               r28.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r29.0<1>:ud   r7.0<1;1,0>:ud    0x2A0:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r86      r84     null:0  0x0            0x04100B80           {A@3,$5} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               r30.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r31.0<1>:ud   r7.0<1;1,0>:ud    0x2B0:ud              {AccWrEn,Compacted}
        add (8|M0)               r88.1<2>:ud   r19.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r32.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r33.0<1>:ud   r7.0<1;1,0>:ud    0x2C0:ud              {AccWrEn,Compacted}
        add (8|M0)               r90.1<2>:ud   r17.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r34.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r35.0<1>:ud   r7.0<1;1,0>:ud    0x2D0:ud              {AccWrEn,Compacted}
        mov (8|M0)               r88.0<2>:d    r15.0<1;1,0>:d
        mov (8|M0)               r36.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r37.0<1>:ud   r7.0<1;1,0>:ud    0x2E0:ud              {AccWrEn,Compacted}
        mov (8|M0)               r90.0<2>:d    r20.0<1;1,0>:d
        mov (8|M0)               r38.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r39.0<1>:ud   r7.0<1;1,0>:ud    0x2F0:ud              {AccWrEn,Compacted}
        add (8|M0)               r84.1<2>:ud   r25.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,$5.src}
        mov (8|M0)               r40.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r41.0<1>:ud   r7.0<1;1,0>:ud    0x300:ud              {AccWrEn,Compacted}
        mov (8|M0)               r84.0<2>:d    r6.0<1;1,0>:d
        mov (8|M0)               r42.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r43.0<1>:ud   r7.0<1;1,0>:ud    0x310:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r17      r84     null:0  0x0            0x04100B80           {A@3,$6} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               r44.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r45.0<1>:ud   r7.0<1;1,0>:ud    0x320:ud              {AccWrEn,Compacted}
        mov (8|M0)               r46.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r47.0<1>:ud   r7.0<1;1,0>:ud    0x330:ud              {AccWrEn,Compacted}
        mov (8|M0)               r48.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r49.0<1>:ud   r7.0<1;1,0>:ud    0x340:ud              {AccWrEn,Compacted}
        mov (8|M0)               r50.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r51.0<1>:ud   r7.0<1;1,0>:ud    0x350:ud              {AccWrEn,Compacted}
        mov (8|M0)               r52.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r53.0<1>:ud   r7.0<1;1,0>:ud    0x360:ud              {AccWrEn,Compacted}
        mov (8|M0)               r54.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r55.0<1>:ud   r7.0<1;1,0>:ud    0x370:ud              {AccWrEn,Compacted}
        mov (8|M0)               r56.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r57.0<1>:ud   r7.0<1;1,0>:ud    0x380:ud              {AccWrEn,Compacted}
        mov (8|M0)               r58.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r59.0<1>:ud   r7.0<1;1,0>:ud    0x390:ud              {AccWrEn,Compacted}
        mov (8|M0)               r60.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r61.0<1>:ud   r7.0<1;1,0>:ud    0x3A0:ud              {AccWrEn,Compacted}
        mov (8|M0)               r62.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r63.0<1>:ud   r7.0<1;1,0>:ud    0x3B0:ud              {AccWrEn,Compacted}
        mov (8|M0)               r64.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r65.0<1>:ud   r7.0<1;1,0>:ud    0x3C0:ud              {AccWrEn,Compacted}
        mov (8|M0)               r66.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r67.0<1>:ud   r7.0<1;1,0>:ud    0x3D0:ud              {AccWrEn,Compacted}
        mov (8|M0)               r68.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r69.0<1>:ud   r7.0<1;1,0>:ud    0x3E0:ud              {AccWrEn,Compacted}
        mov (8|M0)               r70.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r71.0<1>:ud   r7.0<1;1,0>:ud    0x3F0:ud              {AccWrEn,Compacted}
        mov (8|M0)               r72.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r73.0<1>:ud   r7.0<1;1,0>:ud    0x400:ud              {AccWrEn,Compacted}
        mov (8|M0)               r75.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r76.0<1>:ud   r7.0<1;1,0>:ud    0x410:ud              {AccWrEn,Compacted}
        add (8|M0)               r78.1<2>:ud   r75.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r78.0<2>:d    r73.0<1;1,0>:d
        mov (8|M0)               r77.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r80      r78     null:0  0x0            0x04100B80           {A@2,$7} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r78.1<2>:ud   r22.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,$7.src}
        mov (8|M0)               r78.0<2>:d    r21.0<1;1,0>:d
        add (8|M0)               r82.1<2>:ud   r77.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,I@3}
        send.ugm (8|M0)          r14      r78     null:0  0x0            0x04100B80           {A@2,$8} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               r82.0<2>:d    r76.0<1;1,0>:d
        send.ugm (8|M0)          r75      r88     null:0  0x0            0x04100B80           {$9} // wr:2+0, rd:1; load.ugm.d16u32.a64
        send.ugm (8|M0)          r73      r90     null:0  0x0            0x04100B80           {$10} // wr:2+0, rd:1; load.ugm.d16u32.a64
        send.ugm (8|M0)          r81      r82     null:0  0x0            0x04100B80           {A@1,$11} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r76.1<2>:ud   r24.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted}
        add (8|M0)               r82.1<2>:ud   r3.0<1;1,0>:ud    r9.0<1;1,0>:ud   {Compacted,$11.src}
        mov (8|M0)               r76.0<2>:d    r23.0<1;1,0>:d
        mov (8|M0)               r82.0<2>:d    r16.0<1;1,0>:d
        send.ugm (8|M0)          r8       r76     null:0  0x0            0x04100B80           {A@2,$12} // wr:2+0, rd:1; load.ugm.d16u32.a64
        send.ugm (8|M0)          r15      r82     null:0  0x0            0x04100B80           {A@1,$13} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r20.1<2>:ud   r30.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted}
        add (8|M0)               r88.1<2>:ud   r28.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,$9.src}
        mov (8|M0)               r20.0<2>:d    r29.0<1;1,0>:d
        mov (8|M0)               r88.0<2>:d    r26.0<1;1,0>:d
        send.ugm (8|M0)          r22      r20     null:0  0x0            0x04100B80           {A@2,$14} // wr:2+0, rd:1; load.ugm.d16u32.a64
        send.ugm (8|M0)          r19      r88     null:0  0x0            0x04100B80           {A@1,$0} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r78.1<2>:ud   r34.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,$8.src}
        add (8|M0)               r76.1<2>:ud   r32.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,$12.src}
        mov (8|M0)               r78.0<2>:d    r33.0<1;1,0>:d
        mov (8|M0)               r76.0<2>:d    r31.0<1;1,0>:d
        send.ugm (8|M0)          r6       r78     null:0  0x0            0x04100B80           {A@2,$3} // wr:2+0, rd:1; load.ugm.d16u32.a64
        send.ugm (8|M0)          r3       r76     null:0  0x0            0x04100B80           {A@1,$15} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r24.1<2>:ud   r36.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted}
        add (8|M0)               r82.1<2>:ud   r38.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,$13.src}
        mov (8|M0)               r24.0<2>:d    r35.0<1;1,0>:d
        mov (8|M0)               r82.0<2>:d    r37.0<1;1,0>:d
        send.ugm (8|M0)          r16      r24     null:0  0x0            0x04100B80           {A@2,$1} // wr:2+0, rd:1; load.ugm.d16u32.a64
        send.ugm (8|M0)          r23      r82     null:0  0x0            0x04100B80           {A@1,$2} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r28.1<2>:ud   r42.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted}
        add (8|M0)               r20.1<2>:ud   r40.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,$14.src}
        mov (8|M0)               r28.0<2>:d    r41.0<1;1,0>:d
        mov (8|M0)               r20.0<2>:d    r39.0<1;1,0>:d
        send.ugm (8|M0)          r30      r28     null:0  0x0            0x04100B80           {A@2,$4} // wr:2+0, rd:1; load.ugm.d16u32.a64
        send.ugm (8|M0)          r26      r20     null:0  0x0            0x04100B80           {A@1,$5} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r32.1<2>:ud   r44.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted}
        add (8|M0)               r34.1<2>:ud   r46.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r32.0<2>:d    r43.0<1;1,0>:d
        mov (8|M0)               r34.0<2>:d    r45.0<1;1,0>:d
        send.ugm (8|M0)          r31      r32     null:0  0x0            0x04100B80           {A@2,$6} // wr:2+0, rd:1; load.ugm.d16u32.a64
        send.ugm (8|M0)          r24      r34     null:0  0x0            0x04100B80           {A@1,$7} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r36.1<2>:ud   r48.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted}
        add (8|M0)               r38.1<2>:ud   r50.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r36.0<2>:d    r47.0<1;1,0>:d
        mov (8|M0)               r38.0<2>:d    r49.0<1;1,0>:d
        send.ugm (8|M0)          r25      r36     null:0  0x0            0x04100B80           {A@2,$8} // wr:2+0, rd:1; load.ugm.d16u32.a64
        send.ugm (8|M0)          r20      r38     null:0  0x0            0x04100B80           {A@1,$9} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r40.1<2>:ud   r54.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted}
        add (8|M0)               r28.1<2>:ud   r52.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,$4.src}
        mov (8|M0)               r40.0<2>:d    r53.0<1;1,0>:d
        mov (8|M0)               r28.0<2>:d    r51.0<1;1,0>:d
        send.ugm (8|M0)          r32      r40     null:0  0x0            0x04100B80           {A@2,$10} // wr:2+0, rd:1; load.ugm.d16u32.a64
        send.ugm (8|M0)          r21      r28     null:0  0x0            0x04100B80           {A@1,$11} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r36.1<2>:ud   r56.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,$8.src}
        add (8|M0)               r38.1<2>:ud   r58.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,$9.src}
        mov (8|M0)               r36.0<2>:d    r55.0<1;1,0>:d
        mov (8|M0)               r38.0<2>:d    r57.0<1;1,0>:d
        mov (8|M0)               acc0.0<1>:d   r10.0<2;1,0>:uw                  {$4.dst}
        send.ugm (8|M0)          r10      r36     null:0  0x0            0x04100B80           {A@1,$12} // wr:2+0, rd:1; load.ugm.d16u32.a64
        send.ugm (8|M0)          r43      r38     null:0  0x0            0x04100B80           {$13} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r44.1<2>:ud   r62.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted}
        add (8|M0)               r40.1<2>:ud   r60.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,$10.src}
        mov (8|M0)               r44.0<2>:d    r61.0<1;1,0>:d
        mov (8|M0)               r40.0<2>:d    r59.0<1;1,0>:d
        send.ugm (8|M0)          r37      r44     null:0  0x0            0x04100B80           {A@2,$14} // wr:2+0, rd:1; load.ugm.d16u32.a64
        send.ugm (8|M0)          r36      r40     null:0  0x0            0x04100B80           {A@1,$0} // wr:2+0, rd:1; load.ugm.d16u32.a64
        sync.nop                             null                             {Compacted,$5.dst}
        mov (8|M0)               acc2.0<1>:d   r86.0<2;1,0>:uw                  {F@1}
        add (8|M0)               r54.1<2>:ud   r64.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted}
        add (8|M0)               r56.1<2>:ud   r66.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted}
        shl (8|M0)               r42.0<1>:d    acc0.0<1;1,0>:d   16:w
        mov (8|M0)               r54.0<2>:d    r63.0<1;1,0>:d
        mov (8|M0)               r56.0<2>:d    r65.0<1;1,0>:d
        send.ugm (8|M0)          r40      r54     null:0  0x0            0x04100B80           {A@2,$3} // wr:2+0, rd:1; load.ugm.d16u32.a64
        sync.nop                             null                             {Compacted,$7.src}
        mov (8|M0)               r34.0<1>:d    r2.0<2;1,0>:uw                   {$15.dst}
        sync.nop                             null                             {Compacted,$13.src}
        mov (8|M0)               r38.0<1>:d    r14.0<2;1,0>:uw                  {$8.dst}
        send.ugm (8|M0)          r14      r56     null:0  0x0            0x04100B80           {A@1,$15} // wr:2+0, rd:1; load.ugm.d16u32.a64
        shl (8|M0)               r33.0<1>:d    acc2.0<1;1,0>:d   16:w               {$6.src}
        add (8|M0)               r35.0<1>:f    r42.0<1;1,0>:f    0.0:f               {Compacted}
        sync.nop                             null                             {Compacted,$11.src}
        mov (8|M0)               r28.0<1>:d    r75.0<2;1,0>:uw                  {$9.dst}
        add (8|M0)               r60.1<2>:ud   r68.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted}
        add (8|M0)               r62.1<2>:ud   r70.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               acc0.0<1>:d   r73.0<2;1,0>:uw                  {$10.dst}
        shl (8|M0)               r34.0<1>:d    r34.0<1;1,0>:d    16:w               {Compacted}
        add (8|M0)               r29.0<1>:f    r33.0<1;1,0>:f    -r35.0<1;1,0>:f  {Compacted,A@1}
        mov (8|M0)               r60.0<2>:d    r67.0<1;1,0>:d
        mov (8|M0)               r62.0<2>:d    r69.0<1;1,0>:d
        send.ugm (8|M0)          r49      r60     null:0  0x0            0x04100B80           {A@2,$1} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               r39.0<1>:d    r8.0<2;1,0>:uw                   {$12.dst}
        shl (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   16:w
        add (8|M0)               r46.0<1>:f    r34.0<1;1,0>:f    0.0:f               {Compacted}
        mad (8|M0)               r47.0<1>:f    r35.0<1;0>:f      r29.0<1;0>:f      r101.6<0>:f      {Compacted,F@2}
        mov (8|M0)               r8.0<1>:d     r15.0<2;1,0>:uw                  {$13.dst}
        send.ugm (8|M0)          r15      r62     null:0  0x0            0x04100B80           {A@1,$2} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r56.1<2>:ud   r72.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,$15.src}
        add (8|M0)               r48.0<1>:f    r28.0<1;1,0>:f    -r46.0<1;1,0>:f  {Compacted,F@2}
        add (8|M0)               r52.0<1>:f    r2.0<1;1,0>:f     -r47.0<1;1,0>:f  {Compacted,F@2}
        mov (8|M0)               r56.0<2>:d    r71.0<1;1,0>:d
        shl (8|M0)               r38.0<1>:d    r38.0<1;1,0>:d    16:w               {Compacted}
        send.ugm (8|M0)          r65      r56     null:0  0x0            0x04100B80           {A@2,$4} // wr:2+0, rd:1; load.ugm.d16u32.a64
        shl (8|M0)               r39.0<1>:d    r39.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               acc3.0<1>:f   r46.0<1;0>:f      r48.0<1;0>:f      r101.6<0>:f      {Compacted,F@2}
        mad (8|M0)               r51.0<1>:f    r47.0<1;0>:f      r52.0<1;0>:f      r101.5<0>:f      {Compacted,F@2}
        sync.nop                             null                             {Compacted,$14.src}
        mov (8|M0)               r45.0<1>:d    r17.0<2;1,0>:uw                  {$6.dst}
        sync.nop                             null                             {Compacted,$0.src}
        add (8|M0)               r41.0<1>:f    r38.0<1;1,0>:f    -acc3.0<1;1,0>:f {I@3}
        add (8|M0)               r44.0<1>:f    r39.0<1;1,0>:f    -r51.0<1;1,0>:f  {Compacted,A@2}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     16:w               {Compacted}
        shl (8|M0)               r45.0<1>:d    r45.0<1;1,0>:d    16:w               {Compacted,I@2}
        mad (8|M0)               acc1.0<1>:f   acc3.0<1;0>:f     r41.0<1;0>:f      r101.5<0>:f      {Compacted,F@2}
        mad (8|M0)               r59.0<1>:f    r51.0<1;0>:f      r44.0<1;0>:f      r101.4<0>:f      {Compacted,F@2}
        sync.nop                             null                             {Compacted,$3.src}
        mov (8|M0)               r54.0<1>:d    r22.0<2;1,0>:uw                  {$14.dst}
        mov (8|M0)               r17.0<1>:d    r19.0<2;1,0>:uw                  {$0.dst}
        add (8|M0)               r53.0<1>:f    r8.0<1;1,0>:f     -acc1.0<1;1,0>:f {I@4}
        add (8|M0)               r64.0<1>:f    r45.0<1;1,0>:f    -r59.0<1;1,0>:f  {Compacted,A@2}
        shl (8|M0)               r54.0<1>:d    r54.0<1;1,0>:d    16:w               {Compacted,I@2}
        shl (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    16:w               {Compacted,I@2}
        mad (8|M0)               acc2.0<1>:f   acc1.0<1;0>:f     r53.0<1;0>:f      r101.4<0>:f      {Compacted,F@2}
        mad (8|M0)               r66.0<1>:f    r59.0<1;0>:f      r64.0<1;0>:f      r101.1<0>:f      {Compacted,F@2}
        sync.nop                             null                             {Compacted,$1.src}
        mov (8|M0)               r61.0<1>:d    r3.0<2;1,0>:uw                   {$15.dst}
        mov (8|M0)               r19.0<1>:d    r6.0<2;1,0>:uw                   {$3.dst}
        add (8|M0)               r60.0<1>:f    r17.0<1;1,0>:f    -acc2.0<1;1,0>:f {I@3}
        add (8|M0)               r68.0<1>:f    r54.0<1;1,0>:f    -r66.0<1;1,0>:f  {Compacted,F@2}
        shl (8|M0)               r61.0<1>:d    r61.0<1;1,0>:d    16:w               {Compacted,I@2}
        shl (8|M0)               r19.0<1>:d    r19.0<1;1,0>:d    16:w               {Compacted,I@2}
        mad (8|M0)               acc0.0<1>:f   acc2.0<1;0>:f     r60.0<1;0>:f      r101.1<0>:f      {Compacted,F@2}
        sync.nop                             null                             {Compacted,$2.src}
        mad (8|M0)               r62.0<1>:f    r66.0<1;0>:f      r68.0<1;0>:f      r101.0<0>:f      {Compacted,F@2}
        mov (8|M0)               r67.0<1>:d    r23.0<2;1,0>:uw                  {$2.dst}
        mov (8|M0)               r63.0<1>:d    r16.0<2;1,0>:uw                  {$1.dst}
        add (8|M0)               r69.0<1>:f    r61.0<1;1,0>:f    -acc0.0<1;1,0>:f {I@4}
        add (8|M0)               r72.0<1>:f    r19.0<1;1,0>:f    -r62.0<1;1,0>:f  {Compacted,A@2}
        shl (8|M0)               r67.0<1>:d    r67.0<1;1,0>:d    16:w               {Compacted,I@2}
        shl (8|M0)               r63.0<1>:d    r63.0<1;1,0>:d    16:w               {Compacted,I@2}
        mad (8|M0)               r70.0<1>:f    acc0.0<1;0>:f     r69.0<1;0>:f      r101.0<0>:f      {Compacted,F@2}
        mad (8|M0)               r3.0<1>:f     r62.0<1;0>:f      r72.0<1;0>:f      r101.3<0>:f      {Compacted,F@2}
        mov (8|M0)               r71.0<1>:d    r30.0<2;1,0>:uw                  {$4.dst}
        mov (8|M0)               r6.0<1>:d     r26.0<2;1,0>:uw
        sync.nop                             null                             {Compacted,$4.src}
        add (8|M0)               r56.0<1>:f    r63.0<1;1,0>:f    -r70.0<1;1,0>:f  {Compacted,A@2}
        add (8|M0)               r57.0<1>:f    r67.0<1;1,0>:f    -r3.0<1;1,0>:f   {Compacted,F@2}
        shl (8|M0)               r71.0<1>:d    r71.0<1;1,0>:d    16:w               {Compacted,I@2}
        shl (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     16:w               {Compacted,I@2}
        mad (8|M0)               r75.0<1>:f    r70.0<1;0>:f      r56.0<1;0>:f      r101.3<0>:f      {Compacted,F@2}
        mad (8|M0)               r16.0<1>:f    r3.0<1;0>:f       r57.0<1;0>:f      r101.2<0>:f      {Compacted,F@2}
        mov (8|M0)               r73.0<1>:d    r24.0<2;1,0>:uw                  {$7.dst}
        mov (8|M0)               r23.0<1>:d    r31.0<2;1,0>:uw                  {$6.dst}
        add (8|M0)               r84.0<1>:f    r6.0<1;1,0>:f     -r75.0<1;1,0>:f  {Compacted,A@2}
        add (8|M0)               r76.0<1>:f    r71.0<1;1,0>:f    -r16.0<1;1,0>:f  {Compacted,F@2}
        shl (8|M0)               r73.0<1>:d    r73.0<1;1,0>:d    16:w               {Compacted,I@2}
        shl (8|M0)               r23.0<1>:d    r23.0<1;1,0>:d    16:w               {Compacted,I@2}
        mad (8|M0)               r77.0<1>:f    r75.0<1;0>:f      r84.0<1;0>:f      r101.2<0>:f      {Compacted,F@2}
        mad (8|M0)               r26.0<1>:f    r16.0<1;0>:f      r76.0<1;0>:f      r74.0<0>:f       {Compacted,F@2}
        mov (8|M0)               r78.0<1>:d    r20.0<2;1,0>:uw                  {$9.dst}
        mov (8|M0)               r30.0<1>:d    r25.0<2;1,0>:uw                  {$8.dst}
        add (8|M0)               r85.0<1>:f    r23.0<1;1,0>:f    -r77.0<1;1,0>:f  {Compacted,A@2}
        add (8|M0)               r96.0<1>:f    r73.0<1;1,0>:f    -r26.0<1;1,0>:f  {Compacted,F@2}
        add (8|M0)               r79.0<1>:f    r42.0<1;1,0>:f    -r35.0<1;1,0>:f  {Compacted}
        add (8|M0)               r83.0<1>:f    r34.0<1;1,0>:f    -r46.0<1;1,0>:f  {Compacted}
        shl (8|M0)               r78.0<1>:d    r78.0<1;1,0>:d    16:w               {Compacted,I@2}
        shl (8|M0)               r30.0<1>:d    r30.0<1;1,0>:d    16:w               {Compacted,I@2}
        mad (8|M0)               r31.0<1>:f    r77.0<1;0>:f      r85.0<1;0>:f      r74.0<0>:f       {Compacted,F@4}
        mad (8|M0)               r24.0<1>:f    r26.0<1;0>:f      r96.0<1;0>:f      r27.0<0>:f       {Compacted,F@4}
        add (8|M0)               r86.0<1>:f    r33.0<1;1,0>:f    -r47.0<1;1,0>:f  {Compacted}
        add (8|M0)               r90.0<1>:f    r28.0<1;1,0>:f    -acc3.0<1;1,0>:f
        mov (8|M0)               r20.0<1>:d    r32.0<2;1,0>:uw                  {$10.dst}
        mov (8|M0)               r25.0<1>:d    r21.0<2;1,0>:uw                  {$11.dst}
        mad (8|M0)               acc3.0<1>:f   r5.1<0;0>:f       r79.0<1;0>:f      r42.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r35.0<1>:f    r5.1<0;0>:f       r83.0<1;0>:f      r34.0<1>:f       {Compacted,F@6}
        add (8|M0)               r100.0<1>:f   r30.0<1;1,0>:f    -r31.0<1;1,0>:f  {Compacted,A@3}
        add (8|M0)               r97.0<1>:f    r78.0<1;1,0>:f    -r24.0<1;1,0>:f  {Compacted,F@6}
        add (8|M0)               r94.0<1>:f    r2.0<1;1,0>:f     -r51.0<1;1,0>:f  {Compacted}
        add (8|M0)               r46.0<1>:f    r38.0<1;1,0>:f    -acc1.0<1;1,0>:f
        shl (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    16:w               {Compacted,I@2}
        shl (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    16:w               {Compacted,I@2}
        mad (8|M0)               r87.0<1>:f    acc3.0<1;0>:f     r86.0<1;0>:f      r29.0<1>:f       {F@7}
        mad (8|M0)               r33.0<1>:f    r35.0<1;0>:f      r90.0<1;0>:f      r48.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r88.0<1>:f    r31.0<1;0>:f      r100.0<1;0>:f     r27.0<0>:f       {Compacted,F@6}
        mad (8|M0)               r42.0<1>:f    r24.0<1;0>:f      r97.0<1;0>:f      r27.1<0>:f       {Compacted,F@6}
        add (8|M0)               acc1.0<1>:f   r39.0<1;1,0>:f    -r59.0<1;1,0>:f  {Compacted}
        add (8|M0)               r50.0<1>:f    r8.0<1;1,0>:f     -acc2.0<1;1,0>:f
        sync.nop                             null                             {Compacted,$13.dst}
        mov (8|M0)               r2.0<1>:d     r43.0<2;1,0>:uw                  {F@7}
        sync.nop                             null                             {Compacted,$12.dst}
        mov (8|M0)               r29.0<1>:d    r10.0<2;1,0>:uw                  {F@6}
        mad (8|M0)               acc2.0<1>:f   r87.0<1;0>:f      r94.0<1;0>:f      r52.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r33.0<1;0>:f      r46.0<1;0>:f      r41.0<1>:f       {Compacted,F@6}
        add (8|M0)               r32.0<1>:f    r25.0<1;1,0>:f    -r88.0<1;1,0>:f  {Compacted,A@3}
        add (8|M0)               r28.0<1>:f    r20.0<1;1,0>:f    -r42.0<1;1,0>:f  {Compacted,F@6}
        add (8|M0)               r51.0<1>:f    r17.0<1;1,0>:f    -acc0.0<1;1,0>:f
        add (8|M0)               r86.0<1>:f    r45.0<1;1,0>:f    -r66.0<1;1,0>:f  {Compacted}
        shl (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     16:w               {Compacted,I@2}
        shl (8|M0)               r29.0<1>:d    r29.0<1;1,0>:d    16:w               {Compacted,I@2}
        mad (8|M0)               r47.0<1>:f    acc2.0<1;0>:f     acc1.0<1;0>:f     r44.0<1>:f
        mad (8|M0)               r39.0<1>:f    acc3.0<1;0>:f     r50.0<1;0>:f      r53.0<1>:f       {F@7}
        mad (8|M0)               r35.0<1>:f    r88.0<1;0>:f      r32.0<1;0>:f      r27.1<0>:f       {Compacted,F@6}
        mad (8|M0)               r38.0<1>:f    r42.0<1;0>:f      r28.0<1;0>:f      r18.0<0>:f       {Compacted,F@6}
        add (8|M0)               acc1.0<1>:f   r54.0<1;1,0>:f    -r62.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r8.0<1>:d     r37.0<2;1,0>:uw                  {$14.dst}
        add (8|M0)               acc3.0<1>:f   r61.0<1;1,0>:f    -r70.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r21.0<1>:d    r36.0<2;1,0>:uw                  {$0.dst}
        mad (8|M0)               acc0.0<1>:f   r47.0<1;0>:f      r86.0<1;0>:f      r64.0<1>:f       {Compacted,F@6}
        mad (8|M0)               acc2.0<1>:f   r39.0<1;0>:f      r51.0<1;0>:f      r60.0<1>:f       {Compacted,F@6}
        add (8|M0)               r41.0<1>:f    r29.0<1;1,0>:f    -r35.0<1;1,0>:f  {Compacted,A@3}
        add (8|M0)               r33.0<1>:f    r2.0<1;1,0>:f     -r38.0<1;1,0>:f  {Compacted,F@6}
        add (8|M0)               r59.0<1>:f    r19.0<1;1,0>:f    -r3.0<1;1,0>:f   {Compacted}
        add (8|M0)               r46.0<1>:f    r63.0<1;1,0>:f    -r75.0<1;1,0>:f  {Compacted}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     16:w               {Compacted,I@2}
        shl (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    16:w               {Compacted,I@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r68.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     acc3.0<1;0>:f     r69.0<1>:f
        mad (8|M0)               r34.0<1>:f    r35.0<1;0>:f      r41.0<1;0>:f      r18.0<0>:f       {Compacted,F@6}
        mad (8|M0)               r17.0<1>:f    r38.0<1;0>:f      r33.0<1;0>:f      r11.0<0>:f       {Compacted,F@6}
        add (8|M0)               acc3.0<1>:f   r67.0<1;1,0>:f    -r16.0<1;1,0>:f  {Compacted}
        sync.nop                             null                             {Compacted,$15.dst}
        mov (8|M0)               r3.0<1>:d     r14.0<2;1,0>:uw                  {F@7}
        mov (8|M0)               r10.0<1>:d    r40.0<2;1,0>:uw                  {$3.dst}
        add (8|M0)               acc1.0<1>:f   r6.0<1;1,0>:f     -r77.0<1;1,0>:f  {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r59.0<1;0>:f      r72.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r46.0<1;0>:f      r56.0<1>:f       {F@7}
        add (8|M0)               r37.0<1>:f    r21.0<1;1,0>:f    -r34.0<1;1,0>:f  {Compacted,A@3}
        add (8|M0)               r52.0<1>:f    r8.0<1;1,0>:f     -r17.0<1;1,0>:f  {Compacted,F@6}
        add (8|M0)               r50.0<1>:f    r71.0<1;1,0>:f    -r26.0<1;1,0>:f  {Compacted}
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     16:w               {Compacted,I@2}
        shl (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    16:w               {Compacted,I@2}
        add (8|M0)               r59.0<1>:f    r23.0<1;1,0>:f    -r31.0<1;1,0>:f  {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc0.0<1;0>:f     acc3.0<1;0>:f     r57.0<1>:f
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     acc1.0<1;0>:f     r84.0<1>:f
        mad (8|M0)               acc0.0<1>:f   r34.0<1;0>:f      r37.0<1;0>:f      r11.0<0>:f       {Compacted,F@6}
        mad (8|M0)               r44.0<1>:f    r17.0<1;0>:f      r52.0<1;0>:f      r11.1<0>:f       {Compacted,F@6}
        add (8|M0)               acc2.0<1>:f   r73.0<1;1,0>:f    -r24.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r6.0<1>:d     r15.0<2;1,0>:uw                  {$2.dst}
        mov (8|M0)               r22.0<1>:d    r49.0<2;1,0>:uw                  {$1.dst}
        add (8|M0)               r46.0<1>:f    r30.0<1;1,0>:f    -r88.0<1;1,0>:f  {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r50.0<1;0>:f      r76.0<1>:f       {F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r59.0<1;0>:f      r85.0<1>:f       {F@7}
        add (8|M0)               r48.0<1>:f    r10.0<1;1,0>:f    -acc0.0<1;1,0>:f {I@3}
        add (8|M0)               r36.0<1>:f    r3.0<1;1,0>:f     -r44.0<1;1,0>:f  {Compacted,F@6}
        add (8|M0)               r51.0<1>:f    r78.0<1;1,0>:f    -r42.0<1;1,0>:f  {Compacted}
        shl (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     16:w               {Compacted,I@2}
        shl (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    16:w               {Compacted,I@2}
        add (8|M0)               r39.0<1>:f    r25.0<1;1,0>:f    -r35.0<1;1,0>:f  {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     acc2.0<1;0>:f     r96.0<1>:f
        mad (8|M0)               r24.0<1>:f    acc1.0<1;0>:f     r46.0<1;0>:f      r100.0<1>:f      {F@7}
        mad (8|M0)               acc3.0<1>:f   acc0.0<1;0>:f     r48.0<1;0>:f      r11.1<0>:f       {Compacted,F@6}
        mad (8|M0)               acc1.0<1>:f   r44.0<1;0>:f      r36.0<1;0>:f      r11.2<0>:f       {Compacted,F@6}
        add (8|M0)               r47.0<1>:f    r29.0<1;1,0>:f    -r34.0<1;1,0>:f  {Compacted}
        add (8|M0)               r15.0<1>:f    r20.0<1;1,0>:f    -r38.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r14.0<1>:d    r65.0<2;1,0>:uw                  {$4.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r51.0<1;0>:f      r97.0<1>:f       {F@7}
        mad (8|M0)               r30.0<1>:f    r24.0<1;0>:f      r39.0<1;0>:f      r32.0<1>:f       {Compacted,F@6}
        add (8|M0)               r56.0<1>:f    r22.0<1;1,0>:f    -acc3.0<1;1,0>:f {I@2}
        add (8|M0)               r16.0<1>:f    r6.0<1;1,0>:f     -acc1.0<1;1,0>:f
        add (8|M0)               r50.0<1>:f    r2.0<1;1,0>:f     -r17.0<1;1,0>:f  {Compacted}
        add (8|M0)               r46.0<1>:f    r21.0<1;1,0>:f    -acc0.0<1;1,0>:f
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    16:w               {Compacted,I@1}
        mad (8|M0)               r40.0<1>:f    acc2.0<1;0>:f     r15.0<1;0>:f      r28.0<1>:f       {F@7}
        mad (8|M0)               r25.0<1>:f    r30.0<1;0>:f      r47.0<1;0>:f      r41.0<1>:f       {Compacted,F@6}
        mad (8|M0)               acc0.0<1>:f   acc3.0<1;0>:f     r56.0<1;0>:f      r11.2<0>:f       {Compacted,F@6}
        mad (8|M0)               acc2.0<1>:f   acc1.0<1;0>:f     r16.0<1;0>:f      r11.3<0>:f       {Compacted,F@6}
        add (8|M0)               r35.0<1>:f    r8.0<1;1,0>:f     -r44.0<1;1,0>:f  {Compacted}
        add (8|M0)               r31.0<1>:f    r10.0<1;1,0>:f    -acc3.0<1;1,0>:f
        mad (8|M0)               r20.0<1>:f    r40.0<1;0>:f      r50.0<1;0>:f      r33.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r15.0<1>:f    r25.0<1;0>:f      r46.0<1;0>:f      r37.0<1>:f       {Compacted,F@6}
        add (8|M0)               r49.0<1>:f    r14.0<1;1,0>:f    -acc0.0<1;1,0>:f {I@1}
        add (8|M0)               r38.0<1>:f    r6.0<1;1,0>:f     -acc2.0<1;1,0>:f
        add (8|M0)               r26.0<1>:f    acc2.0<1;1,0>:f   -r12.0<1;1,0>:f  {Compacted}
        add (8|M0)               r51.0<1>:f    r3.0<1;1,0>:f     -acc1.0<1;1,0>:f
        add (8|M0)               r34.0<1>:f    r22.0<1;1,0>:f    -acc0.0<1;1,0>:f
        mad (8|M0)               r2.0<1>:f     r20.0<1;0>:f      r35.0<1;0>:f      r52.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   r15.0<1;0>:f      r31.0<1;0>:f      r48.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r49.0<1;0>:f      r11.3<0>:f       {Compacted,F@7}
        mad (8|M0)               r24.0<1>:f    r12.0<1;0>:f      r26.0<1;0>:f      r101.5<0>:f      {Compacted,F@6}
        mad (8|M0)               r21.0<1>:f    r2.0<1;0>:f       r51.0<1;0>:f      r36.0<1>:f       {Compacted,F@4}
        mad (8|M0)               r8.0<1>:f     acc3.0<1;0>:f     r34.0<1;0>:f      r56.0<1>:f
        mul (8|M0)               acc2.0<1>:f   r26.0<1;1,0>:f    r26.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc3.0<1>:f   r14.0<1;1,0>:f    -acc0.0<1;1,0>:f
        add (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   -r24.0<1;1,0>:f  {Compacted,F@5}
        addc (8|M0)              r17.0<1>:ud   r7.0<1;1,0>:ud    0x420:ud              {AccWrEn,Compacted,F@1}
        mad (8|M0)               r29.0<1>:f    r21.0<1;0>:f      r38.0<1;0>:f      r16.0<1>:f       {Compacted}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   0x3EAAAAAB:f
        mad (8|M0)               r12.0<1>:f    r8.0<1;0>:f       acc3.0<1;0>:f     r49.0<1>:f       {Compacted}
        mad (8|M0)               r10.0<1>:f    r24.0<1;0>:f      r6.0<1;0>:f       r101.4<0>:f      {Compacted}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,F@2}
        mul (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     r6.0<1;1,0>:f    {Compacted}
        addc (8|M0)              r19.0<1>:ud   r7.0<1;1,0>:ud    0x430:ud              {AccWrEn,Compacted}
        mad (8|M0)               acc2.0<1>:f   r29.0<1;0>:f      acc2.0<1;0>:f     r5.3<0>:f        {Compacted}
        mul (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     0.25:f               {Compacted,F@2}
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r21.0<1>:ud   r7.0<1;1,0>:ud    0x440:ud              {AccWrEn,Compacted}
        add (8|M0)               r2.0<1>:f     r13.0<1;1,0>:f    acc2.0<1;1,0>:f
        mad (8|M0)               acc2.0<1>:f   r12.0<1;0>:f      r6.0<1;0>:f       r5.4<0>:f        {Compacted,F@2}
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r13.0<1>:ud   r7.0<1;1,0>:ud    0x450:ud              {AccWrEn,Compacted,F@2}
        add (8|M0)               r3.0<1>:f     r10.0<1;1,0>:f    0.0:f               {Compacted}
        add (8|M0)               acc2.0<1>:f   r2.0<1;1,0>:f     acc2.0<1;1,0>:f
        mul (8|M0)               acc3.0<1>:f   r10.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,F@4}
        addc (8|M0)              r12.0<1>:ud   r7.0<1;1,0>:ud    0x460:ud              {AccWrEn,Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     acc3.0<1;0>:f     r5.1<0>:f
        mov (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r2.0<1>:ud    r7.0<1;1,0>:ud    0x470:ud              {AccWrEn,Compacted,F@3}
        add (8|M0)               r16.0<1>:f    acc2.0<1;1,0>:f   0.0:f               {Compacted}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,F@3}
        addc (8|M0)              r14.0<1>:ud   r7.0<1;1,0>:ud    0x480:ud              {AccWrEn,Compacted}
        add (8|M0)               r40.1<2>:ud   r8.0<1;1,0>:ud    r9.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r23.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r24.0<1>:ud   r7.0<1;1,0>:ud    0x490:ud              {AccWrEn,Compacted}
        mov (8|M0)               r40.0<2>:d    r17.0<1;1,0>:d
        mov (8|M0)               r25.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r26.0<1>:ud   r7.0<1;1,0>:ud    0x4A0:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r44      r40     null:0  0x0            0x04100B80           {A@3,$5} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               r28.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r29.0<1>:ud   r7.0<1;1,0>:ud    0x4B0:ud              {AccWrEn,Compacted}
        add (8|M0)               r46.1<2>:ud   r20.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r30.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r31.0<1>:ud   r7.0<1;1,0>:ud    0x4C0:ud              {AccWrEn,Compacted}
        mov (8|M0)               r46.0<2>:d    r19.0<1;1,0>:d
        mov (8|M0)               r32.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r33.0<1>:ud   r7.0<1;1,0>:ud    0x4D0:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r49      r46     null:0  0x0            0x04100B80           {A@3,$6} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               r34.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r35.0<1>:ud   r7.0<1;1,0>:ud    0x4E0:ud              {AccWrEn,Compacted}
        add (8|M0)               r50.1<2>:ud   r22.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r36.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r50.0<2>:d    r21.0<1;1,0>:d
        addc (8|M0)              r37.0<1>:ud   r7.0<1;1,0>:ud    0x4F0:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r17      r50     null:0  0x0            0x04100B80           {A@2,$8} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r54.1<2>:ud   r6.0<1;1,0>:ud    r9.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r38.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r54.0<2>:d    r13.0<1;1,0>:d
        addc (8|M0)              r39.0<1>:ud   r7.0<1;1,0>:ud    0x500:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r19      r54     null:0  0x0            0x04100B80           {A@2,$9} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r56.1<2>:ud   r15.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r42.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r56.0<2>:d    r12.0<1;1,0>:d
        addc (8|M0)              r43.0<1>:ud   r7.0<1;1,0>:ud    0x510:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r21      r56     null:0  0x0            0x04100B80           {A@2,$10} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r46.1<2>:ud   r10.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,$6.src}
        mov (8|M0)               r45.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r46.0<2>:d    r2.0<1;1,0>:d
        addc (8|M0)              r48.0<1>:ud   r7.0<1;1,0>:ud    0x520:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r13      r46     null:0  0x0            0x04100B80           {A@2,$12} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r58.1<2>:ud   r23.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r52.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r58.0<2>:d    r14.0<1;1,0>:d
        addc (8|M0)              r8.0<1>:ud    r7.0<1;1,0>:ud    0x530:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r12      r58     null:0  0x0            0x04100B80           {A@2,$13} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r54.1<2>:ud   r25.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,$9.src}
        mov (8|M0)               r40.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$5.src}
        mov (8|M0)               r54.0<2>:d    r24.0<1;1,0>:d
        addc (8|M0)              r20.0<1>:ud   r7.0<1;1,0>:ud    0x540:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r2       r54     null:0  0x0            0x04100B80           {A@2,$14} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r56.1<2>:ud   r28.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,$10.src}
        mov (8|M0)               r41.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r56.0<2>:d    r26.0<1;1,0>:d
        addc (8|M0)              r22.0<1>:ud   r7.0<1;1,0>:ud    0x550:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r14      r56     null:0  0x0            0x04100B80           {A@2,$15} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r60.1<2>:ud   r30.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r50.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$8.src}
        mov (8|M0)               r60.0<2>:d    r29.0<1;1,0>:d
        addc (8|M0)              r6.0<1>:ud    r7.0<1;1,0>:ud    0x560:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r24      r60     null:0  0x0            0x04100B80           {A@2,$0} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r58.1<2>:ud   r32.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,$13.src}
        mov (8|M0)               r51.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r58.0<2>:d    r31.0<1;1,0>:d
        addc (8|M0)              r15.0<1>:ud   r7.0<1;1,0>:ud    0x570:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r26      r58     null:0  0x0            0x04100B80           {A@2,$3} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r62.1<2>:ud   r34.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r53.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r62.0<2>:d    r33.0<1;1,0>:d
        addc (8|M0)              r10.0<1>:ud   r7.0<1;1,0>:ud    0x580:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r29      r62     null:0  0x0            0x04100B80           {A@2,$4} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r56.1<2>:ud   r36.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,$15.src}
        mov (8|M0)               r46.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$12.src}
        mov (8|M0)               r56.0<2>:d    r35.0<1;1,0>:d
        addc (8|M0)              r23.0<1>:ud   r7.0<1;1,0>:ud    0x590:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r31      r56     null:0  0x0            0x04100B80           {A@2,$7} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r64.1<2>:ud   r38.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r47.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r64.0<2>:d    r37.0<1;1,0>:d
        addc (8|M0)              r25.0<1>:ud   r7.0<1;1,0>:ud    0x5A0:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r33      r64     null:0  0x0            0x04100B80           {A@2,$11} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r66.1<2>:ud   r42.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r54.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$14.src}
        mov (8|M0)               r66.0<2>:d    r39.0<1;1,0>:d
        addc (8|M0)              r28.0<1>:ud   r7.0<1;1,0>:ud    0x5B0:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r35      r66     null:0  0x0            0x04100B80           {A@2,$1} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r62.1<2>:ud   r45.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,$4.src}
        mov (8|M0)               r55.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r62.0<2>:d    r43.0<1;1,0>:d
        addc (8|M0)              r30.0<1>:ud   r7.0<1;1,0>:ud    0x5C0:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r37      r62     null:0  0x0            0x04100B80           {A@2,$2} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r68.1<2>:ud   r52.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r60.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$0.src}
        mov (8|M0)               r68.0<2>:d    r48.0<1;1,0>:d
        addc (8|M0)              r32.0<1>:ud   r7.0<1;1,0>:ud    0x5D0:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r39      r68     null:0  0x0            0x04100B80           {A@2,$5} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r64.1<2>:ud   r40.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,$11.src}
        mov (8|M0)               r58.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$3.src}
        mov (8|M0)               r64.0<2>:d    r8.0<1;1,0>:d
        addc (8|M0)              r34.0<1>:ud   r7.0<1;1,0>:ud    0x5E0:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r45      r64     null:0  0x0            0x04100B80           {A@2,$6} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r66.1<2>:ud   r41.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,$1.src}
        mov (8|M0)               r59.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r66.0<2>:d    r20.0<1;1,0>:d
        addc (8|M0)              r36.0<1>:ud   r7.0<1;1,0>:ud    0x5F0:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r43      r66     null:0  0x0            0x04100B80           {A@2,$8} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r62.1<2>:ud   r50.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,$2.src}
        mov (8|M0)               r56.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$7.src}
        mov (8|M0)               r62.0<2>:d    r22.0<1;1,0>:d
        addc (8|M0)              r38.0<1>:ud   r7.0<1;1,0>:ud    0x600:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r52      r62     null:0  0x0            0x04100B80           {A@2,$9} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r68.1<2>:ud   r51.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,$5.src}
        mov (8|M0)               r57.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r68.0<2>:d    r6.0<1;1,0>:d
        addc (8|M0)              r42.0<1>:ud   r7.0<1;1,0>:ud    0x610:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r8       r68     null:0  0x0            0x04100B80           {A@2,$10} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r66.1<2>:ud   r53.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,$8.src}
        mov (8|M0)               r61.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r66.0<2>:d    r15.0<1;1,0>:d
        add (8|M0)               r62.1<2>:ud   r46.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,$9.src}
        send.ugm (8|M0)          r22      r66     null:0  0x0            0x04100B80           {A@2,$12} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r64.1<2>:ud   r61.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,$6.src}
        mov (8|M0)               r62.0<2>:d    r10.0<1;1,0>:d
        mov (8|M0)               r64.0<2>:d    r42.0<1;1,0>:d
        send.ugm (8|M0)          r41      r62     null:0  0x0            0x04100B80           {A@2,$13} // wr:2+0, rd:1; load.ugm.d16u32.a64
        send.ugm (8|M0)          r20      r64     null:0  0x0            0x04100B80           {A@1,$14} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r64.1<2>:ud   r47.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,$14.src}
        mov (8|M0)               r64.0<2>:d    r23.0<1;1,0>:d
        add (8|M0)               r70.1<2>:ud   r57.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted}
        send.ugm (8|M0)          r15      r64     null:0  0x0            0x04100B80           {A@2,$15} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r68.1<2>:ud   r54.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,$10.src}
        mov (8|M0)               r70.0<2>:d    r38.0<1;1,0>:d
        mov (8|M0)               r68.0<2>:d    r25.0<1;1,0>:d
        send.ugm (8|M0)          r48      r70     null:0  0x0            0x04100B80           {A@2,$0} // wr:2+0, rd:1; load.ugm.d16u32.a64
        send.ugm (8|M0)          r10      r68     null:0  0x0            0x04100B80           {A@1,$3} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               acc0.0<1>:d   r80.0<2;1,0>:uw                  {$7.dst}
        add (8|M0)               r70.1<2>:ud   r55.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,$0.src}
        mov (8|M0)               r70.0<2>:d    r28.0<1;1,0>:d
        mov (8|M0)               r40.0<1>:d    r44.0<2;1,0>:uw                  {$5.dst}
        send.ugm (8|M0)          r23      r70     null:0  0x0            0x04100B80           {A@2,$4} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r64.1<2>:ud   r60.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,$15.src}
        sync.nop                             null                             {Compacted,$11.dst}
        mov (8|M0)               acc2.0<1>:d   r81.0<2;1,0>:uw                  {A@1}
        shl (8|M0)               r75.0<1>:d    acc0.0<1;1,0>:d   16:w
        mov (8|M0)               r64.0<2>:d    r30.0<1;1,0>:d
        mov (8|M0)               acc0.0<1>:d   r49.0<2;1,0>:uw                  {$6.dst}
        send.ugm (8|M0)          r25      r64     null:0  0x0            0x04100B80           {A@2,$7} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r68.1<2>:ud   r58.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,$3.src}
        shl (8|M0)               r40.0<1>:d    r40.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r38.0<1>:d    acc2.0<1;1,0>:d   16:w
        add (8|M0)               r50.0<1>:f    r75.0<1;1,0>:f    0.0:f               {Compacted}
        mov (8|M0)               r68.0<2>:d    r32.0<1;1,0>:d
        mov (8|M0)               r51.0<1>:d    r17.0<2;1,0>:uw                  {$8.dst}
        send.ugm (8|M0)          r28      r68     null:0  0x0            0x04100B80           {A@2,$11} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r60.1<2>:ud   r59.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   16:w
        add (8|M0)               r42.0<1>:f    r38.0<1;1,0>:f    0.0:f               {Compacted}
        add (8|M0)               r44.0<1>:f    r40.0<1;1,0>:f    -r50.0<1;1,0>:f  {Compacted,F@2}
        mov (8|M0)               r60.0<2>:d    r34.0<1;1,0>:d
        mov (8|M0)               r46.0<1>:d    r19.0<2;1,0>:uw                  {$9.dst}
        send.ugm (8|M0)          r30      r60     null:0  0x0            0x04100B80           {A@2,$1} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r64.1<2>:ud   r56.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,$7.src}
        shl (8|M0)               r51.0<1>:d    r51.0<1;1,0>:d    16:w               {Compacted}
        add (8|M0)               r53.0<1>:f    r6.0<1;1,0>:f     -r42.0<1;1,0>:f  {Compacted,F@2}
        sync.nop                             null                             {Compacted,$12.src}
        mad (8|M0)               r66.0<1>:f    r50.0<1;0>:f      r44.0<1;0>:f      r101.6<0>:f      {Compacted,F@2}
        mov (8|M0)               r64.0<2>:d    r36.0<1;1,0>:d
        mov (8|M0)               r47.0<1>:d    r21.0<2;1,0>:uw                  {$10.dst}
        send.ugm (8|M0)          r32      r64     null:0  0x0            0x04100B80           {A@2,$2} // wr:2+0, rd:1; load.ugm.d16u32.a64
        shl (8|M0)               r46.0<1>:d    r46.0<1;1,0>:d    16:w               {Compacted}
        sync.nop                             null                             {Compacted,$13.src}
        mad (8|M0)               r62.0<1>:f    r42.0<1;0>:f      r53.0<1;0>:f      r101.6<0>:f      {Compacted,F@2}
        add (8|M0)               r17.0<1>:f    r51.0<1;1,0>:f    -r66.0<1;1,0>:f  {Compacted,F@2}
        mov (8|M0)               r54.0<1>:d    r13.0<2;1,0>:uw                  {$12.dst}
        shl (8|M0)               r47.0<1>:d    r47.0<1;1,0>:d    16:w               {Compacted,I@3}
        add (8|M0)               r49.0<1>:f    r46.0<1;1,0>:f    -r62.0<1;1,0>:f  {Compacted,A@2}
        mad (8|M0)               acc2.0<1>:f   r66.0<1;0>:f      r17.0<1;0>:f      r101.5<0>:f      {Compacted,F@2}
        mov (8|M0)               r21.0<1>:d    r12.0<2;1,0>:uw                  {$13.dst}
        shl (8|M0)               r54.0<1>:d    r54.0<1;1,0>:d    16:w               {Compacted,I@3}
        mad (8|M0)               r63.0<1>:f    r62.0<1;0>:f      r49.0<1;0>:f      r101.5<0>:f      {Compacted,F@2}
        add (8|M0)               r57.0<1>:f    r47.0<1;1,0>:f    -acc2.0<1;1,0>:f {I@3}
        mov (8|M0)               r13.0<1>:d    r2.0<2;1,0>:uw                   {$14.dst}
        shl (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    16:w               {Compacted,I@3}
        add (8|M0)               r72.0<1>:f    r54.0<1;1,0>:f    -r63.0<1;1,0>:f  {Compacted,A@2}
        mad (8|M0)               r55.0<1>:f    acc2.0<1;0>:f     r57.0<1;0>:f      r101.4<0>:f      {Compacted,F@2}
        mov (8|M0)               r58.0<1>:d    r14.0<2;1,0>:uw                  {$15.dst}
        shl (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    16:w               {Compacted,I@3}
        mad (8|M0)               r67.0<1>:f    r63.0<1;0>:f      r72.0<1;0>:f      r101.4<0>:f      {Compacted,F@2}
        add (8|M0)               r12.0<1>:f    r21.0<1;1,0>:f    -r55.0<1;1,0>:f  {Compacted,A@2}
        mov (8|M0)               r59.0<1>:d    r24.0<2;1,0>:uw                  {$0.dst}
        shl (8|M0)               r58.0<1>:d    r58.0<1;1,0>:d    16:w               {Compacted,I@3}
        add (8|M0)               r73.0<1>:f    r13.0<1;1,0>:f    -r67.0<1;1,0>:f  {Compacted,A@2}
        mad (8|M0)               r2.0<1>:f     r55.0<1;0>:f      r12.0<1;0>:f      r101.1<0>:f      {Compacted,F@2}
        sync.nop                             null                             {Compacted,$1.src}
        mov (8|M0)               r61.0<1>:d    r26.0<2;1,0>:uw                  {$3.dst}
        shl (8|M0)               r59.0<1>:d    r59.0<1;1,0>:d    16:w               {Compacted,I@3}
        mad (8|M0)               r34.0<1>:f    r67.0<1;0>:f      r73.0<1;0>:f      r101.1<0>:f      {Compacted,F@2}
        add (8|M0)               r60.0<1>:f    r58.0<1;1,0>:f    -r2.0<1;1,0>:f   {Compacted,A@2}
        mov (8|M0)               r36.0<1>:d    r29.0<2;1,0>:uw                  {$4.dst}
        shl (8|M0)               r61.0<1>:d    r61.0<1;1,0>:d    16:w               {Compacted,I@3}
        sync.nop                             null                             {Compacted,$11.src}
        add (8|M0)               r68.0<1>:f    r59.0<1;1,0>:f    -r34.0<1;1,0>:f  {Compacted,A@2}
        mad (8|M0)               r14.0<1>:f    r2.0<1;0>:f       r60.0<1;0>:f      r101.0<0>:f      {Compacted,F@2}
        mov (8|M0)               r24.0<1>:d    r31.0<2;1,0>:uw                  {$7.dst}
        shl (8|M0)               r36.0<1>:d    r36.0<1;1,0>:d    16:w               {Compacted,I@3}
        sync.nop                             null                             {Compacted,$4.src}
        mad (8|M0)               r70.0<1>:f    r34.0<1;0>:f      r68.0<1;0>:f      r101.0<0>:f      {Compacted,F@2}
        add (8|M0)               r56.0<1>:f    r61.0<1;1,0>:f    -r14.0<1;1,0>:f  {Compacted,A@2}
        mov (8|M0)               r26.0<1>:d    r33.0<2;1,0>:uw                  {$11.dst}
        shl (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    16:w               {Compacted,I@3}
        sync.nop                             null                             {Compacted,$2.src}
        add (8|M0)               r64.0<1>:f    r36.0<1;1,0>:f    -r70.0<1;1,0>:f  {Compacted,A@2}
        mad (8|M0)               r71.0<1>:f    r14.0<1;0>:f      r56.0<1;0>:f      r101.3<0>:f      {Compacted,F@2}
        mov (8|M0)               r29.0<1>:d    r35.0<2;1,0>:uw                  {$1.dst}
        shl (8|M0)               r26.0<1>:d    r26.0<1;1,0>:d    16:w               {Compacted,I@3}
        mad (8|M0)               r78.0<1>:f    r70.0<1;0>:f      r64.0<1;0>:f      r101.3<0>:f      {Compacted,F@2}
        add (8|M0)               r65.0<1>:f    r24.0<1;1,0>:f    -r71.0<1;1,0>:f  {Compacted,A@2}
        mov (8|M0)               r31.0<1>:d    r37.0<2;1,0>:uw                  {$2.dst}
        shl (8|M0)               r29.0<1>:d    r29.0<1;1,0>:d    16:w               {Compacted,I@3}
        add (8|M0)               r69.0<1>:f    r26.0<1;1,0>:f    -r78.0<1;1,0>:f  {Compacted,A@2}
        mad (8|M0)               r76.0<1>:f    r71.0<1;0>:f      r65.0<1;0>:f      r101.2<0>:f      {Compacted,F@2}
        mov (8|M0)               r33.0<1>:d    r39.0<2;1,0>:uw                  {$5.dst}
        shl (8|M0)               r31.0<1>:d    r31.0<1;1,0>:d    16:w               {Compacted,I@3}
        mad (8|M0)               r77.0<1>:f    r78.0<1;0>:f      r69.0<1;0>:f      r101.2<0>:f      {Compacted,F@2}
        add (8|M0)               r80.0<1>:f    r29.0<1;1,0>:f    -r76.0<1;1,0>:f  {Compacted,A@2}
        mov (8|M0)               r35.0<1>:d    r45.0<2;1,0>:uw                  {$6.dst}
        shl (8|M0)               r33.0<1>:d    r33.0<1;1,0>:d    16:w               {Compacted,I@3}
        add (8|M0)               r81.0<1>:f    r31.0<1;1,0>:f    -r77.0<1;1,0>:f  {Compacted,A@2}
        mad (8|M0)               r79.0<1>:f    r76.0<1;0>:f      r80.0<1;0>:f      r74.0<0>:f       {Compacted,F@2}
        add (8|M0)               acc0.0<1>:f   r75.0<1;1,0>:f    -r50.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r37.0<1>:d    r43.0<2;1,0>:uw                  {$8.dst}
        shl (8|M0)               r35.0<1>:d    r35.0<1;1,0>:d    16:w               {Compacted,I@3}
        mad (8|M0)               r82.0<1>:f    r77.0<1;0>:f      r81.0<1;0>:f      r74.0<0>:f       {Compacted,F@3}
        add (8|M0)               r84.0<1>:f    r33.0<1;1,0>:f    -r79.0<1;1,0>:f  {Compacted,A@3}
        add (8|M0)               acc3.0<1>:f   r38.0<1;1,0>:f    -r42.0<1;1,0>:f  {Compacted}
        add (8|M0)               acc1.0<1>:f   r40.0<1;1,0>:f    -r66.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r39.0<1>:d    r52.0<2;1,0>:uw                  {$9.dst}
        mad (8|M0)               r88.0<1>:f    r5.1<0;0>:f       acc0.0<1;0>:f     r75.0<1>:f       {Compacted}
        shl (8|M0)               r37.0<1>:d    r37.0<1;1,0>:d    16:w               {Compacted,I@3}
        add (8|M0)               r85.0<1>:f    r35.0<1;1,0>:f    -r82.0<1;1,0>:f  {Compacted,A@3}
        mad (8|M0)               r83.0<1>:f    r79.0<1;0>:f      r84.0<1;0>:f      r27.0<0>:f       {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   r6.0<1;1,0>:f     -r62.0<1;1,0>:f  {Compacted}
        add (8|M0)               r95.0<1>:f    r51.0<1;1,0>:f    -acc2.0<1;1,0>:f
        mov (8|M0)               r74.0<1>:d    r8.0<2;1,0>:uw                   {$10.dst}
        mad (8|M0)               r50.0<1>:f    r5.1<0;0>:f       acc3.0<1;0>:f     r38.0<1>:f       {Compacted}
        shl (8|M0)               r39.0<1>:d    r39.0<1;1,0>:d    16:w               {Compacted,I@3}
        mad (8|M0)               r90.0<1>:f    r88.0<1;0>:f      acc1.0<1;0>:f     r44.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r87.0<1>:f    r82.0<1;0>:f      r85.0<1;0>:f      r27.0<0>:f       {Compacted,F@6}
        add (8|M0)               r45.0<1>:f    r37.0<1;1,0>:f    -r83.0<1;1,0>:f  {Compacted,A@3}
        mov (8|M0)               r52.0<1>:d    r22.0<2;1,0>:uw                  {$12.dst}
        add (8|M0)               acc1.0<1>:f   r46.0<1;1,0>:f    -r63.0<1;1,0>:f  {Compacted}
        shl (8|M0)               r74.0<1>:d    r74.0<1;1,0>:d    16:w               {Compacted,I@3}
        mad (8|M0)               acc0.0<1>:f   r50.0<1;0>:f      acc0.0<1;0>:f     r53.0<1>:f       {Compacted,F@5}
        mad (8|M0)               acc2.0<1>:f   r90.0<1;0>:f      r95.0<1;0>:f      r17.0<1>:f       {Compacted,F@5}
        add (8|M0)               r96.0<1>:f    r39.0<1;1,0>:f    -r87.0<1;1,0>:f  {Compacted,A@3}
        mad (8|M0)               r43.0<1>:f    r83.0<1;0>:f      r45.0<1;0>:f      r27.1<0>:f       {Compacted,F@5}
        add (8|M0)               acc3.0<1>:f   r47.0<1;1,0>:f    -r55.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r40.0<1>:d    r41.0<2;1,0>:uw                  {$13.dst}
        add (8|M0)               r62.0<1>:f    r54.0<1;1,0>:f    -r67.0<1;1,0>:f  {Compacted}
        add (8|M0)               r51.0<1>:f    r21.0<1;1,0>:f    -r2.0<1;1,0>:f   {Compacted}
        shl (8|M0)               r52.0<1>:d    r52.0<1;1,0>:d    16:w               {Compacted,I@3}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r49.0<1>:f
        mad (8|M0)               r8.0<1>:f     r87.0<1;0>:f      r96.0<1;0>:f      r27.1<0>:f       {Compacted,F@6}
        add (8|M0)               r92.0<1>:f    r74.0<1;1,0>:f    -r43.0<1;1,0>:f  {Compacted,A@3}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     acc3.0<1;0>:f     r57.0<1>:f
        mov (8|M0)               r6.0<1>:d     r15.0<2;1,0>:uw                  {$15.dst}
        add (8|M0)               acc3.0<1>:f   r13.0<1;1,0>:f    -r34.0<1;1,0>:f  {Compacted}
        add (8|M0)               acc1.0<1>:f   r58.0<1;1,0>:f    -r14.0<1;1,0>:f  {Compacted}
        shl (8|M0)               r40.0<1>:d    r40.0<1;1,0>:d    16:w               {Compacted,I@3}
        mad (8|M0)               r46.0<1>:f    acc0.0<1;0>:f     r62.0<1;0>:f      r72.0<1>:f       {F@7}
        add (8|M0)               r89.0<1>:f    r52.0<1;1,0>:f    -r8.0<1;1,0>:f   {Compacted,A@3}
        mad (8|M0)               r38.0<1>:f    r43.0<1;0>:f      r92.0<1;0>:f      r18.0<0>:f       {Compacted,F@6}
        mad (8|M0)               acc0.0<1>:f   acc2.0<1;0>:f     r51.0<1;0>:f      r12.0<1>:f
        mov (8|M0)               r44.0<1>:d    r10.0<2;1,0>:uw                  {$3.dst}
        add (8|M0)               r22.0<1>:f    r59.0<1;1,0>:f    -r70.0<1;1,0>:f  {Compacted}
        shl (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     16:w               {Compacted,I@3}
        mad (8|M0)               r41.0<1>:f    r8.0<1;0>:f       r89.0<1;0>:f      r18.0<0>:f       {Compacted,F@4}
        add (8|M0)               r17.0<1>:f    r40.0<1;1,0>:f    -r38.0<1;1,0>:f  {Compacted,A@3}
        mad (8|M0)               acc1.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r60.0<1>:f
        add (8|M0)               acc2.0<1>:f   r61.0<1;1,0>:f    -r71.0<1;1,0>:f  {Compacted}
        mad (8|M0)               acc0.0<1>:f   r46.0<1;0>:f      acc3.0<1;0>:f     r73.0<1>:f       {Compacted}
        mov (8|M0)               r2.0<1>:d     r23.0<2;1,0>:uw                  {$4.dst}
        add (8|M0)               r27.0<1>:f    r36.0<1;1,0>:f    -r78.0<1;1,0>:f  {Compacted}
        shl (8|M0)               r44.0<1>:d    r44.0<1;1,0>:d    16:w               {Compacted,I@3}
        add (8|M0)               r49.0<1>:f    r6.0<1;1,0>:f     -r41.0<1;1,0>:f  {Compacted,A@3}
        mad (8|M0)               r15.0<1>:f    r38.0<1;0>:f      r17.0<1;0>:f      r11.0<0>:f       {Compacted,F@6}
        mad (8|M0)               acc2.0<1>:f   acc1.0<1;0>:f     acc2.0<1;0>:f     r56.0<1>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r68.0<1>:f
        add (8|M0)               acc3.0<1>:f   r24.0<1;1,0>:f    -r76.0<1;1,0>:f  {Compacted}
        add (8|M0)               r54.0<1>:f    r29.0<1;1,0>:f    -r79.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r12.0<1>:d    r25.0<2;1,0>:uw                  {$7.dst}
        add (8|M0)               r50.0<1>:f    r26.0<1;1,0>:f    -r77.0<1;1,0>:f  {Compacted}
        shl (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     16:w               {Compacted,I@3}
        mad (8|M0)               r19.0<1>:f    r41.0<1;0>:f      r49.0<1;0>:f      r11.0<0>:f       {Compacted,F@7}
        add (8|M0)               r53.0<1>:f    r44.0<1;1,0>:f    -r15.0<1;1,0>:f  {Compacted,A@3}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r27.0<1;0>:f      r64.0<1>:f
        mad (8|M0)               acc3.0<1>:f   acc2.0<1;0>:f     acc3.0<1;0>:f     r65.0<1>:f
        mov (8|M0)               r42.0<1>:d    r28.0<2;1,0>:uw                  {$11.dst}
        add (8|M0)               acc1.0<1>:f   r31.0<1;1,0>:f    -r82.0<1;1,0>:f  {Compacted}
        add (8|M0)               r62.0<1>:f    r33.0<1;1,0>:f    -r83.0<1;1,0>:f  {Compacted}
        shl (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    16:w               {Compacted,I@3}
        add (8|M0)               r57.0<1>:f    r2.0<1;1,0>:f     -r19.0<1;1,0>:f  {Compacted,A@3}
        mad (8|M0)               acc2.0<1>:f   r15.0<1;0>:f      r53.0<1;0>:f      r11.1<0>:f       {Compacted,F@6}
        mad (8|M0)               r22.0<1>:f    acc0.0<1;0>:f     r50.0<1;0>:f      r69.0<1>:f
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r54.0<1;0>:f      r80.0<1>:f
        add (8|M0)               r63.0<1>:f    r35.0<1;1,0>:f    -r87.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r10.0<1>:d    r30.0<2;1,0>:uw                  {$1.dst}
        shl (8|M0)               r42.0<1>:d    r42.0<1;1,0>:d    16:w               {Compacted,I@3}
        mad (8|M0)               acc0.0<1>:f   r19.0<1;0>:f      r57.0<1;0>:f      r11.1<0>:f       {Compacted,F@5}
        add (8|M0)               r21.0<1>:f    r12.0<1;1,0>:f    -acc2.0<1;1,0>:f {I@3}
        mad (8|M0)               acc1.0<1>:f   r22.0<1;0>:f      acc1.0<1;0>:f     r81.0<1>:f       {Compacted,F@5}
        mad (8|M0)               r26.0<1>:f    acc3.0<1;0>:f     r62.0<1;0>:f      r84.0<1>:f
        add (8|M0)               r30.0<1>:f    r37.0<1;1,0>:f    -r43.0<1;1,0>:f  {Compacted,I@2}
        mov (8|M0)               r14.0<1>:d    r32.0<2;1,0>:uw                  {$2.dst}
        add (8|M0)               r46.0<1>:f    r39.0<1;1,0>:f    -r8.0<1;1,0>:f   {Compacted}
        add (8|M0)               r47.0<1>:f    r74.0<1;1,0>:f    -r38.0<1;1,0>:f  {Compacted}
        shl (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    16:w               {Compacted}
        add (8|M0)               r25.0<1>:f    r42.0<1;1,0>:f    -acc0.0<1;1,0>:f {I@3}
        mad (8|M0)               acc3.0<1>:f   acc2.0<1;0>:f     r21.0<1;0>:f      r11.2<0>:f       {Compacted,F@7}
        mad (8|M0)               r29.0<1>:f    acc1.0<1;0>:f     r63.0<1;0>:f      r85.0<1>:f
        mad (8|M0)               r31.0<1>:f    r26.0<1;0>:f      r30.0<1;0>:f      r45.0<1>:f       {Compacted,F@6}
        add (8|M0)               r35.0<1>:f    r52.0<1;1,0>:f    -r41.0<1;1,0>:f  {Compacted}
        add (8|M0)               r43.0<1>:f    r40.0<1;1,0>:f    -r15.0<1;1,0>:f  {Compacted}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    16:w               {Compacted,I@2}
        mad (8|M0)               acc1.0<1>:f   acc0.0<1;0>:f     r25.0<1;0>:f      r11.2<0>:f       {Compacted,F@6}
        add (8|M0)               r28.0<1>:f    r10.0<1;1,0>:f    -acc3.0<1;1,0>:f {I@2}
        mad (8|M0)               r24.0<1>:f    r29.0<1;0>:f      r46.0<1;0>:f      r96.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r33.0<1>:f    r31.0<1;0>:f      r47.0<1;0>:f      r92.0<1>:f       {Compacted,F@6}
        add (8|M0)               r38.0<1>:f    r44.0<1;1,0>:f    -acc2.0<1;1,0>:f
        add (8|M0)               r30.0<1>:f    r6.0<1;1,0>:f     -r19.0<1;1,0>:f  {Compacted}
        add (8|M0)               r32.0<1>:f    r14.0<1;1,0>:f    -acc1.0<1;1,0>:f {I@1}
        mad (8|M0)               r22.0<1>:f    acc3.0<1;0>:f     r28.0<1;0>:f      r11.3<0>:f       {Compacted,F@6}
        mad (8|M0)               r23.0<1>:f    r24.0<1;0>:f      r35.0<1;0>:f      r89.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r26.0<1>:f    r33.0<1;0>:f      r43.0<1;0>:f      r17.0<1>:f       {Compacted,F@6}
        add (8|M0)               r15.0<1>:f    r12.0<1;1,0>:f    -acc3.0<1;1,0>:f
        add (8|M0)               r31.0<1>:f    r2.0<1;1,0>:f     -acc0.0<1;1,0>:f
        mad (8|M0)               acc3.0<1>:f   acc1.0<1;0>:f     r32.0<1;0>:f      r11.3<0>:f       {Compacted,F@6}
        add (8|M0)               r36.0<1>:f    r22.0<1;1,0>:f    0.0:f               {Compacted,F@6}
        mad (8|M0)               r8.0<1>:f     r23.0<1;0>:f      r30.0<1;0>:f      r49.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r29.0<1>:f    r26.0<1;0>:f      r38.0<1;0>:f      r53.0<1>:f       {Compacted,F@6}
        add (8|M0)               r35.0<1>:f    r42.0<1;1,0>:f    -acc1.0<1;1,0>:f
        add (8|M0)               r6.0<1>:f     r10.0<1;1,0>:f    -r22.0<1;1,0>:f  {Compacted}
        addc (8|M0)              r13.0<1>:ud   r7.0<1;1,0>:ud    0x620:ud              {AccWrEn,Compacted,A@2}
        add (8|M0)               r39.0<1>:f    r14.0<1;1,0>:f    -acc3.0<1;1,0>:f
        mad (8|M0)               r11.0<1>:f    r8.0<1;0>:f       r31.0<1;0>:f      r57.0<1>:f       {Compacted}
        mad (8|M0)               r24.0<1>:f    r29.0<1;0>:f      r15.0<1;0>:f      r21.0<1>:f       {Compacted}
        add (8|M0)               r50.0<1>:f    acc3.0<1;1,0>:f   -r36.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r22.0<1>:f    r22.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,F@6}
        mad (8|M0)               r17.0<1>:f    r11.0<1;0>:f      r35.0<1;0>:f      r25.0<1>:f       {Compacted,F@4}
        mad (8|M0)               r14.0<1>:f    r24.0<1;0>:f      r6.0<1;0>:f       r28.0<1>:f       {Compacted,F@4}
        mad (8|M0)               r37.0<1>:f    r36.0<1;0>:f      r50.0<1;0>:f      r101.6<0>:f      {Compacted,F@4}
        addc (8|M0)              r11.0<1>:ud   r7.0<1;1,0>:ud    0x630:ud              {AccWrEn,Compacted,F@3}
        mul (8|M0)               acc3.0<1>:f   r50.0<1;1,0>:f    r50.0<1;1,0>:f   {Compacted}
        add (8|M0)               r18.1<2>:ud   r10.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,I@2}
        mad (8|M0)               r23.0<1>:f    r17.0<1;0>:f      r39.0<1;0>:f      r32.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r14.0<1;0>:f      r22.0<1;0>:f      r5.1<0>:f        {Compacted,F@4}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mul (8|M0)               r50.0<1>:f    acc3.0<1;1,0>:f   0.5:f               {Compacted}
        mov (8|M0)               r18.0<2>:d    r13.0<1;1,0>:d
        addc (8|M0)              r15.0<1>:ud   r7.0<1;1,0>:ud    0x640:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r14      r18     null:0  0x0            0x04100B80           {A@2,$5} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               acc3.0<1>:f   r23.0<1;0>:f      r50.0<1;0>:f      r5.2<0>:f        {Compacted,F@2}
        mov (8|M0)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r21.0<1>:ud   r7.0<1;1,0>:ud    0x650:ud              {AccWrEn,Compacted}
        add (8|M0)               r22.1<2>:ud   r6.0<1;1,0>:ud    r9.0<1;1,0>:ud   {Compacted,F@1}
        add (8|M0)               r12.0<1>:f    acc2.0<1;1,0>:f   acc3.0<1;1,0>:f
        add (8|M0)               r24.1<2>:ud   r17.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,I@3}
        mov (8|M0)               r22.0<2>:d    r11.0<1;1,0>:d
        mov (8|M0)               r2.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r24.0<2>:d    r15.0<1;1,0>:d
        addc (8|M0)              r8.0<1>:ud    r7.0<1;1,0>:ud    0x660:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r10      r22     null:0  0x0            0x04100B80           {A@4,$6} // wr:2+0, rd:1; load.ugm.d16u32.a64
        send.ugm (8|M0)          r13      r24     null:0  0x0            0x04100B80           {A@2,$7} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r27.0<1>:ud   r7.0<1;1,0>:ud    0x670:ud              {AccWrEn,Compacted}
        add (8|M0)               r18.1<2>:ud   r2.0<1;1,0>:ud    r9.0<1;1,0>:ud   {Compacted,$5.src}
        add (8|M0)               r28.1<2>:ud   r26.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,I@3}
        mov (8|M0)               r18.0<2>:d    r21.0<1;1,0>:d
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r28.0<2>:d    r8.0<1;1,0>:d
        addc (8|M0)              r11.0<1>:ud   r7.0<1;1,0>:ud    0x680:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r15      r18     null:0  0x0            0x04100B80           {A@4,$8} // wr:2+0, rd:1; load.ugm.d16u32.a64
        send.ugm (8|M0)          r17      r28     null:0  0x0            0x04100B80           {A@2,$9} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               r30.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r22.0<1>:ud   r7.0<1;1,0>:ud    0x690:ud              {AccWrEn,Compacted,$6.src}
        add (8|M0)               r24.1<2>:ud   r6.0<1;1,0>:ud    r9.0<1;1,0>:ud   {Compacted,$7.src}
        add (8|M0)               r32.1<2>:ud   r30.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,I@3}
        mov (8|M0)               r24.0<2>:d    r27.0<1;1,0>:d
        mov (8|M0)               r2.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r32.0<2>:d    r11.0<1;1,0>:d
        addc (8|M0)              r21.0<1>:ud   r7.0<1;1,0>:ud    0x6A0:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r8       r24     null:0  0x0            0x04100B80           {A@4,$10} // wr:2+0, rd:1; load.ugm.d16u32.a64
        send.ugm (8|M0)          r23      r32     null:0  0x0            0x04100B80           {A@2,$11} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r18.0<1>:ud   r7.0<1;1,0>:ud    0x6B0:ud              {AccWrEn,Compacted,$8.src}
        add (8|M0)               r28.1<2>:ud   r2.0<1;1,0>:ud    r9.0<1;1,0>:ud   {Compacted,$9.src}
        add (8|M0)               r34.1<2>:ud   r26.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,I@3}
        mov (8|M0)               r28.0<2>:d    r22.0<1;1,0>:d
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r34.0<2>:d    r21.0<1;1,0>:d
        addc (8|M0)              r19.0<1>:ud   r7.0<1;1,0>:ud    0x6C0:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r11      r28     null:0  0x0            0x04100B80           {A@4,$12} // wr:2+0, rd:1; load.ugm.d16u32.a64
        send.ugm (8|M0)          r27      r34     null:0  0x0            0x04100B80           {A@2,$13} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               r30.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r24.0<1>:ud   r7.0<1;1,0>:ud    0x6D0:ud              {AccWrEn,Compacted,$10.src}
        add (8|M0)               r32.1<2>:ud   r6.0<1;1,0>:ud    r9.0<1;1,0>:ud   {Compacted,$11.src}
        add (8|M0)               r38.1<2>:ud   r30.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,I@3}
        mov (8|M0)               r32.0<2>:d    r18.0<1;1,0>:d
        mov (8|M0)               r2.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r38.0<2>:d    r19.0<1;1,0>:d
        addc (8|M0)              r22.0<1>:ud   r7.0<1;1,0>:ud    0x6E0:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r21      r32     null:0  0x0            0x04100B80           {A@4,$15} // wr:2+0, rd:1; load.ugm.d16u32.a64
        send.ugm (8|M0)          r25      r38     null:0  0x0            0x04100B80           {A@2,$3} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r28.1<2>:ud   r2.0<1;1,0>:ud    r9.0<1;1,0>:ud   {Compacted,$12.src}
        addc (8|M0)              r6.0<1>:ud    r7.0<1;1,0>:ud    0x6F0:ud              {AccWrEn,Compacted}
        mov (8|M0)               r28.0<2>:d    r24.0<1;1,0>:d
        sync.nop                             null                             {Compacted,$13.src}
        add (8|M0)               r34.1<2>:ud   r26.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,I@4}
        mov (8|M0)               r34.0<2>:d    r22.0<1;1,0>:d
        send.ugm (8|M0)          r18      r28     null:0  0x0            0x04100B80           {A@3,$4} // wr:2+0, rd:1; load.ugm.d16u32.a64
        send.ugm (8|M0)          r30      r34     null:0  0x0            0x04100B80           {A@1,$14} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               r19.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               acc0.0<1>:d   r48.0<2;1,0>:uw                  {$0.dst}
        add (8|M0)               r40.1<2>:ud   r19.0<1;1,0>:ud   r9.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r40.0<2>:d    r6.0<1;1,0>:d
        sync.nop                             null                             {Compacted,$5.dst}
        mov (8|M0)               acc2.0<1>:d   r14.0<2;1,0>:uw                  {F@1}
        send.ugm (8|M0)          r31      r40     null:0  0x0            0x04100B80           {A@2,$0} // wr:2+0, rd:1; load.ugm.d16u32.a64
        shl (8|M0)               r32.0<1>:d    acc0.0<1;1,0>:d   16:w               {$15.src}
        mov (8|M0)               r24.0<1>:d    r20.0<2;1,0>:uw                  {$14.dst}
        shl (8|M0)               r2.0<1>:d     acc2.0<1;1,0>:d   16:w
        add (8|M0)               r26.0<1>:f    r32.0<1;1,0>:f    0.0:f               {Compacted,I@3}
        mov (8|M0)               acc0.0<1>:d   r10.0<2;1,0>:uw                  {$6.dst}
        mov (8|M0)               r22.0<1>:d    r13.0<2;1,0>:uw                  {$7.dst}
        shl (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    16:w               {Compacted,I@4}
        sync.nop                             null                             {Compacted,$4.src}
        add (8|M0)               r28.0<1>:f    r2.0<1;1,0>:f     -r26.0<1;1,0>:f  {Compacted,A@1}
        shl (8|M0)               r7.0<1>:d     acc0.0<1;1,0>:d   16:w
        shl (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    16:w               {Compacted,I@3}
        add (8|M0)               r19.0<1>:f    r24.0<1;1,0>:f    0.0:f               {Compacted,I@3}
        mad (8|M0)               r6.0<1>:f     r26.0<1;0>:f      r28.0<1;0>:f      r101.6<0>:f      {Compacted,F@2}
        mov (8|M0)               r14.0<1>:d    r15.0<2;1,0>:uw                  {$8.dst}
        mov (8|M0)               r29.0<1>:d    r17.0<2;1,0>:uw                  {$9.dst}
        add (8|M0)               r9.0<1>:f     r7.0<1;1,0>:f     -r19.0<1;1,0>:f  {Compacted,A@2}
        add (8|M0)               r20.0<1>:f    r22.0<1;1,0>:f    -r6.0<1;1,0>:f   {Compacted,A@2}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    16:w               {Compacted,I@2}
        shl (8|M0)               r29.0<1>:d    r29.0<1;1,0>:d    16:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$14.src}
        mad (8|M0)               r34.0<1>:f    r19.0<1;0>:f      r9.0<1;0>:f       r101.6<0>:f      {Compacted,F@2}
        mad (8|M0)               r10.0<1>:f    r6.0<1;0>:f       r20.0<1;0>:f      r101.5<0>:f      {Compacted,F@2}
        mov (8|M0)               r33.0<1>:d    r8.0<2;1,0>:uw                   {$10.dst}
        mov (8|M0)               r35.0<1>:d    r23.0<2;1,0>:uw                  {$11.dst}
        add (8|M0)               r13.0<1>:f    r14.0<1;1,0>:f    -r34.0<1;1,0>:f  {Compacted,A@2}
        add (8|M0)               r36.0<1>:f    r29.0<1;1,0>:f    -r10.0<1;1,0>:f  {Compacted,A@2}
        shl (8|M0)               r33.0<1>:d    r33.0<1;1,0>:d    16:w               {Compacted,I@2}
        shl (8|M0)               r35.0<1>:d    r35.0<1;1,0>:d    16:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$3.src}
        mad (8|M0)               r38.0<1>:f    r34.0<1;0>:f      r13.0<1;0>:f      r101.5<0>:f      {Compacted,F@2}
        mad (8|M0)               r15.0<1>:f    r10.0<1;0>:f      r36.0<1;0>:f      r101.4<0>:f      {Compacted,F@2}
        mov (8|M0)               r39.0<1>:d    r11.0<2;1,0>:uw                  {$12.dst}
        sync.nop                             null                             {Compacted,$0.src}
        mov (8|M0)               r41.0<1>:d    r27.0<2;1,0>:uw                  {$13.dst}
        add (8|M0)               r17.0<1>:f    r33.0<1;1,0>:f    -r38.0<1;1,0>:f  {Compacted,A@2}
        add (8|M0)               r40.0<1>:f    r35.0<1;1,0>:f    -r15.0<1;1,0>:f  {Compacted,A@2}
        shl (8|M0)               r39.0<1>:d    r39.0<1;1,0>:d    16:w               {Compacted,I@2}
        shl (8|M0)               r41.0<1>:d    r41.0<1;1,0>:d    16:w               {Compacted,I@2}
        mad (8|M0)               r42.0<1>:f    r38.0<1;0>:f      r17.0<1;0>:f      r101.4<0>:f      {Compacted,F@2}
        mad (8|M0)               r43.0<1>:f    r15.0<1;0>:f      r40.0<1;0>:f      r101.1<0>:f      {Compacted,F@2}
        mov (8|M0)               r8.0<1>:d     r21.0<2;1,0>:uw                  {$15.dst}
        mov (8|M0)               r23.0<1>:d    r25.0<2;1,0>:uw                  {$3.dst}
        add (8|M0)               r44.0<1>:f    r39.0<1;1,0>:f    -r42.0<1;1,0>:f  {Compacted,A@2}
        add (8|M0)               r48.0<1>:f    r41.0<1;1,0>:f    -r43.0<1;1,0>:f  {Compacted,A@2}
        add (8|M0)               acc1.0<1>:f   r32.0<1;1,0>:f    -r26.0<1;1,0>:f  {Compacted}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     16:w               {Compacted,I@2}
        shl (8|M0)               r23.0<1>:d    r23.0<1;1,0>:d    16:w               {Compacted,I@2}
        mad (8|M0)               r11.0<1>:f    r42.0<1;0>:f      r44.0<1;0>:f      r101.1<0>:f      {Compacted,F@3}
        mad (8|M0)               r27.0<1>:f    r43.0<1;0>:f      r48.0<1;0>:f      r101.0<0>:f      {Compacted,F@3}
        add (8|M0)               acc3.0<1>:f   r24.0<1;1,0>:f    -r19.0<1;1,0>:f  {Compacted}
        add (8|M0)               acc2.0<1>:f   r2.0<1;1,0>:f     -r6.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc1.0<1>:f   r5.1<0;0>:f       acc1.0<1;0>:f     r32.0<1>:f       {Compacted}
        mov (8|M0)               r21.0<1>:d    r18.0<2;1,0>:uw                  {$4.dst}
        mov (8|M0)               r25.0<1>:d    r30.0<2;1,0>:uw                  {$14.dst}
        add (8|M0)               r49.0<1>:f    r8.0<1;1,0>:f     -r11.0<1;1,0>:f  {Compacted,A@4}
        add (8|M0)               r52.0<1>:f    r23.0<1;1,0>:f    -r27.0<1;1,0>:f  {Compacted,A@3}
        add (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     -r34.0<1;1,0>:f  {Compacted}
        add (8|M0)               r58.0<1>:f    r22.0<1;1,0>:f    -r10.0<1;1,0>:f  {Compacted}
        mad (8|M0)               r26.0<1>:f    r5.1<0;0>:f       acc3.0<1;0>:f     r24.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc1.0<1;0>:f     acc2.0<1;0>:f     r28.0<1>:f
        shl (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    16:w               {Compacted,I@2}
        shl (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    16:w               {Compacted,I@2}
        mad (8|M0)               acc1.0<1>:f   r11.0<1;0>:f      r49.0<1;0>:f      r101.0<0>:f      {Compacted,F@6}
        mad (8|M0)               acc3.0<1>:f   r27.0<1;0>:f      r52.0<1;0>:f      r101.3<0>:f      {Compacted,F@6}
        add (8|M0)               r18.0<1>:f    r14.0<1;1,0>:f    -r38.0<1;1,0>:f  {Compacted}
        add (8|M0)               r30.0<1>:f    r29.0<1;1,0>:f    -r15.0<1;1,0>:f  {Compacted}
        sync.nop                             null                             {Compacted,$0.dst}
        mov (8|M0)               r24.0<1>:d    r31.0<2;1,0>:uw                  {F@6}
        mad (8|M0)               acc0.0<1>:f   r26.0<1;0>:f      acc0.0<1;0>:f     r9.0<1>:f        {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r58.0<1;0>:f      r20.0<1>:f
        add (8|M0)               r32.0<1>:f    r21.0<1;1,0>:f    -acc1.0<1;1,0>:f {I@3}
        add (8|M0)               r28.0<1>:f    r25.0<1;1,0>:f    -acc3.0<1;1,0>:f {I@2}
        add (8|M0)               r34.0<1>:f    r35.0<1;1,0>:f    -r43.0<1;1,0>:f  {Compacted}
        add (8|M0)               r22.0<1>:f    r33.0<1;1,0>:f    -r42.0<1;1,0>:f  {Compacted}
        shl (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    16:w               {Compacted,I@1}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     r18.0<1;0>:f      r13.0<1>:f       {F@7}
        mad (8|M0)               r10.0<1>:f    acc2.0<1;0>:f     r30.0<1;0>:f      r36.0<1>:f       {F@7}
        mad (8|M0)               acc2.0<1>:f   acc1.0<1;0>:f     r32.0<1;0>:f      r101.3<0>:f      {Compacted,F@6}
        mad (8|M0)               acc0.0<1>:f   acc3.0<1;0>:f     r28.0<1;0>:f      r101.2<0>:f      {Compacted,F@6}
        add (8|M0)               r38.0<1>:f    r39.0<1;1,0>:f    -r11.0<1;1,0>:f  {Compacted}
        add (8|M0)               r31.0<1>:f    r41.0<1;1,0>:f    -r27.0<1;1,0>:f  {Compacted}
        mad (8|M0)               r9.0<1>:f     r7.0<1;0>:f       r22.0<1;0>:f      r17.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r14.0<1>:f    r10.0<1;0>:f      r34.0<1;0>:f      r40.0<1>:f       {Compacted,F@6}
        add (8|M0)               r20.0<1>:f    r24.0<1;1,0>:f    -acc2.0<1;1,0>:f {I@1}
        add (8|M0)               r2.0<1>:f     r25.0<1;1,0>:f    -acc0.0<1;1,0>:f
        add (8|M0)               r26.0<1>:f    acc0.0<1;1,0>:f   -r37.0<1;1,0>:f  {Compacted}
        add (8|M0)               r18.0<1>:f    r23.0<1;1,0>:f    -acc3.0<1;1,0>:f
        add (8|M0)               r30.0<1>:f    r8.0<1;1,0>:f     -acc1.0<1;1,0>:f
        mad (8|M0)               r6.0<1>:f     r9.0<1;0>:f       r38.0<1;0>:f      r44.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r13.0<1>:f    r14.0<1;0>:f      r31.0<1;0>:f      r48.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   acc2.0<1;0>:f     r20.0<1;0>:f      r101.2<0>:f      {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   r37.0<1;0>:f      r26.0<1;0>:f      r101.1<0>:f      {Compacted,F@6}
        add (8|M0)               r22.0<1>:f    r21.0<1;1,0>:f    -acc2.0<1;1,0>:f
        mad (8|M0)               r7.0<1>:f     r6.0<1;0>:f       r30.0<1;0>:f      r49.0<1>:f       {Compacted,F@5}
        mad (8|M0)               r10.0<1>:f    r13.0<1;0>:f      r18.0<1;0>:f      r52.0<1>:f       {Compacted,F@5}
        mul (8|M0)               acc0.0<1>:f   r26.0<1;1,0>:f    r26.0<1;1,0>:f   {Compacted}
        add (8|M0)               r11.0<1>:f    acc3.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               r14.0<1>:f    r24.0<1;1,0>:f    -acc3.0<1;1,0>:f
        mad (8|M0)               acc3.0<1>:f   r7.0<1;0>:f       r22.0<1;0>:f      r32.0<1>:f       {Compacted,F@5}
        mad (8|M0)               r9.0<1>:f     r10.0<1;0>:f      r2.0<1;0>:f       r28.0<1>:f       {Compacted,F@5}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   0.2:f
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r11.0<1;0>:f      r101.0<0>:f      {Compacted,F@5}
        mul (8|M0)               acc2.0<1>:f   r11.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted}
(W)     mov (1|M0)               r8.0<1>:f     40.0:f                               {Compacted}
(W)     mov (1|M0)               r8.1<1>:f     0x3EDB6DB7:f
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r14.0<1;0>:f      r20.0<1>:f       {F@7}
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc0.0<1;0>:f     r5.3<0>:f        {Compacted,F@7}
        add (8|M0)               r19.0<1>:f    acc1.0<1;1,0>:f   -r3.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   0x3E2AAAAB:f
        add (8|M0)               acc0.0<1>:f   r12.0<1;1,0>:f    acc0.0<1;1,0>:f
        mad (8|M0)               r7.0<1>:f     r3.0<1;0>:f       r19.0<1;0>:f      r8.1<0>:f        {Compacted,F@3}
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     acc2.0<1;0>:f     r8.0<0>:f
        mul (8|M0)               acc1.0<1>:f   r19.0<1;1,0>:f    r19.0<1;1,0>:f   {Compacted}
(W)     mov (1|M0)               r13.0<1>:f    64.0:f                               {Compacted}
        shl (8|M0)               r9.0<1>:w     r1.0<1;1,0>:w     2:w
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   0x3EDB6DB7:f
        add (8|M0)               r14.0<1>:w    r9.0<1;1,0>:w     8:w               {I@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r13.0<0>:f       {F@3}
        add (8|M0)               r9.0<1>:w     r9.0<1;1,0>:w     40:w
        mov (8|M0)               r12.0<1>:ud   r14.0<1;1,0>:uw                  {I@2}
        add (8|M0)               r10.0<1>:f    r16.0<1;1,0>:f    acc0.0<1;1,0>:f
        mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:uw                   {I@2}
        send.slm (8|M0)          null     r12     r7:1    0x0            0x02000504           {A@2,$5} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r3      r10:1   0x0            0x02000504           {A@1,$6} // wr:1+1, rd:0; store.slm.d32.a32
L14992:
        join (8|M0)                          L15008
L15008:
(W)     send.slm (1|M0)          r2       r93     null:0  0x0            0x0210001F           {$7} // wr:1+0, rd:1; fence.slm.none.group
        sync.nop                             null                             {Compacted,$6.src}
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$1.dst}
(W)     mov (2|M0)               r3.10<1>:ub   r93.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$7.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$8} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
        cmp (8|M0)    (eq)f0.1   null<1>:w     r1.0<1;1,0>:w     0:w
(~f0.1) goto (8|M0)                          L20448                  L20448
L15136:
(W)     mov (1|M0)               r2.0<1>:ud    0x8:uw
(W)     mov (1|M0)               r8.0<1>:ud    0x28:uw
        sync.nop                             null                             {Compacted,$8.src}
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x0210C500           {A@2,$9} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     send.slm (1|M0)          r9       r8      null:0  0x0            0x0210C500           {A@1,$10} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     mov (1|M0)               r104.0<1>:d   -2147483648:d
(W)     mov (1|M0)               r102.1<1>:d   2147483646:d
(W)     mov (1|M0)               r102.2<1>:d   8388608:d
(W)     mov (1|M0)               r102.3<1>:d   8388606:d
(W)     mov (1|M0)               r102.4<1>:d   -2139095041:d
(W)     add (1|M0)               r6.0<1>:f     r3.0<0;1,0>:f     0.0:f               {Compacted,$9.dst}
(W)     mul (1|M0)               r2.0<1>:f     r3.0<0;1,0>:f     r3.0<0;1,0>:f    {Compacted}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     add (1|M0)               r5.1<1>:f     r3.1<0;1,0>:f     -r6.0<0;1,0>:f   {Compacted,F@2}
(W)     mov (1|M0)               r104.1<1>:d   1065353216:d
        sync.nop                             null                             {Compacted,$5.src}
(W)     mad (1|M0)               r7.0<1>:f     r6.0<0;0>:f       r101.6<0;0>:f     r5.1<0>:f        {F@1}
(W)     mul (1|M0)               r8.1<1>:f     r5.1<0;1,0>:f     r5.1<0;1,0>:f    {$10.src}
(W)     add (1|M0)               r5.2<1>:f     r3.2<0;1,0>:f     -r7.0<0;1,0>:f   {F@2}
(W)     mul (1|M0)               r2.1<1>:f     r8.1<0;1,0>:f     0.5:f               {Compacted,F@2}
(W)     mad (1|M0)               r10.0<1>:f    r7.0<0;0>:f       r101.5<0;0>:f     r5.2<0>:f        {F@2}
(W)     mul (1|M0)               r2.2<1>:f     r5.2<0;1,0>:f     r5.2<0;1,0>:f
(W)     add (1|M0)               r5.3<1>:f     r3.3<0;1,0>:f     -r10.0<0;1,0>:f  {Compacted,F@2}
(W)     mul (1|M0)               r6.0<1>:f     r2.0<0;1,0>:f     0.0:f               {Compacted}
(W)     mad (1|M0)               r11.0<1>:f    r10.0<0;0>:f      r101.4<0;0>:f     r5.3<0>:f        {F@2}
(W)     mul (1|M0)               r6.1<1>:f     r2.1<0;1,0>:f     112.0:f               {Compacted}
(W)     add (1|M0)               r5.4<1>:f     r3.4<0;1,0>:f     -r11.0<0;1,0>:f  {F@2}
(W)     mul (1|M0)               r6.2<1>:f     r2.2<0;1,0>:f     0x3EAAAAAB:f
(W)     mad (1|M0)               r14.0<1>:f    r11.0<0;0>:f      r101.1<0;0>:f     r5.4<0>:f        {F@2}
(W)     mul (1|M0)               r6.3<1>:f     r5.3<0;1,0>:f     r5.3<0;1,0>:f
(W)     add (1|M0)               r12.0<1>:f    r3.5<0;1,0>:f     -r14.0<0;1,0>:f  {Compacted,F@2}
(W)     add (1|M0)               r7.0<1>:f     r9.0<0;1,0>:f     r6.0<0;1,0>:f    {Compacted,$10.dst}
(W)     mad (1|M0)               r6.4<1>:f     r14.0<0;0>:f      r101.0<0;0>:f     r12.0<0>:f       {F@2}
(W)     add (1|M0)               r7.1<1>:f     r9.1<0;1,0>:f     r6.1<0;1,0>:f
(W)     mul (1|M0)               r7.4<1>:f     r5.4<0;1,0>:f     r5.4<0;1,0>:f
(W)     mul (1|M0)               r7.2<1>:f     r6.2<0;1,0>:f     224.0:f
(W)     mul (1|M0)               r7.3<1>:f     r6.3<0;1,0>:f     0.25:f               {Compacted}
(W)     add (1|M0)               r8.0<1>:f     r3.6<0;1,0>:f     -r6.4<0;1,0>:f   {F@5}
(W)     mul (1|M0)               r2.1<1>:f     r12.0<0;1,0>:f    r12.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r8.1<1>:f     r7.0<0;1,0>:f     r7.1<0;1,0>:f    {F@6}
(W)     mul (1|M0)               r2.0<1>:f     r7.4<0;1,0>:f     0.2:f               {F@6}
(W)     add (1|M0)               r8.2<1>:f     r9.2<0;1,0>:f     r7.2<0;1,0>:f    {F@6}
(W)     mul (1|M0)               r8.3<1>:f     r7.3<0;1,0>:f     336.0:f               {F@6}
(W)     mad (1|M0)               r2.2<1>:f     r6.4<0;0>:f       r101.3<0;0>:f     r8.0<0>:f        {F@6}
(W)     mul (1|M0)               r5.1<1>:f     r8.0<0;1,0>:f     r8.0<0;1,0>:f    {Compacted}
(W)     mul (1|M0)               r10.1<1>:f    r2.1<0;1,0>:f     0x3E2AAAAB:f               {F@7}
(W)     mul (1|M0)               r10.0<1>:f    r2.0<0;1,0>:f     448.0:f               {Compacted,F@6}
(W)     add (1|M0)               r2.3<1>:f     r8.1<0;1,0>:f     r8.2<0;1,0>:f    {F@6}
(W)     add (1|M0)               r2.4<1>:f     r9.3<0;1,0>:f     r8.3<0;1,0>:f    {F@6}
(W)     add (1|M0)               r5.2<1>:f     r3.7<0;1,0>:f     -r2.2<0;1,0>:f   {F@6}
(W)     mul (1|M0)               r7.0<1>:f     r5.1<0;1,0>:f     0x3E124925:f               {F@6}
(W)     mul (1|M0)               r5.5<1>:f     r10.1<0;1,0>:f    560.0:f               {F@6}
(W)     add (1|M0)               r5.4<1>:f     r9.4<0;1,0>:f     r10.0<0;1,0>:f   {F@6}
(W)     add (1|M0)               r5.3<1>:f     r2.3<0;1,0>:f     r2.4<0;1,0>:f    {F@5}
(W)     mul (1|M0)               r7.1<1>:f     r5.2<0;1,0>:f     r5.2<0;1,0>:f    {F@5}
(W)     mul (1|M0)               r6.2<1>:f     r7.0<0;1,0>:f     672.0:f               {F@5}
(W)     add (1|M0)               r6.1<1>:f     r9.5<0;1,0>:f     r5.5<0;1,0>:f    {F@5}
(W)     add (1|M0)               r6.0<1>:f     r5.3<0;1,0>:f     r5.4<0;1,0>:f    {F@4}
(W)     mul (1|M0)               r6.3<1>:f     r7.1<0;1,0>:f     0.125:f               {F@4}
(W)     add (1|M0)               r8.0<1>:f     r9.6<0;1,0>:f     r6.2<0;1,0>:f    {F@4}
(W)     add (1|M0)               r11.0<1>:f    r6.0<0;1,0>:f     r6.1<0;1,0>:f    {Compacted,F@3}
(W)     mul (1|M0)               r3.0<1>:f     r6.3<0;1,0>:f     784.0:f               {F@3}
(W)     add (1|M0)               r2.0<1>:f     r11.0<0;1,0>:f    r8.0<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r2.1<1>:f     r9.7<0;1,0>:f     r3.0<0;1,0>:f    {F@2}
(W)     mad (1|M0)               r13.0<1>:f    r2.2<0;0>:f       r101.2<0;0>:f     r5.2<0>:f
(W)     add (1|M0)               r101.7<1>:f   r2.0<0;1,0>:f     r2.1<0;1,0>:f    {F@2}
(W)     mov (1|M0)               r7.0<1>:ud    0x0:uw
(W)     shr (1|M0)               r10.0<1>:ud   r101.7<0;1,0>:ud  23:w               {F@1}
(W)     send.slm (1|M0)          null     r7      r13:1   0x0            0x02008504           {A@2,$11} // wr:1+1, rd:0; store.slm.d32x1t.a32
(W)     and (1|M0)               r102.0<1>:d   r10.0<0;1,0>:d    255:w               {Compacted,I@1}
(W)     add (1|M0)               r12.0<1>:d    r102.0<0;1,0>:d   -191:w               {Compacted,I@1}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r12.0<0;1,0>:ud   0xFFFFFF82:ud              {I@1}
(f1.0)  goto (8|M0)                          L16272                  L16272
L16144:
(W)     mul (1|M0)               r5.1<1>:f     r101.7<0;1,0>:f   0x3A924925:f
(W)     mov (1|M0)               r2.0<1>:ud    0xC4600000:ud
(W)     mov (1|M0)               r2.1<1>:ud    0x3A924925:ud
(W)     mad (1|M0)               r5.2<1>:f     r101.7<0;0>:f     r2.0<0;0>:f       r5.1<0>:f        {A@1}
(W)     mad (1|M0)               r8.0<1>:f     r5.1<0;0>:f       r2.1<0;0>:f       r5.2<0>:f        {A@1}
(W)     mad (1|M0)               r8.1<1>:f     r101.7<0;0>:f     r2.0<0;0>:f       r8.0<0>:f        {F@1}
(W)     mad (1|M0)               r102.5<1>:f   r8.0<0;0>:f       r2.1<0;0>:f       r8.1<0>:f        {F@1}
        goto (8|M0)                          L16272                  L17816
L16272:
        join (8|M0)                          L17816
L16288:
(W)     add (1|M0)               r2.0<1>:d     r102.0<0;1,0>:d   -255:w               {Compacted}
(W)     mov (1|M0)               r102.6<1>:f   (abs)r101.7<0;1,0>:f
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r2.0<0;1,0>:ud    0xFFFFFF02:ud              {I@1}
(f0.0)  goto (8|M0)                          L16400                  L16400
L16344:
(W)     add (1|M0)               r2.0<1>:d     r102.6<0;1,0>:d   -1147142144:d               {F@1}
(W)     mov (1|M0)               r103.0<1>:d   r101.7<0;1,0>:d
(W)     asr (1|M0)               r102.7<1>:d   r2.0<0;1,0>:d     23:w               {Compacted,I@2}
        goto (8|M0)                          L16400                  L16792
L16400:
        join (8|M0)                          L16792
L16416:
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r102.6<0;1,0>:ud  0x7F800000:ud
(f1.1)  goto (8|M0)                          L16792                  L17784
L16448:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r102.0<0;1,0>:d   255:w
(f1.0)  goto (8|M0)                          L16792                  L17704
L16480:
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r102.6<0;1,0>:d   0:w
(f0.1)  goto (8|M0)                          L16792                  L17656
L16512:
(W)     and (1|M0)               r2.0<1>:d     r101.7<0;1,0>:d   2139095040:d
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r2.0<0;1,0>:d     0:w               {I@1}
(f0.0)  goto (8|M0)                          L16608                  L16608
L16560:
(W)     mov (1|M0)               r103.1<1>:d   0:w
(W)     mov (1|M0)               r103.2<1>:d   r101.7<0;1,0>:d
        goto (8|M0)                          L16608                  L16704
L16608:
        join (8|M0)                          L16704
L16624:
(W)     mul (1|M0)               r101.7<1>:f   r101.7<0;1,0>:f   0x4F800000:f               {I@3}
(W)     mov (1|M0)               r103.1<1>:d   -32:w
(W)     shr (1|M0)               r2.0<1>:ud    r101.7<0;1,0>:ud  23:w               {F@1}
(W)     mov (1|M0)               r103.2<1>:d   r101.7<0;1,0>:d
(W)     and (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     255:w               {Compacted,I@2}
(W)     add (1|M0)               r102.0<1>:d   r3.0<0;1,0>:d     -32:w               {Compacted,I@1}
L16704:
        join (8|M0)                          L16792
L16720:
(W)     and (1|M0)               r2.0<1>:d     r103.2<0;1,0>:d   2145386496:d
(W)     mov (1|M0)               r103.0<1>:d   r103.2<0;1,0>:d
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     -1147142144:d               {I@2}
(W)     asr (1|M0)               r5.1<1>:d     r3.0<0;1,0>:d     23:w               {Compacted,I@1}
(W)     add (1|M0)               r102.7<1>:d   r103.1<0;1,0>:d   r5.1<0;1,0>:d    {I@1}
L16792:
        join (8|M0)                          L17656
L16808:
(W)     bfn.0xF8 (1|M0)          r2.0<1>:ud    r103.0<0;0>:ud    r102.4<0;0>:ud    r104.1<0>:ud     // s0&s1|s2
(W)     add (1|M0)               r2.1<1>:d     r102.7<0;1,0>:d   126:w               {I@3}
(W)     add (1|M0)               r2.2<1>:d     -r102.7<0;1,0>:d  -152:w
(W)     mov (1|M0)               r5.1<1>:f     -1.75:f                               {Compacted}
(W)     mul (1|M0)               r2.3<1>:f     r2.0<0;1,0>:f     5.714286e-01:f               {I@3}
(W)     and (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     r2.2<0;1,0>:d    {I@1}
(W)     mov (1|M0)               r103.4<1>:f   5.714286e-01:f
(W)     mad (1|M0)               r5.2<1>:f     r2.0<0;0>:f       r5.1<0;0>:f       r2.3<0>:f        {F@2}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:d     r3.0<0;1,0>:d     0:w               {I@1}
(W)     mad (1|M0)               r103.3<1>:f   r2.3<0;0>:f       r103.4<0;0>:f     r5.2<0>:f        {F@1}
(W)     mad (1|M0)               r104.2<1>:f   r2.0<0;0>:f       r5.1<0;0>:f       r103.3<0>:f      {F@1}
(f1.1)  goto (8|M0)                          L17192                  L17192
L16992:
(W)     add (1|M0)               r5.1<1>:d     r102.0<0;1,0>:d   -136:w               {Compacted,F@1}
(W)     add (1|M0)               r2.1<1>:d     r102.0<0;1,0>:d   -389:w               {Compacted}
(W)     asr (1|M0)               r2.2<1>:d     r5.1<0;1,0>:d     31:w               {I@2}
(W)     cmp (1|M0)    (lt)f0.1   r3.1<1>:ud    r2.1<0;1,0>:ud    0xFFFFFE85:ud              {I@2}
(W)     add (1|M0)               r2.3<1>:d     r2.2<0;1,0>:d     248:w               {I@2}
(W)     mad (1|M0)               r2.0<1>:f     r103.3<0;0>:f     r103.4<0;0>:f     r104.2<0>:f
(W)     xor (1|M0)               r3.0<1>:d     r2.3<0;1,0>:d     r2.2<0;1,0>:d    {I@1}
(W)     bfn.0xD8 (1|M0)          r6.0<1>:ud    r3.1<0;0>:ud      r3.0<0;0>:ud      r5.1<0>:ud       {I@1} // s0&s1|~s0&s2
(W)     asr (1|M0)               r6.1<1>:d     r6.0<0;1,0>:d     1:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$11.src}
(W)     add (1|M0)               r7.0<1>:d     r6.0<0;1,0>:d     -r6.1<0;1,0>:d   {Compacted,I@1}
(W)     shl (1|M0)               r7.1<1>:d     r6.1<0;1,0>:d     23:w               {Compacted}
(W)     shl (1|M0)               r8.1<1>:d     r7.0<0;1,0>:d     23:w               {Compacted,I@2}
(W)     add (1|M0)               r8.0<1>:d     r7.1<0;1,0>:d     r2.0<0;1,0>:d    {Compacted,A@1}
(W)     add (1|M0)               r9.0<1>:d     r8.1<0;1,0>:d     1065353216:d               {I@2}
(W)     mul (1|M0)               r102.5<1>:f   r8.0<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,A@1}
        goto (8|M0)                          L17192                  L17816
L17192:
        join (8|M0)                          L17656
L17208:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r2.0<1>:f     5.714286e-01:f                               {A@1}
(W)     mad (1|M0)               r103.5<1>:f   r103.3<0;0>:f     r2.0<0;0>:f       r104.2<0>:f      {F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     cmp (8|M0)    (ne)f0.0   null<1>:f     r104.2<0;1,0>:f   0.0:f               {A@1}
(W)     cmp (1|M0)    (ne)f1.1   r3.0<1>:f     r104.2<0;1,0>:f   0.0:f
(W&f0.0) cmp (8|M0)   (gt)f0.0   null<1>:d     r102.7<0;1,0>:d   -128:w               {F@2}
(W)     mov (1|M0)               r103.6<1>:d   -r3.0<0;1,0>:d                   {F@1}
(f0.0)  goto (8|M0)                          L17440                  L17440
L17352:
(W)     shl (1|M0)               r2.0<1>:d     r102.7<0;1,0>:d   23:w               {Compacted}
(W)     and (1|M0)               r5.1<1>:d     r103.5<0;1,0>:d   -2139095041:d
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2122317824:d               {I@2}
(W)     bfn.0xFE (1|M0)          r3.1<1>:ud    r5.1<0;0>:ud      r103.6<0;0>:ud    r102.2<0>:ud     {I@2} // s0|s1|s2
(W)     mul (1|M0)               r102.5<1>:f   r3.0<0;1,0>:f     r3.1<0;1,0>:f    {A@1}
        goto (8|M0)                          L17440                  L17816
L17440:
        join (8|M0)                          L17656
L17456:
(W)     and (1|M0)    (eq)f0.1   null<1>:d     r103.5<0;1,0>:d   4194304:d
(W)     and (1|M0)               r5.1<1>:d     r103.5<0;1,0>:d   -2147483648:d
(W)     shl (1|M0)               r2.0<1>:d     r103.5<0;1,0>:d   1:w               {Compacted}
(W)     mov (1|M0)               r2.1<1>:f     1.469368e-38:f                               {Compacted}
(W)     bfn.0xF8 (1|M0)          r8.0<1>:ud    r2.0<0;0>:ud      r102.3<0;0>:ud    r5.1<0>:ud       {I@1} // s0&s1|s2
(W&f0.1) sel (1|M0)              r3.0<1>:d     r2.1<0;1,0>:d     12582912:d               {F@1}
(W)     bfn.0xFE (1|M0)          r9.0<1>:ud    r8.0<0;0>:ud      r103.6<0;0>:ud    r102.2<0>:ud     {I@2} // s0|s1|s2
(W)     bfn.0xEA (1|M0)          r6.0<1>:ud    r3.0<0;0>:ud      r103.5<0;0>:ud    r104.0<0>:ud     {I@2} // s0|s1&s2
(W)     bfn.0xEA (1|M0)          r7.1<1>:ud    r102.2<0;0>:ud    r103.5<0;0>:ud    r104.0<0>:ud     {$11.src} // s0|s1&s2
(W)     mad (1|M0)               r7.0<1>:f     r6.0<0;0>:f       r101.4<0;0>:f     r9.0<0>:f        {Compacted,I@2}
(W)     mul (1|M0)               r10.0<1>:f    r7.1<0;1,0>:f     r7.1<0;1,0>:f    {I@1}
(W)     add (1|M0)               r12.0<1>:f    r7.0<0;1,0>:f     -r7.1<0;1,0>:f   {Compacted,F@2}
(W)     bfn.0xF8 (1|M0)          r11.0<1>:ud   r10.0<0;0>:ud     r102.1<0;0>:ud    r12.0<0>:ud      {A@1} // s0&s1|s2
(W)     mov (1|M0)               r102.5<1>:f   r11.0<0;1,0>:f                   {Compacted,I@1}
        goto (8|M0)                          L17656                  L17816
L17656:
        join (8|M0)                          L17704
L17672:
(W)     mul (1|M0)               r102.5<1>:f   r101.7<0;1,0>:f   896.0:f
        goto (8|M0)                          L17704                  L17816
L17704:
        join (8|M0)                          L17784
L17720:
(W)     mov (1|M0)               r2.0<1>:d     1147142144:d
(W)     bfn.0xEA (1|M0)          r3.0<1>:ud    r2.0<0;0>:d       r101.7<0;0>:ud    r104.0<0>:ud     {I@1} // s0|s1&s2
(W)     add (1|M0)               r102.5<1>:f   r101.7<0;1,0>:f   -r3.0<0;1,0>:f   {I@1}
        goto (8|M0)                          L17784                  L17816
L17784:
        join (8|M0)                          L17816
L17800:
(W)     add (1|M0)               r102.5<1>:f   r101.7<0;1,0>:f   896.0:f
L17816:
        join (8|M0)                          L20448
L17832:
(W)     add (1|M0)               r103.7<1>:f   r102.5<0;1,0>:f   1e-05:f               {F@1}
(W)     mov (1|M0)               r106.0<1>:f   0x7FFFFF:f
(W)     shr (1|M0)               r104.3<1>:ud  r103.7<0;1,0>:ud  23:w               {F@2}
(W)     and (1|M0)               r104.5<1>:d   r103.7<0;1,0>:d   8388607:d
(W)     and (1|M0)               r104.4<1>:d   r104.3<0;1,0>:d   255:w               {I@2}
(W)     bfn.0xF8 (1|M0)          r2.0<1>:ud    r103.7<0;0>:ud    r106.0<0;0>:ud    r104.4<0>:ud     {A@1} // s0&s1|s2
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r2.0<0;1,0>:d     0:w               {I@1}
(~f1.0) goto (8|M0)                          L17992                  L17992
L17960:
(W)     mov (1|M0)               r110.5<1>:d   r103.7<0;1,0>:d
        goto (8|M0)                          L17992                  L18680
L17992:
        join (8|M0)                          L18680
L18008:
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r104.4<0;1,0>:d   255:w
(f0.1)  goto (8|M0)                          L18512                  L18512
L18040:
(W)     cmp (8|M0)    (gt)f0.0   null<1>:d     r103.7<0;1,0>:d   -1:w
(f0.0)  goto (8|M0)                          L18104                  L18104
L18072:
(W)     mov (1|M0)               r110.5<1>:d   -4194304:d
        goto (8|M0)                          L18104                  L18680
L18104:
        join (8|M0)                          L18512
L18120:
(W)     mov (1|M0)               r2.1<1>:d     16777215:d
(W)     mov (1|M0)               r8.0<1>:d     1056964608:d
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r104.4<0;1,0>:d   0:w
(W)     mul (1|M0)               r2.0<1>:f     r103.7<0;1,0>:f   8.507059e+37:f               {Compacted}
(W)     bfn.0xF8 (1|M0)          r3.0<1>:ud    r103.7<0;0>:ud    r2.1<0;0>:d       r8.0<0>:d        {I@2} // s0&s1|s2
(W&f0.1) sel (1|M0)              r6.0<1>:f     r2.0<0;1,0>:f     r3.0<0;1,0>:f    {A@1}
(W)     math.rsqt (1|M0)         r5.1<1>:f     r6.0<0;1,0>:f                    {@1,$12}
(W)     mul (1|M0)               r6.1<1>:f     r5.1<0;1,0>:f     0.5:f               {Compacted,$12.dst}
(W)     mul (1|M0)               r6.2<1>:f     r6.0<0;1,0>:f     r5.1<0;1,0>:f
(W)     mad (1|M0)               r9.0<1>:f     r101.6<0;0>:f     r6.1<0;0>:f       -r6.2<0>:f       {F@1}
(W)     mad (1|M0)               r12.0<1>:f    r6.2<0;0>:f       r6.2<0;0>:f       r9.0<0>:f        {F@1}
(W)     mad (1|M0)               r7.0<1>:f     r6.1<0;0>:f       r6.1<0;0>:f       r9.0<0>:f        {$11.src}
(W)     mad (1|M0)               r12.1<1>:f    r6.0<0;0>:f       r12.0<0;0>:f      -r12.0<0>:f      {F@2}
(W)     mad (1|M0)               r104.6<1>:f   r12.0<0;0>:f      r7.0<0;0>:f       r12.1<0>:f       {F@1}
(f0.1)  goto (8|M0)                          L18448                  L18448
L18344:
(W)     shl (1|M0)               r2.0<1>:d     r104.3<0;1,0>:d   22:w               {Compacted}
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     -532676608:d               {I@1}
(W)     and (1|M0)               r5.1<1>:d     r3.0<0;1,0>:d     -8388608:d               {I@1}
(W)     add (1|M0)               r8.0<1>:d     r5.1<0;1,0>:d     1065353216:d               {I@1}
(W)     bfn.0xF8 (1|M0)          r103.7<1>:ud  r104.6<0;0>:ud    r106.0<0;0>:ud    r8.0<0>:ud       {A@1} // s0&s1|s2
(W)     mov (1|M0)               r110.5<1>:d   r103.7<0;1,0>:d                  {I@1}
        goto (8|M0)                          L18448                  L18680
L18448:
        join (8|M0)                          L18512
L18464:
(W)     mul (1|M0)               r103.7<1>:f   r104.6<0;1,0>:f   0x20000000:f               {I@3}
(W)     mov (1|M0)               r110.5<1>:d   r103.7<0;1,0>:d                  {F@1}
        goto (8|M0)                          L18512                  L18680
L18512:
        join (8|M0)                          L18680
L18528:
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r104.5<0;1,0>:d   0:w
(f1.1)  goto (8|M0)                          L18608                  L18608
L18560:
(W)     or (1|M0)                r103.7<1>:d   r103.7<0;1,0>:d   4194304:d
(W)     mov (1|M0)               r110.5<1>:d   r103.7<0;1,0>:d                  {I@1}
        goto (8|M0)                          L18608                  L18680
L18608:
        join (8|M0)                          L18680
L18624:
(W)     cmp (1|M0)    (gt)f0.0   null<1>:d     r103.7<0;1,0>:d   -1:w
(W)     mov (1|M0)               r2.0<1>:f     inf:f                               {Compacted}
(W&f0.0) sel (1|M0)              r103.7<1>:d   r2.0<0;1,0>:d     -4194304:d               {F@1}
(W)     mov (1|M0)               r110.5<1>:d   r103.7<0;1,0>:d                  {I@1}
L18680:
        join (8|M0)                          L20448
L18696:
(W)     shr (1|M0)               r2.0<1>:ud    r110.5<0;1,0>:ud  23:w               {I@2}
(W)     mov (1|M0)               r105.0<1>:f   1.0:f                               {Compacted}
(W)     and (1|M0)               r104.7<1>:d   r2.0<0;1,0>:d     255:w               {Compacted,I@1}
(W)     add (1|M0)               r3.0<1>:d     r104.7<0;1,0>:d   -191:w               {Compacted,I@1}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r3.0<0;1,0>:ud    0xFFFFFF81:ud              {I@1}
(f1.1)  goto (8|M0)                          L18888                  L18888
L18768:
(W)     math.inv (1|M0)          r2.0<1>:f     r110.5<0;1,0>:f                  {$13}
        sync.nop                             null                             {Compacted,$13.dst}
(W)     mad (1|M0)               r5.1<1>:f     r105.0<0;0>:f     r2.0<0;0>:f       -r110.5<0>:f     {F@1}
(W)     mad (1|M0)               r2.1<1>:f     r2.0<0;0>:f       r2.0<0;0>:f       r5.1<0>:f        {F@1}
(W)     mad (1|M0)               r8.0<1>:f     r2.0<0;0>:f       r2.1<0;0>:f       r5.1<0>:f        {F@1}
(W)     mad (1|M0)               r8.1<1>:f     r105.0<0;0>:f     r8.0<0;0>:f       -r110.5<0>:f     {F@1}
(W)     mad (1|M0)               r107.0<1>:f   r8.0<0;0>:f       r2.1<0;0>:f       r8.1<0>:f        {F@1}
        goto (8|M0)                          L18888                  L20400
L18888:
        join (8|M0)                          L20400
L18904:
(W)     add (1|M0)               r2.0<1>:d     r104.7<0;1,0>:d   -255:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r2.0<0;1,0>:ud    0xFFFFFF02:ud              {I@1}
(f1.0)  goto (8|M0)                          L19016                  L19016
L18944:
(W)     and (1|M0)               r2.0<1>:d     r110.5<0;1,0>:d   2147483647:d
(W)     mov (1|M0)               r105.2<1>:d   r110.5<0;1,0>:d
(W)     add (1|M0)               r3.0<1>:d     -r2.0<0;1,0>:d    1065353216:d               {I@2}
(W)     asr (1|M0)               r105.1<1>:d   r3.0<0;1,0>:d     23:w               {Compacted,I@1}
        goto (8|M0)                          L19016                  L19440
L19016:
        join (8|M0)                          L19440
L19032:
(W)     and (1|M0)               r110.4<1>:d   r110.5<0;1,0>:d   2147483647:d
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r110.4<0;1,0>:ud  0x7F800000:ud              {I@1}
(f0.1)  goto (8|M0)                          L19440                  L20368
L19080:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r104.7<0;1,0>:d   255:w
(f0.0)  goto (8|M0)                          L19440                  L20320
L19112:
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r110.4<0;1,0>:d   0:w
(f1.1)  goto (8|M0)                          L19440                  L20272
L19144:
(W)     and (1|M0)               r2.0<1>:d     r110.5<0;1,0>:d   2139095040:d
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r2.0<0;1,0>:d     0:w               {I@1}
(f1.0)  goto (8|M0)                          L19240                  L19240
L19192:
(W)     mov (2|M0)               r108.0<1>:d   r110.4<1;1,0>:d
(W)     mov (1|M0)               r105.12<2>:b  0:w
        goto (8|M0)                          L19240                  L19368
L19240:
        join (8|M0)                          L19368
L19256:
(W)     mul (1|M0)               r103.7<1>:f   r110.5<0;1,0>:f   0x4F800000:f
(W)     mov (1|M0)               r105.12<2>:b  32:w
(W)     shr (1|M0)               r2.0<1>:ud    r103.7<0;1,0>:ud  23:w               {F@1}
(W)     mov (1|M0)               r110.4<1>:f   (abs)r103.7<0;1,0>:f             {I@6}
(W)     and (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     255:w               {Compacted,I@1}
(W)     mov (1|M0)               r108.1<1>:d   r103.7<0;1,0>:d
(W)     mov (1|M0)               r108.0<1>:d   r110.4<0;1,0>:d                  {F@1}
(W)     add (1|M0)               r104.7<1>:d   r3.0<0;1,0>:d     -32:w               {Compacted,I@3}
L19368:
        join (8|M0)                          L19440
L19384:
(W)     add (1|M0)               r2.0<1>:d     -r108.0<0;1,0>:d  1065353216:d               {I@3}
(W)     mov (1|M0)               r105.2<1>:d   r108.1<0;1,0>:d
(W)     asr (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     23:w               {Compacted,I@2}
(W)     add (1|M0)               r105.1<1>:d   r105.12<0;1,0>:ub  r3.0<0;1,0>:d   {I@1}
L19440:
        join (8|M0)                          L20272
L19456:
(W)     bfn.0xF8 (1|M0)          r5.1<1>:ud    r105.2<0;0>:ud    r102.4<0;0>:ud    r104.1<0>:ud     // s0&s1|s2
(W)     add (1|M0)               r2.0<1>:d     r105.1<0;1,0>:d   126:w               {Compacted,I@3}
        sync.nop                             null                             {Compacted,I@2}
(W)     math.inv (1|M0)          r2.2<1>:f     r5.1<0;1,0>:f                    {$14}
(W)     add (1|M0)               r2.1<1>:d     -r105.1<0;1,0>:d  -152:w               {Compacted}
(W)     mad (1|M0)               r5.2<1>:f     r105.0<0;0>:f     r2.2<0;0>:f       -r5.1<0>:f       {$14.dst}
(W)     and (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     r2.1<0;1,0>:d    {Compacted,I@1}
(W)     mad (1|M0)               r106.1<1>:f   r2.2<0;0>:f       r2.2<0;0>:f       r5.2<0>:f        {F@1}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:d     r3.0<0;1,0>:d     0:w               {I@1}
(W)     mad (1|M0)               r106.2<1>:f   r2.2<0;0>:f       r106.1<0;0>:f     r5.2<0>:f        {F@1}
(W)     mad (1|M0)               r105.4<1>:f   r105.0<0;0>:f     r106.2<0;0>:f     -r5.1<0>:f       {F@1}
(f0.1)  goto (8|M0)                          L19832                  L19832
L19616:
(W)     add (1|M0)               r5.1<1>:d     -r104.7<0;1,0>:d  127:w               {F@1}
(W)     add (1|M0)               r2.1<1>:d     r104.7<0;1,0>:d   -254:w
(W)     asr (1|M0)               r2.2<1>:d     r5.1<0;1,0>:d     31:w               {I@2}
(W)     cmp (1|M0)    (lt)f0.0   r3.1<1>:ud    r2.1<0;1,0>:ud    0xFFFFFE85:ud              {I@2}
(W)     add (1|M0)               r2.3<1>:d     r2.2<0;1,0>:d     248:w               {I@2}
(W)     mad (1|M0)               r2.0<1>:f     r106.2<0;0>:f     r106.1<0;0>:f     r105.4<0>:f
(W)     xor (1|M0)               r3.0<1>:d     r2.3<0;1,0>:d     r2.2<0;1,0>:d    {I@1}
(W)     bfn.0xD8 (1|M0)          r6.0<1>:ud    r3.1<0;0>:ud      r3.0<0;0>:ud      r5.1<0>:ud       {I@1} // s0&s1|~s0&s2
(W)     asr (1|M0)               r6.1<1>:d     r6.0<0;1,0>:d     1:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$11.src}
(W)     add (1|M0)               r7.0<1>:d     r6.0<0;1,0>:d     -r6.1<0;1,0>:d   {Compacted,I@1}
(W)     shl (1|M0)               r7.1<1>:d     r6.1<0;1,0>:d     23:w               {Compacted}
(W)     shl (1|M0)               r8.1<1>:d     r7.0<0;1,0>:d     23:w               {Compacted,I@2}
(W)     add (1|M0)               r8.0<1>:d     r7.1<0;1,0>:d     r2.0<0;1,0>:d    {Compacted,A@1}
(W)     add (1|M0)               r9.0<1>:d     r8.1<0;1,0>:d     1065353216:d               {I@2}
(W)     mul (1|M0)               r107.0<1>:f   r8.0<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,A@1}
        goto (8|M0)                          L19832                  L20400
L19832:
        join (8|M0)                          L20272
L19848:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mad (1|M0)               r106.3<1>:f   r106.2<0;0>:f     r106.1<0;0>:f     r105.4<0>:f      {A@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     cmp (8|M0)    (ne)f1.1   null<1>:f     r105.4<0;1,0>:f   0.0:f               {A@1}
(W)     cmp (1|M0)    (ne)f1.0   r2.0<1>:f     r105.4<0;1,0>:f   0.0:f
(W&f1.1) cmp (8|M0)   (gt)f1.1   null<1>:d     r105.1<0;1,0>:d   -128:w               {F@2}
(W)     mov (1|M0)               r105.5<1>:d   -r2.0<0;1,0>:d                   {F@1}
(f1.1)  goto (8|M0)                          L20056                  L20056
L19976:
(W)     shl (1|M0)               r2.0<1>:d     r105.1<0;1,0>:d   23:w               {Compacted}
(W)     and (1|M0)               r5.1<1>:d     r106.3<0;1,0>:d   -2139095041:d
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2122317824:d               {I@2}
(W)     bfn.0xFE (1|M0)          r3.1<1>:ud    r5.1<0;0>:ud      r105.5<0;0>:ud    r102.2<0>:ud     {I@2} // s0|s1|s2
(W)     mul (1|M0)               r107.0<1>:f   r3.0<0;1,0>:f     r3.1<0;1,0>:f    {Compacted,A@1}
        goto (8|M0)                          L20056                  L20400
L20056:
        join (8|M0)                          L20272
L20072:
(W)     and (1|M0)    (eq)f1.0   null<1>:d     r106.3<0;1,0>:d   4194304:d
(W)     and (1|M0)               r5.1<1>:d     r106.3<0;1,0>:d   -2147483648:d
(W)     shl (1|M0)               r2.0<1>:d     r106.3<0;1,0>:d   1:w               {Compacted}
(W)     mov (1|M0)               r2.1<1>:f     1.469368e-38:f                               {Compacted}
(W)     bfn.0xF8 (1|M0)          r8.0<1>:ud    r2.0<0;0>:ud      r102.3<0;0>:ud    r5.1<0>:ud       {I@1} // s0&s1|s2
(W&f1.0) sel (1|M0)              r3.0<1>:d     r2.1<0;1,0>:d     12582912:d               {F@1}
(W)     bfn.0xFE (1|M0)          r9.0<1>:ud    r8.0<0;0>:ud      r105.5<0;0>:ud    r102.2<0>:ud     {I@2} // s0|s1|s2
(W)     bfn.0xEA (1|M0)          r6.0<1>:ud    r3.0<0;0>:ud      r106.3<0;0>:ud    r104.0<0>:ud     {I@2} // s0|s1&s2
(W)     bfn.0xEA (1|M0)          r7.1<1>:ud    r102.2<0;0>:ud    r106.3<0;0>:ud    r104.0<0>:ud     {$11.src} // s0|s1&s2
(W)     mad (1|M0)               r7.0<1>:f     r6.0<0;0>:f       r101.4<0;0>:f     r9.0<0>:f        {Compacted,I@2}
(W)     mul (1|M0)               r10.0<1>:f    r7.1<0;1,0>:f     r7.1<0;1,0>:f    {I@1}
(W)     add (1|M0)               r12.0<1>:f    r7.0<0;1,0>:f     -r7.1<0;1,0>:f   {Compacted,F@2}
(W)     bfn.0xF8 (1|M0)          r11.0<1>:ud   r10.0<0;0>:ud     r102.1<0;0>:ud    r12.0<0>:ud      {A@1} // s0&s1|s2
(W)     mov (1|M0)               r107.0<1>:f   r11.0<0;1,0>:f                   {Compacted,I@1}
        goto (8|M0)                          L20272                  L20400
L20272:
        join (8|M0)                          L20320
L20288:
(W)     or (1|M0)                r107.0<1>:d   r110.5<0;1,0>:d   2139095040:d               {F@1}
        goto (8|M0)                          L20320                  L20400
L20320:
        join (8|M0)                          L20368
L20336:
(W)     and (1|M0)               r107.0<1>:d   r110.5<0;1,0>:d   -2147483648:d
        goto (8|M0)                          L20368                  L20400
L20368:
        join (8|M0)                          L20400
L20384:
(W)     add (1|M0)               r107.0<1>:f   r110.5<0;1,0>:f   r110.5<0;1,0>:f  {I@3}
L20400:
        join (8|M0)                          L20448
L20416:
(W)     mov (1|M0)               r2.0<1>:ud    0x4:uw
(W)     send.slm (1|M0)          null     r2      r107:1  0x0            0x02008504           {A@1,$15} // wr:1+1, rd:0; store.slm.d32x1t.a32
L20448:
        join (8|M0)                          L20464
L20464:
        sync.nop                             null                             {Compacted,$15.src}
(W)     send.slm (1|M0)          r2       r93     null:0  0x0            0x0210001F           {$0} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$8.src}
(W)     mov (2|M0)               r3.10<1>:ub   r93.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$0.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$1} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0x380:uw
(~f0.0) goto (8|M0)                          L21384                  L21384
L20592:
(W)     mov (1|M0)               r2.0<1>:ud    0x0:uw
(W)     add (1|M0)               r105.6<1>:d   r5.0<0;1,0>:d     r93.1<0;1,0>:d   {$2.dst}
(W)     send.slm (1|M0)          r110     r2      null:0  0x0            0x02109500           {A@2,$3} // wr:1+0, rd:1; load.slm.d32x2t.a32
(W)     mov (1|M0)               r106.4<1>:d   r4.0<0;1,0>:d
(W)     mov (1|M0)               r106.5<1>:d   r4.1<0;1,0>:d
(W)     mov (1|M0)               r106.6<1>:d   r4.2<0;1,0>:d
(W)     mov (1|M0)               r106.7<1>:d   r4.3<0;1,0>:d
(W)     mov (1|M0)               r107.1<1>:d   r4.4<0;1,0>:d
(W)     mov (1|M0)               r107.2<1>:d   r4.5<0;1,0>:d
(W)     mov (1|M0)               r107.3<1>:d   r4.6<0;1,0>:d
(W)     mov (1|M0)               r107.4<1>:d   r4.7<0;1,0>:d
(W)     mul (1|M0)               r105.7<1>:f   r110.0<0;1,0>:f   -r110.1<0;1,0>:f {$3.dst}
L20784:
        mad (8|M0)               r8.0<1>:d     r99.0<1;0>:d      r105.6<0;0>:d     896:w               {I@7}
        shl (8|M0)               r6.0<1>:d     r99.0<1;1,0>:d    1:w               {Compacted,$4.src}
        shl (8|M0)               r2.0<1>:d     r8.0<1;1,0>:d     1:w               {Compacted,I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    31:w
        sync.nop                             null                             {Compacted,$1.src}
        addc (8|M0)              r3.0<1>:ud    r2.0<1;1,0>:ud    r106.4<0;1,0>:ud {AccWrEn,Compacted,I@2}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r99.0<1;1,0>:ud   0x340:uw
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$11.src}
        addc (8|M0)              r7.0<1>:ud    r106.6<0;1,0>:ud  r6.0<1;1,0>:ud   {AccWrEn,Compacted,$5.src}
        add3 (8|M0)              r12.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r106.5<0>:ud     {I@2}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r10.0<1>:ud   r107.1<0;1,0>:ud  r6.0<1;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r12.0<2>:d    r3.0<1;1,0>:d
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r15      r12     null:0  0x0            0x04100B80           {A@2,$6} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r16.1<2>:ud   r9.0<1;1,0>:ud    r106.7<0;1,0>:ud
        add (8|M0)               r18.1<2>:ud   r11.0<1;1,0>:ud   r107.2<0;1,0>:ud {I@2}
        mov (8|M0)               r16.0<2>:d    r7.0<1;1,0>:d
        mov (8|M0)               r18.0<2>:d    r10.0<1;1,0>:d
        send.ugm (8|M0)          r2       r16     null:0  0x0            0x04100B80           {A@2,$7} // wr:2+0, rd:1; load.ugm.d16u32.a64
        send.ugm (8|M0)          r20      r18     null:0  0x0            0x04100B80           {A@1,$8} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mad (8|M0)               r12.0<1>:d    r99.0<1;0>:d      r93.1<0;0>:d      896:w               {$6.src}
        shl (8|M0)               r7.0<1>:d     r12.0<1;1,0>:d    1:w               {Compacted,I@1}
        shr (8|M0)               r12.0<1>:ud   r12.0<1;1,0>:ud   31:w
        addc (8|M0)              r11.0<1>:ud   r7.0<1;1,0>:ud    r107.3<0;1,0>:ud {AccWrEn,Compacted,I@2}
        mov (8|M0)               acc2.0<1>:d   r15.0<2;1,0>:uw                  {$6.dst}
        shl (8|M0)               r21.0<1>:d    acc2.0<1;1,0>:d   16:w
        mad (8|M0)               r24.0<1>:f    r105.7<0;0>:f     r21.0<1;0>:f      r110.1<0>:f      {A@1}
        mov (8|M0)               acc2.0<1>:d   r2.0<2;1,0>:uw                   {$7.dst}
        mov (8|M0)               r8.0<1>:d     r20.0<2;1,0>:uw                  {$8.dst}
        shl (8|M0)               r6.0<1>:d     acc2.0<1;1,0>:d   16:w
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     16:w               {Compacted,I@2}
        mov (8|M0)               r2.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mad (8|M0)               r9.0<1>:f     r8.0<1;0>:f       r24.0<1;0>:f      r6.0<1>:f        {Compacted,A@1}
        add3 (8|M0)              r14.1<2>:ud   r2.0<1;0>:ud      r12.0<1;0>:ud     r107.4<0>:ud     {I@1}
        shr (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud    16:w               {F@1}
        mov (8|M0)               r14.0<2>:d    r11.0<1;1,0>:d
        and (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     1:w               {Compacted,I@2}
        add3 (8|M0)              r10.0<1>:d    acc0.0<1;0>:d     r9.0<1;0>:d       32767:w
        shr (8|M0)               r10.0<1>:ud   r10.0<1;1,0>:ud   16:w               {I@1}
        mov (8|M0)               r6.0<1>:ud    r10.0<2;1,0>:uw                  {I@1}
        send.ugm (8|M0)          null     r14     r6:1    0x0            0x04000B84           {A@1,$4} // wr:2+1, rd:0; store.ugm.d16u32.a64
(~f1.0) goto (8|M0)                          L21384                  L21384
L21360:
        add (8|M0)               r99.0<1>:d    r99.0<1;1,0>:d    64:w               {Compacted}
(W)     jmpi                                 L20784
L21384:
        join (8|M0)                          L21400
L21400:
(W)     mov (8|M0)               r127.0<1>:f   r93.0<1;1,0>:f                   {Compacted,$2.src}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L21424:
(W)     mov (16|M0)              null<1>:ud    0x90163F54:ud
(W)     mov (16|M0)              null<1>:ud    0xD72BDF92:ud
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
