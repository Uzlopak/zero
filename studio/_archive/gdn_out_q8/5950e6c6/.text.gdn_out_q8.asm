L0:
// Native SIMD8 gated RMSNorm and the existing Q8 scale/rounding/tiled stores.
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r79.0<1>:ud   r0.0<1;1,0>:ud
(W)     mov (16|M0)              a0.0<1>:uw    0x0:uw                              {A@1}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.0<1>:d     r79.1<0;1,0>:d    4:w               {Compacted,A@1}
(W)     mov (1|M0)               r80.0<1>:d    r79.6<0;1,0>:d
(W)     add (1|M0)               r80.1<1>:d    r79.8<0;1,0>:ub   r2.0<0;1,0>:d    {I@2}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r80.1<0;1,0>:ud   r2.2<0;1,0>:ud   {I@1}
(W&f0.1) cmp (8|M0)   (lt)f0.1   null<1>:ud    r80.0<0;1,0>:ud   r2.3<0;1,0>:ud
(~f0.1) goto (8|M0)                          L9248                  L9248
L216:
(W)     mov (1|M0)               a0.0<1>:ud    r3.2<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r2.0<1>:ud    4:w
(W)     send.ugm (1|M0)          r4       r2      null:0  a0.0        0x22108500           {ExBSO,A@1,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r4.0<0;1,0>:ud    r80.0<0;1,0>:ud  {$1.dst}
(~f0.0) goto (8|M0)                          L3800                  L3800
L296:
(W)     mul (1|M0)               acc0.0<1>:ud  r80.0<0;1,0>:ud   r2.4<0;1,0>:uw
(W)     mach (1|M0)              r5.0<1>:ud    r80.0<0;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r33.0<1>:ud   8:w
(W)     add (1|M0)               r6.0<1>:d     r4.0<0;1,0>:d     r80.1<0;1,0>:d   {Compacted,I@2}
(W)     mov (2|M0)               r50.0<1>:ud   r1.2<1;1,0>:ud
(W)     shl (1|M0)               r7.0<1>:d     r6.0<0;1,0>:d     7:w               {Compacted,I@2}
(W)     addc (1|M0)              r52.0<1>:ud   r50.0<0;1,0>:ud   0x80:ud              {AccWrEn,I@2}
(W)     shl (1|M0)               r8.0<1>:d     r7.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     mov (1|M0)               r54.0<1>:ud   0x100:uw
(W)     add (1|M0)               r9.0<1>:d     r2.4<0;1,0>:d     r8.0<0;1,0>:d    {Compacted,I@2}
(W)     add3 (1|M0)              r19.0<1>:d    r2.4<0;0>:d       r8.0<0;0>:d       256:w
(W)     send.ugm (1|M0)          r10      r9      null:0  a0.0        0x2240E500           {ExBSO,A@2,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r18.0<1>:ud   r9.0<0;1,0>:ud    0x80:uw
(W)     send.ugm (1|M0)          r20      r19     null:0  a0.0        0x2240E500           {ExBSO,A@2,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r14      r18     null:0  a0.0        0x2240E500           {ExBSO,A@1,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r28.0<1>:ud   r19.0<0;1,0>:ud   0x80:uw
(W)     add (1|M0)               r29.0<1>:d    r2.5<0;1,0>:d     r8.0<0;1,0>:d    {Compacted}
(W)     send.ugm (1|M0)          r24      r28     null:0  a0.0        0x2240E500           {ExBSO,A@2,$5} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add3 (1|M0)              r30.0<1>:d    r2.5<0;0>:d       r8.0<0;0>:d       256:w
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r31.0<1>:ud   r29.0<0;1,0>:ud   0x80:uw              {I@3}
(W)     add (1|M0)               r32.0<1>:ud   r30.0<0;1,0>:ud   0x80:uw              {I@3}
(W)     add (1|M0)               r53.0<1>:ud   acc0.0<0;1,0>:ud  r50.1<0;1,0>:ud
(W)     send.ugm (1|M0)          r34      r29     null:0  a0.0        0x2240E500           {ExBSO,$6} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r38      r31     null:0  a0.0        0x2240E500           {ExBSO,A@3,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r42      r30     null:0  a0.0        0x2240E500           {ExBSO,$8} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r46      r32     null:0  a0.0        0x2240E500           {ExBSO,A@2,$9} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.2<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r55.0<1>:ud   r52.0<0;1,0>:ud
(W)     add (1|M0)               r56.0<1>:ud   r54.0<0;1,0>:ud   0x80:uw
(W)     mov (1|M0)               r55.1<1>:ud   r53.0<0;1,0>:ud                  {I@4}
(W)     send.ugm (1|M0)          r51      r33     null:0  a0.0        0x22108500           {ExBSO,$10} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
(W)     send.ugm (1|M0)          r57      r50     null:0  0x0            0x0240E580           {$11} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     send.ugm (1|M0)          r61      r55     null:0  0x0            0x0240E580           {A@2,$12} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     send.ugm (1|M0)          r65      r54     null:0  a0.0        0x2240E500           {ExBSO,$13} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r69      r56     null:0  a0.0        0x2240E500           {ExBSO,$14} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mul (8|M0)               r73.0<1>:f    r10.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,$2.dst}
        mul (8|M0)               r74.0<1>:f    r11.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r75.0<1>:f    r12.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r76.0<1>:f    r13.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted}
(W)     add (1|M0)               r77.0<1>:f    r73.0<0;1,0>:f    r73.1<0;1,0>:f   {Compacted,F@4}
(W)     add (1|M0)               r78.0<1>:f    r73.2<0;1,0>:f    r73.3<0;1,0>:f
(W)     add (1|M0)               r2.0<1>:f     r73.4<0;1,0>:f    r73.5<0;1,0>:f
(W)     add (1|M0)               r3.0<1>:f     r73.6<0;1,0>:f    r73.7<0;1,0>:f
(W)     add (1|M0)               r6.0<1>:f     r74.0<0;1,0>:f    r74.1<0;1,0>:f   {Compacted,F@7}
(W)     add (1|M0)               r7.0<1>:f     r74.2<0;1,0>:f    r74.3<0;1,0>:f
(W)     add (1|M0)               r8.0<1>:f     r74.4<0;1,0>:f    r74.5<0;1,0>:f
(W)     add (1|M0)               r9.0<1>:f     r74.6<0;1,0>:f    r74.7<0;1,0>:f
        mul (8|M0)               r18.0<1>:f    r14.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted,$4.dst}
        mul (8|M0)               r19.0<1>:f    r15.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,$3.src}
(W)     add (1|M0)               r32.0<1>:f    r75.0<0;1,0>:f    r75.1<0;1,0>:f   {Compacted,$9.src}
(W)     add (1|M0)               r33.0<1>:f    r75.2<0;1,0>:f    r75.3<0;1,0>:f   {$10.src}
(W)     add (1|M0)               r50.0<1>:f    r75.4<0;1,0>:f    r75.5<0;1,0>:f   {$11.src}
(W)     add (1|M0)               r51.1<1>:f    r75.6<0;1,0>:f    r75.7<0;1,0>:f   {$10.dst}
(W)     add (1|M0)               r52.0<1>:f    r76.0<0;1,0>:f    r76.1<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r53.0<1>:f    r76.2<0;1,0>:f    r76.3<0;1,0>:f
(W)     add (1|M0)               r54.0<1>:f    r76.4<0;1,0>:f    r76.5<0;1,0>:f   {$13.src}
(W)     add (1|M0)               r55.0<1>:f    r76.6<0;1,0>:f    r76.7<0;1,0>:f   {$12.src}
(W)     add (1|M0)               r28.0<1>:f    r77.0<0;1,0>:f    r78.0<0;1,0>:f   {Compacted,$5.src}
(W)     add (1|M0)               r29.0<1>:f    r2.0<0;1,0>:f     r3.0<0;1,0>:f    {Compacted,$6.src}
(W)     add (1|M0)               r30.0<1>:f    r6.0<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,$8.src}
(W)     add (1|M0)               r31.0<1>:f    r8.0<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,$7.src}
        mul (8|M0)               r56.0<1>:f    r16.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted,$14.src}
        mul (8|M0)               r73.0<1>:f    r17.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted}
