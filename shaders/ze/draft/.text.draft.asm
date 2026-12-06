// draft: glue between the trunk and the draft block (port of shaders/qwen35_draft.comp; source shaders/ze/draft.cl). SIMD16 logical subgroup (two native SIMD8 halves),
// workgroup of 128, one kernel for four passes selected by `mode` (0 join, 1 store, 2 keep, 3 decide); the compiler lays them out as a chain of mode compares and branches.
// Arguments (cross-thread payload from r4: twelve 64-bit addresses as dword pairs, in the kernel signature order ids, payload, scales, joined, token_weight, state_weight, carry, rows, result, commit, step, catch_up; then the dwords width, n, extra, flags, mode = r8.0).
// Register map: r46.0..r46.3 the step {position, tokens, epsilon, rope_base} read at entry, r50 lane id, r52 channel / row index, r45.x address copies.
// Prologue: read the per-thread payload and cross-thread constants, load the step quad, then branch on `mode`.

L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x80:ud              {I@2}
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
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x024844FD           {A@1,$2} // wr:1h+0, rd:4; oword aligned block read x8
(W)     mov (8|M0)               r44.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($0,$2)                
(W)     mov (2|M0)               r2.0<1>:f     r7.0<1;1,0>:f                    {Compacted,A@1}
(W)     mov (1|M0)               r45.3<1>:d    r7.0<0;1,0>:d                   
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r46      r2      null:0  0x0            0x0210A580           {$3} // wr:1+0, rd:1; load.ugm.d32x3t.a64
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r8.0<0;1,0>:d     1:w              
        sync.nop                             null                             {Compacted,$1.dst}
(W)     addc (1|M0)              r3.0<1>:ud    r45.3<0;1,0>:ud   0x8:ud              {AccWrEn,I@2}
(W)     mov (1|M0)               r45.4<1>:d    r7.1<0;1,0>:d                   
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r45.2<1>:d    r44.1<0;1,0>:d                  
        mov (16|M0)              r50.0<1>:d    r1.0<1;1,0>:uw                  
(W)     mov (1|M0)               r48.0<2>:f    r3.0<0;1,0>:f                    {Compacted,I@5}
(W)     add (1|M0)               r48.1<2>:ud   r9.0<0;1,0>:ud    r45.4<0;1,0>:ud  {I@3}
(f0.1)  goto (16|M0)                         L1152                  L1152                
// mode 1 (store) / mode 2 (keep) tests.
L496:
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r8.0<0;1,0>:d     1:w               {Compacted}
(f0.0)  goto (16|M0)                         L960                  L960                
L520:
(W)     cmp (16|M0)   (eq)f1.1   null<1>:d     r8.0<0;1,0>:d     2:w              
(~f1.1) goto (16|M0)                         L960                  L1200                
// mode 2 keep: i = global id; if (i < width && tokens != 0) carry[i] = rows[(tokens - 1) * width + i]  (one load, one store per lane).
L552:
        sync.nop                             null                             {Compacted,$3.src}
(W)     shl (1|M0)               r2.0<1>:d     r45.2<0;1,0>:d    7:w               {Compacted,I@7}
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r46.1<0;1,0>:d    0:w               {Compacted,$3.dst}
        add3 (16|M0)             r52.0<1>:d    r2.0<0;0>:d       r50.0<1;0>:d      r4.0<0>:d        {I@2}
(~f0.0) cmp (16|M0)   (ge)f0.0   null<1>:d     r52.0<1;1,0>:ud   r7.4<0;1,0>:ud   {I@1}
(f0.0)  goto (16|M0)                         L960                  L8256                
L624:
(W)     add (1|M0)               r2.0<1>:d     r46.1<0;1,0>:d    -1:w               {Compacted}
        shl (16|M0)              r26.0<1>:d    r52.0<1;1,0>:d    2:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r7.8<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r7.4<0;1,0>:d    {Compacted,F@1}
        add (16|M0)              r12.0<1>:d    r3.0<0;1,0>:d     r52.0<1;1,0>:d   {Compacted,I@1}
        shl (16|M0)              r10.0<1>:d    r12.0<1;1,0>:d    2:w               {Compacted,I@1}
        addc (8|M0)              r14.0<1>:ud   r10.0<1;1,0>:ud   r6.2<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r12.0<1>:ud   r12.0<1;1,0>:ud   30:w              
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r15.0<1>:ud   r11.0<1;1,0>:ud   r6.2<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r17.1<2>:ud   r16.0<1;0>:ud     r12.0<1;0>:ud     r6.3<0>:ud       {I@2}
        mov (8|M8)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r17.0<2>:d    r14.0<1;1,0>:d                  
        add3 (8|M8)              r19.1<2>:ud   r22.0<1;0>:ud     r13.0<1;0>:ud     r6.3<0>:ud       {I@2}
        mov (8|M8)               r19.0<2>:d    r15.0<1;1,0>:d                  
        addc (8|M0)              r28.0<1>:ud   r26.0<1;1,0>:ud   r6.0<0;1,0>:ud   {AccWrEn,Compacted}
        send.ugm (16|M0)         r24      r17     null:0  0x0            0x08200580           {A@2,$4} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r30.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r29.0<1>:ud   r27.0<1;1,0>:ud   r6.0<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r2.0<1>:ud    r52.0<1;1,0>:ud   30:w              
        mov (8|M8)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r31.1<2>:ud   r30.0<1;0>:ud     r2.0<1;0>:ud      r6.1<0>:ud       {I@2}
        add3 (8|M8)              r33.1<2>:ud   r10.0<1;0>:ud     r3.0<1;0>:ud      r6.1<0>:ud       {I@2}
        mov (8|M0)               r31.0<2>:d    r28.0<1;1,0>:d                  
        mov (8|M8)               r33.0<2>:d    r29.0<1;1,0>:d                  
        send.ugm (16|M0)         null     r31     r24:2   0x0            0x08000584           {A@1,$4} // wr:4+2, rd:0; store.ugm.d32.a64
        goto (16|M0)                         L960                  L8256                
L960:
        join (16|M0)                         L1152                                
L976:
        cmp (16|M0)   (eq)f1.0   null<1>:w     r1.0<1;1,0>:w     0:w              
(~f1.0) goto (16|M0)                         L1152                  L8256                
// mode 1 store: lane 0 loads result[0] and stores it to ids[3 + extra].
L1008:
(W)     mov (2|M0)               r2.0<1>:ud    r6.4<1;1,0>:ud                   {$3.src}
(W)     add (1|M0)               r3.0<1>:d     r7.6<0;1,0>:d     3:w               {Compacted}
(W)     send.ugm (1|M0)          r10      r2      null:0  0x0            0x02108580           {A@2,$5} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     shl (1|M0)               r3.1<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shr (1|M0)               r4.3<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r9.0<1>:ud    r3.1<0;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r12.1<2>:ud   r11.0<0;0>:ud     r4.3<0;0>:ud      r4.5<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r12     r10:1   0x0            0x02008584           {A@1,$5} // wr:1+1, rd:0; store.ugm.d32x1t.a64
        goto (16|M0)                         L1152                  L8256                
L1152:
        join (16|M0)                         L1200                                
L1168:
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r8.0<0;1,0>:d     0:w              
(f0.1)  goto (16|M0)                         L1200                  L2520                
L1200:
        join (16|M0)                         L2520                                
