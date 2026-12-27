// sample, hand-written: loads ahead, scores converted in registers, 32 KB of SLM. Same bits as shaders/common/sample.
// 128 work-items = 16 threads; thread t holds lanes 8t..8t+7. Grid x = chunk (modes 1 and 3), grid y = row.
// Arguments: logits r4.0-1, state r4.2-3, partial r4.4-5, params r4.6-7, result r5.0-1, vocab r5.2, mode r5.3.
// Round k of a thread is its eight ids first + 8t + 128k (lane l holds id + l), so lane l of thread t is histogram row
// 8t + l and every row takes its ids in ascending order, which keeps the float sums' bits.
// Modes 1, 3 and 5 load the thread's 32 rounds of eight contiguous logits into r64..r95 (+inf past the end), turn each
// into the bit pattern of d = (peak - logit) / T (0x7F800000 or above = not counted), then use them in round order.
// The first pass of mode 1 (shift 25: every id is in range) does not: LPipe converts each round as it arrives and adds it
// into 64 bins a lane held in registers, r(64 + b) for bin b, then writes the eight rows to SLM for the same fold.
// d is computed as (peak + 0.0 - logit) * scale when that gives the bits of the frexp/ldexp form: 0.5 <= inverse_fraction <= 1,
// -64 <= inverse_exponent <= 100 and |peak| >= 2^-20 (f1.0). Otherwise the general form runs.
L0:
(W)     mov (8|M0) r127.0<1>:ud 0x0:ud
(W)     and (1|M0) r127.2<1>:ud r0.0<0;1,0>:ud 0xFFFFFFC0:ud {A@1}
(W)     mov (8|M0) r4.0<1>:ud r1.0<1;1,0>:ud
(W)     send.dc0 (8|M0) r5 r127 null:0 0x0 0x021842FD {A@1,$0}
(W)     or (1|M0) cr0.0<1>:ud cr0.0<0;1,0>:ud 0x4C0:uw {A@1}
// r6: thread in group, chunk, row, chunks.
(W)     and (1|M0) r6.0<1>:ud r0.2<0;1,0>:ud 0xFF:ud {A@1}
(W)     mov (1|M0) r6.1<1>:ud r0.1<0;1,0>:ud {A@1}
(W)     mov (1|M0) r6.2<1>:ud r0.6<0;1,0>:ud {A@1}
(W)     add (1|M0) r6.3<1>:ud r5.2<0;1,0>:ud -1:d {$0.dst}
(W)     shr (1|M0) r6.3<1>:ud r6.3<0;1,0>:ud 12:uw {A@1}
(W)     add (1|M0) r6.3<1>:ud r6.3<0;1,0>:ud 1:ud {A@1}
// Row offsets, 64-bit.
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r6.2<0;1,0>:ud 0:ud {A@1}
(W&f0.0) jmpi LRowDone
(W)     mov (1|M0) r110.0<1>:ud r6.2<0;1,0>:ud {A@1}
(W)     mul (1|M0) acc0.0<1>:ud r110.0<0;1,0>:ud r5.4<0;1,0>:uw {A@1}
(W)     mach (1|M0) r112.0<1>:ud r110.0<0;1,0>:ud r5.2<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (1|M0) r111.0<1>:ud acc0.0<0;1,0>:ud {A@1}
(W)     shl (1|M0) r113.0<1>:ud r111.0<0;1,0>:ud 2:uw {A@1}
(W)     shr (1|M0) r114.0<1>:ud r111.0<0;1,0>:ud 30:uw {A@1}
(W)     shl (1|M0) r112.0<1>:ud r112.0<0;1,0>:ud 2:uw {A@1}
(W)     or (1|M0) r114.0<1>:ud r114.0<0;1,0>:ud r112.0<0;1,0>:ud {A@1}
(W)     addc (1|M0) r115.0<1>:ud r4.0<0;1,0>:ud r113.0<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (1|M0) r116.0<1>:ud acc0.0<0;1,0>:ud {A@1}
(W)     add3 (1|M0) r4.1<1>:ud r116.0<0;0>:ud r114.0<0;0>:ud r4.1<0>:ud {A@1}
(W)     mov (1|M0) r4.0<1>:ud r115.0<0;1,0>:ud {A@1}
(W)     shl (1|M0) r113.0<1>:ud r110.0<0;1,0>:ud 6:uw {A@1}
(W)     shr (1|M0) r114.0<1>:ud r110.0<0;1,0>:ud 26:uw {A@1}
(W)     addc (1|M0) r115.0<1>:ud r4.2<0;1,0>:ud r113.0<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (1|M0) r116.0<1>:ud acc0.0<0;1,0>:ud {A@1}
(W)     add3 (1|M0) r4.3<1>:ud r116.0<0;0>:ud r114.0<0;0>:ud r4.3<0>:ud {A@1}
(W)     mov (1|M0) r4.2<1>:ud r115.0<0;1,0>:ud {A@1}
(W)     mul (1|M0) acc0.0<1>:ud r110.0<0;1,0>:ud r6.6<0;1,0>:uw {A@1}
(W)     mach (1|M0) r112.0<1>:ud r110.0<0;1,0>:ud r6.3<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (1|M0) r111.0<1>:ud acc0.0<0;1,0>:ud {A@1}
(W)     shl (1|M0) r113.0<1>:ud r111.0<0;1,0>:ud 8:uw {A@1}
(W)     shr (1|M0) r114.0<1>:ud r111.0<0;1,0>:ud 24:uw {A@1}
(W)     shl (1|M0) r112.0<1>:ud r112.0<0;1,0>:ud 8:uw {A@1}
(W)     or (1|M0) r114.0<1>:ud r114.0<0;1,0>:ud r112.0<0;1,0>:ud {A@1}
(W)     addc (1|M0) r115.0<1>:ud r4.4<0;1,0>:ud r113.0<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (1|M0) r116.0<1>:ud acc0.0<0;1,0>:ud {A@1}
(W)     add3 (1|M0) r4.5<1>:ud r116.0<0;0>:ud r114.0<0;0>:ud r4.5<0>:ud {A@1}
(W)     mov (1|M0) r4.4<1>:ud r115.0<0;1,0>:ud {A@1}
(W)     shl (1|M0) r113.0<1>:ud r110.0<0;1,0>:ud 4:uw {A@1}
(W)     shr (1|M0) r114.0<1>:ud r110.0<0;1,0>:ud 28:uw {A@1}
(W)     addc (1|M0) r115.0<1>:ud r4.6<0;1,0>:ud r113.0<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (1|M0) r116.0<1>:ud acc0.0<0;1,0>:ud {A@1}
(W)     add3 (1|M0) r4.7<1>:ud r116.0<0;0>:ud r114.0<0;0>:ud r4.7<0>:ud {A@1}
(W)     mov (1|M0) r4.6<1>:ud r115.0<0;1,0>:ud {A@1}
(W)     addc (1|M0) r115.0<1>:ud r5.0<0;1,0>:ud r113.0<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (1|M0) r116.0<1>:ud acc0.0<0;1,0>:ud {A@1}
(W)     add3 (1|M0) r5.1<1>:ud r116.0<0;0>:ud r114.0<0;0>:ud r5.1<0>:ud {A@1}
(W)     mov (1|M0) r5.0<1>:ud r115.0<0;1,0>:ud {A@1}
LRowDone:
// r7 = params {inverse_fraction, top_p, draw, inverse_exponent}; r8 = state[1..8] {peak, lo, shift, below, cutoff,
// chosen, quota, residual}; r11.0 = state[0], the argmax.
(W)     mov (2|M0) r2.0<1>:ud r4.6<1;1,0>:ud {A@1}
(W)     send.ugm (1|M0) r7 r2 null:0 0x0 0x0210B580 {A@1,$1}
(W)     addc (1|M0) r13.0<1>:ud r4.2<0;1,0>:ud 4:ud {AccWrEn,A@1}
(W)     mov (1|M0) r120.0<1>:ud acc0.0<0;1,0>:ud {A@1}
(W)     add (1|M0) r13.1<1>:ud r4.3<0;1,0>:ud r120.0<0;1,0>:ud {A@1}
(W)     send.ugm (1|M0) r8 r13 null:0 0x0 0x0210C580 {A@1,$2}
(W)     mov (2|M0) r14.0<1>:ud r4.2<1;1,0>:ud {A@1}
(W)     send.ugm (1|M0) r11 r14 null:0 0x0 0x02108580 {A@1,$3}
(W)     sync.allwr null
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r5.3<0;1,0>:ud 1:ud {A@1}
(W&f0.0) jmpi LChunk
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r5.3<0;1,0>:ud 3:ud {A@1}
(W&f0.0) jmpi LChunk
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r5.3<0;1,0>:ud 5:ud {A@1}
(W&f0.0) jmpi LChunk
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r5.3<0;1,0>:ud 2:ud {A@1}
(W&f0.0) jmpi LNarrow
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r5.3<0;1,0>:ud 4:ud {A@1}
(W&f0.0) jmpi LChoose
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r5.3<0;1,0>:ud 0:ud {A@1}
(W&~f0.0) jmpi LEnd
// ---- mode 0: peak = the argmax's logit (0.0 without one); lo 0, shift 25, below 0, cutoff 0.
(W)     cmp (1|M0) (ge)f0.0 null<1>:ud r6.0<0;1,0>:ud 2:ud {A@1}
(W&f0.0) jmpi LEnd
(W)     mov (1|M0) r61.0<1>:ud 0x0:ud {A@1}
(W)     cmp (1|M0) (lt)f0.0 null<1>:d r11.0<0;1,0>:d 0:d {A@1}
(W&f0.0) jmpi LPeakStore
(W)     shl (1|M0) r60.0<1>:ud r11.0<0;1,0>:ud 2:uw {A@1}
(W)     shr (1|M0) r60.1<1>:ud r11.0<0;1,0>:ud 30:uw {A@1}
(W)     addc (1|M0) r2.0<1>:ud r4.0<0;1,0>:ud r60.0<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (1|M0) r120.0<1>:ud acc0.0<0;1,0>:ud {A@1}
(W)     add3 (1|M0) r2.1<1>:ud r4.1<0;0>:ud r60.1<0;0>:ud r120.0<0>:ud {A@1}
(W)     send.ugm (1|M0) r61 r2 null:0 0x0 0x02108580 {A@1,$0}
(W)     sync.nop null {$0.dst}
LPeakStore:
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r6.0<0;1,0>:ud 0:ud {A@1}
(W)     addc (1|M0) r2.0<1>:ud r4.2<0;1,0>:ud 4:ud {AccWrEn,A@1}
(W)     mov (1|M0) r120.0<1>:ud acc0.0<0;1,0>:ud {A@1}
(W)     add (1|M0) r2.1<1>:ud r4.3<0;1,0>:ud r120.0<0;1,0>:ud {A@1}
(W&f0.0) send.ugm (1|M0) null r2 r61:1 0x0 0x02008584 {A@1,$4}
(W)     mov (8|M0) r62.0<1>:ud 0x0:ud {A@1}
(W)     mov (1|M0) r62.1<1>:ud 25:ud {A@1}
(W)     addc (1|M0) r3.0<1>:ud r4.2<0;1,0>:ud 8:ud {AccWrEn,A@1}
(W)     mov (1|M0) r120.0<1>:ud acc0.0<0;1,0>:ud {A@1}
(W)     add (1|M0) r3.1<1>:ud r4.3<0;1,0>:ud r120.0<0;1,0>:ud {A@1}
(W&f0.0) send.ugm (1|M0) null r3 r62:1 0x0 0x0200B584 {A@1,$5}
(W)     jmpi LEnd
// ---- modes 1, 3, 5: the chunk's scores into r64..r95.
LChunk:
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r5.3<0;1,0>:ud 5:ud {A@1}
(W&~f0.0) jmpi LScan
(W)     mov (1|M0) r6.1<1>:ud r8.5<0;1,0>:ud {A@1}
(W)     cmp (1|M0) (lt)f0.0 null<1>:d r11.0<0;1,0>:d 0:d {A@1}
(W&~f0.0) jmpi LScan
(W)     mov (1|M0) r61.0<1>:d -1:d {A@1}
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r6.0<0;1,0>:ud 0:ud {A@1}
(W)     mov (2|M0) r2.0<1>:ud r5.0<1;1,0>:ud {A@1}
(W&f0.0) send.ugm (1|M0) null r2 r61:1 0x0 0x02008584 {A@1,$4}
(W)     jmpi LEnd
LScan:
// r14: first id of the chunk, end of the chunk's ids, thread * 8. r12: lane numbers 0..7.
(W)     shl (1|M0) r14.0<1>:ud r6.1<0;1,0>:ud 12:uw {A@1}
(W)     add (1|M0) r14.1<1>:ud r14.0<0;1,0>:ud 4096:ud {A@1}
(W)     sel (1|M0) (lt)f0.0 r14.1<1>:ud r14.1<0;1,0>:ud r5.2<0;1,0>:ud {A@1}
(W)     shl (1|M0) r14.2<1>:ud r6.0<0;1,0>:ud 3:uw {A@1}
(W)     mov (8|M0) r10.0<1>:uw 0x76543210:uv
(W)     mov (8|M0) r12.0<1>:ud r10.0<1;1,0>:uw {A@1}
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r5.3<0;1,0>:ud 1:ud {A@1}
(W&~f0.0) jmpi LZeroed
// mode 1 with fast scores (f1.0, see LZeroed): histogram in registers, LPipe.
(W)     add (1|M0) r9.0<1>:f r8.0<0;1,0>:f 0.0:f {A@1}
(W)     add (1|M0) r9.2<1>:d r7.3<0;1,0>:d 127:d {A@1}
(W)     shl (1|M0) r9.2<1>:ud r9.2<0;1,0>:ud 23:uw {A@1}
(W)     mul (1|M0) r9.1<1>:f r7.0<0;1,0>:f r9.2<0;1,0>:f {A@1}
(W)     add (1|M0) r9.2<1>:d -r7.3<0;1,0>:d 137:d {A@1}
(W)     shl (1|M0) r9.2<1>:ud r9.2<0;1,0>:ud 23:uw {A@1}
(W)     mov (1|M0) r9.6<1>:d -r8.1<0;1,0>:d {A@1}
(W)     cmp (1|M0) (ge)f1.0 null<1>:f r7.0<0;1,0>:f 0.5:f {A@1}
(W&f1.0) cmp (1|M0) (le)f1.0 null<1>:f r7.0<0;1,0>:f 1.0:f {A@1}
(W&f1.0) cmp (1|M0) (ge)f1.0 null<1>:d r7.3<0;1,0>:d -64:d {A@1}
(W&f1.0) cmp (1|M0) (le)f1.0 null<1>:d r7.3<0;1,0>:d 100:d {A@1}
(W&f1.0) cmp (1|M0) (ge)f1.0 null<1>:f (abs)r8.0<0;1,0>:f 0x35800000:f {A@1}
// The first pass (shift 25, the whole range: every id lands in a bin) goes through registers; later passes, where few ids
// are in range, keep the histogram in SLM.
(W&f1.0) cmp (1|M0) (eq)f1.0 null<1>:ud r8.2<0;1,0>:ud 25:ud {A@1}
(W&f1.0) jmpi LPipe
// mode 1, general scores: zero this thread's eight histogram rows, 2 KB of SLM at thread * 2048.
(W)     mov (16|M0) r96.0<1>:ud 0x0:ud
(W)     mov (16|M0) r98.0<1>:ud 0x0:ud
(W)     mov (16|M0) r100.0<1>:ud 0x0:ud
(W)     mov (16|M0) r102.0<1>:ud 0x0:ud
(W)     shl (1|M0) r104.0<1>:ud r6.0<0;1,0>:ud 11:uw {A@1}
(W)     add (1|M0) r105.0<1>:ud r104.0<0;1,0>:ud 256:ud {A@1}
(W)     add (1|M0) r106.0<1>:ud r104.0<0;1,0>:ud 512:ud {A@1}
(W)     add (1|M0) r107.0<1>:ud r104.0<0;1,0>:ud 768:ud {A@1}
(W)     add (1|M0) r108.0<1>:ud r104.0<0;1,0>:ud 1024:ud {A@1}
(W)     add (1|M0) r109.0<1>:ud r104.0<0;1,0>:ud 1280:ud {A@1}
(W)     add (1|M0) r110.0<1>:ud r104.0<0;1,0>:ud 1536:ud {A@1}
(W)     add (1|M0) r111.0<1>:ud r104.0<0;1,0>:ud 1792:ud {A@1}
(W)     send.slm (1|M0) null r104 r96:8 0x0 0x0200F504 {A@1,$0}
(W)     send.slm (1|M0) null r105 r96:8 0x0 0x0200F504 {A@1,$1}
(W)     send.slm (1|M0) null r106 r96:8 0x0 0x0200F504 {A@1,$2}
(W)     send.slm (1|M0) null r107 r96:8 0x0 0x0200F504 {A@1,$3}
(W)     send.slm (1|M0) null r108 r96:8 0x0 0x0200F504 {A@1,$4}
(W)     send.slm (1|M0) null r109 r96:8 0x0 0x0200F504 {A@1,$5}
(W)     send.slm (1|M0) null r110 r96:8 0x0 0x0200F504 {A@1,$6}
(W)     send.slm (1|M0) null r111 r96:8 0x0 0x0200F504 {A@1,$7}
(W)     sync.allrd null
(W)     sync.allwr null
LZeroed:
(W)     mov (16|M0) r64.0<1>:f 0x7F800000:f
(W)     mov (16|M0) r66.0<1>:f 0x7F800000:f
(W)     mov (16|M0) r68.0<1>:f 0x7F800000:f
(W)     mov (16|M0) r70.0<1>:f 0x7F800000:f
(W)     mov (16|M0) r72.0<1>:f 0x7F800000:f
(W)     mov (16|M0) r74.0<1>:f 0x7F800000:f
(W)     mov (16|M0) r76.0<1>:f 0x7F800000:f
(W)     mov (16|M0) r78.0<1>:f 0x7F800000:f
(W)     mov (16|M0) r80.0<1>:f 0x7F800000:f
(W)     mov (16|M0) r82.0<1>:f 0x7F800000:f
(W)     mov (16|M0) r84.0<1>:f 0x7F800000:f
(W)     mov (16|M0) r86.0<1>:f 0x7F800000:f
(W)     mov (16|M0) r88.0<1>:f 0x7F800000:f
(W)     mov (16|M0) r90.0<1>:f 0x7F800000:f
(W)     mov (16|M0) r92.0<1>:f 0x7F800000:f
(W)     mov (16|M0) r94.0<1>:f 0x7F800000:f
// r51 = ids of the next round's lanes, r52:r53 = their logits' addresses.
(W)     add (8|M0) r51.0<1>:ud r12.0<1;1,0>:ud r14.0<0;1,0>:ud {A@1}
(W)     add (8|M0) r51.0<1>:ud r51.0<1;1,0>:ud r14.2<0;1,0>:ud {A@1}
(W)     shl (8|M0) r15.0<1>:ud r51.0<1;1,0>:ud 2:uw {A@1}
(W)     shr (8|M0) r48.0<1>:ud r51.0<1;1,0>:ud 30:uw {A@1}
(W)     addc (8|M0) r52.0<1>:ud r15.0<1;1,0>:ud r4.0<0;1,0>:ud {AccWrEn,A@1}
(W)     add (8|M0) r53.0<1>:ud r48.0<1;1,0>:ud r4.1<0;1,0>:ud {A@1}
(W)     add (8|M0) r53.0<1>:ud r53.0<1;1,0>:ud acc0.0<1;1,0>:ud {A@1}
// Rounds 0..15: 16 loads under way.
(W)     mov (8|M0) r16.0<2>:ud r52.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r16.1<2>:ud r53.0<1;1,0>:ud {A@1}
(W)     cmp (8|M0) (lt)f0.1 null<1>:ud r51.0<1;1,0>:ud r14.1<0;1,0>:ud {A@1}
(W&f0.1) send.ugm (8|M0) r64 r16 null:0 0x0 0x04100580 {A@1,$0}
(W)     addc (8|M0) r52.0<1>:ud r52.0<1;1,0>:ud 512:ud {AccWrEn,A@1}
(W)     add (8|M0) r53.0<1>:ud r53.0<1;1,0>:ud acc0.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r51.0<1>:ud r51.0<1;1,0>:ud 128:ud {A@1}
(W)     mov (8|M0) r18.0<2>:ud r52.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r18.1<2>:ud r53.0<1;1,0>:ud {A@1}
(W)     cmp (8|M0) (lt)f0.1 null<1>:ud r51.0<1;1,0>:ud r14.1<0;1,0>:ud {A@1}
(W&f0.1) send.ugm (8|M0) r65 r18 null:0 0x0 0x04100580 {A@1,$1}
(W)     addc (8|M0) r52.0<1>:ud r52.0<1;1,0>:ud 512:ud {AccWrEn,A@1}
(W)     add (8|M0) r53.0<1>:ud r53.0<1;1,0>:ud acc0.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r51.0<1>:ud r51.0<1;1,0>:ud 128:ud {A@1}
(W)     mov (8|M0) r20.0<2>:ud r52.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r20.1<2>:ud r53.0<1;1,0>:ud {A@1}
(W)     cmp (8|M0) (lt)f0.1 null<1>:ud r51.0<1;1,0>:ud r14.1<0;1,0>:ud {A@1}
(W&f0.1) send.ugm (8|M0) r66 r20 null:0 0x0 0x04100580 {A@1,$2}
(W)     addc (8|M0) r52.0<1>:ud r52.0<1;1,0>:ud 512:ud {AccWrEn,A@1}
(W)     add (8|M0) r53.0<1>:ud r53.0<1;1,0>:ud acc0.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r51.0<1>:ud r51.0<1;1,0>:ud 128:ud {A@1}
(W)     mov (8|M0) r22.0<2>:ud r52.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r22.1<2>:ud r53.0<1;1,0>:ud {A@1}
(W)     cmp (8|M0) (lt)f0.1 null<1>:ud r51.0<1;1,0>:ud r14.1<0;1,0>:ud {A@1}
(W&f0.1) send.ugm (8|M0) r67 r22 null:0 0x0 0x04100580 {A@1,$3}
(W)     addc (8|M0) r52.0<1>:ud r52.0<1;1,0>:ud 512:ud {AccWrEn,A@1}
(W)     add (8|M0) r53.0<1>:ud r53.0<1;1,0>:ud acc0.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r51.0<1>:ud r51.0<1;1,0>:ud 128:ud {A@1}
(W)     mov (8|M0) r24.0<2>:ud r52.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r24.1<2>:ud r53.0<1;1,0>:ud {A@1}
(W)     cmp (8|M0) (lt)f0.1 null<1>:ud r51.0<1;1,0>:ud r14.1<0;1,0>:ud {A@1}
(W&f0.1) send.ugm (8|M0) r68 r24 null:0 0x0 0x04100580 {A@1,$4}
(W)     addc (8|M0) r52.0<1>:ud r52.0<1;1,0>:ud 512:ud {AccWrEn,A@1}
(W)     add (8|M0) r53.0<1>:ud r53.0<1;1,0>:ud acc0.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r51.0<1>:ud r51.0<1;1,0>:ud 128:ud {A@1}
(W)     mov (8|M0) r26.0<2>:ud r52.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r26.1<2>:ud r53.0<1;1,0>:ud {A@1}
(W)     cmp (8|M0) (lt)f0.1 null<1>:ud r51.0<1;1,0>:ud r14.1<0;1,0>:ud {A@1}
(W&f0.1) send.ugm (8|M0) r69 r26 null:0 0x0 0x04100580 {A@1,$5}
(W)     addc (8|M0) r52.0<1>:ud r52.0<1;1,0>:ud 512:ud {AccWrEn,A@1}
(W)     add (8|M0) r53.0<1>:ud r53.0<1;1,0>:ud acc0.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r51.0<1>:ud r51.0<1;1,0>:ud 128:ud {A@1}
(W)     mov (8|M0) r28.0<2>:ud r52.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r28.1<2>:ud r53.0<1;1,0>:ud {A@1}
(W)     cmp (8|M0) (lt)f0.1 null<1>:ud r51.0<1;1,0>:ud r14.1<0;1,0>:ud {A@1}
(W&f0.1) send.ugm (8|M0) r70 r28 null:0 0x0 0x04100580 {A@1,$6}
(W)     addc (8|M0) r52.0<1>:ud r52.0<1;1,0>:ud 512:ud {AccWrEn,A@1}
(W)     add (8|M0) r53.0<1>:ud r53.0<1;1,0>:ud acc0.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r51.0<1>:ud r51.0<1;1,0>:ud 128:ud {A@1}
(W)     mov (8|M0) r30.0<2>:ud r52.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r30.1<2>:ud r53.0<1;1,0>:ud {A@1}
(W)     cmp (8|M0) (lt)f0.1 null<1>:ud r51.0<1;1,0>:ud r14.1<0;1,0>:ud {A@1}
(W&f0.1) send.ugm (8|M0) r71 r30 null:0 0x0 0x04100580 {A@1,$7}
(W)     addc (8|M0) r52.0<1>:ud r52.0<1;1,0>:ud 512:ud {AccWrEn,A@1}
(W)     add (8|M0) r53.0<1>:ud r53.0<1;1,0>:ud acc0.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r51.0<1>:ud r51.0<1;1,0>:ud 128:ud {A@1}
(W)     mov (8|M0) r32.0<2>:ud r52.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r32.1<2>:ud r53.0<1;1,0>:ud {A@1}
(W)     cmp (8|M0) (lt)f0.1 null<1>:ud r51.0<1;1,0>:ud r14.1<0;1,0>:ud {A@1}
(W&f0.1) send.ugm (8|M0) r72 r32 null:0 0x0 0x04100580 {A@1,$8}
(W)     addc (8|M0) r52.0<1>:ud r52.0<1;1,0>:ud 512:ud {AccWrEn,A@1}
(W)     add (8|M0) r53.0<1>:ud r53.0<1;1,0>:ud acc0.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r51.0<1>:ud r51.0<1;1,0>:ud 128:ud {A@1}
(W)     mov (8|M0) r34.0<2>:ud r52.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r34.1<2>:ud r53.0<1;1,0>:ud {A@1}
(W)     cmp (8|M0) (lt)f0.1 null<1>:ud r51.0<1;1,0>:ud r14.1<0;1,0>:ud {A@1}
(W&f0.1) send.ugm (8|M0) r73 r34 null:0 0x0 0x04100580 {A@1,$9}
(W)     addc (8|M0) r52.0<1>:ud r52.0<1;1,0>:ud 512:ud {AccWrEn,A@1}
(W)     add (8|M0) r53.0<1>:ud r53.0<1;1,0>:ud acc0.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r51.0<1>:ud r51.0<1;1,0>:ud 128:ud {A@1}
(W)     mov (8|M0) r36.0<2>:ud r52.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r36.1<2>:ud r53.0<1;1,0>:ud {A@1}
(W)     cmp (8|M0) (lt)f0.1 null<1>:ud r51.0<1;1,0>:ud r14.1<0;1,0>:ud {A@1}
(W&f0.1) send.ugm (8|M0) r74 r36 null:0 0x0 0x04100580 {A@1,$10}
(W)     addc (8|M0) r52.0<1>:ud r52.0<1;1,0>:ud 512:ud {AccWrEn,A@1}
(W)     add (8|M0) r53.0<1>:ud r53.0<1;1,0>:ud acc0.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r51.0<1>:ud r51.0<1;1,0>:ud 128:ud {A@1}
(W)     mov (8|M0) r38.0<2>:ud r52.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r38.1<2>:ud r53.0<1;1,0>:ud {A@1}
(W)     cmp (8|M0) (lt)f0.1 null<1>:ud r51.0<1;1,0>:ud r14.1<0;1,0>:ud {A@1}
(W&f0.1) send.ugm (8|M0) r75 r38 null:0 0x0 0x04100580 {A@1,$11}
(W)     addc (8|M0) r52.0<1>:ud r52.0<1;1,0>:ud 512:ud {AccWrEn,A@1}
(W)     add (8|M0) r53.0<1>:ud r53.0<1;1,0>:ud acc0.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r51.0<1>:ud r51.0<1;1,0>:ud 128:ud {A@1}
(W)     mov (8|M0) r40.0<2>:ud r52.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r40.1<2>:ud r53.0<1;1,0>:ud {A@1}
(W)     cmp (8|M0) (lt)f0.1 null<1>:ud r51.0<1;1,0>:ud r14.1<0;1,0>:ud {A@1}
(W&f0.1) send.ugm (8|M0) r76 r40 null:0 0x0 0x04100580 {A@1,$12}
(W)     addc (8|M0) r52.0<1>:ud r52.0<1;1,0>:ud 512:ud {AccWrEn,A@1}
(W)     add (8|M0) r53.0<1>:ud r53.0<1;1,0>:ud acc0.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r51.0<1>:ud r51.0<1;1,0>:ud 128:ud {A@1}
(W)     mov (8|M0) r42.0<2>:ud r52.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r42.1<2>:ud r53.0<1;1,0>:ud {A@1}
(W)     cmp (8|M0) (lt)f0.1 null<1>:ud r51.0<1;1,0>:ud r14.1<0;1,0>:ud {A@1}
(W&f0.1) send.ugm (8|M0) r77 r42 null:0 0x0 0x04100580 {A@1,$13}
(W)     addc (8|M0) r52.0<1>:ud r52.0<1;1,0>:ud 512:ud {AccWrEn,A@1}
(W)     add (8|M0) r53.0<1>:ud r53.0<1;1,0>:ud acc0.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r51.0<1>:ud r51.0<1;1,0>:ud 128:ud {A@1}
(W)     mov (8|M0) r44.0<2>:ud r52.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r44.1<2>:ud r53.0<1;1,0>:ud {A@1}
(W)     cmp (8|M0) (lt)f0.1 null<1>:ud r51.0<1;1,0>:ud r14.1<0;1,0>:ud {A@1}
(W&f0.1) send.ugm (8|M0) r78 r44 null:0 0x0 0x04100580 {A@1,$14}
(W)     addc (8|M0) r52.0<1>:ud r52.0<1;1,0>:ud 512:ud {AccWrEn,A@1}
(W)     add (8|M0) r53.0<1>:ud r53.0<1;1,0>:ud acc0.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r51.0<1>:ud r51.0<1;1,0>:ud 128:ud {A@1}
(W)     mov (8|M0) r46.0<2>:ud r52.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r46.1<2>:ud r53.0<1;1,0>:ud {A@1}
(W)     cmp (8|M0) (lt)f0.1 null<1>:ud r51.0<1;1,0>:ud r14.1<0;1,0>:ud {A@1}
(W&f0.1) send.ugm (8|M0) r79 r46 null:0 0x0 0x04100580 {A@1,$15}
(W)     addc (8|M0) r52.0<1>:ud r52.0<1;1,0>:ud 512:ud {AccWrEn,A@1}
(W)     add (8|M0) r53.0<1>:ud r53.0<1;1,0>:ud acc0.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r51.0<1>:ud r51.0<1;1,0>:ud 128:ud {A@1}
// Rounds 16..31, each in the slot of the round 16 before it, once that one is in.
(W)     sync.nop null {$0.dst}
(W)     mov (8|M0) r16.0<2>:ud r52.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r16.1<2>:ud r53.0<1;1,0>:ud {A@1}
(W)     cmp (8|M0) (lt)f0.1 null<1>:ud r51.0<1;1,0>:ud r14.1<0;1,0>:ud {A@1}
(W&f0.1) send.ugm (8|M0) r80 r16 null:0 0x0 0x04100580 {A@1,$0}
(W)     addc (8|M0) r52.0<1>:ud r52.0<1;1,0>:ud 512:ud {AccWrEn,A@1}
(W)     add (8|M0) r53.0<1>:ud r53.0<1;1,0>:ud acc0.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r51.0<1>:ud r51.0<1;1,0>:ud 128:ud {A@1}
(W)     sync.nop null {$1.dst}
(W)     mov (8|M0) r18.0<2>:ud r52.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r18.1<2>:ud r53.0<1;1,0>:ud {A@1}
(W)     cmp (8|M0) (lt)f0.1 null<1>:ud r51.0<1;1,0>:ud r14.1<0;1,0>:ud {A@1}
(W&f0.1) send.ugm (8|M0) r81 r18 null:0 0x0 0x04100580 {A@1,$1}
(W)     addc (8|M0) r52.0<1>:ud r52.0<1;1,0>:ud 512:ud {AccWrEn,A@1}
(W)     add (8|M0) r53.0<1>:ud r53.0<1;1,0>:ud acc0.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r51.0<1>:ud r51.0<1;1,0>:ud 128:ud {A@1}
(W)     sync.nop null {$2.dst}
(W)     mov (8|M0) r20.0<2>:ud r52.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r20.1<2>:ud r53.0<1;1,0>:ud {A@1}
(W)     cmp (8|M0) (lt)f0.1 null<1>:ud r51.0<1;1,0>:ud r14.1<0;1,0>:ud {A@1}
(W&f0.1) send.ugm (8|M0) r82 r20 null:0 0x0 0x04100580 {A@1,$2}
(W)     addc (8|M0) r52.0<1>:ud r52.0<1;1,0>:ud 512:ud {AccWrEn,A@1}
(W)     add (8|M0) r53.0<1>:ud r53.0<1;1,0>:ud acc0.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r51.0<1>:ud r51.0<1;1,0>:ud 128:ud {A@1}
(W)     sync.nop null {$3.dst}
(W)     mov (8|M0) r22.0<2>:ud r52.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r22.1<2>:ud r53.0<1;1,0>:ud {A@1}
(W)     cmp (8|M0) (lt)f0.1 null<1>:ud r51.0<1;1,0>:ud r14.1<0;1,0>:ud {A@1}
(W&f0.1) send.ugm (8|M0) r83 r22 null:0 0x0 0x04100580 {A@1,$3}
(W)     addc (8|M0) r52.0<1>:ud r52.0<1;1,0>:ud 512:ud {AccWrEn,A@1}
(W)     add (8|M0) r53.0<1>:ud r53.0<1;1,0>:ud acc0.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r51.0<1>:ud r51.0<1;1,0>:ud 128:ud {A@1}
(W)     sync.nop null {$4.dst}
(W)     mov (8|M0) r24.0<2>:ud r52.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r24.1<2>:ud r53.0<1;1,0>:ud {A@1}
(W)     cmp (8|M0) (lt)f0.1 null<1>:ud r51.0<1;1,0>:ud r14.1<0;1,0>:ud {A@1}
(W&f0.1) send.ugm (8|M0) r84 r24 null:0 0x0 0x04100580 {A@1,$4}
(W)     addc (8|M0) r52.0<1>:ud r52.0<1;1,0>:ud 512:ud {AccWrEn,A@1}
(W)     add (8|M0) r53.0<1>:ud r53.0<1;1,0>:ud acc0.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r51.0<1>:ud r51.0<1;1,0>:ud 128:ud {A@1}
(W)     sync.nop null {$5.dst}
(W)     mov (8|M0) r26.0<2>:ud r52.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r26.1<2>:ud r53.0<1;1,0>:ud {A@1}
(W)     cmp (8|M0) (lt)f0.1 null<1>:ud r51.0<1;1,0>:ud r14.1<0;1,0>:ud {A@1}
(W&f0.1) send.ugm (8|M0) r85 r26 null:0 0x0 0x04100580 {A@1,$5}
(W)     addc (8|M0) r52.0<1>:ud r52.0<1;1,0>:ud 512:ud {AccWrEn,A@1}
(W)     add (8|M0) r53.0<1>:ud r53.0<1;1,0>:ud acc0.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r51.0<1>:ud r51.0<1;1,0>:ud 128:ud {A@1}
(W)     sync.nop null {$6.dst}
(W)     mov (8|M0) r28.0<2>:ud r52.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r28.1<2>:ud r53.0<1;1,0>:ud {A@1}
(W)     cmp (8|M0) (lt)f0.1 null<1>:ud r51.0<1;1,0>:ud r14.1<0;1,0>:ud {A@1}
(W&f0.1) send.ugm (8|M0) r86 r28 null:0 0x0 0x04100580 {A@1,$6}
(W)     addc (8|M0) r52.0<1>:ud r52.0<1;1,0>:ud 512:ud {AccWrEn,A@1}
(W)     add (8|M0) r53.0<1>:ud r53.0<1;1,0>:ud acc0.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r51.0<1>:ud r51.0<1;1,0>:ud 128:ud {A@1}
(W)     sync.nop null {$7.dst}
(W)     mov (8|M0) r30.0<2>:ud r52.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r30.1<2>:ud r53.0<1;1,0>:ud {A@1}
(W)     cmp (8|M0) (lt)f0.1 null<1>:ud r51.0<1;1,0>:ud r14.1<0;1,0>:ud {A@1}
(W&f0.1) send.ugm (8|M0) r87 r30 null:0 0x0 0x04100580 {A@1,$7}
(W)     addc (8|M0) r52.0<1>:ud r52.0<1;1,0>:ud 512:ud {AccWrEn,A@1}
(W)     add (8|M0) r53.0<1>:ud r53.0<1;1,0>:ud acc0.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r51.0<1>:ud r51.0<1;1,0>:ud 128:ud {A@1}
(W)     sync.nop null {$8.dst}
(W)     mov (8|M0) r32.0<2>:ud r52.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r32.1<2>:ud r53.0<1;1,0>:ud {A@1}
(W)     cmp (8|M0) (lt)f0.1 null<1>:ud r51.0<1;1,0>:ud r14.1<0;1,0>:ud {A@1}
(W&f0.1) send.ugm (8|M0) r88 r32 null:0 0x0 0x04100580 {A@1,$8}
(W)     addc (8|M0) r52.0<1>:ud r52.0<1;1,0>:ud 512:ud {AccWrEn,A@1}
(W)     add (8|M0) r53.0<1>:ud r53.0<1;1,0>:ud acc0.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r51.0<1>:ud r51.0<1;1,0>:ud 128:ud {A@1}
(W)     sync.nop null {$9.dst}
(W)     mov (8|M0) r34.0<2>:ud r52.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r34.1<2>:ud r53.0<1;1,0>:ud {A@1}
(W)     cmp (8|M0) (lt)f0.1 null<1>:ud r51.0<1;1,0>:ud r14.1<0;1,0>:ud {A@1}
(W&f0.1) send.ugm (8|M0) r89 r34 null:0 0x0 0x04100580 {A@1,$9}
(W)     addc (8|M0) r52.0<1>:ud r52.0<1;1,0>:ud 512:ud {AccWrEn,A@1}
(W)     add (8|M0) r53.0<1>:ud r53.0<1;1,0>:ud acc0.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r51.0<1>:ud r51.0<1;1,0>:ud 128:ud {A@1}
(W)     sync.nop null {$10.dst}
(W)     mov (8|M0) r36.0<2>:ud r52.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r36.1<2>:ud r53.0<1;1,0>:ud {A@1}
(W)     cmp (8|M0) (lt)f0.1 null<1>:ud r51.0<1;1,0>:ud r14.1<0;1,0>:ud {A@1}
(W&f0.1) send.ugm (8|M0) r90 r36 null:0 0x0 0x04100580 {A@1,$10}
(W)     addc (8|M0) r52.0<1>:ud r52.0<1;1,0>:ud 512:ud {AccWrEn,A@1}
(W)     add (8|M0) r53.0<1>:ud r53.0<1;1,0>:ud acc0.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r51.0<1>:ud r51.0<1;1,0>:ud 128:ud {A@1}
(W)     sync.nop null {$11.dst}
(W)     mov (8|M0) r38.0<2>:ud r52.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r38.1<2>:ud r53.0<1;1,0>:ud {A@1}
(W)     cmp (8|M0) (lt)f0.1 null<1>:ud r51.0<1;1,0>:ud r14.1<0;1,0>:ud {A@1}
(W&f0.1) send.ugm (8|M0) r91 r38 null:0 0x0 0x04100580 {A@1,$11}
(W)     addc (8|M0) r52.0<1>:ud r52.0<1;1,0>:ud 512:ud {AccWrEn,A@1}
(W)     add (8|M0) r53.0<1>:ud r53.0<1;1,0>:ud acc0.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r51.0<1>:ud r51.0<1;1,0>:ud 128:ud {A@1}
(W)     sync.nop null {$12.dst}
(W)     mov (8|M0) r40.0<2>:ud r52.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r40.1<2>:ud r53.0<1;1,0>:ud {A@1}
(W)     cmp (8|M0) (lt)f0.1 null<1>:ud r51.0<1;1,0>:ud r14.1<0;1,0>:ud {A@1}
(W&f0.1) send.ugm (8|M0) r92 r40 null:0 0x0 0x04100580 {A@1,$12}
(W)     addc (8|M0) r52.0<1>:ud r52.0<1;1,0>:ud 512:ud {AccWrEn,A@1}
(W)     add (8|M0) r53.0<1>:ud r53.0<1;1,0>:ud acc0.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r51.0<1>:ud r51.0<1;1,0>:ud 128:ud {A@1}
(W)     sync.nop null {$13.dst}
(W)     mov (8|M0) r42.0<2>:ud r52.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r42.1<2>:ud r53.0<1;1,0>:ud {A@1}
(W)     cmp (8|M0) (lt)f0.1 null<1>:ud r51.0<1;1,0>:ud r14.1<0;1,0>:ud {A@1}
(W&f0.1) send.ugm (8|M0) r93 r42 null:0 0x0 0x04100580 {A@1,$13}
(W)     addc (8|M0) r52.0<1>:ud r52.0<1;1,0>:ud 512:ud {AccWrEn,A@1}
(W)     add (8|M0) r53.0<1>:ud r53.0<1;1,0>:ud acc0.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r51.0<1>:ud r51.0<1;1,0>:ud 128:ud {A@1}
(W)     sync.nop null {$14.dst}
(W)     mov (8|M0) r44.0<2>:ud r52.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r44.1<2>:ud r53.0<1;1,0>:ud {A@1}
(W)     cmp (8|M0) (lt)f0.1 null<1>:ud r51.0<1;1,0>:ud r14.1<0;1,0>:ud {A@1}
(W&f0.1) send.ugm (8|M0) r94 r44 null:0 0x0 0x04100580 {A@1,$14}
(W)     addc (8|M0) r52.0<1>:ud r52.0<1;1,0>:ud 512:ud {AccWrEn,A@1}
(W)     add (8|M0) r53.0<1>:ud r53.0<1;1,0>:ud acc0.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r51.0<1>:ud r51.0<1;1,0>:ud 128:ud {A@1}
(W)     sync.nop null {$15.dst}
(W)     mov (8|M0) r46.0<2>:ud r52.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r46.1<2>:ud r53.0<1;1,0>:ud {A@1}
(W)     cmp (8|M0) (lt)f0.1 null<1>:ud r51.0<1;1,0>:ud r14.1<0;1,0>:ud {A@1}
(W&f0.1) send.ugm (8|M0) r95 r46 null:0 0x0 0x04100580 {A@1,$15}
(W)     sync.allwr null
// r9: peak + 0.0, scale = inverse_fraction * 2^inverse_exponent, big = 2^(10 - inverse_exponent) (d is infinite from
// |peak - logit| >= big), boundary (mode 3, 5), inverse_exponent + 1, the halved form's threshold, -lo, peak * 0.5.
(W)     add (1|M0) r9.0<1>:f r8.0<0;1,0>:f 0.0:f {A@1}
(W)     add (1|M0) r9.2<1>:d r7.3<0;1,0>:d 127:d {A@1}
(W)     shl (1|M0) r9.2<1>:ud r9.2<0;1,0>:ud 23:uw {A@1}
(W)     mul (1|M0) r9.1<1>:f r7.0<0;1,0>:f r9.2<0;1,0>:f {A@1}
(W)     add (1|M0) r9.2<1>:d -r7.3<0;1,0>:d 137:d {A@1}
(W)     shl (1|M0) r9.2<1>:ud r9.2<0;1,0>:ud 23:uw {A@1}
(W)     cmp (1|M0) (ge)f0.0 null<1>:f r7.1<0;1,0>:f 1.0:f {A@1}
(W&~f0.0) sel (1|M0) r9.3<1>:ud r8.1<0;1,0>:ud 0x7F800000:ud {A@1}
(W)     add (1|M0) r9.4<1>:d r7.3<0;1,0>:d 1:d {A@1}
// halved when logit < 0, peak > 0 and max(peak, -logit) >= 1.7e38: logit <= threshold (NaN: never).
(W)     mov (1|M0) r9.5<1>:ud 0x7FC00000:ud {A@1}
(W)     cmp (1|M0) (gt)f0.0 null<1>:f r8.0<0;1,0>:f 0.0:f {A@1}
(W&f0.0) mov (1|M0) r9.5<1>:f -1.7e+38:f {A@1}
(W&f0.0) cmp (1|M0) (ge)f0.0 null<1>:f r8.0<0;1,0>:f 1.7e+38:f {A@1}
(W&f0.0) mov (1|M0) r9.5<1>:f 0.0:f {A@1}
(W)     mov (1|M0) r9.6<1>:d -r8.1<0;1,0>:d {A@1}
(W)     mul (1|M0) r9.7<1>:f r8.0<0;1,0>:f 0.5:f {A@1}
(W)     cmp (1|M0) (ge)f1.0 null<1>:f r7.0<0;1,0>:f 0.5:f {A@1}
(W&f1.0) cmp (1|M0) (le)f1.0 null<1>:f r7.0<0;1,0>:f 1.0:f {A@1}
(W&f1.0) cmp (1|M0) (ge)f1.0 null<1>:d r7.3<0;1,0>:d -64:d {A@1}
(W&f1.0) cmp (1|M0) (le)f1.0 null<1>:d r7.3<0;1,0>:d 100:d {A@1}
(W&f1.0) cmp (1|M0) (ge)f1.0 null<1>:f (abs)r8.0<0;1,0>:f 0x35800000:f {A@1}
(W)     mov (1|M0) a0.0<1>:uw 2048:uw {A@1}
(W&~f1.0) jmpi LGeneral
// Scores to the bit patterns of d, two registers a turn.
LFast:
(W)     mov (8|M0) r20.0<1>:f r[a0.0]<1;1,0>:f {A@1}
(W)     mov (8|M0) r21.0<1>:f r[a0.0,32]<1;1,0>:f {A@1}
        add (8|M0) r22.0<1>:f r9.0<0;1,0>:f -r20.0<1;1,0>:f {A@1}
        add (8|M0) r23.0<1>:f r9.0<0;1,0>:f -r21.0<1;1,0>:f {A@1}
        mul (8|M0) r24.0<1>:f r22.0<1;1,0>:f r9.1<0;1,0>:f {A@1}
        mul (8|M0) r25.0<1>:f r23.0<1;1,0>:f r9.1<0;1,0>:f {A@1}
        cmp (8|M0) (lt)f0.0 null<1>:f (abs)r22.0<1;1,0>:f r9.2<0;1,0>:f {A@1}
        cmp (8|M0) (lt)f0.1 null<1>:f (abs)r23.0<1;1,0>:f r9.2<0;1,0>:f {A@1}
