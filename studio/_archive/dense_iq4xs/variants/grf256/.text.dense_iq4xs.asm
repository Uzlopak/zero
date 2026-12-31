// grf256: the shipped dense_iq4xs.cl compiled with its build options and -cl-intel-256-GRF-per-thread (ocloc disasm, not hand-edited).
L0:
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mov (8|M0)               r178.0<1>:ud  r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     shl (1|M0)               r2.0<1>:d     r178.1<0;1,0>:d   3:w               {Compacted,A@1}
(W)     add (1|M0)               r179.0<1>:d   r178.8<0;1,0>:ub  r2.0<0;1,0>:d    {I@1}
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r179.0<0;1,0>:ud  r1.7<0;1,0>:ud   {I@1}
(~f0.1) goto (16|M0)                         L5208                  L5208                
L136:
(W)     shr (1|M0)               r179.1<1>:ud  r1.6<0;1,0>:ud    8:w              
(W)     mov (8|M0)               r182.0<1>:w   0x76543210:v                              
(W)     mul (1|M0)               acc0.0<1>:ud  r179.0<0;1,0>:ud  r179.2<0;1,0>:uw {I@2}
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r179.1<0;1,0>:d   0:w               {Compacted}
(W)     mach (1|M0)              r3.0<1>:ud    r179.0<0;1,0>:ud  r179.1<0;1,0>:ud {AccWrEn}
(W)     add (8|M0)               r182.8<1>:w   r182.0<1;1,0>:w   8:w               {I@4}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     0x88:uw              {I@3}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.0<0;1,0>:ud    0x88:uw              {I@2}
(W)     mach (1|M0)              r5.0<1>:ud    r2.0<0;1,0>:ud    0x88:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r7.0<1>:d     r5.0<0;1,0>:d     r6.0<0;1,0>:d    {Compacted,I@2}
(W)     addc (1|M0)              r183.0<1>:ud  r4.0<0;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r179.2<1>:ud  r8.0<0;0>:ud      r7.0<0;0>:ud      r1.3<0>:ud       {I@1}
(~f0.0) goto (16|M0)                         L384                  L384                
L352:
        mov (16|M0)              r218.0<1>:ud  0x0:ud                             
        goto (16|M0)                         L384                  L4968                
L384:
        join (16|M0)                         L4968                                
L400:
        shl (16|M0)              r2.0<1>:d     r182.0<1;1,0>:uw  2:w              
        add (16|M0)              r8.0<1>:d     r182.0<1;1,0>:uw  16:w              
(W)     mov (1|M0)               r12.0<1>:hf   0.0:hf                             
        and (16|M0)              r4.0<1>:d     r2.0<1;1,0>:d     12:w               {Compacted,I@2}
        shr (16|M0)              r6.0<1>:ud    r182.0<1;1,0>:uw  2:w              
        shr (16|M0)              r10.0<1>:ud   r8.0<1;1,0>:ud    2:w               {I@3}
        shl (16|M0)              r232.0<1>:d   r4.0<1;1,0>:d     2:w               {Compacted,I@3}
        shr (16|M0)              r246.0<1>:ud  r4.0<1;1,0>:ud    30:w              
        and (16|M0)              r220.0<1>:d   r182.0<1;1,0>:uw  28:w              
        addc (8|M0)              r234.0<1>:ud  r232.0<1;1,0>:ud  0x40:ud              {AccWrEn,Compacted,I@3}
        mov (16|M0)              r218.0<1>:f   0.0:f                               {Compacted}
        and (16|M0)              r226.0<1>:d   r8.0<1;1,0>:d     28:w               {Compacted}
        add3 (8|M0)              r236.0<1>:ud  acc0.0<1;0>:ud    r12.0<0;0>:uw     r246.0<1>:ud     {A@2}
        addc (8|M8)              r235.0<1>:ud  r233.0<1;1,0>:ud  0x40:ud              {AccWrEn}
        shl (16|M0)              r222.0<1>:d   r6.0<1;1,0>:d     1:w               {Compacted}
        shl (16|M0)              r224.0<1>:d   r6.0<1;1,0>:d     7:w               {Compacted}
        shl (16|M0)              r228.0<1>:d   r10.0<1;1,0>:d    1:w               {Compacted}
        shl (16|M0)              r230.0<1>:d   r10.0<1;1,0>:d    7:w               {Compacted}
(W)     mov (1|M0)               r179.3<1>:d   r1.0<0;1,0>:d                   
(W)     mov (1|M0)               r179.4<1>:d   r1.1<0;1,0>:d                   
(W)     mov (1|M0)               r179.5<1>:d   24:w                              
(W)     mov (1|M0)               r179.6<1>:d   15:w                              
(W)     mov (1|M0)               r179.7<1>:d   0:w                              
(W)     mov (1|M0)               r183.1<1>:d   r183.0<0;1,0>:d                 
        add3 (8|M8)              r237.0<1>:ud  acc0.0<1;0>:ud    r12.0<0;0>:uw     r247.0<1>:ud    
