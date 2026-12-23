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
(W)     mov (8|M0)               r21.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.0<1>:d     r21.1<0;1,0>:d    7:w               {Compacted,A@1}
        mov (8|M0)               r3.0<1>:d     r1.0<1;1,0>:uw                   {$1.dst}
(W)     shr (1|M0)               r24.4<1>:ud   r5.5<0;1,0>:ud    5:w               {$2.dst}
(W)     shr (1|M0)               r2.1<1>:ud    r21.1<0;1,0>:ud   25:w              
        addc (8|M0)              r7.0<1>:ud    r2.0<0;1,0>:ud    r3.0<1;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r24.4<0;1,0>:d    0:w               {I@3}
        add (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud  r2.1<0;1,0>:ud   {I@3}
        addc (8|M0)              r22.0<1>:ud   r7.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     mov (8|M0)               r24.0<1>:w    0x76543210:v                              
        add (8|M0)               r23.0<1>:ud   acc0.0<1;1,0>:ud  r8.0<1;1,0>:ud   {I@3}
(f0.1)  goto (8|M0)                          L856                  L856                
L456:
        shl (8|M0)               r2.0<1>:d     r23.0<1;1,0>:d    29:w               {Compacted,I@2}
        shr (8|M0)               r3.0<1>:ud    r22.0<1;1,0>:ud   3:w              
        or (8|M0)                r4.0<1>:d     r3.0<1;1,0>:d     r2.0<1;1,0>:d    {Compacted,I@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r5.0<1>:f     r24.4<0;1,0>:ud                  {Compacted,A@1}
(W)     mov (1|M0)               r6.3<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r8.0<1>:f     r5.0<0;1,0>:f                    {@2,$3}
        mov (8|M0)               r7.0<1>:f     r4.0<1;1,0>:ud                   {Compacted,I@2}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mad (1|M0)               r9.0<1>:f     r8.0<0;0>:f       r6.3<0;0>:f       r8.0<0>:f        {Compacted,F@2}
(W)     mov (1|M0)               r5.1<1>:ud    r5.0<0;1,0>:f                   
        mov (8|M0)               r11.0<1>:ud   r7.0<1;1,0>:f                    {F@2}
        mul (8|M0)               r10.0<1>:f    r7.0<1;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r6.2<1>:d     r24.4<0;1,0>:d    -r5.1<0;1,0>:d   {I@2}
        add (8|M0)               r11.0<1>:d    r4.0<1;1,0>:d     -r11.0<1;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r2.0<1>:ud    r10.0<1;1,0>:f                   {F@1}
(W)     mov (1|M0)               r9.1<1>:f     r6.2<0;1,0>:ud                   {I@3}
        mov (8|M0)               r3.0<1>:f     r11.0<1;1,0>:ud                  {Compacted,I@2}
        mov (8|M0)               r14.0<1>:f    r2.0<1;1,0>:ud                   {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       r14.0<1;0>:f      -r5.0<0>:f       {Compacted,F@1}
        mad (8|M0)               acc1.0<1>:f   r3.0<1;0>:f       r14.0<1;0>:f      -r9.1<0>:f       {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r16.0<1>:f    r9.0<0;1,0>:f     acc0.0<1;1,0>:f 
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        mov (8|M0)               r8.0<1>:ud    r16.0<1;1,0>:f                   {A@1}
        add (8|M0)               r18.0<1>:d    r8.0<1;1,0>:d     r2.0<1;1,0>:d    {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r18.0<1;1,0>:d    r24.8<0;1,0>:uw  {Compacted,I@1}
        mach (8|M0)              r18.0<1>:d    r18.0<1;1,0>:d    r24.4<0;1,0>:d   {Compacted}
        add (8|M0)               r10.0<1>:d    r4.0<1;1,0>:d     -r18.0<1;1,0>:d  {Compacted,I@1}
        cmp (8|M0)    (ge)f1.1   r20.0<1>:ud   r10.0<1;1,0>:ud   r24.4<0;1,0>:ud  {I@1}
        add3 (8|M0)              r25.0<1>:d    r8.0<1;0>:d       r2.0<1;0>:d       -r20.0<1>:d      {I@1}
        and (8|M0)               r20.0<1>:d    r24.4<0;1,0>:d    r20.0<1;1,0>:d   {Compacted}
        add3 (8|M0)              r26.0<1>:d    r4.0<1;0>:d       -r18.0<1;0>:d     -r20.0<1>:d      {I@1}
        goto (8|M0)                          L856                  L904                
L856:
        join (8|M0)                          L904                                
L872:
        mov (8|M0)               r26.0<1>:d    -1:w                              
        mov (8|M0)               r25.0<1>:d    -1:w                              
L904:
        join (8|M0)                          L920                                
L920:
        shl (8|M0)               r27.0<1>:d    r25.0<1;1,0>:d    2:w               {Compacted,I@2}
(W)     mov (1|M0)               r24.5<1>:d    r25.0<0;1,0>:d                  
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r27.0<1;1,0>:ud   r5.4<0;1,0>:ud   {I@2}
(W)     mov (1|M0)               r24.7<1>:d    r26.0<0;1,0>:d                  
(W)     mov (1|M0)               r24.6<1>:d    r27.0<0;1,0>:d                  
(~f0.0) goto (8|M0)                          L6152                  L6152                
L1008:
(W)     add (1|M0)               r28.0<1>:d    r5.4<0;1,0>:d     -1:w               {Compacted}
        mov (8|M0)               r34.0<1>:d    r24.0<1;1,0>:uw                 
        sel (8|M0)    (lt)f0.0   r2.0<1>:ud    r27.0<1;1,0>:ud   r28.0<0;1,0>:ud  {Compacted,I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     r24.8<0;1,0>:uw  {Compacted,I@2}
        mach (8|M0)              r2.0<1>:d     r2.0<1;1,0>:d     r24.4<0;1,0>:d   {Compacted}
(W)     and (1|M0)               r3.0<1>:d     r5.6<0;1,0>:d     2:w               {Compacted}
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     r26.0<1;1,0>:d   {Compacted,I@2}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r3.0<0;1,0>:d     0:w               {I@2}
        shl (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     3:w               {Compacted,I@2}
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     r34.0<1;1,0>:d   {Compacted,I@1}
        shl (8|M0)               r29.0<1>:d    r2.0<1;1,0>:d     4:w               {Compacted,I@1}
        send.ugm (8|M0)          r7       r29     null:0  a0.0        0x22403500           {ExBSO,A@1,$4} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mov (8|M0)               r30.0<1>:f    r7.0<1;1,0>:f                    {Compacted,$4.dst}
        mov (8|M0)               r31.0<1>:f    r8.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r32.0<1>:f    r9.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r33.0<1>:f    r10.0<1;1,0>:f                   {Compacted}
(f0.0)  goto (8|M0)                          L1512                  L1512                
L1192:
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r30.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r3.0<1>:f     r31.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r4.0<1>:f     r32.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        send.ugm (8|M0)          r12      r29     null:0  a0.0        0x22403500           {ExBSO,$5} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mul (8|M0)               r7.0<1>:f     r33.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        math.exp (8|M0)          r8.0<1>:f     r2.0<1;1,0>:f                    {@4,$6}
        math.exp (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {@3,$7}
        add (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     1.0:f               {Compacted,$6.dst}
        math.exp (8|M0)          r10.0<1>:f    r4.0<1;1,0>:f                    {@3,$8}
        add (8|M0)               r9.0<1>:f     r9.0<1;1,0>:f     1.0:f               {Compacted,$7.dst}
        math.exp (8|M0)          r11.0<1>:f    r7.0<1;1,0>:f                    {@3,$9}
        add (8|M0)               r10.0<1>:f    r10.0<1;1,0>:f    1.0:f               {Compacted,$8.dst}
        add (8|M0)               r11.0<1>:f    r11.0<1;1,0>:f    1.0:f               {Compacted,$9.dst}
        math.inv (8|M0)          r8.0<1>:f     r8.0<1;1,0>:f                    {@4,$10}
        math.inv (8|M0)          r9.0<1>:f     r9.0<1;1,0>:f                    {@3,$11}
        mul (8|M0)               acc0.0<1>:f   r30.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted,$10.dst}
        math.inv (8|M0)          r10.0<1>:f    r10.0<1;1,0>:f                   {@3,$12}
        mul (8|M0)               acc1.0<1>:f   r31.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,$11.dst}
        math.inv (8|M0)          r11.0<1>:f    r11.0<1;1,0>:f                   {@3,$13}
        mul (8|M0)               acc2.0<1>:f   r32.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,$12.dst}
        mul (8|M0)               acc3.0<1>:f   r33.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted,$13.dst}
        mul (8|M0)               r30.0<1>:f    acc0.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,$5.dst}
        mul (8|M0)               r31.0<1>:f    acc1.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r32.0<1>:f    acc2.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r33.0<1>:f    acc3.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted}
L1512:
        join (8|M0)                          L6152                                
L1528:
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r30.0<1;1,0>:f  (abs)r31.0<1;1,0>:f {Compacted,F@3}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r32.0<1;1,0>:f  (abs)r33.0<1;1,0>:f {Compacted,F@2}
(W)     mov (8|M0)               r4.0<1>:ud    0xFF800000:ud                             
        sel (8|M0)    (ge)f0.0   r4.0<1>:f     acc0.0<1;1,0>:f   acc1.0<1;1,0>:f  {I@1}
(W)     mov (4|M0)               r5.0<1>:ud    r4.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r7.0<1>:f     r4.0<1;1,0>:f     r5.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r8.0<1>:ud    r7.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r9.0<1>:f     r7.0<1;1,0>:f     r8.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r28.1<1>:f    r9.0<0;1,0>:f     r9.1<0;1,0>:f    {F@1}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:f     r28.1<0;1,0>:f    0.0:f               {F@1}
(~f1.1) goto (8|M0)                          L1736                  L1736                
L1688:
(W)     math.inv (1|M0)          r2.0<1>:f     r28.1<0;1,0>:f                   {$14}
(W)     mul (1|M0)               r28.2<1>:f    r2.0<0;1,0>:f     32767.0:f               {$14.dst}
        goto (8|M0)                          L1736                  L1760                
L1736:
        join (8|M0)                          L1760                                
L1752:
(W)     mov (1|M0)               r28.2<1>:f    0.0:f                               {Compacted}
L1760:
        join (8|M0)                          L6152                                
L1776:
        mul (8|M0)               acc0.0<1>:f   r32.0<1;1,0>:f    r28.2<0;1,0>:f   {Compacted,F@1}
        mul (8|M0)               acc1.0<1>:f   r30.0<1;1,0>:f    r28.2<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r31.0<1;1,0>:f    r28.2<0;1,0>:f   {Compacted}
        rnde (8|M0)              r12.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r8.0<1>:f     acc1.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r10.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r13.0<1>:d    r12.0<1;1,0>:f                   {Compacted,F@3}
        mov (8|M0)               r9.0<1>:d     r8.0<1;1,0>:f                    {Compacted,F@2}
        mov (8|M0)               r11.0<1>:d    r10.0<1;1,0>:f                   {Compacted,F@1}
        shr (8|M0)               r18.0<1>:ud   r13.0<1;1,0>:ud   8:w               {I@3}
        add (8|M0)               r43.0<1>:d    r27.0<1;1,0>:d    1:w               {Compacted}
        shr (8|M0)               r16.0<1>:ud   r9.0<1;1,0>:ud    8:w               {I@4}
        shr (8|M0)               r17.0<1>:ud   r11.0<1;1,0>:ud   8:w               {I@4}
        mov (8|M0)               r3.0<4>:b     r18.0<1;1,0>:d                   {I@4}
        mov (8|M0)               r2.0<4>:b     r16.0<1;1,0>:d                   {I@3}
        mov (8|M0)               r2.1<4>:b     r17.0<1;1,0>:d                   {I@3}
        mov (8|M0)               r2.2<4>:b     r3.0<4;1,0>:b                    {I@3}
        sel (8|M0)    (lt)f0.0   r3.0<1>:ud    r43.0<1;1,0>:ud   r28.0<0;1,0>:ud  {Compacted}
        mul (8|M0)               r7.0<1>:f     r33.0<1;1,0>:f    r28.2<0;1,0>:f   {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     r24.8<0;1,0>:uw  {Compacted,I@1}
        mach (8|M0)              r3.0<1>:d     r3.0<1;1,0>:d     r24.4<0;1,0>:d   {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     r26.0<1;1,0>:d   {Compacted,I@2}
        rnde (8|M0)              r14.0<1>:f    r7.0<1;1,0>:f                    {Compacted,F@1}
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     3:w               {Compacted,I@1}
        mov (8|M0)               r8.0<4>:b     r13.0<1;1,0>:d                  
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     r34.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r7.0<4>:b     r9.0<1;1,0>:d                    {F@1}
        shl (8|M0)               r44.0<1>:d    r3.0<1;1,0>:d     4:w               {Compacted,I@2}
        mov (8|M0)               r15.0<1>:d    r14.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r7.1<4>:b     r11.0<1;1,0>:d                  
        send.ugm (8|M0)          r11      r44     null:0  a0.0        0x22403500           {ExBSO,A@1,$15} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        shr (8|M0)               r19.0<1>:ud   r15.0<1;1,0>:ud   8:w              
        mov (8|M0)               r10.0<4>:b    r15.0<1;1,0>:d                  
        mov (8|M0)               r4.0<4>:b     r19.0<1;1,0>:d                   {I@2}
        mov (8|M0)               r7.2<4>:b     r8.0<4;1,0>:b                   
        mov (8|M0)               r2.3<4>:b     r4.0<4;1,0>:b                    {I@2}
        mov (8|M0)               r7.3<4>:b     r10.0<4;1,0>:b                  
        mov (8|M0)               r35.0<1>:f    r2.0<1;1,0>:f                    {Compacted,I@2}
        mov (8|M0)               r39.0<1>:f    r7.0<1;1,0>:f                    {Compacted,I@1}
        mov (8|M0)               r45.0<1>:f    r11.0<1;1,0>:f                   {Compacted,$15.dst}
        mov (8|M0)               r46.0<1>:f    r12.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r47.0<1>:f    r13.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r48.0<1>:f    r14.0<1;1,0>:f                   {Compacted}
(f0.0)  goto (8|M0)                          L2608                  L2608                
L2288:
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r45.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r3.0<1>:f     r46.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r4.0<1>:f     r47.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        send.ugm (8|M0)          r12      r44     null:0  a0.0        0x22403500           {ExBSO,A@4,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mul (8|M0)               r7.0<1>:f     r48.0<1;1,0>:f    -1.442695e+00:f              
        math.exp (8|M0)          r8.0<1>:f     r2.0<1;1,0>:f                    {@4,$1}
        math.exp (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {@3,$2}
        add (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     1.0:f               {Compacted,$1.dst}
        math.exp (8|M0)          r10.0<1>:f    r4.0<1;1,0>:f                    {@3,$3}
        add (8|M0)               r9.0<1>:f     r9.0<1;1,0>:f     1.0:f               {Compacted,$2.dst}
        math.exp (8|M0)          r11.0<1>:f    r7.0<1;1,0>:f                    {@3,$4}
        add (8|M0)               r10.0<1>:f    r10.0<1;1,0>:f    1.0:f               {Compacted,$3.dst}
        add (8|M0)               r11.0<1>:f    r11.0<1;1,0>:f    1.0:f               {Compacted,$4.dst}
        math.inv (8|M0)          r8.0<1>:f     r8.0<1;1,0>:f                    {@4,$5}
        math.inv (8|M0)          r9.0<1>:f     r9.0<1;1,0>:f                    {@3,$6}
        mul (8|M0)               acc0.0<1>:f   r45.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted,$5.dst}
        math.inv (8|M0)          r10.0<1>:f    r10.0<1;1,0>:f                   {@3,$7}
        mul (8|M0)               acc1.0<1>:f   r46.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,$6.dst}
        math.inv (8|M0)          r11.0<1>:f    r11.0<1;1,0>:f                   {@3,$8}
        mul (8|M0)               acc2.0<1>:f   r47.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,$7.dst}
        mul (8|M0)               acc3.0<1>:f   r48.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted,$8.dst}
        mul (8|M0)               r45.0<1>:f    acc0.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,$0.dst}
        mul (8|M0)               r46.0<1>:f    acc1.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r47.0<1>:f    acc2.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r48.0<1>:f    acc3.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted}
L2608:
        join (8|M0)                          L6152                                
L2624:
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r43.0<1;1,0>:ud   r5.4<0;1,0>:ud  
(W)     mov (8|M0)               r4.0<1>:ud    0xFF800000:ud                             
(f0.1)  sel (8|M0)               r49.0<1>:f    r45.0<1;1,0>:f    0.0:f               {F@4}
(f0.1)  sel (8|M0)               r50.0<1>:f    r46.0<1;1,0>:f    0.0:f               {F@4}
(f0.1)  sel (8|M0)               r51.0<1>:f    r47.0<1;1,0>:f    0.0:f               {F@4}
(f0.1)  sel (8|M0)               r52.0<1>:f    r48.0<1;1,0>:f    0.0:f               {F@4}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r49.0<1;1,0>:f  (abs)r50.0<1;1,0>:f {Compacted,F@3}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r51.0<1;1,0>:f  (abs)r52.0<1;1,0>:f {Compacted,F@2}
        sel (8|M0)    (ge)f0.0   r4.0<1>:f     acc0.0<1;1,0>:f   acc1.0<1;1,0>:f  {I@1}
(W)     mov (4|M0)               r5.0<1>:ud    r4.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r7.0<1>:f     r4.0<1;1,0>:f     r5.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r8.0<1>:ud    r7.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r9.0<1>:f     r7.0<1;1,0>:f     r8.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r28.3<1>:f    r9.0<0;1,0>:f     r9.1<0;1,0>:f    {F@1}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:f     r28.3<0;1,0>:f    0.0:f               {F@1}
(~f1.0) goto (8|M0)                          L2912                  L2912                
L2864:
(W)     math.inv (1|M0)          r2.0<1>:f     r28.3<0;1,0>:f                   {$9}
(W)     mul (1|M0)               r28.4<1>:f    r2.0<0;1,0>:f     32767.0:f               {$9.dst}
        goto (8|M0)                          L2912                  L2936                
L2912:
        join (8|M0)                          L2936                                
L2928:
(W)     mov (1|M0)               r28.4<1>:f    0.0:f                               {Compacted}
L2936:
        join (8|M0)                          L6152                                
L2952:
        mul (8|M0)               acc0.0<1>:f   r51.0<1;1,0>:f    r28.4<0;1,0>:f   {Compacted,F@1}
        mul (8|M0)               acc1.0<1>:f   r49.0<1;1,0>:f    r28.4<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r50.0<1;1,0>:f    r28.4<0;1,0>:f   {Compacted}
        rnde (8|M0)              r12.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r8.0<1>:f     acc1.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r10.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r13.0<1>:d    r12.0<1;1,0>:f                   {Compacted,F@3}
        mov (8|M0)               r9.0<1>:d     r8.0<1;1,0>:f                    {Compacted,F@2}
        mov (8|M0)               r11.0<1>:d    r10.0<1;1,0>:f                   {Compacted,F@1}
        shr (8|M0)               r18.0<1>:ud   r13.0<1;1,0>:ud   8:w               {I@3}
        add (8|M0)               r53.0<1>:d    r27.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r16.0<1>:ud   r9.0<1;1,0>:ud    8:w               {I@4}
        shr (8|M0)               r17.0<1>:ud   r11.0<1;1,0>:ud   8:w               {I@4}
        mov (8|M0)               r3.0<4>:b     r18.0<1;1,0>:d                   {I@4}
        mov (8|M0)               r2.0<4>:b     r16.0<1;1,0>:d                   {I@3}
        mov (8|M0)               r2.1<4>:b     r17.0<1;1,0>:d                   {I@3}
        mov (8|M0)               r2.2<4>:b     r3.0<4;1,0>:b                    {I@3}
        sel (8|M0)    (lt)f0.0   r3.0<1>:ud    r53.0<1;1,0>:ud   r28.0<0;1,0>:ud  {Compacted}
        mul (8|M0)               r7.0<1>:f     r52.0<1;1,0>:f    r28.4<0;1,0>:f   {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     r24.8<0;1,0>:uw  {Compacted,I@1}
        mach (8|M0)              r3.0<1>:d     r3.0<1;1,0>:d     r24.4<0;1,0>:d   {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     r26.0<1;1,0>:d   {Compacted,I@2}
        rnde (8|M0)              r14.0<1>:f    r7.0<1;1,0>:f                    {Compacted,F@1}
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     3:w               {Compacted,I@1}
        mov (8|M0)               r8.0<4>:b     r13.0<1;1,0>:d                  
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     r34.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r7.0<4>:b     r9.0<1;1,0>:d                    {F@1}
        shl (8|M0)               r54.0<1>:d    r3.0<1;1,0>:d     4:w               {Compacted,I@2}
        mov (8|M0)               r15.0<1>:d    r14.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r7.1<4>:b     r11.0<1;1,0>:d                  
        send.ugm (8|M0)          r11      r54     null:0  a0.0        0x22403500           {ExBSO,A@1,$10} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        shr (8|M0)               r19.0<1>:ud   r15.0<1;1,0>:ud   8:w              
        mov (8|M0)               r10.0<4>:b    r15.0<1;1,0>:d                  
        mov (8|M0)               r4.0<4>:b     r19.0<1;1,0>:d                   {I@2}
        mov (8|M0)               r7.2<4>:b     r8.0<4;1,0>:b                   
        mov (8|M0)               r2.3<4>:b     r4.0<4;1,0>:b                    {I@2}
        mov (8|M0)               r7.3<4>:b     r10.0<4;1,0>:b                  
        mov (8|M0)               r36.0<1>:f    r2.0<1;1,0>:f                    {Compacted,I@2}
        mov (8|M0)               r40.0<1>:f    r7.0<1;1,0>:f                    {Compacted,I@1}
        mov (8|M0)               r55.0<1>:f    r11.0<1;1,0>:f                   {Compacted,$10.dst}
        mov (8|M0)               r56.0<1>:f    r12.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r57.0<1>:f    r13.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r58.0<1>:f    r14.0<1;1,0>:f                   {Compacted}
(f0.0)  goto (8|M0)                          L3784                  L3784                
L3464:
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r55.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r3.0<1>:f     r56.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r4.0<1>:f     r57.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        send.ugm (8|M0)          r12      r54     null:0  a0.0        0x22403500           {ExBSO,A@4,$11} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mul (8|M0)               r7.0<1>:f     r58.0<1;1,0>:f    -1.442695e+00:f              
        math.exp (8|M0)          r8.0<1>:f     r2.0<1;1,0>:f                    {@4,$12}
        math.exp (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {@3,$13}
        add (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     1.0:f               {Compacted,$12.dst}
        math.exp (8|M0)          r10.0<1>:f    r4.0<1;1,0>:f                    {@3,$14}
        add (8|M0)               r9.0<1>:f     r9.0<1;1,0>:f     1.0:f               {Compacted,$13.dst}
        math.exp (8|M0)          r11.0<1>:f    r7.0<1;1,0>:f                    {@3,$15}
        add (8|M0)               r10.0<1>:f    r10.0<1;1,0>:f    1.0:f               {Compacted,$14.dst}
        add (8|M0)               r11.0<1>:f    r11.0<1;1,0>:f    1.0:f               {Compacted,$15.dst}
        math.inv (8|M0)          r8.0<1>:f     r8.0<1;1,0>:f                    {@4,$0}
        math.inv (8|M0)          r9.0<1>:f     r9.0<1;1,0>:f                    {@3,$1}
        mul (8|M0)               acc0.0<1>:f   r55.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted,$0.dst}
        math.inv (8|M0)          r10.0<1>:f    r10.0<1;1,0>:f                   {@3,$2}
        mul (8|M0)               acc1.0<1>:f   r56.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,$1.dst}
        math.inv (8|M0)          r11.0<1>:f    r11.0<1;1,0>:f                   {@3,$3}
        mul (8|M0)               acc2.0<1>:f   r57.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,$2.dst}
        mul (8|M0)               acc3.0<1>:f   r58.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted,$3.dst}
        mul (8|M0)               r55.0<1>:f    acc0.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,$11.dst}
        mul (8|M0)               r56.0<1>:f    acc1.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r57.0<1>:f    acc2.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r58.0<1>:f    acc3.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted}
