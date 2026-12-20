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
(W)     mov (8|M0)               r29.0<1>:ud   r0.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r5.5<0;1,0>:d     1:w               {A@1}
(W)     mov (1|M0)               r2.0<1>:hf    0x400:hf                              {$0.dst}
(W)     add (1|M0)               r30.0<1>:d    r5.4<0;1,0>:d     r29.1<0;1,0>:d   {I@3}
(W&f1.1) sel (1|M0)              r30.1<1>:d    r2.0<0;1,0>:w     128:w               {F@1}
(f1.1)  goto (8|M0)                          L552                  L552
L384:
(W)     mul (1|M0)               r2.0<1>:d     r29.1<0;1,0>:d    3072:w
(W)     shl (1|M0)               r2.1<1>:d     r29.6<0;1,0>:d    7:w
        sync.nop                             null                             {Compacted,$1.dst}
(W)     addc (1|M0)              r3.0<1>:ud    r2.0<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r3.1<1>:d     r3.0<0;1,0>:d     1:w               {Compacted,I@2}
(W)     shr (1|M0)               r4.6<1>:ud    r3.0<0;1,0>:ud    31:w
(W)     shl (1|M0)               r4.7<1>:d     r7.0<0;1,0>:d     1:w               {Compacted,I@3}
(W)     addc (1|M0)              r31.0<1>:ud   r3.1<0;1,0>:ud    r5.0<0;1,0>:ud   {AccWrEn,I@3}
(W)     or (1|M0)                r5.6<1>:d     r4.7<0;1,0>:d     r4.6<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r32.0<1>:ud   r10.0<0;0>:ud     r5.6<0;0>:ud      r5.1<0>:ud       {I@1}
        goto (8|M0)                          L552                  L640
L552:
        join (8|M0)                          L640
L568:
(W)     shl (1|M0)               r2.0<1>:d     r30.0<0;1,0>:d    10:w               {Compacted}
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     1:w               {Compacted,I@1}
(W)     shr (1|M0)               r3.0<1>:ud    r2.0<0;1,0>:ud    31:w               {$1.dst}
(W)     addc (1|M0)              r31.0<1>:ud   r2.1<0;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r32.0<1>:ud   r7.0<0;0>:ud      r3.0<0;0>:ud      r4.1<0>:ud       {I@1}
L640:
        join (8|M0)                          L656
L656:
        mov (8|M0)               r33.0<1>:d    r1.0<1;1,0>:uw
(W)     mov (1|M0)               r30.2<1>:d    31:w
        shl (8|M0)               r8.0<1>:d     r33.0<1;1,0>:d    4:w               {Compacted,I@2}
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     1048064:d               {I@1}
        bfn.0xF8 (8|M0)          r34.0<1>:ud   r33.0<1;0>:ud     r30.2<0;0>:ud     r8.0<1>:ud       {I@1} // s0&s1|s2
        add (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     512:w               {Compacted}
        sel (8|M0)    (lt)f0.0   r35.0<1>:ud   r8.0<1;1,0>:ud    r30.1<0;1,0>:ud  {Compacted,I@1}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r34.0<1;1,0>:ud   r35.0<1;1,0>:ud  {I@1}
(f0.1)  goto (8|M0)                          L800                  L800
L776:
        mov (8|M0)               r36.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L800                  L992
L800:
        join (8|M0)                          L992
L816:
        mov (8|M0)               r36.0<1>:f    0.0:f                               {Compacted}
L824:
        shl (8|M0)               r2.0<1>:d     r34.0<1;1,0>:d    1:w               {Compacted}
        add (8|M0)               r34.0<1>:d    r34.0<1;1,0>:d    32:w               {Compacted}
        sync.nop                             null                             {Compacted,$1.dst}
        addc (8|M0)              r3.0<1>:ud    r31.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r34.0<1;1,0>:ud   r35.0<1;1,0>:ud  {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r8.1<2>:ud    r7.0<1;1,0>:ud    r32.0<0;1,0>:ud  {Compacted,I@1}
        mov (8|M0)               r8.0<2>:d     r3.0<1;1,0>:d
        send.ugm (8|M0)          r10      r8      null:0  0x0            0x04100B80           {A@1,$3} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               acc0.0<1>:d   r10.0<2;1,0>:uw                  {$3.dst}
        shl (8|M0)               r11.0<1>:d    acc0.0<1;1,0>:d   16:w
        mul (8|M0)               acc0.0<1>:f   r11.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted,I@1}
        add (8|M0)               r36.0<1>:f    r36.0<1;1,0>:f    acc0.0<1;1,0>:f  {F@2}
(f0.0)  goto.b (8|M0)                        L992                  L824
L992:
        join (8|M0)                          L1008
L1008:
        shl (8|M0)               r37.0<1>:d    r33.0<1;1,0>:d    2:w               {Compacted}
        send.slm (8|M0)          null     r37     r36:1   0x0            0x02000504           {A@1,$4} // wr:1+1, rd:0; store.slm.d32.a32
(W)     send.slm (1|M0)          r2       r29     null:0  0x0            0x0210001F           {$5} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$1.dst}
(W)     mov (2|M0)               r3.10<1>:ub   r29.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$5.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$6} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
        cmp (8|M0)    (eq)f0.0   null<1>:w     r1.0<1;1,0>:w     0:w
(W)     mov (1|M0)               r32.1<1>:f    0x800000:f                               {Compacted}
(W)     mov (1|M0)               r30.3<1>:f    -0.0:f                               {Compacted}
(W)     mov (1|M0)               r30.4<1>:f    0x7FFFFF:f
(W)     mov (1|M0)               r30.5<1>:f    0.5:f                               {Compacted}
(~f0.0) goto (8|M0)                          L8024                  L8024
L1192:
(W)     mov (1|M0)               r2.0<1>:ud    0x0:uw
(W)     mov (1|M0)               r3.0<1>:ud    0x80:uw                              {$6.src}
(W)     send.slm (1|M0)          r7       r2      null:0  0x0            0x0210B500           {A@2,$7} // wr:1+0, rd:1; load.slm.d32x4t.a32
(W)     send.slm (1|M0)          r8       r3      null:0  0x0            0x0210B500           {A@1,$8} // wr:1+0, rd:1; load.slm.d32x4t.a32
(W)     mov (1|M0)               r9.0<1>:ud    0x20:uw
(W)     mov (1|M0)               r10.0<1>:ud   0xA0:uw
(W)     send.slm (1|M0)          r11      r9      null:0  0x0            0x0210B500           {A@2,$9} // wr:1+0, rd:1; load.slm.d32x4t.a32
(W)     send.slm (1|M0)          r12      r10     null:0  0x0            0x0210B500           {A@1,$10} // wr:1+0, rd:1; load.slm.d32x4t.a32
(W)     mov (1|M0)               r13.0<1>:ud   0x40:uw
(W)     mov (1|M0)               r14.0<1>:ud   0xC0:uw
(W)     send.slm (1|M0)          r15      r13     null:0  0x0            0x0210B500           {A@2,$11} // wr:1+0, rd:1; load.slm.d32x4t.a32
(W)     send.slm (1|M0)          r16      r14     null:0  0x0            0x0210B500           {A@1,$12} // wr:1+0, rd:1; load.slm.d32x4t.a32
(W)     mov (1|M0)               r17.0<1>:ud   0x10:uw
(W)     mov (1|M0)               r18.0<1>:ud   0x90:uw
(W)     mov (1|M0)               r19.0<1>:ud   0x60:uw
(W)     mov (1|M0)               r2.0<1>:ud    0xE0:uw                              {$7.src}
(W)     send.slm (1|M0)          r20      r17     null:0  0x0            0x0210A500           {A@4,$13} // wr:1+0, rd:1; load.slm.d32x3t.a32
(W)     send.slm (1|M0)          r21      r18     null:0  0x0            0x0210A500           {A@3,$14} // wr:1+0, rd:1; load.slm.d32x3t.a32
        sync.nop                             null                             {Compacted,$9.src}
(W)     send.slm (1|M0)          r9       r19     null:0  0x0            0x0210B500           {A@2,$15} // wr:1+0, rd:1; load.slm.d32x4t.a32
        sync.nop                             null                             {Compacted,$10.src}
(W)     send.slm (1|M0)          r10      r2      null:0  0x0            0x0210B500           {A@1,$0} // wr:1+0, rd:1; load.slm.d32x4t.a32
(W)     mov (1|M0)               r22.0<1>:ud   0x30:uw
(W)     mov (1|M0)               r23.0<1>:ud   0xB0:uw
        sync.nop                             null                             {Compacted,$8.dst}
(W)     add (4|M0)               r3.0<1>:f     r7.0<1;1,0>:f     r8.0<1;1,0>:f    {$7.dst}
        sync.nop                             null                             {Compacted,$12.src}
(W)     send.slm (1|M0)          r14      r22     null:0  0x0            0x0210A500           {A@2,$1} // wr:1+0, rd:1; load.slm.d32x3t.a32
        sync.nop                             null                             {Compacted,I@1}
(W)     send.slm (1|M0)          r24      r23     null:0  0x0            0x0210A500           {$2} // wr:1+0, rd:1; load.slm.d32x3t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x50:uw                              {F@1}
(W)     mov (1|M0)               r8.0<1>:ud    0xD0:uw
        sync.nop                             null                             {Compacted,$10.dst}
        sync.nop                             null                             {Compacted,$11.src}
(W)     add (4|M0)               r13.0<1>:f    r11.0<1;1,0>:f    r12.0<1;1,0>:f   {$9.dst}
(W)     add (1|M0)               r3.4<1>:f     r3.0<0;1,0>:f     0.0:f               {Compacted}
(W)     add (1|M0)               r3.5<1>:f     r3.1<0;1,0>:f     0.0:f
        sync.nop                             null                             {Compacted,I@2}
        sync.nop                             null                             {Compacted,$14.src}
(W)     send.slm (1|M0)          r18      r7      null:0  0x0            0x0210A500           {$3} // wr:1+0, rd:1; load.slm.d32x3t.a32
        sync.nop                             null                             {Compacted,I@1}
        sync.nop                             null                             {Compacted,$15.src}
(W)     send.slm (1|M0)          r19      r8      null:0  0x0            0x0210A500           {$5} // wr:1+0, rd:1; load.slm.d32x3t.a32
(W)     mov (1|M0)               r25.0<1>:ud   0x1C:uw
(W)     mov (1|M0)               r22.0<1>:ud   0x9C:uw                              {$1.src}
(W)     mov (1|M0)               r11.0<1>:ud   0x70:uw                              {F@3}
(W)     mov (1|M0)               r12.0<1>:ud   0xF0:uw
        sync.nop                             null                             {Compacted,$12.dst}
        sync.nop                             null                             {Compacted,$13.src}
(W)     add (4|M0)               r17.0<1>:f    r15.0<1;1,0>:f    r16.0<1;1,0>:f   {$11.dst}
(W)     add (1|M0)               r2.0<1>:f     r3.2<0;1,0>:f     0.0:f               {Compacted,$0.src}
(W)     add (1|M0)               r4.6<1>:f     r3.4<0;1,0>:f     r13.0<0;1,0>:f   {F@4}
(W)     add (1|M0)               r4.7<1>:f     r3.5<0;1,0>:f     r13.1<0;1,0>:f   {F@4}
        sync.nop                             null                             {Compacted,I@4}
        sync.nop                             null                             {Compacted,$5.src}
(W)     send.slm (1|M0)          r8       r25     null:0  0x0            0x02108500           {$7} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     send.slm (1|M0)          r15      r11     null:0  0x0            0x0210A500           {A@2,$8} // wr:1+0, rd:1; load.slm.d32x3t.a32
        sync.nop                             null                             {Compacted,I@1}
        sync.nop                             null                             {Compacted,$3.src}
(W)     send.slm (1|M0)          r7       r12     null:0  0x0            0x0210A500           {$9} // wr:1+0, rd:1; load.slm.d32x3t.a32
(W)     send.slm (1|M0)          r16      r22     null:0  0x0            0x02108500           {$10} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r26.0<1>:ud   0x3C:uw
(W)     mov (1|M0)               r27.0<1>:ud   0xBC:uw
        sync.nop                             null                             {Compacted,$14.dst}
(W)     add (1|M0)               r2.4<1>:f     r20.0<0;1,0>:f    r21.0<0;1,0>:f   {Compacted,$13.dst}
(W)     add (1|M0)               r5.6<1>:f     r3.3<0;1,0>:f     0.0:f
        sync.nop                             null                             {Compacted,$0.dst}
        sync.nop                             null                             {Compacted,$2.src}
