// moe_sum(shared, gate, experts, routes, y, n, used): y[t][i] = shared[t][i] * sigmoid(gate[t * 16]) + sum over
// slots of weight[t][slot] * experts[t][slot][i]. SIMD16; one item per output value. Baseline ../moe_sum.cl.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:ud              {I@2}
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mad (1|M0)               r127.2<1>:ud  r127.2<0;0>:ud    r127.0<0;0>:uw    0x60:uw              {I@1}
(W)     mov (8|M0)               r4.0<1>:ud    r1.0<1;1,0>:ud                  
// Prologue block reads: local ids, arguments, work-group sizes.
(W)     send.dc0 (8|M0)          r1       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:uw              {$0.src}
(W)     send.dc0 (8|M0)          r3       r127    null:0  0x0            0x021842FD           {A@1,$1} // wr:1h+0, rd:1; oword aligned block read x2
        nop                    
        nop                    
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                              {$1.src}
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x022843FD           {A@1,$2} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r65.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r5.6<0;1,0>:d     0:w               {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.0<1>:d     r65.1<0;1,0>:d    7:w               {Compacted,I@3}
        add3 (16|M0)             r66.0<1>:d    r2.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@1}
(~f0.0) goto (16|M0)                         L392                  L392                
L360:
        mov (16|M0)              r68.0<1>:d    -1:w                              
        goto (16|M0)                         L392                  L752                
L392:
        join (16|M0)                         L752                                
L408:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.3<1>:f     r5.6<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r14.0<1>:f    0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r12.0<1>:f    r4.3<0;1,0>:f                    {@2,$3}
        mov (16|M0)              r8.0<1>:f     r66.0<1;1,0>:ud                  {Compacted,I@6}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mad (1|M0)               r15.0<1>:f    r12.0<0;0>:f      r14.0<0;0>:f      r12.0<0>:f       {Compacted,F@2}
(W)     mov (1|M0)               r6.3<1>:ud    r4.3<0;1,0>:f                   
        mov (16|M0)              r18.0<1>:ud   r8.0<1;1,0>:f                    {F@2}
        mul (16|M0)              r16.0<1>:f    r8.0<1;1,0>:f     r15.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r7.0<1>:d     r5.6<0;1,0>:d     -r6.3<0;1,0>:d   {I@2}
        add (16|M0)              r18.0<1>:d    r66.0<1;1,0>:d    -r18.0<1;1,0>:d  {Compacted,I@2}
        mov (16|M0)              r22.0<1>:ud   r16.0<1;1,0>:f                   {F@1}