L3784:
        join (8|M0)                          L6152                                
L3800:
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r53.0<1;1,0>:ud   r5.4<0;1,0>:ud  
(W)     mov (8|M0)               r4.0<1>:ud    0xFF800000:ud                             
(f1.1)  sel (8|M0)               r59.0<1>:f    r55.0<1;1,0>:f    0.0:f               {F@4}
(f1.1)  sel (8|M0)               r60.0<1>:f    r56.0<1;1,0>:f    0.0:f               {F@4}
(f1.1)  sel (8|M0)               r61.0<1>:f    r57.0<1;1,0>:f    0.0:f               {F@4}
(f1.1)  sel (8|M0)               r62.0<1>:f    r58.0<1;1,0>:f    0.0:f               {F@4}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r59.0<1;1,0>:f  (abs)r60.0<1;1,0>:f {Compacted,F@3}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r61.0<1;1,0>:f  (abs)r62.0<1;1,0>:f {Compacted,F@2}
        sel (8|M0)    (ge)f0.0   r4.0<1>:f     acc0.0<1;1,0>:f   acc1.0<1;1,0>:f  {I@1}
(W)     mov (4|M0)               r5.0<1>:ud    r4.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r7.0<1>:f     r4.0<1;1,0>:f     r5.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r8.0<1>:ud    r7.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r9.0<1>:f     r7.0<1;1,0>:f     r8.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r28.5<1>:f    r9.0<0;1,0>:f     r9.1<0;1,0>:f    {F@1}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:f     r28.5<0;1,0>:f    0.0:f               {F@1}
(~f0.1) goto (8|M0)                          L4088                  L4088                
L4040:
(W)     math.inv (1|M0)          r2.0<1>:f     r28.5<0;1,0>:f                   {$4}
(W)     mul (1|M0)               r28.6<1>:f    r2.0<0;1,0>:f     32767.0:f               {$4.dst}
        goto (8|M0)                          L4088                  L4112                
