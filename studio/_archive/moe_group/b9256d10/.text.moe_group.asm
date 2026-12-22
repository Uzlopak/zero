// Capacity bit 31 requests an active list. Prefix sums in the low half
// count padded rows and those in the high half count 64-entry tiles.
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
(W)     mov (8|M0)               r17.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     shr (1|M0) r70.0<1>:ud r5.2<0;1,0>:ud 31:w {A@1}
(W)     and (1|M0) r5.2<1>:ud r5.2<0;1,0>:ud 0x7FFFFFFF:ud {A@1}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r5.3<0;1,0>:d     0:w               {A@1}
(~f1.1) goto (8|M0)                          L368                  L368                
L336:
(W)     mov (1|M0)               r30.0<1>:d    8:w                              
        goto (8|M0)                          L368                  L728                
L368:
        join (8|M0)                          L728                                
L384:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r5.6<1>:f     r5.3<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r10.0<1>:f    0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r9.0<1>:f     r5.6<0;1,0>:f                    {@2,$3}
(W)     mov (1|M0)               r8.0<1>:f     0x800:uw                             
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mad (1|M0)               r11.0<1>:f    r9.0<0;0>:f       r10.0<0;0>:f      r9.0<0>:f        {Compacted,F@2}
(W)     mov (1|M0)               r6.0<1>:ud    r5.6<0;1,0>:f                   
(W)     mov (1|M0)               r13.0<1>:ud   r8.0<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r12.0<1>:f    r8.0<0;1,0>:f     r11.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r7.0<1>:d     r5.3<0;1,0>:d     -r6.0<0;1,0>:d   {Compacted,I@2}
(W)     add (1|M0)               r7.1<1>:d     -r13.0<0;1,0>:d   2048:w               {I@2}
(W)     mov (1|M0)               r14.0<1>:ud   r12.0<0;1,0>:f                   {F@1}
(W)     mov (1|M0)               r16.0<1>:f    r7.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r16.1<1>:f    r7.1<0;1,0>:ud                   {Compacted,I@2}
(W)     mov (1|M0)               r18.0<1>:f    r14.0<0;1,0>:ud                  {Compacted,I@1}
(W)     mad (1|M0)               r19.0<1>:f    r8.0<0;0>:f       r18.0<0;0>:f      -r5.6<0>:f       {Compacted,F@1}
(W)     mad (1|M0)               r20.0<1>:f    r16.1<0;0>:f      r18.0<0;0>:f      -r16.0<0>:f      {Compacted}
(W)     add (1|M0)               r21.0<1>:f    r19.0<0;1,0>:f    r20.0<0;1,0>:f   {Compacted,F@1}
(W)     mul (1|M0)               r22.0<1>:f    r11.0<0;1,0>:f    r21.0<0;1,0>:f   {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r23.0<1>:ud   r22.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r24.0<1>:d    r23.0<0;1,0>:d    r14.0<0;1,0>:d   {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r24.0<0;1,0>:d    r5.6<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r25.0<1>:d    r24.0<0;1,0>:d    r5.3<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r26.0<1>:d    -r25.0<0;1,0>:d   2048:w               {I@1}
(W)     cmp (1|M0)    (ge)f1.0   r28.0<1>:ud   r26.0<0;1,0>:ud   r5.3<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r29.0<1>:d    r23.0<0;0>:d      r14.0<0;0>:d      -r28.0<0>:d      {I@1}
(W)     sel (1|M0)    (lt)f0.0   r30.0<1>:ud   r29.0<0;1,0>:ud   0x8:uw              {I@1}
L728:
        join (8|M0)                          L744                                
L744:
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r5.1<0;1,0>:ud    0x1:uw             
(f1.1)  goto (8|M0)                          L808                  L808                
L776:
(W)     mov (1|M0)               r30.1<1>:d    0:w                              
        goto (8|M0)                          L808                  L1184                
L808:
        join (8|M0)                          L1184                                
L824:
(W)     mov (1|M0)               f1.0<1>:uw    0x0:uw                             
(f1.0)  goto (8|M0)                          L1184                  L1184                
L856:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r5.6<1>:f     r5.1<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r10.0<1>:f    0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r9.0<1>:f     r5.6<0;1,0>:f                    {@2,$4}
(W)     mov (1|M0)               r8.0<1>:f     0xFFFFFFFF:ud                             
        sync.nop                             null                             {Compacted,$4.dst}
(W)     mad (1|M0)               r11.0<1>:f    r9.0<0;0>:f       r10.0<0;0>:f      r9.0<0>:f        {Compacted,F@2}
(W)     mov (1|M0)               r6.0<1>:ud    r5.6<0;1,0>:f                   
(W)     mov (1|M0)               r13.0<1>:ud   r8.0<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r12.0<1>:f    r8.0<0;1,0>:f     r11.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r7.0<1>:d     r5.1<0;1,0>:d     -r6.0<0;1,0>:d   {Compacted,I@2}
(W)     not (1|M0)               r7.1<1>:d     r13.0<0;1,0>:d                   {I@2}
(W)     mov (1|M0)               r14.0<1>:ud   r12.0<0;1,0>:f                   {F@1}
(W)     mov (1|M0)               r16.0<1>:f    r7.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r16.1<1>:f    r7.1<0;1,0>:ud                   {Compacted,I@2}
(W)     mov (1|M0)               r18.0<1>:f    r14.0<0;1,0>:ud                  {Compacted,I@1}
(W)     mad (1|M0)               r19.0<1>:f    r8.0<0;0>:f       r18.0<0;0>:f      -r5.6<0>:f       {Compacted,F@1}
(W)     mad (1|M0)               r20.0<1>:f    r16.1<0;0>:f      r18.0<0;0>:f      -r16.0<0>:f      {Compacted}
(W)     add (1|M0)               r21.0<1>:f    r19.0<0;1,0>:f    r20.0<0;1,0>:f   {Compacted,F@1}
(W)     mul (1|M0)               r22.0<1>:f    r11.0<0;1,0>:f    r21.0<0;1,0>:f   {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r23.0<1>:ud   r22.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r26.0<1>:d    r23.0<0;1,0>:d    r14.0<0;1,0>:d   {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r26.0<0;1,0>:d    r5.2<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r27.0<1>:d    r26.0<0;1,0>:d    r5.1<0;1,0>:d    {Compacted}
(W)     not (1|M0)               r28.0<1>:d    r27.0<0;1,0>:d                   {I@1}
(W)     cmp (1|M0)    (le)f0.0   r29.0<1>:ud   r5.1<0;1,0>:ud    r28.0<0;1,0>:ud  {I@1}
(W)     add3 (1|M0)              r30.1<1>:d    r26.0<0;0>:d      -r29.0<0;0>:d     1:w               {I@1}
L1184:
        join (8|M0)                          L1200                                
L1200:
        mov (8|M0)               r31.0<1>:d    r1.0<1;1,0>:uw                   {$0.dst}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r5.0<0;1,0>:d     0:w              
(W)     mul (8|M0)               acc0.0<1>:d   r5.2<0;1,0>:d     r31.0<2;1,0>:uw  {Compacted,I@2}
        mach (8|M0)              r2.0<1>:d     r5.2<0;1,0>:d     r31.0<1;1,0>:d   {Compacted}
        sync.nop                             null                             {Compacted,$1.dst}
        shl (8|M0)               r3.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        addc (8|M0)              r32.0<1>:ud   r3.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        add3 (8|M0)              r33.0<1>:ud   acc0.0<1;0>:ud    r2.0<1;0>:ud      r4.5<0>:ud       {I@2}
(~f0.1) goto (8|M0)                          L1360                  L1360                
L1320:
        mov (8|M0)               r34.0<1>:f    r32.0<1;1,0>:f                   {Compacted,I@3}
        mov (8|M0)               r38.0<1>:d    r33.0<1;1,0>:d                   {I@2}
        goto (8|M0)                          L1360                  L3640                
L1360:
        join (8|M0)                          L3640                                
L1376:
(W)     mul (1|M0)               acc0.0<1>:d   r5.3<0;1,0>:d     r30.0<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r37.0<1>:d    r5.3<0;1,0>:d     r30.0<0;1,0>:d   {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r30.0<0;1,0>:d    r31.0<2;1,0>:uw  {Compacted}
        mach (8|M0)              r39.0<1>:d    r30.0<0;1,0>:d    r31.0<1;1,0>:d   {Compacted}
(W)     shl (1|M0)               r30.2<1>:d    r30.0<0;1,0>:d    5:w               {Compacted}
        mov (8|M0)               r35.0<2>:d    r32.0<1;1,0>:d                  
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r5.3<0;1,0>:ud    0x800:uw             
(W)     mov (1|M0)               r30.3<1>:d    r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r30.4<1>:d    r4.1<0;1,0>:d                   
(W)     mov (1|M0)               r30.5<1>:d    0:w                              
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r37.0<0;1,0>:ud   r31.0<1;1,0>:ud  {I@7}
        shl (8|M0)               r48.0<1>:d    r39.0<1;1,0>:d    4:w               {Compacted,I@7}
        mov (8|M0)               r35.1<2>:d    r33.0<1;1,0>:d                  
L1536:
(W)     add (1|M0)               r2.0<1>:d     r5.0<0;1,0>:d     -r30.5<0;1,0>:d  {Compacted,I@4}
        sync.nop                             null                             {Compacted,$6.src}
(W)     sel (1|M0)    (lt)f0.0   r3.0<1>:ud    r30.2<0;1,0>:ud   r2.0<0;1,0>:ud   {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r5.2<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r40.0<1>:d    r3.0<0;1,0>:d     r5.1<0;1,0>:d    {Compacted}
(~f1.0) goto (8|M0)                          L2000                  L2000                
L1600:
        mov (8|M0)               r41.0<1>:d    r31.0<1;1,0>:d                  
L1616:
        add (8|M0)               r42.0<1>:d    r41.0<1;1,0>:d    r5.3<0;1,0>:d    {Compacted,I@1}
        shl (8|M0)               r2.0<1>:d     r41.0<1;1,0>:d    2:w               {Compacted,$7.src}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r42.0<1;1,0>:ud   r37.0<0;1,0>:ud  {I@2}
        mov (8|M0)               r3.0<1>:d     0:w                              
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     268435456:d               {I@3}
        send.slm (8|M0)          null     r2      r3:1    0x0            0x02000504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32.a32
(~f0.0) goto (8|M0)                          L1744                  L1744                
L1712:
        mov (8|M0)               r41.0<1>:d    r42.0<1;1,0>:d                  
(W)     jmpi                                 L1616                                
L1744:
        join (8|M0)                          L2000                                
L1760:
(W)     mov (1|M0)               f0.0<2>:uw    0xFFFFFFFF:ud                             
(~f0.0) goto (8|M0)                          L2000                  L2000                
L1792:
        mov (8|M0)               r43.0<1>:d    r31.0<1;1,0>:d                  
L1808:
        add (8|M0)               r44.0<1>:d    r43.0<1;1,0>:d    r5.3<0;1,0>:d    {Compacted,I@1}
        sync.nop                             null                             {Compacted,$8.src}
        shl (8|M0)               r2.0<1>:d     r43.0<1;1,0>:d    4:w               {Compacted,$7.src}
(W)     mov (4|M0)               r3.0<1>:d     0:w                              
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r44.0<1;1,0>:ud   r37.0<0;1,0>:ud  {I@3}
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     268443648:d               {I@3}
        mov (8|M0)               r6.0<1>:f     r3.0<0;1,0>:f                    {Compacted,I@3}
        mov (8|M0)               r7.0<1>:d     r3.1<0;1,0>:d                    {$5.src}
        mov (8|M0)               r8.0<1>:d     r3.2<0;1,0>:d                   
        mov (8|M0)               r9.0<1>:d     r3.3<0;1,0>:d                   
        send.slm (8|M0)          null     r2      r6:4    0x0            0x02003504           {A@1,$8} // wr:1+4, rd:0; store.slm.d32x4.a32
(~f0.0) goto (8|M0)                          L2000                  L2000                
L1968:
        mov (8|M0)               r43.0<1>:d    r44.0<1;1,0>:d                  
(W)     jmpi                                 L1808                                
L2000:
        join (8|M0)                          L3592                                
L2016:
        sync.allrd                           ($7,$8)                
(W)     send.slm (1|M0)          r2       r17     null:0  0x0            0x0210001F           {$9} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r17.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$9.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$10} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r40.0<0;1,0>:ud   r31.0<1;1,0>:ud 
(~f0.0) goto (8|M0)                          L2744                  L2744                
L2152:
        mov (8|M0)               r45.0<1>:d    r31.0<1;1,0>:d                  
L2168:
(W)     mul (8|M0)               acc0.0<1>:ud  r30.1<0;1,0>:ud   r45.0<2;1,0>:uw  {I@1}
        mach (8|M0)              r2.0<1>:d     r30.1<0;1,0>:ud   r45.0<1;1,0>:ud  {AccWrEn}
(f1.1)  sel (8|M0)               r46.0<1>:d    r2.0<1;1,0>:d     r45.0<1;1,0>:d   {I@1}
        sync.nop                             null                             {Compacted,$11.src}
        add (8|M0)               r8.0<1>:d     r30.5<0;1,0>:d    r46.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r46.0<1;1,0>:d    r5.2<0;1,0>:uw   {Compacted}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     1:w               {Compacted,I@2}
        mach (8|M0)              r3.0<1>:d     r46.0<1;1,0>:d    r5.1<0;1,0>:d    {Compacted,$10.src}
(W)     mul (8|M0)               acc0.0<1>:d   r8.0<1;1,0>:d     r5.2<0;1,0>:uw   {Compacted,I@2}
        mach (8|M0)              r8.0<1>:d     r8.0<1;1,0>:d     r5.1<0;1,0>:d    {Compacted}
        add (8|M0)               r47.0<1>:d    r45.0<1;1,0>:d    -r3.0<1;1,0>:d   {Compacted,I@3}
        add3 (8|M0)              r8.0<1>:d     r8.0<1;0>:d       r45.0<1;0>:d      -r3.0<1>:d       {I@2}
        shl (8|M0)               r9.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        addc (8|M0)              r10.0<1>:ud   r9.0<1;1,0>:ud    r30.3<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r15.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r30.4<0>:ud      {I@1}
        mov (8|M0)               r15.0<2>:d    r10.0<1;1,0>:d                  
        send.ugm (8|M0)          r49      r15     null:0  0x0            0x04100580           {A@1,$12} // wr:2+0, rd:1; load.ugm.d32.a64
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r49.0<1;1,0>:ud   r5.3<0;1,0>:ud   {$12.dst}
(~f0.0) goto (8|M0)                          L2656                  L2656                
L2416:
(W)     mul (8|M0)               acc0.0<1>:d   r49.0<1;1,0>:d    r30.0<0;1,0>:uw  {Compacted}
        shr (8|M0)               r3.0<1>:ud    r46.0<1;1,0>:ud   5:w              
        mach (8|M0)              r2.0<1>:d     r49.0<1;1,0>:d    r30.0<0;1,0>:d   {Compacted}
        shr (8|M0)               r6.0<1>:ud    r46.0<1;1,0>:ud   1:w              
        shl (8|M0)               r7.0<1>:d     r46.0<1;1,0>:d    2:w               {Compacted,$5.src}
        add (8|M0)               r3.0<1>:d     r2.0<1;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@3}
        and (8|M0)               r8.0<1>:d     r46.0<1;1,0>:d    31:w               {Compacted}
(W)     mov (1|M0)               r9.0<1>:hf    0x1:hf                             
(W)     mov (1|M0)               r12.0<1>:f    2.52682e-29:f                              
        and (8|M0)               acc0.0<1>:d   r6.0<1;1,0>:d     2147483644:d               {I@4}
        shl (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     4:w               {Compacted}
        and (8|M0)               acc2.0<1>:d   r7.0<1;1,0>:d     28:w               {Compacted,I@5}
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@5}
        shl (8|M0)               r8.0<1>:d     r9.0<0;1,0>:w     r8.0<1;1,0>:d    {A@2}
        add3 (8|M0)              r13.0<1>:d    r2.0<1;0>:d       acc0.0<1;0>:d     r12.0<0>:d       {A@1}
        shl (8|M0)               r7.0<1>:d     r47.0<1;1,0>:d    acc2.0<1;1,0>:d 
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     268435456:d               {I@4}
        send.slm (8|M0)          null     r3      r8:1    0x0            0x02000519           {A@1,$11} // wr:1+1, rd:0; atomic_or.slm.d32.a32
        send.slm (8|M0)          null     r13     r7:1    0x0            0x02000519           {$5} // wr:1+1, rd:0; atomic_or.slm.d32.a32
L2656:
        join (8|M0)                          L2744                                
L2672:
        add (8|M0)               r50.0<1>:d    r45.0<1;1,0>:d    r5.3<0;1,0>:d    {Compacted}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r50.0<1;1,0>:ud   r40.0<0;1,0>:ud  {I@1}
(~f0.0) goto (8|M0)                          L2744                  L2744                
L2712:
        mov (8|M0)               r45.0<1>:d    r50.0<1;1,0>:d                  
(W)     jmpi                                 L2168                                
L2744:
        join (8|M0)                          L3592                                
L2760:
(W)     send.slm (1|M0)          r2       r17     null:0  0x0            0x0210001F           {$13} // wr:1+0, rd:1; fence.slm.none.group
        sync.nop                             null                             {Compacted,$11.src}
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$10.src}
(W)     mov (2|M0)               r3.10<1>:ub   r17.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$13.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$14} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(f0.1)  goto (8|M0)                          L3440                  L3440                
L2872:
(W)     mov (1|M0)               r30.6<1>:d    0:w                              
L2888:
        add (8|M0)               acc0.0<1>:d   r39.0<1;1,0>:d    r30.6<0;1,0>:d   {I@1}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w              
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     268435456:d               {I@1}
        send.slm (8|M0)          r51      r2      null:0  0x0            0x02100500           {A@1,$15} // wr:1+0, rd:1; load.slm.d32.a32
        cmp (8|M0)    (eq)f0.0   null<1>:d     r51.0<1;1,0>:d    0:w               {Compacted,$15.dst}
(f0.0)  goto (8|M0)                          L3376                  L3376                
L2976:
(W)     shl (1|M0)               r30.7<1>:d    r30.6<0;1,0>:d    5:w              
L2992:
        bfrev (8|M0)             r2.0<1>:d     r51.0<1;1,0>:d                  
(W)     mov (1|M0)               r12.0<1>:f    2.52682e-29:f                              
        lzd (8|M0)               r8.0<1>:ud    r2.0<1;1,0>:ud                   {I@1}
        add (8|M0)               r16.0<1>:d    r51.0<1;1,0>:d    -1:w               {Compacted}
        add (8|M0)               r10.0<1>:d    r30.7<0;1,0>:d    r8.0<1;1,0>:d    {Compacted,I@2}
        add3 (8|M0)              r11.0<1>:d    r30.5<0;0>:d      r30.7<0;0>:d      r8.0<1>:d       
        shr (8|M0)               r10.0<1>:ud   r10.0<1;1,0>:ud   1:w               {I@2}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted}
        and (8|M0)               acc2.0<1>:d   r10.0<1;1,0>:d    2147483644:d               {I@2}
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     28:w               {Compacted,I@2}
        add3 (8|M0)              r10.0<1>:d    acc2.0<1;0>:d     r48.0<1;0>:d      r12.0<0>:d       {F@1}
(W)     mul (8|M0)               acc0.0<1>:d   r11.0<1;1,0>:d    r5.2<0;1,0>:uw   {Compacted}
        send.slm (8|M0)          r13      r10     null:0  0x0            0x02100500           {A@2,$0} // wr:1+0, rd:1; load.slm.d32.a32
        mach (8|M0)              r11.0<1>:d    r11.0<1;1,0>:d    r5.1<0;1,0>:d    {Compacted}
        addc (8|M0)              r14.0<1>:ud   r35.0<2;1,0>:ud   0x4:ud              {AccWrEn,Compacted}
        and (8|M0)    (eq)f0.0   r51.0<1>:d    r51.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted}
        mov (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r52.1<2>:ud   r15.0<1;1,0>:ud   r35.1<2;1,0>:ud  {I@1}
        shr (8|M0)               r13.0<1>:ud   r13.0<1;1,0>:ud   r8.0<1;1,0>:d    {$0.dst}
        mov (8|M0)               r52.0<2>:d    r14.0<1;1,0>:d                  
        and (8|M0)               acc0.0<1>:d   r13.0<1;1,0>:d    15:w               {Compacted,I@2}
        add (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    acc0.0<1;1,0>:d 
        send.ugm (8|M0)          null     r35     r11:1   0x0            0x04000584           {A@1,$1} // wr:2+1, rd:0; store.ugm.d32.a64
        mov (8|M0)               r35.0<2>:ud   r52.0<2;1,0>:ud                  {$1.src}
        mov (8|M0)               r35.1<2>:ud   r52.1<2;1,0>:ud                 
(f0.0)  goto (8|M0)                          L3376                  L3376                
L3328:
        mov (8|M0)               r35.0<2>:ud   r52.0<2;1,0>:ud                 
        mov (8|M0)               r35.1<2>:ud   r52.1<2;1,0>:ud                 
(W)     jmpi                                 L2992                                
L3376:
        join (8|M0)                          L3440                                
L3392:
(W)     add (1|M0)               r30.6<1>:d    r30.6<0;1,0>:d    1:w              
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r30.6<0;1,0>:ud   r30.0<0;1,0>:ud  {I@1}
(f0.0)  goto.b (8|M0)                        L3440                  L2888                
L3440:
        join (8|M0)                          L3592                                
L3456:
(W)     send.slm (1|M0)          r2       r17     null:0  0x0            0x0210001F           {$2} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$14.src}
(W)     mov (2|M0)               r3.10<1>:ub   r17.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$2.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$6} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     add (1|M0)               r30.5<1>:d    r30.5<0;1,0>:d    r30.2<0;1,0>:d  
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r30.5<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(f0.0)  goto.b (8|M0)                        L3592                  L1536                
L3592:
        join (8|M0)                          L3640                                
