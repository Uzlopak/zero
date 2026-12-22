// screen_pair variant simd16: a copy of screen_pair.cl with intel_reqd_sub_group_size(16); subgroup = tile, lane = row % 16, the same per-row FP32 order. Compiler output, not hand-edited.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r50.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r3.2<0;1,0>:d     0:w               {A@1}
(~f0.1) goto (16|M0)                         L176                  L176                
L144:
(W)     mov (2|M0)               r69.4<1>:d    -1:w                              
        goto (16|M0)                         L176                  L328                
L176:
        join (16|M0)                         L328                                
L192:
(W)     mov (2|M0)               r4.0<1>:ud    r2.4<1;1,0>:ud                  
(W)     mov (2|M0)               r5.0<1>:ud    r2.6<1;1,0>:ud                  
(W)     send.ugm (1|M0)          r51      r4      null:0  0x0            0x02108580           {A@2,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     send.ugm (1|M0)          r66      r5      null:0  0x0            0x02108580           {A@1,$2} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        sync.nop                             null                             {Compacted,$2.dst}
(W)     or (1|M0)                r6.0<1>:d     r51.0<0;1,0>:d    r66.0<0;1,0>:d   {Compacted,$1.dst}
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r6.0<0;1,0>:d     0:w               {Compacted,I@1}
(f0.0)  goto (16|M0)                         L328                  L3960                
L296:
(W)     cmp (1|M0)    (ne)f0.0   r69.4<1>:d    r66.0<0;1,0>:d    0:w              
(W)     cmp (1|M0)    (ne)f1.1   r69.5<1>:d    r51.0<0;1,0>:d    0:w              
L328:
        join (16|M0)                         L3960                                
L344:
(W)     shl (1|M0)               r3.3<1>:d     r50.1<0;1,0>:d    3:w              
(W)     mov (8|M0)               r4.0<1>:w     0x76543210:v                              
(W)     add (1|M0)               r51.1<1>:d    r50.8<0;1,0>:ub   r3.3<0;1,0>:d    {I@2}
(W)     add (8|M0)               r4.8<1>:w     r4.0<1;1,0>:w     8:w               {I@2}
(W)     shl (1|M0)               r5.0<1>:d     r51.1<0;1,0>:d    4:w               {Compacted,I@2}
        mov (16|M0)              r67.0<1>:d    r4.0<1;1,0>:uw                   {I@2}
        add (16|M0)              r82.0<1>:d    r5.0<0;1,0>:d     r67.0<1;1,0>:d   {Compacted,I@1}
        cmp (16|M0)   (lt)f1.1   null<1>:d     r82.0<1;1,0>:ud   r3.1<0;1,0>:ud   {I@1}
(~f1.1) goto (16|M0)                         L3960                  L3960                
L472:
(W)     shr (1|M0)               r51.2<1>:ud   r3.0<0;1,0>:ud    5:w              
(W)     mul (1|M0)               acc0.0<1>:d   r51.1<0;1,0>:d    r51.4<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r4.0<1>:d     r51.1<0;1,0>:d    r51.2<0;1,0>:d  
(W)     shl (1|M0)               r51.3<1>:d    r51.2<0;1,0>:d    2:w              
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     4:w               {Compacted,I@2}
(W)     cmp (16|M0)   (eq)f1.0   null<1>:d     r51.2<0;1,0>:d    0:w              
        add (16|M0)              r6.0<1>:d     r5.0<0;1,0>:d     r67.0<1;1,0>:d   {Compacted,I@2}
        shl (16|M0)              r8.0<1>:d     r6.0<1;1,0>:d     3:w               {Compacted,I@1}
        shr (16|M0)              r10.0<1>:ud   r6.0<1;1,0>:ud    29:w              
        addc (8|M0)              r84.0<1>:ud   r8.0<1;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        shl (16|M0)              r12.0<1>:d    r6.0<1;1,0>:d     1:w               {Compacted}
        add3 (8|M0)              r88.0<1>:ud   acc0.0<1;0>:ud    r10.0<1;0>:ud     r1.3<0>:ud       {I@3}
        addc (8|M8)              r85.0<1>:ud   r9.0<1;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r14.0<1>:ud   r6.0<1;1,0>:ud    31:w              
        add3 (8|M8)              r89.0<1>:ud   acc0.0<1;0>:ud    r11.0<1;0>:ud     r1.3<0>:ud      
        addc (8|M0)              r90.0<1>:ud   r12.0<1;1,0>:ud   r1.4<0;1,0>:ud   {AccWrEn,Compacted,I@5}
(W)     shr (1|M0)               r51.4<1>:ud   r51.2<0;1,0>:ud   30:w              
        add3 (8|M0)              r92.0<1>:ud   acc0.0<1;0>:ud    r14.0<1;0>:ud     r1.5<0>:ud       {I@4}
        addc (8|M8)              r91.0<1>:ud   r13.0<1;1,0>:ud   r1.4<0;1,0>:ud   {AccWrEn}
        add3 (8|M8)              r93.0<1>:ud   acc0.0<1;0>:ud    r15.0<1;0>:ud     r1.5<0>:ud      
(W)     addc (1|M0)              r69.0<1>:ud   r51.3<0;1,0>:ud   r1.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r16.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r51.5<1>:ud   r16.0<0;0>:ud     r51.4<0;0>:ud     r1.1<0>:ud       {I@1}
(~f1.0) goto (16|M0)                         L840                  L840                
L800:
        mov (16|M0)              r94.0<1>:ud   0x0:ud                             
        mov (16|M0)              r96.0<1>:f    0.0:f                               {Compacted}
        goto (16|M0)                         L840                  L3568                
L840:
        join (16|M0)                         L3568                                
L856:
(W)     mov (1|M0)               r51.6<1>:d    r2.0<0;1,0>:d                   
(W)     mov (1|M0)               r51.7<1>:d    r2.1<0;1,0>:d                   
(W)     addc (1|M0)              r98.0<1>:ud   r51.3<0;1,0>:ud   r51.6<0;1,0>:ud  {AccWrEn,I@2}
        mov (16|M0)              r96.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        mov (16|M0)              r94.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r66.2<1>:d    0:w                              
(W)     mov (1|M0)               r66.3<1>:d    r69.0<0;1,0>:d                  
(W)     add3 (1|M0)              r66.1<1>:ud   r4.0<0;0>:ud      r51.4<0;0>:ud     r51.7<0>:ud      {I@3}
L976:
        mov (8|M0)               r4.0<2>:d     r84.0<1;1,0>:d                  
        mov (8|M8)               r6.0<2>:d     r85.0<1;1,0>:d                  
(W)     shl (1|M0)               r8.0<1>:d     r66.2<0;1,0>:d    5:w               {Compacted,I@5}
        mov (8|M0)               r4.1<2>:d     r88.0<1;1,0>:d                  
        mov (8|M8)               r6.1<2>:d     r89.0<1;1,0>:d                  
(W)     addc (1|M0)              r13.0<1>:ud   r98.0<0;1,0>:ud   r8.0<0;1,0>:ud   {AccWrEn,I@3}
        send.ugm (16|M0)         r9       r4      null:0  0x0            0x08401580           {A@2,$3} // wr:4+0, rd:4; load.ugm.d32x2.a64
(W)     shr (1|M0)               r16.0<1>:ud   r66.2<0;1,0>:ud   27:w              
(W)     mov (1|M0)               r18.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r20.0<2>:d    r66.3<0;1,0>:d                  
(W)     mov (1|M0)               r20.1<2>:d    r51.5<0;1,0>:d                  
(W)     mov (1|M0)               r22.0<2>:f    r13.0<0;1,0>:f                   {Compacted,I@5}
(W)     add3 (1|M0)              r22.1<2>:ud   r18.0<0;0>:ud     r66.1<0;0>:ud     r16.0<0>:ud      {I@3}
(W)     send.ugm (1|M0)          r23      r20     null:0  0x0            0x0210C580           {A@2,$4} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     send.ugm (1|M0)          r24      r22     null:0  0x0            0x0210C580           {A@1,$5} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        mov (8|M0)               r25.0<2>:d    r90.0<1;1,0>:d                  
        mov (8|M8)               r27.0<2>:d    r91.0<1;1,0>:d                  
(W)     shl (1|M0)               r29.0<1>:d    r66.2<0;1,0>:d    2:w               {Compacted}
        mov (8|M0)               r25.1<2>:d    r92.0<1;1,0>:d                  
        mov (8|M8)               r27.1<2>:d    r93.0<1;1,0>:d                  
(W)     addc (1|M0)              r32.0<1>:ud   r29.0<0;1,0>:ud   r51.6<0;1,0>:ud  {AccWrEn,I@3}
        send.ugm (16|M0)         r30      r25     null:0  0x0            0x08200B80           {A@2,$6} // wr:4+0, rd:2; load.ugm.d16u32.a64
(W)     shr (1|M0)               r33.0<1>:ud   r66.2<0;1,0>:ud   30:w              
(W)     mov (1|M0)               r34.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (2|M0)               r35.0<1>:f    r1.0<1;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r36.0<2>:f    r32.0<0;1,0>:f                   {Compacted,I@3}
(W)     add3 (1|M0)              r36.1<2>:ud   r34.0<0;0>:ud     r33.0<0;0>:ud     r51.7<0>:ud      {I@1}
(W)     send.ugm (1|M0)          r37      r35     null:0  0x0            0x02108580           {A@2,$7} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     send.ugm (1|M0)          r38      r36     null:0  0x0            0x02108580           {A@1,$8} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        addc (8|M0)              r99.0<1>:ud   r84.0<1;1,0>:ud   0x80:ud              {AccWrEn,Compacted}
(W)     add (1|M0)               r66.2<1>:d    r66.2<0;1,0>:d    1:w              
        add (8|M0)               r88.0<1>:ud   acc0.0<1;1,0>:ud  r88.0<1;1,0>:ud 
        addc (8|M8)              r100.0<1>:ud  r85.0<1;1,0>:ud   0x80:ud              {AccWrEn}
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r66.2<0;1,0>:ud   r51.2<0;1,0>:ud  {I@3}
        add (8|M8)               r89.0<1>:ud   acc0.0<1;1,0>:ud  r89.0<1;1,0>:ud 
        addc (8|M0)              r101.0<1>:ud  r90.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted}
        add (8|M0)               r92.0<1>:ud   acc0.0<1;1,0>:ud  r92.0<1;1,0>:ud 
        addc (8|M8)              r102.0<1>:ud  r91.0<1;1,0>:ud   0x20:ud              {AccWrEn}
        add (8|M8)               r93.0<1>:ud   acc0.0<1;1,0>:ud  r93.0<1;1,0>:ud 
