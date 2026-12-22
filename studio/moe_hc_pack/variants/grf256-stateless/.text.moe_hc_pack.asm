// moe_hc_pack as ocloc compiles the shipped moe_hc_pack.cl with -cl-intel-256-GRF-per-thread and 64-bit stateless addressing: 256 GRF, not hand-edited.
L0:
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r255    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r214.0<1>:ud  r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (1|M0)               r215.4<2>:b   r214.8<0;1,0>:b                  {A@1}
(W)     mov (1|M0)               r215.0<1>:d   r214.1<0;1,0>:d                 
(W)     mov (8|M0)               r216.0<1>:w   0x76543210:v                              
(W)     mov (1|M0)               r216.5<1>:d   r2.2<0;1,0>:d                    {$0.dst}
(W)     mov (1|M0)               r216.6<1>:d   r2.3<0;1,0>:d                   
(W)     mov (1|M0)               r215.2<1>:d   r215.4<0;1,0>:ub                 {I@5}
(W)     shl (1|M0)               r3.3<1>:d     r215.0<0;1,0>:d   11:w               {Compacted,I@5}
        shl (8|M0)               r10.0<1>:w    r216.0<1;1,0>:w   6:w               {I@5}
(W)     shl (1|M0)               r16.0<1>:d    r215.0<0;1,0>:d   4:w               {Compacted}
(W)     shl (1|M0)               r25.0<1>:d    r215.0<0;1,0>:d   14:w               {Compacted}
(W)     shl (1|M0)               r216.4<1>:d   r215.2<0;1,0>:d   7:w               {I@5}
(W)     mul (1|M0)               r215.6<1>:d   r215.0<0;1,0>:d   260:w               {Compacted}
        mov (8|M0)               r13.0<1>:d    r10.0<1;1,0>:uw                  {I@5}
(W)     shl (1|M0)               r19.0<1>:d    r16.0<0;1,0>:d    2:w               {Compacted,I@5}
(W)     shl (1|M0)               r30.0<1>:d    r25.0<0;1,0>:d    2:w               {Compacted,I@5}
(W)     addc (1|M0)              r4.0<1>:ud    r3.3<0;1,0>:ud    r216.4<0;1,0>:ud {AccWrEn,I@5}
(W)     shl (1|M0)               r22.0<1>:d    r216.4<0;1,0>:d   2:w               {Compacted}
(W)     shr (1|M0)               r26.0<1>:ud   r216.4<0;1,0>:ud  30:w              
(W)     shr (1|M0)               r32.0<1>:ud   r25.0<0;1,0>:ud   30:w              
(W)     add (1|M0)               r34.0<1>:d    r16.0<0;1,0>:d    8:w               {Compacted}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r6.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@6}
(W)     shr (1|M0)               r7.0<1>:ud    r4.0<0;1,0>:ud    30:w              
(W)     add (1|M0)               r38.0<1>:d    r25.0<0;1,0>:d    2048:w              
(W)     shl (1|M0)               r37.0<1>:d    r34.0<0;1,0>:d    2:w               {Compacted,I@5}
(W)     shl (1|M0)               r8.0<1>:d     r5.0<0;1,0>:d     2:w               {Compacted,I@5}
(W)     addc (1|M0)              r9.0<1>:ud    r6.0<0;1,0>:ud    r2.0<0;1,0>:ud   {AccWrEn,I@5}
(W)     shr (1|M0)               r62.0<1>:ud   r16.0<0;1,0>:ud   30:w              
(W)     shl (1|M0)               r41.0<1>:d    r38.0<0;1,0>:d    2:w               {Compacted,I@5}
(W)     shr (1|M0)               r44.0<1>:ud   r38.0<0;1,0>:ud   30:w              
(W)     or (1|M0)                r11.0<1>:d    r8.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted,I@5}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r15.0<1>:ud   r9.0<0;1,0>:ud    r13.0<1;1,0>:ud  {AccWrEn,Compacted,I@6}
(W)     add (1|M0)               r79.0<1>:d    r215.6<0;1,0>:d   256:w               {Compacted}
(W)     mov (1|M0)               r215.3<1>:f   0xBF317200:f                              
(W)     mov (1|M0)               r215.4<1>:f   0xB5BFBE8E:f                              
(W)     add3 (1|M0)              r14.0<1>:ud   r12.0<0;0>:ud     r11.0<0;0>:ud     r2.1<0>:ud       {I@3}
(W)     shr (1|M0)               r111.0<1>:ud  r34.0<0;1,0>:ud   30:w              
(W)     shl (1|M0)               r81.0<1>:d    r79.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shr (1|M0)               r84.0<1>:ud   r79.0<0;1,0>:ud   30:w              
(W)     shl (1|M0)               r215.5<1>:d   r215.0<0;1,0>:d   13:w               {Compacted}
        add (8|M0)               r17.0<1>:ud   acc0.0<1;1,0>:ud  r14.0<0;1,0>:ud  {I@5}
        addc (8|M0)              r18.0<1>:ud   r15.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted}
        mov (8|M0)               r91.0<2>:d    r15.0<1;1,0>:d                  
(W)     mov (1|M0)               r216.7<1>:d   r1.2<0;1,0>:d                   
(W)     add (1|M0)               r200.0<1>:d   r215.5<0;1,0>:d   r216.4<0;1,0>:d  {I@5}
        mov (8|M0)               r91.1<2>:d    r17.0<1;1,0>:d                   {I@5}
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r21.0<1>:ud   r19.0<0;1,0>:ud   r2.4<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r223.0<1>:d   r1.3<0;1,0>:d                   
        mov (8|M0)               r224.0<1>:d   r216.0<1;1,0>:uw                
        send.ugm (8|M0)          r95      r91     null:0  0x0            0x04804580           {A@5,$1} // wr:2+0, rd:8; load.ugm.d32x8.a64
        add (8|M0)               r93.1<2>:ud   r20.0<1;1,0>:ud   r17.0<1;1,0>:ud  {Compacted,I@4}
(W)     mov (1|M0)               r23.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r24.0<1>:ud   r22.0<0;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r66.0<2>:f    r21.0<0;1,0>:f                   {Compacted,I@6}
        mov (8|M0)               r93.0<2>:d    r18.0<1;1,0>:d                  
(W)     mov (1|M0)               r223.1<1>:d   r1.4<0;1,0>:d                   
(W)     add3 (1|M0)              r66.1<2>:ud   r23.0<0;0>:ud     r62.0<0;0>:ud     r2.5<0>:ud       {I@4}
(W)     mov (1|M0)               r27.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r29.0<1>:ud   r24.0<0;1,0>:ud   r13.0<1;1,0>:ud  {AccWrEn,Compacted,I@5}
        send.ugm (8|M0)          r103     r93     null:0  0x0            0x04804580           {A@5,$2} // wr:2+0, rd:8; load.ugm.d32x8.a64
(W)     mov (1|M0)               r93.1<1>:f    0x4F800000:f                               {Compacted,$2.src}
(W)     send.ugm (1|M0)          r70      r66     null:0  0x0            0x02108580           {A@2,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     add3 (1|M0)              r28.0<1>:ud   r27.0<0;0>:ud     r26.0<0;0>:ud     r2.7<0>:ud       {I@2}
(W)     mov (1|M0)               r223.2<1>:d   r1.5<0;1,0>:d                   
(W)     shl (1|M0)               r215.7<1>:d   r215.2<0;1,0>:d   2:w              
        add (8|M0)               r31.0<1>:ud   acc0.0<1;1,0>:ud  r28.0<0;1,0>:ud  {I@3}
        addc (8|M0)              r33.0<1>:ud   r29.0<1;1,0>:ud   r30.0<0;1,0>:ud  {AccWrEn,Compacted}
        add3 (8|M0)              r35.0<1>:ud   acc0.0<1;0>:ud    r31.0<1;0>:ud     r32.0<0>:ud      {I@2}
        addc (8|M0)              r36.0<1>:ud   r33.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r113.0<2>:d   r33.0<1;1,0>:d                  
(W)     shl (1|M0)               r33.0<1>:d    r200.0<0;1,0>:d   2:w               {Compacted}
        mov (8|M0)               r113.1<2>:d   r35.0<1;1,0>:d                   {I@4}
        mov (8|M0)               r39.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r40.0<1>:ud   r37.0<0;1,0>:ud   r3.0<0;1,0>:ud   {AccWrEn}
        send.ugm (8|M0)          r120     r113    null:0  0x0            0x04804580           {A@3,$4} // wr:2+0, rd:8; load.ugm.d32x8.a64
        add (8|M0)               r115.1<2>:ud  r39.0<1;1,0>:ud   r35.0<1;1,0>:ud  {Compacted,I@2}
(W)     mov (1|M0)               r42.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r45.0<1>:ud   r29.0<1;1,0>:ud   r41.0<0;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r115.0<2>:d   r36.0<1;1,0>:d                  
(W)     mov (1|M0)               r118.0<2>:f   r40.0<0;1,0>:f                   {Compacted,I@5}
(W)     add3 (1|M0)              r112.0<1>:ud  r42.0<0;0>:ud     r111.0<0;0>:ud    r3.1<0>:ud       {I@3}
        add3 (8|M0)              r46.0<1>:ud   acc0.0<1;0>:ud    r31.0<1;0>:ud     r44.0<0>:ud     
        addc (8|M0)              r47.0<1>:ud   r45.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted,I@4}
        mov (8|M0)               r137.0<2>:d   r45.0<1;1,0>:d                  
        send.ugm (8|M0)          r128     r115    null:0  0x0            0x04804580           {A@5,$5} // wr:2+0, rd:8; load.ugm.d32x8.a64
(W)     mov (1|M0)               r118.1<2>:d   r112.0<0;1,0>:d                  {I@4}
        mov (8|M0)               r137.1<2>:d   r46.0<1;1,0>:d                   {I@4}
        mov (8|M0)               r48.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r49.0<1>:ud   r45.0<1;1,0>:ud   0x2000:ud              {AccWrEn}
(W)     send.ugm (1|M0)          r136     r118    null:0  0x0            0x0210B580           {A@1,$6} // wr:1+0, rd:1; load.ugm.d32x4t.a64
        send.ugm (8|M0)          r148     r137    null:0  0x0            0x04804580           {A@3,$7} // wr:2+0, rd:8; load.ugm.d32x8.a64
        add (8|M0)               r139.1<2>:ud  r48.0<1;1,0>:ud   r46.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r50.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r51.0<1>:ud   r45.0<1;1,0>:ud   0x2020:ud              {AccWrEn}
        mov (8|M0)               r139.0<2>:d   r47.0<1;1,0>:d                  
        add (8|M0)               r164.1<2>:ud  r50.0<1;1,0>:ud   r46.0<1;1,0>:ud  {Compacted,I@3}
        mov (8|M0)               r52.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r53.0<1>:ud   r45.0<1;1,0>:ud   0x4000:ud              {AccWrEn}
        mov (8|M0)               r164.0<2>:d   r49.0<1;1,0>:d                  
        send.ugm (8|M0)          r156     r139    null:0  0x0            0x04804580           {A@5,$8} // wr:2+0, rd:8; load.ugm.d32x8.a64
        add (8|M0)               r166.1<2>:ud  r52.0<1;1,0>:ud   r46.0<1;1,0>:ud  {Compacted,I@3}
        mov (8|M0)               r54.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r55.0<1>:ud   r45.0<1;1,0>:ud   0x4020:ud              {AccWrEn}
        mov (8|M0)               r166.0<2>:d   r51.0<1;1,0>:d                  
        send.ugm (8|M0)          r180     r164    null:0  0x0            0x04804580           {A@5,$9} // wr:2+0, rd:8; load.ugm.d32x8.a64
        add (8|M0)               r196.1<2>:ud  r54.0<1;1,0>:ud   r46.0<1;1,0>:ud  {Compacted,I@3}
        mov (8|M0)               r56.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r57.0<1>:ud   r45.0<1;1,0>:ud   0x6000:ud              {AccWrEn}
        mov (8|M0)               r196.0<2>:d   r53.0<1;1,0>:d                  
        send.ugm (8|M0)          r188     r166    null:0  0x0            0x04804580           {A@5,$10} // wr:2+0, rd:8; load.ugm.d32x8.a64
        add (8|M0)               r198.1<2>:ud  r56.0<1;1,0>:ud   r46.0<1;1,0>:ud  {Compacted,I@3}
        mov (8|M0)               r58.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r59.0<1>:ud   r45.0<1;1,0>:ud   0x6020:ud              {AccWrEn}
        mov (8|M0)               r198.0<2>:d   r55.0<1;1,0>:d                  
        send.ugm (8|M0)          r204     r196    null:0  0x0            0x04804580           {A@5,$11} // wr:2+0, rd:8; load.ugm.d32x8.a64
        add (8|M0)               r28.1<2>:ud   r58.0<1;1,0>:ud   r46.0<1;1,0>:ud  {Compacted,I@3}
        mov (8|M0)               r60.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r61.0<1>:ud   r40.0<0;1,0>:ud   0x10:ud              {AccWrEn}
        mov (8|M0)               r28.0<2>:d    r57.0<1;1,0>:d                  
        send.ugm (8|M0)          r20      r198    null:0  0x0            0x04804580           {A@5,$12} // wr:2+0, rd:8; load.ugm.d32x8.a64
        add (8|M0)               r30.1<2>:ud   r60.0<1;1,0>:ud   r46.0<1;1,0>:ud  {Compacted,I@3}
(W)     mov (1|M0)               r63.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r64.0<1>:ud   r45.0<1;1,0>:ud   0x8000:ud              {AccWrEn}
        mov (8|M0)               r30.0<2>:d    r59.0<1;1,0>:d                  
        send.ugm (8|M0)          r36      r28     null:0  0x0            0x04804580           {A@5,$13} // wr:2+0, rd:8; load.ugm.d32x8.a64
(W)     mov (1|M0)               r32.0<2>:f    r61.0<0;1,0>:f                   {Compacted}
(W)     add (1|M0)               r32.1<2>:ud   r63.0<0;1,0>:ud   r112.0<0;1,0>:ud {Compacted,I@3}
        mov (8|M0)               r67.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r68.0<1>:ud   r45.0<1;1,0>:ud   0x8020:ud              {AccWrEn}
        send.ugm (8|M0)          r48      r30     null:0  0x0            0x04804580           {A@4,$14} // wr:2+0, rd:8; load.ugm.d32x8.a64
(W)     shr (1|M0)               r61.0<1>:ud   r200.0<0;1,0>:ud  30:w               {F@1}
(W)     send.ugm (1|M0)          r56      r32     null:0  0x0            0x0210B580           {A@4,$15} // wr:1+0, rd:1; load.ugm.d32x4t.a64
        add (8|M0)               r57.1<2>:ud   r67.0<1;1,0>:ud   r46.0<1;1,0>:ud  {Compacted,I@3}
        mov (8|M0)               r71.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r72.0<1>:ud   r45.0<1;1,0>:ud   0xA000:ud              {AccWrEn}
        mov (8|M0)               r57.0<2>:d    r64.0<1;1,0>:d                  
        add (8|M0)               r59.1<2>:ud   r71.0<1;1,0>:ud   r46.0<1;1,0>:ud  {Compacted,I@3}
        mov (8|M0)               r73.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r74.0<1>:ud   r45.0<1;1,0>:ud   0xA020:ud              {AccWrEn}
        mov (8|M0)               r59.0<2>:d    r68.0<1;1,0>:d                  
(W)     mul (1|M0)               r119.0<1>:f   r70.0<0;1,0>:f    -1.442695e+00:f               {$3.dst}
(W)     cmp (1|M0)    (gt)f1.1   null<1>:f     r70.0<0;1,0>:f    105.0:f              
        mov (8|M0)               r75.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r76.0<1>:ud   r45.0<1;1,0>:ud   0xC000:ud              {AccWrEn}
(W)     cmp (1|M0)    (lt)f1.0   null<1>:f     r70.0<0;1,0>:f    -105.0:f              
(W)     rndz (1|M0)              r141.0<1>:f   r119.0<0;1,0>:f                  {Compacted,F@3}
        sync.nop                             null                             {Compacted,$9.src}
        add (8|M0)               r164.1<2>:ud  r73.0<1;1,0>:ud   r46.0<1;1,0>:ud  {Compacted,I@5}
        sync.nop                             null                             {Compacted,$10.src}
        add (8|M0)               r166.1<2>:ud  r75.0<1;1,0>:ud   r46.0<1;1,0>:ud  {Compacted,I@3}
        mov (8|M0)               r77.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r78.0<1>:ud   r45.0<1;1,0>:ud   0xC020:ud              {AccWrEn}
(W)     mad (1|M0)               r170.0<1>:f   -r70.0<0;0>:f     r215.3<0;0>:f     r141.0<0>:f      {F@1}
(W)     math.exp (1|M0)          r63.0<1>:f    r141.0<0;1,0>:f                  {$0}
        mov (8|M0)               r80.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r219.0<1>:ud  r1.0<0;1,0>:ud    r13.0<1;1,0>:ud  {AccWrEn,Compacted}
(W)     mad (1|M0)               r201.0<1>:f   r170.0<0;0>:f     r215.4<0;0>:f     r141.0<0>:f      {Compacted,F@1}
        sync.nop                             null                             {Compacted,$13.src}
        add (8|M0)               r28.1<2>:ud   r77.0<1;1,0>:ud   r46.0<1;1,0>:ud  {Compacted,I@4}
        sync.nop                             null                             {Compacted,$6.src}
        send.ugm (8|M0)          r112     r57     null:0  0x0            0x04804580           {$3} // wr:2+0, rd:8; load.ugm.d32x8.a64
        sync.nop                             null                             {Compacted,$14.src}
        add (8|M0)               r30.1<2>:ud   r80.0<1;1,0>:ud   r46.0<1;1,0>:ud  {Compacted,I@3}
        add (8|M0)               r226.0<1>:ud  acc0.0<1;1,0>:ud  r1.1<0;1,0>:ud  
(W)     addc (1|M0)              r82.0<1>:ud   r81.0<0;1,0>:ud   r216.5<0;1,0>:ud {AccWrEn}
(W)     mul (1|M0)               r141.1<1>:f   r201.0<0;1,0>:f   1.442695e+00:f               {F@1}
        mov (8|M0)               r164.0<2>:d   r72.0<1;1,0>:d                  
        mov (8|M0)               r166.0<2>:d   r74.0<1;1,0>:d                  
        mov (8|M0)               r28.0<2>:d    r76.0<1;1,0>:d                  
(W)     mov (1|M0)               r86.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r88.0<2>:f    r82.0<0;1,0>:f                   {Compacted,I@5}
        sync.nop                             null                             {Compacted,F@2}
(W)     math.exp (1|M0)          r63.1<1>:f    r141.1<0;1,0>:f                  {$1}
(W)     add3 (1|M0)              r88.1<2>:ud   r86.0<0;0>:ud     r84.0<0;0>:ud     r216.6<0>:ud     {I@1}
        addc (8|M0)              r62.0<1>:ud   r219.0<1;1,0>:ud  r33.0<0;1,0>:ud  {AccWrEn,Compacted}
        sync.allrd                           ($0,$1)                
        send.ugm (8|M0)          r140     r59     null:0  0x0            0x04804580           {$2} // wr:2+0, rd:8; load.ugm.d32x8.a64
        send.ugm (8|M0)          r172     r164    null:0  0x0            0x04804580           {$4} // wr:2+0, rd:8; load.ugm.d32x8.a64
        sync.allwr                           ($0,$1)                
(W)     mul (1|M0)               r33.0<1>:f    r63.0<0;1,0>:f    r63.1<0;1,0>:f   {Compacted,I@1}
        sync.nop                             null                             {Compacted,F@2}
(W)     send.ugm (1|M0)          r90      r88     null:0  0x0            0x02108580           {$0} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        add3 (8|M0)              r168.0<1>:ud  acc0.0<1;0>:ud    r226.0<1;0>:ud    r61.0<0>:ud     
(W)     mov (1|M0)               r61.0<1>:f    0x4F800000:f                               {Compacted,I@1}
        mov (8|M0)               r88.0<2>:d    r62.0<1;1,0>:d                   {$0.src}
(W)     add (1|M0)               r93.0<1>:f    r33.0<0;1,0>:f    1.0:f               {Compacted,F@2}
        addc (8|M0)              r169.0<1>:ud  r62.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r12      r166    null:0  0x0            0x04804580           {$5} // wr:2+0, rd:8; load.ugm.d32x8.a64
        mov (8|M0)               r30.0<2>:d    r78.0<1;1,0>:d                  
        send.ugm (8|M0)          r72      r28     null:0  0x0            0x04804580           {A@1,$6} // wr:2+0, rd:8; load.ugm.d32x8.a64
(W&~f1.1) sel (1|M0)             r44.0<1>:f    r93.0<0;1,0>:f    1.0:f               {F@1}
        mov (8|M0)               r32.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$15.src}
        mov (8|M0)               r88.1<2>:d    r168.0<1;1,0>:d                 
        send.ugm (8|M0)          r80      r30     null:0  0x0            0x04804580           {$7} // wr:2+0, rd:8; load.ugm.d32x8.a64
(W&~f1.0) sel (1|M0)             r46.0<1>:f    r44.0<0;1,0>:f    inf:f               {F@1}
        add (8|M0)               r221.1<2>:ud  r32.0<1;1,0>:ud   r168.0<1;1,0>:ud {Compacted,I@2}
        mov (8|M0)               r221.0<2>:d   r169.0<1;1,0>:d                 
        send.ugm (8|M0)          r164     r88     null:0  0x0            0x04804580           {A@1,$8} // wr:2+0, rd:8; load.ugm.d32x8.a64
        sync.nop                             null                             {Compacted,$15.dst}
(W)     and (1|M0)    (eq)f1.0   r56.4<1>:d    r46.0<0;1,0>:d    2139095040:d               {F@1}
(W)     and (1|M0)    (eq)f1.1   r59.0<1>:d    r46.0<0;1,0>:d    2139095040:d               {$2.src}
(W)     and (1|M0)    (eq)f0.1   r57.0<1>:d    r46.0<0;1,0>:d    2139095040:d               {$3.src}
(W)     and (1|M0)    (eq)f0.0   r58.0<1>:d    r46.0<0;1,0>:d    2139095040:d              
(W)     and (1|M0)               r62.0<1>:d    r46.0<0;1,0>:d    8388607:d              
        send.ugm (8|M0)          r28      r221    null:0  0x0            0x04804580           {$15} // wr:2+0, rd:8; load.ugm.d32x8.a64
