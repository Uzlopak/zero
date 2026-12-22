// As ocloc compiled it with intel_reqd_sub_group_size(32) in place of 8: 8 subgroups for the 256-thread group. Not hand-edited.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:ud              {I@2}
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mad (1|M0)               r127.2<1>:ud  r127.2<0;0>:ud    r127.0<0;0>:uw    0xC0:uw              {I@1}
(W)     mov (8|M0)               r7.0<1>:ud    r1.0<1;1,0>:ud                  
(W)     send.dc0 (8|M0)          r1       r127    null:0  0x0            0x024844FD           {A@1,$0} // wr:1h+0, rd:4; oword aligned block read x8
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x80:uw              {$0.src}
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x022843FD           {A@1,$1} // wr:1h+0, rd:2; oword aligned block read x4
        nop                    
        nop                    
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                              {$1.src}
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r8       r127    null:0  0x0            0x022843FD           {A@1,$2} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r94.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
        mov (16|M0)              r64.0<1>:d    r1.0<1;1,0>:uw                   {A@1}
        mov (16|M16)             r62.0<1>:d    r2.0<1;1,0>:uw                  
        sync.nop                             null                             {Compacted,$2.dst}
        cmp (16|M0)   (le)f0.0   null<1>:d     r8.7<0;1,0>:ud    r64.0<1;1,0>:ud  {I@2}
        cmp (16|M16)  (le)f0.0   null<1>:d     r8.7<0;1,0>:ud    r62.0<1;1,0>:ud  {I@2}
(~f0.0) goto (32|M0)                         L440                  L440                
L392:
        mov (16|M0)              r84.0<1>:d    0:w                              
        mov (16|M16)             r82.0<1>:d    0:w                              
        goto (32|M0)                         L440                  L720                
L440:
        join (32|M0)                         L720                                
L456:
        shl (16|M0)              r4.0<1>:d     r64.0<1;1,0>:d    2:w               {Compacted,$1.dst}
        addc (8|M0)              r10.0<1>:ud   r7.2<0;1,0>:ud    r4.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        shl (16|M16)             r12.0<1>:d    r62.0<1;1,0>:d    2:w               {Compacted}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r7.2<0;1,0>:ud    r5.0<1;1,0>:ud   {AccWrEn}
        add (8|M0)               r21.1<2>:ud   r6.0<1;1,0>:ud    r7.3<0;1,0>:ud   {I@2}
        mov (8|M8)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M16)             r16.0<1>:ud   r7.2<0;1,0>:ud    r12.0<1;1,0>:ud  {AccWrEn}
        mov (8|M0)               r21.0<2>:d    r10.0<1;1,0>:d                  
        mov (8|M16)              r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M24)             r17.0<1>:ud   r7.2<0;1,0>:ud    r13.0<1;1,0>:ud  {AccWrEn}
        add (8|M8)               r23.1<2>:ud   r14.0<1;1,0>:ud   r7.3<0;1,0>:ud   {I@5}
        mov (8|M24)              r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M16)              r25.1<2>:ud   r18.0<1;1,0>:ud   r7.3<0;1,0>:ud   {I@4}
        mov (8|M8)               r23.0<2>:d    r11.0<1;1,0>:d                  
        add (8|M24)              r27.1<2>:ud   r20.0<1;1,0>:ud   r7.3<0;1,0>:ud   {I@3}
        mov (8|M16)              r25.0<2>:d    r16.0<1;1,0>:d                  
        mov (8|M24)              r27.0<2>:d    r17.0<1;1,0>:d                  
        send.ugm (16|M0)         r84      r21     null:0  0x0            0x08200580           {A@4,$3} // wr:4+0, rd:2; load.ugm.d32.a64
        send.ugm (16|M16)        r82      r25     null:0  0x0            0x08200580           {A@1,$4} // wr:4+0, rd:2; load.ugm.d32.a64
L720:
        join (32|M0)                         L736                                
L736:
        cmp (16|M0)   (eq)f1.0   null<1>:d     r84.0<1;1,0>:d    -1:w               {$3.dst}
(W)     mov (1|M0)               r6.0<1>:hf    0x1:hf                              {$1.dst}
        shl (16|M0)              r68.0<1>:d    r64.0<1;1,0>:d    2:w               {Compacted}
(W)     mov (1|M0)               r9.7<1>:ud    f1.0<0;1,0>:ud                   {Compacted}
        shl (16|M16)             r66.0<1>:d    r62.0<1;1,0>:d    2:w               {Compacted}
(W)     mov (1|M0)               f0.0<1>:ud    r9.7<0;1,0>:ud                   {I@2}
        cmp (16|M16)  (eq)f0.0   null<1>:d     r82.0<1;1,0>:d    -1:w               {$4.dst}
        mov (16|M0)              r4.0<1>:d     0:w                              
(W)     mov (1|M0)               r9.7<1>:ud    f0.0<0;1,0>:ud                   {Compacted}
        mov (16|M16)             r10.0<1>:d    0:w                              
(W)     mov (1|M0)               f1.0<1>:ud    r9.7<0;1,0>:ud                   {I@2}
        send.slm (16|M0)         null     r68     r4:2    0x0            0x04000504           {$5} // wr:2+2, rd:0; store.slm.d32.a32
        send.slm (16|M16)        null     r66     r10:2   0x0            0x04000504           {A@2,$6} // wr:2+2, rd:0; store.slm.d32.a32
(~f1.0) cmp (16|M0)   (le)f1.0   null<1>:d     r8.7<0;1,0>:ud    r64.0<1;1,0>:ud 
(W)     mov (1|M0)               r9.7<1>:ud    f1.0<0;1,0>:ud                   {Compacted}
        cmp (16|M16)  (gt)f1.0   null<1>:d     r8.5<0;1,0>:ud    r62.0<1;1,0>:ud 
(W)     mov (1|M0)               f0.0<1>:ud    r9.7<0;1,0>:ud                   {I@2}
(f1.0)  sel (16|M16)             acc0.0<1>:uw  r6.0<0;1,0>:uw    0x0:uw              {F@1}
(~f0.0) cmp (16|M16)  (le)f0.0   null<1>:d     r8.7<0;1,0>:ud    r62.0<1;1,0>:ud 
(W)     mov (1|M0)               r3.0<1>:ud    f1.0<0;1,0>:ud                   {Compacted}
(W)     mov (1|M0)               r9.7<1>:ud    f0.0<0;1,0>:ud                   {Compacted}
        cmp (16|M16)  (eq)f0.0   null<1>:d     r82.0<1;1,0>:d    -1:w              
        cmp (16|M0)   (eq)f0.0   null<1>:d     r84.0<1;1,0>:d    -1:w               {Compacted}
(~f0.0) cmp (16|M16)  (le)f0.0   null<1>:d     r8.7<0;1,0>:ud    r62.0<1;1,0>:ud 
(~f0.0) cmp (16|M0)   (le)f0.0   null<1>:d     r8.7<0;1,0>:ud    r64.0<1;1,0>:ud 
(~f0.0) sel (16|M16)             r90.0<1>:d    r82.0<1;1,0>:d    0:w              
        cmp (16|M16)  (eq)f0.0   null<1>:d     r9.0<0;1,0>:d     0:w              
(~f0.0) sel (16|M0)              r92.0<1>:d    r84.0<1;1,0>:d    0:w              
        cmp (16|M0)   (gt)f0.0   null<1>:d     r8.5<0;1,0>:ud    r64.0<1;1,0>:ud 
(f0.0)  sel (16|M16)             acc2.0<1>:uw  r6.0<0;1,0>:uw    0x0:uw             
(f0.0)  cmp (16|M0)   (eq)f0.0   null<1>:d     r9.0<0;1,0>:d     0:w              
        and (16|M16)  (ne)f0.0   null<1>:uw    acc2.0<1;1,0>:uw  acc0.0<1;1,0>:uw
(f0.0)  goto (32|M0)                         L1248                  L1248                
L1200:
        mov (16|M0)              r28.0<1>:d    0:w                              
        mov (16|M16)             r26.0<1>:d    0:w                              
        goto (32|M0)                         L1248                  L1512                
L1248:
        join (32|M0)                         L1512                                
L1264:
        addc (8|M0)              r4.0<1>:ud    r7.0<0;1,0>:ud    r68.0<1;1,0>:ud  {AccWrEn,Compacted,$5.src}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r5.0<1>:ud    r7.0<0;1,0>:ud    r69.0<1;1,0>:ud  {AccWrEn}
        add (8|M0)               r17.1<2>:ud   r6.0<1;1,0>:ud    r7.1<0;1,0>:ud   {I@2}
        mov (8|M8)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$6.src}
        addc (8|M16)             r12.0<1>:ud   r7.0<0;1,0>:ud    r66.0<1;1,0>:ud  {AccWrEn}
        mov (8|M0)               r17.0<2>:d    r4.0<1;1,0>:d                   
        mov (8|M16)              r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M24)             r13.0<1>:ud   r7.0<0;1,0>:ud    r67.0<1;1,0>:ud  {AccWrEn}
        add (8|M8)               r19.1<2>:ud   r10.0<1;1,0>:ud   r7.1<0;1,0>:ud   {I@5}
        mov (8|M24)              r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M16)              r21.1<2>:ud   r14.0<1;1,0>:ud   r7.1<0;1,0>:ud   {I@4}
        mov (8|M8)               r19.0<2>:d    r5.0<1;1,0>:d                   
        add (8|M24)              r23.1<2>:ud   r16.0<1;1,0>:ud   r7.1<0;1,0>:ud   {I@3}
        mov (8|M16)              r21.0<2>:d    r12.0<1;1,0>:d                  
        mov (8|M24)              r23.0<2>:d    r13.0<1;1,0>:d                  
        send.ugm (16|M0)         r28      r17     null:0  0x0            0x08200580           {A@4,$7} // wr:4+0, rd:2; load.ugm.d32.a64
        send.ugm (16|M16)        r26      r21     null:0  0x0            0x08200580           {A@1,$8} // wr:4+0, rd:2; load.ugm.d32.a64
L1512:
        join (32|M0)                         L1528                                
L1528:
        cmp (16|M0)   (eq)f1.0   null<1>:w     r1.0<1;1,0>:w     0:w              
        add (16|M0)              r88.0<1>:d    r68.0<1;1,0>:d    268436480:d              
(W)     mov (1|M0)               r8.7<1>:ud    f1.0<0;1,0>:ud                   {Compacted}
        add (16|M16)             r86.0<1>:d    r66.0<1;1,0>:d    268436480:d              
