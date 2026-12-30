// prefetch-acts-d1 with four output rows a thread instead of two: four threads a group, 256 registers. Every activation
// register read from the L1 cache then feeds four mads, not two. The weights go through shipped's shift into r128..135,
// so x is mad's src1 and the weight its src2 and a NaN in both keeps shipped's payload.
// Logical SIMD16 sums keep the reduction order of ple_bf16_batch.
// Sums: token t, row r, half h (columns mod 16 below or from 8) is r(145 + 8t + 2r + h). The odd base keeps the sum,
// weight and activation of one mad apart in the register banks. Weights of rows 0..3: r104, r108, r68, r72, four each.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r3.0<1>:ud    r0.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r1.7<0;1,0>:d     0:w               {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
// Group x is the token tile and y the row block, so the groups that share weights run one after the other.
// Each step below waits for the one before it in its chain, so the chains run in turns:
// - the eight token indices, inactive rows clamped to the last input, then their byte offsets into r116..123 (widths fit
//   in 16 bits);
// - the group's ids and the weight rows' offsets r124, r125, r76 and r77;
// - the prefetch addresses r127 and r79. All threads of a group read the same activations. So that they do not all miss on
//   a line together, thread s asks for the 256 bytes of tokens 2s and 2s + 1 of the next round's columns into the L1 cache:
//   two gathers nothing reads. r98 and r99 hold their terms until then.
(W)     shl (1|M0)               r2.6<1>:d     r3.1<0;1,0>:d     3:w               {I@3}
(W)     shl (1|M0)               r102.3<1>:d   r3.6<0;1,0>:d     5:w
(W)     shl (1|M0)               r102.2<1>:d   r3.8<0;1,0>:ub    2:w
(W)     mov (8|M0) r100.0<1>:w 0x76543210:v
(W)     add (1|M0) r101.0<1>:d r1.6<0;1,0>:d -1:w
(W)     and (1|M0) r99.0<1>:d r3.8<0;1,0>:ub 3:w
(W)     add (1|M0)               r2.7<1>:d     r1.6<0;1,0>:d     -r2.6<0;1,0>:d   {I@6}
(W)     add (1|M0)               r102.1<1>:d   r102.3<0;1,0>:d   r102.2<0;1,0>:d  {I@5}
(W)     add (8|M0) r100.0<1>:uw r100.0<1;1,0>:uw r2.12<0;1,0>:uw {I@5}
(W)     mul (1|M0) r124.0<1>:ud r102.2<0;1,0>:uw r1.14<0;1,0>:uw {I@2}
(W)     add (1|M0) r99.1<1>:d r1.6<0;1,0>:d -1:w
(W)     shl (1|M0) r99.0<1>:d r99.0<0;1,0>:d 1:w {I@6}
(W)     shl (1|M0) r125.0<1>:ud r1.7<0;1,0>:ud 1:w
(W)     sel (8|M0) (lt)f0.0 r100.0<1>:uw r100.0<1;1,0>:uw r101.0<0;1,0>:uw {I@5}
(W)     shl (1|M0) r124.0<1>:ud r124.0<0;1,0>:ud 1:w {I@5}
(W)     add (1|M0) r99.0<1>:d r99.0<0;1,0>:d r2.6<0;1,0>:d {I@4}
(W)     shl (1|M0) r126.0<1>:ud r1.7<0;1,0>:ud 1:w
(W)     mov (8|M0) r98.0<1>:w 0x76543210:v
(W)     mov (1|M0) r2.5<1>:d 0:w
(W)     mul (8|M0) r101.0<1>:ud r100.0<1;1,0>:uw r1.14<0;1,0>:uw {I@6}
(W)     add (1|M0) r124.0<1>:ud r124.0<0;1,0>:ud r2.1<0;1,0>:ud {I@6}
(W)     sel (1|M0) (lt)f0.0 r99.0<1>:d r99.0<0;1,0>:d r99.1<0;1,0>:d {I@6}
(W)     shl (8|M0) r127.0<1>:ud r98.0<1;1,0>:uw 5:w {I@5}
(W)     mov (1|M0) a0.0<1>:ud r2.3<0;1,0>:ud
(W)     shl (8|M0) r101.0<1>:ud r101.0<1;1,0>:ud 2:w {I@5}
(W)     add (1|M0) r125.0<1>:ud r124.0<0;1,0>:ud r125.0<0;1,0>:ud {I@5}
(W)     add (1|M0) r99.3<1>:d r99.0<0;1,0>:d 1:w {I@5}
(W)     add (8|M0) r127.0<1>:ud r127.0<1;1,0>:ud 256:w {I@5}
(W)     mul (1|M0) r99.0<1>:d r99.0<0;1,0>:d r1.14<0;1,0>:uw {I@7}
(W)     add (1|M0) r76.0<1>:ud r125.0<0;1,0>:ud r126.0<0;1,0>:ud {I@4}
(W)     sel (1|M0) (lt)f0.0 r99.3<1>:d r99.3<0;1,0>:d r99.1<0;1,0>:d {I@4}
(W)     mov (1|M0) r116.0<1>:ud r101.0<0;1,0>:ud {I@7}
(W)     mul (1|M0) r99.3<1>:d r99.3<0;1,0>:d r1.14<0;1,0>:uw {I@2}
(W)     mov (1|M0) r117.0<1>:ud r101.1<0;1,0>:ud
(W)     mov (1|M0) r118.0<1>:ud r101.2<0;1,0>:ud
(W)     shl (1|M0) r99.0<1>:d r99.0<0;1,0>:d 2:w {I@7}
(W)     add (1|M0) r77.0<1>:ud r76.0<0;1,0>:ud r126.0<0;1,0>:ud {I@7}
(W)     mov (1|M0) r119.0<1>:ud r101.3<0;1,0>:ud
(W)     mov (1|M0) r120.0<1>:ud r101.4<0;1,0>:ud
(W)     shl (1|M0) r99.3<1>:d r99.3<0;1,0>:d 2:w {I@7}
(W)     mov (1|M0) r121.0<1>:ud r101.5<0;1,0>:ud
(W)     mov (1|M0) r122.0<1>:ud r101.6<0;1,0>:ud
(W)     mov (1|M0) r123.0<1>:ud r101.7<0;1,0>:ud
(W)     add (8|M0) r79.0<1>:ud r127.0<1;1,0>:ud r99.3<0;1,0>:ud {I@4}
(W)     add (8|M0) r127.0<1>:ud r127.0<1;1,0>:ud r99.0<0;1,0>:ud {I@7}
(W)     mov (1|M0) a0.2<1>:ud r2.2<0;1,0>:ud
(W)     mov (16|M0) r144.0<1>:f 0.0:f
(W)     mov (16|M0) r146.0<1>:f 0.0:f
(W)     mov (16|M0) r148.0<1>:f 0.0:f
(W)     mov (16|M0) r150.0<1>:f 0.0:f
(W)     mov (16|M0) r152.0<1>:f 0.0:f
(W)     mov (16|M0) r154.0<1>:f 0.0:f
(W)     mov (16|M0) r156.0<1>:f 0.0:f
(W)     mov (16|M0) r158.0<1>:f 0.0:f
(W)     mov (16|M0) r160.0<1>:f 0.0:f
(W)     mov (16|M0) r162.0<1>:f 0.0:f
(W)     mov (16|M0) r164.0<1>:f 0.0:f
(W)     mov (16|M0) r166.0<1>:f 0.0:f
(W)     mov (16|M0) r168.0<1>:f 0.0:f
(W)     mov (16|M0) r170.0<1>:f 0.0:f
(W)     mov (16|M0) r172.0<1>:f 0.0:f
(W)     mov (16|M0) r174.0<1>:f 0.0:f
(W)     mov (16|M0) r176.0<1>:f 0.0:f
(W)     mov (16|M0) r178.0<1>:f 0.0:f
(W)     mov (16|M0) r180.0<1>:f 0.0:f
(W)     mov (16|M0) r182.0<1>:f 0.0:f
(W)     mov (16|M0) r184.0<1>:f 0.0:f
(W)     mov (16|M0) r186.0<1>:f 0.0:f
(W)     mov (16|M0) r188.0<1>:f 0.0:f
(W)     mov (16|M0) r190.0<1>:f 0.0:f
(W)     mov (16|M0) r192.0<1>:f 0.0:f
(W)     mov (16|M0) r194.0<1>:f 0.0:f
(W)     mov (16|M0) r196.0<1>:f 0.0:f
(W)     mov (16|M0) r198.0<1>:f 0.0:f
(W)     mov (16|M0) r200.0<1>:f 0.0:f
(W)     mov (16|M0) r202.0<1>:f 0.0:f
(W)     mov (16|M0) r204.0<1>:f 0.0:f
(W)     mov (16|M0) r206.0<1>:f 0.0:f
(W)     mov (16|M0) r208.0<1>:f 0.0:f
L1136:
// Each weight load brings one row's 64 columns (128 bytes). One 256-byte load per token fills r4..67.
        sync.nop null {A@1}