L3608:
        mov (8|M0)               r34.0<1>:d    r35.0<2;1,0>:d                  
        mov (8|M0)               r38.0<1>:d    r35.1<2;1,0>:d                  
L3640:
        join (8|M0)                          L3656                                
L3656:
        subb (8|M0)              r54.0<1>:ud   r34.0<1;1,0>:ud   r32.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
        add3 (8|M0)              r55.0<1>:ud   -acc0.0<1;0>:ud   r38.0<1;0>:ud     -r33.0<1>:ud     {I@3}
        cmp (8|M0)    (lt)f0.0   null<1>:d     r55.0<1;1,0>:d    0:w               {Compacted,I@1}
(f0.0)  goto (8|M0)                          L3776                  L3776                
L3704:
        sync.nop                             null                             {Compacted,$8.src}
        shl (8|M0)               r2.0<1>:d     r55.0<1;1,0>:d    30:w               {Compacted,$7.src}
        sync.allrd                           ($6,$11,$14)                
        shr (8|M0)               r3.0<1>:ud    r54.0<1;1,0>:ud   2:w               {$10.src}
        or (8|M0)                r56.0<1>:d    r3.0<1;1,0>:d     r2.0<1;1,0>:d    {Compacted,I@1}
        goto (8|M0)                          L3776                  L3872                
