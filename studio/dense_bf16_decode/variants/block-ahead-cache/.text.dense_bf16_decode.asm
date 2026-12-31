// A turn's 256 bytes of x come by one block load (r102..r109), and movs unpack element 2 * lane and the next. The movs
// are :ud: the same regions on :f operands (a mov, or a mad source of <8;2>) gave wrong bits, as the float pipe takes
// no stride that differs from the destination's. The fused partner of a thread past the last row runs the loop with its
// lanes off, so no send here is (W): neither its loads nor its stores go out.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mov (8|M0)               r2.0<1>:ud    r0.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     5:w               {Compacted,A@1}
(W)     shl (1|M0)               r3.1<1>:d     r2.8<0;1,0>:ub    1:w
(W)     add (1|M0)               r3.2<1>:d     r3.0<0;1,0>:d     r3.1<0;1,0>:d    {I@1}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r3.2<0;1,0>:ud    r1.7<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L2272                  L2272
L152:
(W)     add (1|M0)               r3.3<1>:d     r1.7<0;1,0>:d     -1:w
(W)     or (1|M0)                r4.5<1>:d     r3.2<0;1,0>:d     1:w
(W)     sel (1|M0)    (lt)f0.0   r3.4<1>:ud    r3.2<0;1,0>:ud    r3.3<0;1,0>:ud   {I@2}
(W)     sel (1|M0)    (lt)f0.0   r4.6<1>:ud    r4.5<0;1,0>:ud    r3.3<0;1,0>:ud   {I@2}
(W)     mul (1|M0)               acc0.0<1>:ud  r3.4<0;1,0>:ud    r1.12<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r6.0<1>:ud    r3.4<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn}
(W)     mov (8|M0)               r4.0<1>:w     0x76543210:v
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        shl (8|M0)               r14.0<1>:w    r4.0<1;1,0>:w     1:w               {I@2}
(W)     shl (1|M0)               r3.5<1>:d     r5.0<0;1,0>:d     1:w               {Compacted,I@2}
(W)     shr (1|M0)               r7.5<1>:ud    r1.6<0;1,0>:ud    6:w
(W)     addc (1|M0)              r8.0<1>:ud    r3.5<0;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,I@2}
        mov (8|M0)               r15.0<1>:d    r14.0<1;1,0>:uw
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r4.6<0;1,0>:ud    r1.12<0;1,0>:uw
(W)     mach (1|M0)              r11.0<1>:ud   r4.6<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn}
(W)     shl (1|M0)               r3.7<1>:d     r6.0<0;1,0>:d     1:w               {Compacted}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shr (1|M0)               r3.6<1>:ud    r5.0<0;1,0>:ud    31:w
(W)     shl (1|M0)               r4.7<1>:d     r10.0<0;1,0>:d    1:w               {Compacted,I@2}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r7.5<0;1,0>:d     0:w
        shl (8|M0)               r16.0<1>:d    r15.0<1;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r7.2<1>:d     r11.0<0;1,0>:d    1:w               {Compacted}
(W)     shr (1|M0)               r7.1<1>:ud    r10.0<0;1,0>:ud   31:w
(W)     addc (1|M0)              r12.0<1>:ud   r4.7<0;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,I@5}
(W)     or (1|M0)                r7.0<1>:d     r3.7<0;1,0>:d     r3.6<0;1,0>:d
        shr (8|M0)               acc2.0<1>:ud  r15.0<1;1,0>:ud   30:w
(W)     or (1|M0)                r7.3<1>:d     r7.2<0;1,0>:d     r7.1<0;1,0>:d    {I@4}
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r17.0<1>:ud   r16.0<1;1,0>:ud   r1.0<0;1,0>:ud   {AccWrEn,Compacted}
(W)     add3 (1|M0)              r4.4<1>:ud    r9.0<0;0>:ud      r7.0<0;0>:ud      r1.3<0>:ud       {I@5}
(W)     add3 (1|M0)              r7.4<1>:ud    r13.0<0;0>:ud     r7.3<0;0>:ud      r1.3<0>:ud       {I@3}
        add3 (8|M0)              r18.0<1>:ud   acc0.0<1;0>:ud    acc2.0<1;0>:ud    r1.1<0>:ud
