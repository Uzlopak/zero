// moe_iq4xs_m(x, gate, up, routes, act, k, n, used, m): moe_iq4xs over m <= 4 tokens (the verify trunk):
// act[t][slot][r] = silu(gate_e[r] . x[t]) * (up_e[r] . x[t]), e = routes[t][slot]. Grid (n / 128, m * used);
// group y is token y / used's slot y % used. An expert several tokens route to is computed once, by the group of
// the first of them, for all of them: each 32-weight sub-block is decoded once and then taken into each token's
// sums in moe_iq4xs's order, so every result is bit-identical to moe_iq4xs on that token alone; the later tokens'
// groups for that expert leave. SIMD8, sixteen subgroups of eight rows, lane = row; interleaved IQ4_XS layout
// (1088 bytes per group of eight rows and 256-value block; see ../moe_iq4xs_m.cl).
// Source of truth (bootstrapped from ../moe_iq4xs_m.cl); stateless 64-bit addressing. The 256-byte private
// area holds xs_at[4], the x row pointer of each token the group computes (not a spill).
// Registers: r35 thread payload; arguments x r4.0-1, gate r4.2-3, up r4.4-5, routes r4.6-7 (copy r13.2/r13.1),
// act r5.0-1, k r5.2, n r5.3, used r5.4, m r5.5, private base r5.6-7; slot r15.1; t r15.5; own r15.4;
// expert r15.0; first r36.2; in[0..3] r39.0-3 (output rows token * used + slot); count r4.6; earlier r10.4.
// Main loop: g r4.5/r4.1, u r4.4/r36.5 (block pointers), b r36.4, j r5.2; gs[0..3] r82-r85, us[0..3] r86-r89;
// f1.0 / f0.1 / f0.0 = count > 1 / 2 / 3.
L0:
// Prologue (compiler boilerplate): the local ids and the arguments, by oword block reads.
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x20:ud              {I@2}
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mad (1|M0)               r127.2<1>:ud  r127.2<0;0>:ud    r127.0<0;0>:uw    0x60:uw              {I@1}
(W)     mov (8|M0)               r4.0<1>:ud    r1.0<1;1,0>:ud                  
// send: per-thread payload (local ids) into r1-r2.
(W)     send.dc0 (8|M0)          r1       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:uw              {$0.src}
// send: cross-thread payload, bytes 0-31, into r3.
(W)     send.dc0 (8|M0)          r3       r127    null:0  0x0            0x021842FD           {A@1,$1} // wr:1h+0, rd:1; oword aligned block read x2
        nop                    
        nop                    
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                              {$1.src}
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
// send: cross-thread payload, bytes 32-95 (pointers and the scalar arguments), into r4-r5.
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x021842FD           {A@1,$2} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r35.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
// SLM codebook: pairs[e] = (codebook(e & 15), codebook(e >> 4)) as half2 for e = local id and local id + 128.
(W)     and (1|M0)               r2.0<1>:ud    sr0.0<0;1,0>:ud   16383:w               {A@1}
(W)     and (1|M0)               r2.1<1>:ud    r2.0<0;1,0>:ud    63:w               {A@1}
(W)     asr (1|M0)               r2.2<1>:ud    r2.0<0;1,0>:ud    1:w              
(W)     mov (1|M0)               r2.3<1>:d     -64:w                              
(W)     mov (1|M0)               r3.2<1>:d     -8:w                               {$1.dst}
(W)     bfn.0xF8 (1|M0)          r2.0<1>:ud    r2.2<0;0>:ud      r2.3<0;0>:ud      r2.1<0>:ud       {I@2} // s0&s1|s2
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0x100:uw             
(W)     and (1|M0)               r3.0<1>:ud    r2.0<0;1,0>:ud    7:w               {I@2}
(W)     asr (1|M0)               r3.1<1>:ud    r2.0<0;1,0>:ud    1:w              
(W)     mov (1|M0)               r15.0<1>:d    r35.1<0;1,0>:d                  
(W)     bfn.0xF8 (1|M0)          r2.0<1>:ud    r3.1<0;0>:ud      r3.2<0;0>:ud      r3.0<0>:ud       {I@2} // s0&s1|s2
(W)     mov (1|M0)               r15.1<1>:d    r35.6<0;1,0>:d                  
(W)     mul (1|M0)               r15.2<1>:d    r2.0<0;1,0>:d     256:w               {Compacted,I@2}
(~f1.1) goto (8|M0)                          L1232                  L1232                
L520:
        and (8|M0)               r2.0<1>:w     r1.0<1;1,0>:w     15:w              
(W)     mov (1|M0)               r2.4<1>:f     5.310016e-16:f                              
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r2.0<1;1,0>:uw    0xC:uw              {I@1}
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r2.0<1;1,0>:uw    0x8:uw             
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r2.0<1;1,0>:uw    0x4:uw             
        shr (8|M0)               r6.0<1>:uw    r1.0<1;1,0>:uw    1:w              
(f0.0)  sel (8|M0)               r7.0<1>:d     r2.4<0;1,0>:d     1901675829:d               {F@1}
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0xC0:uw             
(W)     mov (1|M0)               r3.8<1>:hf    0x18:hf                             
(f1.0)  mov (8|M0)               r7.0<1>:f     0xF6EADDCF:f                               {I@2}
(f0.1)  mov (8|M0)               r7.0<1>:f     0xBFAD9881:f                              
(f0.0)  sel (8|M0)               r10.0<1>:d    r2.4<0;1,0>:d     1901675829:d              
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0x80:uw              {F@1}
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0x40:uw             
        shl (8|M0)               r3.0<1>:w     r1.0<1;1,0>:w     3:w              
        bfn.0x78 (8|M0)          r11.0<1>:uw   r6.0<1;0>:uw      r3.8<0;0>:w       24:w               // (~s0|~s1)^~s2
        bfn.0x78 (8|M0)          r8.0<1>:uw    r3.0<1;0>:uw      r3.8<0;0>:w       24:w               {I@2} // (~s0|~s1)^~s2
(f0.1)  mov (8|M0)               r10.0<1>:f    0xF6EADDCF:f                              
        sync.nop                             null                             {Compacted,$2.src}
        mov (8|M0)               r127.0<1>:d   r11.0<1;1,0>:uw                  {I@2}
