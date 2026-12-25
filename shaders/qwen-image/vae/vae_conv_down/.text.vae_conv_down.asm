// y += conv(x) + bias for the 3x3 convolution with stride 2 that halves the picture in the VAE encoder, FP16 inputs, FP32 sums.
// Its output pixel (X, Y) is the pixel (2X + 1, 2Y + 1) of the same convolution at full size, with the same order of additions.
// Args: x, weights, bias, y, width and height (of y), stride, groups (of 16 inputs), tiles (of 16 outputs), odd, stride_out,
// chunk (output pairs a group of threads shares, up to 9).
// x (FP16, written by vae_prep_down): [row + 1][group][pixel][16 channels], `stride` pixels a group's row: from 0 the image's
// even columns, from `odd` its odd ones; zero below and right of the picture. y (FP32): [row + 1][group][column + 1][16],
// stride_out columns.
// Derived from vae_conv (threads-in-step), which explains the sharing of loads below.
// weights: per tile, tap and group two dpas operands of 256 bytes, outputs 0-7 and 8-15: dword i * 8 + l = inputs 2i, 2i + 1 of
// output l. bias: 16 floats a tile.
// A pair of threads: 64 pixels of a row by 32 outputs, a thread one tile of 16 outputs. Both need the same pixels, so the even one
// loads pixels 0-31 and the odd one 32-63 (dpasw). Eight pixel tiles t: rows 0-3 are pixels 4t..4t+3, rows 4-7 are 32+4t...
// 64 threads a group. Pair i of the grid has output pair i % chunk and pixel block i / chunk. Grid: (ceil(ceil(width / 64) * height
// * chunk / 32), 1, ceil(ceil(tiles / 2) / chunk)). Jumps depend on the pair's pixels and outputs only.
//
// r128 + 16t: sums of outputs 0-7, + 8: of 8-15. r16..47 pixels and r80..95 weights of an even step, r48..79 and r96..111 of an odd
// one ($8 $9 $10 and $11 $12 $13); r4 r5 r6 addresses of the next step; r14 r15 bias ($14). $0..$7 the matrix steps in turn.
// r9.1 odd thread, r9.6 row of y, r9.7 block of 64 columns of y; r10.0 bytes a row of a group, r10.3 groups left, r10.5 steps left,
// r10.6 tile, r10.7 whether it exists. r10.1 r10.2 r112.0 the address corrections at the end of the next three column taps (r10.4
// holds one while they move up), r113.0..2 the same for the lines loaded ahead.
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
// steps: groups * 9 taps
(W)     mul (1|M0) r10.5<1>:ud r1.3<0;1,0>:ud 9:uw {A@1}
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r10.5<0;1,0>:ud 0:uw {A@1}
(W&f0.0) jmpi LEnd
// item = group * 32 + pair; pixel block = item / chunk, output pair = the rest; row = pixel block / blocks a row
(W)     and (1|M0) r9.0<1>:ud r0.2<0;1,0>:ud 0xFF:ud {A@1}
(W)     and (1|M0) r9.1<1>:ud r9.0<0;1,0>:ud 1:uw {A@1}
(W)     shr (1|M0) r9.2<1>:ud r9.0<0;1,0>:ud 1:w {A@1}
(W)     shl (1|M0) r9.3<1>:ud r0.1<0;1,0>:ud 5:w {A@1}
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
// bytes: r10.0 a row of one group, r11.1 a row of all groups
(W)     shl (1|M0) r10.0<1>:ud r1.2<0;1,0>:ud 5:w {A@1}
(W)     mul (1|M0) r11.1<1>:ud r10.0<0;1,0>:ud r1.6<0;1,0>:uw {A@1}
// output row r9.6 reads the image's rows 2 r9.6 .. + 2, stored one further; output column X starts at the even pixel X
(W)     shl (1|M0) r11.3<1>:ud r9.6<0;1,0>:ud 1:w {A@1}
(W)     add (1|M0) r11.3<1>:ud r11.3<0;1,0>:ud 1:uw {A@1}
(W)     mul (1|M0) r4.0<1>:ud r11.1<0;1,0>:ud r11.6<0;1,0>:uw {A@1}
(W)     shl (1|M0) r11.4<1>:ud r9.7<0;1,0>:ud 6:w {A@1}
(W)     shl (1|M0) r11.5<1>:ud r11.4<0;1,0>:ud 5:w {A@1}
(W)     add (1|M0) r4.0<1>:ud r4.0<0;1,0>:ud r11.5<0;1,0>:ud {A@1}
(W)     shl (1|M0) r11.5<1>:ud r9.1<0;1,0>:ud 10:w {A@1}
(W)     add (1|M0) r4.0<1>:ud r4.0<0;1,0>:ud r11.5<0;1,0>:ud {A@1}
(W)     add (1|M0) r5.0<1>:ud r4.0<0;1,0>:ud 512:uw {A@1}
// The three column taps of a row read even X, odd X and even X + 1. When a tap's groups are done the address is one row further.
// From there: to odd X in this row (r10.1), to even X + 1 in this row (r10.2), and to even X in that row (r112.0). The three take
// turns in r10.1; r113 has a copy for the lines loaded ahead.
(W)     shl (1|M0) r112.1<1>:ud r1.5<0;1,0>:ud 5:w {A@1}
(W)     add (1|M0) r10.1<1>:d -r11.1<0;1,0>:d r112.1<0;1,0>:d {A@1}
(W)     add (1|M0) r10.2<1>:d -r11.1<0;1,0>:d 32:w {A@1}
(W)     add (1|M0) r10.2<1>:d r10.2<0;1,0>:d -r112.1<0;1,0>:d {A@1}
(W)     mov (1|M0) r112.0<1>:d -32:w {A@1}
(W)     mov (1|M0) r113.0<1>:d r10.1<0;1,0>:d {A@1}
(W)     mov (1|M0) r113.1<1>:d r10.2<0;1,0>:d {A@1}
(W)     mov (1|M0) r113.2<1>:d -32:w {A@1}
(W)     mov (1|M0) r10.3<1>:ud r1.3<0;1,0>:ud {A@1}
// the weights of a tile: 512 bytes a step
(W)     shl (1|M0) r6.0<1>:ud r10.5<0;1,0>:ud 9:w {A@1}
(W)     mul (1|M0) r6.0<1>:ud r6.0<0;1,0>:ud r10.12<0;1,0>:uw {A@1}
(W)     shl (1|M0) r7.0<1>:ud r10.6<0;1,0>:ud 6:w {A@1}
(W)     send.ugm (1|M0) r14 r7 null:0 a0.2 0x2220D500 {ExBSO,A@1,$14}
// y: ((row + 1) * tiles + tile) * stride_out * 64 + (column + 1) * 64
(W)     add (1|M0) r11.3<1>:ud r9.6<0;1,0>:ud 1:uw {A@1}
(W)     mul (1|M0) r11.0<1>:ud r1.4<0;1,0>:ud r11.6<0;1,0>:uw {A@1}
(W)     add (1|M0) r11.0<1>:ud r11.0<0;1,0>:ud r10.6<0;1,0>:ud {A@1}
(W)     mul (1|M0) r11.0<1>:ud r11.0<0;1,0>:ud r1.12<0;1,0>:uw {A@1}
(W)     add (1|M0) r11.0<1>:ud r11.0<0;1,0>:ud r11.4<0;1,0>:ud {A@1}
(W)     add (1|M0) r11.0<1>:ud r11.0<0;1,0>:ud 1:uw {A@1}
(W)     shl (1|M0) r11.0<1>:ud r11.0<0;1,0>:ud 6:w {A@1}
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
(W)     mov (1|M0) r3.2<1>:ud 4:uw {A@1}
LAhead:
(W)     add (4|M0) r7.0<1>:ud r7.0<1;1,0>:ud r10.0<0;1,0>:ud {A@1}
(W)     add (1|M0) r3.0<1>:d r3.0<0;1,0>:d -1:w
(W)     mov (1|M0) r3.3<1>:ud 0:uw
(W)     cmp (1|M0) (eq)f0.0 null<1>:d r3.0<0;1,0>:d 0:w {I@2}
(W&f0.0) mov (1|M0) r3.3<1>:ud r113.0<0;1,0>:ud {I@1}
(W&f0.0) mov (1|M0) r3.0<1>:ud r1.3<0;1,0>:ud
(W&f0.0) mov (1|M0) r113.0<1>:ud r113.1<0;1,0>:ud
(W&f0.0) mov (1|M0) r113.1<1>:ud r113.2<0;1,0>:ud {I@1}
(W&f0.0) mov (1|M0) r113.2<1>:ud r3.3<0;1,0>:ud {I@4}
(W)     add (4|M0) r7.0<1>:d r7.0<1;1,0>:d r3.3<0;1,0>:d {I@1}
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
(W&f0.0) mov (1|M0) r10.4<1>:d r10.1<0;1,0>:d
(W&f0.0) mov (1|M0) r10.1<1>:d r10.2<0;1,0>:d {I@1}
(W&f0.0) mov (1|M0) r10.2<1>:d r112.0<0;1,0>:d {I@1}
(W&f0.0) mov (1|M0) r112.0<1>:d r10.4<0;1,0>:d {I@3}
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
(W&f0.0) mov (1|M0) r10.4<1>:d r10.1<0;1,0>:d
(W&f0.0) mov (1|M0) r10.1<1>:d r10.2<0;1,0>:d {I@1}
(W&f0.0) mov (1|M0) r10.2<1>:d r112.0<0;1,0>:d {I@1}
(W&f0.0) mov (1|M0) r112.0<1>:d r10.4<0;1,0>:d {I@3}
        sync.nop null {$12.src}
