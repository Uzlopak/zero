// moe_group(routes, counts, order, starts, tokens, used, capacity): groups a batch's routes by expert. One work-group of
// one work-item per expert (local size = experts <= 1024), SIMD8. Tokens go in windows of 32 * words, words =
// min(2048 / experts, 8) (256 tokens at 256 experts). Per window: clear the SLM bitmap (bits, [expert][words]) and slot
// words (slots, [expert][4 * words], a nibble per token); mark: the work-items share the window's choices, choice (t, s)
// of expert e sets bit t of e's bitmap and puts s in nibble t of e's slot words (SLM atomic or); emit: each work-item
// walks its own bitmap in token order and appends (base + t) * used + slot to its list order[e * capacity ..]. Then
// counts[e], and starts[e] = exclusive scan of the counts rounded up to 8 (subgroup scan + SLM totals of the subgroups
// before). SLM: bits at 0, slots at 8 KB, totals at 40 KB (41472 bytes in all). Baseline ../moe_group.cl
// (`-cl-intel-greater-than-4GB-buffer-required`). Tokens: {$n} send scoreboard, {I@n}/{F@n}/{A@n} pipe distances.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x20:ud              {I@2}
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mad (1|M0)               r127.2<1>:ud  r127.2<0;0>:ud    r127.0<0;0>:uw    0x60:uw              {I@1}
(W)     mov (8|M0)               r4.0<1>:ud    r1.0<1;1,0>:ud                  
// send: per-thread payload (local ids) into r1.
(W)     send.dc0 (8|M0)          r1       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:uw              {$0.src}
// send: cross-thread payload into r3.
(W)     send.dc0 (8|M0)          r3       r127    null:0  0x0            0x021842FD           {A@1,$1} // wr:1h+0, rd:1; oword aligned block read x2
        nop                    
        nop                    
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                              {$1.src}
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
// send: cross-thread payload into r5 (r5.0 tokens, r5.1 used, r5.2 capacity, r5.3 local size = experts).
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x021842FD           {A@1,$2} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r30.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
// words = min(2048 / experts, 8): unsigned division through the float reciprocal with a correction step; the
// compiler's guard for experts == 0 takes 8.
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r5.3<0;1,0>:d     0:w               {A@1}
(~f0.1) goto (8|M0)                          L368                  L368                
L336:
(W)     mov (1|M0)               r31.0<1>:d    8:w                              
        goto (8|M0)                          L368                  L728                
L368:
        join (8|M0)                          L728                                