// mode 3 decide (lane 0 only): good = 0; while (good + 1 < tokens && ids[4 + good + 1] == result[good]) ++good;
L1216:
        cmp (16|M0)   (eq)f0.0   null<1>:w     r1.0<1;1,0>:w     0:w              
(~f0.0) goto (16|M0)                         L2520                  L8256                
L1248:
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r46.1<0;1,0>:ud   0x1:uw              {$3.dst}
(f1.1)  goto (16|M0)                         L1328                  L1328                
L1280:
(W)     mov (1|M0)               r60.4<1>:d    0:w                              
(W)     mov (1|M0)               r45.1<1>:d    1:w                              
        goto (16|M0)                         L1328                  L1976                
L1328:
        join (16|M0)                         L1976                                
L1344:
(W)     mov (1|M0)               r45.5<1>:d    r4.4<0;1,0>:d                   
(W)     mov (1|M0)               r45.6<1>:d    r4.5<0;1,0>:d                   
(W)     mov (1|M0)               r45.7<1>:d    r6.4<0;1,0>:d                   
(W)     mov (1|M0)               r46.3<1>:d    r6.5<0;1,0>:d                   
(W)     mov (1|M0)               r61.4<1>:d    1:w                              
(W)     mov (1|M0)               r61.5<1>:d    0:w                              
// Loop: compare the next proposal ids[5 + good] with the checked token result[good] (two scalar loads).
L1440:
(W)     add (1|M0)               r2.0<1>:d     r61.5<0;1,0>:d    5:w               {Compacted,I@1}
(W)     shl (1|M0)               r3.1<1>:d     r61.5<0;1,0>:d    2:w              
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r8.4<1>:ud    r61.5<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r3.0<1>:ud    r2.1<0;1,0>:ud    r45.5<0;1,0>:ud  {AccWrEn,I@2}
(W)     shr (1|M0)               r4.3<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$5.src}
(W)     addc (1|M0)              r9.0<1>:ud    r3.1<0;1,0>:ud    r45.7<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r12.0<2>:f    r3.0<0;1,0>:f                    {Compacted,I@4}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r4.3<0;0>:ud      r45.6<0>:ud      {I@3}
(W)     mov (1|M0)               r14.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r14.1<2>:ud   r11.0<0;0>:ud     r8.4<0;0>:ud      r46.3<0>:ud      {I@2}
(W)     send.ugm (1|M0)          r13      r12     null:0  0x0            0x02108580           {A@2,$6} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     send.ugm (1|M0)          r15      r14     null:0  0x0            0x02108580           {A@1,$7} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mov (2|M0)               r60.4<1>:f    r61.4<1;1,0>:f                  
        sync.nop                             null                             {Compacted,$7.dst}
(W)     cmp (16|M0)   (eq)f1.0   null<1>:d     r13.0<0;1,0>:d    r15.0<0;1,0>:d   {$6.dst}
(f1.0)  goto (16|M0)                         L1736                  L1736                
L1688:
(W)     mov (1|M0)               r46.4<1>:d    r60.5<0;1,0>:d                   {F@1}
(W)     mov (1|M0)               r46.5<1>:d    r60.4<0;1,0>:d                  
        goto (16|M0)                         L1736                  L1928                
L1736:
        join (16|M0)                         L1928                                
L1752:
(W)     add (1|M0)               r60.4<1>:d    r61.4<0;1,0>:d    1:w              
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r60.4<0;1,0>:ud   r46.1<0;1,0>:ud  {I@1}
(f1.0)  goto (16|M0)                         L1864                  L1864                
L1800:
(W)     add (1|M0)               r60.4<1>:d    r46.1<0;1,0>:d    -1:w              
(W)     mov (1|M0)               r46.5<1>:d    r46.1<0;1,0>:d                  
(W)     mov (1|M0)               r46.4<1>:f    r60.4<0;1,0>:f                   {I@2}
        goto (16|M0)                         L1864                  L1928                
L1864:
        join (16|M0)                         L1928                                
L1880:
(W)     mov (1|M0)               r61.5<1>:d    r61.4<0;1,0>:d                  
(W)     mov (1|M0)               r61.4<1>:f    r60.4<0;1,0>:f                   {I@1}
(W)     jmpi                                 L1440                                
L1928:
        join (16|M0)                         L1976                                
L1944:
(W)     mov (1|M0)               r60.4<1>:f    r46.4<0;1,0>:f                   {F@2}
(W)     mov (1|M0)               r45.1<1>:d    r46.5<0;1,0>:d                  
L1976:
        join (16|M0)                         L2520                                
// Store commit = {position, good + 1, epsilon, rope_base} and catch_up = {position + 1, good, epsilon, rope_base} (four dwords each, scalar sends).
L1992:
(W)     mov (1|M0)               r45.0<1>:f    r46.0<0;1,0>:f                   {Compacted}
(W)     mov (2|M0)               r2.0<1>:ud    r6.6<1;1,0>:ud                  
(W)     mov (2|M0)               r3.0<1>:f     r45.0<1;1,0>:f                   {Compacted,A@1}
(W)     addc (1|M0)              r9.0<1>:ud    r45.3<0;1,0>:ud   0xC:ud              {AccWrEn}
(W)     send.ugm (1|M0)          null     r2      r3:1    0x0            0x02009584           {A@1,$8} // wr:1+1, rd:0; store.ugm.d32x2t.a64
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$5.src}
(W)     addc (1|M0)              r11.0<1>:ud   r6.6<0;1,0>:ud    0x8:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,$8.src}
(W)     mov (1|M0)               r2.0<2>:f     r9.0<0;1,0>:f                    {Compacted,I@3}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r14.0<2>:f    r11.0<0;1,0>:f                   {Compacted,I@2}
(W)     add (1|M0)               r14.1<2>:ud   r12.0<0;1,0>:ud   r6.7<0;1,0>:ud   {I@1}
(W)     add (1|M0)               r2.1<2>:ud    r10.0<0;1,0>:ud   r45.4<0;1,0>:ud 
(W)     addc (1|M0)              r13.0<1>:ud   r6.6<0;1,0>:ud    0xC:ud              {AccWrEn}
(W)     add (1|M0)               r8.4<1>:d     r46.0<0;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               r8.5<1>:d     r60.4<0;1,0>:d                  
(W)     mov (1|M0)               r15.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (2|M0)               r3.0<1>:ud    r7.2<1;1,0>:ud                  
(W)     mov (1|M0)               r18.0<2>:f    r13.0<0;1,0>:f                   {Compacted,I@5}
(W)     mov (2|M0)               r11.0<1>:d    r8.4<1;1,0>:d                    {A@2}
(W)     add (1|M0)               r18.1<2>:ud   r15.0<0;1,0>:ud   r6.7<0;1,0>:ud   {I@3}
(W)     send.ugm (1|M0)          r16      r48     null:0  0x0            0x02108580           {$9} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     send.ugm (1|M0)          null     r14     r16:1   0x0            0x02008584           {$9} // wr:1+1, rd:0; store.ugm.d32x1t.a64
(W)     addc (1|M0)              r14.0<1>:ud   r7.2<0;1,0>:ud    0x8:ud              {AccWrEn,$9.src}
(W)     mov (1|M0)               r16.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r20.0<2>:f    r14.0<0;1,0>:f                   {Compacted,I@2}
(W)     add (1|M0)               r20.1<2>:ud   r16.0<0;1,0>:ud   r7.3<0;1,0>:ud   {I@1}
(W)     addc (1|M0)              r9.0<1>:ud    r7.2<0;1,0>:ud    0xC:ud              {AccWrEn}
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,F@2}
(W)     mov (1|M0)               r22.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r22.1<2>:ud   r13.0<0;1,0>:ud   r7.3<0;1,0>:ud   {I@1}
(W)     send.ugm (1|M0)          r12      r2      null:0  0x0            0x02108580           {$10} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     send.ugm (1|M0)          null     r18     r12:1   0x0            0x02008584           {$10} // wr:1+1, rd:0; store.ugm.d32x1t.a64
(W)     send.ugm (1|M0)          null     r3      r11:1   0x0            0x02009584           {$11} // wr:1+1, rd:0; store.ugm.d32x2t.a64
(W)     send.ugm (1|M0)          r10      r48     null:0  0x0            0x02108580           {$12} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        sync.nop                             null                             {Compacted,F@2}
(W)     send.ugm (1|M0)          null     r20     r10:1   0x0            0x02008584           {$12} // wr:1+1, rd:0; store.ugm.d32x1t.a64
        sync.nop                             null                             {Compacted,$4.src}
