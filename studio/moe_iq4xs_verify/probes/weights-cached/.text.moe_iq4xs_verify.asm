// Each selected expert has one eight-entry tile. Four SIMD8 subgroups share
// the pair table and each computes eight channels of both gate and up.
// Offsets in r5.6 and r5.7 address up and gate in their weight arenas.
LLean:
(W)     mov (8|M0)               r96.0<1>:ud  0x0:ud
(W)     and (1|M0)               r96.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     add (1|M0)               r96.2<1>:ud  r96.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r5       r96    null:0  0x0            0x022843FD           {A@1,$2} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r2.0<1>:ud    r0.0<1;1,0>:ud
        sync.nop                             null                             {Compacted,$2.dst}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
// Z indexes the eight routes per token. Skip the eight intervening weights.
// Only the first route in an expert's list owns its gate and up tile.
(W)     and (1|M0) r4.0<1>:ud r2.7<0;1,0>:ud 0xfffffff8:ud {A@1}
(W)     mov (1|M0) a0.0<1>:ud r6.2<0;1,0>:d
(W)     add (1|M0) r4.0<1>:ud r4.0<0;1,0>:ud r2.7<0;1,0>:ud {I@2}
(W)     shl (1|M0) r7.0<1>:ud r4.0<0;1,0>:ud 2:w {I@1}
(W)     send.ugm (1|M0) r3 r7 null:0 a0.0 0x22108500 {ExBSO,A@1,$4}
(W)     mov (1|M0) a0.1<1>:ud r6.7<0;1,0>:ud
(W)     mul (1|M0) r4.0<1>:ud r3.0<0;1,0>:ud r6.12<0;1,0>:uw {$4.dst}
(W)     shl (1|M0) r7.0<1>:ud r4.0<0;1,0>:ud 2:w {I@1}
(W)     send.ugm (1|M0) r96 r7 null:0 a0.1 0x22108500 {ExBSO,A@1,$5}
(W)     cmp (8|M0) (eq)f0.0 null<1>:ud r96.0<0;1,0>:ud r2.7<0;1,0>:ud {$5.dst}
(~f0.0) goto (8|M0)                          Lskip                  Lskip
// r8 holds the exact FP16 IQ4_XS codebook in nibble order. Each SIMD8 subgroup
// fills four consecutive 16-word rows. The high nibble selects the row, and
// lanes 0..7 supply low nibbles 0..7 and 8..15 in two consecutive registers.
(W)     mov (1|M0) r8.0<1>:ud 0xd680d7f0:ud
(W)     mov (1|M0) r8.1<1>:ud 0xd410d530:ud
(W)     mov (1|M0) r8.2<1>:ud 0xd060d220:ud
(W)     mov (1|M0) r8.3<1>:ud 0xc900cd80:ud
(W)     mov (1|M0) r8.4<1>:ud 0x4a803c00:ud
(W)     mov (1|M0) r8.5<1>:ud 0x50c04e40:ud
(W)     mov (1|M0) r8.6<1>:ud 0x545052a0:ud
(W)     mov (1|M0) r8.7<1>:ud 0x57105590:ud
(W)     shl (1|M0) r9.0<1>:ud r2.8<0;1,0>:ub 3:w
(W)     shl (1|M0) r10.0<1>:ud r2.8<0;1,0>:ub 8:w
(W)     add (1|M0) a0.0<1>:uw r9.0<0;1,0>:uw 256:uw {I@2}
        sync.nop null {A@1}
(W)     mov (4|M0) r11.0<1>:uw r[a0.0]<1;1,0>:uw {A@1}
        mov (8|M0) r12.0<1>:ud r8.0<1;1,0>:uw
        mov (8|M0) r13.0<1>:ud r8.8<1;1,0>:uw
(W)     shl (1|M0) r14.0<1>:ud r11.0<0;1,0>:uw 16:w {I@3}
(W)     add (1|M0) r48.0<1>:ud r10.0<0;1,0>:ud 0:w
        or (8|M0) r16.0<1>:ud r12.0<1;1,0>:ud r14.0<0;1,0>:ud {I@2}
        or (8|M0) r17.0<1>:ud r13.0<1;1,0>:ud r14.0<0;1,0>:ud {I@3}
(W)     send.slm (1|M0) null r48 r16:2 0x0 0x0200D504 {A@1,$0}
(W)     shl (1|M0) r14.0<1>:ud r11.1<0;1,0>:uw 16:w
(W)     add (1|M0) r49.0<1>:ud r10.0<0;1,0>:ud 64:w
        or (8|M0) r18.0<1>:ud r12.0<1;1,0>:ud r14.0<0;1,0>:ud {I@2}
        or (8|M0) r19.0<1>:ud r13.0<1;1,0>:ud r14.0<0;1,0>:ud {I@3}
(W)     send.slm (1|M0) null r49 r18:2 0x0 0x0200D504 {A@1,$1}
(W)     shl (1|M0) r14.0<1>:ud r11.2<0;1,0>:uw 16:w
(W)     add (1|M0) r50.0<1>:ud r10.0<0;1,0>:ud 128:w
        or (8|M0) r20.0<1>:ud r12.0<1;1,0>:ud r14.0<0;1,0>:ud {I@2}
        or (8|M0) r21.0<1>:ud r13.0<1;1,0>:ud r14.0<0;1,0>:ud {I@3}
(W)     send.slm (1|M0) null r50 r20:2 0x0 0x0200D504 {A@1,$2}
(W)     shl (1|M0) r14.0<1>:ud r11.3<0;1,0>:uw 16:w
(W)     add (1|M0) r51.0<1>:ud r10.0<0;1,0>:ud 192:w
        or (8|M0) r22.0<1>:ud r12.0<1;1,0>:ud r14.0<0;1,0>:ud {I@2}
        or (8|M0) r23.0<1>:ud r13.0<1;1,0>:ud r14.0<0;1,0>:ud {I@3}
(W)     send.slm (1|M0) null r51 r22:2 0x0 0x0200D504 {A@1,$3}
        sync.allrd ($0,$1,$2,$3)