(W)     add (1|M0)               r76.0<1>:f    r32.0<0;1,0>:f    r33.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r77.0<1>:f    r50.0<0;1,0>:f    r51.1<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r78.0<1>:f    r52.0<0;1,0>:f    r53.0<0;1,0>:f   {Compacted,F@7}
(W)     add (1|M0)               r2.0<1>:f     r54.0<0;1,0>:f    r55.0<0;1,0>:f   {Compacted,F@7}
(W)     add (1|M0)               r3.0<1>:f     r18.0<0;1,0>:f    r18.1<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r74.0<1>:f    r28.0<0;1,0>:f    r29.0<0;1,0>:f   {Compacted,F@7}
(W)     add (1|M0)               r6.0<1>:f     r18.2<0;1,0>:f    r18.3<0;1,0>:f
(W)     add (1|M0)               r7.0<1>:f     r18.4<0;1,0>:f    r18.5<0;1,0>:f
(W)     add (1|M0)               r8.0<1>:f     r18.6<0;1,0>:f    r18.7<0;1,0>:f
(W)     add (1|M0)               r9.0<1>:f     r19.0<0;1,0>:f    r19.1<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r75.0<1>:f    r30.0<0;1,0>:f    r31.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r18.0<1>:f    r19.2<0;1,0>:f    r19.3<0;1,0>:f
(W)     add (1|M0)               r28.0<1>:f    r19.4<0;1,0>:f    r19.5<0;1,0>:f
(W)     add (1|M0)               r29.0<1>:f    r19.6<0;1,0>:f    r19.7<0;1,0>:f
(W)     add (1|M0)               r33.0<1>:f    r76.0<0;1,0>:f    r77.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r55.0<1>:f    r56.0<0;1,0>:f    r56.1<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r50.0<1>:f    r78.0<0;1,0>:f    r2.0<0;1,0>:f    {Compacted}
(W)     add (1|M0)               r51.1<1>:f    r3.0<0;1,0>:f     r6.0<0;1,0>:f    {Compacted,F@7}
(W)     add (1|M0)               r52.0<1>:f    r7.0<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,F@7}
        mul (8|M0)               r30.0<1>:f    r20.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted,$3.dst}
        mul (8|M0)               r31.0<1>:f    r21.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted}
(W)     add (1|M0)               r32.0<1>:f    r74.0<0;1,0>:f    r75.0<0;1,0>:f   {Compacted,F@7}
(W)     add (1|M0)               r53.0<1>:f    r9.0<0;1,0>:f     r18.0<0;1,0>:f   {Compacted,F@7}
(W)     add (1|M0)               r54.0<1>:f    r28.0<0;1,0>:f    r29.0<0;1,0>:f   {Compacted,F@7}
(W)     add (1|M0)               r76.0<1>:f    r56.6<0;1,0>:f    r56.7<0;1,0>:f
(W)     add (1|M0)               r77.0<1>:f    r73.0<0;1,0>:f    r73.1<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r78.0<1>:f    r73.2<0;1,0>:f    r73.3<0;1,0>:f
(W)     add (1|M0)               r2.0<1>:f     r73.4<0;1,0>:f    r73.5<0;1,0>:f
(W)     add (1|M0)               r3.0<1>:f     r73.6<0;1,0>:f    r73.7<0;1,0>:f
(W)     add (1|M0)               r74.0<1>:f    r56.2<0;1,0>:f    r56.3<0;1,0>:f
(W)     add (1|M0)               r75.0<1>:f    r56.4<0;1,0>:f    r56.5<0;1,0>:f
        mul (8|M0)               r6.0<1>:f     r22.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r7.0<1>:f     r23.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted}
(W)     add (1|M0)               r56.0<1>:f    r31.4<0;1,0>:f    r31.5<0;1,0>:f
(W)     add (1|M0)               r8.0<1>:f     r32.0<0;1,0>:f    0.0:f               {Compacted}
(W)     add (1|M0)               r9.0<1>:f     r33.0<0;1,0>:f    r50.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r18.0<1>:f    r51.1<0;1,0>:f    r52.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r19.0<1>:f    r53.0<0;1,0>:f    r54.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r73.0<1>:f    r31.6<0;1,0>:f    r31.7<0;1,0>:f
(W)     add (1|M0)               r28.0<1>:f    r55.0<0;1,0>:f    r74.0<0;1,0>:f   {Compacted,F@7}
(W)     add (1|M0)               r29.0<1>:f    r75.0<0;1,0>:f    r76.0<0;1,0>:f   {Compacted,F@7}
(W)     add (1|M0)               r32.0<1>:f    r77.0<0;1,0>:f    r78.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r33.0<1>:f    r2.0<0;1,0>:f     r3.0<0;1,0>:f    {Compacted}
(W)     add (1|M0)               r50.0<1>:f    r30.0<0;1,0>:f    r30.1<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r51.1<1>:f    r30.2<0;1,0>:f    r30.3<0;1,0>:f
(W)     add (1|M0)               r52.0<1>:f    r30.4<0;1,0>:f    r30.5<0;1,0>:f
(W)     add (1|M0)               r53.0<1>:f    r30.6<0;1,0>:f    r30.7<0;1,0>:f
(W)     add (1|M0)               r54.0<1>:f    r31.0<0;1,0>:f    r31.1<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r55.0<1>:f    r31.2<0;1,0>:f    r31.3<0;1,0>:f
        mul (8|M0)               r74.0<1>:f    r24.0<1;1,0>:f    r24.0<1;1,0>:f   {Compacted,$5.dst}
        mul (8|M0)               r75.0<1>:f    r25.0<1;1,0>:f    r25.0<1;1,0>:f   {Compacted}
(W)     add (1|M0)               r76.0<1>:f    r8.0<0;1,0>:f     r9.0<0;1,0>:f    {Compacted}
(W)     add (1|M0)               r77.0<1>:f    r18.0<0;1,0>:f    r19.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r78.0<1>:f    r28.0<0;1,0>:f    r29.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r2.0<1>:f     r32.0<0;1,0>:f    r33.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r30.0<1>:f    r6.6<0;1,0>:f     r6.7<0;1,0>:f
(W)     add (1|M0)               r3.0<1>:f     r50.0<0;1,0>:f    r51.1<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r31.0<1>:f    r7.0<0;1,0>:f     r7.1<0;1,0>:f    {Compacted}
(W)     add (1|M0)               r8.0<1>:f     r52.0<0;1,0>:f    r53.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r9.0<1>:f     r54.0<0;1,0>:f    r55.0<0;1,0>:f   {Compacted,F@7}
(W)     add (1|M0)               r18.0<1>:f    r56.0<0;1,0>:f    r73.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r19.0<1>:f    r6.0<0;1,0>:f     r6.1<0;1,0>:f    {Compacted}
(W)     add (1|M0)               r28.0<1>:f    r6.2<0;1,0>:f     r6.3<0;1,0>:f
(W)     add (1|M0)               r29.0<1>:f    r6.4<0;1,0>:f     r6.5<0;1,0>:f
(W)     add (1|M0)               r32.0<1>:f    r7.2<0;1,0>:f     r7.3<0;1,0>:f
(W)     add (1|M0)               r33.0<1>:f    r7.4<0;1,0>:f     r7.5<0;1,0>:f
(W)     add (1|M0)               r50.0<1>:f    r7.6<0;1,0>:f     r7.7<0;1,0>:f
(W)     add (1|M0)               r7.0<1>:f     r74.4<0;1,0>:f    r74.5<0;1,0>:f
        mul (8|M0)               r52.0<1>:f    r26.0<1;1,0>:f    r26.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r53.0<1>:f    r27.0<1;1,0>:f    r27.0<1;1,0>:f   {Compacted}
