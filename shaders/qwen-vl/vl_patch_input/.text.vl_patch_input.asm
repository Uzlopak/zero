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
        sync.nop                             null                             {Compacted,$1.dst}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     7:w               {Compacted,A@1}
(W)     shl (1|M0)               r3.1<1>:d     r2.6<0;1,0>:d     3:w              
(W)     shl (1|M0)               r3.5<1>:d     r2.7<0;1,0>:d     5:w              
(W)     mov (1|M0)               r4.3<1>:d     16:w                              
        add3 (8|M0)              r8.0<1>:d     r3.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@4}
(W)     bfn.0xEA (1|M0)          r3.6<1>:ud    r3.5<0;0>:ud      r3.1<0;0>:ud      r4.3<0>:ud       {I@2} // s0|s1&s2
        shr (8|M0)               r7.0<1>:ud    r8.0<1;1,0>:ud    4:w               {I@2}
(W)     mul (1|M0)               acc0.0<1>:d   r2.7<0;1,0>:d     r5.0<0;1,0>:uw   {Compacted,$2.dst}
        add (8|M0)               r7.0<1>:d     r3.6<0;1,0>:d     r7.0<1;1,0>:d    {Compacted,I@2}
(W)     shl (1|M0)               r3.3<1>:d     r2.6<0;1,0>:d     4:w              
(W)     mach (1|M0)              r10.0<1>:d    r2.7<0;1,0>:d     r5.0<0;1,0>:d    {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r7.0<1;1,0>:d     r5.0<0;1,0>:uw   {Compacted,I@3}
(W)     and (1|M0)               r3.2<1>:d     r3.1<0;1,0>:d     -32:w              
        and (8|M0)               r9.0<1>:d     r8.0<1;1,0>:d     15:w               {Compacted}
(W)     and (1|M0)               r3.4<1>:d     r3.3<0;1,0>:d     16:w               {I@5}
        mach (8|M0)              r7.0<1>:d     r7.0<1;1,0>:d     r5.0<0;1,0>:d    {Compacted}
        bfn.0xFE (8|M0)          r6.0<1>:ud    r3.2<0;0>:ud      r3.4<0;0>:ud      r9.0<1>:ud       {I@2} // s0|s1|s2
        shl (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     5:w               {Compacted,I@2}
(W)     shl (1|M0)               r3.7<1>:d     r10.0<0;1,0>:d    2:w               {Compacted}
        add (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     r6.0<1;1,0>:d    {Compacted,I@2}
(W)     add (1|M0)               r5.1<1>:d     r3.7<0;1,0>:d     r2.6<0;1,0>:d    {I@2}
        mul (8|M0)               acc0.0<1>:ud  r7.0<1;1,0>:ud    0x3:uw              {I@2}
        mach (8|M0)              r15.0<1>:ud   r7.0<1;1,0>:ud    0x3:ud              {AccWrEn,Compacted}
(W)     mul (1|M0)               r10.1<1>:d    r5.1<0;1,0>:d     768:w               {Compacted,I@3}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r30.0<1>:d    r10.1<0;1,0>:d    r8.0<1;1,0>:d    {Compacted,I@2}
        addc (8|M0)              r11.0<1>:ud   r14.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        add3 (8|M0)              r42.0<1>:d    r10.1<0;0>:d      r8.0<1;0>:d       256:w              
        add3 (8|M0)              r12.0<1>:ud   acc0.0<1;0>:ud    r15.0<1;0>:ud     r4.5<0>:ud      
        mov (8|M0)               r16.0<2>:d    r11.0<1;1,0>:d                   {I@3}
        addc (8|M0)              r13.0<1>:ud   r11.0<1;1,0>:ud   0x2:ud              {AccWrEn,Compacted}
        mov (8|M0)               r16.1<2>:d    r12.0<1;1,0>:d                   {I@3}
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r22      r16     null:0  0x0            0x04100B80           {A@2,$3} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r19.1<2>:ud   r18.0<1;1,0>:ud   r12.0<1;1,0>:ud  {Compacted,I@1}
        mov (8|M0)               r19.0<2>:d    r13.0<1;1,0>:d                  
        shl (8|M0)               r31.0<1>:d    r30.0<1;1,0>:d    1:w               {Compacted}
        send.ugm (8|M0)          r23      r19     null:0  0x0            0x04100980           {A@2,$4} // wr:2+0, rd:1; load.ugm.d8u32.a64
        add3 (8|M0)              r43.0<1>:d    r10.1<0;0>:d      r8.0<1;0>:d       512:w              
        shl (8|M0)               r37.0<1>:d    r42.0<1;1,0>:d    1:w               {Compacted}
        addc (8|M0)              r32.0<1>:ud   r31.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        shl (8|M0)               r45.0<1>:d    r43.0<1;1,0>:d    1:w               {Compacted,I@3}
        mov (8|M0)               r33.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r38.0<1>:ud   r37.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@4}
        shr (8|M0)               r30.0<1>:ud   r30.0<1;1,0>:ud   31:w              
        mov (8|M0)               r44.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r46.0<1>:ud   r45.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shr (8|M0)               r42.0<1>:ud   r42.0<1;1,0>:ud   31:w              
        shr (8|M0)               r43.0<1>:ud   r43.0<1;1,0>:ud   31:w              
        mov (8|M0)               r48.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
        add3 (8|M0)              r34.1<2>:ud   r33.0<1;0>:ud     r30.0<1;0>:ud     r4.7<0>:ud       {I@6}
        add3 (8|M0)              r39.1<2>:ud   r44.0<1;0>:ud     r42.0<1;0>:ud     r4.7<0>:ud       {I@4}
        add3 (8|M0)              r49.1<2>:ud   r48.0<1;0>:ud     r43.0<1;0>:ud     r4.7<0>:ud       {I@3}
        mov (8|M0)               r34.0<2>:d    r32.0<1;1,0>:d                  
        mov (8|M0)               r39.0<2>:d    r38.0<1;1,0>:d                  
        mov (8|M0)               r49.0<2>:d    r46.0<1;1,0>:d                  
        mov (8|M0)               r21.0<1>:w    r22.0<2;1,0>:w                   {$3.dst}
        mov (8|M0)               r51.0<4>:ub   r21.0<2;1,0>:ub                  {I@1}
        mov (8|M0)               r52.0<4>:ub   r21.1<2;1,0>:ub                 
        mov (8|M0)               r24.0<1>:f    r51.0<4;1,0>:ub                  {Compacted,I@2}
        mov (8|M0)               r26.0<1>:f    r23.0<4;1,0>:ub                  {Compacted,$4.dst}
        mov (8|M0)               r25.0<1>:f    r52.0<4;1,0>:ub                  {Compacted,I@1}
        mul (8|M0)               acc0.0<1>:f   r24.0<1;1,0>:f    3.921569e-03:f               {F@3}
        mul (8|M0)               acc1.0<1>:f   r26.0<1;1,0>:f    3.921569e-03:f               {F@3}
        mul (8|M0)               acc2.0<1>:f   r25.0<1;1,0>:f    3.921569e-03:f               {F@3}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -0.5:f               {Compacted}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   -0.5:f               {Compacted}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   -0.5:f               {Compacted}
        mul (8|M0)               r24.0<1>:f    acc0.0<1;1,0>:f   2.0:f               {Compacted}
        mul (8|M0)               r26.0<1>:f    acc1.0<1;1,0>:f   2.0:f               {Compacted}
        mul (8|M0)               r25.0<1>:f    acc2.0<1;1,0>:f   2.0:f               {Compacted}
        mov (8|M0)               r27.0<1>:hf   r24.0<1;1,0>:f                   {F@3}
        mov (8|M0)               r29.0<1>:hf   r26.0<1;1,0>:f                   {F@3}
        mov (8|M0)               r28.0<1>:hf   r25.0<1;1,0>:f                   {F@3}
        mov (8|M0)               r36.0<1>:ud   r27.0<1;1,0>:uw                  {F@3}
        mov (8|M0)               r47.0<1>:ud   r29.0<1;1,0>:uw                  {F@2}
        mov (8|M0)               r41.0<1>:ud   r28.0<1;1,0>:uw                  {F@1}
        send.ugm (8|M0)          null     r34     r36:1   0x0            0x04000B84           {A@3,$5} // wr:2+1, rd:0; store.ugm.d16u32.a64
        send.ugm (8|M0)          null     r39     r41:1   0x0            0x04000B84           {A@1,$6} // wr:2+1, rd:0; store.ugm.d16u32.a64
        send.ugm (8|M0)          null     r49     r47:1   0x0            0x04000B84           {$7} // wr:2+1, rd:0; store.ugm.d16u32.a64
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT} // wr:1+0, rd:0; end of thread
L1320:
(W)     mov (16|M0)              null<1>:ud    0xB770F24B:ud                             
(W)     mov (16|M0)              null<1>:ud    0xDBEC139B:ud                             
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
