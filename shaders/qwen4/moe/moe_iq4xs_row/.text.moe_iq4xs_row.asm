// One 2048-channel activation, 512 channels per expert. Z is the route
// slot and Y selects a strip of 32 outputs. Native SIMD8 subgroups
// 0..3 accumulate gates, 4..7 accumulate up values in the same order.
LLean:
(W)     mov (8|M0)               r96.0<1>:ud  0x0:ud
(W)     and (1|M0)               r96.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     add (1|M0)               r96.2<1>:ud  r96.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r5       r96    null:0  0x0            0x022843FD           {A@1,$2} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r2.0<1>:ud    r0.0<1;1,0>:ud
        sync.nop                             null                             {Compacted,$2.dst}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
// 64-bit pointers: x r40.0, gate r40.2, routes r40.4, up r40.6, out r41.0. r1 and r5 are reused below.
(W)     mov (8|M0) r40.0<1>:ud r1.0<1;1,0>:ud
(W)     mov (1|M0) r41.0<1>:ud r5.0<0;1,0>:ud
(W)     mov (1|M0) r41.1<1>:ud r5.1<0;1,0>:ud
(W)     mov (1|M0)               r4.0<1>:d     r2.7<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r6.7<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     mov (1|M0)               r7.0<1>:ud    r6.7<0;1,0>:d                    {I@1}
(W)     addc (1|M0) r47.0<1>:ud r40.4<0;1,0>:ud r7.0<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (1|M0) r44.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r47.1<1>:ud r44.0<0;1,0>:ud r40.5<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0)          r96     r47     null:0  0x0         0x02108580           {A@1,$4}
(W)     mov (1|M0) r3.0<1>:ud r2.8<0;1,0>:ub
(W)     cmp (8|M0) (ge)f1.0 null<1>:ud r3.0<0;1,0>:ud 4:ud {A@1}
        sync.nop null {A@1}
(W&f1.0) jmpi Ltable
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
Ltable:
(W)     send.slm (1|M0)          r88      r2      null:0  0x0            0x0210001F           {$9} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r87.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r87.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r88.0<1;1,0>:ud                  {$9.dst}
(W)     send.gtwy (1|M0)         null     r87     null:0  0x0            0x02000004           {A@2,$10} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
// r42: this subgroup's weights, gate or up.
(W)     mov (1|M0) r42.0<1>:ud r40.2<0;1,0>:ud
(W)     mov (1|M0) r42.1<1>:ud r40.3<0;1,0>:ud
(W&f1.0) mov (1|M0) r42.0<1>:ud r40.6<0;1,0>:ud {A@1}
(W&f1.0) mov (1|M0) r42.1<1>:ud r40.7<0;1,0>:ud {A@1}
// A route id of ~0 is not part of this pass (expert_plan). The group shares Z, so all of it leaves.
(W)     cmp (1|M0) (eq)f0.0 null<1>:d r96.0<0;1,0>:d -1:w {$4.dst}
        sync.nop null {A@1}
(W&f0.0) jmpi Lend
// Four 64-byte headers precede each block's four 1024-byte panels.
// Each strip has eight blocks.
(W)     shl (1|M0) r3.0<1>:ud r96.0<0;1,0>:ud 4:w {A@1}
(W)     add (1|M0) r3.0<1>:ud r3.0<0;1,0>:ud r2.6<0;1,0>:ud {A@1}
(W)     mul (1|M0) r3.0<1>:ud r3.0<0;1,0>:ud 34816:uw {A@1}
(W)     mov (1|M0) r1.0<1>:ud r2.8<0;1,0>:ub
(W)     and (1|M0) r1.0<1>:ud r1.0<0;1,0>:ud 3:ud {A@1}
(W)     shl (1|M0) r0.0<1>:ud r1.0<0;1,0>:ud 6:w {A@1}
(W)     add (1|M0) r3.0<1>:ud r3.0<0;1,0>:ud r0.0<0;1,0>:ud {A@1}
(W)     mul (1|M0) r2.3<1>:ud r1.0<0;1,0>:ud 192:uw
// A route occupies 512 consecutive FP16 channels. Subgroup g stores
// eight channels, with channel / 2 the word and channel & 1 the half.
(W)     shl (1|M0) r7.0<1>:ud r2.7<0;1,0>:ud 10:w
(W)     shl (1|M0) r0.0<1>:ud r2.6<0;1,0>:ud 6:w
(W)     shl (1|M0) r1.0<1>:ud r1.0<0;1,0>:ud 4:w
(W)     add3 (1|M0) r7.0<1>:d r7.0<0;0>:d r0.0<0;0>:d r1.0<0>:d {A@1}
(W)     mov (1|M0) r2.4<1>:ud 8:ud
(W)     mov (1|M0) r2.5<1>:ud 15:ud
(W)     mov (1|M0) r0.0<1>:ud 0:ud
        mov (8|M0) r8.0<1>:f 0.0:f