(W)     add (1|M0) r5.0<1>:ud r4.0<0;1,0>:ud 512:uw {I@2}
(W)     add (1|M0) r6.0<1>:ud r6.0<0;1,0>:ud 512:uw {$13.src}
(W)     send.ugm (4|M0) r8 r7 null:0 a0.0 0x22100500 {ExBSO,A@1,$14}
(W)     send.ugm (2|M0) r13 r12 null:0 a0.1 0x22100500 {ExBSO,A@1,$15}
(W)     add (4|M0) r7.0<1>:ud r7.0<1;1,0>:ud r10.0<0;1,0>:ud {$14.src}
(W)     add (1|M0) r3.0<1>:d r3.0<0;1,0>:d -1:w
(W)     mov (1|M0) r3.3<1>:ud 0:uw
(W)     cmp (1|M0) (eq)f0.0 null<1>:d r3.0<0;1,0>:d 0:w {I@2}
(W&f0.0) mov (1|M0) r3.3<1>:ud r113.0<0;1,0>:ud {I@1}
(W&f0.0) mov (1|M0) r3.0<1>:ud r1.3<0;1,0>:ud
(W&f0.0) mov (1|M0) r113.0<1>:ud r113.1<0;1,0>:ud
(W&f0.0) mov (1|M0) r113.1<1>:ud r113.2<0;1,0>:ud {I@1}
(W&f0.0) mov (1|M0) r113.2<1>:ud r3.3<0;1,0>:ud {I@4}
(W)     add (4|M0) r7.0<1>:d r7.0<1;1,0>:d r3.3<0;1,0>:d {I@1}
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
(W&f0.0) mov (1|M0) r10.4<1>:d r10.1<0;1,0>:d
(W&f0.0) mov (1|M0) r10.1<1>:d r10.2<0;1,0>:d {I@1}
(W&f0.0) mov (1|M0) r10.2<1>:d r112.0<0;1,0>:d {I@1}
(W&f0.0) mov (1|M0) r112.0<1>:d r10.4<0;1,0>:d {I@3}
        sync.nop null {$9.src}
