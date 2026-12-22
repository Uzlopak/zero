// As ocloc compiled it: SIMD16, 8 floats a lane, one block of 128 floats a subgroup. The last, partial block goes value by value.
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
(W)     mov (8|M0)               r96.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($0,$2)                
(W)     addc (1|M0)              r2.0<1>:ud    r5.4<0;1,0>:ud    0x4:ud              {AccWrEn,A@1}
(W)     mov (8|M0)               r11.0<1>:w    0x76543210:v                              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$1.dst}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r5.5<0;1,0>:ud   {I@1}
(W)     add (8|M0)               r11.8<1>:w    r11.0<1;1,0>:w    8:w              
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        mov (16|M0)              r12.0<1>:d    r11.0<1;1,0>:uw                  {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r7.0<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted,$3.dst}
(W)     mach (1|M0)              r97.0<1>:d    r7.0<0;1,0>:d     r5.6<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r4.3<0;1,0>:d     r96.2<0;1,0>:uw 
(W)     mach (1|M0)              r8.0<1>:d     r4.3<0;1,0>:d     r96.1<0;1,0>:d  
        add (16|M0)              r9.0<1>:d     r8.0<0;1,0>:d     r1.0<1;1,0>:uw   {I@1}
        add3 (16|M0)             r12.0<1>:d    r9.0<1;0>:d       r4.0<0;0>:d       -r12.0<1>:d      {I@1}
        shl (16|M0)              r12.0<1>:d    r12.0<1;1,0>:d    3:w               {Compacted,I@1}
(W)     mov (1|M0)               r97.1<1>:d    r12.0<0;1,0>:d                   {I@1}
        add (16|M0)              r12.0<1>:d    r12.0<1;1,0>:d    128:w               {Compacted}
        cmp (16|M0)   (gt)f1.0   null<1>:d     r12.0<1;1,0>:ud   r97.0<0;1,0>:ud  {I@1}
        add3 (16|M0)             r113.0<1>:d   r8.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d       