L4088:
        join (8|M0)                          L4112                                
L4104:
(W)     mov (1|M0)               r28.6<1>:f    0.0:f                               {Compacted}
L4112:
        join (8|M0)                          L6152                                
L4128:
        mul (8|M0)               acc0.0<1>:f   r61.0<1;1,0>:f    r28.6<0;1,0>:f   {Compacted,F@1}
        mul (8|M0)               acc1.0<1>:f   r59.0<1;1,0>:f    r28.6<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r60.0<1;1,0>:f    r28.6<0;1,0>:f   {Compacted}
        rnde (8|M0)              r12.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r8.0<1>:f     acc1.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r10.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r13.0<1>:d    r12.0<1;1,0>:f                   {Compacted,F@3}
        mov (8|M0)               r9.0<1>:d     r8.0<1;1,0>:f                    {Compacted,F@2}
        mov (8|M0)               r11.0<1>:d    r10.0<1;1,0>:f                   {Compacted,F@1}
        shr (8|M0)               r18.0<1>:ud   r13.0<1;1,0>:ud   8:w               {I@3}
        add (8|M0)               r63.0<1>:d    r27.0<1;1,0>:d    3:w               {Compacted}
        shr (8|M0)               r16.0<1>:ud   r9.0<1;1,0>:ud    8:w               {I@4}
        shr (8|M0)               r17.0<1>:ud   r11.0<1;1,0>:ud   8:w               {I@4}
        mov (8|M0)               r3.0<4>:b     r18.0<1;1,0>:d                   {I@4}
        mov (8|M0)               r2.0<4>:b     r16.0<1;1,0>:d                   {I@3}
        mov (8|M0)               r2.1<4>:b     r17.0<1;1,0>:d                   {I@3}
        mov (8|M0)               r2.2<4>:b     r3.0<4;1,0>:b                    {I@3}
        sel (8|M0)    (lt)f0.0   r3.0<1>:ud    r63.0<1;1,0>:ud   r28.0<0;1,0>:ud  {Compacted}
        mul (8|M0)               r7.0<1>:f     r62.0<1;1,0>:f    r28.6<0;1,0>:f   {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     r24.8<0;1,0>:uw  {Compacted,I@1}
        mach (8|M0)              r3.0<1>:d     r3.0<1;1,0>:d     r24.4<0;1,0>:d   {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     r26.0<1;1,0>:d   {Compacted,I@2}
        rnde (8|M0)              r14.0<1>:f    r7.0<1;1,0>:f                    {Compacted,F@1}
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     3:w               {Compacted,I@1}
        mov (8|M0)               r8.0<4>:b     r13.0<1;1,0>:d                  
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     r34.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r7.0<4>:b     r9.0<1;1,0>:d                    {F@1}
        shl (8|M0)               r64.0<1>:d    r3.0<1;1,0>:d     4:w               {Compacted,I@2}
        mov (8|M0)               r15.0<1>:d    r14.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r7.1<4>:b     r11.0<1;1,0>:d                  
        send.ugm (8|M0)          r11      r64     null:0  a0.0        0x22403500           {ExBSO,A@1,$5} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        shr (8|M0)               r19.0<1>:ud   r15.0<1;1,0>:ud   8:w              
        mov (8|M0)               r10.0<4>:b    r15.0<1;1,0>:d                  
        mov (8|M0)               r4.0<4>:b     r19.0<1;1,0>:d                   {I@2}
        mov (8|M0)               r7.2<4>:b     r8.0<4;1,0>:b                   
        mov (8|M0)               r2.3<4>:b     r4.0<4;1,0>:b                    {I@2}
        mov (8|M0)               r7.3<4>:b     r10.0<4;1,0>:b                  
        mov (8|M0)               r37.0<1>:f    r2.0<1;1,0>:f                    {Compacted,I@2}
        mov (8|M0)               r41.0<1>:f    r7.0<1;1,0>:f                    {Compacted,I@1}
        mov (8|M0)               r65.0<1>:f    r11.0<1;1,0>:f                   {Compacted,$5.dst}
        mov (8|M0)               r66.0<1>:f    r12.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r67.0<1>:f    r13.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r68.0<1>:f    r14.0<1;1,0>:f                   {Compacted}
(f0.0)  goto (8|M0)                          L4960                  L4960                
L4640:
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r65.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r3.0<1>:f     r66.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r4.0<1>:f     r67.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        send.ugm (8|M0)          r12      r64     null:0  a0.0        0x22403500           {ExBSO,A@4,$6} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mul (8|M0)               r7.0<1>:f     r68.0<1;1,0>:f    -1.442695e+00:f              
        math.exp (8|M0)          r8.0<1>:f     r2.0<1;1,0>:f                    {@4,$7}
        math.exp (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {@3,$8}
        add (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     1.0:f               {Compacted,$7.dst}
        math.exp (8|M0)          r10.0<1>:f    r4.0<1;1,0>:f                    {@3,$9}
        add (8|M0)               r9.0<1>:f     r9.0<1;1,0>:f     1.0:f               {Compacted,$8.dst}
        math.exp (8|M0)          r11.0<1>:f    r7.0<1;1,0>:f                    {@3,$10}
        add (8|M0)               r10.0<1>:f    r10.0<1;1,0>:f    1.0:f               {Compacted,$9.dst}
        add (8|M0)               r11.0<1>:f    r11.0<1;1,0>:f    1.0:f               {Compacted,$10.dst}
        math.inv (8|M0)          r8.0<1>:f     r8.0<1;1,0>:f                    {@4,$11}
        math.inv (8|M0)          r9.0<1>:f     r9.0<1;1,0>:f                    {@3,$12}
        mul (8|M0)               acc0.0<1>:f   r65.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted,$11.dst}
        math.inv (8|M0)          r10.0<1>:f    r10.0<1;1,0>:f                   {@3,$13}
        mul (8|M0)               acc1.0<1>:f   r66.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,$12.dst}
        math.inv (8|M0)          r11.0<1>:f    r11.0<1;1,0>:f                   {@3,$14}
        mul (8|M0)               acc2.0<1>:f   r67.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,$13.dst}
        mul (8|M0)               acc3.0<1>:f   r68.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted,$14.dst}
        mul (8|M0)               r65.0<1>:f    acc0.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,$6.dst}
        mul (8|M0)               r66.0<1>:f    acc1.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r67.0<1>:f    acc2.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r68.0<1>:f    acc3.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted}