L3776:
        join (8|M0)                          L3872                                
L3792:
        sync.nop                             null                             {Compacted,$8.src}
        addc (8|M0)              r2.0<1>:ud    r54.0<1;1,0>:ud   0x3:ud              {AccWrEn,Compacted,$7.src}
        sync.allrd                           ($6,$11,$14)                
        add (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud  r55.0<1;1,0>:ud  {$10.src}
        shr (8|M0)               r2.0<1>:ud    r2.0<1;1,0>:ud    2:w               {I@2}
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     30:w               {Compacted,I@2}
        or (8|M0)                r56.0<1>:d    r2.0<1;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@1}
L3872:
        join (8|M0)                          L3888                                
L3888:
        shl (8|M0)               r57.0<1>:d    r31.0<1;1,0>:d    2:w               {Compacted}
        sync.allrd                           ($8,$11)                
        add (8|M0)               r8.0<1>:d     r56.0<1;1,0>:d    7:w               {Compacted,I@3}
        sync.nop                             null                             {Compacted,$7.src}
        addc (8|M0)              r2.0<1>:ud    r4.2<0;1,0>:ud    r57.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
        and (8|M0)               r58.0<1>:d    r8.0<1;1,0>:d     -8:w               {Compacted,I@2}
(W)     mov (8|M0)               r9.0<1>:d     0:w                              
        sync.allrd                           ($6,$14)                
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$10.src}
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r70.0<0;1,0>:ud 0:ud
(W&f0.0) jmpi LregularScan
        add (8|M0) r71.0<1>:ud r56.0<1;1,0>:ud 63:w
        shr (8|M0) r71.0<1>:ud r71.0<1;1,0>:ud 6:w {I@1}
        shl (8|M0) r72.0<1>:ud r71.0<1;1,0>:ud 16:w {I@1}
        or (8|M0) r58.0<1>:ud r58.0<1;1,0>:ud r72.0<1;1,0>:ud {I@1}
        sync.nop null {A@1}