(W)     add (1|M0) r100.2<1>:d r2.5<0;1,0>:d 64:w
(W)     cmp (16|M0) (lt)f1.0 null<1>:d r100.2<0;1,0>:d r1.7<0;1,0>:d {I@1}
(W&f1.0) send.ugm (8|M0) r101 r127 null:0 a0.2 0x22180500 {ExBSO,A@1,$11}
(W&f1.0) send.ugm (8|M0) r78 r79 null:0 a0.2 0x22180500 {ExBSO,$14}
// Weights are read once: streaming in L1 (cache setting 6), so that the activations stay.
(W)     send.ugm (1|M0) r104 r124 null:0 a0.0 0x224CE500 {ExBSO,$1}
(W)     send.ugm (1|M0) r108 r125 null:0 a0.0 0x224CE500 {ExBSO,$2}
(W)     send.ugm (1|M0) r68 r76 null:0 a0.0 0x224CE500 {ExBSO,$12}
(W)     send.ugm (1|M0) r72 r77 null:0 a0.0 0x224CE500 {ExBSO,$13}
(W)     send.ugm (1|M0) r4 r116 null:0 a0.2 0x2288F500 {ExBSO,$3}
(W)     send.ugm (1|M0) r12 r117 null:0 a0.2 0x2288F500 {ExBSO,$4}
(W)     send.ugm (1|M0) r20 r118 null:0 a0.2 0x2288F500 {ExBSO,$5}
(W)     send.ugm (1|M0) r28 r119 null:0 a0.2 0x2288F500 {ExBSO,$6}
(W)     send.ugm (1|M0) r36 r120 null:0 a0.2 0x2288F500 {ExBSO,$7}
(W)     send.ugm (1|M0) r44 r121 null:0 a0.2 0x2288F500 {ExBSO,$8}
(W)     send.ugm (1|M0) r52 r122 null:0 a0.2 0x2288F500 {ExBSO,$9}
(W)     send.ugm (1|M0) r60 r123 null:0 a0.2 0x2288F500 {ExBSO,$10}
(W)     add (1|M0) r2.5<1>:d r2.5<0;1,0>:d 64:w
(W)     cmp (16|M0) (lt)f0.1 null<1>:d r2.5<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
// The weights of the 16 columns as floats (rows 0..3, two each), by shipped's shift. x stays mad's src1 and the weight
// its src2, as in shipped. Each quarter of a round converts them into those of r224..255 where no mad reads two
// registers of one bank group: the sums' and the activations' groups differ from quarter to quarter.
// The F@1 fences stop the next shift overwriting a weight register under the last MADs.
(W)     shl (8|M0) r226.0<1>:ud r104.0<1;1,0>:uw 16:ud {$1.dst}
(W)     shl (8|M0) r239.0<1>:ud r104.8<1;1,0>:uw 16:ud
(W)     shl (8|M0) r238.0<1>:ud r108.0<1;1,0>:uw 16:ud {$2.dst}
(W)     shl (8|M0) r231.0<1>:ud r108.8<1;1,0>:uw 16:ud
(W)     shl (8|M0) r230.0<1>:ud r68.0<1;1,0>:uw 16:ud {$12.dst}
(W)     shl (8|M0) r225.0<1>:ud r68.8<1;1,0>:uw 16:ud
(W)     shl (8|M0) r224.0<1>:ud r72.0<1;1,0>:uw 16:ud {$13.dst}
(W)     shl (8|M0) r227.0<1>:ud r72.8<1;1,0>:uw 16:ud
(W)     add (1|M0) r124.0<1>:d r124.0<0;1,0>:d 128:w
(W)     add (1|M0) r125.0<1>:d r125.0<0;1,0>:d 128:w
(W)     add (1|M0) r76.0<1>:d r76.0<0;1,0>:d 128:w
(W)     add (1|M0) r77.0<1>:d r77.0<0;1,0>:d 128:w
        sync.nop null {A@1}
// Columns 0..15 of the 64.
        mad (8|M0) r145.0<1>:f r145.0<1;0>:f r4.0<1;0>:f r226.0<1>:f {Compacted,$3.dst}
        mad (8|M0) r147.0<1>:f r147.0<1;0>:f r4.0<1;0>:f r238.0<1>:f {Compacted}
        mad (8|M0) r149.0<1>:f r149.0<1;0>:f r4.0<1;0>:f r230.0<1>:f {Compacted}
        mad (8|M0) r151.0<1>:f r151.0<1;0>:f r4.0<1;0>:f r224.0<1>:f {Compacted}
        mad (8|M0) r146.0<1>:f r146.0<1;0>:f r5.0<1;0>:f r239.0<1>:f {Compacted}
        mad (8|M0) r148.0<1>:f r148.0<1;0>:f r5.0<1;0>:f r231.0<1>:f {Compacted}
        mad (8|M0) r150.0<1>:f r150.0<1;0>:f r5.0<1;0>:f r225.0<1>:f {Compacted}
        mad (8|M0) r152.0<1>:f r152.0<1;0>:f r5.0<1;0>:f r227.0<1>:f {Compacted}
        mad (8|M0) r153.0<1>:f r153.0<1;0>:f r12.0<1;0>:f r226.0<1>:f {Compacted,$4.dst}
        mad (8|M0) r155.0<1>:f r155.0<1;0>:f r12.0<1;0>:f r238.0<1>:f {Compacted}
        mad (8|M0) r157.0<1>:f r157.0<1;0>:f r12.0<1;0>:f r230.0<1>:f {Compacted}
        mad (8|M0) r159.0<1>:f r159.0<1;0>:f r12.0<1;0>:f r224.0<1>:f {Compacted}
        mad (8|M0) r154.0<1>:f r154.0<1;0>:f r13.0<1;0>:f r239.0<1>:f {Compacted}
        mad (8|M0) r156.0<1>:f r156.0<1;0>:f r13.0<1;0>:f r231.0<1>:f {Compacted}
        mad (8|M0) r158.0<1>:f r158.0<1;0>:f r13.0<1;0>:f r225.0<1>:f {Compacted}
        mad (8|M0) r160.0<1>:f r160.0<1;0>:f r13.0<1;0>:f r227.0<1>:f {Compacted}
        mad (8|M0) r161.0<1>:f r161.0<1;0>:f r20.0<1;0>:f r226.0<1>:f {Compacted,$5.dst}
        mad (8|M0) r163.0<1>:f r163.0<1;0>:f r20.0<1;0>:f r238.0<1>:f {Compacted}
        mad (8|M0) r165.0<1>:f r165.0<1;0>:f r20.0<1;0>:f r230.0<1>:f {Compacted}
        mad (8|M0) r167.0<1>:f r167.0<1;0>:f r20.0<1;0>:f r224.0<1>:f {Compacted}
        mad (8|M0) r162.0<1>:f r162.0<1;0>:f r21.0<1;0>:f r239.0<1>:f {Compacted}
        mad (8|M0) r164.0<1>:f r164.0<1;0>:f r21.0<1;0>:f r231.0<1>:f {Compacted}
        mad (8|M0) r166.0<1>:f r166.0<1;0>:f r21.0<1;0>:f r225.0<1>:f {Compacted}
        mad (8|M0) r168.0<1>:f r168.0<1;0>:f r21.0<1;0>:f r227.0<1>:f {Compacted}
        mad (8|M0) r169.0<1>:f r169.0<1;0>:f r28.0<1;0>:f r226.0<1>:f {Compacted,$6.dst}
        mad (8|M0) r171.0<1>:f r171.0<1;0>:f r28.0<1;0>:f r238.0<1>:f {Compacted}
        mad (8|M0) r173.0<1>:f r173.0<1;0>:f r28.0<1;0>:f r230.0<1>:f {Compacted}
        mad (8|M0) r175.0<1>:f r175.0<1;0>:f r28.0<1;0>:f r224.0<1>:f {Compacted}
        mad (8|M0) r170.0<1>:f r170.0<1;0>:f r29.0<1;0>:f r239.0<1>:f {Compacted}
        mad (8|M0) r172.0<1>:f r172.0<1;0>:f r29.0<1;0>:f r231.0<1>:f {Compacted}
        mad (8|M0) r174.0<1>:f r174.0<1;0>:f r29.0<1;0>:f r225.0<1>:f {Compacted}
        mad (8|M0) r176.0<1>:f r176.0<1;0>:f r29.0<1;0>:f r227.0<1>:f {Compacted}
        mad (8|M0) r177.0<1>:f r177.0<1;0>:f r36.0<1;0>:f r226.0<1>:f {Compacted,$7.dst}
        mad (8|M0) r179.0<1>:f r179.0<1;0>:f r36.0<1;0>:f r238.0<1>:f {Compacted}
        mad (8|M0) r181.0<1>:f r181.0<1;0>:f r36.0<1;0>:f r230.0<1>:f {Compacted}
        mad (8|M0) r183.0<1>:f r183.0<1;0>:f r36.0<1;0>:f r224.0<1>:f {Compacted}
        mad (8|M0) r178.0<1>:f r178.0<1;0>:f r37.0<1;0>:f r239.0<1>:f {Compacted}
        mad (8|M0) r180.0<1>:f r180.0<1;0>:f r37.0<1;0>:f r231.0<1>:f {Compacted}
        mad (8|M0) r182.0<1>:f r182.0<1;0>:f r37.0<1;0>:f r225.0<1>:f {Compacted}
        mad (8|M0) r184.0<1>:f r184.0<1;0>:f r37.0<1;0>:f r227.0<1>:f {Compacted}
        mad (8|M0) r185.0<1>:f r185.0<1;0>:f r44.0<1;0>:f r226.0<1>:f {Compacted,$8.dst}
        mad (8|M0) r187.0<1>:f r187.0<1;0>:f r44.0<1;0>:f r238.0<1>:f {Compacted}
        mad (8|M0) r189.0<1>:f r189.0<1;0>:f r44.0<1;0>:f r230.0<1>:f {Compacted}
        mad (8|M0) r191.0<1>:f r191.0<1;0>:f r44.0<1;0>:f r224.0<1>:f {Compacted}
        mad (8|M0) r186.0<1>:f r186.0<1;0>:f r45.0<1;0>:f r239.0<1>:f {Compacted}
        mad (8|M0) r188.0<1>:f r188.0<1;0>:f r45.0<1;0>:f r231.0<1>:f {Compacted}
        mad (8|M0) r190.0<1>:f r190.0<1;0>:f r45.0<1;0>:f r225.0<1>:f {Compacted}
        mad (8|M0) r192.0<1>:f r192.0<1;0>:f r45.0<1;0>:f r227.0<1>:f {Compacted}
        mad (8|M0) r193.0<1>:f r193.0<1;0>:f r52.0<1;0>:f r226.0<1>:f {Compacted,$9.dst}
        mad (8|M0) r195.0<1>:f r195.0<1;0>:f r52.0<1;0>:f r238.0<1>:f {Compacted}
        mad (8|M0) r197.0<1>:f r197.0<1;0>:f r52.0<1;0>:f r230.0<1>:f {Compacted}
        mad (8|M0) r199.0<1>:f r199.0<1;0>:f r52.0<1;0>:f r224.0<1>:f {Compacted}
        mad (8|M0) r194.0<1>:f r194.0<1;0>:f r53.0<1;0>:f r239.0<1>:f {Compacted}
        mad (8|M0) r196.0<1>:f r196.0<1;0>:f r53.0<1;0>:f r231.0<1>:f {Compacted}
        mad (8|M0) r198.0<1>:f r198.0<1;0>:f r53.0<1;0>:f r225.0<1>:f {Compacted}
        mad (8|M0) r200.0<1>:f r200.0<1;0>:f r53.0<1;0>:f r227.0<1>:f {Compacted}
        mad (8|M0) r201.0<1>:f r201.0<1;0>:f r60.0<1;0>:f r226.0<1>:f {Compacted,$10.dst}
        mad (8|M0) r203.0<1>:f r203.0<1;0>:f r60.0<1;0>:f r238.0<1>:f {Compacted}
        mad (8|M0) r205.0<1>:f r205.0<1;0>:f r60.0<1;0>:f r230.0<1>:f {Compacted}
        mad (8|M0) r207.0<1>:f r207.0<1;0>:f r60.0<1;0>:f r224.0<1>:f {Compacted}
        mad (8|M0) r202.0<1>:f r202.0<1;0>:f r61.0<1;0>:f r239.0<1>:f {Compacted}
        mad (8|M0) r204.0<1>:f r204.0<1;0>:f r61.0<1;0>:f r231.0<1>:f {Compacted}
        mad (8|M0) r206.0<1>:f r206.0<1;0>:f r61.0<1;0>:f r225.0<1>:f {Compacted}
        mad (8|M0) r208.0<1>:f r208.0<1;0>:f r61.0<1;0>:f r227.0<1>:f {Compacted}
        sync.nop null {F@1}