L4960:
        join (8|M0)                          L6152                                
L4976:
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r63.0<1;1,0>:ud   r5.4<0;1,0>:ud  
(W)     mov (8|M0)               r4.0<1>:ud    0xFF800000:ud                             
(f1.0)  sel (8|M0)               r69.0<1>:f    r65.0<1;1,0>:f    0.0:f               {F@4}
(f1.0)  sel (8|M0)               r70.0<1>:f    r66.0<1;1,0>:f    0.0:f               {F@4}
(f1.0)  sel (8|M0)               r71.0<1>:f    r67.0<1;1,0>:f    0.0:f               {F@4}
(f1.0)  sel (8|M0)               r72.0<1>:f    r68.0<1;1,0>:f    0.0:f               {F@4}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r69.0<1;1,0>:f  (abs)r70.0<1;1,0>:f {Compacted,F@3}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r71.0<1;1,0>:f  (abs)r72.0<1;1,0>:f {Compacted,F@2}
        sel (8|M0)    (ge)f0.0   r4.0<1>:f     acc0.0<1;1,0>:f   acc1.0<1;1,0>:f  {I@1}
(W)     mov (4|M0)               r5.0<1>:ud    r4.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r7.0<1>:f     r4.0<1;1,0>:f     r5.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r8.0<1>:ud    r7.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r9.0<1>:f     r7.0<1;1,0>:f     r8.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r28.7<1>:f    r9.0<0;1,0>:f     r9.1<0;1,0>:f    {F@1}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:f     r28.7<0;1,0>:f    0.0:f               {F@1}
(~f0.0) goto (8|M0)                          L5264                  L5264                
L5216:
(W)     math.inv (1|M0)          r2.0<1>:f     r28.7<0;1,0>:f                   {$15}
(W)     mul (1|M0)               r73.0<1>:f    r2.0<0;1,0>:f     32767.0:f               {$15.dst}
        goto (8|M0)                          L5264                  L5288                
