// Depthwise causal convolution with SiLU over QKV; the first `extra` heads (Q and K) are also L2 normalized.
// One group a head of 128 channels. Its eight threads share the tokens, not the channels: thread s takes tokens
// s*q .. s*q + q - 1 with q = max(4, ceil(tokens / 8)), and all 128 channels of them. A token needs only its own input
// and the three before it, which lie in x, or in the history [channel][3] for the first three tokens, all thread 0's.
// So a norm's sum stays in one thread: no barrier and no shared memory. All instructions are uniform ((W)).
// Thread 0 also writes the new history, last; no other thread reads it. flags bit 1 leaves that to conv_commit.
// q >= 4 keeps the history out of the other threads' windows. Threads of a pair take different paths: no EU fusion.
// Arguments: x r4.0-1, w r4.2-3, y r4.4-5, history r4.6-7, step r5.0-1, heads r5.2, extra r5.3, flags r5.4.
// r16..79 taps, 16 channels in 8 registers, two a tap. r80..143 the window: four inputs of 16 registers, by turns.
// r176..191 the output. r13/r14 and r15/r7 address the halves of the next x and y rows. Offsets fit 32 bits.
L0:
(W)     mov (8|M0) r4.0<1>:ud r1.0<1;1,0>:ud
(W)     mov (8|M0) r127.0<1>:ud 0x0:ud
(W)     and (1|M0) r127.2<1>:ud r0.0<0;1,0>:ud 0xFFFFFFC0:ud {I@1}
(W)     send.dc0 (8|M0) r5 r127 null:0 0x0 0x021842FD {A@1,$2}
(W)     mov (8|M0) r2.0<1>:ud r0.0<1;1,0>:ud
(W)     or (1|M0) cr0.0<1>:ud cr0.0<0;1,0>:ud 0x4C0:uw {A@1}
(W)     and (1|M0) r3.0<1>:ud r2.2<0;1,0>:ud 0xFF:ud {A@1}
        sync.nop null {$2.dst,Compacted}
(W)     mov (1|M0) r3.1<1>:ud 4:w
(W)     add (1|M0) r8.0<1>:ud r5.0<0;1,0>:ud r3.1<0;1,0>:ud {I@1}
(W)     cmp (1|M0) (lt)f0.1 null<1>:ud r8.0<0;1,0>:ud r3.1<0;1,0>:ud {I@1}
(W)     mov (1|M0) r8.1<1>:ud r5.1<0;1,0>:ud
(W&f0.1) add (1|M0) r8.1<1>:ud r8.1<0;1,0>:ud 1:w {I@1}
(W)     send.ugm (1|M0) r9 r8 null:0 0x0 0x02109580 {A@1,$3}
(W)     shl (1|M0) r10.0<1>:ud r2.1<0;1,0>:ud 9:w
(W)     shl (1|M0) r10.1<1>:ud r2.1<0;1,0>:ud 11:w
(W)     mul (1|M0) r10.2<1>:d r2.1<0;1,0>:d 1536:w
(W)     shl (1|M0) r10.3<1>:ud r5.2<0;1,0>:ud 9:w
(W)     cmp (1|M0) (eq)f1.0 null<1>:ud r3.0<0;1,0>:ud 0:w
(W)     cmp (1|M0) (lt)f1.1 null<1>:ud r2.1<0;1,0>:ud r5.3<0;1,0>:ud
// The thread's tokens: r11.1 first, r11.2 end, r11.3 left. A thread without tokens leaves.
(W)     add (1|M0) r11.0<1>:ud r9.0<0;1,0>:ud 7:w {$3.dst}
(W)     shr (1|M0) r11.0<1>:ud r11.0<0;1,0>:ud 3:w {I@1}
(W)     sel (1|M0) (ge)f0.0 r11.0<1>:ud r11.0<0;1,0>:ud 4:w {I@1}
(W)     mul (1|M0) r11.1<1>:d r11.0<0;1,0>:d r3.0<0;1,0>:uw {I@1}
(W)     cmp (1|M0) (ge)f0.0 null<1>:ud r11.1<0;1,0>:ud r9.0<0;1,0>:ud {I@1}
(W&f0.0) jmpi Ldone
(W)     add (1|M0) r11.2<1>:ud r11.1<0;1,0>:ud r11.0<0;1,0>:ud
(W)     sel (1|M0) (lt)f0.0 r11.2<1>:ud r11.2<0;1,0>:ud r9.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r11.3<1>:d r11.2<0;1,0>:d -r11.1<0;1,0>:d {I@1}
(W)     mul (1|M0) r11.4<1>:d r10.3<0;1,0>:d r11.2<0;1,0>:uw
(W)     add (1|M0) r12.0<1>:ud r11.4<0;1,0>:ud r10.0<0;1,0>:ud {I@1,Compacted}
(W)     add (1|M0) r15.0<1>:ud r4.4<0;1,0>:ud r12.0<0;1,0>:ud {I@1,Compacted}
(W)     cmp (1|M0) (lt)f0.1 null<1>:ud r15.0<0;1,0>:ud r12.0<0;1,0>:ud {I@1}
(W)     mov (1|M0) r15.1<1>:ud r4.5<0;1,0>:ud
(W&f0.1) add (1|M0) r15.1<1>:ud r15.1<0;1,0>:ud 1:w {I@1}
(W)     add (1|M0) r7.0<1>:ud r15.0<0;1,0>:ud 256:ud {I@1,Compacted}
(W)     cmp (1|M0) (lt)f0.1 null<1>:ud r7.0<0;1,0>:ud 256:ud {I@1}
(W)     mov (1|M0) r7.1<1>:ud r15.1<0;1,0>:ud
(W&f0.1) add (1|M0) r7.1<1>:ud r7.1<0;1,0>:ud 1:w {I@1}
// Taps [channel][4] -> r16..79.
(W)     mov (8|M0) r246.0<1>:uw 0x76543210:uv
(W)     add (8|M0) r246.8<1>:uw r246.0<1;1,0>:uw 8:w {I@1}
(W)     add (1|M0) r6.0<1>:ud r4.2<0;1,0>:ud r10.1<0;1,0>:ud {I@1}
(W)     cmp (1|M0) (lt)f0.1 null<1>:ud r6.0<0;1,0>:ud r10.1<0;1,0>:ud {I@1}
(W)     mov (1|M0) r6.1<1>:ud r4.3<0;1,0>:ud
(W&f0.1) add (1|M0) r6.1<1>:ud r6.1<0;1,0>:ud 1:w {I@1}
(W)     mul (16|M0) r248.0<1>:d r246.0<1;1,0>:uw 16:w {I@1}
(W)     add (16|M0) r240.0<1>:ud r248.0<1;1,0>:ud r6.0<0;1,0>:ud {I@1,Compacted}
(W)     cmp (16|M0) (lt)f0.0 null<1>:ud r240.0<1;1,0>:ud r248.0<1;1,0>:ud {I@1}
(W)     mov (16|M0) r242.0<1>:ud r6.1<0;1,0>:ud
(W&f0.0) add (16|M0) r242.0<1>:ud r242.0<1;1,0>:ud 1:w {I@1}
(W)     mov (8|M0) r80.0<2>:ud r240.0<1;1,0>:ud {I@1}
(W)     mov (8|M0) r80.1<2>:ud r242.0<1;1,0>:ud
(W)     mov (8|M0) r82.0<2>:ud r241.0<1;1,0>:ud
(W)     mov (8|M0) r82.1<2>:ud r243.0<1;1,0>:ud
(W)     send.ugm (16|M0) r16 r80 null:0 0x0 0x08803580 {A@1,$8}
(W)     add (16|M0) r240.0<1>:ud r240.0<1;1,0>:ud 256:w
(W)     cmp (16|M0) (lt)f0.0 null<1>:ud r240.0<1;1,0>:ud 256:w {I@1}
(W&f0.0) add (16|M0) r242.0<1>:ud r242.0<1;1,0>:ud 1:w {I@1}
(W)     mov (8|M0) r84.0<2>:ud r240.0<1;1,0>:ud {I@1}
(W)     mov (8|M0) r84.1<2>:ud r242.0<1;1,0>:ud
(W)     mov (8|M0) r86.0<2>:ud r241.0<1;1,0>:ud
(W)     mov (8|M0) r86.1<2>:ud r243.0<1;1,0>:ud
(W)     send.ugm (16|M0) r24 r84 null:0 0x0 0x08803580 {A@1,$9}
(W)     add (16|M0) r240.0<1>:ud r240.0<1;1,0>:ud 256:w
(W)     cmp (16|M0) (lt)f0.0 null<1>:ud r240.0<1;1,0>:ud 256:w {I@1}
(W&f0.0) add (16|M0) r242.0<1>:ud r242.0<1;1,0>:ud 1:w {I@1}
(W)     mov (8|M0) r88.0<2>:ud r240.0<1;1,0>:ud {I@1}
(W)     mov (8|M0) r88.1<2>:ud r242.0<1;1,0>:ud
(W)     mov (8|M0) r90.0<2>:ud r241.0<1;1,0>:ud
(W)     mov (8|M0) r90.1<2>:ud r243.0<1;1,0>:ud
(W)     send.ugm (16|M0) r32 r88 null:0 0x0 0x08803580 {A@1,$10}
(W)     add (16|M0) r240.0<1>:ud r240.0<1;1,0>:ud 256:w
(W)     cmp (16|M0) (lt)f0.0 null<1>:ud r240.0<1;1,0>:ud 256:w {I@1}
(W&f0.0) add (16|M0) r242.0<1>:ud r242.0<1;1,0>:ud 1:w {I@1}
(W)     mov (8|M0) r92.0<2>:ud r240.0<1;1,0>:ud {I@1}
(W)     mov (8|M0) r92.1<2>:ud r242.0<1;1,0>:ud
(W)     mov (8|M0) r94.0<2>:ud r241.0<1;1,0>:ud
(W)     mov (8|M0) r94.1<2>:ud r243.0<1;1,0>:ud
(W)     send.ugm (16|M0) r40 r92 null:0 0x0 0x08803580 {A@1,$11}
(W)     add (16|M0) r240.0<1>:ud r240.0<1;1,0>:ud 256:w
(W)     cmp (16|M0) (lt)f0.0 null<1>:ud r240.0<1;1,0>:ud 256:w {I@1}
(W&f0.0) add (16|M0) r242.0<1>:ud r242.0<1;1,0>:ud 1:w {I@1}
(W)     mov (8|M0) r96.0<2>:ud r240.0<1;1,0>:ud {I@1}
(W)     mov (8|M0) r96.1<2>:ud r242.0<1;1,0>:ud
(W)     mov (8|M0) r98.0<2>:ud r241.0<1;1,0>:ud
(W)     mov (8|M0) r98.1<2>:ud r243.0<1;1,0>:ud
(W)     send.ugm (16|M0) r48 r96 null:0 0x0 0x08803580 {A@1,$12}
(W)     add (16|M0) r240.0<1>:ud r240.0<1;1,0>:ud 256:w
(W)     cmp (16|M0) (lt)f0.0 null<1>:ud r240.0<1;1,0>:ud 256:w {I@1}
(W&f0.0) add (16|M0) r242.0<1>:ud r242.0<1;1,0>:ud 1:w {I@1}
(W)     mov (8|M0) r100.0<2>:ud r240.0<1;1,0>:ud {I@1}
(W)     mov (8|M0) r100.1<2>:ud r242.0<1;1,0>:ud
(W)     mov (8|M0) r102.0<2>:ud r241.0<1;1,0>:ud
(W)     mov (8|M0) r102.1<2>:ud r243.0<1;1,0>:ud
(W)     send.ugm (16|M0) r56 r100 null:0 0x0 0x08803580 {A@1,$13}
(W)     add (16|M0) r240.0<1>:ud r240.0<1;1,0>:ud 256:w
(W)     cmp (16|M0) (lt)f0.0 null<1>:ud r240.0<1;1,0>:ud 256:w {I@1}
(W&f0.0) add (16|M0) r242.0<1>:ud r242.0<1;1,0>:ud 1:w {I@1}
(W)     mov (8|M0) r104.0<2>:ud r240.0<1;1,0>:ud {I@1}
(W)     mov (8|M0) r104.1<2>:ud r242.0<1;1,0>:ud
(W)     mov (8|M0) r106.0<2>:ud r241.0<1;1,0>:ud
(W)     mov (8|M0) r106.1<2>:ud r243.0<1;1,0>:ud
(W)     send.ugm (16|M0) r64 r104 null:0 0x0 0x08803580 {A@1,$14}
(W)     add (16|M0) r240.0<1>:ud r240.0<1;1,0>:ud 256:w
(W)     cmp (16|M0) (lt)f0.0 null<1>:ud r240.0<1;1,0>:ud 256:w {I@1}
(W&f0.0) add (16|M0) r242.0<1>:ud r242.0<1;1,0>:ud 1:w {I@1}
(W)     mov (8|M0) r108.0<2>:ud r240.0<1;1,0>:ud {I@1}
(W)     mov (8|M0) r108.1<2>:ud r242.0<1;1,0>:ud
(W)     mov (8|M0) r110.0<2>:ud r241.0<1;1,0>:ud
(W)     mov (8|M0) r110.1<2>:ud r243.0<1;1,0>:ud
(W)     send.ugm (16|M0) r72 r108 null:0 0x0 0x08803580 {A@1,$15}
(W&~f1.0) jmpi Lrange
// Thread 0: the history [channel][3] is the window's first three inputs.
(W)     add (1|M0) r6.0<1>:ud r4.6<0;1,0>:ud r10.2<0;1,0>:ud {I@1}
(W)     cmp (1|M0) (lt)f0.1 null<1>:ud r6.0<0;1,0>:ud r10.2<0;1,0>:ud {I@1}
(W)     mov (1|M0) r6.1<1>:ud r4.7<0;1,0>:ud
(W&f0.1) add (1|M0) r6.1<1>:ud r6.1<0;1,0>:ud 1:w {I@1}
(W)     mul (16|M0) r248.0<1>:d r246.0<1;1,0>:uw 12:w {I@1}
(W)     add (16|M0) r180.0<1>:ud r248.0<1;1,0>:ud r6.0<0;1,0>:ud {I@1,Compacted}
(W)     cmp (16|M0) (lt)f0.0 null<1>:ud r180.0<1;1,0>:ud r248.0<1;1,0>:ud {I@1}
(W)     mov (16|M0) r182.0<1>:ud r6.1<0;1,0>:ud
(W&f0.0) add (16|M0) r182.0<1>:ud r182.0<1;1,0>:ud 1:w {I@1}
(W)     mov (8|M0) r144.0<2>:ud r180.0<1;1,0>:ud {I@1}
(W)     mov (8|M0) r144.1<2>:ud r182.0<1;1,0>:ud
(W)     mov (8|M0) r146.0<2>:ud r181.0<1;1,0>:ud
(W)     mov (8|M0) r146.1<2>:ud r183.0<1;1,0>:ud
(W)     send.ugm (16|M0) r192 r144 null:0 0x0 0x08602580 {A@1,$0}
(W)     add (16|M0) r180.0<1>:ud r180.0<1;1,0>:ud 192:w
(W)     cmp (16|M0) (lt)f0.0 null<1>:ud r180.0<1;1,0>:ud 192:w {I@1}
(W&f0.0) add (16|M0) r182.0<1>:ud r182.0<1;1,0>:ud 1:w {I@1}
(W)     mov (8|M0) r148.0<2>:ud r180.0<1;1,0>:ud {I@1}
(W)     mov (8|M0) r148.1<2>:ud r182.0<1;1,0>:ud
(W)     mov (8|M0) r150.0<2>:ud r181.0<1;1,0>:ud
(W)     mov (8|M0) r150.1<2>:ud r183.0<1;1,0>:ud
(W)     send.ugm (16|M0) r198 r148 null:0 0x0 0x08602580 {A@1,$1}
(W)     add (16|M0) r180.0<1>:ud r180.0<1;1,0>:ud 192:w
(W)     cmp (16|M0) (lt)f0.0 null<1>:ud r180.0<1;1,0>:ud 192:w {I@1}
(W&f0.0) add (16|M0) r182.0<1>:ud r182.0<1;1,0>:ud 1:w {I@1}
(W)     mov (8|M0) r152.0<2>:ud r180.0<1;1,0>:ud {I@1}
(W)     mov (8|M0) r152.1<2>:ud r182.0<1;1,0>:ud
(W)     mov (8|M0) r154.0<2>:ud r181.0<1;1,0>:ud
(W)     mov (8|M0) r154.1<2>:ud r183.0<1;1,0>:ud
(W)     send.ugm (16|M0) r204 r152 null:0 0x0 0x08602580 {A@1,$2}
(W)     add (16|M0) r180.0<1>:ud r180.0<1;1,0>:ud 192:w
(W)     cmp (16|M0) (lt)f0.0 null<1>:ud r180.0<1;1,0>:ud 192:w {I@1}
(W&f0.0) add (16|M0) r182.0<1>:ud r182.0<1;1,0>:ud 1:w {I@1}
(W)     mov (8|M0) r156.0<2>:ud r180.0<1;1,0>:ud {I@1}
(W)     mov (8|M0) r156.1<2>:ud r182.0<1;1,0>:ud
(W)     mov (8|M0) r158.0<2>:ud r181.0<1;1,0>:ud
(W)     mov (8|M0) r158.1<2>:ud r183.0<1;1,0>:ud
(W)     send.ugm (16|M0) r210 r156 null:0 0x0 0x08602580 {A@1,$3}
(W)     add (16|M0) r180.0<1>:ud r180.0<1;1,0>:ud 192:w
(W)     cmp (16|M0) (lt)f0.0 null<1>:ud r180.0<1;1,0>:ud 192:w {I@1}
(W&f0.0) add (16|M0) r182.0<1>:ud r182.0<1;1,0>:ud 1:w {I@1}
(W)     mov (8|M0) r160.0<2>:ud r180.0<1;1,0>:ud {I@1}
(W)     mov (8|M0) r160.1<2>:ud r182.0<1;1,0>:ud
(W)     mov (8|M0) r162.0<2>:ud r181.0<1;1,0>:ud
(W)     mov (8|M0) r162.1<2>:ud r183.0<1;1,0>:ud
(W)     send.ugm (16|M0) r216 r160 null:0 0x0 0x08602580 {A@1,$4}
(W)     add (16|M0) r180.0<1>:ud r180.0<1;1,0>:ud 192:w
(W)     cmp (16|M0) (lt)f0.0 null<1>:ud r180.0<1;1,0>:ud 192:w {I@1}
(W&f0.0) add (16|M0) r182.0<1>:ud r182.0<1;1,0>:ud 1:w {I@1}
(W)     mov (8|M0) r164.0<2>:ud r180.0<1;1,0>:ud {I@1}
(W)     mov (8|M0) r164.1<2>:ud r182.0<1;1,0>:ud
(W)     mov (8|M0) r166.0<2>:ud r181.0<1;1,0>:ud
(W)     mov (8|M0) r166.1<2>:ud r183.0<1;1,0>:ud
(W)     send.ugm (16|M0) r222 r164 null:0 0x0 0x08602580 {A@1,$5}
(W)     add (16|M0) r180.0<1>:ud r180.0<1;1,0>:ud 192:w
(W)     cmp (16|M0) (lt)f0.0 null<1>:ud r180.0<1;1,0>:ud 192:w {I@1}
(W&f0.0) add (16|M0) r182.0<1>:ud r182.0<1;1,0>:ud 1:w {I@1}
(W)     mov (8|M0) r168.0<2>:ud r180.0<1;1,0>:ud {I@1}
(W)     mov (8|M0) r168.1<2>:ud r182.0<1;1,0>:ud
(W)     mov (8|M0) r170.0<2>:ud r181.0<1;1,0>:ud
(W)     mov (8|M0) r170.1<2>:ud r183.0<1;1,0>:ud
        sync.nop null {$0.dst,Compacted}
