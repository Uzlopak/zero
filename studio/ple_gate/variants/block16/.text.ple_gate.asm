// block16: ocloc output of a throwaway .cl (intel_sub_group_block_read/write of 16 floats per subgroup step in the
// dot product, value load and store; same per-lane accumulation order as shipped). Not hand-edited.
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
(W)     mov (8|M0)               r32.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     mov (1|M0)               r2.0<1>:d     r32.6<0;1,0>:d                   {A@1}
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r5.0<0;1,0>:d     0:w               {Compacted,$2.dst}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.2<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.1<0;1,0>:d    {Compacted,$1.dst}
        and (16|M0)              r6.0<1>:w     r1.0<1;1,0>:w     -16:w              
(W)     add (1|M0)               r5.2<1>:d     r3.0<0;1,0>:d     r32.1<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r33.4<1>:f    r4.4<0;1,0>:f                   
(W)     mul (1|M0)               acc0.0<1>:d   r5.2<0;1,0>:d     r5.0<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r33.0<1>:d    r5.2<0;1,0>:d     r5.0<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.0<0;1,0>:ud    r5.0<0;1,0>:uw  
(W)     mach (1|M0)              r8.0<1>:ud    r2.0<0;1,0>:ud    r5.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r33.5<1>:f    r4.5<0;1,0>:f                   
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r33.2<1>:w    r6.0<0;1,0>:w                   
(W)     mov (1|M0)               r33.3<1>:d    r8.0<0;1,0>:d                    {I@3}
(W)     mov (1|M0)               r33.2<1>:ud   r7.0<0;1,0>:ud                   {I@3}
(~f0.0) goto (16|M0)                         L560                  L560                
L528:
        mov (16|M0)              r44.0<1>:ud   0x0:ud                             
        goto (16|M0)                         L560                  L992                
L560:
        join (16|M0)                         L992                                
L576:
(W)     mov (1|M0)               r2.0<1>:d     r33.2<0;1,0>:uw                  {I@7}
        mov (16|M0)              r44.0<1>:f    0.0:f                               {Compacted,I@4}
(W)     addc (1|M0)              r46.0<1>:ud   r33.0<0;1,0>:ud   r2.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r33.6<1>:d    r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r33.7<1>:d    r4.1<0;1,0>:d                   
(W)     mov (1|M0)               r46.2<1>:f    r4.2<0;1,0>:f                   
(W)     mov (1|M0)               r46.3<1>:f    r4.3<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r46.4<1>:d    0:w                              
(W)     mov (1|M0)               r46.1<1>:ud   r3.0<0;1,0>:ud                   {I@3}
L712:
(W)     addc (1|M0)              r2.0<1>:ud    r46.0<0;1,0>:ud   r46.4<0;1,0>:ud  {AccWrEn,I@2}
(W)     add (1|M0)               r46.4<1>:d    r46.4<0;1,0>:d    128:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     add (1|M0)               r6.0<1>:ud    r3.0<0;1,0>:ud    r46.1<0;1,0>:ud  {Compacted,I@2}
(W)     addc (1|M0)              r7.0<1>:ud    r5.2<0;1,0>:ud    r33.6<0;1,0>:ud  {AccWrEn,I@2}
(W)     shr (1|M0)               r8.0<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r9.0<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r11.0<1>:ud   r5.2<0;1,0>:ud    r46.2<0;1,0>:ud  {AccWrEn,F@2}
(W)     or (1|M0)                r12.0<1>:d    r9.0<0;1,0>:d     r8.0<0;1,0>:d    {Compacted,I@3}
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r15.0<2>:f    r7.0<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r16.0<2>:f    r11.0<0;1,0>:f                   {Compacted,I@3}
(W)     add3 (1|M0)              r15.1<2>:ud   r10.0<0;0>:ud     r12.0<0;0>:ud     r33.7<0>:ud      {I@2}
(W)     add3 (1|M0)              r16.1<2>:ud   r14.0<0;0>:ud     r12.0<0;0>:ud     r46.3<0>:ud      {A@2}
(W)     mov (2|M0)               r17.0<1>:f    r15.0<1;1,0>:f                   {Compacted,A@2}
(W)     mov (2|M0)               r18.0<1>:f    r16.0<1;1,0>:f                   {Compacted,A@1}
(W)     send.ugm (1|M0)          r20      r17     null:0  0x0            0x0220D580           {A@2,$3} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     send.ugm (1|M0)          r26      r18     null:0  0x0            0x0220D580           {A@1,$4} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     cmp (16|M0)   (lt)f1.1   null<1>:d     r46.4<0;1,0>:ud   r5.0<0;1,0>:ud  
        sync.nop                             null                             {Compacted,$4.dst}
        mad (16|M0)              r44.0<1>:f    r44.0<1;0>:f      r26.0<1;0>:f      r20.0<1>:f       {Compacted,$3.dst}