(f0.0)  sel (8|M0) r26.0<1>:ud r24.0<1;1,0>:ud 0x7F800000:ud {A@1}
(f0.1)  sel (8|M0) r27.0<1>:ud r25.0<1;1,0>:ud 0x7F800000:ud {A@1}
(W)     mov (8|M0) r[a0.0]<1>:ud r26.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r[a0.0,32]<1>:ud r27.0<1;1,0>:ud {A@1}
(W)     add (1|M0) a0.0<1>:uw a0.0<0;1,0>:uw 64:uw {A@1}
(W)     cmp (1|M0) (lt)f1.1 null<1>:uw a0.0<0;1,0>:uw 3072:uw {A@1}
(W&f1.1) jmpi LFast
(W)     jmpi LBits
// The general form, one register a turn: frexp(peak - logit) * inverse_fraction, then ldexp by the sum of exponents.
LGeneral:
(W)     mov (8|M0) r20.0<1>:f r[a0.0]<1;1,0>:f {A@1}
        cmp (8|M0) (lt)f0.0 null<1>:f r20.0<1;1,0>:f 0.0:f {A@1}
(f0.0)  cmp (8|M0) (le)f0.0 null<1>:f r20.0<1;1,0>:f r9.5<0;1,0>:f {A@1}
        add (8|M0) r21.0<1>:f r8.0<0;1,0>:f -r20.0<1;1,0>:f {A@1}
        mul (8|M0) r22.0<1>:f r20.0<1;1,0>:f 0.5:f {A@1}
        add (8|M0) r22.0<1>:f r9.7<0;1,0>:f -r22.0<1;1,0>:f {A@1}
