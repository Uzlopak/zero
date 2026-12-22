// pair: throwaway OpenCL C, each SIMD8 subgroup handles two consecutive 32-channel blocks in one unrolled loop body. Not hand-edited.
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
(W)     mov (8|M0)               r36.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.0<1>:d     r36.1<0;1,0>:d    7:w               {Compacted,A@1}
        mov (8|M0)               r7.0<1>:d     r1.0<1;1,0>:uw                  
(W)     shr (1|M0)               r3.0<1>:ud    r36.1<0;1,0>:ud   25:w               {$1.dst}
        addc (8|M0)              r8.0<1>:ud    r2.0<0;1,0>:ud    r7.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     shr (1|M0)               r37.4<1>:ud   r5.5<0;1,0>:ud    5:w               {$2.dst}
        add (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud  r3.0<0;1,0>:ud   {I@3}
        addc (8|M0)              r38.0<1>:ud   r8.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r37.4<0;1,0>:d    0:w               {I@3}
        add (8|M0)               r42.0<1>:ud   acc0.0<1;1,0>:ud  r9.0<1;1,0>:ud   {I@3}
(W)     mov (1|M0)               r12.0<1>:d    -2:w                              
        shr (8|M0)               r38.0<1>:ud   r38.0<1;1,0>:ud   2:w               {I@4}
        shl (8|M0)               r42.0<1>:d    r42.0<1;1,0>:d    30:w               {Compacted,I@3}
(W)     mul (1|M0)               acc0.0<1>:d   r5.4<0;1,0>:d     r37.8<0;1,0>:uw 
(W)     mov (8|M0)               r37.0<1>:w    0x76543210:v                              
        bfn.0xE0 (8|M0)          r39.0<1>:ud   r38.0<1;0>:ud     r42.0<1;0>:ud     r12.0<0>:ud      {I@3} // (s0|s1)&s2
(W)     mach (1|M0)              r40.0<1>:d    r5.4<0;1,0>:d     r37.4<0;1,0>:d  
(f1.0)  goto (8|M0)                          L896                  L896                
L544:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.0<1>:f     r37.4<0;1,0>:ud                  {Compacted,A@1}
(W)     mov (1|M0)               r10.0<1>:f    0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r8.0<1>:f     r4.0<0;1,0>:f                    {@2,$3}
        mov (8|M0)               r7.0<1>:f     r39.0<1;1,0>:ud                  {Compacted,I@4}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mad (1|M0)               r11.0<1>:f    r8.0<0;0>:f       r10.0<0;0>:f      r8.0<0>:f        {Compacted,F@2}
(W)     mov (1|M0)               r5.0<1>:ud    r4.0<0;1,0>:f                   
        mov (8|M0)               r13.0<1>:ud   r7.0<1;1,0>:f                    {F@2}
        mul (8|M0)               r12.0<1>:f    r7.0<1;1,0>:f     r11.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r6.2<1>:d     r37.4<0;1,0>:d    -r5.0<0;1,0>:d   {I@2}
        add (8|M0)               r13.0<1>:d    r39.0<1;1,0>:d    -r13.0<1;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   r12.0<1;1,0>:f                   {F@1}
(W)     mov (1|M0)               r16.0<1>:f    r6.2<0;1,0>:ud                   {Compacted,I@3}
        mov (8|M0)               r17.0<1>:f    r13.0<1;1,0>:ud                  {Compacted,I@2}
        mov (8|M0)               r22.0<1>:f    r14.0<1;1,0>:ud                  {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       r22.0<1;0>:f      -r4.0<0>:f       {Compacted,F@1}
        mad (8|M0)               acc1.0<1>:f   r17.0<1;0>:f      r22.0<1;0>:f      -r16.0<0>:f      {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r26.0<1>:f    r11.0<0;1,0>:f    acc0.0<1;1,0>:f 
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        mov (8|M0)               r27.0<1>:ud   r26.0<1;1,0>:f                   {A@1}
        add (8|M0)               r30.0<1>:d    r27.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r30.0<1;1,0>:d    r37.8<0;1,0>:uw  {Compacted,I@1}
        mach (8|M0)              r30.0<1>:d    r30.0<1;1,0>:d    r37.4<0;1,0>:d   {Compacted}
        add (8|M0)               r31.0<1>:d    r39.0<1;1,0>:d    -r30.0<1;1,0>:d  {Compacted,I@1}
        cmp (8|M0)    (ge)f0.0   r32.0<1>:ud   r31.0<1;1,0>:ud   r37.4<0;1,0>:ud  {Compacted,I@1}
        add3 (8|M0)              r41.0<1>:d    r27.0<1;0>:d      r14.0<1;0>:d      -r32.0<1>:d      {I@1}
        and (8|M0)               r32.0<1>:d    r37.4<0;1,0>:d    r32.0<1;1,0>:d   {Compacted}
        add3 (8|M0)              r43.0<1>:d    r39.0<1;0>:d      -r30.0<1;0>:d     -r32.0<1>:d      {I@1}
        goto (8|M0)                          L896                  L944                
L896:
        join (8|M0)                          L944                                
L912:
        mov (8|M0)               r43.0<1>:d    -1:w                              
        mov (8|M0)               r41.0<1>:d    -1:w                              
L944:
        join (8|M0)                          L960                                
L960:
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r41.0<1;1,0>:ud   r5.4<0;1,0>:ud   {I@2}
(W)     and (1|M0)               r2.0<1>:d     r5.6<0;1,0>:d     2:w               {Compacted}
(W)     mov (1|M0)               r37.5<1>:d    r41.0<0;1,0>:d                  
(W)     mov (1|M0)               r37.6<1>:d    r43.0<0;1,0>:d                  
        cmp (8|M0)    (eq)f0.0   null<1>:w     r37.0<1;1,0>:w    0:w              
        mov (8|M0)               r44.0<1>:d    r37.0<1;1,0>:uw                 
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r2.0<0;1,0>:d     0:w               {I@5}
(~f1.1) goto (8|M0)                          L2424                  L2424                
L1080:
        shl (8|M0)               r2.0<1>:d     r39.0<1;1,0>:d    3:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     r44.0<1;1,0>:d   {I@2}
        shl (8|M0)               r45.0<1>:d    acc0.0<1;1,0>:d   4:w              
        send.ugm (8|M0)          r7       r45     null:0  a0.0        0x22403500           {ExBSO,A@1,$4} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mov (8|M0)               r46.0<1>:f    r7.0<1;1,0>:f                    {Compacted,$4.dst}
        mov (8|M0)               r47.0<1>:f    r8.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r48.0<1>:f    r9.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r49.0<1>:f    r10.0<1;1,0>:f                   {Compacted}
(f0.1)  goto (8|M0)                          L1520                  L1520                
L1200:
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r46.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r3.0<1>:f     r47.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r4.0<1>:f     r48.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        send.ugm (8|M0)          r12      r45     null:0  a0.0        0x22403500           {ExBSO,$5} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mul (8|M0)               r7.0<1>:f     r49.0<1;1,0>:f    -1.442695e+00:f               {F@4}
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
        mul (8|M0)               acc0.0<1>:f   r46.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted,$10.dst}
        math.inv (8|M0)          r10.0<1>:f    r10.0<1;1,0>:f                   {@3,$12}
        mul (8|M0)               acc1.0<1>:f   r47.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,$11.dst}
        math.inv (8|M0)          r11.0<1>:f    r11.0<1;1,0>:f                   {@3,$13}
        mul (8|M0)               acc2.0<1>:f   r48.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,$12.dst}
        mul (8|M0)               acc3.0<1>:f   r49.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted,$13.dst}
        mul (8|M0)               r46.0<1>:f    acc0.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,$5.dst}
        mul (8|M0)               r47.0<1>:f    acc1.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r48.0<1>:f    acc2.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r49.0<1>:f    acc3.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted}
