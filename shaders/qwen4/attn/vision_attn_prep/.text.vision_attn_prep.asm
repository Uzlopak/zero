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
(W)     mov (8|M0)               r40.0<1>:ud   r0.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($0,$2)
(W)     addc (1|M0)              r2.0<1>:ud    r6.0<0;1,0>:ud    0x4:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r41.0<1>:d    r40.6<0;1,0>:d                   {I@3}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$1.dst}
(W)     mov (1|M0)               r8.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r8.1<2>:ud    r3.0<0;1,0>:ud    r6.1<0;1,0>:ud   {I@1}
(W)     send.ugm (1|M0)          r9       r8      null:0  0x0            0x02108580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (16|M0)   (lt)f1.1   null<1>:d     r41.0<0;1,0>:ud   r9.0<0;1,0>:ud   {$3.dst}
(~f1.1) goto (16|M0)                         L3944                  L3944
L424:
(W)     mov (2|M0)               r2.0<1>:f     r6.0<1;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r41.1<1>:f    r40.1<0;1,0>:f                   {Compacted}
(W)     send.ugm (1|M0)          r51      r2      null:0  0x0            0x0210B580           {A@2,$4} // wr:1+0, rd:1; load.ugm.d32x4t.a64
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r41.1<0;1,0>:ud   r6.4<0;1,0>:ud   {F@1}
(f0.0)  goto (16|M0)                         L568                  L568
L488:
(W)     mul (1|M0)               acc0.0<1>:d   r41.0<0;1,0>:d    r6.10<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r8.0<1>:d     r41.0<0;1,0>:d    r6.5<0;1,0>:d    {Compacted}
(W)     mov (2|M0)               r41.4<1>:f    r4.4<1;1,0>:f
(W)     mov (2|M0)               r41.6<1>:ud   r5.0<1;1,0>:ud
(W)     add3 (1|M0)              r41.2<1>:d    r8.0<0;0>:d       r41.1<0;0>:d      -r6.4<0>:d       {I@2}
        goto (16|M0)                         L568                  L648
L568:
        join (16|M0)                         L648
L584:
(W)     mul (1|M0)               acc0.0<1>:d   r41.0<0;1,0>:d    r6.8<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r41.0<0;1,0>:d    r6.4<0;1,0>:d    {Compacted,$4.src}
(W)     mov (2|M0)               r41.4<1>:ud   r4.2<1;1,0>:ud                   {F@1}
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     r41.1<0;1,0>:d   {Compacted,I@2}
(W)     mov (2|M0)               r41.6<1>:ud   r4.0<1;1,0>:ud
(W)     shl (1|M0)               r41.2<1>:d    r3.0<0;1,0>:d     1:w               {Compacted,I@2}
L648:
        join (16|M0)                         L3944
L664:
(W)     mul (1|M0)               acc0.0<1>:d   r41.2<0;1,0>:d    r6.12<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r72.0<1>:d    r41.2<0;1,0>:d    r6.6<0;1,0>:d
        mov (16|M0)              r8.0<1>:d     r1.0<1;1,0>:uw
        sync.nop                             null                             {Compacted,$4.src}
(W)     shl (1|M0)               r2.0<1>:d     r72.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r12.0<1>:ud   r72.0<0;1,0>:ud   30:w
(W)     addc (1|M0)              r73.0<1>:ud   r2.0<0;1,0>:ud    r41.6<0;1,0>:ud  {AccWrEn,I@2}
        shl (16|M0)              r10.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted}
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        shr (16|M0)              r8.0<1>:ud    r8.0<1;1,0>:ud    30:w
        addc (8|M0)              r15.0<1>:ud   r73.0<0;1,0>:ud   r10.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
        sync.nop                             null                             {Compacted,$4.dst}