(f0.0)  sel (8|M0) r21.0<1>:ud r22.0<1;1,0>:ud r21.0<1;1,0>:ud {A@1}
(f0.0)  sel (8|M0) r23.0<1>:d r9.4<0;1,0>:d r7.3<0;1,0>:d {A@1}
        and (8|M0) r24.0<1>:ud r21.0<1;1,0>:ud 0x7FFFFFFF:ud {A@1}
        cmp (8|M0) (lt)f0.1 null<1>:ud r24.0<1;1,0>:ud 0x00800000:ud {A@1}
        mul (8|M0) r25.0<1>:f r21.0<1;1,0>:f 0x5F800000:f {A@1}
(f0.1)  sel (8|M0) r25.0<1>:ud r25.0<1;1,0>:ud r21.0<1;1,0>:ud {A@1}
        mov (8|M0) r26.0<1>:d -126:d {A@1}
(f0.1)  mov (8|M0) r26.0<1>:d -190:d {A@1}
        shr (8|M0) r27.0<1>:ud r25.0<1;1,0>:ud 23:uw {A@1}
        and (8|M0) r27.0<1>:ud r27.0<1;1,0>:ud 0xFF:ud {A@1}
        add (8|M0) r27.0<1>:d r27.0<1;1,0>:d r26.0<1;1,0>:d {A@1}
        and (8|M0) r28.0<1>:ud r25.0<1;1,0>:ud 0x807FFFFF:ud {A@1}
        or (8|M0) r28.0<1>:ud r28.0<1;1,0>:ud 0x3F000000:ud {A@1}
// zero, infinite and NaN differences keep their value with exponent 0.
        add (8|M0) r29.0<1>:d r24.0<1;1,0>:d -1:d {A@1}
        cmp (8|M0) (ge)f0.1 null<1>:ud r29.0<1;1,0>:ud 0x7F7FFFFF:ud {A@1}
(f0.1)  mov (8|M0) r28.0<1>:ud r21.0<1;1,0>:ud {A@1}
(f0.1)  mov (8|M0) r27.0<1>:d 0:d {A@1}
        mul (8|M0) r30.0<1>:f r28.0<1;1,0>:f r7.0<0;1,0>:f {A@1}
        add (8|M0) r31.0<1>:d r27.0<1;1,0>:d r23.0<1;1,0>:d {A@1}
        cmp (8|M0) (lt)f0.1 null<1>:d r31.0<1;1,0>:d -124:d {A@1}
        add (8|M0) r32.0<1>:d r31.0<1;1,0>:d 124:d {A@1}
(~f0.1) mov (8|M0) r32.0<1>:d r31.0<1;1,0>:d {A@1}
        add (8|M0) r32.0<1>:d r32.0<1;1,0>:d 127:d {A@1}
        shl (8|M0) r32.0<1>:ud r32.0<1;1,0>:ud 23:uw {A@1}
        mul (8|M0) r30.0<1>:f r30.0<1;1,0>:f r32.0<1;1,0>:f {A@1}
(f0.1)  mul (8|M0) r30.0<1>:f r30.0<1;1,0>:f 0x01800000:f {A@1}
        cmp (8|M0) (lt)f0.1 null<1>:d r31.0<1;1,0>:d -149:d {A@1}
(f0.1)  mov (8|M0) r30.0<1>:ud 0x0:ud {A@1}
        cmp (8|M0) (gt)f0.1 null<1>:d r31.0<1;1,0>:d 10:d {A@1}
(f0.1)  mov (8|M0) r30.0<1>:ud 0x7F800000:ud {A@1}
        cmp (8|M0) (eq)f0.1 null<1>:f r20.0<1;1,0>:f r8.0<0;1,0>:f {A@1}
(f0.1)  mov (8|M0) r30.0<1>:ud 0x0:ud {A@1}
        cmp (8|M0) (eq)f0.1 null<1>:f (abs)r20.0<1;1,0>:f 0x7F800000:f {A@1}
(f0.1)  mov (8|M0) r30.0<1>:ud 0x7F800000:ud {A@1}
(W)     mov (8|M0) r[a0.0]<1>:ud r30.0<1;1,0>:ud {A@1}
(W)     add (1|M0) a0.0<1>:uw a0.0<0;1,0>:uw 32:uw {A@1}
(W)     cmp (1|M0) (lt)f1.1 null<1>:uw a0.0<0;1,0>:uw 3072:uw {A@1}
(W&f1.1) jmpi LGeneral
LBits:
(W)     sync.nop null {A@1}
(W)     mov (1|M0) a0.0<1>:uw 2048:uw {A@1}
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r5.3<0;1,0>:ud 1:ud {A@1}
(W&f0.0) jmpi LHistogram
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r5.3<0;1,0>:ud 3:ud {A@1}
(W&f0.0) jmpi LMass
(W)     jmpi LPick
// ---- mode 1: each lane adds the masses of its ids to its own row of 64 bins in SLM, rows of 256 B.
LHistogram:
(W)     add (8|M0) r50.0<1>:ud r12.0<1;1,0>:ud r14.2<0;1,0>:ud {A@1}
(W)     shl (8|M0) r50.0<1>:ud r50.0<1;1,0>:ud 8:uw {A@1}
LHist:
(W)     mov (8|M0) r54.0<1>:ud r[a0.0]<1;1,0>:ud {A@1}
(W)     mov (8|M0) r55.0<1>:ud r[a0.0,32]<1;1,0>:ud {A@1}
        add (8|M0) r56.0<1>:d r54.0<1;1,0>:d r9.6<0;1,0>:d {A@1}
        add (8|M0) r57.0<1>:d r55.0<1;1,0>:d r9.6<0;1,0>:d {A@1}
        shr (8|M0) r56.0<1>:ud r56.0<1;1,0>:ud r8.2<0;1,0>:ud {A@1}
        shr (8|M0) r57.0<1>:ud r57.0<1;1,0>:ud r8.2<0;1,0>:ud {A@1}
        cmp (8|M0) (lt)f0.0 null<1>:ud r54.0<1;1,0>:ud 0x7F800000:ud {A@1}
(f0.0)  cmp (8|M0) (ge)f0.0 null<1>:ud r54.0<1;1,0>:ud r8.1<0;1,0>:ud {A@1}
(f0.0)  cmp (8|M0) (lt)f0.0 null<1>:ud r56.0<1;1,0>:ud 64:ud {A@1}
        cmp (8|M0) (lt)f0.1 null<1>:ud r55.0<1;1,0>:ud 0x7F800000:ud {A@1}
(f0.1)  cmp (8|M0) (ge)f0.1 null<1>:ud r55.0<1;1,0>:ud r8.1<0;1,0>:ud {A@1}
(f0.1)  cmp (8|M0) (lt)f0.1 null<1>:ud r57.0<1;1,0>:ud 64:ud {A@1}
        shl (8|M0) r56.0<1>:ud r56.0<1;1,0>:ud 2:uw {A@1}
        shl (8|M0) r57.0<1>:ud r57.0<1;1,0>:ud 2:uw {A@1}
        add (8|M0) r56.0<1>:ud r56.0<1;1,0>:ud r50.0<1;1,0>:ud {A@1}
        add (8|M0) r57.0<1>:ud r57.0<1;1,0>:ud r50.0<1;1,0>:ud {A@1}
        mul (8|M0) r58.0<1>:f r54.0<1;1,0>:f -1.442695e+00:f {A@1}
        mul (8|M0) r59.0<1>:f r55.0<1;1,0>:f -1.442695e+00:f {A@1}
        sync.nop null {A@1}
        math.exp (8|M0) r58.0<1>:f r58.0<1;1,0>:f {$8}
        math.exp (8|M0) r59.0<1>:f r59.0<1;1,0>:f {$9}
(f0.0)  send.slm (8|M0) r60 r56 null:0 0x0 0x02100500 {A@1,$0}
        sync.nop null {$8.dst}
        add (8|M0) r60.0<1>:f r60.0<1;1,0>:f r58.0<1;1,0>:f {$0.dst}
(f0.0)  send.slm (8|M0) null r56 r60:1 0x0 0x02000504 {A@1,$1}
(f0.1)  send.slm (8|M0) r61 r57 null:0 0x0 0x02100500 {A@1,$2}
        sync.nop null {$9.dst}
        add (8|M0) r61.0<1>:f r61.0<1;1,0>:f r59.0<1;1,0>:f {$2.dst}
(f0.1)  send.slm (8|M0) null r57 r61:1 0x0 0x02000504 {A@1,$3}
(W)     sync.nop null {$1.dst}
(W)     sync.nop null {$3.dst}
(W)     add (1|M0) a0.0<1>:uw a0.0<0;1,0>:uw 64:uw {A@1}
(W)     cmp (1|M0) (lt)f1.1 null<1>:uw a0.0<0;1,0>:uw 3072:uw {A@1}
(W&f1.1) jmpi LHist
LHistDone:
(W)     send.slm (1|M0) r2 r0 null:0 0x0 0x0210001F {$4}
(W)     mov (8|M0) r3.0<1>:ud 0x0:ud {A@1}
(W)     mov (2|M0) r3.10<1>:ub r0.11<0;1,0>:ub {A@1}
(W)     mov (8|M0) null<1>:ud r2.0<1;1,0>:ud {$4.dst}
(W)     send.gtwy (1|M0) null r3 null:0 0x0 0x02000004 {A@1,$5}
(W)     sync.bar null
// Threads 0..7: bins 8t..8t+7, summed over the 128 lane rows in order.
(W)     cmp (1|M0) (ge)f0.0 null<1>:ud r6.0<0;1,0>:ud 8:ud {A@1}
(W&f0.0) jmpi LEnd
(W)     mov (8|M0) r96.0<1>:f 0.0:f {A@1}
(W)     shl (1|M0) r15.0<1>:ud r6.0<0;1,0>:ud 5:uw {A@1}
(W)     mov (1|M0) r32.0<1>:ud r15.0<0;1,0>:ud {A@1}
(W)     add (1|M0) r33.0<1>:ud r15.0<0;1,0>:ud 256:ud {A@1}
(W)     add (1|M0) r34.0<1>:ud r15.0<0;1,0>:ud 512:ud {A@1}
(W)     add (1|M0) r35.0<1>:ud r15.0<0;1,0>:ud 768:ud {A@1}
(W)     add (1|M0) r36.0<1>:ud r15.0<0;1,0>:ud 1024:ud {A@1}
(W)     add (1|M0) r37.0<1>:ud r15.0<0;1,0>:ud 1280:ud {A@1}
(W)     add (1|M0) r38.0<1>:ud r15.0<0;1,0>:ud 1536:ud {A@1}
(W)     add (1|M0) r39.0<1>:ud r15.0<0;1,0>:ud 1792:ud {A@1}
(W)     add (1|M0) r40.0<1>:ud r15.0<0;1,0>:ud 2048:ud {A@1}
(W)     add (1|M0) r41.0<1>:ud r15.0<0;1,0>:ud 2304:ud {A@1}
(W)     add (1|M0) r42.0<1>:ud r15.0<0;1,0>:ud 2560:ud {A@1}
(W)     add (1|M0) r43.0<1>:ud r15.0<0;1,0>:ud 2816:ud {A@1}
(W)     add (1|M0) r44.0<1>:ud r15.0<0;1,0>:ud 3072:ud {A@1}
(W)     add (1|M0) r45.0<1>:ud r15.0<0;1,0>:ud 3328:ud {A@1}
(W)     add (1|M0) r46.0<1>:ud r15.0<0;1,0>:ud 3584:ud {A@1}
(W)     add (1|M0) r47.0<1>:ud r15.0<0;1,0>:ud 3840:ud {A@1}
(W)     send.slm (1|M0) r48 r32 null:0 0x0 0x0210C500 {A@1,$0}
(W)     send.slm (1|M0) r49 r33 null:0 0x0 0x0210C500 {A@1,$1}
(W)     send.slm (1|M0) r50 r34 null:0 0x0 0x0210C500 {A@1,$2}
(W)     send.slm (1|M0) r51 r35 null:0 0x0 0x0210C500 {A@1,$3}
(W)     send.slm (1|M0) r52 r36 null:0 0x0 0x0210C500 {A@1,$4}
(W)     send.slm (1|M0) r53 r37 null:0 0x0 0x0210C500 {A@1,$5}
(W)     send.slm (1|M0) r54 r38 null:0 0x0 0x0210C500 {A@1,$6}
(W)     send.slm (1|M0) r55 r39 null:0 0x0 0x0210C500 {A@1,$7}
(W)     send.slm (1|M0) r56 r40 null:0 0x0 0x0210C500 {A@1,$8}
(W)     send.slm (1|M0) r57 r41 null:0 0x0 0x0210C500 {A@1,$9}
(W)     send.slm (1|M0) r58 r42 null:0 0x0 0x0210C500 {A@1,$10}
(W)     send.slm (1|M0) r59 r43 null:0 0x0 0x0210C500 {A@1,$11}
(W)     send.slm (1|M0) r60 r44 null:0 0x0 0x0210C500 {A@1,$12}
(W)     send.slm (1|M0) r61 r45 null:0 0x0 0x0210C500 {A@1,$13}
(W)     send.slm (1|M0) r62 r46 null:0 0x0 0x0210C500 {A@1,$14}
(W)     send.slm (1|M0) r63 r47 null:0 0x0 0x0210C500 {A@1,$15}
(W)     mov (1|M0) r97.0<1>:ud 0x0:ud {A@1}
LFold:
(W)     sync.nop null {$0.dst}
(W)     add (8|M0) r96.0<1>:f r96.0<1;1,0>:f r48.0<1;1,0>:f {A@1}
(W)     add (1|M0) r32.0<1>:ud r32.0<0;1,0>:ud 4096:ud {A@1}
(W)     send.slm (1|M0) r48 r32 null:0 0x0 0x0210C500 {A@1,$0}
(W)     sync.nop null {$1.dst}
(W)     add (8|M0) r96.0<1>:f r96.0<1;1,0>:f r49.0<1;1,0>:f {A@1}
(W)     add (1|M0) r33.0<1>:ud r33.0<0;1,0>:ud 4096:ud {A@1}
(W)     send.slm (1|M0) r49 r33 null:0 0x0 0x0210C500 {A@1,$1}
(W)     sync.nop null {$2.dst}
(W)     add (8|M0) r96.0<1>:f r96.0<1;1,0>:f r50.0<1;1,0>:f {A@1}
(W)     add (1|M0) r34.0<1>:ud r34.0<0;1,0>:ud 4096:ud {A@1}
(W)     send.slm (1|M0) r50 r34 null:0 0x0 0x0210C500 {A@1,$2}
(W)     sync.nop null {$3.dst}
(W)     add (8|M0) r96.0<1>:f r96.0<1;1,0>:f r51.0<1;1,0>:f {A@1}
(W)     add (1|M0) r35.0<1>:ud r35.0<0;1,0>:ud 4096:ud {A@1}
(W)     send.slm (1|M0) r51 r35 null:0 0x0 0x0210C500 {A@1,$3}
(W)     sync.nop null {$4.dst}
(W)     add (8|M0) r96.0<1>:f r96.0<1;1,0>:f r52.0<1;1,0>:f {A@1}
(W)     add (1|M0) r36.0<1>:ud r36.0<0;1,0>:ud 4096:ud {A@1}
(W)     send.slm (1|M0) r52 r36 null:0 0x0 0x0210C500 {A@1,$4}
(W)     sync.nop null {$5.dst}
(W)     add (8|M0) r96.0<1>:f r96.0<1;1,0>:f r53.0<1;1,0>:f {A@1}
(W)     add (1|M0) r37.0<1>:ud r37.0<0;1,0>:ud 4096:ud {A@1}
(W)     send.slm (1|M0) r53 r37 null:0 0x0 0x0210C500 {A@1,$5}
(W)     sync.nop null {$6.dst}
(W)     add (8|M0) r96.0<1>:f r96.0<1;1,0>:f r54.0<1;1,0>:f {A@1}
(W)     add (1|M0) r38.0<1>:ud r38.0<0;1,0>:ud 4096:ud {A@1}
(W)     send.slm (1|M0) r54 r38 null:0 0x0 0x0210C500 {A@1,$6}
(W)     sync.nop null {$7.dst}
(W)     add (8|M0) r96.0<1>:f r96.0<1;1,0>:f r55.0<1;1,0>:f {A@1}
(W)     add (1|M0) r39.0<1>:ud r39.0<0;1,0>:ud 4096:ud {A@1}
(W)     send.slm (1|M0) r55 r39 null:0 0x0 0x0210C500 {A@1,$7}
(W)     sync.nop null {$8.dst}
(W)     add (8|M0) r96.0<1>:f r96.0<1;1,0>:f r56.0<1;1,0>:f {A@1}
(W)     add (1|M0) r40.0<1>:ud r40.0<0;1,0>:ud 4096:ud {A@1}
(W)     send.slm (1|M0) r56 r40 null:0 0x0 0x0210C500 {A@1,$8}
(W)     sync.nop null {$9.dst}
(W)     add (8|M0) r96.0<1>:f r96.0<1;1,0>:f r57.0<1;1,0>:f {A@1}
(W)     add (1|M0) r41.0<1>:ud r41.0<0;1,0>:ud 4096:ud {A@1}
(W)     send.slm (1|M0) r57 r41 null:0 0x0 0x0210C500 {A@1,$9}
(W)     sync.nop null {$10.dst}
(W)     add (8|M0) r96.0<1>:f r96.0<1;1,0>:f r58.0<1;1,0>:f {A@1}
(W)     add (1|M0) r42.0<1>:ud r42.0<0;1,0>:ud 4096:ud {A@1}
(W)     send.slm (1|M0) r58 r42 null:0 0x0 0x0210C500 {A@1,$10}
(W)     sync.nop null {$11.dst}
(W)     add (8|M0) r96.0<1>:f r96.0<1;1,0>:f r59.0<1;1,0>:f {A@1}
(W)     add (1|M0) r43.0<1>:ud r43.0<0;1,0>:ud 4096:ud {A@1}
(W)     send.slm (1|M0) r59 r43 null:0 0x0 0x0210C500 {A@1,$11}
(W)     sync.nop null {$12.dst}
(W)     add (8|M0) r96.0<1>:f r96.0<1;1,0>:f r60.0<1;1,0>:f {A@1}
(W)     add (1|M0) r44.0<1>:ud r44.0<0;1,0>:ud 4096:ud {A@1}
(W)     send.slm (1|M0) r60 r44 null:0 0x0 0x0210C500 {A@1,$12}
(W)     sync.nop null {$13.dst}
(W)     add (8|M0) r96.0<1>:f r96.0<1;1,0>:f r61.0<1;1,0>:f {A@1}
(W)     add (1|M0) r45.0<1>:ud r45.0<0;1,0>:ud 4096:ud {A@1}
(W)     send.slm (1|M0) r61 r45 null:0 0x0 0x0210C500 {A@1,$13}
(W)     sync.nop null {$14.dst}
(W)     add (8|M0) r96.0<1>:f r96.0<1;1,0>:f r62.0<1;1,0>:f {A@1}
(W)     add (1|M0) r46.0<1>:ud r46.0<0;1,0>:ud 4096:ud {A@1}
(W)     send.slm (1|M0) r62 r46 null:0 0x0 0x0210C500 {A@1,$14}
(W)     sync.nop null {$15.dst}
(W)     add (8|M0) r96.0<1>:f r96.0<1;1,0>:f r63.0<1;1,0>:f {A@1}
(W)     add (1|M0) r47.0<1>:ud r47.0<0;1,0>:ud 4096:ud {A@1}
(W)     send.slm (1|M0) r63 r47 null:0 0x0 0x0210C500 {A@1,$15}
(W)     add (1|M0) r97.0<1>:ud r97.0<0;1,0>:ud 1:ud {A@1}
(W)     cmp (1|M0) (lt)f1.1 null<1>:ud r97.0<0;1,0>:ud 7:ud {A@1}
(W&f1.1) jmpi LFold
// Rows 112..127.
(W)     sync.nop null {$0.dst}
(W)     add (8|M0) r96.0<1>:f r96.0<1;1,0>:f r48.0<1;1,0>:f {A@1}
(W)     sync.nop null {$1.dst}
(W)     add (8|M0) r96.0<1>:f r96.0<1;1,0>:f r49.0<1;1,0>:f {A@1}
(W)     sync.nop null {$2.dst}
(W)     add (8|M0) r96.0<1>:f r96.0<1;1,0>:f r50.0<1;1,0>:f {A@1}
(W)     sync.nop null {$3.dst}
(W)     add (8|M0) r96.0<1>:f r96.0<1;1,0>:f r51.0<1;1,0>:f {A@1}
(W)     sync.nop null {$4.dst}
(W)     add (8|M0) r96.0<1>:f r96.0<1;1,0>:f r52.0<1;1,0>:f {A@1}
(W)     sync.nop null {$5.dst}
(W)     add (8|M0) r96.0<1>:f r96.0<1;1,0>:f r53.0<1;1,0>:f {A@1}
(W)     sync.nop null {$6.dst}
(W)     add (8|M0) r96.0<1>:f r96.0<1;1,0>:f r54.0<1;1,0>:f {A@1}
(W)     sync.nop null {$7.dst}
(W)     add (8|M0) r96.0<1>:f r96.0<1;1,0>:f r55.0<1;1,0>:f {A@1}
(W)     sync.nop null {$8.dst}
(W)     add (8|M0) r96.0<1>:f r96.0<1;1,0>:f r56.0<1;1,0>:f {A@1}
(W)     sync.nop null {$9.dst}
(W)     add (8|M0) r96.0<1>:f r96.0<1;1,0>:f r57.0<1;1,0>:f {A@1}
(W)     sync.nop null {$10.dst}
(W)     add (8|M0) r96.0<1>:f r96.0<1;1,0>:f r58.0<1;1,0>:f {A@1}
(W)     sync.nop null {$11.dst}
(W)     add (8|M0) r96.0<1>:f r96.0<1;1,0>:f r59.0<1;1,0>:f {A@1}
(W)     sync.nop null {$12.dst}
(W)     add (8|M0) r96.0<1>:f r96.0<1;1,0>:f r60.0<1;1,0>:f {A@1}
(W)     sync.nop null {$13.dst}
(W)     add (8|M0) r96.0<1>:f r96.0<1;1,0>:f r61.0<1;1,0>:f {A@1}
(W)     sync.nop null {$14.dst}
(W)     add (8|M0) r96.0<1>:f r96.0<1;1,0>:f r62.0<1;1,0>:f {A@1}
(W)     sync.nop null {$15.dst}
(W)     add (8|M0) r96.0<1>:f r96.0<1;1,0>:f r63.0<1;1,0>:f {A@1}
// partial[chunk * 64 + 8t ..]
(W)     shl (1|M0) r15.0<1>:ud r6.1<0;1,0>:ud 8:uw {A@1}
(W)     shl (1|M0) r15.1<1>:ud r6.0<0;1,0>:ud 5:uw {A@1}
(W)     add (1|M0) r15.0<1>:ud r15.0<0;1,0>:ud r15.1<0;1,0>:ud {A@1}
(W)     addc (1|M0) r2.0<1>:ud r4.4<0;1,0>:ud r15.0<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (1|M0) r120.0<1>:ud acc0.0<0;1,0>:ud {A@1}
(W)     add (1|M0) r2.1<1>:ud r4.5<0;1,0>:ud r120.0<0;1,0>:ud {A@1}
(W)     send.ugm (1|M0) null r2 r96:1 0x0 0x0200C584 {A@1,$0}
(W)     jmpi LEnd
// ---- mode 3: the mass inside the boundary and the ties on it, per chunk.
LMass:
(W)     mov (8|M0) r50.0<1>:f 0.0:f {A@1}
(W)     mov (8|M0) r51.0<1>:ud 0x0:ud {A@1}
LMassLoop:
(W)     mov (8|M0) r54.0<1>:ud r[a0.0]<1;1,0>:ud {A@1}
(W)     mov (8|M0) r55.0<1>:ud r[a0.0,32]<1;1,0>:ud {A@1}
        mul (8|M0) r58.0<1>:f r54.0<1;1,0>:f -1.442695e+00:f {A@1}
        mul (8|M0) r59.0<1>:f r55.0<1;1,0>:f -1.442695e+00:f {A@1}
        sync.nop null {A@1}
        math.exp (8|M0) r58.0<1>:f r58.0<1;1,0>:f {$8}
        math.exp (8|M0) r59.0<1>:f r59.0<1;1,0>:f {$9}
        cmp (8|M0) (lt)f0.0 null<1>:ud r54.0<1;1,0>:ud r9.3<0;1,0>:ud {A@1}
        cmp (8|M0) (eq)f0.1 null<1>:ud r54.0<1;1,0>:ud r9.3<0;1,0>:ud {A@1}
