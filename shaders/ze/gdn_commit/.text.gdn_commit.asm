// gdn_commit: applies the first step.tokens updates of a deferred delta-rule run, state = state * decay + delta * k
// (port of shaders/qwen35_gdn_commit.comp; source shaders/ze/gdn_commit.cl). Grid (128/8, value heads), 128 work-items per group at logical
// subgroup 16: each subgroup owns one state row (group x * 8 + subgroup id), each lane eight columns lane + 16*p of the 128-wide row.
// Baseline from `ocloc compile -device arl-h -cl-intel-greater-than-4GB-buffer-required`; hand-kept from here on.
// Tokens: {$n} send scoreboard waits, {I@n}/{F@n}/{A@n} distance to the producing instruction.
//
// Arguments (inferred from use): x*, dt*, a*, state*, alpha*, deltas*, step*, heads (N), key_heads (EXTRA).
// r64..r107 (pairs) hold the lane's eight state values s[0..7], loaded up front and stored back at the end.
// Bit parity with Vulkan: softplus = biased > 20 ? biased : log2(1 + exp2(biased*log2 e)) * ln 2; decay = exp2((softplus * log2 e) * a[head]);
// s = fma(s, decay, x * delta). NOTE for tuning: the p loop is dynamic here, so the compiler indexes the state registers through a0
// (r[a0.0]); unrolled with fixed registers it avoids that indirection.

// Prologue (compiler boilerplate): read the per-thread and cross-thread payload with block reads.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r27.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     shl (1|M0)               r31.1<1>:d    r27.1<0;1,0>:d    3:w               {Compacted,A@1}
(W)     mov (1|M0)               r31.2<1>:d    r27.8<0;1,0>:ub                 
(W)     mov (1|M0)               r31.0<1>:d    r27.6<0;1,0>:d                  
(W)     mov (8|M0)               r4.0<1>:w     0x76543210:v                              
(W)     add (1|M0)               r3.0<1>:d     r31.1<0;1,0>:d    r31.2<0;1,0>:d   {I@3}
(W)     shl (1|M0)               r3.1<1>:d     r31.0<0;1,0>:d    14:w               {Compacted,I@3}
(W)     add (8|M0)               r4.8<1>:w     r4.0<1;1,0>:w     8:w               {I@3}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     7:w               {Compacted,I@3}
        mov (16|M0)              r58.0<1>:d    r4.0<1;1,0>:uw                   {I@2}
(W)     add (1|M0)               r6.0<1>:d     r3.1<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@2}
(W)     addc (1|M0)              r7.0<1>:ud    r2.4<0;1,0>:ud    0x4:ud              {AccWrEn,$0.dst}
        or (16|M0)               r8.0<1>:d     r6.0<0;1,0>:d     r58.0<1;1,0>:d   {Compacted,I@2}
        shl (16|M0)              r10.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted,I@1}
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        shr (16|M0)              r12.0<1>:ud   r8.0<1;1,0>:ud    30:w              
        addc (8|M0)              r16.0<1>:ud   r10.0<1;1,0>:ud   r1.6<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        add (16|M0)              r40.0<1>:d    r8.0<1;1,0>:d     112:w               {Compacted}
        add3 (8|M0)              r18.0<1>:ud   acc0.0<1;0>:ud    r12.0<1;0>:ud     r1.7<0>:ud       {I@3}
        addc (8|M8)              r17.0<1>:ud   r11.0<1;1,0>:ud   r1.6<0;1,0>:ud   {AccWrEn}
        shl (16|M0)              r46.0<1>:d    r40.0<1;1,0>:d    2:w               {Compacted,I@3}
        add3 (8|M8)              r19.0<1>:ud   acc0.0<1;0>:ud    r13.0<1;0>:ud     r1.7<0>:ud      
        addc (8|M0)              r20.0<1>:ud   r16.0<1;1,0>:ud   0x40:ud              {AccWrEn,Compacted}
        shr (16|M0)              r40.0<1>:ud   r40.0<1;1,0>:ud   30:w              
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r21.0<1>:ud   r17.0<1;1,0>:ud   0x40:ud              {AccWrEn,I@6}
        mov (8|M0)               r60.0<2>:d    r16.0<1;1,0>:d                  
        mov (8|M8)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r24.0<1>:ud   r16.0<1;1,0>:ud   0x80:ud              {AccWrEn,Compacted}
