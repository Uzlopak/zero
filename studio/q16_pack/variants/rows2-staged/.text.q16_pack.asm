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
(W)     mov (8|M0)               r65.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.0<1>:d     r65.1<0;1,0>:d    7:w               {Compacted,A@1}
        mov (8|M0)               r7.0<1>:d     r1.0<1;1,0>:uw                  
(W)     shr (1|M0)               r68.4<1>:ud   r5.5<0;1,0>:ud    5:w               {$2.dst}
(W)     shr (1|M0)               r3.0<1>:ud    r65.1<0;1,0>:ud   25:w               {$1.dst}
        addc (8|M0)              r8.0<1>:ud    r2.0<0;1,0>:ud    r7.0<1;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r68.4<0;1,0>:d    0:w               {I@3}
        add (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud  r3.0<0;1,0>:ud   {I@3}
        addc (8|M0)              r66.0<1>:ud   r8.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     mov (8|M0)               r68.0<1>:w    0x76543210:v                              
        add (8|M0)               r67.0<1>:ud   acc0.0<1;1,0>:ud  r9.0<1;1,0>:ud   {I@3}
(f0.1)  goto (8|M0)                          L840                  L840                
L456:
        shl (8|M0)               r2.0<1>:d     r67.0<1;1,0>:d    29:w               {Compacted,I@2}
        shr (8|M0)               r3.0<1>:ud    r66.0<1;1,0>:ud   3:w              
        or (8|M0)                r4.0<1>:d     r3.0<1;1,0>:d     r2.0<1;1,0>:d    {Compacted,I@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r5.0<1>:f     r68.4<0;1,0>:ud                  {Compacted,A@1}
(W)     mov (1|M0)               r10.0<1>:f    0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r9.0<1>:f     r5.0<0;1,0>:f                    {@2,$3}
        mov (8|M0)               r8.0<1>:f     r4.0<1;1,0>:ud                   {Compacted,I@2}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mad (1|M0)               r11.0<1>:f    r9.0<0;0>:f       r10.0<0;0>:f      r9.0<0>:f        {Compacted,F@2}
(W)     mov (1|M0)               r6.2<1>:ud    r5.0<0;1,0>:f                   
        mov (8|M0)               r13.0<1>:ud   r8.0<1;1,0>:f                    {F@2}
        mul (8|M0)               r12.0<1>:f    r8.0<1;1,0>:f     r11.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r7.0<1>:d     r68.4<0;1,0>:d    -r6.2<0;1,0>:d   {I@2}
        add (8|M0)               r13.0<1>:d    r4.0<1;1,0>:d     -r13.0<1;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   r12.0<1;1,0>:f                   {F@1}
(W)     mov (1|M0)               r16.0<1>:f    r7.0<0;1,0>:ud                   {Compacted,I@3}
        mov (8|M0)               r17.0<1>:f    r13.0<1;1,0>:ud                  {Compacted,I@2}
        mov (8|M0)               r22.0<1>:f    r14.0<1;1,0>:ud                  {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   r8.0<1;0>:f       r22.0<1;0>:f      -r5.0<0>:f       {Compacted,F@1}
        mad (8|M0)               acc1.0<1>:f   r17.0<1;0>:f      r22.0<1;0>:f      -r16.0<0>:f      {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r26.0<1>:f    r11.0<0;1,0>:f    acc0.0<1;1,0>:f 
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        mov (8|M0)               r27.0<1>:ud   r26.0<1;1,0>:f                   {A@1}
        add (8|M0)               r30.0<1>:d    r27.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r30.0<1;1,0>:d    r68.8<0;1,0>:uw  {Compacted,I@1}
        mach (8|M0)              r30.0<1>:d    r30.0<1;1,0>:d    r68.4<0;1,0>:d   {Compacted}
        add (8|M0)               r31.0<1>:d    r4.0<1;1,0>:d     -r30.0<1;1,0>:d  {Compacted,I@1}
        cmp (8|M0)    (ge)f0.0   r32.0<1>:ud   r31.0<1;1,0>:ud   r68.4<0;1,0>:ud  {Compacted,I@1}
        add3 (8|M0)              r69.0<1>:d    r27.0<1;0>:d      r14.0<1;0>:d      -r32.0<1>:d      {I@1}
        and (8|M0)               r32.0<1>:d    r68.4<0;1,0>:d    r32.0<1;1,0>:d   {Compacted}
        add3 (8|M0)              r70.0<1>:d    r4.0<1;0>:d       -r30.0<1;0>:d     -r32.0<1>:d      {I@1}
        goto (8|M0)                          L840                  L888                
L840:
        join (8|M0)                          L888                                
L856:
        mov (8|M0)               r70.0<1>:d    -1:w                              
        mov (8|M0)               r69.0<1>:d    -1:w                              
L888:
        join (8|M0)                          L904                                
L904:
        shl (8|M0)               r72.0<1>:d    r69.0<1;1,0>:d    1:w               {Compacted,I@2}
(W)     mov (1|M0)               r68.5<1>:d    r69.0<0;1,0>:d                  
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r72.0<1;1,0>:ud   r5.4<0;1,0>:ud   {I@2}
(W)     mov (1|M0)               r68.7<1>:d    r70.0<0;1,0>:d                  
(W)     mov (1|M0)               r68.6<1>:d    r72.0<0;1,0>:d                  
(~f0.0) goto (8|M0)                          L3560                  L3560                
L992:
        add (8|M0)               r71.0<1>:d    r72.0<1;1,0>:d    1:w               {Compacted}
(W)     add (1|M0)               r2.0<1>:d     r5.4<0;1,0>:d     -1:w               {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r72.0<1;1,0>:d    r68.8<0;1,0>:uw  {Compacted}
        sel (8|M0)    (lt)f0.0   r3.0<1>:ud    r71.0<1;1,0>:ud   r2.0<0;1,0>:ud   {Compacted,I@2}
        mach (8|M0)              r4.0<1>:d     r72.0<1;1,0>:d    r68.4<0;1,0>:d   {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     r68.8<0;1,0>:uw  {Compacted,I@2}
        mach (8|M0)              r3.0<1>:d     r3.0<1;1,0>:d     r68.4<0;1,0>:d   {Compacted}
        add (8|M0)               acc0.0<1>:d   r4.0<1;1,0>:d     r70.0<1;1,0>:d   {I@3}
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     r70.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r78.0<1>:d    r68.0<1;1,0>:uw                 
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   3:w              
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     3:w               {Compacted,I@3}
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r4.0<1;1,0>:d     r78.0<1;1,0>:d   {I@3}
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     r78.0<1;1,0>:d   {Compacted,I@3}
        shl (8|M0)               r73.0<1>:d    acc0.0<1;1,0>:d   4:w              
        shl (8|M0)               r79.0<1>:d    r3.0<1;1,0>:d     4:w               {Compacted,I@2}
        send.ugm (8|M0)          r7       r73     null:0  a0.0        0x22403500           {ExBSO,A@2,$4} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r11      r79     null:0  a0.0        0x22403500           {ExBSO,A@1,$5} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     and (1|M0)               r15.0<1>:d    r5.6<0;1,0>:d     2:w               {Compacted}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r15.0<0;1,0>:d    0:w               {I@1}
        mov (8|M0)               r74.0<1>:f    r7.0<1;1,0>:f                    {Compacted,$4.dst}
        mov (8|M0)               r75.0<1>:f    r8.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r76.0<1>:f    r9.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r77.0<1>:f    r10.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r80.0<1>:f    r11.0<1;1,0>:f                   {Compacted,$5.dst}
        mov (8|M0)               r81.0<1>:f    r12.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r82.0<1>:f    r13.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r83.0<1>:f    r14.0<1;1,0>:f                   {Compacted}
(f1.1)  goto (8|M0)                          L1944                  L1944                
L1312:
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
        mul (8|M0)               r15.0<1>:f    r74.0<1;1,0>:f    -1.442695e+00:f               {A@3}
        mul (8|M0)               r16.0<1>:f    r75.0<1;1,0>:f    -1.442695e+00:f               {F@7}
        mul (8|M0)               r17.0<1>:f    r76.0<1;1,0>:f    -1.442695e+00:f               {F@7}
        send.ugm (8|M0)          r7       r73     null:0  a0.0        0x22403500           {ExBSO,A@7,$6} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r11      r79     null:0  a0.0        0x22403500           {ExBSO,A@4,$7} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mul (8|M0)               r18.0<1>:f    r77.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r19.0<1>:f    r80.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r20.0<1>:f    r81.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r21.0<1>:f    r82.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r22.0<1>:f    r83.0<1;1,0>:f    -1.442695e+00:f              
        math.exp (8|M0)          r23.0<1>:f    r15.0<1;1,0>:f                   {@7,$8}
        math.exp (8|M0)          r24.0<1>:f    r16.0<1;1,0>:f                   {@7,$9}
        math.exp (8|M0)          r25.0<1>:f    r17.0<1;1,0>:f                   {@6,$10}
        math.exp (8|M0)          r26.0<1>:f    r18.0<1;1,0>:f                   {@5,$11}
        math.exp (8|M0)          r27.0<1>:f    r19.0<1;1,0>:f                   {@4,$12}
        math.exp (8|M0)          r28.0<1>:f    r20.0<1;1,0>:f                   {@3,$13}
        add (8|M0)               r31.0<1>:f    r23.0<1;1,0>:f    1.0:f               {Compacted,$8.dst}
        math.exp (8|M0)          r29.0<1>:f    r21.0<1;1,0>:f                   {@3,$14}
        add (8|M0)               r32.0<1>:f    r24.0<1;1,0>:f    1.0:f               {Compacted,$9.dst}
        math.exp (8|M0)          r30.0<1>:f    r22.0<1;1,0>:f                   {@3,$15}
        add (8|M0)               r33.0<1>:f    r25.0<1;1,0>:f    1.0:f               {Compacted,$10.dst}
        add (8|M0)               r34.0<1>:f    r26.0<1;1,0>:f    1.0:f               {Compacted,$11.dst}
        add (8|M0)               r35.0<1>:f    r27.0<1;1,0>:f    1.0:f               {Compacted,$12.dst}
        add (8|M0)               r36.0<1>:f    r28.0<1;1,0>:f    1.0:f               {Compacted,$13.dst}
        add (8|M0)               r37.0<1>:f    r29.0<1;1,0>:f    1.0:f               {Compacted,$14.dst}
        add (8|M0)               r38.0<1>:f    r30.0<1;1,0>:f    1.0:f               {Compacted,$15.dst}
        math.inv (8|M0)          r39.0<1>:f    r31.0<1;1,0>:f                   {@7,$0}
        math.inv (8|M0)          r40.0<1>:f    r32.0<1;1,0>:f                   {@7,$1}
        math.inv (8|M0)          r41.0<1>:f    r33.0<1;1,0>:f                   {@6,$2}
        math.inv (8|M0)          r42.0<1>:f    r34.0<1;1,0>:f                   {@5,$3}
        math.inv (8|M0)          r43.0<1>:f    r35.0<1;1,0>:f                   {@4,$4}
        math.inv (8|M0)          r44.0<1>:f    r36.0<1;1,0>:f                   {@3,$5}
        mul (8|M0)               r47.0<1>:f    r74.0<1;1,0>:f    r39.0<1;1,0>:f   {Compacted,$0.dst}
        math.inv (8|M0)          r45.0<1>:f    r37.0<1;1,0>:f                   {@3,$8}
        mul (8|M0)               r48.0<1>:f    r75.0<1;1,0>:f    r40.0<1;1,0>:f   {Compacted,$1.dst}
        math.inv (8|M0)          r46.0<1>:f    r38.0<1;1,0>:f                   {@3,$9}
        mul (8|M0)               acc2.0<1>:f   r76.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted,$2.dst}
        mul (8|M0)               acc3.0<1>:f   r77.0<1;1,0>:f    r42.0<1;1,0>:f   {Compacted,$3.dst}
        mul (8|M0)               acc0.0<1>:f   r80.0<1;1,0>:f    r43.0<1;1,0>:f   {Compacted,$4.dst}
        mul (8|M0)               acc1.0<1>:f   r81.0<1;1,0>:f    r44.0<1;1,0>:f   {Compacted,$5.dst}
        mul (8|M0)               r53.0<1>:f    r82.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted,$8.dst}
        mul (8|M0)               r54.0<1>:f    r83.0<1;1,0>:f    r46.0<1;1,0>:f   {Compacted,$9.dst}
        sync.nop                             null                             {Compacted,$6.dst}
        mul (8|M0)               r74.0<1>:f    r47.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,F@7}
        mul (8|M0)               r75.0<1>:f    r48.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted,F@7}
        mul (8|M0)               r76.0<1>:f    acc2.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted}
        mul (8|M0)               r77.0<1>:f    acc3.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r80.0<1>:f    acc0.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,$7.dst}
        mul (8|M0)               r81.0<1>:f    acc1.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r82.0<1>:f    r53.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               r83.0<1>:f    r54.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted,F@7}
