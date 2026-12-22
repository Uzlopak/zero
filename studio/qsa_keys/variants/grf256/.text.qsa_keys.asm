// qsa_keys, GRF mode 256: ocloc compile of the shipped qsa_keys.cl with -cl-intel-256-GRF-per-thread, disassembled; not hand-edited.
L0:
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r255.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x40:ud              {I@2}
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
(W)     send.dc0 (8|M0)          r5       r255    null:0  0x0            0x022843FD           {A@1,$2} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r29.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($0,$2)                
(W)     mov (2|M0)               r2.0<1>:ud    r5.4<1;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r30.0<1>:d    r29.1<0;1,0>:d                   {I@3}
(W)     send.ugm (1|M0)          r32      r2      null:0  0x0            0x02109580           {A@2,$3} // wr:1+0, rd:1; load.ugm.d32x2t.a64
        sync.nop                             null                             {Compacted,$3.dst}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r30.0<0;1,0>:ud   r32.1<0;1,0>:ud  {I@1}
(~f1.0) goto (8|M0)                          L15336                  L15336                
L400:
(W)     shl (1|M0)               r2.1<1>:d     r30.0<0;1,0>:d    7:w               {Compacted}
        mov (8|M0)               r31.0<1>:d    r1.0<1;1,0>:uw                  
(W)     add (1|M0)               r30.3<1>:d    r32.0<0;1,0>:d    r30.0<0;1,0>:d   {Compacted}
(W)     addc (1|M0)              r7.0<1>:ud    r5.4<0;1,0>:ud    0x8:ud              {AccWrEn}
(W)     mov (1|M0)               r30.1<1>:d    r4.2<0;1,0>:d                   
(W)     mov (1|M0)               r30.2<1>:d    r4.3<0;1,0>:d                   
        add (8|M0)               r8.0<1>:d     r2.1<0;1,0>:d     r31.0<1;1,0>:d   {Compacted,I@5}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     shl (1|M0)               r3.2<1>:d     r30.3<0;1,0>:d    7:w               {I@5}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r2.0<1>:d     r32.0<0;0>:d      r30.0<0;0>:d      1:w              
(W)     mov (1|M0)               r30.4<1>:f    r4.4<0;1,0>:f                   
        shl (8|M0)               r9.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@4}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        add (8|M0)               r12.0<1>:d    r3.2<0;1,0>:d     r31.0<1;1,0>:d   {Compacted,I@5}
(W)     shr (1|M0)               r3.0<1>:ud    r2.0<0;1,0>:ud    2:w               {I@4}
(W)     and (1|M0)               r3.1<1>:d     r30.3<0;1,0>:d    3:w              
        addc (8|M0)              r34.0<1>:ud   r9.0<1;1,0>:ud    r30.1<0;1,0>:ud  {AccWrEn,Compacted,I@5}
(W)     mov (1|M0)               r6.4<1>:hf    0.0:hf                             
        shl (8|M0)               r2.0<1>:d     r12.0<1;1,0>:d    2:w               {Compacted,I@4}
(W)     cmp (1|M0)    (gt)f1.1   null<1>:ud    r3.0<0;1,0>:ud    r5.7<0;1,0>:ud   {I@4}
(W)     cmp (1|M0)    (eq)f1.0   null<1>:d     r3.1<0;1,0>:d     3:w               {I@4}
        add3 (8|M0)              r35.0<1>:ud   acc0.0<1;0>:ud    r8.0<1;0>:ud      r30.2<0>:ud     
        mov (8|M0)               r16.0<2>:d    r34.0<1;1,0>:d                   {I@5}
        addc (8|M0)              r36.0<1>:ud   r2.0<1;1,0>:ud    r30.4<0;1,0>:ud  {AccWrEn,Compacted,A@2}
(W)     mov (1|M0)               r6.5<1>:hf    0x5:hf                             
(W)     mov (1|M0)               r30.5<1>:f    r4.5<0;1,0>:f                   
        mov (8|M0)               r16.1<2>:d    r35.0<1;1,0>:d                   {I@3}
(W&f1.1) sel (1|M0)              r7.4<2>:b     r6.4<0;1,0>:w     4:w               {F@3}
        shr (8|M0)               acc2.0<1>:ud  r12.0<1;1,0>:ud   30:w              
(W&f1.0) sel (1|M0)              r7.6<2>:b     r6.5<0;1,0>:w     4:w               {F@2}
(W)     mov (1|M0)               r14.0<2>:f    r7.0<0;1,0>:f                    {Compacted}
        send.ugm (8|M0)          r2       r16     null:0  0x0            0x04100580           {A@4,$4} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     mov (1|M0)               r30.6<1>:d    r7.4<0;1,0>:ub                   {I@3}
        add3 (8|M0)              r37.0<1>:ud   acc0.0<1;0>:ud    acc2.0<1;0>:ud    r30.5<0>:ud      {F@2}
(W)     mov (1|M0)               r30.7<1>:d    r7.6<0;1,0>:ub                   {I@3}
(W)     add (1|M0)               r14.1<2>:ud   r10.0<0;1,0>:ud   r5.5<0;1,0>:ud  
        mov (8|M0)               r8.0<2>:d     r36.0<1;1,0>:d                  
        mov (8|M0)               r8.1<2>:d     r37.0<1;1,0>:d                   {I@4}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r30.6<0;1,0>:d    r30.7<0;1,0>:d   {I@4}
(W)     send.ugm (1|M0)          r33      r14     null:0  0x0            0x02109580           {A@1,$5} // wr:1+0, rd:1; load.ugm.d32x2t.a64
        send.ugm (8|M0)          null     r8      r2:1    0x0            0x04000584           {A@2,$4} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.1)  goto (8|M0)                          L15336                  L15336                
L1000:
(W)     shr (1|M0)               r2.0<1>:ud    r5.6<0;1,0>:ud    1:w               {$4.src}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r5.6<0;1,0>:ud    r31.0<1;1,0>:ud 
(W)     mov (1|M0)               r42.0<1>:f    -0.0:f                               {Compacted}
(W)     mov (1|M0)               r42.1<1>:f    0x7FFFFF:f                              
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r2.0<0;1,0>:ud    r31.0<1;1,0>:ud  {I@2}
        add (8|M0)               r3.0<1>:d     r2.0<0;1,0>:d     r31.0<1;1,0>:d   {Compacted}
        add (8|M0)               r38.0<1>:d    r31.0<1;1,0>:d    -r2.0<0;1,0>:d   {Compacted}
(W)     mov (1|M0)               r57.12<1>:uw  f1.0<0;1,0>:uw                   {Compacted}
(f0.0)  sel (8|M0)               r39.0<1>:d    r3.0<1;1,0>:d     r38.0<1;1,0>:d   {I@2}
(f1.0)  goto (8|M0)                          L1152                  L1152                
L1128:
        mov (8|M0)               r40.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L1152                  L8336                
L1152:
        join (8|M0)                          L8336                                
L1168:
(W)     mov (1|M0)               r6.2<1>:f     r5.6<0;1,0>:ud                  
(f0.0)  sel (8|M0)               r2.0<1>:d     r31.0<1;1,0>:d    r38.0<1;1,0>:d  
(W)     mov (1|M0)               r6.4<1>:f     0x4F800000:f                               {Compacted}
(W)     and (1|M0)    (eq)f0.1   r6.3<1>:d     r6.2<0;1,0>:d     2139095040:d               {F@2}
        mov (8|M0)               r3.0<1>:f     r2.0<1;1,0>:ud                   {Compacted,I@2}
