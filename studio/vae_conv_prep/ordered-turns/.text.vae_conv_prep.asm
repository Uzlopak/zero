// A convolution and the preparation of the next one's input in one kernel: v = conv(x) + bias, 3x3 or 1x1; RMS norm over a pixel's
// channels (eps 1e-12) times gamma; SiLU; FP16. The bits of vae_conv and then vae_prep in mode 2, without the FP32 tensor between them.
// Args: x, weights, bias, y, gamma, width (a multiple of 8), height, stride, groups (of 16 inputs), tiles (of 16 outputs, 7 to 18), size,
// blocks (of 64 pixels a group of threads, at most 7), chunk (output pairs: ceil(tiles / 2)).
// x and y (FP16): [row + 1][group][column + 1][16 channels], stride columns; x has a zero border, that of y is left alone.
// weights, bias: see vae_conv. A pair of threads: 64 pixels of a row by 32 outputs; the even one loads pixels 0-31 and the odd one
// 32-63 (dpasw). Eight pixel tiles t: rows 0-3 are pixels 4t..4t+3, rows 4-7 are 32+4t...
// 64 threads a group, which has whole blocks: pair i has output pair i % chunk of block i / chunk. Grid: ceil(ceil(width / 64) * height
// / blocks). Jumps depend on the pair's pixels and outputs only.
// The squares are added over the tiles in order, as vae_prep does, so the tiles take turns, a barrier each.
//
// r128 + 16t: sums of outputs 0-7, + 8: of 8-15. r16..47 pixels and r80..95 weights of an even step, r48..79 and r96..111 of an odd
// one ($8 $9 $10 and $11 $12 $13); r4 r5 r6 addresses of the next step; r14 r15 bias ($14). $0..$7 the matrix steps in turn.
// r9.1 odd thread, r9.6 row, r9.7 block of 64 columns; r10.0 bytes a row of a group, r10.1 r10.2 corrections at the end of a tap and of
// a row of taps, r10.3 groups left, r10.4 taps left in the row, r10.5 steps left, r10.6 tile, r10.7 whether it exists.
L0:
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r255    null:0  0x0            0x021842FD           {A@1,$0}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {A@1}
        sync.nop                             null                             {$0.dst}
(W)     mov (1|M0) a0.0<1>:ud r2.0<0;1,0>:ud {A@1}
(W)     mov (1|M0) a0.1<1>:ud r2.1<0;1,0>:ud {A@1}
(W)     mov (1|M0) a0.2<1>:ud r2.2<0;1,0>:ud {A@1}
(W)     mov (1|M0) a0.3<1>:ud r2.3<0;1,0>:ud {A@1}
// steps: groups * size * size
(W)     mul (1|M0) r10.5<1>:ud r1.3<0;1,0>:ud r1.10<0;1,0>:uw {A@1}
(W)     mul (1|M0) r10.5<1>:ud r10.5<0;1,0>:ud r1.10<0;1,0>:uw {A@1}
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r10.5<0;1,0>:ud 0:uw {A@1}
(W&f0.0) jmpi LEnd
// item = group * 32 + pair; pixel block = item / chunk, output pair = the rest; row = pixel block / blocks a row
(W)     and (1|M0) r9.0<1>:ud r0.2<0;1,0>:ud 0xFF:ud {A@1}
(W)     and (1|M0) r9.1<1>:ud r9.0<0;1,0>:ud 1:uw {A@1}
(W)     shr (1|M0) r9.2<1>:ud r9.0<0;1,0>:ud 1:w {A@1}
(W)     mul (1|M0) r9.3<1>:ud r1.6<0;1,0>:ud r1.14<0;1,0>:uw {A@1}
(W)     cmp (1|M0) (ge)f0.0 null<1>:ud r9.2<0;1,0>:ud r9.3<0;1,0>:ud {A@1}
(W&f0.0) jmpi LIdle
(W)     mul (1|M0) r9.3<1>:ud r0.1<0;1,0>:ud r9.6<0;1,0>:uw {A@1}
(W)     add (1|M0) r9.3<1>:ud r9.3<0;1,0>:ud r9.2<0;1,0>:ud {A@1}
(W)     add (1|M0) r11.0<1>:ud r1.0<0;1,0>:ud 63:uw {A@1}
(W)     shr (1|M0) r11.0<1>:ud r11.0<0;1,0>:ud 6:w {A@1}
(W)     mov (1|M0) r12.0<1>:f r1.7<0;1,0>:ud {A@1}
(W)     mov (1|M0) r12.1<1>:f r11.0<0;1,0>:ud {A@1}
        sync.nop null {A@1}
(W)     math.inv (1|M0) r13.0<1>:f r12.0<0;1,0>:f {$1}
(W)     math.inv (1|M0) r13.1<1>:f r12.1<0;1,0>:f {$2}
        sync.allwr ($1,$2)
(W)     mov (1|M0) r12.2<1>:f r9.3<0;1,0>:ud {A@1}
(W)     add (1|M0) r12.2<1>:f r12.2<0;1,0>:f 0.5:f {A@1}
(W)     mul (1|M0) r12.2<1>:f r12.2<0;1,0>:f r13.0<0;1,0>:f {A@1}
(W)     mov (1|M0) r9.5<1>:ud r12.2<0;1,0>:f {A@1}
(W)     mul (1|M0) r9.4<1>:ud r9.5<0;1,0>:ud r1.14<0;1,0>:uw {A@1}
(W)     add (1|M0) r9.4<1>:d r9.3<0;1,0>:d -r9.4<0;1,0>:d {A@1}
(W)     mov (1|M0) r12.3<1>:f r9.5<0;1,0>:ud {A@1}
(W)     add (1|M0) r12.3<1>:f r12.3<0;1,0>:f 0.5:f {A@1}
(W)     mul (1|M0) r12.3<1>:f r12.3<0;1,0>:f r13.1<0;1,0>:f {A@1}
(W)     mov (1|M0) r9.6<1>:ud r12.3<0;1,0>:f {A@1}
(W)     mul (1|M0) r9.7<1>:ud r9.6<0;1,0>:ud r11.0<0;1,0>:uw {A@1}
(W)     add (1|M0) r9.7<1>:d r9.5<0;1,0>:d -r9.7<0;1,0>:d {A@1}
(W)     cmp (1|M0) (ge)f0.0 null<1>:ud r9.6<0;1,0>:ud r1.1<0;1,0>:ud {A@1}
(W&f0.0) jmpi LIdle
// the tile: 2 * (group.z * chunk + output pair) + odd. A pair without its second tile computes the first twice.
(W)     mul (1|M0) r10.6<1>:ud r1.7<0;1,0>:ud r0.14<0;1,0>:uw {A@1}
(W)     add (1|M0) r10.6<1>:ud r10.6<0;1,0>:ud r9.4<0;1,0>:ud {A@1}
(W)     shl (1|M0) r10.6<1>:ud r10.6<0;1,0>:ud 1:w {A@1}
(W)     cmp (1|M0) (ge)f0.0 null<1>:ud r10.6<0;1,0>:ud r1.4<0;1,0>:ud {A@1}
(W&f0.0) jmpi LIdle
(W)     add (1|M0) r10.6<1>:ud r10.6<0;1,0>:ud r9.1<0;1,0>:ud {A@1}
(W)     mov (1|M0) r10.7<1>:ud 1:uw {A@1}
(W)     cmp (1|M0) (ge)f0.0 null<1>:ud r10.6<0;1,0>:ud r1.4<0;1,0>:ud {A@1}
(W&f0.0) add (1|M0) r10.6<1>:ud r10.6<0;1,0>:ud -1:w {A@1}
(W&f0.0) mov (1|M0) r10.7<1>:ud 0:uw {A@1}
// bytes: r10.0 a row of one group, r11.1 a row of all groups; r11.2 the first tap's margin
(W)     shl (1|M0) r10.0<1>:ud r1.2<0;1,0>:ud 5:w {A@1}
(W)     mul (1|M0) r11.1<1>:ud r10.0<0;1,0>:ud r1.6<0;1,0>:uw {A@1}
(W)     mov (1|M0) r11.2<1>:ud 0:uw {A@1}
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r1.5<0;1,0>:ud 1:uw {A@1}
(W&f0.0) mov (1|M0) r11.2<1>:ud 1:uw {A@1}
(W)     add (1|M0) r11.3<1>:ud r9.6<0;1,0>:ud r11.2<0;1,0>:ud {A@1}
(W)     mul (1|M0) r4.0<1>:ud r11.1<0;1,0>:ud r11.6<0;1,0>:uw {A@1}
(W)     shl (1|M0) r11.4<1>:ud r9.7<0;1,0>:ud 6:w {A@1}
(W)     add (1|M0) r11.5<1>:ud r11.4<0;1,0>:ud r11.2<0;1,0>:ud {A@1}
(W)     shl (1|M0) r11.5<1>:ud r11.5<0;1,0>:ud 5:w {A@1}
(W)     add (1|M0) r4.0<1>:ud r4.0<0;1,0>:ud r11.5<0;1,0>:ud {A@1}
(W)     shl (1|M0) r11.5<1>:ud r9.1<0;1,0>:ud 10:w {A@1}
(W)     add (1|M0) r4.0<1>:ud r4.0<0;1,0>:ud r11.5<0;1,0>:ud {A@1}
(W)     add (1|M0) r5.0<1>:ud r4.0<0;1,0>:ud 512:uw {A@1}
(W)     add (1|M0) r10.1<1>:d -r11.1<0;1,0>:d 32:w {A@1}
(W)     add (1|M0) r10.2<1>:d r11.1<0;1,0>:d -96:w {A@1}
(W)     mov (1|M0) r10.3<1>:ud r1.3<0;1,0>:ud {A@1}
(W)     mov (1|M0) r10.4<1>:ud 3:uw {A@1}
// the weights of a tile: 512 bytes a step
(W)     shl (1|M0) r6.0<1>:ud r10.5<0;1,0>:ud 9:w {A@1}
(W)     mul (1|M0) r6.0<1>:ud r6.0<0;1,0>:ud r10.12<0;1,0>:uw {A@1}
(W)     shl (1|M0) r7.0<1>:ud r10.6<0;1,0>:ud 6:w {A@1}
(W)     send.ugm (1|M0) r14 r7 null:0 a0.2 0x2220D500 {ExBSO,A@1,$14}
// y: ((row + 1) * tiles + tile) * stride * 64 + (column + 1) * 64
(W)     add (1|M0) r11.3<1>:ud r9.6<0;1,0>:ud 1:uw {A@1}
(W)     mul (1|M0) r11.0<1>:ud r1.4<0;1,0>:ud r11.6<0;1,0>:uw {A@1}
(W)     add (1|M0) r11.0<1>:ud r11.0<0;1,0>:ud r10.6<0;1,0>:ud {A@1}
(W)     mul (1|M0) r11.0<1>:ud r11.0<0;1,0>:ud r1.4<0;1,0>:uw {A@1}
(W)     add (1|M0) r11.0<1>:ud r11.0<0;1,0>:ud r11.4<0;1,0>:ud {A@1}
(W)     add (1|M0) r11.0<1>:ud r11.0<0;1,0>:ud 1:uw {A@1}
(W)     shl (1|M0) r11.0<1>:ud r11.0<0;1,0>:ud 5:w {A@1}
// Many threads that miss the same line in L1 at once each fetch it from L2. So the threads that share pixels load every line of them
// once, four steps before it is used, and those that share weights do the same. r7 r12 this thread's lines, 64 bytes each: of the
// block's 33 lines of pixels q, q + 2 chunk, + 4 chunk, + 6 chunk for q = 2 * output pair + odd, of the tile's 8 lines of weights
// b and b + 4 for b = pixel block % 4; r8 r13 what comes back, unused ($14 $15). r3.0 r3.1 their groups and taps left.
        sync.nop null {$14.dst}
