// Each SIMD8 lane l produces FP32 channels 4*l+c. A scalar 128-byte block store writes
// the four registers as words 8*c+l, consumed by dense_q5k_m16_packed's block reads.
// Norms and per-channel products match mtp_join; redundant norm work is removed and storage permuted.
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
(W)     mov (8|M0)               r68.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mov (1|M0)               r6.1<1>:d     r68.6<0;1,0>:d                   {A@1}
        shl (8|M0)               r72.0<1>:d    r1.0<1;1,0>:uw    2:w               {$0.dst}
(W)     mov (1|M0)               r70.5<1>:d    r68.1<0;1,0>:d                  
(W)     shl (1|M0)               r70.4<1>:d    r6.1<0;1,0>:d     2:w               {I@3}
(W)     mul (1|M0)               acc0.0<1>:d   r6.1<0;1,0>:d     r5.4<0;1,0>:uw  
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r72.0<1;1,0>:ud   r5.2<0;1,0>:ud   {I@4}
(W)     mach (1|M0)              r70.0<1>:d    r6.1<0;1,0>:d     r5.2<0;1,0>:d   
(W)     mul (2|M0)               acc0.0<1>:d   r70.4<1;1,0>:d    r5.4<0;1,0>:uw   {I@4}
(W)     mach (2|M0)              r90.0<1>:d    r70.4<1;1,0>:d    r5.2<0;1,0>:d   
(W)     add (1|M0)               r6.2<1>:d     r90.0<0;1,0>:d    r90.1<0;1,0>:d   {I@1}
(f0.0)  goto (8|M0)                          L520                  L520                
L480:
        mov (8|M0)               r69.0<1>:ud   0x0:ud                             
        mov (8|M0)               r71.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L520                  L1680                
L520:
        join (8|M0)                          L1680                                
L536:
        mov (8|M0)               r73.0<1>:d    r72.0<1;1,0>:d                  
        mov (8|M0)               r82.0<1>:ud   0x0:ud                             
        mov (8|M0)               r74.0<1>:ud   0x0:ud                             
        mov (8|M0)               r80.0<1>:ud   0x0:ud                             
        mov (8|M0)               r81.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r78.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r79.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r76.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r77.0<1>:f    0.0:f                               {Compacted}
L640:
        add (8|M0)               acc0.0<1>:d   r70.0<0;1,0>:d    r73.0<1;1,0>:d   {I@4}
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w              
        add (8|M0)               acc0.0<1>:d   r6.2<0;1,0>:d     r73.0<1;1,0>:d  
        add (8|M0)               r75.0<1>:d    r73.0<1;1,0>:d    512:w               {Compacted}
        send.ugm (8|M0)          r10      r2      null:0  a0.0        0x22403500           {ExBSO,A@3,$3} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$1.dst}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r75.0<1;1,0>:ud   r5.2<0;1,0>:ud   {I@3}
        send.ugm (8|M0)          r14      r3      null:0  a0.0        0x22403500           {ExBSO,A@2,$4} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$3.dst}
        mad (8|M0)               r77.0<1>:f    r77.0<1;0>:f      r10.0<1;0>:f      r10.0<1>:f       {Compacted,F@1}
        mad (8|M0)               r76.0<1>:f    r76.0<1;0>:f      r11.0<1;0>:f      r11.0<1>:f       {Compacted}
        mad (8|M0)               r79.0<1>:f    r79.0<1;0>:f      r12.0<1;0>:f      r12.0<1>:f       {Compacted}
        mad (8|M0)               r78.0<1>:f    r78.0<1;0>:f      r13.0<1;0>:f      r13.0<1>:f       {Compacted}
        mad (8|M0)               r81.0<1>:f    r81.0<1;0>:f      r14.0<1;0>:f      r14.0<1>:f       {Compacted,$4.dst}
        mad (8|M0)               r80.0<1>:f    r80.0<1;0>:f      r15.0<1;0>:f      r15.0<1>:f       {Compacted}
        mad (8|M0)               r74.0<1>:f    r74.0<1;0>:f      r16.0<1;0>:f      r16.0<1>:f       {Compacted}
        mad (8|M0)               r82.0<1>:f    r82.0<1;0>:f      r17.0<1;0>:f      r17.0<1>:f       {Compacted}
