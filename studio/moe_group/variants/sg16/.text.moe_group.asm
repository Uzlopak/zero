// sg16: the shipped kernel compiled as SIMD16 (intel_reqd_sub_group_size(16), logical; the hardware runs SIMD8).
// Compiler output from the shipped .cl with only that attribute changed; not hand-edited.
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
(W)     mov (8|M0)               r23.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     cmp (16|M0)   (eq)f1.1   null<1>:d     r5.3<0;1,0>:d     0:w               {A@1}
(~f1.1) goto (16|M0)                         L368                  L368                
L336:
(W)     mov (1|M0)               r24.0<1>:d    8:w                              
        goto (16|M0)                         L368                  L776                
L368:
        join (16|M0)                         L776                                
L384:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r5.6<1>:f     r5.3<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r3.3<1>:f     0xB4C00000:f                               {Compacted,$1.dst}
(W)     math.inv (1|M0)          r5.7<1>:f     r5.6<0;1,0>:f                    {@2,$3}
(W)     mov (1|M0)               r3.2<1>:f     0x800:uw                             
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mad (1|M0)               r6.0<1>:f     r5.7<0;0>:f       r3.3<0;0>:f       r5.7<0>:f        {F@2}
(W)     mov (1|M0)               r2.0<1>:ud    r5.6<0;1,0>:f                    {$0.dst}
(W)     mov (1|M0)               r6.2<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r6.1<1>:f     r3.2<0;1,0>:f     r6.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r5.3<0;1,0>:d     -r2.0<0;1,0>:d   {Compacted,I@2}
(W)     add (1|M0)               r3.1<1>:d     -r6.2<0;1,0>:d    2048:w               {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    r6.1<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r8.0<1>:f     r3.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r8.1<1>:f     r3.1<0;1,0>:ud                   {Compacted,I@2}
(W)     mov (1|M0)               r7.1<1>:f     r7.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r2.0<1>:f     r3.2<0;0>:f       r7.1<0;0>:f       -r5.6<0>:f       {F@1}
(W)     mad (1|M0)               r2.1<1>:f     r8.1<0;0>:f       r7.1<0;0>:f       -r8.0<0>:f      
(W)     add (1|M0)               r9.0<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r10.0<1>:f    r6.0<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r11.0<1>:ud   r10.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r11.1<1>:d    r11.0<0;1,0>:d    r7.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r11.1<0;1,0>:d    r5.6<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r12.0<1>:d    r11.1<0;1,0>:d    r5.3<0;1,0>:d   
(W)     add (1|M0)               r13.0<1>:d    -r12.0<0;1,0>:d   2048:w               {I@1}
(W)     cmp (1|M0)    (ge)f1.0   r16.0<1>:ud   r13.0<0;1,0>:ud   r5.3<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r14.0<1>:d    r11.0<0;0>:d      r7.0<0;0>:d       -r16.0<0>:d      {I@1}
(W)     sel (1|M0)    (lt)f0.0   r24.0<1>:ud   r14.0<0;1,0>:ud   0x8:uw              {I@1}
L776:
        join (16|M0)                         L792                                
L792:
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r5.1<0;1,0>:ud    0x1:uw             
(f1.1)  goto (16|M0)                         L856                  L856                
L824:
(W)     mov (1|M0)               r24.1<1>:d    0:w                              
        goto (16|M0)                         L856                  L1264                
L856:
        join (16|M0)                         L1264                                
L872:
(W)     mov (1|M0)               f1.0<1>:uw    0x0:uw                             
(f1.0)  goto (16|M0)                         L1264                  L1264                
L904:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r5.6<1>:f     r5.1<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r3.3<1>:f     0xB4C00000:f                               {Compacted,$1.dst}
(W)     math.inv (1|M0)          r5.7<1>:f     r5.6<0;1,0>:f                    {@2,$4}
(W)     mov (1|M0)               r3.2<1>:f     0xFFFFFFFF:ud                             
        sync.nop                             null                             {Compacted,$4.dst}
(W)     mad (1|M0)               r6.0<1>:f     r5.7<0;0>:f       r3.3<0;0>:f       r5.7<0>:f        {F@2}
(W)     mov (1|M0)               r2.0<1>:ud    r5.6<0;1,0>:f                    {$0.dst}
(W)     mov (1|M0)               r6.2<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r6.1<1>:f     r3.2<0;1,0>:f     r6.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r5.1<0;1,0>:d     -r2.0<0;1,0>:d   {Compacted,I@2}
(W)     not (1|M0)               r3.1<1>:d     r6.2<0;1,0>:d                    {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    r6.1<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r8.0<1>:f     r3.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r8.1<1>:f     r3.1<0;1,0>:ud                   {Compacted,I@2}
(W)     mov (1|M0)               r7.1<1>:f     r7.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r2.0<1>:f     r3.2<0;0>:f       r7.1<0;0>:f       -r5.6<0>:f       {F@1}
(W)     mad (1|M0)               r2.1<1>:f     r8.1<0;0>:f       r7.1<0;0>:f       -r8.0<0>:f      
(W)     add (1|M0)               r9.0<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r10.0<1>:f    r6.0<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r11.0<1>:ud   r10.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r14.0<1>:d    r11.0<0;1,0>:d    r7.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r14.0<0;1,0>:d    r5.2<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r12.0<1>:d    r14.0<0;1,0>:d    r5.1<0;1,0>:d    {Compacted}
(W)     not (1|M0)               r13.0<1>:d    r12.0<0;1,0>:d                   {I@1}
(W)     cmp (1|M0)    (le)f0.0   r16.0<1>:ud   r5.1<0;1,0>:ud    r13.0<0;1,0>:ud  {I@1}
(W)     add3 (1|M0)              r24.1<1>:d    r14.0<0;0>:d      -r16.0<0;0>:d     1:w               {I@1}
L1264:
        join (16|M0)                         L1280                                
L1280:
        mov (16|M0)              r26.0<1>:d    r1.0<1;1,0>:uw                   {$0.dst}
(W)     mul (8|M0)               acc0.0<1>:d   r5.2<0;1,0>:d     r26.0<2;1,0>:uw  {Compacted,I@1}
        mach (8|M0)              r2.0<1>:d     r5.2<0;1,0>:d     r26.0<1;1,0>:d   {Compacted}
(W)     mul (8|M8)               acc0.0<1>:d   r5.2<0;1,0>:d     r27.0<2;1,0>:uw 
        mach (8|M8)              r3.0<1>:d     r5.2<0;1,0>:d     r27.0<1;1,0>:d   {Compacted,$1.dst}
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r5.0<0;1,0>:d     0:w              
        shl (16|M0)              r6.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@2}
        shr (16|M0)              r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        addc (8|M0)              r28.0<1>:ud   r6.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        add3 (8|M0)              r30.0<1>:ud   acc0.0<1;0>:ud    r2.0<1;0>:ud      r4.5<0>:ud       {I@2}
        addc (8|M8)              r29.0<1>:ud   r7.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn}
        add3 (8|M8)              r31.0<1>:ud   acc0.0<1;0>:ud    r3.0<1;0>:ud      r4.5<0>:ud      
