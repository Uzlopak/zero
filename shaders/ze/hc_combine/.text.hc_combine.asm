// hc_combine: residual[s][i] += block[i] * 2*sigmoid(inject[s]); one item per residual value.
// Source of truth (bootstrapped from ../hc_combine.cl). SIMD16 on SIMD8 hardware, stateless 64-bit addressing.
// Registers: r4.4:q = residual, r4.6:q = block, r5.0:q = inject, r5.2 = width,
//            r6 = flat index at = s*width + i, r34 = s.
L0:
// Prologue: block reads from the indirect payload: r1 = local ids (uw per lane),
// r4..r5 = arguments (cross-thread data), r5 or r3 = work-group sizes; r2 = copy of r0 (r2.1 = group id).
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
// at = group*128 + local id.
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r5.2<0;1,0>:d     0:w               {Compacted,A@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     7:w               {Compacted,I@3}
        add3 (16|M0)             r6.0<1>:d     r3.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@1}
(f0.0)  goto (16|M0)                         L744                  L744                
// s = at / width: integer division through a float reciprocal with the rounding mode in cr0
// switched around it, then one correction step. width = 0 gives -1.
L360:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.3<1>:f     r5.2<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r3.4<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r5.3<1>:f     r4.3<0;1,0>:f                    {@2,$3}
        mov (16|M0)              r8.0<1>:f     r6.0<1;1,0>:ud                   {Compacted,I@3}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mad (1|M0)               r3.3<1>:f     r5.3<0;0>:f       r3.4<0;0>:f       r5.3<0>:f        {F@2}
(W)     mov (1|M0)               r3.1<1>:ud    r4.3<0;1,0>:f                   
        mov (16|M0)              r12.0<1>:ud   r8.0<1;1,0>:f                    {F@2}
        mul (16|M0)              r10.0<1>:f    r8.0<1;1,0>:f     r3.3<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r3.2<1>:d     r5.2<0;1,0>:d     -r3.1<0;1,0>:d   {I@2}
        add (16|M0)              r12.0<1>:d    r6.0<1;1,0>:d     -r12.0<1;1,0>:d  {Compacted,I@2}
        mov (16|M0)              r14.0<1>:ud   r10.0<1;1,0>:f                   {F@1}
