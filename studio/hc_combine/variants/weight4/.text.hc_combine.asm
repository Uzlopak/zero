// weight4 as ocloc compiled a throwaway .cl: one weight per row reused for four 128-channel chunks (grid x = width/512), residual fused with fma. Not hand-edited.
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
(W)     mov (8|M0)               r2.0<1>:ud    r0.0<1;1,0>:ud                   {$0.dst}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r4.7<0;1,0>:d     0:w               {A@1}
(f0.0)  goto (8|M0)                          L792                  L792                
L320:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mov (1|M0)               r5.1<1>:f     r4.7<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r10.1<1>:f    0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r5.2<1>:f     r5.1<0;1,0>:f                    {@2,$3}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     mov (1|M0)               r3.1<1>:f     r2.6<0;1,0>:ud                   {I@5}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mad (1|M0)               r3.2<1>:f     r5.2<0;0>:f       r10.1<0;0>:f      r5.2<0>:f        {F@2}
(W)     mov (1|M0)               r3.0<1>:ud    r5.1<0;1,0>:f                   
(W)     mov (1|M0)               r3.4<1>:ud    r3.1<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r3.3<1>:f     r3.1<0;1,0>:f     r3.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r10.4<1>:d    r4.7<0;1,0>:d     -r3.0<0;1,0>:d   {I@2}
(W)     add (1|M0)               r10.5<1>:d    r2.6<0;1,0>:d     -r3.4<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r3.5<1>:ud    r3.3<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r9.4<1>:f     r10.4<0;1,0>:ud                  {I@3}
(W)     mov (1|M0)               r9.5<1>:f     r10.5<0;1,0>:ud                  {I@2}
(W)     mov (1|M0)               r3.6<1>:f     r3.5<0;1,0>:ud                   {I@1}
(W)     mad (1|M0)               r3.7<1>:f     r3.1<0;0>:f       r3.6<0;0>:f       -r5.1<0>:f       {F@1}
(W)     mad (1|M0)               r5.3<1>:f     r9.5<0;0>:f       r3.6<0;0>:f       -r9.4<0>:f      
(W)     add (1|M0)               r5.4<1>:f     r3.7<0;1,0>:f     r5.3<0;1,0>:f    {F@1}
(W)     mul (1|M0)               r5.5<1>:f     r3.2<0;1,0>:f     r5.4<0;1,0>:f    {F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r5.6<1>:ud    r5.5<0;1,0>:f                    {A@1}
(W)     add (1|M0)               r5.7<1>:d     r5.6<0;1,0>:d     r3.5<0;1,0>:d    {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r5.7<0;1,0>:d     r4.14<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r6.0<1>:d     r5.7<0;1,0>:d     r4.7<0;1,0>:d   
(W)     add (1|M0)               r6.1<1>:d     r2.6<0;1,0>:d     -r6.0<0;1,0>:d   {I@1}
(W)     cmp (1|M0)    (ge)f0.0   r8.0<1>:ud    r6.1<0;1,0>:ud    r4.7<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r6.2<1>:d     r5.6<0;0>:d       r3.5<0;0>:d       -r8.0<0>:d       {I@1}
        goto (8|M0)                          L792                  L824                
L792:
        join (8|M0)                          L824                                
L808:
(W)     mov (1|M0)               r6.2<1>:d     -1:w                              
L824:
        join (8|M0)                          L840                                
L840:
(W)     mul (1|M0)               acc0.0<1>:d   r6.2<0;1,0>:d     r4.14<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r9.0<1>:d     r6.2<0;1,0>:d     r4.7<0;1,0>:d   
(W)     mul (1|M0)               acc0.0<1>:d   r6.2<0;1,0>:d     r5.0<0;1,0>:uw   {Compacted,$2.dst}
(W)     mach (1|M0)              r7.0<1>:d     r6.2<0;1,0>:d     r5.0<0;1,0>:d    {Compacted}
(W)     shl (1|M0)               r6.6<1>:d     r2.1<0;1,0>:d     9:w              
(W)     add3 (1|M0)              r6.3<1>:d     r7.0<0;0>:d       r2.6<0;0>:d       -r9.0<0>:d       {I@2}
        add (8|M0)               r16.0<1>:d    r6.6<0;1,0>:d     r1.0<1;1,0>:uw   {I@2}
(W)     shl (1|M0)               r6.4<1>:d     r6.3<0;1,0>:d     2:w               {I@2}
(W)     shr (1|M0)               r6.5<1>:ud    r6.3<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r10.0<1>:ud   r6.4<0;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r7.2<1>:f     0xBF317200:f                              
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r10.0<0;1,0>:f                   {Compacted,I@2}
(W)     add3 (1|M0)              r12.1<2>:ud   r11.0<0;0>:ud     r6.5<0;0>:ud      r4.5<0>:ud       {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r6.2<0;1,0>:d     r4.12<0;1,0>:uw 
(W)     send.ugm (1|M0)          r13      r12     null:0  0x0            0x02108580           {A@1,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mach (1|M0)              r14.0<1>:d    r6.2<0;1,0>:d     r4.6<0;1,0>:d   
(W)     mov (1|M0)               r7.4<1>:f     0xB5BFBE8E:f                              
        add (8|M0)               r15.0<1>:d    r14.0<0;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@1}
(W)     mov (1|M0)               r9.3<1>:f     0x4F800000:f                               {Compacted}
        shl (8|M0)               r17.0<1>:d    r15.0<1;1,0>:d    2:w               {Compacted,I@1}
        shr (8|M0)               r15.0<1>:ud   r15.0<1;1,0>:ud   30:w              
        addc (8|M0)              r18.0<1>:ud   r17.0<1;1,0>:ud   r4.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     mov (1|M0)               r9.6<1>:f     2.0:f                               {Compacted}
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.6<0;1,0>:d     r4.12<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r23.0<1>:d    r2.6<0;1,0>:d     r4.6<0;1,0>:d    {Compacted}
        add3 (8|M0)              r21.1<2>:ud   r20.0<1;0>:ud     r15.0<1;0>:ud     r4.3<0>:ud       {I@3}
        add (8|M0)               r26.0<1>:d    r23.0<0;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r21.0<2>:d    r18.0<1;1,0>:d                  
        shl (8|M0)               r24.0<1>:d    r26.0<1;1,0>:d    2:w               {Compacted,I@2}
        shr (8|M0)               r26.0<1>:ud   r26.0<1;1,0>:ud   30:w              
        addc (8|M0)              r25.0<1>:ud   r24.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        send.ugm (8|M0)          r19      r21     null:0  0x0            0x04100580           {$5} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r28.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r31.0<1>:d    r14.0<0;0>:d      r16.0<1;0>:d      128:w              
        add3 (8|M0)              r29.1<2>:ud   r28.0<1;0>:ud     r26.0<1;0>:ud     r4.1<0>:ud       {I@2}
        mov (8|M0)               r29.0<2>:d    r25.0<1;1,0>:d                  
        add3 (8|M0)              r42.0<1>:d    r23.0<0;0>:d      r16.0<1;0>:d      128:w              
        send.ugm (8|M0)          r27      r29     null:0  0x0            0x04100580           {A@2,$6} // wr:2+0, rd:1; load.ugm.d32.a64
        shl (8|M0)               r32.0<1>:d    r31.0<1;1,0>:d    2:w               {Compacted}
        shl (8|M0)               r39.0<1>:d    r42.0<1;1,0>:d    2:w               {Compacted,I@2}
        addc (8|M0)              r33.0<1>:ud   r32.0<1;1,0>:ud   r4.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        shr (8|M0)               r31.0<1>:ud   r31.0<1;1,0>:ud   30:w              
        mov (8|M0)               r36.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r40.0<1>:ud   r39.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@4}
        shr (8|M0)               r42.0<1>:ud   r42.0<1;1,0>:ud   30:w              
        mov (8|M0)               r44.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r34.1<2>:ud   r36.0<1;0>:ud     r31.0<1;0>:ud     r4.3<0>:ud       {I@4}
        mov (8|M0)               r34.0<2>:d    r33.0<1;1,0>:d                  
        add3 (8|M0)              r45.1<2>:ud   r44.0<1;0>:ud     r42.0<1;0>:ud     r4.1<0>:ud       {I@3}
        mov (8|M0)               r45.0<2>:d    r40.0<1;1,0>:d                  
        add3 (8|M0)              r43.0<1>:d    r14.0<0;0>:d      r16.0<1;0>:d      256:w              
        add3 (8|M0)              r55.0<1>:d    r23.0<0;0>:d      r16.0<1;0>:d      256:w              
        shl (8|M0)               r47.0<1>:d    r43.0<1;1,0>:d    2:w               {Compacted,I@2}
        shl (8|M0)               r53.0<1>:d    r55.0<1;1,0>:d    2:w               {Compacted,I@2}
        addc (8|M0)              r48.0<1>:ud   r47.0<1;1,0>:ud   r4.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        shr (8|M0)               r43.0<1>:ud   r43.0<1;1,0>:ud   30:w              
        mov (8|M0)               r49.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r56.0<1>:ud   r53.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@4}
        shr (8|M0)               r55.0<1>:ud   r55.0<1;1,0>:ud   30:w              
        mov (8|M0)               r60.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r50.1<2>:ud   r49.0<1;0>:ud     r43.0<1;0>:ud     r4.3<0>:ud       {I@4}
        mov (8|M0)               r50.0<2>:d    r48.0<1;1,0>:d                  
        add3 (8|M0)              r57.1<2>:ud   r60.0<1;0>:ud     r55.0<1;0>:ud     r4.1<0>:ud       {I@3}
(W)     mul (1|M0)               r6.7<1>:f     r13.0<0;1,0>:f    -1.442695e+00:f               {$4.dst}
        mov (8|M0)               r57.0<2>:d    r56.0<1;1,0>:d                  
(W)     rndz (1|M0)              r80.0<1>:f    r6.7<0;1,0>:f                    {Compacted,F@1}
        add3 (8|M0)              r62.0<1>:d    r14.0<0;0>:d      r16.0<1;0>:d      384:w              
(W)     mad (1|M0)               r7.1<1>:f     -r13.0<0;0>:f     r7.2<0;0>:f       r80.0<0>:f       {F@1}
(W)     math.exp (1|M0)          r77.0<1>:f    r80.0<0;1,0>:f                   {$7}
(W)     mad (1|M0)               r7.3<1>:f     r7.1<0;0>:f       r7.4<0;0>:f       r80.0<0>:f       {F@1}
        add3 (8|M0)              r74.0<1>:d    r23.0<0;0>:d      r16.0<1;0>:d      384:w              
(W)     mul (1|M0)               r80.1<1>:f    r7.3<0;1,0>:f     1.442695e+00:f               {F@1}
        shl (8|M0)               r61.0<1>:d    r62.0<1;1,0>:d    2:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.exp (1|M0)          r77.1<1>:f    r80.1<0;1,0>:f                   {$8}
        sync.nop                             null                             {Compacted,$8.dst}
(W)     mul (1|M0)               r7.5<1>:f     r77.0<0;1,0>:f    r77.1<0;1,0>:f   {$7.dst}
        shl (8|M0)               r68.0<1>:d    r74.0<1;1,0>:d    2:w               {Compacted,I@2}
(W)     add (1|M0)               r7.6<1>:f     r7.5<0;1,0>:f     1.0:f               {F@1}
        addc (8|M0)              r63.0<1>:ud   r61.0<1;1,0>:ud   r4.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     and (1|M0)    (eq)f0.0   r7.7<1>:d     r7.6<0;1,0>:d     2139095040:d               {F@1}
(W)     and (1|M0)    (eq)f1.0   null<1>:d     r7.6<0;1,0>:d     8388607:d              
        mov (8|M0)               r64.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r69.0<1>:ud   r68.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@5}