(f1.1)  goto.b (16|M0)                       L992                  L712                
L992:
        join (16|M0)                         L1008                                
L1008:
(W)     mov (16|M0)              r2.0<1>:ud    0x0:ud                             
        mov (16|M0)              r2.0<1>:f     r44.0<1;1,0>:f                   {Compacted,A@1}
(W)     mov (8|M0)               r10.0<1>:w    0x76543210:v                              
(W)     add (8|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
(W)     add (8|M0)               r10.8<1>:w    r10.0<1;1,0>:w    8:w               {I@1}
(W)     mov (4|M0)               r7.0<1>:ud    r6.4<1;1,0>:ud                   {F@1}
        cmp (16|M0)   (eq)f1.0   null<1>:w     r10.0<1;1,0>:w    0:w               {I@2}
(W)     add (4|M0)               r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r9.0<1>:f     r8.0<0;1,0>:f     r8.2<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r9.1<1>:f     r8.1<0;1,0>:f     r8.3<0;1,0>:f   
(W)     add (1|M0)               r47.0<1>:f    r9.0<0;1,0>:f     r9.1<0;1,0>:f    {Compacted,F@1}
(~f1.0) goto (16|M0)                         L1200                  L1200                
L1168:
(W)     shl (1|M0)               r2.0<1>:d     r32.8<0;1,0>:ub   2:w              
(W)     send.slm (1|M0)          null     r2      r47:1   0x0            0x02008504           {A@1,$5} // wr:1+1, rd:0; store.slm.d32x1t.a32
L1200:
        join (16|M0)                         L1216                                
L1216:
        sync.nop                             null                             {Compacted,$5.src}
(W)     send.slm (1|M0)          r2       r32     null:0  0x0            0x0210001F           {$6} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r32.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$6.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$7} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(f0.0)  goto (16|M0)                         L2512                  L2512                
L1328:
(W)     mov (1|M0)               r13.0<1>:f    r5.0<0;1,0>:ud                   {Compacted}
(W)     mov (1|M0)               r2.0<1>:ud    0x0:uw                             
        sync.nop                             null                             {Compacted,F@1}
(W)     math.sqt (1|M0)          r14.0<1>:f    r13.0<0;1,0>:f                   {$8}
        sync.nop                             null                             {Compacted,$7.src}
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x0210C500           {A@1,$9} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     and (1|M0)    (eq)f0.1   r15.0<1>:d    r14.0<0;1,0>:d    2139095040:d               {$8.dst}
(W)     mov (1|M0)               r16.0<1>:ud   0x4F800000:ud                             
(W)     mov (1|M0)               r30.0<1>:ud   0xBF317200:ud                             
(W)     mov (1|M0)               r34.0<1>:ud   0xB5BFBE8E:ud                             
(W&f0.1) sel (1|M0)              r17.0<1>:f    r16.0<0;1,0>:f    1.0:f               {I@3}
(W)     cmp (1|M0)    (ge)f0.1   null<1>:ud    r15.0<0;1,0>:ud   0x64000000:ud              {F@1}
(W)     add (1|M0)               r5.2<1>:f     r3.0<0;1,0>:f     0.0:f               {Compacted,$9.dst}
(W)     mov (1|M0)               r41.0<1>:d    r33.2<0;1,0>:uw                 
(W)     add (1|M0)               r6.0<1>:f     r5.2<0;1,0>:f     r3.1<0;1,0>:f    {F@1}
(W&~f0.1) sel (1|M0)             r18.0<1>:f    r17.0<0;1,0>:f    0x2F800000:f              
(W)     add (1|M0)               r7.0<1>:f     r6.0<0;1,0>:f     r3.2<0;1,0>:f    {Compacted,F@2}
(W)     and (1|M0)    (eq)f0.1   null<1>:d     r14.0<0;1,0>:d    8388607:d               {F@2}
(W)     add (1|M0)               r8.0<1>:f     r7.0<0;1,0>:f     r3.3<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r19.0<1>:f    r14.0<0;1,0>:f    r18.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r9.0<1>:f     r8.0<0;1,0>:f     r3.4<0;1,0>:f    {Compacted,F@2}
(W&~f0.1) cmp (1|M0)  (eq)f0.1   null<1>:d     r15.0<0;1,0>:d    0:w              
(W)     add (1|M0)               r10.0<1>:f    r9.0<0;1,0>:f     r3.5<0;1,0>:f    {Compacted,F@1}
(W)     math.inv (1|M0)          r20.0<1>:f    r19.0<0;1,0>:f                   {$10}
(W)     add (1|M0)               r11.0<1>:f    r10.0<0;1,0>:f    r3.6<0;1,0>:f    {Compacted,F@1}
(W)     not (1|M0)               f0.0<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(W)     add (1|M0)               r12.0<1>:f    r11.0<0;1,0>:f    r3.7<0;1,0>:f    {Compacted,F@1}
(W)     addc (1|M0)              r48.0<1>:ud   r33.2<0;1,0>:ud   r41.0<0;1,0>:ud  {AccWrEn,I@4}
        sync.nop                             null                             {Compacted,$10.dst}
