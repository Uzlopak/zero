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
(W)     mov (8|M0)               r100.0<1>:ud  r0.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (1|M0)               r101.0<1>:d   r100.1<0;1,0>:d                  {A@1}
(W)     mov (1|M0)               r101.1<1>:d   r100.8<0;1,0>:ub
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.0<1>:d     r101.0<0;1,0>:d   4:w               {Compacted,I@2}
(W)     mov (8|M0)               r102.0<1>:w   0x76543210:v
(W)     add (1|M0)               r101.2<1>:d   r2.0<0;1,0>:d     r101.1<0;1,0>:d  {I@2}
        sync.nop                             null                             {Compacted,$1.dst}
        shl (8|M0)               r3.0<1>:w     r102.0<1;1,0>:w   3:w               {I@2}
(W)     shl (1|M0)               r102.4<1>:d   r101.2<0;1,0>:d   11:w               {I@2}
        mov (8|M0)               r104.0<1>:ud  0x0:ud
        mov (8|M0)               r105.0<1>:ud  0x0:ud
        mov (8|M0)               r106.0<1>:ud  0x0:ud
        mov (8|M0)               r107.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r108.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r109.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r112.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r110.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r111.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r113.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r114.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r115.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r116.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r120.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r117.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r118.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r103.0<1>:d   r3.0<1;1,0>:uw                   {I@5}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     add (1|M0)               r102.5<1>:d   r5.5<0;1,0>:d     r102.4<0;1,0>:d  {I@5}
L600:
// Each hardware SIMD8 lane loads eight consecutive BF16 channels.
// Use one d32x4 send per row and share the weight vector across both FMAs.
        shl (8|M0)               r8.0<1>:d     r103.0<1;1,0>:d   1:w               {Compacted,I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
        add (8|M0)               r9.0<1>:d     r5.3<0;1,0>:d     r8.0<1;1,0>:d    {Compacted,I@2}
        add (8|M0)               r13.0<1>:d    r5.4<0;1,0>:d     r8.0<1;1,0>:d    {Compacted}
        add (8|M0)               r17.0<1>:d    r102.5<0;1,0>:d   r8.0<1;1,0>:d    {Compacted}
        send.ugm (8|M0)          r21      r9      null:0  a0.0        0x22403500           {ExBSO,A@3,$3}
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r25      r13     null:0  a0.0        0x22403500           {ExBSO,A@1,$7}
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r29      r17     null:0  a0.0        0x22403500           {ExBSO,A@1,$11}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r103.0<1;1,0>:ud  0x3C0:uw
        shl (8|M0)               r33.0<1>:d    r21.0<1;1,0>:d    16:w               {Compacted,$3.dst}
        and (8|M0)               r41.0<1>:d    r21.0<1;1,0>:d    -65536:d
        shl (8|M0)               r49.0<1>:d    r22.0<1;1,0>:d    16:w               {Compacted}
        and (8|M0)               r57.0<1>:d    r22.0<1;1,0>:d    -65536:d
        shl (8|M0)               r65.0<1>:d    r23.0<1;1,0>:d    16:w               {Compacted}
        and (8|M0)               r73.0<1>:d    r23.0<1;1,0>:d    -65536:d
        shl (8|M0)               r81.0<1>:d    r24.0<1;1,0>:d    16:w               {Compacted}
        and (8|M0)               r89.0<1>:d    r24.0<1;1,0>:d    -65536:d
        shl (8|M0)               r40.0<1>:d    r25.0<1;1,0>:d    16:w               {Compacted,$7.dst}
        and (8|M0)               r48.0<1>:d    r25.0<1;1,0>:d    -65536:d
        shl (8|M0)               r56.0<1>:d    r26.0<1;1,0>:d    16:w               {Compacted}
        and (8|M0)               r64.0<1>:d    r26.0<1;1,0>:d    -65536:d
        shl (8|M0)               r72.0<1>:d    r27.0<1;1,0>:d    16:w               {Compacted}
        and (8|M0)               r80.0<1>:d    r27.0<1;1,0>:d    -65536:d
        shl (8|M0)               r88.0<1>:d    r28.0<1;1,0>:d    16:w               {Compacted}
        and (8|M0)               r96.0<1>:d    r28.0<1;1,0>:d    -65536:d
        shl (8|M0)               r38.0<1>:d    r29.0<1;1,0>:d    16:w               {Compacted,$11.dst}
        and (8|M0)               r46.0<1>:d    r29.0<1;1,0>:d    -65536:d
        shl (8|M0)               r54.0<1>:d    r30.0<1;1,0>:d    16:w               {Compacted}
        and (8|M0)               r62.0<1>:d    r30.0<1;1,0>:d    -65536:d
        shl (8|M0)               r70.0<1>:d    r31.0<1;1,0>:d    16:w               {Compacted}
        and (8|M0)               r78.0<1>:d    r31.0<1;1,0>:d    -65536:d
        shl (8|M0)               r86.0<1>:d    r32.0<1;1,0>:d    16:w               {Compacted}
        and (8|M0)               r94.0<1>:d    r32.0<1;1,0>:d    -65536:d
        mad (8|M0)               r118.0<1>:f   r118.0<1;0>:f     r38.0<1;0>:f      r33.0<1>:f       {Compacted,A@1}
        mad (8|M0)               r110.0<1>:f   r110.0<1;0>:f     r38.0<1;0>:f      r40.0<1>:f       {Compacted}
        mad (8|M0)               r117.0<1>:f   r117.0<1;0>:f     r46.0<1;0>:f      r41.0<1>:f       {Compacted,I@7}
        mad (8|M0)               r112.0<1>:f   r112.0<1;0>:f     r46.0<1;0>:f      r48.0<1>:f       {Compacted}
        mad (8|M0)               r120.0<1>:f   r120.0<1;0>:f     r54.0<1;0>:f      r49.0<1>:f       {Compacted,I@6}
        mad (8|M0)               r109.0<1>:f   r109.0<1;0>:f     r54.0<1;0>:f      r56.0<1>:f       {Compacted}
        mad (8|M0)               r116.0<1>:f   r116.0<1;0>:f     r62.0<1;0>:f      r57.0<1>:f       {Compacted,I@5}
        mad (8|M0)               r108.0<1>:f   r108.0<1;0>:f     r62.0<1;0>:f      r64.0<1>:f       {Compacted}
        mad (8|M0)               r115.0<1>:f   r115.0<1;0>:f     r70.0<1;0>:f      r65.0<1>:f       {Compacted,I@4}
        mad (8|M0)               r107.0<1>:f   r107.0<1;0>:f     r70.0<1;0>:f      r72.0<1>:f       {Compacted}
        mad (8|M0)               r114.0<1>:f   r114.0<1;0>:f     r78.0<1;0>:f      r73.0<1>:f       {Compacted,I@3}
        mad (8|M0)               r106.0<1>:f   r106.0<1;0>:f     r78.0<1;0>:f      r80.0<1>:f       {Compacted}
        mad (8|M0)               r113.0<1>:f   r113.0<1;0>:f     r86.0<1;0>:f      r81.0<1>:f       {Compacted,I@2}
        mad (8|M0)               r105.0<1>:f   r105.0<1;0>:f     r86.0<1;0>:f      r88.0<1>:f       {Compacted}
        mad (8|M0)               r111.0<1>:f   r111.0<1;0>:f     r94.0<1;0>:f      r89.0<1>:f       {Compacted,I@1}
        mad (8|M0)               r104.0<1>:f   r104.0<1;0>:f     r94.0<1;0>:f      r96.0<1>:f       {Compacted}
(~f1.1) goto (8|M0)                          L1816                  L1816
L1792:
        add (8|M0)               r103.0<1>:d   r103.0<1;1,0>:d   64:w               {Compacted}
(W)     jmpi                                 L600
L1816:
        join (8|M0)                          L1832
L1832:
(W)     mov (4|M0)               r2.0<1>:ud    r118.4<1;1,0>:ud
(W)     mov (4|M0)               r2.4<1>:ud    r118.0<1;1,0>:ud
(W)     mov (4|M0)               r4.0<1>:ud    r117.4<1;1,0>:ud
(W)     mov (4|M0)               r4.4<1>:ud    r117.0<1;1,0>:ud
(W)     mov (4|M0)               r8.0<1>:ud    r120.4<1;1,0>:ud
(W)     mov (4|M0)               r8.4<1>:ud    r120.0<1;1,0>:ud
(W)     mov (4|M0)               r10.0<1>:ud   r116.4<1;1,0>:ud                 {F@7}
(W)     mov (4|M0)               r10.4<1>:ud   r116.0<1;1,0>:ud
(W)     mov (4|M0)               r12.0<1>:ud   r115.4<1;1,0>:ud                 {F@7}
(W)     mov (4|M0)               r12.4<1>:ud   r115.0<1;1,0>:ud
(W)     mov (4|M0)               r14.0<1>:ud   r114.4<1;1,0>:ud                 {F@6}
(W)     mov (4|M0)               r14.4<1>:ud   r114.0<1;1,0>:ud
(W)     mov (4|M0)               r16.0<1>:ud   r113.4<1;1,0>:ud                 {F@4}
(W)     mov (4|M0)               r16.4<1>:ud   r113.0<1;1,0>:ud
(W)     mov (4|M0)               r18.0<1>:ud   r111.4<1;1,0>:ud                 {F@2}
(W)     mov (4|M0)               r18.4<1>:ud   r111.0<1;1,0>:ud
(W)     mov (4|M0)               r52.0<1>:ud   r110.4<1;1,0>:ud
(W)     mov (4|M0)               r52.4<1>:ud   r110.0<1;1,0>:ud
(W)     mov (4|M0)               r54.0<1>:ud   r112.4<1;1,0>:ud
(W)     mov (4|M0)               r54.4<1>:ud   r112.0<1;1,0>:ud
(W)     mov (4|M0)               r56.0<1>:ud   r109.4<1;1,0>:ud
(W)     mov (4|M0)               r56.4<1>:ud   r109.0<1;1,0>:ud
(W)     mov (4|M0)               r58.0<1>:ud   r108.4<1;1,0>:ud
(W)     mov (4|M0)               r58.4<1>:ud   r108.0<1;1,0>:ud
(W)     mov (4|M0)               r60.0<1>:ud   r107.4<1;1,0>:ud
(W)     mov (4|M0)               r60.4<1>:ud   r107.0<1;1,0>:ud
(W)     mov (4|M0)               r62.0<1>:ud   r106.4<1;1,0>:ud
(W)     mov (4|M0)               r62.4<1>:ud   r106.0<1;1,0>:ud
(W)     mov (4|M0)               r64.0<1>:ud   r105.4<1;1,0>:ud
(W)     mov (4|M0)               r64.4<1>:ud   r105.0<1;1,0>:ud
(W)     mov (4|M0)               r66.0<1>:ud   r104.4<1;1,0>:ud                 {F@1}
(W)     mov (4|M0)               r66.4<1>:ud   r104.0<1;1,0>:ud
        add (8|M0)               r3.0<1>:f     r118.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted}
        add (8|M0)               r7.0<1>:f     r117.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted}
        add (8|M0)               r9.0<1>:f     r120.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted}
        add (8|M0)               r11.0<1>:f    r116.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
        add (8|M0)               r13.0<1>:f    r115.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted}
        add (8|M0)               r15.0<1>:f    r114.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted}
        add (8|M0)               r17.0<1>:f    r113.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted}
        add (8|M0)               r19.0<1>:f    r111.0<1;1,0>:f   r18.0<1;1,0>:f   {Compacted}
        add (8|M0)               r53.0<1>:f    r110.0<1;1,0>:f   r52.0<1;1,0>:f   {Compacted}
        add (8|M0)               r55.0<1>:f    r112.0<1;1,0>:f   r54.0<1;1,0>:f   {Compacted}
        add (8|M0)               r57.0<1>:f    r109.0<1;1,0>:f   r56.0<1;1,0>:f   {Compacted,I@7}
        add (8|M0)               r59.0<1>:f    r108.0<1;1,0>:f   r58.0<1;1,0>:f   {Compacted,A@7}
        add (8|M0)               r61.0<1>:f    r107.0<1;1,0>:f   r60.0<1;1,0>:f   {Compacted,A@7}
        add (8|M0)               r63.0<1>:f    r106.0<1;1,0>:f   r62.0<1;1,0>:f   {Compacted,A@5}
        add (8|M0)               r65.0<1>:f    r105.0<1;1,0>:f   r64.0<1;1,0>:f   {Compacted,A@3}
        add (8|M0)               r67.0<1>:f    r104.0<1;1,0>:f   r66.0<1;1,0>:f   {Compacted,A@1}