LregularScan:
        mov (8|M0)               r9.0<1>:f     r58.0<1;1,0>:f                   {Compacted,A@2}
(W)     mul (1|M0)               acc0.0<1>:d   r5.4<0;1,0>:d     r5.6<0;1,0>:uw  
(W)     mach (1|M0)              r11.0<1>:d    r5.4<0;1,0>:d     r5.3<0;1,0>:d   
(W)     mov (1|M0)               r10.0<1>:d    0:w                              
(W)     mov (4|M0)               r10.1<1>:d    r9.0<1;1,0>:d                    {F@1}
(W)     mov (2|M0)               r10.5<1>:d    r9.4<1;1,0>:d                   
(W)     mov (1|M0)               r10.7<1>:d    r9.6<0;1,0>:d                   
(W)     mul (1|M0)               acc0.0<1>:d   r11.0<0;1,0>:d    r5.10<0;1,0>:uw  {Compacted,I@5}
(W)     add (4|M0)               r10.1<2>:d    r10.0<2;1,0>:d    r10.1<2;1,0>:d   {I@2}
(W)     mach (1|M0)              r61.0<1>:d    r11.0<0;1,0>:d    r5.5<0;1,0>:d    {Compacted}
(W)     add (2|M0)               r10.2<4>:d    r10.2<4;1,0>:d    r10.1<4;1,0>:d   {I@2}
(W)     and (1|M0)               r40.5<1>:d    r61.0<0;1,0>:d    7:w               {Compacted,I@2}
(W)     add (2|M0)               r10.3<4>:d    r10.3<4;1,0>:d    r10.1<4;1,0>:d   {I@2}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r40.5<0;1,0>:d    0:w               {I@2}
(W)     mov (1|M0)               r37.4<2>:b    r17.8<0;1,0>:b                  
        add (8|M0)               r6.1<2>:ud    r3.0<1;1,0>:ud    r4.3<0;1,0>:ud   {$5.src}