L1520:
        join (8|M0)                          L2424                                
L1536:
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r46.0<1;1,0>:f  (abs)r47.0<1;1,0>:f {Compacted,F@3}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r48.0<1;1,0>:f  (abs)r49.0<1;1,0>:f {Compacted,F@2}
(W)     mov (8|M0)               r4.0<1>:ud    0xFF800000:ud                             
        sel (8|M0)    (ge)f0.0   r4.0<1>:f     acc0.0<1;1,0>:f   acc1.0<1;1,0>:f  {I@1}
(W)     mov (4|M0)               r5.0<1>:ud    r4.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r7.0<1>:f     r4.0<1;1,0>:f     r5.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r8.0<1>:ud    r7.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r9.0<1>:f     r7.0<1;1,0>:f     r8.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r37.7<1>:f    r9.0<0;1,0>:f     r9.1<0;1,0>:f    {F@1}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:f     r37.7<0;1,0>:f    0.0:f               {F@1}
(~f1.1) goto (8|M0)                          L1744                  L1744                
L1696:
(W)     math.inv (1|M0)          r2.0<1>:f     r37.7<0;1,0>:f                   {$14}
(W)     mul (1|M0)               r40.1<1>:f    r2.0<0;1,0>:f     32767.0:f               {$14.dst}
        goto (8|M0)                          L1744                  L1768                