(W&f1.0) sel (1|M0)              r63.0<1>:f    r61.0<0;1,0>:f    1.0:f              
(W)     and (1|M0)    (eq)f1.0   r64.0<1>:d    r46.0<0;1,0>:d    2139095040:d               {F@1}
(W&f1.1) sel (1|M0)              r69.0<1>:f    r61.0<0;1,0>:f    1.0:f              
(W)     and (1|M0)    (eq)f1.1   r70.0<1>:d    r46.0<0;1,0>:d    2139095040:d               {F@1}
(W&f0.1) sel (1|M0)              r65.0<1>:f    r61.0<0;1,0>:f    1.0:f              
(W&f0.0) sel (1|M0)              r67.0<1>:f    r61.0<0;1,0>:f    1.0:f              
(W)     and (1|M0)    (eq)f0.1   r66.0<1>:d    r46.0<0;1,0>:d    2139095040:d               {F@2}
(W)     and (1|M0)    (eq)f0.0   r68.0<1>:d    r46.0<0;1,0>:d    2139095040:d               {F@1}
(W&f1.0) sel (1|M0)              r71.0<1>:f    r61.0<0;1,0>:f    1.0:f              
        sync.nop                             null                             {Compacted,$0.dst}
(W)     and (1|M0)    (eq)f1.0   r90.1<1>:d    r46.0<0;1,0>:d    2139095040:d               {F@1}
(W&f1.1) sel (1|M0)              r137.0<1>:f   r61.0<0;1,0>:f    1.0:f               {$7.src}
(W)     and (1|M0)    (eq)f1.1   r138.0<1>:d   r46.0<0;1,0>:d    2139095040:d               {F@1}
(W&f0.1) sel (1|M0)              r93.0<1>:f    r61.0<0;1,0>:f    1.0:f              
(W&f0.0) sel (1|M0)              r111.0<1>:f   r61.0<0;1,0>:f    1.0:f              
        sync.nop                             null                             {Compacted,$6.dst}
(W)     and (1|M0)    (eq)f0.0   r136.4<1>:d   r46.0<0;1,0>:d    2139095040:d               {F@1}
(W&f1.0) sel (1|M0)              r139.0<1>:f   r61.0<0;1,0>:f    1.0:f               {$8.src}
        sync.nop                             null                             {Compacted,$11.src}
(W)     and (1|M0)    (eq)f1.0   r196.0<1>:d   r46.0<0;1,0>:d    2139095040:d               {F@1}
(W&f1.1) sel (1|M0)              r201.0<1>:f   r61.0<0;1,0>:f    1.0:f              
(W)     and (1|M0)    (eq)f1.1   r202.0<1>:d   r46.0<0;1,0>:d    2139095040:d               {F@1}
(W&f0.0) sel (1|M0)              r199.0<1>:f   r61.0<0;1,0>:f    1.0:f               {$12.src}
(W)     and (1|M0)    (eq)f0.0   r200.1<1>:d   r46.0<0;1,0>:d    2139095040:d               {F@1}
(W&f1.0) sel (1|M0)              r203.0<1>:f   r61.0<0;1,0>:f    1.0:f              
(W)     cmp (1|M0)    (ge)f1.0   null<1>:ud    r56.4<0;1,0>:ud   0x64000000:ud              {F@1}
(W&f1.1) sel (1|M0)              r3.0<1>:f     r61.0<0;1,0>:f    1.0:f              
(W)     cmp (1|M0)    (ge)f1.1   null<1>:ud    r59.0<0;1,0>:ud   0x64000000:ud              {F@1}
(W&f0.0) sel (1|M0)              r2.0<1>:f     r61.0<0;1,0>:f    1.0:f              
(W)     cmp (1|M0)    (ge)f0.0   null<1>:ud    r58.0<0;1,0>:ud   0x64000000:ud              {F@1}
(W&~f1.0) sel (1|M0)             r5.0<1>:f     r63.0<0;1,0>:f    0x2F800000:f              
(W)     cmp (1|M0)    (ge)f1.0   null<1>:ud    r64.0<0;1,0>:ud   0x64000000:ud              {F@1}
(W&~f1.1) sel (1|M0)             r8.0<1>:f     r69.0<0;1,0>:f    0x2F800000:f              
(W)     cmp (1|M0)    (ge)f1.1   null<1>:ud    r70.0<0;1,0>:ud   0x64000000:ud              {F@1}
(W&~f0.0) sel (1|M0)             r7.0<1>:f     r67.0<0;1,0>:f    0x2F800000:f              
(W)     cmp (1|M0)    (ge)f0.0   null<1>:ud    r68.0<0;1,0>:ud   0x64000000:ud              {F@1}
(W&~f1.0) sel (1|M0)             r9.0<1>:f     r71.0<0;1,0>:f    0x2F800000:f              
(W)     cmp (1|M0)    (ge)f1.0   null<1>:ud    r90.1<0;1,0>:ud   0x64000000:ud              {F@1}
(W&~f1.1) sel (1|M0)             r44.0<1>:f    r137.0<0;1,0>:f   0x2F800000:f              
(W)     cmp (1|M0)    (ge)f1.1   null<1>:ud    r138.0<0;1,0>:ud  0x64000000:ud              {F@1}
(W)     mul (1|M0)               r137.0<1>:f   r46.0<0;1,0>:f    r7.0<0;1,0>:f    {Compacted}
(W&~f0.0) sel (1|M0)             r11.0<1>:f    r111.0<0;1,0>:f   0x2F800000:f              
(W)     cmp (1|M0)    (ge)f0.0   null<1>:ud    r136.4<0;1,0>:ud  0x64000000:ud              {F@1}
(W)     mul (1|M0)               r111.0<1>:f   r46.0<0;1,0>:f    r5.0<0;1,0>:f    {Compacted}
(W)     math.inv (1|M0)          r7.1<1>:f     r137.0<0;1,0>:f                  {$0}
(W&~f1.1) sel (1|M0)             r56.5<1>:f    r201.0<0;1,0>:f   0x2F800000:f              
(W)     cmp (1|M0)    (ge)f1.1   null<1>:ud    r202.0<0;1,0>:ud  0x64000000:ud              {A@1}
(W)     math.inv (1|M0)          r5.1<1>:f     r111.0<0;1,0>:f                  {$9}
        mul (8|M0)               acc0.0<1>:f   r5.1<0;1,0>:f     r95.0<1;1,0>:f   {Compacted,$9.dst}
(W)     mul (1|M0)               r94.0<1>:f    r90.0<0;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r137.0<1>:f   acc0.0<1;1,0>:f   r5.0<0;1,0>:f    {Compacted,$0.src}
(W)     rndz (1|M0)              r45.0<1>:f    r94.0<0;1,0>:f                   {Compacted,F@2}
(W)     and (1|M0)    (eq)f0.1   r94.0<1>:d    r46.0<0;1,0>:d    2139095040:d               {F@1}
(W)     mad (1|M0)               r47.0<1>:f    -r90.0<0;0>:f     r215.3<0;0>:f     r45.0<0>:f      
(W)     math.exp (1|M0)          r4.0<1>:f     r45.0<0;1,0>:f                   {$1}
(W)     mad (1|M0)               r60.0<1>:f    r47.0<0;0>:f      r215.4<0;0>:f     r45.0<0>:f       {Compacted,F@1}
(W&~f1.0) sel (1|M0)             r45.0<1>:f    r139.0<0;1,0>:f   0x2F800000:f               {$1.src}
(W)     cmp (1|M0)    (ge)f1.0   null<1>:ud    r196.0<0;1,0>:ud  0x64000000:ud              {F@1}
(W&f0.1) sel (1|M0)              r197.0<1>:f   r61.0<0;1,0>:f    1.0:f              
(W)     and (1|M0)    (eq)f0.1   r198.0<1>:d   r46.0<0;1,0>:d    2139095040:d               {F@1}
(W&~f0.0) sel (1|M0)             r47.0<1>:f    r199.0<0;1,0>:f   0x2F800000:f              
(W)     cmp (1|M0)    (ge)f0.0   null<1>:ud    r200.1<0;1,0>:ud  0x64000000:ud              {F@1}
(W)     mul (1|M0)               r45.1<1>:f    r60.0<0;1,0>:f    1.442695e+00:f              
(W)     mul (1|M0)               r139.0<1>:f   r46.0<0;1,0>:f    r9.0<0;1,0>:f    {Compacted}
(W)     mul (1|M0)               r199.0<1>:f   r46.0<0;1,0>:f    r45.0<0;1,0>:f   {Compacted}
(W&~f1.0) sel (1|M0)             r57.1<1>:f    r203.0<0;1,0>:f   0x2F800000:f              
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r62.0<0;1,0>:d    0:w               {F@1}
(W&f0.1) sel (1|M0)              r212.0<1>:f   r61.0<0;1,0>:f    1.0:f              
(W&~f1.1) sel (1|M0)             r61.0<1>:f    r3.0<0;1,0>:f     0x2F800000:f              
(W)     cmp (1|M0)    (ge)f0.1   null<1>:ud    r57.0<0;1,0>:ud   0x64000000:ud              {F@2}
(W)     math.exp (1|M0)          r4.1<1>:f     r45.1<0;1,0>:f                   {$10}
(W)     mov (1|M0)               r58.2<1>:uw   f1.0<0;1,0>:uw                   {Compacted}
(W&~f0.0) sel (1|M0)             r60.0<1>:f    r2.0<0;1,0>:f     0x2F800000:f              
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r62.0<0;1,0>:d    0:w               {F@1}
(W&~f0.1) sel (1|M0)             r6.0<1>:f     r65.0<0;1,0>:f    0x2F800000:f              
(W)     cmp (1|M0)    (ge)f0.1   null<1>:ud    r66.0<0;1,0>:ud   0x64000000:ud              {F@1}
(W)     mov (1|M0)               f1.1<1>:uw    r58.2<0;1,0>:uw                  {I@3}
        sync.nop                             null                             {Compacted,$10.dst}
(W)     mul (1|M0)               r62.1<1>:f    r4.0<0;1,0>:f     r4.1<0;1,0>:f    {$1.dst}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r62.0<0;1,0>:d    0:w              
(W)     math.inv (1|M0)          r9.1<1>:f     r139.0<0;1,0>:f                  {$1}
(W&~f0.1) sel (1|M0)             r10.4<1>:f    r93.0<0;1,0>:f    0x2F800000:f              
(W&~f1.1) cmp (8|M0)  (eq)f1.1   null<1>:d     r56.4<0;1,0>:d    0:w              
(W)     cmp (1|M0)    (ge)f0.1   null<1>:ud    r94.0<0;1,0>:ud   0x64000000:ud              {F@1}
(W&~f0.0) cmp (8|M0)  (eq)f0.0   null<1>:d     r58.0<0;1,0>:d    0:w              
(W)     add (1|M0)               r4.0<1>:f     r62.1<0;1,0>:f    1.0:f               {Compacted}
(W&~f1.0) cmp (8|M0)  (eq)f1.0   null<1>:d     r59.0<0;1,0>:d    0:w              
        mul (8|M0)               acc1.0<1>:f   r7.1<0;1,0>:f     r97.0<1;1,0>:f   {Compacted,$0.dst}
(W)     math.inv (1|M0)          r45.1<1>:f    r199.0<0;1,0>:f                  {$0}
(W)     mov (1|M0)               r58.2<1>:uw   f1.1<0;1,0>:uw                  
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r62.0<0;1,0>:d    0:w              
(W&~f0.1) sel (1|M0)             r46.1<1>:f    r197.0<0;1,0>:f   0x2F800000:f              
(W)     cmp (1|M0)    (ge)f0.1   null<1>:ud    r198.0<0;1,0>:ud  0x64000000:ud              {F@1}
(W)     not (1|M0)               r63.1<1>:uw   f0.0<0;1,0>:uw                   {Compacted}
(W)     not (1|M0)               r61.2<1>:uw   r58.2<0;1,0>:uw                  {I@4}
        mul (8|M0)               r139.0<1>:f   acc1.0<1;1,0>:f   r7.0<0;1,0>:f    {Compacted,$1.src}
(W)     mul (1|M0)               r197.0<1>:f   r46.0<0;1,0>:f    r11.0<0;1,0>:f   {Compacted}
(W)     mul (1|M0)               r201.0<1>:f   r46.0<0;1,0>:f    r47.0<0;1,0>:f   {Compacted}
(W)     mov (1|M0)               r63.0<1>:uw   f1.1<0;1,0>:uw                   {Compacted}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r62.0<0;1,0>:d    0:w              
(W&~f0.1) sel (1|M0)             r59.1<1>:f    r212.0<0;1,0>:f   0x2F800000:f              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r62.0<0;1,0>:d    0:w               {F@1}
(W)     math.inv (1|M0)          r11.1<1>:f    r197.0<0;1,0>:f                  {$11}
        mul (8|M0)               acc2.0<1>:f   r9.1<0;1,0>:f     r99.0<1;1,0>:f   {Compacted,$1.dst}
(W)     mov (1|M0)               r64.2<1>:uw   f1.1<0;1,0>:uw                  
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r62.0<0;1,0>:d    0:w              
(W&~f0.1) cmp (8|M0)  (eq)f0.1   null<1>:d     r57.0<0;1,0>:d    0:w              
        mul (8|M0)               acc3.0<1>:f   r11.1<0;1,0>:f    r101.0<1;1,0>:f  {Compacted,$11.dst}
        mul (8|M0)               r197.0<1>:f   acc2.0<1;1,0>:f   r9.0<0;1,0>:f    {Compacted}
(W)     math.inv (1|M0)          r47.1<1>:f    r201.0<0;1,0>:f                  {$1}
(W)     mov (1|M0)               r65.0<1>:uw   f1.1<0;1,0>:uw                   {Compacted}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r62.0<0;1,0>:d    0:w              
        mul (8|M0)               r199.0<1>:f   acc3.0<1;1,0>:f   r11.0<0;1,0>:f   {Compacted,$0.src}
(W)     mul (1|M0)               r203.0<1>:f   r46.0<0;1,0>:f    r57.1<0;1,0>:f   {Compacted}
(W)     mul (1|M0)               r212.0<1>:f   r46.0<0;1,0>:f    r59.1<0;1,0>:f   {Compacted}
(W)     mul (1|M0)               r2.0<1>:f     r46.0<0;1,0>:f    r60.0<0;1,0>:f   {Compacted}
(W)     mul (1|M0)               r3.0<1>:f     r46.0<0;1,0>:f    r61.0<0;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,A@3}
(W)     math.inv (1|M0)          r57.0<1>:f    r203.0<0;1,0>:f                  {$12}
(W)     mov (1|M0)               r66.2<1>:uw   f1.1<0;1,0>:uw                  
(W)     mov (1|M0)               f1.1<1>:uw    r63.0<0;1,0>:uw                 
(W)     math.inv (1|M0)          r58.0<1>:f    r212.0<0;1,0>:f                  {@3,$13}
        sync.nop                             null                             {Compacted,$1.dst}
        mul (8|M0)               acc4.0<1>:f   r47.1<0;1,0>:f    r105.0<1;1,0>:f  {Compacted,$2.dst}
        mul (8|M0)               acc5.0<1>:f   r57.0<0;1,0>:f    r107.0<1;1,0>:f  {Compacted,$12.dst}
(W)     math.inv (1|M0)          r59.0<1>:f    r2.0<0;1,0>:f                    {@4,$1}
(W&~f1.1) cmp (8|M0)  (eq)f1.1   null<1>:d     r64.0<0;1,0>:d    0:w              
(W)     not (1|M0)               r64.0<1>:uw   f1.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               r212.0<1>:f   acc4.0<1;1,0>:f   r47.0<0;1,0>:f   {Compacted,$13.src}
        mul (8|M0)               r213.0<1>:f   acc5.0<1;1,0>:f   r57.1<0;1,0>:f   {Compacted}
        mul (8|M0)               acc6.0<1>:f   r58.0<0;1,0>:f    r108.0<1;1,0>:f  {Compacted,$13.dst}
(W)     math.inv (1|M0)          r60.1<1>:f    r3.0<0;1,0>:f                    {@6,$14}
(W)     mov (1|M0)               r63.0<1>:uw   f1.1<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r64.2<0;1,0>:uw                 
        mul (8|M0)               r58.0<1>:f    acc6.0<1;1,0>:f   r59.1<0;1,0>:f   {Compacted,$1.dst}
        mul (8|M0)               acc7.0<1>:f   r59.0<0;1,0>:f    r109.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc0.0<1>:f   r60.1<0;1,0>:f    r110.0<1;1,0>:f  {Compacted,$14.dst}
(W)     not (1|M0)               r65.1<1>:uw   r63.0<0;1,0>:uw                  {I@2}
        mul (8|M0)               r91.0<1>:f    acc7.0<1;1,0>:f   r60.0<0;1,0>:f   {Compacted}
(W&~f1.1) cmp (8|M0)  (eq)f1.1   null<1>:d     r66.0<0;1,0>:d    0:w              
        mul (8|M0)               r92.0<1>:f    acc0.0<1;1,0>:f   r61.0<0;1,0>:f   {Compacted}
(W)     mov (1|M0)               r64.2<1>:uw   f1.1<0;1,0>:uw                  
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r62.0<0;1,0>:d    0:w              
(W)     not (1|M0)               r66.0<1>:uw   r64.2<0;1,0>:uw                  {I@2}
(W)     mov (1|M0)               r67.0<1>:uw   f1.1<0;1,0>:uw                   {Compacted}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r62.0<0;1,0>:d    0:w              
(W)     mov (1|M0)               r68.2<1>:uw   f1.1<0;1,0>:uw                  
(W)     mov (1|M0)               f1.1<1>:uw    r65.0<0;1,0>:uw                 
(W&~f1.1) cmp (8|M0)  (eq)f1.1   null<1>:d     r68.0<0;1,0>:d    0:w              
(W)     mov (1|M0)               r65.0<1>:uw   f1.1<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r66.2<0;1,0>:uw                 
(W)     not (1|M0)               r67.1<1>:uw   r65.0<0;1,0>:uw                  {I@2}
(W&~f1.1) cmp (8|M0)  (eq)f1.1   null<1>:d     r70.0<0;1,0>:d    0:w              
(W)     mov (1|M0)               r66.2<1>:uw   f1.1<0;1,0>:uw                  
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r62.0<0;1,0>:d    0:w              
(W)     not (1|M0)               r68.0<1>:uw   r66.2<0;1,0>:uw                  {I@2}
(W)     mov (1|M0)               r69.0<1>:uw   f1.1<0;1,0>:uw                   {Compacted}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r62.0<0;1,0>:d    0:w              
(W)     mov (1|M0)               r70.0<1>:uw   f1.1<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r67.0<0;1,0>:uw                 
(W&~f1.1) cmp (8|M0)  (eq)f1.1   null<1>:d     r90.1<0;1,0>:d    0:w              
(W)     mov (1|M0)               r67.0<1>:uw   f1.1<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r68.2<0;1,0>:uw                 
(W)     not (1|M0)               r69.1<1>:uw   r67.0<0;1,0>:uw                  {I@2}
(W&~f1.1) cmp (8|M0)  (eq)f1.1   null<1>:d     r94.0<0;1,0>:d    0:w              
(W)     mov (1|M0)               r68.2<1>:uw   f1.1<0;1,0>:uw                  
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r62.0<0;1,0>:d    0:w              
(W)     not (1|M0)               r70.1<1>:uw   r68.2<0;1,0>:uw                  {I@2}
(W)     mov (1|M0)               r71.0<1>:uw   f1.1<0;1,0>:uw                   {Compacted}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r62.0<0;1,0>:d    0:w              
(W)     mov (1|M0)               r90.2<1>:uw   f1.1<0;1,0>:uw                  
(W)     mov (1|M0)               f1.1<1>:uw    r69.0<0;1,0>:uw                 
(W&~f1.1) cmp (8|M0)  (eq)f1.1   null<1>:d     r136.4<0;1,0>:d   0:w              
(W)     mul (1|M0)               r136.4<1>:f   r46.0<0;1,0>:f    r6.0<0;1,0>:f    {Compacted,I@1}
(W)     math.inv (1|M0)          r6.1<1>:f     r136.4<0;1,0>:f                  {@1,$1}
(W)     mov (1|M0)               r69.0<1>:uw   f1.1<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r70.0<0;1,0>:uw                 
(W)     not (1|M0)               r71.1<1>:uw   r69.0<0;1,0>:uw                  {I@2}
(W&~f1.1) cmp (8|M0)  (eq)f1.1   null<1>:d     r138.0<0;1,0>:d   0:w              
(W)     mul (1|M0)               r138.0<1>:f   r46.0<0;1,0>:f    r8.0<0;1,0>:f    {Compacted,I@1}
(W)     math.inv (1|M0)          r8.1<1>:f     r138.0<0;1,0>:f                  {@1,$3}
(W)     mov (1|M0)               r70.0<1>:uw   f1.1<0;1,0>:uw                   {Compacted}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r62.0<0;1,0>:d    0:w              
        mul (8|M0)               acc7.0<1>:f   r6.1<0;1,0>:f     r96.0<1;1,0>:f   {Compacted,$1.dst}
(W)     not (1|M0)               r90.3<1>:uw   r70.0<0;1,0>:uw                  {I@2}
        mul (8|M0)               acc7.0<1>:f   acc7.0<1;1,0>:f   r6.0<0;1,0>:f    {Compacted}
(W)     mov (1|M0)               r93.0<1>:uw   f1.1<0;1,0>:uw                   {Compacted}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r62.0<0;1,0>:d    0:w              
(W)     not (1|M0)               r62.0<1>:uw   f0.1<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               r94.0<1>:uw   f1.1<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r71.0<0;1,0>:uw                 
(W&~f1.1) cmp (8|M0)  (eq)f1.1   null<1>:d     r196.0<0;1,0>:d   0:w              
(W)     mul (1|M0)               r196.0<1>:f   r46.0<0;1,0>:f    r10.4<0;1,0>:f   {Compacted,I@1}
(W)     math.inv (1|M0)          r10.5<1>:f    r196.0<0;1,0>:f                  {@1,$1}
(W)     mov (1|M0)               r71.0<1>:uw   f1.1<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r90.2<0;1,0>:uw                 
        mul (8|M0)               acc4.0<1>:f   r8.1<0;1,0>:f     r98.0<1;1,0>:f   {Compacted,$3.dst}
        mul (8|M0)               acc4.0<1>:f   acc4.0<1;1,0>:f   r8.0<0;1,0>:f    {Compacted}