(W)     send.ugm (1|M0)          r24      r2      null:0  0x0            0x02108580           {$13} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     send.ugm (1|M0)          null     r22     r24:1   0x0            0x02008584           {A@1,$13} // wr:1+1, rd:0; store.ugm.d32x1t.a64
        goto (16|M0)                         L2520                  L8256                
L2520:
        join (16|M0)                         L8256                                
// mode 0 join: row = group id; rows >= tokens exit; token = ids[3 + extra + row]; token >= n exits (uniform, before the barriers).
L2536:
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r45.2<0;1,0>:ud   r46.1<0;1,0>:ud  {$3.dst}
(~f0.1) goto (16|M0)                         L8256                  L8256                
L2568:
(W)     add3 (1|M0)              r2.0<1>:d     r7.6<0;0>:d       r45.2<0;0>:d      3:w              
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shr (1|M0)               r4.3<1>:ud    r2.0<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$11.src}
(W)     addc (1|M0)              r3.0<1>:ud    r2.1<0;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,I@2}
        sync.nop                             null                             {Compacted,$12.src}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$5.src}
        sync.nop                             null                             {Compacted,$10.src}
(W)     mov (1|M0)               r12.0<2>:f    r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r4.3<0;0>:ud      r4.5<0>:ud       {I@1}
(W)     send.ugm (1|M0)          r47      r12     null:0  0x0            0x02108580           {A@1,$14} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r47.0<0;1,0>:ud   r7.5<0;1,0>:ud   {$14.dst}
(~f0.0) goto (16|M0)                         L8256                  L8256                
L2728:
        cmp (16|M0)   (gt)f0.0   null<1>:d     r7.4<0;1,0>:ud    r50.0<1;1,0>:ud 
(W)     mov (1|M0)               r46.6<1>:d    24:w                              
(f0.0)  goto (16|M0)                         L2816                  L2816                
L2776:
        mov (16|M0)              r54.0<1>:ud   0x0:ud                             
        mov (16|M0)              r56.0<1>:f    0.0:f                               {Compacted}
        goto (16|M0)                         L2816                  L4208                
L2816:
        join (16|M0)                         L4208                                
L2832:
(W)     shr (1|M0)               r2.0<1>:ud    r7.4<0;1,0>:ud    5:w              
(W)     shr (1|M0)               r3.0<1>:ud    r7.4<0;1,0>:ud    2:w              
(W)     mul (1|M0)               acc0.0<1>:d   r47.0<0;1,0>:d    r2.0<0;1,0>:uw   {Compacted,I@2}
(W)     and (1|M0)               r4.3<1>:d     r7.7<0;1,0>:d     4:w              
(W)     add (1|M0)               r8.4<1>:d     r45.2<0;1,0>:d    -1:w              
(W)     mach (1|M0)              r49.0<1>:d    r47.0<0;1,0>:d    r2.0<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r47.0<0;1,0>:d    r3.0<0;1,0>:uw   {Compacted,I@5}
(W)     mach (1|M0)              r58.0<1>:d    r47.0<0;1,0>:d    r3.0<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r45.2<0;1,0>:d    r7.8<0;1,0>:uw  
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r45.2<0;1,0>:d    0:w              
        mov (16|M0)              r62.0<1>:f    r50.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r56.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r54.0<1>:f    0.0:f                               {Compacted}
(W)     cmp (16|M0)   (eq)f1.0   null<1>:d     r4.3<0;1,0>:d     0:w               {I@7}
(W)     mach (1|M0)              r59.0<1>:d    r45.2<0;1,0>:d    r7.4<0;1,0>:d   
(W)     mul (1|M0)               acc0.0<1>:d   r8.4<0;1,0>:d     r7.8<0;1,0>:uw   {I@7}
(W)     mov (1|M0)               r46.7<1>:d    r5.0<0;1,0>:d                   
(W)     mov (1|M0)               r47.1<1>:f    r5.1<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r47.2<1>:d    r4.6<0;1,0>:d                   
(W)     mov (1|M0)               r47.3<1>:d    r4.7<0;1,0>:d                   
(W)     mov (1|M0)               r47.4<1>:d    r6.2<0;1,0>:d                   
(W)     mov (1|M0)               r47.5<1>:d    r6.3<0;1,0>:d                   
(W)     mov (1|M0)               r47.6<1>:d    r6.0<0;1,0>:d                   
(W)     mov (1|M0)               r47.7<1>:d    r6.1<0;1,0>:d                   
(W)     mach (1|M0)              r60.0<1>:d    r8.4<0;1,0>:d     r7.4<0;1,0>:d   
// First loop over channels (lane, lane + 128, ...): e = dequantized embedding channel (half scale * int8), s = state channel (rows or carry, per flags bit 2);
// embedded += e * e, state += s * s.
L3168:
        shr (16|M0)              r2.0<1>:ud    r62.0<1;1,0>:ud   5:w               {F@4}
        add (16|M0)              r10.0<1>:d    r49.0<0;1,0>:d    r2.0<1;1,0>:d    {Compacted,I@1}
        shr (16|M0)              r12.0<1>:ud   r10.0<1;1,0>:ud   1:w               {I@1}
        shr (16|M0)              r14.0<1>:ud   r62.0<1;1,0>:ud   2:w              
        shl (16|M0)              r16.0<1>:d    r12.0<1;1,0>:d    2:w               {Compacted,I@2}
        add (16|M0)              r14.0<1>:d    r58.0<0;1,0>:d    r14.0<1;1,0>:d   {Compacted,I@2}
        addc (8|M0)              r18.0<1>:ud   r16.0<1;1,0>:ud   r46.7<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        shl (16|M0)              r20.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@2}
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$13.src}
        addc (8|M8)              r19.0<1>:ud   r17.0<1;1,0>:ud   r46.7<0;1,0>:ud  {AccWrEn}
        shr (16|M0)              r12.0<1>:ud   r12.0<1;1,0>:ud   30:w              
        mov (8|M8)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$4.src}
        addc (8|M0)              r26.0<1>:ud   r20.0<1;1,0>:ud   r47.2<0;1,0>:ud  {AccWrEn,Compacted,I@5}
        shr (16|M0)              r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        mov (8|M0)               r28.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r27.0<1>:ud   r21.0<1;1,0>:ud   r47.2<0;1,0>:ud  {AccWrEn}
        add3 (8|M0)              r33.1<2>:ud   r22.0<1;0>:ud     r12.0<1;0>:ud     r47.1<0>:ud      {A@1}
        mov (8|M8)               r2.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M8)              r35.1<2>:ud   r24.0<1;0>:ud     r13.0<1;0>:ud     r47.1<0>:ud      {I@7}
        add3 (8|M0)              r29.1<2>:ud   r28.0<1;0>:ud     r14.0<1;0>:ud     r47.3<0>:ud      {I@5}
        mov (8|M0)               r33.0<2>:d    r18.0<1;1,0>:d                  
        add3 (8|M8)              r31.1<2>:ud   r2.0<1;0>:ud      r15.0<1;0>:ud     r47.3<0>:ud      {I@4}
        mov (8|M8)               r35.0<2>:d    r19.0<1;1,0>:d                  
        mov (8|M0)               r29.0<2>:d    r26.0<1;1,0>:d                  
        mov (8|M8)               r31.0<2>:d    r27.0<1;1,0>:d                  
        send.ugm (16|M0)         r20      r33     null:0  0x0            0x08200580           {A@3,$15} // wr:4+0, rd:2; load.ugm.d32.a64
        send.ugm (16|M0)         r16      r29     null:0  0x0            0x08200580           {A@1,$0} // wr:4+0, rd:2; load.ugm.d32.a64
        shl (16|M0)              r38.0<1>:d    r62.0<1;1,0>:d    3:w               {Compacted}
        and (16|M0)   (eq)f1.1   null<1>:d     r10.0<1;1,0>:d    1:w              
        bfn.0x78 (16|M0)         r40.0<1>:ud   r38.0<1;0>:ud     r46.6<0;0>:ud     r46.6<0>:ud      {I@2} // (~s0|~s1)^~s2
        mov (16|M0)              r2.0<1>:uw    r20.0<2;1,0>:uw                  {$15.dst}
        mov (16|M0)              r3.0<1>:uw    r20.1<2;1,0>:uw                 
        sync.nop                             null                             {Compacted,$0.dst}
        shl (16|M0)              r40.0<1>:d    r16.0<1;1,0>:d    r40.0<1;1,0>:d   {Compacted,I@3}