(W)     mov (1|M0)               f0.0<1>:ud    r8.7<0;1,0>:ud                   {I@2}
        cmp (16|M16)  (eq)f0.0   null<1>:w     r2.0<1;1,0>:w     0:w              
        add (16|M0)              r4.0<1>:d     r68.0<1;1,0>:d    3072:w               {$5.src}
        add (16|M16)             r10.0<1>:d    r66.0<1;1,0>:d    3072:w               {$6.src}
        mov (16|M0)              r12.0<1>:d    0:w                              
        mov (16|M16)             r14.0<1>:d    0:w                              
        send.slm (16|M0)         null     r88     r28:2   0x0            0x04000504           {$7} // wr:2+2, rd:0; store.slm.d32.a32
        send.slm (16|M16)        null     r86     r26:2   0x0            0x04000504           {A@7,$8} // wr:2+2, rd:0; store.slm.d32.a32
        send.slm (16|M0)         null     r4      r12:2   0x0            0x04000504           {A@2,$9} // wr:2+2, rd:0; store.slm.d32.a32
        send.slm (16|M16)        null     r10     r14:2   0x0            0x04000504           {A@1,$10} // wr:2+2, rd:0; store.slm.d32.a32
(W)     mov (1|M0)               r8.7<1>:ud    f0.0<0;1,0>:ud                   {Compacted}
(~f0.0) goto (32|M0)                         L1816                  L1816                
L1768:
(W)     mov (1|M0)               r3.0<1>:f     0x10001400:f                              
(W)     mov (1|M0)               r4.0<1>:d     0:w                               {$9.src}
(W)     send.slm (1|M0)          null     r3      r4:1    0x0            0x02008504           {A@1,$11} // wr:1+1, rd:0; store.slm.d32x1t.a32
L1816:
        join (32|M0)                         L1832                                
L1832:
        sync.nop                             null                             {Compacted,$11.src}
(W)     send.slm (1|M0)          r3       r94     null:0  0x0            0x0210001F           {$12} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r4.2<1>:f     0.0:f                               {Compacted,$9.src}
(W)     mov (2|M0)               r4.10<1>:ub   r94.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r3.0<1;1,0>:ud                   {$12.dst}
(W)     send.gtwy (1|M0)         null     r4      null:0  0x0            0x02000004           {A@2,$13} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (16|M0)   (eq)f0.0   null<1>:d     r92.0<1;1,0>:d    0:w               {Compacted}
        cmp (16|M0)   (eq)f1.0   null<1>:d     r92.0<1;1,0>:d    0:w              
(W)     mov (1|M0)               r2.1<1>:ud    f0.0<0;1,0>:ud                   {Compacted}
        cmp (16|M16)  (eq)f1.0   null<1>:d     r90.0<1;1,0>:d    0:w              
(W)     mov (1|M0)               f0.0<1>:ud    r2.1<0;1,0>:ud                   {I@2}
        cmp (16|M16)  (eq)f0.0   null<1>:d     r90.0<1;1,0>:d    0:w              
(W)     mov (1|M0)               r2.1<1>:ud    f0.0<0;1,0>:ud                   {Compacted}
(f1.0)  goto (32|M0)                         L2112                  L2112                
L2032:
        shl (16|M0)              r12.0<1>:d    r92.0<1;1,0>:d    2:w               {Compacted}
        shl (16|M16)             r14.0<1>:d    r90.0<1;1,0>:d    2:w               {Compacted,$10.src}
        add (16|M0)              r4.0<1>:d     r64.0<1;1,0>:d    1:w               {Compacted,$13.src}
        add (16|M16)             r10.0<1>:d    r62.0<1;1,0>:d    1:w               {Compacted}
        add (16|M0)              r12.0<1>:d    r12.0<1;1,0>:d    -4:w               {Compacted,I@4}
        add (16|M16)             r14.0<1>:d    r14.0<1;1,0>:d    -4:w               {Compacted,I@4}
        send.slm (16|M0)         null     r12     r4:2    0x0            0x04000504           {A@2,$14} // wr:2+2, rd:0; store.slm.d32.a32
        send.slm (16|M16)        null     r14     r10:2   0x0            0x04000504           {A@1,$15} // wr:2+2, rd:0; store.slm.d32.a32
L2112:
        join (32|M0)                         L2128                                
L2128:
        cmp (16|M0)   (gt)f1.0   null<1>:d     r8.6<0;1,0>:ud    r64.0<1;1,0>:ud 
        sync.nop                             null                             {Compacted,$14.src}
(W)     mov (1|M0)               r4.2<1>:hf    0x1:hf                              {$13.src}
(W)     mov (1|M0)               r3.0<1>:ud    f1.0<0;1,0>:ud                   {Compacted}
(W)     mov (1|M0)               f0.0<1>:ud    r3.0<0;1,0>:ud                   {I@1}
        cmp (16|M16)  (gt)f0.0   null<1>:d     r8.6<0;1,0>:ud    r62.0<1;1,0>:ud 
(W)     mov (1|M0)               r3.0<1>:ud    f0.0<0;1,0>:ud                   {Compacted}
        cmp (16|M16)  (eq)f0.0   null<1>:d     r9.0<0;1,0>:d     0:w              
(W)     not (1|M16)              r4.1<1>:uw    r3.1<0;1,0>:uw                   {I@2}
(W)     not (1|M0)               f0.0<1>:uw    r3.0<0;1,0>:uw                  
(W)     mov (1|M0)               f1.0<1>:ud    r4.0<0;1,0>:ud                   {I@2}
(f0.0)  sel (16|M16)             acc0.0<1>:uw  r4.2<0;1,0>:uw    0x0:uw              {F@1}
(~f0.0) cmp (16|M0)   (eq)f0.0   null<1>:d     r9.0<0;1,0>:d     0:w              
(f1.0)  sel (16|M16)             acc2.0<1>:uw  r4.2<0;1,0>:uw    0x0:uw             
        or (16|M16)   (ne)f0.0   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(f0.0)  goto (32|M0)                         L5336                  L5336                
L2360:
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r9.0<0;1,0>:ud    0x4:uw             
(W)     cmp (16|M16)  (lt)f1.0   null<1>:d     r9.0<0;1,0>:ud    0x4:uw             
(W)     and (1|M0)               r9.6<1>:d     r9.0<0;1,0>:d     3:w               {Compacted}
(~f1.0) goto (32|M0)                         L2448                  L2448                
L2416:
(W)     mov (1|M0)               r9.4<1>:d     0:w                              
        goto (32|M0)                         L2448                  L4656                
L2448:
        join (32|M0)                         L4656                                
L2464:
(W)     and (1|M0)               r2.0<1>:d     r9.0<0;1,0>:d     -4:w               {Compacted}
(W)     mov (1|M0)               r9.2<1>:d     r7.0<0;1,0>:d                   
(W)     mov (1|M0)               r9.1<1>:f     r7.1<0;1,0>:f                    {Compacted}
(W)     mov (2|M0)               r9.4<1>:d     0:w                              
L2512:
(W)     shl (1|M0)               r9.3<1>:d     r9.4<0;1,0>:d     1:w               {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r9.3<0;1,0>:d     r8.12<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r3.0<1>:d     r9.3<0;1,0>:d     r8.6<0;1,0>:d   
        sync.nop                             null                             {Compacted,$0.src}
        add (16|M0)              r4.0<1>:d     r3.0<0;1,0>:d     r64.0<1;1,0>:d   {Compacted,I@1}
        sync.allrd                           ($1,$10,$15)                
        shl (16|M0)              r10.0<1>:d    r4.0<1;1,0>:d     2:w               {Compacted,I@1}
        add (16|M16)             r12.0<1>:d    r3.0<0;1,0>:d     r62.0<1;1,0>:d   {Compacted}
        addc (8|M0)              r14.0<1>:ud   r10.0<1;1,0>:ud   r9.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        shl (16|M16)             r16.0<1>:d    r12.0<1;1,0>:d    2:w               {Compacted,I@2}
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r15.0<1>:ud   r11.0<1;1,0>:ud   r9.2<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r4.0<1>:ud    r4.0<1;1,0>:ud    30:w              
        mov (8|M8)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M16)             r22.0<1>:ud   r16.0<1;1,0>:ud   r9.2<0;1,0>:ud   {AccWrEn,I@5}
        shr (16|M16)             r12.0<1>:ud   r12.0<1;1,0>:ud   30:w              
        mov (8|M16)              r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M24)             r23.0<1>:ud   r17.0<1;1,0>:ud   r9.2<0;1,0>:ud   {AccWrEn}
        sync.nop                             null                             {Compacted,$8.src}
        add3 (8|M0)              r25.1<2>:ud   r18.0<1;0>:ud     r4.0<1;0>:ud      r9.1<0>:ud       {A@1}
        mov (8|M24)              r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$7.src}
        add3 (8|M8)              r27.1<2>:ud   r20.0<1;0>:ud     r5.0<1;0>:ud      r9.1<0>:ud       {I@7}
        add3 (8|M16)             r29.1<2>:ud   r6.0<1;0>:ud      r12.0<1;0>:ud     r9.1<0>:ud       {I@5}
        mov (8|M0)               r25.0<2>:d    r14.0<1;1,0>:d                  
        add3 (8|M24)             r31.1<2>:ud   r24.0<1;0>:ud     r13.0<1;0>:ud     r9.1<0>:ud       {I@4}
        mov (8|M8)               r27.0<2>:d    r15.0<1;1,0>:d                  
        mov (8|M16)              r29.0<2>:d    r22.0<1;1,0>:d                  
        mov (8|M24)              r31.0<2>:d    r23.0<1;1,0>:d                  
        send.ugm (16|M0)         r122     r25     null:0  0x0            0x08200580           {A@3,$2} // wr:4+0, rd:2; load.ugm.d32.a64
        send.ugm (16|M16)        r112     r29     null:0  0x0            0x08200580           {A@1,$3} // wr:4+0, rd:2; load.ugm.d32.a64
        cmp (16|M0)   (lt)f0.0   null<1>:d     r122.0<1;1,0>:ud  r8.5<0;1,0>:ud   {$2.dst}
        cmp (16|M16)  (lt)f0.0   null<1>:d     r112.0<1;1,0>:ud  r8.5<0;1,0>:ud   {$3.dst}
(~f0.0) goto (32|M0)                         L3040                  L3040                
L2960:
        shl (16|M0)              r4.0<1>:d     r122.0<1;1,0>:d   2:w               {Compacted}
        shl (16|M16)             r10.0<1>:d    r112.0<1;1,0>:d   2:w               {Compacted}
        add (16|M0)              r4.0<1>:d     r4.0<1;1,0>:d     268436480:d               {I@2}
        add (16|M16)             r10.0<1>:d    r10.0<1;1,0>:d    268436480:d               {I@2}
        send.slm (16|M0)         null     r4      null:0  0x0            0x04000508           {A@2,$4} // wr:2+0, rd:0; atomic_iinc.slm.d32.a32
        send.slm (16|M16)        null     r10     null:0  0x0            0x04000508           {A@1,$5} // wr:2+0, rd:0; atomic_iinc.slm.d32.a32
L3040:
        join (32|M0)                         L4600                                