(W)     add (1|M0) r5.0<1>:ud r4.0<0;1,0>:ud 512:uw {I@2}
(W)     add (1|M0) r6.0<1>:ud r6.0<0;1,0>:ud 512:uw {$10.src}
(W)     send.ugm (4|M0) r8 r7 null:0 a0.0 0x22100500 {ExBSO,A@1,$14}
(W)     send.ugm (2|M0) r13 r12 null:0 a0.1 0x22100500 {ExBSO,A@1,$15}
(W)     add (4|M0) r7.0<1>:ud r7.0<1;1,0>:ud r10.0<0;1,0>:ud {$14.src}
(W)     add (1|M0) r3.0<1>:d r3.0<0;1,0>:d -1:w
(W)     mov (1|M0) r3.3<1>:ud 0:uw
(W)     cmp (1|M0) (eq)f0.0 null<1>:d r3.0<0;1,0>:d 0:w {I@2}
(W&f0.0) mov (1|M0) r3.3<1>:ud r113.0<0;1,0>:ud {I@1}
(W&f0.0) mov (1|M0) r3.0<1>:ud r1.3<0;1,0>:ud
(W&f0.0) mov (1|M0) r113.0<1>:ud r113.1<0;1,0>:ud
(W&f0.0) mov (1|M0) r113.1<1>:ud r113.2<0;1,0>:ud {I@1}
(W&f0.0) mov (1|M0) r113.2<1>:ud r3.3<0;1,0>:ud {I@4}
(W)     add (4|M0) r7.0<1>:d r7.0<1;1,0>:d r3.3<0;1,0>:d {I@1}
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
// Eight runs of eight pixels, 512 bytes of y each: runs 0-3 rows 0-3 of tiles 2j and 2j + 1, runs 4-7 rows 4-7.
// r11.0 address of the run in y, r11.1 its first column, r11.2 runs left, r11.4 the block's first column; f1.0 add; a0.15 outputs 8-15 of
// tile 2j, a0.14 of the next tile.
(W)     mov (1|M0) r11.1<1>:ud r11.4<0;1,0>:ud {A@1}
(W)     mov (1|M0) r11.2<1>:ud 8:uw {A@1}
// The sums are always added to y, the shortcut. r1.6 is stride_out, never 0, so f1.0 is set.
(W)     cmp (1|M0) (ne)f1.0 null<1>:ud r1.6<0;1,0>:ud 0:uw {A@1}
(W)     mov (1|M0) a0.15<1>:uw 4352:uw {A@1}
(W)     mov (1|M0) a0.14<1>:uw 4864:uw {A@1}
LRun:
        sync.allrd null
