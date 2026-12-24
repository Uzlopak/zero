L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r69.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r2.0<0;1,0>:d     0:w               {A@1}
(W)     mov (8|M0)               r121.0<1>:w   0x76543210:v                              
(W)     shl (1|M0)               r3.4<1>:d     r69.1<0;1,0>:d    3:w               {I@4}
(f0.0)  goto (8|M0)                          L520                  L520                
L176:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.0<1>:f     r2.0<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r10.0<1>:f    0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r8.0<1>:f     r4.0<0;1,0>:f                    {@2,$1}
(W)     mov (1|M0)               r7.0<1>:f     r3.4<0;1,0>:ud                   {Compacted,I@3}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     mad (1|M0)               r11.0<1>:f    r8.0<0;0>:f       r10.0<0;0>:f      r8.0<0>:f        {Compacted,F@2}
(W)     mov (1|M0)               r5.0<1>:ud    r4.0<0;1,0>:f                   
(W)     mov (1|M0)               r13.0<1>:ud   r7.0<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r12.0<1>:f    r7.0<0;1,0>:f     r11.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r6.0<1>:d     r2.0<0;1,0>:d     -r5.0<0;1,0>:d   {Compacted,I@2}
(W)     add (1|M0)               r6.1<1>:d     r3.4<0;1,0>:d     -r13.0<0;1,0>:d  {I@2}
(W)     mov (1|M0)               r14.0<1>:ud   r12.0<0;1,0>:f                   {F@1}
(W)     mov (1|M0)               r16.0<1>:f    r6.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r16.1<1>:f    r6.1<0;1,0>:ud                   {Compacted,I@2}
(W)     mov (1|M0)               r18.0<1>:f    r14.0<0;1,0>:ud                  {Compacted,I@1}
(W)     mad (1|M0)               r19.0<1>:f    r7.0<0;0>:f       r18.0<0;0>:f      -r4.0<0>:f       {Compacted,F@1}
(W)     mad (1|M0)               r20.0<1>:f    r16.1<0;0>:f      r18.0<0;0>:f      -r16.0<0>:f      {Compacted}
(W)     add (1|M0)               r21.0<1>:f    r19.0<0;1,0>:f    r20.0<0;1,0>:f   {Compacted,F@1}
(W)     mul (1|M0)               r22.0<1>:f    r11.0<0;1,0>:f    r21.0<0;1,0>:f   {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r23.0<1>:ud   r22.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r26.0<1>:d    r23.0<0;1,0>:d    r14.0<0;1,0>:d   {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r26.0<0;1,0>:d    r2.0<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r27.0<1>:d    r26.0<0;1,0>:d    r2.0<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r28.0<1>:d    r3.4<0;1,0>:d     -r27.0<0;1,0>:d  {Compacted,I@1}
(W)     cmp (1|M0)    (ge)f0.1   r29.0<1>:ud   r28.0<0;1,0>:ud   r2.0<0;1,0>:ud   {I@1}
(W)     and (1|M0)               r32.0<1>:d    r2.0<0;1,0>:d     r29.0<0;1,0>:d   {Compacted,I@1}
(W)     add3 (1|M0)              r3.6<1>:d     r26.0<0;0>:d      -r29.0<0;0>:d     1:w              
(W)     add3 (1|M0)              r3.5<1>:d     r3.4<0;0>:d       -r27.0<0;0>:d     -r32.0<0>:d      {I@2}
        goto (8|M0)                          L520                  L568                
L520:
        join (8|M0)                          L568                                
L536:
(W)     mov (1|M0)               r3.5<1>:d     -1:w                              
(W)     mov (1|M0)               r3.6<1>:d     0:w                              
L568:
        join (8|M0)                          L584                                
L584:
(W)     mul (1|M0)               acc0.0<1>:ud  r3.6<0;1,0>:ud    r2.2<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r5.0<1>:ud    r3.6<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        shl (8|M0)               r40.0<1>:w    r121.0<1;1,0>:w   5:w              
(W)     addc (1|M0)              r6.0<1>:ud    r4.0<0;1,0>:ud    r3.5<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               a0.2<1>:ud    r3.1<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r8.0<1>:ud    r6.0<0;1,0>:ud    0x1:ud              {AccWrEn,I@3}
(W)     add (1|M0)               r67.0<1>:d    r2.3<0;1,0>:d     r69.6<0;1,0>:d  
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r69.1<0;1,0>:ud   r2.6<0;1,0>:uw  
(W)     mach (1|M0)              r11.0<1>:ud   r69.1<0;1,0>:ud   r2.3<0;1,0>:ud   {AccWrEn}
(W)     shr (1|M0)               r109.0<1>:ud  r69.1<0;1,0>:ud   1:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r69.6<0;1,0>:ud   r2.4<0;1,0>:uw  
(W)     mach (1|M0)              r15.0<1>:ud   r69.6<0;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn}
(W)     add (1|M0)               r36.0<1>:d    r10.0<0;1,0>:d    r69.6<0;1,0>:d   {Compacted,I@3}
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r38.0<1>:d    r36.0<0;1,0>:d    8:w               {Compacted,I@2}
(W)     addc (1|M0)              r16.0<1>:ud   r14.0<0;1,0>:ud   r8.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     add (1|M0)               r42.0<1>:d    r2.5<0;1,0>:d     r38.0<0;1,0>:d   {Compacted,I@2}
        add (8|M0)               acc2.0<1>:d   r16.0<0;1,0>:d    r121.0<1;1,0>:uw {Compacted,I@2}
        add3 (8|M0)              r51.0<1>:d    r2.5<0;0>:d       r40.0<1;0>:uw     r38.0<0>:d      
        shl (8|M0)               r17.0<1>:d    acc2.0<1;1,0>:d   6:w              
        add3 (8|M0)              r60.0<1>:d    r42.0<0;0>:d      r40.0<1;0>:uw     4:w               {I@4}
        add (8|M0)               r18.0<1>:d    r2.4<0;1,0>:d     r17.0<1;1,0>:d   {Compacted,I@2}
        add3 (8|M0)              r19.0<1>:d    r2.4<0;0>:d       r17.0<1;0>:d      32:w              
        send.ugm (8|M0)          r20      r18     null:0  a0.0        0x22804500           {ExBSO,A@2,$2} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
        send.ugm (8|M0)          r28      r19     null:0  a0.0        0x22804500           {ExBSO,A@1,$3} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
        add3 (8|M0)              r61.0<1>:d    r42.0<0;0>:d      r40.0<1;0>:uw     8:w              
        add3 (8|M0)              r62.0<1>:d    r42.0<0;0>:d      r40.0<1;0>:uw     12:w              
        add3 (8|M0)              r63.0<1>:d    r42.0<0;0>:d      r40.0<1;0>:uw     16:w              
        add3 (8|M0)              r64.0<1>:d    r42.0<0;0>:d      r40.0<1;0>:uw     20:w              
        add3 (8|M0)              r65.0<1>:d    r42.0<0;0>:d      r40.0<1;0>:uw     24:w              
        add3 (8|M0)              r66.0<1>:d    r42.0<0;0>:d      r40.0<1;0>:uw     28:w              
(W)     mov (1|M0)               r68.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r67.0<0;1,0>:ud   r2.4<0;1,0>:uw  
(W)     mach (1|M0)              r71.0<1>:ud   r67.0<0;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn}
(W)     add (1|M0)               r100.0<1>:d   r2.6<0;1,0>:d     r38.0<0;1,0>:d   {Compacted}
(W)     mov (1|M0)               r70.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r110.0<1>:d   r2.3<0;1,0>:d     1:w               {Compacted}
(W)     addc (1|M0)              r72.0<1>:ud   r70.0<0;1,0>:ud   r8.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     add (1|M0)               r114.0<1>:d   r110.0<0;1,0>:d   r69.6<0;1,0>:d   {Compacted,I@2}
        add (8|M0)               acc2.0<1>:d   r72.0<0;1,0>:d    r121.0<1;1,0>:uw {Compacted,I@2}
