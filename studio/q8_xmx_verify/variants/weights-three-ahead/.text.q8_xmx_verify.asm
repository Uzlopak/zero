// One native SIMD8 subgroup per eight Q8_0 outputs. Lane l owns row
// 32*group + 8*subgroup + l. The eight DPAS results are token rows.
// 64-bit pointers instead of surfaces. Inline payload r1: words r1.0, weights r1.2, scales r1.4, k r1.6,
// n r1.7. y's pointer (r124.0) and live (r124.4) come with the cross-thread data, loaded into r124 ($15).
//
// The loop takes four steps (256 channels) a round, one block of code a step. The weights of a step are loaded
// three steps before it, the activations and token scales one step before, and the weight scales a round before:
//   weights   W0 r24,r32 ($0,$1)    W1 r128,r136 ($2,$3)    W2 r192,r200 ($4,$5)    W3 r208,r216 ($6,$7)
//   activs.   A r40,r56 ($8,$9)     B r144,r160 ($10,$11)
//   token sc. A r14 ($12)           B r178 ($13)
//   weight sc. next r228 ($14), copied to r224..r227 at the start of a round.
// A step's two dpas of the high bytes take its activation tokens, those of the low bytes its weight tokens,
// which are free once its data was waited for.
// Address payloads: r180 weights, r182 weights + 32, r184 weight scales, r186/r187 activations, r188 token
// scales; r189/r190 take low words and carries. r4 is the lane's weight offset of the next step to load,
// r6 its scale piece, r8/r10 the activation offsets and r7 the token scale offset.
L0:
(W)      or (1|M0) cr0.0<1>:ud cr0.0<0;1,0>:ud 0x4C0:uw {A@1}
        sync.nop null {Compacted,A@1}

(W)      mov (1|M0) r3.2<1>:ud r0.8<0;1,0>:ub
(W)      shl (1|M0) r3.3<1>:ud r0.1<0;1,0>:ud 2:w
(W)      add (1|M0) r3.4<1>:d r3.3<0;1,0>:d r3.2<0;1,0>:d {A@1}
(W)      shl (1|M0) r3.4<1>:ud r3.4<0;1,0>:ud 3:w {A@1}
(W)      cmp (8|M0) (lt)f1.0 null<1>:ud r3.4<0;1,0>:ud r1.7<0;1,0>:ud {A@1}
(W&~f1.0)jmpi Lend
// Rounds of 256 channels: k is a multiple of 256.
(W)     shr (1|M0) r3.5<1>:ud r1.6<0;1,0>:ud 8:w
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r3.5<0;1,0>:ud 0:ud {I@1}
(W&f0.0) jmpi Lend
// y's pointer and live, waited for after the loop.
(W)      mov (8|M0) r126.0<1>:ud 0x0:ud
(W)      and (1|M0) r126.2<1>:ud r0.0<0;1,0>:ud 0xFFFFFFC0:ud
(W)      add (1|M0) r126.2<1>:ud r126.2<0;1,0>:ud 0x0:ud {I@1}
(W)      send.dc0 (8|M0) r124 r126 null:0 0x0 0x022843FD {A@1,$15}

        mov (8|M0) r7.0<1>:w 0x76543210:v
// The eight rows share a tile: 128 bytes of weights and 16 bytes of scales a lane.
(W)     mul (1|M0) r105.0<1>:ud r3.4<0;1,0>:ud r1.12<0;1,0>:uw {A@1}
        shl (8|M0) r106.0<1>:ud r7.0<1;1,0>:uw 7:w
        shl (8|M0) r107.0<1>:ud r7.0<1;1,0>:uw 4:w
(W)     shr (1|M0) r105.1<1>:ud r105.0<0;1,0>:ud 4:w {I@3}
        add (8|M0) r106.0<1>:ud r106.0<1;1,0>:ud r105.0<0;1,0>:ud {I@3}
        add (8|M0) r107.0<1>:ud r107.0<1;1,0>:ud r105.1<0;1,0>:ud {I@2}
        mov (8|M0) r4.0<1>:ud r106.0<1;1,0>:ud {I@2}
        mov (8|M0) r6.0<1>:ud r107.0<1;1,0>:ud {I@2}
(W)     mov (1|M0) r7.0<1>:ud 0:ud
(W)     shl (1|M0) r3.6<1>:ud r3.4<0;1,0>:ud 2:w
(W)     shl (1|M0) r3.7<1>:ud r1.7<0;1,0>:ud 2:w
// The fixed eight-token pack begins with K bytes of FP32 scales. Each
// 32-channel block has 256 signed high bytes followed by 256 unsigned lows.
(W)     add (1|M0) r8.0<1>:ud r1.6<0;1,0>:ud 0:w
(W)     add (1|M0) r10.0<1>:ud r1.6<0;1,0>:ud 512:w
        mov (8|M0) r16.0<1>:f 0.0:f
        mov (8|M0) r17.0<1>:f 0.0:f
        mov (8|M0) r18.0<1>:f 0.0:f
        mov (8|M0) r19.0<1>:f 0.0:f
        mov (8|M0) r20.0<1>:f 0.0:f
        mov (8|M0) r21.0<1>:f 0.0:f
        mov (8|M0) r22.0<1>:f 0.0:f
        mov (8|M0) r23.0<1>:f 0.0:f
// Weights of step 0 to W0.
        add (8|M0) r5.0<1>:ud r4.0<1;1,0>:ud 32:w {A@1}
        addc (8|M0) r189.0<1>:ud r4.0<1;1,0>:ud r1.2<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r190.0<1>:ud acc0.0<1;1,0>:ud {I@1}
        add (8|M0) r190.0<1>:ud r190.0<1;1,0>:ud r1.3<0;1,0>:ud {I@1}
        mov (8|M0) r180.0<2>:ud r189.0<1;1,0>:ud {I@3}
        mov (8|M0) r180.1<2>:ud r190.0<1;1,0>:ud {I@2}
        addc (8|M0) r189.0<1>:ud r5.0<1;1,0>:ud r1.2<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r190.0<1>:ud acc0.0<1;1,0>:ud {I@1}
        add (8|M0) r190.0<1>:ud r190.0<1;1,0>:ud r1.3<0;1,0>:ud {I@1}
        mov (8|M0) r182.0<2>:ud r189.0<1;1,0>:ud {I@3}
        mov (8|M0) r182.1<2>:ud r190.0<1;1,0>:ud {I@2}
        add (8|M0) r4.0<1>:ud r4.0<1;1,0>:ud 64:w {A@1}
        sync.nop null {A@1}
        send.ugm (8|M0) r24 r180 null:0 0x0 0x04804580 {$0}
        send.ugm (8|M0) r32 r182 null:0 0x0 0x04804580 {$1}
        sync.allrd ($0,$1)