(W)     add (1|M0)               r54.0<1>:f    r76.0<0;1,0>:f    r77.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r55.0<1>:f    r78.0<0;1,0>:f    r2.0<0;1,0>:f    {Compacted}
(W)     add (1|M0)               r56.0<1>:f    r3.0<0;1,0>:f     r8.0<0;1,0>:f    {Compacted}
(W)     add (1|M0)               r73.0<1>:f    r9.0<0;1,0>:f     r18.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r6.0<1>:f     r74.2<0;1,0>:f    r74.3<0;1,0>:f
(W)     add (1|M0)               r76.0<1>:f    r19.0<0;1,0>:f    r28.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r77.0<1>:f    r29.0<0;1,0>:f    r30.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r78.0<1>:f    r31.0<0;1,0>:f    r32.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r2.0<1>:f     r33.0<0;1,0>:f    r50.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r3.0<1>:f     r74.0<0;1,0>:f    r74.1<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r8.0<1>:f     r74.6<0;1,0>:f    r74.7<0;1,0>:f
(W)     add (1|M0)               r9.0<1>:f     r75.0<0;1,0>:f    r75.1<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r18.0<1>:f    r75.2<0;1,0>:f    r75.3<0;1,0>:f
(W)     add (1|M0)               r19.0<1>:f    r75.4<0;1,0>:f    r75.5<0;1,0>:f
(W)     add (1|M0)               r28.0<1>:f    r75.6<0;1,0>:f    r75.7<0;1,0>:f
(W)     add (1|M0)               r29.0<1>:f    r54.0<0;1,0>:f    r55.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r30.0<1>:f    r56.0<0;1,0>:f    r73.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r31.0<1>:f    r76.0<0;1,0>:f    r77.0<0;1,0>:f   {Compacted,F@7}
(W)     add (1|M0)               r32.0<1>:f    r78.0<0;1,0>:f    r2.0<0;1,0>:f    {Compacted,F@7}
(W)     add (1|M0)               r74.0<1>:f    r52.6<0;1,0>:f    r52.7<0;1,0>:f
(W)     add (1|M0)               r33.0<1>:f    r3.0<0;1,0>:f     r6.0<0;1,0>:f    {Compacted,F@7}
(W)     add (1|M0)               r50.0<1>:f    r7.0<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,F@7}
(W)     add (1|M0)               r75.0<1>:f    r53.0<0;1,0>:f    r53.1<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r51.1<1>:f    r9.0<0;1,0>:f     r18.0<0;1,0>:f   {Compacted,F@7}
(W)     add (1|M0)               r54.0<1>:f    r19.0<0;1,0>:f    r28.0<0;1,0>:f   {Compacted,F@7}
(W)     add (1|M0)               r55.0<1>:f    r52.0<0;1,0>:f    r52.1<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r56.0<1>:f    r52.2<0;1,0>:f    r52.3<0;1,0>:f
(W)     add (1|M0)               r73.0<1>:f    r52.4<0;1,0>:f    r52.5<0;1,0>:f
(W)     add (1|M0)               r76.0<1>:f    r53.2<0;1,0>:f    r53.3<0;1,0>:f
(W)     add (1|M0)               r77.0<1>:f    r53.4<0;1,0>:f    r53.5<0;1,0>:f
(W)     add (1|M0)               r78.0<1>:f    r53.6<0;1,0>:f    r53.7<0;1,0>:f
(W)     add (1|M0)               r2.0<1>:f     r29.0<0;1,0>:f    r30.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r3.0<1>:f     r31.0<0;1,0>:f    r32.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r6.0<1>:f     r33.0<0;1,0>:f    r50.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r7.0<1>:f     r51.1<0;1,0>:f    r54.0<0;1,0>:f   {Compacted,F@7}
(W)     add (1|M0)               r8.0<1>:f     r55.0<0;1,0>:f    r56.0<0;1,0>:f   {Compacted,F@7}
(W)     add (1|M0)               r9.0<1>:f     r73.0<0;1,0>:f    r74.0<0;1,0>:f   {Compacted,F@7}
(W)     add (1|M0)               r18.0<1>:f    r75.0<0;1,0>:f    r76.0<0;1,0>:f   {Compacted,F@7}
(W)     add (1|M0)               r19.0<1>:f    r77.0<0;1,0>:f    r78.0<0;1,0>:f   {Compacted,F@7}
(W)     add (1|M0)               r28.0<1>:f    r2.0<0;1,0>:f     r3.0<0;1,0>:f    {Compacted,F@7}
(W)     add (1|M0)               r29.0<1>:f    r6.0<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@6}
(W)     add (1|M0)               r30.0<1>:f    r8.0<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@5}
(W)     add (1|M0)               r31.0<1>:f    r18.0<0;1,0>:f    r19.0<0;1,0>:f   {Compacted,F@4}
(W)     add (1|M0)               r32.0<1>:f    r28.0<0;1,0>:f    r29.0<0;1,0>:f   {Compacted,F@3}
(W)     add (1|M0)               r33.0<1>:f    r30.0<0;1,0>:f    r31.0<0;1,0>:f   {Compacted,F@2}
(W)     mov (1|M0)               r52.0<1>:ud   0x3C000000:ud
        mul (8|M0)               r53.0<1>:f    r34.0<1;1,0>:f    -1.442695e+00:f               {$6.dst}
        mul (8|M0)               r54.0<1>:f    r35.0<1;1,0>:f    -1.442695e+00:f
        mul (8|M0)               r55.0<1>:f    r36.0<1;1,0>:f    -1.442695e+00:f
        mul (8|M0)               r56.0<1>:f    r37.0<1;1,0>:f    -1.442695e+00:f
        mul (8|M0)               r73.0<1>:f    r38.0<1;1,0>:f    -1.442695e+00:f               {$7.dst}
        mul (8|M0)               r74.0<1>:f    r39.0<1;1,0>:f    -1.442695e+00:f
        mul (8|M0)               r75.0<1>:f    r40.0<1;1,0>:f    -1.442695e+00:f
        mul (8|M0)               r76.0<1>:f    r41.0<1;1,0>:f    -1.442695e+00:f
        mul (8|M0)               r77.0<1>:f    r42.0<1;1,0>:f    -1.442695e+00:f               {$8.dst}
        mul (8|M0)               r78.0<1>:f    r43.0<1;1,0>:f    -1.442695e+00:f
        mul (8|M0)               r6.0<1>:f     r44.0<1;1,0>:f    -1.442695e+00:f
        mul (8|M0)               r7.0<1>:f     r45.0<1;1,0>:f    -1.442695e+00:f
        mul (8|M0)               r8.0<1>:f     r46.0<1;1,0>:f    -1.442695e+00:f               {$9.dst}
        mul (8|M0)               r9.0<1>:f     r47.0<1;1,0>:f    -1.442695e+00:f
        mul (8|M0)               r18.0<1>:f    r48.0<1;1,0>:f    -1.442695e+00:f
        mul (8|M0)               r19.0<1>:f    r49.0<1;1,0>:f    -1.442695e+00:f
(W)     add (1|M0)               r50.0<1>:f    r32.0<0;1,0>:f    r33.0<0;1,0>:f   {Compacted}
        math.exp (8|M0)          r29.0<1>:f    r53.0<1;1,0>:f                   {$15}
        math.exp (8|M0)          r30.0<1>:f    r54.0<1;1,0>:f                   {$0}
        math.exp (8|M0)          r31.0<1>:f    r55.0<1;1,0>:f                   {$1}
        math.exp (8|M0)          r34.0<1>:f    r74.0<1;1,0>:f                   {$2}
        math.exp (8|M0)          r35.0<1>:f    r75.0<1;1,0>:f                   {@7,$3}
        math.exp (8|M0)          r36.0<1>:f    r76.0<1;1,0>:f                   {@7,$4}
        math.exp (8|M0)          r37.0<1>:f    r77.0<1;1,0>:f                   {@7,$5}
        math.exp (8|M0)          r38.0<1>:f    r78.0<1;1,0>:f                   {@7,$6}
        math.exp (8|M0)          r39.0<1>:f    r6.0<1;1,0>:f                    {@7,$7}
        math.exp (8|M0)          r40.0<1>:f    r7.0<1;1,0>:f                    {@6,$8}
        math.exp (8|M0)          r41.0<1>:f    r8.0<1;1,0>:f                    {@5,$9}
        math.exp (8|M0)          r42.0<1>:f    r9.0<1;1,0>:f                    {@4,$10}
        math.exp (8|M0)          r43.0<1>:f    r18.0<1;1,0>:f                   {@3,$11}
        sync.nop                             null                             {Compacted,F@1}
        math.exp (8|M0)          r32.0<1>:f    r56.0<1;1,0>:f                   {$12}
(W)     mad (1|M0)               r28.0<1>:f    r51.0<0;0>:f      r52.0<0;0>:f      r50.0<0>:f       {Compacted,I@1}
        math.exp (8|M0)          r33.0<1>:f    r73.0<1;1,0>:f                   {$13}
        add (8|M0)               r29.0<1>:f    r29.0<1;1,0>:f    1.0:f               {Compacted,$15.dst}
        math.exp (8|M0)          r44.0<1>:f    r19.0<1;1,0>:f                   {$15}
        add (8|M0)               r30.0<1>:f    r30.0<1;1,0>:f    1.0:f               {Compacted,$0.dst}