(W)     shl (1|M0) r3.0<1>:ud r9.4<0;1,0>:ud 1:w {A@1}
(W)     add (1|M0) r3.0<1>:ud r3.0<0;1,0>:ud r9.1<0;1,0>:ud {A@1}
(W)     shl (1|M0) r3.1<1>:ud r1.7<0;1,0>:ud 1:w {A@1}
(W)     mov (4|M0) r7.0<1>:uw 0x3210:uv {A@1}
(W)     mul (4|M0) r7.0<1>:ud r7.0<1;1,0>:uw r3.2<0;1,0>:uw {A@1}
(W)     add (4|M0) r7.0<1>:ud r7.0<1;1,0>:ud r3.0<0;1,0>:ud {A@1}
(W)     cmp (4|M0) (gt)f0.0 null<1>:ud r7.0<1;1,0>:ud 32:uw {A@1}
(W&f0.0) mov (4|M0) r7.0<1>:ud r3.0<0;1,0>:ud {A@1}
(W)     shl (4|M0) r7.0<1>:ud r7.0<1;1,0>:ud 6:w {A@1}
(W)     shl (1|M0) r3.2<1>:ud r9.1<0;1,0>:ud 10:w {A@1}
(W)     add (1|M0) r3.2<1>:d r4.0<0;1,0>:d -r3.2<0;1,0>:d {A@1}
(W)     add (4|M0) r7.0<1>:ud r7.0<1;1,0>:ud r3.2<0;1,0>:ud {A@1}
(W)     and (1|M0) r12.0<1>:ud r9.5<0;1,0>:ud 3:uw {A@1}
(W)     shl (1|M0) r12.0<1>:ud r12.0<0;1,0>:ud 6:w {A@1}
(W)     add (1|M0) r12.0<1>:ud r12.0<0;1,0>:ud r6.0<0;1,0>:ud {A@1}
(W)     add (1|M0) r12.1<1>:ud r12.0<0;1,0>:ud 256:uw {A@1}
(W)     mov (1|M0) r3.0<1>:ud r1.3<0;1,0>:ud {A@1}
(W)     mov (1|M0) r3.1<1>:ud 3:uw {A@1}
(W)     mov (1|M0) r3.2<1>:ud 4:uw {A@1}
LAhead:
(W)     add (4|M0) r7.0<1>:ud r7.0<1;1,0>:ud r10.0<0;1,0>:ud {A@1}
(W)     add (1|M0) r3.0<1>:d r3.0<0;1,0>:d -1:w
(W)     mov (1|M0) r3.3<1>:ud 0:uw
(W)     cmp (1|M0) (eq)f0.0 null<1>:d r3.0<0;1,0>:d 0:w {I@2}
(W&f0.0) mov (1|M0) r3.3<1>:ud r10.1<0;1,0>:ud {I@1}
(W&f0.0) mov (1|M0) r3.0<1>:ud r1.3<0;1,0>:ud
(W&f0.0) add (1|M0) r3.1<1>:d r3.1<0;1,0>:d -1:w
(W)     cmp (1|M0) (eq)f0.1 null<1>:d r3.1<0;1,0>:d 0:w {I@1}
(W&f0.1) add (1|M0) r3.3<1>:d r3.3<0;1,0>:d r10.2<0;1,0>:d {I@1}
(W&f0.1) mov (1|M0) r3.1<1>:ud 3:uw
(W)     add (4|M0) r7.0<1>:d r7.0<1;1,0>:d r3.3<0;1,0>:d {I@2}
(W)     add (2|M0) r12.0<1>:ud r12.0<1;1,0>:ud 512:uw {A@1}
(W)     add (1|M0) r3.2<1>:ud r3.2<0;1,0>:ud -1:w {A@1}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.2<0;1,0>:ud 0:uw {A@1}
(W&f0.0) jmpi LAhead
// step 0
(W)     send.ugm (1|M0) r16 r4 null:0 a0.0 0x2300F700 {ExBSO,A@1,$8}
(W)     send.ugm (1|M0) r32 r5 null:0 a0.0 0x2300F700 {ExBSO,A@1,$9}
(W)     send.ugm (1|M0) r80 r6 null:0 a0.1 0x2300F700 {ExBSO,A@1,$10}
(W)     add (1|M0) r4.0<1>:ud r4.0<0;1,0>:ud r10.0<0;1,0>:ud {$8.src}
(W)     add (1|M0) r10.3<1>:d r10.3<0;1,0>:d -1:w
(W)     cmp (1|M0) (eq)f0.0 null<1>:d r10.3<0;1,0>:d 0:w {I@1}
(W&f0.0) add (1|M0) r4.0<1>:d r4.0<0;1,0>:d r10.1<0;1,0>:d {I@1}
(W&f0.0) mov (1|M0) r10.3<1>:ud r1.3<0;1,0>:ud
(W&f0.0) add (1|M0) r10.4<1>:d r10.4<0;1,0>:d -1:w
(W)     cmp (1|M0) (eq)f0.1 null<1>:d r10.4<0;1,0>:d 0:w {I@1}
(W&f0.1) add (1|M0) r4.0<1>:d r4.0<0;1,0>:d r10.2<0;1,0>:d {I@1}
(W&f0.1) mov (1|M0) r10.4<1>:ud 3:uw
        sync.nop null {$9.src}