(f0.0)  mov (8|M0)               r10.0<1>:f    0xBFAD9881:f                              
        shl (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     r8.0<1;1,0>:uw   {I@2}
        shl (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    r127.0<1;1,0>:d  {Compacted,A@1}
        asr (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     24:w               {Compacted,I@2}
        asr (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    24:w               {Compacted,I@2}
        mov (8|M0)               r9.0<1>:f     r7.0<1;1,0>:d                    {Compacted,I@2}
        mov (8|M0)               r8.0<1>:f     r10.0<1;1,0>:d                   {Compacted,I@1}
        mov (8|M0)               r124.0<1>:hf  r9.0<1;1,0>:f                    {F@2}
        mov (8|M0)               r7.0<2>:hf    r8.0<1;1,0>:f                    {F@2}
        shl (8|M0)               r8.0<1>:w     r1.0<1;1,0>:w     2:w               {F@1}
        mov (8|M0)               r2.1<2>:uw    r7.0<2;1,0>:uw                  
        mov (8|M0)               r2.0<2>:uw    r124.0<1;1,0>:uw                
        mov (8|M0)               r13.0<1>:ud   r8.0<1;1,0>:uw                   {I@3}
        mov (8|M0)               r12.8<1>:hf   r124.8<1;1,0>:hf                
        sync.nop                             null                             {Compacted,I@1}
// send: store.slm.d32: pairs[local id].
        send.slm (8|M0)          null     r13     r2:1    0x0            0x02000504           {$3} // wr:1+1, rd:0; store.slm.d32.a32
(~f0.1) goto (8|M0)                          L1232                  L1232                
L1056:
(W)     mov (1|M0)               r2.0<1>:f     5.310016e-16:f                               {$3.src}
        or (8|M0)                r7.0<1>:w     r8.0<1;1,0>:w     512:w              
(f0.0)  sel (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     1901675829:d               {F@1}
        mov (8|M0)               r9.0<2>:uw    r124.0<1;1,0>:uw                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   r127.0<1;1,0>:d 
        mov (8|M0)               r8.0<1>:ud    r7.0<1;1,0>:uw                   {I@4}
        shr (8|M0)               r3.0<1>:ud    r3.0<1;1,0>:ud    24:w               {I@2}
        mov (8|M0)               r6.0<2>:hf    r3.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r124.8<1>:uw  r6.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r9.1<2>:uw    r124.8<1;1,0>:uw                 {I@1}
// send: store.slm.d32: pairs[local id + 128].
        send.slm (8|M0)          null     r8      r9:1    0x0            0x02000504           {A@1,$4} // wr:1+1, rd:0; store.slm.d32.a32
L1232:
        join (8|M0)                          L1248                                
// SLM fence and workgroup barrier: the codebook pairs are written.
L1248:
        sync.nop                             null                             {Compacted,$3.src}
// send: SLM fence.
(W)     send.slm (1|M0)          r2       r35     null:0  0x0            0x0210001F           {$5} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r35.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$5.dst}
// send: signal the workgroup barrier.
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$6} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
// Slot y: t = y / used, own = y % used (by float reciprocal with the integer correction; used == 0 gives -1).
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r5.4<0;1,0>:d     0:w               {$2.dst}
(W)     shl (1|M0)               r6.0<1>:d     r15.0<0;1,0>:d    7:w               {Compacted}
(W)     shl (1|M0)               r6.1<1>:d     r35.8<0;1,0>:ub   3:w              
(W)     mov (8|M0)               r37.0<1>:w    0x76543210:v                              
(W)     add (1|M0)               r36.2<1>:d    r6.0<0;1,0>:d     r6.1<0;1,0>:d    {I@2}
(~f1.1) goto (8|M0)                          L1464                  L1464                
L1432:
(W)     mov (2|M0)               r15.4<1>:d    -1:w                              
        goto (8|M0)                          L1464                  L1880                
L1464:
        join (8|M0)                          L1880                                
L1480:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r2.0<1>:f     r5.4<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r3.4<1>:f     0xB4C00000:f                               {Compacted,$6.src}
(W)     math.inv (1|M0)          r3.3<1>:f     r2.0<0;1,0>:f                    {@2,$7}
(W)     mov (1|M0)               r3.2<1>:f     r15.1<0;1,0>:ud                 
        sync.nop                             null                             {Compacted,$7.dst}
(W)     mad (1|M0)               r6.0<1>:f     r3.3<0;0>:f       r3.4<0;0>:f       r3.3<0>:f        {A@2}
(W)     mov (1|M0)               r2.1<1>:ud    r2.0<0;1,0>:f                   
(W)     mov (1|M0)               r6.2<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r6.1<1>:f     r3.2<0;1,0>:f     r6.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r5.4<0;1,0>:d     -r2.1<0;1,0>:d   {I@2}
(W)     add (1|M0)               r3.1<1>:d     r15.1<0;1,0>:d    -r6.2<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    r6.1<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r7.4<1>:f     r3.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r7.5<1>:f     r3.1<0;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r7.1<1>:f     r7.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r7.2<1>:f     r3.2<0;0>:f       r7.1<0;0>:f       -r2.0<0>:f       {F@1}
(W)     mad (1|M0)               r8.0<1>:f     r7.5<0;0>:f       r7.1<0;0>:f       -r7.4<0>:f       {$4.src}
(W)     add (1|M0)               r9.0<1>:f     r7.2<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r10.0<1>:f    r6.0<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r11.0<1>:ud   r10.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r11.1<1>:d    r11.0<0;1,0>:d    r7.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r11.1<0;1,0>:d    r5.8<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r12.0<1>:d    r11.1<0;1,0>:d    r5.4<0;1,0>:d   
(W)     add (1|M0)               r12.1<1>:d    r15.1<0;1,0>:d    -r12.0<0;1,0>:d  {Compacted,I@1}
(W)     cmp (1|M0)    (ge)f0.1   r13.0<1>:ud   r12.1<0;1,0>:ud   r5.4<0;1,0>:ud   {I@1}
(W)     and (1|M0)               r2.0<1>:d     r5.4<0;1,0>:d     r13.0<0;1,0>:d   {Compacted,I@1}
(W)     add3 (1|M0)              r15.5<1>:d    r11.0<0;0>:d      r7.0<0;0>:d       -r13.0<0>:d     
(W)     add3 (1|M0)              r15.4<1>:d    r15.1<0;0>:d      -r12.0<0;0>:d     -r2.0<0>:d       {I@2}
L1880:
        join (8|M0)                          L1896                                
// send below: load.ugm.d32x1t: expert = routes[t * 2 * used + own]. Then xs_at[0] = x + t * k, the rest x, stored
// to the private area; in[0] = slot.
L1896:
(W)     shl (1|M0)               r2.0<1>:d     r15.5<0;1,0>:d    1:w               {Compacted,I@3}
(W)     mov (1|M0)               r13.2<1>:d    r4.6<0;1,0>:d                   
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.8<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.4<0;1,0>:d    {Compacted,$6.src}
(W)     mov (1|M0)               r13.1<1>:d    r4.7<0;1,0>:d                   
(W)     add (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     r15.4<0;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r2.2<1>:d     r4.0<0;1,0>:d                   
(W)     shl (1|M0)               r6.1<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r7.0<1>:ud    r6.0<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$4.src}
(W)     addc (1|M0)              r8.0<1>:ud    r6.1<0;1,0>:ud    r13.2<0;1,0>:ud  {AccWrEn,I@2}
(W)     mov (1|M0)               r2.3<1>:d     r4.1<0;1,0>:d                   
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r13.0<1>:ud   r5.6<0;1,0>:ud    r15.2<0;1,0>:ud  {AccWrEn}
(W)     add3 (1|M0)              r10.1<2>:ud   r9.0<0;0>:ud      r7.0<0;0>:ud      r13.1<0>:ud      {I@2}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r15.5<0;1,0>:ud   r5.4<0;1,0>:uw  
(W)     mach (1|M0)              r7.0<1>:ud    r15.5<0;1,0>:ud   r5.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r10.0<2>:f    r8.0<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
// send: load.ugm.d32x1t: the expert id.
(W)     send.ugm (1|M0)          r15      r10     null:0  0x0            0x02108580           {A@1,$8} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     shl (1|M0)               r3.0<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shl (1|M0)               r3.2<1>:d     r7.0<0;1,0>:d     2:w               {Compacted}
(W)     addc (1|M0)              r9.0<1>:ud    r4.0<0;1,0>:ud    r3.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     shr (1|M0)               r3.1<1>:ud    r6.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$8.src}
(W)     addc (1|M0)              r11.0<1>:ud   r13.0<0;1,0>:ud   0x8:ud              {AccWrEn}
(W)     or (1|M0)                r8.0<1>:d     r3.2<0;1,0>:d     r3.1<0;1,0>:d    {I@3}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r6.0<1>:ud    r13.0<0;1,0>:ud   0x10:ud              {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r5.5<0;1,0>:d     0:w              
(W)     add (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    r5.7<0;1,0>:ud  
(W)     add3 (1|M0)              r2.1<1>:ud    r10.0<0;0>:ud     r4.1<0;0>:ud      r8.0<0>:ud       {I@5}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r2.0<1>:f     r9.0<0;1,0>:f                    {Compacted,I@3}
(W)     addc (1|M0)              r3.0<1>:ud    r13.0<0;1,0>:ud   0x18:ud              {AccWrEn}
(W)     mov (2|M0)               r9.2<1>:f     r2.2<1;1,0>:f                   
(W)     mov (2|M0)               r9.4<1>:d     r2.2<1;1,0>:d                   
(W)     mov (2|M0)               r9.6<1>:d     r2.2<1;1,0>:d                   
(W)     mov (1|M0)               r42.0<2>:f    r13.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r42.1<2>:d    r5.7<0;1,0>:d                   
(W)     mov (2|M0)               r9.0<1>:f     r2.0<1;1,0>:f                    {Compacted,A@3}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
// send: store.ugm.d32x8t: xs_at[0..3] (four 64-bit pointers) to the private area.
(W)     send.ugm (1|M0)          null     r42     r9:1    0x0            0x020EC584           {A@1,$9} // wr:1+1, rd:0; store.ugm.d32x8t.a64.wb.wb
(W)     mov (2|M0)               r39.1<1>:d    0:w                              
(W)     mov (1|M0)               r39.3<1>:d    0:w                              
(W)     mov (1|M0)               r39.0<1>:d    r15.1<0;1,0>:d                   {$8.dst}
(W)     mov (1|M0)               r40.0<2>:f    r11.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r38.0<2>:f    r6.0<0;1,0>:f                    {Compacted}
(W)     add (1|M0)               r40.1<2>:ud   r12.0<0;1,0>:ud   r5.7<0;1,0>:ud  
(W)     add (1|M0)               r38.1<2>:ud   r7.0<0;1,0>:ud    r5.7<0;1,0>:ud  
(W)     mov (1|M0)               r36.0<2>:f    r3.0<0;1,0>:f                    {Compacted}
(W)     add (1|M0)               r36.1<2>:ud   r8.0<0;1,0>:ud    r5.7<0;1,0>:ud   {I@6}
// m == 0: count = 1, no scan.
(~f1.1) goto (8|M0)                          L2632                  L2632                
L2584:
(W)     mov (1|M0)               r10.2<1>:d    -1:w                              
(W)     mov (1|M0)               r4.6<1>:d     1:w                              
        goto (8|M0)                          L2632                  L3688                
L2632:
        join (8|M0)                          L3688                                
// Scan: for u < m (r5.6), i < used (r4.7), the other tokens' routes: an earlier token routing to the expert
// sets earlier; a later one appends in[count] = u * used + i and xs_at[count] = x + u * k, count++.
L2648:
(W)     mov (1|M0)               r5.6<1>:d     0:w                              
(W)     mov (1|M0)               r4.6<1>:d     1:w                              
(W)     mov (1|M0)               r10.4<2>:b    0:w                              
// Per token u: its routes row and x row offsets.
L2696:
(W)     shl (1|M0)               r2.0<1>:d     r5.6<0;1,0>:d     1:w               {Compacted,I@3}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r5.6<0;1,0>:d     r15.5<0;1,0>:d  
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.8<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r14.0<1>:d    r2.0<0;1,0>:d     r5.4<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r5.6<0;1,0>:d     r5.8<0;1,0>:uw  
(W)     mach (1|M0)              r12.0<1>:d    r5.6<0;1,0>:d     r5.4<0;1,0>:d   
(W)     mul (1|M0)               acc0.0<1>:ud  r5.6<0;1,0>:ud    r5.4<0;1,0>:uw  
(W)     mach (1|M0)              r7.0<1>:ud    r5.6<0;1,0>:ud    r5.2<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.6<0;1,0>:ud    r15.5<0;1,0>:ud 
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,F@2}
(W)     shl (1|M0)               r3.2<1>:d     r7.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r3.0<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,A@1}
(W)     shr (1|M0)               r3.1<1>:ud    r6.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r11.0<1>:ud   r4.0<0;1,0>:ud    r3.0<0;1,0>:ud   {AccWrEn,I@2}
        sync.nop                             null                             {Compacted,$10.src}
(W)     or (1|M0)                r8.0<1>:d     r3.2<0;1,0>:d     r3.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r4.7<1>:d     0:w                              
(W)     add3 (1|M0)              r11.1<1>:ud   r2.0<0;0>:ud      r4.1<0;0>:ud      r8.0<0>:ud       {I@2}
// Per slot i.
L2936:
(~f0.0) goto (8|M0)                          L2984                  L2984                
L2952:
(W)     mov (4|M0)               r36.3<1>:d    r39.0<1;1,0>:d                  
        goto (8|M0)                          L2984                  L3448                
L2984:
        join (8|M0)                          L3448                                
L3000:
(W)     add (1|M0)               r2.0<1>:d     r14.0<0;1,0>:d    r4.7<0;1,0>:d    {Compacted,I@6}
        sync.nop                             null                             {Compacted,$10.src}
(W)     mov (1|M0)               r9.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted,$9.src}
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r3.0<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r6.0<1>:ud    r2.1<0;1,0>:ud    r13.2<0;1,0>:ud  {AccWrEn,I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r6.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r7.0<0;0>:ud      r3.0<0;0>:ud      r13.1<0>:ud      {I@1}
// send: load.ugm.d32x1t: routes[u * 2 * used + i].
(W)     send.ugm (1|M0)          r10      r8      null:0  0x0            0x02108580           {A@1,$11} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (8|M0)    (ne)f0.1   null<1>:d     r10.0<0;1,0>:d    r15.0<0;1,0>:d   {$11.dst}
(W)     or (1|M0)                f0.1<1>:uw    f0.1<0;1,0>:uw    r9.0<0;1,0>:uw  
(f0.1)  goto (8|M0)                          L3384                  L3384                
// A later token routing to the expert: in[count] by indirect register write (a0 = r39 + 4 count), xs_at[count].
L3160:
(W)     shl (1|M0)               r3.0<1>:d     r4.6<0;1,0>:d     3:w               {Compacted}
(W)     add (1|M0)               r2.0<1>:d     r12.0<0;1,0>:d    r4.7<0;1,0>:d    {Compacted}
(W)     addc (1|M0)              r6.0<1>:ud    r13.0<0;1,0>:ud   r3.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     mul (1|M0)               r2.2<1>:uw    r4.12<0;1,0>:uw   0x4:uw             
(W)     shr (1|M0)               r3.1<1>:ud    r4.6<0;1,0>:ud    29:w              
(W)     mov (2|M0)               r6.1<1>:d     r11.0<1;1,0>:d                  
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r6.0<0;1,0>:f                    {Compacted,I@5}
(W)     add (1|M0)               a0.0<1>:uw    r2.2<0;1,0>:uw    0x4E0:uw              {A@1}
(W)     mov (2|M0)               r9.0<1>:d     r6.1<1;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r8.1<2>:ud    r7.0<0;0>:ud      r5.7<0;0>:ud      r3.1<0>:ud       {I@3}
(W)     mov (1|M0)               r[a0.0]<1>:d  r2.0<0;1,0>:d                   
// send: store.ugm.d32x2t: xs_at[count] = x + u * k to the private area.
(W)     send.ugm (1|M0)          null     r8      r9:1    0x0            0x020E9584           {A@1,$10} // wr:1+1, rd:0; store.ugm.d32x2t.a64.wb.wb
(W)     add (1|M0)               r4.6<1>:d     r4.6<0;1,0>:d     1:w              
(W)     mov (4|M0)               r36.3<1>:d    r39.0<1;1,0>:d                   {I@2}
        goto (8|M0)                          L3384                  L3448                
L3384:
        join (8|M0)                          L3448                                
// The same expert at an earlier token: earlier = 1.
L3400:
(W)     cmp (1|M0)    (ne)f1.0   null<1>:d     r10.0<0;1,0>:d    r15.0<0;1,0>:d  
(W)     mov (4|M0)               r36.3<1>:d    r39.0<1;1,0>:d                  
(W&~f1.0) mov (1|M0)             r10.4<2>:b    1:w                              
L3448:
        join (8|M0)                          L3560                                
// i++ while i < used.
L3464:
(W)     add (1|M0)               r4.7<1>:d     r4.7<0;1,0>:d     1:w              
(W)     mov (4|M0)               r39.0<1>:d    r36.3<1;1,0>:d                   {I@4}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r4.7<0;1,0>:ud    r5.4<0;1,0>:ud   {I@2}
(~f1.0) goto (8|M0)                          L3560                  L3560                
L3528:
(W)     mov (4|M0)               r39.0<1>:d    r36.3<1;1,0>:d                  
(W)     jmpi                                 L2936                                
L3560:
        join (8|M0)                          L3624                                
// u++ while u < m.
L3576:
(W)     add (1|M0)               r5.6<1>:d     r5.6<0;1,0>:d     1:w              
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.6<0;1,0>:ud    r5.5<0;1,0>:ud   {I@1}
(f0.1)  goto.b (8|M0)                        L3624                  L2696                
L3624:
        join (8|M0)                          L3688                                
L3640:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:w     r10.4<0;1,0>:b    0:w              
(W)     mov (1|M0)               r2.0<1>:hf    -qnan(0x1FF):hf                             
(W&f1.0) sel (1|M0)              r10.2<1>:d    r2.0<0;1,0>:w     0:w               {F@1}
L3688:
        join (8|M0)                          L3704                                
// Leave unless first < n and no earlier token routes to the expert.
L3704:
(W)     cmp (8|M0)    (ne)f1.1   null<1>:d     r10.2<0;1,0>:d    0:w               {I@2}
(W&f1.1) cmp (8|M0)   (lt)f1.1   null<1>:ud    r36.2<0;1,0>:ud   r5.3<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L14048                  L14048                
// The group's weights: offset = (expert * n + first) / 8 * (k / 256) * 1088 into gate and up; blocks == 0 ends.
L3752:
(W)     mul (1|M0)               acc0.0<1>:ud  r15.0<0;1,0>:ud   r5.6<0;1,0>:uw  
(W)     mach (1|M0)              r3.0<1>:ud    r15.0<0;1,0>:ud   r5.3<0;1,0>:ud   {AccWrEn}
(W)     shr (1|M0)               r4.0<1>:ud    r5.2<0;1,0>:ud    8:w              
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r4.0<0;1,0>:d     0:w               {I@2}
(W)     addc (1|M0)              r6.0<1>:ud    r2.0<0;1,0>:ud    r36.2<0;1,0>:ud  {AccWrEn,I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$10.src}
(W)     shr (1|M0)               r8.1<1>:ud    r6.0<0;1,0>:ud    3:w               {I@2}
(W)     add (1|M0)               r6.1<1>:ud    r7.0<0;1,0>:ud    r3.0<0;1,0>:ud   {Compacted,I@2}
(W)     shl (1|M0)               r8.0<1>:d     r6.1<0;1,0>:d     29:w               {Compacted,I@1}
(W)     shr (1|M0)               r6.2<1>:ud    r6.1<0;1,0>:ud    3:w              
        sync.nop                             null                             {Compacted,$9.src}
(W)     or (1|M0)                r9.0<1>:d     r8.1<0;1,0>:d     r8.0<0;1,0>:d    {Compacted,I@2}
(W)     mul (1|M0)               acc0.0<1>:ud  r9.0<0;1,0>:ud    r4.0<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r11.0<1>:ud   r9.0<0;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r4.0<0;1,0>:ud    r6.4<0;1,0>:uw  
(W)     mach (1|M0)              r12.0<1>:d    r4.0<0;1,0>:ud    r6.2<0;1,0>:d   
(W)     mul (1|M0)               acc0.0<1>:ud  r10.0<0;1,0>:ud   0x440:uw              {I@3}
(W)     mach (1|M0)              r3.0<1>:ud    r10.0<0;1,0>:ud   0x440:ud              {AccWrEn}
(W)     add (1|M0)               r13.0<1>:d    r11.0<0;1,0>:d    r12.0<0;1,0>:d   {Compacted,I@3}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               r7.0<1>:d     r13.0<0;1,0>:d    0x440:uw              {I@2}
(W)     addc (1|M0)              r8.0<1>:ud    r2.0<0;1,0>:ud    r4.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     add (1|M0)               r14.0<1>:d    r3.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted,I@2}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r7.0<1>:ud    r2.0<0;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r7.1<1>:ud    r8.0<0;1,0>:ud                   {I@4}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r4.1<1>:ud    r9.0<0;0>:ud      r14.0<0;0>:ud     r4.3<0>:ud       {I@4}
(W)     add3 (1|M0)              r36.5<1>:ud   r6.0<0;0>:ud      r14.0<0;0>:ud     r4.5<0>:ud       {I@2}
(~f0.0) goto (8|M0)                          L4288                  L4288                
L4176:
        mov (8|M0)               r89.0<1>:ud   0x0:ud                             
        mov (8|M0)               r88.0<1>:ud   0x0:ud                             
        mov (8|M0)               r87.0<1>:ud   0x0:ud                             
        mov (8|M0)               r86.0<1>:ud   0x0:ud                             
        mov (8|M0)               r85.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r84.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r83.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r82.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L4288                  L12784                
L4288:
        join (8|M0)                          L12784                                
// Block loop set-up: b = 0; the count > 1 / 2 / 3 flags.
L4304:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r4.6<0;1,0>:d     0:w              
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r4.6<0;1,0>:ud    0x1:uw             
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r4.6<0;1,0>:ud    0x2:uw             
        mov (8|M0)               r89.0<1>:f    0.0:f                               {Compacted,I@7}
        mov (8|M0)               r88.0<1>:f    0.0:f                               {Compacted,I@7}
        mov (8|M0)               r87.0<1>:f    0.0:f                               {Compacted,I@7}
        mov (8|M0)               r86.0<1>:f    0.0:f                               {Compacted,I@6}
        mov (8|M0)               r85.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r84.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r83.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r82.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r36.4<1>:d    0:w                              
(W)     mov (2|M0)               r4.4<1>:d     r7.0<1;1,0>:d                   
(W)     mov (1|M0)               r4.4<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r4.6<0;1,0>:ud    0x3:uw             
// Block loop (b < k / 256), the six per-block fields of gate and up, the same for every lane.
L4472:
(W)     addc (1|M0)              r2.0<1>:ud    r4.5<0;1,0>:ud    0x10:ud              {AccWrEn,I@3}
(W)     mov (1|M0)               r2.2<2>:d     r4.5<0;1,0>:d                   
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r6.0<1>:ud    r4.5<0;1,0>:ud    0x20:ud              {AccWrEn}
(W)     mov (1|M0)               r2.3<2>:d     r4.1<0;1,0>:d                   
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r8.0<1>:ud    r4.4<0;1,0>:ud    0x10:ud              {AccWrEn}
(W)     mov (1|M0)               r2.4<2>:f     r4.4<0;1,0>:f                   
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$14.src}
(W)     mov (1|M0)               r2.5<2>:f     r36.5<0;1,0>:f                  
(W)     mov (1|M0)               r2.6<2>:d     r2.0<0;1,0>:d                    {I@7}
(W)     add (1|M0)               r2.7<2>:ud    r3.0<0;1,0>:ud    r4.1<0;1,0>:ud   {I@7}
(W)     mov (1|M0)               r6.2<2>:d     r8.0<0;1,0>:d                    {I@4}
(W)     add (1|M0)               r6.3<2>:ud    r9.0<0;1,0>:ud    r36.5<0;1,0>:ud  {I@4}
(W)     mov (2|M0)               r10.0<1>:ud   r2.2<1;1,0>:ud                   {$15.src}
(W)     mov (2|M0)               r12.0<1>:ud   r2.4<1;1,0>:ud                   {F@1}
(W)     mov (2|M0)               r11.0<1>:ud   r2.6<1;1,0>:ud                   {I@5}
(W)     mov (2|M0)               r13.0<1>:ud   r6.2<1;1,0>:ud                   {I@4}
// send: load.ugm.d32x4t: gate d[8] (f16) at g.
(W)     send.ugm (1|M0)          r14      r10     null:0  0x0            0x0210B580           {A@4,$0} // wr:1+0, rd:1; load.ugm.d32x4t.a64
// send: load.ugm.d32x4t: up d[8] at u.
(W)     send.ugm (1|M0)          r16      r12     null:0  0x0            0x0210B580           {A@3,$1} // wr:1+0, rd:1; load.ugm.d32x4t.a64
// send: load.ugm.d32x4t: gate scale high bits[8] (u16) at g + 16.
(W)     send.ugm (1|M0)          r15      r11     null:0  0x0            0x0210B580           {A@2,$2} // wr:1+0, rd:1; load.ugm.d32x4t.a64
// send: load.ugm.d32x4t: up scale high bits[8] at u + 16.
(W)     send.ugm (1|M0)          r17      r13     null:0  0x0            0x0210B580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x4t.a64
(W)     addc (1|M0)              r3.0<1>:ud    r4.4<0;1,0>:ud    0x20:ud              {AccWrEn}
(W)     mov (1|M0)               r3.2<2>:d     r6.0<0;1,0>:d                   
(W)     mov (1|M0)               r18.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r75.0<1>:ud   r4.5<0;1,0>:ud    0x40:ud              {AccWrEn}
(W)     add (1|M0)               r3.3<2>:ud    r7.0<0;1,0>:ud    r4.1<0;1,0>:ud  
(W)     mov (1|M0)               r3.4<2>:d     r3.0<0;1,0>:d                    {I@5}
(W)     add (1|M0)               r3.5<2>:ud    r18.0<0;1,0>:ud   r36.5<0;1,0>:ud  {I@4}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r74.0<1>:ud   r4.4<0;1,0>:ud    0x40:ud              {AccWrEn}
(W)     mov (2|M0)               r8.0<1>:ud    r3.2<1;1,0>:ud                   {I@5}
(W)     mov (2|M0)               r9.0<1>:ud    r3.4<1;1,0>:ud                   {I@4}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$0.src}
// send: load.ugm.d32x8t: gate scale low bits[8] (u32) at g + 32.
(W)     send.ugm (1|M0)          r79      r8      null:0  0x0            0x0210C580           {A@3,$12} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// send: load.ugm.d32x8t: up scale low bits[8] at u + 32.
(W)     send.ugm (1|M0)          r76      r9      null:0  0x0            0x0210C580           {A@2,$13} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     shl (1|M0)               r5.6<1>:d     r36.4<0;1,0>:d    8:w              
(W)     mov (1|M0)               r5.5<1>:f     0.0:f                               {Compacted}
(W)     mov (1|M0)               r5.4<1>:d     15:w                              
(W)     mov (1|M0)               r5.2<1>:d     0:w                              
(W)     add (1|M0)               r36.3<1>:ud   r2.0<0;1,0>:ud    r4.1<0;1,0>:ud  
(W)     add (1|M0)               r5.7<1>:ud    r10.0<0;1,0>:ud   r36.5<0;1,0>:ud  {I@5}
        mov (8|M0)               r81.0<1>:f    r14.0<1;1,0>:hf                  {$0.dst}
        mov (8|M0)               r78.0<1>:f    r16.0<1;1,0>:hf                  {$1.dst}
        mov (8|M0)               r80.0<1>:d    r15.0<1;1,0>:uw                  {$2.dst}
        mov (8|M0)               r77.0<1>:d    r17.0<1;1,0>:uw                  {$3.dst}