(W)     and (1|M0)               r2.0<1>:d     r6.2<0;1,0>:d     8388607:d               {F@1}
        mul (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -2.0:f               {Compacted}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r2.0<0;1,0>:d     0:w               {I@1}
(W&f0.1) sel (1|M0)              r8.0<1>:f     r6.4<0;1,0>:f     1.0:f              
(W)     cmp (1|M0)    (ge)f0.1   null<1>:ud    r6.3<0;1,0>:ud    0x64000000:ud              {F@1}
(W)     add (1|M0)               r3.0<1>:d     r33.1<0;1,0>:d    -1065350751:d               {$5.dst}
(W&~f1.1) cmp (8|M0)  (eq)f1.1   null<1>:d     r6.3<0;1,0>:d     0:w              
(W&~f0.1) sel (1|M0)             r9.0<1>:f     r8.0<0;1,0>:f     0x2F800000:f              
(W)     mul (1|M0)               r9.1<1>:f     r6.2<0;1,0>:f     r9.0<0;1,0>:f    {F@1}
(W)     not (1|M0)               f1.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.inv (1|M0)          r10.0<1>:f    r9.1<0;1,0>:f                    {$6}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc0.0<1;1,0>:f   r6.2<0;1,0>:f    {I@1}
        mul (8|M0)               acc0.0<1>:f   r10.0<0;1,0>:f    acc0.0<1;1,0>:f  {$6.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r9.0<0;1,0>:f    {Compacted}
(~f1.0) sel (8|M0)               r44.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r44.0<1;1,0>:d    987371264:d               {F@1}
(~f0.1) cmp (8|M0)    (eq)f0.1   null<1>:d     r44.0<1;1,0>:d    969974724:d              
(~f0.1) cmp (8|M0)    (eq)f0.1   null<1>:d     r44.0<1;1,0>:d    998371128:d              
(~f0.1) cmp (8|M0)    (eq)f0.1   null<1>:d     r44.0<1;1,0>:d    992228577:d              
(~f0.1) cmp (8|M0)    (eq)f0.1   null<1>:d     r44.0<1;1,0>:d    1030953463:d              
(f0.1)  cmp (8|M0)    (lt)f0.1   null<1>:ud    r3.0<0;1,0>:ud    0x9A1:uw             
(~f0.1) goto (8|M0)                          L1600                  L1600                
L1568:
        mov (8|M0)               r40.0<1>:f    0x3F7FFFFF:f                              
        goto (8|M0)                          L1600                  L8336                
L1600:
        join (8|M0)                          L8336                                
L1616:
        mov (8|M0)               r41.0<1>:f    (abs)r44.0<1;1,0>:f              {Compacted}
(W)     and (1|M0)               r6.3<1>:d     r33.1<0;1,0>:d    8323072:d              
(W)     add (1|M0)               r2.0<1>:d     r33.1<0;1,0>:d    2139095040:d              
(W)     mov (1|M0)               r32.4<1>:d    r6.0<0;1,0>:d                   
(W)     mov (1|M0)               r32.5<1>:d    r6.1<0;1,0>:d                   
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r41.0<1;1,0>:ud   0x7F7FFFFF:ud              {F@1}
(W)     add (1|M0)               r7.0<1>:d     r6.3<0;1,0>:d     65536:d               {I@5}
(W)     shr (1|M0)               r32.3<1>:ud   r33.1<0;1,0>:ud   23:w              
(W)     and (1|M0)               r32.2<1>:d    r33.1<0;1,0>:d    8388607:d              
(W)     mov (1|M0)               r42.2<1>:d    1065353216:d                              
(W)     mov (1|M0)               r16.0<1>:d    1073725440:d                              
(W)     shr (1|M0)               r8.0<1>:ud    r7.0<0;1,0>:ud    17:w               {I@5}
(W)     add (1|M0)               r3.2<1>:d     r32.3<0;1,0>:d    -127:w               {I@5}
(~f0.1) cmp (8|M0)    (gt)f0.1   null<1>:d     r2.0<0;1,0>:d     -16777218:d              
(W)     addc (1|M0)              r2.0<1>:ud    r32.4<0;1,0>:ud   0x14:ud              {AccWrEn}
(W)     bfn.0xF8 (1|M0)          r3.1<1>:ud    r33.1<0;0>:ud     r42.1<0;0>:ud     r42.2<0>:ud      {I@6} // s0&s1|s2
(W)     mul (1|M0)               r9.0<1>:d     r8.0<0;1,0>:d     12:w               {Compacted,I@5}
(W)     mov (1|M0)               r6.2<1>:f     r3.2<0;1,0>:d                    {I@5}
(W)     bfn.0xE0 (1|M0)          r3.2<1>:ud    r32.2<0;0>:ud     r42.2<0;0>:ud     r16.0<0>:d       {F@1} // (s0|s1)&s2
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r3.0<1>:d     r33.1<0;1,0>:d    1081999360:d              
(W)     addc (1|M0)              r11.0<1>:ud   r2.0<0;1,0>:ud    r9.0<0;1,0>:ud   {AccWrEn,I@4}
(W)     mul (1|M0)               r11.1<1>:f    r6.2<0;1,0>:f     0x3F317000:f              
(W)     add (1|M0)               r6.3<1>:f     r3.1<0;1,0>:f     -r3.2<0;1,0>:f   {I@4}
(W)     add (1|M0)               r2.1<1>:ud    r10.0<0;1,0>:ud   r32.5<0;1,0>:ud  {I@3}
(W)     mul (1|M0)               r3.1<1>:f     r6.2<0;1,0>:f     0x3805FDF4:f              
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r14.0<2>:d    r11.0<0;1,0>:d                   {I@3}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:d     r3.0<0;1,0>:d     2147221505:d              
(W)     add (1|M0)               r14.1<2>:ud   r12.0<0;1,0>:ud   r2.1<0;1,0>:ud   {I@3}
(W)     send.ugm (1|M0)          r13      r14     null:0  0x0            0x0218A580           {A@1,$7} // wr:1+0, rd:1; load.ugm.d32x3t.a64.ca.ca
(W)     mul (1|M0)               r6.4<1>:f     r13.2<0;1,0>:f    r3.2<0;1,0>:f    {$7.dst}
(W)     mul (1|M0)               r7.2<1>:f     r6.3<0;1,0>:f     r13.2<0;1,0>:f   {F@3}
(W)     add (1|M0)               r12.0<1>:f    r3.1<0;1,0>:f     r13.1<0;1,0>:f   {F@3}
(W)     add (1|M0)               r7.0<1>:f     r6.4<0;1,0>:f     -1.0:f               {Compacted,F@3}
(W&~f1.0) sel (1|M0)             r14.1<1>:d    r7.2<0;1,0>:d     0:w               {F@3}
(W)     add (1|M0)               r8.0<1>:f     r7.2<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r7.1<1>:f     r13.0<0;1,0>:f    r7.0<0;1,0>:f    {Compacted}
(W)     mul (1|M0)               r8.1<1>:f     r8.0<0;1,0>:f     0.25:f               {Compacted,F@2}
(W)     mul (1|M0)               r10.1<1>:f    r8.0<0;1,0>:f     r8.0<0;1,0>:f    {Compacted}
(W)     add (1|M0)               r3.2<1>:f     r11.1<0;1,0>:f    r7.1<0;1,0>:f    {F@3}
(W)     add (1|M0)               r2.0<1>:f     -r8.1<0;1,0>:f    0x3EAAAAAB:f               {F@3}
(W)     add (1|M0)               r32.6<1>:f    r3.2<0;1,0>:f     r14.1<0;1,0>:f   {A@1}
(W)     mul (1|M0)               r9.0<1>:f     r8.0<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@2}
(W&f1.0) sel (1|M0)              r2.0<1>:d     r7.2<0;1,0>:d     0:w               {F@1}
(W)     add (1|M0)               r10.0<1>:f    r9.0<0;1,0>:f     -0.5:f               {Compacted}
(W)     mul (1|M0)               r11.0<1>:f    r10.1<0;1,0>:f    r10.0<0;1,0>:f   {Compacted,F@1}
        mul (8|M0)               acc0.0<1>:f   r44.0<1;1,0>:f    4097.0:f              
(W)     add (1|M0)               r14.0<1>:f    r12.0<0;1,0>:f    r11.0<0;1,0>:f   {Compacted,F@2}
        add (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   -r44.0<1;1,0>:f  {Compacted}
(W)     add (1|M0)               r32.7<1>:f    r14.0<0;1,0>:f    r2.0<0;1,0>:f    {Compacted,A@1}
        add (8|M0)               r43.0<1>:f    acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
(W)     add (1|M0)               r8.0<1>:f     r32.6<0;1,0>:f    r32.7<0;1,0>:f   {F@2}
        add (8|M0)               r45.0<1>:f    r44.0<1;1,0>:f    -r43.0<1;1,0>:f  {Compacted,F@2}
(W)     mul (1|M0)               r8.1<1>:f     r8.0<0;1,0>:f     4097.0:f               {F@2}
(W)     add (1|M0)               r9.0<1>:f     r8.0<0;1,0>:f     r8.1<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r33.2<1>:f    r9.0<0;1,0>:f     -r8.1<0;1,0>:f   {F@1}
        mul (8|M0)               r46.0<1>:f    r43.0<1;1,0>:f    r33.2<0;1,0>:f   {Compacted,F@1}
        mov (8|M0)               r3.0<1>:f     (abs)r46.0<1;1,0>:f              {Compacted,F@1}
(~f0.1) cmp (8|M0)    (gt)f0.1   null<1>:ud    r3.0<1;1,0>:ud    0x42819F00:ud              {F@1}
(f0.1)  goto (8|M0)                          L2784                  L2784                
L2440:
        mul (8|M0)               acc0.0<1>:f   r46.0<1;1,0>:f    1.442695e+00:f              
(W)     add (1|M0)               r2.0<1>:f     r32.6<0;1,0>:f    -r33.2<0;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   r45.0<1;1,0>:f    r33.2<0;1,0>:f   {Compacted}
        add (8|M0)               r10.0<1>:f    acc0.0<1;1,0>:f   0x4B400000:f               {Compacted}
(W)     add (1|M0)               r3.0<1>:f     r32.7<0;1,0>:f    r2.0<0;1,0>:f    {Compacted,A@2}
        add (8|M0)               acc0.0<1>:f   r10.0<1;1,0>:f    0xCB400000:f               {Compacted,F@2}
        mul (8|M0)               acc2.0<1>:f   r45.0<1;1,0>:f    r3.0<0;1,0>:f    {Compacted,F@2}
        mul (8|M0)               acc3.0<1>:f   r43.0<1;1,0>:f    r3.0<0;1,0>:f    {Compacted}
        shl (8|M0)               r12.0<1>:d    r10.0<1;1,0>:d    23:w               {Compacted}
        mul (8|M0)               acc4.0<1>:f   acc0.0<1;1,0>:f   0x3F317200:f              
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   0x35BFBE8E:f              
        add (8|M0)               acc2.0<1>:f   r46.0<1;1,0>:f    -acc4.0<1;1,0>:f
        add (8|M0)               acc1.0<1>:f   acc3.0<1;1,0>:f   acc1.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   -acc0.0<1;1,0>:f
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   0x3C07D9FE:f              
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3D2B8392:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3E2AACAC:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3EFFFF34:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   9.999999e-01:f              
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r9.0<1>:f     acc0.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               r40.0<1>:d    r12.0<1;1,0>:d    r9.0<1;1,0>:d    {Compacted,A@1}
        goto (8|M0)                          L2784                  L8336                
L2784:
        join (8|M0)                          L8336                                
L2800:
        add (8|M0)               r3.0<1>:d     r41.0<1;1,0>:d    -2139095040:d              
        shr (8|M0)               r2.0<1>:ud    r44.0<1;1,0>:ud   23:w              
(W)     and (1|M0)               r33.3<1>:d    r32.3<0;1,0>:d    255:w               {Compacted}
        and (8|M0)               r47.0<1>:d    r44.0<1;1,0>:d    8388607:d              
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r3.0<1;1,0>:ud    0xC0000000:ud              {I@4}
        and (8|M0)               r48.0<1>:d    r2.0<1;1,0>:d     255:w               {Compacted,I@4}
(~f1.1) goto (8|M0)                          L2944                  L2944                
L2896:
(W)     mov (1|M0)               r2.0<2>:b     0:w                              
        mov (8|M0)               r49.0<1>:b    r2.0<0;1,0>:b                    {I@1}
        goto (8|M0)                          L2944                  L3272                
L2944:
        join (8|M0)                          L3272                                
L2960:
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r41.0<1;1,0>:ud   0x4B7FFFFF:ud             
(~f1.0) goto (8|M0)                          L3040                  L3040                
L2992:
(W)     mov (1|M0)               r2.0<2>:b     2:w                              
        mov (8|M0)               r49.0<1>:b    r2.0<0;1,0>:b                    {I@1}
        goto (8|M0)                          L3040                  L3272                
L3040:
        join (8|M0)                          L3272                                
L3056:
        add (8|M0)               r2.0<1>:d     r41.0<1;1,0>:d    8388608:d              
        shr (8|M0)               r2.0<1>:ud    r2.0<1;1,0>:ud    23:w               {I@1}
        and (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     31:w               {Compacted,I@1}
        shl (8|M0)               r50.0<1>:d    r41.0<1;1,0>:d    acc0.0<1;1,0>:d 
        and (8|M0)    (eq)f0.1   null<1>:d     r50.0<1;1,0>:d    8388607:d               {I@1}
(f0.1)  goto (8|M0)                          L3192                  L3192                
L3144:
(W)     mov (1|M0)               r2.0<2>:b     0:w                              
        mov (8|M0)               r49.0<1>:b    r2.0<0;1,0>:b                    {I@1}
        goto (8|M0)                          L3192                  L3272                
L3192:
        join (8|M0)                          L3272                                
L3208:
        and (8|M0)    (eq)f1.1   null<1>:d     r50.0<1;1,0>:d    8388608:d              
(W)     mov (1|M0)               r2.0<1>:hf    0x2:hf                              {I@4}
(f1.1)  sel (8|M0)               r3.0<2>:b     r2.0<0;1,0>:w     1:w               {F@1}
        mov (8|M0)               r49.0<1>:b    r3.0<2;1,0>:b                    {I@1}
L3272:
        join (8|M0)                          L8336                                
L3288:
(W)     cmp (8|M0)    (ne)f1.1   null<1>:d     r33.3<0;1,0>:d    127:w              
(W)     and (1|M0)               r2.0<1>:d     r33.1<0;1,0>:d    -2139095041:d              
        bfn.0xF8 (8|M0)          r3.0<1>:ud    r44.0<1;0>:ud     r42.1<0;0>:ud     r48.0<1>:ud      // s0&s1|s2
(W&~f1.1) cmp (8|M0)  (ne)f1.1   null<1>:d     r2.0<0;1,0>:d     0:w               {I@2}
(f1.1)  cmp (8|M0)    (ne)f1.1   null<1>:d     r3.0<1;1,0>:d     0:w               {I@2}
(f1.1)  goto (8|M0)                          L3432                  L3432                
L3384:
        add (8|M0)               r8.0<1>:f     r44.0<1;1,0>:f    r33.1<0;1,0>:f   {Compacted}
        bfn.0xEA (8|M0)          r2.0<1>:ud    r42.2<0;0>:ud     r8.0<1;0>:ud      r42.0<0>:ud      {F@1} // s0|s1&s2
        mul (8|M0)               r40.0<1>:f    r2.0<1;1,0>:f     r2.0<1;1,0>:f    {Compacted,I@1}
        goto (8|M0)                          L3432                  L8336                
L3432:
        join (8|M0)                          L8336                                
L3448:
(W)     cmp (8|M0)    (ne)f1.0   null<1>:d     r33.3<0;1,0>:d    255:w              
        cmp (8|M0)    (ne)f0.1   null<1>:d     r48.0<1;1,0>:d    255:w              
(W)     mov (1|M0)               r2.0<1>:hf    0x1:hf                             
(W&~f1.0) cmp (8|M0)  (eq)f1.0   null<1>:d     r32.2<0;1,0>:d    0:w              
(~f0.1) cmp (8|M0)    (eq)f0.1   null<1>:d     r47.0<1;1,0>:d    0:w              
(f1.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw              {F@1}
(f0.1)  sel (8|M0)               r7.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        and (8|M0)    (ne)f1.1   null<1>:uw    r3.0<1;1,0>:uw    r7.0<1;1,0>:uw   {I@1}
(f1.1)  goto (8|M0)                          L3616                  L3616                
L3592:
        add (8|M0)               r40.0<1>:f    r44.0<1;1,0>:f    r33.1<0;1,0>:f   {Compacted}
        goto (8|M0)                          L3616                  L8336                
L3616:
        join (8|M0)                          L8336                                
L3632:
(W)     cmp (8|M0)    (ne)f1.0   null<1>:f     r33.1<0;1,0>:f    0.0:f              
(W)     shr (1|M0)               r33.4<1>:ud   r33.1<0;1,0>:ud   31:w              
        mov (8|M0)               r51.0<1>:d    r49.0<1;1,0>:ub                 
(f1.0)  goto (8|M0)                          L4152                  L4152                
L3696:
        and (8|M0)               r2.0<1>:d     r51.0<1;1,0>:d    r33.4<0;1,0>:d   {Compacted,I@2}
(W)     addc (1|M0)              r3.0<1>:ud    r32.4<0;1,0>:ud   0x968:ud              {AccWrEn}
        cmp (8|M0)    (gt)f0.1   null<1>:d     r44.0<1;1,0>:d    -1:w              
(W)     mul (1|M0)               r33.5<1>:f    r33.1<0;1,0>:f    r33.1<0;1,0>:f  
        shl (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@3}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r8.0<1>:ud    r3.0<0;1,0>:ud    r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     add (1|M0)               r3.1<1>:ud    r7.0<0;1,0>:ud    r32.5<0;1,0>:ud  {I@2}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r10.1<2>:ud   r9.0<1;1,0>:ud    r3.1<0;1,0>:ud   {I@1}
        mov (8|M0)               r10.0<2>:d    r8.0<1;1,0>:d                   
        send.ugm (8|M0)          r52      r10     null:0  0x0            0x04180580           {A@1,$8} // wr:2+0, rd:1; load.ugm.d32.a64.ca.ca
(f0.1)  goto (8|M0)                          L4112                  L4112                
L3864:
(W)     and (1|M0)    (eq)f1.0   r2.0<1>:d     r33.5<0;1,0>:d    2139095040:d               {F@1}
(W)     mov (1|M0)               r2.1<1>:ud    0x4F800000:ud                             
(W)     and (1|M0)               r9.0<1>:d     r33.5<0;1,0>:d    8388607:d              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r9.0<0;1,0>:d     0:w               {I@1}
(W)     cmp (1|M0)    (ge)f1.1   null<1>:ud    r2.0<0;1,0>:ud    0x64000000:ud             
(W&f1.0) sel (1|M0)              r3.0<1>:f     r2.1<0;1,0>:f     1.0:f              
(W&~f0.1) cmp (8|M0)  (eq)f0.1   null<1>:d     r2.0<0;1,0>:d     0:w              
(W&~f1.1) sel (1|M0)             r6.2<1>:f     r3.0<0;1,0>:f     0x2F800000:f               {F@1}
(W)     mul (1|M0)               r6.3<1>:f     r33.5<0;1,0>:f    r6.2<0;1,0>:f    {F@1}
(W)     not (1|M0)               f1.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.inv (1|M0)          r7.0<1>:f     r6.3<0;1,0>:f                    {$9}
        sync.nop                             null                             {Compacted,$8.dst}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     r52.0<1;1,0>:f    r33.5<0;1,0>:f   {I@1}
        mul (8|M0)               acc0.0<1>:f   r7.0<0;1,0>:f     r52.0<1;1,0>:f   {Compacted,$9.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r6.2<0;1,0>:f    {Compacted}
(~f1.1) sel (8|M0)               r40.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L4112                  L8336                
L4112:
        join (8|M0)                          L4152                                
L4128:
        mul (8|M0)               r40.0<1>:f    r33.5<0;1,0>:f    r52.0<1;1,0>:f   {Compacted,$8.dst}
        goto (8|M0)                          L4152                  L8336                
L4152:
        join (8|M0)                          L8336                                
L4168:
        cmp (8|M0)    (ne)f1.0   null<1>:d     r48.0<1;1,0>:d    255:w              
(W)     not (1|M0)               f1.0<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
(~f1.0) cmp (8|M0)    (ne)f1.0   null<1>:d     r51.0<1;1,0>:d    0:w              
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     r33.1<0;1,0>:f    -1.0:f               {A@1}
(f1.0)  goto (8|M0)                          L8184                  L8184                
L4240:
        cmp (8|M0)    (ne)f1.0   null<1>:d     r48.0<1;1,0>:d    255:w               {F@1}
(f1.0)  cmp (8|M0)    (ne)f1.0   null<1>:d     r33.3<0;1,0>:d    255:w              
(f1.0)  goto (8|M0)                          L4776                  L4776                
L4288:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r33.3<0;1,0>:ud   0x7F:uw             
        cmp (8|M0)    (gt)f1.0   null<1>:d     r44.0<1;1,0>:d    -1:w              
(f0.1)  goto (8|M0)                          L4720                  L4720                
L4336:
(f1.0)  goto (8|M0)                          L4504                  L4504                
L4352:
        and (8|M0)               r2.0<1>:d     r51.0<1;1,0>:d    r33.4<0;1,0>:d   {Compacted}
(W)     addc (1|M0)              r3.0<1>:ud    r32.4<0;1,0>:ud   0x984:ud              {AccWrEn}
        shl (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r8.0<1>:ud    r3.0<0;1,0>:ud    r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     add (1|M0)               r3.1<1>:ud    r7.0<0;1,0>:ud    r32.5<0;1,0>:ud  {I@2}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$8.src}
        add (8|M0)               r10.1<2>:ud   r9.0<1;1,0>:ud    r3.1<0;1,0>:ud   {I@1}
        mov (8|M0)               r10.0<2>:d    r8.0<1;1,0>:d                   
        send.ugm (8|M0)          r12      r10     null:0  0x0            0x04180580           {A@1,$10} // wr:2+0, rd:1; load.ugm.d32.a64.ca.ca
        mov (8|M0)               r40.0<1>:f    r12.0<1;1,0>:f                   {Compacted,$10.dst}
        goto (8|M0)                          L4504                  L8336                
L4504:
        join (8|M0)                          L4720                                
L4520:
        and (8|M0)               r8.0<1>:d     r51.0<1;1,0>:d    r33.4<0;1,0>:d   {Compacted}
(W)     addc (1|M0)              r9.0<1>:ud    r32.4<0;1,0>:ud   0x968:ud              {AccWrEn}
(W)     mul (1|M0)               r2.0<1>:f     r33.1<0;1,0>:f    r33.1<0;1,0>:f  
(W)     cmp (8|M0)    (eq)f1.1   null<1>:f     (abs)r33.1<0;1,0>:f  inf:f           
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$8.src}
        mul (8|M0)               r3.0<1>:f     r2.0<0;1,0>:f     r44.0<1;1,0>:f   {Compacted,F@2}
        addc (8|M0)              r11.0<1>:ud   r9.0<0;1,0>:ud    r8.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     add (1|M0)               r6.2<1>:ud    r10.0<0;1,0>:ud   r32.5<0;1,0>:ud  {I@2}
(~f1.1) sel (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     inf:f               {F@1}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r14.1<2>:ud   r12.0<1;1,0>:ud   r6.2<0;1,0>:ud   {I@1}
        mov (8|M0)               r14.0<2>:d    r11.0<1;1,0>:d                  
        send.ugm (8|M0)          r2       r14     null:0  0x0            0x04180580           {A@1,$11} // wr:2+0, rd:1; load.ugm.d32.a64.ca.ca
        mul (8|M0)               r40.0<1>:f    acc2.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,$11.dst}
        goto (8|M0)                          L4720                  L8336                
L4720:
        join (8|M0)                          L4776                                
L4736:
        mul (8|M0)               acc0.0<1>:f   r44.0<1;1,0>:f    r44.0<1;1,0>:f   {Compacted}
(~f1.0) sel (8|M0)               r40.0<1>:f    acc0.0<1;1,0>:f   0.0:f              
        goto (8|M0)                          L4776                  L8336                
L4776:
        join (8|M0)                          L8184                                
L4792:
(W)     cmp (1|M0)    (gt)f0.1   r2.0<1>:f     r33.1<0;1,0>:f    0.0:f              
(W)     mov (1|M0)               r3.0<1>:d     -r2.0<0;1,0>:d                   {F@1}
        or (8|M0)     (eq)f1.0   null<1>:d     r51.0<1;1,0>:d    r3.0<0;1,0>:d    {I@1}
(~f1.0) goto (8|M0)                          L4880                  L4880                
L4856:
        mov (8|M0)               r40.0<1>:f    qnan(0x0):f                               {Compacted}
        goto (8|M0)                          L4880                  L8336                
L4880:
        join (8|M0)                          L8184                                
L4896:
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r33.3<0;1,0>:d    0:w              
(W)     mul (1|M0)               r2.0<1>:f     (abs)r33.1<0;1,0>:f  0x5F800000:f            {Compacted}
        and (8|M0)               r3.0<1>:d     r51.0<1;1,0>:d    r33.4<0;1,0>:d   {Compacted}
(W)     addc (1|M0)              r7.0<1>:ud    r32.4<0;1,0>:ud   0x968:ud              {AccWrEn}
(W)     mov (1|M0)               r42.3<1>:f    0x807FFFFF:f                              
(W)     mov (1|M0)               r2.6<1>:hf    -qnan(0x1C0):hf                             
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@2}
(W&f0.1) sel (1|M0)              r8.0<1>:f     r2.0<0;1,0>:f     (abs)r33.1<0;1,0>:f {F@3}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$8.src}
        addc (8|M0)              r10.0<1>:ud   r7.0<0;1,0>:ud    r3.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     and (1|M0)               r6.2<1>:d     r8.0<0;1,0>:d     7864320:d               {F@1}
(W)     bfn.0xF8 (1|M0)          r33.6<1>:ud   r8.0<0;0>:ud      r42.3<0;0>:ud     r42.2<0>:ud      // s0&s1|s2
(W)     mov (1|M0)               r6.4<1>:f     (abs)r8.0<0;1,0>:f               {Compacted}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r7.1<1>:d     r6.2<0;1,0>:d     524288:d               {I@3}
(W)     addc (1|M0)              r12.0<1>:ud   r32.4<0;1,0>:ud   0x39C:ud              {AccWrEn}
(W)     add (1|M0)               r2.4<1>:d     r6.4<0;1,0>:d     -1060634624:d               {F@1}
(W)     shr (1|M0)               r8.1<1>:ud    r7.1<0;1,0>:ud    20:w               {I@3}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     asr (1|M0)               r7.2<1>:d     r2.4<0;1,0>:d     23:w               {I@3}
(W)     shl (1|M0)               r8.2<1>:d     r8.1<0;1,0>:d     2:w               {I@3}
(W)     add (1|M0)               r9.1<1>:ud    r2.0<0;1,0>:ud    r32.5<0;1,0>:ud  {I@3}
(W)     shl (1|M0)               r3.2<1>:d     r8.1<0;1,0>:d     3:w              
(W)     addc (1|M0)              r13.0<1>:ud   r12.0<0;1,0>:ud   r8.2<0;1,0>:ud   {AccWrEn,I@3}
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r16.0<2>:f    r13.0<0;1,0>:f                   {Compacted,I@2}
(W)     addc (1|M0)              r7.0<1>:ud    r32.4<0;1,0>:ud   0x3C0:ud              {AccWrEn}
(W)     add (1|M0)               r16.1<2>:ud   r14.0<0;1,0>:ud   r9.1<0;1,0>:ud   {I@2}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r12.0<1>:ud   r7.0<0;1,0>:ud    r3.2<0;1,0>:ud   {AccWrEn,I@3}
(W)     send.ugm (1|M0)          r53      r16     null:0  0x0            0x02188580           {A@1,$12} // wr:1+0, rd:1; load.ugm.d32x1t.a64.ca.ca
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r14.0<1>:ud   r32.4<0;1,0>:ud   0x408:ud              {AccWrEn}
(W)     mov (1|M0)               r22.0<2>:f    r12.0<0;1,0>:f                   {Compacted,I@3}
(W)     mov (1|M0)               r15.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r9.1<1>:ud    r15.0<0;1,0>:ud   r32.5<0;1,0>:ud  {I@1}
(W)     mul (1|M0)               r3.0<1>:f     r53.0<0;1,0>:f    r33.6<0;1,0>:f   {Compacted,$12.dst}
(W)     and (1|M0)               r3.1<1>:d     r3.0<0;1,0>:d     1966080:d               {F@1}
(W)     add (1|M0)               r6.2<1>:d     r3.1<0;1,0>:d     131072:d               {I@1}
(W)     add (1|M0)               r3.1<1>:ud    r2.0<0;1,0>:ud    r32.5<0;1,0>:ud 
(W)     shr (1|M0)               r2.1<1>:ud    r6.2<0;1,0>:ud    18:w               {I@2}
(W)     add (1|M0)               r22.1<2>:ud   r13.0<0;1,0>:ud   r3.1<0;1,0>:ud   {I@2}
(W)     shl (1|M0)               r2.2<1>:d     r2.1<0;1,0>:d     2:w               {I@2}
(W)     shl (1|M0)               r6.3<1>:d     r2.1<0;1,0>:d     3:w              
(W)     send.ugm (1|M0)          r54      r22     null:0  0x0            0x02189580           {A@3,$13} // wr:1+0, rd:1; load.ugm.d32x2t.a64.ca.ca
(W)     addc (1|M0)              r16.0<1>:ud   r14.0<0;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r17.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r18.0<2>:f    r16.0<0;1,0>:f                   {Compacted,I@2}
(W)     addc (1|M0)              r19.0<1>:ud   r32.4<0;1,0>:ud   0x42C:ud              {AccWrEn}
(W)     add (1|M0)               r18.1<2>:ud   r17.0<0;1,0>:ud   r9.1<0;1,0>:ud   {I@2}
(W)     mov (1|M0)               r20.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r14.0<1>:ud   r19.0<0;1,0>:ud   r6.3<0;1,0>:ud   {AccWrEn,I@3}
(W)     send.ugm (1|M0)          r55      r18     null:0  0x0            0x02188580           {A@1,$14} // wr:1+0, rd:1; load.ugm.d32x1t.a64.ca.ca
(W)     mov (1|M0)               r15.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r16.0<1>:ud   r32.4<0;1,0>:ud   0x474:ud              {AccWrEn}
(W)     mov (1|M0)               r2.0<2>:f     r14.0<0;1,0>:f                   {Compacted,I@3}
(W)     mov (1|M0)               r17.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r6.3<1>:ud    r17.0<0;1,0>:ud   r32.5<0;1,0>:ud  {I@1}
(W)     mul (1|M0)               r7.0<1>:f     r3.0<0;1,0>:f     r55.0<0;1,0>:f   {Compacted,$14.dst}
(W)     and (1|M0)               r6.2<1>:d     r7.0<0;1,0>:d     507904:d               {F@1}
(W)     add (1|M0)               r7.1<1>:d     r6.2<0;1,0>:d     16384:w               {I@1}
(W)     add (1|M0)               r6.2<1>:ud    r20.0<0;1,0>:ud   r32.5<0;1,0>:ud 
(W)     shr (1|M0)               r8.1<1>:ud    r7.1<0;1,0>:ud    15:w               {I@2}
(W)     add (1|M0)               r2.1<2>:ud    r15.0<0;1,0>:ud   r6.2<0;1,0>:ud   {I@2}
(W&f0.1) sel (1|M0)              r7.1<1>:d     r2.6<0;1,0>:w     0:w              
(W)     add (1|M0)               r6.2<1>:ud    r9.0<0;1,0>:ud    r32.5<0;1,0>:ud 
(W)     shl (1|M0)               r8.2<1>:d     r8.1<0;1,0>:d     2:w               {I@4}
(W)     shl (1|M0)               r3.2<1>:d     r8.1<0;1,0>:d     3:w              
(W)     send.ugm (1|M0)          r56      r2      null:0  0x0            0x02189580           {A@5,$15} // wr:1+0, rd:1; load.ugm.d32x2t.a64.ca.ca
        add (8|M0)               r12.1<2>:ud   r11.0<1;1,0>:ud   r6.2<0;1,0>:ud   {I@3}
(W)     addc (1|M0)              r3.0<1>:ud    r16.0<0;1,0>:ud   r8.2<0;1,0>:ud   {AccWrEn,I@3}
(W)     mov (1|M0)               r18.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r21.0<1>:ud   r32.4<0;1,0>:ud   0x4B8:ud              {AccWrEn}
(W)     mov (1|M0)               r16.0<2>:f    r3.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r3.0<1>:d     r7.2<0;1,0>:d     r7.1<0;1,0>:d    {F@1}
(W)     add (1|M0)               r16.1<2>:ud   r18.0<0;1,0>:ud   r6.3<0;1,0>:ud   {I@3}
(W)     mov (1|M0)               r19.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r23.0<1>:ud   r21.0<0;1,0>:ud   r3.2<0;1,0>:ud   {AccWrEn,I@4}
(W)     mov (1|M0)               r33.7<1>:f    r3.0<0;1,0>:d                    {Compacted,I@4}
(W)     send.ugm (1|M0)          r57      r16     null:0  0x0            0x02188580           {A@3,$0} // wr:1+0, rd:1; load.ugm.d32x1t.a64.ca.ca
        sync.nop                             null                             {Compacted,$15.src}
(W)     add (1|M0)               r2.2<1>:ud    r19.0<0;1,0>:ud   r32.5<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r23.0<0;1,0>:f                   {Compacted,I@3}
        sync.nop                             null                             {Compacted,$13.dst}
(W)     add (1|M0)               r42.4<1>:f    r54.0<0;1,0>:f    r33.7<0;1,0>:f   {F@2}
(W)     add (1|M0)               r8.1<2>:ud    r12.0<0;1,0>:ud   r2.2<0;1,0>:ud   {I@1}
        mov (8|M0)               r12.0<2>:d    r10.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,$15.dst}
(W)     add (1|M0)               r42.5<1>:f    r42.4<0;1,0>:f    r56.0<0;1,0>:f   {F@1}
(W)     send.ugm (1|M0)          r58      r8      null:0  0x0            0x02189580           {A@2,$1} // wr:1+0, rd:1; load.ugm.d32x2t.a64.ca.ca
        sync.nop                             null                             {Compacted,I@1}
        sync.nop                             null                             {Compacted,$1.src}
        send.ugm (8|M0)          r8       r12     null:0  0x0            0x04180580           {$2} // wr:2+0, rd:1; load.ugm.d32.a64.ca.ca
(W)     mul (1|M0)               r42.7<1>:f    r7.0<0;1,0>:f     r57.0<0;1,0>:f   {Compacted,$0.dst}
(W)     add (1|M0)               r49.2<1>:f    r42.7<0;1,0>:f    0xBFB88000:f               {F@1}
(W)     add (1|M0)               r42.6<1>:f    r42.5<0;1,0>:f    r58.0<0;1,0>:f   {$1.dst}
        mov (8|M0)               r40.0<1>:f    r8.0<1;1,0>:f                    {Compacted,$2.dst}
(W)     add (1|M0)               r57.5<1>:f    r42.6<0;1,0>:f    r49.2<0;1,0>:f   {F@2}
(W)     shr (1|M0)               r2.0<1>:ud    r57.5<0;1,0>:ud   23:w               {F@1}
(W)     and (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     255:w               {Compacted,I@1}
        add (8|M0)               r59.0<1>:d    r3.0<0;1,0>:d     r48.0<1;1,0>:d   {Compacted,I@1}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r59.0<1;1,0>:ud   0x109:uw              {I@1}
(f0.1)  goto (8|M0)                          L6448                  L6448                
L6272:
        xor (8|M0)               r2.0<1>:d     r57.5<0;1,0>:d    r44.0<1;1,0>:d   {Compacted}
(W)     addc (1|M0)              r3.0<1>:ud    r32.4<0;1,0>:ud   0x95C:ud              {AccWrEn}
        shr (8|M0)               r2.0<1>:ud    r2.0<1;1,0>:ud    29:w               {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        and (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     4:w               {Compacted,I@2}
(W)     add (1|M0)               r3.1<1>:ud    r7.0<0;1,0>:ud    r32.5<0;1,0>:ud  {I@2}
        addc (8|M0)              r8.0<1>:ud    r3.0<0;1,0>:ud    r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r10.1<2>:ud   r9.0<1;1,0>:ud    r3.1<0;1,0>:ud   {I@1}
        mov (8|M0)               r10.0<2>:d    r8.0<1;1,0>:d                   
        send.ugm (8|M0)          r12      r10     null:0  0x0            0x04180580           {A@1,$3} // wr:2+0, rd:1; load.ugm.d32.a64.ca.ca
        mul (8|M0)               acc0.0<1>:f   r12.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$3.dst}
        mul (8|M0)               r40.0<1>:f    r40.0<1;1,0>:f    acc0.0<1;1,0>:f 
        goto (8|M0)                          L6448                  L8336                
L6448:
        join (8|M0)                          L8184                                
L6464:
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r59.0<1;1,0>:ud   0xC0:uw             
(~f0.1) goto (8|M0)                          L8184                  L8336                
L6496:
(W)     mul (1|M0)               r11.0<1>:f    r53.0<0;1,0>:f    r55.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r2.0<1>:f     r33.7<0;1,0>:f    -r42.4<0;1,0>:f 
(W)     add (1|M0)               r3.1<1>:f     r42.4<0;1,0>:f    -r42.5<0;1,0>:f 
(W)     add (1|M0)               r6.3<1>:f     r42.5<0;1,0>:f    -r42.6<0;1,0>:f 
(W)     mul (1|M0)               r12.0<1>:f    r11.0<0;1,0>:f    r57.0<0;1,0>:f   {Compacted,F@4}
(W)     add (1|M0)               r3.0<1>:f     r54.0<0;1,0>:f    r2.0<0;1,0>:f    {Compacted,F@4}
(W)     add (1|M0)               r6.2<1>:f     r56.0<0;1,0>:f    r3.1<0;1,0>:f    {F@4}
(W)     mul (1|M0)               r2.0<1>:f     r33.6<0;1,0>:f    4097.0:f              
(W)     add (1|M0)               r7.0<1>:f     r58.0<0;1,0>:f    r6.3<0;1,0>:f    {Compacted,F@5}
(W)     mul (1|M0)               r12.3<1>:f    r12.0<0;1,0>:f    4097.0:f               {F@5}
(W)     add (1|M0)               r7.1<1>:f     r3.0<0;1,0>:f     r6.2<0;1,0>:f    {F@4}
(W)     add (1|M0)               r2.1<1>:f     r2.0<0;1,0>:f     -r33.6<0;1,0>:f  {F@4}
(W)     add (1|M0)               r3.0<1>:f     r12.3<0;1,0>:f    -r12.0<0;1,0>:f  {Compacted,F@3}
(W)     add (1|M0)               r8.0<1>:f     r7.1<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r12.1<1>:f    r2.0<0;1,0>:f     -r2.1<0;1,0>:f   {F@3}
(W)     add (1|M0)               r6.2<1>:f     r12.3<0;1,0>:f    -r3.0<0;1,0>:f   {F@3}
(W)     add (1|M0)               r9.0<1>:f     r54.1<0;1,0>:f    r8.0<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r12.2<1>:f    r33.6<0;1,0>:f    -r12.1<0;1,0>:f  {F@3}
(W)     mul (1|M0)               r6.4<1>:f     r12.1<0;1,0>:f    r6.2<0;1,0>:f    {F@3}
(W)     add (1|M0)               r6.3<1>:f     r12.0<0;1,0>:f    -r6.2<0;1,0>:f  
(W)     add (1|M0)               r10.0<1>:f    r56.1<0;1,0>:f    r9.0<0;1,0>:f    {Compacted,F@4}
(W)     mul (1|M0)               r7.1<1>:f     r12.2<0;1,0>:f    r6.2<0;1,0>:f    {F@4}
(W)     add (1|M0)               r7.0<1>:f     r6.4<0;1,0>:f     -r42.7<0;1,0>:f  {F@4}
(W)     mul (1|M0)               r8.1<1>:f     r12.1<0;1,0>:f    r6.3<0;1,0>:f    {F@4}
(W)     mul (1|M0)               r2.0<1>:f     r12.2<0;1,0>:f    r6.3<0;1,0>:f   
(W)     add (1|M0)               r57.4<1>:f    r58.1<0;1,0>:f    r10.0<0;1,0>:f   {F@5}
(W)     add (1|M0)               r10.0<1>:f    r42.6<0;1,0>:f    -r57.5<0;1,0>:f 
(W)     add (1|M0)               r8.0<1>:f     r7.1<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@5}
(W)     add (1|M0)               r10.4<1>:f    r49.2<0;1,0>:f    r10.0<0;1,0>:f   {F@2}
(W)     add (1|M0)               r9.0<1>:f     r8.1<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r10.1<1>:f    r2.0<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r10.5<1>:f    r49.2<0;1,0>:f    r10.1<0;1,0>:f   {F@1}
(W)     add (1|M0)               r8.0<1>:f     r10.4<0;1,0>:f    r10.1<0;1,0>:f  
(W)     mul (1|M0)               r3.0<1>:f     r10.5<0;1,0>:f    0x3DAB1EA1:f               {F@2}
(W)     add (1|M0)               r2.0<1>:f     r57.4<0;1,0>:f    r8.0<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r10.2<1>:f    -r3.0<0;1,0>:f    0x3E246F69:f               {F@2}
(W)     mul (1|M0)               r11.0<1>:f    r10.5<0;1,0>:f    r10.2<0;1,0>:f   {F@1}
(W)     add (1|M0)               r13.0<1>:f    r11.0<0;1,0>:f    0xBEB1C35D:f               {F@1}
(W)     mul (1|M0)               r7.0<1>:f     r10.5<0;1,0>:f    r13.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r14.0<1>:f    r7.0<0;1,0>:f     8.941205e-04:f               {F@1}
(W)     mul (1|M0)               r8.1<1>:f     r10.5<0;1,0>:f    r14.0<0;1,0>:f   {F@1}
(W)     add (1|M0)               r2.1<1>:f     r57.5<0;1,0>:f    r8.1<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.3<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r57.5<0;1,0>:f    -r2.1<0;1,0>:f  
(W)     mul (1|M0)               r9.1<1>:f     r6.3<0;1,0>:f     4097.0:f               {F@2}
(W)     add (1|M0)               r3.0<1>:f     r2.1<0;1,0>:f     -r6.3<0;1,0>:f  
(W)     add (1|M0)               r6.2<1>:f     r8.1<0;1,0>:f     r2.2<0;1,0>:f    {F@3}
(W)     add (1|M0)               r7.0<1>:f     r9.1<0;1,0>:f     -r6.3<0;1,0>:f   {F@3}
(W)     add (1|M0)               r6.4<1>:f     r2.0<0;1,0>:f     r3.0<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r11.0<1>:f    r9.1<0;1,0>:f     -r7.0<0;1,0>:f   {Compacted,F@2}
(W)     add (1|M0)               r9.0<1>:f     r6.2<0;1,0>:f     r6.4<0;1,0>:f    {F@2}
(W)     add (1|M0)               r10.0<1>:f    r6.3<0;1,0>:f     -r11.0<0;1,0>:f  {Compacted,F@2}
        mul (8|M0)               r12.0<1>:f    r43.0<1;1,0>:f    r11.0<0;1,0>:f   {Compacted}
        mul (8|M0)               r8.0<1>:f     r45.0<1;1,0>:f    r11.0<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r44.0<1;1,0>:f    r9.0<0;1,0>:f    {Compacted,F@4}
(W)     addc (1|M0)              r11.0<1>:ud   r32.4<0;1,0>:ud   0x540:ud              {AccWrEn,F@2}
        mul (8|M0)               acc3.0<1>:f   r45.0<1;1,0>:f    r10.0<0;1,0>:f   {Compacted}
        mul (8|M0)               acc4.0<1>:f   r43.0<1;1,0>:f    r10.0<0;1,0>:f   {Compacted}
        add (8|M0)               r3.0<1>:f     r12.0<1;1,0>:f    98304.0:f               {Compacted}
        add (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   acc4.0<1;1,0>:f 
        shl (8|M0)               r10.0<1>:d    r3.0<1;1,0>:d     3:w               {Compacted,F@2}
        add (8|M0)               acc4.0<1>:f   r3.0<1;1,0>:f     -98304.0:f               {Compacted}
        shl (8|M0)               r16.0<1>:d    r3.0<1;1,0>:d     10:w               {Compacted}
        add (8|M0)               acc3.0<1>:f   r8.0<1;1,0>:f     acc3.0<1;1,0>:f 
        and (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    1016:w               {Compacted,I@2}
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        add (8|M0)               r15.0<1>:f    r12.0<1;1,0>:f    -acc4.0<1;1,0>:f
        asr (8|M0)               r60.0<1>:d    r16.0<1;1,0>:d    17:w               {Compacted,I@3}
        add (8|M0)               r2.0<1>:f     acc2.0<1;1,0>:f   acc3.0<1;1,0>:f 
        addc (8|M0)              r8.0<1>:ud    r11.0<0;1,0>:ud   r10.0<1;1,0>:ud  {AccWrEn,Compacted,A@3}
(W)     add (1|M0)               r6.2<1>:ud    r13.0<0;1,0>:ud   r32.5<0;1,0>:ud  {I@3}
        add (8|M0)               acc2.0<1>:f   r15.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,F@1}
        mov (8|M0)               r2.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,F@1}
        mul (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   5.550411e-02:f               {A@1}
        add (8|M0)               r16.1<2>:ud   r2.0<1;1,0>:ud    r6.2<0;1,0>:ud  
        mov (8|M0)               r16.0<2>:d    r8.0<1;1,0>:d                   
        add (8|M0)               r7.0<1>:f     acc0.0<1;1,0>:f   2.402265e-01:f              
        send.ugm (8|M0)          r61      r16     null:0  0x0            0x04281580           {A@1,$4} // wr:2+0, rd:2; load.ugm.d32x2.a64.ca.ca
        mul (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r7.0<1>:f     acc0.0<1;1,0>:f   6.931472e-01:f              
        mul (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r61.0<1;1,0>:f   {Compacted,$4.dst}
        add (8|M0)               r63.0<1>:f    acc0.0<1;1,0>:f   r62.0<1;1,0>:f   {Compacted}
        add (8|M0)               r64.0<1>:f    r61.0<1;1,0>:f    r63.0<1;1,0>:f   {Compacted,F@1}
        shr (8|M0)               r3.0<1>:ud    r64.0<1;1,0>:ud   23:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     255:w               {Compacted,I@1}
        add (8|M0)               r65.0<1>:d    acc0.0<1;1,0>:d   r60.0<1;1,0>:d  
        cmp (8|M0)    (lt)f1.1   null<1>:d     r65.0<1;1,0>:d    255:w               {I@1}
(f1.1)  goto (8|M0)                          L7648                  L7648                
L7624:
        mul (8|M0)               r40.0<1>:f    r40.0<1;1,0>:f    inf:f               {Compacted}
        goto (8|M0)                          L7648                  L8336                
L7648:
        join (8|M0)                          L8184                                
L7664:
        cmp (8|M0)    (gt)f1.0   null<1>:d     r65.0<1;1,0>:d    0:w              
(f1.0)  goto (8|M0)                          L8120                  L8120                
L7696:
        cmp (8|M0)    (gt)f0.1   null<1>:d     r65.0<1;1,0>:d    -10:w              
(f0.1)  goto (8|M0)                          L7888                  L7888                
L7728:
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r65.0<1;1,0>:ud   0xFFFFFFDF:ud             
(f1.1)  goto (8|M0)                          L7784                  L7784                
L7760:
        mul (8|M0)               r40.0<1>:f    r40.0<1;1,0>:f    0.0:f               {Compacted,F@1}
        goto (8|M0)                          L7784                  L8336                
L7784:
        join (8|M0)                          L7888                                
L7800:
        shl (8|M0)               r3.0<1>:d     r60.0<1;1,0>:d    23:w               {Compacted}
        mul (8|M0)               acc0.0<1>:f   r40.0<1;1,0>:f    5.421011e-20:f               {Compacted,F@1}
        add (8|M0)               acc2.0<1>:d   r3.0<1;1,0>:d     1602224128:d               {I@1}
        and (8|M0)               r3.0<1>:d     acc2.0<1;1,0>:d   2139095040:d              
        mul (8|M0)               r7.0<1>:f     r64.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,I@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r40.0<1>:f    acc0.0<1;1,0>:f   0.0:f               {Compacted}
        goto (8|M0)                          L7888                  L8336                
L7888:
        join (8|M0)                          L8120                                
L7904:
        mul (8|M0)               acc0.0<1>:f   r64.0<1;1,0>:f    4097.0:f              
        shl (8|M0)               r7.0<1>:d     r60.0<1;1,0>:d    23:w               {Compacted,F@3}
        add (8|M0)               acc1.0<1>:f   r61.0<1;1,0>:f    -r64.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc2.0<1>:f   r40.0<1;1,0>:f    5.421011e-20:f               {Compacted,F@3}
        add (8|M0)               acc3.0<1>:f   acc0.0<1;1,0>:f   -r64.0<1;1,0>:f  {Compacted}
        add (8|M0)               acc4.0<1>:d   r7.0<1;1,0>:d     1602224128:d               {I@1}
        add (8|M0)               acc1.0<1>:f   r63.0<1;1,0>:f    acc1.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc3.0<1;1,0>:f
        and (8|M0)               r7.0<1>:d     acc4.0<1;1,0>:d   2139095040:d              
        mul (8|M0)               r8.0<1>:f     acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r64.0<1;1,0>:f    -acc0.0<1;1,0>:f
        mul (8|M0)               acc3.0<1>:f   acc2.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,F@2}
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mul (8|M0)               r10.0<1>:f    acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
        mul (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted,F@1}
        add (8|M0)               acc0.0<1>:f   acc3.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               r40.0<1>:f    acc0.0<1;1,0>:f   0.0:f               {Compacted}
        goto (8|M0)                          L8120                  L8336                
L8120:
        join (8|M0)                          L8184                                
L8136:
        shl (8|M0)               r8.0<1>:d     r65.0<1;1,0>:d    23:w               {Compacted}
        bfn.0xEA (8|M0)          r8.0<1>:ud    r8.0<1;0>:ud      r64.0<1;0>:ud     r42.3<0>:ud      {I@1} // s0|s1&s2
        mul (8|M0)               r40.0<1>:f    r40.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted,A@1}
        goto (8|M0)                          L8184                  L8336                
L8184:
        join (8|M0)                          L8336                                
L8200:
        shl (8|M0)               r2.0<1>:d     r51.0<1;1,0>:d    2:w               {Compacted}
(W)     addc (1|M0)              r3.0<1>:ud    r32.4<0;1,0>:ud   0x968:ud              {AccWrEn}
        and (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     4:w               {Compacted,I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r8.0<1>:ud    r3.0<0;1,0>:ud    r2.0<1;1,0>:ud   {AccWrEn,Compacted,A@1}
(W)     add (1|M0)               r3.1<1>:ud    r7.0<0;1,0>:ud    r32.5<0;1,0>:ud  {I@2}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$8.src}
        add (8|M0)               r10.1<2>:ud   r9.0<1;1,0>:ud    r3.1<0;1,0>:ud   {I@1}
        mov (8|M0)               r10.0<2>:d    r8.0<1;1,0>:d                   
        send.ugm (8|M0)          r12      r10     null:0  0x0            0x04180580           {A@1,$6} // wr:2+0, rd:1; load.ugm.d32.a64.ca.ca
        mov (8|M0)               r40.0<1>:f    r12.0<1;1,0>:f                   {Compacted,$6.dst}
L8336:
        join (8|M0)                          L15336                                
L8352:
(W)     add3 (1|M0)              r49.3<1>:d    r32.0<0;0>:d      r30.0<0;0>:d      -3:w              
(W)     add3 (1|M0)              r6.2<1>:d     r30.3<0;0>:d      -r32.0<0;0>:d     -3:w              
(W)     add3 (1|M0)              r6.3<1>:d     r30.3<0;0>:d      -r32.0<0;0>:d     -2:w              
(W)     add3 (1|M0)              r6.4<1>:d     r30.3<0;0>:d      -r32.0<0;0>:d     -1:w              
(W)     shl (1|M0)               r49.4<1>:d    r30.0<0;1,0>:d    9:w               {Compacted}
(W)     shl (1|M0)               r2.0<1>:d     r49.3<0;1,0>:d    5:w               {Compacted,I@5}
(W)     shl (1|M0)               r9.0<1>:d     r6.2<0;1,0>:d     7:w               {Compacted,I@5}
(W)     shl (1|M0)               r14.0<1>:d    r49.3<0;1,0>:d    7:w               {Compacted,$5.src}
(W)     add3 (1|M0)              r6.2<1>:d     r32.0<0;0>:d      r30.0<0;0>:d      -2:w              
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r49.3<0;1,0>:ud   r32.0<0;1,0>:ud 
(W)     and (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     -128:w               {Compacted,I@5}
        add (8|M0)               r13.0<1>:d    r9.0<0;1,0>:d     r31.0<1;1,0>:d   {Compacted,I@5}
        add (8|M0)               r16.0<1>:d    r14.0<0;1,0>:d    r31.0<1;1,0>:d   {Compacted,I@5}
(W)     shl (1|M0)               r9.0<1>:d     r6.3<0;1,0>:d     7:w               {Compacted}
(W)     shl (1|M0)               r15.0<1>:d    r6.2<0;1,0>:d     7:w               {Compacted,I@6}
        sync.nop                             null                             {Compacted,$8.src}
        add (8|M0)               r10.0<1>:d    r3.0<0;1,0>:d     r31.0<1;1,0>:d   {Compacted,I@5}
        shl (8|M0)               r11.0<1>:d    r13.0<1;1,0>:d    2:w               {Compacted,I@5}
        shr (8|M0)               r13.0<1>:ud   r13.0<1;1,0>:ud   30:w              
(W)     add3 (1|M0)              r6.3<1>:d     r32.0<0;0>:d      r30.0<0;0>:d      -1:w              
        add (8|M0)               r17.0<1>:d    r15.0<0;1,0>:d    r31.0<1;1,0>:d   {Compacted,I@5}
        shl (8|M0)               r7.0<1>:d     r10.0<1;1,0>:d    2:w               {Compacted,I@5}
        shr (8|M0)               r10.0<1>:ud   r10.0<1;1,0>:ud   30:w              
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r6.2<0;1,0>:ud    r32.0<0;1,0>:ud 
(W)     shl (1|M0)               r19.0<1>:d    r6.3<0;1,0>:d     7:w               {Compacted,I@5}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r6.3<0;1,0>:ud    r32.0<0;1,0>:ud 
        addc (8|M0)              r8.0<1>:ud    r7.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (8|M0)               r7.0<1>:d     r16.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               acc2.0<1>:ud  r16.0<1;1,0>:ud   30:w              
        add (8|M0)               r21.0<1>:d    r19.0<0;1,0>:d    r31.0<1;1,0>:d   {Compacted,I@5}
(W)     shl (1|M0)               r49.5<1>:d    r29.8<0;1,0>:ub   2:w              
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,F@1}
        addc (8|M0)              r2.0<1>:ud    r11.0<1;1,0>:ud   r30.1<0;1,0>:ud  {AccWrEn,Compacted}
(W)     mov (1|M0)               r49.6<1>:d    r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r49.7<1>:d    r4.1<0;1,0>:d                   
        shl (8|M0)               r80.0<1>:d    r31.0<1;1,0>:d    2:w               {Compacted}
        add3 (8|M0)              r66.1<2>:ud   r12.0<1;0>:ud     r10.0<1;0>:ud     r4.7<0>:ud       {I@5}
        add (8|M0)               r12.0<1>:d    r9.0<0;1,0>:d     r31.0<1;1,0>:d   {Compacted}
        add3 (8|M0)              r3.0<1>:ud    acc0.0<1;0>:ud    r13.0<1;0>:ud     r30.2<0>:ud     
        addc (8|M0)              r10.0<1>:ud   r7.0<1;1,0>:ud    r30.4<0;1,0>:ud  {AccWrEn,Compacted}
(W)     shl (1|M0)               r9.0<1>:d     r6.4<0;1,0>:d     7:w               {Compacted}
        mov (8|M0)               r66.0<2>:d    r8.0<1;1,0>:d                   
        shl (8|M0)               r11.0<1>:d    r12.0<1;1,0>:d    2:w               {Compacted,I@5}
        shr (8|M0)               acc4.0<1>:ud  r12.0<1;1,0>:ud   30:w              
        add3 (8|M0)              r8.0<1>:ud    acc0.0<1;0>:ud    acc2.0<1;0>:ud    r30.5<0>:ud     
        shl (8|M0)               r7.0<1>:d     r17.0<1;1,0>:d    2:w               {Compacted}
        add (8|M0)               r20.0<1>:d    r9.0<0;1,0>:d     r31.0<1;1,0>:d   {Compacted,I@6}
        addc (8|M0)              r13.0<1>:ud   r11.0<1;1,0>:ud   r30.1<0;1,0>:ud  {AccWrEn,Compacted,I@5}
        shr (8|M0)               acc2.0<1>:ud  r17.0<1;1,0>:ud   30:w              
(f1.1)  sel (8|M0)               r68.0<2>:d    r10.0<1;1,0>:d    r2.0<1;1,0>:d   
(f1.1)  sel (8|M0)               r68.1<2>:d    r8.0<1;1,0>:d     r3.0<1;1,0>:d    {I@6}
        shl (8|M0)               r11.0<1>:d    r20.0<1;1,0>:d    2:w               {Compacted,I@5}
        add3 (8|M0)              r14.0<1>:ud   acc0.0<1;0>:ud    acc4.0<1;0>:ud    r30.2<0>:ud     
        addc (8|M0)              r16.0<1>:ud   r7.0<1;1,0>:ud    r30.4<0;1,0>:ud  {AccWrEn,Compacted}
        shr (8|M0)               acc4.0<1>:ud  r20.0<1;1,0>:ud   30:w              
        shl (8|M0)               r7.0<1>:d     r21.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               acc6.0<1>:ud  r21.0<1;1,0>:ud   30:w              
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r30.3<0;1,0>:ud   r32.0<0;1,0>:ud 
        add3 (8|M0)              r18.0<1>:ud   acc0.0<1;0>:ud    acc2.0<1;0>:ud    r30.5<0>:ud     
        addc (8|M0)              r12.0<1>:ud   r11.0<1;1,0>:ud   r30.1<0;1,0>:ud  {AccWrEn,Compacted,I@7}
        mov (8|M0)               r2.0<1>:d     r1.0<1;1,0>:uw                  
(f1.0)  sel (8|M0)               r70.0<2>:d    r16.0<1;1,0>:d    r13.0<1;1,0>:d   {I@7}
        shl (8|M0)               r81.0<1>:d    r39.0<1;1,0>:d    2:w               {Compacted}
(W)     mov (1|M0)               r53.1<1>:f    0x3E2AAAAB:f                              
        add3 (8|M0)              r15.0<1>:ud   acc0.0<1;0>:ud    acc4.0<1;0>:ud    r30.2<0>:ud     
        addc (8|M0)              r17.0<1>:ud   r7.0<1;1,0>:ud    r30.4<0;1,0>:ud  {AccWrEn,Compacted,I@7}
(f1.1)  sel (8|M0)               r74.0<2>:d    r36.0<1;1,0>:d    r34.0<1;1,0>:d  
(W)     mov (1|M0)               r54.2<1>:f    0.5:f                               {Compacted}
(W)     mov (1|M0)               r53.2<1>:f    8.333332e-03:f                              
(W)     mov (1|M0)               r53.3<1>:f    0xB95009D4:f                              
        add3 (8|M0)              r22.0<1>:ud   acc0.0<1;0>:ud    acc6.0<1;0>:ud    r30.5<0>:ud     
(f0.1)  sel (8|M0)               r72.0<2>:d    r17.0<1;1,0>:d    r12.0<1;1,0>:d   {I@3}
(W)     mov (1|M0)               r53.4<1>:f    2.725e-06:f                              
(W)     mov (1|M0)               r53.5<1>:f    1.589691e-10:f                              
(W)     mov (1|M0)               r53.6<1>:f    -2.505076e-08:f                              
(W)     mov (1|M0)               r53.7<1>:f    0x27C234C4:f                              
(W)     mov (1|M0)               r54.3<1>:f    0x33A22168:f                              
(W)     mov (1|M0)               r54.4<1>:f    0x3FC90FDA:f                              
(W)     mov (1|M0)               r56.2<1>:f    0x3F22F983:f                              
(W)     mov (1|M0)               r54.5<1>:f    0x3D2AAAAB:f                              
(W)     mov (1|M0)               r54.6<1>:f    0xBAB60B60:f                              
(W)     mov (1|M0)               r54.7<1>:f    2.48006e-05:f                              
(W)     mov (1|M0)               r55.1<1>:f    0xB492923A:f                              
(W)     mov (1|M0)               r56.3<1>:f    0xAD47D74E:f                              
(W)     mov (1|M0)               r55.2<1>:f    0x310F74F6:f                              
(W)     mov (1|M0)               r55.3<1>:d    31:w                              
(W)     mov (1|M0)               r56.4<1>:f    0x800000:f                               {Compacted}
(W)     mov (1|M0)               r55.4<1>:f    -1.666666e-01:f                              
(W)     mov (1|M0)               r55.5<1>:f    0x3C08876A:f                              
(W)     mov (1|M0)               r55.6<1>:f    0x362EDEF8:f                              
(W)     mov (1|M0)               r55.7<1>:f    0xB94FB7FF:f                              
(W)     mov (1|M0)               r56.5<1>:f    -5.126688e-12:f                              
(W)     mov (1|M0)               r58.2<1>:f    0xB4222000:f                              
(W)     mov (1|M0)               r56.6<1>:f    -9.675026e-04:f                              
(W)     mov (1|M0)               r58.3<1>:f    -3.140625e+00:f                              
(W)     mov (1|M0)               r56.7<1>:f    0.5:f                               {Compacted}
(W)     mov (1|M0)               r57.1<1>:f    0x3EA2F983:f                              
(W)     mov (1|M0)               r57.2<1>:f    0x4B400000:f                               {Compacted}
(f1.0)  sel (8|M0)               r70.1<2>:d    r18.0<1;1,0>:d    r14.0<1;1,0>:d  
        shl (8|M0)               r76.0<1>:d    r2.0<1;1,0>:d     2:w               {Compacted}
        shr (8|M0)               r77.0<1>:ud   r2.0<1;1,0>:ud    30:w              
(f1.1)  sel (8|M0)               r74.1<2>:d    r37.0<1;1,0>:d    r35.0<1;1,0>:d  
(f0.1)  sel (8|M0)               r72.1<2>:d    r22.0<1;1,0>:d    r15.0<1;1,0>:d   {I@7}
L9688:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r30.6<0;1,0>:ud   0x4:uw             
(W)     and (1|M0)               r57.3<1>:d    r30.6<0;1,0>:d    1:w              
(f0.1)  goto (8|M0)                          L9864                  L9864                
L9736:
        sync.nop                             null                             {Compacted,$7.src}
        send.ugm (8|M0)          r2       r68     null:0  0x0            0x04100580           {A@6,$11} // wr:2+0, rd:1; load.ugm.d32.a64
        send.ugm (8|M0)          r3       r70     null:0  0x0            0x04100580           {$12} // wr:2+0, rd:1; load.ugm.d32.a64
        send.ugm (8|M0)          r7       r72     null:0  0x0            0x04100580           {A@4,$13} // wr:2+0, rd:1; load.ugm.d32.a64
        send.ugm (8|M0)          r8       r74     null:0  0x0            0x04100580           {$14} // wr:2+0, rd:1; load.ugm.d32.a64
        add (8|M0)               acc0.0<1>:f   r2.0<1;1,0>:f     0.0:f               {Compacted,$11.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,$12.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,$13.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,$14.dst}
        mul (8|M0)               r78.0<1>:f    acc0.0<1;1,0>:f   0.25:f               {Compacted}
        goto (8|M0)                          L9864                  L10016                
L9864:
        join (8|M0)                          L10016                                
L9880:
        sync.nop                             null                             {Compacted,$7.src}
(W)     shl (1|M0)               r2.0<1>:d     r30.6<0;1,0>:d    7:w               {Compacted,F@5}
(W)     or (1|M0)                r3.0<1>:d     r2.0<0;1,0>:d     r49.4<0;1,0>:d   {Compacted,A@1}
        add (8|M0)               r8.0<1>:d     r3.0<0;1,0>:d     r31.0<1;1,0>:d   {Compacted,A@1}
        shl (8|M0)               r7.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        addc (8|M0)              r9.0<1>:ud    r7.0<1;1,0>:ud    r49.6<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($8,$10)                
        add3 (8|M0)              r10.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r49.7<0>:ud      {I@1}
        mov (8|M0)               r10.0<2>:d    r9.0<1;1,0>:d                   
        send.ugm (8|M0)          r78      r10     null:0  0x0            0x04100580           {A@1,$15} // wr:2+0, rd:1; load.ugm.d32.a64
L10016:
        join (8|M0)                          L15336                                
L10032:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$7.src}
        sync.nop                             null                             {Compacted,$15.dst}
        mul (8|M0)               r2.0<1>:f     r78.0<1;1,0>:f    r78.0<1;1,0>:f   {Compacted,I@1}
        mov (8|M0)               r8.0<1>:w     0x76543210:v                              
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {F@1}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r8.0<1;1,0>:w     0:w               {I@2}
(W)     add (4|M0)               r7.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r6.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r79.0<1>:f    r6.2<0;1,0>:f     r6.3<0;1,0>:f    {F@1}
(~f1.0) goto (8|M0)                          L10224                  L10224                
L10192:
(W)     shl (1|M0)               r2.0<1>:d     r57.3<0;1,0>:d    6:w               {Compacted}
(W)     add (1|M0)               r3.0<1>:d     r49.5<0;1,0>:d    r2.0<0;1,0>:d    {Compacted,I@1}
(W)     send.slm (1|M0)          null     r3      r79:1   0x0            0x02008504           {A@1,$0} // wr:1+1, rd:0; store.slm.d32x1t.a32
L10224:
        join (8|M0)                          L15336                                
L10240:
(W)     send.slm (1|M0)          r2       r29     null:0  0x0            0x0210001F           {$1} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$0.src}
(W)     mov (2|M0)               r3.10<1>:ub   r29.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$1.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$2} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     shl (1|M0)               r6.2<1>:d     r57.3<0;1,0>:d    6:w              
(W&f0.1) sel (1|M0)              r6.3<1>:d     r5.0<0;1,0>:d     r5.2<0;1,0>:d   
(W&f0.1) sel (1|M0)              r8.4<1>:d     r5.1<0;1,0>:d     r5.3<0;1,0>:d   
(W)     shl (1|M0)               r58.4<1>:d    r57.3<0;1,0>:d    9:w              
(W)     mov (1|M0)               r7.0<1>:ud    r6.2<0;1,0>:ud                   {I@4}
        addc (8|M0)              r9.0<1>:ud    r76.0<1;1,0>:ud   r6.3<0;1,0>:ud   {AccWrEn,Compacted,I@4}
        sync.nop                             null                             {Compacted,$10.src}
(W)     add (1|M0)               r11.0<1>:d    r6.2<0;1,0>:d     16:w               {Compacted,$8.src}
(W)     add (1|M0)               r17.0<1>:d    r6.2<0;1,0>:d     48:w               {Compacted}
(W)     send.slm (1|M0)          r8       r7      null:0  0x0            0x0210B500           {A@4,$3} // wr:1+0, rd:1; load.slm.d32x4t.a32
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     send.slm (1|M0)          r14      r11     null:0  0x0            0x0210B500           {A@3,$4} // wr:1+0, rd:1; load.slm.d32x4t.a32
(W)     add (1|M0)               r7.0<1>:d     r6.2<0;1,0>:d     32:w               {Compacted,$3.src}
        sync.nop                             null                             {Compacted,$3.dst}
        add3 (8|M0)              r12.1<2>:ud   r10.0<1;0>:ud     r77.0<1;0>:ud     r8.4<0>:ud       {I@2}
        mov (8|M0)               r12.0<2>:d    r9.0<1;1,0>:d                   
(W)     send.slm (1|M0)          r16      r7      null:0  0x0            0x0210B500           {A@3,$6} // wr:1+0, rd:1; load.slm.d32x4t.a32
        sync.nop                             null                             {Compacted,$2.src}
        send.ugm (8|M0)          r3       r12     null:0  0x0            0x04100580           {A@1,$11} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$11.src}