(W)     add3 (1|M0)              r51.4<1>:ud   r14.0<0;0>:ud     r12.0<0;0>:ud     r41.7<0>:ud      {I@3}
        mov (8|M0)               r27.0<2>:d    r15.0<1;1,0>:d                   {I@2}
        add3 (8|M0)              r17.0<1>:ud   acc0.0<1;0>:ud    r51.4<0;0>:ud     r8.0<1>:ud       {I@2}
        addc (8|M8)              r16.0<1>:ud   r73.0<0;1,0>:ud   r11.0<1;1,0>:ud  {AccWrEn}
        mov (8|M0)               r27.1<2>:d    r17.0<1;1,0>:d                   {I@2}
        add3 (8|M8)              r18.0<1>:ud   acc0.0<1;0>:ud    r51.4<0;0>:ud     r9.0<1>:ud
        addc (8|M0)              r19.0<1>:ud   r15.0<1;1,0>:ud   0x200:ud              {AccWrEn,Compacted}
        mov (8|M8)               r29.0<2>:d    r16.0<1;1,0>:d                   {I@4}
        mov (8|M0)               r21.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r20.0<1>:ud   r16.0<1;1,0>:ud   0x200:ud              {AccWrEn}
        add (8|M0)               r23.1<2>:ud   r21.0<1;1,0>:ud   r17.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r23.0<2>:d    r19.0<1;1,0>:d
        add (8|M8)               r25.1<2>:ud   r22.0<1;1,0>:ud   r18.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r25.0<2>:d    r20.0<1;1,0>:d
        mov (8|M8)               r29.1<2>:d    r18.0<1;1,0>:d
        send.ugm (16|M0)         r82      r23     null:0  0x0            0x08200580           {A@2,$5} // wr:4+0, rd:2; load.ugm.d32.a64
        send.ugm (16|M0)         r78      r27     null:0  0x0            0x08200580           {A@1,$6} // wr:4+0, rd:2; load.ugm.d32.a64
(W)     mov (8|M0)               r31.0<1>:w    0x76543210:v
(W)     add (8|M0)               r31.8<1>:w    r31.0<1;1,0>:w    8:w               {I@1}
        cmp (16|M0)   (eq)f0.1   null<1>:w     r31.0<1;1,0>:w    0:w               {I@1}
        mul (16|M0)              acc0.0<1>:f   r82.0<1;1,0>:f    r82.0<1;1,0>:f   {Compacted,$5.dst}
        mad (16|M0)              r34.0<1>:f    acc0.0<1;0>:f     r78.0<1;0>:f      r78.0<1>:f       {$6.dst}
(W)     mov (4|M0)               r97.0<1>:f    r34.0<1;1,0>:f                   {F@1}
(W)     mov (4|M0)               r73.4<1>:f    r34.4<1;1,0>:f
(W)     mov (4|M0)               r98.0<1>:f    r35.0<1;1,0>:f
(W)     mov (4|M0)               r86.4<1>:f    r35.4<1;1,0>:f
(~f0.1) goto (16|M0)                         L1408                  L1408
L1208:
(W)     add (1|M0)               r2.0<1>:f     r97.0<0;1,0>:f    r97.1<0;1,0>:f   {Compacted,F@4}
(W)     add (1|M0)               r3.0<1>:f     r97.2<0;1,0>:f    r97.3<0;1,0>:f
(W)     add (1|M0)               r8.0<1>:f     r73.4<0;1,0>:f    r73.5<0;1,0>:f   {F@5}
(W)     add (1|M0)               r9.0<1>:f     r73.6<0;1,0>:f    r73.7<0;1,0>:f
(W)     add (1|M0)               r12.0<1>:f    r98.0<0;1,0>:f    r98.1<0;1,0>:f   {Compacted,F@6}
(W)     add (1|M0)               r13.0<1>:f    r98.2<0;1,0>:f    r98.3<0;1,0>:f
(W)     add (1|M0)               r15.0<1>:f    r86.4<0;1,0>:f    r86.5<0;1,0>:f   {F@7}
(W)     add (1|M0)               r16.0<1>:f    r86.6<0;1,0>:f    r86.7<0;1,0>:f
(W)     add (1|M0)               r7.0<1>:f     r2.0<0;1,0>:f     r3.0<0;1,0>:f    {Compacted,F@7}
(W)     add (1|M0)               r10.0<1>:f    r8.0<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@6}
(W)     add (1|M0)               r14.0<1>:f    r12.0<0;1,0>:f    r13.0<0;1,0>:f   {Compacted,F@5}
(W)     add (1|M0)               r17.0<1>:f    r15.0<0;1,0>:f    r16.0<0;1,0>:f   {Compacted,F@4}
(W)     add (1|M0)               r11.0<1>:f    r7.0<0;1,0>:f     r10.0<0;1,0>:f   {Compacted,F@3}
(W)     add (1|M0)               r18.0<1>:f    r14.0<0;1,0>:f    r17.0<0;1,0>:f   {Compacted,F@2}
(W)     shl (1|M0)               r20.0<1>:d    r40.8<0;1,0>:ub   2:w
(W)     add (1|M0)               r19.0<1>:f    r11.0<0;1,0>:f    r18.0<0;1,0>:f   {Compacted,F@1}
(W)     send.slm (1|M0)          null     r20     r19:1   0x0            0x02008504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32x1t.a32
L1408:
        join (16|M0)                         L3944