L3056:
(W)     or (1|M0)                r3.0<1>:d     r9.3<0;1,0>:d     2:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r8.12<0;1,0>:uw  {Compacted,I@1}
(W)     mach (1|M0)              r4.0<1>:d     r3.0<0;1,0>:d     r8.6<0;1,0>:d    {Compacted,$4.src}
        sync.nop                             null                             {Compacted,$5.src}
        add (16|M0)              r10.0<1>:d    r4.0<0;1,0>:d     r64.0<1;1,0>:d   {Compacted,I@1}
        shl (16|M0)              r12.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted,I@1}
        add (16|M16)             r14.0<1>:d    r4.0<0;1,0>:d     r62.0<1;1,0>:d   {Compacted}
        addc (8|M0)              r16.0<1>:ud   r12.0<1;1,0>:ud   r9.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        shl (16|M16)             r18.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@2}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r17.0<1>:ud   r13.0<1;1,0>:ud   r9.2<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r10.0<1>:ud   r10.0<1;1,0>:ud   30:w              
        mov (8|M8)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M16)             r22.0<1>:ud   r18.0<1;1,0>:ud   r9.2<0;1,0>:ud   {AccWrEn,I@5}
        shr (16|M16)             r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        mov (8|M16)              r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M24)             r23.0<1>:ud   r19.0<1;1,0>:ud   r9.2<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r27.1<2>:ud   r6.0<1;0>:ud      r10.0<1;0>:ud     r9.1<0>:ud       {I@6}
        mov (8|M24)              r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M8)              r29.1<2>:ud   r20.0<1;0>:ud     r11.0<1;0>:ud     r9.1<0>:ud       {I@7}
        add3 (8|M16)             r31.1<2>:ud   r24.0<1;0>:ud     r14.0<1;0>:ud     r9.1<0>:ud       {I@5}
        mov (8|M0)               r27.0<2>:d    r16.0<1;1,0>:d                  
        add3 (8|M24)             r33.1<2>:ud   r26.0<1;0>:ud     r15.0<1;0>:ud     r9.1<0>:ud       {I@4}
        mov (8|M8)               r29.0<2>:d    r17.0<1;1,0>:d                  
        mov (8|M16)              r31.0<2>:d    r22.0<1;1,0>:d                  
        mov (8|M24)              r33.0<2>:d    r23.0<1;1,0>:d                  
        send.ugm (16|M0)         r120     r27     null:0  0x0            0x08200580           {A@3,$6} // wr:4+0, rd:2; load.ugm.d32.a64
        send.ugm (16|M16)        r110     r31     null:0  0x0            0x08200580           {A@1,$9} // wr:4+0, rd:2; load.ugm.d32.a64
        cmp (16|M0)   (lt)f1.0   null<1>:d     r120.0<1;1,0>:ud  r8.5<0;1,0>:ud   {$6.dst}
        cmp (16|M16)  (lt)f1.0   null<1>:d     r110.0<1;1,0>:ud  r8.5<0;1,0>:ud   {$9.dst}
(~f1.0) goto (32|M0)                         L3528                  L3528                
L3448:
        shl (16|M0)              r4.0<1>:d     r120.0<1;1,0>:d   2:w               {Compacted}
        shl (16|M16)             r10.0<1>:d    r110.0<1;1,0>:d   2:w               {Compacted}
        add (16|M0)              r4.0<1>:d     r4.0<1;1,0>:d     268436480:d               {I@2}
        add (16|M16)             r10.0<1>:d    r10.0<1;1,0>:d    268436480:d               {I@2}
        send.slm (16|M0)         null     r4      null:0  0x0            0x04000508           {A@2,$11} // wr:2+0, rd:0; atomic_iinc.slm.d32.a32
        send.slm (16|M16)        null     r10     null:0  0x0            0x04000508           {A@1,$12} // wr:2+0, rd:0; atomic_iinc.slm.d32.a32
L3528:
        join (32|M0)                         L4600                                
L3544:
(W)     or (1|M0)                r3.0<1>:d     r9.3<0;1,0>:d     4:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r8.12<0;1,0>:uw  {Compacted,I@1}
(W)     mach (1|M0)              r4.0<1>:d     r3.0<0;1,0>:d     r8.6<0;1,0>:d    {Compacted,$11.src}
        sync.nop                             null                             {Compacted,$12.src}
        add (16|M0)              r10.0<1>:d    r4.0<0;1,0>:d     r64.0<1;1,0>:d   {Compacted,I@1}
        shl (16|M0)              r12.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted,I@1}
        add (16|M16)             r14.0<1>:d    r4.0<0;1,0>:d     r62.0<1;1,0>:d   {Compacted}
        addc (8|M0)              r16.0<1>:ud   r12.0<1;1,0>:ud   r9.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        shl (16|M16)             r18.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@2}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r17.0<1>:ud   r13.0<1;1,0>:ud   r9.2<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r10.0<1>:ud   r10.0<1;1,0>:ud   30:w              
        mov (8|M8)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M16)             r22.0<1>:ud   r18.0<1;1,0>:ud   r9.2<0;1,0>:ud   {AccWrEn,I@5}
        shr (16|M16)             r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        mov (8|M16)              r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M24)             r23.0<1>:ud   r19.0<1;1,0>:ud   r9.2<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r27.1<2>:ud   r6.0<1;0>:ud      r10.0<1;0>:ud     r9.1<0>:ud       {I@6}
        mov (8|M24)              r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M8)              r29.1<2>:ud   r20.0<1;0>:ud     r11.0<1;0>:ud     r9.1<0>:ud       {I@7}
        add3 (8|M16)             r31.1<2>:ud   r24.0<1;0>:ud     r14.0<1;0>:ud     r9.1<0>:ud       {I@5}
        mov (8|M0)               r27.0<2>:d    r16.0<1;1,0>:d                  
        add3 (8|M24)             r33.1<2>:ud   r26.0<1;0>:ud     r15.0<1;0>:ud     r9.1<0>:ud       {I@4}
        mov (8|M8)               r29.0<2>:d    r17.0<1;1,0>:d                  
        mov (8|M16)              r31.0<2>:d    r22.0<1;1,0>:d                  
        mov (8|M24)              r33.0<2>:d    r23.0<1;1,0>:d                  
        send.ugm (16|M0)         r118     r27     null:0  0x0            0x08200580           {A@3,$13} // wr:4+0, rd:2; load.ugm.d32.a64
        send.ugm (16|M16)        r108     r31     null:0  0x0            0x08200580           {A@1,$14} // wr:4+0, rd:2; load.ugm.d32.a64
        cmp (16|M0)   (lt)f0.0   null<1>:d     r118.0<1;1,0>:ud  r8.5<0;1,0>:ud   {$13.dst}
        cmp (16|M16)  (lt)f0.0   null<1>:d     r108.0<1;1,0>:ud  r8.5<0;1,0>:ud   {$14.dst}
(~f0.0) goto (32|M0)                         L4016                  L4016                
L3936:
        shl (16|M0)              r4.0<1>:d     r118.0<1;1,0>:d   2:w               {Compacted}
        shl (16|M16)             r10.0<1>:d    r108.0<1;1,0>:d   2:w               {Compacted}
        add (16|M0)              r4.0<1>:d     r4.0<1;1,0>:d     268436480:d               {I@2}
        add (16|M16)             r10.0<1>:d    r10.0<1;1,0>:d    268436480:d               {I@2}
        send.slm (16|M0)         null     r4      null:0  0x0            0x04000508           {A@2,$2} // wr:2+0, rd:0; atomic_iinc.slm.d32.a32
        send.slm (16|M16)        null     r10     null:0  0x0            0x04000508           {A@1,$3} // wr:2+0, rd:0; atomic_iinc.slm.d32.a32
L4016:
        join (32|M0)                         L4600                                
L4032:
(W)     or (1|M0)                r3.0<1>:d     r9.3<0;1,0>:d     6:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r8.12<0;1,0>:uw  {Compacted,I@1}
(W)     mach (1|M0)              r4.0<1>:d     r3.0<0;1,0>:d     r8.6<0;1,0>:d    {Compacted,$2.src}
        sync.nop                             null                             {Compacted,$3.src}
        add (16|M0)              r10.0<1>:d    r4.0<0;1,0>:d     r64.0<1;1,0>:d   {Compacted,I@1}
        shl (16|M0)              r12.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted,I@1}
        add (16|M16)             r14.0<1>:d    r4.0<0;1,0>:d     r62.0<1;1,0>:d   {Compacted}
        addc (8|M0)              r16.0<1>:ud   r12.0<1;1,0>:ud   r9.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        shl (16|M16)             r18.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@2}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r17.0<1>:ud   r13.0<1;1,0>:ud   r9.2<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r10.0<1>:ud   r10.0<1;1,0>:ud   30:w              
        mov (8|M8)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M16)             r22.0<1>:ud   r18.0<1;1,0>:ud   r9.2<0;1,0>:ud   {AccWrEn,I@5}
        shr (16|M16)             r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        mov (8|M16)              r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M24)             r23.0<1>:ud   r19.0<1;1,0>:ud   r9.2<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r27.1<2>:ud   r6.0<1;0>:ud      r10.0<1;0>:ud     r9.1<0>:ud       {I@6}
        mov (8|M24)              r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M8)              r29.1<2>:ud   r20.0<1;0>:ud     r11.0<1;0>:ud     r9.1<0>:ud       {I@7}
        add3 (8|M16)             r31.1<2>:ud   r24.0<1;0>:ud     r14.0<1;0>:ud     r9.1<0>:ud       {I@5}
        mov (8|M0)               r27.0<2>:d    r16.0<1;1,0>:d                  
        add3 (8|M24)             r33.1<2>:ud   r26.0<1;0>:ud     r15.0<1;0>:ud     r9.1<0>:ud       {I@4}
        mov (8|M8)               r29.0<2>:d    r17.0<1;1,0>:d                  
        mov (8|M16)              r31.0<2>:d    r22.0<1;1,0>:d                  
        mov (8|M24)              r33.0<2>:d    r23.0<1;1,0>:d                  
        send.ugm (16|M0)         r116     r27     null:0  0x0            0x08200580           {A@3,$6} // wr:4+0, rd:2; load.ugm.d32.a64
        send.ugm (16|M16)        r106     r31     null:0  0x0            0x08200580           {A@1,$9} // wr:4+0, rd:2; load.ugm.d32.a64
        cmp (16|M0)   (lt)f1.0   null<1>:d     r116.0<1;1,0>:ud  r8.5<0;1,0>:ud   {$6.dst}
        cmp (16|M16)  (lt)f1.0   null<1>:d     r106.0<1;1,0>:ud  r8.5<0;1,0>:ud   {$9.dst}