L384:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r5.6<1>:f     r5.3<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r10.0<1>:f    0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r9.0<1>:f     r5.6<0;1,0>:f                    {@2,$3}
(W)     mov (1|M0)               r8.0<1>:f     0x800:uw                             
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mad (1|M0)               r11.0<1>:f    r9.0<0;0>:f       r10.0<0;0>:f      r9.0<0>:f        {Compacted,F@2}
(W)     mov (1|M0)               r6.0<1>:ud    r5.6<0;1,0>:f                   
(W)     mov (1|M0)               r13.0<1>:ud   r8.0<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r12.0<1>:f    r8.0<0;1,0>:f     r11.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r7.0<1>:d     r5.3<0;1,0>:d     -r6.0<0;1,0>:d   {Compacted,I@2}
(W)     add (1|M0)               r7.1<1>:d     -r13.0<0;1,0>:d   2048:w               {I@2}
(W)     mov (1|M0)               r14.0<1>:ud   r12.0<0;1,0>:f                   {F@1}
(W)     mov (1|M0)               r16.0<1>:f    r7.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r16.1<1>:f    r7.1<0;1,0>:ud                   {Compacted,I@2}
(W)     mov (1|M0)               r18.0<1>:f    r14.0<0;1,0>:ud                  {Compacted,I@1}
(W)     mad (1|M0)               r19.0<1>:f    r8.0<0;0>:f       r18.0<0;0>:f      -r5.6<0>:f       {Compacted,F@1}
(W)     mad (1|M0)               r20.0<1>:f    r16.1<0;0>:f      r18.0<0;0>:f      -r16.0<0>:f      {Compacted}
(W)     add (1|M0)               r21.0<1>:f    r19.0<0;1,0>:f    r20.0<0;1,0>:f   {Compacted,F@1}
(W)     mul (1|M0)               r22.0<1>:f    r11.0<0;1,0>:f    r21.0<0;1,0>:f   {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r23.0<1>:ud   r22.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r24.0<1>:d    r23.0<0;1,0>:d    r14.0<0;1,0>:d   {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r24.0<0;1,0>:d    r5.6<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r25.0<1>:d    r24.0<0;1,0>:d    r5.3<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r26.0<1>:d    -r25.0<0;1,0>:d   2048:w               {I@1}
(W)     cmp (1|M0)    (ge)f0.1   r28.0<1>:ud   r26.0<0;1,0>:ud   r5.3<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r29.0<1>:d    r23.0<0;0>:d      r14.0<0;0>:d      -r28.0<0>:d      {I@1}
(W)     sel (1|M0)    (lt)f0.0   r31.0<1>:ud   r29.0<0;1,0>:ud   0x8:uw              {I@1}
L728:
        join (8|M0)                          L744                                
L744:
// No tokens: skip the windows and go to the counts and the scan.
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r5.0<0;1,0>:d     0:w              
(W)     mov (1|M0)               r31.1<1>:d    r4.4<0;1,0>:d                   
(W)     mov (1|M0)               r31.2<1>:d    r4.5<0;1,0>:d                   
        mov (8|M0)               r32.0<1>:d    r1.0<1;1,0>:uw                   {$0.dst}
(~f0.0) goto (8|M0)                          L856                  L856                
L824:
        mov (8|M0)               r33.0<1>:d    0:w                              
        goto (8|M0)                          L856                  L3512                
L856:
        join (8|M0)                          L3512                                
// Window loop setup: list = order + expert * capacity, count = 0, base = 0.
L872:
(W)     mul (8|M0)               acc0.0<1>:d   r5.2<0;1,0>:d     r32.0<2;1,0>:uw  {Compacted,I@5}
        mach (8|M0)              r34.0<1>:d    r5.2<0;1,0>:d     r32.0<1;1,0>:d   {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r5.3<0;1,0>:d     r31.0<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r35.0<1>:d    r5.3<0;1,0>:d     r31.0<0;1,0>:d   {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r31.0<0;1,0>:d    r32.0<2;1,0>:uw  {Compacted}
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r35.0<0;1,0>:ud   r32.0<1;1,0>:ud  {I@2}
        mach (8|M0)              r36.0<1>:d    r31.0<0;1,0>:d    r32.0<1;1,0>:d   {Compacted}
(W)     shl (1|M0)               r31.4<1>:d    r35.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r31.3<1>:d    r31.0<0;1,0>:d    5:w               {Compacted}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r5.3<0;1,0>:ud    0x800:uw             
(W)     mov (1|M0)               r31.5<1>:d    r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r31.6<1>:d    r4.1<0;1,0>:d                   
(W)     mov (1|M0)               r31.7<1>:d    0:w                              
        mov (8|M0)               r33.0<1>:d    0:w                              
        shl (8|M0)               r37.0<1>:d    r36.0<1;1,0>:d    4:w               {Compacted,I@7}
(W)     mov (1|M0)               r35.7<1>:uw   f0.0<0;1,0>:uw                  
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r31.4<0;1,0>:ud   r32.0<1;1,0>:ud  {I@7}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r5.1<0;1,0>:d     0:w              
// Window loop top: entries = min(window, tokens - base) * used.
L1088:
(W)     add (1|M0)               r2.0<1>:d     r5.0<0;1,0>:d     -r31.7<0;1,0>:d  {Compacted,I@6}
(W)     mov (1|M0)               f1.1<1>:uw    r35.7<0;1,0>:uw                  {I@4}
        sync.nop                             null                             {Compacted,$1.dst}
        sync.nop                             null                             {Compacted,$4.src}
(W)     sel (1|M0)    (lt)f0.0   r3.0<1>:ud    r31.3<0;1,0>:ud   r2.0<0;1,0>:ud   {I@2}
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r5.2<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r38.0<1>:d    r3.0<0;1,0>:d     r5.1<0;1,0>:d    {Compacted}
// Clear this work-item's share of bits (stride experts).
(~f1.1) goto (8|M0)                          L1320                  L1320                
L1176:
        mov (8|M0)               r39.0<1>:d    r32.0<1;1,0>:d                  
L1192:
        add (8|M0)               r40.0<1>:d    r39.0<1;1,0>:d    r5.3<0;1,0>:d    {Compacted,I@1}
        shl (8|M0)               r2.0<1>:d     r39.0<1;1,0>:d    2:w               {Compacted,$7.src}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r40.0<1;1,0>:ud   r35.0<0;1,0>:ud  {I@2}
        mov (8|M0)               r3.0<1>:d     0:w                              
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     268435456:d               {I@3}
// send: bits[w] = 0.
        send.slm (8|M0)          null     r2      r3:1    0x0            0x02000504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32.a32
(~f1.1) goto (8|M0)                          L1320                  L1320                
L1288:
        mov (8|M0)               r39.0<1>:d    r40.0<1;1,0>:d                  
(W)     jmpi                                 L1192                                
L1320:
        join (8|M0)                          L3512                                
L1336:
// Clear this work-item's share of slots.
(~f0.1) goto (8|M0)                          L1504                  L1504                
L1352:
        mov (8|M0)               r41.0<1>:d    r32.0<1;1,0>:d                  
L1368:
        add (8|M0)               r42.0<1>:d    r41.0<1;1,0>:d    r5.3<0;1,0>:d    {Compacted,I@1}
        sync.nop                             null                             {Compacted,$8.src}
        shl (8|M0)               r2.0<1>:d     r41.0<1;1,0>:d    2:w               {Compacted,$7.src}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r42.0<1;1,0>:ud   r31.4<0;1,0>:ud  {I@2}
        mov (8|M0)               r3.0<1>:d     0:w                              
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     268443648:d               {I@3}
// send: slots[w] = 0.
        send.slm (8|M0)          null     r2      r3:1    0x0            0x02000504           {A@1,$8} // wr:1+1, rd:0; store.slm.d32.a32
(~f1.1) goto (8|M0)                          L1504                  L1504                
L1472:
        mov (8|M0)               r41.0<1>:d    r42.0<1;1,0>:d                  
(W)     jmpi                                 L1368                                
L1504:
        join (8|M0)                          L3512                                
L1520:
        sync.allrd                           ($7,$8)                
// send: SLM fence, then the barrier: the clears land before any mark.
(W)     send.slm (1|M0)          r2       r30     null:0  0x0            0x0210001F           {$9} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r30.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$9.dst}
// send: signal the barrier (waited on by the sync.bar below).
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$10} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r38.0<0;1,0>:ud   r32.0<1;1,0>:ud 
// Mark loop over i = expert, expert + experts, ... < entries.
(~f1.1) goto (8|M0)                          L2624                  L2624                
L1656:
        mov (8|M0)               r44.0<1>:d    r32.0<1;1,0>:d                  
L1672:
// t = i / used (unsigned division through the float reciprocal; used == 0 gives ~0), s = i - t * used.
(~f0.0) goto (8|M0)                          L1720                  L1720                
L1688:
        mov (8|M0)               r43.0<1>:d    -1:w                              
        goto (8|M0)                          L1720                  L2080                
L1720:
        join (8|M0)                          L2080                                
L1736:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r5.6<1>:f     r5.1<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r10.0<1>:f    0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r9.0<1>:f     r5.6<0;1,0>:f                    {@2,$12}
        sync.nop                             null                             {Compacted,$11.src}
        mov (8|M0)               r8.0<1>:f     r44.0<1;1,0>:ud                  {Compacted,I@6}
        sync.nop                             null                             {Compacted,$12.dst}
(W)     mad (1|M0)               r11.0<1>:f    r9.0<0;0>:f       r10.0<0;0>:f      r9.0<0>:f        {Compacted,F@2}
(W)     mov (1|M0)               r6.0<1>:ud    r5.6<0;1,0>:f                   
        sync.nop                             null                             {Compacted,$6.src}
        mov (8|M0)               r13.0<1>:ud   r8.0<1;1,0>:f                    {F@2}
        mul (8|M0)               r12.0<1>:f    r8.0<1;1,0>:f     r11.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r7.0<1>:d     r5.1<0;1,0>:d     -r6.0<0;1,0>:d   {Compacted,I@2}
        add (8|M0)               r13.0<1>:d    r44.0<1;1,0>:d    -r13.0<1;1,0>:d  {Compacted,I@2}
        sync.nop                             null                             {Compacted,$5.src}
        mov (8|M0)               r14.0<1>:ud   r12.0<1;1,0>:f                   {F@1}
(W)     mov (1|M0)               r16.0<1>:f    r7.0<0;1,0>:ud                   {Compacted,I@3}
        mov (8|M0)               r17.0<1>:f    r13.0<1;1,0>:ud                  {Compacted,I@2}
        mov (8|M0)               r22.0<1>:f    r14.0<1;1,0>:ud                  {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   r8.0<1;0>:f       r22.0<1;0>:f      -r5.6<0>:f       {Compacted,F@1}
        mad (8|M0)               acc1.0<1>:f   r17.0<1;0>:f      r22.0<1;0>:f      -r16.0<0>:f      {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r26.0<1>:f    r11.0<0;1,0>:f    acc0.0<1;1,0>:f 
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        mov (8|M0)               r27.0<1>:ud   r26.0<1;1,0>:f                   {A@1}
        add (8|M0)               r28.0<1>:d    r27.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r28.0<1;1,0>:d    r5.2<0;1,0>:uw   {Compacted,I@1}
        mach (8|M0)              r28.0<1>:d    r28.0<1;1,0>:d    r5.1<0;1,0>:d    {Compacted}
        add (8|M0)               r28.0<1>:d    r44.0<1;1,0>:d    -r28.0<1;1,0>:d  {Compacted,I@1}
        cmp (8|M0)    (ge)f1.1   r29.0<1>:ud   r28.0<1;1,0>:ud   r5.1<0;1,0>:ud   {I@1}
        add3 (8|M0)              r43.0<1>:d    r27.0<1;0>:d      r14.0<1;0>:d      -r29.0<1>:d      {I@1}
L2080:
        join (8|M0)                          L2624                                
// The 64-bit address of routes[(base + t) * 2 * used + s].
L2096:
        sync.nop                             null                             {Compacted,$11.src}
        add (8|M0)               r8.0<1>:d     r31.7<0;1,0>:d    r43.0<1;1,0>:d   {Compacted,I@2}
(W)     mul (8|M0)               acc0.0<1>:d   r43.0<1;1,0>:d    r5.2<0;1,0>:uw   {Compacted}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     1:w               {Compacted,I@2}
        mach (8|M0)              r2.0<1>:d     r43.0<1;1,0>:d    r5.1<0;1,0>:d    {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r8.0<1;1,0>:d     r5.2<0;1,0>:uw   {Compacted,I@2}
        mach (8|M0)              r8.0<1>:d     r8.0<1;1,0>:d     r5.1<0;1,0>:d    {Compacted}
        add (8|M0)               r45.0<1>:d    r44.0<1;1,0>:d    -r2.0<1;1,0>:d   {Compacted,I@3}
        add3 (8|M0)              r8.0<1>:d     r8.0<1;0>:d       r44.0<1;0>:d      -r2.0<1>:d       {I@2}
        shl (8|M0)               r9.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        addc (8|M0)              r10.0<1>:ud   r9.0<1;1,0>:ud    r31.5<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$5.src}
        add3 (8|M0)              r15.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r31.6<0>:ud      {I@1}
        mov (8|M0)               r15.0<2>:d    r10.0<1;1,0>:d                  
// send: load the chosen expert e.
        send.ugm (8|M0)          r46      r15     null:0  0x0            0x04100580           {A@1,$13} // wr:2+0, rd:1; load.ugm.d32.a64
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r46.0<1;1,0>:ud   r5.3<0;1,0>:ud   {$13.dst}
// Skip an index past the experts.
(~f1.1) goto (8|M0)                          L2536                  L2536                
L2296:
(W)     mul (8|M0)               acc0.0<1>:d   r46.0<1;1,0>:d    r31.0<0;1,0>:uw  {Compacted}
        shr (8|M0)               r3.0<1>:ud    r43.0<1;1,0>:ud   5:w               {$10.src}
        mach (8|M0)              r2.0<1>:d     r46.0<1;1,0>:d    r31.0<0;1,0>:d   {Compacted}
        shr (8|M0)               r6.0<1>:ud    r43.0<1;1,0>:ud   1:w              
        shl (8|M0)               r7.0<1>:d     r43.0<1;1,0>:d    2:w               {Compacted,$6.src}
        add (8|M0)               r3.0<1>:d     r2.0<1;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@3}
        and (8|M0)               r8.0<1>:d     r43.0<1;1,0>:d    31:w               {Compacted}
(W)     mov (1|M0)               r9.0<1>:hf    0x1:hf                             
(W)     mov (1|M0)               r12.0<1>:f    2.52682e-29:f                              
        and (8|M0)               acc0.0<1>:d   r6.0<1;1,0>:d     2147483644:d               {I@4}
        shl (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     4:w               {Compacted}
        and (8|M0)               acc2.0<1>:d   r7.0<1;1,0>:d     28:w               {Compacted,I@5}
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@5}
        shl (8|M0)               r8.0<1>:d     r9.0<0;1,0>:w     r8.0<1;1,0>:d    {A@2}
        add3 (8|M0)              r13.0<1>:d    r2.0<1;0>:d       acc0.0<1;0>:d     r12.0<0>:d       {A@1}
        shl (8|M0)               r7.0<1>:d     r45.0<1;1,0>:d    acc2.0<1;1,0>:d 
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     268435456:d               {I@4}
// send: atomic or of bit t % 32 into bits[e * words + t / 32].
        send.slm (8|M0)          null     r3      r8:1    0x0            0x02000519           {A@1,$11} // wr:1+1, rd:0; atomic_or.slm.d32.a32
// send: atomic or of s << 4 * (t % 8) into slots[e * words * 4 + t / 8].
        send.slm (8|M0)          null     r13     r7:1    0x0            0x02000519           {$6} // wr:1+1, rd:0; atomic_or.slm.d32.a32
L2536:
        join (8|M0)                          L2624                                
L2552:
        add (8|M0)               r47.0<1>:d    r44.0<1;1,0>:d    r5.3<0;1,0>:d    {Compacted}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r47.0<1;1,0>:ud   r38.0<0;1,0>:ud  {I@1}
// Next i; loop back while i < entries.
(~f1.1) goto (8|M0)                          L2624                  L2624                
L2592:
        mov (8|M0)               r44.0<1>:d    r47.0<1;1,0>:d                  
(W)     jmpi                                 L1672                                
L2624:
        join (8|M0)                          L3512                                
L2640:
// send: SLM fence and barrier: every mark lands before the emit.
(W)     send.slm (1|M0)          r2       r30     null:0  0x0            0x0210001F           {$14} // wr:1+0, rd:1; fence.slm.none.group
        sync.nop                             null                             {Compacted,$11.src}
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$10.src}
(W)     mov (2|M0)               r3.10<1>:ub   r30.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$14.dst}
// send: signal the barrier.
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$15} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
// Emit: for each of this expert's bitmap words.
(f1.0)  goto (8|M0)                          L3360                  L3360                
L2752:
(W)     mov (1|M0)               r35.1<1>:d    0:w                              
L2768:
        add (8|M0)               acc0.0<1>:d   r36.0<1;1,0>:d    r35.1<0;1,0>:d   {I@1}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w              
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     268435456:d               {I@1}
// send: load bits[expert * words + w] (the mask).
        send.slm (8|M0)          r48      r2      null:0  0x0            0x02100500           {A@1,$0} // wr:1+0, rd:1; load.slm.d32.a32
        cmp (8|M0)    (eq)f1.1   null<1>:d     r48.0<1;1,0>:d    0:w               {$0.dst}