(W)     add (1|M0)               r8.1<2>:ud    r14.0<0;1,0>:ud   r2.5<0;1,0>:ud  
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r25.0<1>:ud   r17.0<1;1,0>:ud   0x80:ud              {AccWrEn}
(W)     mov (1|M0)               r8.0<2>:f     r7.0<0;1,0>:f                    {Compacted}
        mov (8|M8)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r28.0<1>:ud   r16.0<1;1,0>:ud   0xC0:ud              {AccWrEn,Compacted}
        mov (8|M8)               r62.0<2>:d    r17.0<1;1,0>:d                  
        mov (8|M0)               r30.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r29.0<1>:ud   r17.0<1;1,0>:ud   0xC0:ud              {AccWrEn}
        add (8|M0)               r66.1<2>:ud   r22.0<1;1,0>:ud   r18.0<1;1,0>:ud  {Compacted}
        mov (8|M8)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r12.0<1>:ud   r16.0<1;1,0>:ud   0x100:ud              {AccWrEn,Compacted}
        mov (8|M0)               r60.1<2>:d    r18.0<1;1,0>:d                  
        mov (8|M0)               r32.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r17.0<1;1,0>:ud   0x100:ud              {AccWrEn}
        add (8|M8)               r68.1<2>:ud   r4.0<1;1,0>:ud    r19.0<1;1,0>:ud  {Compacted}
        mov (8|M8)               r34.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r36.0<1>:ud   r16.0<1;1,0>:ud   0x140:ud              {AccWrEn,Compacted}
        add (8|M0)               r72.1<2>:ud   r6.0<1;1,0>:ud    r18.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r38.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r37.0<1>:ud   r17.0<1;1,0>:ud   0x140:ud              {AccWrEn}
        add (8|M8)               r74.1<2>:ud   r26.0<1;1,0>:ud   r19.0<1;1,0>:ud  {Compacted}
        mov (8|M8)               r42.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r44.0<1>:ud   r16.0<1;1,0>:ud   0x180:ud              {AccWrEn,Compacted}
        mov (8|M8)               r62.1<2>:d    r19.0<1;1,0>:d                  
        mov (8|M0)               r48.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r45.0<1>:ud   r17.0<1;1,0>:ud   0x180:ud              {AccWrEn}
        add (8|M0)               r78.1<2>:ud   r30.0<1;1,0>:ud   r18.0<1;1,0>:ud  {Compacted}
        mov (8|M8)               r50.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r52.0<1>:ud   r46.0<1;1,0>:ud   r1.6<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r66.0<2>:d    r20.0<1;1,0>:d                  
        mov (8|M0)               r54.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r53.0<1>:ud   r47.0<1;1,0>:ud   r1.6<0;1,0>:ud   {AccWrEn}
        add (8|M8)               r80.1<2>:ud   r10.0<1;1,0>:ud   r19.0<1;1,0>:ud  {Compacted}
        mov (8|M8)               r56.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r84.1<2>:ud   r32.0<1;1,0>:ud   r18.0<1;1,0>:ud  {Compacted}
        mov (8|M8)               r68.0<2>:d    r21.0<1;1,0>:d                  
        add (8|M8)               r86.1<2>:ud   r34.0<1;1,0>:ud   r19.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r72.0<2>:d    r24.0<1;1,0>:d                  
        add (8|M0)               r90.1<2>:ud   r38.0<1;1,0>:ud   r18.0<1;1,0>:ud  {Compacted}
        mov (8|M8)               r74.0<2>:d    r25.0<1;1,0>:d                  
        add (8|M8)               r92.1<2>:ud   r42.0<1;1,0>:ud   r19.0<1;1,0>:ud  {Compacted}
        add (8|M0)               r96.1<2>:ud   r48.0<1;1,0>:ud   r18.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r78.0<2>:d    r28.0<1;1,0>:d                  
        add (8|M8)               r98.1<2>:ud   r50.0<1;1,0>:ud   r19.0<1;1,0>:ud  {Compacted}
        add3 (8|M0)              r102.1<2>:ud  r54.0<1;0>:ud     r40.0<1;0>:ud     r1.7<0>:ud      
        mov (8|M8)               r80.0<2>:d    r29.0<1;1,0>:d                  
        mov (8|M0)               r84.0<2>:d    r12.0<1;1,0>:d                  
        add3 (8|M8)              r104.1<2>:ud  r56.0<1;0>:ud     r41.0<1;0>:ud     r1.7<0>:ud      
        mov (8|M8)               r86.0<2>:d    r13.0<1;1,0>:d                  
        mov (8|M0)               r90.0<2>:d    r36.0<1;1,0>:d                  
        mov (8|M8)               r92.0<2>:d    r37.0<1;1,0>:d                  
        mov (8|M0)               r96.0<2>:d    r44.0<1;1,0>:d                  
        mov (8|M8)               r98.0<2>:d    r45.0<1;1,0>:d                  
        mov (8|M0)               r102.0<2>:d   r52.0<1;1,0>:d                  
        mov (8|M8)               r104.0<2>:d   r53.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,F@1}
