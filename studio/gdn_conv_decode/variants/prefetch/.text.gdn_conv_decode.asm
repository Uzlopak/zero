// gdn_decode, 4 rows a thread: one SIMD8 subgroup shares the gates, K and Q over 4 adjacent rows. Grid (2, 32): 32 value heads, 16 key heads.
// r32..95 hold the state, r96..111 K, r112..127 Q: 16 registers a row, four a float4 word, one a component.
// A SIMD8 lane owns the float4 words lane + {0,8,16,24} of a row, as in every gdn kernel. 64-bit pointers.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r82.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop null {$0.dst}
(W)     addc (1|M0) r7.0<1>:ud r2.6<0;1,0>:ud 0x4:ud {AccWrEn,A@1}
(W)     mov (1|M0) r31.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r7.1<1>:ud r31.0<0;1,0>:ud r2.7<0;1,0>:ud {I@1}
// step[1] (tokens, 1) and step[2] (epsilon).
(W)     send.ugm (1|M0) r120 r7 null:0 0x0 0x02109580 {A@1,$2}
// Thread id 0..63 of group kh: gdn's value head kh + 16 (tid / 32), rows (tid % 32) * 4 .. + 3.
(W)     mov (1|M0) r50.0<1>:ud r0.8<0;1,0>:ub
(W)     shr (1|M0) r13.0<1>:ud r50.0<0;1,0>:ud 5:w {I@1}
(W)     and (1|M0) r13.1<1>:ud r50.0<0;1,0>:ud 31:w
(W)     shl (1|M0) r13.0<1>:ud r13.0<0;1,0>:ud 4:w {I@2}
(W)     add (1|M0) r13.0<1>:ud r13.0<0;1,0>:ud r0.1<0;1,0>:ud {I@1}
(W)     shl (1|M0) r5.0<1>:ud r13.1<0;1,0>:ud 2:w {I@3}
(W)     shl (1|M0) r5.2<1>:ud r13.0<0;1,0>:ud 7:w {I@2}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.2<0;1,0>:ud {I@1}
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r120.0<0;1,0>:ud 0:w {$2.dst}
(W&f0.0) jmpi Ldone
// ---- conv, the shipped conv's arithmetic on one token, 8 channels a thread ----
// Block b = tid / 16: Q of head kh, K (head 16 + kh), V (32 + kh), V (48 + kh); channels 8 (tid % 16) .. + 7.
// SLM: mixed [4][128] at 0 (block b), the half sums of Q's and K's squares [2][16] at 2048.
(W)     mov (1|M0) r13.5<1>:f r120.1<0;1,0>:f
(W)     shr (1|M0) r50.1<1>:ud r50.0<0;1,0>:ud 4:w
(W)     and (1|M0) r50.2<1>:ud r50.0<0;1,0>:ud 15:w
(W)     shl (1|M0) r50.3<1>:ud r50.1<0;1,0>:ud 4:w {I@2}
(W)     add (1|M0) r50.3<1>:ud r50.3<0;1,0>:ud r0.1<0;1,0>:ud {I@1}
(W)     shl (1|M0) r50.4<1>:ud r50.3<0;1,0>:ud 7:w {I@1}
(W)     shl (1|M0) r50.5<1>:ud r50.2<0;1,0>:ud 3:w
(W)     add (1|M0) r50.4<1>:ud r50.4<0;1,0>:ud r50.5<0;1,0>:ud {I@1}
(W)     shl (1|M0) r51.0<1>:ud r50.4<0;1,0>:ud 2:w {I@1}
(W)     shl (1|M0) r51.1<1>:ud r50.4<0;1,0>:ud 4:w {I@2}
(W)     mul (1|M0) r51.2<1>:ud r50.4<0;1,0>:ud 12:uw {I@3}
(W)     addc (1|M0) r52.0<1>:ud r1.0<0;1,0>:ud r51.0<0;1,0>:ud {AccWrEn,I@3}
(W)     mov (1|M0) r54.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r52.1<1>:ud r54.0<0;1,0>:ud r1.1<0;1,0>:ud {I@1}
(W)     addc (1|M0) r53.0<1>:ud r3.4<0;1,0>:ud r51.0<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0) r54.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r53.1<1>:ud r54.0<0;1,0>:ud r3.5<0;1,0>:ud {I@1}
(W)     mov (8|M0) r55.0<1>:uw 0x76543210:v
(W)     mov (8|M0) r56.0<1>:ud r55.0<1;1,0>:uw {A@1}
(W)     shl (8|M0) r57.0<1>:ud r56.0<1;1,0>:ud 4:w {I@1}
(W)     mul (8|M0) r58.0<1>:ud r56.0<1;1,0>:ud 12:uw {I@2}
(W)     add (8|M0) r59.0<1>:ud r57.0<1;1,0>:ud r51.1<0;1,0>:ud {I@2}
(W)     addc (8|M0) r60.0<1>:ud r3.2<0;1,0>:ud r59.0<1;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r61.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r61.0<1>:ud r61.0<1;1,0>:ud r3.3<0;1,0>:ud {I@1}
(W)     mov (8|M0) r62.0<2>:ud r60.0<1;1,0>:ud {I@3}
(W)     mov (8|M0) r62.1<2>:ud r61.0<1;1,0>:ud {I@2}
(W)     add (8|M0) r59.0<1>:ud r58.0<1;1,0>:ud r51.2<0;1,0>:ud {A@1}
(W)     addc (8|M0) r64.0<1>:ud r3.6<0;1,0>:ud r59.0<1;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r65.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r65.0<1>:ud r65.0<1;1,0>:ud r3.7<0;1,0>:ud {I@1}
(W)     mov (8|M0) r66.0<2>:ud r64.0<1;1,0>:ud {I@3}
(W)     mov (8|M0) r66.1<2>:ud r65.0<1;1,0>:ud {I@2}
// Prefetch the thread's four state rows (2 KB, state + 512 row) into the L3 while conv runs: one dword a 64-byte
// line, eight lines a message.
(W)     shl (1|M0) r104.0<1>:ud r5.0<0;1,0>:ud 9:w {A@1}
(W)     shl (8|M0) r105.0<1>:ud r56.0<1;1,0>:ud 6:w {A@1}
(W)     add (8|M0) r105.0<1>:ud r105.0<1;1,0>:ud r104.0<0;1,0>:ud {A@1}
(W)     addc (8|M0) r106.0<1>:ud r105.0<1;1,0>:ud r2.0<0;1,0>:ud {AccWrEn,A@1}
(W)     mov (8|M0) r107.0<1>:ud acc0.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r107.0<1>:ud r107.0<1;1,0>:ud r2.1<0;1,0>:ud {A@1}
(W)     mov (8|M0) r108.0<2>:ud r106.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r108.1<2>:ud r107.0<1;1,0>:ud {A@1}
(W)     addc (8|M0) r106.0<1>:ud r106.0<1;1,0>:ud 0x200:uw {AccWrEn,A@1}
(W)     mov (8|M0) r110.0<1>:ud acc0.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r107.0<1>:ud r107.0<1;1,0>:ud r110.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r110.0<2>:ud r106.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r110.1<2>:ud r107.0<1;1,0>:ud {A@1}
(W)     addc (8|M0) r106.0<1>:ud r106.0<1;1,0>:ud 0x200:uw {AccWrEn,A@1}
(W)     mov (8|M0) r112.0<1>:ud acc0.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r107.0<1>:ud r107.0<1;1,0>:ud r112.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r112.0<2>:ud r106.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r112.1<2>:ud r107.0<1;1,0>:ud {A@1}
(W)     addc (8|M0) r106.0<1>:ud r106.0<1;1,0>:ud 0x200:uw {AccWrEn,A@1}
(W)     mov (8|M0) r114.0<1>:ud acc0.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r107.0<1>:ud r107.0<1;1,0>:ud r114.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r114.0<2>:ud r106.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r114.1<2>:ud r107.0<1;1,0>:ud {A@1}
(W)     send.ugm (8|M0) null r108 null:0 0x0 0x04040580 {A@1,$0}
(W)     send.ugm (8|M0) null r110 null:0 0x0 0x04040580 {$1}
(W)     send.ugm (8|M0) null r112 null:0 0x0 0x04040580 {$2}
(W)     send.ugm (8|M0) null r114 null:0 0x0 0x04040580 {$3}
        sync.allrd ($0,$1,$2,$3)