L1944:
        join (8|M0)                          L3560                                
L1960:
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r74.0<1;1,0>:f  (abs)r75.0<1;1,0>:f {Compacted,F@7}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r76.0<1;1,0>:f  (abs)r77.0<1;1,0>:f {Compacted,F@6}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r71.0<1;1,0>:ud   r5.4<0;1,0>:ud  
(W)     mov (8|M0)               r8.0<1>:ud    0xFF800000:ud                             
        sel (8|M0)    (ge)f0.0   r8.0<1>:f     acc0.0<1;1,0>:f   acc1.0<1;1,0>:f  {I@1}
(W)     mov (8|M0)               r13.0<1>:ud   0xFF800000:ud                              {F@5}
(W)     mov (4|M0)               r9.0<1>:ud    r8.4<1;1,0>:ud                   {F@1}
(~f1.1) mov (8|M0)               r80.0<1>:ud   0x0:ud                             
(~f1.1) mov (8|M0)               r81.0<1>:ud   0x0:ud                             
(~f1.1) mov (8|M0)               r82.0<1>:ud   0x0:ud                             
(~f1.1) mov (8|M0)               r83.0<1>:ud   0x0:ud                             
(W)     sel (4|M0)    (ge)f0.0   r10.0<1>:f    r8.0<1;1,0>:f     r9.0<1;1,0>:f    {I@5}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r80.0<1;1,0>:f  (abs)r81.0<1;1,0>:f {Compacted,A@3}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r82.0<1;1,0>:f  (abs)r83.0<1;1,0>:f {Compacted,A@1}
(W)     mov (2|M0)               r11.0<1>:ud   r10.2<1;1,0>:ud                  {F@3}
        sel (8|M0)    (ge)f0.0   r13.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