// Sub-block loop (j < 8): the nibble words of sub-block j for both matrices.
L5152:
(W)     shl (1|M0)               r2.0<1>:d     r5.2<0;1,0>:d     7:w               {Compacted,I@5}
(W)     mov (1|M0)               f1.1<1>:uw    r4.4<0;1,0>:uw                  
(W)     addc (1|M0)              r3.0<1>:ud    r75.0<0;1,0>:ud   r2.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r7.0<1>:ud    r74.0<0;1,0>:ud   r2.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.2<2>:d     r3.0<0;1,0>:d                    {I@3}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$12.src}
(W)     add (1|M0)               r3.3<2>:ud    r6.0<0;1,0>:ud    r36.3<0;1,0>:ud  {I@4}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@4}
(W)     add (1|M0)               r7.3<2>:ud    r8.0<0;1,0>:ud    r5.7<0;1,0>:ud   {I@3}
        sync.allrd                           ($13,$14)                
(W)     mov (2|M0)               r9.0<1>:ud    r3.2<1;1,0>:ud                   {I@3}
        sync.nop                             null                             {Compacted,$15.src}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@2}
// send: load.ugm.d32x32t: gate nibbles, block + 64 + 128 j: lane l takes word 4j + w of its row (l + 8w).
(W)     send.ugm (1|M0)          r31      r9      null:0  0x0            0x0240E580           {A@2,$14} // wr:1+0, rd:4; load.ugm.d32x32t.a64
// send: load.ugm.d32x32t: up nibbles, the same.
(W)     send.ugm (1|M0)          r27      r10     null:0  0x0            0x0240E580           {A@1,$15} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(f1.1)  goto (8|M0)                          L12512                  L12512                
// Token c = 0 (the decode is placed here): xs_at[0] from the private area, its 32 x values of sub-block j
// (x row + 256 b + 32 j, the same for every lane), the 32 pair gathers decoding the gate and up weights, then
// dot32 each (value i, then i + 16, in moe_iq4xs's fma order), times the sub-block's step d * (scale - 32),
// folded into gs[0] / us[0].
L5392:
// send: load.ugm.d32x2t: xs_at[0] from the private area (cached).
(W)     send.ugm (1|M0)          r2       r42     null:0  0x0            0x02189580           {$4} // wr:1+0, rd:1; load.ugm.d32x2t.a64.ca.ca
(W)     shl (1|M0)               r2.2<1>:d     r5.2<0;1,0>:d     5:w               {$4.dst}
        shl (8|M0)               r15.0<1>:d    r27.0<1;1,0>:d    2:w               {Compacted,$15.dst}