(f0.1)  cmp (8|M0) (lt)f0.1 null<1>:ud r54.0<1;1,0>:ud 0x7F800000:ud {A@1}
        sync.nop null {$8.dst}
(f0.0)  add (8|M0) r50.0<1>:f r50.0<1;1,0>:f r58.0<1;1,0>:f {A@1}
(f0.1)  add (8|M0) r51.0<1>:ud r51.0<1;1,0>:ud 1:ud {A@1}
        cmp (8|M0) (lt)f0.0 null<1>:ud r55.0<1;1,0>:ud r9.3<0;1,0>:ud {A@1}
        cmp (8|M0) (eq)f0.1 null<1>:ud r55.0<1;1,0>:ud r9.3<0;1,0>:ud {A@1}
(f0.1)  cmp (8|M0) (lt)f0.1 null<1>:ud r55.0<1;1,0>:ud 0x7F800000:ud {A@1}
        sync.nop null {$9.dst}
(f0.0)  add (8|M0) r50.0<1>:f r50.0<1;1,0>:f r59.0<1;1,0>:f {A@1}
(f0.1)  add (8|M0) r51.0<1>:ud r51.0<1;1,0>:ud 1:ud {A@1}
(W)     add (1|M0) a0.0<1>:uw a0.0<0;1,0>:uw 64:uw {A@1}
(W)     cmp (1|M0) (lt)f1.1 null<1>:uw a0.0<0;1,0>:uw 3072:uw {A@1}
(W&f1.1) jmpi LMassLoop
// ((a0 + a1) + (a2 + a3)) + ((a4 + a5) + (a6 + a7)), stored with the ties at thread * 8.
(W)     add (1|M0) r60.0<1>:f r50.0<0;1,0>:f r50.1<0;1,0>:f {A@1}
(W)     add (1|M0) r60.1<1>:f r50.2<0;1,0>:f r50.3<0;1,0>:f {A@1}
(W)     add (1|M0) r60.2<1>:f r50.4<0;1,0>:f r50.5<0;1,0>:f {A@1}
(W)     add (1|M0) r60.3<1>:f r50.6<0;1,0>:f r50.7<0;1,0>:f {A@1}
(W)     add (1|M0) r60.4<1>:f r60.0<0;1,0>:f r60.1<0;1,0>:f {A@1}
(W)     add (1|M0) r60.5<1>:f r60.2<0;1,0>:f r60.3<0;1,0>:f {A@1}
(W)     add (1|M0) r61.0<1>:f r60.4<0;1,0>:f r60.5<0;1,0>:f {A@1}
(W)     add (1|M0) r60.0<1>:ud r51.0<0;1,0>:ud r51.1<0;1,0>:ud {A@1}
(W)     add (1|M0) r60.1<1>:ud r51.2<0;1,0>:ud r51.3<0;1,0>:ud {A@1}
(W)     add (1|M0) r60.2<1>:ud r51.4<0;1,0>:ud r51.5<0;1,0>:ud {A@1}
(W)     add (1|M0) r60.3<1>:ud r51.6<0;1,0>:ud r51.7<0;1,0>:ud {A@1}
(W)     add (1|M0) r60.4<1>:ud r60.0<0;1,0>:ud r60.1<0;1,0>:ud {A@1}
(W)     add (1|M0) r60.5<1>:ud r60.2<0;1,0>:ud r60.3<0;1,0>:ud {A@1}
(W)     add (1|M0) r61.1<1>:ud r60.4<0;1,0>:ud r60.5<0;1,0>:ud {A@1}
(W)     shl (1|M0) r62.0<1>:ud r6.0<0;1,0>:ud 3:uw {A@1}
(W)     send.slm (1|M0) null r62 r61:1 0x0 0x02009504 {A@1,$0}
(W)     send.slm (1|M0) r2 r0 null:0 0x0 0x0210001F {$4}
(W)     mov (8|M0) r3.0<1>:ud 0x0:ud {A@1}
(W)     mov (2|M0) r3.10<1>:ub r0.11<0;1,0>:ub {A@1}
(W)     mov (8|M0) null<1>:ud r2.0<1;1,0>:ud {$4.dst}
(W)     send.gtwy (1|M0) null r3 null:0 0x0 0x02000004 {A@1,$5}
(W)     sync.bar null
// Threads 0 and 1 (a fused pair, the same work): subgroups in pairs, then partial[2 * chunk] = {inside, ties}.
(W)     cmp (1|M0) (ge)f0.0 null<1>:ud r6.0<0;1,0>:ud 2:ud {A@1}
(W&f0.0) jmpi LEnd
(W)     sync.nop null {$0.dst}
(W)     mov (1|M0) r62.0<1>:ud 0x0:ud {A@1}
(W)     send.slm (1|M0) r64 r62 null:0 0x0 0x0240E500 {A@1,$0}
(W)     sync.nop null {$0.dst}
(W)     add (1|M0) r68.0<1>:f r64.0<0;1,0>:f r64.2<0;1,0>:f {A@1}
(W)     add (1|M0) r68.1<1>:f r64.4<0;1,0>:f r64.6<0;1,0>:f {A@1}
(W)     add (1|M0) r68.2<1>:f r65.0<0;1,0>:f r65.2<0;1,0>:f {A@1}
(W)     add (1|M0) r68.3<1>:f r65.4<0;1,0>:f r65.6<0;1,0>:f {A@1}
(W)     add (1|M0) r68.4<1>:f r66.0<0;1,0>:f r66.2<0;1,0>:f {A@1}
(W)     add (1|M0) r68.5<1>:f r66.4<0;1,0>:f r66.6<0;1,0>:f {A@1}
(W)     add (1|M0) r68.6<1>:f r67.0<0;1,0>:f r67.2<0;1,0>:f {A@1}
(W)     add (1|M0) r68.7<1>:f r67.4<0;1,0>:f r67.6<0;1,0>:f {A@1}
(W)     add (1|M0) r69.0<1>:f r68.0<0;1,0>:f 0.0:f {A@1}
(W)     add (1|M0) r69.0<1>:f r69.0<0;1,0>:f r68.1<0;1,0>:f {A@1}
(W)     add (1|M0) r69.0<1>:f r69.0<0;1,0>:f r68.2<0;1,0>:f {A@1}
(W)     add (1|M0) r69.0<1>:f r69.0<0;1,0>:f r68.3<0;1,0>:f {A@1}
(W)     add (1|M0) r69.0<1>:f r69.0<0;1,0>:f r68.4<0;1,0>:f {A@1}
(W)     add (1|M0) r69.0<1>:f r69.0<0;1,0>:f r68.5<0;1,0>:f {A@1}
(W)     add (1|M0) r69.0<1>:f r69.0<0;1,0>:f r68.6<0;1,0>:f {A@1}
(W)     add (1|M0) r69.0<1>:f r69.0<0;1,0>:f r68.7<0;1,0>:f {A@1}
(W)     add (8|M0) r70.0<1>:ud r64.0<1;1,0>:ud r65.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r70.0<1>:ud r70.0<1;1,0>:ud r66.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r70.0<1>:ud r70.0<1;1,0>:ud r67.0<1;1,0>:ud {A@1}
(W)     add (1|M0) r69.1<1>:ud r70.1<0;1,0>:ud r70.3<0;1,0>:ud {A@1}
(W)     add (1|M0) r69.1<1>:ud r69.1<0;1,0>:ud r70.5<0;1,0>:ud {A@1}
(W)     add (1|M0) r69.1<1>:ud r69.1<0;1,0>:ud r70.7<0;1,0>:ud {A@1}
(W)     shl (1|M0) r15.0<1>:ud r6.1<0;1,0>:ud 3:uw {A@1}
(W)     addc (1|M0) r2.0<1>:ud r4.4<0;1,0>:ud r15.0<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (1|M0) r120.0<1>:ud acc0.0<0;1,0>:ud {A@1}
(W)     add (1|M0) r2.1<1>:ud r4.5<0;1,0>:ud r120.0<0;1,0>:ud {A@1}
(W)     send.ugm (1|M0) null r2 r69:1 0x0 0x02009584 {A@1,$1}
(W)     jmpi LEnd
// ---- mode 5: the amounts of the chosen chunk's ids in SLM (a tie negated), then threads 0 and 1 walk them in id order.
LPick:
(W)     add (8|M0) r50.0<1>:ud r12.0<1;1,0>:ud r14.2<0;1,0>:ud {A@1}
(W)     shl (8|M0) r50.0<1>:ud r50.0<1;1,0>:ud 2:uw {A@1}
LPickLoop:
(W)     mov (8|M0) r54.0<1>:ud r[a0.0]<1;1,0>:ud {A@1}
(W)     mov (8|M0) r55.0<1>:ud r[a0.0,32]<1;1,0>:ud {A@1}
        mul (8|M0) r58.0<1>:f r54.0<1;1,0>:f -1.442695e+00:f {A@1}
        mul (8|M0) r59.0<1>:f r55.0<1;1,0>:f -1.442695e+00:f {A@1}
        sync.nop null {A@1}
        math.exp (8|M0) r58.0<1>:f r58.0<1;1,0>:f {$8}
        math.exp (8|M0) r59.0<1>:f r59.0<1;1,0>:f {$9}
        cmp (8|M0) (lt)f0.0 null<1>:ud r54.0<1;1,0>:ud r9.3<0;1,0>:ud {A@1}
        cmp (8|M0) (eq)f0.1 null<1>:ud r54.0<1;1,0>:ud r9.3<0;1,0>:ud {A@1}
(f0.1)  cmp (8|M0) (lt)f0.1 null<1>:ud r54.0<1;1,0>:ud 0x7F800000:ud {A@1}
        sync.nop null {$8.dst}
(f0.0)  sel (8|M0) r60.0<1>:f r58.0<1;1,0>:f 0.0:f {A@1}
(f0.1)  mov (8|M0) r60.0<1>:f -r58.0<1;1,0>:f {A@1}
        cmp (8|M0) (lt)f0.0 null<1>:ud r55.0<1;1,0>:ud r9.3<0;1,0>:ud {A@1}
        cmp (8|M0) (eq)f0.1 null<1>:ud r55.0<1;1,0>:ud r9.3<0;1,0>:ud {A@1}
(f0.1)  cmp (8|M0) (lt)f0.1 null<1>:ud r55.0<1;1,0>:ud 0x7F800000:ud {A@1}
        sync.nop null {$9.dst}
(f0.0)  sel (8|M0) r61.0<1>:f r59.0<1;1,0>:f 0.0:f {A@1}
(f0.1)  mov (8|M0) r61.0<1>:f -r59.0<1;1,0>:f {A@1}
        send.slm (8|M0) null r50 r60:1 0x0 0x02000504 {A@1,$0}
(W)     add (8|M0) r62.0<1>:ud r50.0<1;1,0>:ud 512:ud {A@1}
        send.slm (8|M0) null r62 r61:1 0x0 0x02000504 {A@1,$1}