// Weights of step 1 to W1.
        add (8|M0) r5.0<1>:ud r4.0<1;1,0>:ud 32:w {A@1}
        addc (8|M0) r189.0<1>:ud r4.0<1;1,0>:ud r1.2<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r190.0<1>:ud acc0.0<1;1,0>:ud {I@1}
        add (8|M0) r190.0<1>:ud r190.0<1;1,0>:ud r1.3<0;1,0>:ud {I@1}
        mov (8|M0) r180.0<2>:ud r189.0<1;1,0>:ud {I@3}
        mov (8|M0) r180.1<2>:ud r190.0<1;1,0>:ud {I@2}
        addc (8|M0) r189.0<1>:ud r5.0<1;1,0>:ud r1.2<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r190.0<1>:ud acc0.0<1;1,0>:ud {I@1}
        add (8|M0) r190.0<1>:ud r190.0<1;1,0>:ud r1.3<0;1,0>:ud {I@1}
        mov (8|M0) r182.0<2>:ud r189.0<1;1,0>:ud {I@3}
        mov (8|M0) r182.1<2>:ud r190.0<1;1,0>:ud {I@2}
        add (8|M0) r4.0<1>:ud r4.0<1;1,0>:ud 960:w {A@1}
        sync.nop null {A@1}
        send.ugm (8|M0) r128 r180 null:0 0x0 0x04804580 {$2}
        send.ugm (8|M0) r136 r182 null:0 0x0 0x04804580 {$3}
        sync.allrd ($2,$3)
// Weights of step 2 to W2.
        add (8|M0) r5.0<1>:ud r4.0<1;1,0>:ud 32:w {A@1}
        addc (8|M0) r189.0<1>:ud r4.0<1;1,0>:ud r1.2<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r190.0<1>:ud acc0.0<1;1,0>:ud {I@1}
        add (8|M0) r190.0<1>:ud r190.0<1;1,0>:ud r1.3<0;1,0>:ud {I@1}
        mov (8|M0) r180.0<2>:ud r189.0<1;1,0>:ud {I@3}
        mov (8|M0) r180.1<2>:ud r190.0<1;1,0>:ud {I@2}
        addc (8|M0) r189.0<1>:ud r5.0<1;1,0>:ud r1.2<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r190.0<1>:ud acc0.0<1;1,0>:ud {I@1}
        add (8|M0) r190.0<1>:ud r190.0<1;1,0>:ud r1.3<0;1,0>:ud {I@1}
        mov (8|M0) r182.0<2>:ud r189.0<1;1,0>:ud {I@3}
        mov (8|M0) r182.1<2>:ud r190.0<1;1,0>:ud {I@2}
        add (8|M0) r4.0<1>:ud r4.0<1;1,0>:ud 64:w {A@1}
        sync.nop null {A@1}
        send.ugm (8|M0) r192 r180 null:0 0x0 0x04804580 {$4}
        send.ugm (8|M0) r200 r182 null:0 0x0 0x04804580 {$5}
// Weight scales of the first round.
        addc (8|M0) r189.0<1>:ud r6.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r190.0<1>:ud acc0.0<1;1,0>:ud {I@1}
        add (8|M0) r190.0<1>:ud r190.0<1;1,0>:ud r1.5<0;1,0>:ud {I@1}
        mov (8|M0) r184.0<2>:ud r189.0<1;1,0>:ud {I@3}
        mov (8|M0) r184.1<2>:ud r190.0<1;1,0>:ud {I@2}
        add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud 128:w {A@1}
        sync.nop null {A@1}
        send.ugm (8|M0) r228 r184 null:0 0x0 0x04403580 {$14}
// Activations and token scales of step 0 to A.
(W)     addc (1|M0) r186.0<1>:ud r8.0<0;1,0>:ud r1.0<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (1|M0) r190.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r186.1<1>:ud r190.0<0;1,0>:ud r1.1<0;1,0>:ud {I@1}
(W)     addc (1|M0) r187.0<1>:ud r10.0<0;1,0>:ud r1.0<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (1|M0) r190.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r187.1<1>:ud r190.0<0;1,0>:ud r1.1<0;1,0>:ud {I@1}
(W)     addc (1|M0) r188.0<1>:ud r7.0<0;1,0>:ud r1.0<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (1|M0) r190.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r188.1<1>:ud r190.0<0;1,0>:ud r1.1<0;1,0>:ud {I@1}
(W)     add (1|M0) r8.0<1>:ud r8.0<0;1,0>:ud 1024:w {A@1}
(W)     add (1|M0) r10.0<1>:ud r10.0<0;1,0>:ud 1024:w
(W)     add (1|M0) r7.0<1>:ud r7.0<0;1,0>:ud 64:w
        sync.nop null {A@1}
(W)     send.ugm (1|M0) r40 r186 null:0 0x0 0x0300F780 {$8}
(W)     send.ugm (1|M0) r56 r187 null:0 0x0 0x0300F780 {$9}
(W)     send.ugm (1|M0) r14 r188 null:0 0x0 0x0220D580 {$12}
Lround:
        sync.nop null {A@1}
// ---- Block 0: W0 and A. Loads weight scales of the next round, weights of step + 3 to W3, activations to B.
        sync.allrd ($4,$5,$8,$9,$12)
(W)     add (1|M0) r3.5<1>:d r3.5<0;1,0>:d -1:w {A@1}
(W)     cmp (8|M0) (eq)f0.1 null<1>:d r3.5<0;1,0>:d 0:w {A@1}
        sync.allwr ($14)
        mov (8|M0) r224.0<1>:ud r228.0<1;1,0>:ud {A@1}
        mov (8|M0) r225.0<1>:ud r229.0<1;1,0>:ud
        mov (8|M0) r226.0<1>:ud r230.0<1;1,0>:ud
        mov (8|M0) r227.0<1>:ud r231.0<1;1,0>:ud
        sync.nop null {A@1}
(W&f0.1) jmpi Lws0
        addc (8|M0) r189.0<1>:ud r6.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r190.0<1>:ud acc0.0<1;1,0>:ud {I@1}
        add (8|M0) r190.0<1>:ud r190.0<1;1,0>:ud r1.5<0;1,0>:ud {I@1}
        mov (8|M0) r184.0<2>:ud r189.0<1;1,0>:ud {I@3}
        mov (8|M0) r184.1<2>:ud r190.0<1;1,0>:ud {I@2}
        add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud 128:w {A@1}
        sync.nop null {A@1}
        send.ugm (8|M0) r228 r184 null:0 0x0 0x04403580 {$14}
Lws0:
        sync.nop null {A@1}
        add (8|M0) r5.0<1>:ud r4.0<1;1,0>:ud 32:w {A@1}
        addc (8|M0) r189.0<1>:ud r4.0<1;1,0>:ud r1.2<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r190.0<1>:ud acc0.0<1;1,0>:ud {I@1}
        add (8|M0) r190.0<1>:ud r190.0<1;1,0>:ud r1.3<0;1,0>:ud {I@1}
        mov (8|M0) r180.0<2>:ud r189.0<1;1,0>:ud {I@3}
        mov (8|M0) r180.1<2>:ud r190.0<1;1,0>:ud {I@2}
        addc (8|M0) r189.0<1>:ud r5.0<1;1,0>:ud r1.2<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r190.0<1>:ud acc0.0<1;1,0>:ud {I@1}
        add (8|M0) r190.0<1>:ud r190.0<1;1,0>:ud r1.3<0;1,0>:ud {I@1}
        mov (8|M0) r182.0<2>:ud r189.0<1;1,0>:ud {I@3}
        mov (8|M0) r182.1<2>:ud r190.0<1;1,0>:ud {I@2}
        add (8|M0) r4.0<1>:ud r4.0<1;1,0>:ud 960:w {A@1}
        sync.nop null {A@1}
        send.ugm (8|M0) r208 r180 null:0 0x0 0x04804580 {$6}
        send.ugm (8|M0) r216 r182 null:0 0x0 0x04804580 {$7}