(W)     shl (8|M0) r226.0<1>:ud r105.0<1;1,0>:uw 16:ud
(W)     shl (8|M0) r229.0<1>:ud r105.8<1;1,0>:uw 16:ud
(W)     shl (8|M0) r228.0<1>:ud r109.0<1;1,0>:uw 16:ud
(W)     shl (8|M0) r233.0<1>:ud r109.8<1;1,0>:uw 16:ud
(W)     shl (8|M0) r232.0<1>:ud r69.0<1;1,0>:uw 16:ud
(W)     shl (8|M0) r225.0<1>:ud r69.8<1;1,0>:uw 16:ud
(W)     shl (8|M0) r224.0<1>:ud r73.0<1;1,0>:uw 16:ud
(W)     shl (8|M0) r227.0<1>:ud r73.8<1;1,0>:uw 16:ud
(W)     add (1|M0) r116.0<1>:d r116.0<0;1,0>:d 256:w
(W)     add (1|M0) r117.0<1>:d r117.0<0;1,0>:d 256:w
(W)     add (1|M0) r118.0<1>:d r118.0<0;1,0>:d 256:w
(W)     add (1|M0) r119.0<1>:d r119.0<0;1,0>:d 256:w
(W)     add (1|M0) r120.0<1>:d r120.0<0;1,0>:d 256:w
(W)     add (1|M0) r121.0<1>:d r121.0<0;1,0>:d 256:w
(W)     add (1|M0) r122.0<1>:d r122.0<0;1,0>:d 256:w
(W)     add (1|M0) r123.0<1>:d r123.0<0;1,0>:d 256:w
        sync.nop null {A@1}
// Columns 16..31.
        mad (8|M0) r145.0<1>:f r145.0<1;0>:f r6.0<1;0>:f r226.0<1>:f {Compacted}
        mad (8|M0) r147.0<1>:f r147.0<1;0>:f r6.0<1;0>:f r228.0<1>:f {Compacted}
        mad (8|M0) r149.0<1>:f r149.0<1;0>:f r6.0<1;0>:f r232.0<1>:f {Compacted}
        mad (8|M0) r151.0<1>:f r151.0<1;0>:f r6.0<1;0>:f r224.0<1>:f {Compacted}
        mad (8|M0) r146.0<1>:f r146.0<1;0>:f r7.0<1;0>:f r229.0<1>:f {Compacted}
        mad (8|M0) r148.0<1>:f r148.0<1;0>:f r7.0<1;0>:f r233.0<1>:f {Compacted}
        mad (8|M0) r150.0<1>:f r150.0<1;0>:f r7.0<1;0>:f r225.0<1>:f {Compacted}
        mad (8|M0) r152.0<1>:f r152.0<1;0>:f r7.0<1;0>:f r227.0<1>:f {Compacted}
        mad (8|M0) r153.0<1>:f r153.0<1;0>:f r14.0<1;0>:f r226.0<1>:f {Compacted}
        mad (8|M0) r155.0<1>:f r155.0<1;0>:f r14.0<1;0>:f r228.0<1>:f {Compacted}
        mad (8|M0) r157.0<1>:f r157.0<1;0>:f r14.0<1;0>:f r232.0<1>:f {Compacted}
        mad (8|M0) r159.0<1>:f r159.0<1;0>:f r14.0<1;0>:f r224.0<1>:f {Compacted}
        mad (8|M0) r154.0<1>:f r154.0<1;0>:f r15.0<1;0>:f r229.0<1>:f {Compacted}
        mad (8|M0) r156.0<1>:f r156.0<1;0>:f r15.0<1;0>:f r233.0<1>:f {Compacted}
        mad (8|M0) r158.0<1>:f r158.0<1;0>:f r15.0<1;0>:f r225.0<1>:f {Compacted}
        mad (8|M0) r160.0<1>:f r160.0<1;0>:f r15.0<1;0>:f r227.0<1>:f {Compacted}
        mad (8|M0) r161.0<1>:f r161.0<1;0>:f r22.0<1;0>:f r226.0<1>:f {Compacted}
        mad (8|M0) r163.0<1>:f r163.0<1;0>:f r22.0<1;0>:f r228.0<1>:f {Compacted}
        mad (8|M0) r165.0<1>:f r165.0<1;0>:f r22.0<1;0>:f r232.0<1>:f {Compacted}
        mad (8|M0) r167.0<1>:f r167.0<1;0>:f r22.0<1;0>:f r224.0<1>:f {Compacted}
        mad (8|M0) r162.0<1>:f r162.0<1;0>:f r23.0<1;0>:f r229.0<1>:f {Compacted}
        mad (8|M0) r164.0<1>:f r164.0<1;0>:f r23.0<1;0>:f r233.0<1>:f {Compacted}
        mad (8|M0) r166.0<1>:f r166.0<1;0>:f r23.0<1;0>:f r225.0<1>:f {Compacted}
        mad (8|M0) r168.0<1>:f r168.0<1;0>:f r23.0<1;0>:f r227.0<1>:f {Compacted}
        mad (8|M0) r169.0<1>:f r169.0<1;0>:f r30.0<1;0>:f r226.0<1>:f {Compacted}
        mad (8|M0) r171.0<1>:f r171.0<1;0>:f r30.0<1;0>:f r228.0<1>:f {Compacted}
        mad (8|M0) r173.0<1>:f r173.0<1;0>:f r30.0<1;0>:f r232.0<1>:f {Compacted}
        mad (8|M0) r175.0<1>:f r175.0<1;0>:f r30.0<1;0>:f r224.0<1>:f {Compacted}
        mad (8|M0) r170.0<1>:f r170.0<1;0>:f r31.0<1;0>:f r229.0<1>:f {Compacted}
        mad (8|M0) r172.0<1>:f r172.0<1;0>:f r31.0<1;0>:f r233.0<1>:f {Compacted}
        mad (8|M0) r174.0<1>:f r174.0<1;0>:f r31.0<1;0>:f r225.0<1>:f {Compacted}
        mad (8|M0) r176.0<1>:f r176.0<1;0>:f r31.0<1;0>:f r227.0<1>:f {Compacted}
        mad (8|M0) r177.0<1>:f r177.0<1;0>:f r38.0<1;0>:f r226.0<1>:f {Compacted}
        mad (8|M0) r179.0<1>:f r179.0<1;0>:f r38.0<1;0>:f r228.0<1>:f {Compacted}
        mad (8|M0) r181.0<1>:f r181.0<1;0>:f r38.0<1;0>:f r232.0<1>:f {Compacted}
        mad (8|M0) r183.0<1>:f r183.0<1;0>:f r38.0<1;0>:f r224.0<1>:f {Compacted}
        mad (8|M0) r178.0<1>:f r178.0<1;0>:f r39.0<1;0>:f r229.0<1>:f {Compacted}
        mad (8|M0) r180.0<1>:f r180.0<1;0>:f r39.0<1;0>:f r233.0<1>:f {Compacted}
        mad (8|M0) r182.0<1>:f r182.0<1;0>:f r39.0<1;0>:f r225.0<1>:f {Compacted}
        mad (8|M0) r184.0<1>:f r184.0<1;0>:f r39.0<1;0>:f r227.0<1>:f {Compacted}
        mad (8|M0) r185.0<1>:f r185.0<1;0>:f r46.0<1;0>:f r226.0<1>:f {Compacted}
        mad (8|M0) r187.0<1>:f r187.0<1;0>:f r46.0<1;0>:f r228.0<1>:f {Compacted}
        mad (8|M0) r189.0<1>:f r189.0<1;0>:f r46.0<1;0>:f r232.0<1>:f {Compacted}
        mad (8|M0) r191.0<1>:f r191.0<1;0>:f r46.0<1;0>:f r224.0<1>:f {Compacted}
        mad (8|M0) r186.0<1>:f r186.0<1;0>:f r47.0<1;0>:f r229.0<1>:f {Compacted}
        mad (8|M0) r188.0<1>:f r188.0<1;0>:f r47.0<1;0>:f r233.0<1>:f {Compacted}
        mad (8|M0) r190.0<1>:f r190.0<1;0>:f r47.0<1;0>:f r225.0<1>:f {Compacted}
        mad (8|M0) r192.0<1>:f r192.0<1;0>:f r47.0<1;0>:f r227.0<1>:f {Compacted}
        mad (8|M0) r193.0<1>:f r193.0<1;0>:f r54.0<1;0>:f r226.0<1>:f {Compacted}
        mad (8|M0) r195.0<1>:f r195.0<1;0>:f r54.0<1;0>:f r228.0<1>:f {Compacted}
        mad (8|M0) r197.0<1>:f r197.0<1;0>:f r54.0<1;0>:f r232.0<1>:f {Compacted}
        mad (8|M0) r199.0<1>:f r199.0<1;0>:f r54.0<1;0>:f r224.0<1>:f {Compacted}
        mad (8|M0) r194.0<1>:f r194.0<1;0>:f r55.0<1;0>:f r229.0<1>:f {Compacted}
        mad (8|M0) r196.0<1>:f r196.0<1;0>:f r55.0<1;0>:f r233.0<1>:f {Compacted}
        mad (8|M0) r198.0<1>:f r198.0<1;0>:f r55.0<1;0>:f r225.0<1>:f {Compacted}
        mad (8|M0) r200.0<1>:f r200.0<1;0>:f r55.0<1;0>:f r227.0<1>:f {Compacted}
        mad (8|M0) r201.0<1>:f r201.0<1;0>:f r62.0<1;0>:f r226.0<1>:f {Compacted}
        mad (8|M0) r203.0<1>:f r203.0<1;0>:f r62.0<1;0>:f r228.0<1>:f {Compacted}
        mad (8|M0) r205.0<1>:f r205.0<1;0>:f r62.0<1;0>:f r232.0<1>:f {Compacted}
        mad (8|M0) r207.0<1>:f r207.0<1;0>:f r62.0<1;0>:f r224.0<1>:f {Compacted}
        mad (8|M0) r202.0<1>:f r202.0<1;0>:f r63.0<1;0>:f r229.0<1>:f {Compacted}
        mad (8|M0) r204.0<1>:f r204.0<1;0>:f r63.0<1;0>:f r233.0<1>:f {Compacted}
        mad (8|M0) r206.0<1>:f r206.0<1;0>:f r63.0<1;0>:f r225.0<1>:f {Compacted}
        mad (8|M0) r208.0<1>:f r208.0<1;0>:f r63.0<1;0>:f r227.0<1>:f {Compacted}
        sync.nop null {F@1}