L1424:
(W)     send.slm (1|M0)          r2       r40     null:0  0x0            0x0210001F           {$8} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r40.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$8.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$9} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
        mov (16|M0)              r84.0<1>:d    r1.0<1;1,0>:uw
        cmp (16|M0)   (gt)f1.0   null<1>:d     r6.6<0;1,0>:ud    r84.0<1;1,0>:ud  {I@1}
(~f1.0) goto (16|M0)                         L3944                  L3944
L1560:
(W)     mov (1|M0)               r2.0<1>:ud    0x0:uw
(W)     add (1|M0)               r20.0<1>:d    r51.0<0;1,0>:d    r41.0<0;1,0>:d   {Compacted,$7.src}
        sync.nop                             null                             {Compacted,$9.src}
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x0210C500           {A@2,$10} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     shl (1|M0)               r22.0<1>:d    r20.0<0;1,0>:d    4:w               {Compacted,I@1}
(W)     mov (1|M0)               r17.0<1>:f    r6.6<0;1,0>:ud                   {Compacted}
(W)     addc (1|M0)              r24.0<1>:ud   r22.0<0;1,0>:ud   r6.2<0;1,0>:ud   {AccWrEn,I@1}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.inv (1|M0)          r18.0<1>:f    r17.0<0;1,0>:f                   {$11}
(W)     add (1|M0)               r7.0<1>:f     r3.0<0;1,0>:f     0.0:f               {Compacted,$10.dst}
(W)     mov (1|M0)               r25.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r8.0<1>:f     r7.0<0;1,0>:f     r3.1<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               acc0.0<1>:d   r20.0<0;1,0>:d    r6.10<0;1,0>:uw  {Compacted}
(W)     add (1|M0)               r9.0<1>:f     r8.0<0;1,0>:f     r3.2<0;1,0>:f    {Compacted,F@1}
(W)     mach (1|M0)              r28.0<1>:d    r20.0<0;1,0>:d    r6.5<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r10.0<1>:f    r9.0<0;1,0>:f     r3.3<0;1,0>:f    {Compacted,F@1}
(W)     add3 (1|M0)              r29.0<1>:d    r28.0<0;0>:d      r41.1<0;0>:d      -r6.4<0>:d       {I@1}
(W)     add (1|M0)               r11.0<1>:f    r10.0<0;1,0>:f    r3.4<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               acc0.0<1>:d   r29.0<0;1,0>:d    r6.12<0;1,0>:uw  {Compacted,I@1}
(W)     add (1|M0)               r12.0<1>:f    r11.0<0;1,0>:f    r3.5<0;1,0>:f    {Compacted,F@1}
(W)     mach (1|M0)              r87.0<1>:d    r29.0<0;1,0>:d    r6.6<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r13.0<1>:f    r12.0<0;1,0>:f    r3.6<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               acc0.0<1>:d   r41.0<0;1,0>:d    r6.8<0;1,0>:uw   {Compacted}
(W)     add (1|M0)               r16.0<1>:f    r13.0<0;1,0>:f    r3.7<0;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r21.0<1>:f    r6.7<0;1,0>:ud                   {Compacted}
(W)     mach (1|M0)              r30.0<1>:d    r41.0<0;1,0>:d    r6.4<0;1,0>:d    {Compacted}
        sync.nop                             null                             {Compacted,$11.dst}
(W)     mad (1|M0)               r19.0<1>:f    r51.2<0;0>:f      r18.0<0;0>:f      r16.0<0>:f       {Compacted,F@2}
(W)     math.log (1|M0)          r51.7<1>:f    r51.3<0;1,0>:f                   {$12}
(W)     add (1|M0)               r31.0<1>:d    r30.0<0;1,0>:d    r41.1<0;1,0>:d   {Compacted,I@1}
        sync.nop                             null                             {Compacted,F@2}