(W)     addc (1|M0)              r103.0<1>:ud  r1.0<0;1,0>:ud    0x4:ud              {AccWrEn}
        shl (16|M0)              r39.0<1>:d    r9.0<1;1,0>:d     1:w               {Compacted,$3.dst}
        shr (16|M0)              r41.0<1>:ud   r9.0<1;1,0>:ud    1:w              
        and (16|M0)              r39.0<1>:d    r39.0<1;1,0>:d    101058054:d               {I@2}
        shr (16|M0)              r43.0<1>:ud   r9.0<1;1,0>:ud    3:w              
        and (16|M0)              r41.0<1>:d    r41.0<1;1,0>:d    101058054:d               {I@3}
        add (16|M0)              r39.0<1>:d    r39.0<1;1,0>:d    2105376125:d               {I@3}
        shr (16|M0)              r56.0<1>:ud   r9.0<1;1,0>:ud    5:w              
(W)     mov (1|M0)               r45.0<2>:b    r23.0<0;1,0>:b                   {$4.dst}
(W)     mov (1|M0)               r45.1<2>:b    r23.4<0;1,0>:b                  
(W)     mov (1|M0)               r45.2<2>:b    r23.8<0;1,0>:b                  
(W)     mov (1|M0)               r45.3<2>:b    r23.12<0;1,0>:b                 
        and (16|M0)              r43.0<1>:d    r43.0<1;1,0>:d    101058054:d               {I@7}