(W)     send.slm (1|M0)          r12      r17     null:0  0x0            0x0210B500           {$12} // wr:1+0, rd:1; load.slm.d32x4t.a32
(W)     add (1|M0)               r2.0<1>:f     r8.0<0;1,0>:f     0.0:f               {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
(W)     add (1|M0)               r11.1<1>:f    r2.0<0;1,0>:f     r8.1<0;1,0>:f    {F@1}
        sync.nop                             null                             {Compacted,$4.dst}
(W)     add (1|M0)               r14.4<1>:f    r11.1<0;1,0>:f    r8.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r15.0<1>:f    r14.4<0;1,0>:f    r8.3<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.3<1>:f     r15.0<0;1,0>:f    r14.0<0;1,0>:f   {Compacted,F@1}
        sync.nop                             null                             {Compacted,$6.src}
(W)     add (1|M0)               r7.1<1>:f     r6.3<0;1,0>:f     r14.1<0;1,0>:f   {F@1}
(W)     add (1|M0)               r10.0<1>:f    r7.1<0;1,0>:f     r14.2<0;1,0>:f   {F@1}
(W)     add (1|M0)               r9.0<1>:f     r10.0<0;1,0>:f    r14.3<0;1,0>:f   {Compacted,F@1}
        sync.nop                             null                             {Compacted,$6.dst}
(W)     add (1|M0)               r16.4<1>:f    r9.0<0;1,0>:f     r16.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r2.0<1>:f     r16.4<0;1,0>:f    r16.1<0;1,0>:f   {F@1}
(W)     add (1|M0)               r11.0<1>:f    r2.0<0;1,0>:f     r16.2<0;1,0>:f   {Compacted,F@1}
        add3 (8|M0)              r2.0<1>:d     r58.4<0;0>:d      r80.0<1;0>:d      128:w               {F@1}
(W)     add (1|M0)               r8.0<1>:f     r11.0<0;1,0>:f    r16.3<0;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$12.dst}
(W)     add (1|M0)               r12.4<1>:f    r8.0<0;1,0>:f     r12.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r13.0<1>:f    r12.4<0;1,0>:f    r12.1<0;1,0>:f   {F@1}
(W)     add (1|M0)               r15.0<1>:f    r13.0<0;1,0>:f    r12.2<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r18.0<1>:f    r15.0<0;1,0>:f    r12.3<0;1,0>:f   {Compacted,F@1}
(W)     mul (1|M0)               r7.0<1>:f     r18.0<0;1,0>:f    0.0078125:f               {Compacted,F@1}
        sync.nop                             null                             {Compacted,$5.dst}