(W)     addc (1|M0)              r3.0<1>:ud    r5.6<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn,I@2}
        and (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    1020:w               {Compacted,I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r4.7<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shr (1|M0)               r6.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r7.0<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,I@3}
        shr (8|M0)               r21.0<1>:ud   r31.0<1;1,0>:ud   14:w               {$14.dst}
(W)     or (1|M0)                r4.3<1>:d     r7.0<0;1,0>:d     r6.1<0;1,0>:d    {I@2}
(W)     addc (1|M0)              r8.0<1>:ud    r4.7<0;1,0>:ud    r2.0<0;1,0>:ud   {AccWrEn}
        shl (8|M0)               r7.0<1>:d     r31.0<1;1,0>:d    2:w               {Compacted}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r10.0<1>:ud   r8.0<0;1,0>:ud    0x20:ud              {AccWrEn,I@3}
(W)     add3 (1|M0)              r8.1<1>:ud    r9.0<0;0>:ud      r4.3<0;0>:ud      r2.1<0>:ud       {I@2}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r12.0<1>:ud   r8.0<0;1,0>:ud    0x40:ud              {AccWrEn}
(W)     mov (1|M0)               r14.0<2>:f    r8.0<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r14.1<2>:f    r8.1<0;1,0>:f                    {Compacted,I@3}
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
// send: load.ugm.d32x8t: x values 0..7 of sub-block j.
(W)     send.ugm (1|M0)          r3       r14     null:0  0x0            0x0210C580           {A@1,$5} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r16.0<2>:f    r12.0<0;1,0>:f                   {Compacted,I@2}
(W)     add (1|M0)               r16.1<2>:ud   r13.0<0;1,0>:ud   r8.1<0;1,0>:ud   {I@1}
(W)     addc (1|M0)              r2.0<1>:ud    r8.0<0;1,0>:ud    0x60:ud              {AccWrEn}
// send: load.ugm.d32x8t: x values 8..15 of sub-block j.
(W)     send.ugm (1|M0)          r6       r16     null:0  0x0            0x0210C580           {A@1,$6} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r18.0<2>:f    r10.0<0;1,0>:f                   {Compacted}
(W)     add (1|M0)               r18.1<2>:ud   r11.0<0;1,0>:ud   r8.1<0;1,0>:ud  
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$6.src}
// send: load.ugm.d32x8t: x values 16..23 of sub-block j.
(W)     send.ugm (1|M0)          r16      r18     null:0  0x0            0x0210C580           {A@1,$7} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r20.0<2>:f    r2.0<0;1,0>:f                    {Compacted}
(W)     add (1|M0)               r20.1<2>:ud   r9.0<0;1,0>:ud    r8.1<0;1,0>:ud   {I@1}
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     1020:w               {Compacted}
// send: load.ugm.d32x8t: x values 24..31 of sub-block j.
(W)     send.ugm (1|M0)          r11      r20     null:0  0x0            0x0210C580           {A@1,$8} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// send: load.slm.d32: pairs[byte] of a gate or up nibble byte (two weights as half2).
        send.slm (8|M0)          r13      r15     null:0  0x0            0x02100500           {$9} // wr:1+0, rd:1; load.slm.d32.a32
