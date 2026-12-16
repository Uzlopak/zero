L0:
// Native SIMD8. Each lane widens one BF16 word by shifting its bits left
// by 16, preserving signed zero, subnormals and NaN payloads exactly.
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
(~f0.0) goto (8|M0)                          L672                  L672
L368:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.6<0;1,0>:ud    r5.0<0;1,0>:uw
(W)     mach (1|M0)              r8.0<1>:ud    r2.6<0;1,0>:ud    r5.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r6.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        add (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud  r8.0<0;1,0>:ud
        shl (8|M0)               r11.0<1>:d    r9.0<1;1,0>:d     1:w               {Compacted,I@2}
        shr (8|M0)               r12.0<1>:ud   r9.0<1;1,0>:ud    31:w
        shl (8|M0)               r14.0<1>:d    r10.0<1;1,0>:d    1:w               {Compacted,I@3}
        addc (8|M0)              r13.0<1>:ud   r11.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        or (8|M0)                r14.0<1>:d    r14.0<1;1,0>:d    r12.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        shl (8|M0)               r21.0<1>:d    r9.0<1;1,0>:d     2:w               {Compacted}
        add3 (8|M0)              r17.1<2>:ud   r16.0<1;0>:ud     r14.0<1;0>:ud     r4.5<0>:ud       {I@2}
        mov (8|M0)               r17.0<2>:d    r13.0<1;1,0>:d
        shr (8|M0)               r22.0<1>:ud   r9.0<1;1,0>:ud    30:w
        send.ugm (8|M0)          r15      r17     null:0  0x0            0x04100B80           {A@2,$3} // wr:2+0, rd:1; load.ugm.d16u32.a64
        shl (8|M0)               r23.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted}
        addc (8|M0)              r24.0<1>:ud   r21.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted}
        or (8|M0)                r23.0<1>:d    r23.0<1;1,0>:d    r22.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r28.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r25.1<2>:ud   r28.0<1;0>:ud     r23.0<1;0>:ud     r4.7<0>:ud       {I@1}
        mov (8|M0)               r25.0<2>:d    r24.0<1;1,0>:d
        mov (8|M0)               acc0.0<1>:d   r15.0<2;1,0>:uw                  {$3.dst}
        shl (8|M0)               r20.0<1>:d    acc0.0<1;1,0>:d   16:w
        send.ugm (8|M0)          null     r25     r20:1   0x0            0x04000584           {A@1,$4} // wr:2+1, rd:0; store.ugm.d32.a64
L672:
        join (8|M0)                          L688
L688:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L712:
(W)     mov (16|M0)              null<1>:ud    0xE3FE95DF:ud
(W)     mov (16|M0)              null<1>:ud    0x4A6F0DED:ud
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