(W)     send.slm (1|M0)          r88      r2      null:0  0x0            0x0210001F           {$9} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r87.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r87.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r88.0<1;1,0>:ud                  {$9.dst}
(W)     send.gtwy (1|M0)         null     r87     null:0  0x0            0x02000004           {A@2,$10} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     shr (1|M0) r1.1<1>:ud r5.4<0;1,0>:ud 5:w
(W)     shl (1|M0) r96.0<1>:ud r2.6<0;1,0>:ud 5:w
(W)     shl (1|M0) r6.2<1>:ud r2.8<0;1,0>:ub 3:w
(W)     add (1|M0) r6.7<1>:ud r96.0<0;1,0>:ud r6.2<0;1,0>:ud {I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r96.0<1>:d   r3.0<0;1,0>:d     2:w               {Compacted}
(W)     mov (1|M0)               r71.0<1>:ud   r96.0<0;1,0>:d                  {I@1}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r96     r71     null:0  a0.0        0x22108500           {ExBSO,$13} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
        mov (8|M0) r23.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r24.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r25.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r26.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r27.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r28.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r29.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r30.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r31.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r32.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r33.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r34.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r35.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r36.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r37.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r38.0<1>:f 0.0:f {Compacted}
(W)     mov (1|M0) r96.1<1>:ud r96.0<0;1,0>:ud {$13.dst}
(W)     mov (1|M0) r96.7<1>:ud 15:ud
// Keep the padded entry origin after the input address replaces the starts binding.
(W)     mov (1|M0)               r5.0<1>:ud    r96.1<0;1,0>:ud                 {I@2}
(W)     shr (1|M0)               r96.0<1>:ud  r5.4<0;1,0>:ud    1:w
(W)     mul (1|M0)               acc0.0<1>:d   r96.1<0;1,0>:d   r96.0<0;1,0>:uw {Compacted,I@1}
(W)     mach (1|M0)              r96.0<1>:d   r96.1<0;1,0>:d   r96.0<0;1,0>:d  {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted}
(W)     mov (1|M0)               r71.0<1>:d    r96.0<0;1,0>:d                  {I@2}
(W)     shr (1|M0)               r96.0<1>:ud  r5.4<0;1,0>:ud    8:w
(W)     mul (1|M0)               r96.1<1>:d   r96.0<0;1,0>:d   1088:w               {Compacted,I@1}
(W)     mach (1|M0)              r96.0<1>:d   r3.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted}
        sync.nop null {A@1}
(W)     add (1|M0)               r96.0<1>:d   r96.0<0;1,0>:d r6.7<0;1,0>:d {Compacted,A@1}
(W)     shr (1|M0)               r96.0<1>:ud  r96.0<0;1,0>:ud  3:w               {I@1}
(W)     and (1|M0) r73.0<1>:ud r96.0<0;1,0>:ud 3:ud {I@1}
(W)     and (1|M0) r96.0<1>:ud r96.0<0;1,0>:ud 0xfffffffc:ud
(W)     mul (1|M0)               acc0.0<1>:d   r96.0<0;1,0>:d   r96.2<0;1,0>:uw {Compacted,I@1}
(W)     mach (1|M0)              r72.0<1>:d    r96.0<0;1,0>:d   r96.1<0;1,0>:d  {Compacted}
(W)     mul (1|M0) r75.0<1>:ud r73.0<0;1,0>:ud 64:uw
(W)     mul (1|M0) r76.0<1>:ud r73.0<0;1,0>:ud 192:uw
(W)     add (1|M0) r72.0<1>:ud r72.0<0;1,0>:ud r75.0<0;1,0>:ud {I@2}
(W)     mov (1|M0)               r1.2<1>:ud    r71.0<0;1,0>:ud                  {A@2}
(W)     mov (1|M0)               r1.3<1>:ud    r72.0<0;1,0>:ud {I@2}
(W)     mov (1|M0) r1.4<1>:ud r76.0<0;1,0>:ud
(W)     mov (1|M0)               r96.0<1>:d   0:w
        sync.nop null {A@1}
(W)     sync.allwr null
(W)     sync.allrd null
// r0.0 steps through 32 input channels at a time. r1.1 is the loop limit.
(W)     mov (8|M0) r0.0<1>:ud r96.0<1;1,0>:ud
(W)     mov (1|M0) r0.1<1>:ud 0x0F000F00:ud {I@1}
(W)     mov (1|M0) r0.3<1>:ud 0x00F000F0:ud
(W)     shl (1|M0) r6.4<1>:ud r1.2<0;1,0>:ud 2:w
(W)     mov (1|M0) a0.0<1>:ud r6.0<0;1,0>:ud {A@1}
(W)     mov (1|M0) a0.1<1>:ud r6.1<0;1,0>:ud {A@1}
(W)     mov (1|M0) a0.2<1>:ud r6.3<0;1,0>:ud {A@1}
// Each 4352-byte K block starts with four 64-byte headers. Group h reads
// its panel at header + 256 + 192*h + 1024*pair. Read 64 channels into
// r48..63. Each pair uses the same header in r7..10 for four iterations.
(W)     shr (1|M0) r64.0<1>:ud r0.0<0;1,0>:ud 3:w {A@1}
(W)     and (1|M0) r65.0<1>:ud r0.0<0;1,0>:ud 7:w
(W)     mul (1|M0) r64.0<1>:ud r64.0<0;1,0>:ud 4352:w {I@2}
(W)     shl (1|M0) r66.0<1>:ud r65.0<0;1,0>:ud 9:w {I@2}
// Probe (wrong values): every block reads the group's first block, so the weights come from the cache.
(W)     add3 (1|M0) r67.0<1>:d r5.7<0;0>:d r1.3<0;0>:d 0:w {I@2}
(W)     add3 (1|M0) r68.0<1>:d r5.6<0;0>:d r1.3<0;0>:d 0:w
(W)     send.ugm (1|M0) r7 r67 null:0 a0.1 0x2220D500 {ExBSO,A@2,$8}
(W)     send.ugm (1|M0) r9 r68 null:0 a0.2 0x2220D500 {ExBSO,A@1,$9}
(W)     add (1|M0) r66.0<1>:ud r66.0<0;1,0>:ud r1.4<0;1,0>:ud {I@3}
(W)     add3 (1|M0) r69.0<1>:d r67.0<0;0>:d r66.0<0;0>:d 256:w {I@1}
(W)     add3 (1|M0) r70.0<1>:d r68.0<0;0>:d r66.0<0;0>:d 256:w {I@2}
(W)     send.ugm (1|M0) r48 r69 null:0 a0.1 0x2284F500 {ExBSO,A@2,$10}
(W)     send.ugm (1|M0) r56 r70 null:0 a0.2 0x2284F500 {ExBSO,A@1,$11}
Lpair:
// r23..30 and r31..38 retain the gate and up sums in prefill K order.
(W)     mov (1|M0) r14.0<1>:ud r6.4<0;1,0>:ud {I@1}
(W)     add (1|M0) r15.0<1>:ud r14.0<0;1,0>:ud 256:uw {I@1}
(W)     send.ugm (1|M0) r119 r14 null:0 a0.0 0x2280F500 {ExBSO,A@2,$12}
(W)     send.ugm (1|M0) r111 r15 null:0 a0.0 0x2280F500 {ExBSO,A@1,$13}
(W)     and (1|M0) r84.0<1>:ud r0.0<0;1,0>:ud 7:w
        sync.nop null {I@1}