(W)     mov (2|M0)               r20.0<4>:ud   r3.2<4;1,0>:ud
(W)     mov (2|M0)               r22.0<4>:ud   r7.2<4;1,0>:ud
(W)     mov (2|M0)               r24.0<4>:ud   r9.2<4;1,0>:ud
(W)     mov (2|M0)               r26.0<4>:ud   r11.2<4;1,0>:ud
(W)     mov (2|M0)               r28.0<4>:ud   r13.2<4;1,0>:ud
(W)     mov (2|M0)               r30.0<4>:ud   r15.2<4;1,0>:ud                  {F@7}
(W)     mov (2|M0)               r32.0<4>:ud   r17.2<4;1,0>:ud                  {F@7}
(W)     mov (2|M0)               r34.0<4>:ud   r19.2<4;1,0>:ud                  {F@7}
(W)     mov (2|M0)               r68.0<4>:ud   r53.2<4;1,0>:ud                  {F@7}
(W)     mov (2|M0)               r70.0<4>:ud   r55.2<4;1,0>:ud                  {F@7}
(W)     mov (2|M0)               r72.0<4>:ud   r57.2<4;1,0>:ud                  {F@6}
(W)     mov (2|M0)               r74.0<4>:ud   r59.2<4;1,0>:ud                  {F@5}
(W)     mov (2|M0)               r76.0<4>:ud   r61.2<4;1,0>:ud                  {F@4}
(W)     mov (2|M0)               r78.0<4>:ud   r63.2<4;1,0>:ud                  {F@3}
(W)     mov (2|M0)               r80.0<4>:ud   r65.2<4;1,0>:ud                  {F@2}
(W)     mov (2|M0)               r20.2<4>:ud   r3.0<4;1,0>:ud
(W)     mov (2|M0)               r82.0<4>:ud   r67.2<4;1,0>:ud                  {F@1}
(W)     mov (2|M0)               r22.2<4>:ud   r7.0<4;1,0>:ud
(W)     mov (2|M0)               r24.2<4>:ud   r9.0<4;1,0>:ud
(W)     mov (2|M0)               r26.2<4>:ud   r11.0<4;1,0>:ud
(W)     mov (2|M0)               r28.2<4>:ud   r13.0<4;1,0>:ud
(W)     mov (2|M0)               r30.2<4>:ud   r15.0<4;1,0>:ud
(W)     mov (2|M0)               r32.2<4>:ud   r17.0<4;1,0>:ud
(W)     mov (2|M0)               r34.2<4>:ud   r19.0<4;1,0>:ud
(W)     mov (2|M0)               r68.2<4>:ud   r53.0<4;1,0>:ud
(W)     mov (2|M0)               r70.2<4>:ud   r55.0<4;1,0>:ud
(W)     mov (2|M0)               r72.2<4>:ud   r57.0<4;1,0>:ud
(W)     mov (2|M0)               r74.2<4>:ud   r59.0<4;1,0>:ud
(W)     mov (2|M0)               r76.2<4>:ud   r61.0<4;1,0>:ud
(W)     mov (2|M0)               r78.2<4>:ud   r63.0<4;1,0>:ud
(W)     mov (2|M0)               r80.2<4>:ud   r65.0<4;1,0>:ud
(W)     mov (2|M0)               r20.1<4>:ud   r3.3<4;1,0>:ud
(W)     mov (2|M0)               r82.2<4>:ud   r67.0<4;1,0>:ud
(W)     mov (2|M0)               r22.1<4>:ud   r7.3<4;1,0>:ud
(W)     mov (2|M0)               r24.1<4>:ud   r9.3<4;1,0>:ud
(W)     mov (2|M0)               r26.1<4>:ud   r11.3<4;1,0>:ud
(W)     mov (2|M0)               r28.1<4>:ud   r13.3<4;1,0>:ud
(W)     mov (2|M0)               r30.1<4>:ud   r15.3<4;1,0>:ud
(W)     mov (2|M0)               r32.1<4>:ud   r17.3<4;1,0>:ud
(W)     mov (2|M0)               r34.1<4>:ud   r19.3<4;1,0>:ud
(W)     mov (2|M0)               r68.1<4>:ud   r53.3<4;1,0>:ud
(W)     mov (2|M0)               r70.1<4>:ud   r55.3<4;1,0>:ud
(W)     mov (2|M0)               r72.1<4>:ud   r57.3<4;1,0>:ud
(W)     mov (2|M0)               r74.1<4>:ud   r59.3<4;1,0>:ud
(W)     mov (2|M0)               r76.1<4>:ud   r61.3<4;1,0>:ud
(W)     mov (2|M0)               r78.1<4>:ud   r63.3<4;1,0>:ud
(W)     mov (2|M0)               r80.1<4>:ud   r65.3<4;1,0>:ud
(W)     mov (2|M0)               r20.3<4>:ud   r3.1<4;1,0>:ud
(W)     mov (2|M0)               r82.1<4>:ud   r67.3<4;1,0>:ud
(W)     mov (2|M0)               r22.3<4>:ud   r7.1<4;1,0>:ud
(W)     mov (2|M0)               r24.3<4>:ud   r9.1<4;1,0>:ud
(W)     mov (2|M0)               r26.3<4>:ud   r11.1<4;1,0>:ud
(W)     mov (2|M0)               r28.3<4>:ud   r13.1<4;1,0>:ud
(W)     mov (2|M0)               r30.3<4>:ud   r15.1<4;1,0>:ud
(W)     mov (2|M0)               r32.3<4>:ud   r17.1<4;1,0>:ud
(W)     mov (2|M0)               r34.3<4>:ud   r19.1<4;1,0>:ud
(W)     mov (2|M0)               r68.3<4>:ud   r53.1<4;1,0>:ud
(W)     mov (2|M0)               r70.3<4>:ud   r55.1<4;1,0>:ud
(W)     mov (2|M0)               r72.3<4>:ud   r57.1<4;1,0>:ud
(W)     mov (2|M0)               r74.3<4>:ud   r59.1<4;1,0>:ud
(W)     mov (2|M0)               r76.3<4>:ud   r61.1<4;1,0>:ud
(W)     mov (2|M0)               r78.3<4>:ud   r63.1<4;1,0>:ud
(W)     mov (2|M0)               r80.3<4>:ud   r65.1<4;1,0>:ud
(W)     mov (2|M0)               r82.3<4>:ud   r67.1<4;1,0>:ud
        add (8|M0)               r21.0<1>:f    r3.0<1;1,0>:f     r20.0<1;1,0>:f   {Compacted}
        add (8|M0)               r23.0<1>:f    r7.0<1;1,0>:f     r22.0<1;1,0>:f   {Compacted}
        add (8|M0)               r25.0<1>:f    r9.0<1;1,0>:f     r24.0<1;1,0>:f   {Compacted}
        add (8|M0)               r27.0<1>:f    r11.0<1;1,0>:f    r26.0<1;1,0>:f   {Compacted}
        add (8|M0)               r29.0<1>:f    r13.0<1;1,0>:f    r28.0<1;1,0>:f   {Compacted}
        add (8|M0)               r31.0<1>:f    r15.0<1;1,0>:f    r30.0<1;1,0>:f   {Compacted,I@7}
        add (8|M0)               r33.0<1>:f    r17.0<1;1,0>:f    r32.0<1;1,0>:f   {Compacted,I@7}
        add (8|M0)               r35.0<1>:f    r19.0<1;1,0>:f    r34.0<1;1,0>:f   {Compacted,I@7}
        add (8|M0)               r69.0<1>:f    r53.0<1;1,0>:f    r68.0<1;1,0>:f   {Compacted,I@7}
        add (8|M0)               r71.0<1>:f    r55.0<1;1,0>:f    r70.0<1;1,0>:f   {Compacted,I@7}
        add (8|M0)               r73.0<1>:f    r57.0<1;1,0>:f    r72.0<1;1,0>:f   {Compacted,I@6}
        add (8|M0)               r75.0<1>:f    r59.0<1;1,0>:f    r74.0<1;1,0>:f   {Compacted,I@5}
        add (8|M0)               r77.0<1>:f    r61.0<1;1,0>:f    r76.0<1;1,0>:f   {Compacted,I@4}
        add (8|M0)               r79.0<1>:f    r63.0<1;1,0>:f    r78.0<1;1,0>:f   {Compacted,I@3}
        add (8|M0)               r81.0<1>:f    r65.0<1;1,0>:f    r80.0<1;1,0>:f   {Compacted,I@2}
        add (8|M0)               r83.0<1>:f    r67.0<1;1,0>:f    r82.0<1;1,0>:f   {Compacted,I@1}