(W)     mov (1|M0)               r5.4<1>:f     r3.2<0;1,0>:ud                   {I@3}
        mov (16|M0)              r16.0<1>:f    r12.0<1;1,0>:ud                  {Compacted,I@2}
        mov (16|M0)              r22.0<1>:f    r14.0<1;1,0>:ud                  {Compacted,I@1}
        mad (16|M0)              acc0.0<1>:f   r8.0<1;0>:f       r22.0<1;0>:f      -r4.3<0>:f       {Compacted,F@1}
        mad (16|M0)              acc2.0<1>:f   r16.0<1;0>:f      r22.0<1;0>:f      -r5.4<0>:f       {Compacted}
        add (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mul (16|M0)              r26.0<1>:f    r3.3<0;1,0>:f     acc0.0<1;1,0>:f 
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        mov (16|M0)              r28.0<1>:ud   r26.0<1;1,0>:f                   {A@1}
        add (16|M0)              r30.0<1>:d    r28.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r30.0<1;1,0>:d    r5.4<0;1,0>:uw   {Compacted,I@1}
        mach (8|M0)              r30.0<1>:d    r30.0<1;1,0>:d    r5.2<0;1,0>:d    {Compacted}
(W)     mul (8|M8)               acc0.0<1>:d   r31.0<1;1,0>:d    r5.4<0;1,0>:uw  
        mach (8|M8)              r31.0<1>:d    r31.0<1;1,0>:d    r5.2<0;1,0>:d    {Compacted}
        add (16|M0)              r30.0<1>:d    r6.0<1;1,0>:d     -r30.0<1;1,0>:d  {Compacted,I@1}
        cmp (16|M0)   (ge)f1.0   r32.0<1>:ud   r30.0<1;1,0>:ud   r5.2<0;1,0>:ud   {I@1}
        add3 (16|M0)             r34.0<1>:d    r28.0<1;0>:d      r14.0<1;0>:d      -r32.0<1>:d      {I@1}
        goto (16|M0)                         L744                  L776                
L744:
        join (16|M0)                         L776                                
L760:
        mov (16|M0)              r34.0<1>:d    -1:w                              
L776:
        join (16|M0)                         L792                                
L792:
// i = at - s*width; build the three addresses.
(W)     mul (8|M0)               acc0.0<1>:d   r34.0<1;1,0>:d    r5.4<0;1,0>:uw   {Compacted,I@2}
        mach (8|M0)              r42.0<1>:d    r34.0<1;1,0>:d    r5.2<0;1,0>:d    {Compacted}
(W)     mul (8|M8)               acc0.0<1>:d   r35.0<1;1,0>:d    r5.4<0;1,0>:uw  
        mach (8|M8)              r43.0<1>:d    r35.0<1;1,0>:d    r5.2<0;1,0>:d    {Compacted}
        shl (16|M0)              r50.0<1>:d    r34.0<1;1,0>:d    2:w               {Compacted}
        add (16|M0)              r42.0<1>:d    r6.0<1;1,0>:d     -r42.0<1;1,0>:d  {Compacted,I@2}
        shl (16|M0)              r36.0<1>:d    r42.0<1;1,0>:d    2:w               {Compacted,I@1}
        addc (8|M0)              r38.0<1>:ud   r36.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r54.0<1>:ud   r34.0<1;1,0>:ud   30:w              
        mov (8|M0)               r44.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r39.0<1>:ud   r37.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn}
        shl (16|M0)              r64.0<1>:d    r6.0<1;1,0>:d     2:w               {Compacted}
        mov (8|M8)               r45.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r52.0<1>:ud   r50.0<1;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,Compacted}
        shr (16|M0)              r66.0<1>:ud   r6.0<1;1,0>:ud    30:w              
        mov (8|M0)               r56.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r53.0<1>:ud   r51.0<1;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r58.1<2>:ud   r56.0<1;0>:ud     r54.0<1;0>:ud     r5.1<0>:ud       {I@2}
        mov (8|M8)               r57.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r58.0<2>:d    r52.0<1;1,0>:d                  
        add3 (8|M8)              r60.1<2>:ud   r57.0<1;0>:ud     r55.0<1;0>:ud     r5.1<0>:ud       {I@2}
        mov (8|M8)               r60.0<2>:d    r53.0<1;1,0>:d                  
        addc (8|M0)              r68.0<1>:ud   r64.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted}
// send: load inject[s].
        send.ugm (16|M0)         r62      r58     null:0  0x0            0x08200580           {A@2,$4} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r70.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r69.0<1>:ud   r65.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r42.0<1>:ud   r42.0<1;1,0>:ud   30:w              
        mov (8|M8)               r71.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r72.1<2>:ud   r70.0<1;0>:ud     r66.0<1;0>:ud     r4.5<0>:ud       {I@4}
        add3 (8|M0)              r46.1<2>:ud   r44.0<1;0>:ud     r42.0<1;0>:ud     r4.7<0>:ud       {I@3}
        add3 (8|M8)              r48.1<2>:ud   r45.0<1;0>:ud     r43.0<1;0>:ud     r4.7<0>:ud      
        add3 (8|M8)              r74.1<2>:ud   r71.0<1;0>:ud     r67.0<1;0>:ud     r4.5<0>:ud       {I@4}
        mov (8|M0)               r72.0<2>:d    r68.0<1;1,0>:d                  
        mov (8|M0)               r46.0<2>:d    r38.0<1;1,0>:d                  
        mov (8|M8)               r48.0<2>:d    r39.0<1;1,0>:d                  
        mov (8|M8)               r74.0<2>:d    r69.0<1;1,0>:d                  
// send: load block[i].
        send.ugm (16|M0)         r40      r46     null:0  0x0            0x08200580           {A@2,$5} // wr:4+0, rd:2; load.ugm.d32.a64
// send: load residual[s][i].
        send.ugm (16|M0)         r76      r72     null:0  0x0            0x08200580           {A@1,$6} // wr:4+0, rd:2; load.ugm.d32.a64
