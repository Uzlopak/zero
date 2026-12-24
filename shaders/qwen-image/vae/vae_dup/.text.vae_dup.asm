L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r3.0<1>:ud    r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shr (1|M0)               r2.6<1>:ud    r3.6<0;1,0>:ud    1:w               {A@1}
(W)     shr (1|M0)               r6.0<1>:ud    r3.1<0;1,0>:ud    1:w              
(W)     add (1|M0)               r2.7<1>:d     r2.6<0;1,0>:d     1:w               {I@2}
        mov (8|M0)               r9.8<1>:w     0x76543210:v                              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.7<0;1,0>:ud    r1.8<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r5.0<1>:ud    r2.7<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r2.1<0;1,0>:d     0:w              
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        shl (8|M0)               r11.0<1>:w    r9.8<1;1,0>:w     1:w               {I@5}
(W)     addc (1|M0)              r7.0<1>:ud    r4.0<0;1,0>:ud    r6.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     shl (1|M0)               r6.3<1>:d     r3.7<0;1,0>:d     4:w              
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    0x1:ud              {AccWrEn,I@3}
        mov (8|M0)               r12.0<1>:d    r11.0<1;1,0>:uw                 
(W)     add (1|M0)               r6.1<1>:ud    r8.0<0;1,0>:ud    r5.0<0;1,0>:ud   {Compacted,I@3}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.4<1>:d     1:w                              
        add (8|M0)               r13.0<1>:d    r6.3<0;1,0>:d     r12.0<1;1,0>:d   {Compacted,I@4}
(W)     add (1|M0)               r6.2<1>:ud    r10.0<0;1,0>:ud   r6.1<0;1,0>:ud   {I@3}
(f0.0)  goto (8|M0)                          L832                  L832                
L392:
        or (8|M0)                r16.0<1>:d    r13.0<1;1,0>:d    1:w               {Compacted,I@3}