(W)     send.ugm (16|M0) r228 r168 null:0 0x0 0x08602580 {A@1,$0}
(W)     add (16|M0) r180.0<1>:ud r180.0<1;1,0>:ud 192:w
(W)     cmp (16|M0) (lt)f0.0 null<1>:ud r180.0<1;1,0>:ud 192:w {I@1}
(W&f0.0) add (16|M0) r182.0<1>:ud r182.0<1;1,0>:ud 1:w {I@1}
(W)     mov (8|M0) r172.0<2>:ud r180.0<1;1,0>:ud {I@1}
(W)     mov (8|M0) r172.1<2>:ud r182.0<1;1,0>:ud
(W)     mov (8|M0) r174.0<2>:ud r181.0<1;1,0>:ud
(W)     mov (8|M0) r174.1<2>:ud r183.0<1;1,0>:ud
        sync.nop null {$1.dst,Compacted}
(W)     send.ugm (16|M0) r234 r172 null:0 0x0 0x08602580 {A@1,$1}
(W)     add (1|M0) r13.0<1>:ud r4.0<0;1,0>:ud r12.0<0;1,0>:ud {I@1,Compacted}
(W)     cmp (1|M0) (lt)f0.1 null<1>:ud r13.0<0;1,0>:ud r12.0<0;1,0>:ud {I@1}
(W)     mov (1|M0) r13.1<1>:ud r4.1<0;1,0>:ud
(W&f0.1) add (1|M0) r13.1<1>:ud r13.1<0;1,0>:ud 1:w {I@1}
(W)     add (1|M0) r14.0<1>:ud r13.0<0;1,0>:ud 256:ud {I@1,Compacted}
(W)     cmp (1|M0) (lt)f0.1 null<1>:ud r14.0<0;1,0>:ud 256:ud {I@1}
(W)     mov (1|M0) r14.1<1>:ud r13.1<0;1,0>:ud
(W&f0.1) add (1|M0) r14.1<1>:ud r14.1<0;1,0>:ud 1:w {I@1}
(W)     send.ugm (1|M0) r128 r13 null:0 0x0 0x0280F580 {A@1,$6}
(W)     send.ugm (1|M0) r136 r14 null:0 0x0 0x0280F580 {A@1,$7}
        sync.allrd ($6,$7)
(W)     add (1|M0) r13.0<1>:ud r13.0<0;1,0>:ud r10.3<0;1,0>:ud {Compacted}
(W)     cmp (1|M0) (lt)f0.1 null<1>:ud r13.0<0;1,0>:ud r10.3<0;1,0>:ud {I@1}
(W&f0.1) add (1|M0) r13.1<1>:ud r13.1<0;1,0>:ud 1:w {I@1}
(W)     add (1|M0) r14.0<1>:ud r14.0<0;1,0>:ud r10.3<0;1,0>:ud {Compacted}
(W)     cmp (1|M0) (lt)f0.1 null<1>:ud r14.0<0;1,0>:ud r10.3<0;1,0>:ud {I@1}
(W&f0.1) add (1|M0) r14.1<1>:ud r14.1<0;1,0>:ud 1:w {I@1}
        sync.allrd ($8,$9,$10,$11,$12,$13,$14,$15)
        sync.allwr ($0,$1,$2,$3,$4,$5)
(W)     mov (16|M0) r80.0<1>:ud r192.0<1;1,0>:ud
(W)     mov (16|M0) r82.0<1>:ud r198.0<1;1,0>:ud
(W)     mov (16|M0) r84.0<1>:ud r204.0<1;1,0>:ud
(W)     mov (16|M0) r86.0<1>:ud r210.0<1;1,0>:ud
(W)     mov (16|M0) r88.0<1>:ud r216.0<1;1,0>:ud
(W)     mov (16|M0) r90.0<1>:ud r222.0<1;1,0>:ud
(W)     mov (16|M0) r92.0<1>:ud r228.0<1;1,0>:ud
(W)     mov (16|M0) r94.0<1>:ud r234.0<1;1,0>:ud
(W)     mov (16|M0) r96.0<1>:ud r194.0<1;1,0>:ud
(W)     mov (16|M0) r98.0<1>:ud r200.0<1;1,0>:ud
(W)     mov (16|M0) r100.0<1>:ud r206.0<1;1,0>:ud
(W)     mov (16|M0) r102.0<1>:ud r212.0<1;1,0>:ud
(W)     mov (16|M0) r104.0<1>:ud r218.0<1;1,0>:ud
(W)     mov (16|M0) r106.0<1>:ud r224.0<1;1,0>:ud
(W)     mov (16|M0) r108.0<1>:ud r230.0<1;1,0>:ud
(W)     mov (16|M0) r110.0<1>:ud r236.0<1;1,0>:ud
(W)     mov (16|M0) r112.0<1>:ud r196.0<1;1,0>:ud
(W)     mov (16|M0) r114.0<1>:ud r202.0<1;1,0>:ud
(W)     mov (16|M0) r116.0<1>:ud r208.0<1;1,0>:ud
(W)     mov (16|M0) r118.0<1>:ud r214.0<1;1,0>:ud
(W)     mov (16|M0) r120.0<1>:ud r220.0<1;1,0>:ud
(W)     mov (16|M0) r122.0<1>:ud r226.0<1;1,0>:ud
(W)     mov (16|M0) r124.0<1>:ud r232.0<1;1,0>:ud
(W)     mov (16|M0) r126.0<1>:ud r238.0<1;1,0>:ud
(W)     jmpi Lready
// The other threads: the three inputs before the first token.
Lrange:
(W)     mul (1|M0) r3.1<1>:d r10.3<0;1,0>:d 3:w
(W)     add (1|M0) r12.0<1>:d r12.0<0;1,0>:d -r3.1<0;1,0>:d {I@1,Compacted}
(W)     add (1|M0) r13.0<1>:ud r4.0<0;1,0>:ud r12.0<0;1,0>:ud {I@1,Compacted}
(W)     cmp (1|M0) (lt)f0.1 null<1>:ud r13.0<0;1,0>:ud r12.0<0;1,0>:ud {I@1}
(W)     mov (1|M0) r13.1<1>:ud r4.1<0;1,0>:ud
(W&f0.1) add (1|M0) r13.1<1>:ud r13.1<0;1,0>:ud 1:w {I@1}
(W)     add (1|M0) r14.0<1>:ud r13.0<0;1,0>:ud 256:ud {I@1,Compacted}
(W)     cmp (1|M0) (lt)f0.1 null<1>:ud r14.0<0;1,0>:ud 256:ud {I@1}
(W)     mov (1|M0) r14.1<1>:ud r13.1<0;1,0>:ud
(W&f0.1) add (1|M0) r14.1<1>:ud r14.1<0;1,0>:ud 1:w {I@1}
        sync.allrd ($8,$9,$10,$11,$12,$13,$14,$15)
(W)     send.ugm (1|M0) r80 r13 null:0 0x0 0x0280F580 {A@1,$0}
(W)     send.ugm (1|M0) r88 r14 null:0 0x0 0x0280F580 {A@1,$1}
        sync.allrd ($0,$1)
(W)     add (1|M0) r13.0<1>:ud r13.0<0;1,0>:ud r10.3<0;1,0>:ud {Compacted}
(W)     cmp (1|M0) (lt)f0.1 null<1>:ud r13.0<0;1,0>:ud r10.3<0;1,0>:ud {I@1}
(W&f0.1) add (1|M0) r13.1<1>:ud r13.1<0;1,0>:ud 1:w {I@1}
(W)     add (1|M0) r14.0<1>:ud r14.0<0;1,0>:ud r10.3<0;1,0>:ud {Compacted}
(W)     cmp (1|M0) (lt)f0.1 null<1>:ud r14.0<0;1,0>:ud r10.3<0;1,0>:ud {I@1}
(W&f0.1) add (1|M0) r14.1<1>:ud r14.1<0;1,0>:ud 1:w {I@1}
(W)     send.ugm (1|M0) r96 r13 null:0 0x0 0x0280F580 {A@1,$2}
(W)     send.ugm (1|M0) r104 r14 null:0 0x0 0x0280F580 {A@1,$3}
        sync.allrd ($2,$3)
(W)     add (1|M0) r13.0<1>:ud r13.0<0;1,0>:ud r10.3<0;1,0>:ud {Compacted}
(W)     cmp (1|M0) (lt)f0.1 null<1>:ud r13.0<0;1,0>:ud r10.3<0;1,0>:ud {I@1}
(W&f0.1) add (1|M0) r13.1<1>:ud r13.1<0;1,0>:ud 1:w {I@1}
(W)     add (1|M0) r14.0<1>:ud r14.0<0;1,0>:ud r10.3<0;1,0>:ud {Compacted}
(W)     cmp (1|M0) (lt)f0.1 null<1>:ud r14.0<0;1,0>:ud r10.3<0;1,0>:ud {I@1}
(W&f0.1) add (1|M0) r14.1<1>:ud r14.1<0;1,0>:ud 1:w {I@1}
(W)     send.ugm (1|M0) r112 r13 null:0 0x0 0x0280F580 {A@1,$4}
(W)     send.ugm (1|M0) r120 r14 null:0 0x0 0x0280F580 {A@1,$5}
        sync.allrd ($4,$5)
(W)     add (1|M0) r13.0<1>:ud r13.0<0;1,0>:ud r10.3<0;1,0>:ud {Compacted}
(W)     cmp (1|M0) (lt)f0.1 null<1>:ud r13.0<0;1,0>:ud r10.3<0;1,0>:ud {I@1}
(W&f0.1) add (1|M0) r13.1<1>:ud r13.1<0;1,0>:ud 1:w {I@1}
(W)     add (1|M0) r14.0<1>:ud r14.0<0;1,0>:ud r10.3<0;1,0>:ud {Compacted}
(W)     cmp (1|M0) (lt)f0.1 null<1>:ud r14.0<0;1,0>:ud r10.3<0;1,0>:ud {I@1}
(W&f0.1) add (1|M0) r14.1<1>:ud r14.1<0;1,0>:ud 1:w {I@1}
(W)     send.ugm (1|M0) r128 r13 null:0 0x0 0x0280F580 {A@1,$6}
(W)     send.ugm (1|M0) r136 r14 null:0 0x0 0x0280F580 {A@1,$7}
        sync.allrd ($6,$7)
(W)     add (1|M0) r13.0<1>:ud r13.0<0;1,0>:ud r10.3<0;1,0>:ud {Compacted}
(W)     cmp (1|M0) (lt)f0.1 null<1>:ud r13.0<0;1,0>:ud r10.3<0;1,0>:ud {I@1}
(W&f0.1) add (1|M0) r13.1<1>:ud r13.1<0;1,0>:ud 1:w {I@1}
(W)     add (1|M0) r14.0<1>:ud r14.0<0;1,0>:ud r10.3<0;1,0>:ud {Compacted}
(W)     cmp (1|M0) (lt)f0.1 null<1>:ud r14.0<0;1,0>:ud r10.3<0;1,0>:ud {I@1}
(W&f0.1) add (1|M0) r14.1<1>:ud r14.1<0;1,0>:ud 1:w {I@1}
Lready:
        sync.allwr ($0,$1,$2,$3,$4,$5)
        sync.allwr ($8,$9,$10,$11,$12,$13,$14,$15)