(W)     mov (1|M0) r7.0<1>:ud r11.0<0;1,0>:ud {A@1}
(W)     mov (1|M0) r8.0<1>:ud r11.0<0;1,0>:ud {A@1}
(W)     add (1|M0) r11.3<1>:ud r11.1<0;1,0>:ud 8:uw {A@1}
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r11.3<0;1,0>:ud r1.0<0;1,0>:ud {A@1}
(W&f0.0) cmp (1|M0) (ne)f0.0 null<1>:ud r10.7<0;1,0>:ud 0:uw {A@1}
(W&f1.0) send.ugm (1|M0) r32 r7 null:0 a0.3 0x2300F700 {ExBSO,A@1,$2}
        add (8|M0) r16.0<1>:f r[a0.15,-256]<1;1,0>:f r14.0<1;1,0>:f {A@1}
        add (8|M0) r17.0<1>:f r[a0.15,0]<1;1,0>:f r15.0<1;1,0>:f
        add (8|M0) r18.0<1>:f r[a0.15,-224]<1;1,0>:f r14.0<1;1,0>:f
        add (8|M0) r19.0<1>:f r[a0.15,32]<1;1,0>:f r15.0<1;1,0>:f
        add (8|M0) r20.0<1>:f r[a0.15,-192]<1;1,0>:f r14.0<1;1,0>:f
        add (8|M0) r21.0<1>:f r[a0.15,64]<1;1,0>:f r15.0<1;1,0>:f
        add (8|M0) r22.0<1>:f r[a0.15,-160]<1;1,0>:f r14.0<1;1,0>:f
        add (8|M0) r23.0<1>:f r[a0.15,96]<1;1,0>:f r15.0<1;1,0>:f
        add (8|M0) r24.0<1>:f r[a0.14,-256]<1;1,0>:f r14.0<1;1,0>:f
        add (8|M0) r25.0<1>:f r[a0.14,0]<1;1,0>:f r15.0<1;1,0>:f
        add (8|M0) r26.0<1>:f r[a0.14,-224]<1;1,0>:f r14.0<1;1,0>:f
        add (8|M0) r27.0<1>:f r[a0.14,32]<1;1,0>:f r15.0<1;1,0>:f
        add (8|M0) r28.0<1>:f r[a0.14,-192]<1;1,0>:f r14.0<1;1,0>:f
        add (8|M0) r29.0<1>:f r[a0.14,64]<1;1,0>:f r15.0<1;1,0>:f
        add (8|M0) r30.0<1>:f r[a0.14,-160]<1;1,0>:f r14.0<1;1,0>:f
        add (8|M0) r31.0<1>:f r[a0.14,96]<1;1,0>:f r15.0<1;1,0>:f
