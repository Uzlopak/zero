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
        sync.allwr                           ($1,$2)                
(W)     shr (1|M0)               r3.0<1>:ud    r5.3<0;1,0>:ud    1:w               {A@1}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r3.0<0;1,0>:d     0:w               {I@1}
(f0.0)  goto (8|M0)                          L760                  L760                
L360:
(W)     shl (1|M0)               r3.1<1>:d     r2.1<0;1,0>:d     7:w               {Compacted}
        add3 (8|M0)              r6.0<1>:d     r3.1<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.3<1>:f     r3.0<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r23.4<1>:f    0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r4.4<1>:f     r4.3<0;1,0>:f                    {@2,$3}
        mov (8|M0)               r7.0<1>:f     r6.0<1;1,0>:ud                   {Compacted,I@2}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mad (1|M0)               r3.4<1>:f     r4.4<0;0>:f       r23.4<0;0>:f      r4.4<0>:f        {F@2}
(W)     mov (1|M0)               r3.2<1>:ud    r4.3<0;1,0>:f                   
        mov (8|M0)               r9.0<1>:ud    r7.0<1;1,0>:f                    {F@2}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r3.4<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r3.3<1>:d     r3.0<0;1,0>:d     -r3.2<0;1,0>:d   {I@2}
        add (8|M0)               r9.0<1>:d     r6.0<1;1,0>:d     -r9.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r10.0<1>:ud   r8.0<1;1,0>:f                    {F@1}