// The first header GRF holds d[8] and scales_h[8], the second scales_l[8].
// Combine two high and four low bits per panel before subtracting 32.
(W)     shl (1|M0) r0.5<1>:ud r84.0<0;1,0>:ud 2:w
(W)     shl (1|M0) r0.6<1>:ud r84.0<0;1,0>:ud 1:w
        sync.nop null {A@1}
        sync.allwr ($8,$9,$10,$11)
// The first panel reads indices and scales in place. Copy the second panel
// before issuing the next pair of weight loads into these same registers.
        sync.nop null {A@1}
        mov (8|M0) r83.0<1>:ud r7.8<1;1,0>:uw
        mov (8|M0) r84.0<1>:ud r9.8<1;1,0>:uw
        shr (8|M0) r85.0<1>:ud r8.0<1;1,0>:ud r0.5<0;1,0>:ud
        shr (8|M0) r86.0<1>:ud r10.0<1;1,0>:ud r0.5<0;1,0>:ud
        shr (8|M0) r83.0<1>:ud r83.0<1;1,0>:ud r0.6<0;1,0>:ud {I@4}
        shr (8|M0) r84.0<1>:ud r84.0<1;1,0>:ud r0.6<0;1,0>:ud {I@4}
        mov (8|M0) r87.0<1>:f r7.0<1;1,0>:hf
        mov (8|M0) r88.0<1>:f r9.0<1;1,0>:hf
        shl (8|M0) r83.0<1>:ud r83.0<1;1,0>:ud 4:w {I@2}
        shl (8|M0) r84.0<1>:ud r84.0<1;1,0>:ud 4:w {I@2}
        and (8|M0) r83.0<1>:ud r83.0<1;1,0>:ud 48:w {I@2}
        and (8|M0) r84.0<1>:ud r84.0<1;1,0>:ud 48:w {I@2}
        bfn.0xF8 (8|M0) r83.0<1>:ud r85.0<1;0>:ud r0.7<0;0>:ud r83.0<1>:ud {I@2}
        bfn.0xF8 (8|M0) r84.0<1>:ud r86.0<1;0>:ud r0.7<0;0>:ud r84.0<1>:ud {I@2}
        add (8|M0) r83.0<1>:d r83.0<1;1,0>:d -32:w {I@2}
        add (8|M0) r84.0<1>:d r84.0<1;1,0>:d -32:w {I@2}
        sync.nop null {A@1}
        mov (8|M0) r4.0<1>:f r83.0<1;1,0>:d {I@2}
        mov (8|M0) r3.0<1>:f r84.0<1;1,0>:d {I@2}
        sync.nop null {A@1}
        mul (8|M0) r4.0<1>:f r87.0<1;1,0>:f r4.0<1;1,0>:f {F@2}
        mul (8|M0) r3.0<1>:f r88.0<1;1,0>:f r3.0<1;1,0>:f {F@2}
        sync.nop null {A@1}
