// ple_decode: y[i] = FP16 scale * int8 from the engram's raw 34-byte Q8_0 blocks; i < n.
// Source of truth (bootstrapped from ../ple_decode.cl). SIMD16 logical, stateless 64-bit addressing.
// Arguments: r4 holds rows and y (64-bit) and r5.0 = n. r6 = i, r8 = block = i / 32, r24 = i % 32.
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
        add3 (16|M0)             r6.0<1>:d     r3.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@1}
        sync.nop                             null                             {Compacted,$2.dst}
        cmp (16|M0)   (lt)f0.0   null<1>:d     r6.0<1;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
// Lanes with i >= n exit.
(~f0.0) goto (16|M0)                         L976                  L976                
L368:
        shr (16|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    5:w              
        mul (8|M0)               acc0.0<1>:ud  r8.0<1;1,0>:ud    0x22:uw              {I@1}
        mach (8|M0)              r61.0<1>:ud   r8.0<1;1,0>:ud    0x22:ud              {AccWrEn,Compacted}
        and (16|M0)              r24.0<1>:d    r6.0<1;1,0>:d     31:w               {Compacted}
        mov (8|M0)               r59.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mul (8|M8)               acc0.0<1>:ud  r9.0<1;1,0>:ud    0x22:uw             
        mach (8|M8)              r62.0<1>:ud   r9.0<1;1,0>:ud    0x22:ud              {AccWrEn}
        shl (16|M0)              r46.0<1>:d    r6.0<1;1,0>:d     2:w               {Compacted}
        mov (8|M8)               r60.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (16|M0)              r14.0<1>:f    r61.0<1;1,0>:f                   {Compacted,A@3}
        mov (16|M0)              r10.0<1>:f    r59.0<1;1,0>:f                   {Compacted,I@1}
        addc (8|M0)              r12.0<1>:ud   r10.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted,F@1}
        shr (16|M0)              r50.0<1>:ud   r6.0<1;1,0>:ud    30:w              
        add3 (8|M0)              r16.0<1>:ud   acc0.0<1;0>:ud    r14.0<1;0>:ud     r4.5<0>:ud      
        addc (8|M8)              r13.0<1>:ud   r11.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn}
        mov (8|M0)               r18.0<2>:d    r12.0<1;1,0>:d                   {I@4}
        add3 (8|M8)              r17.0<1>:ud   acc0.0<1;0>:ud    r15.0<1;0>:ud     r4.5<0>:ud      
        addc (8|M0)              r26.0<1>:ud   r12.0<1;1,0>:ud   r24.0<1;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M8)               r20.0<2>:d    r13.0<1;1,0>:d                   {I@4}
        add (8|M0)               r28.0<1>:ud   acc0.0<1;1,0>:ud  r16.0<1;1,0>:ud 
        addc (8|M8)              r27.0<1>:ud   r13.0<1;1,0>:ud   r25.0<1;1,0>:ud  {AccWrEn}
        mov (8|M0)               r18.1<2>:d    r16.0<1;1,0>:d                  
        add (8|M8)               r29.0<1>:ud   acc0.0<1;1,0>:ud  r17.0<1;1,0>:ud  {I@6}
        addc (8|M0)              r30.0<1>:ud   r26.0<1;1,0>:ud   0x2:ud              {AccWrEn,Compacted,I@6}
        mov (8|M8)               r20.1<2>:d    r17.0<1;1,0>:d                  
        mov (8|M0)               r32.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r31.0<1>:ud   r27.0<1;1,0>:ud   0x2:ud              {AccWrEn,I@6}
// send: the block's FP16 scale.
        send.ugm (16|M0)         r22      r18     null:0  0x0            0x08200B80           {A@3,$3} // wr:4+0, rd:2; load.ugm.d16u32.a64
        mov (8|M8)               r33.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r34.1<2>:ud   r32.0<1;1,0>:ud   r28.0<1;1,0>:ud  {Compacted,I@3}
        add (8|M8)               r36.1<2>:ud   r33.0<1;1,0>:ud   r29.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r34.0<2>:d    r30.0<1;1,0>:d                  
        mov (8|M8)               r36.0<2>:d    r31.0<1;1,0>:d                  
        addc (8|M0)              r48.0<1>:ud   r46.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted}
// send: the signed byte at block + 2 + i % 32.
        send.ugm (16|M0)         r38      r34     null:0  0x0            0x08200980           {A@2,$4} // wr:4+0, rd:2; load.ugm.d8u32.a64
        mov (8|M0)               r52.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r49.0<1>:ud   r47.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r54.1<2>:ud   r52.0<1;0>:ud     r50.0<1;0>:ud     r4.7<0>:ud       {I@2}
        mov (8|M8)               r53.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r54.0<2>:d    r48.0<1;1,0>:d                  
        add3 (8|M8)              r56.1<2>:ud   r53.0<1;0>:ud     r51.0<1;0>:ud     r4.7<0>:ud       {I@2}
        mov (8|M8)               r56.0<2>:d    r49.0<1;1,0>:d                  
        mov (16|M0)              r58.0<1>:uw   r22.0<2;1,0>:uw                  {$3.dst}
        mov (16|M0)              acc0.0<1>:f   r58.0<1;1,0>:hf                  {I@1}
        mov (16|M0)              r42.0<1>:f    r38.0<4;1,0>:b                   {$4.dst}
        mul (16|M0)              r44.0<1>:f    acc0.0<1;1,0>:f   r42.0<1;1,0>:f   {Compacted,F@1}
// send: store y[i].
        send.ugm (16|M0)         null     r54     r44:2   0x0            0x08000584           {A@1,$5} // wr:4+2, rd:0; store.ugm.d32.a64
L976:
        join (16|M0)                         L992                                
L992:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L1016:
(W)     mov (16|M0)              null<1>:ud    0xF30484CA:ud                             
(W)     mov (16|M0)              null<1>:ud    0x7AB7F573:ud                             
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