// An empty mask skips to the next word.
(f1.1)  goto (8|M0)                          L3304                  L3304                
L2864:
(W)     shl (1|M0)               r35.2<1>:d    r35.1<0;1,0>:d    5:w              
// For each set bit, lowest first: t = 32 * w + ctz(mask), mask &= mask - 1.
L2880:
        bfrev (8|M0)             r2.0<1>:d     r48.0<1;1,0>:d                  
(W)     mov (1|M0)               r12.0<1>:f    2.52682e-29:f                              
        lzd (8|M0)               r8.0<1>:ud    r2.0<1;1,0>:ud                   {I@1}
        add (8|M0)               r25.0<1>:d    r48.0<1;1,0>:d    -1:w               {Compacted}
        add (8|M0)               r10.0<1>:d    r35.2<0;1,0>:d    r8.0<1;1,0>:d    {Compacted,I@2}
        add3 (8|M0)              r11.0<1>:d    r31.7<0;0>:d      r35.2<0;0>:d      r8.0<1>:d       
        shr (8|M0)               r10.0<1>:ud   r10.0<1;1,0>:ud   1:w               {I@2}
(W)     mul (8|M0)               acc0.0<1>:d   r11.0<1;1,0>:d    r5.2<0;1,0>:uw   {Compacted,I@2}
        and (8|M0)               acc2.0<1>:d   r10.0<1;1,0>:d    2147483644:d               {I@2}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted}
        add3 (8|M0)              r10.0<1>:d    acc2.0<1;0>:d     r37.0<1;0>:d      r12.0<0>:d       {F@1}
        mach (8|M0)              r11.0<1>:d    r11.0<1;1,0>:d    r5.1<0;1,0>:d    {Compacted}