// fetch step.tokens (step* + 4) into r33.0
(W)     send.ugm (1|M0)          r33      r8      null:0  0x0            0x02108580           {$1} // wr:1+0, rd:1; load.ugm.d32x1t.a64
// Load the lane's eight state values state[base + p*16], p = 0..7 (one 16-lane load each): r64, r70, ..., r106
        send.ugm (16|M0)         r64      r60     null:0  0x0            0x08200580           {$2} // wr:4+0, rd:2; load.ugm.d32.a64
        send.ugm (16|M0)         r70      r66     null:0  0x0            0x08200580           {$3} // wr:4+0, rd:2; load.ugm.d32.a64
        send.ugm (16|M0)         r76      r72     null:0  0x0            0x08200580           {$4} // wr:4+0, rd:2; load.ugm.d32.a64
        send.ugm (16|M0)         r82      r78     null:0  0x0            0x08200580           {A@7,$5} // wr:4+0, rd:2; load.ugm.d32.a64
        send.ugm (16|M0)         r88      r84     null:0  0x0            0x08200580           {A@7,$6} // wr:4+0, rd:2; load.ugm.d32.a64
        send.ugm (16|M0)         r94      r90     null:0  0x0            0x08200580           {A@5,$7} // wr:4+0, rd:2; load.ugm.d32.a64
        send.ugm (16|M0)         r100     r96     null:0  0x0            0x08200580           {A@3,$8} // wr:4+0, rd:2; load.ugm.d32.a64
        send.ugm (16|M0)         r106     r102    null:0  0x0            0x08200580           {A@1,$9} // wr:4+0, rd:2; load.ugm.d32.a64
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r2.7<0;1,0>:d     0:w              
(~f0.1) goto (16|M0)                         L1304                  L1304                
L1272:
(W)     mov (1|M0)               r31.3<1>:d    -1:w                              
        goto (16|M0)                         L1304                  L1688                
L1304:
        join (16|M0)                         L1688                                
// row, key offset and base index arithmetic (integer division and modulo by a runtime value: head % key_heads)
L1320:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.0<1>:f     r2.7<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r6.0<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r4.2<1>:f     r4.0<0;1,0>:f                    {@2,$10}
(W)     mov (1|M0)               r4.1<1>:f     r31.0<0;1,0>:ud                  {Compacted}
        sync.nop                             null                             {Compacted,$10.dst}
