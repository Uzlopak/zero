// hc_silu: low[i] = v/(1+exp(-v)) for i < rank, v otherwise, with v = low[i]*scale; i < rows.
// Source of truth (bootstrapped from ../hc_silu.cl). SIMD16 on SIMD8 hardware, stateless 64-bit addressing.
// Registers: r4.4:q = low, r4.6 = rank, r4.7 = rows, r5.0 = scale, r6 = global index i,
//            r16..r19 = address of low[i], r22 = v.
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
        sync.nop                             null                             {Compacted,$1.dst}
// i = group*64 + local id; lanes with i >= rows do nothing.
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     6:w               {Compacted,A@1}
        add3 (16|M0)             r6.0<1>:d     r3.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@1}
        cmp (16|M0)   (lt)f0.0   null<1>:d     r6.0<1;1,0>:ud    r4.7<0;1,0>:ud   {I@1}
(~f0.0) goto (16|M0)                         L1032                  L1032                
L360:
        shl (16|M0)              r8.0<1>:d     r6.0<1;1,0>:d     2:w               {Compacted}
        addc (8|M0)              r12.0<1>:ud   r8.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r10.0<1>:ud   r6.0<1;1,0>:ud    30:w              
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r9.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r16.1<2>:ud   r14.0<1;0>:ud     r10.0<1;0>:ud     r4.5<0>:ud       {I@2}
        mov (8|M8)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r16.0<2>:d    r12.0<1;1,0>:d                  
        add3 (8|M8)              r18.1<2>:ud   r15.0<1;0>:ud     r11.0<1;0>:ud     r4.5<0>:ud       {I@2}
        mov (8|M8)               r18.0<2>:d    r13.0<1;1,0>:d                  
        cmp (16|M0)   (lt)f1.1   null<1>:d     r6.0<1;1,0>:ud    r4.6<0;1,0>:ud  
// send: load low[i].
        send.ugm (16|M0)         r20      r16     null:0  0x0            0x08200580           {A@2,$3} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$3.dst}
        mul (16|M0)              r22.0<1>:f    r20.0<1;1,0>:f    r5.0<0;1,0>:f    {Compacted,$2.dst}
(~f1.1) goto (16|M0)                         L992                  L992                
// SiLU on lanes with i < rank: exp(-v) as two math.exp (split argument), then v / (1 + e)
// through a scaled math.inv, with guards for infinite and very large denominators.
L552:
        mul (16|M0)              acc0.0<1>:f   r22.0<1;1,0>:f    -1.442695e+00:f               {F@1}
(W)     mov (1|M0)               r4.3<1>:ud    0xBF317200:ud                             
        rndz (16|M0)             r26.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
(W)     mov (1|M0)               r5.1<1>:f     0xB5BFBE8E:f                              
        mad (16|M0)              acc0.0<1>:f   -r22.0<1;0>:f     r26.0<1;0>:f      r4.3<0>:f        {Compacted,A@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r26.0<1;0>:f      r5.1<0>:f        {Compacted,F@2}
        mul (16|M0)              r30.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        math.exp (16|M0)         r32.0<1>:f    r26.0<1;1,0>:f                   {$4}
        cmp (16|M0)   (gt)f1.0   null<1>:f     r22.0<1;1,0>:f    105.0:f              
        math.exp (16|M0)         r34.0<1>:f    r30.0<1;1,0>:f                   {@2,$5}
        cmp (16|M0)   (lt)f0.1   null<1>:f     r22.0<1;1,0>:f    -105.0:f              
        sync.nop                             null                             {Compacted,$5.dst}
        mul (16|M0)              acc0.0<1>:f   r32.0<1;1,0>:f    r34.0<1;1,0>:f   {Compacted,$4.dst}
        add (16|M0)              r32.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
(f1.0)  mov (16|M0)              r32.0<1>:f    1.0:f                               {Compacted}
(~f0.1) sel (16|M0)              r36.0<1>:f    r32.0<1;1,0>:f    inf:f               {F@1}
        and (16|M0)   (eq)f1.1   r38.0<1>:d    r36.0<1;1,0>:d    2139095040:d               {F@1}
(W)     mov (1|M0)               r3.1<1>:f     0x4F800000:f                               {Compacted}
(W)     mov (1|M0)               r3.4<1>:uw    0x1:uw                             
        cmp (16|M0)   (ge)f0.0   null<1>:d     r38.0<1;1,0>:ud   0x64000000:ud              {I@2}
(f1.1)  sel (16|M0)              r40.0<1>:f    r3.1<0;1,0>:f     1.0:f               {Compacted,F@1}
        cmp (16|M0)   (eq)f1.0   null<1>:d     r38.0<1;1,0>:d    0:w              
(f0.0)  mov (16|M0)              r40.0<1>:f    0x2F800000:f                               {Compacted}
        and (16|M0)   (eq)f0.0   null<1>:d     r36.0<1;1,0>:d    8388607:d               {F@1}
(f1.0)  sel (16|M0)              acc0.0<1>:uw  r3.4<0;1,0>:uw    0x0:uw              {I@4}
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r3.4<0;1,0>:uw    0x0:uw             
        or (16|M0)    (ne)f1.0   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
        mul (16|M0)              r42.0<1>:f    r36.0<1;1,0>:f    r40.0<1;1,0>:f   {Compacted}
        math.inv (16|M0)         r42.0<1>:f    r42.0<1;1,0>:f                   {@1,$6}
(W)     not (1|M0)               f0.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        sync.nop                             null                             {Compacted,$6.dst}
        mul (16|M0)              acc0.0<1>:f   r42.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,A@2}
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r40.0<1;1,0>:f   {Compacted}
(f0.1)  cmp (16|M0)   (eq)f0.1   null<1>:f     r22.0<1;1,0>:f    r36.0<1;1,0>:f   {I@1}
(~f0.1) sel (16|M0)              r22.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
L992:
        join (16|M0)                         L1032                                
L1008:
        sync.nop                             null                             {Compacted,F@1}
// send: store low[i].
        send.ugm (16|M0)         null     r16     r22:2   0x0            0x08000584           {$7} // wr:4+2, rd:0; store.ugm.d32.a64
L1032:
        join (16|M0)                         L1048                                
L1048:
// End of thread.
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted,$2.src}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L1072:
(W)     mov (16|M0)              null<1>:ud    0x105A8065:ud                             
(W)     mov (16|M0)              null<1>:ud    0x723643CB:ud                             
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
