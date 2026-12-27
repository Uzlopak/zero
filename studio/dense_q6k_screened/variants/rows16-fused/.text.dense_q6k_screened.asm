L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r105.0<1>:ud  r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
// Sixteen rows a thread in two halves of eight lanes: row = 256 * group + 16 * thread + lane (+ 8 in the second). The
// threads of a fused pair loop over their kept rows together: a thread without rows left has its lanes off, and its (W)
// loads then read the weights of the last row it scored (row 0 before the first). A thread past the last row has no
// valid lane and loads nothing but best.
(W)     shl (1|M0)               r119.1<1>:d   r105.1<0;1,0>:d   8:w               {A@1}
(W)     mov (1|M0)               r119.2<1>:ud  r105.8<0;1,0>:ub                    {I@1}
(W)     shl (1|M0)               r119.2<1>:d   r119.2<0;1,0>:d   4:w               {I@1}
(W)     add (1|M0)               r119.0<1>:d   r119.1<0;1,0>:d   r119.2<0;1,0>:d   {I@1}
(W)     mov (8|M0)               r107.0<1>:w   0x76543210:v                        {A@1}
(W)     mov (2|M0)               r3.0<1>:f     r2.0<1;1,0>:f
        mov (8|M0)               r121.0<1>:ud  r107.0<1;1,0>:uw                    {I@1}
        add (8|M0)               r122.0<1>:d   r121.0<1;1,0>:d   r119.0<0;1,0>:d   {I@1}
// Lanes past the last row load and store nothing.
        cmp (8|M0)    (lt)f0.0   r123.0<1>:ud  r122.0<1;1,0>:ud  r2.3<0;1,0>:ud    {I@1}
        shl (8|M0)               r124.0<1>:ud  r122.0<1;1,0>:ud  2:w               {I@2}
        addc (8|M0)              r125.0<1>:ud  r124.0<1;1,0>:ud  r1.6<0;1,0>:ud    {AccWrEn,I@1}
        mov (8|M0)               r8.0<2>:d     r125.0<1;1,0>:d                     {I@1}
        add (8|M0)               r8.1<2>:ud    acc0.0<1;1,0>:ud  r1.7<0;1,0>:ud
        addc (8|M0)              r125.0<1>:ud  r124.0<1;1,0>:ud  r1.4<0;1,0>:ud    {AccWrEn,I@2}
        mov (8|M0)               r10.0<2>:d    r125.0<1;1,0>:d                     {I@1}
        add (8|M0)               r10.1<2>:ud   acc0.0<1;1,0>:ud  r1.5<0;1,0>:ud
(f0.0)  send.ugm (8|M0)          r13      r8      null:0  0x0            0x04100580           {A@1,$1} // wr:2+0, rd:1; load.ugm.d32x1.a64
// The second eight rows.
        add (8|M0)               r26.0<1>:d    r122.0<1;1,0>:d   8:w
        cmp (8|M0)    (lt)f0.0   r27.0<1>:ud   r26.0<1;1,0>:ud   r2.3<0;1,0>:ud    {I@1}
        shl (8|M0)               r124.0<1>:ud  r26.0<1;1,0>:ud   2:w               {I@2}
        addc (8|M0)              r125.0<1>:ud  r124.0<1;1,0>:ud  r1.6<0;1,0>:ud    {AccWrEn,I@1}
        mov (8|M0)               r20.0<2>:d    r125.0<1;1,0>:d                     {I@1}
        add (8|M0)               r20.1<2>:ud   acc0.0<1;1,0>:ud  r1.7<0;1,0>:ud
        addc (8|M0)              r125.0<1>:ud  r124.0<1;1,0>:ud  r1.4<0;1,0>:ud    {AccWrEn,I@2}
        mov (8|M0)               r22.0<2>:d    r125.0<1;1,0>:d                     {I@1}
        add (8|M0)               r22.1<2>:ud   acc0.0<1;1,0>:ud  r1.5<0;1,0>:ud
(f0.0)  send.ugm (8|M0)          r25      r20     null:0  0x0            0x04100580           {A@1,$5} // wr:2+0, rd:1; load.ugm.d32x1.a64
// best: the token at dword 0, the screen's best score as its order key at dword 3 (head_choice's best[0]). The
// score is the key with the top bit cleared, or its negation; screen[token] needs no load of its own.
(W)     send.ugm (1|M0)          r14      r3      null:0  0x0            0x0210B580           {A@1,$2} // wr:1+0, rd:1; load.ugm.d32x4t.a64
        sync.nop                             null                             {Compacted,$2.dst}
(W)     cmp (8|M0)    (ge)f1.1   r17.0<1>:d    r14.0<0;1,0>:d    0:w
(W)     and (1|M0)               r15.0<1>:ud   r14.3<0;1,0>:ud   0x7FFFFFFF:ud
(W)     mov (1|M0)               r15.1<1>:d    -r14.3<0;1,0>:d
(W)     cmp (8|M0)    (lt)f0.1   null<1>:d     r14.3<0;1,0>:d    0:w
(W&f0.1) sel (1|M0)              r15.2<1>:ud   r15.0<0;1,0>:ud   r15.1<0;1,0>:ud   {I@2}
(W)     add (1|M0)               r15.3<1>:f    r15.2<0;1,0>:f    -r2.4<0;1,0>:f    {I@1}
        sync.nop                             null                             {Compacted,$1.dst}
        sync.nop                             null                             {Compacted,$5.dst}
