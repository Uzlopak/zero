// expert_lists at intel_reqd_sub_group_size(16), compiled from the shipped .cl with ocloc and not hand-edited:
// 16 logical lanes per subgroup (two SIMD8 halves on Arc 140T), otherwise the same code.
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
        mov (16|M0)              r6.0<1>:d     r1.0<1;1,0>:uw                   {A@1}
        sync.nop                             null                             {Compacted,$2.dst}
        cmp (16|M0)   (gt)f1.0   null<1>:d     r5.0<0;1,0>:ud    r6.0<1;1,0>:ud   {I@1}
(~f1.0) goto (16|M0)                         L512                  L512                
L344:
        add (16|M0)              r8.0<1>:d     r5.0<0;1,0>:d     r6.0<1;1,0>:d    {Compacted}
        shl (16|M0)              r10.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r12.0<1>:ud   r10.0<1;1,0>:ud   r4.2<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$1.dst}
        addc (8|M8)              r13.0<1>:ud   r11.0<1;1,0>:ud   r4.2<0;1,0>:ud   {AccWrEn}
        mov (16|M0)              r19.0<1>:d    0:w                              
        mov (8|M8)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r15.1<2>:ud   r3.0<1;0>:ud      r8.0<1;0>:ud      r4.3<0>:ud       {I@4}
        add3 (8|M8)              r17.1<2>:ud   r14.0<1;0>:ud     r9.0<1;0>:ud      r4.3<0>:ud       {I@2}
        mov (8|M0)               r15.0<2>:d    r12.0<1;1,0>:d                  
        mov (8|M8)               r17.0<2>:d    r13.0<1;1,0>:d                  
        send.ugm (16|M0)         null     r15     r19:2   0x0            0x08000584           {A@1,$3} // wr:4+2, rd:0; store.ugm.d32.a64
L512:
        join (16|M0)                         L528                                
L528:
(W)     send.ugm (1|M0)          r21      r2      null:0  0x0            0x0210001F           {$4} // wr:1+0, rd:1; fence.ugm.none.group
(W)     mov (1|M0)               r22.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r22.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r21.0<1;1,0>:ud                  {$4.dst}
(W)     send.gtwy (1|M0)         null     r22     null:0  0x0            0x02000004           {A@2,$5} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(~f1.0) goto (16|M0)                         L1872                  L1872                
L632:
        shl (16|M0)              r23.0<1>:d    r6.0<1;1,0>:d     2:w               {Compacted}
        addc (8|M0)              r25.0<1>:ud   r4.0<0;1,0>:ud    r23.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        mov (8|M0)               r27.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r26.0<1>:ud   r4.0<0;1,0>:ud    r24.0<1;1,0>:ud  {AccWrEn}
        add (8|M0)               r29.1<2>:ud   r27.0<1;1,0>:ud   r4.1<0;1,0>:ud   {I@2}
        mov (8|M8)               r28.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r29.0<2>:d    r25.0<1;1,0>:d                  
        add (8|M8)               r31.1<2>:ud   r28.0<1;1,0>:ud   r4.1<0;1,0>:ud   {I@2}
        mov (8|M8)               r31.0<2>:d    r26.0<1;1,0>:d                  
        send.ugm (16|M0)         r40      r29     null:0  0x0            0x08200580           {A@1,$6} // wr:4+0, rd:2; load.ugm.d32.a64
        cmp (16|M0)   (eq)f0.1   null<1>:d     r40.0<1;1,0>:d    0:w               {$6.dst}
