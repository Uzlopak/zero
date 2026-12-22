// Variant tile8: one lane per channel pair of all eight tokens of a tile, stored as 256-byte blocks. Compiled by ocloc, not hand-edited. Writes whole tiles, so it needs m to be a multiple of 8 rows dispatched.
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
(W)     mov (8|M0)               r63.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     shr (1|M0)               r75.0<1>:ud   r5.3<0;1,0>:ud    1:w               {A@1}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r75.0<0;1,0>:d    0:w               {I@1}
(f0.1)  goto (8|M0)                          L736                  L736                
L352:
(W)     shl (1|M0)               r3.0<1>:d     r63.1<0;1,0>:d    7:w               {Compacted,$1.dst}
        sync.nop                             null                             {Compacted,$0.dst}
        add3 (8|M0)              r4.0<1>:d     r3.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r5.0<1>:f     r75.0<0;1,0>:ud                  {Compacted,A@1}
(W)     mov (1|M0)               r11.0<1>:f    0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r9.0<1>:f     r5.0<0;1,0>:f                    {@2,$3}
        mov (8|M0)               r8.0<1>:f     r4.0<1;1,0>:ud                   {Compacted,I@2}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mad (1|M0)               r12.0<1>:f    r9.0<0;0>:f       r11.0<0;0>:f      r9.0<0>:f        {Compacted,F@2}
(W)     mov (1|M0)               r6.0<1>:ud    r5.0<0;1,0>:f                   
        mov (8|M0)               r14.0<1>:ud   r8.0<1;1,0>:f                    {F@2}
        mul (8|M0)               r13.0<1>:f    r8.0<1;1,0>:f     r12.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r7.0<1>:d     r75.0<0;1,0>:d    -r6.0<0;1,0>:d   {Compacted,I@2}
        add (8|M0)               r14.0<1>:d    r4.0<1;1,0>:d     -r14.0<1;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r15.0<1>:ud   r13.0<1;1,0>:f                   {F@1}