// x -> r43; taps w0..w3 -> r44..r47; history h0..h2 -> r40..r42, so (h1, h2, x) is r41..r43.
(W)     send.ugm (1|M0) r43 r52 null:0 0x0 0x0210C580 {A@1,$1}
(W)     send.ugm (8|M0) r44 r62 null:0 0x0 0x04403580 {$2}
(W)     send.ugm (8|M0) r40 r66 null:0 0x0 0x04302580 {$3}
        sync.allwr ($1,$2,$3)
// mixed = s / (1 + 2^(-s log2 e)), s = w0 h0 + w1 h1 + w2 h2 + w3 x.
(W)     mul (8|M0) acc0.0<1>:f r43.0<1;1,0>:f r47.0<1;1,0>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r46.0<1;0>:f r42.0<1>:f {F@1}
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r45.0<1;0>:f r41.0<1>:f {F@1}
(W)     mad (8|M0) r68.0<1>:f acc0.0<1;0>:f r44.0<1;0>:f r40.0<1>:f {F@1}
(W)     mul (8|M0) r69.0<1>:f r68.0<1;1,0>:f -1.442695e+00:f {F@1}
(W)     math.exp (8|M0) r70.0<1>:f r69.0<1;1,0>:f {@1,$4}
(W)     send.ugm (8|M0) null r66 r41:3 0x0 0x04002584 {A@1,$5}
(W)     add (8|M0) r70.0<1>:f r70.0<1;1,0>:f 1.0:f {$4.dst}
(W)     math.inv (8|M0) r70.0<1>:f r70.0<1;1,0>:f {@1,$6}
(W)     mul (8|M0) r71.0<1>:f r68.0<1;1,0>:f r70.0<1;1,0>:f {$6.dst}
// The pairwise sum of this thread's 8 squares (half a shipped subgroup's sum16).
(W)     mul (8|M0) r72.0<1>:f r71.0<1;1,0>:f r71.0<1;1,0>:f {F@1}
// The float pipe cannot move a value to another lane's place, so the pairs are picked apart as dwords.
(W)     mov (4|M0) r73.0<1>:ud r72.0<2;1,0>:ud {A@1}
(W)     mov (4|M0) r74.0<1>:ud r72.1<2;1,0>:ud
(W)     add (4|M0) r75.0<1>:f r73.0<1;1,0>:f r74.0<1;1,0>:f {A@1}
(W)     mov (2|M0) r73.0<1>:ud r75.0<2;1,0>:ud {A@1}
(W)     mov (2|M0) r74.0<1>:ud r75.1<2;1,0>:ud
(W)     add (2|M0) r76.0<1>:f r73.0<1;1,0>:f r74.0<1;1,0>:f {A@1}
(W)     add (1|M0) r77.0<1>:f r76.0<0;1,0>:f r76.1<0;1,0>:f {F@1}
(W)     shl (1|M0) r78.0<1>:ud r50.0<0;1,0>:ud 5:w
(W)     shl (1|M0) r79.0<1>:ud r50.0<0;1,0>:ud 2:w
(W)     add (1|M0) r79.0<1>:ud r79.0<0;1,0>:ud 2048:uw {I@1}
(W)     cmp (8|M0) (lt)f1.0 null<1>:ud r50.0<0;1,0>:ud 32:ud
(W)     send.slm (1|M0) null r78 r71:1 0x0 0x0200C504 {A@1,$7}
(W&f1.0) send.slm (1|M0) null r79 r77:1 0x0 0x02008504 {A@1,$8}
(W)     send.slm (1|M0) r80 r82 null:0 0x0 0x0210001F {$9}
(W)     mov (8|M0) r83.0<1>:ud 0x0:ud
(W)     mov (2|M0) r83.10<1>:ub r82.11<0;1,0>:ub {I@1}
(W)     mov (8|M0) null<1>:ud r80.0<1;1,0>:ud {$9.dst}
(W)     send.gtwy (1|M0) null r83 null:0 0x0 0x02000004 {A@1,$10}
(W)     sync.bar null
// Every thread: the L2 totals of Q and K, summed as the shipped conv does, and their inverse roots.
(W)     mov (1|M0) r78.0<1>:ud 2048:uw
(W)     send.slm (1|M0) r84 r78 null:0 0x0 0x0240E500 {A@1,$11}
        sync.allwr ($11)
