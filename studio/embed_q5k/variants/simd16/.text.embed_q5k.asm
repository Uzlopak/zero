// SIMD16 logical subgroup (intel_reqd_sub_group_size(16)), compiled by ocloc from the shipped .cl; not hand-edited.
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
(W)     shl (1|M0)               r3.0<1>:d     r35.6<0;1,0>:d    2:w               {Compacted,A@1}
(W)     shr (1|M0)               r6.0<1>:ud    r35.6<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r3.0<0;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     shl (1|M0)               r2.0<1>:d     r35.1<0;1,0>:d    7:w               {Compacted,$0.dst}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r6.0<0;0>:ud      r4.5<0>:ud       {I@1}
        add3 (16|M0)             r60.0<1>:d    r2.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d       
(W)     send.ugm (1|M0)          r39      r10     null:0  0x0            0x02108580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        sync.nop                             null                             {Compacted,$3.dst}
(W)     cmp (16|M0)   (ge)f1.0   null<1>:d     r39.0<0;1,0>:ud   r5.4<0;1,0>:ud   {$2.dst}
(~f1.0) cmp (16|M0)   (ge)f1.0   null<1>:d     r60.0<1;1,0>:ud   r5.2<0;1,0>:ud   {I@2}
(~f1.0) cmp (16|M0)   (eq)f1.0   null<1>:d     r5.3<0;1,0>:d     0:w              
(f1.0)  goto (16|M0)                         L3064                  L3064                
L488:
(W)     shr (1|M0)               r2.0<1>:ud    r5.2<0;1,0>:ud    8:w              
        shr (16|M0)              r8.0<1>:ud    r60.0<1;1,0>:ud   8:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r39.0<0;1,0>:ud   r2.0<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r7.0<1>:ud    r39.0<0;1,0>:ud   r2.0<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r76.0<1>:ud   r60.0<1;1,0>:ud   5:w              
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        and (16|M0)              r92.0<1>:d    r76.0<1;1,0>:d    7:w               {Compacted,I@2}
        addc (8|M0)              r10.0<1>:ud   r6.0<0;1,0>:ud    r8.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        cmp (16|M0)   (lt)f0.1   null<1>:d     r92.0<1;1,0>:ud   0x4:uw              {I@2}
        add (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud  r7.0<0;1,0>:ud  
        addc (8|M8)              r11.0<1>:ud   r6.0<0;1,0>:ud    r9.0<1;1,0>:ud   {AccWrEn}
        and (16|M0)              r94.0<1>:d    r60.0<1;1,0>:d    31:w               {Compacted}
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
        addc (8|M0)              r64.0<1>:ud   r18.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,F@1}
        add3 (8|M0)              r74.0<1>:ud   acc0.0<1;0>:ud    r22.0<1;0>:ud     r4.7<0>:ud       {I@2}
        addc (8|M8)              r65.0<1>:ud   r19.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn}
        mov (8|M0)               r88.0<2>:d    r64.0<1;1,0>:d                   {I@3}
        add3 (8|M8)              r75.0<1>:ud   acc0.0<1;0>:ud    r23.0<1;0>:ud     r4.7<0>:ud      
        addc (8|M0)              r24.0<1>:ud   r64.0<1;1,0>:ud   0x4:ud              {AccWrEn,Compacted}
        mov (8|M8)               r90.0<2>:d    r65.0<1;1,0>:d                   {I@4}
        add (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud  r74.0<1;1,0>:ud 
        addc (8|M8)              r25.0<1>:ud   r65.0<1;1,0>:ud   0x4:ud              {AccWrEn}
        mov (8|M0)               r88.1<2>:d    r74.0<1;1,0>:d                  
        add (8|M8)               r27.0<1>:ud   acc0.0<1;1,0>:ud  r75.0<1;1,0>:ud  {I@6}
        addc (8|M0)              r96.0<1>:ud   r24.0<1;1,0>:ud   r92.0<1;1,0>:ud  {AccWrEn,Compacted,I@6}
        mov (8|M8)               r90.1<2>:d    r75.0<1;1,0>:d                  
        add (8|M0)               r98.0<1>:ud   acc0.0<1;1,0>:ud  r26.0<1;1,0>:ud  {I@6}
        addc (8|M8)              r97.0<1>:ud   r25.0<1;1,0>:ud   r93.0<1;1,0>:ud  {AccWrEn,I@6}
        mov (8|M0)               r100.0<2>:d   r96.0<1;1,0>:d                   {I@4}
        add (8|M8)               r99.0<1>:ud   acc0.0<1;1,0>:ud  r27.0<1;1,0>:ud 
        mov (8|M8)               r102.0<2>:d   r97.0<1;1,0>:d                   {I@3}
        mov (8|M0)               r100.1<2>:d   r98.0<1;1,0>:d                  
        mov (8|M8)               r102.1<2>:d   r99.0<1;1,0>:d                   {I@3}
(f0.1)  goto (16|M0)                         L1512                  L1512                
L1080:
        addc (8|M0)              r2.0<1>:ud    r96.0<1;1,0>:ud   0x4:ud              {AccWrEn,Compacted}
        send.ugm (16|M0)         r18      r100    null:0  0x0            0x08200980           {A@3,$4} // wr:4+0, rd:2; load.ugm.d8u32.a64
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r3.0<1>:ud    r97.0<1;1,0>:ud   0x4:ud              {AccWrEn}
        add (8|M0)               r20.1<2>:ud   r6.0<1;1,0>:ud    r98.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r8.0<1>:ud    r64.0<1;1,0>:ud   r92.0<1;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r20.0<2>:d    r2.0<1;1,0>:d                   
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r65.0<1;1,0>:ud   r93.0<1;1,0>:ud  {AccWrEn}
        add (8|M0)               r12.1<2>:ud   r10.0<1;1,0>:ud   r74.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r12.0<2>:d    r8.0<1;1,0>:d                   
        add (8|M8)               r14.1<2>:ud   r11.0<1;1,0>:ud   r75.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r14.0<2>:d    r9.0<1;1,0>:d                   
        add (8|M8)               r22.1<2>:ud   r7.0<1;1,0>:ud    r99.0<1;1,0>:ud  {Compacted}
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
        mov (16|M0)              r104.0<1>:b   r33.0<2;1,0>:b                   {I@2}
        mov (16|M0)              r71.0<1>:b    r32.0<2;1,0>:b                   {I@2}
        goto (16|M0)                         L1512                  L1712                
L1512:
        join (16|M0)                         L1712                                
L1528:
        addc (8|M0)              r2.0<1>:ud    r96.0<1;1,0>:ud   0x4:ud              {AccWrEn,Compacted}
        send.ugm (16|M0)         r12      r100    null:0  0x0            0x08200980           {$7} // wr:4+0, rd:2; load.ugm.d8u32.a64
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r3.0<1>:ud    r97.0<1;1,0>:ud   0x4:ud              {AccWrEn}
        add (8|M0)               r8.1<2>:ud    r6.0<1;1,0>:ud    r98.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r8.0<2>:d     r2.0<1;1,0>:d                   
        add (8|M8)               r10.1<2>:ud   r7.0<1;1,0>:ud    r99.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r10.0<2>:d    r3.0<1;1,0>:d                   
        send.ugm (16|M0)         r14      r8      null:0  0x0            0x08200980           {A@1,$8} // wr:4+0, rd:2; load.ugm.d8u32.a64
        and (16|M0)              r16.0<2>:b    r12.0<4;1,0>:b    63:w               {$7.dst}
        mov (16|M0)              r71.0<1>:b    r16.0<2;1,0>:b                   {I@1}
        and (16|M0)              r17.0<2>:b    r14.0<4;1,0>:b    63:w               {$8.dst}
        mov (16|M0)              r104.0<1>:b   r17.0<2;1,0>:b                   {I@1}
L1712:
        join (16|M0)                         L3064                                
L1728:
        shl (16|M0)              r2.0<1>:d     r76.0<1;1,0>:d    4:w               {Compacted}
(W)     mov (1|M0)               r4.3<1>:d     96:w                              
        send.ugm (16|M0)         r46      r88     null:0  0x0            0x08200B80           {$9} // wr:4+0, rd:2; load.ugm.d16u32.a64
        bfn.0xF8 (16|M0)         r6.0<1>:ud    r2.0<1;0>:ud      r4.3<0;0>:ud      r94.0<1>:ud      {I@1} // s0&s1|s2
        addc (8|M0)              r8.0<1>:ud    r64.0<1;1,0>:ud   r6.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        and (16|M0)              r58.0<1>:d    r60.0<1;1,0>:d    32:w               {Compacted}
        add (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud  r74.0<1;1,0>:ud 
        addc (8|M8)              r9.0<1>:ud    r65.0<1;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn}
        cmp (16|M0)   (eq)f1.1   r69.0<1>:d    r58.0<1;1,0>:d    0:w               {I@3}
        add (8|M8)               r11.0<1>:ud   acc0.0<1;1,0>:ud  r75.0<1;1,0>:ud 
        addc (8|M0)              r12.0<1>:ud   r8.0<1;1,0>:ud    0x30:ud              {AccWrEn,Compacted}
        mov (16|M0)              r81.0<4>:ub   r71.0<1;1,0>:ub                 
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r9.0<1;1,0>:ud    0x30:ud              {AccWrEn,I@6}
        add (8|M0)               r31.1<2>:ud   r14.0<1;1,0>:ud   r10.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r16.0<1>:ud   r64.0<1;1,0>:ud   r94.0<1;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r31.0<2>:d    r12.0<1;1,0>:d                  
        add (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud  r74.0<1;1,0>:ud 
        addc (8|M8)              r17.0<1>:ud   r65.0<1;1,0>:ud   r95.0<1;1,0>:ud  {AccWrEn}
        add (8|M8)               r33.1<2>:ud   r15.0<1;1,0>:ud   r11.0<1;1,0>:ud  {Compacted,I@5}
        add (8|M8)               r19.0<1>:ud   acc0.0<1;1,0>:ud  r75.0<1;1,0>:ud 
        addc (8|M0)              r20.0<1>:ud   r16.0<1;1,0>:ud   0x10:ud              {AccWrEn,Compacted,I@6}
        mov (8|M8)               r33.0<2>:d    r13.0<1;1,0>:d                  
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r21.0<1>:ud   r17.0<1;1,0>:ud   0x10:ud              {AccWrEn,I@6}
        add (8|M0)               r26.1<2>:ud   r22.0<1;1,0>:ud   r18.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r23.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r24.0<1>:ud   r64.0<1;1,0>:ud   0x2:ud              {AccWrEn,Compacted}
        mov (8|M0)               r26.0<2>:d    r20.0<1;1,0>:d                  
        add (8|M8)               r28.1<2>:ud   r23.0<1;1,0>:ud   r19.0<1;1,0>:ud  {Compacted,I@3}
        mov (8|M0)               r30.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M8)               r28.0<2>:d    r21.0<1;1,0>:d                  
        addc (8|M8)              r25.0<1>:ud   r65.0<1;1,0>:ud   0x2:ud              {AccWrEn}
        send.ugm (16|M0)         r40      r31     null:0  0x0            0x08200980           {$10} // wr:4+0, rd:2; load.ugm.d8u32.a64
        send.ugm (16|M0)         r36      r26     null:0  0x0            0x08200980           {A@2,$11} // wr:4+0, rd:2; load.ugm.d8u32.a64
        mov (8|M8)               r38.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r42.1<2>:ud   r30.0<1;1,0>:ud   r74.0<1;1,0>:ud  {Compacted}
        add (8|M8)               r44.1<2>:ud   r38.0<1;1,0>:ud   r75.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r42.0<2>:d    r24.0<1;1,0>:d                  
        mov (8|M8)               r44.0<2>:d    r25.0<1;1,0>:d                  
(W)     mul (1|M0)               acc0.0<1>:ud  r35.6<0;1,0>:ud   r5.4<0;1,0>:uw  
        send.ugm (16|M0)         r48      r42     null:0  0x0            0x08200B80           {A@2,$12} // wr:4+0, rd:2; load.ugm.d16u32.a64
(W)     mach (1|M0)              r51.0<1>:ud   r35.6<0;1,0>:ud   r5.2<0;1,0>:ud   {AccWrEn}
        mov (16|M0)              r83.0<4>:ub   r104.0<1;1,0>:ub                
(W)     mov (1|M0)               r50.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r4.3<1>:d     16:w                              
(W)     mul (1|M0)               acc0.0<1>:ud  r50.0<0;1,0>:ud   r5.6<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r53.0<1>:ud   r50.0<0;1,0>:ud   r5.3<0;1,0>:ud   {AccWrEn}
        mov (16|M0)              r80.0<1>:uw   r46.0<2;1,0>:uw                  {$9.dst}
(W)     mov (1|M0)               r52.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r5.3<0;1,0>:ud    r51.0<0;1,0>:uw 
(W)     mach (1|M0)              r54.0<1>:d    r5.3<0;1,0>:ud    r51.0<0;1,0>:d  
        addc (8|M0)              r56.0<1>:ud   r52.0<0;1,0>:ud   r60.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
(W)     add (1|M0)               r55.0<1>:d    r53.0<0;1,0>:d    r54.0<0;1,0>:d   {Compacted,I@2}
        mov (16|M0)              r8.0<1>:f     r81.0<4;1,0>:ub                  {Compacted}
        add (8|M0)               r66.0<1>:ud   acc0.0<1;1,0>:ud  r55.0<0;1,0>:ud  {I@1}
        addc (8|M8)              r57.0<1>:ud   r52.0<0;1,0>:ud   r61.0<1;1,0>:ud  {AccWrEn}
        mov (16|M0)              r10.0<1>:f    r83.0<4;1,0>:ub                  {Compacted}
        add (8|M8)               r67.0<1>:ud   acc0.0<1;1,0>:ud  r55.0<0;1,0>:ud 
        shl (16|M0)              r86.0<1>:d    r56.0<1;1,0>:d    2:w               {Compacted,I@2}
        shl (16|M0)              r66.0<1>:d    r66.0<1;1,0>:d    2:w               {Compacted,I@2}
        shr (16|M0)              r56.0<1>:ud   r56.0<1;1,0>:ud   30:w              
        mov (16|M0)              r6.0<1>:f     r80.0<1;1,0>:hf                 
        addc (8|M0)              r107.0<1>:ud  r86.0<1;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        or (16|M0)               r66.0<1>:d    r66.0<1;1,0>:d    r56.0<1;1,0>:d   {Compacted,I@2}
        mul (16|M0)              r6.0<1>:f     r6.0<1;1,0>:f     r8.0<1;1,0>:f    {Compacted,F@1}
        add3 (8|M0)              r110.0<1>:ud  acc0.0<1;0>:ud    r66.0<1;0>:ud     r5.1<0>:ud       {I@1}
        addc (8|M8)              r108.0<1>:ud  r87.0<1;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn}