(W)     add (1|M0) r5.0<1>:ud r4.0<0;1,0>:ud 512:uw {I@2}
(W)     add (1|M0) r6.0<1>:ud r6.0<0;1,0>:ud 512:uw {$10.src}
// sums = 0
(W)     mov (1|M0) a0.15<1>:uw 4096:uw {A@1}
LZero:
(W)     mov (16|M0) r[a0.15]<1>:ud 0x0:ud {A@1}
(W)     mov (16|M0) r[a0.15,64]<1>:ud 0x0:ud
(W)     mov (16|M0) r[a0.15,128]<1>:ud 0x0:ud
(W)     mov (16|M0) r[a0.15,192]<1>:ud 0x0:ud
(W)     add (1|M0) a0.15<1>:uw a0.15<0;1,0>:uw 256:uw {A@1}
(W)     cmp (1|M0) (lt)f0.0 null<1>:uw a0.15<0;1,0>:uw 8192:uw {A@1}
(W&f0.0) jmpi LZero
// An EU prefers its oldest thread, which then runs far ahead of those it shares lines with. So a thread signals the barrier when it
// starts a round of two steps, and starts the next one when all others have signalled. $6; r9 the message.
// kept for the norm: r3.4 output pair, r3.5 odd thread, r3.6 the block's place in the group
(W)     mov (1|M0) r3.4<1>:ud r9.4<0;1,0>:ud {A@1}
(W)     mov (1|M0) r3.5<1>:ud r9.1<0;1,0>:ud {A@1}
(W)     mul (1|M0) r3.6<1>:ud r0.1<0;1,0>:ud r1.12<0;1,0>:uw {A@1}
(W)     add (1|M0) r3.6<1>:d r9.5<0;1,0>:d -r3.6<0;1,0>:d {A@1}
(W)     mov (8|M0) r9.0<1>:ud 0x0:ud {A@1}
(W)     mov (2|M0) r9.10<1>:ub r0.11<0;1,0>:ub {A@1}
(W)     send.gtwy (1|M0) null r9 null:0 0x0 0x02000004 {A@1,$6}
// A step: 16 inputs of one tap. f1.1: another one follows; it loads while this one computes.
LStep:
(W)     add (1|M0) r10.5<1>:d r10.5<0;1,0>:d -1:w {A@1}
(W)     cmp (1|M0) (gt)f1.1 null<1>:d r10.5<0;1,0>:d 0:w {I@1}
        sync.allwr ($8,$10)
        dpasw.8x8 (8|M0) r128:f r128:f r80:hf r16.0:hf {$0}
        dpasw.8x8 (8|M0) r136:f r136:f r88:hf r16.0:hf {$1}
        dpasw.8x8 (8|M0) r144:f r144:f r80:hf r20.0:hf {$2}
        dpasw.8x8 (8|M0) r152:f r152:f r88:hf r20.0:hf {$3}
        sync.allrd ($4,$5)
(W&f1.1) send.ugm (1|M0) r48 r4 null:0 a0.0 0x2300F700 {ExBSO,A@1,$11}
(W&f1.1) send.ugm (1|M0) r64 r5 null:0 a0.0 0x2300F700 {ExBSO,A@1,$12}
(W&f1.1) send.ugm (1|M0) r96 r6 null:0 a0.1 0x2300F700 {ExBSO,A@1,$13}
(W)     add (1|M0) r4.0<1>:ud r4.0<0;1,0>:ud r10.0<0;1,0>:ud {$11.src}
(W)     add (1|M0) r10.3<1>:d r10.3<0;1,0>:d -1:w
(W)     cmp (1|M0) (eq)f0.0 null<1>:d r10.3<0;1,0>:d 0:w {I@1}
(W&f0.0) add (1|M0) r4.0<1>:d r4.0<0;1,0>:d r10.1<0;1,0>:d {I@1}
(W&f0.0) mov (1|M0) r10.3<1>:ud r1.3<0;1,0>:ud
(W&f0.0) add (1|M0) r10.4<1>:d r10.4<0;1,0>:d -1:w
(W)     cmp (1|M0) (eq)f0.1 null<1>:d r10.4<0;1,0>:d 0:w {I@1}
(W&f0.1) add (1|M0) r4.0<1>:d r4.0<0;1,0>:d r10.2<0;1,0>:d {I@1}
(W&f0.1) mov (1|M0) r10.4<1>:ud 3:uw
        sync.nop null {$12.src}
(W)     add (1|M0) r5.0<1>:ud r4.0<0;1,0>:ud 512:uw {I@2}
(W)     add (1|M0) r6.0<1>:ud r6.0<0;1,0>:ud 512:uw {$13.src}
(W)     send.ugm (4|M0) r8 r7 null:0 a0.0 0x22100500 {ExBSO,A@1,$14}
(W)     send.ugm (2|M0) r13 r12 null:0 a0.1 0x22100500 {ExBSO,A@1,$15}
(W)     add (4|M0) r7.0<1>:ud r7.0<1;1,0>:ud r10.0<0;1,0>:ud {$14.src}
(W)     add (1|M0) r3.0<1>:d r3.0<0;1,0>:d -1:w
(W)     mov (1|M0) r3.3<1>:ud 0:uw
(W)     cmp (1|M0) (eq)f0.0 null<1>:d r3.0<0;1,0>:d 0:w {I@2}
(W&f0.0) mov (1|M0) r3.3<1>:ud r10.1<0;1,0>:ud {I@1}
(W&f0.0) mov (1|M0) r3.0<1>:ud r1.3<0;1,0>:ud
(W&f0.0) add (1|M0) r3.1<1>:d r3.1<0;1,0>:d -1:w
(W)     cmp (1|M0) (eq)f0.1 null<1>:d r3.1<0;1,0>:d 0:w {I@1}
(W&f0.1) add (1|M0) r3.3<1>:d r3.3<0;1,0>:d r10.2<0;1,0>:d {I@1}
(W&f0.1) mov (1|M0) r3.1<1>:ud 3:uw
(W)     add (4|M0) r7.0<1>:d r7.0<1;1,0>:d r3.3<0;1,0>:d {I@2}
(W)     add (2|M0) r12.0<1>:ud r12.0<1;1,0>:ud 512:uw {$15.src}
        dpasw.8x8 (8|M0) r160:f r160:f r80:hf r24.0:hf {$4}
        dpasw.8x8 (8|M0) r168:f r168:f r88:hf r24.0:hf {$5}
        dpasw.8x8 (8|M0) r176:f r176:f r80:hf r28.0:hf {$0}
        dpasw.8x8 (8|M0) r184:f r184:f r88:hf r28.0:hf {$1}
        sync.nop null {$9.dst}
        dpasw.8x8 (8|M0) r192:f r192:f r80:hf r32.0:hf {$2}
        dpasw.8x8 (8|M0) r200:f r200:f r88:hf r32.0:hf {$3}
        dpasw.8x8 (8|M0) r208:f r208:f r80:hf r36.0:hf {$4}
        dpasw.8x8 (8|M0) r216:f r216:f r88:hf r36.0:hf {$5}
        dpasw.8x8 (8|M0) r224:f r224:f r80:hf r40.0:hf {$0}
        dpasw.8x8 (8|M0) r232:f r232:f r88:hf r40.0:hf {$1}
        dpasw.8x8 (8|M0) r240:f r240:f r80:hf r44.0:hf {$2}
        dpasw.8x8 (8|M0) r248:f r248:f r88:hf r44.0:hf {$3}
(W&~f1.1) jmpi LDone
(W)     add (1|M0) r10.5<1>:d r10.5<0;1,0>:d -1:w {A@1}
(W)     cmp (1|M0) (gt)f1.1 null<1>:d r10.5<0;1,0>:d 0:w {I@1}
        sync.allwr ($11,$13)
        dpasw.8x8 (8|M0) r128:f r128:f r96:hf r48.0:hf {$0}
        dpasw.8x8 (8|M0) r136:f r136:f r104:hf r48.0:hf {$1}
        dpasw.8x8 (8|M0) r144:f r144:f r96:hf r52.0:hf {$2}
        dpasw.8x8 (8|M0) r152:f r152:f r104:hf r52.0:hf {$3}
        sync.allrd ($4,$5)