(W&~f1.0) jmpi LStore
        sync.nop null {$2.dst}
(W)     add (16|M0) r16.0<1>:f r16.0<1;1,0>:f r32.0<1;1,0>:f {A@1}
(W)     add (16|M0) r18.0<1>:f r18.0<1;1,0>:f r34.0<1;1,0>:f
(W)     add (16|M0) r20.0<1>:f r20.0<1;1,0>:f r36.0<1;1,0>:f
(W)     add (16|M0) r22.0<1>:f r22.0<1;1,0>:f r38.0<1;1,0>:f
(W)     add (16|M0) r24.0<1>:f r24.0<1;1,0>:f r40.0<1;1,0>:f
(W)     add (16|M0) r26.0<1>:f r26.0<1;1,0>:f r42.0<1;1,0>:f
(W)     add (16|M0) r28.0<1>:f r28.0<1;1,0>:f r44.0<1;1,0>:f
(W)     add (16|M0) r30.0<1>:f r30.0<1;1,0>:f r46.0<1;1,0>:f
LStore:
(W&f0.0) send.ugm (1|M0) null r8 r16:16 a0.3 0x2200F704 {ExBSO,A@1,$3}
(W)     add (1|M0) r11.0<1>:ud r11.0<0;1,0>:ud 512:uw {A@1}
(W)     add (1|M0) r11.1<1>:ud r11.1<0;1,0>:ud 8:uw {A@1}
(W)     add (1|M0) r11.2<1>:ud r11.2<0;1,0>:ud -1:w {A@1}
(W)     add (1|M0) a0.15<1>:uw a0.15<0;1,0>:uw 1024:uw {A@1}
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r11.2<0;1,0>:ud 4:uw {A@1}
(W&f0.0) mov (1|M0) a0.15<1>:uw 4480:uw {A@1}
(W)     add (1|M0) a0.14<1>:uw a0.15<0;1,0>:uw 512:uw {A@1}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r11.2<0;1,0>:ud 0:uw {A@1}
(W&f0.0) jmpi LRun
// A run cut off by the right edge: its pixels one by one. r11.1 columns left in the block, r11.2 columns of the run, r11.3 the pixel's
// place in the block.
(W)     add (1|M0) r11.1<1>:d r1.0<0;1,0>:d -r11.4<0;1,0>:d {A@1}
(W)     cmp (1|M0) (ge)f0.0 null<1>:d r11.1<0;1,0>:d 64:w {A@1}
(W&f0.0) jmpi LEnd
(W)     and (1|M0) r11.2<1>:ud r11.1<0;1,0>:ud 7:uw {A@1}
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r11.2<0;1,0>:ud 0:uw {A@1}
(W&f0.0) jmpi LEnd
(W)     and (1|M0) r11.3<1>:ud r11.1<0;1,0>:ud 0xFFFFFFF8:ud {A@1}
(W)     add (1|M0) r11.0<1>:d r11.0<0;1,0>:d -4096:w {A@1}
(W)     shl (1|M0) r11.5<1>:ud r11.3<0;1,0>:ud 6:w {A@1}
(W)     add (1|M0) r11.0<1>:ud r11.0<0;1,0>:ud r11.5<0;1,0>:ud {A@1}
LPixel:
        sync.allrd null
