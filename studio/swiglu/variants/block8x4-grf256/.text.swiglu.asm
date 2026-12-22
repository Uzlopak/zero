// As ocloc compiled it: SIMD16, 8 floats a lane, four blocks of 128 floats a subgroup, 256 registers. The last, partial block goes value by value.
L0:
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r255.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x20:ud              {I@2}
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mad (1|M0)               r255.2<1>:ud  r255.2<0;0>:ud    r255.0<0;0>:uw    0x60:uw              {I@1}
(W)     mov (8|M0)               r4.0<1>:ud    r1.0<1;1,0>:ud                  
(W)     send.dc0 (8|M0)          r1       r255    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x40:uw              {$0.src}
(W)     send.dc0 (8|M0)          r3       r255    null:0  0x0            0x021842FD           {A@1,$1} // wr:1h+0, rd:1; oword aligned block read x2
        nop                    
        nop                    
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud                              {$1.src}
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r5       r255    null:0  0x0            0x021842FD           {A@1,$2} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r240.0<1>:ud  r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($0,$2)                
(W)     addc (1|M0)              r2.0<1>:ud    r5.4<0;1,0>:ud    0x4:ud              {AccWrEn,A@1}
(W)     mov (8|M0)               r13.0<1>:w    0x76543210:v                              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$1.dst}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (8|M0)               r13.8<1>:w    r13.0<1;1,0>:w    8:w               {I@2}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r5.5<0;1,0>:ud   {I@2}
        mov (16|M0)              r15.0<1>:d    r13.0<1;1,0>:uw                  {I@2}
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:d   r7.0<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted,$3.dst}
(W)     mach (1|M0)              r241.0<1>:d   r7.0<0;1,0>:d     r5.6<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r4.3<0;1,0>:d     r240.2<0;1,0>:uw
(W)     mach (1|M0)              r9.0<1>:d     r4.3<0;1,0>:d     r240.1<0;1,0>:d 
        add (16|M0)              r11.0<1>:d    r9.0<0;1,0>:d     r1.0<1;1,0>:uw   {I@1}
        add3 (16|M0)             r242.0<1>:d   r9.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d       
        add3 (16|M0)             r15.0<1>:d    r11.0<1;0>:d      r4.0<0;0>:d       -r15.0<1>:d      {I@2}
        shl (16|M0)              r15.0<1>:d    r15.0<1;1,0>:d    5:w               {Compacted,I@1}
(W)     mov (1|M0)               r241.1<1>:d   r15.0<0;1,0>:d                   {I@1}
        add (16|M0)              r15.0<1>:d    r15.0<1;1,0>:d    512:w               {Compacted}
        cmp (16|M0)   (gt)f1.0   null<1>:d     r15.0<1;1,0>:ud   r241.0<0;1,0>:ud {I@1}
(f1.0)  goto (16|M0)                         L6288                  L6288                
L584:
(W)     shl (1|M0)               r2.0<1>:d     r241.1<0;1,0>:d   2:w               {Compacted}
(W)     shr (1|M0)               r5.7<1>:ud    r241.1<0;1,0>:ud  30:w              
(W)     addc (1|M0)              r3.0<1>:ud    r2.0<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r9.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     addc (1|M0)              r10.0<1>:ud   r2.0<0;1,0>:ud    r5.0<0;1,0>:ud   {AccWrEn}
(W)     add3 (1|M0)              r8.0<1>:ud    r7.0<0;0>:ud      r5.7<0;0>:ud      r4.7<0>:ud       {I@2}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r15.0<2>:f    r10.0<0;1,0>:f                   {Compacted,I@3}
(W)     mov (1|M0)               r9.1<2>:d     r8.0<0;1,0>:d                    {I@2}
(W)     add3 (1|M0)              r13.0<1>:ud   r11.0<0;0>:ud     r5.7<0;0>:ud      r5.1<0>:ud       {I@2}
(W)     mov (2|M0)               r12.0<1>:f    r9.0<1;1,0>:f                    {Compacted,A@2}
(W)     mov (1|M0)               r15.1<2>:d    r13.0<0;1,0>:d                   {I@1}
(W)     addc (1|M0)              r14.0<1>:ud   r12.0<0;1,0>:ud   0x80:ud              {AccWrEn,F@1}
(W)     send.ugm (1|M0)          r92      r12     null:0  0x0            0x0240E580           {$4} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (2|M0)               r20.0<1>:f    r15.0<1;1,0>:f                   {Compacted,I@2}
(W)     add (1|M0)               r16.0<1>:ud   acc0.0<0;1,0>:ud  r12.1<0;1,0>:ud 
(W)     addc (1|M0)              r17.0<1>:ud   r12.0<0;1,0>:ud   0x100:ud              {AccWrEn}
(W)     mov (1|M0)               r79.0<1>:f    r14.0<0;1,0>:f                   {Compacted,I@3}
        sync.nop                             null                             {Compacted,F@2}