(W)     mov (1|M0)               r111.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
        shl (8|M0)               r73.0<1>:d    acc2.0<1;1,0>:d   6:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r109.0<0;1,0>:ud  r2.6<0;1,0>:uw  
        add (8|M0)               r74.0<1>:d    r2.4<0;1,0>:d     r73.0<1;1,0>:d   {Compacted,I@2}
        add3 (8|M0)              r75.0<1>:d    r2.4<0;0>:d       r73.0<1;0>:d      32:w              
(W)     mach (1|M0)              r113.0<1>:ud  r109.0<0;1,0>:ud  r2.3<0;1,0>:ud   {AccWrEn}
        shl (8|M0)               r118.0<1>:d   r121.0<1;1,0>:uw  3:w              
(W)     mov (1|M0)               r112.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r114.0<0;1,0>:ud  r2.4<0;1,0>:uw  
(W)     mach (1|M0)              r116.0<1>:ud  r114.0<0;1,0>:ud  r2.2<0;1,0>:ud   {AccWrEn}
        add (8|M0)               acc2.0<1>:d   r2.4<0;1,0>:d     r118.0<1;1,0>:d  {I@4}
(W)     mov (1|M0)               r115.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     and (1|M0)               r19.0<1>:d    r3.4<0;1,0>:d     8:w               {Compacted,$3.src}
(W)     add (1|M0)               r117.0<1>:d   r115.0<0;1,0>:d   r8.0<0;1,0>:d    {Compacted,I@2}
(W)     shl (1|M0)               r39.0<1>:d    r19.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shl (1|M0)               r120.0<1>:d   r117.0<0;1,0>:d   6:w               {Compacted,I@2}
(W)     or (1|M0)                r40.0<1>:d    r39.0<0;1,0>:d    8:w               {Compacted,I@2}
        add3 (8|M0)              r6.0<1>:d     acc2.0<1;0>:d     r120.0<0;0>:d     64:w               {I@2}
        add3 (8|M0)              r16.0<1>:d    r2.4<0;0>:d       r118.0<1;0>:d     r120.0<0>:d     
        add3 (8|M0)              r36.0<1>:d    acc2.0<1;0>:d     r120.0<0;0>:d     128:w              
        add (8|M0)               acc0.0<1>:d   r40.0<0;1,0>:d    r121.0<1;1,0>:uw {Compacted,I@4}
        add3 (8|M0)              r67.0<1>:d    acc2.0<1;0>:d     r120.0<0;0>:d     448:w              
        shl (8|M0)               r41.0<1>:d    acc0.0<1;1,0>:d   2:w              
