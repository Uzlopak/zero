// attn_prep_nvfp4: attn_prep for Qwen4 with the NVFP4 KV cache (source of truth; bootstrapped from
// ../attn_prep_nvfp4.cl; see src/qwen4/reference/qwen4_kv_nvfp4.hpp). Queries, normed and rotated keys are computed as attn_prep does,
// with the arithmetic Vulkan lowers to (sum16 order for the lane sum, native rsqrt / recip / exp2 / log2 / sin / cos);
// keys and values are then rounded to BF16 and stored as vLLM's `_store_qat_row` rows: [position][kv head][144 bytes],
// 128 bytes of E2M1 codes (byte b holds value 2b in its low nibble, 2b + 1 in its high one) then 16 E4M3 scales, one
// per group of 16 values. Grid (heads + kv heads, tokens), 128 work-items, subgroup 16 (SIMD16, the two halves M0 and
// M8 of each instruction): work-item `lane` owns values lane and lane + 128 of the 256-wide head (own0, own1, loaded once
// for the norm and reused by the loop), so each subgroup holds one whole group of 16 at a time.
// Stateful 32-bit addressing (the surface-state offsets in a0.0). The raw, weight and v rows and the q store are subgroup
// block operations (d32x16t: the 16 lanes' 16 consecutive floats in one message, a uniform address); only the step[0..3]
// read and, when half_dims is not a multiple of 16 (the rotation partner is then in another lane), the partner's two
// loads are per-lane 64-bit gathers. The byte stores of the codes and scales are per-lane (d8u32).
// SLM: partial [8] (one dword per subgroup) at 0x0.
// Registers: arguments qg r4.0-1, q_w r4.2-3, k_w r4.4-5, q r4.6-7, k r5.0-1, v r5.2-3, keys r5.4-5, values r5.6-7,
// step r6.0-1, heads r6.2, kv r6.3, width r6.4, rope r6.5. Surface offsets: qg r7.1, q_w r7.2, k_w r7.3, q r7.4, k r7.5,
// v r7.6, keys r7.7, values r8.0, step r8.1. r37 thread payload (r37.1 group x = head, r37.6 group y = token); step entry
// r39 (position r39.0, epsilon r39.2, rope_base r39.3); lane = work-item id r44 (then i); own0 r46, own1 r48; the row's
// byte offset ((position + token) * kv + slot) * 144 in r40.3; half_dims r38.4; result r54; scale r38.5; 1 / rope r38.6.
// Prologue: dispatch delivers the arguments in r1-r2 and r5-r8 (the cross-thread block), then the payload reads.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x80:ud              {I@2}
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mad (1|M0)               r127.2<1>:ud  r127.2<0;0>:ud    r127.0<0;0>:uw    0x60:uw              {I@1}
// Keep argument bytes 0-31 in r4.
(W)     mov (8|M0)               r4.0<1>:ud    r1.0<1;1,0>:ud                  
// send: per-thread payload (local ids) into r1-r2.
(W)     send.dc0 (8|M0)          r1       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:uw              {$0.src}
// send: per-thread payload (local id z) into r3.
(W)     send.dc0 (8|M0)          r3       r127    null:0  0x0            0x021842FD           {A@1,$1} // wr:1h+0, rd:1; oword aligned block read x2
        nop                    
        nop                    
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                              {$1.src}
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
// send: cross-thread payload: argument bytes 32-95 into r5-r6.
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x024844FD           {A@1,$2} // wr:1h+0, rd:4; oword aligned block read x8
(W)     mov (8|M0)               r37.0<1>:ud   r0.0<1;1,0>:ud                  
// send: cross-thread payload: the surface offsets into r7-r8.
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
// Surface offset of step into a0.0.
(W)     mov (1|M0)               a0.0<1>:ud    r8.1<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r2.0<1>:ud    4:w                               {$0.dst}
(W)     mov (1|M0)               r38.0<1>:d    r37.6<0;1,0>:d                   {I@4}
// send: load step[1] (tokens) into r3.
(W)     send.ugm (1|M0)          r3       r2      null:0  a0.0        0x22108500           {ExBSO,A@2,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$1.dst}
// A token >= tokens (group y) ends the thread.
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r38.0<0;1,0>:ud   r3.0<0;1,0>:ud   {I@1}
(~f0.0) goto (16|M0)                         L5920                  L5920                
L408:
(W)     mov (2|M0)               r2.0<1>:f     r6.0<1;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r38.1<1>:f    r37.1<0;1,0>:f                   {Compacted}
// send: load step[0..3] (position, tokens, epsilon, rope_base) into r39 (a 64-bit load).
(W)     send.ugm (1|M0)          r39      r2      null:0  0x0            0x0210B580           {A@2,$3} // wr:1+0, rd:1; load.ugm.d32x4t.a64
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r38.1<0;1,0>:ud   r6.2<0;1,0>:ud   {F@1}
// query = head < heads (f0.1); slot = query ? head : head - heads.
(f0.1)  goto (16|M0)                         L520                  L520                
L472:
// source = query ? (token * heads + slot) * 2 * width : (token * kv + slot) * width, in floats.
(W)     mul (1|M0)               acc0.0<1>:d   r38.0<0;1,0>:d    r6.6<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r9.0<1>:d     r38.0<0;1,0>:d    r6.3<0;1,0>:d    {Compacted}
(W)     add3 (1|M0)              r38.2<1>:d    r9.0<0;0>:d       r38.1<0;0>:d      -r6.2<0>:d       {I@1}
        goto (16|M0)                         L520                  L568                
L520:
        join (16|M0)                         L568                                
L536:
(W)     mul (1|M0)               acc0.0<1>:d   r38.0<0;1,0>:d    r6.4<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r38.0<0;1,0>:d    r6.2<0;1,0>:d    {Compacted,$3.src}
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     r38.1<0;1,0>:d   {Compacted,I@1}
(W)     shl (1|M0)               r38.2<1>:d    r3.0<0;1,0>:d     1:w               {Compacted,I@1}
L568:
        join (16|M0)                         L5920                                
L584:
(W)     mov (8|M0)               r41.0<1>:w    0x76543210:v                              
(W)     mul (1|M0)               acc0.0<1>:d   r38.2<0;1,0>:d    r6.8<0;1,0>:uw   {I@3}
        mov (16|M0)              r44.0<1>:d    r1.0<1;1,0>:uw                  
(W)     mach (1|M0)              r40.0<1>:d    r38.2<0;1,0>:d    r6.4<0;1,0>:d   
(W)     mov (1|M0)               r40.1<1>:d    r41.0<0;1,0>:uw                  {I@4}
(W)     add (8|M0)               r41.8<1>:w    r41.0<1;1,0>:w    8:w              
(W)     add3 (1|M0)              r38.3<1>:d    r40.0<0;0>:d      r44.0<0;0>:d      -r40.1<0>:d      {I@2}
// The subgroup's first value index (lane - sublane) and the block-read addresses of raw[source + first] and
// raw[source + first + 128] (query: qg, else k), as surface offset plus byte offset.
(f0.1)  goto (16|M0)                         L816                  L816                
L712:
        sync.nop                             null                             {Compacted,$3.src}