(W)     shl (8|M0) r226.0<1>:ud r106.0<1;1,0>:uw 16:ud
(W)     shl (8|M0) r229.0<1>:ud r106.8<1;1,0>:uw 16:ud
(W)     shl (8|M0) r228.0<1>:ud r110.0<1;1,0>:uw 16:ud
(W)     shl (8|M0) r231.0<1>:ud r110.8<1;1,0>:uw 16:ud
(W)     shl (8|M0) r230.0<1>:ud r70.0<1;1,0>:uw 16:ud
(W)     shl (8|M0) r235.0<1>:ud r70.8<1;1,0>:uw 16:ud
(W)     shl (8|M0) r234.0<1>:ud r74.0<1;1,0>:uw 16:ud
(W)     shl (8|M0) r227.0<1>:ud r74.8<1;1,0>:uw 16:ud
        sync.nop null {A@1}
// Columns 32..47.
        mad (8|M0) r145.0<1>:f r145.0<1;0>:f r8.0<1;0>:f r226.0<1>:f {Compacted}
        mad (8|M0) r147.0<1>:f r147.0<1;0>:f r8.0<1;0>:f r228.0<1>:f {Compacted}
        mad (8|M0) r149.0<1>:f r149.0<1;0>:f r8.0<1;0>:f r230.0<1>:f {Compacted}
        mad (8|M0) r151.0<1>:f r151.0<1;0>:f r8.0<1;0>:f r234.0<1>:f {Compacted}
        mad (8|M0) r146.0<1>:f r146.0<1;0>:f r9.0<1;0>:f r229.0<1>:f {Compacted}
        mad (8|M0) r148.0<1>:f r148.0<1;0>:f r9.0<1;0>:f r231.0<1>:f {Compacted}
        mad (8|M0) r150.0<1>:f r150.0<1;0>:f r9.0<1;0>:f r235.0<1>:f {Compacted}
        mad (8|M0) r152.0<1>:f r152.0<1;0>:f r9.0<1;0>:f r227.0<1>:f {Compacted}
        mad (8|M0) r153.0<1>:f r153.0<1;0>:f r16.0<1;0>:f r226.0<1>:f {Compacted}
        mad (8|M0) r155.0<1>:f r155.0<1;0>:f r16.0<1;0>:f r228.0<1>:f {Compacted}
        mad (8|M0) r157.0<1>:f r157.0<1;0>:f r16.0<1;0>:f r230.0<1>:f {Compacted}
        mad (8|M0) r159.0<1>:f r159.0<1;0>:f r16.0<1;0>:f r234.0<1>:f {Compacted}
        mad (8|M0) r154.0<1>:f r154.0<1;0>:f r17.0<1;0>:f r229.0<1>:f {Compacted}
        mad (8|M0) r156.0<1>:f r156.0<1;0>:f r17.0<1;0>:f r231.0<1>:f {Compacted}
        mad (8|M0) r158.0<1>:f r158.0<1;0>:f r17.0<1;0>:f r235.0<1>:f {Compacted}
        mad (8|M0) r160.0<1>:f r160.0<1;0>:f r17.0<1;0>:f r227.0<1>:f {Compacted}
        mad (8|M0) r161.0<1>:f r161.0<1;0>:f r24.0<1;0>:f r226.0<1>:f {Compacted}
        mad (8|M0) r163.0<1>:f r163.0<1;0>:f r24.0<1;0>:f r228.0<1>:f {Compacted}
        mad (8|M0) r165.0<1>:f r165.0<1;0>:f r24.0<1;0>:f r230.0<1>:f {Compacted}
        mad (8|M0) r167.0<1>:f r167.0<1;0>:f r24.0<1;0>:f r234.0<1>:f {Compacted}
        mad (8|M0) r162.0<1>:f r162.0<1;0>:f r25.0<1;0>:f r229.0<1>:f {Compacted}
        mad (8|M0) r164.0<1>:f r164.0<1;0>:f r25.0<1;0>:f r231.0<1>:f {Compacted}
        mad (8|M0) r166.0<1>:f r166.0<1;0>:f r25.0<1;0>:f r235.0<1>:f {Compacted}
        mad (8|M0) r168.0<1>:f r168.0<1;0>:f r25.0<1;0>:f r227.0<1>:f {Compacted}
        mad (8|M0) r169.0<1>:f r169.0<1;0>:f r32.0<1;0>:f r226.0<1>:f {Compacted}
        mad (8|M0) r171.0<1>:f r171.0<1;0>:f r32.0<1;0>:f r228.0<1>:f {Compacted}
        mad (8|M0) r173.0<1>:f r173.0<1;0>:f r32.0<1;0>:f r230.0<1>:f {Compacted}
        mad (8|M0) r175.0<1>:f r175.0<1;0>:f r32.0<1;0>:f r234.0<1>:f {Compacted}
        mad (8|M0) r170.0<1>:f r170.0<1;0>:f r33.0<1;0>:f r229.0<1>:f {Compacted}
        mad (8|M0) r172.0<1>:f r172.0<1;0>:f r33.0<1;0>:f r231.0<1>:f {Compacted}
        mad (8|M0) r174.0<1>:f r174.0<1;0>:f r33.0<1;0>:f r235.0<1>:f {Compacted}
        mad (8|M0) r176.0<1>:f r176.0<1;0>:f r33.0<1;0>:f r227.0<1>:f {Compacted}
        mad (8|M0) r177.0<1>:f r177.0<1;0>:f r40.0<1;0>:f r226.0<1>:f {Compacted}
        mad (8|M0) r179.0<1>:f r179.0<1;0>:f r40.0<1;0>:f r228.0<1>:f {Compacted}
        mad (8|M0) r181.0<1>:f r181.0<1;0>:f r40.0<1;0>:f r230.0<1>:f {Compacted}
        mad (8|M0) r183.0<1>:f r183.0<1;0>:f r40.0<1;0>:f r234.0<1>:f {Compacted}
        mad (8|M0) r178.0<1>:f r178.0<1;0>:f r41.0<1;0>:f r229.0<1>:f {Compacted}
        mad (8|M0) r180.0<1>:f r180.0<1;0>:f r41.0<1;0>:f r231.0<1>:f {Compacted}
        mad (8|M0) r182.0<1>:f r182.0<1;0>:f r41.0<1;0>:f r235.0<1>:f {Compacted}
        mad (8|M0) r184.0<1>:f r184.0<1;0>:f r41.0<1;0>:f r227.0<1>:f {Compacted}
        mad (8|M0) r185.0<1>:f r185.0<1;0>:f r48.0<1;0>:f r226.0<1>:f {Compacted}
        mad (8|M0) r187.0<1>:f r187.0<1;0>:f r48.0<1;0>:f r228.0<1>:f {Compacted}
        mad (8|M0) r189.0<1>:f r189.0<1;0>:f r48.0<1;0>:f r230.0<1>:f {Compacted}
        mad (8|M0) r191.0<1>:f r191.0<1;0>:f r48.0<1;0>:f r234.0<1>:f {Compacted}
        mad (8|M0) r186.0<1>:f r186.0<1;0>:f r49.0<1;0>:f r229.0<1>:f {Compacted}
        mad (8|M0) r188.0<1>:f r188.0<1;0>:f r49.0<1;0>:f r231.0<1>:f {Compacted}
        mad (8|M0) r190.0<1>:f r190.0<1;0>:f r49.0<1;0>:f r235.0<1>:f {Compacted}
        mad (8|M0) r192.0<1>:f r192.0<1;0>:f r49.0<1;0>:f r227.0<1>:f {Compacted}
        mad (8|M0) r193.0<1>:f r193.0<1;0>:f r56.0<1;0>:f r226.0<1>:f {Compacted}
        mad (8|M0) r195.0<1>:f r195.0<1;0>:f r56.0<1;0>:f r228.0<1>:f {Compacted}
        mad (8|M0) r197.0<1>:f r197.0<1;0>:f r56.0<1;0>:f r230.0<1>:f {Compacted}
        mad (8|M0) r199.0<1>:f r199.0<1;0>:f r56.0<1;0>:f r234.0<1>:f {Compacted}
        mad (8|M0) r194.0<1>:f r194.0<1;0>:f r57.0<1;0>:f r229.0<1>:f {Compacted}
        mad (8|M0) r196.0<1>:f r196.0<1;0>:f r57.0<1;0>:f r231.0<1>:f {Compacted}
        mad (8|M0) r198.0<1>:f r198.0<1;0>:f r57.0<1;0>:f r235.0<1>:f {Compacted}
        mad (8|M0) r200.0<1>:f r200.0<1;0>:f r57.0<1;0>:f r227.0<1>:f {Compacted}
        mad (8|M0) r201.0<1>:f r201.0<1;0>:f r64.0<1;0>:f r226.0<1>:f {Compacted}
        mad (8|M0) r203.0<1>:f r203.0<1;0>:f r64.0<1;0>:f r228.0<1>:f {Compacted}
        mad (8|M0) r205.0<1>:f r205.0<1;0>:f r64.0<1;0>:f r230.0<1>:f {Compacted}
        mad (8|M0) r207.0<1>:f r207.0<1;0>:f r64.0<1;0>:f r234.0<1>:f {Compacted}
        mad (8|M0) r202.0<1>:f r202.0<1;0>:f r65.0<1;0>:f r229.0<1>:f {Compacted}
        mad (8|M0) r204.0<1>:f r204.0<1;0>:f r65.0<1;0>:f r231.0<1>:f {Compacted}
        mad (8|M0) r206.0<1>:f r206.0<1;0>:f r65.0<1;0>:f r235.0<1>:f {Compacted}
        mad (8|M0) r208.0<1>:f r208.0<1;0>:f r65.0<1;0>:f r227.0<1>:f {Compacted}
        sync.nop null {F@1}