// send: load the slot word slots[expert * words * 4 + t / 8]; the slot is nibble t % 8.
        send.slm (8|M0)          r13      r10     null:0  0x0            0x02100500           {A@2,$2} // wr:1+0, rd:1; load.slm.d32.a32
        addc (8|M0)              r15.0<1>:ud   r34.0<1;1,0>:ud   r33.0<1;1,0>:ud  {AccWrEn,Compacted}
        and (8|M0)               acc2.0<1>:d   r8.0<1;1,0>:d     28:w               {Compacted}
        shl (8|M0)               r16.0<1>:d    r15.0<1;1,0>:d    2:w               {Compacted,I@2}
        shl (8|M0)               r17.0<1>:d    acc0.0<1;1,0>:d   2:w              
        shr (8|M0)               r15.0<1>:ud   r15.0<1;1,0>:ud   30:w              
        addc (8|M0)              r18.0<1>:ud   r16.0<1;1,0>:ud   r31.1<0;1,0>:ud  {AccWrEn,Compacted,I@3}
        shr (8|M0)               r13.0<1>:ud   r13.0<1;1,0>:ud   acc2.0<1;1,0>:d  {$2.dst}
        and (8|M0)    (eq)f1.1   r48.0<1>:d    r48.0<1;1,0>:d    r25.0<1;1,0>:d  
        or (8|M0)                r17.0<1>:d    r17.0<1;1,0>:d    r15.0<1;1,0>:d   {Compacted,I@4}
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        and (8|M0)               acc0.0<1>:d   r13.0<1;1,0>:d    15:w               {Compacted,I@4}
        add (8|M0)               r49.0<1>:d    r33.0<1;1,0>:d    1:w               {Compacted}
        sync.nop                             null                             {Compacted,$5.src}
        add3 (8|M0)              r23.1<2>:ud   r22.0<1;0>:ud     r17.0<1;0>:ud     r31.2<0>:ud      {I@3}
        add (8|M0)               r14.0<1>:d    r11.0<1;1,0>:d    acc0.0<1;1,0>:d 
        mov (8|M0)               r23.0<2>:d    r18.0<1;1,0>:d                  
        mov (8|M0)               r33.0<1>:f    r49.0<1;1,0>:f                   {Compacted,I@4}
