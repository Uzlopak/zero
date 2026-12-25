// Qwen4 HC down, up to 32 tokens, 8 adjacent output rows. Each SIMD8 subgroup takes
// one 128-channel part per stream. Lane r is output row r; the eight blocks of 16 channels,
// which the sum adds as a tree, are separate registers.
// r32..159 hold the Q8 weights as [block][channel ^ 4][row]: a weight and its activation in registers with
// equal low bits share a register bank, and reading both stalls. r192..195 hold the scales. The four input
// buffers are r160..175, r176..191, r16..31 and r232..247. Results use r200..231.
L0:
(W)     mov (8|M0) r31.0<1>:ud 0x0:ud
(W)     and (1|M0) r31.2<1>:ud r0.0<0;1,0>:ud 0xFFFFFFC0:ud
(W)     add (1|M0) r31.2<1>:ud r31.2<0;1,0>:ud 0x0:ud {A@1}
(W)     send.dc0 (8|M0) r2 r31 null:0 0x0 0x022843FD {A@1,$0}
(W)     mov (8|M0) r255.0<1>:ud r0.0<1;1,0>:ud
(W)     or (1|M0) cr0.0<1>:ud cr0.0<0;1,0>:ud 0x4C0:uw {A@1}
(W)     mov (8|M0) r1.0<1>:uw 0x76543210:v
(W)     shl (1|M0) r4.0<1>:ud r0.8<0;1,0>:ub 9:w
(W)     shl (1|M0) r4.1<1>:ud r0.1<0;1,0>:ud 16:w
(W)     shr (1|M0) r4.2<1>:ud r4.0<0;1,0>:ud 2:w {A@1}
(W)     add (1|M0) r4.1<1>:ud r4.1<0;1,0>:ud r4.2<0;1,0>:ud {A@1}
(W)     shr (1|M0) r4.2<1>:ud r4.1<0;1,0>:ud 4:w {A@1}
(W)     shl (1|M0) r4.3<1>:ud r0.8<0;1,0>:ub 5:w
(W)     mov (1|M0) r4.5<1>:ud 4:ud
(W)     mov (4|M0) a0.0<1>:ud r2.3<1;1,0>:ud {$0.dst}
(W)     mov (1|M0) a0.4<1>:ud r2.7<0;1,0>:ud
(W)     mov (1|M0) a0.5<1>:ud r3.3<0;1,0>:ud
(W)     mov (1|M0) r249.2<1>:ud r3.2<0;1,0>:ud
// Lane r is output row r. The last group has four gate rows: its upper lanes repeat them.
(W)     cmp (1|M0) (ge)f0.1 null<1>:ud r0.1<0;1,0>:ud 32:uw
(W)     mov (8|M0) r6.0<1>:ud r1.0<1;1,0>:uw {A@1}
(W&f0.1) and (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud 3:uw {A@1}
(W)     shl (8|M0) r7.0<1>:ud r6.0<1;1,0>:ud 9:w {A@1}
(W)     shl (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud 13:w
// Group Y selects a 32-token tile. Packed, norms and low occupy 1 MiB, 512 and 33280 bytes.
(W)     shl (1|M0) r252.0<1>:ud r0.6<0;1,0>:ud 20:w
(W)     shl (1|M0) r253.0<1>:ud r0.6<0;1,0>:ud 9:w
(W)     mul (1|M0) r254.0<1>:ud r0.6<0;1,0>:ud 33280:uw
(W)     add (1|M0) r4.0<1>:ud r4.0<0;1,0>:ud r252.0<0;1,0>:ud {A@1,Compacted}
// m is a multiple of eight. r249.1 counts active four-token panels.
(W)     shl (1|M0) r249.0<1>:ud r0.6<0;1,0>:ud 5:w
(W)     add (1|M0) r249.0<1>:d r2.2<0;1,0>:d -r249.0<0;1,0>:d {I@1,Compacted}
// A group past the last token, or no tokens at all, has nothing to do.
(W)     cmp (1|M0) (le)f0.0 null<1>:d r249.0<0;1,0>:d 0:w {I@1}
(W&f0.0) jmpi Ldone
(W)     sel (1|M0) (lt)f0.0 r249.0<1>:ud r249.0<0;1,0>:ud 32:uw {I@1}
(W)     shr (1|M0) r249.1<1>:ud r249.0<0;1,0>:ud 2:w {I@1}
Lstream:
// Weights: 32 dwords a row, lane = row. Scales: four FP16 a row, one for 32 channels.
(W)     add (8|M0) r10.0<1>:ud r6.0<1;1,0>:ud r4.1<0;1,0>:ud {A@1,Compacted}
(W)     send.ugm (8|M0) r200 r10 null:0 a0.2 0x22804500 {ExBSO,A@1,$0}
(W)     add (8|M0) r11.0<1>:ud r6.0<1;1,0>:ud r4.1<0;1,0>:ud {A@1,Compacted}
(W)     add (8|M0) r11.0<1>:ud r11.0<1;1,0>:ud 32:ud {A@1,Compacted}
(W)     send.ugm (8|M0) r208 r11 null:0 a0.2 0x22804500 {ExBSO,A@1,$1}
(W)     add (8|M0) r12.0<1>:ud r6.0<1;1,0>:ud r4.1<0;1,0>:ud {A@1,Compacted}
(W)     add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud 64:ud {A@1,Compacted}
(W)     send.ugm (8|M0) r216 r12 null:0 a0.2 0x22804500 {ExBSO,A@1,$2}
(W)     add (8|M0) r13.0<1>:ud r6.0<1;1,0>:ud r4.1<0;1,0>:ud {A@1,Compacted}
(W)     add (8|M0) r13.0<1>:ud r13.0<1;1,0>:ud 96:ud {A@1,Compacted}
(W)     send.ugm (8|M0) r224 r13 null:0 a0.2 0x22804500 {ExBSO,A@1,$3}
(W)     add (8|M0) r18.0<1>:ud r7.0<1;1,0>:ud r4.2<0;1,0>:ud {A@1,Compacted}
(W)     send.ugm (8|M0) r192 r18 null:0 a0.3 0x22201500 {ExBSO,A@1,$8}
(W)     add (1|M0) r196.0<1>:ud r4.3<0;1,0>:ud 0:ud {A@1,Compacted}
(W)     add (1|M0) r197.0<1>:ud r4.3<0;1,0>:ud 512:ud {A@1,Compacted}
(W)     add (1|M0) r198.0<1>:ud r4.3<0;1,0>:ud 1024:ud {A@1,Compacted}
(W)     add (1|M0) r199.0<1>:ud r4.3<0;1,0>:ud 1536:ud {A@1,Compacted}
        sync.allwr null
(W)     add (1|M0) r10.0<1>:ud r4.0<0;1,0>:ud 0:ud {A@1,Compacted}
(W)     add (1|M0) r11.0<1>:ud r4.0<0;1,0>:ud 256:ud {A@1,Compacted}
(W)     send.ugm (1|M0) r160 r10 null:0 a0.0 0x2280F500 {ExBSO,A@1,$0}
(W)     send.ugm (1|M0) r168 r11 null:0 a0.0 0x2280F500 {ExBSO,A@1,$1}
(W)     add (1|M0) r12.0<1>:ud r4.0<0;1,0>:ud 32768:ud {A@1}
(W)     add (1|M0) r13.0<1>:ud r4.0<0;1,0>:ud 33024:ud {A@1}
(W)     send.ugm (1|M0) r176 r12 null:0 a0.0 0x2280F500 {ExBSO,A@1,$2}
(W)     send.ugm (1|M0) r184 r13 null:0 a0.0 0x2280F500 {ExBSO,A@1,$3}
(W)     mov (8|M0) r232.0<1>:uw r192.0<2;1,0>:uw
(W)     mov (8|M0) r233.0<1>:uw r192.1<2;1,0>:uw
(W)     mov (8|M0) r234.0<1>:uw r193.0<2;1,0>:uw
(W)     mov (8|M0) r235.0<1>:uw r193.1<2;1,0>:uw
(W)     mov (8|M0) r192.0<1>:f r232.0<1;1,0>:hf {A@1}
(W)     mov (8|M0) r193.0<1>:f r233.0<1;1,0>:hf {A@1}
(W)     mov (8|M0) r194.0<1>:f r234.0<1;1,0>:hf {A@1}
(W)     mov (8|M0) r195.0<1>:f r235.0<1;1,0>:hf {A@1}
(W)     mov (8|M0) r37.0<4>:ub r200.1<4;1,0>:ub
(W)     mov (8|M0) r38.0<4>:ub r200.2<4;1,0>:ub
(W)     mov (8|M0) r39.0<4>:ub r200.3<4;1,0>:ub
(W)     mov (8|M0) r36.0<1>:f r200.0<4;1,0>:b
(W)     mov (8|M0) r37.0<1>:f r37.0<4;1,0>:b {I@3}
(W)     mov (8|M0) r38.0<1>:f r38.0<4;1,0>:b {I@2}
(W)     mov (8|M0) r39.0<1>:f r39.0<4;1,0>:b {I@1}
(W)     mov (8|M0) r33.0<4>:ub r201.1<4;1,0>:ub
(W)     mov (8|M0) r34.0<4>:ub r201.2<4;1,0>:ub
(W)     mov (8|M0) r35.0<4>:ub r201.3<4;1,0>:ub
(W)     mov (8|M0) r32.0<1>:f r201.0<4;1,0>:b
(W)     mov (8|M0) r33.0<1>:f r33.0<4;1,0>:b {I@3}
(W)     mov (8|M0) r34.0<1>:f r34.0<4;1,0>:b {I@2}
(W)     mov (8|M0) r35.0<1>:f r35.0<4;1,0>:b {I@1}
(W)     mov (8|M0) r45.0<4>:ub r202.1<4;1,0>:ub
(W)     mov (8|M0) r46.0<4>:ub r202.2<4;1,0>:ub
(W)     mov (8|M0) r47.0<4>:ub r202.3<4;1,0>:ub
(W)     mov (8|M0) r44.0<1>:f r202.0<4;1,0>:b
(W)     mov (8|M0) r45.0<1>:f r45.0<4;1,0>:b {I@3}
(W)     mov (8|M0) r46.0<1>:f r46.0<4;1,0>:b {I@2}
(W)     mov (8|M0) r47.0<1>:f r47.0<4;1,0>:b {I@1}
(W)     mov (8|M0) r41.0<4>:ub r203.1<4;1,0>:ub
(W)     mov (8|M0) r42.0<4>:ub r203.2<4;1,0>:ub
(W)     mov (8|M0) r43.0<4>:ub r203.3<4;1,0>:ub
(W)     mov (8|M0) r40.0<1>:f r203.0<4;1,0>:b
(W)     mov (8|M0) r41.0<1>:f r41.0<4;1,0>:b {I@3}
(W)     mov (8|M0) r42.0<1>:f r42.0<4;1,0>:b {I@2}
(W)     mov (8|M0) r43.0<1>:f r43.0<4;1,0>:b {I@1}
(W)     mov (8|M0) r53.0<4>:ub r204.1<4;1,0>:ub
(W)     mov (8|M0) r54.0<4>:ub r204.2<4;1,0>:ub
(W)     mov (8|M0) r55.0<4>:ub r204.3<4;1,0>:ub
(W)     mov (8|M0) r52.0<1>:f r204.0<4;1,0>:b
(W)     mov (8|M0) r53.0<1>:f r53.0<4;1,0>:b {I@3}
(W)     mov (8|M0) r54.0<1>:f r54.0<4;1,0>:b {I@2}
(W)     mov (8|M0) r55.0<1>:f r55.0<4;1,0>:b {I@1}
(W)     mov (8|M0) r49.0<4>:ub r205.1<4;1,0>:ub
(W)     mov (8|M0) r50.0<4>:ub r205.2<4;1,0>:ub
(W)     mov (8|M0) r51.0<4>:ub r205.3<4;1,0>:ub
(W)     mov (8|M0) r48.0<1>:f r205.0<4;1,0>:b
(W)     mov (8|M0) r49.0<1>:f r49.0<4;1,0>:b {I@3}
(W)     mov (8|M0) r50.0<1>:f r50.0<4;1,0>:b {I@2}
(W)     mov (8|M0) r51.0<1>:f r51.0<4;1,0>:b {I@1}
(W)     mov (8|M0) r61.0<4>:ub r206.1<4;1,0>:ub
(W)     mov (8|M0) r62.0<4>:ub r206.2<4;1,0>:ub
(W)     mov (8|M0) r63.0<4>:ub r206.3<4;1,0>:ub
(W)     mov (8|M0) r60.0<1>:f r206.0<4;1,0>:b
(W)     mov (8|M0) r61.0<1>:f r61.0<4;1,0>:b {I@3}
(W)     mov (8|M0) r62.0<1>:f r62.0<4;1,0>:b {I@2}
(W)     mov (8|M0) r63.0<1>:f r63.0<4;1,0>:b {I@1}
(W)     mov (8|M0) r57.0<4>:ub r207.1<4;1,0>:ub
(W)     mov (8|M0) r58.0<4>:ub r207.2<4;1,0>:ub
(W)     mov (8|M0) r59.0<4>:ub r207.3<4;1,0>:ub
(W)     mov (8|M0) r56.0<1>:f r207.0<4;1,0>:b
(W)     mov (8|M0) r57.0<1>:f r57.0<4;1,0>:b {I@3}
(W)     mov (8|M0) r58.0<1>:f r58.0<4;1,0>:b {I@2}
(W)     mov (8|M0) r59.0<1>:f r59.0<4;1,0>:b {I@1}
(W)     mov (8|M0) r69.0<4>:ub r208.1<4;1,0>:ub
(W)     mov (8|M0) r70.0<4>:ub r208.2<4;1,0>:ub
(W)     mov (8|M0) r71.0<4>:ub r208.3<4;1,0>:ub
(W)     mov (8|M0) r68.0<1>:f r208.0<4;1,0>:b
(W)     mov (8|M0) r69.0<1>:f r69.0<4;1,0>:b {I@3}
(W)     mov (8|M0) r70.0<1>:f r70.0<4;1,0>:b {I@2}
(W)     mov (8|M0) r71.0<1>:f r71.0<4;1,0>:b {I@1}
(W)     mov (8|M0) r65.0<4>:ub r209.1<4;1,0>:ub
(W)     mov (8|M0) r66.0<4>:ub r209.2<4;1,0>:ub
(W)     mov (8|M0) r67.0<4>:ub r209.3<4;1,0>:ub
(W)     mov (8|M0) r64.0<1>:f r209.0<4;1,0>:b
(W)     mov (8|M0) r65.0<1>:f r65.0<4;1,0>:b {I@3}
(W)     mov (8|M0) r66.0<1>:f r66.0<4;1,0>:b {I@2}
(W)     mov (8|M0) r67.0<1>:f r67.0<4;1,0>:b {I@1}
(W)     mov (8|M0) r77.0<4>:ub r210.1<4;1,0>:ub
(W)     mov (8|M0) r78.0<4>:ub r210.2<4;1,0>:ub
(W)     mov (8|M0) r79.0<4>:ub r210.3<4;1,0>:ub
(W)     mov (8|M0) r76.0<1>:f r210.0<4;1,0>:b
(W)     mov (8|M0) r77.0<1>:f r77.0<4;1,0>:b {I@3}
(W)     mov (8|M0) r78.0<1>:f r78.0<4;1,0>:b {I@2}
(W)     mov (8|M0) r79.0<1>:f r79.0<4;1,0>:b {I@1}
(W)     mov (8|M0) r73.0<4>:ub r211.1<4;1,0>:ub
(W)     mov (8|M0) r74.0<4>:ub r211.2<4;1,0>:ub
(W)     mov (8|M0) r75.0<4>:ub r211.3<4;1,0>:ub
(W)     mov (8|M0) r72.0<1>:f r211.0<4;1,0>:b
(W)     mov (8|M0) r73.0<1>:f r73.0<4;1,0>:b {I@3}
(W)     mov (8|M0) r74.0<1>:f r74.0<4;1,0>:b {I@2}
(W)     mov (8|M0) r75.0<1>:f r75.0<4;1,0>:b {I@1}
(W)     mov (8|M0) r85.0<4>:ub r212.1<4;1,0>:ub
(W)     mov (8|M0) r86.0<4>:ub r212.2<4;1,0>:ub
(W)     mov (8|M0) r87.0<4>:ub r212.3<4;1,0>:ub
(W)     mov (8|M0) r84.0<1>:f r212.0<4;1,0>:b
(W)     mov (8|M0) r85.0<1>:f r85.0<4;1,0>:b {I@3}
(W)     mov (8|M0) r86.0<1>:f r86.0<4;1,0>:b {I@2}
(W)     mov (8|M0) r87.0<1>:f r87.0<4;1,0>:b {I@1}
(W)     mov (8|M0) r81.0<4>:ub r213.1<4;1,0>:ub
(W)     mov (8|M0) r82.0<4>:ub r213.2<4;1,0>:ub
(W)     mov (8|M0) r83.0<4>:ub r213.3<4;1,0>:ub
(W)     mov (8|M0) r80.0<1>:f r213.0<4;1,0>:b
(W)     mov (8|M0) r81.0<1>:f r81.0<4;1,0>:b {I@3}
(W)     mov (8|M0) r82.0<1>:f r82.0<4;1,0>:b {I@2}
(W)     mov (8|M0) r83.0<1>:f r83.0<4;1,0>:b {I@1}
(W)     mov (8|M0) r93.0<4>:ub r214.1<4;1,0>:ub
(W)     mov (8|M0) r94.0<4>:ub r214.2<4;1,0>:ub
(W)     mov (8|M0) r95.0<4>:ub r214.3<4;1,0>:ub
(W)     mov (8|M0) r92.0<1>:f r214.0<4;1,0>:b
(W)     mov (8|M0) r93.0<1>:f r93.0<4;1,0>:b {I@3}
(W)     mov (8|M0) r94.0<1>:f r94.0<4;1,0>:b {I@2}
(W)     mov (8|M0) r95.0<1>:f r95.0<4;1,0>:b {I@1}
(W)     mov (8|M0) r89.0<4>:ub r215.1<4;1,0>:ub
(W)     mov (8|M0) r90.0<4>:ub r215.2<4;1,0>:ub
(W)     mov (8|M0) r91.0<4>:ub r215.3<4;1,0>:ub
(W)     mov (8|M0) r88.0<1>:f r215.0<4;1,0>:b
(W)     mov (8|M0) r89.0<1>:f r89.0<4;1,0>:b {I@3}
(W)     mov (8|M0) r90.0<1>:f r90.0<4;1,0>:b {I@2}
(W)     mov (8|M0) r91.0<1>:f r91.0<4;1,0>:b {I@1}
(W)     mov (8|M0) r101.0<4>:ub r216.1<4;1,0>:ub
(W)     mov (8|M0) r102.0<4>:ub r216.2<4;1,0>:ub
(W)     mov (8|M0) r103.0<4>:ub r216.3<4;1,0>:ub
(W)     mov (8|M0) r100.0<1>:f r216.0<4;1,0>:b
(W)     mov (8|M0) r101.0<1>:f r101.0<4;1,0>:b {I@3}
(W)     mov (8|M0) r102.0<1>:f r102.0<4;1,0>:b {I@2}
(W)     mov (8|M0) r103.0<1>:f r103.0<4;1,0>:b {I@1}
(W)     mov (8|M0) r97.0<4>:ub r217.1<4;1,0>:ub
(W)     mov (8|M0) r98.0<4>:ub r217.2<4;1,0>:ub
(W)     mov (8|M0) r99.0<4>:ub r217.3<4;1,0>:ub
(W)     mov (8|M0) r96.0<1>:f r217.0<4;1,0>:b
(W)     mov (8|M0) r97.0<1>:f r97.0<4;1,0>:b {I@3}
(W)     mov (8|M0) r98.0<1>:f r98.0<4;1,0>:b {I@2}
(W)     mov (8|M0) r99.0<1>:f r99.0<4;1,0>:b {I@1}
(W)     mov (8|M0) r109.0<4>:ub r218.1<4;1,0>:ub
(W)     mov (8|M0) r110.0<4>:ub r218.2<4;1,0>:ub
(W)     mov (8|M0) r111.0<4>:ub r218.3<4;1,0>:ub
(W)     mov (8|M0) r108.0<1>:f r218.0<4;1,0>:b
(W)     mov (8|M0) r109.0<1>:f r109.0<4;1,0>:b {I@3}
(W)     mov (8|M0) r110.0<1>:f r110.0<4;1,0>:b {I@2}
(W)     mov (8|M0) r111.0<1>:f r111.0<4;1,0>:b {I@1}
(W)     mov (8|M0) r105.0<4>:ub r219.1<4;1,0>:ub
(W)     mov (8|M0) r106.0<4>:ub r219.2<4;1,0>:ub
(W)     mov (8|M0) r107.0<4>:ub r219.3<4;1,0>:ub
(W)     mov (8|M0) r104.0<1>:f r219.0<4;1,0>:b
(W)     mov (8|M0) r105.0<1>:f r105.0<4;1,0>:b {I@3}
(W)     mov (8|M0) r106.0<1>:f r106.0<4;1,0>:b {I@2}
(W)     mov (8|M0) r107.0<1>:f r107.0<4;1,0>:b {I@1}
(W)     mov (8|M0) r117.0<4>:ub r220.1<4;1,0>:ub
(W)     mov (8|M0) r118.0<4>:ub r220.2<4;1,0>:ub
(W)     mov (8|M0) r119.0<4>:ub r220.3<4;1,0>:ub
(W)     mov (8|M0) r116.0<1>:f r220.0<4;1,0>:b
(W)     mov (8|M0) r117.0<1>:f r117.0<4;1,0>:b {I@3}
(W)     mov (8|M0) r118.0<1>:f r118.0<4;1,0>:b {I@2}
(W)     mov (8|M0) r119.0<1>:f r119.0<4;1,0>:b {I@1}
(W)     mov (8|M0) r113.0<4>:ub r221.1<4;1,0>:ub
(W)     mov (8|M0) r114.0<4>:ub r221.2<4;1,0>:ub
(W)     mov (8|M0) r115.0<4>:ub r221.3<4;1,0>:ub
(W)     mov (8|M0) r112.0<1>:f r221.0<4;1,0>:b
(W)     mov (8|M0) r113.0<1>:f r113.0<4;1,0>:b {I@3}
(W)     mov (8|M0) r114.0<1>:f r114.0<4;1,0>:b {I@2}
(W)     mov (8|M0) r115.0<1>:f r115.0<4;1,0>:b {I@1}
(W)     mov (8|M0) r125.0<4>:ub r222.1<4;1,0>:ub
(W)     mov (8|M0) r126.0<4>:ub r222.2<4;1,0>:ub
(W)     mov (8|M0) r127.0<4>:ub r222.3<4;1,0>:ub
(W)     mov (8|M0) r124.0<1>:f r222.0<4;1,0>:b
(W)     mov (8|M0) r125.0<1>:f r125.0<4;1,0>:b {I@3}
(W)     mov (8|M0) r126.0<1>:f r126.0<4;1,0>:b {I@2}
(W)     mov (8|M0) r127.0<1>:f r127.0<4;1,0>:b {I@1}
(W)     mov (8|M0) r121.0<4>:ub r223.1<4;1,0>:ub
(W)     mov (8|M0) r122.0<4>:ub r223.2<4;1,0>:ub
(W)     mov (8|M0) r123.0<4>:ub r223.3<4;1,0>:ub
(W)     mov (8|M0) r120.0<1>:f r223.0<4;1,0>:b
(W)     mov (8|M0) r121.0<1>:f r121.0<4;1,0>:b {I@3}
(W)     mov (8|M0) r122.0<1>:f r122.0<4;1,0>:b {I@2}
(W)     mov (8|M0) r123.0<1>:f r123.0<4;1,0>:b {I@1}
(W)     mov (8|M0) r133.0<4>:ub r224.1<4;1,0>:ub
(W)     mov (8|M0) r134.0<4>:ub r224.2<4;1,0>:ub
(W)     mov (8|M0) r135.0<4>:ub r224.3<4;1,0>:ub
(W)     mov (8|M0) r132.0<1>:f r224.0<4;1,0>:b
(W)     mov (8|M0) r133.0<1>:f r133.0<4;1,0>:b {I@3}
(W)     mov (8|M0) r134.0<1>:f r134.0<4;1,0>:b {I@2}
(W)     mov (8|M0) r135.0<1>:f r135.0<4;1,0>:b {I@1}
(W)     mov (8|M0) r129.0<4>:ub r225.1<4;1,0>:ub
(W)     mov (8|M0) r130.0<4>:ub r225.2<4;1,0>:ub
(W)     mov (8|M0) r131.0<4>:ub r225.3<4;1,0>:ub
(W)     mov (8|M0) r128.0<1>:f r225.0<4;1,0>:b
(W)     mov (8|M0) r129.0<1>:f r129.0<4;1,0>:b {I@3}
(W)     mov (8|M0) r130.0<1>:f r130.0<4;1,0>:b {I@2}
(W)     mov (8|M0) r131.0<1>:f r131.0<4;1,0>:b {I@1}
(W)     mov (8|M0) r141.0<4>:ub r226.1<4;1,0>:ub
(W)     mov (8|M0) r142.0<4>:ub r226.2<4;1,0>:ub
(W)     mov (8|M0) r143.0<4>:ub r226.3<4;1,0>:ub
(W)     mov (8|M0) r140.0<1>:f r226.0<4;1,0>:b
(W)     mov (8|M0) r141.0<1>:f r141.0<4;1,0>:b {I@3}
(W)     mov (8|M0) r142.0<1>:f r142.0<4;1,0>:b {I@2}
(W)     mov (8|M0) r143.0<1>:f r143.0<4;1,0>:b {I@1}
(W)     mov (8|M0) r137.0<4>:ub r227.1<4;1,0>:ub
(W)     mov (8|M0) r138.0<4>:ub r227.2<4;1,0>:ub
(W)     mov (8|M0) r139.0<4>:ub r227.3<4;1,0>:ub
(W)     mov (8|M0) r136.0<1>:f r227.0<4;1,0>:b
(W)     mov (8|M0) r137.0<1>:f r137.0<4;1,0>:b {I@3}
(W)     mov (8|M0) r138.0<1>:f r138.0<4;1,0>:b {I@2}
(W)     mov (8|M0) r139.0<1>:f r139.0<4;1,0>:b {I@1}
(W)     mov (8|M0) r149.0<4>:ub r228.1<4;1,0>:ub
(W)     mov (8|M0) r150.0<4>:ub r228.2<4;1,0>:ub
(W)     mov (8|M0) r151.0<4>:ub r228.3<4;1,0>:ub
(W)     mov (8|M0) r148.0<1>:f r228.0<4;1,0>:b
(W)     mov (8|M0) r149.0<1>:f r149.0<4;1,0>:b {I@3}
(W)     mov (8|M0) r150.0<1>:f r150.0<4;1,0>:b {I@2}
(W)     mov (8|M0) r151.0<1>:f r151.0<4;1,0>:b {I@1}
(W)     mov (8|M0) r145.0<4>:ub r229.1<4;1,0>:ub
(W)     mov (8|M0) r146.0<4>:ub r229.2<4;1,0>:ub
(W)     mov (8|M0) r147.0<4>:ub r229.3<4;1,0>:ub
(W)     mov (8|M0) r144.0<1>:f r229.0<4;1,0>:b
(W)     mov (8|M0) r145.0<1>:f r145.0<4;1,0>:b {I@3}
(W)     mov (8|M0) r146.0<1>:f r146.0<4;1,0>:b {I@2}
(W)     mov (8|M0) r147.0<1>:f r147.0<4;1,0>:b {I@1}
(W)     mov (8|M0) r157.0<4>:ub r230.1<4;1,0>:ub
(W)     mov (8|M0) r158.0<4>:ub r230.2<4;1,0>:ub
(W)     mov (8|M0) r159.0<4>:ub r230.3<4;1,0>:ub
(W)     mov (8|M0) r156.0<1>:f r230.0<4;1,0>:b
(W)     mov (8|M0) r157.0<1>:f r157.0<4;1,0>:b {I@3}
(W)     mov (8|M0) r158.0<1>:f r158.0<4;1,0>:b {I@2}
(W)     mov (8|M0) r159.0<1>:f r159.0<4;1,0>:b {I@1}
(W)     mov (8|M0) r153.0<4>:ub r231.1<4;1,0>:ub
(W)     mov (8|M0) r154.0<4>:ub r231.2<4;1,0>:ub
(W)     mov (8|M0) r155.0<4>:ub r231.3<4;1,0>:ub
(W)     mov (8|M0) r152.0<1>:f r231.0<4;1,0>:b
(W)     mov (8|M0) r153.0<1>:f r153.0<4;1,0>:b {I@3}
(W)     mov (8|M0) r154.0<1>:f r154.0<4;1,0>:b {I@2}
(W)     mov (8|M0) r155.0<1>:f r155.0<4;1,0>:b {I@1}
(W)     mov (1|M0) r4.6<1>:ud r249.1<0;1,0>:ud
(W)     add (1|M0) r14.0<1>:ud r4.0<0;1,0>:ud 65536:ud {A@1}
(W)     add (1|M0) r15.0<1>:ud r4.0<0;1,0>:ud 65792:ud {A@1}
(W)     send.ugm (1|M0) r16 r14 null:0 a0.0 0x2280F500 {ExBSO,A@1,$4}
(W)     send.ugm (1|M0) r24 r15 null:0 a0.0 0x2280F500 {ExBSO,A@1,$5}
(W)     add (1|M0) r8.0<1>:ud r4.0<0;1,0>:ud 98304:ud {A@1}
(W)     add (1|M0) r9.0<1>:ud r4.0<0;1,0>:ud 98560:ud {A@1}
(W)     send.ugm (1|M0) r232 r8 null:0 a0.0 0x2280F500 {ExBSO,A@1,$6}
(W)     send.ugm (1|M0) r240 r9 null:0 a0.0 0x2280F500 {ExBSO,A@1,$7}
Lfour:
(W)     add (1|M0) r4.6<1>:d r4.6<0;1,0>:d -1:w
(W)     cmp (1|M0) (ne)f0.0 null<1>:d r4.6<0;1,0>:d 0:w {A@1}
        sync.allwr ($0,$1)
(W)     mul (8|M0) acc0.0<1>:f r39.0<1;1,0>:f r163.0<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc2.0<1>:f r55.0<1;1,0>:f r163.1<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc4.0<1>:f r71.0<1;1,0>:f r163.2<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc6.0<1>:f r87.0<1;1,0>:f r163.3<0;1,0>:f {Compacted}
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r38.0<1;0>:f r162.0<0>:f {Compacted}
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r54.0<1;0>:f r162.1<0>:f {Compacted}
(W)     mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r70.0<1;0>:f r162.2<0>:f {Compacted}
(W)     mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r86.0<1;0>:f r162.3<0>:f {Compacted}
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r37.0<1;0>:f r161.0<0>:f {Compacted}
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r53.0<1;0>:f r161.1<0>:f {Compacted}
(W)     mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r69.0<1;0>:f r161.2<0>:f {Compacted}
(W)     mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r85.0<1;0>:f r161.3<0>:f {Compacted}
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r36.0<1;0>:f r160.0<0>:f {Compacted}
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r52.0<1;0>:f r160.1<0>:f {Compacted}
(W)     mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r68.0<1;0>:f r160.2<0>:f {Compacted}
(W)     mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r84.0<1;0>:f r160.3<0>:f {Compacted}
(W)     mul (8|M0) acc1.0<1>:f r35.0<1;1,0>:f r167.0<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc3.0<1>:f r51.0<1;1,0>:f r167.1<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc5.0<1>:f r67.0<1;1,0>:f r167.2<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc7.0<1>:f r83.0<1;1,0>:f r167.3<0;1,0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r34.0<1;0>:f r166.0<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r50.0<1;0>:f r166.1<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r66.0<1;0>:f r166.2<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r82.0<1;0>:f r166.3<0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r33.0<1;0>:f r165.0<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r49.0<1;0>:f r165.1<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r65.0<1;0>:f r165.2<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r81.0<1;0>:f r165.3<0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r32.0<1;0>:f r164.0<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r48.0<1;0>:f r164.1<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r64.0<1;0>:f r164.2<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r80.0<1;0>:f r164.3<0>:f {Compacted}
(W)     add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f acc1.0<1;1,0>:f
(W)     add (8|M0) acc2.0<1>:f acc2.0<1;1,0>:f acc3.0<1;1,0>:f
(W)     add (8|M0) acc4.0<1>:f acc4.0<1;1,0>:f acc5.0<1;1,0>:f
(W)     add (8|M0) acc6.0<1>:f acc6.0<1;1,0>:f acc7.0<1;1,0>:f
(W)     mul (8|M0) acc1.0<1>:f r47.0<1;1,0>:f r171.0<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc3.0<1>:f r63.0<1;1,0>:f r171.1<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc5.0<1>:f r79.0<1;1,0>:f r171.2<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc7.0<1>:f r95.0<1;1,0>:f r171.3<0;1,0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r46.0<1;0>:f r170.0<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r62.0<1;0>:f r170.1<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r78.0<1;0>:f r170.2<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r94.0<1;0>:f r170.3<0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r45.0<1;0>:f r169.0<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r61.0<1;0>:f r169.1<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r77.0<1;0>:f r169.2<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r93.0<1;0>:f r169.3<0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r44.0<1;0>:f r168.0<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r60.0<1;0>:f r168.1<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r76.0<1;0>:f r168.2<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r92.0<1;0>:f r168.3<0>:f {Compacted}
(W)     add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f acc1.0<1;1,0>:f
(W)     add (8|M0) acc2.0<1>:f acc2.0<1;1,0>:f acc3.0<1;1,0>:f
(W)     add (8|M0) acc4.0<1>:f acc4.0<1;1,0>:f acc5.0<1;1,0>:f
(W)     add (8|M0) acc6.0<1>:f acc6.0<1;1,0>:f acc7.0<1;1,0>:f
(W)     mul (8|M0) acc1.0<1>:f r43.0<1;1,0>:f r175.0<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc3.0<1>:f r59.0<1;1,0>:f r175.1<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc5.0<1>:f r75.0<1;1,0>:f r175.2<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc7.0<1>:f r91.0<1;1,0>:f r175.3<0;1,0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r42.0<1;0>:f r174.0<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r58.0<1;0>:f r174.1<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r74.0<1;0>:f r174.2<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r90.0<1;0>:f r174.3<0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r41.0<1;0>:f r173.0<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r57.0<1;0>:f r173.1<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r73.0<1;0>:f r173.2<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r89.0<1;0>:f r173.3<0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r40.0<1;0>:f r172.0<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r56.0<1;0>:f r172.1<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r72.0<1;0>:f r172.2<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r88.0<1;0>:f r172.3<0>:f {Compacted}
(W)     add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f acc1.0<1;1,0>:f
(W)     add (8|M0) acc2.0<1>:f acc2.0<1;1,0>:f acc3.0<1;1,0>:f
(W)     add (8|M0) acc4.0<1>:f acc4.0<1;1,0>:f acc5.0<1;1,0>:f
(W)     add (8|M0) acc6.0<1>:f acc6.0<1;1,0>:f acc7.0<1;1,0>:f
(W)     mul (8|M0) r200.0<1>:f acc0.0<1;1,0>:f r192.0<1;1,0>:f {Compacted}
(W)     mul (8|M0) r201.0<1>:f acc2.0<1;1,0>:f r192.0<1;1,0>:f {Compacted}
(W)     mul (8|M0) r202.0<1>:f acc4.0<1;1,0>:f r193.0<1;1,0>:f {Compacted}
(W)     mul (8|M0) r203.0<1>:f acc6.0<1;1,0>:f r193.0<1;1,0>:f {Compacted}
(W)     mul (8|M0) acc0.0<1>:f r103.0<1;1,0>:f r163.4<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc2.0<1>:f r119.0<1;1,0>:f r163.5<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc4.0<1>:f r135.0<1;1,0>:f r163.6<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc6.0<1>:f r151.0<1;1,0>:f r163.7<0;1,0>:f {Compacted}
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r102.0<1;0>:f r162.4<0>:f {Compacted}
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r118.0<1;0>:f r162.5<0>:f {Compacted}
(W)     mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r134.0<1;0>:f r162.6<0>:f {Compacted}
(W)     mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r150.0<1;0>:f r162.7<0>:f {Compacted}
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r101.0<1;0>:f r161.4<0>:f {Compacted}
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r117.0<1;0>:f r161.5<0>:f {Compacted}
(W)     mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r133.0<1;0>:f r161.6<0>:f {Compacted}
(W)     mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r149.0<1;0>:f r161.7<0>:f {Compacted}
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r100.0<1;0>:f r160.4<0>:f {Compacted}
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r116.0<1;0>:f r160.5<0>:f {Compacted}
(W)     mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r132.0<1;0>:f r160.6<0>:f {Compacted}
(W)     mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r148.0<1;0>:f r160.7<0>:f {Compacted}
(W)     mul (8|M0) acc1.0<1>:f r99.0<1;1,0>:f r167.4<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc3.0<1>:f r115.0<1;1,0>:f r167.5<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc5.0<1>:f r131.0<1;1,0>:f r167.6<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc7.0<1>:f r147.0<1;1,0>:f r167.7<0;1,0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r98.0<1;0>:f r166.4<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r114.0<1;0>:f r166.5<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r130.0<1;0>:f r166.6<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r146.0<1;0>:f r166.7<0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r97.0<1;0>:f r165.4<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r113.0<1;0>:f r165.5<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r129.0<1;0>:f r165.6<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r145.0<1;0>:f r165.7<0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r96.0<1;0>:f r164.4<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r112.0<1;0>:f r164.5<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r128.0<1;0>:f r164.6<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r144.0<1;0>:f r164.7<0>:f {Compacted}
(W)     add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f acc1.0<1;1,0>:f
(W)     add (8|M0) acc2.0<1>:f acc2.0<1;1,0>:f acc3.0<1;1,0>:f
(W)     add (8|M0) acc4.0<1>:f acc4.0<1;1,0>:f acc5.0<1;1,0>:f
(W)     add (8|M0) acc6.0<1>:f acc6.0<1;1,0>:f acc7.0<1;1,0>:f
(W)     mul (8|M0) acc1.0<1>:f r111.0<1;1,0>:f r171.4<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc3.0<1>:f r127.0<1;1,0>:f r171.5<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc5.0<1>:f r143.0<1;1,0>:f r171.6<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc7.0<1>:f r159.0<1;1,0>:f r171.7<0;1,0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r110.0<1;0>:f r170.4<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r126.0<1;0>:f r170.5<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r142.0<1;0>:f r170.6<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r158.0<1;0>:f r170.7<0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r109.0<1;0>:f r169.4<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r125.0<1;0>:f r169.5<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r141.0<1;0>:f r169.6<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r157.0<1;0>:f r169.7<0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r108.0<1;0>:f r168.4<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r124.0<1;0>:f r168.5<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r140.0<1;0>:f r168.6<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r156.0<1;0>:f r168.7<0>:f {Compacted}
(W)     add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f acc1.0<1;1,0>:f
(W)     add (8|M0) acc2.0<1>:f acc2.0<1;1,0>:f acc3.0<1;1,0>:f
(W)     add (8|M0) acc4.0<1>:f acc4.0<1;1,0>:f acc5.0<1;1,0>:f
(W)     add (8|M0) acc6.0<1>:f acc6.0<1;1,0>:f acc7.0<1;1,0>:f
(W)     mul (8|M0) acc1.0<1>:f r107.0<1;1,0>:f r175.4<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc3.0<1>:f r123.0<1;1,0>:f r175.5<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc5.0<1>:f r139.0<1;1,0>:f r175.6<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc7.0<1>:f r155.0<1;1,0>:f r175.7<0;1,0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r106.0<1;0>:f r174.4<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r122.0<1;0>:f r174.5<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r138.0<1;0>:f r174.6<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r154.0<1;0>:f r174.7<0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r105.0<1;0>:f r173.4<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r121.0<1;0>:f r173.5<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r137.0<1;0>:f r173.6<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r153.0<1;0>:f r173.7<0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r104.0<1;0>:f r172.4<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r120.0<1;0>:f r172.5<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r136.0<1;0>:f r172.6<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r152.0<1;0>:f r172.7<0>:f {Compacted}
(W)     add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f acc1.0<1;1,0>:f
(W)     add (8|M0) acc2.0<1>:f acc2.0<1;1,0>:f acc3.0<1;1,0>:f
(W)     add (8|M0) acc4.0<1>:f acc4.0<1;1,0>:f acc5.0<1;1,0>:f
(W)     add (8|M0) acc6.0<1>:f acc6.0<1;1,0>:f acc7.0<1;1,0>:f
(W)     mul (8|M0) r204.0<1>:f acc0.0<1;1,0>:f r194.0<1;1,0>:f {Compacted}
(W)     mul (8|M0) r205.0<1>:f acc2.0<1;1,0>:f r194.0<1;1,0>:f {Compacted}
(W)     mul (8|M0) r206.0<1>:f acc4.0<1;1,0>:f r195.0<1;1,0>:f {Compacted}
(W)     mul (8|M0) r207.0<1>:f acc6.0<1;1,0>:f r195.0<1;1,0>:f {Compacted}
(W&~f0.0) jmpi Lskip0
(W)     add (1|M0) r10.0<1>:ud r10.0<0;1,0>:ud 131072:ud {A@1}
(W)     add (1|M0) r11.0<1>:ud r11.0<0;1,0>:ud 131072:ud {A@1}
(W)     send.ugm (1|M0) r160 r10 null:0 a0.0 0x2280F500 {ExBSO,A@1,$0}
(W)     send.ugm (1|M0) r168 r11 null:0 a0.0 0x2280F500 {ExBSO,A@1,$1}
Lskip0:
        sync.allwr ($2,$3)
(W)     mul (8|M0) acc0.0<1>:f r39.0<1;1,0>:f r179.0<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc2.0<1>:f r55.0<1;1,0>:f r179.1<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc4.0<1>:f r71.0<1;1,0>:f r179.2<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc6.0<1>:f r87.0<1;1,0>:f r179.3<0;1,0>:f {Compacted}
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r38.0<1;0>:f r178.0<0>:f {Compacted}
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r54.0<1;0>:f r178.1<0>:f {Compacted}
(W)     mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r70.0<1;0>:f r178.2<0>:f {Compacted}
(W)     mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r86.0<1;0>:f r178.3<0>:f {Compacted}
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r37.0<1;0>:f r177.0<0>:f {Compacted}
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r53.0<1;0>:f r177.1<0>:f {Compacted}
(W)     mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r69.0<1;0>:f r177.2<0>:f {Compacted}
(W)     mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r85.0<1;0>:f r177.3<0>:f {Compacted}
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r36.0<1;0>:f r176.0<0>:f {Compacted}
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r52.0<1;0>:f r176.1<0>:f {Compacted}
(W)     mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r68.0<1;0>:f r176.2<0>:f {Compacted}
(W)     mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r84.0<1;0>:f r176.3<0>:f {Compacted}
(W)     mul (8|M0) acc1.0<1>:f r35.0<1;1,0>:f r183.0<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc3.0<1>:f r51.0<1;1,0>:f r183.1<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc5.0<1>:f r67.0<1;1,0>:f r183.2<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc7.0<1>:f r83.0<1;1,0>:f r183.3<0;1,0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r34.0<1;0>:f r182.0<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r50.0<1;0>:f r182.1<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r66.0<1;0>:f r182.2<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r82.0<1;0>:f r182.3<0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r33.0<1;0>:f r181.0<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r49.0<1;0>:f r181.1<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r65.0<1;0>:f r181.2<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r81.0<1;0>:f r181.3<0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r32.0<1;0>:f r180.0<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r48.0<1;0>:f r180.1<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r64.0<1;0>:f r180.2<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r80.0<1;0>:f r180.3<0>:f {Compacted}
(W)     add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f acc1.0<1;1,0>:f
(W)     add (8|M0) acc2.0<1>:f acc2.0<1;1,0>:f acc3.0<1;1,0>:f
(W)     add (8|M0) acc4.0<1>:f acc4.0<1;1,0>:f acc5.0<1;1,0>:f
(W)     add (8|M0) acc6.0<1>:f acc6.0<1;1,0>:f acc7.0<1;1,0>:f
(W)     mul (8|M0) acc1.0<1>:f r47.0<1;1,0>:f r187.0<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc3.0<1>:f r63.0<1;1,0>:f r187.1<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc5.0<1>:f r79.0<1;1,0>:f r187.2<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc7.0<1>:f r95.0<1;1,0>:f r187.3<0;1,0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r46.0<1;0>:f r186.0<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r62.0<1;0>:f r186.1<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r78.0<1;0>:f r186.2<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r94.0<1;0>:f r186.3<0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r45.0<1;0>:f r185.0<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r61.0<1;0>:f r185.1<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r77.0<1;0>:f r185.2<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r93.0<1;0>:f r185.3<0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r44.0<1;0>:f r184.0<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r60.0<1;0>:f r184.1<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r76.0<1;0>:f r184.2<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r92.0<1;0>:f r184.3<0>:f {Compacted}
(W)     add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f acc1.0<1;1,0>:f
(W)     add (8|M0) acc2.0<1>:f acc2.0<1;1,0>:f acc3.0<1;1,0>:f
(W)     add (8|M0) acc4.0<1>:f acc4.0<1;1,0>:f acc5.0<1;1,0>:f
(W)     add (8|M0) acc6.0<1>:f acc6.0<1;1,0>:f acc7.0<1;1,0>:f
(W)     mul (8|M0) acc1.0<1>:f r43.0<1;1,0>:f r191.0<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc3.0<1>:f r59.0<1;1,0>:f r191.1<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc5.0<1>:f r75.0<1;1,0>:f r191.2<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc7.0<1>:f r91.0<1;1,0>:f r191.3<0;1,0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r42.0<1;0>:f r190.0<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r58.0<1;0>:f r190.1<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r74.0<1;0>:f r190.2<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r90.0<1;0>:f r190.3<0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r41.0<1;0>:f r189.0<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r57.0<1;0>:f r189.1<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r73.0<1;0>:f r189.2<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r89.0<1;0>:f r189.3<0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r40.0<1;0>:f r188.0<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r56.0<1;0>:f r188.1<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r72.0<1;0>:f r188.2<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r88.0<1;0>:f r188.3<0>:f {Compacted}
(W)     add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f acc1.0<1;1,0>:f
(W)     add (8|M0) acc2.0<1>:f acc2.0<1;1,0>:f acc3.0<1;1,0>:f
(W)     add (8|M0) acc4.0<1>:f acc4.0<1;1,0>:f acc5.0<1;1,0>:f
(W)     add (8|M0) acc6.0<1>:f acc6.0<1;1,0>:f acc7.0<1;1,0>:f
(W)     mul (8|M0) r208.0<1>:f acc0.0<1;1,0>:f r192.0<1;1,0>:f {Compacted}
(W)     mul (8|M0) r209.0<1>:f acc2.0<1;1,0>:f r192.0<1;1,0>:f {Compacted}
(W)     mul (8|M0) r210.0<1>:f acc4.0<1;1,0>:f r193.0<1;1,0>:f {Compacted}
(W)     mul (8|M0) r211.0<1>:f acc6.0<1;1,0>:f r193.0<1;1,0>:f {Compacted}
(W)     mul (8|M0) acc0.0<1>:f r103.0<1;1,0>:f r179.4<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc2.0<1>:f r119.0<1;1,0>:f r179.5<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc4.0<1>:f r135.0<1;1,0>:f r179.6<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc6.0<1>:f r151.0<1;1,0>:f r179.7<0;1,0>:f {Compacted}
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r102.0<1;0>:f r178.4<0>:f {Compacted}
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r118.0<1;0>:f r178.5<0>:f {Compacted}
(W)     mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r134.0<1;0>:f r178.6<0>:f {Compacted}
(W)     mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r150.0<1;0>:f r178.7<0>:f {Compacted}
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r101.0<1;0>:f r177.4<0>:f {Compacted}
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r117.0<1;0>:f r177.5<0>:f {Compacted}
(W)     mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r133.0<1;0>:f r177.6<0>:f {Compacted}
(W)     mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r149.0<1;0>:f r177.7<0>:f {Compacted}
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r100.0<1;0>:f r176.4<0>:f {Compacted}
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r116.0<1;0>:f r176.5<0>:f {Compacted}
(W)     mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r132.0<1;0>:f r176.6<0>:f {Compacted}
(W)     mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r148.0<1;0>:f r176.7<0>:f {Compacted}
(W)     mul (8|M0) acc1.0<1>:f r99.0<1;1,0>:f r183.4<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc3.0<1>:f r115.0<1;1,0>:f r183.5<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc5.0<1>:f r131.0<1;1,0>:f r183.6<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc7.0<1>:f r147.0<1;1,0>:f r183.7<0;1,0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r98.0<1;0>:f r182.4<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r114.0<1;0>:f r182.5<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r130.0<1;0>:f r182.6<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r146.0<1;0>:f r182.7<0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r97.0<1;0>:f r181.4<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r113.0<1;0>:f r181.5<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r129.0<1;0>:f r181.6<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r145.0<1;0>:f r181.7<0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r96.0<1;0>:f r180.4<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r112.0<1;0>:f r180.5<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r128.0<1;0>:f r180.6<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r144.0<1;0>:f r180.7<0>:f {Compacted}
(W)     add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f acc1.0<1;1,0>:f
(W)     add (8|M0) acc2.0<1>:f acc2.0<1;1,0>:f acc3.0<1;1,0>:f
(W)     add (8|M0) acc4.0<1>:f acc4.0<1;1,0>:f acc5.0<1;1,0>:f
(W)     add (8|M0) acc6.0<1>:f acc6.0<1;1,0>:f acc7.0<1;1,0>:f
(W)     mul (8|M0) acc1.0<1>:f r111.0<1;1,0>:f r187.4<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc3.0<1>:f r127.0<1;1,0>:f r187.5<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc5.0<1>:f r143.0<1;1,0>:f r187.6<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc7.0<1>:f r159.0<1;1,0>:f r187.7<0;1,0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r110.0<1;0>:f r186.4<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r126.0<1;0>:f r186.5<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r142.0<1;0>:f r186.6<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r158.0<1;0>:f r186.7<0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r109.0<1;0>:f r185.4<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r125.0<1;0>:f r185.5<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r141.0<1;0>:f r185.6<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r157.0<1;0>:f r185.7<0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r108.0<1;0>:f r184.4<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r124.0<1;0>:f r184.5<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r140.0<1;0>:f r184.6<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r156.0<1;0>:f r184.7<0>:f {Compacted}
(W)     add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f acc1.0<1;1,0>:f
(W)     add (8|M0) acc2.0<1>:f acc2.0<1;1,0>:f acc3.0<1;1,0>:f
(W)     add (8|M0) acc4.0<1>:f acc4.0<1;1,0>:f acc5.0<1;1,0>:f
(W)     add (8|M0) acc6.0<1>:f acc6.0<1;1,0>:f acc7.0<1;1,0>:f
(W)     mul (8|M0) acc1.0<1>:f r107.0<1;1,0>:f r191.4<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc3.0<1>:f r123.0<1;1,0>:f r191.5<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc5.0<1>:f r139.0<1;1,0>:f r191.6<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc7.0<1>:f r155.0<1;1,0>:f r191.7<0;1,0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r106.0<1;0>:f r190.4<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r122.0<1;0>:f r190.5<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r138.0<1;0>:f r190.6<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r154.0<1;0>:f r190.7<0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r105.0<1;0>:f r189.4<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r121.0<1;0>:f r189.5<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r137.0<1;0>:f r189.6<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r153.0<1;0>:f r189.7<0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r104.0<1;0>:f r188.4<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r120.0<1;0>:f r188.5<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r136.0<1;0>:f r188.6<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r152.0<1;0>:f r188.7<0>:f {Compacted}
(W)     add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f acc1.0<1;1,0>:f
(W)     add (8|M0) acc2.0<1>:f acc2.0<1;1,0>:f acc3.0<1;1,0>:f
(W)     add (8|M0) acc4.0<1>:f acc4.0<1;1,0>:f acc5.0<1;1,0>:f
(W)     add (8|M0) acc6.0<1>:f acc6.0<1;1,0>:f acc7.0<1;1,0>:f
(W)     mul (8|M0) r212.0<1>:f acc0.0<1;1,0>:f r194.0<1;1,0>:f {Compacted}
(W)     mul (8|M0) r213.0<1>:f acc2.0<1;1,0>:f r194.0<1;1,0>:f {Compacted}
(W)     mul (8|M0) r214.0<1>:f acc4.0<1;1,0>:f r195.0<1;1,0>:f {Compacted}
(W)     mul (8|M0) r215.0<1>:f acc6.0<1;1,0>:f r195.0<1;1,0>:f {Compacted}
(W&~f0.0) jmpi Lskip1
(W)     add (1|M0) r12.0<1>:ud r12.0<0;1,0>:ud 131072:ud {A@1}
(W)     add (1|M0) r13.0<1>:ud r13.0<0;1,0>:ud 131072:ud {A@1}
(W)     send.ugm (1|M0) r176 r12 null:0 a0.0 0x2280F500 {ExBSO,A@1,$2}
(W)     send.ugm (1|M0) r184 r13 null:0 a0.0 0x2280F500 {ExBSO,A@1,$3}
Lskip1:
        sync.allwr ($4,$5)
(W)     mul (8|M0) acc0.0<1>:f r39.0<1;1,0>:f r19.0<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc2.0<1>:f r55.0<1;1,0>:f r19.1<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc4.0<1>:f r71.0<1;1,0>:f r19.2<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc6.0<1>:f r87.0<1;1,0>:f r19.3<0;1,0>:f {Compacted}
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r38.0<1;0>:f r18.0<0>:f {Compacted}
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r54.0<1;0>:f r18.1<0>:f {Compacted}
(W)     mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r70.0<1;0>:f r18.2<0>:f {Compacted}
(W)     mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r86.0<1;0>:f r18.3<0>:f {Compacted}
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r37.0<1;0>:f r17.0<0>:f {Compacted}
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r53.0<1;0>:f r17.1<0>:f {Compacted}
(W)     mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r69.0<1;0>:f r17.2<0>:f {Compacted}
(W)     mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r85.0<1;0>:f r17.3<0>:f {Compacted}
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r36.0<1;0>:f r16.0<0>:f {Compacted}
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r52.0<1;0>:f r16.1<0>:f {Compacted}
(W)     mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r68.0<1;0>:f r16.2<0>:f {Compacted}
(W)     mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r84.0<1;0>:f r16.3<0>:f {Compacted}
(W)     mul (8|M0) acc1.0<1>:f r35.0<1;1,0>:f r23.0<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc3.0<1>:f r51.0<1;1,0>:f r23.1<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc5.0<1>:f r67.0<1;1,0>:f r23.2<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc7.0<1>:f r83.0<1;1,0>:f r23.3<0;1,0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r34.0<1;0>:f r22.0<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r50.0<1;0>:f r22.1<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r66.0<1;0>:f r22.2<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r82.0<1;0>:f r22.3<0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r33.0<1;0>:f r21.0<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r49.0<1;0>:f r21.1<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r65.0<1;0>:f r21.2<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r81.0<1;0>:f r21.3<0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r32.0<1;0>:f r20.0<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r48.0<1;0>:f r20.1<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r64.0<1;0>:f r20.2<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r80.0<1;0>:f r20.3<0>:f {Compacted}
(W)     add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f acc1.0<1;1,0>:f
(W)     add (8|M0) acc2.0<1>:f acc2.0<1;1,0>:f acc3.0<1;1,0>:f
(W)     add (8|M0) acc4.0<1>:f acc4.0<1;1,0>:f acc5.0<1;1,0>:f
(W)     add (8|M0) acc6.0<1>:f acc6.0<1;1,0>:f acc7.0<1;1,0>:f
(W)     mul (8|M0) acc1.0<1>:f r47.0<1;1,0>:f r27.0<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc3.0<1>:f r63.0<1;1,0>:f r27.1<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc5.0<1>:f r79.0<1;1,0>:f r27.2<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc7.0<1>:f r95.0<1;1,0>:f r27.3<0;1,0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r46.0<1;0>:f r26.0<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r62.0<1;0>:f r26.1<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r78.0<1;0>:f r26.2<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r94.0<1;0>:f r26.3<0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r45.0<1;0>:f r25.0<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r61.0<1;0>:f r25.1<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r77.0<1;0>:f r25.2<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r93.0<1;0>:f r25.3<0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r44.0<1;0>:f r24.0<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r60.0<1;0>:f r24.1<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r76.0<1;0>:f r24.2<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r92.0<1;0>:f r24.3<0>:f {Compacted}
(W)     add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f acc1.0<1;1,0>:f
(W)     add (8|M0) acc2.0<1>:f acc2.0<1;1,0>:f acc3.0<1;1,0>:f
(W)     add (8|M0) acc4.0<1>:f acc4.0<1;1,0>:f acc5.0<1;1,0>:f
(W)     add (8|M0) acc6.0<1>:f acc6.0<1;1,0>:f acc7.0<1;1,0>:f
(W)     mul (8|M0) acc1.0<1>:f r43.0<1;1,0>:f r31.0<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc3.0<1>:f r59.0<1;1,0>:f r31.1<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc5.0<1>:f r75.0<1;1,0>:f r31.2<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc7.0<1>:f r91.0<1;1,0>:f r31.3<0;1,0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r42.0<1;0>:f r30.0<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r58.0<1;0>:f r30.1<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r74.0<1;0>:f r30.2<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r90.0<1;0>:f r30.3<0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r41.0<1;0>:f r29.0<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r57.0<1;0>:f r29.1<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r73.0<1;0>:f r29.2<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r89.0<1;0>:f r29.3<0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r40.0<1;0>:f r28.0<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r56.0<1;0>:f r28.1<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r72.0<1;0>:f r28.2<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r88.0<1;0>:f r28.3<0>:f {Compacted}
(W)     add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f acc1.0<1;1,0>:f
(W)     add (8|M0) acc2.0<1>:f acc2.0<1;1,0>:f acc3.0<1;1,0>:f
(W)     add (8|M0) acc4.0<1>:f acc4.0<1;1,0>:f acc5.0<1;1,0>:f
(W)     add (8|M0) acc6.0<1>:f acc6.0<1;1,0>:f acc7.0<1;1,0>:f
(W)     mul (8|M0) r216.0<1>:f acc0.0<1;1,0>:f r192.0<1;1,0>:f {Compacted}
(W)     mul (8|M0) r217.0<1>:f acc2.0<1;1,0>:f r192.0<1;1,0>:f {Compacted}
(W)     mul (8|M0) r218.0<1>:f acc4.0<1;1,0>:f r193.0<1;1,0>:f {Compacted}
(W)     mul (8|M0) r219.0<1>:f acc6.0<1;1,0>:f r193.0<1;1,0>:f {Compacted}
(W)     mul (8|M0) acc0.0<1>:f r103.0<1;1,0>:f r19.4<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc2.0<1>:f r119.0<1;1,0>:f r19.5<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc4.0<1>:f r135.0<1;1,0>:f r19.6<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc6.0<1>:f r151.0<1;1,0>:f r19.7<0;1,0>:f {Compacted}
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r102.0<1;0>:f r18.4<0>:f {Compacted}
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r118.0<1;0>:f r18.5<0>:f {Compacted}
(W)     mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r134.0<1;0>:f r18.6<0>:f {Compacted}
(W)     mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r150.0<1;0>:f r18.7<0>:f {Compacted}
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r101.0<1;0>:f r17.4<0>:f {Compacted}
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r117.0<1;0>:f r17.5<0>:f {Compacted}
(W)     mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r133.0<1;0>:f r17.6<0>:f {Compacted}
(W)     mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r149.0<1;0>:f r17.7<0>:f {Compacted}
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r100.0<1;0>:f r16.4<0>:f {Compacted}
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r116.0<1;0>:f r16.5<0>:f {Compacted}
(W)     mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r132.0<1;0>:f r16.6<0>:f {Compacted}
(W)     mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r148.0<1;0>:f r16.7<0>:f {Compacted}
(W)     mul (8|M0) acc1.0<1>:f r99.0<1;1,0>:f r23.4<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc3.0<1>:f r115.0<1;1,0>:f r23.5<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc5.0<1>:f r131.0<1;1,0>:f r23.6<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc7.0<1>:f r147.0<1;1,0>:f r23.7<0;1,0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r98.0<1;0>:f r22.4<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r114.0<1;0>:f r22.5<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r130.0<1;0>:f r22.6<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r146.0<1;0>:f r22.7<0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r97.0<1;0>:f r21.4<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r113.0<1;0>:f r21.5<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r129.0<1;0>:f r21.6<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r145.0<1;0>:f r21.7<0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r96.0<1;0>:f r20.4<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r112.0<1;0>:f r20.5<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r128.0<1;0>:f r20.6<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r144.0<1;0>:f r20.7<0>:f {Compacted}
(W)     add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f acc1.0<1;1,0>:f
(W)     add (8|M0) acc2.0<1>:f acc2.0<1;1,0>:f acc3.0<1;1,0>:f
(W)     add (8|M0) acc4.0<1>:f acc4.0<1;1,0>:f acc5.0<1;1,0>:f
(W)     add (8|M0) acc6.0<1>:f acc6.0<1;1,0>:f acc7.0<1;1,0>:f
(W)     mul (8|M0) acc1.0<1>:f r111.0<1;1,0>:f r27.4<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc3.0<1>:f r127.0<1;1,0>:f r27.5<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc5.0<1>:f r143.0<1;1,0>:f r27.6<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc7.0<1>:f r159.0<1;1,0>:f r27.7<0;1,0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r110.0<1;0>:f r26.4<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r126.0<1;0>:f r26.5<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r142.0<1;0>:f r26.6<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r158.0<1;0>:f r26.7<0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r109.0<1;0>:f r25.4<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r125.0<1;0>:f r25.5<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r141.0<1;0>:f r25.6<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r157.0<1;0>:f r25.7<0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r108.0<1;0>:f r24.4<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r124.0<1;0>:f r24.5<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r140.0<1;0>:f r24.6<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r156.0<1;0>:f r24.7<0>:f {Compacted}
(W)     add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f acc1.0<1;1,0>:f
(W)     add (8|M0) acc2.0<1>:f acc2.0<1;1,0>:f acc3.0<1;1,0>:f
(W)     add (8|M0) acc4.0<1>:f acc4.0<1;1,0>:f acc5.0<1;1,0>:f
(W)     add (8|M0) acc6.0<1>:f acc6.0<1;1,0>:f acc7.0<1;1,0>:f
(W)     mul (8|M0) acc1.0<1>:f r107.0<1;1,0>:f r31.4<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc3.0<1>:f r123.0<1;1,0>:f r31.5<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc5.0<1>:f r139.0<1;1,0>:f r31.6<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc7.0<1>:f r155.0<1;1,0>:f r31.7<0;1,0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r106.0<1;0>:f r30.4<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r122.0<1;0>:f r30.5<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r138.0<1;0>:f r30.6<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r154.0<1;0>:f r30.7<0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r105.0<1;0>:f r29.4<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r121.0<1;0>:f r29.5<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r137.0<1;0>:f r29.6<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r153.0<1;0>:f r29.7<0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r104.0<1;0>:f r28.4<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r120.0<1;0>:f r28.5<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r136.0<1;0>:f r28.6<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r152.0<1;0>:f r28.7<0>:f {Compacted}
(W)     add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f acc1.0<1;1,0>:f
(W)     add (8|M0) acc2.0<1>:f acc2.0<1;1,0>:f acc3.0<1;1,0>:f
(W)     add (8|M0) acc4.0<1>:f acc4.0<1;1,0>:f acc5.0<1;1,0>:f
(W)     add (8|M0) acc6.0<1>:f acc6.0<1;1,0>:f acc7.0<1;1,0>:f
(W)     mul (8|M0) r220.0<1>:f acc0.0<1;1,0>:f r194.0<1;1,0>:f {Compacted}
(W)     mul (8|M0) r221.0<1>:f acc2.0<1;1,0>:f r194.0<1;1,0>:f {Compacted}
(W)     mul (8|M0) r222.0<1>:f acc4.0<1;1,0>:f r195.0<1;1,0>:f {Compacted}
(W)     mul (8|M0) r223.0<1>:f acc6.0<1;1,0>:f r195.0<1;1,0>:f {Compacted}
(W&~f0.0) jmpi Lskip2
(W)     add (1|M0) r14.0<1>:ud r14.0<0;1,0>:ud 131072:ud {A@1}
(W)     add (1|M0) r15.0<1>:ud r15.0<0;1,0>:ud 131072:ud {A@1}
(W)     send.ugm (1|M0) r16 r14 null:0 a0.0 0x2280F500 {ExBSO,A@1,$4}
(W)     send.ugm (1|M0) r24 r15 null:0 a0.0 0x2280F500 {ExBSO,A@1,$5}
Lskip2:
        sync.allwr ($6,$7)
(W)     mul (8|M0) acc0.0<1>:f r39.0<1;1,0>:f r235.0<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc2.0<1>:f r55.0<1;1,0>:f r235.1<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc4.0<1>:f r71.0<1;1,0>:f r235.2<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc6.0<1>:f r87.0<1;1,0>:f r235.3<0;1,0>:f {Compacted}
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r38.0<1;0>:f r234.0<0>:f {Compacted}
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r54.0<1;0>:f r234.1<0>:f {Compacted}
(W)     mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r70.0<1;0>:f r234.2<0>:f {Compacted}
(W)     mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r86.0<1;0>:f r234.3<0>:f {Compacted}
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r37.0<1;0>:f r233.0<0>:f {Compacted}
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r53.0<1;0>:f r233.1<0>:f {Compacted}
(W)     mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r69.0<1;0>:f r233.2<0>:f {Compacted}
(W)     mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r85.0<1;0>:f r233.3<0>:f {Compacted}
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r36.0<1;0>:f r232.0<0>:f {Compacted}
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r52.0<1;0>:f r232.1<0>:f {Compacted}
(W)     mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r68.0<1;0>:f r232.2<0>:f {Compacted}
(W)     mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r84.0<1;0>:f r232.3<0>:f {Compacted}
(W)     mul (8|M0) acc1.0<1>:f r35.0<1;1,0>:f r239.0<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc3.0<1>:f r51.0<1;1,0>:f r239.1<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc5.0<1>:f r67.0<1;1,0>:f r239.2<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc7.0<1>:f r83.0<1;1,0>:f r239.3<0;1,0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r34.0<1;0>:f r238.0<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r50.0<1;0>:f r238.1<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r66.0<1;0>:f r238.2<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r82.0<1;0>:f r238.3<0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r33.0<1;0>:f r237.0<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r49.0<1;0>:f r237.1<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r65.0<1;0>:f r237.2<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r81.0<1;0>:f r237.3<0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r32.0<1;0>:f r236.0<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r48.0<1;0>:f r236.1<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r64.0<1;0>:f r236.2<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r80.0<1;0>:f r236.3<0>:f {Compacted}
(W)     add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f acc1.0<1;1,0>:f
(W)     add (8|M0) acc2.0<1>:f acc2.0<1;1,0>:f acc3.0<1;1,0>:f
(W)     add (8|M0) acc4.0<1>:f acc4.0<1;1,0>:f acc5.0<1;1,0>:f
(W)     add (8|M0) acc6.0<1>:f acc6.0<1;1,0>:f acc7.0<1;1,0>:f
(W)     mul (8|M0) acc1.0<1>:f r47.0<1;1,0>:f r243.0<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc3.0<1>:f r63.0<1;1,0>:f r243.1<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc5.0<1>:f r79.0<1;1,0>:f r243.2<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc7.0<1>:f r95.0<1;1,0>:f r243.3<0;1,0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r46.0<1;0>:f r242.0<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r62.0<1;0>:f r242.1<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r78.0<1;0>:f r242.2<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r94.0<1;0>:f r242.3<0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r45.0<1;0>:f r241.0<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r61.0<1;0>:f r241.1<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r77.0<1;0>:f r241.2<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r93.0<1;0>:f r241.3<0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r44.0<1;0>:f r240.0<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r60.0<1;0>:f r240.1<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r76.0<1;0>:f r240.2<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r92.0<1;0>:f r240.3<0>:f {Compacted}
(W)     add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f acc1.0<1;1,0>:f
(W)     add (8|M0) acc2.0<1>:f acc2.0<1;1,0>:f acc3.0<1;1,0>:f
(W)     add (8|M0) acc4.0<1>:f acc4.0<1;1,0>:f acc5.0<1;1,0>:f
(W)     add (8|M0) acc6.0<1>:f acc6.0<1;1,0>:f acc7.0<1;1,0>:f
(W)     mul (8|M0) acc1.0<1>:f r43.0<1;1,0>:f r247.0<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc3.0<1>:f r59.0<1;1,0>:f r247.1<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc5.0<1>:f r75.0<1;1,0>:f r247.2<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc7.0<1>:f r91.0<1;1,0>:f r247.3<0;1,0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r42.0<1;0>:f r246.0<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r58.0<1;0>:f r246.1<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r74.0<1;0>:f r246.2<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r90.0<1;0>:f r246.3<0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r41.0<1;0>:f r245.0<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r57.0<1;0>:f r245.1<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r73.0<1;0>:f r245.2<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r89.0<1;0>:f r245.3<0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r40.0<1;0>:f r244.0<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r56.0<1;0>:f r244.1<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r72.0<1;0>:f r244.2<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r88.0<1;0>:f r244.3<0>:f {Compacted}
(W)     add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f acc1.0<1;1,0>:f
(W)     add (8|M0) acc2.0<1>:f acc2.0<1;1,0>:f acc3.0<1;1,0>:f
(W)     add (8|M0) acc4.0<1>:f acc4.0<1;1,0>:f acc5.0<1;1,0>:f
(W)     add (8|M0) acc6.0<1>:f acc6.0<1;1,0>:f acc7.0<1;1,0>:f
(W)     mul (8|M0) r224.0<1>:f acc0.0<1;1,0>:f r192.0<1;1,0>:f {Compacted}
(W)     mul (8|M0) r225.0<1>:f acc2.0<1;1,0>:f r192.0<1;1,0>:f {Compacted}
(W)     mul (8|M0) r226.0<1>:f acc4.0<1;1,0>:f r193.0<1;1,0>:f {Compacted}
(W)     mul (8|M0) r227.0<1>:f acc6.0<1;1,0>:f r193.0<1;1,0>:f {Compacted}
(W)     mul (8|M0) acc0.0<1>:f r103.0<1;1,0>:f r235.4<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc2.0<1>:f r119.0<1;1,0>:f r235.5<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc4.0<1>:f r135.0<1;1,0>:f r235.6<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc6.0<1>:f r151.0<1;1,0>:f r235.7<0;1,0>:f {Compacted}
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r102.0<1;0>:f r234.4<0>:f {Compacted}
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r118.0<1;0>:f r234.5<0>:f {Compacted}
(W)     mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r134.0<1;0>:f r234.6<0>:f {Compacted}
(W)     mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r150.0<1;0>:f r234.7<0>:f {Compacted}
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r101.0<1;0>:f r233.4<0>:f {Compacted}
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r117.0<1;0>:f r233.5<0>:f {Compacted}
(W)     mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r133.0<1;0>:f r233.6<0>:f {Compacted}
(W)     mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r149.0<1;0>:f r233.7<0>:f {Compacted}
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r100.0<1;0>:f r232.4<0>:f {Compacted}
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r116.0<1;0>:f r232.5<0>:f {Compacted}
(W)     mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r132.0<1;0>:f r232.6<0>:f {Compacted}
(W)     mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r148.0<1;0>:f r232.7<0>:f {Compacted}
(W)     mul (8|M0) acc1.0<1>:f r99.0<1;1,0>:f r239.4<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc3.0<1>:f r115.0<1;1,0>:f r239.5<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc5.0<1>:f r131.0<1;1,0>:f r239.6<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc7.0<1>:f r147.0<1;1,0>:f r239.7<0;1,0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r98.0<1;0>:f r238.4<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r114.0<1;0>:f r238.5<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r130.0<1;0>:f r238.6<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r146.0<1;0>:f r238.7<0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r97.0<1;0>:f r237.4<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r113.0<1;0>:f r237.5<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r129.0<1;0>:f r237.6<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r145.0<1;0>:f r237.7<0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r96.0<1;0>:f r236.4<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r112.0<1;0>:f r236.5<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r128.0<1;0>:f r236.6<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r144.0<1;0>:f r236.7<0>:f {Compacted}
(W)     add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f acc1.0<1;1,0>:f
(W)     add (8|M0) acc2.0<1>:f acc2.0<1;1,0>:f acc3.0<1;1,0>:f
(W)     add (8|M0) acc4.0<1>:f acc4.0<1;1,0>:f acc5.0<1;1,0>:f
(W)     add (8|M0) acc6.0<1>:f acc6.0<1;1,0>:f acc7.0<1;1,0>:f
(W)     mul (8|M0) acc1.0<1>:f r111.0<1;1,0>:f r243.4<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc3.0<1>:f r127.0<1;1,0>:f r243.5<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc5.0<1>:f r143.0<1;1,0>:f r243.6<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc7.0<1>:f r159.0<1;1,0>:f r243.7<0;1,0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r110.0<1;0>:f r242.4<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r126.0<1;0>:f r242.5<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r142.0<1;0>:f r242.6<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r158.0<1;0>:f r242.7<0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r109.0<1;0>:f r241.4<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r125.0<1;0>:f r241.5<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r141.0<1;0>:f r241.6<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r157.0<1;0>:f r241.7<0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r108.0<1;0>:f r240.4<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r124.0<1;0>:f r240.5<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r140.0<1;0>:f r240.6<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r156.0<1;0>:f r240.7<0>:f {Compacted}
(W)     add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f acc1.0<1;1,0>:f
(W)     add (8|M0) acc2.0<1>:f acc2.0<1;1,0>:f acc3.0<1;1,0>:f
(W)     add (8|M0) acc4.0<1>:f acc4.0<1;1,0>:f acc5.0<1;1,0>:f
(W)     add (8|M0) acc6.0<1>:f acc6.0<1;1,0>:f acc7.0<1;1,0>:f
(W)     mul (8|M0) acc1.0<1>:f r107.0<1;1,0>:f r247.4<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc3.0<1>:f r123.0<1;1,0>:f r247.5<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc5.0<1>:f r139.0<1;1,0>:f r247.6<0;1,0>:f {Compacted}
(W)     mul (8|M0) acc7.0<1>:f r155.0<1;1,0>:f r247.7<0;1,0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r106.0<1;0>:f r246.4<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r122.0<1;0>:f r246.5<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r138.0<1;0>:f r246.6<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r154.0<1;0>:f r246.7<0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r105.0<1;0>:f r245.4<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r121.0<1;0>:f r245.5<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r137.0<1;0>:f r245.6<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r153.0<1;0>:f r245.7<0>:f {Compacted}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r104.0<1;0>:f r244.4<0>:f {Compacted}
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r120.0<1;0>:f r244.5<0>:f {Compacted}
(W)     mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r136.0<1;0>:f r244.6<0>:f {Compacted}
(W)     mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r152.0<1;0>:f r244.7<0>:f {Compacted}
(W)     add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f acc1.0<1;1,0>:f
(W)     add (8|M0) acc2.0<1>:f acc2.0<1;1,0>:f acc3.0<1;1,0>:f
(W)     add (8|M0) acc4.0<1>:f acc4.0<1;1,0>:f acc5.0<1;1,0>:f
(W)     add (8|M0) acc6.0<1>:f acc6.0<1;1,0>:f acc7.0<1;1,0>:f
(W)     mul (8|M0) r228.0<1>:f acc0.0<1;1,0>:f r194.0<1;1,0>:f {Compacted}
(W)     mul (8|M0) r229.0<1>:f acc2.0<1;1,0>:f r194.0<1;1,0>:f {Compacted}
(W)     mul (8|M0) r230.0<1>:f acc4.0<1;1,0>:f r195.0<1;1,0>:f {Compacted}
(W)     mul (8|M0) r231.0<1>:f acc6.0<1;1,0>:f r195.0<1;1,0>:f {Compacted}
(W&~f0.0) jmpi Lskip3
(W)     add (1|M0) r8.0<1>:ud r8.0<0;1,0>:ud 131072:ud {A@1}
(W)     add (1|M0) r9.0<1>:ud r9.0<0;1,0>:ud 131072:ud {A@1}
(W)     send.ugm (1|M0) r232 r8 null:0 a0.0 0x2280F500 {ExBSO,A@1,$6}
(W)     send.ugm (1|M0) r240 r9 null:0 a0.0 0x2280F500 {ExBSO,A@1,$7}
Lskip3:
// Add the eight channel blocks at distances 4, 2 and 1. Every lane is a row, so nothing moves between lanes.
(W)     add (8|M0) r200.0<1>:f r200.0<1;1,0>:f r204.0<1;1,0>:f {F@1,Compacted}
(W)     add (8|M0) r201.0<1>:f r201.0<1;1,0>:f r205.0<1;1,0>:f {Compacted}
(W)     add (8|M0) r202.0<1>:f r202.0<1;1,0>:f r206.0<1;1,0>:f {Compacted}
(W)     add (8|M0) r203.0<1>:f r203.0<1;1,0>:f r207.0<1;1,0>:f {Compacted}
(W)     add (8|M0) r208.0<1>:f r208.0<1;1,0>:f r212.0<1;1,0>:f {Compacted}
(W)     add (8|M0) r209.0<1>:f r209.0<1;1,0>:f r213.0<1;1,0>:f {Compacted}
(W)     add (8|M0) r210.0<1>:f r210.0<1;1,0>:f r214.0<1;1,0>:f {Compacted}
(W)     add (8|M0) r211.0<1>:f r211.0<1;1,0>:f r215.0<1;1,0>:f {Compacted}
(W)     add (8|M0) r216.0<1>:f r216.0<1;1,0>:f r220.0<1;1,0>:f {Compacted}
(W)     add (8|M0) r217.0<1>:f r217.0<1;1,0>:f r221.0<1;1,0>:f {Compacted}
(W)     add (8|M0) r218.0<1>:f r218.0<1;1,0>:f r222.0<1;1,0>:f {Compacted}
(W)     add (8|M0) r219.0<1>:f r219.0<1;1,0>:f r223.0<1;1,0>:f {Compacted}
(W)     add (8|M0) r224.0<1>:f r224.0<1;1,0>:f r228.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r225.0<1>:f r225.0<1;1,0>:f r229.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r226.0<1>:f r226.0<1;1,0>:f r230.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r227.0<1>:f r227.0<1;1,0>:f r231.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r200.0<1>:f r200.0<1;1,0>:f r202.0<1;1,0>:f {F@7,Compacted}
(W)     add (8|M0) r201.0<1>:f r201.0<1;1,0>:f r203.0<1;1,0>:f {F@7,Compacted}
(W)     add (8|M0) r208.0<1>:f r208.0<1;1,0>:f r210.0<1;1,0>:f {F@7,Compacted}
(W)     add (8|M0) r209.0<1>:f r209.0<1;1,0>:f r211.0<1;1,0>:f {F@7,Compacted}
(W)     add (8|M0) r216.0<1>:f r216.0<1;1,0>:f r218.0<1;1,0>:f {F@7,Compacted}
(W)     add (8|M0) r217.0<1>:f r217.0<1;1,0>:f r219.0<1;1,0>:f {F@7,Compacted}
(W)     add (8|M0) r224.0<1>:f r224.0<1;1,0>:f r226.0<1;1,0>:f {F@7,Compacted}
(W)     add (8|M0) r225.0<1>:f r225.0<1;1,0>:f r227.0<1;1,0>:f {F@7,Compacted}
(W)     add (8|M0) r200.0<1>:f r200.0<1;1,0>:f r201.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r208.0<1>:f r208.0<1;1,0>:f r209.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r216.0<1>:f r216.0<1;1,0>:f r217.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r224.0<1>:f r224.0<1;1,0>:f r225.0<1;1,0>:f {F@4,Compacted}
// SLM [stream][token][part][row]: one register a token.
(W)     send.slm (1|M0) null r196 r200:1 0x0 0x0200C504 {A@1,$8}
(W)     send.slm (1|M0) null r197 r208:1 0x0 0x0200C504 {A@1,$9}
(W)     send.slm (1|M0) null r198 r216:1 0x0 0x0200C504 {A@1,$10}
(W)     send.slm (1|M0) null r199 r224:1 0x0 0x0200C504 {A@1,$11}
        sync.allrd ($8,$9,$10,$11)
(W&~f0.0) jmpi LnextStream
(W)     add (1|M0) r196.0<1>:ud r196.0<0;1,0>:ud 2048:uw
(W)     add (1|M0) r197.0<1>:ud r197.0<0;1,0>:ud 2048:uw
(W)     add (1|M0) r198.0<1>:ud r198.0<0;1,0>:ud 2048:uw
(W)     add (1|M0) r199.0<1>:ud r199.0<0;1,0>:ud 2048:uw
(W)     jmpi Lfour
LnextStream:
(W)     add (1|M0) r4.0<1>:ud r4.0<0;1,0>:ud 8192:uw
(W)     add (1|M0) r4.1<1>:ud r4.1<0;1,0>:ud 2048:uw
(W)     add (1|M0) r4.2<1>:ud r4.2<0;1,0>:ud 128:uw
(W)     add (1|M0) r4.3<1>:ud r4.3<0;1,0>:ud 16384:uw
(W)     add (1|M0) r4.5<1>:d r4.5<0;1,0>:d -1:w
(W)     and (1|M0) (ne)f0.0 r4.7<1>:ud r4.5<0;1,0>:ud 1:uw {A@1}
(W&f0.0) jmpi Lstream
(W)     mov (8|M0) r240.0<1>:ud r255.0<1;1,0>:ud
        sync.allrd null
(W)     send.slm (1|M0) r251 r240 null:0 0x0 0x0210001F {$11}
(W)     mov (1|M0) r250.2<1>:ud 0:ud
(W)     mov (2|M0) r250.10<1>:ub r240.11<0;1,0>:ub {A@1}
(W)     mov (8|M0) null<1>:ud r251.0<1;1,0>:ud {$11.dst}
(W)     send.gtwy (1|M0) null r250 null:0 0x0 0x02000004 {A@2,$12}
(W)     sync.bar null
(W)     mov (1|M0) r244.0<1>:ud r0.8<0;1,0>:ub
// Lane l sums row l for tokens g and g+16 in subgroup g.
// Visit all 16 parts in order, then reuse the same 32 KiB for the next stream pair.
(W)     shl (1|M0) r10.0<1>:ud r244.0<0;1,0>:ud 4:w {A@1}
(W)     shl (1|M0) r11.0<1>:ud r0.1<0;1,0>:ud 5:w
(W)     mul (1|M0) r12.0<1>:ud r244.0<0;1,0>:ud 1040:uw {A@1}
(W)     shl (1|M0) r14.0<1>:ud r244.0<0;1,0>:ud 9:w {A@1}
(W)     add (1|M0) r12.0<1>:ud r12.0<0;1,0>:ud r11.0<0;1,0>:ud {Compacted}
(W)     add (1|M0) r16.0<1>:ud r14.0<0;1,0>:ud 0:ud {A@1,Compacted}
(W)     send.slm (1|M0) r32 r16 null:0 0x0 0x0280F500 {A@1,$0}
(W)     add (1|M0) r17.0<1>:ud r14.0<0;1,0>:ud 256:ud {A@1,Compacted}
(W)     send.slm (1|M0) r40 r17 null:0 0x0 0x0280F500 {A@1,$1}
(W)     add (1|M0) r18.0<1>:ud r14.0<0;1,0>:ud 16384:ud {A@1}
(W)     send.slm (1|M0) r48 r18 null:0 0x0 0x0280F500 {A@1,$2}
(W)     add (1|M0) r19.0<1>:ud r14.0<0;1,0>:ud 16640:ud {A@1}
(W)     send.slm (1|M0) r56 r19 null:0 0x0 0x0280F500 {A@1,$3}
(W)     add (1|M0) r20.0<1>:ud r14.0<0;1,0>:ud 8192:ud {A@1}
(W)     send.slm (1|M0) r64 r20 null:0 0x0 0x0280F500 {A@1,$4}
(W)     add (1|M0) r21.0<1>:ud r14.0<0;1,0>:ud 8448:ud {A@1}
(W)     send.slm (1|M0) r72 r21 null:0 0x0 0x0280F500 {A@1,$5}
(W)     add (1|M0) r22.0<1>:ud r14.0<0;1,0>:ud 24576:ud {A@1}
(W)     send.slm (1|M0) r80 r22 null:0 0x0 0x0280F500 {A@1,$6}
(W)     add (1|M0) r23.0<1>:ud r14.0<0;1,0>:ud 24832:ud {A@1}
(W)     send.slm (1|M0) r88 r23 null:0 0x0 0x0280F500 {A@1,$7}
        sync.allwr null
(W)     add (8|M0) r96.0<1>:f r32.0<1;1,0>:f 0.0:f {Compacted}
(W)     add (8|M0) r97.0<1>:f r48.0<1;1,0>:f 0.0:f {Compacted}
(W)     add (8|M0) r98.0<1>:f r64.0<1;1,0>:f 0.0:f {Compacted}
(W)     add (8|M0) r99.0<1>:f r80.0<1;1,0>:f 0.0:f {Compacted}
(W)     add (8|M0) r96.0<1>:f r33.0<1;1,0>:f r96.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r97.0<1>:f r49.0<1;1,0>:f r97.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r98.0<1>:f r65.0<1;1,0>:f r98.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r99.0<1>:f r81.0<1;1,0>:f r99.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r96.0<1>:f r34.0<1;1,0>:f r96.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r97.0<1>:f r50.0<1;1,0>:f r97.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r98.0<1>:f r66.0<1;1,0>:f r98.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r99.0<1>:f r82.0<1;1,0>:f r99.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r96.0<1>:f r35.0<1;1,0>:f r96.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r97.0<1>:f r51.0<1;1,0>:f r97.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r98.0<1>:f r67.0<1;1,0>:f r98.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r99.0<1>:f r83.0<1;1,0>:f r99.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r96.0<1>:f r36.0<1;1,0>:f r96.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r97.0<1>:f r52.0<1;1,0>:f r97.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r98.0<1>:f r68.0<1;1,0>:f r98.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r99.0<1>:f r84.0<1;1,0>:f r99.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r96.0<1>:f r37.0<1;1,0>:f r96.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r97.0<1>:f r53.0<1;1,0>:f r97.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r98.0<1>:f r69.0<1;1,0>:f r98.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r99.0<1>:f r85.0<1;1,0>:f r99.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r96.0<1>:f r38.0<1;1,0>:f r96.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r97.0<1>:f r54.0<1;1,0>:f r97.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r98.0<1>:f r70.0<1;1,0>:f r98.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r99.0<1>:f r86.0<1;1,0>:f r99.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r96.0<1>:f r39.0<1;1,0>:f r96.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r97.0<1>:f r55.0<1;1,0>:f r97.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r98.0<1>:f r71.0<1;1,0>:f r98.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r99.0<1>:f r87.0<1;1,0>:f r99.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r96.0<1>:f r40.0<1;1,0>:f r96.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r97.0<1>:f r56.0<1;1,0>:f r97.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r98.0<1>:f r72.0<1;1,0>:f r98.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r99.0<1>:f r88.0<1;1,0>:f r99.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r96.0<1>:f r41.0<1;1,0>:f r96.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r97.0<1>:f r57.0<1;1,0>:f r97.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r98.0<1>:f r73.0<1;1,0>:f r98.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r99.0<1>:f r89.0<1;1,0>:f r99.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r96.0<1>:f r42.0<1;1,0>:f r96.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r97.0<1>:f r58.0<1;1,0>:f r97.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r98.0<1>:f r74.0<1;1,0>:f r98.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r99.0<1>:f r90.0<1;1,0>:f r99.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r96.0<1>:f r43.0<1;1,0>:f r96.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r97.0<1>:f r59.0<1;1,0>:f r97.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r98.0<1>:f r75.0<1;1,0>:f r98.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r99.0<1>:f r91.0<1;1,0>:f r99.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r96.0<1>:f r44.0<1;1,0>:f r96.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r97.0<1>:f r60.0<1;1,0>:f r97.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r98.0<1>:f r76.0<1;1,0>:f r98.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r99.0<1>:f r92.0<1;1,0>:f r99.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r96.0<1>:f r45.0<1;1,0>:f r96.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r97.0<1>:f r61.0<1;1,0>:f r97.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r98.0<1>:f r77.0<1;1,0>:f r98.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r99.0<1>:f r93.0<1;1,0>:f r99.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r96.0<1>:f r46.0<1;1,0>:f r96.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r97.0<1>:f r62.0<1;1,0>:f r97.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r98.0<1>:f r78.0<1;1,0>:f r98.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r99.0<1>:f r94.0<1;1,0>:f r99.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r96.0<1>:f r47.0<1;1,0>:f r96.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r97.0<1>:f r63.0<1;1,0>:f r97.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r98.0<1>:f r79.0<1;1,0>:f r98.0<1;1,0>:f {F@4,Compacted}
(W)     add (8|M0) r99.0<1>:f r95.0<1;1,0>:f r99.0<1;1,0>:f {F@4,Compacted}
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r4.5<0;1,0>:ud 0:uw
(W&f0.0) jmpi Lboth
(W)     mov (8|M0) r3.0<1>:f r96.0<1;1,0>:f {A@1,Compacted}
(W)     mov (8|M0) r5.0<1>:f r97.0<1;1,0>:f {Compacted}
(W)     mov (8|M0) r252.0<1>:f r98.0<1;1,0>:f {A@1,Compacted}
(W)     mov (8|M0) r248.0<1>:f r99.0<1;1,0>:f {Compacted}
(W)     add (1|M0) r4.3<1>:ud r4.3<0;1,0>:ud -32768:d
        sync.allrd null
(W)     send.gtwy (1|M0) null r250 null:0 0x0 0x02000004 {A@1,$12}
(W)     sync.bar null
(W)     jmpi Lstream
Lboth:
(W)     cmp (1|M0) (ge)f0.0 null<1>:ud r244.0<0;1,0>:ud r249.0<0;1,0>:ud
(W&f0.0) jmpi Ldone
(W)     add (1|M0) r12.0<1>:ud r12.0<0;1,0>:ud r254.0<0;1,0>:ud {A@1,Compacted}
(W)     mov (8|M0) r114.0<1>:f r96.0<1;1,0>:f {A@1,Compacted}
(W)     mov (8|M0) r115.0<1>:f r97.0<1;1,0>:f {Compacted}
(W)     mov (8|M0) r112.0<1>:f r3.0<1;1,0>:f {Compacted}
(W)     mov (8|M0) r113.0<1>:f r5.0<1;1,0>:f {Compacted}
Lfinish:
(W)     add (1|M0) r10.0<1>:ud r10.0<0;1,0>:ud r253.0<0;1,0>:ud {A@1,Compacted}
(W)     send.ugm (1|M0) r101 r10 null:0 a0.1 0x2210B500 {ExBSO,A@1,$0}
        sync.nop null {$0.dst,Compacted}
(W)     mul (8|M0) acc0.0<1>:f r112.0<1;1,0>:f r101.0<0;1,0>:f {Compacted}
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r113.0<1;0>:f r101.1<0>:f {Compacted}
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r114.0<1;0>:f r101.2<0>:f {Compacted}
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r115.0<1;0>:f r101.3<0>:f {Compacted}
(W)     mul (8|M0) r7.0<1>:f acc0.0<1;1,0>:f 0.25:f {Compacted}
(W)     cmp (1|M0) (ge)f0.0 null<1>:ud r0.1<0;1,0>:ud 32:uw
(W&f0.0) jmpi Lgate
// The rank rows use the same split exponential and scaled reciprocal as decode.
 mul (8|M0) acc0.0<1>:f r7.0<1;1,0>:f -1.442695e+00:f {A@1}
(W) mov (1|M0) r5.6<1>:f 0xBF317200:f {I@2}
 rndz (8|M0) r4.0<1>:f acc0.0<1;1,0>:f {Compacted}
 cmp (8|M0) (gt)f0.1 null<1>:f r7.0<1;1,0>:f 105.0:f
 mad (8|M0) acc0.0<1>:f -r7.0<1;0>:f r4.0<1;0>:f r5.6<0>:f {Compacted,F@2}
(W) mov (1|M0) r5.6<1>:f 0xB5BFBE8E:f
 cmp (8|M0) (lt)f0.0 null<1>:f r7.0<1;1,0>:f -105.0:f
 mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r4.0<1;0>:f r5.6<0>:f {Compacted,F@2}
 sync.nop null {Compacted,F@1}
 math.exp (8|M0) r4.0<1>:f r4.0<1;1,0>:f {$9}
 mul (8|M0) r3.0<1>:f acc0.0<1;1,0>:f 1.442695e+00:f
(W) mov (1|M0) r5.6<1>:f 0x4F800000:f {Compacted}
 math.exp (8|M0) r3.0<1>:f r3.0<1;1,0>:f {@2,$4}
 sync.nop null {Compacted,$4.dst}
 mul (8|M0) acc0.0<1>:f r4.0<1;1,0>:f r3.0<1;1,0>:f {Compacted,$9.dst}
 add (8|M0) r4.0<1>:f acc0.0<1;1,0>:f 1.0:f {Compacted}
(f0.1) mov (8|M0) r4.0<1>:f 1.0:f
(~f0.0) sel (8|M0) r8.0<1>:f r4.0<1;1,0>:f inf:f {A@1}
 and (8|M0) (eq)f1.0 r9.0<1>:d r8.0<1;1,0>:d 2139095040:d {A@1}
 cmp (8|M0) (ge)f1.1 null<1>:ud r9.0<1;1,0>:ud 0x64000000:ud {I@1}
(f1.0) sel (8|M0) r4.0<1>:f r5.6<0;1,0>:f 1.0:f
 cmp (8|M0) (eq)f0.1 null<1>:d r9.0<1;1,0>:d 0:w
 and (8|M0) (eq)f1.0 null<1>:d r8.0<1;1,0>:d 8388607:d {A@1}
(f1.1) mov (8|M0) r4.0<1>:f 0x2F800000:f
 mul (8|M0) r3.0<1>:f r8.0<1;1,0>:f r4.0<1;1,0>:f {Compacted,F@1}
 math.inv (8|M0) r3.0<1>:f r3.0<1;1,0>:f {@1,$0}
 mul (8|M0) acc0.0<1>:f r3.0<1;1,0>:f r7.0<1;1,0>:f {Compacted,$0.dst}
 mul (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r4.0<1;1,0>:f {Compacted}
(W) mov (1|M0) r4.8<1>:uw 0x1:uw {A@1}
(f0.1) sel (8|M0) r4.0<1>:uw r4.8<0;1,0>:uw 0x0:uw {I@1}
(f1.0) sel (8|M0) r121.0<1>:uw r4.8<0;1,0>:uw 0x0:uw
 or (8|M0) (ne)f0.1 null<1>:uw r4.0<1;1,0>:uw r121.0<1;1,0>:uw {I@1}
(W) not (1|M0) f0.1<1>:uw f0.1<0;1,0>:uw {Compacted}
(f0.1) cmp (8|M0) (eq)f0.1 null<1>:f r7.0<1;1,0>:f r8.0<1;1,0>:f {I@1}
(~f0.1) sel (8|M0) r7.0<1>:f acc0.0<1;1,0>:f 1.0:f
(W)     cmp (1|M0) (ne)f0.0 null<1>:ud r249.2<0;1,0>:ud 0:uw {A@1}
(W&f0.0) jmpi Ltiles
(W)     send.ugm (1|M0) null r12 r7:1 a0.4 0x2200C504 {ExBSO,A@1,$2}
(W)     jmpi Lnext
Ltiles:
// hc_up_mix_gdn loads value r of eight adjacent tokens with one block message.
// Token t, row r: float (t / 8) * 2048 + r * 8 + t % 8. Lane l is row 8 * group + l.
(W)     shl (1|M0) r14.0<1>:ud r0.6<0;1,0>:ud 5:w
(W)     add (1|M0) r14.0<1>:ud r14.0<0;1,0>:ud r244.0<0;1,0>:ud {I@1,Compacted}
(W)     and (1|M0) r14.1<1>:ud r14.0<0;1,0>:ud 0xFFFFFFF8:ud {I@1}
(W)     and (1|M0) r14.2<1>:ud r14.0<0;1,0>:ud 7:ud {Compacted}
(W)     shl (1|M0) r14.1<1>:ud r14.1<0;1,0>:ud 10:w {I@2}
(W)     shl (1|M0) r14.2<1>:ud r14.2<0;1,0>:ud 2:w {I@2}
(W)     shl (1|M0) r14.3<1>:ud r0.1<0;1,0>:ud 8:w
(W)     add3 (1|M0) r14.4<1>:d r14.1<0;0>:d r14.2<0;0>:d r14.3<0>:d {I@1}
(W)     shl (8|M0) r15.0<1>:ud r1.0<1;1,0>:uw 5:w
(W)     add (8|M0) r15.0<1>:ud r15.0<1;1,0>:ud r14.4<0;1,0>:ud {I@1,Compacted}
(W)     send.ugm (8|M0) null r15 r7:1 a0.5 0x22000504 {ExBSO,A@1,$2}
(W)     jmpi Lnext
Lgate:
// Only the four gate rows remain. They bypass SiLU and use a four-word store.
(W)     send.ugm (1|M0) null r12 r7:1 a0.4 0x2200B504 {ExBSO,A@1,$2}
Lnext:
        sync.allrd null
(W)     mov (8|M0) r114.0<1>:f r98.0<1;1,0>:f {A@1,Compacted}
(W)     mov (8|M0) r115.0<1>:f r99.0<1;1,0>:f {Compacted}
(W)     mov (8|M0) r112.0<1>:f r252.0<1;1,0>:f {Compacted}
(W)     mov (8|M0) r113.0<1>:f r248.0<1;1,0>:f {Compacted}
(W)     add (1|M0) r244.0<1>:ud r244.0<0;1,0>:ud 16:uw
(W)     add (1|M0) r12.0<1>:ud r12.0<0;1,0>:ud 16640:uw
(W)     shl (1|M0) r10.0<1>:ud r244.0<0;1,0>:ud 4:w {I@2}
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r244.0<0;1,0>:ud r249.0<0;1,0>:ud {A@1}
(W&f0.0) jmpi Lfinish
Ldone:
(W)     send.gtwy (1|M0) null r255 null:0 0x0 0x02000010 {EOT,A@1}
