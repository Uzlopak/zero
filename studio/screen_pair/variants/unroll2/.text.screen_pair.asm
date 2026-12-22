// screen_pair variant unroll2: a copy of shaders/qwen4/speculation/screen_pair.cl with `#pragma unroll 2` in place of `nounroll` on the block loop. Compiler output, not hand-edited.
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
(W)     mov (8|M0)               r39.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r6.2<0;1,0>:d     0:w               {A@1}
(~f1.1) goto (8|M0)                          L368                  L368                
L336:
(W)     mov (2|M0)               r71.4<1>:d    -1:w                              
        goto (8|M0)                          L368                  L528                
L368:
        join (8|M0)                          L528                                
L384:
(W)     mov (2|M0)               r2.0<1>:ud    r5.4<1;1,0>:ud                   {$0.dst}
(W)     mov (2|M0)               r3.0<1>:ud    r5.6<1;1,0>:ud                   {$1.dst}
(W)     send.ugm (1|M0)          r55      r2      null:0  0x0            0x02108580           {A@2,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     send.ugm (1|M0)          r71      r3      null:0  0x0            0x02108580           {A@1,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        sync.nop                             null                             {Compacted,$4.dst}
(W)     or (1|M0)                r6.3<1>:d     r55.0<0;1,0>:d    r71.0<0;1,0>:d   {Compacted,$3.dst}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r6.3<0;1,0>:d     0:w               {I@1}
(f1.0)  goto (8|M0)                          L528                  L8256                
L496:
(W)     cmp (1|M0)    (ne)f1.0   r71.4<1>:d    r71.0<0;1,0>:d    0:w              
(W)     cmp (1|M0)    (ne)f0.1   r71.5<1>:d    r55.0<0;1,0>:d    0:w              
L528:
        join (8|M0)                          L8256                                
L544:
(W)     shl (1|M0)               r2.0<1>:d     r39.1<0;1,0>:d    3:w               {Compacted,$0.dst}
        shr (8|M0)               r3.0<1>:uw    r1.0<1;1,0>:uw    4:w               {$1.dst}
        and (8|M0)               r7.0<1>:w     r1.0<1;1,0>:w     15:w              
        add (8|M0)               r79.0<1>:d    r2.0<0;1,0>:d     r3.0<1;1,0>:uw   {I@2}
        mov (8|M0)               r83.0<1>:d    r7.0<1;1,0>:uw                   {I@2}
        shl (8|M0)               r8.0<1>:d     r79.0<1;1,0>:d    4:w               {Compacted,I@2}
        or (8|M0)                r87.0<1>:d    r8.0<1;1,0>:d     r83.0<1;1,0>:d   {Compacted,I@1}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r87.0<1;1,0>:ud   r6.1<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L8256                  L8256                
L664:
(W)     shr (1|M0)               r55.1<1>:ud   r6.0<0;1,0>:ud    5:w              
(W)     mul (8|M0)               acc0.0<1>:d   r79.0<1;1,0>:d    r55.2<0;1,0>:uw  {Compacted,I@1}
        mach (8|M0)              r2.0<1>:d     r79.0<1;1,0>:d    r55.1<0;1,0>:d   {Compacted}
(W)     shl (1|M0)               r55.2<1>:d    r55.1<0;1,0>:d    2:w              
        shl (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     4:w               {Compacted,I@2}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r55.1<0;1,0>:d    0:w              
        or (8|M0)                r3.0<1>:d     r2.0<1;1,0>:d     r83.0<1;1,0>:d   {Compacted,I@2}
(W)     shr (1|M0)               r55.3<1>:ud   r55.1<0;1,0>:ud   30:w              
        shl (8|M0)               r7.0<1>:d     r3.0<1;1,0>:d     3:w               {Compacted,I@2}
        shr (8|M0)               r10.0<1>:ud   r3.0<1;1,0>:ud    29:w              
        shl (8|M0)               r11.0<1>:d    r3.0<1;1,0>:d     1:w               {Compacted}
        addc (8|M0)              r97.0<1>:ud   r7.0<1;1,0>:ud    r4.2<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        shr (8|M0)               acc2.0<1>:ud  r3.0<1;1,0>:ud    31:w              
        add3 (8|M0)              r98.0<1>:ud   acc0.0<1;0>:ud    r10.0<1;0>:ud     r4.3<0>:ud       {I@4}
        addc (8|M0)              r99.0<1>:ud   r11.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@4}
        add3 (8|M0)              r100.0<1>:ud  acc0.0<1;0>:ud    acc2.0<1;0>:ud    r4.5<0>:ud      
(W)     addc (1|M0)              r101.0<1>:ud  r55.2<0;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r16.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r55.4<1>:ud   r16.0<0;0>:ud     r55.3<0;0>:ud     r4.1<0>:ud       {I@1}
(~f0.0) goto (8|M0)                          L952                  L952                
L912:
        mov (8|M0)               r104.0<1>:ud  0x0:ud                             
        mov (8|M0)               r112.0<1>:f   0.0:f                               {Compacted}
        goto (8|M0)                          L952                  L7976                
L952:
        join (8|M0)                          L7976                                
L968:
(W)     mov (1|M0)               r55.5<1>:d    r5.0<0;1,0>:d                   
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r55.1<0;1,0>:d    1:w              
(W)     addc (1|M0)              r107.0<1>:ud  r55.2<0;1,0>:ud   r55.5<0;1,0>:ud  {AccWrEn,I@2}
(W)     mov (1|M0)               r55.6<1>:d    r5.1<0;1,0>:d                   
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        mov (8|M0)               r102.0<2>:d   r97.0<1;1,0>:d                  
        mov (8|M0)               r105.0<2>:d   r99.0<1;1,0>:d                  
(W)     mov (1|M0)               r108.0<2>:f   r101.0<0;1,0>:f                  {Compacted}
(W)     mov (1|M0)               r108.1<2>:d   r55.4<0;1,0>:d                  
        mov (8|M0)               r102.1<2>:d   r98.0<1;1,0>:d                  
(W)     add3 (1|M0)              r55.7<1>:ud   r8.0<0;0>:ud      r55.3<0;0>:ud     r55.6<0>:ud      {I@5}
        mov (8|M0)               r105.1<2>:d   r100.0<1;1,0>:d                 
(~f1.1) goto (8|M0)                          L1208                  L1208                
L1160:
(W)     mov (1|M0)               r71.1<1>:d    0:w                              
        mov (8|M0)               r112.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r104.0<1>:f   0.0:f                               {Compacted}
        goto (8|M0)                          L1208                  L5840                
L1208:
        join (8|M0)                          L5840                                
L1224:
(W)     and (1|M0)               r71.2<1>:d    r55.1<0;1,0>:d    134217726:d              
(W)     mov (1|M0)               r71.1<1>:d    0:w                              
        mov (8|M0)               r112.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r104.0<1>:f   0.0:f                               {Compacted}
(W)     mov (1|M0)               r71.3<1>:d    0:w                              
L1288:
(W)     shl (1|M0)               r2.0<1>:d     r71.1<0;1,0>:d    5:w               {Compacted,I@2}
(W)     shl (1|M0)               r6.3<1>:d     r71.1<0;1,0>:d    2:w              
(W)     addc (1|M0)              r3.0<1>:ud    r107.0<0;1,0>:ud  r2.0<0;1,0>:ud   {AccWrEn,I@2}
        send.ugm (8|M0)          r14      r102    null:0  0x0            0x04201580           {$5} // wr:2+0, rd:2; load.ugm.d32x2.a64
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r8.0<1>:ud    r6.3<0;1,0>:ud    r55.5<0;1,0>:ud  {AccWrEn,I@3}
(W)     shr (1|M0)               r16.0<1>:ud   r71.1<0;1,0>:ud   27:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r11.0<1>:ud   r102.0<2;1,0>:ud  0x80:ud              {AccWrEn,Compacted}
(W)     add3 (1|M0)              r23.0<1>:ud   r7.0<0;0>:ud      r55.7<0;0>:ud     r16.0<0>:ud      {I@3}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r13.0<1>:ud   r105.0<2;1,0>:ud  0x20:ud              {AccWrEn,Compacted}
        add (8|M0)               r17.1<2>:ud   r12.0<1;1,0>:ud   r102.1<2;1,0>:ud {I@2}
        mov (8|M0)               r17.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r19.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r20.0<1>:ud   r108.0<0;1,0>:ud  0x20:ud              {AccWrEn,F@5}
        send.ugm (8|M0)          r21      r17     null:0  0x0            0x04201580           {A@3,$6} // wr:2+0, rd:2; load.ugm.d32x2.a64
(W)     mov (1|M0)               r24.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r25.0<1>:ud   r3.0<0;1,0>:ud    0x20:ud              {AccWrEn}
(W)     mov (1|M0)               r26.0<2>:f    r3.0<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r26.1<2>:d    r23.0<0;1,0>:d                  
(W)     mov (1|M0)               r27.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     send.ugm (1|M0)          r28      r108    null:0  0x0            0x0210C580           {$7} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     send.ugm (1|M0)          r29      r26     null:0  0x0            0x0210C580           {A@1,$8} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r30.0<2>:f    r20.0<0;1,0>:f                   {Compacted}
(W)     add (1|M0)               r30.1<2>:ud   r24.0<0;1,0>:ud   r108.1<0;1,0>:ud
(W)     mov (1|M0)               r32.0<2>:f    r25.0<0;1,0>:f                   {Compacted}
(W)     add (1|M0)               r32.1<2>:ud   r27.0<0;1,0>:ud   r23.0<0;1,0>:ud  {Compacted,I@2}
(W)     send.ugm (1|M0)          r33      r30     null:0  0x0            0x0210C580           {A@2,$9} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     send.ugm (1|M0)          r34      r32     null:0  0x0            0x0210C580           {A@1,$10} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        send.ugm (8|M0)          r35      r105    null:0  0x0            0x04100B80           {$11} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r36.1<2>:ud   r19.0<1;1,0>:ud   r105.1<2;1,0>:ud
        mov (8|M0)               r36.0<2>:d    r13.0<1;1,0>:d                  
(W)     shr (1|M0)               r40.0<1>:ud   r71.1<0;1,0>:ud   30:w              
        send.ugm (8|M0)          r38      r36     null:0  0x0            0x04100B80           {A@2,$12} // wr:2+0, rd:1; load.ugm.d16u32.a64
(W)     mov (2|M0)               r41.0<1>:f    r4.0<1;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r42.0<2>:f    r8.0<0;1,0>:f                    {Compacted}
(W)     add3 (1|M0)              r42.1<2>:ud   r10.0<0;0>:ud     r40.0<0;0>:ud     r55.6<0>:ud      {I@1}
(W)     send.ugm (1|M0)          r43      r41     null:0  0x0            0x02109580           {A@2,$13} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     send.ugm (1|M0)          r44      r42     null:0  0x0            0x02109580           {A@1,$14} // wr:1+0, rd:1; load.ugm.d32x2t.a64
        addc (8|M0)              r85.0<1>:ud   r102.0<2;1,0>:ud  0x100:ud              {AccWrEn,Compacted}
(W)     add (1|M0)               r71.3<1>:d    r71.3<0;1,0>:d    2:w               {Compacted}
(W)     add (1|M0)               r71.1<1>:d    r71.1<0;1,0>:d    2:w               {Compacted}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r71.3<0;1,0>:d    r71.2<0;1,0>:d   {I@2}
        shl (8|M0)               r46.0<1>:d    r14.0<1;1,0>:d    1:w               {Compacted,$5.dst}
        shr (8|M0)               r47.0<1>:ud   r14.0<1;1,0>:ud   1:w              
        and (8|M0)               acc2.0<1>:d   r46.0<1;1,0>:d    101058054:d               {I@2}
        shr (8|M0)               r51.0<1>:ud   r14.0<1;1,0>:ud   3:w              
        and (8|M0)               r47.0<1>:d    r47.0<1;1,0>:d    101058054:d               {I@3}
        add (8|M0)               acc2.0<1>:d   acc2.0<1;1,0>:d   2105376125:d              
        shr (8|M0)               r58.0<1>:ud   r14.0<1;1,0>:ud   5:w              
        and (8|M0)               r51.0<1>:d    r51.0<1;1,0>:d    101058054:d               {I@4}
        add (8|M0)               r47.0<1>:d    r47.0<1;1,0>:d    2105376125:d               {I@4}
        xor (8|M0)               r46.0<1>:d    acc2.0<1;1,0>:d   -2139062144:d              
        shl (8|M0)               r66.0<1>:d    r15.0<1;1,0>:d    1:w               {Compacted}
        and (8|M0)               r58.0<1>:d    r58.0<1;1,0>:d    101058054:d               {I@5}
        add (8|M0)               r51.0<1>:d    r51.0<1;1,0>:d    2105376125:d               {I@5}
        shl (8|M0)               r50.0<1>:d    r21.0<1;1,0>:d    1:w               {Compacted,$6.dst}
        shr (8|M0)               r54.0<1>:ud   r21.0<1;1,0>:ud   1:w              
        and (8|M0)               acc2.0<1>:d   r50.0<1;1,0>:d    101058054:d               {I@2}
        shr (8|M0)               r59.0<1>:ud   r21.0<1;1,0>:ud   3:w              
        and (8|M0)               r54.0<1>:d    r54.0<1;1,0>:d    101058054:d               {I@3}
        add (8|M0)               r50.0<1>:d    acc2.0<1;1,0>:d   2105376125:d              
(W)     mov (1|M0)               r56.0<2>:b    r28.0<0;1,0>:b                   {$7.dst}
(W)     mov (1|M0)               r56.1<2>:b    r28.4<0;1,0>:b                  
(W)     mov (1|M0)               r56.2<2>:b    r28.8<0;1,0>:b                  
(W)     mov (1|M0)               r56.3<2>:b    r28.12<0;1,0>:b                 
(W)     mov (1|M0)               r57.0<2>:b    r29.0<0;1,0>:b                   {$8.dst}
(W)     mov (1|M0)               r57.1<2>:b    r29.4<0;1,0>:b                  
(W)     mov (1|M0)               r57.2<2>:b    r29.8<0;1,0>:b                  
(W)     mov (1|M0)               r57.3<2>:b    r29.12<0;1,0>:b                 
        xor (8|M0)               r47.0<1>:d    r47.0<1;1,0>:d    -2139062144:d              
        shr (8|M0)               r70.0<1>:ud   r21.0<1;1,0>:ud   5:w              
        and (8|M0)               r59.0<1>:d    r59.0<1;1,0>:d    101058054:d              
(W)     mov (1|M0)               r60.0<2>:b    r28.1<0;1,0>:b                  
(W)     mov (1|M0)               r60.1<2>:b    r28.5<0;1,0>:b                  
(W)     mov (1|M0)               r60.2<2>:b    r28.9<0;1,0>:b                  
(W)     mov (1|M0)               r60.3<2>:b    r28.13<0;1,0>:b                 
        add (8|M0)               r54.0<1>:d    r54.0<1;1,0>:d    2105376125:d              
(W)     mov (1|M0)               r61.0<2>:b    r29.1<0;1,0>:b                  
(W)     mov (1|M0)               r61.1<2>:b    r29.5<0;1,0>:b                  
(W)     mov (1|M0)               r61.2<2>:b    r29.9<0;1,0>:b                  
(W)     mov (1|M0)               r61.3<2>:b    r29.13<0;1,0>:b                 
        xor (8|M0)               r50.0<1>:d    r50.0<1;1,0>:d    -2139062144:d              
(W)     mov (1|M0)               r68.0<2>:b    r33.0<0;1,0>:b                   {$9.dst}
(W)     mov (1|M0)               r68.1<2>:b    r33.4<0;1,0>:b                  
(W)     mov (1|M0)               r68.2<2>:b    r33.8<0;1,0>:b                  
(W)     mov (1|M0)               r68.3<2>:b    r33.12<0;1,0>:b                 
(W)     mov (1|M0)               r69.0<2>:b    r34.0<0;1,0>:b                   {$10.dst}
(W)     mov (1|M0)               r69.1<2>:b    r34.4<0;1,0>:b                  
(W)     mov (1|M0)               r69.2<2>:b    r34.8<0;1,0>:b                  
(W)     mov (1|M0)               r69.3<2>:b    r34.12<0;1,0>:b                 
        dp4a (8|M0)              r62.0<1>:d    0:w                r46.0<1;0>:d      r56.0<0>:d      
        dp4a (8|M0)              r63.0<1>:d    0:w                r46.0<1;0>:d      r57.0<0>:d      
        shr (8|M0)               r78.0<1>:ud   r15.0<1;1,0>:ud   1:w              
        and (8|M0)               r66.0<1>:d    r66.0<1;1,0>:d    101058054:d              
        add (8|M0)               r58.0<1>:d    r58.0<1;1,0>:d    2105376125:d              
        shl (8|M0)               r90.0<1>:d    r22.0<1;1,0>:d    1:w               {Compacted}
        xor (8|M0)               r51.0<1>:d    r51.0<1;1,0>:d    -2139062144:d              
(W)     mov (1|M0)               r72.0<2>:b    r28.2<0;1,0>:b                  
(W)     mov (1|M0)               r72.1<2>:b    r28.6<0;1,0>:b                  
(W)     mov (1|M0)               r72.2<2>:b    r28.10<0;1,0>:b                 
(W)     mov (1|M0)               r72.3<2>:b    r28.14<0;1,0>:b                 
(W)     mov (1|M0)               r73.0<2>:b    r29.2<0;1,0>:b                  
(W)     mov (1|M0)               r73.1<2>:b    r29.6<0;1,0>:b                  
(W)     mov (1|M0)               r73.2<2>:b    r29.10<0;1,0>:b                 
(W)     mov (1|M0)               r73.3<2>:b    r29.14<0;1,0>:b                 
(W)     mov (1|M0)               r80.0<2>:b    r33.1<0;1,0>:b                  
(W)     mov (1|M0)               r80.1<2>:b    r33.5<0;1,0>:b                  
(W)     mov (1|M0)               r80.2<2>:b    r33.9<0;1,0>:b                  
(W)     mov (1|M0)               r80.3<2>:b    r33.13<0;1,0>:b                 
(W)     mov (1|M0)               r81.0<2>:b    r34.1<0;1,0>:b                  
(W)     mov (1|M0)               r81.1<2>:b    r34.5<0;1,0>:b                  
(W)     mov (1|M0)               r81.2<2>:b    r34.9<0;1,0>:b                  
(W)     mov (1|M0)               r81.3<2>:b    r34.13<0;1,0>:b                 
        and (8|M0)               r70.0<1>:d    r70.0<1;1,0>:d    101058054:d              
        add (8|M0)               r59.0<1>:d    r59.0<1;1,0>:d    2105376125:d              
        xor (8|M0)               acc2.0<1>:d   r54.0<1;1,0>:d    -2139062144:d              
        dp4a (8|M0)              r82.0<1>:d    0:w                r50.0<1;0>:d      r68.0<0>:d      
        dp4a (8|M0)              r88.0<1>:d    0:w                r50.0<1;0>:d      r69.0<0>:d      
        dp4a (8|M0)              r74.0<1>:d    r62.0<1;0>:d      r47.0<1;0>:d      r60.0<0>:d      
        dp4a (8|M0)              r75.0<1>:d    r63.0<1;0>:d      r47.0<1;0>:d      r61.0<0>:d      
        shr (8|M0)               r2.0<1>:ud    r15.0<1;1,0>:ud   3:w              
        shr (8|M0)               r18.0<1>:ud   r22.0<1;1,0>:ud   1:w              
(W)     mov (1|M0)               r92.0<2>:b    r28.3<0;1,0>:b                  
(W)     mov (1|M0)               r92.1<2>:b    r28.7<0;1,0>:b                  
(W)     mov (1|M0)               r92.2<2>:b    r28.11<0;1,0>:b                 
(W)     mov (1|M0)               r92.3<2>:b    r28.15<0;1,0>:b                 
(W)     mov (1|M0)               r93.0<2>:b    r29.3<0;1,0>:b                  
(W)     mov (1|M0)               r93.1<2>:b    r29.7<0;1,0>:b                  
(W)     mov (1|M0)               r93.2<2>:b    r29.11<0;1,0>:b                 
(W)     mov (1|M0)               r93.3<2>:b    r29.15<0;1,0>:b                 
(W)     mov (1|M0)               r8.0<2>:b     r33.2<0;1,0>:b                  
(W)     mov (1|M0)               r8.1<2>:b     r33.6<0;1,0>:b                  
(W)     mov (1|M0)               r8.2<2>:b     r33.10<0;1,0>:b                 
(W)     mov (1|M0)               r8.3<2>:b     r33.14<0;1,0>:b                 
(W)     mov (1|M0)               r9.0<2>:b     r34.2<0;1,0>:b                  
(W)     mov (1|M0)               r9.1<2>:b     r34.6<0;1,0>:b                  
(W)     mov (1|M0)               r9.2<2>:b     r34.10<0;1,0>:b                 
(W)     mov (1|M0)               r9.3<2>:b     r34.14<0;1,0>:b                 
        and (8|M0)               r78.0<1>:d    r78.0<1;1,0>:d    101058054:d              
        add (8|M0)               r66.0<1>:d    r66.0<1;1,0>:d    2105376125:d              
        xor (8|M0)               r58.0<1>:d    r58.0<1;1,0>:d    -2139062144:d              
        and (8|M0)               r90.0<1>:d    r90.0<1;1,0>:d    101058054:d              
        add (8|M0)               r70.0<1>:d    r70.0<1;1,0>:d    2105376125:d              
        xor (8|M0)               r59.0<1>:d    r59.0<1;1,0>:d    -2139062144:d              
        dp4a (8|M0)              r10.0<1>:d    r82.0<1;0>:d      acc2.0<1;0>:d     r80.0<0>:d      
        dp4a (8|M0)              r11.0<1>:d    r88.0<1;0>:d      acc2.0<1;0>:d     r81.0<0>:d      
        dp4a (8|M0)              r94.0<1>:d    r74.0<1;0>:d      r51.0<1;0>:d      r72.0<0>:d      
        dp4a (8|M0)              r95.0<1>:d    r75.0<1;0>:d      r51.0<1;0>:d      r73.0<0>:d      
        shr (8|M0)               r27.0<1>:ud   r15.0<1;1,0>:ud   5:w              
        shr (8|M0)               r42.0<1>:ud   r22.0<1;1,0>:ud   3:w               {$14.src}
(W)     mov (1|M0)               r20.0<2>:b    r28.16<0;1,0>:b                 
(W)     mov (1|M0)               r20.1<2>:b    r28.20<0;1,0>:b                 
(W)     mov (1|M0)               r20.2<2>:b    r28.24<0;1,0>:b                 
(W)     mov (1|M0)               r20.3<2>:b    r28.28<0;1,0>:b                 
(W)     mov (1|M0)               r24.0<2>:b    r29.16<0;1,0>:b                 
(W)     mov (1|M0)               r24.1<2>:b    r29.20<0;1,0>:b                 
(W)     mov (1|M0)               r24.2<2>:b    r29.24<0;1,0>:b                 
(W)     mov (1|M0)               r24.3<2>:b    r29.28<0;1,0>:b                 
(W)     mov (1|M0)               r32.0<2>:b    r33.3<0;1,0>:b                  
(W)     mov (1|M0)               r32.1<2>:b    r33.7<0;1,0>:b                  
(W)     mov (1|M0)               r32.2<2>:b    r33.11<0;1,0>:b                 
(W)     mov (1|M0)               r32.3<2>:b    r33.15<0;1,0>:b                 
(W)     mov (1|M0)               r36.0<2>:b    r34.3<0;1,0>:b                   {$12.src}
(W)     mov (1|M0)               r36.1<2>:b    r34.7<0;1,0>:b                  
(W)     mov (1|M0)               r36.2<2>:b    r34.11<0;1,0>:b                 
(W)     mov (1|M0)               r36.3<2>:b    r34.15<0;1,0>:b                 
        and (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     101058054:d              
        and (8|M0)               r18.0<1>:d    r18.0<1;1,0>:d    101058054:d              
        add (8|M0)               r78.0<1>:d    r78.0<1;1,0>:d    2105376125:d              
        xor (8|M0)               r66.0<1>:d    r66.0<1;1,0>:d    -2139062144:d              
        add (8|M0)               r90.0<1>:d    r90.0<1;1,0>:d    2105376125:d              
        xor (8|M0)               acc2.0<1>:d   r70.0<1;1,0>:d    -2139062144:d              
        dp4a (8|M0)              r40.0<1>:d    r10.0<1;0>:d      r59.0<1;0>:d      r8.0<0>:d       
        dp4a (8|M0)              r41.0<1>:d    r11.0<1;0>:d      r59.0<1;0>:d      r9.0<0>:d        {$13.src}
        dp4a (8|M0)              r25.0<1>:d    r94.0<1;0>:d      r58.0<1;0>:d      r92.0<0>:d      
        dp4a (8|M0)              r26.0<1>:d    r95.0<1;0>:d      r58.0<1;0>:d      r93.0<0>:d      
(W)     mov (1|M0)               r44.10<2>:b   r28.25<0;1,0>:b                  {$14.dst}
(W)     mov (1|M0)               r44.11<2>:b   r28.29<0;1,0>:b                 
(W)     mov (1|M0)               r44.9<2>:b    r28.21<0;1,0>:b                 
(W)     mov (1|M0)               r44.8<2>:b    r28.17<0;1,0>:b                 
(W)     mov (1|M0)               r45.0<2>:b    r29.17<0;1,0>:b                 
(W)     mov (1|M0)               r45.1<2>:b    r29.21<0;1,0>:b                 
(W)     mov (1|M0)               r45.2<2>:b    r29.25<0;1,0>:b                 
(W)     mov (1|M0)               r45.3<2>:b    r29.29<0;1,0>:b                 
(W)     mov (1|M0)               r52.0<2>:b    r33.16<0;1,0>:b                 
(W)     mov (1|M0)               r52.1<2>:b    r33.20<0;1,0>:b                 
(W)     mov (1|M0)               r52.2<2>:b    r33.24<0;1,0>:b                 
(W)     mov (1|M0)               r52.3<2>:b    r33.28<0;1,0>:b                 
(W)     mov (1|M0)               r53.0<2>:b    r34.16<0;1,0>:b                 
(W)     mov (1|M0)               r53.1<2>:b    r34.20<0;1,0>:b                 
(W)     mov (1|M0)               r53.2<2>:b    r34.24<0;1,0>:b                 
(W)     mov (1|M0)               r53.3<2>:b    r34.28<0;1,0>:b                 
        shr (8|M0)               r62.0<1>:ud   r22.0<1;1,0>:ud   5:w              
        and (8|M0)               r27.0<1>:d    r27.0<1;1,0>:d    101058054:d              
        and (8|M0)               r42.0<1>:d    r42.0<1;1,0>:d    101058054:d              
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     2105376125:d              
        add (8|M0)               r18.0<1>:d    r18.0<1;1,0>:d    2105376125:d              
        xor (8|M0)               r78.0<1>:d    r78.0<1;1,0>:d    -2139062144:d              
        xor (8|M0)               r90.0<1>:d    r90.0<1;1,0>:d    -2139062144:d              
        dp4a (8|M0)              r54.0<1>:d    r40.0<1;0>:d      acc2.0<1;0>:d     r32.0<0>:d      
        dp4a (8|M0)              r60.0<1>:d    r41.0<1;0>:d      acc2.0<1;0>:d     r36.0<0>:d      
        dp4a (8|M0)              r48.0<1>:d    r25.0<1;0>:d      r66.0<1;0>:d      r20.0<0>:d      
        dp4a (8|M0)              r49.0<1>:d    r26.0<1;0>:d      r66.0<1;0>:d      r24.0<0>:d      
(W)     mov (1|M0)               r64.0<2>:b    r29.18<0;1,0>:b                 
(W)     mov (1|M0)               r64.1<2>:b    r29.22<0;1,0>:b                 
(W)     mov (1|M0)               r64.2<2>:b    r29.26<0;1,0>:b                 
(W)     mov (1|M0)               r64.3<2>:b    r29.30<0;1,0>:b                 
(W)     mov (1|M0)               r76.1<2>:b    r33.21<0;1,0>:b                 
(W)     mov (1|M0)               r76.2<2>:b    r33.25<0;1,0>:b                 
(W)     mov (1|M0)               r76.3<2>:b    r33.29<0;1,0>:b                 
(W)     mov (1|M0)               r76.0<2>:b    r33.17<0;1,0>:b                 
(W)     mov (1|M0)               r77.0<2>:b    r34.17<0;1,0>:b                 
(W)     mov (1|M0)               r77.1<2>:b    r34.21<0;1,0>:b                 
(W)     mov (1|M0)               r77.2<2>:b    r34.25<0;1,0>:b                 
(W)     mov (1|M0)               r77.3<2>:b    r34.29<0;1,0>:b                 
(W)     mov (1|M0)               r72.1<2>:b    r28.22<0;1,0>:b                 
(W)     mov (1|M0)               r72.2<2>:b    r28.26<0;1,0>:b                 
(W)     mov (1|M0)               r72.3<2>:b    r28.30<0;1,0>:b                 
(W)     mov (1|M0)               r72.0<2>:b    r28.18<0;1,0>:b                 
        mov (8|M0)               r73.0<1>:uw   r35.0<2;1,0>:uw                  {$11.dst}
        and (8|M0)               r62.0<1>:d    r62.0<1;1,0>:d    101058054:d              
        add (8|M0)               r27.0<1>:d    r27.0<1;1,0>:d    2105376125:d              
        add (8|M0)               r42.0<1>:d    r42.0<1;1,0>:d    2105376125:d              
        xor (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     -2139062144:d              
        xor (8|M0)               r18.0<1>:d    r18.0<1;1,0>:d    -2139062144:d              
        dp4a (8|M0)              r68.0<1>:d    r48.0<1;0>:d      r78.0<1;0>:d      r44.2<0>:d      
        dp4a (8|M0)              r69.0<1>:d    r49.0<1;0>:d      r78.0<1;0>:d      r45.0<0>:d      
        dp4a (8|M0)              r78.0<1>:d    r54.0<1;0>:d      r90.0<1;0>:d      r52.0<0>:d      
        dp4a (8|M0)              r84.0<1>:d    r60.0<1;0>:d      r90.0<1;0>:d      r53.0<0>:d      
(W)     mov (1|M0)               r16.1<2>:b    r33.22<0;1,0>:b                 
(W)     mov (1|M0)               r16.2<2>:b    r33.26<0;1,0>:b                 
(W)     mov (1|M0)               r16.3<2>:b    r33.30<0;1,0>:b                 
(W)     mov (1|M0)               r16.0<2>:b    r33.18<0;1,0>:b                 
(W)     mov (1|M0)               r12.0<2>:b    r34.18<0;1,0>:b                 
(W)     mov (1|M0)               r12.1<2>:b    r34.22<0;1,0>:b                 
(W)     mov (1|M0)               r12.2<2>:b    r34.26<0;1,0>:b                 
(W)     mov (1|M0)               r12.3<2>:b    r34.30<0;1,0>:b                 
        mov (8|M0)               r17.0<1>:uw   r38.0<2;1,0>:uw                  {$12.dst}
(W)     mov (1|M0)               r88.1<2>:b    r29.23<0;1,0>:b                 
(W)     mov (1|M0)               r88.2<2>:b    r29.27<0;1,0>:b                 
(W)     mov (1|M0)               r88.3<2>:b    r29.31<0;1,0>:b                 
(W)     mov (1|M0)               r88.0<2>:b    r29.19<0;1,0>:b                 
(W)     mov (1|M0)               r8.1<2>:b     r28.23<0;1,0>:b                 
(W)     mov (1|M0)               r8.2<2>:b     r28.27<0;1,0>:b                 
(W)     mov (1|M0)               r8.3<2>:b     r28.31<0;1,0>:b                 
(W)     mov (1|M0)               r8.0<2>:b     r28.19<0;1,0>:b                 
        mov (8|M0)               r9.0<1>:f     r73.0<1;1,0>:hf                 
        add (8|M0)               r62.0<1>:d    r62.0<1;1,0>:d    2105376125:d              
        xor (8|M0)               r27.0<1>:d    r27.0<1;1,0>:d    -2139062144:d              
        xor (8|M0)               r42.0<1>:d    r42.0<1;1,0>:d    -2139062144:d              
        dp4a (8|M0)              r96.0<1>:d    r68.0<1;0>:d      r2.0<1;0>:d       r72.0<0>:d      
        dp4a (8|M0)              r2.0<1>:d     r69.0<1;0>:d      r2.0<1;0>:d       r64.0<0>:d      
        dp4a (8|M0)              r13.0<1>:d    r78.0<1;0>:d      r18.0<1;0>:d      r76.0<0>:d      
        dp4a (8|M0)              r14.0<1>:d    r84.0<1;0>:d      r18.0<1;0>:d      r77.0<0>:d      
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r19.0<1>:ud   r105.0<2;1,0>:ud  0x40:ud              {AccWrEn,Compacted}
(W)     mov (1|M0)               r28.0<2>:b    r33.19<0;1,0>:b                 
(W)     mov (1|M0)               r28.1<2>:b    r33.23<0;1,0>:b                 
(W)     mov (1|M0)               r28.2<2>:b    r33.27<0;1,0>:b                 
(W)     mov (1|M0)               r28.3<2>:b    r33.31<0;1,0>:b                 
(W)     mov (1|M0)               r24.1<2>:b    r34.23<0;1,0>:b                 
(W)     mov (1|M0)               r24.2<2>:b    r34.27<0;1,0>:b                 
(W)     mov (1|M0)               r24.3<2>:b    r34.31<0;1,0>:b                 
(W)     mov (1|M0)               r24.0<2>:b    r34.19<0;1,0>:b                 
        mov (8|M0)               r30.0<1>:f    r17.0<1;1,0>:hf                 
        mul (8|M0)               acc2.0<1>:f   r9.0<1;1,0>:f     0.5:f               {Compacted,F@2}
        xor (8|M0)               r62.0<1>:d    r62.0<1;1,0>:d    -2139062144:d              
        dp4a (8|M0)              r20.0<1>:d    r96.0<1;0>:d      r27.0<1;0>:d      r8.0<0>:d       
        dp4a (8|M0)              r21.0<1>:d    r2.0<1;0>:d       r27.0<1;0>:d      r88.0<0>:d      
        dp4a (8|M0)              r25.0<1>:d    r13.0<1;0>:d      r42.0<1;0>:d      r16.0<0>:d      
        dp4a (8|M0)              r26.0<1>:d    r14.0<1;0>:d      r42.0<1;0>:d      r12.0<0>:d      
        mov (8|M0)               r31.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r32.0<1>:ud   r4.0<0;1,0>:ud    0x8:ud              {AccWrEn}
        mul (8|M0)               acc3.0<1>:f   r30.0<1;1,0>:f    0.5:f               {Compacted,F@2}
        mul (8|M0)               r38.0<1>:f    acc2.0<1;1,0>:f   r43.0<0;1,0>:f   {Compacted,$13.dst}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r44.0<0;1,0>:f   {Compacted}
        mov (8|M0)               r33.0<1>:f    r20.0<1;1,0>:d                   {Compacted,I@6}
        mov (8|M0)               r40.0<1>:f    r21.0<1;1,0>:d                   {Compacted,I@5}
        dp4a (8|M0)              r47.0<1>:d    r25.0<1;0>:d      r62.0<1;0>:d      r28.0<0>:d       {I@4}
        dp4a (8|M0)              r48.0<1>:d    r26.0<1;0>:d      r62.0<1;0>:d      r24.0<0>:d       {I@4}
(W)     mov (1|M0)               r49.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r50.0<1>:ud   r108.0<0;1,0>:ud  0x40:ud              {AccWrEn}
        mul (8|M0)               r58.0<1>:f    acc3.0<1;1,0>:f   r43.1<0;1,0>:f   {Compacted}
        mad (8|M0)               r51.0<1>:f    r104.0<1;0>:f     r38.0<1;0>:f      r33.0<1>:f       {Compacted,F@3}
        mad (8|M0)               acc2.0<1>:f   r112.0<1;0>:f     acc2.0<1;0>:f     r40.0<1>:f       {Compacted,F@3}
        mov (8|M0)               r53.0<1>:f    r47.0<1;1,0>:d                   {Compacted,I@4}
        mov (8|M0)               r64.0<1>:f    r48.0<1;1,0>:d                   {Compacted,I@3}
        mul (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r44.1<0;1,0>:f   {Compacted}
(W)     mov (1|M0)               r65.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        add (8|M0)               r102.1<2>:ud  r18.0<1;1,0>:ud   r102.1<2;1,0>:ud
        add (8|M0)               r105.1<2>:ud  r31.0<1;1,0>:ud   r105.1<2;1,0>:ud
(W)     mov (1|M0)               r4.0<2>:f     r32.0<0;1,0>:f                   {Compacted}
(W)     add (1|M0)               r4.1<2>:ud    r49.0<0;1,0>:ud   r4.1<0;1,0>:ud   {I@5}
(W)     mov (1|M0)               r108.0<2>:f   r50.0<0;1,0>:f                   {Compacted,I@5}
        mad (8|M0)               r104.0<1>:f   r51.0<1;0>:f      r58.0<1;0>:f      r53.0<1>:f       {Compacted,F@5}
        mad (8|M0)               r112.0<1>:f   acc2.0<1;0>:f     acc3.0<1;0>:f     r64.0<1>:f       {F@5}
        mov (8|M0)               r102.0<2>:d   r85.0<1;1,0>:d                  
(W)     add (1|M0)               r108.1<2>:ud  r65.0<0;1,0>:ud   r108.1<0;1,0>:ud {I@5}
        mov (8|M0)               r105.0<2>:d   r19.0<1;1,0>:d                  
(~f0.0) goto.b (8|M0)                        L5784                  L1288                
L5784:
        join (8|M0)                          L5840                                
L5800:
(W)     and (1|M0)               r2.0<1>:d     r6.0<0;1,0>:d     32:w               {Compacted}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r2.0<0;1,0>:d     0:w               {I@1}
(f1.0)  goto (8|M0)                          L5840                  L7976                
L5840:
        join (8|M0)                          L7976                                
L5856:
(W)     shl (1|M0)               r2.0<1>:d     r71.1<0;1,0>:d    5:w               {Compacted}
        send.ugm (8|M0)          r7       r102    null:0  0x0            0x04201580           {$15} // wr:2+0, rd:2; load.ugm.d32x2.a64
(W)     addc (1|M0)              r9.0<1>:ud    r107.0<0;1,0>:ud  r2.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r12.0<1>:ud   r71.1<0;1,0>:ud   27:w              
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r16.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r16.1<2>:ud   r14.0<0;0>:ud     r55.7<0;0>:ud     r12.0<0>:ud      {I@1}
        sync.nop                             null                             {Compacted,F@4}
(W)     send.ugm (1|M0)          r17      r108    null:0  0x0            0x0210C580           {$0} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     send.ugm (1|M0)          r18      r16     null:0  0x0            0x0210C580           {A@1,$1} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     shl (1|M0)               r19.0<1>:d    r71.1<0;1,0>:d    2:w               {Compacted}
        send.ugm (8|M0)          r20      r105    null:0  0x0            0x04100B80           {$2} // wr:2+0, rd:1; load.ugm.d16u32.a64
(W)     addc (1|M0)              r21.0<1>:ud   r19.0<0;1,0>:ud   r55.5<0;1,0>:ud  {AccWrEn,I@1}
(W)     shr (1|M0)               r24.0<1>:ud   r71.1<0;1,0>:ud   30:w              
(W)     mov (1|M0)               r26.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (2|M0)               r27.0<1>:f    r4.0<1;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r28.0<2>:f    r21.0<0;1,0>:f                   {Compacted,I@3}
(W)     add3 (1|M0)              r28.1<2>:ud   r26.0<0;0>:ud     r24.0<0;0>:ud     r55.6<0>:ud      {I@1}
(W)     send.ugm (1|M0)          r29      r27     null:0  0x0            0x02108580           {A@2,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     send.ugm (1|M0)          r30      r28     null:0  0x0            0x02108580           {A@1,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        shl (8|M0)               r31.0<1>:d    r7.0<1;1,0>:d     1:w               {Compacted,$15.dst}
        shr (8|M0)               r34.0<1>:ud   r7.0<1;1,0>:ud    1:w              
        and (8|M0)               acc0.0<1>:d   r31.0<1;1,0>:d    101058054:d               {I@2}
        shr (8|M0)               r35.0<1>:ud   r7.0<1;1,0>:ud    3:w              
        and (8|M0)               acc2.0<1>:d   r34.0<1;1,0>:d    101058054:d               {I@3}
        add (8|M0)               acc0.0<1>:d   acc0.0<1;1,0>:d   2105376125:d              
        shr (8|M0)               r38.0<1>:ud   r7.0<1;1,0>:ud    5:w              
        and (8|M0)               r35.0<1>:d    r35.0<1;1,0>:d    101058054:d               {I@4}
(W)     mov (1|M0)               r36.0<2>:b    r17.0<0;1,0>:b                   {$0.dst}
(W)     mov (1|M0)               r36.1<2>:b    r17.4<0;1,0>:b                  
(W)     mov (1|M0)               r36.2<2>:b    r17.8<0;1,0>:b                  
(W)     mov (1|M0)               r36.3<2>:b    r17.12<0;1,0>:b                 
        add (8|M0)               r34.0<1>:d    acc2.0<1;1,0>:d   2105376125:d              
(W)     mov (1|M0)               r37.0<2>:b    r18.0<0;1,0>:b                   {$1.dst}
(W)     mov (1|M0)               r37.1<2>:b    r18.4<0;1,0>:b                  
(W)     mov (1|M0)               r37.2<2>:b    r18.8<0;1,0>:b                  
(W)     mov (1|M0)               r37.3<2>:b    r18.12<0;1,0>:b                 
        xor (8|M0)               acc0.0<1>:d   acc0.0<1;1,0>:d   -2139062144:d              
        shl (8|M0)               r46.0<1>:d    r8.0<1;1,0>:d     1:w               {Compacted}
(W)     mov (1|M0)               r40.0<2>:b    r17.1<0;1,0>:b                  
(W)     mov (1|M0)               r40.1<2>:b    r17.5<0;1,0>:b                  
(W)     mov (1|M0)               r40.2<2>:b    r17.9<0;1,0>:b                  
(W)     mov (1|M0)               r40.3<2>:b    r17.13<0;1,0>:b                 
(W)     mov (1|M0)               r41.0<2>:b    r18.1<0;1,0>:b                  
(W)     mov (1|M0)               r41.1<2>:b    r18.5<0;1,0>:b                  
(W)     mov (1|M0)               r41.2<2>:b    r18.9<0;1,0>:b                  
(W)     mov (1|M0)               r41.3<2>:b    r18.13<0;1,0>:b                 
        and (8|M0)               r38.0<1>:d    r38.0<1;1,0>:d    101058054:d              
        add (8|M0)               r35.0<1>:d    r35.0<1;1,0>:d    2105376125:d              
        xor (8|M0)               acc2.0<1>:d   r34.0<1;1,0>:d    -2139062144:d              
        dp4a (8|M0)              r42.0<1>:d    0:w                acc0.0<1;0>:d     r36.0<0>:d      
        dp4a (8|M0)              r43.0<1>:d    0:w                acc0.0<1;0>:d     r37.0<0>:d      
        shr (8|M0)               r54.0<1>:ud   r8.0<1;1,0>:ud    1:w              
(W)     mov (1|M0)               r48.0<2>:b    r17.2<0;1,0>:b                  
(W)     mov (1|M0)               r48.1<2>:b    r17.6<0;1,0>:b                  
(W)     mov (1|M0)               r48.2<2>:b    r17.10<0;1,0>:b                 
(W)     mov (1|M0)               r48.3<2>:b    r17.14<0;1,0>:b                 
(W)     mov (1|M0)               r49.0<2>:b    r18.2<0;1,0>:b                  
(W)     mov (1|M0)               r49.1<2>:b    r18.6<0;1,0>:b                  
(W)     mov (1|M0)               r49.2<2>:b    r18.10<0;1,0>:b                 
(W)     mov (1|M0)               r49.3<2>:b    r18.14<0;1,0>:b                 
        and (8|M0)               r46.0<1>:d    r46.0<1;1,0>:d    101058054:d              
        add (8|M0)               r38.0<1>:d    r38.0<1;1,0>:d    2105376125:d              
        xor (8|M0)               acc0.0<1>:d   r35.0<1;1,0>:d    -2139062144:d              
        dp4a (8|M0)              r50.0<1>:d    r42.0<1;0>:d      acc2.0<1;0>:d     r40.0<0>:d      
        dp4a (8|M0)              r51.0<1>:d    r43.0<1;0>:d      acc2.0<1;0>:d     r41.0<0>:d      
        shr (8|M0)               r62.0<1>:ud   r8.0<1;1,0>:ud    3:w              
(W)     mov (1|M0)               r56.0<2>:b    r17.3<0;1,0>:b                  
(W)     mov (1|M0)               r56.1<2>:b    r17.7<0;1,0>:b                  
(W)     mov (1|M0)               r56.2<2>:b    r17.11<0;1,0>:b                 
(W)     mov (1|M0)               r56.3<2>:b    r17.15<0;1,0>:b                 
(W)     mov (1|M0)               r57.0<2>:b    r18.3<0;1,0>:b                  
(W)     mov (1|M0)               r57.1<2>:b    r18.7<0;1,0>:b                  
(W)     mov (1|M0)               r57.2<2>:b    r18.11<0;1,0>:b                 
(W)     mov (1|M0)               r57.3<2>:b    r18.15<0;1,0>:b                 
        and (8|M0)               r54.0<1>:d    r54.0<1;1,0>:d    101058054:d              
        add (8|M0)               r46.0<1>:d    r46.0<1;1,0>:d    2105376125:d              
        xor (8|M0)               acc2.0<1>:d   r38.0<1;1,0>:d    -2139062144:d              
        dp4a (8|M0)              r58.0<1>:d    r50.0<1;0>:d      acc0.0<1;0>:d     r48.0<0>:d      
        dp4a (8|M0)              r59.0<1>:d    r51.0<1;0>:d      acc0.0<1;0>:d     r49.0<0>:d      
        shr (8|M0)               r70.0<1>:ud   r8.0<1;1,0>:ud    5:w              
(W)     mov (1|M0)               r64.0<2>:b    r17.16<0;1,0>:b                 
(W)     mov (1|M0)               r64.1<2>:b    r17.20<0;1,0>:b                 
(W)     mov (1|M0)               r64.2<2>:b    r17.24<0;1,0>:b                 
(W)     mov (1|M0)               r64.3<2>:b    r17.28<0;1,0>:b                 
(W)     mov (1|M0)               r65.0<2>:b    r18.16<0;1,0>:b                 
(W)     mov (1|M0)               r65.1<2>:b    r18.20<0;1,0>:b                 
(W)     mov (1|M0)               r65.2<2>:b    r18.24<0;1,0>:b                 
(W)     mov (1|M0)               r65.3<2>:b    r18.28<0;1,0>:b                 
        and (8|M0)               r62.0<1>:d    r62.0<1;1,0>:d    101058054:d              
        add (8|M0)               r54.0<1>:d    r54.0<1;1,0>:d    2105376125:d              
        xor (8|M0)               acc0.0<1>:d   r46.0<1;1,0>:d    -2139062144:d              
        dp4a (8|M0)              r66.0<1>:d    r58.0<1;0>:d      acc2.0<1;0>:d     r56.0<0>:d      
        dp4a (8|M0)              r67.0<1>:d    r59.0<1;0>:d      acc2.0<1;0>:d     r57.0<0>:d      
(W)     mov (1|M0)               r72.2<2>:b    r17.25<0;1,0>:b                 
(W)     mov (1|M0)               r72.3<2>:b    r17.29<0;1,0>:b                 
(W)     mov (1|M0)               r72.1<2>:b    r17.21<0;1,0>:b                 
(W)     mov (1|M0)               r72.0<2>:b    r17.17<0;1,0>:b                 
(W)     mov (1|M0)               r73.0<2>:b    r18.17<0;1,0>:b                 
(W)     mov (1|M0)               r73.1<2>:b    r18.21<0;1,0>:b                 
(W)     mov (1|M0)               r73.2<2>:b    r18.25<0;1,0>:b                 
(W)     mov (1|M0)               r73.3<2>:b    r18.29<0;1,0>:b                 
        and (8|M0)               r70.0<1>:d    r70.0<1;1,0>:d    101058054:d              
        add (8|M0)               r62.0<1>:d    r62.0<1;1,0>:d    2105376125:d              
        xor (8|M0)               acc2.0<1>:d   r54.0<1;1,0>:d    -2139062144:d              
        dp4a (8|M0)              r74.0<1>:d    r66.0<1;0>:d      acc0.0<1;0>:d     r64.0<0>:d      
        dp4a (8|M0)              r75.0<1>:d    r67.0<1;0>:d      acc0.0<1;0>:d     r65.0<0>:d      
(W)     mov (1|M0)               r80.1<2>:b    r17.22<0;1,0>:b                 
(W)     mov (1|M0)               r80.2<2>:b    r17.26<0;1,0>:b                 
(W)     mov (1|M0)               r80.3<2>:b    r17.30<0;1,0>:b                 
(W)     mov (1|M0)               r80.0<2>:b    r17.18<0;1,0>:b                 
(W)     mov (1|M0)               r76.0<2>:b    r18.18<0;1,0>:b                 
(W)     mov (1|M0)               r76.1<2>:b    r18.22<0;1,0>:b                 
(W)     mov (1|M0)               r76.2<2>:b    r18.26<0;1,0>:b                 
(W)     mov (1|M0)               r76.3<2>:b    r18.30<0;1,0>:b                 
        mov (8|M0)               r81.0<1>:uw   r20.0<2;1,0>:uw                  {$2.dst}
        add (8|M0)               r70.0<1>:d    r70.0<1;1,0>:d    2105376125:d              
        xor (8|M0)               acc0.0<1>:d   r62.0<1;1,0>:d    -2139062144:d              
        dp4a (8|M0)              r77.0<1>:d    r74.0<1;0>:d      acc2.0<1;0>:d     r72.0<0>:d      
        dp4a (8|M0)              r78.0<1>:d    r75.0<1;0>:d      acc2.0<1;0>:d     r73.0<0>:d      
(W)     mov (1|M0)               r88.1<2>:b    r17.23<0;1,0>:b                 
(W)     mov (1|M0)               r88.2<2>:b    r17.27<0;1,0>:b                 
(W)     mov (1|M0)               r88.3<2>:b    r17.31<0;1,0>:b                 
(W)     mov (1|M0)               r88.0<2>:b    r17.19<0;1,0>:b                 
(W)     mov (1|M0)               r84.1<2>:b    r18.23<0;1,0>:b                 
(W)     mov (1|M0)               r84.2<2>:b    r18.27<0;1,0>:b                 
(W)     mov (1|M0)               r84.3<2>:b    r18.31<0;1,0>:b                 
(W)     mov (1|M0)               r84.0<2>:b    r18.19<0;1,0>:b                 
        mov (8|M0)               r89.0<1>:f    r81.0<1;1,0>:hf                 
        xor (8|M0)               acc2.0<1>:d   r70.0<1;1,0>:d    -2139062144:d              
        dp4a (8|M0)              r85.0<1>:d    r77.0<1;0>:d      acc0.0<1;0>:d     r80.0<0>:d       {I@7}
        dp4a (8|M0)              r86.0<1>:d    r78.0<1;0>:d      acc0.0<1;0>:d     r76.0<0>:d       {I@7}
        mul (8|M0)               acc0.0<1>:f   r89.0<1;1,0>:f    0.5:f               {Compacted,A@1}
        dp4a (8|M0)              r90.0<1>:d    r85.0<1;0>:d      acc2.0<1;0>:d     r88.0<0>:d      
        dp4a (8|M0)              r91.0<1>:d    r86.0<1;0>:d      acc2.0<1;0>:d     r84.0<0>:d      
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r29.0<0;1,0>:f   {Compacted,$3.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r30.0<0;1,0>:f   {Compacted,$4.dst}
        mov (8|M0)               r93.0<1>:f    r90.0<1;1,0>:d                   {Compacted,I@2}
        mov (8|M0)               r96.0<1>:f    r91.0<1;1,0>:d                   {Compacted,I@1}
        mad (8|M0)               r104.0<1>:f   r104.0<1;0>:f     acc1.0<1;0>:f     r93.0<1>:f       {Compacted,F@2}
        mad (8|M0)               r112.0<1>:f   r112.0<1;0>:f     acc0.0<1;0>:f     r96.0<1>:f       {Compacted,F@2}
L7976:
        join (8|M0)                          L8256                                
L7992:
(W)     cmp (8|M0)    (ne)f0.1   null<1>:d     r71.5<0;1,0>:d    0:w              
(~f0.1) goto (8|M0)                          L8112                  L8112                
L8024:
        shl (8|M0)               r2.0<1>:d     r87.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r10.0<1>:ud   r87.0<1;1,0>:ud   30:w              
        addc (8|M0)              r11.0<1>:ud   r2.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r13.1<2>:ud   r12.0<1;0>:ud     r10.0<1;0>:ud     r4.7<0>:ud       {I@1}
        mov (8|M0)               r13.0<2>:d    r11.0<1;1,0>:d                  
        send.ugm (8|M0)          null     r13     r104:1  0x0            0x04000584           {A@1,$5} // wr:2+1, rd:0; store.ugm.d32.a64
L8112:
        join (8|M0)                          L8256                                
L8128:
(W)     cmp (8|M0)    (ne)f0.0   null<1>:d     r71.4<0;1,0>:d    0:w              
(~f0.0) goto (8|M0)                          L8256                  L8256                
L8160:
        shl (8|M0)               r2.0<1>:d     r87.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r10.0<1>:ud   r87.0<1;1,0>:ud   30:w              
        addc (8|M0)              r11.0<1>:ud   r2.0<1;1,0>:ud    r5.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$5.src}
        add3 (8|M0)              r13.1<2>:ud   r12.0<1;0>:ud     r10.0<1;0>:ud     r5.3<0>:ud       {I@1}
        mov (8|M0)               r13.0<2>:d    r11.0<1;1,0>:d                  
        send.ugm (8|M0)          null     r13     r112:1  0x0            0x04000584           {A@1,$6} // wr:2+1, rd:0; store.ugm.d32.a64
L8256:
        join (8|M0)                          L8272                                
L8272:
(W)     mov (8|M0)               r127.0<1>:f   r39.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L8296:
(W)     mov (16|M0)              null<1>:ud    0x791DFFBB:ud                             
(W)     mov (16|M0)              null<1>:ud    0x526979F9:ud                             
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
