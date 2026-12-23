// ple_accept running-address: the shipped kernel with running addresses.
// ple_accept(normed, history, step, channels, taps, dilation): commits the first step.tokens = n tokens of a
// ple_conv_batch run to the engram history [(taps - 1) * dilation rows][channels]: row r takes row r + n of the
// history followed by the inputs (normed: [token][channels]); r + n > r, so reading ahead in place sees rows not
// yet rewritten. Source of truth (bootstrapped from ../ple_accept.cl). SIMD8, the native width; one work-item
// per channel; stateless 64-bit addressing.
// Arguments (inferred from use): normed r4.4-5, history r4.6-7, step r5.0-1, channels r5.2, taps r5.3,
// dilation r5.4. Per lane: c r6; rows = (taps - 1) * dilation r8; n = step[1] r11; r r3.4; at = r + n r3.5.
L0:
// Prologue (compiler boilerplate): the per-thread payload and the arguments, by oword block reads.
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
// c = group id * 128 + local id (r6); lanes with c >= channels leave.
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     7:w               {Compacted,A@1}
        add3 (8|M0)              r6.0<1>:d     r3.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@1}
        sync.nop                             null                             {Compacted,$2.dst}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r6.0<1;1,0>:ud    r5.2<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L1240                  L1240                
L368:
// rows = (taps - 1) * dilation (r8); step + 4 (64-bit, r10) for n.
(W)     add (1|M0)               r3.1<1>:d     r5.3<0;1,0>:d     -1:w              
(W)     mul (1|M0)               acc0.0<1>:d   r3.1<0;1,0>:d     r5.8<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r8.0<1>:d     r3.1<0;1,0>:d     r5.4<0;1,0>:d   
(W)     addc (1|M0)              r7.0<1>:ud    r5.0<0;1,0>:ud    0x4:ud              {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r8.0<0;1,0>:d     0:w               {I@2}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r10.1<2>:ud   r9.0<0;1,0>:ud    r5.1<0;1,0>:ud   {I@1}
// load.ugm.d32x1t: n = step[1] (r11), the same for every lane. rows == 0 or n == 0: nothing to commit.
(W)     send.ugm (1|M0)          r11      r10     null:0  0x0            0x02108580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W&~f1.1) cmp (8|M0)  (eq)f1.1   null<1>:d     r11.0<0;1,0>:d    0:w               {$3.dst}
(f1.1)  goto (8|M0)                          L1240                  L1240                
L528:
// history + 4c (r13 low, r15 high) and normed (r3.2-3); r = 0.
        shl (8|M0)               r12.0<1>:d    r6.0<1;1,0>:d     2:w               {Compacted}
        shr (8|M0)               r14.0<1>:ud   r6.0<1;1,0>:ud    30:w              
        addc (8|M0)              r13.0<1>:ud   r12.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     mov (1|M0)               r3.2<1>:d     r4.4<0;1,0>:d                   
(W)     mov (1|M0)               r3.3<1>:d     r4.5<0;1,0>:d                   
(W)     mov (1|M0)               r3.4<1>:d     0:w                              
        add3 (8|M0)              r15.0<1>:ud   acc0.0<1;0>:ud    r14.0<1;0>:ud     r4.7<0>:ud       {I@5}