// send: store list[count++] = (base + t) * used + slot.
        send.ugm (8|M0)          null     r23     r14:1   0x0            0x04000584           {A@1,$5} // wr:2+1, rd:0; store.ugm.d32.a64
// Next set bit.
(f1.1)  goto (8|M0)                          L3304                  L3304                
L3272:
        mov (8|M0)               r33.0<1>:d    r49.0<1;1,0>:d                   {F@1}
(W)     jmpi                                 L2880                                
L3304:
        join (8|M0)                          L3360                                
L3320:
(W)     add (1|M0)               r35.1<1>:d    r35.1<0;1,0>:d    1:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r35.1<0;1,0>:ud   r31.0<0;1,0>:ud  {I@1}
// Next bitmap word.
(f1.1)  goto.b (8|M0)                        L3360                  L2768                
L3360:
        join (8|M0)                          L3512                                
L3376:
// send: SLM fence and barrier: the next window clears only after every emit has read its words.
(W)     send.slm (1|M0)          r2       r30     null:0  0x0            0x0210001F           {$3} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$15.src}
(W)     mov (2|M0)               r3.10<1>:ub   r30.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$3.dst}
// send: signal the barrier.
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$4} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     add (1|M0)               r31.7<1>:d    r31.7<0;1,0>:d    r31.3<0;1,0>:d  
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r31.7<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
// Next window while base < tokens.
(f1.1)  goto.b (8|M0)                        L3512                  L1088                
L3512:
        join (8|M0)                          L3528                                
