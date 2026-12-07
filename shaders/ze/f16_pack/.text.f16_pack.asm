// f16_pack(x, up, words, flags): FP32 pairs to FP16 pairs; flags bit 0: SiLU(x) * up (native exp and
// reciprocal); bit 1: the rounding error v - FP16(v) instead. SIMD16, one lane per pair. Baseline f16_pack.cl.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x20:ud              {I@2}
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mad (1|M0)               r127.2<1>:ud  r127.2<0;0>:ud    r127.0<0;0>:uw    0x60:uw              {I@1}
(W)     mov (8|M0)               r4.0<1>:ud    r1.0<1;1,0>:ud                  
// Load the thread payload.
(W)     send.dc0 (8|M0)          r1       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:uw              {$0.src}
// Load the thread payload.
(W)     send.dc0 (8|M0)          r3       r127    null:0  0x0            0x021842FD           {A@1,$1} // wr:1h+0, rd:1; oword aligned block read x2
        nop                    
        nop                    
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                              {$1.src}
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
// Load the thread payload.
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x021842FD           {A@1,$2} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r2.0<1>:ud    r0.0<1;1,0>:ud                   {$0.dst}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     4:w               {Compacted,A@1}
(W)     and (1|M0)               r3.1<1>:d     r5.2<0;1,0>:d     1:w               {$2.dst}
        add3 (16|M0)             r6.0<1>:d     r3.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@2}
        shl (16|M0)              r8.0<1>:d     r6.0<1;1,0>:d     3:w               {Compacted,I@1}
        addc (8|M0)              r12.0<1>:ud   r8.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r10.0<1>:ud   r6.0<1;1,0>:ud    29:w              
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r9.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r16.1<2>:ud   r14.0<1;0>:ud     r10.0<1;0>:ud     r4.5<0>:ud       {I@2}
        mov (8|M8)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r16.0<2>:d    r12.0<1;1,0>:d                  
        add3 (8|M8)              r18.1<2>:ud   r15.0<1;0>:ud     r11.0<1;0>:ud     r4.5<0>:ud       {I@2}
        mov (8|M8)               r18.0<2>:d    r13.0<1;1,0>:d                  
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r3.1<0;1,0>:d     0:w              
// Load x[i], two floats per lane.
        send.ugm (16|M0)         r20      r16     null:0  0x0            0x08401580           {A@2,$3} // wr:4+0, rd:4; load.ugm.d32x2.a64
        mov (16|M0)              r24.0<1>:f    r20.0<1;1,0>:f                   {Compacted,$3.dst}
        mov (16|M0)              r26.0<1>:f    r22.0<1;1,0>:f                   {Compacted}
(f0.1)  goto (16|M0)                         L808                  L808                
L536:
        addc (8|M0)              r40.0<1>:ud   r8.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted}
        mul (16|M0)              r28.0<1>:f    r24.0<1;1,0>:f    -1.442695e+00:f               {F@2}
        mov (8|M0)               r46.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r41.0<1>:ud   r9.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r42.1<2>:ud   r46.0<1;0>:ud     r10.0<1;0>:ud     r4.7<0>:ud       {I@2}
        mov (8|M8)               r47.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r42.0<2>:d    r40.0<1;1,0>:d                  
        add3 (8|M8)              r44.1<2>:ud   r47.0<1;0>:ud     r11.0<1;0>:ud     r4.7<0>:ud       {I@2}
        mov (8|M8)               r44.0<2>:d    r41.0<1;1,0>:d                  
        mul (16|M0)              r32.0<1>:f    r26.0<1;1,0>:f    -1.442695e+00:f               {F@2}
