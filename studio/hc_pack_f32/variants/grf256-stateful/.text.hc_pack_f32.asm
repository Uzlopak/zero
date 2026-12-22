// hc_pack_f32 as ocloc compiles a copy of the shipped hc_pack_f32.cl with -cl-intel-256-GRF-per-thread and the default stateful 32-bit addressing: 256 GRF, not hand-edited.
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
(W)     mov (8|M0)               r2.0<1>:ud    r0.0<1;1,0>:ud                   {$0.dst}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     mov (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r3.2<1>:d     r2.8<0;1,0>:ub                  
(W)     mov (8|M0)               r4.0<1>:w     0x76543210:v                              
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r5.5<0;1,0>:d     0:w              
(W)     shl (1|M0)               r3.1<1>:d     r3.0<0;1,0>:d     11:w               {Compacted,I@5}
(W)     shl (1|M0)               r3.3<1>:d     r3.2<0;1,0>:d     7:w               {I@5}
        shl (8|M0)               r5.0<1>:w     r4.0<1;1,0>:w     6:w               {I@5}
(W)     add (1|M0)               r3.4<1>:d     r3.1<0;1,0>:d     r3.3<0;1,0>:d    {I@2}
        mov (8|M0)               r7.0<1>:d     r5.0<1;1,0>:uw                   {I@2}
(W)     shl (1|M0)               r3.5<1>:d     r3.4<0;1,0>:d     2:w               {I@2}
        add (8|M0)               r8.0<1>:d     r3.5<0;1,0>:d     r7.0<1;1,0>:d    {Compacted,I@1}
        or (8|M0)                r17.0<1>:d    r8.0<1;1,0>:d     32:w               {Compacted,I@1}
        send.ugm (8|M0)          r9       r8      null:0  a0.0        0x22804500           {ExBSO,$3} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
        send.ugm (8|M0)          r18      r17     null:0  a0.0        0x22804500           {ExBSO,A@1,$4} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
        mov (8|M0)               r26.0<1>:f    r9.0<1;1,0>:f                    {Compacted,$3.dst}
        mov (8|M0)               r27.0<1>:f    r10.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r30.0<1>:f    r11.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r28.0<1>:f    r12.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r31.0<1>:f    r13.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r34.0<1>:f    r14.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r35.0<1>:f    r15.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r29.0<1>:f    r16.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r38.0<1>:f    r18.0<1;1,0>:f                   {Compacted,$4.dst}
        mov (8|M0)               r39.0<1>:f    r19.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r42.0<1>:f    r20.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r32.0<1>:f    r21.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r43.0<1>:f    r22.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r46.0<1>:f    r23.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r47.0<1>:f    r24.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r33.0<1>:f    r25.0<1;1,0>:f                   {Compacted}
(f0.0)  goto (8|M0)                          L1768                  L1768                
L672:
(W)     shr (1|M0)               r4.4<1>:ud    r3.0<0;1,0>:ud    2:w              
(W)     mov (1|M0)               r3.7<1>:d     256:w                              
(W)     mov (1|M0)               r4.6<1>:d     3:w                              
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r37.6<1>:d    r3.2<0;1,0>:d     9:w              
(W)     shl (1|M0)               r50.0<1>:d    r4.4<0;1,0>:d     13:w               {Compacted,I@5}
(W)     mad (1|M0)               r3.6<1>:d     r3.14<0;0>:w      r4.4<0;0>:d       260:w               {I@5}
(W)     mov (1|M0)               r6.5<1>:ud    0xBF317200:ud                             
(W)     mov (1|M0)               r6.7<1>:ud    0xB5BFBE8E:ud                             
(W)     mov (1|M0)               r143.7<1>:ud  0x4F800000:ud                             
        add3 (8|M0)              r40.0<1>:d    r50.0<0;0>:d      r37.6<0;0>:d      r7.0<1>:d        {I@5}
(W)     bfn.0xEA (1|M0)          r4.5<1>:ud    r3.6<0;0>:ud      r3.0<0;0>:ud      r4.6<0>:ud       {I@5} // s0|s1&s2
(W)     mov (1|M0)               r151.1<1>:ud  0x40000000:ud                             
(W)     shl (1|M0)               r36.0<1>:ud   r4.5<0;1,0>:d     2:w               {I@2}
(W)     send.ugm (1|M0)          r37      r36     null:0  a0.0        0x22108500           {ExBSO,A@1,$5} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r52      r40     null:0  a0.0        0x22804500           {ExBSO,$6} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
        or (8|M0)                r40.0<1>:d    r40.0<1;1,0>:d    32:w               {Compacted,$6.src}
        send.ugm (8|M0)          r60      r40     null:0  a0.0        0x22804500           {ExBSO,A@1,$7} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               r4.7<1>:f     r37.0<0;1,0>:f    -1.442695e+00:f               {$5.dst}
(W)     cmp (1|M0)    (gt)f1.1   null<1>:f     r37.0<0;1,0>:f    105.0:f              
(W)     rndz (1|M0)              r160.0<1>:f   r4.7<0;1,0>:f                    {Compacted,F@2}
(W)     mad (1|M0)               r6.4<1>:f     -r37.0<0;0>:f     r6.5<0;0>:f       r160.0<0>:f      {F@1}
(W)     math.exp (1|M0)          r157.0<1>:f   r160.0<0;1,0>:f                  {$8}
(W)     mad (1|M0)               r6.6<1>:f     r6.4<0;0>:f       r6.7<0;0>:f       r160.0<0>:f      {F@1}
(W)     mul (1|M0)               r160.1<1>:f   r6.6<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     math.exp (1|M0)          r157.1<1>:f   r160.1<0;1,0>:f                  {@1,$9}
        sync.nop                             null                             {Compacted,$9.dst}
(W)     mul (1|M0)               r36.1<1>:f    r157.0<0;1,0>:f   r157.1<0;1,0>:f  {$8.dst}
(W)     add (1|M0)               r36.2<1>:f    r36.1<0;1,0>:f    1.0:f               {F@1}
(W)     and (1|M0)    (eq)f1.0   r36.3<1>:d    r36.2<0;1,0>:d    2139095040:d               {F@1}
(W)     cmp (1|M0)    (ge)f0.0   null<1>:ud    r36.3<0;1,0>:ud   0x64000000:ud              {I@1}
(W&f1.0) sel (1|M0)              r36.4<1>:f    r143.7<0;1,0>:f   1.0:f              
(W)     and (1|M0)    (eq)f1.0   null<1>:d     r36.2<0;1,0>:d    8388607:d               {F@1}
(W&~f0.0) sel (1|M0)             r36.5<1>:f    r36.4<0;1,0>:f    0x2F800000:f              
(W&~f1.0) cmp (1|M0)  (eq)f1.0   null<1>:d     r36.3<0;1,0>:d    0:w              
(W)     mul (1|M0)               r36.6<1>:f    r36.2<0;1,0>:f    r36.5<0;1,0>:f   {F@1}
(W)     math.inv (1|M0)          r36.7<1>:f    r36.6<0;1,0>:f                   {@1,$10}
(W)     not (1|M0)               f0.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
(W)     mul (1|M0)               r37.1<1>:f    r36.7<0;1,0>:f    2.0:f               {$10.dst}
(W&f0.1) cmp (1|M0)   (eq)f0.1   null<1>:f     r151.1<0;1,0>:f   r36.2<0;1,0>:f   {I@1}
(W)     mul (1|M0)               r37.2<1>:f    r37.1<0;1,0>:f    r36.5<0;1,0>:f   {F@2}
(W&~f0.1) sel (1|M0)             r37.3<1>:f    r37.2<0;1,0>:f    1.0:f               {F@1}
(W)     cmp (1|M0)    (lt)f0.1   null<1>:f     r37.0<0;1,0>:f    -105.0:f              
(W&~f1.1) sel (1|M0)             r37.4<1>:f    r37.3<0;1,0>:f    2.0:f               {F@2}
(W&~f0.1) sel (1|M0)             r37.5<1>:f    r37.4<0;1,0>:f    0.0:f               {F@1}
        sync.nop                             null                             {Compacted,$6.dst}
        mad (8|M0)               r26.0<1>:f    r26.0<1;0>:f      r52.0<1;0>:f      r37.5<0>:f       {Compacted,F@1}
        mad (8|M0)               r27.0<1>:f    r27.0<1;0>:f      r53.0<1;0>:f      r37.5<0>:f       {Compacted}
        mad (8|M0)               r30.0<1>:f    r30.0<1;0>:f      r54.0<1;0>:f      r37.5<0>:f       {Compacted}
        mad (8|M0)               r28.0<1>:f    r28.0<1;0>:f      r55.0<1;0>:f      r37.5<0>:f       {Compacted}
        mad (8|M0)               r31.0<1>:f    r31.0<1;0>:f      r56.0<1;0>:f      r37.5<0>:f       {Compacted}
        mad (8|M0)               r34.0<1>:f    r34.0<1;0>:f      r57.0<1;0>:f      r37.5<0>:f       {Compacted}
        mad (8|M0)               r35.0<1>:f    r35.0<1;0>:f      r58.0<1;0>:f      r37.5<0>:f       {Compacted}
        mad (8|M0)               r29.0<1>:f    r29.0<1;0>:f      r59.0<1;0>:f      r37.5<0>:f       {Compacted}
        mad (8|M0)               r38.0<1>:f    r38.0<1;0>:f      r60.0<1;0>:f      r37.5<0>:f       {Compacted,$7.dst}
        mad (8|M0)               r39.0<1>:f    r39.0<1;0>:f      r61.0<1;0>:f      r37.5<0>:f       {Compacted}
        mad (8|M0)               r42.0<1>:f    r42.0<1;0>:f      r62.0<1;0>:f      r37.5<0>:f       {Compacted}
        mad (8|M0)               r32.0<1>:f    r32.0<1;0>:f      r63.0<1;0>:f      r37.5<0>:f       {Compacted}
        mad (8|M0)               r43.0<1>:f    r43.0<1;0>:f      r64.0<1;0>:f      r37.5<0>:f       {Compacted}
        mad (8|M0)               r46.0<1>:f    r46.0<1;0>:f      r65.0<1;0>:f      r37.5<0>:f       {Compacted}
        mad (8|M0)               r47.0<1>:f    r47.0<1;0>:f      r66.0<1;0>:f      r37.5<0>:f       {Compacted}
        mad (8|M0)               r33.0<1>:f    r33.0<1;0>:f      r67.0<1;0>:f      r37.5<0>:f       {Compacted}
        mov (8|M0)               r68.0<1>:ud   r26.0<1;1,0>:ud                 
        mov (8|M0)               r69.0<1>:ud   r27.0<1;1,0>:ud                 
        mov (8|M0)               r70.0<1>:ud   r30.0<1;1,0>:ud                 
        mov (8|M0)               r71.0<1>:ud   r28.0<1;1,0>:ud                 
        mov (8|M0)               r72.0<1>:ud   r31.0<1;1,0>:ud                 
        mov (8|M0)               r73.0<1>:ud   r34.0<1;1,0>:ud                  {F@7}
        mov (8|M0)               r74.0<1>:ud   r35.0<1;1,0>:ud                  {F@7}
        mov (8|M0)               r75.0<1>:ud   r29.0<1;1,0>:ud                  {F@7}
        mov (8|M0)               r76.0<1>:ud   r38.0<1;1,0>:ud                  {F@7}
        mov (8|M0)               r77.0<1>:ud   r39.0<1;1,0>:ud                  {F@7}
        mov (8|M0)               r78.0<1>:ud   r42.0<1;1,0>:ud                  {F@6}
        mov (8|M0)               r79.0<1>:f    r32.0<1;1,0>:f                   {Compacted,F@5}
        mov (8|M0)               r80.0<1>:f    r43.0<1;1,0>:f                   {Compacted,F@5}
        mov (8|M0)               r81.0<1>:f    r46.0<1;1,0>:f                   {Compacted,F@5}
        mov (8|M0)               r82.0<1>:f    r47.0<1;1,0>:f                   {Compacted,F@5}
        mov (8|M0)               r83.0<1>:f    r33.0<1;1,0>:f                   {Compacted,F@5}
        send.ugm (8|M0)          null     r8      r68:8   a0.0        0x22004504           {ExBSO,A@4,$11} // wr:1+8, rd:0; store.ugm.d32x8.a32.bss[a0.0]
        send.ugm (8|M0)          null     r17     r76:8   a0.0        0x22004504           {ExBSO,A@1,$12} // wr:1+8, rd:0; store.ugm.d32x8.a32.bss[a0.0]
L1768:
        join (8|M0)                          L1784                                
L1784:
(W)     and (1|M0)               r37.7<1>:d    r3.5<0;1,0>:d     32256:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        mul (8|M0)               acc0.0<1>:f   r28.0<1;1,0>:f    r28.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r29.0<1;1,0>:f    r29.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r32.0<1;1,0>:f    r32.0<1;1,0>:f   {Compacted}
        add (8|M0)               r41.0<1>:d    r37.7<0;1,0>:d    r7.0<1;1,0>:d    {Compacted,I@2}
        mul (8|M0)               acc3.0<1>:f   r33.0<1;1,0>:f    r33.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r30.0<1;0>:f      r30.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r35.0<1;0>:f      r35.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r42.0<1;0>:f      r42.0<1>:f      
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r84      r41     null:0  a0.0        0x22804500           {ExBSO,$13} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
        or (8|M0)                r41.0<1>:d    r41.0<1;1,0>:d    32:w               {Compacted,$13.src}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r27.0<1;0>:f      r27.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r34.0<1;0>:f      r34.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r47.0<1;0>:f      r47.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r39.0<1;0>:f      r39.0<1>:f      
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r92      r41     null:0  a0.0        0x22804500           {ExBSO,$14} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r26.0<1;0>:f      r26.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r31.0<1;0>:f      r31.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r46.0<1;0>:f      r46.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r38.0<1;0>:f      r38.0<1>:f      
(W)     or (1|M0)                r50.1<1>:d    r3.4<0;1,0>:d     8:w              
(W)     or (1|M0)                r50.2<1>:d    r3.4<0;1,0>:d     16:w              
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
(W)     or (1|M0)                r50.3<1>:d    r3.4<0;1,0>:d     24:w              
        or (8|M0)                acc4.0<1>:d   r3.4<0;1,0>:d     r4.0<1;1,0>:uw   {Compacted}
(W)     or (1|M0)                r50.4<1>:d    r3.4<0;1,0>:d     40:w              
        mad (8|M0)               acc1.0<1>:f   acc3.0<1;0>:f     r43.0<1;0>:f      r43.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
(W)     or (1|M0)                r50.5<1>:d    r3.4<0;1,0>:d     48:w              
        add (8|M0)               acc2.0<1>:d   r50.1<0;1,0>:d    r4.0<1;1,0>:uw   {Compacted,A@1}
(W)     or (1|M0)                r50.6<1>:d    r3.4<0;1,0>:d     56:w              
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
        add (8|M0)               acc6.0<1>:d   r50.2<0;1,0>:d    r4.0<1;1,0>:uw   {Compacted,I@7}
        add (8|M0)               r103.0<1>:d   r50.3<0;1,0>:d    r4.0<1;1,0>:uw   {I@7}
(W)     mov (8|M0)               r139.0<1>:f   0.0:f                               {Compacted}
(W)     or (1|M0)                r50.7<1>:d    r3.4<0;1,0>:d     72:w              
        shl (8|M0)               r48.0<1>:d    acc4.0<1;1,0>:d   2:w              
(W)     or (1|M0)                r117.0<1>:d   r3.4<0;1,0>:d     80:w               {Compacted}
        add (8|M0)               r107.0<1>:d   r50.4<0;1,0>:d    r4.0<1;1,0>:uw   {I@7}
        add (8|M0)               r139.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
(W)     or (1|M0)                r117.1<1>:d   r3.4<0;1,0>:d     88:w              
        add (8|M0)               r109.0<1>:d   r50.5<0;1,0>:d    r4.0<1;1,0>:uw   {I@7}
        shl (8|M0)               r51.0<1>:d    acc2.0<1;1,0>:d   2:w              
        add (8|M0)               acc2.0<1>:d   r50.6<0;1,0>:d    r4.0<1;1,0>:uw   {Compacted,I@7}
        shl (8|M0)               r101.0<1>:d   acc6.0<1;1,0>:d   2:w              
(W)     or (1|M0)                r117.2<1>:d   r3.4<0;1,0>:d     104:w              
        shl (8|M0)               r103.0<1>:d   r103.0<1;1,0>:d   2:w               {Compacted,I@7}
(W)     or (1|M0)                r117.3<1>:d   r3.4<0;1,0>:d     112:w              
        add (8|M0)               r115.0<1>:d   r50.7<0;1,0>:d    r4.0<1;1,0>:uw  
        or (8|M0)                r105.0<1>:d   r48.0<1;1,0>:d    128:w               {Compacted}
(W)     or (1|M0)                r117.4<1>:d   r3.4<0;1,0>:d     120:w              
        add (8|M0)               r118.0<1>:d   r117.0<0;1,0>:d   r4.0<1;1,0>:uw  
        shl (8|M0)               r107.0<1>:d   r107.0<1;1,0>:d   2:w               {Compacted}
(W)     mov (4|M0)               r158.0<1>:ud  r139.4<1;1,0>:ud                 {F@1}
        add (8|M0)               acc0.0<1>:d   r117.1<0;1,0>:d   r4.0<1;1,0>:uw   {Compacted}
        shl (8|M0)               r109.0<1>:d   r109.0<1;1,0>:d   2:w               {Compacted}
        shl (8|M0)               r111.0<1>:d   acc2.0<1;1,0>:d   2:w              
        or (8|M0)                r113.0<1>:d   r48.0<1;1,0>:d    256:w               {Compacted}
        add (8|M0)               acc2.0<1>:d   r117.2<0;1,0>:d   r4.0<1;1,0>:uw   {Compacted}
        add (8|M0)               acc6.0<1>:d   r117.3<0;1,0>:d   r4.0<1;1,0>:uw   {Compacted}
        shl (8|M0)               r115.0<1>:d   r115.0<1;1,0>:d   2:w               {Compacted}
        add (8|M0)               acc4.0<1>:d   r117.4<0;1,0>:d   r4.0<1;1,0>:uw   {Compacted,I@7}
        shl (8|M0)               r118.0<1>:d   r118.0<1;1,0>:d   2:w               {Compacted,I@7}
(W)     add (4|M0)               r142.0<1>:f   r139.0<1;1,0>:f   r158.0<1;1,0>:f  {I@7}
        shl (8|M0)               r120.0<1>:d   acc0.0<1;1,0>:d   2:w              
        cmp (8|M0)    (eq)f1.1   null<1>:w     r4.0<1;1,0>:w     0:w              
        or (8|M0)                r122.0<1>:d   r48.0<1;1,0>:d    384:w               {Compacted}
        shl (8|M0)               r124.0<1>:d   acc2.0<1;1,0>:d   2:w              
        shl (8|M0)               r126.0<1>:d   acc6.0<1;1,0>:d   2:w              
        shl (8|M0)               r128.0<1>:d   acc4.0<1;1,0>:d   2:w              
(W)     add (1|M0)               r117.5<1>:f   r142.0<0;1,0>:f   r142.2<0;1,0>:f  {F@1}
(W)     add (1|M0)               r117.6<1>:f   r142.1<0;1,0>:f   r142.3<0;1,0>:f 
(W)     add (1|M0)               r138.0<1>:f   r117.5<0;1,0>:f   r117.6<0;1,0>:f  {F@1}
        mul (8|M0)               r44.0<1>:f    r26.0<1;1,0>:f    r84.0<1;1,0>:f   {Compacted,$13.dst}
        mul (8|M0)               r49.0<1>:f    r27.0<1;1,0>:f    r85.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r100.0<1>:f   r30.0<1;1,0>:f    r86.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r102.0<1>:f   r28.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r104.0<1>:f   r31.0<1;1,0>:f    r88.0<1;1,0>:f   {Compacted}
        send.ugm (8|M0)          null     r48     r44:1   a0.0        0x22000504           {ExBSO,A@5,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r106.0<1>:f   r34.0<1;1,0>:f    r89.0<1;1,0>:f   {Compacted}
        send.ugm (8|M0)          null     r51     r49:1   a0.0        0x22000504           {ExBSO,A@5,$0} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r108.0<1>:f   r35.0<1;1,0>:f    r90.0<1;1,0>:f   {Compacted}
        send.ugm (8|M0)          null     r101    r100:1  a0.0        0x22000504           {ExBSO,A@5,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r110.0<1>:f   r29.0<1;1,0>:f    r91.0<1;1,0>:f   {Compacted}
        send.ugm (8|M0)          null     r103    r102:1  a0.0        0x22000504           {ExBSO,A@5,$2} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r112.0<1>:f   r38.0<1;1,0>:f    r92.0<1;1,0>:f   {Compacted,$14.dst}
        send.ugm (8|M0)          null     r105    r104:1  a0.0        0x22000504           {ExBSO,A@5,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r114.0<1>:f   r39.0<1;1,0>:f    r93.0<1;1,0>:f   {Compacted}
        send.ugm (8|M0)          null     r107    r106:1  a0.0        0x22000504           {ExBSO,A@5,$4} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r116.0<1>:f   r42.0<1;1,0>:f    r94.0<1;1,0>:f   {Compacted}
        send.ugm (8|M0)          null     r109    r108:1  a0.0        0x22000504           {ExBSO,A@5,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r119.0<1>:f   r32.0<1;1,0>:f    r95.0<1;1,0>:f   {Compacted}
        send.ugm (8|M0)          null     r111    r110:1  a0.0        0x22000504           {ExBSO,A@5,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r121.0<1>:f   r43.0<1;1,0>:f    r96.0<1;1,0>:f   {Compacted}
        send.ugm (8|M0)          null     r113    r112:1  a0.0        0x22000504           {ExBSO,A@5,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r123.0<1>:f   r46.0<1;1,0>:f    r97.0<1;1,0>:f   {Compacted}
        send.ugm (8|M0)          null     r115    r114:1  a0.0        0x22000504           {ExBSO,A@5,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r125.0<1>:f   r47.0<1;1,0>:f    r98.0<1;1,0>:f   {Compacted}
        send.ugm (8|M0)          null     r118    r116:1  a0.0        0x22000504           {ExBSO,A@5,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r127.0<1>:f   r33.0<1;1,0>:f    r99.0<1;1,0>:f   {Compacted}
        send.ugm (8|M0)          null     r120    r119:1  a0.0        0x22000504           {ExBSO,A@5,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r122    r121:1  a0.0        0x22000504           {ExBSO,A@4,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r124    r123:1  a0.0        0x22000504           {ExBSO,A@3,$14} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r126    r125:1  a0.0        0x22000504           {ExBSO,A@2,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r128    r127:1  a0.0        0x22000504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
(~f1.1) goto (8|M0)                          L3216                  L3216                
L3192:
(W)     shl (1|M0)               r143.0<1>:d   r3.2<0;1,0>:d     2:w               {Compacted}
(W)     send.slm (1|M0)          null     r143    r138:1  0x0            0x02008504           {A@1,$15} // wr:1+1, rd:0; store.slm.d32x1t.a32
L3216:
        join (8|M0)                          L3232                                
L3232:
(W)     send.slm (1|M0)          r146     r2      null:0  0x0            0x0210001F           {$0} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r147.2<1>:f   0.0:f                               {Compacted}
(W)     mov (2|M0)               r147.10<1>:ub  r2.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r146.0<1;1,0>:ud                 {$0.dst}
(W)     send.gtwy (1|M0)         null     r147    null:0  0x0            0x02000004           {A@2,$1} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (8|M0)    (eq)f0.0   null<1>:w     r1.0<1;1,0>:w     0:w              
(~f0.0) goto (8|M0)                          L3784                  L3784                
L3352:
(W)     mov (1|M0)               r151.0<1>:ud  0x0:uw                             
(W)     mov (1|M0)               r153.0<1>:ud  0x20:uw                             
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r155.0<1>:ud  r3.0<0;1,0>:d     2:w              
(W)     send.slm (1|M0)          r150     r151    null:0  0x0            0x0210C500           {A@4,$2} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     send.slm (1|M0)          r154     r153    null:0  0x0            0x0210C500           {A@3,$3} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     add (1|M0)               r117.7<1>:f   r150.0<0;1,0>:f   0.0:f               {Compacted,$2.dst}
        sync.nop                             null                             {Compacted,$15.src}
(W)     add (1|M0)               r138.1<1>:f   r117.7<0;1,0>:f   r150.1<0;1,0>:f  {F@1}
(W)     add (1|M0)               r138.2<1>:f   r138.1<0;1,0>:f   r150.2<0;1,0>:f  {F@1}
(W)     add (1|M0)               r138.3<1>:f   r138.2<0;1,0>:f   r150.3<0;1,0>:f  {F@1}
(W)     add (1|M0)               r138.4<1>:f   r138.3<0;1,0>:f   r150.4<0;1,0>:f  {F@1}
(W)     add (1|M0)               r138.5<1>:f   r138.4<0;1,0>:f   r150.5<0;1,0>:f  {F@1}
(W)     add (1|M0)               r138.6<1>:f   r138.5<0;1,0>:f   r150.6<0;1,0>:f  {F@1}
(W)     add (1|M0)               r138.7<1>:f   r138.6<0;1,0>:f   r150.7<0;1,0>:f  {F@1}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     add (1|M0)               r142.4<1>:f   r138.7<0;1,0>:f   r154.0<0;1,0>:f  {F@1}
(W)     add (1|M0)               r142.5<1>:f   r142.4<0;1,0>:f   r154.1<0;1,0>:f  {F@1}
(W)     add (1|M0)               r142.6<1>:f   r142.5<0;1,0>:f   r154.2<0;1,0>:f  {F@1}
(W)     add (1|M0)               r142.7<1>:f   r142.6<0;1,0>:f   r154.3<0;1,0>:f  {F@1}
(W)     add (1|M0)               r143.1<1>:f   r142.7<0;1,0>:f   r154.4<0;1,0>:f  {F@1}
(W)     add (1|M0)               r143.2<1>:f   r143.1<0;1,0>:f   r154.5<0;1,0>:f  {F@1}
(W)     add (1|M0)               r143.3<1>:f   r143.2<0;1,0>:f   r154.6<0;1,0>:f  {F@1}
(W)     add (1|M0)               r143.4<1>:f   r143.3<0;1,0>:f   r154.7<0;1,0>:f  {F@1}
(W)     mul (1|M0)               r143.5<1>:f   r143.4<0;1,0>:f   0x3A000000:f               {F@1}
(W)     add (1|M0)               r143.6<1>:f   r143.5<0;1,0>:f   r5.4<0;1,0>:f    {F@1}
(W)     math.rsqt (1|M0)         r156.0<1>:f   r143.6<0;1,0>:f                  {@1,$4}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r155    r156:1  a0.0        0x22008504           {ExBSO,$4} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L3784:
        join (8|M0)                          L3800                                
L3800:
(W)     mov (8|M0)               r255.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r255    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L3824:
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