(f1.1)  sel (16|M0)              r9.0<1>:hf    r2.0<1;1,0>:hf    r3.0<1;1,0>:hf   {A@2}
        asr (16|M0)              r40.0<1>:d    r40.0<1;1,0>:d    24:w               {Compacted,I@1}
        mov (8|M0)               r14.0<1>:f    r9.0<1;1,0>:hf                   {F@1}
        mov (8|M8)               r15.0<1>:f    r9.8<1;1,0>:hf                  
        mov (16|M0)              r12.0<1>:f    r40.0<1;1,0>:d                   {Compacted,I@1}
        mul (16|M0)              r64.0<1>:f    r14.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,F@1}
(~f1.0) goto (16|M0)                         L3928                  L3928                
L3696:
(f0.1)  goto (16|M0)                         L3816                  L3816                
L3712:
        add (16|M0)              r2.0<1>:d     r60.0<0;1,0>:d    r62.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r10.0<1>:d    r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (16|M0)              r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        addc (8|M0)              r66.0<1>:ud   r10.0<1;1,0>:ud   r47.4<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        add3 (8|M0)              r68.0<1>:ud   acc0.0<1;0>:ud    r2.0<1;0>:ud      r47.5<0>:ud      {I@2}
        addc (8|M8)              r67.0<1>:ud   r11.0<1;1,0>:ud   r47.4<0;1,0>:ud  {AccWrEn}
        add3 (8|M8)              r69.0<1>:ud   acc0.0<1;0>:ud    r3.0<1;0>:ud      r47.5<0>:ud     
        goto (16|M0)                         L3816                  L4032                
L3816:
        join (16|M0)                         L3928                                
L3832:
        shl (16|M0)              r2.0<1>:d     r62.0<1;1,0>:d    2:w               {Compacted}
        shr (16|M0)              r10.0<1>:ud   r62.0<1;1,0>:ud   30:w              
        addc (8|M0)              r66.0<1>:ud   r2.0<1;1,0>:ud    r47.6<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        add3 (8|M0)              r68.0<1>:ud   acc0.0<1;0>:ud    r10.0<1;0>:ud     r47.7<0>:ud      {I@2}
        addc (8|M8)              r67.0<1>:ud   r3.0<1;1,0>:ud    r47.6<0;1,0>:ud  {AccWrEn}
        add3 (8|M8)              r69.0<1>:ud   acc0.0<1;0>:ud    r11.0<1;0>:ud     r47.7<0>:ud     
        goto (16|M0)                         L3928                  L4032                
L3928:
        join (16|M0)                         L4032                                
L3944:
        add (16|M0)              r2.0<1>:d     r59.0<0;1,0>:d    r62.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r10.0<1>:d    r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (16|M0)              r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        addc (8|M0)              r66.0<1>:ud   r10.0<1;1,0>:ud   r47.4<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        add3 (8|M0)              r68.0<1>:ud   acc0.0<1;0>:ud    r2.0<1;0>:ud      r47.5<0>:ud      {I@2}
        addc (8|M8)              r67.0<1>:ud   r11.0<1;1,0>:ud   r47.4<0;1,0>:ud  {AccWrEn}
        add3 (8|M8)              r69.0<1>:ud   acc0.0<1;0>:ud    r3.0<1;0>:ud      r47.5<0>:ud     
L4032:
        join (16|M0)                         L4208                                
L4048:
        mov (8|M0)               r9.0<2>:d     r66.0<1;1,0>:d                   {I@5}
        mov (8|M8)               r11.0<2>:d    r67.0<1;1,0>:d                   {A@1}
        mov (8|M0)               r9.1<2>:d     r68.0<1;1,0>:d                  
        mov (8|M8)               r11.1<2>:d    r69.0<1;1,0>:d                   {I@5}
        add (16|M0)              r70.0<1>:d    r62.0<1;1,0>:d    128:w               {Compacted}
        send.ugm (16|M0)         r2       r9      null:0  0x0            0x08200580           {A@2,$1} // wr:4+0, rd:2; load.ugm.d32.a64
        cmp (16|M0)   (lt)f1.1   null<1>:d     r70.0<1;1,0>:ud   r7.4<0;1,0>:ud   {I@1}
        mad (16|M0)              r54.0<1>:f    r54.0<1;0>:f      r64.0<1;0>:f      r64.0<1>:f       {Compacted}
        mad (16|M0)              r56.0<1>:f    r56.0<1;0>:f      r2.0<1;0>:f       r2.0<1>:f        {Compacted,$1.dst}
(~f1.1) goto (16|M0)                         L4208                  L4208                
L4184:
        mov (16|M0)              r62.0<1>:f    r70.0<1;1,0>:f                   {Compacted}
(W)     jmpi                                 L3168                                
L4208:
        join (16|M0)                         L8256                                
// inverse_rms(embedded): subgroup-16 sum in the Vulkan order (sum16), subgroup sums to shared local memory, barrier, then the eight sums added in order;
L4224:
(W)     mov (4|M0)               r80.0<1>:f    r54.0<1;1,0>:f                   {F@3}
(W)     mov (4|M0)               r72.4<1>:f    r54.4<1;1,0>:f                  
(W)     mov (4|M0)               r81.0<1>:f    r55.0<1;1,0>:f                  
(W)     mov (4|M0)               r73.4<1>:f    r55.4<1;1,0>:f                  
(W)     send.slm (1|M0)          r2       r44     null:0  0x0            0x0210001F           {A@6,$2} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r44.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$2.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$3} // wr:1+0, rd:0; signal barrier
// Workgroup barrier (shared-memory handoff of the subgroup sums).
(W)     sync.bar                             null                            
(W)     mov (8|M0)               r9.0<1>:w     0x76543210:v                              
(W)     add (8|M0)               r9.8<1>:w     r9.0<1;1,0>:w     8:w               {I@1}
        cmp (16|M0)   (eq)f1.1   null<1>:w     r9.0<1;1,0>:w     0:w               {I@1}
