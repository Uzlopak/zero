// ple_conv: dilated causal convolution + SiLU per channel, residual += gated + it, and shift the history.
// Source of truth (bootstrapped from ../ple_conv.cl). SIMD16 logical, stateless 64-bit addressing.
// Arguments: normed, gated, weights, history, residual (64-bit), then channels (r5.6), taps (r5.7), dilation (r6.0).
// r64 = channel c.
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
(W)     mov (8|M0)               r61.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.0<1>:d     r61.1<0;1,0>:d    7:w               {Compacted,A@1}
        add3 (16|M0)             r64.0<1>:d    r2.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@1}
        sync.nop                             null                             {Compacted,$2.dst}
        cmp (16|M0)   (lt)f0.1   null<1>:d     r64.0<1;1,0>:ud   r5.6<0;1,0>:ud   {I@1}
        add (16|M0)              r62.0<1>:d    r2.0<0;1,0>:d     r1.0<1;1,0>:uw  
// Lanes with c >= channels exit.
(~f0.1) goto (16|M0)                         L2880                  L2880                
L384:
(W)     add (1|M0)               r2.0<1>:d     r5.7<0;1,0>:d     -1:w               {Compacted}
        shl (16|M0)              r67.0<1>:d    r64.0<1;1,0>:d    2:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r6.0<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r66.0<1>:d    r2.0<0;1,0>:d     r6.0<0;1,0>:d    {Compacted}
        addc (8|M0)              r7.0<1>:ud    r67.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        add3 (16|M0)             r12.0<1>:d    r62.0<1;0>:d      r4.0<0;0>:d       1:w              
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r8.0<1>:ud    r68.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r4.3<1>:d     r5.0<0;1,0>:d                   
        mov (8|M8)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r12.0<1;1,0>:d    r5.14<0;1,0>:uw  {Compacted,I@5}
        mach (8|M0)              r12.0<1>:d    r12.0<1;1,0>:d    r5.7<0;1,0>:d    {Compacted}
(W)     mul (8|M8)               acc0.0<1>:d   r13.0<1;1,0>:d    r5.14<0;1,0>:uw 
        mach (8|M8)              r13.0<1>:d    r13.0<1;1,0>:d    r5.7<0;1,0>:d    {Compacted}
        shr (16|M0)              r84.0<1>:ud   r64.0<1;1,0>:ud   30:w              
        add (16|M0)              r12.0<1>:d    r12.0<1;1,0>:d    -1:w               {Compacted,I@2}
        shl (16|M0)              r16.0<1>:d    r12.0<1;1,0>:d    2:w               {Compacted,I@1}
        addc (8|M0)              r18.0<1>:ud   r16.0<1;1,0>:ud   r4.3<0;1,0>:ud   {AccWrEn,Compacted,I@1}
(W)     mov (1|M0)               r6.1<1>:f     r5.1<0;1,0>:f                    {Compacted}
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r19.0<1>:ud   r17.0<1;1,0>:ud   r4.3<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r12.0<1>:ud   r12.0<1;1,0>:ud   30:w              
        mov (8|M8)               r23.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r24.1<2>:ud   r14.0<1;0>:ud     r84.0<1;0>:ud     r4.5<0>:ud      
        add3 (8|M8)              r26.1<2>:ud   r15.0<1;0>:ud     r85.0<1;0>:ud     r4.5<0>:ud      
        add3 (8|M0)              r28.1<2>:ud   r22.0<1;0>:ud     r12.0<1;0>:ud     r6.1<0>:ud       {A@1}
        mov (8|M0)               r24.0<2>:d    r7.0<1;1,0>:d                   
        add3 (8|M8)              r30.1<2>:ud   r23.0<1;0>:ud     r13.0<1;0>:ud     r6.1<0>:ud       {I@5}
        mov (8|M8)               r26.0<2>:d    r8.0<1;1,0>:d                   
        mov (8|M0)               r28.0<2>:d    r18.0<1;1,0>:d                  
        mov (8|M8)               r30.0<2>:d    r19.0<1;1,0>:d                  
