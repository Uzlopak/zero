// embed_q5k: y[s][i] = value i of Q5_K row ids[0], for every residual stream s.
// Source of truth (bootstrapped from ../embed_q5k.cl). SIMD16 logical, stateless 64-bit addressing.
// Arguments: r4.4 = ids, r4.6 = table, r5.0 = y (64-bit), r5.2 = hidden, r5.3 = streams, r5.4 = vocab.
// r40 = token id, r38 = channel i (group * 128 + local id).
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
(W)     mov (8|M0)               r35.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     mov (2|M0)               r3.0<1>:ud    r4.4<1;1,0>:ud                   {A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.0<1>:d     r35.1<0;1,0>:d    7:w               {Compacted,I@3}
// send: load ids[0]. Lanes with i >= hidden, or an id outside the table, exit.
(W)     send.ugm (1|M0)          r40      r3      null:0  0x0            0x02108580           {A@2,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        add3 (16|M0)             r38.0<1>:d    r2.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@1}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     cmp (16|M0)   (lt)f1.1   null<1>:d     r40.0<0;1,0>:ud   r5.4<0;1,0>:ud   {$2.dst}
(f1.1)  cmp (16|M0)   (lt)f1.1   null<1>:d     r38.0<1;1,0>:ud   r5.2<0;1,0>:ud   {I@2}
(~f1.1) goto (16|M0)                         L2872                  L2872                
L424:
(W)     shr (1|M0)               r2.0<1>:ud    r5.2<0;1,0>:ud    8:w              
        shr (16|M0)              r8.0<1>:ud    r38.0<1;1,0>:ud   8:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r40.0<0;1,0>:ud   r2.0<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r7.0<1>:ud    r40.0<0;1,0>:ud   r2.0<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r70.0<1>:ud   r38.0<1;1,0>:ud   5:w              
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        and (16|M0)              r72.0<1>:d    r70.0<1;1,0>:d    7:w               {Compacted,I@2}
        addc (8|M0)              r10.0<1>:ud   r6.0<0;1,0>:ud    r8.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        cmp (16|M0)   (lt)f1.0   null<1>:d     r72.0<1;1,0>:ud   0x4:uw              {I@2}
        add (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud  r7.0<0;1,0>:ud  
        addc (8|M8)              r11.0<1>:ud   r6.0<0;1,0>:ud    r9.0<1;1,0>:ud   {AccWrEn}
        and (16|M0)              r74.0<1>:d    r38.0<1;1,0>:d    31:w               {Compacted}
        add (8|M8)               r13.0<1>:ud   acc0.0<1;1,0>:ud  r7.0<0;1,0>:ud  
        mul (8|M0)               acc0.0<1>:ud  r10.0<1;1,0>:ud   0xB0:uw              {I@6}
        mach (8|M0)              r14.0<1>:ud   r10.0<1;1,0>:ud   0xB0:ud              {AccWrEn,Compacted}
        mul (16|M0)              r20.0<1>:d    r12.0<1;1,0>:d    0xB0:uw              {I@3}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mul (8|M8)               acc0.0<1>:ud  r11.0<1;1,0>:ud   0xB0:uw             
        mach (8|M8)              r15.0<1>:ud   r11.0<1;1,0>:ud   0xB0:ud              {AccWrEn}
        mov (8|M8)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (16|M0)              r22.0<1>:d    r14.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted,I@2}
        mov (16|M0)              r18.0<1>:f    r16.0<1;1,0>:f                   {Compacted,I@2}
        addc (8|M0)              r50.0<1>:ud   r18.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,F@1}
        add3 (8|M0)              r62.0<1>:ud   acc0.0<1;0>:ud    r22.0<1;0>:ud     r4.7<0>:ud       {I@2}
        addc (8|M8)              r51.0<1>:ud   r19.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn}
        mov (8|M0)               r66.0<2>:d    r50.0<1;1,0>:d                   {I@3}
        add3 (8|M8)              r63.0<1>:ud   acc0.0<1;0>:ud    r23.0<1;0>:ud     r4.7<0>:ud      
        addc (8|M0)              r24.0<1>:ud   r50.0<1;1,0>:ud   0x4:ud              {AccWrEn,Compacted}
        mov (8|M8)               r68.0<2>:d    r51.0<1;1,0>:d                   {I@4}
        add (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud  r62.0<1;1,0>:ud 
        addc (8|M8)              r25.0<1>:ud   r51.0<1;1,0>:ud   0x4:ud              {AccWrEn}
        mov (8|M0)               r66.1<2>:d    r62.0<1;1,0>:d                  
        add (8|M8)               r27.0<1>:ud   acc0.0<1;1,0>:ud  r63.0<1;1,0>:ud  {I@6}
        addc (8|M0)              r76.0<1>:ud   r24.0<1;1,0>:ud   r72.0<1;1,0>:ud  {AccWrEn,Compacted,I@6}
        mov (8|M8)               r68.1<2>:d    r63.0<1;1,0>:d                  
        add (8|M0)               r78.0<1>:ud   acc0.0<1;1,0>:ud  r26.0<1;1,0>:ud  {I@6}
        addc (8|M8)              r77.0<1>:ud   r25.0<1;1,0>:ud   r73.0<1;1,0>:ud  {AccWrEn,I@6}
        mov (8|M0)               r80.0<2>:d    r76.0<1;1,0>:d                   {I@4}
        add (8|M8)               r79.0<1>:ud   acc0.0<1;1,0>:ud  r27.0<1;1,0>:ud 
        mov (8|M8)               r82.0<2>:d    r77.0<1;1,0>:d                   {I@3}
        mov (8|M0)               r80.1<2>:d    r78.0<1;1,0>:d                  
        mov (8|M8)               r82.1<2>:d    r79.0<1;1,0>:d                   {I@3}
// Scale and minimum of the lane's sub-block j: plain bytes for j < 4, else bits split over three bytes.
(f1.0)  goto (16|M0)                         L1448                  L1448                
L1016:
        addc (8|M0)              r2.0<1>:ud    r76.0<1;1,0>:ud   0x4:ud              {AccWrEn,Compacted}
// send: byte loads of the packed scale bytes (both branches).
        send.ugm (16|M0)         r18      r80     null:0  0x0            0x08200980           {A@3,$4} // wr:4+0, rd:2; load.ugm.d8u32.a64
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r3.0<1>:ud    r77.0<1;1,0>:ud   0x4:ud              {AccWrEn}
        add (8|M0)               r20.1<2>:ud   r6.0<1;1,0>:ud    r78.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r8.0<1>:ud    r50.0<1;1,0>:ud   r72.0<1;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r20.0<2>:d    r2.0<1;1,0>:d                   
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r51.0<1;1,0>:ud   r73.0<1;1,0>:ud  {AccWrEn}
        add (8|M0)               r12.1<2>:ud   r10.0<1;1,0>:ud   r62.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r12.0<2>:d    r8.0<1;1,0>:d                   
        add (8|M8)               r14.1<2>:ud   r11.0<1;1,0>:ud   r63.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r14.0<2>:d    r9.0<1;1,0>:d                   
        add (8|M8)               r22.1<2>:ud   r7.0<1;1,0>:ud    r79.0<1;1,0>:ud  {Compacted}
        send.ugm (16|M0)         r16      r12     null:0  0x0            0x08200980           {A@2,$5} // wr:4+0, rd:2; load.ugm.d8u32.a64
        mov (8|M8)               r22.0<2>:d    r3.0<1;1,0>:d                   
        send.ugm (16|M0)         r24      r20     null:0  0x0            0x08200980           {A@1,$6} // wr:4+0, rd:2; load.ugm.d8u32.a64
        shr (16|M0)              r27.0<2>:ub   r18.0<4;1,0>:ub   2:w               {$4.dst}
        and (16|M0)              r27.0<2>:b    r27.0<2;1,0>:b    48:w               {I@1}
        mov (16|M0)              r31.0<1>:w    r27.0<2;1,0>:b                   {I@1}
        shr (16|M0)              r26.0<2>:ub   r16.0<4;1,0>:ub   2:w               {$5.dst}
        and (16|M0)              r26.0<2>:b    r26.0<2;1,0>:b    48:w               {I@1}
        shr (16|M0)              r28.0<2>:ub   r24.0<4;1,0>:ub   4:w               {$6.dst}
        and (16|M0)              r29.0<2>:b    r24.0<4;1,0>:b    15:w              
        mov (16|M0)              r30.0<1>:w    r26.0<2;1,0>:b                   {I@3}
        or (16|M0)               r33.0<2>:b    r28.0<2;1,0>:b    r31.0<1;1,0>:w   {I@3}
        or (16|M0)               r32.0<2>:b    r29.0<2;1,0>:b    r30.0<1;1,0>:w   {I@2}
        mov (16|M0)              r53.0<1>:b    r33.0<2;1,0>:b                   {I@2}
        mov (16|M0)              r41.0<1>:b    r32.0<2;1,0>:b                   {I@2}
        goto (16|M0)                         L1448                  L1648                
L1448:
        join (16|M0)                         L1648                                
L1464:
        addc (8|M0)              r2.0<1>:ud    r76.0<1;1,0>:ud   0x4:ud              {AccWrEn,Compacted}
        send.ugm (16|M0)         r12      r80     null:0  0x0            0x08200980           {$7} // wr:4+0, rd:2; load.ugm.d8u32.a64
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r3.0<1>:ud    r77.0<1;1,0>:ud   0x4:ud              {AccWrEn}
        add (8|M0)               r8.1<2>:ud    r6.0<1;1,0>:ud    r78.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r8.0<2>:d     r2.0<1;1,0>:d                   
        add (8|M8)               r10.1<2>:ud   r7.0<1;1,0>:ud    r79.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r10.0<2>:d    r3.0<1;1,0>:d                   
        send.ugm (16|M0)         r14      r8      null:0  0x0            0x08200980           {A@1,$8} // wr:4+0, rd:2; load.ugm.d8u32.a64
        and (16|M0)              r16.0<2>:b    r12.0<4;1,0>:b    63:w               {$7.dst}
        mov (16|M0)              r41.0<1>:b    r16.0<2;1,0>:b                   {I@1}
        and (16|M0)              r17.0<2>:b    r14.0<4;1,0>:b    63:w               {$8.dst}
        mov (16|M0)              r53.0<1>:b    r17.0<2;1,0>:b                   {I@1}
L1648:
        join (16|M0)                         L2872                                
L1664:
        shl (16|M0)              r2.0<1>:d     r70.0<1;1,0>:d    4:w               {Compacted}
(W)     mov (1|M0)               r4.3<1>:d     96:w                              
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r5.3<0;1,0>:d     0:w              
        bfn.0xF8 (16|M0)         r6.0<1>:ud    r2.0<1;0>:ud      r4.3<0;0>:ud      r74.0<1>:ud      {I@2} // s0&s1|s2
        addc (8|M0)              r8.0<1>:ud    r50.0<1;1,0>:ud   r6.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        add (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud  r62.0<1;1,0>:ud 
        addc (8|M8)              r9.0<1>:ud    r51.0<1;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn}
        add (8|M8)               r11.0<1>:ud   acc0.0<1;1,0>:ud  r63.0<1;1,0>:ud 
        addc (8|M0)              r84.0<1>:ud   r8.0<1;1,0>:ud    0x30:ud              {AccWrEn,Compacted,I@4}
        add (8|M0)               r86.0<1>:ud   acc0.0<1;1,0>:ud  r10.0<1;1,0>:ud  {I@4}
        addc (8|M8)              r85.0<1>:ud   r9.0<1;1,0>:ud    0x30:ud              {AccWrEn,I@4}
        add (8|M8)               r87.0<1>:ud   acc0.0<1;1,0>:ud  r11.0<1;1,0>:ud  {I@4}
        addc (8|M0)              r12.0<1>:ud   r50.0<1;1,0>:ud   r74.0<1;1,0>:ud  {AccWrEn,Compacted}
        add (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud  r62.0<1;1,0>:ud 
        addc (8|M8)              r13.0<1>:ud   r51.0<1;1,0>:ud   r75.0<1;1,0>:ud  {AccWrEn}
        add (8|M8)               r15.0<1>:ud   acc0.0<1;1,0>:ud  r63.0<1;1,0>:ud 
        addc (8|M0)              r88.0<1>:ud   r12.0<1;1,0>:ud   0x10:ud              {AccWrEn,Compacted,I@4}
        add (8|M0)               r90.0<1>:ud   acc0.0<1;1,0>:ud  r14.0<1;1,0>:ud  {I@4}
        addc (8|M8)              r89.0<1>:ud   r13.0<1;1,0>:ud   0x10:ud              {AccWrEn,I@4}
        add (8|M8)               r91.0<1>:ud   acc0.0<1;1,0>:ud  r15.0<1;1,0>:ud  {I@4}
        addc (8|M0)              r92.0<1>:ud   r50.0<1;1,0>:ud   0x2:ud              {AccWrEn,Compacted}
        add (8|M0)               r94.0<1>:ud   acc0.0<1;1,0>:ud  r62.0<1;1,0>:ud 
        addc (8|M8)              r93.0<1>:ud   r51.0<1;1,0>:ud   0x2:ud              {AccWrEn}
        add (8|M8)               r95.0<1>:ud   acc0.0<1;1,0>:ud  r63.0<1;1,0>:ud 
(f0.1)  goto (16|M0)                         L2872                  L2872                
L2016:
        mov (8|M0)               r6.0<2>:d     r88.0<1;1,0>:d                   {I@7}
        mov (8|M8)               r8.0<2>:d     r89.0<1;1,0>:d                   {I@7}
        mov (8|M0)               r10.0<2>:d    r84.0<1;1,0>:d                  
        mov (8|M8)               r12.0<2>:d    r85.0<1;1,0>:d                  
        mov (8|M0)               r6.1<2>:d     r90.0<1;1,0>:d                  
        mov (8|M8)               r8.1<2>:d     r91.0<1;1,0>:d                   {I@7}
        mov (8|M0)               r10.1<2>:d    r86.0<1;1,0>:d                  
        mov (8|M8)               r12.1<2>:d    r87.0<1;1,0>:d                  
// send: the lane's nibble byte, then its fifth-bit byte.
        send.ugm (16|M0)         r14      r6      null:0  0x0            0x08200980           {A@3,$9} // wr:4+0, rd:2; load.ugm.d8u32.a64
        send.ugm (16|M0)         r16      r10     null:0  0x0            0x08200980           {A@1,$10} // wr:4+0, rd:2; load.ugm.d8u32.a64
        mov (8|M0)               r18.0<2>:d    r92.0<1;1,0>:d                  
        mov (8|M8)               r20.0<2>:d    r93.0<1;1,0>:d                  
        mov (8|M0)               r18.1<2>:d    r94.0<1;1,0>:d                  
        mov (8|M8)               r20.1<2>:d    r95.0<1;1,0>:d                  
// send: FP16 d and dmin.
        send.ugm (16|M0)         r22      r66     null:0  0x0            0x08200B80           {$11} // wr:4+0, rd:2; load.ugm.d16u32.a64
        send.ugm (16|M0)         r24      r18     null:0  0x0            0x08200B80           {A@1,$12} // wr:4+0, rd:2; load.ugm.d16u32.a64
        and (16|M0)              r26.0<1>:d    r38.0<1;1,0>:d    32:w               {Compacted}
        cmp (16|M0)   (eq)f0.0   r33.0<1>:d    r26.0<1;1,0>:d    0:w               {Compacted,I@1}
        mov (16|M0)              r45.0<4>:ub   r41.0<1;1,0>:ub                 
        mov (16|M0)              r47.0<4>:ub   r53.0<1;1,0>:ub                 
(W)     mov (1|M0)               r52.0<1>:d    16:w                              
        mov (16|M0)              r56.0<1>:f    r45.0<4;1,0>:ub                  {Compacted,I@3}
        mov (16|M0)              r58.0<1>:f    r47.0<4;1,0>:ub                  {Compacted,I@2}
(W)     mov (1|M0)               r5.5<1>:d     r5.0<0;1,0>:d                   
(W)     mov (1|M0)               r5.6<1>:d     r5.1<0;1,0>:d                   
(W)     mov (1|M0)               r5.7<1>:d     0:w                              
        mov (16|M0)              r30.0<1>:d    r14.0<4;1,0>:ub                  {$9.dst}
        and (16|M0)              r32.0<2>:b    r16.0<4;1,0>:b    15:w               {$10.dst}
        shr (16|M0)              r30.0<1>:ud   r30.0<1;1,0>:ud   r72.0<1;1,0>:d   {I@2}
        shr (16|M0)              r36.0<1>:ud   r16.0<4;1,0>:ub   4:w              
        mov (16|M0)              r42.0<1>:d    r32.0<2;1,0>:ub                  {I@3}
        shl (16|M0)              r30.0<1>:d    r30.0<1;1,0>:d    4:w               {Compacted,I@3}
        mov (16|M0)              r44.0<1>:uw   r22.0<2;1,0>:uw                  {$11.dst}
        mov (16|M0)              r49.0<1>:uw   r24.0<2;1,0>:uw                  {$12.dst}
        bfn.0xD8 (16|M0)         r42.0<1>:ud   r33.0<1;0>:ud     r42.0<1;0>:ud     r36.0<1>:ud      {I@4} // s0&s1|~s0&s2
        mov (16|M0)              acc0.0<1>:f   r44.0<1;1,0>:hf                  {I@3}
        mov (16|M0)              acc2.0<1>:f   r49.0<1;1,0>:hf                  {I@2}
        bfn.0xEA (16|M0)         r42.0<1>:ud   r42.0<1;0>:ud     r30.0<1;0>:ud     r52.0<0>:ud      {I@1} // s0|s1&s2
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r56.0<1;1,0>:f   {Compacted,F@4}
        mul (16|M0)              acc2.0<1>:f   r58.0<1;1,0>:f    acc2.0<1;1,0>:f  {F@4}
        mov (16|M0)              r64.0<1>:f    r42.0<1;1,0>:ud                  {Compacted,I@1}
        mad (16|M0)              r96.0<1>:f    -acc2.0<1;0>:f    acc0.0<1;0>:f     r64.0<1>:f       {F@1}
L2632:
(W)     mul (1|M0)               acc0.0<1>:d   r5.7<0;1,0>:d     r5.4<0;1,0>:uw   {F@1}
(W)     mach (1|M0)              r2.0<1>:d     r5.7<0;1,0>:d     r5.2<0;1,0>:d   
(W)     add (1|M0)               r5.7<1>:d     r5.7<0;1,0>:d     1:w              
        add (16|M0)              r8.0<1>:d     r2.0<0;1,0>:d     r38.0<1;1,0>:d   {Compacted,I@2}
        shl (16|M0)              r10.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r12.0<1>:ud   r10.0<1;1,0>:ud   r5.5<0;1,0>:ud   {AccWrEn,Compacted,I@1}
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r5.7<0;1,0>:ud    r5.3<0;1,0>:ud  
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r11.0<1;1,0>:ud   r5.5<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        mov (8|M8)               r19.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M0)              r15.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r5.6<0>:ud       {I@2}
        add3 (8|M8)              r17.1<2>:ud   r19.0<1;0>:ud     r9.0<1;0>:ud      r5.6<0>:ud       {I@2}
        mov (8|M0)               r15.0<2>:d    r12.0<1;1,0>:d                  
        mov (8|M8)               r17.0<2>:d    r13.0<1;1,0>:d                  
// send: store y[stream * hidden + i]; loops over streams.
        send.ugm (16|M0)         null     r15     r96:2   0x0            0x08000584           {A@1,$13} // wr:4+2, rd:0; store.ugm.d32.a64
(f0.0)  goto.b (16|M0)                       L2872                  L2632                
L2872:
        join (16|M0)                         L2888                                
L2888:
(W)     mov (8|M0)               r127.0<1>:f   r35.0<1;1,0>:f                   {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L2912:
(W)     mov (16|M0)              null<1>:ud    0xC7EA0A68:ud                             
(W)     mov (16|M0)              null<1>:ud    0x860C783C:ud                             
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