(W)     mov (1|M0)               r48.0<2>:b    r24.0<0;1,0>:b                   {$5.dst}
(W)     mov (1|M0)               r48.1<2>:b    r24.4<0;1,0>:b                  
(W)     mov (1|M0)               r48.2<2>:b    r24.8<0;1,0>:b                  
(W)     mov (1|M0)               r48.3<2>:b    r24.12<0;1,0>:b                 
        add (16|M0)              r41.0<1>:d    r41.0<1;1,0>:d    2105376125:d              
        xor (16|M0)              r54.0<1>:d    r39.0<1;1,0>:d    -2139062144:d              
        shl (16|M0)              r72.0<1>:d    r11.0<1;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               r64.0<2>:b    r23.1<0;1,0>:b                  
(W)     mov (1|M0)               r64.1<2>:b    r23.5<0;1,0>:b                  
(W)     mov (1|M0)               r64.2<2>:b    r23.9<0;1,0>:b                  
(W)     mov (1|M0)               r64.3<2>:b    r23.13<0;1,0>:b                 
(W)     mov (1|M0)               r65.0<2>:b    r24.1<0;1,0>:b                  
(W)     mov (1|M0)               r65.1<2>:b    r24.5<0;1,0>:b                  
(W)     mov (1|M0)               r65.2<2>:b    r24.9<0;1,0>:b                  
(W)     mov (1|M0)               r65.3<2>:b    r24.13<0;1,0>:b                 
        and (16|M0)              r56.0<1>:d    r56.0<1;1,0>:d    101058054:d              
        add (16|M0)              r43.0<1>:d    r43.0<1;1,0>:d    2105376125:d              
        xor (16|M0)              r70.0<1>:d    r41.0<1;1,0>:d    -2139062144:d              
        dp4a (16|M0)             r58.0<1>:d    0:w                r54.0<1;0>:d      r45.0<0>:d      
        dp4a (16|M0)             r60.0<1>:d    0:w                r54.0<1;0>:d      r48.0<0>:d      
        shr (16|M0)              r4.0<1>:ud    r11.0<1;1,0>:ud   1:w              
