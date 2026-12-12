// qsa_score_nvfp4: qsa_score over the NVFP4 mode's E4M3 pooled keys (source of truth; bootstrapped from
// ../qsa_score_nvfp4.cl; see src/qwen4/reference/qwen4_qsa.hpp, src/qwen4/layers/qwen4_ze_attn.hpp and qsa_keys_nvfp4). SIMD8, workgroup of 128
// (16 subgroups); grid x = groups striding over the blocks, z = token. For a token at position p that selects
// (visible = (p + 1) / 4 > blocks): scores[token * stride + b] = sum over the 4 heads of max(q_h . key_b, 0) for
// every b < visible, the heads added in order from 0.0. Subgroup s of group g takes blocks b = g * 16 + s, then
// + num_groups * 16. The pooled key of block b is 128 E4M3 bytes at pooled + 128 * b (one byte per dimension). Lane l
// holds the float4 columns l, l + 8, l + 16, l + 24 of each head (q is [token][4 heads][32 float4], E4M3 values stored
// as floats), and reads its four columns' dwords (bytes 4 * (c * 8 + l) .. + 3 of the key) with ONE block read of the
// whole 128-byte key: a SIMD8 block read of 32 dwords gives lane l the dwords l, l + 8, l + 16, l + 24. Each byte
// decodes to a float without a table: the byte's low 7 bits (exponent and mantissa) shifted to a float's bits 20-26,
// multiplied by 2^120 (1.329228e+36), give 2^(e - 7) * (1 + m / 8), or m * 2^-9 for a subnormal (a float denormal
// times 2^120: the float mode below keeps denormals); the sign bit negates; 0x7F in the low 7 bits is NaN.
// Stateful 32-bit addressing: the arguments are surface-state offsets, loaded into a0.0 before each access (q r2.5,
// pooled r2.6, scores r2.7, steps r3.0); the offsets are byte offsets from the surface base. No SLM.
// Registers: blocks r2.0, stride r2.1, num_groups(0) r2.2; r35 thread payload (r35.1 group x, r35.7 group z, r35.8:ub
// subgroup); token r36.0, visible r36.1, b r36.2, b step r36.3 (num_groups * 16), token * stride r101, lane == 0
// f0.0. Query float4 i = h * 4 + c lives in r(37 + 4 i) .. r(40 + 4 i) as x, y, z, w (a SIMD8 d32x4 load returns
// component-major): head 0 r37-r52, head 1 r53-r68, head 2 r69-r84, head 3 r85-r100. Per block: the four key dwords in
// r5 (c = 0), r6 (c = 1), r7 (c = 2), r8 (c = 3); the decode and the dot products are interleaved by the scheduler.
// Per-lane head sums part[0..3] in r20, r8, r12, r7; their subgroup sums in r36.4, r36.5, r36.6, r36.7.
// Prologue: dispatch delivers the cross-thread payload (arguments) in r2-r3 by the block read below.
L0:
// r127 = address of the payload (the thread payload's base, 64-byte aligned).
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
// send: cross-thread payload, the arguments (blocks, stride, num_groups and the surface offsets), into r2-r3.
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
// Keep the thread payload in r35; the float-mode bits of cr0 as the compiler sets them (denormals retained, which the
// key decode relies on); token = group z.
(W)     mov (8|M0)               r35.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (1|M0)               r36.0<1>:d    r35.7<0;1,0>:d                   {A@1}
        sync.nop                             null                             {Compacted,$0.dst}
