// simd16: the shipped penalties.cl with intel_reqd_sub_group_size(16) in place of 8, compiled by ocloc and disassembled. Not hand-edited.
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
(W)     mov (8|M0)               r30.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.0<1>:d     r30.1<0;1,0>:d    7:w               {Compacted,A@1}
        mov (16|M0)              r8.0<1>:d     r1.0<1;1,0>:uw                  
(W)     shr (1|M0)               r2.1<1>:ud    r30.1<0;1,0>:ud   25:w              
        addc (8|M0)              r10.0<1>:ud   r2.0<0;1,0>:ud    r8.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r5.7<0;1,0>:d     1:w               {$2.dst}
        add (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud  r2.1<0;1,0>:ud   {I@3}
        addc (8|M8)              r11.0<1>:ud   r2.0<0;1,0>:ud    r9.0<1;1,0>:ud   {AccWrEn}
        add (8|M8)               r13.0<1>:ud   acc0.0<1;1,0>:ud  r2.1<0;1,0>:ud  
        addc (8|M0)              r38.0<1>:ud   r10.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        add (8|M0)               r44.0<1>:ud   acc0.0<1;1,0>:ud  r12.0<1;1,0>:ud  {I@4}
        addc (8|M8)              r39.0<1>:ud   r11.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,I@4}
        add (8|M8)               r45.0<1>:ud   acc0.0<1;1,0>:ud  r13.0<1;1,0>:ud  {I@4}
(W)     mul (1|M0)               acc0.0<1>:ud  r30.6<0;1,0>:ud   r5.12<0;1,0>:uw 
(W)     mach (1|M0)              r15.0<1>:ud   r30.6<0;1,0>:ud   r5.6<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r37.0<1>:f    r15.0<0;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r31.0<1>:f    r14.0<0;1,0>:f                   {Compacted,I@1}
(f0.1)  goto (16|M0)                         L3880                  L3880                
L544:
        cmp (16|M0)   (lt)f1.0   null<1>:d     r38.0<1;1,0>:ud   r5.6<0;1,0>:ud  
(f1.0)  cmp (16|M0)   (eq)f1.0   null<1>:d     r44.0<1;1,0>:d    0:w              
(~f1.0) goto (16|M0)                         L3880                  L5000                
L592:
        addc (8|M0)              r40.0<1>:ud   r31.0<0;1,0>:ud   r38.0<1;1,0>:ud  {AccWrEn,Compacted,F@1}
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r5.7<0;1,0>:d     0:w               {Compacted}
        add3 (8|M0)              r42.0<1>:ud   acc0.0<1;0>:ud    r37.0<0;0>:ud     r44.0<1>:ud     
        addc (8|M8)              r41.0<1>:ud   r31.0<0;1,0>:ud   r39.0<1;1,0>:ud  {AccWrEn}
        add3 (8|M8)              r43.0<1>:ud   acc0.0<1;0>:ud    r37.0<0;0>:ud     r45.0<1>:ud     
(f0.0)  goto (16|M0)                         L3664                  L3664                
L672:
        sync.nop                             null                             {Compacted,$1.dst}
        shl (16|M0)              r2.0<1>:d     r40.0<1;1,0>:d    2:w               {Compacted,I@3}
        addc (8|M0)              r8.0<1>:ud    r2.0<1;1,0>:ud    r5.2<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r22.0<1>:ud   r40.0<1;1,0>:ud   30:w              
        shl (16|M0)              r24.0<1>:d    r42.0<1;1,0>:d    2:w               {Compacted}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r3.0<1;1,0>:ud    r5.2<0;1,0>:ud   {AccWrEn}
        or (16|M0)               r28.0<1>:d    r24.0<1;1,0>:d    r22.0<1;1,0>:d   {Compacted,I@3}
        mov (8|M8)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r46.1<2>:ud   r10.0<1;0>:ud     r28.0<1;0>:ud     r5.3<0>:ud       {I@2}
        add3 (8|M8)              r48.1<2>:ud   r12.0<1;0>:ud     r29.0<1;0>:ud     r5.3<0>:ud       {I@2}
        mov (8|M0)               r46.0<2>:d    r8.0<1;1,0>:d                   
        mov (8|M8)               r48.0<2>:d    r9.0<1;1,0>:d                   
        addc (8|M0)              r14.0<1>:ud   r2.0<1;1,0>:ud    r5.0<0;1,0>:ud   {AccWrEn,Compacted}
        send.ugm (16|M0)         r50      r46     null:0  0x0            0x08200580           {A@2,$3} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r15.0<1>:ud   r3.0<1;1,0>:ud    r5.0<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r22.1<2>:ud   r16.0<1;0>:ud     r28.0<1;0>:ud     r5.1<0>:ud       {I@2}
        mov (8|M8)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r20.0<1>:ud   r2.0<1;1,0>:ud    r5.4<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r22.0<2>:d    r14.0<1;1,0>:d                  
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r21.0<1>:ud   r3.0<1;1,0>:ud    r5.4<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r33.1<2>:ud   r26.0<1;0>:ud     r28.0<1;0>:ud     r5.5<0>:ud       {I@2}
        mov (8|M8)               r32.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r33.0<2>:d    r20.0<1;1,0>:d                  
        add3 (8|M8)              r35.1<2>:ud   r32.0<1;0>:ud     r29.0<1;0>:ud     r5.5<0>:ud       {I@2}
        mov (8|M8)               r35.0<2>:d    r21.0<1;1,0>:d                  
        add3 (8|M8)              r24.1<2>:ud   r18.0<1;0>:ud     r29.0<1;0>:ud     r5.1<0>:ud      
        mov (8|M8)               r24.0<2>:d    r15.0<1;1,0>:d                  
        send.ugm (16|M0)         null     r33     r50:2   0x0            0x08000584           {A@3,$3} // wr:4+2, rd:0; store.ugm.d32.a64
        cmp (16|M0)   (eq)f0.1   null<1>:f     (abs)r50.0<1;1,0>:f  inf:f           
