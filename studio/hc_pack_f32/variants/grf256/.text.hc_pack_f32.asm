// hc_pack_f32 as ocloc compiles a copy of the shipped hc_pack_f32.cl with -cl-intel-256-GRF-per-thread and 64-bit stateless addressing: 256 GRF, not hand-edited.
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
(W)     mov (8|M0)               r78.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (1|M0)               r79.0<1>:d    r78.1<0;1,0>:d                   {A@1}
(W)     mov (1|M0)               r79.1<1>:d    r78.8<0;1,0>:ub                 
(W)     mov (8|M0)               r154.0<1>:w   0x76543210:v                              
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r5.5<0;1,0>:d     0:w               {$2.dst}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.0<1>:d     r79.0<0;1,0>:d    11:w               {Compacted,I@4}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     shl (1|M0)               r3.0<1>:d     r79.1<0;1,0>:d    7:w               {Compacted,I@4}
        shl (8|M0)               r155.0<1>:w   r154.0<1;1,0>:w   6:w               {I@4}
(W)     add (1|M0)               r79.2<1>:d    r2.0<0;1,0>:d     r3.0<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r156.0<1>:d   r155.0<1;1,0>:uw                 {I@2}
(W)     shl (1|M0)               r5.6<1>:d     r79.2<0;1,0>:d    2:w               {I@2}
(W)     shr (1|M0)               r7.0<1>:ud    r79.2<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r6.0<1>:ud    r5.6<0;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r10.0<1>:ud   r6.0<0;1,0>:ud    r156.0<1;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     add3 (1|M0)              r9.0<1>:ud    r8.0<0;0>:ud      r7.0<0;0>:ud      r4.1<0>:ud       {I@2}
        mov (8|M0)               r157.0<2>:d   r10.0<1;1,0>:d                   {I@2}
        add (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud  r9.0<0;1,0>:ud   {I@2}
        addc (8|M0)              r12.0<1>:ud   r10.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted}
        mov (8|M0)               r157.1<2>:d   r11.0<1;1,0>:d                   {I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r14      r157    null:0  0x0            0x04804580           {A@2,$3} // wr:2+0, rd:8; load.ugm.d32x8.a64
        add (8|M0)               r159.1<2>:ud  r13.0<1;1,0>:ud   r11.0<1;1,0>:ud  {Compacted,I@1}
        mov (8|M0)               r159.0<2>:d   r12.0<1;1,0>:d                  
        send.ugm (8|M0)          r22      r159    null:0  0x0            0x04804580           {A@1,$4} // wr:2+0, rd:8; load.ugm.d32x8.a64
        mov (8|M0)               r166.0<1>:f   r14.0<1;1,0>:f                   {Compacted,$3.dst}
        mov (8|M0)               r162.0<1>:f   r15.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r170.0<1>:f   r16.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r161.0<1>:f   r17.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r171.0<1>:f   r18.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r174.0<1>:f   r19.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r167.0<1>:f   r20.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r164.0<1>:f   r21.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r163.0<1>:f   r22.0<1;1,0>:f                   {Compacted,$4.dst}
        mov (8|M0)               r182.0<1>:f   r23.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r178.0<1>:f   r24.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r165.0<1>:f   r25.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r179.0<1>:f   r26.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r183.0<1>:f   r27.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r175.0<1>:f   r28.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r172.0<1>:f   r29.0<1;1,0>:f                   {Compacted}
(f0.0)  goto (8|M0)                          L1912                  L1912                
L768:
(W)     shr (1|M0)               r4.0<1>:ud    r79.0<0;1,0>:ud   2:w              
(W)     mov (1|M0)               r6.0<1>:d     256:w                              
(W)     mov (1|M0)               r8.0<1>:d     3:w                              
(W)     shl (1|M0)               r21.0<1>:d    r79.1<0;1,0>:d    9:w               {Compacted,F@7}
(W)     mov (1|M0)               r58.0<1>:ud   0xBF317200:ud                             
(W)     shl (1|M0)               r18.0<1>:d    r4.0<0;1,0>:d     11:w               {Compacted,I@5}
(W)     mad (1|M0)               r7.0<1>:d     r6.0<0;0>:w       r4.0<0;0>:d       260:w               {I@5}
(W)     mov (1|M0)               r62.0<1>:ud   0xB5BFBE8E:ud                             
(W)     mov (1|M0)               r68.0<1>:ud   0x4F800000:ud                             
(W)     mov (1|M0)               r73.0<1>:ud   0x40000000:ud                             
(W)     shl (1|M0)               r19.0<1>:d    r18.0<0;1,0>:d    2:w               {Compacted,I@5}
(W)     bfn.0xEA (1|M0)          r9.0<1>:ud    r7.0<0;0>:ud      r79.0<0;0>:ud     r8.0<0>:ud       {I@5} // s0|s1&s2
(W)     shr (1|M0)               r22.0<1>:ud   r18.0<0;1,0>:ud   30:w               {F@7}
(W)     shl (1|M0)               r10.0<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r14.0<1>:ud   r9.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r11.0<1>:ud   r10.0<0;1,0>:ud   r5.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r15.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r16.0<2>:d    r11.0<0;1,0>:d                   {I@2}
(W)     addc (1|M0)              r20.0<1>:ud   r19.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn}
(W)     add3 (1|M0)              r16.1<2>:ud   r15.0<0;0>:ud     r14.0<0;0>:ud     r5.3<0>:ud       {I@3}
(W)     mov (1|M0)               r23.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,F@7}
(W)     addc (1|M0)              r24.0<1>:ud   r20.0<0;1,0>:ud   r21.0<0;1,0>:ud  {AccWrEn,A@3}
(W)     send.ugm (1|M0)          r17      r16     null:0  0x0            0x02108580           {A@3,$5} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     add3 (1|M0)              r25.0<1>:ud   r23.0<0;0>:ud     r22.0<0;0>:ud     r5.1<0>:ud       {A@2}
(W)     mov (1|M0)               r26.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,F@4}
        addc (8|M0)              r28.0<1>:ud   r24.0<0;1,0>:ud   r156.0<1;1,0>:ud {AccWrEn,Compacted,A@2}
