// attn_prep_nvfp4: attn_prep for Qwen4 with the NVFP4 KV cache (source of truth; bootstrapped from
// ../attn_prep_nvfp4.cl; see src/qwen4_kv_nvfp4.hpp). Queries, normed and rotated keys are computed as attn_prep does,
// with the arithmetic Vulkan lowers to (sum16 order for the lane sum, native rsqrt / recip / exp2 / log2 / sin / cos);
// keys and values are then rounded to BF16 and stored as vLLM's `_store_qat_row` rows: [position][kv head][144 bytes],
// 128 bytes of E2M1 codes (byte b holds value 2b in its low nibble, 2b + 1 in its high one) then 16 E4M3 scales, one
// per group of 16 values. Grid (heads + kv heads, tokens), 128 work-items, subgroup 16 (SIMD16, the two halves M0 and
// M8 of each instruction): work-item `lane` owns values lane and lane + 128 of the 256-wide head, so each subgroup
// holds one whole group of 16 at a time. Stateless 64-bit addressing.
// SLM: partial [8] (one dword per subgroup) at 0x0.
// Registers: arguments qg r4.0-1, q_w r4.2-3, k_w r4.4-5, q r4.6-7, k r5.0-1, v r5.2-3, keys r5.4-5, values r5.6-7,
// step r6.0-1, heads r6.2, kv r6.3, width r6.4, rope r6.5. r36 thread payload (r36.1 group x = head, r36.6 group y =
// token, r36.8:ub subgroup); head r37.1, token r37.0, slot r37.2, source (floats) r37.3; weight pointer r37.4-5, raw
// pointer r37.6-7; step entry r38 (position r38.0, tokens r38.1, epsilon r38.2, rope_base r38.3); lane id r42 (then i);
// the raw values r12 (raw[lane + 128]) and r8 (raw[lane]) before the loop; scale r38.6, 1 / (float)rope r38.7,
// log2(rope_base) r39.2, position + token r39.7 (the `at`).
// Prologue: dispatch delivers argument bytes 0-31 in r1 (kept in r4); then the payload reads.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:ud              {I@2}
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mad (1|M0)               r127.2<1>:ud  r127.2<0;0>:ud    r127.0<0;0>:uw    0x60:uw              {I@1}
// Keep argument bytes 0-31 in r4.
(W)     mov (8|M0)               r4.0<1>:ud    r1.0<1;1,0>:ud                  
// send: per-thread payload (local ids x, y) into r1-r2.
(W)     send.dc0 (8|M0)          r1       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:uw              {$0.src}
// send: per-thread payload (local id z) into r3.
(W)     send.dc0 (8|M0)          r3       r127    null:0  0x0            0x021842FD           {A@1,$1} // wr:1h+0, rd:1; oword aligned block read x2
        nop                    
        nop                    
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                              {$1.src}
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
// send: cross-thread payload: argument bytes 32-63 into r5-r6.
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x022843FD           {A@1,$2} // wr:1h+0, rd:2; oword aligned block read x4
// Keep the thread payload in r36; cr0 float-mode bits as the compiler sets them.
(W)     mov (8|M0)               r36.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($0,$2)                
// step + 4 (tokens); token = group y; send: load step[1] (tokens) into r7; a token >= tokens ends the thread.
(W)     addc (1|M0)              r2.0<1>:ud    r6.0<0;1,0>:ud    0x4:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r37.0<1>:d    r36.6<0;1,0>:d                   {I@3}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$1.dst}
(W)     mov (1|M0)               r8.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r8.1<2>:ud    r3.0<0;1,0>:ud    r6.1<0;1,0>:ud   {I@1}
// send: load step[1] into r7.
(W)     send.ugm (1|M0)          r7       r8      null:0  0x0            0x02108580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (16|M0)   (lt)f1.1   null<1>:d     r37.0<0;1,0>:ud   r7.0<0;1,0>:ud   {$3.dst}
(~f1.1) goto (16|M0)                         L6840                  L6840                
// head = group x; send: load step[0..3] (position, tokens, epsilon, rope_base) into r38.
L424:
(W)     mov (2|M0)               r2.0<1>:f     r6.0<1;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r37.1<1>:f    r36.1<0;1,0>:f                   {Compacted}
(W)     send.ugm (1|M0)          r38      r2      null:0  0x0            0x0210B580           {A@2,$4} // wr:1+0, rd:1; load.ugm.d32x4t.a64
// query = head < heads (f0.1); a key / value head's slot = head - heads (r37.2).
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r37.1<0;1,0>:ud   r6.2<0;1,0>:ud   {F@1}
(W)     add (1|M0)               r37.2<1>:d    r37.1<0;1,0>:d    -r6.2<0;1,0>:d  
(f0.1)  goto (16|M0)                         L584                  L584                
// Key / value head: source = (token * kv + slot) * width (floats), raw = k, weight = k_w.
L504:
(W)     mul (1|M0)               acc0.0<1>:d   r37.0<0;1,0>:d    r6.6<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r8.0<1>:d     r37.0<0;1,0>:d    r6.3<0;1,0>:d    {Compacted}
(W)     mov (2|M0)               r37.4<1>:f    r4.4<1;1,0>:f                   
(W)     mov (2|M0)               r37.6<1>:ud   r5.0<1;1,0>:ud                  
(W)     add3 (1|M0)              r37.3<1>:d    r8.0<0;0>:d       r37.1<0;0>:d      -r6.2<0>:d       {I@2}
        goto (16|M0)                         L584                  L664                
L584:
        join (16|M0)                         L664                                
// Query head: source = (token * heads + head) * 2 * width, raw = qg, weight = q_w.
L600:
(W)     mul (1|M0)               acc0.0<1>:d   r37.0<0;1,0>:d    r6.4<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r37.0<0;1,0>:d    r6.2<0;1,0>:d    {Compacted,$4.src}
(W)     mov (2|M0)               r37.4<1>:ud   r4.2<1;1,0>:ud                   {F@1}
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     r37.1<0;1,0>:d   {Compacted,I@2}
(W)     mov (2|M0)               r37.6<1>:ud   r4.0<1;1,0>:ud                  
(W)     shl (1|M0)               r37.3<1>:d    r3.0<0;1,0>:d     1:w               {Compacted,I@2}
L664:
        join (16|M0)                         L6840                                
// Raw row address: raw + source * 4 + lane * 4; the two 64-bit address pairs for raw[lane] and raw[lane + 128] (+ 0x200
// bytes), built per half (M0 / M8) of the SIMD16 as low / high dwords.
L680:
(W)     mul (1|M0)               acc0.0<1>:d   r37.3<0;1,0>:d    r6.8<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r39.0<1>:d    r37.3<0;1,0>:d    r6.4<0;1,0>:d   
        mov (16|M0)              r8.0<1>:d     r1.0<1;1,0>:uw                  
        sync.nop                             null                             {Compacted,$4.src}
(W)     shl (1|M0)               r2.0<1>:d     r39.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r12.0<1>:ud   r39.0<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r40.0<1>:ud   r2.0<0;1,0>:ud    r37.6<0;1,0>:ud  {AccWrEn,I@2}
        shl (16|M0)              r10.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        shr (16|M0)              r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        addc (8|M0)              r14.0<1>:ud   r40.0<0;1,0>:ud   r10.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
        sync.nop                             null                             {Compacted,$4.dst}