L5264:
        join (8|M0)                          L5288                                
L5280:
(W)     mov (1|M0)               r73.0<1>:f    0.0:f                               {Compacted}
L5288:
        join (8|M0)                          L6152                                
L5304:
        mul (8|M0)               acc0.0<1>:f   r71.0<1;1,0>:f    r73.0<0;1,0>:f   {Compacted,F@1}
        mul (8|M0)               acc1.0<1>:f   r72.0<1;1,0>:f    r73.0<0;1,0>:f   {Compacted}
        rnde (8|M0)              r12.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        mul (8|M0)               acc0.0<1>:f   r69.0<1;1,0>:f    r73.0<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r70.0<1;1,0>:f    r73.0<0;1,0>:f   {Compacted}
        rnde (8|M0)              r14.0<1>:f    acc1.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r13.0<1>:d    r12.0<1;1,0>:f                   {Compacted,F@4}
        or (8|M0)                r12.0<1>:d    r27.0<1;1,0>:d    r34.0<1;1,0>:d   {Compacted}
        rnde (8|M0)              r8.0<1>:f     acc0.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r10.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r15.0<1>:d    r14.0<1;1,0>:f                   {Compacted,F@3}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r12.0<1;1,0>:ud   r5.4<0;1,0>:ud   {I@2}
        shr (8|M0)               r18.0<1>:ud   r13.0<1;1,0>:ud   8:w              
        mov (8|M0)               r9.0<1>:d     r8.0<1;1,0>:f                    {Compacted,F@2}
        mov (8|M0)               r11.0<1>:d    r10.0<1;1,0>:f                   {Compacted,F@1}
        shr (8|M0)               r19.0<1>:ud   r15.0<1;1,0>:ud   8:w               {I@5}
        mov (8|M0)               r3.0<4>:b     r18.0<1;1,0>:d                   {I@4}
        mov (8|M0)               r8.0<4>:b     r13.0<1;1,0>:d                  
        shr (8|M0)               r16.0<1>:ud   r9.0<1;1,0>:ud    8:w               {I@5}
        mov (8|M0)               r10.0<4>:b    r15.0<1;1,0>:d                  