(W)     mov (8|M0) r100.0<1>:ud r84.0<2;1,0>:ud
(W)     mov (8|M0) r101.0<1>:ud r84.1<2;1,0>:ud
(W)     mov (8|M0) r102.0<1>:ud r86.0<2;1,0>:ud
(W)     mov (8|M0) r103.0<1>:ud r86.1<2;1,0>:ud
(W)     add (8|M0) r89.0<1>:f r100.0<1;1,0>:f r101.0<1;1,0>:f {A@1}
(W)     add (8|M0) r90.0<1>:f r102.0<1;1,0>:f r103.0<1;1,0>:f
(W)     add (1|M0) r91.0<1>:f r13.5<0;1,0>:f r89.0<0;1,0>:f {F@2}
(W)     add (1|M0) r91.1<1>:f r13.5<0;1,0>:f r90.0<0;1,0>:f {F@2}
(W)     add (1|M0) r91.0<1>:f r91.0<0;1,0>:f r89.1<0;1,0>:f {F@2}
(W)     add (1|M0) r91.1<1>:f r91.1<0;1,0>:f r90.1<0;1,0>:f {F@2}
(W)     add (1|M0) r91.0<1>:f r91.0<0;1,0>:f r89.2<0;1,0>:f {F@2}
(W)     add (1|M0) r91.1<1>:f r91.1<0;1,0>:f r90.2<0;1,0>:f {F@2}
(W)     add (1|M0) r91.0<1>:f r91.0<0;1,0>:f r89.3<0;1,0>:f {F@2}
(W)     add (1|M0) r91.1<1>:f r91.1<0;1,0>:f r90.3<0;1,0>:f {F@2}
(W)     add (1|M0) r91.0<1>:f r91.0<0;1,0>:f r89.4<0;1,0>:f {F@2}
(W)     add (1|M0) r91.1<1>:f r91.1<0;1,0>:f r90.4<0;1,0>:f {F@2}
(W)     add (1|M0) r91.0<1>:f r91.0<0;1,0>:f r89.5<0;1,0>:f {F@2}
(W)     add (1|M0) r91.1<1>:f r91.1<0;1,0>:f r90.5<0;1,0>:f {F@2}
(W)     add (1|M0) r91.0<1>:f r91.0<0;1,0>:f r89.6<0;1,0>:f {F@2}
(W)     add (1|M0) r91.1<1>:f r91.1<0;1,0>:f r90.6<0;1,0>:f {F@2}
(W)     add (1|M0) r91.0<1>:f r91.0<0;1,0>:f r89.7<0;1,0>:f {F@2}
(W)     add (1|M0) r91.1<1>:f r91.1<0;1,0>:f r90.7<0;1,0>:f {F@2}
        sync.nop null {A@1}
(W)     math.rsqt (1|M0) r13.2<1>:f r91.0<0;1,0>:f {$12}
(W)     math.rsqt (1|M0) r13.3<1>:f r91.1<0;1,0>:f {$13}
// Q and K threads store their normalized mixed; V threads store theirs as it is.
(W)     cmp (1|M0) (eq)f0.1 null<1>:ud r50.1<0;1,0>:ud 0:w
(W)     mov (1|M0) r92.0<1>:f r13.3<0;1,0>:f {$13.dst}
(W&f0.1) mov (1|M0) r92.0<1>:f r13.2<0;1,0>:f {$12.dst}
        sync.nop null {$7.src}
(W&f1.0) mul (8|M0) r71.0<1>:f r71.0<1;1,0>:f r92.0<0;1,0>:f {F@1}
(W)     send.ugm (1|M0) null r53 r71:1 0x0 0x0200C584 {A@1,$14}
// The value rows' SLM offset: blocks 2 and 3 hold V of heads kh and kh + 16.
(W)     shr (1|M0) r13.4<1>:ud r50.0<0;1,0>:ud 5:w
(W)     shl (1|M0) r13.4<1>:ud r13.4<0;1,0>:ud 9:w {I@1}
(W)     shl (1|M0) r92.1<1>:ud r13.1<0;1,0>:ud 4:w
(W)     add (1|M0) r13.4<1>:ud r13.4<0;1,0>:ud 1024:uw {I@2}
(W)     add (1|M0) r13.4<1>:ud r13.4<0;1,0>:ud r92.1<0;1,0>:ud {I@1}
        sync.allrd ($5,$7,$8,$14)
// ---- gdn_decode from here, its q, k and values read from SLM ----
// A token: x advances by (2 key_heads + heads) * 512 bytes, y and deltas by heads * 512, the gates by heads * 4.
(W)     mov (1|M0) r6.2<1>:ud 16384:w
(W)     mov (1|M0) r6.3<1>:ud 128:w
(W)     mov (1|M0) r5.3<1>:ud 16384:w
(W)     add (1|M0) r6.1<1>:ud r6.2<0;1,0>:ud r5.3<0;1,0>:ud {I@1}
(W)     shl (1|M0) r6.6<1>:ud r5.0<0;1,0>:ud 9:w
(W)     shl (1|M0) r24.0<1>:ud r5.0<0;1,0>:ud 2:w
(W)     add (1|M0) r25.0<1>:ud r24.0<0;1,0>:ud r5.3<0;1,0>:ud {I@1}
// key = head % 16.
(W)     and (1|M0) r28.3<1>:ud r13.0<0;1,0>:ud 15:w
(W)     shl (1|M0) r28.3<1>:ud r28.3<0;1,0>:ud 9:w {I@1}
(W)     mov (1|M0) r28.4<1>:ud 8192:w
        mov (8|M0) r27.0<1>:uw 0x76543210:v
        shl (8|M0) r3.0<1>:ud r27.0<1;1,0>:uw 4:w {I@1}
(W)     mov (1|M0) r26.3<1>:ud r28.3<0;1,0>:ud
(W)     add (1|M0) r26.4<1>:ud r28.3<0;1,0>:ud r28.4<0;1,0>:ud {I@1}
// Six pointers advance together: r12 low halves, r14 high halves, r15 a token: alpha, beta, values, Q, K, y.
(W)     shl (1|M0) r26.0<1>:ud r13.0<0;1,0>:ud 2:w
(W)     mov (1|M0) r26.1<1>:ud r26.0<0;1,0>:ud {I@1}
(W)     mov (1|M0) r26.2<1>:ud r25.0<0;1,0>:ud
(W)     mov (1|M0) r26.5<1>:ud r24.0<0;1,0>:ud
(W)     mov (1|M0) r26.6<1>:ud 0:w
(W)     mov (1|M0) r26.7<1>:ud 0:w
(W)     mov (1|M0) r12.0<1>:ud r2.2<0;1,0>:ud
(W)     mov (1|M0) r14.0<1>:ud r2.3<0;1,0>:ud
(W)     mov (1|M0) r15.0<1>:ud r6.3<0;1,0>:ud
(W)     mov (1|M0) r12.1<1>:ud r2.4<0;1,0>:ud
(W)     mov (1|M0) r14.1<1>:ud r2.5<0;1,0>:ud
(W)     mov (1|M0) r15.1<1>:ud r6.3<0;1,0>:ud
(W)     mov (1|M0) r12.2<1>:ud r1.0<0;1,0>:ud
(W)     mov (1|M0) r14.2<1>:ud r1.1<0;1,0>:ud
(W)     mov (1|M0) r15.2<1>:ud r6.1<0;1,0>:ud
(W)     mov (1|M0) r12.3<1>:ud r1.0<0;1,0>:ud
(W)     mov (1|M0) r14.3<1>:ud r1.1<0;1,0>:ud
(W)     mov (1|M0) r15.3<1>:ud r6.1<0;1,0>:ud
(W)     mov (1|M0) r12.4<1>:ud r1.0<0;1,0>:ud
(W)     mov (1|M0) r14.4<1>:ud r1.1<0;1,0>:ud
(W)     mov (1|M0) r15.4<1>:ud r6.1<0;1,0>:ud
(W)     mov (1|M0) r12.5<1>:ud r1.6<0;1,0>:ud
(W)     mov (1|M0) r14.5<1>:ud r1.7<0;1,0>:ud
(W)     mov (1|M0) r15.5<1>:ud r6.2<0;1,0>:ud
(W)     mov (2|M0) r12.6<1>:ud 0:w
(W)     mov (2|M0) r14.6<1>:ud 0:w
(W)     mov (2|M0) r15.6<1>:ud 0:w
(W)     addc (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud r26.0<1;1,0>:ud {AccWrEn,I@1}
(W)     mov (8|M0) r17.0<1>:ud acc0.0<1;1,0>:ud
(W)     add (8|M0) r14.0<1>:ud r14.0<1;1,0>:ud r17.0<1;1,0>:ud {I@1}
// r8..11: the byte offsets of a lane in each of the four float4 word groups.
        add (8|M0) r8.0<1>:ud r3.0<1;1,0>:ud 0:w
        add (8|M0) r9.0<1>:ud r8.0<1;1,0>:ud 128:w {I@1}
        add (8|M0) r10.0<1>:ud r8.0<1;1,0>:ud 256:w
        add (8|M0) r11.0<1>:ud r8.0<1;1,0>:ud 384:w
// dt[head], a[head].
(W)     shl (1|M0) r5.4<1>:ud r13.0<0;1,0>:ud 2:w
(W)     addc (1|M0) r16.0<1>:ud r1.2<0;1,0>:ud r5.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r31.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r16.1<1>:ud r31.0<0;1,0>:ud r1.3<0;1,0>:ud {I@1}
(W)     addc (1|M0) r17.0<1>:ud r1.4<0;1,0>:ud r5.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r31.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r17.1<1>:ud r31.0<0;1,0>:ud r1.5<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r4 r16 null:0 0x0 0x02108580 {A@1,$0}
// state + row * 512.
(W)     addc (1|M0) r31.0<1>:ud r2.0<0;1,0>:ud r6.6<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0) r6.4<1>:ud r31.0<0;1,0>:ud {I@1}
(W)     mov (1|M0) r31.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r6.5<1>:ud r31.0<0;1,0>:ud r2.1<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r5 r17 null:0 0x0 0x02108580 {A@1,$1}
        sync.allwr ($0,$1)