(W)     shl (8|M0) r236.0<1>:ud r107.0<1;1,0>:uw 16:ud
(W)     shl (8|M0) r229.0<1>:ud r107.8<1;1,0>:uw 16:ud
(W)     shl (8|M0) r228.0<1>:ud r111.0<1;1,0>:uw 16:ud
(W)     shl (8|M0) r231.0<1>:ud r111.8<1;1,0>:uw 16:ud
(W)     shl (8|M0) r230.0<1>:ud r71.0<1;1,0>:uw 16:ud
(W)     shl (8|M0) r225.0<1>:ud r71.8<1;1,0>:uw 16:ud
(W)     shl (8|M0) r224.0<1>:ud r75.0<1;1,0>:uw 16:ud
(W)     shl (8|M0) r237.0<1>:ud r75.8<1;1,0>:uw 16:ud
        sync.nop null {A@1}
// Columns 48..63.
        mad (8|M0) r145.0<1>:f r145.0<1;0>:f r10.0<1;0>:f r236.0<1>:f {Compacted}
        mad (8|M0) r147.0<1>:f r147.0<1;0>:f r10.0<1;0>:f r228.0<1>:f {Compacted}
        mad (8|M0) r149.0<1>:f r149.0<1;0>:f r10.0<1;0>:f r230.0<1>:f {Compacted}
        mad (8|M0) r151.0<1>:f r151.0<1;0>:f r10.0<1;0>:f r224.0<1>:f {Compacted}
        mad (8|M0) r146.0<1>:f r146.0<1;0>:f r11.0<1;0>:f r229.0<1>:f {Compacted}
        mad (8|M0) r148.0<1>:f r148.0<1;0>:f r11.0<1;0>:f r231.0<1>:f {Compacted}
        mad (8|M0) r150.0<1>:f r150.0<1;0>:f r11.0<1;0>:f r225.0<1>:f {Compacted}
        mad (8|M0) r152.0<1>:f r152.0<1;0>:f r11.0<1;0>:f r237.0<1>:f {Compacted}
        mad (8|M0) r153.0<1>:f r153.0<1;0>:f r18.0<1;0>:f r236.0<1>:f {Compacted}
        mad (8|M0) r155.0<1>:f r155.0<1;0>:f r18.0<1;0>:f r228.0<1>:f {Compacted}
        mad (8|M0) r157.0<1>:f r157.0<1;0>:f r18.0<1;0>:f r230.0<1>:f {Compacted}
        mad (8|M0) r159.0<1>:f r159.0<1;0>:f r18.0<1;0>:f r224.0<1>:f {Compacted}
        mad (8|M0) r154.0<1>:f r154.0<1;0>:f r19.0<1;0>:f r229.0<1>:f {Compacted}
        mad (8|M0) r156.0<1>:f r156.0<1;0>:f r19.0<1;0>:f r231.0<1>:f {Compacted}
        mad (8|M0) r158.0<1>:f r158.0<1;0>:f r19.0<1;0>:f r225.0<1>:f {Compacted}
        mad (8|M0) r160.0<1>:f r160.0<1;0>:f r19.0<1;0>:f r237.0<1>:f {Compacted}
        mad (8|M0) r161.0<1>:f r161.0<1;0>:f r26.0<1;0>:f r236.0<1>:f {Compacted}
        mad (8|M0) r163.0<1>:f r163.0<1;0>:f r26.0<1;0>:f r228.0<1>:f {Compacted}
        mad (8|M0) r165.0<1>:f r165.0<1;0>:f r26.0<1;0>:f r230.0<1>:f {Compacted}
        mad (8|M0) r167.0<1>:f r167.0<1;0>:f r26.0<1;0>:f r224.0<1>:f {Compacted}
        mad (8|M0) r162.0<1>:f r162.0<1;0>:f r27.0<1;0>:f r229.0<1>:f {Compacted}
        mad (8|M0) r164.0<1>:f r164.0<1;0>:f r27.0<1;0>:f r231.0<1>:f {Compacted}
        mad (8|M0) r166.0<1>:f r166.0<1;0>:f r27.0<1;0>:f r225.0<1>:f {Compacted}
        mad (8|M0) r168.0<1>:f r168.0<1;0>:f r27.0<1;0>:f r237.0<1>:f {Compacted}
        mad (8|M0) r169.0<1>:f r169.0<1;0>:f r34.0<1;0>:f r236.0<1>:f {Compacted}
        mad (8|M0) r171.0<1>:f r171.0<1;0>:f r34.0<1;0>:f r228.0<1>:f {Compacted}
        mad (8|M0) r173.0<1>:f r173.0<1;0>:f r34.0<1;0>:f r230.0<1>:f {Compacted}
        mad (8|M0) r175.0<1>:f r175.0<1;0>:f r34.0<1;0>:f r224.0<1>:f {Compacted}
        mad (8|M0) r170.0<1>:f r170.0<1;0>:f r35.0<1;0>:f r229.0<1>:f {Compacted}
        mad (8|M0) r172.0<1>:f r172.0<1;0>:f r35.0<1;0>:f r231.0<1>:f {Compacted}
        mad (8|M0) r174.0<1>:f r174.0<1;0>:f r35.0<1;0>:f r225.0<1>:f {Compacted}
        mad (8|M0) r176.0<1>:f r176.0<1;0>:f r35.0<1;0>:f r237.0<1>:f {Compacted}
        mad (8|M0) r177.0<1>:f r177.0<1;0>:f r42.0<1;0>:f r236.0<1>:f {Compacted}
        mad (8|M0) r179.0<1>:f r179.0<1;0>:f r42.0<1;0>:f r228.0<1>:f {Compacted}
        mad (8|M0) r181.0<1>:f r181.0<1;0>:f r42.0<1;0>:f r230.0<1>:f {Compacted}
        mad (8|M0) r183.0<1>:f r183.0<1;0>:f r42.0<1;0>:f r224.0<1>:f {Compacted}
        mad (8|M0) r178.0<1>:f r178.0<1;0>:f r43.0<1;0>:f r229.0<1>:f {Compacted}
        mad (8|M0) r180.0<1>:f r180.0<1;0>:f r43.0<1;0>:f r231.0<1>:f {Compacted}
        mad (8|M0) r182.0<1>:f r182.0<1;0>:f r43.0<1;0>:f r225.0<1>:f {Compacted}
        mad (8|M0) r184.0<1>:f r184.0<1;0>:f r43.0<1;0>:f r237.0<1>:f {Compacted}
        mad (8|M0) r185.0<1>:f r185.0<1;0>:f r50.0<1;0>:f r236.0<1>:f {Compacted}
        mad (8|M0) r187.0<1>:f r187.0<1;0>:f r50.0<1;0>:f r228.0<1>:f {Compacted}
        mad (8|M0) r189.0<1>:f r189.0<1;0>:f r50.0<1;0>:f r230.0<1>:f {Compacted}
        mad (8|M0) r191.0<1>:f r191.0<1;0>:f r50.0<1;0>:f r224.0<1>:f {Compacted}
        mad (8|M0) r186.0<1>:f r186.0<1;0>:f r51.0<1;0>:f r229.0<1>:f {Compacted}
        mad (8|M0) r188.0<1>:f r188.0<1;0>:f r51.0<1;0>:f r231.0<1>:f {Compacted}
        mad (8|M0) r190.0<1>:f r190.0<1;0>:f r51.0<1;0>:f r225.0<1>:f {Compacted}
        mad (8|M0) r192.0<1>:f r192.0<1;0>:f r51.0<1;0>:f r237.0<1>:f {Compacted}
        mad (8|M0) r193.0<1>:f r193.0<1;0>:f r58.0<1;0>:f r236.0<1>:f {Compacted}
        mad (8|M0) r195.0<1>:f r195.0<1;0>:f r58.0<1;0>:f r228.0<1>:f {Compacted}
        mad (8|M0) r197.0<1>:f r197.0<1;0>:f r58.0<1;0>:f r230.0<1>:f {Compacted}
        mad (8|M0) r199.0<1>:f r199.0<1;0>:f r58.0<1;0>:f r224.0<1>:f {Compacted}
        mad (8|M0) r194.0<1>:f r194.0<1;0>:f r59.0<1;0>:f r229.0<1>:f {Compacted}
        mad (8|M0) r196.0<1>:f r196.0<1;0>:f r59.0<1;0>:f r231.0<1>:f {Compacted}
        mad (8|M0) r198.0<1>:f r198.0<1;0>:f r59.0<1;0>:f r225.0<1>:f {Compacted}
        mad (8|M0) r200.0<1>:f r200.0<1;0>:f r59.0<1;0>:f r237.0<1>:f {Compacted}
        mad (8|M0) r201.0<1>:f r201.0<1;0>:f r66.0<1;0>:f r236.0<1>:f {Compacted}
        mad (8|M0) r203.0<1>:f r203.0<1;0>:f r66.0<1;0>:f r228.0<1>:f {Compacted}
        mad (8|M0) r205.0<1>:f r205.0<1;0>:f r66.0<1;0>:f r230.0<1>:f {Compacted}
        mad (8|M0) r207.0<1>:f r207.0<1;0>:f r66.0<1;0>:f r224.0<1>:f {Compacted}
        mad (8|M0) r202.0<1>:f r202.0<1;0>:f r67.0<1;0>:f r229.0<1>:f {Compacted}
        mad (8|M0) r204.0<1>:f r204.0<1;0>:f r67.0<1;0>:f r231.0<1>:f {Compacted}
        mad (8|M0) r206.0<1>:f r206.0<1;0>:f r67.0<1;0>:f r225.0<1>:f {Compacted}
        mad (8|M0) r208.0<1>:f r208.0<1;0>:f r67.0<1;0>:f r237.0<1>:f {Compacted}
        sync.nop null {$11.src}