(W)     mad (1|M0)               r5.0<1>:f     r4.2<0;0>:f       r6.0<0;0>:f       r4.2<0>:f        {F@2}
(W)     mov (1|M0)               r3.0<1>:ud    r4.0<0;1,0>:f                   
(W)     mov (1|M0)               r5.2<1>:ud    r4.1<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r5.1<1>:f     r4.1<0;1,0>:f     r5.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r4.4<1>:d     r2.7<0;1,0>:d     -r3.0<0;1,0>:d   {I@2}
(W)     add (1|M0)               r4.5<1>:d     r31.0<0;1,0>:d    -r5.2<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    r5.1<0;1,0>:f                    {F@1}
        sync.nop                             null                             {Compacted,$1.src}
(W)     mov (1|M0)               r8.0<1>:f     r4.4<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r8.1<1>:f     r4.5<0;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r7.1<1>:f     r7.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r3.0<1>:f     r4.1<0;0>:f       r7.1<0;0>:f       -r4.0<0>:f       {F@1}
(W)     mad (1|M0)               r3.1<1>:f     r8.1<0;0>:f       r7.1<0;0>:f       -r8.0<0>:f      
(W)     add (1|M0)               r9.0<1>:f     r3.0<0;1,0>:f     r3.1<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r10.0<1>:f    r5.0<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r6.0<1>:ud    r10.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r11.0<1>:d    r6.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r11.0<0;1,0>:d    r2.14<0;1,0>:uw  {Compacted,I@1}
(W)     mach (1|M0)              r14.0<1>:d    r11.0<0;1,0>:d    r2.7<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r12.0<1>:d    r31.0<0;1,0>:d    -r14.0<0;1,0>:d  {Compacted,I@1}
(W)     cmp (1|M0)    (lt)f0.0   null<1>:ud    r12.0<0;1,0>:ud   r2.7<0;1,0>:ud   {I@1}
(W&~f0.0) sel (1|M0)             r13.0<1>:d    r2.7<0;1,0>:d     0:w              
(W)     add3 (1|M0)              r31.3<1>:d    r31.0<0;0>:d      -r14.0<0;0>:d     -r13.0<0>:d      {I@1}
L1688:
        join (16|M0)                         L1704                                
// Token loop; tokens == 0 skips to the stores
L1704:
(W)     cmp (16|M0)   (eq)f1.1   null<1>:d     r33.0<0;1,0>:d    0:w               {$1.dst}
(f1.1)  goto (16|M0)                         L3176                  L3176                
L1736:
(W)     shl (1|M0)               r3.0<1>:d     r31.0<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r6.1<1>:ud    r31.0<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r4.0<1>:ud    r3.0<0;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     shl (1|M0)               r4.1<1>:d     r2.7<0;1,0>:d     8:w              
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r6.0<1>:ud    r3.0<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn}
(W)     shl (1|M0)               r4.2<1>:d     r2.6<0;1,0>:d     7:w              
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r8.2<1>:d     r31.3<0;1,0>:d    r2.7<0;1,0>:d   
(W)     mov (1|M0)               r8.0<2>:f     r4.0<0;1,0>:f                    {Compacted,I@7}
(W)     add3 (1|M0)              r8.1<2>:ud    r5.0<0;0>:ud      r6.1<0;0>:ud      r1.3<0>:ud       {I@5}
(W)     mov (1|M0)               r10.0<2>:f    r6.0<0;1,0>:f                    {Compacted,I@5}
(W)     add3 (1|M0)              r10.1<2>:ud   r7.0<0;0>:ud      r6.1<0;0>:ud      r1.5<0>:ud       {I@3}
        mov (16|M0)              r108.0<1>:f   r64.0<1;1,0>:f                   {Compacted,$2.dst}
        mov (16|M0)              r110.0<1>:f   r70.0<1;1,0>:f                   {Compacted,$3.dst}
        mov (16|M0)              r112.0<1>:f   r76.0<1;1,0>:f                   {Compacted,$4.dst}
        mov (16|M0)              r114.0<1>:f   r82.0<1;1,0>:f                   {Compacted,$5.dst}
        mov (16|M0)              r116.0<1>:f   r88.0<1;1,0>:f                   {Compacted,$6.dst}
        mov (16|M0)              r118.0<1>:f   r94.0<1;1,0>:f                   {Compacted,$7.dst}
        mov (16|M0)              r120.0<1>:f   r100.0<1;1,0>:f                  {Compacted,$8.dst}
        mov (16|M0)              r122.0<1>:f   r106.0<1;1,0>:f                  {Compacted,$9.dst}