(~f0.1) goto (16|M0)                         L1488                  L1488                
L1448:
        mov (16|M0)              r32.0<1>:f    r28.0<1;1,0>:f                   {Compacted,A@3}
        mov (16|M0)              r34.0<1>:d    r30.0<1;1,0>:d                   {I@2}
        goto (16|M0)                         L1488                  L4136                
L1488:
        join (16|M0)                         L4136                                
L1504:
(W)     mul (1|M0)               acc0.0<1>:d   r5.3<0;1,0>:d     r24.0<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r25.0<1>:d    r5.3<0;1,0>:d     r24.0<0;1,0>:d   {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r24.0<0;1,0>:d    r26.0<2;1,0>:uw  {Compacted}
        mach (8|M0)              r40.0<1>:d    r24.0<0;1,0>:d    r26.0<1;1,0>:d   {Compacted}
(W)     mul (8|M8)               acc0.0<1>:d   r24.0<0;1,0>:d    r27.0<2;1,0>:uw 
        mach (8|M8)              r41.0<1>:d    r24.0<0;1,0>:d    r27.0<1;1,0>:d   {Compacted}
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r5.3<0;1,0>:ud    0x800:uw             
        cmp (16|M0)   (gt)f1.0   null<1>:d     r25.0<0;1,0>:ud   r26.0<1;1,0>:ud  {I@6}
        shl (16|M0)              r44.0<1>:d    r40.0<1;1,0>:d    4:w               {Compacted,I@3}
(W)     shl (1|M0)               r24.2<1>:d    r24.0<0;1,0>:d    5:w               {Compacted}
        mov (8|M0)               r36.0<2>:d    r28.0<1;1,0>:d                  
        mov (8|M8)               r38.0<2>:d    r29.0<1;1,0>:d                  
(W)     mov (1|M0)               r24.3<1>:d    r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r24.4<1>:d    r4.1<0;1,0>:d                   
(W)     mov (1|M0)               r24.5<1>:d    0:w                              
        mov (8|M0)               r36.1<2>:d    r30.0<1;1,0>:d                  
        mov (8|M8)               r38.1<2>:d    r31.0<1;1,0>:d                  
L1720:
(W)     add (1|M0)               r2.0<1>:d     r5.0<0;1,0>:d     -r24.5<0;1,0>:d  {Compacted,I@3}
        sync.nop                             null                             {Compacted,$5.src}
(W)     sel (1|M0)    (lt)f0.0   r3.0<1>:ud    r24.2<0;1,0>:ud   r2.0<0;1,0>:ud   {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r5.2<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r42.0<1>:d    r3.0<0;1,0>:d     r5.1<0;1,0>:d    {Compacted}
(~f1.0) goto (16|M0)                         L2152                  L2152                
L1784:
        mov (16|M0)              r46.0<1>:f    r26.0<1;1,0>:f                   {Compacted}
L1792:
        add (16|M0)              r48.0<1>:d    r46.0<1;1,0>:d    r5.3<0;1,0>:d    {Compacted,F@1}
        shl (16|M0)              r2.0<1>:d     r46.0<1;1,0>:d    2:w               {Compacted,$8.src}
        cmp (16|M0)   (lt)f0.0   null<1>:d     r48.0<1;1,0>:ud   r25.0<0;1,0>:ud  {I@2}
        mov (16|M0)              r6.0<1>:d     0:w                               {$7.src}
        add (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     268435456:d               {I@3}
        send.slm (16|M0)         null     r2      r6:2    0x0            0x04000504           {A@1,$8} // wr:2+2, rd:0; store.slm.d32.a32
(~f0.0) goto (16|M0)                         L1912                  L1912                
L1888:
        mov (16|M0)              r46.0<1>:f    r48.0<1;1,0>:f                   {Compacted}
(W)     jmpi                                 L1792                                
L1912:
        join (16|M0)                         L2152                                
L1928:
(W)     mov (1|M0)               f0.0<2>:uw    0xFFFFFFFF:ud                             
(~f0.0) goto (16|M0)                         L2152                  L2152                
L1960:
        mov (16|M0)              r50.0<1>:f    r26.0<1;1,0>:f                   {Compacted}
L1968:
        add (16|M0)              r52.0<1>:d    r50.0<1;1,0>:d    r5.3<0;1,0>:d    {Compacted,F@1}
        sync.nop                             null                             {Compacted,$9.src}
        shl (16|M0)              r2.0<1>:d     r50.0<1;1,0>:d    4:w               {Compacted,$8.src}
(W)     mov (4|M0)               r6.0<1>:d     0:w                              
        cmp (16|M0)   (lt)f0.0   null<1>:d     r52.0<1;1,0>:ud   r25.0<0;1,0>:ud  {I@3}
        add (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     268443648:d               {I@3}
        mov (16|M0)              r8.0<1>:f     r6.0<0;1,0>:f                    {Compacted,I@3}
        mov (16|M0)              r10.0<1>:d    r6.1<0;1,0>:d                    {$6.src}
        mov (16|M0)              r12.0<1>:d    r6.2<0;1,0>:d                   
        mov (16|M0)              r14.0<1>:d    r6.3<0;1,0>:d                   
        send.slm (16|M0)         null     r2      r8:8    0x0            0x04003504           {A@1,$9} // wr:2+8, rd:0; store.slm.d32x4.a32
(~f0.0) goto (16|M0)                         L2152                  L2152                
L2128:
        mov (16|M0)              r50.0<1>:f    r52.0<1;1,0>:f                   {Compacted}
(W)     jmpi                                 L1968                                
L2152:
        join (16|M0)                         L4016                                
L2168:
        sync.allrd                           ($8,$9)                
(W)     send.slm (1|M0)          r2       r23     null:0  0x0            0x0210001F           {$10} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r23.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$10.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$11} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (16|M0)   (gt)f0.0   null<1>:d     r42.0<0;1,0>:ud   r26.0<1;1,0>:ud 
(~f0.0) goto (16|M0)                         L3024                  L3024                
L2304:
        mov (16|M0)              r54.0<1>:f    r26.0<1;1,0>:f                   {Compacted}
L2312:
(W)     mul (8|M0)               acc0.0<1>:ud  r24.1<0;1,0>:ud   r54.0<2;1,0>:uw  {F@1}
        mach (8|M0)              r2.0<1>:d     r24.1<0;1,0>:ud   r54.0<1;1,0>:ud  {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:ud  r24.1<0;1,0>:ud   r55.0<2;1,0>:uw 
        mach (8|M8)              r3.0<1>:d     r24.1<0;1,0>:ud   r55.0<1;1,0>:ud  {AccWrEn,$11.src}
(f1.1)  sel (16|M0)              r56.0<1>:d    r2.0<1;1,0>:d     r54.0<1;1,0>:d   {Compacted,I@1}
        add (16|M0)              r8.0<1>:d     r24.5<0;1,0>:d    r56.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r56.0<1;1,0>:d    r5.2<0;1,0>:uw   {Compacted}
        shl (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     1:w               {Compacted,I@2}
        mach (8|M0)              r6.0<1>:d     r56.0<1;1,0>:d    r5.1<0;1,0>:d    {Compacted,$7.src}
(W)     mul (8|M8)               acc0.0<1>:d   r57.0<1;1,0>:d    r5.2<0;1,0>:uw  
        mach (8|M8)              r7.0<1>:d     r57.0<1;1,0>:d    r5.1<0;1,0>:d    {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r8.0<1;1,0>:d     r5.2<0;1,0>:uw   {Compacted,I@4}
        mach (8|M0)              r8.0<1>:d     r8.0<1;1,0>:d     r5.1<0;1,0>:d    {Compacted}
(W)     mul (8|M8)               acc0.0<1>:d   r9.0<1;1,0>:d     r5.2<0;1,0>:uw  
        mach (8|M8)              r9.0<1>:d     r9.0<1;1,0>:d     r5.1<0;1,0>:d    {Compacted}
        add (16|M0)              r58.0<1>:d    r54.0<1;1,0>:d    -r6.0<1;1,0>:d   {Compacted,I@5}
        add3 (16|M0)             r8.0<1>:d     r8.0<1;0>:d       r54.0<1;0>:d      -r6.0<1>:d       {I@2}
        shl (16|M0)              r2.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$6.src}
        addc (8|M0)              r10.0<1>:ud   r2.0<1;1,0>:ud    r24.3<0;1,0>:ud  {AccWrEn,Compacted,I@1}
        shr (16|M0)              r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r3.0<1;1,0>:ud    r24.3<0;1,0>:ud  {AccWrEn}
        add3 (8|M0)              r13.1<2>:ud   r12.0<1;0>:ud     r8.0<1;0>:ud      r24.4<0>:ud      {I@2}
        mov (8|M8)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r13.0<2>:d    r10.0<1;1,0>:d                  
        add3 (8|M8)              r15.1<2>:ud   r18.0<1;0>:ud     r9.0<1;0>:ud      r24.4<0>:ud      {I@2}
        mov (8|M8)               r15.0<2>:d    r11.0<1;1,0>:d                  
        send.ugm (16|M0)         r60      r13     null:0  0x0            0x08200580           {A@1,$12} // wr:4+0, rd:2; load.ugm.d32.a64
        cmp (16|M0)   (lt)f0.0   null<1>:d     r60.0<1;1,0>:ud   r5.3<0;1,0>:ud   {$12.dst}
(~f0.0) goto (16|M0)                         L2944                  L2944                
L2688:
(W)     mul (8|M0)               acc0.0<1>:d   r60.0<1;1,0>:d    r24.0<0;1,0>:uw  {Compacted}
        mach (8|M0)              r2.0<1>:d     r60.0<1;1,0>:d    r24.0<0;1,0>:d   {Compacted}
(W)     mul (8|M8)               acc0.0<1>:d   r61.0<1;1,0>:d    r24.0<0;1,0>:uw 
        shr (16|M0)              r6.0<1>:ud    r56.0<1;1,0>:ud   5:w              
        mach (8|M8)              r3.0<1>:d     r61.0<1;1,0>:d    r24.0<0;1,0>:d   {Compacted}
        shr (16|M0)              r8.0<1>:ud    r56.0<1;1,0>:ud   1:w              
        shl (16|M0)              r10.0<1>:d    r56.0<1;1,0>:d    2:w               {Compacted}
        add (16|M0)              r6.0<1>:d     r2.0<1;1,0>:d     r6.0<1;1,0>:d    {Compacted,I@3}
        and (16|M0)              r14.0<1>:d    r56.0<1;1,0>:d    31:w               {Compacted}
(W)     mov (1|M0)               r5.12<1>:hf   0x1:hf                             
(W)     mov (1|M0)               r16.0<1>:f    2.52682e-29:f                              
        shl (16|M0)              r12.0<1>:d    r2.0<1;1,0>:d     4:w               {Compacted}
        and (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     2147483644:d               {I@5}
        and (16|M0)              r10.0<1>:d    r10.0<1;1,0>:d    28:w               {Compacted,I@5}
        shl (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     2:w               {Compacted,I@5}
        shl (16|M0)              r14.0<1>:d    r5.12<0;1,0>:w    r14.0<1;1,0>:d   {A@2}
        add3 (16|M0)             r18.0<1>:d    r12.0<1;0>:d      r8.0<1;0>:d       r16.0<0>:d       {A@1}
        shl (16|M0)              r10.0<1>:d    r58.0<1;1,0>:d    r10.0<1;1,0>:d   {Compacted,I@4}
        add (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     268435456:d               {I@4}
        send.slm (16|M0)         null     r6      r14:2   0x0            0x04000519           {A@1,$7} // wr:2+2, rd:0; atomic_or.slm.d32.a32
        send.slm (16|M0)         null     r18     r10:2   0x0            0x04000519           {$6} // wr:2+2, rd:0; atomic_or.slm.d32.a32
L2944:
        join (16|M0)                         L3024                                
L2960:
        add (16|M0)              r62.0<1>:d    r54.0<1;1,0>:d    r5.3<0;1,0>:d    {Compacted}
        cmp (16|M0)   (lt)f0.0   null<1>:d     r62.0<1;1,0>:ud   r42.0<0;1,0>:ud  {I@1}
(~f0.0) goto (16|M0)                         L3024                  L3024                
L3000:
        mov (16|M0)              r54.0<1>:f    r62.0<1;1,0>:f                   {Compacted}
(W)     jmpi                                 L2312                                
L3024:
        join (16|M0)                         L4016                                
L3040:
(W)     send.slm (1|M0)          r2       r23     null:0  0x0            0x0210001F           {$13} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$11.src}
(W)     mov (2|M0)               r3.10<1>:ub   r23.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$13.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$14} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(f0.1)  goto (16|M0)                         L3864                  L3864                
L3144:
(W)     mov (1|M0)               r24.6<1>:d    0:w                              
L3160:
        sync.nop                             null                             {Compacted,$14.src}
        add (16|M0)              r2.0<1>:d     r40.0<1;1,0>:d    r24.6<0;1,0>:d   {Compacted,I@1}
        shl (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        add (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     268435456:d               {I@1}
        send.slm (16|M0)         r64      r2      null:0  0x0            0x04200500           {A@1,$15} // wr:2+0, rd:2; load.slm.d32.a32
        cmp (16|M0)   (eq)f0.0   null<1>:d     r64.0<1;1,0>:d    0:w               {Compacted,$15.dst}
(f0.0)  goto (16|M0)                         L3800                  L3800                
L3240:
(W)     shl (1|M0)               r42.1<1>:d    r24.6<0;1,0>:d    5:w              
L3256:
        bfrev (16|M0)            r2.0<1>:d     r64.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,$7.src}
        lzd (16|M0)              r6.0<1>:ud    r2.0<1;1,0>:ud                   {I@1}
        add (16|M0)              r8.0<1>:d     r42.1<0;1,0>:d    r6.0<1;1,0>:d    {Compacted,I@1}
        shr (16|M0)              r8.0<1>:ud    r8.0<1;1,0>:ud    1:w               {I@1}
(W)     mov (1|M0)               r16.0<1>:f    2.52682e-29:f                              
        and (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     2147483644:d               {I@1}
        add3 (16|M0)             r8.0<1>:d     r8.0<1;0>:d       r44.0<1;0>:d      r16.0<0>:d       {A@1}
        send.slm (16|M0)         r14      r8      null:0  0x0            0x04200500           {A@1,$0} // wr:2+0, rd:2; load.slm.d32.a32
        add3 (16|M0)             r10.0<1>:d    r24.5<0;0>:d      r42.1<0;0>:d      r6.0<1>:d        {$6.src}
        shl (16|M0)              r2.0<1>:d     r6.0<1;1,0>:d     2:w               {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r10.0<1;1,0>:d    r5.2<0;1,0>:uw   {Compacted,I@2}
        mach (8|M0)              r12.0<1>:d    r10.0<1;1,0>:d    r5.1<0;1,0>:d    {Compacted}
(W)     mul (8|M8)               acc0.0<1>:d   r11.0<1;1,0>:d    r5.2<0;1,0>:uw  
        and (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     28:w               {Compacted,I@4}
        mach (8|M8)              r13.0<1>:d    r11.0<1;1,0>:d    r5.1<0;1,0>:d    {Compacted}
        addc (8|M0)              r20.0<1>:ud   r36.0<2;1,0>:ud   0x4:ud              {AccWrEn,Compacted}
        sync.nop                             null                             {Compacted,$0.dst}
        shr (16|M0)              r14.0<1>:ud   r14.0<1;1,0>:ud   r2.0<1;1,0>:d    {I@3}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (16|M0)              r2.0<1>:d     r64.0<1;1,0>:d    -1:w               {Compacted}
        addc (8|M8)              r21.0<1>:ud   r38.0<2;1,0>:ud   0x4:ud              {AccWrEn}
        and (16|M0)              r14.0<1>:d    r14.0<1;1,0>:d    15:w               {Compacted,I@4}
        and (16|M0)   (eq)f0.0   r64.0<1>:d    r64.0<1;1,0>:d    r2.0<1;1,0>:d    {Compacted,I@3}
        mov (8|M8)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r79.1<2>:ud   r10.0<1;1,0>:ud   r36.1<2;1,0>:ud 
        add (16|M0)              r18.0<1>:d    r12.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted,I@4}
        add (8|M8)               r81.1<2>:ud   r22.0<1;1,0>:ud   r38.1<2;1,0>:ud  {I@3}
        mov (8|M0)               r79.0<2>:d    r20.0<1;1,0>:d                  
        mov (8|M8)               r81.0<2>:d    r21.0<1;1,0>:d                  
        send.ugm (16|M0)         null     r36     r18:2   0x0            0x08000584           {A@4,$1} // wr:4+2, rd:0; store.ugm.d32.a64
        sync.nop                             null                             {Compacted,$1.src}
        mov (8|M0)               r36.0<2>:ud   r79.0<2;1,0>:ud                  {I@2}
        mov (8|M8)               r38.0<2>:ud   r81.0<2;1,0>:ud                  {I@2}
        mov (8|M0)               r36.1<2>:ud   r79.1<2;1,0>:ud                 
        mov (8|M8)               r38.1<2>:ud   r81.1<2;1,0>:ud                 
(f0.0)  goto (16|M0)                         L3800                  L3800                
L3720:
        mov (8|M0)               r36.0<2>:ud   r79.0<2;1,0>:ud                 
        mov (8|M8)               r38.0<2>:ud   r81.0<2;1,0>:ud                 
        mov (8|M0)               r36.1<2>:ud   r79.1<2;1,0>:ud                 
        mov (8|M8)               r38.1<2>:ud   r81.1<2;1,0>:ud                 
(W)     jmpi                                 L3256                                
L3800:
        join (16|M0)                         L3864                                
L3816:
(W)     add (1|M0)               r24.6<1>:d    r24.6<0;1,0>:d    1:w              
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r24.6<0;1,0>:ud   r24.0<0;1,0>:ud  {I@1}
(f0.0)  goto.b (16|M0)                       L3864                  L3160                
L3864:
        join (16|M0)                         L4016                                
L3880:
(W)     send.slm (1|M0)          r2       r23     null:0  0x0            0x0210001F           {$2} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$14.src}
(W)     mov (2|M0)               r3.10<1>:ub   r23.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$2.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$5} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     add (1|M0)               r24.5<1>:d    r24.5<0;1,0>:d    r24.2<0;1,0>:d  
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r24.5<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(f0.0)  goto.b (16|M0)                       L4016                  L1720                
L4016:
        join (16|M0)                         L4136                                
L4032:
        sync.nop                             null                             {Compacted,$9.src}
        mov (8|M0)               r2.0<1>:d     r36.0<2;1,0>:d                   {$8.src}
        sync.allrd                           ($5,$14)                
        mov (8|M8)               r3.0<1>:d     r38.0<2;1,0>:d                   {$11.src}
        mov (8|M0)               r6.0<1>:d     r36.1<2;1,0>:d                   {$7.src}
        mov (8|M8)               r7.0<1>:d     r38.1<2;1,0>:d                  
        mov (16|M0)              r32.0<1>:f    r2.0<1;1,0>:f                    {Compacted,A@3}
        mov (16|M0)              r34.0<1>:f    r6.0<1;1,0>:f                    {Compacted,A@1}
L4136:
        join (16|M0)                         L4152                                
L4152:
        subb (8|M0)              r66.0<1>:ud   r32.0<1;1,0>:ud   r28.0<1;1,0>:ud  {AccWrEn,Compacted,F@2}
        add3 (8|M0)              r68.0<1>:ud   -acc0.0<1;0>:ud   r34.0<1;0>:ud     -r30.0<1>:ud     {F@1}
        subb (8|M8)              r67.0<1>:ud   r33.0<1;1,0>:ud   r29.0<1;1,0>:ud  {AccWrEn}
        add3 (8|M8)              r69.0<1>:ud   -acc0.0<1;0>:ud   r35.0<1;0>:ud     -r31.0<1>:ud    
        cmp (16|M0)   (lt)f0.0   null<1>:d     r68.0<1;1,0>:d    0:w               {Compacted,I@1}
(f0.0)  goto (16|M0)                         L4296                  L4296                
L4232:
        sync.allrd                           ($5,$9,$11,$14)                
        shl (16|M0)              r2.0<1>:d     r68.0<1;1,0>:d    30:w               {Compacted,$8.src}
        shr (16|M0)              r6.0<1>:ud    r66.0<1;1,0>:ud   2:w               {$7.src}
        or (16|M0)               r70.0<1>:d    r6.0<1;1,0>:d     r2.0<1;1,0>:d    {Compacted,I@1}
        goto (16|M0)                         L4296                  L4424                
L4296:
        join (16|M0)                         L4424                                
L4312:
        sync.nop                             null                             {Compacted,$9.src}
        addc (8|M0)              r2.0<1>:ud    r66.0<1;1,0>:ud   0x3:ud              {AccWrEn,Compacted,$8.src}
        add (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud  r68.0<1;1,0>:ud  {$7.src}
        sync.allrd                           ($5,$14)                
        addc (8|M8)              r3.0<1>:ud    r67.0<1;1,0>:ud   0x3:ud              {AccWrEn,$11.src}
        add (8|M8)               r7.0<1>:ud    acc0.0<1;1,0>:ud  r69.0<1;1,0>:ud 
        shr (16|M0)              r2.0<1>:ud    r2.0<1;1,0>:ud    2:w               {I@2}
        shl (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     30:w               {Compacted,I@2}
        or (16|M0)               r70.0<1>:d    r2.0<1;1,0>:d     r6.0<1;1,0>:d    {Compacted,I@1}
L4424:
        join (16|M0)                         L4440                                
L4440:
        shl (16|M0)              r72.0<1>:d    r26.0<1;1,0>:d    2:w               {Compacted}
        sync.allrd                           ($7,$9)                
        add (16|M0)              r14.0<1>:d    r70.0<1;1,0>:d    7:w               {Compacted,I@3}
        sync.nop                             null                             {Compacted,$8.src}
        addc (8|M0)              r2.0<1>:ud    r4.2<0;1,0>:ud    r72.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
        and (16|M0)              r74.0<1>:d    r14.0<1;1,0>:d    -8:w               {Compacted,I@2}
(W)     mov (16|M0)              r16.0<1>:d    0:w                              
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (16|M0)              r16.0<1>:f    r74.0<1;1,0>:f                   {Compacted,A@2}
        sync.allrd                           ($5,$14)                
        addc (8|M8)              r3.0<1>:ud    r4.2<0;1,0>:ud    r73.0<1;1,0>:ud  {AccWrEn,$11.src}
(W)     mov (1|M0)               r18.0<1>:d    0:w                               {$6.src}
(W)     mov (8|M0)               r18.1<1>:d    r16.0<1;1,0>:d                   {F@1}
(W)     mov (4|M0)               r19.1<1>:d    r17.0<1;1,0>:d                  
(W)     mov (2|M0)               r19.5<1>:d    r17.4<1;1,0>:d                  
(W)     mov (1|M0)               r19.7<1>:d    r17.6<0;1,0>:d                  
        mov (8|M8)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r5.4<0;1,0>:d     r5.6<0;1,0>:uw  
        add (8|M0)               r7.1<2>:ud    r6.0<1;1,0>:ud    r4.3<0;1,0>:ud   {I@7}
        mov (8|M0)               r7.0<2>:d     r2.0<1;1,0>:d                   
(W)     mach (1|M0)              r2.0<1>:d     r5.4<0;1,0>:d     r5.3<0;1,0>:d   
(W)     add (8|M0)               r18.1<2>:d    r18.0<2;1,0>:d    r18.1<2;1,0>:d   {I@6}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@2}
(W)     add (4|M0)               r18.2<4>:d    r18.2<4;1,0>:d    r18.1<4;1,0>:d   {I@2}
(W)     mach (1|M0)              r78.0<1>:d    r2.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted}
(W)     add (4|M0)               r18.3<4>:d    r18.3<4;1,0>:d    r18.1<4;1,0>:d   {I@2}
(W)     and (1|M0)               r25.5<1>:d    r78.0<0;1,0>:d    15:w               {Compacted,I@2}
(W)     add (4|M0)               r18.4<1>:d    r18.3<0;1,0>:d    r18.4<1;1,0>:d   {I@2}
(W)     add (4|M0)               r19.4<1>:d    r19.3<0;1,0>:d    r19.4<1;1,0>:d  
(W)     cmp (16|M0)   (eq)f1.1   null<1>:d     r25.5<0;1,0>:d    0:w               {I@3}
(W)     mov (1|M0)               r24.28<2>:b   r23.8<0;1,0>:b                  
(W)     mov (8|M0)               r43.0<1>:w    0x76543210:v                              
        add (8|M8)               r9.1<2>:ud    r12.0<1;1,0>:ud   r4.3<0;1,0>:ud  
(W)     add (8|M0)               r19.0<1>:d    r18.7<0;1,0>:d    r19.0<1;1,0>:d   {Compacted,I@5}
        mov (8|M8)               r9.0<2>:d     r3.0<1;1,0>:d                   
(W)     mov (1|M0)               r25.1<1>:d    r24.28<0;1,0>:ub                 {I@5}
        send.ugm (16|M0)         null     r7      r70:2   0x0            0x08000584           {A@2,$3} // wr:4+2, rd:0; store.ugm.d32.a64
(W)     add (8|M0)               r43.8<1>:w    r43.0<1;1,0>:w    8:w              
        mov (16|M0)              r76.0<1>:f    r18.0<1;1,0>:f                   {Compacted}
(~f1.1) goto (16|M0)                         L5008                  L5008                
L4976:
(W)     mov (1|M0)               r25.2<1>:d    15:w                              
        goto (16|M0)                         L5008                  L5088                
L5008:
        join (16|M0)                         L5088                                
L5024:
(W)     add (1|M0)               r2.0<1>:d     r78.0<0;1,0>:d    15:w               {Compacted}
(W)     shr (1|M0)               r25.4<1>:ud   r2.0<0;1,0>:ud    4:w               {I@1}
(W)     add (2|M0)               r3.0<1>:d     r25.4<1;1,0>:d    -1:w               {Compacted,I@1}
(W)     cmp (1|M0)    (gt)f1.0   null<1>:ud    r3.0<0;1,0>:ud    r25.1<0;1,0>:ud  {I@1}
(W&~f1.0) sel (1|M0)             r25.2<1>:d    r3.1<0;1,0>:d     15:w              
L5088:
        join (16|M0)                         L5104                                
L5104:
        cmp (16|M0)   (eq)f0.1   null<1>:d     r25.2<0;1,0>:d    r43.0<1;1,0>:uw  {I@2}
(~f0.1) goto (16|M0)                         L5208                  L5208                
L5136:
(W)     shl (1|M0)               r5.6<1>:d     r25.1<0;1,0>:d    2:w              
        add (16|M0)              r2.0<1>:d     r76.0<1;1,0>:d    r74.0<1;1,0>:d   {Compacted,F@1}
(W)     or (1|M0)                r6.0<1>:d     r5.6<0;1,0>:d     0xA000:uw              {I@2}
        sync.nop                             null                             {Compacted,$3.src}
        mov (16|M0)              r8.0<1>:f     r6.0<0;1,0>:f                    {Compacted,I@1}
        send.slm (16|M0)         null     r8      r2:2    0x0            0x04000504           {A@1,$4} // wr:2+2, rd:0; store.slm.d32.a32
L5208:
        join (16|M0)                         L5224                                
L5224:
        sync.nop                             null                             {Compacted,$4.src}
(W)     send.slm (1|M0)          r2       r23     null:0  0x0            0x0210001F           {$5} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r23.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$5.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$6} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     cmp (16|M0)   (eq)f0.0   null<1>:w     r24.28<0;1,0>:b   0:w              
(~f0.0) goto (16|M0)                         L5384                  L5384                
L5352:
(W)     mov (1|M0)               r25.3<1>:d    0:w                              
        goto (16|M0)                         L5384                  L5544                
L5384:
        join (16|M0)                         L5544                                
L5400:
(W)     mov (2|M0)               r42.4<1>:d    0:w                              
L5416:
(W)     shl (1|M0)               r2.0<1>:d     r42.4<0;1,0>:d    2:w               {Compacted,I@1}
(W)     add (1|M0)               r42.4<1>:d    r42.4<0;1,0>:d    1:w              
        sync.nop                             null                             {Compacted,$6.src}
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     0xA000:uw              {I@2}
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r42.4<0;1,0>:ud   r25.1<0;1,0>:ud  {I@2}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$7} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     add (1|M0)               r42.5<1>:d    r42.5<0;1,0>:d    r6.0<0;1,0>:d    {$7.dst}
(W)     mov (1|M0)               r25.3<1>:d    r42.5<0;1,0>:d                   {I@1}
(f0.1)  goto.b (16|M0)                       L5544                  L5416                
L5544:
        join (16|M0)                         L5560                                
L5560:
        addc (8|M0)              r6.0<1>:ud    r4.6<0;1,0>:ud    r72.0<1;1,0>:ud  {AccWrEn,Compacted}
        sync.nop                             null                             {Compacted,$6.src}
        add (16|M0)              r2.0<1>:d     r25.3<0;1,0>:d    r76.0<1;1,0>:d   {Compacted,I@4}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$3.src}
        addc (8|M8)              r7.0<1>:ud    r4.6<0;1,0>:ud    r73.0<1;1,0>:ud  {AccWrEn}
        add (8|M0)               r9.1<2>:ud    r8.0<1;1,0>:ud    r4.7<0;1,0>:ud   {I@2}
        mov (8|M8)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r9.0<2>:d     r6.0<1;1,0>:d                   
        add (8|M8)               r11.1<2>:ud   r14.0<1;1,0>:ud   r4.7<0;1,0>:ud   {I@2}
        mov (8|M8)               r11.0<2>:d    r7.0<1;1,0>:d                   
(W)     mov (8|M0)               r127.0<1>:f   r23.0<1;1,0>:f                   {Compacted}
        send.ugm (16|M0)         null     r9      r2:2    0x0            0x08000584           {A@1,$8} // wr:4+2, rd:0; store.ugm.d32.a64
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L5720:
(W)     mov (16|M0)              null<1>:ud    0xE8962F61:ud                             
(W)     mov (16|M0)              null<1>:ud    0x66215863:ud                             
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