(W)     mul (1|M0)               r21.0<1>:f    r20.0<0;1,0>:f    r12.0<0;1,0>:f   {Compacted,F@1}
(W&f0.0) cmp (1|M0)   (eq)f0.0   null<1>:f     r12.0<0;1,0>:f    r14.0<0;1,0>:f   {I@2}
(W)     mul (1|M0)               r22.0<1>:f    r21.0<0;1,0>:f    r18.0<0;1,0>:f   {Compacted,F@2}
(W)     mov (1|M0)               r42.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r49.0<1>:ud   r33.0<0;1,0>:ud   r41.0<0;1,0>:ud  {AccWrEn}
(W&~f0.0) sel (1|M0)             r23.0<1>:f    r22.0<0;1,0>:f    1.0:f               {F@1}
(W)     mov (1|M0)               r43.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     sel (1|M0)    (ge)f0.0   r24.0<1>:f    (abs)r23.0<0;1,0>:f  1e-06:f            {F@1}
(W)     cmp (1|M0)    (lt)f0.0   null<1>:f     r23.0<0;1,0>:f    0.0:f              
(W)     math.sqt (1|M0)          r25.0<1>:f    r24.0<0;1,0>:f                   {@2,$11}
(W)     cmp (1|M0)    (gt)f1.1   null<1>:f     r23.0<0;1,0>:f    0.0:f              
(W&f0.0) sel (1|M0)              r26.0<1>:f    -r25.0<0;1,0>:f   0.0:f               {$11.dst}
(W)     mov (1|M0)               r46.7<1>:d    r4.6<0;1,0>:d                   
(W)     mov (1|M0)               r47.1<1>:d    r4.7<0;1,0>:d                   
(W&f1.1) sel (1|M0)              r27.0<1>:f    r25.0<0;1,0>:f    r26.0<0;1,0>:f   {F@1}
(W)     mov (1|M0)               r47.3<1>:d    0:w                              
(W)     mul (1|M0)               r28.0<1>:f    r27.0<0;1,0>:f    -1.442695e+00:f               {F@1}
(W)     cmp (1|M0)    (gt)f1.0   null<1>:f     r27.0<0;1,0>:f    105.0:f              
(W)     rndz (1|M0)              r29.0<1>:f    r28.0<0;1,0>:f                   {Compacted,F@2}
(W)     cmp (1|M0)    (lt)f0.1   null<1>:f     r27.0<0;1,0>:f    -105.0:f              
(W)     mad (1|M0)               r31.0<1>:f    -r27.0<0;0>:f     r30.0<0;0>:f      r29.0<0>:f       {F@2}
(W)     math.exp (1|M0)          r36.0<1>:f    r29.0<0;1,0>:f                   {$12}
(W)     mad (1|M0)               r35.0<1>:f    r31.0<0;0>:f      r34.0<0;0>:f      r29.0<0>:f       {Compacted,F@1}
(W)     add (1|M0)               r46.6<1>:ud   r42.0<0;1,0>:ud   r33.3<0;1,0>:ud  {I@6}
(W)     mul (1|M0)               r29.1<1>:f    r35.0<0;1,0>:f    1.442695e+00:f               {F@1}
(W)     mov (1|M0)               r47.2<1>:ud   r43.0<0;1,0>:ud                  {I@5}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.exp (1|M0)          r36.1<1>:f    r29.1<0;1,0>:f                   {$13}
        sync.nop                             null                             {Compacted,$13.dst}