(W)     send.ugm (1|M0)          r35      r8      null:0  0x0            0x02108580           {A@2,$11} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     send.ugm (1|M0)          r39      r10     null:0  0x0            0x02108580           {A@1,$12} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mov (1|M0)               r31.6<1>:d    r2.0<0;1,0>:d                   
(W)     mov (1|M0)               r31.7<1>:d    r2.1<0;1,0>:d                   
(W)     mov (1|M0)               r33.1<1>:d    r2.2<0;1,0>:d                   
(W)     mov (1|M0)               r33.2<1>:d    r2.3<0;1,0>:d                   
(W)     mov (1|M0)               r33.3<1>:d    r1.0<0;1,0>:d                   
(W)     mov (1|M0)               r33.4<1>:d    r1.1<0;1,0>:d                   
(W)     mov (1|M0)               r33.5<1>:d    0:w                              
(W)     add (1|M0)               r31.4<1>:d    r4.1<0;1,0>:d     r4.2<0;1,0>:d   
(W)     shl (1|M0)               r31.5<1>:d    r8.2<0;1,0>:d     7:w              
// per token: biased = alpha[t*heads + head] + dt[head]
L2144:
(W)     mul (1|M0)               acc0.0<1>:d   r33.5<0;1,0>:d    r2.12<0;1,0>:uw  {I@3}
(W)     mach (1|M0)              r3.0<1>:d     r33.5<0;1,0>:d    r2.6<0;1,0>:d   
(W)     add (1|M0)               r33.6<1>:d    r3.0<0;1,0>:d     r31.0<0;1,0>:d   {Compacted,I@1}
(W)     shl (1|M0)               r4.0<1>:d     r33.6<0;1,0>:d    2:w               {Compacted,I@1}
(W)     shr (1|M0)               r4.1<1>:ud    r33.6<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r5.0<1>:ud    r4.0<0;1,0>:ud    r31.6<0;1,0>:ud  {AccWrEn,I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$11.src}
(W)     mov (1|M0)               r8.0<2>:f     r5.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r6.0<0;0>:ud      r4.1<0;0>:ud      r31.7<0>:ud      {I@1}
(W)     send.ugm (1|M0)          r7       r8      null:0  0x0            0x02108580           {A@1,$13} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        sync.nop                             null                             {Compacted,$13.dst}
(W)     add (1|M0)               r33.7<1>:f    r7.0<0;1,0>:f     r35.0<0;1,0>:f   {Compacted,$11.dst}
(W)     cmp (16|M0)   (gt)f1.0   null<1>:f     r33.7<0;1,0>:f    20.0:f               {F@1}
(f1.0)  goto (16|M0)                         L2400                  L2400                
// biased <= 20: softplus = log2(1 + exp2(biased * log2 e)) * ln 2
L2328:
(W)     mul (1|M0)               r3.0<1>:f     r33.7<0;1,0>:f    1.442695e+00:f              
(W)     math.exp (1|M0)          r4.0<1>:f     r3.0<0;1,0>:f                    {@1,$14}
(W)     add (1|M0)               r5.0<1>:f     r4.0<0;1,0>:f     1.0:f               {Compacted,$14.dst}
(W)     math.log (1|M0)          r6.0<1>:f     r5.0<0;1,0>:f                    {@1,$15}
(W)     mul (1|M0)               r33.7<1>:f    r6.0<0;1,0>:f     6.931472e-01:f               {$15.dst}
// decay = exp2((softplus * log2 e) * a[head]) (r35.1); delta = deltas[(t*heads + head)*128 + row] (r43)
L2400:
        join (16|M0)                         L3064                                
L2416:
(W)     shl (1|M0)               r5.0<1>:d     r33.6<0;1,0>:d    7:w               {Compacted}
(W)     mul (1|M0)               r3.0<1>:f     r33.7<0;1,0>:f    1.442695e+00:f               {F@1}
(W)     add3 (1|M0)              r6.0<1>:d     r5.0<0;0>:d       r31.1<0;0>:d      r31.2<0>:d       {I@1}
        sync.nop                             null                             {Compacted,$12.dst}