(W)     mul (8|M0)               acc0.0<1>:d   r16.0<1;1,0>:d    r2.0<0;1,0>:uw   {Compacted,I@1}
        mach (8|M0)              r16.0<1>:d    r16.0<1;1,0>:d    r2.0<0;1,0>:d    {Compacted}
        shl (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    1:w               {Compacted,I@1}
        add (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    2147483646:d               {I@1}
        bfn.0xEA (8|M0)          r16.0<1>:ud   r16.0<1;0>:ud     r3.6<0;0>:ud      r6.4<0>:ud       {I@1} // s0|s1&s2
        shl (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    1:w               {Compacted,I@1}
        bfn.0xEA (8|M0)          r14.0<1>:ud   r16.0<1;0>:ud     r3.1<0;0>:ud      r6.4<0>:ud       {I@1} // s0|s1&s2
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r8.1<1>:f     r2.1<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r7.6<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r8.2<1>:f     r8.1<0;1,0>:f                    {@2,$1}
        mov (8|M0)               r15.0<1>:f    r14.0<1;1,0>:ud                  {Compacted,I@2}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     mad (1|M0)               r6.7<1>:f     r8.2<0;0>:f       r7.6<0;0>:f       r8.2<0>:f        {F@2}
(W)     mov (1|M0)               r6.5<1>:ud    r8.1<0;1,0>:f                   
        mov (8|M0)               r18.0<1>:ud   r15.0<1;1,0>:f                   {F@2}
        mul (8|M0)               r17.0<1>:f    r15.0<1;1,0>:f    r6.7<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r6.6<1>:d     r2.1<0;1,0>:d     -r6.5<0;1,0>:d   {I@2}
        add (8|M0)               r18.0<1>:d    r14.0<1;1,0>:d    -r18.0<1;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r19.0<1>:ud   r17.0<1;1,0>:f                   {F@1}
(W)     mov (1|M0)               r8.3<1>:f     r6.6<0;1,0>:ud                   {I@3}
        mov (8|M0)               r20.0<1>:f    r18.0<1;1,0>:ud                  {Compacted,I@2}
        mov (8|M0)               r26.0<1>:f    r19.0<1;1,0>:ud                  {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   r15.0<1;0>:f      r26.0<1;0>:f      -r8.1<0>:f       {Compacted,F@1}
        mad (8|M0)               acc1.0<1>:f   r20.0<1;0>:f      r26.0<1;0>:f      -r8.3<0>:f       {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r24.0<1>:f    r6.7<0;1,0>:f     acc0.0<1;1,0>:f 
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        mov (8|M0)               r25.0<1>:ud   r24.0<1;1,0>:f                   {A@1}
        add (8|M0)               r27.0<1>:d    r25.0<1;1,0>:d    r19.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r27.0<1;1,0>:d    r2.2<0;1,0>:uw   {Compacted,I@1}
        mach (8|M0)              r27.0<1>:d    r27.0<1;1,0>:d    r2.1<0;1,0>:d    {Compacted}
        add (8|M0)               r27.0<1>:d    r14.0<1;1,0>:d    -r27.0<1;1,0>:d  {Compacted,I@1}
        cmp (8|M0)    (ge)f1.0   r28.0<1>:ud   r27.0<1;1,0>:ud   r2.1<0;1,0>:ud   {I@1}
        add3 (8|M0)              r29.0<1>:d    r25.0<1;0>:d      r19.0<1;0>:d      -r28.0<1>:d      {I@1}
        goto (8|M0)                          L832                  L864                
L832:
        join (8|M0)                          L864                                
L848:
        mov (8|M0)               r29.0<1>:d    -1:w                              
L864:
        join (8|M0)                          L880                                
L880:
(f0.0)  goto (8|M0)                          L1352                  L1352                
L896:
        add3 (8|M0)              r40.0<1>:d    r6.3<0;0>:d       r12.0<1;0>:d      2:w              
(W)     mul (8|M0)               acc0.0<1>:d   r40.0<1;1,0>:d    r2.0<0;1,0>:uw   {Compacted,I@1}
        mach (8|M0)              r40.0<1>:d    r40.0<1;1,0>:d    r2.0<0;1,0>:d    {Compacted}
        shl (8|M0)               r40.0<1>:d    r40.0<1;1,0>:d    1:w               {Compacted,I@1}
        add (8|M0)               r40.0<1>:d    r40.0<1;1,0>:d    2147483646:d               {I@1}
        bfn.0xEA (8|M0)          r40.0<1>:ud   r40.0<1;0>:ud     r3.6<0;0>:ud      r6.4<0>:ud       {I@1} // s0|s1&s2
        shl (8|M0)               r40.0<1>:d    r40.0<1;1,0>:d    1:w               {Compacted,I@1}
        bfn.0xEA (8|M0)          r30.0<1>:ud   r40.0<1;0>:ud     r3.1<0;0>:ud      r6.4<0>:ud       {I@1} // s0|s1&s2
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r8.4<1>:f     r2.1<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r7.7<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r8.5<1>:f     r8.4<0;1,0>:f                    {@2,$2}
        mov (8|M0)               r31.0<1>:f    r30.0<1;1,0>:ud                  {Compacted,I@2}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mad (1|M0)               r7.3<1>:f     r8.5<0;0>:f       r7.7<0;0>:f       r8.5<0>:f        {F@2}
(W)     mov (1|M0)               r7.1<1>:ud    r8.4<0;1,0>:f                   
        mov (8|M0)               r33.0<1>:ud   r31.0<1;1,0>:f                   {F@2}
        mul (8|M0)               r32.0<1>:f    r31.0<1;1,0>:f    r7.3<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r7.2<1>:d     r2.1<0;1,0>:d     -r7.1<0;1,0>:d   {I@2}
        add (8|M0)               r33.0<1>:d    r30.0<1;1,0>:d    -r33.0<1;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r34.0<1>:ud   r32.0<1;1,0>:f                   {F@1}
(W)     mov (1|M0)               r8.6<1>:f     r7.2<0;1,0>:ud                   {I@3}
        mov (8|M0)               r35.0<1>:f    r33.0<1;1,0>:ud                  {Compacted,I@2}
        mov (8|M0)               r46.0<1>:f    r34.0<1;1,0>:ud                  {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   r31.0<1;0>:f      r46.0<1;0>:f      -r8.4<0>:f       {Compacted,F@1}
        mad (8|M0)               acc1.0<1>:f   r35.0<1;0>:f      r46.0<1;0>:f      -r8.6<0>:f       {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r39.0<1>:f    r7.3<0;1,0>:f     acc0.0<1;1,0>:f 
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        mov (8|M0)               r41.0<1>:ud   r39.0<1;1,0>:f                   {A@1}
        add (8|M0)               r42.0<1>:d    r41.0<1;1,0>:d    r34.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r42.0<1;1,0>:d    r2.2<0;1,0>:uw   {Compacted,I@1}
        mach (8|M0)              r42.0<1>:d    r42.0<1;1,0>:d    r2.1<0;1,0>:d    {Compacted}
        add (8|M0)               r42.0<1>:d    r30.0<1;1,0>:d    -r42.0<1;1,0>:d  {Compacted,I@1}
        cmp (8|M0)    (ge)f0.1   r44.0<1>:ud   r42.0<1;1,0>:ud   r2.1<0;1,0>:ud   {I@1}
        add3 (8|M0)              r43.0<1>:d    r41.0<1;0>:d      r34.0<1;0>:d      -r44.0<1>:d      {I@1}
        goto (8|M0)                          L1352                  L1384                
L1352:
        join (8|M0)                          L1384                                
L1368:
        mov (8|M0)               r43.0<1>:d    -1:w                              
L1384:
        join (8|M0)                          L1400                                
L1400:
        shr (8|M0)               r45.0<1>:ud   r29.0<1;1,0>:ud   4:w              
        shr (8|M0)               r53.0<1>:ud   r43.0<1;1,0>:ud   4:w               {I@3}
        mul (8|M0)               acc0.0<1>:ud  r45.0<1;1,0>:ud   r1.10<0;1,0>:uw  {I@2}
        mach (8|M0)              r49.0<1>:ud   r45.0<1;1,0>:ud   r1.5<0;1,0>:ud   {AccWrEn,Compacted}
        shl (8|M0)               r52.0<1>:d    r29.0<1;1,0>:d    2:w               {Compacted}
        mov (8|M0)               r48.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mul (8|M0)               acc0.0<1>:ud  r53.0<1;1,0>:ud   r1.10<0;1,0>:uw  {I@5}
        mach (8|M0)              r56.0<1>:ud   r53.0<1;1,0>:ud   r1.5<0;1,0>:ud   {AccWrEn,Compacted}
        shl (8|M0)               r60.0<1>:d    r43.0<1;1,0>:d    2:w               {Compacted}
        mov (8|M0)               r55.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               acc0.0<1>:d   r48.0<1;1,0>:d    r9.0<0;1,0>:d    {I@5}
        add (8|M0)               acc2.0<1>:d   r55.0<1;1,0>:d    r9.0<0;1,0>:d    {I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        and (8|M0)               r52.0<1>:d    r52.0<1;1,0>:d    60:w               {Compacted}
        and (8|M0)               r60.0<1>:d    r60.0<1;1,0>:d    60:w               {Compacted}
        shl (8|M0)               r50.0<1>:d    acc0.0<1;1,0>:d   6:w              
        shl (8|M0)               r58.0<1>:d    acc2.0<1;1,0>:d   6:w              
        add3 (8|M0)              r52.0<1>:d    r2.2<0;0>:d       r50.0<1;0>:d      r52.0<1>:d       {I@2}
        add3 (8|M0)              r60.0<1>:d    r2.2<0;0>:d       r58.0<1;0>:d      r60.0<1>:d       {I@2}
        send.ugm (8|M0)          r51      r52     null:0  a0.0        0x22100500           {ExBSO,A@2,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r57      r60     null:0  a0.0        0x22100500           {ExBSO,A@1,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     add (1|M0)               r7.4<1>:d     r3.6<0;1,0>:d     1:w              
(W)     mul (1|M0)               acc0.0<1>:d   r3.7<0;1,0>:d     r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r59.0<1>:d    r3.7<0;1,0>:d     r1.7<0;1,0>:d   
(W)     mul (1|M0)               acc0.0<1>:d   r7.4<0;1,0>:d     r1.12<0;1,0>:uw  {I@3}
(W)     mach (1|M0)              r61.0<1>:d    r7.4<0;1,0>:d     r1.6<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     add3 (1|M0)              r7.5<1>:d     r59.0<0;0>:d      r61.0<0;0>:d      r3.1<0>:d        {I@2}
(W)     mov (8|M0)               r127.0<1>:f   r3.0<1;1,0>:f                    {Compacted}
(W)     shl (1|M0)               r8.7<1>:d     r7.5<0;1,0>:d     6:w               {I@1}
        mov (8|M0)               r47.0<1>:f    r49.0<1;1,0>:f                   {Compacted}
(W)     add3 (1|M0)              r64.0<1>:d    r2.3<0;0>:d       r8.7<0;0>:d       64:w               {I@1}
        mov (8|M0)               r54.0<1>:f    r56.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r62.0<2>:ud   r51.0<1;1,0>:ud                  {$3.dst}
        mov (8|M0)               r62.1<2>:ud   r57.0<1;1,0>:ud                  {$4.dst}
(W)     send.ugm (1|M0)          null     r64     r62:2   a0.0        0x2200C704           {ExBSO,A@1,$5} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,F@3}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT} // wr:1+0, rd:0; end of thread
L1912:
(W)     mov (16|M0)              null<1>:ud    0x4CB16FFE:ud                             
(W)     mov (16|M0)              null<1>:ud    0xFB4A705C:ud                             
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