(~f0.1) goto (8|M0)                          L656                  L656
L616:
        mov (8|M0)               r19.0<1>:ud   0x0:ud
        mov (8|M0)               r20.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L656                  L1752
L656:
        join (8|M0)                          L1752
L672:
        mov (8|M0)               r20.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r12.4<1>:d    r12.0<0;1,0>:d
        mov (8|M0)               r19.0<1>:f    0.0:f                               {Compacted,I@4}
(W)     mov (1|M0)               r12.5<1>:d    r8.0<0;1,0>:d
(W)     mov (1|M0)               r7.6<1>:d     0:w
(W)     mov (1|M0)               r24.0<1>:ud   r12.5<0;1,0>:ud                  {A@1}
(W)     mov (1|M0)               r24.1<1>:ud   r4.4<0;1,0>:ud
(W)     mov (1|M0)               r25.0<1>:ud   r12.4<0;1,0>:ud
(W)     mov (1|M0)               r25.1<1>:ud   r7.4<0;1,0>:ud
(W)     mov (1|M0)               r23.0<1>:ud   r17.0<0;1,0>:ud
(W)     mov (1|M0)               r23.1<1>:ud   r18.0<0;1,0>:ud
        send.ugm (1|M0)          r44      r24     null:0  0x0            0x0244E580           {A@1,$0} // load.ugm.d32x32t.a64.uc.ca
        send.ugm (1|M0)          r65      r25     null:0  0x0            0x0244E580           {A@1,$1} // load.ugm.d32x32t.a64.uc.ca
        send.ugm (1|M0)          r102     r23     null:0  0x0            0x0288F580           {A@1,$2} // load.ugm.d32x64t.a64.ca.ca