(~f1.0) goto (8|M0)                          L1616                  L1616                
L880:
        add3 (8|M0)              acc0.0<1>:d   r70.0<0;0>:d      r73.0<1;0>:d      512:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w              
        add (8|M0)               acc0.0<1>:d   r6.2<0;1,0>:d     r75.0<1;1,0>:d  
        add (8|M0)               r83.0<1>:d    r73.0<1;1,0>:d    1024:w               {Compacted}
        send.ugm (8|M0)          r10      r2      null:0  a0.0        0x22403500           {ExBSO,A@3,$5} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r83.0<1;1,0>:ud   r5.2<0;1,0>:ud   {I@3}
        send.ugm (8|M0)          r14      r3      null:0  a0.0        0x22403500           {ExBSO,A@1,$6} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mad (8|M0)               r77.0<1>:f    r77.0<1;0>:f      r10.0<1;0>:f      r10.0<1>:f       {Compacted,$5.dst}
        mad (8|M0)               r76.0<1>:f    r76.0<1;0>:f      r11.0<1;0>:f      r11.0<1>:f       {Compacted}
        mad (8|M0)               r79.0<1>:f    r79.0<1;0>:f      r12.0<1;0>:f      r12.0<1>:f       {Compacted}
        mad (8|M0)               r78.0<1>:f    r78.0<1;0>:f      r13.0<1;0>:f      r13.0<1>:f       {Compacted}
        mad (8|M0)               r81.0<1>:f    r81.0<1;0>:f      r14.0<1;0>:f      r14.0<1>:f       {Compacted,$6.dst}
        mad (8|M0)               r80.0<1>:f    r80.0<1;0>:f      r15.0<1;0>:f      r15.0<1>:f       {Compacted}
        mad (8|M0)               r74.0<1>:f    r74.0<1;0>:f      r16.0<1;0>:f      r16.0<1>:f       {Compacted}
        mad (8|M0)               r82.0<1>:f    r82.0<1;0>:f      r17.0<1;0>:f      r17.0<1>:f       {Compacted}
(~f0.1) goto (8|M0)                          L1616                  L1616                
L1112:
        add3 (8|M0)              acc0.0<1>:d   r70.0<0;0>:d      r73.0<1;0>:d      1024:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w              
        add (8|M0)               acc0.0<1>:d   r6.2<0;1,0>:d     r83.0<1;1,0>:d  
        add (8|M0)               r84.0<1>:d    r73.0<1;1,0>:d    1536:w               {Compacted}
        send.ugm (8|M0)          r10      r2      null:0  a0.0        0x22403500           {ExBSO,A@3,$7} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r84.0<1;1,0>:ud   r5.2<0;1,0>:ud   {I@3}
        send.ugm (8|M0)          r14      r3      null:0  a0.0        0x22403500           {ExBSO,A@1,$8} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mad (8|M0)               r77.0<1>:f    r77.0<1;0>:f      r10.0<1;0>:f      r10.0<1>:f       {Compacted,$7.dst}
        mad (8|M0)               r76.0<1>:f    r76.0<1;0>:f      r11.0<1;0>:f      r11.0<1>:f       {Compacted}
        mad (8|M0)               r79.0<1>:f    r79.0<1;0>:f      r12.0<1;0>:f      r12.0<1>:f       {Compacted}
        mad (8|M0)               r78.0<1>:f    r78.0<1;0>:f      r13.0<1;0>:f      r13.0<1>:f       {Compacted}
        mad (8|M0)               r81.0<1>:f    r81.0<1;0>:f      r14.0<1;0>:f      r14.0<1>:f       {Compacted,$8.dst}
        mad (8|M0)               r80.0<1>:f    r80.0<1;0>:f      r15.0<1;0>:f      r15.0<1>:f       {Compacted}
        mad (8|M0)               r74.0<1>:f    r74.0<1;0>:f      r16.0<1;0>:f      r16.0<1>:f       {Compacted}
        mad (8|M0)               r82.0<1>:f    r82.0<1;0>:f      r17.0<1;0>:f      r17.0<1>:f       {Compacted}
(~f1.1) goto (8|M0)                          L1616                  L1616                
L1344:
        add3 (8|M0)              acc0.0<1>:d   r70.0<0;0>:d      r73.0<1;0>:d      1536:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w              
        add (8|M0)               acc0.0<1>:d   r6.2<0;1,0>:d     r84.0<1;1,0>:d  
        add (8|M0)               r85.0<1>:d    r73.0<1;1,0>:d    2048:w              
        send.ugm (8|M0)          r10      r2      null:0  a0.0        0x22403500           {ExBSO,A@3,$9} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r85.0<1;1,0>:ud   r5.2<0;1,0>:ud   {I@3}
        send.ugm (8|M0)          r14      r3      null:0  a0.0        0x22403500           {ExBSO,A@1,$10} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mad (8|M0)               r77.0<1>:f    r77.0<1;0>:f      r10.0<1;0>:f      r10.0<1>:f       {Compacted,$9.dst}
        mad (8|M0)               r76.0<1>:f    r76.0<1;0>:f      r11.0<1;0>:f      r11.0<1>:f       {Compacted}
        mad (8|M0)               r79.0<1>:f    r79.0<1;0>:f      r12.0<1;0>:f      r12.0<1>:f       {Compacted}
        mad (8|M0)               r78.0<1>:f    r78.0<1;0>:f      r13.0<1;0>:f      r13.0<1>:f       {Compacted}
        mad (8|M0)               r81.0<1>:f    r81.0<1;0>:f      r14.0<1;0>:f      r14.0<1>:f       {Compacted,$10.dst}
        mad (8|M0)               r80.0<1>:f    r80.0<1;0>:f      r15.0<1;0>:f      r15.0<1>:f       {Compacted}
        mad (8|M0)               r74.0<1>:f    r74.0<1;0>:f      r16.0<1;0>:f      r16.0<1>:f       {Compacted}
        mad (8|M0)               r82.0<1>:f    r82.0<1;0>:f      r17.0<1;0>:f      r17.0<1>:f       {Compacted}