(W)     shl (1|M0)               r2.0<1>:d     r38.3<0;1,0>:d    2:w               {Compacted,I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r7.5<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r9.0<1>:d     r2.0<0;1,0>:d     512:w               {Compacted}
        sync.nop                             null                             {Compacted,F@1}
// send: block read of own0 = raw[first .. first + 15] from k (d32x16t, one dword a lane) into r42-r43 (key path).
(W)     send.ugm (1|M0)          r42      r3      null:0  a0.0        0x2220D500           {ExBSO,$4} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
// send: block read of own1 = raw[first + 128 ..] from k into r46-r47.
(W)     send.ugm (1|M0)          r46      r9      null:0  a0.0        0x2220D500           {ExBSO,A@1,$5} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        goto (16|M0)                         L816                  L920                
L816:
        join (16|M0)                         L920                                
L832:
(W)     shl (1|M0)               r2.0<1>:d     r38.3<0;1,0>:d    2:w               {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r7.1<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r9.0<1>:d     r2.0<0;1,0>:d     512:w               {Compacted,$5.src}
        sync.nop                             null                             {Compacted,F@1}
// send: block read of own0 from qg (query path) into r42.
(W)     send.ugm (1|M0)          r42      r3      null:0  a0.0        0x2220D500           {ExBSO,$4} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
// send: block read of own1 from qg into r46.
(W)     send.ugm (1|M0)          r46      r9      null:0  a0.0        0x2220D500           {ExBSO,A@1,$5} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
L920:
        join (16|M0)                         L5920                                
L936:
// square = fma(own0, own0, own1 * own1): the product, then the mad.
        mul (16|M0)              acc0.0<1>:f   r46.0<1;1,0>:f    r46.0<1;1,0>:f   {Compacted,$5.dst}
        cmp (16|M0)   (eq)f0.0   null<1>:w     r41.0<1;1,0>:w    0:w              
// sum16: the 16 lane values are copied into scalar-addressable pieces and added in Vulkan's subgroupAdd order:
// ((a0 + a1) + (a2 + a3)) + ((a4 + a5) + (a6 + a7)), then the same over lanes 8..15, then the two halves added.
        mad (16|M0)              r10.0<1>:f    acc0.0<1;0>:f     r42.0<1;0>:f      r42.0<1>:f       {$4.dst}
(W)     mov (4|M0)               r80.0<1>:ud   r10.0<1;1,0>:ud                  {F@1}
(W)     mov (4|M0)               r80.4<1>:ud   r10.4<1;1,0>:ud                 
(W)     mov (4|M0)               r81.0<1>:f    r11.0<1;1,0>:f                  
(W)     mov (4|M0)               r81.4<1>:ud   r11.4<1;1,0>:ud                 
// Lane 0 of each subgroup stores its sum: partial[subgroup].
(~f0.0) goto (16|M0)                         L1304                  L1304                
L1056:
        sync.nop                             null                             {Compacted,$3.src}
(W)     add (1|M0)               r2.0<1>:f     r80.0<0;1,0>:f    r80.1<0;1,0>:f   {Compacted,I@4}
(W)     add (1|M0)               r2.1<1>:f     r80.2<0;1,0>:f    r80.3<0;1,0>:f  
(W)     add (1|M0)               r3.1<1>:f     r80.4<0;1,0>:f    r80.5<0;1,0>:f   {I@3}
(W)     add (1|M0)               r3.2<1>:f     r80.6<0;1,0>:f    r80.7<0;1,0>:f  
(W)     add (1|M0)               r5.3<1>:f     r81.0<0;1,0>:f    r81.1<0;1,0>:f   {F@5}
(W)     add (1|M0)               r5.4<1>:f     r81.2<0;1,0>:f    r81.3<0;1,0>:f  
(W)     add (1|M0)               r8.3<1>:f     r81.4<0;1,0>:f    r81.5<0;1,0>:f   {I@2}
(W)     add (1|M0)               r8.4<1>:f     r81.6<0;1,0>:f    r81.7<0;1,0>:f  
(W)     add (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {Compacted,F@7}
(W)     add (1|M0)               r4.6<1>:f     r3.1<0;1,0>:f     r3.2<0;1,0>:f    {F@6}
(W)     add (1|M0)               r8.2<1>:f     r5.3<0;1,0>:f     r5.4<0;1,0>:f    {F@5}
(W)     add (1|M0)               r9.0<1>:f     r8.3<0;1,0>:f     r8.4<0;1,0>:f    {F@4}
(W)     add (1|M0)               r5.2<1>:f     r3.0<0;1,0>:f     r4.6<0;1,0>:f    {F@3}
(W)     add (1|M0)               r10.0<1>:f    r8.2<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@2}
(W)     shl (1|M0)               r11.0<1>:d    r37.8<0;1,0>:ub   2:w              
(W)     add (1|M0)               r2.0<1>:f     r5.2<0;1,0>:f     r10.0<0;1,0>:f   {Compacted,F@1}
// send: SLM store partial[subgroup] (one lane, subgroup * 4).
(W)     send.slm (1|M0)          null     r11     r2:1    0x0            0x02008504           {A@1,$6} // wr:1+1, rd:0; store.slm.d32x1t.a32
L1304:
        join (16|M0)                         L5920                                
L1320:
        sync.allrd                           ($3,$6)                
// SLM fence, then the workgroup barrier (signal, wait).
(W)     send.slm (1|M0)          r2       r37     null:0  0x0            0x0210001F           {$7} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r37.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$7.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$8} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (16|M0)   (gt)f1.1   null<1>:d     r6.4<0;1,0>:ud    r44.0<1;1,0>:ud 
// i = lane < width, else end of thread.
(~f1.1) goto (16|M0)                         L5920                  L5920                
L1456:
(W)     mov (1|M0)               r2.0<1>:ud    0x0:uw                             
(W)     mov (1|M0)               r13.1<1>:f    r6.4<0;1,0>:ud                  
        sync.nop                             null                             {Compacted,I@1}
        sync.nop                             null                             {Compacted,$8.src}
// send: SLM block load of the 8 partials (d32x8t) into r3-r10.
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x0210C500           {$9} // wr:1+0, rd:1; load.slm.d32x8t.a32
        sync.nop                             null                             {Compacted,$9.src}
(W)     add (1|M0)               r2.0<1>:d     r39.0<0;1,0>:d    r38.0<0;1,0>:d   {Compacted,$3.dst}
        sync.nop                             null                             {Compacted,F@1}
// total = the partials added in order; scale = rsqrt(total * recip(width) + epsilon): math.inv (1 / width) here, the
// multiply-add at 150, math.rsqt at 156. Also math.log (log2 rope_base) at 137 and math.inv (1 / rope) at 139.
(W)     math.inv (1|M0)          r14.0<1>:f    r13.1<0;1,0>:f                   {$10}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r6.6<0;1,0>:uw   {Compacted,I@1}
(W)     add (1|M0)               r4.6<1>:f     r3.0<0;1,0>:f     0.0:f               {Compacted,$9.dst}
(W)     mov (1|M0)               r38.7<1>:f    r2.0<0;1,0>:ud                   {Compacted}
(W)     add (1|M0)               r5.2<1>:f     r4.6<0;1,0>:f     r3.1<0;1,0>:f    {F@2}
(W)     mov (1|M0)               r2.1<1>:f     r6.5<0;1,0>:ud                  
(W)     add (1|M0)               r8.2<1>:f     r5.2<0;1,0>:f     r3.2<0;1,0>:f    {F@2}
(W)     math.log (1|M0)          r39.4<1>:f    r39.3<0;1,0>:f                   {$11}
(W)     add (1|M0)               r9.0<1>:f     r8.2<0;1,0>:f     r3.3<0;1,0>:f    {F@1}
(W)     math.inv (1|M0)          r38.6<1>:f    r2.1<0;1,0>:f                    {$12}
(W)     add (1|M0)               r10.0<1>:f    r9.0<0;1,0>:f     r3.4<0;1,0>:f    {Compacted,F@1}
(W)     mach (1|M0)              r9.0<1>:d     r2.0<0;1,0>:d     r6.3<0;1,0>:d    {Compacted,F@1}
(W)     add (1|M0)               r11.0<1>:f    r10.0<0;1,0>:f    r3.5<0;1,0>:f    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r38.0<0;1,0>:d    r6.4<0;1,0>:uw   {Compacted,$12.dst}
(W)     add (1|M0)               r12.0<1>:f    r11.0<0;1,0>:f    r3.6<0;1,0>:f    {Compacted,F@1}
(W)     mach (1|M0)              r10.0<1>:d    r38.0<0;1,0>:d    r6.2<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r13.0<1>:f    r12.0<0;1,0>:f    r3.7<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r4.6<1>:d     r10.0<0;1,0>:d    r38.1<0;1,0>:d   {I@1}
(W)     and (1|M0)               r2.0<1>:d     r6.5<0;1,0>:d     30:w               {Compacted}
        sync.allwr                           ($10,$11)                
(W)     mad (1|M0)               r15.0<1>:f    r39.2<0;0>:f      r14.0<0;0>:f      r13.0<0>:f       {Compacted,F@1}
(W)     mul (1|M0)               acc0.0<1>:d   r4.6<0;1,0>:d     r6.8<0;1,0>:uw   {I@2}
(W)     add3 (1|M0)              r3.0<1>:d     r9.0<0;0>:d       r38.1<0;0>:d      -r6.2<0>:d      
(W)     cmp (16|M0)   (eq)f1.0   null<1>:d     r2.0<0;1,0>:d     0:w               {I@3}
(W)     mach (1|M0)              r11.0<1>:d    r4.6<0;1,0>:d     r6.4<0;1,0>:d   
        sync.nop                             null                             {Compacted,F@1}
(W)     math.rsqt (1|M0)         r38.5<1>:f    r15.0<0;1,0>:f                   {$13}
// Row byte offset * 144 (r40.3); half_dims = rope / 2 and aligned = half_dims % 16 == 0 (f1.0).
(W)     mul (1|M0)               r40.3<1>:d    r3.0<0;1,0>:d     144:w               {Compacted,I@3}
(W)     shl (1|M0)               r5.2<1>:d     r11.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r38.4<1>:ud   r6.5<0;1,0>:ud    1:w              
// Selects between the query and key buffers' surface offsets by the uniform query flag.
(W&f0.1) sel (1|M0)              r39.5<1>:d    r4.0<0;1,0>:d     r5.0<0;1,0>:d   
(W&f0.1) sel (1|M0)              r39.6<1>:d    r4.1<0;1,0>:d     r5.1<0;1,0>:d   
(W&f0.1) sel (1|M0)              r39.7<1>:d    r4.2<0;1,0>:d     r4.4<0;1,0>:d   
(W&f0.1) sel (1|M0)              r40.2<1>:d    r4.3<0;1,0>:d     r4.5<0;1,0>:d   
(W)     shl (1|M0)               r50.0<1>:d    r40.1<0;1,0>:d    2:w               {Compacted}
(W)     mov (1|M0)               r50.1<1>:d    8:w                              
(W)     mov (1|M0)               r53.10<1>:uw  f1.0<0;1,0>:uw                   {Compacted}
(W)     add (1|M0)               r40.5<1>:d    r40.3<0;1,0>:d    128:w               {I@7}
(W)     add (1|M0)               r40.4<1>:d    r6.6<0;1,0>:d     r5.2<0;1,0>:d    {I@7}
// Loop over i = lane, lane + 128 (until i >= width; i += 128 at the end of the body).
L2032:
// result = (i < 128 ? own0 : own1) * scale * weight[i] (r54): own0 / own1 are reused, not reloaded.
        cmp (16|M0)   (lt)f1.0   null<1>:d     r44.0<1;1,0>:ud   0x80:uw             
(W)     mov (1|M0)               r50.2<1>:d    r44.0<0;1,0>:d                  
(f1.0)  sel (16|M0)              acc0.0<1>:f   r42.0<1;1,0>:f    r46.0<1;1,0>:f   {Compacted}
(W)     add (1|M0)               r40.6<1>:d    r50.2<0;1,0>:d    -r40.1<0;1,0>:d  {I@1}
        mul (16|M0)              r48.0<1>:f    acc0.0<1;1,0>:f   r38.5<0;1,0>:f   {Compacted,$13.dst}
// Weight block read: the subgroup's 16 weights q_w[i - sublane ..] (query) or k_w[..] (key) into r51.
(f0.1)  goto (16|M0)                         L2176                  L2176                
L2112:
(W)     mov (1|M0)               a0.0<1>:ud    r7.3<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$15.src}
(W)     shl (1|M0)               r2.0<1>:d     r40.6<0;1,0>:d    2:w               {Compacted,I@3}
// send: block read of q_w[first ..] (d32x16t) into r51.
(W)     send.ugm (1|M0)          r51      r2      null:0  a0.0        0x2220D500           {ExBSO,A@1,$6} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        goto (16|M0)                         L2176                  L2240                
L2176:
        join (16|M0)                         L2240                                