// send: load normed[c] and the newest tap's weight.
        send.ugm (16|M0)         r69      r24     null:0  0x0            0x08200580           {A@3,$3} // wr:4+0, rd:2; load.ugm.d32.a64
        send.ugm (16|M0)         r32      r28     null:0  0x0            0x08200580           {A@1,$4} // wr:4+0, rd:2; load.ugm.d32.a64
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r5.7<0;1,0>:ud    0x1:uw             
        sync.nop                             null                             {Compacted,$4.dst}
        mul (16|M0)              r76.0<1>:f    r32.0<1;1,0>:f    r69.0<1;1,0>:f   {Compacted,$3.dst}
// Loop over the older taps.
(~f1.0) goto (16|M0)                         L1376                  L1376                
L832:
(W)     mul (8|M0)               acc0.0<1>:d   r64.0<1;1,0>:d    r5.14<0;1,0>:uw  {Compacted}
        mach (8|M0)              r71.0<1>:d    r64.0<1;1,0>:d    r5.7<0;1,0>:d    {Compacted}
(W)     mul (8|M8)               acc0.0<1>:d   r65.0<1;1,0>:d    r5.14<0;1,0>:uw 
        mach (8|M8)              r72.0<1>:d    r65.0<1;1,0>:d    r5.7<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r6.0<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted}
(W)     mov (1|M0)               r6.2<1>:f     r5.2<0;1,0>:f                   
(W)     mov (1|M0)               r6.3<1>:f     r5.3<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r6.4<1>:d     1:w                              
(W)     mov (1|M0)               r6.5<1>:d     0:w                              
(W)     mach (1|M0)              r73.0<1>:d    r6.0<0;1,0>:d     r5.6<0;1,0>:d    {Compacted}
L944:
        add (16|M0)              r8.0<1>:d     r71.0<1;1,0>:d    r6.5<0;1,0>:d    {Compacted,I@2}
        shl (16|M0)              r10.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r12.0<1>:ud   r10.0<1;1,0>:ud   r4.3<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r11.0<1;1,0>:ud   r4.3<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r28.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r6.1<0>:ud       {I@2}
        mov (8|M8)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r6.5<0;1,0>:d     r73.0<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r16.0<1>:d    r6.5<0;1,0>:d     r73.0<0;1,0>:d   {Compacted}
        mov (8|M0)               r28.0<2>:d    r12.0<1;1,0>:d                  
        add (16|M0)              r20.0<1>:d    r16.0<0;1,0>:d    r64.0<1;1,0>:d   {Compacted,I@2}
        shl (16|M0)              r22.0<1>:d    r20.0<1;1,0>:d    2:w               {Compacted,I@1}
        addc (8|M0)              r24.0<1>:ud   r22.0<1;1,0>:ud   r6.2<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        shr (16|M0)              r20.0<1>:ud   r20.0<1;1,0>:ud   30:w              
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r25.0<1>:ud   r23.0<1;1,0>:ud   r6.2<0;1,0>:ud   {AccWrEn}
        add3 (8|M8)              r30.1<2>:ud   r15.0<1;0>:ud     r9.0<1;0>:ud      r6.1<0>:ud      
        mov (8|M8)               r27.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r32.1<2>:ud   r26.0<1;0>:ud     r20.0<1;0>:ud     r6.3<0>:ud       {A@1}
        mov (8|M8)               r30.0<2>:d    r13.0<1;1,0>:d                  
        add3 (8|M8)              r34.1<2>:ud   r27.0<1;0>:ud     r21.0<1;0>:ud     r6.3<0>:ud       {I@3}
        mov (8|M0)               r32.0<2>:d    r24.0<1;1,0>:d                  
        mov (8|M8)               r34.0<2>:d    r25.0<1;1,0>:d                  
// send: load a tap weight and its history value.
        send.ugm (16|M0)         r36      r28     null:0  0x0            0x08200580           {A@4,$5} // wr:4+0, rd:2; load.ugm.d32.a64
        send.ugm (16|M0)         r42      r32     null:0  0x0            0x08200580           {A@1,$6} // wr:4+0, rd:2; load.ugm.d32.a64