(W)     add3 (1|M0)              r38.4<1>:ud   r3.0<0;0>:ud      r12.0<0;0>:ud     r37.7<0>:ud      {I@3}
        mov (8|M0)               r25.0<2>:d    r14.0<1;1,0>:d                   {I@2}
        add3 (8|M0)              r16.0<1>:ud   acc0.0<1;0>:ud    r38.4<0;0>:ud     r8.0<1>:ud       {I@2}
        addc (8|M8)              r15.0<1>:ud   r40.0<0;1,0>:ud   r11.0<1;1,0>:ud  {AccWrEn}
        mov (8|M0)               r25.1<2>:d    r16.0<1;1,0>:d                   {I@2}
        add3 (8|M8)              r17.0<1>:ud   acc0.0<1;0>:ud    r38.4<0;0>:ud     r9.0<1>:ud      
        addc (8|M0)              r18.0<1>:ud   r14.0<1;1,0>:ud   0x200:ud              {AccWrEn,Compacted}
        mov (8|M8)               r27.0<2>:d    r15.0<1;1,0>:d                   {I@4}
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r19.0<1>:ud   r15.0<1;1,0>:ud   0x200:ud              {AccWrEn}
        add (8|M0)               r21.1<2>:ud   r20.0<1;1,0>:ud   r16.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r2.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r21.0<2>:d    r18.0<1;1,0>:d                  
        add (8|M8)               r23.1<2>:ud   r2.0<1;1,0>:ud    r17.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r23.0<2>:d    r19.0<1;1,0>:d                  
        mov (8|M8)               r27.1<2>:d    r17.0<1;1,0>:d                  
// send: load raw[lane + 128] into r12 (SIMD16 d32, two registers).
        send.ugm (16|M0)         r12      r21     null:0  0x0            0x08200580           {A@2,$5} // wr:4+0, rd:2; load.ugm.d32.a64
// send: load raw[lane] into r8.
        send.ugm (16|M0)         r8       r25     null:0  0x0            0x08200580           {A@1,$6} // wr:4+0, rd:2; load.ugm.d32.a64
// Lane ids 0..15 into r3.0:w; lane == 0 in f0.0.
(W)     mov (8|M0)               r3.0<1>:w     0x76543210:v                              
(W)     add (8|M0)               r3.8<1>:w     r3.0<1;1,0>:w     8:w               {I@1}
        cmp (16|M0)   (eq)f0.0   null<1>:w     r3.0<1;1,0>:w     0:w               {I@1}
// square = fma(raw[lane], raw[lane], raw[lane + 128] * raw[lane + 128]): the second product, then the mad (r10).
        mul (16|M0)              acc0.0<1>:f   r12.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$5.dst}
        mad (16|M0)              r10.0<1>:f    acc0.0<1;0>:f     r8.0<1;0>:f       r8.0<1>:f        {$6.dst}
// sum16: the 16 lane values are copied into scalar-addressable pieces (r66, r44.4, r67, r45.4) and added in Vulkan's
// subgroupAdd order: ((a0 + a1) + (a2 + a3)) + ((a4 + a5) + (a6 + a7)), then the same over lanes 8..15, then the
// two halves added.
(W)     mov (4|M0)               r66.0<1>:f    r10.0<1;1,0>:f                   {F@1}
(W)     mov (4|M0)               r44.4<1>:f    r10.4<1;1,0>:f                  
(W)     mov (4|M0)               r67.0<1>:f    r11.0<1;1,0>:f                  
(W)     mov (4|M0)               r45.4<1>:f    r11.4<1;1,0>:f                  
(~f0.0) goto (16|M0)                         L1456                  L1456                
L1224:
(W)     add (1|M0)               r2.0<1>:f     r66.0<0;1,0>:f    r66.1<0;1,0>:f   {Compacted,F@4}
(W)     add (1|M0)               r2.1<1>:f     r66.2<0;1,0>:f    r66.3<0;1,0>:f  
(W)     add (1|M0)               r3.1<1>:f     r44.4<0;1,0>:f    r44.5<0;1,0>:f   {A@2}
(W)     add (1|M0)               r3.2<1>:f     r44.6<0;1,0>:f    r44.7<0;1,0>:f  
(W)     add (1|M0)               r7.1<1>:f     r67.0<0;1,0>:f    r67.1<0;1,0>:f   {F@6}
(W)     add (1|M0)               r7.2<1>:f     r67.2<0;1,0>:f    r67.3<0;1,0>:f  
(W)     add (1|M0)               r8.1<1>:f     r45.4<0;1,0>:f    r45.5<0;1,0>:f   {F@7}
(W)     add (1|M0)               r8.2<1>:f     r45.6<0;1,0>:f    r45.7<0;1,0>:f  
(W)     add (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {Compacted,F@7}
(W)     add (1|M0)               r6.6<1>:f     r3.1<0;1,0>:f     r3.2<0;1,0>:f    {F@6}
(W)     add (1|M0)               r8.0<1>:f     r7.1<0;1,0>:f     r7.2<0;1,0>:f    {F@5}
(W)     add (1|M0)               r9.0<1>:f     r8.1<0;1,0>:f     r8.2<0;1,0>:f    {F@4}
(W)     add (1|M0)               r7.0<1>:f     r3.0<0;1,0>:f     r6.6<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r10.0<1>:f    r8.0<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@2}
(W)     shl (1|M0)               r11.0<1>:d    r36.8<0;1,0>:ub   2:w              
(W)     add (1|M0)               r2.0<1>:f     r7.0<0;1,0>:f     r10.0<0;1,0>:f   {Compacted,F@1}
// send: lane 0 stores the sum to partial[subgroup] (SLM, subgroup * 4).
(W)     send.slm (1|M0)          null     r11     r2:1    0x0            0x02008504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32x1t.a32
L1456:
        join (16|M0)                         L6840                                
// send: SLM fence, then the workgroup barrier (signal, wait).
L1472:
        sync.nop                             null                             {Compacted,$7.src}
(W)     send.slm (1|M0)          r2       r36     null:0  0x0            0x0210001F           {$8} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r36.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$8.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$9} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
// i = lane; i < width (f1.0): else end of thread.
        mov (16|M0)              r42.0<1>:d    r1.0<1;1,0>:uw                  
        cmp (16|M0)   (gt)f1.0   null<1>:d     r6.4<0;1,0>:ud    r42.0<1;1,0>:ud  {I@1}
(~f1.0) goto (16|M0)                         L6840                  L6840                
L1616:
(W)     mov (1|M0)               r2.0<1>:ud    0x0:uw                             
(W)     mov (1|M0)               r13.1<1>:f    r6.4<0;1,0>:ud                  
        sync.nop                             null                             {Compacted,I@1}
        sync.nop                             null                             {Compacted,$9.src}