(f1.0)  cmp (8|M0)    (lt)f1.0   null<1>:uw    r24.0<1;1,0>:uw   0x4:uw             
        shr (8|M0)               r17.0<1>:ud   r11.0<1;1,0>:ud   8:w               {I@7}
        mov (8|M0)               r4.0<4>:b     r19.0<1;1,0>:d                   {I@7}
        mov (8|M0)               r7.0<4>:b     r9.0<1;1,0>:d                   
        mov (8|M0)               r2.0<4>:b     r16.0<1;1,0>:d                   {I@6}
        mov (8|M0)               r7.1<4>:b     r11.0<1;1,0>:d                  
        mov (8|M0)               r2.1<4>:b     r17.0<1;1,0>:d                   {I@5}
        mov (8|M0)               r7.2<4>:b     r8.0<4;1,0>:b                   
        mov (8|M0)               r2.2<4>:b     r3.0<4;1,0>:b                   
        mov (8|M0)               r7.3<4>:b     r10.0<4;1,0>:b                  
        mov (8|M0)               r2.3<4>:b     r4.0<4;1,0>:b                    {I@7}
        mov (8|M0)               r42.0<1>:f    r7.0<1;1,0>:f                    {Compacted,A@2}
        mov (8|M0)               r38.0<1>:f    r2.0<1;1,0>:f                    {Compacted,I@1}