(~f1.1) goto (16|M0)                         L4696                  L4696                
L4440:
(W)     add (1|M0)               r2.0<1>:f     r80.0<0;1,0>:f    r80.1<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r2.1<1>:f     r80.2<0;1,0>:f    r80.3<0;1,0>:f  
(W)     add (1|M0)               r3.1<1>:f     r72.4<0;1,0>:f    r72.5<0;1,0>:f   {$3.src}
(W)     add (1|M0)               r3.2<1>:f     r72.6<0;1,0>:f    r72.7<0;1,0>:f  
(W)     add (1|M0)               r8.5<1>:f     r81.0<0;1,0>:f    r81.1<0;1,0>:f  
(W)     add (1|M0)               r8.6<1>:f     r81.2<0;1,0>:f    r81.3<0;1,0>:f  
(W)     add (1|M0)               r9.1<1>:f     r73.4<0;1,0>:f    r73.5<0;1,0>:f   {I@2}
(W)     add (1|M0)               r9.2<1>:f     r73.6<0;1,0>:f    r73.7<0;1,0>:f  
(W)     add (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {Compacted,F@7}
(W)     add (1|M0)               r4.3<1>:f     r3.1<0;1,0>:f     r3.2<0;1,0>:f    {F@6}
(W)     add (1|M0)               r9.0<1>:f     r8.5<0;1,0>:f     r8.6<0;1,0>:f    {F@5}
(W)     add (1|M0)               r10.0<1>:f    r9.1<0;1,0>:f     r9.2<0;1,0>:f    {F@4}
(W)     shl (1|M0)               r2.1<1>:d     r44.8<0;1,0>:ub   2:w               {F@4}
(W)     add (1|M0)               r8.4<1>:f     r3.0<0;1,0>:f     r4.3<0;1,0>:f    {F@3}
(W)     add (1|M0)               r11.0<1>:f    r9.0<0;1,0>:f     r10.0<0;1,0>:f   {Compacted,F@2}
(W)     or (1|M0)                r12.0<1>:d    r2.1<0;1,0>:d     268435456:d               {I@1}
(W)     add (1|M0)               r2.0<1>:f     r8.4<0;1,0>:f     r11.0<0;1,0>:f   {Compacted,F@1}
(W)     send.slm (1|M0)          null     r12     r2:1    0x0            0x02008504           {A@1,$5} // wr:1+1, rd:0; store.slm.d32x1t.a32
L4696:
        join (16|M0)                         L8256                                
L4712:
        sync.nop                             null                             {Compacted,$5.src}
(W)     send.slm (1|M0)          r2       r44     null:0  0x0            0x0210001F           {$6} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$3.src}
(W)     mov (2|M0)               r3.10<1>:ub   r44.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$6.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$7} // wr:1+0, rd:0; signal barrier
// Workgroup barrier (shared-memory handoff of the subgroup sums).
(W)     sync.bar                             null                            
(W)     mul (1|M0)               acc0.0<1>:d   r8.2<0;1,0>:d     r8.2<0;1,0>:uw  
(W)     mach (1|M0)              r9.0<1>:d     r8.2<0;1,0>:d     r8.1<0;1,0>:d   
(W)     mul (1|M0)               acc0.0<1>:d   r9.0<0;1,0>:d     r8.6<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r10.0<1>:d    r9.0<0;1,0>:d     r8.3<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r4.3<1>:d     r10.0<0;1,0>:d    15:w               {Compacted,I@1}
(W)     shr (1|M0)               r8.4<1>:ud    r4.3<0;1,0>:ud    3:w               {I@1}
(W)     shr (1|M0)               r48.2<1>:ud   r8.4<0;1,0>:ud    0x1:uw              {I@1}
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r48.2<0;1,0>:d    0:w               {I@1}
(~f0.1) goto (16|M0)                         L4952                  L4952                
L4928:
(W)     mov (1|M0)               r48.3<1>:f    0.0:f                               {Compacted}
        goto (16|M0)                         L4952                  L5128                
L4952:
        join (16|M0)                         L5128                                
L4968:
(W)     mov (1|M0)               r48.4<1>:d    0:w                              
(W)     mov (1|M0)               r48.5<1>:f    0.0:f                               {Compacted}
L4992:
(W)     shl (1|M0)               r2.0<1>:d     r48.4<0;1,0>:d    2:w               {Compacted,I@1}
(W)     add (1|M0)               r48.4<1>:d    r48.4<0;1,0>:d    1:w              
        sync.nop                             null                             {Compacted,$7.src}
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     268435456:d               {I@2}
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r48.4<0;1,0>:ud   r48.2<0;1,0>:ud  {I@2}
(W)     send.slm (1|M0)          r9       r3      null:0  0x0            0x02108500           {A@2,$8} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$8.dst}
(W)     add (1|M0)               r48.5<1>:f    r48.5<0;1,0>:f    r9.0<0;1,0>:f    {F@1}
(W)     mov (1|M0)               r48.3<1>:f    r48.5<0;1,0>:f                   {F@1}
(f1.0)  goto.b (16|M0)                       L5128                  L4992                
L5128:
        join (16|M0)                         L8256                                
L5144:
(W)     mov (1|M0)               r2.0<1>:f     r7.4<0;1,0>:ud                   {Compacted}
// 1 / width (exact for a power of two)
(W)     math.inv (1|M0)          r58.1<1>:f    r2.0<0;1,0>:f                    {@1,$9}
(W)     mad (1|M0)               r48.6<1>:f    r46.2<0;0>:f      r58.1<0;0>:f      r48.3<0>:f       {$9.dst}
        sync.nop                             null                             {Compacted,$7.src}
(W)     send.slm (1|M0)          r3       r44     null:0  0x0            0x0210001F           {$10} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r9.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r9.10<1>:ub   r44.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r3.0<1;1,0>:ud                   {$10.dst}
(W)     send.gtwy (1|M0)         null     r9      null:0  0x0            0x02000004           {A@2,$11} // wr:1+0, rd:0; signal barrier
// Workgroup barrier (shared-memory handoff of the subgroup sums).
(W)     sync.bar                             null                            
(W)     mov (4|M0)               r82.0<1>:f    r56.0<1;1,0>:f                  
(W)     mov (4|M0)               r74.4<1>:f    r56.4<1;1,0>:f                  
(W)     mov (4|M0)               r83.0<1>:f    r57.0<1;1,0>:f                  
(W)     mov (4|M0)               r75.4<1>:f    r57.4<1;1,0>:f                  
(W)     send.slm (1|M0)          r10      r44     null:0  0x0            0x0210001F           {$12} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r2.2<1>:ud    0x0:ud                             
(W)     mov (2|M0)               r2.10<1>:ub   r44.11<0;1,0>:ub                
(W)     mov (8|M0)               null<1>:ud    r10.0<1;1,0>:ud                  {$12.dst}
(W)     send.gtwy (1|M0)         null     r2      null:0  0x0            0x02000004           {A@2,$14} // wr:1+0, rd:0; signal barrier
// Workgroup barrier (shared-memory handoff of the subgroup sums).
(W)     sync.bar                             null                            
(~f1.1) goto (16|M0)                         L5728                  L5728                
L5456:
        sync.nop                             null                             {Compacted,$14.src}
