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
(W)     mov (8|M0)               r15.0<1>:ud   r0.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r6.2<0;1,0>:d     0:w               {A@1}
(~f0.1) goto (8|M0)                          L368                  L368
L336:
(W)     mov (2|M0)               r26.4<1>:d    -1:w
        goto (8|M0)                          L368                  L528
L368:
        join (8|M0)                          L528
L384:
(W)     mov (2|M0)               r2.0<1>:ud    r5.4<1;1,0>:ud                   {$0.dst}
(W)     mov (2|M0)               r3.0<1>:ud    r5.6<1;1,0>:ud                   {$1.dst}
(W)     send.ugm (1|M0)          r17      r2      null:0  0x0            0x02108580           {A@2,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     send.ugm (1|M0)          r26      r3      null:0  0x0            0x02108580           {A@1,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        sync.nop                             null                             {Compacted,$4.dst}
(W)     or (1|M0)                r6.3<1>:d     r17.0<0;1,0>:d    r26.0<0;1,0>:d   {Compacted,$3.dst}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r6.3<0;1,0>:d     0:w               {I@1}
(f0.0)  goto (8|M0)                          L528                  L3832
L496:
(W)     cmp (1|M0)    (ne)f0.0   r26.4<1>:d    r26.0<0;1,0>:d    0:w
(W)     cmp (1|M0)    (ne)f1.1   r26.5<1>:d    r17.0<0;1,0>:d    0:w
L528:
        join (8|M0)                          L3832
L544:
(W)     shl (1|M0)               r2.0<1>:d     r15.1<0;1,0>:d    3:w               {Compacted,$0.dst}
        shr (8|M0)               r3.0<1>:uw    r1.0<1;1,0>:uw    4:w               {$1.dst}
        and (8|M0)               r7.0<1>:w     r1.0<1;1,0>:w     15:w
        add (8|M0)               r27.0<1>:d    r2.0<0;1,0>:d     r3.0<1;1,0>:uw   {I@2}
        mov (8|M0)               r29.0<1>:d    r7.0<1;1,0>:uw                   {I@2}
        shl (8|M0)               r8.0<1>:d     r27.0<1;1,0>:d    4:w               {Compacted,I@2}
        or (8|M0)                r36.0<1>:d    r8.0<1;1,0>:d     r29.0<1;1,0>:d   {Compacted,I@1}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r36.0<1;1,0>:ud   r6.1<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L3832                  L3832
L664:
(W)     shr (1|M0)               r17.1<1>:ud   r6.0<0;1,0>:ud    5:w
(W)     mul (8|M0)               acc0.0<1>:d   r27.0<1;1,0>:d    r17.2<0;1,0>:uw  {Compacted,I@1}
        mach (8|M0)              r2.0<1>:d     r27.0<1;1,0>:d    r17.1<0;1,0>:d   {Compacted}
(W)     shl (1|M0)               r17.2<1>:d    r17.1<0;1,0>:d    2:w
        shl (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     4:w               {Compacted,I@2}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r17.1<0;1,0>:d    0:w
        or (8|M0)                r3.0<1>:d     r2.0<1;1,0>:d     r29.0<1;1,0>:d   {Compacted,I@2}
(W)     shr (1|M0)               r17.3<1>:ud   r17.1<0;1,0>:ud   30:w
        shl (8|M0)               r7.0<1>:d     r3.0<1;1,0>:d     3:w               {Compacted,I@2}
        shr (8|M0)               r10.0<1>:ud   r3.0<1;1,0>:ud    29:w
        shl (8|M0)               r11.0<1>:d    r3.0<1;1,0>:d     1:w               {Compacted}
        addc (8|M0)              r37.0<1>:ud   r7.0<1;1,0>:ud    r4.2<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        shr (8|M0)               acc2.0<1>:ud  r3.0<1;1,0>:ud    31:w
        add3 (8|M0)              r43.0<1>:ud   acc0.0<1;0>:ud    r10.0<1;0>:ud     r4.3<0>:ud       {I@4}
        addc (8|M0)              r48.0<1>:ud   r11.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@4}
        add3 (8|M0)              r49.0<1>:ud   acc0.0<1;0>:ud    acc2.0<1;0>:ud    r4.5<0>:ud
(W)     addc (1|M0)              r51.0<1>:ud   r17.2<0;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r16.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r17.4<1>:ud   r16.0<0;0>:ud     r17.3<0;0>:ud     r4.1<0>:ud       {I@1}
(~f1.0) goto (8|M0)                          L952                  L952
L912:
        mov (8|M0)               r56.0<1>:ud   0x0:ud
        mov (8|M0)               r57.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L952                  L3552
L952:
        join (8|M0)                          L3552
L968:
(W)     mov (1|M0)               r17.5<1>:d    r5.0<0;1,0>:d
(W)     mov (1|M0)               r26.1<1>:f    r5.1<0;1,0>:f                    {Compacted}
(W)     addc (1|M0)              r59.0<1>:ud   r17.2<0;1,0>:ud   r17.5<0;1,0>:ud  {AccWrEn,I@1}
(W)     mov (1|M0)               r17.7<1>:d    0:w
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        mov (8|M0)               r57.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r56.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r26.2<1>:d    r51.0<0;1,0>:d
(W)     add3 (1|M0)              r17.6<1>:ud   r8.0<0;0>:ud      r17.3<0;0>:ud     r26.1<0>:ud      {A@2}
L1080:
        mov (8|M0)               r2.0<2>:d     r37.0<1;1,0>:d
(W)     shl (1|M0)               r6.3<1>:d     r17.7<0;1,0>:d    5:w
        mov (8|M0)               r2.1<2>:d     r43.0<1;1,0>:d
(W)     addc (1|M0)              r9.0<1>:ud    r59.0<0;1,0>:ud   r6.3<0;1,0>:ud   {AccWrEn,I@2}
        send.ugm (8|M0)          r7       r2      null:0  0x0            0x04201580           {A@2,$5} // wr:2+0, rd:2; load.ugm.d32x2.a64
(W)     shr (1|M0)               r12.0<1>:ud   r17.7<0;1,0>:ud   27:w
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r16.0<2>:d    r26.2<0;1,0>:d
(W)     mov (1|M0)               r16.1<2>:d    r17.4<0;1,0>:d
(W)     mov (1|M0)               r18.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@5}
(W)     add3 (1|M0)              r18.1<2>:ud   r14.0<0;0>:ud     r17.6<0;0>:ud     r12.0<0>:ud      {I@3}
(W)     send.ugm (1|M0)          r19      r16     null:0  0x0            0x0210C580           {A@2,$6} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     send.ugm (1|M0)          r20      r18     null:0  0x0            0x0210C580           {A@1,$7} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        mov (8|M0)               r21.0<2>:d    r48.0<1;1,0>:d
(W)     shl (1|M0)               r23.0<1>:d    r17.7<0;1,0>:d    2:w               {Compacted}
        mov (8|M0)               r21.1<2>:d    r49.0<1;1,0>:d
(W)     addc (1|M0)              r25.0<1>:ud   r23.0<0;1,0>:ud   r17.5<0;1,0>:ud  {AccWrEn,I@2}
        send.ugm (8|M0)          r24      r21     null:0  0x0            0x04100B80           {A@2,$8} // wr:2+0, rd:1; load.ugm.d16u32.a64
(W)     shr (1|M0)               r28.0<1>:ud   r17.7<0;1,0>:ud   30:w
(W)     mov (1|M0)               r30.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (2|M0)               r31.0<1>:f    r4.0<1;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r32.0<2>:f    r25.0<0;1,0>:f                   {Compacted,I@3}
(W)     add3 (1|M0)              r32.1<2>:ud   r30.0<0;0>:ud     r28.0<0;0>:ud     r26.1<0>:ud      {I@1}
(W)     send.ugm (1|M0)          r33      r31     null:0  0x0            0x02108580           {A@2,$9} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     send.ugm (1|M0)          r34      r32     null:0  0x0            0x02108580           {A@1,$10} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        addc (8|M0)              r64.0<1>:ud   r37.0<1;1,0>:ud   0x80:ud              {AccWrEn,Compacted}
(W)     add (1|M0)               r17.7<1>:d    r17.7<0;1,0>:d    1:w
        add (8|M0)               r43.0<1>:ud   acc0.0<1;1,0>:ud  r43.0<1;1,0>:ud
        addc (8|M0)              r65.0<1>:ud   r48.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r17.7<0;1,0>:ud   r17.1<0;1,0>:ud  {I@3}
        add (8|M0)               r49.0<1>:ud   acc0.0<1;1,0>:ud  r49.0<1;1,0>:ud
(W)     addc (1|M0)              r67.0<1>:ud   r4.0<0;1,0>:ud    0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$5.src}
(W)     addc (1|M0)              r72.0<1>:ud   r26.2<0;1,0>:ud   0x20:ud              {AccWrEn}
(W)     add (1|M0)               r26.3<1>:ud   r2.0<0;1,0>:ud    r4.1<0;1,0>:ud   {I@2}
(W)     mov (1|M0)               r23.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r17.4<1>:ud   r23.0<0;1,0>:ud   r17.4<0;1,0>:ud  {I@1}
// Each SIMD8 lane owns one vocabulary row. r7:r8 hold the two code
// words, and screen_pack places the two 32-byte activations in r19:r20
// in XMX order. Reuse each weight for both slots, including its complement.
// q - (3 - q) is exactly 2*q - 3. Keep the two FP32 FMA chains separate.
(W) not (8|M0) r9.0<1>:ud r7.0<1;1,0>:ud {$5.dst}
(W) not (8|M0) r10.0<1>:ud r8.0<1;1,0>:ud
    sync.nop null {$6.dst}
    sync.nop null {$7.dst}
    sync.nop null {A@1}