(~f1.0) goto (8|M0)                          L1616                  L1616                
L1584:
        mov (8|M0)               r73.0<1>:d    r85.0<1;1,0>:d                  
(W)     jmpi                                 L640                                
L1616:
        join (8|M0)                          L1680                                
L1632:
        add (8|M0)               acc0.0<1>:f   r77.0<1;1,0>:f    r76.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               acc1.0<1>:f   r81.0<1;1,0>:f    r80.0<1;1,0>:f   {Compacted,F@4}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r79.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r74.0<1;1,0>:f   {Compacted,F@5}
        add (8|M0)               r71.0<1>:f    acc0.0<1;1,0>:f   r78.0<1;1,0>:f   {Compacted}
        add (8|M0)               r69.0<1>:f    acc1.0<1;1,0>:f   r82.0<1;1,0>:f   {Compacted,F@6}
L1680:
        join (8|M0)                          L1696                                
L1696:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                             
(W)     mov (8|M0)               r7.0<1>:ud    0x0:ud                             
        mov (8|M0)               r2.0<1>:ud    r71.0<1;1,0>:ud                  {F@2}
        mov (8|M0)               r7.0<1>:ud    r69.0<1;1,0>:ud                  {F@1}
        mov (8|M0)               r11.0<1>:w    0x76543210:v                              
        sync.nop                             null                             {Compacted,$1.dst}
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@3}
(W)     mov (4|M0)               r8.0<1>:ud    r7.4<1;1,0>:ud                   {I@3}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r11.0<1;1,0>:w    0:w               {I@3}
(W)     add (4|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@3}
(W)     add (4|M0)               r9.0<1>:f     r7.0<1;1,0>:f     r8.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r5.0<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r5.1<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r10.0<1>:f    r9.0<0;1,0>:f     r9.2<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r10.1<1>:f    r9.1<0;1,0>:f     r9.3<0;1,0>:f   
(W)     add (1|M0)               r86.0<1>:f    r5.0<0;1,0>:f     r5.1<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r87.0<1>:f    r10.0<0;1,0>:f    r10.1<0;1,0>:f   {Compacted,F@2}
(~f0.1) goto (8|M0)                          L2016                  L2016                
L1944:
(W)     shl (1|M0)               r2.0<1>:d     r68.8<0;1,0>:ub   2:w              
(W)     mov (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f                    {Compacted,I@1}
(W)     add (1|M0)               r4.0<1>:d     r2.0<0;1,0>:d     64:w               {Compacted}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.slm (1|M0)          null     r3      r86:1   0x0            0x02008504           {$11} // wr:1+1, rd:0; store.slm.d32x1t.a32
(W)     send.slm (1|M0)          null     r4      r87:1   0x0            0x02008504           {A@1,$12} // wr:1+1, rd:0; store.slm.d32x1t.a32
L2016:
        join (8|M0)                          L2032                                
L2032:
(W)     send.slm (1|M0)          r2       r68     null:0  0x0            0x0210001F           {$13} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$11.src}
(W)     mov (2|M0)               r3.10<1>:ub   r68.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$13.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$14} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(~f0.0) goto (8|M0)                          L5152                  L5152                
L2136:
(W)     mov (1|M0)               r2.0<1>:ud    0x0:uw                             
(W)     mov (1|M0)               r3.0<1>:ud    0x40:uw                              {$14.src}
        sync.nop                             null                             {Compacted,$12.src}
(W)     send.slm (1|M0)          r4       r2      null:0  0x0            0x0210C500           {A@2,$15} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     send.slm (1|M0)          r7       r3      null:0  0x0            0x0210C500           {A@1,$0} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     mov (1|M0)               r18.0<1>:ud   0x20:uw                             
(W)     mov (1|M0)               r19.0<1>:ud   0x60:uw                             
(W)     send.slm (1|M0)          r22      r18     null:0  0x0            0x0210C500           {A@2,$1} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     send.slm (1|M0)          r23      r19     null:0  0x0            0x0210C500           {A@1,$2} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     mov (1|M0)               r30.0<1>:f    r5.2<0;1,0>:ud                   {Compacted}
(W)     add (1|M0)               r8.0<1>:f     r4.0<0;1,0>:f     0.0:f               {Compacted,$15.dst}
(W)     add (1|M0)               r9.0<1>:f     r7.0<0;1,0>:f     0.0:f               {Compacted,$0.dst}
(W)     add (1|M0)               r10.0<1>:f    r8.0<0;1,0>:f     r4.1<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r11.0<1>:f    r9.0<0;1,0>:f     r7.1<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r12.0<1>:f    r10.0<0;1,0>:f    r4.2<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r13.0<1>:f    r11.0<0;1,0>:f    r7.2<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r14.0<1>:f    r12.0<0;1,0>:f    r4.3<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r15.0<1>:f    r13.0<0;1,0>:f    r7.3<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r16.0<1>:f    r14.0<0;1,0>:f    r4.4<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r17.0<1>:f    r15.0<0;1,0>:f    r7.4<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r20.0<1>:f    r16.0<0;1,0>:f    r4.5<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r21.0<1>:f    r17.0<0;1,0>:f    r7.5<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r24.0<1>:f    r20.0<0;1,0>:f    r4.6<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r25.0<1>:f    r21.0<0;1,0>:f    r7.6<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r26.0<1>:f    r24.0<0;1,0>:f    r4.7<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r27.0<1>:f    r25.0<0;1,0>:f    r7.7<0;1,0>:f    {Compacted,F@2}
(W)     and (1|M0)    (eq)f0.0   r33.0<1>:d    r30.0<0;1,0>:d    2139095040:d              
(W)     and (1|M0)    (eq)f0.1   r34.0<1>:d    r30.0<0;1,0>:d    2139095040:d              
        sync.nop                             null                             {Compacted,$1.dst}