(W)     add (1|M0)               r2.0<1>:f     r82.0<0;1,0>:f    r82.1<0;1,0>:f   {Compacted,F@4}
(W)     add (1|M0)               r2.1<1>:f     r82.2<0;1,0>:f    r82.3<0;1,0>:f  
(W)     add (1|M0)               r3.1<1>:f     r74.4<0;1,0>:f    r74.5<0;1,0>:f   {F@5}
(W)     add (1|M0)               r3.2<1>:f     r74.6<0;1,0>:f    r74.7<0;1,0>:f  
(W)     add (1|M0)               r8.5<1>:f     r83.0<0;1,0>:f    r83.1<0;1,0>:f   {F@6}
(W)     add (1|M0)               r8.6<1>:f     r83.2<0;1,0>:f    r83.3<0;1,0>:f  
        sync.nop                             null                             {Compacted,$11.src}
(W)     add (1|M0)               r9.1<1>:f     r75.4<0;1,0>:f    r75.5<0;1,0>:f   {F@7}
(W)     add (1|M0)               r9.2<1>:f     r75.6<0;1,0>:f    r75.7<0;1,0>:f  
(W)     add (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {Compacted,F@7}
(W)     add (1|M0)               r4.3<1>:f     r3.1<0;1,0>:f     r3.2<0;1,0>:f    {F@6}
(W)     add (1|M0)               r9.0<1>:f     r8.5<0;1,0>:f     r8.6<0;1,0>:f    {F@5}
(W)     add (1|M0)               r10.0<1>:f    r9.1<0;1,0>:f     r9.2<0;1,0>:f    {A@2}
(W)     shl (1|M0)               r2.1<1>:d     r44.8<0;1,0>:ub   2:w               {F@4}
(W)     add (1|M0)               r8.4<1>:f     r3.0<0;1,0>:f     r4.3<0;1,0>:f    {F@3}
(W)     add (1|M0)               r11.0<1>:f    r9.0<0;1,0>:f     r10.0<0;1,0>:f   {Compacted,F@2}
(W)     or (1|M0)                r12.0<1>:d    r2.1<0;1,0>:d     268435456:d               {I@1}
(W)     add (1|M0)               r2.0<1>:f     r8.4<0;1,0>:f     r11.0<0;1,0>:f   {Compacted,F@1}
(W)     send.slm (1|M0)          null     r12     r2:1    0x0            0x02008504           {A@1,$15} // wr:1+1, rd:0; store.slm.d32x1t.a32
L5728:
        join (16|M0)                         L8256                                
L5744:
        sync.allrd                           ($14,$15)                
(W)     send.slm (1|M0)          r2       r44     null:0  0x0            0x0210001F           {$0} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r44.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$0.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$1} // wr:1+0, rd:0; signal barrier
// Workgroup barrier (shared-memory handoff of the subgroup sums).
(W)     sync.bar                             null                            
(~f0.1) goto (16|M0)                         L5888                  L5888                
L5864:
(W)     mov (1|M0)               r48.7<1>:f    0.0:f                               {Compacted}
        goto (16|M0)                         L5888                  L6064                
L5888:
        join (16|M0)                         L6064                                
L5904:
(W)     mov (1|M0)               r49.1<1>:d    0:w                              
(W)     mov (1|M0)               r49.2<1>:f    0.0:f                               {Compacted}
L5928:
(W)     shl (1|M0)               r2.0<1>:d     r49.1<0;1,0>:d    2:w               {Compacted,I@1}
(W)     add (1|M0)               r49.1<1>:d    r49.1<0;1,0>:d    1:w               {Compacted}
        sync.nop                             null                             {Compacted,$1.src}
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     268435456:d               {I@2}
(W)     cmp (16|M0)   (lt)f1.1   null<1>:d     r49.1<0;1,0>:ud   r48.2<0;1,0>:ud  {I@2}
        sync.nop                             null                             {Compacted,$11.src}
(W)     send.slm (1|M0)          r9       r3      null:0  0x0            0x02108500           {A@2,$2} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$2.dst}
(W)     add (1|M0)               r49.2<1>:f    r49.2<0;1,0>:f    r9.0<0;1,0>:f    {F@1}
(W)     mov (1|M0)               r48.7<1>:f    r49.2<0;1,0>:f                   {F@1}
(f1.1)  goto.b (16|M0)                       L6064                  L5928                
L6064:
        join (16|M0)                         L8256                                
L6080:
(~f0.0) goto (16|M0)                         L8256                  L8256                
L6096:
(W)     mad (1|M0)               r2.0<1>:f     r46.2<0;0>:f      r58.1<0;0>:f      r48.7<0>:f       {F@1}
(W)     shl (1|M0)               r3.0<1>:d     r45.2<0;1,0>:d    1:w               {Compacted,$1.src}
(W)     add (1|M0)               r8.4<1>:d     r45.2<0;1,0>:d    -1:w              
        sync.nop                             null                             {Compacted,F@1}
// token_scale = rsqrt(total / width + epsilon)
(W)     math.rsqt (1|M0)         r49.4<1>:f    r2.0<0;1,0>:f                    {$3}
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r7.8<0;1,0>:uw   {Compacted,I@2}
(W)     shr (1|M0)               r2.0<1>:ud    r7.4<0;1,0>:ud    5:w               {$3.src}
(W)     mach (1|M0)              r61.0<1>:d    r3.0<0;1,0>:d     r7.4<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r45.2<0;1,0>:d    r7.8<0;1,0>:uw  
// state_scale = rsqrt(total / width + epsilon)
(W)     math.rsqt (1|M0)         r49.3<1>:f    r48.6<0;1,0>:f                   {$5}
(W)     and (1|M0)               r4.3<1>:d     r7.7<0;1,0>:d     4:w              
(W)     shr (1|M0)               r3.0<1>:ud    r7.4<0;1,0>:ud    2:w              
(W)     mach (1|M0)              r72.0<1>:d    r45.2<0;1,0>:d    r7.4<0;1,0>:d   
(W)     mul (1|M0)               acc0.0<1>:d   r8.4<0;1,0>:d     r7.8<0;1,0>:uw   {I@7}
(W)     mach (1|M0)              r73.0<1>:d    r8.4<0;1,0>:d     r7.4<0;1,0>:d   
(W)     mul (1|M0)               acc0.0<1>:d   r47.0<0;1,0>:d    r2.0<0;1,0>:uw   {Compacted,I@7}
(W)     cmp (16|M0)   (eq)f1.0   null<1>:d     r45.2<0;1,0>:d    0:w              
(W)     cmp (16|M0)   (eq)f1.1   null<1>:d     r4.3<0;1,0>:d     0:w               {I@7}
(W)     mach (1|M0)              r74.0<1>:d    r47.0<0;1,0>:d    r2.0<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r47.0<0;1,0>:d    r3.0<0;1,0>:uw   {Compacted,I@7}
(W)     mov (1|M0)               r49.5<1>:d    r6.2<0;1,0>:d                   
(W)     mov (1|M0)               r58.2<1>:d    r6.3<0;1,0>:d                   
(W)     mov (1|M0)               r49.6<1>:d    r6.0<0;1,0>:d                   
(W)     mov (1|M0)               r58.3<1>:d    r6.1<0;1,0>:d                   
(W)     mov (1|M0)               r49.7<1>:d    r5.0<0;1,0>:d                   
(W)     mov (1|M0)               r58.4<1>:d    r5.1<0;1,0>:d                   
(W)     mov (1|M0)               r58.5<1>:d    r4.6<0;1,0>:d                   
(W)     mov (1|M0)               r58.6<1>:d    r4.7<0;1,0>:d                   
(W)     mov (1|M0)               r58.7<1>:d    r5.4<0;1,0>:d                   
(W)     mov (1|M0)               r59.1<1>:d    r5.5<0;1,0>:d                   
(W)     mov (1|M0)               r59.2<1>:f    r5.2<0;1,0>:f                   
(W)     mov (1|M0)               r59.3<1>:f    r5.3<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r59.4<1>:d    r5.6<0;1,0>:d                   
(W)     mov (1|M0)               r59.5<1>:d    r5.7<0;1,0>:d                   
(W)     mach (1|M0)              r75.0<1>:d    r47.0<0;1,0>:d    r3.0<0;1,0>:d    {Compacted}
L6584:
(~f1.1) goto (16|M0)                         L6864                  L6864                
L6600:
(f1.0)  goto (16|M0)                         L6736                  L6736                
L6616:
        add (16|M0)              r2.0<1>:d     r73.0<0;1,0>:d    r50.0<1;1,0>:d   {Compacted,$6.src}
        shl (16|M0)              r10.0<1>:d    r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (16|M0)              r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        sync.allwr                           ($3,$5)                
        addc (8|M0)              r76.0<1>:ud   r10.0<1;1,0>:ud   r49.5<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        add3 (8|M0)              r78.0<1>:ud   acc0.0<1;0>:ud    r2.0<1;0>:ud      r58.2<0>:ud      {I@2}
        addc (8|M8)              r77.0<1>:ud   r11.0<1;1,0>:ud   r49.5<0;1,0>:ud  {AccWrEn}
        add3 (8|M8)              r79.0<1>:ud   acc0.0<1;0>:ud    r3.0<1;0>:ud      r58.2<0>:ud     
        goto (16|M0)                         L6736                  L6984                
