// hc_norm(x, w, y, width, epsilon, streams): y[g][i] = x[g][i] * rsqrt(sum(x[g]^2)/width + epsilon) * w[g % streams][i];
// one group of 128 per row g (a token's stream). SIMD16 on SIMD8 hardware, stateless 64-bit addressing.
// Baseline ../hc_norm.cl. Two loops over i = lid, lid+128, ... < width: squares, then scale and store.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x20:ud              {I@2}
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mad (1|M0)               r127.2<1>:ud  r127.2<0;0>:ud    r127.0<0;0>:uw    0x60:uw              {I@1}
(W)     mov (8|M0)               r4.0<1>:ud    r1.0<1;1,0>:ud                  
// Prologue block reads: local ids, then the arguments and work-group sizes.
(W)     send.dc0 (8|M0)          r1       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:uw              {$0.src}
(W)     send.dc0 (8|M0)          r3       r127    null:0  0x0            0x021842FD           {A@1,$1} // wr:1h+0, rd:1; oword aligned block read x2
        nop                    
        nop                    
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                              {$1.src}
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x021842FD           {A@1,$2} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r43.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     cmp (16|M0)   (eq)f1.1   null<1>:d     r5.0<0;1,0>:d     0:w               {A@1}
(W)     mov (1|M0)               r44.0<1>:d    r43.1<0;1,0>:d                   {I@3}
(W)     mul (1|M0)               acc0.0<1>:d   r44.0<0;1,0>:d    r4.12<0;1,0>:uw  {Compacted,I@1}
(W)     mach (1|M0)              r45.0<1>:d    r44.0<0;1,0>:d    r4.6<0;1,0>:d    {Compacted}
(~f1.1) goto (16|M0)                         L400                  L400                
L368:
(W)     mov (1|M0)               r44.1<1>:d    -1:w                              
        goto (16|M0)                         L400                  L728                
L400:
        join (16|M0)                         L728                                
L416:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r5.4<1>:f     r5.0<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r10.0<1>:f    0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r9.0<1>:f     r5.4<0;1,0>:f                    {@2,$3}
(W)     mov (1|M0)               r8.0<1>:f     r44.0<0;1,0>:ud                  {Compacted}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mad (1|M0)               r11.0<1>:f    r9.0<0;0>:f       r10.0<0;0>:f      r9.0<0>:f        {Compacted,F@2}
(W)     mov (1|M0)               r6.0<1>:ud    r5.4<0;1,0>:f                   
(W)     mov (1|M0)               r13.0<1>:ud   r8.0<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r12.0<1>:f    r8.0<0;1,0>:f     r11.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r7.0<1>:d     r5.0<0;1,0>:d     -r6.0<0;1,0>:d   {Compacted,I@2}
(W)     add (1|M0)               r7.1<1>:d     r44.0<0;1,0>:d    -r13.0<0;1,0>:d  {Compacted,I@2}
(W)     mov (1|M0)               r14.0<1>:ud   r12.0<0;1,0>:f                   {F@1}
(W)     mov (1|M0)               r16.0<1>:f    r7.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r16.1<1>:f    r7.1<0;1,0>:ud                   {Compacted,I@2}
(W)     mov (1|M0)               r18.0<1>:f    r14.0<0;1,0>:ud                  {Compacted,I@1}
(W)     mad (1|M0)               r19.0<1>:f    r8.0<0;0>:f       r18.0<0;0>:f      -r5.4<0>:f       {Compacted,F@1}
(W)     mad (1|M0)               r20.0<1>:f    r16.1<0;0>:f      r18.0<0;0>:f      -r16.0<0>:f      {Compacted}
(W)     add (1|M0)               r21.0<1>:f    r19.0<0;1,0>:f    r20.0<0;1,0>:f   {Compacted,F@1}
(W)     mul (1|M0)               r22.0<1>:f    r11.0<0;1,0>:f    r21.0<0;1,0>:f   {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r23.0<1>:ud   r22.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r24.0<1>:d    r23.0<0;1,0>:d    r14.0<0;1,0>:d   {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r24.0<0;1,0>:d    r5.0<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r26.0<1>:d    r24.0<0;1,0>:d    r5.0<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r27.0<1>:d    r44.0<0;1,0>:d    -r26.0<0;1,0>:d  {Compacted,I@1}
(W)     cmp (1|M0)    (lt)f1.0   null<1>:ud    r27.0<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(W&~f1.0) sel (1|M0)             r28.0<1>:d    r5.0<0;1,0>:d     0:w              
(W)     add3 (1|M0)              r44.1<1>:d    r44.0<0;0>:d      -r26.0<0;0>:d     -r28.0<0>:d      {I@1}
L728:
        join (16|M0)                         L744                                
L744:
(W)     mul (1|M0)               acc0.0<1>:ud  r44.1<0;1,0>:ud   r4.12<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r3.0<1>:ud    r44.1<0;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,$1.dst}
(W)     shl (1|M0)               r15.0<1>:d    r45.0<0;1,0>:d    2:w               {Compacted}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$0.dst}
        mov (16|M0)              r47.0<1>:d    r1.0<1;1,0>:uw                  