L2192:
(W)     mov (1|M0)               a0.0<1>:ud    r7.2<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$15.src}
(W)     shl (1|M0)               r2.0<1>:d     r40.6<0;1,0>:d    2:w               {Compacted,$6.src}
// send: block read of k_w[first ..] into r51.
(W)     send.ugm (1|M0)          r51      r2      null:0  a0.0        0x2220D500           {ExBSO,A@1,$6} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
L2240:
        join (16|M0)                         L5920                                
L2256:
// i < rope (f1.1) rotates, else keep result.
        cmp (16|M0)   (lt)f1.1   null<1>:d     r44.0<1;1,0>:ud   r6.5<0;1,0>:ud  
        sync.nop                             null                             {Compacted,$6.dst}
        sync.nop                             null                             {Compacted,$15.src}
        mul (16|M0)              r54.0<1>:f    r48.0<1;1,0>:f    r51.0<1;1,0>:f   {Compacted,F@1}
(~f1.1) goto (16|M0)                         L3224                  L3224                
L2312:
// pair = i < half_dims ? i : i - half_dims (no division) and other = i < half_dims ? i + half_dims : i - half_dims.
        cmp (16|M0)   (lt)f1.0   null<1>:d     r44.0<1;1,0>:ud   r38.4<0;1,0>:ud 
        add (16|M0)              r2.0<1>:d     r44.0<1;1,0>:d    -r38.4<0;1,0>:d  {Compacted,$1.src}
        sync.allrd                           ($0,$4,$5,$14)                