(W)     add (1|M0)               r10.0<1>:f    r7.0<0;1,0>:f     r33.0<0;1,0>:f   {Compacted,F@1}
(W)     math.rsqt (1|M0)         r9.0<1>:f     r10.0<0;1,0>:f                   {@1,$13}
        mul (8|M0)               acc0.0<1>:f   r78.0<1;1,0>:f    r9.0<0;1,0>:f    {Compacted,$13.dst}
        sync.nop                             null                             {Compacted,$9.src}
        mul (8|M0)               r82.0<1>:f    acc0.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,$11.dst}
        send.slm (8|M0)          null     r2      r82:1   0x0            0x02000504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32.a32
(W)     send.slm (1|M0)          r8       r29     null:0  0x0            0x0210001F           {$14} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r11.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r11.10<1>:ub  r29.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r8.0<1;1,0>:ud                   {$14.dst}
(W)     send.gtwy (1|M0)         null     r11     null:0  0x0            0x02000004           {A@2,$8} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     mov (1|M0)               f1.1<1>:uw    r57.12<0;1,0>:uw                
(~f1.1) goto (8|M0)                          L15064                  L15064                
L11032:
(W&f0.1) sel (1|M0)              r2.0<1>:d     r30.3<0;1,0>:d    r49.3<0;1,0>:d   {$7.src}
(W)     mov (1|M0)               r3.0<1>:f     r2.0<0;1,0>:ud                   {Compacted,I@1}
        mul (8|M0)               r94.0<1>:f    r40.0<1;1,0>:f    r3.0<0;1,0>:f    {Compacted,F@1}
        cmp (8|M0)    (gt)f1.1   null<1>:f     (abs)r94.0<1;1,0>:f  10000.0:f            {F@1}
        mov (8|M0)               r83.0<1>:f    (abs)r94.0<1;1,0>:f              {Compacted}