(W)     add (4|M0)               r10.4<1>:d    r10.3<0;1,0>:d    r10.4<1;1,0>:d   {I@4}
        mov (8|M0)               r6.0<2>:d     r2.0<1;1,0>:d                   
(W)     mov (8|M0)               r60.0<1>:w    0x76543210:v                              
        send.ugm (8|M0)          null     r6      r56:1   0x0            0x04000584           {A@2,$3} // wr:2+1, rd:0; store.ugm.d32.a64
(W)     mov (1|M0)               r37.2<1>:d    r37.4<0;1,0>:ub                 
        mov (8|M0)               r59.0<1>:f    r10.0<1;1,0>:f                   {Compacted}
(~f1.1) goto (8|M0)                          L4344                  L4344                
L4312:
(W)     mov (1|M0)               r37.3<1>:d    7:w                              
        goto (8|M0)                          L4344                  L4424                
L4344:
        join (8|M0)                          L4424                                
L4360:
(W)     add (1|M0)               r2.0<1>:d     r61.0<0;1,0>:d    7:w               {Compacted}
(W)     shr (1|M0)               r40.4<1>:ud   r2.0<0;1,0>:ud    3:w               {I@1}
(W)     add (2|M0)               r3.0<1>:d     r40.4<1;1,0>:d    -1:w               {Compacted,I@1}
(W)     cmp (1|M0)    (gt)f1.0   null<1>:ud    r3.0<0;1,0>:ud    r37.2<0;1,0>:ud  {I@1}
(W&~f1.0) sel (1|M0)             r37.3<1>:d    r3.1<0;1,0>:d     7:w              
L4424:
        join (8|M0)                          L4440                                