(W)     add (1|M0)               r27.0<1>:ud   r26.0<0;1,0>:ud   r25.0<0;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r32.0<2>:d    r28.0<1;1,0>:d                   {I@2}
        add (8|M0)               r29.0<1>:ud   acc0.0<1;1,0>:ud  r27.0<0;1,0>:ud  {A@1}
        addc (8|M0)              r30.0<1>:ud   r28.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted}
        mov (8|M0)               r32.1<2>:d    r29.0<1;1,0>:d                   {I@2}
        mov (8|M0)               r31.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r40      r32     null:0  0x0            0x04804580           {A@2,$6} // wr:2+0, rd:8; load.ugm.d32x8.a64
        add (8|M0)               r34.1<2>:ud   r31.0<1;1,0>:ud   r29.0<1;1,0>:ud  {Compacted,I@1}
        mov (8|M0)               r34.0<2>:d    r30.0<1;1,0>:d                  
        send.ugm (8|M0)          r48      r34     null:0  0x0            0x04804580           {A@1,$7} // wr:2+0, rd:8; load.ugm.d32x8.a64
(W)     mul (1|M0)               r36.0<1>:f    r17.0<0;1,0>:f    -1.442695e+00:f               {$5.dst}
(W)     cmp (1|M0)    (gt)f1.1   null<1>:f     r17.0<0;1,0>:f    105.0:f              
(W)     rndz (1|M0)              r56.0<1>:f    r36.0<0;1,0>:f                   {Compacted,F@2}
(W)     mad (1|M0)               r59.0<1>:f    -r17.0<0;0>:f     r58.0<0;0>:f      r56.0<0>:f       {F@1}
(W)     math.exp (1|M0)          r64.0<1>:f    r56.0<0;1,0>:f                   {$8}
(W)     mad (1|M0)               r63.0<1>:f    r59.0<0;0>:f      r62.0<0;0>:f      r56.0<0>:f       {Compacted,F@1}
(W)     mul (1|M0)               r56.1<1>:f    r63.0<0;1,0>:f    1.442695e+00:f               {F@1}
(W)     math.exp (1|M0)          r64.1<1>:f    r56.1<0;1,0>:f                   {@1,$9}
        sync.nop                             null                             {Compacted,$9.dst}