(~f0.1) cmp (16|M0)   (ne)f0.1   null<1>:f     (abs)r50.0<1;1,0>:f  (abs)r50.0<1;1,0>:f
        send.ugm (16|M0)         r52      r22     null:0  0x0            0x08200580           {A@1,$4} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$4.dst}
(~f0.1) cmp (16|M0)   (eq)f0.1   null<1>:d     r52.0<1;1,0>:d    0:w               {F@1}
(f0.1)  goto (16|M0)                         L3664                  L5000                
L1152:
(W)     addc (1|M0)              r2.0<1>:ud    r4.6<0;1,0>:ud    0x8:ud              {AccWrEn}
        cmp (16|M0)   (gt)f1.1   null<1>:f     r50.0<1;1,0>:f    0.0:f              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r8.1<2>:ud    r3.0<0;1,0>:ud    r4.7<0;1,0>:ud   {I@1}
(W)     send.ugm (1|M0)          r7       r8      null:0  0x0            0x0210A580           {A@1,$5} // wr:1+0, rd:1; load.ugm.d32x3t.a64
(W)     mov (2|M0)               r37.4<1>:ud   r7.1<1;1,0>:ud                   {$5.dst}
(W)     mov (1|M0)               r75.5<1>:f    r7.0<0;1,0>:f                    {Compacted}
(f1.1)  goto (16|M0)                         L1296                  L1296                
L1272:
        mul (16|M0)              r54.0<1>:f    r50.0<1;1,0>:f    r75.5<0;1,0>:f   {Compacted,F@1}
        goto (16|M0)                         L1296                  L3528                
L1296:
        join (16|M0)                         L3528                                
L1312:
(W)     shr (1|M0)               r2.0<1>:ud    r75.5<0;1,0>:ud   23:w              
        shr (16|M0)              r56.0<1>:ud   r50.0<1;1,0>:ud   23:w              
(W)     and (1|M0)               r31.1<1>:d    r2.0<0;1,0>:d     255:w               {Compacted,I@2}
        add (16|M0)              r8.0<1>:d     r56.0<1;1,0>:d    -191:w               {Compacted,I@2}
(W)     add (1|M0)               r3.0<1>:d     r31.1<0;1,0>:d    -191:w               {Compacted,I@2}
(W)     mov (1|M0)               r37.1<1>:f    1.0:f                               {Compacted}
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r3.0<0;1,0>:ud    0xFFFFFF81:ud              {I@1}
(~f0.1) cmp (16|M0)   (lt)f0.1   null<1>:d     r8.0<1;1,0>:ud    0xFFFFFF82:ud             
(f0.1)  goto (16|M0)                         L1552                  L1552                
L1424:
(W)     math.inv (1|M0)          r2.0<1>:f     r75.5<0;1,0>:f                   {$6}
        mul (16|M0)              acc0.0<1>:f   r2.0<0;1,0>:f     r50.0<1;1,0>:f   {Compacted,$6.dst}
(W)     mad (1|M0)               r4.3<1>:f     r37.1<0;0>:f      r2.0<0;0>:f       -r75.5<0>:f      {F@2}
        mad (16|M0)              acc2.0<1>:f   r50.0<1;0>:f      acc0.0<1;0>:f     -r75.5<0>:f     