(f1.0)  goto (16|M0)                         L1976                  L1976                
L584:
(W)     shl (1|M0)               r2.0<1>:d     r97.1<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r5.7<1>:ud    r97.1<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r3.0<1>:ud    r2.0<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r7.1<2>:ud    r6.0<0;0>:ud      r5.7<0;0>:ud      r4.7<0>:ud       {I@1}
(W)     mov (2|M0)               r8.0<1>:f     r7.0<1;1,0>:f                    {Compacted,A@1}
(W)     addc (1|M0)              r9.0<1>:ud    r8.0<0;1,0>:ud    0x80:ud              {AccWrEn,F@1}
(W)     send.ugm (1|M0)          r20      r8      null:0  0x0            0x0240E580           {$4} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud  r8.1<0;1,0>:ud  
(W)     addc (1|M0)              r11.0<1>:ud   r8.0<0;1,0>:ud    0x100:ud              {AccWrEn}
(W)     mov (1|M0)               r16.0<1>:f    r9.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud  r8.1<0;1,0>:ud  
(W)     addc (1|M0)              r13.0<1>:ud   r8.0<0;1,0>:ud    0x180:ud              {AccWrEn}
(W)     mov (1|M0)               r16.1<1>:ud   r10.0<0;1,0>:ud                  {I@4}
(W)     add (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud  r8.1<0;1,0>:ud  
(W)     mov (1|M0)               r17.0<1>:f    r11.0<0;1,0>:f                   {Compacted,I@5}
(W)     mov (1|M0)               r17.1<1>:ud   r12.0<0;1,0>:ud                  {I@4}
(W)     mov (1|M0)               r18.0<1>:f    r13.0<0;1,0>:f                   {Compacted,I@4}
(W)     addc (1|M0)              r15.0<1>:ud   r2.0<0;1,0>:ud    r5.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r18.1<1>:ud   r14.0<0;1,0>:ud                  {I@3}
        sync.nop                             null                             {Compacted,F@3}
(W)     send.ugm (1|M0)          r24      r16     null:0  0x0            0x0240E580           {$5} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     send.ugm (1|M0)          r28      r17     null:0  0x0            0x0240E580           {A@2,$6} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     send.ugm (1|M0)          r32      r18     null:0  0x0            0x0240E580           {A@1,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (1|M0)               r19.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r36.0<2>:f    r15.0<0;1,0>:f                   {Compacted}
(W)     add3 (1|M0)              r36.1<2>:ud   r19.0<0;0>:ud     r5.7<0;0>:ud      r5.1<0>:ud       {I@1}
(W)     mov (2|M0)               r37.0<1>:f    r36.0<1;1,0>:f                   {Compacted,A@1}
(W)     addc (1|M0)              r38.0<1>:ud   r37.0<0;1,0>:ud   0x80:ud              {AccWrEn,F@1}
(W)     send.ugm (1|M0)          r47      r37     null:0  0x0            0x0240E580           {$8} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r39.0<1>:ud   acc0.0<0;1,0>:ud  r37.1<0;1,0>:ud 
(W)     addc (1|M0)              r40.0<1>:ud   r37.0<0;1,0>:ud   0x100:ud              {AccWrEn}
(W)     mov (1|M0)               r44.0<1>:f    r38.0<0;1,0>:f                   {Compacted,I@3}
(W)     add (1|M0)               r41.0<1>:ud   acc0.0<0;1,0>:ud  r37.1<0;1,0>:ud 
(W)     addc (1|M0)              r42.0<1>:ud   r37.0<0;1,0>:ud   0x180:ud              {AccWrEn}
(W)     mov (1|M0)               r44.1<1>:ud   r39.0<0;1,0>:ud                  {I@4}
(W)     add (1|M0)               r43.0<1>:ud   acc0.0<0;1,0>:ud  r37.1<0;1,0>:ud 
(W)     mov (1|M0)               r45.0<1>:f    r40.0<0;1,0>:f                   {Compacted,I@5}
(W)     mov (1|M0)               r45.1<1>:ud   r41.0<0;1,0>:ud                  {I@4}
(W)     mov (1|M0)               r46.0<1>:f    r42.0<0;1,0>:f                   {Compacted,I@4}
(W)     mov (1|M0)               r46.1<1>:ud   r43.0<0;1,0>:ud                  {I@2}
        sync.nop                             null                             {Compacted,F@3}
(W)     send.ugm (1|M0)          r51      r44     null:0  0x0            0x0240E580           {$9} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     send.ugm (1|M0)          r55      r45     null:0  0x0            0x0240E580           {A@2,$10} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     send.ugm (1|M0)          r59      r46     null:0  0x0            0x0240E580           {A@1,$11} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     addc (1|M0)              r95.0<1>:ud   r2.0<0;1,0>:ud    r5.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r98.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r95.0<0;1,0>:f                   {Compacted,I@2}
(W)     add3 (1|M0)              r6.1<2>:ud    r98.0<0;0>:ud     r5.7<0;0>:ud      r5.3<0>:ud       {I@1}
(W)     mov (2|M0)               r40.0<1>:f    r6.0<1;1,0>:f                    {Compacted,A@1}
(W)     addc (1|M0)              r41.0<1>:ud   r40.0<0;1,0>:ud   0x100:ud              {AccWrEn,F@1}
        mul (16|M0)              r63.0<1>:f    r20.0<1;1,0>:f    -1.442695e+00:f               {$4.dst}
        mul (16|M0)              r65.0<1>:f    r22.0<1;1,0>:f    -1.442695e+00:f              
        math.exp (16|M0)         r79.0<1>:f    r63.0<1;1,0>:f                   {@2,$12}
        math.exp (16|M0)         r81.0<1>:f    r65.0<1;1,0>:f                   {@1,$13}
        mul (16|M0)              r67.0<1>:f    r24.0<1;1,0>:f    -1.442695e+00:f               {$5.dst}
        mul (16|M0)              r69.0<1>:f    r26.0<1;1,0>:f    -1.442695e+00:f              
        mul (16|M0)              r71.0<1>:f    r28.0<1;1,0>:f    -1.442695e+00:f               {$6.dst}
        mul (16|M0)              r73.0<1>:f    r30.0<1;1,0>:f    -1.442695e+00:f              
        mul (16|M0)              r75.0<1>:f    r32.0<1;1,0>:f    -1.442695e+00:f               {$7.dst}
        mul (16|M0)              r77.0<1>:f    r34.0<1;1,0>:f    -1.442695e+00:f              
        math.exp (16|M0)         r83.0<1>:f    r67.0<1;1,0>:f                   {@6,$14}
        math.exp (16|M0)         r85.0<1>:f    r69.0<1;1,0>:f                   {@5,$15}
        math.exp (16|M0)         r87.0<1>:f    r71.0<1;1,0>:f                   {@4,$0}
        math.exp (16|M0)         r89.0<1>:f    r73.0<1;1,0>:f                   {@3,$1}
        add (16|M0)              r99.0<1>:f    r79.0<1;1,0>:f    1.0:f               {Compacted,$12.dst}
        math.exp (16|M0)         r91.0<1>:f    r75.0<1;1,0>:f                   {@3,$2}
        add (16|M0)              r101.0<1>:f   r81.0<1;1,0>:f    1.0:f               {Compacted,$13.dst}
        math.exp (16|M0)         r93.0<1>:f    r77.0<1;1,0>:f                   {@3,$3}
        add (16|M0)              r103.0<1>:f   r83.0<1;1,0>:f    1.0:f               {Compacted,$14.dst}
        add (16|M0)              r105.0<1>:f   r85.0<1;1,0>:f    1.0:f               {Compacted,$15.dst}
        add (16|M0)              r107.0<1>:f   r87.0<1;1,0>:f    1.0:f               {Compacted,$0.dst}
        add (16|M0)              r109.0<1>:f   r89.0<1;1,0>:f    1.0:f               {Compacted,$1.dst}
        add (16|M0)              r111.0<1>:f   r91.0<1;1,0>:f    1.0:f               {Compacted,$2.dst}
        add (16|M0)              r2.0<1>:f     r93.0<1;1,0>:f    1.0:f               {Compacted,$3.dst}
        math.inv (16|M0)         r7.0<1>:f     r99.0<1;1,0>:f                   {@7,$4}
        math.inv (16|M0)         r9.0<1>:f     r101.0<1;1,0>:f                  {@7,$5}
        math.inv (16|M0)         r11.0<1>:f    r103.0<1;1,0>:f                  {@6,$6}
        math.inv (16|M0)         r13.0<1>:f    r105.0<1;1,0>:f                  {@5,$7}
        math.inv (16|M0)         r15.0<1>:f    r107.0<1;1,0>:f                  {@4,$12}
        math.inv (16|M0)         r17.0<1>:f    r109.0<1;1,0>:f                  {@3,$13}
(W)     add (1|M0)               r75.0<1>:ud   acc0.0<0;1,0>:ud  r40.1<0;1,0>:ud 
        sync.nop                             null                             {Compacted,$8.src}
        math.inv (16|M0)         r36.0<1>:f    r111.0<1;1,0>:f                  {@2,$14}
        mul (16|M0)              r42.0<1>:f    r20.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,$4.dst}
        math.inv (16|M0)         r38.0<1>:f    r2.0<1;1,0>:f                    {@2,$15}
        mul (16|M0)              acc2.0<1>:f   r22.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,$5.dst}
        sync.nop                             null                             {Compacted,$6.dst}
        mul (16|M0)              acc0.0<1>:f   r24.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted,A@1}
        mul (16|M0)              r65.0<1>:f    r26.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$7.dst}
        mul (16|M0)              r67.0<1>:f    r28.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,$12.dst}
        mul (16|M0)              r69.0<1>:f    r30.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,$13.dst}
        mul (16|M0)              r71.0<1>:f    r32.0<1;1,0>:f    r36.0<1;1,0>:f   {Compacted,$14.dst}
        mul (16|M0)              r73.0<1>:f    r34.0<1;1,0>:f    r38.0<1;1,0>:f   {Compacted,$15.dst}