L4440:
        cmp (8|M0)    (eq)f0.1   null<1>:d     r37.3<0;1,0>:d    r60.0<1;1,0>:uw  {I@2}
(~f0.1) goto (8|M0)                          L4536                  L4536                
L4472:
(W)     shl (1|M0)               r3.0<1>:d     r37.2<0;1,0>:d    2:w               {Compacted}
        add (8|M0)               r2.0<1>:d     r59.0<1;1,0>:d    r58.0<1;1,0>:d   {Compacted,F@1}
        sync.nop                             null                             {Compacted,$3.src}
(W)     or (1|M0)                r6.0<1>:d     r3.0<0;1,0>:d     0xA000:uw              {I@2}
        mov (8|M0)               r7.0<1>:f     r6.0<0;1,0>:f                    {Compacted,I@1}
        send.slm (8|M0)          null     r7      r2:1    0x0            0x02000504           {A@1,$4} // wr:1+1, rd:0; store.slm.d32.a32
L4536:
        join (8|M0)                          L4552                                
L4552:
        sync.nop                             null                             {Compacted,$4.src}
(W)     send.slm (1|M0)          r2       r17     null:0  0x0            0x0210001F           {$5} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r17.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$5.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$6} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     cmp (8|M0)    (eq)f0.0   null<1>:w     r37.4<0;1,0>:b    0:w              
(~f0.0) goto (8|M0)                          L4712                  L4712                
L4680:
(W)     mov (1|M0)               r37.4<1>:d    0:w                              
        goto (8|M0)                          L4712                  L4880                