L6736:
        join (16|M0)                         L6864                                
L6752:
        shl (16|M0)              r2.0<1>:d     r50.0<1;1,0>:d    2:w               {Compacted,$6.src}
        shr (16|M0)              r10.0<1>:ud   r50.0<1;1,0>:ud   30:w              
        sync.allwr                           ($3,$5)                
        addc (8|M0)              r76.0<1>:ud   r2.0<1;1,0>:ud    r49.6<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        add3 (8|M0)              r78.0<1>:ud   acc0.0<1;0>:ud    r10.0<1;0>:ud     r58.3<0>:ud      {I@2}
        addc (8|M8)              r77.0<1>:ud   r3.0<1;1,0>:ud    r49.6<0;1,0>:ud  {AccWrEn}
        add3 (8|M8)              r79.0<1>:ud   acc0.0<1;0>:ud    r11.0<1;0>:ud     r58.3<0>:ud     
        goto (16|M0)                         L6864                  L6984                
L6864:
        join (16|M0)                         L6984                                
L6880:
        add (16|M0)              r2.0<1>:d     r72.0<0;1,0>:d    r50.0<1;1,0>:d   {Compacted,$6.src}
        shl (16|M0)              r10.0<1>:d    r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (16|M0)              r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        sync.allwr                           ($3,$5)                
        addc (8|M0)              r76.0<1>:ud   r10.0<1;1,0>:ud   r49.5<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        add3 (8|M0)              r78.0<1>:ud   acc0.0<1;0>:ud    r2.0<1;0>:ud      r58.2<0>:ud      {I@2}
        addc (8|M8)              r77.0<1>:ud   r11.0<1;1,0>:ud   r49.5<0;1,0>:ud  {AccWrEn}
        add3 (8|M8)              r79.0<1>:ud   acc0.0<1;0>:ud    r3.0<1;0>:ud      r58.2<0>:ud     
// Second loop: joined[row * 2 * width + i] = embedding * token_scale * token_weight[i]; joined[... + width + i] = state * state_scale * state_weight[i].
L6984:
        join (16|M0)                         L8256                                
L7000:
        shr (16|M0)              r2.0<1>:ud    r50.0<1;1,0>:ud   5:w               {$6.src}
        add (16|M0)              r10.0<1>:d    r74.0<0;1,0>:d    r2.0<1;1,0>:d    {Compacted,I@1}
        shr (16|M0)              r12.0<1>:ud   r10.0<1;1,0>:ud   1:w               {I@1}
        shr (16|M0)              r14.0<1>:ud   r50.0<1;1,0>:ud   2:w              
        shl (16|M0)              r16.0<1>:d    r12.0<1;1,0>:d    2:w               {Compacted,I@2}
        add (16|M0)              r14.0<1>:d    r75.0<0;1,0>:d    r14.0<1;1,0>:d   {Compacted,I@2}
        addc (8|M0)              r18.0<1>:ud   r16.0<1;1,0>:ud   r49.7<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        shl (16|M0)              r20.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@2}
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$13.src}
        addc (8|M8)              r19.0<1>:ud   r17.0<1;1,0>:ud   r49.7<0;1,0>:ud  {AccWrEn}
        shr (16|M0)              r12.0<1>:ud   r12.0<1;1,0>:ud   30:w              
        mov (8|M8)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$4.src}
        addc (8|M0)              r26.0<1>:ud   r20.0<1;1,0>:ud   r58.5<0;1,0>:ud  {AccWrEn,Compacted,I@5}
        shr (16|M0)              r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        mov (8|M0)               r28.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r27.0<1>:ud   r21.0<1;1,0>:ud   r58.5<0;1,0>:ud  {AccWrEn}
        add3 (8|M0)              r33.1<2>:ud   r22.0<1;0>:ud     r12.0<1;0>:ud     r58.4<0>:ud      {I@6}
        mov (8|M8)               r2.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M8)              r35.1<2>:ud   r24.0<1;0>:ud     r13.0<1;0>:ud     r58.4<0>:ud      {I@7}
        add3 (8|M0)              r29.1<2>:ud   r28.0<1;0>:ud     r14.0<1;0>:ud     r58.6<0>:ud      {I@5}
        mov (8|M0)               r33.0<2>:d    r18.0<1;1,0>:d                  
        add3 (8|M8)              r31.1<2>:ud   r2.0<1;0>:ud      r15.0<1;0>:ud     r58.6<0>:ud      {I@4}
        mov (8|M8)               r35.0<2>:d    r19.0<1;1,0>:d                  
        mov (8|M0)               r29.0<2>:d    r26.0<1;1,0>:d                  
        mov (8|M8)               r31.0<2>:d    r27.0<1;1,0>:d                  
        send.ugm (16|M0)         r20      r33     null:0  0x0            0x08200580           {A@3,$7} // wr:4+0, rd:2; load.ugm.d32.a64
        send.ugm (16|M0)         r16      r29     null:0  0x0            0x08200580           {A@1,$8} // wr:4+0, rd:2; load.ugm.d32.a64
        shl (16|M0)              r38.0<1>:d    r50.0<1;1,0>:d    2:w               {Compacted}
        addc (8|M0)              r40.0<1>:ud   r38.0<1;1,0>:ud   r58.7<0;1,0>:ud  {AccWrEn,Compacted,I@1}
        shr (16|M0)              r2.0<1>:ud    r50.0<1;1,0>:ud   30:w              
        mov (8|M0)               r42.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r41.0<1>:ud   r39.0<1;1,0>:ud   r58.7<0;1,0>:ud  {AccWrEn}
        add3 (8|M0)              r25.1<2>:ud   r42.0<1;0>:ud     r2.0<1;0>:ud      r59.1<0>:ud      {I@2}
        mov (8|M8)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r25.0<2>:d    r40.0<1;1,0>:d                  
        add3 (8|M8)              r27.1<2>:ud   r14.0<1;0>:ud     r3.0<1;0>:ud      r59.1<0>:ud      {I@2}
        mov (8|M8)               r27.0<2>:d    r41.0<1;1,0>:d                  
        shl (16|M0)              r18.0<1>:d    r50.0<1;1,0>:d    3:w               {Compacted}
        send.ugm (16|M0)         r12      r25     null:0  0x0            0x08200580           {A@2,$9} // wr:4+0, rd:2; load.ugm.d32.a64
        and (16|M0)   (eq)f0.1   null<1>:d     r10.0<1;1,0>:d    1:w              
        bfn.0x78 (16|M0)         r22.0<1>:ud   r18.0<1;0>:ud     r46.6<0;0>:ud     r46.6<0>:ud      {I@2} // (~s0|~s1)^~s2
        add (16|M0)              r30.0<1>:d    r61.0<0;1,0>:d    r50.0<1;1,0>:d   {Compacted,$8.src}
        sync.nop                             null                             {Compacted,$7.src}
        shl (16|M0)              r32.0<1>:d    r30.0<1;1,0>:d    2:w               {Compacted,I@1}
        addc (8|M0)              r18.0<1>:ud   r32.0<1;1,0>:ud   r59.2<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        shr (16|M0)              r30.0<1>:ud   r30.0<1;1,0>:ud   30:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r19.0<1>:ud   r33.0<1;1,0>:ud   r59.2<0;1,0>:ud  {AccWrEn}
        mov (8|M0)               r25.0<2>:d    r76.0<1;1,0>:d                   {$9.src}
        mov (8|M8)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M8)               r27.0<2>:d    r77.0<1;1,0>:d                  
        mov (8|M0)               r25.1<2>:d    r78.0<1;1,0>:d                  
        mov (8|M8)               r27.1<2>:d    r79.0<1;1,0>:d                  
        send.ugm (16|M0)         r32      r25     null:0  0x0            0x08200580           {A@1,$10} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$7.dst}
        mov (16|M0)              r9.0<1>:uw    r20.0<2;1,0>:uw                  {$11.src}
        mov (16|M0)              r15.0<1>:uw   r20.1<2;1,0>:uw                 
        shl (16|M0)              r22.0<1>:d    r16.0<1;1,0>:d    r22.0<1;1,0>:d   {Compacted,$8.dst}
