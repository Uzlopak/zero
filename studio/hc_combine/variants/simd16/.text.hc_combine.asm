// simd16 as ocloc compiled a throwaway .cl: the shipped arithmetic with logical subgroup 16. Not hand-edited.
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
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r5.3<0;1,0>:d     0:w               {Compacted,A@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     7:w               {Compacted,I@3}
        mov (16|M0)              r8.0<1>:d     r1.0<1;1,0>:uw                  
        add (16|M0)              r8.0<1>:d     r3.0<0;1,0>:d     r8.0<1;1,0>:d    {Compacted,I@1}
(f0.0)  goto (16|M0)                         L808                  L808                
L368:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.3<1>:f     r5.3<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r11.6<1>:f    0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r5.5<1>:f     r4.3<0;1,0>:f                    {@2,$3}
(W)     mov (1|M0)               r3.2<1>:f     r2.6<0;1,0>:ud                  
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mad (1|M0)               r3.3<1>:f     r5.5<0;0>:f       r11.6<0;0>:f      r5.5<0>:f        {F@2}
(W)     mov (1|M0)               r3.1<1>:ud    r4.3<0;1,0>:f                   
(W)     mov (1|M0)               r3.5<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r3.4<1>:f     r3.2<0;1,0>:f     r3.3<0;1,0>:f    {F@1}
(W)     add (1|M0)               r11.4<1>:d    r5.3<0;1,0>:d     -r3.1<0;1,0>:d   {I@2}
(W)     add (1|M0)               r11.5<1>:d    r2.6<0;1,0>:d     -r3.5<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r3.6<1>:ud    r3.4<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r12.4<1>:f    r11.4<0;1,0>:ud                  {I@3}
(W)     mov (1|M0)               r12.5<1>:f    r11.5<0;1,0>:ud                  {I@2}
(W)     mov (1|M0)               r3.7<1>:f     r3.6<0;1,0>:ud                   {I@1}
(W)     mad (1|M0)               r5.6<1>:f     r3.2<0;0>:f       r3.7<0;0>:f       -r4.3<0>:f       {F@1}
(W)     mad (1|M0)               r5.7<1>:f     r12.5<0;0>:f      r3.7<0;0>:f       -r12.4<0>:f     
(W)     add (1|M0)               r6.0<1>:f     r5.6<0;1,0>:f     r5.7<0;1,0>:f    {F@1}
(W)     mul (1|M0)               r6.1<1>:f     r3.3<0;1,0>:f     r6.0<0;1,0>:f    {F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r6.2<1>:ud    r6.1<0;1,0>:f                    {A@1}
(W)     add (1|M0)               r6.3<1>:d     r6.2<0;1,0>:d     r3.6<0;1,0>:d    {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r6.3<0;1,0>:d     r5.6<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r7.0<1>:d     r6.3<0;1,0>:d     r5.3<0;1,0>:d   
(W)     add (1|M0)               r6.4<1>:d     r2.6<0;1,0>:d     -r7.0<0;1,0>:d   {I@1}
(W)     cmp (1|M0)    (ge)f0.0   r12.0<1>:ud   r6.4<0;1,0>:ud    r5.3<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r6.5<1>:d     r6.2<0;0>:d       r3.6<0;0>:d       -r12.0<0>:d      {I@1}
        goto (16|M0)                         L808                  L840                
L808:
        join (16|M0)                         L840                                
L824:
(W)     mov (1|M0)               r6.5<1>:d     -1:w                              
L840:
        join (16|M0)                         L856                                
L856:
(W)     mul (1|M0)               acc0.0<1>:d   r6.5<0;1,0>:d     r5.6<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r13.0<1>:d    r6.5<0;1,0>:d     r5.3<0;1,0>:d   
(W)     mul (1|M0)               acc0.0<1>:d   r6.5<0;1,0>:d     r5.4<0;1,0>:uw  
(W)     mach (1|M0)              r10.0<1>:d    r6.5<0;1,0>:d     r5.2<0;1,0>:d   
(W)     mov (1|M0)               r7.4<1>:f     0xBF317200:f                              
        add3 (16|M0)             r14.0<1>:d    r10.0<0;0>:d      r8.0<1;0>:d       r4.0<0>:d        {I@1}
        shl (16|M0)              r16.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@1}
        addc (8|M0)              r18.0<1>:ud   r16.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r19.0<1>:ud   r17.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r22.1<2>:ud   r20.0<1;0>:ud     r14.0<1;0>:ud     r4.7<0>:ud       {I@2}
        mov (8|M8)               r21.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r6.5<0;1,0>:d     r5.8<0;1,0>:uw  
(W)     mach (1|M0)              r11.0<1>:d    r6.5<0;1,0>:d     r5.4<0;1,0>:d   
        mov (8|M0)               r22.0<2>:d    r18.0<1;1,0>:d                  
(W)     add3 (1|M0)              r6.6<1>:d     r11.0<0;0>:d      r2.6<0;0>:d       -r13.0<0>:d      {I@2}
        add3 (8|M8)              r24.1<2>:ud   r21.0<1;0>:ud     r15.0<1;0>:ud     r4.7<0>:ud      
(W)     shl (1|M0)               r6.7<1>:d     r6.6<0;1,0>:d     2:w               {I@2}
(W)     shr (1|M0)               r7.1<1>:ud    r6.6<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r28.0<1>:ud   r6.7<0;1,0>:ud    r5.0<0;1,0>:ud   {AccWrEn,I@2}
        mov (8|M8)               r24.0<2>:d    r19.0<1;1,0>:d                  
(W)     mov (1|M0)               r29.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r30.0<2>:f    r28.0<0;1,0>:f                   {Compacted,I@3}
(W)     add3 (1|M0)              r30.1<2>:ud   r29.0<0;0>:ud     r7.1<0;0>:ud      r5.1<0>:ud       {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.6<0;1,0>:d     r5.4<0;1,0>:uw  
(W)     send.ugm (1|M0)          r31      r30     null:0  0x0            0x02108580           {A@1,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mach (1|M0)              r34.0<1>:d    r2.6<0;1,0>:d     r5.2<0;1,0>:d   
        send.ugm (16|M0)         r26      r22     null:0  0x0            0x08200580           {$5} // wr:4+0, rd:2; load.ugm.d32.a64
        add3 (16|M0)             r42.0<1>:d    r34.0<0;0>:d      r8.0<1;0>:d       r4.0<0>:d        {I@1}
        shl (16|M0)              r32.0<1>:d    r42.0<1;1,0>:d    2:w               {Compacted,I@1}
        addc (8|M0)              r35.0<1>:ud   r32.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r42.0<1>:ud   r42.0<1;1,0>:ud   30:w              
        mov (8|M0)               r37.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r36.0<1>:ud   r33.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r44.1<2>:ud   r37.0<1;0>:ud     r42.0<1;0>:ud     r4.5<0>:ud       {I@2}
        mov (8|M8)               r38.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r44.0<2>:d    r35.0<1;1,0>:d                  
        add3 (8|M8)              r46.1<2>:ud   r38.0<1;0>:ud     r43.0<1;0>:ud     r4.5<0>:ud       {I@2}
        mov (8|M8)               r46.0<2>:d    r36.0<1;1,0>:d                  
(W)     mov (1|M0)               r7.6<1>:f     0xB5BFBE8E:f                              
        send.ugm (16|M0)         r39      r44     null:0  0x0            0x08200580           {A@1,$6} // wr:4+0, rd:2; load.ugm.d32.a64
(W)     mov (1|M0)               r11.7<1>:f    0x4F800000:f                               {Compacted}
(W)     mov (1|M0)               r12.2<1>:f    2.0:f                               {Compacted}
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     mul (1|M0)               r7.2<1>:f     r31.0<0;1,0>:f    -1.442695e+00:f               {$4.dst}
(W)     rndz (1|M0)              r52.0<1>:f    r7.2<0;1,0>:f                    {Compacted,F@1}
(W)     mad (1|M0)               r7.3<1>:f     -r31.0<0;0>:f     r7.4<0;0>:f       r52.0<0>:f       {F@1}
(W)     math.exp (1|M0)          r41.0<1>:f    r52.0<0;1,0>:f                   {$7}
(W)     mad (1|M0)               r7.5<1>:f     r7.3<0;0>:f       r7.6<0;0>:f       r52.0<0>:f       {F@1}
(W)     mul (1|M0)               r52.1<1>:f    r7.5<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     math.exp (1|M0)          r41.1<1>:f    r52.1<0;1,0>:f                   {@1,$8}
        sync.nop                             null                             {Compacted,$8.dst}
(W)     mul (1|M0)               r7.7<1>:f     r41.0<0;1,0>:f    r41.1<0;1,0>:f   {$7.dst}
(W)     add (1|M0)               r10.1<1>:f    r7.7<0;1,0>:f     1.0:f               {F@1}
(W)     and (1|M0)    (eq)f0.0   r10.2<1>:d    r10.1<0;1,0>:d    2139095040:d               {F@1}
(W)     and (1|M0)    (eq)f1.0   null<1>:d     r10.1<0;1,0>:d    8388607:d              
(W)     cmp (1|M0)    (ge)f1.1   null<1>:ud    r10.2<0;1,0>:ud   0x64000000:ud              {I@2}
(W&f0.0) sel (1|M0)              r10.3<1>:f    r11.7<0;1,0>:f    1.0:f              
(W&~f1.0) cmp (1|M0)  (eq)f1.0   null<1>:d     r10.2<0;1,0>:d    0:w              
(W&~f1.1) sel (1|M0)             r10.4<1>:f    r10.3<0;1,0>:f    0x2F800000:f               {F@1}
(W)     cmp (1|M0)    (lt)f1.1   null<1>:f     r31.0<0;1,0>:f    -105.0:f               {I@2}
(W)     mul (1|M0)               r10.5<1>:f    r10.1<0;1,0>:f    r10.4<0;1,0>:f   {F@2}
(W)     not (1|M0)               f0.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.inv (1|M0)          r10.6<1>:f    r10.5<0;1,0>:f                   {$9}
        sync.nop                             null                             {Compacted,$9.dst}
(W&f0.1) cmp (1|M0)   (eq)f0.1   null<1>:f     r12.2<0;1,0>:f    r10.1<0;1,0>:f   {I@1}
(W)     mul (1|M0)               r10.7<1>:f    r10.6<0;1,0>:f    2.0:f              
(W)     cmp (1|M0)    (gt)f1.0   null<1>:f     r31.0<0;1,0>:f    105.0:f              
(W)     mul (1|M0)               r11.1<1>:f    r10.7<0;1,0>:f    r10.4<0;1,0>:f   {F@2}
(W&~f0.1) sel (1|M0)             r11.2<1>:f    r11.1<0;1,0>:f    1.0:f               {F@1}
(W&~f1.0) sel (1|M0)             r11.3<1>:f    r11.2<0;1,0>:f    2.0:f               {F@1}
(W&~f1.1) sel (1|M0)             r12.1<1>:f    r11.3<0;1,0>:f    0.0:f               {F@1}
        sync.allwr                           ($5,$6)                
        mad (16|M0)              r48.0<1>:f    r39.0<1;0>:f      r26.0<1;0>:f      r12.1<0>:f       {Compacted,F@1}
        send.ugm (16|M0)         null     r44     r48:2   0x0            0x08000584           {A@1,$10} // wr:4+2, rd:0; store.ugm.d32.a64
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT} // wr:1+0, rd:0; end of thread
L1952:
(W)     mov (16|M0)              null<1>:ud    0xC946D62C:ud                             
(W)     mov (16|M0)              null<1>:ud    0x6BE60F44:ud                             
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