(W)     mov (1|M0)               r4.5<1>:f     r3.3<0;1,0>:ud                   {I@3}
        mov (8|M0)               r11.0<1>:f    r9.0<1;1,0>:ud                   {Compacted,I@2}
        mov (8|M0)               r18.0<1>:f    r10.0<1;1,0>:ud                  {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       r18.0<1;0>:f      -r4.3<0>:f       {Compacted,F@1}
        mad (8|M0)               acc1.0<1>:f   r11.0<1;0>:f      r18.0<1;0>:f      -r4.5<0>:f       {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r15.0<1>:f    r3.4<0;1,0>:f     acc0.0<1;1,0>:f 
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        mov (8|M0)               r16.0<1>:ud   r15.0<1;1,0>:f                   {A@1}
        add (8|M0)               r19.0<1>:d    r16.0<1;1,0>:d    r10.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r19.0<1;1,0>:d    r3.0<0;1,0>:uw   {Compacted,I@1}
        mach (8|M0)              r19.0<1>:d    r19.0<1;1,0>:d    r3.0<0;1,0>:d    {Compacted}
        add (8|M0)               r17.0<1>:d    r6.0<1;1,0>:d     -r19.0<1;1,0>:d  {Compacted,I@1}
        cmp (8|M0)    (ge)f0.1   r24.0<1>:ud   r17.0<1;1,0>:ud   r3.0<0;1,0>:ud   {I@1}
        add3 (8|M0)              r20.0<1>:d    r16.0<1;0>:d      r10.0<1;0>:d      -r24.0<1>:d      {I@1}
        and (8|M0)               r24.0<1>:d    r3.0<0;1,0>:d     r24.0<1;1,0>:d   {Compacted}
        add3 (8|M0)              r21.0<1>:d    r6.0<1;0>:d       -r19.0<1;0>:d     -r24.0<1>:d      {I@1}
        goto (8|M0)                          L760                  L808                
L760:
        join (8|M0)                          L808                                
L776:
        mov (8|M0)               r21.0<1>:d    -1:w                              
        mov (8|M0)               r20.0<1>:d    -1:w                              
L808:
        join (8|M0)                          L824                                
L824:
(W)     add (1|M0)               r3.5<1>:d     r5.2<0;1,0>:d     -1:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sel (8|M0)    (lt)f0.0   r22.0<1>:ud   r20.0<1;1,0>:ud   r3.5<0;1,0>:ud   {Compacted,I@2}
(W)     shr (1|M0)               r3.6<1>:ud    r20.0<0;1,0>:ud   3:w              
(W)     mul (8|M0)               acc0.0<1>:d   r22.0<1;1,0>:d    r3.0<0;1,0>:uw   {Compacted,I@2}
        mach (8|M0)              r22.0<1>:d    r22.0<1;1,0>:d    r3.0<0;1,0>:d    {Compacted}
(W)     shl (1|M0)               r3.7<1>:d     r5.3<0;1,0>:d     2:w              
        add (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    r21.0<1;1,0>:d   {Compacted,I@2}
(W)     shl (1|M0)               r4.6<1>:d     r21.0<0;1,0>:d    3:w               {Compacted}
        shl (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    3:w               {Compacted,I@2}
(W)     mul (1|M0)               acc0.0<1>:d   r3.6<0;1,0>:d     r3.14<0;1,0>:uw 
        send.ugm (8|M0)          r25      r22     null:0  a0.0        0x22201500           {ExBSO,A@2,$4} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
(W)     shl (1|M0)               r5.7<1>:d     r20.0<0;1,0>:d    3:w               {Compacted}
(W)     and (1|M0)               r4.7<1>:d     r4.6<0;1,0>:d     -128:w              
(W)     mach (1|M0)              r5.0<1>:d     r3.6<0;1,0>:d     r3.7<0;1,0>:d   
(W)     and (1|M0)               r23.0<1>:d    r4.6<0;1,0>:d     64:w               {Compacted}
(W)     and (1|M0)               r28.0<1>:d    r5.7<0;1,0>:d     56:w               {Compacted,I@4}
(W)     add (1|M0)               r5.1<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {I@3}
(W)     and (1|M0)               r23.2<1>:d    r21.0<0;1,0>:d    7:w               {Compacted}
(W)     mov (8|M0)               r32.0<1>:w    0x76543210:v                              
(W)     add3 (1|M0)              r23.1<1>:d    r5.1<0;0>:d       r23.0<0;0>:d      r28.0<0>:d       {I@3}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
(W)     add3 (1|M0)              r23.3<1>:d    r23.1<0;0>:d      r23.2<0;0>:d      -r32.0<0>:uw     {I@2}
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     shl (1|M0)               r34.0<1>:d    r23.3<0;1,0>:d    2:w               {Compacted,I@1}
(W)     mov (1|M0)               r36.0<1>:f    r34.0<0;1,0>:f                   {Compacted,I@1}
        mov (8|M0)               r29.0<1>:hf   r26.0<1;1,0>:f                   {$4.dst}
        mov (8|M0)               r27.0<1>:hf   r25.0<1;1,0>:f                  
        mov (8|M0)               acc0.0<1>:f   r29.0<1;1,0>:hf                  {F@2}
        mov (8|M0)               r33.0<2>:uw   r27.0<1;1,0>:uw                  {F@2}
        mov (8|M0)               acc1.0<1>:f   r27.0<1;1,0>:hf                 
        mov (8|M0)               r33.1<2>:uw   r29.0<1;1,0>:uw                 
        add (8|M0)               r31.0<1>:f    r26.0<1;1,0>:f    -acc0.0<1;1,0>:f
(W)     send.ugm (1|M0)          null     r34     r33:1   a0.0        0x2200B704           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
        add (8|M0)               r30.0<1>:f    r25.0<1;1,0>:f    -acc1.0<1;1,0>:f
        mov (8|M0)               r37.0<2>:hf   r31.0<1;1,0>:f                   {F@2}
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        mov (8|M0)               r35.0<2>:hf   r30.0<1;1,0>:f                   {F@2}
        mov (8|M0)               r35.1<2>:uw   r37.0<2;1,0>:uw                  {A@1}
(W)     send.ugm (1|M0)          null     r36     r35:1   a0.0        0x2200B704           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT} // wr:1+0, rd:0; end of thread
L1376:
(W)     mov (16|M0)              null<1>:ud    0xE29A13A6:ud                             
(W)     mov (16|M0)              null<1>:ud    0xF85DA3B:ud                             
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