(W)     sync.nop null {$0.dst}
(W)     sync.nop null {$1.dst}
(W)     add (8|M0) r50.0<1>:ud r50.0<1;1,0>:ud 1024:ud {A@1}
(W)     add (1|M0) a0.0<1>:uw a0.0<0;1,0>:uw 64:uw {A@1}
(W)     cmp (1|M0) (lt)f1.1 null<1>:uw a0.0<0;1,0>:uw 3072:uw {A@1}
(W&f1.1) jmpi LPickLoop
(W)     send.slm (1|M0) r2 r0 null:0 0x0 0x0210001F {$4}
(W)     mov (8|M0) r3.0<1>:ud 0x0:ud {A@1}
(W)     mov (2|M0) r3.10<1>:ub r0.11<0;1,0>:ub {A@1}
(W)     mov (8|M0) null<1>:ud r2.0<1;1,0>:ud {$4.dst}
(W)     send.gtwy (1|M0) null r3 null:0 0x0 0x02000004 {A@1,$5}
(W)     sync.bar null
(W)     cmp (1|M0) (ge)f0.0 null<1>:ud r6.0<0;1,0>:ud 2:ud {A@1}
(W&f0.0) jmpi LEnd
// r70: token, quota, residual, id of the next amount, amount. r74: block of 64 amounts.
(W)     mov (1|M0) r70.0<1>:d r11.0<0;1,0>:d {A@1}
(W)     mov (1|M0) r70.1<1>:ud r8.6<0;1,0>:ud {A@1}
(W)     mov (1|M0) r70.2<1>:f r8.7<0;1,0>:f {A@1}
(W)     mov (1|M0) r70.3<1>:d r14.0<0;1,0>:d {A@1}
(W)     mov (1|M0) r74.0<1>:ud 0x0:ud {A@1}
(W)     mov (1|M0) r76.0<1>:ud 0x0:ud {A@1}
(W)     mov (1|M0) r77.0<1>:ud 256:ud {A@1}
(W)     send.slm (1|M0) r32 r76 null:0 0x0 0x0280F500 {A@1,$0}
(W)     send.slm (1|M0) r40 r77 null:0 0x0 0x0280F500 {A@1,$1}
// even blocks arrive in r32..r39, odd ones in r40..r47; r75 counts the block's eight registers.
LBlock:
(W)     mov (1|M0) r75.0<1>:ud 0x0:ud {A@1}
(W)     and (1|M0) (ne)f0.0 null<1>:ud r74.0<0;1,0>:ud 1:ud {A@1}
(W&f0.0) jmpi LOdd
(W)     sync.nop null {$0.dst}
(W)     mov (1|M0) a0.0<1>:uw 1024:uw {A@1}
(W)     jmpi LRegister
LOdd:
(W)     sync.nop null {$1.dst}
(W)     mov (1|M0) a0.0<1>:uw 1280:uw {A@1}
LRegister:
(W)     mov (8|M0) r50.0<1>:ud r[a0.0]<1;1,0>:ud {A@1}
(W)     or (4|M0) r51.0<1>:ud r50.0<1;1,0>:ud r50.4<1;1,0>:ud {A@1}
(W)     or (2|M0) r51.0<1>:ud r51.0<1;1,0>:ud r51.2<1;1,0>:ud {A@1}
(W)     or (1|M0) r51.0<1>:ud r51.0<0;1,0>:ud r51.1<0;1,0>:ud {A@1}
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r51.0<0;1,0>:ud 0x0:ud {A@1}
(W&f0.0) jmpi LRegisterDone
// lane 0
(W)     cmp (1|M0) (eq)f0.0 null<1>:f r50.0<0;1,0>:f 0.0:f {A@1}
(W&f0.0) jmpi LDone0
(W)     cmp (1|M0) (gt)f0.0 null<1>:f r50.0<0;1,0>:f 0.0:f {A@1}
(W&f0.0) jmpi LKeep0
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r70.1<0;1,0>:ud 0x0:ud {A@1}
(W&f0.0) jmpi LDone0
(W)     add (1|M0) r70.1<1>:ud r70.1<0;1,0>:ud 0xFFFFFFFF:ud {A@1}
LKeep0:
(W)     mov (1|M0) r70.0<1>:d r70.3<0;1,0>:d {A@1}
(W)     mov (1|M0) r70.4<1>:f (abs)r50.0<0;1,0>:f {A@1}
(W)     cmp (1|M0) (lt)f0.0 null<1>:f r70.2<0;1,0>:f r70.4<0;1,0>:f {A@1}
(W&f0.0) jmpi LFound
(W)     add (1|M0) r70.2<1>:f r70.2<0;1,0>:f -r70.4<0;1,0>:f {A@1}
LDone0:
// lane 1
(W)     cmp (1|M0) (eq)f0.0 null<1>:f r50.1<0;1,0>:f 0.0:f {A@1}
(W&f0.0) jmpi LDone1
(W)     cmp (1|M0) (gt)f0.0 null<1>:f r50.1<0;1,0>:f 0.0:f {A@1}
(W&f0.0) jmpi LKeep1
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r70.1<0;1,0>:ud 0x0:ud {A@1}
(W&f0.0) jmpi LDone1
(W)     add (1|M0) r70.1<1>:ud r70.1<0;1,0>:ud 0xFFFFFFFF:ud {A@1}
LKeep1:
(W)     add (1|M0) r70.0<1>:d r70.3<0;1,0>:d 1:d {A@1}
(W)     mov (1|M0) r70.4<1>:f (abs)r50.1<0;1,0>:f {A@1}
(W)     cmp (1|M0) (lt)f0.0 null<1>:f r70.2<0;1,0>:f r70.4<0;1,0>:f {A@1}
(W&f0.0) jmpi LFound
(W)     add (1|M0) r70.2<1>:f r70.2<0;1,0>:f -r70.4<0;1,0>:f {A@1}
LDone1:
// lane 2
(W)     cmp (1|M0) (eq)f0.0 null<1>:f r50.2<0;1,0>:f 0.0:f {A@1}
(W&f0.0) jmpi LDone2
(W)     cmp (1|M0) (gt)f0.0 null<1>:f r50.2<0;1,0>:f 0.0:f {A@1}
(W&f0.0) jmpi LKeep2
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r70.1<0;1,0>:ud 0x0:ud {A@1}
(W&f0.0) jmpi LDone2
(W)     add (1|M0) r70.1<1>:ud r70.1<0;1,0>:ud 0xFFFFFFFF:ud {A@1}
LKeep2:
(W)     add (1|M0) r70.0<1>:d r70.3<0;1,0>:d 2:d {A@1}
(W)     mov (1|M0) r70.4<1>:f (abs)r50.2<0;1,0>:f {A@1}
(W)     cmp (1|M0) (lt)f0.0 null<1>:f r70.2<0;1,0>:f r70.4<0;1,0>:f {A@1}
(W&f0.0) jmpi LFound
(W)     add (1|M0) r70.2<1>:f r70.2<0;1,0>:f -r70.4<0;1,0>:f {A@1}
LDone2:
// lane 3
(W)     cmp (1|M0) (eq)f0.0 null<1>:f r50.3<0;1,0>:f 0.0:f {A@1}
(W&f0.0) jmpi LDone3
(W)     cmp (1|M0) (gt)f0.0 null<1>:f r50.3<0;1,0>:f 0.0:f {A@1}
(W&f0.0) jmpi LKeep3
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r70.1<0;1,0>:ud 0x0:ud {A@1}
(W&f0.0) jmpi LDone3
(W)     add (1|M0) r70.1<1>:ud r70.1<0;1,0>:ud 0xFFFFFFFF:ud {A@1}
LKeep3:
(W)     add (1|M0) r70.0<1>:d r70.3<0;1,0>:d 3:d {A@1}
(W)     mov (1|M0) r70.4<1>:f (abs)r50.3<0;1,0>:f {A@1}
(W)     cmp (1|M0) (lt)f0.0 null<1>:f r70.2<0;1,0>:f r70.4<0;1,0>:f {A@1}
(W&f0.0) jmpi LFound
(W)     add (1|M0) r70.2<1>:f r70.2<0;1,0>:f -r70.4<0;1,0>:f {A@1}
LDone3:
// lane 4
(W)     cmp (1|M0) (eq)f0.0 null<1>:f r50.4<0;1,0>:f 0.0:f {A@1}
(W&f0.0) jmpi LDone4
(W)     cmp (1|M0) (gt)f0.0 null<1>:f r50.4<0;1,0>:f 0.0:f {A@1}
(W&f0.0) jmpi LKeep4
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r70.1<0;1,0>:ud 0x0:ud {A@1}
(W&f0.0) jmpi LDone4
(W)     add (1|M0) r70.1<1>:ud r70.1<0;1,0>:ud 0xFFFFFFFF:ud {A@1}
LKeep4:
(W)     add (1|M0) r70.0<1>:d r70.3<0;1,0>:d 4:d {A@1}
(W)     mov (1|M0) r70.4<1>:f (abs)r50.4<0;1,0>:f {A@1}
(W)     cmp (1|M0) (lt)f0.0 null<1>:f r70.2<0;1,0>:f r70.4<0;1,0>:f {A@1}
(W&f0.0) jmpi LFound
(W)     add (1|M0) r70.2<1>:f r70.2<0;1,0>:f -r70.4<0;1,0>:f {A@1}
LDone4:
// lane 5
(W)     cmp (1|M0) (eq)f0.0 null<1>:f r50.5<0;1,0>:f 0.0:f {A@1}
(W&f0.0) jmpi LDone5
(W)     cmp (1|M0) (gt)f0.0 null<1>:f r50.5<0;1,0>:f 0.0:f {A@1}
(W&f0.0) jmpi LKeep5
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r70.1<0;1,0>:ud 0x0:ud {A@1}
(W&f0.0) jmpi LDone5
(W)     add (1|M0) r70.1<1>:ud r70.1<0;1,0>:ud 0xFFFFFFFF:ud {A@1}
LKeep5:
(W)     add (1|M0) r70.0<1>:d r70.3<0;1,0>:d 5:d {A@1}
(W)     mov (1|M0) r70.4<1>:f (abs)r50.5<0;1,0>:f {A@1}
(W)     cmp (1|M0) (lt)f0.0 null<1>:f r70.2<0;1,0>:f r70.4<0;1,0>:f {A@1}
(W&f0.0) jmpi LFound
(W)     add (1|M0) r70.2<1>:f r70.2<0;1,0>:f -r70.4<0;1,0>:f {A@1}
LDone5:
// lane 6
(W)     cmp (1|M0) (eq)f0.0 null<1>:f r50.6<0;1,0>:f 0.0:f {A@1}
(W&f0.0) jmpi LDone6
(W)     cmp (1|M0) (gt)f0.0 null<1>:f r50.6<0;1,0>:f 0.0:f {A@1}
(W&f0.0) jmpi LKeep6
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r70.1<0;1,0>:ud 0x0:ud {A@1}
(W&f0.0) jmpi LDone6
(W)     add (1|M0) r70.1<1>:ud r70.1<0;1,0>:ud 0xFFFFFFFF:ud {A@1}
LKeep6:
(W)     add (1|M0) r70.0<1>:d r70.3<0;1,0>:d 6:d {A@1}
(W)     mov (1|M0) r70.4<1>:f (abs)r50.6<0;1,0>:f {A@1}
(W)     cmp (1|M0) (lt)f0.0 null<1>:f r70.2<0;1,0>:f r70.4<0;1,0>:f {A@1}
(W&f0.0) jmpi LFound
(W)     add (1|M0) r70.2<1>:f r70.2<0;1,0>:f -r70.4<0;1,0>:f {A@1}
LDone6:
// lane 7
(W)     cmp (1|M0) (eq)f0.0 null<1>:f r50.7<0;1,0>:f 0.0:f {A@1}
(W&f0.0) jmpi LRegisterDone
(W)     cmp (1|M0) (gt)f0.0 null<1>:f r50.7<0;1,0>:f 0.0:f {A@1}
(W&f0.0) jmpi LKeep7
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r70.1<0;1,0>:ud 0x0:ud {A@1}
(W&f0.0) jmpi LRegisterDone
(W)     add (1|M0) r70.1<1>:ud r70.1<0;1,0>:ud 0xFFFFFFFF:ud {A@1}
LKeep7:
(W)     add (1|M0) r70.0<1>:d r70.3<0;1,0>:d 7:d {A@1}
(W)     mov (1|M0) r70.4<1>:f (abs)r50.7<0;1,0>:f {A@1}
(W)     cmp (1|M0) (lt)f0.0 null<1>:f r70.2<0;1,0>:f r70.4<0;1,0>:f {A@1}
(W&f0.0) jmpi LFound
(W)     add (1|M0) r70.2<1>:f r70.2<0;1,0>:f -r70.4<0;1,0>:f {A@1}
LRegisterDone:
(W)     add (1|M0) r70.3<1>:d r70.3<0;1,0>:d 8:d {A@1}
(W)     add (1|M0) a0.0<1>:uw a0.0<0;1,0>:uw 32:uw {A@1}
(W)     add (1|M0) r75.0<1>:ud r75.0<0;1,0>:ud 1:ud {A@1}
(W)     cmp (1|M0) (lt)f1.1 null<1>:ud r75.0<0;1,0>:ud 8:ud {A@1}
(W&f1.1) jmpi LRegister
// Ask for the block two on, into the buffer just walked; the last two ask for nothing.
(W)     add (1|M0) r75.1<1>:ud r74.0<0;1,0>:ud 2:ud {A@1}
(W)     cmp (1|M0) (ge)f0.0 null<1>:ud r75.1<0;1,0>:ud 64:ud {A@1}
(W&f0.0) jmpi LAsked
(W)     and (1|M0) (ne)f0.0 null<1>:ud r74.0<0;1,0>:ud 1:ud {A@1}
(W&f0.0) jmpi LAskOdd
(W)     add (1|M0) r76.0<1>:ud r76.0<0;1,0>:ud 512:ud {A@1}
(W)     send.slm (1|M0) r32 r76 null:0 0x0 0x0280F500 {A@1,$0}
(W)     jmpi LAsked
LAskOdd:
(W)     add (1|M0) r77.0<1>:ud r77.0<0;1,0>:ud 512:ud {A@1}
(W)     send.slm (1|M0) r40 r77 null:0 0x0 0x0280F500 {A@1,$1}
LAsked:
(W)     add (1|M0) r74.0<1>:ud r74.0<0;1,0>:ud 1:ud {A@1}
(W)     cmp (1|M0) (lt)f1.1 null<1>:ud r74.0<0;1,0>:ud 64:ud {A@1}
(W&f1.1) jmpi LBlock
LFound:
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r6.0<0;1,0>:ud 0:ud {A@1}
(W)     mov (2|M0) r2.0<1>:ud r5.0<1;1,0>:ud {A@1}
(W&f0.0) send.ugm (1|M0) null r2 r70:1 0x0 0x02008584 {A@1,$4}
(W)     jmpi LEnd
// ---- mode 2: add the chunks' bins in chunk order, then the bin that reaches the cutoff. Threads 0 and 1 do the same.
LNarrow:
(W)     send.slm (1|M0) r2 r0 null:0 0x0 0x0210001F {$4}
(W)     mov (8|M0) r3.0<1>:ud 0x0:ud {A@1}
(W)     mov (2|M0) r3.10<1>:ub r0.11<0;1,0>:ub {A@1}
(W)     mov (8|M0) null<1>:ud r2.0<1;1,0>:ud {$4.dst}
(W)     send.gtwy (1|M0) null r3 null:0 0x0 0x02000004 {A@1,$5}
(W)     sync.bar null
(W)     cmp (1|M0) (ge)f0.0 null<1>:ud r6.0<0;1,0>:ud 2:ud {A@1}
(W&f0.0) jmpi LEnd
(W)     mov (16|M0) r96.0<1>:f 0.0:f {A@1}
(W)     mov (16|M0) r98.0<1>:f 0.0:f
(W)     mov (16|M0) r100.0<1>:f 0.0:f
(W)     mov (16|M0) r102.0<1>:f 0.0:f
// four rows of 256 B under way, in r32..r63; r16..r19 their addresses.
(W)     mov (2|M0) r16.0<1>:ud r4.4<1;1,0>:ud {A@1}
(W)     addc (1|M0) r17.0<1>:ud r4.4<0;1,0>:ud 256:ud {AccWrEn,A@1}
(W)     mov (1|M0) r120.0<1>:ud acc0.0<0;1,0>:ud {A@1}
(W)     add (1|M0) r17.1<1>:ud r4.5<0;1,0>:ud r120.0<0;1,0>:ud {A@1}
(W)     addc (1|M0) r18.0<1>:ud r4.4<0;1,0>:ud 512:ud {AccWrEn,A@1}
(W)     mov (1|M0) r120.0<1>:ud acc0.0<0;1,0>:ud {A@1}
(W)     add (1|M0) r18.1<1>:ud r4.5<0;1,0>:ud r120.0<0;1,0>:ud {A@1}
(W)     addc (1|M0) r19.0<1>:ud r4.4<0;1,0>:ud 768:ud {AccWrEn,A@1}
(W)     mov (1|M0) r120.0<1>:ud acc0.0<0;1,0>:ud {A@1}
(W)     add (1|M0) r19.1<1>:ud r4.5<0;1,0>:ud r120.0<0;1,0>:ud {A@1}
(W)     send.ugm (1|M0) r32 r16 null:0 0x0 0x0280F580 {A@1,$0}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r6.3<0;1,0>:ud 1:ud {A@1}
(W&f0.0) send.ugm (1|M0) r40 r17 null:0 0x0 0x0280F580 {A@1,$1}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r6.3<0;1,0>:ud 2:ud {A@1}
(W&f0.0) send.ugm (1|M0) r48 r18 null:0 0x0 0x0280F580 {A@1,$2}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r6.3<0;1,0>:ud 3:ud {A@1}
(W&f0.0) send.ugm (1|M0) r56 r19 null:0 0x0 0x0280F580 {A@1,$3}
(W)     mov (1|M0) r70.0<1>:ud 0x0:ud {A@1}
LRows:
// slot 0
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r70.0<0;1,0>:ud r6.3<0;1,0>:ud {A@1}
(W&~f0.0) jmpi LRowsDone
(W)     sync.nop null {$0.dst}
(W)     add (16|M0) r96.0<1>:f r96.0<1;1,0>:f r32.0<1;1,0>:f {A@1}
(W)     add (16|M0) r98.0<1>:f r98.0<1;1,0>:f r34.0<1;1,0>:f {A@1}
(W)     add (16|M0) r100.0<1>:f r100.0<1;1,0>:f r36.0<1;1,0>:f {A@1}
(W)     add (16|M0) r102.0<1>:f r102.0<1;1,0>:f r38.0<1;1,0>:f {A@1}
(W)     add (1|M0) r70.0<1>:ud r70.0<0;1,0>:ud 1:ud {A@1}
(W)     add (1|M0) r70.1<1>:ud r70.0<0;1,0>:ud 3:ud {A@1}
(W)     addc (1|M0) r16.0<1>:ud r16.0<0;1,0>:ud 1024:ud {AccWrEn,A@1}
(W)     mov (1|M0) r120.0<1>:ud acc0.0<0;1,0>:ud {A@1}
(W)     add (1|M0) r16.1<1>:ud r16.1<0;1,0>:ud r120.0<0;1,0>:ud {A@1}
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r70.1<0;1,0>:ud r6.3<0;1,0>:ud {A@1}
(W&f0.0) send.ugm (1|M0) r32 r16 null:0 0x0 0x0280F580 {A@1,$0}
// slot 1
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r70.0<0;1,0>:ud r6.3<0;1,0>:ud {A@1}
(W&~f0.0) jmpi LRowsDone
(W)     sync.nop null {$1.dst}
(W)     add (16|M0) r96.0<1>:f r96.0<1;1,0>:f r40.0<1;1,0>:f {A@1}
(W)     add (16|M0) r98.0<1>:f r98.0<1;1,0>:f r42.0<1;1,0>:f {A@1}
(W)     add (16|M0) r100.0<1>:f r100.0<1;1,0>:f r44.0<1;1,0>:f {A@1}
(W)     add (16|M0) r102.0<1>:f r102.0<1;1,0>:f r46.0<1;1,0>:f {A@1}
(W)     add (1|M0) r70.0<1>:ud r70.0<0;1,0>:ud 1:ud {A@1}
(W)     add (1|M0) r70.1<1>:ud r70.0<0;1,0>:ud 3:ud {A@1}
(W)     addc (1|M0) r17.0<1>:ud r17.0<0;1,0>:ud 1024:ud {AccWrEn,A@1}
(W)     mov (1|M0) r120.0<1>:ud acc0.0<0;1,0>:ud {A@1}
(W)     add (1|M0) r17.1<1>:ud r17.1<0;1,0>:ud r120.0<0;1,0>:ud {A@1}
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r70.1<0;1,0>:ud r6.3<0;1,0>:ud {A@1}
(W&f0.0) send.ugm (1|M0) r40 r17 null:0 0x0 0x0280F580 {A@1,$1}
// slot 2
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r70.0<0;1,0>:ud r6.3<0;1,0>:ud {A@1}
(W&~f0.0) jmpi LRowsDone
(W)     sync.nop null {$2.dst}
(W)     add (16|M0) r96.0<1>:f r96.0<1;1,0>:f r48.0<1;1,0>:f {A@1}
(W)     add (16|M0) r98.0<1>:f r98.0<1;1,0>:f r50.0<1;1,0>:f {A@1}
(W)     add (16|M0) r100.0<1>:f r100.0<1;1,0>:f r52.0<1;1,0>:f {A@1}
(W)     add (16|M0) r102.0<1>:f r102.0<1;1,0>:f r54.0<1;1,0>:f {A@1}
(W)     add (1|M0) r70.0<1>:ud r70.0<0;1,0>:ud 1:ud {A@1}
(W)     add (1|M0) r70.1<1>:ud r70.0<0;1,0>:ud 3:ud {A@1}
(W)     addc (1|M0) r18.0<1>:ud r18.0<0;1,0>:ud 1024:ud {AccWrEn,A@1}
(W)     mov (1|M0) r120.0<1>:ud acc0.0<0;1,0>:ud {A@1}
(W)     add (1|M0) r18.1<1>:ud r18.1<0;1,0>:ud r120.0<0;1,0>:ud {A@1}
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r70.1<0;1,0>:ud r6.3<0;1,0>:ud {A@1}
(W&f0.0) send.ugm (1|M0) r48 r18 null:0 0x0 0x0280F580 {A@1,$2}
// slot 3
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r70.0<0;1,0>:ud r6.3<0;1,0>:ud {A@1}
(W&~f0.0) jmpi LRowsDone
(W)     sync.nop null {$3.dst}
(W)     add (16|M0) r96.0<1>:f r96.0<1;1,0>:f r56.0<1;1,0>:f {A@1}
(W)     add (16|M0) r98.0<1>:f r98.0<1;1,0>:f r58.0<1;1,0>:f {A@1}
(W)     add (16|M0) r100.0<1>:f r100.0<1;1,0>:f r60.0<1;1,0>:f {A@1}
(W)     add (16|M0) r102.0<1>:f r102.0<1;1,0>:f r62.0<1;1,0>:f {A@1}
(W)     add (1|M0) r70.0<1>:ud r70.0<0;1,0>:ud 1:ud {A@1}
(W)     add (1|M0) r70.1<1>:ud r70.0<0;1,0>:ud 3:ud {A@1}
(W)     addc (1|M0) r19.0<1>:ud r19.0<0;1,0>:ud 1024:ud {AccWrEn,A@1}
(W)     mov (1|M0) r120.0<1>:ud acc0.0<0;1,0>:ud {A@1}
(W)     add (1|M0) r19.1<1>:ud r19.1<0;1,0>:ud r120.0<0;1,0>:ud {A@1}
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r70.1<0;1,0>:ud r6.3<0;1,0>:ud {A@1}
(W&f0.0) send.ugm (1|M0) r56 r19 null:0 0x0 0x0280F580 {A@1,$3}
(W)     jmpi LRows
LRowsDone:
// total = the bins added in order; cutoff = top_p * total on the first pass (shift 25), else state[5].
(W)     add (1|M0) r71.0<1>:f r96.0<0;1,0>:f 0.0:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r96.1<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r96.2<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r96.3<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r96.4<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r96.5<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r96.6<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r96.7<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r97.0<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r97.1<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r97.2<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r97.3<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r97.4<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r97.5<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r97.6<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r97.7<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r98.0<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r98.1<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r98.2<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r98.3<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r98.4<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r98.5<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r98.6<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r98.7<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r99.0<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r99.1<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r99.2<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r99.3<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r99.4<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r99.5<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r99.6<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r99.7<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r100.0<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r100.1<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r100.2<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r100.3<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r100.4<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r100.5<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r100.6<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r100.7<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r101.0<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r101.1<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r101.2<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r101.3<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r101.4<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r101.5<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r101.6<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r101.7<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r102.0<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r102.1<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r102.2<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r102.3<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r102.4<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r102.5<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r102.6<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r102.7<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r103.0<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r103.1<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r103.2<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r103.3<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r103.4<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r103.5<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r103.6<0;1,0>:f {A@1}
(W)     add (1|M0) r71.0<1>:f r71.0<0;1,0>:f r103.7<0;1,0>:f {A@1}
(W)     mul (1|M0) r71.1<1>:f r7.1<0;1,0>:f r71.0<0;1,0>:f {A@1}
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r8.2<0;1,0>:ud 25:ud {A@1}
(W&~f0.0) mov (1|M0) r71.1<1>:ud r8.4<0;1,0>:ud {A@1}
// r71: total, cutoff, below (before the last occupied bin), cumulative. r70: chosen, last, bin.
(W)     mov (1|M0) r71.2<1>:ud r8.3<0;1,0>:ud {A@1}
(W)     mov (1|M0) r71.3<1>:ud r8.3<0;1,0>:ud {A@1}
(W)     mov (1|M0) r70.1<1>:ud 0x0:ud {A@1}
(W)     mov (1|M0) r70.2<1>:ud 0x0:ud {A@1}
(W)     mov (1|M0) r70.3<1>:ud 0x0:ud {A@1}
(W)     mov (1|M0) a0.0<1>:uw 3072:uw {A@1}
LWalk:
(W)     mov (1|M0) r71.4<1>:f r[a0.0]<0;1,0>:f {A@1}
(W)     cmp (1|M0) (gt)f0.0 null<1>:f r71.4<0;1,0>:f 0.0:f {A@1}
(W&~f0.0) jmpi LWalkNext
(W)     mov (1|M0) r70.2<1>:ud r70.3<0;1,0>:ud {A@1}
(W)     mov (1|M0) r71.2<1>:f r71.3<0;1,0>:f {A@1}
(W)     add (1|M0) r71.3<1>:f r71.3<0;1,0>:f r71.4<0;1,0>:f {A@1}
(W)     cmp (1|M0) (ge)f0.0 null<1>:f r71.3<0;1,0>:f r71.1<0;1,0>:f {A@1}
(W&~f0.0) jmpi LWalkNext
(W)     mov (1|M0) r70.1<1>:ud r70.3<0;1,0>:ud {A@1}
(W)     jmpi LWalked
LWalkNext:
(W)     add (1|M0) a0.0<1>:uw a0.0<0;1,0>:uw 4:uw {A@1}
(W)     add (1|M0) r70.3<1>:ud r70.3<0;1,0>:ud 1:ud {A@1}
(W)     cmp (1|M0) (lt)f1.1 null<1>:ud r70.3<0;1,0>:ud 64:ud {A@1}
(W&f1.1) jmpi LWalk
// none reached the cutoff: the last occupied bin.
(W)     mov (1|M0) r70.1<1>:ud r70.2<0;1,0>:ud {A@1}
LWalked:
// state[2..5] = lo + (chosen << shift), the next shift, below, cutoff.
(W)     shl (1|M0) r72.0<1>:ud r70.1<0;1,0>:ud r8.2<0;1,0>:ud {A@1}
(W)     add (1|M0) r72.0<1>:ud r8.1<0;1,0>:ud r72.0<0;1,0>:ud {A@1}
(W)     mov (1|M0) r72.1<1>:ud 0x0:ud {A@1}
(W)     cmp (1|M0) (ge)f0.0 null<1>:ud r8.2<0;1,0>:ud 6:ud {A@1}
(W&f0.0) add (1|M0) r72.1<1>:ud r8.2<0;1,0>:ud 0xFFFFFFFA:ud {A@1}
(W)     mov (1|M0) r72.2<1>:ud r71.2<0;1,0>:ud {A@1}
(W)     mov (1|M0) r72.3<1>:ud r71.1<0;1,0>:ud {A@1}
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r6.0<0;1,0>:ud 0:ud {A@1}
(W)     addc (1|M0) r2.0<1>:ud r4.2<0;1,0>:ud 8:ud {AccWrEn,A@1}
(W)     mov (1|M0) r120.0<1>:ud acc0.0<0;1,0>:ud {A@1}
(W)     add (1|M0) r2.1<1>:ud r4.3<0;1,0>:ud r120.0<0;1,0>:ud {A@1}
(W&f0.0) send.ugm (1|M0) null r2 r72:1 0x0 0x0200B584 {A@1,$0}
(W)     jmpi LEnd
// ---- mode 4: the chunk that holds the draw. Threads 0 and 1 do the same; r32..r39 hold 32 chunks' {inside, ties}.
LChoose:
(W)     send.slm (1|M0) r2 r0 null:0 0x0 0x0210001F {$4}
(W)     mov (8|M0) r3.0<1>:ud 0x0:ud {A@1}
(W)     mov (2|M0) r3.10<1>:ub r0.11<0;1,0>:ub {A@1}
(W)     mov (8|M0) null<1>:ud r2.0<1;1,0>:ud {$4.dst}
(W)     send.gtwy (1|M0) null r3 null:0 0x0 0x02000004 {A@1,$5}
(W)     sync.bar null
(W)     cmp (1|M0) (ge)f0.0 null<1>:ud r6.0<0;1,0>:ud 2:ud {A@1}
(W&f0.0) jmpi LEnd
// walk 1: the ties of all chunks (r70.0). r70.1: chunk.
(W)     mov (1|M0) r70.0<1>:ud 0x0:ud {A@1}
(W)     mov (1|M0) r70.1<1>:ud 0x0:ud {A@1}
LTies:
(W)     and (1|M0) r70.2<1>:ud r70.1<0;1,0>:ud 31:ud {A@1}
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r70.2<0;1,0>:ud 0x0:ud {A@1}
(W&~f0.0) jmpi LTiesHave
(W)     shl (1|M0) r70.3<1>:ud r70.1<0;1,0>:ud 3:uw {A@1}
(W)     addc (1|M0) r2.0<1>:ud r4.4<0;1,0>:ud r70.3<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (1|M0) r120.0<1>:ud acc0.0<0;1,0>:ud {A@1}
(W)     add (1|M0) r2.1<1>:ud r4.5<0;1,0>:ud r120.0<0;1,0>:ud {A@1}
(W)     send.ugm (1|M0) r32 r2 null:0 0x0 0x0280F580 {A@1,$0}
(W)     sync.nop null {$0.dst}
LTiesHave:
(W)     shl (1|M0) r70.2<1>:ud r70.2<0;1,0>:ud 3:uw {A@1}
(W)     add (1|M0) a0.0<1>:uw r70.4<0;1,0>:uw 1024:uw {A@1}
(W)     add (1|M0) r70.0<1>:ud r70.0<0;1,0>:ud r[a0.0,4]<0;1,0>:ud {A@1}
(W)     add (1|M0) r70.1<1>:ud r70.1<0;1,0>:ud 1:ud {A@1}
(W)     cmp (1|M0) (lt)f1.1 null<1>:ud r70.1<0;1,0>:ud r6.3<0;1,0>:ud {A@1}
(W&f1.1) jmpi LTies
// r71: tie mass, quota, total, target, cumulative, before. tie_mass = ties ? exp(-state[2]) : 0;
// quota = tie_mass > 0 ? (uint)min(max(ceil((cutoff - below) / tie_mass), 1), ties) : 0.
(W)     mov (1|M0) r71.0<1>:f 0.0:f {A@1}
(W)     mov (1|M0) r71.1<1>:ud 0x0:ud {A@1}
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r70.0<0;1,0>:ud 0x0:ud {A@1}
(W&f0.0) jmpi LQuotaDone
(W)     mul (1|M0) r73.0<1>:f r8.1<0;1,0>:f -1.442695e+00:f {A@1}
(W)     sync.nop null {A@1}
(W)     math.exp (1|M0) r71.0<1>:f r73.0<0;1,0>:f {$8}
(W)     sync.nop null {$8.dst}
(W)     cmp (1|M0) (gt)f0.0 null<1>:f r71.0<0;1,0>:f 0.0:f {A@1}
(W&~f0.0) jmpi LQuotaDone
(W)     sync.nop null {A@1}
(W)     math.inv (1|M0) r73.1<1>:f r71.0<0;1,0>:f {$9}
(W)     add (1|M0) r73.2<1>:f r8.4<0;1,0>:f -r8.3<0;1,0>:f {A@1}
(W)     sync.nop null {$9.dst}
(W)     mul (1|M0) r73.3<1>:f r73.2<0;1,0>:f r73.1<0;1,0>:f {A@1}
(W)     rndu (1|M0) r73.4<1>:f r73.3<0;1,0>:f {A@1}
(W)     mov (1|M0) r73.5<1>:f r70.0<0;1,0>:ud {A@1}
(W)     sel (1|M0) (ge)f0.0 r73.6<1>:f r73.4<0;1,0>:f 1.0:f {A@1}
(W)     sel (1|M0) (lt)f0.0 r73.7<1>:f r73.6<0;1,0>:f r73.5<0;1,0>:f {A@1}
(W)     mov (1|M0) r71.1<1>:ud r73.7<0;1,0>:f {A@1}
LQuotaDone:
// walk 2: total = sum of fma(take, tie_mass, inside), take = the chunk's ties up to what remains of the quota.
(W)     mov (1|M0) r71.2<1>:f 0.0:f {A@1}
(W)     mov (1|M0) r70.0<1>:ud r71.1<0;1,0>:ud {A@1}
(W)     mov (1|M0) r70.1<1>:ud 0x0:ud {A@1}
LTotal:
(W)     and (1|M0) r70.2<1>:ud r70.1<0;1,0>:ud 31:ud {A@1}
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r70.2<0;1,0>:ud 0x0:ud {A@1}
(W&~f0.0) jmpi LTotalHave
(W)     shl (1|M0) r70.3<1>:ud r70.1<0;1,0>:ud 3:uw {A@1}
(W)     addc (1|M0) r2.0<1>:ud r4.4<0;1,0>:ud r70.3<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (1|M0) r120.0<1>:ud acc0.0<0;1,0>:ud {A@1}
(W)     add (1|M0) r2.1<1>:ud r4.5<0;1,0>:ud r120.0<0;1,0>:ud {A@1}
(W)     send.ugm (1|M0) r32 r2 null:0 0x0 0x0280F580 {A@1,$0}
(W)     sync.nop null {$0.dst}
LTotalHave:
(W)     shl (1|M0) r70.2<1>:ud r70.2<0;1,0>:ud 3:uw {A@1}
(W)     add (1|M0) a0.0<1>:uw r70.4<0;1,0>:uw 1024:uw {A@1}
(W)     sel (1|M0) (lt)f0.0 r73.0<1>:ud r[a0.0,4]<0;1,0>:ud r70.0<0;1,0>:ud {A@1}
(W)     mov (1|M0) r73.1<1>:f r73.0<0;1,0>:ud {A@1}
(W)     mov (1|M0) r73.2<1>:f r[a0.0]<0;1,0>:f {A@1}
(W)     mad (1|M0) r73.3<1>:f r73.2<0;0>:f r71.0<0;0>:f r73.1<0>:f {A@1}
(W)     add (1|M0) r71.2<1>:f r71.2<0;1,0>:f r73.3<0;1,0>:f {A@1}
(W)     add (1|M0) r70.0<1>:d r70.0<0;1,0>:d -r73.0<0;1,0>:d {A@1}
(W)     add (1|M0) r70.1<1>:ud r70.1<0;1,0>:ud 1:ud {A@1}
(W)     cmp (1|M0) (lt)f1.1 null<1>:ud r70.1<0;1,0>:ud r6.3<0;1,0>:ud {A@1}
(W&f1.1) jmpi LTotal
// walk 3: the first chunk whose running sum passes draw * total; r72: chosen, chosen quota, before.
(W)     mul (1|M0) r71.3<1>:f r7.2<0;1,0>:f r71.2<0;1,0>:f {A@1}
(W)     mov (1|M0) r71.4<1>:f 0.0:f {A@1}
(W)     mov (1|M0) r72.0<1>:ud 0x0:ud {A@1}
(W)     mov (1|M0) r72.1<1>:ud r71.1<0;1,0>:ud {A@1}
(W)     mov (1|M0) r72.2<1>:f 0.0:f {A@1}
(W)     mov (1|M0) r70.0<1>:ud r71.1<0;1,0>:ud {A@1}
(W)     mov (1|M0) r70.1<1>:ud 0x0:ud {A@1}
LChunks:
(W)     and (1|M0) r70.2<1>:ud r70.1<0;1,0>:ud 31:ud {A@1}
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r70.2<0;1,0>:ud 0x0:ud {A@1}
(W&~f0.0) jmpi LChunksHave
(W)     shl (1|M0) r70.3<1>:ud r70.1<0;1,0>:ud 3:uw {A@1}
(W)     addc (1|M0) r2.0<1>:ud r4.4<0;1,0>:ud r70.3<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (1|M0) r120.0<1>:ud acc0.0<0;1,0>:ud {A@1}
(W)     add (1|M0) r2.1<1>:ud r4.5<0;1,0>:ud r120.0<0;1,0>:ud {A@1}
(W)     send.ugm (1|M0) r32 r2 null:0 0x0 0x0280F580 {A@1,$0}
(W)     sync.nop null {$0.dst}
LChunksHave:
(W)     shl (1|M0) r70.2<1>:ud r70.2<0;1,0>:ud 3:uw {A@1}
(W)     add (1|M0) a0.0<1>:uw r70.4<0;1,0>:uw 1024:uw {A@1}
(W)     sel (1|M0) (lt)f0.0 r73.0<1>:ud r[a0.0,4]<0;1,0>:ud r70.0<0;1,0>:ud {A@1}
(W)     mov (1|M0) r73.1<1>:f r73.0<0;1,0>:ud {A@1}
(W)     mov (1|M0) r73.2<1>:f r[a0.0]<0;1,0>:f {A@1}
(W)     mad (1|M0) r73.3<1>:f r73.2<0;0>:f r71.0<0;0>:f r73.1<0>:f {A@1}
(W)     cmp (1|M0) (gt)f0.0 null<1>:f r73.3<0;1,0>:f 0.0:f {A@1}
(W&~f0.0) jmpi LChunkNext
(W)     mov (1|M0) r72.0<1>:ud r70.1<0;1,0>:ud {A@1}
(W)     mov (1|M0) r72.1<1>:ud r70.0<0;1,0>:ud {A@1}
(W)     mov (1|M0) r72.2<1>:f r71.4<0;1,0>:f {A@1}
(W)     add (1|M0) r73.4<1>:f r71.4<0;1,0>:f r73.3<0;1,0>:f {A@1}
(W)     cmp (1|M0) (lt)f0.0 null<1>:f r71.3<0;1,0>:f r73.4<0;1,0>:f {A@1}
(W&f0.0) jmpi LChosen
(W)     mov (1|M0) r71.4<1>:f r73.4<0;1,0>:f {A@1}
LChunkNext:
(W)     add (1|M0) r70.0<1>:d r70.0<0;1,0>:d -r73.0<0;1,0>:d {A@1}
(W)     add (1|M0) r70.1<1>:ud r70.1<0;1,0>:ud 1:ud {A@1}
(W)     cmp (1|M0) (lt)f1.1 null<1>:ud r70.1<0;1,0>:ud r6.3<0;1,0>:ud {A@1}
(W&f1.1) jmpi LChunks
LChosen:
// state[6..8] = chosen, its quota, target - before.
(W)     add (1|M0) r72.2<1>:f r71.3<0;1,0>:f -r72.2<0;1,0>:f {A@1}
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r6.0<0;1,0>:ud 0:ud {A@1}
(W)     addc (1|M0) r2.0<1>:ud r4.2<0;1,0>:ud 24:ud {AccWrEn,A@1}
(W)     mov (1|M0) r120.0<1>:ud acc0.0<0;1,0>:ud {A@1}
(W)     add (1|M0) r2.1<1>:ud r4.3<0;1,0>:ud r120.0<0;1,0>:ud {A@1}
(W&f0.0) send.ugm (1|M0) null r2 r72:1 0x0 0x0200A584 {A@1,$1}
(W)     jmpi LEnd
// ---- mode 1, fast scores. Each lane's 64 bins are in r64..r127 (bin b in r(64+b), one lane a channel); a rejected id
// adds into r63. Eight loads are under way, round k + 8 asked for as soon as round k is converted.
// r16..r20 temps, r30 = byte address of bin 0 for each lane, r32..r39 data, r40..r55 load addresses,
// r56 ids and r57:r58 addresses of the next round to load, r59 the loop.
LPipe:
(W)     mov (16|M0) r64.0<1>:f 0.0:f
(W)     mov (16|M0) r66.0<1>:f 0.0:f
(W)     mov (16|M0) r68.0<1>:f 0.0:f
(W)     mov (16|M0) r70.0<1>:f 0.0:f
(W)     mov (16|M0) r72.0<1>:f 0.0:f
(W)     mov (16|M0) r74.0<1>:f 0.0:f
(W)     mov (16|M0) r76.0<1>:f 0.0:f
(W)     mov (16|M0) r78.0<1>:f 0.0:f
(W)     mov (16|M0) r80.0<1>:f 0.0:f
(W)     mov (16|M0) r82.0<1>:f 0.0:f
(W)     mov (16|M0) r84.0<1>:f 0.0:f
(W)     mov (16|M0) r86.0<1>:f 0.0:f
(W)     mov (16|M0) r88.0<1>:f 0.0:f
(W)     mov (16|M0) r90.0<1>:f 0.0:f
(W)     mov (16|M0) r92.0<1>:f 0.0:f
(W)     mov (16|M0) r94.0<1>:f 0.0:f
(W)     mov (16|M0) r96.0<1>:f 0.0:f
(W)     mov (16|M0) r98.0<1>:f 0.0:f
(W)     mov (16|M0) r100.0<1>:f 0.0:f
(W)     mov (16|M0) r102.0<1>:f 0.0:f
(W)     mov (16|M0) r104.0<1>:f 0.0:f
(W)     mov (16|M0) r106.0<1>:f 0.0:f
(W)     mov (16|M0) r108.0<1>:f 0.0:f
(W)     mov (16|M0) r110.0<1>:f 0.0:f
(W)     mov (16|M0) r112.0<1>:f 0.0:f
(W)     mov (16|M0) r114.0<1>:f 0.0:f
(W)     mov (16|M0) r116.0<1>:f 0.0:f
(W)     mov (16|M0) r118.0<1>:f 0.0:f
(W)     mov (16|M0) r120.0<1>:f 0.0:f
(W)     mov (16|M0) r122.0<1>:f 0.0:f
(W)     mov (16|M0) r124.0<1>:f 0.0:f
(W)     mov (16|M0) r126.0<1>:f 0.0:f
(W)     shl (8|M0) r30.0<1>:ud r12.0<1;1,0>:ud 2:uw {A@1}
(W)     add (8|M0) r30.0<1>:ud r30.0<1;1,0>:ud 2048:ud {A@1}
(W)     add (8|M0) r56.0<1>:ud r12.0<1;1,0>:ud r14.0<0;1,0>:ud {A@1}
(W)     add (8|M0) r56.0<1>:ud r56.0<1;1,0>:ud r14.2<0;1,0>:ud {A@1}
(W)     shl (8|M0) r60.0<1>:ud r56.0<1;1,0>:ud 2:uw {A@1}
(W)     shr (8|M0) r61.0<1>:ud r56.0<1;1,0>:ud 30:uw {A@1}
(W)     addc (8|M0) r57.0<1>:ud r60.0<1;1,0>:ud r4.0<0;1,0>:ud {AccWrEn,A@1}
(W)     add (8|M0) r58.0<1>:ud r61.0<1;1,0>:ud r4.1<0;1,0>:ud {A@1}
(W)     add (8|M0) r58.0<1>:ud r58.0<1;1,0>:ud acc0.0<1;1,0>:ud {A@1}
(W)     mov (16|M0) r32.0<1>:ud 0x7F800000:ud
(W)     mov (16|M0) r34.0<1>:ud 0x7F800000:ud
(W)     mov (16|M0) r36.0<1>:ud 0x7F800000:ud
(W)     mov (16|M0) r38.0<1>:ud 0x7F800000:ud
(W)     mov (8|M0) r40.0<2>:ud r57.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r40.1<2>:ud r58.0<1;1,0>:ud {A@1}
(W)     cmp (8|M0) (lt)f0.1 null<1>:ud r56.0<1;1,0>:ud r14.1<0;1,0>:ud {A@1}
(W&f0.1) send.ugm (8|M0) r32 r40 null:0 0x0 0x04100580 {A@1,$0}
(W)     addc (8|M0) r57.0<1>:ud r57.0<1;1,0>:ud 512:ud {AccWrEn,A@1}
(W)     add (8|M0) r58.0<1>:ud r58.0<1;1,0>:ud acc0.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r56.0<1>:ud r56.0<1;1,0>:ud 128:ud {A@1}
(W)     mov (8|M0) r42.0<2>:ud r57.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r42.1<2>:ud r58.0<1;1,0>:ud {A@1}
(W)     cmp (8|M0) (lt)f0.1 null<1>:ud r56.0<1;1,0>:ud r14.1<0;1,0>:ud {A@1}
(W&f0.1) send.ugm (8|M0) r33 r42 null:0 0x0 0x04100580 {A@1,$1}
(W)     addc (8|M0) r57.0<1>:ud r57.0<1;1,0>:ud 512:ud {AccWrEn,A@1}
(W)     add (8|M0) r58.0<1>:ud r58.0<1;1,0>:ud acc0.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r56.0<1>:ud r56.0<1;1,0>:ud 128:ud {A@1}
(W)     mov (8|M0) r44.0<2>:ud r57.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r44.1<2>:ud r58.0<1;1,0>:ud {A@1}
(W)     cmp (8|M0) (lt)f0.1 null<1>:ud r56.0<1;1,0>:ud r14.1<0;1,0>:ud {A@1}
(W&f0.1) send.ugm (8|M0) r34 r44 null:0 0x0 0x04100580 {A@1,$2}
(W)     addc (8|M0) r57.0<1>:ud r57.0<1;1,0>:ud 512:ud {AccWrEn,A@1}
(W)     add (8|M0) r58.0<1>:ud r58.0<1;1,0>:ud acc0.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r56.0<1>:ud r56.0<1;1,0>:ud 128:ud {A@1}
(W)     mov (8|M0) r46.0<2>:ud r57.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r46.1<2>:ud r58.0<1;1,0>:ud {A@1}
(W)     cmp (8|M0) (lt)f0.1 null<1>:ud r56.0<1;1,0>:ud r14.1<0;1,0>:ud {A@1}
(W&f0.1) send.ugm (8|M0) r35 r46 null:0 0x0 0x04100580 {A@1,$3}
(W)     addc (8|M0) r57.0<1>:ud r57.0<1;1,0>:ud 512:ud {AccWrEn,A@1}
(W)     add (8|M0) r58.0<1>:ud r58.0<1;1,0>:ud acc0.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r56.0<1>:ud r56.0<1;1,0>:ud 128:ud {A@1}
(W)     mov (8|M0) r48.0<2>:ud r57.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r48.1<2>:ud r58.0<1;1,0>:ud {A@1}
(W)     cmp (8|M0) (lt)f0.1 null<1>:ud r56.0<1;1,0>:ud r14.1<0;1,0>:ud {A@1}
(W&f0.1) send.ugm (8|M0) r36 r48 null:0 0x0 0x04100580 {A@1,$4}
(W)     addc (8|M0) r57.0<1>:ud r57.0<1;1,0>:ud 512:ud {AccWrEn,A@1}
(W)     add (8|M0) r58.0<1>:ud r58.0<1;1,0>:ud acc0.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r56.0<1>:ud r56.0<1;1,0>:ud 128:ud {A@1}
(W)     mov (8|M0) r50.0<2>:ud r57.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r50.1<2>:ud r58.0<1;1,0>:ud {A@1}
(W)     cmp (8|M0) (lt)f0.1 null<1>:ud r56.0<1;1,0>:ud r14.1<0;1,0>:ud {A@1}
(W&f0.1) send.ugm (8|M0) r37 r50 null:0 0x0 0x04100580 {A@1,$5}
(W)     addc (8|M0) r57.0<1>:ud r57.0<1;1,0>:ud 512:ud {AccWrEn,A@1}
(W)     add (8|M0) r58.0<1>:ud r58.0<1;1,0>:ud acc0.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r56.0<1>:ud r56.0<1;1,0>:ud 128:ud {A@1}
(W)     mov (8|M0) r52.0<2>:ud r57.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r52.1<2>:ud r58.0<1;1,0>:ud {A@1}
(W)     cmp (8|M0) (lt)f0.1 null<1>:ud r56.0<1;1,0>:ud r14.1<0;1,0>:ud {A@1}
(W&f0.1) send.ugm (8|M0) r38 r52 null:0 0x0 0x04100580 {A@1,$6}
(W)     addc (8|M0) r57.0<1>:ud r57.0<1;1,0>:ud 512:ud {AccWrEn,A@1}
(W)     add (8|M0) r58.0<1>:ud r58.0<1;1,0>:ud acc0.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r56.0<1>:ud r56.0<1;1,0>:ud 128:ud {A@1}
(W)     mov (8|M0) r54.0<2>:ud r57.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r54.1<2>:ud r58.0<1;1,0>:ud {A@1}
(W)     cmp (8|M0) (lt)f0.1 null<1>:ud r56.0<1;1,0>:ud r14.1<0;1,0>:ud {A@1}
(W&f0.1) send.ugm (8|M0) r39 r54 null:0 0x0 0x04100580 {A@1,$7}
(W)     addc (8|M0) r57.0<1>:ud r57.0<1;1,0>:ud 512:ud {AccWrEn,A@1}
(W)     add (8|M0) r58.0<1>:ud r58.0<1;1,0>:ud acc0.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r56.0<1>:ud r56.0<1;1,0>:ud 128:ud {A@1}
(W)     mov (1|M0) r59.0<1>:ud 0x0:ud {A@1}
LPipeLoop:
// round 0
(W)     sync.nop null {$0.dst}
        add (8|M0) r16.0<1>:f r9.0<0;1,0>:f -r32.0<1;1,0>:f {A@1}
        mov (8|M0) r32.0<1>:ud 0x7F800000:ud {A@1}
        mul (8|M0) r17.0<1>:f r16.0<1;1,0>:f r9.1<0;1,0>:f {A@1}
        cmp (8|M0) (lt)f0.0 null<1>:f (abs)r16.0<1;1,0>:f r9.2<0;1,0>:f {A@1}