L1744:
        join (8|M0)                          L1768                                
L1760:
(W)     mov (1|M0)               r40.1<1>:f    0.0:f                               {Compacted}
L1768:
        join (8|M0)                          L2424                                
L1784:
(~f0.0) goto (8|M0)                          L1904                  L1904                
L1800:
(W)     mul (8|M0)               acc0.0<1>:d   r43.0<1;1,0>:d    r5.8<0;1,0>:uw   {Compacted}
        mach (8|M0)              r3.0<1>:d     r43.0<1;1,0>:d    r5.4<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               r2.0<1>:f     r37.7<0;1,0>:f    3.051851e-05:f              
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     r41.0<1;1,0>:d   {I@2}
        mov (8|M0)               r4.0<1>:f     r2.0<0;1,0>:f                    {Compacted,F@1}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r4:1    a0.0        0x22000504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L1904:
        join (8|M0)                          L2424                                
L1920:
(W)     shr (1|M0)               r16.0<1>:ud   r37.5<0;1,0>:ud   3:w              
        mul (8|M0)               r4.0<1>:f     r48.0<1;1,0>:f    r40.1<0;1,0>:f   {Compacted,$15.src}
(W)     mul (1|M0)               acc0.0<1>:d   r16.0<0;1,0>:d    r37.8<0;1,0>:uw  {Compacted,I@1}
        mul (8|M0)               acc2.0<1>:f   r49.0<1;1,0>:f    r40.1<0;1,0>:f   {Compacted}
(W)     mach (1|M0)              r17.0<1>:d    r16.0<0;1,0>:d    r37.4<0;1,0>:d   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r46.0<1;1,0>:f    r40.1<0;1,0>:f   {Compacted,A@1}
        mul (8|M0)               acc1.0<1>:f   r47.0<1;1,0>:f    r40.1<0;1,0>:f   {Compacted}
(W)     shl (1|M0)               r20.0<1>:d    r37.5<0;1,0>:d    3:w               {Compacted}
        rnde (8|M0)              r12.0<1>:f    r4.0<1;1,0>:f                    {Compacted,F@4}
        rnde (8|M0)              r14.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
(W)     add (1|M0)               r18.0<1>:d    r17.0<0;1,0>:d    r37.6<0;1,0>:d   {Compacted}
        rnde (8|M0)              r8.0<1>:f     acc0.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r10.0<1>:f    acc1.0<1;1,0>:f                  {Compacted}
(W)     and (1|M0)               r21.0<1>:d    r20.0<0;1,0>:d    56:w               {Compacted,I@2}
        mov (8|M0)               r13.0<1>:d    r12.0<1;1,0>:f                   {Compacted,F@4}
        mov (8|M0)               r15.0<1>:d    r14.0<1;1,0>:f                   {Compacted,F@3}
(W)     shl (1|M0)               r19.0<1>:d    r18.0<0;1,0>:d    7:w               {Compacted,I@4}
        mov (8|M0)               r9.0<1>:d     r8.0<1;1,0>:f                    {Compacted,F@2}
        mov (8|M0)               r11.0<1>:d    r10.0<1;1,0>:f                   {Compacted,F@1}
        shr (8|M0)               r26.0<1>:ud   r13.0<1;1,0>:ud   8:w               {I@5}
        shr (8|M0)               r27.0<1>:ud   r15.0<1;1,0>:ud   8:w               {I@5}
