// Variant stateless: the shipped attn_prep_split_nvfp4.cl compiled with -cl-intel-greater-than-4GB-buffer-required (64-bit stateless addressing; not hand-edited).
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
(W)     mov (8|M0)               r33.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mov (1|M0)               r34.1<1>:d    r6.0<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r34.2<1>:d    r6.1<0;1,0>:d                   
        sync.nop                             null                             {Compacted,$0.dst}
(W)     addc (1|M0)              r2.0<1>:ud    r34.1<0;1,0>:ud   0x4:ud              {AccWrEn,I@2}
(W)     mov (1|M0)               r34.0<1>:d    r33.6<0;1,0>:d                  
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$1.dst}
(W)     mov (1|M0)               r8.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r8.1<2>:ud    r3.0<0;1,0>:ud    r34.2<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          r35      r8      null:0  0x0            0x02108580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r34.0<0;1,0>:ud   r35.0<0;1,0>:ud  {$3.dst}
(~f0.1) goto (16|M0)                         L7656                  L7656                
L456:
(W)     mov (2|M0)               r2.0<1>:f     r6.0<1;1,0>:f                    {Compacted}
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r35.0<0;1,0>:ud   r6.7<0;1,0>:ud  
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r36      r2      null:0  0x0            0x02108580           {$4} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W&~f0.0) cmp (16|M0) (lt)f0.0   null<1>:d     r36.0<0;1,0>:ud   r6.6<0;1,0>:ud   {$4.dst}
(f0.0)  goto (16|M0)                         L7656                  L7656                
L536:
(W)     add (1|M0)               r2.0<1>:d     r36.0<0;1,0>:d    -r6.6<0;1,0>:d   {Compacted}
(W)     add (1|M0)               r2.1<1>:d     r6.7<0;1,0>:d     -r35.0<0;1,0>:d 
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r2.0<0;1,0>:ud    r2.1<0;1,0>:ud   {I@1}
(f0.0)  goto (16|M0)                         L7656                  L7656                
L592:
(W)     addc (1|M0)              r2.0<1>:ud    r34.1<0;1,0>:ud   0x8:ud              {AccWrEn}
(W)     mov (1|M0)               r34.3<1>:d    r33.1<0;1,0>:d                  
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r8.1<2>:ud    r3.0<0;1,0>:ud    r34.2<0;1,0>:ud  {I@1}
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r34.3<0;1,0>:ud   r6.2<0;1,0>:ud  
(W)     send.ugm (1|M0)          r37      r8      null:0  0x0            0x02109580           {A@1,$5} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(f0.1)  goto (16|M0)                         L752                  L752                
L704:
(W)     mul (1|M0)               acc0.0<1>:d   r34.0<0;1,0>:d    r6.6<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r8.0<1>:d     r34.0<0;1,0>:d    r6.3<0;1,0>:d    {Compacted,$5.src}
(W)     add3 (1|M0)              r34.4<1>:d    r8.0<0;0>:d       r34.3<0;0>:d      -r6.2<0>:d       {I@1}
        goto (16|M0)                         L752                  L800                
L752:
        join (16|M0)                         L800                                
L768:
(W)     mul (1|M0)               acc0.0<1>:d   r34.0<0;1,0>:d    r6.4<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r34.0<0;1,0>:d    r6.2<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     r34.3<0;1,0>:d   {Compacted,I@1}
(W)     shl (1|M0)               r34.4<1>:d    r3.0<0;1,0>:d     1:w               {Compacted,I@1}
L800:
        join (16|M0)                         L7656                                
L816:
(W)     mov (8|M0)               r39.0<1>:w    0x76543210:v                              
(W)     mul (1|M0)               acc0.0<1>:d   r34.4<0;1,0>:d    r6.8<0;1,0>:uw   {I@3}
(W)     mov (1|M0)               r34.10<1>:w   r39.0<0;1,0>:w                   {I@2}
        mov (16|M0)              r40.0<1>:d    r1.0<1;1,0>:uw                  
(W)     mach (1|M0)              r38.0<1>:d    r34.4<0;1,0>:d    r6.4<0;1,0>:d   
(W)     mov (1|M0)               r36.1<1>:d    r34.10<0;1,0>:uw                 {I@3}
(W)     add (8|M0)               r39.8<1>:w    r39.0<1;1,0>:w    8:w              
(W)     add (1|M0)               r36.2<1>:d    r40.0<0;1,0>:d    -r36.1<0;1,0>:d  {I@2}
(W)     add3 (1|M0)              r34.6<1>:d    r38.0<0;0>:d      r40.0<0;0>:d      -r36.1<0>:d     
(f0.1)  goto (16|M0)                         L1232                  L1232                
L976:
(W)     shl (1|M0)               r2.0<1>:d     r34.6<0;1,0>:d    2:w               {Compacted,I@2}
(W)     add3 (1|M0)              r2.1<1>:d     r38.0<0;0>:d      r36.2<0;0>:d      128:w              
(W)     addc (1|M0)              r3.0<1>:ud    r2.0<0;1,0>:ud    r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     shl (1|M0)               r3.1<1>:d     r2.1<0;1,0>:d     2:w               {Compacted,I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$5.src}
(W)     addc (1|M0)              r8.0<1>:ud    r3.1<0;1,0>:ud    r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     shr (1|M0)               r8.1<1>:ud    r34.6<0;1,0>:ud   30:w              
(W)     shr (1|M0)               r8.2<1>:ud    r2.1<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r9.0<2>:f     r3.0<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r9.2<2>:d     r8.0<0;1,0>:d                    {I@4}
(W)     add3 (1|M0)              r9.1<2>:ud    r7.0<0;0>:ud      r8.1<0;0>:ud      r5.1<0>:ud       {I@4}
(W)     add3 (1|M0)              r9.3<2>:ud    r10.0<0;0>:ud     r8.2<0;0>:ud      r5.1<0>:ud       {I@3}
(W)     mov (2|M0)               r11.0<1>:f    r9.0<1;1,0>:f                    {Compacted,A@1}
(W)     mov (2|M0)               r12.0<1>:ud   r9.2<1;1,0>:ud                   {I@1}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r42      r11     null:0  0x0            0x0220D580           {$6} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     send.ugm (1|M0)          r44      r12     null:0  0x0            0x0220D580           {A@1,$7} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        goto (16|M0)                         L1232                  L1504                
L1232:
        join (16|M0)                         L1504                                