(W)     mov (1|M0)               r80.0<2>:b    r23.2<0;1,0>:b                  
(W)     mov (1|M0)               r80.1<2>:b    r23.6<0;1,0>:b                  
(W)     mov (1|M0)               r80.2<2>:b    r23.10<0;1,0>:b                 
(W)     mov (1|M0)               r80.3<2>:b    r23.14<0;1,0>:b                 
(W)     mov (1|M0)               r81.0<2>:b    r24.2<0;1,0>:b                  
(W)     mov (1|M0)               r81.1<2>:b    r24.6<0;1,0>:b                  
(W)     mov (1|M0)               r81.2<2>:b    r24.10<0;1,0>:b                 
(W)     mov (1|M0)               r81.3<2>:b    r24.14<0;1,0>:b                 
        and (16|M0)              r72.0<1>:d    r72.0<1;1,0>:d    101058054:d              
        add (16|M0)              r56.0<1>:d    r56.0<1;1,0>:d    2105376125:d              
        xor (16|M0)              r86.0<1>:d    r43.0<1;1,0>:d    -2139062144:d              
        dp4a (16|M0)             r74.0<1>:d    r58.0<1;0>:d      r70.0<1;0>:d      r64.0<0>:d      
        dp4a (16|M0)             r76.0<1>:d    r60.0<1;0>:d      r70.0<1;0>:d      r65.0<0>:d      
        shr (16|M0)              r28.0<1>:ud   r11.0<1;1,0>:ud   3:w               {$6.src}