(W)     mov (1|M0)               r92.0<1>:f    r41.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r92.1<1>:ud   r75.0<0;1,0>:ud                 
        sync.nop                             null                             {Compacted,$8.dst}
        mul (16|M0)              r76.0<1>:f    r42.0<1;1,0>:f    r47.0<1;1,0>:f   {Compacted,F@7}
        mul (16|M0)              r78.0<1>:f    acc2.0<1;1,0>:f   r49.0<1;1,0>:f   {Compacted}
        mul (16|M0)              r80.0<1>:f    acc0.0<1;1,0>:f   r51.0<1;1,0>:f   {Compacted,$9.dst}
        mul (16|M0)              r82.0<1>:f    r65.0<1;1,0>:f    r53.0<1;1,0>:f   {Compacted,F@7}
        sync.nop                             null                             {Compacted,$10.dst}
        mul (16|M0)              r84.0<1>:f    r67.0<1;1,0>:f    r55.0<1;1,0>:f   {Compacted,F@7}
        mul (16|M0)              r86.0<1>:f    r69.0<1;1,0>:f    r57.0<1;1,0>:f   {Compacted,F@7}
        sync.nop                             null                             {Compacted,$11.dst}
        mul (16|M0)              r88.0<1>:f    r71.0<1;1,0>:f    r59.0<1;1,0>:f   {Compacted,F@7}
        mul (16|M0)              r90.0<1>:f    r73.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted,F@7}