(W)     shl (1|M0)               r5.4<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r7.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted}
(W)     shr (1|M0)               r6.0<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r11.0<1>:ud   r5.4<0;1,0>:ud    r4.2<0;1,0>:ud   {AccWrEn,I@3}
        cmp (16|M0)   (gt)f0.0   null<1>:d     r4.6<0;1,0>:ud    r47.0<1;1,0>:ud 
(W)     or (1|M0)                r10.0<1>:d    r7.0<0;1,0>:d     r6.0<0;1,0>:d    {Compacted,I@3}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     subb (1|M0)              r46.0<1>:ud   r11.0<0;1,0>:ud   r15.0<0;1,0>:ud  {AccWrEn,I@4}
(W)     shr (1|M0)               r16.0<1>:ud   r45.0<0;1,0>:ud   30:w              
(W)     add3 (1|M0)              r14.0<1>:ud   r12.0<0;0>:ud     r10.0<0;0>:ud     r4.3<0>:ud       {I@3}
(W)     mov (1|M0)               r17.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r44.2<1>:ud   -r17.0<0;0>:ud    r14.0<0;0>:ud     -r16.0<0>:ud     {I@1}
(f0.0)  goto (16|M0)                         L1008                  L1008                
L976:
        mov (16|M0)              r50.0<1>:ud   0x0:ud                             
        goto (16|M0)                         L1008                  L1304                
L1008:
        join (16|M0)                         L1304                                
L1024:
        mov (16|M0)              r52.0<1>:f    r47.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r50.0<1>:f    0.0:f                               {Compacted,I@3}
(W)     mov (1|M0)               r44.3<1>:d    r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r44.4<1>:d    r4.1<0;1,0>:d                   
// Loop: sum the squares of the lane's values.
L1072:
        add (16|M0)              r8.0<1>:d     r45.0<0;1,0>:d    r52.0<1;1,0>:d   {Compacted,F@2}
        shl (16|M0)              r10.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r12.0<1>:ud   r10.0<1;1,0>:ud   r44.3<0;1,0>:ud  {AccWrEn,Compacted,I@1}
        shr (16|M0)              r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r11.0<1;1,0>:ud   r44.3<0;1,0>:ud  {AccWrEn}
        add3 (8|M0)              r15.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r44.4<0>:ud      {I@2}
        mov (8|M8)               r19.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r15.0<2>:d    r12.0<1;1,0>:d                  
        add3 (8|M8)              r17.1<2>:ud   r19.0<1;0>:ud     r9.0<1;0>:ud      r44.4<0>:ud      {I@2}
        mov (8|M8)               r17.0<2>:d    r13.0<1;1,0>:d                  
        add (16|M0)              r54.0<1>:d    r52.0<1;1,0>:d    128:w               {Compacted}