(f0.1)  sel (16|M0)              r24.0<1>:hf   r9.0<1;1,0>:hf    r15.0<1;1,0>:hf  {A@2}
        asr (16|M0)              r22.0<1>:d    r22.0<1;1,0>:d    24:w               {Compacted,I@1}
        mov (8|M0)               r36.0<1>:f    r24.0<1;1,0>:hf                  {F@1}
        mov (8|M8)               r37.0<1>:f    r24.8<1;1,0>:hf                 
        mov (16|M0)              r34.0<1>:f    r22.0<1;1,0>:d                   {Compacted,I@1}
        mul (16|M0)              acc0.0<1>:f   r36.0<1;1,0>:f    r34.0<1;1,0>:f   {Compacted,F@1}
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r49.3<0;1,0>:f   {Compacted}
        add3 (8|M0)              r20.1<2>:ud   r10.0<1;0>:ud     r30.0<1;0>:ud     r59.3<0>:ud     
        add3 (8|M8)              r22.1<2>:ud   r14.0<1;0>:ud     r31.0<1;0>:ud     r59.3<0>:ud     
        mul (16|M0)              r16.0<1>:f    acc0.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,$9.dst}
        mov (8|M0)               r20.0<2>:d    r18.0<1;1,0>:d                  
        mov (8|M8)               r22.0<2>:d    r19.0<1;1,0>:d                  
        addc (8|M0)              r34.0<1>:ud   r38.0<1;1,0>:ud   r59.4<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        send.ugm (16|M0)         null     r20     r16:2   0x0            0x08000584           {A@2,$12} // wr:4+2, rd:0; store.ugm.d32.a64
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r35.0<1>:ud   r39.0<1;1,0>:ud   r59.4<0;1,0>:ud  {AccWrEn}
        add3 (8|M0)              r40.1<2>:ud   r12.0<1;0>:ud     r2.0<1;0>:ud      r59.5<0>:ud      {I@2}
        mov (8|M8)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r40.0<2>:d    r34.0<1;1,0>:d                  
        add3 (8|M8)              r42.1<2>:ud   r24.0<1;0>:ud     r3.0<1;0>:ud      r59.5<0>:ud      {I@2}
        mov (8|M8)               r42.0<2>:d    r35.0<1;1,0>:d                  
        add3 (16|M0)             r14.0<1>:d    r61.0<0;0>:d      r7.4<0;0>:d       r50.0<1>:d      
        shl (16|M0)              r18.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$10.src}
        addc (8|M0)              r26.0<1>:ud   r18.0<1;1,0>:ud   r59.2<0;1,0>:ud  {AccWrEn,Compacted,I@1}
        add (16|M0)              r50.0<1>:d    r50.0<1;1,0>:d    128:w               {Compacted}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$12.src}
        addc (8|M8)              r27.0<1>:ud   r19.0<1;1,0>:ud   r59.2<0;1,0>:ud  {AccWrEn}
        shr (16|M0)              r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        mul (16|M0)              acc2.0<1>:f   r32.0<1;1,0>:f    r49.4<0;1,0>:f   {Compacted,$10.dst}
        cmp (16|M0)   (lt)f0.0   null<1>:d     r50.0<1;1,0>:ud   r7.4<0;1,0>:ud   {I@4}
        mov (8|M8)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r28.1<2>:ud   r16.0<1;0>:ud     r14.0<1;0>:ud     r59.3<0>:ud      {I@3}
        add3 (8|M8)              r30.1<2>:ud   r22.0<1;0>:ud     r15.0<1;0>:ud     r59.3<0>:ud      {I@2}
        mov (8|M0)               r28.0<2>:d    r26.0<1;1,0>:d                  
        mov (8|M8)               r30.0<2>:d    r27.0<1;1,0>:d                  
        send.ugm (16|M0)         r10      r40     null:0  0x0            0x08200580           {$13} // wr:4+0, rd:2; load.ugm.d32.a64
        mul (16|M0)              r2.0<1>:f     acc2.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted,$13.dst}
        send.ugm (16|M0)         null     r28     r2:2    0x0            0x08000584           {A@1,$6} // wr:4+2, rd:0; store.ugm.d32.a64
(f0.0)  goto.b (16|M0)                       L8256                  L6584                
L8256:
        join (16|M0)                         L8272                                
L8272:
(W)     mov (8|M0)               r127.0<1>:f   r44.0<1;1,0>:f                   {Compacted}
// Exit: end of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L8296:
(W)     mov (16|M0)              null<1>:ud    0x9B8335B2:ud                             
(W)     mov (16|M0)              null<1>:ud    0x44F328FA:ud                             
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