(~f1.0) goto (32|M0)                         L4504                  L4504                
L4424:
        shl (16|M0)              r4.0<1>:d     r116.0<1;1,0>:d   2:w               {Compacted}
        shl (16|M16)             r10.0<1>:d    r106.0<1;1,0>:d   2:w               {Compacted}
        add (16|M0)              r4.0<1>:d     r4.0<1;1,0>:d     268436480:d               {I@2}
        add (16|M16)             r10.0<1>:d    r10.0<1;1,0>:d    268436480:d               {I@2}
        send.slm (16|M0)         null     r4      null:0  0x0            0x04000508           {A@2,$0} // wr:2+0, rd:0; atomic_iinc.slm.d32.a32
        send.slm (16|M16)        null     r10     null:0  0x0            0x04000508           {A@1,$1} // wr:2+0, rd:0; atomic_iinc.slm.d32.a32
L4504:
        join (32|M0)                         L4600                                
L4520:
(W)     add (1|M0)               r9.5<1>:d     r9.5<0;1,0>:d     4:w              
(W)     add (1|M0)               r9.4<1>:d     r9.4<0;1,0>:d     4:w              
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r9.5<0;1,0>:d     r2.0<0;1,0>:d    {I@2}
(W)     cmp (16|M16)  (eq)f0.0   null<1>:d     r9.5<0;1,0>:d     r2.0<0;1,0>:d   
(~f0.0) goto.b (32|M0)                       L4600                  L2512                
L4600:
        join (32|M0)                         L4656                                
L4616:
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r9.6<0;1,0>:d     0:w               {Compacted}
(W)     cmp (16|M16)  (eq)f0.0   null<1>:d     r9.6<0;1,0>:d     0:w              
(f0.0)  goto (32|M0)                         L4656                  L5336                
L4656:
        join (32|M0)                         L5336                                
L4672:
(W)     mov (1|M0)               r9.3<1>:d     r7.0<0;1,0>:d                   
(W)     mov (1|M0)               r9.2<1>:d     r7.1<0;1,0>:d                   
(W)     mov (1|M0)               r9.1<1>:d     0:w                              
L4720:
(W)     shl (1|M0)               r3.0<1>:d     r9.4<0;1,0>:d     1:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r8.12<0;1,0>:uw  {Compacted,I@1}
        sync.allrd                           ($0,$2,$11,$13)                
(W)     mach (1|M0)              r4.0<1>:d     r3.0<0;1,0>:d     r8.6<0;1,0>:d    {Compacted,$4.src}
        sync.allrd                           ($1,$3,$5,$10,$12,$14,$15)                
        add (16|M0)              r10.0<1>:d    r4.0<0;1,0>:d     r64.0<1;1,0>:d   {Compacted,I@1}
        shl (16|M0)              r12.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted,I@1}
        add (16|M16)             r14.0<1>:d    r4.0<0;1,0>:d     r62.0<1;1,0>:d   {Compacted}
        addc (8|M0)              r16.0<1>:ud   r12.0<1;1,0>:ud   r9.3<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        shl (16|M16)             r18.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@2}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r17.0<1>:ud   r13.0<1;1,0>:ud   r9.3<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r10.0<1>:ud   r10.0<1;1,0>:ud   30:w              
        mov (8|M8)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M16)             r22.0<1>:ud   r18.0<1;1,0>:ud   r9.3<0;1,0>:ud   {AccWrEn,I@5}
        shr (16|M16)             r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        mov (8|M16)              r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M24)             r23.0<1>:ud   r19.0<1;1,0>:ud   r9.3<0;1,0>:ud   {AccWrEn}
        sync.allrd                           ($7,$8)                
        add3 (8|M0)              r27.1<2>:ud   r6.0<1;0>:ud      r10.0<1;0>:ud     r9.2<0>:ud       {I@6}
        mov (8|M24)              r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M8)              r29.1<2>:ud   r20.0<1;0>:ud     r11.0<1;0>:ud     r9.2<0>:ud       {I@7}
        add3 (8|M16)             r31.1<2>:ud   r24.0<1;0>:ud     r14.0<1;0>:ud     r9.2<0>:ud       {I@5}
        mov (8|M0)               r27.0<2>:d    r16.0<1;1,0>:d                  
        add3 (8|M24)             r33.1<2>:ud   r26.0<1;0>:ud     r15.0<1;0>:ud     r9.2<0>:ud       {I@4}
        mov (8|M8)               r29.0<2>:d    r17.0<1;1,0>:d                  
        mov (8|M16)              r31.0<2>:d    r22.0<1;1,0>:d                  
        mov (8|M24)              r33.0<2>:d    r23.0<1;1,0>:d                  
        send.ugm (16|M0)         r114     r27     null:0  0x0            0x08200580           {A@3,$6} // wr:4+0, rd:2; load.ugm.d32.a64
        send.ugm (16|M16)        r104     r31     null:0  0x0            0x08200580           {A@1,$9} // wr:4+0, rd:2; load.ugm.d32.a64
        cmp (16|M0)   (lt)f1.0   null<1>:d     r114.0<1;1,0>:ud  r8.5<0;1,0>:ud   {$6.dst}
        cmp (16|M16)  (lt)f1.0   null<1>:d     r104.0<1;1,0>:ud  r8.5<0;1,0>:ud   {$9.dst}
(~f1.0) goto (32|M0)                         L5232                  L5232                
L5152:
        shl (16|M0)              r4.0<1>:d     r114.0<1;1,0>:d   2:w               {Compacted}
        shl (16|M16)             r10.0<1>:d    r104.0<1;1,0>:d   2:w               {Compacted}
        add (16|M0)              r4.0<1>:d     r4.0<1;1,0>:d     268436480:d               {I@2}
        add (16|M16)             r10.0<1>:d    r10.0<1;1,0>:d    268436480:d               {I@2}
        send.slm (16|M0)         null     r4      null:0  0x0            0x04000508           {A@2,$13} // wr:2+0, rd:0; atomic_iinc.slm.d32.a32
        send.slm (16|M16)        null     r10     null:0  0x0            0x04000508           {A@1,$14} // wr:2+0, rd:0; atomic_iinc.slm.d32.a32
L5232:
        join (32|M0)                         L5336                                
L5248:
(W)     add (1|M0)               r9.1<1>:d     r9.1<0;1,0>:d     1:w               {Compacted}
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r9.1<0;1,0>:d     r9.6<0;1,0>:d    {I@1}
(W)     cmp (16|M16)  (eq)f0.0   null<1>:d     r9.1<0;1,0>:d     r9.6<0;1,0>:d   
(f0.0)  goto (32|M0)                         L5336                  L5336                
L5304:
(W)     add (1|M0)               r9.4<1>:d     r9.4<0;1,0>:d     1:w              
(W)     jmpi                                 L4720                                
L5336:
        join (32|M0)                         L5352                                
L5352:
(W)     send.slm (1|M0)          r3       r94     null:0  0x0            0x0210001F           {$6} // wr:1+0, rd:1; fence.slm.none.group
        sync.allrd                           ($0,$2,$11,$13)                
(W)     mov (1|M0)               r4.2<1>:f     0.0:f                               {Compacted,$4.src}
(W)     mov (2|M0)               r4.10<1>:ub   r94.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r3.0<1;1,0>:ud                   {$6.dst}
(W)     send.gtwy (1|M0)         null     r4      null:0  0x0            0x02000004           {A@2,$9} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        send.slm (16|M16)        r78      r66     null:0  0x0            0x04200500           {$11} // wr:2+0, rd:2; load.slm.d32.a32
        send.slm (16|M16)        r76      r86     null:0  0x0            0x04200500           {$13} // wr:2+0, rd:2; load.slm.d32.a32
        send.slm (16|M0)         r80      r68     null:0  0x0            0x04200500           {$0} // wr:2+0, rd:2; load.slm.d32.a32
        send.slm (16|M0)         r74      r88     null:0  0x0            0x04200500           {$2} // wr:2+0, rd:2; load.slm.d32.a32
        cmp (16|M16)  (ne)f0.0   null<1>:d     r78.0<1;1,0>:d    0:w               {$11.dst}
(W)     mov (1|M0)               r3.0<1>:hf    0x1:hf                              {I@2}
(W)     mov (1|M0)               r5.0<1>:ud    f0.0<0;1,0>:ud                   {Compacted}
        cmp (16|M16)  (eq)f0.0   null<1>:d     r76.0<1;1,0>:d    0:w               {$13.dst}
(W)     mov (1|M0)               f1.0<1>:ud    r5.0<0;1,0>:ud                   {I@2}
        cmp (16|M0)   (ne)f0.0   null<1>:d     r80.0<1;1,0>:d    0:w               {Compacted,$0.dst}
(f0.0)  sel (16|M16)             acc0.0<1>:uw  r3.0<0;1,0>:uw    0x0:uw              {F@1}
(f1.0)  sel (16|M16)             acc2.0<1>:uw  r3.0<0;1,0>:uw    0x0:uw             
(~f0.0) cmp (16|M0)   (eq)f0.0   null<1>:d     r74.0<1;1,0>:d    0:w               {$2.dst}
        or (16|M16)   (ne)f0.0   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(f0.0)  goto (32|M0)                         L5808                  L5808                
L5680:
(W)     mov (1|M0)               r4.1<1>:ud    0x0:uw                              {$9.src}
(W)     mov (1|M0)               r4.0<1>:f     0x10001400:f                              
(W)     mov (1|M0)               f1.0<1>:ud    r4.1<0;1,0>:ud                   {I@1}
        cmp (32|M0)   (eq)f1.0   null<1>:uw    r2.0<0;1,0>:uw    r2.0<0;1,0>:uw  
