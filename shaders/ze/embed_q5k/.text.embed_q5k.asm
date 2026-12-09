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
(W)     send.ugm (1|M0)          r39      r3      null:0  0x0            0x02108580           {A@2,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        add3 (16|M0)             r52.0<1>:d    r2.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@1}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     cmp (16|M0)   (ge)f1.0   null<1>:d     r39.0<0;1,0>:ud   r5.4<0;1,0>:ud   {$2.dst}
(~f1.0) cmp (16|M0)   (ge)f1.0   null<1>:d     r52.0<1;1,0>:ud   r5.2<0;1,0>:ud   {I@2}
(~f1.0) cmp (16|M0)   (eq)f1.0   null<1>:d     r5.3<0;1,0>:d     0:w              
(f1.0)  goto (16|M0)                         L2816                  L2816                
L440:
(W)     shr (1|M0)               r2.0<1>:ud    r5.2<0;1,0>:ud    8:w              
        shr (16|M0)              r8.0<1>:ud    r52.0<1;1,0>:ud   8:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r39.0<0;1,0>:ud   r2.0<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r7.0<1>:ud    r39.0<0;1,0>:ud   r2.0<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r92.0<1>:ud   r52.0<1;1,0>:ud   5:w              
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        and (16|M0)              r94.0<1>:d    r92.0<1;1,0>:d    7:w               {Compacted,I@2}
        addc (8|M0)              r10.0<1>:ud   r6.0<0;1,0>:ud    r8.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        cmp (16|M0)   (lt)f0.1   null<1>:d     r94.0<1;1,0>:ud   0x4:uw              {I@2}
        add (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud  r7.0<0;1,0>:ud  
        addc (8|M8)              r11.0<1>:ud   r6.0<0;1,0>:ud    r9.0<1;1,0>:ud   {AccWrEn}
        and (16|M0)              r96.0<1>:d    r52.0<1;1,0>:d    31:w               {Compacted}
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
        addc (8|M0)              r62.0<1>:ud   r18.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,F@1}
        add3 (8|M0)              r64.0<1>:ud   acc0.0<1;0>:ud    r22.0<1;0>:ud     r4.7<0>:ud       {I@2}
        addc (8|M8)              r63.0<1>:ud   r19.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn}
        mov (8|M0)               r88.0<2>:d    r62.0<1;1,0>:d                   {I@3}
        add3 (8|M8)              r65.0<1>:ud   acc0.0<1;0>:ud    r23.0<1;0>:ud     r4.7<0>:ud      
        addc (8|M0)              r24.0<1>:ud   r62.0<1;1,0>:ud   0x4:ud              {AccWrEn,Compacted}
        mov (8|M8)               r90.0<2>:d    r63.0<1;1,0>:d                   {I@4}
        add (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud  r64.0<1;1,0>:ud 
        addc (8|M8)              r25.0<1>:ud   r63.0<1;1,0>:ud   0x4:ud              {AccWrEn}
        mov (8|M0)               r88.1<2>:d    r64.0<1;1,0>:d                  
        add (8|M8)               r27.0<1>:ud   acc0.0<1;1,0>:ud  r65.0<1;1,0>:ud  {I@6}
        addc (8|M0)              r98.0<1>:ud   r24.0<1;1,0>:ud   r94.0<1;1,0>:ud  {AccWrEn,Compacted,I@6}
        mov (8|M8)               r90.1<2>:d    r65.0<1;1,0>:d                  
        add (8|M0)               r100.0<1>:ud  acc0.0<1;1,0>:ud  r26.0<1;1,0>:ud  {I@6}
        addc (8|M8)              r99.0<1>:ud   r25.0<1;1,0>:ud   r95.0<1;1,0>:ud  {AccWrEn,I@6}
        mov (8|M0)               r102.0<2>:d   r98.0<1;1,0>:d                   {I@4}
        add (8|M8)               r101.0<1>:ud  acc0.0<1;1,0>:ud  r27.0<1;1,0>:ud 
        mov (8|M8)               r104.0<2>:d   r99.0<1;1,0>:d                   {I@3}
        mov (8|M0)               r102.1<2>:d   r100.0<1;1,0>:d                 
        mov (8|M8)               r104.1<2>:d   r101.0<1;1,0>:d                  {I@3}
(f0.1)  goto (16|M0)                         L1464                  L1464                
L1032:
        addc (8|M0)              r2.0<1>:ud    r98.0<1;1,0>:ud   0x4:ud              {AccWrEn,Compacted}
        send.ugm (16|M0)         r18      r102    null:0  0x0            0x08200980           {A@3,$4} // wr:4+0, rd:2; load.ugm.d8u32.a64
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r3.0<1>:ud    r99.0<1;1,0>:ud   0x4:ud              {AccWrEn}
        add (8|M0)               r20.1<2>:ud   r6.0<1;1,0>:ud    r100.0<1;1,0>:ud {Compacted,I@2}
        mov (8|M8)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r8.0<1>:ud    r62.0<1;1,0>:ud   r94.0<1;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r20.0<2>:d    r2.0<1;1,0>:d                   
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r63.0<1;1,0>:ud   r95.0<1;1,0>:ud  {AccWrEn}
        add (8|M0)               r12.1<2>:ud   r10.0<1;1,0>:ud   r64.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r12.0<2>:d    r8.0<1;1,0>:d                   
        add (8|M8)               r14.1<2>:ud   r11.0<1;1,0>:ud   r65.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r14.0<2>:d    r9.0<1;1,0>:d                   
        add (8|M8)               r22.1<2>:ud   r7.0<1;1,0>:ud    r101.0<1;1,0>:ud {Compacted}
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
        mov (16|M0)              r77.0<1>:b    r33.0<2;1,0>:b                   {I@2}
        mov (16|M0)              r59.0<1>:b    r32.0<2;1,0>:b                   {I@2}
        goto (16|M0)                         L1464                  L1664                
L1464:
        join (16|M0)                         L1664                                
L1480:
        addc (8|M0)              r2.0<1>:ud    r98.0<1;1,0>:ud   0x4:ud              {AccWrEn,Compacted}
        send.ugm (16|M0)         r12      r102    null:0  0x0            0x08200980           {$7} // wr:4+0, rd:2; load.ugm.d8u32.a64
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r3.0<1>:ud    r99.0<1;1,0>:ud   0x4:ud              {AccWrEn}
        add (8|M0)               r8.1<2>:ud    r6.0<1;1,0>:ud    r100.0<1;1,0>:ud {Compacted,I@2}
        mov (8|M8)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r8.0<2>:d     r2.0<1;1,0>:d                   
        add (8|M8)               r10.1<2>:ud   r7.0<1;1,0>:ud    r101.0<1;1,0>:ud {Compacted,I@2}
        mov (8|M8)               r10.0<2>:d    r3.0<1;1,0>:d                   
        send.ugm (16|M0)         r14      r8      null:0  0x0            0x08200980           {A@1,$8} // wr:4+0, rd:2; load.ugm.d8u32.a64
        and (16|M0)              r16.0<2>:b    r12.0<4;1,0>:b    63:w               {$7.dst}
        mov (16|M0)              r59.0<1>:b    r16.0<2;1,0>:b                   {I@1}
        and (16|M0)              r17.0<2>:b    r14.0<4;1,0>:b    63:w               {$8.dst}
        mov (16|M0)              r77.0<1>:b    r17.0<2;1,0>:b                   {I@1}
L1664:
        join (16|M0)                         L2816                                
L1680:
        shl (16|M0)              r2.0<1>:d     r92.0<1;1,0>:d    4:w               {Compacted}
(W)     mov (1|M0)               r4.3<1>:d     96:w                              
        send.ugm (16|M0)         r46      r88     null:0  0x0            0x08200B80           {$9} // wr:4+0, rd:2; load.ugm.d16u32.a64
        bfn.0xF8 (16|M0)         r6.0<1>:ud    r2.0<1;0>:ud      r4.3<0;0>:ud      r96.0<1>:ud      {I@1} // s0&s1|s2
        addc (8|M0)              r8.0<1>:ud    r62.0<1;1,0>:ud   r6.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        and (16|M0)              r50.0<1>:d    r52.0<1;1,0>:d    32:w               {Compacted}
        add (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud  r64.0<1;1,0>:ud 
        addc (8|M8)              r9.0<1>:ud    r63.0<1;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn}
        cmp (16|M0)   (eq)f1.1   r57.0<1>:d    r50.0<1;1,0>:d    0:w               {I@3}
        add (8|M8)               r11.0<1>:ud   acc0.0<1;1,0>:ud  r65.0<1;1,0>:ud 
        addc (8|M0)              r12.0<1>:ud   r8.0<1;1,0>:ud    0x30:ud              {AccWrEn,Compacted}
        mov (16|M0)              r69.0<4>:ub   r59.0<1;1,0>:ub                 
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r9.0<1;1,0>:ud    0x30:ud              {AccWrEn,I@6}
        add (8|M0)               r31.1<2>:ud   r14.0<1;1,0>:ud   r10.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r16.0<1>:ud   r62.0<1;1,0>:ud   r96.0<1;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r31.0<2>:d    r12.0<1;1,0>:d                  
        add (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud  r64.0<1;1,0>:ud 
        addc (8|M8)              r17.0<1>:ud   r63.0<1;1,0>:ud   r97.0<1;1,0>:ud  {AccWrEn}
        add (8|M8)               r33.1<2>:ud   r15.0<1;1,0>:ud   r11.0<1;1,0>:ud  {Compacted,I@5}
        add (8|M8)               r19.0<1>:ud   acc0.0<1;1,0>:ud  r65.0<1;1,0>:ud 
        addc (8|M0)              r20.0<1>:ud   r16.0<1;1,0>:ud   0x10:ud              {AccWrEn,Compacted,I@6}
        mov (8|M8)               r33.0<2>:d    r13.0<1;1,0>:d                  
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r21.0<1>:ud   r17.0<1;1,0>:ud   0x10:ud              {AccWrEn,I@6}
        add (8|M0)               r26.1<2>:ud   r22.0<1;1,0>:ud   r18.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r23.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r24.0<1>:ud   r62.0<1;1,0>:ud   0x2:ud              {AccWrEn,Compacted}
        mov (8|M0)               r26.0<2>:d    r20.0<1;1,0>:d                  
        add (8|M8)               r28.1<2>:ud   r23.0<1;1,0>:ud   r19.0<1;1,0>:ud  {Compacted,I@3}
        mov (8|M0)               r30.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M8)               r28.0<2>:d    r21.0<1;1,0>:d                  
        addc (8|M8)              r25.0<1>:ud   r63.0<1;1,0>:ud   0x2:ud              {AccWrEn}
        send.ugm (16|M0)         r40      r31     null:0  0x0            0x08200980           {$10} // wr:4+0, rd:2; load.ugm.d8u32.a64
        send.ugm (16|M0)         r36      r26     null:0  0x0            0x08200980           {A@2,$11} // wr:4+0, rd:2; load.ugm.d8u32.a64
        mov (8|M8)               r38.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r42.1<2>:ud   r30.0<1;1,0>:ud   r64.0<1;1,0>:ud  {Compacted}
        add (8|M8)               r44.1<2>:ud   r38.0<1;1,0>:ud   r65.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r42.0<2>:d    r24.0<1;1,0>:d                  
        mov (8|M8)               r44.0<2>:d    r25.0<1;1,0>:d                  
        mov (16|M0)              r71.0<4>:ub   r77.0<1;1,0>:ub                 
        send.ugm (16|M0)         r48      r42     null:0  0x0            0x08200B80           {A@2,$12} // wr:4+0, rd:2; load.ugm.d16u32.a64
(W)     mov (1|M0)               r76.0<1>:d    16:w                              
        mov (16|M0)              r68.0<1>:uw   r46.0<2;1,0>:uw                  {$9.dst}
        shl (16|M0)              r74.0<1>:d    r52.0<1;1,0>:d    2:w               {Compacted}
        mov (16|M0)              r80.0<1>:f    r69.0<4;1,0>:ub                  {Compacted}
        mov (16|M0)              r82.0<1>:f    r71.0<4;1,0>:ub                  {Compacted,I@4}
        mov (16|M0)              r78.0<1>:f    r68.0<1;1,0>:hf                  {I@2}
        shr (16|M0)              r86.0<1>:ud   r52.0<1;1,0>:ud   30:w              
        addc (8|M0)              r108.0<1>:ud  r74.0<1;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mul (16|M0)              acc2.0<1>:f   r78.0<1;1,0>:f    r80.0<1;1,0>:f   {Compacted,F@1}
        add3 (8|M0)              r110.0<1>:ud  acc0.0<1;0>:ud    r86.0<1;0>:ud     r5.1<0>:ud       {I@2}
        addc (8|M8)              r109.0<1>:ud  r75.0<1;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn}
