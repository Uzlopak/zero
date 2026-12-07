// hc_mix(normed, gate, mixed, width, streams): mixed[t][c] = mean over s of normed[t][s][c] * sigmoid(gate[t][s][c]).
// SIMD16 on SIMD8 hardware; one item per mixed value, token after token. Baseline ../hc_mix.cl.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x20:ud              {I@2}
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
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x021842FD           {A@1,$2} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r50.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     cmp (16|M0)   (eq)f1.0   null<1>:d     r5.2<0;1,0>:d     0:w               {A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.0<1>:d     r50.1<0;1,0>:d    7:w               {Compacted,I@3}
        add3 (16|M0)             r51.0<1>:d    r2.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@1}
(~f1.0) goto (16|M0)                         L400                  L400                
L368:
        mov (16|M0)              r78.0<1>:d    -1:w                              
        goto (16|M0)                         L400                  L768                
L400:
        join (16|M0)                         L768                                
L416:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.3<1>:f     r5.2<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r10.0<1>:f    0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r9.0<1>:f     r4.3<0;1,0>:f                    {@2,$3}
        mov (16|M0)              r7.0<1>:f     r51.0<1;1,0>:ud                  {Compacted,I@6}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mad (1|M0)               r11.0<1>:f    r9.0<0;0>:f       r10.0<0;0>:f      r9.0<0>:f        {Compacted,F@2}
(W)     mov (1|M0)               r5.4<1>:ud    r4.3<0;1,0>:f                   
        mov (16|M0)              r14.0<1>:ud   r7.0<1;1,0>:f                    {F@2}
        mul (16|M0)              r12.0<1>:f    r7.0<1;1,0>:f     r11.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r6.0<1>:d     r5.2<0;1,0>:d     -r5.4<0;1,0>:d   {I@2}
        add (16|M0)              r14.0<1>:d    r51.0<1;1,0>:d    -r14.0<1;1,0>:d  {Compacted,I@2}
        mov (16|M0)              r18.0<1>:ud   r12.0<1;1,0>:f                   {F@1}