L1248:
(W)     shl (1|M0)               r2.0<1>:d     r34.6<0;1,0>:d    2:w               {Compacted}
(W)     add3 (1|M0)              r2.1<1>:d     r38.0<0;0>:d      r36.2<0;0>:d      128:w              
(W)     addc (1|M0)              r3.0<1>:ud    r2.0<0;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     shl (1|M0)               r3.1<1>:d     r2.1<0;1,0>:d     2:w               {Compacted,I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$5.src}
(W)     addc (1|M0)              r8.0<1>:ud    r3.1<0;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     shr (1|M0)               r8.1<1>:ud    r34.6<0;1,0>:ud   30:w              
(W)     shr (1|M0)               r8.2<1>:ud    r2.1<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r9.0<2>:f     r3.0<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r9.2<2>:d     r8.0<0;1,0>:d                    {I@4}
(W)     add3 (1|M0)              r9.1<2>:ud    r7.0<0;0>:ud      r8.1<0;0>:ud      r4.1<0>:ud       {I@4}
(W)     add3 (1|M0)              r9.3<2>:ud    r10.0<0;0>:ud     r8.2<0;0>:ud      r4.1<0>:ud       {I@3}
        sync.nop                             null                             {Compacted,$6.src}
(W)     mov (2|M0)               r11.0<1>:f    r9.0<1;1,0>:f                    {Compacted,A@1}
        sync.nop                             null                             {Compacted,$7.src}
(W)     mov (2|M0)               r12.0<1>:ud   r9.2<1;1,0>:ud                   {I@1}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r42      r11     null:0  0x0            0x0220D580           {$6} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     send.ugm (1|M0)          r44      r12     null:0  0x0            0x0220D580           {A@1,$7} // wr:1+0, rd:2; load.ugm.d32x16t.a64
L1504:
        join (16|M0)                         L7656                                
L1520:
        mul (16|M0)              acc0.0<1>:f   r44.0<1;1,0>:f    r44.0<1;1,0>:f   {Compacted,$7.dst}
        cmp (16|M0)   (eq)f0.0   null<1>:w     r39.0<1;1,0>:w    0:w              
        sync.nop                             null                             {Compacted,$6.dst}
        mad (16|M0)              r8.0<1>:f     acc0.0<1;0>:f     r42.0<1;0>:f      r42.0<1>:f       {$5.src}
(W)     mov (4|M0)               r78.0<1>:ud   r8.0<1;1,0>:ud                   {F@1}
(W)     mov (4|M0)               r78.4<1>:ud   r8.4<1;1,0>:ud                  
(W)     mov (4|M0)               r79.0<1>:f    r9.0<1;1,0>:f                   
(W)     mov (4|M0)               r79.4<1>:ud   r9.4<1;1,0>:ud                  
(~f0.0) goto (16|M0)                         L1880                  L1880                
L1648:
(W)     add (1|M0)               r2.0<1>:f     r78.0<0;1,0>:f    r78.1<0;1,0>:f   {Compacted,I@4}
(W)     add (1|M0)               r2.1<1>:f     r78.2<0;1,0>:f    r78.3<0;1,0>:f  
(W)     add (1|M0)               r3.1<1>:f     r78.4<0;1,0>:f    r78.5<0;1,0>:f   {I@3}
(W)     add (1|M0)               r3.2<1>:f     r78.6<0;1,0>:f    r78.7<0;1,0>:f  
(W)     add (1|M0)               r8.1<1>:f     r79.0<0;1,0>:f    r79.1<0;1,0>:f   {F@5}
(W)     add (1|M0)               r8.2<1>:f     r79.2<0;1,0>:f    r79.3<0;1,0>:f  
(W)     add (1|M0)               r9.1<1>:f     r79.4<0;1,0>:f    r79.5<0;1,0>:f   {I@2}
(W)     add (1|M0)               r9.2<1>:f     r79.6<0;1,0>:f    r79.7<0;1,0>:f  
(W)     add (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {Compacted,F@7}
(W)     add (1|M0)               r7.0<1>:f     r3.1<0;1,0>:f     r3.2<0;1,0>:f    {F@6}
(W)     add (1|M0)               r9.0<1>:f     r8.1<0;1,0>:f     r8.2<0;1,0>:f    {F@5}
(W)     add (1|M0)               r10.0<1>:f    r9.1<0;1,0>:f     r9.2<0;1,0>:f    {F@4}
(W)     add (1|M0)               r8.0<1>:f     r3.0<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r11.0<1>:f    r9.0<0;1,0>:f     r10.0<0;1,0>:f   {Compacted,F@2}
(W)     shl (1|M0)               r12.0<1>:d    r33.8<0;1,0>:ub   2:w              
(W)     add (1|M0)               r2.0<1>:f     r8.0<0;1,0>:f     r11.0<0;1,0>:f   {Compacted,F@1}
(W)     send.slm (1|M0)          null     r12     r2:1    0x0            0x02008504           {A@1,$8} // wr:1+1, rd:0; store.slm.d32x1t.a32
L1880:
        join (16|M0)                         L7656                                
L1896:
        sync.nop                             null                             {Compacted,$8.src}
(W)     send.slm (1|M0)          r2       r33     null:0  0x0            0x0210001F           {$9} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r33.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$9.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$10} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (16|M0)   (gt)f1.1   null<1>:d     r6.4<0;1,0>:ud    r40.0<1;1,0>:ud 
(~f1.1) goto (16|M0)                         L7656                  L7656                
L2024:
(W)     mov (1|M0)               r2.0<1>:ud    0x0:uw                             
(W)     mov (1|M0)               r14.0<1>:f    r6.4<0;1,0>:ud                   {Compacted}
        sync.nop                             null                             {Compacted,I@1}
        sync.nop                             null                             {Compacted,$10.src}
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x0210C500           {$11} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     add (1|M0)               r2.0<1>:d     r36.0<0;1,0>:d    r34.0<0;1,0>:d   {Compacted,$11.src}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.inv (1|M0)          r15.0<1>:f    r14.0<0;1,0>:f                   {$12}
(W)     mov (1|M0)               r35.3<1>:f    r2.0<0;1,0>:ud                   {Compacted,I@1}
(W)     add (1|M0)               r7.0<1>:f     r3.0<0;1,0>:f     0.0:f               {Compacted,$11.dst}
(W)     add3 (1|M0)              r3.0<1>:d     r36.0<0;0>:d      r34.0<0;0>:d      -r6.6<0>:d       {F@1}
(W)     add (1|M0)               r8.0<1>:f     r7.0<0;1,0>:f     r3.1<0;1,0>:f    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r6.6<0;1,0>:uw   {Compacted,I@1}
(W)     add (1|M0)               r9.0<1>:f     r8.0<0;1,0>:f     r3.2<0;1,0>:f    {Compacted,F@1}
(W)     mach (1|M0)              r8.0<1>:d     r3.0<0;1,0>:d     r6.3<0;1,0>:d    {Compacted,F@1}
(W)     mul (1|M0)               acc0.0<1>:d   r34.0<0;1,0>:d    r6.4<0;1,0>:uw   {Compacted}
(W)     add (1|M0)               r10.0<1>:f    r9.0<0;1,0>:f     r3.3<0;1,0>:f    {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r34.0<0;1,0>:d    r6.2<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r11.0<1>:f    r10.0<0;1,0>:f    r3.4<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r9.0<1>:d     r2.0<0;1,0>:d     r34.3<0;1,0>:d   {Compacted,I@1}
(W)     add (1|M0)               r12.0<1>:f    r11.0<0;1,0>:f    r3.5<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               acc0.0<1>:d   r9.0<0;1,0>:d     r6.8<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r10.0<1>:d    r9.0<0;1,0>:d     r6.4<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r13.0<1>:f    r12.0<0;1,0>:f    r3.6<0;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r3.1<1>:d     r34.10<0;1,0>:uw                
(W)     shl (1|M0)               r10.1<1>:d    r10.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     add (1|M0)               r16.0<1>:f    r13.0<0;1,0>:f    r3.7<0;1,0>:f    {Compacted,F@1}
(W)     and (1|M0)               r2.0<1>:d     r6.5<0;1,0>:d     30:w               {Compacted}
(W)     shl (1|M0)               r3.2<1>:d     r3.1<0;1,0>:d     2:w               {I@3}
(W)     addc (1|M0)              r12.0<1>:ud   r10.1<0;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,I@3}
(W)     mov (1|M0)               r2.1<1>:f     r6.5<0;1,0>:ud                  
        sync.allwr                           ($5,$12)                