(W)     cmp (8|M0)    (ge)f1.0   r16.0<1>:f    r13.0<1;1,0>:f    r15.3<0;1,0>:f    {A@1}
(W)     cmp (8|M0)    (ge)f1.0   r28.0<1>:f    r25.0<1;1,0>:f    r15.3<0;1,0>:f
// r16: the lanes to score; r18: the lanes to give -inf.
        and (8|M0)               r16.0<1>:ud   r16.0<1;1,0>:ud   r123.0<1;1,0>:ud  {A@1}
        and (8|M0)               r16.0<1>:ud   r16.0<1;1,0>:ud   r17.0<1;1,0>:ud   {I@1}
        and (8|M0)               r18.0<1>:ud   r123.0<1;1,0>:ud  -r16.0<1;1,0>:ud  {I@1}
        cmp (8|M0)    (ne)f0.1   null<1>:ud    r18.0<1;1,0>:ud   0x0:ud            {I@1}
        mov (8|M0)               r12.0<1>:f    -inf:f
(f0.1)  send.ugm (8|M0)          null     r10     r12:1   0x0            0x04000584           {A@1,$3} // wr:2+1, rd:0; store.ugm.d32x1.a64
        and (8|M0)               r28.0<1>:ud   r28.0<1;1,0>:ud   r27.0<1;1,0>:ud
        and (8|M0)               r28.0<1>:ud   r28.0<1;1,0>:ud   r17.0<1;1,0>:ud   {I@1}
        and (8|M0)               r29.0<1>:ud   r27.0<1;1,0>:ud   -r28.0<1;1,0>:ud  {I@1}
        cmp (8|M0)    (ne)f0.1   null<1>:ud    r29.0<1;1,0>:ud   0x0:ud            {I@1}
(f0.1)  send.ugm (8|M0)          null     r22     r12:1   0x0            0x04000584           {A@1,$6} // wr:2+1, rd:0; store.ugm.d32x1.a64
// r120: the kept lanes as bits, the second half's from bit 8.
        mov (8|M0)               r18.0<1>:ud   0x1:ud                              {I@2}
        shl (8|M0)               r18.0<1>:ud   r18.0<1;1,0>:ud   r121.0<1;1,0>:ud  {I@1}
        and (8|M0)               r16.0<1>:ud   r16.0<1;1,0>:ud   r18.0<1;1,0>:ud   {I@1}
        shl (8|M0)               r18.0<1>:ud   r18.0<1;1,0>:ud   8:w               {I@1}
        and (8|M0)               r28.0<1>:ud   r28.0<1;1,0>:ud   r18.0<1;1,0>:ud   {I@1}
        or (8|M0)                r16.0<1>:ud   r16.0<1;1,0>:ud   r28.0<1;1,0>:ud   {I@1}
(W)     or (4|M0)                r16.0<1>:ud   r16.0<1;1,0>:ud   r16.4<1;1,0>:ud   {I@1}
(W)     or (2|M0)                r16.0<1>:ud   r16.0<1;1,0>:ud   r16.2<1;1,0>:ud   {I@1}
(W)     or (1|M0)                r120.0<1>:ud  r16.0<0;1,0>:ud   r16.1<0;1,0>:ud   {I@1}
// One kept row after another.
(W)     mov (1|M0)               r106.0<1>:d   0:w                                  {A@1}
(W)     cmp (8|M0)    (ne)f0.1   null<1>:ud    r120.0<0;1,0>:ud  0x0:ud            {A@1}
(~f0.1) goto (8|M0)                          L4552                  L4552
L640:
        sync.allwr null
        sync.allrd null