// After the windows: counts[expert] = count, rounded = (count + 7) & ~7, and the subgroup's exclusive scan of
// rounded (the lane-shifted partial sums below).
L3528:
        shl (8|M0)               r50.0<1>:d    r32.0<1;1,0>:d    2:w               {Compacted}
        add (8|M0)               r8.0<1>:d     r33.0<1;1,0>:d    7:w               {Compacted,$11.src}
        sync.allrd                           ($7,$8)                
        addc (8|M0)              r2.0<1>:ud    r4.2<0;1,0>:ud    r50.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
        and (8|M0)               r51.0<1>:d    r8.0<1;1,0>:d     -8:w               {Compacted,I@2}
(W)     mov (8|M0)               r9.0<1>:d     0:w                              
        sync.allrd                           ($4,$10,$15)                
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$1.dst}
        mov (8|M0)               r9.0<1>:f     r51.0<1;1,0>:f                   {Compacted,A@2}
(W)     mul (1|M0)               acc0.0<1>:d   r5.4<0;1,0>:d     r5.6<0;1,0>:uw  
(W)     mach (1|M0)              r11.0<1>:d    r5.4<0;1,0>:d     r5.3<0;1,0>:d   
(W)     mov (1|M0)               r10.0<1>:d    0:w                              
(W)     mov (4|M0)               r10.1<1>:d    r9.0<1;1,0>:d                    {F@1}
(W)     mov (2|M0)               r10.5<1>:d    r9.4<1;1,0>:d                   
(W)     mov (1|M0)               r10.7<1>:d    r9.6<0;1,0>:d                   
(W)     mul (1|M0)               acc0.0<1>:d   r11.0<0;1,0>:d    r5.10<0;1,0>:uw  {Compacted,I@5}
(W)     add (4|M0)               r10.1<2>:d    r10.0<2;1,0>:d    r10.1<2;1,0>:d   {I@2}
(W)     mach (1|M0)              r54.0<1>:d    r11.0<0;1,0>:d    r5.5<0;1,0>:d    {Compacted}
(W)     add (2|M0)               r10.2<4>:d    r10.2<4;1,0>:d    r10.1<4;1,0>:d   {I@2}
(W)     and (1|M0)               r38.5<1>:d    r54.0<0;1,0>:d    7:w               {Compacted,I@2}
(W)     add (2|M0)               r10.3<4>:d    r10.3<4;1,0>:d    r10.1<4;1,0>:d   {I@2}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r38.5<0;1,0>:d    0:w               {I@2}
(W)     mov (1|M0)               r35.12<2>:b   r30.8<0;1,0>:b                  
        add (8|M0)               r6.1<2>:ud    r3.0<1;1,0>:ud    r4.3<0;1,0>:ud   {$6.src}