// With flag 0 set: load up[i], two floats per lane.
        send.ugm (16|M0)         r48      r42     null:0  0x0            0x08401580           {A@1,$4} // wr:4+0, rd:4; load.ugm.d32x2.a64
        sync.nop                             null                             {Compacted,F@2}
        math.exp (16|M0)         r30.0<1>:f    r28.0<1;1,0>:f                   {$5}
        math.exp (16|M0)         r34.0<1>:f    r32.0<1;1,0>:f                   {@1,$6}
        add (16|M0)              r30.0<1>:f    r30.0<1;1,0>:f    1.0:f               {Compacted,$5.dst}
        add (16|M0)              r34.0<1>:f    r34.0<1;1,0>:f    1.0:f               {Compacted,$6.dst}
        math.inv (16|M0)         r30.0<1>:f    r30.0<1;1,0>:f                   {@2,$7}
        math.inv (16|M0)         r34.0<1>:f    r34.0<1;1,0>:f                   {@1,$8}
        mul (16|M0)              acc0.0<1>:f   r24.0<1;1,0>:f    r30.0<1;1,0>:f   {Compacted,$7.dst}
        mul (16|M0)              acc2.0<1>:f   r26.0<1;1,0>:f    r34.0<1;1,0>:f   {Compacted,$8.dst}
        mul (16|M0)              r24.0<1>:f    acc0.0<1;1,0>:f   r48.0<1;1,0>:f   {Compacted,$4.dst}
        mul (16|M0)              r26.0<1>:f    acc2.0<1;1,0>:f   r50.0<1;1,0>:f   {Compacted}
L808:
        join (16|M0)                         L824                                
L824:
(W)     and (1|M0)               r3.2<1>:d     r5.2<0;1,0>:d     2:w              
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r3.2<0;1,0>:d     0:w               {Compacted,I@1}
(f0.0)  goto (16|M0)                         L1008                  L1008                
L864:
        mov (8|M0)               r52.0<1>:hf   r24.0<1;1,0>:f                   {F@2}
        mov (8|M8)               r52.8<1>:hf   r25.0<1;1,0>:f                  
        mov (8|M0)               r53.0<1>:hf   r26.0<1;1,0>:f                   {F@3}
        mov (8|M8)               r53.8<1>:hf   r27.0<1;1,0>:f                  
        mov (8|M0)               r54.0<1>:f    r52.0<1;1,0>:hf                  {F@4}
        mov (8|M8)               r55.0<1>:f    r52.8<1;1,0>:hf                  {F@4}
        mov (8|M0)               r56.0<1>:f    r53.0<1;1,0>:hf                  {F@4}
        mov (8|M8)               r57.0<1>:f    r53.8<1;1,0>:hf                  {F@4}
        add (16|M0)              r24.0<1>:f    r24.0<1;1,0>:f    -r54.0<1;1,0>:f  {Compacted,F@3}
        add (16|M0)              r26.0<1>:f    r26.0<1;1,0>:f    -r56.0<1;1,0>:f  {Compacted,F@2}
L1008:
        join (16|M0)                         L1024                                
L1024:
        shl (16|M0)              r58.0<1>:d    r6.0<1;1,0>:d     2:w               {Compacted}
        addc (8|M0)              r60.0<1>:ud   r58.0<1;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        mov (16|M0)              r72.0<2>:hf   r26.0<1;1,0>:f                   {F@1}
        mov (8|M0)               r64.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r61.0<1>:ud   r59.0<1;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r62.0<1>:ud   r6.0<1;1,0>:ud    30:w              
        mov (8|M8)               r65.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (16|M0)              r70.0<2>:hf   r24.0<1;1,0>:f                  
        add3 (8|M0)              r66.1<2>:ud   r64.0<1;0>:ud     r62.0<1;0>:ud     r5.1<0>:ud       {I@2}
        add3 (8|M8)              r68.1<2>:ud   r65.0<1;0>:ud     r63.0<1;0>:ud     r5.1<0>:ud       {I@2}
        mov (16|M0)              r70.1<2>:uw   r72.0<2;1,0>:uw                  {A@1}
        mov (8|M0)               r66.0<2>:d    r60.0<1;1,0>:d                  
        mov (8|M8)               r68.0<2>:d    r61.0<1;1,0>:d                  
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
// Store the two halves as one dword per lane.
        send.ugm (16|M0)         null     r66     r70:2   0x0            0x08000584           {A@1,$9} // wr:4+2, rd:0; store.ugm.d32.a64
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L1240:
(W)     mov (16|M0)              null<1>:ud    0x44AF4788:ud                             
(W)     mov (16|M0)              null<1>:ud    0xC01EA101:ud                             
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