(W)     sel (2|M0)    (ge)f0.0   r12.0<1>:f    r10.0<1;1,0>:f    r11.0<1;1,0>:f   {I@1}
(W)     mov (4|M0)               r14.0<1>:ud   r13.4<1;1,0>:ud                  {F@2}
(W)     sel (1|M0)    (ge)f0.0   r84.0<1>:f    r12.0<0;1,0>:f    r12.1<0;1,0>:f   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r15.0<1>:f    r13.0<1;1,0>:f    r14.0<1;1,0>:f   {I@1}
(W)     math.inv (1|M0)          r18.0<1>:f    r84.0<0;1,0>:f                   {@2,$10}
(W)     cmp (1|M0)    (gt)f1.0   null<1>:f     r84.0<0;1,0>:f    0.0:f              
(W)     mov (2|M0)               r16.0<1>:ud   r15.2<1;1,0>:ud                  {F@2}
        or (8|M0)                r22.0<1>:d    r72.0<1;1,0>:d    r78.0<1;1,0>:d   {Compacted}
(W)     mul (1|M0)               r19.0<1>:f    r18.0<0;1,0>:f    32767.0:f               {$10.dst}
(W)     sel (2|M0)    (ge)f0.0   r17.0<1>:f    r15.0<1;1,0>:f    r16.0<1;1,0>:f   {I@2}
(W&f1.0) sel (1|M0)              r84.2<1>:f    r19.0<0;1,0>:f    0.0:f               {F@2}
(W)     sel (1|M0)    (ge)f0.0   r84.1<1>:f    r17.0<0;1,0>:f    r17.1<0;1,0>:f   {F@2}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r22.0<1;1,0>:ud   r5.4<0;1,0>:ud   {A@1}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.inv (1|M0)          r20.0<1>:f    r84.1<0;1,0>:f                   {$11}
(W)     cmp (1|M0)    (gt)f0.1   null<1>:f     r84.1<0;1,0>:f    0.0:f              
(f1.0)  cmp (8|M0)    (lt)f1.0   null<1>:uw    r68.0<1;1,0>:uw   0x2:uw             
(W)     mul (1|M0)               r21.0<1>:f    r20.0<0;1,0>:f    32767.0:f               {$11.dst}
(W&f0.1) sel (1|M0)              r84.3<1>:f    r21.0<0;1,0>:f    0.0:f               {F@1}
(~f1.0) goto (8|M0)                          L2616                  L2616                
L2488:
        cmp (8|M0)    (eq)f0.0   null<1>:w     r68.0<1;1,0>:w    0:w              