(W)     mul (1|M0)               r65.0<1>:f    r64.0<0;1,0>:f    r64.1<0;1,0>:f   {Compacted,$8.dst}
(W)     add (1|M0)               r66.0<1>:f    r65.0<0;1,0>:f    1.0:f               {Compacted,F@1}
(W)     and (1|M0)    (eq)f1.0   r67.0<1>:d    r66.0<0;1,0>:d    2139095040:d               {F@1}
(W)     cmp (1|M0)    (ge)f0.0   null<1>:ud    r67.0<0;1,0>:ud   0x64000000:ud              {I@1}
(W&f1.0) sel (1|M0)              r69.0<1>:f    r68.0<0;1,0>:f    1.0:f              
(W)     and (1|M0)    (eq)f1.0   null<1>:d     r66.0<0;1,0>:d    8388607:d               {F@1}
(W&~f0.0) sel (1|M0)             r70.0<1>:f    r69.0<0;1,0>:f    0x2F800000:f              
(W&~f1.0) cmp (1|M0)  (eq)f1.0   null<1>:d     r67.0<0;1,0>:d    0:w              
(W)     mul (1|M0)               r71.0<1>:f    r66.0<0;1,0>:f    r70.0<0;1,0>:f   {Compacted,F@1}
(W)     math.inv (1|M0)          r72.0<1>:f    r71.0<0;1,0>:f                   {@1,$10}
(W)     not (1|M0)               f0.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
(W)     mul (1|M0)               r74.0<1>:f    r72.0<0;1,0>:f    2.0:f               {Compacted,$10.dst}
(W&f0.1) cmp (1|M0)   (eq)f0.1   null<1>:f     r73.0<0;1,0>:f    r66.0<0;1,0>:f   {I@1}
(W)     mul (1|M0)               r75.0<1>:f    r74.0<0;1,0>:f    r70.0<0;1,0>:f   {Compacted,F@2}
(W&~f0.1) sel (1|M0)             r76.0<1>:f    r75.0<0;1,0>:f    1.0:f               {F@1}
(W)     cmp (1|M0)    (lt)f0.1   null<1>:f     r17.0<0;1,0>:f    -105.0:f              
(W&~f1.1) sel (1|M0)             r77.0<1>:f    r76.0<0;1,0>:f    2.0:f               {F@2}
(W&~f0.1) sel (1|M0)             r80.0<1>:f    r77.0<0;1,0>:f    0.0:f               {F@1}
        sync.nop                             null                             {Compacted,$6.dst}
        mad (8|M0)               r166.0<1>:f   r166.0<1;0>:f     r40.0<1;0>:f      r80.0<0>:f       {Compacted,F@1}
        mad (8|M0)               r162.0<1>:f   r162.0<1;0>:f     r41.0<1;0>:f      r80.0<0>:f       {Compacted}
        mad (8|M0)               r170.0<1>:f   r170.0<1;0>:f     r42.0<1;0>:f      r80.0<0>:f       {Compacted}
        mad (8|M0)               r161.0<1>:f   r161.0<1;0>:f     r43.0<1;0>:f      r80.0<0>:f       {Compacted}
        mad (8|M0)               r171.0<1>:f   r171.0<1;0>:f     r44.0<1;0>:f      r80.0<0>:f       {Compacted}
        mad (8|M0)               r174.0<1>:f   r174.0<1;0>:f     r45.0<1;0>:f      r80.0<0>:f       {Compacted}
        mad (8|M0)               r167.0<1>:f   r167.0<1;0>:f     r46.0<1;0>:f      r80.0<0>:f       {Compacted}
        mad (8|M0)               r164.0<1>:f   r164.0<1;0>:f     r47.0<1;0>:f      r80.0<0>:f       {Compacted}
        mad (8|M0)               r163.0<1>:f   r163.0<1;0>:f     r48.0<1;0>:f      r80.0<0>:f       {Compacted,$7.dst}
        mad (8|M0)               r182.0<1>:f   r182.0<1;0>:f     r49.0<1;0>:f      r80.0<0>:f       {Compacted}
        mad (8|M0)               r178.0<1>:f   r178.0<1;0>:f     r50.0<1;0>:f      r80.0<0>:f       {Compacted}
        mad (8|M0)               r165.0<1>:f   r165.0<1;0>:f     r51.0<1;0>:f      r80.0<0>:f       {Compacted}
        mad (8|M0)               r179.0<1>:f   r179.0<1;0>:f     r52.0<1;0>:f      r80.0<0>:f       {Compacted}
        mad (8|M0)               r183.0<1>:f   r183.0<1;0>:f     r53.0<1;0>:f      r80.0<0>:f       {Compacted}
        mad (8|M0)               r175.0<1>:f   r175.0<1;0>:f     r54.0<1;0>:f      r80.0<0>:f       {Compacted}
        mad (8|M0)               r172.0<1>:f   r172.0<1;0>:f     r55.0<1;0>:f      r80.0<0>:f       {Compacted}
        mov (8|M0)               r81.0<1>:ud   r166.0<1;1,0>:ud                
        mov (8|M0)               r82.0<1>:f    r162.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r83.0<1>:f    r170.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r84.0<1>:f    r161.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r85.0<1>:f    r171.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r86.0<1>:f    r174.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r87.0<1>:f    r167.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r88.0<1>:f    r164.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r89.0<1>:f    r163.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r90.0<1>:f    r182.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r91.0<1>:f    r178.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r92.0<1>:f    r165.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r93.0<1>:f    r179.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r94.0<1>:f    r183.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r95.0<1>:f    r175.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r96.0<1>:f    r172.0<1;1,0>:f                  {Compacted}
        send.ugm (8|M0)          null     r157    r81:8   0x0            0x04004584           {A@1,$11} // wr:2+8, rd:0; store.ugm.d32x8.a64
        send.ugm (8|M0)          null     r159    r89:8   0x0            0x04004584           {A@1,$12} // wr:2+8, rd:0; store.ugm.d32x8.a64