(W) dpas.8x2 (8|M0) r50:d null:d r7:u2 r19.0:b {$11}
(W) dpas.8x2 (8|M0) r52:d null:d r9:u2 r19.0:b {$12}
    mov (8|M0) r85.0<1>:uw r24.0<2;1,0>:uw {$8.dst}
    mov (8|M0) r93.0<1>:f r85.0<1;1,0>:hf {I@1}
    mul (8|M0) acc0.0<1>:f r93.0<1;1,0>:f 0.5:f {F@1}
    sync.nop null {$9.dst}
    mul (8|M0) acc1.0<1>:f acc0.0<1;1,0>:f r33.0<0;1,0>:f {F@1}
    mul (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r34.0<0;1,0>:f {$10.dst}
    sync.nop null {$11.dst}
    add (8|M0) r94.0<1>:d r50.0<1;1,0>:d -r52.0<1;1,0>:d {$12.dst}
    add (8|M0) r95.0<1>:d r51.0<1;1,0>:d -r53.0<1;1,0>:d
        mov (8|M0)               r8.0<1>:f     r94.0<1;1,0>:d                   {Compacted,I@2}
        mov (8|M0)               r16.0<1>:f    r95.0<1;1,0>:d                   {Compacted,I@1}
        mad (8|M0)               r56.0<1>:f    r56.0<1;0>:f      acc1.0<1;0>:f     r8.0<1>:f        {Compacted,F@2}
        mad (8|M0)               r57.0<1>:f    r57.0<1;0>:f      acc0.0<1;0>:f     r16.0<1>:f       {Compacted,F@2}
(~f1.0) goto (8|M0)                          L3552                  L3552
L3472:
(W)     mov (1|M0)               r4.0<2>:f     r67.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r4.1<2>:d     r26.3<0;1,0>:d
(W)     mov (1|M0)               r26.2<1>:d    r72.0<0;1,0>:d
        mov (8|M0)               r48.0<1>:f    r65.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r37.0<1>:d    r64.0<1;1,0>:d
(W)     jmpi                                 L1080
L3552:
        join (8|M0)                          L3832
L3568:
(W)     cmp (8|M0)    (ne)f0.1   null<1>:d     r26.5<0;1,0>:d    0:w
(~f0.1) goto (8|M0)                          L3688                  L3688
L3600:
        shl (8|M0)               r2.0<1>:d     r36.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r10.0<1>:ud   r36.0<1;1,0>:ud   30:w
        addc (8|M0)              r11.0<1>:ud   r2.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted,A@2}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r13.1<2>:ud   r12.0<1;0>:ud     r10.0<1;0>:ud     r4.7<0>:ud       {I@1}
        mov (8|M0)               r13.0<2>:d    r11.0<1;1,0>:d
        send.ugm (8|M0)          null     r13     r56:1   0x0            0x04000584           {A@1,$11} // wr:2+1, rd:0; store.ugm.d32.a64