(W)     addc (1|M0) r186.0<1>:ud r8.0<0;1,0>:ud r1.0<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (1|M0) r190.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r186.1<1>:ud r190.0<0;1,0>:ud r1.1<0;1,0>:ud {I@1}
(W)     addc (1|M0) r187.0<1>:ud r10.0<0;1,0>:ud r1.0<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (1|M0) r190.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r187.1<1>:ud r190.0<0;1,0>:ud r1.1<0;1,0>:ud {I@1}
(W)     addc (1|M0) r188.0<1>:ud r7.0<0;1,0>:ud r1.0<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (1|M0) r190.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r188.1<1>:ud r190.0<0;1,0>:ud r1.1<0;1,0>:ud {I@1}
(W)     add (1|M0) r8.0<1>:ud r8.0<0;1,0>:ud 1024:w {A@1}
(W)     add (1|M0) r10.0<1>:ud r10.0<0;1,0>:ud 1024:w
(W)     add (1|M0) r7.0<1>:ud r7.0<0;1,0>:ud 64:w
        sync.nop null {A@1}
(W)     send.ugm (1|M0) r144 r186 null:0 0x0 0x0300F780 {$10}
(W)     send.ugm (1|M0) r160 r187 null:0 0x0 0x0300F780 {$11}
(W)     send.ugm (1|M0) r178 r188 null:0 0x0 0x0220D580 {$13}
        sync.allwr ($0,$8)
        dpas.8x8 (8|M0) r72:d null:d r24:b r40.0:b {$8}
        sync.allwr ($1,$9)
        dpas.8x8 (8|M0) r80:d null:d r32:b r56.0:b {$9}
        sync.allwr ($12)
// Each lane reads one pair of consecutive FP16 weight scales. Match
// prefill by multiplying scales before the FP32 FMA, in block order.
        mov (8|M0) r104.0<1>:uw r224.0<2;1,0>:uw {A@1}
        mov (8|M0) r13.0<1>:f r104.0<1;1,0>:hf {A@1}
        sync.allwr ($8)
        shl (8|M0) r72.0<1>:d r72.0<1;1,0>:d 8:w
        shl (8|M0) r73.0<1>:d r73.0<1;1,0>:d 8:w
        shl (8|M0) r74.0<1>:d r74.0<1;1,0>:d 8:w
        shl (8|M0) r75.0<1>:d r75.0<1;1,0>:d 8:w
        shl (8|M0) r76.0<1>:d r76.0<1;1,0>:d 8:w
        shl (8|M0) r77.0<1>:d r77.0<1;1,0>:d 8:w
        shl (8|M0) r78.0<1>:d r78.0<1;1,0>:d 8:w
        shl (8|M0) r79.0<1>:d r79.0<1;1,0>:d 8:w
        sync.nop null {A@1}
        dpas.8x8 (8|M0) r72:d r72:d r24:b r48.0:ub {$0}
        mul (8|M0) r88.0<1>:f r14.0<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r89.0<1>:f r14.1<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r90.0<1>:f r14.2<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r91.0<1>:f r14.3<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r92.0<1>:f r14.4<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r93.0<1>:f r14.5<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r94.0<1>:f r14.6<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r95.0<1>:f r14.7<0;1,0>:f r13.0<1;1,0>:f
        mov (8|M0) r104.0<1>:uw r224.1<2;1,0>:uw
        mov (8|M0) r13.0<1>:f r104.0<1;1,0>:hf {A@1}
        sync.allwr ($9)
        shl (8|M0) r80.0<1>:d r80.0<1;1,0>:d 8:w
        shl (8|M0) r81.0<1>:d r81.0<1;1,0>:d 8:w
        shl (8|M0) r82.0<1>:d r82.0<1;1,0>:d 8:w
        shl (8|M0) r83.0<1>:d r83.0<1;1,0>:d 8:w
        shl (8|M0) r84.0<1>:d r84.0<1;1,0>:d 8:w
        shl (8|M0) r85.0<1>:d r85.0<1;1,0>:d 8:w
        shl (8|M0) r86.0<1>:d r86.0<1;1,0>:d 8:w
        shl (8|M0) r87.0<1>:d r87.0<1;1,0>:d 8:w
        sync.nop null {A@1}
        dpas.8x8 (8|M0) r80:d r80:d r32:b r64.0:ub {$1}
        mul (8|M0) r96.0<1>:f r15.0<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r97.0<1>:f r15.1<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r98.0<1>:f r15.2<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r99.0<1>:f r15.3<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r100.0<1>:f r15.4<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r101.0<1>:f r15.5<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r102.0<1>:f r15.6<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r103.0<1>:f r15.7<0;1,0>:f r13.0<1;1,0>:f
        sync.allwr ($0)
        mov (8|M0) r72.0<1>:f r72.0<1;1,0>:d
        mov (8|M0) r73.0<1>:f r73.0<1;1,0>:d
        mov (8|M0) r74.0<1>:f r74.0<1;1,0>:d
        mov (8|M0) r75.0<1>:f r75.0<1;1,0>:d
        mov (8|M0) r76.0<1>:f r76.0<1;1,0>:d
        mov (8|M0) r77.0<1>:f r77.0<1;1,0>:d
        mov (8|M0) r78.0<1>:f r78.0<1;1,0>:d
        mov (8|M0) r79.0<1>:f r79.0<1;1,0>:d
        sync.nop null {A@1}
        mad (8|M0) r16.0<1>:f r16.0<1;0>:f r88.0<1;0>:f r72.0<1>:f
        mad (8|M0) r17.0<1>:f r17.0<1;0>:f r89.0<1;0>:f r73.0<1>:f
        mad (8|M0) r18.0<1>:f r18.0<1;0>:f r90.0<1;0>:f r74.0<1>:f
        mad (8|M0) r19.0<1>:f r19.0<1;0>:f r91.0<1;0>:f r75.0<1>:f
        mad (8|M0) r20.0<1>:f r20.0<1;0>:f r92.0<1;0>:f r76.0<1>:f
        mad (8|M0) r21.0<1>:f r21.0<1;0>:f r93.0<1;0>:f r77.0<1>:f
        mad (8|M0) r22.0<1>:f r22.0<1;0>:f r94.0<1;0>:f r78.0<1>:f
        mad (8|M0) r23.0<1>:f r23.0<1;0>:f r95.0<1;0>:f r79.0<1>:f
        sync.allwr ($1)
        mov (8|M0) r80.0<1>:f r80.0<1;1,0>:d
        mov (8|M0) r81.0<1>:f r81.0<1;1,0>:d
        mov (8|M0) r82.0<1>:f r82.0<1;1,0>:d
        mov (8|M0) r83.0<1>:f r83.0<1;1,0>:d
        mov (8|M0) r84.0<1>:f r84.0<1;1,0>:d
        mov (8|M0) r85.0<1>:f r85.0<1;1,0>:d
        mov (8|M0) r86.0<1>:f r86.0<1;1,0>:d
        mov (8|M0) r87.0<1>:f r87.0<1;1,0>:d
        sync.nop null {A@1}
        mad (8|M0) r16.0<1>:f r16.0<1;0>:f r96.0<1;0>:f r80.0<1>:f
        mad (8|M0) r17.0<1>:f r17.0<1;0>:f r97.0<1;0>:f r81.0<1>:f
        mad (8|M0) r18.0<1>:f r18.0<1;0>:f r98.0<1;0>:f r82.0<1>:f
        mad (8|M0) r19.0<1>:f r19.0<1;0>:f r99.0<1;0>:f r83.0<1>:f
        mad (8|M0) r20.0<1>:f r20.0<1;0>:f r100.0<1;0>:f r84.0<1>:f
        mad (8|M0) r21.0<1>:f r21.0<1;0>:f r101.0<1;0>:f r85.0<1>:f
        mad (8|M0) r22.0<1>:f r22.0<1;0>:f r102.0<1;0>:f r86.0<1>:f
        mad (8|M0) r23.0<1>:f r23.0<1;0>:f r103.0<1;0>:f r87.0<1>:f