// Native SIMD8 lane l owns row first+l. A four-byte source stride picks
// the same byte of each lane's dword. Bytes 0 and 2 give low-plane pairs,
// 1 and 3 high-plane pairs. Each index selects one four-byte SLM word.
// Adjacent table indices occupy consecutive banks. The lookup is a gather.
// Alternate address vectors in r79..86 and r40..47 so each SLM read
// waits only for the previous read using the same scoreboard ID.
        shl (8|M0) r79.0<1>:d r48.0<4;1,0>:ub 2:w {I@7}
        shl (8|M0) r80.0<1>:d r48.2<4;1,0>:ub 2:w
        shl (8|M0) r81.0<1>:d r49.0<4;1,0>:ub 2:w
        shl (8|M0) r82.0<1>:d r49.2<4;1,0>:ub 2:w
        shl (8|M0) r83.0<1>:d r50.0<4;1,0>:ub 2:w
        shl (8|M0) r84.0<1>:d r50.2<4;1,0>:ub 2:w
        shl (8|M0) r85.0<1>:d r51.0<4;1,0>:ub 2:w
        shl (8|M0) r86.0<1>:d r51.2<4;1,0>:ub 2:w
        send.slm (8|M0) r103 r79 null:0 0x0 0x02100500 {A@1,$0}
        send.slm (8|M0) r104 r80 null:0 0x0 0x02100500 {$1}
        send.slm (8|M0) r105 r81 null:0 0x0 0x02100500 {$2}
        send.slm (8|M0) r106 r82 null:0 0x0 0x02100500 {$3}
        send.slm (8|M0) r107 r83 null:0 0x0 0x02100500 {$4}
        send.slm (8|M0) r108 r84 null:0 0x0 0x02100500 {$5}
        send.slm (8|M0) r109 r85 null:0 0x0 0x02100500 {$6}
        send.slm (8|M0) r110 r86 null:0 0x0 0x02100500 {$7}
        shl (8|M0) r40.0<1>:d r48.1<4;1,0>:ub 2:w {I@7}
        shl (8|M0) r41.0<1>:d r48.3<4;1,0>:ub 2:w
        shl (8|M0) r42.0<1>:d r49.1<4;1,0>:ub 2:w
        shl (8|M0) r43.0<1>:d r49.3<4;1,0>:ub 2:w
        shl (8|M0) r44.0<1>:d r50.1<4;1,0>:ub 2:w
        shl (8|M0) r45.0<1>:d r50.3<4;1,0>:ub 2:w
        shl (8|M0) r46.0<1>:d r51.1<4;1,0>:ub 2:w
        shl (8|M0) r47.0<1>:d r51.3<4;1,0>:ub 2:w
        sync.nop null {$0.dst}
        send.slm (8|M0) r95 r40 null:0 0x0 0x02100500 {A@1,$0}
        sync.nop null {$1.dst}
        send.slm (8|M0) r96 r41 null:0 0x0 0x02100500 {$1}
        sync.nop null {$2.dst}
        send.slm (8|M0) r97 r42 null:0 0x0 0x02100500 {$2}
        sync.nop null {$3.dst}
        send.slm (8|M0) r98 r43 null:0 0x0 0x02100500 {$3}
        sync.nop null {$4.dst}
        send.slm (8|M0) r99 r44 null:0 0x0 0x02100500 {$4}
        sync.nop null {$5.dst}
        send.slm (8|M0) r100 r45 null:0 0x0 0x02100500 {$5}
        sync.nop null {$6.dst}
        send.slm (8|M0) r101 r46 null:0 0x0 0x02100500 {$6}
        sync.nop null {$7.dst}
        send.slm (8|M0) r102 r47 null:0 0x0 0x02100500 {$7}
        shl (8|M0) r79.0<1>:d r56.0<4;1,0>:ub 2:w {I@7}
        shl (8|M0) r80.0<1>:d r56.2<4;1,0>:ub 2:w
        shl (8|M0) r81.0<1>:d r57.0<4;1,0>:ub 2:w
        shl (8|M0) r82.0<1>:d r57.2<4;1,0>:ub 2:w
        shl (8|M0) r83.0<1>:d r58.0<4;1,0>:ub 2:w
        shl (8|M0) r84.0<1>:d r58.2<4;1,0>:ub 2:w
        shl (8|M0) r85.0<1>:d r59.0<4;1,0>:ub 2:w
        shl (8|M0) r86.0<1>:d r59.2<4;1,0>:ub 2:w
        sync.nop null {$0.dst}
        send.slm (8|M0) r87 r79 null:0 0x0 0x02100500 {A@1,$0}
        sync.nop null {$1.dst}
        send.slm (8|M0) r88 r80 null:0 0x0 0x02100500 {$1}
        sync.nop null {$2.dst}
        send.slm (8|M0) r89 r81 null:0 0x0 0x02100500 {$2}
        sync.nop null {$3.dst}
        send.slm (8|M0) r90 r82 null:0 0x0 0x02100500 {$3}
        sync.nop null {$4.dst}
        send.slm (8|M0) r91 r83 null:0 0x0 0x02100500 {$4}
        sync.nop null {$5.dst}
        send.slm (8|M0) r92 r84 null:0 0x0 0x02100500 {$5}
        sync.nop null {$6.dst}
        send.slm (8|M0) r93 r85 null:0 0x0 0x02100500 {$6}
        sync.nop null {$7.dst}
        send.slm (8|M0) r94 r86 null:0 0x0 0x02100500 {$7}
        shl (8|M0) r40.0<1>:d r56.1<4;1,0>:ub 2:w {I@7}
        shl (8|M0) r41.0<1>:d r56.3<4;1,0>:ub 2:w
        shl (8|M0) r42.0<1>:d r57.1<4;1,0>:ub 2:w
        shl (8|M0) r43.0<1>:d r57.3<4;1,0>:ub 2:w
        shl (8|M0) r44.0<1>:d r58.1<4;1,0>:ub 2:w
        shl (8|M0) r45.0<1>:d r58.3<4;1,0>:ub 2:w
        shl (8|M0) r46.0<1>:d r59.1<4;1,0>:ub 2:w
        shl (8|M0) r47.0<1>:d r59.3<4;1,0>:ub 2:w
        sync.nop null {$0.dst}
        send.slm (8|M0) r79 r40 null:0 0x0 0x02100500 {A@1,$0}
        sync.nop null {$1.dst}
        send.slm (8|M0) r80 r41 null:0 0x0 0x02100500 {$1}
        sync.nop null {$2.dst}
        send.slm (8|M0) r81 r42 null:0 0x0 0x02100500 {$2}
        sync.nop null {$3.dst}
        send.slm (8|M0) r82 r43 null:0 0x0 0x02100500 {$3}
        sync.nop null {$4.dst}
        send.slm (8|M0) r83 r44 null:0 0x0 0x02100500 {$4}
        sync.nop null {$5.dst}
        send.slm (8|M0) r84 r45 null:0 0x0 0x02100500 {$5}
        sync.nop null {$6.dst}
        send.slm (8|M0) r85 r46 null:0 0x0 0x02100500 {$6}
        sync.nop null {$7.dst}
        send.slm (8|M0) r86 r47 null:0 0x0 0x02100500 {$7}
        sync.allwr ($0,$1,$2,$3,$4,$5,$6,$7)
        sync.allwr ($12,$13)
        dpas.8x8 (8|M0) r71:f null:f r103:hf r119.0:hf {$0}
        dpas.8x8 (8|M0) r40:f null:f r87:hf r119.0:hf {$1}
        sync.nop null {$0.dst}
        dpas.8x8 (8|M0) r71:f r71:f r95:hf r111.0:hf {$2}
        sync.nop null {$1.dst}
        dpas.8x8 (8|M0) r40:f r40:f r79:hf r111.0:hf {$3}
        mad (8|M0) r23.0<1>:f r23.0<1;0>:f r4.0<1;0>:f r71.0<1>:f {Compacted,$2.dst}
        mad (8|M0) r24.0<1>:f r24.0<1;0>:f r4.0<1;0>:f r72.0<1>:f {Compacted}
        mad (8|M0) r25.0<1>:f r25.0<1;0>:f r4.0<1;0>:f r73.0<1>:f {Compacted}
        mad (8|M0) r26.0<1>:f r26.0<1;0>:f r4.0<1;0>:f r74.0<1>:f {Compacted}
        mad (8|M0) r27.0<1>:f r27.0<1;0>:f r4.0<1;0>:f r75.0<1>:f {Compacted}
        mad (8|M0) r28.0<1>:f r28.0<1;0>:f r4.0<1;0>:f r76.0<1>:f {Compacted}
        mad (8|M0) r29.0<1>:f r29.0<1;0>:f r4.0<1;0>:f r77.0<1>:f {Compacted}
        mad (8|M0) r30.0<1>:f r30.0<1;0>:f r4.0<1;0>:f r78.0<1>:f {Compacted}
        mad (8|M0) r31.0<1>:f r31.0<1;0>:f r3.0<1;0>:f r40.0<1>:f {Compacted,$3.dst}
        mad (8|M0) r32.0<1>:f r32.0<1;0>:f r3.0<1;0>:f r41.0<1>:f {Compacted}
        mad (8|M0) r33.0<1>:f r33.0<1;0>:f r3.0<1;0>:f r42.0<1>:f {Compacted}
        mad (8|M0) r34.0<1>:f r34.0<1;0>:f r3.0<1;0>:f r43.0<1>:f {Compacted}
        mad (8|M0) r35.0<1>:f r35.0<1;0>:f r3.0<1;0>:f r44.0<1>:f {Compacted}
        mad (8|M0) r36.0<1>:f r36.0<1;0>:f r3.0<1;0>:f r45.0<1>:f {Compacted}
        mad (8|M0) r37.0<1>:f r37.0<1;0>:f r3.0<1;0>:f r46.0<1>:f {Compacted}
        mad (8|M0) r38.0<1>:f r38.0<1;0>:f r3.0<1;0>:f r47.0<1>:f {Compacted}
        sync.nop                             null                             {Compacted,F@1}