(W)     add3 (1|M0)              r22.0<1>:d    r40.0<0;0>:d      r19.0<0;0>:d      r21.0<0>:d       {I@5}
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
        mov (8|M0)               r34.0<4>:b    r13.0<1;1,0>:d                  
        mov (8|M0)               r35.0<4>:b    r15.0<1;1,0>:d                  
        shr (8|M0)               r24.0<1>:ud   r9.0<1;1,0>:ud    8:w               {I@7}
        shr (8|M0)               r25.0<1>:ud   r11.0<1;1,0>:ud   8:w               {I@7}
        mov (8|M0)               r29.0<4>:b    r26.0<1;1,0>:d                   {I@7}
        mov (8|M0)               r30.0<4>:b    r27.0<1;1,0>:d                   {I@7}
(W)     shl (1|M0)               r23.0<1>:d    r22.0<0;1,0>:d    2:w               {Compacted,I@7}
        mov (8|M0)               r33.0<4>:b    r9.0<1;1,0>:d                   
        mov (8|M0)               r28.0<4>:b    r24.0<1;1,0>:d                   {I@6}
(W)     mov (1|M0)               r31.0<1>:f    r23.0<0;1,0>:f                   {Compacted,I@3}
(W)     add (1|M0)               r32.0<1>:d    r23.0<0;1,0>:d    256:w               {Compacted}
        mov (8|M0)               r33.1<4>:b    r11.0<1;1,0>:d                  
        mov (8|M0)               r28.1<4>:b    r25.0<1;1,0>:d                  
        mov (8|M0)               r33.2<4>:b    r34.0<4;1,0>:b                  
        mov (8|M0)               r28.2<4>:b    r29.0<4;1,0>:b                  
        mov (8|M0)               r33.3<4>:b    r35.0<4;1,0>:b                  
        mov (8|M0)               r28.3<4>:b    r30.0<4;1,0>:b                  
(W)     send.ugm (1|M0)          null     r31     r28:1   a0.0        0x2200B704           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r32     r33:1   a0.0        0x2200B704           {ExBSO,$1} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
L2424:
        join (8|M0)                          L2440                                
L2440:
(W)     mov (1|M0)               r4.0<1>:d     1:w                               {$15.src}
        bfn.0xFE (8|M0)          r50.0<1>:ud   r38.0<1;0>:ud     r42.0<1;0>:ud     r4.0<0>:ud       {I@1} // s0|s1|s2
(f1.0)  goto (8|M0)                          L2864                  L2864                
L2488:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.0<1>:f     r37.4<0;1,0>:ud                  {Compacted,A@1}
(W)     mov (1|M0)               r10.0<1>:f    0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r8.0<1>:f     r4.0<0;1,0>:f                    {@2,$2}
        mov (8|M0)               r7.0<1>:f     r50.0<1;1,0>:ud                  {Compacted}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mad (1|M0)               r11.0<1>:f    r8.0<0;0>:f       r10.0<0;0>:f      r8.0<0>:f        {Compacted,F@2}
(W)     mov (1|M0)               r5.0<1>:ud    r4.0<0;1,0>:f                   
        mov (8|M0)               r13.0<1>:ud   r7.0<1;1,0>:f                    {F@2}
        mul (8|M0)               r12.0<1>:f    r7.0<1;1,0>:f     r11.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r6.2<1>:d     r37.4<0;1,0>:d    -r5.0<0;1,0>:d   {I@2}
        add (8|M0)               r13.0<1>:d    r50.0<1;1,0>:d    -r13.0<1;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   r12.0<1;1,0>:f                   {F@1}