// send: SLM block load of the 8 partials (d32x8t) into r3-r10.
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x0210C500           {$10} // wr:1+0, rd:1; load.slm.d32x8t.a32
// total = the partials added in order; scale = rsqrt(total * recip(width) + epsilon): math.inv at 135 (1 / width), the
// multiply-add, math.rsqt at 175; also 1 / (float)rope (math.inv at 173) and log2(rope_base) (math.log at 170), and
// at = position + token.
(W)     add (1|M0)               r2.0<1>:d     r38.0<0;1,0>:d    r37.0<0;1,0>:d   {Compacted,$10.src}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.inv (1|M0)          r14.0<1>:f    r13.1<0;1,0>:f                   {$11}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.0<0;1,0>:ud    r6.6<0;1,0>:uw   {I@1}
(W)     add (1|M0)               r6.6<1>:f     r3.0<0;1,0>:f     0.0:f               {Compacted,$10.dst}
(W)     mov (1|M0)               r39.1<1>:f    r2.0<0;1,0>:ud                   {Compacted}
(W)     add (1|M0)               r7.0<1>:f     r6.6<0;1,0>:f     r3.1<0;1,0>:f    {F@2}
(W)     shr (1|M0)               r38.5<1>:ud   r6.5<0;1,0>:ud    1:w              
(W)     add (1|M0)               r8.0<1>:f     r7.0<0;1,0>:f     r3.2<0;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r2.1<1>:f     r6.5<0;1,0>:ud                  
(W)     add (1|M0)               r9.0<1>:f     r8.0<0;1,0>:f     r3.3<0;1,0>:f    {Compacted,F@2}
(W)     mach (1|M0)              r8.0<1>:ud    r2.0<0;1,0>:ud    r6.3<0;1,0>:ud   {AccWrEn,F@1}
(W)     add (1|M0)               r10.0<1>:f    r9.0<0;1,0>:f     r3.4<0;1,0>:f    {Compacted}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r11.0<1>:f    r10.0<0;1,0>:f    r3.5<0;1,0>:f    {Compacted,F@1}
(W)     addc (1|M0)              r3.0<1>:ud    r7.0<0;1,0>:ud    r37.2<0;1,0>:ud  {AccWrEn,I@1}
(W)     add (1|M0)               r12.0<1>:f    r11.0<0;1,0>:f    r3.6<0;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r3.0<0;1,0>:ud    0x90:uw              {I@2}
(W)     mach (1|M0)              r11.0<1>:ud   r3.0<0;1,0>:ud    0x90:ud              {AccWrEn,F@1}
(W)     add (1|M0)               r13.0<1>:f    r12.0<0;1,0>:f    r3.7<0;1,0>:f    {Compacted}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r3.1<1>:ud    r9.0<0;1,0>:ud    r8.0<0;1,0>:ud   {Compacted,I@4}
(W)     addc (1|M0)              r41.0<1>:ud   r10.0<0;1,0>:ud   r5.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     mul (1|M0)               r6.6<1>:d     r3.1<0;1,0>:d     0x90:uw              {I@2}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,F@1}
(W)     addc (1|M0)              r44.0<1>:ud   r10.0<0;1,0>:ud   r5.6<0;1,0>:ud   {AccWrEn}
(W)     mad (1|M0)               r15.0<1>:f    r38.2<0;0>:f      r14.0<0;0>:f      r13.0<0>:f       {Compacted,$11.dst}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r37.0<0;1,0>:d    r6.4<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r7.0<1>:d     r37.0<0;1,0>:d    r6.2<0;1,0>:d    {Compacted}
(W)     cmp (16|M0)   (eq)f1.0   null<1>:d     r38.5<0;1,0>:d    0:w              
(W)     add (1|M0)               r8.0<1>:d     r7.0<0;1,0>:d     r37.1<0;1,0>:d   {Compacted,I@2}
(W)     add (1|M0)               r14.0<1>:d    r11.0<0;1,0>:d    r6.6<0;1,0>:d    {Compacted,F@1}
(W)     mul (1|M0)               acc0.0<1>:d   r8.0<0;1,0>:d     r6.8<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r45.0<1>:d    r8.0<0;1,0>:d     r6.4<0;1,0>:d    {Compacted}
(W)     addc (1|M0)              r46.0<1>:ud   r41.0<0;1,0>:ud   0x80:ud              {AccWrEn}
(W)     math.log (1|M0)          r39.2<1>:f    r38.3<0;1,0>:f                   {$12}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r47.0<1>:ud   r44.0<0;1,0>:ud   0x80:ud              {AccWrEn}
(W)     math.inv (1|M0)          r38.7<1>:f    r2.1<0;1,0>:f                    {$13}
(W)     add3 (1|M0)              r39.3<1>:ud   r12.0<0;0>:ud     r14.0<0;0>:ud     r5.5<0>:ud       {I@6}
(W)     math.rsqt (1|M0)         r38.6<1>:f    r15.0<0;1,0>:f                   {$14}
(W)     add3 (1|M0)              r39.4<1>:ud   r2.0<0;0>:ud      r14.0<0;0>:ud     r5.7<0>:ud      
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r39.5<1>:d    r37.4<0;1,0>:d                  
(W)     mov (1|M0)               r39.6<1>:d    r37.5<0;1,0>:d                  
(W)     mov (1|M0)               r40.1<1>:d    r5.2<0;1,0>:d                   
(W)     mov (1|M0)               r40.2<1>:d    r5.3<0;1,0>:d                   
(W)     mov (1|M0)               r40.4<1>:d    r4.6<0;1,0>:d                   
(W)     mov (1|M0)               r40.5<1>:d    r4.7<0;1,0>:d                   
(W)     mov (1|M0)               r46.1<1>:d    8:w                              
(W)     mov (1|M0)               r41.14<1>:uw  f1.0<0;1,0>:uw                   {Compacted}
        sync.nop                             null                             {Compacted,$12.dst}
(W)     add (1|M0)               r39.7<1>:ud   r3.0<0;1,0>:ud    r39.3<0;1,0>:ud  {I@7}
(W)     add (1|M0)               r40.3<1>:ud   r2.0<0;1,0>:ud    r39.4<0;1,0>:ud  {I@7}
// Loop over i = lane, lane + 128 (until i >= width; i += 128 at the end of the body).
// Row addresses of raw[i], weight[i] (64-bit pairs per half).
L2360:
        shl (16|M0)              r2.0<1>:d     r42.0<1;1,0>:d    2:w               {Compacted,$13.src}
        addc (8|M0)              r8.0<1>:ud    r40.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        sync.allrd                           ($1,$3)                
        shr (16|M0)              r12.0<1>:ud   r42.0<1;1,0>:ud   30:w               {$15.src}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r40.0<0;1,0>:ud   r3.0<1;1,0>:ud   {AccWrEn}
        sync.allwr                           ($13,$14)                
        add3 (8|M0)              r18.0<1>:ud   r10.0<1;0>:ud     r38.4<0;0>:ud     r12.0<1>:ud      {I@2}
        sync.nop                             null                             {Compacted,$2.src}
        mov (8|M8)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$0.src}
        addc (8|M0)              r16.0<1>:ud   r2.0<1;1,0>:ud    r39.5<0;1,0>:ud  {AccWrEn,Compacted}
        add3 (8|M8)              r20.0<1>:ud   r14.0<1;0>:ud     r38.4<0;0>:ud     r13.0<1>:ud      {I@2}
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r17.0<1>:ud   r3.0<1;1,0>:ud    r39.5<0;1,0>:ud  {AccWrEn}
        mov (8|M0)               r23.1<2>:ud   r18.0<1;1,0>:ud                 
        mov (8|M8)               r25.1<2>:ud   r20.0<1;1,0>:ud                  {I@4}
        mov (8|M0)               r23.0<2>:d    r8.0<1;1,0>:d                   
        mov (8|M8)               r28.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M8)               r25.0<2>:d    r9.0<1;1,0>:d                   
        add3 (8|M0)              r32.1<2>:ud   r22.0<1;0>:ud     r12.0<1;0>:ud     r39.6<0>:ud      {I@7}
