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
(W)     mov (8|M0)               r89.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     mov (16|M0)              a0.0<1>:uw    0x0:uw                              {A@1}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r1.0<1;1,0>:uw    0x100:uw              {A@1}
(W)     mov (1|M0)               r90.0<1>:d    r89.1<0;1,0>:d                   {I@4}
(~f1.0) goto (8|M0)                          L928                  L928                
L368:
        and (8|M0)               r2.0<1>:w     r1.0<1;1,0>:w     15:w              
(W)     mov (1|M0)               r5.4<1>:f     5.310016e-16:f                               {$2.dst}
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r2.0<1;1,0>:uw    0xC:uw              {I@1}
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r2.0<1;1,0>:uw    0x8:uw             
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r2.0<1;1,0>:uw    0x4:uw             
        shl (8|M0)               r91.0<1>:w    r1.0<1;1,0>:w     3:w              
        shr (8|M0)               r3.0<1>:uw    r1.0<1;1,0>:uw    1:w               {$1.dst}
(W)     mov (1|M0)               r8.0<1>:hf    0x18:hf                             
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0xC0:uw             
(f1.0)  sel (8|M0)               r6.0<1>:d     r5.4<0;1,0>:d     1901675829:d               {F@2}
(f0.1)  mov (8|M0)               r6.0<1>:f     0xF6EADDCF:f                               {I@1}
(f0.0)  mov (8|M0)               r6.0<1>:f     0xBFAD9881:f                              
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0x80:uw              {F@2}
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0x40:uw              {F@1}
        bfn.0x78 (8|M0)          r9.0<1>:uw    r91.0<1;0>:uw     r8.0<0;0>:w       24:w               // (~s0|~s1)^~s2
        bfn.0x78 (8|M0)          r11.0<1>:uw   r3.0<1;0>:uw      r8.0<0;0>:w       24:w               // (~s0|~s1)^~s2