(W)     mov (1|M0)               r16.0<1>:f    r6.2<0;1,0>:ud                   {Compacted,I@3}
        mov (8|M0)               r17.0<1>:f    r13.0<1;1,0>:ud                  {Compacted,I@2}
        mov (8|M0)               r22.0<1>:f    r14.0<1;1,0>:ud                  {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       r22.0<1;0>:f      -r4.0<0>:f       {Compacted,F@1}
        mad (8|M0)               acc1.0<1>:f   r17.0<1;0>:f      r22.0<1;0>:f      -r16.0<0>:f      {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r26.0<1>:f    r11.0<0;1,0>:f    acc0.0<1;1,0>:f 
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        mov (8|M0)               r27.0<1>:ud   r26.0<1;1,0>:f                   {A@1}
        add (8|M0)               r30.0<1>:d    r27.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r30.0<1;1,0>:d    r37.8<0;1,0>:uw  {Compacted,I@1}
        mach (8|M0)              r30.0<1>:d    r30.0<1;1,0>:d    r37.4<0;1,0>:d   {Compacted}
        sync.nop                             null                             {Compacted,$0.src}
        add (8|M0)               r31.0<1>:d    r50.0<1;1,0>:d    -r30.0<1;1,0>:d  {Compacted,I@1}
        sync.nop                             null                             {Compacted,$1.src}
        cmp (8|M0)    (ge)f1.0   r32.0<1>:ud   r31.0<1;1,0>:ud   r37.4<0;1,0>:ud  {I@1}
        add3 (8|M0)              r51.0<1>:d    r27.0<1;0>:d      r14.0<1;0>:d      -r32.0<1>:d      {I@1}
        and (8|M0)               r32.0<1>:d    r37.4<0;1,0>:d    r32.0<1;1,0>:d   {Compacted}
        add3 (8|M0)              r52.0<1>:d    r50.0<1;0>:d      -r30.0<1;0>:d     -r32.0<1>:d      {I@1}
        goto (8|M0)                          L2864                  L2912                
L2864:
        join (8|M0)                          L2912                                
L2880:
        mov (8|M0)               r52.0<1>:d    -1:w                              
        mov (8|M0)               r51.0<1>:d    -1:w                              
L2912:
        join (8|M0)                          L2928                                
L2928:
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r51.0<1;1,0>:ud   r5.4<0;1,0>:ud   {I@2}
(W)     mov (1|M0)               r40.2<1>:d    r51.0<0;1,0>:d                  
(W)     mov (1|M0)               r40.3<1>:d    r52.0<0;1,0>:d                  
(~f1.0) goto (8|M0)                          L4344                  L4344                
L2992:
        shl (8|M0)               r2.0<1>:d     r50.0<1;1,0>:d    3:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     r44.0<1;1,0>:d   {I@2}
        shl (8|M0)               r53.0<1>:d    acc0.0<1;1,0>:d   4:w              
        send.ugm (8|M0)          r7       r53     null:0  a0.0        0x22403500           {ExBSO,A@1,$3} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mov (8|M0)               r54.0<1>:f    r7.0<1;1,0>:f                    {Compacted,$3.dst}
        mov (8|M0)               r55.0<1>:f    r8.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r56.0<1>:f    r9.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r57.0<1>:f    r10.0<1;1,0>:f                   {Compacted}
(f0.1)  goto (8|M0)                          L3432                  L3432                
L3112:
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r54.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r3.0<1>:f     r55.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r4.0<1>:f     r56.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        send.ugm (8|M0)          r12      r53     null:0  a0.0        0x22403500           {ExBSO,$4} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mul (8|M0)               r7.0<1>:f     r57.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        math.exp (8|M0)          r8.0<1>:f     r2.0<1;1,0>:f                    {@4,$5}
        math.exp (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {@3,$6}
        add (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     1.0:f               {Compacted,$5.dst}
        math.exp (8|M0)          r10.0<1>:f    r4.0<1;1,0>:f                    {@3,$7}
        add (8|M0)               r9.0<1>:f     r9.0<1;1,0>:f     1.0:f               {Compacted,$6.dst}
        math.exp (8|M0)          r11.0<1>:f    r7.0<1;1,0>:f                    {@3,$8}
        add (8|M0)               r10.0<1>:f    r10.0<1;1,0>:f    1.0:f               {Compacted,$7.dst}
        add (8|M0)               r11.0<1>:f    r11.0<1;1,0>:f    1.0:f               {Compacted,$8.dst}
        math.inv (8|M0)          r8.0<1>:f     r8.0<1;1,0>:f                    {@4,$9}
        math.inv (8|M0)          r9.0<1>:f     r9.0<1;1,0>:f                    {@3,$10}
        mul (8|M0)               acc0.0<1>:f   r54.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted,$9.dst}
        math.inv (8|M0)          r10.0<1>:f    r10.0<1;1,0>:f                   {@3,$11}
        mul (8|M0)               acc1.0<1>:f   r55.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,$10.dst}
        math.inv (8|M0)          r11.0<1>:f    r11.0<1;1,0>:f                   {@3,$12}
        mul (8|M0)               acc2.0<1>:f   r56.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,$11.dst}
        mul (8|M0)               acc3.0<1>:f   r57.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted,$12.dst}
        mul (8|M0)               r54.0<1>:f    acc0.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,$4.dst}
        mul (8|M0)               r55.0<1>:f    acc1.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r56.0<1>:f    acc2.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r57.0<1>:f    acc3.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted}