(W)     send.ugm (1|M0)          null     r40     r76:8   0x0            0x0200E784           {A@5,$0} // wr:1+8, rd:0; store.ugm.d64x32t.a64
(W)     send.ugm (1|M0)          null     r92     r84:8   0x0            0x0200E784           {A@1,$1} // wr:1+8, rd:0; store.ugm.d64x32t.a64
        goto (16|M0)                         L1976                  L2696                
L1976:
        join (16|M0)                         L2696                                
L1992:
        shl (16|M0)              r115.0<1>:d   r113.0<1;1,0>:d   3:w               {Compacted}
(W)     mov (1|M0)               r97.2<1>:d    r4.6<0;1,0>:d                   
(W)     mov (1|M0)               r97.3<1>:d    r4.7<0;1,0>:d                   
(W)     mov (1|M0)               r97.4<1>:d    r5.0<0;1,0>:d                   
(W)     mov (1|M0)               r97.5<1>:d    r5.1<0;1,0>:d                   
(W)     mov (1|M0)               r97.6<1>:d    r5.2<0;1,0>:d                   
(W)     mov (1|M0)               r97.7<1>:d    r5.3<0;1,0>:d                   
(W)     mov (1|M0)               r117.0<1>:d   0:w                              
L2112:
        cmp (16|M0)   (lt)f0.1   null<1>:d     r115.0<1;1,0>:ud  r97.0<0;1,0>:ud  {I@7}