(f0.1)  goto (16|M0)                         L1872                  L1872                
L792:
        addc (8|M0)              r35.0<1>:ud   r4.2<0;1,0>:ud    r23.0<1;1,0>:ud  {AccWrEn,Compacted}
        add3 (16|M0)             r33.0<1>:d    r5.0<0;0>:d       r40.0<1;0>:d      -1:w              
        mov (8|M0)               r37.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r36.0<1>:ud   r4.2<0;1,0>:ud    r24.0<1;1,0>:ud  {AccWrEn}
        add (8|M0)               r42.1<2>:ud   r37.0<1;1,0>:ud   r4.3<0;1,0>:ud   {I@2}
        mov (8|M8)               r38.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r42.0<2>:d    r35.0<1;1,0>:d                  
        add (8|M8)               r44.1<2>:ud   r38.0<1;1,0>:ud   r4.3<0;1,0>:ud   {I@2}
        mov (8|M8)               r44.0<2>:d    r36.0<1;1,0>:d                  
        addc (8|M0)              r48.0<1>:ud   r4.4<0;1,0>:ud    r23.0<1;1,0>:ud  {AccWrEn,Compacted}
        send.ugm (16|M0)         r46      r42     null:0  0x0            0x08200580           {A@2,$7} // wr:4+0, rd:2; load.ugm.d32.a64
        shl (16|M0)              r55.0<1>:d    r33.0<1;1,0>:d    2:w               {Compacted}
        mov (8|M0)               r39.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r49.0<1>:ud   r4.4<0;1,0>:ud    r24.0<1;1,0>:ud  {AccWrEn}
        shr (16|M0)              r58.0<1>:ud   r33.0<1;1,0>:ud   30:w              
        mov (8|M8)               r50.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r60.0<1>:ud   r55.0<1;1,0>:ud   r4.2<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        mov (16|M0)              r62.0<1>:d    0:w                              
        mov (8|M0)               r64.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r61.0<1>:ud   r56.0<1;1,0>:ud   r4.2<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r66.1<2>:ud   r64.0<1;0>:ud     r58.0<1;0>:ud     r4.3<0>:ud       {I@2}
        mov (8|M8)               r65.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r66.0<2>:d    r60.0<1;1,0>:d                  
        add3 (8|M8)              r68.1<2>:ud   r65.0<1;0>:ud     r59.0<1;0>:ud     r4.3<0>:ud       {I@2}
        mov (8|M8)               r68.0<2>:d    r61.0<1;1,0>:d                  
        add (8|M0)               r51.1<2>:ud   r39.0<1;1,0>:ud   r4.5<0;1,0>:ud  
        add (8|M8)               r53.1<2>:ud   r50.0<1;1,0>:ud   r4.5<0;1,0>:ud  
        mov (8|M0)               r51.0<2>:d    r48.0<1;1,0>:d                  
        mov (8|M8)               r53.0<2>:d    r49.0<1;1,0>:d                  
        addc (8|M0)              r72.0<1>:ud   r55.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r74.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r73.0<1>:ud   r56.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r76.1<2>:ud   r74.0<1;0>:ud     r58.0<1;0>:ud     r4.5<0>:ud       {I@2}
        mov (8|M8)               r75.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r76.0<2>:d    r72.0<1;1,0>:d                  
        add3 (8|M8)              r78.1<2>:ud   r75.0<1;0>:ud     r59.0<1;0>:ud     r4.5<0>:ud       {I@2}
        mov (8|M8)               r78.0<2>:d    r73.0<1;1,0>:d                  
        send.ugm (16|M0)         null     r66     r46:2   0x0            0x08000584           {$7} // wr:4+2, rd:0; store.ugm.d32.a64
        send.ugm (16|M0)         null     r42     r62:2   0x0            0x08000584           {$8} // wr:4+2, rd:0; store.ugm.d32.a64
        cmp (16|M0)   (eq)f1.1   null<1>:d     r46.0<1;1,0>:d    0:w              
        send.ugm (16|M0)         r70      r51     null:0  0x0            0x08200580           {$9} // wr:4+0, rd:2; load.ugm.d32.a64
        send.ugm (16|M0)         null     r76     r70:2   0x0            0x08000584           {A@2,$9} // wr:4+2, rd:0; store.ugm.d32.a64
(f1.1)  goto (16|M0)                         L1872                  L1872                
L1376:
(W)     mul (8|M0)               acc0.0<1>:d   r5.1<0;1,0>:d     r6.0<2;1,0>:uw   {Compacted}
        mach (8|M0)              r80.0<1>:d    r5.1<0;1,0>:d     r6.0<1;1,0>:d    {Compacted}