(W)     send.ugm (1|M0)          r178     r20     null:0  0x0            0x0240E580           {$5} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (1|M0)               r79.1<1>:ud   r16.0<0;1,0>:ud                  {I@2}
(W)     add (1|M0)               r18.0<1>:ud   acc0.0<0;1,0>:ud  r12.1<0;1,0>:ud 
(W)     addc (1|M0)              r19.0<1>:ud   r12.0<0;1,0>:ud   0x180:ud              {AccWrEn}
(W)     mov (1|M0)               r80.0<1>:f    r17.0<0;1,0>:f                   {Compacted,I@4}
(W)     send.ugm (1|M0)          r96      r79     null:0  0x0            0x0240E580           {A@2,$6} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (1|M0)               r80.1<1>:ud   r18.0<0;1,0>:ud                  {I@2}
(W)     add (1|M0)               r21.0<1>:ud   acc0.0<0;1,0>:ud  r12.1<0;1,0>:ud 
(W)     addc (1|M0)              r22.0<1>:ud   r20.0<0;1,0>:ud   0x80:ud              {AccWrEn}
(W)     mov (1|M0)               r81.0<1>:f    r19.0<0;1,0>:f                   {Compacted,I@4}
(W)     send.ugm (1|M0)          r100     r80     null:0  0x0            0x0240E580           {A@2,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (1|M0)               r81.1<1>:ud   r21.0<0;1,0>:ud                  {I@2}
(W)     add (1|M0)               r23.0<1>:ud   acc0.0<0;1,0>:ud  r20.1<0;1,0>:ud 
(W)     addc (1|M0)              r24.0<1>:ud   r20.0<0;1,0>:ud   0x100:ud              {AccWrEn}
(W)     mov (1|M0)               r165.0<1>:f   r22.0<0;1,0>:f                   {Compacted,I@4}
(W)     send.ugm (1|M0)          r104     r81     null:0  0x0            0x0240E580           {A@2,$8} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (1|M0)               r165.1<1>:ud  r23.0<0;1,0>:ud                  {I@2}
(W)     add (1|M0)               r25.0<1>:ud   acc0.0<0;1,0>:ud  r20.1<0;1,0>:ud 
(W)     addc (1|M0)              r26.0<1>:ud   r20.0<0;1,0>:ud   0x180:ud              {AccWrEn}
(W)     mov (1|M0)               r166.0<1>:f   r24.0<0;1,0>:f                   {Compacted,I@4}
(W)     send.ugm (1|M0)          r182     r165    null:0  0x0            0x0240E580           {A@2,$9} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (1|M0)               r166.1<1>:ud  r25.0<0;1,0>:ud                  {I@2}
(W)     add (1|M0)               r27.0<1>:ud   acc0.0<0;1,0>:ud  r20.1<0;1,0>:ud 
(W)     addc (1|M0)              r28.0<1>:ud   r3.0<0;1,0>:ud    0x200:ud              {AccWrEn}
(W)     mov (1|M0)               r167.0<1>:f   r26.0<0;1,0>:f                   {Compacted,I@4}
(W)     send.ugm (1|M0)          r186     r166    null:0  0x0            0x0240E580           {A@2,$10} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (1|M0)               r167.1<1>:ud  r27.0<0;1,0>:ud                  {I@2}
(W)     mov (1|M0)               r29.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r30.0<2>:f    r28.0<0;1,0>:f                   {Compacted,I@3}
(W)     send.ugm (1|M0)          r190     r167    null:0  0x0            0x0240E580           {A@2,$11} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r30.1<2>:ud   r29.0<0;1,0>:ud   r8.0<0;1,0>:ud   {Compacted,I@1}
(W)     mov (2|M0)               r31.0<1>:f    r30.0<1;1,0>:f                   {Compacted,A@1}
(W)     addc (1|M0)              r32.0<1>:ud   r31.0<0;1,0>:ud   0x80:ud              {AccWrEn,F@1}
(W)     send.ugm (1|M0)          r108     r31     null:0  0x0            0x0240E580           {$12} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r33.0<1>:ud   acc0.0<0;1,0>:ud  r31.1<0;1,0>:ud 
(W)     addc (1|M0)              r34.0<1>:ud   r31.0<0;1,0>:ud   0x100:ud              {AccWrEn}
(W)     mov (1|M0)               r82.0<1>:f    r32.0<0;1,0>:f                   {Compacted,I@3}
(W)     mov (1|M0)               r82.1<1>:ud   r33.0<0;1,0>:ud                  {I@2}
(W)     add (1|M0)               r35.0<1>:ud   acc0.0<0;1,0>:ud  r31.1<0;1,0>:ud 
(W)     addc (1|M0)              r36.0<1>:ud   r31.0<0;1,0>:ud   0x180:ud              {AccWrEn}
(W)     mov (1|M0)               r83.0<1>:f    r34.0<0;1,0>:f                   {Compacted,I@4}
(W)     send.ugm (1|M0)          r112     r82     null:0  0x0            0x0240E580           {A@2,$13} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (1|M0)               r83.1<1>:ud   r35.0<0;1,0>:ud                  {I@2}
(W)     add (1|M0)               r37.0<1>:ud   acc0.0<0;1,0>:ud  r31.1<0;1,0>:ud 
(W)     addc (1|M0)              r38.0<1>:ud   r10.0<0;1,0>:ud   0x200:ud              {AccWrEn}
(W)     mov (1|M0)               r84.0<1>:f    r36.0<0;1,0>:f                   {Compacted,I@4}
(W)     send.ugm (1|M0)          r116     r83     null:0  0x0            0x0240E580           {A@2,$14} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (1|M0)               r84.1<1>:ud   r37.0<0;1,0>:ud                  {I@2}
(W)     mov (1|M0)               r39.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r40.0<2>:f    r38.0<0;1,0>:f                   {Compacted,I@3}
(W)     send.ugm (1|M0)          r120     r84     null:0  0x0            0x0240E580           {A@2,$15} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r40.1<2>:ud   r39.0<0;1,0>:ud   r13.0<0;1,0>:ud  {Compacted,I@1}
(W)     mov (2|M0)               r41.0<1>:f    r40.0<1;1,0>:f                   {Compacted,A@1}
(W)     addc (1|M0)              r42.0<1>:ud   r41.0<0;1,0>:ud   0x80:ud              {AccWrEn,F@1}
(W)     send.ugm (1|M0)          r194     r41     null:0  0x0            0x0240E580           {$0} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r43.0<1>:ud   acc0.0<0;1,0>:ud  r41.1<0;1,0>:ud 
(W)     addc (1|M0)              r44.0<1>:ud   r41.0<0;1,0>:ud   0x100:ud              {AccWrEn}
(W)     mov (1|M0)               r168.0<1>:f   r42.0<0;1,0>:f                   {Compacted,I@3}
        mul (16|M0)              r37.0<1>:f    r92.0<1;1,0>:f    -1.442695e+00:f               {$4.dst}
(W)     mov (1|M0)               r168.1<1>:ud  r43.0<0;1,0>:ud                  {I@2}
(W)     add (1|M0)               r45.0<1>:ud   acc0.0<0;1,0>:ud  r41.1<0;1,0>:ud 
(W)     addc (1|M0)              r46.0<1>:ud   r41.0<0;1,0>:ud   0x180:ud              {AccWrEn}
(W)     mov (1|M0)               r169.0<1>:f   r44.0<0;1,0>:f                   {Compacted,I@4}
        mul (16|M0)              r39.0<1>:f    r94.0<1;1,0>:f    -1.442695e+00:f              
(W)     mov (1|M0)               r169.1<1>:ud  r45.0<0;1,0>:ud                  {I@2}
(W)     add (1|M0)               r47.0<1>:ud   acc0.0<0;1,0>:ud  r41.1<0;1,0>:ud 
(W)     addc (1|M0)              r48.0<1>:ud   r3.0<0;1,0>:ud    0x400:ud              {AccWrEn}
(W)     mov (1|M0)               r170.0<1>:f   r46.0<0;1,0>:f                   {Compacted,I@4}
        sync.nop                             null                             {Compacted,F@5}
(W)     send.ugm (1|M0)          r198     r168    null:0  0x0            0x0240E580           {$1} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     send.ugm (1|M0)          r202     r169    null:0  0x0            0x0240E580           {A@3,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (1|M0)               r170.1<1>:ud  r47.0<0;1,0>:ud                  {I@2}
(W)     mov (1|M0)               r49.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r50.0<2>:f    r48.0<0;1,0>:f                   {Compacted,I@3}
        sync.nop                             null                             {Compacted,$0.src}
        mul (16|M0)              r41.0<1>:f    r96.0<1;1,0>:f    -1.442695e+00:f               {$6.dst}
(W)     send.ugm (1|M0)          r206     r170    null:0  0x0            0x0240E580           {A@2,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r50.1<2>:ud   r49.0<0;1,0>:ud   r8.0<0;1,0>:ud   {Compacted,I@1}
        mul (16|M0)              r43.0<1>:f    r98.0<1;1,0>:f    -1.442695e+00:f              
        mul (16|M0)              r45.0<1>:f    r100.0<1;1,0>:f   -1.442695e+00:f               {$7.dst}
(W)     mov (2|M0)               r51.0<1>:f    r50.0<1;1,0>:f                   {Compacted,A@1}
        mul (16|M0)              r47.0<1>:f    r102.0<1;1,0>:f   -1.442695e+00:f              
        mul (16|M0)              r49.0<1>:f    r104.0<1;1,0>:f   -1.442695e+00:f               {$8.dst}
(W)     addc (1|M0)              r52.0<1>:ud   r51.0<0;1,0>:ud   0x80:ud              {AccWrEn,F@3}
(W)     send.ugm (1|M0)          r124     r51     null:0  0x0            0x0240E580           {$4} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        sync.allrd                           ($1,$2)                
        math.exp (16|M0)         r168.0<1>:f   r37.0<1;1,0>:f                   {$6}
(W)     add (1|M0)               r53.0<1>:ud   acc0.0<0;1,0>:ud  r51.1<0;1,0>:ud 
(W)     addc (1|M0)              r54.0<1>:ud   r51.0<0;1,0>:ud   0x100:ud              {AccWrEn}
(W)     mov (1|M0)               r85.0<1>:f    r52.0<0;1,0>:f                   {Compacted,I@3}
        sync.nop                             null                             {Compacted,F@3}
        math.exp (16|M0)         r226.0<1>:f   r47.0<1;1,0>:f                   {$7}
(W)     add (1|M0)               r55.0<1>:ud   acc0.0<0;1,0>:ud  r51.1<0;1,0>:ud 
(W)     addc (1|M0)              r56.0<1>:ud   r51.0<0;1,0>:ud   0x180:ud              {AccWrEn}
(W)     mov (1|M0)               r85.1<1>:ud   r53.0<0;1,0>:ud                  {I@4}
(W)     mov (1|M0)               r86.0<1>:f    r54.0<0;1,0>:f                   {Compacted,I@4}
        sync.nop                             null                             {Compacted,$12.dst}
        mul (16|M0)              r53.0<1>:f    r108.0<1;1,0>:f   -1.442695e+00:f               {I@1}
(W)     add (1|M0)               r57.0<1>:ud   acc0.0<0;1,0>:ud  r51.1<0;1,0>:ud 
(W)     addc (1|M0)              r58.0<1>:ud   r10.0<0;1,0>:ud   0x400:ud              {AccWrEn}
(W)     mov (1|M0)               r86.1<1>:ud   r55.0<0;1,0>:ud                 
(W)     mov (1|M0)               r87.0<1>:f    r56.0<0;1,0>:f                   {Compacted}
        sync.nop                             null                             {Compacted,F@4}
(W)     send.ugm (1|M0)          r128     r85     null:0  0x0            0x0240E580           {$8} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (1|M0)               r87.1<1>:ud   r57.0<0;1,0>:ud                  {I@3}
(W)     mov (1|M0)               r59.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r60.0<2>:f    r58.0<0;1,0>:f                   {Compacted,I@4}
(W)     send.ugm (1|M0)          r132     r86     null:0  0x0            0x0240E580           {A@3,$12} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        mul (16|M0)              r51.0<1>:f    r106.0<1;1,0>:f   -1.442695e+00:f               {$4.src}
(W)     add (1|M0)               r60.1<2>:ud   r59.0<0;1,0>:ud   r13.0<0;1,0>:ud  {Compacted,I@1}
        sync.nop                             null                             {Compacted,F@3}
(W)     send.ugm (1|M0)          r136     r87     null:0  0x0            0x0240E580           {$5} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        mul (16|M0)              r55.0<1>:f    r110.0<1;1,0>:f   -1.442695e+00:f              
        mul (16|M0)              r57.0<1>:f    r112.0<1;1,0>:f   -1.442695e+00:f               {$13.dst}
(W)     mov (2|M0)               r61.0<1>:f    r60.0<1;1,0>:f                   {Compacted,A@1}
        mul (16|M0)              r59.0<1>:f    r114.0<1;1,0>:f   -1.442695e+00:f              
        math.exp (16|M0)         r228.0<1>:f   r49.0<1;1,0>:f                   {$13}
(W)     addc (1|M0)              r62.0<1>:ud   r61.0<0;1,0>:ud   0x80:ud              {AccWrEn,F@2}
(W)     send.ugm (1|M0)          r210     r61     null:0  0x0            0x0240E580           {$9} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        math.exp (16|M0)         r232.0<1>:f   r53.0<1;1,0>:f                   {$10}
(W)     add (1|M0)               r63.0<1>:ud   acc0.0<0;1,0>:ud  r61.1<0;1,0>:ud 
(W)     addc (1|M0)              r64.0<1>:ud   r61.0<0;1,0>:ud   0x100:ud              {AccWrEn}
(W)     mov (1|M0)               r171.0<1>:f   r62.0<0;1,0>:f                   {Compacted,I@3}
        math.exp (16|M0)         r230.0<1>:f   r51.0<1;1,0>:f                   {$11}
(W)     add (1|M0)               r65.0<1>:ud   acc0.0<0;1,0>:ud  r61.1<0;1,0>:ud 
(W)     addc (1|M0)              r66.0<1>:ud   r61.0<0;1,0>:ud   0x180:ud              {AccWrEn}
(W)     mov (1|M0)               r171.1<1>:ud  r63.0<0;1,0>:ud                  {I@4}
(W)     mov (1|M0)               r172.0<1>:f   r64.0<0;1,0>:f                   {Compacted,I@4}
        sync.nop                             null                             {Compacted,$14.dst}
        mul (16|M0)              r63.0<1>:f    r118.0<1;1,0>:f   -1.442695e+00:f               {I@1}
(W)     add (1|M0)               r67.0<1>:ud   acc0.0<0;1,0>:ud  r61.1<0;1,0>:ud 
(W)     addc (1|M0)              r68.0<1>:ud   r3.0<0;1,0>:ud    0x600:ud              {AccWrEn}
(W)     mov (1|M0)               r172.1<1>:ud  r65.0<0;1,0>:ud                 
(W)     mov (1|M0)               r173.0<1>:f   r66.0<0;1,0>:f                   {Compacted}
        sync.nop                             null                             {Compacted,F@4}
(W)     send.ugm (1|M0)          r214     r171    null:0  0x0            0x0240E580           {$14} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (1|M0)               r173.1<1>:ud  r67.0<0;1,0>:ud                  {I@3}
(W)     mov (1|M0)               r69.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r70.0<2>:f    r68.0<0;1,0>:f                   {Compacted,I@4}
(W)     send.ugm (1|M0)          r218     r172    null:0  0x0            0x0240E580           {A@3,$15} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        mul (16|M0)              r61.0<1>:f    r116.0<1;1,0>:f   -1.442695e+00:f               {$9.src}
(W)     add (1|M0)               r70.1<2>:ud   r69.0<0;1,0>:ud   r8.0<0;1,0>:ud   {Compacted,I@1}
        sync.nop                             null                             {Compacted,F@3}
(W)     send.ugm (1|M0)          r222     r173    null:0  0x0            0x0240E580           {$0} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        mul (16|M0)              r67.0<1>:f    r122.0<1;1,0>:f   -1.442695e+00:f               {$15.dst}
        mul (16|M0)              r65.0<1>:f    r120.0<1;1,0>:f   -1.442695e+00:f              
(W)     mov (2|M0)               r71.0<1>:f    r70.0<1;1,0>:f                   {Compacted,A@1}
        sync.allrd                           ($3,$14)                
        math.exp (16|M0)         r170.0<1>:f   r39.0<1;1,0>:f                   {$1}
(W)     addc (1|M0)              r72.0<1>:ud   r71.0<0;1,0>:ud   0x80:ud              {AccWrEn,F@1}
(W)     send.ugm (1|M0)          r140     r71     null:0  0x0            0x0240E580           {$2} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        mul (16|M0)              r69.0<1>:f    r124.0<1;1,0>:f   -1.442695e+00:f               {$4.dst}
        sync.allrd                           ($0,$15)                
        math.exp (16|M0)         r172.0<1>:f   r41.0<1;1,0>:f                   {$4}
(W)     add (1|M0)               r73.0<1>:ud   acc0.0<0;1,0>:ud  r71.1<0;1,0>:ud 
(W)     addc (1|M0)              r74.0<1>:ud   r71.0<0;1,0>:ud   0x100:ud              {AccWrEn}
(W)     mov (1|M0)               r88.0<1>:f    r72.0<0;1,0>:f                   {Compacted,I@3}
        math.exp (16|M0)         r234.0<1>:f   r55.0<1;1,0>:f                   {$3}
(W)     add (1|M0)               r75.0<1>:ud   acc0.0<0;1,0>:ud  r71.1<0;1,0>:ud 
(W)     addc (1|M0)              r76.0<1>:ud   r71.0<0;1,0>:ud   0x180:ud              {AccWrEn}
(W)     mov (1|M0)               r88.1<1>:ud   r73.0<0;1,0>:ud                  {I@4}
(W)     mov (1|M0)               r89.0<1>:f    r74.0<0;1,0>:f                   {Compacted,I@4}
        sync.nop                             null                             {Compacted,$8.dst}
        mul (16|M0)              r73.0<1>:f    r128.0<1;1,0>:f   -1.442695e+00:f               {I@1}
(W)     add (1|M0)               r77.0<1>:ud   acc0.0<0;1,0>:ud  r71.1<0;1,0>:ud 
(W)     addc (1|M0)              r78.0<1>:ud   r10.0<0;1,0>:ud   0x600:ud              {AccWrEn}
(W)     mov (1|M0)               r89.1<1>:ud   r75.0<0;1,0>:ud                 
(W)     mov (1|M0)               r90.0<1>:f    r76.0<0;1,0>:f                   {Compacted}
        sync.nop                             null                             {Compacted,F@4}
(W)     send.ugm (1|M0)          r144     r88     null:0  0x0            0x0240E580           {$8} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (1|M0)               r90.1<1>:ud   r77.0<0;1,0>:ud                  {I@3}
(W)     mov (1|M0)               r91.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r156.0<2>:f   r78.0<0;1,0>:f                   {Compacted,I@4}
(W)     send.ugm (1|M0)          r148     r89     null:0  0x0            0x0240E580           {A@3,$6} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        mul (16|M0)              r71.0<1>:f    r126.0<1;1,0>:f   -1.442695e+00:f               {$2.src}
(W)     add (1|M0)               r156.1<2>:ud  r91.0<0;1,0>:ud   r13.0<0;1,0>:ud  {Compacted,I@1}
        sync.nop                             null                             {Compacted,F@3}
(W)     send.ugm (1|M0)          r152     r90     null:0  0x0            0x0240E580           {$7} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        mul (16|M0)              r79.0<1>:f    r134.0<1;1,0>:f   -1.442695e+00:f               {$12.dst}
        mul (16|M0)              r81.0<1>:f    r136.0<1;1,0>:f   -1.442695e+00:f               {$5.dst}
(W)     mov (2|M0)               r157.0<1>:f   r156.0<1;1,0>:f                  {Compacted,A@1}
        mul (16|M0)              r83.0<1>:f    r138.0<1;1,0>:f   -1.442695e+00:f              
        mul (16|M0)              r75.0<1>:f    r130.0<1;1,0>:f   -1.442695e+00:f              
(W)     addc (1|M0)              r158.0<1>:ud  r157.0<0;1,0>:ud  0x80:ud              {AccWrEn,F@3}
(W)     send.ugm (1|M0)          r6       r157    null:0  0x0            0x0240E580           {$12} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        mul (16|M0)              r77.0<1>:f    r132.0<1;1,0>:f   -1.442695e+00:f              
        math.exp (16|M0)         r236.0<1>:f   r57.0<1;1,0>:f                   {$5}
(W)     add (1|M0)               r159.0<1>:ud  acc0.0<0;1,0>:ud  r157.1<0;1,0>:ud
(W)     addc (1|M0)              r160.0<1>:ud  r157.0<0;1,0>:ud  0x100:ud              {AccWrEn}
(W)     mov (1|M0)               r174.0<1>:f   r158.0<0;1,0>:f                  {Compacted,I@3}
        math.exp (16|M0)         r238.0<1>:f   r59.0<1;1,0>:f                   {$13}
(W)     add (1|M0)               r161.0<1>:ud  acc0.0<0;1,0>:ud  r157.1<0;1,0>:ud
(W)     addc (1|M0)              r162.0<1>:ud  r157.0<0;1,0>:ud  0x180:ud              {AccWrEn}
(W)     mov (1|M0)               r174.1<1>:ud  r159.0<0;1,0>:ud                 {I@4}
(W)     mov (1|M0)               r175.0<1>:f   r160.0<0;1,0>:f                  {Compacted,I@4}
        math.exp (16|M0)         r37.0<1>:f    r67.0<1;1,0>:f                   {$9}
(W)     add (1|M0)               r163.0<1>:ud  acc0.0<0;1,0>:ud  r157.1<0;1,0>:ud
(W)     addc (1|M0)              r164.0<1>:ud  r2.0<0;1,0>:ud    r5.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r175.1<1>:ud  r161.0<0;1,0>:ud                 {I@5}
(W)     mov (1|M0)               r176.0<1>:f   r162.0<0;1,0>:f                  {Compacted,I@5}
(W)     send.ugm (1|M0)          r10      r174    null:0  0x0            0x0240E580           {A@3,$10} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (1|M0)               r176.1<1>:ud  r163.0<0;1,0>:ud                 {I@3}
(W)     mov (1|M0)               r177.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     send.ugm (1|M0)          r14      r175    null:0  0x0            0x0240E580           {A@2,$11} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (1|M0)               r23.0<2>:f    r164.0<0;1,0>:f                  {Compacted}
        sync.allrd                           ($10,$11)                
        math.exp (16|M0)         r174.0<1>:f   r43.0<1;1,0>:f                   {$14}
(W)     add3 (1|M0)              r22.0<1>:ud   r177.0<0;0>:ud    r5.7<0;0>:ud      r5.3<0>:ud       {I@1}
        sync.nop                             null                             {Compacted,F@2}
        sync.nop                             null                             {Compacted,$5.src}
(W)     send.ugm (1|M0)          r18      r176    null:0  0x0            0x0240E580           {$15} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        mul (16|M0)              r85.0<1>:f    r140.0<1;1,0>:f   -1.442695e+00:f               {$2.dst}
        mul (16|M0)              r87.0<1>:f    r142.0<1;1,0>:f   -1.442695e+00:f               {$8.src}
(W)     mov (1|M0)               r23.1<2>:d    r22.0<0;1,0>:d                   {I@1}
        sync.nop                             null                             {Compacted,$15.src}
        math.exp (16|M0)         r176.0<1>:f   r45.0<1;1,0>:f                   {$0}
(W)     mov (2|M0)               r24.0<1>:f    r23.0<1;1,0>:f                   {Compacted,A@1}
        math.exp (16|M0)         r39.0<1>:f    r69.0<1;1,0>:f                   {$1}
(W)     addc (1|M0)              r25.0<1>:ud   r24.0<0;1,0>:ud   0x100:ud              {AccWrEn,F@1}
        math.exp (16|M0)         r41.0<1>:f    r71.0<1;1,0>:f                   {$2}
(W)     add (1|M0)               r26.0<1>:ud   acc0.0<0;1,0>:ud  r24.1<0;1,0>:ud 
(W)     addc (1|M0)              r27.0<1>:ud   r164.0<0;1,0>:ud  0x200:ud              {AccWrEn}
        sync.allrd                           ($6,$7)                
        mul (16|M0)              r89.0<1>:f    r144.0<1;1,0>:f   -1.442695e+00:f               {$8.dst}
        mul (16|M0)              r156.0<1>:f   r146.0<1;1,0>:f   -1.442695e+00:f               {$12.src}
(W)     mov (1|M0)               r28.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r29.0<2>:f    r27.0<0;1,0>:f                   {Compacted,I@2}
        mul (16|M0)              r158.0<1>:f   r148.0<1;1,0>:f   -1.442695e+00:f               {$6.dst}
        mul (16|M0)              r162.0<1>:f   r152.0<1;1,0>:f   -1.442695e+00:f               {$7.dst}
(W)     add (1|M0)               r29.1<2>:ud   r28.0<0;1,0>:ud   r22.0<0;1,0>:ud  {Compacted,I@1}
        mul (16|M0)              r165.0<1>:f   r154.0<1;1,0>:f   -1.442695e+00:f               {$9.src}
        math.exp (16|M0)         r2.0<1>:f     r61.0<1;1,0>:f                   {$8}
(W)     mov (2|M0)               r30.0<1>:f    r29.0<1;1,0>:f                   {Compacted,A@1}
        mul (16|M0)              r160.0<1>:f   r150.0<1;1,0>:f   -1.442695e+00:f              
        math.exp (16|M0)         r27.0<1>:f    r63.0<1;1,0>:f                   {$4}
(W)     addc (1|M0)              r31.0<1>:ud   r30.0<0;1,0>:ud   0x100:ud              {AccWrEn,F@2}
        math.exp (16|M0)         r49.0<1>:f    r79.0<1;1,0>:f                   {$3}
(W)     add (1|M0)               r32.0<1>:ud   acc0.0<0;1,0>:ud  r30.1<0;1,0>:ud 
(W)     addc (1|M0)              r33.0<1>:ud   r164.0<0;1,0>:ud  0x400:ud              {AccWrEn}
        math.exp (16|M0)         r51.0<1>:f    r81.0<1;1,0>:f                   {$6}
(W)     mov (1|M0)               r34.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r35.0<2>:f    r33.0<0;1,0>:f                   {Compacted,I@2}
        math.exp (16|M0)         r53.0<1>:f    r83.0<1;1,0>:f                   {$7}
(W)     add (1|M0)               r35.1<2>:ud   r34.0<0;1,0>:ud   r22.0<0;1,0>:ud  {Compacted,I@1}
        sync.nop                             null                             {Compacted,A@1}
        math.exp (16|M0)         r33.0<1>:f    r65.0<1;1,0>:f                   {$12}
(W)     mov (2|M0)               r36.0<1>:f    r35.0<1;1,0>:f                   {Compacted}
        math.exp (16|M0)         r47.0<1>:f    r77.0<1;1,0>:f                   {$5}
(W)     addc (1|M0)              r167.0<1>:ud  r36.0<0;1,0>:ud   0x100:ud              {AccWrEn,F@1}
        math.exp (16|M0)         r43.0<1>:f    r73.0<1;1,0>:f                   {$13}
        math.exp (16|M0)         r45.0<1>:f    r75.0<1;1,0>:f                   {$9}
        math.exp (16|M0)         r55.0<1>:f    r85.0<1;1,0>:f                   {$14}
        math.exp (16|M0)         r57.0<1>:f    r87.0<1;1,0>:f                   {$0}
        math.exp (16|M0)         r59.0<1>:f    r89.0<1;1,0>:f                   {$1}
        math.exp (16|M0)         r67.0<1>:f    r162.0<1;1,0>:f                  {$2}
        math.exp (16|M0)         r69.0<1>:f    r165.0<1;1,0>:f                  {$8}
(W)     add (1|M0)               r71.0<1>:ud   acc0.0<0;1,0>:ud  r36.1<0;1,0>:ud  {$2.src}
        math.exp (16|M0)         r61.0<1>:f    r156.0<1;1,0>:f                  {$10}
(W)     addc (1|M0)              r72.0<1>:ud   r164.0<0;1,0>:ud  0x600:ud              {AccWrEn}
        math.exp (16|M0)         r63.0<1>:f    r158.0<1;1,0>:f                  {$4}
        sync.allrd                           ($3,$6)                
        add (16|M0)              r80.0<1>:f    r174.0<1;1,0>:f   1.0:f               {Compacted,$14.dst}
        math.exp (16|M0)         r65.0<1>:f    r160.0<1;1,0>:f                  {$11}
        sync.nop                             null                             {Compacted,$7.src}
        add (16|M0)              r82.0<1>:f    r176.0<1;1,0>:f   1.0:f               {Compacted,$0.dst}
        sync.nop                             null                             {Compacted,$5.src}
        add (16|M0)              r78.0<1>:f    r172.0<1;1,0>:f   1.0:f               {Compacted,$4.dst}
        sync.allrd                           ($9,$13)                
        add (16|M0)              r74.0<1>:f    r168.0<1;1,0>:f   1.0:f               {Compacted,$6.dst}
        add (16|M0)              r76.0<1>:f    r170.0<1;1,0>:f   1.0:f               {Compacted,$1.dst}
        sync.nop                             null                             {Compacted,$14.src}
        add (16|M0)              r84.0<1>:f    r226.0<1;1,0>:f   1.0:f               {Compacted,$7.dst}
        sync.nop                             null                             {Compacted,$0.src}
        add (16|M0)              r86.0<1>:f    r228.0<1;1,0>:f   1.0:f               {Compacted,$13.dst}
        sync.nop                             null                             {Compacted,$1.src}
        add (16|M0)              r88.0<1>:f    r230.0<1;1,0>:f   1.0:f               {Compacted,$11.dst}
        add (16|M0)              r90.0<1>:f    r232.0<1;1,0>:f   1.0:f               {Compacted,$10.dst}
        sync.nop                             null                             {Compacted,$2.src}
        add (16|M0)              r162.0<1>:f   r2.0<1;1,0>:f     1.0:f               {Compacted,$8.dst}
        sync.nop                             null                             {Compacted,$10.src}
        add (16|M0)              r156.0<1>:f   r234.0<1;1,0>:f   1.0:f               {Compacted,$3.dst}
(W)     mov (1|M0)               r73.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$4.dst}
        sync.nop                             null                             {Compacted,$8.src}
        add (16|M0)              r164.0<1>:f   r27.0<1;1,0>:f    1.0:f               {Compacted,I@2}
        add (16|M0)              r158.0<1>:f   r236.0<1;1,0>:f   1.0:f               {Compacted,$5.dst}
        sync.nop                             null                             {Compacted,$11.src}
        add (16|M0)              r160.0<1>:f   r238.0<1;1,0>:f   1.0:f               {Compacted,$13.dst}
        add (16|M0)              r174.0<1>:f   r41.0<1;1,0>:f    1.0:f               {Compacted,$2.dst}
        add (16|M0)              r176.0<1>:f   r43.0<1;1,0>:f    1.0:f               {Compacted,$13.dst}
        add (16|M0)              r172.0<1>:f   r39.0<1;1,0>:f    1.0:f               {Compacted,$1.dst}
        add (16|M0)              r168.0<1>:f   r33.0<1;1,0>:f    1.0:f               {Compacted,$12.dst}
        add (16|M0)              r170.0<1>:f   r37.0<1;1,0>:f    1.0:f               {Compacted,$9.dst}
        add (16|M0)              r226.0<1>:f   r45.0<1;1,0>:f    1.0:f               {Compacted,$9.dst}
        add (16|M0)              r228.0<1>:f   r47.0<1;1,0>:f    1.0:f               {Compacted,$5.dst}
        add (16|M0)              r230.0<1>:f   r49.0<1;1,0>:f    1.0:f               {Compacted,$3.dst}
        add (16|M0)              r232.0<1>:f   r51.0<1;1,0>:f    1.0:f               {Compacted,$6.dst}
        add (16|M0)              r234.0<1>:f   r53.0<1;1,0>:f    1.0:f               {Compacted,$7.dst}
        add (16|M0)              r2.0<1>:f     r59.0<1;1,0>:f    1.0:f               {Compacted,$1.dst}
        add (16|M0)              r236.0<1>:f   r55.0<1;1,0>:f    1.0:f               {Compacted,$14.dst}
        add (16|M0)              r238.0<1>:f   r57.0<1;1,0>:f    1.0:f               {Compacted,$0.dst}
        sync.nop                             null                             {Compacted,F@7}
        math.inv (16|M0)         r44.0<1>:f    r74.0<1;1,0>:f                   {$13}
        sync.nop                             null                             {Compacted,F@7}
        math.inv (16|M0)         r46.0<1>:f    r76.0<1;1,0>:f                   {$6}
        sync.nop                             null                             {Compacted,F@6}
        math.inv (16|M0)         r48.0<1>:f    r78.0<1;1,0>:f                   {$7}
        add (16|M0)              r27.0<1>:f    r61.0<1;1,0>:f    1.0:f               {Compacted,$10.dst}
        sync.nop                             null                             {Compacted,F@6}
        math.inv (16|M0)         r50.0<1>:f    r80.0<1;1,0>:f                   {$15}
        add (16|M0)              r41.0<1>:f    r69.0<1;1,0>:f    1.0:f               {Compacted,$8.dst}
        sync.nop                             null                             {Compacted,F@6}
        math.inv (16|M0)         r52.0<1>:f    r82.0<1;1,0>:f                   {$8}
        add (16|M0)              r39.0<1>:f    r67.0<1;1,0>:f    1.0:f               {Compacted,$2.dst}
        add (16|M0)              r33.0<1>:f    r63.0<1;1,0>:f    1.0:f               {Compacted}
        sync.nop                             null                             {Compacted,F@6}
        math.inv (16|M0)         r54.0<1>:f    r84.0<1;1,0>:f                   {$4}
(W)     add (1|M0)               r43.1<2>:ud   r73.0<0;1,0>:ud   r22.0<0;1,0>:ud  {Compacted,I@1}
        sync.nop                             null                             {Compacted,F@5}
        math.inv (16|M0)         r56.0<1>:f    r86.0<1;1,0>:f                   {$3}
(W)     mov (1|M0)               r43.0<2>:f    r72.0<0;1,0>:f                   {Compacted}
        math.inv (16|M0)         r58.0<1>:f    r88.0<1;1,0>:f                   {$12}
        add (16|M0)              r37.0<1>:f    r65.0<1;1,0>:f    1.0:f               {Compacted,$11.dst}
        sync.nop                             null                             {Compacted,F@6}
        math.inv (16|M0)         r60.0<1>:f    r90.0<1;1,0>:f                   {$5}
        sync.nop                             null                             {Compacted,F@4}
        math.inv (16|M0)         r68.0<1>:f    r162.0<1;1,0>:f                  {$9}
        sync.nop                             null                             {Compacted,F@3}
        math.inv (16|M0)         r62.0<1>:f    r156.0<1;1,0>:f                  {$14}
        sync.nop                             null                             {Compacted,A@1}
        math.inv (16|M0)         r72.0<1>:f    r164.0<1;1,0>:f                  {$0}
        sync.nop                             null                             {Compacted,F@1}
        math.inv (16|M0)         r64.0<1>:f    r158.0<1;1,0>:f                  {$1}
        math.inv (16|M0)         r66.0<1>:f    r160.0<1;1,0>:f                  {$2}
        math.inv (16|M0)         r74.0<1>:f    r168.0<1;1,0>:f                  {$10}
        math.inv (16|M0)         r76.0<1>:f    r170.0<1;1,0>:f                  {$11}
        math.inv (16|M0)         r78.0<1>:f    r172.0<1;1,0>:f                  {$13}
        math.inv (16|M0)         r80.0<1>:f    r174.0<1;1,0>:f                  {$6}
        math.inv (16|M0)         r82.0<1>:f    r176.0<1;1,0>:f                  {$7}
        math.inv (16|M0)         r84.0<1>:f    r226.0<1;1,0>:f                  {$15}
        math.inv (16|M0)         r86.0<1>:f    r228.0<1;1,0>:f                  {$8}
        math.inv (16|M0)         r88.0<1>:f    r230.0<1;1,0>:f                  {$4}
        math.inv (16|M0)         r90.0<1>:f    r232.0<1;1,0>:f                  {$3}
        math.inv (16|M0)         r162.0<1>:f   r2.0<1;1,0>:f                    {$5}
        math.inv (16|M0)         r156.0<1>:f   r234.0<1;1,0>:f                  {$12}
        math.inv (16|M0)         r164.0<1>:f   r27.0<1;1,0>:f                   {$9}
        math.inv (16|M0)         r158.0<1>:f   r236.0<1;1,0>:f                  {$14}
        math.inv (16|M0)         r160.0<1>:f   r238.0<1;1,0>:f                  {$0}
        math.inv (16|M0)         r168.0<1>:f   r33.0<1;1,0>:f                   {$1}
        math.inv (16|M0)         r170.0<1>:f   r37.0<1;1,0>:f                   {$2}
(W)     mov (2|M0)               r176.0<1>:f   r43.0<1;1,0>:f                   {Compacted,$7.src}
        math.inv (16|M0)         r172.0<1>:f   r39.0<1;1,0>:f                   {$11}
        sync.nop                             null                             {Compacted,$15.src}
        mul (16|M0)              r226.0<1>:f   r92.0<1;1,0>:f    r44.0<1;1,0>:f   {Compacted,$13.dst}
        math.inv (16|M0)         r174.0<1>:f   r41.0<1;1,0>:f                   {$10}
        sync.nop                             null                             {Compacted,$8.src}
        mul (16|M0)              r228.0<1>:f   r94.0<1;1,0>:f    r46.0<1;1,0>:f   {Compacted,$6.dst}
        mul (16|M0)              acc4.0<1>:f   r96.0<1;1,0>:f    r48.0<1;1,0>:f   {Compacted,$7.dst}
        mul (16|M0)              acc6.0<1>:f   r98.0<1;1,0>:f    r50.0<1;1,0>:f   {Compacted,$15.dst}
        sync.nop                             null                             {Compacted,$5.src}
        mul (16|M0)              r2.0<1>:f     r106.0<1;1,0>:f   r58.0<1;1,0>:f   {Compacted,$12.dst}
        sync.nop                             null                             {Compacted,$12.src}
        mul (16|M0)              r234.0<1>:f   r100.0<1;1,0>:f   r52.0<1;1,0>:f   {Compacted,$8.dst}
        sync.nop                             null                             {Compacted,$14.src}
        mul (16|M0)              r236.0<1>:f   r102.0<1;1,0>:f   r54.0<1;1,0>:f   {Compacted,$4.dst}
        mul (16|M0)              acc2.0<1>:f   r104.0<1;1,0>:f   r56.0<1;1,0>:f   {Compacted,$3.dst}
        mul (16|M0)              r22.0<1>:f    r108.0<1;1,0>:f   r60.0<1;1,0>:f   {Compacted,$5.dst}
        sync.nop                             null                             {Compacted,$9.src}
        mul (16|M0)              r27.0<1>:f    r110.0<1;1,0>:f   r62.0<1;1,0>:f   {Compacted,$14.dst}
        mul (16|M0)              r33.0<1>:f    r112.0<1;1,0>:f   r64.0<1;1,0>:f   {Compacted,$1.dst}
        mul (16|M0)              r37.0<1>:f    r114.0<1;1,0>:f   r66.0<1;1,0>:f   {Compacted,$2.dst}
(W)     addc (1|M0)              r177.0<1>:ud  r176.0<0;1,0>:ud  0x100:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,$11.src}
        mul (16|M0)              r39.0<1>:f    r116.0<1;1,0>:f   r68.0<1;1,0>:f   {Compacted,$9.dst}
        mul (16|M0)              r43.0<1>:f    r120.0<1;1,0>:f   r74.0<1;1,0>:f   {Compacted,$10.dst}
        sync.nop                             null                             {Compacted,$10.src}
        mul (16|M0)              r41.0<1>:f    r118.0<1;1,0>:f   r72.0<1;1,0>:f   {Compacted,$0.dst}
        mul (16|M0)              r45.0<1>:f    r122.0<1;1,0>:f   r76.0<1;1,0>:f   {Compacted,$11.dst}
        mul (16|M0)              r47.0<1>:f    r124.0<1;1,0>:f   r78.0<1;1,0>:f   {Compacted,$13.dst}
        mul (16|M0)              r49.0<1>:f    r126.0<1;1,0>:f   r80.0<1;1,0>:f   {Compacted,$6.dst}
        mul (16|M0)              r51.0<1>:f    r128.0<1;1,0>:f   r82.0<1;1,0>:f   {Compacted,$7.dst}
        mul (16|M0)              r53.0<1>:f    r130.0<1;1,0>:f   r84.0<1;1,0>:f   {Compacted,$15.dst}
        mul (16|M0)              r55.0<1>:f    r132.0<1;1,0>:f   r86.0<1;1,0>:f   {Compacted,$8.dst}
        mul (16|M0)              r57.0<1>:f    r134.0<1;1,0>:f   r88.0<1;1,0>:f   {Compacted,$4.dst}
        mul (16|M0)              r59.0<1>:f    r136.0<1;1,0>:f   r90.0<1;1,0>:f   {Compacted,$3.dst}
        mul (16|M0)              r61.0<1>:f    r138.0<1;1,0>:f   r156.0<1;1,0>:f  {Compacted,$12.dst}
        mul (16|M0)              r67.0<1>:f    r144.0<1;1,0>:f   r162.0<1;1,0>:f  {Compacted,$5.dst}
        mul (16|M0)              r81.0<1>:f    r226.0<1;1,0>:f   r178.0<1;1,0>:f  {Compacted,$5.dst}
        mul (16|M0)              r83.0<1>:f    r228.0<1;1,0>:f   r180.0<1;1,0>:f  {Compacted}
        mul (16|M0)              r85.0<1>:f    acc4.0<1;1,0>:f   r182.0<1;1,0>:f  {Compacted,$9.dst}
        mul (16|M0)              r87.0<1>:f    acc6.0<1;1,0>:f   r184.0<1;1,0>:f  {Compacted}
        mul (16|M0)              r95.0<1>:f    r2.0<1;1,0>:f     r192.0<1;1,0>:f  {Compacted,$11.dst}
        mul (16|M0)              r93.0<1>:f    acc2.0<1;1,0>:f   r190.0<1;1,0>:f  {Compacted}
        mul (16|M0)              r63.0<1>:f    r140.0<1;1,0>:f   r158.0<1;1,0>:f  {Compacted,$14.dst}
        mul (16|M0)              r65.0<1>:f    r142.0<1;1,0>:f   r160.0<1;1,0>:f  {Compacted,$0.dst}
        mul (16|M0)              r69.0<1>:f    r146.0<1;1,0>:f   r164.0<1;1,0>:f  {Compacted,$9.dst}
        mul (16|M0)              r89.0<1>:f    r234.0<1;1,0>:f   r186.0<1;1,0>:f  {Compacted,$10.dst}
        mul (16|M0)              r91.0<1>:f    r236.0<1;1,0>:f   r188.0<1;1,0>:f  {Compacted}
(W)     mov (1|M0)               r145.1<1>:ud  r26.0<0;1,0>:ud                 
(W)     mov (1|M0)               r145.0<1>:f   r25.0<0;1,0>:f                   {Compacted}
        mul (16|M0)              r97.0<1>:f    r22.0<1;1,0>:f    r194.0<1;1,0>:f  {Compacted,$0.dst}
        mul (16|M0)              r99.0<1>:f    r27.0<1;1,0>:f    r196.0<1;1,0>:f  {Compacted}
        mul (16|M0)              r101.0<1>:f   r33.0<1;1,0>:f    r198.0<1;1,0>:f  {Compacted,$1.dst}
        mul (16|M0)              r103.0<1>:f   r37.0<1;1,0>:f    r200.0<1;1,0>:f  {Compacted}
        mul (16|M0)              acc2.0<1>:f   r150.0<1;1,0>:f   r170.0<1;1,0>:f  {Compacted,$2.dst}
        mul (16|M0)              acc4.0<1>:f   r148.0<1;1,0>:f   r168.0<1;1,0>:f  {Compacted,$1.dst}
        mul (16|M0)              acc6.0<1>:f   r152.0<1;1,0>:f   r172.0<1;1,0>:f  {Compacted,$11.dst}
        mul (16|M0)              r78.0<1>:f    r154.0<1;1,0>:f   r174.0<1;1,0>:f  {Compacted,$10.dst}
(W)     add (1|M0)               r80.0<1>:ud   acc0.0<0;1,0>:ud  r176.1<0;1,0>:ud
        mul (16|M0)              r105.0<1>:f   r39.0<1;1,0>:f    r202.0<1;1,0>:f  {Compacted,$2.dst}
        mul (16|M0)              r109.0<1>:f   r43.0<1;1,0>:f    r206.0<1;1,0>:f  {Compacted,$3.dst}
        mul (16|M0)              r107.0<1>:f   r41.0<1;1,0>:f    r204.0<1;1,0>:f  {Compacted}
        mul (16|M0)              r111.0<1>:f   r45.0<1;1,0>:f    r208.0<1;1,0>:f  {Compacted}
(W)     mov (1|M0)               r146.1<1>:ud  r32.0<0;1,0>:ud                 
(W)     mov (1|M0)               r146.0<1>:f   r31.0<0;1,0>:f                   {Compacted}
        mul (16|M0)              r113.0<1>:f   r47.0<1;1,0>:f    r210.0<1;1,0>:f  {Compacted,$9.dst}
        mul (16|M0)              r115.0<1>:f   r49.0<1;1,0>:f    r212.0<1;1,0>:f  {Compacted}
        mul (16|M0)              r117.0<1>:f   r51.0<1;1,0>:f    r214.0<1;1,0>:f  {Compacted,$14.dst}
        mul (16|M0)              r119.0<1>:f   r53.0<1;1,0>:f    r216.0<1;1,0>:f  {Compacted}
(W)     send.ugm (1|M0)          null     r24     r81:8   0x0            0x0200E784           {$13} // wr:1+8, rd:0; store.ugm.d64x32t.a64
        mul (16|M0)              r121.0<1>:f   r55.0<1;1,0>:f    r218.0<1;1,0>:f  {Compacted,$15.dst}
        mul (16|M0)              r123.0<1>:f   r57.0<1;1,0>:f    r220.0<1;1,0>:f  {Compacted}
        mul (16|M0)              r125.0<1>:f   r59.0<1;1,0>:f    r222.0<1;1,0>:f  {Compacted,$0.dst}
        mul (16|M0)              r127.0<1>:f   r61.0<1;1,0>:f    r224.0<1;1,0>:f  {Compacted}
(W)     mov (1|M0)               r147.1<1>:ud  r71.0<0;1,0>:ud                 
(W)     mov (1|M0)               r147.0<1>:f   r167.0<0;1,0>:f                  {Compacted}
        sync.nop                             null                             {Compacted,I@4}
(W)     send.ugm (1|M0)          null     r145    r89:8   0x0            0x0200E784           {$14} // wr:1+8, rd:0; store.ugm.d64x32t.a64
        mul (16|M0)              r133.0<1>:f   r67.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,$10.dst}
        mul (16|M0)              r129.0<1>:f   r63.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted,$12.dst}
        mul (16|M0)              r131.0<1>:f   r65.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted}
        mul (16|M0)              r135.0<1>:f   r69.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted}