// Input in slot 3, the three before it in slots 2, 1, 0. The next input replaces the oldest once it is read.
Lslot3:
(W)     add (1|M0) r11.3<1>:d r11.3<0;1,0>:d -1:w {Compacted}
(W)     cmp (1|M0) (ne)f0.0 null<1>:d r11.3<0;1,0>:d 0:w {I@1}
        sync.nop null {$6.dst,Compacted}
(W)     mul (16|M0) acc0.0<1>:f r128.0<1;1,0>:f r22.0<1;1,0>:f {A@1,Compacted}
(W)     mul (16|M0) acc2.0<1>:f r130.0<1;1,0>:f r30.0<1;1,0>:f {Compacted}
(W)     mul (16|M0) acc4.0<1>:f r132.0<1;1,0>:f r38.0<1;1,0>:f {Compacted}
(W)     mul (16|M0) acc6.0<1>:f r134.0<1;1,0>:f r46.0<1;1,0>:f {Compacted}
(W)     mad (16|M0) acc0.0<1>:f acc0.0<1;0>:f r20.0<1;0>:f r112.0<1>:f
(W)     mad (16|M0) acc2.0<1>:f acc2.0<1;0>:f r28.0<1;0>:f r114.0<1>:f
(W)     mad (16|M0) acc4.0<1>:f acc4.0<1;0>:f r36.0<1;0>:f r116.0<1>:f
(W)     mad (16|M0) acc6.0<1>:f acc6.0<1;0>:f r44.0<1;0>:f r118.0<1>:f
(W)     mad (16|M0) acc0.0<1>:f acc0.0<1;0>:f r18.0<1;0>:f r96.0<1>:f
(W)     mad (16|M0) acc2.0<1>:f acc2.0<1;0>:f r26.0<1;0>:f r98.0<1>:f
(W)     mad (16|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r100.0<1>:f
(W)     mad (16|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r102.0<1>:f
(W)     mad (16|M0) r176.0<1>:f acc0.0<1;0>:f r16.0<1;0>:f r80.0<1>:f
(W)     mad (16|M0) r178.0<1>:f acc2.0<1;0>:f r24.0<1;0>:f r82.0<1>:f
(W)     mad (16|M0) r180.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r84.0<1>:f
(W)     mad (16|M0) r182.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r86.0<1>:f
(W)     mul (16|M0) r208.0<1>:f r176.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (16|M0) r210.0<1>:f r178.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (16|M0) r212.0<1>:f r180.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (16|M0) r214.0<1>:f r182.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     math.exp (16|M0) r208.0<1>:f r208.0<1;1,0>:f {@1,$10}
(W)     math.exp (16|M0) r210.0<1>:f r210.0<1;1,0>:f {@1,$11}
(W)     math.exp (16|M0) r212.0<1>:f r212.0<1;1,0>:f {@1,$12}
(W)     math.exp (16|M0) r214.0<1>:f r214.0<1;1,0>:f {@1,$13}
        sync.nop null {$7.dst,Compacted}
(W)     mul (16|M0) acc0.0<1>:f r136.0<1;1,0>:f r54.0<1;1,0>:f {A@1,Compacted}
(W)     mul (16|M0) acc2.0<1>:f r138.0<1;1,0>:f r62.0<1;1,0>:f {Compacted}
(W)     mul (16|M0) acc4.0<1>:f r140.0<1;1,0>:f r70.0<1;1,0>:f {Compacted}
(W)     mul (16|M0) acc6.0<1>:f r142.0<1;1,0>:f r78.0<1;1,0>:f {Compacted}
(W)     mad (16|M0) acc0.0<1>:f acc0.0<1;0>:f r52.0<1;0>:f r120.0<1>:f
(W)     mad (16|M0) acc2.0<1>:f acc2.0<1;0>:f r60.0<1;0>:f r122.0<1>:f
(W)     mad (16|M0) acc4.0<1>:f acc4.0<1;0>:f r68.0<1;0>:f r124.0<1>:f
(W)     mad (16|M0) acc6.0<1>:f acc6.0<1;0>:f r76.0<1;0>:f r126.0<1>:f
(W)     mad (16|M0) acc0.0<1>:f acc0.0<1;0>:f r50.0<1;0>:f r104.0<1>:f
(W)     mad (16|M0) acc2.0<1>:f acc2.0<1;0>:f r58.0<1;0>:f r106.0<1>:f
(W)     mad (16|M0) acc4.0<1>:f acc4.0<1;0>:f r66.0<1;0>:f r108.0<1>:f
(W)     mad (16|M0) acc6.0<1>:f acc6.0<1;0>:f r74.0<1;0>:f r110.0<1>:f
(W)     mad (16|M0) r184.0<1>:f acc0.0<1;0>:f r48.0<1;0>:f r88.0<1>:f
(W)     mad (16|M0) r186.0<1>:f acc2.0<1;0>:f r56.0<1;0>:f r90.0<1>:f
(W)     mad (16|M0) r188.0<1>:f acc4.0<1;0>:f r64.0<1;0>:f r92.0<1>:f
(W)     mad (16|M0) r190.0<1>:f acc6.0<1;0>:f r72.0<1;0>:f r94.0<1>:f
(W)     mul (16|M0) r216.0<1>:f r184.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (16|M0) r218.0<1>:f r186.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (16|M0) r220.0<1>:f r188.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (16|M0) r222.0<1>:f r190.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     add (16|M0) r208.0<1>:f r208.0<1;1,0>:f 1.0:f {$10.dst,Compacted}
(W)     add (16|M0) r210.0<1>:f r210.0<1;1,0>:f 1.0:f {$11.dst,Compacted}
(W)     add (16|M0) r212.0<1>:f r212.0<1;1,0>:f 1.0:f {$12.dst,Compacted}
(W)     add (16|M0) r214.0<1>:f r214.0<1;1,0>:f 1.0:f {$13.dst,Compacted}
(W)     math.inv (16|M0) r208.0<1>:f r208.0<1;1,0>:f {@1,$10}
(W)     math.inv (16|M0) r210.0<1>:f r210.0<1;1,0>:f {@1,$11}
(W)     math.inv (16|M0) r212.0<1>:f r212.0<1;1,0>:f {@1,$12}
(W)     math.inv (16|M0) r214.0<1>:f r214.0<1;1,0>:f {@1,$13}
        sync.nop null {F@1,Compacted}
(W&f0.0) send.ugm (1|M0) r80 r13 null:0 0x0 0x0280F580 {A@1,$0}
(W&f0.0) send.ugm (1|M0) r88 r14 null:0 0x0 0x0280F580 {A@1,$1}
        sync.allrd ($0,$1)
(W)     add (1|M0) r13.0<1>:ud r13.0<0;1,0>:ud r10.3<0;1,0>:ud {Compacted}
(W)     cmp (1|M0) (lt)f0.1 null<1>:ud r13.0<0;1,0>:ud r10.3<0;1,0>:ud {I@1}
(W&f0.1) add (1|M0) r13.1<1>:ud r13.1<0;1,0>:ud 1:w {I@1}
(W)     add (1|M0) r14.0<1>:ud r14.0<0;1,0>:ud r10.3<0;1,0>:ud {Compacted}
(W)     cmp (1|M0) (lt)f0.1 null<1>:ud r14.0<0;1,0>:ud r10.3<0;1,0>:ud {I@1}
(W&f0.1) add (1|M0) r14.1<1>:ud r14.1<0;1,0>:ud 1:w {I@1}
(W)     mul (16|M0) r176.0<1>:f r176.0<1;1,0>:f r208.0<1;1,0>:f {$10.dst,Compacted}
(W)     mul (16|M0) r178.0<1>:f r178.0<1;1,0>:f r210.0<1;1,0>:f {$11.dst,Compacted}
(W)     mul (16|M0) r180.0<1>:f r180.0<1;1,0>:f r212.0<1;1,0>:f {$12.dst,Compacted}
(W)     mul (16|M0) r182.0<1>:f r182.0<1;1,0>:f r214.0<1;1,0>:f {$13.dst,Compacted}
(W)     math.exp (16|M0) r216.0<1>:f r216.0<1;1,0>:f {@1,$10}
(W)     math.exp (16|M0) r218.0<1>:f r218.0<1;1,0>:f {@1,$11}
(W)     math.exp (16|M0) r220.0<1>:f r220.0<1;1,0>:f {@1,$12}
(W)     math.exp (16|M0) r222.0<1>:f r222.0<1;1,0>:f {@1,$13}
(W)     add (16|M0) r216.0<1>:f r216.0<1;1,0>:f 1.0:f {$10.dst,Compacted}
(W)     add (16|M0) r218.0<1>:f r218.0<1;1,0>:f 1.0:f {$11.dst,Compacted}
(W)     add (16|M0) r220.0<1>:f r220.0<1;1,0>:f 1.0:f {$12.dst,Compacted}
(W)     add (16|M0) r222.0<1>:f r222.0<1;1,0>:f 1.0:f {$13.dst,Compacted}
(W)     math.inv (16|M0) r216.0<1>:f r216.0<1;1,0>:f {@1,$10}
(W)     math.inv (16|M0) r218.0<1>:f r218.0<1;1,0>:f {@1,$11}
(W)     math.inv (16|M0) r220.0<1>:f r220.0<1;1,0>:f {@1,$12}
(W)     math.inv (16|M0) r222.0<1>:f r222.0<1;1,0>:f {@1,$13}
(W)     mul (16|M0) r184.0<1>:f r184.0<1;1,0>:f r216.0<1;1,0>:f {$10.dst,Compacted}
(W)     mul (16|M0) r186.0<1>:f r186.0<1;1,0>:f r218.0<1;1,0>:f {$11.dst,Compacted}
(W)     mul (16|M0) r188.0<1>:f r188.0<1;1,0>:f r220.0<1;1,0>:f {$12.dst,Compacted}
(W)     mul (16|M0) r190.0<1>:f r190.0<1;1,0>:f r222.0<1;1,0>:f {$13.dst,Compacted}
(W&~f1.1) jmpi Lstore3
// The squares, summed 16 channels together by pairs, then epsilon + the eight sums in order.
(W)     mul (16|M0) r192.0<1>:f r176.0<1;1,0>:f r176.0<1;1,0>:f {F@1,Compacted}
(W)     mul (16|M0) r194.0<1>:f r178.0<1;1,0>:f r178.0<1;1,0>:f {Compacted}
(W)     mul (16|M0) r196.0<1>:f r180.0<1;1,0>:f r180.0<1;1,0>:f {Compacted}
(W)     mul (16|M0) r198.0<1>:f r182.0<1;1,0>:f r182.0<1;1,0>:f {Compacted}
(W)     mul (16|M0) r200.0<1>:f r184.0<1;1,0>:f r184.0<1;1,0>:f {Compacted}
(W)     mul (16|M0) r202.0<1>:f r186.0<1;1,0>:f r186.0<1;1,0>:f {Compacted}
(W)     mul (16|M0) r204.0<1>:f r188.0<1;1,0>:f r188.0<1;1,0>:f {Compacted}
(W)     mul (16|M0) r206.0<1>:f r190.0<1;1,0>:f r190.0<1;1,0>:f {Compacted}
(W)     mov (8|M0) r224.0<1>:ud r192.0<2;1,0>:ud {F@1}
(W)     mov (8|M0) r225.0<1>:ud r192.1<2;1,0>:ud
(W)     mov (8|M0) r226.0<1>:ud r194.0<2;1,0>:ud
(W)     mov (8|M0) r227.0<1>:ud r194.1<2;1,0>:ud
(W)     mov (8|M0) r228.0<1>:ud r196.0<2;1,0>:ud
(W)     mov (8|M0) r229.0<1>:ud r196.1<2;1,0>:ud
(W)     mov (8|M0) r230.0<1>:ud r198.0<2;1,0>:ud
(W)     mov (8|M0) r231.0<1>:ud r198.1<2;1,0>:ud
(W)     mov (8|M0) r232.0<1>:ud r200.0<2;1,0>:ud
(W)     mov (8|M0) r233.0<1>:ud r200.1<2;1,0>:ud
(W)     mov (8|M0) r234.0<1>:ud r202.0<2;1,0>:ud
(W)     mov (8|M0) r235.0<1>:ud r202.1<2;1,0>:ud
(W)     mov (8|M0) r236.0<1>:ud r204.0<2;1,0>:ud
(W)     mov (8|M0) r237.0<1>:ud r204.1<2;1,0>:ud
(W)     mov (8|M0) r238.0<1>:ud r206.0<2;1,0>:ud
(W)     mov (8|M0) r239.0<1>:ud r206.1<2;1,0>:ud
(W)     add (8|M0) r208.0<1>:f r224.0<1;1,0>:f r225.0<1;1,0>:f {I@1,Compacted}
(W)     add (8|M0) r209.0<1>:f r226.0<1;1,0>:f r227.0<1;1,0>:f {Compacted}
(W)     add (8|M0) r210.0<1>:f r228.0<1;1,0>:f r229.0<1;1,0>:f {Compacted}
(W)     add (8|M0) r211.0<1>:f r230.0<1;1,0>:f r231.0<1;1,0>:f {Compacted}
(W)     add (8|M0) r212.0<1>:f r232.0<1;1,0>:f r233.0<1;1,0>:f {Compacted}
(W)     add (8|M0) r213.0<1>:f r234.0<1;1,0>:f r235.0<1;1,0>:f {Compacted}
(W)     add (8|M0) r214.0<1>:f r236.0<1;1,0>:f r237.0<1;1,0>:f {Compacted}
(W)     add (8|M0) r215.0<1>:f r238.0<1;1,0>:f r239.0<1;1,0>:f {Compacted}
(W)     mov (8|M0) r224.0<1>:ud r208.0<2;1,0>:ud {F@1}
(W)     mov (8|M0) r225.0<1>:ud r208.1<2;1,0>:ud
(W)     mov (8|M0) r226.0<1>:ud r210.0<2;1,0>:ud
(W)     mov (8|M0) r227.0<1>:ud r210.1<2;1,0>:ud
(W)     mov (8|M0) r228.0<1>:ud r212.0<2;1,0>:ud
(W)     mov (8|M0) r229.0<1>:ud r212.1<2;1,0>:ud
(W)     mov (8|M0) r230.0<1>:ud r214.0<2;1,0>:ud
(W)     mov (8|M0) r231.0<1>:ud r214.1<2;1,0>:ud
(W)     add (8|M0) r216.0<1>:f r224.0<1;1,0>:f r225.0<1;1,0>:f {I@1,Compacted}
(W)     add (8|M0) r217.0<1>:f r226.0<1;1,0>:f r227.0<1;1,0>:f {Compacted}
(W)     add (8|M0) r218.0<1>:f r228.0<1;1,0>:f r229.0<1;1,0>:f {Compacted}
(W)     add (8|M0) r219.0<1>:f r230.0<1;1,0>:f r231.0<1;1,0>:f {Compacted}
(W)     mov (8|M0) r224.0<1>:ud r216.0<2;1,0>:ud {F@1}
(W)     mov (8|M0) r225.0<1>:ud r216.1<2;1,0>:ud
(W)     mov (8|M0) r226.0<1>:ud r218.0<2;1,0>:ud
(W)     mov (8|M0) r227.0<1>:ud r218.1<2;1,0>:ud
(W)     add (8|M0) r220.0<1>:f r224.0<1;1,0>:f r225.0<1;1,0>:f {I@1,Compacted}
(W)     add (8|M0) r221.0<1>:f r226.0<1;1,0>:f r227.0<1;1,0>:f {Compacted}
(W)     mov (8|M0) r224.0<1>:ud r220.0<2;1,0>:ud {F@1}
(W)     mov (8|M0) r225.0<1>:ud r220.1<2;1,0>:ud
(W)     add (8|M0) r222.0<1>:f r224.0<1;1,0>:f r225.0<1;1,0>:f {I@1,Compacted}
(W)     add (1|M0) r240.0<1>:f r9.1<0;1,0>:f r222.0<0;1,0>:f {F@1,Compacted}
(W)     add (1|M0) r240.0<1>:f r240.0<0;1,0>:f r222.1<0;1,0>:f {F@1,Compacted}
(W)     add (1|M0) r240.0<1>:f r240.0<0;1,0>:f r222.2<0;1,0>:f {F@1,Compacted}
(W)     add (1|M0) r240.0<1>:f r240.0<0;1,0>:f r222.3<0;1,0>:f {F@1,Compacted}
(W)     add (1|M0) r240.0<1>:f r240.0<0;1,0>:f r222.4<0;1,0>:f {F@1,Compacted}
(W)     add (1|M0) r240.0<1>:f r240.0<0;1,0>:f r222.5<0;1,0>:f {F@1,Compacted}
(W)     add (1|M0) r240.0<1>:f r240.0<0;1,0>:f r222.6<0;1,0>:f {F@1,Compacted}
(W)     add (1|M0) r240.0<1>:f r240.0<0;1,0>:f r222.7<0;1,0>:f {F@1,Compacted}
(W)     math.rsqt (1|M0) r241.0<1>:f r240.0<0;1,0>:f {@1,$14}
(W)     mul (16|M0) r176.0<1>:f r176.0<1;1,0>:f r241.0<0;1,0>:f {$14.dst,Compacted}
(W)     mul (16|M0) r178.0<1>:f r178.0<1;1,0>:f r241.0<0;1,0>:f {Compacted}
(W)     mul (16|M0) r180.0<1>:f r180.0<1;1,0>:f r241.0<0;1,0>:f {Compacted}
(W)     mul (16|M0) r182.0<1>:f r182.0<1;1,0>:f r241.0<0;1,0>:f {Compacted}
(W)     mul (16|M0) r184.0<1>:f r184.0<1;1,0>:f r241.0<0;1,0>:f {Compacted}
(W)     mul (16|M0) r186.0<1>:f r186.0<1;1,0>:f r241.0<0;1,0>:f {Compacted}
(W)     mul (16|M0) r188.0<1>:f r188.0<1;1,0>:f r241.0<0;1,0>:f {Compacted}
(W)     mul (16|M0) r190.0<1>:f r190.0<1;1,0>:f r241.0<0;1,0>:f {Compacted}
Lstore3:
(W)     send.ugm (1|M0) null r15 r176:8 0x0 0x0200F584 {A@1,$8}
(W)     send.ugm (1|M0) null r7 r184:8 0x0 0x0200F584 {A@1,$9}
(W&~f0.0) jmpi Lend3
        sync.allrd ($8,$9)
(W)     add (1|M0) r15.0<1>:ud r15.0<0;1,0>:ud r10.3<0;1,0>:ud {Compacted}
(W)     cmp (1|M0) (lt)f0.1 null<1>:ud r15.0<0;1,0>:ud r10.3<0;1,0>:ud {I@1}
(W&f0.1) add (1|M0) r15.1<1>:ud r15.1<0;1,0>:ud 1:w {I@1}
(W)     add (1|M0) r7.0<1>:ud r7.0<0;1,0>:ud r10.3<0;1,0>:ud {Compacted}
(W)     cmp (1|M0) (lt)f0.1 null<1>:ud r7.0<0;1,0>:ud r10.3<0;1,0>:ud {I@1}
(W&f0.1) add (1|M0) r7.1<1>:ud r7.1<0;1,0>:ud 1:w {I@1}
// Input in slot 0, the three before it in slots 3, 2, 1. The next input replaces the oldest once it is read.
Lslot0:
(W)     add (1|M0) r11.3<1>:d r11.3<0;1,0>:d -1:w {Compacted}
(W)     cmp (1|M0) (ne)f0.0 null<1>:d r11.3<0;1,0>:d 0:w {I@1}
        sync.nop null {$0.dst,Compacted}
(W)     mul (16|M0) acc0.0<1>:f r80.0<1;1,0>:f r22.0<1;1,0>:f {A@1,Compacted}
(W)     mul (16|M0) acc2.0<1>:f r82.0<1;1,0>:f r30.0<1;1,0>:f {Compacted}
(W)     mul (16|M0) acc4.0<1>:f r84.0<1;1,0>:f r38.0<1;1,0>:f {Compacted}
(W)     mul (16|M0) acc6.0<1>:f r86.0<1;1,0>:f r46.0<1;1,0>:f {Compacted}
(W)     mad (16|M0) acc0.0<1>:f acc0.0<1;0>:f r20.0<1;0>:f r128.0<1>:f
(W)     mad (16|M0) acc2.0<1>:f acc2.0<1;0>:f r28.0<1;0>:f r130.0<1>:f
(W)     mad (16|M0) acc4.0<1>:f acc4.0<1;0>:f r36.0<1;0>:f r132.0<1>:f
(W)     mad (16|M0) acc6.0<1>:f acc6.0<1;0>:f r44.0<1;0>:f r134.0<1>:f
(W)     mad (16|M0) acc0.0<1>:f acc0.0<1;0>:f r18.0<1;0>:f r112.0<1>:f
(W)     mad (16|M0) acc2.0<1>:f acc2.0<1;0>:f r26.0<1;0>:f r114.0<1>:f
(W)     mad (16|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r116.0<1>:f
(W)     mad (16|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r118.0<1>:f
(W)     mad (16|M0) r176.0<1>:f acc0.0<1;0>:f r16.0<1;0>:f r96.0<1>:f
(W)     mad (16|M0) r178.0<1>:f acc2.0<1;0>:f r24.0<1;0>:f r98.0<1>:f
(W)     mad (16|M0) r180.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r100.0<1>:f
(W)     mad (16|M0) r182.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r102.0<1>:f
(W)     mul (16|M0) r208.0<1>:f r176.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (16|M0) r210.0<1>:f r178.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (16|M0) r212.0<1>:f r180.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (16|M0) r214.0<1>:f r182.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     math.exp (16|M0) r208.0<1>:f r208.0<1;1,0>:f {@1,$10}
(W)     math.exp (16|M0) r210.0<1>:f r210.0<1;1,0>:f {@1,$11}
(W)     math.exp (16|M0) r212.0<1>:f r212.0<1;1,0>:f {@1,$12}
(W)     math.exp (16|M0) r214.0<1>:f r214.0<1;1,0>:f {@1,$13}
        sync.nop null {$1.dst,Compacted}
(W)     mul (16|M0) acc0.0<1>:f r88.0<1;1,0>:f r54.0<1;1,0>:f {A@1,Compacted}
(W)     mul (16|M0) acc2.0<1>:f r90.0<1;1,0>:f r62.0<1;1,0>:f {Compacted}
(W)     mul (16|M0) acc4.0<1>:f r92.0<1;1,0>:f r70.0<1;1,0>:f {Compacted}
(W)     mul (16|M0) acc6.0<1>:f r94.0<1;1,0>:f r78.0<1;1,0>:f {Compacted}
(W)     mad (16|M0) acc0.0<1>:f acc0.0<1;0>:f r52.0<1;0>:f r136.0<1>:f
(W)     mad (16|M0) acc2.0<1>:f acc2.0<1;0>:f r60.0<1;0>:f r138.0<1>:f
(W)     mad (16|M0) acc4.0<1>:f acc4.0<1;0>:f r68.0<1;0>:f r140.0<1>:f
(W)     mad (16|M0) acc6.0<1>:f acc6.0<1;0>:f r76.0<1;0>:f r142.0<1>:f
(W)     mad (16|M0) acc0.0<1>:f acc0.0<1;0>:f r50.0<1;0>:f r120.0<1>:f
(W)     mad (16|M0) acc2.0<1>:f acc2.0<1;0>:f r58.0<1;0>:f r122.0<1>:f
(W)     mad (16|M0) acc4.0<1>:f acc4.0<1;0>:f r66.0<1;0>:f r124.0<1>:f
(W)     mad (16|M0) acc6.0<1>:f acc6.0<1;0>:f r74.0<1;0>:f r126.0<1>:f
(W)     mad (16|M0) r184.0<1>:f acc0.0<1;0>:f r48.0<1;0>:f r104.0<1>:f
(W)     mad (16|M0) r186.0<1>:f acc2.0<1;0>:f r56.0<1;0>:f r106.0<1>:f
(W)     mad (16|M0) r188.0<1>:f acc4.0<1;0>:f r64.0<1;0>:f r108.0<1>:f
(W)     mad (16|M0) r190.0<1>:f acc6.0<1;0>:f r72.0<1;0>:f r110.0<1>:f
(W)     mul (16|M0) r216.0<1>:f r184.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (16|M0) r218.0<1>:f r186.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (16|M0) r220.0<1>:f r188.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (16|M0) r222.0<1>:f r190.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     add (16|M0) r208.0<1>:f r208.0<1;1,0>:f 1.0:f {$10.dst,Compacted}
(W)     add (16|M0) r210.0<1>:f r210.0<1;1,0>:f 1.0:f {$11.dst,Compacted}
(W)     add (16|M0) r212.0<1>:f r212.0<1;1,0>:f 1.0:f {$12.dst,Compacted}
(W)     add (16|M0) r214.0<1>:f r214.0<1;1,0>:f 1.0:f {$13.dst,Compacted}
(W)     math.inv (16|M0) r208.0<1>:f r208.0<1;1,0>:f {@1,$10}
(W)     math.inv (16|M0) r210.0<1>:f r210.0<1;1,0>:f {@1,$11}
(W)     math.inv (16|M0) r212.0<1>:f r212.0<1;1,0>:f {@1,$12}
(W)     math.inv (16|M0) r214.0<1>:f r214.0<1;1,0>:f {@1,$13}
        sync.nop null {F@1,Compacted}
(W&f0.0) send.ugm (1|M0) r96 r13 null:0 0x0 0x0280F580 {A@1,$2}
(W&f0.0) send.ugm (1|M0) r104 r14 null:0 0x0 0x0280F580 {A@1,$3}
        sync.allrd ($2,$3)
(W)     add (1|M0) r13.0<1>:ud r13.0<0;1,0>:ud r10.3<0;1,0>:ud {Compacted}
(W)     cmp (1|M0) (lt)f0.1 null<1>:ud r13.0<0;1,0>:ud r10.3<0;1,0>:ud {I@1}
(W&f0.1) add (1|M0) r13.1<1>:ud r13.1<0;1,0>:ud 1:w {I@1}
(W)     add (1|M0) r14.0<1>:ud r14.0<0;1,0>:ud r10.3<0;1,0>:ud {Compacted}
(W)     cmp (1|M0) (lt)f0.1 null<1>:ud r14.0<0;1,0>:ud r10.3<0;1,0>:ud {I@1}
(W&f0.1) add (1|M0) r14.1<1>:ud r14.1<0;1,0>:ud 1:w {I@1}
(W)     mul (16|M0) r176.0<1>:f r176.0<1;1,0>:f r208.0<1;1,0>:f {$10.dst,Compacted}
(W)     mul (16|M0) r178.0<1>:f r178.0<1;1,0>:f r210.0<1;1,0>:f {$11.dst,Compacted}
(W)     mul (16|M0) r180.0<1>:f r180.0<1;1,0>:f r212.0<1;1,0>:f {$12.dst,Compacted}
(W)     mul (16|M0) r182.0<1>:f r182.0<1;1,0>:f r214.0<1;1,0>:f {$13.dst,Compacted}
(W)     math.exp (16|M0) r216.0<1>:f r216.0<1;1,0>:f {@1,$10}
(W)     math.exp (16|M0) r218.0<1>:f r218.0<1;1,0>:f {@1,$11}
(W)     math.exp (16|M0) r220.0<1>:f r220.0<1;1,0>:f {@1,$12}
(W)     math.exp (16|M0) r222.0<1>:f r222.0<1;1,0>:f {@1,$13}
(W)     add (16|M0) r216.0<1>:f r216.0<1;1,0>:f 1.0:f {$10.dst,Compacted}
(W)     add (16|M0) r218.0<1>:f r218.0<1;1,0>:f 1.0:f {$11.dst,Compacted}
(W)     add (16|M0) r220.0<1>:f r220.0<1;1,0>:f 1.0:f {$12.dst,Compacted}
(W)     add (16|M0) r222.0<1>:f r222.0<1;1,0>:f 1.0:f {$13.dst,Compacted}
(W)     math.inv (16|M0) r216.0<1>:f r216.0<1;1,0>:f {@1,$10}
(W)     math.inv (16|M0) r218.0<1>:f r218.0<1;1,0>:f {@1,$11}
(W)     math.inv (16|M0) r220.0<1>:f r220.0<1;1,0>:f {@1,$12}
(W)     math.inv (16|M0) r222.0<1>:f r222.0<1;1,0>:f {@1,$13}
(W)     mul (16|M0) r184.0<1>:f r184.0<1;1,0>:f r216.0<1;1,0>:f {$10.dst,Compacted}
(W)     mul (16|M0) r186.0<1>:f r186.0<1;1,0>:f r218.0<1;1,0>:f {$11.dst,Compacted}
(W)     mul (16|M0) r188.0<1>:f r188.0<1;1,0>:f r220.0<1;1,0>:f {$12.dst,Compacted}
(W)     mul (16|M0) r190.0<1>:f r190.0<1;1,0>:f r222.0<1;1,0>:f {$13.dst,Compacted}
(W&~f1.1) jmpi Lstore0
// The squares, summed 16 channels together by pairs, then epsilon + the eight sums in order.
(W)     mul (16|M0) r192.0<1>:f r176.0<1;1,0>:f r176.0<1;1,0>:f {F@1,Compacted}
(W)     mul (16|M0) r194.0<1>:f r178.0<1;1,0>:f r178.0<1;1,0>:f {Compacted}
(W)     mul (16|M0) r196.0<1>:f r180.0<1;1,0>:f r180.0<1;1,0>:f {Compacted}
(W)     mul (16|M0) r198.0<1>:f r182.0<1;1,0>:f r182.0<1;1,0>:f {Compacted}
(W)     mul (16|M0) r200.0<1>:f r184.0<1;1,0>:f r184.0<1;1,0>:f {Compacted}
(W)     mul (16|M0) r202.0<1>:f r186.0<1;1,0>:f r186.0<1;1,0>:f {Compacted}
(W)     mul (16|M0) r204.0<1>:f r188.0<1;1,0>:f r188.0<1;1,0>:f {Compacted}
(W)     mul (16|M0) r206.0<1>:f r190.0<1;1,0>:f r190.0<1;1,0>:f {Compacted}
(W)     mov (8|M0) r224.0<1>:ud r192.0<2;1,0>:ud {F@1}
(W)     mov (8|M0) r225.0<1>:ud r192.1<2;1,0>:ud
(W)     mov (8|M0) r226.0<1>:ud r194.0<2;1,0>:ud
(W)     mov (8|M0) r227.0<1>:ud r194.1<2;1,0>:ud
(W)     mov (8|M0) r228.0<1>:ud r196.0<2;1,0>:ud
(W)     mov (8|M0) r229.0<1>:ud r196.1<2;1,0>:ud
(W)     mov (8|M0) r230.0<1>:ud r198.0<2;1,0>:ud
(W)     mov (8|M0) r231.0<1>:ud r198.1<2;1,0>:ud
(W)     mov (8|M0) r232.0<1>:ud r200.0<2;1,0>:ud
(W)     mov (8|M0) r233.0<1>:ud r200.1<2;1,0>:ud
(W)     mov (8|M0) r234.0<1>:ud r202.0<2;1,0>:ud
(W)     mov (8|M0) r235.0<1>:ud r202.1<2;1,0>:ud
(W)     mov (8|M0) r236.0<1>:ud r204.0<2;1,0>:ud
(W)     mov (8|M0) r237.0<1>:ud r204.1<2;1,0>:ud
(W)     mov (8|M0) r238.0<1>:ud r206.0<2;1,0>:ud
(W)     mov (8|M0) r239.0<1>:ud r206.1<2;1,0>:ud
(W)     add (8|M0) r208.0<1>:f r224.0<1;1,0>:f r225.0<1;1,0>:f {I@1,Compacted}
(W)     add (8|M0) r209.0<1>:f r226.0<1;1,0>:f r227.0<1;1,0>:f {Compacted}
(W)     add (8|M0) r210.0<1>:f r228.0<1;1,0>:f r229.0<1;1,0>:f {Compacted}
(W)     add (8|M0) r211.0<1>:f r230.0<1;1,0>:f r231.0<1;1,0>:f {Compacted}
(W)     add (8|M0) r212.0<1>:f r232.0<1;1,0>:f r233.0<1;1,0>:f {Compacted}
(W)     add (8|M0) r213.0<1>:f r234.0<1;1,0>:f r235.0<1;1,0>:f {Compacted}
(W)     add (8|M0) r214.0<1>:f r236.0<1;1,0>:f r237.0<1;1,0>:f {Compacted}
(W)     add (8|M0) r215.0<1>:f r238.0<1;1,0>:f r239.0<1;1,0>:f {Compacted}
(W)     mov (8|M0) r224.0<1>:ud r208.0<2;1,0>:ud {F@1}
(W)     mov (8|M0) r225.0<1>:ud r208.1<2;1,0>:ud
(W)     mov (8|M0) r226.0<1>:ud r210.0<2;1,0>:ud
(W)     mov (8|M0) r227.0<1>:ud r210.1<2;1,0>:ud
(W)     mov (8|M0) r228.0<1>:ud r212.0<2;1,0>:ud
(W)     mov (8|M0) r229.0<1>:ud r212.1<2;1,0>:ud
(W)     mov (8|M0) r230.0<1>:ud r214.0<2;1,0>:ud
(W)     mov (8|M0) r231.0<1>:ud r214.1<2;1,0>:ud
(W)     add (8|M0) r216.0<1>:f r224.0<1;1,0>:f r225.0<1;1,0>:f {I@1,Compacted}
(W)     add (8|M0) r217.0<1>:f r226.0<1;1,0>:f r227.0<1;1,0>:f {Compacted}
(W)     add (8|M0) r218.0<1>:f r228.0<1;1,0>:f r229.0<1;1,0>:f {Compacted}
(W)     add (8|M0) r219.0<1>:f r230.0<1;1,0>:f r231.0<1;1,0>:f {Compacted}
(W)     mov (8|M0) r224.0<1>:ud r216.0<2;1,0>:ud {F@1}
(W)     mov (8|M0) r225.0<1>:ud r216.1<2;1,0>:ud
(W)     mov (8|M0) r226.0<1>:ud r218.0<2;1,0>:ud
(W)     mov (8|M0) r227.0<1>:ud r218.1<2;1,0>:ud
(W)     add (8|M0) r220.0<1>:f r224.0<1;1,0>:f r225.0<1;1,0>:f {I@1,Compacted}
(W)     add (8|M0) r221.0<1>:f r226.0<1;1,0>:f r227.0<1;1,0>:f {Compacted}
(W)     mov (8|M0) r224.0<1>:ud r220.0<2;1,0>:ud {F@1}
(W)     mov (8|M0) r225.0<1>:ud r220.1<2;1,0>:ud
(W)     add (8|M0) r222.0<1>:f r224.0<1;1,0>:f r225.0<1;1,0>:f {I@1,Compacted}
(W)     add (1|M0) r240.0<1>:f r9.1<0;1,0>:f r222.0<0;1,0>:f {F@1,Compacted}
(W)     add (1|M0) r240.0<1>:f r240.0<0;1,0>:f r222.1<0;1,0>:f {F@1,Compacted}
(W)     add (1|M0) r240.0<1>:f r240.0<0;1,0>:f r222.2<0;1,0>:f {F@1,Compacted}
(W)     add (1|M0) r240.0<1>:f r240.0<0;1,0>:f r222.3<0;1,0>:f {F@1,Compacted}
(W)     add (1|M0) r240.0<1>:f r240.0<0;1,0>:f r222.4<0;1,0>:f {F@1,Compacted}
(W)     add (1|M0) r240.0<1>:f r240.0<0;1,0>:f r222.5<0;1,0>:f {F@1,Compacted}
(W)     add (1|M0) r240.0<1>:f r240.0<0;1,0>:f r222.6<0;1,0>:f {F@1,Compacted}
(W)     add (1|M0) r240.0<1>:f r240.0<0;1,0>:f r222.7<0;1,0>:f {F@1,Compacted}
(W)     math.rsqt (1|M0) r241.0<1>:f r240.0<0;1,0>:f {@1,$14}
(W)     mul (16|M0) r176.0<1>:f r176.0<1;1,0>:f r241.0<0;1,0>:f {$14.dst,Compacted}
(W)     mul (16|M0) r178.0<1>:f r178.0<1;1,0>:f r241.0<0;1,0>:f {Compacted}
(W)     mul (16|M0) r180.0<1>:f r180.0<1;1,0>:f r241.0<0;1,0>:f {Compacted}
(W)     mul (16|M0) r182.0<1>:f r182.0<1;1,0>:f r241.0<0;1,0>:f {Compacted}
(W)     mul (16|M0) r184.0<1>:f r184.0<1;1,0>:f r241.0<0;1,0>:f {Compacted}
(W)     mul (16|M0) r186.0<1>:f r186.0<1;1,0>:f r241.0<0;1,0>:f {Compacted}
(W)     mul (16|M0) r188.0<1>:f r188.0<1;1,0>:f r241.0<0;1,0>:f {Compacted}
(W)     mul (16|M0) r190.0<1>:f r190.0<1;1,0>:f r241.0<0;1,0>:f {Compacted}
Lstore0:
(W)     send.ugm (1|M0) null r15 r176:8 0x0 0x0200F584 {A@1,$8}
(W)     send.ugm (1|M0) null r7 r184:8 0x0 0x0200F584 {A@1,$9}
(W&~f0.0) jmpi Lend0
        sync.allrd ($8,$9)
(W)     add (1|M0) r15.0<1>:ud r15.0<0;1,0>:ud r10.3<0;1,0>:ud {Compacted}
(W)     cmp (1|M0) (lt)f0.1 null<1>:ud r15.0<0;1,0>:ud r10.3<0;1,0>:ud {I@1}
(W&f0.1) add (1|M0) r15.1<1>:ud r15.1<0;1,0>:ud 1:w {I@1}
(W)     add (1|M0) r7.0<1>:ud r7.0<0;1,0>:ud r10.3<0;1,0>:ud {Compacted}
(W)     cmp (1|M0) (lt)f0.1 null<1>:ud r7.0<0;1,0>:ud r10.3<0;1,0>:ud {I@1}
(W&f0.1) add (1|M0) r7.1<1>:ud r7.1<0;1,0>:ud 1:w {I@1}
// Input in slot 1, the three before it in slots 0, 3, 2. The next input replaces the oldest once it is read.
Lslot1:
(W)     add (1|M0) r11.3<1>:d r11.3<0;1,0>:d -1:w {Compacted}
(W)     cmp (1|M0) (ne)f0.0 null<1>:d r11.3<0;1,0>:d 0:w {I@1}
        sync.nop null {$2.dst,Compacted}
(W)     mul (16|M0) acc0.0<1>:f r96.0<1;1,0>:f r22.0<1;1,0>:f {A@1,Compacted}
(W)     mul (16|M0) acc2.0<1>:f r98.0<1;1,0>:f r30.0<1;1,0>:f {Compacted}
(W)     mul (16|M0) acc4.0<1>:f r100.0<1;1,0>:f r38.0<1;1,0>:f {Compacted}
(W)     mul (16|M0) acc6.0<1>:f r102.0<1;1,0>:f r46.0<1;1,0>:f {Compacted}
(W)     mad (16|M0) acc0.0<1>:f acc0.0<1;0>:f r20.0<1;0>:f r80.0<1>:f
(W)     mad (16|M0) acc2.0<1>:f acc2.0<1;0>:f r28.0<1;0>:f r82.0<1>:f
(W)     mad (16|M0) acc4.0<1>:f acc4.0<1;0>:f r36.0<1;0>:f r84.0<1>:f
(W)     mad (16|M0) acc6.0<1>:f acc6.0<1;0>:f r44.0<1;0>:f r86.0<1>:f
(W)     mad (16|M0) acc0.0<1>:f acc0.0<1;0>:f r18.0<1;0>:f r128.0<1>:f
(W)     mad (16|M0) acc2.0<1>:f acc2.0<1;0>:f r26.0<1;0>:f r130.0<1>:f
(W)     mad (16|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r132.0<1>:f
(W)     mad (16|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r134.0<1>:f
(W)     mad (16|M0) r176.0<1>:f acc0.0<1;0>:f r16.0<1;0>:f r112.0<1>:f
(W)     mad (16|M0) r178.0<1>:f acc2.0<1;0>:f r24.0<1;0>:f r114.0<1>:f
(W)     mad (16|M0) r180.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r116.0<1>:f
(W)     mad (16|M0) r182.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r118.0<1>:f
(W)     mul (16|M0) r208.0<1>:f r176.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (16|M0) r210.0<1>:f r178.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (16|M0) r212.0<1>:f r180.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (16|M0) r214.0<1>:f r182.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     math.exp (16|M0) r208.0<1>:f r208.0<1;1,0>:f {@1,$10}
(W)     math.exp (16|M0) r210.0<1>:f r210.0<1;1,0>:f {@1,$11}
(W)     math.exp (16|M0) r212.0<1>:f r212.0<1;1,0>:f {@1,$12}
(W)     math.exp (16|M0) r214.0<1>:f r214.0<1;1,0>:f {@1,$13}
        sync.nop null {$3.dst,Compacted}
(W)     mul (16|M0) acc0.0<1>:f r104.0<1;1,0>:f r54.0<1;1,0>:f {A@1,Compacted}
(W)     mul (16|M0) acc2.0<1>:f r106.0<1;1,0>:f r62.0<1;1,0>:f {Compacted}
(W)     mul (16|M0) acc4.0<1>:f r108.0<1;1,0>:f r70.0<1;1,0>:f {Compacted}
(W)     mul (16|M0) acc6.0<1>:f r110.0<1;1,0>:f r78.0<1;1,0>:f {Compacted}
(W)     mad (16|M0) acc0.0<1>:f acc0.0<1;0>:f r52.0<1;0>:f r88.0<1>:f
(W)     mad (16|M0) acc2.0<1>:f acc2.0<1;0>:f r60.0<1;0>:f r90.0<1>:f
(W)     mad (16|M0) acc4.0<1>:f acc4.0<1;0>:f r68.0<1;0>:f r92.0<1>:f
(W)     mad (16|M0) acc6.0<1>:f acc6.0<1;0>:f r76.0<1;0>:f r94.0<1>:f
(W)     mad (16|M0) acc0.0<1>:f acc0.0<1;0>:f r50.0<1;0>:f r136.0<1>:f
(W)     mad (16|M0) acc2.0<1>:f acc2.0<1;0>:f r58.0<1;0>:f r138.0<1>:f
(W)     mad (16|M0) acc4.0<1>:f acc4.0<1;0>:f r66.0<1;0>:f r140.0<1>:f
(W)     mad (16|M0) acc6.0<1>:f acc6.0<1;0>:f r74.0<1;0>:f r142.0<1>:f
(W)     mad (16|M0) r184.0<1>:f acc0.0<1;0>:f r48.0<1;0>:f r120.0<1>:f
(W)     mad (16|M0) r186.0<1>:f acc2.0<1;0>:f r56.0<1;0>:f r122.0<1>:f
(W)     mad (16|M0) r188.0<1>:f acc4.0<1;0>:f r64.0<1;0>:f r124.0<1>:f
(W)     mad (16|M0) r190.0<1>:f acc6.0<1;0>:f r72.0<1;0>:f r126.0<1>:f
(W)     mul (16|M0) r216.0<1>:f r184.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (16|M0) r218.0<1>:f r186.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (16|M0) r220.0<1>:f r188.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (16|M0) r222.0<1>:f r190.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     add (16|M0) r208.0<1>:f r208.0<1;1,0>:f 1.0:f {$10.dst,Compacted}
(W)     add (16|M0) r210.0<1>:f r210.0<1;1,0>:f 1.0:f {$11.dst,Compacted}
(W)     add (16|M0) r212.0<1>:f r212.0<1;1,0>:f 1.0:f {$12.dst,Compacted}
(W)     add (16|M0) r214.0<1>:f r214.0<1;1,0>:f 1.0:f {$13.dst,Compacted}
(W)     math.inv (16|M0) r208.0<1>:f r208.0<1;1,0>:f {@1,$10}
(W)     math.inv (16|M0) r210.0<1>:f r210.0<1;1,0>:f {@1,$11}
(W)     math.inv (16|M0) r212.0<1>:f r212.0<1;1,0>:f {@1,$12}
(W)     math.inv (16|M0) r214.0<1>:f r214.0<1;1,0>:f {@1,$13}
        sync.nop null {F@1,Compacted}
(W&f0.0) send.ugm (1|M0) r112 r13 null:0 0x0 0x0280F580 {A@1,$4}
(W&f0.0) send.ugm (1|M0) r120 r14 null:0 0x0 0x0280F580 {A@1,$5}
        sync.allrd ($4,$5)
(W)     add (1|M0) r13.0<1>:ud r13.0<0;1,0>:ud r10.3<0;1,0>:ud {Compacted}
(W)     cmp (1|M0) (lt)f0.1 null<1>:ud r13.0<0;1,0>:ud r10.3<0;1,0>:ud {I@1}
(W&f0.1) add (1|M0) r13.1<1>:ud r13.1<0;1,0>:ud 1:w {I@1}
(W)     add (1|M0) r14.0<1>:ud r14.0<0;1,0>:ud r10.3<0;1,0>:ud {Compacted}
(W)     cmp (1|M0) (lt)f0.1 null<1>:ud r14.0<0;1,0>:ud r10.3<0;1,0>:ud {I@1}
(W&f0.1) add (1|M0) r14.1<1>:ud r14.1<0;1,0>:ud 1:w {I@1}
(W)     mul (16|M0) r176.0<1>:f r176.0<1;1,0>:f r208.0<1;1,0>:f {$10.dst,Compacted}
(W)     mul (16|M0) r178.0<1>:f r178.0<1;1,0>:f r210.0<1;1,0>:f {$11.dst,Compacted}
(W)     mul (16|M0) r180.0<1>:f r180.0<1;1,0>:f r212.0<1;1,0>:f {$12.dst,Compacted}
(W)     mul (16|M0) r182.0<1>:f r182.0<1;1,0>:f r214.0<1;1,0>:f {$13.dst,Compacted}
(W)     math.exp (16|M0) r216.0<1>:f r216.0<1;1,0>:f {@1,$10}
(W)     math.exp (16|M0) r218.0<1>:f r218.0<1;1,0>:f {@1,$11}
(W)     math.exp (16|M0) r220.0<1>:f r220.0<1;1,0>:f {@1,$12}
(W)     math.exp (16|M0) r222.0<1>:f r222.0<1;1,0>:f {@1,$13}
(W)     add (16|M0) r216.0<1>:f r216.0<1;1,0>:f 1.0:f {$10.dst,Compacted}
(W)     add (16|M0) r218.0<1>:f r218.0<1;1,0>:f 1.0:f {$11.dst,Compacted}
(W)     add (16|M0) r220.0<1>:f r220.0<1;1,0>:f 1.0:f {$12.dst,Compacted}
(W)     add (16|M0) r222.0<1>:f r222.0<1;1,0>:f 1.0:f {$13.dst,Compacted}
(W)     math.inv (16|M0) r216.0<1>:f r216.0<1;1,0>:f {@1,$10}
(W)     math.inv (16|M0) r218.0<1>:f r218.0<1;1,0>:f {@1,$11}
(W)     math.inv (16|M0) r220.0<1>:f r220.0<1;1,0>:f {@1,$12}
(W)     math.inv (16|M0) r222.0<1>:f r222.0<1;1,0>:f {@1,$13}
(W)     mul (16|M0) r184.0<1>:f r184.0<1;1,0>:f r216.0<1;1,0>:f {$10.dst,Compacted}
(W)     mul (16|M0) r186.0<1>:f r186.0<1;1,0>:f r218.0<1;1,0>:f {$11.dst,Compacted}
(W)     mul (16|M0) r188.0<1>:f r188.0<1;1,0>:f r220.0<1;1,0>:f {$12.dst,Compacted}
(W)     mul (16|M0) r190.0<1>:f r190.0<1;1,0>:f r222.0<1;1,0>:f {$13.dst,Compacted}
(W&~f1.1) jmpi Lstore1
// The squares, summed 16 channels together by pairs, then epsilon + the eight sums in order.
(W)     mul (16|M0) r192.0<1>:f r176.0<1;1,0>:f r176.0<1;1,0>:f {F@1,Compacted}
(W)     mul (16|M0) r194.0<1>:f r178.0<1;1,0>:f r178.0<1;1,0>:f {Compacted}
(W)     mul (16|M0) r196.0<1>:f r180.0<1;1,0>:f r180.0<1;1,0>:f {Compacted}
(W)     mul (16|M0) r198.0<1>:f r182.0<1;1,0>:f r182.0<1;1,0>:f {Compacted}
(W)     mul (16|M0) r200.0<1>:f r184.0<1;1,0>:f r184.0<1;1,0>:f {Compacted}
(W)     mul (16|M0) r202.0<1>:f r186.0<1;1,0>:f r186.0<1;1,0>:f {Compacted}
(W)     mul (16|M0) r204.0<1>:f r188.0<1;1,0>:f r188.0<1;1,0>:f {Compacted}
(W)     mul (16|M0) r206.0<1>:f r190.0<1;1,0>:f r190.0<1;1,0>:f {Compacted}
(W)     mov (8|M0) r224.0<1>:ud r192.0<2;1,0>:ud {F@1}
(W)     mov (8|M0) r225.0<1>:ud r192.1<2;1,0>:ud
(W)     mov (8|M0) r226.0<1>:ud r194.0<2;1,0>:ud
(W)     mov (8|M0) r227.0<1>:ud r194.1<2;1,0>:ud
(W)     mov (8|M0) r228.0<1>:ud r196.0<2;1,0>:ud
(W)     mov (8|M0) r229.0<1>:ud r196.1<2;1,0>:ud
(W)     mov (8|M0) r230.0<1>:ud r198.0<2;1,0>:ud
(W)     mov (8|M0) r231.0<1>:ud r198.1<2;1,0>:ud
(W)     mov (8|M0) r232.0<1>:ud r200.0<2;1,0>:ud
(W)     mov (8|M0) r233.0<1>:ud r200.1<2;1,0>:ud
(W)     mov (8|M0) r234.0<1>:ud r202.0<2;1,0>:ud
(W)     mov (8|M0) r235.0<1>:ud r202.1<2;1,0>:ud
(W)     mov (8|M0) r236.0<1>:ud r204.0<2;1,0>:ud
(W)     mov (8|M0) r237.0<1>:ud r204.1<2;1,0>:ud
(W)     mov (8|M0) r238.0<1>:ud r206.0<2;1,0>:ud
(W)     mov (8|M0) r239.0<1>:ud r206.1<2;1,0>:ud
(W)     add (8|M0) r208.0<1>:f r224.0<1;1,0>:f r225.0<1;1,0>:f {I@1,Compacted}
(W)     add (8|M0) r209.0<1>:f r226.0<1;1,0>:f r227.0<1;1,0>:f {Compacted}
(W)     add (8|M0) r210.0<1>:f r228.0<1;1,0>:f r229.0<1;1,0>:f {Compacted}
(W)     add (8|M0) r211.0<1>:f r230.0<1;1,0>:f r231.0<1;1,0>:f {Compacted}
(W)     add (8|M0) r212.0<1>:f r232.0<1;1,0>:f r233.0<1;1,0>:f {Compacted}
(W)     add (8|M0) r213.0<1>:f r234.0<1;1,0>:f r235.0<1;1,0>:f {Compacted}
(W)     add (8|M0) r214.0<1>:f r236.0<1;1,0>:f r237.0<1;1,0>:f {Compacted}
(W)     add (8|M0) r215.0<1>:f r238.0<1;1,0>:f r239.0<1;1,0>:f {Compacted}
(W)     mov (8|M0) r224.0<1>:ud r208.0<2;1,0>:ud {F@1}
(W)     mov (8|M0) r225.0<1>:ud r208.1<2;1,0>:ud
(W)     mov (8|M0) r226.0<1>:ud r210.0<2;1,0>:ud
(W)     mov (8|M0) r227.0<1>:ud r210.1<2;1,0>:ud
(W)     mov (8|M0) r228.0<1>:ud r212.0<2;1,0>:ud
(W)     mov (8|M0) r229.0<1>:ud r212.1<2;1,0>:ud
(W)     mov (8|M0) r230.0<1>:ud r214.0<2;1,0>:ud
(W)     mov (8|M0) r231.0<1>:ud r214.1<2;1,0>:ud
(W)     add (8|M0) r216.0<1>:f r224.0<1;1,0>:f r225.0<1;1,0>:f {I@1,Compacted}
(W)     add (8|M0) r217.0<1>:f r226.0<1;1,0>:f r227.0<1;1,0>:f {Compacted}
(W)     add (8|M0) r218.0<1>:f r228.0<1;1,0>:f r229.0<1;1,0>:f {Compacted}
(W)     add (8|M0) r219.0<1>:f r230.0<1;1,0>:f r231.0<1;1,0>:f {Compacted}
(W)     mov (8|M0) r224.0<1>:ud r216.0<2;1,0>:ud {F@1}
(W)     mov (8|M0) r225.0<1>:ud r216.1<2;1,0>:ud
(W)     mov (8|M0) r226.0<1>:ud r218.0<2;1,0>:ud
(W)     mov (8|M0) r227.0<1>:ud r218.1<2;1,0>:ud
(W)     add (8|M0) r220.0<1>:f r224.0<1;1,0>:f r225.0<1;1,0>:f {I@1,Compacted}
(W)     add (8|M0) r221.0<1>:f r226.0<1;1,0>:f r227.0<1;1,0>:f {Compacted}
(W)     mov (8|M0) r224.0<1>:ud r220.0<2;1,0>:ud {F@1}
(W)     mov (8|M0) r225.0<1>:ud r220.1<2;1,0>:ud
(W)     add (8|M0) r222.0<1>:f r224.0<1;1,0>:f r225.0<1;1,0>:f {I@1,Compacted}
(W)     add (1|M0) r240.0<1>:f r9.1<0;1,0>:f r222.0<0;1,0>:f {F@1,Compacted}
(W)     add (1|M0) r240.0<1>:f r240.0<0;1,0>:f r222.1<0;1,0>:f {F@1,Compacted}
(W)     add (1|M0) r240.0<1>:f r240.0<0;1,0>:f r222.2<0;1,0>:f {F@1,Compacted}
(W)     add (1|M0) r240.0<1>:f r240.0<0;1,0>:f r222.3<0;1,0>:f {F@1,Compacted}
(W)     add (1|M0) r240.0<1>:f r240.0<0;1,0>:f r222.4<0;1,0>:f {F@1,Compacted}
(W)     add (1|M0) r240.0<1>:f r240.0<0;1,0>:f r222.5<0;1,0>:f {F@1,Compacted}
(W)     add (1|M0) r240.0<1>:f r240.0<0;1,0>:f r222.6<0;1,0>:f {F@1,Compacted}
(W)     add (1|M0) r240.0<1>:f r240.0<0;1,0>:f r222.7<0;1,0>:f {F@1,Compacted}
(W)     math.rsqt (1|M0) r241.0<1>:f r240.0<0;1,0>:f {@1,$14}
(W)     mul (16|M0) r176.0<1>:f r176.0<1;1,0>:f r241.0<0;1,0>:f {$14.dst,Compacted}
(W)     mul (16|M0) r178.0<1>:f r178.0<1;1,0>:f r241.0<0;1,0>:f {Compacted}
(W)     mul (16|M0) r180.0<1>:f r180.0<1;1,0>:f r241.0<0;1,0>:f {Compacted}
(W)     mul (16|M0) r182.0<1>:f r182.0<1;1,0>:f r241.0<0;1,0>:f {Compacted}
(W)     mul (16|M0) r184.0<1>:f r184.0<1;1,0>:f r241.0<0;1,0>:f {Compacted}
(W)     mul (16|M0) r186.0<1>:f r186.0<1;1,0>:f r241.0<0;1,0>:f {Compacted}
(W)     mul (16|M0) r188.0<1>:f r188.0<1;1,0>:f r241.0<0;1,0>:f {Compacted}
(W)     mul (16|M0) r190.0<1>:f r190.0<1;1,0>:f r241.0<0;1,0>:f {Compacted}
Lstore1:
(W)     send.ugm (1|M0) null r15 r176:8 0x0 0x0200F584 {A@1,$8}
(W)     send.ugm (1|M0) null r7 r184:8 0x0 0x0200F584 {A@1,$9}
(W&~f0.0) jmpi Lend1
        sync.allrd ($8,$9)
(W)     add (1|M0) r15.0<1>:ud r15.0<0;1,0>:ud r10.3<0;1,0>:ud {Compacted}
(W)     cmp (1|M0) (lt)f0.1 null<1>:ud r15.0<0;1,0>:ud r10.3<0;1,0>:ud {I@1}
(W&f0.1) add (1|M0) r15.1<1>:ud r15.1<0;1,0>:ud 1:w {I@1}
(W)     add (1|M0) r7.0<1>:ud r7.0<0;1,0>:ud r10.3<0;1,0>:ud {Compacted}
(W)     cmp (1|M0) (lt)f0.1 null<1>:ud r7.0<0;1,0>:ud r10.3<0;1,0>:ud {I@1}
(W&f0.1) add (1|M0) r7.1<1>:ud r7.1<0;1,0>:ud 1:w {I@1}
// Input in slot 2, the three before it in slots 1, 0, 3. The next input replaces the oldest once it is read.
Lslot2:
(W)     add (1|M0) r11.3<1>:d r11.3<0;1,0>:d -1:w {Compacted}
(W)     cmp (1|M0) (ne)f0.0 null<1>:d r11.3<0;1,0>:d 0:w {I@1}
        sync.nop null {$4.dst,Compacted}
(W)     mul (16|M0) acc0.0<1>:f r112.0<1;1,0>:f r22.0<1;1,0>:f {A@1,Compacted}
(W)     mul (16|M0) acc2.0<1>:f r114.0<1;1,0>:f r30.0<1;1,0>:f {Compacted}
(W)     mul (16|M0) acc4.0<1>:f r116.0<1;1,0>:f r38.0<1;1,0>:f {Compacted}
(W)     mul (16|M0) acc6.0<1>:f r118.0<1;1,0>:f r46.0<1;1,0>:f {Compacted}
(W)     mad (16|M0) acc0.0<1>:f acc0.0<1;0>:f r20.0<1;0>:f r96.0<1>:f
(W)     mad (16|M0) acc2.0<1>:f acc2.0<1;0>:f r28.0<1;0>:f r98.0<1>:f
(W)     mad (16|M0) acc4.0<1>:f acc4.0<1;0>:f r36.0<1;0>:f r100.0<1>:f
(W)     mad (16|M0) acc6.0<1>:f acc6.0<1;0>:f r44.0<1;0>:f r102.0<1>:f
(W)     mad (16|M0) acc0.0<1>:f acc0.0<1;0>:f r18.0<1;0>:f r80.0<1>:f
(W)     mad (16|M0) acc2.0<1>:f acc2.0<1;0>:f r26.0<1;0>:f r82.0<1>:f
(W)     mad (16|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r84.0<1>:f
(W)     mad (16|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r86.0<1>:f
(W)     mad (16|M0) r176.0<1>:f acc0.0<1;0>:f r16.0<1;0>:f r128.0<1>:f
(W)     mad (16|M0) r178.0<1>:f acc2.0<1;0>:f r24.0<1;0>:f r130.0<1>:f
(W)     mad (16|M0) r180.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r132.0<1>:f
(W)     mad (16|M0) r182.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r134.0<1>:f
(W)     mul (16|M0) r208.0<1>:f r176.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (16|M0) r210.0<1>:f r178.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (16|M0) r212.0<1>:f r180.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (16|M0) r214.0<1>:f r182.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     math.exp (16|M0) r208.0<1>:f r208.0<1;1,0>:f {@1,$10}
(W)     math.exp (16|M0) r210.0<1>:f r210.0<1;1,0>:f {@1,$11}
(W)     math.exp (16|M0) r212.0<1>:f r212.0<1;1,0>:f {@1,$12}
(W)     math.exp (16|M0) r214.0<1>:f r214.0<1;1,0>:f {@1,$13}
        sync.nop null {$5.dst,Compacted}
(W)     mul (16|M0) acc0.0<1>:f r120.0<1;1,0>:f r54.0<1;1,0>:f {A@1,Compacted}
(W)     mul (16|M0) acc2.0<1>:f r122.0<1;1,0>:f r62.0<1;1,0>:f {Compacted}
(W)     mul (16|M0) acc4.0<1>:f r124.0<1;1,0>:f r70.0<1;1,0>:f {Compacted}
(W)     mul (16|M0) acc6.0<1>:f r126.0<1;1,0>:f r78.0<1;1,0>:f {Compacted}
(W)     mad (16|M0) acc0.0<1>:f acc0.0<1;0>:f r52.0<1;0>:f r104.0<1>:f
(W)     mad (16|M0) acc2.0<1>:f acc2.0<1;0>:f r60.0<1;0>:f r106.0<1>:f
(W)     mad (16|M0) acc4.0<1>:f acc4.0<1;0>:f r68.0<1;0>:f r108.0<1>:f
(W)     mad (16|M0) acc6.0<1>:f acc6.0<1;0>:f r76.0<1;0>:f r110.0<1>:f
(W)     mad (16|M0) acc0.0<1>:f acc0.0<1;0>:f r50.0<1;0>:f r88.0<1>:f
(W)     mad (16|M0) acc2.0<1>:f acc2.0<1;0>:f r58.0<1;0>:f r90.0<1>:f
(W)     mad (16|M0) acc4.0<1>:f acc4.0<1;0>:f r66.0<1;0>:f r92.0<1>:f
(W)     mad (16|M0) acc6.0<1>:f acc6.0<1;0>:f r74.0<1;0>:f r94.0<1>:f
(W)     mad (16|M0) r184.0<1>:f acc0.0<1;0>:f r48.0<1;0>:f r136.0<1>:f
(W)     mad (16|M0) r186.0<1>:f acc2.0<1;0>:f r56.0<1;0>:f r138.0<1>:f
(W)     mad (16|M0) r188.0<1>:f acc4.0<1;0>:f r64.0<1;0>:f r140.0<1>:f
(W)     mad (16|M0) r190.0<1>:f acc6.0<1;0>:f r72.0<1;0>:f r142.0<1>:f
(W)     mul (16|M0) r216.0<1>:f r184.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (16|M0) r218.0<1>:f r186.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (16|M0) r220.0<1>:f r188.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     mul (16|M0) r222.0<1>:f r190.0<1;1,0>:f -1.442695e+00:f {F@4}
(W)     add (16|M0) r208.0<1>:f r208.0<1;1,0>:f 1.0:f {$10.dst,Compacted}
(W)     add (16|M0) r210.0<1>:f r210.0<1;1,0>:f 1.0:f {$11.dst,Compacted}
(W)     add (16|M0) r212.0<1>:f r212.0<1;1,0>:f 1.0:f {$12.dst,Compacted}
(W)     add (16|M0) r214.0<1>:f r214.0<1;1,0>:f 1.0:f {$13.dst,Compacted}
(W)     math.inv (16|M0) r208.0<1>:f r208.0<1;1,0>:f {@1,$10}
(W)     math.inv (16|M0) r210.0<1>:f r210.0<1;1,0>:f {@1,$11}
(W)     math.inv (16|M0) r212.0<1>:f r212.0<1;1,0>:f {@1,$12}
(W)     math.inv (16|M0) r214.0<1>:f r214.0<1;1,0>:f {@1,$13}
        sync.nop null {F@1,Compacted}
(W&f0.0) send.ugm (1|M0) r128 r13 null:0 0x0 0x0280F580 {A@1,$6}
(W&f0.0) send.ugm (1|M0) r136 r14 null:0 0x0 0x0280F580 {A@1,$7}
        sync.allrd ($6,$7)
(W)     add (1|M0) r13.0<1>:ud r13.0<0;1,0>:ud r10.3<0;1,0>:ud {Compacted}
(W)     cmp (1|M0) (lt)f0.1 null<1>:ud r13.0<0;1,0>:ud r10.3<0;1,0>:ud {I@1}
(W&f0.1) add (1|M0) r13.1<1>:ud r13.1<0;1,0>:ud 1:w {I@1}
(W)     add (1|M0) r14.0<1>:ud r14.0<0;1,0>:ud r10.3<0;1,0>:ud {Compacted}
(W)     cmp (1|M0) (lt)f0.1 null<1>:ud r14.0<0;1,0>:ud r10.3<0;1,0>:ud {I@1}
(W&f0.1) add (1|M0) r14.1<1>:ud r14.1<0;1,0>:ud 1:w {I@1}
(W)     mul (16|M0) r176.0<1>:f r176.0<1;1,0>:f r208.0<1;1,0>:f {$10.dst,Compacted}
(W)     mul (16|M0) r178.0<1>:f r178.0<1;1,0>:f r210.0<1;1,0>:f {$11.dst,Compacted}
(W)     mul (16|M0) r180.0<1>:f r180.0<1;1,0>:f r212.0<1;1,0>:f {$12.dst,Compacted}
(W)     mul (16|M0) r182.0<1>:f r182.0<1;1,0>:f r214.0<1;1,0>:f {$13.dst,Compacted}
(W)     math.exp (16|M0) r216.0<1>:f r216.0<1;1,0>:f {@1,$10}
(W)     math.exp (16|M0) r218.0<1>:f r218.0<1;1,0>:f {@1,$11}
(W)     math.exp (16|M0) r220.0<1>:f r220.0<1;1,0>:f {@1,$12}
(W)     math.exp (16|M0) r222.0<1>:f r222.0<1;1,0>:f {@1,$13}
(W)     add (16|M0) r216.0<1>:f r216.0<1;1,0>:f 1.0:f {$10.dst,Compacted}
(W)     add (16|M0) r218.0<1>:f r218.0<1;1,0>:f 1.0:f {$11.dst,Compacted}
(W)     add (16|M0) r220.0<1>:f r220.0<1;1,0>:f 1.0:f {$12.dst,Compacted}
(W)     add (16|M0) r222.0<1>:f r222.0<1;1,0>:f 1.0:f {$13.dst,Compacted}
(W)     math.inv (16|M0) r216.0<1>:f r216.0<1;1,0>:f {@1,$10}
(W)     math.inv (16|M0) r218.0<1>:f r218.0<1;1,0>:f {@1,$11}
(W)     math.inv (16|M0) r220.0<1>:f r220.0<1;1,0>:f {@1,$12}
(W)     math.inv (16|M0) r222.0<1>:f r222.0<1;1,0>:f {@1,$13}
(W)     mul (16|M0) r184.0<1>:f r184.0<1;1,0>:f r216.0<1;1,0>:f {$10.dst,Compacted}
(W)     mul (16|M0) r186.0<1>:f r186.0<1;1,0>:f r218.0<1;1,0>:f {$11.dst,Compacted}
(W)     mul (16|M0) r188.0<1>:f r188.0<1;1,0>:f r220.0<1;1,0>:f {$12.dst,Compacted}
(W)     mul (16|M0) r190.0<1>:f r190.0<1;1,0>:f r222.0<1;1,0>:f {$13.dst,Compacted}
(W&~f1.1) jmpi Lstore2
// The squares, summed 16 channels together by pairs, then epsilon + the eight sums in order.
(W)     mul (16|M0) r192.0<1>:f r176.0<1;1,0>:f r176.0<1;1,0>:f {F@1,Compacted}
(W)     mul (16|M0) r194.0<1>:f r178.0<1;1,0>:f r178.0<1;1,0>:f {Compacted}
(W)     mul (16|M0) r196.0<1>:f r180.0<1;1,0>:f r180.0<1;1,0>:f {Compacted}
(W)     mul (16|M0) r198.0<1>:f r182.0<1;1,0>:f r182.0<1;1,0>:f {Compacted}
(W)     mul (16|M0) r200.0<1>:f r184.0<1;1,0>:f r184.0<1;1,0>:f {Compacted}
(W)     mul (16|M0) r202.0<1>:f r186.0<1;1,0>:f r186.0<1;1,0>:f {Compacted}
(W)     mul (16|M0) r204.0<1>:f r188.0<1;1,0>:f r188.0<1;1,0>:f {Compacted}
(W)     mul (16|M0) r206.0<1>:f r190.0<1;1,0>:f r190.0<1;1,0>:f {Compacted}
(W)     mov (8|M0) r224.0<1>:ud r192.0<2;1,0>:ud {F@1}
(W)     mov (8|M0) r225.0<1>:ud r192.1<2;1,0>:ud
(W)     mov (8|M0) r226.0<1>:ud r194.0<2;1,0>:ud
(W)     mov (8|M0) r227.0<1>:ud r194.1<2;1,0>:ud
(W)     mov (8|M0) r228.0<1>:ud r196.0<2;1,0>:ud
(W)     mov (8|M0) r229.0<1>:ud r196.1<2;1,0>:ud
(W)     mov (8|M0) r230.0<1>:ud r198.0<2;1,0>:ud
(W)     mov (8|M0) r231.0<1>:ud r198.1<2;1,0>:ud
(W)     mov (8|M0) r232.0<1>:ud r200.0<2;1,0>:ud
(W)     mov (8|M0) r233.0<1>:ud r200.1<2;1,0>:ud
(W)     mov (8|M0) r234.0<1>:ud r202.0<2;1,0>:ud
(W)     mov (8|M0) r235.0<1>:ud r202.1<2;1,0>:ud
(W)     mov (8|M0) r236.0<1>:ud r204.0<2;1,0>:ud
(W)     mov (8|M0) r237.0<1>:ud r204.1<2;1,0>:ud
(W)     mov (8|M0) r238.0<1>:ud r206.0<2;1,0>:ud
(W)     mov (8|M0) r239.0<1>:ud r206.1<2;1,0>:ud
(W)     add (8|M0) r208.0<1>:f r224.0<1;1,0>:f r225.0<1;1,0>:f {I@1,Compacted}
(W)     add (8|M0) r209.0<1>:f r226.0<1;1,0>:f r227.0<1;1,0>:f {Compacted}
(W)     add (8|M0) r210.0<1>:f r228.0<1;1,0>:f r229.0<1;1,0>:f {Compacted}
(W)     add (8|M0) r211.0<1>:f r230.0<1;1,0>:f r231.0<1;1,0>:f {Compacted}
(W)     add (8|M0) r212.0<1>:f r232.0<1;1,0>:f r233.0<1;1,0>:f {Compacted}
(W)     add (8|M0) r213.0<1>:f r234.0<1;1,0>:f r235.0<1;1,0>:f {Compacted}
(W)     add (8|M0) r214.0<1>:f r236.0<1;1,0>:f r237.0<1;1,0>:f {Compacted}
(W)     add (8|M0) r215.0<1>:f r238.0<1;1,0>:f r239.0<1;1,0>:f {Compacted}
(W)     mov (8|M0) r224.0<1>:ud r208.0<2;1,0>:ud {F@1}
(W)     mov (8|M0) r225.0<1>:ud r208.1<2;1,0>:ud
(W)     mov (8|M0) r226.0<1>:ud r210.0<2;1,0>:ud
(W)     mov (8|M0) r227.0<1>:ud r210.1<2;1,0>:ud
(W)     mov (8|M0) r228.0<1>:ud r212.0<2;1,0>:ud
(W)     mov (8|M0) r229.0<1>:ud r212.1<2;1,0>:ud
(W)     mov (8|M0) r230.0<1>:ud r214.0<2;1,0>:ud
(W)     mov (8|M0) r231.0<1>:ud r214.1<2;1,0>:ud
(W)     add (8|M0) r216.0<1>:f r224.0<1;1,0>:f r225.0<1;1,0>:f {I@1,Compacted}
(W)     add (8|M0) r217.0<1>:f r226.0<1;1,0>:f r227.0<1;1,0>:f {Compacted}
(W)     add (8|M0) r218.0<1>:f r228.0<1;1,0>:f r229.0<1;1,0>:f {Compacted}
(W)     add (8|M0) r219.0<1>:f r230.0<1;1,0>:f r231.0<1;1,0>:f {Compacted}
(W)     mov (8|M0) r224.0<1>:ud r216.0<2;1,0>:ud {F@1}
(W)     mov (8|M0) r225.0<1>:ud r216.1<2;1,0>:ud
(W)     mov (8|M0) r226.0<1>:ud r218.0<2;1,0>:ud
(W)     mov (8|M0) r227.0<1>:ud r218.1<2;1,0>:ud
(W)     add (8|M0) r220.0<1>:f r224.0<1;1,0>:f r225.0<1;1,0>:f {I@1,Compacted}
(W)     add (8|M0) r221.0<1>:f r226.0<1;1,0>:f r227.0<1;1,0>:f {Compacted}
(W)     mov (8|M0) r224.0<1>:ud r220.0<2;1,0>:ud {F@1}
(W)     mov (8|M0) r225.0<1>:ud r220.1<2;1,0>:ud
(W)     add (8|M0) r222.0<1>:f r224.0<1;1,0>:f r225.0<1;1,0>:f {I@1,Compacted}
(W)     add (1|M0) r240.0<1>:f r9.1<0;1,0>:f r222.0<0;1,0>:f {F@1,Compacted}
(W)     add (1|M0) r240.0<1>:f r240.0<0;1,0>:f r222.1<0;1,0>:f {F@1,Compacted}
(W)     add (1|M0) r240.0<1>:f r240.0<0;1,0>:f r222.2<0;1,0>:f {F@1,Compacted}
(W)     add (1|M0) r240.0<1>:f r240.0<0;1,0>:f r222.3<0;1,0>:f {F@1,Compacted}
(W)     add (1|M0) r240.0<1>:f r240.0<0;1,0>:f r222.4<0;1,0>:f {F@1,Compacted}
(W)     add (1|M0) r240.0<1>:f r240.0<0;1,0>:f r222.5<0;1,0>:f {F@1,Compacted}
(W)     add (1|M0) r240.0<1>:f r240.0<0;1,0>:f r222.6<0;1,0>:f {F@1,Compacted}
(W)     add (1|M0) r240.0<1>:f r240.0<0;1,0>:f r222.7<0;1,0>:f {F@1,Compacted}
(W)     math.rsqt (1|M0) r241.0<1>:f r240.0<0;1,0>:f {@1,$14}
(W)     mul (16|M0) r176.0<1>:f r176.0<1;1,0>:f r241.0<0;1,0>:f {$14.dst,Compacted}
(W)     mul (16|M0) r178.0<1>:f r178.0<1;1,0>:f r241.0<0;1,0>:f {Compacted}
(W)     mul (16|M0) r180.0<1>:f r180.0<1;1,0>:f r241.0<0;1,0>:f {Compacted}
(W)     mul (16|M0) r182.0<1>:f r182.0<1;1,0>:f r241.0<0;1,0>:f {Compacted}
(W)     mul (16|M0) r184.0<1>:f r184.0<1;1,0>:f r241.0<0;1,0>:f {Compacted}
(W)     mul (16|M0) r186.0<1>:f r186.0<1;1,0>:f r241.0<0;1,0>:f {Compacted}
(W)     mul (16|M0) r188.0<1>:f r188.0<1;1,0>:f r241.0<0;1,0>:f {Compacted}
(W)     mul (16|M0) r190.0<1>:f r190.0<1;1,0>:f r241.0<0;1,0>:f {Compacted}
Lstore2:
(W)     send.ugm (1|M0) null r15 r176:8 0x0 0x0200F584 {A@1,$8}
(W)     send.ugm (1|M0) null r7 r184:8 0x0 0x0200F584 {A@1,$9}
(W&~f0.0) jmpi Lend2
        sync.allrd ($8,$9)
(W)     add (1|M0) r15.0<1>:ud r15.0<0;1,0>:ud r10.3<0;1,0>:ud {Compacted}
(W)     cmp (1|M0) (lt)f0.1 null<1>:ud r15.0<0;1,0>:ud r10.3<0;1,0>:ud {I@1}
(W&f0.1) add (1|M0) r15.1<1>:ud r15.1<0;1,0>:ud 1:w {I@1}
(W)     add (1|M0) r7.0<1>:ud r7.0<0;1,0>:ud r10.3<0;1,0>:ud {Compacted}
(W)     cmp (1|M0) (lt)f0.1 null<1>:ud r7.0<0;1,0>:ud r10.3<0;1,0>:ud {I@1}
(W&f0.1) add (1|M0) r7.1<1>:ud r7.1<0;1,0>:ud 1:w {I@1}
(W)     jmpi Lslot3
// Thread 0 writes the last three inputs to the history: its own window, or the last rows of x.
Lend3:
(W&~f1.0) jmpi Ldone
(W)     and (1|M0) r3.2<1>:ud r5.4<0;1,0>:ud 2:w
(W)     cmp (1|M0) (ne)f0.0 null<1>:ud r3.2<0;1,0>:ud 0:w {I@1}
(W&f0.0) jmpi Ldone
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r11.2<0;1,0>:ud r9.0<0;1,0>:ud
(W&f0.0) jmpi Ltail
(W)     mov (16|M0) r192.0<1>:ud r96.0<1;1,0>:ud {A@1}
(W)     mov (16|M0) r198.0<1>:ud r98.0<1;1,0>:ud
(W)     mov (16|M0) r204.0<1>:ud r100.0<1;1,0>:ud
(W)     mov (16|M0) r210.0<1>:ud r102.0<1;1,0>:ud
(W)     mov (16|M0) r216.0<1>:ud r104.0<1;1,0>:ud
(W)     mov (16|M0) r222.0<1>:ud r106.0<1;1,0>:ud
(W)     mov (16|M0) r228.0<1>:ud r108.0<1;1,0>:ud
(W)     mov (16|M0) r234.0<1>:ud r110.0<1;1,0>:ud
(W)     mov (16|M0) r194.0<1>:ud r112.0<1;1,0>:ud
(W)     mov (16|M0) r200.0<1>:ud r114.0<1;1,0>:ud
(W)     mov (16|M0) r206.0<1>:ud r116.0<1;1,0>:ud
(W)     mov (16|M0) r212.0<1>:ud r118.0<1;1,0>:ud
(W)     mov (16|M0) r218.0<1>:ud r120.0<1;1,0>:ud
(W)     mov (16|M0) r224.0<1>:ud r122.0<1;1,0>:ud
(W)     mov (16|M0) r230.0<1>:ud r124.0<1;1,0>:ud
(W)     mov (16|M0) r236.0<1>:ud r126.0<1;1,0>:ud
(W)     mov (16|M0) r196.0<1>:ud r128.0<1;1,0>:ud
(W)     mov (16|M0) r202.0<1>:ud r130.0<1;1,0>:ud
(W)     mov (16|M0) r208.0<1>:ud r132.0<1;1,0>:ud
(W)     mov (16|M0) r214.0<1>:ud r134.0<1;1,0>:ud
(W)     mov (16|M0) r220.0<1>:ud r136.0<1;1,0>:ud
(W)     mov (16|M0) r226.0<1>:ud r138.0<1;1,0>:ud
(W)     mov (16|M0) r232.0<1>:ud r140.0<1;1,0>:ud
(W)     mov (16|M0) r238.0<1>:ud r142.0<1;1,0>:ud
(W)     jmpi Lhistory
Lend0:
(W&~f1.0) jmpi Ldone
(W)     and (1|M0) r3.2<1>:ud r5.4<0;1,0>:ud 2:w
(W)     cmp (1|M0) (ne)f0.0 null<1>:ud r3.2<0;1,0>:ud 0:w {I@1}
(W&f0.0) jmpi Ldone
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r11.2<0;1,0>:ud r9.0<0;1,0>:ud
(W&f0.0) jmpi Ltail
(W)     mov (16|M0) r192.0<1>:ud r112.0<1;1,0>:ud {A@1}
(W)     mov (16|M0) r198.0<1>:ud r114.0<1;1,0>:ud
(W)     mov (16|M0) r204.0<1>:ud r116.0<1;1,0>:ud
(W)     mov (16|M0) r210.0<1>:ud r118.0<1;1,0>:ud
(W)     mov (16|M0) r216.0<1>:ud r120.0<1;1,0>:ud
(W)     mov (16|M0) r222.0<1>:ud r122.0<1;1,0>:ud
(W)     mov (16|M0) r228.0<1>:ud r124.0<1;1,0>:ud
(W)     mov (16|M0) r234.0<1>:ud r126.0<1;1,0>:ud
(W)     mov (16|M0) r194.0<1>:ud r128.0<1;1,0>:ud
(W)     mov (16|M0) r200.0<1>:ud r130.0<1;1,0>:ud
(W)     mov (16|M0) r206.0<1>:ud r132.0<1;1,0>:ud
(W)     mov (16|M0) r212.0<1>:ud r134.0<1;1,0>:ud
(W)     mov (16|M0) r218.0<1>:ud r136.0<1;1,0>:ud
(W)     mov (16|M0) r224.0<1>:ud r138.0<1;1,0>:ud
(W)     mov (16|M0) r230.0<1>:ud r140.0<1;1,0>:ud
(W)     mov (16|M0) r236.0<1>:ud r142.0<1;1,0>:ud
(W)     mov (16|M0) r196.0<1>:ud r80.0<1;1,0>:ud
(W)     mov (16|M0) r202.0<1>:ud r82.0<1;1,0>:ud
(W)     mov (16|M0) r208.0<1>:ud r84.0<1;1,0>:ud
(W)     mov (16|M0) r214.0<1>:ud r86.0<1;1,0>:ud
(W)     mov (16|M0) r220.0<1>:ud r88.0<1;1,0>:ud
(W)     mov (16|M0) r226.0<1>:ud r90.0<1;1,0>:ud
(W)     mov (16|M0) r232.0<1>:ud r92.0<1;1,0>:ud
(W)     mov (16|M0) r238.0<1>:ud r94.0<1;1,0>:ud
(W)     jmpi Lhistory
Lend1:
(W&~f1.0) jmpi Ldone
(W)     and (1|M0) r3.2<1>:ud r5.4<0;1,0>:ud 2:w
(W)     cmp (1|M0) (ne)f0.0 null<1>:ud r3.2<0;1,0>:ud 0:w {I@1}
(W&f0.0) jmpi Ldone
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r11.2<0;1,0>:ud r9.0<0;1,0>:ud
(W&f0.0) jmpi Ltail
(W)     mov (16|M0) r192.0<1>:ud r128.0<1;1,0>:ud {A@1}
(W)     mov (16|M0) r198.0<1>:ud r130.0<1;1,0>:ud
(W)     mov (16|M0) r204.0<1>:ud r132.0<1;1,0>:ud
(W)     mov (16|M0) r210.0<1>:ud r134.0<1;1,0>:ud
(W)     mov (16|M0) r216.0<1>:ud r136.0<1;1,0>:ud
(W)     mov (16|M0) r222.0<1>:ud r138.0<1;1,0>:ud
(W)     mov (16|M0) r228.0<1>:ud r140.0<1;1,0>:ud
(W)     mov (16|M0) r234.0<1>:ud r142.0<1;1,0>:ud
(W)     mov (16|M0) r194.0<1>:ud r80.0<1;1,0>:ud
(W)     mov (16|M0) r200.0<1>:ud r82.0<1;1,0>:ud
(W)     mov (16|M0) r206.0<1>:ud r84.0<1;1,0>:ud
(W)     mov (16|M0) r212.0<1>:ud r86.0<1;1,0>:ud
(W)     mov (16|M0) r218.0<1>:ud r88.0<1;1,0>:ud
(W)     mov (16|M0) r224.0<1>:ud r90.0<1;1,0>:ud
(W)     mov (16|M0) r230.0<1>:ud r92.0<1;1,0>:ud
(W)     mov (16|M0) r236.0<1>:ud r94.0<1;1,0>:ud
(W)     mov (16|M0) r196.0<1>:ud r96.0<1;1,0>:ud
(W)     mov (16|M0) r202.0<1>:ud r98.0<1;1,0>:ud
(W)     mov (16|M0) r208.0<1>:ud r100.0<1;1,0>:ud
(W)     mov (16|M0) r214.0<1>:ud r102.0<1;1,0>:ud
(W)     mov (16|M0) r220.0<1>:ud r104.0<1;1,0>:ud
(W)     mov (16|M0) r226.0<1>:ud r106.0<1;1,0>:ud
(W)     mov (16|M0) r232.0<1>:ud r108.0<1;1,0>:ud
(W)     mov (16|M0) r238.0<1>:ud r110.0<1;1,0>:ud
(W)     jmpi Lhistory
Lend2:
(W&~f1.0) jmpi Ldone
(W)     and (1|M0) r3.2<1>:ud r5.4<0;1,0>:ud 2:w
(W)     cmp (1|M0) (ne)f0.0 null<1>:ud r3.2<0;1,0>:ud 0:w {I@1}
(W&f0.0) jmpi Ldone
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r11.2<0;1,0>:ud r9.0<0;1,0>:ud
(W&f0.0) jmpi Ltail
Lwindow:
(W)     mov (16|M0) r192.0<1>:ud r80.0<1;1,0>:ud {A@1}
(W)     mov (16|M0) r198.0<1>:ud r82.0<1;1,0>:ud
(W)     mov (16|M0) r204.0<1>:ud r84.0<1;1,0>:ud
(W)     mov (16|M0) r210.0<1>:ud r86.0<1;1,0>:ud
(W)     mov (16|M0) r216.0<1>:ud r88.0<1;1,0>:ud
(W)     mov (16|M0) r222.0<1>:ud r90.0<1;1,0>:ud
(W)     mov (16|M0) r228.0<1>:ud r92.0<1;1,0>:ud
(W)     mov (16|M0) r234.0<1>:ud r94.0<1;1,0>:ud
(W)     mov (16|M0) r194.0<1>:ud r96.0<1;1,0>:ud
(W)     mov (16|M0) r200.0<1>:ud r98.0<1;1,0>:ud
(W)     mov (16|M0) r206.0<1>:ud r100.0<1;1,0>:ud
(W)     mov (16|M0) r212.0<1>:ud r102.0<1;1,0>:ud
(W)     mov (16|M0) r218.0<1>:ud r104.0<1;1,0>:ud
(W)     mov (16|M0) r224.0<1>:ud r106.0<1;1,0>:ud
(W)     mov (16|M0) r230.0<1>:ud r108.0<1;1,0>:ud
(W)     mov (16|M0) r236.0<1>:ud r110.0<1;1,0>:ud
(W)     mov (16|M0) r196.0<1>:ud r112.0<1;1,0>:ud
(W)     mov (16|M0) r202.0<1>:ud r114.0<1;1,0>:ud
(W)     mov (16|M0) r208.0<1>:ud r116.0<1;1,0>:ud
(W)     mov (16|M0) r214.0<1>:ud r118.0<1;1,0>:ud
(W)     mov (16|M0) r220.0<1>:ud r120.0<1;1,0>:ud
(W)     mov (16|M0) r226.0<1>:ud r122.0<1;1,0>:ud
(W)     mov (16|M0) r232.0<1>:ud r124.0<1;1,0>:ud
(W)     mov (16|M0) r238.0<1>:ud r126.0<1;1,0>:ud
(W)     jmpi Lhistory
Ltail:
(W)     add (1|M0) r3.1<1>:d r9.0<0;1,0>:d -3:w {Compacted}
(W)     mul (1|M0) r12.0<1>:d r10.3<0;1,0>:d r3.2<0;1,0>:uw {I@1}
(W)     add (1|M0) r12.0<1>:ud r12.0<0;1,0>:ud r10.0<0;1,0>:ud {I@1,Compacted}
(W)     add (1|M0) r13.0<1>:ud r4.0<0;1,0>:ud r12.0<0;1,0>:ud {I@1,Compacted}
(W)     cmp (1|M0) (lt)f0.1 null<1>:ud r13.0<0;1,0>:ud r12.0<0;1,0>:ud {I@1}
(W)     mov (1|M0) r13.1<1>:ud r4.1<0;1,0>:ud
(W&f0.1) add (1|M0) r13.1<1>:ud r13.1<0;1,0>:ud 1:w {I@1}
(W)     add (1|M0) r14.0<1>:ud r13.0<0;1,0>:ud 256:ud {I@1,Compacted}
(W)     cmp (1|M0) (lt)f0.1 null<1>:ud r14.0<0;1,0>:ud 256:ud {I@1}
(W)     mov (1|M0) r14.1<1>:ud r13.1<0;1,0>:ud
(W&f0.1) add (1|M0) r14.1<1>:ud r14.1<0;1,0>:ud 1:w {I@1}
(W)     send.ugm (1|M0) r80 r13 null:0 0x0 0x0280F580 {A@1,$0}
(W)     send.ugm (1|M0) r88 r14 null:0 0x0 0x0280F580 {A@1,$1}
        sync.allrd ($0,$1)
(W)     add (1|M0) r13.0<1>:ud r13.0<0;1,0>:ud r10.3<0;1,0>:ud {Compacted}
(W)     cmp (1|M0) (lt)f0.1 null<1>:ud r13.0<0;1,0>:ud r10.3<0;1,0>:ud {I@1}
(W&f0.1) add (1|M0) r13.1<1>:ud r13.1<0;1,0>:ud 1:w {I@1}
(W)     add (1|M0) r14.0<1>:ud r14.0<0;1,0>:ud r10.3<0;1,0>:ud {Compacted}
(W)     cmp (1|M0) (lt)f0.1 null<1>:ud r14.0<0;1,0>:ud r10.3<0;1,0>:ud {I@1}
(W&f0.1) add (1|M0) r14.1<1>:ud r14.1<0;1,0>:ud 1:w {I@1}
(W)     send.ugm (1|M0) r96 r13 null:0 0x0 0x0280F580 {A@1,$2}
(W)     send.ugm (1|M0) r104 r14 null:0 0x0 0x0280F580 {A@1,$3}
        sync.allrd ($2,$3)
(W)     add (1|M0) r13.0<1>:ud r13.0<0;1,0>:ud r10.3<0;1,0>:ud {Compacted}
(W)     cmp (1|M0) (lt)f0.1 null<1>:ud r13.0<0;1,0>:ud r10.3<0;1,0>:ud {I@1}
(W&f0.1) add (1|M0) r13.1<1>:ud r13.1<0;1,0>:ud 1:w {I@1}
(W)     add (1|M0) r14.0<1>:ud r14.0<0;1,0>:ud r10.3<0;1,0>:ud {Compacted}
(W)     cmp (1|M0) (lt)f0.1 null<1>:ud r14.0<0;1,0>:ud r10.3<0;1,0>:ud {I@1}
(W&f0.1) add (1|M0) r14.1<1>:ud r14.1<0;1,0>:ud 1:w {I@1}
(W)     send.ugm (1|M0) r112 r13 null:0 0x0 0x0280F580 {A@1,$4}
(W)     send.ugm (1|M0) r120 r14 null:0 0x0 0x0280F580 {A@1,$5}
        sync.allrd ($4,$5)
(W)     add (1|M0) r13.0<1>:ud r13.0<0;1,0>:ud r10.3<0;1,0>:ud {Compacted}
(W)     cmp (1|M0) (lt)f0.1 null<1>:ud r13.0<0;1,0>:ud r10.3<0;1,0>:ud {I@1}
(W&f0.1) add (1|M0) r13.1<1>:ud r13.1<0;1,0>:ud 1:w {I@1}
(W)     add (1|M0) r14.0<1>:ud r14.0<0;1,0>:ud r10.3<0;1,0>:ud {Compacted}
(W)     cmp (1|M0) (lt)f0.1 null<1>:ud r14.0<0;1,0>:ud r10.3<0;1,0>:ud {I@1}
(W&f0.1) add (1|M0) r14.1<1>:ud r14.1<0;1,0>:ud 1:w {I@1}
        sync.allwr ($0,$1,$2,$3,$4,$5)
(W)     jmpi Lwindow
Lhistory:
(W)     send.ugm (16|M0) null r144 r192:6 0x0 0x08002584 {A@1,$0}
(W)     send.ugm (16|M0) null r148 r198:6 0x0 0x08002584 {A@1,$1}
(W)     send.ugm (16|M0) null r152 r204:6 0x0 0x08002584 {A@1,$2}
(W)     send.ugm (16|M0) null r156 r210:6 0x0 0x08002584 {A@1,$3}
(W)     send.ugm (16|M0) null r160 r216:6 0x0 0x08002584 {A@1,$4}
(W)     send.ugm (16|M0) null r164 r222:6 0x0 0x08002584 {A@1,$5}
(W)     send.ugm (16|M0) null r168 r228:6 0x0 0x08002584 {A@1,$6}
(W)     send.ugm (16|M0) null r172 r234:6 0x0 0x08002584 {A@1,$7}
Ldone:
(W)     mov (8|M0) r255.0<1>:ud r2.0<1;1,0>:ud
(W)     send.gtwy (1|M0) null r255 null:0 0x0 0x02000010 {EOT,A@1}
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