(W)     cmp (1|M0)    (ge)f1.1   null<1>:ud    r7.7<0;1,0>:ud    0x64000000:ud              {I@4}
(W&f0.0) sel (1|M0)              r8.1<1>:f     r9.3<0;1,0>:f     1.0:f              
(W&~f1.0) cmp (1|M0)  (eq)f1.0   null<1>:d     r7.7<0;1,0>:d     0:w              
        shr (8|M0)               r62.0<1>:ud   r62.0<1;1,0>:ud   30:w              
(W&~f1.1) sel (1|M0)             r8.2<1>:f     r8.1<0;1,0>:f     0x2F800000:f               {F@1}
(W)     cmp (1|M0)    (lt)f1.1   null<1>:f     r13.0<0;1,0>:f    -105.0:f               {I@3}
(W)     mul (1|M0)               r8.3<1>:f     r7.6<0;1,0>:f     r8.2<0;1,0>:f    {F@2}
(W)     not (1|M0)               f0.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.inv (1|M0)          r8.4<1>:f     r8.3<0;1,0>:f                    {$9}
(W&f0.1) cmp (1|M0)   (eq)f0.1   null<1>:f     r9.6<0;1,0>:f     r7.6<0;1,0>:f    {I@1}
(W)     mul (1|M0)               r8.5<1>:f     r8.4<0;1,0>:f     2.0:f               {$9.dst}
(W)     cmp (1|M0)    (gt)f1.0   null<1>:f     r13.0<0;1,0>:f    105.0:f              
(W)     mul (1|M0)               r8.6<1>:f     r8.5<0;1,0>:f     r8.2<0;1,0>:f    {F@2}
        shr (8|M0)               r74.0<1>:ud   r74.0<1;1,0>:ud   30:w              