(W)     mov (4|M0)               r36.0<2>:ud   r21.1<2;1,0>:ud
(W)     mov (4|M0)               r38.0<2>:ud   r23.1<2;1,0>:ud
(W)     mov (4|M0)               r40.0<2>:ud   r25.1<2;1,0>:ud
(W)     mov (4|M0)               r42.0<2>:ud   r27.1<2;1,0>:ud
(W)     mov (4|M0)               r44.0<2>:ud   r29.1<2;1,0>:ud
(W)     mov (4|M0)               r46.0<2>:ud   r31.1<2;1,0>:ud                  {F@7}
(W)     mov (4|M0)               r48.0<2>:ud   r33.1<2;1,0>:ud                  {F@7}
(W)     mov (4|M0)               r50.0<2>:ud   r35.1<2;1,0>:ud                  {F@7}
(W)     mov (4|M0)               r84.0<2>:ud   r69.1<2;1,0>:ud                  {F@7}
(W)     mov (4|M0)               r86.0<2>:ud   r71.1<2;1,0>:ud                  {F@7}
(W)     mov (4|M0)               r88.0<2>:ud   r73.1<2;1,0>:ud                  {F@6}
(W)     mov (4|M0)               r90.0<2>:ud   r75.1<2;1,0>:ud                  {F@5}
(W)     mov (4|M0)               r92.0<2>:ud   r77.1<2;1,0>:ud                  {F@4}
(W)     mov (4|M0)               r94.0<2>:ud   r79.1<2;1,0>:ud                  {F@3}
(W)     mov (4|M0)               r96.0<2>:ud   r81.1<2;1,0>:ud                  {F@2}
(W)     mov (4|M0)               r36.1<2>:ud   r21.0<2;1,0>:ud
(W)     mov (4|M0)               r98.0<2>:ud   r83.1<2;1,0>:ud                  {F@1}
(W)     mov (4|M0)               r38.1<2>:ud   r23.0<2;1,0>:ud
(W)     mov (4|M0)               r40.1<2>:ud   r25.0<2;1,0>:ud
(W)     mov (4|M0)               r42.1<2>:ud   r27.0<2;1,0>:ud
(W)     mov (4|M0)               r44.1<2>:ud   r29.0<2;1,0>:ud
(W)     mov (4|M0)               r46.1<2>:ud   r31.0<2;1,0>:ud
(W)     mov (4|M0)               r48.1<2>:ud   r33.0<2;1,0>:ud
(W)     mov (4|M0)               r50.1<2>:ud   r35.0<2;1,0>:ud
(W)     mov (4|M0)               r84.1<2>:ud   r69.0<2;1,0>:ud
(W)     mov (4|M0)               r86.1<2>:ud   r71.0<2;1,0>:ud
(W)     mov (4|M0)               r88.1<2>:ud   r73.0<2;1,0>:ud
(W)     mov (4|M0)               r90.1<2>:ud   r75.0<2;1,0>:ud
(W)     mov (4|M0)               r92.1<2>:ud   r77.0<2;1,0>:ud
(W)     mov (4|M0)               r94.1<2>:ud   r79.0<2;1,0>:ud
(W)     mov (4|M0)               r96.1<2>:ud   r81.0<2;1,0>:ud
(W)     mov (4|M0)               r98.1<2>:ud   r83.0<2;1,0>:ud
        add (8|M0)               r37.0<1>:f    r21.0<1;1,0>:f    r36.0<1;1,0>:f   {Compacted}
        add (8|M0)               r39.0<1>:f    r23.0<1;1,0>:f    r38.0<1;1,0>:f   {Compacted}
        add (8|M0)               r41.0<1>:f    r25.0<1;1,0>:f    r40.0<1;1,0>:f   {Compacted}
        add (8|M0)               r43.0<1>:f    r27.0<1;1,0>:f    r42.0<1;1,0>:f   {Compacted}
        add (8|M0)               r45.0<1>:f    r29.0<1;1,0>:f    r44.0<1;1,0>:f   {Compacted}
        add (8|M0)               r47.0<1>:f    r31.0<1;1,0>:f    r46.0<1;1,0>:f   {Compacted,I@7}
        add (8|M0)               r49.0<1>:f    r33.0<1;1,0>:f    r48.0<1;1,0>:f   {Compacted,I@7}
        add (8|M0)               r51.0<1>:f    r35.0<1;1,0>:f    r50.0<1;1,0>:f   {Compacted,I@7}
        add (8|M0)               r85.0<1>:f    r69.0<1;1,0>:f    r84.0<1;1,0>:f   {Compacted,I@7}
        add (8|M0)               r87.0<1>:f    r71.0<1;1,0>:f    r86.0<1;1,0>:f   {Compacted,I@7}
        add (8|M0)               r89.0<1>:f    r73.0<1;1,0>:f    r88.0<1;1,0>:f   {Compacted,I@6}
        add (8|M0)               r91.0<1>:f    r75.0<1;1,0>:f    r90.0<1;1,0>:f   {Compacted,I@5}
        add (8|M0)               r93.0<1>:f    r77.0<1;1,0>:f    r92.0<1;1,0>:f   {Compacted,I@4}
        add (8|M0)               r95.0<1>:f    r79.0<1;1,0>:f    r94.0<1;1,0>:f   {Compacted,I@3}
        add (8|M0)               r97.0<1>:f    r81.0<1;1,0>:f    r96.0<1;1,0>:f   {Compacted,I@2}
        add (8|M0)               r99.0<1>:f    r83.0<1;1,0>:f    r98.0<1;1,0>:f   {Compacted,I@1}
        add (8|M0)               r4.0<1>:f     r37.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted}
        add (8|M0)               r7.0<1>:f     r39.0<1;1,0>:f    r47.0<1;1,0>:f   {Compacted}
        add (8|M0)               r8.0<1>:f     r41.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted}
        add (8|M0)               r9.0<1>:f     r43.0<1;1,0>:f    r51.0<1;1,0>:f   {Compacted}
        add (8|M0)               r12.0<1>:f    r85.0<1;1,0>:f    r93.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r13.0<1>:f    r87.0<1;1,0>:f    r95.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               acc0.0<1>:f   r89.0<1;1,0>:f    r97.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               acc1.0<1>:f   r91.0<1;1,0>:f    r99.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               acc2.0<1>:f   r4.0<1;1,0>:f     r8.0<1;1,0>:f    {Compacted,F@6}
        add (8|M0)               acc3.0<1>:f   r7.0<1;1,0>:f     r9.0<1;1,0>:f    {Compacted,F@6}
        add (8|M0)               acc0.0<1>:f   r12.0<1;1,0>:f    acc0.0<1;1,0>:f  {F@6}
        add (8|M0)               acc1.0<1>:f   r13.0<1;1,0>:f    acc1.0<1;1,0>:f  {F@6}
        add (8|M0)               r4.0<1>:f     acc2.0<1;1,0>:f   acc3.0<1;1,0>:f
        add (8|M0)               r12.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        shr (8|M0)               r10.0<1>:ud   r4.0<1;1,0>:ud    16:w               {F@2}
        shr (8|M0)               r18.0<1>:ud   r12.0<1;1,0>:ud   16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r10.0<1;1,0>:d    1:w               {Compacted,I@2}
        and (8|M0)               acc2.0<1>:d   r18.0<1;1,0>:d    1:w               {Compacted,I@2}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r5.2<0;1,0>:d     0:w
        add3 (8|M0)              r11.0<1>:d    acc0.0<1;0>:d     r4.0<1;0>:d       32767:w
        add3 (8|M0)              r19.0<1>:d    acc2.0<1;0>:d     r12.0<1;0>:d      32767:w
        shr (8|M0)               r11.0<1>:ud   r11.0<1;1,0>:ud   16:w               {I@2}
        shr (8|M0)               r19.0<1>:ud   r19.0<1;1,0>:ud   16:w               {I@2}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r102.0<1;1,0>:w   0:w
        mov (8|M0)               r119.0<1>:w   r11.0<2;1,0>:w                   {I@3}
        mov (8|M0)               r121.0<1>:w   r19.0<2;1,0>:w                   {I@3}