// ---- Block 1: W1 and B. Loads weights to W0 (not in the last round) and activations to A.
        sync.allrd ($6,$7,$10,$11,$13)
(W&f0.1) jmpi Lw1
        add (8|M0) r5.0<1>:ud r4.0<1;1,0>:ud 32:w {A@1}
        addc (8|M0) r189.0<1>:ud r4.0<1;1,0>:ud r1.2<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r190.0<1>:ud acc0.0<1;1,0>:ud {I@1}
        add (8|M0) r190.0<1>:ud r190.0<1;1,0>:ud r1.3<0;1,0>:ud {I@1}
        mov (8|M0) r180.0<2>:ud r189.0<1;1,0>:ud {I@3}
        mov (8|M0) r180.1<2>:ud r190.0<1;1,0>:ud {I@2}
        addc (8|M0) r189.0<1>:ud r5.0<1;1,0>:ud r1.2<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r190.0<1>:ud acc0.0<1;1,0>:ud {I@1}
        add (8|M0) r190.0<1>:ud r190.0<1;1,0>:ud r1.3<0;1,0>:ud {I@1}
        mov (8|M0) r182.0<2>:ud r189.0<1;1,0>:ud {I@3}
        mov (8|M0) r182.1<2>:ud r190.0<1;1,0>:ud {I@2}
        add (8|M0) r4.0<1>:ud r4.0<1;1,0>:ud 64:w {A@1}
        sync.nop null {A@1}
        send.ugm (8|M0) r24 r180 null:0 0x0 0x04804580 {$0}
        send.ugm (8|M0) r32 r182 null:0 0x0 0x04804580 {$1}
Lw1:
        sync.nop null {A@1}
(W)     addc (1|M0) r186.0<1>:ud r8.0<0;1,0>:ud r1.0<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (1|M0) r190.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r186.1<1>:ud r190.0<0;1,0>:ud r1.1<0;1,0>:ud {I@1}
(W)     addc (1|M0) r187.0<1>:ud r10.0<0;1,0>:ud r1.0<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (1|M0) r190.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r187.1<1>:ud r190.0<0;1,0>:ud r1.1<0;1,0>:ud {I@1}
(W)     addc (1|M0) r188.0<1>:ud r7.0<0;1,0>:ud r1.0<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (1|M0) r190.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r188.1<1>:ud r190.0<0;1,0>:ud r1.1<0;1,0>:ud {I@1}
(W)     add (1|M0) r8.0<1>:ud r8.0<0;1,0>:ud 1024:w {A@1}
(W)     add (1|M0) r10.0<1>:ud r10.0<0;1,0>:ud 1024:w
(W)     add (1|M0) r7.0<1>:ud r7.0<0;1,0>:ud 64:w
        sync.nop null {A@1}