(W)     add (1|M0)               r28.0<1>:f    r26.0<0;1,0>:f    r22.0<0;1,0>:f   {Compacted,F@2}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     add (1|M0)               r29.0<1>:f    r27.0<0;1,0>:f    r23.0<0;1,0>:f   {Compacted,F@2}
(W)     mov (1|M0)               r37.0<1>:ud   0x4F800000:ud                             
(W)     add (1|M0)               r31.0<1>:f    r28.0<0;1,0>:f    r22.1<0;1,0>:f   {Compacted,F@2}
(W)     add (1|M0)               r32.0<1>:f    r29.0<0;1,0>:f    r23.1<0;1,0>:f   {Compacted,F@2}
(W)     cmp (1|M0)    (ge)f1.1   null<1>:ud    r33.0<0;1,0>:ud   0x64000000:ud              {I@3}
(W)     cmp (1|M0)    (ge)f1.0   null<1>:ud    r34.0<0;1,0>:ud   0x64000000:ud              {I@3}
(W&f0.0) sel (1|M0)              r40.0<1>:f    r37.0<0;1,0>:f    1.0:f               {I@3}
(W&f0.1) sel (1|M0)              r41.0<1>:f    r37.0<0;1,0>:f    1.0:f              
(W)     add (1|M0)               r35.0<1>:f    r31.0<0;1,0>:f    r22.2<0;1,0>:f   {Compacted,F@4}
(W)     add (1|M0)               r36.0<1>:f    r32.0<0;1,0>:f    r23.2<0;1,0>:f   {Compacted,F@4}
(W)     and (1|M0)    (eq)f0.0   null<1>:d     r30.0<0;1,0>:d    8388607:d               {F@4}
(W)     and (1|M0)    (eq)f0.1   null<1>:d     r30.0<0;1,0>:d    8388607:d               {F@3}
(W)     add (1|M0)               r38.0<1>:f    r35.0<0;1,0>:f    r22.3<0;1,0>:f   {Compacted,F@2}
(W)     add (1|M0)               r39.0<1>:f    r36.0<0;1,0>:f    r23.3<0;1,0>:f   {Compacted,F@2}
(W&~f1.1) sel (1|M0)             r44.0<1>:f    r40.0<0;1,0>:f    0x2F800000:f              
(W&~f1.0) sel (1|M0)             r45.0<1>:f    r41.0<0;1,0>:f    0x2F800000:f              
(W)     add (1|M0)               r42.0<1>:f    r38.0<0;1,0>:f    r22.4<0;1,0>:f   {Compacted,F@4}
(W&~f0.0) cmp (1|M0)  (eq)f0.0   null<1>:d     r33.0<0;1,0>:d    0:w              
(W)     add (1|M0)               r43.0<1>:f    r39.0<0;1,0>:f    r23.4<0;1,0>:f   {Compacted,F@4}
(W&~f0.1) cmp (1|M0)  (eq)f0.1   null<1>:d     r34.0<0;1,0>:d    0:w              
(W)     mul (1|M0)               r48.0<1>:f    r30.0<0;1,0>:f    r44.0<0;1,0>:f   {Compacted,F@4}
(W)     mul (1|M0)               r49.0<1>:f    r30.0<0;1,0>:f    r45.0<0;1,0>:f   {Compacted,F@4}
(W)     add (1|M0)               r46.0<1>:f    r42.0<0;1,0>:f    r22.5<0;1,0>:f   {Compacted,F@4}
(W)     add (1|M0)               r47.0<1>:f    r43.0<0;1,0>:f    r23.5<0;1,0>:f   {Compacted,F@4}
(W)     not (1|M0)               f0.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(W)     math.inv (1|M0)          r52.0<1>:f    r48.0<0;1,0>:f                   {@4,$3}
(W)     not (1|M0)               f1.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(W)     math.inv (1|M0)          r53.0<1>:f    r49.0<0;1,0>:f                   {@3,$4}
(W)     add (1|M0)               r50.0<1>:f    r46.0<0;1,0>:f    r22.6<0;1,0>:f   {Compacted,F@2}
(W)     add (1|M0)               r51.0<1>:f    r47.0<0;1,0>:f    r23.6<0;1,0>:f   {Compacted,F@2}
(W)     add (1|M0)               r54.0<1>:f    r50.0<0;1,0>:f    r22.7<0;1,0>:f   {Compacted,F@2}
(W)     add (1|M0)               r55.0<1>:f    r51.0<0;1,0>:f    r23.7<0;1,0>:f   {Compacted,F@2}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mul (1|M0)               r56.0<1>:f    r52.0<0;1,0>:f    r54.0<0;1,0>:f   {Compacted,F@2}
(W&f0.0) cmp (1|M0)   (eq)f0.0   null<1>:f     r54.0<0;1,0>:f    r30.0<0;1,0>:f   {I@2}
        sync.nop                             null                             {Compacted,$4.dst}