(W&f1.1) send.ugm (1|M0) r16 r4 null:0 a0.0 0x2300F700 {ExBSO,A@1,$8}
(W&f1.1) send.ugm (1|M0) r32 r5 null:0 a0.0 0x2300F700 {ExBSO,A@1,$9}
(W&f1.1) send.ugm (1|M0) r80 r6 null:0 a0.1 0x2300F700 {ExBSO,A@1,$10}
(W)     add (1|M0) r4.0<1>:ud r4.0<0;1,0>:ud r10.0<0;1,0>:ud {$8.src}
(W)     add (1|M0) r10.3<1>:d r10.3<0;1,0>:d -1:w
(W)     cmp (1|M0) (eq)f0.0 null<1>:d r10.3<0;1,0>:d 0:w {I@1}
(W&f0.0) add (1|M0) r4.0<1>:d r4.0<0;1,0>:d r10.1<0;1,0>:d {I@1}
(W&f0.0) mov (1|M0) r10.3<1>:ud r1.3<0;1,0>:ud
(W&f0.0) add (1|M0) r10.4<1>:d r10.4<0;1,0>:d -1:w
(W)     cmp (1|M0) (eq)f0.1 null<1>:d r10.4<0;1,0>:d 0:w {I@1}
(W&f0.1) add (1|M0) r4.0<1>:d r4.0<0;1,0>:d r10.2<0;1,0>:d {I@1}
(W&f0.1) mov (1|M0) r10.4<1>:ud 3:uw
        sync.nop null {$9.src}
(W)     add (1|M0) r5.0<1>:ud r4.0<0;1,0>:ud 512:uw {I@2}
(W)     add (1|M0) r6.0<1>:ud r6.0<0;1,0>:ud 512:uw {$10.src}
(W)     send.ugm (4|M0) r8 r7 null:0 a0.0 0x22100500 {ExBSO,A@1,$14}
(W)     send.ugm (2|M0) r13 r12 null:0 a0.1 0x22100500 {ExBSO,A@1,$15}
(W)     add (4|M0) r7.0<1>:ud r7.0<1;1,0>:ud r10.0<0;1,0>:ud {$14.src}
(W)     add (1|M0) r3.0<1>:d r3.0<0;1,0>:d -1:w
(W)     mov (1|M0) r3.3<1>:ud 0:uw
(W)     cmp (1|M0) (eq)f0.0 null<1>:d r3.0<0;1,0>:d 0:w {I@2}
(W&f0.0) mov (1|M0) r3.3<1>:ud r10.1<0;1,0>:ud {I@1}
(W&f0.0) mov (1|M0) r3.0<1>:ud r1.3<0;1,0>:ud
(W&f0.0) add (1|M0) r3.1<1>:d r3.1<0;1,0>:d -1:w
(W)     cmp (1|M0) (eq)f0.1 null<1>:d r3.1<0;1,0>:d 0:w {I@1}
(W&f0.1) add (1|M0) r3.3<1>:d r3.3<0;1,0>:d r10.2<0;1,0>:d {I@1}
(W&f0.1) mov (1|M0) r3.1<1>:ud 3:uw
(W)     add (4|M0) r7.0<1>:d r7.0<1;1,0>:d r3.3<0;1,0>:d {I@2}
(W)     add (2|M0) r12.0<1>:ud r12.0<1;1,0>:ud 512:uw {$15.src}
        dpasw.8x8 (8|M0) r160:f r160:f r96:hf r56.0:hf {$4}
        dpasw.8x8 (8|M0) r168:f r168:f r104:hf r56.0:hf {$5}
        dpasw.8x8 (8|M0) r176:f r176:f r96:hf r60.0:hf {$0}
        dpasw.8x8 (8|M0) r184:f r184:f r104:hf r60.0:hf {$1}
        sync.nop null {$12.dst}
        dpasw.8x8 (8|M0) r192:f r192:f r96:hf r64.0:hf {$2}
        dpasw.8x8 (8|M0) r200:f r200:f r104:hf r64.0:hf {$3}
        dpasw.8x8 (8|M0) r208:f r208:f r96:hf r68.0:hf {$4}
        dpasw.8x8 (8|M0) r216:f r216:f r104:hf r68.0:hf {$5}
        dpasw.8x8 (8|M0) r224:f r224:f r96:hf r72.0:hf {$0}
        dpasw.8x8 (8|M0) r232:f r232:f r104:hf r72.0:hf {$1}
        dpasw.8x8 (8|M0) r240:f r240:f r96:hf r76.0:hf {$2}
        dpasw.8x8 (8|M0) r248:f r248:f r104:hf r76.0:hf {$3}
(W&~f1.1) jmpi LDone
        sync.bar null
(W)     send.gtwy (1|M0) null r9 null:0 0x0 0x02000004 {A@1,$6}
(W)     jmpi LStep
LDone:
        sync.bar null
        sync.allwr null
        sync.allrd null
// The bias. r14 r15: a register for eight pixels, so each lane pair of registers takes it twice.
(W)     mov (1|M0) a0.15<1>:uw 4096:uw {A@1}
LBias:
(W)     add (16|M0) r[a0.15]<1>:f r[a0.15]<1;1,0>:f r14.0<0;8,1>:f {A@1}
(W)     add (16|M0) r[a0.15,64]<1>:f r[a0.15,64]<1;1,0>:f r14.0<0;8,1>:f
(W)     add (16|M0) r[a0.15,128]<1>:f r[a0.15,128]<1;1,0>:f r14.0<0;8,1>:f
(W)     add (16|M0) r[a0.15,192]<1>:f r[a0.15,192]<1;1,0>:f r14.0<0;8,1>:f
(W)     add (16|M0) r[a0.15,256]<1>:f r[a0.15,256]<1;1,0>:f r15.0<0;8,1>:f
(W)     add (16|M0) r[a0.15,320]<1>:f r[a0.15,320]<1;1,0>:f r15.0<0;8,1>:f
(W)     add (16|M0) r[a0.15,384]<1>:f r[a0.15,384]<1;1,0>:f r15.0<0;8,1>:f
(W)     add (16|M0) r[a0.15,448]<1>:f r[a0.15,448]<1;1,0>:f r15.0<0;8,1>:f
        sync.nop null {A@1}
(W)     add (1|M0) a0.15<1>:uw a0.15<0;1,0>:uw 512:uw
(W)     cmp (1|M0) (lt)f0.0 null<1>:uw a0.15<0;1,0>:uw 8192:uw {A@1}
(W&f0.0) jmpi LBias
// gamma of this tile, over the bias
(W)     mov (1|M0) a0.2<1>:ud r2.4<0;1,0>:ud {A@1}
(W)     shl (1|M0) r7.0<1>:ud r10.6<0;1,0>:ud 6:w {A@1}
(W)     send.ugm (1|M0) r14 r7 null:0 a0.2 0x2220D500 {ExBSO,A@1,$14}
// Squares: every tile in turn adds its own to the running sums in SLM, 4096 bytes a block, in the order of the registers r128..255.
// A pair takes both of its turns in both threads, and the one whose turn it is stores. r3.7 the turn, r12 r13 addresses.
(W)     shl (1|M0) r8.0<1>:ud r3.6<0;1,0>:ud 12:w {A@1}
(W)     mov (1|M0) r3.7<1>:ud 0:uw {A@1}
LTurn:
(W)     shr (1|M0) r8.1<1>:ud r3.7<0;1,0>:ud 1:w {A@1}
(W)     cmp (1|M0) (ne)f0.0 null<1>:ud r8.1<0;1,0>:ud r3.4<0;1,0>:ud {A@1}
(W&f0.0) jmpi LPassed
(W)     and (1|M0) r8.2<1>:ud r3.7<0;1,0>:ud 1:uw {A@1}
(W)     cmp (1|M0) (eq)f1.0 null<1>:ud r8.2<0;1,0>:ud r3.5<0;1,0>:ud {A@1}
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r3.7<0;1,0>:ud 0:uw {A@1}
(W)     add (1|M0) r16.0<1>:ud r8.0<0;1,0>:ud 0:uw {A@1}
(W)     add (1|M0) r17.0<1>:ud r8.0<0;1,0>:ud 256:uw
(W)     add (1|M0) r18.0<1>:ud r8.0<0;1,0>:ud 512:uw
(W)     add (1|M0) r19.0<1>:ud r8.0<0;1,0>:ud 768:uw
(W)     add (1|M0) r20.0<1>:ud r8.0<0;1,0>:ud 1024:uw
(W)     add (1|M0) r21.0<1>:ud r8.0<0;1,0>:ud 1280:uw
(W)     add (1|M0) r22.0<1>:ud r8.0<0;1,0>:ud 1536:uw
(W)     add (1|M0) r23.0<1>:ud r8.0<0;1,0>:ud 1792:uw
(W)     add (1|M0) r24.0<1>:ud r8.0<0;1,0>:ud 2048:uw
(W)     add (1|M0) r25.0<1>:ud r8.0<0;1,0>:ud 2304:uw
(W)     add (1|M0) r26.0<1>:ud r8.0<0;1,0>:ud 2560:uw
(W)     add (1|M0) r27.0<1>:ud r8.0<0;1,0>:ud 2816:uw
(W)     add (1|M0) r28.0<1>:ud r8.0<0;1,0>:ud 3072:uw
(W)     add (1|M0) r29.0<1>:ud r8.0<0;1,0>:ud 3328:uw
(W)     add (1|M0) r30.0<1>:ud r8.0<0;1,0>:ud 3584:uw
(W)     add (1|M0) r31.0<1>:ud r8.0<0;1,0>:ud 3840:uw
(W&f0.0) jmpi LFirst
(W)     send.slm (1|M0) r32 r16 null:0 0x0 0x0280F500 {A@1,$0}
(W)     send.slm (1|M0) r40 r17 null:0 0x0 0x0280F500 {A@1,$1}
(W)     send.slm (1|M0) r48 r18 null:0 0x0 0x0280F500 {A@1,$2}
(W)     send.slm (1|M0) r56 r19 null:0 0x0 0x0280F500 {A@1,$3}
(W)     send.slm (1|M0) r64 r20 null:0 0x0 0x0280F500 {A@1,$4}
(W)     send.slm (1|M0) r72 r21 null:0 0x0 0x0280F500 {A@1,$5}
(W)     send.slm (1|M0) r80 r22 null:0 0x0 0x0280F500 {A@1,$7}
(W)     send.slm (1|M0) r88 r23 null:0 0x0 0x0280F500 {A@1,$8}
        sync.allwr ($0,$1,$2,$3,$4,$5,$7,$8)