(W)     shl (1|M0)               r5.5<1>:d     r5.2<0;1,0>:d     2:w              
(W)     shr (1|M0)               r5.6<1>:ud    r5.2<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r5.7<1>:d     0:w                              
        and (16|M0)              r68.0<2>:b    r40.0<4;1,0>:b    15:w               {$10.dst}
        mov (16|M0)              r62.0<1>:d    r36.0<4;1,0>:ub                  {$11.dst}
        shr (16|M0)              r72.0<1>:ud   r40.0<4;1,0>:ub   4:w              
        mov (16|M0)              r78.0<1>:d    r68.0<2;1,0>:ub                  {I@3}
        shr (16|M0)              r62.0<1>:ud   r62.0<1;1,0>:ud   r92.0<1;1,0>:d   {I@3}
        bfn.0xD8 (16|M0)         r78.0<1>:ud   r69.0<1;0>:ud     r78.0<1;0>:ud     r72.0<1>:ud      {I@2} // s0&s1|~s0&s2
        shl (16|M0)              r62.0<1>:d    r62.0<1;1,0>:d    4:w               {Compacted,I@2}
        mov (16|M0)              r85.0<1>:uw   r48.0<2;1,0>:uw                  {$12.dst}
        bfn.0xEA (16|M0)         r78.0<1>:ud   r78.0<1;0>:ud     r62.0<1;0>:ud     r4.3<0>:ud       {I@2} // s0|s1&s2
        mov (16|M0)              acc2.0<1>:f   r85.0<1;1,0>:hf                  {I@2}
        mov (16|M0)              r16.0<1>:f    r78.0<1;1,0>:ud                  {Compacted,I@1}
        mul (16|M0)              acc2.0<1>:f   r10.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mad (16|M0)              r105.0<1>:f   -acc2.0<1;0>:f    r6.0<1;0>:f       r16.0<1>:f       {F@2}
        add3 (8|M8)              r111.0<1>:ud  acc0.0<1;0>:ud    r67.0<1;0>:ud     r5.1<0>:ud      