// send: load raw[i] into r30.
        send.ugm (16|M0)         r30      r23     null:0  0x0            0x08200580           {A@2,$4} // wr:4+0, rd:2; load.ugm.d32.a64
        add3 (8|M8)              r34.1<2>:ud   r28.0<1;0>:ud     r13.0<1;0>:ud     r39.6<0>:ud     
        mov (8|M0)               r32.0<2>:d    r16.0<1;1,0>:d                  
        mov (8|M8)               r34.0<2>:d    r17.0<1;1,0>:d                  
        cmp (16|M0)   (lt)f1.0   null<1>:d     r42.0<1;1,0>:ud   r6.5<0;1,0>:ud  
// send: load weight[i] into r10.
        send.ugm (16|M0)         r10      r32     null:0  0x0            0x08200580           {A@2,$5} // wr:4+0, rd:2; load.ugm.d32.a64
// result = raw[i] * scale * weight[i] (r48).
        mul (16|M0)              acc0.0<1>:f   r30.0<1;1,0>:f    r38.6<0;1,0>:f   {Compacted,$4.dst}
        mul (16|M0)              r48.0<1>:f    acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted,$5.dst}
// i < rope (f1.0): rotate, else keep result (L3688).
(~f1.0) goto (16|M0)                         L3688                  L3688                
L2744:
(W)     mov (1|M0)               f1.1<1>:uw    r41.14<0;1,0>:uw                
// pair = i % half_dims and the partner index other = i < half_dims ? i + half_dims : i - half_dims: the modulus is
// a float division through math.inv and a correction (lines 231-260).
(~f1.1) goto (16|M0)                         L2808                  L2808                
L2776:
        mov (16|M0)              r50.0<1>:ud   0xD0000000:ud                             
        goto (16|M0)                         L2808                  L3200                
L2808:
        join (16|M0)                         L3200                                
L2824:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r8.0<1>:f     r38.5<0;1,0>:ud                  {Compacted,A@1}
(W)     mov (1|M0)               r3.1<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r8.1<1>:f     r8.0<0;1,0>:f                    {@2,$6}
        mov (16|M0)              r10.0<1>:f    r42.0<1;1,0>:ud                  {Compacted}
        sync.nop                             null                             {Compacted,$6.dst}
(W)     mad (1|M0)               r6.6<1>:f     r8.1<0;0>:f       r3.1<0;0>:f       r8.1<0>:f        {F@2}
(W)     mov (1|M0)               r2.0<1>:ud    r8.0<0;1,0>:f                   
        mov (16|M0)              r14.0<1>:ud   r10.0<1;1,0>:f                   {F@2}
        mul (16|M0)              r12.0<1>:f    r10.0<1;1,0>:f    r6.6<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r38.5<0;1,0>:d    -r2.0<0;1,0>:d   {Compacted,I@2}
        add (16|M0)              r14.0<1>:d    r42.0<1;1,0>:d    -r14.0<1;1,0>:d  {Compacted,I@2}
        mov (16|M0)              r16.0<1>:ud   r12.0<1;1,0>:f                   {F@1}
(W)     mov (1|M0)               r9.0<1>:f     r3.0<0;1,0>:ud                   {Compacted,I@3}
        mov (16|M0)              r18.0<1>:f    r14.0<1;1,0>:ud                  {Compacted,I@2}
        mov (16|M0)              r20.0<1>:f    r16.0<1;1,0>:ud                  {Compacted,I@1}
        mad (16|M0)              acc0.0<1>:f   r10.0<1;0>:f      r20.0<1;0>:f      -r8.0<0>:f       {Compacted,F@1}
        mad (16|M0)              acc2.0<1>:f   r18.0<1;0>:f      r20.0<1;0>:f      -r9.0<0>:f       {Compacted}
        add (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mul (16|M0)              r28.0<1>:f    r6.6<0;1,0>:f     acc0.0<1;1,0>:f 
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        mov (16|M0)              r30.0<1>:ud   r28.0<1;1,0>:f                   {A@1}
        add (16|M0)              r30.0<1>:d    r30.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r30.0<1;1,0>:d    r38.10<0;1,0>:uw {Compacted,I@1}
        mach (8|M0)              r30.0<1>:d    r30.0<1;1,0>:d    r38.5<0;1,0>:d   {Compacted}
(W)     mul (8|M8)               acc0.0<1>:d   r31.0<1;1,0>:d    r38.10<0;1,0>:uw
        mach (8|M8)              r31.0<1>:d    r31.0<1;1,0>:d    r38.5<0;1,0>:d   {Compacted}
        add (16|M0)              r2.0<1>:d     r42.0<1;1,0>:d    -r30.0<1;1,0>:d  {Compacted,I@1}
        cmp (16|M0)   (lt)f1.1   null<1>:d     r2.0<1;1,0>:ud    r38.5<0;1,0>:ud  {I@1}
(~f1.1) sel (16|M0)              r10.0<1>:d    r38.5<0;1,0>:d    0:w              
        add3 (16|M0)             r10.0<1>:d    r42.0<1;0>:d      -r30.0<1;0>:d     -r10.0<1>:d      {I@1}
        mov (16|M0)              r8.0<1>:f     r10.0<1;1,0>:ud                  {Compacted,I@1}
        mul (16|M0)              r50.0<1>:f    r8.0<1;1,0>:f     -2.0:f               {Compacted,F@1}
L3200:
        join (16|M0)                         L3688                                
// angle = (float)at * exp2((-2 * pair * (1 / rope)) * log2(rope_base)): the product chain (288-290), math.exp at 291,
// the multiply by at (292).
L3216:
        cmp (16|M0)   (lt)f1.0   null<1>:d     r42.0<1;1,0>:ud   r38.5<0;1,0>:ud 
(f1.0)  sel (16|M0)              r2.0<1>:d     r38.5<0;1,0>:d    -r38.5<0;1,0>:d 
        add (16|M0)              r8.0<1>:d     r42.0<1;1,0>:d    r2.0<1;1,0>:d    {Compacted,A@1}
        shl (16|M0)              r10.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r12.0<1>:ud   r40.0<0;1,0>:ud   r10.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        shr (16|M0)              r16.0<1>:ud   r8.0<1;1,0>:ud    30:w              
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r40.0<0;1,0>:ud   r11.0<1;1,0>:ud  {AccWrEn}
        add3 (8|M0)              r22.0<1>:ud   r14.0<1;0>:ud     r38.4<0;0>:ud     r16.0<1>:ud      {I@2}
        mov (8|M8)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r20.0<1>:ud   r10.0<1;1,0>:ud   r39.5<0;1,0>:ud  {AccWrEn,Compacted}
        add3 (8|M8)              r24.0<1>:ud   r18.0<1;0>:ud     r38.4<0;0>:ud     r17.0<1>:ud      {I@2}
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r21.0<1>:ud   r11.0<1;1,0>:ud   r39.5<0;1,0>:ud  {AccWrEn}
        mov (8|M0)               r27.1<2>:ud   r22.0<1;1,0>:ud                 
        mov (8|M8)               r29.1<2>:ud   r24.0<1;1,0>:ud                  {I@4}
        mov (8|M0)               r27.0<2>:d    r12.0<1;1,0>:d                  
        mov (8|M8)               r2.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M8)               r29.0<2>:d    r13.0<1;1,0>:d                  
        add3 (8|M0)              r31.1<2>:ud   r26.0<1;0>:ud     r16.0<1;0>:ud     r39.6<0>:ud      {I@7}