L1912:
        join (8|M0)                          L1928                                
L1928:
(W)     shl (1|M0)               r2.0<1>:d     r79.2<0;1,0>:d    2:w               {Compacted}
        or (8|M0)                r31.0<1>:d    r79.2<0;1,0>:d    r154.0<1;1,0>:uw
        mul (8|M0)               acc0.0<1>:f   r161.0<1;1,0>:f   r161.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc1.0<1>:f   r164.0<1;1,0>:f   r164.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc2.0<1>:f   r165.0<1;1,0>:f   r165.0<1;1,0>:f  {Compacted}
(W)     and (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     32256:w               {I@2}
        shl (8|M0)               r32.0<1>:d    r31.0<1;1,0>:d    2:w               {Compacted,I@2}
        shr (8|M0)               acc4.0<1>:ud  r31.0<1;1,0>:ud   30:w              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r170.0<1;0>:f     r170.0<1>:f     
        mad (8|M0)               r57.0<1>:f    acc1.0<1;0>:f     r167.0<1;0>:f     r167.0<1>:f     
        add (8|M0)               r6.0<1>:d     r3.0<0;1,0>:d     r155.0<1;1,0>:uw {I@3}
(W)     or (1|M0)                r63.0<1>:d    r79.2<0;1,0>:d    104:w               {Compacted}
        mul (8|M0)               acc3.0<1>:f   r172.0<1;1,0>:f   r172.0<1;1,0>:f  {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r178.0<1;0>:f     r178.0<1>:f     
        mad (8|M0)               r64.0<1>:f    acc0.0<1;0>:f     r162.0<1;0>:f     r162.0<1>:f     
        addc (8|M0)              r7.0<1>:ud    r4.2<0;1,0>:ud    r6.0<1;1,0>:ud   {AccWrEn,Compacted,A@1}
        mad (8|M0)               acc6.0<1>:f   r57.0<1;0>:f      r174.0<1;0>:f     r174.0<1>:f      {Compacted}
        add (8|M0)               r74.0<1>:d    r63.0<0;1,0>:d    r154.0<1;1,0>:uw {I@2}
(W)     or (1|M0)                r75.0<1>:d    r79.2<0;1,0>:d    112:w               {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r175.0<1;0>:f     r175.0<1>:f     
        add (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud  r4.3<0;1,0>:ud  
        addc (8|M0)              r9.0<1>:ud    r7.0<1;1,0>:ud    0x20:ud              {AccWrEn,Compacted,I@4}
        mov (8|M0)               r11.0<2>:d    r7.0<1;1,0>:d                   
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r182.0<1;0>:f     r182.0<1>:f     
        mad (8|M0)               acc7.0<1>:f   r64.0<1;0>:f      r166.0<1;0>:f     r166.0<1>:f      {Compacted}
        mov (8|M0)               r11.1<2>:d    r8.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r33.0<1>:ud   r32.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted}
        mad (8|M0)               acc6.0<1>:f   acc6.0<1;0>:f     r171.0<1;0>:f     r171.0<1>:f     
        shl (8|M0)               r84.0<1>:d    r74.0<1;1,0>:d    2:w               {Compacted,$11.src}
        send.ugm (8|M0)          r15      r11     null:0  0x0            0x04804580           {A@4,$13} // wr:2+0, rd:8; load.ugm.d32x8.a64
        add (8|M0)               r13.1<2>:ud   r10.0<1;1,0>:ud   r8.0<1;1,0>:ud   {Compacted,I@3}
        mov (8|M0)               r13.0<2>:d    r9.0<1;1,0>:d                   
        add3 (8|M0)              r34.0<1>:ud   acc0.0<1;0>:ud    acc4.0<1;0>:ud    r4.5<0>:ud      
        addc (8|M0)              r35.0<1>:ud   r33.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted,I@5}
        add (8|M0)               r86.0<1>:d    r75.0<0;1,0>:d    r154.0<1;1,0>:uw
(W)     or (1|M0)                r87.0<1>:d    r79.2<0;1,0>:d    120:w               {Compacted}
        send.ugm (8|M0)          r23      r13     null:0  0x0            0x04804580           {A@5,$14} // wr:2+0, rd:8; load.ugm.d32x8.a64
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r183.0<1;0>:f     r183.0<1>:f     
        mov (8|M0)               r36.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r37.0<1>:ud   r33.0<1;1,0>:ud   0x40:ud              {AccWrEn,Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r163.0<1;0>:f     r163.0<1>:f     
        add (8|M0)               acc4.0<1>:f   acc7.0<1;1,0>:f   acc6.0<1;1,0>:f  {I@6}
        sync.nop                             null                             {Compacted,$12.src}
        shl (8|M0)               r92.0<1>:d    r86.0<1;1,0>:d    2:w               {Compacted,I@4}
        add (8|M0)               r94.0<1>:d    r87.0<0;1,0>:d    r154.0<1;1,0>:uw {I@4}
        mov (8|M0)               r38.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r39.0<1>:ud   r33.0<1;1,0>:ud   0x60:ud              {AccWrEn,Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r179.0<1;0>:f     r179.0<1>:f     
        add (8|M0)               acc2.0<1>:f   acc4.0<1;1,0>:f   acc2.0<1;1,0>:f 
(W)     mov (8|M0)               r96.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r106.0<2>:d   r33.0<1;1,0>:d                  
        mov (8|M0)               r40.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r41.0<1>:ud   r33.0<1;1,0>:ud   0x80:ud              {AccWrEn,Compacted}
        shl (8|M0)               r99.0<1>:d    r94.0<1;1,0>:d    2:w               {Compacted,I@6}
        add (8|M0)               r109.1<2>:ud  r36.0<1;1,0>:ud   r34.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r106.1<2>:d   r34.0<1;1,0>:d                  
        add (8|M0)               r96.0<1>:f    acc2.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mov (8|M0)               r42.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r43.0<1>:ud   r33.0<1;1,0>:ud   0xA0:ud              {AccWrEn,Compacted}
        add (8|M0)               r112.1<2>:ud  r38.0<1;1,0>:ud   r34.0<1;1,0>:ud  {Compacted,I@7}
        mov (8|M0)               r109.0<2>:d   r35.0<1;1,0>:d                  
        add (8|M0)               r115.1<2>:ud  r40.0<1;1,0>:ud   r34.0<1;1,0>:ud  {Compacted,I@7}
        mov (8|M0)               r112.0<2>:d   r37.0<1;1,0>:d                  
        mov (8|M0)               r44.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r45.0<1>:ud   r33.0<1;1,0>:ud   0xC0:ud              {AccWrEn,Compacted}
        mov (8|M0)               r115.0<2>:d   r39.0<1;1,0>:d                  
        add (8|M0)               r118.1<2>:ud  r42.0<1;1,0>:ud   r34.0<1;1,0>:ud  {Compacted,I@7}
        mov (8|M0)               r118.0<2>:d   r41.0<1;1,0>:d                  
        add (8|M0)               r121.1<2>:ud  r44.0<1;1,0>:ud   r34.0<1;1,0>:ud  {Compacted,I@5}
        mov (8|M0)               r46.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r47.0<1>:ud   r33.0<1;1,0>:ud   0xE0:ud              {AccWrEn,Compacted}
(W)     mov (4|M0)               r102.0<1>:ud  r96.4<1;1,0>:ud                  {F@1}
        mov (8|M0)               r121.0<2>:d   r43.0<1;1,0>:d                  
        shr (8|M0)               r74.0<1>:ud   r74.0<1;1,0>:ud   30:w              
        add (8|M0)               r124.1<2>:ud  r46.0<1;1,0>:ud   r34.0<1;1,0>:ud  {Compacted,I@5}
        mov (8|M0)               r48.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r49.0<1>:ud   r33.0<1;1,0>:ud   0x100:ud              {AccWrEn,Compacted}
        mov (8|M0)               r124.0<2>:d   r45.0<1;1,0>:d                  
        shr (8|M0)               r86.0<1>:ud   r86.0<1;1,0>:ud   30:w              
        shr (8|M0)               r94.0<1>:ud   r94.0<1;1,0>:ud   30:w              
        add (8|M0)               r127.1<2>:ud  r48.0<1;1,0>:ud   r34.0<1;1,0>:ud  {Compacted,I@5}
        mov (8|M0)               r54.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r55.0<1>:ud   r33.0<1;1,0>:ud   0x120:ud              {AccWrEn,Compacted}
        mov (8|M0)               r127.0<2>:d   r47.0<1;1,0>:d                  
(W)     add (4|M0)               r104.0<1>:f   r96.0<1;1,0>:f    r102.0<1;1,0>:f 
        cmp (8|M0)    (eq)f1.1   null<1>:w     r154.0<1;1,0>:w   0:w              
        add (8|M0)               r130.1<2>:ud  r54.0<1;1,0>:ud   r34.0<1;1,0>:ud  {Compacted,I@4}
        mov (8|M0)               r61.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r62.0<1>:ud   r33.0<1;1,0>:ud   0x140:ud              {AccWrEn,Compacted}
        mov (8|M0)               r130.0<2>:d   r49.0<1;1,0>:d                  
(W)     add (1|M0)               r153.0<1>:f   r104.0<0;1,0>:f   r104.2<0;1,0>:f  {Compacted,F@1}
(W)     add (1|M0)               r153.1<1>:f   r104.1<0;1,0>:f   r104.3<0;1,0>:f 
        add (8|M0)               r133.1<2>:ud  r61.0<1;1,0>:ud   r34.0<1;1,0>:ud  {Compacted,I@3}
        mov (8|M0)               r70.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r71.0<1>:ud   r33.0<1;1,0>:ud   0x160:ud              {AccWrEn,Compacted}
        mov (8|M0)               r133.0<2>:d   r55.0<1;1,0>:d                  
(W)     add (1|M0)               r168.0<1>:f   r153.0<0;1,0>:f   r153.1<0;1,0>:f  {Compacted,F@1}
        add (8|M0)               r136.1<2>:ud  r70.0<1;1,0>:ud   r34.0<1;1,0>:ud  {Compacted,I@3}
        mov (8|M0)               r82.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r83.0<1>:ud   r33.0<1;1,0>:ud   0x180:ud              {AccWrEn,Compacted}
        mov (8|M0)               r136.0<2>:d   r62.0<1;1,0>:d                  
        add (8|M0)               r139.1<2>:ud  r82.0<1;1,0>:ud   r34.0<1;1,0>:ud  {Compacted,I@3}
        mov (8|M0)               r90.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r91.0<1>:ud   r84.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r139.0<2>:d   r71.0<1;1,0>:d                  
        add (8|M0)               r142.1<2>:ud  r90.0<1;1,0>:ud   r34.0<1;1,0>:ud  {Compacted,I@3}
        mov (8|M0)               r97.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r98.0<1>:ud   r92.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r142.0<2>:d   r83.0<1;1,0>:d                  
        add3 (8|M0)              r145.1<2>:ud  r97.0<1;0>:ud     r74.0<1;0>:ud     r4.5<0>:ud       {I@3}
        mov (8|M0)               r100.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r101.0<1>:ud  r99.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r145.0<2>:d   r91.0<1;1,0>:d                  
        add3 (8|M0)              r148.1<2>:ud  r100.0<1;0>:ud    r86.0<1;0>:ud     r4.5<0>:ud       {I@3}
        mov (8|M0)               r103.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r148.0<2>:d   r98.0<1;1,0>:d                  
        add3 (8|M0)              r151.1<2>:ud  r103.0<1;0>:ud    r94.0<1;0>:ud     r4.5<0>:ud       {I@2}
        mov (8|M0)               r151.0<2>:d   r101.0<1;1,0>:d                 
        mul (8|M0)               r105.0<1>:f   r166.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted,$13.dst}
        mul (8|M0)               r108.0<1>:f   r162.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r111.0<1>:f   r170.0<1;1,0>:f   r17.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r114.0<1>:f   r161.0<1;1,0>:f   r18.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r117.0<1>:f   r171.0<1;1,0>:f   r19.0<1;1,0>:f   {Compacted}
        send.ugm (8|M0)          null     r106    r105:1  0x0            0x04000584           {A@5,$15} // wr:2+1, rd:0; store.ugm.d32.a64
        mul (8|M0)               r120.0<1>:f   r174.0<1;1,0>:f   r20.0<1;1,0>:f   {Compacted}
        send.ugm (8|M0)          null     r109    r108:1  0x0            0x04000584           {A@5,$0} // wr:2+1, rd:0; store.ugm.d32.a64
        mul (8|M0)               r123.0<1>:f   r167.0<1;1,0>:f   r21.0<1;1,0>:f   {Compacted}
        send.ugm (8|M0)          null     r112    r111:1  0x0            0x04000584           {A@5,$1} // wr:2+1, rd:0; store.ugm.d32.a64
        mul (8|M0)               r126.0<1>:f   r164.0<1;1,0>:f   r22.0<1;1,0>:f   {Compacted}
        send.ugm (8|M0)          null     r115    r114:1  0x0            0x04000584           {A@5,$2} // wr:2+1, rd:0; store.ugm.d32.a64
        mul (8|M0)               r129.0<1>:f   r163.0<1;1,0>:f   r23.0<1;1,0>:f   {Compacted,$14.dst}
        send.ugm (8|M0)          null     r118    r117:1  0x0            0x04000584           {A@5,$3} // wr:2+1, rd:0; store.ugm.d32.a64
        mul (8|M0)               r132.0<1>:f   r182.0<1;1,0>:f   r24.0<1;1,0>:f   {Compacted}
        send.ugm (8|M0)          null     r121    r120:1  0x0            0x04000584           {A@5,$4} // wr:2+1, rd:0; store.ugm.d32.a64
        mul (8|M0)               r135.0<1>:f   r178.0<1;1,0>:f   r25.0<1;1,0>:f   {Compacted}
        send.ugm (8|M0)          null     r124    r123:1  0x0            0x04000584           {A@5,$5} // wr:2+1, rd:0; store.ugm.d32.a64
        mul (8|M0)               r138.0<1>:f   r165.0<1;1,0>:f   r26.0<1;1,0>:f   {Compacted}
        send.ugm (8|M0)          null     r127    r126:1  0x0            0x04000584           {A@5,$6} // wr:2+1, rd:0; store.ugm.d32.a64
        mul (8|M0)               r141.0<1>:f   r179.0<1;1,0>:f   r27.0<1;1,0>:f   {Compacted}
        send.ugm (8|M0)          null     r130    r129:1  0x0            0x04000584           {A@5,$7} // wr:2+1, rd:0; store.ugm.d32.a64
        mul (8|M0)               r144.0<1>:f   r183.0<1;1,0>:f   r28.0<1;1,0>:f   {Compacted}
        send.ugm (8|M0)          null     r133    r132:1  0x0            0x04000584           {A@5,$8} // wr:2+1, rd:0; store.ugm.d32.a64
        mul (8|M0)               r147.0<1>:f   r175.0<1;1,0>:f   r29.0<1;1,0>:f   {Compacted}
        send.ugm (8|M0)          null     r136    r135:1  0x0            0x04000584           {A@5,$9} // wr:2+1, rd:0; store.ugm.d32.a64
        mul (8|M0)               r150.0<1>:f   r172.0<1;1,0>:f   r30.0<1;1,0>:f   {Compacted}
        send.ugm (8|M0)          null     r139    r138:1  0x0            0x04000584           {A@5,$10} // wr:2+1, rd:0; store.ugm.d32.a64
        send.ugm (8|M0)          null     r142    r141:1  0x0            0x04000584           {A@4,$11} // wr:2+1, rd:0; store.ugm.d32.a64
        send.ugm (8|M0)          null     r145    r144:1  0x0            0x04000584           {A@3,$12} // wr:2+1, rd:0; store.ugm.d32.a64
        send.ugm (8|M0)          null     r148    r147:1  0x0            0x04000584           {A@2,$13} // wr:2+1, rd:0; store.ugm.d32.a64
        send.ugm (8|M0)          null     r151    r150:1  0x0            0x04000584           {A@1,$14} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L3736                  L3736                
L3712:
(W)     shl (1|M0)               r2.0<1>:d     r79.1<0;1,0>:d    2:w               {Compacted}
(W)     send.slm (1|M0)          null     r2      r168:1  0x0            0x02008504           {A@1,$15} // wr:1+1, rd:0; store.slm.d32x1t.a32
L3736:
        join (8|M0)                          L3752                                
L3752:
        sync.nop                             null                             {Compacted,$15.src}
(W)     send.slm (1|M0)          r2       r78     null:0  0x0            0x0210001F           {$0} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r78.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$0.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$1} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (8|M0)    (eq)f0.0   null<1>:w     r1.0<1;1,0>:w     0:w              
(~f0.0) goto (8|M0)                          L4216                  L4216                
L3880:
(W)     mov (1|M0)               r2.0<1>:ud    0x0:uw                             
(W)     mov (1|M0)               r9.0<1>:ud    0x20:uw                             
(W)     shl (1|M0)               r22.0<1>:d    r79.0<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r26.0<1>:ud   r79.0<0;1,0>:ud   30:w              
        sync.nop                             null                             {Compacted,$1.src}
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x0210C500           {A@4,$2} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     send.slm (1|M0)          r11      r9      null:0  0x0            0x0210C500           {A@3,$3} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     addc (1|M0)              r24.0<1>:ud   r22.0<0;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r27.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r30.0<2>:d    r24.0<0;1,0>:d                   {I@2}
(W)     add3 (1|M0)              r30.1<2>:ud   r27.0<0;0>:ud     r26.0<0;0>:ud     r4.7<0>:ud       {I@2}
(W)     add (1|M0)               r4.0<1>:f     r3.0<0;1,0>:f     0.0:f               {Compacted,$2.dst}
(W)     add (1|M0)               r5.0<1>:f     r4.0<0;1,0>:f     r3.1<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f     r3.2<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r7.0<1>:f     r6.0<0;1,0>:f     r3.3<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r8.0<1>:f     r7.0<0;1,0>:f     r3.4<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r10.0<1>:f    r8.0<0;1,0>:f     r3.5<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r12.0<1>:f    r10.0<0;1,0>:f    r3.6<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r13.0<1>:f    r12.0<0;1,0>:f    r3.7<0;1,0>:f    {Compacted,F@1}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     add (1|M0)               r14.0<1>:f    r13.0<0;1,0>:f    r11.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r15.0<1>:f    r14.0<0;1,0>:f    r11.1<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r16.0<1>:f    r15.0<0;1,0>:f    r11.2<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r17.0<1>:f    r16.0<0;1,0>:f    r11.3<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r18.0<1>:f    r17.0<0;1,0>:f    r11.4<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r19.0<1>:f    r18.0<0;1,0>:f    r11.5<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r20.0<1>:f    r19.0<0;1,0>:f    r11.6<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r21.0<1>:f    r20.0<0;1,0>:f    r11.7<0;1,0>:f   {Compacted,F@1}
(W)     mul (1|M0)               r23.0<1>:f    r21.0<0;1,0>:f    0x3A000000:f               {Compacted,F@1}
(W)     add (1|M0)               r25.0<1>:f    r23.0<0;1,0>:f    r5.4<0;1,0>:f    {Compacted,F@1}
(W)     math.rsqt (1|M0)         r28.0<1>:f    r25.0<0;1,0>:f                   {@1,$4}
(W)     send.ugm (1|M0)          null     r30     r28:1   0x0            0x02008584           {A@1,$4} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L4216:
        join (8|M0)                          L4232                                
L4232:
(W)     mov (8|M0)               r255.0<1>:f   r78.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r255    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L4256:
(W)     mov (16|M0)              null<1>:ud    0x1BFBA230:ud                             
(W)     mov (16|M0)              null<1>:ud    0x826C6DC0:ud                             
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