// The token's step entry: steps + token * 16 bytes, surface offset in a0.0.
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r4.0<1>:ud    r36.0<0;1,0>:d    4:w               {I@2}
// send: load steps[token * 4] (its position) into r5.
(W)     send.ugm (1|M0)          r5       r4      null:0  a0.0        0x22108500           {ExBSO,A@1,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
// visible = (position + 1) / 4; a token that sees no more than `blocks` blocks does not select: end at L4008.
(W)     add (1|M0)               r3.1<1>:d     r5.0<0;1,0>:d     1:w               {Compacted,$1.dst}
(W)     shr (1|M0)               r36.1<1>:ud   r3.1<0;1,0>:ud    2:w               {I@1}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r36.1<0;1,0>:ud   r2.0<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L4008                  L4008                
// b = group x * 16 + subgroup; no block for this subgroup (b >= visible): end of thread.
L224:
(W)     shl (1|M0)               r3.1<1>:d     r35.1<0;1,0>:d    4:w               {Compacted}
(W)     add (1|M0)               r36.2<1>:d    r35.8<0;1,0>:ub   r3.1<0;1,0>:d    {I@1}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r36.2<0;1,0>:ud   r36.1<0;1,0>:ud  {I@1}
(~f0.0) goto (8|M0)                          L4008                  L4008                
// Pre-loop: token * 128 float4 (the query rows) or the lane vector 0..7: the sixteen query byte offsets
// (token * 128 + i * 8 + lane) * 16, i = 0..15, in r6-r20 (r5 for i = 12); b step; token * stride.
L280:
(W)     shl (1|M0)               r3.1<1>:d     r36.0<0;1,0>:d    7:w               {Compacted}
        mov (8|M0)               r4.0<1>:w     0x76543210:v                              
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
        or (8|M0)                r5.0<1>:d     r3.1<0;1,0>:d     r4.0<1;1,0>:w    {I@2}
(W)     mul (1|M0)               acc0.0<1>:d   r36.0<0;1,0>:d    r2.2<0;1,0>:uw   {Compacted}
        shl (8|M0)               r6.0<1>:d     r5.0<1;1,0>:d     4:w               {Compacted,I@2}
(W)     shl (1|M0)               r36.3<1>:d    r2.2<0;1,0>:d     4:w              
        add (8|M0)               r7.0<1>:d     r6.0<1;1,0>:d     128:w               {Compacted,I@2}
        add (8|M0)               r8.0<1>:d     r6.0<1;1,0>:d     256:w               {Compacted}
        add (8|M0)               r9.0<1>:d     r6.0<1;1,0>:d     384:w               {Compacted}
        or (8|M0)                r10.0<1>:d    r6.0<1;1,0>:d     512:w               {Compacted}
        add (8|M0)               r11.0<1>:d    r6.0<1;1,0>:d     640:w               {Compacted}
        add (8|M0)               r12.0<1>:d    r6.0<1;1,0>:d     768:w               {Compacted}
        add (8|M0)               r13.0<1>:d    r6.0<1;1,0>:d     896:w               {Compacted}
        or (8|M0)                r14.0<1>:d    r6.0<1;1,0>:d     1024:w               {Compacted}
        add (8|M0)               r15.0<1>:d    r6.0<1;1,0>:d     1152:w               {Compacted}
        add (8|M0)               r16.0<1>:d    r6.0<1;1,0>:d     1280:w               {Compacted}
        add (8|M0)               r17.0<1>:d    r6.0<1;1,0>:d     1408:w               {Compacted}
        or (8|M0)                r5.0<1>:d     r6.0<1;1,0>:d     1536:w               {Compacted}
        add (8|M0)               r18.0<1>:d    r6.0<1;1,0>:d     1664:w               {Compacted}
        add (8|M0)               r19.0<1>:d    r6.0<1;1,0>:d     1792:w               {Compacted}
        add (8|M0)               r20.0<1>:d    r6.0<1;1,0>:d     1920:w               {Compacted}
// send: the sixteen query float4 loads, d32x4 per lane (the query is read once per thread, before the loop).
// Query i = 0..15 lands in r(37 + 4 i), as the register map above.
        send.ugm (8|M0)          r37      r6      null:0  a0.0        0x22403500           {ExBSO,$2} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r41      r7      null:0  a0.0        0x22403500           {ExBSO,$3} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r45      r8      null:0  a0.0        0x22403500           {ExBSO,$4} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r49      r9      null:0  a0.0        0x22403500           {ExBSO,$5} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r53      r10     null:0  a0.0        0x22403500           {ExBSO,$6} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r57      r11     null:0  a0.0        0x22403500           {ExBSO,A@7,$7} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r61      r12     null:0  a0.0        0x22403500           {ExBSO,A@7,$8} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r65      r13     null:0  a0.0        0x22403500           {ExBSO,A@7,$9} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r69      r14     null:0  a0.0        0x22403500           {ExBSO,A@7,$10} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r73      r15     null:0  a0.0        0x22403500           {ExBSO,A@7,$11} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r77      r16     null:0  a0.0        0x22403500           {ExBSO,A@6,$12} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r81      r17     null:0  a0.0        0x22403500           {ExBSO,A@5,$13} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r85      r5      null:0  a0.0        0x22403500           {ExBSO,A@4,$14} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r89      r18     null:0  a0.0        0x22403500           {ExBSO,A@3,$15} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r93      r19     null:0  a0.0        0x22403500           {ExBSO,A@2,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r97      r20     null:0  a0.0        0x22403500           {ExBSO,A@1,$1} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
// lane == 0 into f0.0; token * stride into r101.
        cmp (8|M0)    (eq)f0.0   null<1>:w     r4.0<1;1,0>:w     0:w              
(W)     mach (1|M0)              r101.0<1>:d   r36.0<0;1,0>:d    r2.1<0;1,0>:d    {Compacted}
// Loop over this subgroup's blocks: b = r36.2 (b += num_groups * 16 per trip, until b >= visible).
L768:
// send: the key block, 128 bytes at pooled + b * 128, as one block read (d32x32t): r5 = dwords 0-7 (column c = 0),
// r6 = 8-15, r7 = 16-23, r8 = 24-31, lane l holding dword l of each.
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r4.0<1>:d     r36.2<0;1,0>:d    7:w               {Compacted}
        sync.allrd                           ($2,$3,$4,$14)                
(W)     send.ugm (1|M0)          r5       r4      null:0  a0.0        0x2240E500           {ExBSO,A@1,$6} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
// Decode: per column dword, each of the four bytes (selected by shifting to bits 20-26: bytes 0-3 by shl 20, shl 12,
// shl 4, shr 4, mask 0x07F00000) is multiplied by 2^120; the byte's sign bit (128, 0x8000, 0x800000, dword sign)
// negates through a predicated mov; a low-7-bits compare against 127 (the byte's NaN pattern) selects a quiet NaN. The
// four floats of column c are the key's x, y, z, w.
// Dot products: for head h and column c, part[h] += dot(key_c, query[h * 4 + c]) as ((x*qx + y*qy) + z*qz) + w*qw
// (a mul, then three mads), the four columns added in order c = 0..3 into part[h] (starting from 0.0). Heads are
// independent chains, so the scheduler interleaves all sixteen products with the decodes of the later columns.
        sync.nop                             null                             {Compacted,$6.dst}
        shl (8|M0)               r9.0<1>:d     r5.0<1;1,0>:d     20:w               {Compacted,$5.src}
        and (8|M0)               r11.0<1>:d    r5.0<1;1,0>:d     127:w               {Compacted,$7.src}
        and (8|M0)    (eq)f1.1   null<1>:d     r5.0<1;1,0>:d     128:w              
        shl (8|M0)               r13.0<1>:d    r5.0<1;1,0>:d     12:w               {Compacted,$9.src}
        and (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     133169152:d               {I@4}
        and (8|M0)               r15.0<1>:d    r5.0<1;1,0>:d     32512:w               {$11.src}
        and (8|M0)    (eq)f0.1   null<1>:d     r5.0<1;1,0>:d     0x8000:uw             
        cmp (8|M0)    (eq)f1.0   null<1>:d     r11.0<1;1,0>:d    127:w               {I@6}
        and (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    133169152:d               {I@5}
        mul (8|M0)               r10.0<1>:f    r9.0<1;1,0>:f     1.329228e+36:f               {Compacted,I@5}
        sync.nop                             null                             {Compacted,$10.src}
        mul (8|M0)               r14.0<1>:f    r13.0<1;1,0>:f    1.329228e+36:f               {Compacted,I@1}
        shl (8|M0)               r9.0<1>:d     r5.0<1;1,0>:d     4:w               {Compacted,F@2}
(~f1.1) mov (8|M0)               r10.0<1>:f    -r10.0<1;1,0>:f                 
        cmp (8|M0)    (eq)f1.1   null<1>:d     r15.0<1;1,0>:d    32512:w               {F@1}
        shr (8|M0)               r16.0<1>:ud   r5.0<1;1,0>:ud    4:w               {$12.src}
(~f0.1) mov (8|M0)               r14.0<1>:f    -r14.0<1;1,0>:f                 
        and (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     133169152:d               {I@3}
(~f1.0) sel (8|M0)               r12.0<1>:f    r10.0<1;1,0>:f    qnan(0x3FFFFF):f               {$8.src}
        and (8|M0)               r10.0<1>:d    r5.0<1;1,0>:d     8323072:d               {F@1}
        and (8|M0)    (eq)f1.0   null<1>:d     r5.0<1;1,0>:d     8388608:d              
        and (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    133169152:d               {I@4}
(~f1.1) sel (8|M0)               r4.0<1>:f     r14.0<1;1,0>:f    qnan(0x3FFFFF):f              
        mul (8|M0)               r11.0<1>:f    r9.0<1;1,0>:f     1.329228e+36:f               {Compacted,I@4}
        cmp (8|M0)    (eq)f0.1   null<1>:d     r10.0<1;1,0>:d    8323072:d               {I@3}
        and (8|M0)               r14.0<1>:d    r5.0<1;1,0>:d     2130706432:d               {F@2}
        cmp (8|M0)    (lt)f1.1   null<1>:d     r5.0<1;1,0>:d     0:w              
        shl (8|M0)               r17.0<1>:d    r6.0<1;1,0>:d     20:w               {Compacted,$13.src}
        mul (8|M0)               r15.0<1>:f    r16.0<1;1,0>:f    1.329228e+36:f               {Compacted,I@5}
(~f1.0) mov (8|M0)               r11.0<1>:f    -r11.0<1;1,0>:f                  {F@2}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r14.0<1;1,0>:d    2130706432:d               {A@1}
        shl (8|M0)               r18.0<1>:d    r6.0<1;1,0>:d     12:w               {Compacted,$15.src}
        and (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    133169152:d               {I@3}
(f1.1)  mov (8|M0)               r15.0<1>:f    -r15.0<1;1,0>:f                 
(~f0.1) sel (8|M0)               r13.0<1>:f    r11.0<1;1,0>:f    qnan(0x3FFFFF):f              
        and (8|M0)               r11.0<1>:d    r6.0<1;1,0>:d     127:w               {Compacted,F@1}
        and (8|M0)    (eq)f0.1   null<1>:d     r6.0<1;1,0>:d     128:w              
        and (8|M0)               r18.0<1>:d    r18.0<1;1,0>:d    133169152:d               {I@4}
        mul (8|M0)               r10.0<1>:f    r17.0<1;1,0>:f    1.329228e+36:f               {Compacted,I@4}
(~f1.0) sel (8|M0)               r9.0<1>:f     r15.0<1;1,0>:f    qnan(0x3FFFFF):f              
        cmp (8|M0)    (eq)f1.1   null<1>:d     r11.0<1;1,0>:d    127:w               {I@3}
        and (8|M0)               r15.0<1>:d    r6.0<1;1,0>:d     32512:w               {F@1}
        and (8|M0)    (eq)f1.0   null<1>:d     r6.0<1;1,0>:d     0x8000:uw             
        shl (8|M0)               r19.0<1>:d    r6.0<1;1,0>:d     4:w               {Compacted,$0.src}
        mul (8|M0)               r14.0<1>:f    r18.0<1;1,0>:f    1.329228e+36:f               {Compacted,I@5}
(~f0.1) mov (8|M0)               r10.0<1>:f    -r10.0<1;1,0>:f                 
        cmp (8|M0)    (eq)f0.1   null<1>:d     r15.0<1;1,0>:d    32512:w               {A@1}
        shr (8|M0)               r20.0<1>:ud   r6.0<1;1,0>:ud    4:w               {$1.src}
        and (8|M0)               r19.0<1>:d    r19.0<1;1,0>:d    133169152:d               {I@3}
(~f1.0) mov (8|M0)               r14.0<1>:f    -r14.0<1;1,0>:f                 
(~f1.1) sel (8|M0)               r16.0<1>:f    r10.0<1;1,0>:f    qnan(0x3FFFFF):f              
        and (8|M0)               r10.0<1>:d    r6.0<1;1,0>:d     8323072:d               {F@1}
        and (8|M0)    (eq)f1.1   null<1>:d     r6.0<1;1,0>:d     8388608:d              
        and (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    133169152:d               {I@4}
        mul (8|M0)               r11.0<1>:f    r19.0<1;1,0>:f    1.329228e+36:f               {Compacted,I@4}
(~f0.1) sel (8|M0)               r17.0<1>:f    r14.0<1;1,0>:f    qnan(0x3FFFFF):f              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r10.0<1;1,0>:d    8323072:d               {I@3}
        and (8|M0)               r14.0<1>:d    r6.0<1;1,0>:d     2130706432:d               {F@1}
        cmp (8|M0)    (lt)f0.1   null<1>:d     r6.0<1;1,0>:d     0:w              
        shl (8|M0)               r21.0<1>:d    r7.0<1;1,0>:d     20:w               {Compacted}
        mul (8|M0)               r15.0<1>:f    r20.0<1;1,0>:f    1.329228e+36:f               {Compacted,I@5}
(~f1.1) mov (8|M0)               r11.0<1>:f    -r11.0<1;1,0>:f                 
        cmp (8|M0)    (eq)f1.1   null<1>:d     r14.0<1;1,0>:d    2130706432:d               {A@1}
        shl (8|M0)               r22.0<1>:d    r7.0<1;1,0>:d     12:w               {Compacted}
        and (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    133169152:d               {I@3}
(f0.1)  mov (8|M0)               r15.0<1>:f    -r15.0<1;1,0>:f                 
(~f1.0) sel (8|M0)               r18.0<1>:f    r11.0<1;1,0>:f    qnan(0x3FFFFF):f              
        and (8|M0)               r11.0<1>:d    r7.0<1;1,0>:d     127:w               {Compacted,F@1}
        and (8|M0)    (eq)f1.0   null<1>:d     r7.0<1;1,0>:d     128:w              
        and (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    133169152:d               {I@4}
        mul (8|M0)               r10.0<1>:f    r21.0<1;1,0>:f    1.329228e+36:f               {Compacted,I@4}
(~f1.1) sel (8|M0)               r19.0<1>:f    r15.0<1;1,0>:f    qnan(0x3FFFFF):f              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r11.0<1;1,0>:d    127:w               {I@3}
        and (8|M0)               r15.0<1>:d    r7.0<1;1,0>:d     32512:w               {F@1}
        and (8|M0)    (eq)f1.1   null<1>:d     r7.0<1;1,0>:d     0x8000:uw             
        shl (8|M0)               r23.0<1>:d    r7.0<1;1,0>:d     4:w               {Compacted}
        mul (8|M0)               r14.0<1>:f    r22.0<1;1,0>:f    1.329228e+36:f               {Compacted,I@5}
(~f1.0) mov (8|M0)               r10.0<1>:f    -r10.0<1;1,0>:f                 
        cmp (8|M0)    (eq)f1.0   null<1>:d     r15.0<1;1,0>:d    32512:w               {A@1}
        shr (8|M0)               r24.0<1>:ud   r7.0<1;1,0>:ud    4:w              
        and (8|M0)               r23.0<1>:d    r23.0<1;1,0>:d    133169152:d               {I@3}
(~f1.1) mov (8|M0)               r14.0<1>:f    -r14.0<1;1,0>:f                 
(~f0.1) sel (8|M0)               r20.0<1>:f    r10.0<1;1,0>:f    qnan(0x3FFFFF):f              
        and (8|M0)               r10.0<1>:d    r7.0<1;1,0>:d     8323072:d               {F@1}
        and (8|M0)    (eq)f0.1   null<1>:d     r7.0<1;1,0>:d     8388608:d              
        and (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    133169152:d               {I@4}
        mul (8|M0)               r11.0<1>:f    r23.0<1;1,0>:f    1.329228e+36:f               {Compacted,I@4}
(~f1.0) sel (8|M0)               r21.0<1>:f    r14.0<1;1,0>:f    qnan(0x3FFFFF):f              
        cmp (8|M0)    (eq)f1.1   null<1>:d     r10.0<1;1,0>:d    8323072:d               {I@3}
        and (8|M0)               r14.0<1>:d    r7.0<1;1,0>:d     2130706432:d               {F@1}
        cmp (8|M0)    (lt)f1.0   null<1>:d     r7.0<1;1,0>:d     0:w              
        shl (8|M0)               r25.0<1>:d    r8.0<1;1,0>:d     20:w               {Compacted}
        mul (8|M0)               r15.0<1>:f    r24.0<1;1,0>:f    1.329228e+36:f               {Compacted,I@5}
(~f0.1) mov (8|M0)               r11.0<1>:f    -r11.0<1;1,0>:f                 
        cmp (8|M0)    (eq)f0.1   null<1>:d     r14.0<1;1,0>:d    2130706432:d               {A@1}
        shl (8|M0)               r26.0<1>:d    r8.0<1;1,0>:d     12:w               {Compacted}
        and (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    133169152:d               {I@3}
(f1.0)  mov (8|M0)               r15.0<1>:f    -r15.0<1;1,0>:f                 
(~f1.1) sel (8|M0)               r22.0<1>:f    r11.0<1;1,0>:f    qnan(0x3FFFFF):f              
        and (8|M0)               r11.0<1>:d    r8.0<1;1,0>:d     127:w               {Compacted,F@1}
        and (8|M0)    (eq)f1.1   null<1>:d     r8.0<1;1,0>:d     128:w              
        and (8|M0)               r26.0<1>:d    r26.0<1;1,0>:d    133169152:d               {I@4}
        mul (8|M0)               r10.0<1>:f    r25.0<1;1,0>:f    1.329228e+36:f               {Compacted,I@4}
(~f0.1) sel (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    qnan(0x3FFFFF):f              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r11.0<1;1,0>:d    127:w               {I@3}
        and (8|M0)               r15.0<1>:d    r8.0<1;1,0>:d     32512:w               {F@1}
        and (8|M0)    (eq)f0.1   null<1>:d     r8.0<1;1,0>:d     0x8000:uw             
        shl (8|M0)               r27.0<1>:d    r8.0<1;1,0>:d     4:w               {Compacted}
        mul (8|M0)               r14.0<1>:f    r26.0<1;1,0>:f    1.329228e+36:f               {Compacted,I@5}
(~f1.1) mov (8|M0)               r10.0<1>:f    -r10.0<1;1,0>:f                 
        cmp (8|M0)    (eq)f1.1   null<1>:d     r15.0<1;1,0>:d    32512:w               {A@1}
        shr (8|M0)               r28.0<1>:ud   r8.0<1;1,0>:ud    4:w              
        and (8|M0)               r27.0<1>:d    r27.0<1;1,0>:d    133169152:d               {I@3}
(~f0.1) mov (8|M0)               r14.0<1>:f    -r14.0<1;1,0>:f                 
(~f1.0) sel (8|M0)               r24.0<1>:f    r10.0<1;1,0>:f    qnan(0x3FFFFF):f              
        and (8|M0)    (eq)f1.0   null<1>:d     r8.0<1;1,0>:d     8388608:d               {F@1}
        mul (8|M0)               acc1.0<1>:f   r9.0<1;1,0>:f     r40.0<1;1,0>:f   {Compacted,$2.dst}
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     r72.0<1;1,0>:f   {Compacted,$10.dst}
        and (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    133169152:d               {I@3}
        mul (8|M0)               r11.0<1>:f    r27.0<1;1,0>:f    1.329228e+36:f               {Compacted,I@3}
(~f1.1) sel (8|M0)               acc2.0<1>:f   r14.0<1;1,0>:f    qnan(0x3FFFFF):f              
        and (8|M0)               r10.0<1>:d    r8.0<1;1,0>:d     8323072:d              
        and (8|M0)               r14.0<1>:d    r8.0<1;1,0>:d     2130706432:d               {F@1}
        cmp (8|M0)    (lt)f1.1   null<1>:d     r8.0<1;1,0>:d     0:w              
        mul (8|M0)               r32.0<1>:f    r9.0<1;1,0>:f     r56.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r13.0<1;0>:f      r39.0<1>:f      
        mul (8|M0)               r15.0<1>:f    r28.0<1;1,0>:f    1.329228e+36:f               {Compacted,I@4}
(~f1.0) mov (8|M0)               r11.0<1>:f    -r11.0<1;1,0>:f                 
        cmp (8|M0)    (eq)f0.1   null<1>:d     r10.0<1;1,0>:d    8323072:d               {I@3}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r13.0<1;0>:f      r71.0<1>:f      
        cmp (8|M0)    (eq)f1.0   null<1>:d     r14.0<1;1,0>:d    2130706432:d               {A@2}
        mad (8|M0)               r28.0<1>:f    r32.0<1;0>:f      r13.0<1;0>:f      r55.0<1>:f       {Compacted}
(f1.1)  mov (8|M0)               r15.0<1>:f    -r15.0<1;1,0>:f                 
        mad (8|M0)               r10.0<1>:f    acc1.0<1;0>:f     r4.0<1;0>:f       r38.0<1>:f       {I@2}
        mad (8|M0)               r14.0<1>:f    acc3.0<1;0>:f     r4.0<1;0>:f       r70.0<1>:f       {I@1}
(~f0.1) sel (8|M0)               acc1.0<1>:f   r11.0<1;1,0>:f    qnan(0x3FFFFF):f              
        mad (8|M0)               r33.0<1>:f    r28.0<1;0>:f      r4.0<1;0>:f       r54.0<1>:f       {Compacted,F@5}
(~f1.0) sel (8|M0)               acc3.0<1>:f   r15.0<1;1,0>:f    qnan(0x3FFFFF):f               {F@5}
        mad (8|M0)               r11.0<1>:f    r10.0<1;0>:f      r12.0<1;0>:f      r37.0<1>:f       {Compacted,F@5}
        mad (8|M0)               r15.0<1>:f    r14.0<1;0>:f      r12.0<1;0>:f      r69.0<1>:f       {Compacted,F@5}
        mul (8|M0)               r10.0<1>:f    r9.0<1;1,0>:f     r88.0<1;1,0>:f   {Compacted,$14.dst}
        mul (8|M0)               r14.0<1>:f    r19.0<1;1,0>:f    r60.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               r5.0<1>:f     r33.0<1;0>:f      r12.0<1;0>:f      r53.0<1>:f       {Compacted,F@6}
        add (8|M0)               r31.0<1>:f    r11.0<1;1,0>:f    0.0:f               {Compacted,F@5}
        add (8|M0)               r29.0<1>:f    r15.0<1;1,0>:f    0.0:f               {Compacted,F@5}
        mul (8|M0)               r33.0<1>:f    r19.0<1;1,0>:f    r44.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               r11.0<1>:f    r10.0<1;0>:f      r13.0<1;0>:f      r87.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r15.0<1>:f    r14.0<1;0>:f      r18.0<1;0>:f      r59.0<1>:f       {Compacted,F@6}
        add (8|M0)               r6.0<1>:f     r5.0<1;1,0>:f     0.0:f               {Compacted,F@6}
        mad (8|M0)               r30.0<1>:f    r11.0<1;0>:f      r4.0<1;0>:f       r86.0<1>:f       {Compacted,F@3}
        mad (8|M0)               r5.0<1>:f     r33.0<1;0>:f      r18.0<1;0>:f      r43.0<1>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     r15.0<1;0>:f      r17.0<1;0>:f      r58.0<1>:f       {Compacted,F@4}
        mul (8|M0)               r11.0<1>:f    r19.0<1;1,0>:f    r76.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               r32.0<1>:f    r30.0<1;0>:f      r12.0<1;0>:f      r85.0<1>:f       {Compacted,F@4}
        mad (8|M0)               r34.0<1>:f    r5.0<1;0>:f       r17.0<1;0>:f      r42.0<1>:f       {Compacted,F@4}
        mad (8|M0)               r10.0<1>:f    r9.0<1;0>:f       r16.0<1;0>:f      r57.0<1>:f       {Compacted,F@4}
        mul (8|M0)               r9.0<1>:f     acc0.0<1;1,0>:f   r48.0<1;1,0>:f   {Compacted,$4.dst}
        mad (8|M0)               r12.0<1>:f    r11.0<1;0>:f      r18.0<1;0>:f      r75.0<1>:f       {Compacted,F@5}
        add (8|M0)               r28.0<1>:f    r32.0<1;1,0>:f    0.0:f               {Compacted,F@5}
        mad (8|M0)               r7.0<1>:f     r34.0<1;0>:f      r16.0<1;0>:f      r41.0<1>:f       {Compacted,F@5}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,F@5}
        mul (8|M0)               r32.0<1>:f    r19.0<1;1,0>:f    r92.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               r6.0<1>:f     r9.0<1;0>:f       r22.0<1;0>:f      r47.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r13.0<1>:f    r12.0<1;0>:f      r17.0<1;0>:f      r74.0<1>:f       {Compacted,F@6}
        add (8|M0)               r8.0<1>:f     r31.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,F@5}
        mad (8|M0)               r10.0<1>:f    r6.0<1;0>:f       r21.0<1;0>:f      r46.0<1>:f       {Compacted,F@3}
        mad (8|M0)               r7.0<1>:f     r32.0<1;0>:f      r18.0<1;0>:f      r91.0<1>:f       {Compacted}
        mad (8|M0)               r30.0<1>:f    r13.0<1;0>:f      r16.0<1;0>:f      r73.0<1>:f       {Compacted,F@4}
        mad (8|M0)               r11.0<1>:f    r10.0<1;0>:f      r20.0<1;0>:f      r45.0<1>:f       {Compacted,F@3}
        mad (8|M0)               r31.0<1>:f    r7.0<1;0>:f       r17.0<1;0>:f      r90.0<1>:f       {Compacted,F@3}
        mul (8|M0)               r13.0<1>:f    acc0.0<1;1,0>:f   r64.0<1;1,0>:f   {Compacted,$8.dst}
        mul (8|M0)               r10.0<1>:f    acc0.0<1;1,0>:f   r96.0<1;1,0>:f   {Compacted,$0.dst}
        add (8|M0)               r5.0<1>:f     r29.0<1;1,0>:f    r30.0<1;1,0>:f   {Compacted,F@5}
        add (8|M0)               r12.0<1>:f    r8.0<1;1,0>:f     r11.0<1;1,0>:f   {Compacted,F@5}
        mad (8|M0)               r14.0<1>:f    r31.0<1;0>:f      r16.0<1;0>:f      r89.0<1>:f       {Compacted,F@5}
        mad (8|M0)               r29.0<1>:f    r13.0<1;0>:f      r22.0<1;0>:f      r63.0<1>:f       {Compacted,F@5}
        mad (8|M0)               r8.0<1>:f     r10.0<1;0>:f      r22.0<1;0>:f      r95.0<1>:f       {Compacted,F@5}
        mul (8|M0)               r16.0<1>:f    acc0.0<1;1,0>:f   r80.0<1;1,0>:f   {Compacted,$12.dst}
        add (8|M0)               r15.0<1>:f    r28.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted,F@4}
        mad (8|M0)               acc0.0<1>:f   r29.0<1;0>:f      r21.0<1;0>:f      r62.0<1>:f       {Compacted,F@4}
        mad (8|M0)               r11.0<1>:f    r8.0<1;0>:f       r21.0<1;0>:f      r94.0<1>:f       {Compacted,F@4}
        mad (8|M0)               r14.0<1>:f    r16.0<1;0>:f      r22.0<1;0>:f      r79.0<1>:f       {Compacted,F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r61.0<1>:f      
        mad (8|M0)               r13.0<1>:f    r11.0<1;0>:f      r20.0<1;0>:f      r93.0<1>:f       {Compacted,F@3}
        mad (8|M0)               r17.0<1>:f    r14.0<1;0>:f      r21.0<1;0>:f      r78.0<1>:f       {Compacted,F@3}
        mul (8|M0)               r19.0<1>:f    acc3.0<1;1,0>:f   r52.0<1;1,0>:f   {Compacted,$5.dst}
        mul (8|M0)               r14.0<1>:f    acc3.0<1;1,0>:f   r68.0<1;1,0>:f   {Compacted,$9.dst}
        mul (8|M0)               r10.0<1>:f    acc3.0<1;1,0>:f   r84.0<1;1,0>:f   {Compacted,$13.dst}
        add (8|M0)               r7.0<1>:f     r4.0<1;1,0>:f     acc0.0<1;1,0>:f 
        add (8|M0)               r28.0<1>:f    r15.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,F@6}
        mad (8|M0)               acc0.0<1>:f   r17.0<1;0>:f      r20.0<1;0>:f      r77.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r4.0<1>:f     r19.0<1;0>:f      acc1.0<1;0>:f     r51.0<1>:f       {Compacted,F@6}
        mul (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r100.0<1;1,0>:f  {Compacted,$1.dst}
        mad (8|M0)               r17.0<1>:f    r14.0<1;0>:f      acc1.0<1;0>:f     r67.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r8.0<1>:f     r10.0<1;0>:f      acc1.0<1;0>:f     r83.0<1>:f       {Compacted,F@7}
        add (8|M0)               r6.0<1>:f     r5.0<1;1,0>:f     acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r4.0<1;0>:f       acc2.0<1;0>:f     r50.0<1>:f       {Compacted,F@5}
        mad (8|M0)               acc1.0<1>:f   acc3.0<1;0>:f     acc1.0<1;0>:f     r99.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   r17.0<1;0>:f      acc2.0<1;0>:f     r66.0<1>:f       {Compacted,F@5}
        mad (8|M0)               r11.0<1>:f    r8.0<1;0>:f       acc2.0<1;0>:f     r82.0<1>:f       {Compacted,F@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:f      r49.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc2.0<1;0>:f     r98.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r24.0<1;0>:f      r65.0<1>:f      
// The dot-product chains end here; the last adds of the four heads' chains (part[0..3] in r20, r8, r12, r7).
(W)     mov (8|M0)               r20.0<1>:ud   0x0:ud                             
(W)     mov (8|M0)               r8.0<1>:ud    0x0:ud                              {F@4}
        mad (8|M0)               acc3.0<1>:f   r11.0<1;0>:f      r24.0<1;0>:f      r81.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r24.0<1;0>:f      r97.0<1>:f      
        add (8|M0)               r20.0<1>:f    r12.0<1;1,0>:f    acc0.0<1;1,0>:f  {I@2}
        add (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     acc2.0<1;1,0>:f  {I@1}
(W)     mov (8|M0)               r12.0<1>:ud   0x0:ud                              {F@2}
// Subgroup sum of each head's part (sub_group_reduce_add over the 8 lanes): the upper four lanes are copied down,
// added to the lower four (SIMD4: lane l + (l + 4)), then the scalar adds (l + (l + 2)) and (l + (l + 1)). Head sums:
// h0 r20 -> r36.4, h1 r8 -> r36.5, h2 r12 -> r36.6, h3 r7 -> r36.7.
(W)     mov (4|M0)               r14.0<1>:ud   r20.4<1;1,0>:ud                 
(W)     mov (8|M0)               r7.0<1>:ud    0x0:ud                              {F@1}
(W)     mov (4|M0)               r10.0<1>:ud   r8.4<1;1,0>:ud                  
        add (8|M0)               r12.0<1>:f    r6.0<1;1,0>:f     acc3.0<1;1,0>:f  {I@4}
        add (8|M0)               r7.0<1>:f     r28.0<1;1,0>:f    acc1.0<1;1,0>:f  {I@2}
(W)     add (4|M0)               r5.0<1>:f     r20.0<1;1,0>:f    r14.0<1;1,0>:f  
(W)     add (4|M0)               r11.0<1>:f    r8.0<1;1,0>:f     r10.0<1;1,0>:f   {I@1}
(W)     mov (4|M0)               r14.0<1>:ud   r12.4<1;1,0>:ud                  {A@2}
(W)     mov (4|M0)               r8.0<1>:ud    r7.4<1;1,0>:ud                   {F@1}
(W)     add (1|M0)               r3.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f   
(W)     add (1|M0)               r3.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r4.0<1>:f     r11.0<0;1,0>:f    r11.2<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r4.1<1>:f     r11.1<0;1,0>:f    r11.3<0;1,0>:f  
(W)     add (4|M0)               r9.0<1>:f     r7.0<1;1,0>:f     r8.0<1;1,0>:f    {I@1}
(W)     add (4|M0)               r5.0<1>:f     r12.0<1;1,0>:f    r14.0<1;1,0>:f  
(W)     add (1|M0)               r36.4<1>:f    r3.1<0;1,0>:f     r3.2<0;1,0>:f    {F@5}
(W)     add (1|M0)               r36.5<1>:f    r4.0<0;1,0>:f     r4.1<0;1,0>:f    {F@4}
(W)     add (1|M0)               r3.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@3}
(W)     add (1|M0)               r3.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r4.0<1>:f     r9.0<0;1,0>:f     r9.2<0;1,0>:f    {Compacted}
(W)     add (1|M0)               r4.1<1>:f     r9.1<0;1,0>:f     r9.3<0;1,0>:f   
(W)     add (1|M0)               r36.6<1>:f    r3.1<0;1,0>:f     r3.2<0;1,0>:f    {F@3}
(W)     add (1|M0)               r36.7<1>:f    r4.0<0;1,0>:f     r4.1<0;1,0>:f    {F@2}
// Only lane 0 stores: skip the store otherwise (L3944).
(~f0.0) goto (8|M0)                          L3944                  L3944                
L3784:
// score = (((0.0 + max(h0, 0)) + max(h1, 0)) + max(h2, 0)) + max(h3, 0): sel ge picks the larger of each head's sum
// and 0.0, so a NaN head sum counts as 0.
(W)     sel (1|M0)    (ge)f0.0   r3.1<1>:f     r36.4<0;1,0>:f    0.0:f              
(W)     sel (1|M0)    (ge)f0.0   r4.1<1>:f     r36.5<0;1,0>:f    0.0:f              
(W)     add (1|M0)               r4.0<1>:f     r3.1<0;1,0>:f     0.0:f               {Compacted,F@2}
(W)     sel (1|M0)    (ge)f0.0   r5.1<1>:f     r36.6<0;1,0>:f    0.0:f              
(W)     add (1|M0)               r5.0<1>:f     r4.0<0;1,0>:f     r4.1<0;1,0>:f    {Compacted,F@2}
(W)     sel (1|M0)    (ge)f0.0   r6.1<1>:f     r36.7<0;1,0>:f    0.0:f              
// Address of scores[token * stride + b]: (token * stride + b) * 4 bytes, surface offset r2.7 in a0.0.
(W)     add (1|M0)               r7.1<1>:d     r101.0<0;1,0>:d   r36.2<0;1,0>:d  
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f     r5.1<0;1,0>:f    {Compacted,F@2}
(W)     shl (1|M0)               r8.0<1>:ud    r7.1<0;1,0>:d     2:w               {I@2}
(W)     add (1|M0)               r7.0<1>:f     r6.0<0;1,0>:f     r6.1<0;1,0>:f    {Compacted,F@1}
// send: scores[token * stride + b] = score (one dword, lane 0).
(W)     send.ugm (1|M0)          null     r8      r7:1    a0.0        0x22008504           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
// Reconverge; b += num_groups * 16; loop while b < visible.
L3944:
        join (8|M0)                          L4008                                
L3960:
(W)     add (1|M0)               r36.2<1>:d    r36.3<0;1,0>:d    r36.2<0;1,0>:d  
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r36.2<0;1,0>:ud   r36.1<0;1,0>:ud  {I@1}
(f0.1)  goto.b (8|M0)                        L4008                  L768                
// End of the loop and of the work: reconverge, then end the thread.
L4008:
        join (8|M0)                          L4024                                
L4024:
(W)     mov (8|M0)               r127.0<1>:f   r35.0<1;1,0>:f                   {Compacted}
// send: end of thread (EOT).
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
// Padding after the end of the kernel (illegal instructions, a hash of the binary): never executed.
L4048:
(W)     mov (16|M0)              null<1>:ud    0xA8A5E083:ud                             
(W)     mov (16|M0)              null<1>:ud    0x6E591E5E:ud                             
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
