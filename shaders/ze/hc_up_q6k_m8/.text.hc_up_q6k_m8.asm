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
(W)     mov (8|M0)               r109.0<1>:ud  r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r5.6<0;1,0>:d     0:w               {A@1}
(W)     shl (1|M0)               r115.1<1>:d   r109.1<0;1,0>:d   5:w               {Compacted,I@3}
(f1.0)  goto (8|M0)                          L8560                  L8560                
L344:
(W)     shr (1|M0)               r2.0<1>:ud    r109.8<0;1,0>:ub  2:w               {$0.dst}
(W)     shl (1|M0)               r114.6<1>:d   r109.8<0;1,0>:ub  3:w              
        mov (8|M0)               r4.0<1>:w     0x76543210:v                              
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.8<0;1,0>:uw   {Compacted,I@3}
(W)     and (1|M0)               r114.5<1>:d   r114.6<0;1,0>:d   24:w               {I@3}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.4<0;1,0>:d    {Compacted,$1.dst}
        shl (8|M0)               r7.0<1>:d     r4.0<1;1,0>:w     1:w               {I@4}
(W)     add3 (1|M0)              r2.1<1>:d     r3.0<0;0>:d       r115.1<0;0>:d     r114.5<0>:d      {I@2}
        and (8|M0)               r113.0<1>:d   r7.0<1;1,0>:d     24:w               {Compacted,I@2}
(W)     add (1|M0)               r115.0<1>:d   r5.6<0;1,0>:d     -1:w               {Compacted}
(W)     add (1|M0)               r110.7<1>:d   r5.7<0;1,0>:d     212:w              
(W)     mov (1|M0)               r114.0<1>:d   0:w                              
(W)     shl (1|M0)               r110.6<1>:d   r2.0<0;1,0>:d     7:w               {Compacted}
        cmp (8|M0)    (eq)f1.1   null<1>:w     r4.0<1;1,0>:w     0:w              
        shl (8|M0)               r111.0<1>:d   r4.0<1;1,0>:w     4:w              
(W)     mul (1|M0)               r114.7<1>:d   r2.1<0;1,0>:d     212:w               {I@7}
        xor (8|M0)               r112.0<1>:d   r113.0<1;1,0>:d   16:w               {Compacted,I@7}
L568:
(W)     or (1|M0)                r114.1<1>:d   r114.0<0;1,0>:d   1:w               {Compacted,I@6}
(W)     mul (1|M0)               acc0.0<1>:d   r114.0<0;1,0>:d   r5.10<0;1,0>:uw  {Compacted}
        sync.allrd                           ($3,$4,$5,$6)                