(W&~f1.1) cmp (8|M0)  (eq)f1.1   null<1>:d     r198.0<0;1,0>:d   0:w              
(W)     mul (1|M0)               r198.0<1>:f   r46.0<0;1,0>:f    r44.0<0;1,0>:f   {Compacted,I@1}
(W)     math.inv (1|M0)          r44.1<1>:f    r198.0<0;1,0>:f                  {@1,$2}
(W)     mov (1|M0)               r90.2<1>:uw   f1.1<0;1,0>:uw                  
(W)     mov (1|M0)               f1.1<1>:uw    r93.0<0;1,0>:uw                 
        mul (8|M0)               acc3.0<1>:f   r10.5<0;1,0>:f    r100.0<1;1,0>:f  {Compacted,$1.dst}
        mul (8|M0)               acc1.0<1>:f   r44.1<0;1,0>:f    r102.0<1;1,0>:f  {Compacted,$2.dst}
(W)     not (1|M0)               f1.0<1>:uw    r90.2<0;1,0>:uw                  {I@2}
        mul (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r10.4<0;1,0>:f   {Compacted}
(W&~f1.1) cmp (8|M0)  (eq)f1.1   null<1>:d     r200.1<0;1,0>:d   0:w              
        mul (8|M0)               r201.0<1>:f   acc1.0<1;1,0>:f   r44.0<0;1,0>:f   {Compacted}
(W)     mul (1|M0)               r200.1<1>:f   r46.0<0;1,0>:f    r46.1<0;1,0>:f   {I@1}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     r108.0<1;1,0>:f   r46.0<0;1,0>:f  
(W)     math.inv (1|M0)          r46.2<1>:f    r200.1<0;1,0>:f                  {@2,$1}
(W)     mov (1|M0)               r93.0<1>:uw   f1.1<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r94.0<0;1,0>:uw                 
        mul (8|M0)               acc0.0<1>:f   r46.2<0;1,0>:f    r104.0<1;1,0>:f  {Compacted,$1.dst}
(W)     not (1|M0)               r93.0<1>:uw   r93.0<0;1,0>:uw                  {I@2}
(W&~f1.1) cmp (8|M0)  (eq)f1.1   null<1>:d     r202.0<0;1,0>:d   0:w              
(W)     mul (1|M0)               r202.0<1>:f   r46.0<0;1,0>:f    r56.5<0;1,0>:f   {Compacted,I@1}
        mul (8|M0)               r203.0<1>:f   acc0.0<1;1,0>:f   r46.1<0;1,0>:f   {Compacted}
(W)     math.inv (1|M0)          r56.4<1>:f    r202.0<0;1,0>:f                  {@2,$1}
(W)     mov (1|M0)               r94.0<1>:uw   f1.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r45.1<0;1,0>:f    r103.0<1;1,0>:f  {Compacted,$0.dst}
(W)     not (1|M0)               f1.1<1>:uw    r71.0<0;1,0>:uw                 
        mul (8|M0)               acc6.0<1>:f   r56.4<0;1,0>:f    r106.0<1;1,0>:f  {Compacted,$1.dst}
(W)     not (1|M0)               f0.1<1>:uw    r94.0<0;1,0>:uw                  {I@2}
(W)     and (1|M0)    (eq)f0.0   r94.0<1>:d    r4.0<0;1,0>:d     2139095040:d              
        mul (8|M0)               r202.0<1>:f   acc2.0<1;1,0>:f   r45.0<0;1,0>:f   {Compacted}
        mul (8|M0)               r2.0<1>:f     acc6.0<1;1,0>:f   r56.5<0;1,0>:f   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     r107.0<1;1,0>:f   r46.0<0;1,0>:f   {I@3}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     r110.0<1;1,0>:f   r46.0<0;1,0>:f   {I@2}
(W)     mov (1|M0)               r111.0<1>:uw  f0.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f0.0<1>:uw    r61.2<0;1,0>:uw                 
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     r95.0<1;1,0>:f    r46.0<0;1,0>:f   {I@1}
(W)     mov (1|M0)               r61.2<1>:uw   f0.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f0.0<1>:uw    r62.0<0;1,0>:uw                  {F@1}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     r96.0<1;1,0>:f    r46.0<0;1,0>:f   {I@1}
(W)     mov (1|M0)               r62.0<1>:uw   f0.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f0.0<1>:uw    r63.1<0;1,0>:uw                  {F@1}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     r97.0<1;1,0>:f    r46.0<0;1,0>:f   {I@1}
(W)     mov (1|M0)               r63.1<1>:uw   f0.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f0.0<1>:uw    r111.0<0;1,0>:uw                 {F@1}
(W&f0.0) sel (1|M0)              r94.1<1>:f    r93.1<0;1,0>:f    1.0:f              
(W)     mov (1|M0)               f0.0<1>:uw    r64.0<0;1,0>:uw                  {F@1}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     r98.0<1;1,0>:f    r46.0<0;1,0>:f   {I@1}
(W)     mov (1|M0)               r64.0<1>:uw   f0.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f0.0<1>:uw    r61.2<0;1,0>:uw                  {F@1}
(~f0.0) sel (8|M0)               r111.0<1>:f   r137.0<1;1,0>:f   1.0:f              
(W)     mov (1|M0)               f0.0<1>:uw    r65.1<0;1,0>:uw                  {F@1}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     r99.0<1;1,0>:f    r46.0<0;1,0>:f   {I@1}
(W)     mov (1|M0)               r65.1<1>:uw   f0.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f0.0<1>:uw    r62.0<0;1,0>:uw                  {F@1}
(~f0.0) sel (8|M0)               r138.0<1>:f   acc7.0<1;1,0>:f   1.0:f              
(W)     mov (1|M0)               f0.0<1>:uw    r66.0<0;1,0>:uw                  {F@1}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     r100.0<1;1,0>:f   r46.0<0;1,0>:f   {I@1}
(W)     mov (1|M0)               r66.0<1>:uw   f0.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f0.0<1>:uw    r63.1<0;1,0>:uw                  {F@1}
(~f0.0) sel (8|M0)               acc6.0<1>:f   r139.0<1;1,0>:f   1.0:f              
(W)     mov (1|M0)               f0.0<1>:uw    r67.1<0;1,0>:uw                  {F@1}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     r101.0<1;1,0>:f   r46.0<0;1,0>:f   {I@1}
(W)     mov (1|M0)               r67.1<1>:uw   f0.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f0.0<1>:uw    r64.0<0;1,0>:uw                  {F@1}
(~f0.0) sel (8|M0)               r196.0<1>:f   acc4.0<1;1,0>:f   1.0:f              
(W)     mov (1|M0)               f0.0<1>:uw    r68.0<0;1,0>:uw                  {F@1}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     r102.0<1;1,0>:f   r46.0<0;1,0>:f   {I@1}
(W)     mov (1|M0)               r68.0<1>:uw   f0.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f0.0<1>:uw    r65.1<0;1,0>:uw                  {F@1}
(~f0.0) sel (8|M0)               acc0.0<1>:f   r197.0<1;1,0>:f   1.0:f              
(W)     mov (1|M0)               f0.0<1>:uw    r69.1<0;1,0>:uw                  {F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r124.0<1;0>:f     r136.0<0>:f      {Compacted,$4.dst}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     r103.0<1;1,0>:f   r46.0<0;1,0>:f   {I@1}
(W)     mov (1|M0)               r69.1<1>:uw   f0.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f0.0<1>:uw    r66.0<0;1,0>:uw                  {F@1}
(~f1.1) sel (8|M0)               acc7.0<1>:f   r213.0<1;1,0>:f   1.0:f              
(W)     and (1|M0)    (eq)f1.1   null<1>:d     r4.0<0;1,0>:d     8388607:d               {F@1}
(~f0.0) sel (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   1.0:f              
(W)     mov (1|M0)               f0.0<1>:uw    r70.1<0;1,0>:uw                  {F@1}
(W&~f1.1) cmp (1|M0)  (eq)f1.1   null<1>:d     r94.0<0;1,0>:d    0:w              
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r125.0<1;0>:f     r136.0<0>:f      {Compacted}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     r104.0<1;1,0>:f   r46.0<0;1,0>:f   {I@2}
(W)     mov (1|M0)               r70.1<1>:uw   f0.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f0.0<1>:uw    r67.1<0;1,0>:uw                  {F@1}
(~f1.0) sel (8|M0)               acc1.0<1>:f   r58.0<1;1,0>:f    1.0:f              
        mad (8|M0)               r107.0<1>:f   acc1.0<1;0>:f     r133.0<1;0>:f     r136.0<0>:f      {Compacted,$5.dst}
(~f0.0) sel (8|M0)               acc2.0<1>:f   r199.0<1;1,0>:f   1.0:f              
(W)     mov (1|M0)               f0.0<1>:uw    r71.1<0;1,0>:uw                  {F@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r126.0<1;0>:f     r136.0<0>:f      {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r152.0<1;0>:f     r136.1<0>:f      {Compacted,$7.dst}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     r105.0<1;1,0>:f   r46.0<0;1,0>:f   {I@1}
(W)     mov (1|M0)               r71.1<1>:uw   f0.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f0.0<1>:uw    r68.0<0;1,0>:uw                  {F@1}
(~f0.0) sel (8|M0)               acc4.0<1>:f   r201.0<1;1,0>:f   1.0:f              
(W)     mov (1|M0)               f0.0<1>:uw    r90.3<0;1,0>:uw                  {F@1}
        mad (8|M0)               acc4.0<1>:f   acc4.0<1;0>:f     r127.0<1;0>:f     r136.0<0>:f      {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r153.0<1;0>:f     r136.1<0>:f      {Compacted}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     r106.0<1;1,0>:f   r46.0<0;1,0>:f   {I@1}
        mad (8|M0)               r106.0<1>:f   acc7.0<1;0>:f     r132.0<1;0>:f     r136.0<0>:f      {Compacted}
(W)     mov (1|M0)               r90.3<1>:uw   f0.0<0;1,0>:uw                  
(W)     mov (1|M0)               f0.0<1>:uw    r69.1<0;1,0>:uw                  {F@2}
(~f0.1) sel (8|M0)               acc5.0<1>:f   r92.0<1;1,0>:f    1.0:f              
        mad (8|M0)               acc6.0<1>:f   acc6.0<1;0>:f     r122.0<1;0>:f     r136.0<0>:f      {Compacted}
(W)     not (1|M0)               f0.1<1>:uw    f1.1<0;1,0>:uw                   {Compacted,F@2}
(W)     cmp (1|M0)    (gt)f1.1   null<1>:f     r90.0<0;1,0>:f    105.0:f               {I@1}
(~f0.0) sel (8|M0)               acc7.0<1>:f   r202.0<1;1,0>:f   1.0:f              
(W)     mov (1|M0)               f0.0<1>:uw    r70.1<0;1,0>:uw                  {F@1}
        mad (8|M0)               acc7.0<1>:f   acc7.0<1;0>:f     r128.0<1;0>:f     r136.0<0>:f      {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r154.0<1;0>:f     r136.1<0>:f      {Compacted}
        mad (8|M0)               r154.0<1>:f   acc0.0<1;0>:f     r184.0<1;0>:f     r136.2<0>:f      {Compacted,$9.dst}
(~f0.0) sel (8|M0)               acc0.0<1>:f   r203.0<1;1,0>:f   1.0:f              
(W)     mov (1|M0)               f0.0<1>:uw    r71.1<0;1,0>:uw                  {F@1}
        mad (8|M0)               acc1.0<1>:f   r111.0<1;0>:f     r120.0<1;0>:f     r136.0<0>:f      {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r129.0<1;0>:f     r136.0<0>:f      {Compacted}
        mad (8|M0)               r129.0<1>:f   acc4.0<1;0>:f     r155.0<1;0>:f     r136.1<0>:f      {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r148.0<1;0>:f     r136.1<0>:f      {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r185.0<1;0>:f     r136.2<0>:f      {Compacted}
(~f0.0) sel (8|M0)               acc4.0<1>:f   r212.0<1;1,0>:f   1.0:f              
(W)     mov (1|M0)               f0.0<1>:uw    r93.0<0;1,0>:uw                  {F@1}
        mad (8|M0)               r198.0<1>:f   acc3.0<1;0>:f     r209.0<1;0>:f     r136.3<0>:f      {Compacted,$11.dst}
        mad (8|M0)               acc4.0<1>:f   acc4.0<1;0>:f     r130.0<1;0>:f     r136.0<0>:f      {Compacted}
        mad (8|M0)               acc7.0<1>:f   acc7.0<1;0>:f     r156.0<1;0>:f     r136.1<0>:f      {Compacted,$8.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r186.0<1;0>:f     r136.2<0>:f      {Compacted}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     r109.0<1;1,0>:f   r46.0<0;1,0>:f   {I@1}
        mad (8|M0)               acc5.0<1>:f   acc5.0<1;0>:f     r135.0<1;0>:f     r136.0<0>:f      {Compacted}
        mad (8|M0)               r132.0<1>:f   acc4.0<1;0>:f     r158.0<1;0>:f     r136.1<0>:f      {Compacted}
        mad (8|M0)               r135.0<1>:f   r107.0<1;0>:f     r161.0<1;0>:f     r136.1<0>:f      {Compacted}
        mad (8|M0)               acc7.0<1>:f   acc7.0<1;0>:f     r188.0<1;0>:f     r136.2<0>:f      {Compacted}
        mad (8|M0)               r199.0<1>:f   acc2.0<1;0>:f     r210.0<1;0>:f     r136.3<0>:f      {Compacted}
(W)     mov (1|M0)               r93.0<1>:uw   f0.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f0.0<1>:uw    r90.3<0;1,0>:uw                  {F@6}
        mad (8|M0)               r202.0<1>:f   acc7.0<1;0>:f     r20.0<1;0>:f      r136.3<0>:f      {Compacted,$12.dst}
(W)     mov (1|M0)               f1.0<1>:uw    r93.0<0;1,0>:uw                  {I@2}
        mad (8|M0)               acc2.0<1>:f   r196.0<1;0>:f     r123.0<1;0>:f     r136.0<0>:f      {Compacted}
        mad (8|M0)               acc6.0<1>:f   acc6.0<1;0>:f     r150.0<1;0>:f     r136.1<0>:f      {Compacted}
        mad (8|M0)               r150.0<1>:f   acc1.0<1;0>:f     r180.0<1;0>:f     r136.2<0>:f      {Compacted}
(~f0.0) sel (8|M0)               acc7.0<1>:f   r2.0<1;1,0>:f     1.0:f              
(W)     cmp (1|M0)    (ge)f0.0   null<1>:ud    r94.0<0;1,0>:ud   0x64000000:ud              {F@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r151.0<1;0>:f     r136.1<0>:f      {Compacted}
        mad (8|M0)               r152.0<1>:f   acc6.0<1;0>:f     r182.0<1;0>:f     r136.2<0>:f      {Compacted}
(~f1.0) sel (8|M0)               acc4.0<1>:f   r91.0<1;1,0>:f    1.0:f              
        mad (8|M0)               acc3.0<1>:f   r138.0<1;0>:f     r121.0<1;0>:f     r136.0<0>:f      {Compacted}
        mad (8|M0)               acc7.0<1>:f   acc7.0<1;0>:f     r131.0<1;0>:f     r136.0<0>:f      {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r157.0<1;0>:f     r136.1<0>:f      {Compacted}
        mad (8|M0)               acc5.0<1>:f   acc5.0<1;0>:f     r163.0<1;0>:f     r136.1<0>:f      {Compacted}
(W&~f0.0) sel (1|M0)             r70.0<1>:f    r94.1<0;1,0>:f    0x2F800000:f              
        mad (8|M0)               acc4.0<1>:f   acc4.0<1;0>:f     r134.0<1;0>:f     r136.0<0>:f      {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r149.0<1;0>:f     r136.1<0>:f      {Compacted}
        mad (8|M0)               acc7.0<1>:f   acc7.0<1;0>:f     r159.0<1;0>:f     r136.1<0>:f      {Compacted}
        mad (8|M0)               acc1.0<1>:f   r106.0<1;0>:f     r160.0<1;0>:f     r136.1<0>:f      {Compacted}
(W)     mul (1|M0)               r110.0<1>:f   r4.0<0;1,0>:f     r70.0<0;1,0>:f   {Compacted,F@5}
        mad (8|M0)               acc4.0<1>:f   acc4.0<1;0>:f     r162.0<1;0>:f     r136.1<0>:f      {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r189.0<1;0>:f     r136.2<0>:f      {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r183.0<1;0>:f     r136.2<0>:f      {Compacted}
        mad (8|M0)               acc6.0<1>:f   r129.0<1;0>:f     r187.0<1;0>:f     r136.2<0>:f      {Compacted}
(W)     math.inv (1|M0)          r139.0<1>:f   r110.0<0;1,0>:f                  {@5,$0}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r181.0<1;0>:f     r136.2<0>:f      {Compacted}
        mad (8|M0)               r163.0<1>:f   r135.0<1;0>:f     r193.0<1;0>:f     r136.2<0>:f      {Compacted}
        mad (8|M0)               r160.0<1>:f   r132.0<1;0>:f     r190.0<1;0>:f     r136.2<0>:f      {Compacted}
        mad (8|M0)               acc7.0<1>:f   acc7.0<1;0>:f     r191.0<1;0>:f     r136.2<0>:f      {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r192.0<1;0>:f     r136.2<0>:f      {Compacted}
        mad (8|M0)               acc4.0<1>:f   acc4.0<1;0>:f     r194.0<1;0>:f     r136.2<0>:f      {Compacted}
        mad (8|M0)               acc5.0<1>:f   acc5.0<1;0>:f     r195.0<1;0>:f     r136.2<0>:f      {Compacted}
(W)     mov (1|M0)               r182.0<1>:f   2.0:f                               {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r21.0<1;0>:f      r136.3<0>:f      {Compacted}
        mad (8|M0)               r183.0<1>:f   r150.0<1;0>:f     r204.0<1;0>:f     r136.3<0>:f      {Compacted}
        mad (8|M0)               r187.0<1>:f   r152.0<1;0>:f     r206.0<1;0>:f     r136.3<0>:f      {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r207.0<1;0>:f     r136.3<0>:f      {Compacted}
        mad (8|M0)               r201.0<1>:f   acc6.0<1;0>:f     r211.0<1;0>:f     r136.3<0>:f      {Compacted}
        mad (8|M0)               r190.0<1>:f   r154.0<1;0>:f     r208.0<1;0>:f     r136.3<0>:f      {Compacted}
(W)     mul (1|M0)               r3.0<1>:f     r139.0<0;1,0>:f   2.0:f               {Compacted,$0.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r205.0<1;0>:f     r136.3<0>:f      {Compacted}
        mad (8|M0)               r209.0<1>:f   acc7.0<1;0>:f     r23.0<1;0>:f      r136.3<0>:f      {Compacted}
        mad (8|M0)               r210.0<1>:f   acc1.0<1;0>:f     r24.0<1;0>:f      r136.3<0>:f      {Compacted}
        mad (8|M0)               acc4.0<1>:f   acc4.0<1;0>:f     r26.0<1;0>:f      r136.3<0>:f      {Compacted}
        mad (8|M0)               r2.0<1>:f     acc5.0<1;0>:f     r27.0<1;0>:f      r136.3<0>:f      {Compacted}
        mad (8|M0)               acc7.0<1>:f   r163.0<1;0>:f     r25.0<1;0>:f      r136.3<0>:f      {Compacted}
        mad (8|M0)               acc1.0<1>:f   r160.0<1;0>:f     r22.0<1;0>:f      r136.3<0>:f      {Compacted}
(W&f0.1) cmp (1|M0)   (eq)f0.1   null<1>:f     r182.0<0;1,0>:f   r4.0<0;1,0>:f   
        mad (8|M0)               r27.0<1>:f    acc0.0<1;0>:f     r49.0<1;0>:f      r56.0<0>:f       {Compacted,$14.dst}
        mad (8|M0)               r6.0<1>:f     r183.0<1;0>:f     r36.0<1;0>:f      r56.0<0>:f       {Compacted,$13.dst}
        mad (8|M0)               r8.0<1>:f     r187.0<1;0>:f     r38.0<1;0>:f      r56.0<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r39.0<1;0>:f      r56.0<0>:f       {Compacted}
        mad (8|M0)               r23.0<1>:f    r198.0<1;0>:f     r41.0<1;0>:f      r56.0<0>:f       {Compacted}
        mad (8|M0)               acc6.0<1>:f   r199.0<1;0>:f     r42.0<1;0>:f      r56.0<0>:f       {Compacted}
        mad (8|M0)               r26.0<1>:f    r202.0<1;0>:f     r48.0<1;0>:f      r56.0<0>:f       {Compacted}
        mad (8|M0)               r7.0<1>:f     acc3.0<1;0>:f     r37.0<1;0>:f      r56.0<0>:f       {Compacted}
        mad (8|M0)               acc5.0<1>:f   r201.0<1;0>:f     r43.0<1;0>:f      r56.0<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r190.0<1;0>:f     r40.0<1;0>:f      r56.0<0>:f       {Compacted}
(W)     mul (1|M0)               r49.0<1>:f    r3.0<0;1,0>:f     r70.0<0;1,0>:f   {Compacted}
        mad (8|M0)               acc4.0<1>:f   acc4.0<1;0>:f     r54.0<1;0>:f      r56.0<0>:f       {Compacted}
        mad (8|M0)               acc7.0<1>:f   acc7.0<1;0>:f     r53.0<1;0>:f      r56.0<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r50.0<1;0>:f      r56.0<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r210.0<1;0>:f     r52.0<1;0>:f      r56.0<0>:f       {Compacted}
        mad (8|M0)               r48.0<1>:f    r2.0<1;0>:f       r55.0<1;0>:f      r56.0<0>:f       {Compacted}
        mad (8|M0)               r37.0<1>:f    r209.0<1;0>:f     r51.0<1;0>:f      r56.0<0>:f       {Compacted}
        mad (8|M0)               acc6.0<1>:f   acc6.0<1;0>:f     r118.0<1;0>:f     r56.1<0>:f       {Compacted,$3.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r115.0<1;0>:f     r56.1<0>:f       {Compacted}
        mad (8|M0)               acc5.0<1>:f   acc5.0<1;0>:f     r119.0<1;0>:f     r56.1<0>:f       {Compacted}
        mad (8|M0)               r50.0<1>:f    r6.0<1;0>:f       r112.0<1;0>:f     r56.1<0>:f       {Compacted}
        mad (8|M0)               r54.0<1>:f    acc0.0<1;0>:f     r116.0<1;0>:f     r56.1<0>:f       {Compacted}
        mad (8|M0)               r52.0<1>:f    r8.0<1;0>:f       r114.0<1;0>:f     r56.1<0>:f       {Compacted}
(W&~f0.1) sel (1|M0)             r94.0<1>:f    r49.0<0;1,0>:f    1.0:f               {I@1}
        mad (8|M0)               r55.0<1>:f    r23.0<1;0>:f      r117.0<1;0>:f     r56.1<0>:f       {Compacted}
        mad (8|M0)               r51.0<1>:f    r7.0<1;0>:f       r113.0<1;0>:f     r56.1<0>:f       {Compacted}
        mad (8|M0)               r62.0<1>:f    r27.0<1;0>:f      r141.0<1;0>:f     r56.1<0>:f       {Compacted,$2.dst}
        mad (8|M0)               r59.0<1>:f    r26.0<1;0>:f      r140.0<1;0>:f     r56.1<0>:f       {Compacted}
        mad (8|M0)               r92.0<1>:f    acc4.0<1;0>:f     r146.0<1;0>:f     r56.1<0>:f       {Compacted}
        mad (8|M0)               r91.0<1>:f    acc7.0<1;0>:f     r145.0<1;0>:f     r56.1<0>:f       {Compacted}
        mad (8|M0)               r63.0<1>:f    acc1.0<1;0>:f     r142.0<1;0>:f     r56.1<0>:f       {Compacted}
        mad (8|M0)               r66.0<1>:f    acc3.0<1;0>:f     r144.0<1;0>:f     r56.1<0>:f       {Compacted}
        mad (8|M0)               r93.0<1>:f    r48.0<1;0>:f      r147.0<1;0>:f     r56.1<0>:f       {Compacted}
        mad (8|M0)               r64.0<1>:f    r37.0<1;0>:f      r143.0<1;0>:f     r56.1<0>:f       {Compacted}
(W)     cmp (1|M0)    (lt)f0.1   null<1>:f     r90.0<0;1,0>:f    -105.0:f              
        mad (8|M0)               acc6.0<1>:f   acc6.0<1;0>:f     r178.0<1;0>:f     r56.2<0>:f       {Compacted,$4.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r175.0<1;0>:f     r56.2<0>:f       {Compacted}
        mad (8|M0)               acc5.0<1>:f   acc5.0<1;0>:f     r179.0<1;0>:f     r56.2<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r50.0<1;0>:f      r172.0<1;0>:f     r56.2<0>:f       {Compacted}
        mad (8|M0)               acc4.0<1>:f   r54.0<1;0>:f      r176.0<1;0>:f     r56.2<0>:f       {Compacted}
        mad (8|M0)               acc7.0<1>:f   r52.0<1;0>:f      r174.0<1;0>:f     r56.2<0>:f       {Compacted}
(W&~f1.1) sel (1|M0)             r126.0<1>:f   r94.0<0;1,0>:f    2.0:f              
        mad (8|M0)               acc1.0<1>:f   r55.0<1;0>:f      r177.0<1;0>:f     r56.2<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r51.0<1;0>:f      r173.0<1;0>:f     r56.2<0>:f       {Compacted}
        mad (8|M0)               r118.0<1>:f   r62.0<1;0>:f      r13.0<1;0>:f      r56.2<0>:f       {Compacted,$5.dst}
        mad (8|M0)               r110.0<1>:f   r59.0<1;0>:f      r12.0<1;0>:f      r56.2<0>:f       {Compacted}
        mad (8|M0)               r124.0<1>:f   r92.0<1;0>:f      r18.0<1;0>:f      r56.2<0>:f       {Compacted}
        mad (8|M0)               r123.0<1>:f   r91.0<1;0>:f      r17.0<1;0>:f      r56.2<0>:f       {Compacted}
        mad (8|M0)               r119.0<1>:f   r63.0<1;0>:f      r14.0<1;0>:f      r56.2<0>:f       {Compacted}
        mad (8|M0)               r122.0<1>:f   r66.0<1;0>:f      r16.0<1;0>:f      r56.2<0>:f       {Compacted}
        mad (8|M0)               r125.0<1>:f   r93.0<1;0>:f      r19.0<1;0>:f      r56.2<0>:f       {Compacted}
        mad (8|M0)               r120.0<1>:f   r64.0<1;0>:f      r15.0<1;0>:f      r56.2<0>:f       {Compacted}
        mad (8|M0)               r228.0<1>:f   acc6.0<1;0>:f     r78.0<1;0>:f      r56.3<0>:f       {Compacted}
        mad (8|M0)               r218.0<1>:f   acc2.0<1;0>:f     r75.0<1;0>:f      r56.3<0>:f       {Compacted}
        mad (8|M0)               r229.0<1>:f   acc5.0<1;0>:f     r79.0<1;0>:f      r56.3<0>:f       {Compacted}
        mad (8|M0)               r234.0<1>:f   acc0.0<1;0>:f     r72.0<1;0>:f      r56.3<0>:f       {Compacted}
        mad (8|M0)               r230.0<1>:f   acc4.0<1;0>:f     r76.0<1;0>:f      r56.3<0>:f       {Compacted}
        mad (8|M0)               r217.0<1>:f   acc7.0<1;0>:f     r74.0<1;0>:f      r56.3<0>:f       {Compacted}
(W&~f0.1) sel (1|M0)             r128.0<1>:f   r126.0<0;1,0>:f   0.0:f              
        mad (8|M0)               r231.0<1>:f   acc1.0<1;0>:f     r77.0<1;0>:f      r56.3<0>:f       {Compacted}
        mad (8|M0)               r235.0<1>:f   acc3.0<1;0>:f     r73.0<1;0>:f      r56.3<0>:f       {Compacted}
        mad (8|M0)               r239.0<1>:f   r118.0<1;0>:f     r81.0<1;0>:f      r56.3<0>:f       {Compacted,$7.dst}
        mad (8|M0)               r238.0<1>:f   r110.0<1;0>:f     r80.0<1;0>:f      r56.3<0>:f       {Compacted}
        mad (8|M0)               r236.0<1>:f   r124.0<1;0>:f     r86.0<1;0>:f      r56.3<0>:f       {Compacted}
        mad (8|M0)               r243.0<1>:f   r123.0<1;0>:f     r85.0<1;0>:f      r56.3<0>:f       {Compacted}
        mad (8|M0)               r232.0<1>:f   r119.0<1;0>:f     r82.0<1;0>:f      r56.3<0>:f       {Compacted}
        mad (8|M0)               r242.0<1>:f   r122.0<1;0>:f     r84.0<1;0>:f      r56.3<0>:f       {Compacted}
        mad (8|M0)               r237.0<1>:f   r125.0<1;0>:f     r87.0<1;0>:f      r56.3<0>:f       {Compacted}
        mad (8|M0)               r233.0<1>:f   r120.0<1;0>:f     r83.0<1;0>:f      r56.3<0>:f       {Compacted}
        sync.nop                             null                             {Compacted,$8.dst}
        mad (8|M0)               r129.0<1>:f   r164.0<1;0>:f     r234.0<1;0>:f     r128.0<0>:f      {Compacted,F@7}
        mad (8|M0)               r133.0<1>:f   r166.0<1;0>:f     r217.0<1;0>:f     r128.0<0>:f      {Compacted}
        mad (8|M0)               r134.0<1>:f   r167.0<1;0>:f     r218.0<1;0>:f     r128.0<0>:f      {Compacted}
        mad (8|M0)               r136.0<1>:f   r168.0<1;0>:f     r230.0<1;0>:f     r128.0<0>:f      {Compacted}
        mad (8|M0)               r140.0<1>:f   r170.0<1;0>:f     r228.0<1;0>:f     r128.0<0>:f      {Compacted}
        mad (8|M0)               r141.0<1>:f   r171.0<1;0>:f     r229.0<1;0>:f     r128.0<0>:f      {Compacted}
        mad (8|M0)               r137.0<1>:f   r169.0<1;0>:f     r231.0<1;0>:f     r128.0<0>:f      {Compacted}
        mad (8|M0)               r132.0<1>:f   r165.0<1;0>:f     r235.0<1;0>:f     r128.0<0>:f      {Compacted}
        mad (8|M0)               r145.0<1>:f   r29.0<1;0>:f      r239.0<1;0>:f     r128.0<0>:f      {Compacted,$15.dst}
        mad (8|M0)               r144.0<1>:f   r28.0<1;0>:f      r238.0<1;0>:f     r128.0<0>:f      {Compacted}
        mad (8|M0)               r156.0<1>:f   r34.0<1;0>:f      r236.0<1;0>:f     r128.0<0>:f      {Compacted}
        mad (8|M0)               r153.0<1>:f   r33.0<1;0>:f      r243.0<1;0>:f     r128.0<0>:f      {Compacted}
        mad (8|M0)               r148.0<1>:f   r30.0<1;0>:f      r232.0<1;0>:f     r128.0<0>:f      {Compacted}
        mad (8|M0)               r152.0<1>:f   r32.0<1;0>:f      r242.0<1;0>:f     r128.0<0>:f      {Compacted}
        mad (8|M0)               r157.0<1>:f   r35.0<1;0>:f      r237.0<1;0>:f     r128.0<0>:f      {Compacted}
        mad (8|M0)               r149.0<1>:f   r31.0<1;0>:f      r233.0<1;0>:f     r128.0<0>:f      {Compacted}
        mov (8|M0)               r158.0<1>:f   r129.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r160.0<1>:f   r133.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r161.0<1>:f   r134.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r162.0<1>:f   r136.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r164.0<1>:f   r140.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r165.0<1>:f   r141.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r163.0<1>:f   r137.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r159.0<1>:f   r132.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r167.0<1>:f   r145.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r166.0<1>:f   r144.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r172.0<1>:f   r156.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r171.0<1>:f   r153.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r168.0<1>:f   r148.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r170.0<1>:f   r152.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r173.0<1>:f   r157.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r169.0<1>:f   r149.0<1;1,0>:f                  {Compacted}
        send.ugm (8|M0)          null     r88     r158:8  0x0            0x04004584           {A@7,$1} // wr:2+8, rd:0; store.ugm.d32x8.a64
(W)     shl (1|M0)               r174.0<1>:d   r215.2<0;1,0>:d   9:w               {Compacted}
        or (8|M0)                r201.0<1>:d   r200.0<0;1,0>:d   r224.0<1;1,0>:d  {Compacted}
        mul (8|M0)               acc4.0<1>:f   r141.0<1;1,0>:f   r141.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r221    r166:8  0x0            0x04004584           {A@2,$2} // wr:2+8, rd:0; store.ugm.d32x8.a64
        mul (8|M0)               acc5.0<1>:f   r149.0<1;1,0>:f   r149.0<1;1,0>:f  {Compacted}
        add (8|M0)               r220.0<1>:d   r174.0<0;1,0>:d   r10.0<1;1,0>:uw  {I@2}
        shl (8|M0)               r202.0<1>:d   r201.0<1;1,0>:d   2:w               {Compacted,I@2}
        shr (8|M0)               r201.0<1>:ud  r201.0<1;1,0>:ud  30:w              
        mul (8|M0)               acc6.0<1>:f   r134.0<1;1,0>:f   r134.0<1;1,0>:f  {Compacted}
        mad (8|M0)               acc4.0<1>:f   acc4.0<1;0>:f     r140.0<1;0>:f     r140.0<1>:f     
        addc (8|M0)              r175.0<1>:ud  r216.7<0;1,0>:ud  r220.0<1;1,0>:ud {AccWrEn,Compacted,I@3}
(W)     or (1|M0)                r29.0<1>:d    r200.0<0;1,0>:d   104:w               {Compacted}
        mul (8|M0)               acc7.0<1>:f   r157.0<1;1,0>:f   r157.0<1;1,0>:f  {Compacted}
        mad (8|M0)               acc6.0<1>:f   acc6.0<1;0>:f     r133.0<1;0>:f     r133.0<1>:f     
        mad (8|M0)               acc5.0<1>:f   acc5.0<1;0>:f     r148.0<1;0>:f     r148.0<1>:f     
        add (8|M0)               r176.0<1>:ud  acc0.0<1;1,0>:ud  r223.0<0;1,0>:ud
        addc (8|M0)              r177.0<1>:ud  r175.0<1;1,0>:ud  0x20:ud              {AccWrEn,Compacted,I@3}
        mov (8|M0)               r179.0<2>:d   r175.0<1;1,0>:d                 
        mad (8|M0)               acc4.0<1>:f   acc4.0<1;0>:f     r137.0<1;0>:f     r137.0<1>:f     
        mad (8|M0)               acc6.0<1>:f   acc6.0<1;0>:f     r132.0<1;0>:f     r132.0<1>:f     
        mov (8|M0)               r179.1<2>:d   r176.0<1;1,0>:d                  {I@3}
        mov (8|M0)               r178.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r203.0<1>:ud  r202.0<1;1,0>:ud  r223.1<0;1,0>:ud {AccWrEn,Compacted}
        add (8|M0)               r40.0<1>:d    r29.0<0;1,0>:d    r224.0<1;1,0>:d  {Compacted}
(W)     or (1|M0)                r41.0<1>:d    r200.0<0;1,0>:d   112:w               {Compacted}
        mad (8|M0)               acc7.0<1>:f   acc7.0<1;0>:f     r156.0<1;0>:f     r156.0<1>:f     
        add (8|M0)               r181.1<2>:ud  r178.0<1;1,0>:ud  r176.0<1;1,0>:ud {Compacted,I@4}
        mov (8|M0)               r181.0<2>:d   r177.0<1;1,0>:d                 
        add3 (8|M0)              r204.0<1>:ud  acc0.0<1;0>:ud    r201.0<1;0>:ud    r223.2<0>:ud    
        addc (8|M0)              r205.0<1>:ud  r203.0<1;1,0>:ud  0x20:ud              {AccWrEn,Compacted,I@6}
        mad (8|M0)               acc5.0<1>:f   acc5.0<1;0>:f     r145.0<1;0>:f     r145.0<1>:f     
        mad (8|M0)               acc4.0<1>:f   acc4.0<1;0>:f     r136.0<1;0>:f     r136.0<1>:f     
        mad (8|M0)               acc6.0<1>:f   acc6.0<1;0>:f     r129.0<1;0>:f     r129.0<1>:f     
        shl (8|M0)               r50.0<1>:d    r40.0<1;1,0>:d    2:w               {Compacted,I@6}
        mov (8|M0)               r206.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r207.0<1>:ud  r203.0<1;1,0>:ud  0x40:ud              {AccWrEn,Compacted}
        add (8|M0)               r52.0<1>:d    r41.0<0;1,0>:d    r224.0<1;1,0>:d  {Compacted,I@7}
(W)     or (1|M0)                r53.0<1>:d    r200.0<0;1,0>:d   120:w               {Compacted}
        mad (8|M0)               acc7.0<1>:f   acc7.0<1;0>:f     r153.0<1;0>:f     r153.0<1>:f     
        mad (8|M0)               acc5.0<1>:f   acc5.0<1;0>:f     r144.0<1;0>:f     r144.0<1>:f     
        mov (8|M0)               r208.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r209.0<1>:ud  r203.0<1;1,0>:ud  0x60:ud              {AccWrEn,Compacted}
        add (8|M0)               acc4.0<1>:f   acc6.0<1;1,0>:f   acc4.0<1;1,0>:f 
        shl (8|M0)               r65.0<1>:d    r52.0<1;1,0>:d    2:w               {Compacted,I@4}
        add (8|M0)               r68.0<1>:d    r53.0<0;1,0>:d    r224.0<1;1,0>:d  {Compacted,I@4}
        mad (8|M0)               acc6.0<1>:f   acc7.0<1;0>:f     r152.0<1;0>:f     r152.0<1>:f     
        mov (8|M0)               r210.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r211.0<1>:ud  r203.0<1;1,0>:ud  0x80:ud              {AccWrEn,Compacted}
        add (8|M0)               acc4.0<1>:f   acc4.0<1;1,0>:f   acc5.0<1;1,0>:f 
(W)     mov (8|M0)               r70.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r89.0<2>:d    r203.0<1;1,0>:d                  {$1.src}
        shl (8|M0)               r80.0<1>:d    r68.0<1;1,0>:d    2:w               {Compacted,I@4}
        mov (8|M0)               r212.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r2.0<1>:ud    r203.0<1;1,0>:ud  0xA0:ud              {AccWrEn,Compacted}
        add (8|M0)               r92.1<2>:ud   r206.0<1;1,0>:ud  r204.0<1;1,0>:ud {Compacted}
        mov (8|M0)               r89.1<2>:d    r204.0<1;1,0>:d                 
        add (8|M0)               r70.0<1>:f    acc4.0<1;1,0>:f   acc6.0<1;1,0>:f 
        add (8|M0)               r95.1<2>:ud   r208.0<1;1,0>:ud  r204.0<1;1,0>:ud {Compacted}
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r5.0<1>:ud    r203.0<1;1,0>:ud  0xC0:ud              {AccWrEn,Compacted}
        mov (8|M0)               r92.0<2>:d    r205.0<1;1,0>:d                 
        add (8|M0)               r98.1<2>:ud   r210.0<1;1,0>:ud  r204.0<1;1,0>:ud {Compacted}
        mov (8|M0)               r95.0<2>:d    r207.0<1;1,0>:d                 
        add (8|M0)               r101.1<2>:ud  r212.0<1;1,0>:ud  r204.0<1;1,0>:ud {Compacted,I@7}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r7.0<1>:ud    r203.0<1;1,0>:ud  0xE0:ud              {AccWrEn,Compacted}
        mov (8|M0)               r98.0<2>:d    r209.0<1;1,0>:d                 
        add (8|M0)               r104.1<2>:ud  r4.0<1;1,0>:ud    r204.0<1;1,0>:ud {Compacted,I@7}
        mov (8|M0)               r101.0<2>:d   r211.0<1;1,0>:d                 
(W)     mov (4|M0)               r84.0<1>:ud   r70.4<1;1,0>:ud                  {F@1}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r203.0<1;1,0>:ud  0x100:ud              {AccWrEn,Compacted}
        mov (8|M0)               r104.0<2>:d   r2.0<1;1,0>:d                   
        add (8|M0)               r107.1<2>:ud  r6.0<1;1,0>:ud    r204.0<1;1,0>:ud {Compacted,I@7}
        mov (8|M0)               r107.0<2>:d   r5.0<1;1,0>:d                   
        add (8|M0)               r110.1<2>:ud  r8.0<1;1,0>:ud    r204.0<1;1,0>:ud {Compacted,I@5}
        mov (8|M0)               r19.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r20.0<1>:ud   r203.0<1;1,0>:ud  0x120:ud              {AccWrEn,Compacted}
        shr (8|M0)               r40.0<1>:ud   r40.0<1;1,0>:ud   30:w              
        mov (8|M0)               r110.0<2>:d   r7.0<1;1,0>:d                   
        shr (8|M0)               r52.0<1>:ud   r52.0<1;1,0>:ud   30:w              
        add (8|M0)               r113.1<2>:ud  r19.0<1;1,0>:ud   r204.0<1;1,0>:ud {Compacted,I@5}
        mov (8|M0)               r27.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r28.0<1>:ud   r203.0<1;1,0>:ud  0x140:ud              {AccWrEn,Compacted}
        mov (8|M0)               r113.0<2>:d   r9.0<1;1,0>:d                   
        shr (8|M0)               r68.0<1>:ud   r68.0<1;1,0>:ud   30:w              
(W)     add (4|M0)               r87.0<1>:f    r70.0<1;1,0>:f    r84.0<1;1,0>:f  
        add (8|M0)               r116.1<2>:ud  r27.0<1;1,0>:ud   r204.0<1;1,0>:ud {Compacted,I@4}
        mov (8|M0)               r36.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r37.0<1>:ud   r203.0<1;1,0>:ud  0x160:ud              {AccWrEn,Compacted}
        mov (8|M0)               r116.0<2>:d   r20.0<1;1,0>:d                  
        cmp (8|M0)    (eq)f0.0   null<1>:w     r216.0<1;1,0>:w   0:w              
        cmp (8|M0)    (eq)f1.1   null<1>:w     r216.0<1;1,0>:w   0:w              
        add (8|M0)               r119.1<2>:ud  r36.0<1;1,0>:ud   r204.0<1;1,0>:ud {Compacted,I@5}
        mov (8|M0)               r48.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r49.0<1>:ud   r203.0<1;1,0>:ud  0x180:ud              {AccWrEn,Compacted}
        mov (8|M0)               r119.0<2>:d   r28.0<1;1,0>:d                  
        add (8|M0)               r122.1<2>:ud  r48.0<1;1,0>:ud   r204.0<1;1,0>:ud {Compacted,I@3}
        mov (8|M0)               r63.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r64.0<1>:ud   r50.0<1;1,0>:ud   r223.1<0;1,0>:ud {AccWrEn,Compacted}
        mov (8|M0)               r122.0<2>:d   r37.0<1;1,0>:d                  
        send.ugm (8|M0)          r183     r179    null:0  0x0            0x04804580           {$3} // wr:2+0, rd:8; load.ugm.d32x8.a64
        send.ugm (8|M0)          r191     r181    null:0  0x0            0x04804580           {$4} // wr:2+0, rd:8; load.ugm.d32x8.a64
        add (8|M0)               r125.1<2>:ud  r63.0<1;1,0>:ud   r204.0<1;1,0>:ud {Compacted,I@3}
        mov (8|M0)               r78.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r79.0<1>:ud   r65.0<1;1,0>:ud   r223.1<0;1,0>:ud {AccWrEn,Compacted}
        mov (8|M0)               r125.0<2>:d   r49.0<1;1,0>:d                  
        mov (8|M0)               r82.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r83.0<1>:ud   r80.0<1;1,0>:ud   r223.1<0;1,0>:ud {AccWrEn,Compacted}
        mov (8|M0)               r86.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mul (8|M0)               r88.0<1>:f    r129.0<1;1,0>:f   r183.0<1;1,0>:f  {Compacted,$3.dst}
        mul (8|M0)               r91.0<1>:f    r132.0<1;1,0>:f   r184.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r94.0<1>:f    r133.0<1;1,0>:f   r185.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r97.0<1>:f    r134.0<1;1,0>:f   r186.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r100.0<1>:f   r136.0<1;1,0>:f   r187.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r89     r88:1   0x0            0x04000584           {A@5,$5} // wr:2+1, rd:0; store.ugm.d32.a64
        mul (8|M0)               r103.0<1>:f   r137.0<1;1,0>:f   r188.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r92     r91:1   0x0            0x04000584           {A@5,$6} // wr:2+1, rd:0; store.ugm.d32.a64
        mul (8|M0)               r106.0<1>:f   r140.0<1;1,0>:f   r189.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r95     r94:1   0x0            0x04000584           {A@5,$7} // wr:2+1, rd:0; store.ugm.d32.a64
        mul (8|M0)               r109.0<1>:f   r141.0<1;1,0>:f   r190.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r98     r97:1   0x0            0x04000584           {A@5,$8} // wr:2+1, rd:0; store.ugm.d32.a64
        mul (8|M0)               r112.0<1>:f   r144.0<1;1,0>:f   r191.0<1;1,0>:f  {Compacted,$4.dst}
        send.ugm (8|M0)          null     r101    r100:1  0x0            0x04000584           {A@5,$9} // wr:2+1, rd:0; store.ugm.d32.a64
        mul (8|M0)               r115.0<1>:f   r145.0<1;1,0>:f   r192.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r104    r103:1  0x0            0x04000584           {A@5,$10} // wr:2+1, rd:0; store.ugm.d32.a64
        mul (8|M0)               r118.0<1>:f   r148.0<1;1,0>:f   r193.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r107    r106:1  0x0            0x04000584           {A@5,$11} // wr:2+1, rd:0; store.ugm.d32.a64
        mul (8|M0)               r121.0<1>:f   r149.0<1;1,0>:f   r194.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r110    r109:1  0x0            0x04000584           {A@5,$12} // wr:2+1, rd:0; store.ugm.d32.a64
        mul (8|M0)               r124.0<1>:f   r152.0<1;1,0>:f   r195.0<1;1,0>:f  {Compacted}
        add3 (8|M0)              r128.1<2>:ud  r78.0<1;0>:ud     r40.0<1;0>:ud     r223.2<0>:ud     {I@6}
        send.ugm (8|M0)          null     r113    r112:1  0x0            0x04000584           {A@5,$13} // wr:2+1, rd:0; store.ugm.d32.a64
        mul (8|M0)               r127.0<1>:f   r153.0<1;1,0>:f   r196.0<1;1,0>:f  {Compacted}
        add3 (8|M0)              r131.1<2>:ud  r82.0<1;0>:ud     r52.0<1;0>:ud     r223.2<0>:ud     {I@4}
        mov (8|M0)               r128.0<2>:d   r64.0<1;1,0>:d                  
        send.ugm (8|M0)          null     r116    r115:1  0x0            0x04000584           {A@5,$14} // wr:2+1, rd:0; store.ugm.d32.a64
        mul (8|M0)               r130.0<1>:f   r156.0<1;1,0>:f   r197.0<1;1,0>:f  {Compacted}
        add3 (8|M0)              r134.1<2>:ud  r86.0<1;0>:ud     r68.0<1;0>:ud     r223.2<0>:ud     {I@4}
        mov (8|M0)               r131.0<2>:d   r79.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,F@5}
        send.ugm (8|M0)          null     r119    r118:1  0x0            0x04000584           {$15} // wr:2+1, rd:0; store.ugm.d32.a64
        mul (8|M0)               r133.0<1>:f   r157.0<1;1,0>:f   r198.0<1;1,0>:f  {Compacted}
(W)     add (1|M0)               r136.0<1>:f   r87.0<0;1,0>:f    r87.2<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r136.1<1>:f   r87.1<0;1,0>:f    r87.3<0;1,0>:f  
        mov (8|M0)               r134.0<2>:d   r83.0<1;1,0>:d                  
        send.ugm (8|M0)          null     r122    r121:1  0x0            0x04000584           {A@7,$0} // wr:2+1, rd:0; store.ugm.d32.a64
        sync.nop                             null                             {Compacted,F@6}
        send.ugm (8|M0)          null     r125    r124:1  0x0            0x04000584           {$1} // wr:2+1, rd:0; store.ugm.d32.a64
        send.ugm (8|M0)          null     r128    r127:1  0x0            0x04000584           {A@4,$3} // wr:2+1, rd:0; store.ugm.d32.a64
        send.ugm (8|M0)          null     r131    r130:1  0x0            0x04000584           {A@2,$4} // wr:2+1, rd:0; store.ugm.d32.a64
        send.ugm (8|M0)          null     r134    r133:1  0x0            0x04000584           {A@1,$2} // wr:2+1, rd:0; store.ugm.d32.a64
(W)     add (1|M0)               r225.0<1>:f   r136.0<0;1,0>:f   r136.1<0;1,0>:f  {Compacted,F@1}
(~f0.0) goto (8|M0)                          L10176                  L10176                
L10144:
(W)     mov (1|M0)               r2.0<1>:ud    r215.7<0;1,0>:ud                
(W)     send.slm (1|M0)          null     r2      r225:1  0x0            0x02008504           {A@1,$5} // wr:1+1, rd:0; store.slm.d32x1t.a32
L10176:
        join (8|M0)                          L10192                                
L10192:
(W)     add (1|M0)               r2.0<1>:d     r215.6<0;1,0>:d   257:w               {Compacted,$5.src}
(W)     add3 (1|M0)              r11.0<1>:d    r215.5<0;0>:d     r216.4<0;0>:d     2048:w              
(W)     mov (1|M0)               r48.0<1>:f    0x4F800000:f                               {Compacted}
(W)     mov (1|M0)               r53.0<1>:f    2.0:f                               {Compacted}
(W)     mov (8|M0)               r206.0<1>:f   0.0:f                               {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.0<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r12.0<1>:d    r11.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shr (1|M0)               r13.0<1>:ud   r11.0<0;1,0>:ud   30:w              
        or (8|M0)                r133.0<1>:d   r11.0<0;1,0>:d    r224.0<1;1,0>:d  {Compacted,$2.src}
(W)     addc (1|M0)              r4.0<1>:ud    r3.0<0;1,0>:ud    r216.5<0;1,0>:ud {AccWrEn,I@5}
(W)     or (1|M0)                r165.0<1>:d   r11.0<0;1,0>:d    104:w               {Compacted}
(W)     or (1|M0)                r185.0<1>:d   r11.0<0;1,0>:d    112:w               {Compacted}
(W)     or (1|M0)                r197.0<1>:d   r11.0<0;1,0>:d    120:w               {Compacted}
        shl (8|M0)               r134.0<1>:d   r133.0<1;1,0>:d   2:w               {Compacted,I@5}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r4.0<0;1,0>:f                    {Compacted,I@6}
        addc (8|M0)              r14.0<1>:ud   r219.0<1;1,0>:ud  r12.0<0;1,0>:ud  {AccWrEn,Compacted}
        shr (8|M0)               acc2.0<1>:ud  r133.0<1;1,0>:ud  30:w              
        add (8|M0)               r184.0<1>:d   r165.0<0;1,0>:d   r224.0<1;1,0>:d  {Compacted,I@7}
(W)     add3 (1|M0)              r8.1<2>:ud    r6.0<0;0>:ud      r5.0<0;0>:ud      r216.6<0>:ud     {I@4}
        add (8|M0)               r196.0<1>:d   r185.0<0;1,0>:d   r224.0<1;1,0>:d  {Compacted}
        add3 (8|M0)              r15.0<1>:ud   acc0.0<1;0>:ud    r226.0<1;0>:ud    r13.0<0>:ud     
        addc (8|M0)              r16.0<1>:ud   r14.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted,I@6}
        mov (8|M0)               r18.0<2>:d    r14.0<1;1,0>:d                  
(W)     send.ugm (1|M0)          r10      r8      null:0  0x0            0x02108580           {A@1,$6} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        shl (8|M0)               r194.0<1>:d   r184.0<1;1,0>:d   2:w               {Compacted}
        mov (8|M0)               r18.1<2>:d    r15.0<1;1,0>:d                   {I@4}
        mov (8|M0)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r106.0<1>:ud  r216.7<0;1,0>:ud  0x2000:ud              {AccWrEn,$11.src}
        shl (8|M0)               r202.0<1>:d   r196.0<1;1,0>:d   2:w               {Compacted}
        add (8|M0)               r204.0<1>:d   r197.0<0;1,0>:d   r224.0<1;1,0>:d  {Compacted}
        send.ugm (8|M0)          r24      r18     null:0  0x0            0x04804580           {A@5,$11} // wr:2+0, rd:8; load.ugm.d32x8.a64
        add (8|M0)               r20.1<2>:ud   r17.0<1;1,0>:ud   r15.0<1;1,0>:ud  {Compacted,I@4}
        mov (8|M0)               r20.0<2>:d    r16.0<1;1,0>:d                  
(W)     mov (1|M0)               r107.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$12.src}
        addc (8|M0)              r109.0<1>:ud  r106.0<0;1,0>:ud  r220.0<1;1,0>:ud {AccWrEn,Compacted,I@6}
        shl (8|M0)               r209.0<1>:d   r204.0<1;1,0>:d   2:w               {Compacted,I@5}
        shr (8|M0)               r184.0<1>:ud  r184.0<1;1,0>:ud  30:w              
        send.ugm (8|M0)          r32      r20     null:0  0x0            0x04804580           {A@5,$12} // wr:2+0, rd:8; load.ugm.d32x8.a64
(W)     add (1|M0)               r108.0<1>:ud  r107.0<0;1,0>:ud  r223.0<0;1,0>:ud {Compacted,I@4}
        sync.nop                             null                             {Compacted,$13.src}
        mov (8|M0)               r113.0<2>:d   r109.0<1;1,0>:d                  {I@4}
        shr (8|M0)               r196.0<1>:ud  r196.0<1;1,0>:ud  30:w              
        shr (8|M0)               r204.0<1>:ud  r204.0<1;1,0>:ud  30:w              
        add (8|M0)               r110.0<1>:ud  acc0.0<1;1,0>:ud  r108.0<0;1,0>:ud {I@4}
        addc (8|M0)              r111.0<1>:ud  r109.0<1;1,0>:ud  0x20:ud              {AccWrEn,Compacted}
        mov (8|M0)               r113.1<2>:d   r110.0<1;1,0>:d                  {I@2}
        mov (8|M0)               r112.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r135.0<1>:ud  r134.0<1;1,0>:ud  r223.1<0;1,0>:ud {AccWrEn,Compacted}
        sync.nop                             null                             {Compacted,$14.src}
        add (8|M0)               r115.1<2>:ud  r112.0<1;1,0>:ud  r110.0<1;1,0>:ud {Compacted,I@2}
        mov (8|M0)               r115.0<2>:d   r111.0<1;1,0>:d                 
        add3 (8|M0)              r136.0<1>:ud  acc0.0<1;0>:ud    acc2.0<1;0>:ud    r223.2<0>:ud    
        addc (8|M0)              r137.0<1>:ud  r135.0<1;1,0>:ud  0x20:ud              {AccWrEn,Compacted,I@4}
        mov (8|M0)               r6.0<2>:d     r135.0<1;1,0>:d                 
        mov (8|M0)               r6.1<2>:d     r136.0<1;1,0>:d                  {I@3}
        mov (8|M0)               r138.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r139.0<1>:ud  r135.0<1;1,0>:ud  0x40:ud              {AccWrEn,Compacted}
        mov (8|M0)               r140.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r141.0<1>:ud  r135.0<1;1,0>:ud  0x60:ud              {AccWrEn,Compacted}
        add (8|M0)               r12.1<2>:ud   r140.0<1;1,0>:ud  r136.0<1;1,0>:ud {Compacted,I@2}
        mov (8|M0)               r142.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r143.0<1>:ud  r135.0<1;1,0>:ud  0x80:ud              {AccWrEn,Compacted}
        mov (8|M0)               r12.0<2>:d    r139.0<1;1,0>:d                 
        add (8|M0)               r15.1<2>:ud   r142.0<1;1,0>:ud  r136.0<1;1,0>:ud {Compacted,I@3}
        mov (8|M0)               r144.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r145.0<1>:ud  r135.0<1;1,0>:ud  0xA0:ud              {AccWrEn,Compacted}
        mov (8|M0)               r15.0<2>:d    r141.0<1;1,0>:d                 
        mov (8|M0)               r146.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r147.0<1>:ud  r135.0<1;1,0>:ud  0xC0:ud              {AccWrEn,Compacted}
        mov (8|M0)               r148.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r149.0<1>:ud  r135.0<1;1,0>:ud  0xE0:ud              {AccWrEn,Compacted}
        mov (8|M0)               r150.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r151.0<1>:ud  r135.0<1;1,0>:ud  0x100:ud              {AccWrEn,Compacted}
        mov (8|M0)               r156.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r157.0<1>:ud  r135.0<1;1,0>:ud  0x120:ud              {AccWrEn,Compacted}
        mov (8|M0)               r163.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r164.0<1>:ud  r135.0<1;1,0>:ud  0x140:ud              {AccWrEn,Compacted}
        mov (8|M0)               r180.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r181.0<1>:ud  r135.0<1;1,0>:ud  0x160:ud              {AccWrEn,Compacted}
        mov (8|M0)               r192.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               r22.0<1>:f    r10.0<0;1,0>:f    -1.442695e+00:f               {$6.dst}
        addc (8|M0)              r193.0<1>:ud  r135.0<1;1,0>:ud  0x180:ud              {AccWrEn,Compacted}
(W)     rndz (1|M0)              r40.0<1>:f    r22.0<0;1,0>:f                   {Compacted,F@1}
        mov (8|M0)               r200.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r201.0<1>:ud  r194.0<1;1,0>:ud  r223.1<0;1,0>:ud {AccWrEn,Compacted}
(W)     mad (1|M0)               r42.0<1>:f    -r10.0<0;0>:f     r215.3<0;0>:f     r40.0<0>:f       {F@1}
(W)     math.exp (1|M0)          r44.0<1>:f    r40.0<0;1,0>:f                   {$13}
(W)     mad (1|M0)               r43.0<1>:f    r42.0<0;0>:f      r215.4<0;0>:f     r40.0<0>:f       {Compacted,F@1}
        mov (8|M0)               r207.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r208.0<1>:ud  r202.0<1;1,0>:ud  r223.1<0;1,0>:ud {AccWrEn,Compacted}
(W)     mul (1|M0)               r40.1<1>:f    r43.0<0;1,0>:f    1.442695e+00:f               {F@1}
        add (8|M0)               r42.1<2>:ud   r200.0<1;1,0>:ud  r136.0<1;1,0>:ud {Compacted,A@1}
        mov (8|M0)               r210.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r211.0<1>:ud  r209.0<1;1,0>:ud  r223.1<0;1,0>:ud {AccWrEn,Compacted}
        mov (8|M0)               r42.0<2>:d    r193.0<1;1,0>:d                 
(W)     math.exp (1|M0)          r44.1<1>:f    r40.1<0;1,0>:f                   {$14}
        mov (8|M0)               r2.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$14.dst}
(W)     mul (1|M0)               r45.0<1>:f    r44.0<0;1,0>:f    r44.1<0;1,0>:f   {Compacted,$13.dst}
(W)     add (1|M0)               r46.0<1>:f    r45.0<0;1,0>:f    1.0:f               {Compacted,F@1}
(W)     and (1|M0)    (eq)f1.0   r47.0<1>:d    r46.0<0;1,0>:d    2139095040:d               {F@1}
(W)     and (1|M0)    (eq)f0.1   null<1>:d     r46.0<0;1,0>:d    8388607:d              
(W)     cmp (1|M0)    (ge)f0.0   null<1>:ud    r47.0<0;1,0>:ud   0x64000000:ud              {I@2}
(W&f1.0) sel (1|M0)              r49.0<1>:f    r48.0<0;1,0>:f    1.0:f              
(W&~f0.1) cmp (1|M0)  (eq)f0.1   null<1>:d     r47.0<0;1,0>:d    0:w              
(W)     cmp (1|M0)    (gt)f1.0   null<1>:f     r10.0<0;1,0>:f    105.0:f              
(W&~f0.0) sel (1|M0)             r50.0<1>:f    r49.0<0;1,0>:f    0x2F800000:f               {F@2}
        add3 (8|M0)              r48.1<2>:ud   r210.0<1;0>:ud    r196.0<1;0>:ud    r223.2<0>:ud     {F@1}
(W)     not (1|M0)               f0.0<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(W)     cmp (1|M0)    (lt)f0.1   null<1>:f     r10.0<0;1,0>:f    -105.0:f               {A@1}
        add (8|M0)               r9.1<2>:ud    r138.0<1;1,0>:ud  r136.0<1;1,0>:ud {Compacted,F@1}
(W)     mul (1|M0)               r51.0<1>:f    r46.0<0;1,0>:f    r50.0<0;1,0>:f   {Compacted}
        mov (8|M0)               r9.0<2>:d     r137.0<1;1,0>:d                 
        mov (8|M0)               r48.0<2>:d    r208.0<1;1,0>:d                 
        sync.nop                             null                             {Compacted,F@1}
(W)     math.inv (1|M0)          r52.0<1>:f    r51.0<0;1,0>:f                   {$13}
(W&f0.0) cmp (1|M0)   (eq)f0.0   null<1>:f     r53.0<0;1,0>:f    r46.0<0;1,0>:f  
        add3 (8|M0)              r45.1<2>:ud   r207.0<1;0>:ud    r184.0<1;0>:ud    r223.2<0>:ud     {F@1}
        mov (8|M0)               r45.0<2>:d    r201.0<1;1,0>:d                 
(W)     mul (1|M0)               r54.0<1>:f    r52.0<0;1,0>:f    2.0:f               {Compacted,$13.dst}
        add3 (8|M0)              r51.1<2>:ud   r2.0<1;0>:ud      r204.0<1;0>:ud    r223.2<0>:ud     {F@1}
        mov (8|M0)               r51.0<2>:d    r211.0<1;1,0>:d                 
(W)     mul (1|M0)               r55.0<1>:f    r54.0<0;1,0>:f    r50.0<0;1,0>:f   {Compacted}
(W&~f0.0) sel (1|M0)             r56.0<1>:f    r55.0<0;1,0>:f    1.0:f               {F@1}
(W&~f1.0) sel (1|M0)             r57.0<1>:f    r56.0<0;1,0>:f    2.0:f               {F@1}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r216.0<1;1,0>:w   0:w               {F@1}
(W&~f0.1) sel (1|M0)             r60.0<1>:f    r57.0<0;1,0>:f    0.0:f              
        sync.nop                             null                             {Compacted,$11.dst}
        mad (8|M0)               r61.0<1>:f    r24.0<1;0>:f      r234.0<1;0>:f     r60.0<0>:f       {Compacted,F@1}
        mad (8|M0)               r64.0<1>:f    r25.0<1;0>:f      r235.0<1;0>:f     r60.0<0>:f       {Compacted}
        mad (8|M0)               r65.0<1>:f    r26.0<1;0>:f      r217.0<1;0>:f     r60.0<0>:f       {Compacted}
        mad (8|M0)               r66.0<1>:f    r27.0<1;0>:f      r218.0<1;0>:f     r60.0<0>:f       {Compacted}
        mad (8|M0)               r68.0<1>:f    r28.0<1;0>:f      r230.0<1;0>:f     r60.0<0>:f       {Compacted}
        mad (8|M0)               r69.0<1>:f    r29.0<1;0>:f      r231.0<1;0>:f     r60.0<0>:f       {Compacted}
        mad (8|M0)               r72.0<1>:f    r30.0<1;0>:f      r228.0<1;0>:f     r60.0<0>:f       {Compacted}
        mad (8|M0)               r73.0<1>:f    r31.0<1;0>:f      r229.0<1;0>:f     r60.0<0>:f       {Compacted}
        mad (8|M0)               r76.0<1>:f    r32.0<1;0>:f      r238.0<1;0>:f     r60.0<0>:f       {Compacted,$12.dst}
        mad (8|M0)               r77.0<1>:f    r33.0<1;0>:f      r239.0<1;0>:f     r60.0<0>:f       {Compacted}
        mad (8|M0)               r80.0<1>:f    r34.0<1;0>:f      r232.0<1;0>:f     r60.0<0>:f       {Compacted}
        mad (8|M0)               r81.0<1>:f    r35.0<1;0>:f      r233.0<1;0>:f     r60.0<0>:f       {Compacted}
        mad (8|M0)               r84.0<1>:f    r36.0<1;0>:f      r242.0<1;0>:f     r60.0<0>:f       {Compacted}
        mad (8|M0)               r85.0<1>:f    r37.0<1;0>:f      r243.0<1;0>:f     r60.0<0>:f       {Compacted}
        mad (8|M0)               r88.0<1>:f    r38.0<1;0>:f      r236.0<1;0>:f     r60.0<0>:f       {Compacted}
        mad (8|M0)               r89.0<1>:f    r39.0<1;0>:f      r237.0<1;0>:f     r60.0<0>:f       {Compacted}
        mov (8|M0)               r90.0<1>:f    r61.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r91.0<1>:f    r64.0<1;1,0>:f                   {Compacted,$6.src}
        mov (8|M0)               r92.0<1>:f    r65.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r93.0<1>:f    r66.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r94.0<1>:f    r68.0<1;1,0>:f                   {Compacted,$7.src}
        mov (8|M0)               r95.0<1>:f    r69.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r96.0<1>:f    r72.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r97.0<1>:f    r73.0<1;1,0>:f                   {Compacted,$8.src}
        mov (8|M0)               r98.0<1>:f    r76.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r99.0<1>:f    r77.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r100.0<1>:f   r80.0<1;1,0>:f                   {Compacted,$9.src}
        mov (8|M0)               r101.0<1>:f   r81.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r102.0<1>:f   r84.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r103.0<1>:f   r85.0<1;1,0>:f                   {Compacted,$10.src}
        mov (8|M0)               r104.0<1>:f   r88.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r105.0<1>:f   r89.0<1;1,0>:f                   {Compacted}
        send.ugm (8|M0)          null     r18     r90:8   0x0            0x04004584           {A@7,$14} // wr:2+8, rd:0; store.ugm.d32x8.a64
        mul (8|M0)               acc4.0<1>:f   r66.0<1;1,0>:f    r66.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc5.0<1>:f   r73.0<1;1,0>:f    r73.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc6.0<1>:f   r81.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted}
        send.ugm (8|M0)          null     r20     r98:8   0x0            0x04004584           {A@4,$5} // wr:2+8, rd:0; store.ugm.d32x8.a64
        mul (8|M0)               acc7.0<1>:f   r89.0<1;1,0>:f    r89.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc4.0<1>:f   acc4.0<1;0>:f     r65.0<1;0>:f      r65.0<1>:f      
        mad (8|M0)               acc5.0<1>:f   acc5.0<1;0>:f     r72.0<1;0>:f      r72.0<1>:f      
        mad (8|M0)               acc6.0<1>:f   acc6.0<1;0>:f     r80.0<1;0>:f      r80.0<1>:f      
        add (8|M0)               r18.1<2>:ud   r144.0<1;1,0>:ud  r136.0<1;1,0>:ud {Compacted,$14.src}
        mad (8|M0)               acc7.0<1>:f   acc7.0<1;0>:f     r88.0<1;0>:f      r88.0<1>:f      
        mad (8|M0)               acc4.0<1>:f   acc4.0<1;0>:f     r64.0<1;0>:f      r64.0<1>:f      
        mad (8|M0)               acc5.0<1>:f   acc5.0<1;0>:f     r69.0<1;0>:f      r69.0<1>:f      
        mad (8|M0)               acc6.0<1>:f   acc6.0<1;0>:f     r77.0<1;0>:f      r77.0<1>:f      
        add (8|M0)               r21.1<2>:ud   r146.0<1;1,0>:ud  r136.0<1;1,0>:ud {Compacted,$5.src}
        mad (8|M0)               acc7.0<1>:f   acc7.0<1;0>:f     r85.0<1;0>:f      r85.0<1>:f      
        mad (8|M0)               acc4.0<1>:f   acc4.0<1;0>:f     r61.0<1;0>:f      r61.0<1>:f      
        mad (8|M0)               acc5.0<1>:f   acc5.0<1;0>:f     r68.0<1;0>:f      r68.0<1>:f      
        mad (8|M0)               acc6.0<1>:f   acc6.0<1;0>:f     r76.0<1;0>:f      r76.0<1>:f      
        mov (8|M0)               r18.0<2>:d    r143.0<1;1,0>:d                 
        mad (8|M0)               acc7.0<1>:f   acc7.0<1;0>:f     r84.0<1;0>:f      r84.0<1>:f      
        add (8|M0)               r24.1<2>:ud   r148.0<1;1,0>:ud  r136.0<1;1,0>:ud {Compacted}
        add (8|M0)               acc4.0<1>:f   acc4.0<1;1,0>:f   acc5.0<1;1,0>:f 
        mov (8|M0)               r21.0<2>:d    r145.0<1;1,0>:d                 
        add (8|M0)               r27.1<2>:ud   r150.0<1;1,0>:ud  r136.0<1;1,0>:ud {Compacted}
        mov (8|M0)               r24.0<2>:d    r147.0<1;1,0>:d                 
        add (8|M0)               r30.1<2>:ud   r156.0<1;1,0>:ud  r136.0<1;1,0>:ud {Compacted}
        add (8|M0)               acc4.0<1>:f   acc4.0<1;1,0>:f   acc6.0<1;1,0>:f 
        mov (8|M0)               r27.0<2>:d    r149.0<1;1,0>:d                 
        add (8|M0)               r33.1<2>:ud   r163.0<1;1,0>:ud  r136.0<1;1,0>:ud {Compacted}
        mov (8|M0)               r30.0<2>:d    r151.0<1;1,0>:d                 
        add (8|M0)               r36.1<2>:ud   r180.0<1;1,0>:ud  r136.0<1;1,0>:ud {Compacted}
        add (8|M0)               r206.0<1>:f   acc4.0<1;1,0>:f   acc7.0<1;1,0>:f 
        mov (8|M0)               r33.0<2>:d    r157.0<1;1,0>:d                 
        add (8|M0)               r39.1<2>:ud   r192.0<1;1,0>:ud  r136.0<1;1,0>:ud {Compacted}
        mov (8|M0)               r36.0<2>:d    r164.0<1;1,0>:d                 
        mov (8|M0)               r39.0<2>:d    r181.0<1;1,0>:d                 
(W)     mov (4|M0)               r212.0<1>:ud  r206.4<1;1,0>:ud                 {F@1}
(W)     add (4|M0)               r4.0<1>:f     r206.0<1;1,0>:f   r212.0<1;1,0>:f  {I@1}
(W)     add (1|M0)               r53.0<1>:f    r4.0<0;1,0>:f     r4.2<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r53.1<1>:f    r4.1<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r227.0<1>:f   r53.0<0;1,0>:f    r53.1<0;1,0>:f   {Compacted,F@1}
        send.ugm (8|M0)          r117     r113    null:0  0x0            0x04804580           {$6} // wr:2+0, rd:8; load.ugm.d32x8.a64
        send.ugm (8|M0)          r125     r115    null:0  0x0            0x04804580           {$7} // wr:2+0, rd:8; load.ugm.d32x8.a64
        mul (8|M0)               r5.0<1>:f     r61.0<1;1,0>:f    r117.0<1;1,0>:f  {Compacted,$6.dst}
        mul (8|M0)               r8.0<1>:f     r64.0<1;1,0>:f    r118.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r11.0<1>:f    r65.0<1;1,0>:f    r119.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r14.0<1>:f    r66.0<1;1,0>:f    r120.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r17.0<1>:f    r68.0<1;1,0>:f    r121.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r6      r5:1    0x0            0x04000584           {A@5,$8} // wr:2+1, rd:0; store.ugm.d32.a64
        mul (8|M0)               r20.0<1>:f    r69.0<1;1,0>:f    r122.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r9      r8:1    0x0            0x04000584           {A@5,$9} // wr:2+1, rd:0; store.ugm.d32.a64
        mul (8|M0)               r23.0<1>:f    r72.0<1;1,0>:f    r123.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r12     r11:1   0x0            0x04000584           {A@5,$10} // wr:2+1, rd:0; store.ugm.d32.a64
        mul (8|M0)               r26.0<1>:f    r73.0<1;1,0>:f    r124.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r15     r14:1   0x0            0x04000584           {A@5,$11} // wr:2+1, rd:0; store.ugm.d32.a64
        mul (8|M0)               r29.0<1>:f    r76.0<1;1,0>:f    r125.0<1;1,0>:f  {Compacted,$7.dst}
        send.ugm (8|M0)          null     r18     r17:1   0x0            0x04000584           {A@5,$12} // wr:2+1, rd:0; store.ugm.d32.a64
        mul (8|M0)               r32.0<1>:f    r77.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r21     r20:1   0x0            0x04000584           {A@5,$13} // wr:2+1, rd:0; store.ugm.d32.a64
        mul (8|M0)               r35.0<1>:f    r80.0<1;1,0>:f    r127.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r24     r23:1   0x0            0x04000584           {A@5,$14} // wr:2+1, rd:0; store.ugm.d32.a64
        mul (8|M0)               r38.0<1>:f    r81.0<1;1,0>:f    r128.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r27     r26:1   0x0            0x04000584           {A@5,$5} // wr:2+1, rd:0; store.ugm.d32.a64
        mul (8|M0)               r41.0<1>:f    r84.0<1;1,0>:f    r129.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r30     r29:1   0x0            0x04000584           {A@5,$6} // wr:2+1, rd:0; store.ugm.d32.a64
        mul (8|M0)               r44.0<1>:f    r85.0<1;1,0>:f    r130.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r33     r32:1   0x0            0x04000584           {A@5,$7} // wr:2+1, rd:0; store.ugm.d32.a64
        mul (8|M0)               r47.0<1>:f    r88.0<1;1,0>:f    r131.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r36     r35:1   0x0            0x04000584           {A@5,$15} // wr:2+1, rd:0; store.ugm.d32.a64
        mul (8|M0)               r50.0<1>:f    r89.0<1;1,0>:f    r132.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r39     r38:1   0x0            0x04000584           {A@5,$0} // wr:2+1, rd:0; store.ugm.d32.a64
        send.ugm (8|M0)          null     r42     r41:1   0x0            0x04000584           {A@4,$1} // wr:2+1, rd:0; store.ugm.d32.a64
        send.ugm (8|M0)          null     r45     r44:1   0x0            0x04000584           {A@3,$3} // wr:2+1, rd:0; store.ugm.d32.a64
        send.ugm (8|M0)          null     r48     r47:1   0x0            0x04000584           {A@2,$4} // wr:2+1, rd:0; store.ugm.d32.a64
        send.ugm (8|M0)          null     r51     r50:1   0x0            0x04000584           {A@1,$2} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L12936                  L12936                
L12912:
(W)     add (1|M0)               r2.0<1>:d     r215.7<0;1,0>:d   64:w               {Compacted}
(W)     send.slm (1|M0)          null     r2      r227:1  0x0            0x02008504           {A@1,$8} // wr:1+1, rd:0; store.slm.d32x1t.a32
L12936:
        join (8|M0)                          L12952                                
L12952:
(W)     add (1|M0)               r2.0<1>:d     r215.6<0;1,0>:d   258:w               {Compacted,$8.src}
(W)     add3 (1|M0)              r11.0<1>:d    r215.5<0;0>:d     r216.4<0;0>:d     4096:w               {$10.src}
(W)     mov (1|M0)               r48.0<1>:f    0x4F800000:f                               {Compacted,$4.src}
(W)     mov (1|M0)               r53.0<1>:f    2.0:f                               {Compacted}
(W)     mov (8|M0)               r206.0<1>:f   0.0:f                               {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.0<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r12.0<1>:d    r11.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shr (1|M0)               r13.0<1>:ud   r11.0<0;1,0>:ud   30:w              
        or (8|M0)                r133.0<1>:d   r11.0<0;1,0>:d    r224.0<1;1,0>:d  {Compacted}
(W)     addc (1|M0)              r4.0<1>:ud    r3.0<0;1,0>:ud    r216.5<0;1,0>:ud {AccWrEn,I@5}
(W)     or (1|M0)                r165.0<1>:d   r11.0<0;1,0>:d    104:w               {Compacted}
(W)     or (1|M0)                r185.0<1>:d   r11.0<0;1,0>:d    112:w               {Compacted}
(W)     or (1|M0)                r197.0<1>:d   r11.0<0;1,0>:d    120:w               {Compacted}
        shl (8|M0)               r134.0<1>:d   r133.0<1;1,0>:d   2:w               {Compacted,I@5}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
(W)     mov (1|M0)               r8.0<2>:f     r4.0<0;1,0>:f                    {Compacted,I@6}
        addc (8|M0)              r14.0<1>:ud   r219.0<1;1,0>:ud  r12.0<0;1,0>:ud  {AccWrEn,Compacted,$11.src}
        shr (8|M0)               acc2.0<1>:ud  r133.0<1;1,0>:ud  30:w              
        add (8|M0)               r184.0<1>:d   r165.0<0;1,0>:d   r224.0<1;1,0>:d  {Compacted,I@7}
(W)     add3 (1|M0)              r8.1<2>:ud    r6.0<0;0>:ud      r5.0<0;0>:ud      r216.6<0>:ud     {I@4}
        add (8|M0)               r196.0<1>:d   r185.0<0;1,0>:d   r224.0<1;1,0>:d  {Compacted}
        add3 (8|M0)              r15.0<1>:ud   acc0.0<1;0>:ud    r226.0<1;0>:ud    r13.0<0>:ud     
        addc (8|M0)              r16.0<1>:ud   r14.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted,I@6}
        mov (8|M0)               r18.0<2>:d    r14.0<1;1,0>:d                   {$12.src}
(W)     send.ugm (1|M0)          r10      r8      null:0  0x0            0x02108580           {A@1,$10} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        shl (8|M0)               r194.0<1>:d   r184.0<1;1,0>:d   2:w               {Compacted}
        mov (8|M0)               r18.1<2>:d    r15.0<1;1,0>:d                   {I@4}
        mov (8|M0)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r106.0<1>:ud  r216.7<0;1,0>:ud  0x4000:ud              {AccWrEn}
        shl (8|M0)               r202.0<1>:d   r196.0<1;1,0>:d   2:w               {Compacted}
        add (8|M0)               r204.0<1>:d   r197.0<0;1,0>:d   r224.0<1;1,0>:d  {Compacted}
        send.ugm (8|M0)          r24      r18     null:0  0x0            0x04804580           {A@5,$11} // wr:2+0, rd:8; load.ugm.d32x8.a64
        sync.nop                             null                             {Compacted,$13.src}
        add (8|M0)               r20.1<2>:ud   r17.0<1;1,0>:ud   r15.0<1;1,0>:ud  {Compacted,I@4}
        mov (8|M0)               r20.0<2>:d    r16.0<1;1,0>:d                  
(W)     mov (1|M0)               r107.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r109.0<1>:ud  r106.0<0;1,0>:ud  r220.0<1;1,0>:ud {AccWrEn,Compacted,I@6}
        shl (8|M0)               r209.0<1>:d   r204.0<1;1,0>:d   2:w               {Compacted,I@5}
        shr (8|M0)               r184.0<1>:ud  r184.0<1;1,0>:ud  30:w              
        send.ugm (8|M0)          r32      r20     null:0  0x0            0x04804580           {A@5,$12} // wr:2+0, rd:8; load.ugm.d32x8.a64
(W)     add (1|M0)               r108.0<1>:ud  r107.0<0;1,0>:ud  r223.0<0;1,0>:ud {Compacted,I@4}
        mov (8|M0)               r113.0<2>:d   r109.0<1;1,0>:d                  {I@4}
        shr (8|M0)               r196.0<1>:ud  r196.0<1;1,0>:ud  30:w              
        shr (8|M0)               r204.0<1>:ud  r204.0<1;1,0>:ud  30:w              
        add (8|M0)               r110.0<1>:ud  acc0.0<1;1,0>:ud  r108.0<0;1,0>:ud {I@4}
        addc (8|M0)              r111.0<1>:ud  r109.0<1;1,0>:ud  0x20:ud              {AccWrEn,Compacted}
        mov (8|M0)               r113.1<2>:d   r110.0<1;1,0>:d                  {I@2}
        mov (8|M0)               r112.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r135.0<1>:ud  r134.0<1;1,0>:ud  r223.1<0;1,0>:ud {AccWrEn,Compacted}
        add (8|M0)               r115.1<2>:ud  r112.0<1;1,0>:ud  r110.0<1;1,0>:ud {Compacted,I@2}
        mov (8|M0)               r115.0<2>:d   r111.0<1;1,0>:d                 
        add3 (8|M0)              r136.0<1>:ud  acc0.0<1;0>:ud    acc2.0<1;0>:ud    r223.2<0>:ud    
        addc (8|M0)              r137.0<1>:ud  r135.0<1;1,0>:ud  0x20:ud              {AccWrEn,Compacted,I@4}
        mov (8|M0)               r6.0<2>:d     r135.0<1;1,0>:d                 
        mov (8|M0)               r6.1<2>:d     r136.0<1;1,0>:d                  {I@3}
        mov (8|M0)               r138.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r139.0<1>:ud  r135.0<1;1,0>:ud  0x40:ud              {AccWrEn,Compacted}
        mov (8|M0)               r140.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r141.0<1>:ud  r135.0<1;1,0>:ud  0x60:ud              {AccWrEn,Compacted}
        add (8|M0)               r12.1<2>:ud   r140.0<1;1,0>:ud  r136.0<1;1,0>:ud {Compacted,I@2}
        mov (8|M0)               r142.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r143.0<1>:ud  r135.0<1;1,0>:ud  0x80:ud              {AccWrEn,Compacted}
        mov (8|M0)               r12.0<2>:d    r139.0<1;1,0>:d                 
        add (8|M0)               r15.1<2>:ud   r142.0<1;1,0>:ud  r136.0<1;1,0>:ud {Compacted,I@3}
        mov (8|M0)               r144.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r145.0<1>:ud  r135.0<1;1,0>:ud  0xA0:ud              {AccWrEn,Compacted}
        mov (8|M0)               r15.0<2>:d    r141.0<1;1,0>:d                 
        mov (8|M0)               r146.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r147.0<1>:ud  r135.0<1;1,0>:ud  0xC0:ud              {AccWrEn,Compacted}
        mov (8|M0)               r148.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r149.0<1>:ud  r135.0<1;1,0>:ud  0xE0:ud              {AccWrEn,Compacted}
        mov (8|M0)               r150.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r151.0<1>:ud  r135.0<1;1,0>:ud  0x100:ud              {AccWrEn,Compacted}
        mov (8|M0)               r156.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r157.0<1>:ud  r135.0<1;1,0>:ud  0x120:ud              {AccWrEn,Compacted}
        mov (8|M0)               r163.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r164.0<1>:ud  r135.0<1;1,0>:ud  0x140:ud              {AccWrEn,Compacted}
        mov (8|M0)               r180.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r181.0<1>:ud  r135.0<1;1,0>:ud  0x160:ud              {AccWrEn,Compacted}
        mov (8|M0)               r192.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               r22.0<1>:f    r10.0<0;1,0>:f    -1.442695e+00:f               {$10.dst}
        addc (8|M0)              r193.0<1>:ud  r135.0<1;1,0>:ud  0x180:ud              {AccWrEn,Compacted}
        sync.nop                             null                             {Compacted,$0.src}
(W)     rndz (1|M0)              r40.0<1>:f    r22.0<0;1,0>:f                   {Compacted,F@1}
        mov (8|M0)               r200.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r201.0<1>:ud  r194.0<1;1,0>:ud  r223.1<0;1,0>:ud {AccWrEn,Compacted}
        sync.nop                             null                             {Compacted,$1.src}
(W)     mad (1|M0)               r42.0<1>:f    -r10.0<0;0>:f     r215.3<0;0>:f     r40.0<0>:f       {F@1}
        sync.nop                             null                             {Compacted,$3.src}
(W)     math.exp (1|M0)          r44.0<1>:f    r40.0<0;1,0>:f                   {$13}
(W)     mad (1|M0)               r43.0<1>:f    r42.0<0;0>:f      r215.4<0;0>:f     r40.0<0>:f       {Compacted,F@1}
        mov (8|M0)               r207.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r208.0<1>:ud  r202.0<1;1,0>:ud  r223.1<0;1,0>:ud {AccWrEn,Compacted}
(W)     mul (1|M0)               r40.1<1>:f    r43.0<0;1,0>:f    1.442695e+00:f               {F@1}
        add (8|M0)               r42.1<2>:ud   r200.0<1;1,0>:ud  r136.0<1;1,0>:ud {Compacted,A@1}
        mov (8|M0)               r210.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r211.0<1>:ud  r209.0<1;1,0>:ud  r223.1<0;1,0>:ud {AccWrEn,Compacted}
        mov (8|M0)               r42.0<2>:d    r193.0<1;1,0>:d                 
(W)     math.exp (1|M0)          r44.1<1>:f    r40.1<0;1,0>:f                   {$5}
        mov (8|M0)               r2.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$5.dst}
(W)     mul (1|M0)               r45.0<1>:f    r44.0<0;1,0>:f    r44.1<0;1,0>:f   {Compacted,$13.dst}
(W)     add (1|M0)               r46.0<1>:f    r45.0<0;1,0>:f    1.0:f               {Compacted,F@1}
(W)     and (1|M0)    (eq)f0.0   r47.0<1>:d    r46.0<0;1,0>:d    2139095040:d               {F@1}
(W)     and (1|M0)    (eq)f1.0   null<1>:d     r46.0<0;1,0>:d    8388607:d              
(W)     cmp (1|M0)    (ge)f0.1   null<1>:ud    r47.0<0;1,0>:ud   0x64000000:ud              {I@2}
(W&f0.0) sel (1|M0)              r49.0<1>:f    r48.0<0;1,0>:f    1.0:f              
(W&~f1.0) cmp (1|M0)  (eq)f1.0   null<1>:d     r47.0<0;1,0>:d    0:w              
(W)     cmp (1|M0)    (gt)f0.0   null<1>:f     r10.0<0;1,0>:f    105.0:f              
        sync.nop                             null                             {Compacted,$2.src}
(W&~f0.1) sel (1|M0)             r50.0<1>:f    r49.0<0;1,0>:f    0x2F800000:f               {F@2}
        add3 (8|M0)              r48.1<2>:ud   r210.0<1;0>:ud    r196.0<1;0>:ud    r223.2<0>:ud     {F@1}
(W)     not (1|M0)               f0.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
(W)     cmp (1|M0)    (lt)f1.0   null<1>:f     r10.0<0;1,0>:f    -105.0:f               {A@1}
        add (8|M0)               r9.1<2>:ud    r138.0<1;1,0>:ud  r136.0<1;1,0>:ud {Compacted,F@1}
(W)     mul (1|M0)               r51.0<1>:f    r46.0<0;1,0>:f    r50.0<0;1,0>:f   {Compacted}
        mov (8|M0)               r9.0<2>:d     r137.0<1;1,0>:d                 
        mov (8|M0)               r48.0<2>:d    r208.0<1;1,0>:d                 
        sync.nop                             null                             {Compacted,F@1}
(W)     math.inv (1|M0)          r52.0<1>:f    r51.0<0;1,0>:f                   {$6}
(W&f0.1) cmp (1|M0)   (eq)f0.1   null<1>:f     r53.0<0;1,0>:f    r46.0<0;1,0>:f  
        add3 (8|M0)              r45.1<2>:ud   r207.0<1;0>:ud    r184.0<1;0>:ud    r223.2<0>:ud     {F@1}
        mov (8|M0)               r45.0<2>:d    r201.0<1;1,0>:d                 
(W)     mul (1|M0)               r54.0<1>:f    r52.0<0;1,0>:f    2.0:f               {Compacted,$6.dst}
        add3 (8|M0)              r51.1<2>:ud   r2.0<1;0>:ud      r204.0<1;0>:ud    r223.2<0>:ud     {F@1}
        mov (8|M0)               r51.0<2>:d    r211.0<1;1,0>:d                 
(W)     mul (1|M0)               r55.0<1>:f    r54.0<0;1,0>:f    r50.0<0;1,0>:f   {Compacted}
(W&~f0.1) sel (1|M0)             r56.0<1>:f    r55.0<0;1,0>:f    1.0:f               {F@1}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r216.0<1;1,0>:w   0:w               {F@1}
(W&~f0.0) sel (1|M0)             r57.0<1>:f    r56.0<0;1,0>:f    2.0:f              
(W&~f1.0) sel (1|M0)             r60.0<1>:f    r57.0<0;1,0>:f    0.0:f               {F@1}
        sync.nop                             null                             {Compacted,$11.dst}
        mad (8|M0)               r61.0<1>:f    r24.0<1;0>:f      r234.0<1;0>:f     r60.0<0>:f       {Compacted,F@1}
        mad (8|M0)               r64.0<1>:f    r25.0<1;0>:f      r235.0<1;0>:f     r60.0<0>:f       {Compacted}
        mad (8|M0)               r65.0<1>:f    r26.0<1;0>:f      r217.0<1;0>:f     r60.0<0>:f       {Compacted}
        mad (8|M0)               r66.0<1>:f    r27.0<1;0>:f      r218.0<1;0>:f     r60.0<0>:f       {Compacted}
        mad (8|M0)               r68.0<1>:f    r28.0<1;0>:f      r230.0<1;0>:f     r60.0<0>:f       {Compacted}
        mad (8|M0)               r69.0<1>:f    r29.0<1;0>:f      r231.0<1;0>:f     r60.0<0>:f       {Compacted}
        mad (8|M0)               r72.0<1>:f    r30.0<1;0>:f      r228.0<1;0>:f     r60.0<0>:f       {Compacted}
        mad (8|M0)               r73.0<1>:f    r31.0<1;0>:f      r229.0<1;0>:f     r60.0<0>:f       {Compacted}
        mad (8|M0)               r76.0<1>:f    r32.0<1;0>:f      r238.0<1;0>:f     r60.0<0>:f       {Compacted,$12.dst}
        mad (8|M0)               r77.0<1>:f    r33.0<1;0>:f      r239.0<1;0>:f     r60.0<0>:f       {Compacted}
        mad (8|M0)               r80.0<1>:f    r34.0<1;0>:f      r232.0<1;0>:f     r60.0<0>:f       {Compacted}
        mad (8|M0)               r81.0<1>:f    r35.0<1;0>:f      r233.0<1;0>:f     r60.0<0>:f       {Compacted}
        mad (8|M0)               r84.0<1>:f    r36.0<1;0>:f      r242.0<1;0>:f     r60.0<0>:f       {Compacted}
        mad (8|M0)               r85.0<1>:f    r37.0<1;0>:f      r243.0<1;0>:f     r60.0<0>:f       {Compacted}
        mad (8|M0)               r88.0<1>:f    r38.0<1;0>:f      r236.0<1;0>:f     r60.0<0>:f       {Compacted}
        mad (8|M0)               r89.0<1>:f    r39.0<1;0>:f      r237.0<1;0>:f     r60.0<0>:f       {Compacted}
        mov (8|M0)               r90.0<1>:f    r61.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r91.0<1>:f    r64.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r92.0<1>:f    r65.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r93.0<1>:f    r66.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r94.0<1>:f    r68.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r95.0<1>:f    r69.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r96.0<1>:f    r72.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r97.0<1>:f    r73.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r98.0<1>:f    r76.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r99.0<1>:f    r77.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r100.0<1>:f   r80.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r101.0<1>:f   r81.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r102.0<1>:f   r84.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r103.0<1>:f   r85.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r104.0<1>:f   r88.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r105.0<1>:f   r89.0<1;1,0>:f                   {Compacted}
        send.ugm (8|M0)          null     r18     r90:8   0x0            0x04004584           {A@7,$7} // wr:2+8, rd:0; store.ugm.d32x8.a64
        mul (8|M0)               acc4.0<1>:f   r66.0<1;1,0>:f    r66.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc5.0<1>:f   r73.0<1;1,0>:f    r73.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc6.0<1>:f   r81.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted}
        send.ugm (8|M0)          null     r20     r98:8   0x0            0x04004584           {A@4,$8} // wr:2+8, rd:0; store.ugm.d32x8.a64
        mul (8|M0)               acc7.0<1>:f   r89.0<1;1,0>:f    r89.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc4.0<1>:f   acc4.0<1;0>:f     r65.0<1;0>:f      r65.0<1>:f      
        mad (8|M0)               acc5.0<1>:f   acc5.0<1;0>:f     r72.0<1;0>:f      r72.0<1>:f      
        mad (8|M0)               acc6.0<1>:f   acc6.0<1;0>:f     r80.0<1;0>:f      r80.0<1>:f      
        add (8|M0)               r18.1<2>:ud   r144.0<1;1,0>:ud  r136.0<1;1,0>:ud {Compacted,$7.src}
        mad (8|M0)               acc7.0<1>:f   acc7.0<1;0>:f     r88.0<1;0>:f      r88.0<1>:f      
        mad (8|M0)               acc4.0<1>:f   acc4.0<1;0>:f     r64.0<1;0>:f      r64.0<1>:f      
        mad (8|M0)               acc5.0<1>:f   acc5.0<1;0>:f     r69.0<1;0>:f      r69.0<1>:f      
        mad (8|M0)               acc6.0<1>:f   acc6.0<1;0>:f     r77.0<1;0>:f      r77.0<1>:f      
        add (8|M0)               r21.1<2>:ud   r146.0<1;1,0>:ud  r136.0<1;1,0>:ud {Compacted,$8.src}
        mad (8|M0)               acc7.0<1>:f   acc7.0<1;0>:f     r85.0<1;0>:f      r85.0<1>:f      
        mad (8|M0)               acc4.0<1>:f   acc4.0<1;0>:f     r61.0<1;0>:f      r61.0<1>:f      
        mad (8|M0)               acc5.0<1>:f   acc5.0<1;0>:f     r68.0<1;0>:f      r68.0<1>:f      
        mad (8|M0)               acc6.0<1>:f   acc6.0<1;0>:f     r76.0<1;0>:f      r76.0<1>:f      
        mov (8|M0)               r18.0<2>:d    r143.0<1;1,0>:d                 
        mad (8|M0)               acc7.0<1>:f   acc7.0<1;0>:f     r84.0<1;0>:f      r84.0<1>:f      
        add (8|M0)               r24.1<2>:ud   r148.0<1;1,0>:ud  r136.0<1;1,0>:ud {Compacted}
        add (8|M0)               acc4.0<1>:f   acc4.0<1;1,0>:f   acc5.0<1;1,0>:f 
        mov (8|M0)               r21.0<2>:d    r145.0<1;1,0>:d                 
        add (8|M0)               r27.1<2>:ud   r150.0<1;1,0>:ud  r136.0<1;1,0>:ud {Compacted}
        mov (8|M0)               r24.0<2>:d    r147.0<1;1,0>:d                 
        add (8|M0)               r30.1<2>:ud   r156.0<1;1,0>:ud  r136.0<1;1,0>:ud {Compacted}
        add (8|M0)               acc4.0<1>:f   acc4.0<1;1,0>:f   acc6.0<1;1,0>:f 
        mov (8|M0)               r27.0<2>:d    r149.0<1;1,0>:d                 
        add (8|M0)               r33.1<2>:ud   r163.0<1;1,0>:ud  r136.0<1;1,0>:ud {Compacted}
        mov (8|M0)               r30.0<2>:d    r151.0<1;1,0>:d                 
        add (8|M0)               r36.1<2>:ud   r180.0<1;1,0>:ud  r136.0<1;1,0>:ud {Compacted}
        add (8|M0)               r206.0<1>:f   acc4.0<1;1,0>:f   acc7.0<1;1,0>:f 
        mov (8|M0)               r33.0<2>:d    r157.0<1;1,0>:d                 
        add (8|M0)               r39.1<2>:ud   r192.0<1;1,0>:ud  r136.0<1;1,0>:ud {Compacted}
        mov (8|M0)               r36.0<2>:d    r164.0<1;1,0>:d                 
        mov (8|M0)               r39.0<2>:d    r181.0<1;1,0>:d                 
(W)     mov (4|M0)               r212.0<1>:ud  r206.4<1;1,0>:ud                 {F@1}
(W)     add (4|M0)               r4.0<1>:f     r206.0<1;1,0>:f   r212.0<1;1,0>:f  {I@1}
(W)     add (1|M0)               r53.0<1>:f    r4.0<0;1,0>:f     r4.2<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r53.1<1>:f    r4.1<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r240.0<1>:f   r53.0<0;1,0>:f    r53.1<0;1,0>:f   {Compacted,F@1}
        send.ugm (8|M0)          r117     r113    null:0  0x0            0x04804580           {$9} // wr:2+0, rd:8; load.ugm.d32x8.a64
        send.ugm (8|M0)          r125     r115    null:0  0x0            0x04804580           {$10} // wr:2+0, rd:8; load.ugm.d32x8.a64
        mul (8|M0)               r5.0<1>:f     r61.0<1;1,0>:f    r117.0<1;1,0>:f  {Compacted,$9.dst}
        mul (8|M0)               r8.0<1>:f     r64.0<1;1,0>:f    r118.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r11.0<1>:f    r65.0<1;1,0>:f    r119.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r14.0<1>:f    r66.0<1;1,0>:f    r120.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r17.0<1>:f    r68.0<1;1,0>:f    r121.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r6      r5:1    0x0            0x04000584           {A@5,$11} // wr:2+1, rd:0; store.ugm.d32.a64
        mul (8|M0)               r20.0<1>:f    r69.0<1;1,0>:f    r122.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r9      r8:1    0x0            0x04000584           {A@5,$12} // wr:2+1, rd:0; store.ugm.d32.a64
        mul (8|M0)               r23.0<1>:f    r72.0<1;1,0>:f    r123.0<1;1,0>:f  {Compacted,$14.src}
        send.ugm (8|M0)          null     r12     r11:1   0x0            0x04000584           {A@5,$13} // wr:2+1, rd:0; store.ugm.d32.a64
        mul (8|M0)               r26.0<1>:f    r73.0<1;1,0>:f    r124.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r15     r14:1   0x0            0x04000584           {A@5,$5} // wr:2+1, rd:0; store.ugm.d32.a64
        mul (8|M0)               r29.0<1>:f    r76.0<1;1,0>:f    r125.0<1;1,0>:f  {Compacted,$10.dst}
        send.ugm (8|M0)          null     r18     r17:1   0x0            0x04000584           {A@5,$6} // wr:2+1, rd:0; store.ugm.d32.a64
        mul (8|M0)               r32.0<1>:f    r77.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r21     r20:1   0x0            0x04000584           {A@5,$7} // wr:2+1, rd:0; store.ugm.d32.a64
        mul (8|M0)               r35.0<1>:f    r80.0<1;1,0>:f    r127.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r24     r23:1   0x0            0x04000584           {A@5,$8} // wr:2+1, rd:0; store.ugm.d32.a64
        mul (8|M0)               r38.0<1>:f    r81.0<1;1,0>:f    r128.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r27     r26:1   0x0            0x04000584           {A@5,$9} // wr:2+1, rd:0; store.ugm.d32.a64
        mul (8|M0)               r41.0<1>:f    r84.0<1;1,0>:f    r129.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r30     r29:1   0x0            0x04000584           {A@5,$10} // wr:2+1, rd:0; store.ugm.d32.a64
        mul (8|M0)               r44.0<1>:f    r85.0<1;1,0>:f    r130.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r33     r32:1   0x0            0x04000584           {A@5,$14} // wr:2+1, rd:0; store.ugm.d32.a64
        mul (8|M0)               r47.0<1>:f    r88.0<1;1,0>:f    r131.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r36     r35:1   0x0            0x04000584           {A@5,$15} // wr:2+1, rd:0; store.ugm.d32.a64
        mul (8|M0)               r50.0<1>:f    r89.0<1;1,0>:f    r132.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r39     r38:1   0x0            0x04000584           {A@5,$0} // wr:2+1, rd:0; store.ugm.d32.a64
        send.ugm (8|M0)          null     r42     r41:1   0x0            0x04000584           {A@4,$1} // wr:2+1, rd:0; store.ugm.d32.a64
        send.ugm (8|M0)          null     r45     r44:1   0x0            0x04000584           {A@3,$3} // wr:2+1, rd:0; store.ugm.d32.a64
        send.ugm (8|M0)          null     r48     r47:1   0x0            0x04000584           {A@2,$4} // wr:2+1, rd:0; store.ugm.d32.a64
        send.ugm (8|M0)          null     r51     r50:1   0x0            0x04000584           {A@1,$2} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L15720                  L15720                
L15696:
(W)     add (1|M0)               r2.0<1>:d     r215.7<0;1,0>:d   128:w               {Compacted}
(W)     send.slm (1|M0)          null     r2      r240:1  0x0            0x02008504           {A@1,$11} // wr:1+1, rd:0; store.slm.d32x1t.a32
L15720:
        join (8|M0)                          L15736                                
L15736:
(W)     add (1|M0)               r2.0<1>:d     r215.6<0;1,0>:d   259:w               {Compacted,$11.src}
(W)     add3 (1|M0)              r11.0<1>:d    r215.5<0;0>:d     r216.4<0;0>:d     6144:w               {$13.src}
(W)     mov (1|M0)               r48.0<1>:f    0x4F800000:f                               {Compacted,$4.src}
(W)     mov (1|M0)               r53.0<1>:f    2.0:f                               {Compacted}
(W)     mov (8|M0)               r206.0<1>:f   0.0:f                               {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.0<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r12.0<1>:d    r11.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shr (1|M0)               r13.0<1>:ud   r11.0<0;1,0>:ud   30:w              
        or (8|M0)                r133.0<1>:d   r11.0<0;1,0>:d    r224.0<1;1,0>:d  {Compacted}
(W)     addc (1|M0)              r4.0<1>:ud    r3.0<0;1,0>:ud    r216.5<0;1,0>:ud {AccWrEn,I@5}
(W)     or (1|M0)                r165.0<1>:d   r11.0<0;1,0>:d    104:w               {Compacted}
(W)     or (1|M0)                r185.0<1>:d   r11.0<0;1,0>:d    112:w               {Compacted}
(W)     or (1|M0)                r197.0<1>:d   r11.0<0;1,0>:d    120:w               {Compacted}
        shl (8|M0)               r134.0<1>:d   r133.0<1;1,0>:d   2:w               {Compacted,I@5}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$12.src}
(W)     mov (1|M0)               r8.0<2>:f     r4.0<0;1,0>:f                    {Compacted,I@6}
        addc (8|M0)              r14.0<1>:ud   r219.0<1;1,0>:ud  r12.0<0;1,0>:ud  {AccWrEn,Compacted,$5.src}
        shr (8|M0)               acc2.0<1>:ud  r133.0<1;1,0>:ud  30:w              
        add (8|M0)               r184.0<1>:d   r165.0<0;1,0>:d   r224.0<1;1,0>:d  {Compacted,I@7}
(W)     add3 (1|M0)              r8.1<2>:ud    r6.0<0;0>:ud      r5.0<0;0>:ud      r216.6<0>:ud     {I@4}
        add (8|M0)               r196.0<1>:d   r185.0<0;1,0>:d   r224.0<1;1,0>:d  {Compacted}
        add3 (8|M0)              r15.0<1>:ud   acc0.0<1;0>:ud    r226.0<1;0>:ud    r13.0<0>:ud     
        addc (8|M0)              r16.0<1>:ud   r14.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted,I@6}
        mov (8|M0)               r18.0<2>:d    r14.0<1;1,0>:d                   {$6.src}
(W)     send.ugm (1|M0)          r10      r8      null:0  0x0            0x02108580           {A@1,$13} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        shl (8|M0)               r194.0<1>:d   r184.0<1;1,0>:d   2:w               {Compacted}
        mov (8|M0)               r18.1<2>:d    r15.0<1;1,0>:d                   {I@4}
        mov (8|M0)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r106.0<1>:ud  r216.7<0;1,0>:ud  0x6000:ud              {AccWrEn}
        shl (8|M0)               r202.0<1>:d   r196.0<1;1,0>:d   2:w               {Compacted}
        add (8|M0)               r204.0<1>:d   r197.0<0;1,0>:d   r224.0<1;1,0>:d  {Compacted}
        send.ugm (8|M0)          r24      r18     null:0  0x0            0x04804580           {A@5,$5} // wr:2+0, rd:8; load.ugm.d32x8.a64
        sync.nop                             null                             {Compacted,$7.src}
        add (8|M0)               r20.1<2>:ud   r17.0<1;1,0>:ud   r15.0<1;1,0>:ud  {Compacted,I@4}
        mov (8|M0)               r20.0<2>:d    r16.0<1;1,0>:d                  
(W)     mov (1|M0)               r107.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r109.0<1>:ud  r106.0<0;1,0>:ud  r220.0<1;1,0>:ud {AccWrEn,Compacted,I@6}
        shl (8|M0)               r209.0<1>:d   r204.0<1;1,0>:d   2:w               {Compacted,I@5}
        shr (8|M0)               r184.0<1>:ud  r184.0<1;1,0>:ud  30:w              
        send.ugm (8|M0)          r32      r20     null:0  0x0            0x04804580           {A@5,$6} // wr:2+0, rd:8; load.ugm.d32x8.a64
(W)     add (1|M0)               r108.0<1>:ud  r107.0<0;1,0>:ud  r223.0<0;1,0>:ud {Compacted,I@4}
        mov (8|M0)               r113.0<2>:d   r109.0<1;1,0>:d                  {I@4}
        shr (8|M0)               r196.0<1>:ud  r196.0<1;1,0>:ud  30:w              
        shr (8|M0)               r204.0<1>:ud  r204.0<1;1,0>:ud  30:w              
        add (8|M0)               r110.0<1>:ud  acc0.0<1;1,0>:ud  r108.0<0;1,0>:ud {I@4}
        addc (8|M0)              r111.0<1>:ud  r109.0<1;1,0>:ud  0x20:ud              {AccWrEn,Compacted}
        mov (8|M0)               r113.1<2>:d   r110.0<1;1,0>:d                  {I@2}
        mov (8|M0)               r112.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r135.0<1>:ud  r134.0<1;1,0>:ud  r223.1<0;1,0>:ud {AccWrEn,Compacted}
        add (8|M0)               r115.1<2>:ud  r112.0<1;1,0>:ud  r110.0<1;1,0>:ud {Compacted,I@2}
        mov (8|M0)               r115.0<2>:d   r111.0<1;1,0>:d                 
        add3 (8|M0)              r136.0<1>:ud  acc0.0<1;0>:ud    acc2.0<1;0>:ud    r223.2<0>:ud    
        addc (8|M0)              r137.0<1>:ud  r135.0<1;1,0>:ud  0x20:ud              {AccWrEn,Compacted,I@4}
        mov (8|M0)               r6.0<2>:d     r135.0<1;1,0>:d                 
        mov (8|M0)               r6.1<2>:d     r136.0<1;1,0>:d                  {I@3}
        mov (8|M0)               r138.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r139.0<1>:ud  r135.0<1;1,0>:ud  0x40:ud              {AccWrEn,Compacted}
        mov (8|M0)               r140.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r141.0<1>:ud  r135.0<1;1,0>:ud  0x60:ud              {AccWrEn,Compacted}
        add (8|M0)               r12.1<2>:ud   r140.0<1;1,0>:ud  r136.0<1;1,0>:ud {Compacted,I@2}
        mov (8|M0)               r142.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r143.0<1>:ud  r135.0<1;1,0>:ud  0x80:ud              {AccWrEn,Compacted}
        mov (8|M0)               r12.0<2>:d    r139.0<1;1,0>:d                 
        add (8|M0)               r15.1<2>:ud   r142.0<1;1,0>:ud  r136.0<1;1,0>:ud {Compacted,I@3}
        mov (8|M0)               r144.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r145.0<1>:ud  r135.0<1;1,0>:ud  0xA0:ud              {AccWrEn,Compacted}
        mov (8|M0)               r15.0<2>:d    r141.0<1;1,0>:d                 
        mov (8|M0)               r146.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r147.0<1>:ud  r135.0<1;1,0>:ud  0xC0:ud              {AccWrEn,Compacted}
        mov (8|M0)               r148.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r149.0<1>:ud  r135.0<1;1,0>:ud  0xE0:ud              {AccWrEn,Compacted}
        mov (8|M0)               r150.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r151.0<1>:ud  r135.0<1;1,0>:ud  0x100:ud              {AccWrEn,Compacted}
        mov (8|M0)               r156.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r157.0<1>:ud  r135.0<1;1,0>:ud  0x120:ud              {AccWrEn,Compacted}
        mov (8|M0)               r163.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r164.0<1>:ud  r135.0<1;1,0>:ud  0x140:ud              {AccWrEn,Compacted}
        mov (8|M0)               r180.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r181.0<1>:ud  r135.0<1;1,0>:ud  0x160:ud              {AccWrEn,Compacted}
        mov (8|M0)               r192.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               r22.0<1>:f    r10.0<0;1,0>:f    -1.442695e+00:f               {$13.dst}
        addc (8|M0)              r193.0<1>:ud  r135.0<1;1,0>:ud  0x180:ud              {AccWrEn,Compacted}
        sync.nop                             null                             {Compacted,$0.src}
(W)     rndz (1|M0)              r40.0<1>:f    r22.0<0;1,0>:f                   {Compacted,F@1}
        mov (8|M0)               r200.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r201.0<1>:ud  r194.0<1;1,0>:ud  r223.1<0;1,0>:ud {AccWrEn,Compacted}
        sync.nop                             null                             {Compacted,$1.src}
(W)     mad (1|M0)               r42.0<1>:f    -r10.0<0;0>:f     r215.3<0;0>:f     r40.0<0>:f       {F@1}
        sync.nop                             null                             {Compacted,$3.src}
(W)     math.exp (1|M0)          r44.0<1>:f    r40.0<0;1,0>:f                   {$7}
(W)     mad (1|M0)               r43.0<1>:f    r42.0<0;0>:f      r215.4<0;0>:f     r40.0<0>:f       {Compacted,F@1}
        mov (8|M0)               r207.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r208.0<1>:ud  r202.0<1;1,0>:ud  r223.1<0;1,0>:ud {AccWrEn,Compacted}
(W)     mul (1|M0)               r40.1<1>:f    r43.0<0;1,0>:f    1.442695e+00:f               {F@1}
        add (8|M0)               r42.1<2>:ud   r200.0<1;1,0>:ud  r136.0<1;1,0>:ud {Compacted,A@1}
        mov (8|M0)               r210.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r211.0<1>:ud  r209.0<1;1,0>:ud  r223.1<0;1,0>:ud {AccWrEn,Compacted}
        mov (8|M0)               r42.0<2>:d    r193.0<1;1,0>:d                 
(W)     math.exp (1|M0)          r44.1<1>:f    r40.1<0;1,0>:f                   {$9}
        mov (8|M0)               r2.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$9.dst}
(W)     mul (1|M0)               r45.0<1>:f    r44.0<0;1,0>:f    r44.1<0;1,0>:f   {Compacted,$7.dst}
(W)     add (1|M0)               r46.0<1>:f    r45.0<0;1,0>:f    1.0:f               {Compacted,F@1}
(W)     and (1|M0)    (eq)f0.1   r47.0<1>:d    r46.0<0;1,0>:d    2139095040:d               {F@1}
(W)     and (1|M0)    (eq)f0.0   null<1>:d     r46.0<0;1,0>:d    8388607:d              
(W)     cmp (1|M0)    (ge)f1.0   null<1>:ud    r47.0<0;1,0>:ud   0x64000000:ud              {I@2}
(W&f0.1) sel (1|M0)              r49.0<1>:f    r48.0<0;1,0>:f    1.0:f              
(W&~f0.0) cmp (1|M0)  (eq)f0.0   null<1>:d     r47.0<0;1,0>:d    0:w              
(W)     cmp (1|M0)    (gt)f0.1   null<1>:f     r10.0<0;1,0>:f    105.0:f              
        sync.nop                             null                             {Compacted,$2.src}
(W&~f1.0) sel (1|M0)             r50.0<1>:f    r49.0<0;1,0>:f    0x2F800000:f               {F@2}
        add3 (8|M0)              r48.1<2>:ud   r210.0<1;0>:ud    r196.0<1;0>:ud    r223.2<0>:ud     {F@1}
(W)     not (1|M0)               f1.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(W)     cmp (1|M0)    (lt)f0.0   null<1>:f     r10.0<0;1,0>:f    -105.0:f               {A@1}
        add (8|M0)               r9.1<2>:ud    r138.0<1;1,0>:ud  r136.0<1;1,0>:ud {Compacted,F@1}
(W)     mul (1|M0)               r51.0<1>:f    r46.0<0;1,0>:f    r50.0<0;1,0>:f   {Compacted}
        mov (8|M0)               r9.0<2>:d     r137.0<1;1,0>:d                 
        mov (8|M0)               r48.0<2>:d    r208.0<1;1,0>:d                 
        sync.nop                             null                             {Compacted,F@1}
(W)     math.inv (1|M0)          r52.0<1>:f    r51.0<0;1,0>:f                   {$10}
(W&f1.0) cmp (1|M0)   (eq)f1.0   null<1>:f     r53.0<0;1,0>:f    r46.0<0;1,0>:f  
        add3 (8|M0)              r45.1<2>:ud   r207.0<1;0>:ud    r184.0<1;0>:ud    r223.2<0>:ud     {F@1}
        mov (8|M0)               r45.0<2>:d    r201.0<1;1,0>:d                 
(W)     mul (1|M0)               r54.0<1>:f    r52.0<0;1,0>:f    2.0:f               {Compacted,$10.dst}
        add3 (8|M0)              r51.1<2>:ud   r2.0<1;0>:ud      r204.0<1;0>:ud    r223.2<0>:ud     {F@1}
        mov (8|M0)               r51.0<2>:d    r211.0<1;1,0>:d                 
(W)     mul (1|M0)               r55.0<1>:f    r54.0<0;1,0>:f    r50.0<0;1,0>:f   {Compacted}
(W&~f1.0) sel (1|M0)             r56.0<1>:f    r55.0<0;1,0>:f    1.0:f               {F@1}
(W&~f0.1) sel (1|M0)             r57.0<1>:f    r56.0<0;1,0>:f    2.0:f               {F@1}
(W&~f0.0) sel (1|M0)             r60.0<1>:f    r57.0<0;1,0>:f    0.0:f               {F@1}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r216.0<1;1,0>:w   0:w               {F@1}
        mad (8|M0)               r61.0<1>:f    r24.0<1;0>:f      r234.0<1;0>:f     r60.0<0>:f       {Compacted,$5.dst}
        mad (8|M0)               r64.0<1>:f    r25.0<1;0>:f      r235.0<1;0>:f     r60.0<0>:f       {Compacted}
        mad (8|M0)               r65.0<1>:f    r26.0<1;0>:f      r217.0<1;0>:f     r60.0<0>:f       {Compacted}
        mad (8|M0)               r66.0<1>:f    r27.0<1;0>:f      r218.0<1;0>:f     r60.0<0>:f       {Compacted}
        mad (8|M0)               r68.0<1>:f    r28.0<1;0>:f      r230.0<1;0>:f     r60.0<0>:f       {Compacted}
        mad (8|M0)               r69.0<1>:f    r29.0<1;0>:f      r231.0<1;0>:f     r60.0<0>:f       {Compacted}
        mad (8|M0)               r72.0<1>:f    r30.0<1;0>:f      r228.0<1;0>:f     r60.0<0>:f       {Compacted}
        mad (8|M0)               r73.0<1>:f    r31.0<1;0>:f      r229.0<1;0>:f     r60.0<0>:f       {Compacted}
        mad (8|M0)               r76.0<1>:f    r32.0<1;0>:f      r238.0<1;0>:f     r60.0<0>:f       {Compacted,$6.dst}
        mad (8|M0)               r77.0<1>:f    r33.0<1;0>:f      r239.0<1;0>:f     r60.0<0>:f       {Compacted}
        mad (8|M0)               r80.0<1>:f    r34.0<1;0>:f      r232.0<1;0>:f     r60.0<0>:f       {Compacted}
        mad (8|M0)               r81.0<1>:f    r35.0<1;0>:f      r233.0<1;0>:f     r60.0<0>:f       {Compacted}
        mad (8|M0)               r84.0<1>:f    r36.0<1;0>:f      r242.0<1;0>:f     r60.0<0>:f       {Compacted}
        mad (8|M0)               r85.0<1>:f    r37.0<1;0>:f      r243.0<1;0>:f     r60.0<0>:f       {Compacted}
        mad (8|M0)               r88.0<1>:f    r38.0<1;0>:f      r236.0<1;0>:f     r60.0<0>:f       {Compacted}
        mad (8|M0)               r89.0<1>:f    r39.0<1;0>:f      r237.0<1;0>:f     r60.0<0>:f       {Compacted}
        mov (8|M0)               r90.0<1>:f    r61.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r91.0<1>:f    r64.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r92.0<1>:f    r65.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r93.0<1>:f    r66.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r94.0<1>:f    r68.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r95.0<1>:f    r69.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r96.0<1>:f    r72.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r97.0<1>:f    r73.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r98.0<1>:f    r76.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r99.0<1>:f    r77.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r100.0<1>:f   r80.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r101.0<1>:f   r81.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r102.0<1>:f   r84.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r103.0<1>:f   r85.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r104.0<1>:f   r88.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r105.0<1>:f   r89.0<1;1,0>:f                   {Compacted}
        send.ugm (8|M0)          null     r18     r90:8   0x0            0x04004584           {A@7,$11} // wr:2+8, rd:0; store.ugm.d32x8.a64
        mul (8|M0)               acc4.0<1>:f   r66.0<1;1,0>:f    r66.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc5.0<1>:f   r73.0<1;1,0>:f    r73.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc6.0<1>:f   r81.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted}
        send.ugm (8|M0)          null     r20     r98:8   0x0            0x04004584           {A@4,$12} // wr:2+8, rd:0; store.ugm.d32x8.a64
        mul (8|M0)               acc7.0<1>:f   r89.0<1;1,0>:f    r89.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc4.0<1>:f   acc4.0<1;0>:f     r65.0<1;0>:f      r65.0<1>:f      
        mad (8|M0)               acc5.0<1>:f   acc5.0<1;0>:f     r72.0<1;0>:f      r72.0<1>:f      
        mad (8|M0)               acc6.0<1>:f   acc6.0<1;0>:f     r80.0<1;0>:f      r80.0<1>:f      
        add (8|M0)               r18.1<2>:ud   r144.0<1;1,0>:ud  r136.0<1;1,0>:ud {Compacted,$11.src}
        mad (8|M0)               acc7.0<1>:f   acc7.0<1;0>:f     r88.0<1;0>:f      r88.0<1>:f      
        mad (8|M0)               acc4.0<1>:f   acc4.0<1;0>:f     r64.0<1;0>:f      r64.0<1>:f      
        mad (8|M0)               acc5.0<1>:f   acc5.0<1;0>:f     r69.0<1;0>:f      r69.0<1>:f      
        mad (8|M0)               acc6.0<1>:f   acc6.0<1;0>:f     r77.0<1;0>:f      r77.0<1>:f      
        add (8|M0)               r21.1<2>:ud   r146.0<1;1,0>:ud  r136.0<1;1,0>:ud {Compacted,$12.src}
        mad (8|M0)               acc7.0<1>:f   acc7.0<1;0>:f     r85.0<1;0>:f      r85.0<1>:f      
        mad (8|M0)               acc4.0<1>:f   acc4.0<1;0>:f     r61.0<1;0>:f      r61.0<1>:f      
        mad (8|M0)               acc5.0<1>:f   acc5.0<1;0>:f     r68.0<1;0>:f      r68.0<1>:f      
        mad (8|M0)               acc6.0<1>:f   acc6.0<1;0>:f     r76.0<1;0>:f      r76.0<1>:f      
        mov (8|M0)               r18.0<2>:d    r143.0<1;1,0>:d                 
        mad (8|M0)               acc7.0<1>:f   acc7.0<1;0>:f     r84.0<1;0>:f      r84.0<1>:f      
        add (8|M0)               r24.1<2>:ud   r148.0<1;1,0>:ud  r136.0<1;1,0>:ud {Compacted}
        add (8|M0)               acc4.0<1>:f   acc4.0<1;1,0>:f   acc5.0<1;1,0>:f 
        mov (8|M0)               r21.0<2>:d    r145.0<1;1,0>:d                 
        add (8|M0)               r27.1<2>:ud   r150.0<1;1,0>:ud  r136.0<1;1,0>:ud {Compacted}
        mov (8|M0)               r24.0<2>:d    r147.0<1;1,0>:d                 
        add (8|M0)               r30.1<2>:ud   r156.0<1;1,0>:ud  r136.0<1;1,0>:ud {Compacted}
        add (8|M0)               acc4.0<1>:f   acc4.0<1;1,0>:f   acc6.0<1;1,0>:f 
        mov (8|M0)               r27.0<2>:d    r149.0<1;1,0>:d                 
        add (8|M0)               r33.1<2>:ud   r163.0<1;1,0>:ud  r136.0<1;1,0>:ud {Compacted}
        mov (8|M0)               r30.0<2>:d    r151.0<1;1,0>:d                 
        add (8|M0)               r36.1<2>:ud   r180.0<1;1,0>:ud  r136.0<1;1,0>:ud {Compacted}
        add (8|M0)               r206.0<1>:f   acc4.0<1;1,0>:f   acc7.0<1;1,0>:f 
        mov (8|M0)               r33.0<2>:d    r157.0<1;1,0>:d                 
        add (8|M0)               r39.1<2>:ud   r192.0<1;1,0>:ud  r136.0<1;1,0>:ud {Compacted}
        mov (8|M0)               r36.0<2>:d    r164.0<1;1,0>:d                 
        mov (8|M0)               r39.0<2>:d    r181.0<1;1,0>:d                 
(W)     mov (4|M0)               r212.0<1>:ud  r206.4<1;1,0>:ud                 {F@1}
(W)     add (4|M0)               r4.0<1>:f     r206.0<1;1,0>:f   r212.0<1;1,0>:f  {I@1}
(W)     add (1|M0)               r53.0<1>:f    r4.0<0;1,0>:f     r4.2<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r53.1<1>:f    r4.1<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r241.0<1>:f   r53.0<0;1,0>:f    r53.1<0;1,0>:f   {Compacted,F@1}
        send.ugm (8|M0)          r117     r113    null:0  0x0            0x04804580           {$13} // wr:2+0, rd:8; load.ugm.d32x8.a64
        send.ugm (8|M0)          r125     r115    null:0  0x0            0x04804580           {$14} // wr:2+0, rd:8; load.ugm.d32x8.a64
        mul (8|M0)               r5.0<1>:f     r61.0<1;1,0>:f    r117.0<1;1,0>:f  {Compacted,$13.dst}
        mul (8|M0)               r8.0<1>:f     r64.0<1;1,0>:f    r118.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r11.0<1>:f    r65.0<1;1,0>:f    r119.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r14.0<1>:f    r66.0<1;1,0>:f    r120.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r17.0<1>:f    r68.0<1;1,0>:f    r121.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r6      r5:1    0x0            0x04000584           {A@5,$5} // wr:2+1, rd:0; store.ugm.d32.a64
        mul (8|M0)               r20.0<1>:f    r69.0<1;1,0>:f    r122.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r9      r8:1    0x0            0x04000584           {A@5,$6} // wr:2+1, rd:0; store.ugm.d32.a64
        mul (8|M0)               r23.0<1>:f    r72.0<1;1,0>:f    r123.0<1;1,0>:f  {Compacted,$8.src}
        send.ugm (8|M0)          null     r12     r11:1   0x0            0x04000584           {A@5,$7} // wr:2+1, rd:0; store.ugm.d32.a64
        mul (8|M0)               r26.0<1>:f    r73.0<1;1,0>:f    r124.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r15     r14:1   0x0            0x04000584           {A@5,$9} // wr:2+1, rd:0; store.ugm.d32.a64
        mul (8|M0)               r29.0<1>:f    r76.0<1;1,0>:f    r125.0<1;1,0>:f  {Compacted,$14.dst}
        send.ugm (8|M0)          null     r18     r17:1   0x0            0x04000584           {A@5,$10} // wr:2+1, rd:0; store.ugm.d32.a64
        mul (8|M0)               r32.0<1>:f    r77.0<1;1,0>:f    r126.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r21     r20:1   0x0            0x04000584           {A@5,$11} // wr:2+1, rd:0; store.ugm.d32.a64
        mul (8|M0)               r35.0<1>:f    r80.0<1;1,0>:f    r127.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r24     r23:1   0x0            0x04000584           {A@5,$12} // wr:2+1, rd:0; store.ugm.d32.a64
        mul (8|M0)               r38.0<1>:f    r81.0<1;1,0>:f    r128.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r27     r26:1   0x0            0x04000584           {A@5,$13} // wr:2+1, rd:0; store.ugm.d32.a64
        mul (8|M0)               r41.0<1>:f    r84.0<1;1,0>:f    r129.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r30     r29:1   0x0            0x04000584           {A@5,$14} // wr:2+1, rd:0; store.ugm.d32.a64
        mul (8|M0)               r44.0<1>:f    r85.0<1;1,0>:f    r130.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r33     r32:1   0x0            0x04000584           {A@5,$8} // wr:2+1, rd:0; store.ugm.d32.a64
        mul (8|M0)               r47.0<1>:f    r88.0<1;1,0>:f    r131.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r36     r35:1   0x0            0x04000584           {A@5,$15} // wr:2+1, rd:0; store.ugm.d32.a64
        mul (8|M0)               r50.0<1>:f    r89.0<1;1,0>:f    r132.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r39     r38:1   0x0            0x04000584           {A@5,$0} // wr:2+1, rd:0; store.ugm.d32.a64
        send.ugm (8|M0)          null     r42     r41:1   0x0            0x04000584           {A@4,$1} // wr:2+1, rd:0; store.ugm.d32.a64
        send.ugm (8|M0)          null     r45     r44:1   0x0            0x04000584           {A@3,$3} // wr:2+1, rd:0; store.ugm.d32.a64
        send.ugm (8|M0)          null     r48     r47:1   0x0            0x04000584           {A@2,$4} // wr:2+1, rd:0; store.ugm.d32.a64
        send.ugm (8|M0)          null     r51     r50:1   0x0            0x04000584           {A@1,$2} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.0) goto (8|M0)                          L18496                  L18496                
L18472:
(W)     add (1|M0)               r2.0<1>:d     r215.7<0;1,0>:d   192:w               {Compacted}
(W)     send.slm (1|M0)          null     r2      r241:1  0x0            0x02008504           {A@1,$5} // wr:1+1, rd:0; store.slm.d32x1t.a32
L18496:
        join (8|M0)                          L18512                                
L18512:
        sync.nop                             null                             {Compacted,$5.src}
(W)     send.slm (1|M0)          r2       r214    null:0  0x0            0x0210001F           {$6} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r4.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r4.10<1>:ub   r214.11<0;1,0>:ub                {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$6.dst}
(W)     send.gtwy (1|M0)         null     r4      null:0  0x0            0x02000004           {A@2,$7} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r215.4<0;1,0>:ub  0x4:uw             
(W)     mov (1|M0)               r5.0<1>:hf    0x1:hf                             
(f1.1)  sel (8|M0)               r7.0<1>:uw    r5.0<0;1,0>:uw    0x0:uw              {F@1}
(f0.0)  sel (8|M0)               r6.0<1>:uw    r5.0<0;1,0>:uw    0x0:uw             
        and (8|M0)    (ne)f0.0   null<1>:uw    r6.0<1;1,0>:uw    r7.0<1;1,0>:uw   {I@1}
(~f0.0) goto (8|M0)                          L19120                  L19120                
L18704:
(W)     shl (1|M0)               r2.0<2>:b     r214.8<0;1,0>:b   6:w              
(W)     shl (1|M0)               r22.0<1>:d    r215.0<0;1,0>:d   2:w               {Compacted,$11.src}
(W)     mov (1|M0)               r3.0<1>:ud    r2.0<0;1,0>:ub                   {I@2}
(W)     add (1|M0)               r9.0<2>:b     r2.0<0;1,0>:b     32:w               {$6.src}
        sync.nop                             null                             {Compacted,$12.src}
(W)     or (1|M0)                r24.0<1>:d    r22.0<0;1,0>:d    r215.2<0;1,0>:d  {Compacted,I@3}
        sync.nop                             null                             {Compacted,$7.src}
(W)     send.slm (1|M0)          r4       r3      null:0  0x0            0x0210C500           {A@3,$9} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     mov (1|M0)               r11.0<1>:ud   r9.0<0;1,0>:ub                   {I@2}
        sync.nop                             null                             {Compacted,$13.src}
(W)     shl (1|M0)               r26.0<1>:d    r24.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r30.0<1>:ud   r24.0<0;1,0>:ud   30:w               {$14.src}
(W)     send.slm (1|M0)          r13      r11     null:0  0x0            0x0210C500           {A@3,$10} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     addc (1|M0)              r28.0<1>:ud   r26.0<0;1,0>:ud   r1.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r31.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$8.src}
(W)     mov (1|M0)               r34.0<2>:d    r28.0<0;1,0>:d                   {I@2}
(W)     add (1|M0)               r5.0<1>:f     r4.0<0;1,0>:f     0.0:f               {Compacted,$9.dst}
(W)     add3 (1|M0)              r34.1<2>:ud   r31.0<0;0>:ud     r30.0<0;0>:ud     r1.7<0>:ud       {I@2}
(W)     add (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f     r4.1<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r7.0<1>:f     r6.0<0;1,0>:f     r4.2<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r8.0<1>:f     r7.0<0;1,0>:f     r4.3<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r10.0<1>:f    r8.0<0;1,0>:f     r4.4<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r12.0<1>:f    r10.0<0;1,0>:f    r4.5<0;1,0>:f    {Compacted,F@1}
        sync.nop                             null                             {Compacted,$9.src}
(W)     add (1|M0)               r14.0<1>:f    r12.0<0;1,0>:f    r4.6<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r15.0<1>:f    r14.0<0;1,0>:f    r4.7<0;1,0>:f    {Compacted,F@1}
        sync.nop                             null                             {Compacted,$10.dst}
(W)     add (1|M0)               r16.0<1>:f    r15.0<0;1,0>:f    r13.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r17.0<1>:f    r16.0<0;1,0>:f    r13.1<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r18.0<1>:f    r17.0<0;1,0>:f    r13.2<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r19.0<1>:f    r18.0<0;1,0>:f    r13.3<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r20.0<1>:f    r19.0<0;1,0>:f    r13.4<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r21.0<1>:f    r20.0<0;1,0>:f    r13.5<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r23.0<1>:f    r21.0<0;1,0>:f    r13.6<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r25.0<1>:f    r23.0<0;1,0>:f    r13.7<0;1,0>:f   {Compacted,F@1}
(W)     mul (1|M0)               r27.0<1>:f    r25.0<0;1,0>:f    0x3A000000:f               {Compacted,F@1}
(W)     add (1|M0)               r29.0<1>:f    r27.0<0;1,0>:f    r3.2<0;1,0>:f    {Compacted,F@1}
(W)     math.rsqt (1|M0)         r32.0<1>:f    r29.0<0;1,0>:f                   {@1,$5}
(W)     send.ugm (1|M0)          null     r34     r32:1   0x0            0x02008584           {A@1,$5} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L19120:
        join (8|M0)                          L19136                                
L19136:
(W)     mov (8|M0)               r255.0<1>:f   r214.0<1;1,0>:f                  {Compacted}
(W)     send.gtwy (1|M0)         null     r255    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L19160:
(W)     mov (16|M0)              null<1>:ud    0x7C6E976D:ud                             
(W)     mov (16|M0)              null<1>:ud    0xA1A937A9:ud                             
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