// The state. K and Q are free until the loop: the addresses go there. A load must not overwrite its own address.
        add (8|M0) r7.0<1>:ud r8.0<1;1,0>:ud 0:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r96.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r96.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r9.0<1;1,0>:ud 0:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r98.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r98.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r10.0<1;1,0>:ud 0:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r100.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r100.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r11.0<1;1,0>:ud 0:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r102.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r102.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r8.0<1;1,0>:ud 512:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r104.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r104.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r9.0<1;1,0>:ud 512:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r106.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r106.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r10.0<1;1,0>:ud 512:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r108.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r108.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r11.0<1;1,0>:ud 512:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r110.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r110.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r8.0<1;1,0>:ud 1024:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r112.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r112.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r9.0<1;1,0>:ud 1024:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r114.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r114.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r10.0<1;1,0>:ud 1024:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r116.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r116.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r11.0<1;1,0>:ud 1024:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r118.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r118.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r8.0<1;1,0>:ud 1536:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r120.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r120.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r9.0<1;1,0>:ud 1536:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r122.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r122.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r10.0<1;1,0>:ud 1536:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r124.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r124.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r11.0<1;1,0>:ud 1536:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r126.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r126.1<2>:ud r16.0<1;1,0>:ud {I@2}
        sync.nop null {A@1}
        send.ugm (8|M0) r32 r96 null:0 0x0 0x04403580 {$0}
        send.ugm (8|M0) r36 r98 null:0 0x0 0x04403580 {$1}
        send.ugm (8|M0) r40 r100 null:0 0x0 0x04403580 {$2}
        send.ugm (8|M0) r44 r102 null:0 0x0 0x04403580 {$3}
        send.ugm (8|M0) r48 r104 null:0 0x0 0x04403580 {$4}
        send.ugm (8|M0) r52 r106 null:0 0x0 0x04403580 {$5}
        send.ugm (8|M0) r56 r108 null:0 0x0 0x04403580 {$6}
        send.ugm (8|M0) r60 r110 null:0 0x0 0x04403580 {$7}
        send.ugm (8|M0) r64 r112 null:0 0x0 0x04403580 {$8}
        send.ugm (8|M0) r68 r114 null:0 0x0 0x04403580 {$9}
        send.ugm (8|M0) r72 r116 null:0 0x0 0x04403580 {$10}
        send.ugm (8|M0) r76 r118 null:0 0x0 0x04403580 {$11}
        send.ugm (8|M0) r80 r120 null:0 0x0 0x04403580 {$12}
        send.ugm (8|M0) r84 r122 null:0 0x0 0x04403580 {$13}
        send.ugm (8|M0) r88 r124 null:0 0x0 0x04403580 {$14}
        send.ugm (8|M0) r92 r126 null:0 0x0 0x04403580 {$15}
        sync.allwr ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)
// SLM addresses: q at r8..r11 (the lane's words), k 512 bytes further, in r112..r118.
        add (8|M0) r112.0<1>:ud r8.0<1;1,0>:ud 512:w {A@1}
        add (8|M0) r114.0<1>:ud r9.0<1;1,0>:ud 512:w
        add (8|M0) r116.0<1>:ud r10.0<1;1,0>:ud 512:w
        add (8|M0) r118.0<1>:ud r11.0<1;1,0>:ud 512:w
(W)     mov (1|M0) r1.0<1>:ud r12.0<0;1,0>:ud
(W)     mov (1|M0) r1.1<1>:ud r14.0<0;1,0>:ud
(W)     mov (1|M0) r2.0<1>:ud r12.1<0;1,0>:ud
(W)     mov (1|M0) r2.1<1>:ud r14.1<0;1,0>:ud
(W)     mov (1|M0) r3.0<1>:ud r13.4<0;1,0>:ud
(W)     send.ugm (1|M0) r26 r1 null:0 0x0 0x02108580 {A@1,$0}
(W)     send.ugm (1|M0) r27 r2 null:0 0x0 0x02108580 {$1}
(W)     send.slm (1|M0) r28 r3 null:0 0x0 0x0210B500 {$2}
        send.slm (8|M0) r96 r112 null:0 0x0 0x02403500 {A@1,$3}
        send.slm (8|M0) r100 r114 null:0 0x0 0x02403500 {$4}
        send.slm (8|M0) r104 r116 null:0 0x0 0x02403500 {$5}
        send.slm (8|M0) r108 r118 null:0 0x0 0x02403500 {$6}
        sync.allrd ($3,$4,$5,$6)
        send.slm (8|M0) r112 r8 null:0 0x0 0x02403500 {$7}
        send.slm (8|M0) r116 r9 null:0 0x0 0x02403500 {$8}
        send.slm (8|M0) r120 r10 null:0 0x0 0x02403500 {$9}
        send.slm (8|M0) r124 r11 null:0 0x0 0x02403500 {$10}
        sync.allrd ($0,$1,$2,$7,$8,$9,$10)