(W)     mad (1|M0)               r12.0<1>:f    r2.0<0;0>:f       r2.0<0;0>:f       r4.3<0>:f        {Compacted,F@2}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r12.0<0>:f       {F@1}
        mad (16|M0)              acc2.0<1>:f   r50.0<1;0>:f      acc0.0<1;0>:f     -r75.5<0>:f     
        mad (16|M0)              r54.0<1>:f    acc0.0<1;0>:f     acc2.0<1;0>:f     r12.0<0>:f      
        goto (16|M0)                         L1552                  L3528                
L1552:
        join (16|M0)                         L3528                                
L1568:
(W)     add (1|M0)               r4.3<1>:d     r31.1<0;1,0>:d    -255:w              
        add (16|M0)              r2.0<1>:d     r56.0<1;1,0>:d    -255:w               {Compacted}
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r4.3<0;1,0>:ud    0xFFFFFF02:ud              {I@2}
(W)     mov (1|M0)               r37.2<1>:f    -0.0:f                               {Compacted}
(~f0.0) cmp (16|M0)   (lt)f0.0   null<1>:d     r2.0<1;1,0>:ud    0xFFFFFF02:ud              {I@2}
(f0.0)  goto (16|M0)                         L1712                  L1712                
L1648:
(W)     mov (1|M0)               r2.0<1>:f     (abs)r75.5<0;1,0>:f              {Compacted,I@2}
        add (16|M0)              r60.0<1>:d    r56.0<1;1,0>:d    -r31.1<0;1,0>:d  {Compacted}
        add (16|M0)              r8.0<1>:d     r50.0<1;1,0>:d    -r2.0<0;1,0>:d   {Compacted,F@1}
        mov (16|M0)              r62.0<1>:d    r75.5<0;1,0>:d                  
        asr (16|M0)              r58.0<1>:d    r8.0<1;1,0>:d     23:w               {Compacted,I@2}
        goto (16|M0)                         L1712                  L2312                
L1712:
        join (16|M0)                         L2312                                
L1728:
        cmp (16|M0)   (gt)f1.0   null<1>:d     r50.0<1;1,0>:ud   0x7F800000:ud             
(f1.0)  goto (16|M0)                         L2312                  L3504                
L1760:
(W)     mov (1|M0)               r75.4<1>:f    (abs)r75.5<0;1,0>:f             
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r75.4<0;1,0>:ud   0x7F800000:ud              {F@1}
(f0.1)  goto (16|M0)                         L2312                  L3440                
L1808:
        cmp (16|M0)   (eq)f0.0   null<1>:d     r56.0<1;1,0>:d    255:w               {Compacted}
(f0.0)  goto (16|M0)                         L2312                  L3352                
L1832:
(W)     cmp (16|M0)   (eq)f1.1   null<1>:d     r31.1<0;1,0>:d    255:w              
(f1.1)  goto (16|M0)                         L2312                  L3296                
L1864:
(W)     cmp (16|M0)   (eq)f1.0   null<1>:d     r75.4<0;1,0>:d    0:w              
(f1.0)  goto (16|M0)                         L2312                  L3200                
L1896:
        cmp (16|M0)   (eq)f0.1   null<1>:d     r50.0<1;1,0>:d    0:w              
(f0.1)  goto (16|M0)                         L2312                  L3160                
L1928:
        mul (16|M0)              r2.0<1>:f     r50.0<1;1,0>:f    0x4F800000:f               {Compacted}