(W)     add (1|M0) r0.0<1>:ud r0.0<0;1,0>:ud 1:w
(W)     add (1|M0) r6.4<1>:ud r6.4<0;1,0>:ud 512:w
(W)     mov (1|M0) r14.0<1>:ud r6.4<0;1,0>:ud {I@1}
(W)     add (1|M0) r15.0<1>:ud r14.0<0;1,0>:ud 256:uw {I@1}
(W)     send.ugm (1|M0) r119 r14 null:0 a0.0 0x2280F500 {ExBSO,A@2,$12}
(W)     send.ugm (1|M0) r111 r15 null:0 a0.0 0x2280F500 {ExBSO,A@1,$13}
// Consume the second panel before fetching the next pair. Skip the
// final prefetch and refresh scales only at the next 4352-byte block.
(W)     and (1|M0) r84.0<1>:ud r0.0<0;1,0>:ud 7:w
        sync.nop null {I@1}
// The first header GRF holds d[8] and scales_h[8], the second scales_l[8].
// Combine two high and four low bits per panel before subtracting 32.
(W)     shl (1|M0) r0.5<1>:ud r84.0<0;1,0>:ud 2:w
(W)     shl (1|M0) r0.6<1>:ud r84.0<0;1,0>:ud 1:w
        sync.nop null {A@1}
        mov (8|M0) r71.0<1>:ud r52.0<1;1,0>:ud
        mov (8|M0) r72.0<1>:ud r53.0<1;1,0>:ud
        mov (8|M0) r73.0<1>:ud r54.0<1;1,0>:ud
        mov (8|M0) r74.0<1>:ud r55.0<1;1,0>:ud
        mov (8|M0) r75.0<1>:ud r60.0<1;1,0>:ud
        mov (8|M0) r76.0<1>:ud r61.0<1;1,0>:ud
        mov (8|M0) r77.0<1>:ud r62.0<1;1,0>:ud
        mov (8|M0) r78.0<1>:ud r63.0<1;1,0>:ud
        mov (8|M0) r79.0<1>:ud r7.0<1;1,0>:ud
        mov (8|M0) r80.0<1>:ud r8.0<1;1,0>:ud
        mov (8|M0) r81.0<1>:ud r9.0<1;1,0>:ud
        mov (8|M0) r82.0<1>:ud r10.0<1;1,0>:ud
(W)     add (1|M0) r11.0<1>:ud r0.0<0;1,0>:ud 1:w
(W)     cmp (1|M0) (lt)f1.1 null<1>:ud r11.0<0;1,0>:ud r1.1<0;1,0>:ud {I@1}
(W&~f1.1) jmpi LNoNext
(W)     shr (1|M0) r64.0<1>:ud r11.0<0;1,0>:ud 3:w {A@1}
(W)     and (1|M0) r65.0<1>:ud r11.0<0;1,0>:ud 7:w
(W)     mul (1|M0) r64.0<1>:ud r64.0<0;1,0>:ud 4352:w {I@2}
(W)     shl (1|M0) r66.0<1>:ud r65.0<0;1,0>:ud 9:w {I@2}
(W)     add3 (1|M0) r67.0<1>:d r5.7<0;0>:d r1.3<0;0>:d 0:w {I@2}
(W)     add3 (1|M0) r68.0<1>:d r5.6<0;0>:d r1.3<0;0>:d 0:w
(W)     cmp (1|M0) (eq)f1.1 null<1>:ud r65.0<0;1,0>:ud 0:ud
(W&~f1.1) jmpi LHeaderReady
(W)     send.ugm (1|M0) r7 r67 null:0 a0.1 0x2220D500 {ExBSO,A@2,$8}
(W)     send.ugm (1|M0) r9 r68 null:0 a0.2 0x2220D500 {ExBSO,A@1,$9}
LHeaderReady:
(W)     add (1|M0) r66.0<1>:ud r66.0<0;1,0>:ud r1.4<0;1,0>:ud {I@3}
(W)     add3 (1|M0) r69.0<1>:d r67.0<0;0>:d r66.0<0;0>:d 256:w {I@1}
(W)     add3 (1|M0) r70.0<1>:d r68.0<0;0>:d r66.0<0;0>:d 256:w {I@2}
(W)     send.ugm (1|M0) r48 r69 null:0 a0.1 0x2284F500 {ExBSO,A@2,$10}
(W)     send.ugm (1|M0) r56 r70 null:0 a0.2 0x2284F500 {ExBSO,A@1,$11}
LNoNext:
        sync.nop null {A@1}
        mov (8|M0) r83.0<1>:ud r79.8<1;1,0>:uw
        mov (8|M0) r84.0<1>:ud r81.8<1;1,0>:uw
        shr (8|M0) r85.0<1>:ud r80.0<1;1,0>:ud r0.5<0;1,0>:ud
        shr (8|M0) r86.0<1>:ud r82.0<1;1,0>:ud r0.5<0;1,0>:ud
        shr (8|M0) r83.0<1>:ud r83.0<1;1,0>:ud r0.6<0;1,0>:ud {I@4}
        shr (8|M0) r84.0<1>:ud r84.0<1;1,0>:ud r0.6<0;1,0>:ud {I@4}
        mov (8|M0) r87.0<1>:f r79.0<1;1,0>:hf
        mov (8|M0) r88.0<1>:f r81.0<1;1,0>:hf
        shl (8|M0) r83.0<1>:ud r83.0<1;1,0>:ud 4:w {I@2}
        shl (8|M0) r84.0<1>:ud r84.0<1;1,0>:ud 4:w {I@2}
        and (8|M0) r83.0<1>:ud r83.0<1;1,0>:ud 48:w {I@2}
        and (8|M0) r84.0<1>:ud r84.0<1;1,0>:ud 48:w {I@2}
        bfn.0xF8 (8|M0) r83.0<1>:ud r85.0<1;0>:ud r0.7<0;0>:ud r83.0<1>:ud {I@2}
        bfn.0xF8 (8|M0) r84.0<1>:ud r86.0<1;0>:ud r0.7<0;0>:ud r84.0<1>:ud {I@2}
        add (8|M0) r83.0<1>:d r83.0<1;1,0>:d -32:w {I@2}
        add (8|M0) r84.0<1>:d r84.0<1;1,0>:d -32:w {I@2}
        sync.nop null {A@1}
        mov (8|M0) r4.0<1>:f r83.0<1;1,0>:d {I@2}
        mov (8|M0) r3.0<1>:f r84.0<1;1,0>:d {I@2}
        sync.nop null {A@1}
        mul (8|M0) r4.0<1>:f r87.0<1;1,0>:f r4.0<1;1,0>:f {F@2}
        mul (8|M0) r3.0<1>:f r88.0<1;1,0>:f r3.0<1;1,0>:f {F@2}
        sync.nop null {A@1}