(W)     mov (1|M0)               r16.0<2>:b    r23.3<0;1,0>:b                  
(W)     mov (1|M0)               r16.1<2>:b    r23.7<0;1,0>:b                  
(W)     mov (1|M0)               r16.2<2>:b    r23.11<0;1,0>:b                 
(W)     mov (1|M0)               r16.3<2>:b    r23.15<0;1,0>:b                 
(W)     mov (1|M0)               r17.0<2>:b    r24.3<0;1,0>:b                  
(W)     mov (1|M0)               r17.1<2>:b    r24.7<0;1,0>:b                  
(W)     mov (1|M0)               r17.2<2>:b    r24.11<0;1,0>:b                 
(W)     mov (1|M0)               r17.3<2>:b    r24.15<0;1,0>:b                 
        and (16|M0)              r4.0<1>:d     r4.0<1;1,0>:d     101058054:d              
        add (16|M0)              r72.0<1>:d    r72.0<1;1,0>:d    2105376125:d              
        xor (16|M0)              r26.0<1>:d    r56.0<1;1,0>:d    -2139062144:d              
        dp4a (16|M0)             r6.0<1>:d     r74.0<1;0>:d      r86.0<1;0>:d      r80.0<0>:d      
        dp4a (16|M0)             r13.0<1>:d    r76.0<1;0>:d      r86.0<1;0>:d      r81.0<0>:d      
(W)     mov (1|M0)               r36.0<2>:b    r23.16<0;1,0>:b                  {$8.src}
(W)     mov (1|M0)               r36.1<2>:b    r23.20<0;1,0>:b                 
(W)     mov (1|M0)               r36.2<2>:b    r23.24<0;1,0>:b                 
(W)     mov (1|M0)               r36.3<2>:b    r23.28<0;1,0>:b                 
(W)     mov (1|M0)               r37.4<2>:b    r24.16<0;1,0>:b                  {$7.dst}
(W)     mov (1|M0)               r37.5<2>:b    r24.20<0;1,0>:b                 
(W)     mov (1|M0)               r37.6<2>:b    r24.24<0;1,0>:b                 
(W)     mov (1|M0)               r37.7<2>:b    r24.28<0;1,0>:b                 
        shr (16|M0)              r44.0<1>:ud   r11.0<1;1,0>:ud   5:w              
        and (16|M0)              r28.0<1>:d    r28.0<1;1,0>:d    101058054:d              
        add (16|M0)              r4.0<1>:d     r4.0<1;1,0>:d     2105376125:d              
        xor (16|M0)              r42.0<1>:d    r72.0<1;1,0>:d    -2139062144:d              
        dp4a (16|M0)             r32.0<1>:d    r6.0<1;0>:d       r26.0<1;0>:d      r16.0<0>:d      
        dp4a (16|M0)             r34.0<1>:d    r13.0<1;0>:d      r26.0<1;0>:d      r17.0<0>:d      
(W)     mov (1|M0)               r52.2<2>:b    r23.25<0;1,0>:b                 
(W)     mov (1|M0)               r52.3<2>:b    r23.29<0;1,0>:b                 
(W)     mov (1|M0)               r52.1<2>:b    r23.21<0;1,0>:b                 
(W)     mov (1|M0)               r52.0<2>:b    r23.17<0;1,0>:b                 
(W)     mov (1|M0)               r53.0<2>:b    r24.17<0;1,0>:b                 
(W)     mov (1|M0)               r53.1<2>:b    r24.21<0;1,0>:b                 
(W)     mov (1|M0)               r53.2<2>:b    r24.25<0;1,0>:b                 
(W)     mov (1|M0)               r53.3<2>:b    r24.29<0;1,0>:b                 
        and (16|M0)              r44.0<1>:d    r44.0<1;1,0>:d    101058054:d              
        add (16|M0)              r28.0<1>:d    r28.0<1;1,0>:d    2105376125:d              
        xor (16|M0)              r58.0<1>:d    r4.0<1;1,0>:d     -2139062144:d              
        dp4a (16|M0)             r46.0<1>:d    r32.0<1;0>:d      r42.0<1;0>:d      r36.0<0>:d      
        dp4a (16|M0)             r48.0<1>:d    r34.0<1;0>:d      r42.0<1;0>:d      r37.1<0>:d      