L3432:
        join (8|M0)                          L4344                                
L3448:
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r54.0<1;1,0>:f  (abs)r55.0<1;1,0>:f {Compacted,F@3}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r56.0<1;1,0>:f  (abs)r57.0<1;1,0>:f {Compacted,F@2}
(W)     mov (8|M0)               r4.0<1>:ud    0xFF800000:ud                             
        sel (8|M0)    (ge)f0.0   r4.0<1>:f     acc0.0<1;1,0>:f   acc1.0<1;1,0>:f  {I@1}
(W)     mov (4|M0)               r5.0<1>:ud    r4.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r7.0<1>:f     r4.0<1;1,0>:f     r5.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r8.0<1>:ud    r7.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r9.0<1>:f     r7.0<1;1,0>:f     r8.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r40.4<1>:f    r9.0<0;1,0>:f     r9.1<0;1,0>:f    {F@1}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:f     r40.4<0;1,0>:f    0.0:f               {F@1}
(~f1.1) goto (8|M0)                          L3656                  L3656                
L3608:
(W)     math.inv (1|M0)          r2.0<1>:f     r40.4<0;1,0>:f                   {$13}
(W)     mul (1|M0)               r40.5<1>:f    r2.0<0;1,0>:f     32767.0:f               {$13.dst}
        goto (8|M0)                          L3656                  L3680                
L3656:
        join (8|M0)                          L3680                                
L3672:
(W)     mov (1|M0)               r40.5<1>:f    0.0:f                               {Compacted}
L3680:
        join (8|M0)                          L4344                                
L3696:
(~f0.0) goto (8|M0)                          L3816                  L3816                
L3712:
(W)     mul (8|M0)               acc0.0<1>:d   r52.0<1;1,0>:d    r5.8<0;1,0>:uw   {Compacted}
        mach (8|M0)              r3.0<1>:d     r52.0<1;1,0>:d    r5.4<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               r2.0<1>:f     r40.4<0;1,0>:f    3.051851e-05:f              
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     r51.0<1;1,0>:d   {I@2}
        mov (8|M0)               r4.0<1>:f     r2.0<0;1,0>:f                    {Compacted,F@1}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r4:1    a0.0        0x22000504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L3816:
        join (8|M0)                          L4344                                
L3832:
(W)     shr (1|M0)               r15.0<1>:ud   r40.2<0;1,0>:ud   3:w              
        mul (8|M0)               r4.0<1>:f     r56.0<1;1,0>:f    r40.5<0;1,0>:f   {Compacted,$14.src}
(W)     mul (1|M0)               acc0.0<1>:d   r15.0<0;1,0>:d    r37.8<0;1,0>:uw  {Compacted,I@1}
        mul (8|M0)               acc2.0<1>:f   r57.0<1;1,0>:f    r40.5<0;1,0>:f   {Compacted}
(W)     mach (1|M0)              r16.0<1>:d    r15.0<0;1,0>:d    r37.4<0;1,0>:d   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r54.0<1;1,0>:f    r40.5<0;1,0>:f   {Compacted,A@1}
        mul (8|M0)               acc1.0<1>:f   r55.0<1;1,0>:f    r40.5<0;1,0>:f   {Compacted}