(f1.1)  goto (8|M0)                          L11464                  L11464                
L11104:
        mad (8|M0)               r2.0<1>:f     r57.2<0;0>:f      (abs)r94.0<1;0>:f  r57.1<0>:f     
        add (8|M0)               acc0.0<1>:f   r2.0<1;1,0>:f     0xCB400000:f               {Compacted,F@1}
        shl (8|M0)               r8.0<1>:d     r2.0<1;1,0>:d     31:w               {Compacted}
        mad (8|M0)               acc1.0<1>:f   (abs)r94.0<1;0>:f  acc0.0<1;0>:f    r58.3<0>:f      
        mad (8|M0)               r12.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r56.6<0>:f      
        bfn.0xEA (8|M0)          r2.0<1>:ud    r56.7<0;0>:ud     r12.0<1;0>:ud     r42.0<0>:ud      {F@1} // s0|s1&s2
        mad (8|M0)               acc1.0<1>:f   r12.0<1;0>:f      acc0.0<1;0>:f     r58.2<0>:f       {Compacted}
        add (8|M0)               acc2.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,I@1}
        mad (8|M0)               r7.0<1>:f     acc1.0<1;0>:f     acc0.0<1;0>:f     r56.5<0>:f      
        mad (8|M0)               acc0.0<1>:f   (abs)r94.0<1;0>:f  acc2.0<1;0>:f    r58.3<0>:f      
        mul (8|M0)               r13.0<1>:f    r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@2}
        xor (8|M0)               r10.0<1>:d    r8.0<1;1,0>:d     r7.0<1;1,0>:d    {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r56.6<0>:f      
        mad (8|M0)               acc1.0<1>:f   r55.7<0;0>:f      r13.0<1;0>:f      r55.6<0>:f       {Compacted,F@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r58.2<0>:f      
        mad (8|M0)               acc1.0<1>:f   r55.5<0;0>:f      acc1.0<1;0>:f     r13.0<1>:f       {Compacted}
        mad (8|M0)               r20.0<1>:f    acc0.0<1;0>:f     acc2.0<1;0>:f     r56.5<0>:f      
        mad (8|M0)               acc0.0<1>:f   r55.4<0;0>:f      acc1.0<1;0>:f     r13.0<1>:f       {Compacted}
        mul (8|M0)               r21.0<1>:f    r20.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted,F@2}
        mul (8|M0)               acc0.0<1>:f   r13.0<1;1,0>:f    acc0.0<1;1,0>:f 
        bfn.0x78 (8|M0)          acc2.0<1>:ud  r12.0<1;0>:ud     r42.0<0;0>:ud     r20.0<1>:ud      // (~s0|~s1)^~s2
        mad (8|M0)               acc1.0<1>:f   r55.7<0;0>:f      r21.0<1;0>:f      r55.6<0>:f       {Compacted,F@2}
        mad (8|M0)               r16.0<1>:f    r10.0<1;0>:f      acc0.0<1;0>:f     r10.0<1>:f       {Compacted,I@2}
        bfn.0x96 (8|M0)          r7.0<1>:ud    acc2.0<1;0>:ud    r8.0<1;0>:ud      r42.0<0>:ud      // s0^s1^s2
        mad (8|M0)               acc0.0<1>:f   r55.5<0;0>:f      acc1.0<1;0>:f     r21.0<1>:f       {Compacted}
        bfn.0x78 (8|M0)          r85.0<1>:ud   r94.0<1;0>:ud     r42.0<0;0>:ud     r16.0<1>:ud      {F@2} // (~s0|~s1)^~s2
        mad (8|M0)               acc0.0<1>:f   r55.4<0;0>:f      acc0.0<1;0>:f     r21.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r21.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r84.0<1>:f    r7.0<1;0>:f       acc0.0<1;0>:f     r7.0<1>:f        {Compacted,I@2}
        goto (8|M0)                          L11464                  L14976                
L11464:
        join (8|M0)                          L14976                                
L11480:
        bfn.0xF8 (8|M0)          r2.0<1>:ud    r83.0<1;0>:ud     r42.1<0;0>:ud     r56.4<0>:ud      // s0&s1|s2
        shr (8|M0)               r8.0<1>:ud    r83.0<1;1,0>:ud   23:w              
(W)     mov (1|M0)               r6.4<1>:hf    -qnan(0x1E0):hf                             
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x63AB:uw              {A@2}
        mach (8|M0)              r3.0<1>:d     r2.0<1;1,0>:d     -28220501:d              
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x63AB:uw             
        mach (8|M0)              r7.0<1>:d     r2.0<1;1,0>:ud    0xFE5163AB:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x9041:uw             
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:d     1011060801:d              
        addc (8|M0)              r10.0<1>:ud   r9.0<1;1,0>:ud    r7.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$8.src}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x9041:uw             
        mach (8|M0)              r12.0<1>:d    r2.0<1;1,0>:ud    0x3C439041:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x9599:uw             
        mach (8|M0)              r14.0<1>:d    r2.0<1;1,0>:d     -614296167:d              
        add (8|M0)               r13.0<1>:d    r12.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@3}
        addc (8|M0)              r15.0<1>:ud   r13.0<1;1,0>:ud   r14.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x9599:uw             
        mach (8|M0)              r17.0<1>:d    r2.0<1;1,0>:ud    0xDB629599:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0xDDC0:uw             
        mach (8|M0)              r7.0<1>:d     r2.0<1;1,0>:d     -181084736:d              
        add (8|M0)               r18.0<1>:d    r17.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@3}
        add (8|M0)               r16.0<1>:d    -r8.0<1;1,0>:d    24:w               {Compacted}
        addc (8|M0)              r19.0<1>:ud   r18.0<1;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        and (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    31:w               {Compacted,I@2}
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0xDDC0:uw             
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:ud    0xF534DDC0:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x57D1:uw             
        mach (8|M0)              r13.0<1>:d    r2.0<1;1,0>:d     -64530479:d              
        add (8|M0)               r12.0<1>:d    r9.0<1;1,0>:d     r20.0<1;1,0>:d   {Compacted,I@3}
        addc (8|M0)              r21.0<1>:ud   r12.0<1;1,0>:ud   r13.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x57D1:uw             
        mach (8|M0)              r14.0<1>:d    r2.0<1;1,0>:ud    0xFC2757D1:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x1529:uw             
        mach (8|M0)              r7.0<1>:d     r2.0<1;1,0>:d     1313084713:d              
        add (8|M0)               r17.0<1>:d    r14.0<1;1,0>:d    r22.0<1;1,0>:d   {Compacted,I@3}
        addc (8|M0)              r23.0<1>:ud   r17.0<1;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        add (8|M0)               r17.0<1>:d    r8.0<1;1,0>:d     -120:w               {Compacted}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x1529:uw             
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r17.0<1;1,0>:ud   0x1F:uw              {I@3}
        and (8|M0)               acc4.0<1>:d   r17.0<1;1,0>:d    31:w               {Compacted}
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:ud    0x4E441529:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x836E:uw             
        mach (8|M0)              r12.0<1>:d    r2.0<1;1,0>:d     -1560706194:d              
        add (8|M0)               r18.0<1>:d    r9.0<1;1,0>:d     r24.0<1;1,0>:d   {Compacted,I@3}
(f1.1)  sel (8|M0)               r27.0<1>:d    r19.0<1;1,0>:d    r21.0<1;1,0>:d  
(f1.1)  sel (8|M0)               r28.0<1>:d    r15.0<1;1,0>:d    r19.0<1;1,0>:d  
(f1.1)  sel (8|M0)               r9.0<1>:d     r21.0<1;1,0>:d    r23.0<1;1,0>:d  
        addc (8|M0)              r25.0<1>:ud   r18.0<1;1,0>:ud   r12.0<1;1,0>:ud  {AccWrEn,Compacted,I@4}
(f1.1)  sel (8|M0)               r18.0<1>:d    r3.0<1;1,0>:d     r10.0<1;1,0>:d  
(f1.1)  sel (8|M0)               r12.0<1>:d    r10.0<1;1,0>:d    r15.0<1;1,0>:d  
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x836E:uw             
(f1.1)  sel (8|M0)               r7.0<1>:d     r23.0<1;1,0>:d    r25.0<1;1,0>:d   {I@5}
        mach (8|M0)              r13.0<1>:d    r2.0<1;1,0>:ud    0xA2F9836E:ud              {AccWrEn}
(f1.1)  sel (8|M0)               acc2.0<1>:d   r6.4<0;1,0>:w     0:w               {F@1}
        add (8|M0)               r14.0<1>:d    r13.0<1;1,0>:d    r26.0<1;1,0>:d   {Compacted,I@2}
        add3 (8|M0)              r13.0<1>:d    acc2.0<1;0>:d     r8.0<1;0>:d       -120:w              
(f1.1)  mov (8|M0)               r14.0<1>:f    r25.0<1;1,0>:f                   {I@2}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r13.0<1;1,0>:ud   0x1F:uw              {I@1}
(f1.0)  sel (8|M0)               acc6.0<1>:d   r6.4<0;1,0>:w     0:w              
(f1.0)  mov (8|M0)               r14.0<1>:f    r7.0<1;1,0>:f                   
(f1.0)  mov (8|M0)               r7.0<1>:f     r9.0<1;1,0>:f                   
(f1.0)  mov (8|M0)               r9.0<1>:f     r27.0<1;1,0>:f                  
(f1.0)  mov (8|M0)               r27.0<1>:f    r28.0<1;1,0>:f                  
        add3 (8|M0)              r3.0<1>:d     acc6.0<1;0>:d     acc2.0<1;0>:d     r17.0<1>:d      
(~f1.0) mov (8|M0)               r18.0<1>:f    r12.0<1;1,0>:f                  
(f1.0)  mov (8|M0)               r28.0<1>:f    r12.0<1;1,0>:f                  
(W)     mov (1|M0)               r17.0<1>:f    0.5:f                               {Compacted,I@1}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r3.0<1;1,0>:ud    0x1F:uw              {F@7}
(f1.1)  sel (8|M0)               acc2.0<1>:d   r6.4<0;1,0>:w     0:w              
(f1.1)  mov (8|M0)               r14.0<1>:f    r7.0<1;1,0>:f                    {F@6}
(f1.1)  mov (8|M0)               r7.0<1>:f     r9.0<1;1,0>:f                    {F@6}
(f1.1)  mov (8|M0)               r9.0<1>:f     r27.0<1;1,0>:f                   {F@6}
(~f1.1) mov (8|M0)               r18.0<1>:f    r28.0<1;1,0>:f                   {F@5}
        add3 (8|M0)              r10.0<1>:d    acc2.0<1;0>:d     acc6.0<1;0>:d     r13.0<1>:d      
(f1.1)  mov (8|M0)               r27.0<1>:f    r28.0<1;1,0>:f                  
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x1F:uw              {I@1}
(f1.0)  sel (8|M0)               r11.0<1>:d    r7.0<1;1,0>:d     r14.0<1;1,0>:d   {F@4}
(f1.0)  sel (8|M0)               r12.0<1>:d    r9.0<1;1,0>:d     r7.0<1;1,0>:d    {F@3}
(f1.0)  sel (8|M0)               r15.0<1>:d    r6.4<0;1,0>:w     0:w              
(f1.0)  sel (8|M0)               r2.0<1>:d     r27.0<1;1,0>:d    r9.0<1;1,0>:d    {F@1}
(f1.0)  sel (8|M0)               r3.0<1>:d     r18.0<1;1,0>:d    r27.0<1;1,0>:d  
        shl (8|M0)               r21.0<1>:d    r11.0<1;1,0>:d    acc4.0<1;1,0>:d  {I@5}
        shr (8|M0)               r22.0<1>:ud   r12.0<1;1,0>:ud   r16.0<1;1,0>:d   {I@5}
        cmp (8|M0)    (eq)f1.1   null<1>:d     r15.0<1;1,0>:d    -r10.0<1;1,0>:d  {I@5}
        shl (8|M0)               r13.0<1>:d    r12.0<1;1,0>:d    acc4.0<1;1,0>:d 
        shr (8|M0)               r14.0<1>:ud   r2.0<1;1,0>:ud    r16.0<1;1,0>:d   {I@6}
        shr (8|M0)               r16.0<1>:ud   r3.0<1;1,0>:ud    r16.0<1;1,0>:d   {I@6}
        or (8|M0)                r21.0<1>:d    r21.0<1;1,0>:d    r22.0<1;1,0>:d   {Compacted,I@5}
        shl (8|M0)               r20.0<1>:d    r2.0<1;1,0>:d     acc4.0<1;1,0>:d 
        or (8|M0)                r13.0<1>:d    r13.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted,I@4}