// Native SIMD8 lane l owns row first+l. A four-byte source stride picks
// the same byte of each lane's dword. Bytes 0 and 2 give low-plane pairs,
// 1 and 3 high-plane pairs. Each index selects one four-byte SLM word.
// Adjacent table indices occupy consecutive banks. The lookup is a gather.
// Alternate address vectors in r79..86 and r40..47 so each SLM read
// waits only for the previous read using the same scoreboard ID.
        shl (8|M0) r79.0<1>:d r71.0<4;1,0>:ub 2:w {I@7}
        shl (8|M0) r80.0<1>:d r71.2<4;1,0>:ub 2:w
        shl (8|M0) r81.0<1>:d r72.0<4;1,0>:ub 2:w
        shl (8|M0) r82.0<1>:d r72.2<4;1,0>:ub 2:w
        shl (8|M0) r83.0<1>:d r73.0<4;1,0>:ub 2:w
        shl (8|M0) r84.0<1>:d r73.2<4;1,0>:ub 2:w
        shl (8|M0) r85.0<1>:d r74.0<4;1,0>:ub 2:w
        shl (8|M0) r86.0<1>:d r74.2<4;1,0>:ub 2:w
        send.slm (8|M0) r103 r79 null:0 0x0 0x02100500 {A@1,$0}
        send.slm (8|M0) r104 r80 null:0 0x0 0x02100500 {$1}
        send.slm (8|M0) r105 r81 null:0 0x0 0x02100500 {$2}
        send.slm (8|M0) r106 r82 null:0 0x0 0x02100500 {$3}
        send.slm (8|M0) r107 r83 null:0 0x0 0x02100500 {$4}
        send.slm (8|M0) r108 r84 null:0 0x0 0x02100500 {$5}
        send.slm (8|M0) r109 r85 null:0 0x0 0x02100500 {$6}
        send.slm (8|M0) r110 r86 null:0 0x0 0x02100500 {$7}
        shl (8|M0) r40.0<1>:d r71.1<4;1,0>:ub 2:w {I@7}
        shl (8|M0) r41.0<1>:d r71.3<4;1,0>:ub 2:w
        shl (8|M0) r42.0<1>:d r72.1<4;1,0>:ub 2:w
        shl (8|M0) r43.0<1>:d r72.3<4;1,0>:ub 2:w
        shl (8|M0) r44.0<1>:d r73.1<4;1,0>:ub 2:w
        shl (8|M0) r45.0<1>:d r73.3<4;1,0>:ub 2:w
        shl (8|M0) r46.0<1>:d r74.1<4;1,0>:ub 2:w
        shl (8|M0) r47.0<1>:d r74.3<4;1,0>:ub 2:w
        sync.nop null {$0.dst}
        send.slm (8|M0) r95 r40 null:0 0x0 0x02100500 {A@1,$0}
        sync.nop null {$1.dst}
        send.slm (8|M0) r96 r41 null:0 0x0 0x02100500 {$1}
        sync.nop null {$2.dst}
        send.slm (8|M0) r97 r42 null:0 0x0 0x02100500 {$2}
        sync.nop null {$3.dst}
        send.slm (8|M0) r98 r43 null:0 0x0 0x02100500 {$3}
        sync.nop null {$4.dst}
        send.slm (8|M0) r99 r44 null:0 0x0 0x02100500 {$4}
        sync.nop null {$5.dst}
        send.slm (8|M0) r100 r45 null:0 0x0 0x02100500 {$5}
        sync.nop null {$6.dst}
        send.slm (8|M0) r101 r46 null:0 0x0 0x02100500 {$6}
        sync.nop null {$7.dst}
        send.slm (8|M0) r102 r47 null:0 0x0 0x02100500 {$7}
        shl (8|M0) r79.0<1>:d r75.0<4;1,0>:ub 2:w {I@7}
        shl (8|M0) r80.0<1>:d r75.2<4;1,0>:ub 2:w
        shl (8|M0) r81.0<1>:d r76.0<4;1,0>:ub 2:w
        shl (8|M0) r82.0<1>:d r76.2<4;1,0>:ub 2:w
        shl (8|M0) r83.0<1>:d r77.0<4;1,0>:ub 2:w
        shl (8|M0) r84.0<1>:d r77.2<4;1,0>:ub 2:w
        shl (8|M0) r85.0<1>:d r78.0<4;1,0>:ub 2:w
        shl (8|M0) r86.0<1>:d r78.2<4;1,0>:ub 2:w
        sync.nop null {$0.dst}
        send.slm (8|M0) r87 r79 null:0 0x0 0x02100500 {A@1,$0}
        sync.nop null {$1.dst}
        send.slm (8|M0) r88 r80 null:0 0x0 0x02100500 {$1}
        sync.nop null {$2.dst}
        send.slm (8|M0) r89 r81 null:0 0x0 0x02100500 {$2}
        sync.nop null {$3.dst}
        send.slm (8|M0) r90 r82 null:0 0x0 0x02100500 {$3}
        sync.nop null {$4.dst}
        send.slm (8|M0) r91 r83 null:0 0x0 0x02100500 {$4}
        sync.nop null {$5.dst}
        send.slm (8|M0) r92 r84 null:0 0x0 0x02100500 {$5}
        sync.nop null {$6.dst}
        send.slm (8|M0) r93 r85 null:0 0x0 0x02100500 {$6}
        sync.nop null {$7.dst}
        send.slm (8|M0) r94 r86 null:0 0x0 0x02100500 {$7}
        shl (8|M0) r40.0<1>:d r75.1<4;1,0>:ub 2:w {I@7}
        shl (8|M0) r41.0<1>:d r75.3<4;1,0>:ub 2:w
        shl (8|M0) r42.0<1>:d r76.1<4;1,0>:ub 2:w
        shl (8|M0) r43.0<1>:d r76.3<4;1,0>:ub 2:w
        shl (8|M0) r44.0<1>:d r77.1<4;1,0>:ub 2:w
        shl (8|M0) r45.0<1>:d r77.3<4;1,0>:ub 2:w
        shl (8|M0) r46.0<1>:d r78.1<4;1,0>:ub 2:w
        shl (8|M0) r47.0<1>:d r78.3<4;1,0>:ub 2:w
        sync.nop null {$0.dst}
        send.slm (8|M0) r79 r40 null:0 0x0 0x02100500 {A@1,$0}
        sync.nop null {$1.dst}
        send.slm (8|M0) r80 r41 null:0 0x0 0x02100500 {$1}
        sync.nop null {$2.dst}
        send.slm (8|M0) r81 r42 null:0 0x0 0x02100500 {$2}
        sync.nop null {$3.dst}
        send.slm (8|M0) r82 r43 null:0 0x0 0x02100500 {$3}
        sync.nop null {$4.dst}
        send.slm (8|M0) r83 r44 null:0 0x0 0x02100500 {$4}
        sync.nop null {$5.dst}
        send.slm (8|M0) r84 r45 null:0 0x0 0x02100500 {$5}
        sync.nop null {$6.dst}
        send.slm (8|M0) r85 r46 null:0 0x0 0x02100500 {$6}
        sync.nop null {$7.dst}
        send.slm (8|M0) r86 r47 null:0 0x0 0x02100500 {$7}
        sync.allwr ($0,$1,$2,$3,$4,$5,$6,$7)
        sync.allwr ($12,$13)
        dpas.8x8 (8|M0) r71:f null:f r103:hf r119.0:hf {$0}
        dpas.8x8 (8|M0) r40:f null:f r87:hf r119.0:hf {$1}
        sync.nop null {$0.dst}
        dpas.8x8 (8|M0) r71:f r71:f r95:hf r111.0:hf {$2}
        sync.nop null {$1.dst}
        dpas.8x8 (8|M0) r40:f r40:f r79:hf r111.0:hf {$3}
        mad (8|M0) r23.0<1>:f r23.0<1;0>:f r4.0<1;0>:f r71.0<1>:f {Compacted,$2.dst}
        mad (8|M0) r24.0<1>:f r24.0<1;0>:f r4.0<1;0>:f r72.0<1>:f {Compacted}
        mad (8|M0) r25.0<1>:f r25.0<1;0>:f r4.0<1;0>:f r73.0<1>:f {Compacted}
        mad (8|M0) r26.0<1>:f r26.0<1;0>:f r4.0<1;0>:f r74.0<1>:f {Compacted}
        mad (8|M0) r27.0<1>:f r27.0<1;0>:f r4.0<1;0>:f r75.0<1>:f {Compacted}
        mad (8|M0) r28.0<1>:f r28.0<1;0>:f r4.0<1;0>:f r76.0<1>:f {Compacted}
        mad (8|M0) r29.0<1>:f r29.0<1;0>:f r4.0<1;0>:f r77.0<1>:f {Compacted}
        mad (8|M0) r30.0<1>:f r30.0<1;0>:f r4.0<1;0>:f r78.0<1>:f {Compacted}
        mad (8|M0) r31.0<1>:f r31.0<1;0>:f r3.0<1;0>:f r40.0<1>:f {Compacted,$3.dst}
        mad (8|M0) r32.0<1>:f r32.0<1;0>:f r3.0<1;0>:f r41.0<1>:f {Compacted}
        mad (8|M0) r33.0<1>:f r33.0<1;0>:f r3.0<1;0>:f r42.0<1>:f {Compacted}
        mad (8|M0) r34.0<1>:f r34.0<1;0>:f r3.0<1;0>:f r43.0<1>:f {Compacted}
        mad (8|M0) r35.0<1>:f r35.0<1;0>:f r3.0<1;0>:f r44.0<1>:f {Compacted}
        mad (8|M0) r36.0<1>:f r36.0<1;0>:f r3.0<1;0>:f r45.0<1>:f {Compacted}
        mad (8|M0) r37.0<1>:f r37.0<1;0>:f r3.0<1;0>:f r46.0<1>:f {Compacted}
        mad (8|M0) r38.0<1>:f r38.0<1;0>:f r3.0<1;0>:f r47.0<1>:f {Compacted}
        sync.nop                             null                             {Compacted,F@1}