// send: load raw[other] into r8.
        send.ugm (16|M0)         r8       r27     null:0  0x0            0x08200580           {A@2,$7} // wr:4+0, rd:2; load.ugm.d32.a64
        add3 (8|M8)              r33.1<2>:ud   r2.0<1;0>:ud      r17.0<1;0>:ud     r39.6<0>:ud     
        mov (8|M0)               r31.0<2>:d    r20.0<1;1,0>:d                  
        mov (8|M8)               r33.0<2>:d    r21.0<1;1,0>:d                  
        mul (16|M0)              acc0.0<1>:f   r50.0<1;1,0>:f    r38.7<0;1,0>:f   {Compacted}
// send: load weight[other] into r14.
        send.ugm (16|M0)         r14      r31     null:0  0x0            0x08200580           {A@1,$8} // wr:4+0, rd:2; load.ugm.d32.a64
        mul (16|M0)              r10.0<1>:f    acc0.0<1;1,0>:f   r39.2<0;1,0>:f   {Compacted}
// math.exp (exp2) of the exponent; then math.sin at 293 and math.cos at 295 of the angle.
        math.exp (16|M0)         r18.0<1>:f    r10.0<1;1,0>:f                   {@1,$9}
        mul (16|M0)              r22.0<1>:f    r18.0<1;1,0>:f    r39.1<0;1,0>:f   {Compacted,$9.dst}
        math.sin (16|M0)         r12.0<1>:f    r22.0<1;1,0>:f                   {@1,$10}
        sync.nop                             null                             {Compacted,$7.src}
        math.cos (16|M0)         r28.0<1>:f    r22.0<1;1,0>:f                   {$11}
// partner = raw[other] * scale * weight[other]; result = result * cos + (i < half_dims ? -partner : partner) * sin.
        mul (16|M0)              acc0.0<1>:f   r8.0<1;1,0>:f     r38.6<0;1,0>:f   {Compacted,$7.dst}
        mul (16|M0)              r24.0<1>:f    acc0.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,$8.dst}
(f1.0)  mov (16|M0)              r24.0<1>:f    -r24.0<1;1,0>:f                  {Compacted,F@1}
        sync.nop                             null                             {Compacted,$10.dst}
        mul (16|M0)              acc0.0<1>:f   r24.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,F@1}
        mad (16|M0)              r48.0<1>:f    acc0.0<1;0>:f     r28.0<1;0>:f      r48.0<1>:f       {$11.dst}
// Rotation done (or skipped for i >= rope).
L3688:
        join (16|M0)                         L6840                                
// A query head (f0.1) goes to its store at L6600; a key or value row falls into store().
L3704:
(f0.1)  goto (16|M0)                         L6600                  L6600                
// store(result, keys + row, i), part 1, the value rounded to BF16: x = bf16(result) (NaN stays NaN; else
// (bits + 0x7FFF + ((bits >> 16) & 1)) & 0xFFFF0000), into r48.
L3720:
        cmp (16|M0)   (ne)f1.0   null<1>:f     r48.0<1;1,0>:f    r48.0<1;1,0>:f   {F@1}