(W)     jmpi LAdd
LFirst:
(W)     mov (1|M0) a0.15<1>:uw 1024:uw {A@1}
LClear:
(W)     mov (16|M0) r[a0.15]<1>:ud 0x0:ud {A@1}
(W)     mov (16|M0) r[a0.15,64]<1>:ud 0x0:ud
(W)     add (1|M0) a0.15<1>:uw a0.15<0;1,0>:uw 128:uw {A@1}
(W)     cmp (1|M0) (lt)f0.0 null<1>:uw a0.15<0;1,0>:uw 3072:uw {A@1}
(W&f0.0) jmpi LClear
        sync.nop null {A@1}
LAdd:
(W)     mad (16|M0) r32.0<1>:f r32.0<1;0>:f r128.0<1;0>:f r128.0<1>:f
(W)     mad (16|M0) r34.0<1>:f r34.0<1;0>:f r130.0<1;0>:f r130.0<1>:f
(W)     mad (16|M0) r36.0<1>:f r36.0<1;0>:f r132.0<1;0>:f r132.0<1>:f
(W)     mad (16|M0) r38.0<1>:f r38.0<1;0>:f r134.0<1;0>:f r134.0<1>:f
(W)     mad (16|M0) r40.0<1>:f r40.0<1;0>:f r136.0<1;0>:f r136.0<1>:f
(W)     mad (16|M0) r42.0<1>:f r42.0<1;0>:f r138.0<1;0>:f r138.0<1>:f
(W)     mad (16|M0) r44.0<1>:f r44.0<1;0>:f r140.0<1;0>:f r140.0<1>:f
(W)     mad (16|M0) r46.0<1>:f r46.0<1;0>:f r142.0<1;0>:f r142.0<1>:f
(W)     mad (16|M0) r48.0<1>:f r48.0<1;0>:f r144.0<1;0>:f r144.0<1>:f
(W)     mad (16|M0) r50.0<1>:f r50.0<1;0>:f r146.0<1;0>:f r146.0<1>:f
(W)     mad (16|M0) r52.0<1>:f r52.0<1;0>:f r148.0<1;0>:f r148.0<1>:f
(W)     mad (16|M0) r54.0<1>:f r54.0<1;0>:f r150.0<1;0>:f r150.0<1>:f
(W)     mad (16|M0) r56.0<1>:f r56.0<1;0>:f r152.0<1;0>:f r152.0<1>:f
(W)     mad (16|M0) r58.0<1>:f r58.0<1;0>:f r154.0<1;0>:f r154.0<1>:f
(W)     mad (16|M0) r60.0<1>:f r60.0<1;0>:f r156.0<1;0>:f r156.0<1>:f
(W)     mad (16|M0) r62.0<1>:f r62.0<1;0>:f r158.0<1;0>:f r158.0<1>:f
(W)     mad (16|M0) r64.0<1>:f r64.0<1;0>:f r160.0<1;0>:f r160.0<1>:f
(W)     mad (16|M0) r66.0<1>:f r66.0<1;0>:f r162.0<1;0>:f r162.0<1>:f
(W)     mad (16|M0) r68.0<1>:f r68.0<1;0>:f r164.0<1;0>:f r164.0<1>:f
(W)     mad (16|M0) r70.0<1>:f r70.0<1;0>:f r166.0<1;0>:f r166.0<1>:f
(W)     mad (16|M0) r72.0<1>:f r72.0<1;0>:f r168.0<1;0>:f r168.0<1>:f
(W)     mad (16|M0) r74.0<1>:f r74.0<1;0>:f r170.0<1;0>:f r170.0<1>:f
(W)     mad (16|M0) r76.0<1>:f r76.0<1;0>:f r172.0<1;0>:f r172.0<1>:f
(W)     mad (16|M0) r78.0<1>:f r78.0<1;0>:f r174.0<1;0>:f r174.0<1>:f
(W)     mad (16|M0) r80.0<1>:f r80.0<1;0>:f r176.0<1;0>:f r176.0<1>:f
(W)     mad (16|M0) r82.0<1>:f r82.0<1;0>:f r178.0<1;0>:f r178.0<1>:f
(W)     mad (16|M0) r84.0<1>:f r84.0<1;0>:f r180.0<1;0>:f r180.0<1>:f
(W)     mad (16|M0) r86.0<1>:f r86.0<1;0>:f r182.0<1;0>:f r182.0<1>:f
(W)     mad (16|M0) r88.0<1>:f r88.0<1;0>:f r184.0<1;0>:f r184.0<1>:f
(W)     mad (16|M0) r90.0<1>:f r90.0<1;0>:f r186.0<1;0>:f r186.0<1>:f
(W)     mad (16|M0) r92.0<1>:f r92.0<1;0>:f r188.0<1;0>:f r188.0<1>:f
(W)     mad (16|M0) r94.0<1>:f r94.0<1;0>:f r190.0<1;0>:f r190.0<1>:f
(W&f1.0) send.slm (1|M0) null r16 r32:8 0x0 0x0200F504 {A@1,$0}
(W&f1.0) send.slm (1|M0) null r17 r40:8 0x0 0x0200F504 {A@1,$1}
(W&f1.0) send.slm (1|M0) null r18 r48:8 0x0 0x0200F504 {A@1,$2}
(W&f1.0) send.slm (1|M0) null r19 r56:8 0x0 0x0200F504 {A@1,$3}
(W&f1.0) send.slm (1|M0) null r20 r64:8 0x0 0x0200F504 {A@1,$4}
(W&f1.0) send.slm (1|M0) null r21 r72:8 0x0 0x0200F504 {A@1,$5}
(W&f1.0) send.slm (1|M0) null r22 r80:8 0x0 0x0200F504 {A@1,$7}
(W&f1.0) send.slm (1|M0) null r23 r88:8 0x0 0x0200F504 {A@1,$8}
        sync.allrd null
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r3.7<0;1,0>:ud 0:uw {A@1}
(W&f0.0) jmpi LFirst2
(W)     send.slm (1|M0) r32 r24 null:0 0x0 0x0280F500 {A@1,$0}
(W)     send.slm (1|M0) r40 r25 null:0 0x0 0x0280F500 {A@1,$1}
(W)     send.slm (1|M0) r48 r26 null:0 0x0 0x0280F500 {A@1,$2}
(W)     send.slm (1|M0) r56 r27 null:0 0x0 0x0280F500 {A@1,$3}
(W)     send.slm (1|M0) r64 r28 null:0 0x0 0x0280F500 {A@1,$4}
(W)     send.slm (1|M0) r72 r29 null:0 0x0 0x0280F500 {A@1,$5}
(W)     send.slm (1|M0) r80 r30 null:0 0x0 0x0280F500 {A@1,$7}
(W)     send.slm (1|M0) r88 r31 null:0 0x0 0x0280F500 {A@1,$8}
        sync.allwr ($0,$1,$2,$3,$4,$5,$7,$8)