(W)     mul (1|M0)               r57.0<1>:f    r53.0<0;1,0>:f    r55.0<0;1,0>:f   {Compacted,F@3}
(W&f1.1) cmp (1|M0)   (eq)f1.1   null<1>:f     r55.0<0;1,0>:f    r30.0<0;1,0>:f   {I@1}
(W)     mul (1|M0)               r59.0<1>:f    r56.0<0;1,0>:f    r44.0<0;1,0>:f   {Compacted,F@4}
(W)     mul (1|M0)               r60.0<1>:f    r57.0<0;1,0>:f    r45.0<0;1,0>:f   {Compacted,F@3}
(W&~f0.0) sel (1|M0)             r62.0<1>:f    r59.0<0;1,0>:f    1.0:f               {F@2}
(W&~f1.1) sel (1|M0)             r63.0<1>:f    r60.0<0;1,0>:f    1.0:f               {F@2}
(W)     shl (1|M0)               r58.0<1>:d    r6.1<0;1,0>:d     3:w               {Compacted}
(W)     shl (1|M0)               r61.0<1>:d    r70.5<0;1,0>:d    1:w               {Compacted}
(W)     add (1|M0)               r66.0<1>:f    r62.0<0;1,0>:f    r5.3<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r67.0<1>:f    r63.0<0;1,0>:f    r5.3<0;1,0>:f    {Compacted,F@2}
(W)     mul (1|M0)               acc0.0<1>:d   r58.0<0;1,0>:d    r5.4<0;1,0>:uw   {Compacted,I@2}
(W)     math.rsqt (1|M0)         r6.4<1>:f     r66.0<0;1,0>:f                   {@2,$5}
(W)     mach (1|M0)              r64.0<1>:d    r58.0<0;1,0>:d    r5.2<0;1,0>:d    {Compacted}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.rsqt (1|M0)         r6.5<1>:f     r67.0<0;1,0>:f                   {$6}
(W)     mul (1|M0)               acc0.0<1>:d   r61.0<0;1,0>:d    r5.4<0;1,0>:uw   {Compacted,I@3}
(W)     mach (1|M0)              r65.0<1>:d    r61.0<0;1,0>:d    r5.2<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r6.3<1>:d     r64.0<0;1,0>:d    r65.0<0;1,0>:d   {Compacted,I@1}
L3048:
        add (8|M0)               acc0.0<1>:d   r70.0<0;1,0>:d    r72.0<1;1,0>:d  
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w              
        shl (8|M0)               r11.0<1>:d    r72.0<1;1,0>:d    2:w               {Compacted}
        sync.allwr                           ($5,$6)                
        add (8|M0)               acc0.0<1>:d   r6.3<0;1,0>:d     r72.0<1;1,0>:d   {I@5}
        send.ugm (8|M0)          r7       r2      null:0  a0.0        0x22403500           {ExBSO,A@3,$9} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               a0.2<1>:ud    r6.0<0;1,0>:d                    {A@1}
        shl (8|M0)               r20.0<1>:d    acc0.0<1;1,0>:d   2:w               {$7.src}
        add (8|M0)               acc0.0<1>:d   r6.2<0;1,0>:d     r72.0<1;1,0>:d  
        send.ugm (8|M0)          r12      r11     null:0  a0.0        0x22403500           {ExBSO,A@6,$10} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        shl (8|M0)               r25.0<1>:d    acc0.0<1;1,0>:d   2:w              
        add (8|M0)               acc0.0<1>:d   r90.1<0;1,0>:d    r72.0<1;1,0>:d  
        add (8|M0)               r88.0<1>:d    r72.0<1;1,0>:d    512:w               {Compacted}
        shl (8|M0)               r26.0<1>:d    acc0.0<1;1,0>:d   2:w              
        add3 (8|M0)              acc0.0<1>:d   r6.3<0;0>:d       r5.2<0;0>:d       r72.0<1>:d      
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r88.0<1;1,0>:ud   r5.2<0;1,0>:ud   {I@3}
        shl (8|M0)               r39.0<1>:d    acc0.0<1;1,0>:d   2:w               {$8.src}
        sync.nop                             null                             {Compacted,$9.dst}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     r6.4<0;1,0>:f    {Compacted,A@1}
        mul (8|M0)               acc1.0<1>:f   r8.0<1;1,0>:f     r6.4<0;1,0>:f    {Compacted}
        mul (8|M0)               acc2.0<1>:f   r9.0<1;1,0>:f     r6.4<0;1,0>:f    {Compacted}
        mul (8|M0)               acc3.0<1>:f   r10.0<1;1,0>:f    r6.4<0;1,0>:f    {Compacted}
        mul (8|M0)               r21.0<1>:f    acc0.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,$10.dst}
        mul (8|M0)               r22.0<1>:f    acc1.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r23.0<1>:f    acc2.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r24.0<1>:f    acc3.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted}