(W)     math.inv (1|M0)          r51.6<1>:f    r21.0<0;1,0>:f                   {$13}
(W)     shr (1|M0)               r23.0<1>:ud   r20.0<0;1,0>:ud   28:w
        sync.nop                             null                             {Compacted,F@1}
(W)     math.rsqt (1|M0)         r51.5<1>:f    r19.0<0;1,0>:f                   {$14}
        mov (16|M0)              r89.0<1>:f    r84.0<1;1,0>:f                   {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r31.0<0;1,0>:d    r6.12<0;1,0>:uw  {Compacted,I@2}
(W)     shr (1|M0)               r41.3<1>:ud   r6.7<0;1,0>:ud    1:w
(W)     mov (1|M0)               r72.1<1>:d    r5.2<0;1,0>:d
(W)     mov (1|M0)               r72.2<1>:d    r5.3<0;1,0>:d
(W)     mov (1|M0)               r72.3<1>:d    r41.4<0;1,0>:d
(W)     mov (1|M0)               r72.4<1>:d    r41.5<0;1,0>:d
(W)     mov (1|M0)               r72.5<1>:d    r5.4<0;1,0>:d
(W)     mov (1|M0)               r72.6<1>:d    r5.5<0;1,0>:d
(W)     mov (1|M0)               r72.7<1>:d    r5.6<0;1,0>:d
(W)     mov (1|M0)               r73.1<1>:d    r5.7<0;1,0>:d
(W)     mov (1|M0)               r73.2<1>:d    r4.6<0;1,0>:d
(W)     mov (1|M0)               r73.3<1>:d    r4.7<0;1,0>:d
(W)     mov (1|M0)               r86.0<2>:f    r24.0<0;1,0>:f                   {Compacted}
(W)     add3 (1|M0)              r86.1<2>:ud   r25.0<0;0>:ud     r23.0<0;0>:ud     r6.3<0>:ud
(W)     mach (1|M0)              r88.0<1>:d    r31.0<0;1,0>:d    r6.6<0;1,0>:d    {Compacted}
L2136:
(~f0.0) goto (16|M0)                         L2184                  L2184
L2152:
        mov (16|M0)              r91.0<1>:ud   0x0:ud                              {$15.dst}
        goto (16|M0)                         L2184                  L2368
L2184:
        join (16|M0)                         L2368
L2200:
        add (16|M0)              r8.0<1>:d     r72.0<0;1,0>:d    r89.0<1;1,0>:d   {Compacted,F@2}
        shl (16|M0)              r10.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r12.0<1>:ud   r10.0<1;1,0>:ud   r72.1<0;1,0>:ud  {AccWrEn,Compacted,I@1}
        shr (16|M0)              r8.0<1>:ud    r8.0<1;1,0>:ud    30:w
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r11.0<1;1,0>:ud   r72.1<0;1,0>:ud  {AccWrEn}
        sync.nop                             null                             {Compacted,$1.src}
        add3 (8|M0)              r15.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r72.2<0>:ud      {I@2}
        sync.nop                             null                             {Compacted,$0.src}
        mov (8|M8)               r19.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$14.src}
        mov (8|M0)               r15.0<2>:d    r12.0<1;1,0>:d
        add3 (8|M8)              r17.1<2>:ud   r19.0<1;0>:ud     r9.0<1;0>:ud      r72.2<0>:ud      {I@2}
        mov (8|M8)               r17.0<2>:d    r13.0<1;1,0>:d
        send.ugm (16|M0)         r91      r15     null:0  0x0            0x08200580           {A@1,$15} // wr:4+0, rd:2; load.ugm.d32.a64
L2368:
        join (16|M0)                         L3944