(W)     jmpi LAdd2
LFirst2:
(W)     mov (1|M0) a0.15<1>:uw 1024:uw {A@1}
LClear2:
(W)     mov (16|M0) r[a0.15]<1>:ud 0x0:ud {A@1}
(W)     mov (16|M0) r[a0.15,64]<1>:ud 0x0:ud
(W)     add (1|M0) a0.15<1>:uw a0.15<0;1,0>:uw 128:uw {A@1}
(W)     cmp (1|M0) (lt)f0.0 null<1>:uw a0.15<0;1,0>:uw 3072:uw {A@1}
(W&f0.0) jmpi LClear2
        sync.nop null {A@1}
LAdd2:
(W)     mad (16|M0) r32.0<1>:f r32.0<1;0>:f r192.0<1;0>:f r192.0<1>:f
(W)     mad (16|M0) r34.0<1>:f r34.0<1;0>:f r194.0<1;0>:f r194.0<1>:f
(W)     mad (16|M0) r36.0<1>:f r36.0<1;0>:f r196.0<1;0>:f r196.0<1>:f
(W)     mad (16|M0) r38.0<1>:f r38.0<1;0>:f r198.0<1;0>:f r198.0<1>:f
(W)     mad (16|M0) r40.0<1>:f r40.0<1;0>:f r200.0<1;0>:f r200.0<1>:f
(W)     mad (16|M0) r42.0<1>:f r42.0<1;0>:f r202.0<1;0>:f r202.0<1>:f
(W)     mad (16|M0) r44.0<1>:f r44.0<1;0>:f r204.0<1;0>:f r204.0<1>:f
(W)     mad (16|M0) r46.0<1>:f r46.0<1;0>:f r206.0<1;0>:f r206.0<1>:f
(W)     mad (16|M0) r48.0<1>:f r48.0<1;0>:f r208.0<1;0>:f r208.0<1>:f
(W)     mad (16|M0) r50.0<1>:f r50.0<1;0>:f r210.0<1;0>:f r210.0<1>:f
(W)     mad (16|M0) r52.0<1>:f r52.0<1;0>:f r212.0<1;0>:f r212.0<1>:f
(W)     mad (16|M0) r54.0<1>:f r54.0<1;0>:f r214.0<1;0>:f r214.0<1>:f
(W)     mad (16|M0) r56.0<1>:f r56.0<1;0>:f r216.0<1;0>:f r216.0<1>:f
(W)     mad (16|M0) r58.0<1>:f r58.0<1;0>:f r218.0<1;0>:f r218.0<1>:f
(W)     mad (16|M0) r60.0<1>:f r60.0<1;0>:f r220.0<1;0>:f r220.0<1>:f
(W)     mad (16|M0) r62.0<1>:f r62.0<1;0>:f r222.0<1;0>:f r222.0<1>:f
(W)     mad (16|M0) r64.0<1>:f r64.0<1;0>:f r224.0<1;0>:f r224.0<1>:f
(W)     mad (16|M0) r66.0<1>:f r66.0<1;0>:f r226.0<1;0>:f r226.0<1>:f
(W)     mad (16|M0) r68.0<1>:f r68.0<1;0>:f r228.0<1;0>:f r228.0<1>:f
(W)     mad (16|M0) r70.0<1>:f r70.0<1;0>:f r230.0<1;0>:f r230.0<1>:f
(W)     mad (16|M0) r72.0<1>:f r72.0<1;0>:f r232.0<1;0>:f r232.0<1>:f
(W)     mad (16|M0) r74.0<1>:f r74.0<1;0>:f r234.0<1;0>:f r234.0<1>:f
(W)     mad (16|M0) r76.0<1>:f r76.0<1;0>:f r236.0<1;0>:f r236.0<1>:f
(W)     mad (16|M0) r78.0<1>:f r78.0<1;0>:f r238.0<1;0>:f r238.0<1>:f
(W)     mad (16|M0) r80.0<1>:f r80.0<1;0>:f r240.0<1;0>:f r240.0<1>:f
(W)     mad (16|M0) r82.0<1>:f r82.0<1;0>:f r242.0<1;0>:f r242.0<1>:f
(W)     mad (16|M0) r84.0<1>:f r84.0<1;0>:f r244.0<1;0>:f r244.0<1>:f
(W)     mad (16|M0) r86.0<1>:f r86.0<1;0>:f r246.0<1;0>:f r246.0<1>:f
(W)     mad (16|M0) r88.0<1>:f r88.0<1;0>:f r248.0<1;0>:f r248.0<1>:f
(W)     mad (16|M0) r90.0<1>:f r90.0<1;0>:f r250.0<1;0>:f r250.0<1>:f
(W)     mad (16|M0) r92.0<1>:f r92.0<1;0>:f r252.0<1;0>:f r252.0<1>:f
(W)     mad (16|M0) r94.0<1>:f r94.0<1;0>:f r254.0<1;0>:f r254.0<1>:f
(W&f1.0) send.slm (1|M0) null r24 r32:8 0x0 0x0200F504 {A@1,$0}
(W&f1.0) send.slm (1|M0) null r25 r40:8 0x0 0x0200F504 {A@1,$1}
(W&f1.0) send.slm (1|M0) null r26 r48:8 0x0 0x0200F504 {A@1,$2}
(W&f1.0) send.slm (1|M0) null r27 r56:8 0x0 0x0200F504 {A@1,$3}
(W&f1.0) send.slm (1|M0) null r28 r64:8 0x0 0x0200F504 {A@1,$4}
(W&f1.0) send.slm (1|M0) null r29 r72:8 0x0 0x0200F504 {A@1,$5}
(W&f1.0) send.slm (1|M0) null r30 r80:8 0x0 0x0200F504 {A@1,$7}
(W&f1.0) send.slm (1|M0) null r31 r88:8 0x0 0x0200F504 {A@1,$8}
        sync.allrd null
(W)     send.slm (1|M0) r12 r0 null:0 0x0 0x0210001F {A@1,$15}
        sync.nop null {$15.dst}
LPassed:
(W)     send.gtwy (1|M0) null r9 null:0 0x0 0x02000004 {A@1,$6}
        sync.bar null
(W)     add (1|M0) r3.7<1>:ud r3.7<0;1,0>:ud 1:uw {A@1}
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r3.7<0;1,0>:ud r1.4<0;1,0>:ud {A@1}
(W&f0.0) jmpi LTurn

// The factors of eight pixels, those of register tile (2 * output pair + odd) % 8, for all threads of the block: at 28672 + 256 * block + 32 * tile.
        sync.nop null {$6.src}
(W)     shl (1|M0) r8.1<1>:ud r3.4<0;1,0>:ud 1:w {A@1}
(W)     add (1|M0) r8.1<1>:ud r8.1<0;1,0>:ud r3.5<0;1,0>:ud {A@1}
(W)     and (1|M0) r8.1<1>:ud r8.1<0;1,0>:ud 7:uw {A@1}
(W)     shl (1|M0) r8.2<1>:ud r8.1<0;1,0>:ud 9:w {A@1}
(W)     add (1|M0) r12.0<1>:ud r8.0<0;1,0>:ud r8.2<0;1,0>:ud {A@1}
(W)     add (1|M0) r13.0<1>:ud r12.0<0;1,0>:ud 256:uw {A@1}
(W)     send.slm (1|M0) r16 r12 null:0 0x0 0x0280F500 {A@1,$0}
(W)     send.slm (1|M0) r24 r13 null:0 0x0 0x0280F500 {A@1,$1}
        sync.allwr ($0,$1)
(W)     mov (1|M0) a0.12<1>:uw 512:uw {A@1}
(W)     mov (1|M0) a0.13<1>:uw 1280:uw {A@1}
LFactor:
(W)     mov (4|M0) r32.0<1>:ud r[a0.12]<2;1,0>:ud {A@1}
(W)     mov (4|M0) r32.4<1>:ud r[a0.12,256]<2;1,0>:ud {A@1}
(W)     mov (4|M0) r33.0<1>:ud r[a0.12,4]<2;1,0>:ud {A@1}
(W)     mov (4|M0) r33.4<1>:ud r[a0.12,260]<2;1,0>:ud {A@1}
(W)     add (8|M0) r34.0<1>:f r32.0<1;1,0>:f r33.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r35.0<1>:ud r34.4<1;1,0>:ud {A@1}
(W)     add (4|M0) r36.0<1>:f r34.0<1;1,0>:f r35.0<1;1,0>:f {A@1}
(W)     add (1|M0) r37.0<1>:f r36.0<0;1,0>:f r36.2<0;1,0>:f {A@1}
(W)     add (1|M0) r37.1<1>:f r36.1<0;1,0>:f r36.3<0;1,0>:f {A@1}
(W)     add (1|M0) r37.2<1>:f r37.0<0;1,0>:f r37.1<0;1,0>:f {A@1}
(W)     mov (1|M0) r[a0.13]<1>:ud r37.2<0;1,0>:ud {A@1}
(W)     add (1|M0) a0.12<1>:uw a0.12<0;1,0>:uw 32:uw {A@1}
(W)     add (1|M0) a0.13<1>:uw a0.13<0;1,0>:uw 4:uw {A@1}
(W)     cmp (1|M0) (lt)f0.0 null<1>:uw a0.13<0;1,0>:uw 1312:uw {A@1}
(W&f0.0) jmpi LFactor
(W)     shl (1|M0) r39.0<1>:ud r1.4<0;1,0>:ud 4:w {A@1}
(W)     mov (1|M0) r39.1<1>:f r39.0<0;1,0>:ud {A@1}
        sync.nop null {A@1}