(W)     mad (1|M0)               r17.0<1>:f    r37.0<0;0>:f      r15.0<0;0>:f      r16.0<0>:f       {Compacted,F@2}
(W)     shr (1|M0)               r11.0<1>:ud   r10.0<0;1,0>:ud   30:w              
(W)     cmp (16|M0)   (eq)f1.0   null<1>:d     r2.0<0;1,0>:d     0:w               {I@4}
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     subb (1|M0)              r46.0<1>:ud   r12.0<0;1,0>:ud   r3.2<0;1,0>:ud   {AccWrEn,I@4}
(W)     math.log (1|M0)          r35.4<1>:f    r37.1<0;1,0>:f                   {$13}
(W)     add3 (1|M0)              r7.0<1>:d     r8.0<0;0>:d       r34.3<0;0>:d      -r6.2<0>:d      
        sync.nop                             null                             {Compacted,F@2}
(W)     math.inv (1|M0)          r35.2<1>:f    r2.1<0;1,0>:f                    {$14}
(W)     add3 (1|M0)              r3.0<1>:ud    r13.0<0;0>:ud     r11.0<0;0>:ud     r4.7<0>:ud       {I@3}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.rsqt (1|M0)         r35.1<1>:f    r17.0<0;1,0>:f                   {$15}
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shr (1|M0)               r8.0<1>:ud    r3.1<0;1,0>:ud    30:w              
(W)     shr (1|M0)               r34.7<1>:ud   r6.5<0;1,0>:ud    1:w              
(W&f0.1) sel (1|M0)              r35.5<1>:d    r4.0<0;1,0>:d     r5.0<0;1,0>:d   
(W&f0.1) sel (1|M0)              r35.6<1>:d    r4.1<0;1,0>:d     r5.1<0;1,0>:d   
(W&f0.1) sel (1|M0)              r35.7<1>:d    r4.2<0;1,0>:d     r4.4<0;1,0>:d   
(W&f0.1) sel (1|M0)              r36.3<1>:d    r4.3<0;1,0>:d     r4.5<0;1,0>:d   
(W)     mov (1|M0)               r36.5<1>:d    r4.4<0;1,0>:d                   
(W)     mov (1|M0)               r36.6<1>:d    r4.5<0;1,0>:d                   
(W)     mov (1|M0)               r36.7<1>:d    r4.2<0;1,0>:d                   
(W)     mov (1|M0)               r37.2<1>:d    r4.3<0;1,0>:d                   
(W)     mov (1|M0)               r37.3<1>:d    r5.0<0;1,0>:d                   
(W)     mov (1|M0)               r37.4<1>:d    r5.1<0;1,0>:d                   
(W)     mov (1|M0)               r37.5<1>:d    r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r37.6<1>:d    r4.1<0;1,0>:d                   
(W)     mov (1|M0)               r37.7<1>:d    r5.4<0;1,0>:d                   
(W)     mov (1|M0)               r38.2<1>:d    r5.5<0;1,0>:d                   
(W)     mov (1|M0)               r38.3<1>:d    r5.2<0;1,0>:d                   
(W)     mov (1|M0)               r38.4<1>:d    r5.3<0;1,0>:d                   
(W)     mov (1|M0)               r38.5<1>:d    r5.6<0;1,0>:d                   
(W)     mov (1|M0)               r38.6<1>:d    r5.7<0;1,0>:d                   
(W)     mov (1|M0)               r38.7<1>:d    8:w                              
(W)     mov (1|M0)               r34.11<1>:uw  f1.0<0;1,0>:uw                  
(W)     mul (1|M0)               r38.1<1>:d    r7.0<0;1,0>:d     144:w               {Compacted}
(W)     add3 (1|M0)              r36.4<1>:ud   -r14.0<0;0>:ud    r3.0<0;0>:ud      -r8.0<0>:ud     
L2896:
        cmp (16|M0)   (lt)f1.0   null<1>:d     r40.0<1;1,0>:ud   0x80:uw             
(W)     mov (1|M0)               r46.1<1>:d    r40.0<0;1,0>:d                  
(f1.0)  sel (16|M0)              acc0.0<1>:f   r42.0<1;1,0>:f    r44.0<1;1,0>:f   {Compacted}
(W)     add (1|M0)               r46.2<1>:d    r46.1<0;1,0>:d    -r36.1<0;1,0>:d  {I@1}
        sync.allwr                           ($14,$15)                
        mul (16|M0)              r48.0<1>:f    acc0.0<1;1,0>:f   r35.1<0;1,0>:f   {Compacted,$13.dst}