(W)     send.ugm (1|M0)          null     r20     r21:4   a0.2        0x2200D704           {ExBSO,A@1,$11} // wr:1+4, rd:0; store.ugm.d64x16t.a32.bss[a0.2]
        send.ugm (8|M0)          r27      r25     null:0  a0.0        0x22403500           {ExBSO,$12} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r31      r26     null:0  a0.0        0x22403500           {ExBSO,$13} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mul (8|M0)               acc0.0<1>:f   r27.0<1;1,0>:f    r6.5<0;1,0>:f    {Compacted,$12.dst}
        mul (8|M0)               acc1.0<1>:f   r28.0<1;1,0>:f    r6.5<0;1,0>:f    {Compacted}
        mul (8|M0)               acc2.0<1>:f   r29.0<1;1,0>:f    r6.5<0;1,0>:f    {Compacted}
        mul (8|M0)               acc3.0<1>:f   r30.0<1;1,0>:f    r6.5<0;1,0>:f    {Compacted}
        mul (8|M0)               r40.0<1>:f    acc0.0<1;1,0>:f   r31.0<1;1,0>:f   {Compacted,$13.dst}
        mul (8|M0)               r41.0<1>:f    acc1.0<1;1,0>:f   r32.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r42.0<1>:f    acc2.0<1;1,0>:f   r33.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r43.0<1>:f    acc3.0<1;1,0>:f   r34.0<1;1,0>:f   {Compacted}
(W)     send.ugm (1|M0)          null     r39     r40:4   a0.2        0x2200D704           {ExBSO,A@1,$14} // wr:1+4, rd:0; store.ugm.d64x16t.a32.bss[a0.2]
(~f0.1) goto (8|M0)                          L5152                  L5152                
L3584:
        add3 (8|M0)              acc0.0<1>:d   r70.0<0;0>:d      r72.0<1;0>:d      512:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w              
        shl (8|M0)               r11.0<1>:d    r88.0<1;1,0>:d    2:w               {Compacted}
        add (8|M0)               acc0.0<1>:d   r6.3<0;1,0>:d     r88.0<1;1,0>:d  
        send.ugm (8|M0)          r7       r2      null:0  a0.0        0x22403500           {ExBSO,A@3,$15} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               a0.2<1>:ud    r6.0<0;1,0>:d                    {A@1}
        shl (8|M0)               r20.0<1>:d    acc0.0<1;1,0>:d   2:w               {$11.src}
        add (8|M0)               acc0.0<1>:d   r6.2<0;1,0>:d     r88.0<1;1,0>:d  
        send.ugm (8|M0)          r12      r11     null:0  a0.0        0x22403500           {ExBSO,A@6,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        shl (8|M0)               r25.0<1>:d    acc0.0<1;1,0>:d   2:w              
        add3 (8|M0)              acc0.0<1>:d   r90.1<0;0>:d      r72.0<1;0>:d      512:w              
        add (8|M0)               r89.0<1>:d    r72.0<1;1,0>:d    1024:w               {Compacted}
        shl (8|M0)               r26.0<1>:d    acc0.0<1;1,0>:d   2:w              
        add3 (8|M0)              acc0.0<1>:d   r6.3<0;0>:d       r5.2<0;0>:d       r88.0<1>:d      
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r89.0<1;1,0>:ud   r5.2<0;1,0>:ud   {I@3}
        shl (8|M0)               r39.0<1>:d    acc0.0<1;1,0>:d   2:w               {$14.src}
        sync.nop                             null                             {Compacted,$15.dst}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     r6.4<0;1,0>:f    {Compacted,A@1}
        mul (8|M0)               acc1.0<1>:f   r8.0<1;1,0>:f     r6.4<0;1,0>:f    {Compacted}
        mul (8|M0)               acc2.0<1>:f   r9.0<1;1,0>:f     r6.4<0;1,0>:f    {Compacted}
        mul (8|M0)               acc3.0<1>:f   r10.0<1;1,0>:f    r6.4<0;1,0>:f    {Compacted}
        mul (8|M0)               r21.0<1>:f    acc0.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,$0.dst}
        mul (8|M0)               r22.0<1>:f    acc1.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r23.0<1>:f    acc2.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r24.0<1>:f    acc3.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted}