L2384:
        shl (16|M0)              r9.0<1>:d     r89.0<1;1,0>:d    2:w               {Compacted}
        addc (8|M0)              r14.0<1>:ud   r9.0<1;1,0>:ud    r72.3<0;1,0>:ud  {AccWrEn,Compacted,I@1}
        shr (16|M0)              r12.0<1>:ud   r89.0<1;1,0>:ud   30:w
        sync.nop                             null                             {Compacted,$1.src}
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$15.src}
        addc (8|M8)              r15.0<1>:ud   r10.0<1;1,0>:ud   r72.3<0;1,0>:ud  {AccWrEn}
        sync.nop                             null                             {Compacted,$0.src}
        add3 (8|M0)              r19.1<2>:ud   r18.0<1;0>:ud     r12.0<1;0>:ud     r72.4<0>:ud      {I@2}
        mov (8|M8)               r23.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r19.0<2>:d    r14.0<1;1,0>:d                   {$14.src}
        add3 (8|M8)              r21.1<2>:ud   r23.0<1;0>:ud     r13.0<1;0>:ud     r72.4<0>:ud      {I@2}
        mov (8|M8)               r21.0<2>:d    r15.0<1;1,0>:d                   {$13.src}
        cmp (16|M0)   (eq)f0.1   null<1>:d     r89.0<1;1,0>:d    r84.0<1;1,0>:d
        send.ugm (16|M0)         r24      r19     null:0  0x0            0x08200580           {A@1,$2} // wr:4+0, rd:2; load.ugm.d32.a64
        cmp (16|M0)   (lt)f1.1   null<1>:d     r89.0<1;1,0>:ud   r6.7<0;1,0>:ud
(f0.1)  sel (16|M0)              acc0.0<1>:f   r78.0<1;1,0>:f    r82.0<1;1,0>:f   {Compacted}
        sync.allwr                           ($13,$14)
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r51.5<0;1,0>:f   {Compacted,$12.dst}
        mul (16|M0)              r93.0<1>:f    acc0.0<1;1,0>:f   r24.0<1;1,0>:f   {Compacted,$2.dst}
(~f1.1) goto (16|M0)                         L3368                  L3368
L2632:
        cmp (16|M0)   (lt)f0.1   null<1>:d     r89.0<1;1,0>:ud   r41.3<0;1,0>:ud  {F@3}
        add (16|M0)              r2.0<1>:d     r89.0<1;1,0>:d    -r41.3<0;1,0>:d  {Compacted}
        add (16|M0)              r12.0<1>:d    r89.0<1;1,0>:d    r41.3<0;1,0>:d   {Compacted}
(f0.1)  sel (16|M0)              r10.0<1>:d    r89.0<1;1,0>:d    r2.0<1;1,0>:d    {Compacted,I@2}
(f0.1)  sel (16|M0)              r16.0<1>:d    r12.0<1;1,0>:d    r2.0<1;1,0>:d    {Compacted,I@2}
(W)     mul (8|M0)               acc0.0<1>:ud  r10.0<1;1,0>:ud   0xAAAB:uw              {A@1}
        shl (16|M0)              r18.0<1>:d    r16.0<1;1,0>:d    2:w               {Compacted,I@2}