(W)     sel (1|M0)    (lt)f0.0   r2.0<1>:ud    r114.1<0;1,0>:ud  r115.0<0;1,0>:ud {I@2}
(W)     mach (1|M0)              r3.0<1>:d     r114.0<0;1,0>:d   r5.5<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r4.0<1>:d     r2.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r4.1<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@4}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
        add (8|M0)               r7.0<1>:d     r4.1<0;1,0>:d     r111.0<1;1,0>:d  {Compacted,I@2}
        add3 (8|M0)              r9.0<1>:d     r4.1<0;0>:d       r111.0<1;0>:d     128:w              
        add3 (8|M0)              r11.0<1>:d    r4.1<0;0>:d       r111.0<1;0>:d     256:w              
        add3 (8|M0)              r13.0<1>:d    r4.1<0;0>:d       r111.0<1;0>:d     384:w              
        add3 (8|M0)              r15.0<1>:d    r4.1<0;0>:d       r111.0<1;0>:d     512:w              
        add3 (8|M0)              r3.0<1>:d     r4.1<0;0>:d       r111.0<1;0>:d     640:w              
        add3 (8|M0)              r17.0<1>:d    r4.1<0;0>:d       r111.0<1;0>:d     768:w              
        add3 (8|M0)              r19.0<1>:d    r4.1<0;0>:d       r111.0<1;0>:d     896:w              
        add (8|M0)               r8.0<1>:d     r5.0<0;1,0>:d     r111.0<1;1,0>:d  {Compacted,I@7}
        add3 (8|M0)              r10.0<1>:d    r5.0<0;0>:d       r111.0<1;0>:d     128:w              
        add3 (8|M0)              r12.0<1>:d    r5.0<0;0>:d       r111.0<1;0>:d     256:w              
        add3 (8|M0)              r14.0<1>:d    r5.0<0;0>:d       r111.0<1;0>:d     384:w              
        add3 (8|M0)              r2.0<1>:d     r5.0<0;0>:d       r111.0<1;0>:d     512:w              
        add3 (8|M0)              r16.0<1>:d    r5.0<0;0>:d       r111.0<1;0>:d     640:w              
        add3 (8|M0)              r18.0<1>:d    r5.0<0;0>:d       r111.0<1;0>:d     768:w              
        add3 (8|M0)              r20.0<1>:d    r5.0<0;0>:d       r111.0<1;0>:d     896:w              
        send.ugm (8|M0)          r105     r7      null:0  a0.0        0x22403500           {ExBSO,$7} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r97      r9      null:0  a0.0        0x22403500           {ExBSO,$8} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r89      r11     null:0  a0.0        0x22403500           {ExBSO,$9} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r81      r13     null:0  a0.0        0x22403500           {ExBSO,$10} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r73      r15     null:0  a0.0        0x22403500           {ExBSO,$11} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r65      r3      null:0  a0.0        0x22403500           {ExBSO,A@7,$12} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r57      r17     null:0  a0.0        0x22403500           {ExBSO,A@7,$13} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r49      r19     null:0  a0.0        0x22403500           {ExBSO,A@7,$14} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r101     r8      null:0  a0.0        0x22403500           {ExBSO,A@7,$15} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r93      r10     null:0  a0.0        0x22403500           {ExBSO,A@7,$2} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r85      r12     null:0  a0.0        0x22403500           {ExBSO,A@6,$5} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r77      r14     null:0  a0.0        0x22403500           {ExBSO,A@5,$4} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r69      r2      null:0  a0.0        0x22403500           {ExBSO,A@4,$6} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r61      r16     null:0  a0.0        0x22403500           {ExBSO,A@3,$3} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r53      r18     null:0  a0.0        0x22403500           {ExBSO,A@2,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r45      r20     null:0  a0.0        0x22403500           {ExBSO,A@1,$1} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     mov (1|M0)               r114.4<1>:d   1:w                              
(W)     mov (1|M0)               r110.4<1>:f   0xF0F0F0F:f                              
(W)     mov (1|M0)               r110.5<1>:f   0.0:f                               {Compacted}
(W)     mov (1|M0)               r114.3<1>:d   24:w                              
(W)     mov (1|M0)               r110.3<1>:d   0:w                              
(W)     mov (1|M0)               r110.2<1>:d   r114.7<0;1,0>:d                 
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r114.1<0;1,0>:ud  r5.6<0;1,0>:ud  
(W)     shl (2|M0)               r110.0<1>:d   r114.0<1;1,0>:d   9:w               {Compacted}
L1280:
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     add3 (1|M0)              r5.0<1>:d     r5.7<0;0>:d       r110.2<0;0>:d     128:w               {I@4}
        sync.allrd                           ($4,$5)                
(W)     add (1|M0)               r2.0<1>:d     r5.7<0;1,0>:d     r110.2<0;1,0>:d  {$6.src}
(W)     add3 (1|M0)              r13.0<1>:ud   r5.7<0;0>:d       r110.2<0;0>:d     192:w               {$10.src}
        sync.nop                             null                             {Compacted,$9.src}
(W)     send.ugm (1|M0)          r11      r5      null:0  a0.0        0x2220D500           {ExBSO,A@3,$7} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        sync.allrd                           ($2,$7,$8,$15)                
(W)     send.ugm (1|M0)          r7       r2      null:0  a0.0        0x2240E500           {ExBSO,A@2,$9} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r14      r13     null:0  a0.0        0x2210B500           {ExBSO,A@1,$8} // wr:1+0, rd:1; load.ugm.d32x4t.a32.bss[a0.0]
(W)     add3 (1|M0)              r3.0<1>:ud    r5.7<0;0>:d       r110.2<0;0>:d     208:w               {$12.src}
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x22100B00           {ExBSO,A@1,$10} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$7.dst}
        shl (8|M0)               r15.0<1>:d    r11.0<1;1,0>:d    4:w               {Compacted,$11.src}
        and (8|M0)               r2.0<1>:d     r11.0<1;1,0>:d    808464432:d               {$9.src}
        and (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    808464432:d               {I@2}
        shr (8|M0)               acc0.0<1>:ud  r7.0<1;1,0>:ud    4:w               {$9.dst}
        sync.nop                             null                             {Compacted,$3.src}
        bfn.0xF8 (8|M0)          r16.0<1>:ud   r7.0<1;0>:ud      r110.4<0;0>:ud    r15.0<1>:ud      {A@2} // s0&s1|s2
        bfn.0xF8 (8|M0)          r2.0<1>:ud    acc0.0<1;0>:ud    r110.4<0;0>:ud    r2.0<1>:ud       // s0&s1|s2
        add (8|M0)               acc0.0<1>:d   r16.0<1;1,0>:d    1616928864:d               {I@2}
        shl (8|M0)               r17.0<1>:d    r11.0<1;1,0>:d    2:w               {Compacted,$13.src}
        shr (8|M0)               r20.0<1>:ud   r11.0<1;1,0>:ud   2:w               {$1.src}
        sync.nop                             null                             {Compacted,$10.dst}
(W)     mov (4|M0)               r4.1<1>:d     r14.0<1;1,0>:d                   {$8.dst}
        add (8|M0)               acc2.0<1>:d   r2.0<1;1,0>:d     1616928864:d               {I@5}
        xor (8|M0)               r15.0<1>:d    acc0.0<1;1,0>:d   -2139062144:d              
        shr (8|M0)               acc0.0<1>:ud  r8.0<1;1,0>:ud    4:w              
        and (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    808464432:d               {I@6}
        and (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    808464432:d               {I@6}
        shr (8|M0)               r22.0<1>:ud   r4.1<0;1,0>:ud    r113.0<1;1,0>:d  {I@6}
        xor (8|M0)               r21.0<1>:d    acc2.0<1;1,0>:d   -2139062144:d              
        mov (8|M0)               r27.0<4>:ub   r15.3<4;1,0>:ub                  {I@6}
        shr (8|M0)               r23.0<1>:ud   r4.1<0;1,0>:ud    r112.0<1;1,0>:d 
        sync.nop                             null                             {Compacted,$0.src}
        bfn.0xF8 (8|M0)          r18.0<1>:ud   r8.0<1;0>:ud      r110.4<0;0>:ud    r17.0<1>:ud      {I@6} // s0&s1|s2
        bfn.0xF8 (8|M0)          r20.0<1>:ud   acc0.0<1;0>:ud    r110.4<0;0>:ud    r20.0<1>:ud      {I@6} // s0&s1|s2
        mov (8|M0)               r16.0<1>:f    r22.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r31.0<4>:ub   r21.3<4;1,0>:ub                  {I@5}
        mov (8|M0)               r28.0<1>:f    r27.0<4;1,0>:b                   {I@5}
        shr (8|M0)               r19.0<1>:ud   r4.2<0;1,0>:ud    r112.0<1;1,0>:d  {$14.src}
        mov (8|M0)               r22.0<4>:ub   r15.2<4;1,0>:ub                  {F@2}
        shr (8|M0)               r24.0<1>:ud   r4.2<0;1,0>:ud    r113.0<1;1,0>:d 
        mov (8|M0)               r33.0<4>:ub   r21.2<4;1,0>:ub                 
        add (8|M0)               acc0.0<1>:d   r18.0<1;1,0>:d    1616928864:d               {I@7}
        mov (8|M0)               r27.0<1>:f    r31.0<4;1,0>:b                   {I@6}
        mul (8|M0)               acc2.0<1>:f   r108.0<1;1,0>:f   r28.0<1;1,0>:f   {Compacted,F@2}
        mov (8|M0)               r26.0<1>:f    r19.0<4;1,0>:b                   {I@5}
        mov (8|M0)               r18.0<1>:f    r23.0<4;1,0>:b                   {I@1}
        mov (8|M0)               r19.0<4>:ub   r15.1<4;1,0>:ub                  {F@2}
        mov (8|M0)               r23.0<1>:f    r22.0<4;1,0>:b                  
(W)     mov (1|M0)               r5.0<1>:f     r4.0<0;1,0>:hf                  
        mov (8|M0)               r34.0<4>:ub   r21.1<4;1,0>:ub                 
        mov (8|M0)               r25.0<1>:f    r24.0<4;1,0>:b                  
        xor (8|M0)               r17.0<1>:d    acc0.0<1;1,0>:d   -2139062144:d              
        sync.nop                             null                             {Compacted,$9.dst}
        mul (8|M0)               acc0.0<1>:f   r92.0<1;1,0>:f    r27.0<1;1,0>:f   {Compacted,I@1}
        mov (8|M0)               r30.0<1>:f    r19.0<4;1,0>:b                  
        mov (8|M0)               r22.0<1>:f    r33.0<4;1,0>:b                  
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r107.0<1;0>:f     r23.0<1>:f       {F@6}
        mul (8|M0)               r13.0<1>:f    r5.0<0;1,0>:f     r16.0<1;1,0>:f   {Compacted,F@6}
        mul (8|M0)               r2.0<1>:f     r5.0<0;1,0>:f     r18.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r35.0<4>:ub   r17.3<4;1,0>:ub                 
        mov (8|M0)               r19.0<1>:f    r34.0<4;1,0>:b                  
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r91.0<1;0>:f      r22.0<1>:f       {F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r106.0<1;0>:f     r30.0<1>:f      
        mov (8|M0)               r18.0<1>:f    r15.0<4;1,0>:b                  
        add (8|M0)               acc2.0<1>:d   r20.0<1;1,0>:d    1616928864:d               {F@7}
        mul (8|M0)               r14.0<1>:f    r5.0<0;1,0>:f     r25.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r37.0<4>:ub   r17.2<4;1,0>:ub                 
        mov (8|M0)               r31.0<1>:f    r35.0<4;1,0>:b                   {I@3}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r90.0<1;0>:f      r19.0<1>:f       {F@6}
        mov (8|M0)               r15.0<1>:f    r21.0<4;1,0>:b                  
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r105.0<1;0>:f     r18.0<1>:f       {F@5}
        mov (8|M0)               r38.0<4>:ub   r17.1<4;1,0>:ub                 
        xor (8|M0)               r3.0<1>:d     acc2.0<1;1,0>:d   -2139062144:d              
        mov (8|M0)               r33.0<1>:f    r37.0<4;1,0>:b                   {I@3}
        sync.nop                             null                             {Compacted,$8.dst}
        mul (8|M0)               acc2.0<1>:f   r100.0<1;1,0>:f   r31.0<1;1,0>:f   {Compacted,A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r89.0<1;0>:f      r15.0<1>:f       {F@4}
        mul (8|M0)               r20.0<1>:f    r5.0<0;1,0>:f     r26.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc1.0<1>:f   r110.5<0;0>:f     acc1.0<1;0>:f     r13.0<1>:f       {Compacted}
        mov (8|M0)               r34.0<1>:f    r38.0<4;1,0>:b                  
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r99.0<1;0>:f      r33.0<1>:f       {F@6}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r14.0<1>:f      
        mov (8|M0)               r26.0<4>:ub   r3.3<4;1,0>:ub                   {F@5}
        mov (8|M0)               r21.0<1>:f    r17.0<4;1,0>:b                  
        mov (8|M0)               r40.0<4>:ub   r3.2<4;1,0>:ub                  
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r98.0<1;0>:f      r34.0<1>:f       {F@4}
        mov (8|M0)               r35.0<1>:f    r26.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r41.0<4>:ub   r3.1<4;1,0>:ub                  
        mov (8|M0)               r37.0<1>:f    r40.0<4;1,0>:b                   {I@2}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r97.0<1;0>:f      r21.0<1>:f       {F@4}
        mul (8|M0)               acc2.0<1>:f   r84.0<1;1,0>:f    r35.0<1;1,0>:f   {Compacted,F@3}
        mov (8|M0)               r38.0<1>:f    r41.0<4;1,0>:b                   {I@1}
        mad (8|M0)               r16.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r2.0<1>:f       
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r83.0<1;0>:f      r37.0<1>:f       {F@5}
        mul (8|M0)               acc2.0<1>:f   r104.0<1;1,0>:f   r28.0<1;1,0>:f   {Compacted,$15.dst}
        mul (8|M0)               acc3.0<1>:f   r88.0<1;1,0>:f    r27.0<1;1,0>:f   {Compacted,$5.dst}
        mov (8|M0)               r17.0<1>:f    r3.0<4;1,0>:b                   
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r82.0<1;0>:f      r38.0<1>:f       {F@6}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r103.0<1;0>:f     r23.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r87.0<1;0>:f      r22.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r81.0<1;0>:f      r17.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r102.0<1;0>:f     r30.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r86.0<1;0>:f      r19.0<1>:f      
        mul (8|M0)               acc0.0<1>:f   r96.0<1;1,0>:f    r31.0<1;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               r24.0<1>:f    r16.0<1;0>:f      acc1.0<1;0>:f     r20.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r101.0<1;0>:f     r18.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r85.0<1;0>:f      r15.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r95.0<1;0>:f      r33.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r80.0<1;1,0>:f    r35.0<1;1,0>:f   {Compacted,$4.dst}
        shl (8|M0)               r15.0<1>:d    r12.0<1;1,0>:d    4:w               {Compacted,F@3}
        mad (8|M0)               acc2.0<1>:f   r110.5<0;0>:f     acc2.0<1;0>:f     r13.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r94.0<1;0>:f      r34.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r79.0<1;0>:f      r37.0<1>:f      
        and (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    808464432:d               {I@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     acc3.0<1;0>:f     r14.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r93.0<1;0>:f      r21.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r78.0<1;0>:f      r38.0<1>:f      
        bfn.0xF8 (8|M0)          r14.0<1>:ud   r9.0<1;0>:ud      r110.4<0;0>:ud    r15.0<1>:ud      {A@1} // s0&s1|s2
        mad (8|M0)               acc0.0<1>:f   acc2.0<1;0>:f     acc0.0<1;0>:f     r2.0<1>:f       
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r77.0<1;0>:f      r17.0<1>:f      
        add (8|M0)               acc2.0<1>:d   r14.0<1;1,0>:d    1616928864:d               {A@1}
        shl (8|M0)               r27.0<1>:d    r12.0<1;1,0>:d    2:w               {Compacted}
        mad (8|M0)               r19.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r20.0<1>:f      
        xor (8|M0)               r20.0<1>:d    acc2.0<1;1,0>:d   -2139062144:d               {F@1}
        shr (8|M0)               r17.0<1>:ud   r12.0<1;1,0>:ud   2:w              
        and (8|M0)               r27.0<1>:d    r27.0<1;1,0>:d    808464432:d               {I@3}
        mov (8|M0)               r18.0<4>:ub   r20.3<4;1,0>:ub                  {I@3}
        shr (8|M0)               r7.0<1>:ud    r4.3<0;1,0>:ud    r113.0<1;1,0>:d 
        shr (8|M0)               r8.0<1>:ud    r4.3<0;1,0>:ud    r112.0<1;1,0>:d 
        shr (8|M0)               acc2.0<1>:ud  r10.0<1;1,0>:ud   4:w              
        shr (8|M0)               acc0.0<1>:ud  r9.0<1;1,0>:ud    4:w              
        and (8|M0)               r3.0<1>:d     r12.0<1;1,0>:d    808464432:d              
        and (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    808464432:d               {I@7}
        bfn.0xF8 (8|M0)          r16.0<1>:ud   r10.0<1;0>:ud     r110.4<0;0>:ud    r27.0<1>:ud      {I@7} // s0&s1|s2
        mov (8|M0)               r23.0<1>:f    r18.0<4;1,0>:b                   {I@7}
        shr (8|M0)               r9.0<1>:ud    r4.4<0;1,0>:ud    r113.0<1;1,0>:d 
        shr (8|M0)               r10.0<1>:ud   r4.4<0;1,0>:ud    r112.0<1;1,0>:d 
        mov (8|M0)               r4.0<4>:ub    r20.2<4;1,0>:ub                 
        mov (8|M0)               r11.0<1>:f    r7.0<4;1,0>:b                    {I@7}
        bfn.0xF8 (8|M0)          r3.0<1>:ud    acc0.0<1;0>:ud    r110.4<0;0>:ud    r3.0<1>:ud       {I@6} // s0&s1|s2
        bfn.0xF8 (8|M0)          r17.0<1>:ud   acc2.0<1;0>:ud    r110.4<0;0>:ud    r17.0<1>:ud      {I@6} // s0&s1|s2
        sync.nop                             null                             {Compacted,$11.dst}
        mul (8|M0)               r25.0<1>:f    r76.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted,F@2}
        mov (8|M0)               r7.0<1>:f     r4.0<4;1,0>:b                    {I@3}
        mov (8|M0)               r13.0<1>:f    r9.0<4;1,0>:b                   
        mov (8|M0)               r9.0<4>:ub    r20.1<4;1,0>:ub                  {F@1}
        mov (8|M0)               r12.0<1>:f    r8.0<4;1,0>:b                   
        add (8|M0)               r15.0<1>:d    r16.0<1;1,0>:d    1616928864:d              
        mov (8|M0)               r14.0<1>:f    r10.0<4;1,0>:b                  
        add (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     1616928864:d               {I@4}
        mad (8|M0)               acc2.0<1>:f   r25.0<1;0>:f      r75.0<1;0>:f      r7.0<1>:f        {Compacted,I@4}
        mov (8|M0)               r10.0<1>:f    r9.0<4;1,0>:b                    {I@3}
        mul (8|M0)               r16.0<1>:f    r5.0<0;1,0>:f     r11.0<1;1,0>:f   {Compacted,I@2}
        xor (8|M0)               r21.0<1>:d    r15.0<1;1,0>:d    -2139062144:d              
        xor (8|M0)               r22.0<1>:d    acc0.0<1;1,0>:d   -2139062144:d              
        mad (8|M0)               acc0.0<1>:f   acc2.0<1;0>:f     r74.0<1;0>:f      r10.0<1>:f       {A@1}
        mul (8|M0)               r15.0<1>:f    r5.0<0;1,0>:f     r12.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r12.0<1>:f    r20.0<4;1,0>:b                  
        add (8|M0)               acc2.0<1>:d   r17.0<1;1,0>:d    1616928864:d               {F@3}
        mul (8|M0)               r3.0<1>:f     r5.0<0;1,0>:f     r13.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r26.0<4>:ub   r22.3<4;1,0>:ub                 
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r73.0<1;0>:f      r12.0<1>:f       {F@2}
        mov (8|M0)               r28.0<4>:ub   r22.2<4;1,0>:ub                 
        xor (8|M0)               r2.0<1>:d     acc2.0<1;1,0>:d   -2139062144:d              
        mov (8|M0)               r18.0<1>:f    r26.0<4;1,0>:b                   {I@3}
        mul (8|M0)               r17.0<1>:f    r5.0<0;1,0>:f     r14.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r24.0<1;0>:f      acc0.0<1;0>:f     r16.0<1>:f       {Compacted}
        mov (8|M0)               r24.0<4>:ub   r21.3<4;1,0>:ub                  {F@1}
        mov (8|M0)               r31.0<4>:ub   r21.2<4;1,0>:ub                 
        mov (8|M0)               r29.0<4>:ub   r22.1<4;1,0>:ub                 
        mov (8|M0)               r4.0<1>:f     r28.0<4;1,0>:b                   {I@5}
        mul (8|M0)               acc1.0<1>:f   r60.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted,$13.dst}
        mov (8|M0)               r26.0<1>:f    r24.0<4;1,0>:b                   {I@3}
        mov (8|M0)               r32.0<4>:ub   r21.1<4;1,0>:ub                 
        mov (8|M0)               r9.0<1>:f     r29.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r28.0<1>:f    r31.0<4;1,0>:b                  
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r59.0<1;0>:f      r4.0<1>:f        {F@5}
        sync.nop                             null                             {Compacted,$12.dst}
        mul (8|M0)               acc2.0<1>:f   r68.0<1;1,0>:f    r26.0<1;1,0>:f   {Compacted,F@4}
        mov (8|M0)               r20.0<1>:f    r22.0<4;1,0>:b                  
        mov (8|M0)               r29.0<1>:f    r32.0<4;1,0>:b                   {I@1}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r58.0<1;0>:f      r9.0<1>:f        {F@6}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r67.0<1;0>:f      r28.0<1>:f       {F@6}
        mov (8|M0)               r22.0<1>:f    r21.0<4;1,0>:b                  
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r57.0<1;0>:f      r20.0<1>:f       {F@5}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r66.0<1;0>:f      r29.0<1>:f       {F@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r3.0<1>:f       
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r65.0<1;0>:f      r22.0<1>:f       {F@4}
        mov (8|M0)               r14.0<4>:ub   r2.3<4;1,0>:ub                  
        mov (8|M0)               r34.0<4>:ub   r2.2<4;1,0>:ub                  
        mad (8|M0)               r11.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r15.0<1>:f      
        mov (8|M0)               r24.0<1>:f    r14.0<4;1,0>:b                   {I@2}
        mul (8|M0)               acc1.0<1>:f   r72.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted,$6.dst}
        mov (8|M0)               r35.0<4>:ub   r2.1<4;1,0>:ub                  
        mov (8|M0)               r31.0<1>:f    r34.0<4;1,0>:b                   {I@2}
        sync.nop                             null                             {Compacted,$14.dst}
        mul (8|M0)               acc2.0<1>:f   r52.0<1;1,0>:f    r24.0<1;1,0>:f   {Compacted,F@3}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r71.0<1;0>:f      r7.0<1>:f       
        mul (8|M0)               acc3.0<1>:f   r56.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted,$0.dst}
        mov (8|M0)               r32.0<1>:f    r35.0<4;1,0>:b                   {I@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r51.0<1;0>:f      r31.0<1>:f       {F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r70.0<1;0>:f      r10.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r55.0<1;0>:f      r4.0<1>:f       
        mov (8|M0)               r21.0<1>:f    r2.0<4;1,0>:b                   
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r50.0<1;0>:f      r32.0<1>:f       {F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r69.0<1;0>:f      r12.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r54.0<1;0>:f      r9.0<1>:f       
        mul (8|M0)               acc0.0<1>:f   r64.0<1;1,0>:f    r26.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               r25.0<1>:f    acc2.0<1;0>:f     r49.0<1;0>:f      r21.0<1>:f       {F@5}
        mad (8|M0)               acc1.0<1>:f   r19.0<1;0>:f      acc1.0<1;0>:f     r16.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r53.0<1;0>:f      r20.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r48.0<1;1,0>:f    r24.0<1;1,0>:f   {Compacted,$1.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r63.0<1;0>:f      r28.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc3.0<1;0>:f     r3.0<1>:f       
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
        mad (8|M0)               r3.0<1>:f     r11.0<1;0>:f      r25.0<1;0>:f      r17.0<1>:f       {Compacted,I@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r47.0<1;0>:f      r31.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r62.0<1;0>:f      r29.0<1>:f      
(W)     mov (4|M0)               r2.0<1>:ud    r3.4<1;1,0>:ud                   {F@3}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r46.0<1;0>:f      r32.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r61.0<1;0>:f      r22.0<1>:f      
(W)     add (4|M0)               r9.0<1>:f     r3.0<1;1,0>:f     r2.0<1;1,0>:f    {I@1}
(W)     bfn.0xF8 (1|M0)          r5.0<1>:ud    r114.6<0;0>:ud    r114.3<0;0>:ud    r110.3<0>:ud     // s0&s1|s2
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r45.0<1;0>:f      r21.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r15.0<1>:f      
(W)     add (1|M0)               r6.6<1>:f     r9.0<0;1,0>:f     r9.2<0;1,0>:f    {F@3}
(W)     add (1|M0)               r6.7<1>:f     r9.1<0;1,0>:f     r9.3<0;1,0>:f   
(W)     shl (1|M0)               r115.2<1>:d   r5.0<0;1,0>:d     2:w               {Compacted,I@1}
        mad (8|M0)               r116.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r17.0<1>:f      
(W)     add (1|M0)               r3.0<1>:f     r6.6<0;1,0>:f     r6.7<0;1,0>:f    {F@2}
(~f1.1) goto (8|M0)                          L4688                  L4688                
L4656:
(W)     add3 (1|M0)              r2.0<1>:d     r110.6<0;0>:d     r115.2<0;0>:d     r110.0<0>:d      {I@2}
(W)     send.slm (1|M0)          null     r2      r3:1    0x0            0x02008504           {A@1,$3} // wr:1+1, rd:0; store.slm.d32x1t.a32
L4688:
        join (8|M0)                          L8504                                
L4704:
(~f0.0) goto (8|M0)                          L4880                  L4880                
L4720:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$3.src}
        mov (8|M0)               r2.0<1>:ud    r116.0<1;1,0>:ud                
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r4.4<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.5<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r3.0<1>:f     r4.4<0;1,0>:f     r4.5<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L4880                  L4880                
L4848:
(W)     add3 (1|M0)              r2.0<1>:d     r110.6<0;0>:d     r115.2<0;0>:d     r110.1<0>:d     
(W)     send.slm (1|M0)          null     r2      r3:1    0x0            0x02008504           {A@1,$6} // wr:1+1, rd:0; store.slm.d32x1t.a32
L4880:
        join (8|M0)                          L8504                                
L4896:
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     add3 (1|M0)              r5.0<1>:d     r110.2<0;0>:d     r110.7<0;0>:d     128:w              
        sync.nop                             null                             {Compacted,$6.src}
(W)     add3 (1|M0)              r2.0<1>:d     r110.2<0;0>:d     r5.7<0;0>:d       212:w               {$3.src}
(W)     add3 (1|M0)              r13.0<1>:ud   r110.2<0;0>:d     r110.7<0;0>:d     192:w              
(W)     send.ugm (1|M0)          r11      r5      null:0  a0.0        0x2220D500           {ExBSO,A@3,$7} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r7       r2      null:0  a0.0        0x2240E500           {ExBSO,A@2,$8} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r14      r13     null:0  a0.0        0x2210B500           {ExBSO,A@1,$9} // wr:1+0, rd:1; load.ugm.d32x4t.a32.bss[a0.0]
(W)     add3 (1|M0)              r3.0<1>:ud    r110.2<0;0>:d     r110.7<0;0>:d     208:w              
(W)     or (1|M0)                r114.2<1>:d   r110.3<0;1,0>:d   1:w              
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x22100B00           {ExBSO,A@2,$10} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        shl (8|M0)               r15.0<1>:d    r11.0<1;1,0>:d    4:w               {Compacted,$7.dst}
        and (8|M0)               r2.0<1>:d     r11.0<1;1,0>:d    808464432:d               {$8.src}
        and (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    808464432:d               {I@2}
        shr (8|M0)               acc0.0<1>:ud  r7.0<1;1,0>:ud    4:w               {$8.dst}
        bfn.0xF8 (8|M0)          r16.0<1>:ud   r7.0<1;0>:ud      r110.4<0;0>:ud    r15.0<1>:ud      {I@2} // s0&s1|s2
        bfn.0xF8 (8|M0)          r2.0<1>:ud    acc0.0<1;0>:ud    r110.4<0;0>:ud    r2.0<1>:ud       // s0&s1|s2
        add (8|M0)               acc0.0<1>:d   r16.0<1;1,0>:d    1616928864:d               {I@2}
        shl (8|M0)               r17.0<1>:d    r11.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r20.0<1>:ud   r11.0<1;1,0>:ud   2:w              
        sync.nop                             null                             {Compacted,$10.dst}
(W)     mov (4|M0)               r4.1<1>:d     r14.0<1;1,0>:d                   {$9.dst}
        add (8|M0)               acc2.0<1>:d   r2.0<1;1,0>:d     1616928864:d               {I@5}
        xor (8|M0)               r15.0<1>:d    acc0.0<1;1,0>:d   -2139062144:d              
        shr (8|M0)               acc0.0<1>:ud  r8.0<1;1,0>:ud    4:w              
        and (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    808464432:d               {I@6}
        and (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    808464432:d               {I@6}
        shr (8|M0)               r22.0<1>:ud   r4.1<0;1,0>:ud    r113.0<1;1,0>:d  {I@6}
        xor (8|M0)               r21.0<1>:d    acc2.0<1;1,0>:d   -2139062144:d              
        mov (8|M0)               r27.0<4>:ub   r15.3<4;1,0>:ub                  {I@6}
        shr (8|M0)               r23.0<1>:ud   r4.1<0;1,0>:ud    r112.0<1;1,0>:d 
        bfn.0xF8 (8|M0)          r18.0<1>:ud   r8.0<1;0>:ud      r110.4<0;0>:ud    r17.0<1>:ud      {I@6} // s0&s1|s2
        bfn.0xF8 (8|M0)          r20.0<1>:ud   acc0.0<1;0>:ud    r110.4<0;0>:ud    r20.0<1>:ud      {I@6} // s0&s1|s2
        mov (8|M0)               r16.0<1>:f    r22.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r31.0<4>:ub   r21.3<4;1,0>:ub                  {I@5}
        mov (8|M0)               r28.0<1>:f    r27.0<4;1,0>:b                   {I@5}
        shr (8|M0)               r19.0<1>:ud   r4.2<0;1,0>:ud    r112.0<1;1,0>:d 
        mov (8|M0)               r22.0<4>:ub   r15.2<4;1,0>:ub                  {F@2}
        shr (8|M0)               r24.0<1>:ud   r4.2<0;1,0>:ud    r113.0<1;1,0>:d 
        mov (8|M0)               r33.0<4>:ub   r21.2<4;1,0>:ub                 
        add (8|M0)               acc0.0<1>:d   r18.0<1;1,0>:d    1616928864:d               {I@7}
        mov (8|M0)               r27.0<1>:f    r31.0<4;1,0>:b                   {I@6}
        mul (8|M0)               acc2.0<1>:f   r108.0<1;1,0>:f   r28.0<1;1,0>:f   {Compacted,F@2}
        mov (8|M0)               r26.0<1>:f    r19.0<4;1,0>:b                   {I@5}
        mov (8|M0)               r18.0<1>:f    r23.0<4;1,0>:b                   {I@1}
        mov (8|M0)               r19.0<4>:ub   r15.1<4;1,0>:ub                  {F@2}
        mov (8|M0)               r23.0<1>:f    r22.0<4;1,0>:b                  
(W)     mov (1|M0)               r5.0<1>:f     r4.0<0;1,0>:hf                  
        mov (8|M0)               r34.0<4>:ub   r21.1<4;1,0>:ub                 
        mov (8|M0)               r25.0<1>:f    r24.0<4;1,0>:b                  
        xor (8|M0)               r17.0<1>:d    acc0.0<1;1,0>:d   -2139062144:d              
        mul (8|M0)               acc0.0<1>:f   r92.0<1;1,0>:f    r27.0<1;1,0>:f   {Compacted,I@1}
        mov (8|M0)               r30.0<1>:f    r19.0<4;1,0>:b                  
        mov (8|M0)               r22.0<1>:f    r33.0<4;1,0>:b                  
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r107.0<1;0>:f     r23.0<1>:f       {F@6}
        mul (8|M0)               r13.0<1>:f    r5.0<0;1,0>:f     r16.0<1;1,0>:f   {Compacted,F@6}
        mul (8|M0)               r2.0<1>:f     r5.0<0;1,0>:f     r18.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r35.0<4>:ub   r17.3<4;1,0>:ub                 
        mov (8|M0)               r19.0<1>:f    r34.0<4;1,0>:b                  
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r91.0<1;0>:f      r22.0<1>:f       {F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r106.0<1;0>:f     r30.0<1>:f      
        mov (8|M0)               r18.0<1>:f    r15.0<4;1,0>:b                  
        add (8|M0)               acc2.0<1>:d   r20.0<1;1,0>:d    1616928864:d               {F@7}
        mul (8|M0)               r14.0<1>:f    r5.0<0;1,0>:f     r25.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r37.0<4>:ub   r17.2<4;1,0>:ub                 
        mov (8|M0)               r31.0<1>:f    r35.0<4;1,0>:b                   {I@3}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r90.0<1;0>:f      r19.0<1>:f       {F@6}
        mov (8|M0)               r15.0<1>:f    r21.0<4;1,0>:b                  
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r105.0<1;0>:f     r18.0<1>:f       {F@5}
        mov (8|M0)               r38.0<4>:ub   r17.1<4;1,0>:ub                 
        xor (8|M0)               r3.0<1>:d     acc2.0<1;1,0>:d   -2139062144:d              
        mov (8|M0)               r33.0<1>:f    r37.0<4;1,0>:b                   {I@3}
        mul (8|M0)               acc2.0<1>:f   r100.0<1;1,0>:f   r31.0<1;1,0>:f   {Compacted,A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r89.0<1;0>:f      r15.0<1>:f       {F@4}
        mul (8|M0)               r20.0<1>:f    r5.0<0;1,0>:f     r26.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc1.0<1>:f   r110.5<0;0>:f     acc1.0<1;0>:f     r13.0<1>:f       {Compacted}
        mov (8|M0)               r34.0<1>:f    r38.0<4;1,0>:b                  
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r99.0<1;0>:f      r33.0<1>:f       {F@6}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r14.0<1>:f      
        mov (8|M0)               r26.0<4>:ub   r3.3<4;1,0>:ub                   {F@5}
        mov (8|M0)               r21.0<1>:f    r17.0<4;1,0>:b                  
        mov (8|M0)               r40.0<4>:ub   r3.2<4;1,0>:ub                  
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r98.0<1;0>:f      r34.0<1>:f       {F@4}
        mov (8|M0)               r35.0<1>:f    r26.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r41.0<4>:ub   r3.1<4;1,0>:ub                  
        mov (8|M0)               r37.0<1>:f    r40.0<4;1,0>:b                   {I@2}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r97.0<1;0>:f      r21.0<1>:f       {F@4}
        mul (8|M0)               acc2.0<1>:f   r84.0<1;1,0>:f    r35.0<1;1,0>:f   {Compacted,F@3}
        mov (8|M0)               r38.0<1>:f    r41.0<4;1,0>:b                   {I@1}
        mad (8|M0)               r16.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r2.0<1>:f       
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r83.0<1;0>:f      r37.0<1>:f       {F@5}
        mul (8|M0)               acc2.0<1>:f   r104.0<1;1,0>:f   r28.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r88.0<1;1,0>:f    r27.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r17.0<1>:f    r3.0<4;1,0>:b                   
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r82.0<1;0>:f      r38.0<1>:f       {F@6}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r103.0<1;0>:f     r23.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r87.0<1;0>:f      r22.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r81.0<1;0>:f      r17.0<1>:f       {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r102.0<1;0>:f     r30.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r86.0<1;0>:f      r19.0<1>:f      
        mul (8|M0)               acc0.0<1>:f   r96.0<1;1,0>:f    r31.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r24.0<1>:f    r16.0<1;0>:f      acc1.0<1;0>:f     r20.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r101.0<1;0>:f     r18.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r85.0<1;0>:f      r15.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r95.0<1;0>:f      r33.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r80.0<1;1,0>:f    r35.0<1;1,0>:f   {Compacted}
        shl (8|M0)               r15.0<1>:d    r12.0<1;1,0>:d    4:w               {Compacted,F@3}
        mad (8|M0)               acc2.0<1>:f   r110.5<0;0>:f     acc2.0<1;0>:f     r13.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r94.0<1;0>:f      r34.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r79.0<1;0>:f      r37.0<1>:f      
        and (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    808464432:d               {I@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     acc3.0<1;0>:f     r14.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r93.0<1;0>:f      r21.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r78.0<1;0>:f      r38.0<1>:f      
        bfn.0xF8 (8|M0)          r14.0<1>:ud   r9.0<1;0>:ud      r110.4<0;0>:ud    r15.0<1>:ud      {A@1} // s0&s1|s2
        mad (8|M0)               acc0.0<1>:f   acc2.0<1;0>:f     acc0.0<1;0>:f     r2.0<1>:f       
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r77.0<1;0>:f      r17.0<1>:f      
        add (8|M0)               acc2.0<1>:d   r14.0<1;1,0>:d    1616928864:d               {A@1}
        shl (8|M0)               r27.0<1>:d    r12.0<1;1,0>:d    2:w               {Compacted}
        mad (8|M0)               r19.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r20.0<1>:f      
        xor (8|M0)               r20.0<1>:d    acc2.0<1;1,0>:d   -2139062144:d               {F@1}
        shr (8|M0)               r17.0<1>:ud   r12.0<1;1,0>:ud   2:w              
        and (8|M0)               r27.0<1>:d    r27.0<1;1,0>:d    808464432:d               {I@3}
        mov (8|M0)               r18.0<4>:ub   r20.3<4;1,0>:ub                  {I@3}
        shr (8|M0)               r7.0<1>:ud    r4.3<0;1,0>:ud    r113.0<1;1,0>:d 
        shr (8|M0)               r8.0<1>:ud    r4.3<0;1,0>:ud    r112.0<1;1,0>:d 
        shr (8|M0)               acc2.0<1>:ud  r10.0<1;1,0>:ud   4:w              
        shr (8|M0)               acc0.0<1>:ud  r9.0<1;1,0>:ud    4:w              
        and (8|M0)               r3.0<1>:d     r12.0<1;1,0>:d    808464432:d              
        and (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    808464432:d               {I@7}
        bfn.0xF8 (8|M0)          r16.0<1>:ud   r10.0<1;0>:ud     r110.4<0;0>:ud    r27.0<1>:ud      {I@7} // s0&s1|s2
        mov (8|M0)               r23.0<1>:f    r18.0<4;1,0>:b                   {I@7}
        shr (8|M0)               r9.0<1>:ud    r4.4<0;1,0>:ud    r113.0<1;1,0>:d 
        shr (8|M0)               r10.0<1>:ud   r4.4<0;1,0>:ud    r112.0<1;1,0>:d 
        mov (8|M0)               r4.0<4>:ub    r20.2<4;1,0>:ub                 
        mov (8|M0)               r11.0<1>:f    r7.0<4;1,0>:b                    {I@7}
        bfn.0xF8 (8|M0)          r3.0<1>:ud    acc0.0<1;0>:ud    r110.4<0;0>:ud    r3.0<1>:ud       {I@6} // s0&s1|s2
        bfn.0xF8 (8|M0)          r17.0<1>:ud   acc2.0<1;0>:ud    r110.4<0;0>:ud    r17.0<1>:ud      {I@6} // s0&s1|s2
        mul (8|M0)               r25.0<1>:f    r76.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted,F@2}
        mov (8|M0)               r7.0<1>:f     r4.0<4;1,0>:b                    {I@3}
        mov (8|M0)               r13.0<1>:f    r9.0<4;1,0>:b                   
        mov (8|M0)               r9.0<4>:ub    r20.1<4;1,0>:ub                  {F@1}
        mov (8|M0)               r12.0<1>:f    r8.0<4;1,0>:b                   
        add (8|M0)               r15.0<1>:d    r16.0<1;1,0>:d    1616928864:d              
        mov (8|M0)               r14.0<1>:f    r10.0<4;1,0>:b                  
        add (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     1616928864:d               {I@4}
        mad (8|M0)               acc2.0<1>:f   r25.0<1;0>:f      r75.0<1;0>:f      r7.0<1>:f        {Compacted,I@4}
        mov (8|M0)               r10.0<1>:f    r9.0<4;1,0>:b                    {I@3}
        mul (8|M0)               r16.0<1>:f    r5.0<0;1,0>:f     r11.0<1;1,0>:f   {Compacted,I@2}
        xor (8|M0)               r21.0<1>:d    r15.0<1;1,0>:d    -2139062144:d              
        xor (8|M0)               r22.0<1>:d    acc0.0<1;1,0>:d   -2139062144:d              
        mad (8|M0)               acc0.0<1>:f   acc2.0<1;0>:f     r74.0<1;0>:f      r10.0<1>:f       {A@1}
        mul (8|M0)               r15.0<1>:f    r5.0<0;1,0>:f     r12.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r12.0<1>:f    r20.0<4;1,0>:b                  
        add (8|M0)               acc2.0<1>:d   r17.0<1;1,0>:d    1616928864:d               {F@3}
        mul (8|M0)               r3.0<1>:f     r5.0<0;1,0>:f     r13.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r26.0<4>:ub   r22.3<4;1,0>:ub                 
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r73.0<1;0>:f      r12.0<1>:f       {F@2}
        mov (8|M0)               r28.0<4>:ub   r22.2<4;1,0>:ub                 
        xor (8|M0)               r2.0<1>:d     acc2.0<1;1,0>:d   -2139062144:d              
        mov (8|M0)               r18.0<1>:f    r26.0<4;1,0>:b                   {I@3}
        mul (8|M0)               r17.0<1>:f    r5.0<0;1,0>:f     r14.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r24.0<1;0>:f      acc0.0<1;0>:f     r16.0<1>:f       {Compacted}
        mov (8|M0)               r24.0<4>:ub   r21.3<4;1,0>:ub                  {F@1}
        mov (8|M0)               r31.0<4>:ub   r21.2<4;1,0>:ub                 
        mov (8|M0)               r29.0<4>:ub   r22.1<4;1,0>:ub                 
        mov (8|M0)               r4.0<1>:f     r28.0<4;1,0>:b                   {I@5}
        mul (8|M0)               acc1.0<1>:f   r60.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r26.0<1>:f    r24.0<4;1,0>:b                   {I@3}
        mov (8|M0)               r32.0<4>:ub   r21.1<4;1,0>:ub                 
        mov (8|M0)               r9.0<1>:f     r29.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r28.0<1>:f    r31.0<4;1,0>:b                  
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r59.0<1;0>:f      r4.0<1>:f        {F@5}
        mul (8|M0)               acc2.0<1>:f   r68.0<1;1,0>:f    r26.0<1;1,0>:f   {Compacted,F@4}
        mov (8|M0)               r20.0<1>:f    r22.0<4;1,0>:b                  
        mov (8|M0)               r29.0<1>:f    r32.0<4;1,0>:b                   {I@1}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r58.0<1;0>:f      r9.0<1>:f        {F@6}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r67.0<1;0>:f      r28.0<1>:f       {F@6}
        mov (8|M0)               r22.0<1>:f    r21.0<4;1,0>:b                  
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r57.0<1;0>:f      r20.0<1>:f       {F@5}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r66.0<1;0>:f      r29.0<1>:f       {F@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r3.0<1>:f       
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r65.0<1;0>:f      r22.0<1>:f       {F@4}
        mov (8|M0)               r14.0<4>:ub   r2.3<4;1,0>:ub                  
        mov (8|M0)               r34.0<4>:ub   r2.2<4;1,0>:ub                  
        mad (8|M0)               r11.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r15.0<1>:f      
        mov (8|M0)               r24.0<1>:f    r14.0<4;1,0>:b                   {I@2}
        mul (8|M0)               acc1.0<1>:f   r72.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r35.0<4>:ub   r2.1<4;1,0>:ub                  
        mov (8|M0)               r31.0<1>:f    r34.0<4;1,0>:b                   {I@2}
        mul (8|M0)               acc2.0<1>:f   r52.0<1;1,0>:f    r24.0<1;1,0>:f   {Compacted,F@3}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r71.0<1;0>:f      r7.0<1>:f       
        mul (8|M0)               acc3.0<1>:f   r56.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r32.0<1>:f    r35.0<4;1,0>:b                   {I@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r51.0<1;0>:f      r31.0<1>:f       {F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r70.0<1;0>:f      r10.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r55.0<1;0>:f      r4.0<1>:f       
        mov (8|M0)               r21.0<1>:f    r2.0<4;1,0>:b                   
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r50.0<1;0>:f      r32.0<1>:f       {F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r69.0<1;0>:f      r12.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r54.0<1;0>:f      r9.0<1>:f       
        mul (8|M0)               acc0.0<1>:f   r64.0<1;1,0>:f    r26.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r25.0<1>:f    acc2.0<1;0>:f     r49.0<1;0>:f      r21.0<1>:f       {F@5}
        mad (8|M0)               acc1.0<1>:f   r19.0<1;0>:f      acc1.0<1;0>:f     r16.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r53.0<1;0>:f      r20.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r48.0<1;1,0>:f    r24.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r63.0<1;0>:f      r28.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc3.0<1;0>:f     r3.0<1>:f       
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
        mad (8|M0)               r3.0<1>:f     r11.0<1;0>:f      r25.0<1;0>:f      r17.0<1>:f       {Compacted,I@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r47.0<1;0>:f      r31.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r62.0<1;0>:f      r29.0<1>:f      
(W)     mov (4|M0)               r2.0<1>:ud    r3.4<1;1,0>:ud                   {F@3}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r46.0<1;0>:f      r32.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r61.0<1;0>:f      r22.0<1>:f      
(W)     add (4|M0)               r9.0<1>:f     r3.0<1;1,0>:f     r2.0<1;1,0>:f    {I@1}
(W)     bfn.0xFE (1|M0)          r5.0<1>:ud    r110.3<0;0>:ud    r114.4<0;0>:ud    r114.5<0>:ud     // s0|s1|s2
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r45.0<1;0>:f      r21.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r15.0<1>:f      
(W)     add (1|M0)               r6.6<1>:f     r9.0<0;1,0>:f     r9.2<0;1,0>:f    {F@3}
(W)     add (1|M0)               r6.7<1>:f     r9.1<0;1,0>:f     r9.3<0;1,0>:f   
(W)     shl (1|M0)               r115.2<1>:d   r5.0<0;1,0>:d     2:w               {Compacted,I@1}
        mad (8|M0)               r117.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r17.0<1>:f      
(W)     add (1|M0)               r3.0<1>:f     r6.6<0;1,0>:f     r6.7<0;1,0>:f    {F@2}
(~f1.1) goto (8|M0)                          L8224                  L8224                
L8192:
(W)     add3 (1|M0)              r2.0<1>:d     r110.6<0;0>:d     r115.2<0;0>:d     r110.0<0>:d      {I@2}
(W)     send.slm (1|M0)          null     r2      r3:1    0x0            0x02008504           {A@1,$4} // wr:1+1, rd:0; store.slm.d32x1t.a32
L8224:
        join (8|M0)                          L8504                                
L8240:
(~f0.0) goto (8|M0)                          L8416                  L8416                
L8256:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$4.src}
        mov (8|M0)               r2.0<1>:ud    r117.0<1;1,0>:ud                
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r4.4<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.5<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r3.0<1>:f     r4.4<0;1,0>:f     r4.5<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L8416                  L8416                
L8384:
(W)     add3 (1|M0)              r2.0<1>:d     r110.6<0;0>:d     r115.2<0;0>:d     r110.1<0>:d     
(W)     send.slm (1|M0)          null     r2      r3:1    0x0            0x02008504           {A@1,$5} // wr:1+1, rd:0; store.slm.d32x1t.a32
L8416:
        join (8|M0)                          L8504                                
L8432:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r114.2<0;1,0>:ud  0x7:uw             
(~f0.1) goto (8|M0)                          L8504                  L8504                
L8464:
(W)     add (1|M0)               r110.3<1>:d   r110.3<0;1,0>:d   2:w               {Compacted}
(W)     add (1|M0)               r110.2<1>:d   r110.2<0;1,0>:d   424:w              
(W)     jmpi                                 L1280                                
L8504:
        join (8|M0)                          L8560                                
L8520:
(W)     add (1|M0)               r114.0<1>:d   r114.0<0;1,0>:d   2:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r114.0<0;1,0>:ud  r5.6<0;1,0>:ud   {I@1}
(f0.0)  goto.b (8|M0)                        L8560                  L568                
L8560:
        join (8|M0)                          L8576                                
L8576:
        sync.nop                             null                             {Compacted,$0.dst}
        sync.allrd                           ($3,$4,$5,$6)                
(W)     send.slm (1|M0)          r2       r109    null:0  0x0            0x0210001F           {$11} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$1.dst}
(W)     mov (2|M0)               r3.10<1>:ub   r109.11<0;1,0>:ub                {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$11.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$12} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        mov (8|M0)               r119.0<1>:d   r1.0<1;1,0>:uw                  
        shr (8|M0)               r114.0<1>:ud  r119.0<1;1,0>:ud  5:w               {I@1}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r114.0<1;1,0>:ud  r5.6<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L11496                  L11496                
L8752:
(W)     mov (1|M0)               r2.0<1>:d     31:w                              
(W)     shl (1|M0)               r6.7<1>:d     r5.4<0;1,0>:d     1:w              
(W)     mul (1|M0)               r6.6<1>:d     r5.4<0;1,0>:d     3:w              
        bfn.0xEA (8|M0)          r118.0<1>:ud  r115.1<0;0>:ud    r119.0<1;0>:ud    r2.0<0>:ud       {I@3} // s0|s1&s2
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.4<0;1,0>:d     r118.0<1;1,0>:d  {I@2}
        add (8|M0)               acc2.0<1>:d   r6.7<0;1,0>:d     r118.0<1;1,0>:d 
        add (8|M0)               r7.0<1>:d     r6.6<0;1,0>:d     r118.0<1;1,0>:d  {Compacted}
        and (8|M0)               r8.0<1>:d     r119.0<1;1,0>:d   31:w               {Compacted}
        shl (8|M0)               r9.0<1>:d     r118.0<1;1,0>:d   2:w               {Compacted}
        shl (8|M0)               r10.0<1>:d    acc0.0<1;1,0>:d   2:w              
        shl (8|M0)               r11.0<1>:d    acc2.0<1;1,0>:d   2:w              
        shl (8|M0)               r12.0<1>:d    r7.0<1;1,0>:d     2:w               {Compacted,I@5}
        send.ugm (8|M0)          r123     r9      null:0  a0.0        0x22100500           {ExBSO,A@4,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r122     r10     null:0  a0.0        0x22100500           {ExBSO,A@3,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r121     r11     null:0  a0.0        0x22100500           {ExBSO,A@2,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r120     r12     null:0  a0.0        0x22100500           {ExBSO,A@1,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               r6.1<1>:f     0xB5BFBE8E:f                              
(W)     mov (1|M0)               r6.0<1>:f     0xBF317200:f                              
        shl (8|M0)               r124.0<1>:d   r8.0<1;1,0>:d     2:w               {Compacted}
L9032:
        shl (8|M0)               r2.0<1>:d     r114.0<1;1,0>:d   2:w               {Compacted}
        shl (8|M0)               r9.0<1>:d     r114.0<1;1,0>:d   9:w               {Compacted,$13.src}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     r5.8<0;1,0>:uw   {Compacted,I@2}
        sync.nop                             null                             {Compacted,$1.src}
        mach (8|M0)              r3.0<1>:d     r2.0<1;1,0>:d     r5.4<0;1,0>:d    {Compacted,$12.src}
(W)     mov (1|M0)               a0.2<1>:ud    r6.2<0;1,0>:d                    {A@1}
        or (8|M0)                r2.0<1>:d     r124.0<1;1,0>:d   r9.0<1;1,0>:d    {Compacted,I@4}
        add (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     r118.0<1;1,0>:d  {I@3}
        send.slm (8|M0)          r18      r2      null:0  0x0            0x02100500           {A@2,$2} // wr:1+0, rd:1; load.slm.d32.a32
        or (8|M0)                r19.0<1>:d    r2.0<1;1,0>:d     128:w               {Compacted}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
        or (8|M0)                r21.0<1>:d    r2.0<1;1,0>:d     256:w               {Compacted}
        send.ugm (8|M0)          r10      r4      null:0  a0.2        0x22100500           {ExBSO,A@2,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        sync.nop                             null                             {Compacted,$3.src}
        send.slm (8|M0)          r4       r19     null:0  0x0            0x02100500           {$4} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r22      r21     null:0  0x0            0x02100500           {A@1,$5} // wr:1+0, rd:1; load.slm.d32.a32
        add3 (8|M0)              acc0.0<1>:d   r3.0<1;0>:d       r5.4<0;0>:d       r118.0<1>:d     
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc2.0<1>:d   r3.0<1;0>:d       r6.7<0;0>:d       r118.0<1>:d     
        mul (8|M0)               r23.0<1>:f    r18.0<1;1,0>:f    -1.442695e+00:f               {$2.dst}
        or (8|M0)                r9.0<1>:d     r2.0<1;1,0>:d     384:w               {Compacted}
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   2:w              
        shl (8|M0)               r7.0<1>:d     r114.0<1;1,0>:d   4:w               {Compacted}
        add3 (8|M0)              r17.0<1>:d    r3.0<1;0>:d       r6.6<0;0>:d       r118.0<1>:d     
        shl (8|M0)               r15.0<1>:d    acc2.0<1;1,0>:d   2:w              
        sync.nop                             null                             {Compacted,$4.dst}
        mul (8|M0)               acc2.0<1>:f   r4.0<1;1,0>:f     -1.442695e+00:f               {A@1}
        rndz (8|M0)              r3.0<1>:f     r23.0<1;1,0>:f                   {Compacted,F@2}
        send.ugm (8|M0)          r16      r8      null:0  a0.2        0x22100500           {ExBSO,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        sync.nop                             null                             {Compacted,$6.src}
        send.slm (8|M0)          r8       r9      null:0  0x0            0x02100500           {$7} // wr:1+0, rd:1; load.slm.d32.a32
        send.ugm (8|M0)          r11      r7      null:0  a0.0        0x22403500           {ExBSO,$8} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r20      r15     null:0  a0.2        0x22100500           {ExBSO,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        rndz (8|M0)              r26.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        mad (8|M0)               acc2.0<1>:f   -r18.0<1;0>:f     r3.0<1;0>:f       r6.0<0>:f        {Compacted,F@2}
        mul (8|M0)               acc3.0<1>:f   r22.0<1;1,0>:f    -1.442695e+00:f               {$5.dst}
        mad (8|M0)               acc0.0<1>:f   -r4.0<1;0>:f      r26.0<1;0>:f      r6.0<0>:f        {Compacted,F@3}
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r3.0<1;0>:f       r6.1<0>:f        {Compacted}
        rndz (8|M0)              r28.0<1>:f    acc3.0<1;1,0>:f                  {Compacted}
        shl (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    2:w               {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r26.0<1;0>:f      r6.1<0>:f        {Compacted}
        mul (8|M0)               r27.0<1>:f    acc1.0<1;1,0>:f   1.442695e+00:f              
        mad (8|M0)               acc1.0<1>:f   -r22.0<1;0>:f     r28.0<1;0>:f      r6.0<0>:f        {Compacted,F@3}
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r7       r17     null:0  a0.2        0x22100500           {ExBSO,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        math.exp (8|M0)          r23.0<1>:f    r3.0<1;1,0>:f                    {$11}
        mul (8|M0)               r2.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r29.0<1>:f    r27.0<1;1,0>:f                   {@3,$12}
        mul (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     -1.442695e+00:f               {$7.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r28.0<1;0>:f      r6.1<0>:f        {Compacted}
        cmp (8|M0)    (gt)f0.0   null<1>:f     r18.0<1;1,0>:f    105.0:f              
        math.exp (8|M0)          r30.0<1>:f    r26.0<1;1,0>:f                   {$2}
        rndz (8|M0)              r9.0<1>:f     acc0.0<1;1,0>:f                  {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
        math.exp (8|M0)          r15.0<1>:f    r2.0<1;1,0>:f                    {@5,$4}
        mul (8|M0)               r24.0<1>:f    acc1.0<1;1,0>:f   1.442695e+00:f              
        cmp (8|M0)    (lt)f0.1   null<1>:f     r18.0<1;1,0>:f    -105.0:f              
        cmp (8|M0)    (gt)f1.0   null<1>:f     r4.0<1;1,0>:f     105.0:f              
        math.exp (8|M0)          r19.0<1>:f    r28.0<1;1,0>:f                   {$5}
        sync.nop                             null                             {Compacted,$12.dst}
        mul (8|M0)               acc0.0<1>:f   r23.0<1;1,0>:f    r29.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               acc1.0<1>:f   -r8.0<1;0>:f      r9.0<1;0>:f       r6.0<0>:f        {Compacted,F@5}
        sync.nop                             null                             {Compacted,$10.src}
        math.exp (8|M0)          r17.0<1>:f    r24.0<1;1,0>:f                   {@5,$7}
        cmp (8|M0)    (lt)f1.1   null<1>:f     r4.0<1;1,0>:f     -105.0:f              
        sync.nop                             null                             {Compacted,$4.dst}
        mul (8|M0)               acc2.0<1>:f   r30.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,$2.dst}
        add (8|M0)               r23.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     r9.0<1;0>:f       r6.1<0>:f        {Compacted}
(f0.0)  mov (8|M0)               r23.0<1>:f    1.0:f                              
        cmp (8|M0)    (gt)f0.0   null<1>:f     r22.0<1;1,0>:f    105.0:f              
        sync.nop                             null                             {Compacted,$7.dst}
        mul (8|M0)               acc1.0<1>:f   r19.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,$5.dst}
        add (8|M0)               r30.0<1>:f    acc2.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r31.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
(~f0.1) sel (8|M0)               r2.0<1>:f     r23.0<1;1,0>:f    inf:f               {F@5}
(f1.0)  mov (8|M0)               r30.0<1>:f    1.0:f                              
        cmp (8|M0)    (lt)f1.0   null<1>:f     r22.0<1;1,0>:f    -105.0:f              
        math.exp (8|M0)          r3.0<1>:f     r9.0<1;1,0>:f                    {$11}
        add (8|M0)               r19.0<1>:f    acc1.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r21.0<1>:f    r31.0<1;1,0>:f                   {@5,$12}
        sync.nop                             null                             {Compacted,$11.src}
(~f1.1) sel (8|M0)               r9.0<1>:f     r30.0<1;1,0>:f    inf:f               {F@3}
(f0.0)  mov (8|M0)               r19.0<1>:f    1.0:f                              
        and (8|M0)    (eq)f1.1   r15.0<1>:d    r2.0<1;1,0>:d     2139095040:d               {F@2}
(W)     mov (1|M0)               r5.1<1>:f     0x4F800000:f                               {Compacted}
        cmp (8|M0)    (gt)f0.1   null<1>:f     r8.0<1;1,0>:f     105.0:f              
(~f1.0) sel (8|M0)               r4.0<1>:f     r19.0<1;1,0>:f    inf:f               {F@3}
        and (8|M0)    (eq)f1.0   r17.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@1}
        sync.nop                             null                             {Compacted,$12.dst}
        mul (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     r21.0<1;1,0>:f   {Compacted,$11.dst}
        cmp (8|M0)    (lt)f0.0   null<1>:f     r8.0<1;1,0>:f     -105.0:f              
(f1.1)  sel (8|M0)               r21.0<1>:f    r5.1<0;1,0>:f     1.0:f              
        cmp (8|M0)    (ge)f1.1   null<1>:ud    r15.0<1;1,0>:ud   0x64000000:ud              {A@1}
        add (8|M0)               r3.0<1>:f     acc0.0<1;1,0>:f   1.0:f               {Compacted}
(W)     mov (1|M0)               r5.0<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
(f0.1)  mov (8|M0)               r3.0<1>:f     1.0:f                              
(f1.1)  mov (8|M0)               r21.0<1>:f    0x2F800000:f                              
(~f0.0) sel (8|M0)               r18.0<1>:f    r3.0<1;1,0>:f     inf:f               {F@2}
(W)     mov (1|M0)               f1.1<1>:uw    r5.0<0;1,0>:uw                   {A@1}
        cmp (8|M0)    (eq)f0.0   null<1>:d     r15.0<1;1,0>:d    0:w               {Compacted,F@1}
(W)     mov (1|M0)               r5.1<1>:hf    0x1:hf                             
        cmp (8|M0)    (eq)f1.0   null<1>:d     r17.0<1;1,0>:d    0:w              
(f1.1)  sel (8|M0)               r23.0<1>:f    r5.1<0;1,0>:f     1.0:f              
(f0.0)  sel (8|M0)               r8.0<1>:uw    r5.1<0;1,0>:uw    0x0:uw              {F@2}
        cmp (8|M0)    (ge)f1.1   null<1>:ud    r17.0<1;1,0>:ud   0x64000000:ud              {F@1}
        and (8|M0)    (eq)f0.0   r19.0<1>:d    r4.0<1;1,0>:d     2139095040:d              
        and (8|M0)    (eq)f0.1   null<1>:d     r2.0<1;1,0>:d     8388607:d              
(W)     mov (1|M0)               r3.0<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
(f1.0)  sel (8|M0)               r15.0<1>:uw   r5.1<0;1,0>:uw    0x0:uw             
        and (8|M0)    (eq)f1.0   r24.0<1>:d    r18.0<1;1,0>:d    2139095040:d              
(f1.1)  mov (8|M0)               r23.0<1>:f    0x2F800000:f                              
        cmp (8|M0)    (ge)f1.1   null<1>:ud    r19.0<1;1,0>:ud   0x64000000:ud              {A@1}
(f0.1)  sel (8|M0)               r22.0<1>:uw   r5.1<0;1,0>:uw    0x0:uw             
        and (8|M0)    (eq)f0.1   null<1>:d     r9.0<1;1,0>:d     8388607:d              
(W)     mov (1|M0)               r3.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        and (8|M0)    (eq)f1.0   null<1>:d     r4.0<1;1,0>:d     8388607:d              
(f0.0)  sel (8|M0)               r27.0<1>:f    r5.1<0;1,0>:f     1.0:f              
(f1.1)  mov (8|M0)               r27.0<1>:f    0x2F800000:f                              
(W)     mov (1|M0)               f1.1<1>:uw    r3.1<0;1,0>:uw                   {A@1}
(f0.1)  sel (8|M0)               r25.0<1>:uw   r5.1<0;1,0>:uw    0x0:uw             
(f1.0)  sel (8|M0)               r29.0<1>:uw   r5.1<0;1,0>:uw    0x0:uw             
        cmp (8|M0)    (eq)f0.1   null<1>:d     r19.0<1;1,0>:d    0:w              
        and (8|M0)    (eq)f1.0   null<1>:d     r18.0<1;1,0>:d    8388607:d              
        or (8|M0)     (ne)f0.0   null<1>:uw    r8.0<1;1,0>:uw    r22.0<1;1,0>:uw 
(f1.1)  sel (8|M0)               r8.0<1>:f     r5.1<0;1,0>:f     1.0:f               {I@1}
(W)     mov (1|M0)               f1.1<1>:uw    r3.0<0;1,0>:uw                   {F@1}
        or (8|M0)     (ne)f1.1   null<1>:uw    r15.0<1;1,0>:uw   r25.0<1;1,0>:uw 
(f0.1)  sel (8|M0)               r28.0<1>:uw   r5.1<0;1,0>:uw    0x0:uw             
(W)     mov (1|M0)               r3.2<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r24.0<1;1,0>:ud   0x64000000:ud             
(W)     mov (1|M0)               r3.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r3.2<0;1,0>:uw                   {I@3}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r24.0<1;1,0>:d    0:w              
(W)     mov (1|M0)               r3.3<1>:uw    f0.1<0;1,0>:uw                  
        mul (8|M0)               r26.0<1>:f    r2.0<1;1,0>:f     r21.0<1;1,0>:f   {Compacted}
(f1.1)  sel (8|M0)               r24.0<1>:uw   r5.1<0;1,0>:uw    0x0:uw             
(W)     mov (1|M0)               f1.1<1>:uw    r3.3<0;1,0>:uw                   {I@2}
        sync.nop                             null                             {Compacted,$8.dst}
        mul (8|M0)               acc0.0<1>:f   r10.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted,$3.dst}
(W)     not (1|M0)               f0.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
        or (8|M0)     (ne)f0.1   null<1>:uw    r28.0<1;1,0>:uw   r29.0<1;1,0>:uw 
(f1.0)  sel (8|M0)               r22.0<1>:uw   r5.1<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r30.0<1>:f    r9.0<1;1,0>:f     r23.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r16.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$6.dst}
        sync.nop                             null                             {Compacted,F@4}
        math.inv (8|M0)          r26.0<1>:f    r26.0<1;1,0>:f                   {$2}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r123.0<1;1,0>:f  {Compacted,$13.dst}
(f1.1)  mov (8|M0)               r8.0<1>:f     0x2F800000:f                              
        or (8|M0)     (ne)f1.0   null<1>:uw    r22.0<1;1,0>:uw   r24.0<1;1,0>:uw  {I@1}
(W)     not (1|M0)               f1.1<1>:uw    r3.0<0;1,0>:uw                   {F@1}
        mul (8|M0)               r31.0<1>:f    r4.0<1;1,0>:f     r27.0<1;1,0>:f   {Compacted}
        math.inv (8|M0)          r30.0<1>:f    r30.0<1;1,0>:f                   {$3}
        mul (8|M0)               acc2.0<1>:f   r20.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$9.dst}
(W)     not (1|M0)               f0.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r122.0<1;1,0>:f  {Compacted,$14.dst}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc0.0<1;1,0>:f   r2.0<1;1,0>:f   
        mul (8|M0)               acc0.0<1>:f   r26.0<1;1,0>:f    acc0.0<1;1,0>:f  {$2.dst}
        mul (8|M0)               r17.0<1>:f    r18.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted}
        mul (8|M0)               acc3.0<1>:f   r7.0<1;1,0>:f     r14.0<1;1,0>:f   {Compacted,$10.dst}
        math.inv (8|M0)          r31.0<1>:f    r31.0<1;1,0>:f                   {@7,$4}
(W)     not (1|M0)               f1.0<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r121.0<1;1,0>:f  {Compacted,$15.dst}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc1.0<1;1,0>:f   r9.0<1;1,0>:f    {I@3}
        mul (8|M0)               acc1.0<1>:f   r30.0<1;1,0>:f    acc1.0<1;1,0>:f  {$3.dst}
        mul (8|M0)               r26.0<1>:f    acc0.0<1;1,0>:f   r21.0<1;1,0>:f   {Compacted}
        math.inv (8|M0)          r17.0<1>:f    r17.0<1;1,0>:f                   {@6,$5}
        mul (8|M0)               acc0.0<1>:f   acc3.0<1;1,0>:f   r120.0<1;1,0>:f  {Compacted,$0.dst}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc2.0<1;1,0>:f   r4.0<1;1,0>:f    {I@2}
(f0.0)  mov (8|M0)               r26.0<1>:f    1.0:f                              
        mul (8|M0)               acc2.0<1>:f   r31.0<1;1,0>:f    acc2.0<1;1,0>:f  {$4.dst}
        mul (8|M0)               r30.0<1>:f    acc1.0<1;1,0>:f   r23.0<1;1,0>:f   {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc0.0<1;1,0>:f   r18.0<1;1,0>:f   {I@1}
        add (8|M0)               acc1.0<1>:f   r26.0<1;1,0>:f    0.0:f               {Compacted,F@4}
(f1.1)  mov (8|M0)               r30.0<1>:f    1.0:f                              
        mul (8|M0)               r17.0<1>:f    r17.0<1;1,0>:f    acc0.0<1;1,0>:f  {$5.dst}
        mul (8|M0)               r31.0<1>:f    acc2.0<1;1,0>:f   r27.0<1;1,0>:f   {Compacted}
        add (8|M0)               r7.0<1>:f     acc1.0<1;1,0>:f   r30.0<1;1,0>:f   {Compacted,F@3}
(f0.1)  mov (8|M0)               r31.0<1>:f    1.0:f                              
(W)     mul (8|M0)               acc0.0<1>:d   r114.0<1;1,0>:d   r5.8<0;1,0>:uw   {Compacted,A@2}
        mul (8|M0)               r17.0<1>:f    r17.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted}
        add (8|M0)               acc2.0<1>:f   r7.0<1;1,0>:f     r31.0<1;1,0>:f   {Compacted,F@2}
        mach (8|M0)              r3.0<1>:d     r114.0<1;1,0>:d   r5.4<0;1,0>:d    {Compacted}
(f1.0)  mov (8|M0)               r17.0<1>:f    1.0:f                              
        add (8|M0)               r114.0<1>:d   r114.0<1;1,0>:d   4:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     r118.0<1;1,0>:d  {I@3}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r17.0<1;1,0>:f   {Compacted,F@1}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r114.0<1;1,0>:ud  r5.6<0;1,0>:ud   {I@3}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        mul (8|M0)               r17.0<1>:f    acc2.0<1;1,0>:f   0.25:f               {Compacted}
        send.ugm (8|M0)          null     r3      r17:1   a0.0        0x22000504           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
(f1.1)  goto.b (8|M0)                        L11496                  L9032                
L11496:
        join (8|M0)                          L11512                                
L11512:
(W)     mov (8|M0)               r127.0<1>:f   r109.0<1;1,0>:f                  {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L11536:
(W)     mov (16|M0)              null<1>:ud    0x460AFC04:ud                             
(W)     mov (16|M0)              null<1>:ud    0x85D69321:ud                             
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