(W)     send.ugm (1|M0) r40 r186 null:0 0x0 0x0300F780 {$8}
(W)     send.ugm (1|M0) r56 r187 null:0 0x0 0x0300F780 {$9}
(W)     send.ugm (1|M0) r14 r188 null:0 0x0 0x0220D580 {$12}
        sync.allwr ($2,$10)
        dpas.8x8 (8|M0) r72:d null:d r128:b r144.0:b {$10}
        sync.allwr ($3,$11)
        dpas.8x8 (8|M0) r80:d null:d r136:b r160.0:b {$11}
        sync.allwr ($13)
        mov (8|M0) r104.0<1>:uw r225.0<2;1,0>:uw {A@1}
        mov (8|M0) r13.0<1>:f r104.0<1;1,0>:hf {A@1}
        sync.allwr ($10)
        shl (8|M0) r72.0<1>:d r72.0<1;1,0>:d 8:w
        shl (8|M0) r73.0<1>:d r73.0<1;1,0>:d 8:w
        shl (8|M0) r74.0<1>:d r74.0<1;1,0>:d 8:w
        shl (8|M0) r75.0<1>:d r75.0<1;1,0>:d 8:w
        shl (8|M0) r76.0<1>:d r76.0<1;1,0>:d 8:w
        shl (8|M0) r77.0<1>:d r77.0<1;1,0>:d 8:w
        shl (8|M0) r78.0<1>:d r78.0<1;1,0>:d 8:w
        shl (8|M0) r79.0<1>:d r79.0<1;1,0>:d 8:w
        sync.nop null {A@1}
        dpas.8x8 (8|M0) r72:d r72:d r128:b r152.0:ub {$2}
        mul (8|M0) r88.0<1>:f r178.0<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r89.0<1>:f r178.1<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r90.0<1>:f r178.2<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r91.0<1>:f r178.3<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r92.0<1>:f r178.4<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r93.0<1>:f r178.5<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r94.0<1>:f r178.6<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r95.0<1>:f r178.7<0;1,0>:f r13.0<1;1,0>:f
        mov (8|M0) r104.0<1>:uw r225.1<2;1,0>:uw
        mov (8|M0) r13.0<1>:f r104.0<1;1,0>:hf {A@1}
        sync.allwr ($11)
        shl (8|M0) r80.0<1>:d r80.0<1;1,0>:d 8:w
        shl (8|M0) r81.0<1>:d r81.0<1;1,0>:d 8:w
        shl (8|M0) r82.0<1>:d r82.0<1;1,0>:d 8:w
        shl (8|M0) r83.0<1>:d r83.0<1;1,0>:d 8:w
        shl (8|M0) r84.0<1>:d r84.0<1;1,0>:d 8:w
        shl (8|M0) r85.0<1>:d r85.0<1;1,0>:d 8:w
        shl (8|M0) r86.0<1>:d r86.0<1;1,0>:d 8:w
        shl (8|M0) r87.0<1>:d r87.0<1;1,0>:d 8:w
        sync.nop null {A@1}
        dpas.8x8 (8|M0) r80:d r80:d r136:b r168.0:ub {$3}
        mul (8|M0) r96.0<1>:f r179.0<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r97.0<1>:f r179.1<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r98.0<1>:f r179.2<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r99.0<1>:f r179.3<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r100.0<1>:f r179.4<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r101.0<1>:f r179.5<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r102.0<1>:f r179.6<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r103.0<1>:f r179.7<0;1,0>:f r13.0<1;1,0>:f
        sync.allwr ($2)
        mov (8|M0) r72.0<1>:f r72.0<1;1,0>:d
        mov (8|M0) r73.0<1>:f r73.0<1;1,0>:d
        mov (8|M0) r74.0<1>:f r74.0<1;1,0>:d
        mov (8|M0) r75.0<1>:f r75.0<1;1,0>:d
        mov (8|M0) r76.0<1>:f r76.0<1;1,0>:d
        mov (8|M0) r77.0<1>:f r77.0<1;1,0>:d
        mov (8|M0) r78.0<1>:f r78.0<1;1,0>:d
        mov (8|M0) r79.0<1>:f r79.0<1;1,0>:d
        sync.nop null {A@1}
        mad (8|M0) r16.0<1>:f r16.0<1;0>:f r88.0<1;0>:f r72.0<1>:f
        mad (8|M0) r17.0<1>:f r17.0<1;0>:f r89.0<1;0>:f r73.0<1>:f
        mad (8|M0) r18.0<1>:f r18.0<1;0>:f r90.0<1;0>:f r74.0<1>:f
        mad (8|M0) r19.0<1>:f r19.0<1;0>:f r91.0<1;0>:f r75.0<1>:f
        mad (8|M0) r20.0<1>:f r20.0<1;0>:f r92.0<1;0>:f r76.0<1>:f
        mad (8|M0) r21.0<1>:f r21.0<1;0>:f r93.0<1;0>:f r77.0<1>:f
        mad (8|M0) r22.0<1>:f r22.0<1;0>:f r94.0<1;0>:f r78.0<1>:f
        mad (8|M0) r23.0<1>:f r23.0<1;0>:f r95.0<1;0>:f r79.0<1>:f
        sync.allwr ($3)
        mov (8|M0) r80.0<1>:f r80.0<1;1,0>:d
        mov (8|M0) r81.0<1>:f r81.0<1;1,0>:d
        mov (8|M0) r82.0<1>:f r82.0<1;1,0>:d
        mov (8|M0) r83.0<1>:f r83.0<1;1,0>:d
        mov (8|M0) r84.0<1>:f r84.0<1;1,0>:d
        mov (8|M0) r85.0<1>:f r85.0<1;1,0>:d
        mov (8|M0) r86.0<1>:f r86.0<1;1,0>:d
        mov (8|M0) r87.0<1>:f r87.0<1;1,0>:d
        sync.nop null {A@1}
        mad (8|M0) r16.0<1>:f r16.0<1;0>:f r96.0<1;0>:f r80.0<1>:f
        mad (8|M0) r17.0<1>:f r17.0<1;0>:f r97.0<1;0>:f r81.0<1>:f
        mad (8|M0) r18.0<1>:f r18.0<1;0>:f r98.0<1;0>:f r82.0<1>:f
        mad (8|M0) r19.0<1>:f r19.0<1;0>:f r99.0<1;0>:f r83.0<1>:f
        mad (8|M0) r20.0<1>:f r20.0<1;0>:f r100.0<1;0>:f r84.0<1>:f
        mad (8|M0) r21.0<1>:f r21.0<1;0>:f r101.0<1;0>:f r85.0<1>:f
        mad (8|M0) r22.0<1>:f r22.0<1;0>:f r102.0<1;0>:f r86.0<1>:f
        mad (8|M0) r23.0<1>:f r23.0<1;0>:f r103.0<1;0>:f r87.0<1>:f
// ---- Block 2: W2 and A. Loads weights to W1 (not in the last round) and activations to B.
        sync.allrd ($0,$1,$8,$9,$12)
(W&f0.1) jmpi Lw2
        add (8|M0) r5.0<1>:ud r4.0<1;1,0>:ud 32:w {A@1}
        addc (8|M0) r189.0<1>:ud r4.0<1;1,0>:ud r1.2<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r190.0<1>:ud acc0.0<1;1,0>:ud {I@1}
        add (8|M0) r190.0<1>:ud r190.0<1;1,0>:ud r1.3<0;1,0>:ud {I@1}
        mov (8|M0) r180.0<2>:ud r189.0<1;1,0>:ud {I@3}
        mov (8|M0) r180.1<2>:ud r190.0<1;1,0>:ud {I@2}
        addc (8|M0) r189.0<1>:ud r5.0<1;1,0>:ud r1.2<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r190.0<1>:ud acc0.0<1;1,0>:ud {I@1}
        add (8|M0) r190.0<1>:ud r190.0<1;1,0>:ud r1.3<0;1,0>:ud {I@1}
        mov (8|M0) r182.0<2>:ud r189.0<1;1,0>:ud {I@3}
        mov (8|M0) r182.1<2>:ud r190.0<1;1,0>:ud {I@2}
        add (8|M0) r4.0<1>:ud r4.0<1;1,0>:ud 960:w {A@1}
        sync.nop null {A@1}
        send.ugm (8|M0) r128 r180 null:0 0x0 0x04804580 {$2}
        send.ugm (8|M0) r136 r182 null:0 0x0 0x04804580 {$3}
Lw2:
        sync.nop null {A@1}
(W)     addc (1|M0) r186.0<1>:ud r8.0<0;1,0>:ud r1.0<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (1|M0) r190.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r186.1<1>:ud r190.0<0;1,0>:ud r1.1<0;1,0>:ud {I@1}
(W)     addc (1|M0) r187.0<1>:ud r10.0<0;1,0>:ud r1.0<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (1|M0) r190.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r187.1<1>:ud r190.0<0;1,0>:ud r1.1<0;1,0>:ud {I@1}
(W)     addc (1|M0) r188.0<1>:ud r7.0<0;1,0>:ud r1.0<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (1|M0) r190.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r188.1<1>:ud r190.0<0;1,0>:ud r1.1<0;1,0>:ud {I@1}
(W)     add (1|M0) r8.0<1>:ud r8.0<0;1,0>:ud 1024:w {A@1}
(W)     add (1|M0) r10.0<1>:ud r10.0<0;1,0>:ud 1024:w
(W)     add (1|M0) r7.0<1>:ud r7.0<0;1,0>:ud 64:w
        sync.nop null {A@1}