L728:
(W)     addc (1|M0)              r2.0<1>:ud    r183.1<0;1,0>:ud  0x4:ud              {AccWrEn,I@2}
(W)     shl (1|M0)               r3.0<1>:d     r179.7<0;1,0>:d   8:w               {Compacted}
(W)     mov (1|M0)               r48.0<2>:d    r183.1<0;1,0>:d                 
(W)     mov (1|M0)               r48.1<2>:d    r179.2<0;1,0>:d                 
(W)     mov (1|M0)               r142.0<1>:f   0xF6EADDCF:f                              
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r5.0<1>:ud    r183.1<0;1,0>:ud  0x8:ud              {AccWrEn}
(W)     shl (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@5}
(W)     shr (1|M0)               r9.0<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     send.ugm (1|M0)          r54      r48     null:0  0x0            0x04100580           {A@5,$0} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     mov (1|M0)               r64.0<2>:f    r2.0<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r23.0<2>:f    r5.0<0;1,0>:f                    {Compacted,I@4}
(W)     addc (1|M0)              r8.0<1>:ud    r6.0<0;1,0>:ud    r179.3<0;1,0>:ud {AccWrEn,I@3}
(W)     add (1|M0)               r64.1<2>:ud   r4.0<0;1,0>:ud    r179.2<0;1,0>:ud
(W)     mov (1|M0)               r143.0<1>:f   0x71594535:f                              
(W)     add (1|M0)               r23.1<2>:ud   r7.0<0;1,0>:ud    r179.2<0;1,0>:ud {I@3}
(W)     add (1|M0)               r179.7<1>:d   r179.7<0;1,0>:d   1:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r12.0<1>:ud   r8.0<0;1,0>:ud    r224.0<1;1,0>:ud {AccWrEn,Compacted,I@5}
(W)     send.ugm (1|M0)          r77      r64     null:0  0x0            0x02108580           {A@3,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mov (2|M0)               r29.0<1>:f    r23.0<1;1,0>:f                   {Compacted,A@2}
(W)     add3 (1|M0)              r11.0<1>:ud   r10.0<0;0>:ud     r9.0<0;0>:ud      r179.4<0>:ud     {I@2}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r31      r29     null:0  0x0            0x0240E580           {$2} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        add (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud  r11.0<0;1,0>:ud  {I@1}
        addc (8|M8)              r13.0<1>:ud   r8.0<0;1,0>:ud    r225.0<1;1,0>:ud {AccWrEn}
        add (8|M8)               r17.0<1>:ud   acc0.0<1;1,0>:ud  r11.0<0;1,0>:ud 
        addc (8|M0)              r18.0<1>:ud   r12.0<1;1,0>:ud   r232.0<1;1,0>:ud {AccWrEn,Compacted}
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r19.0<1>:ud   r13.0<1;1,0>:ud   r233.0<1;1,0>:ud {AccWrEn,I@4}
        add3 (8|M0)              r56.0<1>:ud   r22.0<1;0>:ud     r16.0<1;0>:ud     r246.0<1>:ud     {I@2}
        mov (8|M8)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r27.0<1>:ud   r12.0<1;1,0>:ud   r234.0<1;1,0>:ud {AccWrEn,Compacted}
        mov (8|M0)               r65.1<2>:ud   r56.0<1;1,0>:ud                  {I@3}
        add3 (8|M8)              r57.0<1>:ud   r26.0<1;0>:ud     r17.0<1;0>:ud     r247.0<1>:ud     {I@3}
        mov (8|M0)               r30.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r28.0<1>:ud   r13.0<1;1,0>:ud   r235.0<1;1,0>:ud {AccWrEn}
        mov (8|M0)               r65.0<2>:d    r18.0<1;1,0>:d                  
        mov (8|M8)               r67.1<2>:ud   r57.0<1;1,0>:ud                  {I@4}
        add3 (8|M0)              r58.0<1>:ud   r30.0<1;0>:ud     r16.0<1;0>:ud     r236.0<1>:ud     {I@4}
        mov (8|M8)               r35.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r36.0<1>:ud   r8.0<0;1,0>:ud    r230.0<1;1,0>:ud {AccWrEn,Compacted}
        mov (8|M8)               r67.0<2>:d    r19.0<1;1,0>:d                  
        mov (8|M0)               r69.1<2>:ud   r58.0<1;1,0>:ud                  {I@4}
        add3 (8|M8)              r59.0<1>:ud   r35.0<1;0>:ud     r17.0<1;0>:ud     r237.0<1>:ud     {I@4}
        add (8|M0)               r40.0<1>:ud   acc0.0<1;1,0>:ud  r11.0<0;1,0>:ud 
        addc (8|M8)              r37.0<1>:ud   r8.0<0;1,0>:ud    r231.0<1;1,0>:ud {AccWrEn}
        mov (8|M0)               r69.0<2>:d    r27.0<1;1,0>:d                  
        send.ugm (16|M0)         r78      r65     null:0  0x0            0x08803580           {A@6,$3} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mov (8|M8)               r71.1<2>:ud   r59.0<1;1,0>:ud                  {I@4}
        add (8|M8)               r41.0<1>:ud   acc0.0<1;1,0>:ud  r11.0<0;1,0>:ud 
        addc (8|M0)              r42.0<1>:ud   r36.0<1;1,0>:ud   r232.0<1;1,0>:ud {AccWrEn,Compacted}
        mov (8|M8)               r71.0<2>:d    r28.0<1;1,0>:d                  
        mov (8|M0)               r46.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r43.0<1>:ud   r37.0<1;1,0>:ud   r233.0<1;1,0>:ud {AccWrEn,I@7}
        send.ugm (16|M0)         r86      r69     null:0  0x0            0x08803580           {A@3,$4} // wr:4+0, rd:8; load.ugm.d32x4.a64
        add3 (8|M0)              r73.0<1>:ud   r46.0<1;0>:ud     r40.0<1;0>:ud     r246.0<1>:ud     {I@2}
        mov (8|M8)               r50.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r51.0<1>:ud   r36.0<1;1,0>:ud   r234.0<1;1,0>:ud {AccWrEn,Compacted}
        mov (8|M0)               r94.1<2>:ud   r73.0<1;1,0>:ud                  {I@3}
        add3 (8|M8)              r74.0<1>:ud   r50.0<1;0>:ud     r41.0<1;0>:ud     r247.0<1>:ud     {I@3}
        mov (8|M0)               r55.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r52.0<1>:ud   r37.0<1;1,0>:ud   r235.0<1;1,0>:ud {AccWrEn}
        mov (8|M0)               r94.0<2>:d    r42.0<1;1,0>:d                  
        mov (8|M8)               r96.1<2>:ud   r74.0<1;1,0>:ud                  {I@4}
        add3 (8|M0)              r75.0<1>:ud   r55.0<1;0>:ud     r40.0<1;0>:ud     r236.0<1>:ud     {I@4}
        mov (8|M8)               r62.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M8)               r96.0<2>:d    r43.0<1;1,0>:d                  
(W)     addc (1|M0)              r238.0<1>:ud  r183.1<0;1,0>:ud  0x88:ud              {AccWrEn}
        mov (8|M0)               r98.1<2>:ud   r75.0<1;1,0>:ud                  {I@4}
        add3 (8|M8)              r76.0<1>:ud   r62.0<1;0>:ud     r41.0<1;0>:ud     r237.0<1>:ud     {I@4}
        mov (8|M0)               r98.0<2>:d    r51.0<1;1,0>:d                  
        send.ugm (16|M0)         r102     r94     null:0  0x0            0x08803580           {A@5,$5} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mov (8|M8)               r100.1<2>:ud  r76.0<1;1,0>:ud                  {I@2}
        mov (8|M8)               r100.0<2>:d   r52.0<1;1,0>:d                  
(W)     mov (1|M0)               r48.0<1>:d    r54.1<0;1,0>:uw                  {$0.dst}
        send.ugm (16|M0)         r110     r98     null:0  0x0            0x08803580           {A@2,$6} // wr:4+0, rd:8; load.ugm.d32x4.a64
        shr (16|M0)              r118.0<1>:ud  r31.0<1;1,0>:ud   24:w               {$2.dst}
        shr (16|M0)              r120.0<1>:ud  r33.0<1;1,0>:ud   24:w              
        shr (16|M0)              r122.0<1>:ud  r31.0<1;1,0>:ud   16:w              
        and (16|M0)              r124.0<1>:d   r118.0<1;1,0>:d   15:w               {Compacted,I@3}
        and (16|M0)              r134.0<1>:d   r120.0<1;1,0>:d   15:w               {Compacted,I@3}
        cmp (16|M0)   (gt)f0.1   null<1>:d     r31.0<1;1,0>:ud   0x3FFFFFFF:ud             
        cmp (16|M0)   (gt)f1.1   null<1>:d     r124.0<1;1,0>:ud  0x3:uw              {I@3}
        cmp (16|M0)   (gt)f1.0   null<1>:d     r124.0<1;1,0>:ud  0xB:uw             
        cmp (16|M0)   (gt)f0.0   null<1>:d     r31.0<1;1,0>:ud   0xBFFFFFFF:ud             
        and (16|M0)              r138.0<1>:d   r122.0<1;1,0>:d   15:w               {Compacted}
(f1.1)  sel (16|M0)              r168.0<1>:d   r142.0<0;1,0>:d   -1079142271:d              
        cmp (16|M0)   (gt)f1.1   r170.0<1>:ud  r124.0<1;1,0>:ud  0x7:uw             
        cmp (16|M0)   (lt)f1.1   r176.0<1>:d   r31.0<1;1,0>:d    0:w              
        cmp (16|M0)   (gt)f1.1   null<1>:d     r134.0<1;1,0>:ud  0x3:uw              {I@7}
(f1.0)  sel (16|M0)              r174.0<1>:d   r143.0<0;1,0>:d   639175937:d              
        cmp (16|M0)   (gt)f1.0   null<1>:d     r134.0<1;1,0>:ud  0xB:uw             
        shr (16|M0)              r126.0<1>:ud  r31.0<1;1,0>:ud   20:w              
(f0.1)  sel (16|M0)              r180.0<1>:d   r142.0<0;1,0>:d   -1079142271:d              
(f1.1)  sel (16|M0)              r4.0<1>:d     r142.0<0;1,0>:d   -1079142271:d              
        shr (16|M0)              r128.0<1>:ud  r31.0<1;1,0>:ud   8:w              
        cmp (16|M0)   (gt)f0.1   null<1>:d     r33.0<1;1,0>:ud   0x3FFFFFFF:ud             
        cmp (16|M0)   (gt)f1.1   null<1>:d     r138.0<1;1,0>:ud  0x3:uw             
(f0.0)  sel (16|M0)              r186.0<1>:d   r143.0<0;1,0>:d   639175937:d              
        and (16|M0)              r140.0<1>:d   r126.0<1;1,0>:d   15:w               {Compacted,I@7}
        cmp (16|M0)   (gt)f0.0   null<1>:d     r33.0<1;1,0>:ud   0xBFFFFFFF:ud             
(f1.0)  sel (16|M0)              r10.0<1>:d    r143.0<0;1,0>:d   639175937:d              
        and (16|M0)              r150.0<1>:d   r128.0<1;1,0>:d   15:w               {Compacted,I@7}
        cmp (16|M0)   (gt)f1.0   null<1>:d     r138.0<1;1,0>:ud  0xB:uw             
(f0.1)  sel (16|M0)              r12.0<1>:d    r142.0<0;1,0>:d   -1079142271:d              
(f1.1)  sel (16|M0)              r20.0<1>:d    r142.0<0;1,0>:d   -1079142271:d              
        shr (16|M0)              r130.0<1>:ud  r31.0<1;1,0>:ud   12:w              
        cmp (16|M0)   (gt)f0.1   null<1>:d     r140.0<1;1,0>:ud  0x3:uw              {I@7}
        cmp (16|M0)   (gt)f1.1   r22.0<1>:ud   r134.0<1;1,0>:ud  0x7:uw             
        shr (16|M0)              r132.0<1>:ud  r33.0<1;1,0>:ud   16:w              
        cmp (16|M0)   (gt)f1.1   null<1>:d     r150.0<1;1,0>:ud  0x3:uw              {I@7}
(f0.0)  sel (16|M0)              r18.0<1>:d    r143.0<0;1,0>:d   639175937:d              
        cmp (16|M0)   (gt)f0.0   null<1>:d     r140.0<1;1,0>:ud  0xB:uw             
(f1.0)  sel (16|M0)              r26.0<1>:d    r143.0<0;1,0>:d   639175937:d              
        and (16|M0)              r152.0<1>:d   r130.0<1;1,0>:d   15:w               {Compacted,I@7}
        and (16|M0)              r154.0<1>:d   r132.0<1;1,0>:d   15:w               {Compacted,I@6}
        cmp (16|M0)   (lt)f1.0   r28.0<1>:d    r33.0<1;1,0>:d    0:w               {Compacted}
        cmp (16|M0)   (gt)f1.0   null<1>:d     r150.0<1;1,0>:ud  0xB:uw             
(f0.1)  sel (16|M0)              r36.0<1>:d    r142.0<0;1,0>:d   -1079142271:d              
        shr (16|M0)              r136.0<1>:ud  r33.0<1;1,0>:ud   20:w              
(f1.1)  sel (16|M0)              r72.0<1>:d    r142.0<0;1,0>:d   -1079142271:d               {$4.src}
        cmp (16|M0)   (gt)f0.1   r38.0<1>:ud   r138.0<1;1,0>:ud  0x7:uw             
        cmp (16|M0)   (gt)f1.1   r94.0<1>:ud   r140.0<1;1,0>:ud  0x7:uw              {$5.src}
        cmp (16|M0)   (gt)f0.1   null<1>:d     r152.0<1;1,0>:ud  0x3:uw              {I@7}
        cmp (16|M0)   (gt)f1.1   null<1>:d     r154.0<1;1,0>:ud  0x3:uw              {I@7}
(f0.0)  sel (16|M0)              r42.0<1>:d    r143.0<0;1,0>:d   639175937:d              
        cmp (16|M0)   (gt)f0.0   null<1>:d     r152.0<1;1,0>:ud  0xB:uw             
        and (16|M0)              r156.0<1>:d   r136.0<1;1,0>:d   15:w               {Compacted,I@7}
        and (16|M0)              r190.0<1>:d   r31.0<1;1,0>:d    15:w               {Compacted}
(f1.0)  sel (16|M0)              r98.0<1>:d    r143.0<0;1,0>:d   639175937:d               {$6.src}
        cmp (16|M0)   (gt)f1.0   null<1>:d     r154.0<1;1,0>:ud  0xB:uw             
        shl (16|M0)              r200.0<1>:d   r120.0<1;1,0>:d   3:w               {Compacted}
        shl (16|M0)              r60.0<1>:d    r132.0<1;1,0>:d   3:w               {Compacted}
(f0.1)  sel (16|M0)              r120.0<1>:d   r142.0<0;1,0>:d   -1079142271:d              
        shr (16|M0)              r144.0<1>:ud  r31.0<1;1,0>:ud   4:w              
(f1.1)  sel (16|M0)              r132.0<1>:d   r142.0<0;1,0>:d   -1079142271:d              
        cmp (16|M0)   (gt)f0.1   null<1>:d     r156.0<1;1,0>:ud  0x3:uw              {I@7}
        shr (16|M0)              r146.0<1>:ud  r33.0<1;1,0>:ud   8:w              
        shl (16|M0)              r216.0<1>:d   r126.0<1;1,0>:d   3:w               {Compacted}
        cmp (16|M0)   (gt)f1.1   null<1>:d     r190.0<1;1,0>:ud  0x3:uw              {I@7}
(f0.0)  sel (16|M0)              r126.0<1>:d   r143.0<0;1,0>:d   639175937:d              
        cmp (16|M0)   (gt)f0.0   null<1>:d     r156.0<1;1,0>:ud  0xB:uw             
(f1.0)  sel (16|M0)              r138.0<1>:d   r143.0<0;1,0>:d   639175937:d              
        and (16|M0)              r192.0<1>:d   r144.0<1;1,0>:d   15:w               {Compacted,I@7}
        and (16|M0)              r194.0<1>:d   r146.0<1;1,0>:d   15:w               {Compacted,I@7}
        cmp (16|M0)   (gt)f1.0   null<1>:d     r190.0<1;1,0>:ud  0xB:uw             
        shl (16|M0)              r160.0<1>:d   r118.0<1;1,0>:d   3:w               {Compacted}
(f0.1)  sel (16|M0)              r140.0<1>:d   r142.0<0;1,0>:d   -1079142271:d              
        bfn.0xD8 (16|M0)         r212.0<1>:ud  r176.0<1;0>:ud    r186.0<1;0>:ud    r180.0<1>:ud     // s0&s1|~s0&s2
(f1.1)  sel (16|M0)              r184.0<1>:d   r142.0<0;1,0>:d   -1079142271:d              
        cmp (16|M0)   (gt)f0.1   r158.0<1>:ud  r150.0<1;1,0>:ud  0x7:uw             
        shr (16|M0)              r148.0<1>:ud  r33.0<1;1,0>:ud   12:w              
        cmp (16|M0)   (gt)f1.1   r186.0<1>:ud  r152.0<1;1,0>:ud  0x7:uw             
        cmp (16|M0)   (gt)f0.1   null<1>:d     r192.0<1;1,0>:ud  0x3:uw              {I@7}
(f0.0)  sel (16|M0)              r162.0<1>:d   r143.0<0;1,0>:d   639175937:d              
        cmp (16|M0)   (gt)f1.1   null<1>:d     r194.0<1;1,0>:ud  0xB:uw              {I@7}
        shr (16|M0)              r204.0<1>:ud  r33.0<1;1,0>:ud   25:w              
        cmp (16|M0)   (gt)f0.0   null<1>:d     r192.0<1;1,0>:ud  0xB:uw             
        bfn.0xD8 (16|M0)         r206.0<1>:ud  r170.0<1;0>:ud    r174.0<1;0>:ud    r168.0<1>:ud     // s0&s1|~s0&s2
        bfn.0x78 (16|M0)         r210.0<1>:ud  r160.0<1;0>:ud    r179.5<0;0>:ud    r179.5<0>:ud     // (~s0|~s1)^~s2
(f1.0)  sel (16|M0)              r198.0<1>:d   r143.0<0;1,0>:d   639175937:d              
        and (16|M0)              r196.0<1>:d   r148.0<1;1,0>:d   15:w               {Compacted,I@7}
        cmp (16|M0)   (gt)f1.0   null<1>:d     r194.0<1;1,0>:ud  0x3:uw             
        and (16|M0)              r44.0<1>:d    r33.0<1;1,0>:d    15:w               {Compacted}
        bfn.0x78 (16|M0)         r70.0<1>:ud   r204.0<1;0>:ud    r179.5<0;0>:ud    r179.5<0>:ud     {I@7} // (~s0|~s1)^~s2
        shr (16|M0)              r164.0<1>:ud  r31.0<1;1,0>:ud   25:w              
        shl (16|M0)              r210.0<1>:d   r206.0<1;1,0>:d   r210.0<1;1,0>:d  {Compacted,I@7}
(f0.1)  sel (16|M0)              r204.0<1>:d   r142.0<0;1,0>:d   -1079142271:d              
(f1.1)  sel (16|M0)              r14.0<1>:d    r143.0<0;1,0>:d   639175937:d              
        cmp (16|M0)   (gt)f0.1   r206.0<1>:ud  r154.0<1;1,0>:ud  0x7:uw             
        shr (16|M0)              r188.0<1>:ud  r33.0<1;1,0>:ud   4:w              
(f0.0)  sel (16|M0)              r214.0<1>:d   r143.0<0;1,0>:d   639175937:d              
        cmp (16|M0)   (gt)f1.1   r16.0<1>:ud   r190.0<1;1,0>:ud  0x7:uw             
        cmp (16|M0)   (gt)f0.1   null<1>:d     r196.0<1;1,0>:ud  0x3:uw             
        cmp (16|M0)   (gt)f0.0   null<1>:d     r196.0<1;1,0>:ud  0xB:uw             
        cmp (16|M0)   (gt)f1.1   null<1>:d     r44.0<1;1,0>:ud   0x3:uw             
        shl (16|M0)              r208.0<1>:d   r122.0<1;1,0>:d   3:w               {Compacted}
        bfn.0xD8 (16|M0)         r58.0<1>:ud   r22.0<1;0>:ud     r10.0<1;0>:ud     r4.0<1>:ud       // s0&s1|~s0&s2
(f1.0)  sel (16|M0)              r8.0<1>:d     r142.0<0;1,0>:d   -1079142271:d              
        bfn.0x78 (16|M0)         r2.0<1>:ud    r164.0<1;0>:ud    r179.5<0;0>:ud    r179.5<0>:ud     // (~s0|~s1)^~s2
        sync.nop                             null                             {Compacted,$3.src}
        bfn.0xD8 (16|M0)         r64.0<1>:ud   r28.0<1;0>:ud     r18.0<1;0>:ud     r12.0<1>:ud      {$1.src} // s0&s1|~s0&s2
        cmp (16|M0)   (gt)f1.0   r10.0<1>:ud   r156.0<1;1,0>:ud  0x7:uw             
        and (16|M0)              r46.0<1>:d    r188.0<1;1,0>:d   15:w               {Compacted}
        cmp (16|M0)   (gt)f1.0   r18.0<1>:ud   r192.0<1;1,0>:ud  0x7:uw             
        cmp (16|M0)   (gt)f1.0   null<1>:d     r44.0<1;1,0>:ud   0xB:uw             
        shl (16|M0)              r52.0<1>:d    r128.0<1;1,0>:d   3:w               {Compacted}
        shl (16|M0)              r56.0<1>:d    r130.0<1;1,0>:d   3:w               {Compacted}
        shl (16|M0)              r68.0<1>:d    r136.0<1;1,0>:d   3:w               {Compacted}
        bfn.0xD8 (16|M0)         r100.0<1>:ud  r38.0<1;0>:ud     r26.0<1;0>:ud     r20.0<1>:ud      // s0&s1|~s0&s2
        bfn.0x78 (16|M0)         r62.0<1>:ud   r200.0<1;0>:ud    r179.5<0;0>:ud    r179.5<0>:ud     // (~s0|~s1)^~s2
(f0.1)  sel (16|M0)              r24.0<1>:d    r142.0<0;1,0>:d   -1079142271:d              
        bfn.0x78 (16|M0)         r118.0<1>:ud  r208.0<1;0>:ud    r179.5<0;0>:ud    r179.5<0>:ud     // (~s0|~s1)^~s2
        shl (16|M0)              r2.0<1>:d     r212.0<1;1,0>:d   r2.0<1;1,0>:d    {Compacted}
        bfn.0xD8 (16|M0)         r128.0<1>:ud  r94.0<1;0>:ud     r42.0<1;0>:ud     r36.0<1>:ud      // s0&s1|~s0&s2
        bfn.0x78 (16|M0)         r130.0<1>:ud  r216.0<1;0>:ud    r179.5<0;0>:ud    r179.5<0>:ud     // (~s0|~s1)^~s2
(f1.1)  sel (16|M0)              r96.0<1>:d    r142.0<0;1,0>:d   -1079142271:d              
(f0.0)  sel (16|M0)              r38.0<1>:d    r143.0<0;1,0>:d   639175937:d              
        bfn.0xD8 (16|M0)         r200.0<1>:ud  r158.0<1;0>:ud    r98.0<1;0>:ud     r72.0<1>:ud      // s0&s1|~s0&s2
        cmp (16|M0)   (gt)f0.1   r26.0<1>:ud   r194.0<1;1,0>:ud  0x7:uw             
        cmp (16|M0)   (gt)f0.0   null<1>:d     r46.0<1;1,0>:ud   0xB:uw             
        cmp (16|M0)   (gt)f1.1   r98.0<1>:ud   r196.0<1;1,0>:ud  0x7:uw             
        cmp (16|M0)   (gt)f0.1   null<1>:d     r46.0<1;1,0>:ud   0x3:uw             
        shl (16|M0)              r172.0<1>:d   r144.0<1;1,0>:d   3:w               {Compacted}
        shl (16|M0)              r176.0<1>:d   r146.0<1;1,0>:d   3:w               {Compacted}
        shl (16|M0)              r180.0<1>:d   r148.0<1;1,0>:d   3:w               {Compacted}
        shl (16|M0)              r168.0<1>:d   r31.0<1;1,0>:d    3:w               {Compacted}
        asr (16|M0)              r210.0<1>:d   r210.0<1;1,0>:d   24:w               {Compacted}
        bfn.0x78 (16|M0)         r22.0<1>:ud   r60.0<1;0>:ud     r179.5<0;0>:ud    r179.5<0>:ud     // (~s0|~s1)^~s2
        shr (16|M0)              r164.0<1>:ud  r48.0<0;1,0>:ud   r222.0<1;1,0>:d 
        shl (16|M0)              r70.0<1>:d    r64.0<1;1,0>:d    r70.0<1;1,0>:d   {Compacted}
        bfn.0xD8 (16|M0)         r40.0<1>:ud   r10.0<1;0>:ud     r162.0<1;0>:ud    r140.0<1>:ud     // s0&s1|~s0&s2
        bfn.0x78 (16|M0)         r202.0<1>:ud  r52.0<1;0>:ud     r179.5<0;0>:ud    r179.5<0>:ud     // (~s0|~s1)^~s2
        bfn.0x78 (16|M0)         r4.0<1>:ud    r56.0<1;0>:ud     r179.5<0;0>:ud    r179.5<0>:ud     // (~s0|~s1)^~s2
        bfn.0xD8 (16|M0)         r20.0<1>:ud   r206.0<1;0>:ud    r138.0<1;0>:ud    r132.0<1>:ud     // s0&s1|~s0&s2
        shl (16|M0)              r62.0<1>:d    r58.0<1;1,0>:d    r62.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r118.0<1>:d   r100.0<1;1,0>:d   r118.0<1;1,0>:d  {Compacted}
        bfn.0x78 (16|M0)         r42.0<1>:ud   r68.0<1;0>:ud     r179.5<0;0>:ud    r179.5<0>:ud     // (~s0|~s1)^~s2
        asr (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     24:w               {Compacted}
        bfn.0xD8 (16|M0)         r216.0<1>:ud  r186.0<1;0>:ud    r126.0<1;0>:ud    r120.0<1>:ud     // s0&s1|~s0&s2
        shl (16|M0)              r130.0<1>:d   r128.0<1;1,0>:d   r130.0<1;1,0>:d  {Compacted}
(f1.0)  sel (16|M0)              r122.0<1>:d   r143.0<0;1,0>:d   639175937:d              
        cmp (16|M0)   (gt)f1.1   r126.0<1>:ud  r46.0<1;1,0>:ud   0x7:uw             
        cmp (16|M0)   (gt)f1.0   r124.0<1>:ud  r44.0<1;1,0>:ud   0x7:uw             
        shr (16|M0)              r52.0<1>:ud   r48.0<0;1,0>:ud   r228.0<1;1,0>:d 
(f0.0)  sel (16|M0)              r146.0<1>:d   r143.0<0;1,0>:d   639175937:d              
        bfn.0x78 (16|M0)         r72.0<1>:ud   r172.0<1;0>:ud    r179.5<0;0>:ud    r179.5<0>:ud     // (~s0|~s1)^~s2
(f0.1)  sel (16|M0)              r136.0<1>:d   r142.0<0;1,0>:d   -1079142271:d              
        bfn.0xD8 (16|M0)         r148.0<1>:ud  r98.0<1;0>:ud     r38.0<1;0>:ud     r24.0<1>:ud      // s0&s1|~s0&s2
        bfn.0x78 (16|M0)         r150.0<1>:ud  r180.0<1;0>:ud    r179.5<0;0>:ud    r179.5<0>:ud     // (~s0|~s1)^~s2
        bfn.0x78 (16|M0)         r66.0<1>:ud   r168.0<1;0>:ud    r179.5<0;0>:ud    r179.5<0>:ud     // (~s0|~s1)^~s2
        shl (16|M0)              r60.0<1>:d    r188.0<1;1,0>:d   3:w               {Compacted}
        mov (16|M0)              r152.0<1>:f   r210.0<1;1,0>:d                  {Compacted}
        bfn.0xD8 (16|M0)         r64.0<1>:ud   r16.0<1;0>:ud     r198.0<1;0>:ud    r184.0<1>:ud     // s0&s1|~s0&s2
        shl (16|M0)              r164.0<1>:d   r164.0<1;1,0>:d   4:w               {Compacted}
        asr (16|M0)              r70.0<1>:d    r70.0<1;1,0>:d    24:w               {Compacted}
        shl (16|M0)              r56.0<1>:d    r33.0<1;1,0>:d    3:w               {Compacted}
        shl (16|M0)              r202.0<1>:d   r200.0<1;1,0>:d   r202.0<1;1,0>:d  {Compacted}
        bfn.0x78 (16|M0)         r132.0<1>:ud  r176.0<1;0>:ud    r179.5<0;0>:ud    r179.5<0>:ud     // (~s0|~s1)^~s2
        shl (16|M0)              r22.0<1>:d    r20.0<1;1,0>:d    r22.0<1;1,0>:d   {Compacted}
        asr (16|M0)              r62.0<1>:d    r62.0<1;1,0>:d    24:w               {Compacted}
        bfn.0xD8 (16|M0)         r68.0<1>:ud   r18.0<1;0>:ud     r214.0<1;0>:ud    r204.0<1>:ud     // s0&s1|~s0&s2
        asr (16|M0)              r118.0<1>:d   r118.0<1;1,0>:d   24:w               {Compacted}
        shl (16|M0)              r42.0<1>:d    r40.0<1;1,0>:d    r42.0<1;1,0>:d   {Compacted}
        mov (16|M0)              r154.0<1>:f   r2.0<1;1,0>:d                    {Compacted}
        bfn.0xD8 (16|M0)         r128.0<1>:ud  r26.0<1;0>:ud     r14.0<1;0>:ud     r8.0<1>:ud       // s0&s1|~s0&s2
        shl (16|M0)              r4.0<1>:d     r216.0<1;1,0>:d   r4.0<1;1,0>:d    {Compacted}
        asr (16|M0)              r130.0<1>:d   r130.0<1;1,0>:d   24:w               {Compacted}
        shl (16|M0)              r52.0<1>:d    r52.0<1;1,0>:d    4:w               {Compacted}
        shr (16|M0)              r158.0<1>:ud  r77.0<0;1,0>:ud   r220.0<1;1,0>:d  {$1.dst}
        bfn.0xD8 (16|M0)         r160.0<1>:ud  r124.0<1;0>:ud    r122.0<1;0>:ud    r96.0<1>:ud      // s0&s1|~s0&s2
        bfn.0xD8 (16|M0)         r166.0<1>:ud  r126.0<1;0>:ud    r146.0<1;0>:ud    r136.0<1>:ud     // s0&s1|~s0&s2
        shl (16|M0)              r150.0<1>:d   r148.0<1;1,0>:d   r150.0<1;1,0>:d  {Compacted}
        bfn.0x78 (16|M0)         r168.0<1>:ud  r60.0<1;0>:ud     r179.5<0;0>:ud    r179.5<0>:ud     // (~s0|~s1)^~s2
        sync.nop                             null                             {Compacted,$3.dst}
        mul (16|M0)              r172.0<1>:f   r84.0<1;1,0>:f    r152.0<1;1,0>:f  {Compacted,F@2}
        shl (16|M0)              r66.0<1>:d    r64.0<1;1,0>:d    r66.0<1;1,0>:d   {Compacted}
        and (16|M0)              r164.0<1>:d   r164.0<1;1,0>:d   48:w               {Compacted}
        bfn.0x78 (16|M0)         r162.0<1>:ud  r56.0<1;0>:ud     r179.5<0;0>:ud    r179.5<0>:ud     // (~s0|~s1)^~s2
        mov (16|M0)              r176.0<1>:f   r70.0<1;1,0>:d                   {Compacted}
        asr (16|M0)              r202.0<1>:d   r202.0<1;1,0>:d   24:w               {Compacted}
        asr (16|M0)              r22.0<1>:d    r22.0<1;1,0>:d    24:w               {Compacted}
        mov (16|M0)              r174.0<1>:f   r62.0<1;1,0>:d                   {Compacted}
        shl (16|M0)              r72.0<1>:d    r68.0<1;1,0>:d    r72.0<1;1,0>:d   {Compacted}
        mov (16|M0)              r180.0<1>:f   r118.0<1;1,0>:d                  {Compacted}
        asr (16|M0)              r42.0<1>:d    r42.0<1;1,0>:d    24:w               {Compacted}
        sync.nop                             null                             {Compacted,$4.dst}
        mul (16|M0)              r154.0<1>:f   r92.0<1;1,0>:f    r154.0<1;1,0>:f  {Compacted,F@5}
        shl (16|M0)              r132.0<1>:d   r128.0<1;1,0>:d   r132.0<1;1,0>:d  {Compacted}
        asr (16|M0)              r4.0<1>:d     r4.0<1;1,0>:d     24:w               {Compacted}
        mov (16|M0)              r184.0<1>:f   r130.0<1;1,0>:d                  {Compacted}
        shr (16|M0)              r186.0<1>:ud  r77.0<0;1,0>:ud   r226.0<1;1,0>:d 
        and (16|M0)              r52.0<1>:d    r52.0<1;1,0>:d    48:w               {Compacted}
        asr (16|M0)              r150.0<1>:d   r150.0<1;1,0>:d   24:w               {Compacted}
        shl (16|M0)              r168.0<1>:d   r166.0<1;1,0>:d   r168.0<1;1,0>:d  {Compacted}
        asr (16|M0)              r66.0<1>:d    r66.0<1;1,0>:d    24:w               {Compacted}
        bfn.0xF8 (16|M0)         r164.0<1>:ud  r158.0<1;0>:ud    r179.6<0;0>:ud    r164.0<1>:ud     // s0&s1|s2
        shl (16|M0)              r162.0<1>:d   r160.0<1;1,0>:d   r162.0<1;1,0>:d  {Compacted}
        sync.nop                             null                             {Compacted,$6.dst}
        mul (16|M0)              r176.0<1>:f   r116.0<1;1,0>:f   r176.0<1;1,0>:f  {Compacted,F@5}
        mov (16|M0)              r190.0<1>:f   r202.0<1;1,0>:d                  {Compacted}
        mov (16|M0)              r200.0<1>:f   r22.0<1;1,0>:d                   {Compacted}
        sync.nop                             null                             {Compacted,$5.dst}
        mul (16|M0)              acc2.0<1>:f   r108.0<1;1,0>:f   r174.0<1;1,0>:f  {Compacted,F@7}
        asr (16|M0)              r72.0<1>:d    r72.0<1;1,0>:d    24:w               {Compacted,I@7}
        mad (16|M0)              acc4.0<1>:f   r172.0<1;0>:f     r82.0<1;0>:f      r180.0<1>:f      {Compacted,F@7}
        mov (16|M0)              r204.0<1>:f   r42.0<1;1,0>:d                   {Compacted,I@7}
        asr (16|M0)              r132.0<1>:d   r132.0<1;1,0>:d   24:w               {Compacted,I@7}
        mov (16|M0)              r194.0<1>:f   r4.0<1;1,0>:d                    {Compacted,I@7}
        mad (16|M0)              acc6.0<1>:f   r154.0<1;0>:f     r90.0<1;0>:f      r184.0<1>:f      {Compacted,F@7}
        bfn.0xF8 (16|M0)         r52.0<1>:ud   r186.0<1;0>:ud    r179.6<0;0>:ud    r52.0<1>:ud      {I@7} // s0&s1|s2
        mov (16|M0)              r18.0<1>:f    r150.0<1;1,0>:d                  {Compacted,I@7}
        asr (16|M0)              r168.0<1>:d   r168.0<1;1,0>:d   24:w               {Compacted,I@7}
        mov (16|M0)              r208.0<1>:f   r66.0<1;1,0>:d                   {Compacted,I@7}
        add (16|M0)              r164.0<1>:d   r164.0<1;1,0>:d   -32:w               {Compacted,I@6}
        asr (16|M0)              r162.0<1>:d   r162.0<1;1,0>:d   24:w               {Compacted,I@6}
        mad (16|M0)              r20.0<1>:f    acc2.0<1;0>:f     r106.0<1;0>:f     r200.0<1>:f      {F@7}
        mov (16|M0)              r216.0<1>:f   r72.0<1;1,0>:d                   {Compacted,I@6}
        mad (16|M0)              acc4.0<1>:f   acc4.0<1;0>:f     r80.0<1;0>:f      r190.0<1>:f     
        mad (16|M0)              acc2.0<1>:f   r176.0<1;0>:f     r114.0<1;0>:f     r204.0<1>:f      {Compacted,F@7}
        mov (16|M0)              r10.0<1>:f    r132.0<1;1,0>:d                  {Compacted,I@5}
        mad (16|M0)              r4.0<1>:f     acc6.0<1;0>:f     r88.0<1;0>:f      r194.0<1>:f      {F@7}
        add (16|M0)              r52.0<1>:d    r52.0<1;1,0>:d    -32:w               {Compacted,I@4}
(W)     mov (1|M0)               r26.0<1>:f    r54.0<0;1,0>:hf                 
        mov (16|M0)              r36.0<1>:f    r168.0<1;1,0>:d                  {Compacted,I@4}
        mov (16|M0)              r24.0<1>:f    r164.0<1;1,0>:d                  {Compacted,I@3}
        mov (16|M0)              r32.0<1>:f    r162.0<1;1,0>:d                  {Compacted,I@2}
        mad (16|M0)              r28.0<1>:f    acc4.0<1;0>:f     r78.0<1;0>:f      r208.0<1>:f      {F@7}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r112.0<1;0>:f     r18.0<1>:f      
        mad (16|M0)              acc6.0<1>:f   r20.0<1;0>:f      r104.0<1;0>:f     r10.0<1>:f       {Compacted,F@7}
        mad (16|M0)              acc4.0<1>:f   r4.0<1;0>:f       r86.0<1;0>:f      r216.0<1>:f      {Compacted,F@7}
        mov (16|M0)              r48.0<1>:f    r52.0<1;1,0>:d                   {Compacted,I@1}
        mul (16|M0)              r46.0<1>:f    r26.0<0;1,0>:f    r24.0<1;1,0>:f   {Compacted,F@7}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r110.0<1;0>:f     r36.0<1>:f      
        mad (16|M0)              acc6.0<1>:f   acc6.0<1;0>:f     r102.0<1;0>:f     r32.0<1>:f       {F@7}
        add (16|M0)              acc4.0<1>:f   r28.0<1;1,0>:f    acc4.0<1;1,0>:f  {F@7}
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r179.7<0;1,0>:ud  r179.1<0;1,0>:ud
        mul (16|M0)              r58.0<1>:f    r26.0<0;1,0>:f    r48.0<1;1,0>:f   {Compacted,F@5}
        add (16|M0)              acc2.0<1>:f   acc6.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mad (16|M0)              acc4.0<1>:f   r218.0<1;0>:f     acc4.0<1;0>:f     r46.0<1>:f       {Compacted,F@6}
(W)     mov (1|M0)               r62.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        mad (16|M0)              r218.0<1>:f   acc4.0<1;0>:f     acc2.0<1;0>:f     r58.0<1>:f       {F@3}
(W)     add (1|M0)               r179.2<1>:ud  r62.0<0;1,0>:ud   r179.2<0;1,0>:ud {I@1}
(~f1.0) goto (16|M0)                         L4968                  L4968                
L4936:
(W)     mov (1|M0)               r183.1<1>:d   r238.0<0;1,0>:d                 
(W)     jmpi                                 L728                                
L4968:
        join (16|M0)                         L5208                                
L4984:
(W)     mov (16|M0)              r2.0<1>:ud    0x0:ud                             
        mov (16|M0)              r2.0<1>:ud    r218.0<1;1,0>:ud                 {F@1}
        cmp (16|M0)   (eq)f1.1   null<1>:w     r182.0<1;1,0>:w   0:w              
(W)     add (8|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,I@2}
(W)     mov (4|M0)               r5.0<1>:ud    r4.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r6.0<1>:f     r4.0<1;1,0>:f     r5.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r7.0<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r7.1<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r240.0<1>:f   r7.0<0;1,0>:f     r7.1<0;1,0>:f    {Compacted,F@1}
(~f1.1) goto (16|M0)                         L5208                  L5208                
L5120:
(W)     shl (1|M0)               r2.0<1>:d     r179.0<0;1,0>:d   2:w               {Compacted}
(W)     shr (1|M0)               r3.0<1>:ud    r179.0<0;1,0>:ud  30:w              
(W)     addc (1|M0)              r4.0<1>:ud    r2.0<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r4.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r6.1<2>:ud    r5.0<0;0>:ud      r3.0<0;0>:ud      r1.5<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r6      r240:1  0x0            0x02008584           {A@1,$7} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L5208:
        join (16|M0)                         L5224                                
L5224:
(W)     mov (8|M0)               r255.0<1>:f   r178.0<1;1,0>:f                  {Compacted}
(W)     send.gtwy (1|M0)         null     r255    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L5248:
(W)     mov (16|M0)              null<1>:ud    0xB09C1674:ud                             
(W)     mov (16|M0)              null<1>:ud    0xE04ACE3D:ud                             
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