(W)     add (1|M0)               r6.6<1>:d     r6.4<0;1,0>:d     1:w              
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r6.6<0;1,0>:ud    r5.7<0;1,0>:ud   {I@1}
        sync.nop                             null                             {Compacted,$6.dst}
        mad (16|M0)              r76.0<1>:f    r76.0<1;0>:f      r42.0<1;0>:f      r36.0<1>:f       {Compacted,$5.dst}
(~f1.0) goto (16|M0)                         L1376                  L1376                
L1328:
(W)     mov (1|M0)               r6.5<1>:d     r6.4<0;1,0>:d                   
(W)     mov (1|M0)               r6.4<1>:d     r6.6<0;1,0>:d                   
(W)     jmpi                                 L944                                
L1376:
        join (16|M0)                         L2880                                
L1392:
        addc (8|M0)              r2.0<1>:ud    r67.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted}
        mul (16|M0)              acc2.0<1>:f   r76.0<1;1,0>:f    -1.442695e+00:f               {F@1}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r3.0<1>:ud    r68.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,$1.dst}
        add3 (8|M0)              r20.1<2>:ud   r7.0<1;0>:ud      r84.0<1;0>:ud     r4.7<0>:ud       {I@2}
        mov (8|M8)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r11.0<1>:ud   r67.0<1;1,0>:ud   r5.4<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r20.0<2>:d    r2.0<1;1,0>:d                   
        mov (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r12.0<1>:ud   r68.0<1;1,0>:ud   r5.4<0;1,0>:ud   {AccWrEn}
        add3 (8|M8)              r22.1<2>:ud   r10.0<1;0>:ud     r85.0<1;0>:ud     r4.7<0>:ud       {I@5}
        mov (8|M8)               r22.0<2>:d    r3.0<1;1,0>:d                   
        mov (8|M8)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// send: load residual[c] and gated[c].
        send.ugm (16|M0)         r27      r20     null:0  0x0            0x08200580           {A@2,$7} // wr:4+0, rd:2; load.ugm.d32.a64
        add3 (8|M0)              r33.1<2>:ud   r15.0<1;0>:ud     r84.0<1;0>:ud     r5.5<0>:ud      
        add3 (8|M8)              r35.1<2>:ud   r26.0<1;0>:ud     r85.0<1;0>:ud     r5.5<0>:ud       {I@2}
        mov (8|M0)               r33.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M8)               r35.0<2>:d    r12.0<1;1,0>:d                  
(W)     mov (1|M0)               r24.0<1>:f    0xBF317200:f                              
        send.ugm (16|M0)         r39      r33     null:0  0x0            0x08200580           {A@1,$8} // wr:4+0, rd:2; load.ugm.d32.a64
        rndz (16|M0)             r18.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
(W)     mov (1|M0)               r32.0<1>:f    0xB5BFBE8E:f                              
        mad (16|M0)              acc0.0<1>:f   -r76.0<1;0>:f     r18.0<1;0>:f      r24.0<0>:f       {Compacted,F@2}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r18.0<1;0>:f      r32.0<0>:f       {Compacted,F@2}
        mul (16|M0)              r37.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
// SiLU of the sum.
        math.exp (16|M0)         r41.0<1>:f    r18.0<1;1,0>:f                   {$9}
        cmp (16|M0)   (gt)f0.1   null<1>:f     r76.0<1;1,0>:f    105.0:f              
        math.exp (16|M0)         r43.0<1>:f    r37.0<1;1,0>:f                   {@2,$10}
        cmp (16|M0)   (lt)f0.0   null<1>:f     r76.0<1;1,0>:f    -105.0:f              
        sync.nop                             null                             {Compacted,$10.dst}
        mul (16|M0)              acc0.0<1>:f   r41.0<1;1,0>:f    r43.0<1;1,0>:f   {Compacted,$9.dst}
        add (16|M0)              r41.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