(W)     send.ugm (1|M0) r144 r186 null:0 0x0 0x0300F780 {$10}
(W)     send.ugm (1|M0) r160 r187 null:0 0x0 0x0300F780 {$11}
(W)     send.ugm (1|M0) r178 r188 null:0 0x0 0x0220D580 {$13}
        sync.allwr ($4,$8)
        dpas.8x8 (8|M0) r72:d null:d r192:b r40.0:b {$8}
        sync.allwr ($5,$9)
        dpas.8x8 (8|M0) r80:d null:d r200:b r56.0:b {$9}
        sync.allwr ($12)
        mov (8|M0) r104.0<1>:uw r226.0<2;1,0>:uw {A@1}
        mov (8|M0) r13.0<1>:f r104.0<1;1,0>:hf {A@1}
        sync.allwr ($8)
        shl (8|M0) r72.0<1>:d r72.0<1;1,0>:d 8:w
        shl (8|M0) r73.0<1>:d r73.0<1;1,0>:d 8:w
        shl (8|M0) r74.0<1>:d r74.0<1;1,0>:d 8:w
        shl (8|M0) r75.0<1>:d r75.0<1;1,0>:d 8:w
        shl (8|M0) r76.0<1>:d r76.0<1;1,0>:d 8:w
        shl (8|M0) r77.0<1>:d r77.0<1;1,0>:d 8:w
        shl (8|M0) r78.0<1>:d r78.0<1;1,0>:d 8:w
        shl (8|M0) r79.0<1>:d r79.0<1;1,0>:d 8:w
        sync.nop null {A@1}
        dpas.8x8 (8|M0) r72:d r72:d r192:b r48.0:ub {$4}
        mul (8|M0) r88.0<1>:f r14.0<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r89.0<1>:f r14.1<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r90.0<1>:f r14.2<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r91.0<1>:f r14.3<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r92.0<1>:f r14.4<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r93.0<1>:f r14.5<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r94.0<1>:f r14.6<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r95.0<1>:f r14.7<0;1,0>:f r13.0<1;1,0>:f
        mov (8|M0) r104.0<1>:uw r226.1<2;1,0>:uw
        mov (8|M0) r13.0<1>:f r104.0<1;1,0>:hf {A@1}
        sync.allwr ($9)
        shl (8|M0) r80.0<1>:d r80.0<1;1,0>:d 8:w
        shl (8|M0) r81.0<1>:d r81.0<1;1,0>:d 8:w
        shl (8|M0) r82.0<1>:d r82.0<1;1,0>:d 8:w
        shl (8|M0) r83.0<1>:d r83.0<1;1,0>:d 8:w
        shl (8|M0) r84.0<1>:d r84.0<1;1,0>:d 8:w
        shl (8|M0) r85.0<1>:d r85.0<1;1,0>:d 8:w
        shl (8|M0) r86.0<1>:d r86.0<1;1,0>:d 8:w
        shl (8|M0) r87.0<1>:d r87.0<1;1,0>:d 8:w
        sync.nop null {A@1}
        dpas.8x8 (8|M0) r80:d r80:d r200:b r64.0:ub {$5}
        mul (8|M0) r96.0<1>:f r15.0<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r97.0<1>:f r15.1<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r98.0<1>:f r15.2<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r99.0<1>:f r15.3<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r100.0<1>:f r15.4<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r101.0<1>:f r15.5<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r102.0<1>:f r15.6<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r103.0<1>:f r15.7<0;1,0>:f r13.0<1;1,0>:f
        sync.allwr ($4)
        mov (8|M0) r72.0<1>:f r72.0<1;1,0>:d
        mov (8|M0) r73.0<1>:f r73.0<1;1,0>:d
        mov (8|M0) r74.0<1>:f r74.0<1;1,0>:d
        mov (8|M0) r75.0<1>:f r75.0<1;1,0>:d
        mov (8|M0) r76.0<1>:f r76.0<1;1,0>:d
        mov (8|M0) r77.0<1>:f r77.0<1;1,0>:d
        mov (8|M0) r78.0<1>:f r78.0<1;1,0>:d
        mov (8|M0) r79.0<1>:f r79.0<1;1,0>:d
        sync.nop null {A@1}
        mad (8|M0) r16.0<1>:f r16.0<1;0>:f r88.0<1;0>:f r72.0<1>:f
        mad (8|M0) r17.0<1>:f r17.0<1;0>:f r89.0<1;0>:f r73.0<1>:f
        mad (8|M0) r18.0<1>:f r18.0<1;0>:f r90.0<1;0>:f r74.0<1>:f
        mad (8|M0) r19.0<1>:f r19.0<1;0>:f r91.0<1;0>:f r75.0<1>:f
        mad (8|M0) r20.0<1>:f r20.0<1;0>:f r92.0<1;0>:f r76.0<1>:f
        mad (8|M0) r21.0<1>:f r21.0<1;0>:f r93.0<1;0>:f r77.0<1>:f
        mad (8|M0) r22.0<1>:f r22.0<1;0>:f r94.0<1;0>:f r78.0<1>:f
        mad (8|M0) r23.0<1>:f r23.0<1;0>:f r95.0<1;0>:f r79.0<1>:f
        sync.allwr ($5)
        mov (8|M0) r80.0<1>:f r80.0<1;1,0>:d
        mov (8|M0) r81.0<1>:f r81.0<1;1,0>:d
        mov (8|M0) r82.0<1>:f r82.0<1;1,0>:d
        mov (8|M0) r83.0<1>:f r83.0<1;1,0>:d
        mov (8|M0) r84.0<1>:f r84.0<1;1,0>:d
        mov (8|M0) r85.0<1>:f r85.0<1;1,0>:d
        mov (8|M0) r86.0<1>:f r86.0<1;1,0>:d
        mov (8|M0) r87.0<1>:f r87.0<1;1,0>:d
        sync.nop null {A@1}
        mad (8|M0) r16.0<1>:f r16.0<1;0>:f r96.0<1;0>:f r80.0<1>:f
        mad (8|M0) r17.0<1>:f r17.0<1;0>:f r97.0<1;0>:f r81.0<1>:f
        mad (8|M0) r18.0<1>:f r18.0<1;0>:f r98.0<1;0>:f r82.0<1>:f
        mad (8|M0) r19.0<1>:f r19.0<1;0>:f r99.0<1;0>:f r83.0<1>:f
        mad (8|M0) r20.0<1>:f r20.0<1;0>:f r100.0<1;0>:f r84.0<1>:f
        mad (8|M0) r21.0<1>:f r21.0<1;0>:f r101.0<1;0>:f r85.0<1>:f
        mad (8|M0) r22.0<1>:f r22.0<1;0>:f r102.0<1;0>:f r86.0<1>:f
        mad (8|M0) r23.0<1>:f r23.0<1;0>:f r103.0<1;0>:f r87.0<1>:f
// ---- Block 3: W3 and B. Loads weights to W2 and activations to A, neither in the last round.
        sync.allrd ($2,$3,$10,$11,$13)