(W)     and (1|M0)               r6.6<1>:d     r75.5<0;1,0>:d    2139095040:d              
        cmp (16|M0)   (lt)f1.1   null<1>:d     r50.0<1;1,0>:ud   0x800000:ud             
        shr (16|M0)              r8.0<1>:ud    r2.0<1;1,0>:ud    23:w               {F@1}
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r6.6<0;1,0>:d     0:w               {Compacted,I@3}
(W)     mov (1|M0)               r4.6<1>:hf    -qnan(0x1E0):hf                             
        add (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     -32:w               {Compacted,I@2}
(f1.1)  mov (16|M0)              r50.0<1>:f    r2.0<1;1,0>:f                    {Compacted,$3.src}
(f1.1)  sel (16|M0)              r72.0<1>:d    r4.6<0;1,0>:w     0:w               {F@2}
(f1.1)  sel (16|M0)              r64.0<1>:d    r8.0<1;1,0>:d     r56.0<1;1,0>:d   {Compacted,I@2}
(f0.0)  goto (16|M0)                         L2112                  L2112                
L2064:
(W)     mov (2|M0)               r74.4<1>:f    r75.4<1;1,0>:f                  
(W)     mov (1|M0)               r31.8<2>:b    0:w                              
        goto (16|M0)                         L2112                  L2224                
L2112:
        join (16|M0)                         L2224                                
L2128:
(W)     mul (1|M0)               r2.0<1>:f     r75.5<0;1,0>:f    0x4F800000:f               {Compacted}
(W)     mov (1|M0)               r31.8<2>:b    32:w                              
(W)     shr (1|M0)               r2.1<1>:ud    r2.0<0;1,0>:ud    23:w               {F@1}
(W)     mov (1|M0)               r75.4<1>:f    (abs)r2.0<0;1,0>:f               {Compacted}
(W)     and (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     255:w               {Compacted,I@1}
(W)     mov (1|M0)               r74.5<1>:d    r2.0<0;1,0>:d                   
(W)     mov (1|M0)               r74.4<1>:f    r75.4<0;1,0>:f                   {F@1}
(W)     add (1|M0)               r31.1<1>:d    r3.0<0;1,0>:d     -32:w               {Compacted,I@2}
L2224:
        join (16|M0)                         L2312                                
L2240:
        add (16|M0)              r2.0<1>:d     r50.0<1;1,0>:d    -r74.4<0;1,0>:d  {Compacted,F@1}
(W)     mov (1|M0)               r6.6<1>:d     r31.8<0;1,0>:ub                 
        asr (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     23:w               {Compacted,I@2}
        add (16|M0)              r60.0<1>:d    r64.0<1;1,0>:d    -r31.1<0;1,0>:d  {Compacted}
        mov (16|M0)              r62.0<1>:d    r74.5<0;1,0>:d                  
        add3 (16|M0)             r58.0<1>:d    r6.6<0;0>:d       r72.0<1;0>:d      r2.0<1>:d        {I@3}
L2312:
        join (16|M0)                         L3160                                
L2328:
(W)     mov (1|M0)               r2.0<1>:f     0x807FFFFF:f                               {I@2}
(W)     mov (1|M0)               r8.0<1>:f     1.0:f                               {Compacted}
        add (16|M0)              r14.0<1>:d    r58.0<1;1,0>:d    126:w               {Compacted}
        bfn.0xF8 (16|M0)         r12.0<1>:ud   r62.0<1;0>:ud     r2.0<0;0>:d       r8.0<0>:d        {A@1} // s0&s1|s2
        sync.nop                             null                             {Compacted,I@1}
        math.inv (16|M0)         r18.0<1>:f    r12.0<1;1,0>:f                   {$7}
        add (16|M0)              r16.0<1>:d    -r58.0<1;1,0>:d   -152:w               {Compacted}
        bfn.0xF8 (16|M0)         r10.0<1>:ud   r50.0<1;0>:ud     r2.0<0;0>:d       r8.0<0>:d        // s0&s1|s2
        mad (16|M0)              acc0.0<1>:f   r37.1<0;0>:f      r18.0<1;0>:f      -r12.0<1>:f      {$7.dst}
        and (16|M0)              r26.0<1>:d    r14.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@2}
        mul (16|M0)              acc2.0<1>:f   r18.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,I@2}
        mad (16|M0)              r66.0<1>:f    r18.0<1;0>:f      acc0.0<1;0>:f     r18.0<1>:f       {Compacted}
        cmp (16|M0)   (lt)f1.1   null<1>:d     r26.0<1;1,0>:d    0:w               {I@1}
        mad (16|M0)              acc0.0<1>:f   r10.0<1;0>:f      acc2.0<1;0>:f     -r12.0<1>:f     
        mad (16|M0)              r68.0<1>:f    acc2.0<1;0>:f     acc0.0<1;0>:f     r66.0<1>:f       {F@2}
        mad (16|M0)              r70.0<1>:f    r10.0<1;0>:f      r68.0<1;0>:f      -r12.0<1>:f      {Compacted,F@1}
(f1.1)  goto (16|M0)                         L2688                  L2688                
L2536:
        add (16|M0)              r8.0<1>:d     r60.0<1;1,0>:d    -253:w               {Compacted}
        asr (16|M0)              r10.0<1>:d    r60.0<1;1,0>:d    31:w               {Compacted,F@1}
        cmp (16|M0)   (lt)f0.1   r16.0<1>:ud   r8.0<1;1,0>:ud    0xFFFFFE85:ud              {I@2}
        add (16|M0)              r12.0<1>:d    r10.0<1;1,0>:d    248:w               {Compacted,I@2}
        xor (16|M0)              r12.0<1>:d    r12.0<1;1,0>:d    r10.0<1;1,0>:d   {Compacted,I@1}
        bfn.0xD8 (16|M0)         r12.0<1>:ud   r16.0<1;0>:ud     r12.0<1;0>:ud     r60.0<1>:ud      {I@1} // s0&s1|~s0&s2
        asr (16|M0)              r14.0<1>:d    r12.0<1;1,0>:d    1:w               {Compacted,I@1}
        add (16|M0)              r12.0<1>:d    r12.0<1;1,0>:d    -r14.0<1;1,0>:d  {Compacted,I@1}
        mad (16|M0)              r2.0<1>:f     r68.0<1;0>:f      r66.0<1;0>:f      r70.0<1>:f       {Compacted}
        shl (16|M0)              r14.0<1>:d    r14.0<1;1,0>:d    23:w               {Compacted}
        shl (16|M0)              r12.0<1>:d    r12.0<1;1,0>:d    23:w               {Compacted,I@2}
        add (16|M0)              r14.0<1>:d    r14.0<1;1,0>:d    r2.0<1;1,0>:d    {Compacted,A@1}
        add (16|M0)              r12.0<1>:d    r12.0<1;1,0>:d    1065353216:d               {I@2}
        mul (16|M0)              r54.0<1>:f    r14.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,A@1}
        goto (16|M0)                         L2688                  L3528                