L624:
(W)     shl (1|M0) r9.1<1>:ud r5.2<0;1,0>:ud 2:w {A@1}
(W)     add (1|M0) r3.5<1>:d r3.4<0;1,0>:d r11.0<0;1,0>:d {A@1}
// Row loop: at = r + n; at < rows reads the history row at, else input row at - rows.
(W)     add (1|M0)               r3.5<1>:d     r3.4<0;1,0>:d     r11.0<0;1,0>:d   {I@2}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r3.5<0;1,0>:ud    r8.0<0;1,0>:ud   {I@1}
(f0.1)  goto (8|M0)                          L832                  L832                
L672:
// at >= rows: the source is normed + ((at - rows) * channels + c) * 4 (r21 low, r22 high).
(W)     add3 (1|M0)              r3.6<1>:d     r3.4<0;0>:d       r11.0<0;0>:d      -r8.0<0>:d      
(W)     mul (1|M0)               acc0.0<1>:ud  r3.6<0;1,0>:ud    r5.4<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r17.0<1>:ud   r3.6<0;1,0>:ud    r5.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r16.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r18.0<1>:ud   r16.0<0;1,0>:ud   r6.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        add (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud  r17.0<0;1,0>:ud 
        shl (8|M0)               r19.0<1>:d    r18.0<1;1,0>:d    2:w               {Compacted,I@2}
        shr (8|M0)               r18.0<1>:ud   r18.0<1;1,0>:ud   30:w              
        shl (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    2:w               {Compacted,I@3}
        addc (8|M0)              r21.0<1>:ud   r19.0<1;1,0>:ud   r3.2<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        or (8|M0)                r20.0<1>:d    r20.0<1;1,0>:d    r18.0<1;1,0>:d   {Compacted,I@2}
        add3 (8|M0)              r22.0<1>:ud   acc0.0<1;0>:ud    r20.0<1;0>:ud     r3.3<0>:ud       {I@1}
        goto (8|M0)                          L832                  L960                
L832:
        join (8|M0)                          L960                                
L848:
// at < rows: the source is history + (at * channels + c) * 4 (r21 low, r22 high).
(W)     mul (1|M0)               acc0.0<1>:ud  r3.5<0;1,0>:ud    r5.4<0;1,0>:uw  
(W)     mach (1|M0)              r24.0<1>:ud   r3.5<0;1,0>:ud    r5.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r23.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.5<1>:d     r24.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shl (1|M0)               r3.7<1>:d     r23.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r4.3<1>:ud    r23.0<0;1,0>:ud   30:w              
        addc (8|M0)              r21.0<1>:ud   r13.0<1;1,0>:ud   r3.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r5.6<1>:d     r5.5<0;1,0>:d     r4.3<0;1,0>:d    {I@2}
        add3 (8|M0)              r22.0<1>:ud   acc0.0<1;0>:ud    r15.0<1;0>:ud     r5.6<0>:ud       {I@1}
L960:
        join (8|M0)                          L1240                                
L976:
LMove:
        mov (8|M0) r25.0<2>:d r21.0<1;1,0>:d {A@1}
        mov (8|M0) r25.1<2>:d r22.0<1;1,0>:d {A@1}
        mov (8|M0) r32.0<2>:d r13.0<1;1,0>:d {$4.src}
        mov (8|M0) r32.1<2>:d r15.0<1;1,0>:d {A@1}
        send.ugm (8|M0)          r27      r25     null:0  0x0            0x04100580           {A@1,$5} // load.ugm.d32.a64
(W)     add (1|M0) r3.4<1>:d r3.4<0;1,0>:d 1:w
(W)     add (1|M0) r3.5<1>:d r3.5<0;1,0>:d 1:w
        addc (8|M0) r13.0<1>:ud r13.0<1;1,0>:ud r9.1<0;1,0>:ud {AccWrEn,A@1}
        add (8|M0) r15.0<1>:ud acc0.0<1;1,0>:ud r15.0<1;1,0>:ud {A@1}
        addc (8|M0) r21.0<1>:ud r21.0<1;1,0>:ud r9.1<0;1,0>:ud {AccWrEn,A@1}
        add (8|M0) r22.0<1>:ud acc0.0<1;1,0>:ud r22.0<1;1,0>:ud {A@1}
        sync.nop null {$5.dst}
        send.ugm (8|M0)          null     r32     r27:1   0x0            0x04000584           {A@1,$4} // store.ugm.d32.a64
(W)     cmp (8|M0) (ge)f0.0 null<1>:ud r3.4<0;1,0>:ud r8.0<0;1,0>:ud {A@1}
(W)     sync.nop null {A@1}
(W&f0.0) jmpi L1240
(W)     cmp (8|M0) (eq)f0.0 null<1>:ud r3.5<0;1,0>:ud r8.0<0;1,0>:ud {A@1}
(W)     sync.nop null {A@1}
(W&~f0.0) jmpi LMove
(W)     sync.nop null {$5.src}
(W)     jmpi L624
// Exit: the thread ends.
L1240:
        join (8|M0)                          L1256                                
L1256:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L1280:
(W)     mov (16|M0)              null<1>:ud    0xFE58AB41:ud                             
(W)     mov (16|M0)              null<1>:ud    0x7675865A:ud                             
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