(W)     send.ugm (1|M0)          null     r30     r97:8   0x0            0x0200E784           {$0} // wr:1+8, rd:0; store.ugm.d64x32t.a64
(W)     mov (1|M0)               r148.0<1>:f   r177.0<0;1,0>:f                  {Compacted}
        mul (16|M0)              r139.0<1>:f   acc2.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted,$11.dst}
        mul (16|M0)              r137.0<1>:f   acc4.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted}
        mul (16|M0)              r141.0<1>:f   acc6.0<1;1,0>:f   r18.0<1;1,0>:f   {Compacted,$15.dst}
        mul (16|M0)              r143.0<1>:f   r78.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted}
(W)     mov (1|M0)               r148.1<1>:ud  r80.0<0;1,0>:ud                  {I@3}
        sync.nop                             null                             {Compacted,I@3}
(W)     send.ugm (1|M0)          null     r146    r105:8  0x0            0x0200E784           {$1} // wr:1+8, rd:0; store.ugm.d64x32t.a64
(W)     send.ugm (1|M0)          null     r36     r113:8  0x0            0x0200E784           {$2} // wr:1+8, rd:0; store.ugm.d64x32t.a64
(W)     send.ugm (1|M0)          null     r147    r121:8  0x0            0x0200E784           {A@2,$3} // wr:1+8, rd:0; store.ugm.d64x32t.a64
(W)     send.ugm (1|M0)          null     r176    r129:8  0x0            0x0200E784           {A@6,$4} // wr:1+8, rd:0; store.ugm.d64x32t.a64
(W)     send.ugm (1|M0)          null     r148    r137:8  0x0            0x0200E784           {A@1,$5} // wr:1+8, rd:0; store.ugm.d64x32t.a64
        goto (16|M0)                         L6288                  L7016                
