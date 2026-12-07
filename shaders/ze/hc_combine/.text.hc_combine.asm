// hc_combine(residual, block, inject, width, streams, stride): residual[t][s][c] += block[t][c] *
// 2 * sigmoid(inject[t * stride + s]). SIMD16; one item per residual value. Baseline ../hc_combine.cl.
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
(W)     mov (8|M0)               r45.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mul (1|M0)               acc0.0<1>:d   r5.2<0;1,0>:d     r5.6<0;1,0>:uw   {A@1}
(W)     mach (1|M0)              r59.0<1>:d    r5.2<0;1,0>:d     r5.3<0;1,0>:d   
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.0<1>:d     r45.1<0;1,0>:d    7:w               {Compacted,I@4}
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r59.0<0;1,0>:d    0:w               {I@2}
        add3 (16|M0)             r57.0<1>:d    r2.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@2}
(f0.1)  goto (16|M0)                         L744                  L744                
L400:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.0<1>:f     r59.0<0;1,0>:ud                  {Compacted,A@1}
(W)     mov (1|M0)               r10.0<1>:f    0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r9.0<1>:f     r4.0<0;1,0>:f                    {@2,$3}
        mov (16|M0)              r7.0<1>:f     r57.0<1;1,0>:ud                  {Compacted}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mad (1|M0)               r11.0<1>:f    r9.0<0;0>:f       r10.0<0;0>:f      r9.0<0>:f        {Compacted,F@2}
(W)     mov (1|M0)               r5.5<1>:ud    r4.0<0;1,0>:f                   
        mov (16|M0)              r14.0<1>:ud   r7.0<1;1,0>:f                    {F@2}
        mul (16|M0)              r12.0<1>:f    r7.0<1;1,0>:f     r11.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r6.0<1>:d     r59.0<0;1,0>:d    -r5.5<0;1,0>:d   {Compacted,I@2}
        add (16|M0)              r14.0<1>:d    r57.0<1;1,0>:d    -r14.0<1;1,0>:d  {Compacted,I@2}
        mov (16|M0)              r18.0<1>:ud   r12.0<1;1,0>:f                   {F@1}