L2848:
(W)     add (1|M0)               r5.7<1>:d     r5.7<0;1,0>:d     1:w              
        addc (8|M0)              r112.0<1>:ud  r107.0<1;1,0>:ud  r5.5<0;1,0>:ud   {AccWrEn,Compacted}
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r5.7<0;1,0>:ud    r5.3<0;1,0>:ud   {I@2}
        sync.nop                             null                             {Compacted,$13.src}
        mov (8|M0)               r6.0<2>:d     r107.0<1;1,0>:d                  {F@1}
        mov (8|M8)               r8.0<2>:d     r108.0<1;1,0>:d                 
        mov (8|M0)               r6.1<2>:d     r110.0<1;1,0>:d                 
        mov (8|M8)               r8.1<2>:d     r111.0<1;1,0>:d                 
        add3 (8|M0)              r110.0<1>:ud  acc0.0<1;0>:ud    r110.0<1;0>:ud    r5.6<0>:ud      
        addc (8|M8)              r113.0<1>:ud  r108.0<1;1,0>:ud  r5.5<0;1,0>:ud   {AccWrEn}
        send.ugm (16|M0)         null     r6      r105:2  0x0            0x08000584           {A@3,$13} // wr:4+2, rd:0; store.ugm.d32.a64
        add3 (8|M8)              r111.0<1>:ud  acc0.0<1;0>:ud    r111.0<1;0>:ud    r5.6<0>:ud      
(~f0.0) goto (16|M0)                         L3064                  L3064                
L3040:
        mov (16|M0)              r107.0<1>:f   r112.0<1;1,0>:f                  {Compacted,I@3}
(W)     jmpi                                 L2848                                
L3064:
        join (16|M0)                         L3080                                
L3080:
(W)     mov (8|M0)               r127.0<1>:f   r35.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L3104:
(W)     mov (16|M0)              null<1>:ud    0x9826EBD1:ud                             
(W)     mov (16|M0)              null<1>:ud    0xCCFDBF0F:ud                             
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