// Load x[g][i], one float per lane.
        send.ugm (16|M0)         r20      r15     null:0  0x0            0x08200580           {A@2,$4} // wr:4+0, rd:2; load.ugm.d32.a64
        cmp (16|M0)   (lt)f0.1   null<1>:d     r54.0<1;1,0>:ud   r4.6<0;1,0>:ud   {I@1}
        sync.nop                             null                             {Compacted,$4.dst}
        mad (16|M0)              r50.0<1>:f    r50.0<1;0>:f      r20.0<1;0>:f      r20.0<1>:f       {Compacted,F@1}
(~f0.1) goto (16|M0)                         L1304                  L1304                
L1280:
        mov (16|M0)              r52.0<1>:f    r54.0<1;1,0>:f                   {Compacted}
(W)     jmpi                                 L1072                                
// Subgroup reduction of the lane sums.
L1304:
        join (16|M0)                         L1320                                
L1320:
(W)     mov (16|M0)              r2.0<1>:ud    0x0:ud                             
        mov (16|M0)              r2.0<1>:f     r50.0<1;1,0>:f                   {Compacted,A@1}
(W)     mov (8|M0)               r10.0<1>:w    0x76543210:v                              
(W)     add (8|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
(W)     add (8|M0)               r10.8<1>:w    r10.0<1;1,0>:w    8:w               {I@1}
(W)     mov (4|M0)               r7.0<1>:ud    r6.4<1;1,0>:ud                   {F@1}
        cmp (16|M0)   (eq)f1.1   null<1>:w     r10.0<1;1,0>:w    0:w               {I@2}
(W)     add (4|M0)               r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r9.0<1>:f     r8.0<0;1,0>:f     r8.2<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r9.1<1>:f     r8.1<0;1,0>:f     r8.3<0;1,0>:f   
(W)     add (1|M0)               r49.0<1>:f    r9.0<0;1,0>:f     r9.1<0;1,0>:f    {Compacted,F@1}
(~f1.1) goto (16|M0)                         L1512                  L1512                
L1480:
(W)     shl (1|M0)               r2.0<1>:d     r43.8<0;1,0>:ub   2:w              
// Lane 0 of each subgroup stores its sum to SLM partial[subgroup id].
(W)     send.slm (1|M0)          null     r2      r49:1   0x0            0x02008504           {A@1,$5} // wr:1+1, rd:0; store.slm.d32x1t.a32
L1512:
        join (16|M0)                         L1528                                
L1528:
        sync.nop                             null                             {Compacted,$5.src}
// SLM fence, then the barrier: all partial[] writes are visible.
(W)     send.slm (1|M0)          r2       r43     null:0  0x0            0x0210001F           {$6} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r43.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$6.dst}
// Signal the work-group barrier.
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$7} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     mul (1|M0)               acc0.0<1>:d   r5.2<0;1,0>:d     r5.2<0;1,0>:uw  
(W)     mach (1|M0)              r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d   
(W)     mul (1|M0)               acc0.0<1>:d   r6.0<0;1,0>:d     r5.6<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r7.0<1>:d     r6.0<0;1,0>:d     r5.3<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r8.0<1>:d     r7.0<0;1,0>:d     15:w               {Compacted,I@1}
(W)     shr (1|M0)               r44.5<1>:ud   r8.0<0;1,0>:ud    4:w               {I@1}
(W)     cmp (16|M0)   (eq)f1.0   null<1>:d     r44.5<0;1,0>:d    0:w               {I@1}
(~f1.0) goto (16|M0)                         L1752                  L1752                
L1728:
(W)     mov (1|M0)               r44.6<1>:f    0.0:f                               {Compacted}
        goto (16|M0)                         L1752                  L1904                
L1752:
        join (16|M0)                         L1904                                