(W)     mov (1|M0)               r4.1<1>:ud    f1.0<0;1,0>:ud                   {Compacted}
(W)     mov (1|M0)               r3.0<1>:f     0x10001400:f                              
(W)     cbit (1|M0)              r5.0<1>:ud    r4.1<0;1,0>:ud                   {I@1}
(W)     mov (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f                    {Compacted,I@1}
(W)     send.slm (1|M0)          null     r4      r6:1    0x0            0x0200050C           {A@1,$4} // wr:1+1, rd:0; atomic_iadd.slm.d32.a32
L5808:
        join (32|M0)                         L5824                                
L5824:
(W)     mov (1|M0)               f1.0<1>:ud    r9.7<0;1,0>:ud                  
(W)     mov (1|M0)               r3.0<1>:hf    0x1:hf                             
(f1.0)  sel (16|M0)              acc0.0<1>:uw  r3.0<0;1,0>:uw    0x0:uw              {F@1}
(W)     mov (1|M0)               f1.0<1>:ud    r2.1<0;1,0>:ud                  
(f1.0)  sel (16|M0)              acc2.0<1>:uw  r3.0<0;1,0>:uw    0x0:uw             
        or (16|M0)    (ne)f1.0   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     mov (1|M0)               r3.1<1>:ud    f1.0<0;1,0>:ud                   {Compacted}
(W)     mov (1|M0)               f1.0<1>:ud    r9.7<0;1,0>:ud                  
(f1.0)  sel (16|M16)             acc0.0<1>:uw  r3.0<0;1,0>:uw    0x0:uw             
(W)     mov (1|M0)               f1.0<1>:ud    r2.1<0;1,0>:ud                  
(f1.0)  sel (16|M16)             acc2.0<1>:uw  r3.0<0;1,0>:uw    0x0:uw             
(W)     mov (1|M0)               f1.0<1>:ud    r3.1<0;1,0>:ud                   {I@5}
        or (16|M16)   (ne)f1.0   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     mov (1|M0)               r3.1<1>:ud    f1.0<0;1,0>:ud                   {Compacted}
(f1.0)  goto (32|M0)                         L6536                  L6536                
L6048:
        sync.nop                             null                             {Compacted,$4.src}
        shl (16|M0)              r4.0<1>:d     r84.0<1;1,0>:d    2:w               {Compacted,$9.src}
        sync.allrd                           ($1,$3,$5,$12,$14,$15)                
        shl (16|M16)             r10.0<1>:d    r82.0<1;1,0>:d    2:w               {Compacted,$10.src}
        add (16|M0)              r4.0<1>:d     r4.0<1;1,0>:d     268436476:d               {I@2}
        add (16|M16)             r10.0<1>:d    r10.0<1;1,0>:d    268436476:d               {I@2}
        send.slm (16|M0)         r12      r4      null:0  0x0            0x04200500           {A@2,$6} // wr:2+0, rd:2; load.slm.d32.a32
        send.slm (16|M16)        r14      r10     null:0  0x0            0x04200500           {A@1,$11} // wr:2+0, rd:2; load.slm.d32.a32
        cmp (16|M0)   (eq)f1.0   null<1>:d     r12.0<1;1,0>:d    0:w               {$6.dst}
        cmp (16|M16)  (eq)f1.0   null<1>:d     r14.0<1;1,0>:d    0:w               {$11.dst}
(f1.0)  goto (32|M0)                         L6248                  L6248                
L6200:
        mov (16|M0)              r98.0<1>:d    -1:w                              
        mov (16|M16)             r96.0<1>:d    -1:w                              
        goto (32|M0)                         L6248                  L6624                
L6248:
        join (32|M0)                         L6536                                
L6264:
(W)     addc (1|M0)              r3.0<1>:ud    r7.2<0;1,0>:ud    0x400:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r10.0<1>:ud   r3.0<0;1,0>:ud    r68.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     add (1|M0)               r5.0<1>:ud    r4.0<0;1,0>:ud    r7.3<0;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r3.0<0;1,0>:ud    r69.0<1;1,0>:ud  {AccWrEn}
        add (8|M0)               r19.1<2>:ud   r6.0<1;1,0>:ud    r5.0<0;1,0>:ud   {Compacted,I@2}
        mov (8|M8)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M16)             r14.0<1>:ud   r3.0<0;1,0>:ud    r66.0<1;1,0>:ud  {AccWrEn}
        mov (8|M0)               r19.0<2>:d    r10.0<1;1,0>:d                  
        mov (8|M16)              r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M24)             r15.0<1>:ud   r3.0<0;1,0>:ud    r67.0<1;1,0>:ud  {AccWrEn}
        add (8|M8)               r21.1<2>:ud   r12.0<1;1,0>:ud   r5.0<0;1,0>:ud   {Compacted,I@5}
        mov (8|M24)              r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M16)              r23.1<2>:ud   r16.0<1;1,0>:ud   r5.0<0;1,0>:ud   {Compacted,I@4}
        mov (8|M8)               r21.0<2>:d    r11.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,$8.src}
        add (8|M24)              r25.1<2>:ud   r18.0<1;1,0>:ud   r5.0<0;1,0>:ud   {Compacted,I@3}
        mov (8|M16)              r23.0<2>:d    r14.0<1;1,0>:d                  
        mov (8|M24)              r25.0<2>:d    r15.0<1;1,0>:d                  
        send.ugm (16|M0)         r98      r19     null:0  0x0            0x08200580           {A@4,$13} // wr:4+0, rd:2; load.ugm.d32.a64
        send.ugm (16|M16)        r96      r23     null:0  0x0            0x08200580           {A@1,$0} // wr:4+0, rd:2; load.ugm.d32.a64
        goto (32|M0)                         L6536                  L6624                
L6536:
        join (32|M0)                         L6624                                
L6552:
(W)     mov (1|M0)               f1.0<1>:ud    r9.7<0;1,0>:ud                  
(W)     mov (1|M0)               r3.0<1>:hf    -qnan(0x1FF):hf                             
        sync.nop                             null                             {Compacted,$13.dst}
(f1.0)  sel (16|M0)              r98.0<1>:d    r3.0<0;1,0>:w     0:w               {F@1}
(f1.0)  sel (16|M16)             r96.0<1>:d    r3.0<0;1,0>:w     0:w               {$0.dst}
L6624:
        join (32|M0)                         L6640                                
L6640:
        add (16|M0)              r18.0<1>:d    r68.0<1;1,0>:d    2048:w               {$13.src}
        add (16|M16)             r16.0<1>:d    r66.0<1;1,0>:d    2048:w              
        send.slm (16|M0)         null     r18     r98:2   0x0            0x04000504           {A@2,$13} // wr:2+2, rd:0; store.slm.d32.a32
        send.slm (16|M16)        null     r16     r96:2   0x0            0x04000504           {A@1,$0} // wr:2+2, rd:0; store.slm.d32.a32
(W)     send.slm (1|M0)          r3       r94     null:0  0x0            0x0210001F           {$2} // wr:1+0, rd:1; fence.slm.none.group
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (1|M0)               r4.2<1>:f     0.0:f                               {Compacted,$9.src}
(W)     mov (2|M0)               r4.10<1>:ub   r94.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r3.0<1;1,0>:ud                   {$2.dst}
(W)     send.gtwy (1|M0)         null     r4      null:0  0x0            0x02000004           {A@2,$6} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     mov (1|M0)               r5.0<1>:f     0x10001400:f                              
(W)     send.slm (1|M0)          r6       r5      null:0  0x0            0x02108500           {A@1,$9} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     cmp (16|M0)   (eq)f1.0   null<1>:d     r6.0<0;1,0>:d     0:w               {$9.dst}
(W)     cmp (16|M16)  (eq)f1.0   null<1>:d     r6.0<0;1,0>:d     0:w              
(~f1.0) goto (32|M0)                         L6928                  L6928                
L6880:
        mov (16|M0)              r70.0<1>:d    0:w                              
        mov (16|M16)             r72.0<1>:d    0:w                              
        goto (32|M0)                         L6928                  L8352                
L6928:
        join (32|M0)                         L8352                                
L6944:
(f0.0)  goto (32|M0)                         L7008                  L7008                
L6960:
        send.slm (16|M0)         r126     r18     null:0  0x0            0x04200500           {$11} // wr:2+0, rd:2; load.slm.d32.a32
        send.slm (16|M16)        r124     r16     null:0  0x0            0x04200500           {$2} // wr:2+0, rd:2; load.slm.d32.a32
        goto (32|M0)                         L7008                  L7152                
L7008:
        join (32|M0)                         L7152                                
L7024:
        send.slm (16|M0)         r126     r18     null:0  0x0            0x04200500           {$11} // wr:2+0, rd:2; load.slm.d32.a32
        send.slm (16|M16)        r124     r16     null:0  0x0            0x04200500           {$2} // wr:2+0, rd:2; load.slm.d32.a32
        cmp (16|M0)   (eq)f1.0   null<1>:d     r126.0<1;1,0>:d   -1:w               {$11.dst}
        cmp (16|M16)  (eq)f1.0   null<1>:d     r124.0<1;1,0>:d   -1:w               {$2.dst}
(~f1.0) goto (32|M0)                         L7152                  L7152                
L7104:
        mov (16|M0)              r70.0<1>:d    0:w                              
        mov (16|M16)             r72.0<1>:d    0:w                              
        goto (32|M0)                         L7152                  L8352                
L7152:
        join (32|M0)                         L8352                                
L7168:
(W)     cmp (16|M0)   (eq)f1.0   null<1>:d     r8.5<0;1,0>:d     0:w              
(W)     cmp (16|M16)  (eq)f1.0   null<1>:d     r8.5<0;1,0>:d     0:w              
(~f1.0) goto (32|M0)                         L7296                  L7296                
L7216:
        mov (16|M0)              r70.0<1>:d    0:w                              
        mov (16|M16)             r72.0<1>:d    0:w                              
        mov (16|M0)              r20.0<1>:d    3072:w                              
        mov (16|M16)             r22.0<1>:d    3072:w                              
        goto (32|M0)                         L7296                  L8216                
L7296:
        join (32|M0)                         L8216                                
L7312:
        mov (16|M0)              r12.0<1>:d    0:w                              
        sync.nop                             null                             {Compacted,$15.src}
        mov (16|M16)             r14.0<1>:d    0:w                               {$10.src}
        mov (16|M0)              r70.0<1>:d    0:w                              
        mov (16|M16)             r72.0<1>:d    0:w                              
(W)     mov (1|M0)               r9.1<1>:d     0:w                              
L7400:
(W)     shl (1|M0)               r9.2<1>:d     r9.1<0;1,0>:d     2:w               {I@1}
(W)     mov (1|M0)               r3.0<1>:ud    r9.2<0;1,0>:ud                   {I@1}
(W)     add (1|M0)               r5.0<1>:d     r9.2<0;1,0>:d     2048:w              
        sync.nop                             null                             {Compacted,$6.src}
(W)     send.slm (1|M0)          r4       r3      null:0  0x0            0x02108500           {A@2,$4} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     cmp (16|M0)   (eq)f1.0   null<1>:d     r4.0<0;1,0>:d     0:w               {$4.dst}
(W)     cmp (16|M16)  (eq)f1.0   null<1>:d     r4.0<0;1,0>:d     0:w              
(W)     send.slm (1|M0)          r4       r5      null:0  0x0            0x02108500           {A@1,$9} // wr:1+0, rd:1; load.slm.d32x1t.a32
(f1.0)  goto (32|M0)                         L7584                  L7584                
L7536:
        mov (16|M0)              r100.0<1>:d   0:w                              
        mov (16|M16)             r102.0<1>:d   0:w                              
        goto (32|M0)                         L7584                  L7856                
L7584:
        join (32|M0)                         L7856                                
L7600:
(W)     add (1|M0)               r3.0<1>:d     r9.2<0;1,0>:d     268436480:d              
(W)     send.slm (1|M0)          r2       r3      null:0  0x0            0x02108500           {A@1,$4} // wr:1+0, rd:1; load.slm.d32x1t.a32
        cmp (16|M0)   (gt)f1.0   null<1>:d     r2.0<0;1,0>:ud    r74.0<1;1,0>:ud  {$4.dst}
        cmp (16|M16)  (gt)f1.0   null<1>:d     r2.0<0;1,0>:ud    r76.0<1;1,0>:ud 
(~f1.0) goto (32|M0)                         L7728                  L7728                
L7680:
        mov (16|M0)              r100.0<1>:d   1:w                              
        mov (16|M16)             r102.0<1>:d   1:w                              
        goto (32|M0)                         L7728                  L7856                