(W)     mov (1|M0)               r5.5<1>:f     0xBF317200:f                              
(W)     mov (1|M0)               r5.6<1>:f     0xB5BFBE8E:f                              
(W)     mov (1|M0)               r3.12<1>:hf   0x1:hf                             
(W)     mov (1|M0)               r3.5<1>:f     0x4F800000:f                               {Compacted}
(W)     mov (1|M0)               r3.7<1>:f     2.0:f                               {Compacted}
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
// r102 = 2 / (1 + exp(-inject)), clamped to 2 and 0 outside +-105.
        mul (16|M0)              acc0.0<1>:f   r62.0<1;1,0>:f    -1.442695e+00:f               {$4.dst}
        rndz (16|M0)             r82.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        mad (16|M0)              acc0.0<1>:f   -r62.0<1;0>:f     r82.0<1;0>:f      r5.5<0>:f        {Compacted,F@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r82.0<1;0>:f      r5.6<0>:f        {Compacted}
        mul (16|M0)              r80.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        math.exp (16|M0)         r86.0<1>:f    r82.0<1;1,0>:f                   {$7}
        math.exp (16|M0)         r88.0<1>:f    r80.0<1;1,0>:f                   {@1,$8}
        sync.nop                             null                             {Compacted,$8.dst}
        mul (16|M0)              acc0.0<1>:f   r86.0<1;1,0>:f    r88.0<1;1,0>:f   {Compacted,$7.dst}
        add (16|M0)              r90.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
        and (16|M0)   (eq)f0.0   r92.0<1>:d    r90.0<1;1,0>:d    2139095040:d               {F@1}
        and (16|M0)   (eq)f1.1   null<1>:d     r90.0<1;1,0>:d    8388607:d              
        cmp (16|M0)   (eq)f1.0   null<1>:d     r92.0<1;1,0>:d    0:w               {I@2}
        cmp (16|M0)   (ge)f0.1   null<1>:d     r92.0<1;1,0>:ud   0x64000000:ud             
(f1.1)  sel (16|M0)              acc0.0<1>:uw  r3.12<0;1,0>:uw   0x0:uw             
(f1.0)  sel (16|M0)              acc2.0<1>:uw  r3.12<0;1,0>:uw   0x0:uw             
(f0.0)  sel (16|M0)              r94.0<1>:f    r3.5<0;1,0>:f     1.0:f               {Compacted}
(f0.1)  mov (16|M0)              r94.0<1>:f    0x2F800000:f                               {Compacted}
        or (16|M0)    (ne)f1.0   null<1>:uw    acc2.0<1;1,0>:uw  acc0.0<1;1,0>:uw
        mul (16|M0)              r96.0<1>:f    r90.0<1;1,0>:f    r94.0<1;1,0>:f   {Compacted,F@1}
        math.inv (16|M0)         r96.0<1>:f    r96.0<1;1,0>:f                   {@1,$9}
(W)     not (1|M0)               f0.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        cmp (16|M0)   (lt)f1.1   null<1>:f     r62.0<1;1,0>:f    -105.0:f               {A@4}
        sync.nop                             null                             {Compacted,$9.dst}
        mul (16|M0)              acc0.0<1>:f   r96.0<1;1,0>:f    2.0:f               {Compacted,I@2}
        cmp (16|M0)   (gt)f1.0   null<1>:f     r62.0<1;1,0>:f    105.0:f               {I@1}
(f0.1)  cmp (16|M0)   (eq)f0.1   null<1>:f     r3.7<0;1,0>:f     r90.0<1;1,0>:f  
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r94.0<1;1,0>:f   {Compacted}
(~f0.1) sel (16|M0)              r102.0<1>:f   acc0.0<1;1,0>:f   1.0:f              
(f1.0)  mov (16|M0)              r102.0<1>:f   2.0:f                               {Compacted}
(f1.1)  mov (16|M0)              r102.0<1>:f   0.0:f                               {Compacted}
        sync.allwr                           ($5,$6)                
// residual + block * gain.
        mad (16|M0)              r100.0<1>:f   r76.0<1;0>:f      r102.0<1;0>:f     r40.0<1>:f       {Compacted,F@1}
// send: store residual[s][i].
        send.ugm (16|M0)         null     r72     r100:2  0x0            0x08000584           {A@1,$10} // wr:4+2, rd:0; store.ugm.d32.a64
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT} // wr:1+0, rd:0; end of thread
L1776:
(W)     mov (16|M0)              null<1>:ud    0xA7F8284D:ud                             
(W)     mov (16|M0)              null<1>:ud    0x38B703D0:ud                             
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