(f0.1)  mov (16|M0)              r41.0<1>:f    1.0:f                               {Compacted}
(~f0.0) sel (16|M0)              r45.0<1>:f    r41.0<1;1,0>:f    inf:f               {F@1}
        and (16|M0)   (eq)f1.1   r47.0<1>:d    r45.0<1;1,0>:d    2139095040:d               {F@1}
        and (16|M0)   (eq)f1.0   null<1>:d     r45.0<1;1,0>:d    8388607:d              
        cmp (16|M0)   (eq)f0.0   null<1>:d     r47.0<1;1,0>:d    0:w               {Compacted,I@2}
        cmp (16|M0)   (ge)f0.1   null<1>:d     r47.0<1;1,0>:ud   0x64000000:ud             
(W)     mov (1|M0)               r52.0<1>:hf   0x1:hf                             
(W)     mov (1|M0)               r49.0<1>:f    0x4F800000:f                               {Compacted}
(f0.0)  sel (16|M0)              acc0.0<1>:uw  r52.0<0;1,0>:uw   0x0:uw              {F@2}
(f1.0)  sel (16|M0)              acc2.0<1>:uw  r52.0<0;1,0>:uw   0x0:uw             
(f1.1)  sel (16|M0)              r50.0<1>:f    r49.0<0;1,0>:f    1.0:f               {Compacted,F@1}
(f0.1)  mov (16|M0)              r50.0<1>:f    0x2F800000:f                               {Compacted}
        or (16|M0)    (ne)f0.0   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
        mul (16|M0)              r55.0<1>:f    r45.0<1;1,0>:f    r50.0<1;1,0>:f   {Compacted,F@1}
        math.inv (16|M0)         r55.0<1>:f    r55.0<1;1,0>:f                   {@1,$11}
(W)     not (1|M0)               f1.1<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
        sync.nop                             null                             {Compacted,$11.dst}
        mul (16|M0)              acc0.0<1>:f   r55.0<1;1,0>:f    r76.0<1;1,0>:f   {Compacted,A@2}
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r50.0<1;1,0>:f   {Compacted}
(f1.1)  cmp (16|M0)   (eq)f1.1   null<1>:f     r76.0<1;1,0>:f    r45.0<1;1,0>:f   {I@1}
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r66.0<0;1,0>:ud   0x1:uw             
(~f1.1) sel (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f              
        add (16|M0)              acc0.0<1>:f   r27.0<1;1,0>:f    acc0.0<1;1,0>:f  {$7.dst}
        add (16|M0)              r59.0<1>:f    r39.0<1;1,0>:f    acc0.0<1;1,0>:f  {$8.dst}
// send: store residual[c].
        send.ugm (16|M0)         null     r33     r59:2   0x0            0x08000584           {A@1,$12} // wr:4+2, rd:0; store.ugm.d32.a64
// Shift the history of this channel one row up (loop).
(~f0.1) goto (16|M0)                         L2688                  L2688                
L2144:
(W)     mov (1|M0)               r6.7<1>:d     r5.2<0;1,0>:d                   
(W)     mov (1|M0)               r66.1<1>:d    r5.3<0;1,0>:d                   
(W)     mov (1|M0)               r66.2<1>:d    1:w                              
(W)     mov (1|M0)               r66.3<1>:d    0:w                              
L2208:
(W)     mul (1|M0)               acc0.0<1>:d   r66.2<0;1,0>:d    r5.12<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r2.0<1>:d     r66.2<0;1,0>:d    r5.6<0;1,0>:d   
(W)     add (1|M0)               r66.4<1>:d    r66.2<0;1,0>:d    1:w              
        add (16|M0)              r8.0<1>:d     r2.0<0;1,0>:d     r64.0<1;1,0>:d   {Compacted,I@2}
        shl (16|M0)              r10.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r12.0<1>:ud   r10.0<1;1,0>:ud   r6.7<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r11.0<1;1,0>:ud   r6.7<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r15.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r66.1<0>:ud      {I@2}
        mov (8|M8)               r19.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r15.0<2>:d    r12.0<1;1,0>:d                  
        add3 (8|M8)              r17.1<2>:ud   r19.0<1;0>:ud     r9.0<1;0>:ud      r66.1<0>:ud      {I@2}
        mov (8|M8)               r17.0<2>:d    r13.0<1;1,0>:d                  
(W)     mul (1|M0)               acc0.0<1>:d   r66.3<0;1,0>:d    r5.12<0;1,0>:uw 
// send: load history[r + 1][c].
        send.ugm (16|M0)         r20      r15     null:0  0x0            0x08200580           {A@2,$14} // wr:4+0, rd:2; load.ugm.d32.a64
(W)     mach (1|M0)              r22.0<1>:d    r66.3<0;1,0>:d    r5.6<0;1,0>:d   
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r66.4<0;1,0>:ud   r66.0<0;1,0>:ud 
        add (16|M0)              r24.0<1>:d    r22.0<0;1,0>:d    r64.0<1;1,0>:d   {Compacted,I@2}
        shl (16|M0)              r26.0<1>:d    r24.0<1;1,0>:d    2:w               {Compacted,I@1}
        addc (8|M0)              r28.0<1>:ud   r26.0<1;1,0>:ud   r6.7<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r24.0<1>:ud   r24.0<1;1,0>:ud   30:w              
        mov (8|M0)               r30.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r29.0<1>:ud   r27.0<1;1,0>:ud   r6.7<0;1,0>:ud   {AccWrEn}
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M0)              r31.1<2>:ud   r30.0<1;0>:ud     r24.0<1;0>:ud     r66.1<0>:ud      {I@2}
        mov (8|M8)               r35.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$12.src}
        mov (8|M0)               r31.0<2>:d    r28.0<1;1,0>:d                  
        add3 (8|M8)              r33.1<2>:ud   r35.0<1;0>:ud     r25.0<1;0>:ud     r66.1<0>:ud      {I@2}
        mov (8|M8)               r33.0<2>:d    r29.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,$14.dst}