(f0.1)  goto (16|M0)                         L3128                  L3128                
L2992:
(W)     shl (1|M0)               r2.0<1>:d     r46.2<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r8.0<1>:ud    r46.2<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r3.0<1>:ud    r2.0<0;1,0>:ud    r36.5<0;1,0>:ud  {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r3.2<2>:d     r3.0<0;1,0>:d                    {I@2}
(W)     add3 (1|M0)              r3.3<2>:ud    r7.0<0;0>:ud      r8.0<0;0>:ud      r36.6<0>:ud      {I@2}
        sync.nop                             null                             {Compacted,$2.src}
(W)     mov (2|M0)               r9.0<1>:ud    r3.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          r50      r9      null:0  0x0            0x0220D580           {A@1,$7} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        goto (16|M0)                         L3128                  L3272                
L3128:
        join (16|M0)                         L3272                                
L3144:
(W)     shl (1|M0)               r2.0<1>:d     r46.2<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r8.0<1>:ud    r46.2<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r3.0<1>:ud    r2.0<0;1,0>:ud    r36.7<0;1,0>:ud  {AccWrEn,I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r3.2<2>:d     r3.0<0;1,0>:d                    {I@2}
(W)     add3 (1|M0)              r3.3<2>:ud    r7.0<0;0>:ud      r8.0<0;0>:ud      r37.2<0>:ud      {I@2}
        sync.allrd                           ($2,$7)                
(W)     mov (2|M0)               r9.0<1>:ud    r3.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          r50      r9      null:0  0x0            0x0220D580           {A@1,$7} // wr:1+0, rd:2; load.ugm.d32x16t.a64
L3272:
        join (16|M0)                         L7656                                
L3288:
        cmp (16|M0)   (lt)f1.1   null<1>:d     r40.0<1;1,0>:ud   r6.5<0;1,0>:ud  
        sync.nop                             null                             {Compacted,$2.src}
        mul (16|M0)              r52.0<1>:f    r48.0<1;1,0>:f    r50.0<1;1,0>:f   {Compacted,$7.dst}
(~f1.1) goto (16|M0)                         L4520                  L4520                
L3336:
        cmp (16|M0)   (lt)f1.0   null<1>:d     r40.0<1;1,0>:ud   r34.7<0;1,0>:ud 
        add (16|M0)              r2.0<1>:d     r40.0<1;1,0>:d    -r34.7<0;1,0>:d  {Compacted}
(f1.0)  sel (16|M0)              r8.0<1>:d     r40.0<1;1,0>:d    r2.0<1;1,0>:d    {Compacted,I@1}
        sync.allrd                           ($0,$1,$4,$5,$6)                
        mov (16|M0)              r12.0<1>:f    r8.0<1;1,0>:ud                   {Compacted,I@1}
        mul (16|M0)              acc0.0<1>:f   r12.0<1;1,0>:f    -2.0:f               {Compacted,F@1}
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r35.2<0;1,0>:f   {Compacted}
        mul (16|M0)              r12.0<1>:f    acc0.0<1;1,0>:f   r35.4<0;1,0>:f   {Compacted}
        add (16|M0)              r10.0<1>:d    r40.0<1;1,0>:d    r34.7<0;1,0>:d   {Compacted,$3.src}
        sync.nop                             null                             {Compacted,F@1}
        math.exp (16|M0)         r14.0<1>:f    r12.0<1;1,0>:f                   {$8}
(W)     mov (1|M0)               f1.1<1>:uw    r34.11<0;1,0>:uw                
(f1.0)  sel (16|M0)              r54.0<1>:d    r10.0<1;1,0>:d    r2.0<1;1,0>:d    {Compacted,I@2}
        add (16|M0)              r58.0<1>:d    r38.0<0;1,0>:d    r54.0<1;1,0>:d   {Compacted,I@1}
        mul (16|M0)              r56.0<1>:f    r14.0<1;1,0>:f    r35.3<0;1,0>:f   {Compacted,$8.dst}
(W)     mov (1|M0)               r46.3<1>:d    r54.0<0;1,0>:d                  
(W)     mov (1|M0)               r46.4<1>:d    r58.0<0;1,0>:d                   {I@2}
(f1.1)  goto (16|M0)                         L3856                  L3856                
L3536:
        shl (16|M0)              r2.0<1>:d     r58.0<1;1,0>:d    2:w               {Compacted}
        addc (8|M0)              r8.0<1>:ud    r2.0<1;1,0>:ud    r35.5<0;1,0>:ud  {AccWrEn,Compacted,I@1}
        shl (16|M0)              r10.0<1>:d    r54.0<1;1,0>:d    2:w               {Compacted}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r3.0<1;1,0>:ud    r35.5<0;1,0>:ud  {AccWrEn}
        shr (16|M0)              r20.0<1>:ud   r58.0<1;1,0>:ud   30:w              
        mov (8|M8)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,F@1}
        addc (8|M0)              r16.0<1>:ud   r10.0<1;1,0>:ud   r35.7<0;1,0>:ud  {AccWrEn,Compacted,I@5}
        shr (16|M0)              r22.0<1>:ud   r54.0<1;1,0>:ud   30:w              
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r17.0<1>:ud   r11.0<1;1,0>:ud   r35.7<0;1,0>:ud  {AccWrEn}
        sync.nop                             null                             {Compacted,$3.src}
        add3 (8|M0)              r25.1<2>:ud   r12.0<1;0>:ud     r20.0<1;0>:ud     r35.6<0>:ud      {I@6}
        mov (8|M8)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M8)              r27.1<2>:ud   r14.0<1;0>:ud     r21.0<1;0>:ud     r35.6<0>:ud      {I@7}
        sync.nop                             null                             {Compacted,$4.src}
        add3 (8|M0)              r29.1<2>:ud   r18.0<1;0>:ud     r22.0<1;0>:ud     r36.3<0>:ud      {I@5}
        mov (8|M0)               r25.0<2>:d    r8.0<1;1,0>:d                   
        mov (8|M8)               r27.0<2>:d    r9.0<1;1,0>:d                   
        add3 (8|M8)              r31.1<2>:ud   r24.0<1;0>:ud     r23.0<1;0>:ud     r36.3<0>:ud      {I@5}
        mov (8|M0)               r29.0<2>:d    r16.0<1;1,0>:d                  
        mov (8|M8)               r31.0<2>:d    r17.0<1;1,0>:d                  
        send.ugm (16|M0)         r60      r25     null:0  0x0            0x08200580           {A@4,$3} // wr:4+0, rd:2; load.ugm.d32.a64
        send.ugm (16|M0)         r62      r29     null:0  0x0            0x08200580           {A@1,$4} // wr:4+0, rd:2; load.ugm.d32.a64
        goto (16|M0)                         L3856                  L4416                
L3856:
        join (16|M0)                         L4416                                