(W)     mov (1|M0)               r16.0<1>:f    r7.0<0;1,0>:ud                   {Compacted,I@3}
        mov (8|M0)               r17.0<1>:f    r14.0<1;1,0>:ud                  {Compacted,I@2}
        mov (8|M0)               r21.0<1>:f    r15.0<1;1,0>:ud                  {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   r8.0<1;0>:f       r21.0<1;0>:f      -r5.0<0>:f       {Compacted,F@1}
        mad (8|M0)               acc1.0<1>:f   r17.0<1;0>:f      r21.0<1;0>:f      -r16.0<0>:f      {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r25.0<1>:f    r12.0<0;1,0>:f    acc0.0<1;1,0>:f 
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        mov (8|M0)               r26.0<1>:ud   r25.0<1;1,0>:f                   {A@1}
        add (8|M0)               r27.0<1>:d    r26.0<1;1,0>:d    r15.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r27.0<1;1,0>:d    r75.0<0;1,0>:uw  {Compacted,I@1}
        mach (8|M0)              r27.0<1>:d    r27.0<1;1,0>:d    r75.0<0;1,0>:d   {Compacted}
        add (8|M0)               r28.0<1>:d    r4.0<1;1,0>:d     -r27.0<1;1,0>:d  {Compacted,I@1}
        cmp (8|M0)    (ge)f1.0   r32.0<1>:ud   r28.0<1;1,0>:ud   r75.0<0;1,0>:ud  {I@1}
        add3 (8|M0)              r120.0<1>:d   r26.0<1;0>:d      r15.0<1;0>:d      -r32.0<1>:d      {I@1}
        and (8|M0)               r32.0<1>:d    r75.0<0;1,0>:d    r32.0<1;1,0>:d   {Compacted}
        add3 (8|M0)              r121.0<1>:d   r4.0<1;0>:d       -r27.0<1;0>:d     -r32.0<1>:d      {I@1}
        goto (8|M0)                          L736                  L784                
L736:
        join (8|M0)                          L784                                
L752:
        mov (8|M0)               r121.0<1>:d   -1:w                              
        mov (8|M0)               r120.0<1>:d   -1:w                              
L784:
        join (8|M0)                          L800                                
L800:
(W)     add (1|M0)               r2.0<1>:d     r5.2<0;1,0>:d     7:w               {Compacted,$0.dst}
(W)     mov (1|M0)               r75.1<1>:d    r120.0<0;1,0>:d                  {I@3}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     shr (1|M0)               r3.0<1>:ud    r2.0<0;1,0>:ud    3:w               {I@2}
(W)     mov (1|M0)               r75.2<1>:d    r121.0<0;1,0>:d                 
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r120.0<1;1,0>:ud  r3.0<0;1,0>:ud   {I@2}
(~f0.0) goto (8|M0)                          L3088                  L3088                
L896:
        shl (8|M0)               r2.0<1>:d     r120.0<1;1,0>:d   3:w               {Compacted}
(W)     add (1|M0)               r3.0<1>:d     r5.2<0;1,0>:d     -1:w               {Compacted}
        add (8|M0)               r4.0<1>:d     r2.0<1;1,0>:d     1:w               {Compacted,I@2}
        add (8|M0)               r7.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted}
        sel (8|M0)    (lt)f0.0   r6.0<1>:ud    r2.0<1;1,0>:ud    r3.0<0;1,0>:ud   {Compacted,I@3}
        add (8|M0)               r9.0<1>:d     r2.0<1;1,0>:d     3:w               {Compacted}
        sel (8|M0)    (lt)f0.0   r8.0<1>:ud    r4.0<1;1,0>:ud    r3.0<0;1,0>:ud   {Compacted,I@4}
        add (8|M0)               r11.0<1>:d    r2.0<1;1,0>:d     4:w               {Compacted}
        sel (8|M0)    (lt)f0.0   r10.0<1>:ud   r7.0<1;1,0>:ud    r3.0<0;1,0>:ud   {Compacted,I@5}
(W)     mul (8|M0)               acc0.0<1>:d   r6.0<1;1,0>:d     r75.0<0;1,0>:uw  {Compacted,I@5}
        add (8|M0)               r13.0<1>:d    r2.0<1;1,0>:d     5:w               {Compacted}
        sel (8|M0)    (lt)f0.0   r12.0<1>:ud   r9.0<1;1,0>:ud    r3.0<0;1,0>:ud   {Compacted,I@6}
        mach (8|M0)              r6.0<1>:d     r6.0<1;1,0>:d     r75.0<0;1,0>:d   {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r8.0<1;1,0>:d     r75.0<0;1,0>:uw  {Compacted,I@7}
        add (8|M0)               r15.0<1>:d    r2.0<1;1,0>:d     6:w               {Compacted}
        sel (8|M0)    (lt)f0.0   r14.0<1>:ud   r11.0<1;1,0>:ud   r3.0<0;1,0>:ud   {Compacted,I@7}
        mach (8|M0)              r8.0<1>:d     r8.0<1;1,0>:d     r75.0<0;1,0>:d   {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r10.0<1;1,0>:d    r75.0<0;1,0>:uw  {Compacted,I@7}
        add (8|M0)               r17.0<1>:d    r2.0<1;1,0>:d     7:w               {Compacted}
        sel (8|M0)    (lt)f0.0   r16.0<1>:ud   r13.0<1;1,0>:ud   r3.0<0;1,0>:ud   {Compacted,I@7}
        mach (8|M0)              r10.0<1>:d    r10.0<1;1,0>:d    r75.0<0;1,0>:d   {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r12.0<1;1,0>:d    r75.0<0;1,0>:uw  {Compacted,I@7}
        sel (8|M0)    (lt)f0.0   r18.0<1>:ud   r15.0<1;1,0>:ud   r3.0<0;1,0>:ud   {Compacted,I@7}
        mach (8|M0)              r12.0<1>:d    r12.0<1;1,0>:d    r75.0<0;1,0>:d   {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r14.0<1;1,0>:d    r75.0<0;1,0>:uw  {Compacted,I@7}
        sel (8|M0)    (lt)f0.0   r19.0<1>:ud   r17.0<1;1,0>:ud   r3.0<0;1,0>:ud   {Compacted,I@7}
        mach (8|M0)              r14.0<1>:d    r14.0<1;1,0>:d    r75.0<0;1,0>:d   {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r16.0<1;1,0>:d    r75.0<0;1,0>:uw  {Compacted,I@7}
        mach (8|M0)              r16.0<1>:d    r16.0<1;1,0>:d    r75.0<0;1,0>:d   {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r18.0<1;1,0>:d    r75.0<0;1,0>:uw  {Compacted,I@7}
        mach (8|M0)              r18.0<1>:d    r18.0<1;1,0>:d    r75.0<0;1,0>:d   {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r19.0<1;1,0>:d    r75.0<0;1,0>:uw  {Compacted,I@6}
        mach (8|M0)              r19.0<1>:d    r19.0<1;1,0>:d    r75.0<0;1,0>:d   {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        add (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     r121.0<1;1,0>:d  {Compacted}
        add (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     r121.0<1;1,0>:d  {Compacted}
        add (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    r121.0<1;1,0>:d  {Compacted}
        add (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    r121.0<1;1,0>:d  {Compacted}
        add (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    r121.0<1;1,0>:d  {Compacted}
        add (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    r121.0<1;1,0>:d  {Compacted,I@7}
        add (8|M0)               r18.0<1>:d    r18.0<1;1,0>:d    r121.0<1;1,0>:d  {Compacted,I@7}
        add (8|M0)               r19.0<1>:d    r19.0<1;1,0>:d    r121.0<1;1,0>:d  {Compacted,I@7}
        shl (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     3:w               {Compacted,I@7}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     3:w               {Compacted,I@7}
        shl (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    3:w               {Compacted,I@7}
        shl (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    3:w               {Compacted,I@7}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    3:w               {Compacted,I@7}
        shl (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    3:w               {Compacted,I@7}
        shl (8|M0)               r18.0<1>:d    r18.0<1;1,0>:d    3:w               {Compacted,I@7}
        shl (8|M0)               r19.0<1>:d    r19.0<1;1,0>:d    3:w               {Compacted,I@7}
        send.ugm (8|M0)          r20      r6      null:0  a0.0        0x22201500           {ExBSO,A@7,$4} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        send.ugm (8|M0)          r22      r8      null:0  a0.0        0x22201500           {ExBSO,A@7,$5} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        send.ugm (8|M0)          r24      r10     null:0  a0.0        0x22201500           {ExBSO,A@6,$6} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        send.ugm (8|M0)          r26      r12     null:0  a0.0        0x22201500           {ExBSO,A@5,$7} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        send.ugm (8|M0)          r28      r14     null:0  a0.0        0x22201500           {ExBSO,A@4,$8} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        send.ugm (8|M0)          r30      r16     null:0  a0.0        0x22201500           {ExBSO,A@3,$9} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        send.ugm (8|M0)          r32      r18     null:0  a0.0        0x22201500           {ExBSO,A@2,$10} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        send.ugm (8|M0)          r34      r19     null:0  a0.0        0x22201500           {ExBSO,A@1,$11} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
(W)     shl (1|M0)               r36.0<1>:d    r5.3<0;1,0>:d     2:w               {Compacted}
(W)     shl (1|M0)               r45.0<1>:d    r75.2<0;1,0>:d    3:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r75.1<0;1,0>:d    r36.0<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r62.0<1>:d    r75.1<0;1,0>:d    r36.0<0;1,0>:d   {Compacted}
(W)     and (1|M0)               r64.0<1>:d    r45.0<0;1,0>:d    -128:w               {Compacted,I@3}
(W)     and (1|M0)               r65.0<1>:d    r45.0<0;1,0>:d    64:w               {Compacted}
(W)     and (1|M0)               r76.0<1>:d    r75.2<0;1,0>:d    7:w               {Compacted}
(W)     mov (8|M0)               r77.0<1>:w    0x76543210:v                              
(W)     add3 (1|M0)              r74.0<1>:d    r62.0<0;0>:d      r64.0<0;0>:d      r65.0<0>:d       {I@3}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
(W)     add3 (1|M0)              r86.0<1>:d    r74.0<0;0>:d      r76.0<0;0>:d      -r77.0<0>:uw     {I@2}
(W)     shl (1|M0)               r103.0<1>:d   r86.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     mov (1|M0)               r2.0<1>:f     r103.0<0;1,0>:f                  {Compacted,I@1}
        mov (8|M0)               r37.0<1>:hf   r21.0<1;1,0>:f                   {$4.dst}
        mov (8|M0)               r38.0<1>:hf   r23.0<1;1,0>:f                   {$5.dst}
        mov (8|M0)               r39.0<1>:hf   r25.0<1;1,0>:f                   {$6.dst}
        mov (8|M0)               r40.0<1>:hf   r27.0<1;1,0>:f                   {$7.dst}
        mov (8|M0)               r41.0<1>:hf   r29.0<1;1,0>:f                   {$8.dst}
        mov (8|M0)               r42.0<1>:hf   r31.0<1;1,0>:f                   {$9.dst}
        mov (8|M0)               r43.0<1>:hf   r33.0<1;1,0>:f                   {$10.dst}
        mov (8|M0)               r44.0<1>:hf   r35.0<1;1,0>:f                   {$11.dst}
        mov (8|M0)               r46.0<1>:hf   r20.0<1;1,0>:f                  
        mov (8|M0)               r48.0<1>:hf   r22.0<1;1,0>:f                  
        mov (8|M0)               acc0.0<1>:f   r37.0<1;1,0>:hf                  {F@7}
        mov (8|M0)               r50.0<1>:hf   r24.0<1;1,0>:f                  
        mov (8|M0)               acc1.0<1>:f   r38.0<1;1,0>:hf                  {F@7}
        mov (8|M0)               r52.0<1>:hf   r26.0<1;1,0>:f                  
        mov (8|M0)               acc2.0<1>:f   r39.0<1;1,0>:hf                 
        mov (8|M0)               r54.0<1>:hf   r28.0<1;1,0>:f                  
        mov (8|M0)               acc3.0<1>:f   r40.0<1;1,0>:hf                 
        mov (8|M0)               r56.0<1>:hf   r30.0<1;1,0>:f                  
        mov (8|M0)               r55.0<1>:f    r41.0<1;1,0>:hf                 
        mov (8|M0)               r58.0<1>:hf   r32.0<1;1,0>:f                  
        mov (8|M0)               r57.0<1>:f    r42.0<1;1,0>:hf                 
        mov (8|M0)               r60.0<1>:hf   r34.0<1;1,0>:f                  
        mov (8|M0)               r59.0<1>:f    r43.0<1;1,0>:hf                 
        mov (8|M0)               r61.0<1>:f    r44.0<1;1,0>:hf                 
        mov (8|M0)               r66.0<1>:f    r46.0<1;1,0>:hf                 
        mov (8|M0)               r87.0<2>:uw   r46.0<1;1,0>:uw                 
        mov (8|M0)               r67.0<1>:f    r48.0<1;1,0>:hf                 
        mov (8|M0)               r89.0<2>:uw   r48.0<1;1,0>:uw                 
        add (8|M0)               r47.0<1>:f    r21.0<1;1,0>:f    -acc0.0<1;1,0>:f
        mov (8|M0)               r68.0<1>:f    r50.0<1;1,0>:hf                 
        mov (8|M0)               r91.0<2>:uw   r50.0<1;1,0>:uw                 
        add (8|M0)               r49.0<1>:f    r23.0<1;1,0>:f    -acc1.0<1;1,0>:f
        mov (8|M0)               r69.0<1>:f    r52.0<1;1,0>:hf                 
        mov (8|M0)               r93.0<2>:uw   r52.0<1;1,0>:uw                 
        add (8|M0)               r51.0<1>:f    r25.0<1;1,0>:f    -acc2.0<1;1,0>:f
        mov (8|M0)               acc2.0<1>:f   r54.0<1;1,0>:hf                 
        mov (8|M0)               r95.0<2>:uw   r54.0<1;1,0>:uw                 
        add (8|M0)               r53.0<1>:f    r27.0<1;1,0>:f    -acc3.0<1;1,0>:f
        mov (8|M0)               acc3.0<1>:f   r56.0<1;1,0>:hf                 
        mov (8|M0)               r97.0<2>:uw   r56.0<1;1,0>:uw                 
        add (8|M0)               r55.0<1>:f    r29.0<1;1,0>:f    -r55.0<1;1,0>:f  {Compacted}
        mov (8|M0)               acc0.0<1>:f   r58.0<1;1,0>:hf                 
        mov (8|M0)               r99.0<2>:uw   r58.0<1;1,0>:uw                 
        add (8|M0)               r57.0<1>:f    r31.0<1;1,0>:f    -r57.0<1;1,0>:f  {Compacted}
        mov (8|M0)               acc1.0<1>:f   r60.0<1;1,0>:hf                 
        mov (8|M0)               r101.0<2>:uw  r60.0<1;1,0>:uw                 
        add (8|M0)               r59.0<1>:f    r33.0<1;1,0>:f    -r59.0<1;1,0>:f  {Compacted}
        add (8|M0)               r61.0<1>:f    r35.0<1;1,0>:f    -r61.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r87.1<2>:uw   r37.0<1;1,0>:uw                 
        mov (8|M0)               r89.1<2>:uw   r38.0<1;1,0>:uw                 
        mov (8|M0)               r91.1<2>:uw   r39.0<1;1,0>:uw                 
        mov (8|M0)               r93.1<2>:uw   r40.0<1;1,0>:uw                 
        mov (8|M0)               r95.1<2>:uw   r41.0<1;1,0>:uw                 
        mov (8|M0)               r97.1<2>:uw   r42.0<1;1,0>:uw                 
        mov (8|M0)               r99.1<2>:uw   r43.0<1;1,0>:uw                 
        mov (8|M0)               r101.1<2>:uw  r44.0<1;1,0>:uw                 
        add (8|M0)               r66.0<1>:f    r20.0<1;1,0>:f    -r66.0<1;1,0>:f  {Compacted}
        add (8|M0)               r67.0<1>:f    r22.0<1;1,0>:f    -r67.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r78.0<2>:hf   r47.0<1;1,0>:f                  
        add (8|M0)               r68.0<1>:f    r24.0<1;1,0>:f    -r68.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r79.0<2>:hf   r49.0<1;1,0>:f                  
        add (8|M0)               r69.0<1>:f    r26.0<1;1,0>:f    -r69.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r80.0<2>:hf   r51.0<1;1,0>:f                  
        add (8|M0)               r70.0<1>:f    r28.0<1;1,0>:f    -acc2.0<1;1,0>:f
        mov (8|M0)               r81.0<2>:hf   r53.0<1;1,0>:f                  
        add (8|M0)               r71.0<1>:f    r30.0<1;1,0>:f    -acc3.0<1;1,0>:f
        mov (8|M0)               r82.0<2>:hf   r55.0<1;1,0>:f                  
        add (8|M0)               r72.0<1>:f    r32.0<1;1,0>:f    -acc0.0<1;1,0>:f
        mov (8|M0)               r83.0<2>:hf   r57.0<1;1,0>:f                  
        add (8|M0)               r73.0<1>:f    r34.0<1;1,0>:f    -acc1.0<1;1,0>:f
        mov (8|M0)               r84.0<2>:hf   r59.0<1;1,0>:f                  
        mov (8|M0)               r85.0<2>:hf   r61.0<1;1,0>:f                  
        mov (8|M0)               r104.0<1>:f   r87.0<1;1,0>:f                   {Compacted,I@7}
        mov (8|M0)               r105.0<1>:f   r89.0<1;1,0>:f                   {Compacted,I@7}
        mov (8|M0)               r106.0<1>:f   r91.0<1;1,0>:f                   {Compacted,I@6}
        mov (8|M0)               r107.0<1>:f   r93.0<1;1,0>:f                   {Compacted,I@5}
        mov (8|M0)               r108.0<1>:f   r95.0<1;1,0>:f                   {Compacted,I@4}
        mov (8|M0)               r109.0<1>:f   r97.0<1;1,0>:f                   {Compacted,I@3}
        mov (8|M0)               r110.0<1>:f   r99.0<1;1,0>:f                   {Compacted,I@2}
        mov (8|M0)               r111.0<1>:f   r101.0<1;1,0>:f                  {Compacted,I@1}
        mov (8|M0)               r88.0<2>:hf   r66.0<1;1,0>:f                  
(W)     send.ugm (1|M0)          null     r103    r104:8  a0.0        0x2200E704           {ExBSO,A@2,$12} // wr:1+8, rd:0; store.ugm.d64x32t.a32.bss[a0.0]
        mov (8|M0)               r90.0<2>:hf   r67.0<1;1,0>:f                  
        mov (8|M0)               r92.0<2>:hf   r68.0<1;1,0>:f                  
        mov (8|M0)               r94.0<2>:hf   r69.0<1;1,0>:f                  
        mov (8|M0)               r96.0<2>:hf   r70.0<1;1,0>:f                  
        mov (8|M0)               r98.0<2>:hf   r71.0<1;1,0>:f                  
        mov (8|M0)               r100.0<2>:hf  r72.0<1;1,0>:f                  
        mov (8|M0)               r102.0<2>:hf  r73.0<1;1,0>:f                  
        mov (8|M0)               r88.1<2>:uw   r78.0<2;1,0>:uw                  {F@7}
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        mov (8|M0)               r90.1<2>:uw   r79.0<2;1,0>:uw                  {F@7}
        mov (8|M0)               r92.1<2>:uw   r80.0<2;1,0>:uw                  {F@6}
        mov (8|M0)               r94.1<2>:uw   r81.0<2;1,0>:uw                  {F@5}
        mov (8|M0)               r96.1<2>:uw   r82.0<2;1,0>:uw                  {F@4}
        mov (8|M0)               r98.1<2>:uw   r83.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r100.1<2>:uw  r84.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r102.1<2>:uw  r85.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r112.0<1>:f   r88.0<1;1,0>:f                   {Compacted,I@7}
        mov (8|M0)               r113.0<1>:f   r90.0<1;1,0>:f                   {Compacted,I@7}
        mov (8|M0)               r114.0<1>:f   r92.0<1;1,0>:f                   {Compacted,I@6}
        mov (8|M0)               r115.0<1>:f   r94.0<1;1,0>:f                   {Compacted,I@5}
        mov (8|M0)               r116.0<1>:f   r96.0<1;1,0>:f                   {Compacted,I@4}
        mov (8|M0)               r117.0<1>:f   r98.0<1;1,0>:f                   {Compacted,I@3}
        mov (8|M0)               r118.0<1>:f   r100.0<1;1,0>:f                  {Compacted,I@2}
        mov (8|M0)               r119.0<1>:f   r102.0<1;1,0>:f                  {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r2      r112:8  a0.0        0x2200E704           {ExBSO,A@1,$13} // wr:1+8, rd:0; store.ugm.d64x32t.a32.bss[a0.0]
L3088:
        join (8|M0)                          L3104                                
L3104:
(W)     mov (8|M0)               r127.0<1>:f   r63.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L3128:
(W)     mov (16|M0)              null<1>:ud    0x1BD3AD11:ud                             
(W)     mov (16|M0)              null<1>:ud    0xAFFA4CD2:ud                             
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