(W)     send.ugm (1|M0)          r22      r86     null:0  0x0            0x0210B580           {$3} // wr:1+0, rd:1; load.ugm.d32x4t.a64
        mach (8|M0)              r14.0<1>:ud   r10.0<1;1,0>:ud   0xAAAAAAAB:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:ud  r11.0<1;1,0>:ud   0xAAAB:uw
        mach (8|M8)              r15.0<1>:ud   r11.0<1;1,0>:ud   0xAAAAAAAB:ud              {AccWrEn}
        addc (8|M0)              r23.0<1>:ud   r73.0<0;1,0>:ud   r18.0<1;1,0>:ud  {AccWrEn,Compacted,I@4}
        shr (16|M0)              r28.0<1>:ud   r16.0<1;1,0>:ud   30:w               {$15.src}
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r24.0<1>:ud   r73.0<0;1,0>:ud   r19.0<1;1,0>:ud  {AccWrEn}
        add3 (8|M0)              r33.0<1>:ud   r26.0<1;0>:ud     r51.4<0;0>:ud     r28.0<1>:ud      {I@2}
        mov (8|M8)               r30.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r31.0<1>:ud   r18.0<1;1,0>:ud   r72.3<0;1,0>:ud  {AccWrEn,Compacted}
        add3 (8|M8)              r34.0<1>:ud   r30.0<1;0>:ud     r51.4<0;0>:ud     r29.0<1>:ud      {I@2}
        mov (8|M0)               r35.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r32.0<1>:ud   r19.0<1;1,0>:ud   r72.3<0;1,0>:ud  {AccWrEn}
        mov (8|M0)               r36.1<2>:ud   r33.0<1;1,0>:ud
        mov (8|M8)               r38.1<2>:ud   r34.0<1;1,0>:ud                  {I@4}
        mov (8|M0)               r36.0<2>:d    r23.0<1;1,0>:d
        mov (8|M8)               r42.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M8)               r38.0<2>:d    r24.0<1;1,0>:d
        add3 (8|M0)              r45.1<2>:ud   r35.0<1;0>:ud     r28.0<1;0>:ud     r72.4<0>:ud      {I@7}
        send.ugm (16|M0)         r43      r36     null:0  0x0            0x08200580           {A@2,$4} // wr:4+0, rd:2; load.ugm.d32.a64
        add3 (8|M8)              r47.1<2>:ud   r42.0<1;0>:ud     r29.0<1;0>:ud     r72.4<0>:ud
        mov (8|M0)               r45.0<2>:d    r31.0<1;1,0>:d
        mov (8|M8)               r47.0<2>:d    r32.0<1;1,0>:d
        shr (16|M0)              r52.0<1>:ud   r14.0<1;1,0>:ud   1:w
        send.ugm (16|M0)         r49      r45     null:0  0x0            0x08200580           {A@2,$5} // wr:4+0, rd:2; load.ugm.d32.a64
        mad (16|M0)              r54.0<1>:d    r10.0<1;0>:d      r52.0<1;0>:d      -3:w               {I@1}
        cmp (16|M0)   (eq)f1.0   null<1>:d     r54.0<1;1,0>:d    0:w               {I@1}
        mov (16|M0)              r56.0<1>:f    r10.0<1;1,0>:ud                  {Compacted}
        cmp (16|M0)   (eq)f1.1   r58.0<1>:d    r54.0<1;1,0>:d    1:w
        mul (16|M0)              acc0.0<1>:f   r56.0<1;1,0>:f    -2.0:f               {Compacted,F@1}
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r51.6<0;1,0>:f   {Compacted}
        cmp (16|M0)   (eq)f1.1   r64.0<1>:d    r54.0<1;1,0>:d    3:w
        mul (16|M0)              r56.0<1>:f    acc0.0<1;1,0>:f   r51.7<0;1,0>:f   {Compacted}
        math.exp (16|M0)         r66.0<1>:f    r56.0<1;1,0>:f                   {@1,$6}
(f1.0)  sel (16|M0)              r60.0<1>:d    r22.0<0;1,0>:d    0:w               {Compacted,$3.dst}
        cmp (16|M0)   (eq)f1.0   r62.0<1>:d    r54.0<1;1,0>:d    2:w
        bfn.0xD8 (16|M0)         r60.0<1>:ud   r58.0<1;0>:ud     r22.1<0;0>:ud     r60.0<1>:ud      {I@2} // s0&s1|~s0&s2
        bfn.0xD8 (16|M0)         r60.0<1>:ud   r62.0<1;0>:ud     r22.2<0;0>:ud     r60.0<1>:ud      {I@1} // s0&s1|~s0&s2
        bfn.0xD8 (16|M0)         r60.0<1>:ud   r64.0<1;0>:ud     r22.3<0;0>:ud     r60.0<1>:ud      {I@1} // s0&s1|~s0&s2
        mov (16|M0)              r68.0<1>:f    r60.0<1;1,0>:ud                  {Compacted,I@1}
        sync.nop                             null                             {Compacted,$6.dst}
        mul (16|M0)              r70.0<1>:f    r66.0<1;1,0>:f    r68.0<1;1,0>:f   {Compacted,F@1}
        math.sin (16|M0)         r76.0<1>:f    r70.0<1;1,0>:f                   {@1,$7}
        mul (16|M0)              acc0.0<1>:f   r43.0<1;1,0>:f    r51.5<0;1,0>:f   {Compacted,$4.dst}
        math.cos (16|M0)         r80.0<1>:f    r70.0<1;1,0>:f                   {$8}
        mul (16|M0)              r74.0<1>:f    acc0.0<1;1,0>:f   r49.0<1;1,0>:f   {Compacted,$5.dst}
(f0.1)  mov (16|M0)              r74.0<1>:f    -r74.0<1;1,0>:f                  {Compacted,F@1}
        sync.nop                             null                             {Compacted,$7.dst}
        mul (16|M0)              acc0.0<1>:f   r74.0<1;1,0>:f    r76.0<1;1,0>:f   {Compacted,F@1}
        mad (16|M0)              r93.0<1>:f    acc0.0<1;0>:f     r80.0<1;0>:f      r93.0<1>:f       {$8.dst}