// the registers of pixel p: tile (p & 31) / 4, row p % 4 + p / 32 * 4
(W)     and (1|M0) r12.0<1>:ud r11.3<0;1,0>:ud 28:uw {A@1}
(W)     shl (1|M0) r12.0<1>:ud r12.0<0;1,0>:ud 7:w {A@1}
(W)     and (1|M0) r12.1<1>:ud r11.3<0;1,0>:ud 3:uw {A@1}
(W)     shl (1|M0) r12.1<1>:ud r12.1<0;1,0>:ud 5:w {A@1}
(W)     and (1|M0) r12.2<1>:ud r11.3<0;1,0>:ud 32:uw {A@1}
(W)     shl (1|M0) r12.2<1>:ud r12.2<0;1,0>:ud 2:w {A@1}
(W)     add (1|M0) r12.0<1>:ud r12.0<0;1,0>:ud r12.1<0;1,0>:ud {A@1}
(W)     add (1|M0) r12.0<1>:ud r12.0<0;1,0>:ud r12.2<0;1,0>:ud {A@1}
(W)     add (1|M0) r12.0<1>:ud r12.0<0;1,0>:ud 4096:uw {A@1}
(W)     mov (1|M0) a0.15<1>:uw r12.0<0;1,0>:uw {A@1}
(W)     mov (1|M0) r7.0<1>:ud r11.0<0;1,0>:ud {A@1}
(W)     mov (1|M0) r8.0<1>:ud r11.0<0;1,0>:ud {A@1}
(W)     cmp (1|M0) (ne)f0.0 null<1>:ud r10.7<0;1,0>:ud 0:uw {A@1}
(W&f1.0) send.ugm (1|M0) r32 r7 null:0 a0.3 0x2220D500 {ExBSO,A@1,$2}
        add (8|M0) r16.0<1>:f r[a0.15,0]<1;1,0>:f r14.0<1;1,0>:f {A@1}
        add (8|M0) r17.0<1>:f r[a0.15,256]<1;1,0>:f r15.0<1;1,0>:f
(W&~f1.0) jmpi LStorePixel
        sync.nop null {$2.dst}
(W)     add (16|M0) r16.0<1>:f r16.0<1;1,0>:f r32.0<1;1,0>:f {A@1}
LStorePixel:
(W&f0.0) send.ugm (1|M0) null r8 r16:2 a0.3 0x2200C704 {ExBSO,A@1,$3}
(W)     add (1|M0) r11.0<1>:ud r11.0<0;1,0>:ud 64:uw {A@1}
(W)     add (1|M0) r11.3<1>:ud r11.3<0;1,0>:ud 1:uw {A@1}
(W)     add (1|M0) r11.2<1>:ud r11.2<0;1,0>:ud -1:w {A@1}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r11.2<0;1,0>:ud 0:uw {A@1}
(W&f0.0) jmpi LPixel
(W)     jmpi LEnd
// A thread without work: as many signals and waits as the others, one each for every two steps.
LIdle:
(W)     add (1|M0) r10.5<1>:ud r10.5<0;1,0>:ud 1:uw {A@1}
(W)     shr (1|M0) r10.5<1>:ud r10.5<0;1,0>:ud 1:w {A@1}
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