(W)     mov (1|M0)               r20.0<1>:f    r6.0<0;1,0>:ud                   {Compacted,I@3}
        mov (16|M0)              r21.0<1>:f    r14.0<1;1,0>:ud                  {Compacted,I@2}
        mov (16|M0)              r26.0<1>:f    r18.0<1;1,0>:ud                  {Compacted,I@1}
        mad (16|M0)              acc0.0<1>:f   r7.0<1;0>:f       r26.0<1;0>:f      -r4.0<0>:f       {Compacted,F@1}
        mad (16|M0)              acc2.0<1>:f   r21.0<1;0>:f      r26.0<1;0>:f      -r20.0<0>:f      {Compacted}
        add (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mul (16|M0)              r34.0<1>:f    r11.0<0;1,0>:f    acc0.0<1;1,0>:f 
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        mov (16|M0)              r36.0<1>:ud   r34.0<1;1,0>:f                   {A@1}
        add (16|M0)              r38.0<1>:d    r36.0<1;1,0>:d    r18.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r38.0<1;1,0>:d    r59.0<0;1,0>:uw  {Compacted,I@1}
        mach (8|M0)              r38.0<1>:d    r38.0<1;1,0>:d    r59.0<0;1,0>:d   {Compacted}
(W)     mul (8|M8)               acc0.0<1>:d   r39.0<1;1,0>:d    r59.0<0;1,0>:uw 
        mach (8|M8)              r39.0<1>:d    r39.0<1;1,0>:d    r59.0<0;1,0>:d   {Compacted}
        add (16|M0)              r38.0<1>:d    r57.0<1;1,0>:d    -r38.0<1;1,0>:d  {Compacted,I@1}
        cmp (16|M0)   (ge)f0.0   r40.0<1>:ud   r38.0<1;1,0>:ud   r59.0<0;1,0>:ud  {Compacted,I@1}
        add3 (16|M0)             r66.0<1>:d    r36.0<1;0>:d      r18.0<1;0>:d      -r40.0<1>:d      {I@1}
        goto (16|M0)                         L744                  L776                
L744:
        join (16|M0)                         L776                                
L760:
        mov (16|M0)              r66.0<1>:d    -1:w                              
L776:
        join (16|M0)                         L792                                
L792:
(W)     mul (8|M0)               acc0.0<1>:d   r66.0<1;1,0>:d    r5.4<0;1,0>:uw   {Compacted,I@2}
        mach (8|M0)              r94.0<1>:d    r66.0<1;1,0>:d    r5.2<0;1,0>:d    {Compacted}
(W)     mul (8|M8)               acc0.0<1>:d   r67.0<1;1,0>:d    r5.4<0;1,0>:uw  
        mach (8|M8)              r95.0<1>:d    r67.0<1;1,0>:d    r5.2<0;1,0>:d    {Compacted}
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r5.2<0;1,0>:d     0:w               {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r94.0<1;1,0>:d    r5.6<0;1,0>:uw   {Compacted,I@4}
        mach (8|M0)              r2.0<1>:d     r94.0<1;1,0>:d    r5.3<0;1,0>:d    {Compacted}
(W)     mul (8|M8)               acc0.0<1>:d   r95.0<1;1,0>:d    r5.6<0;1,0>:uw   {I@4}
        mach (8|M8)              r3.0<1>:d     r95.0<1;1,0>:d    r5.3<0;1,0>:d    {Compacted,$1.dst}
        add (16|M0)              r100.0<1>:d   r57.0<1;1,0>:d    -r2.0<1;1,0>:d   {Compacted,I@1}
(f0.0)  goto (16|M0)                         L1264                  L1264                
L904:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.0<1>:f     r5.2<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r10.0<1>:f    0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r9.0<1>:f     r4.0<0;1,0>:f                    {@2,$4}
        mov (16|M0)              r7.0<1>:f     r100.0<1;1,0>:ud                 {Compacted,I@3}
        sync.nop                             null                             {Compacted,$4.dst}
(W)     mad (1|M0)               r11.0<1>:f    r9.0<0;0>:f       r10.0<0;0>:f      r9.0<0>:f        {Compacted,F@2}
(W)     mov (1|M0)               r5.3<1>:ud    r4.0<0;1,0>:f                   
        mov (16|M0)              r14.0<1>:ud   r7.0<1;1,0>:f                    {F@2}
        mul (16|M0)              r12.0<1>:f    r7.0<1;1,0>:f     r11.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r6.0<1>:d     r5.2<0;1,0>:d     -r5.3<0;1,0>:d   {I@2}
        add (16|M0)              r14.0<1>:d    r100.0<1;1,0>:d   -r14.0<1;1,0>:d  {Compacted,I@2}
        mov (16|M0)              r18.0<1>:ud   r12.0<1;1,0>:f                   {F@1}
(W)     mov (1|M0)               r20.0<1>:f    r6.0<0;1,0>:ud                   {Compacted,I@3}
        mov (16|M0)              r21.0<1>:f    r14.0<1;1,0>:ud                  {Compacted,I@2}
        mov (16|M0)              r26.0<1>:f    r18.0<1;1,0>:ud                  {Compacted,I@1}
        mad (16|M0)              acc0.0<1>:f   r7.0<1;0>:f       r26.0<1;0>:f      -r4.0<0>:f       {Compacted,F@1}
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
        add (16|M0)              r38.0<1>:d    r100.0<1;1,0>:d   -r38.0<1;1,0>:d  {Compacted,I@1}
        cmp (16|M0)   (ge)f1.1   r40.0<1>:ud   r38.0<1;1,0>:ud   r5.2<0;1,0>:ud   {I@1}
        add3 (16|M0)             r96.0<1>:d    r36.0<1;0>:d      r18.0<1;0>:d      -r40.0<1>:d      {I@1}
        goto (16|M0)                         L1264                  L1296                
L1264:
        join (16|M0)                         L1296                                
L1280:
        mov (16|M0)              r96.0<1>:d    -1:w                              
L1296:
        join (16|M0)                         L1312                                
L1312:
(W)     mul (8|M0)               acc0.0<1>:d   r96.0<1;1,0>:d    r5.4<0;1,0>:uw   {Compacted,I@2}
        mach (8|M0)              r2.0<1>:d     r96.0<1;1,0>:d    r5.2<0;1,0>:d    {Compacted}
(W)     mul (8|M8)               acc0.0<1>:d   r97.0<1;1,0>:d    r5.4<0;1,0>:uw  
        mach (8|M8)              r3.0<1>:d     r97.0<1;1,0>:d    r5.2<0;1,0>:d    {Compacted}
        shl (16|M0)              r28.0<1>:d    r57.0<1;1,0>:d    2:w               {Compacted}
        add3 (16|M0)             r2.0<1>:d     r94.0<1;0>:d      r100.0<1;0>:d     -r2.0<1>:d       {I@2}
        shl (16|M0)              r6.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r42.0<1>:ud   r57.0<1;1,0>:ud   30:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        mov (8|M8)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r66.0<1;1,0>:d    r5.8<0;1,0>:uw   {Compacted}
        mach (8|M0)              r14.0<1>:d    r66.0<1;1,0>:d    r5.4<0;1,0>:d    {Compacted}
(W)     mul (8|M8)               acc0.0<1>:d   r67.0<1;1,0>:d    r5.8<0;1,0>:uw  
        mach (8|M8)              r15.0<1>:d    r67.0<1;1,0>:d    r5.4<0;1,0>:d    {Compacted}
        add3 (8|M0)              r48.1<2>:ud   r10.0<1;0>:ud     r2.0<1;0>:ud      r4.7<0>:ud       {I@6}
        add (16|M0)              r14.0<1>:d    r14.0<1;1,0>:d    r96.0<1;1,0>:d   {Compacted,I@2}
        shl (16|M0)              r16.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@1}
        addc (8|M0)              r18.0<1>:ud   r16.0<1;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r19.0<1>:ud   r17.0<1;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r22.1<2>:ud   r20.0<1;0>:ud     r14.0<1;0>:ud     r5.1<0>:ud       {I@2}
        mov (8|M8)               r21.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r22.0<2>:d    r18.0<1;1,0>:d                  
        add3 (8|M8)              r24.1<2>:ud   r21.0<1;0>:ud     r15.0<1;0>:ud     r5.1<0>:ud       {I@2}
        mov (8|M8)               r24.0<2>:d    r19.0<1;1,0>:d                  
        addc (8|M0)              r30.0<1>:ud   r28.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted}