L7728:
        join (32|M0)                         L7856                                
L7744:
        cmp (16|M0)   (lt)f1.0   null<1>:d     r9.1<0;1,0>:ud    r64.0<1;1,0>:ud 
        cmp (16|M16)  (lt)f1.0   null<1>:d     r9.1<0;1,0>:ud    r62.0<1;1,0>:ud 
(f1.0)  cmp (16|M0)   (eq)f1.0   null<1>:d     r2.0<0;1,0>:d     r74.0<1;1,0>:d  
(f1.0)  cmp (16|M16)  (eq)f1.0   null<1>:d     r2.0<0;1,0>:d     r76.0<1;1,0>:d  
(W)     mov (1|M0)               r3.0<1>:hf    0x1:hf                             
(f1.0)  sel (16|M0)              r100.0<1>:d   r3.0<0;1,0>:w     0:w               {F@1}
(f1.0)  sel (16|M16)             r102.0<1>:d   r3.0<0;1,0>:w     0:w              
L7856:
        join (32|M0)                         L8128                                
L7872:
        cmp (16|M0)   (lt)f1.0   null<1>:d     r9.1<0;1,0>:ud    r64.0<1;1,0>:ud 
        cmp (16|M16)  (lt)f1.0   null<1>:d     r9.1<0;1,0>:ud    r62.0<1;1,0>:ud 
        sync.nop                             null                             {Compacted,$9.dst}
(f1.0)  cmp (16|M0)   (eq)f1.0   null<1>:d     r4.0<0;1,0>:d     r126.0<1;1,0>:d  {$11.dst}
(f1.0)  cmp (16|M16)  (eq)f1.0   null<1>:d     r4.0<0;1,0>:d     r124.0<1;1,0>:d  {$2.dst}
(~f1.0) cmp (16|M0)   (lt)f1.0   null<1>:d     r4.0<0;1,0>:ud    r126.0<1;1,0>:ud
(~f1.0) cmp (16|M16)  (lt)f1.0   null<1>:d     r4.0<0;1,0>:ud    r124.0<1;1,0>:ud
(W)     mov (1|M0)               r3.0<1>:hf    0x1:hf                              {I@7}
(W)     add (1|M0)               r9.1<1>:d     r9.1<0;1,0>:d     1:w               {Compacted}
(f1.0)  sel (16|M0)              r4.0<1>:d     r3.0<0;1,0>:w     0:w               {F@1}
        sync.allrd                           ($1,$3,$12,$14)                
(f1.0)  sel (16|M16)             r10.0<1>:d    r3.0<0;1,0>:w     0:w               {$5.src}
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r9.1<0;1,0>:ud    r8.5<0;1,0>:ud   {I@3}
(W)     cmp (16|M16)  (lt)f1.0   null<1>:d     r9.1<0;1,0>:ud    r8.5<0;1,0>:ud  
        add (16|M0)              r70.0<1>:d    r70.0<1;1,0>:d    r100.0<1;1,0>:d  {Compacted}
        add (16|M16)             r72.0<1>:d    r72.0<1;1,0>:d    r102.0<1;1,0>:d  {Compacted}
        add (16|M0)              r12.0<1>:d    r12.0<1;1,0>:d    r4.0<1;1,0>:d    {Compacted,I@6}
        add (16|M16)             r14.0<1>:d    r14.0<1;1,0>:d    r10.0<1;1,0>:d   {Compacted,I@6}
(f1.0)  goto.b (32|M0)                       L8128                  L7400                
L8128:
        join (32|M0)                         L8216                                
L8144:
        sync.nop                             null                             {Compacted,$9.dst}
        shl (16|M0)              r4.0<1>:d     r12.0<1;1,0>:d    2:w               {Compacted,I@4}
        sync.allrd                           ($1,$3,$5,$12,$14)                
        shl (16|M16)             r10.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@4}
        add (16|M0)              r20.0<1>:d    r4.0<1;1,0>:d     3072:w               {I@2}
        add (16|M16)             r22.0<1>:d    r10.0<1;1,0>:d    3072:w               {I@2}
L8216:
        join (32|M0)                         L8352                                
L8232:
        cmp (16|M0)   (eq)f1.0   null<1>:d     r126.0<1;1,0>:d   -1:w               {$11.dst}
        cmp (16|M16)  (eq)f1.0   null<1>:d     r124.0<1;1,0>:d   -1:w               {$2.dst}
(f1.0)  goto (32|M0)                         L8352                  L8352                
L8280:
        sync.nop                             null                             {Compacted,$9.dst}
        add (16|M0)              r4.0<1>:d     r64.0<1;1,0>:d    1:w               {Compacted,$6.src}
        sync.allrd                           ($1,$3,$5,$12,$14,$15)                
        add (16|M16)             r10.0<1>:d    r62.0<1;1,0>:d    1:w               {Compacted,$10.src}
        send.slm (16|M0)         null     r20     r4:2    0x0            0x04000504           {A@2,$4} // wr:2+2, rd:0; store.slm.d32.a32
        send.slm (16|M16)        null     r22     r10:2   0x0            0x04000504           {A@1,$5} // wr:2+2, rd:0; store.slm.d32.a32
L8352:
        join (32|M0)                         L8368                                
L8368:
        sync.allwr                           ($2,$9)                
(W)     send.slm (1|M0)          r3       r94     null:0  0x0            0x0210001F           {$11} // wr:1+0, rd:1; fence.slm.none.group
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (1|M0)               r4.2<1>:f     0.0:f                               {Compacted,$6.src}
(W)     mov (2|M0)               r4.10<1>:ub   r94.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r3.0<1;1,0>:ud                   {$11.dst}
(W)     send.gtwy (1|M0)         null     r4      null:0  0x0            0x02000004           {A@2,$6} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(f0.0)  goto (32|M0)                         L9280                  L9280                
L8496:
        sync.nop                             null                             {Compacted,$6.src}
        add (16|M0)              r4.0<1>:d     r70.0<1;1,0>:d    2:w               {Compacted,$9.src}
        sync.allrd                           ($1,$3,$5,$10,$12,$14,$15)                
        shl (16|M0)              r10.0<1>:d    r4.0<1;1,0>:d     2:w               {Compacted,I@1}
        add (16|M16)             r12.0<1>:d    r72.0<1;1,0>:d    2:w               {Compacted}
        addc (8|M0)              r14.0<1>:ud   r10.0<1;1,0>:ud   r8.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        sync.allrd                           ($0,$2)                
        shl (16|M16)             r16.0<1>:d    r12.0<1;1,0>:d    2:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$11.src}
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$13.src}
        addc (8|M8)              r15.0<1>:ud   r11.0<1;1,0>:ud   r8.2<0;1,0>:ud   {AccWrEn}
        add (16|M0)              r20.0<1>:d    r70.0<1;1,0>:d    512:w               {Compacted}
        mov (8|M8)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M16)             r24.0<1>:ud   r16.0<1;1,0>:ud   r8.2<0;1,0>:ud   {AccWrEn,I@5}
        shl (16|M0)              r26.0<1>:d    r70.0<1;1,0>:d    2:w               {Compacted,$8.src}
        shl (16|M16)             r28.0<1>:d    r72.0<1;1,0>:d    2:w               {Compacted,$7.src}
        shl (16|M0)              r30.0<1>:d    r20.0<1;1,0>:d    2:w               {Compacted,I@5}
        mov (8|M16)              r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M24)             r25.0<1>:ud   r17.0<1;1,0>:ud   r8.2<0;1,0>:ud   {AccWrEn}
        add (16|M0)              r26.0<1>:d    r26.0<1;1,0>:d    3072:w               {I@5}
        add (16|M16)             r28.0<1>:d    r28.0<1;1,0>:d    3072:w               {I@5}
        add (16|M16)             r32.0<1>:d    r72.0<1;1,0>:d    512:w               {Compacted}
        mov (8|M24)              r34.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r10.0<1>:ud   r30.0<1;1,0>:ud   r7.4<0;1,0>:ud   {AccWrEn,Compacted,I@7}
        send.slm (16|M0)         r80      r26     null:0  0x0            0x04200500           {A@5,$4} // wr:2+0, rd:2; load.slm.d32.a32
        send.slm (16|M16)        r78      r28     null:0  0x0            0x04200500           {A@4,$12} // wr:2+0, rd:2; load.slm.d32.a32
        shl (16|M16)             r36.0<1>:d    r32.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r38.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r31.0<1;1,0>:ud   r7.4<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r4.0<1>:ud    r4.0<1;1,0>:ud    30:w              
        mov (8|M8)               r40.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M16)             r16.0<1>:ud   r36.0<1;1,0>:ud   r7.4<0;1,0>:ud   {AccWrEn,I@5}
        shr (16|M16)             r12.0<1>:ud   r12.0<1;1,0>:ud   30:w              
        mov (8|M16)              r42.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M24)             r17.0<1>:ud   r37.0<1;1,0>:ud   r7.4<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r20.0<1>:ud   r20.0<1;1,0>:ud   30:w              
        shr (16|M16)             r32.0<1>:ud   r32.0<1;1,0>:ud   30:w              
        shl (16|M0)              r44.0<1>:d    r80.0<1;1,0>:d    16:w               {Compacted,$4.dst}
        shl (16|M16)             r46.0<1>:d    r78.0<1;1,0>:d    16:w               {Compacted,$12.dst}
        mov (8|M24)              r48.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r49.1<2>:ud   r18.0<1;0>:ud     r4.0<1;0>:ud      r8.3<0>:ud       {I@7}
        add3 (8|M8)              r51.1<2>:ud   r22.0<1;0>:ud     r5.0<1;0>:ud      r8.3<0>:ud      
        add3 (8|M16)             r53.1<2>:ud   r6.0<1;0>:ud      r12.0<1;0>:ud     r8.3<0>:ud       {I@7}
        add3 (8|M24)             r55.1<2>:ud   r34.0<1;0>:ud     r13.0<1;0>:ud     r8.3<0>:ud      
        add3 (8|M0)              r57.1<2>:ud   r38.0<1;0>:ud     r20.0<1;0>:ud     r7.5<0>:ud       {I@7}
        add3 (8|M8)              r59.1<2>:ud   r40.0<1;0>:ud     r21.0<1;0>:ud     r7.5<0>:ud      
        or (16|M0)               r26.0<1>:d    r44.0<1;1,0>:d    r64.0<1;1,0>:d   {Compacted,I@7}
        or (16|M16)              r28.0<1>:d    r46.0<1;1,0>:d    r62.0<1;1,0>:d   {Compacted,I@7}
        mov (8|M0)               r49.0<2>:d    r14.0<1;1,0>:d                  
        mov (8|M8)               r51.0<2>:d    r15.0<1;1,0>:d                  
        mov (8|M16)              r53.0<2>:d    r24.0<1;1,0>:d                  
        mov (8|M24)              r55.0<2>:d    r25.0<1;1,0>:d                  
        mov (8|M0)               r57.0<2>:d    r10.0<1;1,0>:d                  
        mov (8|M8)               r59.0<2>:d    r11.0<1;1,0>:d                  
        add3 (8|M16)             r43.1<2>:ud   r42.0<1;0>:ud     r32.0<1;0>:ud     r7.5<0>:ud      
        add3 (8|M24)             r45.1<2>:ud   r48.0<1;0>:ud     r33.0<1;0>:ud     r7.5<0>:ud      
        mov (8|M16)              r43.0<2>:d    r16.0<1;1,0>:d                  
        mov (8|M24)              r45.0<2>:d    r17.0<1;1,0>:d                  
        send.ugm (16|M0)         null     r49     r26:2   0x0            0x08000584           {A@7,$4} // wr:4+2, rd:0; store.ugm.d32.a64
        send.ugm (16|M16)        null     r53     r28:2   0x0            0x08000584           {A@7,$3} // wr:4+2, rd:0; store.ugm.d32.a64
        send.ugm (16|M0)         null     r57     r64:2   0x0            0x08000584           {A@5,$1} // wr:4+2, rd:0; store.ugm.d32.a64
        send.ugm (16|M16)        null     r43     r62:2   0x0            0x08000584           {A@1,$14} // wr:4+2, rd:0; store.ugm.d32.a64