(f1.0)  sel (16|M0)              r10.0<1>:d    r44.0<1;1,0>:d    r2.0<1;1,0>:d    {Compacted,I@1}
        mov (16|M0)              r14.0<1>:f    r10.0<1;1,0>:ud                  {Compacted,I@1}
// angle = (float)at * exp2((-2 * pair * (1 / rope)) * log2(rope_base)): the product chain, math.exp (exp2) at 208, then
// the multiply by at; math.sin at 272 and math.cos at 274 of the angle.
        mul (16|M0)              acc0.0<1>:f   r14.0<1;1,0>:f    -2.0:f               {Compacted,F@1}
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r38.6<0;1,0>:f   {Compacted}
        mul (16|M0)              r14.0<1>:f    acc0.0<1;1,0>:f   r39.4<0;1,0>:f   {Compacted}
        add (16|M0)              r12.0<1>:d    r44.0<1;1,0>:d    r38.4<0;1,0>:d   {Compacted}
        sync.nop                             null                             {Compacted,F@1}
        math.exp (16|M0)         r16.0<1>:f    r14.0<1;1,0>:f                   {$7}
(W)     mov (1|M0)               f1.1<1>:uw    r53.10<0;1,0>:uw                
(f1.0)  sel (16|M0)              r56.0<1>:d    r12.0<1;1,0>:d    r2.0<1;1,0>:d    {Compacted,I@2}
        add (16|M0)              r60.0<1>:d    r40.0<0;1,0>:d    r56.0<1;1,0>:d   {Compacted,I@1}
        mul (16|M0)              r58.0<1>:f    r16.0<1;1,0>:f    r38.7<0;1,0>:f   {Compacted,$7.dst}
(W)     mov (1|M0)               r40.7<1>:d    r56.0<0;1,0>:d                  
(W)     mov (1|M0)               r50.3<1>:d    r60.0<0;1,0>:d                   {I@2}
// aligned (f1.1 false below) takes the block-read partner path at L2832; otherwise the per-lane gathers (L2512).
(f1.1)  goto (16|M0)                         L2832                  L2832                
L2512:
        shl (16|M0)              r2.0<1>:d     r60.0<1;1,0>:d    2:w               {Compacted}
        addc (8|M0)              r10.0<1>:ud   r2.0<1;1,0>:ud    r39.5<0;1,0>:ud  {AccWrEn,Compacted,I@1}
        shl (16|M0)              r12.0<1>:d    r56.0<1;1,0>:d    2:w               {Compacted}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r3.0<1;1,0>:ud    r39.5<0;1,0>:ud  {AccWrEn}
        shr (16|M0)              r22.0<1>:ud   r60.0<1;1,0>:ud   30:w              
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,F@1}
        addc (8|M0)              r18.0<1>:ud   r12.0<1;1,0>:ud   r39.7<0;1,0>:ud  {AccWrEn,Compacted,I@5}
        shr (16|M0)              r24.0<1>:ud   r56.0<1;1,0>:ud   30:w              
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r19.0<1>:ud   r13.0<1;1,0>:ud   r39.7<0;1,0>:ud  {AccWrEn}
        sync.nop                             null                             {Compacted,$1.src}
        add3 (8|M0)              r29.1<2>:ud   r14.0<1;0>:ud     r22.0<1;0>:ud     r39.6<0>:ud      {I@6}
        mov (8|M8)               r28.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M8)              r31.1<2>:ud   r16.0<1;0>:ud     r23.0<1;0>:ud     r39.6<0>:ud      {I@7}
        sync.nop                             null                             {Compacted,$2.src}
        add3 (8|M0)              r33.1<2>:ud   r20.0<1;0>:ud     r24.0<1;0>:ud     r40.2<0>:ud      {I@5}
        mov (8|M0)               r29.0<2>:d    r10.0<1;1,0>:d                  
        mov (8|M8)               r31.0<2>:d    r11.0<1;1,0>:d                  
        add3 (8|M8)              r35.1<2>:ud   r28.0<1;0>:ud     r25.0<1;0>:ud     r40.2<0>:ud      {I@5}
        mov (8|M0)               r33.0<2>:d    r18.0<1;1,0>:d                  
        mov (8|M8)               r35.0<2>:d    r19.0<1;1,0>:d                  
// send: gather raw[source + other] (SIMD16 d32 a64, unaligned rope only) into r62.
        send.ugm (16|M0)         r62      r29     null:0  0x0            0x08200580           {A@4,$1} // wr:4+0, rd:2; load.ugm.d32.a64
// send: gather weight[other] (a64, unaligned rope only) into r64.
        send.ugm (16|M0)         r64      r33     null:0  0x0            0x08200580           {A@1,$2} // wr:4+0, rd:2; load.ugm.d32.a64
        goto (16|M0)                         L2832                  L3120                
L2832:
        join (16|M0)                         L3120                                
// Aligned partner: the subgroup's partner values lie in one aligned 16-value block, other - sublane.
L2848:
(W)     add (1|M0)               r50.4<1>:d    r50.3<0;1,0>:d    -r40.1<0;1,0>:d 
(f0.1)  goto (16|M0)                         L3000                  L3000                
L2880:
(W)     mov (1|M0)               a0.0<1>:ud    r7.5<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.0<1>:d     r50.4<0;1,0>:d    2:w               {Compacted,I@3}
(W)     add (1|M0)               r2.0<1>:d     r40.7<0;1,0>:d    -r40.1<0;1,0>:d 
// send: block read of raw[source + other - sublane ..] from k into r62.
(W)     send.ugm (1|M0)          r62      r3      null:0  a0.0        0x2220D500           {ExBSO,A@2,$1} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r7.3<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$2.src}
(W)     shl (1|M0)               r9.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
// send: block read of k_w[other - sublane ..] into r64.
(W)     send.ugm (1|M0)          r64      r9      null:0  a0.0        0x2220D500           {ExBSO,A@1,$2} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        goto (16|M0)                         L3000                  L3120                
L3000:
        join (16|M0)                         L3120                                