(W)     add (1|M0) r0.0<1>:ud r0.0<0;1,0>:ud 1:w
(W)     add (1|M0) r6.4<1>:ud r6.4<0;1,0>:ud 512:w
(W)     cmp (8|M0) (lt)f1.1 null<1>:ud r0.0<0;1,0>:ud r1.1<0;1,0>:ud {I@2}
(f1.1)  goto.b (8|M0)                        Lcomplete                  Lpair
Lcomplete:
        join (8|M0)                          Lskip
(W)     sync.allrd                           null
(W)     sync.allwr                           null
(W)     mov (1|M0)               r80.0<1>:ud   r5.0<0;1,0>:ud
(W)     shr (1|M0)               r81.0<1>:ud   r5.5<0;1,0>:ud    1:w
        sync.nop                             null                             {A@1}
(W)     mul (1|M0)               r80.0<1>:ud   r80.0<0;1,0>:ud   r81.0<0;1,0>:uw
(W)     shr (1|M0)               r82.0<1>:ud   r6.7<0;1,0>:ud    5:w
(W)     shr (1|M0)               r83.0<1>:ud   r6.7<0;1,0>:ud    4:w
(W)     and (1|M0)               r84.0<1>:ud   r6.7<0;1,0>:ud    15:ud
        sync.nop                             null                             {A@1}
(W)     shl (1|M0)               r82.0<1>:ud   r82.0<0;1,0>:ud   7:w
(W)     and (1|M0)               r83.0<1>:ud   r83.0<0;1,0>:ud   1:ud
(W)     shr (1|M0)               r84.0<1>:ud   r84.0<0;1,0>:ud   1:w
        sync.nop                             null                             {A@1}
(W)     shl (1|M0)               r83.0<1>:ud   r83.0<0;1,0>:ud   6:w
(W)     add (1|M0)               r80.0<1>:ud   r80.0<0;1,0>:ud   r82.0<0;1,0>:ud
        sync.nop                             null                             {A@1}
(W)     add3 (1|M0)              r80.0<1>:ud   r80.0<0;0>:ud     r83.0<0;0>:ud     r84.0<0>:ud
        sync.nop                             null                             {A@1}
(W)     shl (1|M0)               r80.0<1>:ud   r80.0<0;1,0>:ud   2:w
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:ud
        sync.nop                             null                             {A@1}
