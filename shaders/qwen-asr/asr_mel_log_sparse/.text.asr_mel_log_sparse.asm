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
(W)     mov (8|M0)               r44.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r4.3<0;1,0>:ud    r44.2<0;1,0>:uw  {A@1}
(W)     mach (1|M0)              r8.0<1>:ud    r4.3<0;1,0>:ud    r44.1<0;1,0>:ud  {AccWrEn}
        mov (8|M0)               r9.0<1>:d     r1.0<1;1,0>:uw                   {$0.dst}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        mov (8|M0)               r14.0<1>:d    r2.0<1;1,0>:uw                  
        addc (8|M0)              r10.0<1>:ud   r7.0<0;1,0>:ud    r9.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     mov (1|M0)               r17.0<1>:hf   0x1:hf                             
        add (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud  r8.0<0;1,0>:ud  
        addc (8|M0)              r45.0<1>:ud   r10.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        add (8|M0)               r51.0<1>:ud   acc0.0<1;1,0>:ud  r11.0<1;1,0>:ud  {I@2}
(W)     mul (1|M0)               acc0.0<1>:ud  r4.4<0;1,0>:ud    r44.12<0;1,0>:uw
(W)     mach (1|M0)              r13.0<1>:ud   r4.4<0;1,0>:ud    r44.6<0;1,0>:ud  {AccWrEn}
        sync.nop                             null                             {Compacted,$2.dst}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r45.0<1;1,0>:ud   r6.2<0;1,0>:ud   {I@4}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r15.0<1>:ud   r12.0<0;1,0>:ud   r14.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:d     r51.0<1;1,0>:d    0:w              
        add (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud  r13.0<0;1,0>:ud 
        addc (8|M0)              r46.0<1>:ud   r15.0<1;1,0>:ud   r4.1<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r46.0<1;1,0>:ud   0x7F:uw              {I@1}
        add (8|M0)               r47.0<1>:ud   acc0.0<1;1,0>:ud  r16.0<1;1,0>:ud 
(~f0.1) cmp (8|M0)    (gt)f0.1   null<1>:ud    r51.0<1;1,0>:ud   0x0:uw             
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:d     r47.0<1;1,0>:d    0:w               {I@2}
(f0.1)  sel (8|M0)               r18.0<1>:uw   r17.0<0;1,0>:uw   0x0:uw              {F@1}
(~f0.0) cmp (8|M0)    (gt)f0.0   null<1>:ud    r47.0<1;1,0>:ud   0x0:uw             
(f0.0)  sel (8|M0)               r19.0<1>:uw   r17.0<0;1,0>:uw   0x0:uw             
        or (8|M0)     (ne)f0.1   null<1>:uw    r18.0<1;1,0>:uw   r19.0<1;1,0>:uw  {I@1}
(f0.1)  goto (8|M0)                          L3848                  L3848                
L680:
        shl (8|M0)               r3.0<1>:d     r45.0<1;1,0>:d    2:w               {Compacted,$1.dst}
        shr (8|M0)               r7.0<1>:ud    r45.0<1;1,0>:ud   30:w              
        shl (8|M0)               r10.0<1>:d    r51.0<1;1,0>:d    2:w               {Compacted}
        addc (8|M0)              r11.0<1>:ud   r3.0<1;1,0>:ud    r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        or (8|M0)                r10.0<1>:d    r10.0<1;1,0>:d    r7.0<1;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r13.1<2>:ud   r12.0<1;0>:ud     r10.0<1;0>:ud     r5.7<0>:ud       {I@1}
        mov (8|M0)               r13.0<2>:d    r11.0<1;1,0>:d                  
        send.ugm (8|M0)          r15      r13     null:0  0x0            0x04100580           {A@1,$3} // wr:2+0, rd:1; load.ugm.d32.a64
        cmp (8|M0)    (eq)f0.0   null<1>:d     r15.0<1;1,0>:d    0:w               {Compacted,$3.dst}
(f0.0)  goto (8|M0)                          L1512                  L1512                
L808:
        shl (8|M0)               r3.0<1>:d     r46.0<1;1,0>:d    3:w               {Compacted}
        shr (8|M0)               r7.0<1>:ud    r46.0<1;1,0>:ud   29:w              
        shl (8|M0)               r10.0<1>:d    r47.0<1;1,0>:d    3:w               {Compacted}
        addc (8|M0)              r11.0<1>:ud   r3.0<1;1,0>:ud    r5.2<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        or (8|M0)                r10.0<1>:d    r10.0<1;1,0>:d    r7.0<1;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r13.1<2>:ud   r12.0<1;0>:ud     r10.0<1;0>:ud     r5.3<0>:ud       {I@1}
        mov (8|M0)               r13.0<2>:d    r11.0<1;1,0>:d                  
        send.ugm (8|M0)          r53      r13     null:0  0x0            0x04201580           {A@1,$4} // wr:2+0, rd:2; load.ugm.d32x2.a64
        cmp (8|M0)    (eq)f1.1   null<1>:d     r54.0<1;1,0>:d    0:w               {$4.dst}
(~f1.1) goto (8|M0)                          L968                  L968                
L944:
        mov (8|M0)               r55.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L968                  L2224                
L968:
        join (8|M0)                          L1512                                
L984:
        mul (8|M0)               acc0.0<1>:ud  r45.0<1;1,0>:ud   0x324:uw             
        mach (8|M0)              r8.0<1>:ud    r45.0<1;1,0>:ud   0x324:ud              {AccWrEn,Compacted}
        mul (8|M0)               acc2.0<1>:d   r51.0<1;1,0>:d    0x324:uw             
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r12.0<1>:d    r8.0<1;1,0>:d     acc2.0<1;1,0>:d  {I@3}
        addc (8|M0)              r56.0<1>:ud   r7.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mul (8|M0)               acc2.0<1>:d   r47.0<1;1,0>:d    0x24:uw             
        add3 (8|M0)              r57.0<1>:ud   acc0.0<1;0>:ud    r12.0<1;0>:ud     r4.7<0>:ud       {I@3}
        mul (8|M0)               acc0.0<1>:ud  r46.0<1;1,0>:ud   0x24:uw             
        mach (8|M0)              r14.0<1>:ud   r46.0<1;1,0>:ud   0x24:ud              {AccWrEn,Compacted}
(W)     mov (1|M0)               r60.0<1>:d    0:w                              
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r18.0<1>:d    r14.0<1;1,0>:d    acc2.0<1;1,0>:d  {I@3}
        addc (8|M0)              r58.0<1>:ud   r13.0<1;1,0>:ud   r5.4<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r55.0<1>:f    0.0:f                               {Compacted}
        add3 (8|M0)              r59.0<1>:ud   acc0.0<1;0>:ud    r18.0<1;0>:ud     r5.5<0>:ud       {I@2}
L1184:
        addc (8|M0)              r3.0<1>:ud    r53.0<1;1,0>:ud   r60.0<0;1,0>:ud  {AccWrEn,Compacted}
(W)     shl (1|M0)               r10.0<1>:d    r60.0<0;1,0>:d    2:w               {Compacted}
        shl (8|M0)               r7.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@2}
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   2:w              
        shr (8|M0)               r3.0<1>:ud    r3.0<1;1,0>:ud    30:w              
        addc (8|M0)              r9.0<1>:ud    r7.0<1;1,0>:ud    r56.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
        or (8|M0)                r8.0<1>:d     r8.0<1;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r15.0<1>:ud   r58.0<1;1,0>:ud   r10.0<0;1,0>:ud  {AccWrEn,Compacted}
(W)     shr (1|M0)               r17.0<1>:ud   r60.0<0;1,0>:ud   30:w              
        add3 (8|M0)              r16.0<1>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r57.0<1>:ud      {I@3}
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r19.1<2>:ud   r16.0<1;1,0>:ud                  {I@2}
        mov (8|M0)               r19.0<2>:d    r9.0<1;1,0>:d                   
        add3 (8|M0)              r21.1<2>:ud   r18.0<1;0>:ud     r59.0<1;0>:ud     r17.0<0>:ud      {I@3}
        mov (8|M0)               r21.0<2>:d    r15.0<1;1,0>:d                  
        send.ugm (8|M0)          r23      r19     null:0  0x0            0x04100580           {A@3,$5} // wr:2+0, rd:1; load.ugm.d32.a64
        send.ugm (8|M0)          r24      r21     null:0  0x0            0x04100580           {A@1,$6} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     add (1|M0)               r60.0<1>:d    r60.0<0;1,0>:d    1:w               {Compacted}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r60.0<0;1,0>:ud   r54.0<1;1,0>:ud  {I@1}
        sync.nop                             null                             {Compacted,$6.dst}
        mul (8|M0)               acc0.0<1>:f   r23.0<1;1,0>:f    r24.0<1;1,0>:f   {Compacted,$5.dst}
        add (8|M0)               r55.0<1>:f    r55.0<1;1,0>:f    acc0.0<1;1,0>:f  {F@2}
(f1.1)  goto.b (8|M0)                        L1480                  L1184                
L1480:
        join (8|M0)                          L1512                                
L1496:
        goto (8|M0)                          L1512                  L2224                
L1512:
        join (8|M0)                          L2224                                
L1528:
        mul (8|M0)               acc0.0<1>:ud  r45.0<1;1,0>:ud   0x324:uw              {A@1}
        mach (8|M0)              r8.0<1>:ud    r45.0<1;1,0>:ud   0x324:ud              {AccWrEn,Compacted}
        mul (8|M0)               acc2.0<1>:d   r51.0<1;1,0>:d    0x324:uw             
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        shl (8|M0)               r13.0<1>:d    r46.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r14.0<1>:ud   r46.0<1;1,0>:ud   30:w              
        shl (8|M0)               r15.0<1>:d    r47.0<1;1,0>:d    2:w               {Compacted}
        add (8|M0)               r12.0<1>:d    r8.0<1;1,0>:d     acc2.0<1;1,0>:d  {I@6}
        addc (8|M0)              r61.0<1>:ud   r7.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        or (8|M0)                r15.0<1>:d    r15.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted,I@3}
        add3 (8|M0)              r62.0<1>:ud   acc0.0<1;0>:ud    r12.0<1;0>:ud     r4.7<0>:ud       {I@3}
        addc (8|M0)              r63.0<1>:ud   r13.0<1;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,Compacted}