(W)     add (4|M0)               r10.4<1>:d    r10.3<0;1,0>:d    r10.4<1;1,0>:d   {I@4}
        mov (8|M0)               r6.0<2>:d     r2.0<1;1,0>:d                   
(W)     mov (8|M0)               r53.0<1>:w    0x76543210:v                              
// send: store counts[expert].
        send.ugm (8|M0)          null     r6      r33:1   0x0            0x04000584           {A@2,$9} // wr:2+1, rd:0; store.ugm.d32.a64
(W)     mov (1|M0)               r35.4<1>:d    r35.12<0;1,0>:ub                
        mov (8|M0)               r52.0<1>:f    r10.0<1;1,0>:f                   {Compacted}
// Find the subgroup's last live lane, which holds the subgroup total.
(~f0.0) goto (8|M0)                          L3976                  L3976                
L3944:
(W)     mov (1|M0)               r35.5<1>:d    7:w                              
        goto (8|M0)                          L3976                  L4056                
L3976:
        join (8|M0)                          L4056                                
L3992:
(W)     add (1|M0)               r2.0<1>:d     r54.0<0;1,0>:d    7:w               {Compacted}
(W)     shr (1|M0)               r38.4<1>:ud   r2.0<0;1,0>:ud    3:w               {I@1}
(W)     add (2|M0)               r3.0<1>:d     r38.4<1;1,0>:d    -1:w               {Compacted,I@1}
(W)     cmp (1|M0)    (gt)f1.1   null<1>:ud    r3.0<0;1,0>:ud    r35.4<0;1,0>:ud  {I@1}
(W&~f1.1) sel (1|M0)             r35.5<1>:d    r3.1<0;1,0>:d     7:w              
L4056:
        join (8|M0)                          L4072                                