L2688:
        join (16|M0)                         L3160                                
L2704:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        mad (16|M0)              r76.0<1>:f    r68.0<1;0>:f      r66.0<1;0>:f      r70.0<1>:f       {Compacted,A@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        cmp (16|M0)   (ne)f1.1   null<1>:f     r70.0<1;1,0>:f    0.0:f               {A@1}
        cmp (16|M0)   (ne)f1.0   r2.0<1>:f     r70.0<1;1,0>:f    0.0:f              
(f1.1)  cmp (16|M0)   (gt)f1.1   null<1>:d     r58.0<1;1,0>:d    -128:w               {F@2}
(W)     mov (1|M0)               r31.3<1>:d    8388608:d                              
        mov (16|M0)              r80.0<1>:d    -r2.0<1;1,0>:d                   {F@1}
(f1.1)  goto (16|M0)                         L2920                  L2920                
L2840:
        shl (16|M0)              r2.0<1>:d     r58.0<1;1,0>:d    23:w               {Compacted}
        and (16|M0)              r8.0<1>:d     r76.0<1;1,0>:d    -2139095041:d              
        add (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     2122317824:d               {I@2}
        bfn.0xFE (16|M0)         r10.0<1>:ud   r8.0<1;0>:ud      r80.0<1;0>:ud     r31.3<0>:ud      {I@2} // s0|s1|s2
        mul (16|M0)              r54.0<1>:f    r2.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,A@1}
        goto (16|M0)                         L2920                  L3528                
L2920:
        join (16|M0)                         L3160                                
L2936:
        and (16|M0)   (eq)f0.0   null<1>:d     r76.0<1;1,0>:d    4194304:d              
        and (16|M0)              r2.0<1>:d     r76.0<1;1,0>:d    -2147483648:d               {F@1}
        shl (16|M0)              r8.0<1>:d     r76.0<1;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               r4.3<1>:f     1.469368e-38:f                               {Compacted}
(W)     mov (1|M0)               r6.6<1>:f     0x7FFFFE:f                              
(f0.0)  sel (16|M0)              r10.0<1>:d    r4.3<0;1,0>:d     12582912:d               {F@2}
        bfn.0xF8 (16|M0)         r12.0<1>:ud   r8.0<1;0>:ud      r6.6<0;0>:d       r2.0<1>:ud       {A@1} // s0&s1|s2
(W)     mov (1|M0)               r20.0<1>:f    0.25:f                               {Compacted}
        bfn.0xEA (16|M0)         r16.0<1>:ud   r10.0<1;0>:ud     r76.0<1;0>:ud     r37.2<0>:ud      {I@2} // s0|s1&s2
        bfn.0xFE (16|M0)         r14.0<1>:ud   r12.0<1;0>:ud     r80.0<1;0>:ud     r31.3<0>:ud      {I@2} // s0|s1|s2
        bfn.0xEA (16|M0)         r22.0<1>:ud   r31.3<0;0>:ud     r76.0<1;0>:ud     r37.2<0>:ud      // s0|s1&s2
        mad (16|M0)              acc0.0<1>:f   r16.0<1;0>:f      r14.0<1;0>:f      r20.0<0>:f       {Compacted,A@1}
(W)     mov (1|M0)               r7.0<1>:f     qnan(0x3FFFFE):f                              
        mul (16|M0)              r24.0<1>:f    r22.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,I@1}
        add (16|M0)              r18.0<1>:f    acc0.0<1;1,0>:f   -r22.0<1;1,0>:f  {Compacted}
        bfn.0xF8 (16|M0)         r54.0<1>:ud   r24.0<1;0>:ud     r7.0<0;0>:d       r18.0<1>:ud      {A@1} // s0&s1|s2
        goto (16|M0)                         L3160                  L3528                
L3160:
        join (16|M0)                         L3200                                
L3176:
        mul (16|M0)              r54.0<1>:f    r50.0<1;1,0>:f    r75.5<0;1,0>:f   {Compacted,I@3}
        goto (16|M0)                         L3200                  L3528                