L3016:
(W)     mov (1|M0)               a0.0<1>:ud    r7.1<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.0<1>:d     r50.4<0;1,0>:d    2:w               {Compacted,$1.src}
(W)     add (1|M0)               r2.0<1>:d     r40.7<0;1,0>:d    -r40.1<0;1,0>:d 
// send: block read of raw[source + other - sublane ..] from qg into r62.
(W)     send.ugm (1|M0)          r62      r3      null:0  a0.0        0x2220D500           {ExBSO,A@2,$1} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r7.2<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$2.src}
(W)     shl (1|M0)               r9.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
// send: block read of q_w[other - sublane ..] into r64.
(W)     send.ugm (1|M0)          r64      r9      null:0  a0.0        0x2220D500           {ExBSO,A@1,$2} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
L3120:
        join (16|M0)                         L3224                                
// partner = raw[other] * scale * weight[other]; result = result * cos + (i < half_dims ? -partner : partner) * sin.
L3136:
        mul (16|M0)              acc0.0<1>:f   r62.0<1;1,0>:f    r38.5<0;1,0>:f   {Compacted,$1.dst}
        math.sin (16|M0)         r12.0<1>:f    r58.0<1;1,0>:f                   {$8}
        mul (16|M0)              r2.0<1>:f     acc0.0<1;1,0>:f   r64.0<1;1,0>:f   {Compacted,$2.dst}
        math.cos (16|M0)         r10.0<1>:f    r58.0<1;1,0>:f                   {$9}
(f1.0)  mov (16|M0)              r2.0<1>:f     -r2.0<1;1,0>:f                   {Compacted,F@1}
        sync.nop                             null                             {Compacted,$8.dst}
        mul (16|M0)              acc0.0<1>:f   r2.0<1;1,0>:f     r12.0<1;1,0>:f   {Compacted,F@1}
        mad (16|M0)              r54.0<1>:f    acc0.0<1;0>:f     r10.0<1;0>:f      r54.0<1>:f       {$9.dst}
// Rotation done (or skipped for i >= rope).
L3224:
        join (16|M0)                         L5920                                
L3240:
// A query head (f0.1) goes to its store at L5784; a key or value row falls into store().
(f0.1)  goto (16|M0)                         L5784                  L5784                
// store(result, keys + row, i), part 1, the value rounded to BF16: x = bf16(result) (NaN stays NaN; else
// (bits + 0x7FFF + ((bits >> 16) & 1)) & 0xFFFF0000).
L3256:
        cmp (16|M0)   (ne)f1.0   null<1>:f     r54.0<1;1,0>:f    r54.0<1;1,0>:f   {F@1}