(W)     mul (8|M0)               acc0.0<1>:d   r70.0<1;1,0>:d    r5.8<0;1,0>:uw   {Compacted}
        mach (8|M0)              r4.0<1>:d     r70.0<1;1,0>:d    r5.4<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(f0.0)  sel (8|M0)               acc0.0<1>:f   r84.0<0;1,0>:f    r84.1<0;1,0>:f   {A@2}
        add3 (8|M0)              acc2.0<1>:d   r4.0<1;0>:d       r72.0<1;0>:d      r78.0<1>:d      
        mul (8|M0)               r2.0<1>:f     acc0.0<1;1,0>:f   3.051851e-05:f              
        shl (8|M0)               r7.0<1>:d     acc2.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r7      r2:1    a0.0        0x22000504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L2616:
        join (8|M0)                          L3560                                
L2632:
(W)     shr (1|M0)               r29.0<1>:ud   r68.6<0;1,0>:ud   3:w              
        mul (8|M0)               r4.0<1>:f     r76.0<1;1,0>:f    r84.2<0;1,0>:f   {Compacted}
        mul (8|M0)               r7.0<1>:f     r77.0<1;1,0>:f    r84.2<0;1,0>:f   {Compacted,$12.src}
        mul (8|M0)               r18.0<1>:f    r82.0<1;1,0>:f    r84.3<0;1,0>:f   {Compacted}
        mul (8|M0)               r19.0<1>:f    r83.0<1;1,0>:f    r84.3<0;1,0>:f   {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r5.4<0;1,0>:d     r68.8<0;1,0>:uw 
(W)     mach (1|M0)              r28.0<1>:d    r5.4<0;1,0>:d     r68.4<0;1,0>:d  
(W)     mul (1|M0)               acc0.0<1>:d   r29.0<0;1,0>:d    r68.8<0;1,0>:uw  {Compacted,I@3}
        mul (8|M0)               acc2.0<1>:f   r74.0<1;1,0>:f    r84.2<0;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r75.0<1;1,0>:f    r84.2<0;1,0>:f   {Compacted}
        mul (8|M0)               r16.0<1>:f    r80.0<1;1,0>:f    r84.3<0;1,0>:f   {Compacted}
        mul (8|M0)               r17.0<1>:f    r81.0<1;1,0>:f    r84.3<0;1,0>:f   {Compacted}
        rnde (8|M0)              r12.0<1>:f    r4.0<1;1,0>:f                    {Compacted,F@7}
        rnde (8|M0)              r14.0<1>:f    r7.0<1;1,0>:f                    {Compacted,F@7}
        rnde (8|M0)              r24.0<1>:f    r18.0<1;1,0>:f                   {Compacted,F@7}
        rnde (8|M0)              r26.0<1>:f    r19.0<1;1,0>:f                   {Compacted,F@7}
(W)     mach (1|M0)              r30.0<1>:d    r29.0<0;1,0>:d    r68.4<0;1,0>:d   {Compacted}
(W)     shl (1|M0)               r35.0<1>:d    r68.5<0;1,0>:d    4:w               {Compacted}
        rnde (8|M0)              r8.0<1>:f     acc2.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r10.0<1>:f    acc3.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r20.0<1>:f    r16.0<1;1,0>:f                   {Compacted,F@7}
        rnde (8|M0)              r22.0<1>:f    r17.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r13.0<1>:d    r12.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r15.0<1>:d    r14.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r25.0<1>:d    r24.0<1;1,0>:f                   {Compacted,F@6}
        mov (8|M0)               r27.0<1>:d    r26.0<1;1,0>:f                   {Compacted,F@5}
(W)     add (1|M0)               r31.0<1>:d    r30.0<0;1,0>:d    r68.7<0;1,0>:d   {Compacted,I@6}
(W)     and (1|M0)               r36.0<1>:d    r35.0<0;1,0>:d    48:w               {Compacted,I@6}
        mov (8|M0)               r9.0<1>:d     r8.0<1;1,0>:f                    {Compacted,F@4}
        mov (8|M0)               r11.0<1>:d    r10.0<1;1,0>:f                   {Compacted,F@3}
        mov (8|M0)               r21.0<1>:d    r20.0<1;1,0>:f                   {Compacted,F@2}
        mov (8|M0)               r23.0<1>:d    r22.0<1;1,0>:f                   {Compacted,F@1}
        shr (8|M0)               r41.0<1>:ud   r13.0<1;1,0>:ud   8:w               {I@7}
        shr (8|M0)               r42.0<1>:ud   r15.0<1;1,0>:ud   8:w               {I@7}
        shr (8|M0)               r48.0<1>:ud   r25.0<1;1,0>:ud   8:w               {I@7}
        shr (8|M0)               r49.0<1>:ud   r27.0<1;1,0>:ud   8:w               {I@7}
(W)     shl (1|M0)               r34.0<1>:d    r31.0<0;1,0>:d    7:w               {Compacted,I@7}
        mov (8|M0)               r58.0<4>:b    r13.0<1;1,0>:d                  
        mov (8|M0)               r59.0<4>:b    r15.0<1;1,0>:d                  
        mov (8|M0)               r61.0<4>:b    r25.0<1;1,0>:d                  
        mov (8|M0)               r62.0<4>:b    r27.0<1;1,0>:d                  
        shr (8|M0)               r39.0<1>:ud   r9.0<1;1,0>:ud    8:w              
        shr (8|M0)               r40.0<1>:ud   r11.0<1;1,0>:ud   8:w              
        shr (8|M0)               r46.0<1>:ud   r21.0<1;1,0>:ud   8:w              
        shr (8|M0)               r47.0<1>:ud   r23.0<1;1,0>:ud   8:w              
        mov (8|M0)               r44.0<4>:b    r41.0<1;1,0>:d                  
        mov (8|M0)               r45.0<4>:b    r42.0<1;1,0>:d                  
        mov (8|M0)               r51.0<4>:b    r48.0<1;1,0>:d                  
        mov (8|M0)               r52.0<4>:b    r49.0<1;1,0>:d                  
(W)     add3 (1|M0)              r37.0<1>:d    r28.0<0;0>:d      r34.0<0;0>:d      r36.0<0>:d      
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
        mov (8|M0)               r57.0<4>:b    r9.0<1;1,0>:d                   
        mov (8|M0)               r60.0<4>:b    r21.0<1;1,0>:d                  
        mov (8|M0)               r43.0<4>:b    r39.0<1;1,0>:d                  
        mov (8|M0)               r50.0<4>:b    r46.0<1;1,0>:d                   {I@7}
(W)     shl (1|M0)               r38.0<1>:d    r37.0<0;1,0>:d    2:w               {Compacted,I@6}
        mov (8|M0)               r57.1<4>:b    r11.0<1;1,0>:d                  
        mov (8|M0)               r60.1<4>:b    r23.0<1;1,0>:d                  
        mov (8|M0)               r43.1<4>:b    r40.0<1;1,0>:d                  
        mov (8|M0)               r50.1<4>:b    r47.0<1;1,0>:d                  
        mov (8|M0)               r57.2<4>:b    r58.0<4;1,0>:b                  
        mov (8|M0)               r60.2<4>:b    r61.0<4;1,0>:b                  
        mov (8|M0)               r43.2<4>:b    r44.0<4;1,0>:b                  
        mov (8|M0)               r50.2<4>:b    r51.0<4;1,0>:b                  
        mov (8|M0)               r57.3<4>:b    r59.0<4;1,0>:b                  
        mov (8|M0)               r60.3<4>:b    r62.0<4;1,0>:b                  
        mov (8|M0)               r43.3<4>:b    r45.0<4;1,0>:b                  
        mov (8|M0)               r50.3<4>:b    r52.0<4;1,0>:b                  
(W)     mov (1|M0)               r55.0<1>:f    r38.0<0;1,0>:f                   {Compacted}
(W)     add (1|M0)               r56.0<1>:d    r38.0<0;1,0>:d    256:w               {Compacted}
        mov (8|M0)               r63.0<1>:f    r57.0<1;1,0>:f                   {Compacted,A@5}
        mov (8|M0)               r64.0<1>:f    r60.0<1;1,0>:f                   {Compacted,I@4}
        mov (8|M0)               r53.0<1>:f    r43.0<1;1,0>:f                   {Compacted,I@3}
        mov (8|M0)               r54.0<1>:f    r50.0<1;1,0>:f                   {Compacted,I@2}
(W)     send.ugm (1|M0)          null     r55     r53:2   a0.0        0x2200C704           {ExBSO,A@1,$13} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r56     r63:2   a0.0        0x2200C704           {ExBSO,$14} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
L3560:
        join (8|M0)                          L3576                                
L3576:
(W)     mov (8|M0)               r127.0<1>:f   r65.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L3600:
(W)     mov (16|M0)              null<1>:ud    0x691C3D18:ud                             
(W)     mov (16|M0)              null<1>:ud    0x9AF0B87B:ud                             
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