L6288:
        join (16|M0)                         L7016                                
L6304:
        shl (16|M0)              r244.0<1>:d   r242.0<1;1,0>:d   5:w               {Compacted}
(W)     mov (1|M0)               r241.2<1>:d   r4.6<0;1,0>:d                   
(W)     mov (1|M0)               r241.3<1>:d   r4.7<0;1,0>:d                   
(W)     mov (1|M0)               r241.4<1>:d   r5.0<0;1,0>:d                   
(W)     mov (1|M0)               r241.5<1>:d   r5.1<0;1,0>:d                   
(W)     mov (1|M0)               r241.6<1>:d   r5.2<0;1,0>:d                   
(W)     mov (1|M0)               r241.7<1>:d   r5.3<0;1,0>:d                   
(W)     mov (1|M0)               r246.0<1>:d   0:w                              
L6424:
        cmp (16|M0)   (lt)f0.1   null<1>:d     r244.0<1;1,0>:ud  r241.0<0;1,0>:ud {I@7}
(~f0.1) goto (16|M0)                         L6936                  L6936                
L6456:
        shl (16|M0)              r2.0<1>:d     r244.0<1;1,0>:d   2:w               {Compacted}
        shr (16|M0)              r13.0<1>:ud   r244.0<1;1,0>:ud  30:w              
        addc (8|M0)              r6.0<1>:ud    r2.0<1;1,0>:ud    r241.2<0;1,0>:ud {AccWrEn,Compacted,I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r7.0<1>:ud    r3.0<1;1,0>:ud    r241.2<0;1,0>:ud {AccWrEn}
        add3 (8|M0)              r18.1<2>:ud   r8.0<1;0>:ud      r13.0<1;0>:ud     r241.3<0>:ud     {I@2}
        mov (8|M8)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r18.0<2>:d    r6.0<1;1,0>:d                   
        addc (8|M0)              r24.0<1>:ud   r2.0<1;1,0>:ud    r241.4<0;1,0>:ud {AccWrEn,Compacted,$13.src}
        add3 (8|M8)              r20.1<2>:ud   r17.0<1;0>:ud     r14.0<1;0>:ud     r241.3<0>:ud     {I@3}
        mov (8|M8)               r20.0<2>:d    r7.0<1;1,0>:d                   
        mov (8|M0)               r27.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r25.0<1>:ud   r3.0<1;1,0>:ud    r241.4<0;1,0>:ud {AccWrEn}
        send.ugm (16|M0)         r22      r18     null:0  0x0            0x08200580           {A@3,$7} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M8)               r29.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$0.src}
        add3 (8|M0)              r30.1<2>:ud   r27.0<1;0>:ud     r13.0<1;0>:ud     r241.5<0>:ud     {I@3}
        mov (8|M0)               r30.0<2>:d    r24.0<1;1,0>:d                  
        addc (8|M0)              r40.0<1>:ud   r2.0<1;1,0>:ud    r241.6<0;1,0>:ud {AccWrEn,Compacted}
        add3 (8|M8)              r32.1<2>:ud   r29.0<1;0>:ud     r14.0<1;0>:ud     r241.5<0>:ud     {I@4}
        mov (8|M8)               r32.0<2>:d    r25.0<1;1,0>:d                  
        mov (8|M0)               r49.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r41.0<1>:ud   r3.0<1;1,0>:ud    r241.6<0;1,0>:ud {AccWrEn}
        send.ugm (16|M0)         r34      r30     null:0  0x0            0x08200580           {A@3,$8} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$6.src}
        add3 (8|M0)              r52.1<2>:ud   r49.0<1;0>:ud     r13.0<1;0>:ud     r241.7<0>:ud     {I@2}
        mov (8|M8)               r51.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r52.0<2>:d    r40.0<1;1,0>:d                  
        add3 (8|M8)              r54.1<2>:ud   r51.0<1;0>:ud     r14.0<1;0>:ud     r241.7<0>:ud     {I@2}
        mov (8|M8)               r54.0<2>:d    r41.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,$7.dst}
        mul (16|M0)              r36.0<1>:f    r22.0<1;1,0>:f    -1.442695e+00:f               {$2.src}
        math.exp (16|M0)         r38.0<1>:f    r36.0<1;1,0>:f                   {@1,$9}
        add (16|M0)              r38.0<1>:f    r38.0<1;1,0>:f    1.0:f               {Compacted,$9.dst}
        math.inv (16|M0)         r38.0<1>:f    r38.0<1;1,0>:f                   {@1,$10}
        mul (16|M0)              acc0.0<1>:f   r22.0<1;1,0>:f    r38.0<1;1,0>:f   {Compacted,$10.dst}
        mul (16|M0)              r38.0<1>:f    acc0.0<1;1,0>:f   r34.0<1;1,0>:f   {Compacted,$8.dst}
        send.ugm (16|M0)         null     r52     r38:2   0x0            0x08000584           {A@1,$6} // wr:4+2, rd:0; store.ugm.d32.a64
L6936:
        join (16|M0)                         L7016                                
L6952:
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r246.0<0;1,0>:ud  0x1F:uw             
(~f0.0) goto (16|M0)                         L7016                  L7016                
L6984:
        add (16|M0)              r244.0<1>:d   r244.0<1;1,0>:d   1:w               {Compacted}
(W)     add (1|M0)               r246.0<1>:d   r246.0<0;1,0>:d   1:w               {Compacted}
(W)     jmpi                                 L6424                                
L7016:
        join (16|M0)                         L7032                                
L7032:
(W)     mov (8|M0)               r255.0<1>:f   r240.0<1;1,0>:f                  {Compacted}
(W)     send.gtwy (1|M0)         null     r255    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L7056:
(W)     mov (16|M0)              null<1>:ud    0xAC9D623C:ud                             
(W)     mov (16|M0)              null<1>:ud    0x23DC395B:ud                             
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