(~f0.1) goto (16|M0)                         L2616                  L2616                
L2144:
        shl (16|M0)              r2.0<1>:d     r115.0<1;1,0>:d   2:w               {Compacted}
        addc (8|M0)              r6.0<1>:ud    r2.0<1;1,0>:ud    r97.2<0;1,0>:ud  {AccWrEn,Compacted,I@1}
        shr (16|M0)              r12.0<1>:ud   r115.0<1;1,0>:ud  30:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r7.0<1>:ud    r3.0<1;1,0>:ud    r97.2<0;1,0>:ud  {AccWrEn}
        add3 (8|M0)              r19.1<2>:ud   r10.0<1;0>:ud     r12.0<1;0>:ud     r97.3<0>:ud      {I@2}
        mov (8|M8)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r19.0<2>:d    r6.0<1;1,0>:d                   
        add3 (8|M8)              r21.1<2>:ud   r18.0<1;0>:ud     r13.0<1;0>:ud     r97.3<0>:ud      {I@2}
        mov (8|M8)               r21.0<2>:d    r7.0<1;1,0>:d                   
        addc (8|M0)              r25.0<1>:ud   r2.0<1;1,0>:ud    r97.4<0;1,0>:ud  {AccWrEn,Compacted}
        send.ugm (16|M0)         r23      r19     null:0  0x0            0x08200580           {A@2,$3} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r27.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r26.0<1>:ud   r3.0<1;1,0>:ud    r97.4<0;1,0>:ud  {AccWrEn}
        add3 (8|M0)              r31.1<2>:ud   r27.0<1;0>:ud     r12.0<1;0>:ud     r97.5<0>:ud      {I@2}
        mov (8|M8)               r30.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r31.0<2>:d    r25.0<1;1,0>:d                  
        add3 (8|M8)              r33.1<2>:ud   r30.0<1;0>:ud     r13.0<1;0>:ud     r97.5<0>:ud      {I@2}
        mov (8|M8)               r33.0<2>:d    r26.0<1;1,0>:d                  
        addc (8|M0)              r41.0<1>:ud   r2.0<1;1,0>:ud    r97.6<0;1,0>:ud  {AccWrEn,Compacted}
        send.ugm (16|M0)         r35      r31     null:0  0x0            0x08200580           {A@2,$4} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r50.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r42.0<1>:ud   r3.0<1;1,0>:ud    r97.6<0;1,0>:ud  {AccWrEn}
        sync.nop                             null                             {Compacted,$2.src}
        add3 (8|M0)              r52.1<2>:ud   r50.0<1;0>:ud     r12.0<1;0>:ud     r97.7<0>:ud      {I@2}
        mov (8|M8)               r51.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r52.0<2>:d    r41.0<1;1,0>:d                  
        add3 (8|M8)              r54.1<2>:ud   r51.0<1;0>:ud     r13.0<1;0>:ud     r97.7<0>:ud      {I@2}
        mov (8|M8)               r54.0<2>:d    r42.0<1;1,0>:d                  
        mul (16|M0)              r37.0<1>:f    r23.0<1;1,0>:f    -1.442695e+00:f               {$3.dst}
        sync.nop                             null                             {Compacted,$0.src}
        math.exp (16|M0)         r39.0<1>:f    r37.0<1;1,0>:f                   {@1,$5}
        add (16|M0)              r39.0<1>:f    r39.0<1;1,0>:f    1.0:f               {Compacted,$5.dst}
        math.inv (16|M0)         r39.0<1>:f    r39.0<1;1,0>:f                   {@1,$6}
        mul (16|M0)              acc0.0<1>:f   r23.0<1;1,0>:f    r39.0<1;1,0>:f   {Compacted,$6.dst}
        mul (16|M0)              r39.0<1>:f    acc0.0<1;1,0>:f   r35.0<1;1,0>:f   {Compacted,$4.dst}
        send.ugm (16|M0)         null     r52     r39:2   0x0            0x08000584           {A@1,$2} // wr:4+2, rd:0; store.ugm.d32.a64
L2616:
        join (16|M0)                         L2696                                
L2632:
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r117.0<0;1,0>:ud  0x7:uw             
(~f0.0) goto (16|M0)                         L2696                  L2696                
L2664:
        add (16|M0)              r115.0<1>:d   r115.0<1;1,0>:d   1:w               {Compacted}
(W)     add (1|M0)               r117.0<1>:d   r117.0<0;1,0>:d   1:w               {Compacted}
(W)     jmpi                                 L2112                                
L2696:
        join (16|M0)                         L2712                                
L2712:
(W)     mov (8|M0)               r127.0<1>:f   r96.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L2736:
(W)     mov (16|M0)              null<1>:ud    0x6555E6BB:ud                             
(W)     mov (16|M0)              null<1>:ud    0xDD5304AE:ud                             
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