L1768:
(W)     mov (1|M0)               r44.7<1>:d    0:w                              
(W)     mov (1|M0)               r45.1<1>:f    0.0:f                               {Compacted}
L1792:
(W)     shl (1|M0)               r2.0<1>:d     r44.7<0;1,0>:d    2:w               {Compacted,I@1}
(W)     add (1|M0)               r44.7<1>:d    r44.7<0;1,0>:d    1:w              
        sync.nop                             null                             {Compacted,$7.src}
// Load partial[k] while adding up the group total.
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x02108500           {A@2,$8} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r44.7<0;1,0>:ud   r44.5<0;1,0>:ud  {I@1}
        sync.nop                             null                             {Compacted,$8.dst}
(W)     add (1|M0)               r45.1<1>:f    r45.1<0;1,0>:f    r3.0<0;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r44.6<1>:f    r45.1<0;1,0>:f                   {F@1}
(f0.1)  goto.b (16|M0)                       L1904                  L1792                
L1904:
        join (16|M0)                         L1920                                
L1920:
(~f0.0) goto (16|M0)                         L2728                  L2728                
// scale = rsqrt(total / width + epsilon).
L1936:
(W)     mov (1|M0)               r2.0<1>:f     r4.6<0;1,0>:ud                   {Compacted}
(W)     mov (1|M0)               r5.4<1>:f     0x4F800000:f                               {Compacted}
        sync.nop                             null                             {Compacted,$7.src}
(W)     and (1|M0)    (eq)f0.0   r3.0<1>:d     r2.0<0;1,0>:d     2139095040:d               {F@2}
(W)     and (1|M0)    (eq)f1.1   null<1>:d     r2.0<0;1,0>:d     8388607:d              
(W)     mov (1|M0)               r45.3<1>:d    r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r45.4<1>:d    r4.1<0;1,0>:d                   
(W)     cmp (1|M0)    (ge)f0.1   null<1>:ud    r3.0<0;1,0>:ud    0x64000000:ud              {I@4}
(W&f0.0) sel (1|M0)              r6.0<1>:f     r5.4<0;1,0>:f     1.0:f               {F@1}
(W&~f1.1) cmp (1|M0)  (eq)f1.1   null<1>:d     r3.0<0;1,0>:d     0:w              
(W)     mov (1|M0)               r45.5<1>:d    r4.4<0;1,0>:d                   
(W&~f0.1) sel (1|M0)             r7.0<1>:f     r6.0<0;1,0>:f     0x2F800000:f               {F@1}
(W)     mov (1|M0)               r45.6<1>:d    r4.5<0;1,0>:d                   
(W)     mul (1|M0)               r8.0<1>:f     r2.0<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@1}
(W)     not (1|M0)               f1.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.inv (1|M0)          r9.0<1>:f     r8.0<0;1,0>:f                    {$9}
(W&f1.0) cmp (1|M0)   (eq)f1.0   null<1>:f     r44.6<0;1,0>:f    r2.0<0;1,0>:f    {I@1}
(W)     mul (1|M0)               r10.0<1>:f    r9.0<0;1,0>:f     r44.6<0;1,0>:f   {Compacted,$9.dst}
(W)     mul (1|M0)               r11.0<1>:f    r10.0<0;1,0>:f    r7.0<0;1,0>:f    {Compacted,F@1}
(W&~f1.0) sel (1|M0)             r12.0<1>:f    r11.0<0;1,0>:f    1.0:f               {F@1}
(W)     add (1|M0)               r13.0<1>:f    r12.0<0;1,0>:f    r4.7<0;1,0>:f    {Compacted,F@1}
(W)     math.rsqt (1|M0)         r45.2<1>:f    r13.0<0;1,0>:f                   {@1,$10}
// Loop: y = x * scale * w.
L2232:
        add (16|M0)              r2.0<1>:d     r45.0<0;1,0>:d    r47.0<1;1,0>:d   {Compacted,$10.dst}
        shl (16|M0)              r6.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r45.3<0;1,0>:ud  {AccWrEn,Compacted,I@1}
        shr (16|M0)              r16.0<1>:ud   r2.0<1;1,0>:ud    30:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r45.3<0;1,0>:ud  {AccWrEn}
        add3 (8|M0)              r19.1<2>:ud   r10.0<1;0>:ud     r16.0<1;0>:ud     r45.4<0>:ud      {I@2}
        mov (8|M8)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r12.0<1>:ud   r46.0<0;1,0>:ud   r6.0<1;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r19.0<2>:d    r8.0<1;1,0>:d                   
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r46.0<0;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn}
        add3 (8|M8)              r21.1<2>:ud   r11.0<1;0>:ud     r17.0<1;0>:ud     r45.4<0>:ud      {I@5}
        mov (8|M8)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r23.0<1>:ud   r14.0<1;0>:ud     r44.2<0;0>:ud     r16.0<1>:ud      {I@4}
        mov (8|M8)               r21.0<2>:d    r9.0<1;1,0>:d                   
        add3 (8|M8)              r24.0<1>:ud   acc0.0<1;0>:ud    r44.2<0;0>:ud     r17.0<1>:ud     