// The gates run between the instructions of the first product, which does not need them.
(W)     add (1|M0) r30.0<1>:f r26.0<0;1,0>:f r4.0<0;1,0>:f {$0.dst}
(W)     mul (1|M0) r30.1<1>:f r27.0<0;1,0>:f -1.442695e+00:f {$1.dst}
(W)     cmp (1|M0) (gt)f0.0 null<1>:f r30.0<0;1,0>:f 20.0:f {F@2}
(W)     math.exp (1|M0) r30.2<1>:f r30.1<0;1,0>:f {@2,$11}
(W)     mul (1|M0) r30.3<1>:f r30.0<0;1,0>:f 1.442695e+00:f
(W)     math.exp (1|M0) r30.4<1>:f r30.3<0;1,0>:f {@1,$12}
        sync.allwr ($3,$4,$5,$6)
// K times its head's inverse root, the multiply conv rounds before it stores.
(W)     mul (16|M0) r96.0<1>:f r96.0<1;1,0>:f r13.3<0;1,0>:f
(W)     mul (16|M0) r98.0<1>:f r98.0<1;1,0>:f r13.3<0;1,0>:f
(W)     mul (16|M0) r100.0<1>:f r100.0<1;1,0>:f r13.3<0;1,0>:f
(W)     mul (16|M0) r102.0<1>:f r102.0<1;1,0>:f r13.3<0;1,0>:f
(W)     mul (16|M0) r104.0<1>:f r104.0<1;1,0>:f r13.3<0;1,0>:f
(W)     mul (16|M0) r106.0<1>:f r106.0<1;1,0>:f r13.3<0;1,0>:f
(W)     mul (16|M0) r108.0<1>:f r108.0<1;1,0>:f r13.3<0;1,0>:f
(W)     mul (16|M0) r110.0<1>:f r110.0<1;1,0>:f r13.3<0;1,0>:f
        mul (8|M0) acc0.0<1>:f r39.0<1;1,0>:f r103.0<1;1,0>:f {F@1}
        mul (8|M0) acc1.0<1>:f r55.0<1;1,0>:f r103.0<1;1,0>:f
        mul (8|M0) acc2.0<1>:f r71.0<1;1,0>:f r103.0<1;1,0>:f
        mul (8|M0) acc3.0<1>:f r87.0<1;1,0>:f r103.0<1;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r102.0<1;0>:f r38.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r102.0<1;0>:f r54.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r102.0<1;0>:f r70.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r102.0<1;0>:f r86.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r101.0<1;0>:f r37.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r101.0<1;0>:f r53.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r101.0<1;0>:f r69.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r101.0<1;0>:f r85.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r100.0<1;0>:f r36.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r100.0<1;0>:f r52.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r100.0<1;0>:f r68.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r100.0<1;0>:f r84.0<1>:f
// w = 1 + e, its log, and beside it 1 / (w - 1); the sigmoid's reciprocal.
(W)     add (1|M0) r30.5<1>:f r30.4<0;1,0>:f 1.0:f {$12.dst}
(W)     add (1|M0) r30.6<1>:f r30.2<0;1,0>:f 1.0:f {$11.dst}
(W)     add (1|M0) r30.7<1>:f r30.5<0;1,0>:f -1.0:f {F@2}
(W)     math.log (1|M0) r29.0<1>:f r30.5<0;1,0>:f {@3,$13}
(W)     math.inv (1|M0) r29.1<1>:f r30.6<0;1,0>:f {@2,$12}
(W)     cmp (1|M0) (eq)f1.0 null<1>:f r30.7<0;1,0>:f 0.0:f {F@1}
(W)     math.inv (1|M0) r29.2<1>:f r30.7<0;1,0>:f {@2,$14}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r99.0<1;0>:f r35.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r99.0<1;0>:f r51.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r99.0<1;0>:f r67.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r99.0<1;0>:f r83.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r98.0<1;0>:f r34.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r98.0<1;0>:f r50.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r98.0<1;0>:f r66.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r98.0<1;0>:f r82.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r97.0<1;0>:f r33.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r97.0<1;0>:f r49.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r97.0<1;0>:f r65.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r97.0<1;0>:f r81.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r96.0<1;0>:f r32.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r96.0<1;0>:f r48.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r96.0<1;0>:f r64.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r96.0<1;0>:f r80.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r107.0<1;0>:f r43.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r107.0<1;0>:f r59.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r107.0<1;0>:f r75.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r107.0<1;0>:f r91.0<1>:f
// log1p(e) = log(w) * e / (w - 1): the digits lost in 1 + e cancel. e itself where w is 1.
(W)     mul (1|M0) r29.3<1>:f r29.0<0;1,0>:f r30.4<0;1,0>:f {$13.dst}
        sync.nop null {$14.dst}
(W)     mul (1|M0) r29.3<1>:f r29.3<0;1,0>:f r29.2<0;1,0>:f {F@1}
(W&f1.0) mov (1|M0) r29.3<1>:f r30.4<0;1,0>:f {F@1}
(W)     mul (1|M0) r29.3<1>:f r29.3<0;1,0>:f 6.931472e-01:f {F@1}
(W&f0.0) mov (1|M0) r29.3<1>:f r30.0<0;1,0>:f {F@1}
(W)     mul (1|M0) r29.3<1>:f r29.3<0;1,0>:f 1.442695e+00:f {F@1}
(W)     mul (1|M0) r29.3<1>:f r29.3<0;1,0>:f r5.0<0;1,0>:f {F@1}
(W)     math.exp (1|M0) r29.4<1>:f r29.3<0;1,0>:f {@1,$13}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r106.0<1;0>:f r42.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r106.0<1;0>:f r58.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r106.0<1;0>:f r74.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r106.0<1;0>:f r90.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r105.0<1;0>:f r41.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r105.0<1;0>:f r57.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r105.0<1;0>:f r73.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r105.0<1;0>:f r89.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r104.0<1;0>:f r40.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r104.0<1;0>:f r56.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r104.0<1;0>:f r72.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r104.0<1;0>:f r88.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r111.0<1;0>:f r47.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r111.0<1;0>:f r63.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r111.0<1;0>:f r79.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r111.0<1;0>:f r95.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r110.0<1;0>:f r46.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r110.0<1;0>:f r62.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r110.0<1;0>:f r78.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r110.0<1;0>:f r94.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r109.0<1;0>:f r45.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r109.0<1;0>:f r61.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r109.0<1;0>:f r77.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r109.0<1;0>:f r93.0<1>:f
        mad (8|M0) r18.0<1>:f acc0.0<1;0>:f r108.0<1;0>:f r44.0<1>:f
        mad (8|M0) r19.0<1>:f acc1.0<1;0>:f r108.0<1;0>:f r60.0<1>:f
        mad (8|M0) r20.0<1>:f acc2.0<1;0>:f r108.0<1;0>:f r76.0<1>:f
        mad (8|M0) r21.0<1>:f acc3.0<1;0>:f r108.0<1;0>:f r92.0<1>:f