(W)     shl (1|M0)               r5.5<1>:d     r5.2<0;1,0>:d     2:w              
(W)     shr (1|M0)               r5.6<1>:ud    r5.2<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r5.7<1>:d     0:w                              
        add3 (8|M8)              r111.0<1>:ud  acc0.0<1;0>:ud    r87.0<1;0>:ud     r5.1<0>:ud      
        and (16|M0)              r56.0<2>:b    r40.0<4;1,0>:b    15:w               {$10.dst}
        mov (16|M0)              r54.0<1>:d    r36.0<4;1,0>:ub                  {$11.dst}
        shr (16|M0)              r60.0<1>:ud   r40.0<4;1,0>:ub   4:w              
        mov (16|M0)              r66.0<1>:d    r56.0<2;1,0>:ub                  {I@3}
        shr (16|M0)              r54.0<1>:ud   r54.0<1;1,0>:ud   r94.0<1;1,0>:d   {I@3}
        bfn.0xD8 (16|M0)         r66.0<1>:ud   r57.0<1;0>:ud     r66.0<1;0>:ud     r60.0<1>:ud      {I@2} // s0&s1|~s0&s2
        shl (16|M0)              r54.0<1>:d    r54.0<1;1,0>:d    4:w               {Compacted,I@2}
        mov (16|M0)              r73.0<1>:uw   r48.0<2;1,0>:uw                  {$12.dst}
        bfn.0xEA (16|M0)         r66.0<1>:ud   r66.0<1;0>:ud     r54.0<1;0>:ud     r76.0<0>:ud      {I@2} // s0|s1&s2
        mov (16|M0)              acc0.0<1>:f   r73.0<1;1,0>:hf                  {I@2}
        mov (16|M0)              r8.0<1>:f     r66.0<1;1,0>:ud                  {Compacted,I@1}
        mul (16|M0)              acc0.0<1>:f   r82.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (16|M0)              r106.0<1>:f   -acc0.0<1;0>:f    acc2.0<1;0>:f     r8.0<1>:f        {F@2}