(W)     mul (1|M0)               r4.0<1>:f     r3.0<0;1,0>:f     r39.0<0;1,0>:f   {Compacted,F@1}
(W)     shl (1|M0)               r6.1<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shr (1|M0)               r8.0<1>:ud    r6.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r6.1<0;1,0>:ud    r33.1<0;1,0>:ud  {AccWrEn,I@2}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.exp (1|M0)          r35.1<1>:f    r4.0<0;1,0>:f                    {$0}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r33.5<0;1,0>:d    r31.8<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r33.5<0;1,0>:d    r31.4<0;1,0>:d  
(W)     mov (1|M0)               r12.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@4}
        sync.nop                             null                             {Compacted,$0.src}
(W)     add (1|M0)               r4.0<1>:d     r31.5<0;1,0>:d    r3.0<0;1,0>:d    {Compacted,I@1}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r8.0<0;0>:ud      r33.2<0>:ud     
        or (16|M0)               r124.0<1>:d   r4.0<0;1,0>:d     r58.0<1;1,0>:d   {Compacted,I@2}
(W)     send.ugm (1|M0)          r43      r12     null:0  0x0            0x02108580           {A@1,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mov (1|M0)               r35.2<1>:d    0:w                              
// p loop: s[p] = s[p] * decay + x[k_at + 16*p] * delta, with k_at = t*channels + key + key_heads*128 + lane;
// the state register is addressed indirectly through a0
L2656:
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r6.0<1>:d     r35.2<0;1,0>:d    4:w               {Compacted,I@1}
(W)     mul (1|M0)               r3.0<1>:uw    r35.4<0;1,0>:uw   0x40:uw              {Compacted}
        add (16|M0)              r8.0<1>:d     r124.0<1;1,0>:d   r6.0<0;1,0>:d    {Compacted,I@2}
        shl (16|M0)              r10.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$1.src}
        addc (8|M0)              r12.0<1>:ud   r10.0<1;1,0>:ud   r33.3<0;1,0>:ud  {AccWrEn,Compacted,I@1}
        shr (16|M0)              r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r11.0<1;1,0>:ud   r33.3<0;1,0>:ud  {AccWrEn}
        add3 (8|M0)              r15.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r33.4<0>:ud      {I@2}
        mov (8|M8)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r15.0<2>:d    r12.0<1;1,0>:d                  
        add3 (8|M8)              r17.1<2>:ud   r20.0<1;0>:ud     r9.0<1;0>:ud      r33.4<0>:ud      {I@2}
        mov (8|M8)               r17.0<2>:d    r13.0<1;1,0>:d                  
(W)     add (1|M0)               a0.0<1>:uw    r3.0<0;1,0>:uw    0xD80:uw              {A@1}
// load x[k_at + 16*p]
        send.ugm (16|M0)         r22      r15     null:0  0x0            0x08200580           {A@2,$10} // wr:4+0, rd:2; load.ugm.d32.a64
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r35.2<0;1,0>:ud   0x7:uw             
        mov (16|M0)              r4.0<1>:ud    r[a0.0]<1;1,0>:ud               
(W)     mul (1|M0)               r3.0<1>:uw    r35.4<0;1,0>:uw   0x40:uw              {Compacted}
(W)     add (1|M0)               a0.0<1>:uw    r3.0<0;1,0>:uw    0xD80:uw              {A@1}
        sync.nop                             null                             {Compacted,$10.dst}
// x * delta, then the fused multiply-add with s * decay, stored back into the indirect register
        mul (16|M0)              acc0.0<1>:f   r22.0<1;1,0>:f    r43.0<0;1,0>:f   {Compacted,$1.dst}
        mad (16|M0)              r6.0<1>:f     acc0.0<1;0>:f     r4.0<1;0>:f       r35.1<0>:f       {Compacted}
        mov (16|M0)              r[a0.0]<1>:ud  r6.0<1;1,0>:ud                  {F@1}