// send: load.slm.d32: pairs[byte] of a gate or up nibble byte (two weights as half2).
        send.slm (8|M0)          r17      r7      null:0  0x0            0x02100500           {A@1,$10} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               r14.0<1>:ud   r27.0<1;1,0>:ud   6:w               {$5.src}
        shr (8|M0)               r12.0<1>:ud   r31.0<1;1,0>:ud   6:w              
        and (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    1020:w               {Compacted,I@2}
        and (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    1020:w               {Compacted,I@2}
// send: load.slm.d32: pairs[byte] of a gate or up nibble byte (two weights as half2).
        send.slm (8|M0)          r19      r14     null:0  0x0            0x02100500           {A@2,$11} // wr:1+0, rd:1; load.slm.d32.a32
// send: load.slm.d32: pairs[byte] of a gate or up nibble byte (two weights as half2).
        send.slm (8|M0)          r10      r12     null:0  0x0            0x02100500           {A@1,$0} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               r7.0<1>:ud    r27.0<1;1,0>:ud   14:w               {$10.src}
        and (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    1020:w               {Compacted}
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     1020:w               {Compacted,I@2}
        mov (8|M0)               r22.0<1>:uw   r13.0<2;1,0>:uw                  {$9.dst}
        mov (8|M0)               r15.0<1>:uw   r17.0<2;1,0>:uw                  {$10.dst}
// send: load.slm.d32: pairs[byte] of a gate or up nibble byte (two weights as half2).
        send.slm (8|M0)          r9       r21     null:0  0x0            0x02100500           {A@4,$1} // wr:1+0, rd:1; load.slm.d32.a32
// send: load.slm.d32: pairs[byte] of a gate or up nibble byte (two weights as half2).
        send.slm (8|M0)          r12      r7      null:0  0x0            0x02100500           {A@3,$2} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               r18.0<1>:ud   r27.0<1;1,0>:ud   22:w               {$7.src}
        shr (8|M0)               r14.0<1>:ud   r31.0<1;1,0>:ud   22:w               {$11.src}
        mov (8|M0)               r8.0<1>:uw    r13.1<2;1,0>:uw                 
        mov (8|M0)               r2.0<1>:uw    r17.1<2;1,0>:uw                 
        mov (8|M0)               r57.0<1>:f    r22.0<1;1,0>:hf                  {I@6}
        mov (8|M0)               r73.0<1>:f    r15.0<1;1,0>:hf                  {I@5}
        and (8|M0)               r18.0<1>:d    r18.0<1;1,0>:d    1020:w               {Compacted,I@4}
        and (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    1020:w               {Compacted,I@4}
        mov (8|M0)               r23.0<1>:uw   r10.0<2;1,0>:uw                  {$0.dst}
        mov (8|M0)               r56.0<1>:f    r8.0<1;1,0>:hf                   {I@5}
        mov (8|M0)               r72.0<1>:f    r2.0<1;1,0>:hf                   {I@4}
        sync.nop                             null                             {Compacted,$11.dst}
        mov (8|M0)               r15.0<1>:uw   r19.0<2;1,0>:uw                  {F@3}
// send: load.slm.d32: pairs[byte] of a gate or up nibble byte (two weights as half2).
        send.slm (8|M0)          r22      r18     null:0  0x0            0x02100500           {A@4,$3} // wr:1+0, rd:1; load.slm.d32.a32
// send: load.slm.d32: pairs[byte] of a gate or up nibble byte (two weights as half2).
        send.slm (8|M0)          r21      r14     null:0  0x0            0x02100500           {A@3,$4} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r25.0<1>:d    r28.0<1;1,0>:d    2:w               {Compacted}
        shl (8|M0)               r8.0<1>:d     r32.0<1;1,0>:d    2:w               {Compacted,F@2}
        mov (8|M0)               r7.0<1>:uw    r10.1<2;1,0>:uw                  {$2.src}
        mov (8|M0)               r71.0<1>:f    r23.0<1;1,0>:hf                  {I@5}
        mov (8|M0)               r2.0<1>:uw    r19.1<2;1,0>:uw                  {F@2}
        mov (8|M0)               r55.0<1>:f    r15.0<1;1,0>:hf                  {I@5}
        and (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    1020:w               {Compacted,I@4}
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     1020:w               {Compacted,I@4}
        mad (8|M0)               acc0.0<1>:f   r5.5<0;0>:f       r73.0<1;0>:f      r3.0<0>:f        {Compacted,$5.dst}
        mad (8|M0)               acc1.0<1>:f   r5.5<0;0>:f       r57.0<1;0>:f      r3.0<0>:f        {Compacted}
        mov (8|M0)               r10.0<1>:uw   r12.0<2;1,0>:uw                  {$2.dst}
        mov (8|M0)               r70.0<1>:f    r7.0<1;1,0>:hf                   {I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r72.0<1;0>:f      r6.0<0>:f        {Compacted,$6.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r56.0<1;0>:f      r6.0<0>:f        {Compacted}
        mov (8|M0)               r54.0<1>:f    r2.0<1;1,0>:hf                   {I@4}
        sync.nop                             null                             {Compacted,$1.dst}
        mov (8|M0)               r20.0<1>:uw   r9.0<2;1,0>:uw                   {$8.src}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r71.0<1;0>:f      r3.1<0>:f        {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r55.0<1;0>:f      r3.1<0>:f        {Compacted,F@7}
        sync.nop                             null                             {Compacted,I@3}
// send: load.slm.d32: pairs[byte] of a gate or up nibble byte (two weights as half2).
        send.slm (8|M0)          r13      r8      null:0  0x0            0x02100500           {$9} // wr:1+0, rd:1; load.slm.d32.a32
// send: load.slm.d32: pairs[byte] of a gate or up nibble byte (two weights as half2).
        send.slm (8|M0)          r17      r25     null:0  0x0            0x02100500           {$10} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               r19.0<1>:ud   r28.0<1;1,0>:ud   6:w              
        shr (8|M0)               r2.0<1>:ud    r32.0<1;1,0>:ud   6:w               {F@3}
        mov (8|M0)               r14.0<1>:uw   r9.1<2;1,0>:uw                   {$4.src}
        mov (8|M0)               r53.0<1>:f    r10.0<1;1,0>:hf                  {I@5}
        mov (8|M0)               r7.0<1>:uw    r12.1<2;1,0>:uw                 
        mov (8|M0)               r69.0<1>:f    r20.0<1;1,0>:hf                  {I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r70.0<1;0>:f      r6.1<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r54.0<1;0>:f      r6.1<0>:f        {Compacted}
        and (8|M0)               r19.0<1>:d    r19.0<1;1,0>:d    1020:w               {Compacted,I@4}
        and (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     1020:w               {Compacted,I@4}
        mov (8|M0)               r9.0<1>:uw    r22.0<2;1,0>:uw                  {$3.dst}
        mov (8|M0)               r68.0<1>:f    r14.0<1;1,0>:hf                  {I@5}
        mov (8|M0)               r52.0<1>:f    r7.0<1;1,0>:hf                   {I@4}
        mov (8|M0)               r26.0<1>:uw   r21.0<2;1,0>:uw                  {$4.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r69.0<1;0>:f      r3.2<0>:f        {Compacted,F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r53.0<1;0>:f      r3.2<0>:f        {Compacted}
        sync.nop                             null                             {Compacted,I@3}
// send: load.slm.d32: pairs[byte] of a gate or up nibble byte (two weights as half2).
        send.slm (8|M0)          r15      r2      null:0  0x0            0x02100500           {$11} // wr:1+0, rd:1; load.slm.d32.a32
// send: load.slm.d32: pairs[byte] of a gate or up nibble byte (two weights as half2).
        send.slm (8|M0)          r18      r19     null:0  0x0            0x02100500           {$0} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               r23.0<1>:ud   r28.0<1;1,0>:ud   14:w              
        shr (8|M0)               r7.0<1>:ud    r32.0<1;1,0>:ud   14:w               {F@3}
        mov (8|M0)               r8.0<1>:uw    r21.1<2;1,0>:uw                  {$9.src}
        mov (8|M0)               r51.0<1>:f    r9.0<1;1,0>:hf                   {I@5}
        mov (8|M0)               r14.0<1>:uw   r22.1<2;1,0>:uw                 
        mov (8|M0)               r67.0<1>:f    r26.0<1;1,0>:hf                  {I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r68.0<1;0>:f      r6.2<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r52.0<1;0>:f      r6.2<0>:f        {Compacted}
        and (8|M0)               r23.0<1>:d    r23.0<1;1,0>:d    1020:w               {Compacted,I@4}
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     1020:w               {Compacted,I@4}
        mov (8|M0)               r66.0<1>:f    r8.0<1;1,0>:hf                   {I@4}
        mov (8|M0)               r50.0<1>:f    r14.0<1;1,0>:hf                  {I@3}
        mov (8|M0)               r24.0<1>:uw   r13.0<2;1,0>:uw                  {$9.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r67.0<1;0>:f      r3.3<0>:f        {Compacted,F@5}
        mov (8|M0)               r20.0<1>:uw   r17.0<2;1,0>:uw                  {$10.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r51.0<1;0>:f      r3.3<0>:f        {Compacted}
        sync.nop                             null                             {Compacted,I@3}
// send: load.slm.d32: pairs[byte] of a gate or up nibble byte (two weights as half2).
        send.slm (8|M0)          r10      r7      null:0  0x0            0x02100500           {$1} // wr:1+0, rd:1; load.slm.d32.a32
// send: load.slm.d32: pairs[byte] of a gate or up nibble byte (two weights as half2).
        send.slm (8|M0)          r12      r23     null:0  0x0            0x02100500           {$2} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               r21.0<1>:ud   r28.0<1;1,0>:ud   22:w              
        shr (8|M0)               r14.0<1>:ud   r32.0<1;1,0>:ud   22:w               {F@3}
        mov (8|M0)               r2.0<1>:uw    r13.1<2;1,0>:uw                  {$11.src}
        mov (8|M0)               r8.0<1>:uw    r17.1<2;1,0>:uw                 
        mov (8|M0)               r65.0<1>:f    r24.0<1;1,0>:hf                  {I@6}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r66.0<1;0>:f      r6.3<0>:f        {Compacted}
        mov (8|M0)               r49.0<1>:f    r20.0<1;1,0>:hf                  {I@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r50.0<1;0>:f      r6.3<0>:f        {Compacted}
        and (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    1020:w               {Compacted,I@4}
        and (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    1020:w               {Compacted,I@4}
        mov (8|M0)               r13.0<1>:uw   r18.0<2;1,0>:uw                  {$0.dst}
        mov (8|M0)               r64.0<1>:f    r2.0<1;1,0>:hf                   {I@5}
        mov (8|M0)               r48.0<1>:f    r8.0<1;1,0>:hf                   {I@4}
        mov (8|M0)               r25.0<1>:uw   r15.0<2;1,0>:uw                  {$11.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r65.0<1;0>:f      r3.4<0>:f        {Compacted,F@6}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r49.0<1;0>:f      r3.4<0>:f        {Compacted,F@5}
        sync.nop                             null                             {Compacted,I@3}
// send: load.slm.d32: pairs[byte] of a gate or up nibble byte (two weights as half2).
        send.slm (8|M0)          r9       r14     null:0  0x0            0x02100500           {$3} // wr:1+0, rd:1; load.slm.d32.a32
// send: load.slm.d32: pairs[byte] of a gate or up nibble byte (two weights as half2).
        send.slm (8|M0)          r19      r21     null:0  0x0            0x02100500           {$4} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r23.0<1>:d    r29.0<1;1,0>:d    2:w               {Compacted,$2.src}
        shl (8|M0)               r8.0<1>:d     r33.0<1;1,0>:d    2:w               {Compacted,F@3}
        mov (8|M0)               r7.0<1>:uw    r15.1<2;1,0>:uw                  {$1.src}
        mov (8|M0)               r47.0<1>:f    r13.0<1;1,0>:hf                  {I@5}
        mov (8|M0)               r2.0<1>:uw    r18.1<2;1,0>:uw                 
        mov (8|M0)               r63.0<1>:f    r25.0<1;1,0>:hf                  {I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r64.0<1;0>:f      r6.4<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r48.0<1;0>:f      r6.4<0>:f        {Compacted}
        and (8|M0)               r23.0<1>:d    r23.0<1;1,0>:d    1020:w               {Compacted,I@4}
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     1020:w               {Compacted,I@4}
        mov (8|M0)               r15.0<1>:uw   r12.0<2;1,0>:uw                  {$2.dst}
        mov (8|M0)               r62.0<1>:f    r7.0<1;1,0>:hf                   {I@5}
        mov (8|M0)               r46.0<1>:f    r2.0<1;1,0>:hf                   {I@4}
        mov (8|M0)               r22.0<1>:uw   r10.0<2;1,0>:uw                  {$1.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r63.0<1;0>:f      r3.5<0>:f        {Compacted,F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r47.0<1;0>:f      r3.5<0>:f        {Compacted}
        sync.nop                             null                             {Compacted,I@3}
// send: load.slm.d32: pairs[byte] of a gate or up nibble byte (two weights as half2).
        send.slm (8|M0)          r17      r8      null:0  0x0            0x02100500           {$5} // wr:1+0, rd:1; load.slm.d32.a32
// send: load.slm.d32: pairs[byte] of a gate or up nibble byte (two weights as half2).
        send.slm (8|M0)          r20      r23     null:0  0x0            0x02100500           {$6} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               r21.0<1>:ud   r29.0<1;1,0>:ud   6:w               {$4.src}
        shr (8|M0)               r2.0<1>:ud    r33.0<1;1,0>:ud   6:w               {F@3}
        mov (8|M0)               r14.0<1>:uw   r10.1<2;1,0>:uw                  {$3.src}
        mov (8|M0)               r45.0<1>:f    r15.0<1;1,0>:hf                  {I@5}
        mov (8|M0)               r7.0<1>:uw    r12.1<2;1,0>:uw                 
        mov (8|M0)               r61.0<1>:f    r22.0<1;1,0>:hf                  {I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r62.0<1;0>:f      r6.5<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r46.0<1;0>:f      r6.5<0>:f        {Compacted}
        and (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    1020:w               {Compacted,I@4}
        and (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     1020:w               {Compacted,I@4}
        mov (8|M0)               r10.0<1>:uw   r19.0<2;1,0>:uw                  {$4.dst}
        mov (8|M0)               r60.0<1>:f    r14.0<1;1,0>:hf                  {I@5}
        mov (8|M0)               r44.0<1>:f    r7.0<1;1,0>:hf                   {I@4}
        mov (8|M0)               r26.0<1>:uw   r9.0<2;1,0>:uw                   {$3.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r61.0<1;0>:f      r3.6<0>:f        {Compacted,F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r45.0<1;0>:f      r3.6<0>:f        {Compacted}
// send: load.slm.d32: pairs[byte] of a gate or up nibble byte (two weights as half2).
        send.slm (8|M0)          r14      r2      null:0  0x0            0x02100500           {A@3,$9} // wr:1+0, rd:1; load.slm.d32.a32
// send: load.slm.d32: pairs[byte] of a gate or up nibble byte (two weights as half2).
        send.slm (8|M0)          r18      r21     null:0  0x0            0x02100500           {$10} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               r23.0<1>:ud   r29.0<1;1,0>:ud   14:w               {$6.src}
        shr (8|M0)               r7.0<1>:ud    r33.0<1;1,0>:ud   14:w               {F@3}
        mov (8|M0)               r8.0<1>:uw    r9.1<2;1,0>:uw                   {$5.src}
        mov (8|M0)               r43.0<1>:f    r10.0<1;1,0>:hf                  {I@5}
        mov (8|M0)               r59.0<1>:f    r26.0<1;1,0>:hf                  {I@4}
        mov (8|M0)               r13.0<1>:uw   r19.1<2;1,0>:uw                 
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r60.0<1;0>:f      r6.6<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r44.0<1;0>:f      r6.6<0>:f        {Compacted}
        and (8|M0)               r23.0<1>:d    r23.0<1;1,0>:d    1020:w               {Compacted,I@4}
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     1020:w               {Compacted,I@4}
        mov (8|M0)               r9.0<1>:uw    r20.0<2;1,0>:uw                  {$6.dst}
        mov (8|M0)               r58.0<1>:f    r8.0<1;1,0>:hf                   {I@5}
        mov (8|M0)               r24.0<1>:uw   r17.0<2;1,0>:uw                  {$5.dst}
        mov (8|M0)               r41.0<1>:f    r13.0<1;1,0>:hf                  {I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r59.0<1;0>:f      r3.7<0>:f        {Compacted,F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r43.0<1;0>:f      r3.7<0>:f        {Compacted}
        sync.nop                             null                             {Compacted,I@3}
// send: load.slm.d32: pairs[byte] of a gate or up nibble byte (two weights as half2).
        send.slm (8|M0)          r12      r7      null:0  0x0            0x02100500           {$11} // wr:1+0, rd:1; load.slm.d32.a32
// send: load.slm.d32: pairs[byte] of a gate or up nibble byte (two weights as half2).
        send.slm (8|M0)          r3       r23     null:0  0x0            0x02100500           {A@1,$0} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               r13.0<1>:ud   r33.0<1;1,0>:ud   22:w              
        shr (8|M0)               r15.0<1>:ud   r29.0<1;1,0>:ud   22:w              
        mov (8|M0)               r2.0<1>:uw    r17.1<2;1,0>:uw                  {$9.src}
        mov (8|M0)               r99.0<1>:f    r9.0<1;1,0>:hf                   {I@5}
        mov (8|M0)               r8.0<1>:uw    r20.1<2;1,0>:uw                 
        mov (8|M0)               r90.0<1>:f    r24.0<1;1,0>:hf                  {I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r58.0<1;0>:f      r6.7<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r41.0<1;0>:f      r6.7<0>:f        {Compacted}
        and (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    1020:w               {Compacted,I@4}
        and (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    1020:w               {Compacted,I@4}
        mov (8|M0)               r6.0<1>:uw    r18.0<2;1,0>:uw                  {$10.dst}
        mov (8|M0)               r22.0<1>:uw   r14.0<2;1,0>:uw                  {$9.dst}
        mov (8|M0)               r107.0<1>:f   r2.0<1;1,0>:hf                   {I@6}
        mov (8|M0)               r98.0<1>:f    r8.0<1;1,0>:hf                   {I@5}
        sync.nop                             null                             {Compacted,$7.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r90.0<1;0>:f      r16.0<0>:f       {Compacted,F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r99.0<1;0>:f      r16.0<0>:f       {Compacted}
        sync.nop                             null                             {Compacted,I@4}
// send: load.slm.d32: pairs[byte] of a gate or up nibble byte (two weights as half2).
        send.slm (8|M0)          r10      r13     null:0  0x0            0x02100500           {$1} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,I@3}
// send: load.slm.d32: pairs[byte] of a gate or up nibble byte (two weights as half2).
        send.slm (8|M0)          r19      r15     null:0  0x0            0x02100500           {$2} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r20.0<1>:d    r30.0<1;1,0>:d    2:w               {Compacted}
        shl (8|M0)               r8.0<1>:d     r34.0<1;1,0>:d    2:w               {Compacted,F@3}
        mov (8|M0)               r7.0<1>:uw    r14.1<2;1,0>:uw                  {$11.src}
        mov (8|M0)               r97.0<1>:f    r6.0<1;1,0>:hf                   {I@5}
        mov (8|M0)               r106.0<1>:f   r22.0<1;1,0>:hf                  {I@4}
        mov (8|M0)               r2.0<1>:uw    r18.1<2;1,0>:uw                 
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r107.0<1;0>:f     r11.0<0>:f       {Compacted,$8.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r98.0<1;0>:f      r11.0<0>:f       {Compacted}
        and (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    1020:w               {Compacted,I@4}
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     1020:w               {Compacted,I@4}
        mov (8|M0)               r14.0<1>:uw   r3.0<2;1,0>:uw                   {$0.dst}
        mov (8|M0)               r105.0<1>:f   r7.0<1;1,0>:hf                   {I@5}
        mov (8|M0)               r21.0<1>:uw   r12.0<2;1,0>:uw                  {$11.dst}
        mov (8|M0)               r96.0<1>:f    r2.0<1;1,0>:hf                   {I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r106.0<1;0>:f     r16.1<0>:f       {Compacted,F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r97.0<1;0>:f      r16.1<0>:f       {Compacted}
        sync.nop                             null                             {Compacted,I@3}
// send: load.slm.d32: pairs[byte] of a gate or up nibble byte (two weights as half2).
        send.slm (8|M0)          r9       r8      null:0  0x0            0x02100500           {$3} // wr:1+0, rd:1; load.slm.d32.a32
// send: load.slm.d32: pairs[byte] of a gate or up nibble byte (two weights as half2).
        send.slm (8|M0)          r17      r20     null:0  0x0            0x02100500           {$4} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               r18.0<1>:ud   r30.0<1;1,0>:ud   6:w              
        shr (8|M0)               r2.0<1>:ud    r34.0<1;1,0>:ud   6:w               {F@3}
        mov (8|M0)               r13.0<1>:uw   r12.1<2;1,0>:uw                  {$1.src}
        mov (8|M0)               r95.0<1>:f    r14.0<1;1,0>:hf                  {I@5}
        mov (8|M0)               r7.0<1>:uw    r3.1<2;1,0>:uw                  
        mov (8|M0)               r104.0<1>:f   r21.0<1;1,0>:hf                  {I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r105.0<1;0>:f     r11.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r96.0<1;0>:f      r11.1<0>:f       {Compacted}
        and (8|M0)               r18.0<1>:d    r18.0<1;1,0>:d    1020:w               {Compacted,I@4}
        and (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     1020:w               {Compacted,I@4}
        mov (8|M0)               r12.0<1>:uw   r19.0<2;1,0>:uw                  {$2.dst}
        mov (8|M0)               r103.0<1>:f   r13.0<1;1,0>:hf                  {I@5}
        mov (8|M0)               r94.0<1>:f    r7.0<1;1,0>:hf                   {I@4}
        mov (8|M0)               r23.0<1>:uw   r10.0<2;1,0>:uw                  {$1.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r104.0<1;0>:f     r16.2<0>:f       {Compacted,F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r95.0<1;0>:f      r16.2<0>:f       {Compacted}
// send: load.slm.d32: pairs[byte] of a gate or up nibble byte (two weights as half2).
        send.slm (8|M0)          r13      r2      null:0  0x0            0x02100500           {A@3,$5} // wr:1+0, rd:1; load.slm.d32.a32
// send: load.slm.d32: pairs[byte] of a gate or up nibble byte (two weights as half2).
        send.slm (8|M0)          r15      r18     null:0  0x0            0x02100500           {$6} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               r20.0<1>:ud   r30.0<1;1,0>:ud   14:w               {$4.src}
        shr (8|M0)               r7.0<1>:ud    r34.0<1;1,0>:ud   14:w               {F@3}
        mov (8|M0)               r8.0<1>:uw    r10.1<2;1,0>:uw                  {$3.src}
        mov (8|M0)               r93.0<1>:f    r12.0<1;1,0>:hf                  {I@5}
        mov (8|M0)               r102.0<1>:f   r23.0<1;1,0>:hf                  {I@4}
        mov (8|M0)               r6.0<1>:uw    r19.1<2;1,0>:uw                 
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r103.0<1;0>:f     r11.2<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r94.0<1;0>:f      r11.2<0>:f       {Compacted}
        and (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    1020:w               {Compacted,I@4}
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     1020:w               {Compacted,I@4}
        mov (8|M0)               r10.0<1>:uw   r17.0<2;1,0>:uw                  {$4.dst}
        mov (8|M0)               r101.0<1>:f   r8.0<1;1,0>:hf                   {I@5}
        mov (8|M0)               r24.0<1>:uw   r9.0<2;1,0>:uw                   {$3.dst}
        mov (8|M0)               r92.0<1>:f    r6.0<1;1,0>:hf                   {I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r102.0<1;0>:f     r16.3<0>:f       {Compacted,F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r93.0<1;0>:f      r16.3<0>:f       {Compacted}
// send: load.slm.d32: pairs[byte] of a gate or up nibble byte (two weights as half2).
        send.slm (8|M0)          r8       r7      null:0  0x0            0x02100500           {A@3,$7} // wr:1+0, rd:1; load.slm.d32.a32
// send: load.slm.d32: pairs[byte] of a gate or up nibble byte (two weights as half2).
        send.slm (8|M0)          r14      r20     null:0  0x0            0x02100500           {$8} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               r19.0<1>:ud   r30.0<1;1,0>:ud   22:w              
        shr (8|M0)               r6.0<1>:ud    r34.0<1;1,0>:ud   22:w               {F@3}
        mov (8|M0)               r2.0<1>:uw    r9.1<2;1,0>:uw                   {$5.src}
        mov (8|M0)               r91.0<1>:f    r10.0<1;1,0>:hf                  {I@5}
        mov (8|M0)               r100.0<1>:f   r24.0<1;1,0>:hf                  {I@4}
        mov (8|M0)               r3.0<1>:uw    r17.1<2;1,0>:uw                 
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r101.0<1;0>:f     r11.3<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r92.0<1;0>:f      r11.3<0>:f       {Compacted}
        and (8|M0)               r19.0<1>:d    r19.0<1;1,0>:d    1020:w               {Compacted,I@4}
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     1020:w               {Compacted,I@4}
(W)     shl (1|M0)               r2.4<1>:d     r5.2<0;1,0>:d     1:w              
        mov (8|M0)               r116.0<1>:f   r2.0<1;1,0>:hf                   {I@5}
        sync.nop                             null                             {Compacted,$6.dst}
        mov (8|M0)               r10.0<1>:uw   r15.0<2;1,0>:uw                  {F@5}
        mov (8|M0)               r22.0<1>:uw   r13.0<2;1,0>:uw                  {$5.dst}
        mov (8|M0)               r111.0<1>:f   r3.0<1;1,0>:hf                   {I@6}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r100.0<1;0>:f     r16.4<0>:f       {Compacted,F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r91.0<1;0>:f      r16.4<0>:f       {Compacted}
// send: load.slm.d32: pairs[byte] of a gate or up nibble byte (two weights as half2).
        send.slm (8|M0)          r24      r19     null:0  0x0            0x02100500           {A@5,$9} // wr:1+0, rd:1; load.slm.d32.a32
// send: load.slm.d32: pairs[byte] of a gate or up nibble byte (two weights as half2).
        send.slm (8|M0)          r3       r6      null:0  0x0            0x02100500           {A@3,$10} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$7.src}
        shr (8|M0)               r7.0<1>:ud    r80.0<1;1,0>:ud   r2.4<0;1,0>:d    {I@3}
        shr (8|M0)               r17.0<1>:ud   r77.0<1;1,0>:ud   r2.4<0;1,0>:d   
        mov (8|M0)               r110.0<1>:f   r10.0<1;1,0>:hf                  {I@4}
        mov (8|M0)               r115.0<1>:f   r22.0<1;1,0>:hf                  {I@3}
        mov (8|M0)               r12.0<1>:uw   r13.1<2;1,0>:uw                 
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r116.0<1;0>:f     r11.4<0>:f       {Compacted}
        mov (8|M0)               r18.0<1>:uw   r15.1<2;1,0>:uw                 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r111.0<1;0>:f     r11.4<0>:f       {Compacted}
(W)     shl (1|M0)               r12.4<1>:d    r5.2<0;1,0>:d     2:w              
        shl (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     4:w               {Compacted,I@5}
        shl (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    4:w               {Compacted,I@5}
        mov (8|M0)               r114.0<1>:f   r12.0<1;1,0>:hf                  {I@5}
        mov (8|M0)               r21.0<1>:uw   r8.0<2;1,0>:uw                   {$7.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r115.0<1;0>:f     r16.5<0>:f       {Compacted,F@4}
        mov (8|M0)               r109.0<1>:f   r18.0<1;1,0>:hf                  {I@5}
        mov (8|M0)               r9.0<1>:uw    r14.0<2;1,0>:uw                  {$8.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r110.0<1;0>:f     r16.5<0>:f       {Compacted}
        mov (8|M0)               r19.0<1>:uw   r8.1<2;1,0>:uw                   {$9.src}
        mov (8|M0)               r22.0<1>:uw   r14.1<2;1,0>:uw                 
        sync.nop                             null                             {Compacted,$12.dst}
        shr (8|M0)               acc2.0<1>:ud  r79.0<1;1,0>:ud   r12.4<0;1,0>:d   {I@7}
        sync.nop                             null                             {Compacted,$10.src}
        shr (8|M0)               r6.0<1>:ud    r76.0<1;1,0>:ud   r12.4<0;1,0>:d   {$13.dst}
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     48:w               {Compacted,I@7}
        and (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    48:w               {Compacted,I@7}
        mov (8|M0)               r113.0<1>:f   r21.0<1;1,0>:hf                  {I@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r114.0<1;0>:f     r11.5<0>:f       {Compacted,F@5}
        mov (8|M0)               r108.0<1>:f   r9.0<1;1,0>:hf                   {I@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r109.0<1;0>:f     r11.5<0>:f       {Compacted,F@5}
        mov (8|M0)               r12.0<1>:uw   r3.0<2;1,0>:uw                   {$10.dst}
        mov (8|M0)               r112.0<1>:f   r19.0<1;1,0>:hf                  {I@7}
        mov (8|M0)               r117.0<1>:f   r22.0<1;1,0>:hf                  {I@6}
        bfn.0xF8 (8|M0)          r7.0<1>:ud    acc2.0<1;0>:ud    r5.4<0;0>:ud      r7.0<1>:ud       {I@3} // s0&s1|s2
        bfn.0xF8 (8|M0)          r17.0<1>:ud   r6.0<1;0>:ud      r5.4<0;0>:ud      r17.0<1>:ud      {I@3} // s0&s1|s2
        mov (8|M0)               r2.0<1>:uw    r24.0<2;1,0>:uw                  {$9.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r113.0<1;0>:f     r16.6<0>:f       {Compacted,F@6}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r108.0<1;0>:f     r16.6<0>:f       {Compacted,F@5}
        mov (8|M0)               r9.0<1>:uw    r3.1<2;1,0>:uw                  
        mov (8|M0)               r118.0<1>:f   r12.0<1;1,0>:hf                  {I@5}
        mov (8|M0)               r10.0<1>:uw   r24.1<2;1,0>:uw                 
        add (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     -32:w               {Compacted,I@5}
        add (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    -32:w               {Compacted,I@5}
        mov (8|M0)               r123.0<1>:f   r2.0<1;1,0>:hf                   {I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r112.0<1;0>:f     r11.6<0>:f       {Compacted,F@6}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r117.0<1;0>:f     r11.6<0>:f       {Compacted,F@6}
        mov (8|M0)               r120.0<1>:f   r9.0<1;1,0>:hf                   {I@4}
        mov (8|M0)               r119.0<1>:f   r10.0<1;1,0>:hf                  {I@3}
        mov (8|M0)               r13.0<1>:f    r7.0<1;1,0>:d                    {Compacted,I@2}
        mov (8|M0)               r14.0<1>:f    r17.0<1;1,0>:d                   {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r118.0<1;0>:f     r16.7<0>:f       {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r123.0<1;0>:f     r16.7<0>:f       {Compacted,F@7}
        mul (8|M0)               r122.0<1>:f   r81.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,F@4}
        mul (8|M0)               r121.0<1>:f   r78.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted,F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r120.0<1;0>:f     r11.7<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r119.0<1;0>:f     r11.7<0>:f       {Compacted}
        mad (8|M0)               r82.0<1>:f    r82.0<1;0>:f      acc0.0<1;0>:f     r122.0<1>:f      {Compacted,F@4}
        mad (8|M0)               r86.0<1>:f    r86.0<1;0>:f      acc1.0<1;0>:f     r121.0<1>:f      {Compacted,F@4}
// Token c = 1 (count > 1): the same decoded weights with xs_at[1]'s x, into gs[1] / us[1].
(~f1.0) goto (8|M0)                          L12512                  L12512                
L9912:
// send: load.ugm.d32x2t: xs_at[1] from the private area (cached).
(W)     send.ugm (1|M0)          r2       r40     null:0  0x0            0x02189580           {$11} // wr:1+0, rd:1; load.ugm.d32x2t.a64.ca.ca
        sync.nop                             null                             {Compacted,$11.dst}
(W)     addc (1|M0)              r3.0<1>:ud    r4.7<0;1,0>:ud    r2.0<0;1,0>:ud   {AccWrEn,A@1}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r7.0<1>:ud    r3.0<0;1,0>:ud    0x20:ud              {AccWrEn,I@2}
(W)     add3 (1|M0)              r3.1<1>:ud    r6.0<0;0>:ud      r4.3<0;0>:ud      r2.1<0>:ud       {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r9.0<1>:ud    r3.0<0;1,0>:ud    0x40:ud              {AccWrEn}
(W)     mov (1|M0)               r10.0<2>:d    r3.0<0;1,0>:d                   
(W)     mov (1|M0)               r10.1<2>:d    r3.1<0;1,0>:d                    {I@4}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
// send: load.ugm.d32x8t: eight x values of sub-block j.
(W)     send.ugm (1|M0)          r12      r10     null:0  0x0            0x0210C580           {A@2,$0} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r14.0<2>:d    r9.0<0;1,0>:d                   
(W)     add (1|M0)               r14.1<2>:ud   r11.0<0;1,0>:ud   r3.1<0;1,0>:ud   {I@2}
(W)     addc (1|M0)              r15.0<1>:ud   r3.0<0;1,0>:ud    0x60:ud              {AccWrEn}
// send: load.ugm.d32x8t: eight x values of sub-block j.
(W)     send.ugm (1|M0)          r13      r14     null:0  0x0            0x0210C580           {A@2,$1} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r16.0<2>:d    r7.0<0;1,0>:d                   
(W)     add (1|M0)               r16.1<2>:ud   r8.0<0;1,0>:ud    r3.1<0;1,0>:ud  
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
// send: load.ugm.d32x8t: eight x values of sub-block j.
(W)     send.ugm (1|M0)          r6       r16     null:0  0x0            0x0210C580           {A@2,$2} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r18.0<2>:d    r15.0<0;1,0>:d                  
(W)     add (1|M0)               r18.1<2>:ud   r2.0<0;1,0>:ud    r3.1<0;1,0>:ud   {I@2}
// send: load.ugm.d32x8t: eight x values of sub-block j.
(W)     send.ugm (1|M0)          r17      r18     null:0  0x0            0x0210C580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        mad (8|M0)               acc0.0<1>:f   r5.5<0;0>:f       r73.0<1;0>:f      r12.0<0>:f       {Compacted,$0.dst}
        mad (8|M0)               acc1.0<1>:f   r5.5<0;0>:f       r57.0<1;0>:f      r12.0<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r72.0<1;0>:f      r13.0<0>:f       {Compacted,$1.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r56.0<1;0>:f      r13.0<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r71.0<1;0>:f      r12.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r55.0<1;0>:f      r12.1<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r70.0<1;0>:f      r13.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r54.0<1;0>:f      r13.1<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r69.0<1;0>:f      r12.2<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r53.0<1;0>:f      r12.2<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r68.0<1;0>:f      r13.2<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r52.0<1;0>:f      r13.2<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r67.0<1;0>:f      r12.3<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r51.0<1;0>:f      r12.3<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r66.0<1;0>:f      r13.3<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r50.0<1;0>:f      r13.3<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r65.0<1;0>:f      r12.4<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r49.0<1;0>:f      r12.4<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r64.0<1;0>:f      r13.4<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r48.0<1;0>:f      r13.4<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r63.0<1;0>:f      r12.5<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r47.0<1;0>:f      r12.5<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r62.0<1;0>:f      r13.5<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r46.0<1;0>:f      r13.5<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r61.0<1;0>:f      r12.6<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r45.0<1;0>:f      r12.6<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r60.0<1;0>:f      r13.6<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r44.0<1;0>:f      r13.6<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r59.0<1;0>:f      r12.7<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r43.0<1;0>:f      r12.7<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r58.0<1;0>:f      r13.7<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r41.0<1;0>:f      r13.7<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r90.0<1;0>:f      r6.0<0>:f        {Compacted,$2.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r99.0<1;0>:f      r6.0<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r107.0<1;0>:f     r17.0<0>:f       {Compacted,$3.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r98.0<1;0>:f      r17.0<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r106.0<1;0>:f     r6.1<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r97.0<1;0>:f      r6.1<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r105.0<1;0>:f     r17.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r96.0<1;0>:f      r17.1<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r104.0<1;0>:f     r6.2<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r95.0<1;0>:f      r6.2<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r103.0<1;0>:f     r17.2<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r94.0<1;0>:f      r17.2<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r102.0<1;0>:f     r6.3<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r93.0<1;0>:f      r6.3<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r101.0<1;0>:f     r17.3<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r92.0<1;0>:f      r17.3<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r100.0<1;0>:f     r6.4<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r91.0<1;0>:f      r6.4<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r116.0<1;0>:f     r17.4<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r111.0<1;0>:f     r17.4<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r115.0<1;0>:f     r6.5<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r110.0<1;0>:f     r6.5<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r114.0<1;0>:f     r17.5<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r109.0<1;0>:f     r17.5<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r113.0<1;0>:f     r6.6<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r108.0<1;0>:f     r6.6<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r112.0<1;0>:f     r17.6<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r117.0<1;0>:f     r17.6<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r118.0<1;0>:f     r6.7<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r123.0<1;0>:f     r6.7<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r120.0<1;0>:f     r17.7<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r119.0<1;0>:f     r17.7<0>:f       {Compacted}
        mad (8|M0)               r83.0<1>:f    r83.0<1;0>:f      acc0.0<1;0>:f     r122.0<1>:f      {Compacted}
        mad (8|M0)               r87.0<1>:f    r87.0<1;0>:f      acc1.0<1;0>:f     r121.0<1>:f      {Compacted}
// Token c = 2 (count > 2): the same decoded weights with xs_at[2]'s x, into gs[2] / us[2].
(~f0.1) goto (8|M0)                          L12512                  L12512                
L10784:
// send: load.ugm.d32x2t: xs_at[2] from the private area (cached).
(W)     send.ugm (1|M0)          r2       r38     null:0  0x0            0x02189580           {$4} // wr:1+0, rd:1; load.ugm.d32x2t.a64.ca.ca
        sync.nop                             null                             {Compacted,$4.dst}
(W)     addc (1|M0)              r3.0<1>:ud    r4.7<0;1,0>:ud    r2.0<0;1,0>:ud   {AccWrEn,A@1}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r7.0<1>:ud    r3.0<0;1,0>:ud    0x20:ud              {AccWrEn,I@2}
(W)     add3 (1|M0)              r3.1<1>:ud    r6.0<0;0>:ud      r4.3<0;0>:ud      r2.1<0>:ud       {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r9.0<1>:ud    r3.0<0;1,0>:ud    0x40:ud              {AccWrEn}
(W)     mov (1|M0)               r10.0<2>:d    r3.0<0;1,0>:d                   
(W)     mov (1|M0)               r10.1<2>:d    r3.1<0;1,0>:d                    {I@4}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
// send: load.ugm.d32x8t: eight x values of sub-block j.
(W)     send.ugm (1|M0)          r12      r10     null:0  0x0            0x0210C580           {A@2,$5} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r14.0<2>:d    r9.0<0;1,0>:d                   
(W)     add (1|M0)               r14.1<2>:ud   r11.0<0;1,0>:ud   r3.1<0;1,0>:ud   {I@2}
(W)     addc (1|M0)              r15.0<1>:ud   r3.0<0;1,0>:ud    0x60:ud              {AccWrEn}
// send: load.ugm.d32x8t: eight x values of sub-block j.
(W)     send.ugm (1|M0)          r13      r14     null:0  0x0            0x0210C580           {A@2,$6} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r16.0<2>:d    r7.0<0;1,0>:d                   
(W)     add (1|M0)               r16.1<2>:ud   r8.0<0;1,0>:ud    r3.1<0;1,0>:ud  
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
// send: load.ugm.d32x8t: eight x values of sub-block j.
(W)     send.ugm (1|M0)          r6       r16     null:0  0x0            0x0210C580           {A@2,$7} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r18.0<2>:d    r15.0<0;1,0>:d                  
(W)     add (1|M0)               r18.1<2>:ud   r2.0<0;1,0>:ud    r3.1<0;1,0>:ud   {I@2}
// send: load.ugm.d32x8t: eight x values of sub-block j.
(W)     send.ugm (1|M0)          r17      r18     null:0  0x0            0x0210C580           {A@1,$8} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        mad (8|M0)               acc0.0<1>:f   r5.5<0;0>:f       r73.0<1;0>:f      r12.0<0>:f       {Compacted,$5.dst}
        mad (8|M0)               acc1.0<1>:f   r5.5<0;0>:f       r57.0<1;0>:f      r12.0<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r72.0<1;0>:f      r13.0<0>:f       {Compacted,$6.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r56.0<1;0>:f      r13.0<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r71.0<1;0>:f      r12.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r55.0<1;0>:f      r12.1<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r70.0<1;0>:f      r13.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r54.0<1;0>:f      r13.1<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r69.0<1;0>:f      r12.2<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r53.0<1;0>:f      r12.2<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r68.0<1;0>:f      r13.2<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r52.0<1;0>:f      r13.2<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r67.0<1;0>:f      r12.3<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r51.0<1;0>:f      r12.3<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r66.0<1;0>:f      r13.3<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r50.0<1;0>:f      r13.3<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r65.0<1;0>:f      r12.4<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r49.0<1;0>:f      r12.4<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r64.0<1;0>:f      r13.4<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r48.0<1;0>:f      r13.4<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r63.0<1;0>:f      r12.5<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r47.0<1;0>:f      r12.5<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r62.0<1;0>:f      r13.5<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r46.0<1;0>:f      r13.5<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r61.0<1;0>:f      r12.6<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r45.0<1;0>:f      r12.6<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r60.0<1;0>:f      r13.6<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r44.0<1;0>:f      r13.6<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r59.0<1;0>:f      r12.7<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r43.0<1;0>:f      r12.7<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r58.0<1;0>:f      r13.7<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r41.0<1;0>:f      r13.7<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r90.0<1;0>:f      r6.0<0>:f        {Compacted,$7.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r99.0<1;0>:f      r6.0<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r107.0<1;0>:f     r17.0<0>:f       {Compacted,$8.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r98.0<1;0>:f      r17.0<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r106.0<1;0>:f     r6.1<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r97.0<1;0>:f      r6.1<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r105.0<1;0>:f     r17.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r96.0<1;0>:f      r17.1<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r104.0<1;0>:f     r6.2<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r95.0<1;0>:f      r6.2<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r103.0<1;0>:f     r17.2<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r94.0<1;0>:f      r17.2<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r102.0<1;0>:f     r6.3<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r93.0<1;0>:f      r6.3<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r101.0<1;0>:f     r17.3<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r92.0<1;0>:f      r17.3<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r100.0<1;0>:f     r6.4<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r91.0<1;0>:f      r6.4<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r116.0<1;0>:f     r17.4<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r111.0<1;0>:f     r17.4<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r115.0<1;0>:f     r6.5<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r110.0<1;0>:f     r6.5<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r114.0<1;0>:f     r17.5<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r109.0<1;0>:f     r17.5<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r113.0<1;0>:f     r6.6<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r108.0<1;0>:f     r6.6<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r112.0<1;0>:f     r17.6<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r117.0<1;0>:f     r17.6<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r118.0<1;0>:f     r6.7<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r123.0<1;0>:f     r6.7<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r120.0<1;0>:f     r17.7<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r119.0<1;0>:f     r17.7<0>:f       {Compacted}
        mad (8|M0)               r84.0<1>:f    r84.0<1;0>:f      acc0.0<1;0>:f     r122.0<1>:f      {Compacted}
        mad (8|M0)               r88.0<1>:f    r88.0<1;0>:f      acc1.0<1;0>:f     r121.0<1>:f      {Compacted}
// Token c = 3 (count > 3): the same decoded weights with xs_at[3]'s x, into gs[3] / us[3].
(~f0.0) goto (8|M0)                          L12512                  L12512                
L11656:
// send: load.ugm.d32x2t: xs_at[3] from the private area (cached).
(W)     send.ugm (1|M0)          r2       r36     null:0  0x0            0x02189580           {$9} // wr:1+0, rd:1; load.ugm.d32x2t.a64.ca.ca
        sync.nop                             null                             {Compacted,$9.dst}
(W)     addc (1|M0)              r3.0<1>:ud    r4.7<0;1,0>:ud    r2.0<0;1,0>:ud   {AccWrEn,A@1}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r7.0<1>:ud    r3.0<0;1,0>:ud    0x20:ud              {AccWrEn,I@2}
(W)     add3 (1|M0)              r3.1<1>:ud    r6.0<0;0>:ud      r4.3<0;0>:ud      r2.1<0>:ud       {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r9.0<1>:ud    r3.0<0;1,0>:ud    0x40:ud              {AccWrEn}
(W)     mov (1|M0)               r10.0<2>:d    r3.0<0;1,0>:d                   
(W)     mov (1|M0)               r10.1<2>:d    r3.1<0;1,0>:d                    {I@4}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
// send: load.ugm.d32x8t: eight x values of sub-block j.
(W)     send.ugm (1|M0)          r12      r10     null:0  0x0            0x0210C580           {A@2,$10} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r14.0<2>:d    r9.0<0;1,0>:d                   
(W)     add (1|M0)               r14.1<2>:ud   r11.0<0;1,0>:ud   r3.1<0;1,0>:ud   {I@2}
(W)     addc (1|M0)              r15.0<1>:ud   r3.0<0;1,0>:ud    0x60:ud              {AccWrEn}
// send: load.ugm.d32x8t: eight x values of sub-block j.
(W)     send.ugm (1|M0)          r13      r14     null:0  0x0            0x0210C580           {A@2,$11} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r16.0<2>:d    r7.0<0;1,0>:d                   
(W)     add (1|M0)               r16.1<2>:ud   r8.0<0;1,0>:ud    r3.1<0;1,0>:ud  
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
// send: load.ugm.d32x8t: eight x values of sub-block j.
(W)     send.ugm (1|M0)          r6       r16     null:0  0x0            0x0210C580           {A@2,$0} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r18.0<2>:d    r15.0<0;1,0>:d                  
(W)     add (1|M0)               r18.1<2>:ud   r2.0<0;1,0>:ud    r3.1<0;1,0>:ud   {I@2}
// send: load.ugm.d32x8t: eight x values of sub-block j.
(W)     send.ugm (1|M0)          r17      r18     null:0  0x0            0x0210C580           {A@1,$1} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        mad (8|M0)               acc0.0<1>:f   r5.5<0;0>:f       r73.0<1;0>:f      r12.0<0>:f       {Compacted,$10.dst}
        mad (8|M0)               acc1.0<1>:f   r5.5<0;0>:f       r57.0<1;0>:f      r12.0<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r72.0<1;0>:f      r13.0<0>:f       {Compacted,$11.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r56.0<1;0>:f      r13.0<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r71.0<1;0>:f      r12.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r55.0<1;0>:f      r12.1<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r70.0<1;0>:f      r13.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r54.0<1;0>:f      r13.1<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r69.0<1;0>:f      r12.2<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r53.0<1;0>:f      r12.2<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r68.0<1;0>:f      r13.2<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r52.0<1;0>:f      r13.2<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r67.0<1;0>:f      r12.3<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r51.0<1;0>:f      r12.3<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r66.0<1;0>:f      r13.3<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r50.0<1;0>:f      r13.3<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r65.0<1;0>:f      r12.4<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r49.0<1;0>:f      r12.4<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r64.0<1;0>:f      r13.4<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r48.0<1;0>:f      r13.4<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r63.0<1;0>:f      r12.5<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r47.0<1;0>:f      r12.5<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r62.0<1;0>:f      r13.5<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r46.0<1;0>:f      r13.5<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r61.0<1;0>:f      r12.6<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r45.0<1;0>:f      r12.6<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r60.0<1;0>:f      r13.6<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r44.0<1;0>:f      r13.6<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r59.0<1;0>:f      r12.7<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r43.0<1;0>:f      r12.7<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r58.0<1;0>:f      r13.7<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r41.0<1;0>:f      r13.7<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r90.0<1;0>:f      r6.0<0>:f        {Compacted,$0.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r99.0<1;0>:f      r6.0<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r107.0<1;0>:f     r17.0<0>:f       {Compacted,$1.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r98.0<1;0>:f      r17.0<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r106.0<1;0>:f     r6.1<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r97.0<1;0>:f      r6.1<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r105.0<1;0>:f     r17.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r96.0<1;0>:f      r17.1<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r104.0<1;0>:f     r6.2<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r95.0<1;0>:f      r6.2<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r103.0<1;0>:f     r17.2<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r94.0<1;0>:f      r17.2<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r102.0<1;0>:f     r6.3<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r93.0<1;0>:f      r6.3<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r101.0<1;0>:f     r17.3<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r92.0<1;0>:f      r17.3<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r100.0<1;0>:f     r6.4<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r91.0<1;0>:f      r6.4<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r116.0<1;0>:f     r17.4<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r111.0<1;0>:f     r17.4<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r115.0<1;0>:f     r6.5<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r110.0<1;0>:f     r6.5<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r114.0<1;0>:f     r17.5<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r109.0<1;0>:f     r17.5<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r113.0<1;0>:f     r6.6<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r108.0<1;0>:f     r6.6<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r112.0<1;0>:f     r17.6<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r117.0<1;0>:f     r17.6<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r118.0<1;0>:f     r6.7<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r123.0<1;0>:f     r6.7<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r120.0<1;0>:f     r17.7<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r119.0<1;0>:f     r17.7<0>:f       {Compacted}
        mad (8|M0)               r85.0<1>:f    r85.0<1;0>:f      acc0.0<1;0>:f     r122.0<1>:f      {Compacted}
        mad (8|M0)               r89.0<1>:f    r89.0<1;0>:f      acc1.0<1;0>:f     r121.0<1>:f      {Compacted}
L12512:
        join (8|M0)                          L12592                                
// j++ while j < 7.
L12528:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.2<0;1,0>:ud    0x7:uw             
(~f1.1) goto (8|M0)                          L12592                  L12592                
L12560:
(W)     add (1|M0)               r5.2<1>:d     r5.2<0;1,0>:d     1:w              
(W)     jmpi                                 L5152                                
L12592:
        join (8|M0)                          L12784                                
// Next block: g, u += 1088; b++ while b < k / 256.
L12608:
(W)     addc (1|M0)              r6.0<1>:ud    r4.5<0;1,0>:ud    0x440:ud              {AccWrEn,A@1}
(W)     add (1|M0)               r36.4<1>:d    r36.4<0;1,0>:d    1:w              
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r36.4<0;1,0>:ud   r4.0<0;1,0>:ud   {I@2}
(W)     add (1|M0)               r4.1<1>:ud    r2.0<0;1,0>:ud    r4.1<0;1,0>:ud   {I@2}
(W)     addc (1|M0)              r2.0<1>:ud    r4.4<0;1,0>:ud    0x440:ud              {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r36.5<1>:ud   r3.0<0;1,0>:ud    r36.5<0;1,0>:ud  {I@1}
(~f1.1) goto (8|M0)                          L12784                  L12784                
L12736:
(W)     mov (1|M0)               r4.4<1>:d     r2.0<0;1,0>:d                   
(W)     mov (1|M0)               r4.5<1>:d     r6.0<0;1,0>:d                   
(W)     jmpi                                 L4472                                
L12784:
        join (8|M0)                          L14048                                
// Epilogue: for c < count, act[in[c] * n + first + lane] = g * rcp(1 + exp2(-g log2 e)) * u.
L12800:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r4.6<0;1,0>:d     0:w              
(f0.0)  goto (8|M0)                          L14048                  L14048                
L12832:
        mov (8|M0)               r2.0<1>:d     r37.0<1;1,0>:uw                 
        mul (8|M0)               r8.0<1>:f     r82.0<1;1,0>:f    -1.442695e+00:f              
        addc (8|M0)              r3.0<1>:ud    r36.2<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
(W)     mov (1|M0)               r10.0<1>:f    r39.0<0;1,0>:f                   {Compacted,$15.src}
        shl (8|M0)               r6.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@1}
        shl (8|M0)               r7.0<1>:d     acc0.0<1;1,0>:d   2:w              
        shr (8|M0)               r3.0<1>:ud    r3.0<1;1,0>:ud    30:w              
        addc (8|M0)              r126.0<1>:ud  r6.0<1;1,0>:ud    r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        or (8|M0)                r7.0<1>:d     r7.0<1;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@2}
        sync.nop                             null                             {Compacted,F@2}
        sync.nop                             null                             {Compacted,$14.src}
        math.exp (8|M0)          r9.0<1>:f     r8.0<1;1,0>:f                    {$2}
        add3 (8|M0)              r125.0<1>:ud  acc0.0<1;0>:ud    r7.0<1;0>:ud      r5.1<0>:ud       {I@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r10.0<0;1,0>:ud   r5.6<0;1,0>:uw   {F@1}
(W)     mach (1|M0)              r12.0<1>:ud   r10.0<0;1,0>:ud   r5.3<0;1,0>:ud   {AccWrEn}
        add (8|M0)               r9.0<1>:f     r9.0<1;1,0>:f     1.0:f               {Compacted,$2.dst}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r9.0<1;1,0>:f                    {$3}
(W)     shl (1|M0)               r3.0<1>:d     r11.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     shl (1|M0)               r3.2<1>:d     r12.0<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r3.1<1>:ud    r11.0<0;1,0>:ud   30:w              
        addc (8|M0)              r7.0<1>:ud    r126.0<1;1,0>:ud  r3.0<0;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r4.6<0;1,0>:d     1:w              
        mul (8|M0)               acc2.0<1>:f   r82.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,$3.dst}
(W)     or (1|M0)                r6.0<1>:d     r3.2<0;1,0>:d     r3.1<0;1,0>:d    {I@3}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mul (8|M0)               r2.0<1>:f     acc2.0<1;1,0>:f   r86.0<1;1,0>:f   {Compacted}
        add3 (8|M0)              r14.1<2>:ud   r8.0<1;0>:ud      r125.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r14.0<2>:d    r7.0<1;1,0>:d                   
// send: store.ugm.d32: act row in[0].
        send.ugm (8|M0)          null     r14     r2:1    0x0            0x04000584           {A@1,$4} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.1)  goto (8|M0)                          L14048                  L14048                
L13216:
        mul (8|M0)               r2.0<1>:f     r83.0<1;1,0>:f    -1.442695e+00:f               {$4.src}
(W)     mov (1|M0)               r7.0<1>:d     r39.1<0;1,0>:d                  
        sync.nop                             null                             {Compacted,F@1}
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {$5}
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.6<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.3<0;1,0>:ud   {AccWrEn}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$5.dst}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {$6}
(W)     shl (1|M0)               r10.0<1>:d    r8.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shl (1|M0)               r10.2<1>:d    r9.0<0;1,0>:d     2:w               {Compacted}
(W)     shr (1|M0)               r10.1<1>:ud   r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r11.0<1>:ud   r126.0<1;1,0>:ud  r10.0<0;1,0>:ud  {AccWrEn,Compacted,I@3}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r4.6<0;1,0>:ud    0x2:uw             
        mul (8|M0)               acc2.0<1>:f   r83.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$6.dst}
(W)     or (1|M0)                r2.0<1>:d     r10.2<0;1,0>:d    r10.1<0;1,0>:d   {I@3}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mul (8|M0)               r6.0<1>:f     acc2.0<1;1,0>:f   r87.0<1;1,0>:f   {Compacted}
        add3 (8|M0)              r14.1<2>:ud   r12.0<1;0>:ud     r125.0<1;0>:ud    r2.0<0>:ud       {I@1}
        mov (8|M0)               r14.0<2>:d    r11.0<1;1,0>:d                  
// send: store.ugm.d32: act row in[1].
        send.ugm (8|M0)          null     r14     r6:1    0x0            0x04000584           {A@1,$7} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L14048                  L14048                
L13504:
        mul (8|M0)               r2.0<1>:f     r84.0<1;1,0>:f    -1.442695e+00:f              
(W)     mov (1|M0)               r7.0<1>:d     r39.2<0;1,0>:d                  
        sync.nop                             null                             {Compacted,F@1}
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {$8}
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.6<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.3<0;1,0>:ud   {AccWrEn}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$8.dst}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {$9}
(W)     shl (1|M0)               r10.0<1>:d    r8.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shl (1|M0)               r10.2<1>:d    r9.0<0;1,0>:d     2:w               {Compacted}
(W)     shr (1|M0)               r10.1<1>:ud   r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r11.0<1>:ud   r126.0<1;1,0>:ud  r10.0<0;1,0>:ud  {AccWrEn,Compacted,I@3}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r4.6<0;1,0>:d     3:w              
        mul (8|M0)               acc2.0<1>:f   r84.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$9.dst}
(W)     or (1|M0)                r2.0<1>:d     r10.2<0;1,0>:d    r10.1<0;1,0>:d   {I@3}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mul (8|M0)               r6.0<1>:f     acc2.0<1;1,0>:f   r88.0<1;1,0>:f   {Compacted,$7.src}
        add3 (8|M0)              r14.1<2>:ud   r12.0<1;0>:ud     r125.0<1;0>:ud    r2.0<0>:ud       {I@1}
        mov (8|M0)               r14.0<2>:d    r11.0<1;1,0>:d                  
// send: store.ugm.d32: act row in[2].
        send.ugm (8|M0)          null     r14     r6:1    0x0            0x04000584           {A@1,$10} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.1)  goto (8|M0)                          L14048                  L14048                
L13792:
        mul (8|M0)               r2.0<1>:f     r85.0<1;1,0>:f    -1.442695e+00:f              
(W)     mov (1|M0)               r7.0<1>:d     r39.3<0;1,0>:d                  
        sync.nop                             null                             {Compacted,F@1}
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {$11}
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.6<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.3<0;1,0>:ud   {AccWrEn}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$11.dst}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {$0}
(W)     shl (1|M0)               r10.0<1>:d    r8.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shl (1|M0)               r10.2<1>:d    r9.0<0;1,0>:d     2:w               {Compacted}
(W)     shr (1|M0)               r10.1<1>:ud   r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r11.0<1>:ud   r126.0<1;1,0>:ud  r10.0<0;1,0>:ud  {AccWrEn,Compacted,I@3}
        mul (8|M0)               acc2.0<1>:f   r85.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$0.dst}
(W)     or (1|M0)                r2.0<1>:d     r10.2<0;1,0>:d    r10.1<0;1,0>:d   {I@2}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mul (8|M0)               r6.0<1>:f     acc2.0<1;1,0>:f   r89.0<1;1,0>:f   {Compacted,$10.src}
        add3 (8|M0)              r14.1<2>:ud   r12.0<1;0>:ud     r125.0<1;0>:ud    r2.0<0>:ud       {I@1}
        mov (8|M0)               r14.0<2>:d    r11.0<1;1,0>:d                  
// send: store.ugm.d32: act row in[3].
        send.ugm (8|M0)          null     r14     r6:1    0x0            0x04000584           {A@1,$1} // wr:2+1, rd:0; store.ugm.d32.a64
L14048:
        join (8|M0)                          L14064                                
// Exit: the thread ends.
L14064:
(W)     mov (8|M0)               r127.0<1>:f   r35.0<1;1,0>:f                   {Compacted}
// send: end of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L14088:
(W)     mov (16|M0)              null<1>:ud    0x51E3A222:ud                             
(W)     mov (16|M0)              null<1>:ud    0x71C839E1:ud                             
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