L4072:
        cmp (8|M0)    (eq)f1.0   null<1>:d     r35.5<0;1,0>:d    r53.0<1;1,0>:uw  {I@2}
// The last lane writes totals[subgroup] = within + rounded.
(~f1.0) goto (8|M0)                          L4168                  L4168                
L4104:
(W)     shl (1|M0)               r3.0<1>:d     r35.4<0;1,0>:d    2:w               {Compacted}
        add (8|M0)               r2.0<1>:d     r52.0<1;1,0>:d    r51.0<1;1,0>:d   {Compacted,F@1}
        sync.nop                             null                             {Compacted,$9.src}
(W)     or (1|M0)                r6.0<1>:d     r3.0<0;1,0>:d     0xA000:uw              {I@2}
        mov (8|M0)               r7.0<1>:f     r6.0<0;1,0>:f                    {Compacted,I@1}
// send: store totals[sg] in SLM.
        send.slm (8|M0)          null     r7      r2:1    0x0            0x02000504           {A@1,$10} // wr:1+1, rd:0; store.slm.d32.a32
L4168:
        join (8|M0)                          L4184                                
L4184:
        sync.nop                             null                             {Compacted,$10.src}
// send: SLM fence and barrier: every subgroup total lands before the sums.
(W)     send.slm (1|M0)          r2       r30     null:0  0x0            0x0210001F           {$11} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r30.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$11.dst}
// send: signal the barrier.
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$12} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     cmp (8|M0)    (eq)f0.1   null<1>:w     r35.12<0;1,0>:b   0:w              
// before = totals[0] + ... + totals[sg - 1].
(~f0.1) goto (8|M0)                          L4344                  L4344                
L4312:
(W)     mov (1|M0)               r35.6<1>:d    0:w                              
        goto (8|M0)                          L4344                  L4512                
L4344:
        join (8|M0)                          L4512                                
L4360:
(W)     mov (2|M0)               r53.4<1>:d    0:w                              
L4376:
(W)     shl (1|M0)               r2.0<1>:d     r53.4<0;1,0>:d    2:w               {Compacted,I@1}
(W)     add (1|M0)               r53.4<1>:d    r53.4<0;1,0>:d    1:w              
        sync.nop                             null                             {Compacted,$12.src}
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     0xA000:uw              {I@2}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r53.4<0;1,0>:ud   r35.4<0;1,0>:ud  {I@2}
        sync.nop                             null                             {Compacted,$9.src}
// send: load totals[s] (uniform address).
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$13} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     add (1|M0)               r53.5<1>:d    r53.5<0;1,0>:d    r6.0<0;1,0>:d    {$13.dst}
(W)     mov (1|M0)               r35.6<1>:d    r53.5<0;1,0>:d                   {I@1}
(f0.0)  goto.b (8|M0)                        L4512                  L4376                
L4512:
        join (8|M0)                          L4528                                
L4528:
        addc (8|M0)              r3.0<1>:ud    r4.6<0;1,0>:ud    r50.0<1;1,0>:ud  {AccWrEn,Compacted,$12.src}
        add (8|M0)               r2.0<1>:d     r35.6<0;1,0>:d    r52.0<1;1,0>:d   {Compacted,I@4}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$9.src}
(W)     mov (8|M0)               r127.0<1>:f   r30.0<1;1,0>:f                   {Compacted}
        add (8|M0)               r7.1<2>:ud    r6.0<1;1,0>:ud    r4.7<0;1,0>:ud   {I@1}
        mov (8|M0)               r7.0<2>:d     r3.0<1;1,0>:d                   
// send: store starts[expert] = before + within.
        send.ugm (8|M0)          null     r7      r2:1    0x0            0x04000584           {A@1,$14} // wr:2+1, rd:0; store.ugm.d32.a64
        sync.nop                             null                             {Compacted,F@1}
// send: end of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT} // wr:1+0, rd:0; end of thread
// Trailer after the thread ends: compiler marker words and illegal-instruction padding.
L4632:
(W)     mov (16|M0)              null<1>:ud    0x83E7E07E:ud                             
(W)     mov (16|M0)              null<1>:ud    0x6A8A61AA:ud                             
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
