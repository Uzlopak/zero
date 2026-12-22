// As ocloc compiled the shipped .cl with -cl-intel-256-GRF-per-thread (SIMD8 as shipped, 256 GRF instead of 128). Not hand-edited.
L0:
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r255.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x20:ud              {I@2}
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mad (1|M0)               r255.2<1>:ud  r255.2<0;0>:ud    r255.0<0;0>:uw    0x60:uw              {I@1}
(W)     mov (8|M0)               r4.0<1>:ud    r1.0<1;1,0>:ud                  
(W)     send.dc0 (8|M0)          r1       r255    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x40:uw              {$0.src}
(W)     send.dc0 (8|M0)          r3       r255    null:0  0x0            0x021842FD           {A@1,$1} // wr:1h+0, rd:1; oword aligned block read x2
        nop                    
        nop                    
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud                              {$1.src}
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r5       r255    null:0  0x0            0x021842FD           {A@1,$2} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r2.0<1>:ud    r0.0<1;1,0>:ud                   {$0.dst}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     7:w               {Compacted,A@1}
(W)     shl (1|M0)               r3.1<1>:d     r2.6<0;1,0>:d     3:w              
(W)     shl (1|M0)               r3.5<1>:d     r2.7<0;1,0>:d     5:w              
(W)     mov (1|M0)               r4.3<1>:d     16:w                              
(W)     mul (1|M0)               acc0.0<1>:d   r2.7<0;1,0>:d     r5.0<0;1,0>:uw   {Compacted,$2.dst}
        add3 (8|M0)              r6.0<1>:d     r3.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@5}
(W)     shl (1|M0)               r3.3<1>:d     r2.6<0;1,0>:d     4:w              
(W)     mach (1|M0)              r10.0<1>:d    r2.7<0;1,0>:d     r5.0<0;1,0>:d    {Compacted}
(W)     bfn.0xEA (1|M0)          r3.6<1>:ud    r3.5<0;0>:ud      r3.1<0;0>:ud      r4.3<0>:ud       {I@5} // s0|s1&s2
(W)     and (1|M0)               r3.2<1>:d     r3.1<0;1,0>:d     -32:w              
        shr (8|M0)               r9.0<1>:ud    r6.0<1;1,0>:ud    4:w               {I@5}
        and (8|M0)               r8.0<1>:d     r6.0<1;1,0>:d     15:w               {Compacted}
(W)     and (1|M0)               r3.4<1>:d     r3.3<0;1,0>:d     16:w               {I@6}
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.7<1>:d     r10.0<0;1,0>:d    2:w               {Compacted,I@7}
        add (8|M0)               r9.0<1>:d     r3.6<0;1,0>:d     r9.0<1;1,0>:d    {Compacted,I@5}
(W)     mov (8|M0)               r255.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
        bfn.0xFE (8|M0)          r7.0<1>:ud    r3.2<0;0>:ud      r3.4<0;0>:ud      r8.0<1>:ud       {I@4} // s0|s1|s2
(W)     add (1|M0)               r4.4<1>:d     r3.7<0;1,0>:d     r2.6<0;1,0>:d    {I@3}
(W)     mul (8|M0)               acc0.0<1>:d   r9.0<1;1,0>:d     r5.0<0;1,0>:uw   {Compacted,I@3}
        mach (8|M0)              r9.0<1>:d     r9.0<1;1,0>:d     r5.0<0;1,0>:d    {Compacted}
        mad (8|M0)               acc0.0<1>:d   r6.0<1;0>:d       r4.4<0;0>:d       768:w               {I@3}
        shl (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     5:w               {Compacted,I@2}
        shl (8|M0)               r24.0<1>:d    acc0.0<1;1,0>:d   1:w              
        add (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     r7.0<1;1,0>:d    {Compacted,I@2}
        add (8|M0)               r22.0<1>:d    r5.2<0;1,0>:d     r24.0<1;1,0>:d   {Compacted,I@2}
        add3 (8|M0)              r25.0<1>:d    r5.2<0;0>:d       r24.0<1;0>:d      512:w              
        add3 (8|M0)              r27.0<1>:d    r5.2<0;0>:d       r24.0<1;0>:d      1024:w              
        mul (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     3:w               {Compacted,I@4}
        add (8|M0)               r11.0<1>:d    r5.1<0;1,0>:d     r9.0<1;1,0>:d    {Compacted,I@1}
        add3 (8|M0)              r12.0<1>:d    r5.1<0;0>:d       r9.0<1;0>:d       2:w              
        send.ugm (8|M0)          r14      r11     null:0  a0.0        0x22100B00           {ExBSO,A@2,$3} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        send.ugm (8|M0)          r15      r12     null:0  a0.0        0x22100900           {ExBSO,A@1,$4} // wr:1+0, rd:1; load.ugm.d8u32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        mov (8|M0)               r13.0<1>:w    r14.0<2;1,0>:w                   {$3.dst}
        mov (8|M0)               r18.0<1>:f    r15.0<4;1,0>:ub                  {Compacted,$4.dst}
        mov (8|M0)               r29.0<4>:ub   r13.0<2;1,0>:ub                  {I@1}
        mov (8|M0)               r30.0<4>:ub   r13.1<2;1,0>:ub                 
        mul (8|M0)               acc0.0<1>:f   r18.0<1;1,0>:f    3.921569e-03:f               {F@1}
        mov (8|M0)               r16.0<1>:f    r29.0<4;1,0>:ub                  {Compacted,I@2}
        mov (8|M0)               r17.0<1>:f    r30.0<4;1,0>:ub                  {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -0.5:f               {Compacted}
        mul (8|M0)               acc1.0<1>:f   r16.0<1;1,0>:f    3.921569e-03:f               {F@3}
        mul (8|M0)               acc2.0<1>:f   r17.0<1;1,0>:f    3.921569e-03:f               {F@3}
        mul (8|M0)               r18.0<1>:f    acc0.0<1;1,0>:f   2.0:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   -0.5:f               {Compacted}
        add (8|M0)               acc1.0<1>:f   acc2.0<1;1,0>:f   -0.5:f               {Compacted}
        mov (8|M0)               r21.0<1>:hf   r18.0<1;1,0>:f                   {F@3}
        mul (8|M0)               r16.0<1>:f    acc0.0<1;1,0>:f   2.0:f               {Compacted}
        mul (8|M0)               r17.0<1>:f    acc1.0<1;1,0>:f   2.0:f               {Compacted}
        mov (8|M0)               r28.0<1>:ud   r21.0<1;1,0>:uw                  {F@3}
        mov (8|M0)               r19.0<1>:hf   r16.0<1;1,0>:f                   {F@2}
        mov (8|M0)               r20.0<1>:hf   r17.0<1;1,0>:f                   {F@2}
        mov (8|M0)               r23.0<1>:ud   r19.0<1;1,0>:uw                  {F@2}
        mov (8|M0)               r26.0<1>:ud   r20.0<1;1,0>:uw                  {F@1}
        send.ugm (8|M0)          null     r22     r23:1   a0.0        0x22000B04           {ExBSO,A@2,$5} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r25     r26:1   a0.0        0x22000B04           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r27     r28:1   a0.0        0x22000B04           {ExBSO,$7} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
(W)     send.gtwy (1|M0)         null     r255    null:0  0x0            0x02000010           {EOT} // wr:1+0, rd:0; end of thread
L1064:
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
