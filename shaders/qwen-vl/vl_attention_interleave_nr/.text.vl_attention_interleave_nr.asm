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
(W)     mov (8|M0)               r9.0<1>:ud    r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.0<1>:d     r9.1<0;1,0>:d     7:w               {Compacted,A@1}
(W)     add (1|M0)               r15.0<1>:d    r5.0<0;1,0>:d     127:w               {Compacted,$2.dst}
        add3 (8|M0)              r20.0<1>:d    r2.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@2}
(W)     mov (1|M0)               r15.1<1>:d    7:w                              
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r20.0<1;1,0>:ud   r5.1<0;1,0>:ud   {I@2}
(f1.0)  goto (8|M0)                          L2072                  L2072                
L384:
(W)     shr (1|M0)               r2.0<1>:ud    r15.0<0;1,0>:ud   4:w              
(W)     and (1|M0)               r21.0<1>:d    r2.0<0;1,0>:d     268435448:d               {I@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     mad (1|M0)               r3.0<1>:d     r5.1<0;0>:d       r21.0<0;0>:d      9216:w               {I@1}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r20.0<1;1,0>:ud   r3.0<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L2072                  L3496                
L472:
        add (8|M0)               r31.0<1>:d    r20.0<1;1,0>:d    -r5.1<0;1,0>:d   {Compacted}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r21.0<0;1,0>:d    0:w              
        shr (8|M0)               r2.0<1>:ud    r31.0<1;1,0>:ud   6:w               {I@2}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x8E39:uw              {I@1}
        mach (8|M0)              r3.0<1>:ud    r2.0<1;1,0>:ud    0x38E38E39:ud              {AccWrEn}
        shr (8|M0)               r4.0<1>:ud    r3.0<1;1,0>:ud    1:w               {I@1}
        mad (8|M0)               r18.0<1>:d    r2.0<1;0>:d       r4.0<1;0>:d       -9:w               {I@1}
(f1.1)  goto (8|M0)                          L1000                  L1000                
L592:
(W)     mul (8|M0)               acc0.0<1>:ud  r31.0<1;1,0>:ud   0x8E39:uw             
        mach (8|M0)              r2.0<1>:ud    r31.0<1;1,0>:ud   0x38E38E39:ud              {AccWrEn}
        shr (8|M0)               r3.0<1>:ud    r2.0<1;1,0>:ud    7:w               {I@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.0<1>:f     r21.0<0;1,0>:ud                  {Compacted,A@1}
(W)     mov (1|M0)               r10.0<1>:f    0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r8.0<1>:f     r4.0<0;1,0>:f                    {@2,$3}
        mov (8|M0)               r7.0<1>:f     r3.0<1;1,0>:ud                   {Compacted,I@2}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mad (1|M0)               r11.0<1>:f    r8.0<0;0>:f       r10.0<0;0>:f      r8.0<0>:f        {Compacted,F@2}
(W)     mov (1|M0)               r5.4<1>:ud    r4.0<0;1,0>:f                   
        mov (8|M0)               r13.0<1>:ud   r7.0<1;1,0>:f                    {F@2}
        mul (8|M0)               r12.0<1>:f    r7.0<1;1,0>:f     r11.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r6.0<1>:d     r21.0<0;1,0>:d    -r5.4<0;1,0>:d   {Compacted,I@2}
        add (8|M0)               r13.0<1>:d    r3.0<1;1,0>:d     -r13.0<1;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   r12.0<1;1,0>:f                   {F@1}
(W)     mov (1|M0)               r16.0<1>:f    r6.0<0;1,0>:ud                   {Compacted,I@3}
        mov (8|M0)               r17.0<1>:f    r13.0<1;1,0>:ud                  {Compacted,I@2}
        mov (8|M0)               r22.0<1>:f    r14.0<1;1,0>:ud                  {Compacted,I@1}
        mad (8|M0)               acc2.0<1>:f   r7.0<1;0>:f       r22.0<1;0>:f      -r4.0<0>:f       {Compacted,F@1}
        mad (8|M0)               acc3.0<1>:f   r17.0<1;0>:f      r22.0<1;0>:f      -r16.0<0>:f      {Compacted}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mul (8|M0)               r26.0<1>:f    r11.0<0;1,0>:f    acc2.0<1;1,0>:f 
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        mov (8|M0)               r27.0<1>:ud   r26.0<1;1,0>:f                   {A@1}
        add (8|M0)               r27.0<1>:d    r27.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r27.0<1;1,0>:d    r21.0<0;1,0>:uw  {Compacted,I@1}
        mach (8|M0)              r27.0<1>:d    r27.0<1;1,0>:d    r21.0<0;1,0>:d   {Compacted}
        add (8|M0)               r28.0<1>:d    r3.0<1;1,0>:d     -r27.0<1;1,0>:d  {Compacted,I@1}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r28.0<1;1,0>:ud   r21.0<0;1,0>:ud  {I@1}
(~f1.0) sel (8|M0)               r32.0<1>:d    r21.0<0;1,0>:d    0:w              
        add3 (8|M0)              acc0.0<1>:d   r3.0<1;0>:d       -r27.0<1;0>:d     -r32.0<1>:d      {I@1}
        shl (8|M0)               r19.0<1>:d    acc0.0<1;1,0>:d   4:w              
        goto (8|M0)                          L1000                  L1032                
L1000:
        join (8|M0)                          L1032                                
L1016:
        mov (8|M0)               r19.0<1>:d    -16:w                              
L1032:
        join (8|M0)                          L2072                                
L1048:
(W)     mul (1|M0)               r15.2<1>:d    r21.0<0;1,0>:d    576:w               {Compacted}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r15.2<0;1,0>:d    0:w               {I@1}
(f0.1)  goto (8|M0)                          L1440                  L1440                
L1088:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.0<1>:f     r15.2<0;1,0>:ud                  {Compacted,A@1}
(W)     mov (1|M0)               r10.0<1>:f    0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r8.0<1>:f     r4.0<0;1,0>:f                    {@2,$4}
        mov (8|M0)               r7.0<1>:f     r31.0<1;1,0>:ud                  {Compacted}
        sync.nop                             null                             {Compacted,$4.dst}
(W)     mad (1|M0)               r11.0<1>:f    r8.0<0;0>:f       r10.0<0;0>:f      r8.0<0>:f        {Compacted,F@2}
(W)     mov (1|M0)               r5.4<1>:ud    r4.0<0;1,0>:f                   
        mov (8|M0)               r13.0<1>:ud   r7.0<1;1,0>:f                    {F@2}
        mul (8|M0)               r12.0<1>:f    r7.0<1;1,0>:f     r11.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r6.0<1>:d     r15.2<0;1,0>:d    -r5.4<0;1,0>:d   {I@2}
        add3 (8|M0)              r13.0<1>:d    r20.0<1;0>:d      -r5.1<0;0>:d      -r13.0<1>:d      {I@2}
        mov (8|M0)               r14.0<1>:ud   r12.0<1;1,0>:f                   {F@1}
(W)     mov (1|M0)               r16.0<1>:f    r6.0<0;1,0>:ud                   {Compacted,I@3}
        mov (8|M0)               r17.0<1>:f    r13.0<1;1,0>:ud                  {Compacted,I@2}
        mov (8|M0)               r22.0<1>:f    r14.0<1;1,0>:ud                  {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       r22.0<1;0>:f      -r4.0<0>:f       {Compacted,F@1}
        mad (8|M0)               acc1.0<1>:f   r17.0<1;0>:f      r22.0<1;0>:f      -r16.0<0>:f      {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r26.0<1>:f    r11.0<0;1,0>:f    acc0.0<1;1,0>:f 
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        mov (8|M0)               r27.0<1>:ud   r26.0<1;1,0>:f                   {A@1}
        add (8|M0)               r28.0<1>:d    r27.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r28.0<1;1,0>:d    r15.4<0;1,0>:uw  {Compacted,I@1}
        mach (8|M0)              r28.0<1>:d    r28.0<1;1,0>:d    r15.2<0;1,0>:d   {Compacted}
        add3 (8|M0)              r28.0<1>:d    r20.0<1;0>:d      -r5.1<0;0>:d      -r28.0<1>:d      {I@1}
        cmp (8|M0)    (ge)f0.0   r29.0<1>:ud   r28.0<1;1,0>:ud   r15.2<0;1,0>:ud  {Compacted,I@1}
        add3 (8|M0)              r30.0<1>:d    r27.0<1;0>:d      r14.0<1;0>:d      -r29.0<1>:d      {I@1}
        mul (8|M0)               r33.0<1>:d    r30.0<1;1,0>:d    72:w               {Compacted,I@1}
        goto (8|M0)                          L1440                  L1472                
L1440:
        join (8|M0)                          L1472                                
L1456:
        mov (8|M0)               r33.0<1>:d    -72:w                              
L1472:
        join (8|M0)                          L2072                                
L1488:
        shr (8|M0)               acc0.0<1>:ud  r31.0<1;1,0>:ud   2:w              
(W)     mov (1|M0)               r4.0<1>:d     14:w                              
        shl (8|M0)               r8.0<1>:d     r18.0<1;1,0>:d    3:w               {Compacted}
        bfn.0xEA (8|M0)          r34.0<1>:ud   r19.0<1;0>:ud     acc0.0<1;0>:ud    r4.0<0>:ud       {I@2} // s0|s1&s2
        bfn.0xEA (8|M0)          r38.0<1>:ud   r8.0<1;0>:ud      r31.0<1;0>:ud     r15.1<0>:ud      {I@2} // s0|s1&s2
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r34.0<1;1,0>:ud   r5.0<0;1,0>:ud   {I@2}
(~f0.0) goto (8|M0)                          L1704                  L1704                
L1592:
        mul (8|M0)               acc0.0<1>:d   r34.0<1;1,0>:d    3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   acc0.0<1;0>:d     r33.0<1;0>:d      r38.0<1>:d       {I@5}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w              
        add (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     9216:w               {I@1}
        send.ugm (8|M0)          r35      r6      null:0  a0.0        0x22100500           {ExBSO,A@1,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        goto (8|M0)                          L1704                  L1728                
L1704:
        join (8|M0)                          L1728                                
L1720:
        mov (8|M0)               r35.0<1>:f    0.0:f                               {Compacted,$5.dst}
L1728:
        join (8|M0)                          L2072                                
L1744:
        or (8|M0)                r2.0<1>:d     r34.0<1;1,0>:d    1:w               {Compacted}
        sync.nop                             null                             {Compacted,$5.dst}
        mov (8|M0)               r36.0<1>:hf   r35.0<1;1,0>:f                   {F@1}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r2.0<1;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L1920                  L1920                
L1808:
        mul (8|M0)               acc0.0<1>:d   r34.0<1;1,0>:d    3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   acc0.0<1;0>:d     r33.0<1;0>:d      r38.0<1>:d      
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w              
        add (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     23040:w               {I@1}
        send.ugm (8|M0)          r37      r6      null:0  a0.0        0x22100500           {ExBSO,A@1,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        goto (8|M0)                          L1920                  L1944                
L1920:
        join (8|M0)                          L1944                                
L1936:
        mov (8|M0)               r37.0<1>:f    0.0:f                               {Compacted,$6.dst}
L1944:
        join (8|M0)                          L2072                                
L1960:
        sync.nop                             null                             {Compacted,$6.dst}
        mov (8|M0)               r2.0<2>:hf    r37.0<1;1,0>:f                   {F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        shl (8|M0)               r4.0<1>:d     r20.0<1;1,0>:d    2:w               {Compacted}
        mov (8|M0)               r3.1<2>:uw    r2.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r3.0<2>:uw    r36.0<1;1,0>:uw                 
        send.ugm (8|M0)          null     r4      r3:1    a0.0        0x22000504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        goto (8|M0)                          L2072                  L3496                
L2072:
        join (8|M0)                          L3496                                
L2088:
(W)     shr (1|M0)               r2.0<1>:ud    r15.0<0;1,0>:ud   3:w              
        sync.nop                             null                             {Compacted,$7.src}
        shr (8|M0)               r3.0<1>:ud    r20.0<1;1,0>:ud   3:w               {$1.dst}
(W)     and (1|M0)               r15.3<1>:d    r2.0<0;1,0>:d     536870896:d               {I@2}
(W)     mul (8|M0)               acc0.0<1>:ud  r3.0<1;1,0>:ud    0xCCCD:uw              {I@2}
        mach (8|M0)              r4.0<1>:ud    r3.0<1;1,0>:ud    0xCCCCCCCD:ud              {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r15.3<0;1,0>:d    0:w               {I@3}
        shr (8|M0)               r8.0<1>:ud    r4.0<1;1,0>:ud    5:w               {I@2}
        mad (8|M0)               r39.0<1>:d    r3.0<1;0>:d       r8.0<1;0>:d       -40:w               {I@1}
(f1.0)  goto (8|M0)                          L2672                  L2672                
L2240:
(W)     mul (8|M0)               acc0.0<1>:ud  r20.0<1;1,0>:ud   0xCCCD:uw             
        mach (8|M0)              r2.0<1>:ud    r20.0<1;1,0>:ud   0xCCCCCCCD:ud              {AccWrEn}
        shr (8|M0)               r3.0<1>:ud    r2.0<1;1,0>:ud    8:w               {I@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.0<1>:f     r15.3<0;1,0>:ud                  {Compacted,A@1}
(W)     mov (1|M0)               r10.0<1>:f    0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r8.0<1>:f     r4.0<0;1,0>:f                    {@2,$8}
        mov (8|M0)               r7.0<1>:f     r3.0<1;1,0>:ud                   {Compacted,I@2}
        sync.nop                             null                             {Compacted,$8.dst}
(W)     mad (1|M0)               r11.0<1>:f    r8.0<0;0>:f       r10.0<0;0>:f      r8.0<0>:f        {Compacted,F@2}
(W)     mov (1|M0)               r5.1<1>:ud    r4.0<0;1,0>:f                   
        mov (8|M0)               r13.0<1>:ud   r7.0<1;1,0>:f                    {F@2}
        mul (8|M0)               r12.0<1>:f    r7.0<1;1,0>:f     r11.0<0;1,0>:f   {Compacted,F@1}
        sync.allrd                           ($5,$6)                
(W)     add (1|M0)               r6.0<1>:d     r15.3<0;1,0>:d    -r5.1<0;1,0>:d   {I@2}
        add (8|M0)               r13.0<1>:d    r3.0<1;1,0>:d     -r13.0<1;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   r12.0<1;1,0>:f                   {F@1}
(W)     mov (1|M0)               r16.0<1>:f    r6.0<0;1,0>:ud                   {Compacted,I@3}
        mov (8|M0)               r17.0<1>:f    r13.0<1;1,0>:ud                  {Compacted,I@2}
        mov (8|M0)               r22.0<1>:f    r14.0<1;1,0>:ud                  {Compacted,I@1}
        mad (8|M0)               acc2.0<1>:f   r7.0<1;0>:f       r22.0<1;0>:f      -r4.0<0>:f       {Compacted,F@1}
        mad (8|M0)               acc3.0<1>:f   r17.0<1;0>:f      r22.0<1;0>:f      -r16.0<0>:f      {Compacted}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mul (8|M0)               r26.0<1>:f    r11.0<0;1,0>:f    acc2.0<1;1,0>:f 
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        mov (8|M0)               r27.0<1>:ud   r26.0<1;1,0>:f                   {A@1}
        add (8|M0)               r27.0<1>:d    r27.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r27.0<1;1,0>:d    r15.6<0;1,0>:uw  {Compacted,I@1}
        mach (8|M0)              r27.0<1>:d    r27.0<1;1,0>:d    r15.3<0;1,0>:d   {Compacted}
        add (8|M0)               r28.0<1>:d    r3.0<1;1,0>:d     -r27.0<1;1,0>:d  {Compacted,I@1}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r28.0<1;1,0>:ud   r15.3<0;1,0>:ud  {I@1}
(~f0.1) sel (8|M0)               r32.0<1>:d    r15.3<0;1,0>:d    0:w              
        add3 (8|M0)              acc0.0<1>:d   r3.0<1;0>:d       -r27.0<1;0>:d     -r32.0<1>:d      {I@1}
        shl (8|M0)               r40.0<1>:d    acc0.0<1;1,0>:d   3:w              
        goto (8|M0)                          L2672                  L2704                
L2672:
        join (8|M0)                          L2704                                
L2688:
        mov (8|M0)               r40.0<1>:d    -8:w                              
L2704:
        join (8|M0)                          L3496                                
L2720:
(W)     mul (1|M0)               r15.4<1>:d    r15.3<0;1,0>:d    320:w              
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r15.4<0;1,0>:d    0:w               {I@1}
(f0.0)  goto (8|M0)                          L3128                  L3128                
L2768:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.0<1>:f     r15.4<0;1,0>:ud                  {Compacted,A@1}
(W)     mov (1|M0)               r10.0<1>:f    0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r8.0<1>:f     r4.0<0;1,0>:f                    {@2,$9}
        mov (8|M0)               r7.0<1>:f     r20.0<1;1,0>:ud                  {Compacted}
        sync.nop                             null                             {Compacted,$9.dst}
(W)     mad (1|M0)               r11.0<1>:f    r8.0<0;0>:f       r10.0<0;0>:f      r8.0<0>:f        {Compacted,F@2}
(W)     mov (1|M0)               r5.1<1>:ud    r4.0<0;1,0>:f                   
        mov (8|M0)               r13.0<1>:ud   r7.0<1;1,0>:f                    {F@2}
        mul (8|M0)               r12.0<1>:f    r7.0<1;1,0>:f     r11.0<0;1,0>:f   {Compacted,F@1}
        sync.allrd                           ($5,$6)                
(W)     add (1|M0)               r6.0<1>:d     r15.4<0;1,0>:d    -r5.1<0;1,0>:d   {I@2}
        add (8|M0)               r13.0<1>:d    r20.0<1;1,0>:d    -r13.0<1;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   r12.0<1;1,0>:f                   {F@1}
(W)     mov (1|M0)               r16.0<1>:f    r6.0<0;1,0>:ud                   {Compacted,I@3}
        mov (8|M0)               r17.0<1>:f    r13.0<1;1,0>:ud                  {Compacted,I@2}
        mov (8|M0)               r22.0<1>:f    r14.0<1;1,0>:ud                  {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       r22.0<1;0>:f      -r4.0<0>:f       {Compacted,F@1}
        mad (8|M0)               acc1.0<1>:f   r17.0<1;0>:f      r22.0<1;0>:f      -r16.0<0>:f      {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r26.0<1>:f    r11.0<0;1,0>:f    acc0.0<1;1,0>:f 
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        mov (8|M0)               r27.0<1>:ud   r26.0<1;1,0>:f                   {A@1}
        add (8|M0)               r28.0<1>:d    r27.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r28.0<1;1,0>:d    r15.8<0;1,0>:uw  {Compacted,I@1}
        mach (8|M0)              r28.0<1>:d    r28.0<1;1,0>:d    r15.4<0;1,0>:d   {Compacted}
        add (8|M0)               r28.0<1>:d    r20.0<1;1,0>:d    -r28.0<1;1,0>:d  {Compacted,I@1}
        cmp (8|M0)    (ge)f1.1   r29.0<1>:ud   r28.0<1;1,0>:ud   r15.4<0;1,0>:ud  {I@1}
        add3 (8|M0)              r30.0<1>:d    r27.0<1;0>:d      r14.0<1;0>:d      -r29.0<1>:d      {I@1}
        mul (8|M0)               r44.0<1>:d    r30.0<1;1,0>:d    288:w               {Compacted,I@1}
        goto (8|M0)                          L3128                  L3160                
L3128:
        join (8|M0)                          L3160                                
L3144:
        mov (8|M0)               r44.0<1>:d    -288:w                              
L3160:
        join (8|M0)                          L3496                                
L3176:
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r39.0<1;1,0>:ud   0x24:uw             
        bfn.0xEA (8|M0)          r42.0<1>:ud   r40.0<1;0>:ud     r20.0<1;0>:ud     r15.1<0>:ud      // s0|s1&s2
(f0.1)  cmp (8|M0)    (lt)f0.1   null<1>:ud    r42.0<1;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L3344                  L3344                
L3240:
(W)     mov (1|M0)               r4.0<1>:d     4608:w                              
        shl (8|M0)               r8.0<1>:d     r39.0<1;1,0>:d    3:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r4.0<0;0>:w       r42.0<1;0>:d      13824:w               {I@3}
        add3 (8|M0)              r8.0<1>:d     acc0.0<1;0>:d     r44.0<1;0>:d      r8.0<1>:d        {I@3}
        send.ugm (8|M0)          r45      r8      null:0  a0.0        0x22201500           {ExBSO,A@1,$10} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        goto (8|M0)                          L3344                  L3384                
L3344:
        join (8|M0)                          L3384                                
L3360:
        mov (8|M0)               r45.0<1>:ud   0x0:ud                              {$10.dst}
        mov (8|M0)               r46.0<1>:f    0.0:f                               {Compacted}
L3384:
        join (8|M0)                          L3496                                
L3400:
        sync.nop                             null                             {Compacted,$10.dst}
        mov (8|M0)               r2.0<2>:hf    r46.0<1;1,0>:f                   {F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        shl (8|M0)               r4.0<1>:d     r20.0<1;1,0>:d    2:w               {Compacted}
        mov (8|M0)               r3.1<2>:uw    r2.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r3.0<2>:hf    r45.0<1;1,0>:f                   {A@1}
        send.ugm (8|M0)          null     r4      r3:1    a0.0        0x22000504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L3496:
        join (8|M0)                          L3512                                
L3512:
(W)     mov (8|M0)               r127.0<1>:f   r9.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L3536:
(W)     mov (8|M0)              null<1>:ud    0xFE3EB942:ud                             
(W)     mov (8|M0)              null<1>:ud    0x47111E0:ud                             
(W)     mov (8|M0)              null<1>:ud    0x0:ud                             
(W)     mov (8|M0)              null<1>:ud    0x1:ud                             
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