L4712:
        join (8|M0)                          L4880                                
L4728:
(W)     mov (2|M0)               r60.4<1>:d    0:w                              
L4744:
(W)     shl (1|M0)               r2.0<1>:d     r60.4<0;1,0>:d    2:w               {Compacted,I@1}
(W)     add (1|M0)               r60.4<1>:d    r60.4<0;1,0>:d    1:w              
        sync.nop                             null                             {Compacted,$6.src}
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     0xA000:uw              {I@2}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r60.4<0;1,0>:ud   r37.2<0;1,0>:ud  {I@2}
        sync.nop                             null                             {Compacted,$3.src}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$7} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     add (1|M0)               r60.5<1>:d    r60.5<0;1,0>:d    r6.0<0;1,0>:d    {$7.dst}
(W)     mov (1|M0)               r37.4<1>:d    r60.5<0;1,0>:d                   {I@1}
(f0.1)  goto.b (8|M0)                        L4880                  L4744                
L4880:
        join (8|M0)                          L4896                                
L4896:
        addc (8|M0)              r3.0<1>:ud    r4.6<0;1,0>:ud    r57.0<1;1,0>:ud  {AccWrEn,Compacted,$6.src}
        add (8|M0)               r2.0<1>:d     r37.4<0;1,0>:d    r59.0<1;1,0>:d   {Compacted,I@4}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$3.src}