// FP16 channel/2 is a dword index; channel&1 selects its half. A native SIMD8
// conversion packs eight adjacent channels into four dwords. Each entry advances
// eight dwords, and each 16-channel half advances 64: identical to the existing
// down operands. All eight entries are written, including the repeated input tail.
// SiLU uses the same FP32 operations and order as prefill.
        mul (8|M0) r88.0<1>:f r23.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r89.0<1>:f r24.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r90.0<1>:f r25.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r91.0<1>:f r26.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r92.0<1>:f r27.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r93.0<1>:f r28.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r94.0<1>:f r29.0<1;1,0>:f -1.442695e+00:f
        mul (8|M0) r95.0<1>:f r30.0<1;1,0>:f -1.442695e+00:f
        sync.nop null {F@1}
        math.exp (8|M0) r96.0<1>:f r88.0<1;1,0>:f {$0}
        math.exp (8|M0) r97.0<1>:f r89.0<1;1,0>:f {$1}
        math.exp (8|M0) r98.0<1>:f r90.0<1;1,0>:f {$2}
        math.exp (8|M0) r99.0<1>:f r91.0<1;1,0>:f {$3}
        math.exp (8|M0) r100.0<1>:f r92.0<1;1,0>:f {$4}
        math.exp (8|M0) r101.0<1>:f r93.0<1;1,0>:f {$5}
        math.exp (8|M0) r102.0<1>:f r94.0<1;1,0>:f {$6}
        math.exp (8|M0) r103.0<1>:f r95.0<1;1,0>:f {$7}
        add (8|M0) r88.0<1>:f r96.0<1;1,0>:f 1.0:f {$0.dst}
        add (8|M0) r89.0<1>:f r97.0<1;1,0>:f 1.0:f {$1.dst}
        add (8|M0) r90.0<1>:f r98.0<1;1,0>:f 1.0:f {$2.dst}
        add (8|M0) r91.0<1>:f r99.0<1;1,0>:f 1.0:f {$3.dst}
        add (8|M0) r92.0<1>:f r100.0<1;1,0>:f 1.0:f {$4.dst}
        add (8|M0) r93.0<1>:f r101.0<1;1,0>:f 1.0:f {$5.dst}
        add (8|M0) r94.0<1>:f r102.0<1;1,0>:f 1.0:f {$6.dst}
        add (8|M0) r95.0<1>:f r103.0<1;1,0>:f 1.0:f {$7.dst}
        sync.nop null {F@1}
        math.inv (8|M0) r96.0<1>:f r88.0<1;1,0>:f {$0}
        math.inv (8|M0) r97.0<1>:f r89.0<1;1,0>:f {$1}
        math.inv (8|M0) r98.0<1>:f r90.0<1;1,0>:f {$2}
        math.inv (8|M0) r99.0<1>:f r91.0<1;1,0>:f {$3}
        math.inv (8|M0) r100.0<1>:f r92.0<1;1,0>:f {$4}
        math.inv (8|M0) r101.0<1>:f r93.0<1;1,0>:f {$5}
        math.inv (8|M0) r102.0<1>:f r94.0<1;1,0>:f {$6}
        math.inv (8|M0) r103.0<1>:f r95.0<1;1,0>:f {$7}
        mul (8|M0) r88.0<1>:f r23.0<1;1,0>:f r96.0<1;1,0>:f {$0.dst}
        mul (8|M0) r89.0<1>:f r24.0<1;1,0>:f r97.0<1;1,0>:f {$1.dst}
        mul (8|M0) r90.0<1>:f r25.0<1;1,0>:f r98.0<1;1,0>:f {$2.dst}
        mul (8|M0) r91.0<1>:f r26.0<1;1,0>:f r99.0<1;1,0>:f {$3.dst}
        mul (8|M0) r92.0<1>:f r27.0<1;1,0>:f r100.0<1;1,0>:f {$4.dst}
        mul (8|M0) r93.0<1>:f r28.0<1;1,0>:f r101.0<1;1,0>:f {$5.dst}
        mul (8|M0) r94.0<1>:f r29.0<1;1,0>:f r102.0<1;1,0>:f {$6.dst}
        mul (8|M0) r95.0<1>:f r30.0<1;1,0>:f r103.0<1;1,0>:f {$7.dst}
        mul (8|M0) r88.0<1>:f r88.0<1;1,0>:f r31.0<1;1,0>:f {F@1}
        mul (8|M0) r89.0<1>:f r89.0<1;1,0>:f r32.0<1;1,0>:f
        mul (8|M0) r90.0<1>:f r90.0<1;1,0>:f r33.0<1;1,0>:f
        mul (8|M0) r91.0<1>:f r91.0<1;1,0>:f r34.0<1;1,0>:f
        mul (8|M0) r92.0<1>:f r92.0<1;1,0>:f r35.0<1;1,0>:f
        mul (8|M0) r93.0<1>:f r93.0<1;1,0>:f r36.0<1;1,0>:f
        mul (8|M0) r94.0<1>:f r94.0<1;1,0>:f r37.0<1;1,0>:f
        mul (8|M0) r95.0<1>:f r95.0<1;1,0>:f r38.0<1;1,0>:f
        mov (8|M0) r96.0<1>:hf r88.0<1;1,0>:f {F@1}
        mov (8|M0) r97.0<1>:hf r89.0<1;1,0>:f
        mov (8|M0) r98.0<1>:hf r90.0<1;1,0>:f
        mov (8|M0) r99.0<1>:hf r91.0<1;1,0>:f
        mov (8|M0) r100.0<1>:hf r92.0<1;1,0>:f
        mov (8|M0) r101.0<1>:hf r93.0<1;1,0>:f
        mov (8|M0) r102.0<1>:hf r94.0<1;1,0>:f
        mov (8|M0) r103.0<1>:hf r95.0<1;1,0>:f
(W)     add (1|M0) r104.0<1>:ud r80.0<0;1,0>:ud 0:ud
(W)     add (1|M0) r105.0<1>:ud r80.0<0;1,0>:ud 32:ud
(W)     add (1|M0) r106.0<1>:ud r80.0<0;1,0>:ud 64:ud
(W)     add (1|M0) r107.0<1>:ud r80.0<0;1,0>:ud 96:ud
(W)     add (1|M0) r108.0<1>:ud r80.0<0;1,0>:ud 128:ud
(W)     add (1|M0) r109.0<1>:ud r80.0<0;1,0>:ud 160:ud
(W)     add (1|M0) r110.0<1>:ud r80.0<0;1,0>:ud 192:ud
(W)     add (1|M0) r111.0<1>:ud r80.0<0;1,0>:ud 224:ud
        sync.nop null {A@1}
(W)     send.ugm (1|M0) null r104 r96:1 a0.0 0x2200B504 {ExBSO,$0}
(W)     send.ugm (1|M0) null r105 r97:1 a0.0 0x2200B504 {ExBSO,$1}
(W)     send.ugm (1|M0) null r106 r98:1 a0.0 0x2200B504 {ExBSO,$2}
(W)     send.ugm (1|M0) null r107 r99:1 a0.0 0x2200B504 {ExBSO,$3}
(W)     send.ugm (1|M0) null r108 r100:1 a0.0 0x2200B504 {ExBSO,$4}
(W)     send.ugm (1|M0) null r109 r101:1 a0.0 0x2200B504 {ExBSO,$5}
(W)     send.ugm (1|M0) null r110 r102:1 a0.0 0x2200B504 {ExBSO,$6}
(W)     send.ugm (1|M0) null r111 r103:1 a0.0 0x2200B504 {ExBSO,$7}
(W)     sync.allrd null
Lskip:
        join (8|M0)                          Lend
Lend:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