(W)     mul (8|M8)               acc0.0<1>:d   r5.1<0;1,0>:d     r7.0<2;1,0>:uw  
        mach (8|M8)              r81.0<1>:d    r5.1<0;1,0>:d     r7.0<1;1,0>:d    {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r33.0<1;1,0>:d    r5.2<0;1,0>:uw   {Compacted}
        mach (8|M0)              r82.0<1>:d    r33.0<1;1,0>:d    r5.1<0;1,0>:d    {Compacted}
(W)     mul (8|M8)               acc0.0<1>:d   r34.0<1;1,0>:d    r5.2<0;1,0>:uw  
(W)     mov (1|M0)               r5.2<1>:d     r4.6<0;1,0>:d                   
(W)     mov (1|M0)               r5.3<1>:d     r4.7<0;1,0>:d                   
(W)     mov (1|M0)               r5.4<1>:d     0:w                              
        mach (8|M8)              r83.0<1>:d    r34.0<1;1,0>:d    r5.1<0;1,0>:d    {Compacted}
L1504:
        add (16|M0)              r84.0<1>:d    r80.0<1;1,0>:d    r5.4<0;1,0>:d    {Compacted,I@2}
        shl (16|M0)              r86.0<1>:d    r84.0<1;1,0>:d    2:w               {Compacted,I@1}
        addc (8|M0)              r88.0<1>:ud   r86.0<1;1,0>:ud   r5.2<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r84.0<1>:ud   r84.0<1;1,0>:ud   30:w              
        mov (8|M0)               r90.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r89.0<1>:ud   r87.0<1;1,0>:ud   r5.2<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r92.1<2>:ud   r90.0<1;0>:ud     r84.0<1;0>:ud     r5.3<0>:ud       {I@2}
        mov (8|M8)               r91.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r92.0<2>:d    r88.0<1;1,0>:d                  
        add3 (8|M8)              r94.1<2>:ud   r91.0<1;0>:ud     r85.0<1;0>:ud     r5.3<0>:ud       {I@2}
        mov (8|M8)               r94.0<2>:d    r89.0<1;1,0>:d                  
        add (16|M0)              r104.0<1>:d   r82.0<1;1,0>:d    r5.4<0;1,0>:d    {Compacted}
        send.ugm (16|M0)         r96      r92     null:0  0x0            0x08200580           {A@2,$11} // wr:4+0, rd:2; load.ugm.d32.a64
        shl (16|M0)              r98.0<1>:d    r104.0<1;1,0>:d   2:w               {Compacted,I@1}
        addc (8|M0)              r100.0<1>:ud  r98.0<1;1,0>:ud   r5.2<0;1,0>:ud   {AccWrEn,Compacted,I@1}
(W)     add (1|M0)               r5.4<1>:d     r5.4<0;1,0>:d     1:w              
        mov (8|M0)               r102.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r101.0<1>:ud  r99.0<1;1,0>:ud   r5.2<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r104.0<1>:ud  r104.0<1;1,0>:ud  30:w              
        cmp (16|M0)   (lt)f0.0   null<1>:d     r5.4<0;1,0>:ud    r46.0<1;1,0>:ud  {I@4}
        mov (8|M8)               r110.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$10.src}
        add3 (8|M0)              r106.1<2>:ud  r102.0<1;0>:ud    r104.0<1;0>:ud    r5.3<0>:ud       {I@3}
        add3 (8|M8)              r108.1<2>:ud  r110.0<1;0>:ud    r105.0<1;0>:ud    r5.3<0>:ud       {I@2}
        mov (8|M0)               r106.0<2>:d   r100.0<1;1,0>:d                 
        mov (8|M8)               r108.0<2>:d   r101.0<1;1,0>:d                 
        sync.nop                             null                             {Compacted,$11.dst}
        send.ugm (16|M0)         null     r106    r96:2   0x0            0x08000584           {A@1,$10} // wr:4+2, rd:0; store.ugm.d32.a64
(f0.0)  goto.b (16|M0)                       L1872                  L1504                
L1872:
        join (16|M0)                         L1888                                
L1888:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L1912:
(W)     mov (16|M0)              null<1>:ud    0x4070C349:ud                             
(W)     mov (16|M0)              null<1>:ud    0x1C6ACFD7:ud                             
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
