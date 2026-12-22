// simd16: the shipped kernel compiled at logical subgroup 16 (one position per lane, group 16), as ocloc compiled it from a scratch .cl; not hand-edited.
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
(W)     mov (8|M0)               r2.0<1>:ud    r0.0<1;1,0>:ud                   {$0.dst}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     4:w               {Compacted,A@1}
        add3 (16|M0)             r6.0<1>:d     r3.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@1}
        sync.nop                             null                             {Compacted,$2.dst}
        cmp (16|M0)   (lt)f0.0   null<1>:d     r6.0<1;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f0.0) goto (16|M0)                         L1416                  L1416                
L368:
        add (16|M0)              r8.0<1>:d     r6.0<1;1,0>:d     r5.1<0;1,0>:d    {Compacted}
        shr (16|M0)              r10.0<1>:ud   r8.0<1;1,0>:ud    16:w               {I@1}
        xor (16|M0)              r10.0<1>:d    r10.0<1;1,0>:d    r8.0<1;1,0>:d    {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r10.0<1;1,0>:d    0x352D:uw              {I@1}
        mach (8|M0)              r10.0<1>:d    r10.0<1;1,0>:d    2146121005:d              
(W)     mul (8|M8)               acc0.0<1>:d   r11.0<1;1,0>:d    0x352D:uw             
        mach (8|M8)              r11.0<1>:d    r11.0<1;1,0>:d    2146121005:d              
(W)     mov (2|M0)               r19.0<1>:ud   r4.4<1;1,0>:ud                  
        shr (16|M0)              r12.0<1>:ud   r10.0<1;1,0>:ud   15:w               {I@2}
        xor (16|M0)              r12.0<1>:d    r12.0<1;1,0>:d    r10.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r12.0<1;1,0>:d    0xA68B:uw              {I@1}
        mach (8|M0)              r12.0<1>:d    r12.0<1;1,0>:d    -2073254261:d              
(W)     mul (8|M8)               acc0.0<1>:d   r13.0<1;1,0>:d    0xA68B:uw             
(W)     send.ugm (1|M0)          r18      r19     null:0  0x0            0x0210B580           {$3} // wr:1+0, rd:1; load.ugm.d32x4t.a64
        mach (8|M8)              r13.0<1>:d    r13.0<1;1,0>:d    -2073254261:d              
(W)     addc (1|M0)              r20.0<1>:ud   r4.4<0;1,0>:ud    0x10:ud              {AccWrEn}
        shr (16|M0)              r14.0<1>:ud   r12.0<1;1,0>:ud   16:w               {I@2}
(W)     mov (1|M0)               r21.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r22.0<2>:f    r20.0<0;1,0>:f                   {Compacted,I@3}
(W)     add (1|M0)               r22.1<2>:ud   r21.0<0;1,0>:ud   r4.5<0;1,0>:ud   {I@1}
        bfn.0x96 (16|M0)         r12.0<1>:ud   r14.0<1;0>:ud     r5.2<0;0>:ud      r12.0<1>:ud      // s0^s1^s2
(W)     send.ugm (1|M0)          r23      r22     null:0  0x0            0x0210A580           {A@1,$4} // wr:1+0, rd:1; load.ugm.d32x3t.a64
        shr (16|M0)              r16.0<1>:ud   r12.0<1;1,0>:ud   8:w               {I@1}
(W)     mov (1|M0)               r3.2<1>:hf    -qnan(0x1FF):hf                             
        shl (16|M0)              r34.0<1>:d    r6.0<1;1,0>:d     3:w               {Compacted}
        addc (8|M0)              r36.0<1>:ud   r34.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r42.0<1>:ud   r6.0<1;1,0>:ud    29:w              
        mov (8|M0)               r38.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r37.0<1>:ud   r35.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r45.1<2>:ud   r38.0<1;0>:ud     r42.0<1;0>:ud     r4.7<0>:ud       {I@2}
        mov (8|M8)               r44.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r45.0<2>:d    r36.0<1;1,0>:d                  
        add3 (8|M8)              r47.1<2>:ud   r44.0<1;0>:ud     r43.0<1;0>:ud     r4.7<0>:ud       {I@2}
        mov (8|M8)               r47.0<2>:d    r37.0<1;1,0>:d                  
        cmp (16|M0)   (lt)f0.0   null<1>:d     r16.0<1;1,0>:ud   r18.1<0;1,0>:ud  {$3.dst}
        cmp (16|M0)   (lt)f1.1   null<1>:d     r16.0<1;1,0>:ud   r18.0<0;1,0>:ud 
        cmp (16|M0)   (lt)f1.0   null<1>:d     r16.0<1;1,0>:ud   r18.2<0;1,0>:ud 
        cmp (16|M0)   (lt)f0.1   null<1>:d     r16.0<1;1,0>:ud   r18.3<0;1,0>:ud 
(f0.0)  sel (16|M0)              r25.0<2>:b    r3.2<0;1,0>:w     0:w               {F@1}
(f1.1)  sel (16|M0)              r24.0<2>:b    r3.2<0;1,0>:w     0:w              
(f1.0)  sel (16|M0)              r27.0<2>:b    r3.2<0;1,0>:w     0:w              
        mov (16|M0)              r39.0<1>:w    -r25.0<2;1,0>:b                  {I@3}
        cmp (16|M0)   (lt)f1.1   null<1>:d     r16.0<1;1,0>:ud   r23.0<0;1,0>:ud  {$4.dst}
(f0.1)  sel (16|M0)              r28.0<2>:b    r3.2<0;1,0>:w     0:w              
        mov (16|M0)              r40.0<1>:w    -r27.0<2;1,0>:b                  {I@4}
        cmp (16|M0)   (lt)f1.0   null<1>:d     r16.0<1;1,0>:ud   r23.1<0;1,0>:ud 
        add (16|M0)              r26.0<2>:b    -r24.0<2;1,0>:b   r39.0<1;1,0>:w   {I@5}
        mov (16|M0)              r41.0<1>:w    -r28.0<2;1,0>:b                  {I@4}
(f1.1)  sel (16|M0)              r29.0<2>:b    r3.2<0;1,0>:w     0:w              
        cmp (16|M0)   (lt)f0.1   null<1>:d     r16.0<1;1,0>:ud   r23.2<0;1,0>:ud 
        add (16|M0)              r26.0<2>:b    r26.0<2;1,0>:b    r40.0<1;1,0>:w   {I@4}
(f1.0)  sel (16|M0)              r30.0<2>:b    r3.2<0;1,0>:w     0:w              
        mov (16|M0)              r53.0<1>:w    -r29.0<2;1,0>:b                  {I@4}
        add (16|M0)              r26.0<2>:b    r26.0<2;1,0>:b    r41.0<1;1,0>:w   {I@3}
(f0.1)  sel (16|M0)              r31.0<2>:b    r3.2<0;1,0>:w     0:w              
        mov (16|M0)              r54.0<1>:w    -r30.0<2;1,0>:b                  {I@4}
        add (16|M0)              r26.0<2>:b    r26.0<2;1,0>:b    r53.0<1;1,0>:w   {I@3}
        mov (16|M0)              r55.0<1>:w    -r31.0<2;1,0>:b                  {I@3}
        add (16|M0)              r26.0<2>:b    r26.0<2;1,0>:b    r54.0<1;1,0>:w   {I@2}
        add (16|M0)              r32.0<2>:b    r26.0<2;1,0>:b    r55.0<1;1,0>:w   {I@1}
        cmp (16|M0)   (ne)f0.0   r33.0<2>:b    r32.0<2;1,0>:b    0:w               {I@1}
        sel (16|M0)   (lt)f0.0   r51.0<4>:ub   r32.0<2;1,0>:ub   0x4:uw             
        mov (16|M0)              r49.1<4>:b    -r33.0<2;1,0>:b                  {I@2}
        sel (16|M0)   (lt)f0.0   r51.1<4>:ub   r32.0<2;1,0>:ub   0x5:uw             
        sel (16|M0)   (lt)f0.0   r49.2<4>:ub   r32.0<2;1,0>:ub   0x2:uw             
        sel (16|M0)   (lt)f0.0   r51.2<4>:ub   r32.0<2;1,0>:ub   0x6:uw             
        sel (16|M0)   (lt)f0.0   r49.3<4>:ub   r32.0<2;1,0>:ub   0x3:uw             
        sel (16|M0)   (lt)f0.0   r51.3<4>:ub   r32.0<2;1,0>:ub   0x7:uw             
        mov (16|M0)              r49.0<4>:b    0:w                              
        send.ugm (16|M0)         null     r45     r49:4   0x0            0x08001584           {A@1,$5} // wr:4+4, rd:0; store.ugm.d32x2.a64
L1416:
        join (16|M0)                         L1432                                
L1432:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L1456:
(W)     mov (16|M0)              null<1>:ud    0xE9075013:ud                             
(W)     mov (16|M0)              null<1>:ud    0x56F2567:ud                             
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