// best = max(best, key << 32 | ~row) for the rows of all lanes, the order of dense_q6k_head. r75: ~row in the even words, the key in the odd.
        not (8|M0)               r75.0<2>:ud   r36.0<1;1,0>:ud
        or (8|M0)                r75.1<2>:ud   r56.0<1;1,0>:ud   0x80000000:ud
        cmp (8|M0)    (lt)f0.0   null<1>:d     r56.0<1;1,0>:d    0:w
        cmp (8|M0)    (le)f0.1   null<1>:f     r56.0<1;1,0>:f    0x7F7FFFFF:f
        mov (8|M0)               r77.0<2>:ud   r6.4<0;1,0>:ud
(f0.0)  mov (8|M0)               r75.1<2>:d    -r56.0<1;1,0>:d                         {I@3}
        mov (8|M0)               r77.1<2>:ud   r6.5<0;1,0>:ud
(~f0.1) mov (8|M0)               r75.1<2>:ud   0xFFFFFFFF:ud                           {F@1}
        send.ugm (8|M0)          null     r77     r75:2   0x0            0x04000791           {A@1,$13} // atomic_umax.ugm.d64.a64
L3688:
        join (8|M0)                          L3832
L3704:
(W)     cmp (8|M0)    (ne)f0.0   null<1>:d     r26.4<0;1,0>:d    0:w
(~f0.0) goto (8|M0)                          L3832                  L3832
L3736:
        shl (8|M0)               r2.0<1>:d     r36.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r10.0<1>:ud   r36.0<1;1,0>:ud   30:w
        addc (8|M0)              r11.0<1>:ud   r2.0<1;1,0>:ud    r5.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$11.src}
        add3 (8|M0)              r13.1<2>:ud   r12.0<1;0>:ud     r10.0<1;0>:ud     r5.3<0>:ud       {I@1}
        mov (8|M0)               r13.0<2>:d    r11.0<1;1,0>:d
        send.ugm (8|M0)          null     r13     r57:1   0x0            0x04000584           {A@1,$12} // wr:2+1, rd:0; store.ugm.d32.a64