L3200:
        join (16|M0)                         L3296                                
L3216:
(W)     mov (1|M0)               r2.0<1>:d     2139095040:d                              
        cmp (16|M0)   (eq)f1.0   null<1>:d     r50.0<1;1,0>:d    0:w              
(W)     bfn.0xEA (1|M0)          r3.0<1>:ud    r2.0<0;0>:d       r75.5<0;0>:ud     r37.2<0>:ud      {I@2} // s0|s1&s2
        mul (16|M0)              acc0.0<1>:f   r3.0<0;1,0>:f     r50.0<1;1,0>:f   {Compacted,I@1}
(f1.0)  sel (16|M0)              r54.0<1>:f    acc0.0<1;1,0>:f   r3.0<0;1,0>:f    {Compacted}
        goto (16|M0)                         L3296                  L3528                
L3296:
        join (16|M0)                         L3352                                
L3312:
(W)     and (1|M0)               r2.0<1>:d     r75.5<0;1,0>:d    -2147483648:d              
        mul (16|M0)              r54.0<1>:f    r50.0<1;1,0>:f    r2.0<0;1,0>:f    {Compacted,I@1}
        goto (16|M0)                         L3352                  L3528                
L3352:
        join (16|M0)                         L3440                                
L3368:
(W)     and (1|M0)               r4.3<1>:d     r75.5<0;1,0>:d    -2147483648:d              
(W)     mov (1|M0)               r2.0<1>:f     qnan(0x3FFFFF):f                              
        bfn.0xF8 (16|M0)         r8.0<1>:ud    r50.0<1;0>:ud     r2.0<0;0>:d       r4.3<0>:ud       {A@1} // s0&s1|s2
        add (16|M0)              r54.0<1>:f    r8.0<1;1,0>:f     -r75.5<0;1,0>:f  {Compacted,I@1}
        goto (16|M0)                         L3440                  L3528                
L3440:
        join (16|M0)                         L3504                                
L3456:
(W)     add (1|M0)               r2.0<1>:f     r75.5<0;1,0>:f    r75.5<0;1,0>:f  
        mov (16|M0)              r54.0<1>:ud   r2.0<0;1,0>:ud                   {F@1}
        goto (16|M0)                         L3504                  L3528                
L3504:
        join (16|M0)                         L3528                                
L3520:
        add (16|M0)              r54.0<1>:f    r50.0<1;1,0>:f    r75.5<0;1,0>:f   {Compacted,I@3}
L3528:
        join (16|M0)                         L3664                                
L3544:
        mov (16|M0)              r8.0<1>:f     r52.0<1;1,0>:ud                  {Compacted}
        add (16|M0)              acc0.0<1>:f   r54.0<1;1,0>:f    -r37.4<0;1,0>:f  {Compacted,F@2}
        mul (16|M0)              acc2.0<1>:f   r37.5<0;1,0>:f    r8.0<1;1,0>:f    {Compacted,F@2}
        add (16|M0)              r2.0<1>:f     acc0.0<1;1,0>:f   -acc2.0<1;1,0>:f
        cmp (16|M0)   (eq)f1.0   null<1>:f     (abs)r2.0<1;1,0>:f  inf:f             {F@1}
(~f1.0) cmp (16|M0)   (ne)f1.0   null<1>:f     (abs)r2.0<1;1,0>:f  (abs)r2.0<1;1,0>:f
(f1.0)  mov (16|M0)              r2.0<1>:ud    0x7F800000:ud                              {F@1}
        send.ugm (16|M0)         null     r46     r2:2    0x0            0x08000584           {A@1,$8} // wr:4+2, rd:0; store.ugm.d32.a64
        goto (16|M0)                         L3664                  L5000                
L3664:
        join (16|M0)                         L3880                                
L3680:
        sync.nop                             null                             {Compacted,$8.src}
        shl (16|M0)              r2.0<1>:d     r40.0<1;1,0>:d    2:w               {Compacted,$1.dst}
        addc (8|M0)              r12.0<1>:ud   r2.0<1;1,0>:ud    r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r8.0<1>:ud    r40.0<1;1,0>:ud   30:w              
        shl (16|M0)              r10.0<1>:d    r42.0<1;1,0>:d    2:w               {Compacted}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r3.0<1;1,0>:ud    r5.0<0;1,0>:ud   {AccWrEn}
        or (16|M0)               r10.0<1>:d    r10.0<1;1,0>:d    r8.0<1;1,0>:d    {Compacted,I@3}
        mov (8|M8)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (16|M0)              r22.0<1>:d    0:w                              
        add3 (8|M0)              r15.1<2>:ud   r14.0<1;0>:ud     r10.0<1;0>:ud     r5.1<0>:ud       {I@3}
        add3 (8|M8)              r17.1<2>:ud   r20.0<1;0>:ud     r11.0<1;0>:ud     r5.1<0>:ud       {I@3}
        mov (8|M0)               r15.0<2>:d    r12.0<1;1,0>:d                  
        mov (8|M8)               r17.0<2>:d    r13.0<1;1,0>:d                  
        send.ugm (16|M0)         null     r15     r22:2   0x0            0x08000584           {A@1,$9} // wr:4+2, rd:0; store.ugm.d32.a64
        goto (16|M0)                         L3880                  L5000                