// Gather even and odd lanes as raw words, then add: three stages leave one sum a row, in the pair order of gdn.
(W)     mov (8|M0) r22.0<1>:ud r18.1<2;1,0>:ud {F@3}
(W)     mov (8|M0) r23.0<1>:ud r18.0<2;1,0>:ud
(W)     mov (8|M0) r24.0<1>:ud r20.1<2;1,0>:ud {F@1}
(W)     mov (8|M0) r25.0<1>:ud r20.0<2;1,0>:ud
(W)     add (8|M0) r1.0<1>:f r23.0<1;1,0>:f r22.0<1;1,0>:f {I@3}
(W)     add (8|M0) r2.0<1>:f r25.0<1;1,0>:f r24.0<1;1,0>:f {I@1}
(W)     mov (8|M0) r22.0<1>:ud r1.1<2;1,0>:ud {F@1}
(W)     mov (8|M0) r23.0<1>:ud r1.0<2;1,0>:ud
(W)     add (8|M0) r3.0<1>:f r23.0<1;1,0>:f r22.0<1;1,0>:f {I@1}
(W)     mov (4|M0) r22.0<1>:ud r3.1<2;1,0>:ud {F@1}
(W)     mov (4|M0) r23.0<1>:ud r3.0<2;1,0>:ud
(W)     add (4|M0) r26.0<1>:f r23.0<1;1,0>:f r22.0<1;1,0>:f {I@1}
// delta = (value - decay * product) * gate.
        sync.allwr ($2,$12,$13)
(W)     mad (4|M0) r27.0<1>:f r28.0<1;0>:f r26.0<1;0>:f -r29.4<0>:f {F@1}
(W)     mul (4|M0) r31.0<1>:f r27.0<1;1,0>:f r29.1<0;1,0>:f {F@1}
// state = state * decay, rounded, then + K * delta fused.
        mul (8|M0) acc0.0<1>:f r32.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r33.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r34.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r35.0<1;1,0>:f r29.4<0;1,0>:f
        mad (8|M0) r32.0<1>:f acc0.0<1;0>:f r96.0<1;0>:f r31.0<0>:f {F@5}
        mad (8|M0) r33.0<1>:f acc1.0<1;0>:f r97.0<1;0>:f r31.0<0>:f
        mad (8|M0) r34.0<1>:f acc2.0<1;0>:f r98.0<1;0>:f r31.0<0>:f
        mad (8|M0) r35.0<1>:f acc3.0<1;0>:f r99.0<1;0>:f r31.0<0>:f
        mul (8|M0) acc0.0<1>:f r36.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r37.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r38.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r39.0<1;1,0>:f r29.4<0;1,0>:f
        mad (8|M0) r36.0<1>:f acc0.0<1;0>:f r100.0<1;0>:f r31.0<0>:f
        mad (8|M0) r37.0<1>:f acc1.0<1;0>:f r101.0<1;0>:f r31.0<0>:f
        mad (8|M0) r38.0<1>:f acc2.0<1;0>:f r102.0<1;0>:f r31.0<0>:f
        mad (8|M0) r39.0<1>:f acc3.0<1;0>:f r103.0<1;0>:f r31.0<0>:f
        mul (8|M0) acc0.0<1>:f r40.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r41.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r42.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r43.0<1;1,0>:f r29.4<0;1,0>:f
        mad (8|M0) r40.0<1>:f acc0.0<1;0>:f r104.0<1;0>:f r31.0<0>:f
        mad (8|M0) r41.0<1>:f acc1.0<1;0>:f r105.0<1;0>:f r31.0<0>:f
        mad (8|M0) r42.0<1>:f acc2.0<1;0>:f r106.0<1;0>:f r31.0<0>:f
        mad (8|M0) r43.0<1>:f acc3.0<1;0>:f r107.0<1;0>:f r31.0<0>:f
        mul (8|M0) acc0.0<1>:f r44.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r45.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r46.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r29.4<0;1,0>:f
        mad (8|M0) r44.0<1>:f acc0.0<1;0>:f r108.0<1;0>:f r31.0<0>:f
        mad (8|M0) r45.0<1>:f acc1.0<1;0>:f r109.0<1;0>:f r31.0<0>:f
        mad (8|M0) r46.0<1>:f acc2.0<1;0>:f r110.0<1;0>:f r31.0<0>:f
        mad (8|M0) r47.0<1>:f acc3.0<1;0>:f r111.0<1;0>:f r31.0<0>:f
        mul (8|M0) acc0.0<1>:f r48.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r49.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r50.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r51.0<1;1,0>:f r29.4<0;1,0>:f
        mad (8|M0) r48.0<1>:f acc0.0<1;0>:f r96.0<1;0>:f r31.1<0>:f
        mad (8|M0) r49.0<1>:f acc1.0<1;0>:f r97.0<1;0>:f r31.1<0>:f
        mad (8|M0) r50.0<1>:f acc2.0<1;0>:f r98.0<1;0>:f r31.1<0>:f
        mad (8|M0) r51.0<1>:f acc3.0<1;0>:f r99.0<1;0>:f r31.1<0>:f
        mul (8|M0) acc0.0<1>:f r52.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r53.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r54.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r55.0<1;1,0>:f r29.4<0;1,0>:f
        mad (8|M0) r52.0<1>:f acc0.0<1;0>:f r100.0<1;0>:f r31.1<0>:f
        mad (8|M0) r53.0<1>:f acc1.0<1;0>:f r101.0<1;0>:f r31.1<0>:f
        mad (8|M0) r54.0<1>:f acc2.0<1;0>:f r102.0<1;0>:f r31.1<0>:f
        mad (8|M0) r55.0<1>:f acc3.0<1;0>:f r103.0<1;0>:f r31.1<0>:f
        mul (8|M0) acc0.0<1>:f r56.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r57.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r58.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r59.0<1;1,0>:f r29.4<0;1,0>:f
        mad (8|M0) r56.0<1>:f acc0.0<1;0>:f r104.0<1;0>:f r31.1<0>:f
        mad (8|M0) r57.0<1>:f acc1.0<1;0>:f r105.0<1;0>:f r31.1<0>:f
        mad (8|M0) r58.0<1>:f acc2.0<1;0>:f r106.0<1;0>:f r31.1<0>:f
        mad (8|M0) r59.0<1>:f acc3.0<1;0>:f r107.0<1;0>:f r31.1<0>:f
        mul (8|M0) acc0.0<1>:f r60.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r61.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r62.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r63.0<1;1,0>:f r29.4<0;1,0>:f
        mad (8|M0) r60.0<1>:f acc0.0<1;0>:f r108.0<1;0>:f r31.1<0>:f
        mad (8|M0) r61.0<1>:f acc1.0<1;0>:f r109.0<1;0>:f r31.1<0>:f
        mad (8|M0) r62.0<1>:f acc2.0<1;0>:f r110.0<1;0>:f r31.1<0>:f
        mad (8|M0) r63.0<1>:f acc3.0<1;0>:f r111.0<1;0>:f r31.1<0>:f
        mul (8|M0) acc0.0<1>:f r64.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r65.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r66.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r67.0<1;1,0>:f r29.4<0;1,0>:f
        mad (8|M0) r64.0<1>:f acc0.0<1;0>:f r96.0<1;0>:f r31.2<0>:f
        mad (8|M0) r65.0<1>:f acc1.0<1;0>:f r97.0<1;0>:f r31.2<0>:f
        mad (8|M0) r66.0<1>:f acc2.0<1;0>:f r98.0<1;0>:f r31.2<0>:f
        mad (8|M0) r67.0<1>:f acc3.0<1;0>:f r99.0<1;0>:f r31.2<0>:f
        mul (8|M0) acc0.0<1>:f r68.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r69.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r70.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r71.0<1;1,0>:f r29.4<0;1,0>:f
        mad (8|M0) r68.0<1>:f acc0.0<1;0>:f r100.0<1;0>:f r31.2<0>:f
        mad (8|M0) r69.0<1>:f acc1.0<1;0>:f r101.0<1;0>:f r31.2<0>:f
        mad (8|M0) r70.0<1>:f acc2.0<1;0>:f r102.0<1;0>:f r31.2<0>:f
        mad (8|M0) r71.0<1>:f acc3.0<1;0>:f r103.0<1;0>:f r31.2<0>:f
        mul (8|M0) acc0.0<1>:f r72.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r73.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r74.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r75.0<1;1,0>:f r29.4<0;1,0>:f
        mad (8|M0) r72.0<1>:f acc0.0<1;0>:f r104.0<1;0>:f r31.2<0>:f
        mad (8|M0) r73.0<1>:f acc1.0<1;0>:f r105.0<1;0>:f r31.2<0>:f
        mad (8|M0) r74.0<1>:f acc2.0<1;0>:f r106.0<1;0>:f r31.2<0>:f
        mad (8|M0) r75.0<1>:f acc3.0<1;0>:f r107.0<1;0>:f r31.2<0>:f
        mul (8|M0) acc0.0<1>:f r76.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r77.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r78.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r79.0<1;1,0>:f r29.4<0;1,0>:f
        mad (8|M0) r76.0<1>:f acc0.0<1;0>:f r108.0<1;0>:f r31.2<0>:f
        mad (8|M0) r77.0<1>:f acc1.0<1;0>:f r109.0<1;0>:f r31.2<0>:f
        mad (8|M0) r78.0<1>:f acc2.0<1;0>:f r110.0<1;0>:f r31.2<0>:f
        mad (8|M0) r79.0<1>:f acc3.0<1;0>:f r111.0<1;0>:f r31.2<0>:f
        mul (8|M0) acc0.0<1>:f r80.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r81.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r82.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r83.0<1;1,0>:f r29.4<0;1,0>:f
        mad (8|M0) r80.0<1>:f acc0.0<1;0>:f r96.0<1;0>:f r31.3<0>:f
        mad (8|M0) r81.0<1>:f acc1.0<1;0>:f r97.0<1;0>:f r31.3<0>:f
        mad (8|M0) r82.0<1>:f acc2.0<1;0>:f r98.0<1;0>:f r31.3<0>:f
        mad (8|M0) r83.0<1>:f acc3.0<1;0>:f r99.0<1;0>:f r31.3<0>:f
        mul (8|M0) acc0.0<1>:f r84.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r85.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r86.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r87.0<1;1,0>:f r29.4<0;1,0>:f
        mad (8|M0) r84.0<1>:f acc0.0<1;0>:f r100.0<1;0>:f r31.3<0>:f
        mad (8|M0) r85.0<1>:f acc1.0<1;0>:f r101.0<1;0>:f r31.3<0>:f
        mad (8|M0) r86.0<1>:f acc2.0<1;0>:f r102.0<1;0>:f r31.3<0>:f
        mad (8|M0) r87.0<1>:f acc3.0<1;0>:f r103.0<1;0>:f r31.3<0>:f
        mul (8|M0) acc0.0<1>:f r88.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r89.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r90.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r91.0<1;1,0>:f r29.4<0;1,0>:f
        mad (8|M0) r88.0<1>:f acc0.0<1;0>:f r104.0<1;0>:f r31.3<0>:f
        mad (8|M0) r89.0<1>:f acc1.0<1;0>:f r105.0<1;0>:f r31.3<0>:f
        mad (8|M0) r90.0<1>:f acc2.0<1;0>:f r106.0<1;0>:f r31.3<0>:f
        mad (8|M0) r91.0<1>:f acc3.0<1;0>:f r107.0<1;0>:f r31.3<0>:f
        mul (8|M0) acc0.0<1>:f r92.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r93.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r94.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r95.0<1;1,0>:f r29.4<0;1,0>:f
        mad (8|M0) r92.0<1>:f acc0.0<1;0>:f r108.0<1;0>:f r31.3<0>:f
        mad (8|M0) r93.0<1>:f acc1.0<1;0>:f r109.0<1;0>:f r31.3<0>:f
        mad (8|M0) r94.0<1>:f acc2.0<1;0>:f r110.0<1;0>:f r31.3<0>:f
        mad (8|M0) r95.0<1>:f acc3.0<1;0>:f r111.0<1;0>:f r31.3<0>:f