(W)     cmp (8|M0)    (ne)f0.1   null<1>:ud    r120.0<0;1,0>:ud  0x0:ud            {A@1}
(W)     fbl (1|M0)               r119.3<1>:ud  r120.0<0;1,0>:ud
(W)     add (1|M0)               r119.4<1>:d   r120.0<0;1,0>:d   -1:w
(W)     and (1|M0)               r120.0<1>:ud  r120.0<0;1,0>:ud  r119.4<0;1,0>:ud  {I@1}
(W&f0.1) add (1|M0)              r106.0<1>:d   r119.0<0;1,0>:d   r119.3<0;1,0>:d   {I@3}
(W)     shl (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   2:w               {I@1}
(W)     shr (1|M0)               r106.2<1>:ud  r106.0<0;1,0>:ud  30:w              {I@2}
L656:
(W)     shr (1|M0)               r106.3<1>:ud  r2.2<0;1,0>:ud    8:w
        mov (8|M0)               r110.0<1>:d   r107.0<1;1,0>:uw                
(W)     mul (1|M0)               acc0.0<1>:ud  r106.0<0;1,0>:ud  r106.6<0;1,0>:uw {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r106.0<0;1,0>:ud  r106.3<0;1,0>:ud {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r106.3<0;1,0>:d   0:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        shl (8|M0)               r12.0<1>:d    r110.0<1;1,0>:d   4:w               {Compacted,I@5}
(W)     mul (1|M0)               acc0.0<1>:ud  r3.0<0;1,0>:ud    0xD4:uw              {I@2}
(W)     mach (1|M0)              r6.0<1>:ud    r3.0<0;1,0>:ud    0xD4:ud              {AccWrEn}
(W)     mul (1|M0)               r7.0<1>:d     r4.0<0;1,0>:d     0xD4:uw             
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r10.0<1>:d    r6.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted,I@2}
(W)     addc (1|M0)              r109.0<1>:ud  r5.0<0;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r111.0<1>:ud  r1.0<0;1,0>:ud    r12.0<1;1,0>:ud  {AccWrEn,Compacted}
(W)     add3 (1|M0)              r106.4<1>:ud  r11.0<0;0>:ud     r10.0<0;0>:ud     r1.3<0>:ud       {I@2}
        add (8|M0)               r112.0<1>:ud  acc0.0<1;1,0>:ud  r1.1<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L920                  L920                
L896:
        mov (8|M0)               r113.0<1>:f   0.0:f                               {Compacted}
        goto (8|M0)                          L920                  L4336                
L920:
        join (8|M0)                          L4336                                
L936:
        shl (8|M0)               r3.0<1>:d     r110.0<1;1,0>:d   1:w               {Compacted}
(W)     mov (1|M0)               r106.5<1>:f   0xF0F0F0F:f                              
        and (8|M0)               r114.0<1>:d   r3.0<1;1,0>:d     24:w               {Compacted,I@1}
(W)     mov (1|M0)               r106.6<1>:d   0:w                              
        mov (8|M0)               r113.0<1>:f   0.0:f                               {Compacted}
(W)     mov (1|M0)               r106.7<1>:d   r109.0<0;1,0>:d                 
        xor (8|M0)               r115.0<1>:d   r114.0<1;1,0>:d   16:w               {Compacted,I@3}
L1016:
        addc (8|M0)              r3.0<1>:ud    r111.0<1;1,0>:ud  0x80:ud              {AccWrEn,Compacted}
(W)     mov (1|M0)               r27.0<2>:d    r106.7<0;1,0>:d                  {I@3}
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r5.0<1>:ud    r111.0<1;1,0>:ud  0x100:ud              {AccWrEn,Compacted}
(W)     mov (1|M0)               r27.1<2>:d    r106.4<0;1,0>:d                 
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r7.0<1>:ud    r111.0<1;1,0>:ud  0x180:ud              {AccWrEn,Compacted}
(W)     mov (2|M0)               r30.0<1>:f    r27.0<1;1,0>:f                   {Compacted,A@3}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$4.src}
        addc (8|M0)              r9.0<1>:ud    r111.0<1;1,0>:ud  0x200:ud              {AccWrEn,Compacted}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r34      r30     null:0  0x0            0x0220D580           {$5} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r11.0<1>:ud   r111.0<1;1,0>:ud  0x280:ud              {AccWrEn,Compacted}
        mov (8|M0)               r44.0<2>:d    r111.0<1;1,0>:d                 
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r13.0<1>:ud   r111.0<1;1,0>:ud  0x300:ud              {AccWrEn,Compacted}
        mov (8|M0)               r44.1<2>:d    r112.0<1;1,0>:d                 
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r15.0<1>:ud   r111.0<1;1,0>:ud  0x380:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r46      r44     null:0  0x0            0x04403580           {A@3,$6} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r17.0<1>:ud   r106.7<0;1,0>:ud  0xD0:ud              {AccWrEn}
        add (8|M0)               r50.1<2>:ud   r4.0<1;1,0>:ud    r112.0<1;1,0>:ud {Compacted}
(W)     mov (1|M0)               r18.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r19.0<1>:ud   r106.7<0;1,0>:ud  0xC0:ud              {AccWrEn}
        mov (8|M0)               r50.0<2>:d    r3.0<1;1,0>:d                   
(W)     mov (1|M0)               r20.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r21.0<1>:ud   r106.7<0;1,0>:ud  0x80:ud              {AccWrEn}
(W)     mov (1|M0)               r52.0<2>:f    r19.0<0;1,0>:f                   {Compacted,I@4}
(W)     mov (1|M0)               r22.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r23.0<2>:f    r21.0<0;1,0>:f                   {Compacted,I@2}
(W)     add (1|M0)               r23.1<2>:ud   r22.0<0;1,0>:ud   r106.4<0;1,0>:ud {I@1}
(W)     addc (1|M0)              r25.0<1>:ud   r106.7<0;1,0>:ud  0x40:ud              {AccWrEn}
(W)     mov (2|M0)               r24.0<1>:f    r23.0<1;1,0>:f                   {Compacted,A@1}
(W)     mov (1|M0)               r28.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r26      r24     null:0  0x0            0x0210C580           {$7} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     addc (1|M0)              r29.0<1>:ud   r106.7<0;1,0>:ud  0xA0:ud              {AccWrEn}
(W)     mov (1|M0)               r39.0<2>:f    r25.0<0;1,0>:f                   {Compacted,I@3}
(W)     mov (1|M0)               r31.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r36.0<2>:f    r29.0<0;1,0>:f                   {Compacted,I@2}
(W)     add (1|M0)               r36.1<2>:ud   r31.0<0;1,0>:ud   r106.4<0;1,0>:ud {I@1}
(W)     add (1|M0)               r39.1<2>:ud   r28.0<0;1,0>:ud   r106.4<0;1,0>:ud
(W)     mov (2|M0)               r37.0<1>:f    r36.0<1;1,0>:f                   {Compacted,A@1}
(W)     mov (2|M0)               r40.0<1>:f    r39.0<1;1,0>:f                   {Compacted,I@1}
(W)     send.ugm (1|M0)          r38      r37     null:0  0x0            0x0210C580           {A@2,$8} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     send.ugm (1|M0)          r42      r40     null:0  0x0            0x0220D580           {A@1,$9} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     add (1|M0)               r52.1<2>:ud   r20.0<0;1,0>:ud   r106.4<0;1,0>:ud
        send.ugm (8|M0)          r54      r50     null:0  0x0            0x04403580           {$10} // wr:2+0, rd:4; load.ugm.d32x4.a64
(W)     send.ugm (1|M0)          r58      r52     null:0  0x0            0x0210B580           {A@1,$11} // wr:1+0, rd:1; load.ugm.d32x4t.a64
        add (8|M0)               r59.1<2>:ud   r6.0<1;1,0>:ud    r112.0<1;1,0>:ud {Compacted}
(W)     mov (1|M0)               r62.0<2>:f    r17.0<0;1,0>:f                   {Compacted}
(W)     add (1|M0)               r62.1<2>:ud   r18.0<0;1,0>:ud   r106.4<0;1,0>:ud
        mov (8|M0)               r59.0<2>:d    r5.0<1;1,0>:d                   
(W)     send.ugm (1|M0)          r70      r62     null:0  0x0            0x04100B80           {A@1,$12} // wr:2+0, rd:1; load.ugm.d16u32.a64
        send.ugm (8|M0)          r66      r59     null:0  0x0            0x04403580           {A@1,$13} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r71.1<2>:ud   r8.0<1;1,0>:ud    r112.0<1;1,0>:ud {Compacted}
        mov (8|M0)               r71.0<2>:d    r7.0<1;1,0>:d                   
        add (8|M0)               r78.1<2>:ud   r10.0<1;1,0>:ud   r112.0<1;1,0>:ud {Compacted}
        send.ugm (8|M0)          r74      r71     null:0  0x0            0x04403580           {A@2,$14} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r78.0<2>:d    r9.0<1;1,0>:d                   
        add (8|M0)               r86.1<2>:ud   r12.0<1;1,0>:ud   r112.0<1;1,0>:ud {Compacted}
        send.ugm (8|M0)          r82      r78     null:0  0x0            0x04403580           {A@2,$15} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r86.0<2>:d    r11.0<1;1,0>:d                  
        add (8|M0)               r94.1<2>:ud   r14.0<1;1,0>:ud   r112.0<1;1,0>:ud {Compacted}
        send.ugm (8|M0)          r90      r86     null:0  0x0            0x04403580           {A@2,$0} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r94.0<2>:d    r13.0<1;1,0>:d                  
        add (8|M0)               r102.1<2>:ud  r16.0<1;1,0>:ud   r112.0<1;1,0>:ud {Compacted}
        send.ugm (8|M0)          r98      r94     null:0  0x0            0x04403580           {A@2,$1} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r102.0<2>:d   r15.0<1;1,0>:d                  
        shr (8|M0)               r18.0<1>:ud   r34.0<1;1,0>:ud   4:w               {$5.dst}
        send.ugm (8|M0)          r6       r102    null:0  0x0            0x04403580           {A@2,$2} // wr:2+0, rd:4; load.ugm.d32x4.a64
        shr (8|M0)               r23.0<1>:ud   r35.0<1;1,0>:ud   4:w              
(W)     add (1|M0)               r106.6<1>:d   r106.6<0;1,0>:d   1:w              
(W)     addc (1|M0)              r116.0<1>:ud  r106.7<0;1,0>:ud  0xD4:ud              {AccWrEn}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r106.6<0;1,0>:ud  r106.3<0;1,0>:ud {I@2}
        shl (8|M0)               r12.0<1>:d    r26.0<1;1,0>:d    4:w               {Compacted,$7.dst}
        shl (8|M0)               r13.0<1>:d    r26.0<1;1,0>:d    2:w               {Compacted}
        and (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    808464432:d               {I@2}
        and (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    808464432:d               {I@2}
        bfn.0xF8 (8|M0)          r14.0<1>:ud   r34.0<1;0>:ud     r106.5<0;0>:ud    r12.0<1>:ud      {I@2} // s0&s1|s2
        and (8|M0)               r20.0<1>:d    r26.0<1;1,0>:d    808464432:d              
        shr (8|M0)               r21.0<1>:ud   r26.0<1;1,0>:ud   2:w              
        bfn.0xF8 (8|M0)          r15.0<1>:ud   r35.0<1;0>:ud     r106.5<0;0>:ud    r13.0<1>:ud      {I@4} // s0&s1|s2
        add (8|M0)               acc2.0<1>:d   r14.0<1;1,0>:d    1616928864:d               {I@4}
        bfn.0xF8 (8|M0)          r20.0<1>:ud   r18.0<1;0>:ud     r106.5<0;0>:ud    r20.0<1>:ud      {I@4} // s0&s1|s2
        and (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    808464432:d               {I@4}
        add (8|M0)               r24.0<1>:d    r15.0<1;1,0>:d    1616928864:d               {I@4}
        shl (8|M0)               r28.0<1>:d    r38.0<1;1,0>:d    4:w               {Compacted,$8.dst}
        xor (8|M0)               r25.0<1>:d    acc2.0<1;1,0>:d   -2139062144:d              
        shl (8|M0)               r32.0<1>:d    r38.0<1;1,0>:d    2:w               {Compacted}
        add (8|M0)               acc2.0<1>:d   r20.0<1;1,0>:d    1616928864:d               {I@6}
        bfn.0xF8 (8|M0)          r21.0<1>:ud   r23.0<1;0>:ud     r106.5<0;0>:ud    r21.0<1>:ud      {I@6} // s0&s1|s2
        xor (8|M0)               r29.0<1>:d    r24.0<1;1,0>:d    -2139062144:d               {I@6}
        and (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    808464432:d               {I@6}
        mov (8|M0)               r30.0<4>:ub   r25.3<4;1,0>:ub                  {I@6}
        mov (8|M0)               r35.0<4>:ub   r25.2<4;1,0>:ub                 
        and (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    808464432:d               {I@7}
        xor (8|M0)               r33.0<1>:d    acc2.0<1;1,0>:d   -2139062144:d              
        add (8|M0)               acc2.0<1>:d   r21.0<1;1,0>:d    1616928864:d               {I@7}
        mov (8|M0)               r36.0<4>:ub   r29.3<4;1,0>:ub                  {I@7}
        sync.nop                             null                             {Compacted,$9.dst}
        bfn.0xF8 (8|M0)          r37.0<1>:ud   r42.0<1;0>:ud     r106.5<0;0>:ud    r28.0<1>:ud      {I@7} // s0&s1|s2
        mov (8|M0)               r34.0<1>:f    r30.0<4;1,0>:b                   {I@7}
        and (8|M0)               r64.0<1>:d    r38.0<1;1,0>:d    808464432:d              
        shr (8|M0)               r65.0<1>:ud   r38.0<1;1,0>:ud   2:w              
        shr (8|M0)               r63.0<1>:ud   r42.0<1;1,0>:ud   4:w               {$12.src}
        mov (8|M0)               r51.0<4>:ub   r25.1<4;1,0>:ub                  {$10.src}
        mov (8|M0)               r60.0<4>:ub   r29.2<4;1,0>:ub                  {$13.src}
        mov (8|M0)               r50.0<1>:f    r35.0<4;1,0>:b                   {I@7}
        bfn.0xF8 (8|M0)          r62.0<1>:ud   r43.0<1;0>:ud     r106.5<0;0>:ud    r32.0<1>:ud      {I@7} // s0&s1|s2
        mov (8|M0)               r61.0<4>:ub   r33.3<4;1,0>:ub                  {I@7}
        xor (8|M0)               r39.0<1>:d    acc2.0<1;1,0>:d   -2139062144:d              
        mov (8|M0)               r59.0<1>:f    r36.0<4;1,0>:b                   {I@7}
        add (8|M0)               acc2.0<1>:d   r37.0<1;1,0>:d    1616928864:d               {I@7}
        sync.nop                             null                             {Compacted,$6.dst}
        mul (8|M0)               r34.0<1>:f    r49.0<1;1,0>:f    r34.0<1;1,0>:f   {Compacted,F@3}
        shr (8|M0)               r3.0<1>:ud    r43.0<1;1,0>:ud   4:w              
        sync.nop                             null                             {Compacted,$14.src}
        shr (8|M0)               r72.0<1>:ud   r58.0<0;1,0>:ud   r114.0<1;1,0>:d  {$11.dst}
        mov (8|M0)               r95.0<4>:ub   r29.1<4;1,0>:ub                  {$1.src}
        mov (8|M0)               r103.0<4>:ub  r33.2<4;1,0>:ub                  {$2.src}
        and (8|M0)               r65.0<1>:d    r65.0<1;1,0>:d    808464432:d              
        bfn.0xF8 (8|M0)          r64.0<1>:ud   r63.0<1;0>:ud     r106.5<0;0>:ud    r64.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r80.0<1>:f    r51.0<4;1,0>:b                  
        mov (8|M0)               r94.0<1>:f    r60.0<4;1,0>:b                   {I@7}
        add (8|M0)               r4.0<1>:d     r62.0<1;1,0>:d    1616928864:d               {I@7}
        mov (8|M0)               r102.0<1>:f   r61.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r104.0<4>:ub  r39.3<4;1,0>:ub                  {I@7}
        sync.nop                             null                             {Compacted,$10.dst}
        mul (8|M0)               r59.0<1>:f    r57.0<1;1,0>:f    r59.0<1;1,0>:f   {Compacted,F@5}
        xor (8|M0)               r5.0<1>:d     acc2.0<1;1,0>:d   -2139062144:d              
        mad (8|M0)               r73.0<1>:f    r34.0<1;0>:f      r48.0<1;0>:f      r50.0<1>:f       {Compacted,F@5}
        shr (8|M0)               r10.0<1>:ud   r58.0<0;1,0>:ud   r115.0<1;1,0>:d 
        mov (8|M0)               r17.0<1>:f    r25.0<4;1,0>:b                  
(W)     mov (1|M0)               r12.0<1>:f    r70.0<0;1,0>:hf                  {$12.dst}
        mov (8|M0)               r27.0<4>:ub   r33.1<4;1,0>:ub                 
        mov (8|M0)               r30.0<4>:ub   r39.2<4;1,0>:ub                 
        mov (8|M0)               r11.0<1>:f    r72.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r24.0<1>:f    r95.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r26.0<1>:f    r103.0<4;1,0>:b                  {I@7}
        bfn.0xF8 (8|M0)          r65.0<1>:ud   r3.0<1;0>:ud      r106.5<0;0>:ud    r65.0<1>:ud      {I@7} // s0&s1|s2
        add (8|M0)               acc2.0<1>:d   r64.0<1;1,0>:d    1616928864:d               {I@7}
        xor (8|M0)               r31.0<1>:d    r4.0<1;1,0>:d     -2139062144:d               {I@7}
        sync.nop                             null                             {Compacted,$13.dst}
        mul (8|M0)               r102.0<1>:f   r69.0<1;1,0>:f    r102.0<1;1,0>:f  {Compacted,F@7}
        mov (8|M0)               r28.0<1>:f    r104.0<4;1,0>:b                  {I@7}
        mad (8|M0)               r18.0<1>:f    r59.0<1;0>:f      r56.0<1;0>:f      r94.0<1>:f       {Compacted,F@7}
        mov (8|M0)               r32.0<4>:ub   r5.3<4;1,0>:ub                   {I@7}
        mad (8|M0)               r16.0<1>:f    r73.0<1;0>:f      r47.0<1;0>:f      r80.0<1>:f       {Compacted,F@7}
        mov (8|M0)               r44.0<1>:f    r29.0<4;1,0>:b                  
        mov (8|M0)               r51.0<4>:ub   r39.1<4;1,0>:ub                 
        shr (8|M0)               r34.0<1>:ud   r58.1<0;1,0>:ud   r114.0<1;1,0>:d 
        mov (8|M0)               r35.0<1>:f    r10.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r48.0<1>:f    r27.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r50.0<1>:f    r30.0<4;1,0>:b                   {I@7}
        mul (8|M0)               r38.0<1>:f    r12.0<0;1,0>:f    r11.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r65.0<1>:d    r65.0<1;1,0>:d    1616928864:d               {I@6}
        xor (8|M0)               r52.0<1>:d    acc2.0<1;1,0>:d   -2139062144:d              
        mov (8|M0)               r60.0<4>:ub   r31.3<4;1,0>:ub                  {I@6}
        mad (8|M0)               acc2.0<1>:f   r102.0<1;0>:f     r68.0<1;0>:f      r26.0<1>:f       {Compacted,A@2}
        sync.nop                             null                             {Compacted,$14.dst}
        mul (8|M0)               acc3.0<1>:f   r77.0<1;1,0>:f    r28.0<1;1,0>:f   {Compacted,F@7}
        mov (8|M0)               r59.0<4>:ub   r5.2<4;1,0>:ub                   {F@7}
        mad (8|M0)               r41.0<1>:f    r18.0<1;0>:f      r55.0<1;0>:f      r24.0<1>:f       {Compacted}
        mov (8|M0)               r53.0<1>:f    r32.0<4;1,0>:b                  
        mad (8|M0)               r40.0<1>:f    r16.0<1;0>:f      r46.0<1;0>:f      r17.0<1>:f       {Compacted,F@7}
        shr (8|M0)               r61.0<1>:ud   r58.1<0;1,0>:ud   r115.0<1;1,0>:d 
        mov (8|M0)               r95.0<4>:ub   r5.1<4;1,0>:ub                  
        mov (8|M0)               r97.0<4>:ub   r31.2<4;1,0>:ub                 
        mov (8|M0)               r80.0<1>:f    r33.0<4;1,0>:b                  
        mov (8|M0)               r88.0<1>:f    r51.0<4;1,0>:b                  
        mov (8|M0)               r62.0<1>:f    r34.0<4;1,0>:b                  
        mul (8|M0)               r63.0<1>:f    r12.0<0;1,0>:f    r35.0<1;1,0>:f   {Compacted}
        xor (8|M0)               r89.0<1>:d    r65.0<1;1,0>:d    -2139062144:d              
        mov (8|M0)               r96.0<1>:f    r60.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r102.0<4>:ub  r52.3<4;1,0>:ub                  {F@7}
        mad (8|M0)               r73.0<1>:f    acc2.0<1;0>:f     r67.0<1;0>:f      r48.0<1>:f      
        mad (8|M0)               r81.0<1>:f    acc3.0<1;0>:f     r76.0<1;0>:f      r50.0<1>:f      
        mov (8|M0)               r94.0<1>:f    r59.0<4;1,0>:b                   {I@6}
        mad (8|M0)               r72.0<1>:f    r41.0<1;0>:f      r54.0<1;0>:f      r44.0<1>:f       {Compacted,F@7}
        sync.nop                             null                             {Compacted,$15.dst}
        mul (8|M0)               r53.0<1>:f    r85.0<1;1,0>:f    r53.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               r70.0<1>:f    r113.0<1;0>:f     r40.0<1;0>:f      r38.0<1>:f       {Compacted,F@7}
        mov (8|M0)               r23.0<4>:ub   r31.1<4;1,0>:ub                 
        mov (8|M0)               r25.0<4>:ub   r52.2<4;1,0>:ub                 
        mov (8|M0)               r16.0<1>:f    r39.0<4;1,0>:b                  
        shr (8|M0)               r17.0<1>:ud   r58.2<0;1,0>:ud   r114.0<1;1,0>:d 
        mov (8|M0)               r103.0<1>:f   r61.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r21.0<1>:f    r95.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r22.0<1>:f    r97.0<4;1,0>:b                   {I@6}
        mul (8|M0)               r3.0<1>:f     r12.0<0;1,0>:f    r62.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r26.0<4>:ub   r89.3<4;1,0>:ub                  {I@5}
        mul (8|M0)               r96.0<1>:f    r93.0<1;1,0>:f    r96.0<1;1,0>:f   {Compacted,$0.dst}
        mov (8|M0)               r24.0<1>:f    r102.0<4;1,0>:b                  {I@5}
        mad (8|M0)               r13.0<1>:f    r73.0<1;0>:f      r66.0<1;0>:f      r80.0<1>:f       {Compacted}
        mad (8|M0)               r14.0<1>:f    r81.0<1;0>:f      r75.0<1;0>:f      r88.0<1>:f       {Compacted}
        mad (8|M0)               r20.0<1>:f    r53.0<1;0>:f      r84.0<1;0>:f      r94.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r10.0<1>:f    r70.0<1;0>:f      r72.0<1;0>:f      r63.0<1>:f       {Compacted,F@7}
        mov (8|M0)               r37.0<1>:f    r5.0<4;1,0>:b                   
        mov (8|M0)               r43.0<4>:ub   r52.1<4;1,0>:ub                 
        shr (8|M0)               r34.0<1>:ud   r58.2<0;1,0>:ud   r115.0<1;1,0>:d 
        mov (8|M0)               r45.0<4>:ub   r89.2<4;1,0>:ub                 
        mov (8|M0)               r40.0<1>:f    r23.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r42.0<1>:f    r25.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r35.0<1>:f    r17.0<4;1,0>:b                   {I@5}
        mul (8|M0)               r27.0<1>:f    r12.0<0;1,0>:f    r103.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r44.0<1>:f    r26.0<4;1,0>:b                   {I@4}
        mad (8|M0)               acc2.0<1>:f   r96.0<1;0>:f      r92.0<1;0>:f      r22.0<1>:f       {Compacted}
        mul (8|M0)               acc3.0<1>:f   r101.0<1;1,0>:f   r24.0<1;1,0>:f   {Compacted,$1.dst}
        mad (8|M0)               r33.0<1>:f    r14.0<1;0>:f      r74.0<1;0>:f      r16.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r36.0<1>:f    r20.0<1;0>:f      r83.0<1;0>:f      r21.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r32.0<1>:f    r10.0<1;0>:f      r13.0<1;0>:f      r3.0<1>:f        {Compacted,F@7}
        shr (8|M0)               r47.0<1>:ud   r58.3<0;1,0>:ud   r114.0<1;1,0>:d 
        mov (8|M0)               r60.0<1>:f    r31.0<4;1,0>:b                  
        mov (8|M0)               r75.0<4>:ub   r89.1<4;1,0>:ub                 
        mov (8|M0)               r68.0<1>:f    r43.0<4;1,0>:b                   {I@5}
        mov (8|M0)               r48.0<1>:f    r34.0<4;1,0>:b                   {I@4}
        mul (8|M0)               r50.0<1>:f    r12.0<0;1,0>:f    r35.0<1;1,0>:f   {Compacted,F@7}
        sync.nop                             null                             {Compacted,$2.dst}
        mul (8|M0)               r44.0<1>:f    r9.0<1;1,0>:f     r44.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               r54.0<1>:f    acc2.0<1;0>:f     r91.0<1;0>:f      r40.0<1>:f      
        mad (8|M0)               r61.0<1>:f    acc3.0<1;0>:f     r100.0<1;0>:f     r42.0<1>:f      
        mov (8|M0)               r74.0<1>:f    r45.0<4;1,0>:b                   {I@3}
        mad (8|M0)               r53.0<1>:f    r36.0<1;0>:f      r82.0<1;0>:f      r37.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r46.0<1>:f    r32.0<1;0>:f      r33.0<1;0>:f      r27.0<1>:f       {Compacted,F@7}
        shr (8|M0)               r76.0<1>:ud   r58.3<0;1,0>:ud   r115.0<1;1,0>:d 
        mov (8|M0)               r84.0<1>:f    r52.0<4;1,0>:b                  
        mov (8|M0)               r77.0<1>:f    r47.0<4;1,0>:b                   {I@3}
        mov (8|M0)               r88.0<1>:f    r75.0<4;1,0>:b                   {I@2}
        mul (8|M0)               r78.0<1>:f    r12.0<0;1,0>:f    r48.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               r81.0<1>:f    r54.0<1;0>:f      r90.0<1;0>:f      r60.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   r61.0<1;0>:f      r99.0<1;0>:f      r68.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r85.0<1>:f    r44.0<1;0>:f      r8.0<1;0>:f       r74.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   r46.0<1;0>:f      r53.0<1;0>:f      r50.0<1>:f       {Compacted,F@7}
        mov (8|M0)               r104.0<1>:f   r89.0<4;1,0>:b                  
        mul (8|M0)               r91.0<1>:f    r12.0<0;1,0>:f    r77.0<1;1,0>:f   {Compacted,F@7}
        mov (8|M0)               r90.0<1>:f    r76.0<4;1,0>:b                   {I@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r98.0<1;0>:f      r84.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r81.0<1;0>:f      r78.0<1>:f       {F@7}
        mad (8|M0)               r98.0<1>:f    r85.0<1;0>:f      r7.0<1;0>:f       r88.0<1>:f       {Compacted,F@7}
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        mul (8|M0)               r3.0<1>:f     r12.0<0;1,0>:f    r90.0<1;1,0>:f   {Compacted,F@4}
        mad (8|M0)               r10.0<1>:f    acc3.0<1;0>:f     acc2.0<1;0>:f     r91.0<1>:f      
        addc (8|M0)              r117.0<1>:ud  r111.0<1;1,0>:ud  0x400:ud              {AccWrEn,Compacted}
        mad (8|M0)               acc2.0<1>:f   r98.0<1;0>:f      r6.0<1;0>:f       r104.0<1>:f      {Compacted,F@3}
(W)     add (1|M0)               r106.4<1>:ud  r13.0<0;1,0>:ud   r106.4<0;1,0>:ud {I@2}
        add (8|M0)               r112.0<1>:ud  acc0.0<1;1,0>:ud  r112.0<1;1,0>:ud
        mad (8|M0)               r113.0<1>:f   r10.0<1;0>:f      acc2.0<1;0>:f     r3.0<1>:f        {Compacted,F@2}
(~f1.0) goto (8|M0)                          L4336                  L4336                
L4296:
        mov (8|M0)               r111.0<1>:f   r117.0<1;1,0>:f                  {Compacted,I@4}
(W)     mov (1|M0)               r106.7<1>:d   r116.0<0;1,0>:d                 
(W)     jmpi                                 L1016                                
L4336:
        join (8|M0)                          L4352
L4352:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@2}
        mov (8|M0)               r3.0<1>:ud    r113.0<1;1,0>:ud
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r6.1<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r118.0<1>:f   r6.0<0;1,0>:f     r6.1<0;1,0>:f    {Compacted,F@1}
L4480:
(W)     addc (1|M0)              r3.0<1>:ud    r106.1<0;1,0>:ud  r1.4<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r6.1<2>:ud    r4.0<0;0>:ud      r106.2<0;0>:ud    r1.5<0>:ud       {A@1}
(W)     send.ugm (1|M0)          null     r6      r118:1  0x0            0x02008584           {A@1,$3} // wr:1+1, rd:0; store.ugm.d32x1t.a64
// best = max(best, key << 32 | ~row), the order of dense_q6k_head. A row the screen skipped posts nothing.
(W)     not (1|M0)               r10.0<1>:ud   r106.0<0;1,0>:ud
(W)     or (1|M0)                r10.1<1>:ud   r118.0<0;1,0>:ud  0x80000000:ud
(W)     cmp (1|M0)    (lt)f0.0   null<1>:d     r118.0<0;1,0>:d   0:w
(W)     cmp (1|M0)    (le)f0.1   null<1>:f     r118.0<0;1,0>:f   0x7F7FFFFF:f
(W)     mov (2|M0)               r8.0<1>:ud    r2.6<1;1,0>:ud
(W&f0.0) mov (1|M0)              r10.1<1>:d    -r118.0<0;1,0>:d                        {I@3}
(W&~f0.1) mov (1|M0)             r10.1<1>:ud   0xFFFFFFFF:ud                           {F@1}
        send.ugm (1|M0)          null     r8      r10:2   0x0            0x04000791           {A@1,$4} // atomic_umax.ugm.d64.a64
(W)     cmp (8|M0)    (ne)f0.1   null<1>:ud    r120.0<0;1,0>:ud  0x0:ud            {A@1}
(f0.1)  goto.b (8|M0)                        L4544                  L640
L4544:
        join (8|M0)                          L4552
L4552:
        join (8|M0)                          L4560
L4560:
(W)     mov (8|M0)               r127.0<1>:f   r105.0<1;1,0>:f                  {A@1}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L4584:
(W)     mov (16|M0)              null<1>:ud    0x216E121B:ud                             
(W)     mov (16|M0)              null<1>:ud    0x9EFF75FD:ud                             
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