(f1.1)  sel (8|M0)               r10.0<1>:d    r5.4<0;1,0>:d     1901675829:d              
        shl (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     r9.0<1;1,0>:uw   {I@3}
(f0.1)  mov (8|M0)               r10.0<1>:f    0xF6EADDCF:f                               {I@2}
        mov (8|M0)               r92.0<1>:d    r11.0<1;1,0>:uw                 
(f0.0)  mov (8|M0)               r10.0<1>:f    0xBFAD9881:f                              
        asr (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     24:w               {Compacted,I@2}
        shl (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    r92.0<1;1,0>:d   {Compacted,A@1}
        mov (8|M0)               r93.0<1>:f    r6.0<1;1,0>:d                    {Compacted,I@2}
        asr (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    24:w               {Compacted,I@1}
        mov (8|M0)               r13.0<1>:f    r94.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r14.0<1>:ud   r91.0<1;1,0>:uw                 
        mov (8|M0)               r12.0<1>:f    r93.0<1;1,0>:f                   {Compacted,F@2}
        mov (8|M0)               r13.0<1>:f    r10.0<1;1,0>:d                   {Compacted,I@2}
        send.slm (8|M0)          null     r14     r12:2   0x0            0x02001504           {A@1,$3} // wr:1+2, rd:0; store.slm.d32x2.a32
(~f0.1) goto (8|M0)                          L928                  L928                
L808:
(W)     mov (1|M0)               r2.0<1>:f     5.310016e-16:f                              
        or (8|M0)                r6.0<1>:w     r91.0<1;1,0>:w    1024:w              
(f0.0)  sel (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     1901675829:d               {F@1}
        mov (8|M0)               r7.0<1>:ud    r6.0<1;1,0>:uw                   {I@2}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   r92.0<1;1,0>:d  
        shr (8|M0)               r3.0<1>:ud    r3.0<1;1,0>:ud    24:w               {I@1}
        mov (8|M0)               r94.0<1>:f    r3.0<1;1,0>:ud                   {Compacted,I@1}
        send.slm (8|M0)          null     r7      r93:2   0x0            0x02001504           {A@1,$4} // wr:1+2, rd:0; store.slm.d32x2.a32
L928:
        join (8|M0)                          L944                                
L944:
(W)     send.slm (1|M0)          r2       r89     null:0  0x0            0x0210001F           {$5} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$1.dst}
(W)     mov (2|M0)               r3.10<1>:ub   r89.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$5.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$6} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     shl (1|M0)               r5.4<1>:d     r90.0<0;1,0>:d    7:w               {Compacted,$2.dst}
(W)     shl (1|M0)               r6.0<1>:d     r89.8<0;1,0>:ub   3:w              
(W)     add (1|M0)               r90.1<1>:d    r5.4<0;1,0>:d     r6.0<0;1,0>:d    {I@1}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r90.1<0;1,0>:ud   r5.3<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L5496                  L5496                
L1104:
(W)     mov (1|M0)               r90.2<1>:d    r89.6<0;1,0>:d                  
(W)     shr (1|M0)               r90.3<1>:ud   r5.2<0;1,0>:ud    8:w              
(W)     shl (1|M0)               r2.0<1>:d     r90.2<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r3.0<1>:ud    r90.2<0;1,0>:ud   30:w               {$6.src}
(W)     addc (1|M0)              r6.0<1>:ud    r2.0<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r90.3<0;1,0>:d    0:w              
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$4.src}
(W)     mov (1|M0)               r8.0<2>:f     r6.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r8.1<2>:ud    r7.0<0;0>:ud      r3.0<0;0>:ud      r4.7<0>:ud       {I@1}
(W)     mov (8|M0)               r95.0<1>:w    0x76543210:v                              
(W)     send.ugm (1|M0)          r9       r8      null:0  0x0            0x02108580           {A@1,$7} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r9.0<0;1,0>:ud    r5.6<0;1,0>:uw   {$7.dst}
(W)     mach (1|M0)              r11.0<1>:ud   r9.0<0;1,0>:ud    r5.3<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$3.src}
(W)     addc (1|M0)              r12.0<1>:ud   r10.0<0;1,0>:ud   r90.1<0;1,0>:ud  {AccWrEn,I@1}
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shr (1|M0)               r17.0<1>:ud   r12.0<0;1,0>:ud   3:w               {I@2}
(W)     add (1|M0)               r14.0<1>:ud   r13.0<0;1,0>:ud   r11.0<0;1,0>:ud  {Compacted,I@2}
(W)     shl (1|M0)               r16.0<1>:d    r14.0<0;1,0>:d    29:w               {Compacted,I@1}
(W)     shr (1|M0)               r15.0<1>:ud   r14.0<0;1,0>:ud   3:w              
(W)     or (1|M0)                r18.0<1>:d    r17.0<0;1,0>:d    r16.0<0;1,0>:d   {Compacted,I@2}
(W)     mul (1|M0)               acc0.0<1>:ud  r18.0<0;1,0>:ud   r90.6<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r20.0<1>:ud   r18.0<0;1,0>:ud   r90.3<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r19.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r90.3<0;1,0>:ud   r15.0<0;1,0>:uw 
(W)     mach (1|M0)              r21.0<1>:d    r90.3<0;1,0>:ud   r15.0<0;1,0>:d  
(W)     mul (1|M0)               acc0.0<1>:ud  r19.0<0;1,0>:ud   0x440:uw              {I@3}
(W)     mach (1|M0)              r24.0<1>:ud   r19.0<0;1,0>:ud   0x440:ud              {AccWrEn}
(W)     add (1|M0)               r22.0<1>:d    r20.0<0;1,0>:d    r21.0<0;1,0>:d   {Compacted,I@3}
(W)     mov (1|M0)               r23.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               r25.0<1>:d    r22.0<0;1,0>:d    0x440:uw              {I@2}
(W)     addc (1|M0)              r27.0<1>:ud   r23.0<0;1,0>:ud   r4.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     add (1|M0)               r26.0<1>:d    r24.0<0;1,0>:d    r25.0<0;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r28.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r113.0<1>:ud  r23.0<0;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r113.1<1>:ud  r27.0<0;1,0>:ud                  {I@4}
(W)     mov (1|M0)               r29.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r90.4<1>:ud   r28.0<0;0>:ud     r26.0<0;0>:ud     r4.3<0>:ud       {I@4}
(W)     add3 (1|M0)              r90.5<1>:ud   r29.0<0;0>:ud     r26.0<0;0>:ud     r4.5<0>:ud       {I@2}
(~f0.1) goto (8|M0)                          L1680                  L1680                
L1640:
        mov (8|M0)               r96.0<1>:ud   0x0:ud                             
        mov (8|M0)               r97.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L1680                  L5176                
L1680:
        join (8|M0)                          L5176                                
L1696:
        shr (8|M0)               r98.0<1>:ud   r95.0<1;1,0>:uw   1:w              
        shl (8|M0)               r2.0<1>:d     r95.0<1;1,0>:uw   4:w              
(W)     mov (1|M0)               r90.6<1>:d    0:w                              
        mov (8|M0)               r97.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r96.0<1>:f    0.0:f                               {Compacted,I@6}
(W)     mov (2|M0)               r95.4<1>:d    r113.0<1;1,0>:d                 
        add (8|M0)               r99.0<1>:d    r98.0<1;1,0>:d    4:w               {Compacted,I@4}
        and (8|M0)               r100.0<1>:d   r2.0<1;1,0>:d     16:w               {Compacted,I@4}
L1792:
(W)     mov (1|M0)               r2.0<2>:d     r95.5<0;1,0>:d                   {I@3}
(W)     mov (1|M0)               r2.1<2>:d     r90.4<0;1,0>:d                  
(W)     mov (1|M0)               r3.0<2>:d     r95.4<0;1,0>:d                  
(W)     mov (2|M0)               r7.0<1>:f     r2.0<1;1,0>:f                    {Compacted,A@2}
(W)     mov (1|M0)               r3.1<2>:d     r90.5<0;1,0>:d                  
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r101     r7      null:0  0x0            0x0220D580           {$8} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (2|M0)               r8.0<1>:f     r3.0<1;1,0>:f                    {Compacted,A@1}
        shl (8|M0)               r6.0<1>:uw    r98.0<2;1,0>:uw   0x2:uw              {Compacted}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r103     r8      null:0  0x0            0x0220D580           {$9} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r6.0<1;1,0>:uw    0xCA0:uw              {A@1}
        shl (8|M0)               r10.0<1>:uw   r99.0<2;1,0>:uw   0x2:uw              {Compacted}
(W)     addc (1|M0)              r109.0<1>:ud  r95.5<0;1,0>:ud   0x40:ud              {AccWrEn}
(W)     mov (1|M0)               r91.5<1>:d    15:w                              
(W)     mov (1|M0)               r16.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r110.0<1>:ud  r95.4<0;1,0>:ud   0x40:ud              {AccWrEn}
(W)     mov (1|M0)               r91.6<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r21.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r91.7<1>:d    0:w                              
(W)     add (1|M0)               r90.7<1>:ud   r16.0<0;1,0>:ud   r90.4<0;1,0>:ud  {I@4}
(W)     add (1|M0)               r91.4<1>:ud   r21.0<0;1,0>:ud   r90.5<0;1,0>:ud  {I@3}
        mov (8|M0)               r9.0<1>:d     r[a0.0]<1,0>:d                   {$8.dst}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r10.0<1;1,0>:uw   0xCA0:uw              {A@1}
        shr (8|M0)               r14.0<1>:ud   r9.0<1;1,0>:ud    r100.0<1;1,0>:d  {I@3}
        mov (8|M0)               r17.0<1>:w    r14.0<2;1,0>:w                   {I@1}
        mov (8|M0)               r11.0<1>:d    r[a0.0]<1,0>:d                  
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r6.0<1;1,0>:uw    0xCE0:uw              {A@1}
        shr (8|M0)               r19.0<1>:ud   r11.0<1;1,0>:ud   r100.0<1;1,0>:d  {I@3}
        mov (8|M0)               r105.0<1>:f   r17.0<1;1,0>:hf                 
        and (8|M0)               r107.0<1>:d   r19.0<1;1,0>:d    0xFFFF:uw              {I@1}
        mov (8|M0)               r12.0<1>:d    r[a0.0]<1,0>:d                   {$9.dst}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r10.0<1;1,0>:uw   0xCE0:uw              {A@1}
        shr (8|M0)               r15.0<1>:ud   r12.0<1;1,0>:ud   r100.0<1;1,0>:d  {I@3}
        mov (8|M0)               r18.0<1>:w    r15.0<2;1,0>:w                   {I@1}
        mov (8|M0)               r13.0<1>:d    r[a0.0]<1,0>:d                  
        shr (8|M0)               r20.0<1>:ud   r13.0<1;1,0>:ud   r100.0<1;1,0>:d  {I@1}
        mov (8|M0)               r106.0<1>:f   r18.0<1;1,0>:hf                 
        and (8|M0)               r108.0<1>:d   r20.0<1;1,0>:d    0xFFFF:uw              {I@1}
L2408:
(W)     addc (1|M0)              r2.0<1>:ud    r4.0<0;1,0>:ud    0x20:ud              {AccWrEn}
(W)     shl (1|M0)               r9.0<1>:d     r91.7<0;1,0>:d    7:w               {Compacted}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r6.0<1>:ud    r4.0<0;1,0>:ud    0x40:ud              {AccWrEn}
(W)     mov (2|M0)               r27.0<1>:f    r4.0<1;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r8.0<1>:ud    r4.0<0;1,0>:ud    0x60:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r28      r27     null:0  0x0            0x0210C580           {$10} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r11.0<1>:ud   r109.0<0;1,0>:ud  r9.0<0;1,0>:ud   {AccWrEn,I@6}
(W)     mov (1|M0)               r30.0<2>:f    r6.0<0;1,0>:f                    {Compacted,I@5}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r13.0<1>:ud   r110.0<0;1,0>:ud  r9.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r15.0<2>:f    r11.0<0;1,0>:f                   {Compacted,I@3}
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r15.1<2>:ud   r12.0<0;1,0>:ud   r90.7<0;1,0>:ud  {I@3}
(W)     mov (1|M0)               r16.0<2>:f    r13.0<0;1,0>:f                   {Compacted,I@3}
(W)     add (1|M0)               r16.1<2>:ud   r14.0<0;1,0>:ud   r91.4<0;1,0>:ud  {I@2}
(W)     mov (2|M0)               r17.0<1>:f    r15.0<1;1,0>:f                   {Compacted,A@2}
(W)     mov (2|M0)               r18.0<1>:f    r16.0<1;1,0>:f                   {Compacted,A@1}
(W)     send.ugm (1|M0)          r19      r17     null:0  0x0            0x0240E580           {A@2,$11} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     send.ugm (1|M0)          r23      r18     null:0  0x0            0x0240E580           {A@1,$12} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r30.1<2>:ud   r7.0<0;1,0>:ud    r4.1<0;1,0>:ud  
(W)     mov (1|M0)               r34.0<2>:f    r2.0<0;1,0>:f                    {Compacted}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r32      r30     null:0  0x0            0x0210C580           {$13} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     add (1|M0)               r34.1<2>:ud   r3.0<0;1,0>:ud    r4.1<0;1,0>:ud  
(W)     mov (1|M0)               r38.0<2>:f    r8.0<0;1,0>:f                    {Compacted}
(W)     send.ugm (1|M0)          r37      r34     null:0  0x0            0x0210C580           {A@1,$14} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     add (1|M0)               r38.1<2>:ud   r10.0<0;1,0>:ud   r4.1<0;1,0>:ud  
(W)     shl (1|M0)               r72.0<1>:d    r91.7<0;1,0>:d    2:w               {Compacted}
(W)     send.ugm (1|M0)          r40      r38     null:0  0x0            0x0210C580           {A@1,$15} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r91.7<0;1,0>:ud   0x7:uw             
        shl (8|M0)               r35.0<1>:d    r19.0<1;1,0>:d    3:w               {Compacted,$11.dst}
        shl (8|M0)               r36.0<1>:d    r23.0<1;1,0>:d    3:w               {Compacted,$12.dst}
        and (8|M0)               r35.0<1>:d    r35.0<1;1,0>:d    2040:w               {Compacted,I@2}
        and (8|M0)               r36.0<1>:d    r36.0<1;1,0>:d    2040:w               {Compacted,I@2}
        send.slm (8|M0)          r42      r35     null:0  0x0            0x02201500           {A@2,$0} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r46      r36     null:0  0x0            0x02201500           {A@1,$1} // wr:1+0, rd:2; load.slm.d32x2.a32
        shr (8|M0)               r48.0<1>:ud   r19.0<1;1,0>:ud   5:w              
        shr (8|M0)               r49.0<1>:ud   r23.0<1;1,0>:ud   5:w              
        and (8|M0)               r48.0<1>:d    r48.0<1;1,0>:d    2040:w               {Compacted,I@2}
        and (8|M0)               r49.0<1>:d    r49.0<1;1,0>:d    2040:w               {Compacted,I@2}
        send.slm (8|M0)          r50      r48     null:0  0x0            0x02201500           {A@2,$2} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r54      r49     null:0  0x0            0x02201500           {A@1,$3} // wr:1+0, rd:2; load.slm.d32x2.a32
        shr (8|M0)               r56.0<1>:ud   r19.0<1;1,0>:ud   13:w              
        shr (8|M0)               r57.0<1>:ud   r23.0<1;1,0>:ud   13:w              
        and (8|M0)               r56.0<1>:d    r56.0<1;1,0>:d    2040:w               {Compacted,I@2}
        and (8|M0)               r57.0<1>:d    r57.0<1;1,0>:d    2040:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$0.dst}
        mad (8|M0)               acc0.0<1>:f   r91.6<0;0>:f      r42.0<1;0>:f      r28.0<0>:f       {Compacted,$10.dst}
        mad (8|M0)               acc1.0<1>:f   r91.6<0;0>:f      r46.0<1;0>:f      r28.0<0>:f       {Compacted,$1.dst}
        sync.nop                             null                             {Compacted,I@2}
        send.slm (8|M0)          r70      r56     null:0  0x0            0x02201500           {$4} // wr:1+0, rd:2; load.slm.d32x2.a32
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r74      r57     null:0  0x0            0x02201500           {$5} // wr:1+0, rd:2; load.slm.d32x2.a32
        shr (8|M0)               r76.0<1>:ud   r19.0<1;1,0>:ud   21:w              
        shr (8|M0)               r77.0<1>:ud   r23.0<1;1,0>:ud   21:w              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r43.0<1;0>:f      r32.0<0>:f       {Compacted,$13.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r47.0<1;0>:f      r32.0<0>:f       {Compacted}
        and (8|M0)               r76.0<1>:d    r76.0<1;1,0>:d    2040:w               {Compacted,I@2}
        and (8|M0)               r77.0<1>:d    r77.0<1;1,0>:d    2040:w               {Compacted,I@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r50.0<1;0>:f      r28.1<0>:f       {Compacted,$2.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r54.0<1;0>:f      r28.1<0>:f       {Compacted,$3.dst}
        sync.nop                             null                             {Compacted,I@2}
        send.slm (8|M0)          r82      r76     null:0  0x0            0x02201500           {$6} // wr:1+0, rd:2; load.slm.d32x2.a32
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r86      r77     null:0  0x0            0x02201500           {$7} // wr:1+0, rd:2; load.slm.d32x2.a32
        shl (8|M0)               r88.0<1>:d    r20.0<1;1,0>:d    3:w               {Compacted}
        shl (8|M0)               r2.0<1>:d     r24.0<1;1,0>:d    3:w               {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r51.0<1;0>:f      r32.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r55.0<1;0>:f      r32.1<0>:f       {Compacted}
        and (8|M0)               r88.0<1>:d    r88.0<1;1,0>:d    2040:w               {Compacted,I@2}
        and (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     2040:w               {Compacted,I@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r70.0<1;0>:f      r28.2<0>:f       {Compacted,$4.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r74.0<1;0>:f      r28.2<0>:f       {Compacted,$5.dst}
        sync.nop                             null                             {Compacted,I@2}
        sync.nop                             null                             {Compacted,$15.src}
        send.slm (8|M0)          r38      r88     null:0  0x0            0x02201500           {$8} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r42      r2      null:0  0x0            0x02201500           {A@1,$9} // wr:1+0, rd:2; load.slm.d32x2.a32
        shr (8|M0)               r44.0<1>:ud   r20.0<1;1,0>:ud   5:w              
        shr (8|M0)               r45.0<1>:ud   r24.0<1;1,0>:ud   5:w              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r71.0<1;0>:f      r32.2<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r75.0<1;0>:f      r32.2<0>:f       {Compacted}
        and (8|M0)               r44.0<1>:d    r44.0<1;1,0>:d    2040:w               {Compacted,I@2}
        and (8|M0)               r45.0<1>:d    r45.0<1;1,0>:d    2040:w               {Compacted,I@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r82.0<1;0>:f      r28.3<0>:f       {Compacted,$6.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r86.0<1;0>:f      r28.3<0>:f       {Compacted,$7.dst}
        send.slm (8|M0)          r50      r44     null:0  0x0            0x02201500           {A@2,$10} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r54      r45     null:0  0x0            0x02201500           {A@1,$11} // wr:1+0, rd:2; load.slm.d32x2.a32
        shr (8|M0)               r56.0<1>:ud   r20.0<1;1,0>:ud   13:w              
        shr (8|M0)               r57.0<1>:ud   r24.0<1;1,0>:ud   13:w              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r83.0<1;0>:f      r32.3<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r87.0<1;0>:f      r32.3<0>:f       {Compacted}
        and (8|M0)               r56.0<1>:d    r56.0<1;1,0>:d    2040:w               {Compacted,I@2}
        and (8|M0)               r57.0<1>:d    r57.0<1;1,0>:d    2040:w               {Compacted,I@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r38.0<1;0>:f      r28.4<0>:f       {Compacted,$8.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r42.0<1;0>:f      r28.4<0>:f       {Compacted,$9.dst}
        send.slm (8|M0)          r70      r56     null:0  0x0            0x02201500           {A@2,$12} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r74      r57     null:0  0x0            0x02201500           {A@1,$13} // wr:1+0, rd:2; load.slm.d32x2.a32
        shr (8|M0)               r76.0<1>:ud   r20.0<1;1,0>:ud   21:w              
        shr (8|M0)               r77.0<1>:ud   r24.0<1;1,0>:ud   21:w              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r39.0<1;0>:f      r32.4<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r43.0<1;0>:f      r32.4<0>:f       {Compacted}
        and (8|M0)               r76.0<1>:d    r76.0<1;1,0>:d    2040:w               {Compacted,I@2}
        and (8|M0)               r77.0<1>:d    r77.0<1;1,0>:d    2040:w               {Compacted,I@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r50.0<1;0>:f      r28.5<0>:f       {Compacted,$10.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r54.0<1;0>:f      r28.5<0>:f       {Compacted,$11.dst}
        send.slm (8|M0)          r82      r76     null:0  0x0            0x02201500           {A@2,$0} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r86      r77     null:0  0x0            0x02201500           {A@1,$1} // wr:1+0, rd:2; load.slm.d32x2.a32
        shl (8|M0)               r88.0<1>:d    r21.0<1;1,0>:d    3:w               {Compacted}
        shl (8|M0)               r2.0<1>:d     r25.0<1;1,0>:d    3:w               {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r51.0<1;0>:f      r32.5<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r55.0<1;0>:f      r32.5<0>:f       {Compacted}
        and (8|M0)               r88.0<1>:d    r88.0<1;1,0>:d    2040:w               {Compacted,I@2}
        and (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     2040:w               {Compacted,I@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r70.0<1;0>:f      r28.6<0>:f       {Compacted,$12.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r74.0<1;0>:f      r28.6<0>:f       {Compacted,$13.dst}
        sync.nop                             null                             {Compacted,I@2}
        send.slm (8|M0)          r30      r88     null:0  0x0            0x02201500           {$2} // wr:1+0, rd:2; load.slm.d32x2.a32
        sync.nop                             null                             {Compacted,I@1}
        sync.nop                             null                             {Compacted,$14.src}
        send.slm (8|M0)          r34      r2      null:0  0x0            0x02201500           {$3} // wr:1+0, rd:2; load.slm.d32x2.a32
        shr (8|M0)               r36.0<1>:ud   r21.0<1;1,0>:ud   5:w              
        shr (8|M0)               r38.0<1>:ud   r25.0<1;1,0>:ud   5:w               {F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r71.0<1;0>:f      r32.6<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r75.0<1;0>:f      r32.6<0>:f       {Compacted}
        and (8|M0)               r36.0<1>:d    r36.0<1;1,0>:d    2040:w               {Compacted,I@2}
        and (8|M0)               r38.0<1>:d    r38.0<1;1,0>:d    2040:w               {Compacted,I@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r82.0<1;0>:f      r28.7<0>:f       {Compacted,$0.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r86.0<1;0>:f      r28.7<0>:f       {Compacted,$1.dst}
        sync.nop                             null                             {Compacted,I@2}
        send.slm (8|M0)          r46      r36     null:0  0x0            0x02201500           {$4} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r50      r38     null:0  0x0            0x02201500           {A@1,$5} // wr:1+0, rd:2; load.slm.d32x2.a32
        shr (8|M0)               r52.0<1>:ud   r21.0<1;1,0>:ud   13:w              
        shr (8|M0)               r53.0<1>:ud   r25.0<1;1,0>:ud   13:w              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r83.0<1;0>:f      r32.7<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r87.0<1;0>:f      r32.7<0>:f       {Compacted}
        and (8|M0)               r52.0<1>:d    r52.0<1;1,0>:d    2040:w               {Compacted,I@2}
        and (8|M0)               r53.0<1>:d    r53.0<1;1,0>:d    2040:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$2.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r30.0<1;0>:f      r37.0<0>:f       {Compacted,$14.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r34.0<1;0>:f      r37.0<0>:f       {Compacted,$3.dst}
        sync.nop                             null                             {Compacted,I@2}
        send.slm (8|M0)          r58      r52     null:0  0x0            0x02201500           {$6} // wr:1+0, rd:2; load.slm.d32x2.a32
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r62      r53     null:0  0x0            0x02201500           {$7} // wr:1+0, rd:2; load.slm.d32x2.a32
        shr (8|M0)               r64.0<1>:ud   r21.0<1;1,0>:ud   21:w              
        shr (8|M0)               r65.0<1>:ud   r25.0<1;1,0>:ud   21:w              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r31.0<1;0>:f      r40.0<0>:f       {Compacted,$15.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r35.0<1;0>:f      r40.0<0>:f       {Compacted}
        and (8|M0)               r64.0<1>:d    r64.0<1;1,0>:d    2040:w               {Compacted,I@2}
        and (8|M0)               r65.0<1>:d    r65.0<1;1,0>:d    2040:w               {Compacted,I@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r46.0<1;0>:f      r37.1<0>:f       {Compacted,$4.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r50.0<1;0>:f      r37.1<0>:f       {Compacted,$5.dst}
        sync.nop                             null                             {Compacted,I@2}
        send.slm (8|M0)          r78      r64     null:0  0x0            0x02201500           {$8} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r82      r65     null:0  0x0            0x02201500           {A@1,$9} // wr:1+0, rd:2; load.slm.d32x2.a32
        shl (8|M0)               r84.0<1>:d    r22.0<1;1,0>:d    3:w               {Compacted}
        shl (8|M0)               r85.0<1>:d    r26.0<1;1,0>:d    3:w               {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r47.0<1;0>:f      r40.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r51.0<1;0>:f      r40.1<0>:f       {Compacted}
        and (8|M0)               r84.0<1>:d    r84.0<1;1,0>:d    2040:w               {Compacted,I@2}
        and (8|M0)               r85.0<1>:d    r85.0<1;1,0>:d    2040:w               {Compacted,I@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r58.0<1;0>:f      r37.2<0>:f       {Compacted,$6.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r62.0<1;0>:f      r37.2<0>:f       {Compacted,$7.dst}
        sync.nop                             null                             {Compacted,I@2}
        send.slm (8|M0)          r14      r84     null:0  0x0            0x02201500           {$10} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r30      r85     null:0  0x0            0x02201500           {A@1,$11} // wr:1+0, rd:2; load.slm.d32x2.a32
        shr (8|M0)               r33.0<1>:ud   r26.0<1;1,0>:ud   5:w              
        shr (8|M0)               r32.0<1>:ud   r22.0<1;1,0>:ud   5:w              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r59.0<1;0>:f      r40.2<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r63.0<1;0>:f      r40.2<0>:f       {Compacted}
        and (8|M0)               r33.0<1>:d    r33.0<1;1,0>:d    2040:w               {Compacted,I@2}
        and (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    2040:w               {Compacted,I@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r78.0<1;0>:f      r37.3<0>:f       {Compacted,$8.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r82.0<1;0>:f      r37.3<0>:f       {Compacted,$9.dst}
        send.slm (8|M0)          r50      r33     null:0  0x0            0x02201500           {A@2,$12} // wr:1+0, rd:2; load.slm.d32x2.a32
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r46      r32     null:0  0x0            0x02201500           {$13} // wr:1+0, rd:2; load.slm.d32x2.a32
        shr (8|M0)               r52.0<1>:ud   r22.0<1;1,0>:ud   13:w              
        shr (8|M0)               r53.0<1>:ud   r26.0<1;1,0>:ud   13:w              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r79.0<1;0>:f      r40.3<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r83.0<1;0>:f      r40.3<0>:f       {Compacted}
        and (8|M0)               r52.0<1>:d    r52.0<1;1,0>:d    2040:w               {Compacted,I@2}
        and (8|M0)               r53.0<1>:d    r53.0<1;1,0>:d    2040:w               {Compacted,I@2}
(W)     shl (1|M0)               r56.0<1>:d    r91.7<0;1,0>:d    1:w               {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r37.4<0>:f       {Compacted,$10.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r30.0<1;0>:f      r37.4<0>:f       {Compacted,$11.dst}
        send.slm (8|M0)          r62      r52     null:0  0x0            0x02201500           {A@3,$14} // wr:1+0, rd:2; load.slm.d32x2.a32
        sync.nop                             null                             {Compacted,I@2}
        send.slm (8|M0)          r66      r53     null:0  0x0            0x02201500           {$15} // wr:1+0, rd:2; load.slm.d32x2.a32
        shr (8|M0)               r68.0<1>:ud   r22.0<1;1,0>:ud   21:w              
        shr (8|M0)               r69.0<1>:ud   r26.0<1;1,0>:ud   21:w              
        shr (8|M0)               r60.0<1>:ud   r107.0<1;1,0>:ud  r56.0<0;1,0>:d   {I@3}
        shr (8|M0)               r61.0<1>:ud   r108.0<1;1,0>:ud  r56.0<0;1,0>:d  
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r15.0<1;0>:f      r40.4<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r31.0<1;0>:f      r40.4<0>:f       {Compacted}
        and (8|M0)               r68.0<1>:d    r68.0<1;1,0>:d    2040:w               {Compacted,I@4}
        and (8|M0)               r69.0<1>:d    r69.0<1;1,0>:d    2040:w               {Compacted,I@4}
        shl (8|M0)               r60.0<1>:d    r60.0<1;1,0>:d    4:w               {Compacted,I@4}
        shl (8|M0)               r61.0<1>:d    r61.0<1;1,0>:d    4:w               {Compacted,I@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r46.0<1;0>:f      r37.5<0>:f       {Compacted,$13.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r50.0<1;0>:f      r37.5<0>:f       {Compacted,$12.dst}
        send.slm (8|M0)          r82      r68     null:0  0x0            0x02201500           {A@4,$0} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r86      r69     null:0  0x0            0x02201500           {A@3,$1} // wr:1+0, rd:2; load.slm.d32x2.a32
        shr (8|M0)               acc2.0<1>:ud  r102.0<1;1,0>:ud  r72.0<0;1,0>:d  
        shr (8|M0)               r78.0<1>:ud   r104.0<1;1,0>:ud  r72.0<0;1,0>:d  
        and (8|M0)               r60.0<1>:d    r60.0<1;1,0>:d    48:w               {Compacted,I@4}
        and (8|M0)               r61.0<1>:d    r61.0<1;1,0>:d    48:w               {Compacted,I@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r47.0<1;0>:f      r40.5<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r51.0<1;0>:f      r40.5<0>:f       {Compacted}
        bfn.0xF8 (8|M0)          r60.0<1>:ud   acc2.0<1;0>:ud    r91.5<0;0>:ud     r60.0<1>:ud      {I@2} // s0&s1|s2
        bfn.0xF8 (8|M0)          r61.0<1>:ud   r78.0<1;0>:ud     r91.5<0;0>:ud     r61.0<1>:ud      {I@2} // s0&s1|s2
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r62.0<1;0>:f      r37.6<0>:f       {Compacted,$14.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r66.0<1;0>:f      r37.6<0>:f       {Compacted,$15.dst}
        add (8|M0)               r60.0<1>:d    r60.0<1;1,0>:d    -32:w               {Compacted,I@2}
        add (8|M0)               r61.0<1>:d    r61.0<1;1,0>:d    -32:w               {Compacted,I@2}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     r63.0<1;0>:f      r40.6<0>:f       {Compacted}
        mad (8|M0)               r8.0<1>:f     acc1.0<1;0>:f     r67.0<1;0>:f      r40.6<0>:f       {Compacted}
(W)     addc (1|M0)              r15.0<1>:ud   r4.0<0;1,0>:ud    0x80:ud              {AccWrEn,A@1}
        mov (8|M0)               r11.0<1>:f    r60.0<1;1,0>:d                   {Compacted,I@3}
        mov (8|M0)               r14.0<1>:f    r61.0<1;1,0>:d                   {Compacted,I@2}
        mad (8|M0)               acc2.0<1>:f   r7.0<1;0>:f       r82.0<1;0>:f      r37.7<0>:f       {Compacted,$0.dst}
        mad (8|M0)               acc3.0<1>:f   r8.0<1;0>:f       r86.0<1;0>:f      r37.7<0>:f       {Compacted,$1.dst}
(W)     mov (1|M0)               r18.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        mul (8|M0)               r11.0<1>:f    r105.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,F@4}
        mul (8|M0)               r14.0<1>:f    r106.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,F@4}
        mad (8|M0)               acc0.0<1>:f   acc2.0<1;0>:f     r83.0<1;0>:f      r40.7<0>:f       {Compacted,A@1}
        mad (8|M0)               acc1.0<1>:f   acc3.0<1;0>:f     r87.0<1;0>:f      r40.7<0>:f       {Compacted}
(W)     mov (1|M0)               r4.0<2>:f     r15.0<0;1,0>:f                   {Compacted}
(W)     add (1|M0)               r4.1<2>:ud    r18.0<0;1,0>:ud   r4.1<0;1,0>:ud  
        mad (8|M0)               r96.0<1>:f    r96.0<1;0>:f      acc0.0<1;0>:f     r11.0<1>:f       {Compacted,F@5}
        mad (8|M0)               r97.0<1>:f    r97.0<1;0>:f      acc1.0<1;0>:f     r14.0<1>:f       {Compacted,F@5}
(~f1.1) goto (8|M0)                          L4984                  L4984                
L4952:
(W)     add (1|M0)               r91.7<1>:d    r91.7<0;1,0>:d    1:w              
(W)     jmpi                                 L2408                                
L4984:
        join (8|M0)                          L5176                                
L5000:
(W)     add (1|M0)               r90.6<1>:d    r90.6<0;1,0>:d    1:w              
(W)     addc (1|M0)              r111.0<1>:ud  r95.5<0;1,0>:ud   0x440:ud              {AccWrEn,A@1}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r90.6<0;1,0>:ud   r90.3<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r112.0<1>:ud  r95.4<0;1,0>:ud   0x440:ud              {AccWrEn}
(W)     add (1|M0)               r90.4<1>:ud   r2.0<0;1,0>:ud    r90.4<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r90.5<1>:ud   r3.0<0;1,0>:ud    r90.5<0;1,0>:ud  {I@1}
(~f0.0) goto (8|M0)                          L5176                  L5176                
L5128:
(W)     mov (1|M0)               r95.4<1>:d    r112.0<0;1,0>:d                 
(W)     mov (1|M0)               r95.5<1>:d    r111.0<0;1,0>:d                 
(W)     jmpi                                 L1792                                
L5176:
        join (8|M0)                          L5496                                
L5192:
(W)     mul (1|M0)               acc0.0<1>:ud  r90.2<0;1,0>:ud   r5.6<0;1,0>:uw  
(W)     mach (1|M0)              r8.0<1>:ud    r90.2<0;1,0>:ud   r5.3<0;1,0>:ud   {AccWrEn}
        mul (8|M0)               r2.0<1>:f     r96.0<1;1,0>:f    -1.442695e+00:f              
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,A@1}
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {$2}
(W)     addc (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r90.1<0;1,0>:ud  {AccWrEn,I@1}
        mov (8|M0)               r12.0<1>:d    r95.0<1;1,0>:uw                 
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$2.dst}
        addc (8|M0)              r13.0<1>:ud   r9.0<0;1,0>:ud    r12.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     add (1|M0)               r11.0<1>:ud   r10.0<0;1,0>:ud   r8.0<0;1,0>:ud   {Compacted,I@2}
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {$3}
        shl (8|M0)               r15.0<1>:d    r13.0<1;1,0>:d    2:w               {Compacted,I@2}
        add (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud  r11.0<0;1,0>:ud  {I@2}
        shr (8|M0)               r13.0<1>:ud   r13.0<1;1,0>:ud   30:w              
        addc (8|M0)              r16.0<1>:ud   r15.0<1;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@3}
        mul (8|M0)               acc2.0<1>:f   r96.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$3.dst}
        mov (8|M0)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        or (8|M0)                r14.0<1>:d    r14.0<1;1,0>:d    r13.0<1;1,0>:d   {Compacted,I@2}
        mul (8|M0)               r6.0<1>:f     acc2.0<1;1,0>:f   r97.0<1;1,0>:f   {Compacted}
        add3 (8|M0)              r18.1<2>:ud   r17.0<1;0>:ud     r14.0<1;0>:ud     r5.1<0>:ud       {I@1}
        mov (8|M0)               r18.0<2>:d    r16.0<1;1,0>:d                  
        send.ugm (8|M0)          null     r18     r6:1    0x0            0x04000584           {A@1,$4} // wr:2+1, rd:0; store.ugm.d32.a64
L5496:
        join (8|M0)                          L5512                                
L5512:
(W)     mov (8|M0)               r127.0<1>:f   r89.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L5536:
(W)     mov (16|M0)              null<1>:ud    0x46F50258:ud                             
(W)     mov (16|M0)              null<1>:ud    0x9E61186B:ud                             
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