(W&~f0.1) sel (1|M0)             r8.7<1>:f     r8.6<0;1,0>:f     1.0:f               {F@1}
        mov (8|M0)               r76.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W&~f1.0) sel (1|M0)             r9.1<1>:f     r8.7<0;1,0>:f     2.0:f               {F@1}
        add3 (8|M0)              r65.1<2>:ud   r64.0<1;0>:ud     r62.0<1;0>:ud     r4.3<0>:ud      
(W&~f1.1) sel (1|M0)             r9.2<1>:f     r9.1<0;1,0>:f     0.0:f               {F@1}
        add3 (8|M0)              r71.1<2>:ud   r76.0<1;0>:ud     r74.0<1;0>:ud     r4.1<0>:ud       {I@2}
        sync.allwr                           ($5,$6)                
        mad (8|M0)               r37.0<1>:f    r27.0<1;0>:f      r19.0<1;0>:f      r9.2<0>:f        {Compacted,F@1}
        mov (8|M0)               r65.0<2>:d    r63.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,F@1}
        send.ugm (8|M0)          null     r29     r37:1   0x0            0x04000584           {$10} // wr:2+1, rd:0; store.ugm.d32.a64
        mov (8|M0)               r71.0<2>:d    r69.0<1;1,0>:d                  
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
        send.ugm (8|M0)          r38      r34     null:0  0x0            0x04100580           {$11} // wr:2+0, rd:1; load.ugm.d32.a64
        send.ugm (8|M0)          r41      r45     null:0  0x0            0x04100580           {$12} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$12.dst}
        mad (8|M0)               r52.0<1>:f    r41.0<1;0>:f      r38.0<1;0>:f      r9.2<0>:f        {Compacted,$11.dst}
        send.ugm (8|M0)          null     r45     r52:1   0x0            0x04000584           {A@1,$13} // wr:2+1, rd:0; store.ugm.d32.a64
        send.ugm (8|M0)          r54      r50     null:0  0x0            0x04100580           {$14} // wr:2+0, rd:1; load.ugm.d32.a64
        send.ugm (8|M0)          r59      r57     null:0  0x0            0x04100580           {$15} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$15.dst}
        mad (8|M0)               r67.0<1>:f    r59.0<1;0>:f      r54.0<1;0>:f      r9.2<0>:f        {Compacted,$14.dst}
        send.ugm (8|M0)          null     r57     r67:1   0x0            0x04000584           {A@1,$0} // wr:2+1, rd:0; store.ugm.d32.a64
        send.ugm (8|M0)          r70      r65     null:0  0x0            0x04100580           {A@2,$1} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r73      r71     null:0  0x0            0x04100580           {$2} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$2.dst}
        mad (8|M0)               r75.0<1>:f    r73.0<1;0>:f      r70.0<1;0>:f      r9.2<0>:f        {Compacted,$1.dst}
        send.ugm (8|M0)          null     r71     r75:1   0x0            0x04000584           {A@1,$3} // wr:2+1, rd:0; store.ugm.d32.a64
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT} // wr:1+0, rd:0; end of thread
L2544:
(W)     mov (16|M0)              null<1>:ud    0x9F1D8EA5:ud                             
(W)     mov (16|M0)              null<1>:ud    0x311239E2:ud                             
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