(W)     math.inv (1|M0) r39.2<1>:f r39.1<0;1,0>:f {$2}
        sync.nop null {$2.dst}
(W)     mul (8|M0) r41.0<1>:f r40.0<1;1,0>:f r39.2<0;1,0>:f {A@1}
(W)     cmp (8|M0) (eq)f0.0 null<1>:f r40.0<1;1,0>:f r39.1<0;1,0>:f {A@1}
(W&~f0.0) sel (8|M0) r41.0<1>:f r41.0<1;1,0>:f 1.0:f {A@1}
(W)     add (8|M0) r41.0<1>:f r41.0<1;1,0>:f 1e-12:f {A@1}
        sync.nop null {A@1}
(W)     math.rsqt (8|M0) r41.0<1>:f r41.0<1;1,0>:f {$2}
        sync.nop null {$2.dst}
(W)     shl (1|M0) r8.3<1>:ud r3.6<0;1,0>:ud 8:w {A@1}
(W)     add (1|M0) r12.0<1>:ud r8.3<0;1,0>:ud 28672:uw {A@1}
(W)     shl (1|M0) r8.2<1>:ud r8.1<0;1,0>:ud 5:w {A@1}
(W)     add (1|M0) r13.0<1>:ud r12.0<0;1,0>:ud r8.2<0;1,0>:ud {A@1}
(W)     send.slm (1|M0) null r13 r41:1 0x0 0x0200B704 {A@1,$0}
        sync.allrd null
(W)     send.slm (1|M0) r38 r0 null:0 0x0 0x0210001F {A@1,$15}
        sync.nop null {$15.dst}
(W)     send.gtwy (1|M0) null r9 null:0 0x0 0x02000004 {A@1,$6}
        sync.bar null
(W)     send.slm (1|M0) r112 r12 null:0 0x0 0x0280F500 {A@1,$0}
        sync.nop null {$0.dst}
// r104..111: the same by runs of eight pixels
(W)     mov (4|M0) r104.0<1>:ud r112.0<1;1,0>:ud {A@1}
(W)     mov (4|M0) r104.4<1>:ud r113.0<1;1,0>:ud
(W)     mov (4|M0) r105.0<1>:ud r114.0<1;1,0>:ud
(W)     mov (4|M0) r105.4<1>:ud r115.0<1;1,0>:ud
(W)     mov (4|M0) r106.0<1>:ud r116.0<1;1,0>:ud
(W)     mov (4|M0) r106.4<1>:ud r117.0<1;1,0>:ud
(W)     mov (4|M0) r107.0<1>:ud r118.0<1;1,0>:ud
(W)     mov (4|M0) r107.4<1>:ud r119.0<1;1,0>:ud
(W)     mov (4|M0) r108.0<1>:ud r112.4<1;1,0>:ud
(W)     mov (4|M0) r108.4<1>:ud r113.4<1;1,0>:ud
(W)     mov (4|M0) r109.0<1>:ud r114.4<1;1,0>:ud
(W)     mov (4|M0) r109.4<1>:ud r115.4<1;1,0>:ud
(W)     mov (4|M0) r110.0<1>:ud r116.4<1;1,0>:ud
(W)     mov (4|M0) r110.4<1>:ud r117.4<1;1,0>:ud
(W)     mov (4|M0) r111.0<1>:ud r118.4<1;1,0>:ud
(W)     mov (4|M0) r111.4<1>:ud r119.4<1;1,0>:ud
        sync.nop null {$14.dst}

// Eight runs of eight pixels, 256 bytes of y each: runs 0-3 rows 0-3 of tiles 2j and 2j + 1, runs 4-7 rows 4-7.
// r11.0 address of the run in y, r11.1 its first column, r11.2 runs left, r11.4 the block's first column; a0.15 outputs 8-15 of
// tile 2j, a0.14 of the next tile, a0.13 the run's factors.
(W)     mov (1|M0) r11.1<1>:ud r11.4<0;1,0>:ud {A@1}
(W)     mov (1|M0) r11.2<1>:ud 8:uw {A@1}
(W)     mov (1|M0) a0.15<1>:uw 4352:uw {A@1}
(W)     mov (1|M0) a0.14<1>:uw 4864:uw {A@1}
(W)     mov (1|M0) a0.13<1>:uw 3328:uw {A@1}
LRun:
(W)     mov (8|M0) r13.0<1>:ud r[a0.13]<1;1,0>:ud {A@1}
(W)     mov (1|M0) r8.0<1>:ud r11.0<0;1,0>:ud {A@1}
(W)     add (1|M0) r11.3<1>:ud r11.1<0;1,0>:ud 8:uw {A@1}
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r11.3<0;1,0>:ud r1.0<0;1,0>:ud {A@1}
(W&f0.0) cmp (1|M0) (ne)f0.0 null<1>:ud r10.7<0;1,0>:ud 0:uw {A@1}
(W)     mul (16|M0) r32.0<1>:f r14.0<1;1,0>:f r13.0<0;1,0>:f {A@1}
(W)     mul (16|M0) r34.0<1>:f r14.0<1;1,0>:f r13.1<0;1,0>:f
(W)     mul (16|M0) r36.0<1>:f r14.0<1;1,0>:f r13.2<0;1,0>:f
(W)     mul (16|M0) r38.0<1>:f r14.0<1;1,0>:f r13.3<0;1,0>:f
(W)     mul (16|M0) r40.0<1>:f r14.0<1;1,0>:f r13.4<0;1,0>:f
(W)     mul (16|M0) r42.0<1>:f r14.0<1;1,0>:f r13.5<0;1,0>:f
(W)     mul (16|M0) r44.0<1>:f r14.0<1;1,0>:f r13.6<0;1,0>:f
(W)     mul (16|M0) r46.0<1>:f r14.0<1;1,0>:f r13.7<0;1,0>:f
        mul (8|M0) r16.0<1>:f r32.0<1;1,0>:f r[a0.15,-256]<1;1,0>:f {A@1}
        mul (8|M0) r17.0<1>:f r33.0<1;1,0>:f r[a0.15,0]<1;1,0>:f
        mul (8|M0) r18.0<1>:f r34.0<1;1,0>:f r[a0.15,-224]<1;1,0>:f
        mul (8|M0) r19.0<1>:f r35.0<1;1,0>:f r[a0.15,32]<1;1,0>:f
        mul (8|M0) r20.0<1>:f r36.0<1;1,0>:f r[a0.15,-192]<1;1,0>:f
        mul (8|M0) r21.0<1>:f r37.0<1;1,0>:f r[a0.15,64]<1;1,0>:f
        mul (8|M0) r22.0<1>:f r38.0<1;1,0>:f r[a0.15,-160]<1;1,0>:f
        mul (8|M0) r23.0<1>:f r39.0<1;1,0>:f r[a0.15,96]<1;1,0>:f
        mul (8|M0) r24.0<1>:f r40.0<1;1,0>:f r[a0.14,-256]<1;1,0>:f
        mul (8|M0) r25.0<1>:f r41.0<1;1,0>:f r[a0.14,0]<1;1,0>:f
        mul (8|M0) r26.0<1>:f r42.0<1;1,0>:f r[a0.14,-224]<1;1,0>:f
        mul (8|M0) r27.0<1>:f r43.0<1;1,0>:f r[a0.14,32]<1;1,0>:f
        mul (8|M0) r28.0<1>:f r44.0<1;1,0>:f r[a0.14,-192]<1;1,0>:f
        mul (8|M0) r29.0<1>:f r45.0<1;1,0>:f r[a0.14,64]<1;1,0>:f
        mul (8|M0) r30.0<1>:f r46.0<1;1,0>:f r[a0.14,-160]<1;1,0>:f
        mul (8|M0) r31.0<1>:f r47.0<1;1,0>:f r[a0.14,96]<1;1,0>:f