(~f1.0) goto (8|M0)                          L5920                  L5920                
L5728:
        cmp (8|M0)    (eq)f1.1   null<1>:w     r24.0<1;1,0>:w    1:w              
        cmp (8|M0)    (eq)f1.0   null<1>:w     r24.0<1;1,0>:w    2:w              
        cmp (8|M0)    (eq)f0.1   null<1>:w     r24.0<1;1,0>:w    3:w              
(W)     mul (8|M0)               acc0.0<1>:d   r26.0<1;1,0>:d    r5.8<0;1,0>:uw   {Compacted}
        mach (8|M0)              r4.0<1>:d     r26.0<1;1,0>:d    r5.4<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(f1.1)  sel (8|M0)               r2.0<1>:f     r28.3<0;1,0>:f    r28.1<0;1,0>:f  
        add3 (8|M0)              acc0.0<1>:d   r4.0<1;0>:d       r27.0<1;0>:d      r34.0<1>:d       {I@2}
(f1.0)  mov (8|M0)               r2.0<1>:f     r28.5<0;1,0>:f                  
(f0.1)  mov (8|M0)               r2.0<1>:f     r28.7<0;1,0>:f                  
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        mul (8|M0)               r2.0<1>:f     r2.0<1;1,0>:f     3.051851e-05:f               {F@1}
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5920:
        join (8|M0)                          L6152                                