(W&f0.1) jmpi Lw3
        add (8|M0) r5.0<1>:ud r4.0<1;1,0>:ud 32:w {A@1}
        addc (8|M0) r189.0<1>:ud r4.0<1;1,0>:ud r1.2<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r190.0<1>:ud acc0.0<1;1,0>:ud {I@1}
        add (8|M0) r190.0<1>:ud r190.0<1;1,0>:ud r1.3<0;1,0>:ud {I@1}
        mov (8|M0) r180.0<2>:ud r189.0<1;1,0>:ud {I@3}
        mov (8|M0) r180.1<2>:ud r190.0<1;1,0>:ud {I@2}
        addc (8|M0) r189.0<1>:ud r5.0<1;1,0>:ud r1.2<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r190.0<1>:ud acc0.0<1;1,0>:ud {I@1}
        add (8|M0) r190.0<1>:ud r190.0<1;1,0>:ud r1.3<0;1,0>:ud {I@1}
        mov (8|M0) r182.0<2>:ud r189.0<1;1,0>:ud {I@3}
        mov (8|M0) r182.1<2>:ud r190.0<1;1,0>:ud {I@2}
        add (8|M0) r4.0<1>:ud r4.0<1;1,0>:ud 64:w {A@1}
        sync.nop null {A@1}
        send.ugm (8|M0) r192 r180 null:0 0x0 0x04804580 {$4}
        send.ugm (8|M0) r200 r182 null:0 0x0 0x04804580 {$5}
(W)     addc (1|M0) r186.0<1>:ud r8.0<0;1,0>:ud r1.0<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (1|M0) r190.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r186.1<1>:ud r190.0<0;1,0>:ud r1.1<0;1,0>:ud {I@1}
(W)     addc (1|M0) r187.0<1>:ud r10.0<0;1,0>:ud r1.0<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (1|M0) r190.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r187.1<1>:ud r190.0<0;1,0>:ud r1.1<0;1,0>:ud {I@1}
(W)     addc (1|M0) r188.0<1>:ud r7.0<0;1,0>:ud r1.0<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (1|M0) r190.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r188.1<1>:ud r190.0<0;1,0>:ud r1.1<0;1,0>:ud {I@1}
(W)     add (1|M0) r8.0<1>:ud r8.0<0;1,0>:ud 1024:w {A@1}
(W)     add (1|M0) r10.0<1>:ud r10.0<0;1,0>:ud 1024:w
(W)     add (1|M0) r7.0<1>:ud r7.0<0;1,0>:ud 64:w
        sync.nop null {A@1}
(W)     send.ugm (1|M0) r40 r186 null:0 0x0 0x0300F780 {$8}
(W)     send.ugm (1|M0) r56 r187 null:0 0x0 0x0300F780 {$9}
(W)     send.ugm (1|M0) r14 r188 null:0 0x0 0x0220D580 {$12}
Lw3:
        sync.nop null {A@1}
        sync.allwr ($6,$10)
        dpas.8x8 (8|M0) r72:d null:d r208:b r144.0:b {$10}
        sync.allwr ($7,$11)
        dpas.8x8 (8|M0) r80:d null:d r216:b r160.0:b {$11}
        sync.allwr ($13)
        mov (8|M0) r104.0<1>:uw r227.0<2;1,0>:uw {A@1}
        mov (8|M0) r13.0<1>:f r104.0<1;1,0>:hf {A@1}
        sync.allwr ($10)
        shl (8|M0) r72.0<1>:d r72.0<1;1,0>:d 8:w
        shl (8|M0) r73.0<1>:d r73.0<1;1,0>:d 8:w
        shl (8|M0) r74.0<1>:d r74.0<1;1,0>:d 8:w
        shl (8|M0) r75.0<1>:d r75.0<1;1,0>:d 8:w
        shl (8|M0) r76.0<1>:d r76.0<1;1,0>:d 8:w
        shl (8|M0) r77.0<1>:d r77.0<1;1,0>:d 8:w
        shl (8|M0) r78.0<1>:d r78.0<1;1,0>:d 8:w
        shl (8|M0) r79.0<1>:d r79.0<1;1,0>:d 8:w
        sync.nop null {A@1}
        dpas.8x8 (8|M0) r72:d r72:d r208:b r152.0:ub {$6}
        mul (8|M0) r88.0<1>:f r178.0<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r89.0<1>:f r178.1<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r90.0<1>:f r178.2<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r91.0<1>:f r178.3<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r92.0<1>:f r178.4<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r93.0<1>:f r178.5<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r94.0<1>:f r178.6<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r95.0<1>:f r178.7<0;1,0>:f r13.0<1;1,0>:f
        mov (8|M0) r104.0<1>:uw r227.1<2;1,0>:uw
        mov (8|M0) r13.0<1>:f r104.0<1;1,0>:hf {A@1}
        sync.allwr ($11)
        shl (8|M0) r80.0<1>:d r80.0<1;1,0>:d 8:w
        shl (8|M0) r81.0<1>:d r81.0<1;1,0>:d 8:w
        shl (8|M0) r82.0<1>:d r82.0<1;1,0>:d 8:w
        shl (8|M0) r83.0<1>:d r83.0<1;1,0>:d 8:w
        shl (8|M0) r84.0<1>:d r84.0<1;1,0>:d 8:w
        shl (8|M0) r85.0<1>:d r85.0<1;1,0>:d 8:w
        shl (8|M0) r86.0<1>:d r86.0<1;1,0>:d 8:w
        shl (8|M0) r87.0<1>:d r87.0<1;1,0>:d 8:w
        sync.nop null {A@1}
        dpas.8x8 (8|M0) r80:d r80:d r216:b r168.0:ub {$7}
        mul (8|M0) r96.0<1>:f r179.0<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r97.0<1>:f r179.1<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r98.0<1>:f r179.2<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r99.0<1>:f r179.3<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r100.0<1>:f r179.4<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r101.0<1>:f r179.5<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r102.0<1>:f r179.6<0;1,0>:f r13.0<1;1,0>:f
        mul (8|M0) r103.0<1>:f r179.7<0;1,0>:f r13.0<1;1,0>:f
        sync.allwr ($6)
        mov (8|M0) r72.0<1>:f r72.0<1;1,0>:d
        mov (8|M0) r73.0<1>:f r73.0<1;1,0>:d
        mov (8|M0) r74.0<1>:f r74.0<1;1,0>:d
        mov (8|M0) r75.0<1>:f r75.0<1;1,0>:d
        mov (8|M0) r76.0<1>:f r76.0<1;1,0>:d
        mov (8|M0) r77.0<1>:f r77.0<1;1,0>:d
        mov (8|M0) r78.0<1>:f r78.0<1;1,0>:d
        mov (8|M0) r79.0<1>:f r79.0<1;1,0>:d
        sync.nop null {A@1}
        mad (8|M0) r16.0<1>:f r16.0<1;0>:f r88.0<1;0>:f r72.0<1>:f
        mad (8|M0) r17.0<1>:f r17.0<1;0>:f r89.0<1;0>:f r73.0<1>:f
        mad (8|M0) r18.0<1>:f r18.0<1;0>:f r90.0<1;0>:f r74.0<1>:f
        mad (8|M0) r19.0<1>:f r19.0<1;0>:f r91.0<1;0>:f r75.0<1>:f
        mad (8|M0) r20.0<1>:f r20.0<1;0>:f r92.0<1;0>:f r76.0<1>:f
        mad (8|M0) r21.0<1>:f r21.0<1;0>:f r93.0<1;0>:f r77.0<1>:f
        mad (8|M0) r22.0<1>:f r22.0<1;0>:f r94.0<1;0>:f r78.0<1>:f
        mad (8|M0) r23.0<1>:f r23.0<1;0>:f r95.0<1;0>:f r79.0<1>:f
        sync.allwr ($7)
        mov (8|M0) r80.0<1>:f r80.0<1;1,0>:d
        mov (8|M0) r81.0<1>:f r81.0<1;1,0>:d
        mov (8|M0) r82.0<1>:f r82.0<1;1,0>:d
        mov (8|M0) r83.0<1>:f r83.0<1;1,0>:d
        mov (8|M0) r84.0<1>:f r84.0<1;1,0>:d
        mov (8|M0) r85.0<1>:f r85.0<1;1,0>:d
        mov (8|M0) r86.0<1>:f r86.0<1;1,0>:d
        mov (8|M0) r87.0<1>:f r87.0<1;1,0>:d
        sync.nop null {A@1}
        mad (8|M0) r16.0<1>:f r16.0<1;0>:f r96.0<1;0>:f r80.0<1>:f
        mad (8|M0) r17.0<1>:f r17.0<1;0>:f r97.0<1;0>:f r81.0<1>:f
        mad (8|M0) r18.0<1>:f r18.0<1;0>:f r98.0<1;0>:f r82.0<1>:f
        mad (8|M0) r19.0<1>:f r19.0<1;0>:f r99.0<1;0>:f r83.0<1>:f
        mad (8|M0) r20.0<1>:f r20.0<1;0>:f r100.0<1;0>:f r84.0<1>:f
        mad (8|M0) r21.0<1>:f r21.0<1;0>:f r101.0<1;0>:f r85.0<1>:f
        mad (8|M0) r22.0<1>:f r22.0<1;0>:f r102.0<1;0>:f r86.0<1>:f
        mad (8|M0) r23.0<1>:f r23.0<1;0>:f r103.0<1;0>:f r87.0<1>:f
        sync.nop null {A@1}