(W)     mov (1|M0)               r64.0<2>:b    r24.18<0;1,0>:b                 
(W)     mov (1|M0)               r64.1<2>:b    r24.22<0;1,0>:b                 
(W)     mov (1|M0)               r64.2<2>:b    r24.26<0;1,0>:b                 
(W)     mov (1|M0)               r64.3<2>:b    r24.30<0;1,0>:b                 
(W)     mov (1|M0)               r72.1<2>:b    r23.22<0;1,0>:b                 
(W)     mov (1|M0)               r72.2<2>:b    r23.26<0;1,0>:b                 
(W)     mov (1|M0)               r72.3<2>:b    r23.30<0;1,0>:b                 
(W)     mov (1|M0)               r72.0<2>:b    r23.18<0;1,0>:b                 
        mov (16|M0)              r73.0<1>:uw   r30.0<2;1,0>:uw                  {$6.dst}
        add (16|M0)              r44.0<1>:d    r44.0<1;1,0>:d    2105376125:d              
        xor (16|M0)              r70.0<1>:d    r28.0<1;1,0>:d    -2139062144:d              
        dp4a (16|M0)             r60.0<1>:d    r46.0<1;0>:d      r58.0<1;0>:d      r52.0<0>:d      
        dp4a (16|M0)             r62.0<1>:d    r48.0<1;0>:d      r58.0<1;0>:d      r53.0<0>:d      
(W)     mov (1|M0)               r80.1<2>:b    r24.23<0;1,0>:b                 
(W)     mov (1|M0)               r80.2<2>:b    r24.27<0;1,0>:b                 
(W)     mov (1|M0)               r80.3<2>:b    r24.31<0;1,0>:b                 
(W)     mov (1|M0)               r80.0<2>:b    r24.19<0;1,0>:b                 
(W)     mov (1|M0)               r4.1<2>:b     r23.23<0;1,0>:b                 
(W)     mov (1|M0)               r4.2<2>:b     r23.27<0;1,0>:b                 
(W)     mov (1|M0)               r4.3<2>:b     r23.31<0;1,0>:b                 
(W)     mov (1|M0)               r4.0<2>:b     r23.19<0;1,0>:b                 
        mov (16|M0)              acc2.0<1>:f   r73.0<1;1,0>:hf                 
        xor (16|M0)              r86.0<1>:d    r44.0<1;1,0>:d    -2139062144:d              
        dp4a (16|M0)             r74.0<1>:d    r60.0<1;0>:d      r70.0<1;0>:d      r72.0<0>:d       {I@7}
        dp4a (16|M0)             r76.0<1>:d    r62.0<1;0>:d      r70.0<1;0>:d      r64.0<0>:d       {I@7}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        mul (16|M0)              r5.0<1>:f     acc2.0<1;1,0>:f   0.5:f               {Compacted}
        dp4a (16|M0)             r7.0<1>:d     r74.0<1;0>:d      r86.0<1;0>:d      r4.0<0>:d        {I@3}
        dp4a (16|M0)             r9.0<1>:d     r76.0<1;0>:d      r86.0<1;0>:d      r80.0<0>:d       {I@3}
(W)     addc (1|M0)              r104.0<1>:ud  r66.3<0;1,0>:ud   0x20:ud              {AccWrEn}
        mul (16|M0)              acc2.0<1>:f   r5.0<1;1,0>:f     r37.0<0;1,0>:f   {Compacted,F@1}
        mul (16|M0)              r18.0<1>:f    r5.0<1;1,0>:f     r38.0<0;1,0>:f   {Compacted,$8.dst}
        mov (16|M0)              r20.0<1>:f    r7.0<1;1,0>:d                    {Compacted,I@3}
        mov (16|M0)              r24.0<1>:f    r9.0<1;1,0>:d                    {Compacted,I@2}