(W)     addc (1|M0) r43.0<1>:ud r3.0<0;1,0>:ud r42.0<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (1|M0) r44.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r43.1<1>:ud r44.0<0;1,0>:ud r42.1<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r10 r43 null:0 0x0 0x0220D580 {A@1,$8}
(W)     add3 (1|M0) r5.0<1>:d r3.0<0;0>:d r2.3<0;0>:d 256:w
(W)     addc (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r42.0<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (1|M0) r44.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r5.1<1>:ud r44.0<0;1,0>:ud r42.1<0;1,0>:ud {I@1}
        sync.nop null {A@1}
(W)     send.ugm (1|M0) r32 r5 null:0 0x0 0x0280F580 {$10}
        sync.allrd ($10)
Lblock:
// Two block loads cover all 256 FP16 inputs. Each DPAS
// takes one activation row, so successive inputs are one GRF apart.
(W)     add (1|M0) r1.0<1>:ud r0.0<0;1,0>:ud 256:w {A@1}
(W)     addc (1|M0) r45.0<1>:ud r0.0<0;1,0>:ud r40.0<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (1|M0) r44.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r45.1<1>:ud r44.0<0;1,0>:ud r40.1<0;1,0>:ud {I@1}
(W)     addc (1|M0) r46.0<1>:ud r1.0<0;1,0>:ud r40.0<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (1|M0) r44.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r46.1<1>:ud r44.0<0;1,0>:ud r40.1<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r80 r45 null:0 0x0 0x0280F580 {A@1,$14}
(W)     send.ugm (1|M0) r88 r46 null:0 0x0 0x0280F580 {A@1,$15}
        sync.allrd ($14,$15)
(W)     add (1|M0) r0.0<1>:ud r0.0<0;1,0>:ud 512:w
// Channels 0..31
(W)     add3 (1|M0) r5.0<1>:d r3.0<0;0>:d r2.3<0;0>:d 1280:w
(W)     addc (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r42.0<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (1|M0) r44.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r5.1<1>:ud r44.0<0;1,0>:ud r42.1<0;1,0>:ud {I@1}
        sync.nop null {A@1}
(W)     send.ugm (1|M0) r48 r5 null:0 0x0 0x0280F580 {$12}
        sync.allrd ($12)
        sync.allwr ($8)
// Two high bits and one low nibble give the signed scale after subtracting 32.
        mov (8|M0) r31.0<1>:ud r10.8<1;1,0>:uw
        mov (8|M0) r30.0<1>:f r10.0<1;1,0>:hf
        mov (8|M0) r29.0<1>:ud r11.0<1;1,0>:ud
        sync.nop null {A@1}
        shr (8|M0) r28.0<1>:ud r29.0<1;1,0>:ud 0:ud
        shr (8|M0) r26.0<1>:ud r31.0<1;1,0>:ud 0:ud
        shl (8|M0) r26.0<1>:ud r26.0<1;1,0>:ud 4:w {A@1}
        and (8|M0) r26.0<1>:ud r26.0<1;1,0>:ud 48:w {A@1}
        bfn.0xF8 (8|M0) r26.0<1>:ud r28.0<1;0>:ud r2.5<0;0>:ud r26.0<1>:ud {A@1}
        add (8|M0) r26.0<1>:d r26.0<1;1,0>:d -32:w {A@1}
        mov (8|M0) r14.0<1>:f r26.0<1;1,0>:d {A@1}
        mul (8|M0) r14.0<1>:f r30.0<1;1,0>:f r14.0<1;1,0>:f {A@1}
        sync.nop null {A@1}
        sync.allwr ($10)
// Native SIMD8 lane l reads byte 4*l + b as a word index. Bytes
// 0/2 and 1/3 supply successive FP16 pairs. Adjacent indices map to
// adjacent SLM banks. Alternate address vectors while gathers retire.
        shl (8|M0) r112.0<1>:d r32.0<4;1,0>:ub 2:w
        shl (8|M0) r113.0<1>:d r32.2<4;1,0>:ub 2:w
        shl (8|M0) r114.0<1>:d r33.0<4;1,0>:ub 2:w
        shl (8|M0) r115.0<1>:d r33.2<4;1,0>:ub 2:w
        shl (8|M0) r116.0<1>:d r34.0<4;1,0>:ub 2:w
        shl (8|M0) r117.0<1>:d r34.2<4;1,0>:ub 2:w
        shl (8|M0) r118.0<1>:d r35.0<4;1,0>:ub 2:w
        shl (8|M0) r119.0<1>:d r35.2<4;1,0>:ub 2:w
        sync.nop null {A@1}
        send.slm (8|M0) r64 r112 null:0 0x0 0x02100500 {$0}
        send.slm (8|M0) r65 r113 null:0 0x0 0x02100500 {$1}
        send.slm (8|M0) r66 r114 null:0 0x0 0x02100500 {$2}
        send.slm (8|M0) r67 r115 null:0 0x0 0x02100500 {$3}
        send.slm (8|M0) r68 r116 null:0 0x0 0x02100500 {$4}
        send.slm (8|M0) r69 r117 null:0 0x0 0x02100500 {$5}
        send.slm (8|M0) r70 r118 null:0 0x0 0x02100500 {$6}
        send.slm (8|M0) r71 r119 null:0 0x0 0x02100500 {$7}
        shl (8|M0) r120.0<1>:d r32.1<4;1,0>:ub 2:w
        shl (8|M0) r121.0<1>:d r32.3<4;1,0>:ub 2:w
        shl (8|M0) r122.0<1>:d r33.1<4;1,0>:ub 2:w
        shl (8|M0) r123.0<1>:d r33.3<4;1,0>:ub 2:w
        shl (8|M0) r124.0<1>:d r34.1<4;1,0>:ub 2:w
        shl (8|M0) r125.0<1>:d r34.3<4;1,0>:ub 2:w
        shl (8|M0) r126.0<1>:d r35.1<4;1,0>:ub 2:w
        shl (8|M0) r127.0<1>:d r35.3<4;1,0>:ub 2:w
        sync.nop null {A@1}
        sync.nop null {$0.dst}
        send.slm (8|M0) r72 r120 null:0 0x0 0x02100500 {$0}
        sync.nop null {$1.dst}
        send.slm (8|M0) r73 r121 null:0 0x0 0x02100500 {$1}
        sync.nop null {$2.dst}
        send.slm (8|M0) r74 r122 null:0 0x0 0x02100500 {$2}
        sync.nop null {$3.dst}
        send.slm (8|M0) r75 r123 null:0 0x0 0x02100500 {$3}
        sync.nop null {$4.dst}
        send.slm (8|M0) r76 r124 null:0 0x0 0x02100500 {$4}
        sync.nop null {$5.dst}
        send.slm (8|M0) r77 r125 null:0 0x0 0x02100500 {$5}
        sync.nop null {$6.dst}
        send.slm (8|M0) r78 r126 null:0 0x0 0x02100500 {$6}
        sync.nop null {$7.dst}
        send.slm (8|M0) r79 r127 null:0 0x0 0x02100500 {$7}
        sync.allwr ($0,$1,$2,$3,$4,$5,$6,$7,$14,$15)
        dpas.8x1 (8|M0) r104:f null:f r64:hf r80.0:hf {$0}
        dpas.8x1 (8|M0) r104:f r104:f r72:hf r81.0:hf {$0}
        sync.allwr ($0)
        mad (8|M0) r8.0<1>:f r8.0<1;0>:f r14.0<1;0>:f r104.0<1>:f
        sync.nop null {A@1}
// Channels 32..63
        shr (8|M0) r28.0<1>:ud r29.0<1;1,0>:ud 4:ud
        shr (8|M0) r26.0<1>:ud r31.0<1;1,0>:ud 2:ud
        shl (8|M0) r26.0<1>:ud r26.0<1;1,0>:ud 4:w {A@1}
        and (8|M0) r26.0<1>:ud r26.0<1;1,0>:ud 48:w {A@1}
        bfn.0xF8 (8|M0) r26.0<1>:ud r28.0<1;0>:ud r2.5<0;0>:ud r26.0<1>:ud {A@1}
        add (8|M0) r26.0<1>:d r26.0<1;1,0>:d -32:w {A@1}
        mov (8|M0) r14.0<1>:f r26.0<1;1,0>:d {A@1}
        mul (8|M0) r14.0<1>:f r30.0<1;1,0>:f r14.0<1;1,0>:f {A@1}
        sync.nop null {A@1}
        shl (8|M0) r112.0<1>:d r36.0<4;1,0>:ub 2:w
        shl (8|M0) r113.0<1>:d r36.2<4;1,0>:ub 2:w
        shl (8|M0) r114.0<1>:d r37.0<4;1,0>:ub 2:w
        shl (8|M0) r115.0<1>:d r37.2<4;1,0>:ub 2:w
        shl (8|M0) r116.0<1>:d r38.0<4;1,0>:ub 2:w
        shl (8|M0) r117.0<1>:d r38.2<4;1,0>:ub 2:w
        shl (8|M0) r118.0<1>:d r39.0<4;1,0>:ub 2:w
        shl (8|M0) r119.0<1>:d r39.2<4;1,0>:ub 2:w
        sync.nop null {A@1}
        send.slm (8|M0) r64 r112 null:0 0x0 0x02100500 {$0}
        send.slm (8|M0) r65 r113 null:0 0x0 0x02100500 {$1}
        send.slm (8|M0) r66 r114 null:0 0x0 0x02100500 {$2}
        send.slm (8|M0) r67 r115 null:0 0x0 0x02100500 {$3}
        send.slm (8|M0) r68 r116 null:0 0x0 0x02100500 {$4}
        send.slm (8|M0) r69 r117 null:0 0x0 0x02100500 {$5}
        send.slm (8|M0) r70 r118 null:0 0x0 0x02100500 {$6}
        send.slm (8|M0) r71 r119 null:0 0x0 0x02100500 {$7}
        shl (8|M0) r120.0<1>:d r36.1<4;1,0>:ub 2:w
        shl (8|M0) r121.0<1>:d r36.3<4;1,0>:ub 2:w
        shl (8|M0) r122.0<1>:d r37.1<4;1,0>:ub 2:w
        shl (8|M0) r123.0<1>:d r37.3<4;1,0>:ub 2:w
        shl (8|M0) r124.0<1>:d r38.1<4;1,0>:ub 2:w
        shl (8|M0) r125.0<1>:d r38.3<4;1,0>:ub 2:w
        shl (8|M0) r126.0<1>:d r39.1<4;1,0>:ub 2:w
        shl (8|M0) r127.0<1>:d r39.3<4;1,0>:ub 2:w
        sync.nop null {A@1}
        sync.nop null {$0.dst}
        send.slm (8|M0) r72 r120 null:0 0x0 0x02100500 {$0}
        sync.nop null {$1.dst}
        send.slm (8|M0) r73 r121 null:0 0x0 0x02100500 {$1}
        sync.nop null {$2.dst}
        send.slm (8|M0) r74 r122 null:0 0x0 0x02100500 {$2}
        sync.nop null {$3.dst}
        send.slm (8|M0) r75 r123 null:0 0x0 0x02100500 {$3}
        sync.nop null {$4.dst}
        send.slm (8|M0) r76 r124 null:0 0x0 0x02100500 {$4}
        sync.nop null {$5.dst}
        send.slm (8|M0) r77 r125 null:0 0x0 0x02100500 {$5}
        sync.nop null {$6.dst}
        send.slm (8|M0) r78 r126 null:0 0x0 0x02100500 {$6}
        sync.nop null {$7.dst}
        send.slm (8|M0) r79 r127 null:0 0x0 0x02100500 {$7}
        sync.allwr ($0,$1,$2,$3,$4,$5,$6,$7)
        dpas.8x1 (8|M0) r104:f null:f r64:hf r82.0:hf {$0}
        dpas.8x1 (8|M0) r104:f r104:f r72:hf r83.0:hf {$0}
        sync.allwr ($0)
        mad (8|M0) r8.0<1>:f r8.0<1;0>:f r14.0<1;0>:f r104.0<1>:f
        sync.nop null {A@1}
// Channels 64..95
(W)     add3 (1|M0) r5.0<1>:d r3.0<0;0>:d r2.3<0;0>:d 2304:w
(W)     addc (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r42.0<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (1|M0) r44.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r5.1<1>:ud r44.0<0;1,0>:ud r42.1<0;1,0>:ud {I@1}
        sync.nop null {A@1}
(W)     send.ugm (1|M0) r32 r5 null:0 0x0 0x0280F580 {$10}
        sync.allrd ($10)
        shr (8|M0) r28.0<1>:ud r29.0<1;1,0>:ud 8:ud
        shr (8|M0) r26.0<1>:ud r31.0<1;1,0>:ud 4:ud
        shl (8|M0) r26.0<1>:ud r26.0<1;1,0>:ud 4:w {A@1}
        and (8|M0) r26.0<1>:ud r26.0<1;1,0>:ud 48:w {A@1}
        bfn.0xF8 (8|M0) r26.0<1>:ud r28.0<1;0>:ud r2.5<0;0>:ud r26.0<1>:ud {A@1}
        add (8|M0) r26.0<1>:d r26.0<1;1,0>:d -32:w {A@1}
        mov (8|M0) r14.0<1>:f r26.0<1;1,0>:d {A@1}
        mul (8|M0) r14.0<1>:f r30.0<1;1,0>:f r14.0<1;1,0>:f {A@1}
        sync.nop null {A@1}
        sync.allwr ($12)
        shl (8|M0) r112.0<1>:d r48.0<4;1,0>:ub 2:w
        shl (8|M0) r113.0<1>:d r48.2<4;1,0>:ub 2:w
        shl (8|M0) r114.0<1>:d r49.0<4;1,0>:ub 2:w
        shl (8|M0) r115.0<1>:d r49.2<4;1,0>:ub 2:w
        shl (8|M0) r116.0<1>:d r50.0<4;1,0>:ub 2:w
        shl (8|M0) r117.0<1>:d r50.2<4;1,0>:ub 2:w
        shl (8|M0) r118.0<1>:d r51.0<4;1,0>:ub 2:w
        shl (8|M0) r119.0<1>:d r51.2<4;1,0>:ub 2:w
        sync.nop null {A@1}
        send.slm (8|M0) r64 r112 null:0 0x0 0x02100500 {$0}
        send.slm (8|M0) r65 r113 null:0 0x0 0x02100500 {$1}
        send.slm (8|M0) r66 r114 null:0 0x0 0x02100500 {$2}
        send.slm (8|M0) r67 r115 null:0 0x0 0x02100500 {$3}
        send.slm (8|M0) r68 r116 null:0 0x0 0x02100500 {$4}
        send.slm (8|M0) r69 r117 null:0 0x0 0x02100500 {$5}
        send.slm (8|M0) r70 r118 null:0 0x0 0x02100500 {$6}
        send.slm (8|M0) r71 r119 null:0 0x0 0x02100500 {$7}
        shl (8|M0) r120.0<1>:d r48.1<4;1,0>:ub 2:w
        shl (8|M0) r121.0<1>:d r48.3<4;1,0>:ub 2:w
        shl (8|M0) r122.0<1>:d r49.1<4;1,0>:ub 2:w
        shl (8|M0) r123.0<1>:d r49.3<4;1,0>:ub 2:w
        shl (8|M0) r124.0<1>:d r50.1<4;1,0>:ub 2:w
        shl (8|M0) r125.0<1>:d r50.3<4;1,0>:ub 2:w
        shl (8|M0) r126.0<1>:d r51.1<4;1,0>:ub 2:w
        shl (8|M0) r127.0<1>:d r51.3<4;1,0>:ub 2:w
        sync.nop null {A@1}
        sync.nop null {$0.dst}
        send.slm (8|M0) r72 r120 null:0 0x0 0x02100500 {$0}
        sync.nop null {$1.dst}
        send.slm (8|M0) r73 r121 null:0 0x0 0x02100500 {$1}
        sync.nop null {$2.dst}
        send.slm (8|M0) r74 r122 null:0 0x0 0x02100500 {$2}
        sync.nop null {$3.dst}
        send.slm (8|M0) r75 r123 null:0 0x0 0x02100500 {$3}
        sync.nop null {$4.dst}
        send.slm (8|M0) r76 r124 null:0 0x0 0x02100500 {$4}
        sync.nop null {$5.dst}
        send.slm (8|M0) r77 r125 null:0 0x0 0x02100500 {$5}
        sync.nop null {$6.dst}
        send.slm (8|M0) r78 r126 null:0 0x0 0x02100500 {$6}
        sync.nop null {$7.dst}
        send.slm (8|M0) r79 r127 null:0 0x0 0x02100500 {$7}
        sync.allwr ($0,$1,$2,$3,$4,$5,$6,$7)
        dpas.8x1 (8|M0) r104:f null:f r64:hf r84.0:hf {$0}
        dpas.8x1 (8|M0) r104:f r104:f r72:hf r85.0:hf {$0}
        sync.allwr ($0)
        mad (8|M0) r8.0<1>:f r8.0<1;0>:f r14.0<1;0>:f r104.0<1>:f
        sync.nop null {A@1}
// Channels 96..127
        shr (8|M0) r28.0<1>:ud r29.0<1;1,0>:ud 12:ud
        shr (8|M0) r26.0<1>:ud r31.0<1;1,0>:ud 6:ud
        shl (8|M0) r26.0<1>:ud r26.0<1;1,0>:ud 4:w {A@1}
        and (8|M0) r26.0<1>:ud r26.0<1;1,0>:ud 48:w {A@1}
        bfn.0xF8 (8|M0) r26.0<1>:ud r28.0<1;0>:ud r2.5<0;0>:ud r26.0<1>:ud {A@1}
        add (8|M0) r26.0<1>:d r26.0<1;1,0>:d -32:w {A@1}
        mov (8|M0) r14.0<1>:f r26.0<1;1,0>:d {A@1}
        mul (8|M0) r14.0<1>:f r30.0<1;1,0>:f r14.0<1;1,0>:f {A@1}
        sync.nop null {A@1}
        shl (8|M0) r112.0<1>:d r52.0<4;1,0>:ub 2:w
        shl (8|M0) r113.0<1>:d r52.2<4;1,0>:ub 2:w
        shl (8|M0) r114.0<1>:d r53.0<4;1,0>:ub 2:w
        shl (8|M0) r115.0<1>:d r53.2<4;1,0>:ub 2:w
        shl (8|M0) r116.0<1>:d r54.0<4;1,0>:ub 2:w
        shl (8|M0) r117.0<1>:d r54.2<4;1,0>:ub 2:w
        shl (8|M0) r118.0<1>:d r55.0<4;1,0>:ub 2:w
        shl (8|M0) r119.0<1>:d r55.2<4;1,0>:ub 2:w
        sync.nop null {A@1}
        send.slm (8|M0) r64 r112 null:0 0x0 0x02100500 {$0}
        send.slm (8|M0) r65 r113 null:0 0x0 0x02100500 {$1}
        send.slm (8|M0) r66 r114 null:0 0x0 0x02100500 {$2}
        send.slm (8|M0) r67 r115 null:0 0x0 0x02100500 {$3}
        send.slm (8|M0) r68 r116 null:0 0x0 0x02100500 {$4}
        send.slm (8|M0) r69 r117 null:0 0x0 0x02100500 {$5}
        send.slm (8|M0) r70 r118 null:0 0x0 0x02100500 {$6}
        send.slm (8|M0) r71 r119 null:0 0x0 0x02100500 {$7}
        shl (8|M0) r120.0<1>:d r52.1<4;1,0>:ub 2:w
        shl (8|M0) r121.0<1>:d r52.3<4;1,0>:ub 2:w
        shl (8|M0) r122.0<1>:d r53.1<4;1,0>:ub 2:w
        shl (8|M0) r123.0<1>:d r53.3<4;1,0>:ub 2:w
        shl (8|M0) r124.0<1>:d r54.1<4;1,0>:ub 2:w
        shl (8|M0) r125.0<1>:d r54.3<4;1,0>:ub 2:w
        shl (8|M0) r126.0<1>:d r55.1<4;1,0>:ub 2:w
        shl (8|M0) r127.0<1>:d r55.3<4;1,0>:ub 2:w
        sync.nop null {A@1}
        sync.nop null {$0.dst}
        send.slm (8|M0) r72 r120 null:0 0x0 0x02100500 {$0}
        sync.nop null {$1.dst}
        send.slm (8|M0) r73 r121 null:0 0x0 0x02100500 {$1}
        sync.nop null {$2.dst}
        send.slm (8|M0) r74 r122 null:0 0x0 0x02100500 {$2}
        sync.nop null {$3.dst}
        send.slm (8|M0) r75 r123 null:0 0x0 0x02100500 {$3}
        sync.nop null {$4.dst}
        send.slm (8|M0) r76 r124 null:0 0x0 0x02100500 {$4}
        sync.nop null {$5.dst}
        send.slm (8|M0) r77 r125 null:0 0x0 0x02100500 {$5}
        sync.nop null {$6.dst}
        send.slm (8|M0) r78 r126 null:0 0x0 0x02100500 {$6}
        sync.nop null {$7.dst}
        send.slm (8|M0) r79 r127 null:0 0x0 0x02100500 {$7}
        sync.allwr ($0,$1,$2,$3,$4,$5,$6,$7)
        dpas.8x1 (8|M0) r104:f null:f r64:hf r86.0:hf {$0}
        dpas.8x1 (8|M0) r104:f r104:f r72:hf r87.0:hf {$0}
        sync.allwr ($0)
        mad (8|M0) r8.0<1>:f r8.0<1;0>:f r14.0<1;0>:f r104.0<1>:f
        sync.nop null {A@1}
// Channels 128..159
(W)     add3 (1|M0) r5.0<1>:d r3.0<0;0>:d r2.3<0;0>:d 3328:w
(W)     addc (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r42.0<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (1|M0) r44.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r5.1<1>:ud r44.0<0;1,0>:ud r42.1<0;1,0>:ud {I@1}
        sync.nop null {A@1}
(W)     send.ugm (1|M0) r48 r5 null:0 0x0 0x0280F580 {$12}
        sync.allrd ($12)
        shr (8|M0) r28.0<1>:ud r29.0<1;1,0>:ud 16:ud
        shr (8|M0) r26.0<1>:ud r31.0<1;1,0>:ud 8:ud
        shl (8|M0) r26.0<1>:ud r26.0<1;1,0>:ud 4:w {A@1}
        and (8|M0) r26.0<1>:ud r26.0<1;1,0>:ud 48:w {A@1}
        bfn.0xF8 (8|M0) r26.0<1>:ud r28.0<1;0>:ud r2.5<0;0>:ud r26.0<1>:ud {A@1}
        add (8|M0) r26.0<1>:d r26.0<1;1,0>:d -32:w {A@1}
        mov (8|M0) r14.0<1>:f r26.0<1;1,0>:d {A@1}
        mul (8|M0) r14.0<1>:f r30.0<1;1,0>:f r14.0<1;1,0>:f {A@1}
        sync.nop null {A@1}
        sync.allwr ($10)
        shl (8|M0) r112.0<1>:d r32.0<4;1,0>:ub 2:w
        shl (8|M0) r113.0<1>:d r32.2<4;1,0>:ub 2:w
        shl (8|M0) r114.0<1>:d r33.0<4;1,0>:ub 2:w
        shl (8|M0) r115.0<1>:d r33.2<4;1,0>:ub 2:w
        shl (8|M0) r116.0<1>:d r34.0<4;1,0>:ub 2:w
        shl (8|M0) r117.0<1>:d r34.2<4;1,0>:ub 2:w
        shl (8|M0) r118.0<1>:d r35.0<4;1,0>:ub 2:w
        shl (8|M0) r119.0<1>:d r35.2<4;1,0>:ub 2:w
        sync.nop null {A@1}
        send.slm (8|M0) r64 r112 null:0 0x0 0x02100500 {$0}
        send.slm (8|M0) r65 r113 null:0 0x0 0x02100500 {$1}
        send.slm (8|M0) r66 r114 null:0 0x0 0x02100500 {$2}
        send.slm (8|M0) r67 r115 null:0 0x0 0x02100500 {$3}
        send.slm (8|M0) r68 r116 null:0 0x0 0x02100500 {$4}
        send.slm (8|M0) r69 r117 null:0 0x0 0x02100500 {$5}
        send.slm (8|M0) r70 r118 null:0 0x0 0x02100500 {$6}
        send.slm (8|M0) r71 r119 null:0 0x0 0x02100500 {$7}
        shl (8|M0) r120.0<1>:d r32.1<4;1,0>:ub 2:w
        shl (8|M0) r121.0<1>:d r32.3<4;1,0>:ub 2:w
        shl (8|M0) r122.0<1>:d r33.1<4;1,0>:ub 2:w
        shl (8|M0) r123.0<1>:d r33.3<4;1,0>:ub 2:w
        shl (8|M0) r124.0<1>:d r34.1<4;1,0>:ub 2:w
        shl (8|M0) r125.0<1>:d r34.3<4;1,0>:ub 2:w
        shl (8|M0) r126.0<1>:d r35.1<4;1,0>:ub 2:w
        shl (8|M0) r127.0<1>:d r35.3<4;1,0>:ub 2:w
        sync.nop null {A@1}
        sync.nop null {$0.dst}
        send.slm (8|M0) r72 r120 null:0 0x0 0x02100500 {$0}
        sync.nop null {$1.dst}
        send.slm (8|M0) r73 r121 null:0 0x0 0x02100500 {$1}
        sync.nop null {$2.dst}
        send.slm (8|M0) r74 r122 null:0 0x0 0x02100500 {$2}
        sync.nop null {$3.dst}
        send.slm (8|M0) r75 r123 null:0 0x0 0x02100500 {$3}
        sync.nop null {$4.dst}
        send.slm (8|M0) r76 r124 null:0 0x0 0x02100500 {$4}
        sync.nop null {$5.dst}
        send.slm (8|M0) r77 r125 null:0 0x0 0x02100500 {$5}
        sync.nop null {$6.dst}
        send.slm (8|M0) r78 r126 null:0 0x0 0x02100500 {$6}
        sync.nop null {$7.dst}
        send.slm (8|M0) r79 r127 null:0 0x0 0x02100500 {$7}
        sync.allwr ($0,$1,$2,$3,$4,$5,$6,$7)
        dpas.8x1 (8|M0) r104:f null:f r64:hf r88.0:hf {$0}
        dpas.8x1 (8|M0) r104:f r104:f r72:hf r89.0:hf {$0}
        sync.allwr ($0)
        mad (8|M0) r8.0<1>:f r8.0<1;0>:f r14.0<1;0>:f r104.0<1>:f
        sync.nop null {A@1}
// Channels 160..191
        shr (8|M0) r28.0<1>:ud r29.0<1;1,0>:ud 20:ud
        shr (8|M0) r26.0<1>:ud r31.0<1;1,0>:ud 10:ud
        shl (8|M0) r26.0<1>:ud r26.0<1;1,0>:ud 4:w {A@1}
        and (8|M0) r26.0<1>:ud r26.0<1;1,0>:ud 48:w {A@1}
        bfn.0xF8 (8|M0) r26.0<1>:ud r28.0<1;0>:ud r2.5<0;0>:ud r26.0<1>:ud {A@1}
        add (8|M0) r26.0<1>:d r26.0<1;1,0>:d -32:w {A@1}
        mov (8|M0) r14.0<1>:f r26.0<1;1,0>:d {A@1}
        mul (8|M0) r14.0<1>:f r30.0<1;1,0>:f r14.0<1;1,0>:f {A@1}
        sync.nop null {A@1}
        shl (8|M0) r112.0<1>:d r36.0<4;1,0>:ub 2:w
        shl (8|M0) r113.0<1>:d r36.2<4;1,0>:ub 2:w
        shl (8|M0) r114.0<1>:d r37.0<4;1,0>:ub 2:w
        shl (8|M0) r115.0<1>:d r37.2<4;1,0>:ub 2:w
        shl (8|M0) r116.0<1>:d r38.0<4;1,0>:ub 2:w
        shl (8|M0) r117.0<1>:d r38.2<4;1,0>:ub 2:w
        shl (8|M0) r118.0<1>:d r39.0<4;1,0>:ub 2:w
        shl (8|M0) r119.0<1>:d r39.2<4;1,0>:ub 2:w
        sync.nop null {A@1}
        send.slm (8|M0) r64 r112 null:0 0x0 0x02100500 {$0}
        send.slm (8|M0) r65 r113 null:0 0x0 0x02100500 {$1}
        send.slm (8|M0) r66 r114 null:0 0x0 0x02100500 {$2}
        send.slm (8|M0) r67 r115 null:0 0x0 0x02100500 {$3}
        send.slm (8|M0) r68 r116 null:0 0x0 0x02100500 {$4}
        send.slm (8|M0) r69 r117 null:0 0x0 0x02100500 {$5}
        send.slm (8|M0) r70 r118 null:0 0x0 0x02100500 {$6}
        send.slm (8|M0) r71 r119 null:0 0x0 0x02100500 {$7}
        shl (8|M0) r120.0<1>:d r36.1<4;1,0>:ub 2:w
        shl (8|M0) r121.0<1>:d r36.3<4;1,0>:ub 2:w
        shl (8|M0) r122.0<1>:d r37.1<4;1,0>:ub 2:w
        shl (8|M0) r123.0<1>:d r37.3<4;1,0>:ub 2:w
        shl (8|M0) r124.0<1>:d r38.1<4;1,0>:ub 2:w
        shl (8|M0) r125.0<1>:d r38.3<4;1,0>:ub 2:w
        shl (8|M0) r126.0<1>:d r39.1<4;1,0>:ub 2:w
        shl (8|M0) r127.0<1>:d r39.3<4;1,0>:ub 2:w
        sync.nop null {A@1}
        sync.nop null {$0.dst}
        send.slm (8|M0) r72 r120 null:0 0x0 0x02100500 {$0}
        sync.nop null {$1.dst}
        send.slm (8|M0) r73 r121 null:0 0x0 0x02100500 {$1}
        sync.nop null {$2.dst}
        send.slm (8|M0) r74 r122 null:0 0x0 0x02100500 {$2}
        sync.nop null {$3.dst}
        send.slm (8|M0) r75 r123 null:0 0x0 0x02100500 {$3}
        sync.nop null {$4.dst}
        send.slm (8|M0) r76 r124 null:0 0x0 0x02100500 {$4}
        sync.nop null {$5.dst}
        send.slm (8|M0) r77 r125 null:0 0x0 0x02100500 {$5}
        sync.nop null {$6.dst}
        send.slm (8|M0) r78 r126 null:0 0x0 0x02100500 {$6}
        sync.nop null {$7.dst}
        send.slm (8|M0) r79 r127 null:0 0x0 0x02100500 {$7}
        sync.allwr ($0,$1,$2,$3,$4,$5,$6,$7)
        dpas.8x1 (8|M0) r104:f null:f r64:hf r90.0:hf {$0}
        dpas.8x1 (8|M0) r104:f r104:f r72:hf r91.0:hf {$0}
        sync.allwr ($0)
        mad (8|M0) r8.0<1>:f r8.0<1;0>:f r14.0<1;0>:f r104.0<1>:f
        sync.nop null {A@1}
// Channels 192..223
        shr (8|M0) r28.0<1>:ud r29.0<1;1,0>:ud 24:ud
        shr (8|M0) r26.0<1>:ud r31.0<1;1,0>:ud 12:ud
        shl (8|M0) r26.0<1>:ud r26.0<1;1,0>:ud 4:w {A@1}
        and (8|M0) r26.0<1>:ud r26.0<1;1,0>:ud 48:w {A@1}
        bfn.0xF8 (8|M0) r26.0<1>:ud r28.0<1;0>:ud r2.5<0;0>:ud r26.0<1>:ud {A@1}
        add (8|M0) r26.0<1>:d r26.0<1;1,0>:d -32:w {A@1}
        mov (8|M0) r14.0<1>:f r26.0<1;1,0>:d {A@1}
        mul (8|M0) r14.0<1>:f r30.0<1;1,0>:f r14.0<1;1,0>:f {A@1}
        sync.nop null {A@1}
        sync.allwr ($12)
// Fetch the next block while the last two dot products use r48..55.
// Retain d and high scales in r30 and r31, and the low scales in r29.
(W)     add (1|M0) r3.0<1>:ud r3.0<0;1,0>:ud 4352:w
(W)     add (1|M0) r2.4<1>:d r2.4<0;1,0>:d -1:w
(W)     cmp (8|M0) (gt)f0.1 null<1>:d r2.4<0;1,0>:d 0:w {A@1}
        sync.nop null {A@1}
(W&~f0.1) jmpi Ltail
(W)     addc (1|M0) r43.0<1>:ud r3.0<0;1,0>:ud r42.0<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (1|M0) r44.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r43.1<1>:ud r44.0<0;1,0>:ud r42.1<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r10 r43 null:0 0x0 0x0220D580 {A@1,$8}
(W)     add3 (1|M0) r5.0<1>:d r3.0<0;0>:d r2.3<0;0>:d 256:w
(W)     addc (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r42.0<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (1|M0) r44.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r5.1<1>:ud r44.0<0;1,0>:ud r42.1<0;1,0>:ud {I@1}
        sync.nop null {A@1}
(W)     send.ugm (1|M0) r32 r5 null:0 0x0 0x0280F580 {$10}
        sync.allrd ($10)
Ltail:
        shl (8|M0) r112.0<1>:d r48.0<4;1,0>:ub 2:w
        shl (8|M0) r113.0<1>:d r48.2<4;1,0>:ub 2:w
        shl (8|M0) r114.0<1>:d r49.0<4;1,0>:ub 2:w
        shl (8|M0) r115.0<1>:d r49.2<4;1,0>:ub 2:w
        shl (8|M0) r116.0<1>:d r50.0<4;1,0>:ub 2:w
        shl (8|M0) r117.0<1>:d r50.2<4;1,0>:ub 2:w
        shl (8|M0) r118.0<1>:d r51.0<4;1,0>:ub 2:w
        shl (8|M0) r119.0<1>:d r51.2<4;1,0>:ub 2:w
        sync.nop null {A@1}
        send.slm (8|M0) r64 r112 null:0 0x0 0x02100500 {$0}
        send.slm (8|M0) r65 r113 null:0 0x0 0x02100500 {$1}
        send.slm (8|M0) r66 r114 null:0 0x0 0x02100500 {$2}
        send.slm (8|M0) r67 r115 null:0 0x0 0x02100500 {$3}
        send.slm (8|M0) r68 r116 null:0 0x0 0x02100500 {$4}
        send.slm (8|M0) r69 r117 null:0 0x0 0x02100500 {$5}
        send.slm (8|M0) r70 r118 null:0 0x0 0x02100500 {$6}
        send.slm (8|M0) r71 r119 null:0 0x0 0x02100500 {$7}
        shl (8|M0) r120.0<1>:d r48.1<4;1,0>:ub 2:w
        shl (8|M0) r121.0<1>:d r48.3<4;1,0>:ub 2:w
        shl (8|M0) r122.0<1>:d r49.1<4;1,0>:ub 2:w
        shl (8|M0) r123.0<1>:d r49.3<4;1,0>:ub 2:w
        shl (8|M0) r124.0<1>:d r50.1<4;1,0>:ub 2:w
        shl (8|M0) r125.0<1>:d r50.3<4;1,0>:ub 2:w
        shl (8|M0) r126.0<1>:d r51.1<4;1,0>:ub 2:w
        shl (8|M0) r127.0<1>:d r51.3<4;1,0>:ub 2:w
        sync.nop null {A@1}
        sync.nop null {$0.dst}
        send.slm (8|M0) r72 r120 null:0 0x0 0x02100500 {$0}
        sync.nop null {$1.dst}
        send.slm (8|M0) r73 r121 null:0 0x0 0x02100500 {$1}
        sync.nop null {$2.dst}
        send.slm (8|M0) r74 r122 null:0 0x0 0x02100500 {$2}
        sync.nop null {$3.dst}
        send.slm (8|M0) r75 r123 null:0 0x0 0x02100500 {$3}
        sync.nop null {$4.dst}
        send.slm (8|M0) r76 r124 null:0 0x0 0x02100500 {$4}
        sync.nop null {$5.dst}
        send.slm (8|M0) r77 r125 null:0 0x0 0x02100500 {$5}
        sync.nop null {$6.dst}
        send.slm (8|M0) r78 r126 null:0 0x0 0x02100500 {$6}
        sync.nop null {$7.dst}
        send.slm (8|M0) r79 r127 null:0 0x0 0x02100500 {$7}
        sync.allwr ($0,$1,$2,$3,$4,$5,$6,$7)
        dpas.8x1 (8|M0) r104:f null:f r64:hf r92.0:hf {$0}
        dpas.8x1 (8|M0) r104:f r104:f r72:hf r93.0:hf {$0}
        sync.allwr ($0)
        mad (8|M0) r8.0<1>:f r8.0<1;0>:f r14.0<1;0>:f r104.0<1>:f
        sync.nop null {A@1}
// Channels 224..255
        shr (8|M0) r28.0<1>:ud r29.0<1;1,0>:ud 28:ud
        shr (8|M0) r26.0<1>:ud r31.0<1;1,0>:ud 14:ud
        shl (8|M0) r26.0<1>:ud r26.0<1;1,0>:ud 4:w {A@1}
        and (8|M0) r26.0<1>:ud r26.0<1;1,0>:ud 48:w {A@1}
        bfn.0xF8 (8|M0) r26.0<1>:ud r28.0<1;0>:ud r2.5<0;0>:ud r26.0<1>:ud {A@1}
        add (8|M0) r26.0<1>:d r26.0<1;1,0>:d -32:w {A@1}
        mov (8|M0) r14.0<1>:f r26.0<1;1,0>:d {A@1}
        mul (8|M0) r14.0<1>:f r30.0<1;1,0>:f r14.0<1;1,0>:f {A@1}
        sync.nop null {A@1}
        shl (8|M0) r112.0<1>:d r52.0<4;1,0>:ub 2:w
        shl (8|M0) r113.0<1>:d r52.2<4;1,0>:ub 2:w
        shl (8|M0) r114.0<1>:d r53.0<4;1,0>:ub 2:w
        shl (8|M0) r115.0<1>:d r53.2<4;1,0>:ub 2:w
        shl (8|M0) r116.0<1>:d r54.0<4;1,0>:ub 2:w
        shl (8|M0) r117.0<1>:d r54.2<4;1,0>:ub 2:w
        shl (8|M0) r118.0<1>:d r55.0<4;1,0>:ub 2:w
        shl (8|M0) r119.0<1>:d r55.2<4;1,0>:ub 2:w
        sync.nop null {A@1}
        send.slm (8|M0) r64 r112 null:0 0x0 0x02100500 {$0}
        send.slm (8|M0) r65 r113 null:0 0x0 0x02100500 {$1}
        send.slm (8|M0) r66 r114 null:0 0x0 0x02100500 {$2}
        send.slm (8|M0) r67 r115 null:0 0x0 0x02100500 {$3}
        send.slm (8|M0) r68 r116 null:0 0x0 0x02100500 {$4}
        send.slm (8|M0) r69 r117 null:0 0x0 0x02100500 {$5}
        send.slm (8|M0) r70 r118 null:0 0x0 0x02100500 {$6}
        send.slm (8|M0) r71 r119 null:0 0x0 0x02100500 {$7}
        shl (8|M0) r120.0<1>:d r52.1<4;1,0>:ub 2:w
        shl (8|M0) r121.0<1>:d r52.3<4;1,0>:ub 2:w
        shl (8|M0) r122.0<1>:d r53.1<4;1,0>:ub 2:w
        shl (8|M0) r123.0<1>:d r53.3<4;1,0>:ub 2:w
        shl (8|M0) r124.0<1>:d r54.1<4;1,0>:ub 2:w
        shl (8|M0) r125.0<1>:d r54.3<4;1,0>:ub 2:w
        shl (8|M0) r126.0<1>:d r55.1<4;1,0>:ub 2:w
        shl (8|M0) r127.0<1>:d r55.3<4;1,0>:ub 2:w
        sync.nop null {A@1}
        sync.nop null {$0.dst}
        send.slm (8|M0) r72 r120 null:0 0x0 0x02100500 {$0}
        sync.nop null {$1.dst}
        send.slm (8|M0) r73 r121 null:0 0x0 0x02100500 {$1}
        sync.nop null {$2.dst}
        send.slm (8|M0) r74 r122 null:0 0x0 0x02100500 {$2}
        sync.nop null {$3.dst}
        send.slm (8|M0) r75 r123 null:0 0x0 0x02100500 {$3}
        sync.nop null {$4.dst}
        send.slm (8|M0) r76 r124 null:0 0x0 0x02100500 {$4}
        sync.nop null {$5.dst}
        send.slm (8|M0) r77 r125 null:0 0x0 0x02100500 {$5}
        sync.nop null {$6.dst}
        send.slm (8|M0) r78 r126 null:0 0x0 0x02100500 {$6}
        sync.nop null {$7.dst}
        send.slm (8|M0) r79 r127 null:0 0x0 0x02100500 {$7}
        sync.allwr ($0,$1,$2,$3,$4,$5,$6,$7)
        dpas.8x1 (8|M0) r104:f null:f r64:hf r94.0:hf {$0}
        dpas.8x1 (8|M0) r104:f r104:f r72:hf r95.0:hf {$0}
        sync.allwr ($0)
        mad (8|M0) r8.0<1>:f r8.0<1;0>:f r14.0<1;0>:f r104.0<1>:f
        sync.nop null {A@1}
(W&f0.1) jmpi Lblock
// Paired subgroups share eight FP32 words at 1024 + subgroup*32.
// Native SIMD8 lane l uses consecutive word l, one word per bank.
(W)     and (1|M0) r3.0<1>:ud r2.2<0;1,0>:ud 3:ud
(W)     shl (1|M0) r3.0<1>:ud r3.0<0;1,0>:ud 5:w {A@1}
(W)     add (1|M0) r3.0<1>:ud r3.0<0;1,0>:ud 1024:w {A@1}
(W&~f1.0) jmpi Ljoin
(W)     send.slm (1|M0) null r3 r8:1 0x0 0x0200C504 {A@1,$0}
        sync.allrd ($0)
Ljoin:
(W)     send.slm (1|M0)          r88      r2      null:0  0x0            0x0210001F           {$9} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r87.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r87.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r88.0<1;1,0>:ud                  {$9.dst}
(W)     send.gtwy (1|M0)         null     r87     null:0  0x0            0x02000004           {A@2,$10} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W&f1.0) jmpi Lend
(W)     send.slm (1|M0) r9 r3 null:0 0x0 0x0210C500 {$2}
        mul (8|M0) r10.0<1>:f r8.0<1;1,0>:f -1.442695e+00:f
        sync.nop null {A@1}
        math.exp (8|M0) r11.0<1>:f r10.0<1;1,0>:f {$0}
        add (8|M0) r10.0<1>:f r11.0<1;1,0>:f 1.0:f {$0.dst}
        sync.nop null {A@1}
        math.inv (8|M0) r11.0<1>:f r10.0<1;1,0>:f {$0}
        mul (8|M0) r10.0<1>:f r8.0<1;1,0>:f r11.0<1;1,0>:f {$0.dst}
        sync.nop null {$2.dst}
        mul (8|M0) r10.0<1>:f r10.0<1;1,0>:f r9.0<1;1,0>:f {A@1}
        mov (8|M0) r11.0<1>:hf r10.0<1;1,0>:f {A@1}
(W)     addc (1|M0) r43.0<1>:ud r7.0<0;1,0>:ud r41.0<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (1|M0) r44.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r43.1<1>:ud r44.0<0;1,0>:ud r41.1<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r43 r11:1 0x0 0x0200B584 {A@1,$0}
Lend:
(W)     mov (8|M0) r127.0<1>:f r2.0<1;1,0>:f
(W)     send.gtwy (1|M0) null r127 null:0 0x0 0x02000010 {EOT,A@1}