L5936:
(W)     shr (1|M0)               r2.1<1>:ud    r24.6<0;1,0>:ud   3:w               {$0.src}
(W)     mul (1|M0)               acc0.0<1>:d   r5.4<0;1,0>:d     r24.8<0;1,0>:uw 
(W)     mach (1|M0)              r2.0<1>:d     r5.4<0;1,0>:d     r24.4<0;1,0>:d  
(W)     mul (1|M0)               acc0.0<1>:d   r2.1<0;1,0>:d     r24.8<0;1,0>:uw  {I@3}
(W)     mach (1|M0)              r3.0<1>:d     r2.1<0;1,0>:d     r24.4<0;1,0>:d  
(W)     shl (1|M0)               r6.2<1>:d     r24.5<0;1,0>:d    5:w              
(W)     add (1|M0)               r4.0<1>:d     r3.0<0;1,0>:d     r24.7<0;1,0>:d   {Compacted,I@2}
(W)     and (1|M0)               r8.0<1>:d     r6.2<0;1,0>:d     32:w               {Compacted,I@2}
(W)     shl (1|M0)               r6.0<1>:d     r4.0<0;1,0>:d     7:w               {Compacted,I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     add3 (1|M0)              r7.0<1>:d     r2.0<0;0>:d       r6.0<0;0>:d       r8.0<0>:d        {I@2}
(W)     shl (1|M0)               r9.0<1>:d     r7.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     mov (1|M0)               r10.0<1>:f    r9.0<0;1,0>:f                    {Compacted,I@1}
(W)     add (1|M0)               r5.0<1>:d     r9.0<0;1,0>:d     256:w               {Compacted}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r10     r35:4   a0.0        0x2200D704           {ExBSO,$1} // wr:1+4, rd:0; store.ugm.d64x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r5      r39:4   a0.0        0x2200D704           {ExBSO,A@1,$2} // wr:1+4, rd:0; store.ugm.d64x16t.a32.bss[a0.0]
L6152:
        join (8|M0)                          L6168                                
L6168:
(W)     mov (8|M0)               r127.0<1>:f   r21.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L6192:
(W)     mov (16|M0)              null<1>:ud    0x9FA018A4:ud                             
(W)     mov (16|M0)              null<1>:ud    0xB9DB438B:ud                             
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