(~f0.1) goto (16|M0)                         L3000                  L3000                
L2968:
(W)     add (1|M0)               r35.2<1>:d    r35.2<0;1,0>:d    1:w              
(W)     jmpi                                 L2656                                
// next token
L3000:
        join (16|M0)                         L3064                                
L3016:
(W)     add (1|M0)               r33.5<1>:d    r33.5<0;1,0>:d    1:w              
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r33.5<0;1,0>:ud   r33.0<0;1,0>:ud  {I@1}
(f0.0)  goto.b (16|M0)                       L3064                  L2144                
L3064:
        join (16|M0)                         L3176                                
L3080:
        mov (16|M0)              r64.0<1>:ud   r108.0<1;1,0>:ud                
        mov (16|M0)              r70.0<1>:ud   r110.0<1;1,0>:ud                
        mov (16|M0)              r76.0<1>:ud   r112.0<1;1,0>:ud                
        mov (16|M0)              r82.0<1>:ud   r114.0<1;1,0>:ud                
        mov (16|M0)              r88.0<1>:f    r116.0<1;1,0>:f                  {Compacted}
        mov (16|M0)              r94.0<1>:f    r118.0<1;1,0>:f                  {Compacted}
        mov (16|M0)              r100.0<1>:f   r120.0<1;1,0>:f                  {Compacted}
        mov (16|M0)              r106.0<1>:f   r122.0<1;1,0>:f                  {Compacted}
L3176:
        join (16|M0)                         L3192                                
// Store the eight state values back: state[base + p*16] = s[p]
L3192:
(W)     mov (8|M0)               r127.0<1>:f   r27.0<1;1,0>:f                   {Compacted}
        sync.nop                             null                             {Compacted,I@5}
        sync.nop                             null                             {Compacted,$2.dst}
        send.ugm (16|M0)         null     r60     r64:2   0x0            0x08000584           {$11} // wr:4+2, rd:0; store.ugm.d32.a64
        sync.nop                             null                             {Compacted,I@4}
        sync.nop                             null                             {Compacted,$3.dst}
        send.ugm (16|M0)         null     r66     r70:2   0x0            0x08000584           {$12} // wr:4+2, rd:0; store.ugm.d32.a64
        sync.nop                             null                             {Compacted,I@3}
        sync.nop                             null                             {Compacted,$4.dst}
        send.ugm (16|M0)         null     r72     r76:2   0x0            0x08000584           {$13} // wr:4+2, rd:0; store.ugm.d32.a64
        sync.nop                             null                             {Compacted,I@2}
        sync.nop                             null                             {Compacted,$5.dst}
        send.ugm (16|M0)         null     r78     r82:2   0x0            0x08000584           {$14} // wr:4+2, rd:0; store.ugm.d32.a64
        sync.nop                             null                             {Compacted,$6.dst}
        send.ugm (16|M0)         null     r84     r88:2   0x0            0x08000584           {A@5,$15} // wr:4+2, rd:0; store.ugm.d32.a64
        sync.nop                             null                             {Compacted,$7.dst}
        send.ugm (16|M0)         null     r90     r94:2   0x0            0x08000584           {A@4,$0} // wr:4+2, rd:0; store.ugm.d32.a64
        sync.nop                             null                             {Compacted,$8.dst}
        send.ugm (16|M0)         null     r96     r100:2  0x0            0x08000584           {A@3,$1} // wr:4+2, rd:0; store.ugm.d32.a64
        sync.nop                             null                             {Compacted,$9.dst}
        send.ugm (16|M0)         null     r102    r106:2  0x0            0x08000584           {A@2,$2} // wr:4+2, rd:0; store.ugm.d32.a64
// Exit: the thread ends.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
// Trailer after the thread ends: compiler marker words and illegal-instruction padding.
L3440:
(W)     mov (16|M0)              null<1>:ud    0xE60546D9:ud                             
(W)     mov (16|M0)              null<1>:ud    0x424A79FF:ud                             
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