(W)     mov (1|M0)               r20.0<1>:f    r6.0<0;1,0>:ud                   {Compacted,I@3}
        mov (16|M0)              r21.0<1>:f    r14.0<1;1,0>:ud                  {Compacted,I@2}
        mov (16|M0)              r26.0<1>:f    r18.0<1;1,0>:ud                  {Compacted,I@1}
        mad (16|M0)              acc0.0<1>:f   r7.0<1;0>:f       r26.0<1;0>:f      -r4.3<0>:f       {Compacted,F@1}
        mad (16|M0)              acc2.0<1>:f   r21.0<1;0>:f      r26.0<1;0>:f      -r20.0<0>:f      {Compacted}
        add (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mul (16|M0)              r34.0<1>:f    r11.0<0;1,0>:f    acc0.0<1;1,0>:f 
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        mov (16|M0)              r36.0<1>:ud   r34.0<1;1,0>:f                   {A@1}
        add (16|M0)              r38.0<1>:d    r36.0<1;1,0>:d    r18.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r38.0<1;1,0>:d    r5.4<0;1,0>:uw   {Compacted,I@1}
        mach (8|M0)              r38.0<1>:d    r38.0<1;1,0>:d    r5.2<0;1,0>:d    {Compacted}
(W)     mul (8|M8)               acc0.0<1>:d   r39.0<1;1,0>:d    r5.4<0;1,0>:uw  
        mach (8|M8)              r39.0<1>:d    r39.0<1;1,0>:d    r5.2<0;1,0>:d    {Compacted}
        add (16|M0)              r38.0<1>:d    r51.0<1;1,0>:d    -r38.0<1;1,0>:d  {Compacted,I@1}
        cmp (16|M0)   (ge)f1.1   r40.0<1>:ud   r38.0<1;1,0>:ud   r5.2<0;1,0>:ud   {I@1}
        add3 (16|M0)             r78.0<1>:d    r36.0<1;0>:d      r18.0<1;0>:d      -r40.0<1>:d      {I@1}
L768:
        join (16|M0)                         L784                                
L784:
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r5.3<0;1,0>:d     0:w              
(~f0.1) goto (16|M0)                         L848                  L848                
L816:
        mov (16|M0)              r80.0<1>:ud   0x0:ud                             
        goto (16|M0)                         L848                  L1896                
L848:
        join (16|M0)                         L1896                                
L864:
(W)     mul (8|M0)               acc0.0<1>:d   r78.0<1;1,0>:d    r5.4<0;1,0>:uw   {Compacted,I@7}
        mach (8|M0)              r82.0<1>:d    r78.0<1;1,0>:d    r5.2<0;1,0>:d    {Compacted}
(W)     mul (8|M8)               acc0.0<1>:d   r79.0<1;1,0>:d    r5.4<0;1,0>:uw  
        mach (8|M8)              r83.0<1>:d    r79.0<1;1,0>:d    r5.2<0;1,0>:d    {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r78.0<1;1,0>:d    r5.6<0;1,0>:uw   {Compacted}
        mach (8|M0)              r84.0<1>:d    r78.0<1;1,0>:d    r5.3<0;1,0>:d    {Compacted}
(W)     mul (8|M8)               acc0.0<1>:d   r79.0<1;1,0>:d    r5.6<0;1,0>:uw  
        mach (8|M8)              r85.0<1>:d    r79.0<1;1,0>:d    r5.3<0;1,0>:d    {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r84.0<1;1,0>:d    r5.4<0;1,0>:uw   {Compacted,I@3}
        mov (16|M0)              r80.0<1>:f    0.0:f                               {Compacted}
        add (16|M0)              r82.0<1>:d    r51.0<1;1,0>:d    -r82.0<1;1,0>:d  {Compacted}
        mach (8|M0)              r84.0<1>:d    r84.0<1;1,0>:d    r5.2<0;1,0>:d    {Compacted}
(W)     mul (8|M8)               acc0.0<1>:d   r85.0<1;1,0>:d    r5.4<0;1,0>:uw   {I@4}
(W)     mov (1|M0)               r53.0<1>:d    r4.4<0;1,0>:d                   
(W)     mov (1|M0)               r53.1<1>:d    r4.5<0;1,0>:d                   
(W)     mov (1|M0)               r53.2<1>:d    r4.6<0;1,0>:d                   
(W)     mov (1|M0)               r53.3<1>:d    r4.7<0;1,0>:d                   
(W)     mov (1|M0)               r53.4<1>:f    0xB5BFBE8E:f                              
(W)     mov (1|M0)               r53.5<1>:f    0xBF317200:f                              
(W)     mov (1|M0)               r53.6<1>:d    0:w                              
        mach (8|M8)              r85.0<1>:d    r85.0<1;1,0>:d    r5.2<0;1,0>:d    {Compacted}
L1112:
(W)     mul (1|M0)               acc0.0<1>:d   r53.6<0;1,0>:d    r5.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r8.0<1>:d     r53.6<0;1,0>:d    r5.2<0;1,0>:d   
(W)     mov (1|M0)               r69.0<1>:hf   0x1:hf                             
        add3 (16|M0)             r9.0<1>:d     r84.0<1;0>:d      r82.0<1;0>:d      r8.0<0>:d        {I@1}
        shl (16|M0)              r11.0<1>:d    r9.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r13.0<1>:ud   r11.0<1;1,0>:ud   r53.0<0;1,0>:ud  {AccWrEn,Compacted,I@1}
        shr (16|M0)              r24.0<1>:ud   r9.0<1;1,0>:ud    30:w              
        mov (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r14.0<1>:ud   r12.0<1;1,0>:ud   r53.0<0;1,0>:ud  {AccWrEn}
        add3 (8|M0)              r40.1<2>:ud   r15.0<1;0>:ud     r24.0<1;0>:ud     r53.1<0>:ud      {I@2}
        mov (8|M8)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r19.0<1>:ud   r11.0<1;1,0>:ud   r53.2<0;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r40.0<2>:d    r13.0<1;1,0>:d                  
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r20.0<1>:ud   r12.0<1;1,0>:ud   r53.2<0;1,0>:ud  {AccWrEn}
        add3 (8|M0)              r31.1<2>:ud   r22.0<1;0>:ud     r24.0<1;0>:ud     r53.3<0>:ud      {I@2}
        mov (8|M8)               r30.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r31.0<2>:d    r19.0<1;1,0>:d                  
        add3 (8|M8)              r33.1<2>:ud   r30.0<1;0>:ud     r25.0<1;0>:ud     r53.3<0>:ud      {I@2}
        mov (8|M8)               r33.0<2>:d    r20.0<1;1,0>:d                  
        add3 (8|M8)              r42.1<2>:ud   r18.0<1;0>:ud     r25.0<1;0>:ud     r53.1<0>:ud     
// Loop over the streams: load normed for each lane.
        send.ugm (16|M0)         r38      r31     null:0  0x0            0x08200580           {A@2,$4} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M8)               r42.0<2>:d    r14.0<1;1,0>:d                  
(W)     mov (1|M0)               r66.0<1>:f    0x4F800000:f                               {Compacted}
// Load the matching gate value.
        send.ugm (16|M0)         r44      r40     null:0  0x0            0x08200580           {A@1,$5} // wr:4+0, rd:2; load.ugm.d32.a64
(W)     add (1|M0)               r53.6<1>:d    r53.6<0;1,0>:d    1:w              
        mul (16|M0)              acc0.0<1>:f   r38.0<1;1,0>:f    -1.442695e+00:f               {$4.dst}
        rndz (16|M0)             r48.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        mad (16|M0)              acc0.0<1>:f   -r38.0<1;0>:f     r48.0<1;0>:f      r53.5<0>:f       {Compacted,F@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r48.0<1;0>:f      r53.4<0>:f       {Compacted}
        mul (16|M0)              r56.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        math.exp (16|M0)         r58.0<1>:f    r48.0<1;1,0>:f                   {$6}
        cmp (16|M0)   (gt)f0.0   null<1>:f     r38.0<1;1,0>:f    105.0:f              
        math.exp (16|M0)         r60.0<1>:f    r56.0<1;1,0>:f                   {@2,$7}
        cmp (16|M0)   (lt)f1.1   null<1>:f     r38.0<1;1,0>:f    -105.0:f              
        sync.nop                             null                             {Compacted,$7.dst}
        mul (16|M0)              acc0.0<1>:f   r58.0<1;1,0>:f    r60.0<1;1,0>:f   {Compacted,$6.dst}
        add (16|M0)              r58.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
(f0.0)  mov (16|M0)              r58.0<1>:f    1.0:f                               {Compacted}
(~f1.1) sel (16|M0)              r62.0<1>:f    r58.0<1;1,0>:f    inf:f               {F@1}
        and (16|M0)   (eq)f1.0   r64.0<1>:d    r62.0<1;1,0>:d    2139095040:d               {F@1}
        and (16|M0)   (eq)f0.1   null<1>:d     r62.0<1;1,0>:d    8388607:d              
        cmp (16|M0)   (eq)f0.0   null<1>:d     r64.0<1;1,0>:d    0:w               {Compacted,I@2}
        cmp (16|M0)   (ge)f1.1   null<1>:d     r64.0<1;1,0>:ud   0x64000000:ud             
(f0.1)  sel (16|M0)              acc0.0<1>:uw  r69.0<0;1,0>:uw   0x0:uw             
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r69.0<0;1,0>:uw   0x0:uw             
(f1.0)  sel (16|M0)              r67.0<1>:f    r66.0<0;1,0>:f    1.0:f               {Compacted}
(f1.1)  mov (16|M0)              r67.0<1>:f    0x2F800000:f                               {Compacted}
        or (16|M0)    (ne)f0.0   null<1>:uw    acc2.0<1;1,0>:uw  acc0.0<1;1,0>:uw
        mul (16|M0)              r72.0<1>:f    r62.0<1;1,0>:f    r67.0<1;1,0>:f   {Compacted,F@1}
        math.inv (16|M0)         r72.0<1>:f    r72.0<1;1,0>:f                   {@1,$8}
(W)     not (1|M0)               f1.1<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
        sync.allwr                           ($5,$8)                
        mul (16|M0)              acc0.0<1>:f   r72.0<1;1,0>:f    r44.0<1;1,0>:f   {Compacted,A@2}
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r53.6<0;1,0>:ud   r5.3<0;1,0>:ud  
(f1.1)  cmp (16|M0)   (eq)f1.1   null<1>:f     r44.0<1;1,0>:f    r62.0<1;1,0>:f   {I@2}
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r67.0<1;1,0>:f   {Compacted}
(~f1.1) sel (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f              
        add (16|M0)              r80.0<1>:f    r80.0<1;1,0>:f    acc0.0<1;1,0>:f 
// Next stream.
(f0.1)  goto.b (16|M0)                       L1896                  L1112                
L1896:
        join (16|M0)                         L1912                                
L1912:
(W)     mov (1|M0)               r2.0<1>:f     r5.3<0;1,0>:ud                   {Compacted}
(W)     mov (1|M0)               r4.3<1>:f     0x4F800000:f                               {Compacted}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     and (1|M0)    (eq)f1.0   r3.0<1>:d     r2.0<0;1,0>:d     2139095040:d               {F@2}
(W)     and (1|M0)               r13.0<1>:d    r2.0<0;1,0>:d     8388607:d              
        shl (16|M0)              r16.0<1>:d    r51.0<1;1,0>:d    2:w               {Compacted}
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r13.0<0;1,0>:d    0:w               {I@2}
(W)     cmp (1|M0)    (ge)f0.0   null<1>:ud    r3.0<0;1,0>:ud    0x64000000:ud             
(W&f1.0) sel (1|M0)              r5.4<1>:f     r4.3<0;1,0>:f     1.0:f               {F@1}
(W&~f0.1) cmp (16|M0) (eq)f0.1   null<1>:d     r3.0<0;1,0>:d     0:w              
(W&~f0.0) sel (1|M0)             r6.0<1>:f     r5.4<0;1,0>:f     0x2F800000:f               {F@1}
        addc (8|M0)              r20.0<1>:ud   r16.0<1;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@4}
(W)     mul (1|M0)               r7.0<1>:f     r2.0<0;1,0>:f     r6.0<0;1,0>:f    {Compacted,F@1}
(W)     not (1|M0)               f0.0<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.inv (1|M0)          r8.0<1>:f     r7.0<0;1,0>:f                    {$9}
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(f0.0)  cmp (16|M0)   (eq)f0.0   null<1>:f     r80.0<1;1,0>:f    r2.0<0;1,0>:f    {I@2}
        mul (16|M0)              r9.0<1>:f     r8.0<0;1,0>:f     r80.0<1;1,0>:f   {Compacted,$9.dst}
        addc (8|M8)              r21.0<1>:ud   r17.0<1;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r18.0<1>:ud   r51.0<1;1,0>:ud   30:w              
        mul (16|M0)              acc2.0<1>:f   r9.0<1;1,0>:f     r6.0<0;1,0>:f    {Compacted,F@1}
        mov (8|M8)               r27.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r23.1<2>:ud   r22.0<1;0>:ud     r18.0<1;0>:ud     r5.1<0>:ud       {I@2}
(~f0.0) sel (16|M0)              r14.0<1>:f    acc2.0<1;1,0>:f   1.0:f              
        add3 (8|M8)              r25.1<2>:ud   r27.0<1;0>:ud     r19.0<1;0>:ud     r5.1<0>:ud       {I@2}
        mov (8|M0)               r23.0<2>:d    r20.0<1;1,0>:d                  
        mov (8|M8)               r25.0<2>:d    r21.0<1;1,0>:d                  
(W)     mov (8|M0)               r127.0<1>:f   r50.0<1;1,0>:f                   {Compacted}
// Store mixed[t][c].
        send.ugm (16|M0)         null     r23     r14:2   0x0            0x08000584           {A@1,$10} // wr:4+2, rd:0; store.ugm.d32.a64
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L2304:
(W)     mov (16|M0)              null<1>:ud    0x6B7B9CDF:ud                             
(W)     mov (16|M0)              null<1>:ud    0xFC88699E:ud                             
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