(~f1.0) shr (16|M0)              r2.0<1>:ud    r54.0<1;1,0>:ud   16:w               {$1.src}
(~f1.0) and (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     1:w               {I@1}
        sync.allrd                           ($0,$4,$5,$14)                
(~f1.0) add3 (16|M0)             r10.0<1>:d    r2.0<1;0>:d       r54.0<1;0>:d      32767:w               {I@1}
(~f1.0) and (16|M0)              r54.0<1>:d    r10.0<1;1,0>:d    -65536:d               {A@1}
// amax = sub_group_reduce_max(isnan(x) ? infinity : |x|): the 16 lanes by sel ge over 8, 4, 2 and 1 lanes (a NaN or
// infinity makes the group's scale byte 0x7F).
        cmp (16|M0)   (ne)f1.1   null<1>:f     r54.0<1;1,0>:f    r54.0<1;1,0>:f   {I@1}
(W)     mov (16|M0)              r2.0<1>:ud    0xFF800000:ud                             
(~f1.1) sel (16|M0)              r2.0<1>:f     (abs)r54.0<1;1,0>:f  inf:f            {I@1}
        sync.nop                             null                             {Compacted,$2.src}
(W)     sel (8|M0)    (ge)f0.0   r9.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {F@1}
(W)     mov (4|M0)               r10.0<1>:ud   r9.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r11.0<1>:f    r9.0<1;1,0>:f     r10.0<1;1,0>:f   {I@1}
(W)     mov (2|M0)               r12.0<1>:ud   r11.2<1;1,0>:ud                  {F@1}
(W)     sel (2|M0)    (ge)f0.0   r13.0<1>:f    r11.0<1;1,0>:f    r12.0<1;1,0>:f   {I@1}
(W)     sel (1|M0)    (ge)f0.0   r50.5<1>:f    r13.0<0;1,0>:f    r13.1<0;1,0>:f   {F@1}
(W)     mul (1|M0)               r4.6<1>:f     r50.5<0;1,0>:f    0x3E2AAAAB:f               {F@1}
(W)     sel (1|M0)    (ge)f0.0   r5.2<1>:f     r4.6<0;1,0>:f     1.953125e-03:f               {F@1}
(W)     sel (1|M0)    (lt)f0.0   r50.6<1>:f    r5.2<0;1,0>:f     448.0:f               {F@1}
(W)     cmp (16|M0)   (lt)f1.1   null<1>:f     r50.6<0;1,0>:f    0.015625:f               {F@1}
// scale = e4m3_byte(clamp(amax * (1 / 6), 2^-9, 448)): the multiply, the clamp, below 2^-6 the subnormal path
// rint(f * 512), else the exponent / mantissa rounding (+ 0x7FFFF + bit 20, >> 20, - 960).
(f1.1)  goto (16|M0)                         L3688                  L3688                
L3584:
(W)     shr (1|M0)               r2.0<1>:ud    r50.6<0;1,0>:ud   20:w              
(W)     mov (1|M0)               r9.0<1>:f     7.34683e-40:f                              
(W)     and (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     1:w               {Compacted,I@1}
(W)     add3 (1|M0)              r4.6<1>:d     r3.0<0;0>:d       r50.6<0;0>:d      r9.0<0>:d        {A@1}
(W)     shr (1|M0)               r5.2<1>:ud    r4.6<0;1,0>:ud    20:w               {I@1}
(W)     add (1|M0)               r50.7<1>:d    r5.2<0;1,0>:d     -960:w               {I@1}
        goto (16|M0)                         L3688                  L3736                
L3688:
        join (16|M0)                         L3736                                
L3704:
(W)     mul (1|M0)               r2.0<1>:f     r50.6<0;1,0>:f    512.0:f               {Compacted}
(W)     rnde (1|M0)              r3.0<1>:f     r2.0<0;1,0>:f                    {Compacted,F@1}
(W)     mov (1|M0)               r50.7<1>:ud   r3.0<0;1,0>:f                    {F@1}
L3736:
        join (16|M0)                         L5784                                
// s = e4m3_value(scale): bytes < 8 are subnormal (byte * 2^-9), others (byte << 20) + 0x3C000000 as a float.
L3752:
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r50.7<0;1,0>:ud   0x8:uw              {I@2}
(f1.0)  goto (16|M0)                         L3824                  L3824                
L3784:
(W)     shl (1|M0)               r2.0<1>:d     r50.7<0;1,0>:d    20:w               {Compacted}
(W)     add (1|M0)               r53.0<1>:d    r2.0<0;1,0>:d     1006632960:d               {I@1}
        goto (16|M0)                         L3824                  L3856                
L3824:
        join (16|M0)                         L3856                                
L3840:
(W)     mov (1|M0)               r2.0<1>:f     r50.7<0;1,0>:ud                  {Compacted,I@3}
(W)     mul (1|M0)               r53.0<1>:f    r2.0<0;1,0>:f     1.953125e-03:f               {Compacted,F@1}
L3856:
        join (16|M0)                         L5784                                
// code = the number of midpoints of 0, 0.5, 1, 1.5, 2, 3, 4, 6 (times s) that |x| exceeds, with > and >= alternating
// (0.25 s, 0.75 s, 1.25 s, 1.75 s, 2.5 s, 3.5 s, 5 s), so ties go to the even code; NaN compares false: code 0.
// Bit 3 of the code is the sign.
L3872:
(W)     mul (1|M0)               r2.0<1>:f     r53.0<0;1,0>:f    0.25:f               {Compacted,F@1}
(W)     mul (1|M0)               r3.0<1>:f     r53.0<0;1,0>:f    0.75:f               {Compacted}
(W)     mul (1|M0)               r4.6<1>:f     r53.0<0;1,0>:f    1.25:f               {Compacted}
(W)     mul (1|M0)               r5.2<1>:f     r53.0<0;1,0>:f    1.75:f               {Compacted}
(W)     mul (1|M0)               r8.2<1>:f     r53.0<0;1,0>:f    2.5:f               {Compacted}
        cmp (16|M0)   (gt)f1.0   r10.0<1>:f    (abs)r54.0<1;1,0>:f  r2.0<0;1,0>:f {F@5}
        cmp (16|M0)   (ge)f1.1   r12.0<1>:f    (abs)r54.0<1;1,0>:f  r3.0<0;1,0>:f {F@5}
        cmp (16|M0)   (gt)f1.0   r16.0<1>:f    (abs)r54.0<1;1,0>:f  r4.6<0;1,0>:f {F@5}
(W)     mul (1|M0)               r9.0<1>:f     r53.0<0;1,0>:f    3.5:f               {Compacted}
// Value 2b is byte b's low nibble: the lane pairs are swapped (shuffle xor 1) and even lanes combine code | high << 4.
(W)     mul (1|M0)               r2.0<1>:f     r53.0<0;1,0>:f    5.0:f               {Compacted}
        cmp (16|M0)   (ge)f1.1   r18.0<1>:f    (abs)r54.0<1;1,0>:f  r5.2<0;1,0>:f {F@7}
        cmp (16|M0)   (gt)f1.0   r20.0<1>:f    (abs)r54.0<1;1,0>:f  r8.2<0;1,0>:f {F@7}
        add3 (16|M0)             r14.0<1>:d    -r10.0<1;0>:d     -r12.0<1;0>:d     -r16.0<1>:d      {A@5}
        cmp (16|M0)   (ge)f1.1   r24.0<1>:f    (abs)r54.0<1;1,0>:f  r9.0<0;1,0>:f {F@4}
        sync.nop                             null                             {Compacted,$1.src}
        cmp (16|M0)   (gt)f1.0   r28.0<1>:f    (abs)r54.0<1;1,0>:f  r2.0<0;1,0>:f {F@4}
        add3 (16|M0)             r22.0<1>:d    r14.0<1;0>:d      -r18.0<1;0>:d     -r20.0<1>:d      {A@1}
        shr (16|M0)              r26.0<1>:ud   r54.0<1;1,0>:ud   28:w              
        add3 (16|M0)             r68.0<1>:d    r22.0<1;0>:d      -r24.0<1;0>:d     -r28.0<1>:d      {A@1}
        and (16|M0)   (eq)f1.0   null<1>:d     r44.0<1;1,0>:d    1:w              
        bfn.0xEA (16|M0)         r10.0<1>:ud   r68.0<1;0>:ud     r26.0<1;0>:ud     r50.1<0>:ud      {I@2} // s0|s1&s2
(W)     mov (8|M0)               r12.0<2>:d    r10.1<2;1,0>:d                   {I@1}
(W)     mov (8|M0)               r12.1<2>:d    r10.0<2;1,0>:d                  
        and (16|M0)              r66.0<1>:d    r26.0<1;1,0>:d    8:w               {Compacted}
        mov (16|M0)              r70.0<1>:d    r12.0<1;1,0>:d                   {I@2}
// Even lanes only: store the byte of value pair i / 2.
(~f1.0) goto (16|M0)                         L4320                  L4320                
L4216:
        shl (16|M0)              r2.0<1>:d     r70.0<1;1,0>:d    4:w               {Compacted,I@2}
        shr (16|M0)              r10.0<1>:ud   r44.0<1;1,0>:ud   1:w              
(W)     mov (1|M0)               a0.0<1>:ud    r7.7<0;1,0>:d                    {A@1}
        bfn.0xFE (16|M0)         r2.0<1>:ud    r2.0<1;0>:ud      r68.0<1;0>:ud     r66.0<1>:ud      {I@3} // s0|s1|s2
        add3 (16|M0)             r10.0<1>:d    r10.0<1;0>:d      r40.3<0;0>:d      r6.7<0>:d        {I@3}
        mov (16|M0)              r12.0<1>:ud   r2.0<4;1,0>:ub                   {I@2}
// send: store one byte (d8u32): keys[row + i / 2] = code | high << 4.
        send.ugm (16|M0)         null     r10     r12:2   a0.0        0x24000904           {ExBSO,A@1,$4} // wr:2+2, rd:0; store.ugm.d8u32.a32.bss[a0.0]
L4320:
        join (16|M0)                         L5784                                
L4336:
// Lane 0 of each group of 16 stores the scale byte at row + 128 + i / 16: the scale, or 0x7F for a NaN or an infinite amax.
(~f0.0) goto (16|M0)                         L4480                  L4480                
L4352:
(W)     cmp (1|M0)    (eq)f1.1   null<1>:f     r50.5<0;1,0>:f    inf:f              
        shr (16|M0)              r10.0<1>:ud   r44.0<1;1,0>:ud   4:w               {$4.src}
(W)     mov (1|M0)               a0.0<1>:ud    r7.7<0;1,0>:d                    {A@1}
(W&~f1.1) cmp (1|M0)  (ne)f1.1   null<1>:f     r50.5<0;1,0>:f    r50.5<0;1,0>:f  
        add3 (16|M0)             r10.0<1>:d    r10.0<1;0>:d      r40.5<0;0>:d      r6.7<0>:d        {I@2}
(W&~f1.1) sel (1|M0)             r2.0<2>:b     r50.28<0;1,0>:b   127:w              
        mov (16|M0)              r12.0<1>:ud   r2.0<0;1,0>:ub                   {I@1}
// send: store one byte (d8u32): keys[row + 128 + i / 16].
        send.ugm (16|M0)         null     r10     r12:2   a0.0        0x24000904           {ExBSO,A@1,$5} // wr:2+2, rd:0; store.ugm.d8u32.a32.bss[a0.0]
L4480:
        join (16|M0)                         L5784                                
// The value row: the same store() on v[source + i] (the key path's code repeated with values in place of keys).
L4496:
(W)     add3 (1|M0)              r2.0<1>:d     r40.0<0;0>:d      r50.2<0;0>:d      -r40.1<0>:d     
(W)     mov (1|M0)               a0.0<1>:ud    r7.6<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
// send: block read of v[source + first ..] (d32x16t) into r74.
(W)     send.ugm (1|M0)          r74      r3      null:0  a0.0        0x2220D500           {ExBSO,A@1,$10} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        cmp (16|M0)   (ne)f1.1   null<1>:f     r74.0<1;1,0>:f    r74.0<1;1,0>:f   {$10.dst}
(~f1.1) shr (16|M0)              r2.0<1>:ud    r74.0<1;1,0>:ud   16:w              
(~f1.1) and (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     1:w               {I@1}
        sync.allrd                           ($4,$5)                
(~f1.1) add3 (16|M0)             r10.0<1>:d    r2.0<1;0>:d       r74.0<1;0>:d      32767:w               {I@1}
(~f1.1) and (16|M0)              r74.0<1>:d    r10.0<1;1,0>:d    -65536:d               {A@1}
        cmp (16|M0)   (ne)f1.1   null<1>:f     r74.0<1;1,0>:f    r74.0<1;1,0>:f   {I@1}
(W)     mov (16|M0)              r2.0<1>:ud    0xFF800000:ud                             
(~f1.1) sel (16|M0)              r2.0<1>:f     (abs)r74.0<1;1,0>:f  inf:f            {I@1}
(W)     sel (8|M0)    (ge)f0.0   r9.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {F@1}
(W)     mov (4|M0)               r10.0<1>:ud   r9.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r11.0<1>:f    r9.0<1;1,0>:f     r10.0<1;1,0>:f   {I@1}
(W)     mov (2|M0)               r12.0<1>:ud   r11.2<1;1,0>:ud                  {F@1}
(W)     sel (2|M0)    (ge)f0.0   r13.0<1>:f    r11.0<1;1,0>:f    r12.0<1;1,0>:f   {I@1}
(W)     sel (1|M0)    (ge)f0.0   r53.1<1>:f    r13.0<0;1,0>:f    r13.1<0;1,0>:f   {F@1}
(W)     mul (1|M0)               r4.6<1>:f     r53.1<0;1,0>:f    0x3E2AAAAB:f               {F@1}
(W)     sel (1|M0)    (ge)f0.0   r5.2<1>:f     r4.6<0;1,0>:f     1.953125e-03:f               {F@1}
(W)     sel (1|M0)    (lt)f0.0   r53.2<1>:f    r5.2<0;1,0>:f     448.0:f               {F@1}
(W)     cmp (16|M0)   (lt)f1.1   null<1>:f     r53.2<0;1,0>:f    0.015625:f               {F@1}
(f1.1)  goto (16|M0)                         L4976                  L4976                
L4872:
(W)     shr (1|M0)               r2.0<1>:ud    r53.2<0;1,0>:ud   20:w              
(W)     mov (1|M0)               r9.0<1>:f     7.34683e-40:f                              
(W)     and (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     1:w               {Compacted,I@1}
(W)     add3 (1|M0)              r4.6<1>:d     r3.0<0;0>:d       r53.2<0;0>:d      r9.0<0>:d        {A@1}
(W)     shr (1|M0)               r5.2<1>:ud    r4.6<0;1,0>:ud    20:w               {I@1}
(W)     add (1|M0)               r53.3<1>:d    r5.2<0;1,0>:d     -960:w               {I@1}
        goto (16|M0)                         L4976                  L5024                
L4976:
        join (16|M0)                         L5024                                
L4992:
(W)     mul (1|M0)               r2.0<1>:f     r53.2<0;1,0>:f    512.0:f               {Compacted}
(W)     rnde (1|M0)              r3.0<1>:f     r2.0<0;1,0>:f                    {Compacted,F@1}
(W)     mov (1|M0)               r53.3<1>:ud   r3.0<0;1,0>:f                    {F@1}
L5024:
        join (16|M0)                         L5784                                
L5040:
(W)     cmp (16|M0)   (lt)f1.1   null<1>:d     r53.3<0;1,0>:ud   0x8:uw              {I@2}
(f1.1)  goto (16|M0)                         L5112                  L5112                
L5072:
(W)     shl (1|M0)               r2.0<1>:d     r53.3<0;1,0>:d    20:w               {Compacted}
(W)     add (1|M0)               r53.4<1>:d    r2.0<0;1,0>:d     1006632960:d               {I@1}
        goto (16|M0)                         L5112                  L5144                
L5112:
        join (16|M0)                         L5144                                
L5128:
(W)     mov (1|M0)               r2.0<1>:f     r53.3<0;1,0>:ud                  {Compacted,I@3}
(W)     mul (1|M0)               r53.4<1>:f    r2.0<0;1,0>:f     1.953125e-03:f               {Compacted,F@1}
L5144:
        join (16|M0)                         L5784                                
L5160:
(W)     mul (1|M0)               r2.0<1>:f     r53.4<0;1,0>:f    0.25:f               {Compacted,F@1}
(W)     mul (1|M0)               r3.0<1>:f     r53.4<0;1,0>:f    0.75:f               {Compacted}
(W)     mul (1|M0)               r4.6<1>:f     r53.4<0;1,0>:f    1.25:f              
(W)     mul (1|M0)               r5.2<1>:f     r53.4<0;1,0>:f    1.75:f              
(W)     mul (1|M0)               r8.2<1>:f     r53.4<0;1,0>:f    2.5:f              
        cmp (16|M0)   (gt)f1.1   r10.0<1>:f    (abs)r74.0<1;1,0>:f  r2.0<0;1,0>:f {F@5}
        cmp (16|M0)   (ge)f1.1   r12.0<1>:f    (abs)r74.0<1;1,0>:f  r3.0<0;1,0>:f {F@5}
        cmp (16|M0)   (gt)f1.1   r16.0<1>:f    (abs)r74.0<1;1,0>:f  r4.6<0;1,0>:f {F@5}
(W)     mul (1|M0)               r9.0<1>:f     r53.4<0;1,0>:f    3.5:f               {Compacted}
(W)     mul (1|M0)               r2.0<1>:f     r53.4<0;1,0>:f    5.0:f               {Compacted}
        cmp (16|M0)   (ge)f1.1   r18.0<1>:f    (abs)r74.0<1;1,0>:f  r5.2<0;1,0>:f {F@7}
        cmp (16|M0)   (gt)f1.1   r20.0<1>:f    (abs)r74.0<1;1,0>:f  r8.2<0;1,0>:f {F@7}
        add3 (16|M0)             r14.0<1>:d    -r10.0<1;0>:d     -r12.0<1;0>:d     -r16.0<1>:d      {A@5}
        cmp (16|M0)   (ge)f1.1   r24.0<1>:f    (abs)r74.0<1;1,0>:f  r9.0<0;1,0>:f {F@4}
        cmp (16|M0)   (gt)f1.1   r28.0<1>:f    (abs)r74.0<1;1,0>:f  r2.0<0;1,0>:f {F@4}
        add3 (16|M0)             r22.0<1>:d    r14.0<1;0>:d      -r18.0<1;0>:d     -r20.0<1>:d      {A@1}
        shr (16|M0)              r26.0<1>:ud   r74.0<1;1,0>:ud   28:w              
        add3 (16|M0)             r72.0<1>:d    r22.0<1;0>:d      -r24.0<1;0>:d     -r28.0<1>:d      {A@1}
        bfn.0xEA (16|M0)         r10.0<1>:ud   r72.0<1;0>:ud     r26.0<1;0>:ud     r50.1<0>:ud      {I@1} // s0|s1&s2
(W)     mov (8|M0)               r12.0<2>:d    r10.1<2;1,0>:d                   {I@1}
(W)     mov (8|M0)               r12.1<2>:d    r10.0<2;1,0>:d                  
        and (16|M0)              r76.0<1>:d    r26.0<1;1,0>:d    8:w               {Compacted}
        mov (16|M0)              r78.0<1>:d    r12.0<1;1,0>:d                   {I@2}
(~f1.0) goto (16|M0)                         L5608                  L5608                
L5504:
        shl (16|M0)              r2.0<1>:d     r78.0<1;1,0>:d    4:w               {Compacted,I@2}
        shr (16|M0)              r10.0<1>:ud   r44.0<1;1,0>:ud   1:w              
(W)     mov (1|M0)               a0.0<1>:ud    r8.0<0;1,0>:d                    {A@1}
        bfn.0xFE (16|M0)         r2.0<1>:ud    r2.0<1;0>:ud      r72.0<1;0>:ud     r76.0<1>:ud      {I@3} // s0|s1|s2
        add3 (16|M0)             r10.0<1>:d    r10.0<1;0>:d      r40.3<0;0>:d      r7.0<0>:d        {I@3}
        mov (16|M0)              r12.0<1>:ud   r2.0<4;1,0>:ub                   {I@2}
// send: store one byte (d8u32): values[row + i / 2].
        send.ugm (16|M0)         null     r10     r12:2   a0.0        0x24000904           {ExBSO,A@1,$0} // wr:2+2, rd:0; store.ugm.d8u32.a32.bss[a0.0]
L5608:
        join (16|M0)                         L5784                                
L5624:
(~f0.0) goto (16|M0)                         L5784                  L5864                
L5640:
(W)     cmp (1|M0)    (eq)f1.0   null<1>:f     r53.1<0;1,0>:f    inf:f              
        shr (16|M0)              r10.0<1>:ud   r44.0<1;1,0>:ud   4:w               {$0.src}
(W)     mov (1|M0)               a0.0<1>:ud    r8.0<0;1,0>:d                    {A@1}
(W&~f1.0) cmp (1|M0)  (ne)f1.0   null<1>:f     r53.1<0;1,0>:f    r53.1<0;1,0>:f  
        add3 (16|M0)             r10.0<1>:d    r10.0<1;0>:d      r40.5<0;0>:d      r7.0<0>:d        {I@2}
(W&~f1.0) sel (1|M0)             r2.0<2>:b     r53.12<0;1,0>:b   127:w              
        mov (16|M0)              r12.0<1>:ud   r2.0<0;1,0>:ub                   {I@1}
// send: store one byte (d8u32): values[row + 128 + i / 16].
        send.ugm (16|M0)         null     r10     r12:2   a0.0        0x24000904           {ExBSO,A@1,$14} // wr:2+2, rd:0; store.ugm.d8u32.a32.bss[a0.0]
        goto (16|M0)                         L5784                  L5864                
// A query head: q[(token * heads + slot) * width + first .. +15] = result (FP32), one block write.
L5784:
        join (16|M0)                         L5864                                
L5800:
(W)     shl (1|M0)               r4.6<1>:d     r50.2<0;1,0>:d    2:w              
(W)     mov (1|M0)               a0.0<1>:ud    r7.4<0;1,0>:d                    {A@1}
(W)     add3 (1|M0)              r2.0<1>:d     r40.4<0;0>:d      -r50.0<0;0>:d     r4.6<0>:d        {I@2}
// send: block write of the 16 results (d64x8t: 64 bytes, a uniform address) to q.
(W)     send.ugm (1|M0)          null     r2      r54:2   a0.0        0x2200C704           {ExBSO,A@1,$15} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
L5864:
        join (16|M0)                         L5920                                
L5880:
        add (16|M0)              r44.0<1>:d    r44.0<1;1,0>:d    128:w               {Compacted}
        cmp (16|M0)   (lt)f1.1   null<1>:d     r44.0<1;1,0>:ud   r6.4<0;1,0>:ud   {I@1}
// i += 128; loop while i < width.
(f1.1)  goto.b (16|M0)                       L5920                  L2032                
L5920:
        join (16|M0)                         L5936                                
// End of the loop and of the work: end the thread.
L5936:
(W)     mov (8|M0)               r127.0<1>:f   r37.0<1;1,0>:f                   {Compacted}
// send: end of thread (EOT).
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
// Padding after the end of the kernel (illegal instructions, a hash of the binary): never executed.
L5960:
(W)     mov (16|M0)              null<1>:ud    0x741C3651:ud                             
(W)     mov (16|M0)              null<1>:ud    0xC0565315:ud                             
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
