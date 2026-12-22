// screen_pack compiled as SIMD16: the shipped source with intel_reqd_sub_group_size(16) and nothing else changed. Not hand-edited.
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
(W)     mov (8|M0)               r44.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r4.3<0;1,0>:d     r44.2<0;1,0>:uw  {A@1}
(W)     mach (1|M0)              r2.0<1>:d     r4.3<0;1,0>:d     r44.1<0;1,0>:d   {$0.dst}
        add3 (16|M0)             r46.0<1>:d    r2.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@1}
        sync.nop                             null                             {Compacted,$2.dst}
        cmp (16|M0)   (lt)f0.0   null<1>:d     r46.0<1;1,0>:ud   r5.2<0;1,0>:ud   {I@1}
(~f0.0) goto (16|M0)                         L3560                  L3560                
L376:
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        shl (16|M0)              r2.0<1>:d     r46.0<1;1,0>:d    7:w               {Compacted,$1.dst}
        add (16|M0)              r6.0<1>:d     r2.0<1;1,0>:d     16:w               {Compacted,I@1}
        send.ugm (16|M0)         r50      r2      null:0  a0.0        0x24803500           {ExBSO,$3} // wr:2+0, rd:8; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (16|M0)         r58      r6      null:0  a0.0        0x24803500           {ExBSO,A@1,$4} // wr:2+0, rd:8; load.ugm.d32x4.a32.bss[a0.0]
        add (16|M0)              r8.0<1>:d     r2.0<1;1,0>:d     32:w               {Compacted}
        send.ugm (16|M0)         r66      r8      null:0  a0.0        0x24803500           {ExBSO,A@1,$5} // wr:2+0, rd:8; load.ugm.d32x4.a32.bss[a0.0]
        add (16|M0)              r10.0<1>:d    r2.0<1;1,0>:d     48:w               {Compacted}
        send.ugm (16|M0)         r74      r10     null:0  a0.0        0x24803500           {ExBSO,A@1,$6} // wr:2+0, rd:8; load.ugm.d32x4.a32.bss[a0.0]
        add (16|M0)              r12.0<1>:d    r2.0<1;1,0>:d     64:w               {Compacted}
        send.ugm (16|M0)         r82      r12     null:0  a0.0        0x24803500           {ExBSO,A@1,$7} // wr:2+0, rd:8; load.ugm.d32x4.a32.bss[a0.0]
        add (16|M0)              r14.0<1>:d    r2.0<1;1,0>:d     80:w               {Compacted}
        send.ugm (16|M0)         r90      r14     null:0  a0.0        0x24803500           {ExBSO,A@1,$8} // wr:2+0, rd:8; load.ugm.d32x4.a32.bss[a0.0]
        add (16|M0)              r16.0<1>:d    r2.0<1;1,0>:d     96:w               {Compacted}
        send.ugm (16|M0)         r98      r16     null:0  a0.0        0x24803500           {ExBSO,A@1,$9} // wr:2+0, rd:8; load.ugm.d32x4.a32.bss[a0.0]
        add (16|M0)              r18.0<1>:d    r2.0<1;1,0>:d     112:w               {Compacted}
        send.ugm (16|M0)         r106     r18     null:0  a0.0        0x24803500           {ExBSO,A@1,$10} // wr:2+0, rd:8; load.ugm.d32x4.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        shl (16|M0)              r48.0<1>:d    r46.0<1;1,0>:d    3:w               {Compacted}
        sel (16|M0)   (ge)f0.0   acc0.0<1>:f   (abs)r50.0<1;1,0>:f  (abs)r52.0<1;1,0>:f {Compacted,$3.dst}
        sel (16|M0)   (ge)f0.0   acc2.0<1>:f   (abs)r54.0<1;1,0>:f  (abs)r56.0<1;1,0>:f {Compacted}
        sync.nop                             null                             {Compacted,$5.src}
        sel (16|M0)   (ge)f0.0   r8.0<1>:f     (abs)r58.0<1;1,0>:f  (abs)r60.0<1;1,0>:f {Compacted,$4.dst}
        sel (16|M0)   (ge)f0.0   r24.0<1>:f    (abs)r62.0<1;1,0>:f  (abs)r64.0<1;1,0>:f {Compacted}
        sel (16|M0)   (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        sync.nop                             null                             {Compacted,$7.src}
        sel (16|M0)   (ge)f0.0   r12.0<1>:f    (abs)r66.0<1;1,0>:f  (abs)r68.0<1;1,0>:f {Compacted,$5.dst}
        sel (16|M0)   (ge)f0.0   acc2.0<1>:f   (abs)r70.0<1;1,0>:f  (abs)r72.0<1;1,0>:f {Compacted}
        sel (16|M0)   (ge)f0.0   r26.0<1>:f    r8.0<1;1,0>:f     r24.0<1;1,0>:f   {Compacted,F@4}
        sel (16|M0)   (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   0.0:f               {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
        sel (16|M0)   (ge)f0.0   r16.0<1>:f    (abs)r74.0<1;1,0>:f  (abs)r76.0<1;1,0>:f {Compacted,$6.dst}
        sel (16|M0)   (ge)f0.0   r18.0<1>:f    (abs)r78.0<1;1,0>:f  (abs)r80.0<1;1,0>:f {Compacted,$10.src}
        sel (16|M0)   (ge)f0.0   acc2.0<1>:f   r12.0<1;1,0>:f    acc2.0<1;1,0>:f  {F@6}
        sel (16|M0)   (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   r26.0<1;1,0>:f   {Compacted,F@5}
        sel (16|M0)   (ge)f0.0   r20.0<1>:f    (abs)r82.0<1;1,0>:f  (abs)r84.0<1;1,0>:f {Compacted,$7.dst}
        sel (16|M0)   (ge)f0.0   r32.0<1>:f    (abs)r86.0<1;1,0>:f  (abs)r88.0<1;1,0>:f {Compacted}
        sel (16|M0)   (ge)f0.0   r6.0<1>:f     r16.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted,F@5}
        sel (16|M0)   (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        sel (16|M0)   (ge)f0.0   r24.0<1>:f    (abs)r90.0<1;1,0>:f  (abs)r92.0<1;1,0>:f {Compacted,$8.dst}
        sel (16|M0)   (ge)f0.0   acc2.0<1>:f   (abs)r94.0<1;1,0>:f  (abs)r96.0<1;1,0>:f {Compacted}
        sel (16|M0)   (ge)f0.0   r8.0<1>:f     r20.0<1;1,0>:f    r32.0<1;1,0>:f   {Compacted,F@5}
        sel (16|M0)   (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted,F@5}
        sel (16|M0)   (ge)f0.0   r28.0<1>:f    (abs)r102.0<1;1,0>:f  (abs)r104.0<1;1,0>:f {Compacted,$9.dst}
        sel (16|M0)   (ge)f0.0   r26.0<1>:f    (abs)r98.0<1;1,0>:f  (abs)r100.0<1;1,0>:f {Compacted}
        sel (16|M0)   (ge)f0.0   r12.0<1>:f    r24.0<1;1,0>:f    acc2.0<1;1,0>:f  {F@6}
        sel (16|M0)   (ge)f0.0   r10.0<1>:f    acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,F@5}
        sel (16|M0)   (ge)f0.0   r16.0<1>:f    (abs)r106.0<1;1,0>:f  (abs)r108.0<1;1,0>:f {Compacted,$10.dst}
        sel (16|M0)   (ge)f0.0   r18.0<1>:f    (abs)r110.0<1;1,0>:f  (abs)r112.0<1;1,0>:f {Compacted}
        sel (16|M0)   (ge)f0.0   r14.0<1>:f    r26.0<1;1,0>:f    r28.0<1;1,0>:f   {Compacted,F@5}
        sel (16|M0)   (ge)f0.0   acc0.0<1>:f   r10.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,F@4}
        sel (16|M0)   (ge)f0.0   acc2.0<1>:f   r16.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted,F@3}
        sel (16|M0)   (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,F@3}
        sel (16|M0)   (ge)f0.0   r114.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        cmp (16|M0)   (gt)f0.1   null<1>:f     r114.0<1;1,0>:f   0.0:f               {F@1}
        shl (16|M0)              r22.0<1>:d    r46.0<1;1,0>:d    2:w               {Compacted}
(f0.1)  math.inv (16|M0)         r2.0<1>:f     r114.0<1;1,0>:f                  {$11}
        mul (16|M0)              r8.0<1>:f     r114.0<1;1,0>:f   7.874016e-03:f              
(f0.1)  mul (16|M0)              r116.0<1>:f   r2.0<1;1,0>:f     127.0:f               {$11.dst}
(~f0.1) mov (16|M0)              r116.0<1>:ud  0x0:ud                              {F@1}
        sync.nop                             null                             {Compacted,I@2}
        send.ugm (16|M0)         null     r22     r8:2    a0.0        0x24000504           {ExBSO,$12} // wr:2+2, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (16|M0)              acc0.0<1>:f   r50.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,I@1}
        mul (16|M0)              acc2.0<1>:f   r66.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted}
        mul (16|M0)              r8.0<1>:f     r58.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$12.src}
        mul (16|M0)              r12.0<1>:f    r74.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted}
        sel (16|M0)   (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   -127.0:f              
        sel (16|M0)   (ge)f0.0   acc2.0<1>:f   acc2.0<1;1,0>:f   -127.0:f              
        sel (16|M0)   (ge)f0.0   r18.0<1>:f    r8.0<1;1,0>:f     -127.0:f               {F@4}
        sel (16|M0)   (ge)f0.0   r26.0<1>:f    r12.0<1;1,0>:f    -127.0:f               {F@4}
        sel (16|M0)   (lt)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   127.0:f              
        sel (16|M0)   (lt)f0.0   acc2.0<1>:f   acc2.0<1;1,0>:f   127.0:f              
        sel (16|M0)   (lt)f0.0   r20.0<1>:f    r18.0<1;1,0>:f    127.0:f               {F@4}
        sel (16|M0)   (lt)f0.0   r28.0<1>:f    r26.0<1;1,0>:f    127.0:f               {F@4}
        rnde (16|M0)             r30.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        rnde (16|M0)             r6.0<1>:f     acc2.0<1;1,0>:f                  {Compacted}
        rnde (16|M0)             r40.0<1>:f    r20.0<1;1,0>:f                   {Compacted,F@4}
        mul (16|M0)              acc0.0<1>:f   r52.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted}
        mul (16|M0)              r22.0<1>:f    r76.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted}
        mul (16|M0)              r18.0<1>:f    r60.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted}
        rnde (16|M0)             r10.0<1>:f    r28.0<1;1,0>:f                   {Compacted,F@7}
        mov (16|M0)              r8.0<4>:b     r6.0<1;1,0>:f                    {F@6}
        mov (16|M0)              r42.0<4>:b    r40.0<1;1,0>:f                   {F@5}
        mul (16|M0)              r20.0<1>:f    r68.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted}
        sel (16|M0)   (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   -127.0:f              
        add (16|M0)              r2.0<1>:d     r5.2<0;1,0>:d     r48.0<1;1,0>:d   {Compacted}
        mov (16|M0)              r32.0<4>:b    r30.0<1;1,0>:f                  
        mov (16|M0)              r14.0<4>:b    r10.0<1;1,0>:f                   {F@3}
        sel (16|M0)   (lt)f0.0   r24.0<1>:f    acc0.0<1;1,0>:f   127.0:f              
        mov (16|M0)              r32.1<4>:b    r42.0<4;1,0>:b                   {I@4}
        sel (16|M0)   (ge)f0.0   acc0.0<1>:f   r18.0<1;1,0>:f    -127.0:f              
        sel (16|M0)   (ge)f0.0   r10.0<1>:f    r22.0<1;1,0>:f    -127.0:f               {I@2}
        mov (16|M0)              r32.2<4>:b    r8.0<4;1,0>:b                   
        sel (16|M0)   (ge)f0.0   acc2.0<1>:f   r20.0<1;1,0>:f    -127.0:f               {F@5}
        shl (16|M0)              r12.0<1>:d    r2.0<1;1,0>:d     2:w               {Compacted}
        sel (16|M0)   (lt)f0.0   r6.0<1>:f     acc0.0<1;1,0>:f   127.0:f              
        mov (16|M0)              r32.3<4>:b    r14.0<4;1,0>:b                  
        sel (16|M0)   (lt)f0.0   acc2.0<1>:f   acc2.0<1;1,0>:f   127.0:f              
        sel (16|M0)   (lt)f0.0   acc0.0<1>:f   r10.0<1;1,0>:f    127.0:f               {F@4}
        rnde (16|M0)             r14.0<1>:f    r24.0<1;1,0>:f                   {Compacted,I@1}
        mul (16|M0)              r10.0<1>:f    r54.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted}
        mul (16|M0)              r22.0<1>:f    r62.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted}
        rnde (16|M0)             r40.0<1>:f    r6.0<1;1,0>:f                    {Compacted,F@6}
        rnde (16|M0)             r16.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        rnde (16|M0)             r20.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        mov (16|M0)              r34.0<4>:b    r14.0<1;1,0>:f                   {F@6}
        sel (16|M0)   (ge)f0.0   r24.0<1>:f    r10.0<1;1,0>:f    -127.0:f               {F@5}
        mul (16|M0)              acc2.0<1>:f   r70.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted}
        mov (16|M0)              r42.0<4>:b    r40.0<1;1,0>:f                   {F@5}
        mul (16|M0)              r6.0<1>:f     r78.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted}
        mov (16|M0)              r18.0<4>:b    r16.0<1;1,0>:f                   {F@5}
        sel (16|M0)   (ge)f0.0   acc0.0<1>:f   r22.0<1;1,0>:f    -127.0:f              
        mov (16|M0)              r8.0<4>:b     r20.0<1;1,0>:f                   {F@5}
        sel (16|M0)   (lt)f0.0   r26.0<1>:f    r24.0<1;1,0>:f    127.0:f               {F@4}
        sel (16|M0)   (ge)f0.0   acc2.0<1>:f   acc2.0<1;1,0>:f   -127.0:f              
        mov (16|M0)              r34.1<4>:b    r42.0<4;1,0>:b                   {I@3}
        sel (16|M0)   (lt)f0.0   r30.0<1>:f    acc0.0<1;1,0>:f   127.0:f              
        sel (16|M0)   (lt)f0.0   acc2.0<1>:f   acc2.0<1;1,0>:f   127.0:f              
        mov (16|M0)              r34.2<4>:b    r18.0<4;1,0>:b                   {I@3}
        mov (16|M0)              r34.3<4>:b    r8.0<4;1,0>:b                    {I@3}
        sel (16|M0)   (ge)f0.0   acc0.0<1>:f   r6.0<1;1,0>:f     -127.0:f               {F@6}
        rnde (16|M0)             r8.0<1>:f     r26.0<1;1,0>:f                   {Compacted,A@1}
        rnde (16|M0)             r40.0<1>:f    r30.0<1;1,0>:f                   {Compacted,F@4}
        rnde (16|M0)             r10.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        sel (16|M0)   (lt)f0.0   r20.0<1>:f    acc0.0<1;1,0>:f   127.0:f              
        mul (16|M0)              r6.0<1>:f     r56.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted}
        mov (16|M0)              r36.0<4>:b    r8.0<1;1,0>:f                    {F@5}
        mul (16|M0)              r18.0<1>:f    r64.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted}
        mul (16|M0)              r8.0<1>:f     r72.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,I@1}
        mul (16|M0)              r24.0<1>:f    r80.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted}
        mov (16|M0)              r42.0<4>:b    r40.0<1;1,0>:f                   {F@7}
        mov (16|M0)              r22.0<4>:b    r10.0<1;1,0>:f                   {F@6}
        rnde (16|M0)             r14.0<1>:f    r20.0<1;1,0>:f                   {Compacted,F@5}
        sel (16|M0)   (ge)f0.0   acc0.0<1>:f   r6.0<1;1,0>:f     -127.0:f               {F@5}
        sel (16|M0)   (ge)f0.0   acc2.0<1>:f   r18.0<1;1,0>:f    -127.0:f               {F@5}
        sel (16|M0)   (ge)f0.0   r10.0<1>:f    r8.0<1;1,0>:f     -127.0:f               {A@1}
        mov (16|M0)              r36.1<4>:b    r42.0<4;1,0>:b                  
        mov (16|M0)              r16.0<4>:b    r14.0<1;1,0>:f                   {F@4}
        sel (16|M0)   (lt)f0.0   r28.0<1>:f    acc0.0<1;1,0>:f   127.0:f              
        sel (16|M0)   (lt)f0.0   acc2.0<1>:f   acc2.0<1;1,0>:f   127.0:f              
        sel (16|M0)   (lt)f0.0   acc0.0<1>:f   r10.0<1;1,0>:f    127.0:f               {F@3}
        mov (16|M0)              r36.2<4>:b    r22.0<4;1,0>:b                  
        sel (16|M0)   (ge)f0.0   r22.0<1>:f    r24.0<1;1,0>:f    -127.0:f               {I@1}
        rnde (16|M0)             r40.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        rnde (16|M0)             r6.0<1>:f     acc0.0<1;1,0>:f                  {Compacted}
        mov (16|M0)              r36.3<4>:b    r16.0<4;1,0>:b                  
        sel (16|M0)   (lt)f0.0   acc0.0<1>:f   r22.0<1;1,0>:f    127.0:f               {F@3}
        rnde (16|M0)             r16.0<1>:f    r28.0<1;1,0>:f                   {Compacted,I@1}
        mul (16|M0)              acc2.0<1>:f   r82.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted}
        mul (16|M0)              r24.0<1>:f    r106.0<1;1,0>:f   r116.0<1;1,0>:f  {Compacted}
        mov (16|M0)              r42.0<4>:b    r40.0<1;1,0>:f                   {F@6}
        mov (16|M0)              r18.0<4>:b    r6.0<1;1,0>:f                    {F@5}
        rnde (16|M0)             r2.0<1>:f     acc0.0<1;1,0>:f                  {Compacted}
        mul (16|M0)              r22.0<1>:f    r98.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted}
        mov (16|M0)              r38.0<4>:b    r16.0<1;1,0>:f                   {F@5}
        mul (16|M0)              acc0.0<1>:f   r90.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sel (16|M0)   (ge)f0.0   r20.0<1>:f    acc2.0<1;1,0>:f   -127.0:f              
        mov (16|M0)              r8.0<4>:b     r2.0<1;1,0>:f                    {F@4}
        mov (16|M0)              r38.1<4>:b    r42.0<4;1,0>:b                   {I@5}
        sel (16|M0)   (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   -127.0:f              
        sel (16|M0)   (ge)f0.0   r4.0<1>:f     r24.0<1;1,0>:f    -127.0:f               {I@3}
        mov (16|M0)              r38.2<4>:b    r18.0<4;1,0>:b                  
        sel (16|M0)   (ge)f0.0   acc2.0<1>:f   r22.0<1;1,0>:f    -127.0:f               {F@5}
        sel (16|M0)   (lt)f0.0   r26.0<1>:f    r20.0<1;1,0>:f    127.0:f               {F@4}
        sel (16|M0)   (lt)f0.0   r14.0<1>:f    acc0.0<1;1,0>:f   127.0:f              
        mov (16|M0)              r38.3<4>:b    r8.0<4;1,0>:b                    {I@3}
        sel (16|M0)   (lt)f0.0   acc2.0<1>:f   acc2.0<1;1,0>:f   127.0:f              
        mul (16|M0)              r20.0<1>:f    r84.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted}
        sel (16|M0)   (lt)f0.0   acc0.0<1>:f   r4.0<1;1,0>:f     127.0:f               {F@6}
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (16|M0)         null     r12     r32:8   a0.0        0x24003504           {ExBSO,$13} // wr:2+8, rd:0; store.ugm.d32x4.a32.bss[a0.0]
        mul (16|M0)              r24.0<1>:f    r108.0<1;1,0>:f   r116.0<1;1,0>:f  {Compacted}
        mul (16|M0)              r22.0<1>:f    r92.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted}
        rnde (16|M0)             r28.0<1>:f    r26.0<1;1,0>:f                   {Compacted,F@7}
        rnde (16|M0)             r10.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        rnde (16|M0)             r6.0<1>:f     acc0.0<1;1,0>:f                  {Compacted}
        sync.nop                             null                             {Compacted,$13.src}
        rnde (16|M0)             r38.0<1>:f    r14.0<1;1,0>:f                   {Compacted,F@7}
        sel (16|M0)   (ge)f0.0   acc0.0<1>:f   r20.0<1;1,0>:f    -127.0:f               {F@7}
        mul (16|M0)              acc2.0<1>:f   r100.0<1;1,0>:f   r116.0<1;1,0>:f  {Compacted}
        mov (16|M0)              r30.0<4>:b    r28.0<1;1,0>:f                   {F@6}
        mov (16|M0)              r16.0<4>:b    r10.0<1;1,0>:f                   {F@5}
        mov (16|M0)              r18.0<4>:b    r6.0<1;1,0>:f                    {F@4}
        mov (16|M0)              r40.0<4>:b    r38.0<1;1,0>:f                   {F@3}
        sel (16|M0)   (lt)f0.0   r2.0<1>:f     acc0.0<1;1,0>:f   127.0:f              
        sel (16|M0)   (ge)f0.0   r8.0<1>:f     acc2.0<1;1,0>:f   -127.0:f              
        sel (16|M0)   (ge)f0.0   acc0.0<1>:f   r22.0<1;1,0>:f    -127.0:f              
        sel (16|M0)   (ge)f0.0   acc2.0<1>:f   r24.0<1;1,0>:f    -127.0:f              
        add (16|M0)              r4.0<1>:d     r12.0<1;1,0>:d    16:w               {Compacted}
        mov (16|M0)              r30.1<4>:b    r40.0<4;1,0>:b                   {I@2}
        sel (16|M0)   (lt)f0.0   r10.0<1>:f    acc0.0<1;1,0>:f   127.0:f              
        sel (16|M0)   (lt)f0.0   r12.0<1>:f    acc2.0<1;1,0>:f   127.0:f               {I@2}
        mov (16|M0)              r30.2<4>:b    r16.0<4;1,0>:b                  
        mul (16|M0)              acc0.0<1>:f   r86.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted}
        mov (16|M0)              r30.3<4>:b    r18.0<4;1,0>:b                  
        sel (16|M0)   (lt)f0.0   acc2.0<1>:f   r8.0<1;1,0>:f     127.0:f               {F@6}
        rnde (16|M0)             r18.0<1>:f    r2.0<1;1,0>:f                    {Compacted,I@1}
        rnde (16|M0)             r38.0<1>:f    r10.0<1;1,0>:f                   {Compacted,F@5}
        rnde (16|M0)             r14.0<1>:f    r12.0<1;1,0>:f                   {Compacted,F@5}
        sel (16|M0)   (ge)f0.0   r24.0<1>:f    acc0.0<1;1,0>:f   -127.0:f              
        rnde (16|M0)             r20.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        mov (16|M0)              r32.0<4>:b    r18.0<1;1,0>:f                   {F@5}
        mul (16|M0)              acc2.0<1>:f   r94.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted}
        mul (16|M0)              acc0.0<1>:f   r102.0<1;1,0>:f   r116.0<1;1,0>:f  {Compacted}
        mov (16|M0)              r40.0<4>:b    r38.0<1;1,0>:f                   {F@6}
        mul (16|M0)              r10.0<1>:f    r110.0<1;1,0>:f   r116.0<1;1,0>:f  {Compacted}
        mov (16|M0)              r8.0<4>:b     r14.0<1;1,0>:f                   {F@6}
        sel (16|M0)   (lt)f0.0   r26.0<1>:f    r24.0<1;1,0>:f    127.0:f               {F@5}
        mov (16|M0)              r22.0<4>:b    r20.0<1;1,0>:f                   {F@5}
        sel (16|M0)   (ge)f0.0   acc2.0<1>:f   acc2.0<1;1,0>:f   -127.0:f              
        sel (16|M0)   (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   -127.0:f              
        mov (16|M0)              r32.1<4>:b    r40.0<4;1,0>:b                   {I@3}
        sel (16|M0)   (lt)f0.0   r28.0<1>:f    acc2.0<1;1,0>:f   127.0:f              
        sel (16|M0)   (lt)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   127.0:f              
        mov (16|M0)              r32.2<4>:b    r22.0<4;1,0>:b                   {I@2}
        mov (16|M0)              r32.3<4>:b    r8.0<4;1,0>:b                   
        sel (16|M0)   (ge)f0.0   acc2.0<1>:f   r10.0<1;1,0>:f    -127.0:f               {F@6}
        rnde (16|M0)             r8.0<1>:f     r26.0<1;1,0>:f                   {Compacted,A@1}
        rnde (16|M0)             r38.0<1>:f    r28.0<1;1,0>:f                   {Compacted,F@4}
        rnde (16|M0)             r6.0<1>:f     acc0.0<1;1,0>:f                  {Compacted}
        mul (16|M0)              r20.0<1>:f    r96.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted}
        sel (16|M0)   (lt)f0.0   r14.0<1>:f    acc2.0<1;1,0>:f   127.0:f              
        mov (16|M0)              r34.0<4>:b    r8.0<1;1,0>:f                    {F@5}
        mul (16|M0)              r22.0<1>:f    r112.0<1;1,0>:f   r116.0<1;1,0>:f  {Compacted}
        mul (16|M0)              acc0.0<1>:f   r104.0<1;1,0>:f   r116.0<1;1,0>:f  {Compacted}
        mul (16|M0)              r10.0<1>:f    r88.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted}
        mov (16|M0)              r40.0<4>:b    r38.0<1;1,0>:f                   {F@7}
        mov (16|M0)              r2.0<4>:b     r6.0<1;1,0>:f                    {F@6}
        sel (16|M0)   (ge)f0.0   acc2.0<1>:f   r20.0<1;1,0>:f    -127.0:f               {F@5}
        rnde (16|M0)             r16.0<1>:f    r14.0<1;1,0>:f                   {Compacted,F@5}
        sel (16|M0)   (ge)f0.0   r6.0<1>:f     acc0.0<1;1,0>:f   -127.0:f               {I@1}
        sel (16|M0)   (ge)f0.0   acc0.0<1>:f   r22.0<1;1,0>:f    -127.0:f               {F@6}
        sel (16|M0)   (ge)f0.0   r24.0<1>:f    r10.0<1;1,0>:f    -127.0:f               {F@5}
        mov (16|M0)              r34.1<4>:b    r40.0<4;1,0>:b                  
        sel (16|M0)   (lt)f0.0   r28.0<1>:f    acc2.0<1;1,0>:f   127.0:f              
        mov (16|M0)              r18.0<4>:b    r16.0<1;1,0>:f                   {F@5}
        mov (16|M0)              r34.2<4>:b    r2.0<4;1,0>:b                   
        sel (16|M0)   (lt)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   127.0:f              
        sel (16|M0)   (lt)f0.0   acc2.0<1>:f   r6.0<1;1,0>:f     127.0:f               {F@5}
        sel (16|M0)   (lt)f0.0   r26.0<1>:f    r24.0<1;1,0>:f    127.0:f               {F@4}
        rnde (16|M0)             r38.0<1>:f    r28.0<1;1,0>:f                   {Compacted,F@4}
        rnde (16|M0)             r8.0<1>:f     acc0.0<1;1,0>:f                  {Compacted}
        rnde (16|M0)             r10.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        mov (16|M0)              r34.3<4>:b    r18.0<4;1,0>:b                   {I@2}
        mov (16|M0)              r40.0<4>:b    r38.0<1;1,0>:f                   {F@3}
        mov (16|M0)              r6.0<4>:b     r8.0<1;1,0>:f                    {F@2}
        mov (16|M0)              r20.0<4>:b    r10.0<1;1,0>:f                   {F@1}
        rnde (16|M0)             r18.0<1>:f    r26.0<1;1,0>:f                   {Compacted,I@4}
        mov (16|M0)              r36.0<4>:b    r18.0<1;1,0>:f                   {F@1}
        mov (16|M0)              r36.1<4>:b    r40.0<4;1,0>:b                   {I@4}
        mov (16|M0)              r36.2<4>:b    r20.0<4;1,0>:b                   {I@3}
        mov (16|M0)              r36.3<4>:b    r6.0<4;1,0>:b                   
        send.ugm (16|M0)         null     r4      r30:8   a0.0        0x24003504           {ExBSO,A@1,$14} // wr:2+8, rd:0; store.ugm.d32x4.a32.bss[a0.0]
L3560:
        join (16|M0)                         L3576                                
L3576:
(W)     mov (8|M0)               r127.0<1>:f   r44.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L3600:
(W)     mov (16|M0)              null<1>:ud    0xEC0AB792:ud                             
(W)     mov (16|M0)              null<1>:ud    0xD5B456C9:ud                             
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