L3880:
        join (16|M0)                         L5000                                
L3896:
(W)     mov (2|M0)               r2.0<1>:ud    r4.6<1;1,0>:ud                   {$8.src}
(W)     send.ugm (1|M0)          r74      r2      null:0  0x0            0x02108580           {A@1,$10} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r74.0<0;1,0>:ud   r6.1<0;1,0>:ud   {$10.dst}
(f0.1)  goto (16|M0)                         L5000                  L5000                
L3960:
(W)     add (1|M0)               r2.0<1>:d     r74.0<0;1,0>:d    -r6.1<0;1,0>:d   {Compacted}
(W)     addc (1|M0)              r75.0<1>:ud   r2.0<0;1,0>:ud    r30.6<0;1,0>:ud  {AccWrEn,I@1}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$1.dst}
(W)     addc (1|M0)              r7.0<1>:ud    r75.0<0;1,0>:ud   0x1:ud              {AccWrEn,I@2}
(W)     mov (1|M0)               r31.4<1>:ud   r3.0<0;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r9.0<1>:ud    r4.6<0;1,0>:ud    0x4:ud              {AccWrEn}
(W)     add (1|M0)               r4.3<1>:ud    r8.0<0;1,0>:ud    r31.4<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r12.1<2>:ud   r10.0<0;1,0>:ud   r4.7<0;1,0>:ud   {I@1}
(W)     send.ugm (1|M0)          r11      r12     null:0  0x0            0x02108580           {A@1,$11} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     subb (1|M0)              r13.0<1>:ud   r7.0<0;1,0>:ud    r11.0<0;1,0>:ud  {AccWrEn,$11.dst}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r13.0<0;1,0>:ud   r7.0<0;1,0>:ud   {I@2}
(W)     add3 (1|M0)              r6.6<1>:ud    -r2.0<0;0>:ud     r4.3<0;0>:ud      0x0:uw              {I@2}
(W&f1.1) cmp (16|M0)  (eq)f1.1   null<1>:d     r6.6<0;1,0>:d     r4.3<0;1,0>:d    {I@1}
(W&~f1.1) cmp (16|M0) (gt)f1.1   null<1>:d     r6.6<0;1,0>:ud    r4.3<0;1,0>:ud  
(W&~f1.1) sel (1|M0)             r3.0<1>:d     r13.0<0;1,0>:d    0:w              
(W&~f1.1) sel (1|M0)             r8.0<1>:d     r6.6<0;1,0>:d     0:w              
        addc (8|M0)              r78.0<1>:ud   r3.0<0;1,0>:ud    r38.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
        add3 (8|M0)              r82.0<1>:ud   acc0.0<1;0>:ud    r8.0<0;0>:ud      r44.0<1>:ud      {I@2}
        addc (8|M8)              r79.0<1>:ud   r3.0<0;1,0>:ud    r39.0<1;1,0>:ud  {AccWrEn}
        cmp (16|M0)   (gt)f0.0   null<1>:d     r78.0<1;1,0>:ud   r75.0<0;1,0>:ud  {I@1}
        add3 (8|M8)              r83.0<1>:ud   acc0.0<1;0>:ud    r8.0<0;0>:ud      r45.0<1>:ud     