(W)     mov (1|M0)               r24.0<1>:f    r7.0<0;1,0>:ud                   {Compacted,I@3}
        mov (16|M0)              r25.0<1>:f    r18.0<1;1,0>:ud                  {Compacted,I@2}
        mov (16|M0)              r30.0<1>:f    r22.0<1;1,0>:ud                  {Compacted,I@1}
        mad (16|M0)              acc0.0<1>:f   r8.0<1;0>:f       r30.0<1;0>:f      -r4.3<0>:f       {Compacted,F@1}
        mad (16|M0)              acc2.0<1>:f   r25.0<1;0>:f      r30.0<1;0>:f      -r24.0<0>:f      {Compacted}
        add (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mul (16|M0)              r38.0<1>:f    r15.0<0;1,0>:f    acc0.0<1;1,0>:f 
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        mov (16|M0)              r40.0<1>:ud   r38.0<1;1,0>:f                   {A@1}
        add (16|M0)              r42.0<1>:d    r40.0<1;1,0>:d    r22.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r42.0<1;1,0>:d    r5.12<0;1,0>:uw  {Compacted,I@1}
        mach (8|M0)              r42.0<1>:d    r42.0<1;1,0>:d    r5.6<0;1,0>:d    {Compacted}
(W)     mul (8|M8)               acc0.0<1>:d   r43.0<1;1,0>:d    r5.12<0;1,0>:uw 
        mach (8|M8)              r43.0<1>:d    r43.0<1;1,0>:d    r5.6<0;1,0>:d    {Compacted}
        add (16|M0)              r42.0<1>:d    r66.0<1;1,0>:d    -r42.0<1;1,0>:d  {Compacted,I@1}
        cmp (16|M0)   (ge)f0.0   r44.0<1>:ud   r42.0<1;1,0>:ud   r5.6<0;1,0>:ud   {Compacted,I@1}
        add3 (16|M0)             r68.0<1>:d    r40.0<1;0>:d      r22.0<1;0>:d      -r44.0<1>:d      {I@1}
L752:
        join (16|M0)                         L768                                
L768:
        cmp (16|M0)   (lt)f1.0   null<1>:d     r66.0<1;1,0>:ud   r5.6<0;1,0>:ud  
(W)     add (1|M0)               r2.0<1>:d     r5.6<0;1,0>:d     128:w               {Compacted}
(~f1.0) cmp (16|M0)   (ge)f1.0   null<1>:d     r6.0<0;1,0>:ud    r2.0<0;1,0>:ud   {I@1}
(~f1.0) goto (16|M0)                         L2464                  L2464                
L824:
        shl (16|M0)              r2.0<1>:d     r68.0<1;1,0>:d    1:w               {Compacted,$1.dst}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     r5.14<0;1,0>:uw  {Compacted,I@1}
        mach (8|M0)              r2.0<1>:d     r2.0<1;1,0>:d     r5.7<0;1,0>:d    {Compacted}
(W)     mul (8|M8)               acc0.0<1>:d   r3.0<1;1,0>:d     r5.14<0;1,0>:uw 
        mach (8|M8)              r3.0<1>:d     r3.0<1;1,0>:d     r5.7<0;1,0>:d    {Compacted}
        addc (8|M0)              r71.0<1>:ud   r2.0<1;1,0>:ud    r5.7<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        shl (16|M0)              r75.0<1>:d    r66.0<1;1,0>:d    2:w               {Compacted}
        mov (8|M0)               r73.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r72.0<1>:ud   r3.0<1;1,0>:ud    r5.7<0;1,0>:ud   {AccWrEn,I@4}
        shl (16|M0)              r10.0<1>:d    r68.0<1;1,0>:d    4:w               {Compacted}
        mov (8|M8)               r74.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r12.0<1>:ud   r75.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (16|M0)              r14.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r76.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r10.0<1>:ud   r10.0<1;1,0>:ud   30:w              
        mov (8|M8)               r19.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r20.0<1>:ud   r14.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shr (16|M0)              r88.0<1>:ud   r66.0<1;1,0>:ud   30:w              
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r21.0<1>:ud   r15.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r24.1<2>:ud   r22.0<1;0>:ud     r10.0<1;0>:ud     r4.7<0>:ud       {I@2}
        mov (8|M8)               r23.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r24.0<2>:d    r20.0<1;1,0>:d                  
        add3 (8|M8)              r26.1<2>:ud   r23.0<1;0>:ud     r11.0<1;0>:ud     r4.7<0>:ud       {I@2}
        mov (8|M8)               r26.0<2>:d    r21.0<1;1,0>:d                  
        add3 (8|M0)              r30.1<2>:ud   r18.0<1;0>:ud     r88.0<1;0>:ud     r4.5<0>:ud      
// Load shared[t][i].
        send.ugm (16|M0)         r28      r24     null:0  0x0            0x08200580           {A@2,$4} // wr:4+0, rd:2; load.ugm.d32.a64
        add3 (8|M8)              r32.1<2>:ud   r19.0<1;0>:ud     r89.0<1;0>:ud     r4.5<0>:ud      
        mov (8|M0)               r30.0<2>:d    r12.0<1;1,0>:d                  
        mov (8|M8)               r32.0<2>:d    r13.0<1;1,0>:d                  
(W)     mov (1|M0)               r40.0<1>:f    0xBF317200:f                              
// Load the token's gate logit.
        send.ugm (16|M0)         r34      r30     null:0  0x0            0x08200580           {A@1,$5} // wr:4+0, rd:2; load.ugm.d32.a64
(W)     mov (1|M0)               r44.0<1>:f    0xB5BFBE8E:f                              
(W)     mov (1|M0)               r58.0<1>:hf   0x1:hf                             
(W)     mov (1|M0)               r55.0<1>:f    0x4F800000:f                               {Compacted}
(W)     mov (1|M0)               r70.0<1>:d    r5.2<0;1,0>:d                   
(W)     mov (1|M0)               r70.1<1>:d    r5.3<0;1,0>:d                   
        mul (16|M0)              acc0.0<1>:f   r28.0<1;1,0>:f    -1.442695e+00:f               {$4.dst}
        rndz (16|M0)             r38.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        mad (16|M0)              acc0.0<1>:f   -r28.0<1;0>:f     r38.0<1;0>:f      r40.0<0>:f       {Compacted,F@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r38.0<1;0>:f      r44.0<0>:f       {Compacted}
        mul (16|M0)              r45.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        math.exp (16|M0)         r47.0<1>:f    r38.0<1;1,0>:f                   {$6}
        cmp (16|M0)   (gt)f0.0   null<1>:f     r28.0<1;1,0>:f    105.0:f              
        math.exp (16|M0)         r49.0<1>:f    r45.0<1;1,0>:f                   {@2,$7}
        cmp (16|M0)   (lt)f1.1   null<1>:f     r28.0<1;1,0>:f    -105.0:f              
        sync.nop                             null                             {Compacted,$7.dst}
        mul (16|M0)              acc0.0<1>:f   r47.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted,$6.dst}
        add (16|M0)              r47.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
(f0.0)  mov (16|M0)              r47.0<1>:f    1.0:f                               {Compacted}
(~f1.1) sel (16|M0)              r51.0<1>:f    r47.0<1;1,0>:f    inf:f               {F@1}
        and (16|M0)   (eq)f1.0   r53.0<1>:d    r51.0<1;1,0>:d    2139095040:d               {F@1}
        and (16|M0)   (eq)f0.1   null<1>:d     r51.0<1;1,0>:d    8388607:d              
        cmp (16|M0)   (eq)f0.0   null<1>:d     r53.0<1;1,0>:d    0:w               {Compacted,I@2}
        cmp (16|M0)   (ge)f1.1   null<1>:d     r53.0<1;1,0>:ud   0x64000000:ud             
(f0.1)  sel (16|M0)              acc0.0<1>:uw  r58.0<0;1,0>:uw   0x0:uw             
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r58.0<0;1,0>:uw   0x0:uw             
(f1.0)  sel (16|M0)              r56.0<1>:f    r55.0<0;1,0>:f    1.0:f               {Compacted}
(f1.1)  mov (16|M0)              r56.0<1>:f    0x2F800000:f                               {Compacted}
        or (16|M0)    (ne)f0.0   null<1>:uw    acc2.0<1;1,0>:uw  acc0.0<1;1,0>:uw
        mul (16|M0)              r61.0<1>:f    r51.0<1;1,0>:f    r56.0<1;1,0>:f   {Compacted,F@1}
        math.inv (16|M0)         r61.0<1>:f    r61.0<1;1,0>:f                   {@1,$8}
(W)     not (1|M0)               f1.1<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r5.7<0;1,0>:d     0:w              
        sync.allwr                           ($5,$8)                
        mul (16|M0)              acc0.0<1>:f   r61.0<1;1,0>:f    r34.0<1;1,0>:f   {Compacted,A@3}
(f1.1)  cmp (16|M0)   (eq)f1.1   null<1>:f     r34.0<1;1,0>:f    r51.0<1;1,0>:f   {I@2}
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r56.0<1;1,0>:f   {Compacted}
(~f1.1) sel (16|M0)              r77.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
(f0.1)  goto (16|M0)                         L2328                  L2328                
L1712:
(W)     mul (8|M0)               acc0.0<1>:d   r68.0<1;1,0>:d    r5.12<0;1,0>:uw  {Compacted,A@1}
        mach (8|M0)              r82.0<1>:d    r68.0<1;1,0>:d    r5.6<0;1,0>:d    {Compacted}
(W)     mul (8|M8)               acc0.0<1>:d   r69.0<1;1,0>:d    r5.12<0;1,0>:uw 
        mach (8|M8)              r83.0<1>:d    r69.0<1;1,0>:d    r5.6<0;1,0>:d    {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r68.0<1;1,0>:d    r5.14<0;1,0>:uw  {Compacted}
        mach (8|M0)              r79.0<1>:d    r68.0<1;1,0>:d    r5.7<0;1,0>:d    {Compacted}
(W)     mul (8|M8)               acc0.0<1>:d   r69.0<1;1,0>:d    r5.14<0;1,0>:uw 
(W)     mov (1|M0)               r70.2<1>:d    r5.0<0;1,0>:d                   
(W)     mov (1|M0)               r70.3<1>:d    r5.1<0;1,0>:d                   
(W)     mov (1|M0)               r70.4<1>:d    0:w                              
        mach (8|M8)              r80.0<1>:d    r69.0<1;1,0>:d    r5.7<0;1,0>:d    {Compacted}
L1840:
        addc (8|M0)              r2.0<1>:ud    r71.0<1;1,0>:ud   r70.4<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        add (16|M0)              r16.0<1>:d    r79.0<1;1,0>:d    r70.4<0;1,0>:d   {Compacted,I@2}
        add (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud  r73.0<1;1,0>:ud 
        addc (8|M8)              r3.0<1>:ud    r72.0<1;1,0>:ud   r70.4<0;1,0>:ud  {AccWrEn}
(W)     add (1|M0)               r70.4<1>:d    r70.4<0;1,0>:d    1:w              
        shl (16|M0)              r10.0<1>:d    r2.0<1;1,0>:d     2:w               {Compacted,I@2}
        add (8|M8)               r9.0<1>:ud    acc0.0<1;1,0>:ud  r74.0<1;1,0>:ud 
        addc (8|M0)              r12.0<1>:ud   r10.0<1;1,0>:ud   r70.0<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        shr (16|M0)              r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r11.0<1;1,0>:ud   r70.0<0;1,0>:ud  {AccWrEn}
        shl (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@5}
        mov (8|M8)               r19.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r16.0<1;1,0>:d    r5.12<0;1,0>:uw  {Compacted}
        mach (8|M0)              r16.0<1>:d    r16.0<1;1,0>:d    r5.6<0;1,0>:d    {Compacted}
(W)     mul (8|M8)               acc0.0<1>:d   r17.0<1;1,0>:d    r5.12<0;1,0>:uw 
        mach (8|M8)              r17.0<1>:d    r17.0<1;1,0>:d    r5.6<0;1,0>:d    {Compacted}
        or (16|M0)               r8.0<1>:d     r8.0<1;1,0>:d     r2.0<1;1,0>:d    {Compacted,I@6}
        add3 (16|M0)             r16.0<1>:d    r16.0<1;0>:d      r66.0<1;0>:d      -r82.0<1>:d      {I@2}
        shl (16|M0)              r20.0<1>:d    r16.0<1;1,0>:d    2:w               {Compacted,I@1}
        addc (8|M0)              r22.0<1>:ud   r20.0<1;1,0>:ud   r70.2<0;1,0>:ud  {AccWrEn,Compacted,I@1}
        shr (16|M0)              r16.0<1>:ud   r16.0<1;1,0>:ud   30:w              
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r23.0<1>:ud   r21.0<1;1,0>:ud   r70.2<0;1,0>:ud  {AccWrEn}
        add3 (8|M0)              r28.1<2>:ud   r18.0<1;0>:ud     r8.0<1;0>:ud      r70.1<0>:ud     
        mov (8|M8)               r27.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M8)              r30.1<2>:ud   r19.0<1;0>:ud     r9.0<1;0>:ud      r70.1<0>:ud     
        add3 (8|M0)              r32.1<2>:ud   r26.0<1;0>:ud     r16.0<1;0>:ud     r70.3<0>:ud      {I@5}
        mov (8|M0)               r28.0<2>:d    r12.0<1;1,0>:d                  
        mov (8|M8)               r30.0<2>:d    r13.0<1;1,0>:d                  
        add3 (8|M8)              r34.1<2>:ud   r27.0<1;0>:ud     r17.0<1;0>:ud     r70.3<0>:ud      {I@5}
        mov (8|M0)               r32.0<2>:d    r22.0<1;1,0>:d                  
        mov (8|M8)               r34.0<2>:d    r23.0<1;1,0>:d                  
// Loop over the slots: load the route weight.
        send.ugm (16|M0)         r36      r28     null:0  0x0            0x08200580           {A@4,$9} // wr:4+0, rd:2; load.ugm.d32.a64
// Load the expert output.
        send.ugm (16|M0)         r42      r32     null:0  0x0            0x08200580           {A@1,$10} // wr:4+0, rd:2; load.ugm.d32.a64
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r70.4<0;1,0>:ud   r5.7<0;1,0>:ud  
        sync.nop                             null                             {Compacted,$10.dst}
        mad (16|M0)              r77.0<1>:f    r77.0<1;0>:f      r42.0<1;0>:f      r36.0<1>:f       {Compacted,$9.dst}
// Next slot.
(f0.1)  goto.b (16|M0)                       L2328                  L1840                
L2328:
        join (16|M0)                         L2464                                
L2344:
        addc (8|M0)              r2.0<1>:ud    r75.0<1;1,0>:ud   r5.4<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r3.0<1>:ud    r76.0<1;1,0>:ud   r5.4<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r8.1<2>:ud    r7.0<1;0>:ud      r88.0<1;0>:ud     r5.5<0>:ud       {I@2}
        mov (8|M8)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r8.0<2>:d     r2.0<1;1,0>:d                   
        add3 (8|M8)              r10.1<2>:ud   r14.0<1;0>:ud     r89.0<1;0>:ud     r5.5<0>:ud       {I@2}
        mov (8|M8)               r10.0<2>:d    r3.0<1;1,0>:d                   
// Store y[t][i].
        send.ugm (16|M0)         null     r8      r77:2   0x0            0x08000584           {A@1,$11} // wr:4+2, rd:0; store.ugm.d32.a64
L2464:
        join (16|M0)                         L2480                                
L2480:
(W)     mov (8|M0)               r127.0<1>:f   r65.0<1;1,0>:f                   {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L2504:
(W)     mov (16|M0)              null<1>:ud    0x44CDAA34:ud                             
(W)     mov (16|M0)              null<1>:ud    0xDA239A1D:ud                             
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