L736:
(W)     add (1|M0)               r7.6<1>:d     r7.6<0;1,0>:d     1:w              {A@1}
(W)     addc (1|M0)              r99.0<1>:ud   r12.5<0;1,0>:ud   0x80:ud              {AccWrEn}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r7.6<0;1,0>:ud    r7.5<0;1,0>:ud   {I@2}
(W)     mov (1|M0)               r48.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r97.0<1>:ud   r12.4<0;1,0>:ud   0x80:ud              {AccWrEn}
(W)     mov (1|M0)               r97.1<1>:ud   r99.0<0;1,0>:ud                  {I@4}
(W)     mov (1|M0)               r69.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r83.0<1>:ud   r17.0<1;1,0>:ud   0x100:ud              {AccWrEn,Compacted}
(W)     add (1|M0)               r4.4<1>:ud    r48.0<0;1,0>:ud   r4.4<0;1,0>:ud   {I@5}
(W)     add (1|M0)               r7.4<1>:ud    r69.0<0;1,0>:ud   r7.4<0;1,0>:ud   {I@3}
        add (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud  r18.0<1;1,0>:ud
        shl (8|M0)               r49.0<1>:d    r44.0<1;1,0>:d    16:w               {Compacted,$0.dst}
        shl (8|M0)               r75.0<1>:d    r65.0<1;1,0>:d    16:w               {Compacted,$1.dst}
        and (8|M0)               r52.0<1>:d    r44.0<1;1,0>:d    -65536:d
        and (8|M0)               r73.0<1>:d    r65.0<1;1,0>:d    -65536:d
        shl (8|M0)               r53.0<1>:d    r45.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r76.0<1>:d    r66.0<1;1,0>:d    16:w               {Compacted}
        and (8|M0)               r56.0<1>:d    r45.0<1;1,0>:d    -65536:d
        and (8|M0)               r77.0<1>:d    r66.0<1;1,0>:d    -65536:d
        shl (8|M0)               r57.0<1>:d    r46.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r80.0<1>:d    r67.0<1;1,0>:d    16:w               {Compacted}
        and (8|M0)               r60.0<1>:d    r46.0<1;1,0>:d    -65536:d
        and (8|M0)               r81.0<1>:d    r67.0<1;1,0>:d    -65536:d
        shl (8|M0)               r61.0<1>:d    r47.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r84.0<1>:d    r68.0<1;1,0>:d    16:w               {Compacted}
        and (8|M0)               r64.0<1>:d    r47.0<1;1,0>:d    -65536:d
        and (8|M0)               r85.0<1>:d    r68.0<1;1,0>:d    -65536:d
        sync.nop                             null                             {Compacted,$2.dst}
        mov (8|M0)               r26.0<1>:ud   r102.0<2;1,0>:ud
        mov (8|M0)               r27.0<1>:ud   r102.1<2;1,0>:ud
        mov (8|M0)               r30.0<1>:ud   r104.0<2;1,0>:ud
        mov (8|M0)               r31.0<1>:ud   r104.1<2;1,0>:ud
        mov (8|M0)               r38.0<1>:ud   r106.0<2;1,0>:ud
        mov (8|M0)               r39.0<1>:ud   r106.1<2;1,0>:ud
        mov (8|M0)               r42.0<1>:ud   r108.0<2;1,0>:ud
        mov (8|M0)               r43.0<1>:ud   r108.1<2;1,0>:ud
// The next turn's loads go out here, ahead of this turn's arithmetic: every response has been unpacked. The last turn
// asks for nothing.
(W)     mov (1|M0)               r24.0<1>:ud   r99.0<0;1,0>:ud
(W)     mov (1|M0)               r24.1<1>:ud   r4.4<0;1,0>:ud
(W)     mov (1|M0)               r25.0<1>:ud   r97.0<0;1,0>:ud
(W)     mov (1|M0)               r25.1<1>:ud   r7.4<0;1,0>:ud
(W)     mov (1|M0)               r23.0<1>:ud   r83.0<0;1,0>:ud
(W)     mov (1|M0)               r23.1<1>:ud   r18.0<0;1,0>:ud
(W&~f1.1) jmpi                               L1600
        send.ugm (1|M0)          r44      r24     null:0  0x0            0x0244E580           {A@1,$0} // load.ugm.d32x32t.a64.uc.ca
        send.ugm (1|M0)          r65      r25     null:0  0x0            0x0244E580           {A@1,$1} // load.ugm.d32x32t.a64.uc.ca
        send.ugm (1|M0)          r102     r23     null:0  0x0            0x0288F580           {A@1,$2} // load.ugm.d32x64t.a64.ca.ca
L1600:
        mad (8|M0)               acc0.0<1>:f   r19.0<1;0>:f      r26.0<1;0>:f      r49.0<1>:f       {A@1}
        mad (8|M0)               acc1.0<1>:f   r20.0<1;0>:f      r26.0<1;0>:f      r75.0<1>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r27.0<1;0>:f      r52.0<1>:f
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r27.0<1;0>:f      r73.0<1>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r30.0<1;0>:f      r53.0<1>:f
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r30.0<1;0>:f      r76.0<1>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r31.0<1;0>:f      r56.0<1>:f
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r31.0<1;0>:f      r77.0<1>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r38.0<1;0>:f      r57.0<1>:f
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r80.0<1>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r39.0<1;0>:f      r60.0<1>:f
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r39.0<1;0>:f      r81.0<1>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r42.0<1;0>:f      r61.0<1>:f
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r42.0<1;0>:f      r84.0<1>:f
        mad (8|M0)               r19.0<1>:f    acc0.0<1;0>:f     r43.0<1;0>:f      r64.0<1>:f
        mad (8|M0)               r20.0<1>:f    acc1.0<1;0>:f     r43.0<1;0>:f      r85.0<1>:f
(~f1.1) goto (8|M0)                          L1752                  L1752
L1712:
(W)     mov (2|M0)               r12.4<1>:d    r97.0<1;1,0>:d
        mov (8|M0)               r17.0<1>:f    r83.0<1;1,0>:f                   {Compacted}
(W)     jmpi                                 L736
L1752:
        join (8|M0)                          L2272
L1768:
// The last turn asked for nothing, so these return at once.
        sync.nop                             null                             {$0.dst}
        sync.nop                             null                             {$1.dst}
        sync.nop                             null                             {$2.dst}
(W)     mov (8|M0)               r87.0<1>:ud   0x0:ud
        mov (8|M0)               r87.0<1>:ud   r19.0<1;1,0>:ud                  {A@1}
(W)     shl (1|M0)               r7.7<1>:d     r3.2<0;1,0>:d     2:w
(W)     shr (1|M0)               r8.1<1>:ud    r3.2<0;1,0>:ud    30:w
(W)     mov (4|M0)               r100.0<1>:ud  r87.4<1;1,0>:ud                  {I@3}
(W)     addc (1|M0)              r89.0<1>:ud   r7.7<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn,I@3}
(W)     add (4|M0)               r88.0<1>:f    r87.0<1;1,0>:f    r100.0<1;1,0>:f  {I@2}
(W)     mov (1|M0)               r90.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r92.0<2>:f    r89.0<0;1,0>:f                   {Compacted,I@2}
(W)     add (1|M0)               r8.6<1>:f     r88.0<0;1,0>:f    r88.2<0;1,0>:f   {F@2}
(W)     add (1|M0)               r8.7<1>:f     r88.1<0;1,0>:f    r88.3<0;1,0>:f
(W)     add3 (1|M0)              r92.1<2>:ud   r90.0<0;0>:ud     r8.1<0;0>:ud      r1.5<0>:ud       {I@1}
(W)     add (1|M0)               r86.0<1>:f    r8.6<0;1,0>:f     r8.7<0;1,0>:f    {F@1}
        send.ugm (1|M0)          null     r92     r86:1   0x0            0x02008584           {A@1,$6} // store.ugm.d32x1t.a64