(W)     add (4|M0)               r23.0<1>:f    r9.0<1;1,0>:f     r10.0<1;1,0>:f   {$15.dst}
(W)     add (1|M0)               r3.4<1>:f     r2.0<0;1,0>:f     r13.2<0;1,0>:f   {F@6}
(W)     add (1|M0)               r2.1<1>:f     r4.6<0;1,0>:f     r17.0<0;1,0>:f   {F@6}
(W)     add (1|M0)               r2.2<1>:f     r4.7<0;1,0>:f     r17.1<0;1,0>:f   {F@6}
(W)     send.slm (1|M0)          r9       r26     null:0  0x0            0x02108500           {A@2,$11} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,I@1}
(W)     send.slm (1|M0)          r10      r27     null:0  0x0            0x02108500           {$12} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r11.0<1>:ud   0x5C:uw                              {$8.src}
(W)     mov (1|M0)               r12.0<1>:ud   0xDC:uw                              {$9.src}
(W)     add (1|M0)               r2.5<1>:f     r20.1<0;1,0>:f    r21.1<0;1,0>:f
        sync.allwr                           ($2,$9)
(W)     add (1|M0)               r7.4<1>:f     r14.0<0;1,0>:f    r24.0<0;1,0>:f   {Compacted,$1.dst}
(W)     add (1|M0)               r6.6<1>:f     r2.4<0;1,0>:f     0.0:f
(W)     add (1|M0)               r6.5<1>:f     r5.6<0;1,0>:f     r13.3<0;1,0>:f
(W)     add (1|M0)               r5.7<1>:f     r2.1<0;1,0>:f     r23.0<0;1,0>:f   {F@6}
(W)     add (1|M0)               r4.7<1>:f     r3.4<0;1,0>:f     r17.2<0;1,0>:f
(W)     add (1|M0)               r4.6<1>:f     r2.2<0;1,0>:f     r23.1<0;1,0>:f   {F@7}
(W)     send.slm (1|M0)          r13      r11     null:0  0x0            0x02108500           {A@2,$13} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,I@1}
        sync.nop                             null                             {Compacted,$10.src}
(W)     send.slm (1|M0)          r22      r12     null:0  0x0            0x02108500           {$14} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r25.0<1>:ud   0x7C:uw                              {$7.src}
(W)     mov (1|M0)               r26.0<1>:ud   0xFC:uw                              {$11.src}
(W)     add (1|M0)               r6.7<1>:f     r20.2<0;1,0>:f    r21.2<0;1,0>:f
(W)     add (1|M0)               r7.5<1>:f     r14.1<0;1,0>:f    r24.1<0;1,0>:f
        sync.allwr                           ($5,$7)
(W)     add (1|M0)               r8.4<1>:f     r18.0<0;1,0>:f    r19.0<0;1,0>:f   {Compacted,$3.dst}
(W)     add (1|M0)               r3.0<1>:f     r2.5<0;1,0>:f     0.0:f               {Compacted}
(W)     add (1|M0)               r2.1<1>:f     r6.5<0;1,0>:f     r17.3<0;1,0>:f
(W)     add (1|M0)               r2.0<1>:f     r4.7<0;1,0>:f     r23.2<0;1,0>:f   {F@7}
(W)     add (1|M0)               r2.2<1>:f     r6.6<0;1,0>:f     r7.4<0;1,0>:f
(W)     add (1|M0)               r7.3<1>:f     r5.7<0;1,0>:f     r4.6<0;1,0>:f    {F@7}
        sync.nop                             null                             {Compacted,I@2}
        sync.nop                             null                             {Compacted,$13.src}
(W)     send.slm (1|M0)          r11      r25     null:0  0x0            0x02108500           {$15} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,I@1}
        sync.nop                             null                             {Compacted,$14.src}
(W)     send.slm (1|M0)          r12      r26     null:0  0x0            0x02108500           {$0} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     add (1|M0)               r3.1<1>:f     r14.2<0;1,0>:f    r24.2<0;1,0>:f
(W)     add (1|M0)               r8.5<1>:f     r18.1<0;1,0>:f    r19.1<0;1,0>:f
(W)     add (1|M0)               r5.6<1>:f     r8.0<0;1,0>:f     r16.0<0;1,0>:f   {Compacted,$10.dst}
(W)     add (1|M0)               r3.4<1>:f     r15.0<0;1,0>:f    r7.0<0;1,0>:f    {Compacted,$8.dst}
(W)     add (1|M0)               r3.3<1>:f     r2.1<0;1,0>:f     r23.3<0;1,0>:f   {F@7}
(W)     add (1|M0)               r4.7<1>:f     r6.7<0;1,0>:f     0.0:f
(W)     add (1|M0)               r3.6<1>:f     r2.2<0;1,0>:f     r8.4<0;1,0>:f    {F@7}
(W)     add (1|M0)               r4.6<1>:f     r3.0<0;1,0>:f     r7.5<0;1,0>:f
(W)     add (1|M0)               r3.2<1>:f     r7.3<0;1,0>:f     r2.0<0;1,0>:f    {F@7}
(W)     add (1|M0)               r3.5<1>:f     r15.1<0;1,0>:f    r7.1<0;1,0>:f
(W)     add (1|M0)               r5.7<1>:f     r18.2<0;1,0>:f    r19.2<0;1,0>:f
        sync.nop                             null                             {Compacted,$12.dst}
(W)     add (1|M0)               r2.1<1>:f     r9.0<0;1,0>:f     r10.0<0;1,0>:f   {Compacted,$11.dst}
(W)     add (1|M0)               r9.4<1>:f     r4.7<0;1,0>:f     r3.1<0;1,0>:f    {F@7}
(W)     add (1|M0)               r9.2<1>:f     r3.6<0;1,0>:f     r3.4<0;1,0>:f    {F@7}
(W)     add (1|M0)               r9.3<1>:f     r4.6<0;1,0>:f     r8.5<0;1,0>:f    {F@7}
(W)     add (1|M0)               r2.0<1>:f     r5.6<0;1,0>:f     0.0:f               {Compacted}
(W)     add (1|M0)               r9.1<1>:f     r3.2<0;1,0>:f     r3.3<0;1,0>:f    {F@7}
        sync.nop                             null                             {Compacted,$14.dst}
(W)     add (1|M0)               r6.6<1>:f     r13.0<0;1,0>:f    r22.0<0;1,0>:f   {Compacted,$13.dst}
(W)     add (1|M0)               r2.2<1>:f     r15.2<0;1,0>:f    r7.2<0;1,0>:f
(W)     add (1|M0)               r2.5<1>:f     r9.4<0;1,0>:f     r5.7<0;1,0>:f    {F@7}
(W)     add (1|M0)               r2.4<1>:f     r9.3<0;1,0>:f     r3.5<0;1,0>:f    {F@6}
(W)     add (1|M0)               r6.5<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {F@6}
(W)     add (1|M0)               r2.3<1>:f     r9.1<0;1,0>:f     r9.2<0;1,0>:f    {F@6}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     add (1|M0)               r4.6<1>:f     r11.0<0;1,0>:f    r12.0<0;1,0>:f   {Compacted,$15.dst}
(W)     add (1|M0)               r11.1<1>:f    r2.5<0;1,0>:f     r2.2<0;1,0>:f    {F@5}
(W)     add (1|M0)               r8.0<1>:f     r6.5<0;1,0>:f     r6.6<0;1,0>:f    {F@4}
(W)     add (1|M0)               r6.7<1>:f     r2.3<0;1,0>:f     r2.4<0;1,0>:f    {F@4}
(W)     add (1|M0)               r10.0<1>:f    r8.0<0;1,0>:f     r4.6<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r4.7<1>:f     r6.7<0;1,0>:f     r11.1<0;1,0>:f   {F@2}
(W)     mov (1|M0)               r62.0<1>:f    r30.1<0;1,0>:ud                  {Compacted}
(W)     add (1|M0)               r62.1<1>:f    r4.7<0;1,0>:f     r10.0<0;1,0>:f   {F@2}
(W)     shr (1|M0)               r59.5<1>:ud   r62.0<0;1,0>:ud   23:w               {F@2}
(W)     shr (1|M0)               r3.0<1>:ud    r62.1<0;1,0>:ud   23:w               {F@1}
(W)     mov (1|M0)               r30.6<1>:d    2147483646:d
(W)     and (1|M0)               r59.4<1>:d    r3.0<0;1,0>:d     255:w               {Compacted,I@2}
(W)     mov (1|M0)               r30.7<1>:ud   0x3E800000:ud
(W)     add (2|M0)               r7.0<1>:d     r59.4<1;1,0>:d    -191:w               {Compacted,I@2}
(W)     mov (1|M0)               r31.1<1>:d    8388606:d
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r7.1<0;1,0>:ud    0xFFFFFF81:ud              {I@2}
(W)     mov (1|M0)               r32.2<1>:ud   0x3F800000:ud
(W)     mov (1|M0)               r31.2<1>:d    -2139095041:d
(W)     mov (1|M0)               r32.3<1>:d    1065353216:d
(W&~f0.0) cmp (8|M0)  (lt)f0.0   null<1>:ud    r7.0<0;1,0>:ud    0xFFFFFF82:ud
(f0.0)  goto (8|M0)                          L3408                  L3408
L3272:
(W)     math.inv (1|M0)          r2.0<1>:f     r62.0<0;1,0>:f                   {$1}
(W)     mul (1|M0)               r4.6<1>:f     r2.0<0;1,0>:f     r62.1<0;1,0>:f   {$1.dst}
(W)     mad (1|M0)               r4.7<1>:f     r32.2<0;0>:f      r2.0<0;0>:f       -r62.0<0>:f      {I@5}
(W)     mad (1|M0)               r5.6<1>:f     r62.1<0;0>:f      r4.6<0;0>:f       -r62.0<0>:f      {F@2}
(W)     mad (1|M0)               r3.0<1>:f     r2.0<0;0>:f       r2.0<0;0>:f       r4.7<0>:f        {Compacted,F@2}
(W)     mad (1|M0)               r8.0<1>:f     r4.6<0;0>:f       r3.0<0;0>:f       r5.6<0>:f        {F@1}
(W)     mad (1|M0)               r8.1<1>:f     r62.1<0;0>:f      r8.0<0;0>:f       -r62.0<0>:f      {F@1}
(W)     mad (1|M0)               r31.3<1>:f    r8.0<0;0>:f       r3.0<0;0>:f       r8.1<0>:f        {F@1}
        goto (8|M0)                          L3408                  L5400
L3408:
        join (8|M0)                          L5400
L3424:
(W)     add (1|M0)               r2.1<1>:d     r59.5<0;1,0>:d    -255:w
(W)     add (1|M0)               r2.0<1>:d     r59.4<0;1,0>:d    -255:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r2.1<0;1,0>:ud    0xFFFFFF02:ud              {I@2}
(W)     mov (1|M0)               r31.4<1>:f    (abs)r62.1<0;1,0>:f
(W&~f1.0) cmp (8|M0)  (lt)f1.0   null<1>:ud    r2.0<0;1,0>:ud    0xFFFFFF02:ud              {I@2}
(f1.0)  goto (8|M0)                          L3568                  L3568
L3512:
(W)     add (1|M0)               r2.0<1>:d     r31.4<0;1,0>:d    -r62.0<0;1,0>:d  {Compacted,F@1}
(W)     add (1|M0)               r31.6<1>:d    r59.4<0;1,0>:d    -r59.5<0;1,0>:d
(W)     mov (2|M0)               r60.0<1>:f    r62.0<1;1,0>:f                   {Compacted}
(W)     asr (1|M0)               r31.5<1>:d    r2.0<0;1,0>:d     23:w               {Compacted,I@2}
        goto (8|M0)                          L3568                  L4168
L3568:
        join (8|M0)                          L4168
L3584:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r31.4<0;1,0>:ud   0x7F800000:ud
(f1.0)  goto (8|M0)                          L4168                  L5368
L3616:
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r62.0<0;1,0>:ud   0x7F800000:ud
(f0.1)  goto (8|M0)                          L4168                  L5296
L3648:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r59.4<0;1,0>:d    255:w
(f0.0)  goto (8|M0)                          L4168                  L5200
L3680:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r59.5<0;1,0>:d    255:w
(f1.0)  goto (8|M0)                          L4168                  L5152
L3712:
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r31.4<0;1,0>:d    0:w
(f0.1)  goto (8|M0)                          L4168                  L5104
L3744:
(W)     and (1|M0)               r2.0<1>:d     r62.1<0;1,0>:d    2139095040:d
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r2.0<0;1,0>:d     0:w               {I@1}
(f0.0)  goto (8|M0)                          L3840                  L3840
L3792:
(W)     mov (1|M0)               r31.7<1>:d    0:w
(W)     mov (1|M0)               r32.4<1>:d    r62.1<0;1,0>:d
        goto (8|M0)                          L3840                  L3928