(W)     math.rsqt (1|M0)         r45.0<1>:f    r28.0<0;1,0>:f                   {@3,$0}
        add (8|M0)               r31.0<1>:f    r31.0<1;1,0>:f    1.0:f               {Compacted,$1.dst}
        add (8|M0)               r34.0<1>:f    r34.0<1;1,0>:f    1.0:f               {Compacted,$2.dst}
        add (8|M0)               r35.0<1>:f    r35.0<1;1,0>:f    1.0:f               {Compacted,$3.dst}
        add (8|M0)               r36.0<1>:f    r36.0<1;1,0>:f    1.0:f               {Compacted,$4.dst}
        add (8|M0)               r37.0<1>:f    r37.0<1;1,0>:f    1.0:f               {Compacted,$5.dst}
        add (8|M0)               r38.0<1>:f    r38.0<1;1,0>:f    1.0:f               {Compacted,$6.dst}
        add (8|M0)               r39.0<1>:f    r39.0<1;1,0>:f    1.0:f               {Compacted,$7.dst}
        add (8|M0)               r40.0<1>:f    r40.0<1;1,0>:f    1.0:f               {Compacted,$8.dst}
        add (8|M0)               r41.0<1>:f    r41.0<1;1,0>:f    1.0:f               {Compacted,$9.dst}
        add (8|M0)               r42.0<1>:f    r42.0<1;1,0>:f    1.0:f               {Compacted,$10.dst}
        add (8|M0)               r43.0<1>:f    r43.0<1;1,0>:f    1.0:f               {Compacted,$11.dst}
        add (8|M0)               r32.0<1>:f    r32.0<1;1,0>:f    1.0:f               {Compacted,$12.dst}
        add (8|M0)               r33.0<1>:f    r33.0<1;1,0>:f    1.0:f               {Compacted,$13.dst}
        add (8|M0)               r44.0<1>:f    r44.0<1;1,0>:f    1.0:f               {Compacted,$15.dst}
        math.inv (8|M0)          r78.0<1>:f    r29.0<1;1,0>:f                   {$1}
        mul (8|M0)               acc0.0<1>:f   r10.0<1;1,0>:f    r45.0<0;1,0>:f   {Compacted,$0.dst}
        math.inv (8|M0)          r6.0<1>:f     r30.0<1;1,0>:f                   {$2}
        mul (8|M0)               acc1.0<1>:f   r11.0<1;1,0>:f    r45.0<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r12.0<1;1,0>:f    r45.0<0;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r13.0<1;1,0>:f    r45.0<0;1,0>:f   {Compacted}
        mul (8|M0)               r50.0<1>:f    r14.0<1;1,0>:f    r45.0<0;1,0>:f   {Compacted}
        mul (8|M0)               r51.0<1>:f    r15.0<1;1,0>:f    r45.0<0;1,0>:f   {Compacted}
        mul (8|M0)               r52.0<1>:f    r16.0<1;1,0>:f    r45.0<0;1,0>:f   {Compacted}
        mul (8|M0)               r53.0<1>:f    r17.0<1;1,0>:f    r45.0<0;1,0>:f   {Compacted}
        mul (8|M0)               r54.0<1>:f    r20.0<1;1,0>:f    r45.0<0;1,0>:f   {Compacted}
        mul (8|M0)               r55.0<1>:f    r21.0<1;1,0>:f    r45.0<0;1,0>:f   {Compacted}
        mul (8|M0)               r56.0<1>:f    r22.0<1;1,0>:f    r45.0<0;1,0>:f   {Compacted}
        mul (8|M0)               r73.0<1>:f    r23.0<1;1,0>:f    r45.0<0;1,0>:f   {Compacted}
        mul (8|M0)               r74.0<1>:f    r24.0<1;1,0>:f    r45.0<0;1,0>:f   {Compacted}
        mul (8|M0)               r75.0<1>:f    r25.0<1;1,0>:f    r45.0<0;1,0>:f   {Compacted}
        mul (8|M0)               r76.0<1>:f    r26.0<1;1,0>:f    r45.0<0;1,0>:f   {Compacted}
        mul (8|M0)               r77.0<1>:f    r27.0<1;1,0>:f    r45.0<0;1,0>:f   {Compacted}
        math.inv (8|M0)          r7.0<1>:f     r31.0<1;1,0>:f                   {$3}
        math.inv (8|M0)          r18.0<1>:f    r42.0<1;1,0>:f                   {$4}
        math.inv (8|M0)          r19.0<1>:f    r43.0<1;1,0>:f                   {$5}
        math.inv (8|M0)          r8.0<1>:f     r32.0<1;1,0>:f                   {$6}
        math.inv (8|M0)          r9.0<1>:f     r33.0<1;1,0>:f                   {$7}
        math.inv (8|M0)          r10.0<1>:f    r34.0<1;1,0>:f                   {$8}
        math.inv (8|M0)          r11.0<1>:f    r35.0<1;1,0>:f                   {$9}
        math.inv (8|M0)          r12.0<1>:f    r36.0<1;1,0>:f                   {$10}
        math.inv (8|M0)          r13.0<1>:f    r37.0<1;1,0>:f                   {$15}
        math.inv (8|M0)          r14.0<1>:f    r38.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {Compacted,F@7}
        math.inv (8|M0)          r15.0<1>:f    r39.0<1;1,0>:f                   {$14}
        sync.nop                             null                             {Compacted,F@7}
        math.inv (8|M0)          r16.0<1>:f    r40.0<1;1,0>:f                   {$11}
        mul (8|M0)               r46.0<1>:f    acc0.0<1;1,0>:f   r57.0<1;1,0>:f   {Compacted,$11.dst}
        sync.nop                             null                             {Compacted,F@7}
        math.inv (8|M0)          r17.0<1>:f    r41.0<1;1,0>:f                   {$12}
        mul (8|M0)               r47.0<1>:f    acc1.0<1;1,0>:f   r58.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,F@7}
        math.inv (8|M0)          r20.0<1>:f    r44.0<1;1,0>:f                   {$13}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r59.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r60.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r50.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted,$12.dst}
        mul (8|M0)               acc1.0<1>:f   r51.0<1;1,0>:f    r62.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r52.0<1>:f    r52.0<1;1,0>:f    r63.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r53.0<1>:f    r53.0<1;1,0>:f    r64.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r54.0<1>:f    r54.0<1;1,0>:f    r65.0<1;1,0>:f   {Compacted,$13.dst}
        mul (8|M0)               r55.0<1>:f    r55.0<1;1,0>:f    r66.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r56.0<1>:f    r56.0<1;1,0>:f    r67.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r73.0<1>:f    r73.0<1;1,0>:f    r68.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r74.0<1>:f    r74.0<1;1,0>:f    r69.0<1;1,0>:f   {Compacted,$14.dst}
        mul (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r70.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r76.0<1>:f    r76.0<1;1,0>:f    r71.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r77.0<1>:f    r77.0<1;1,0>:f    r72.0<1;1,0>:f   {Compacted}
(W)     mov (1|M0)               r21.0<1>:d    r5.0<0;1,0>:d
        mul (8|M0)               r81.0<1>:f    r46.0<1;1,0>:f    r78.0<1;1,0>:f   {Compacted,$1.dst}
        mul (8|M0)               r82.0<1>:f    r47.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted,$2.dst}
        mul (8|M0)               r83.0<1>:f    acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,$3.dst}
        mul (8|M0)               r84.0<1>:f    acc3.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,$6.dst}
        mul (8|M0)               r85.0<1>:f    acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,$7.dst}
        mul (8|M0)               r86.0<1>:f    acc1.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted,$8.dst}
        mul (8|M0)               r87.0<1>:f    r52.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted,$9.dst}
        mul (8|M0)               r88.0<1>:f    r53.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$10.dst}
        mul (8|M0)               r89.0<1>:f    r54.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$15.dst}
        mul (8|M0)               r90.0<1>:f    r55.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted,$0.dst}
        mul (8|M0)               r91.0<1>:f    r56.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,$14.dst}
        mul (8|M0)               r92.0<1>:f    r73.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted,$11.dst}
        mul (8|M0)               r93.0<1>:f    r74.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,$12.dst}
        mul (8|M0)               r94.0<1>:f    r75.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted,$4.dst}
        mul (8|M0)               r95.0<1>:f    r76.0<1;1,0>:f    r19.0<1;1,0>:f   {Compacted,$5.dst}
        mul (8|M0)               r96.0<1>:f    r77.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted,$13.dst}
        goto (8|M0)                          L3800                  L4008
L3800:
        join (8|M0)                          L4008
L3816:
        mov (8|M0)               r81.0<1>:ud   0x0:ud
        mov (8|M0)               r82.0<1>:ud   0x0:ud
        mov (8|M0)               r83.0<1>:ud   0x0:ud
        mov (8|M0)               r84.0<1>:ud   0x0:ud
        mov (8|M0)               r85.0<1>:ud   0x0:ud
        mov (8|M0)               r86.0<1>:ud   0x0:ud                              {F@7}
        mov (8|M0)               r87.0<1>:ud   0x0:ud                              {F@7}
        mov (8|M0)               r88.0<1>:ud   0x0:ud                              {F@7}
        mov (8|M0)               r89.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r90.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r91.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r92.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r93.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r94.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r95.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r96.0<1>:f    0.0:f                               {Compacted}
L4008:
        join (8|M0)                          L9248
L4024:
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r81.0<1;1,0>:f  (abs)r82.0<1;1,0>:f {Compacted,A@7}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r83.0<1;1,0>:f  (abs)r84.0<1;1,0>:f {Compacted,A@6}
(W)     mov (8|M0)               r7.0<1>:ud    0xFF800000:ud
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
(W)     shl (1|M0)               r80.2<1>:d    r2.2<0;1,0>:d     2:w
        sel (8|M0)    (ge)f0.0   r7.0<1>:f     acc0.0<1;1,0>:f   0.0:f               {Compacted,I@2}
