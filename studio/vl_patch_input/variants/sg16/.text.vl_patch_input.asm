// As ocloc compiled the shipped .cl with intel_reqd_sub_group_size(16): SIMD16 logical subgroups, same 128-lane groups and
// dispatch, same arithmetic and stores. Not hand-edited.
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
        add3 (16|M0)             r6.0<1>:d     r3.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@4}
(W)     bfn.0xEA (1|M0)          r3.6<1>:ud    r3.5<0;0>:ud      r3.1<0;0>:ud      r4.3<0>:ud       {I@2} // s0|s1&s2
        shr (16|M0)              r12.0<1>:ud   r6.0<1;1,0>:ud    4:w               {I@2}
        add (16|M0)              r12.0<1>:d    r3.6<0;1,0>:d     r12.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.7<0;1,0>:d     r5.0<0;1,0>:uw   {Compacted,$2.dst}
(W)     shl (1|M0)               r3.3<1>:d     r2.6<0;1,0>:d     4:w              
(W)     mach (1|M0)              r14.0<1>:d    r2.7<0;1,0>:d     r5.0<0;1,0>:d    {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r12.0<1;1,0>:d    r5.0<0;1,0>:uw   {Compacted,I@4}
        mach (8|M0)              r12.0<1>:d    r12.0<1;1,0>:d    r5.0<0;1,0>:d    {Compacted}
(W)     mul (8|M8)               acc0.0<1>:d   r13.0<1;1,0>:d    r5.0<0;1,0>:uw  
(W)     and (1|M0)               r3.2<1>:d     r3.1<0;1,0>:d     -32:w              
        and (16|M0)              r8.0<1>:d     r6.0<1;1,0>:d     15:w               {Compacted}
(W)     and (1|M0)               r3.4<1>:d     r3.3<0;1,0>:d     16:w               {I@7}
        mach (8|M8)              r13.0<1>:d    r13.0<1;1,0>:d    r5.0<0;1,0>:d    {Compacted}
        bfn.0xFE (16|M0)         r10.0<1>:ud   r3.2<0;0>:ud      r3.4<0;0>:ud      r8.0<1>:ud       {I@2} // s0|s1|s2
        shl (16|M0)              r12.0<1>:d    r12.0<1;1,0>:d    5:w               {Compacted,I@2}
        add (16|M0)              r12.0<1>:d    r12.0<1;1,0>:d    r10.0<1;1,0>:d   {Compacted,I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        mul (16|M0)              r12.0<1>:d    r12.0<1;1,0>:d    3:w               {Compacted,I@2}
        add (16|M0)              r15.0<1>:d    r5.1<0;1,0>:d     r12.0<1;1,0>:d   {Compacted,I@1}
        send.ugm (16|M0)         r20      r15     null:0  a0.0        0x24200B00           {ExBSO,A@1,$3} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        add3 (16|M0)             r17.0<1>:d    r5.1<0;0>:d       r12.0<1;0>:d      2:w              
        send.ugm (16|M0)         r22      r17     null:0  a0.0        0x24200900           {ExBSO,A@1,$4} // wr:2+0, rd:2; load.ugm.d8u32.a32.bss[a0.0]
(W)     shl (1|M0)               r3.7<1>:d     r14.0<0;1,0>:d    2:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r4.4<1>:d     r3.7<0;1,0>:d     r2.6<0;1,0>:d    {I@2}
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
        mad (16|M0)              r33.0<1>:d    r6.0<1;0>:d       r4.4<0;0>:d       768:w               {I@1}
        shl (16|M0)              r40.0<1>:d    r33.0<1;1,0>:d    1:w               {Compacted,I@1}
        add (16|M0)              r35.0<1>:d    r5.2<0;1,0>:d     r40.0<1;1,0>:d   {Compacted,I@1}
        add3 (16|M0)             r42.0<1>:d    r5.2<0;0>:d       r40.0<1;0>:d      512:w              
        add3 (16|M0)             r46.0<1>:d    r5.2<0;0>:d       r40.0<1;0>:d      1024:w              
        mov (16|M0)              r19.0<1>:w    r20.0<2;1,0>:w                   {$3.dst}
        mov (16|M0)              r50.0<4>:ub   r19.0<2;1,0>:ub                  {I@1}
        mov (16|M0)              r52.0<4>:ub   r19.1<2;1,0>:ub                 
        mov (16|M0)              r24.0<1>:f    r50.0<4;1,0>:ub                  {Compacted,I@2}
        mov (16|M0)              r28.0<1>:f    r22.0<4;1,0>:ub                  {Compacted,$4.dst}
        mov (16|M0)              r26.0<1>:f    r52.0<4;1,0>:ub                  {Compacted,I@1}
        mul (16|M0)              acc0.0<1>:f   r24.0<1;1,0>:f    3.921569e-03:f               {F@3}
        mul (16|M0)              acc2.0<1>:f   r28.0<1;1,0>:f    3.921569e-03:f               {F@3}
        mul (16|M0)              r26.0<1>:f    r26.0<1;1,0>:f    3.921569e-03:f               {F@3}
        add (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   -0.5:f               {Compacted}
        add (16|M0)              acc2.0<1>:f   acc2.0<1;1,0>:f   -0.5:f               {Compacted}
        add (16|M0)              r26.0<1>:f    r26.0<1;1,0>:f    -0.5:f               {Compacted,F@3}
        mul (16|M0)              r24.0<1>:f    acc0.0<1;1,0>:f   2.0:f               {Compacted}
        mul (16|M0)              r28.0<1>:f    acc2.0<1;1,0>:f   2.0:f               {Compacted}
        mul (16|M0)              r26.0<1>:f    r26.0<1;1,0>:f    2.0:f               {Compacted,F@3}
        mov (8|M0)               r30.0<1>:hf   r24.0<1;1,0>:f                   {F@3}
        mov (8|M8)               r30.8<1>:hf   r25.0<1;1,0>:f                  
        mov (8|M0)               r32.0<1>:hf   r28.0<1;1,0>:f                   {F@4}
        mov (8|M8)               r32.8<1>:hf   r29.0<1;1,0>:f                  
        mov (8|M0)               r31.0<1>:hf   r26.0<1;1,0>:f                   {F@5}
        mov (8|M8)               r31.8<1>:hf   r27.0<1;1,0>:f                  
        mov (16|M0)              r37.0<1>:ud   r30.0<1;1,0>:uw                  {A@5}
        mov (16|M0)              r48.0<1>:ud   r32.0<1;1,0>:uw                  {A@3}
        mov (16|M0)              r44.0<1>:ud   r31.0<1;1,0>:uw                  {A@1}
        send.ugm (16|M0)         null     r35     r37:2   a0.0        0x24000B04           {ExBSO,A@3,$5} // wr:2+2, rd:0; store.ugm.d16u32.a32.bss[a0.0]
        send.ugm (16|M0)         null     r42     r44:2   a0.0        0x24000B04           {ExBSO,A@1,$6} // wr:2+2, rd:0; store.ugm.d16u32.a32.bss[a0.0]
        send.ugm (16|M0)         null     r46     r48:2   a0.0        0x24000B04           {ExBSO,$7} // wr:2+2, rd:0; store.ugm.d16u32.a32.bss[a0.0]
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT} // wr:1+0, rd:0; end of thread
L1128:
(W)     mov (16|M0)              null<1>:ud    0xA8E21176:ud                             
(W)     mov (16|M0)              null<1>:ud    0x37C78DC9:ud                             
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