// v / (1 + exp(-v)), exp as 2^(-v / ln 2)
(W)     mul (16|M0) r48.0<1>:f r16.0<1;1,0>:f -1.442695e+00:f {A@1}
(W)     mul (16|M0) r50.0<1>:f r18.0<1;1,0>:f -1.442695e+00:f
(W)     mul (16|M0) r52.0<1>:f r20.0<1;1,0>:f -1.442695e+00:f
(W)     mul (16|M0) r54.0<1>:f r22.0<1;1,0>:f -1.442695e+00:f
(W)     mul (16|M0) r56.0<1>:f r24.0<1;1,0>:f -1.442695e+00:f
(W)     mul (16|M0) r58.0<1>:f r26.0<1;1,0>:f -1.442695e+00:f
(W)     mul (16|M0) r60.0<1>:f r28.0<1;1,0>:f -1.442695e+00:f
(W)     mul (16|M0) r62.0<1>:f r30.0<1;1,0>:f -1.442695e+00:f
        sync.nop null {A@1}
(W)     math.exp (16|M0) r48.0<1>:f r48.0<1;1,0>:f {$0}
(W)     math.exp (16|M0) r50.0<1>:f r50.0<1;1,0>:f {$1}
(W)     math.exp (16|M0) r52.0<1>:f r52.0<1;1,0>:f {$2}
(W)     math.exp (16|M0) r54.0<1>:f r54.0<1;1,0>:f {$3}
(W)     math.exp (16|M0) r56.0<1>:f r56.0<1;1,0>:f {$4}
(W)     math.exp (16|M0) r58.0<1>:f r58.0<1;1,0>:f {$5}
(W)     math.exp (16|M0) r60.0<1>:f r60.0<1;1,0>:f {$7}
(W)     math.exp (16|M0) r62.0<1>:f r62.0<1;1,0>:f {$8}
(W)     add (16|M0) r48.0<1>:f r48.0<1;1,0>:f 1.0:f {$0.dst}
(W)     add (16|M0) r50.0<1>:f r50.0<1;1,0>:f 1.0:f {$1.dst}
(W)     add (16|M0) r52.0<1>:f r52.0<1;1,0>:f 1.0:f {$2.dst}
(W)     add (16|M0) r54.0<1>:f r54.0<1;1,0>:f 1.0:f {$3.dst}
(W)     add (16|M0) r56.0<1>:f r56.0<1;1,0>:f 1.0:f {$4.dst}
(W)     add (16|M0) r58.0<1>:f r58.0<1;1,0>:f 1.0:f {$5.dst}
(W)     add (16|M0) r60.0<1>:f r60.0<1;1,0>:f 1.0:f {$7.dst}
(W)     add (16|M0) r62.0<1>:f r62.0<1;1,0>:f 1.0:f {$8.dst}
        sync.nop null {A@1}
(W)     math.inv (16|M0) r48.0<1>:f r48.0<1;1,0>:f {$0}
(W)     math.inv (16|M0) r50.0<1>:f r50.0<1;1,0>:f {$1}
(W)     math.inv (16|M0) r52.0<1>:f r52.0<1;1,0>:f {$2}
(W)     math.inv (16|M0) r54.0<1>:f r54.0<1;1,0>:f {$3}
(W)     math.inv (16|M0) r56.0<1>:f r56.0<1;1,0>:f {$4}
(W)     math.inv (16|M0) r58.0<1>:f r58.0<1;1,0>:f {$5}
(W)     math.inv (16|M0) r60.0<1>:f r60.0<1;1,0>:f {$7}
(W)     math.inv (16|M0) r62.0<1>:f r62.0<1;1,0>:f {$8}
(W)     mul (16|M0) r16.0<1>:f r16.0<1;1,0>:f r48.0<1;1,0>:f {$0.dst}
(W)     mul (16|M0) r18.0<1>:f r18.0<1;1,0>:f r50.0<1;1,0>:f {$1.dst}
(W)     mul (16|M0) r20.0<1>:f r20.0<1;1,0>:f r52.0<1;1,0>:f {$2.dst}
(W)     mul (16|M0) r22.0<1>:f r22.0<1;1,0>:f r54.0<1;1,0>:f {$3.dst}
(W)     mul (16|M0) r24.0<1>:f r24.0<1;1,0>:f r56.0<1;1,0>:f {$4.dst}
(W)     mul (16|M0) r26.0<1>:f r26.0<1;1,0>:f r58.0<1;1,0>:f {$5.dst}
(W)     mul (16|M0) r28.0<1>:f r28.0<1;1,0>:f r60.0<1;1,0>:f {$7.dst}
(W)     mul (16|M0) r30.0<1>:f r30.0<1;1,0>:f r62.0<1;1,0>:f {$8.dst}
        sync.nop null {A@1}
(W)     mov (16|M0) r64.0<2>:hf r16.0<1;1,0>:f
(W)     mov (16|M0) r68.0<2>:hf r18.0<1;1,0>:f
(W)     mov (16|M0) r72.0<2>:hf r20.0<1;1,0>:f
(W)     mov (16|M0) r76.0<2>:hf r22.0<1;1,0>:f
(W)     mov (16|M0) r80.0<2>:hf r24.0<1;1,0>:f
(W)     mov (16|M0) r84.0<2>:hf r26.0<1;1,0>:f
(W)     mov (16|M0) r88.0<2>:hf r28.0<1;1,0>:f
(W)     mov (16|M0) r92.0<2>:hf r30.0<1;1,0>:f
        sync.nop null {A@1}
        sync.allrd null
(W)     mov (16|M0) r96.0<1>:uw r64.0<2;1,0>:uw
(W)     mov (16|M0) r97.0<1>:uw r68.0<2;1,0>:uw
(W)     mov (16|M0) r98.0<1>:uw r72.0<2;1,0>:uw
(W)     mov (16|M0) r99.0<1>:uw r76.0<2;1,0>:uw
(W)     mov (16|M0) r100.0<1>:uw r80.0<2;1,0>:uw
(W)     mov (16|M0) r101.0<1>:uw r84.0<2;1,0>:uw
(W)     mov (16|M0) r102.0<1>:uw r88.0<2;1,0>:uw
(W)     mov (16|M0) r103.0<1>:uw r92.0<2;1,0>:uw
(W&f0.0) send.ugm (1|M0) null r8 r96:8 a0.3 0x2200F504 {ExBSO,A@1,$9}
        sync.nop null {$9.src}
(W)     add (1|M0) r11.0<1>:ud r11.0<0;1,0>:ud 256:uw {A@1}
(W)     add (1|M0) r11.1<1>:ud r11.1<0;1,0>:ud 8:uw {A@1}
(W)     add (1|M0) r11.2<1>:ud r11.2<0;1,0>:ud -1:w {A@1}
(W)     add (1|M0) a0.13<1>:uw a0.13<0;1,0>:uw 32:uw {A@1}
(W)     add (1|M0) a0.15<1>:uw a0.15<0;1,0>:uw 1024:uw {A@1}
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r11.2<0;1,0>:ud 4:uw {A@1}
(W&f0.0) mov (1|M0) a0.15<1>:uw 4480:uw {A@1}
(W)     add (1|M0) a0.14<1>:uw a0.15<0;1,0>:uw 512:uw {A@1}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r11.2<0;1,0>:ud 0:uw {A@1}
(W&f0.0) jmpi LRun
(W)     jmpi LEnd
// A thread without work: as many signals and waits as the others, one each for every two steps, for every tile and for the factors.
LIdle:
(W)     add (1|M0) r10.5<1>:ud r10.5<0;1,0>:ud 1:uw {A@1}
(W)     shr (1|M0) r10.5<1>:ud r10.5<0;1,0>:ud 1:w {A@1}
(W)     add3 (1|M0) r10.5<1>:ud r10.5<0;0>:ud r1.4<0;0>:ud 1:uw {A@1}
(W)     mov (8|M0) r9.0<1>:ud 0x0:ud {A@1}
(W)     mov (2|M0) r9.10<1>:ub r0.11<0;1,0>:ub {A@1}
LIdleRound:
(W)     send.gtwy (1|M0) null r9 null:0 0x0 0x02000004 {A@1,$6}
        sync.bar null
(W)     add (1|M0) r10.5<1>:ud r10.5<0;1,0>:ud -1:w {A@1}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r10.5<0;1,0>:ud 0:uw {A@1}
(W&f0.0) jmpi LIdleRound
LEnd:
        sync.allwr null
        sync.allrd null
(W)     mov (8|M0) r240.0<1>:ud r0.0<1;1,0>:ud {A@1}
(W)     send.gtwy (1|M0)         null     r240    null:0  0x0            0x02000010           {EOT,A@1}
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