(W)     mov (8|M0)               r127.0<1>:f   r17.0<1;1,0>:f                   {Compacted}
        add (8|M0)               r7.1<2>:ud    r6.0<1;1,0>:ud    r4.7<0;1,0>:ud   {I@1}
        mov (8|M0)               r7.0<2>:d     r3.0<1;1,0>:d                   
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r70.0<0;1,0>:ud 0:ud {A@1}
(W&f0.0) jmpi LstoreStarts
        shr (8|M0) r73.0<1>:ud r2.0<1;1,0>:ud 16:w
        and (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud 0xFFFF:ud {I@1}
// Word N is the number of descriptors. Only the last expert publishes it.
        add (8|M0) r74.0<1>:ud r73.0<1;1,0>:ud r71.0<1;1,0>:ud {I@2}
(W)     shl (1|M0) r75.0<1>:ud r5.3<0;1,0>:ud 2:w
        add (8|M0) r76.0<1>:ud r31.0<1;1,0>:ud 1:w
        addc (8|M0) r78.0<2>:ud r4.6<0;1,0>:ud r75.0<0;1,0>:ud {AccWrEn,I@2}
        add (8|M0) r78.1<2>:ud acc0.0<1;1,0>:ud r4.7<0;1,0>:ud {I@1}
        cmp (8|M0) (eq)f0.0 null<1>:ud r76.0<1;1,0>:ud r5.3<0;1,0>:ud {I@3}
(f0.0)  send.ugm (8|M0) null r78 r74:1 0x0 0x04000584 {A@2,$9}
// Each lane owns one expert. Pack its ID, padded eight-row origin and remaining list count.
        add (8|M0) r73.0<1>:ud r73.0<1;1,0>:ud r5.3<0;1,0>:ud
        shl (8|M0) r80.0<1>:ud r56.0<1;1,0>:ud 21:w
        shl (8|M0) r73.0<1>:ud r73.0<1;1,0>:ud 2:w {I@2}
        or (8|M0) r80.0<1>:ud r80.0<1;1,0>:ud r31.0<1;1,0>:ud {I@2}
        shl (8|M0) r86.0<1>:ud r2.0<1;1,0>:ud 7:w
        or (8|M0) r80.0<1>:ud r80.0<1;1,0>:ud r86.0<1;1,0>:ud {I@1}
        mov (8|M0) r81.0<1>:ud 0:ud
LemitTile:
        cmp (8|M0) (lt)f0.0 null<1>:ud r81.0<1;1,0>:ud r71.0<1;1,0>:ud {A@1}
(W)     and (1|M0) r82.0<1>:ud f0.0<0;1,0>:uw 255:uw {A@1}
(W)     cmp (1|M0) (eq)f0.1 null<1>:ud r82.0<0;1,0>:ud 0:ud {I@1}
(W&f0.1) jmpi LstoreStarts
        add (8|M0) r73.0<1>:ud r73.0<1;1,0>:ud 4:w
        addc (8|M0) r84.0<2>:ud r4.6<0;1,0>:ud r73.0<1;1,0>:ud {AccWrEn,I@1}
        add (8|M0) r84.1<2>:ud acc0.0<1;1,0>:ud r4.7<0;1,0>:ud {I@1}
(f0.0)  send.ugm (8|M0) null r84 r80:1 0x0 0x04000584 {A@1,$10}
        add (8|M0) r81.0<1>:ud r81.0<1;1,0>:ud 1:w
        add (8|M0) r80.0<1>:ud r80.0<1;1,0>:ud 0xF8002000:ud {$10.src}
(W)     jmpi LemitTile
LstoreStarts:
        send.ugm (8|M0)          null     r7      r2:1    0x0            0x04000584           {A@1,$8} // wr:2+1, rd:0; store.ugm.d32.a64
        sync.nop                             null                             {Compacted,F@1}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT} // wr:1+0, rd:0; end of thread
L5000:
(W)     mov (16|M0)              null<1>:ud    0xC0697833:ud                             
(W)     mov (16|M0)              null<1>:ud    0x9F134C5A:ud                             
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