(W)     send.ugm (1|M0)          null     r20     r21:4   a0.2        0x2200D704           {ExBSO,A@1,$1} // wr:1+4, rd:0; store.ugm.d64x16t.a32.bss[a0.2]
        send.ugm (8|M0)          r27      r25     null:0  a0.0        0x22403500           {ExBSO,$2} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r31      r26     null:0  a0.0        0x22403500           {ExBSO,$3} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mul (8|M0)               acc0.0<1>:f   r27.0<1;1,0>:f    r6.5<0;1,0>:f    {Compacted,$2.dst}
        mul (8|M0)               acc1.0<1>:f   r28.0<1;1,0>:f    r6.5<0;1,0>:f    {Compacted}
        mul (8|M0)               acc2.0<1>:f   r29.0<1;1,0>:f    r6.5<0;1,0>:f    {Compacted}
        mul (8|M0)               acc3.0<1>:f   r30.0<1;1,0>:f    r6.5<0;1,0>:f    {Compacted}
        mul (8|M0)               r40.0<1>:f    acc0.0<1;1,0>:f   r31.0<1;1,0>:f   {Compacted,$3.dst}
        mul (8|M0)               r41.0<1>:f    acc1.0<1;1,0>:f   r32.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r42.0<1>:f    acc2.0<1;1,0>:f   r33.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r43.0<1>:f    acc3.0<1;1,0>:f   r34.0<1;1,0>:f   {Compacted}
(W)     send.ugm (1|M0)          null     r39     r40:4   a0.2        0x2200D704           {ExBSO,A@1,$4} // wr:1+4, rd:0; store.ugm.d64x16t.a32.bss[a0.2]
(~f0.0) goto (8|M0)                          L5152                  L5152                
L4104:
        add3 (8|M0)              acc0.0<1>:d   r70.0<0;0>:d      r72.0<1;0>:d      1024:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w              
        shl (8|M0)               r11.0<1>:d    r89.0<1;1,0>:d    2:w               {Compacted}
        add (8|M0)               acc0.0<1>:d   r6.3<0;1,0>:d     r89.0<1;1,0>:d  
        send.ugm (8|M0)          r7       r2      null:0  a0.0        0x22403500           {ExBSO,A@3,$5} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               a0.2<1>:ud    r6.0<0;1,0>:d                    {A@1}
        shl (8|M0)               r20.0<1>:d    acc0.0<1;1,0>:d   2:w               {$1.src}
        add (8|M0)               acc0.0<1>:d   r6.2<0;1,0>:d     r89.0<1;1,0>:d  
        send.ugm (8|M0)          r12      r11     null:0  a0.0        0x22403500           {ExBSO,A@6,$6} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        shl (8|M0)               r25.0<1>:d    acc0.0<1;1,0>:d   2:w              
        add3 (8|M0)              acc0.0<1>:d   r90.1<0;0>:d      r72.0<1;0>:d      1024:w              
        add (8|M0)               r92.0<1>:d    r72.0<1;1,0>:d    1536:w               {Compacted}
        shl (8|M0)               r26.0<1>:d    acc0.0<1;1,0>:d   2:w              
        add3 (8|M0)              acc0.0<1>:d   r6.3<0;0>:d       r5.2<0;0>:d       r89.0<1>:d      
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r92.0<1;1,0>:ud   r5.2<0;1,0>:ud   {I@3}
        shl (8|M0)               r39.0<1>:d    acc0.0<1;1,0>:d   2:w               {$4.src}
        sync.nop                             null                             {Compacted,$5.dst}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     r6.4<0;1,0>:f    {Compacted,A@1}
        mul (8|M0)               acc1.0<1>:f   r8.0<1;1,0>:f     r6.4<0;1,0>:f    {Compacted}
        mul (8|M0)               acc2.0<1>:f   r9.0<1;1,0>:f     r6.4<0;1,0>:f    {Compacted}
        mul (8|M0)               acc3.0<1>:f   r10.0<1;1,0>:f    r6.4<0;1,0>:f    {Compacted}
        mul (8|M0)               r21.0<1>:f    acc0.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,$6.dst}
        mul (8|M0)               r22.0<1>:f    acc1.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r23.0<1>:f    acc2.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r24.0<1>:f    acc3.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted}
(W)     send.ugm (1|M0)          null     r20     r21:4   a0.2        0x2200D704           {ExBSO,A@1,$9} // wr:1+4, rd:0; store.ugm.d64x16t.a32.bss[a0.2]
        send.ugm (8|M0)          r27      r25     null:0  a0.0        0x22403500           {ExBSO,$10} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r31      r26     null:0  a0.0        0x22403500           {ExBSO,$11} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mul (8|M0)               acc0.0<1>:f   r27.0<1;1,0>:f    r6.5<0;1,0>:f    {Compacted,$10.dst}
        mul (8|M0)               acc1.0<1>:f   r28.0<1;1,0>:f    r6.5<0;1,0>:f    {Compacted}
        mul (8|M0)               acc2.0<1>:f   r29.0<1;1,0>:f    r6.5<0;1,0>:f    {Compacted}
        mul (8|M0)               acc3.0<1>:f   r30.0<1;1,0>:f    r6.5<0;1,0>:f    {Compacted}
        mul (8|M0)               r40.0<1>:f    acc0.0<1;1,0>:f   r31.0<1;1,0>:f   {Compacted,$11.dst}
        mul (8|M0)               r41.0<1>:f    acc1.0<1;1,0>:f   r32.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r42.0<1>:f    acc2.0<1;1,0>:f   r33.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r43.0<1>:f    acc3.0<1;1,0>:f   r34.0<1;1,0>:f   {Compacted}