// The state goes out while the second product runs; the registers of K hold the addresses, eight at a time.
        add (8|M0) r7.0<1>:ud r8.0<1;1,0>:ud 0:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r96.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r96.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r9.0<1;1,0>:ud 0:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r98.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r98.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r10.0<1;1,0>:ud 0:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r100.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r100.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r11.0<1;1,0>:ud 0:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r102.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r102.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r8.0<1;1,0>:ud 512:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r104.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r104.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r9.0<1;1,0>:ud 512:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r106.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r106.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r10.0<1;1,0>:ud 512:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r108.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r108.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r11.0<1;1,0>:ud 512:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r110.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r110.1<2>:ud r16.0<1;1,0>:ud {I@2}
        sync.nop null {A@1}
// The state is next read a whole token or round later: write it past the caches.
        send.ugm (8|M0) null r96 r32:4 0x0 0x04023584 {$0}
        send.ugm (8|M0) null r98 r36:4 0x0 0x04023584 {$1}
        send.ugm (8|M0) null r100 r40:4 0x0 0x04023584 {$2}
        send.ugm (8|M0) null r102 r44:4 0x0 0x04023584 {$3}
        send.ugm (8|M0) null r104 r48:4 0x0 0x04023584 {$4}
        send.ugm (8|M0) null r106 r52:4 0x0 0x04023584 {$5}
        send.ugm (8|M0) null r108 r56:4 0x0 0x04023584 {$6}
        send.ugm (8|M0) null r110 r60:4 0x0 0x04023584 {$11}
        sync.allrd ($0,$1,$2,$3,$4,$5,$6,$11)
        add (8|M0) r7.0<1>:ud r8.0<1;1,0>:ud 1024:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r96.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r96.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r9.0<1;1,0>:ud 1024:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r98.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r98.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r10.0<1;1,0>:ud 1024:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r100.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r100.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r11.0<1;1,0>:ud 1024:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r102.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r102.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r8.0<1;1,0>:ud 1536:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r104.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r104.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r9.0<1;1,0>:ud 1536:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r106.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r106.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r10.0<1;1,0>:ud 1536:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r108.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r108.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r11.0<1;1,0>:ud 1536:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r110.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r110.1<2>:ud r16.0<1;1,0>:ud {I@2}
        sync.nop null {A@1}
        send.ugm (8|M0) null r96 r64:4 0x0 0x04023584 {$0}
        send.ugm (8|M0) null r98 r68:4 0x0 0x04023584 {$1}
        send.ugm (8|M0) null r100 r72:4 0x0 0x04023584 {$2}
        send.ugm (8|M0) null r102 r76:4 0x0 0x04023584 {$3}
        send.ugm (8|M0) null r104 r80:4 0x0 0x04023584 {$4}
        send.ugm (8|M0) null r106 r84:4 0x0 0x04023584 {$5}
        send.ugm (8|M0) null r108 r88:4 0x0 0x04023584 {$6}
        send.ugm (8|M0) null r110 r92:4 0x0 0x04023584 {$11}
        sync.allwr ($7,$8,$9,$10)