L3872:
(W)     add (1|M0)               r46.5<1>:d    r46.4<0;1,0>:d    -r36.1<0;1,0>:d 
(f0.1)  goto (16|M0)                         L4152                  L4152                
L3904:
(W)     shl (1|M0)               r2.0<1>:d     r46.5<0;1,0>:d    2:w               {Compacted,I@2}
(W)     add (1|M0)               r2.1<1>:d     r46.3<0;1,0>:d    -r36.1<0;1,0>:d 
(W)     addc (1|M0)              r3.0<1>:ud    r2.0<0;1,0>:ud    r37.3<0;1,0>:ud  {AccWrEn,I@2}
(W)     shl (1|M0)               r3.1<1>:d     r2.1<0;1,0>:d     2:w               {Compacted,I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r8.0<1>:ud    r3.1<0;1,0>:ud    r36.5<0;1,0>:ud  {AccWrEn,I@2}
(W)     shr (1|M0)               r8.1<1>:ud    r46.5<0;1,0>:ud   30:w              
(W)     shr (1|M0)               r8.2<1>:ud    r2.1<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r9.0<2>:f     r3.0<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r9.2<2>:d     r8.0<0;1,0>:d                    {I@4}
(W)     add3 (1|M0)              r9.1<2>:ud    r7.0<0;0>:ud      r8.1<0;0>:ud      r37.4<0>:ud      {I@4}
(W)     add3 (1|M0)              r9.3<2>:ud    r10.0<0;0>:ud     r8.2<0;0>:ud      r36.6<0>:ud      {I@3}
(W)     mov (2|M0)               r11.0<1>:f    r9.0<1;1,0>:f                    {Compacted,A@1}
(W)     mov (2|M0)               r12.0<1>:ud   r9.2<1;1,0>:ud                   {I@1}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r60      r11     null:0  0x0            0x0220D580           {$3} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     send.ugm (1|M0)          r62      r12     null:0  0x0            0x0220D580           {A@1,$4} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        goto (16|M0)                         L4152                  L4416                
L4152:
        join (16|M0)                         L4416                                
L4168:
(W)     shl (1|M0)               r2.0<1>:d     r46.5<0;1,0>:d    2:w               {Compacted}
(W)     add (1|M0)               r2.1<1>:d     r46.3<0;1,0>:d    -r36.1<0;1,0>:d 
(W)     addc (1|M0)              r3.0<1>:ud    r2.0<0;1,0>:ud    r37.5<0;1,0>:ud  {AccWrEn,I@2}
(W)     shl (1|M0)               r3.1<1>:d     r2.1<0;1,0>:d     2:w               {Compacted,I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r8.0<1>:ud    r3.1<0;1,0>:ud    r36.7<0;1,0>:ud  {AccWrEn,I@2}
(W)     shr (1|M0)               r8.1<1>:ud    r46.5<0;1,0>:ud   30:w              
(W)     shr (1|M0)               r8.2<1>:ud    r2.1<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r9.0<2>:f     r3.0<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r9.2<2>:d     r8.0<0;1,0>:d                    {I@4}
(W)     add3 (1|M0)              r9.1<2>:ud    r7.0<0;0>:ud      r8.1<0;0>:ud      r37.6<0>:ud      {I@4}
(W)     add3 (1|M0)              r9.3<2>:ud    r10.0<0;0>:ud     r8.2<0;0>:ud      r37.2<0>:ud      {I@3}
        sync.nop                             null                             {Compacted,$3.src}
(W)     mov (2|M0)               r11.0<1>:f    r9.0<1;1,0>:f                    {Compacted,A@1}
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (2|M0)               r12.0<1>:ud   r9.2<1;1,0>:ud                   {I@1}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r60      r11     null:0  0x0            0x0220D580           {$3} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     send.ugm (1|M0)          r62      r12     null:0  0x0            0x0220D580           {A@1,$4} // wr:1+0, rd:2; load.ugm.d32x16t.a64
L4416:
        join (16|M0)                         L4520                                
L4432:
        mul (16|M0)              acc0.0<1>:f   r60.0<1;1,0>:f    r35.1<0;1,0>:f   {Compacted,$3.dst}
        math.sin (16|M0)         r10.0<1>:f    r56.0<1;1,0>:f                   {$9}
        mul (16|M0)              r2.0<1>:f     acc0.0<1;1,0>:f   r62.0<1;1,0>:f   {Compacted,$4.dst}
        math.cos (16|M0)         r8.0<1>:f     r56.0<1;1,0>:f                   {$10}
(f1.0)  mov (16|M0)              r2.0<1>:f     -r2.0<1;1,0>:f                   {Compacted,F@1}
        sync.nop                             null                             {Compacted,$9.dst}
        mul (16|M0)              acc0.0<1>:f   r2.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,F@1}
        mad (16|M0)              r52.0<1>:f    acc0.0<1;0>:f     r8.0<1;0>:f       r52.0<1>:f       {$10.dst}
L4520:
        join (16|M0)                         L7656                                
L4536:
(f0.1)  goto (16|M0)                         L7472                  L7472                
L4552:
        cmp (16|M0)   (ne)f1.0   null<1>:f     r52.0<1;1,0>:f    r52.0<1;1,0>:f   {F@1}
(~f1.0) shr (16|M0)              r2.0<1>:ud    r52.0<1;1,0>:ud   16:w              
(~f1.0) and (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     1:w               {I@1}
(~f1.0) add3 (16|M0)             r8.0<1>:d     r2.0<1;0>:d       r52.0<1;0>:d      32767:w               {I@1}
(~f1.0) and (16|M0)              r52.0<1>:d    r8.0<1;1,0>:d     -65536:d               {A@1}
        cmp (16|M0)   (ne)f1.1   null<1>:f     r52.0<1;1,0>:f    r52.0<1;1,0>:f   {I@1}
(W)     mov (16|M0)              r2.0<1>:ud    0xFF800000:ud                             
(~f1.1) sel (16|M0)              r2.0<1>:f     (abs)r52.0<1;1,0>:f  inf:f            {I@1}
(W)     sel (8|M0)    (ge)f0.0   r7.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {F@1}
(W)     mov (4|M0)               r8.0<1>:ud    r7.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r9.0<1>:f     r7.0<1;1,0>:f     r8.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r10.0<1>:ud   r9.2<1;1,0>:ud                   {F@1}
        sync.nop                             null                             {Compacted,$3.src}
(W)     sel (2|M0)    (ge)f0.0   r11.0<1>:f    r9.0<1;1,0>:f     r10.0<1;1,0>:f   {I@1}
(W)     sel (1|M0)    (ge)f0.0   r46.6<1>:f    r11.0<0;1,0>:f    r11.1<0;1,0>:f   {F@1}
        sync.nop                             null                             {Compacted,$4.src}
(W)     mul (1|M0)               r12.0<1>:f    r46.6<0;1,0>:f    0x3E2AAAAB:f               {F@1}
        sync.allrd                           ($0,$1,$5,$6)                
(W)     sel (1|M0)    (ge)f0.0   r13.0<1>:f    r12.0<0;1,0>:f    1.953125e-03:f               {F@1}
(W)     sel (1|M0)    (lt)f0.0   r46.7<1>:f    r13.0<0;1,0>:f    448.0:f               {F@1}
(W)     cmp (16|M0)   (lt)f1.1   null<1>:f     r46.7<0;1,0>:f    0.015625:f               {F@1}
(f1.1)  goto (16|M0)                         L4984                  L4984                
L4888:
(W)     shr (1|M0)               r2.0<1>:ud    r46.7<0;1,0>:ud   20:w              
(W)     mov (1|M0)               r8.0<1>:f     7.34683e-40:f                              
(W)     and (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     1:w               {Compacted,I@1}
(W)     add3 (1|M0)              r7.0<1>:d     r3.0<0;0>:d       r46.7<0;0>:d      r8.0<0>:d        {A@1}
(W)     shr (1|M0)               r9.0<1>:ud    r7.0<0;1,0>:ud    20:w               {I@1}
(W)     add (1|M0)               r47.0<1>:d    r9.0<0;1,0>:d     -960:w               {Compacted,I@1}
        goto (16|M0)                         L4984                  L5032                
L4984:
        join (16|M0)                         L5032                                
L5000:
(W)     mul (1|M0)               r2.0<1>:f     r46.7<0;1,0>:f    512.0:f               {Compacted}
(W)     rnde (1|M0)              r3.0<1>:f     r2.0<0;1,0>:f                    {Compacted,F@1}
(W)     mov (1|M0)               r47.0<1>:ud   r3.0<0;1,0>:f                    {F@1}
L5032:
        join (16|M0)                         L7472                                
L5048:
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r47.0<0;1,0>:ud   0x8:uw              {I@2}
(f1.0)  goto (16|M0)                         L5120                  L5120                
L5080:
(W)     shl (1|M0)               r2.0<1>:d     r47.0<0;1,0>:d    20:w               {Compacted}
(W)     add (1|M0)               r47.1<1>:d    r2.0<0;1,0>:d     1006632960:d               {I@1}
        goto (16|M0)                         L5120                  L5152                
L5120:
        join (16|M0)                         L5152                                
L5136:
(W)     mov (1|M0)               r2.0<1>:f     r47.0<0;1,0>:ud                  {Compacted,I@3}
(W)     mul (1|M0)               r47.1<1>:f    r2.0<0;1,0>:f     1.953125e-03:f               {Compacted,F@1}
L5152:
        join (16|M0)                         L7472                                
L5168:
(W)     mul (1|M0)               r2.0<1>:f     r47.1<0;1,0>:f    0.25:f               {Compacted,F@1}
(W)     mul (1|M0)               r3.0<1>:f     r47.1<0;1,0>:f    0.75:f               {Compacted}
(W)     mul (1|M0)               r7.0<1>:f     r47.1<0;1,0>:f    1.25:f               {Compacted}
(W)     mul (1|M0)               r16.0<1>:f    r47.1<0;1,0>:f    1.75:f               {Compacted}
(W)     mul (1|M0)               r17.0<1>:f    r47.1<0;1,0>:f    2.5:f               {Compacted}
        cmp (16|M0)   (gt)f1.0   r8.0<1>:f     (abs)r52.0<1;1,0>:f  r2.0<0;1,0>:f {F@5}
        cmp (16|M0)   (ge)f1.1   r12.0<1>:f    (abs)r52.0<1;1,0>:f  r3.0<0;1,0>:f {F@5}
        cmp (16|M0)   (gt)f1.0   r10.0<1>:f    (abs)r52.0<1;1,0>:f  r7.0<0;1,0>:f {F@5}
(W)     mul (1|M0)               r24.0<1>:f    r47.1<0;1,0>:f    3.5:f               {Compacted}
(W)     mul (1|M0)               r2.0<1>:f     r47.1<0;1,0>:f    5.0:f               {Compacted}
        cmp (16|M0)   (ge)f1.1   r18.0<1>:f    (abs)r52.0<1;1,0>:f  r16.0<0;1,0>:f {F@7}
        cmp (16|M0)   (gt)f1.0   r20.0<1>:f    (abs)r52.0<1;1,0>:f  r17.0<0;1,0>:f {F@7}
        add3 (16|M0)             r14.0<1>:d    -r8.0<1;0>:d      -r12.0<1;0>:d     -r10.0<1>:d      {A@5}
        sync.nop                             null                             {Compacted,$3.src}
        cmp (16|M0)   (ge)f1.1   r26.0<1>:f    (abs)r52.0<1;1,0>:f  r24.0<0;1,0>:f {F@4}
        sync.nop                             null                             {Compacted,$4.src}
        cmp (16|M0)   (gt)f1.0   r28.0<1>:f    (abs)r52.0<1;1,0>:f  r2.0<0;1,0>:f {F@4}
        add3 (16|M0)             r22.0<1>:d    r14.0<1;0>:d      -r18.0<1;0>:d     -r20.0<1>:d      {A@1}
        shr (16|M0)              r30.0<1>:ud   r52.0<1;1,0>:ud   28:w              
        add3 (16|M0)             r68.0<1>:d    r22.0<1;0>:d      -r26.0<1;0>:d     -r28.0<1>:d      {A@1}
        and (16|M0)   (eq)f1.0   null<1>:d     r40.0<1;1,0>:d    1:w              
        bfn.0xEA (16|M0)         r8.0<1>:ud    r68.0<1;0>:ud     r30.0<1;0>:ud     r38.7<0>:ud      {I@2} // s0|s1&s2
(W)     mov (8|M0)               r10.0<2>:d    r8.1<2;1,0>:d                    {I@1}
(W)     mov (8|M0)               r10.1<2>:d    r8.0<2;1,0>:d                   
        and (16|M0)              r64.0<1>:d    r30.0<1;1,0>:d    8:w               {Compacted}
        mov (16|M0)              r66.0<1>:d    r10.0<1;1,0>:d                   {I@2}
(~f1.0) goto (16|M0)                         L5704                  L5704                
L5520:
        shr (16|M0)              r8.0<1>:ud    r40.0<1;1,0>:ud   1:w              
        add (16|M0)              r8.0<1>:d     r38.1<0;1,0>:d    r8.0<1;1,0>:d    {Compacted,I@1}
        addc (8|M0)              r10.0<1>:ud   r37.7<0;1,0>:ud   r8.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        shl (16|M0)              r2.0<1>:d     r66.0<1;1,0>:d    4:w               {Compacted}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r37.7<0;1,0>:ud   r9.0<1;1,0>:ud   {AccWrEn}
        bfn.0xFE (16|M0)         r2.0<1>:ud    r2.0<1;0>:ud      r68.0<1;0>:ud     r64.0<1>:ud      {I@3} // s0|s1|s2
        mov (8|M8)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r13.1<2>:ud   r12.0<1;1,0>:ud   r38.2<0;1,0>:ud  {I@4}
        mov (16|M0)              r20.0<1>:ud   r2.0<4;1,0>:ub                   {I@3}
        add (8|M8)               r15.1<2>:ud   r18.0<1;1,0>:ud   r38.2<0;1,0>:ud  {I@3}
        mov (8|M0)               r13.0<2>:d    r10.0<1;1,0>:d                  
        mov (8|M8)               r15.0<2>:d    r11.0<1;1,0>:d                  
        send.ugm (16|M0)         null     r13     r20:2   0x0            0x08000984           {A@1,$5} // wr:4+2, rd:0; store.ugm.d8u32.a64
L5704:
        join (16|M0)                         L7472                                
L5720:
(~f0.0) goto (16|M0)                         L5960                  L5960                
L5736:
(W)     cmp (1|M0)    (eq)f1.1   null<1>:f     r46.6<0;1,0>:f    inf:f              
        shr (16|M0)              r8.0<1>:ud    r40.0<1;1,0>:ud   4:w              
        add3 (16|M0)             r8.0<1>:d     r8.0<1;0>:d       r38.1<0;0>:d      128:w               {I@1}
(W&~f1.1) cmp (1|M0)  (ne)f1.1   null<1>:f     r46.6<0;1,0>:f    r46.6<0;1,0>:f  
        addc (8|M0)              r10.0<1>:ud   r37.7<0;1,0>:ud   r8.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r37.7<0;1,0>:ud   r9.0<1;1,0>:ud   {AccWrEn}
(W&~f1.1) sel (1|M0)             r2.0<2>:b     r47.0<0;1,0>:b    127:w              
        mov (8|M8)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$5.src}
        add (8|M0)               r13.1<2>:ud   r12.0<1;1,0>:ud   r38.2<0;1,0>:ud  {I@4}
        mov (16|M0)              r20.0<1>:ud   r2.0<0;1,0>:ub                   {I@3}
        add (8|M8)               r15.1<2>:ud   r18.0<1;1,0>:ud   r38.2<0;1,0>:ud  {I@3}
        mov (8|M0)               r13.0<2>:d    r10.0<1;1,0>:d                  
        mov (8|M8)               r15.0<2>:d    r11.0<1;1,0>:d                  
        send.ugm (16|M0)         null     r13     r20:2   0x0            0x08000984           {A@1,$6} // wr:4+2, rd:0; store.ugm.d8u32.a64
L5960:
        join (16|M0)                         L7472                                
L5976:
(W)     add3 (1|M0)              r2.0<1>:d     r38.0<0;0>:d      r46.1<0;0>:d      -r36.1<0>:d     
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shr (1|M0)               r8.0<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r3.0<1>:ud    r2.1<0;1,0>:ud    r38.3<0;1,0>:ud  {AccWrEn,I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r3.2<2>:d     r3.0<0;1,0>:d                    {I@2}
(W)     add3 (1|M0)              r3.3<2>:ud    r7.0<0;0>:ud      r8.0<0;0>:ud      r38.4<0>:ud      {I@2}
(W)     mov (2|M0)               r9.0<1>:ud    r3.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          r70      r9      null:0  0x0            0x0220D580           {A@1,$11} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        cmp (16|M0)   (ne)f1.1   null<1>:f     r70.0<1;1,0>:f    r70.0<1;1,0>:f   {$11.dst}
(~f1.1) shr (16|M0)              r2.0<1>:ud    r70.0<1;1,0>:ud   16:w              
(~f1.1) and (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     1:w               {I@1}
(~f1.1) add3 (16|M0)             r8.0<1>:d     r2.0<1;0>:d       r70.0<1;0>:d      32767:w               {I@1}
(~f1.1) and (16|M0)              r70.0<1>:d    r8.0<1;1,0>:d     -65536:d               {A@1}
        cmp (16|M0)   (ne)f1.1   null<1>:f     r70.0<1;1,0>:f    r70.0<1;1,0>:f   {I@1}
(W)     mov (16|M0)              r2.0<1>:f     -inf:f                               {Compacted}
(~f1.1) sel (16|M0)              r2.0<1>:f     (abs)r70.0<1;1,0>:f  inf:f           
(W)     sel (8|M0)    (ge)f0.0   r7.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {F@1}
(W)     mov (4|M0)               r8.0<1>:ud    r7.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r9.0<1>:f     r7.0<1;1,0>:f     r8.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r10.0<1>:ud   r9.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r11.0<1>:f    r9.0<1;1,0>:f     r10.0<1;1,0>:f   {I@1}
(W)     sel (1|M0)    (ge)f0.0   r47.2<1>:f    r11.0<0;1,0>:f    r11.1<0;1,0>:f   {F@1}
(W)     mul (1|M0)               r12.0<1>:f    r47.2<0;1,0>:f    0x3E2AAAAB:f               {F@1}
        sync.allrd                           ($5,$6)                
(W)     sel (1|M0)    (ge)f0.0   r13.0<1>:f    r12.0<0;1,0>:f    1.953125e-03:f               {F@1}
(W)     sel (1|M0)    (lt)f0.0   r47.3<1>:f    r13.0<0;1,0>:f    448.0:f               {F@1}
(W)     cmp (16|M0)   (lt)f1.1   null<1>:f     r47.3<0;1,0>:f    0.015625:f               {F@1}
(f1.1)  goto (16|M0)                         L6512                  L6512                
L6416:
(W)     shr (1|M0)               r2.0<1>:ud    r47.3<0;1,0>:ud   20:w              
(W)     mov (1|M0)               r8.0<1>:f     7.34683e-40:f                              
(W)     and (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     1:w               {Compacted,I@1}
(W)     add3 (1|M0)              r7.0<1>:d     r3.0<0;0>:d       r47.3<0;0>:d      r8.0<0>:d        {A@1}
(W)     shr (1|M0)               r9.0<1>:ud    r7.0<0;1,0>:ud    20:w               {I@1}
(W)     add (1|M0)               r47.4<1>:d    r9.0<0;1,0>:d     -960:w               {Compacted,I@1}
        goto (16|M0)                         L6512                  L6560                
L6512:
        join (16|M0)                         L6560                                
L6528:
(W)     mul (1|M0)               r2.0<1>:f     r47.3<0;1,0>:f    512.0:f               {Compacted}
(W)     rnde (1|M0)              r3.0<1>:f     r2.0<0;1,0>:f                    {Compacted,F@1}
(W)     mov (1|M0)               r47.4<1>:ud   r3.0<0;1,0>:f                    {F@1}
L6560:
        join (16|M0)                         L7472                                
L6576:
(W)     cmp (16|M0)   (lt)f1.1   null<1>:d     r47.4<0;1,0>:ud   0x8:uw              {I@2}
(f1.1)  goto (16|M0)                         L6648                  L6648                
L6608:
(W)     shl (1|M0)               r2.0<1>:d     r47.4<0;1,0>:d    20:w               {Compacted}
(W)     add (1|M0)               r47.5<1>:d    r2.0<0;1,0>:d     1006632960:d               {I@1}
        goto (16|M0)                         L6648                  L6680                
L6648:
        join (16|M0)                         L6680                                
L6664:
(W)     mov (1|M0)               r2.0<1>:f     r47.4<0;1,0>:ud                  {Compacted,I@3}
(W)     mul (1|M0)               r47.5<1>:f    r2.0<0;1,0>:f     1.953125e-03:f               {Compacted,F@1}
L6680:
        join (16|M0)                         L7472                                
L6696:
(W)     mul (1|M0)               r2.0<1>:f     r47.5<0;1,0>:f    0.25:f               {Compacted,F@1}
(W)     mul (1|M0)               r3.0<1>:f     r47.5<0;1,0>:f    0.75:f               {Compacted}
(W)     mul (1|M0)               r7.0<1>:f     r47.5<0;1,0>:f    1.25:f               {Compacted}
(W)     mul (1|M0)               r16.0<1>:f    r47.5<0;1,0>:f    1.75:f               {Compacted}
(W)     mul (1|M0)               r17.0<1>:f    r47.5<0;1,0>:f    2.5:f               {Compacted}
        cmp (16|M0)   (gt)f1.1   r8.0<1>:f     (abs)r70.0<1;1,0>:f  r2.0<0;1,0>:f {F@5}
        cmp (16|M0)   (ge)f1.1   r12.0<1>:f    (abs)r70.0<1;1,0>:f  r3.0<0;1,0>:f {F@5}
        cmp (16|M0)   (gt)f1.1   r10.0<1>:f    (abs)r70.0<1;1,0>:f  r7.0<0;1,0>:f {F@5}
(W)     mul (1|M0)               r24.0<1>:f    r47.5<0;1,0>:f    3.5:f               {Compacted}
(W)     mul (1|M0)               r2.0<1>:f     r47.5<0;1,0>:f    5.0:f               {Compacted}
        cmp (16|M0)   (ge)f1.1   r18.0<1>:f    (abs)r70.0<1;1,0>:f  r16.0<0;1,0>:f {F@7}
        cmp (16|M0)   (gt)f1.1   r20.0<1>:f    (abs)r70.0<1;1,0>:f  r17.0<0;1,0>:f {F@7}
        add3 (16|M0)             r14.0<1>:d    -r8.0<1;0>:d      -r12.0<1;0>:d     -r10.0<1>:d      {A@5}
        cmp (16|M0)   (ge)f1.1   r26.0<1>:f    (abs)r70.0<1;1,0>:f  r24.0<0;1,0>:f {F@4}
        cmp (16|M0)   (gt)f1.1   r28.0<1>:f    (abs)r70.0<1;1,0>:f  r2.0<0;1,0>:f {F@4}
        add3 (16|M0)             r22.0<1>:d    r14.0<1;0>:d      -r18.0<1;0>:d     -r20.0<1>:d      {A@1}
        shr (16|M0)              r30.0<1>:ud   r70.0<1;1,0>:ud   28:w              
        add3 (16|M0)             r72.0<1>:d    r22.0<1;0>:d      -r26.0<1;0>:d     -r28.0<1>:d      {A@1}
        bfn.0xEA (16|M0)         r8.0<1>:ud    r72.0<1;0>:ud     r30.0<1;0>:ud     r38.7<0>:ud      {I@1} // s0|s1&s2
(W)     mov (8|M0)               r10.0<2>:d    r8.1<2;1,0>:d                    {I@1}
(W)     mov (8|M0)               r10.1<2>:d    r8.0<2;1,0>:d                   
        and (16|M0)              r76.0<1>:d    r30.0<1;1,0>:d    8:w               {Compacted}
        mov (16|M0)              r74.0<1>:d    r10.0<1;1,0>:d                   {I@2}
(~f1.0) goto (16|M0)                         L7200                  L7200                
L7016:
        shr (16|M0)              r8.0<1>:ud    r40.0<1;1,0>:ud   1:w              
        add (16|M0)              r8.0<1>:d     r38.1<0;1,0>:d    r8.0<1;1,0>:d    {Compacted,I@1}
        addc (8|M0)              r10.0<1>:ud   r38.5<0;1,0>:ud   r8.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        shl (16|M0)              r2.0<1>:d     r74.0<1;1,0>:d    4:w               {Compacted}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r38.5<0;1,0>:ud   r9.0<1;1,0>:ud   {AccWrEn}
        bfn.0xFE (16|M0)         r2.0<1>:ud    r2.0<1;0>:ud      r72.0<1;0>:ud     r76.0<1>:ud      {I@3} // s0|s1|s2
        mov (8|M8)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r13.1<2>:ud   r12.0<1;1,0>:ud   r38.6<0;1,0>:ud  {I@4}
        mov (16|M0)              r20.0<1>:ud   r2.0<4;1,0>:ub                   {I@3}
        add (8|M8)               r15.1<2>:ud   r18.0<1;1,0>:ud   r38.6<0;1,0>:ud  {I@3}
        mov (8|M0)               r13.0<2>:d    r10.0<1;1,0>:d                  
        mov (8|M8)               r15.0<2>:d    r11.0<1;1,0>:d                  
        send.ugm (16|M0)         null     r13     r20:2   0x0            0x08000984           {A@1,$0} // wr:4+2, rd:0; store.ugm.d8u32.a64
L7200:
        join (16|M0)                         L7472                                
L7216:
(~f0.0) goto (16|M0)                         L7472                  L7600                
L7232:
(W)     cmp (1|M0)    (eq)f1.0   null<1>:f     r47.2<0;1,0>:f    inf:f              
        shr (16|M0)              r8.0<1>:ud    r40.0<1;1,0>:ud   4:w              
        add3 (16|M0)             r8.0<1>:d     r8.0<1;0>:d       r38.1<0;0>:d      128:w               {I@1}
(W&~f1.0) cmp (1|M0)  (ne)f1.0   null<1>:f     r47.2<0;1,0>:f    r47.2<0;1,0>:f  
        addc (8|M0)              r10.0<1>:ud   r38.5<0;1,0>:ud   r8.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r38.5<0;1,0>:ud   r9.0<1;1,0>:ud   {AccWrEn}
(W&~f1.0) sel (1|M0)             r2.0<2>:b     r47.16<0;1,0>:b   127:w              
        mov (8|M8)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$0.src}
        add (8|M0)               r13.1<2>:ud   r12.0<1;1,0>:ud   r38.6<0;1,0>:ud  {I@4}
        mov (16|M0)              r20.0<1>:ud   r2.0<0;1,0>:ub                   {I@3}
        add (8|M8)               r15.1<2>:ud   r18.0<1;1,0>:ud   r38.6<0;1,0>:ud  {I@3}
        mov (8|M0)               r13.0<2>:d    r10.0<1;1,0>:d                  
        mov (8|M8)               r15.0<2>:d    r11.0<1;1,0>:d                  
        send.ugm (16|M0)         null     r13     r20:2   0x0            0x08000984           {A@1,$1} // wr:4+2, rd:0; store.ugm.d8u32.a64
        goto (16|M0)                         L7472                  L7600                
L7472:
        join (16|M0)                         L7600                                
L7488:
(W)     shl (1|M0)               r2.0<1>:d     r46.1<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r8.0<1>:ud    r46.1<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r3.0<1>:ud    r46.0<0;1,0>:ud   r2.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r3.2<2>:d     r3.0<0;1,0>:d                    {I@2}
(W)     add3 (1|M0)              r3.3<2>:ud    r7.0<0;0>:ud      r36.4<0;0>:ud     r8.0<0>:ud       {I@2}
(W)     mov (2|M0)               r9.0<1>:ud    r3.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r52:2   0x0            0x0200C784           {A@1,$2} // wr:1+2, rd:0; store.ugm.d64x8t.a64
L7600:
        join (16|M0)                         L7656                                
L7616:
        add (16|M0)              r40.0<1>:d    r40.0<1;1,0>:d    128:w               {Compacted}
        cmp (16|M0)   (lt)f1.1   null<1>:d     r40.0<1;1,0>:ud   r6.4<0;1,0>:ud   {I@1}
(f1.1)  goto.b (16|M0)                       L7656                  L2896                
L7656:
        join (16|M0)                         L7672                                
L7672:
(W)     mov (8|M0)               r127.0<1>:f   r33.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L7696:
(W)     mov (16|M0)              null<1>:ud    0x65324A15:ud                             
(W)     mov (16|M0)              null<1>:ud    0xBD71FD68:ud                             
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