(W)     mul (1|M0)               r37.0<1>:f    r36.0<0;1,0>:f    r36.1<0;1,0>:f   {Compacted,$12.dst}
(W)     add (1|M0)               r38.0<1>:f    r37.0<0;1,0>:f    1.0:f               {Compacted,F@1}
(W)     math.inv (1|M0)          r39.0<1>:f    r38.0<0;1,0>:f                   {@1,$14}
(W&~f1.0) sel (1|M0)             r40.0<1>:f    r39.0<0;1,0>:f    1.0:f               {$14.dst}
(W&~f0.1) sel (1|M0)             r46.5<1>:f    r40.0<0;1,0>:f    0.0:f               {F@1}
L2152:
(W)     addc (1|M0)              r2.0<1>:ud    r48.0<0;1,0>:ud   r47.3<0;1,0>:ud  {AccWrEn,I@3}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r6.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     add (1|M0)               r5.2<1>:ud    r3.0<0;1,0>:ud    r46.6<0;1,0>:ud  {I@2}
(W)     shr (1|M0)               r7.0<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r10.0<1>:ud   r6.0<0;1,0>:ud    r33.4<0;1,0>:ud  {AccWrEn,I@3}
(W)     shl (1|M0)               r8.0<1>:d     r5.2<0;1,0>:d     2:w               {Compacted,I@3}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     or (1|M0)                r9.0<1>:d     r8.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted,I@2}
(W)     mov (1|M0)               r12.0<2>:f    r10.0<0;1,0>:f                   {Compacted}
(W)     add3 (1|M0)              r12.1<2>:ud   r11.0<0;0>:ud     r9.0<0;0>:ud      r33.5<0>:ud      {I@1}
(W)     addc (1|M0)              r16.0<1>:ud   r49.0<0;1,0>:ud   r47.3<0;1,0>:ud  {AccWrEn}
(W)     mov (2|M0)               r13.0<1>:f    r12.0<1;1,0>:f                   {Compacted,A@1}
(W)     mov (1|M0)               r17.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r14      r13     null:0  0x0            0x0220D580           {$0} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     shl (1|M0)               r19.0<1>:d    r16.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     add (1|M0)               r18.0<1>:ud   r17.0<0;1,0>:ud   r47.2<0;1,0>:ud  {Compacted,I@2}
(W)     shr (1|M0)               r20.0<1>:ud   r16.0<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r25.0<1>:ud   r19.0<0;1,0>:ud   r46.7<0;1,0>:ud  {AccWrEn,I@3}
(W)     shl (1|M0)               r21.0<1>:d    r18.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     add (1|M0)               r47.3<1>:d    r47.3<0;1,0>:d    128:w               {Compacted}
(W)     mov (1|M0)               r26.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     or (1|M0)                r24.0<1>:d    r21.0<0;1,0>:d    r20.0<0;1,0>:d   {Compacted,I@3}
(W)     mov (1|M0)               r27.0<2>:f    r25.0<0;1,0>:f                   {Compacted}
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r47.3<0;1,0>:ud   r5.0<0;1,0>:ud   {I@3}
(W)     add3 (1|M0)              r27.1<2>:ud   r26.0<0;0>:ud     r24.0<0;0>:ud     r47.1<0>:ud      {I@2}
        sync.nop                             null                             {Compacted,$15.src}
(W)     mov (2|M0)               r30.0<1>:f    r27.0<1;1,0>:f                   {Compacted,A@1}
        mul (16|M0)              r28.0<1>:f    r14.0<1;1,0>:f    r46.5<0;1,0>:f   {Compacted,$0.dst}
(W)     send.ugm (1|M0)          null     r30     r28:2   0x0            0x0200C784           {A@1,$15} // wr:1+2, rd:0; store.ugm.d64x8t.a64
(f0.0)  goto.b (16|M0)                       L2512                  L2152                
L2512:
        join (16|M0)                         L2528                                
L2528:
(W)     mov (8|M0)               r127.0<1>:f   r32.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L2552:
(W)     mov (16|M0)              null<1>:ud    0x78846CC1:ud                             
(W)     mov (16|M0)              null<1>:ud    0x1FE6B432:ud                             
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