(W)     send.ugm (1|M0)          null     r39     r40:4   a0.2        0x2200D704           {ExBSO,A@1,$12} // wr:1+4, rd:0; store.ugm.d64x16t.a32.bss[a0.2]
(~f1.1) goto (8|M0)                          L5152                  L5152                
L4624:
        add3 (8|M0)              acc0.0<1>:d   r70.0<0;0>:d      r72.0<1;0>:d      1536:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w              
        shl (8|M0)               r11.0<1>:d    r92.0<1;1,0>:d    2:w               {Compacted}
        add (8|M0)               acc0.0<1>:d   r6.3<0;1,0>:d     r92.0<1;1,0>:d  
        send.ugm (8|M0)          r7       r2      null:0  a0.0        0x22403500           {ExBSO,A@3,$13} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               a0.2<1>:ud    r6.0<0;1,0>:d                    {A@1}
        shl (8|M0)               r20.0<1>:d    acc0.0<1;1,0>:d   2:w               {$9.src}
        add (8|M0)               acc0.0<1>:d   r6.2<0;1,0>:d     r92.0<1;1,0>:d  
        send.ugm (8|M0)          r12      r11     null:0  a0.0        0x22403500           {ExBSO,A@6,$14} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        shl (8|M0)               r25.0<1>:d    acc0.0<1;1,0>:d   2:w              
        add3 (8|M0)              acc0.0<1>:d   r90.1<0;0>:d      r72.0<1;0>:d      1536:w              
        add (8|M0)               r72.0<1>:d    r72.0<1;1,0>:d    2048:w              
        shl (8|M0)               r26.0<1>:d    acc0.0<1;1,0>:d   2:w              
        add3 (8|M0)              acc0.0<1>:d   r6.3<0;0>:d       r5.2<0;0>:d       r92.0<1>:d      
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r72.0<1;1,0>:ud   r5.2<0;1,0>:ud   {I@3}
        shl (8|M0)               r39.0<1>:d    acc0.0<1;1,0>:d   2:w               {$12.src}
        sync.nop                             null                             {Compacted,$13.dst}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     r6.4<0;1,0>:f    {Compacted,A@1}
        mul (8|M0)               acc1.0<1>:f   r8.0<1;1,0>:f     r6.4<0;1,0>:f    {Compacted}
        mul (8|M0)               acc2.0<1>:f   r9.0<1;1,0>:f     r6.4<0;1,0>:f    {Compacted}
        mul (8|M0)               acc3.0<1>:f   r10.0<1;1,0>:f    r6.4<0;1,0>:f    {Compacted}
        mul (8|M0)               r21.0<1>:f    acc0.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,$14.dst}
        mul (8|M0)               r22.0<1>:f    acc1.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r23.0<1>:f    acc2.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r24.0<1>:f    acc3.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted}
(W)     send.ugm (1|M0)          null     r20     r21:4   a0.2        0x2200D704           {ExBSO,A@1,$7} // wr:1+4, rd:0; store.ugm.d64x16t.a32.bss[a0.2]
        send.ugm (8|M0)          r27      r25     null:0  a0.0        0x22403500           {ExBSO,$15} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r31      r26     null:0  a0.0        0x22403500           {ExBSO,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mul (8|M0)               acc0.0<1>:f   r27.0<1;1,0>:f    r6.5<0;1,0>:f    {Compacted,$15.dst}
        mul (8|M0)               acc1.0<1>:f   r28.0<1;1,0>:f    r6.5<0;1,0>:f    {Compacted}
        mul (8|M0)               acc2.0<1>:f   r29.0<1;1,0>:f    r6.5<0;1,0>:f    {Compacted}
        mul (8|M0)               acc3.0<1>:f   r30.0<1;1,0>:f    r6.5<0;1,0>:f    {Compacted}
        mul (8|M0)               r40.0<1>:f    acc0.0<1;1,0>:f   r31.0<1;1,0>:f   {Compacted,$0.dst}
        mul (8|M0)               r41.0<1>:f    acc1.0<1;1,0>:f   r32.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r42.0<1>:f    acc2.0<1;1,0>:f   r33.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r43.0<1>:f    acc3.0<1;1,0>:f   r34.0<1;1,0>:f   {Compacted}
(W)     send.ugm (1|M0)          null     r39     r40:4   a0.2        0x2200D704           {ExBSO,A@1,$8} // wr:1+4, rd:0; store.ugm.d64x16t.a32.bss[a0.2]
(f1.0)  goto.b (8|M0)                        L5152                  L3048                
L5152:
        join (8|M0)                          L5168                                
L5168:
(W)     mov (8|M0)               r127.0<1>:f   r68.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L5192:
(W)     mov (16|M0)              null<1>:ud    0x594B47B4:ud                             
(W)     mov (16|M0)              null<1>:ud    0xD3DC4421:ud                             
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