(f0.0)  sel (8|M0) r17.0<1>:ud r17.0<1;1,0>:ud 0x7F800000:ud {A@1}
(W)     mov (8|M0) r40.0<2>:ud r57.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r40.1<2>:ud r58.0<1;1,0>:ud {A@1}
(W)     cmp (8|M0) (lt)f0.1 null<1>:ud r56.0<1;1,0>:ud r14.1<0;1,0>:ud {A@1}
(W&f0.1) send.ugm (8|M0) r32 r40 null:0 0x0 0x04100580 {A@1,$0}
(W)     addc (8|M0) r57.0<1>:ud r57.0<1;1,0>:ud 512:ud {AccWrEn,A@1}
(W)     add (8|M0) r58.0<1>:ud r58.0<1;1,0>:ud acc0.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r56.0<1>:ud r56.0<1;1,0>:ud 128:ud {A@1}
        add (8|M0) r18.0<1>:d r17.0<1;1,0>:d r9.6<0;1,0>:d {A@1}
        cmp (8|M0) (lt)f0.0 null<1>:ud r17.0<1;1,0>:ud 0x7F800000:ud {A@1}
        shr (8|M0) r18.0<1>:ud r18.0<1;1,0>:ud r8.2<0;1,0>:ud {A@1}
(f0.0)  cmp (8|M0) (ge)f0.0 null<1>:ud r17.0<1;1,0>:ud r8.1<0;1,0>:ud {A@1}
(f0.0)  cmp (8|M0) (lt)f0.0 null<1>:ud r18.0<1;1,0>:ud 64:ud {A@1}
(f0.0)  sel (8|M0) r18.0<1>:d r18.0<1;1,0>:d -1:d {A@1}
        shl (8|M0) r18.0<1>:d r18.0<1;1,0>:d 5:uw {A@1}
        add (8|M0) r18.0<1>:d r18.0<1;1,0>:d r30.0<1;1,0>:d {A@1}
        mul (8|M0) r19.0<1>:f r17.0<1;1,0>:f -1.442695e+00:f {A@1}
        sync.nop null {A@1}
        math.exp (8|M0) r19.0<1>:f r19.0<1;1,0>:f {$8}