(~f1.0) shr (16|M0)              r2.0<1>:ud    r48.0<1;1,0>:ud   16:w              
(~f1.0) and (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     1:w               {I@1}
(~f1.0) add3 (16|M0)             r8.0<1>:d     r2.0<1;0>:d       r48.0<1;0>:d      32767:w               {I@1}
(~f1.0) and (16|M0)              r48.0<1>:d    r8.0<1;1,0>:d     -65536:d               {A@1}
        cmp (16|M0)   (ne)f1.1   null<1>:f     r48.0<1;1,0>:f    r48.0<1;1,0>:f   {I@1}
// amax = sub_group_reduce_max(isnan(x) ? infinity : |x|): the 16 lanes by sel ge over 8, 4, 2 and 1 lanes (r7 ..
// r11), result in r40.6 (a NaN or infinity makes the group's scale byte 0x7F).
(W)     mov (16|M0)              r2.0<1>:ud    0xFF800000:ud                             
(~f1.1) sel (16|M0)              r2.0<1>:f     (abs)r48.0<1;1,0>:f  inf:f            {I@1}
(W)     sel (8|M0)    (ge)f0.0   r7.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {F@1}
(W)     mov (4|M0)               r8.0<1>:ud    r7.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r9.0<1>:f     r7.0<1;1,0>:f     r8.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r10.0<1>:ud   r9.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r11.0<1>:f    r9.0<1;1,0>:f     r10.0<1;1,0>:f   {I@1}
(W)     sel (1|M0)    (ge)f0.0   r40.6<1>:f    r11.0<0;1,0>:f    r11.1<0;1,0>:f   {F@1}
// scale = e4m3_byte(clamp(amax * (1 / 6), 2^-9, 448)): the multiply by 0x3E2AAAAB, the clamp (1.953125e-03 .. 448),
// into r40.7; below 2^-6 (0.015625, f1.1) the subnormal path rint(f * 512) (rnde at 338), else the exponent / mantissa
// rounding (shr 20, + 0x7FFFF + bit 20, - 960) at 327-332; the byte in r41.1.
(W)     mul (1|M0)               r6.6<1>:f     r40.6<0;1,0>:f    0x3E2AAAAB:f               {F@1}
(W)     sel (1|M0)    (ge)f0.0   r12.0<1>:f    r6.6<0;1,0>:f     1.953125e-03:f               {F@1}
(W)     sel (1|M0)    (lt)f0.0   r40.7<1>:f    r12.0<0;1,0>:f    448.0:f               {F@1}
(W)     cmp (16|M0)   (lt)f1.1   null<1>:f     r40.7<0;1,0>:f    0.015625:f               {F@1}
(f1.1)  goto (16|M0)                         L4120                  L4120                
L4024:
(W)     shr (1|M0)               r2.0<1>:ud    r40.7<0;1,0>:ud   20:w              
(W)     mov (1|M0)               r8.0<1>:f     7.34683e-40:f                              
(W)     and (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     1:w               {Compacted,I@1}
(W)     add3 (1|M0)              r6.6<1>:d     r3.0<0;0>:d       r40.7<0;0>:d      r8.0<0>:d        {A@1}
(W)     shr (1|M0)               r7.0<1>:ud    r6.6<0;1,0>:ud    20:w               {I@1}
(W)     add (1|M0)               r41.1<1>:d    r7.0<0;1,0>:d     -960:w               {Compacted,I@1}
        goto (16|M0)                         L4120                  L4168                
L4120:
        join (16|M0)                         L4168                                
L4136:
(W)     mul (1|M0)               r2.0<1>:f     r40.7<0;1,0>:f    512.0:f               {Compacted}
(W)     rnde (1|M0)              r3.0<1>:f     r2.0<0;1,0>:f                    {Compacted,F@1}
(W)     mov (1|M0)               r41.1<1>:ud   r3.0<0;1,0>:f                    {F@1}
L4168:
        join (16|M0)                         L6600                                
L4184:
// s = e4m3_value(scale): bytes < 8 are subnormal (byte * 2^-9), others (byte << 20) + 0x3C000000 as a float.
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r41.1<0;1,0>:ud   0x8:uw              {I@2}
(f1.0)  goto (16|M0)                         L4256                  L4256                
L4216:
(W)     shl (1|M0)               r2.0<1>:d     r41.1<0;1,0>:d    20:w               {Compacted}
(W)     add (1|M0)               r41.2<1>:d    r2.0<0;1,0>:d     1006632960:d               {I@1}
        goto (16|M0)                         L4256                  L4288                
L4256:
        join (16|M0)                         L4288                                
L4272:
(W)     mov (1|M0)               r2.0<1>:f     r41.1<0;1,0>:ud                  {Compacted,I@3}
(W)     mul (1|M0)               r41.2<1>:f    r2.0<0;1,0>:f     1.953125e-03:f               {Compacted,F@1}
L4288:
        join (16|M0)                         L6600                                
L4304:
(W)     mul (1|M0)               r2.0<1>:f     r41.2<0;1,0>:f    0.25:f               {Compacted,F@1}
(W)     mul (1|M0)               r3.0<1>:f     r41.2<0;1,0>:f    0.75:f               {Compacted}
(W)     mul (1|M0)               r6.6<1>:f     r41.2<0;1,0>:f    1.25:f              
(W)     mul (1|M0)               r7.0<1>:f     r41.2<0;1,0>:f    1.75:f               {Compacted}
(W)     mul (1|M0)               r18.0<1>:f    r41.2<0;1,0>:f    2.5:f               {Compacted}
// code = the number of midpoints of 0, 0.5, 1, 1.5, 2, 3, 4, 6 (times s) that |x| exceeds, with > and >= alternating
// (0.25 s, 0.75 s, 1.25 s, 1.75 s, 2.5 s, 3.5 s, 5 s), so ties go to the even code; NaN compares false: code 0.
        cmp (16|M0)   (gt)f1.0   r8.0<1>:f     (abs)r48.0<1;1,0>:f  r2.0<0;1,0>:f {F@5}
        cmp (16|M0)   (ge)f1.1   r12.0<1>:f    (abs)r48.0<1;1,0>:f  r3.0<0;1,0>:f {F@5}
        cmp (16|M0)   (gt)f1.0   r10.0<1>:f    (abs)r48.0<1;1,0>:f  r6.6<0;1,0>:f {F@5}
(W)     mul (1|M0)               r19.0<1>:f    r41.2<0;1,0>:f    3.5:f               {Compacted}
(W)     mul (1|M0)               r2.0<1>:f     r41.2<0;1,0>:f    5.0:f               {Compacted}
        cmp (16|M0)   (ge)f1.1   r16.0<1>:f    (abs)r48.0<1;1,0>:f  r7.0<0;1,0>:f {F@7}
        cmp (16|M0)   (gt)f1.0   r20.0<1>:f    (abs)r48.0<1;1,0>:f  r18.0<0;1,0>:f {F@7}
        add3 (16|M0)             r14.0<1>:d    -r8.0<1;0>:d      -r12.0<1;0>:d     -r10.0<1>:d      {A@5}
        cmp (16|M0)   (ge)f1.1   r24.0<1>:f    (abs)r48.0<1;1,0>:f  r19.0<0;1,0>:f {F@4}
        cmp (16|M0)   (gt)f1.0   r28.0<1>:f    (abs)r48.0<1;1,0>:f  r2.0<0;1,0>:f {F@4}
        add3 (16|M0)             r22.0<1>:d    r14.0<1;0>:d      -r16.0<1;0>:d     -r20.0<1>:d      {A@1}
        shr (16|M0)              r26.0<1>:ud   r48.0<1;1,0>:ud   28:w              
        add3 (16|M0)             r52.0<1>:d    r22.0<1;0>:d      -r24.0<1;0>:d     -r28.0<1>:d      {A@1}
        and (16|M0)   (eq)f1.0   null<1>:d     r42.0<1;1,0>:d    1:w              
// | (x >> 31) << 3: bit 3 of the code is the sign.
        bfn.0xEA (16|M0)         r8.0<1>:ud    r52.0<1;0>:ud     r26.0<1;0>:ud     r46.1<0>:ud      {I@2} // s0|s1&s2
// Value 2b is byte b's low nibble: the lane pairs are swapped (shuffle xor 1) and even lanes combine code | high << 4.
(W)     mov (8|M0)               r10.0<2>:d    r8.1<2;1,0>:d                    {I@1}
(W)     mov (8|M0)               r10.1<2>:d    r8.0<2;1,0>:d                   
        and (16|M0)              r56.0<1>:d    r26.0<1;1,0>:d    8:w               {Compacted}
        mov (16|M0)              r54.0<1>:d    r10.0<1;1,0>:d                   {I@2}
// Even lanes (f1.0) only: store the byte of value pair i / 2: row + i / 2.
(~f1.0) goto (16|M0)                         L4824                  L4824                
L4648:
// Address: keys row + i / 2 (the row base from r41, r39.3).
        shr (16|M0)              r8.0<1>:ud    r42.0<1;1,0>:ud   1:w              
        addc (8|M0)              r10.0<1>:ud   r41.0<0;1,0>:ud   r8.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        shl (16|M0)              r2.0<1>:d     r54.0<1;1,0>:d    4:w               {Compacted}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r41.0<0;1,0>:ud   r9.0<1;1,0>:ud   {AccWrEn}
        bfn.0xFE (16|M0)         r2.0<1>:ud    r2.0<1;0>:ud      r52.0<1;0>:ud     r56.0<1>:ud      {I@3} // s0|s1|s2
        mov (8|M8)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r13.1<2>:ud   r12.0<1;1,0>:ud   r39.3<0;1,0>:ud  {I@4}
        mov (16|M0)              r20.0<1>:ud   r2.0<4;1,0>:ub                   {I@3}
        add (8|M8)               r15.1<2>:ud   r18.0<1;1,0>:ud   r39.3<0;1,0>:ud  {I@3}
        mov (8|M0)               r13.0<2>:d    r10.0<1;1,0>:d                  
        mov (8|M8)               r15.0<2>:d    r11.0<1;1,0>:d                  
// send: store one byte (d8u32): keys[row + i / 2] = code | high << 4.
        send.ugm (16|M0)         null     r13     r20:2   0x0            0x08000984           {A@1,$15} // wr:4+2, rd:0; store.ugm.d8u32.a64
L4824:
        join (16|M0)                         L6600                                
L4840:
// Lane 0 of each group of 16 (f0.0) stores the scale byte at row + 128 + i / 16: the scale, or 0x7F for a NaN or an
// infinite amax.
(~f0.0) goto (16|M0)                         L5072                  L5072                
L4856:
(W)     cmp (1|M0)    (eq)f1.1   null<1>:f     r40.6<0;1,0>:f    inf:f              
        shr (16|M0)              r8.0<1>:ud    r42.0<1;1,0>:ud   4:w              
        addc (8|M0)              r10.0<1>:ud   r8.0<1;1,0>:ud    r46.0<0;1,0>:ud  {AccWrEn,Compacted,I@1}
(W&~f1.1) cmp (1|M0)  (ne)f1.1   null<1>:f     r40.6<0;1,0>:f    r40.6<0;1,0>:f  
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r9.0<1;1,0>:ud    r46.0<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r13.0<1>:hf   0.0:hf                              {$15.src}
(W&~f1.1) sel (1|M0)             r2.0<2>:b     r41.4<0;1,0>:b    127:w              
        mov (8|M8)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r14.1<2>:ud   r12.0<1;0>:ud     r13.0<0;0>:uw     r39.7<0>:ud      {A@1}
        mov (16|M0)              r20.0<1>:ud   r2.0<0;1,0>:ub                   {I@3}
        add3 (8|M8)              r16.1<2>:ud   r18.0<1;0>:ud     r13.0<0;0>:uw     r39.7<0>:ud      {I@3}
        mov (8|M0)               r14.0<2>:d    r10.0<1;1,0>:d                  
        mov (8|M8)               r16.0<2>:d    r11.0<1;1,0>:d                  
// send: store one byte (d8u32): keys[row + 128 + i / 16].
        send.ugm (16|M0)         null     r14     r20:2   0x0            0x08000984           {A@1,$0} // wr:4+2, rd:0; store.ugm.d8u32.a64
L5072:
        join (16|M0)                         L6600                                
// The value row, the same store() on v[source + i]: the load, BF16 rounding, amax, scale, codes and the two byte
// stores, with values in place of keys (amax r41.3, scale r41.4, byte r41.5).
L5088:
        add (16|M0)              r2.0<1>:d     r39.0<0;1,0>:d    r42.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r8.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r10.0<1>:ud   r8.0<1;1,0>:ud    r40.1<0;1,0>:ud  {AccWrEn,Compacted,I@1}
        shr (16|M0)              r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r9.0<1;1,0>:ud    r40.1<0;1,0>:ud  {AccWrEn}
        sync.allrd                           ($0,$15)                
        add3 (8|M0)              r13.1<2>:ud   r12.0<1;0>:ud     r2.0<1;0>:ud      r40.2<0>:ud      {I@2}
        mov (8|M8)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r13.0<2>:d    r10.0<1;1,0>:d                  
        add3 (8|M8)              r15.1<2>:ud   r18.0<1;0>:ud     r3.0<1;0>:ud      r40.2<0>:ud      {I@2}
        mov (8|M8)               r15.0<2>:d    r11.0<1;1,0>:d                  
// send: load v[source + i] into r58.
        send.ugm (16|M0)         r58      r13     null:0  0x0            0x08200580           {A@1,$12} // wr:4+0, rd:2; load.ugm.d32.a64
        cmp (16|M0)   (ne)f1.1   null<1>:f     r58.0<1;1,0>:f    r58.0<1;1,0>:f   {$12.dst}
(~f1.1) shr (16|M0)              r2.0<1>:ud    r58.0<1;1,0>:ud   16:w              
(~f1.1) and (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     1:w               {I@1}
(~f1.1) add3 (16|M0)             r8.0<1>:d     r2.0<1;0>:d       r58.0<1;0>:d      32767:w               {I@1}
(~f1.1) and (16|M0)              r58.0<1>:d    r8.0<1;1,0>:d     -65536:d               {A@1}
        cmp (16|M0)   (ne)f1.1   null<1>:f     r58.0<1;1,0>:f    r58.0<1;1,0>:f   {I@1}
(W)     mov (16|M0)              r2.0<1>:f     -inf:f                               {Compacted}
(~f1.1) sel (16|M0)              r2.0<1>:f     (abs)r58.0<1;1,0>:f  inf:f           
(W)     sel (8|M0)    (ge)f0.0   r7.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {F@1}
(W)     mov (4|M0)               r8.0<1>:ud    r7.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r9.0<1>:f     r7.0<1;1,0>:f     r8.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r10.0<1>:ud   r9.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r11.0<1>:f    r9.0<1;1,0>:f     r10.0<1;1,0>:f   {I@1}
(W)     sel (1|M0)    (ge)f0.0   r41.3<1>:f    r11.0<0;1,0>:f    r11.1<0;1,0>:f   {F@1}
(W)     mul (1|M0)               r6.6<1>:f     r41.3<0;1,0>:f    0x3E2AAAAB:f               {F@1}
(W)     sel (1|M0)    (ge)f0.0   r12.0<1>:f    r6.6<0;1,0>:f     1.953125e-03:f               {F@1}
(W)     sel (1|M0)    (lt)f0.0   r41.4<1>:f    r12.0<0;1,0>:f    448.0:f               {F@1}
(W)     cmp (16|M0)   (lt)f1.1   null<1>:f     r41.4<0;1,0>:f    0.015625:f               {F@1}
(f1.1)  goto (16|M0)                         L5648                  L5648                
L5552:
(W)     shr (1|M0)               r2.0<1>:ud    r41.4<0;1,0>:ud   20:w              
(W)     mov (1|M0)               r8.0<1>:f     7.34683e-40:f                              
(W)     and (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     1:w               {Compacted,I@1}
(W)     add3 (1|M0)              r6.6<1>:d     r3.0<0;0>:d       r41.4<0;0>:d      r8.0<0>:d        {A@1}
(W)     shr (1|M0)               r7.0<1>:ud    r6.6<0;1,0>:ud    20:w               {I@1}
(W)     add (1|M0)               r41.5<1>:d    r7.0<0;1,0>:d     -960:w               {Compacted,I@1}
        goto (16|M0)                         L5648                  L5696                
L5648:
        join (16|M0)                         L5696                                
L5664:
(W)     mul (1|M0)               r2.0<1>:f     r41.4<0;1,0>:f    512.0:f               {Compacted}
(W)     rnde (1|M0)              r3.0<1>:f     r2.0<0;1,0>:f                    {Compacted,F@1}
(W)     mov (1|M0)               r41.5<1>:ud   r3.0<0;1,0>:f                    {F@1}
L5696:
        join (16|M0)                         L6600                                
L5712:
(W)     cmp (16|M0)   (lt)f1.1   null<1>:d     r41.5<0;1,0>:ud   0x8:uw              {I@2}
(f1.1)  goto (16|M0)                         L5784                  L5784                
L5744:
(W)     shl (1|M0)               r2.0<1>:d     r41.5<0;1,0>:d    20:w               {Compacted}
(W)     add (1|M0)               r41.6<1>:d    r2.0<0;1,0>:d     1006632960:d               {I@1}
        goto (16|M0)                         L5784                  L5816                
L5784:
        join (16|M0)                         L5816                                
L5800:
(W)     mov (1|M0)               r2.0<1>:f     r41.5<0;1,0>:ud                  {Compacted,I@3}
(W)     mul (1|M0)               r41.6<1>:f    r2.0<0;1,0>:f     1.953125e-03:f               {Compacted,F@1}
L5816:
        join (16|M0)                         L6600                                
L5832:
(W)     mul (1|M0)               r2.0<1>:f     r41.6<0;1,0>:f    0.25:f               {Compacted,F@1}
(W)     mul (1|M0)               r3.0<1>:f     r41.6<0;1,0>:f    0.75:f               {Compacted}
(W)     mul (1|M0)               r6.6<1>:f     r41.6<0;1,0>:f    1.25:f              
(W)     mul (1|M0)               r7.0<1>:f     r41.6<0;1,0>:f    1.75:f               {Compacted}
(W)     mul (1|M0)               r18.0<1>:f    r41.6<0;1,0>:f    2.5:f               {Compacted}
        cmp (16|M0)   (gt)f1.1   r8.0<1>:f     (abs)r58.0<1;1,0>:f  r2.0<0;1,0>:f {F@5}
        cmp (16|M0)   (ge)f1.1   r12.0<1>:f    (abs)r58.0<1;1,0>:f  r3.0<0;1,0>:f {F@5}
        cmp (16|M0)   (gt)f1.1   r10.0<1>:f    (abs)r58.0<1;1,0>:f  r6.6<0;1,0>:f {F@5}
(W)     mul (1|M0)               r19.0<1>:f    r41.6<0;1,0>:f    3.5:f               {Compacted}
(W)     mul (1|M0)               r2.0<1>:f     r41.6<0;1,0>:f    5.0:f               {Compacted}
        cmp (16|M0)   (ge)f1.1   r16.0<1>:f    (abs)r58.0<1;1,0>:f  r7.0<0;1,0>:f {F@7}
        cmp (16|M0)   (gt)f1.1   r20.0<1>:f    (abs)r58.0<1;1,0>:f  r18.0<0;1,0>:f {F@7}
        add3 (16|M0)             r14.0<1>:d    -r8.0<1;0>:d      -r12.0<1;0>:d     -r10.0<1>:d      {A@5}
        cmp (16|M0)   (ge)f1.1   r24.0<1>:f    (abs)r58.0<1;1,0>:f  r19.0<0;1,0>:f {F@4}
        cmp (16|M0)   (gt)f1.1   r28.0<1>:f    (abs)r58.0<1;1,0>:f  r2.0<0;1,0>:f {F@4}
        add3 (16|M0)             r22.0<1>:d    r14.0<1;0>:d      -r16.0<1;0>:d     -r20.0<1>:d      {A@1}
        shr (16|M0)              r26.0<1>:ud   r58.0<1;1,0>:ud   28:w              
        add3 (16|M0)             r60.0<1>:d    r22.0<1;0>:d      -r24.0<1;0>:d     -r28.0<1>:d      {A@1}
        bfn.0xEA (16|M0)         r8.0<1>:ud    r60.0<1;0>:ud     r26.0<1;0>:ud     r46.1<0>:ud      {I@1} // s0|s1&s2
(W)     mov (8|M0)               r10.0<2>:d    r8.1<2;1,0>:d                    {I@1}
(W)     mov (8|M0)               r10.1<2>:d    r8.0<2;1,0>:d                   
        and (16|M0)              r64.0<1>:d    r26.0<1;1,0>:d    8:w               {Compacted}
        mov (16|M0)              r62.0<1>:d    r10.0<1;1,0>:d                   {I@2}
(~f1.0) goto (16|M0)                         L6336                  L6336                
L6160:
        shr (16|M0)              r8.0<1>:ud    r42.0<1;1,0>:ud   1:w              
        addc (8|M0)              r10.0<1>:ud   r44.0<0;1,0>:ud   r8.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        shl (16|M0)              r2.0<1>:d     r62.0<1;1,0>:d    4:w               {Compacted}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r44.0<0;1,0>:ud   r9.0<1;1,0>:ud   {AccWrEn}
        bfn.0xFE (16|M0)         r2.0<1>:ud    r2.0<1;0>:ud      r60.0<1;0>:ud     r64.0<1>:ud      {I@3} // s0|s1|s2
        mov (8|M8)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r13.1<2>:ud   r12.0<1;1,0>:ud   r39.4<0;1,0>:ud  {I@4}
        mov (16|M0)              r20.0<1>:ud   r2.0<4;1,0>:ub                   {I@3}
        add (8|M8)               r15.1<2>:ud   r18.0<1;1,0>:ud   r39.4<0;1,0>:ud  {I@3}
        mov (8|M0)               r13.0<2>:d    r10.0<1;1,0>:d                  
        mov (8|M8)               r15.0<2>:d    r11.0<1;1,0>:d                  
// send: store one byte (d8u32): values[row + i / 2].
        send.ugm (16|M0)         null     r13     r20:2   0x0            0x08000984           {A@1,$1} // wr:4+2, rd:0; store.ugm.d8u32.a64
L6336:
        join (16|M0)                         L6600                                
L6352:
(~f0.0) goto (16|M0)                         L6600                  L6784                
L6368:
(W)     cmp (1|M0)    (eq)f1.0   null<1>:f     r41.3<0;1,0>:f    inf:f              
        shr (16|M0)              r8.0<1>:ud    r42.0<1;1,0>:ud   4:w              
        addc (8|M0)              r10.0<1>:ud   r8.0<1;1,0>:ud    r47.0<0;1,0>:ud  {AccWrEn,Compacted,I@1}
(W&~f1.0) cmp (1|M0)  (ne)f1.0   null<1>:f     r41.3<0;1,0>:f    r41.3<0;1,0>:f  
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r9.0<1;1,0>:ud    r47.0<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r13.0<1>:hf   0.0:hf                              {$1.src}
(W&~f1.0) sel (1|M0)             r2.0<2>:b     r41.20<0;1,0>:b   127:w              
        mov (8|M8)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r14.1<2>:ud   r12.0<1;0>:ud     r13.0<0;0>:uw     r40.3<0>:ud      {A@1}
        mov (16|M0)              r20.0<1>:ud   r2.0<0;1,0>:ub                   {I@3}
        add3 (8|M8)              r16.1<2>:ud   r18.0<1;0>:ud     r13.0<0;0>:uw     r40.3<0>:ud      {I@3}
        mov (8|M0)               r14.0<2>:d    r10.0<1;1,0>:d                  
        mov (8|M8)               r16.0<2>:d    r11.0<1;1,0>:d                  
// send: store one byte (d8u32): values[row + 128 + i / 16].
        send.ugm (16|M0)         null     r14     r20:2   0x0            0x08000984           {A@1,$2} // wr:4+2, rd:0; store.ugm.d8u32.a64
        goto (16|M0)                         L6600                  L6784                
// A query head: q[(token * heads + slot) * width + i] = result (FP32).
L6600:
        join (16|M0)                         L6784                                
L6616:
// Address: q + (index + i) * 4 (64-bit pairs per half).
        add (16|M0)              r2.0<1>:d     r45.0<0;1,0>:d    r42.0<1;1,0>:d   {Compacted}
        shl (16|M0)              r8.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r10.0<1>:ud   r8.0<1;1,0>:ud    r40.4<0;1,0>:ud  {AccWrEn,Compacted,I@1}
        shr (16|M0)              r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r9.0<1;1,0>:ud    r40.4<0;1,0>:ud  {AccWrEn}
        sync.allrd                           ($0,$1,$2,$15)                
        add3 (8|M0)              r13.1<2>:ud   r12.0<1;0>:ud     r2.0<1;0>:ud      r40.5<0>:ud      {I@2}
        mov (8|M8)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r13.0<2>:d    r10.0<1;1,0>:d                  
        add3 (8|M8)              r15.1<2>:ud   r18.0<1;0>:ud     r3.0<1;0>:ud      r40.5<0>:ud      {I@2}
        mov (8|M8)               r15.0<2>:d    r11.0<1;1,0>:d                  
// send: store the query value (d32, two registers).
        send.ugm (16|M0)         null     r13     r48:2   0x0            0x08000584           {A@1,$3} // wr:4+2, rd:0; store.ugm.d32.a64
L6784:
        join (16|M0)                         L6840                                
// i += 128; loop while i < width.
L6800:
        add (16|M0)              r42.0<1>:d    r42.0<1;1,0>:d    128:w               {Compacted}
        cmp (16|M0)   (lt)f1.1   null<1>:d     r42.0<1;1,0>:ud   r6.4<0;1,0>:ud   {I@1}
(f1.1)  goto.b (16|M0)                       L6840                  L2360                
// End of the loop and of the work: reconverge, then end the thread.
L6840:
        join (16|M0)                         L6856                                
L6856:
(W)     mov (8|M0)               r127.0<1>:f   r36.0<1;1,0>:f                   {Compacted}
// send: end of thread (EOT).
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
// Padding after the end of the kernel (illegal instructions, a hash of the binary): never executed.
L6880:
(W)     mov (16|M0)              null<1>:ud    0x34E4254F:ud                             
(W)     mov (16|M0)              null<1>:ud    0x73F2ED15:ud                             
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