(W)     add (8|M0) r127.0<1>:ud r127.0<1;1,0>:ud 256:w
        sync.nop null {$14.src}
(W)     add (8|M0) r79.0<1>:ud r79.0<1;1,0>:ud 256:w
        sync.nop null {A@1}
(f0.1)  goto.b (16|M0)                       L2872                  L1136
L2872:
        join (16|M0)                         L2888
L2888:
// Fold the two SIMD8 halves, then distances 4, 2 and 1. Token t, row r folds in r(4 + 4t + r). Each of the output
// addresses, one after the other in r40..47, is made between a few of the float sums.
(W)     mov (1|M0) a0.0<1>:ud r2.4<0;1,0>:ud {A@1}
(W)     mul (1|M0) r100.0<1>:ud r2.12<0;1,0>:uw r2.0<0;1,0>:uw
(W)     shl (1|M0) r100.1<1>:ud r2.0<0;1,0>:ud 2:w
(W)     add (8|M0) r4.0<1>:f r145.0<1;1,0>:f r146.0<1;1,0>:f
(W)     add (8|M0) r5.0<1>:f r147.0<1;1,0>:f r148.0<1;1,0>:f
(W)     add (1|M0) r100.0<1>:ud r100.0<0;1,0>:ud r102.1<0;1,0>:ud {I@2}
(W)     add (8|M0) r6.0<1>:f r149.0<1;1,0>:f r150.0<1;1,0>:f
(W)     add (8|M0) r7.0<1>:f r151.0<1;1,0>:f r152.0<1;1,0>:f
(W)     add (8|M0) r8.0<1>:f r153.0<1;1,0>:f r154.0<1;1,0>:f
(W)     add (8|M0) r9.0<1>:f r155.0<1;1,0>:f r156.0<1;1,0>:f
(W)     shl (1|M0) r40.0<1>:ud r100.0<0;1,0>:ud 2:w {I@1}
(W)     add (8|M0) r10.0<1>:f r157.0<1;1,0>:f r158.0<1;1,0>:f
(W)     add (8|M0) r11.0<1>:f r159.0<1;1,0>:f r160.0<1;1,0>:f
(W)     add (8|M0) r12.0<1>:f r161.0<1;1,0>:f r162.0<1;1,0>:f
(W)     add (8|M0) r13.0<1>:f r163.0<1;1,0>:f r164.0<1;1,0>:f
(W)     add (1|M0) r41.0<1>:ud r40.0<0;1,0>:ud r100.1<0;1,0>:ud {I@1}
(W)     add (8|M0) r14.0<1>:f r165.0<1;1,0>:f r166.0<1;1,0>:f
(W)     add (8|M0) r15.0<1>:f r167.0<1;1,0>:f r168.0<1;1,0>:f
(W)     add (8|M0) r16.0<1>:f r169.0<1;1,0>:f r170.0<1;1,0>:f
(W)     add (8|M0) r17.0<1>:f r171.0<1;1,0>:f r172.0<1;1,0>:f
(W)     add (1|M0) r42.0<1>:ud r41.0<0;1,0>:ud r100.1<0;1,0>:ud {I@1}
(W)     add (8|M0) r18.0<1>:f r173.0<1;1,0>:f r174.0<1;1,0>:f
(W)     add (8|M0) r19.0<1>:f r175.0<1;1,0>:f r176.0<1;1,0>:f
(W)     add (8|M0) r20.0<1>:f r177.0<1;1,0>:f r178.0<1;1,0>:f
(W)     add (8|M0) r21.0<1>:f r179.0<1;1,0>:f r180.0<1;1,0>:f
(W)     add (1|M0) r43.0<1>:ud r42.0<0;1,0>:ud r100.1<0;1,0>:ud {I@1}
(W)     add (8|M0) r22.0<1>:f r181.0<1;1,0>:f r182.0<1;1,0>:f
(W)     add (8|M0) r23.0<1>:f r183.0<1;1,0>:f r184.0<1;1,0>:f
(W)     add (8|M0) r24.0<1>:f r185.0<1;1,0>:f r186.0<1;1,0>:f
(W)     add (8|M0) r25.0<1>:f r187.0<1;1,0>:f r188.0<1;1,0>:f
(W)     add (1|M0) r44.0<1>:ud r43.0<0;1,0>:ud r100.1<0;1,0>:ud {I@1}
(W)     add (8|M0) r26.0<1>:f r189.0<1;1,0>:f r190.0<1;1,0>:f
(W)     add (8|M0) r27.0<1>:f r191.0<1;1,0>:f r192.0<1;1,0>:f
(W)     add (8|M0) r28.0<1>:f r193.0<1;1,0>:f r194.0<1;1,0>:f
(W)     add (8|M0) r29.0<1>:f r195.0<1;1,0>:f r196.0<1;1,0>:f
(W)     add (1|M0) r45.0<1>:ud r44.0<0;1,0>:ud r100.1<0;1,0>:ud {I@1}
(W)     add (8|M0) r30.0<1>:f r197.0<1;1,0>:f r198.0<1;1,0>:f
(W)     add (8|M0) r31.0<1>:f r199.0<1;1,0>:f r200.0<1;1,0>:f
(W)     add (8|M0) r32.0<1>:f r201.0<1;1,0>:f r202.0<1;1,0>:f
(W)     add (8|M0) r33.0<1>:f r203.0<1;1,0>:f r204.0<1;1,0>:f
(W)     add (1|M0) r46.0<1>:ud r45.0<0;1,0>:ud r100.1<0;1,0>:ud {I@1}
(W)     add (8|M0) r34.0<1>:f r205.0<1;1,0>:f r206.0<1;1,0>:f
(W)     add (8|M0) r35.0<1>:f r207.0<1;1,0>:f r208.0<1;1,0>:f
(W)     add (1|M0) r47.0<1>:ud r46.0<0;1,0>:ud r100.1<0;1,0>:ud {I@1}
(W)     mov (4|M0) r212.0<1>:ud r4.4<1;1,0>:ud
(W)     mov (4|M0) r213.0<1>:ud r5.4<1;1,0>:ud
(W)     mov (4|M0) r214.0<1>:ud r6.4<1;1,0>:ud
(W)     mov (4|M0) r215.0<1>:ud r7.4<1;1,0>:ud
(W)     mov (4|M0) r216.0<1>:ud r8.4<1;1,0>:ud
(W)     mov (4|M0) r217.0<1>:ud r9.4<1;1,0>:ud
(W)     mov (4|M0) r218.0<1>:ud r10.4<1;1,0>:ud
(W)     mov (4|M0) r219.0<1>:ud r11.4<1;1,0>:ud
(W)     mov (4|M0) r220.0<1>:ud r12.4<1;1,0>:ud
(W)     mov (4|M0) r221.0<1>:ud r13.4<1;1,0>:ud
(W)     mov (4|M0) r222.0<1>:ud r14.4<1;1,0>:ud
(W)     mov (4|M0) r223.0<1>:ud r15.4<1;1,0>:ud
(W)     mov (4|M0) r224.0<1>:ud r16.4<1;1,0>:ud
(W)     mov (4|M0) r225.0<1>:ud r17.4<1;1,0>:ud
(W)     mov (4|M0) r226.0<1>:ud r18.4<1;1,0>:ud
(W)     mov (4|M0) r227.0<1>:ud r19.4<1;1,0>:ud
(W)     mov (4|M0) r228.0<1>:ud r20.4<1;1,0>:ud
(W)     mov (4|M0) r229.0<1>:ud r21.4<1;1,0>:ud
(W)     mov (4|M0) r230.0<1>:ud r22.4<1;1,0>:ud
(W)     mov (4|M0) r231.0<1>:ud r23.4<1;1,0>:ud
(W)     mov (4|M0) r232.0<1>:ud r24.4<1;1,0>:ud
(W)     mov (4|M0) r233.0<1>:ud r25.4<1;1,0>:ud
(W)     mov (4|M0) r234.0<1>:ud r26.4<1;1,0>:ud
(W)     mov (4|M0) r235.0<1>:ud r27.4<1;1,0>:ud
(W)     mov (4|M0) r236.0<1>:ud r28.4<1;1,0>:ud
(W)     mov (4|M0) r237.0<1>:ud r29.4<1;1,0>:ud
(W)     mov (4|M0) r238.0<1>:ud r30.4<1;1,0>:ud
(W)     mov (4|M0) r239.0<1>:ud r31.4<1;1,0>:ud
(W)     mov (4|M0) r240.0<1>:ud r32.4<1;1,0>:ud {F@4}
(W)     mov (4|M0) r241.0<1>:ud r33.4<1;1,0>:ud {F@3}
(W)     mov (4|M0) r242.0<1>:ud r34.4<1;1,0>:ud {F@2}
(W)     mov (4|M0) r243.0<1>:ud r35.4<1;1,0>:ud {F@1}
(W)     add (4|M0) r4.0<1>:f r4.0<1;1,0>:f r212.0<1;1,0>:f
(W)     add (4|M0) r5.0<1>:f r5.0<1;1,0>:f r213.0<1;1,0>:f
(W)     add (4|M0) r6.0<1>:f r6.0<1;1,0>:f r214.0<1;1,0>:f
(W)     add (4|M0) r7.0<1>:f r7.0<1;1,0>:f r215.0<1;1,0>:f
(W)     add (4|M0) r8.0<1>:f r8.0<1;1,0>:f r216.0<1;1,0>:f
(W)     add (4|M0) r9.0<1>:f r9.0<1;1,0>:f r217.0<1;1,0>:f
(W)     add (4|M0) r10.0<1>:f r10.0<1;1,0>:f r218.0<1;1,0>:f
(W)     add (4|M0) r11.0<1>:f r11.0<1;1,0>:f r219.0<1;1,0>:f
(W)     add (4|M0) r12.0<1>:f r12.0<1;1,0>:f r220.0<1;1,0>:f
(W)     add (4|M0) r13.0<1>:f r13.0<1;1,0>:f r221.0<1;1,0>:f
(W)     add (4|M0) r14.0<1>:f r14.0<1;1,0>:f r222.0<1;1,0>:f
(W)     add (4|M0) r15.0<1>:f r15.0<1;1,0>:f r223.0<1;1,0>:f
(W)     add (4|M0) r16.0<1>:f r16.0<1;1,0>:f r224.0<1;1,0>:f
(W)     add (4|M0) r17.0<1>:f r17.0<1;1,0>:f r225.0<1;1,0>:f
(W)     add (4|M0) r18.0<1>:f r18.0<1;1,0>:f r226.0<1;1,0>:f
(W)     add (4|M0) r19.0<1>:f r19.0<1;1,0>:f r227.0<1;1,0>:f
(W)     add (4|M0) r20.0<1>:f r20.0<1;1,0>:f r228.0<1;1,0>:f
(W)     add (4|M0) r21.0<1>:f r21.0<1;1,0>:f r229.0<1;1,0>:f
(W)     add (4|M0) r22.0<1>:f r22.0<1;1,0>:f r230.0<1;1,0>:f
(W)     add (4|M0) r23.0<1>:f r23.0<1;1,0>:f r231.0<1;1,0>:f
(W)     add (4|M0) r24.0<1>:f r24.0<1;1,0>:f r232.0<1;1,0>:f
(W)     add (4|M0) r25.0<1>:f r25.0<1;1,0>:f r233.0<1;1,0>:f
(W)     add (4|M0) r26.0<1>:f r26.0<1;1,0>:f r234.0<1;1,0>:f
(W)     add (4|M0) r27.0<1>:f r27.0<1;1,0>:f r235.0<1;1,0>:f
(W)     add (4|M0) r28.0<1>:f r28.0<1;1,0>:f r236.0<1;1,0>:f
(W)     add (4|M0) r29.0<1>:f r29.0<1;1,0>:f r237.0<1;1,0>:f
(W)     add (4|M0) r30.0<1>:f r30.0<1;1,0>:f r238.0<1;1,0>:f
(W)     add (4|M0) r31.0<1>:f r31.0<1;1,0>:f r239.0<1;1,0>:f
(W)     add (4|M0) r32.0<1>:f r32.0<1;1,0>:f r240.0<1;1,0>:f {I@4}
(W)     add (4|M0) r33.0<1>:f r33.0<1;1,0>:f r241.0<1;1,0>:f {I@3}
(W)     add (4|M0) r34.0<1>:f r34.0<1;1,0>:f r242.0<1;1,0>:f {I@2}
(W)     add (4|M0) r35.0<1>:f r35.0<1;1,0>:f r243.0<1;1,0>:f {I@1}
(W)     add (1|M0) r4.0<1>:f r4.0<0;1,0>:f r4.2<0;1,0>:f
(W)     add (1|M0) r4.1<1>:f r4.1<0;1,0>:f r4.3<0;1,0>:f
(W)     add (1|M0) r5.0<1>:f r5.0<0;1,0>:f r5.2<0;1,0>:f
(W)     add (1|M0) r5.1<1>:f r5.1<0;1,0>:f r5.3<0;1,0>:f
(W)     add (1|M0) r6.0<1>:f r6.0<0;1,0>:f r6.2<0;1,0>:f
(W)     add (1|M0) r6.1<1>:f r6.1<0;1,0>:f r6.3<0;1,0>:f
(W)     add (1|M0) r7.0<1>:f r7.0<0;1,0>:f r7.2<0;1,0>:f
(W)     add (1|M0) r7.1<1>:f r7.1<0;1,0>:f r7.3<0;1,0>:f
(W)     add (1|M0) r8.0<1>:f r8.0<0;1,0>:f r8.2<0;1,0>:f
(W)     add (1|M0) r8.1<1>:f r8.1<0;1,0>:f r8.3<0;1,0>:f
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f r9.2<0;1,0>:f
(W)     add (1|M0) r9.1<1>:f r9.1<0;1,0>:f r9.3<0;1,0>:f
(W)     add (1|M0) r10.0<1>:f r10.0<0;1,0>:f r10.2<0;1,0>:f
(W)     add (1|M0) r10.1<1>:f r10.1<0;1,0>:f r10.3<0;1,0>:f
(W)     add (1|M0) r11.0<1>:f r11.0<0;1,0>:f r11.2<0;1,0>:f
(W)     add (1|M0) r11.1<1>:f r11.1<0;1,0>:f r11.3<0;1,0>:f
(W)     add (1|M0) r12.0<1>:f r12.0<0;1,0>:f r12.2<0;1,0>:f
(W)     add (1|M0) r12.1<1>:f r12.1<0;1,0>:f r12.3<0;1,0>:f
(W)     add (1|M0) r13.0<1>:f r13.0<0;1,0>:f r13.2<0;1,0>:f
(W)     add (1|M0) r13.1<1>:f r13.1<0;1,0>:f r13.3<0;1,0>:f
(W)     add (1|M0) r14.0<1>:f r14.0<0;1,0>:f r14.2<0;1,0>:f
(W)     add (1|M0) r14.1<1>:f r14.1<0;1,0>:f r14.3<0;1,0>:f
(W)     add (1|M0) r15.0<1>:f r15.0<0;1,0>:f r15.2<0;1,0>:f
(W)     add (1|M0) r15.1<1>:f r15.1<0;1,0>:f r15.3<0;1,0>:f
(W)     add (1|M0) r16.0<1>:f r16.0<0;1,0>:f r16.2<0;1,0>:f
(W)     add (1|M0) r16.1<1>:f r16.1<0;1,0>:f r16.3<0;1,0>:f
(W)     add (1|M0) r17.0<1>:f r17.0<0;1,0>:f r17.2<0;1,0>:f
(W)     add (1|M0) r17.1<1>:f r17.1<0;1,0>:f r17.3<0;1,0>:f
(W)     add (1|M0) r18.0<1>:f r18.0<0;1,0>:f r18.2<0;1,0>:f
(W)     add (1|M0) r18.1<1>:f r18.1<0;1,0>:f r18.3<0;1,0>:f
(W)     add (1|M0) r19.0<1>:f r19.0<0;1,0>:f r19.2<0;1,0>:f
(W)     add (1|M0) r19.1<1>:f r19.1<0;1,0>:f r19.3<0;1,0>:f
(W)     add (1|M0) r20.0<1>:f r20.0<0;1,0>:f r20.2<0;1,0>:f
(W)     add (1|M0) r20.1<1>:f r20.1<0;1,0>:f r20.3<0;1,0>:f
(W)     add (1|M0) r21.0<1>:f r21.0<0;1,0>:f r21.2<0;1,0>:f
(W)     add (1|M0) r21.1<1>:f r21.1<0;1,0>:f r21.3<0;1,0>:f
(W)     add (1|M0) r22.0<1>:f r22.0<0;1,0>:f r22.2<0;1,0>:f
(W)     add (1|M0) r22.1<1>:f r22.1<0;1,0>:f r22.3<0;1,0>:f
(W)     add (1|M0) r23.0<1>:f r23.0<0;1,0>:f r23.2<0;1,0>:f
(W)     add (1|M0) r23.1<1>:f r23.1<0;1,0>:f r23.3<0;1,0>:f
(W)     add (1|M0) r24.0<1>:f r24.0<0;1,0>:f r24.2<0;1,0>:f
(W)     add (1|M0) r24.1<1>:f r24.1<0;1,0>:f r24.3<0;1,0>:f
(W)     add (1|M0) r25.0<1>:f r25.0<0;1,0>:f r25.2<0;1,0>:f
(W)     add (1|M0) r25.1<1>:f r25.1<0;1,0>:f r25.3<0;1,0>:f
(W)     add (1|M0) r26.0<1>:f r26.0<0;1,0>:f r26.2<0;1,0>:f
(W)     add (1|M0) r26.1<1>:f r26.1<0;1,0>:f r26.3<0;1,0>:f
(W)     add (1|M0) r27.0<1>:f r27.0<0;1,0>:f r27.2<0;1,0>:f
(W)     add (1|M0) r27.1<1>:f r27.1<0;1,0>:f r27.3<0;1,0>:f
(W)     add (1|M0) r28.0<1>:f r28.0<0;1,0>:f r28.2<0;1,0>:f
(W)     add (1|M0) r28.1<1>:f r28.1<0;1,0>:f r28.3<0;1,0>:f
(W)     add (1|M0) r29.0<1>:f r29.0<0;1,0>:f r29.2<0;1,0>:f
(W)     add (1|M0) r29.1<1>:f r29.1<0;1,0>:f r29.3<0;1,0>:f
(W)     add (1|M0) r30.0<1>:f r30.0<0;1,0>:f r30.2<0;1,0>:f
(W)     add (1|M0) r30.1<1>:f r30.1<0;1,0>:f r30.3<0;1,0>:f
(W)     add (1|M0) r31.0<1>:f r31.0<0;1,0>:f r31.2<0;1,0>:f
(W)     add (1|M0) r31.1<1>:f r31.1<0;1,0>:f r31.3<0;1,0>:f
(W)     add (1|M0) r32.0<1>:f r32.0<0;1,0>:f r32.2<0;1,0>:f
(W)     add (1|M0) r32.1<1>:f r32.1<0;1,0>:f r32.3<0;1,0>:f
(W)     add (1|M0) r33.0<1>:f r33.0<0;1,0>:f r33.2<0;1,0>:f
(W)     add (1|M0) r33.1<1>:f r33.1<0;1,0>:f r33.3<0;1,0>:f
(W)     add (1|M0) r34.0<1>:f r34.0<0;1,0>:f r34.2<0;1,0>:f
(W)     add (1|M0) r34.1<1>:f r34.1<0;1,0>:f r34.3<0;1,0>:f
(W)     add (1|M0) r35.0<1>:f r35.0<0;1,0>:f r35.2<0;1,0>:f
(W)     add (1|M0) r35.1<1>:f r35.1<0;1,0>:f r35.3<0;1,0>:f
// r(248 + t) holds token t's four adjacent rows.
(W)     add (1|M0) r248.0<1>:f r4.0<0;1,0>:f r4.1<0;1,0>:f
(W)     add (1|M0) r248.1<1>:f r5.0<0;1,0>:f r5.1<0;1,0>:f
(W)     add (1|M0) r248.2<1>:f r6.0<0;1,0>:f r6.1<0;1,0>:f
(W)     add (1|M0) r248.3<1>:f r7.0<0;1,0>:f r7.1<0;1,0>:f
(W)     add (1|M0) r249.0<1>:f r8.0<0;1,0>:f r8.1<0;1,0>:f
(W)     add (1|M0) r249.1<1>:f r9.0<0;1,0>:f r9.1<0;1,0>:f
(W)     add (1|M0) r249.2<1>:f r10.0<0;1,0>:f r10.1<0;1,0>:f
(W)     add (1|M0) r249.3<1>:f r11.0<0;1,0>:f r11.1<0;1,0>:f
(W)     add (1|M0) r250.0<1>:f r12.0<0;1,0>:f r12.1<0;1,0>:f
(W)     add (1|M0) r250.1<1>:f r13.0<0;1,0>:f r13.1<0;1,0>:f
(W)     add (1|M0) r250.2<1>:f r14.0<0;1,0>:f r14.1<0;1,0>:f
(W)     add (1|M0) r250.3<1>:f r15.0<0;1,0>:f r15.1<0;1,0>:f
(W)     add (1|M0) r251.0<1>:f r16.0<0;1,0>:f r16.1<0;1,0>:f
(W)     add (1|M0) r251.1<1>:f r17.0<0;1,0>:f r17.1<0;1,0>:f
(W)     add (1|M0) r251.2<1>:f r18.0<0;1,0>:f r18.1<0;1,0>:f
(W)     add (1|M0) r251.3<1>:f r19.0<0;1,0>:f r19.1<0;1,0>:f
(W)     add (1|M0) r252.0<1>:f r20.0<0;1,0>:f r20.1<0;1,0>:f
(W)     add (1|M0) r252.1<1>:f r21.0<0;1,0>:f r21.1<0;1,0>:f
(W)     add (1|M0) r252.2<1>:f r22.0<0;1,0>:f r22.1<0;1,0>:f
(W)     add (1|M0) r252.3<1>:f r23.0<0;1,0>:f r23.1<0;1,0>:f
(W)     add (1|M0) r253.0<1>:f r24.0<0;1,0>:f r24.1<0;1,0>:f
(W)     add (1|M0) r253.1<1>:f r25.0<0;1,0>:f r25.1<0;1,0>:f
(W)     add (1|M0) r253.2<1>:f r26.0<0;1,0>:f r26.1<0;1,0>:f
(W)     add (1|M0) r253.3<1>:f r27.0<0;1,0>:f r27.1<0;1,0>:f
(W)     add (1|M0) r254.0<1>:f r28.0<0;1,0>:f r28.1<0;1,0>:f
(W)     add (1|M0) r254.1<1>:f r29.0<0;1,0>:f r29.1<0;1,0>:f
(W)     add (1|M0) r254.2<1>:f r30.0<0;1,0>:f r30.1<0;1,0>:f
(W)     add (1|M0) r254.3<1>:f r31.0<0;1,0>:f r31.1<0;1,0>:f
(W)     add (1|M0) r255.0<1>:f r32.0<0;1,0>:f r32.1<0;1,0>:f
(W)     add (1|M0) r255.1<1>:f r33.0<0;1,0>:f r33.1<0;1,0>:f
(W)     add (1|M0) r255.2<1>:f r34.0<0;1,0>:f r34.1<0;1,0>:f
(W)     add (1|M0) r255.3<1>:f r35.0<0;1,0>:f r35.1<0;1,0>:f
// Each thread writes whole 64-byte lines. The group has two blocks of 16 columns, b = thread / 4, each held by four
// threads with four columns each, m = thread & 3: thread (b, m) writes block b of tokens m and m + 4. It puts its four
// of token t at 512b + 64t + 16m of local memory, and after the barrier reads the 64 bytes at 512b + 64m and 256 further.
// A row's output offset is its own token 0's (r40, less 16m) plus the rows before it. A token past the tile's is not
// stored.
(W)     and (1|M0) r16.0<1>:uw r3.8<0;1,0>:ub 3:uw {A@1}
(W)     shr (1|M0) r21.0<1>:ud r3.8<0;1,0>:ub 2:w
(W)     shl (1|M0) r21.0<1>:ud r21.0<0;1,0>:ud 9:w {I@1}
(W)     shl (1|M0) r24.0<1>:ud r16.0<0;1,0>:uw 4:w {I@3}
(W)     add (1|M0) r4.0<1>:ud r21.0<0;1,0>:ud r24.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r5.0<1>:ud r4.0<0;1,0>:ud 0x40:uw {I@1}
(W)     add (1|M0) r6.0<1>:ud r4.0<0;1,0>:ud 0x80:uw {I@2}
(W)     add (1|M0) r7.0<1>:ud r4.0<0;1,0>:ud 0xC0:uw {I@3}
(W)     add (1|M0) r8.0<1>:ud r4.0<0;1,0>:ud 0x100:uw {I@4}
(W)     add (1|M0) r9.0<1>:ud r4.0<0;1,0>:ud 0x140:uw {I@5}
(W)     add (1|M0) r10.0<1>:ud r4.0<0;1,0>:ud 0x180:uw {I@6}
(W)     add (1|M0) r11.0<1>:ud r4.0<0;1,0>:ud 0x1C0:uw {I@7}
(W)     send.slm (1|M0) null r4 r248:1 0x0 0x0200B504 {A@1,$1}
(W)     send.slm (1|M0) null r5 r249:1 0x0 0x0200B504 {A@1,$2}
(W)     send.slm (1|M0) null r6 r250:1 0x0 0x0200B504 {A@1,$3}
(W)     send.slm (1|M0) null r7 r251:1 0x0 0x0200B504 {A@1,$4}
(W)     send.slm (1|M0) null r8 r252:1 0x0 0x0200B504 {A@1,$5}
(W)     send.slm (1|M0) null r9 r253:1 0x0 0x0200B504 {A@1,$6}
(W)     send.slm (1|M0) null r10 r254:1 0x0 0x0200B504 {A@1,$7}
(W)     send.slm (1|M0) null r11 r255:1 0x0 0x0200B504 {A@1,$8}
(W)     send.slm (1|M0) r19 r3 null:0 0x0 0x0210001F {$9}
(W)     mov (1|M0) r20.2<1>:f 0.0:f
(W)     mov (2|M0) r20.10<1>:ub r3.11<0;1,0>:ub {F@1}
(W)     shl (1|M0) r22.0<1>:ud r16.0<0;1,0>:uw 6:w
(W)     add (1|M0) r21.0<1>:ud r21.0<0;1,0>:ud r22.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r22.0<1>:ud r21.0<0;1,0>:ud 0x100:uw {I@1}
(W)     mul (1|M0) r17.0<1>:ud r100.1<0;1,0>:ud r16.0<0;1,0>:uw
(W)     mov (8|M0) null<1>:ud r19.0<1;1,0>:ud {$9.dst}
(W)     send.gtwy (1|M0) null r20 null:0 0x0 0x02000004 {A@2,$10}
(W)     add (1|M0) r17.0<1>:ud r17.0<0;1,0>:ud r40.0<0;1,0>:ud {A@1}
(W)     add (1|M0) r17.0<1>:ud r17.0<0;1,0>:ud -r24.0<0;1,0>:d {I@1}
(W)     shl (1|M0) r18.0<1>:ud r100.1<0;1,0>:ud 2:w
(W)     add (1|M0) r18.0<1>:ud r18.0<0;1,0>:ud r17.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r23.0<1>:d r16.0<0;1,0>:uw 4:w
(W)     cmp (1|M0) (gt)f0.0 null<1>:d r2.7<0;1,0>:d r16.0<0;1,0>:uw
(W)     cmp (1|M0) (gt)f1.0 null<1>:d r2.7<0;1,0>:d r23.0<0;1,0>:d {I@1}
(W)     sync.bar null
(W)     send.slm (1|M0) r12 r21 null:0 0x0 0x0220D500 {A@1,$12}
(W)     send.slm (1|M0) r14 r22 null:0 0x0 0x0220D500 {A@1,$13}
        sync.nop null {$12.dst}
(W&f0.0) send.ugm (1|M0) null r17 r12:2 a0.0 0x2200D504 {ExBSO,A@1,$1}
        sync.nop null {$13.dst}
(W&f1.0) send.ugm (1|M0) null r18 r14:2 a0.0 0x2200D504 {ExBSO,A@1,$2}
(W)     mov (8|M0)               r112.0<1>:f   r3.0<1;1,0>:f                    {Compacted}
        sync.nop null {$11.dst}
        sync.nop null {$14.dst}
(W)     send.gtwy (1|M0)         null     r112    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L7392:
(W)     mov (16|M0)              null<1>:ud    0x72CA09DE:ud
(W)     mov (16|M0)              null<1>:ud    0x50105C72:ud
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