// Load inject[t * stride + s].
        send.ugm (16|M0)         r26      r22     null:0  0x0            0x08200580           {A@2,$5} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r32.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r31.0<1>:ud   r29.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn}
        add3 (8|M8)              r50.1<2>:ud   r11.0<1;0>:ud     r3.0<1;0>:ud      r4.7<0>:ud      
        mov (8|M8)               r44.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r48.0<2>:d    r8.0<1;1,0>:d                   
        add3 (8|M0)              r52.1<2>:ud   r32.0<1;0>:ud     r42.0<1;0>:ud     r4.5<0>:ud       {I@5}
        mov (8|M8)               r50.0<2>:d    r9.0<1;1,0>:d                   
        add3 (8|M8)              r54.1<2>:ud   r44.0<1;0>:ud     r43.0<1;0>:ud     r4.5<0>:ud       {I@4}
        mov (8|M0)               r52.0<2>:d    r30.0<1;1,0>:d                  
        mov (8|M8)               r54.0<2>:d    r31.0<1;1,0>:d                  
// Load block[t][c].
        send.ugm (16|M0)         r60      r48     null:0  0x0            0x08200580           {A@4,$6} // wr:4+0, rd:2; load.ugm.d32.a64
// Load residual[t][s][c].
        send.ugm (16|M0)         r62      r52     null:0  0x0            0x08200580           {A@1,$7} // wr:4+0, rd:2; load.ugm.d32.a64