(W)     mov (8|M0) a0.0<1>:uw r18.0<2;1,0>:uw {A@1}
        sync.nop null {$8.dst}
        mov (8|M0) r20.0<1>:ud r[a0.0]<1,0>:ud {A@1}
        add (8|M0) r20.0<1>:f r20.0<1;1,0>:f r19.0<1;1,0>:f {A@1}
(W)     mov (1|M0) r[a0.0]<1>:ud r20.0<0;1,0>:ud {A@1}
(W)     mov (1|M0) r[a0.1]<1>:ud r20.1<0;1,0>:ud
(W)     mov (1|M0) r[a0.2]<1>:ud r20.2<0;1,0>:ud
(W)     mov (1|M0) r[a0.3]<1>:ud r20.3<0;1,0>:ud
(W)     mov (1|M0) r[a0.4]<1>:ud r20.4<0;1,0>:ud
(W)     mov (1|M0) r[a0.5]<1>:ud r20.5<0;1,0>:ud
(W)     mov (1|M0) r[a0.6]<1>:ud r20.6<0;1,0>:ud
(W)     mov (1|M0) r[a0.7]<1>:ud r20.7<0;1,0>:ud
// round 1
(W)     sync.nop null {$1.dst}
        add (8|M0) r16.0<1>:f r9.0<0;1,0>:f -r33.0<1;1,0>:f {A@1}
        mov (8|M0) r33.0<1>:ud 0x7F800000:ud {A@1}
        mul (8|M0) r17.0<1>:f r16.0<1;1,0>:f r9.1<0;1,0>:f {A@1}
        cmp (8|M0) (lt)f0.0 null<1>:f (abs)r16.0<1;1,0>:f r9.2<0;1,0>:f {A@1}
(f0.0)  sel (8|M0) r17.0<1>:ud r17.0<1;1,0>:ud 0x7F800000:ud {A@1}
(W)     mov (8|M0) r42.0<2>:ud r57.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r42.1<2>:ud r58.0<1;1,0>:ud {A@1}
(W)     cmp (8|M0) (lt)f0.1 null<1>:ud r56.0<1;1,0>:ud r14.1<0;1,0>:ud {A@1}
(W&f0.1) send.ugm (8|M0) r33 r42 null:0 0x0 0x04100580 {A@1,$1}
(W)     addc (8|M0) r57.0<1>:ud r57.0<1;1,0>:ud 512:ud {AccWrEn,A@1}
(W)     add (8|M0) r58.0<1>:ud r58.0<1;1,0>:ud acc0.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r56.0<1>:ud r56.0<1;1,0>:ud 128:ud {A@1}
        add (8|M0) r18.0<1>:d r17.0<1;1,0>:d r9.6<0;1,0>:d {A@1}
        cmp (8|M0) (lt)f0.0 null<1>:ud r17.0<1;1,0>:ud 0x7F800000:ud {A@1}
        shr (8|M0) r18.0<1>:ud r18.0<1;1,0>:ud r8.2<0;1,0>:ud {A@1}
(f0.0)  cmp (8|M0) (ge)f0.0 null<1>:ud r17.0<1;1,0>:ud r8.1<0;1,0>:ud {A@1}
(f0.0)  cmp (8|M0) (lt)f0.0 null<1>:ud r18.0<1;1,0>:ud 64:ud {A@1}
(f0.0)  sel (8|M0) r18.0<1>:d r18.0<1;1,0>:d -1:d {A@1}
        shl (8|M0) r18.0<1>:d r18.0<1;1,0>:d 5:uw {A@1}
        add (8|M0) r18.0<1>:d r18.0<1;1,0>:d r30.0<1;1,0>:d {A@1}
        mul (8|M0) r19.0<1>:f r17.0<1;1,0>:f -1.442695e+00:f {A@1}
        sync.nop null {A@1}
        math.exp (8|M0) r19.0<1>:f r19.0<1;1,0>:f {$9}
(W)     mov (8|M0) a0.0<1>:uw r18.0<2;1,0>:uw {A@1}
        sync.nop null {$9.dst}
        mov (8|M0) r20.0<1>:ud r[a0.0]<1,0>:ud {A@1}
        add (8|M0) r20.0<1>:f r20.0<1;1,0>:f r19.0<1;1,0>:f {A@1}
(W)     mov (1|M0) r[a0.0]<1>:ud r20.0<0;1,0>:ud {A@1}
(W)     mov (1|M0) r[a0.1]<1>:ud r20.1<0;1,0>:ud
(W)     mov (1|M0) r[a0.2]<1>:ud r20.2<0;1,0>:ud
(W)     mov (1|M0) r[a0.3]<1>:ud r20.3<0;1,0>:ud
(W)     mov (1|M0) r[a0.4]<1>:ud r20.4<0;1,0>:ud
(W)     mov (1|M0) r[a0.5]<1>:ud r20.5<0;1,0>:ud
(W)     mov (1|M0) r[a0.6]<1>:ud r20.6<0;1,0>:ud
(W)     mov (1|M0) r[a0.7]<1>:ud r20.7<0;1,0>:ud
// round 2
(W)     sync.nop null {$2.dst}
        add (8|M0) r16.0<1>:f r9.0<0;1,0>:f -r34.0<1;1,0>:f {A@1}
        mov (8|M0) r34.0<1>:ud 0x7F800000:ud {A@1}
        mul (8|M0) r17.0<1>:f r16.0<1;1,0>:f r9.1<0;1,0>:f {A@1}
        cmp (8|M0) (lt)f0.0 null<1>:f (abs)r16.0<1;1,0>:f r9.2<0;1,0>:f {A@1}
(f0.0)  sel (8|M0) r17.0<1>:ud r17.0<1;1,0>:ud 0x7F800000:ud {A@1}
(W)     mov (8|M0) r44.0<2>:ud r57.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r44.1<2>:ud r58.0<1;1,0>:ud {A@1}
(W)     cmp (8|M0) (lt)f0.1 null<1>:ud r56.0<1;1,0>:ud r14.1<0;1,0>:ud {A@1}
(W&f0.1) send.ugm (8|M0) r34 r44 null:0 0x0 0x04100580 {A@1,$2}
(W)     addc (8|M0) r57.0<1>:ud r57.0<1;1,0>:ud 512:ud {AccWrEn,A@1}
(W)     add (8|M0) r58.0<1>:ud r58.0<1;1,0>:ud acc0.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r56.0<1>:ud r56.0<1;1,0>:ud 128:ud {A@1}
        add (8|M0) r18.0<1>:d r17.0<1;1,0>:d r9.6<0;1,0>:d {A@1}
        cmp (8|M0) (lt)f0.0 null<1>:ud r17.0<1;1,0>:ud 0x7F800000:ud {A@1}
        shr (8|M0) r18.0<1>:ud r18.0<1;1,0>:ud r8.2<0;1,0>:ud {A@1}
(f0.0)  cmp (8|M0) (ge)f0.0 null<1>:ud r17.0<1;1,0>:ud r8.1<0;1,0>:ud {A@1}
(f0.0)  cmp (8|M0) (lt)f0.0 null<1>:ud r18.0<1;1,0>:ud 64:ud {A@1}
(f0.0)  sel (8|M0) r18.0<1>:d r18.0<1;1,0>:d -1:d {A@1}
        shl (8|M0) r18.0<1>:d r18.0<1;1,0>:d 5:uw {A@1}
        add (8|M0) r18.0<1>:d r18.0<1;1,0>:d r30.0<1;1,0>:d {A@1}
        mul (8|M0) r19.0<1>:f r17.0<1;1,0>:f -1.442695e+00:f {A@1}
        sync.nop null {A@1}
        math.exp (8|M0) r19.0<1>:f r19.0<1;1,0>:f {$8}
(W)     mov (8|M0) a0.0<1>:uw r18.0<2;1,0>:uw {A@1}
        sync.nop null {$8.dst}
        mov (8|M0) r20.0<1>:ud r[a0.0]<1,0>:ud {A@1}
        add (8|M0) r20.0<1>:f r20.0<1;1,0>:f r19.0<1;1,0>:f {A@1}
(W)     mov (1|M0) r[a0.0]<1>:ud r20.0<0;1,0>:ud {A@1}
(W)     mov (1|M0) r[a0.1]<1>:ud r20.1<0;1,0>:ud
(W)     mov (1|M0) r[a0.2]<1>:ud r20.2<0;1,0>:ud
(W)     mov (1|M0) r[a0.3]<1>:ud r20.3<0;1,0>:ud
(W)     mov (1|M0) r[a0.4]<1>:ud r20.4<0;1,0>:ud
(W)     mov (1|M0) r[a0.5]<1>:ud r20.5<0;1,0>:ud
(W)     mov (1|M0) r[a0.6]<1>:ud r20.6<0;1,0>:ud
(W)     mov (1|M0) r[a0.7]<1>:ud r20.7<0;1,0>:ud
// round 3
(W)     sync.nop null {$3.dst}
        add (8|M0) r16.0<1>:f r9.0<0;1,0>:f -r35.0<1;1,0>:f {A@1}
        mov (8|M0) r35.0<1>:ud 0x7F800000:ud {A@1}
        mul (8|M0) r17.0<1>:f r16.0<1;1,0>:f r9.1<0;1,0>:f {A@1}
        cmp (8|M0) (lt)f0.0 null<1>:f (abs)r16.0<1;1,0>:f r9.2<0;1,0>:f {A@1}
(f0.0)  sel (8|M0) r17.0<1>:ud r17.0<1;1,0>:ud 0x7F800000:ud {A@1}
(W)     mov (8|M0) r46.0<2>:ud r57.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r46.1<2>:ud r58.0<1;1,0>:ud {A@1}
(W)     cmp (8|M0) (lt)f0.1 null<1>:ud r56.0<1;1,0>:ud r14.1<0;1,0>:ud {A@1}
(W&f0.1) send.ugm (8|M0) r35 r46 null:0 0x0 0x04100580 {A@1,$3}
(W)     addc (8|M0) r57.0<1>:ud r57.0<1;1,0>:ud 512:ud {AccWrEn,A@1}
(W)     add (8|M0) r58.0<1>:ud r58.0<1;1,0>:ud acc0.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r56.0<1>:ud r56.0<1;1,0>:ud 128:ud {A@1}
        add (8|M0) r18.0<1>:d r17.0<1;1,0>:d r9.6<0;1,0>:d {A@1}
        cmp (8|M0) (lt)f0.0 null<1>:ud r17.0<1;1,0>:ud 0x7F800000:ud {A@1}
        shr (8|M0) r18.0<1>:ud r18.0<1;1,0>:ud r8.2<0;1,0>:ud {A@1}
(f0.0)  cmp (8|M0) (ge)f0.0 null<1>:ud r17.0<1;1,0>:ud r8.1<0;1,0>:ud {A@1}
(f0.0)  cmp (8|M0) (lt)f0.0 null<1>:ud r18.0<1;1,0>:ud 64:ud {A@1}
(f0.0)  sel (8|M0) r18.0<1>:d r18.0<1;1,0>:d -1:d {A@1}
        shl (8|M0) r18.0<1>:d r18.0<1;1,0>:d 5:uw {A@1}
        add (8|M0) r18.0<1>:d r18.0<1;1,0>:d r30.0<1;1,0>:d {A@1}
        mul (8|M0) r19.0<1>:f r17.0<1;1,0>:f -1.442695e+00:f {A@1}
        sync.nop null {A@1}
        math.exp (8|M0) r19.0<1>:f r19.0<1;1,0>:f {$9}
(W)     mov (8|M0) a0.0<1>:uw r18.0<2;1,0>:uw {A@1}
        sync.nop null {$9.dst}
        mov (8|M0) r20.0<1>:ud r[a0.0]<1,0>:ud {A@1}
        add (8|M0) r20.0<1>:f r20.0<1;1,0>:f r19.0<1;1,0>:f {A@1}
(W)     mov (1|M0) r[a0.0]<1>:ud r20.0<0;1,0>:ud {A@1}
(W)     mov (1|M0) r[a0.1]<1>:ud r20.1<0;1,0>:ud
(W)     mov (1|M0) r[a0.2]<1>:ud r20.2<0;1,0>:ud
(W)     mov (1|M0) r[a0.3]<1>:ud r20.3<0;1,0>:ud
(W)     mov (1|M0) r[a0.4]<1>:ud r20.4<0;1,0>:ud
(W)     mov (1|M0) r[a0.5]<1>:ud r20.5<0;1,0>:ud
(W)     mov (1|M0) r[a0.6]<1>:ud r20.6<0;1,0>:ud
(W)     mov (1|M0) r[a0.7]<1>:ud r20.7<0;1,0>:ud
// round 4
(W)     sync.nop null {$4.dst}
        add (8|M0) r16.0<1>:f r9.0<0;1,0>:f -r36.0<1;1,0>:f {A@1}
        mov (8|M0) r36.0<1>:ud 0x7F800000:ud {A@1}
        mul (8|M0) r17.0<1>:f r16.0<1;1,0>:f r9.1<0;1,0>:f {A@1}
        cmp (8|M0) (lt)f0.0 null<1>:f (abs)r16.0<1;1,0>:f r9.2<0;1,0>:f {A@1}
(f0.0)  sel (8|M0) r17.0<1>:ud r17.0<1;1,0>:ud 0x7F800000:ud {A@1}
(W)     mov (8|M0) r48.0<2>:ud r57.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r48.1<2>:ud r58.0<1;1,0>:ud {A@1}
(W)     cmp (8|M0) (lt)f0.1 null<1>:ud r56.0<1;1,0>:ud r14.1<0;1,0>:ud {A@1}
(W&f0.1) send.ugm (8|M0) r36 r48 null:0 0x0 0x04100580 {A@1,$4}
(W)     addc (8|M0) r57.0<1>:ud r57.0<1;1,0>:ud 512:ud {AccWrEn,A@1}
(W)     add (8|M0) r58.0<1>:ud r58.0<1;1,0>:ud acc0.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r56.0<1>:ud r56.0<1;1,0>:ud 128:ud {A@1}
        add (8|M0) r18.0<1>:d r17.0<1;1,0>:d r9.6<0;1,0>:d {A@1}
        cmp (8|M0) (lt)f0.0 null<1>:ud r17.0<1;1,0>:ud 0x7F800000:ud {A@1}
        shr (8|M0) r18.0<1>:ud r18.0<1;1,0>:ud r8.2<0;1,0>:ud {A@1}
(f0.0)  cmp (8|M0) (ge)f0.0 null<1>:ud r17.0<1;1,0>:ud r8.1<0;1,0>:ud {A@1}
(f0.0)  cmp (8|M0) (lt)f0.0 null<1>:ud r18.0<1;1,0>:ud 64:ud {A@1}
(f0.0)  sel (8|M0) r18.0<1>:d r18.0<1;1,0>:d -1:d {A@1}
        shl (8|M0) r18.0<1>:d r18.0<1;1,0>:d 5:uw {A@1}
        add (8|M0) r18.0<1>:d r18.0<1;1,0>:d r30.0<1;1,0>:d {A@1}
        mul (8|M0) r19.0<1>:f r17.0<1;1,0>:f -1.442695e+00:f {A@1}
        sync.nop null {A@1}
        math.exp (8|M0) r19.0<1>:f r19.0<1;1,0>:f {$8}
(W)     mov (8|M0) a0.0<1>:uw r18.0<2;1,0>:uw {A@1}
        sync.nop null {$8.dst}
        mov (8|M0) r20.0<1>:ud r[a0.0]<1,0>:ud {A@1}
        add (8|M0) r20.0<1>:f r20.0<1;1,0>:f r19.0<1;1,0>:f {A@1}
(W)     mov (1|M0) r[a0.0]<1>:ud r20.0<0;1,0>:ud {A@1}
(W)     mov (1|M0) r[a0.1]<1>:ud r20.1<0;1,0>:ud
(W)     mov (1|M0) r[a0.2]<1>:ud r20.2<0;1,0>:ud
(W)     mov (1|M0) r[a0.3]<1>:ud r20.3<0;1,0>:ud
(W)     mov (1|M0) r[a0.4]<1>:ud r20.4<0;1,0>:ud
(W)     mov (1|M0) r[a0.5]<1>:ud r20.5<0;1,0>:ud
(W)     mov (1|M0) r[a0.6]<1>:ud r20.6<0;1,0>:ud
(W)     mov (1|M0) r[a0.7]<1>:ud r20.7<0;1,0>:ud
// round 5
(W)     sync.nop null {$5.dst}
        add (8|M0) r16.0<1>:f r9.0<0;1,0>:f -r37.0<1;1,0>:f {A@1}
        mov (8|M0) r37.0<1>:ud 0x7F800000:ud {A@1}
        mul (8|M0) r17.0<1>:f r16.0<1;1,0>:f r9.1<0;1,0>:f {A@1}
        cmp (8|M0) (lt)f0.0 null<1>:f (abs)r16.0<1;1,0>:f r9.2<0;1,0>:f {A@1}
(f0.0)  sel (8|M0) r17.0<1>:ud r17.0<1;1,0>:ud 0x7F800000:ud {A@1}
(W)     mov (8|M0) r50.0<2>:ud r57.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r50.1<2>:ud r58.0<1;1,0>:ud {A@1}
(W)     cmp (8|M0) (lt)f0.1 null<1>:ud r56.0<1;1,0>:ud r14.1<0;1,0>:ud {A@1}
(W&f0.1) send.ugm (8|M0) r37 r50 null:0 0x0 0x04100580 {A@1,$5}
(W)     addc (8|M0) r57.0<1>:ud r57.0<1;1,0>:ud 512:ud {AccWrEn,A@1}
(W)     add (8|M0) r58.0<1>:ud r58.0<1;1,0>:ud acc0.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r56.0<1>:ud r56.0<1;1,0>:ud 128:ud {A@1}
        add (8|M0) r18.0<1>:d r17.0<1;1,0>:d r9.6<0;1,0>:d {A@1}
        cmp (8|M0) (lt)f0.0 null<1>:ud r17.0<1;1,0>:ud 0x7F800000:ud {A@1}
        shr (8|M0) r18.0<1>:ud r18.0<1;1,0>:ud r8.2<0;1,0>:ud {A@1}
(f0.0)  cmp (8|M0) (ge)f0.0 null<1>:ud r17.0<1;1,0>:ud r8.1<0;1,0>:ud {A@1}
(f0.0)  cmp (8|M0) (lt)f0.0 null<1>:ud r18.0<1;1,0>:ud 64:ud {A@1}
(f0.0)  sel (8|M0) r18.0<1>:d r18.0<1;1,0>:d -1:d {A@1}
        shl (8|M0) r18.0<1>:d r18.0<1;1,0>:d 5:uw {A@1}
        add (8|M0) r18.0<1>:d r18.0<1;1,0>:d r30.0<1;1,0>:d {A@1}
        mul (8|M0) r19.0<1>:f r17.0<1;1,0>:f -1.442695e+00:f {A@1}
        sync.nop null {A@1}
        math.exp (8|M0) r19.0<1>:f r19.0<1;1,0>:f {$9}
(W)     mov (8|M0) a0.0<1>:uw r18.0<2;1,0>:uw {A@1}
        sync.nop null {$9.dst}
        mov (8|M0) r20.0<1>:ud r[a0.0]<1,0>:ud {A@1}
        add (8|M0) r20.0<1>:f r20.0<1;1,0>:f r19.0<1;1,0>:f {A@1}
(W)     mov (1|M0) r[a0.0]<1>:ud r20.0<0;1,0>:ud {A@1}
(W)     mov (1|M0) r[a0.1]<1>:ud r20.1<0;1,0>:ud
(W)     mov (1|M0) r[a0.2]<1>:ud r20.2<0;1,0>:ud
(W)     mov (1|M0) r[a0.3]<1>:ud r20.3<0;1,0>:ud
(W)     mov (1|M0) r[a0.4]<1>:ud r20.4<0;1,0>:ud
(W)     mov (1|M0) r[a0.5]<1>:ud r20.5<0;1,0>:ud
(W)     mov (1|M0) r[a0.6]<1>:ud r20.6<0;1,0>:ud
(W)     mov (1|M0) r[a0.7]<1>:ud r20.7<0;1,0>:ud
// round 6
(W)     sync.nop null {$6.dst}
        add (8|M0) r16.0<1>:f r9.0<0;1,0>:f -r38.0<1;1,0>:f {A@1}
        mov (8|M0) r38.0<1>:ud 0x7F800000:ud {A@1}
        mul (8|M0) r17.0<1>:f r16.0<1;1,0>:f r9.1<0;1,0>:f {A@1}
        cmp (8|M0) (lt)f0.0 null<1>:f (abs)r16.0<1;1,0>:f r9.2<0;1,0>:f {A@1}