L2608:
(W)     add (1|M0)               r5.7<1>:d     r5.7<0;1,0>:d     1:w              
        addc (8|M0)              r112.0<1>:ud  r108.0<1;1,0>:ud  r5.5<0;1,0>:ud   {AccWrEn,Compacted,A@1}
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r5.7<0;1,0>:ud    r5.3<0;1,0>:ud   {I@2}
        mov (8|M0)               r6.0<2>:d     r108.0<1;1,0>:d                  {$13.src}
        mov (8|M8)               r8.0<2>:d     r109.0<1;1,0>:d                 
        mov (8|M0)               r6.1<2>:d     r110.0<1;1,0>:d                 
        mov (8|M8)               r8.1<2>:d     r111.0<1;1,0>:d                 
        add3 (8|M0)              r110.0<1>:ud  acc0.0<1;0>:ud    r110.0<1;0>:ud    r5.6<0>:ud      
        addc (8|M8)              r113.0<1>:ud  r109.0<1;1,0>:ud  r5.5<0;1,0>:ud   {AccWrEn}
        send.ugm (16|M0)         null     r6      r106:2  0x0            0x08000584           {A@3,$13} // wr:4+2, rd:0; store.ugm.d32.a64
        add3 (8|M8)              r111.0<1>:ud  acc0.0<1;0>:ud    r111.0<1;0>:ud    r5.6<0>:ud      
(~f0.0) goto (16|M0)                         L2816                  L2816                
L2792:
        mov (16|M0)              r108.0<1>:f   r112.0<1;1,0>:f                  {Compacted,I@3}
(W)     jmpi                                 L2608                                
L2816:
        join (16|M0)                         L2832                                
L2832:
(W)     mov (8|M0)               r127.0<1>:f   r35.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L2856:
(W)     mov (16|M0)              null<1>:ud    0x47D537E4:ud                             
(W)     mov (16|M0)              null<1>:ud    0x6367CEFC:ud                             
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
