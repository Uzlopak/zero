// hc_low(low, rows, rank, scale): low[i] *= scale, then values below rank through SiLU, in place: the
// hyper-connection down epilogue after a plain dense product (the MTP block's Q5_K matrices). SIMD8; one value
// per item, groups of 128. Baseline hc_low.cl.
// Registers: r4 the arguments (low r4.4-5, rows r4.6, rank r4.7), r5.0 scale, r1 the local ids, r6 i.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x20:ud              {I@2}
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mad (1|M0)               r127.2<1>:ud  r127.2<0;0>:ud    r127.0<0;0>:uw    0x60:uw              {I@1}
(W)     mov (8|M0)               r4.0<1>:ud    r1.0<1;1,0>:ud                  
// The per-thread local ids and the arguments (indirect data, oword block reads).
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
// i = group * 128 + local id; items past rows leave.
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     7:w               {Compacted,A@1}
        add3 (8|M0)              r6.0<1>:d     r3.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@1}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r6.0<1;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L1000                  L1000                
L360:
// Address low + i * 4; flag i < rank.
        shl (8|M0)               r7.0<1>:d     r6.0<1;1,0>:d     2:w               {Compacted}
        shr (8|M0)               r10.0<1>:ud   r6.0<1;1,0>:ud    30:w              
        addc (8|M0)              r8.0<1>:ud    r7.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r6.0<1;1,0>:ud    r4.7<0;1,0>:ud  
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r13.1<2>:ud   r12.0<1;0>:ud     r10.0<1;0>:ud     r4.5<0>:ud       {I@1}
        mov (8|M0)               r13.0<2>:d    r8.0<1;1,0>:d                   
// load.ugm.d32: low[i].
        send.ugm (8|M0)          r9       r13     null:0  0x0            0x04100580           {A@1,$3} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$3.dst}
// v = low[i] * scale; at or past rank v is stored as is.
        mul (8|M0)               r11.0<1>:f    r9.0<1;1,0>:f     r5.0<0;1,0>:f    {Compacted,$2.dst}
(~f1.1) goto (8|M0)                          L960                  L960                
L496:
// SiLU v / (1 + exp(-v)): exp as exp2 of an integer and a fraction part, clamped at +-105, then the IEEE
// division sequence (operands scaled into range, reciprocal, multiply, special cases).
        mul (8|M0)               acc0.0<1>:f   r11.0<1;1,0>:f    -1.442695e+00:f               {F@1}
(W)     mov (1|M0)               r4.3<1>:f     0xBF317200:f                              
        rndz (8|M0)              r18.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
(W)     mov (1|M0)               r5.1<1>:f     0xB5BFBE8E:f                              
        mad (8|M0)               acc0.0<1>:f   -r11.0<1;0>:f     r18.0<1;0>:f      r4.3<0>:f        {Compacted,F@2}
        math.exp (8|M0)          r17.0<1>:f    r18.0<1;1,0>:f                   {$4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r18.0<1;0>:f      r5.1<0>:f        {Compacted,F@2}
        cmp (8|M0)    (gt)f1.0   null<1>:f     r11.0<1;1,0>:f    105.0:f              
        mul (8|M0)               r16.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        cmp (8|M0)    (lt)f0.1   null<1>:f     r11.0<1;1,0>:f    -105.0:f              
        math.exp (8|M0)          r19.0<1>:f    r16.0<1;1,0>:f                   {@2,$5}
        sync.nop                             null                             {Compacted,$5.dst}
        mul (8|M0)               acc0.0<1>:f   r17.0<1;1,0>:f    r19.0<1;1,0>:f   {Compacted,$4.dst}
(W)     mov (1|M0)               r3.5<1>:f     0x4F800000:f                               {Compacted}
        add (8|M0)               r17.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
(f1.0)  mov (8|M0)               r17.0<1>:f    1.0:f                              
(W)     mov (1|M0)               r3.12<1>:uw   0x1:uw                             
(~f0.1) sel (8|M0)               r21.0<1>:f    r17.0<1;1,0>:f    inf:f               {F@1}
        and (8|M0)    (eq)f1.1   r22.0<1>:d    r21.0<1;1,0>:d    2139095040:d               {F@1}
        cmp (8|M0)    (ge)f0.0   null<1>:ud    r22.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f1.1)  sel (8|M0)               r23.0<1>:f    r3.5<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r22.0<1;1,0>:d    0:w              
(f0.0)  mov (8|M0)               r23.0<1>:f    0x2F800000:f                              
        and (8|M0)    (eq)f0.0   null<1>:d     r21.0<1;1,0>:d    8388607:d               {F@1}
(f1.0)  sel (8|M0)               r3.2<1>:uw    r3.12<0;1,0>:uw   0x0:uw             
        mul (8|M0)               r24.0<1>:f    r21.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted}
(f0.0)  sel (8|M0)               r5.4<1>:uw    r3.12<0;1,0>:uw   0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r24.0<1>:f    r24.0<1;1,0>:f                   {$6}
        or (8|M0)     (ne)f1.0   null<1>:uw    r3.2<1;1,0>:uw    r5.4<1;1,0>:uw   {I@1}
        mul (8|M0)               acc0.0<1>:f   r24.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted,$6.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r23.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f0.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     r11.0<1;1,0>:f    r21.0<1;1,0>:f   {I@1}
(~f0.1) sel (8|M0)               r11.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
L960:
        join (8|M0)                          L1000                                
L976:
        sync.nop                             null                             {Compacted,F@1}
// store.ugm.d32: low[i] = the result.
        send.ugm (8|M0)          null     r13     r11:1   0x0            0x04000584           {$7} // wr:2+1, rd:0; store.ugm.d32.a64
L1000:
        join (8|M0)                          L1016                                
L1016:
// End of thread; padding follows.
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted,$2.src}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L1040:
(W)     mov (16|M0)              null<1>:ud    0xD41F80D9:ud                             
(W)     mov (16|M0)              null<1>:ud    0x28F1C849:ud                             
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
        illegal                
