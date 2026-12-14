L0:
// Native SIMD8; grid y selects a token of n values. Q8_0 blocks hold 32
// signed bytes after one FP16 scale, 34 bytes total, with no gaps between tokens.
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
        add3 (8|M0)              r6.0<1>:d     r3.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@1}
        sync.nop                             null                             {Compacted,$2.dst}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r6.0<1;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L856                  L856
L368:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.6<0;1,0>:ud    r5.0<0;1,0>:uw
(W)     mach (1|M0)              r8.0<1>:ud    r2.6<0;1,0>:ud    r5.0<0;1,0>:ud   {AccWrEn}
        and (8|M0)               r23.0<1>:d    r6.0<1;1,0>:d     31:w               {Compacted}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r6.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        add (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud  r8.0<0;1,0>:ud
        shr (8|M0)               r13.0<1>:ud   r9.0<1;1,0>:ud    5:w               {I@2}
        shl (8|M0)               r12.0<1>:d    r10.0<1;1,0>:d    27:w               {Compacted,I@2}
        shr (8|M0)               r11.0<1>:ud   r10.0<1;1,0>:ud   5:w
        or (8|M0)                r13.0<1>:d    r13.0<1;1,0>:d    r12.0<1;1,0>:d   {Compacted,I@2}
        mul (8|M0)               r17.0<1>:d    r11.0<1;1,0>:d    0x22:uw              {I@2}
        mul (8|M0)               acc0.0<1>:ud  r13.0<1;1,0>:ud   0x22:uw              {I@2}
        mach (8|M0)              r16.0<1>:ud   r13.0<1;1,0>:ud   0x22:ud              {AccWrEn,Compacted}
        shl (8|M0)               r34.0<1>:d    r9.0<1;1,0>:d     2:w               {Compacted}
        mov (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r14.0<1>:d    r16.0<1;1,0>:d    r17.0<1;1,0>:d   {Compacted,I@3}
        addc (8|M0)              r18.0<1>:ud   r15.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        shr (8|M0)               r35.0<1>:ud   r9.0<1;1,0>:ud    30:w
        add3 (8|M0)              r19.0<1>:ud   acc0.0<1;0>:ud    r14.0<1;0>:ud     r4.5<0>:ud       {I@3}
        addc (8|M0)              r24.0<1>:ud   r18.0<1;1,0>:ud   r23.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
        mov (8|M0)               r20.0<2>:d    r18.0<1;1,0>:d
        add (8|M0)               r25.0<1>:ud   acc0.0<1;1,0>:ud  r19.0<1;1,0>:ud  {I@3}
        addc (8|M0)              r26.0<1>:ud   r24.0<1;1,0>:ud   0x2:ud              {AccWrEn,Compacted,I@3}
        mov (8|M0)               r20.1<2>:d    r19.0<1;1,0>:d
        mov (8|M0)               r27.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r22      r20     null:0  0x0            0x04100B80           {A@2,$3} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r28.1<2>:ud   r27.0<1;1,0>:ud   r25.0<1;1,0>:ud  {Compacted,I@1}
        mov (8|M0)               r28.0<2>:d    r26.0<1;1,0>:d
        shl (8|M0)               r42.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted}
        send.ugm (8|M0)          r30      r28     null:0  0x0            0x04100980           {A@2,$4} // wr:2+0, rd:1; load.ugm.d8u32.a64
        addc (8|M0)              r36.0<1>:ud   r34.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted}
        or (8|M0)                r42.0<1>:d    r42.0<1;1,0>:d    r35.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r37.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r38.1<2>:ud   r37.0<1;0>:ud     r42.0<1;0>:ud     r4.7<0>:ud       {I@1}
        mov (8|M0)               r38.0<2>:d    r36.0<1;1,0>:d
        mov (8|M0)               r40.0<1>:uw   r22.0<2;1,0>:uw                  {$3.dst}
        mov (8|M0)               acc0.0<1>:f   r40.0<1;1,0>:hf                  {I@1}
        mov (8|M0)               r32.0<1>:f    r30.0<4;1,0>:b                   {$4.dst}
        mul (8|M0)               r33.0<1>:f    acc0.0<1;1,0>:f   r32.0<1;1,0>:f   {Compacted,F@1}
        send.ugm (8|M0)          null     r38     r33:1   0x0            0x04000584           {A@1,$5} // wr:2+1, rd:0; store.ugm.d32.a64
L856:
        join (8|M0)                          L872
L872:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L896:
(W)     mov (16|M0)              null<1>:ud    0x5D481360:ud
(W)     mov (16|M0)              null<1>:ud    0xEC408926:ud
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