L3368:
        join (16|M0)                         L3944
L3384:
(f0.0)  goto (16|M0)                         L3696                  L3696
L3400:
        add (16|M0)              r2.0<1>:d     r87.0<0;1,0>:d    r89.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r7.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r14.0<1>:ud   r7.0<1;1,0>:ud    r72.5<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        shr (16|M0)              r12.0<1>:ud   r2.0<1;1,0>:ud    30:w
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r15.0<1>:ud   r8.0<1;1,0>:ud    r72.5<0;1,0>:ud  {AccWrEn}
        add3 (8|M0)              r19.1<2>:ud   r18.0<1;0>:ud     r12.0<1;0>:ud     r72.6<0>:ud      {I@2}
        mov (8|M8)               r23.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r24.0<1>:ud   r7.0<1;1,0>:ud    r72.7<0;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r19.0<2>:d    r14.0<1;1,0>:d
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r25.0<1>:ud   r8.0<1;1,0>:ud    r72.7<0;1,0>:ud  {AccWrEn}
        add3 (8|M8)              r21.1<2>:ud   r23.0<1;0>:ud     r13.0<1;0>:ud     r72.6<0>:ud      {I@5}
        mov (8|M8)               r31.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$15.src}
        add3 (8|M0)              r27.1<2>:ud   r26.0<1;0>:ud     r12.0<1;0>:ud     r73.1<0>:ud      {I@4}
        mov (8|M8)               r21.0<2>:d    r15.0<1;1,0>:d
        add3 (8|M8)              r29.1<2>:ud   r31.0<1;0>:ud     r13.0<1;0>:ud     r73.1<0>:ud      {I@3}
        mov (8|M0)               r27.0<2>:d    r24.0<1;1,0>:d
        mov (8|M8)               r29.0<2>:d    r25.0<1;1,0>:d
        send.ugm (16|M0)         null     r19     r93:2   0x0            0x08000584           {A@4,$0} // wr:4+2, rd:0; store.ugm.d32.a64
        send.ugm (16|M0)         null     r27     r91:2   0x0            0x08000584           {A@1,$15} // wr:4+2, rd:0; store.ugm.d32.a64
        goto (16|M0)                         L3696                  L3864
L3696:
        join (16|M0)                         L3864
L3712:
        add (16|M0)              r8.0<1>:d     r88.0<0;1,0>:d    r89.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r10.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r12.0<1>:ud   r10.0<1;1,0>:ud   r73.2<0;1,0>:ud  {AccWrEn,Compacted,I@1}
        shr (16|M0)              r8.0<1>:ud    r8.0<1;1,0>:ud    30:w
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r11.0<1;1,0>:ud   r73.2<0;1,0>:ud  {AccWrEn}
        add3 (8|M0)              r15.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r73.3<0>:ud      {I@2}
        mov (8|M8)               r19.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$0.src}
        mov (8|M0)               r15.0<2>:d    r12.0<1;1,0>:d
        add3 (8|M8)              r17.1<2>:ud   r19.0<1;0>:ud     r9.0<1;0>:ud      r73.3<0>:ud      {I@2}
        mov (8|M8)               r17.0<2>:d    r13.0<1;1,0>:d
        send.ugm (16|M0)         null     r15     r93:2   0x0            0x08000584           {A@1,$1} // wr:4+2, rd:0; store.ugm.d32.a64
L3864:
        join (16|M0)                         L3944
L3880:
        add (16|M0)              r95.0<1>:d    r89.0<1;1,0>:d    128:w               {Compacted}
        cmp (16|M0)   (lt)f1.0   null<1>:d     r95.0<1;1,0>:ud   r6.6<0;1,0>:ud   {I@1}
(~f1.0) goto (16|M0)                         L3944                  L3944
L3920:
        mov (16|M0)              r89.0<1>:f    r95.0<1;1,0>:f                   {Compacted}
(W)     jmpi                                 L2136
L3944:
        join (16|M0)                         L3960
L3960:
(W)     mov (8|M0)               r127.0<1>:f   r40.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L3984:
(W)     mov (16|M0)              null<1>:ud    0x46BA704B:ud
(W)     mov (16|M0)              null<1>:ud    0x499BB26F:ud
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