// Load x[g][i].
        send.ugm (16|M0)         r25      r19     null:0  0x0            0x08200580           {A@2,$12} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r27.1<2>:ud   r23.0<1;1,0>:ud                 
        mov (8|M8)               r29.1<2>:ud   r24.0<1;1,0>:ud                  {I@2}
        mov (8|M0)               r27.0<2>:d    r12.0<1;1,0>:d                  
        mov (8|M8)               r29.0<2>:d    r13.0<1;1,0>:d                  
        addc (8|M0)              r33.0<1>:ud   r6.0<1;1,0>:ud    r45.5<0;1,0>:ud  {AccWrEn,Compacted}
// Load w[g % streams][i].
        send.ugm (16|M0)         r31      r27     null:0  0x0            0x08200580           {A@2,$13} // wr:4+0, rd:2; load.ugm.d32.a64
        add (16|M0)              r47.0<1>:d    r47.0<1;1,0>:d    128:w               {Compacted}
        mov (8|M0)               r35.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r34.0<1>:ud   r7.0<1;1,0>:ud    r45.5<0;1,0>:ud  {AccWrEn}
        cmp (16|M0)   (lt)f0.0   null<1>:d     r47.0<1;1,0>:ud   r4.6<0;1,0>:ud   {I@3}
        mov (8|M8)               r38.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$11.src}
        add3 (8|M0)              r39.1<2>:ud   r35.0<1;0>:ud     r16.0<1;0>:ud     r45.6<0>:ud      {I@4}
        add3 (8|M8)              r41.1<2>:ud   r38.0<1;0>:ud     r17.0<1;0>:ud     r45.6<0>:ud      {I@2}
        mov (8|M0)               r39.0<2>:d    r33.0<1;1,0>:d                  
        mov (8|M8)               r41.0<2>:d    r34.0<1;1,0>:d                  
        mul (16|M0)              acc0.0<1>:f   r25.0<1;1,0>:f    r45.2<0;1,0>:f   {Compacted,$12.dst}
        mul (16|M0)              r36.0<1>:f    acc0.0<1;1,0>:f   r31.0<1;1,0>:f   {Compacted,$13.dst}
// Store y[g][i].
        send.ugm (16|M0)         null     r39     r36:2   0x0            0x08000584           {A@1,$11} // wr:4+2, rd:0; store.ugm.d32.a64
(f0.0)  goto.b (16|M0)                       L2728                  L2232                
L2728:
        join (16|M0)                         L2744                                
L2744:
(W)     mov (8|M0)               r127.0<1>:f   r43.0<1;1,0>:f                   {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L2768:
(W)     mov (16|M0)              null<1>:ud    0xA33330AC:ud                             
(W)     mov (16|M0)              null<1>:ud    0xE943B516:ud                             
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