(W)     shl (1|M0)               r19.0<1>:d    r40.2<0;1,0>:d    3:w               {Compacted}
        rnde (8|M0)              r11.0<1>:f    r4.0<1;1,0>:f                    {Compacted,F@4}
        rnde (8|M0)              r13.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
(W)     add (1|M0)               r17.0<1>:d    r16.0<0;1,0>:d    r40.3<0;1,0>:d   {Compacted}
        rnde (8|M0)              r7.0<1>:f     acc0.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r9.0<1>:f     acc1.0<1;1,0>:f                  {Compacted}
(W)     and (1|M0)               r20.0<1>:d    r19.0<0;1,0>:d    56:w               {Compacted,I@2}
        mov (8|M0)               r12.0<1>:d    r11.0<1;1,0>:f                   {Compacted,F@4}
        mov (8|M0)               r14.0<1>:d    r13.0<1;1,0>:f                   {Compacted,F@3}
(W)     shl (1|M0)               r18.0<1>:d    r17.0<0;1,0>:d    7:w               {Compacted,I@4}
        mov (8|M0)               r8.0<1>:d     r7.0<1;1,0>:f                    {Compacted,F@2}
        mov (8|M0)               r10.0<1>:d    r9.0<1;1,0>:f                    {Compacted,F@1}
        shr (8|M0)               r25.0<1>:ud   r12.0<1;1,0>:ud   8:w               {I@5}
        shr (8|M0)               r26.0<1>:ud   r14.0<1;1,0>:ud   8:w               {I@5}
(W)     add3 (1|M0)              r21.0<1>:d    r40.0<0;0>:d      r18.0<0;0>:d      r20.0<0>:d       {I@5}
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
        mov (8|M0)               r33.0<4>:b    r12.0<1;1,0>:d                   {$1.src}
        mov (8|M0)               r34.0<4>:b    r14.0<1;1,0>:d                  
        shr (8|M0)               r23.0<1>:ud   r8.0<1;1,0>:ud    8:w               {I@7}
        shr (8|M0)               r24.0<1>:ud   r10.0<1;1,0>:ud   8:w               {I@7}
        sync.nop                             null                             {Compacted,$0.src}
        mov (8|M0)               r28.0<4>:b    r25.0<1;1,0>:d                   {I@7}
        mov (8|M0)               r29.0<4>:b    r26.0<1;1,0>:d                   {I@7}
(W)     shl (1|M0)               r22.0<1>:d    r21.0<0;1,0>:d    2:w               {Compacted,I@7}
        mov (8|M0)               r32.0<4>:b    r8.0<1;1,0>:d                   
        mov (8|M0)               r27.0<4>:b    r23.0<1;1,0>:d                   {I@6}
(W)     mov (1|M0)               r30.0<1>:f    r22.0<0;1,0>:f                   {Compacted,I@3}
(W)     add (1|M0)               r31.0<1>:d    r22.0<0;1,0>:d    256:w               {Compacted}
        mov (8|M0)               r32.1<4>:b    r10.0<1;1,0>:d                  
        mov (8|M0)               r27.1<4>:b    r24.0<1;1,0>:d                  
        mov (8|M0)               r32.2<4>:b    r33.0<4;1,0>:b                  
        mov (8|M0)               r27.2<4>:b    r28.0<4;1,0>:b                  
        mov (8|M0)               r32.3<4>:b    r34.0<4;1,0>:b                  
        mov (8|M0)               r27.3<4>:b    r29.0<4;1,0>:b                  
(W)     send.ugm (1|M0)          null     r30     r27:1   a0.0        0x2200B704           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r31     r32:1   a0.0        0x2200B704           {ExBSO,$2} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
L4344:
        join (8|M0)                          L4360                                
L4360:
(W)     mov (8|M0)               r127.0<1>:f   r36.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L4384:
(W)     mov (16|M0)              null<1>:ud    0xD0CBBAE9:ud                             
(W)     mov (16|M0)              null<1>:ud    0x6F3FA160:ud                             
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
