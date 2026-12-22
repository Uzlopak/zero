L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r41.0<1>:ud   r0.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     addc (1|M0)              r4.0<1>:ud    r3.0<0;1,0>:ud    0x4:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r4.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r5.0<0;1,0>:ud    r3.1<0;1,0>:ud   {I@1}
(W)     send.ugm (1|M0)          r42      r6      null:0  0x0            0x02108580           {A@1,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r42.0<0;1,0>:d    0:w               {$1.dst}
(f0.1)  goto (8|M0)                          L4768                  L4768
L208:
(W)     shl (1|M0)               r42.3<1>:d    r3.3<0;1,0>:d     8:w               {Compacted}
(W)     shl (1|M0)               r42.4<1>:d    r3.2<0;1,0>:d     7:w
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r3.3<0;1,0>:d     0:w
(W)     shl (1|M0)               r3.5<1>:d     r41.1<0;1,0>:d    4:w
(W)     add (1|M0)               r42.5<1>:d    r42.3<0;1,0>:d    r42.4<0;1,0>:d   {I@3}
(W)     mov (1|M0)               r42.1<1>:d    r41.6<0;1,0>:d
(W)     mov (8|M0)               r43.0<1>:w    0x76543210:v
(W)     add (1|M0)               r42.2<1>:d    r41.8<0;1,0>:ub   r3.5<0;1,0>:d    {I@4}
(W)     shr (1|M0)               r42.6<1>:ud   r42.5<0;1,0>:ud   2:w               {I@4}
(~f0.0) goto (8|M0)                          L392                  L392
L360:
(W)     mov (1|M0)               r42.7<1>:d    -32:w
        goto (8|M0)                          L392                  L784
L392:
        join (8|M0)                          L784
L408:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.0<1>:f     r3.3<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r6.0<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r4.2<1>:f     r4.0<0;1,0>:f                    {@2,$2}
(W)     mov (1|M0)               r4.1<1>:f     r42.1<0;1,0>:ud                  {Compacted,I@7}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mad (1|M0)               r5.0<1>:f     r4.2<0;0>:f       r6.0<0;0>:f       r4.2<0>:f        {F@2}
(W)     mov (1|M0)               r3.5<1>:ud    r4.0<0;1,0>:f
(W)     mov (1|M0)               r5.2<1>:ud    r4.1<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r5.1<1>:f     r4.1<0;1,0>:f     r5.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r4.4<1>:d     r3.3<0;1,0>:d     -r3.5<0;1,0>:d   {I@2}
(W)     add (1|M0)               r4.5<1>:d     r42.1<0;1,0>:d    -r5.2<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    r5.1<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r8.0<1>:f     r4.4<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r8.1<1>:f     r4.5<0;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r7.1<1>:f     r7.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r3.5<1>:f     r4.1<0;0>:f       r7.1<0;0>:f       -r4.0<0>:f       {F@1}
(W)     mad (1|M0)               r3.6<1>:f     r8.1<0;0>:f       r7.1<0;0>:f       -r8.0<0>:f
(W)     add (1|M0)               r9.0<1>:f     r3.5<0;1,0>:f     r3.6<0;1,0>:f    {F@1}
(W)     mul (1|M0)               r10.0<1>:f    r5.0<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r6.0<1>:ud    r10.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r11.0<1>:d    r6.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r11.0<0;1,0>:d    r3.6<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r14.0<1>:d    r11.0<0;1,0>:d    r3.3<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r12.0<1>:d    r42.1<0;1,0>:d    -r14.0<0;1,0>:d  {Compacted,I@1}
(W)     cmp (1|M0)    (lt)f1.1   null<1>:ud    r12.0<0;1,0>:ud   r3.3<0;1,0>:ud   {I@1}
(W&~f1.1) sel (1|M0)             r13.0<1>:d    r3.3<0;1,0>:d     0:w
(W)     add3 (1|M0)              r4.0<1>:d     r42.1<0;0>:d      -r14.0<0;0>:d     -r13.0<0>:d      {I@1}
(W)     shl (1|M0)               r42.7<1>:d    r4.0<0;1,0>:d     5:w               {Compacted,I@1}
L784:
        join (8|M0)                          L4768
L800:
(W)     shl (1|M0)               r3.5<1>:d     r42.1<0;1,0>:d    7:w
(W)     mov (1|M0)               r43.5<1>:d    r1.0<0;1,0>:d
(W)     add (1|M0)               r3.6<1>:d     r42.3<0;1,0>:d    r3.5<0;1,0>:d    {I@2}
(W)     shl (1|M0)               r4.2<1>:d     r42.1<0;1,0>:d    12:w
(W)     addc (1|M0)              r4.0<1>:ud    r3.6<0;1,0>:ud    r42.2<0;1,0>:ud  {AccWrEn,I@2}
(W)     shl (1|M0)               r4.3<1>:d     r42.2<0;1,0>:d    5:w
(W)     shl (1|M0)               r4.1<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.1<1>:d     r42.1<0;1,0>:d    2:w               {Compacted}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r5.2<1>:d     r4.2<0;1,0>:d     r4.3<0;1,0>:d    {I@4}
(W)     addc (1|M0)              r46.0<1>:ud   r4.1<0;1,0>:ud    r43.5<0;1,0>:ud  {AccWrEn,I@4}
        or (8|M0)                r8.0<1>:d     r5.2<0;1,0>:d     r43.0<1;1,0>:uw  {I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r7.0<1>:ud    r5.1<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
        shl (8|M0)               r10.0<1>:d    r8.0<1;1,0>:d     4:w               {Compacted,I@3}
        add (8|M0)               r11.0<1>:d    r8.0<1;1,0>:d     8:w               {Compacted}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r76.0<1>:ud   r5.1<0;1,0>:ud    r2.4<0;1,0>:ud   {AccWrEn}
        add (8|M0)               r15.0<1>:d    r8.0<1;1,0>:d     16:w               {Compacted}
        shl (8|M0)               r14.0<1>:d    r11.0<1;1,0>:d    4:w               {Compacted,I@4}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r13.0<1>:ud   r10.0<1;1,0>:ud   r2.0<0;1,0>:ud   {AccWrEn,Compacted}
        add (8|M0)               r19.0<1>:d    r8.0<1;1,0>:d     24:w               {Compacted}
        shl (8|M0)               r18.0<1>:d    r15.0<1;1,0>:d    4:w               {Compacted,I@5}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r17.0<1>:ud   r14.0<1;1,0>:ud   r2.0<0;1,0>:ud   {AccWrEn,Compacted,I@6}
        shl (8|M0)               r22.0<1>:d    r19.0<1;1,0>:d    4:w               {Compacted,I@4}
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r21.0<1>:ud   r18.0<1;1,0>:ud   r2.0<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shr (8|M0)               r11.0<1>:ud   r11.0<1;1,0>:ud   28:w
        mov (8|M0)               r23.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r24.0<1>:ud   r22.0<1;1,0>:ud   r2.0<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shr (8|M0)               r10.0<1>:ud   r8.0<1;1,0>:ud    28:w
        shr (8|M0)               r15.0<1>:ud   r15.0<1;1,0>:ud   28:w
        shr (8|M0)               r19.0<1>:ud   r19.0<1;1,0>:ud   28:w
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r52.1<2>:ud   r20.0<1;0>:ud     r11.0<1;0>:ud     r2.1<0>:ud       {I@7}
        add3 (8|M0)              r48.1<2>:ud   r16.0<1;0>:ud     r10.0<1;0>:ud     r2.1<0>:ud       {I@5}
        add3 (8|M0)              r60.1<2>:ud   r23.0<1;0>:ud     r15.0<1;0>:ud     r2.1<0>:ud       {I@5}
        mov (8|M0)               r52.0<2>:d    r17.0<1;1,0>:d
        add3 (8|M0)              r64.1<2>:ud   r14.0<1;0>:ud     r19.0<1;0>:ud     r2.1<0>:ud       {I@5}
        mov (8|M0)               r48.0<2>:d    r13.0<1;1,0>:d
        mov (8|M0)               r60.0<2>:d    r21.0<1;1,0>:d
        mov (8|M0)               r64.0<2>:d    r24.0<1;1,0>:d
        send.ugm (8|M0)          r29      r52     null:0  0x0            0x04403580           {A@5,$3} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r25      r48     null:0  0x0            0x04403580           {A@3,$4} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r33      r60     null:0  0x0            0x04403580           {A@2,$5} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r37      r64     null:0  0x0            0x04403580           {A@1,$6} // wr:2+0, rd:4; load.ugm.d32x4.a64
(W)     shl (1|M0)               r3.6<1>:d     r3.3<0;1,0>:d     5:w
        cmp (8|M0)    (eq)f1.1   null<1>:w     r43.0<1;1,0>:w    0:w
(W)     shr (1|M0)               r3.7<1>:ud    r4.0<0;1,0>:ud    30:w
(W)     shl (1|M0)               r6.1<1>:d     r5.0<0;1,0>:d     2:w               {Compacted}
(W)     mov (1|M0)               r6.2<1>:d     -r3.6<0;1,0>:d                   {I@4}
(W)     asr (1|M0)               r6.3<1>:d     -r3.6<0;1,0>:d    31:w
        or (8|M0)                r44.0<1>:d    r42.7<0;1,0>:d    r43.0<1;1,0>:uw
(W)     mov (1|M0)               r43.6<1>:d    r1.1<0;1,0>:d
(W)     shr (1|M0)               r7.1<1>:ud    r42.1<0;1,0>:ud   30:w
(W)     and (1|M0)               r46.3<1>:d    r3.4<0;1,0>:d     2:w
(W)     or (1|M0)                r8.0<1>:d     r6.1<0;1,0>:d     r3.7<0;1,0>:d    {I@7}
(W)     shr (1|M0)               r7.2<1>:ud    r6.2<0;1,0>:ud    28:w               {I@7}
(W)     shl (1|M0)               r7.3<1>:d     r6.3<0;1,0>:d     4:w               {Compacted,I@7}
(W)     mov (1|M0)               r46.6<1>:f    r2.6<0;1,0>:f
(W)     mov (1|M0)               r46.7<1>:f    r2.7<0;1,0>:f
(W)     mov (1|M0)               r57.0<1>:d    r1.6<0;1,0>:d
(W)     mov (1|M0)               r57.1<1>:d    r1.7<0;1,0>:d
(W)     shl (1|M0)               r57.2<1>:d    r42.5<0;1,0>:d    2:w
(W)     shr (1|M0)               r78.0<1>:ud   r42.5<0;1,0>:ud   30:w
(W)     shl (1|M0)               r57.3<1>:d    r3.2<0;1,0>:d     2:w
(W)     shr (1|M0)               r78.1<1>:ud   r3.2<0;1,0>:ud    30:w
(W)     mov (1|M0)               r57.4<1>:d    0:w
(W)     add (1|M0)               r43.4<1>:d    r3.5<0;1,0>:d     r42.2<0;1,0>:d
(W)     mov (1|M0)               r76.1<1>:ud   r7.0<0;1,0>:ud
(W)     shl (1|M0)               r46.4<1>:d    -r3.6<0;1,0>:d    4:w
        add (8|M0)               r45.0<1>:d    r44.0<1;1,0>:d    r3.6<0;1,0>:d    {Compacted}
(W)     add3 (1|M0)              r46.1<1>:ud   r9.0<0;0>:ud      r7.1<0;0>:ud      r2.3<0>:ud
(W)     add3 (1|M0)              r46.2<1>:ud   r12.0<0;0>:ud     r7.1<0;0>:ud      r2.5<0>:ud
(f1.1)  cmp (8|M0)    (ne)f1.1   null<1>:d     r46.3<0;1,0>:d    0:w
(W)     add3 (1|M0)              r43.7<1>:ud   r6.0<0;0>:ud      r8.0<0;0>:ud      r43.6<0>:ud
(W)     or (1|M0)                r46.5<1>:d    r7.3<0;1,0>:d     r7.2<0;1,0>:d
        mov (8|M0)               r55.0<1>:f    r29.0<1;1,0>:f                   {Compacted,$3.dst}
        mov (8|M0)               r58.0<1>:f    r30.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r59.0<1>:f    r31.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r56.0<1>:f    r32.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r47.0<1>:f    r25.0<1;1,0>:f                   {Compacted,$4.dst}
        mov (8|M0)               r50.0<1>:f    r26.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r51.0<1>:f    r27.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r54.0<1>:f    r28.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r62.0<1>:f    r33.0<1;1,0>:f                   {Compacted,$5.dst}
        mov (8|M0)               r63.0<1>:f    r34.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r66.0<1>:f    r35.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r67.0<1>:f    r36.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r70.0<1>:f    r37.0<1;1,0>:f                   {Compacted,$6.dst}
        mov (8|M0)               r71.0<1>:f    r38.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r74.0<1>:f    r39.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r75.0<1>:f    r40.0<1;1,0>:f                   {Compacted}
L2000:
        shl (8|M0)               r4.0<1>:d     r45.0<1;1,0>:d    4:w               {Compacted,I@6}
        add (8|M0)               r5.0<1>:d     r45.0<1;1,0>:d    8:w               {Compacted}
        shr (8|M0)               r8.0<1>:ud    r45.0<1;1,0>:ud   28:w
        addc (8|M0)              r6.0<1>:ud    r4.0<1;1,0>:ud    r43.5<0;1,0>:ud  {AccWrEn,Compacted,I@3}
        shl (8|M0)               r7.0<1>:d     r5.0<1;1,0>:d     4:w               {Compacted,I@3}
        add3 (8|M0)              r9.0<1>:ud    acc0.0<1;0>:ud    r8.0<1;0>:ud      r43.6<0>:ud      {I@3}
        addc (8|M0)              r10.0<1>:ud   r7.0<1;1,0>:ud    r43.5<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        shr (8|M0)               r5.0<1>:ud    r5.0<1;1,0>:ud    28:w
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r16.0<1>:d    r45.0<1;1,0>:d    16:w               {Compacted}
        add3 (8|M0)              r12.1<2>:ud   r11.0<1;0>:ud     r5.0<1;0>:ud      r43.6<0>:ud      {I@2}
        mov (8|M0)               r12.0<2>:d    r10.0<1;1,0>:d
        mov (8|M0)               r14.0<2>:d    r6.0<1;1,0>:d
        send.ugm (8|M0)          r96      r12     null:0  0x0            0x04403580           {A@2,$7} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r14.1<2>:d    r9.0<1;1,0>:d
        shl (8|M0)               r4.0<1>:d     r16.0<1;1,0>:d    4:w               {Compacted}
        send.ugm (8|M0)          r92      r14     null:0  0x0            0x04403580           {A@2,$8} // wr:2+0, rd:4; load.ugm.d32x4.a64
        addc (8|M0)              r8.0<1>:ud    r4.0<1;1,0>:ud    r43.5<0;1,0>:ud  {AccWrEn,Compacted,I@1}
        shr (8|M0)               r16.0<1>:ud   r16.0<1;1,0>:ud   28:w
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r5.0<1>:d     r45.0<1;1,0>:d    24:w               {Compacted}
        add3 (8|M0)              r18.1<2>:ud   r7.0<1;0>:ud      r16.0<1;0>:ud     r43.6<0>:ud      {I@2}
        mov (8|M0)               r18.0<2>:d    r8.0<1;1,0>:d
        shl (8|M0)               r10.0<1>:d    r5.0<1;1,0>:d     4:w               {Compacted,I@3}
        send.ugm (8|M0)          r80      r18     null:0  0x0            0x04403580           {A@2,$9} // wr:2+0, rd:4; load.ugm.d32x4.a64
        addc (8|M0)              r11.0<1>:ud   r10.0<1;1,0>:ud   r43.5<0;1,0>:ud  {AccWrEn,Compacted,I@1}
        shr (8|M0)               r5.0<1>:ud    r5.0<1;1,0>:ud    28:w
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r4.0<2>:f     r46.0<0;1,0>:f                   {Compacted}
        sync.nop                             null                             {Compacted,$7.src}
        add3 (8|M0)              r12.1<2>:ud   r22.0<1;0>:ud     r5.0<1;0>:ud      r43.6<0>:ud      {I@1}
        mov (8|M0)               r12.0<2>:d    r11.0<1;1,0>:d
(W)     mov (1|M0)               r4.1<2>:d     r43.7<0;1,0>:d
        send.ugm (8|M0)          r88      r12     null:0  0x0            0x04403580           {A@2,$10} // wr:2+0, rd:4; load.ugm.d32x4.a64
(W)     send.ugm (1|M0)          r7       r4      null:0  0x0            0x02108580           {A@1,$11} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mov (1|M0)               r14.0<2>:d    r76.1<0;1,0>:d                   {$8.src}
(W)     mov (1|M0)               r14.1<2>:f    r46.1<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r76.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r8.1<2>:d     r46.2<0;1,0>:d
        addc (8|M0)              r11.0<1>:ud   r6.0<1;1,0>:ud    r46.4<0;1,0>:ud  {AccWrEn,Compacted}
(W)     send.ugm (1|M0)          r68      r14     null:0  0x0            0x02108580           {A@2,$12} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     send.ugm (1|M0)          r10      r8      null:0  0x0            0x02108580           {A@1,$13} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$12.src}
        sync.nop                             null                             {Compacted,$7.dst}
        mul (8|M0)               acc0.0<1>:f   r56.0<1;1,0>:f    r99.0<1;1,0>:f   {Compacted,A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r98.0<1;0>:f      r59.0<1>:f
        add (8|M0)               r16.0<1>:d    r44.0<1;1,0>:d    8:w               {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r97.0<1;0>:f      r58.0<1>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r96.0<1;0>:f      r55.0<1>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r95.0<1;0>:f      r54.0<1>:f       {$8.dst}
        sync.nop                             null                             {Compacted,$10.src}
        shl (8|M0)               r12.0<1>:d    r16.0<1;1,0>:d    4:w               {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r94.0<1;0>:f      r51.0<1>:f
        add (8|M0)               r13.0<1>:d    r44.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               r21.0<1>:f    acc0.0<1;0>:f     r93.0<1;0>:f      r50.0<1>:f
        addc (8|M0)              r15.0<1>:ud   r12.0<1;1,0>:ud   r43.5<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        mad (8|M0)               acc2.0<1>:f   r21.0<1;0>:f      r92.0<1;0>:f      r47.0<1>:f       {Compacted}
        add (8|M0)               r20.0<1>:d    r44.0<1;1,0>:d    24:w               {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r83.0<1;0>:f      r67.0<1>:f       {$9.dst}
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc2.0<1;0>:f     r82.0<1;0>:f      r66.0<1>:f       {A@1}
        shl (8|M0)               r4.0<1>:d     r13.0<1;1,0>:d    4:w               {Compacted,$11.src}
        mad (8|M0)               r28.0<1>:f    acc0.0<1;0>:f     r81.0<1;0>:f      r63.0<1>:f
        addc (8|M0)              r19.0<1>:ud   r4.0<1;1,0>:ud    r43.5<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        mad (8|M0)               acc2.0<1>:f   r28.0<1;0>:f      r80.0<1;0>:f      r62.0<1>:f       {Compacted}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$10.dst}
        mad (8|M0)               acc0.0<1>:f   acc2.0<1;0>:f     r91.0<1;0>:f      r75.0<1>:f       {A@1}
        shr (8|M0)               r16.0<1>:ud   r16.0<1;1,0>:ud   28:w
        mad (8|M0)               r5.0<1>:f     acc0.0<1;0>:f     r90.0<1;0>:f      r74.0<1>:f
        shl (8|M0)               r8.0<1>:d     r20.0<1;1,0>:d    4:w               {Compacted,$13.src}
        shr (8|M0)               r13.0<1>:ud   r13.0<1;1,0>:ud   28:w
        addc (8|M0)              r12.0<1>:ud   r8.0<1;1,0>:ud    r43.5<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        shr (8|M0)               r20.0<1>:ud   r20.0<1;1,0>:ud   28:w
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r24.1<2>:ud   r14.0<1;0>:ud     r9.0<1;0>:ud      r46.5<0>:ud
        add3 (8|M0)              r28.1<2>:ud   r22.0<1;0>:ud     r16.0<1;0>:ud     r43.6<0>:ud
        add3 (8|M0)              r30.1<2>:ud   r6.0<1;0>:ud      r13.0<1;0>:ud     r43.6<0>:ud      {I@6}
        mov (8|M0)               r24.0<2>:d    r11.0<1;1,0>:d
        add3 (8|M0)              r32.1<2>:ud   r26.0<1;0>:ud     r20.0<1;0>:ud     r43.6<0>:ud      {I@5}
        mov (8|M0)               r28.0<2>:d    r15.0<1;1,0>:d
        mov (8|M0)               r30.0<2>:d    r19.0<1;1,0>:d
        mov (8|M0)               r32.0<2>:d    r12.0<1;1,0>:d
        send.ugm (8|M0)          r100     r24     null:0  0x0            0x04403580           {A@5,$14} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r108     r28     null:0  0x0            0x04403580           {A@3,$15} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r84      r30     null:0  0x0            0x04403580           {A@2,$0} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r112     r32     null:0  0x0            0x04403580           {A@1,$1} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mad (8|M0)               acc0.0<1>:f   r5.0<1;0>:f       r89.0<1;0>:f      r71.0<1>:f       {Compacted}
        mad (8|M0)               r18.0<1>:f    acc0.0<1;0>:f     r88.0<1;0>:f      r70.0<1>:f
(W)     add (1|M0)               r3.5<1>:f     r18.0<0;1,0>:f    r18.1<0;1,0>:f   {F@1}
(W)     add (1|M0)               r3.6<1>:f     r18.2<0;1,0>:f    r18.3<0;1,0>:f
(W)     add (1|M0)               r3.7<1>:f     r18.4<0;1,0>:f    r18.5<0;1,0>:f
(W)     add (1|M0)               r5.0<1>:f     r18.6<0;1,0>:f    r18.7<0;1,0>:f
(W)     add (1|M0)               r5.1<1>:f     r3.5<0;1,0>:f     r3.6<0;1,0>:f    {F@3}
        sync.nop                             null                             {Compacted,$11.dst}
(W)     add (1|M0)               r7.1<1>:f     r3.7<0;1,0>:f     r5.0<0;1,0>:f    {F@2}
(W)     add (1|M0)               r4.0<1>:f     r5.1<0;1,0>:f     r7.1<0;1,0>:f    {F@1}
        sync.nop                             null                             {Compacted,$12.dst}
(W)     mad (1|M0)               r3.5<1>:f     r7.0<0;0>:f       r4.0<0;0>:f       -r68.0<0>:f      {F@1}
        sync.nop                             null                             {Compacted,$13.dst}
(W)     mul (1|M0)               r72.0<1>:f    r3.5<0;1,0>:f     r10.0<0;1,0>:f   {Compacted,F@1}
(~f1.1) goto (8|M0)                          L3384                  L3384
L3288:
(W)     shl (1|M0)               r3.5<1>:d     r43.4<0;1,0>:d    2:w               {F@1}
(W)     shr (1|M0)               r4.0<1>:ud    r43.4<0;1,0>:ud   30:w
(W)     addc (1|M0)              r5.0<1>:ud    r3.5<0;1,0>:ud    r46.6<0;1,0>:ud  {AccWrEn,I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r5.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r6.0<0;0>:ud      r4.0<0;0>:ud      r46.7<0>:ud      {I@1}
(W)     send.ugm (1|M0)          null     r8      r72:1   0x0            0x02008584           {A@1,$2} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L3384:
        join (8|M0)                          L4472
L3400:
        mul (8|M0)               acc0.0<1>:f   r47.0<1;1,0>:f    r68.0<0;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r56.0<1;1,0>:f    r68.0<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r50.0<1;1,0>:f    r68.0<0;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r59.0<1;1,0>:f    r68.0<0;1,0>:f   {Compacted}
        mad (8|M0)               r47.0<1>:f    acc0.0<1;0>:f     r92.0<1;0>:f      r72.0<0>:f       {Compacted}
        mad (8|M0)               r56.0<1>:f    acc1.0<1;0>:f     r99.0<1;0>:f      r72.0<0>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r62.0<1;1,0>:f    r68.0<0;1,0>:f   {Compacted}
        mul (8|M0)               r8.0<1>:f     r51.0<1;1,0>:f    r68.0<0;1,0>:f   {Compacted,$2.src}
        mul (8|M0)               r13.0<1>:f    r58.0<1;1,0>:f    r68.0<0;1,0>:f   {Compacted}
        mad (8|M0)               r50.0<1>:f    acc2.0<1;0>:f     r93.0<1;0>:f      r72.0<0>:f       {Compacted}
        mad (8|M0)               r59.0<1>:f    acc3.0<1;0>:f     r98.0<1;0>:f      r72.0<0>:f       {Compacted}
        mad (8|M0)               r62.0<1>:f    acc0.0<1;0>:f     r80.0<1;0>:f      r72.0<0>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r63.0<1;1,0>:f    r68.0<0;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$15.dst}
        mul (8|M0)               acc2.0<1>:f   r56.0<1;1,0>:f    r111.0<1;1,0>:f  {Compacted,F@7}
        mul (8|M0)               acc3.0<1>:f   r54.0<1;1,0>:f    r68.0<0;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r55.0<1;1,0>:f    r68.0<0;1,0>:f   {Compacted}
        mad (8|M0)               r51.0<1>:f    r8.0<1;0>:f       r94.0<1;0>:f      r72.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r58.0<1>:f    r13.0<1;0>:f      r97.0<1;0>:f      r72.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r63.0<1>:f    acc0.0<1;0>:f     r81.0<1;0>:f      r72.0<0>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r66.0<1;1,0>:f    r68.0<0;1,0>:f   {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r110.0<1;0>:f     r59.0<1>:f       {F@7}
        mad (8|M0)               r54.0<1>:f    acc3.0<1;0>:f     r95.0<1;0>:f      r72.0<0>:f       {Compacted}
        mad (8|M0)               r55.0<1>:f    acc1.0<1;0>:f     r96.0<1;0>:f      r72.0<0>:f       {Compacted}
        mad (8|M0)               r66.0<1>:f    acc0.0<1;0>:f     r82.0<1;0>:f      r72.0<0>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r67.0<1;1,0>:f    r68.0<0;1,0>:f   {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r109.0<1;0>:f     r58.0<1>:f       {F@7}
        mad (8|M0)               r67.0<1>:f    acc0.0<1;0>:f     r83.0<1;0>:f      r72.0<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     r108.0<1;0>:f     r55.0<1>:f       {F@5}
        mul (8|M0)               acc1.0<1>:f   r70.0<1;1,0>:f    r68.0<0;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r103.0<1;0>:f     r54.0<1>:f       {$14.dst}
        mul (8|M0)               acc2.0<1>:f   r71.0<1;1,0>:f    r68.0<0;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r102.0<1;0>:f     r51.0<1>:f
        mad (8|M0)               r70.0<1>:f    acc1.0<1;0>:f     r88.0<1;0>:f      r72.0<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r101.0<1;0>:f     r50.0<1>:f
        mul (8|M0)               acc1.0<1>:f   r74.0<1;1,0>:f    r68.0<0;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r100.0<1;0>:f     r47.0<1>:f
        mad (8|M0)               r71.0<1>:f    acc2.0<1;0>:f     r89.0<1;0>:f      r72.0<0>:f       {Compacted}
        sync.nop                             null                             {Compacted,$0.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r87.0<1;0>:f      r67.0<1>:f       {F@7}
        mul (8|M0)               acc2.0<1>:f   r75.0<1;1,0>:f    r68.0<0;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r86.0<1;0>:f      r66.0<1>:f
        mad (8|M0)               r74.0<1>:f    acc1.0<1;0>:f     r90.0<1;0>:f      r72.0<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r85.0<1;0>:f      r63.0<1>:f
        mad (8|M0)               r75.0<1>:f    acc2.0<1;0>:f     r91.0<1;0>:f      r72.0<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r84.0<1;0>:f      r62.0<1>:f
        cmp (8|M0)    (eq)f1.0   null<1>:w     r43.0<1;1,0>:w    0:w
        sync.nop                             null                             {Compacted,$1.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r115.0<1;0>:f     r75.0<1>:f       {F@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r114.0<1;0>:f     r74.0<1>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r113.0<1;0>:f     r71.0<1>:f
        mad (8|M0)               r6.0<1>:f     acc0.0<1;0>:f     r112.0<1;0>:f     r70.0<1>:f
(W)     mov (4|M0)               r73.0<1>:ud   r6.0<1;1,0>:ud                   {F@1}
(W)     mov (4|M0)               r68.4<1>:ud   r6.4<1;1,0>:ud
(~f1.0) goto (8|M0)                          L4208                  L4208
L3992:
(W)     add (1|M0)               r3.5<1>:f     r73.0<0;1,0>:f    r73.1<0;1,0>:f   {I@3}
(W)     add (1|M0)               r3.6<1>:f     r73.2<0;1,0>:f    r73.3<0;1,0>:f
(W)     add (1|M0)               r4.1<1>:f     r68.4<0;1,0>:f    r68.5<0;1,0>:f   {I@2}
(W)     add (1|M0)               r4.2<1>:f     r68.6<0;1,0>:f    r68.7<0;1,0>:f
(W)     shl (1|M0)               r7.0<1>:d     r43.4<0;1,0>:d    2:w               {Compacted}
(W)     add (1|M0)               r4.0<1>:f     r3.5<0;1,0>:f     r3.6<0;1,0>:f    {F@3}
(W)     add (1|M0)               r5.0<1>:f     r4.1<0;1,0>:f     r4.2<0;1,0>:f    {F@2}
(W)     addc (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r57.0<0;1,0>:ud  {AccWrEn,I@1}
(W)     shr (1|M0)               r8.1<1>:ud    r43.4<0;1,0>:ud   30:w
(W)     add (1|M0)               r6.0<1>:f     r4.0<0;1,0>:f     r5.0<0;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:d    r9.0<0;1,0>:d                    {I@3}
(W)     mul (1|M0)               r8.0<1>:f     r6.0<0;1,0>:f     0x3DB504F3:f               {F@1}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r8.1<0;0>:ud      r57.1<0>:ud      {I@2}
(W)     send.ugm (1|M0)          null     r12     r8:1    0x0            0x02008584           {A@1,$3} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L4208:
        join (8|M0)                          L4472
L4224:
(W)     addc (1|M0)              r69.0<1>:ud   r46.0<0;1,0>:ud   r57.2<0;1,0>:ud  {AccWrEn}
(W)     add (1|M0)               r57.4<1>:d    r57.4<0;1,0>:d    1:w
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r5.0<1>:ud    r76.1<0;1,0>:ud   r57.3<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r57.4<0;1,0>:ud   r42.0<0;1,0>:ud  {I@3}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$3.src}
(W)     addc (1|M0)              r77.0<1>:ud   r76.0<0;1,0>:ud   r57.3<0;1,0>:ud  {AccWrEn}
(W)     add3 (1|M0)              r43.7<1>:ud   r4.0<0;0>:ud      r43.7<0;0>:ud     r78.0<0>:ud      {I@5}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r77.1<1>:ud   r5.0<0;1,0>:ud                   {I@6}
(W)     add3 (1|M0)              r46.1<1>:ud   r8.0<0;0>:ud      r46.1<0;0>:ud     r78.1<0>:ud      {I@5}
(W)     add3 (1|M0)              r46.2<1>:ud   r9.0<0;0>:ud      r46.2<0;0>:ud     r78.1<0>:ud      {I@3}
(~f0.1) goto (8|M0)                          L4472                  L4472
L4408:
        add (8|M0)               r44.0<1>:d    r44.0<1;1,0>:d    r42.6<0;1,0>:d   {Compacted}
        add (8|M0)               r45.0<1>:d    r45.0<1;1,0>:d    r42.6<0;1,0>:d   {Compacted}
(W)     add (1|M0)               r43.4<1>:d    r43.4<0;1,0>:d    r42.4<0;1,0>:d
(W)     mov (2|M0)               r76.0<1>:f    r77.0<1;1,0>:f                   {Compacted,I@7}
(W)     mov (1|M0)               r46.0<1>:f    r69.0<0;1,0>:f                   {Compacted}
(W)     jmpi                                 L2000
L4472:
        join (8|M0)                          L4768
L4488:
(W)     cmp (8|M0)    (ne)f0.0   null<1>:d     r46.3<0;1,0>:d    0:w
(f0.0)  goto (8|M0)                          L4768                  L4768
L4520:
        mov (8|M0)               r4.0<1>:ud    r70.0<1;1,0>:ud
        mov (8|M0)               r5.0<1>:ud    r71.0<1;1,0>:ud
        mov (8|M0)               r6.0<1>:ud    r74.0<1;1,0>:ud
        mov (8|M0)               r7.0<1>:ud    r75.0<1;1,0>:ud
        sync.nop                             null                             {Compacted,$3.src}
        mov (8|M0)               r8.0<1>:ud    r62.0<1;1,0>:ud                  {$2.src}
        mov (8|M0)               r9.0<1>:ud    r63.0<1;1,0>:ud
        mov (8|M0)               r10.0<1>:f    r66.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r11.0<1>:f    r67.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r12.0<1>:f    r55.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r13.0<1>:f    r58.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r14.0<1>:f    r59.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r15.0<1>:f    r56.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r16.0<1>:f    r47.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r17.0<1>:f    r50.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r18.0<1>:f    r51.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r19.0<1>:f    r54.0<1;1,0>:f                   {Compacted}
        send.ugm (8|M0)          null     r48     r16:4   0x0            0x04003584           {A@1,$4} // wr:2+4, rd:0; store.ugm.d32x4.a64
        send.ugm (8|M0)          null     r52     r12:4   0x0            0x04003584           {$5} // wr:2+4, rd:0; store.ugm.d32x4.a64
        send.ugm (8|M0)          null     r60     r8:4    0x0            0x04003584           {A@1,$6} // wr:2+4, rd:0; store.ugm.d32x4.a64
        send.ugm (8|M0)          null     r64     r4:4    0x0            0x04003584           {$7} // wr:2+4, rd:0; store.ugm.d32x4.a64
L4768:
        join (8|M0)                          L4784
L4784:
(W)     mov (8|M0)               r127.0<1>:f   r41.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L4808:
(W)     mov (16|M0)              null<1>:ud    0x2EE567CF:ud
(W)     mov (16|M0)              null<1>:ud    0xFC14B5DB:ud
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