// send: store history[r][c].
        send.ugm (16|M0)         null     r31     r20:2   0x0            0x08000584           {A@1,$13} // wr:4+2, rd:0; store.ugm.d32.a64
(~f0.0) goto (16|M0)                         L2688                  L2688                
L2640:
(W)     mov (1|M0)               r66.3<1>:d    r66.2<0;1,0>:d                  
(W)     mov (1|M0)               r66.2<1>:d    r66.4<0;1,0>:d                  
(W)     jmpi                                 L2208                                
L2688:
        join (16|M0)                         L2880                                
L2704:
(W)     add (1|M0)               r2.0<1>:d     r66.0<0;1,0>:d    -1:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@1}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.6<0;1,0>:d    {Compacted}
        add (16|M0)              r8.0<1>:d     r3.0<0;1,0>:d     r64.0<1;1,0>:d   {Compacted,I@1}
        shl (16|M0)              r10.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r12.0<1>:ud   r10.0<1;1,0>:ud   r5.2<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r11.0<1;1,0>:ud   r5.2<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r15.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r5.3<0>:ud       {I@2}
        mov (8|M8)               r19.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r15.0<2>:d    r12.0<1;1,0>:d                  
        add3 (8|M8)              r17.1<2>:ud   r19.0<1;0>:ud     r9.0<1;0>:ud      r5.3<0>:ud       {I@2}
        mov (8|M8)               r17.0<2>:d    r13.0<1;1,0>:d                  
// send: store this input as the newest history row.
        send.ugm (16|M0)         null     r15     r69:2   0x0            0x08000584           {A@1,$15} // wr:4+2, rd:0; store.ugm.d32.a64
L2880:
        join (16|M0)                         L2896                                
L2896:
(W)     mov (8|M0)               r127.0<1>:f   r61.0<1;1,0>:f                   {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L2920:
(W)     mov (16|M0)              null<1>:ud    0xA1ED5096:ud                             
(W)     mov (16|M0)              null<1>:ud    0x899E3FE9:ud                             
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