(W)     mov (1|M0)               r56.0<1>:f    0xBF317200:f                              
(W)     mov (1|M0)               r68.0<1>:f    0xB5BFBE8E:f                              
(W)     mov (1|M0)               r82.0<1>:hf   0x1:hf                             
(W)     mov (1|M0)               r79.0<1>:f    0x4F800000:f                               {Compacted}
(W)     mov (1|M0)               r87.0<1>:f    2.0:f                               {Compacted}
(W)     mov (8|M0)               r127.0<1>:f   r45.0<1;1,0>:f                   {Compacted}
        mul (16|M0)              acc0.0<1>:f   r26.0<1;1,0>:f    -1.442695e+00:f               {$5.dst}
        rndz (16|M0)             r46.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        mad (16|M0)              acc0.0<1>:f   -r26.0<1;0>:f     r46.0<1;0>:f      r56.0<0>:f       {Compacted,F@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r46.0<1;0>:f      r68.0<0>:f       {Compacted}
        mul (16|M0)              r69.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        math.exp (16|M0)         r71.0<1>:f    r46.0<1;1,0>:f                   {$8}
        math.exp (16|M0)         r73.0<1>:f    r69.0<1;1,0>:f                   {@1,$9}
        sync.nop                             null                             {Compacted,$9.dst}
        mul (16|M0)              acc0.0<1>:f   r71.0<1;1,0>:f    r73.0<1;1,0>:f   {Compacted,$8.dst}
        add (16|M0)              r75.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
        and (16|M0)   (eq)f0.1   r77.0<1>:d    r75.0<1;1,0>:d    2139095040:d               {F@1}
        and (16|M0)   (eq)f0.0   null<1>:d     r75.0<1;1,0>:d    8388607:d              
        cmp (16|M0)   (eq)f1.1   null<1>:d     r77.0<1;1,0>:d    0:w               {I@2}
        cmp (16|M0)   (ge)f1.0   null<1>:d     r77.0<1;1,0>:ud   0x64000000:ud             
(f0.0)  sel (16|M0)              acc0.0<1>:uw  r82.0<0;1,0>:uw   0x0:uw             
(f1.1)  sel (16|M0)              acc2.0<1>:uw  r82.0<0;1,0>:uw   0x0:uw             
(f0.1)  sel (16|M0)              r80.0<1>:f    r79.0<0;1,0>:f    1.0:f               {Compacted}
(f1.0)  mov (16|M0)              r80.0<1>:f    0x2F800000:f                               {Compacted}
        or (16|M0)    (ne)f1.1   null<1>:uw    acc2.0<1;1,0>:uw  acc0.0<1;1,0>:uw
        mul (16|M0)              r85.0<1>:f    r75.0<1;1,0>:f    r80.0<1;1,0>:f   {Compacted,F@1}
        math.inv (16|M0)         r85.0<1>:f    r85.0<1;1,0>:f                   {@1,$10}
(W)     not (1|M0)               f1.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        cmp (16|M0)   (lt)f0.0   null<1>:f     r26.0<1;1,0>:f    -105.0:f               {A@4}
        sync.nop                             null                             {Compacted,$10.dst}
        mul (16|M0)              acc0.0<1>:f   r85.0<1;1,0>:f    2.0:f               {Compacted,I@2}
        cmp (16|M0)   (gt)f1.1   null<1>:f     r26.0<1;1,0>:f    105.0:f               {I@1}
(f1.0)  cmp (16|M0)   (eq)f1.0   null<1>:f     r87.0<0;1,0>:f    r75.0<1;1,0>:f  
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r80.0<1;1,0>:f   {Compacted}
(~f1.0) sel (16|M0)              r90.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
(f1.1)  mov (16|M0)              r90.0<1>:f    2.0:f                               {Compacted}
(f0.0)  mov (16|M0)              r90.0<1>:f    0.0:f                               {Compacted}
        sync.allwr                           ($6,$7)                
        mad (16|M0)              r92.0<1>:f    r62.0<1;0>:f      r90.0<1;0>:f      r60.0<1>:f       {Compacted,F@1}
// Store the updated residual.
        send.ugm (16|M0)         null     r52     r92:2   0x0            0x08000584           {A@1,$11} // wr:4+2, rd:0; store.ugm.d32.a64
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT} // wr:1+0, rd:0; end of thread
L2352:
(W)     mov (16|M0)              null<1>:ud    0xBA595443:ud                             
(W)     mov (16|M0)              null<1>:ud    0x62BFA0F8:ud                             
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