// The same for the second vector, whose gate may be open alone. The first message may still read r75-r78, so it has its own registers.
        not (8|M0)               r81.0<2>:ud   r36.0<1;1,0>:ud
        or (8|M0)                r81.1<2>:ud   r57.0<1;1,0>:ud   0x80000000:ud
        cmp (8|M0)    (lt)f0.0   null<1>:d     r57.0<1;1,0>:d    0:w
        cmp (8|M0)    (le)f0.1   null<1>:f     r57.0<1;1,0>:f    0x7F7FFFFF:f
        mov (8|M0)               r83.0<2>:ud   r6.6<0;1,0>:ud
(f0.0)  mov (8|M0)               r81.1<2>:d    -r57.0<1;1,0>:d                         {I@3}
        mov (8|M0)               r83.1<2>:ud   r6.7<0;1,0>:ud
(~f0.1) mov (8|M0)               r81.1<2>:ud   0xFFFFFFFF:ud                           {F@1}
        send.ugm (8|M0)          null     r83     r81:2   0x0            0x04000791           {A@1,$14} // atomic_umax.ugm.d64.a64
L3832:
        join (8|M0)                          L3848
L3848:
(W)     mov (8|M0)               r127.0<1>:f   r15.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L3872:
(W)     mov (16|M0)              null<1>:ud    0x6910B184:ud
(W)     mov (16|M0)              null<1>:ud    0xCF69B8E0:ud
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