(W)     mul (16|M0) r112.0<1>:f r112.0<1;1,0>:f r13.2<0;1,0>:f
(W)     mul (16|M0) r114.0<1>:f r114.0<1;1,0>:f r13.2<0;1,0>:f
(W)     mul (16|M0) r116.0<1>:f r116.0<1;1,0>:f r13.2<0;1,0>:f
(W)     mul (16|M0) r118.0<1>:f r118.0<1;1,0>:f r13.2<0;1,0>:f
(W)     mul (16|M0) r120.0<1>:f r120.0<1;1,0>:f r13.2<0;1,0>:f
(W)     mul (16|M0) r122.0<1>:f r122.0<1;1,0>:f r13.2<0;1,0>:f
(W)     mul (16|M0) r124.0<1>:f r124.0<1;1,0>:f r13.2<0;1,0>:f
(W)     mul (16|M0) r126.0<1>:f r126.0<1;1,0>:f r13.2<0;1,0>:f
        mul (8|M0) acc0.0<1>:f r39.0<1;1,0>:f r119.0<1;1,0>:f {F@1}
        mul (8|M0) acc1.0<1>:f r55.0<1;1,0>:f r119.0<1;1,0>:f
        mul (8|M0) acc2.0<1>:f r71.0<1;1,0>:f r119.0<1;1,0>:f
        mul (8|M0) acc3.0<1>:f r87.0<1;1,0>:f r119.0<1;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r118.0<1;0>:f r38.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r118.0<1;0>:f r54.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r118.0<1;0>:f r70.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r118.0<1;0>:f r86.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r117.0<1;0>:f r37.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r117.0<1;0>:f r53.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r117.0<1;0>:f r69.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r117.0<1;0>:f r85.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r116.0<1;0>:f r36.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r116.0<1;0>:f r52.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r116.0<1;0>:f r68.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r116.0<1;0>:f r84.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r115.0<1;0>:f r35.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r115.0<1;0>:f r51.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r115.0<1;0>:f r67.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r115.0<1;0>:f r83.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r114.0<1;0>:f r34.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r114.0<1;0>:f r50.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r114.0<1;0>:f r66.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r114.0<1;0>:f r82.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r113.0<1;0>:f r33.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r113.0<1;0>:f r49.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r113.0<1;0>:f r65.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r113.0<1;0>:f r81.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r112.0<1;0>:f r32.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r112.0<1;0>:f r48.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r112.0<1;0>:f r64.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r112.0<1;0>:f r80.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r123.0<1;0>:f r43.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r123.0<1;0>:f r59.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r123.0<1;0>:f r75.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r123.0<1;0>:f r91.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r122.0<1;0>:f r42.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r122.0<1;0>:f r58.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r122.0<1;0>:f r74.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r122.0<1;0>:f r90.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r121.0<1;0>:f r41.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r121.0<1;0>:f r57.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r121.0<1;0>:f r73.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r121.0<1;0>:f r89.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r120.0<1;0>:f r40.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r120.0<1;0>:f r56.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r120.0<1;0>:f r72.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r120.0<1;0>:f r88.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r127.0<1;0>:f r47.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r127.0<1;0>:f r63.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r127.0<1;0>:f r79.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r127.0<1;0>:f r95.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r126.0<1;0>:f r46.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r126.0<1;0>:f r62.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r126.0<1;0>:f r78.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r126.0<1;0>:f r94.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r125.0<1;0>:f r45.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r125.0<1;0>:f r61.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r125.0<1;0>:f r77.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r125.0<1;0>:f r93.0<1>:f
        mad (8|M0) r18.0<1>:f acc0.0<1;0>:f r124.0<1;0>:f r44.0<1>:f
        mad (8|M0) r19.0<1>:f acc1.0<1;0>:f r124.0<1;0>:f r60.0<1>:f
        mad (8|M0) r20.0<1>:f acc2.0<1;0>:f r124.0<1;0>:f r76.0<1>:f
        mad (8|M0) r21.0<1>:f acc3.0<1;0>:f r124.0<1;0>:f r92.0<1>:f
(W)     mov (8|M0) r22.0<1>:ud r18.1<2;1,0>:ud {F@3}
(W)     mov (8|M0) r23.0<1>:ud r18.0<2;1,0>:ud
(W)     mov (8|M0) r24.0<1>:ud r20.1<2;1,0>:ud {F@1}
(W)     mov (8|M0) r25.0<1>:ud r20.0<2;1,0>:ud
(W)     add (8|M0) r1.0<1>:f r23.0<1;1,0>:f r22.0<1;1,0>:f {I@3}
(W)     add (8|M0) r2.0<1>:f r25.0<1;1,0>:f r24.0<1;1,0>:f {I@1}
(W)     mov (8|M0) r22.0<1>:ud r1.1<2;1,0>:ud {F@1}
(W)     mov (8|M0) r23.0<1>:ud r1.0<2;1,0>:ud
(W)     add (8|M0) r3.0<1>:f r23.0<1;1,0>:f r22.0<1;1,0>:f {I@1}
(W)     mov (4|M0) r22.0<1>:ud r3.1<2;1,0>:ud {F@1}
(W)     mov (4|M0) r23.0<1>:ud r3.0<2;1,0>:ud
(W)     add (4|M0) r26.0<1>:f r23.0<1;1,0>:f r22.0<1;1,0>:f {I@1}
(W)     mov (1|M0) r7.0<1>:ud r12.5<0;1,0>:ud
(W)     mov (1|M0) r7.1<1>:ud r14.5<0;1,0>:ud
(W)     mul (4|M0) r22.0<1>:f r26.0<1;1,0>:f 0x3DB504F3:f {F@1}
(W)     send.ugm (1|M0) null r7 r22:1 0x0 0x0200B584 {A@1,$14}
Ldone:
(W)     mov (8|M0) r112.0<1>:ud r0.0<1;1,0>:ud
(W)     send.gtwy (1|M0) null r112 null:0 0x0 0x02000010 {EOT,A@1}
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