L2024:
(W)     mov (8|M0)               r91.0<1>:ud   0x0:ud
        mov (8|M0)               r91.0<1>:f    r20.0<1;1,0>:f                   {Compacted,A@1}
(W)     shl (1|M0)               r9.3<1>:d     r4.5<0;1,0>:d     2:w
(W)     shr (1|M0)               r9.4<1>:ud    r4.5<0;1,0>:ud    30:w
(W)     mov (4|M0)               r101.0<1>:ud  r91.4<1;1,0>:ud                  {F@1}
(W)     addc (1|M0)              r95.0<1>:ud   r9.3<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn,I@3}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r4.5<0;1,0>:ud    r1.7<0;1,0>:ud
(W)     add (4|M0)               r93.0<1>:f    r91.0<1;1,0>:f    r101.0<1;1,0>:f  {I@3}
(W)     mov (1|M0)               r98.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r96.0<2>:f    r95.0<0;1,0>:f                   {Compacted,I@3}
(W)     add (1|M0)               r9.1<1>:f     r93.0<0;1,0>:f    r93.2<0;1,0>:f   {F@2}
(W)     add (1|M0)               r9.2<1>:f     r93.1<0;1,0>:f    r93.3<0;1,0>:f
(W)     add3 (1|M0)              r96.1<2>:ud   r98.0<0;0>:ud     r9.4<0;0>:ud      r1.5<0>:ud       {I@1}
(W)     add (1|M0)               r94.0<1>:f    r9.1<0;1,0>:f     r9.2<0;1,0>:f    {F@1}
(f0.0)  send.ugm (1|M0)          null     r96     r94:1   0x0            0x02008584           {A@1,$7} // store.ugm.d32x1t.a64
L2272:
        join (8|M0)                          L2288
L2288:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L2312:
(W)     mov (16|M0)              null<1>:ud    0x35C3C0F3:ud
(W)     mov (16|M0)              null<1>:ud    0x46637EDB:ud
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