(W)     mov (1|M0)               r60.1<1>:d    0:w                              
        mov (8|M0)               r55.0<1>:f    0.0:f                               {Compacted}
        add3 (8|M0)              r64.0<1>:ud   acc0.0<1;0>:ud    r15.0<1;0>:ud     r5.1<0>:ud       {I@4}
L1704:
(W)     shl (1|M0)               r3.0<1>:d     r60.1<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shl (1|M0)               r6.3<1>:d     r60.1<0;1,0>:d    7:w              
        addc (8|M0)              r7.0<1>:ud    r61.0<1;1,0>:ud   r3.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     shl (1|M0)               r8.0<1>:d     r6.3<0;1,0>:d     2:w               {Compacted,I@2}
(W)     add (1|M0)               r9.0<1>:d     r6.3<0;1,0>:d     128:w               {Compacted}
(W)     add (1|M0)               r13.0<1>:d    r6.3<0;1,0>:d     256:w               {Compacted}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r12.0<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@3}
        addc (8|M0)              r11.0<1>:ud   r63.0<1;1,0>:ud   r8.0<0;1,0>:ud   {AccWrEn,Compacted}
(W)     shr (1|M0)               r16.0<1>:ud   r60.1<0;1,0>:ud   30:w              
(W)     shr (1|M0)               r17.0<1>:ud   r6.3<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r20.0<1>:d    r13.0<0;1,0>:d    2:w               {Compacted,I@6}
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r19.0<1>:ud   r63.0<1;1,0>:ud   r12.0<0;1,0>:ud  {AccWrEn,Compacted,I@6}
(W)     shr (1|M0)               r25.0<1>:ud   r9.0<0;1,0>:ud    30:w              
        add3 (8|M0)              r21.1<2>:ud   r10.0<1;0>:ud     r62.0<1;0>:ud     r16.0<0>:ud      {I@6}
        add3 (8|M0)              r23.1<2>:ud   r18.0<1;0>:ud     r64.0<1;0>:ud     r17.0<0>:ud      {I@4}
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r21.0<2>:d    r7.0<1;1,0>:d                   
        mov (8|M0)               r23.0<2>:d    r11.0<1;1,0>:d                  
        addc (8|M0)              r27.0<1>:ud   r63.0<1;1,0>:ud   r20.0<0;1,0>:ud  {AccWrEn,Compacted}
        send.ugm (8|M0)          r28      r21     null:0  0x0            0x04302580           {A@3,$7} // wr:2+0, rd:3; load.ugm.d32x3.a64
        send.ugm (8|M0)          r31      r23     null:0  0x0            0x04100580           {A@2,$8} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     shr (1|M0)               r36.0<1>:ud   r13.0<0;1,0>:ud   30:w              
        add3 (8|M0)              r32.1<2>:ud   r26.0<1;0>:ud     r64.0<1;0>:ud     r25.0<0>:ud     
        mov (8|M0)               r38.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r32.0<2>:d    r19.0<1;1,0>:d                  
        add3 (8|M0)              r40.1<2>:ud   r38.0<1;0>:ud     r64.0<1;0>:ud     r36.0<0>:ud      {I@2}
        send.ugm (8|M0)          r39      r32     null:0  0x0            0x04100580           {A@2,$9} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r40.0<2>:d    r27.0<1;1,0>:d                  
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r60.1<0;1,0>:ud   0xC6:uw             
        send.ugm (8|M0)          r42      r40     null:0  0x0            0x04100580           {A@2,$10} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$8.dst}
        mul (8|M0)               acc0.0<1>:f   r28.0<1;1,0>:f    r31.0<1;1,0>:f   {Compacted,$7.dst}
        add (8|M0)               acc0.0<1>:f   r55.0<1;1,0>:f    acc0.0<1;1,0>:f  {F@2}
        mul (8|M0)               acc1.0<1>:f   r29.0<1;1,0>:f    r39.0<1;1,0>:f   {Compacted,$9.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   r30.0<1;1,0>:f    r42.0<1;1,0>:f   {Compacted,$10.dst}
        add (8|M0)               r55.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
(~f1.0) goto (8|M0)                          L2224                  L2224                
L2200:
(W)     add (1|M0)               r60.1<1>:d    r60.1<0;1,0>:d    3:w               {Compacted}
(W)     jmpi                                 L1704                                
L2224:
        join (8|M0)                          L3848                                
L2240:
        sel (8|M0)    (ge)f0.0   r65.0<1>:f    r55.0<1;1,0>:f    1e-10:f               {F@1}
        cmp (8|M0)    (le)f1.0   null<1>:f     r65.0<1;1,0>:f    0x7F7FFFFF:f               {A@1}
(f1.0)  goto (8|M0)                          L3248                  L3248                
L2288:
        and (8|M0)               r3.0<1>:d     r65.0<1;1,0>:d    2139095040:d              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r3.0<1;1,0>:d     2139095040:d               {I@1}
(f0.1)  goto (8|M0)                          L3208                  L3208                
L2336:
        add (8|M0)               r66.0<1>:f    r65.0<1;1,0>:f    -1.0:f               {Compacted}
        cmp (8|M0)    (gt)f0.0   null<1>:f     (abs)r66.0<1;1,0>:f  5.859375e-03:f            {F@1}
(f0.0)  goto (8|M0)                          L2608                  L2608                
L2376:
        mul (8|M0)               acc0.0<1>:f   r66.0<1;1,0>:f    0x42DE5C00:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   0x222B5DAE:f              
        add (8|M0)               r7.0<1>:f     -acc1.0<1;1,0>:f  0x25AA5BFD:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r7.0<1>:f     acc1.0<1;1,0>:f   -3.832485e-14:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r7.0<1>:f     acc1.0<1;1,0>:f   0x2CB3E701:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r7.0<1>:f     acc1.0<1;1,0>:f   0xB04353B9:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r7.0<1>:f     acc1.0<1;1,0>:f   1.053384e-07:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r7.0<1>:f     acc1.0<1;1,0>:f   0xB7935D5A:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r7.0<1>:f     acc1.0<1;1,0>:f   0xBF7F0000:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r67.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        goto (8|M0)                          L2608                  L3632                
L2608:
        join (8|M0)                          L3208                                
L2624:
(W)     mov (1|M0)               r10.0<1>:d    8388607:d                              
(W)     mov (1|M0)               r12.0<1>:d    1065353216:d                              
        shr (8|M0)               r3.0<1>:ud    r65.0<1;1,0>:ud   23:w              
        bfn.0xF8 (8|M0)          r13.0<1>:ud   r65.0<1;0>:ud     r10.0<0;0>:d      r12.0<0>:d       {I@2} // s0&s1|s2
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     -127:w               {Compacted,I@2}
        add (8|M0)               r14.0<1>:f    r13.0<1;1,0>:f    131073.0:f               {I@2}
        add (8|M0)               acc0.0<1>:f   r13.0<1;1,0>:f    8192.0:f               {Compacted}
        and (8|M0)               r15.0<1>:d    r14.0<1;1,0>:d    127:w               {Compacted,F@2}
        add (8|M0)               r25.0<1>:f    acc0.0<1;1,0>:f   -8192.0:f               {Compacted}
        mul (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    12:w               {Compacted,I@1}
        add (8|M0)               r26.0<1>:f    r13.0<1;1,0>:f    -r25.0<1;1,0>:f  {Compacted,F@1}
        addc (8|M0)              r16.0<1>:ud   r6.4<0;1,0>:ud    r15.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        mov (8|M0)               r7.0<1>:f     r3.0<1;1,0>:d                    {Compacted}
        mov (8|M0)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     0x39826A14:f               {A@1}
        add (8|M0)               r18.1<2>:ud   r17.0<1;1,0>:ud   r6.5<0;1,0>:ud  
        mov (8|M0)               r18.0<2>:d    r16.0<1;1,0>:d                  
        mul (8|M0)               acc1.0<1>:f   r7.0<1;1,0>:f     0x3E9A0000:f              
        send.ugm (8|M0)          r20      r18     null:0  0x0            0x04382580           {A@1,$11} // wr:2+0, rd:3; load.ugm.d32x3.a64.ca.ca
        mul (8|M0)               acc2.0<1>:f   r25.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted,$11.dst}
        mul (8|M0)               acc3.0<1>:f   r26.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   0xC2DE5C00:f              
        add (8|M0)               r24.0<1>:f    acc0.0<1;1,0>:f   r22.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc3.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r21.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r30.0<1>:f    acc0.0<1;1,0>:f   0x222B5DAE:f              
        add (8|M0)               r31.0<1>:f    acc1.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               r30.0<1>:f    -r30.0<1;1,0>:f   0x25AA5BFD:f               {F@2}
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r30.0<1;1,0>:f   {Compacted,F@1}
        add (8|M0)               r30.0<1>:f    acc1.0<1;1,0>:f   -3.832485e-14:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r30.0<1;1,0>:f   {Compacted,F@1}
        add (8|M0)               r30.0<1>:f    acc1.0<1;1,0>:f   0x2CB3E701:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r30.0<1;1,0>:f   {Compacted,F@1}
        add (8|M0)               r30.0<1>:f    acc1.0<1;1,0>:f   0xB04353B9:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r30.0<1;1,0>:f   {Compacted,F@1}
        add (8|M0)               r30.0<1>:f    acc1.0<1;1,0>:f   1.053384e-07:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r30.0<1;1,0>:f   {Compacted,F@1}
        add (8|M0)               r30.0<1>:f    acc1.0<1;1,0>:f   0xB7935D5A:f              
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r30.0<1;1,0>:f   {Compacted,F@1}
        add (8|M0)               r30.0<1>:f    acc0.0<1;1,0>:f   0xBF7F0000:f              
        mul (8|M0)               acc1.0<1>:f   acc3.0<1;1,0>:f   r30.0<1;1,0>:f   {Compacted,F@1}
        mul (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r30.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc1.0<1>:f   r24.0<1;1,0>:f    acc1.0<1;1,0>:f 
        add (8|M0)               acc1.0<1>:f   acc3.0<1;1,0>:f   acc1.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        add (8|M0)               r67.0<1>:f    r31.0<1;1,0>:f    acc0.0<1;1,0>:f 
        goto (8|M0)                          L3208                  L3632                
L3208:
        join (8|M0)                          L3248                                
L3224:
        mul (8|M0)               r67.0<1>:f    r65.0<1;1,0>:f    r65.0<1;1,0>:f   {Compacted}
        goto (8|M0)                          L3248                  L3632                
L3248:
        join (8|M0)                          L3632                                
L3264:
        add (8|M0)               r3.0<1>:d     r65.0<1;1,0>:d    -1059760811:d              
(W)     mov (1|M0)               r12.0<1>:ud   0x3D8063B4:ud                             
        and (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     8388607:d               {A@2}
(W)     mov (1|M0)               r13.0<1>:ud   0xBD890073:ud                             
        add (8|M0)               r7.0<1>:d     acc0.0<1;1,0>:d   1059760811:d              
(W)     mov (1|M0)               r17.0<1>:ud   0x3D775317:ud                             
(W)     mov (1|M0)               r18.0<1>:ud   0xBD91FB27:ud                             
        add (8|M0)               r11.0<1>:f    r7.0<1;1,0>:f     -1.0:f               {Compacted,I@3}
(W)     mov (1|M0)               r28.0<1>:ud   0x3DB20B96:ud                             
(W)     mov (1|M0)               r29.0<1>:ud   0xBDDE6E20:ud                             
        mad (8|M0)               acc0.0<1>:f   r13.0<0;0>:f      r11.0<1;0>:f      r12.0<0>:f       {Compacted,F@1}
        mad (8|M0)               acc1.0<1>:f   r18.0<0;0>:f      r11.0<1;0>:f      r17.0<0>:f       {Compacted,I@3}
        mul (8|M0)               r26.0<1>:f    r11.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted}
(W)     mov (1|M0)               r33.0<1>:ud   0x3E143CE5:ud                             
(W)     mov (1|M0)               r34.0<1>:ud   0xBE5E5BC5:ud                             
        mad (8|M0)               acc2.0<1>:f   r29.0<0;0>:f      r11.0<1;0>:f      r28.0<0>:f       {Compacted,I@3}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r26.0<1>:f       {F@2}
        asr (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     23:w               {Compacted}
        mad (8|M0)               acc1.0<1>:f   r34.0<0;0>:f      r11.0<1;0>:f      r33.0<0>:f       {Compacted,I@2}
        mad (8|M0)               acc0.0<1>:f   acc2.0<1;0>:f     acc0.0<1;0>:f     r26.0<1>:f      
(W)     mov (1|M0)               r38.0<1>:ud   0x3EDE5BD9:ud                             
        mov (8|M0)               r10.0<1>:f    r3.0<1;1,0>:d                    {Compacted,I@2}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r26.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r10.0<1;1,0>:f    0xB64AF600:f               {F@2}
        mad (8|M0)               acc0.0<1>:f   r38.0<0;0>:f      acc0.0<1;0>:f     r11.0<1>:f       {Compacted,I@1}
(W)     mov (1|M0)               r52.0<1>:ud   0x3E9A2100:ud                             
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r11.0<1>:f      
        mad (8|M0)               r67.0<1>:f    acc0.0<1;0>:f     r10.0<1;0>:f      r52.0<0>:f       {Compacted,I@1}
L3632:
        join (8|M0)                          L3848                                
L3648:
        mul (8|M0)               acc0.0<1>:ud  r46.0<1;1,0>:ud   r6.4<0;1,0>:uw   {A@1}
        mach (8|M0)              r8.0<1>:ud    r46.0<1;1,0>:ud   r6.2<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r6.2<0;1,0>:ud    r47.0<2;1,0>:uw 
        mach (8|M0)              r9.0<1>:d     r6.2<0;1,0>:ud    r47.0<1;1,0>:d  
        addc (8|M0)              r13.0<1>:ud   r7.0<1;1,0>:ud    r45.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
        add (8|M0)               r12.0<1>:d    r8.0<1;1,0>:d     r9.0<1;1,0>:d    {Compacted,I@2}
        shl (8|M0)               r15.0<1>:d    r13.0<1;1,0>:d    2:w               {Compacted,I@2}
        add3 (8|M0)              r14.0<1>:ud   acc0.0<1;0>:ud    r12.0<1;0>:ud     r51.0<1>:ud      {I@2}
        shr (8|M0)               r13.0<1>:ud   r13.0<1;1,0>:ud   30:w              
        addc (8|M0)              r16.0<1>:ud   r15.0<1;1,0>:ud   r6.0<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        or (8|M0)                r14.0<1>:d    r14.0<1;1,0>:d    r13.0<1;1,0>:d   {Compacted,I@2}
        add3 (8|M0)              r18.1<2>:ud   r17.0<1;0>:ud     r14.0<1;0>:ud     r6.1<0>:ud       {I@1}
        mov (8|M0)               r18.0<2>:d    r16.0<1;1,0>:d                  
        send.ugm (8|M0)          null     r18     r67:1   0x0            0x04000584           {A@1,$12} // wr:2+1, rd:0; store.ugm.d32.a64
L3848:
        join (8|M0)                          L3864                                
L3864:
(W)     mov (8|M0)               r127.0<1>:f   r44.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L3888:
(W)     mov (16|M0)              null<1>:ud    0x70501E01:ud                             
(W)     mov (16|M0)              null<1>:ud    0x61512B26:ud                             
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