(W)     mov (8|M0)               r127.0<1>:f   r69.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r43.0<2>:hf   r21.0<1;1,0>:f                   {$2.dst}
        mov (8|M0)               r44.0<2>:hf   r23.0<1;1,0>:f                  
        mov (8|M0)               r45.0<2>:hf   r25.0<1;1,0>:f                  
        mov (8|M0)               r46.0<2>:hf   r27.0<1;1,0>:f                  
        mov (8|M0)               r47.0<2>:hf   r29.0<1;1,0>:f                   {$3.dst}
        mov (8|M0)               r48.0<2>:hf   r31.0<1;1,0>:f                  
        mov (8|M0)               r49.0<2>:hf   r33.0<1;1,0>:f                  
        mov (8|M0)               r50.0<2>:hf   r35.0<1;1,0>:f                  
        mov (8|M0)               r52.0<2>:hf   r20.0<1;1,0>:f                  
        mov (8|M0)               r53.0<2>:hf   r22.0<1;1,0>:f                  
        mov (8|M0)               r54.0<2>:hf   r24.0<1;1,0>:f                  
        mov (8|M0)               r55.0<2>:hf   r26.0<1;1,0>:f                  
        mov (8|M0)               r56.0<2>:hf   r28.0<1;1,0>:f                  
        mov (8|M0)               r57.0<2>:hf   r30.0<1;1,0>:f                  
        mov (8|M0)               r58.0<2>:hf   r32.0<1;1,0>:f                  
        mov (8|M0)               r59.0<2>:hf   r34.0<1;1,0>:f                  
        mov (8|M0)               r52.1<2>:uw   r43.0<2;1,0>:uw                  {F@7}
        mov (8|M0)               r53.1<2>:uw   r44.0<2;1,0>:uw                  {F@7}
        mov (8|M0)               r54.1<2>:uw   r45.0<2;1,0>:uw                  {F@6}
        mov (8|M0)               r55.1<2>:uw   r46.0<2;1,0>:uw                  {F@5}
        mov (8|M0)               r56.1<2>:uw   r47.0<2;1,0>:uw                  {F@4}
        mov (8|M0)               r57.1<2>:uw   r48.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r58.1<2>:uw   r49.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r59.1<2>:uw   r50.0<2;1,0>:uw                  {F@1}
        send.ugm (8|M0)          null     r51     r52:1   a0.2        0x22000504           {ExBSO,A@7,$4} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          null     r60     r53:1   a0.2        0x22000504           {ExBSO,A@7,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          null     r61     r54:1   a0.2        0x22000504           {ExBSO,A@6,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          null     r62     r55:1   a0.2        0x22000504           {ExBSO,A@5,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          null     r63     r56:1   a0.2        0x22000504           {ExBSO,A@4,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          null     r64     r57:1   a0.2        0x22000504           {ExBSO,A@3,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          null     r65     r58:1   a0.2        0x22000504           {ExBSO,A@2,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          null     r66     r59:1   a0.2        0x22000504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.2]
(W)     mov (1|M0)               a0.2<1>:ud    r3.2<0;1,0>:d                    {A@1}
        shl (8|M0)               r21.0<1>:d    r121.0<1;1,0>:uw  1:w              
(W)     add (1|M0)               r20.0<1>:d    r112.0<0;1,0>:d   r69.6<0;1,0>:d   {Compacted}
(W)     shl (1|M0)               r22.0<1>:d    r19.0<0;1,0>:d    3:w               {Compacted}
(W)     shl (1|M0)               r23.0<1>:d    r20.0<0;1,0>:d    9:w               {Compacted,I@2}
        or (8|M0)                acc0.0<1>:d   r22.0<0;1,0>:d    r21.0<1;1,0>:d   {I@2}
(W)     add (1|M0)               r26.0<1>:d    r2.7<0;1,0>:d     r23.0<0;1,0>:d   {Compacted,I@2}
        shl (8|M0)               r21.0<1>:d    acc0.0<1;1,0>:d   1:w              
        add3 (8|M0)              r33.0<1>:d    acc2.0<1;0>:d     r120.0<0;0>:d     192:w              
        add (8|M0)               r30.0<1>:d    r26.0<0;1,0>:d    r21.0<1;1,0>:d   {Compacted,I@2}
        add3 (8|M0)              r32.0<1>:d    r26.0<0;0>:d      r21.0<1;0>:d      256:w              
        add (8|M0)               r45.0<1>:d    r26.0<0;1,0>:d    r41.0<1;1,0>:d   {Compacted}
        add3 (8|M0)              r47.0<1>:d    r26.0<0;0>:d      r41.0<1;0>:d      256:w              
        add3 (8|M0)              r48.0<1>:d    acc2.0<1;0>:d     r120.0<0;0>:d     320:w              
        add3 (8|M0)              r51.0<1>:d    acc2.0<1;0>:d     r120.0<0;0>:d     256:w               {$4.src}
(W)     or (1|M0)                r54.0<1>:d    r39.0<0;1,0>:d    16:w               {Compacted,$6.src}
        add (8|M0)               acc0.0<1>:d   r54.0<0;1,0>:d    r121.0<1;1,0>:uw {Compacted,I@1}
        shl (8|M0)               r60.0<1>:d    acc0.0<1;1,0>:d   2:w               {$5.src}
        sync.nop                             null                             {Compacted,$9.src}
        add (8|M0)               r64.0<1>:d    r26.0<0;1,0>:d    r60.0<1;1,0>:d   {Compacted,I@1}
        add3 (8|M0)              r66.0<1>:d    r26.0<0;0>:d      r60.0<1;0>:d      256:w               {$11.src}
        send.ugm (8|M0)          r76      r74     null:0  a0.0        0x22804500           {ExBSO,$12} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
        send.ugm (8|M0)          r84      r75     null:0  a0.0        0x22804500           {ExBSO,$13} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
        add3 (8|M0)              r74.0<1>:d    acc2.0<1;0>:d     r120.0<0;0>:d     384:w               {$12.src}
        mov (8|M0)               r92.0<2>:hf   r77.0<1;1,0>:f                   {$12.dst}
        mov (8|M0)               r93.0<2>:hf   r79.0<1;1,0>:f                  
        mov (8|M0)               r94.0<2>:hf   r81.0<1;1,0>:f                  
        mov (8|M0)               r95.0<2>:hf   r83.0<1;1,0>:f                  
        mov (8|M0)               r96.0<2>:hf   r85.0<1;1,0>:f                   {$13.dst}
        mov (8|M0)               r97.0<2>:hf   r87.0<1;1,0>:f                  
        mov (8|M0)               r98.0<2>:hf   r89.0<1;1,0>:f                  
        mov (8|M0)               r99.0<2>:hf   r91.0<1;1,0>:f                  
        mov (8|M0)               r101.0<2>:hf  r76.0<1;1,0>:f                  
        mov (8|M0)               r102.0<2>:hf  r78.0<1;1,0>:f                  
        mov (8|M0)               r103.0<2>:hf  r80.0<1;1,0>:f                  
        mov (8|M0)               r104.0<2>:hf  r82.0<1;1,0>:f                  
        mov (8|M0)               r105.0<2>:hf  r84.0<1;1,0>:f                  
        mov (8|M0)               r106.0<2>:hf  r86.0<1;1,0>:f                  
        mov (8|M0)               r107.0<2>:hf  r88.0<1;1,0>:f                  
        mov (8|M0)               r108.0<2>:hf  r90.0<1;1,0>:f                  
        mov (8|M0)               r101.1<2>:uw  r92.0<2;1,0>:uw                  {F@7}
        mov (8|M0)               r102.1<2>:uw  r93.0<2;1,0>:uw                  {F@7}
        mov (8|M0)               r103.1<2>:uw  r94.0<2;1,0>:uw                  {F@6}
        mov (8|M0)               r104.1<2>:uw  r95.0<2;1,0>:uw                  {F@5}
        mov (8|M0)               r105.1<2>:uw  r96.0<2;1,0>:uw                  {F@4}
        mov (8|M0)               r106.1<2>:uw  r97.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r107.1<2>:uw  r98.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r108.1<2>:uw  r99.0<2;1,0>:uw                  {F@1}
(W)     or (1|M0)                r77.0<1>:d    r39.0<0;1,0>:d    24:w               {Compacted}
(W)     send.ugm (1|M0)          null     r100    r101:8  a0.2        0x2200E704           {ExBSO,A@2,$14} // wr:1+8, rd:0; store.ugm.d64x32t.a32.bss[a0.2]
(W)     mov (1|M0)               a0.2<1>:ud    r3.3<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r77.0<0;1,0>:d    r121.0<1;1,0>:uw {Compacted,I@2}
(W)     add (1|M0)               r81.0<1>:ud   r7.0<0;1,0>:ud    r5.0<0;1,0>:ud   {Compacted}
        shl (8|M0)               r80.0<1>:d    acc0.0<1;1,0>:d   2:w              
(W)     add (1|M0)               r84.0<1>:ud   r9.0<0;1,0>:ud    r81.0<0;1,0>:ud  {Compacted,I@2}
        add (8|M0)               r86.0<1>:d    r26.0<0;1,0>:d    r80.0<1;1,0>:d   {Compacted,I@2}
        add3 (8|M0)              r88.0<1>:d    r26.0<0;0>:d      r80.0<1;0>:d      256:w              
(W)     mov (1|M0)               r89.0<1>:f    r11.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r92.0<1>:f    r113.0<0;1,0>:f                  {Compacted}
(W)     mov (1|M0)               r93.0<1>:f    r116.0<0;1,0>:f                  {Compacted}
(W)     add3 (1|M0)              r90.0<1>:ud   r68.0<0;0>:ud     r15.0<0;0>:ud     r84.0<0>:ud      {I@3}
(W)     add3 (1|M0)              r91.0<1>:ud   r111.0<0;0>:ud    r71.0<0;0>:ud     r84.0<0>:ud     
        send.ugm (8|M0)          r12      r6      null:0  a0.0        0x22201500           {ExBSO,$15} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        send.ugm (8|M0)          r17      r16     null:0  a0.0        0x22201500           {ExBSO,$0} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mov (8|M0)               r27.0<2>:hf   r12.0<1;1,0>:f                   {$15.dst}
        mov (8|M0)               r28.0<2>:hf   r13.0<1;1,0>:f                  
        mov (8|M0)               r29.0<2>:hf   r17.0<1;1,0>:f                   {$0.dst}
        mov (8|M0)               r31.0<2>:hf   r18.0<1;1,0>:f                  
        mov (8|M0)               r29.1<2>:uw   r27.0<2;1,0>:uw                  {A@2}
        mov (8|M0)               r31.1<2>:uw   r28.0<2;1,0>:uw                  {F@1}
        send.ugm (8|M0)          null     r30     r29:1   a0.2        0x22000504           {ExBSO,A@2,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          null     r32     r31:1   a0.2        0x22000504           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r34      r33     null:0  a0.0        0x22201500           {ExBSO,$3} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        send.ugm (8|M0)          r37      r36     null:0  a0.0        0x22201500           {ExBSO,$4} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mov (8|M0)               r42.0<2>:hf   r34.0<1;1,0>:f                   {$3.dst}
        mov (8|M0)               r43.0<2>:hf   r35.0<1;1,0>:f                  
        mov (8|M0)               r44.0<2>:hf   r37.0<1;1,0>:f                   {$4.dst}
        mov (8|M0)               r46.0<2>:hf   r38.0<1;1,0>:f                  
        mov (8|M0)               r44.1<2>:uw   r42.0<2;1,0>:uw                  {A@2}
        mov (8|M0)               r46.1<2>:uw   r43.0<2;1,0>:uw                  {F@1}
        send.ugm (8|M0)          null     r45     r44:1   a0.2        0x22000504           {ExBSO,A@2,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          null     r47     r46:1   a0.2        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r49      r48     null:0  a0.0        0x22201500           {ExBSO,$9} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        send.ugm (8|M0)          r52      r51     null:0  a0.0        0x22201500           {ExBSO,$11} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mov (8|M0)               r61.0<2>:hf   r49.0<1;1,0>:f                   {$9.dst}
        mov (8|M0)               r62.0<2>:hf   r50.0<1;1,0>:f                   {$7.src}
        sync.nop                             null                             {Compacted,$11.dst}
        mov (8|M0)               r63.0<2>:hf   r52.0<1;1,0>:f                   {$8.src}
        mov (8|M0)               r65.0<2>:hf   r53.0<1;1,0>:f                   {$10.src}
        mov (8|M0)               r63.1<2>:uw   r61.0<2;1,0>:uw                  {A@2}
        mov (8|M0)               r65.1<2>:uw   r62.0<2;1,0>:uw                  {F@1}
        send.ugm (8|M0)          null     r64     r63:1   a0.2        0x22000504           {ExBSO,A@2,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          null     r66     r65:1   a0.2        0x22000504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r72      r67     null:0  a0.0        0x22201500           {ExBSO,$7} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        send.ugm (8|M0)          r75      r74     null:0  a0.0        0x22201500           {ExBSO,$8} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mov (8|M0)               r82.0<2>:hf   r72.0<1;1,0>:f                   {$7.dst}
        mov (8|M0)               r83.0<2>:hf   r73.0<1;1,0>:f                  
        mov (8|M0)               r85.0<2>:hf   r75.0<1;1,0>:f                   {$8.dst}
        mov (8|M0)               r87.0<2>:hf   r76.0<1;1,0>:f                  
        mov (8|M0)               r85.1<2>:uw   r82.0<2;1,0>:uw                  {A@2}
        mov (8|M0)               r87.1<2>:uw   r83.0<2;1,0>:uw                  {F@1}
        send.ugm (8|M0)          null     r86     r85:1   a0.2        0x22000504           {ExBSO,A@2,$14} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          null     r88     r87:1   a0.2        0x22000504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.2]
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT} // wr:1+0, rd:0; end of thread
L3496:
(W)     mov (16|M0)              null<1>:ud    0x7458FA4C:ud                             
(W)     mov (16|M0)              null<1>:ud    0x31D27A38:ud                             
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