(f0.0)  sel (8|M0) r17.0<1>:ud r17.0<1;1,0>:ud 0x7F800000:ud {A@1}
(W)     mov (8|M0) r52.0<2>:ud r57.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r52.1<2>:ud r58.0<1;1,0>:ud {A@1}
(W)     cmp (8|M0) (lt)f0.1 null<1>:ud r56.0<1;1,0>:ud r14.1<0;1,0>:ud {A@1}
(W&f0.1) send.ugm (8|M0) r38 r52 null:0 0x0 0x04100580 {A@1,$6}
(W)     addc (8|M0) r57.0<1>:ud r57.0<1;1,0>:ud 512:ud {AccWrEn,A@1}
(W)     add (8|M0) r58.0<1>:ud r58.0<1;1,0>:ud acc0.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r56.0<1>:ud r56.0<1;1,0>:ud 128:ud {A@1}
        add (8|M0) r18.0<1>:d r17.0<1;1,0>:d r9.6<0;1,0>:d {A@1}
        cmp (8|M0) (lt)f0.0 null<1>:ud r17.0<1;1,0>:ud 0x7F800000:ud {A@1}
        shr (8|M0) r18.0<1>:ud r18.0<1;1,0>:ud r8.2<0;1,0>:ud {A@1}
(f0.0)  cmp (8|M0) (ge)f0.0 null<1>:ud r17.0<1;1,0>:ud r8.1<0;1,0>:ud {A@1}
(f0.0)  cmp (8|M0) (lt)f0.0 null<1>:ud r18.0<1;1,0>:ud 64:ud {A@1}
(f0.0)  sel (8|M0) r18.0<1>:d r18.0<1;1,0>:d -1:d {A@1}
        shl (8|M0) r18.0<1>:d r18.0<1;1,0>:d 5:uw {A@1}
        add (8|M0) r18.0<1>:d r18.0<1;1,0>:d r30.0<1;1,0>:d {A@1}
        mul (8|M0) r19.0<1>:f r17.0<1;1,0>:f -1.442695e+00:f {A@1}
        sync.nop null {A@1}
        math.exp (8|M0) r19.0<1>:f r19.0<1;1,0>:f {$8}
(W)     mov (8|M0) a0.0<1>:uw r18.0<2;1,0>:uw {A@1}
        sync.nop null {$8.dst}
        mov (8|M0) r20.0<1>:ud r[a0.0]<1,0>:ud {A@1}
        add (8|M0) r20.0<1>:f r20.0<1;1,0>:f r19.0<1;1,0>:f {A@1}
(W)     mov (1|M0) r[a0.0]<1>:ud r20.0<0;1,0>:ud {A@1}
(W)     mov (1|M0) r[a0.1]<1>:ud r20.1<0;1,0>:ud
(W)     mov (1|M0) r[a0.2]<1>:ud r20.2<0;1,0>:ud
(W)     mov (1|M0) r[a0.3]<1>:ud r20.3<0;1,0>:ud
(W)     mov (1|M0) r[a0.4]<1>:ud r20.4<0;1,0>:ud
(W)     mov (1|M0) r[a0.5]<1>:ud r20.5<0;1,0>:ud
(W)     mov (1|M0) r[a0.6]<1>:ud r20.6<0;1,0>:ud
(W)     mov (1|M0) r[a0.7]<1>:ud r20.7<0;1,0>:ud
// round 7
(W)     sync.nop null {$7.dst}
        add (8|M0) r16.0<1>:f r9.0<0;1,0>:f -r39.0<1;1,0>:f {A@1}
        mov (8|M0) r39.0<1>:ud 0x7F800000:ud {A@1}
        mul (8|M0) r17.0<1>:f r16.0<1;1,0>:f r9.1<0;1,0>:f {A@1}
        cmp (8|M0) (lt)f0.0 null<1>:f (abs)r16.0<1;1,0>:f r9.2<0;1,0>:f {A@1}
(f0.0)  sel (8|M0) r17.0<1>:ud r17.0<1;1,0>:ud 0x7F800000:ud {A@1}
(W)     mov (8|M0) r54.0<2>:ud r57.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r54.1<2>:ud r58.0<1;1,0>:ud {A@1}
(W)     cmp (8|M0) (lt)f0.1 null<1>:ud r56.0<1;1,0>:ud r14.1<0;1,0>:ud {A@1}
(W&f0.1) send.ugm (8|M0) r39 r54 null:0 0x0 0x04100580 {A@1,$7}
(W)     addc (8|M0) r57.0<1>:ud r57.0<1;1,0>:ud 512:ud {AccWrEn,A@1}
(W)     add (8|M0) r58.0<1>:ud r58.0<1;1,0>:ud acc0.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r56.0<1>:ud r56.0<1;1,0>:ud 128:ud {A@1}
        add (8|M0) r18.0<1>:d r17.0<1;1,0>:d r9.6<0;1,0>:d {A@1}
        cmp (8|M0) (lt)f0.0 null<1>:ud r17.0<1;1,0>:ud 0x7F800000:ud {A@1}
        shr (8|M0) r18.0<1>:ud r18.0<1;1,0>:ud r8.2<0;1,0>:ud {A@1}
(f0.0)  cmp (8|M0) (ge)f0.0 null<1>:ud r17.0<1;1,0>:ud r8.1<0;1,0>:ud {A@1}
(f0.0)  cmp (8|M0) (lt)f0.0 null<1>:ud r18.0<1;1,0>:ud 64:ud {A@1}
(f0.0)  sel (8|M0) r18.0<1>:d r18.0<1;1,0>:d -1:d {A@1}
        shl (8|M0) r18.0<1>:d r18.0<1;1,0>:d 5:uw {A@1}
        add (8|M0) r18.0<1>:d r18.0<1;1,0>:d r30.0<1;1,0>:d {A@1}
        mul (8|M0) r19.0<1>:f r17.0<1;1,0>:f -1.442695e+00:f {A@1}
        sync.nop null {A@1}
        math.exp (8|M0) r19.0<1>:f r19.0<1;1,0>:f {$9}
(W)     mov (8|M0) a0.0<1>:uw r18.0<2;1,0>:uw {A@1}
        sync.nop null {$9.dst}
        mov (8|M0) r20.0<1>:ud r[a0.0]<1,0>:ud {A@1}
        add (8|M0) r20.0<1>:f r20.0<1;1,0>:f r19.0<1;1,0>:f {A@1}
(W)     mov (1|M0) r[a0.0]<1>:ud r20.0<0;1,0>:ud {A@1}
(W)     mov (1|M0) r[a0.1]<1>:ud r20.1<0;1,0>:ud
(W)     mov (1|M0) r[a0.2]<1>:ud r20.2<0;1,0>:ud
(W)     mov (1|M0) r[a0.3]<1>:ud r20.3<0;1,0>:ud
(W)     mov (1|M0) r[a0.4]<1>:ud r20.4<0;1,0>:ud
(W)     mov (1|M0) r[a0.5]<1>:ud r20.5<0;1,0>:ud
(W)     mov (1|M0) r[a0.6]<1>:ud r20.6<0;1,0>:ud
(W)     mov (1|M0) r[a0.7]<1>:ud r20.7<0;1,0>:ud
(W)     add (1|M0) r59.0<1>:ud r59.0<0;1,0>:ud 1:ud {A@1}
(W)     cmp (1|M0) (lt)f1.1 null<1>:ud r59.0<0;1,0>:ud 4:ud {A@1}
(W&f1.1) jmpi LPipeLoop
// The histograms to SLM, rows [lane][bin] of 256 B: bin b of the eight lanes in one scatter, 16 under way.
(W)     sync.allwr null
(W)     add (8|M0) r16.0<1>:ud r12.0<1;1,0>:ud r14.2<0;1,0>:ud {A@1}
(W)     shl (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud 8:uw {A@1}
(W)     add (8|M0) r17.0<1>:ud r16.0<1;1,0>:ud 4:ud {A@1}
(W)     add (8|M0) r18.0<1>:ud r16.0<1;1,0>:ud 8:ud {A@1}
(W)     add (8|M0) r19.0<1>:ud r16.0<1;1,0>:ud 12:ud {A@1}
(W)     add (8|M0) r20.0<1>:ud r16.0<1;1,0>:ud 16:ud {A@1}
(W)     add (8|M0) r21.0<1>:ud r16.0<1;1,0>:ud 20:ud {A@1}
(W)     add (8|M0) r22.0<1>:ud r16.0<1;1,0>:ud 24:ud {A@1}
(W)     add (8|M0) r23.0<1>:ud r16.0<1;1,0>:ud 28:ud {A@1}
(W)     add (8|M0) r24.0<1>:ud r16.0<1;1,0>:ud 32:ud {A@1}
(W)     add (8|M0) r25.0<1>:ud r16.0<1;1,0>:ud 36:ud {A@1}
(W)     add (8|M0) r26.0<1>:ud r16.0<1;1,0>:ud 40:ud {A@1}
(W)     add (8|M0) r27.0<1>:ud r16.0<1;1,0>:ud 44:ud {A@1}
(W)     add (8|M0) r28.0<1>:ud r16.0<1;1,0>:ud 48:ud {A@1}
(W)     add (8|M0) r29.0<1>:ud r16.0<1;1,0>:ud 52:ud {A@1}
(W)     add (8|M0) r30.0<1>:ud r16.0<1;1,0>:ud 56:ud {A@1}
(W)     add (8|M0) r31.0<1>:ud r16.0<1;1,0>:ud 60:ud {A@1}
        send.slm (8|M0) null r16 r64:1 0x0 0x02000504 {A@1,$0}
        send.slm (8|M0) null r17 r65:1 0x0 0x02000504 {A@1,$1}
        send.slm (8|M0) null r18 r66:1 0x0 0x02000504 {A@1,$2}
        send.slm (8|M0) null r19 r67:1 0x0 0x02000504 {A@1,$3}
        send.slm (8|M0) null r20 r68:1 0x0 0x02000504 {A@1,$4}
        send.slm (8|M0) null r21 r69:1 0x0 0x02000504 {A@1,$5}
        send.slm (8|M0) null r22 r70:1 0x0 0x02000504 {A@1,$6}
        send.slm (8|M0) null r23 r71:1 0x0 0x02000504 {A@1,$7}
        send.slm (8|M0) null r24 r72:1 0x0 0x02000504 {A@1,$8}
        send.slm (8|M0) null r25 r73:1 0x0 0x02000504 {A@1,$9}
        send.slm (8|M0) null r26 r74:1 0x0 0x02000504 {A@1,$10}
        send.slm (8|M0) null r27 r75:1 0x0 0x02000504 {A@1,$11}
        send.slm (8|M0) null r28 r76:1 0x0 0x02000504 {A@1,$12}
        send.slm (8|M0) null r29 r77:1 0x0 0x02000504 {A@1,$13}
        send.slm (8|M0) null r30 r78:1 0x0 0x02000504 {A@1,$14}
        send.slm (8|M0) null r31 r79:1 0x0 0x02000504 {A@1,$15}
(W)     sync.nop null {$0.dst}
(W)     add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud 64:ud {A@1}
        send.slm (8|M0) null r16 r80:1 0x0 0x02000504 {A@1,$0}
(W)     sync.nop null {$1.dst}
(W)     add (8|M0) r17.0<1>:ud r17.0<1;1,0>:ud 64:ud {A@1}
        send.slm (8|M0) null r17 r81:1 0x0 0x02000504 {A@1,$1}
(W)     sync.nop null {$2.dst}
(W)     add (8|M0) r18.0<1>:ud r18.0<1;1,0>:ud 64:ud {A@1}
        send.slm (8|M0) null r18 r82:1 0x0 0x02000504 {A@1,$2}
(W)     sync.nop null {$3.dst}
(W)     add (8|M0) r19.0<1>:ud r19.0<1;1,0>:ud 64:ud {A@1}
        send.slm (8|M0) null r19 r83:1 0x0 0x02000504 {A@1,$3}
(W)     sync.nop null {$4.dst}
(W)     add (8|M0) r20.0<1>:ud r20.0<1;1,0>:ud 64:ud {A@1}
        send.slm (8|M0) null r20 r84:1 0x0 0x02000504 {A@1,$4}
(W)     sync.nop null {$5.dst}
(W)     add (8|M0) r21.0<1>:ud r21.0<1;1,0>:ud 64:ud {A@1}
        send.slm (8|M0) null r21 r85:1 0x0 0x02000504 {A@1,$5}
(W)     sync.nop null {$6.dst}
(W)     add (8|M0) r22.0<1>:ud r22.0<1;1,0>:ud 64:ud {A@1}
        send.slm (8|M0) null r22 r86:1 0x0 0x02000504 {A@1,$6}
(W)     sync.nop null {$7.dst}
(W)     add (8|M0) r23.0<1>:ud r23.0<1;1,0>:ud 64:ud {A@1}
        send.slm (8|M0) null r23 r87:1 0x0 0x02000504 {A@1,$7}
(W)     sync.nop null {$8.dst}
(W)     add (8|M0) r24.0<1>:ud r24.0<1;1,0>:ud 64:ud {A@1}
        send.slm (8|M0) null r24 r88:1 0x0 0x02000504 {A@1,$8}
(W)     sync.nop null {$9.dst}
(W)     add (8|M0) r25.0<1>:ud r25.0<1;1,0>:ud 64:ud {A@1}
        send.slm (8|M0) null r25 r89:1 0x0 0x02000504 {A@1,$9}
(W)     sync.nop null {$10.dst}
(W)     add (8|M0) r26.0<1>:ud r26.0<1;1,0>:ud 64:ud {A@1}
        send.slm (8|M0) null r26 r90:1 0x0 0x02000504 {A@1,$10}
(W)     sync.nop null {$11.dst}
(W)     add (8|M0) r27.0<1>:ud r27.0<1;1,0>:ud 64:ud {A@1}
        send.slm (8|M0) null r27 r91:1 0x0 0x02000504 {A@1,$11}
(W)     sync.nop null {$12.dst}
(W)     add (8|M0) r28.0<1>:ud r28.0<1;1,0>:ud 64:ud {A@1}
        send.slm (8|M0) null r28 r92:1 0x0 0x02000504 {A@1,$12}
(W)     sync.nop null {$13.dst}
(W)     add (8|M0) r29.0<1>:ud r29.0<1;1,0>:ud 64:ud {A@1}
        send.slm (8|M0) null r29 r93:1 0x0 0x02000504 {A@1,$13}
(W)     sync.nop null {$14.dst}
(W)     add (8|M0) r30.0<1>:ud r30.0<1;1,0>:ud 64:ud {A@1}
        send.slm (8|M0) null r30 r94:1 0x0 0x02000504 {A@1,$14}
(W)     sync.nop null {$15.dst}
(W)     add (8|M0) r31.0<1>:ud r31.0<1;1,0>:ud 64:ud {A@1}
        send.slm (8|M0) null r31 r95:1 0x0 0x02000504 {A@1,$15}
(W)     sync.nop null {$0.dst}
(W)     add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud 64:ud {A@1}
        send.slm (8|M0) null r16 r96:1 0x0 0x02000504 {A@1,$0}
(W)     sync.nop null {$1.dst}
(W)     add (8|M0) r17.0<1>:ud r17.0<1;1,0>:ud 64:ud {A@1}
        send.slm (8|M0) null r17 r97:1 0x0 0x02000504 {A@1,$1}
(W)     sync.nop null {$2.dst}
(W)     add (8|M0) r18.0<1>:ud r18.0<1;1,0>:ud 64:ud {A@1}
        send.slm (8|M0) null r18 r98:1 0x0 0x02000504 {A@1,$2}
(W)     sync.nop null {$3.dst}
(W)     add (8|M0) r19.0<1>:ud r19.0<1;1,0>:ud 64:ud {A@1}
        send.slm (8|M0) null r19 r99:1 0x0 0x02000504 {A@1,$3}
(W)     sync.nop null {$4.dst}
(W)     add (8|M0) r20.0<1>:ud r20.0<1;1,0>:ud 64:ud {A@1}
        send.slm (8|M0) null r20 r100:1 0x0 0x02000504 {A@1,$4}
(W)     sync.nop null {$5.dst}
(W)     add (8|M0) r21.0<1>:ud r21.0<1;1,0>:ud 64:ud {A@1}
        send.slm (8|M0) null r21 r101:1 0x0 0x02000504 {A@1,$5}
(W)     sync.nop null {$6.dst}
(W)     add (8|M0) r22.0<1>:ud r22.0<1;1,0>:ud 64:ud {A@1}
        send.slm (8|M0) null r22 r102:1 0x0 0x02000504 {A@1,$6}
(W)     sync.nop null {$7.dst}
(W)     add (8|M0) r23.0<1>:ud r23.0<1;1,0>:ud 64:ud {A@1}
        send.slm (8|M0) null r23 r103:1 0x0 0x02000504 {A@1,$7}
(W)     sync.nop null {$8.dst}
(W)     add (8|M0) r24.0<1>:ud r24.0<1;1,0>:ud 64:ud {A@1}
        send.slm (8|M0) null r24 r104:1 0x0 0x02000504 {A@1,$8}
(W)     sync.nop null {$9.dst}
(W)     add (8|M0) r25.0<1>:ud r25.0<1;1,0>:ud 64:ud {A@1}
        send.slm (8|M0) null r25 r105:1 0x0 0x02000504 {A@1,$9}
(W)     sync.nop null {$10.dst}
(W)     add (8|M0) r26.0<1>:ud r26.0<1;1,0>:ud 64:ud {A@1}
        send.slm (8|M0) null r26 r106:1 0x0 0x02000504 {A@1,$10}
(W)     sync.nop null {$11.dst}
(W)     add (8|M0) r27.0<1>:ud r27.0<1;1,0>:ud 64:ud {A@1}
        send.slm (8|M0) null r27 r107:1 0x0 0x02000504 {A@1,$11}
(W)     sync.nop null {$12.dst}
(W)     add (8|M0) r28.0<1>:ud r28.0<1;1,0>:ud 64:ud {A@1}
        send.slm (8|M0) null r28 r108:1 0x0 0x02000504 {A@1,$12}
(W)     sync.nop null {$13.dst}
(W)     add (8|M0) r29.0<1>:ud r29.0<1;1,0>:ud 64:ud {A@1}
        send.slm (8|M0) null r29 r109:1 0x0 0x02000504 {A@1,$13}
(W)     sync.nop null {$14.dst}
(W)     add (8|M0) r30.0<1>:ud r30.0<1;1,0>:ud 64:ud {A@1}
        send.slm (8|M0) null r30 r110:1 0x0 0x02000504 {A@1,$14}
(W)     sync.nop null {$15.dst}
(W)     add (8|M0) r31.0<1>:ud r31.0<1;1,0>:ud 64:ud {A@1}
        send.slm (8|M0) null r31 r111:1 0x0 0x02000504 {A@1,$15}
(W)     sync.nop null {$0.dst}
(W)     add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud 64:ud {A@1}
        send.slm (8|M0) null r16 r112:1 0x0 0x02000504 {A@1,$0}
(W)     sync.nop null {$1.dst}
(W)     add (8|M0) r17.0<1>:ud r17.0<1;1,0>:ud 64:ud {A@1}
        send.slm (8|M0) null r17 r113:1 0x0 0x02000504 {A@1,$1}
(W)     sync.nop null {$2.dst}
(W)     add (8|M0) r18.0<1>:ud r18.0<1;1,0>:ud 64:ud {A@1}
        send.slm (8|M0) null r18 r114:1 0x0 0x02000504 {A@1,$2}
(W)     sync.nop null {$3.dst}
(W)     add (8|M0) r19.0<1>:ud r19.0<1;1,0>:ud 64:ud {A@1}
        send.slm (8|M0) null r19 r115:1 0x0 0x02000504 {A@1,$3}
(W)     sync.nop null {$4.dst}
(W)     add (8|M0) r20.0<1>:ud r20.0<1;1,0>:ud 64:ud {A@1}
        send.slm (8|M0) null r20 r116:1 0x0 0x02000504 {A@1,$4}
(W)     sync.nop null {$5.dst}
(W)     add (8|M0) r21.0<1>:ud r21.0<1;1,0>:ud 64:ud {A@1}
        send.slm (8|M0) null r21 r117:1 0x0 0x02000504 {A@1,$5}
(W)     sync.nop null {$6.dst}
(W)     add (8|M0) r22.0<1>:ud r22.0<1;1,0>:ud 64:ud {A@1}
        send.slm (8|M0) null r22 r118:1 0x0 0x02000504 {A@1,$6}
(W)     sync.nop null {$7.dst}
(W)     add (8|M0) r23.0<1>:ud r23.0<1;1,0>:ud 64:ud {A@1}
        send.slm (8|M0) null r23 r119:1 0x0 0x02000504 {A@1,$7}
(W)     sync.nop null {$8.dst}
(W)     add (8|M0) r24.0<1>:ud r24.0<1;1,0>:ud 64:ud {A@1}
        send.slm (8|M0) null r24 r120:1 0x0 0x02000504 {A@1,$8}
(W)     sync.nop null {$9.dst}
(W)     add (8|M0) r25.0<1>:ud r25.0<1;1,0>:ud 64:ud {A@1}
        send.slm (8|M0) null r25 r121:1 0x0 0x02000504 {A@1,$9}
(W)     sync.nop null {$10.dst}
(W)     add (8|M0) r26.0<1>:ud r26.0<1;1,0>:ud 64:ud {A@1}
        send.slm (8|M0) null r26 r122:1 0x0 0x02000504 {A@1,$10}
(W)     sync.nop null {$11.dst}
(W)     add (8|M0) r27.0<1>:ud r27.0<1;1,0>:ud 64:ud {A@1}
        send.slm (8|M0) null r27 r123:1 0x0 0x02000504 {A@1,$11}
(W)     sync.nop null {$12.dst}
(W)     add (8|M0) r28.0<1>:ud r28.0<1;1,0>:ud 64:ud {A@1}
        send.slm (8|M0) null r28 r124:1 0x0 0x02000504 {A@1,$12}
(W)     sync.nop null {$13.dst}
(W)     add (8|M0) r29.0<1>:ud r29.0<1;1,0>:ud 64:ud {A@1}
        send.slm (8|M0) null r29 r125:1 0x0 0x02000504 {A@1,$13}
(W)     sync.nop null {$14.dst}
(W)     add (8|M0) r30.0<1>:ud r30.0<1;1,0>:ud 64:ud {A@1}
        send.slm (8|M0) null r30 r126:1 0x0 0x02000504 {A@1,$14}
(W)     sync.nop null {$15.dst}
(W)     add (8|M0) r31.0<1>:ud r31.0<1;1,0>:ud 64:ud {A@1}
        send.slm (8|M0) null r31 r127:1 0x0 0x02000504 {A@1,$15}
(W)     sync.allrd null
(W)     sync.allwr null
(W)     jmpi LHistDone
LEnd:
(W)     sync.allwr null
(W)     sync.allrd null
(W)     mov (8|M0) r127.0<1>:ud r0.0<1;1,0>:ud {A@1}
(W)     send.gtwy (1|M0) null r127 null:0 0x0 0x02000010 {EOT,A@1}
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