(W)     mov (1|M0)               r26.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r66.4<1>:ud   r11.0<0;1,0>:ud   r1.1<0;1,0>:ud  
        mad (16|M0)              r94.0<1>:f    r94.0<1;0>:f      acc2.0<1;0>:f     r20.0<1>:f       {Compacted,F@2}
        mad (16|M0)              r96.0<1>:f    r96.0<1;0>:f      r18.0<1;0>:f      r24.0<1>:f       {Compacted,F@2}
(W)     add (1|M0)               r51.5<1>:ud   r26.0<0;1,0>:ud   r51.5<0;1,0>:ud  {I@2}
(~f1.0) goto (16|M0)                         L3568                  L3568                
L3488:
        mov (16|M0)              r90.0<1>:f    r101.0<1;1,0>:f                  {Compacted}
        mov (16|M0)              r84.0<1>:f    r99.0<1;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r1.0<2>:d     r103.0<0;1,0>:d                 
(W)     mov (1|M0)               r1.1<2>:d     r66.4<0;1,0>:d                   {I@4}
(W)     mov (1|M0)               r66.3<1>:d    r104.0<0;1,0>:d                 
(W)     jmpi                                 L976                                
L3568:
        join (16|M0)                         L3960                                
L3584:
(W)     cmp (16|M0)   (ne)f0.1   null<1>:d     r69.5<0;1,0>:d    0:w              
(~f0.1) goto (16|M0)                         L3760                  L3760                
L3616:
        shl (16|M0)              r4.0<1>:d     r82.0<1;1,0>:d    2:w               {Compacted}
        addc (8|M0)              r8.0<1>:ud    r4.0<1;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r6.0<1>:ud    r82.0<1;1,0>:ud   30:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r5.0<1;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r11.1<2>:ud   r10.0<1;0>:ud     r6.0<1;0>:ud      r1.7<0>:ud       {I@2}
        mov (8|M8)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M8)              r13.1<2>:ud   r15.0<1;0>:ud     r7.0<1;0>:ud      r1.7<0>:ud       {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
        send.ugm (16|M0)         null     r11     r94:2   0x0            0x08000584           {A@1,$9} // wr:4+2, rd:0; store.ugm.d32.a64
L3760:
        join (16|M0)                         L3960                                
L3776:
(W)     cmp (16|M0)   (ne)f0.0   null<1>:d     r69.4<0;1,0>:d    0:w              
(~f0.0) goto (16|M0)                         L3960                  L3960                
L3808:
        shl (16|M0)              r4.0<1>:d     r82.0<1;1,0>:d    2:w               {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
        addc (8|M0)              r12.0<1>:ud   r4.0<1;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r10.0<1>:ud   r82.0<1;1,0>:ud   30:w              
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r5.0<1;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r15.1<2>:ud   r14.0<1;0>:ud     r10.0<1;0>:ud     r2.3<0>:ud       {I@2}
        mov (8|M8)               r19.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,F@3}
        mov (8|M0)               r15.0<2>:d    r12.0<1;1,0>:d                  
        add3 (8|M8)              r17.1<2>:ud   r19.0<1;0>:ud     r11.0<1;0>:ud     r2.3<0>:ud       {I@2}
        mov (8|M8)               r17.0<2>:d    r13.0<1;1,0>:d                  
        send.ugm (16|M0)         null     r15     r96:2   0x0            0x08000584           {A@1,$10} // wr:4+2, rd:0; store.ugm.d32.a64
L3960:
        join (16|M0)                         L3976                                
L3976:
(W)     mov (8|M0)               r127.0<1>:f   r50.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L4000:
(W)     mov (16|M0)              null<1>:ud    0xCAF329BC:ud                             
(W)     mov (16|M0)              null<1>:ud    0xA5CC5F08:ud                             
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