(f1.0)  goto (8|M0)                          L8424                  L8424
L4600:
(~f0.0) goto (8|M0)                          L4680                  L4680
L4616:
(W)     shl (1|M0)               r3.0<1>:d     r101.1<0;1,0>:d   2:w               {Compacted}
        mov (8|M0)               r2.0<2>:w     r119.0<1;1,0>:w                  {I@5}
        mov (8|M0)               r2.1<2>:w     r121.0<1;1,0>:w                  {I@5}
        mov (8|M0)               r4.0<1>:f     r3.0<0;1,0>:f                    {Compacted,I@3}
        send.slm (8|M0)          null     r4      r2:1    0x0            0x02000504           {A@1,$15} // wr:1+1, rd:0; store.slm.d32.a32
L4680:
        join (8|M0)                          L8424
L4696:
        sync.nop                             null                             {Compacted,$15.src}
(W)     send.slm (1|M0)          r2       r100    null:0  0x0            0x0210001F           {$0} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r100.11<0;1,0>:ub                {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$0.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$1} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
        cmp (8|M0)    (eq)f0.1   null<1>:w     r1.0<1;1,0>:w     0:w
(~f0.1) goto (8|M0)                          L8424                  L8776
L4824:
(W)     mov (1|M0)               r2.0<1>:ud    0x0:uw
(W)     mov (1|M0)               r12.0<1>:hf   0x4:hf
        sync.nop                             null                             {Compacted,I@1}
        sync.nop                             null                             {Compacted,$1.src}
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x0210B500           {$2} // wr:1+0, rd:1; load.slm.d32x4t.a32
(W)     mov (1|M0)               r41.0<1>:ud   0x10:uw
(W)     mov (1|M0)               r87.0<1>:ud   0x1C:uw
(W)     send.slm (1|M0)          r44      r41     null:0  0x0            0x0210A500           {A@2,$3} // wr:1+0, rd:1; load.slm.d32x3t.a32
(W)     send.slm (1|M0)          r90      r87     null:0  0x0            0x0210B500           {A@1,$4} // wr:1+0, rd:1; load.slm.d32x4t.a32
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r4.0<1>:d     r3.2<0;1,0>:uw                   {$2.dst}
(W)     mov (1|M0)               r5.0<1>:d     r3.0<0;1,0>:uw
(W)     shl (1|M0)               r8.0<1>:d     r4.0<0;1,0>:d     16:w               {Compacted,I@2}
(W)     shl (1|M0)               r9.0<1>:d     r5.0<0;1,0>:d     16:w               {Compacted,I@2}
(W)     mov (1|M0)               r6.5<1>:d     r3.3<0;1,0>:uw
(W)     mov (1|M0)               r7.0<1>:d     r3.1<0;1,0>:uw
(W)     cmp (8|M0)    (gt)f0.1   null<1>:f     r8.0<0;1,0>:f     r9.0<0;1,0>:f    {A@3}
(W)     shl (1|M0)               r10.0<1>:d    r6.5<0;1,0>:d     16:w               {Compacted,I@2}
(W)     shl (1|M0)               r11.0<1>:d    r7.0<0;1,0>:d     16:w               {Compacted,I@2}
(W)     mov (1|M0)               r17.0<1>:d    r3.4<0;1,0>:uw
(W)     cmp (8|M0)    (gt)f1.1   null<1>:f     r10.0<0;1,0>:f    r11.0<0;1,0>:f   {A@2}
(W&f0.1) sel (1|M0)              r13.0<1>:ud   r12.0<0;1,0>:uw   0x0:uw              {F@3}
(W)     shl (1|M0)               r21.0<1>:d    r17.0<0;1,0>:d    16:w               {Compacted,I@2}
(W)     send.slm (1|M0)          r15      r13     null:0  0x0            0x02108500           {A@2,$5} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W&f1.1) sel (1|M0)              r14.0<1>:ud   r12.0<0;1,0>:uw   0x0:uw
(W)     mov (1|M0)               r19.0<1>:d    r3.5<0;1,0>:uw
(W)     send.slm (1|M0)          r16      r14     null:0  0x0            0x02108500           {A@2,$6} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     cmp (1|M0)    (gt)f1.0   r26.0<1>:f    r10.0<0;1,0>:f    r11.0<0;1,0>:f
(W)     cmp (1|M0)    (gt)f1.1   r25.0<1>:f    r8.0<0;1,0>:f     r9.0<0;1,0>:f
(W)     shl (1|M0)               r23.0<1>:d    r19.0<0;1,0>:d    16:w               {Compacted,I@1}
(W)     mov (1|M0)               r18.0<1>:d    r15.0<0;1,0>:uw                  {$5.dst}
(W)     mov (1|M0)               r33.0<1>:d    r3.6<0;1,0>:uw
(W)     shl (1|M0)               r22.0<1>:d    r18.0<0;1,0>:d    16:w               {Compacted,I@2}
(W)     mov (1|M0)               r20.0<1>:d    r16.1<0;1,0>:uw                  {$6.dst}
(W)     cmp (1|M0)    (gt)f1.0   null<1>:f     r21.0<0;1,0>:f    r22.0<0;1,0>:f   {I@2}
(W)     shl (1|M0)               r24.0<1>:d    r20.0<0;1,0>:d    16:w               {Compacted,I@1}
(W)     shl (1|M0)               r37.0<1>:d    r33.0<0;1,0>:d    16:w               {Compacted}
(W)     cmp (1|M0)    (gt)f0.1   null<1>:f     r23.0<0;1,0>:f    r24.0<0;1,0>:f   {I@2}
(W&~f1.0) sel (1|M0)             r27.0<1>:d    -r25.0<0;1,0>:d   2:w               {F@3}
(W)     mov (1|M0)               r35.0<1>:d    r3.7<0;1,0>:uw
(W)     shl (1|M0)               r29.0<1>:d    r27.0<0;1,0>:d    2:w               {Compacted,I@2}
(W&~f0.1) sel (1|M0)             r28.0<1>:d    -r26.0<0;1,0>:d   2:w
(W)     send.slm (1|M0)          r31      r29     null:0  0x0            0x02108500           {A@2,$7} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     shl (1|M0)               r30.0<1>:d    r28.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     shl (1|M0)               r39.0<1>:d    r35.0<0;1,0>:d    16:w               {Compacted}
(W)     send.slm (1|M0)          r32      r30     null:0  0x0            0x02108500           {A@2,$8} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (2|M0)               r3.4<1>:d     r44.0<1;1,0>:d                   {$3.dst}
(W)     mov (1|M0)               r3.6<1>:d     r44.2<0;1,0>:d
(W)     mov (1|M0)               r49.0<1>:d    r3.8<0;1,0>:uw                   {I@2}
(W)     mov (1|M0)               r34.0<1>:d    r31.0<0;1,0>:uw                  {$7.dst}
(W)     shl (1|M0)               r53.0<1>:d    r49.0<0;1,0>:d    16:w               {Compacted,I@2}
(W)     shl (1|M0)               r38.0<1>:d    r34.0<0;1,0>:d    16:w               {Compacted,I@2}
(W)     mov (1|M0)               r36.0<1>:d    r32.1<0;1,0>:uw                  {$8.dst}
(W)     cmp (1|M0)    (gt)f1.1   null<1>:f     r37.0<0;1,0>:f    r38.0<0;1,0>:f   {I@2}
(W)     shl (1|M0)               r40.0<1>:d    r36.0<0;1,0>:d    16:w               {Compacted,I@1}
(W)     mov (1|M0)               r51.0<1>:d    r3.9<0;1,0>:uw
(W)     cmp (1|M0)    (gt)f1.0   null<1>:f     r39.0<0;1,0>:f    r40.0<0;1,0>:f   {I@2}
(W&~f1.1) sel (1|M0)             r42.0<1>:d    r27.0<0;1,0>:d    3:w
(W)     shl (1|M0)               r55.0<1>:d    r51.0<0;1,0>:d    16:w               {Compacted,I@2}
(W)     shl (1|M0)               r45.0<1>:d    r42.0<0;1,0>:d    2:w               {Compacted,I@2}
(W&~f1.0) sel (1|M0)             r43.0<1>:d    r28.0<0;1,0>:d    3:w
(W)     send.slm (1|M0)          r47      r45     null:0  0x0            0x02108500           {A@2,$9} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     shl (1|M0)               r46.0<1>:d    r43.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     mov (1|M0)               r63.0<1>:d    r3.10<0;1,0>:uw
(W)     send.slm (1|M0)          r48      r46     null:0  0x0            0x02108500           {A@2,$10} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     shl (1|M0)               r67.0<1>:d    r63.0<0;1,0>:d    16:w               {Compacted,I@1}
(W)     mov (1|M0)               r65.0<1>:d    r3.11<0;1,0>:uw
(W)     mov (1|M0)               r77.0<1>:d    r3.12<0;1,0>:uw
(W)     mov (1|M0)               r50.0<1>:d    r47.0<0;1,0>:uw                  {$9.dst}
(W)     shl (1|M0)               r69.0<1>:d    r65.0<0;1,0>:d    16:w               {Compacted,I@3}
(W)     shl (1|M0)               r54.0<1>:d    r50.0<0;1,0>:d    16:w               {Compacted,I@2}
(W)     mov (1|M0)               r52.0<1>:d    r48.1<0;1,0>:uw                  {$10.dst}
(W)     cmp (1|M0)    (gt)f0.1   null<1>:f     r53.0<0;1,0>:f    r54.0<0;1,0>:f   {I@2}
(W)     shl (1|M0)               r56.0<1>:d    r52.0<0;1,0>:d    16:w               {Compacted,I@1}
(W)     shl (1|M0)               r81.0<1>:d    r77.0<0;1,0>:d    16:w               {Compacted}
(W)     cmp (1|M0)    (gt)f1.1   null<1>:f     r55.0<0;1,0>:f    r56.0<0;1,0>:f   {I@2}
(W&~f0.1) sel (1|M0)             r57.0<1>:d    r42.0<0;1,0>:d    4:w
(W)     mov (1|M0)               r79.0<1>:d    r3.13<0;1,0>:uw
(W)     shl (1|M0)               r59.0<1>:d    r57.0<0;1,0>:d    2:w               {Compacted,I@2}
(W&~f1.1) sel (1|M0)             r58.0<1>:d    r43.0<0;1,0>:d    4:w
(W)     send.slm (1|M0)          r61      r59     null:0  0x0            0x02108500           {A@2,$11} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     shl (1|M0)               r60.0<1>:d    r58.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     shl (1|M0)               r83.0<1>:d    r79.0<0;1,0>:d    16:w               {Compacted}
(W)     send.slm (1|M0)          r62      r60     null:0  0x0            0x02108500           {A@2,$12} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r93.0<1>:d    r90.0<0;1,0>:uw                  {$4.dst}
(W)     mov (1|M0)               r95.0<1>:d    r90.1<0;1,0>:uw
(W)     shl (1|M0)               r97.0<1>:d    r93.0<0;1,0>:d    16:w               {Compacted,I@2}
(W)     mov (1|M0)               r64.0<1>:d    r61.0<0;1,0>:uw                  {$11.dst}
(W)     shl (1|M0)               r99.0<1>:d    r95.0<0;1,0>:d    16:w               {Compacted,I@3}
(W)     shl (1|M0)               r68.0<1>:d    r64.0<0;1,0>:d    16:w               {Compacted,I@2}
(W)     mov (1|M0)               r66.0<1>:d    r62.1<0;1,0>:uw                  {$12.dst}
(W)     cmp (1|M0)    (gt)f1.0   null<1>:f     r67.0<0;1,0>:f    r68.0<0;1,0>:f   {I@2}
(W)     shl (1|M0)               r70.0<1>:d    r66.0<0;1,0>:d    16:w               {Compacted,I@1}
(W)     mov (1|M0)               r10.0<1>:d    r90.2<0;1,0>:uw
(W)     cmp (1|M0)    (gt)f0.1   null<1>:f     r69.0<0;1,0>:f    r70.0<0;1,0>:f   {I@2}
(W&~f1.0) sel (1|M0)             r71.0<1>:d    r57.0<0;1,0>:d    5:w
(W)     shl (1|M0)               r14.0<1>:d    r10.0<0;1,0>:d    16:w               {Compacted,I@2}
(W)     shl (1|M0)               r73.0<1>:d    r71.0<0;1,0>:d    2:w               {Compacted,I@2}
(W&~f0.1) sel (1|M0)             r72.0<1>:d    r58.0<0;1,0>:d    5:w
(W)     send.slm (1|M0)          r75      r73     null:0  0x0            0x02108500           {A@2,$13} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     shl (1|M0)               r74.0<1>:d    r72.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     mov (1|M0)               r12.0<1>:d    r90.3<0;1,0>:uw
(W)     send.slm (1|M0)          r76      r74     null:0  0x0            0x02108500           {A@2,$14} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     shl (1|M0)               r16.0<1>:d    r12.0<0;1,0>:d    16:w               {Compacted,I@1}
(W)     mov (1|M0)               r24.0<1>:d    r90.4<0;1,0>:uw                  {F@7}
(W)     mov (1|M0)               r26.0<1>:d    r90.5<0;1,0>:uw
(W)     mov (1|M0)               r78.0<1>:d    r75.0<0;1,0>:uw                  {$13.dst}
(W)     shl (1|M0)               r28.0<1>:d    r24.0<0;1,0>:d    16:w               {Compacted,I@3}
(W)     shl (1|M0)               r82.0<1>:d    r78.0<0;1,0>:d    16:w               {Compacted,I@2}
(W)     mov (1|M0)               r80.0<1>:d    r76.1<0;1,0>:uw                  {$14.dst}
(W)     cmp (1|M0)    (gt)f1.1   null<1>:f     r81.0<0;1,0>:f    r82.0<0;1,0>:f   {I@2}
(W)     shl (1|M0)               r84.0<1>:d    r80.0<0;1,0>:d    16:w               {Compacted,I@1}
(W)     shl (1|M0)               r30.0<1>:d    r26.0<0;1,0>:d    16:w               {Compacted}
(W)     cmp (1|M0)    (gt)f1.0   null<1>:f     r83.0<0;1,0>:f    r84.0<0;1,0>:f   {I@2}
(W&~f1.1) sel (1|M0)             r85.0<1>:d    r71.0<0;1,0>:d    6:w
(W)     mov (1|M0)               r38.0<1>:d    r90.6<0;1,0>:uw                  {F@7}
(W)     shl (1|M0)               r88.0<1>:d    r85.0<0;1,0>:d    2:w               {Compacted,I@2}
(W&~f1.0) sel (1|M0)             r86.0<1>:d    r72.0<0;1,0>:d    6:w
(W)     send.slm (1|M0)          r91      r88     null:0  0x0            0x02108500           {A@2,$0} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     shl (1|M0)               r89.0<1>:d    r86.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     shl (1|M0)               r42.0<1>:d    r38.0<0;1,0>:d    16:w               {Compacted}
(W)     send.slm (1|M0)          r92      r89     null:0  0x0            0x02108500           {A@2,$2} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r40.0<1>:d    r90.7<0;1,0>:uw                  {F@7}
(W)     mov (1|M0)               r46.0<1>:ud   0x2C:uw
(W)     shl (1|M0)               r44.0<1>:d    r40.0<0;1,0>:d    16:w               {Compacted,I@2}
(W)     mov (1|M0)               r94.0<1>:d    r91.0<0;1,0>:uw                  {$0.dst}
(W)     send.slm (1|M0)          r49      r46     null:0  0x0            0x02109500           {A@3,$3} // wr:1+0, rd:1; load.slm.d32x2t.a32
(W)     shl (1|M0)               r98.0<1>:d    r94.0<0;1,0>:d    16:w               {Compacted,I@1}
(W)     mov (1|M0)               r96.0<1>:d    r92.1<0;1,0>:uw                  {$2.dst}
(W)     cmp (1|M0)    (gt)f0.1   null<1>:f     r97.0<0;1,0>:f    r98.0<0;1,0>:f   {I@2}
(W)     shl (1|M0)               r2.0<1>:d     r96.0<0;1,0>:d    16:w               {Compacted,I@1}
(W)     mov (1|M0)               r78.0<1>:ud   0x34:uw
(W)     cmp (1|M0)    (gt)f1.1   null<1>:f     r99.0<0;1,0>:f    r2.0<0;1,0>:f    {I@2}
(W&~f0.1) sel (1|M0)             r3.0<1>:d     r85.0<0;1,0>:d    7:w
(W)     mov (2|M0)               r90.4<1>:d    r49.0<1;1,0>:d                   {$3.dst}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W&~f1.1) sel (1|M0)             r4.0<1>:d     r86.0<0;1,0>:d    7:w
(W)     send.slm (1|M0)          r8       r5      null:0  0x0            0x02108500           {A@2,$4} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     shl (1|M0)               r7.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     mov (1|M0)               r54.0<1>:d    r90.8<0;1,0>:uw                  {F@7}
(W)     send.slm (1|M0)          r9       r7      null:0  0x0            0x02108500           {A@2,$5} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     shl (1|M0)               r58.0<1>:d    r54.0<0;1,0>:d    16:w               {Compacted,I@1}
(W)     mov (1|M0)               r56.0<1>:d    r90.9<0;1,0>:uw                  {F@7}
(W)     mov (1|M0)               r68.0<1>:d    r90.10<0;1,0>:uw                 {F@6}
(W)     mov (1|M0)               r11.0<1>:d    r8.0<0;1,0>:uw                   {$4.dst}
(W)     shl (1|M0)               r60.0<1>:d    r56.0<0;1,0>:d    16:w               {Compacted,I@3}
(W)     shl (1|M0)               r15.0<1>:d    r11.0<0;1,0>:d    16:w               {Compacted,I@2}
(W)     mov (1|M0)               r13.0<1>:d    r9.1<0;1,0>:uw                   {$5.dst}
(W)     cmp (1|M0)    (gt)f1.0   null<1>:f     r14.0<0;1,0>:f    r15.0<0;1,0>:f   {I@2}
(W)     shl (1|M0)               r17.0<1>:d    r13.0<0;1,0>:d    16:w               {Compacted,I@1}
(W)     shl (1|M0)               r72.0<1>:d    r68.0<0;1,0>:d    16:w               {Compacted}
(W)     cmp (1|M0)    (gt)f0.1   null<1>:f     r16.0<0;1,0>:f    r17.0<0;1,0>:f   {I@2}
(W&~f1.0) sel (1|M0)             r18.0<1>:d    r3.0<0;1,0>:d     8:w
(W)     mov (1|M0)               r70.0<1>:d    r90.11<0;1,0>:uw                 {F@7}
(W)     shl (1|M0)               r20.0<1>:d    r18.0<0;1,0>:d    2:w               {Compacted,I@2}
(W&~f0.1) sel (1|M0)             r19.0<1>:d    r4.0<0;1,0>:d     8:w
(W)     send.slm (1|M0)          r22      r20     null:0  0x0            0x02108500           {A@2,$6} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     shl (1|M0)               r21.0<1>:d    r19.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     shl (1|M0)               r74.0<1>:d    r70.0<0;1,0>:d    16:w               {Compacted}
(W)     send.slm (1|M0)          r23      r21     null:0  0x0            0x02108500           {A@2,$7} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,F@6}
(W)     send.slm (1|M0)          r81      r78     null:0  0x0            0x0210A500           {$8} // wr:1+0, rd:1; load.slm.d32x3t.a32
(W)     mov (1|M0)               r25.0<1>:d    r22.0<0;1,0>:uw                  {$6.dst}
(W)     shl (1|M0)               r29.0<1>:d    r25.0<0;1,0>:d    16:w               {Compacted,I@1}
(W)     mov (1|M0)               r27.0<1>:d    r23.1<0;1,0>:uw                  {$7.dst}
(W)     cmp (1|M0)    (gt)f1.1   null<1>:f     r28.0<0;1,0>:f    r29.0<0;1,0>:f   {I@2}
(W)     shl (1|M0)               r31.0<1>:d    r27.0<0;1,0>:d    16:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$8.dst}
(W)     mov (1|M0)               r84.0<1>:d    r81.0<0;1,0>:uw                  {F@6}
(W)     cmp (1|M0)    (gt)f1.0   null<1>:f     r30.0<0;1,0>:f    r31.0<0;1,0>:f   {I@2}
(W&~f1.1) sel (1|M0)             r32.0<1>:d    r18.0<0;1,0>:d    9:w
(W)     shl (1|M0)               r88.0<1>:d    r84.0<0;1,0>:d    16:w               {Compacted,I@2}
(W)     shl (1|M0)               r34.0<1>:d    r32.0<0;1,0>:d    2:w               {Compacted,I@2}
(W&~f1.0) sel (1|M0)             r33.0<1>:d    r19.0<0;1,0>:d    9:w
(W)     send.slm (1|M0)          r36      r34     null:0  0x0            0x02108500           {A@2,$9} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     shl (1|M0)               r35.0<1>:d    r33.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     mov (1|M0)               r86.0<1>:d    r81.1<0;1,0>:uw
(W)     send.slm (1|M0)          r37      r35     null:0  0x0            0x02108500           {A@2,$10} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     shl (1|M0)               r90.0<1>:d    r86.0<0;1,0>:d    16:w               {Compacted,I@1}
(W)     mov (1|M0)               r98.0<1>:d    r81.2<0;1,0>:uw                  {F@6}
(W)     mov (1|M0)               r2.0<1>:d     r81.3<0;1,0>:uw                  {F@5}
(W)     mov (1|M0)               r39.0<1>:d    r36.0<0;1,0>:uw                  {$9.dst}
(W)     shl (1|M0)               r4.0<1>:d     r98.0<0;1,0>:d    16:w               {Compacted,I@3}
(W)     shl (1|M0)               r43.0<1>:d    r39.0<0;1,0>:d    16:w               {Compacted,I@2}
(W)     mov (1|M0)               r41.0<1>:d    r37.1<0;1,0>:uw                  {$10.dst}
(W)     cmp (1|M0)    (gt)f0.1   null<1>:f     r42.0<0;1,0>:f    r43.0<0;1,0>:f   {I@2}
(W)     shl (1|M0)               r45.0<1>:d    r41.0<0;1,0>:d    16:w               {Compacted,I@1}
(W)     shl (1|M0)               r6.5<1>:d     r2.0<0;1,0>:d     16:w               {Compacted}
(W)     cmp (1|M0)    (gt)f1.1   null<1>:f     r44.0<0;1,0>:f    r45.0<0;1,0>:f   {I@2}
(W&~f0.1) sel (1|M0)             r47.0<1>:d    r32.0<0;1,0>:d    10:w
(W)     mov (1|M0)               r14.0<1>:d    r81.4<0;1,0>:uw                  {F@6}
(W)     shl (1|M0)               r50.0<1>:d    r47.0<0;1,0>:d    2:w               {Compacted,I@2}
(W&~f1.1) sel (1|M0)             r48.0<1>:d    r33.0<0;1,0>:d    10:w
(W)     send.slm (1|M0)          r52      r50     null:0  0x0            0x02108500           {A@2,$11} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     shl (1|M0)               r51.0<1>:d    r48.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     shl (1|M0)               r18.0<1>:d    r14.0<0;1,0>:d    16:w               {Compacted}
(W)     send.slm (1|M0)          r53      r51     null:0  0x0            0x02108500           {A@2,$12} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r16.0<1>:d    r81.5<0;1,0>:uw                  {F@5}
(W)     shl (1|M0)               r29.0<1>:d    r101.0<0;1,0>:d   3:w               {Compacted,F@4}
(W)     shl (1|M0)               r20.0<1>:d    r16.0<0;1,0>:d    16:w               {Compacted,I@2}
(W)     mov (1|M0)               r55.0<1>:d    r52.0<0;1,0>:uw                  {$11.dst}
(W)     add (1|M0)               r31.0<1>:ud   r5.6<0;1,0>:d     r29.0<0;1,0>:d   {A@3}
(W)     shl (1|M0)               r59.0<1>:d    r55.0<0;1,0>:d    16:w               {Compacted,I@2}
(W)     mov (1|M0)               r57.0<1>:d    r53.1<0;1,0>:uw                  {$12.dst}
(W)     cmp (1|M0)    (gt)f1.0   null<1>:f     r58.0<0;1,0>:f    r59.0<0;1,0>:f   {I@2}
(W)     shl (1|M0)               r61.0<1>:d    r57.0<0;1,0>:d    16:w               {Compacted,I@1}
(W)     add (1|M0)               r33.0<1>:ud   r5.7<0;1,0>:d     r29.0<0;1,0>:d
(W)     cmp (1|M0)    (gt)f0.1   null<1>:f     r60.0<0;1,0>:f    r61.0<0;1,0>:f   {I@2}
(W&~f1.0) sel (1|M0)             r62.0<1>:d    r47.0<0;1,0>:d    11:w
(W)     shl (1|M0)               r64.0<1>:d    r62.0<0;1,0>:d    2:w               {Compacted,I@1}
(W&~f0.1) sel (1|M0)             r63.0<1>:d    r48.0<0;1,0>:d    11:w
(W)     send.slm (1|M0)          r66      r64     null:0  0x0            0x02108500           {A@2,$13} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     shl (1|M0)               r65.0<1>:d    r63.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     send.slm (1|M0)          r67      r65     null:0  0x0            0x02108500           {A@1,$14} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r69.0<1>:d    r66.0<0;1,0>:uw                  {$13.dst}
(W)     shl (1|M0)               r73.0<1>:d    r69.0<0;1,0>:d    16:w               {Compacted,I@1}
(W)     mov (1|M0)               r71.0<1>:d    r67.1<0;1,0>:uw                  {$14.dst}
(W)     cmp (1|M0)    (gt)f1.1   null<1>:f     r72.0<0;1,0>:f    r73.0<0;1,0>:f   {I@2}
(W)     shl (1|M0)               r75.0<1>:d    r71.0<0;1,0>:d    16:w               {Compacted,I@1}
(W)     cmp (1|M0)    (gt)f1.0   null<1>:f     r74.0<0;1,0>:f    r75.0<0;1,0>:f   {I@1}
(W&~f1.1) sel (1|M0)             r76.0<1>:d    r62.0<0;1,0>:d    12:w
(W)     shl (1|M0)               r79.0<1>:d    r76.0<0;1,0>:d    2:w               {Compacted,I@1}
(W&~f1.0) sel (1|M0)             r77.0<1>:d    r63.0<0;1,0>:d    12:w
(W)     send.slm (1|M0)          r82      r79     null:0  0x0            0x02108500           {A@2,$0} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     shl (1|M0)               r80.0<1>:d    r77.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     send.slm (1|M0)          r83      r80     null:0  0x0            0x02108500           {A@1,$2} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r85.0<1>:d    r82.0<0;1,0>:uw                  {$0.dst}
(W)     shl (1|M0)               r89.0<1>:d    r85.0<0;1,0>:d    16:w               {Compacted,I@1}
(W)     mov (1|M0)               r87.0<1>:d    r83.1<0;1,0>:uw                  {$2.dst}
(W)     cmp (1|M0)    (gt)f0.1   null<1>:f     r88.0<0;1,0>:f    r89.0<0;1,0>:f   {I@2}
(W)     shl (1|M0)               r91.0<1>:d    r87.0<0;1,0>:d    16:w               {Compacted,I@1}
(W)     cmp (1|M0)    (gt)f1.1   null<1>:f     r90.0<0;1,0>:f    r91.0<0;1,0>:f   {I@1}
(W&~f0.1) sel (1|M0)             r92.0<1>:d    r76.0<0;1,0>:d    13:w
(W)     shl (1|M0)               r94.0<1>:d    r92.0<0;1,0>:d    2:w               {Compacted,I@1}
(W&~f1.1) sel (1|M0)             r93.0<1>:d    r77.0<0;1,0>:d    13:w
(W)     send.slm (1|M0)          r96      r94     null:0  0x0            0x02108500           {A@2,$3} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     shl (1|M0)               r95.0<1>:d    r93.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     send.slm (1|M0)          r97      r95     null:0  0x0            0x02108500           {A@1,$4} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r99.0<1>:d    r96.0<0;1,0>:uw                  {$3.dst}
(W)     shl (1|M0)               r5.0<1>:d     r99.0<0;1,0>:d    16:w               {Compacted,I@1}
(W)     mov (1|M0)               r3.0<1>:d     r97.1<0;1,0>:uw                  {$4.dst}
(W)     cmp (1|M0)    (gt)f1.0   null<1>:f     r4.0<0;1,0>:f     r5.0<0;1,0>:f    {I@2}
(W)     shl (1|M0)               r7.0<1>:d     r3.0<0;1,0>:d     16:w               {Compacted,I@1}
(W)     cmp (1|M0)    (gt)f0.1   null<1>:f     r6.5<0;1,0>:f     r7.0<0;1,0>:f    {I@1}
(W&~f1.0) sel (1|M0)             r8.0<1>:d     r92.0<0;1,0>:d    14:w
(W)     shl (1|M0)               r10.0<1>:d    r8.0<0;1,0>:d     2:w               {Compacted,I@1}
(W&~f0.1) sel (1|M0)             r9.0<1>:d     r93.0<0;1,0>:d    14:w
(W)     send.slm (1|M0)          r12      r10     null:0  0x0            0x02108500           {A@2,$5} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     shl (1|M0)               r11.0<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     send.slm (1|M0)          r13      r11     null:0  0x0            0x02108500           {A@1,$6} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r15.0<1>:d    r12.0<0;1,0>:uw                  {$5.dst}
(W)     shl (1|M0)               r19.0<1>:d    r15.0<0;1,0>:d    16:w               {Compacted,I@1}
(W)     mov (1|M0)               r17.0<1>:d    r13.1<0;1,0>:uw                  {$6.dst}
(W)     cmp (1|M0)    (gt)f1.1   null<1>:f     r18.0<0;1,0>:f    r19.0<0;1,0>:f   {I@2}
(W)     shl (1|M0)               r21.0<1>:d    r17.0<0;1,0>:d    16:w               {Compacted,I@1}
(W)     cmp (1|M0)    (gt)f1.0   null<1>:f     r20.0<0;1,0>:f    r21.0<0;1,0>:f   {I@1}
(W&~f1.1) sel (1|M0)             r22.0<1>:d    r8.0<0;1,0>:d     15:w
(W)     shl (1|M0)               r24.0<1>:d    r22.0<0;1,0>:d    2:w               {Compacted,I@1}
(W&~f1.0) sel (1|M0)             r23.0<1>:d    r9.0<0;1,0>:d     15:w
(W)     send.slm (1|M0)          r26      r24     null:0  0x0            0x02108500           {A@2,$7} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     shl (1|M0)               r25.0<1>:d    r23.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     add (1|M0)               r28.1<1>:d    r101.2<0;1,0>:d   r22.0<0;1,0>:d
(W)     send.slm (1|M0)          r27      r25     null:0  0x0            0x02108500           {A@2,$8} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     add (1|M0)               r30.1<1>:d    r101.2<0;1,0>:d   r23.0<0;1,0>:d
(W)     mov (1|M0)               r28.0<1>:d    r26.0<0;1,0>:uw                  {$7.dst}
(W)     mov (2|M0)               r32.0<1>:f    r28.0<1;1,0>:f                   {Compacted,A@1}
(W)     mov (1|M0)               r30.0<1>:d    r27.1<0;1,0>:uw                  {$8.dst}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r31     r32:1   a0.0        0x22009504           {ExBSO,$9} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     mov (2|M0)               r34.0<1>:f    r30.0<1;1,0>:f                   {Compacted,I@2}
(W)     send.ugm (1|M0)          null     r33     r34:1   a0.0        0x22009504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
        goto (8|M0)                          L8424                  L8776