(f0.0)  cmp (16|M0)   (eq)f0.0   null<1>:d     r82.0<1;1,0>:d    r31.4<0;1,0>:d   {I@1}
(~f0.0) cmp (16|M0)   (gt)f0.0   null<1>:d     r82.0<1;1,0>:ud   r31.4<0;1,0>:ud 
(f0.0)  goto (16|M0)                         L5000                  L5000                
L4352:
(W)     mov (1|M0)               r31.5<1>:d    r5.0<0;1,0>:d                   
(W)     mov (1|M0)               r31.6<1>:d    r5.1<0;1,0>:d                   
(W)     mov (1|M0)               r31.7<1>:d    r4.4<0;1,0>:d                   
(W)     mov (1|M0)               r37.3<1>:d    r4.5<0;1,0>:d                   
L4416:
        shl (16|M0)              r2.0<1>:d     r78.0<1;1,0>:d    2:w               {Compacted}
        addc (8|M0)              r12.0<1>:ud   r2.0<1;1,0>:ud    r31.7<0;1,0>:ud  {AccWrEn,Compacted,I@1}
        shr (16|M0)              r8.0<1>:ud    r78.0<1;1,0>:ud   30:w              
        shl (16|M0)              r10.0<1>:d    r82.0<1;1,0>:d    2:w               {Compacted}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r3.0<1;1,0>:ud    r31.7<0;1,0>:ud  {AccWrEn}
        or (16|M0)               r10.0<1>:d    r10.0<1;1,0>:d    r8.0<1;1,0>:d    {Compacted,I@3}
        mov (8|M8)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($9,$12)                
        add3 (8|M0)              r15.1<2>:ud   r14.0<1;0>:ud     r10.0<1;0>:ud     r37.3<0>:ud      {I@2}
        add3 (8|M8)              r17.1<2>:ud   r20.0<1;0>:ud     r11.0<1;0>:ud     r37.3<0>:ud      {I@2}
        mov (8|M0)               r15.0<2>:d    r12.0<1;1,0>:d                  
        mov (8|M8)               r17.0<2>:d    r13.0<1;1,0>:d                  
        send.ugm (16|M0)         r84      r15     null:0  0x0            0x08200580           {A@1,$13} // wr:4+0, rd:2; load.ugm.d32.a64
        cmp (16|M0)   (lt)f0.0   null<1>:d     r84.0<1;1,0>:ud   r5.6<0;1,0>:ud   {$13.dst}
(~f0.0) goto (16|M0)                         L4840                  L4840                
L4624:
        addc (8|M0)              r2.0<1>:ud    r31.0<0;1,0>:ud   r84.0<1;1,0>:ud  {AccWrEn,Compacted}
        add (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud  r37.0<0;1,0>:ud 
        addc (8|M8)              r3.0<1>:ud    r31.0<0;1,0>:ud   r85.0<1;1,0>:ud  {AccWrEn}
        shl (16|M0)              r10.0<1>:d    r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        add (8|M8)               r9.0<1>:ud    acc0.0<1;1,0>:ud  r37.0<0;1,0>:ud 
        addc (8|M0)              r12.0<1>:ud   r10.0<1;1,0>:ud   r31.5<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        shr (16|M0)              r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        shl (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@3}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r11.0<1;1,0>:ud   r31.5<0;1,0>:ud  {AccWrEn}
        or (16|M0)               r8.0<1>:d     r8.0<1;1,0>:d     r2.0<1;1,0>:d    {Compacted,I@3}
        mov (8|M8)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r15.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r31.6<0>:ud      {I@2}
        add3 (8|M8)              r17.1<2>:ud   r20.0<1;0>:ud     r9.0<1;0>:ud      r31.6<0>:ud      {I@2}
        mov (8|M0)               r15.0<2>:d    r12.0<1;1,0>:d                  
        mov (8|M8)               r17.0<2>:d    r13.0<1;1,0>:d                  
        send.ugm (16|M0)         null     r15     null:0  0x0            0x08000588           {A@1,$12} // wr:4+0, rd:0; atomic_iinc.ugm.d32.a64
L4840:
        join (16|M0)                         L5000                                
L4856:
        addc (8|M0)              r86.0<1>:ud   r78.0<1;1,0>:ud   r6.3<0;1,0>:ud   {AccWrEn,Compacted}
        add (8|M0)               r82.0<1>:ud   acc0.0<1;1,0>:ud  r82.0<1;1,0>:ud 
        addc (8|M8)              r87.0<1>:ud   r79.0<1;1,0>:ud   r6.3<0;1,0>:ud   {AccWrEn}
        cmp (16|M0)   (gt)f1.0   null<1>:d     r86.0<1;1,0>:ud   r75.0<0;1,0>:ud  {I@1}
        add (8|M8)               r83.0<1>:ud   acc0.0<1;1,0>:ud  r83.0<1;1,0>:ud 
(f1.0)  cmp (16|M0)   (eq)f1.0   null<1>:d     r82.0<1;1,0>:d    r31.4<0;1,0>:d   {I@1}
(~f1.0) cmp (16|M0)   (gt)f1.0   null<1>:d     r82.0<1;1,0>:ud   r31.4<0;1,0>:ud 
(f1.0)  goto (16|M0)                         L5000                  L5000                
L4976:
        mov (16|M0)              r78.0<1>:f    r86.0<1;1,0>:f                   {Compacted}
(W)     jmpi                                 L4416                                
L5000:
        join (16|M0)                         L5016                                
L5016:
(W)     mov (8|M0)               r127.0<1>:f   r30.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L5040:
(W)     mov (16|M0)              null<1>:ud    0xB1CC6B10:ud                             
(W)     mov (16|M0)              null<1>:ud    0x4BDE6C6A:ud                             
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