(W&~f0.1) jmpi Lround
// The packed inputs are padded. Store only the live verification prefix.
        sync.nop null {$15.dst}
(W)     cmp (8|M0) (le)f0.0 null<1>:ud r124.4<0;1,0>:ud 0:ud
        sync.nop null {A@1}
(W&f0.0) jmpi Lend
(W)     addc (1|M0) r200.0<1>:ud r3.6<0;1,0>:ud r124.0<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (1|M0) r190.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r200.1<1>:ud r190.0<0;1,0>:ud r124.1<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r200 r16:1 0x0 0x0200C584 {A@1,$0}
(W)     add (1|M0) r3.6<1>:ud r3.6<0;1,0>:ud r3.7<0;1,0>:ud
(W)     cmp (8|M0) (le)f0.0 null<1>:ud r124.4<0;1,0>:ud 1:ud
        sync.nop null {A@1}
(W&f0.0) jmpi Lend
(W)     addc (1|M0) r201.0<1>:ud r3.6<0;1,0>:ud r124.0<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (1|M0) r190.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r201.1<1>:ud r190.0<0;1,0>:ud r124.1<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r201 r17:1 0x0 0x0200C584 {A@1,$1}
(W)     add (1|M0) r3.6<1>:ud r3.6<0;1,0>:ud r3.7<0;1,0>:ud
(W)     cmp (8|M0) (le)f0.0 null<1>:ud r124.4<0;1,0>:ud 2:ud
(W&f0.0) jmpi Lend
(W)     addc (1|M0) r202.0<1>:ud r3.6<0;1,0>:ud r124.0<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (1|M0) r190.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r202.1<1>:ud r190.0<0;1,0>:ud r124.1<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r202 r18:1 0x0 0x0200C584 {A@1,$2}
(W)     add (1|M0) r3.6<1>:ud r3.6<0;1,0>:ud r3.7<0;1,0>:ud
(W)     cmp (8|M0) (le)f0.0 null<1>:ud r124.4<0;1,0>:ud 3:ud
(W&f0.0) jmpi Lend
(W)     addc (1|M0) r203.0<1>:ud r3.6<0;1,0>:ud r124.0<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (1|M0) r190.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r203.1<1>:ud r190.0<0;1,0>:ud r124.1<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r203 r19:1 0x0 0x0200C584 {A@1,$3}
(W)     add (1|M0) r3.6<1>:ud r3.6<0;1,0>:ud r3.7<0;1,0>:ud
(W)     cmp (8|M0) (le)f0.0 null<1>:ud r124.4<0;1,0>:ud 4:ud
(W&f0.0) jmpi Lend
(W)     addc (1|M0) r204.0<1>:ud r3.6<0;1,0>:ud r124.0<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (1|M0) r190.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r204.1<1>:ud r190.0<0;1,0>:ud r124.1<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r204 r20:1 0x0 0x0200C584 {A@1,$4}
(W)     add (1|M0) r3.6<1>:ud r3.6<0;1,0>:ud r3.7<0;1,0>:ud
(W)     cmp (8|M0) (le)f0.0 null<1>:ud r124.4<0;1,0>:ud 5:ud
(W&f0.0) jmpi Lend
(W)     addc (1|M0) r205.0<1>:ud r3.6<0;1,0>:ud r124.0<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (1|M0) r190.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r205.1<1>:ud r190.0<0;1,0>:ud r124.1<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r205 r21:1 0x0 0x0200C584 {A@1,$5}
(W)     add (1|M0) r3.6<1>:ud r3.6<0;1,0>:ud r3.7<0;1,0>:ud
(W)     cmp (8|M0) (le)f0.0 null<1>:ud r124.4<0;1,0>:ud 6:ud
(W&f0.0) jmpi Lend
(W)     addc (1|M0) r206.0<1>:ud r3.6<0;1,0>:ud r124.0<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (1|M0) r190.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r206.1<1>:ud r190.0<0;1,0>:ud r124.1<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r206 r22:1 0x0 0x0200C584 {A@1,$6}
(W)     add (1|M0) r3.6<1>:ud r3.6<0;1,0>:ud r3.7<0;1,0>:ud
(W)     cmp (8|M0) (le)f0.0 null<1>:ud r124.4<0;1,0>:ud 7:ud
(W&f0.0) jmpi Lend
(W)     addc (1|M0) r207.0<1>:ud r3.6<0;1,0>:ud r124.0<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (1|M0) r190.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r207.1<1>:ud r190.0<0;1,0>:ud r124.1<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r207 r23:1 0x0 0x0200C584 {A@1,$7}
Lend:
(W)      mov (8|M0) r127.0<1>:f r0.0<1;1,0>:f
(W)      send.gtwy (1|M0) null r127 null:0 0x0 0x02000010 {EOT,A@1}