(f1.1)  mov (8|M0)               r13.0<1>:f    r12.0<1;1,0>:f                   {I@1}
(f1.1)  sel (8|M0)               r7.0<1>:d     r11.0<1;1,0>:d    r21.0<1;1,0>:d  
        or (8|M0)                r20.0<1>:d    r20.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted}
(f1.1)  mov (8|M0)               r20.0<1>:f    r2.0<1;1,0>:f                    {I@1}
        shr (8|M0)               acc2.0<1>:ud  r13.0<1;1,0>:ud   30:w               {F@2}
        shr (8|M0)               r8.0<1>:ud    r7.0<1;1,0>:ud    29:w              
        shl (8|M0)               r9.0<1>:d     r7.0<1;1,0>:d     2:w               {Compacted}
        shl (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               acc4.0<1>:ud  r20.0<1;1,0>:ud   30:w               {F@1}
        shl (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    2:w               {Compacted}
        and (8|M0)               acc6.0<1>:d   r8.0<1;1,0>:d     1:w               {Compacted,I@5}
        shl (8|M0)               r10.0<1>:d    r8.0<1;1,0>:d     31:w               {Compacted}
        mov (8|M0)               r24.0<1>:d    -acc6.0<1;1,0>:d                
        bfn.0x1E (8|M0)          r14.0<1>:ud   r9.0<1;0>:ud      acc2.0<1;0>:ud    r24.0<1>:ud      {I@1} // (s0|s1)^s2
        bfn.0x1E (8|M0)          r11.0<1>:ud   r13.0<1;0>:ud     acc4.0<1;0>:ud    r24.0<1>:ud      // (s0|s1)^s2
        xor (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    r24.0<1;1,0>:d   {Compacted}
        lzd (8|M0)               r2.0<1>:ud    r14.0<1;1,0>:ud                  {I@3}
        add (8|M0)               acc2.0<1>:d   r2.0<1;1,0>:d     1:w               {Compacted,I@1}
        bfn.0x78 (8|M0)          r15.0<1>:ud   r2.0<1;0>:ud      r55.3<0;0>:ud     r55.3<0>:ud      // (~s0|~s1)^~s2
        shl (8|M0)               r9.0<1>:d     r2.0<1;1,0>:d     23:w               {Compacted}
        and (8|M0)               acc2.0<1>:d   acc2.0<1;1,0>:d   31:w              
        shr (8|M0)               r16.0<1>:ud   r11.0<1;1,0>:ud   r15.0<1;1,0>:d   {I@3}
        shr (8|M0)               r20.0<1>:ud   r20.0<1;1,0>:ud   r15.0<1;1,0>:d  
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    acc2.0<1;1,0>:d 
        shl (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    acc2.0<1;1,0>:d 
        or (8|M0)                r14.0<1>:d    r14.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@2}
        or (8|M0)                r8.0<1>:d     r11.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted,I@2}
        shr (8|M0)               r13.0<1>:ud   r14.0<1;1,0>:ud   9:w               {I@2}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    23:w               {Compacted}
        shr (8|M0)               r18.0<1>:ud   r8.0<1;1,0>:ud    9:w               {I@3}
        add (8|M0)               acc2.0<1>:d   r13.0<1;1,0>:d    -r9.0<1;1,0>:d   {I@3}
(W)     mov (1|M0)               r9.0<1>:f     -4.056482e+31:f                               {Compacted,I@1}
        or (8|M0)                r14.0<1>:d    r14.0<1;1,0>:d    r18.0<1;1,0>:d   {Compacted}
        add3 (8|M0)              r21.0<1>:d    acc2.0<1;0>:d     r10.0<1;0>:d      r17.0<0>:d      
(W)     mov (1|M0)               r13.0<1>:f    1.0:f                               {Compacted}
        lzd (8|M0)               r16.0<1>:ud   r14.0<1;1,0>:ud                  {I@2}
        mul (8|M0)               acc2.0<1>:f   r21.0<1;1,0>:f    0x3FC90FDA:f               {I@2}
        add (8|M0)               acc4.0<1>:d   r16.0<1;1,0>:d    1:w               {Compacted,I@1}
        bfn.0x78 (8|M0)          r11.0<1>:ud   r16.0<1;0>:ud     r55.3<0;0>:ud     r55.3<0>:ud      // (~s0|~s1)^~s2
        add3 (8|M0)              r19.0<1>:d    r2.0<1;0>:d       r16.0<1;0>:d      1:w              
        mad (8|M0)               acc3.0<1>:f   -acc2.0<1;0>:f    r21.0<1;0>:f      r54.4<0>:f      
        shr (8|M0)               r2.0<1>:ud    r7.0<1;1,0>:ud    30:w              
        and (8|M0)               acc4.0<1>:d   acc4.0<1;1,0>:d   31:w              
        shr (8|M0)               r11.0<1>:ud   r8.0<1;1,0>:ud    r11.0<1;1,0>:d   {I@4}
        shl (8|M0)               r19.0<1>:d    r19.0<1;1,0>:d    23:w               {Compacted,I@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r21.0<1;0>:f      r54.3<0>:f       {Compacted}
        add (8|M0)               r87.0<1>:d    acc6.0<1;1,0>:d   r2.0<1;1,0>:d    {I@4}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    acc4.0<1;1,0>:d 
        and (8|M0)    (eq)f1.0   null<1>:d     r87.0<1;1,0>:d    1:w               {I@2}
        or (8|M0)                r14.0<1>:d    r14.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@2}
        shr (8|M0)               r14.0<1>:ud   r14.0<1;1,0>:ud   9:w               {I@1}
        add3 (8|M0)              acc4.0<1>:d   r14.0<1;0>:d      -r19.0<1;0>:d     r9.0<0>:d        {A@1}
        add3 (8|M0)              r17.0<1>:d    acc4.0<1;0>:d     r10.0<1;0>:d      r13.0<0>:d       {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r17.0<1;0>:f      r54.4<0>:f       {Compacted,I@1}
        add (8|M0)               r86.0<1>:f    acc2.0<1;1,0>:f   acc3.0<1;1,0>:f 
        add (8|M0)               acc2.0<1>:f   r86.0<1;1,0>:f    -acc2.0<1;1,0>:f {F@1}
        mul (8|M0)               r95.0<1>:f    r86.0<1;1,0>:f    r86.0<1;1,0>:f   {Compacted}
        add (8|M0)               r88.0<1>:f    acc3.0<1;1,0>:f   -acc2.0<1;1,0>:f
(f1.0)  goto (8|M0)                          L13848                  L13848                
L13592:
        mad (8|M0)               acc0.0<1>:f   r55.2<0;0>:f      r95.0<1;0>:f      r56.3<0>:f       {F@2}
        mov (8|M0)               r3.0<1>:f     (abs)r86.0<1;1,0>:f              {Compacted}
        mad (8|M0)               acc0.0<1>:f   r55.1<0;0>:f      acc0.0<1;0>:f     r95.0<1>:f       {Compacted}
        add (8|M0)               r10.0<1>:d    r3.0<1;1,0>:d     -1050253722:d               {F@2}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r3.0<1;1,0>:ud    0x3F480000:ud             
        add (8|M0)               r7.0<1>:d     r3.0<1;1,0>:d     -16777216:d              
        mad (8|M0)               acc0.0<1>:f   r54.7<0;0>:f      acc0.0<1;0>:f     r95.0<1>:f       {Compacted}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r10.0<1;1,0>:ud   0xAE6667:ud              {I@3}
        mul (8|M0)               acc1.0<1>:f   r88.0<1;1,0>:f    -r86.0<1;1,0>:f  {Compacted}
        mad (8|M0)               acc0.0<1>:f   r54.6<0;0>:f      acc0.0<1;0>:f     r95.0<1>:f       {Compacted}
(f1.1)  sel (8|M0)               r17.0<1>:f    r7.0<1;1,0>:f     0.0:f               {I@2}
        mad (8|M0)               acc0.0<1>:f   r54.5<0;0>:f      acc0.0<1;0>:f     r95.0<1>:f       {Compacted}
(f1.0)  mov (8|M0)               r17.0<1>:ud   0x3E900000:ud                              {F@2}
        mul (8|M0)               acc0.0<1>:f   r95.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   -r17.0<1;0>:f     r95.0<1;0>:f      r54.2<0>:f       {Compacted,I@1}
        add (8|M0)               acc3.0<1>:f   -r17.0<1;1,0>:f   1.0:f               {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r95.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc2.0<1;1,0>:f
        add (8|M0)               r89.0<1>:f    acc3.0<1;1,0>:f   acc0.0<1;1,0>:f 
        goto (8|M0)                          L13848                  L13984                
L13848:
        join (8|M0)                          L13984                                
L13864:
        mad (8|M0)               acc0.0<1>:f   r53.6<0;0>:f      r95.0<1;0>:f      r53.5<0>:f      
        mul (8|M0)               acc1.0<1>:f   r86.0<1;1,0>:f    r95.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r53.4<0;0>:f      acc0.0<1;0>:f     r95.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r53.3<0;0>:f      acc0.0<1;0>:f     r95.0<1>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r53.2<0;0>:f      acc0.0<1;0>:f     r95.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    -acc1.0<1;1,0>:f {F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r88.0<1;0>:f      r54.2<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   -r88.0<1;0>:f     acc0.0<1;0>:f     r95.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r53.1<0>:f      
        add (8|M0)               r89.0<1>:f    r86.0<1;1,0>:f    -acc0.0<1;1,0>:f
L13984:
        join (8|M0)                          L14976                                
L14000:
        shl (8|M0)               r8.0<1>:d     r87.0<1;1,0>:d    30:w               {Compacted}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r83.0<1;1,0>:ud   0x7F7FFFFF:ud             
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r94.0<1;1,0>:f  2.0:f           
        bfn.0x78 (8|M0)          acc0.0<1>:ud  r8.0<1;0>:ud      r42.0<0;0>:ud     r94.0<1>:ud      {A@2} // (~s0|~s1)^~s2
        bfn.0x96 (8|M0)          r2.0<1>:ud    acc0.0<1;0>:ud    r89.0<1;0>:ud     r83.0<1>:ud      // s0^s1^s2
(~f1.0) sel (8|M0)               r85.0<1>:f    r2.0<1;1,0>:f     qnan(0x0):f               {I@1}
(~f1.1) goto (8|M0)                          L14472                  L14472                
L14104:
        mad (8|M0)               acc0.0<1>:f   r54.2<0;0>:f      (abs)r94.0<1;0>:f  r56.2<0>:f     
        rndz (8|M0)              r8.0<1>:f     acc0.0<1;1,0>:f                  {Compacted}
        mul (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     0x3FC90FDA:f               {F@1}
        mul (8|M0)               acc1.0<1>:f   r8.0<1;1,0>:f     0x33A22168:f              
        mul (8|M0)               acc2.0<1>:f   r8.0<1;1,0>:f     0x27C234C4:f              
        mov (8|M0)               r87.0<1>:d    r8.0<1;1,0>:f                    {Compacted}
        add (8|M0)               acc3.0<1>:f   (abs)r94.0<1;1,0>:f  -acc0.0<1;1,0>:f
        mad (8|M0)               acc4.0<1>:f   -acc0.0<1;0>:f    r8.0<1;0>:f       r54.4<0>:f      
        mad (8|M0)               acc5.0<1>:f   -acc1.0<1;0>:f    r8.0<1;0>:f       r54.3<0>:f      
        mad (8|M0)               acc6.0<1>:f   -acc2.0<1;0>:f    r8.0<1;0>:f       r53.7<0>:f      
        add (8|M0)               acc7.0<1>:f   (abs)r94.0<1;1,0>:f  -acc3.0<1;1,0>:f
        mov (8|M0)               r88.0<1>:f    -acc6.0<1;1,0>:f                 {Compacted}
        add (8|M0)               acc0.0<1>:f   acc7.0<1;1,0>:f   -acc0.0<1;1,0>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc4.0<1;1,0>:f
        add (8|M0)               acc0.0<1>:f   acc3.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               acc3.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc3.0<1;1,0>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc5.0<1;1,0>:f
        add (8|M0)               acc0.0<1>:f   acc3.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   -acc2.0<1;1,0>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc2.0<1;1,0>:f
        add (8|M0)               r86.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mul (8|M0)               r95.0<1>:f    r86.0<1;1,0>:f    r86.0<1;1,0>:f   {Compacted,F@1}
L14472:
        join (8|M0)                          L14976                                
L14488:
        and (8|M0)    (eq)f1.1   null<1>:d     r87.0<1;1,0>:d    1:w               {I@2}
(f1.1)  goto (8|M0)                          L14664                  L14664                
L14520:
        mad (8|M0)               acc0.0<1>:f   r53.6<0;0>:f      r95.0<1;0>:f      r53.5<0>:f       {F@1}
        mul (8|M0)               acc1.0<1>:f   r86.0<1;1,0>:f    r95.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r53.4<0;0>:f      acc0.0<1;0>:f     r95.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r53.3<0;0>:f      acc0.0<1;0>:f     r95.0<1>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r53.2<0;0>:f      acc0.0<1;0>:f     r95.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    -acc1.0<1;1,0>:f {F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r88.0<1;0>:f      r54.2<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   -r88.0<1;0>:f     acc0.0<1;0>:f     r95.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r53.1<0>:f      
        add (8|M0)               acc0.0<1>:f   r86.0<1;1,0>:f    -acc0.0<1;1,0>:f
        mov (8|M0)               r90.0<1>:f    -acc0.0<1;1,0>:f                 {Compacted}
        goto (8|M0)                          L14664                  L14920                
L14664:
        join (8|M0)                          L14920                                
L14680:
        mov (8|M0)               r3.0<1>:f     (abs)r86.0<1;1,0>:f              {Compacted}
        mad (8|M0)               acc0.0<1>:f   r55.2<0;0>:f      r95.0<1;0>:f      r56.3<0>:f      
        mul (8|M0)               acc1.0<1>:f   r88.0<1;1,0>:f    -r86.0<1;1,0>:f  {Compacted}
        add (8|M0)               r10.0<1>:d    r3.0<1;1,0>:d     -1050253722:d               {F@3}
        mad (8|M0)               acc0.0<1>:f   r55.1<0;0>:f      acc0.0<1;0>:f     r95.0<1>:f       {Compacted}
        add (8|M0)               r7.0<1>:d     r3.0<1;1,0>:d     -16777216:d              
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r10.0<1;1,0>:ud   0xAE6667:ud              {I@2}
        mad (8|M0)               acc0.0<1>:f   r54.7<0;0>:f      acc0.0<1;0>:f     r95.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r54.6<0;0>:f      acc0.0<1;0>:f     r95.0<1>:f       {Compacted}
(f1.1)  sel (8|M0)               r17.0<1>:f    r7.0<1;1,0>:f     0.0:f               {I@2}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r3.0<1;1,0>:ud    0x3F480000:ud              {F@1}
        mad (8|M0)               acc0.0<1>:f   r54.5<0;0>:f      acc0.0<1;0>:f     r95.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r95.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.1)  mov (8|M0)               r17.0<1>:ud   0x3E900000:ud                             
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r95.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   -r17.0<1;0>:f     r95.0<1;0>:f      r54.2<0>:f       {Compacted,I@1}
        add (8|M0)               acc2.0<1>:f   -r17.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               r90.0<1>:f    acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
L14920:
        join (8|M0)                          L14976                                
L14936:
        shl (8|M0)               r8.0<1>:d     r87.0<1;1,0>:d    30:w               {Compacted}
        bfn.0x78 (8|M0)          r2.0<1>:ud    r8.0<1;0>:ud      r42.0<0;0>:ud     r90.0<1>:ud      {A@1} // (~s0|~s1)^~s2
(~f1.0) sel (8|M0)               r84.0<1>:f    r2.0<1;1,0>:f     qnan(0x0):f               {I@1}
L14976:
        join (8|M0)                          L15064                                
L14992:
        add3 (8|M0)              r2.0<1>:d     r58.4<0;0>:d      r81.0<1;0>:d      128:w               {F@1}
        send.slm (8|M0)          r8       r2      null:0  0x0            0x02100500           {A@1,$15} // wr:1+0, rd:1; load.slm.d32.a32
(f0.0)  mov (8|M0)               r8.0<1>:f     -r8.0<1;1,0>:f                   {$15.dst}
        mul (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r85.0<1;1,0>:f   {Compacted,F@1}
        mad (8|M0)               r82.0<1>:f    acc0.0<1;0>:f     r84.0<1;0>:f      r82.0<1>:f      
L15064:
        join (8|M0)                          L15336                                
L15080:
(f0.1)  goto (8|M0)                          L15136                  L15136                
L15096:
        sync.nop                             null                             {Compacted,F@1}
        send.ugm (8|M0)          null     r66     r82:1   0x0            0x04000584           {$9} // wr:2+1, rd:0; store.ugm.d32.a64
        goto (8|M0)                          L15136                  L15272                
L15136:
        join (8|M0)                          L15272                                
L15152:
(W)     shl (1|M0)               r2.0<1>:d     r30.6<0;1,0>:d    7:w               {Compacted,$7.src}
(W)     or (1|M0)                r3.0<1>:d     r2.0<0;1,0>:d     r49.4<0;1,0>:d   {Compacted,I@1}
        add (8|M0)               r8.0<1>:d     r3.0<0;1,0>:d     r31.0<1;1,0>:d   {Compacted,I@1}
        shl (8|M0)               r7.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        addc (8|M0)              r9.0<1>:ud    r7.0<1;1,0>:ud    r49.6<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$8.src}
        add3 (8|M0)              r10.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r49.7<0>:ud      {I@1}
        mov (8|M0)               r10.0<2>:d    r9.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r10     r82:1   0x0            0x04000584           {A@1,$10} // wr:2+1, rd:0; store.ugm.d32.a64
L15272:
        join (8|M0)                          L15336                                
L15288:
(W)     add (1|M0)               r30.6<1>:d    r30.6<0;1,0>:d    1:w              
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r30.6<0;1,0>:ud   r30.7<0;1,0>:ud  {I@1}
(f1.1)  goto.b (8|M0)                        L15336                  L9688                
L15336:
        join (8|M0)                          L15352                                
L15352:
(W)     mov (8|M0)               r255.0<1>:f   r29.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r255    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L15376:
(W)     mov (16|M0)              null<1>:ud    0x22DB3318:ud                             
(W)     mov (16|M0)              null<1>:ud    0x733160E:ud                             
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