L8424:
        join (8|M0)                          L8776
L8440:
(~f0.0) goto (8|M0)                          L8776                  L8776
L8456:
(W)     mov (1|M0)               f0.1<1>:uw    0x0:uw
        cmp (8|M0)    (eq)f0.1   null<1>:uw    r101.6<0;1,0>:uw  r101.6<0;1,0>:uw
(W)     mov (1|M0)               f0.0<1>:uw    0x0:uw
        cmp (8|M0)    (eq)f0.0   null<1>:uw    r101.7<0;1,0>:uw  r101.7<0;1,0>:uw
(W)     shl (1|M0)               r2.0<1>:d     r101.2<0;1,0>:d   1:w               {Compacted,$15.src}
(W)     mov (1|M0)               r4.0<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
        sync.nop                             null                             {Compacted,$1.src}
(W)     add (1|M0)               r3.0<1>:ud    r5.6<0;1,0>:d     r2.0<0;1,0>:d    {I@2}
(W)     fbl (1|M0)               r5.0<1>:ud    r4.0<0;1,0>:uw                   {I@2}
(W)     mov (1|M0)               r9.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(W)     shl (1|M0)               r5.0<1>:ud    r5.0<0;1,0>:ud    1:w               {I@2}
(W)     fbl (1|M0)               r10.0<1>:ud   r9.0<0;1,0>:uw                   {I@2}
(W)     add (1|M0)               a0.0<1>:uw    r5.0<0;1,0>:uw    0xEE0:uw              {A@1}
(W)     shl (1|M0)               r10.0<1>:ud   r10.0<0;1,0>:ud   1:w               {I@2}
(W)     add (1|M0)               r8.0<1>:ud    r5.7<0;1,0>:d     r2.0<0;1,0>:d
(W)     mov (1|M0)               r7.0<1>:ud    r[a0.0]<0;1,0>:uw
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
(W)     send.ugm (1|M0)          null     r3      r7:1    a0.0        0x22000B04           {ExBSO,A@2,$11} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
(W)     add (1|M0)               a0.0<1>:uw    r10.0<0;1,0>:uw   0xF20:uw              {A@1}
(W)     mov (1|M0)               r11.0<1>:ud   r[a0.0]<0;1,0>:uw
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     send.ugm (1|M0)          null     r8      r11:1   a0.0        0x22000B04           {ExBSO,A@2,$12} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L8776:
        join (8|M0)                          L8792
L8792:
(W)     mov (8|M0)               r127.0<1>:f   r100.0<1;1,0>:f                  {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L8816:
(W)     mov (16|M0)              null<1>:ud    0x82B6F131:ud
(W)     mov (16|M0)              null<1>:ud    0x2A212F44:ud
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