(W)     shl (1|M0)               r80.3<1>:d    r80.1<0;1,0>:d    2:w
(W)     mov (4|M0)               r8.0<1>:ud    r7.4<1;1,0>:ud                   {F@1}
(W)     mov (8|M0)               r97.0<1>:w    0x76543210:v
(W)     sel (4|M0)    (ge)f0.0   r9.0<1>:f     r7.0<1;1,0>:f     r8.0<1;1,0>:f    {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r9.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r11.0<1>:f    r9.0<1;1,0>:f     r10.0<1;1,0>:f   {I@1}
(W)     sel (1|M0)    (ge)f0.0   r80.4<1>:f    r11.0<0;1,0>:f    r11.1<0;1,0>:f   {F@1}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:f     r80.4<0;1,0>:f    0.0:f               {F@1}
(~f1.1) goto (8|M0)                          L4288                  L4288
L4240:
(W)     math.inv (1|M0)          r2.0<1>:f     r80.4<0;1,0>:f                   {$1}
(W)     mul (1|M0)               r80.5<1>:f    r2.0<0;1,0>:f     127.0:f               {$1.dst}
        goto (8|M0)                          L4288                  L4312
L4288:
        join (8|M0)                          L4312
L4304:
(W)     mov (1|M0)               r80.5<1>:f    0.0:f                               {Compacted}
L4312:
        join (8|M0)                          L9248
L4328:
        cmp (8|M0)    (eq)f1.1   null<1>:w     r97.0<1;1,0>:w    0:w               {F@3}
(~f1.1) goto (8|M0)                          L4464                  L4464
L4360:
(W)     mul (1|M0)               acc0.0<1>:d   r80.3<0;1,0>:d    r2.6<0;1,0>:uw
(W)     mach (1|M0)              r3.0<1>:d     r80.3<0;1,0>:d    r2.3<0;1,0>:d
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r4.0<1>:d     r3.0<0;1,0>:d     r80.0<0;1,0>:d   {Compacted,I@2}
(W)     mul (1|M0)               r2.0<1>:f     r80.4<0;1,0>:f    7.874016e-03:f
(W)     shl (1|M0)               r5.0<1>:ud    r4.0<0;1,0>:d     2:w               {I@1}
(W)     send.ugm (1|M0)          null     r5      r2:1    a0.0        0x22008504           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L4464:
        join (8|M0)                          L9248
L4480:
        mul (8|M0)               acc0.0<1>:f   r82.0<1;1,0>:f    r80.5<0;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r83.0<1;1,0>:f    r80.5<0;1,0>:f   {Compacted}
        rnde (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   r81.0<1;1,0>:f    r80.5<0;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r84.0<1;1,0>:f    r80.5<0;1,0>:f   {Compacted}
        rnde (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   -127.0:f
        rnde (8|M0)              acc2.0<1>:f   acc2.0<1;1,0>:f
        rnde (8|M0)              acc3.0<1>:f   acc3.0<1;1,0>:f
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   acc1.0<1;1,0>:f   -127.0:f
        sel (8|M0)    (lt)f0.0   r15.0<1>:f    acc0.0<1;1,0>:f   127.0:f
        shl (8|M0)               r26.0<1>:d    r97.0<1;1,0>:uw   2:w
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc2.0<1;1,0>:f   -127.0:f
        sel (8|M0)    (ge)f0.0   acc2.0<1>:f   acc3.0<1;1,0>:f   -127.0:f
        sel (8|M0)    (lt)f0.0   r17.0<1>:f    acc1.0<1;1,0>:f   127.0:f
        mov (8|M0)               r21.0<1>:d    r15.0<1;1,0>:f                   {Compacted,F@4}
        and (8|M0)               r99.0<1>:d    r26.0<1;1,0>:d    4:w               {Compacted,I@2}
        sel (8|M0)    (lt)f0.0   r13.0<1>:f    acc0.0<1;1,0>:f   127.0:f
        sel (8|M0)    (lt)f0.0   r19.0<1>:f    acc2.0<1;1,0>:f   127.0:f
        mov (8|M0)               r25.0<1>:d    r17.0<1;1,0>:f                   {Compacted,F@3}
        shl (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    8:w               {Compacted,I@3}
(W)     mov (1|M0)               r80.6<1>:d    255:w
        shl (8|M0)               r27.0<1>:uw   r99.0<2;1,0>:uw   0x2:uw              {Compacted,I@4}
        mov (8|M0)               r20.0<1>:d    r13.0<1;1,0>:f                   {Compacted,F@2}
        mov (8|M0)               r98.0<1>:d    r19.0<1;1,0>:f                   {Compacted,F@1}
        shl (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    16:w               {Compacted,I@6}
        and (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    0xFF00:uw              {I@6}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        shl (8|M0)               r98.0<1>:d    r98.0<1;1,0>:d    24:w               {Compacted,I@4}
        and (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    16711680:d               {I@4}
        bfn.0xF8 (8|M0)          acc0.0<1>:ud  r20.0<1;0>:ud     r80.6<0;0>:ud     r21.0<1>:ud      {I@4} // s0&s1|s2
        add (8|M0)               a0.0<1>:uw    r27.0<1;1,0>:uw   0xC40:uw              {A@1}
        or (8|M0)                r100.0<1>:d   r99.0<1;1,0>:d    1:w               {Compacted}
        bfn.0xFE (8|M0)          r98.0<1>:ud   acc0.0<1;0>:ud    r25.0<1;0>:ud     r98.0<1>:ud      {I@4} // s0|s1|s2
        shl (8|M0)               r29.0<1>:uw   r100.0<2;1,0>:uw  0x2:uw              {Compacted,I@2}
        mov (8|M0)               r28.0<1>:d    r[a0.0]<1,0>:d                   {I@2}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r29.0<1;1,0>:uw   0xC40:uw              {A@1}
        or (8|M0)                r101.0<1>:d   r99.0<1;1,0>:d    2:w               {Compacted}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r85.0<1;1,0>:f  (abs)r86.0<1;1,0>:f {Compacted}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r87.0<1;1,0>:f  (abs)r88.0<1;1,0>:f {Compacted}
        shl (8|M0)               r31.0<1>:uw   r101.0<2;1,0>:uw  0x2:uw              {Compacted,I@1}
        mov (8|M0)               r30.0<1>:d    r[a0.0]<1,0>:d
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r31.0<1;1,0>:uw   0xC40:uw              {A@1}
(W)     mov (8|M0)               r54.0<1>:f    -inf:f                               {Compacted}
        or (8|M0)                r102.0<1>:d   r99.0<1;1,0>:d    3:w               {Compacted}
        sel (8|M0)    (ge)f0.0   r54.0<1>:f    acc0.0<1;1,0>:f   0.0:f               {Compacted}
(W)     shr (1|M0)               r47.0<1>:ud   r80.0<0;1,0>:ud   3:w
        mov (8|M0)               r32.0<1>:d    r[a0.0]<1,0>:d
        shl (8|M0)               r33.0<1>:uw   r102.0<2;1,0>:uw  0x2:uw              {Compacted,I@3}
(W)     mov (4|M0)               r55.0<1>:ud   r54.4<1;1,0>:ud                  {F@1}
(W)     mul (1|M0)               acc0.0<1>:d   r47.0<0;1,0>:d    r80.4<0;1,0>:uw  {Compacted,I@4}
        and (8|M0)               r103.0<1>:d   r26.0<1;1,0>:d    24:w               {Compacted}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
(W)     mach (1|M0)              r104.0<1>:d   r47.0<0;1,0>:d    r80.2<0;1,0>:d   {Compacted}
(W)     sel (4|M0)    (ge)f0.0   r56.0<1>:f    r54.0<1;1,0>:f    r55.0<1;1,0>:f   {I@5}
        add (8|M0)               a0.0<1>:uw    r33.0<1;1,0>:uw   0xC40:uw              {A@1}
        shr (8|M0)               r36.0<1>:ud   r30.0<1;1,0>:ud   r103.0<1;1,0>:d  {I@4}
(W)     add (1|M0)               r48.0<1>:d    r104.0<0;1,0>:d   r80.3<0;1,0>:d   {Compacted,I@3}
(W)     mov (2|M0)               r57.0<1>:ud   r56.2<1;1,0>:ud                  {F@1}
        shl (8|M0)               r105.0<1>:d   r97.0<1;1,0>:uw   3:w
(W)     and (1|M0)               r80.7<1>:d    r80.0<0;1,0>:d    7:w               {Compacted}
        shr (8|M0)               r41.0<1>:ud   r32.0<1;1,0>:ud   r103.0<1;1,0>:d
        shl (8|M0)               r36.0<1>:d    r36.0<1;1,0>:d    8:w               {Compacted,I@6}
        mov (8|M0)               r34.0<1>:d    r[a0.0]<1,0>:d
(W)     shl (1|M0)               r49.0<1>:d    r48.0<0;1,0>:d    6:w               {Compacted,I@7}
(W)     sel (2|M0)    (ge)f0.0   r58.0<1>:f    r56.0<1;1,0>:f    r57.0<1;1,0>:f   {I@7}
(W)     mul (1|M0)               acc0.0<1>:d   r2.3<0;1,0>:d     r80.4<0;1,0>:uw
        shr (8|M0)               acc2.0<1>:ud  r28.0<1;1,0>:ud   r103.0<1;1,0>:d
        shl (8|M0)               r41.0<1>:d    r41.0<1;1,0>:d    16:w               {Compacted,I@6}
        and (8|M0)               r36.0<1>:d    r36.0<1;1,0>:d    0xFF00:uw              {I@6}
        shr (8|M0)               r45.0<1>:ud   r34.0<1;1,0>:ud   r103.0<1;1,0>:d  {I@6}
        bfn.0xFE (8|M0)          r50.0<1>:ud   r49.0<0;0>:ud     r105.0<1;0>:ud    r80.7<0>:ud      {I@6} // s0|s1|s2
(W)     mach (1|M0)              r106.0<1>:d   r2.3<0;1,0>:d     r80.2<0;1,0>:d
(W)     sel (1|M0)    (ge)f0.0   r97.5<1>:f    r58.0<0;1,0>:f    r58.1<0;1,0>:f   {F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
        and (8|M0)               r41.0<1>:d    r41.0<1;1,0>:d    16711680:d               {I@6}
        bfn.0xF8 (8|M0)          acc0.0<1>:ud  acc2.0<1;0>:ud    r80.6<0;0>:ud     r36.0<1>:ud      {I@6} // s0&s1|s2
        shl (8|M0)               r45.0<1>:d    r45.0<1;1,0>:d    24:w               {Compacted,I@6}
        add (8|M0)               acc2.0<1>:d   r106.0<0;1,0>:d   r50.0<1;1,0>:d   {I@5}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:f     r97.5<0;1,0>:f    0.0:f               {F@1}
        bfn.0xFE (8|M0)          r46.0<1>:ud   acc0.0<1;0>:ud    r41.0<1;0>:ud     r45.0<1>:ud      {I@2} // s0|s1|s2
        shl (8|M0)               r50.0<1>:d    acc2.0<1;1,0>:d   2:w
(W)     add (1|M0)               r97.4<1>:d    r80.3<0;1,0>:d    1:w
        send.ugm (8|M0)          null     r50     r46:1   a0.0        0x22000504           {ExBSO,A@2,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L5688                  L5688
L5632:
        sync.nop                             null                             {Compacted,$2.src}
(W)     math.inv (1|M0)          r2.0<1>:f     r97.5<0;1,0>:f                   {$4}
(W)     mul (1|M0)               r97.6<1>:f    r2.0<0;1,0>:f     127.0:f               {$4.dst}
        goto (8|M0)                          L5688                  L5712
L5688:
        join (8|M0)                          L5712
L5704:
(W)     mov (1|M0)               r97.6<1>:f    0.0:f                               {Compacted}
L5712:
        join (8|M0)                          L9248
L5728:
(~f1.1) goto (8|M0)                          L5848                  L5848
L5744:
(W)     mul (1|M0)               acc0.0<1>:d   r97.4<0;1,0>:d    r2.6<0;1,0>:uw   {I@6}
(W)     mach (1|M0)              r3.0<1>:d     r97.4<0;1,0>:d    r2.3<0;1,0>:d
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r4.0<1>:d     r3.0<0;1,0>:d     r80.0<0;1,0>:d   {Compacted,I@2}
(W)     mul (1|M0)               r2.0<1>:f     r97.5<0;1,0>:f    7.874016e-03:f               {$2.src}
(W)     shl (1|M0)               r5.0<1>:ud    r4.0<0;1,0>:d     2:w               {I@1}
(W)     send.ugm (1|M0)          null     r5      r2:1    a0.0        0x22008504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L5848:
        join (8|M0)                          L9248
L5864:
        mul (8|M0)               acc0.0<1>:f   r86.0<1;1,0>:f    r97.6<0;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r87.0<1;1,0>:f    r97.6<0;1,0>:f   {Compacted}
        rnde (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   r85.0<1;1,0>:f    r97.6<0;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r88.0<1;1,0>:f    r97.6<0;1,0>:f   {Compacted}
        rnde (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   -127.0:f
        rnde (8|M0)              acc2.0<1>:f   acc2.0<1;1,0>:f
        rnde (8|M0)              acc3.0<1>:f   acc3.0<1;1,0>:f
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   acc1.0<1;1,0>:f   -127.0:f
        sel (8|M0)    (lt)f0.0   r15.0<1>:f    acc0.0<1;1,0>:f   127.0:f
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc2.0<1;1,0>:f   -127.0:f
        sel (8|M0)    (ge)f0.0   acc2.0<1>:f   acc3.0<1;1,0>:f   -127.0:f
        sel (8|M0)    (lt)f0.0   r17.0<1>:f    acc1.0<1;1,0>:f   127.0:f
        mov (8|M0)               r21.0<1>:d    r15.0<1;1,0>:f                   {Compacted,F@4}
        sel (8|M0)    (lt)f0.0   r13.0<1>:f    acc0.0<1;1,0>:f   127.0:f
        sel (8|M0)    (lt)f0.0   r19.0<1>:f    acc2.0<1;1,0>:f   127.0:f
        mov (8|M0)               r25.0<1>:d    r17.0<1;1,0>:f                   {Compacted,F@3}
        shl (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    8:w               {Compacted,I@2}
        shl (8|M0)               r26.0<1>:uw   r99.0<2;1,0>:uw   0x2:uw              {Compacted}
        mov (8|M0)               r20.0<1>:d    r13.0<1;1,0>:f                   {Compacted,F@2}
        mov (8|M0)               r107.0<1>:d   r19.0<1;1,0>:f                   {Compacted,F@1}
        shl (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    16:w               {Compacted,I@5}
        and (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    0xFF00:uw              {I@5}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        shl (8|M0)               r107.0<1>:d   r107.0<1;1,0>:d   24:w               {Compacted,I@4}
        and (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    16711680:d               {I@4}
        bfn.0xF8 (8|M0)          acc0.0<1>:ud  r20.0<1;0>:ud     r80.6<0;0>:ud     r21.0<1>:ud      {I@4} // s0&s1|s2
        add (8|M0)               a0.0<1>:uw    r26.0<1;1,0>:uw   0xD60:uw              {A@1}
        bfn.0xFE (8|M0)          r107.0<1>:ud  acc0.0<1;0>:ud    r25.0<1;0>:ud     r107.0<1>:ud     {I@3} // s0|s1|s2
        shl (8|M0)               r28.0<1>:uw   r100.0<2;1,0>:uw  0x2:uw              {Compacted}
        shl (8|M0)               r30.0<1>:uw   r101.0<2;1,0>:uw  0x2:uw              {Compacted}
        mov (8|M0)               r27.0<1>:d    r[a0.0]<1,0>:d                   {I@3}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r28.0<1;1,0>:uw   0xD60:uw              {A@1}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r89.0<1;1,0>:f  (abs)r90.0<1;1,0>:f {Compacted}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r91.0<1;1,0>:f  (abs)r92.0<1;1,0>:f {Compacted}
(W)     mov (8|M0)               r52.0<1>:f    -inf:f                               {Compacted}
        mov (8|M0)               r29.0<1>:d    r[a0.0]<1,0>:d
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r30.0<1;1,0>:uw   0xD60:uw              {A@1}
        sel (8|M0)    (ge)f0.0   r52.0<1>:f    acc0.0<1;1,0>:f   0.0:f               {Compacted}
        shl (8|M0)               r32.0<1>:uw   r102.0<2;1,0>:uw  0x2:uw              {Compacted}
(W)     mov (4|M0)               r53.0<1>:ud   r52.4<1;1,0>:ud                  {F@1}
        mov (8|M0)               r31.0<1>:d    r[a0.0]<1,0>:d
(W)     add3 (1|M0)              r46.0<1>:d    r104.0<0;0>:d     r80.3<0;0>:d      1:w               {$3.src}
(W)     sel (4|M0)    (ge)f0.0   r54.0<1>:f    r52.0<1;1,0>:f    r53.0<1;1,0>:f   {I@3}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r32.0<1;1,0>:uw   0xD60:uw              {A@1}
        shr (8|M0)               r35.0<1>:ud   r29.0<1;1,0>:ud   r103.0<1;1,0>:d
(W)     shl (1|M0)               r47.0<1>:d    r46.0<0;1,0>:d    6:w               {Compacted,I@4}
(W)     mov (2|M0)               r55.0<1>:ud   r54.2<1;1,0>:ud                  {F@1}
        shr (8|M0)               r40.0<1>:ud   r31.0<1;1,0>:ud   r103.0<1;1,0>:d
        shl (8|M0)               r35.0<1>:d    r35.0<1;1,0>:d    8:w               {Compacted,I@4}
        mov (8|M0)               r33.0<1>:d    r[a0.0]<1,0>:d
        add (8|M0)               acc0.0<1>:d   r47.0<0;1,0>:d    r105.0<1;1,0>:d  {I@5}
(W)     sel (2|M0)    (ge)f0.0   r56.0<1>:f    r54.0<1;1,0>:f    r55.0<1;1,0>:f   {I@5}
        shr (8|M0)               acc2.0<1>:ud  r27.0<1;1,0>:ud   r103.0<1;1,0>:d
        shl (8|M0)               r40.0<1>:d    r40.0<1;1,0>:d    16:w               {Compacted,I@5}
        and (8|M0)               r35.0<1>:d    r35.0<1;1,0>:d    0xFF00:uw              {I@5}
        shr (8|M0)               r45.0<1>:ud   r33.0<1;1,0>:ud   r103.0<1;1,0>:d  {I@5}
        or (8|M0)                acc0.0<1>:d   acc0.0<1;1,0>:d   r80.7<0;1,0>:d
(W)     sel (1|M0)    (ge)f0.0   r104.1<1>:f   r56.0<0;1,0>:f    r56.1<0;1,0>:f   {F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
        and (8|M0)               r40.0<1>:d    r40.0<1;1,0>:d    16711680:d               {I@5}
        bfn.0xF8 (8|M0)          acc2.0<1>:ud  acc2.0<1;0>:ud    r80.6<0;0>:ud     r35.0<1>:ud      {I@5} // s0&s1|s2
        shl (8|M0)               r45.0<1>:d    r45.0<1;1,0>:d    24:w               {Compacted,I@5}
        add (8|M0)               acc0.0<1>:d   r106.0<0;1,0>:d   acc0.0<1;1,0>:d
(W)     cmp (8|M0)    (gt)f0.1   null<1>:f     r104.1<0;1,0>:f   0.0:f               {F@1}
        bfn.0xFE (8|M0)          r45.0<1>:ud   acc2.0<1;0>:ud    r40.0<1;0>:ud     r45.0<1>:ud      {I@2} // s0|s1|s2
        shl (8|M0)               r48.0<1>:d    acc0.0<1;1,0>:d   2:w
(W)     add (1|M0)               r97.7<1>:d    r80.3<0;1,0>:d    2:w
        send.ugm (8|M0)          null     r48     r45:1   a0.0        0x22000504           {ExBSO,A@2,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
(~f0.1) goto (8|M0)                          L6944                  L6944
L6880:
        sync.allrd                           ($2,$5)
(W)     math.inv (1|M0)          r2.0<1>:f     r104.1<0;1,0>:f                  {$7}
(W)     mul (1|M0)               r104.2<1>:f   r2.0<0;1,0>:f     127.0:f               {$7.dst}
        goto (8|M0)                          L6944                  L6968
L6944:
        join (8|M0)                          L6968
L6960:
(W)     mov (1|M0)               r104.2<1>:f   0.0:f                               {Compacted}
L6968:
        join (8|M0)                          L9248
L6984:
(~f1.1) goto (8|M0)                          L7112                  L7112
L7000:
(W)     mul (1|M0)               acc0.0<1>:d   r97.7<0;1,0>:d    r2.6<0;1,0>:uw   {I@6}
(W)     mach (1|M0)              r3.0<1>:d     r97.7<0;1,0>:d    r2.3<0;1,0>:d
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r4.0<1>:d     r3.0<0;1,0>:d     r80.0<0;1,0>:d   {Compacted,I@2}
        sync.nop                             null                             {Compacted,$5.src}
(W)     mul (1|M0)               r2.0<1>:f     r104.1<0;1,0>:f   7.874016e-03:f               {$2.src}
(W)     shl (1|M0)               r5.0<1>:ud    r4.0<0;1,0>:d     2:w               {I@1}
(W)     send.ugm (1|M0)          null     r5      r2:1    a0.0        0x22008504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L7112:
        join (8|M0)                          L9248
L7128:
        mul (8|M0)               acc0.0<1>:f   r90.0<1;1,0>:f    r104.2<0;1,0>:f  {Compacted}
        mul (8|M0)               acc1.0<1>:f   r91.0<1;1,0>:f    r104.2<0;1,0>:f  {Compacted}
        rnde (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   r89.0<1;1,0>:f    r104.2<0;1,0>:f  {Compacted}
        mul (8|M0)               acc3.0<1>:f   r92.0<1;1,0>:f    r104.2<0;1,0>:f  {Compacted}
        rnde (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   -127.0:f
        rnde (8|M0)              acc2.0<1>:f   acc2.0<1;1,0>:f
        rnde (8|M0)              acc3.0<1>:f   acc3.0<1;1,0>:f
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   acc1.0<1;1,0>:f   -127.0:f
        sel (8|M0)    (lt)f0.0   r15.0<1>:f    acc0.0<1;1,0>:f   127.0:f
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc2.0<1;1,0>:f   -127.0:f
        sel (8|M0)    (ge)f0.0   acc2.0<1>:f   acc3.0<1;1,0>:f   -127.0:f
        sel (8|M0)    (lt)f0.0   r17.0<1>:f    acc1.0<1;1,0>:f   127.0:f
        mov (8|M0)               r21.0<1>:d    r15.0<1;1,0>:f                   {Compacted,F@4}
        sel (8|M0)    (lt)f0.0   r13.0<1>:f    acc0.0<1;1,0>:f   127.0:f
        sel (8|M0)    (lt)f0.0   r19.0<1>:f    acc2.0<1;1,0>:f   127.0:f
        mov (8|M0)               r25.0<1>:d    r17.0<1;1,0>:f                   {Compacted,F@3}
        shl (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    8:w               {Compacted,I@2}
        shl (8|M0)               r26.0<1>:uw   r99.0<2;1,0>:uw   0x2:uw              {Compacted}
        mov (8|M0)               r20.0<1>:d    r13.0<1;1,0>:f                   {Compacted,F@2}
        mov (8|M0)               r108.0<1>:d   r19.0<1;1,0>:f                   {Compacted,F@1}
        shl (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    16:w               {Compacted,I@5}
        and (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    0xFF00:uw              {I@5}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        shl (8|M0)               r108.0<1>:d   r108.0<1;1,0>:d   24:w               {Compacted,I@4}
        and (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    16711680:d               {I@4}
        bfn.0xF8 (8|M0)          acc0.0<1>:ud  r20.0<1;0>:ud     r80.6<0;0>:ud     r21.0<1>:ud      {I@4} // s0&s1|s2
        add (8|M0)               a0.0<1>:uw    r26.0<1;1,0>:uw   0xD80:uw              {A@1}
        bfn.0xFE (8|M0)          r108.0<1>:ud  acc0.0<1;0>:ud    r25.0<1;0>:ud     r108.0<1>:ud     {I@3} // s0|s1|s2
        shl (8|M0)               r28.0<1>:uw   r100.0<2;1,0>:uw  0x2:uw              {Compacted}
        shl (8|M0)               r30.0<1>:uw   r101.0<2;1,0>:uw  0x2:uw              {Compacted}
        mov (8|M0)               r27.0<1>:d    r[a0.0]<1,0>:d                   {I@3}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r28.0<1;1,0>:uw   0xD80:uw              {A@1}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r93.0<1;1,0>:f  (abs)r94.0<1;1,0>:f {Compacted}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r95.0<1;1,0>:f  (abs)r96.0<1;1,0>:f {Compacted}
(W)     mov (8|M0)               r52.0<1>:f    -inf:f                               {Compacted}
        mov (8|M0)               r29.0<1>:d    r[a0.0]<1,0>:d
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r30.0<1;1,0>:uw   0xD80:uw              {A@1}
        sel (8|M0)    (ge)f0.0   r52.0<1>:f    acc0.0<1;1,0>:f   0.0:f               {Compacted}
        shl (8|M0)               r32.0<1>:uw   r102.0<2;1,0>:uw  0x2:uw              {Compacted}
(W)     mov (4|M0)               r53.0<1>:ud   r52.4<1;1,0>:ud                  {F@1}
        mov (8|M0)               r31.0<1>:d    r[a0.0]<1,0>:d
(W)     add3 (1|M0)              r46.0<1>:d    r104.0<0;0>:d     r80.3<0;0>:d      2:w
(W)     sel (4|M0)    (ge)f0.0   r54.0<1>:f    r52.0<1;1,0>:f    r53.0<1;1,0>:f   {I@3}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r32.0<1;1,0>:uw   0xD80:uw              {A@1}
        shr (8|M0)               r35.0<1>:ud   r29.0<1;1,0>:ud   r103.0<1;1,0>:d
(W)     shl (1|M0)               r47.0<1>:d    r46.0<0;1,0>:d    6:w               {Compacted,I@4}
(W)     mov (2|M0)               r55.0<1>:ud   r54.2<1;1,0>:ud                  {F@1}
        shr (8|M0)               r40.0<1>:ud   r31.0<1;1,0>:ud   r103.0<1;1,0>:d
        shl (8|M0)               r35.0<1>:d    r35.0<1;1,0>:d    8:w               {Compacted,I@4}
        mov (8|M0)               r33.0<1>:d    r[a0.0]<1,0>:d
        add (8|M0)               acc0.0<1>:d   r47.0<0;1,0>:d    r105.0<1;1,0>:d  {I@5}
(W)     sel (2|M0)    (ge)f0.0   r56.0<1>:f    r54.0<1;1,0>:f    r55.0<1;1,0>:f   {I@5}
        shr (8|M0)               acc2.0<1>:ud  r27.0<1;1,0>:ud   r103.0<1;1,0>:d
        shl (8|M0)               r40.0<1>:d    r40.0<1;1,0>:d    16:w               {Compacted,I@5}
        and (8|M0)               r35.0<1>:d    r35.0<1;1,0>:d    0xFF00:uw              {I@5}
        sync.nop                             null                             {Compacted,$6.src}
        shr (8|M0)               r45.0<1>:ud   r33.0<1;1,0>:ud   r103.0<1;1,0>:d  {I@5}
        or (8|M0)                acc0.0<1>:d   acc0.0<1;1,0>:d   r80.7<0;1,0>:d
(W)     sel (1|M0)    (ge)f0.0   r104.4<1>:f   r56.0<0;1,0>:f    r56.1<0;1,0>:f   {F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
        and (8|M0)               r40.0<1>:d    r40.0<1;1,0>:d    16711680:d               {I@5}
        bfn.0xF8 (8|M0)          acc2.0<1>:ud  acc2.0<1;0>:ud    r80.6<0;0>:ud     r35.0<1>:ud      {I@5} // s0&s1|s2
        shl (8|M0)               r45.0<1>:d    r45.0<1;1,0>:d    24:w               {Compacted,I@5}
        add (8|M0)               acc0.0<1>:d   r106.0<0;1,0>:d   acc0.0<1;1,0>:d
(W)     cmp (8|M0)    (gt)f0.0   null<1>:f     r104.4<0;1,0>:f   0.0:f               {F@1}
        bfn.0xFE (8|M0)          r45.0<1>:ud   acc2.0<1;0>:ud    r40.0<1;0>:ud     r45.0<1>:ud      {I@2} // s0|s1|s2
        shl (8|M0)               r48.0<1>:d    acc0.0<1;1,0>:d   2:w
(W)     add (1|M0)               r104.3<1>:d   r80.3<0;1,0>:d    3:w               {Compacted}
        send.ugm (8|M0)          null     r48     r45:1   a0.0        0x22000504           {ExBSO,A@2,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L8208                  L8208
L8144:
        sync.allrd                           ($2,$5,$8)
(W)     math.inv (1|M0)          r2.0<1>:f     r104.4<0;1,0>:f                  {$10}
(W)     mul (1|M0)               r104.5<1>:f   r2.0<0;1,0>:f     127.0:f               {$10.dst}
        goto (8|M0)                          L8208                  L8232
L8208:
        join (8|M0)                          L8232
L8224:
(W)     mov (1|M0)               r104.5<1>:f   0.0:f                               {Compacted}
L8232:
        join (8|M0)                          L9248
L8248:
(~f1.1) goto (8|M0)                          L8384                  L8384
L8264:
(W)     mul (1|M0)               acc0.0<1>:d   r104.3<0;1,0>:d   r2.6<0;1,0>:uw   {I@6}
(W)     mach (1|M0)              r3.0<1>:d     r104.3<0;1,0>:d   r2.3<0;1,0>:d
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r4.0<1>:d     r3.0<0;1,0>:d     r80.0<0;1,0>:d   {Compacted,I@2}
        sync.allrd                           ($5,$8)
(W)     mul (1|M0)               r2.0<1>:f     r104.4<0;1,0>:f   7.874016e-03:f               {$2.src}
(W)     shl (1|M0)               r5.0<1>:ud    r4.0<0;1,0>:d     2:w               {I@1}
(W)     send.ugm (1|M0)          null     r5      r2:1    a0.0        0x22008504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L8384:
        join (8|M0)                          L9248
L8400:
        mul (8|M0)               acc0.0<1>:f   r94.0<1;1,0>:f    r104.5<0;1,0>:f  {Compacted}
        mul (8|M0)               acc1.0<1>:f   r95.0<1;1,0>:f    r104.5<0;1,0>:f  {Compacted}
        rnde (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   r93.0<1;1,0>:f    r104.5<0;1,0>:f  {Compacted}
        mul (8|M0)               acc3.0<1>:f   r96.0<1;1,0>:f    r104.5<0;1,0>:f  {Compacted}
        rnde (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   -127.0:f
        rnde (8|M0)              acc2.0<1>:f   acc2.0<1;1,0>:f
        rnde (8|M0)              acc3.0<1>:f   acc3.0<1;1,0>:f
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   acc1.0<1;1,0>:f   -127.0:f
        sel (8|M0)    (lt)f0.0   r14.0<1>:f    acc0.0<1;1,0>:f   127.0:f
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc2.0<1;1,0>:f   -127.0:f
        sel (8|M0)    (ge)f0.0   acc2.0<1>:f   acc3.0<1;1,0>:f   -127.0:f
        sel (8|M0)    (lt)f0.0   r16.0<1>:f    acc1.0<1;1,0>:f   127.0:f
        mov (8|M0)               r20.0<1>:d    r14.0<1;1,0>:f                   {Compacted,F@4}
        sel (8|M0)    (lt)f0.0   r12.0<1>:f    acc0.0<1;1,0>:f   127.0:f
        sel (8|M0)    (lt)f0.0   r18.0<1>:f    acc2.0<1;1,0>:f   127.0:f
        mov (8|M0)               r25.0<1>:d    r16.0<1;1,0>:f                   {Compacted,F@3}
        shl (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    8:w               {Compacted,I@2}
        shl (8|M0)               r26.0<1>:uw   r99.0<2;1,0>:uw   0x2:uw              {Compacted}
        mov (8|M0)               r19.0<1>:d    r12.0<1;1,0>:f                   {Compacted,F@2}
        mov (8|M0)               r109.0<1>:d   r18.0<1;1,0>:f                   {Compacted,F@1}
        shl (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    16:w               {Compacted,I@5}
        and (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    0xFF00:uw              {I@5}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        shl (8|M0)               r109.0<1>:d   r109.0<1;1,0>:d   24:w               {Compacted,I@4}
        and (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    16711680:d               {I@4}
        bfn.0xF8 (8|M0)          acc0.0<1>:ud  r19.0<1;0>:ud     r80.6<0;0>:ud     r20.0<1>:ud      {I@4} // s0&s1|s2
        add (8|M0)               a0.0<1>:uw    r26.0<1;1,0>:uw   0xDA0:uw              {A@1}
        bfn.0xFE (8|M0)          r109.0<1>:ud  acc0.0<1;0>:ud    r25.0<1;0>:ud     r109.0<1>:ud     {I@3} // s0|s1|s2
        shl (8|M0)               r28.0<1>:uw   r100.0<2;1,0>:uw  0x2:uw              {Compacted}
        shl (8|M0)               r30.0<1>:uw   r101.0<2;1,0>:uw  0x2:uw              {Compacted}
        mov (8|M0)               r27.0<1>:d    r[a0.0]<1,0>:d                   {I@3}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r28.0<1;1,0>:uw   0xDA0:uw              {A@1}
        shl (8|M0)               r32.0<1>:uw   r102.0<2;1,0>:uw  0x2:uw              {Compacted}
(W)     add3 (1|M0)              r46.0<1>:d    r104.0<0;0>:d     r80.3<0;0>:d      3:w
        shr (8|M0)               acc0.0<1>:ud  r27.0<1;1,0>:ud   r103.0<1;1,0>:d  {I@5}
        mov (8|M0)               r29.0<1>:d    r[a0.0]<1,0>:d
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r30.0<1;1,0>:uw   0xDA0:uw              {A@1}
(W)     shl (1|M0)               r47.0<1>:d    r46.0<0;1,0>:d    6:w               {Compacted,I@5}
        shr (8|M0)               r35.0<1>:ud   r29.0<1;1,0>:ud   r103.0<1;1,0>:d  {I@4}
        add (8|M0)               acc2.0<1>:d   r47.0<0;1,0>:d    r105.0<1;1,0>:d  {I@2}
        mov (8|M0)               r31.0<1>:d    r[a0.0]<1,0>:d
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r32.0<1;1,0>:uw   0xDA0:uw              {A@1}
        shl (8|M0)               r35.0<1>:d    r35.0<1;1,0>:d    8:w               {Compacted,I@5}
        shr (8|M0)               r40.0<1>:ud   r31.0<1;1,0>:ud   r103.0<1;1,0>:d  {I@4}
        or (8|M0)                acc2.0<1>:d   acc2.0<1;1,0>:d   r80.7<0;1,0>:d
        mov (8|M0)               r33.0<1>:d    r[a0.0]<1,0>:d
        and (8|M0)               r35.0<1>:d    r35.0<1;1,0>:d    0xFF00:uw              {I@4}
        shl (8|M0)               r40.0<1>:d    r40.0<1;1,0>:d    16:w               {Compacted,I@4}
        sync.nop                             null                             {Compacted,$9.src}
        shr (8|M0)               r45.0<1>:ud   r33.0<1;1,0>:ud   r103.0<1;1,0>:d  {I@3}
        add (8|M0)               acc2.0<1>:d   r106.0<0;1,0>:d   acc2.0<1;1,0>:d
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
        bfn.0xF8 (8|M0)          acc0.0<1>:ud  acc0.0<1;0>:ud    r80.6<0;0>:ud     r35.0<1>:ud      {I@5} // s0&s1|s2
        and (8|M0)               r40.0<1>:d    r40.0<1;1,0>:d    16711680:d               {I@5}
        shl (8|M0)               r45.0<1>:d    r45.0<1;1,0>:d    24:w               {Compacted,I@5}
        shl (8|M0)               r48.0<1>:d    acc2.0<1;1,0>:d   2:w
        bfn.0xFE (8|M0)          r45.0<1>:ud   acc0.0<1;0>:ud    r40.0<1;0>:ud     r45.0<1>:ud      {I@2} // s0|s1|s2
        send.ugm (8|M0)          null     r48     r45:1   a0.0        0x22000504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9248:
        join (8|M0)                          L9264
L9264:
(W)     mov (8|M0)               r127.0<1>:f   r79.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L9288:
(W)     mov (16|M0)              null<1>:ud    0x171FF9C8:ud
(W)     mov (16|M0)              null<1>:ud    0x1B1E68D6:ud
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
