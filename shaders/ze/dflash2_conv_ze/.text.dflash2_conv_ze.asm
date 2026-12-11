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
(W)     mov (8|M0)               r2.0<1>:ud    r0.0<1;1,0>:ud                   {$0.dst}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r5.6<0;1,0>:d     0:w               {A@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     7:w               {Compacted,I@3}
        add3 (8|M0)              r6.0<1>:d     r3.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@1}
(~f1.0) goto (8|M0)                          L400                  L400                
L368:
(W)     mov (1|M0)               r3.1<1>:d     -1:w                              
        goto (8|M0)                          L400                  L824                
L400:
        join (8|M0)                          L824                                
L416:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.3<1>:f     r5.6<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r11.6<1>:f    0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r8.0<1>:f     r4.3<0;1,0>:f                    {@2,$3}
(W)     mov (1|M0)               r3.3<1>:f     r5.4<0;1,0>:ud                  
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mad (1|M0)               r3.4<1>:f     r8.0<0;0>:f       r11.6<0;0>:f      r8.0<0>:f        {F@2}
(W)     mov (1|M0)               r3.2<1>:ud    r4.3<0;1,0>:f                   
(W)     mov (1|M0)               r3.6<1>:ud    r3.3<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r3.5<1>:f     r3.3<0;1,0>:f     r3.4<0;1,0>:f    {F@1}
(W)     add (1|M0)               r13.4<1>:d    r5.6<0;1,0>:d     -r3.2<0;1,0>:d   {I@2}
(W)     add (1|M0)               r13.5<1>:d    r5.4<0;1,0>:d     -r3.6<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r3.7<1>:ud    r3.5<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r12.4<1>:f    r13.4<0;1,0>:ud                  {I@3}
(W)     mov (1|M0)               r12.5<1>:f    r13.5<0;1,0>:ud                  {I@2}
(W)     mov (1|M0)               r7.0<1>:f     r3.7<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r7.1<1>:f     r3.3<0;0>:f       r7.0<0;0>:f       -r4.3<0>:f       {F@1}
(W)     mad (1|M0)               r7.2<1>:f     r12.5<0;0>:f      r7.0<0;0>:f       -r12.4<0>:f     
(W)     add (1|M0)               r7.3<1>:f     r7.1<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     mul (1|M0)               r7.4<1>:f     r3.4<0;1,0>:f     r7.3<0;1,0>:f    {F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r7.5<1>:ud    r7.4<0;1,0>:f                    {A@1}
(W)     add (1|M0)               r7.6<1>:d     r7.5<0;1,0>:d     r3.7<0;1,0>:d    {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r7.6<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@1}
(W)     mach (1|M0)              r9.0<1>:d     r7.6<0;1,0>:d     r5.6<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r7.7<1>:d     r5.4<0;1,0>:d     -r9.0<0;1,0>:d   {I@1}
(W)     cmp (1|M0)    (ge)f0.0   r8.1<1>:ud    r7.7<0;1,0>:ud    r5.6<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r3.1<1>:d     r7.5<0;0>:d       r3.7<0;0>:d       -r8.1<0>:d       {I@1}
L824:
        join (8|M0)                          L840                                
L840:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r5.5<0;1,0>:d     0:w              
(~f0.0) goto (8|M0)                          L896                  L896                
L872:
        mov (8|M0)               r10.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L896                  L2128                
L896:
        join (8|M0)                          L2128                                
L912:
(W)     shl (1|M0)               r8.2<1>:d     r5.5<0;1,0>:d     1:w              
(W)     mul (1|M0)               acc0.0<1>:d   r8.2<0;1,0>:d     r3.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r11.0<1>:d    r8.2<0;1,0>:d     r3.1<0;1,0>:d   
(W)     mul (1|M0)               acc0.0<1>:d   r5.7<0;1,0>:d     r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r12.0<1>:d    r5.7<0;1,0>:d     r5.5<0;1,0>:d   
(W)     mul (1|M0)               acc0.0<1>:d   r2.6<0;1,0>:d     r11.0<0;1,0>:uw  {Compacted,I@3}
(W)     mach (1|M0)              r13.0<1>:d    r2.6<0;1,0>:d     r11.0<0;1,0>:d   {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r12.0<0;1,0>:d    r3.2<0;1,0>:uw   {Compacted,I@3}
(W)     mach (1|M0)              r14.0<1>:d    r12.0<0;1,0>:d    r3.1<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r8.3<1>:d     r13.0<0;1,0>:d    r14.0<0;1,0>:d   {Compacted,I@1}
(~f1.0) goto (8|M0)                          L1080                  L1080                
L1048:
        mov (8|M0)               r15.0<1>:d    -1:w                              
        goto (8|M0)                          L1080                  L1440                
L1080:
        join (8|M0)                          L1440                                
L1096:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r8.4<1>:f     r5.6<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r11.7<1>:f    0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r8.7<1>:f     r8.4<0;1,0>:f                    {@2,$4}
        mov (8|M0)               r16.0<1>:f    r6.0<1;1,0>:ud                   {Compacted}
        sync.nop                             null                             {Compacted,$4.dst}
(W)     mad (1|M0)               r9.1<1>:f     r8.7<0;0>:f       r11.7<0;0>:f      r8.7<0>:f        {F@2}
(W)     mov (1|M0)               r8.5<1>:ud    r8.4<0;1,0>:f                   
        mov (8|M0)               r18.0<1>:ud   r16.0<1;1,0>:f                   {F@2}
        mul (8|M0)               r17.0<1>:f    r16.0<1;1,0>:f    r9.1<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r8.6<1>:d     r5.6<0;1,0>:d     -r8.5<0;1,0>:d   {I@2}
        add (8|M0)               r18.0<1>:d    r6.0<1;1,0>:d     -r18.0<1;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r19.0<1>:ud   r17.0<1;1,0>:f                   {F@1}
(W)     mov (1|M0)               r9.2<1>:f     r8.6<0;1,0>:ud                   {I@3}
        mov (8|M0)               r20.0<1>:f    r18.0<1;1,0>:ud                  {Compacted,I@2}
        mov (8|M0)               r26.0<1>:f    r19.0<1;1,0>:ud                  {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   r16.0<1;0>:f      r26.0<1;0>:f      -r8.4<0>:f       {Compacted,F@1}
        mad (8|M0)               acc1.0<1>:f   r20.0<1;0>:f      r26.0<1;0>:f      -r9.2<0>:f       {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r24.0<1>:f    r9.1<0;1,0>:f     acc0.0<1;1,0>:f 
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        mov (8|M0)               r25.0<1>:ud   r24.0<1;1,0>:f                   {A@1}
        add (8|M0)               r27.0<1>:d    r25.0<1;1,0>:d    r19.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r27.0<1;1,0>:d    r5.12<0;1,0>:uw  {Compacted,I@1}
        mach (8|M0)              r27.0<1>:d    r27.0<1;1,0>:d    r5.6<0;1,0>:d    {Compacted}
        add (8|M0)               r27.0<1>:d    r6.0<1;1,0>:d     -r27.0<1;1,0>:d  {Compacted,I@1}
        cmp (8|M0)    (ge)f1.1   r28.0<1>:ud   r27.0<1;1,0>:ud   r5.6<0;1,0>:ud   {I@1}
        add3 (8|M0)              r15.0<1>:d    r25.0<1;0>:d      r19.0<1;0>:d      -r28.0<1>:d      {I@1}
L1440:
        join (8|M0)                          L2128                                
L1456:
(W)     mov (1|M0)               r9.3<1>:d     r5.0<0;1,0>:d                   
(W)     mov (1|M0)               r9.4<1>:d     r5.1<0;1,0>:d                   
(W)     mov (1|M0)               r9.5<1>:d     r4.6<0;1,0>:d                   
(W)     mov (1|M0)               r9.6<1>:d     r4.7<0;1,0>:d                   
(W)     mov (1|M0)               r9.7<1>:d     r4.4<0;1,0>:d                   
(W)     mov (1|M0)               r11.1<1>:d    r4.5<0;1,0>:d                   
(W)     mov (1|M0)               r11.2<1>:d    0:w                              
        mov (8|M0)               r10.0<1>:f    0.0:f                               {Compacted}
L1576:
(W)     add (1|M0)               r11.3<1>:d    r12.0<0;1,0>:d    r11.2<0;1,0>:d   {I@1}
(W)     add (1|M0)               r11.4<1>:d    r2.6<0;1,0>:d     -r11.2<0;1,0>:d 
(W)     mul (1|M0)               acc0.0<1>:d   r11.3<0;1,0>:d    r5.8<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r29.0<1>:d    r11.3<0;1,0>:d    r5.4<0;1,0>:d   
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r11.2<0;1,0>:ud   r2.6<0;1,0>:ud  
        add (8|M0)               r32.0<1>:d    r29.0<0;1,0>:d    r6.0<1;1,0>:d    {Compacted,I@2}
(W)     add (1|M0)               r11.5<1>:d    r11.2<0;1,0>:d    1:w              
        shl (8|M0)               r30.0<1>:d    r32.0<1;1,0>:d    2:w               {Compacted,I@2}
        shr (8|M0)               r32.0<1>:ud   r32.0<1;1,0>:ud   30:w              
        addc (8|M0)              r31.0<1>:ud   r30.0<1;1,0>:ud   r9.3<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W&f0.1) cmp (8|M0)   (lt)f0.1   null<1>:ud    r11.5<0;1,0>:ud   r5.5<0;1,0>:ud  
        mov (8|M0)               r38.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r11.2<0;1,0>:d    r3.2<0;1,0>:uw  
(W)     mach (1|M0)              r36.0<1>:d    r11.2<0;1,0>:d    r3.1<0;1,0>:d   
        add3 (8|M0)              r33.1<2>:ud   r38.0<1;0>:ud     r32.0<1;0>:ud     r9.4<0>:ud       {I@3}
        add3 (8|M0)              r37.0<1>:d    r36.0<0;0>:d      r8.3<0;0>:d       r15.0<1>:d       {I@2}
        mov (8|M0)               r33.0<2>:d    r31.0<1;1,0>:d                  
        shl (8|M0)               r39.0<1>:d    r37.0<1;1,0>:d    2:w               {Compacted,I@2}
        shr (8|M0)               r37.0<1>:ud   r37.0<1;1,0>:ud   30:w              
        addc (8|M0)              r40.0<1>:ud   r39.0<1;1,0>:ud   r9.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        send.ugm (8|M0)          r35      r33     null:0  0x0            0x04100580           {$5} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r42.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r11.4<0;1,0>:d    r5.8<0;1,0>:uw  
(W)     mach (1|M0)              r45.0<1>:d    r11.4<0;1,0>:d    r5.4<0;1,0>:d   
        add3 (8|M0)              r43.1<2>:ud   r42.0<1;0>:ud     r37.0<1;0>:ud     r9.6<0>:ud       {I@3}
        add (8|M0)               r48.0<1>:d    r45.0<0;1,0>:d    r6.0<1;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r43.0<2>:d    r40.0<1;1,0>:d                  
        shl (8|M0)               r46.0<1>:d    r48.0<1;1,0>:d    2:w               {Compacted,I@2}
        shr (8|M0)               r48.0<1>:ud   r48.0<1;1,0>:ud   30:w              
        addc (8|M0)              r47.0<1>:ud   r46.0<1;1,0>:ud   r9.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        send.ugm (8|M0)          r41      r43     null:0  0x0            0x04100580           {$6} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r54.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r49.1<2>:ud   r54.0<1;0>:ud     r48.0<1;0>:ud     r11.1<0>:ud      {I@1}
        mov (8|M0)               r49.0<2>:d    r47.0<1;1,0>:d                  
        send.ugm (8|M0)          r51      r49     null:0  0x0            0x04100580           {A@1,$7} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$6.dst}
        add (8|M0)               acc0.0<1>:f   r35.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted,$5.dst}
        sync.nop                             null                             {Compacted,$7.dst}
        mad (8|M0)               r10.0<1>:f    r10.0<1;0>:f      acc0.0<1;0>:f     r51.0<1>:f       {Compacted,F@2}
(~f0.1) goto (8|M0)                          L2128                  L2128                
L2096:
(W)     mov (1|M0)               r11.2<1>:d    r11.5<0;1,0>:d                  
(W)     jmpi                                 L1576                                
L2128:
        join (8|M0)                          L2144                                
L2144:
(W)     mul (1|M0)               acc0.0<1>:d   r2.6<0;1,0>:d     r5.8<0;1,0>:uw   {A@1}
(W)     mach (1|M0)              r52.0<1>:d    r2.6<0;1,0>:d     r5.4<0;1,0>:d   
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
        add (8|M0)               r55.0<1>:d    r52.0<0;1,0>:d    r6.0<1;1,0>:d    {Compacted,I@1}
        shl (8|M0)               r53.0<1>:d    r55.0<1;1,0>:d    2:w               {Compacted,I@1}
        shr (8|M0)               r55.0<1>:ud   r55.0<1;1,0>:ud   30:w              
        addc (8|M0)              r57.0<1>:ud   r53.0<1;1,0>:ud   r5.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r60.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r58.1<2>:ud   r60.0<1;0>:ud     r55.0<1;0>:ud     r5.3<0>:ud       {I@1}
        mov (8|M0)               r58.0<2>:d    r57.0<1;1,0>:d                  
        send.ugm (8|M0)          null     r58     r10:1   0x0            0x04000584           {A@1,$8} // wr:2+1, rd:0; store.ugm.d32.a64
        sync.nop                             null                             {Compacted,F@1}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT} // wr:1+0, rd:0; end of thread
L2304:
(W)     mov (16|M0)              null<1>:ud    0x6B13EC99:ud                             
(W)     mov (16|M0)              null<1>:ud    0x1C9C6D75:ud                             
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