L9280:
        join (32|M0)                         L9296                                
L9296:
(W)     mov (1|M0)               r2.2<1>:d     r7.4<0;1,0>:d                   
        sync.nop                             null                             {Compacted,$6.src}
        add (16|M0)              r4.0<1>:d     r68.0<1;1,0>:d    4096:w               {$9.src}
        sync.allrd                           ($0,$2)                
        addc (8|M0)              r16.0<1>:ud   r2.2<0;1,0>:ud    r68.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
        send.slm (16|M0)         null     r4      r80:2   0x0            0x04000504           {A@2,$9} // wr:2+2, rd:0; store.slm.d32.a32
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r17.0<1>:ud   r2.2<0;1,0>:ud    r69.0<1;1,0>:ud  {AccWrEn}
        sync.allrd                           ($1,$3,$5,$12,$14,$15)                
        add (16|M16)             r10.0<1>:d    r66.0<1;1,0>:d    4096:w               {$10.src}
        mov (8|M8)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M16)             r4.0<1>:ud    r2.2<0;1,0>:ud    r66.0<1;1,0>:ud  {AccWrEn,$9.src}
        send.slm (16|M16)        null     r10     r78:2   0x0            0x04000504           {A@3,$0} // wr:2+2, rd:0; store.slm.d32.a32
        mov (8|M16)              r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$0.src}
        addc (8|M24)             r5.0<1>:ud    r2.2<0;1,0>:ud    r67.0<1;1,0>:ud  {AccWrEn}
        cmp (16|M0)   (eq)f1.0   null<1>:d     r74.0<1;1,0>:d    0:w              
(W)     mov (1|M0)               r2.1<1>:d     r7.5<0;1,0>:d                   
        mov (8|M24)              r28.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$7.src}
(W)     addc (1|M0)              r3.0<1>:ud    r2.2<0;1,0>:ud    0x400:ud              {AccWrEn}
        cmp (16|M16)  (eq)f1.0   null<1>:d     r76.0<1;1,0>:d    0:w              
        sync.allrd                           ($11,$13)                
        add (8|M0)               r18.1<2>:ud   r6.0<1;1,0>:ud    r2.1<0;1,0>:ud   {I@4}
        sync.allrd                           ($4,$8)                
        add (8|M24)              r25.1<2>:ud   r28.0<1;1,0>:ud   r2.1<0;1,0>:ud   {I@4}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r28.0<1>:ud   r3.0<0;1,0>:ud    r68.0<1;1,0>:ud  {AccWrEn,Compacted,I@5}
(~f1.0) sel (16|M0)              r12.0<1>:d    r80.0<1;1,0>:d    0:w              
        add (8|M8)               r20.1<2>:ud   r22.0<1;1,0>:ud   r2.1<0;1,0>:ud  
        mov (8|M0)               r18.0<2>:d    r16.0<1;1,0>:d                  
        mov (8|M8)               r20.0<2>:d    r17.0<1;1,0>:d                  
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r29.0<1>:ud   r3.0<0;1,0>:ud    r69.0<1;1,0>:ud  {AccWrEn}
        send.ugm (16|M0)         null     r18     r12:2   0x0            0x08000584           {A@3,$5} // wr:4+2, rd:0; store.ugm.d32.a64
        add (8|M16)              r23.1<2>:ud   r10.0<1;1,0>:ud   r2.1<0;1,0>:ud  
(~f1.0) sel (16|M16)             r14.0<1>:d    r78.0<1;1,0>:d    0:w              
        mov (8|M24)              r25.0<2>:d    r5.0<1;1,0>:d                   
        mov (8|M16)              r23.0<2>:d    r4.0<1;1,0>:d                   
        mov (8|M8)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M16)             r12.0<1>:ud   r3.0<0;1,0>:ud    r66.0<1;1,0>:ud  {AccWrEn,$5.src}
        send.ugm (16|M16)        null     r23     r14:2   0x0            0x08000584           {A@3,$6} // wr:4+2, rd:0; store.ugm.d32.a64
        add (16|M0)              r30.0<1>:d    r70.0<1;1,0>:d    1:w               {Compacted}
        add (16|M16)             r32.0<1>:d    r72.0<1;1,0>:d    1:w               {Compacted}
        mov (8|M16)              r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$6.src}
        addc (8|M24)             r13.0<1>:ud   r3.0<0;1,0>:ud    r67.0<1;1,0>:ud  {AccWrEn}
(W)     add (1|M0)               r3.1<1>:ud    r6.0<0;1,0>:ud    r2.1<0;1,0>:ud  
(~f0.0) sel (16|M0)              r34.0<1>:d    r30.0<1;1,0>:d    0:w               {I@5}
(~f0.0) sel (16|M16)             r10.0<1>:d    r32.0<1;1,0>:d    0:w               {I@5}
        mov (8|M24)              r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               f0.0<1>:ud    r8.7<0;1,0>:ud                  
        add (8|M0)               r36.1<2>:ud   r16.0<1;1,0>:ud   r3.1<0;1,0>:ud   {I@5}
        add (8|M8)               r38.1<2>:ud   r4.0<1;1,0>:ud    r3.1<0;1,0>:ud  
        add (8|M16)              r17.1<2>:ud   r14.0<1;1,0>:ud   r3.1<0;1,0>:ud  
        add (8|M24)              r19.1<2>:ud   r22.0<1;1,0>:ud   r3.1<0;1,0>:ud   {I@5}
        mov (8|M0)               r36.0<2>:d    r28.0<1;1,0>:d                  
        mov (8|M8)               r38.0<2>:d    r29.0<1;1,0>:d                  
        mov (8|M16)              r17.0<2>:d    r12.0<1;1,0>:d                  
        mov (8|M24)              r19.0<2>:d    r13.0<1;1,0>:d                  
        send.ugm (16|M0)         null     r36     r34:2   0x0            0x08000584           {A@3,$7} // wr:4+2, rd:0; store.ugm.d32.a64
        send.ugm (16|M16)        null     r17     r10:2   0x0            0x08000584           {A@1,$8} // wr:4+2, rd:0; store.ugm.d32.a64
(~f0.0) goto (32|M0)                         L10584                  L10584                
L10144:
(W)     mov (1|M0)               r3.0<1>:f     0x10001400:f                              
(W)     addc (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    0xC00:ud              {AccWrEn}
(W)     send.slm (1|M0)          r2       r3      null:0  0x0            0x02108500           {A@1,$9} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (2|M0)               r11.0<1>:f    r8.0<1;1,0>:f                    {Compacted,$8.src}
(W)     mov (1|M0)               r6.0<2>:f     r4.0<0;1,0>:f                    {Compacted}
        sync.nop                             null                             {Compacted,$9.dst}
(W)     add (1|M0)               r6.1<2>:ud    r5.0<0;1,0>:ud    r2.1<0;1,0>:ud   {I@1}
(W)     cmp (1|M0)    (eq)f0.0   r9.1<1>:d     r2.0<0;1,0>:d     0:w               {Compacted}
(W)     cmp (16|M0)   (eq)f1.0   null<1>:d     r2.0<0;1,0>:d     0:w              
(W)     cmp (16|M16)  (eq)f1.0   null<1>:d     r2.0<0;1,0>:d     0:w              
(W)     mov (1|M0)               r10.0<1>:d    -r9.1<0;1,0>:d                   {I@3}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r6      r2:1    0x0            0x02008584           {$10} // wr:1+1, rd:0; store.ugm.d32x1t.a64
(W)     send.ugm (1|M0)          null     r11     r10:1   0x0            0x02008584           {A@1,$12} // wr:1+1, rd:0; store.ugm.d32x1t.a64
(f1.0)  goto (32|M0)                         L10424                  L10424                
L10352:
(W)     mov (1|M0)               r3.0<1>:d     r8.4<0;1,0>:d                   
(W)     mov (1|M0)               r3.1<1>:d     r2.0<0;1,0>:d                   
(W)     mov (2|M0)               r4.0<1>:ud    r8.2<1;1,0>:ud                  
(W)     mov (2|M0)               r5.0<1>:f     r3.0<1;1,0>:f                    {Compacted,A@2}
(W)     send.ugm (1|M0)          null     r4      r5:1    0x0            0x02009584           {A@1,$13} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L10424:
        join (32|M0)                         L10584                                
L10440:
(W)     addc (1|M0)              r3.0<1>:ud    r7.2<0;1,0>:ud    0x800:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$13.src}
        sync.nop                             null                             {Compacted,$10.src}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r7.3<0;1,0>:ud   {I@1}
(W)     send.ugm (1|M0)          r5       r6      null:0  0x0            0x02108580           {A@1,$15} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     add (1|M0)               r6.2<1>:d     r5.0<0;1,0>:d     1:w               {Compacted,$15.dst}
(W)     add (1|M0)               r9.1<1>:d     r5.0<0;1,0>:d     3:w               {Compacted}
        sync.nop                             null                             {Compacted,$12.src}
(W)     cmp (1|M0)    (lt)f0.0   r10.0<1>:ud   r6.2<0;1,0>:ud    0xFFFFFFFE:ud              {I@2}
(W)     bfn.0xD8 (1|M0)          r12.0<1>:ud   r10.0<0;0>:ud     r6.2<0;0>:ud      r9.1<0>:ud       {I@1} // s0&s1|~s0&s2
(W)     send.ugm (1|M0)          null     r6      r12:1   0x0            0x02008584           {A@1,$0} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L10584:
        join (32|M0)                         L10600                                
L10600:
        sync.allwr                           ($2,$11)                