L3840:
        join (8|M0)                          L3928
L3856:
(W)     mul (1|M0)               r62.1<1>:f    r62.1<0;1,0>:f    0x4F800000:f               {Compacted,I@3}
(W)     mov (1|M0)               r31.7<1>:d    -32:w
(W)     shr (1|M0)               r2.0<1>:ud    r62.1<0;1,0>:ud   23:w               {F@1}
(W)     mov (1|M0)               r32.4<1>:d    r62.1<0;1,0>:d
(W)     and (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     255:w               {Compacted,I@2}
(W)     add (1|M0)               r59.4<1>:d    r3.0<0;1,0>:d     -32:w               {Compacted,I@1}
L3928:
        join (8|M0)                          L4168
L3944:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r62.0<0;1,0>:ud   0x800000:ud
(W)     mul (1|M0)               r2.0<1>:f     r62.0<0;1,0>:f    0x4F800000:f               {Compacted}
(W)     mov (1|M0)               r4.14<1>:hf   0x20:hf
(W)     and (1|M0)               r5.7<1>:d     r32.4<0;1,0>:d    2147483647:d
(W)     shr (1|M0)               r2.1<1>:ud    r2.0<0;1,0>:ud    23:w               {F@2}
(W&f0.1) mov (1|M0)              r62.0<1>:f    r2.0<0;1,0>:f                    {I@3}
(W&f0.1) sel (1|M0)              r5.24<2>:b    r4.14<0;1,0>:w    0:w               {F@2}
(W)     add (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     -32:w               {Compacted,I@2}
(W)     add (1|M0)               r6.5<1>:d     r5.7<0;1,0>:d     -r62.0<0;1,0>:d  {F@1}
(W)     mov (1|M0)               r7.0<1>:d     r5.24<0;1,0>:ub                  {I@3}
(W&f0.1) sel (1|M0)              r4.6<1>:d     r3.0<0;1,0>:d     r59.5<0;1,0>:d   {I@3}
(W)     asr (1|M0)               r8.0<1>:d     r6.5<0;1,0>:d     23:w               {Compacted,I@3}
(W)     mov (1|M0)               r60.1<1>:d    r32.4<0;1,0>:d
(W)     mov (1|M0)               r60.0<1>:f    r62.0<0;1,0>:f                   {Compacted}
(W)     add (1|M0)               r31.6<1>:d    r59.4<0;1,0>:d    -r4.6<0;1,0>:d   {I@3}
(W)     add3 (1|M0)              r31.5<1>:d    r7.0<0;0>:d       r31.7<0;0>:d      r8.0<0>:d        {I@3}
L4168:
        join (8|M0)                          L5104
L4184:
(W)     bfn.0xF8 (1|M0)          r4.6<1>:ud    r60.0<0;0>:ud     r31.2<0;0>:ud     r32.3<0>:ud      {F@1} // s0&s1|s2
(W)     bfn.0xF8 (1|M0)          r2.0<1>:ud    r60.1<0;0>:ud     r31.2<0;0>:ud     r32.3<0>:ud      {I@5} // s0&s1|s2
        sync.nop                             null                             {Compacted,I@2}
(W)     math.inv (1|M0)          r2.3<1>:f     r4.6<0;1,0>:f                    {$2}
(W)     add (1|M0)               r2.1<1>:d     r31.5<0;1,0>:d    126:w
(W)     add (1|M0)               r2.2<1>:d     -r31.5<0;1,0>:d   -152:w
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mul (1|M0)               r2.4<1>:f     r2.3<0;1,0>:f     r2.0<0;1,0>:f    {I@3}
(W)     mad (1|M0)               r4.7<1>:f     r32.2<0;0>:f      r2.3<0;0>:f       -r4.6<0>:f
(W)     and (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     r2.2<0;1,0>:d    {I@1}
(W)     mad (1|M0)               r5.6<1>:f     r2.0<0;0>:f       r2.4<0;0>:f       -r4.6<0>:f       {F@2}
(W)     mad (1|M0)               r38.0<1>:f    r2.3<0;0>:f       r2.3<0;0>:f       r4.7<0>:f        {F@2}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:d     r3.0<0;1,0>:d     0:w               {I@1}
(W)     mad (1|M0)               r32.5<1>:f    r2.4<0;0>:f       r38.0<0;0>:f      r5.6<0>:f        {F@1}
(W)     mad (1|M0)               r32.6<1>:f    r2.0<0;0>:f       r32.5<0;0>:f      -r4.6<0>:f       {F@1}
(f1.0)  goto (8|M0)                          L4648                  L4648
L4424:
(W)     add (1|M0)               r2.1<1>:d     r31.6<0;1,0>:d    -253:w
(W)     asr (1|M0)               r2.2<1>:d     r31.6<0;1,0>:d    31:w
(W)     cmp (1|M0)    (lt)f1.0   r3.0<1>:ud    r2.1<0;1,0>:ud    0xFFFFFE85:ud              {I@2}
(W)     add (1|M0)               r2.3<1>:d     r2.2<0;1,0>:d     248:w               {I@2}
(W)     mad (1|M0)               r2.0<1>:f     r32.5<0;0>:f      r38.0<0;0>:f      r32.6<0>:f       {F@1}
(W)     xor (1|M0)               r4.6<1>:d     r2.3<0;1,0>:d     r2.2<0;1,0>:d    {I@1}
(W)     bfn.0xD8 (1|M0)          r5.6<1>:ud    r3.0<0;0>:ud      r4.6<0;0>:ud      r31.6<0>:ud      {I@1} // s0&s1|~s0&s2
(W)     asr (1|M0)               r5.7<1>:d     r5.6<0;1,0>:d     1:w               {I@1}
(W)     add (1|M0)               r6.5<1>:d     r5.6<0;1,0>:d     -r5.7<0;1,0>:d   {I@1}
(W)     shl (1|M0)               r6.6<1>:d     r5.7<0;1,0>:d     23:w
(W)     shl (1|M0)               r7.1<1>:d     r6.5<0;1,0>:d     23:w               {I@2}
(W)     add (1|M0)               r7.0<1>:d     r6.6<0;1,0>:d     r2.0<0;1,0>:d    {Compacted,A@1}
(W)     add (1|M0)               r8.0<1>:d     r7.1<0;1,0>:d     1065353216:d               {I@2}
(W)     mul (1|M0)               r31.3<1>:f    r7.0<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,A@1}
        goto (8|M0)                          L4648                  L5400
L4648:
        join (8|M0)                          L5104
L4664:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mad (1|M0)               r32.7<1>:f    r32.5<0;0>:f      r38.0<0;0>:f      r32.6<0>:f       {A@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     cmp (8|M0)    (ne)f1.0   null<1>:f     r32.6<0;1,0>:f    0.0:f               {A@1}
(W)     cmp (1|M0)    (ne)f0.1   r2.0<1>:f     r32.6<0;1,0>:f    0.0:f
(W&f1.0) cmp (8|M0)   (gt)f1.0   null<1>:d     r31.5<0;1,0>:d    -128:w               {F@2}
(W)     mov (1|M0)               r38.1<1>:d    -r2.0<0;1,0>:d                   {F@1}
(f1.0)  goto (8|M0)                          L4880                  L4880
L4792:
(W)     shl (1|M0)               r2.0<1>:d     r31.5<0;1,0>:d    23:w               {Compacted}
(W)     and (1|M0)               r3.1<1>:d     r32.7<0;1,0>:d    -2139095041:d
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2122317824:d               {I@2}
(W)     bfn.0xFE (1|M0)          r4.6<1>:ud    r3.1<0;0>:ud      r38.1<0;0>:ud     r32.1<0>:ud      {I@2} // s0|s1|s2
(W)     mul (1|M0)               r31.3<1>:f    r3.0<0;1,0>:f     r4.6<0;1,0>:f    {A@1}
        goto (8|M0)                          L4880                  L5400
L4880:
        join (8|M0)                          L5104
L4896:
(W)     and (1|M0)    (eq)f1.0   null<1>:d     r32.7<0;1,0>:d    4194304:d
(W)     and (1|M0)               r4.6<1>:d     r32.7<0;1,0>:d    -2147483648:d               {F@1}
(W)     shl (1|M0)               r2.0<1>:d     r32.7<0;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               r2.1<1>:f     1.469368e-38:f                               {Compacted}
(W)     bfn.0xF8 (1|M0)          r3.0<1>:ud    r2.0<0;0>:ud      r31.1<0;0>:ud     r4.6<0>:ud       {I@1} // s0&s1|s2
(W&f1.0) sel (1|M0)              r4.7<1>:d     r2.1<0;1,0>:d     12582912:d               {F@1}
(W)     bfn.0xFE (1|M0)          r5.6<1>:ud    r3.0<0;0>:ud      r38.1<0;0>:ud     r32.1<0>:ud      {I@2} // s0|s1|s2
(W)     bfn.0xEA (1|M0)          r6.5<1>:ud    r4.7<0;0>:ud      r32.7<0;0>:ud     r30.3<0>:ud      {I@2} // s0|s1&s2
(W)     bfn.0xEA (1|M0)          r7.1<1>:ud    r32.1<0;0>:ud     r32.7<0;0>:ud     r30.3<0>:ud      // s0|s1&s2
(W)     mad (1|M0)               r7.0<1>:f     r6.5<0;0>:f       r30.7<0;0>:f      r5.6<0>:f        {I@2}
(W)     mul (1|M0)               r10.0<1>:f    r7.1<0;1,0>:f     r7.1<0;1,0>:f    {I@1}
(W)     add (1|M0)               r8.0<1>:f     r7.0<0;1,0>:f     -r7.1<0;1,0>:f   {Compacted,F@2}
(W)     bfn.0xF8 (1|M0)          r9.0<1>:ud    r10.0<0;0>:ud     r30.6<0;0>:ud     r8.0<0>:ud       {A@1} // s0&s1|s2
(W)     mov (1|M0)               r31.3<1>:f    r9.0<0;1,0>:f                    {Compacted,I@1}
        goto (8|M0)                          L5104                  L5400
L5104:
        join (8|M0)                          L5152
L5120:
(W)     mul (1|M0)               r31.3<1>:f    r62.1<0;1,0>:f    r62.0<0;1,0>:f
        goto (8|M0)                          L5152                  L5400
L5152:
        join (8|M0)                          L5200
L5168:
(W)     mul (1|M0)               r31.3<1>:f    r62.1<0;1,0>:f    0.0:f
        goto (8|M0)                          L5200                  L5400
L5200:
        join (8|M0)                          L5296
L5216:
(W)     and (1|M0)               r4.6<1>:d     r62.1<0;1,0>:d    -2147483648:d
(W)     mov (1|M0)               r2.0<1>:f     qnan(0x3FFFFF):f
(W)     bfn.0xF8 (1|M0)          r3.0<1>:ud    r62.0<0;0>:ud     r2.0<0;0>:d       r4.6<0>:ud       {A@1} // s0&s1|s2
(W)     add (1|M0)               r31.3<1>:f    r62.1<0;1,0>:f    -r3.0<0;1,0>:f   {I@1}
        goto (8|M0)                          L5296                  L5400
L5296:
        join (8|M0)                          L5368
L5312:
(W)     mov (1|M0)               r2.0<1>:w     2048:w
(W&f1.1) sel (1|M0)              r3.0<1>:d     r2.0<0;1,0>:w     256:w               {A@1}
(W)     mov (1|M0)               r31.3<1>:f    r3.0<0;1,0>:ud                   {Compacted,I@1}
        goto (8|M0)                          L5368                  L5400
L5368:
        join (8|M0)                          L5400
L5384:
(W)     add (1|M0)               r31.3<1>:f    r62.1<0;1,0>:f    r62.0<0;1,0>:f
L5400:
        join (8|M0)                          L8024
L5416:
(W)     add (1|M0)               r38.2<1>:f    r31.3<0;1,0>:f    1e-06:f               {F@1}
(W)     shr (1|M0)               r38.3<1>:ud   r38.2<0;1,0>:ud   23:w               {F@1}
(W)     and (1|M0)               r38.4<1>:d    r38.2<0;1,0>:d    8388607:d
(W)     and (1|M0)               r40.0<1>:d    r38.3<0;1,0>:d    255:w               {Compacted,I@2}
(W)     bfn.0xF8 (1|M0)          r2.0<1>:ud    r38.2<0;0>:ud     r30.4<0;0>:ud     r40.0<0>:ud      {I@1} // s0&s1|s2
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r2.0<0;1,0>:d     0:w               {I@1}
(~f0.1) goto (8|M0)                          L5552                  L5552
L5520:
(W)     mov (1|M0)               r61.1<1>:d    r38.2<0;1,0>:d
        goto (8|M0)                          L5552                  L6248
L5552:
        join (8|M0)                          L6248
L5568:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r40.0<0;1,0>:d    255:w
(f0.0)  goto (8|M0)                          L6080                  L6080
L5600:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:d     r38.2<0;1,0>:d    -1:w
(f1.0)  goto (8|M0)                          L5664                  L5664
L5632:
(W)     mov (1|M0)               r61.1<1>:d    -4194304:d
        goto (8|M0)                          L5664                  L6248
L5664:
        join (8|M0)                          L6080
L5680:
(W)     mov (1|M0)               r2.1<1>:d     16777215:d
(W)     mov (1|M0)               r8.0<1>:d     1056964608:d
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r40.0<0;1,0>:d    0:w
(W)     mul (1|M0)               r2.0<1>:f     r38.2<0;1,0>:f    8.507059e+37:f               {Compacted}
(W)     bfn.0xF8 (1|M0)          r3.0<1>:ud    r38.2<0;0>:ud     r2.1<0;0>:d       r8.0<0>:d        {I@2} // s0&s1|s2
(W&f0.0) sel (1|M0)              r6.5<1>:f     r2.0<0;1,0>:f     r3.0<0;1,0>:f    {A@1}
(W)     math.rsqt (1|M0)         r4.6<1>:f     r6.5<0;1,0>:f                    {@1,$3}
(W)     mul (1|M0)               r6.6<1>:f     r4.6<0;1,0>:f     0.5:f               {$3.dst}
(W)     mul (1|M0)               r6.7<1>:f     r6.5<0;1,0>:f     r4.6<0;1,0>:f
(W)     mad (1|M0)               r5.6<1>:f     r30.5<0;0>:f      r6.6<0;0>:f       -r6.7<0>:f       {F@1}
(W)     mad (1|M0)               r9.0<1>:f     r6.7<0;0>:f       r6.7<0;0>:f       r5.6<0>:f        {F@1}
(W)     mad (1|M0)               r7.0<1>:f     r6.6<0;0>:f       r6.6<0;0>:f       r5.6<0>:f
(W)     mad (1|M0)               r9.1<1>:f     r6.5<0;0>:f       r9.0<0;0>:f       -r9.0<0>:f       {F@2}
(W)     mad (1|M0)               r38.5<1>:f    r9.0<0;0>:f       r7.0<0;0>:f       r9.1<0>:f        {F@1}
(f0.0)  goto (8|M0)                          L6016                  L6016
L5912:
(W)     shl (1|M0)               r2.0<1>:d     r38.3<0;1,0>:d    22:w               {Compacted}
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     -532676608:d               {I@1}
(W)     and (1|M0)               r4.6<1>:d     r3.0<0;1,0>:d     -8388608:d               {I@1}
(W)     add (1|M0)               r5.6<1>:d     r4.6<0;1,0>:d     1065353216:d               {I@1}
(W)     bfn.0xF8 (1|M0)          r38.2<1>:ud   r38.5<0;0>:ud     r30.4<0;0>:ud     r5.6<0>:ud       {A@1} // s0&s1|s2
(W)     mov (1|M0)               r61.1<1>:d    r38.2<0;1,0>:d                   {I@1}
        goto (8|M0)                          L6016                  L6248
L6016:
        join (8|M0)                          L6080
L6032:
(W)     mul (1|M0)               r38.2<1>:f    r38.5<0;1,0>:f    0x20000000:f               {I@3}
(W)     mov (1|M0)               r61.1<1>:d    r38.2<0;1,0>:d                   {F@1}
        goto (8|M0)                          L6080                  L6248
L6080:
        join (8|M0)                          L6248
L6096:
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r38.4<0;1,0>:d    0:w
(f0.1)  goto (8|M0)                          L6176                  L6176
L6128:
(W)     or (1|M0)                r38.2<1>:d    r38.2<0;1,0>:d    4194304:d
(W)     mov (1|M0)               r61.1<1>:d    r38.2<0;1,0>:d                   {I@1}
        goto (8|M0)                          L6176                  L6248
L6176:
        join (8|M0)                          L6248
L6192:
(W)     cmp (1|M0)    (gt)f0.1   null<1>:d     r38.2<0;1,0>:d    -1:w
(W)     mov (1|M0)               r2.0<1>:f     inf:f                               {Compacted}
(W&f0.1) sel (1|M0)              r38.2<1>:d    r2.0<0;1,0>:d     -4194304:d               {F@1}
(W)     mov (1|M0)               r61.1<1>:d    r38.2<0;1,0>:d                   {I@1}
L6248:
        join (8|M0)                          L8024
L6264:
(W)     shr (1|M0)               r2.0<1>:ud    r61.1<0;1,0>:ud   23:w               {I@2}
(W)     and (1|M0)               r38.6<1>:d    r2.0<0;1,0>:d     255:w               {Compacted,I@1}
(W)     add (1|M0)               r3.0<1>:d     r38.6<0;1,0>:d    -191:w               {Compacted,I@1}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r3.0<0;1,0>:ud    0xFFFFFF81:ud              {I@1}
(f0.0)  goto (8|M0)                          L6440                  L6440
L6328:
(W)     math.inv (1|M0)          r2.0<1>:f     r61.1<0;1,0>:f                   {$5}
(W)     mad (1|M0)               r4.6<1>:f     r32.2<0;0>:f      r2.0<0;0>:f       -r61.1<0>:f      {$5.dst}
(W)     mad (1|M0)               r2.1<1>:f     r2.0<0;0>:f       r2.0<0;0>:f       r4.6<0>:f        {F@1}
(W)     mad (1|M0)               r3.0<1>:f     r2.0<0;0>:f       r2.1<0;0>:f       r4.6<0>:f        {A@1}
(W)     mad (1|M0)               r5.6<1>:f     r32.2<0;0>:f      r3.0<0;0>:f       -r61.1<0>:f      {F@1}
(W)     mad (1|M0)               r39.0<1>:f    r3.0<0;0>:f       r2.1<0;0>:f       r5.6<0>:f        {F@1}
        goto (8|M0)                          L6440                  L7976
L6440:
        join (8|M0)                          L7976
L6456:
(W)     add (1|M0)               r2.0<1>:d     r38.6<0;1,0>:d    -255:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r2.0<0;1,0>:ud    0xFFFFFF02:ud              {I@1}
(f1.0)  goto (8|M0)                          L6560                  L6560
L6496:
(W)     and (1|M0)               r2.0<1>:d     r61.1<0;1,0>:d    2147483647:d
(W)     mov (1|M0)               r39.1<1>:f    r61.1<0;1,0>:f                   {Compacted}
(W)     add (1|M0)               r3.0<1>:d     -r2.0<0;1,0>:d    1065353216:d               {A@1}
(W)     asr (1|M0)               r38.7<1>:d    r3.0<0;1,0>:d     23:w               {Compacted,I@1}
        goto (8|M0)                          L6560                  L6976
L6560:
        join (8|M0)                          L6976
L6576:
(W)     and (1|M0)               r61.0<1>:d    r61.1<0;1,0>:d    2147483647:d
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r61.0<0;1,0>:ud   0x7F800000:ud              {I@1}
(f0.1)  goto (8|M0)                          L6976                  L7944
L6624:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r38.6<0;1,0>:d    255:w
(f0.0)  goto (8|M0)                          L6976                  L7896
L6656:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r61.0<0;1,0>:d    0:w
(f1.0)  goto (8|M0)                          L6976                  L7848
L6688:
(W)     and (1|M0)               r2.0<1>:d     r61.1<0;1,0>:d    2139095040:d
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r2.0<0;1,0>:d     0:w               {I@1}
(f0.1)  goto (8|M0)                          L6784                  L6784
L6736:
(W)     mov (2|M0)               r60.4<1>:d    r61.0<1;1,0>:d
(W)     mov (1|M0)               r39.8<2>:b    0:w
        goto (8|M0)                          L6784                  L6904
L6784:
        join (8|M0)                          L6904
L6800:
(W)     mul (1|M0)               r38.2<1>:f    r61.1<0;1,0>:f    0x4F800000:f
(W)     mov (1|M0)               r39.8<2>:b    32:w
(W)     shr (1|M0)               r2.0<1>:ud    r38.2<0;1,0>:ud   23:w               {F@1}
(W)     mov (1|M0)               r61.0<1>:f    (abs)r38.2<0;1,0>:f              {Compacted,I@6}
(W)     and (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     255:w               {Compacted,I@1}
(W)     mov (1|M0)               r60.5<1>:d    r38.2<0;1,0>:d
(W)     mov (1|M0)               r60.4<1>:d    r61.0<0;1,0>:d                   {F@1}
(W)     add (1|M0)               r38.6<1>:d    r3.0<0;1,0>:d     -32:w               {Compacted,I@3}
L6904:
        join (8|M0)                          L6976
L6920:
(W)     add (1|M0)               r2.0<1>:d     -r60.4<0;1,0>:d   1065353216:d               {I@3}
(W)     mov (1|M0)               r39.1<1>:d    r60.5<0;1,0>:d
(W)     asr (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     23:w               {Compacted,I@2}
(W)     add (1|M0)               r38.7<1>:d    r39.8<0;1,0>:ub   r3.0<0;1,0>:d    {I@1}
L6976:
        join (8|M0)                          L7848
L6992:
(W)     bfn.0xF8 (1|M0)          r4.6<1>:ud    r39.1<0;0>:ud     r31.2<0;0>:ud     r32.3<0>:ud      // s0&s1|s2
(W)     add (1|M0)               r2.0<1>:d     r38.7<0;1,0>:d    126:w               {Compacted,I@3}
        sync.nop                             null                             {Compacted,I@2}
(W)     math.inv (1|M0)          r2.2<1>:f     r4.6<0;1,0>:f                    {$7}
(W)     add (1|M0)               r2.1<1>:d     -r38.7<0;1,0>:d   -152:w
(W)     mad (1|M0)               r4.7<1>:f     r32.2<0;0>:f      r2.2<0;0>:f       -r4.6<0>:f       {$7.dst}
(W)     and (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     r2.1<0;1,0>:d    {Compacted,I@1}
(W)     mad (1|M0)               r39.3<1>:f    r2.2<0;0>:f       r2.2<0;0>:f       r4.7<0>:f        {F@1}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:d     r3.0<0;1,0>:d     0:w               {I@1}
(W)     mad (1|M0)               r39.4<1>:f    r2.2<0;0>:f       r39.3<0;0>:f      r4.7<0>:f        {F@1}
(W)     mad (1|M0)               r40.1<1>:f    r32.2<0;0>:f      r39.4<0;0>:f      -r4.6<0>:f       {F@1}
(f0.0)  goto (8|M0)                          L7400                  L7400
L7160:
(W)     add (1|M0)               r4.6<1>:d     -r38.6<0;1,0>:d   127:w               {F@1}
(W)     add (1|M0)               r2.1<1>:d     r38.6<0;1,0>:d    -254:w
(W)     asr (1|M0)               r2.2<1>:d     r4.6<0;1,0>:d     31:w               {I@2}
(W)     cmp (1|M0)    (lt)f0.1   r3.1<1>:ud    r2.1<0;1,0>:ud    0xFFFFFE85:ud              {I@2}
(W)     add (1|M0)               r2.3<1>:d     r2.2<0;1,0>:d     248:w               {I@2}
(W)     mad (1|M0)               r2.0<1>:f     r39.4<0;0>:f      r39.3<0;0>:f      r40.1<0>:f
(W)     xor (1|M0)               r3.0<1>:d     r2.3<0;1,0>:d     r2.2<0;1,0>:d    {I@1}
(W)     bfn.0xD8 (1|M0)          r5.6<1>:ud    r3.1<0;0>:ud      r3.0<0;0>:ud      r4.6<0>:ud       {I@1} // s0&s1|~s0&s2
(W)     asr (1|M0)               r5.7<1>:d     r5.6<0;1,0>:d     1:w               {I@1}
(W)     add (1|M0)               r6.5<1>:d     r5.6<0;1,0>:d     -r5.7<0;1,0>:d   {I@1}
(W)     shl (1|M0)               r6.6<1>:d     r5.7<0;1,0>:d     23:w
(W)     shl (1|M0)               r7.1<1>:d     r6.5<0;1,0>:d     23:w               {I@2}
(W)     add (1|M0)               r7.0<1>:d     r6.6<0;1,0>:d     r2.0<0;1,0>:d    {Compacted,A@1}
(W)     add (1|M0)               r8.0<1>:d     r7.1<0;1,0>:d     1065353216:d               {I@2}
(W)     mul (1|M0)               r39.0<1>:f    r7.0<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,A@1}
        goto (8|M0)                          L7400                  L7976
L7400:
        join (8|M0)                          L7848
L7416:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mad (1|M0)               r39.5<1>:f    r39.4<0;0>:f      r39.3<0;0>:f      r40.1<0>:f       {A@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     cmp (8|M0)    (ne)f0.1   null<1>:f     r40.1<0;1,0>:f    0.0:f               {A@1}
(W)     cmp (1|M0)    (ne)f0.0   r2.0<1>:f     r40.1<0;1,0>:f    0.0:f
(W&f0.1) cmp (8|M0)   (gt)f0.1   null<1>:d     r38.7<0;1,0>:d    -128:w               {F@2}
(W)     mov (1|M0)               r39.6<1>:d    -r2.0<0;1,0>:d                   {F@1}
(f0.1)  goto (8|M0)                          L7624                  L7624
L7544:
(W)     shl (1|M0)               r2.0<1>:d     r38.7<0;1,0>:d    23:w               {Compacted}
(W)     and (1|M0)               r3.1<1>:d     r39.5<0;1,0>:d    -2139095041:d
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2122317824:d               {I@2}
(W)     bfn.0xFE (1|M0)          r4.6<1>:ud    r3.1<0;0>:ud      r39.6<0;0>:ud     r32.1<0>:ud      {I@2} // s0|s1|s2
(W)     mul (1|M0)               r39.0<1>:f    r3.0<0;1,0>:f     r4.6<0;1,0>:f    {Compacted,A@1}
        goto (8|M0)                          L7624                  L7976
L7624:
        join (8|M0)                          L7848
L7640:
(W)     and (1|M0)    (eq)f0.0   null<1>:d     r39.5<0;1,0>:d    4194304:d
(W)     and (1|M0)               r4.6<1>:d     r39.5<0;1,0>:d    -2147483648:d               {F@1}
(W)     shl (1|M0)               r2.0<1>:d     r39.5<0;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               r2.1<1>:f     1.469368e-38:f                               {Compacted}
(W)     bfn.0xF8 (1|M0)          r3.0<1>:ud    r2.0<0;0>:ud      r31.1<0;0>:ud     r4.6<0>:ud       {I@1} // s0&s1|s2
(W&f0.0) sel (1|M0)              r4.7<1>:d     r2.1<0;1,0>:d     12582912:d               {F@1}
(W)     bfn.0xFE (1|M0)          r5.6<1>:ud    r3.0<0;0>:ud      r39.6<0;0>:ud     r32.1<0>:ud      {I@2} // s0|s1|s2
(W)     bfn.0xEA (1|M0)          r6.5<1>:ud    r4.7<0;0>:ud      r39.5<0;0>:ud     r30.3<0>:ud      {I@2} // s0|s1&s2
(W)     bfn.0xEA (1|M0)          r7.1<1>:ud    r32.1<0;0>:ud     r39.5<0;0>:ud     r30.3<0>:ud      // s0|s1&s2
(W)     mad (1|M0)               r7.0<1>:f     r6.5<0;0>:f       r30.7<0;0>:f      r5.6<0>:f        {I@2}
(W)     mul (1|M0)               r10.0<1>:f    r7.1<0;1,0>:f     r7.1<0;1,0>:f    {I@1}
(W)     add (1|M0)               r8.0<1>:f     r7.0<0;1,0>:f     -r7.1<0;1,0>:f   {Compacted,F@2}
(W)     bfn.0xF8 (1|M0)          r9.0<1>:ud    r10.0<0;0>:ud     r30.6<0;0>:ud     r8.0<0>:ud       {A@1} // s0&s1|s2
(W)     mov (1|M0)               r39.0<1>:f    r9.0<0;1,0>:f                    {Compacted,I@1}
        goto (8|M0)                          L7848                  L7976
L7848:
        join (8|M0)                          L7896
L7864:
(W)     or (1|M0)                r39.0<1>:d    r61.1<0;1,0>:d    2139095040:d               {F@1}
        goto (8|M0)                          L7896                  L7976
L7896:
        join (8|M0)                          L7944
L7912:
(W)     and (1|M0)               r39.0<1>:d    r61.1<0;1,0>:d    -2147483648:d
        goto (8|M0)                          L7944                  L7976
L7944:
        join (8|M0)                          L7976
L7960:
(W)     add (1|M0)               r39.0<1>:f    r61.1<0;1,0>:f    r61.1<0;1,0>:f   {I@3}
L7976:
        join (8|M0)                          L8024
L7992:
(W)     mov (1|M0)               r2.0<1>:ud    0x0:uw
(W)     send.slm (1|M0)          null     r2      r39:1   0x0            0x02008504           {A@1,$8} // wr:1+1, rd:0; store.slm.d32x1t.a32
L8024:
        join (8|M0)                          L8040
L8040:
        sync.nop                             null                             {Compacted,$8.src}
(W)     send.slm (1|M0)          r2       r29     null:0  0x0            0x0210001F           {$9} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$6.src}
(W)     mov (2|M0)               r3.10<1>:ub   r29.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$9.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$10} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     mov (1|M0)               r7.0<1>:ud    0x0:uw
(W)     send.slm (1|M0)          r41      r7      null:0  0x0            0x02108500           {A@1,$11} // wr:1+0, rd:1; load.slm.d32x1t.a32
(f1.1)  goto (8|M0)                          L13856                  L13856
L8184:
        mov (8|M0)               r2.0<1>:d     r1.0<1;1,0>:uw
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r29.6<0;1,0>:ud   0x10:uw
        shl (8|M0)               r42.0<1>:d    r2.0<1;1,0>:d     1:w               {Compacted,I@2}
        shr (8|M0)               r43.0<1>:ud   r2.0<1;1,0>:ud    31:w
        sync.nop                             null                             {Compacted,$11.src}
        addc (8|M0)              r7.0<1>:ud    r31.0<0;1,0>:ud   r42.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
(W&f0.1) sel (1|M0)              r3.0<1>:d     r4.2<0;1,0>:d     r4.4<0;1,0>:d    {$10.src}
(W&f0.1) sel (1|M0)              r4.6<1>:d     r4.3<0;1,0>:d     r4.5<0;1,0>:d
        add3 (8|M0)              r8.0<1>:ud    acc0.0<1;0>:ud    r32.0<0;0>:ud     r43.0<1>:ud      {I@4}
        addc (8|M0)              r9.0<1>:ud    r42.0<1;1,0>:ud   r3.0<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        mov (8|M0)               r14.0<2>:d    r7.0<1;1,0>:d
        add3 (8|M0)              r10.0<1>:ud   acc0.0<1;0>:ud    r43.0<1;0>:ud     r4.6<0>:ud       {I@4}
        addc (8|M0)              r11.0<1>:ud   r7.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted}
        mov (8|M0)               r14.1<2>:d    r8.0<1;1,0>:d                    {I@5}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r2       r14     null:0  0x0            0x04100B80           {A@2,$12} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r16.1<2>:ud   r12.0<1;1,0>:ud   r8.0<1;1,0>:ud   {Compacted,I@1}
        mov (8|M0)               r16.0<2>:d    r11.0<1;1,0>:d
        addc (8|M0)              r18.0<1>:ud   r9.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r13      r16     null:0  0x0            0x04100B80           {A@2,$13} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               r19.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r20.0<2>:d    r9.0<1;1,0>:d
        mov (8|M0)               r20.1<2>:d    r10.0<1;1,0>:d
        add (8|M0)               r22.1<2>:ud   r19.0<1;1,0>:ud   r10.0<1;1,0>:ud  {Compacted,I@3}
        mov (8|M0)               r22.0<2>:d    r18.0<1;1,0>:d
        send.ugm (8|M0)          r3       r20     null:0  0x0            0x04100B80           {A@3,$14} // wr:2+0, rd:1; load.ugm.d16u32.a64
        send.ugm (8|M0)          r7       r22     null:0  0x0            0x04100B80           {A@1,$15} // wr:2+0, rd:1; load.ugm.d16u32.a64
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r4.6<1>:f     r30.0<0;1,0>:ud                  {Compacted}
        send.ugm (8|M0)          r8       r37     null:0  a0.0        0x22100500           {ExBSO,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mov (8|M0)               acc0.0<1>:d   r2.0<2;1,0>:uw                   {$12.dst}
        shl (8|M0)               r11.0<1>:d    acc0.0<1;1,0>:d   16:w
        mov (8|M0)               acc0.0<1>:d   r13.0<2;1,0>:uw                  {$13.dst}
        sync.nop                             null                             {Compacted,$11.dst}
        mul (8|M0)               r16.0<1>:f    r41.0<0;1,0>:f    r11.0<1;1,0>:f   {Compacted,I@2}
        shl (8|M0)               r12.0<1>:d    acc0.0<1;1,0>:d   16:w
        shr (8|M0)               r14.0<1>:ud   r16.0<1;1,0>:ud   16:w               {F@1}
        mul (8|M0)               r9.0<1>:f     r41.0<0;1,0>:f    r12.0<1;1,0>:f   {Compacted,I@2}
        and (8|M0)               acc0.0<1>:d   r14.0<1;1,0>:d    1:w               {Compacted,I@1}
        shr (8|M0)               r15.0<1>:ud   r9.0<1;1,0>:ud    16:w               {F@1}
        mov (8|M0)               r17.0<1>:d    r3.0<2;1,0>:uw                   {$14.dst}
        and (8|M0)               acc2.0<1>:d   r15.0<1;1,0>:d    1:w               {Compacted,I@2}
        add3 (8|M0)              acc0.0<1>:d   acc0.0<1;0>:d     r16.0<1;0>:d      32767:w
        mov (8|M0)               r13.0<1>:d    r7.0<2;1,0>:uw                   {$15.dst}
        add3 (8|M0)              acc2.0<1>:d   acc2.0<1;0>:d     r9.0<1;0>:d       32767:w
        shl (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    16:w               {Compacted,I@5}
        and (8|M0)               r10.0<1>:d    acc0.0<1;1,0>:d   -65536:d
        shl (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    16:w               {Compacted,I@4}
        and (8|M0)               r2.0<1>:d     acc2.0<1;1,0>:d   -65536:d
        mul (8|M0)               r12.0<1>:f    r10.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,I@3}
        mul (8|M0)               r20.0<1>:f    r2.0<1;1,0>:f     r13.0<1;1,0>:f   {Compacted,I@1}
        mul (8|M0)               r48.0<1>:f    r8.0<1;1,0>:f     r4.6<0;1,0>:f    {Compacted,$0.dst}
        shr (8|M0)               r18.0<1>:ud   r12.0<1;1,0>:ud   16:w               {F@3}
        shr (8|M0)               r11.0<1>:ud   r20.0<1;1,0>:ud   16:w               {F@2}
        cmp (8|M0)    (gt)f1.0   null<1>:f     (abs)r48.0<1;1,0>:f  10000.0:f            {F@1}
        and (8|M0)               acc0.0<1>:d   r18.0<1;1,0>:d    1:w               {Compacted,I@2}
        and (8|M0)               acc2.0<1>:d   r11.0<1;1,0>:d    1:w               {Compacted,I@2}
        add3 (8|M0)              r44.0<1>:d    acc0.0<1;0>:d     r12.0<1;0>:d      32767:w
        add3 (8|M0)              r45.0<1>:d    acc2.0<1;0>:d     r20.0<1;0>:d      32767:w
        mov (8|M0)               r46.0<1>:f    (abs)r48.0<1;1,0>:f              {Compacted}
        and (8|M0)               r44.0<1>:d    r44.0<1;1,0>:d    -65536:d               {I@2}
        and (8|M0)               r45.0<1>:d    r45.0<1;1,0>:d    -65536:d               {I@2}
(f1.0)  goto (8|M0)                          L9560                  L9560
L9000:
        add (8|M0)               acc0.0<1>:f   r48.0<1;1,0>:f    0x3FC90FDB:f
(W)     mov (1|M0)               r4.6<1>:ud    0x3EA2F983:ud
(W)     mov (1|M0)               r3.0<1>:ud    0x4B400000:ud
(W)     mov (1|M0)               r4.7<1>:ud    0xC0490000:ud
        mad (8|M0)               r7.0<1>:f     r3.0<0;0>:f       acc0.0<1;0>:f     r4.6<0>:f        {Compacted,I@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xBA7DA000:ud
        shl (8|M0)               r10.0<1>:d    r7.0<1;1,0>:d     31:w               {Compacted,F@1}
        add (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     0xCB400000:f               {Compacted}
(W)     mov (1|M0)               r5.7<1>:ud    0xB4222000:ud
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -0.5:f               {Compacted}
(W)     mov (1|M0)               r8.0<1>:ud    0xACB4611A:ud
        mad (8|M0)               acc1.0<1>:f   r48.0<1;0>:f      acc0.0<1;0>:f     r4.7<0>:f        {Compacted,I@5}
(W)     mov (1|M0)               r2.0<1>:ud    0x362EDEF8:ud
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r5.6<0>:f        {I@5}
(W)     mov (1|M0)               r2.1<1>:ud    0xB94FB7FF:ud
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r5.7<0>:f        {I@4}
(W)     mov (1|M0)               r2.2<1>:ud    0x3C08876A:ud
        mad (8|M0)               r9.0<1>:f     acc1.0<1;0>:f     acc0.0<1;0>:f     r8.0<0>:f        {I@4}
        mad (8|M0)               r14.0<1>:f    r3.0<0;0>:f       (abs)r48.0<1;0>:f  r4.6<0>:f
        mul (8|M0)               r16.0<1>:f    r9.0<1;1,0>:f     r9.0<1;1,0>:f    {Compacted,F@2}
        shl (8|M0)               r15.0<1>:d    r14.0<1;1,0>:d    31:w               {Compacted,F@2}
        add (8|M0)               acc0.0<1>:f   r14.0<1;1,0>:f    0xCB400000:f               {Compacted}
        xor (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    r9.0<1;1,0>:d    {Compacted}
        mad (8|M0)               acc1.0<1>:f   r2.1<0;0>:f       r16.0<1;0>:f      r2.0<0>:f        {Compacted,A@2}
        mad (8|M0)               acc2.0<1>:f   (abs)r48.0<1;0>:f  acc0.0<1;0>:f    r4.7<0>:f
(W)     mov (1|M0)               r2.3<1>:ud    0xBE2AAAA6:ud
        mad (8|M0)               acc1.0<1>:f   r2.2<0;0>:f       acc1.0<1;0>:f     r16.0<1>:f       {Compacted,I@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     acc0.0<1;0>:f     r5.6<0>:f
        mad (8|M0)               acc1.0<1>:f   r2.3<0;0>:f       acc1.0<1;0>:f     r16.0<1>:f       {Compacted,I@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     acc0.0<1;0>:f     r5.7<0>:f
        mul (8|M0)               acc1.0<1>:f   r16.0<1;1,0>:f    acc1.0<1;1,0>:f
        mad (8|M0)               r11.0<1>:f    acc2.0<1;0>:f     acc0.0<1;0>:f     r8.0<0>:f
        mad (8|M0)               r13.0<1>:f    r10.0<1;0>:f      acc1.0<1;0>:f     r10.0<1>:f       {Compacted}
        mul (8|M0)               r20.0<1>:f    r11.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted,F@2}
        shr (8|M0)               r7.0<1>:ud    r13.0<1;1,0>:ud   16:w               {F@2}
        mad (8|M0)               acc0.0<1>:f   r2.1<0;0>:f       r20.0<1;0>:f      r2.0<0>:f        {Compacted,F@1}
        and (8|M0)               acc2.0<1>:d   r7.0<1;1,0>:d     1:w               {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   r2.2<0;0>:f       acc0.0<1;0>:f     r20.0<1>:f       {Compacted}
        add (8|M0)               r47.0<1>:d    acc2.0<1;1,0>:d   r13.0<1;1,0>:d
        mad (8|M0)               acc0.0<1>:f   r2.3<0;0>:f       acc0.0<1;0>:f     r20.0<1>:f       {Compacted}
        xor (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r20.0<1;1,0>:f    acc0.0<1;1,0>:f
        mad (8|M0)               r12.0<1>:f    r15.0<1;0>:f      acc0.0<1;0>:f     r15.0<1>:f       {Compacted,I@1}
        bfn.0x78 (8|M0)          r50.0<1>:ud   r48.0<1;0>:ud     r30.3<0;0>:ud     r12.0<1>:ud      {F@1} // (~s0|~s1)^~s2
        goto (8|M0)                          L9560                  L12848
L9560:
        join (8|M0)                          L12848
L9576:
        bfn.0xF8 (8|M0)          r2.0<1>:ud    r46.0<1;0>:ud     r30.4<0;0>:ud     r32.1<0>:ud      // s0&s1|s2
        shr (8|M0)               r8.0<1>:ud    r46.0<1;1,0>:ud   23:w
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x63AB:uw              {I@2}
        mach (8|M0)              r3.0<1>:d     r2.0<1;1,0>:d     -28220501:d
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x63AB:uw
        mach (8|M0)              r7.0<1>:d     r2.0<1;1,0>:ud    0xFE5163AB:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x9041:uw
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:d     1011060801:d
(W)     mov (1|M0)               r4.12<1>:hf   -qnan(0x1E0):hf
        addc (8|M0)              r10.0<1>:ud   r9.0<1;1,0>:ud    r7.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
(W)     mov (1|M0)               r4.7<1>:f     0x33A22168:f
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x9041:uw
        mach (8|M0)              r12.0<1>:d    r2.0<1;1,0>:ud    0x3C439041:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x9599:uw
        add (8|M0)               r13.0<1>:d    r12.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r14.0<1>:d    r2.0<1;1,0>:d     -614296167:d
(W)     mov (1|M0)               r39.7<1>:f    0x3D2AAAAB:f
        addc (8|M0)              r15.0<1>:ud   r13.0<1;1,0>:ud   r14.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
(W)     mov (1|M0)               r40.2<1>:f    0xBAB60B60:f
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x9599:uw
        mach (8|M0)              r17.0<1>:d    r2.0<1;1,0>:ud    0xDB629599:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0xDDC0:uw
        add (8|M0)               r18.0<1>:d    r17.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r7.0<1>:d     r2.0<1;1,0>:d     -181084736:d
        add (8|M0)               r16.0<1>:d    -r8.0<1;1,0>:d    24:w               {Compacted}
        addc (8|M0)              r19.0<1>:ud   r18.0<1;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        and (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    31:w               {Compacted,I@2}
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0xDDC0:uw
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:ud    0xF534DDC0:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x57D1:uw
        add (8|M0)               r12.0<1>:d    r9.0<1;1,0>:d     r20.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r13.0<1>:d    r2.0<1;1,0>:d     -64530479:d
(W)     mov (1|M0)               r40.3<1>:f    2.48006e-05:f
        addc (8|M0)              r21.0<1>:ud   r12.0<1;1,0>:ud   r13.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
(W)     mov (1|M0)               r40.4<1>:f    0xB492923A:f
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x57D1:uw
        mach (8|M0)              r14.0<1>:d    r2.0<1;1,0>:ud    0xFC2757D1:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x1529:uw
        add (8|M0)               r17.0<1>:d    r14.0<1;1,0>:d    r22.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r7.0<1>:d     r2.0<1;1,0>:d     1313084713:d
(W)     mov (1|M0)               r40.5<1>:f    0xAD47D74E:f
        addc (8|M0)              r23.0<1>:ud   r17.0<1;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        add (8|M0)               r17.0<1>:d    r8.0<1;1,0>:d     -120:w               {Compacted}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x1529:uw
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:ud    0x4E441529:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x836E:uw
        add (8|M0)               r18.0<1>:d    r9.0<1;1,0>:d     r24.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r12.0<1>:d    r2.0<1;1,0>:d     -1560706194:d
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r17.0<1;1,0>:ud   0x1F:uw
        addc (8|M0)              r25.0<1>:ud   r18.0<1;1,0>:ud   r12.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
        and (8|M0)               r20.0<1>:d    r17.0<1;1,0>:d    31:w               {Compacted}
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x836E:uw
        mach (8|M0)              r13.0<1>:d    r2.0<1;1,0>:ud    0xA2F9836E:ud              {AccWrEn}
(f1.1)  sel (8|M0)               acc2.0<1>:d   r4.12<0;1,0>:w    0:w               {F@7}
        add (8|M0)               r14.0<1>:d    r13.0<1;1,0>:d    r26.0<1;1,0>:d   {Compacted,I@2}
        add3 (8|M0)              r13.0<1>:d    acc2.0<1;0>:d     r8.0<1;0>:d       -120:w
(f1.1)  sel (8|M0)               r27.0<1>:d    r19.0<1;1,0>:d    r21.0<1;1,0>:d
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r13.0<1;1,0>:ud   0x1F:uw              {I@2}
(f1.1)  sel (8|M0)               r28.0<1>:d    r15.0<1;1,0>:d    r19.0<1;1,0>:d
(f1.1)  sel (8|M0)               r18.0<1>:d    r3.0<1;1,0>:d     r10.0<1;1,0>:d
(f1.1)  sel (8|M0)               r12.0<1>:d    r10.0<1;1,0>:d    r15.0<1;1,0>:d
(f0.0)  sel (8|M0)               r19.0<1>:d    r4.12<0;1,0>:w    0:w
(f1.1)  sel (8|M0)               r7.0<1>:d     r23.0<1;1,0>:d    r25.0<1;1,0>:d
        add3 (8|M0)              r3.0<1>:d     r19.0<1;0>:d      acc2.0<1;0>:d     r17.0<1>:d       {I@2}
(f1.1)  sel (8|M0)               r9.0<1>:d     r21.0<1;1,0>:d    r23.0<1;1,0>:d
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r3.0<1;1,0>:ud    0x1F:uw              {I@2}
(f1.1)  mov (8|M0)               r14.0<1>:f    r25.0<1;1,0>:f
(f0.0)  mov (8|M0)               r14.0<1>:f    r7.0<1;1,0>:f
(f0.0)  mov (8|M0)               r7.0<1>:f     r9.0<1;1,0>:f                    {I@2}
(f1.0)  sel (8|M0)               acc2.0<1>:d   r4.12<0;1,0>:w    0:w
(f0.0)  mov (8|M0)               r9.0<1>:f     r27.0<1;1,0>:f
        add3 (8|M0)              r10.0<1>:d    acc2.0<1;0>:d     r19.0<1;0>:d      r13.0<1>:d
(f0.0)  mov (8|M0)               r27.0<1>:f    r28.0<1;1,0>:f
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r10.0<1;1,0>:ud   0x1F:uw              {A@1}
(f1.0)  mov (8|M0)               r14.0<1>:f    r7.0<1;1,0>:f                    {F@3}
(f1.0)  mov (8|M0)               r7.0<1>:f     r9.0<1;1,0>:f                    {F@3}
(f1.0)  mov (8|M0)               r9.0<1>:f     r27.0<1;1,0>:f                   {F@3}
(~f0.0) mov (8|M0)               r18.0<1>:f    r12.0<1;1,0>:f
(f0.0)  mov (8|M0)               r28.0<1>:f    r12.0<1;1,0>:f
(f1.1)  sel (8|M0)               r11.0<1>:d    r7.0<1;1,0>:d     r14.0<1;1,0>:d   {F@4}
(f1.1)  sel (8|M0)               r15.0<1>:d    r4.12<0;1,0>:w    0:w
(f1.1)  sel (8|M0)               r12.0<1>:d    r9.0<1;1,0>:d     r7.0<1;1,0>:d    {A@1}
        shl (8|M0)               r21.0<1>:d    r11.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted,I@3}
        cmp (8|M0)    (eq)f0.0   null<1>:d     r15.0<1;1,0>:d    -r10.0<1;1,0>:d  {I@3}
        shr (8|M0)               r22.0<1>:ud   r12.0<1;1,0>:ud   r16.0<1;1,0>:d   {I@3}
(f1.0)  mov (8|M0)               r27.0<1>:f    r28.0<1;1,0>:f
        or (8|M0)                r21.0<1>:d    r21.0<1;1,0>:d    r22.0<1;1,0>:d   {Compacted,I@1}
(~f1.0) mov (8|M0)               r18.0<1>:f    r28.0<1;1,0>:f
(f1.1)  sel (8|M0)               r2.0<1>:d     r27.0<1;1,0>:d    r9.0<1;1,0>:d    {F@2}
(f0.0)  sel (8|M0)               r7.0<1>:d     r11.0<1;1,0>:d    r21.0<1;1,0>:d   {I@2}
        shl (8|M0)               r13.0<1>:d    r12.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted}
(f1.1)  sel (8|M0)               r3.0<1>:d     r18.0<1;1,0>:d    r27.0<1;1,0>:d   {F@1}
        shr (8|M0)               r14.0<1>:ud   r2.0<1;1,0>:ud    r16.0<1;1,0>:d   {I@4}
        shr (8|M0)               r8.0<1>:ud    r7.0<1;1,0>:ud    29:w               {I@4}
        shr (8|M0)               r16.0<1>:ud   r3.0<1;1,0>:ud    r16.0<1;1,0>:d   {I@3}
        or (8|M0)                r13.0<1>:d    r13.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted,I@3}
        and (8|M0)               r3.0<1>:d     r8.0<1;1,0>:d     1:w               {Compacted,I@3}
(f0.0)  mov (8|M0)               r13.0<1>:f    r12.0<1;1,0>:f                   {I@2}
        shl (8|M0)               r9.0<1>:d     r7.0<1;1,0>:d     2:w               {Compacted}
        mov (8|M0)               r24.0<1>:d    -r3.0<1;1,0>:d                   {I@2}
        shr (8|M0)               acc2.0<1>:ud  r13.0<1;1,0>:ud   30:w               {F@1}
        shl (8|M0)               r20.0<1>:d    r2.0<1;1,0>:d     r20.0<1;1,0>:d   {Compacted}
        bfn.0x1E (8|M0)          r14.0<1>:ud   r9.0<1;0>:ud      acc2.0<1;0>:ud    r24.0<1>:ud      {I@3} // (s0|s1)^s2
        or (8|M0)                r20.0<1>:d    r20.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@2}
(f0.0)  mov (8|M0)               r20.0<1>:f    r2.0<1;1,0>:f                    {I@1}
        lzd (8|M0)               r2.0<1>:ud    r14.0<1;1,0>:ud                  {F@1}
        shl (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               acc2.0<1>:ud  r20.0<1;1,0>:ud   30:w
        add (8|M0)               r12.0<1>:d    r2.0<1;1,0>:d     1:w               {Compacted,I@3}
        shl (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    2:w               {Compacted}
        bfn.0x78 (8|M0)          r15.0<1>:ud   r2.0<1;0>:ud      r30.2<0;0>:ud     r30.2<0>:ud      // (~s0|~s1)^~s2
        bfn.0x1E (8|M0)          r11.0<1>:ud   r13.0<1;0>:ud     acc2.0<1;0>:ud    r24.0<1>:ud      {I@5} // (s0|s1)^s2
        and (8|M0)               acc2.0<1>:d   r12.0<1;1,0>:d    31:w               {Compacted,I@4}
        xor (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    r24.0<1;1,0>:d   {Compacted,I@4}
        shr (8|M0)               r16.0<1>:ud   r11.0<1;1,0>:ud   r15.0<1;1,0>:d   {I@3}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    acc2.0<1;1,0>:d
        shl (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    acc2.0<1;1,0>:d
        shr (8|M0)               r20.0<1>:ud   r20.0<1;1,0>:ud   r15.0<1;1,0>:d   {I@4}
        shl (8|M0)               r10.0<1>:d    r8.0<1;1,0>:d     31:w               {Compacted}
        or (8|M0)                r14.0<1>:d    r14.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@4}
        or (8|M0)                r8.0<1>:d     r11.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted,I@3}
        shr (8|M0)               r13.0<1>:ud   r14.0<1;1,0>:ud   9:w               {I@2}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    23:w               {Compacted}
        shr (8|M0)               r19.0<1>:ud   r8.0<1;1,0>:ud    9:w               {I@3}
        shl (8|M0)               r9.0<1>:d     r2.0<1;1,0>:d     23:w               {Compacted}
        or (8|M0)                r14.0<1>:d    r14.0<1;1,0>:d    r19.0<1;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r17.0<1>:f    0.5:f                               {Compacted}
        lzd (8|M0)               r16.0<1>:ud   r14.0<1;1,0>:ud                  {I@1}
        add (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    -r9.0<1;1,0>:d   {Compacted}
        add (8|M0)               acc2.0<1>:d   r16.0<1;1,0>:d    1:w               {Compacted,I@2}
        bfn.0x78 (8|M0)          r11.0<1>:ud   r16.0<1;0>:ud     r30.2<0;0>:ud     r30.2<0>:ud      // (~s0|~s1)^~s2
        and (8|M0)               acc2.0<1>:d   acc2.0<1;1,0>:d   31:w
        shr (8|M0)               r11.0<1>:ud   r8.0<1;1,0>:ud    r11.0<1;1,0>:d   {I@2}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    acc2.0<1;1,0>:d
        add3 (8|M0)              acc2.0<1>:d   r2.0<1;0>:d       r16.0<1;0>:d      1:w
        add3 (8|M0)              r18.0<1>:d    r13.0<1;0>:d      r10.0<1;0>:d      r17.0<0>:d       {F@1}
        or (8|M0)                r14.0<1>:d    r14.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@3}
(W)     mov (1|M0)               r4.6<1>:f     0x3FC90FDA:f
(W)     mov (1|M0)               r9.0<1>:f     -4.056482e+31:f                               {Compacted}
        shl (8|M0)               r22.0<1>:d    acc2.0<1;1,0>:d   23:w
        mul (8|M0)               acc2.0<1>:f   r18.0<1;1,0>:f    0x3FC90FDA:f               {A@1}
        shr (8|M0)               r14.0<1>:ud   r14.0<1;1,0>:ud   9:w
(W)     mov (1|M0)               r13.0<1>:f    1.0:f                               {Compacted}
        mad (8|M0)               acc3.0<1>:f   -acc2.0<1;0>:f    r18.0<1;0>:f      r4.6<0>:f        {F@4}
        add3 (8|M0)              r14.0<1>:d    r14.0<1;0>:d      -r22.0<1;0>:d     r9.0<0>:d        {A@1}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r18.0<1;0>:f      r4.7<0>:f        {Compacted}
        shr (8|M0)               r9.0<1>:ud    r7.0<1;1,0>:ud    30:w
        add3 (8|M0)              r15.0<1>:d    r14.0<1;0>:d      r10.0<1;0>:d      r13.0<0>:d       {A@2}
        add (8|M0)               r51.0<1>:d    r3.0<1;1,0>:d     r9.0<1;1,0>:d    {Compacted,I@2}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r15.0<1;0>:f      r4.6<0>:f        {Compacted,I@2}
        and (8|M0)    (eq)f1.0   null<1>:d     r51.0<1;1,0>:d    1:w               {I@1}
        add (8|M0)               r49.0<1>:f    acc2.0<1;1,0>:f   acc3.0<1;1,0>:f
(W)     mov (1|M0)               r40.6<1>:f    0x310F74F6:f
        add (8|M0)               acc2.0<1>:f   r49.0<1;1,0>:f    -acc2.0<1;1,0>:f {F@2}
(W)     mov (1|M0)               r40.7<1>:f    0x3E2AAAAB:f
(W)     mov (1|M0)               r41.1<1>:f    8.333332e-03:f
(W)     mov (1|M0)               r41.2<1>:f    0xB95009D4:f
(W)     mov (1|M0)               r41.3<1>:f    2.725e-06:f
(W)     mov (1|M0)               r41.4<1>:f    1.589691e-10:f
(W)     mov (1|M0)               r41.5<1>:f    -2.505076e-08:f
        mul (8|M0)               r54.0<1>:f    r49.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted}
        add (8|M0)               r52.0<1>:f    acc3.0<1;1,0>:f   -acc2.0<1;1,0>:f
(f1.0)  goto (8|M0)                          L12008                  L12008
L11872:
        mad (8|M0)               acc0.0<1>:f   r41.5<0;0>:f      r54.0<1;0>:f      r41.4<0>:f       {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   r49.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r41.3<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r41.2<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r41.1<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    -acc1.0<1;1,0>:f {F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r52.0<1;0>:f      r30.5<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   -r52.0<1;0>:f     acc0.0<1;0>:f     r54.0<1>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r40.7<0>:f
        add (8|M0)               acc0.0<1>:f   r49.0<1;1,0>:f    -acc0.0<1;1,0>:f
        mov (8|M0)               r53.0<1>:f    -acc0.0<1;1,0>:f                 {Compacted}
        goto (8|M0)                          L12008                  L12264
L12008:
        join (8|M0)                          L12264
L12024:
        mad (8|M0)               acc0.0<1>:f   r40.6<0;0>:f      r54.0<1;0>:f      r40.5<0>:f
        mov (8|M0)               r3.0<1>:f     (abs)r49.0<1;1,0>:f              {Compacted}
        mad (8|M0)               acc0.0<1>:f   r40.4<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        add (8|M0)               r10.0<1>:d    r3.0<1;1,0>:d     -1050253722:d               {F@2}
        mad (8|M0)               acc0.0<1>:f   r40.3<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r3.0<1;1,0>:ud    0x3F480000:ud
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r10.0<1;1,0>:ud   0xAE6667:ud              {I@2}
        mad (8|M0)               acc0.0<1>:f   r40.2<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        add (8|M0)               r7.0<1>:d     r3.0<1;1,0>:d     -16777216:d
        mad (8|M0)               acc0.0<1>:f   r39.7<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r52.0<1;1,0>:f    -r49.0<1;1,0>:f  {Compacted}
(f1.1)  sel (8|M0)               r17.0<1>:f    r7.0<1;1,0>:f     0.0:f               {I@1}
        mul (8|M0)               acc0.0<1>:f   r54.0<1;1,0>:f    acc0.0<1;1,0>:f
(f0.0)  mov (8|M0)               r17.0<1>:ud   0x3E900000:ud                              {F@2}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r54.0<1>:f
        mad (8|M0)               acc1.0<1>:f   -r17.0<1;0>:f     r54.0<1;0>:f      r30.5<0>:f       {Compacted,I@1}
        add (8|M0)               acc2.0<1>:f   -r17.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               r53.0<1>:f    acc2.0<1;1,0>:f   acc0.0<1;1,0>:f
L12264:
        join (8|M0)                          L12848
L12280:
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r46.0<1;1,0>:ud   0x7F7FFFFF:ud
        shl (8|M0)               r8.0<1>:d     r51.0<1;1,0>:d    30:w               {Compacted}
        bfn.0x78 (8|M0)          r2.0<1>:ud    r8.0<1;0>:ud      r30.3<0;0>:ud     r53.0<1>:ud      {A@1} // (~s0|~s1)^~s2
(f0.0)  mov (8|M0)               r2.0<1>:f     qnan(0x0):f                               {I@1}
        and (8|M0)               r55.0<1>:d    r8.0<1;1,0>:d     -2147483648:d
        shr (8|M0)               r3.0<1>:ud    r2.0<1;1,0>:ud    16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     1:w               {Compacted,I@1}
        add (8|M0)               r47.0<1>:d    acc0.0<1;1,0>:d   r2.0<1;1,0>:d
(f1.0)  goto (8|M0)                          L12664                  L12664
L12408:
        mad (8|M0)               acc0.0<1>:f   r40.6<0;0>:f      r54.0<1;0>:f      r40.5<0>:f       {A@2}
        mov (8|M0)               r3.0<1>:f     (abs)r49.0<1;1,0>:f              {Compacted}
        mad (8|M0)               acc0.0<1>:f   r40.4<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        add (8|M0)               r10.0<1>:d    r3.0<1;1,0>:d     -1050253722:d               {F@2}
        mad (8|M0)               acc0.0<1>:f   r40.3<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r3.0<1;1,0>:ud    0x3F480000:ud
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r10.0<1;1,0>:ud   0xAE6667:ud              {I@2}
        mad (8|M0)               acc0.0<1>:f   r40.2<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        add (8|M0)               r7.0<1>:d     r3.0<1;1,0>:d     -16777216:d
        mad (8|M0)               acc0.0<1>:f   r39.7<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r52.0<1;1,0>:f    -r49.0<1;1,0>:f  {Compacted}
(f1.1)  sel (8|M0)               r17.0<1>:f    r7.0<1;1,0>:f     0.0:f               {I@1}
        mul (8|M0)               acc0.0<1>:f   r54.0<1;1,0>:f    acc0.0<1;1,0>:f
(f1.0)  mov (8|M0)               r17.0<1>:ud   0x3E900000:ud                              {F@2}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r54.0<1>:f
        mad (8|M0)               acc1.0<1>:f   -r17.0<1;0>:f     r54.0<1;0>:f      r30.5<0>:f       {Compacted,I@1}
        add (8|M0)               acc2.0<1>:f   -r17.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               r56.0<1>:f    acc2.0<1;1,0>:f   acc0.0<1;1,0>:f
        goto (8|M0)                          L12664                  L12792
L12664:
        join (8|M0)                          L12792
L12680:
        mad (8|M0)               acc0.0<1>:f   r41.5<0;0>:f      r54.0<1;0>:f      r41.4<0>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r49.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r41.3<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r41.2<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r41.1<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    -acc1.0<1;1,0>:f {F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r52.0<1;0>:f      r30.5<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   -r52.0<1;0>:f     acc0.0<1;0>:f     r54.0<1>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r40.7<0>:f
        add (8|M0)               r56.0<1>:f    r49.0<1;1,0>:f    -acc0.0<1;1,0>:f
L12792:
        join (8|M0)                          L12848
L12808:
        xor (8|M0)               r8.0<1>:d     r48.0<1;1,0>:d    r56.0<1;1,0>:d   {Compacted,F@1}
        bfn.0x96 (8|M0)          r2.0<1>:ud    r8.0<1;0>:ud      r55.0<1;0>:ud     r46.0<1>:ud      {I@1} // s0^s1^s2
(~f0.0) sel (8|M0)               r50.0<1>:d    r2.0<1;1,0>:d     2143289344:d               {I@1}
L12848:
        join (8|M0)                          L13856
L12864:
        shr (8|M0)               r8.0<1>:ud    r50.0<1;1,0>:ud   16:w               {I@2}
        add (8|M0)               r57.0<1>:d    r47.0<1;1,0>:d    32767:w
        and (8|M0)               acc0.0<1>:d   r8.0<1;1,0>:d     1:w               {Compacted,I@2}
        and (8|M0)               r57.0<1>:d    r57.0<1;1,0>:d    -65536:d               {I@2}
        add3 (8|M0)              r58.0<1>:d    r50.0<1;0>:d      acc0.0<1;0>:d     32767:w
        and (8|M0)               r58.0<1>:d    r58.0<1;1,0>:d    -65536:d               {I@1}
(f0.1)  goto (8|M0)                          L13120                  L13120
L12968:
(W)     shl (1|M0)               r2.0<1>:d     r29.6<0;1,0>:d    7:w               {Compacted}
(W)     shl (1|M0)               r2.1<1>:d     r30.0<0;1,0>:d    10:w               {Compacted}
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     -2048:w               {Compacted,I@2}
(W)     addc (1|M0)              r7.0<1>:ud    r2.1<0;1,0>:ud    r3.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r4.6<1>:d     r7.0<0;1,0>:d     1:w               {Compacted,I@2}
(W)     shr (1|M0)               r4.7<1>:ud    r7.0<0;1,0>:ud    31:w
(W)     shl (1|M0)               r5.6<1>:d     r8.0<0;1,0>:d     1:w               {Compacted,I@3}
(W)     addc (1|M0)              r59.0<1>:ud   r5.2<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@3}
(W)     or (1|M0)                r9.0<1>:d     r5.6<0;1,0>:d     r4.7<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r41.6<1>:ud   r10.0<0;0>:ud     r5.3<0;0>:ud      r9.0<0>:ud       {I@1}
        goto (8|M0)                          L13120                  L13272
L13120:
        join (8|M0)                          L13272
L13136:
(W)     mul (1|M0)               r2.0<1>:d     r29.1<0;1,0>:d    3072:w
(W)     shl (1|M0)               r3.2<1>:d     r29.6<0;1,0>:d    8:w
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     1:w               {Compacted,I@2}
(W)     shr (1|M0)               r4.6<1>:ud    r2.0<0;1,0>:ud    31:w
(W)     addc (1|M0)              r3.0<1>:ud    r2.1<0;1,0>:ud    r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r59.0<1>:ud   r3.0<0;1,0>:ud    r3.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     add3 (1|M0)              r3.1<1>:ud    r7.0<0;0>:ud      r4.6<0;0>:ud      r5.1<0>:ud       {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r41.6<1>:ud   r8.0<0;1,0>:ud    r3.1<0;1,0>:ud   {I@1}
L13272:
        join (8|M0)                          L13856
L13288:
        mul (8|M0)               r8.0<1>:f     r44.0<1;1,0>:f    r57.0<1;1,0>:f   {Compacted,I@2}
        mul (8|M0)               r9.0<1>:f     r45.0<1;1,0>:f    r58.0<1;1,0>:f   {Compacted}
        shr (8|M0)               r2.0<1>:ud    r8.0<1;1,0>:ud    16:w               {F@2}
        shr (8|M0)               r14.0<1>:ud   r9.0<1;1,0>:ud    16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     1:w               {Compacted,I@2}
        and (8|M0)               acc2.0<1>:d   r14.0<1;1,0>:d    1:w               {Compacted,I@2}
        add3 (8|M0)              acc0.0<1>:d   acc0.0<1;0>:d     r8.0<1;0>:d       32767:w
        add3 (8|M0)              acc2.0<1>:d   acc2.0<1;0>:d     r9.0<1;0>:d       32767:w
        and (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   -65536:d
        and (8|M0)               r7.0<1>:d     acc2.0<1;1,0>:d   -65536:d
        mul (8|M0)               r9.0<1>:f     r45.0<1;1,0>:f    r57.0<1;1,0>:f   {Compacted,I@3}
        add (8|M0)               r12.0<1>:f    r3.0<1;1,0>:f     -r7.0<1;1,0>:f   {Compacted,A@1}
        shr (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud    16:w               {A@1}
        shr (8|M0)               r10.0<1>:ud   r12.0<1;1,0>:ud   16:w
        and (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     1:w               {Compacted,I@2}
        and (8|M0)               acc2.0<1>:d   r10.0<1;1,0>:d    1:w               {Compacted,I@2}
        add3 (8|M0)              acc0.0<1>:d   acc0.0<1;0>:d     r9.0<1;0>:d       32767:w
        add3 (8|M0)              r11.0<1>:d    acc2.0<1;0>:d     r12.0<1;0>:d      32767:w
        mul (8|M0)               r12.0<1>:f    r44.0<1;1,0>:f    r58.0<1;1,0>:f   {Compacted,I@1}
        and (8|M0)               r7.0<1>:d     acc0.0<1;1,0>:d   -65536:d
        shr (8|M0)               r10.0<1>:ud   r12.0<1;1,0>:ud   16:w               {F@1}
        addc (8|M0)              r2.0<1>:ud    r59.0<0;1,0>:ud   r42.0<1;1,0>:ud  {AccWrEn,Compacted}
        and (8|M0)               acc2.0<1>:d   r10.0<1;1,0>:d    1:w               {Compacted,I@2}
        shr (8|M0)               r11.0<1>:ud   r11.0<1;1,0>:ud   16:w
        add3 (8|M0)              acc2.0<1>:d   acc2.0<1;0>:d     r12.0<1;0>:d      32767:w
        add3 (8|M0)              r8.0<1>:ud    acc0.0<1;0>:ud    r41.6<0;0>:ud     r43.0<1>:ud
        and (8|M0)               r14.0<1>:d    acc2.0<1;1,0>:d   -65536:d
        mov (8|M0)               r13.0<1>:ud   r11.0<2;1,0>:uw                  {I@4}
        add (8|M0)               r20.0<1>:f    r7.0<1;1,0>:f     r14.0<1;1,0>:f   {Compacted,I@2}
        mov (8|M0)               r16.0<2>:d    r2.0<1;1,0>:d
        shr (8|M0)               r11.0<1>:ud   r20.0<1;1,0>:ud   16:w               {F@1}
        mov (8|M0)               r16.1<2>:d    r8.0<1;1,0>:d
        and (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    1:w               {Compacted,I@2}
        send.ugm (8|M0)          null     r16     r13:1   0x0            0x04000B84           {A@2,$1} // wr:2+1, rd:0; store.ugm.d16u32.a64
        addc (8|M0)              r3.0<1>:ud    r2.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted}
        sync.nop                             null                             {Compacted,$1.src}
        add3 (8|M0)              r13.0<1>:d    r11.0<1;0>:d      r20.0<1;0>:d      32767:w               {I@2}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        shr (8|M0)               r13.0<1>:ud   r13.0<1;1,0>:ud   16:w               {I@2}
        add (8|M0)               r16.1<2>:ud   r9.0<1;1,0>:ud    r8.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r16.0<2>:d    r3.0<1;1,0>:d
        mov (8|M0)               r15.0<1>:ud   r13.0<2;1,0>:uw                  {I@3}
        send.ugm (8|M0)          null     r16     r15:1   0x0            0x04000B84           {A@1,$2} // wr:2+1, rd:0; store.ugm.d16u32.a64
        goto (8|M0)                          L13856                  L14368
L13856:
        join (8|M0)                          L14368
L13872:
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0x400:uw
(~f0.0) goto (8|M0)                          L14368                  L14368
L13904:
(W)     shl (1|M0)               r41.7<1>:d    r29.1<0;1,0>:d    11:w               {$11.dst}
L13920:
        shl (8|M0)               r2.0<1>:d     r33.0<1;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$10.src}
        addc (8|M0)              r3.0<1>:ud    r31.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        add (8|M0)               r11.0<1>:d    r6.0<0;1,0>:d     r2.0<1;1,0>:d    {Compacted}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r12      r11     null:0  a0.0        0x22100B00           {ExBSO,A@2,$5} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$3.src}
        add (8|M0)               r8.1<2>:ud    r7.0<1;1,0>:ud    r32.0<0;1,0>:ud  {Compacted,I@1}
        mov (8|M0)               r8.0<2>:d     r3.0<1;1,0>:d
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r33.0<1;1,0>:ud   0x3C0:uw
        send.ugm (8|M0)          r10      r8      null:0  0x0            0x04100B80           {A@2,$6} // wr:2+0, rd:1; load.ugm.d16u32.a64
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
        or (8|M0)                acc0.0<1>:d   r41.7<0;1,0>:d    r2.0<1;1,0>:d
        add (8|M0)               r9.0<1>:d     r6.1<0;1,0>:d     acc0.0<1;1,0>:d  {$6.src}
        mov (8|M0)               acc0.0<1>:d   r12.0<2;1,0>:uw                  {$5.dst}
        shl (8|M0)               r17.0<1>:d    acc0.0<1;1,0>:d   16:w               {$2.src}
        mov (8|M0)               acc0.0<1>:d   r10.0<2;1,0>:uw                  {$6.dst}
        shl (8|M0)               r13.0<1>:d    acc0.0<1;1,0>:d   16:w
        mul (8|M0)               r16.0<1>:f    r41.0<0;1,0>:f    r13.0<1;1,0>:f   {Compacted,I@1}
        shr (8|M0)               r14.0<1>:ud   r16.0<1;1,0>:ud   16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r14.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              acc0.0<1>:d   acc0.0<1;0>:d     r16.0<1;0>:d      32767:w
        and (8|M0)               r15.0<1>:d    acc0.0<1;1,0>:d   -65536:d
        mul (8|M0)               r8.0<1>:f     r15.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,I@1}
        shr (8|M0)               r3.0<1>:ud    r8.0<1;1,0>:ud    16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     1:w               {Compacted,I@1}
        add3 (8|M0)              r7.0<1>:d     acc0.0<1;0>:d     r8.0<1;0>:d       32767:w
        shr (8|M0)               r7.0<1>:ud    r7.0<1;1,0>:ud    16:w               {I@1}
        mov (8|M0)               r10.0<1>:ud   r7.0<2;1,0>:uw                   {I@1}
        send.ugm (8|M0)          null     r9      r10:1   a0.0        0x22000B04           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L14368                  L14368
L14344:
        add (8|M0)               r33.0<1>:d    r33.0<1;1,0>:d    64:w               {Compacted}
(W)     jmpi                                 L13920
L14368:
        join (8|M0)                          L14384
L14384:
(W)     mov (8|M0)               r127.0<1>:f   r29.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L14408:
(W)     mov (16|M0)              null<1>:ud    0x93D01CF4:ud
(W)     mov (16|M0)              null<1>:ud    0x95513CB8:ud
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