(W)     send.slm (1|M0)          r3       r94     null:0  0x0            0x0210001F           {$3} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (8|M0)               null<1>:ud    r3.0<1;1,0>:ud                   {$3.dst}
        sync.nop                             null                             {Compacted,$13.src}
(W)     send.ugm (1|M0)          r4       r94     null:0  0x0            0x0210001F           {$4} // wr:1+0, rd:1; fence.ugm.none.group
(W)     mov (1|M0)               r5.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r5.10<1>:ub   r94.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r4.0<1;1,0>:ud                   {$4.dst}
(W)     send.gtwy (1|M0)         null     r5      null:0  0x0            0x02000004           {A@2,$5} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (16|M16)  (eq)f1.0   null<1>:d     r78.0<1;1,0>:d    0:w              
        cmp (16|M16)  (eq)f0.0   null<1>:d     r76.0<1;1,0>:d    0:w              
        sync.nop                             null                             {Compacted,$0.src}
(W)     mov (1|M0)               r6.0<1>:hf    0x1:hf                              {$10.src}
        cmp (16|M0)   (eq)f0.0   null<1>:d     r80.0<1;1,0>:d    0:w               {Compacted}
(f0.0)  sel (16|M16)             acc0.0<1>:uw  r6.0<0;1,0>:uw    0x0:uw              {F@1}
(f1.0)  sel (16|M16)             acc2.0<1>:uw  r6.0<0;1,0>:uw    0x0:uw             
(~f0.0) cmp (16|M0)   (eq)f0.0   null<1>:d     r74.0<1;1,0>:d    0:w              
        or (16|M16)   (ne)f0.0   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(f0.0)  goto (32|M0)                         L11296                  L11296                
L10888:
(W)     addc (1|M0)              r3.0<1>:ud    r7.2<0;1,0>:ud    0x800:ud              {AccWrEn}
        add (16|M0)              r12.0<1>:d    r80.0<1;1,0>:d    255:w               {Compacted}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r7.3<0;1,0>:ud   {I@1}
        sync.nop                             null                             {Compacted,$12.src}
        shl (16|M0)              r10.0<1>:d    r12.0<1;1,0>:d    2:w               {Compacted,$8.src}
        sync.nop                             null                             {Compacted,$5.src}
(W)     send.ugm (1|M0)          r5       r6      null:0  0x0            0x02108580           {A@1,$6} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        add (16|M16)             r14.0<1>:d    r78.0<1;1,0>:d    255:w               {Compacted}
        addc (8|M0)              r18.0<1>:ud   r10.0<1;1,0>:ud   r7.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        shl (16|M16)             r16.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@2}
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r19.0<1>:ud   r11.0<1;1,0>:ud   r7.2<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r12.0<1>:ud   r12.0<1;1,0>:ud   30:w              
        mov (8|M8)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M16)             r26.0<1>:ud   r16.0<1;1,0>:ud   r7.2<0;1,0>:ud   {AccWrEn,I@5}
        shr (16|M16)             r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        mov (8|M16)              r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$6.src}
        addc (8|M24)             r27.0<1>:ud   r17.0<1;1,0>:ud   r7.2<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r21.1<2>:ud   r20.0<1;0>:ud     r12.0<1;0>:ud     r7.3<0>:ud       {I@6}
        mov (8|M24)              r32.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M8)              r23.1<2>:ud   r4.0<1;0>:ud      r13.0<1;0>:ud     r7.3<0>:ud       {I@7}
        add3 (8|M16)             r28.1<2>:ud   r6.0<1;0>:ud      r14.0<1;0>:ud     r7.3<0>:ud       {I@5}
        mov (8|M0)               r21.0<2>:d    r18.0<1;1,0>:d                  
        add3 (8|M24)             r30.1<2>:ud   r32.0<1;0>:ud     r15.0<1;0>:ud     r7.3<0>:ud       {I@4}
        mov (8|M8)               r23.0<2>:d    r19.0<1;1,0>:d                  
        mov (8|M16)              r28.0<2>:d    r26.0<1;1,0>:d                  
        mov (8|M24)              r30.0<2>:d    r27.0<1;1,0>:d                  
        mov (16|M0)              r10.0<1>:f    r5.0<0;1,0>:f                    {Compacted,$6.dst}
        mov (16|M16)             r12.0<1>:f    r5.0<0;1,0>:f                    {Compacted,I@7}
        send.ugm (16|M0)         null     r21     r10:2   0x0            0x08000584           {A@2,$9} // wr:4+2, rd:0; store.ugm.d32.a64
        send.ugm (16|M16)        null     r28     r12:2   0x0            0x08000584           {A@1,$10} // wr:4+2, rd:0; store.ugm.d32.a64
L11296:
        join (32|M0)                         L11312                                
L11312:
        cmp (16|M16)  (gt)f0.0   null<1>:d     r8.6<0;1,0>:ud    r62.0<1;1,0>:ud 
        cmp (16|M16)  (eq)f1.0   null<1>:d     r9.0<0;1,0>:d     1:w              
        cmp (16|M0)   (gt)f1.0   null<1>:d     r8.6<0;1,0>:ud    r64.0<1;1,0>:ud 
(W)     mov (1|M0)               r3.0<1>:hf    0x1:hf                             
(f1.0)  sel (16|M16)             acc0.0<1>:uw  r3.0<0;1,0>:uw    0x0:uw              {F@1}
(f0.0)  sel (16|M16)             acc2.0<1>:uw  r3.0<0;1,0>:uw    0x0:uw             
(f1.0)  cmp (16|M0)   (eq)f1.0   null<1>:d     r9.0<0;1,0>:d     1:w              
        and (16|M16)  (ne)f1.0   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(~f1.0) goto (32|M0)                         L12072                  L12072                
L11456:
        addc (8|M0)              r4.0<1>:ud    r7.0<0;1,0>:ud    r68.0<1;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r5.0<1>:ud    r7.0<0;1,0>:ud    r69.0<1;1,0>:ud  {AccWrEn,$5.src}
        sync.nop                             null                             {Compacted,$8.src}
        add (8|M0)               r17.1<2>:ud   r6.0<1;1,0>:ud    r7.1<0;1,0>:ud   {I@2}
        sync.nop                             null                             {Compacted,$9.src}
        mov (8|M8)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$12.src}
        addc (8|M16)             r12.0<1>:ud   r7.0<0;1,0>:ud    r66.0<1;1,0>:ud  {AccWrEn,$10.src}
        mov (8|M0)               r17.0<2>:d    r4.0<1;1,0>:d                   
        mov (8|M16)              r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M24)             r13.0<1>:ud   r7.0<0;1,0>:ud    r67.0<1;1,0>:ud  {AccWrEn}
        add (8|M8)               r19.1<2>:ud   r10.0<1;1,0>:ud   r7.1<0;1,0>:ud   {I@5}
        mov (8|M24)              r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M16)              r21.1<2>:ud   r14.0<1;1,0>:ud   r7.1<0;1,0>:ud   {I@4}
        mov (8|M8)               r19.0<2>:d    r5.0<1;1,0>:d                   
        add (8|M24)              r23.1<2>:ud   r16.0<1;1,0>:ud   r7.1<0;1,0>:ud   {I@3}
        mov (8|M16)              r21.0<2>:d    r12.0<1;1,0>:d                  
        mov (8|M24)              r23.0<2>:d    r13.0<1;1,0>:d                  
        send.ugm (16|M0)         r26      r17     null:0  0x0            0x08200580           {A@4,$13} // wr:4+0, rd:2; load.ugm.d32.a64
        send.ugm (16|M16)        r28      r21     null:0  0x0            0x08200580           {A@1,$15} // wr:4+0, rd:2; load.ugm.d32.a64
        addc (8|M0)              r30.0<1>:ud   r7.6<0;1,0>:ud    r68.0<1;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r31.0<1>:ud   r7.6<0;1,0>:ud    r69.0<1;1,0>:ud  {AccWrEn}
        add (8|M0)               r32.1<2>:ud   r6.0<1;1,0>:ud    r7.7<0;1,0>:ud   {I@2}
        mov (8|M8)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M16)             r4.0<1>:ud    r7.6<0;1,0>:ud    r66.0<1;1,0>:ud  {AccWrEn}
        mov (8|M0)               r32.0<2>:d    r30.0<1;1,0>:d                  
        mov (8|M16)              r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M24)             r5.0<1>:ud    r7.6<0;1,0>:ud    r67.0<1;1,0>:ud  {AccWrEn}
        sync.nop                             null                             {Compacted,$7.src}
        add (8|M8)               r34.1<2>:ud   r10.0<1;1,0>:ud   r7.7<0;1,0>:ud   {I@5}
        mov (8|M24)              r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$13.src}
        add (8|M16)              r36.1<2>:ud   r16.0<1;1,0>:ud   r7.7<0;1,0>:ud   {I@4}
        mov (8|M8)               r34.0<2>:d    r31.0<1;1,0>:d                  
        add (8|M24)              r38.1<2>:ud   r18.0<1;1,0>:ud   r7.7<0;1,0>:ud   {I@3}
        mov (8|M16)              r36.0<2>:d    r4.0<1;1,0>:d                   
        mov (8|M24)              r38.0<2>:d    r5.0<1;1,0>:d                   
        shl (16|M0)              r26.0<1>:d    r26.0<1;1,0>:d    2:w               {Compacted,$13.dst}
        shl (16|M16)             r28.0<1>:d    r28.0<1;1,0>:d    2:w               {Compacted,$15.dst}
        add (16|M0)              r26.0<1>:d    r26.0<1;1,0>:d    4096:w               {I@2}
        add (16|M16)             r28.0<1>:d    r28.0<1;1,0>:d    4096:w               {I@2}
        send.slm (16|M0)         r14      r26     null:0  0x0            0x04200500           {A@2,$0} // wr:2+0, rd:2; load.slm.d32.a32
        send.slm (16|M16)        r12      r28     null:0  0x0            0x04200500           {A@1,$2} // wr:2+0, rd:2; load.slm.d32.a32
        add (16|M0)              r20.0<1>:d    r14.0<1;1,0>:d    -1:w               {Compacted,$0.dst}
        add (16|M16)             r22.0<1>:d    r12.0<1;1,0>:d    -1:w               {Compacted,$2.dst}
        send.ugm (16|M0)         null     r32     r20:2   0x0            0x08000584           {A@2,$3} // wr:4+2, rd:0; store.ugm.d32.a64
        send.ugm (16|M16)        null     r36     r22:2   0x0            0x08000584           {A@1,$4} // wr:4+2, rd:0; store.ugm.d32.a64
L12072:
        join (32|M0)                         L12088                                
L12088:
(W)     mov (8|M0)               r127.0<1>:f   r94.0<1;1,0>:f                   {Compacted,$11.dst}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L12112:
(W)     mov (16|M0)              null<1>:ud    0xE9B87783:ud                             
(W)     mov (16|M0)              null<1>:ud    0x99BCC65F:ud                             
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
