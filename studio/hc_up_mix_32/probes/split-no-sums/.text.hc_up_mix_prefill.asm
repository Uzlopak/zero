// Up projection and stream mix of a prompt piece, 32 tokens and 32 channels a group. Each thread takes two of the four
// streams for eight channels, so a piece of one token group keeps twice as many threads busy.
// The activations arrive in tiles of eight tokens. `packed` picks the output:
//   0: mixed rows in FP32 (argument 6 is not written);
//   1: FP16 value and FP16 rounding error planes in f16_pack_tiled order, for the
//      recurrent layers' projections. The 2,048-channel row has 4,096 bytes per plane.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x024844FD           {A@1,$2} // wr:1h+0, rd:4; oword aligned block read x8
(W)     mov (8|M0)               r4.0<1>:ud    r0.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw
(W)     mul (1|M0)               r16.2<1>:d    r4.1<0;1,0>:d     32:w               {A@1}
        sync.nop                             null                             {Compacted,$2.dst}
// `m` says how many rows the recording is for; a recording made for 1,024 tokens runs fewer. `live`, argument byte
// 112, points to the step header's token count. It only decides which sums are skipped, so it is waited for later.
(W)     mov (2|M0)               r24.0<1>:ud   r7.4<1;1,0>:ud
(W)     send.ugm (1|M0)          r22      r24    null:0  0x0            0x02108580           {A@1,$16} // load.ugm.d32x1t.a64
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r16.2<0;1,0>:ud   r5.4<0;1,0>:ud   {I@1}
(f0.0)  cmp (8|M0)    (ne)f0.0   null<1>:ud    r5.5<0;1,0>:ud    0:ud              {I@1}
(~f0.0) goto (8|M0)                          L24048                  L24048
L344:
// `packed`, argument byte 96, stays in r126: r7 is a sum register below.
(W)     mov (1|M0)               r126.0<1>:ud  r7.0<0;1,0>:ud
// 32 channels and 32 tokens per group, two threads for each eight channels. Native SIMD8 lane l in subgroup g
// owns channel 8*(g&3)+l of the group's 32. Subgroups 0-3 compute streams 0 and 1, subgroups 4-7 streams 2 and 3;
// r23.0 is that pair of streams, 0 or 1. The pairs exchange their sums before the mix.
// r25 is the barrier message: r4 is the thread's copy of r0.
(W)     mov (1|M0)               r25.2<1>:ud   0x0:ud
(W)     mov (2|M0)               r25.10<1>:ub  r4.11<0;1,0>:ub                     {A@1}
(W)     add (1|M0)               r13.2<1>:d    r5.4<0;1,0>:d     -r16.2<0;1,0>:d
(W)     sel (1|M0)    (lt)f0.0   r16.7<1>:ud   r13.2<0;1,0>:ud   32:uw              {I@1}
(W)     add (1|M0)               r13.1<1>:d    r16.7<0;1,0>:d    -1:w               {I@1}
        mov (8|M0)               r2.0<1>:w     0x76543210:v
(W) shl (1|M0) r5.0<1>:d r4.6<0;1,0>:d 5:w
(W) and (1|M0) r5.2<1>:ud r4.8<0;1,0>:ub 3:uw
(W) shr (1|M0) r23.0<1>:ud r4.8<0;1,0>:ub 2:w
(W) shl (1|M0) r5.2<1>:d r5.2<0;1,0>:d 3:w {I@2}
(W) add (1|M0) r5.0<1>:d r5.0<0;1,0>:d r5.2<0;1,0>:d {I@1}
        add (8|M0) r1.0<1>:d r5.0<0;1,0>:d r2.0<1;1,0>:w {I@1}
        mul (8|M0) r1.0<1>:ud r1.0<1;1,0>:ud 212:uw {I@1}
        add (8|M0) r1.0<1>:ud r1.0<1;1,0>:ud r6.0<0;1,0>:ud {I@1}
(W) mul (1|M0) r5.1<1>:ud r5.5<0;1,0>:ud 212:uw
// Streams 2 and 3 start two streams of rows further on.
(W) mul (1|M0) r26.0<1>:ud r5.1<0;1,0>:ud r23.0<0;1,0>:uw {I@1}
(W) shl (1|M0) r26.0<1>:ud r26.0<0;1,0>:ud 1:w {I@1}
        add (8|M0) r1.0<1>:ud r1.0<1;1,0>:ud r26.0<0;1,0>:ud {A@1}
        mov (8|M0) r7.0<1>:f 0.0:f {Compacted}
// x holds value j of eight adjacent tokens side by side. r32..r35 address the tiles of tokens 0, 8, 16 and 24,
// repeating the last live tile.
(W)     sel (1|M0) (lt)f0.0 r32.0<1>:ud r13.1<0;1,0>:ud 0:uw {I@1}
(W)     and (1|M0) r32.0<1>:ud r32.0<0;1,0>:ud 0xFFFFFFF8:ud {I@1}
(W)     add (1|M0) r32.0<1>:d r32.0<0;1,0>:d r16.2<0;1,0>:d {I@1}
(W)     mul (1|M0) r32.0<1>:ud r32.0<0;1,0>:ud r5.12<0;1,0>:uw {I@1}
(W)     shl (1|M0) r32.0<1>:d r32.0<0;1,0>:d 2:w {I@1}
(W)     add (1|M0) r32.0<1>:d r32.0<0;1,0>:d r5.7<0;1,0>:d {I@1}
(W)     sel (1|M0) (lt)f0.0 r33.0<1>:ud r13.1<0;1,0>:ud 8:uw {I@1}
(W)     and (1|M0) r33.0<1>:ud r33.0<0;1,0>:ud 0xFFFFFFF8:ud {I@1}
(W)     add (1|M0) r33.0<1>:d r33.0<0;1,0>:d r16.2<0;1,0>:d {I@1}
(W)     mul (1|M0) r33.0<1>:ud r33.0<0;1,0>:ud r5.12<0;1,0>:uw {I@1}
(W)     shl (1|M0) r33.0<1>:d r33.0<0;1,0>:d 2:w {I@1}
(W)     add (1|M0) r33.0<1>:d r33.0<0;1,0>:d r5.7<0;1,0>:d {I@1}
(W)     sel (1|M0) (lt)f0.0 r34.0<1>:ud r13.1<0;1,0>:ud 16:uw {I@1}
(W)     and (1|M0) r34.0<1>:ud r34.0<0;1,0>:ud 0xFFFFFFF8:ud {I@1}
(W)     add (1|M0) r34.0<1>:d r34.0<0;1,0>:d r16.2<0;1,0>:d {I@1}
(W)     mul (1|M0) r34.0<1>:ud r34.0<0;1,0>:ud r5.12<0;1,0>:uw {I@1}
(W)     shl (1|M0) r34.0<1>:d r34.0<0;1,0>:d 2:w {I@1}
(W)     add (1|M0) r34.0<1>:d r34.0<0;1,0>:d r5.7<0;1,0>:d {I@1}
(W)     sel (1|M0) (lt)f0.0 r35.0<1>:ud r13.1<0;1,0>:ud 24:uw {I@1}
(W)     and (1|M0) r35.0<1>:ud r35.0<0;1,0>:ud 0xFFFFFFF8:ud {I@1}
(W)     add (1|M0) r35.0<1>:d r35.0<0;1,0>:d r16.2<0;1,0>:d {I@1}
(W)     mul (1|M0) r35.0<1>:ud r35.0<0;1,0>:ud r5.12<0;1,0>:uw {I@1}
(W)     shl (1|M0) r35.0<1>:d r35.0<0;1,0>:d 2:w {I@1}
(W)     add (1|M0) r35.0<1>:d r35.0<0;1,0>:d r5.7<0;1,0>:d {I@1}
// Probe: no sum loop; the mix reads whatever the sum registers hold.
(W) jmpi Lexchange
Lstream:
// Rows are 212 bytes. Fetch d at 208, then eight signed scales per half at 192+8*h.
(W) mov (1|M0) a0.0<1>:ud r6.2<0;1,0>:d {A@1}
        add (8|M0) r36.0<1>:d r1.0<1;1,0>:d r5.1<0;1,0>:d {I@1}
        add (8|M0) r78.0<1>:d r1.0<1;1,0>:d 208:w
        send.ugm (8|M0) r21 r78 null:0 a0.0 0x22100B00 {ExBSO,A@1,$0}
        add (8|M0) r79.0<1>:d r36.0<1;1,0>:d 208:w
        send.ugm (8|M0) r37 r79 null:0 a0.0 0x22100B00 {ExBSO,A@1,$1}
        mov (8|M0) r128.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r129.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r130.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r131.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r132.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r133.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r134.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r135.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r136.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r137.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r138.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r139.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r140.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r141.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r142.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r143.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r144.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r145.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r146.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r147.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r148.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r149.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r150.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r151.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r152.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r153.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r154.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r155.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r156.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r157.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r158.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r159.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r160.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r161.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r162.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r163.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r164.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r165.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r166.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r167.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r168.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r169.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r170.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r171.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r172.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r173.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r174.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r175.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r176.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r177.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r178.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r179.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r180.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r181.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r182.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r183.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r184.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r185.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r186.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r187.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r188.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r189.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r190.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r191.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r78.0<1>:uw r21.0<2;1,0>:uw {$0.dst}
        mov (8|M0) r21.0<1>:f r78.0<1;1,0>:hf {I@1}
        mov (8|M0) r79.0<1>:uw r37.0<2;1,0>:uw {$1.dst}
        mov (8|M0) r37.0<1>:f r79.0<1;1,0>:hf {I@1}
// With 16 or fewer live tokens from the group's first one, the sums of tokens 16-31 stay zero and only rows past the
// live count would read them, so their mads are jumped over; the loads and their waits stay. r16.2 is the first token.
// Not with 65-80 live tokens: there the third of three token groups is the short one, and skipping made the dispatch
// 5 % slower.
        sync.nop null {$16.dst}
(W)     add (1|M0) r22.1<1>:d r22.0<0;1,0>:d -r16.2<0;1,0>:d {I@1}
(W)     add (1|M0) r22.2<1>:d r22.0<0;1,0>:d -65:w
(W)     cmp (1|M0) (le)f1.1 null<1>:d r22.1<0;1,0>:d 16:w {I@2}
(W&f1.1) cmp (1|M0) (ge)f1.1 null<1>:ud r22.2<0;1,0>:ud 16:uw {I@2}
        sync.nop null {A@1}
(W) mov (1|M0) r13.2<1>:d 0:w
Lhalf:
(W) shl (1|M0) r13.3<1>:d r13.2<0;1,0>:d 3:w {A@1}
(W) mov (1|M0) a0.0<1>:ud r6.2<0;1,0>:d
        add3 (8|M0) r78.0<1>:d r1.0<1;0>:d r13.3<0;0>:d 192:w {I@2}
        send.ugm (8|M0) r11 r78 null:0 a0.0 0x22201500 {ExBSO,A@1,$0}
        add3 (8|M0) r79.0<1>:d r36.0<1;0>:d r13.3<0;0>:d 192:w
        send.ugm (8|M0) r38 r79 null:0 a0.0 0x22201500 {ExBSO,A@1,$1}
(W) shl (1|M0) r13.4<1>:d r13.2<0;1,0>:d 6:w
(W) shl (1|M0) r13.5<1>:d r13.2<0;1,0>:d 5:w
(W) shl (1|M0) r13.7<1>:d r13.2<0;1,0>:d 12:w
(W) mov (1|M0) r16.0<1>:d 0:w
        sync.nop null {$0.dst}
        sync.nop null {$1.dst}
// Each octet uses low nibbles in r14..15/r17..18 and high pairs in r19..20
// for the first stream, with the same three pairs in r40..45 for the second.
// Align each high pair to bits 4..5. Adding 0x60 and flipping the sign bit
// subtracts 32 independently in each byte without a carry between bytes.
(W) mov (1|M0) a0.2<1>:ud r6.2<0;1,0>:d {A@1}
        add3 (8|M0) r78.0<1>:d r1.0<1;0>:d r13.4<0;0>:d r16.0<0>:d {A@1}
        add (8|M0) r79.0<1>:d r78.0<1;1,0>:d 32:w {I@1}
        add3 (8|M0) r80.0<1>:d r1.0<1;0>:d r13.5<0;0>:d r16.0<0>:d
        add (8|M0) r80.0<1>:d r80.0<1;1,0>:d 128:w {I@1}
        send.ugm (8|M0) r14 r78 null:0 a0.2 0x22201500 {ExBSO,A@4,$4}
        send.ugm (8|M0) r17 r79 null:0 a0.2 0x22201500 {ExBSO,A@3,$5}
        send.ugm (8|M0) r19 r80 null:0 a0.2 0x22201500 {ExBSO,A@1,$6}
        add3 (8|M0) r81.0<1>:d r36.0<1;0>:d r13.4<0;0>:d r16.0<0>:d {A@1}
        add (8|M0) r82.0<1>:d r81.0<1;1,0>:d 32:w {I@1}
        add3 (8|M0) r83.0<1>:d r36.0<1;0>:d r13.5<0;0>:d r16.0<0>:d
        add (8|M0) r83.0<1>:d r83.0<1;1,0>:d 128:w {I@1}
        send.ugm (8|M0) r40 r81 null:0 a0.2 0x22201500 {ExBSO,A@4,$7}
        send.ugm (8|M0) r42 r82 null:0 a0.2 0x22201500 {ExBSO,A@3,$8}
        send.ugm (8|M0) r44 r83 null:0 a0.2 0x22201500 {ExBSO,A@1,$9}
Loctet:
// One block message loads eight values of eight tokens. r46+j.t holds
// activation j for token t, broadcast across eight channels.
// The first 16 tokens alternate between r46..61 and r110..125. The other
// 16 reuse r62..77 after their last read. Both streams share the same loads.
// acc0..7 hold the partial dots of eight tokens, so a mad reads two registers, not three.
// The weights sit in r80..87, in no register bank of an activation they meet.
// Apply each scale only after eight ordered FMAs.
(W) mad (1|M0) r16.1<1>:d r13.7<0;0>:d r16.0<0;0>:d 32:w
(W) and (1|M0) r16.3<1>:d r16.0<0;1,0>:d 16:w
(W) shr (1|M0) r16.3<1>:ud r16.3<0;1,0>:ud 1:w {I@1}
(W) mov (1|M0) a0.0<1>:ud r6.1<0;1,0>:d {A@1}
(W)     add (1|M0) r110.0<1>:d r32.0<0;1,0>:d r16.1<0;1,0>:d {A@1}
(W)     add (1|M0) r111.0<1>:d r33.0<0;1,0>:d r16.1<0;1,0>:d
(W)     add (1|M0) r112.0<1>:d r34.0<0;1,0>:d r16.1<0;1,0>:d
(W)     add (1|M0) r113.0<1>:d r35.0<0;1,0>:d r16.1<0;1,0>:d
// The next octet's loads were sent from r46..51, which these results overwrite.
        sync.allrd ($4,$5,$6,$7,$8,$9)
(W)     send.ugm (1|M0) r46 r110 null:0 a0.0 0x2280F500 {ExBSO,A@4,$0}
(W)     send.ugm (1|M0) r54 r111 null:0 a0.0 0x2280F500 {ExBSO,A@3,$1}
(W)     send.ugm (1|M0) r62 r112 null:0 a0.0 0x2280F500 {ExBSO,A@2,$2}
(W)     send.ugm (1|M0) r70 r113 null:0 a0.0 0x2280F500 {ExBSO,A@1,$3}
(W)     add (1|M0) r16.1<1>:d r16.1<0;1,0>:d 1024:w
        sync.nop null {$4.dst}
        sync.nop null {$5.dst}
        sync.nop null {$6.dst}
        sync.nop null {$7.dst}
        sync.nop null {$8.dst}
        sync.nop null {$9.dst}
        sync.nop null {A@1}
        shr (8|M0) r30.0<1>:ud r11.0<1;1,0>:ud r16.3<0;1,0>:ud
        shl (8|M0) r9.0<1>:ud r19.0<1;1,0>:ud 4:w
        shl (8|M0) r10.0<1>:ud r20.0<1;1,0>:ud 4:w
        and (8|M0) r2.0<1>:ud r14.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r3.0<1>:ud r15.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 0x30303030:ud {A@1}
        and (8|M0) r10.0<1>:ud r10.0<1;1,0>:ud 0x30303030:ud
        mov (8|M0) r30.0<1>:f r30.0<4;1,0>:b
        or (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud r9.0<1;1,0>:ud {I@2}
        or (8|M0) r3.0<1>:ud r3.0<1;1,0>:ud r10.0<1;1,0>:ud {I@2}
        add (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud 0x60606060:ud {I@2}
        add (8|M0) r3.0<1>:ud r3.0<1;1,0>:ud 0x60606060:ud {I@2}
        xor (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud 0x80808080:ud {I@2}
        xor (8|M0) r3.0<1>:ud r3.0<1;1,0>:ud 0x80808080:ud {I@2}
        mul (8|M0) r30.0<1>:f r21.0<1;1,0>:f r30.0<1;1,0>:f {F@1}
        mov (8|M0) r81.0<4>:ub r2.1<4;1,0>:ub {I@2}
        mov (8|M0) r85.0<4>:ub r3.1<4;1,0>:ub {I@2}
        mov (8|M0) r82.0<4>:ub r2.2<4;1,0>:ub
        mov (8|M0) r86.0<4>:ub r3.2<4;1,0>:ub
        mov (8|M0) r83.0<4>:ub r2.3<4;1,0>:ub
        mov (8|M0) r87.0<4>:ub r3.3<4;1,0>:ub
        mov (8|M0) r80.0<1>:f r2.0<4;1,0>:b
        mov (8|M0) r84.0<1>:f r3.0<4;1,0>:b
        mov (8|M0) r81.0<1>:f r81.0<4;1,0>:b {I@6}
        mov (8|M0) r85.0<1>:f r85.0<4;1,0>:b {I@5}
        mov (8|M0) r82.0<1>:f r82.0<4;1,0>:b {I@4}
        mov (8|M0) r86.0<1>:f r86.0<4;1,0>:b {I@3}
        mov (8|M0) r83.0<1>:f r83.0<4;1,0>:b {A@1}
        mov (8|M0) r87.0<1>:f r87.0<4;1,0>:b {I@1}
        sync.nop null {$0.dst}
        mul (8|M0) acc0.0<1>:f r80.0<1;1,0>:f r46.0<0;1,0>:f {F@1,Compacted}
        mul (8|M0) acc1.0<1>:f r80.0<1;1,0>:f r46.1<0;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r80.0<1;1,0>:f r46.2<0;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r80.0<1;1,0>:f r46.3<0;1,0>:f {Compacted}
        mul (8|M0) acc4.0<1>:f r80.0<1;1,0>:f r46.4<0;1,0>:f {Compacted}
        mul (8|M0) acc5.0<1>:f r80.0<1;1,0>:f r46.5<0;1,0>:f {Compacted}
        mul (8|M0) acc6.0<1>:f r80.0<1;1,0>:f r46.6<0;1,0>:f {Compacted}
        mul (8|M0) acc7.0<1>:f r80.0<1;1,0>:f r46.7<0;1,0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r81.0<1;0>:f r47.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r81.0<1;0>:f r47.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r81.0<1;0>:f r47.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r81.0<1;0>:f r47.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r81.0<1;0>:f r47.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r81.0<1;0>:f r47.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r81.0<1;0>:f r47.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r81.0<1;0>:f r47.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r82.0<1;0>:f r48.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r82.0<1;0>:f r48.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r82.0<1;0>:f r48.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r82.0<1;0>:f r48.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r82.0<1;0>:f r48.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r82.0<1;0>:f r48.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r82.0<1;0>:f r48.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r82.0<1;0>:f r48.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r83.0<1;0>:f r49.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r83.0<1;0>:f r49.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r83.0<1;0>:f r49.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r83.0<1;0>:f r49.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r83.0<1;0>:f r49.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r83.0<1;0>:f r49.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r83.0<1;0>:f r49.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r83.0<1;0>:f r49.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r84.0<1;0>:f r50.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r84.0<1;0>:f r50.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r84.0<1;0>:f r50.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r84.0<1;0>:f r50.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r84.0<1;0>:f r50.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r84.0<1;0>:f r50.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r84.0<1;0>:f r50.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r84.0<1;0>:f r50.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r85.0<1;0>:f r51.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r85.0<1;0>:f r51.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r85.0<1;0>:f r51.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r85.0<1;0>:f r51.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r85.0<1;0>:f r51.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r85.0<1;0>:f r51.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r85.0<1;0>:f r51.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r85.0<1;0>:f r51.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r86.0<1;0>:f r52.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r86.0<1;0>:f r52.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r86.0<1;0>:f r52.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r86.0<1;0>:f r52.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r86.0<1;0>:f r52.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r86.0<1;0>:f r52.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r86.0<1;0>:f r52.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r86.0<1;0>:f r52.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r53.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r87.0<1;0>:f r53.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r87.0<1;0>:f r53.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r87.0<1;0>:f r53.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r87.0<1;0>:f r53.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r87.0<1;0>:f r53.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r87.0<1;0>:f r53.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r87.0<1;0>:f r53.7<0>:f {Compacted}
        mad (8|M0) r160.0<1>:f r160.0<1;0>:f acc0.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r161.0<1>:f r161.0<1;0>:f acc1.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r162.0<1>:f r162.0<1;0>:f acc2.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r163.0<1>:f r163.0<1;0>:f acc3.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r164.0<1>:f r164.0<1;0>:f acc4.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r165.0<1>:f r165.0<1;0>:f acc5.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r166.0<1>:f r166.0<1;0>:f acc6.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r167.0<1>:f r167.0<1;0>:f acc7.0<1;0>:f r30.0<1>:f {Compacted}
        sync.nop null {$1.dst}
        mul (8|M0) acc0.0<1>:f r80.0<1;1,0>:f r54.0<0;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r80.0<1;1,0>:f r54.1<0;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r80.0<1;1,0>:f r54.2<0;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r80.0<1;1,0>:f r54.3<0;1,0>:f {Compacted}
        mul (8|M0) acc4.0<1>:f r80.0<1;1,0>:f r54.4<0;1,0>:f {Compacted}
        mul (8|M0) acc5.0<1>:f r80.0<1;1,0>:f r54.5<0;1,0>:f {Compacted}
        mul (8|M0) acc6.0<1>:f r80.0<1;1,0>:f r54.6<0;1,0>:f {Compacted}
        mul (8|M0) acc7.0<1>:f r80.0<1;1,0>:f r54.7<0;1,0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r81.0<1;0>:f r55.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r81.0<1;0>:f r55.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r81.0<1;0>:f r55.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r81.0<1;0>:f r55.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r81.0<1;0>:f r55.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r81.0<1;0>:f r55.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r81.0<1;0>:f r55.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r81.0<1;0>:f r55.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r82.0<1;0>:f r56.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r82.0<1;0>:f r56.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r82.0<1;0>:f r56.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r82.0<1;0>:f r56.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r82.0<1;0>:f r56.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r82.0<1;0>:f r56.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r82.0<1;0>:f r56.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r82.0<1;0>:f r56.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r83.0<1;0>:f r57.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r83.0<1;0>:f r57.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r83.0<1;0>:f r57.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r83.0<1;0>:f r57.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r83.0<1;0>:f r57.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r83.0<1;0>:f r57.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r83.0<1;0>:f r57.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r83.0<1;0>:f r57.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r84.0<1;0>:f r58.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r84.0<1;0>:f r58.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r84.0<1;0>:f r58.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r84.0<1;0>:f r58.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r84.0<1;0>:f r58.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r84.0<1;0>:f r58.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r84.0<1;0>:f r58.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r84.0<1;0>:f r58.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r85.0<1;0>:f r59.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r85.0<1;0>:f r59.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r85.0<1;0>:f r59.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r85.0<1;0>:f r59.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r85.0<1;0>:f r59.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r85.0<1;0>:f r59.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r85.0<1;0>:f r59.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r85.0<1;0>:f r59.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r86.0<1;0>:f r60.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r86.0<1;0>:f r60.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r86.0<1;0>:f r60.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r86.0<1;0>:f r60.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r86.0<1;0>:f r60.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r86.0<1;0>:f r60.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r86.0<1;0>:f r60.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r86.0<1;0>:f r60.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r61.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r87.0<1;0>:f r61.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r87.0<1;0>:f r61.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r87.0<1;0>:f r61.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r87.0<1;0>:f r61.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r87.0<1;0>:f r61.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r87.0<1;0>:f r61.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r87.0<1;0>:f r61.7<0>:f {Compacted}
        mad (8|M0) r168.0<1>:f r168.0<1;0>:f acc0.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r169.0<1>:f r169.0<1;0>:f acc1.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r170.0<1>:f r170.0<1;0>:f acc2.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r171.0<1>:f r171.0<1;0>:f acc3.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r172.0<1>:f r172.0<1;0>:f acc4.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r173.0<1>:f r173.0<1;0>:f acc5.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r174.0<1>:f r174.0<1;0>:f acc6.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r175.0<1>:f r175.0<1;0>:f acc7.0<1;0>:f r30.0<1>:f {Compacted}
        sync.nop null {$2.dst}
(W&f1.1) jmpi Lpast_a1
        mul (8|M0) acc0.0<1>:f r80.0<1;1,0>:f r62.0<0;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r80.0<1;1,0>:f r62.1<0;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r80.0<1;1,0>:f r62.2<0;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r80.0<1;1,0>:f r62.3<0;1,0>:f {Compacted}
        mul (8|M0) acc4.0<1>:f r80.0<1;1,0>:f r62.4<0;1,0>:f {Compacted}
        mul (8|M0) acc5.0<1>:f r80.0<1;1,0>:f r62.5<0;1,0>:f {Compacted}
        mul (8|M0) acc6.0<1>:f r80.0<1;1,0>:f r62.6<0;1,0>:f {Compacted}
        mul (8|M0) acc7.0<1>:f r80.0<1;1,0>:f r62.7<0;1,0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r81.0<1;0>:f r63.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r81.0<1;0>:f r63.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r81.0<1;0>:f r63.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r81.0<1;0>:f r63.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r81.0<1;0>:f r63.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r81.0<1;0>:f r63.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r81.0<1;0>:f r63.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r81.0<1;0>:f r63.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r82.0<1;0>:f r64.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r82.0<1;0>:f r64.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r82.0<1;0>:f r64.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r82.0<1;0>:f r64.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r82.0<1;0>:f r64.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r82.0<1;0>:f r64.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r82.0<1;0>:f r64.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r82.0<1;0>:f r64.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r83.0<1;0>:f r65.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r83.0<1;0>:f r65.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r83.0<1;0>:f r65.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r83.0<1;0>:f r65.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r83.0<1;0>:f r65.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r83.0<1;0>:f r65.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r83.0<1;0>:f r65.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r83.0<1;0>:f r65.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r84.0<1;0>:f r66.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r84.0<1;0>:f r66.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r84.0<1;0>:f r66.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r84.0<1;0>:f r66.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r84.0<1;0>:f r66.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r84.0<1;0>:f r66.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r84.0<1;0>:f r66.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r84.0<1;0>:f r66.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r85.0<1;0>:f r67.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r85.0<1;0>:f r67.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r85.0<1;0>:f r67.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r85.0<1;0>:f r67.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r85.0<1;0>:f r67.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r85.0<1;0>:f r67.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r85.0<1;0>:f r67.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r85.0<1;0>:f r67.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r86.0<1;0>:f r68.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r86.0<1;0>:f r68.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r86.0<1;0>:f r68.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r86.0<1;0>:f r68.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r86.0<1;0>:f r68.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r86.0<1;0>:f r68.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r86.0<1;0>:f r68.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r86.0<1;0>:f r68.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r69.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r87.0<1;0>:f r69.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r87.0<1;0>:f r69.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r87.0<1;0>:f r69.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r87.0<1;0>:f r69.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r87.0<1;0>:f r69.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r87.0<1;0>:f r69.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r87.0<1;0>:f r69.7<0>:f {Compacted}
        mad (8|M0) r176.0<1>:f r176.0<1;0>:f acc0.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r177.0<1>:f r177.0<1;0>:f acc1.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r178.0<1>:f r178.0<1;0>:f acc2.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r179.0<1>:f r179.0<1;0>:f acc3.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r180.0<1>:f r180.0<1;0>:f acc4.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r181.0<1>:f r181.0<1;0>:f acc5.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r182.0<1>:f r182.0<1;0>:f acc6.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r183.0<1>:f r183.0<1;0>:f acc7.0<1;0>:f r30.0<1>:f {Compacted}
        sync.nop null {$3.dst}
        mul (8|M0) acc0.0<1>:f r80.0<1;1,0>:f r70.0<0;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r80.0<1;1,0>:f r70.1<0;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r80.0<1;1,0>:f r70.2<0;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r80.0<1;1,0>:f r70.3<0;1,0>:f {Compacted}
        mul (8|M0) acc4.0<1>:f r80.0<1;1,0>:f r70.4<0;1,0>:f {Compacted}
        mul (8|M0) acc5.0<1>:f r80.0<1;1,0>:f r70.5<0;1,0>:f {Compacted}
        mul (8|M0) acc6.0<1>:f r80.0<1;1,0>:f r70.6<0;1,0>:f {Compacted}
        mul (8|M0) acc7.0<1>:f r80.0<1;1,0>:f r70.7<0;1,0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r81.0<1;0>:f r71.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r81.0<1;0>:f r71.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r81.0<1;0>:f r71.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r81.0<1;0>:f r71.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r81.0<1;0>:f r71.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r81.0<1;0>:f r71.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r81.0<1;0>:f r71.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r81.0<1;0>:f r71.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r82.0<1;0>:f r72.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r82.0<1;0>:f r72.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r82.0<1;0>:f r72.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r82.0<1;0>:f r72.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r82.0<1;0>:f r72.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r82.0<1;0>:f r72.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r82.0<1;0>:f r72.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r82.0<1;0>:f r72.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r83.0<1;0>:f r73.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r83.0<1;0>:f r73.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r83.0<1;0>:f r73.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r83.0<1;0>:f r73.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r83.0<1;0>:f r73.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r83.0<1;0>:f r73.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r83.0<1;0>:f r73.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r83.0<1;0>:f r73.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r84.0<1;0>:f r74.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r84.0<1;0>:f r74.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r84.0<1;0>:f r74.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r84.0<1;0>:f r74.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r84.0<1;0>:f r74.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r84.0<1;0>:f r74.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r84.0<1;0>:f r74.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r84.0<1;0>:f r74.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r85.0<1;0>:f r75.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r85.0<1;0>:f r75.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r85.0<1;0>:f r75.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r85.0<1;0>:f r75.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r85.0<1;0>:f r75.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r85.0<1;0>:f r75.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r85.0<1;0>:f r75.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r85.0<1;0>:f r75.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r86.0<1;0>:f r76.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r86.0<1;0>:f r76.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r86.0<1;0>:f r76.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r86.0<1;0>:f r76.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r86.0<1;0>:f r76.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r86.0<1;0>:f r76.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r86.0<1;0>:f r76.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r86.0<1;0>:f r76.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r77.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r87.0<1;0>:f r77.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r87.0<1;0>:f r77.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r87.0<1;0>:f r77.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r87.0<1;0>:f r77.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r87.0<1;0>:f r77.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r87.0<1;0>:f r77.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r87.0<1;0>:f r77.7<0>:f {Compacted}
        mad (8|M0) r184.0<1>:f r184.0<1;0>:f acc0.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r185.0<1>:f r185.0<1;0>:f acc1.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r186.0<1>:f r186.0<1;0>:f acc2.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r187.0<1>:f r187.0<1;0>:f acc3.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r188.0<1>:f r188.0<1;0>:f acc4.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r189.0<1>:f r189.0<1;0>:f acc5.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r190.0<1>:f r190.0<1;0>:f acc6.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r191.0<1>:f r191.0<1;0>:f acc7.0<1;0>:f r30.0<1>:f {Compacted}
Lpast_a1:
        sync.nop null {$3.dst}
        sync.nop null {A@1}
        shr (8|M0) r30.0<1>:ud r38.0<1;1,0>:ud r16.3<0;1,0>:ud
        shl (8|M0) r9.0<1>:ud r44.0<1;1,0>:ud 4:w
        shl (8|M0) r10.0<1>:ud r45.0<1;1,0>:ud 4:w
        and (8|M0) r2.0<1>:ud r40.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r3.0<1>:ud r41.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 0x30303030:ud {A@1}
        and (8|M0) r10.0<1>:ud r10.0<1;1,0>:ud 0x30303030:ud
        mov (8|M0) r30.0<1>:f r30.0<4;1,0>:b
        or (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud r9.0<1;1,0>:ud {I@2}
        or (8|M0) r3.0<1>:ud r3.0<1;1,0>:ud r10.0<1;1,0>:ud {I@2}
        add (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud 0x60606060:ud {I@2}
        add (8|M0) r3.0<1>:ud r3.0<1;1,0>:ud 0x60606060:ud {I@2}
        xor (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud 0x80808080:ud {I@2}
        xor (8|M0) r3.0<1>:ud r3.0<1;1,0>:ud 0x80808080:ud {I@2}
        mul (8|M0) r30.0<1>:f r37.0<1;1,0>:f r30.0<1;1,0>:f {F@1}
        mov (8|M0) r81.0<4>:ub r2.1<4;1,0>:ub {I@2}
        mov (8|M0) r85.0<4>:ub r3.1<4;1,0>:ub {I@2}
        mov (8|M0) r82.0<4>:ub r2.2<4;1,0>:ub
        mov (8|M0) r86.0<4>:ub r3.2<4;1,0>:ub
        mov (8|M0) r83.0<4>:ub r2.3<4;1,0>:ub
        mov (8|M0) r87.0<4>:ub r3.3<4;1,0>:ub
        mov (8|M0) r80.0<1>:f r2.0<4;1,0>:b
        mov (8|M0) r84.0<1>:f r3.0<4;1,0>:b
        mov (8|M0) r81.0<1>:f r81.0<4;1,0>:b {I@6}
        mov (8|M0) r85.0<1>:f r85.0<4;1,0>:b {I@5}
        mov (8|M0) r82.0<1>:f r82.0<4;1,0>:b {I@4}
        mov (8|M0) r86.0<1>:f r86.0<4;1,0>:b {I@3}
        mov (8|M0) r83.0<1>:f r83.0<4;1,0>:b {I@2}
        mov (8|M0) r87.0<1>:f r87.0<4;1,0>:b {I@1}
(W)     add (1|M0) r2.0<1>:d r32.0<0;1,0>:d r16.1<0;1,0>:d {F@7}
(W)     add (1|M0) r3.0<1>:d r33.0<0;1,0>:d r16.1<0;1,0>:d
(W)     add (1|M0) r9.0<1>:d r34.0<0;1,0>:d r16.1<0;1,0>:d
(W)     add (1|M0) r10.0<1>:d r35.0<0;1,0>:d r16.1<0;1,0>:d
(W)     add (1|M0) r16.1<1>:d r16.1<0;1,0>:d 1024:w
(W)     send.ugm (1|M0) r110 r2 null:0 a0.0 0x2280F500 {ExBSO,A@1,$0}
(W)     send.ugm (1|M0) r118 r3 null:0 a0.0 0x2280F500 {ExBSO,A@1,$1}
(W&f1.1) jmpi Lpast_b12
        mul (8|M0) acc0.0<1>:f r80.0<1;1,0>:f r62.0<0;1,0>:f {F@1,Compacted}
        mul (8|M0) acc1.0<1>:f r80.0<1;1,0>:f r62.1<0;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r80.0<1;1,0>:f r62.2<0;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r80.0<1;1,0>:f r62.3<0;1,0>:f {Compacted}
        mul (8|M0) acc4.0<1>:f r80.0<1;1,0>:f r62.4<0;1,0>:f {Compacted}
        mul (8|M0) acc5.0<1>:f r80.0<1;1,0>:f r62.5<0;1,0>:f {Compacted}
        mul (8|M0) acc6.0<1>:f r80.0<1;1,0>:f r62.6<0;1,0>:f {Compacted}
        mul (8|M0) acc7.0<1>:f r80.0<1;1,0>:f r62.7<0;1,0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r81.0<1;0>:f r63.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r81.0<1;0>:f r63.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r81.0<1;0>:f r63.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r81.0<1;0>:f r63.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r81.0<1;0>:f r63.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r81.0<1;0>:f r63.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r81.0<1;0>:f r63.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r81.0<1;0>:f r63.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r82.0<1;0>:f r64.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r82.0<1;0>:f r64.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r82.0<1;0>:f r64.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r82.0<1;0>:f r64.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r82.0<1;0>:f r64.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r82.0<1;0>:f r64.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r82.0<1;0>:f r64.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r82.0<1;0>:f r64.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r83.0<1;0>:f r65.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r83.0<1;0>:f r65.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r83.0<1;0>:f r65.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r83.0<1;0>:f r65.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r83.0<1;0>:f r65.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r83.0<1;0>:f r65.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r83.0<1;0>:f r65.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r83.0<1;0>:f r65.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r84.0<1;0>:f r66.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r84.0<1;0>:f r66.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r84.0<1;0>:f r66.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r84.0<1;0>:f r66.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r84.0<1;0>:f r66.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r84.0<1;0>:f r66.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r84.0<1;0>:f r66.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r84.0<1;0>:f r66.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r85.0<1;0>:f r67.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r85.0<1;0>:f r67.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r85.0<1;0>:f r67.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r85.0<1;0>:f r67.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r85.0<1;0>:f r67.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r85.0<1;0>:f r67.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r85.0<1;0>:f r67.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r85.0<1;0>:f r67.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r86.0<1;0>:f r68.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r86.0<1;0>:f r68.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r86.0<1;0>:f r68.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r86.0<1;0>:f r68.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r86.0<1;0>:f r68.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r86.0<1;0>:f r68.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r86.0<1;0>:f r68.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r86.0<1;0>:f r68.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r69.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r87.0<1;0>:f r69.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r87.0<1;0>:f r69.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r87.0<1;0>:f r69.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r87.0<1;0>:f r69.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r87.0<1;0>:f r69.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r87.0<1;0>:f r69.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r87.0<1;0>:f r69.7<0>:f {Compacted}
        mad (8|M0) r144.0<1>:f r144.0<1;0>:f acc0.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r145.0<1>:f r145.0<1;0>:f acc1.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r146.0<1>:f r146.0<1;0>:f acc2.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r147.0<1>:f r147.0<1;0>:f acc3.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r148.0<1>:f r148.0<1;0>:f acc4.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r149.0<1>:f r149.0<1;0>:f acc5.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r150.0<1>:f r150.0<1;0>:f acc6.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r151.0<1>:f r151.0<1;0>:f acc7.0<1;0>:f r30.0<1>:f {Compacted}
Lpast_b12:
(W)     send.ugm (1|M0) r62 r9 null:0 a0.0 0x2280F500 {ExBSO,A@1,$2}
(W&f1.1) jmpi Lpast_b13
        mul (8|M0) acc0.0<1>:f r80.0<1;1,0>:f r70.0<0;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r80.0<1;1,0>:f r70.1<0;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r80.0<1;1,0>:f r70.2<0;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r80.0<1;1,0>:f r70.3<0;1,0>:f {Compacted}
        mul (8|M0) acc4.0<1>:f r80.0<1;1,0>:f r70.4<0;1,0>:f {Compacted}
        mul (8|M0) acc5.0<1>:f r80.0<1;1,0>:f r70.5<0;1,0>:f {Compacted}
        mul (8|M0) acc6.0<1>:f r80.0<1;1,0>:f r70.6<0;1,0>:f {Compacted}
        mul (8|M0) acc7.0<1>:f r80.0<1;1,0>:f r70.7<0;1,0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r81.0<1;0>:f r71.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r81.0<1;0>:f r71.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r81.0<1;0>:f r71.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r81.0<1;0>:f r71.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r81.0<1;0>:f r71.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r81.0<1;0>:f r71.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r81.0<1;0>:f r71.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r81.0<1;0>:f r71.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r82.0<1;0>:f r72.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r82.0<1;0>:f r72.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r82.0<1;0>:f r72.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r82.0<1;0>:f r72.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r82.0<1;0>:f r72.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r82.0<1;0>:f r72.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r82.0<1;0>:f r72.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r82.0<1;0>:f r72.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r83.0<1;0>:f r73.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r83.0<1;0>:f r73.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r83.0<1;0>:f r73.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r83.0<1;0>:f r73.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r83.0<1;0>:f r73.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r83.0<1;0>:f r73.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r83.0<1;0>:f r73.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r83.0<1;0>:f r73.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r84.0<1;0>:f r74.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r84.0<1;0>:f r74.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r84.0<1;0>:f r74.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r84.0<1;0>:f r74.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r84.0<1;0>:f r74.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r84.0<1;0>:f r74.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r84.0<1;0>:f r74.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r84.0<1;0>:f r74.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r85.0<1;0>:f r75.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r85.0<1;0>:f r75.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r85.0<1;0>:f r75.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r85.0<1;0>:f r75.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r85.0<1;0>:f r75.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r85.0<1;0>:f r75.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r85.0<1;0>:f r75.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r85.0<1;0>:f r75.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r86.0<1;0>:f r76.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r86.0<1;0>:f r76.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r86.0<1;0>:f r76.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r86.0<1;0>:f r76.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r86.0<1;0>:f r76.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r86.0<1;0>:f r76.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r86.0<1;0>:f r76.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r86.0<1;0>:f r76.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r77.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r87.0<1;0>:f r77.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r87.0<1;0>:f r77.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r87.0<1;0>:f r77.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r87.0<1;0>:f r77.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r87.0<1;0>:f r77.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r87.0<1;0>:f r77.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r87.0<1;0>:f r77.7<0>:f {Compacted}
        mad (8|M0) r152.0<1>:f r152.0<1;0>:f acc0.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r153.0<1>:f r153.0<1;0>:f acc1.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r154.0<1>:f r154.0<1;0>:f acc2.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r155.0<1>:f r155.0<1;0>:f acc3.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r156.0<1>:f r156.0<1;0>:f acc4.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r157.0<1>:f r157.0<1;0>:f acc5.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r158.0<1>:f r158.0<1;0>:f acc6.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r159.0<1>:f r159.0<1;0>:f acc7.0<1;0>:f r30.0<1>:f {Compacted}
Lpast_b13:
(W)     send.ugm (1|M0) r70 r10 null:0 a0.0 0x2280F500 {ExBSO,A@1,$3}
        mul (8|M0) acc0.0<1>:f r80.0<1;1,0>:f r46.0<0;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r80.0<1;1,0>:f r46.1<0;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r80.0<1;1,0>:f r46.2<0;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r80.0<1;1,0>:f r46.3<0;1,0>:f {Compacted}
        mul (8|M0) acc4.0<1>:f r80.0<1;1,0>:f r46.4<0;1,0>:f {Compacted}
        mul (8|M0) acc5.0<1>:f r80.0<1;1,0>:f r46.5<0;1,0>:f {Compacted}
        mul (8|M0) acc6.0<1>:f r80.0<1;1,0>:f r46.6<0;1,0>:f {Compacted}
        mul (8|M0) acc7.0<1>:f r80.0<1;1,0>:f r46.7<0;1,0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r81.0<1;0>:f r47.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r81.0<1;0>:f r47.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r81.0<1;0>:f r47.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r81.0<1;0>:f r47.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r81.0<1;0>:f r47.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r81.0<1;0>:f r47.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r81.0<1;0>:f r47.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r81.0<1;0>:f r47.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r82.0<1;0>:f r48.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r82.0<1;0>:f r48.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r82.0<1;0>:f r48.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r82.0<1;0>:f r48.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r82.0<1;0>:f r48.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r82.0<1;0>:f r48.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r82.0<1;0>:f r48.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r82.0<1;0>:f r48.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r83.0<1;0>:f r49.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r83.0<1;0>:f r49.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r83.0<1;0>:f r49.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r83.0<1;0>:f r49.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r83.0<1;0>:f r49.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r83.0<1;0>:f r49.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r83.0<1;0>:f r49.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r83.0<1;0>:f r49.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r84.0<1;0>:f r50.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r84.0<1;0>:f r50.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r84.0<1;0>:f r50.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r84.0<1;0>:f r50.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r84.0<1;0>:f r50.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r84.0<1;0>:f r50.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r84.0<1;0>:f r50.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r84.0<1;0>:f r50.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r85.0<1;0>:f r51.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r85.0<1;0>:f r51.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r85.0<1;0>:f r51.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r85.0<1;0>:f r51.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r85.0<1;0>:f r51.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r85.0<1;0>:f r51.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r85.0<1;0>:f r51.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r85.0<1;0>:f r51.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r86.0<1;0>:f r52.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r86.0<1;0>:f r52.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r86.0<1;0>:f r52.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r86.0<1;0>:f r52.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r86.0<1;0>:f r52.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r86.0<1;0>:f r52.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r86.0<1;0>:f r52.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r86.0<1;0>:f r52.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r53.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r87.0<1;0>:f r53.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r87.0<1;0>:f r53.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r87.0<1;0>:f r53.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r87.0<1;0>:f r53.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r87.0<1;0>:f r53.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r87.0<1;0>:f r53.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r87.0<1;0>:f r53.7<0>:f {Compacted}
        mad (8|M0) r128.0<1>:f r128.0<1;0>:f acc0.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r129.0<1>:f r129.0<1;0>:f acc1.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r130.0<1>:f r130.0<1;0>:f acc2.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r131.0<1>:f r131.0<1;0>:f acc3.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r132.0<1>:f r132.0<1;0>:f acc4.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r133.0<1>:f r133.0<1;0>:f acc5.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r134.0<1>:f r134.0<1;0>:f acc6.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r135.0<1>:f r135.0<1;0>:f acc7.0<1;0>:f r30.0<1>:f {Compacted}
        mul (8|M0) acc0.0<1>:f r80.0<1;1,0>:f r54.0<0;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r80.0<1;1,0>:f r54.1<0;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r80.0<1;1,0>:f r54.2<0;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r80.0<1;1,0>:f r54.3<0;1,0>:f {Compacted}
        mul (8|M0) acc4.0<1>:f r80.0<1;1,0>:f r54.4<0;1,0>:f {Compacted}
        mul (8|M0) acc5.0<1>:f r80.0<1;1,0>:f r54.5<0;1,0>:f {Compacted}
        mul (8|M0) acc6.0<1>:f r80.0<1;1,0>:f r54.6<0;1,0>:f {Compacted}
        mul (8|M0) acc7.0<1>:f r80.0<1;1,0>:f r54.7<0;1,0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r81.0<1;0>:f r55.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r81.0<1;0>:f r55.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r81.0<1;0>:f r55.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r81.0<1;0>:f r55.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r81.0<1;0>:f r55.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r81.0<1;0>:f r55.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r81.0<1;0>:f r55.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r81.0<1;0>:f r55.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r82.0<1;0>:f r56.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r82.0<1;0>:f r56.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r82.0<1;0>:f r56.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r82.0<1;0>:f r56.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r82.0<1;0>:f r56.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r82.0<1;0>:f r56.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r82.0<1;0>:f r56.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r82.0<1;0>:f r56.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r83.0<1;0>:f r57.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r83.0<1;0>:f r57.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r83.0<1;0>:f r57.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r83.0<1;0>:f r57.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r83.0<1;0>:f r57.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r83.0<1;0>:f r57.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r83.0<1;0>:f r57.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r83.0<1;0>:f r57.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r84.0<1;0>:f r58.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r84.0<1;0>:f r58.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r84.0<1;0>:f r58.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r84.0<1;0>:f r58.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r84.0<1;0>:f r58.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r84.0<1;0>:f r58.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r84.0<1;0>:f r58.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r84.0<1;0>:f r58.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r85.0<1;0>:f r59.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r85.0<1;0>:f r59.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r85.0<1;0>:f r59.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r85.0<1;0>:f r59.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r85.0<1;0>:f r59.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r85.0<1;0>:f r59.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r85.0<1;0>:f r59.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r85.0<1;0>:f r59.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r86.0<1;0>:f r60.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r86.0<1;0>:f r60.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r86.0<1;0>:f r60.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r86.0<1;0>:f r60.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r86.0<1;0>:f r60.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r86.0<1;0>:f r60.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r86.0<1;0>:f r60.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r86.0<1;0>:f r60.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r61.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r87.0<1;0>:f r61.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r87.0<1;0>:f r61.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r87.0<1;0>:f r61.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r87.0<1;0>:f r61.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r87.0<1;0>:f r61.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r87.0<1;0>:f r61.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r87.0<1;0>:f r61.7<0>:f {Compacted}
        mad (8|M0) r136.0<1>:f r136.0<1;0>:f acc0.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r137.0<1>:f r137.0<1;0>:f acc1.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r138.0<1>:f r138.0<1;0>:f acc2.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r139.0<1>:f r139.0<1;0>:f acc3.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r140.0<1>:f r140.0<1;0>:f acc4.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r141.0<1>:f r141.0<1;0>:f acc5.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r142.0<1>:f r142.0<1;0>:f acc6.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r143.0<1>:f r143.0<1;0>:f acc7.0<1;0>:f r30.0<1>:f {Compacted}
// Quarter 1
        sync.nop null {$0.src}
        sync.nop null {$1.src}
        sync.nop null {$2.src}
        sync.nop null {$3.src}
        sync.nop null {A@1}
        shr (8|M0) r30.0<1>:ud r11.0<1;1,0>:ud r16.3<0;1,0>:ud
        shl (8|M0) r9.0<1>:ud r19.0<1;1,0>:ud 2:w
        shl (8|M0) r10.0<1>:ud r20.0<1;1,0>:ud 2:w
        mov (8|M0) r31.0<4>:ub r30.2<4;1,0>:ub {A@1}
        and (8|M0) r2.0<1>:ud r17.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r3.0<1>:ud r18.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 0x30303030:ud
        and (8|M0) r10.0<1>:ud r10.0<1;1,0>:ud 0x30303030:ud
        mov (8|M0) r30.0<1>:f r31.0<4;1,0>:b {I@5}
        or (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud r9.0<1;1,0>:ud {I@2}
        or (8|M0) r3.0<1>:ud r3.0<1;1,0>:ud r10.0<1;1,0>:ud {I@2}
        add (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud 0x60606060:ud {I@2}
        add (8|M0) r3.0<1>:ud r3.0<1;1,0>:ud 0x60606060:ud {I@2}
        xor (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud 0x80808080:ud {I@2}
        xor (8|M0) r3.0<1>:ud r3.0<1;1,0>:ud 0x80808080:ud {I@2}
        mul (8|M0) r30.0<1>:f r21.0<1;1,0>:f r30.0<1;1,0>:f {F@1}
        mov (8|M0) r81.0<4>:ub r2.1<4;1,0>:ub {I@2}
        mov (8|M0) r85.0<4>:ub r3.1<4;1,0>:ub {I@2}
        mov (8|M0) r82.0<4>:ub r2.2<4;1,0>:ub
        mov (8|M0) r86.0<4>:ub r3.2<4;1,0>:ub
        mov (8|M0) r83.0<4>:ub r2.3<4;1,0>:ub
        mov (8|M0) r87.0<4>:ub r3.3<4;1,0>:ub
        mov (8|M0) r80.0<1>:f r2.0<4;1,0>:b
        mov (8|M0) r84.0<1>:f r3.0<4;1,0>:b
        mov (8|M0) r81.0<1>:f r81.0<4;1,0>:b {I@6}
        mov (8|M0) r85.0<1>:f r85.0<4;1,0>:b {I@5}
        mov (8|M0) r82.0<1>:f r82.0<4;1,0>:b {I@4}
        mov (8|M0) r86.0<1>:f r86.0<4;1,0>:b {I@3}
        mov (8|M0) r83.0<1>:f r83.0<4;1,0>:b {A@1}
        mov (8|M0) r87.0<1>:f r87.0<4;1,0>:b {I@1}
        sync.nop null {$0.dst}
        mul (8|M0) acc0.0<1>:f r80.0<1;1,0>:f r110.0<0;1,0>:f {F@1,Compacted}
        mul (8|M0) acc1.0<1>:f r80.0<1;1,0>:f r110.1<0;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r80.0<1;1,0>:f r110.2<0;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r80.0<1;1,0>:f r110.3<0;1,0>:f {Compacted}
        mul (8|M0) acc4.0<1>:f r80.0<1;1,0>:f r110.4<0;1,0>:f {Compacted}
        mul (8|M0) acc5.0<1>:f r80.0<1;1,0>:f r110.5<0;1,0>:f {Compacted}
        mul (8|M0) acc6.0<1>:f r80.0<1;1,0>:f r110.6<0;1,0>:f {Compacted}
        mul (8|M0) acc7.0<1>:f r80.0<1;1,0>:f r110.7<0;1,0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r81.0<1;0>:f r111.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r81.0<1;0>:f r111.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r81.0<1;0>:f r111.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r81.0<1;0>:f r111.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r81.0<1;0>:f r111.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r81.0<1;0>:f r111.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r81.0<1;0>:f r111.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r81.0<1;0>:f r111.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r82.0<1;0>:f r112.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r82.0<1;0>:f r112.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r82.0<1;0>:f r112.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r82.0<1;0>:f r112.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r82.0<1;0>:f r112.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r82.0<1;0>:f r112.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r82.0<1;0>:f r112.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r82.0<1;0>:f r112.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r83.0<1;0>:f r113.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r83.0<1;0>:f r113.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r83.0<1;0>:f r113.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r83.0<1;0>:f r113.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r83.0<1;0>:f r113.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r83.0<1;0>:f r113.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r83.0<1;0>:f r113.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r83.0<1;0>:f r113.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r84.0<1;0>:f r114.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r84.0<1;0>:f r114.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r84.0<1;0>:f r114.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r84.0<1;0>:f r114.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r84.0<1;0>:f r114.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r84.0<1;0>:f r114.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r84.0<1;0>:f r114.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r84.0<1;0>:f r114.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r85.0<1;0>:f r115.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r85.0<1;0>:f r115.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r85.0<1;0>:f r115.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r85.0<1;0>:f r115.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r85.0<1;0>:f r115.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r85.0<1;0>:f r115.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r85.0<1;0>:f r115.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r85.0<1;0>:f r115.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r86.0<1;0>:f r116.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r86.0<1;0>:f r116.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r86.0<1;0>:f r116.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r86.0<1;0>:f r116.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r86.0<1;0>:f r116.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r86.0<1;0>:f r116.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r86.0<1;0>:f r116.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r86.0<1;0>:f r116.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r117.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r87.0<1;0>:f r117.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r87.0<1;0>:f r117.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r87.0<1;0>:f r117.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r87.0<1;0>:f r117.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r87.0<1;0>:f r117.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r87.0<1;0>:f r117.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r87.0<1;0>:f r117.7<0>:f {Compacted}
        mad (8|M0) r160.0<1>:f r160.0<1;0>:f acc0.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r161.0<1>:f r161.0<1;0>:f acc1.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r162.0<1>:f r162.0<1;0>:f acc2.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r163.0<1>:f r163.0<1;0>:f acc3.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r164.0<1>:f r164.0<1;0>:f acc4.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r165.0<1>:f r165.0<1;0>:f acc5.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r166.0<1>:f r166.0<1;0>:f acc6.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r167.0<1>:f r167.0<1;0>:f acc7.0<1;0>:f r30.0<1>:f {Compacted}
        sync.nop null {$1.dst}
        mul (8|M0) acc0.0<1>:f r80.0<1;1,0>:f r118.0<0;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r80.0<1;1,0>:f r118.1<0;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r80.0<1;1,0>:f r118.2<0;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r80.0<1;1,0>:f r118.3<0;1,0>:f {Compacted}
        mul (8|M0) acc4.0<1>:f r80.0<1;1,0>:f r118.4<0;1,0>:f {Compacted}
        mul (8|M0) acc5.0<1>:f r80.0<1;1,0>:f r118.5<0;1,0>:f {Compacted}
        mul (8|M0) acc6.0<1>:f r80.0<1;1,0>:f r118.6<0;1,0>:f {Compacted}
        mul (8|M0) acc7.0<1>:f r80.0<1;1,0>:f r118.7<0;1,0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r81.0<1;0>:f r119.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r81.0<1;0>:f r119.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r81.0<1;0>:f r119.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r81.0<1;0>:f r119.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r81.0<1;0>:f r119.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r81.0<1;0>:f r119.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r81.0<1;0>:f r119.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r81.0<1;0>:f r119.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r82.0<1;0>:f r120.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r82.0<1;0>:f r120.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r82.0<1;0>:f r120.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r82.0<1;0>:f r120.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r82.0<1;0>:f r120.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r82.0<1;0>:f r120.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r82.0<1;0>:f r120.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r82.0<1;0>:f r120.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r83.0<1;0>:f r121.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r83.0<1;0>:f r121.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r83.0<1;0>:f r121.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r83.0<1;0>:f r121.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r83.0<1;0>:f r121.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r83.0<1;0>:f r121.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r83.0<1;0>:f r121.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r83.0<1;0>:f r121.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r84.0<1;0>:f r122.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r84.0<1;0>:f r122.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r84.0<1;0>:f r122.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r84.0<1;0>:f r122.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r84.0<1;0>:f r122.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r84.0<1;0>:f r122.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r84.0<1;0>:f r122.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r84.0<1;0>:f r122.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r85.0<1;0>:f r123.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r85.0<1;0>:f r123.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r85.0<1;0>:f r123.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r85.0<1;0>:f r123.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r85.0<1;0>:f r123.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r85.0<1;0>:f r123.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r85.0<1;0>:f r123.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r85.0<1;0>:f r123.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r86.0<1;0>:f r124.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r86.0<1;0>:f r124.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r86.0<1;0>:f r124.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r86.0<1;0>:f r124.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r86.0<1;0>:f r124.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r86.0<1;0>:f r124.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r86.0<1;0>:f r124.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r86.0<1;0>:f r124.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r125.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r87.0<1;0>:f r125.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r87.0<1;0>:f r125.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r87.0<1;0>:f r125.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r87.0<1;0>:f r125.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r87.0<1;0>:f r125.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r87.0<1;0>:f r125.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r87.0<1;0>:f r125.7<0>:f {Compacted}
        mad (8|M0) r168.0<1>:f r168.0<1;0>:f acc0.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r169.0<1>:f r169.0<1;0>:f acc1.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r170.0<1>:f r170.0<1;0>:f acc2.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r171.0<1>:f r171.0<1;0>:f acc3.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r172.0<1>:f r172.0<1;0>:f acc4.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r173.0<1>:f r173.0<1;0>:f acc5.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r174.0<1>:f r174.0<1;0>:f acc6.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r175.0<1>:f r175.0<1;0>:f acc7.0<1;0>:f r30.0<1>:f {Compacted}
        sync.nop null {$2.dst}
(W&f1.1) jmpi Lpast_a2
        mul (8|M0) acc0.0<1>:f r80.0<1;1,0>:f r62.0<0;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r80.0<1;1,0>:f r62.1<0;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r80.0<1;1,0>:f r62.2<0;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r80.0<1;1,0>:f r62.3<0;1,0>:f {Compacted}
        mul (8|M0) acc4.0<1>:f r80.0<1;1,0>:f r62.4<0;1,0>:f {Compacted}
        mul (8|M0) acc5.0<1>:f r80.0<1;1,0>:f r62.5<0;1,0>:f {Compacted}
        mul (8|M0) acc6.0<1>:f r80.0<1;1,0>:f r62.6<0;1,0>:f {Compacted}
        mul (8|M0) acc7.0<1>:f r80.0<1;1,0>:f r62.7<0;1,0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r81.0<1;0>:f r63.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r81.0<1;0>:f r63.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r81.0<1;0>:f r63.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r81.0<1;0>:f r63.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r81.0<1;0>:f r63.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r81.0<1;0>:f r63.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r81.0<1;0>:f r63.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r81.0<1;0>:f r63.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r82.0<1;0>:f r64.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r82.0<1;0>:f r64.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r82.0<1;0>:f r64.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r82.0<1;0>:f r64.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r82.0<1;0>:f r64.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r82.0<1;0>:f r64.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r82.0<1;0>:f r64.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r82.0<1;0>:f r64.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r83.0<1;0>:f r65.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r83.0<1;0>:f r65.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r83.0<1;0>:f r65.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r83.0<1;0>:f r65.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r83.0<1;0>:f r65.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r83.0<1;0>:f r65.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r83.0<1;0>:f r65.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r83.0<1;0>:f r65.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r84.0<1;0>:f r66.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r84.0<1;0>:f r66.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r84.0<1;0>:f r66.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r84.0<1;0>:f r66.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r84.0<1;0>:f r66.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r84.0<1;0>:f r66.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r84.0<1;0>:f r66.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r84.0<1;0>:f r66.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r85.0<1;0>:f r67.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r85.0<1;0>:f r67.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r85.0<1;0>:f r67.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r85.0<1;0>:f r67.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r85.0<1;0>:f r67.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r85.0<1;0>:f r67.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r85.0<1;0>:f r67.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r85.0<1;0>:f r67.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r86.0<1;0>:f r68.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r86.0<1;0>:f r68.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r86.0<1;0>:f r68.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r86.0<1;0>:f r68.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r86.0<1;0>:f r68.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r86.0<1;0>:f r68.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r86.0<1;0>:f r68.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r86.0<1;0>:f r68.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r69.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r87.0<1;0>:f r69.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r87.0<1;0>:f r69.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r87.0<1;0>:f r69.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r87.0<1;0>:f r69.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r87.0<1;0>:f r69.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r87.0<1;0>:f r69.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r87.0<1;0>:f r69.7<0>:f {Compacted}
        mad (8|M0) r176.0<1>:f r176.0<1;0>:f acc0.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r177.0<1>:f r177.0<1;0>:f acc1.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r178.0<1>:f r178.0<1;0>:f acc2.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r179.0<1>:f r179.0<1;0>:f acc3.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r180.0<1>:f r180.0<1;0>:f acc4.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r181.0<1>:f r181.0<1;0>:f acc5.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r182.0<1>:f r182.0<1;0>:f acc6.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r183.0<1>:f r183.0<1;0>:f acc7.0<1;0>:f r30.0<1>:f {Compacted}
        sync.nop null {$3.dst}
        mul (8|M0) acc0.0<1>:f r80.0<1;1,0>:f r70.0<0;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r80.0<1;1,0>:f r70.1<0;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r80.0<1;1,0>:f r70.2<0;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r80.0<1;1,0>:f r70.3<0;1,0>:f {Compacted}
        mul (8|M0) acc4.0<1>:f r80.0<1;1,0>:f r70.4<0;1,0>:f {Compacted}
        mul (8|M0) acc5.0<1>:f r80.0<1;1,0>:f r70.5<0;1,0>:f {Compacted}
        mul (8|M0) acc6.0<1>:f r80.0<1;1,0>:f r70.6<0;1,0>:f {Compacted}
        mul (8|M0) acc7.0<1>:f r80.0<1;1,0>:f r70.7<0;1,0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r81.0<1;0>:f r71.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r81.0<1;0>:f r71.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r81.0<1;0>:f r71.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r81.0<1;0>:f r71.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r81.0<1;0>:f r71.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r81.0<1;0>:f r71.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r81.0<1;0>:f r71.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r81.0<1;0>:f r71.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r82.0<1;0>:f r72.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r82.0<1;0>:f r72.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r82.0<1;0>:f r72.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r82.0<1;0>:f r72.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r82.0<1;0>:f r72.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r82.0<1;0>:f r72.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r82.0<1;0>:f r72.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r82.0<1;0>:f r72.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r83.0<1;0>:f r73.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r83.0<1;0>:f r73.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r83.0<1;0>:f r73.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r83.0<1;0>:f r73.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r83.0<1;0>:f r73.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r83.0<1;0>:f r73.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r83.0<1;0>:f r73.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r83.0<1;0>:f r73.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r84.0<1;0>:f r74.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r84.0<1;0>:f r74.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r84.0<1;0>:f r74.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r84.0<1;0>:f r74.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r84.0<1;0>:f r74.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r84.0<1;0>:f r74.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r84.0<1;0>:f r74.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r84.0<1;0>:f r74.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r85.0<1;0>:f r75.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r85.0<1;0>:f r75.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r85.0<1;0>:f r75.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r85.0<1;0>:f r75.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r85.0<1;0>:f r75.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r85.0<1;0>:f r75.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r85.0<1;0>:f r75.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r85.0<1;0>:f r75.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r86.0<1;0>:f r76.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r86.0<1;0>:f r76.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r86.0<1;0>:f r76.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r86.0<1;0>:f r76.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r86.0<1;0>:f r76.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r86.0<1;0>:f r76.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r86.0<1;0>:f r76.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r86.0<1;0>:f r76.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r77.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r87.0<1;0>:f r77.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r87.0<1;0>:f r77.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r87.0<1;0>:f r77.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r87.0<1;0>:f r77.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r87.0<1;0>:f r77.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r87.0<1;0>:f r77.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r87.0<1;0>:f r77.7<0>:f {Compacted}
        mad (8|M0) r184.0<1>:f r184.0<1;0>:f acc0.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r185.0<1>:f r185.0<1;0>:f acc1.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r186.0<1>:f r186.0<1;0>:f acc2.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r187.0<1>:f r187.0<1;0>:f acc3.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r188.0<1>:f r188.0<1;0>:f acc4.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r189.0<1>:f r189.0<1;0>:f acc5.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r190.0<1>:f r190.0<1;0>:f acc6.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r191.0<1>:f r191.0<1;0>:f acc7.0<1;0>:f r30.0<1>:f {Compacted}
Lpast_a2:
        sync.nop null {$3.dst}
        sync.nop null {A@1}
        shr (8|M0) r30.0<1>:ud r38.0<1;1,0>:ud r16.3<0;1,0>:ud
        shl (8|M0) r9.0<1>:ud r44.0<1;1,0>:ud 2:w
        shl (8|M0) r10.0<1>:ud r45.0<1;1,0>:ud 2:w
        mov (8|M0) r31.0<4>:ub r30.2<4;1,0>:ub {A@1}
        and (8|M0) r2.0<1>:ud r42.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r3.0<1>:ud r43.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 0x30303030:ud
        and (8|M0) r10.0<1>:ud r10.0<1;1,0>:ud 0x30303030:ud
        mov (8|M0) r30.0<1>:f r31.0<4;1,0>:b {I@5}
        or (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud r9.0<1;1,0>:ud {I@2}
        or (8|M0) r3.0<1>:ud r3.0<1;1,0>:ud r10.0<1;1,0>:ud {I@2}
        add (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud 0x60606060:ud {I@2}
        add (8|M0) r3.0<1>:ud r3.0<1;1,0>:ud 0x60606060:ud {I@2}
        xor (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud 0x80808080:ud {I@2}
        xor (8|M0) r3.0<1>:ud r3.0<1;1,0>:ud 0x80808080:ud {I@2}
        mul (8|M0) r30.0<1>:f r37.0<1;1,0>:f r30.0<1;1,0>:f {F@1}
        mov (8|M0) r81.0<4>:ub r2.1<4;1,0>:ub {I@2}
        mov (8|M0) r85.0<4>:ub r3.1<4;1,0>:ub {I@2}
        mov (8|M0) r82.0<4>:ub r2.2<4;1,0>:ub
        mov (8|M0) r86.0<4>:ub r3.2<4;1,0>:ub
        mov (8|M0) r83.0<4>:ub r2.3<4;1,0>:ub
        mov (8|M0) r87.0<4>:ub r3.3<4;1,0>:ub
        mov (8|M0) r80.0<1>:f r2.0<4;1,0>:b
        mov (8|M0) r84.0<1>:f r3.0<4;1,0>:b
        mov (8|M0) r81.0<1>:f r81.0<4;1,0>:b {I@6}
        mov (8|M0) r85.0<1>:f r85.0<4;1,0>:b {I@5}
        mov (8|M0) r82.0<1>:f r82.0<4;1,0>:b {I@4}
        mov (8|M0) r86.0<1>:f r86.0<4;1,0>:b {I@3}
        mov (8|M0) r83.0<1>:f r83.0<4;1,0>:b {I@2}
        mov (8|M0) r87.0<1>:f r87.0<4;1,0>:b {I@1}
(W)     add (1|M0) r2.0<1>:d r32.0<0;1,0>:d r16.1<0;1,0>:d {F@7}
(W)     add (1|M0) r3.0<1>:d r33.0<0;1,0>:d r16.1<0;1,0>:d
(W)     add (1|M0) r9.0<1>:d r34.0<0;1,0>:d r16.1<0;1,0>:d
(W)     add (1|M0) r10.0<1>:d r35.0<0;1,0>:d r16.1<0;1,0>:d
(W)     add (1|M0) r16.1<1>:d r16.1<0;1,0>:d 1024:w
(W)     send.ugm (1|M0) r46 r2 null:0 a0.0 0x2280F500 {ExBSO,A@1,$0}
(W)     send.ugm (1|M0) r54 r3 null:0 a0.0 0x2280F500 {ExBSO,A@1,$1}
(W&f1.1) jmpi Lpast_b22
        mul (8|M0) acc0.0<1>:f r80.0<1;1,0>:f r62.0<0;1,0>:f {F@1,Compacted}
        mul (8|M0) acc1.0<1>:f r80.0<1;1,0>:f r62.1<0;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r80.0<1;1,0>:f r62.2<0;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r80.0<1;1,0>:f r62.3<0;1,0>:f {Compacted}
        mul (8|M0) acc4.0<1>:f r80.0<1;1,0>:f r62.4<0;1,0>:f {Compacted}
        mul (8|M0) acc5.0<1>:f r80.0<1;1,0>:f r62.5<0;1,0>:f {Compacted}
        mul (8|M0) acc6.0<1>:f r80.0<1;1,0>:f r62.6<0;1,0>:f {Compacted}
        mul (8|M0) acc7.0<1>:f r80.0<1;1,0>:f r62.7<0;1,0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r81.0<1;0>:f r63.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r81.0<1;0>:f r63.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r81.0<1;0>:f r63.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r81.0<1;0>:f r63.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r81.0<1;0>:f r63.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r81.0<1;0>:f r63.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r81.0<1;0>:f r63.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r81.0<1;0>:f r63.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r82.0<1;0>:f r64.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r82.0<1;0>:f r64.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r82.0<1;0>:f r64.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r82.0<1;0>:f r64.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r82.0<1;0>:f r64.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r82.0<1;0>:f r64.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r82.0<1;0>:f r64.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r82.0<1;0>:f r64.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r83.0<1;0>:f r65.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r83.0<1;0>:f r65.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r83.0<1;0>:f r65.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r83.0<1;0>:f r65.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r83.0<1;0>:f r65.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r83.0<1;0>:f r65.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r83.0<1;0>:f r65.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r83.0<1;0>:f r65.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r84.0<1;0>:f r66.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r84.0<1;0>:f r66.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r84.0<1;0>:f r66.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r84.0<1;0>:f r66.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r84.0<1;0>:f r66.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r84.0<1;0>:f r66.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r84.0<1;0>:f r66.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r84.0<1;0>:f r66.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r85.0<1;0>:f r67.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r85.0<1;0>:f r67.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r85.0<1;0>:f r67.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r85.0<1;0>:f r67.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r85.0<1;0>:f r67.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r85.0<1;0>:f r67.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r85.0<1;0>:f r67.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r85.0<1;0>:f r67.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r86.0<1;0>:f r68.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r86.0<1;0>:f r68.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r86.0<1;0>:f r68.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r86.0<1;0>:f r68.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r86.0<1;0>:f r68.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r86.0<1;0>:f r68.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r86.0<1;0>:f r68.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r86.0<1;0>:f r68.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r69.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r87.0<1;0>:f r69.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r87.0<1;0>:f r69.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r87.0<1;0>:f r69.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r87.0<1;0>:f r69.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r87.0<1;0>:f r69.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r87.0<1;0>:f r69.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r87.0<1;0>:f r69.7<0>:f {Compacted}
        mad (8|M0) r144.0<1>:f r144.0<1;0>:f acc0.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r145.0<1>:f r145.0<1;0>:f acc1.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r146.0<1>:f r146.0<1;0>:f acc2.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r147.0<1>:f r147.0<1;0>:f acc3.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r148.0<1>:f r148.0<1;0>:f acc4.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r149.0<1>:f r149.0<1;0>:f acc5.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r150.0<1>:f r150.0<1;0>:f acc6.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r151.0<1>:f r151.0<1;0>:f acc7.0<1;0>:f r30.0<1>:f {Compacted}
Lpast_b22:
(W)     send.ugm (1|M0) r62 r9 null:0 a0.0 0x2280F500 {ExBSO,A@1,$2}
(W&f1.1) jmpi Lpast_b23
        mul (8|M0) acc0.0<1>:f r80.0<1;1,0>:f r70.0<0;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r80.0<1;1,0>:f r70.1<0;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r80.0<1;1,0>:f r70.2<0;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r80.0<1;1,0>:f r70.3<0;1,0>:f {Compacted}
        mul (8|M0) acc4.0<1>:f r80.0<1;1,0>:f r70.4<0;1,0>:f {Compacted}
        mul (8|M0) acc5.0<1>:f r80.0<1;1,0>:f r70.5<0;1,0>:f {Compacted}
        mul (8|M0) acc6.0<1>:f r80.0<1;1,0>:f r70.6<0;1,0>:f {Compacted}
        mul (8|M0) acc7.0<1>:f r80.0<1;1,0>:f r70.7<0;1,0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r81.0<1;0>:f r71.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r81.0<1;0>:f r71.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r81.0<1;0>:f r71.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r81.0<1;0>:f r71.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r81.0<1;0>:f r71.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r81.0<1;0>:f r71.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r81.0<1;0>:f r71.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r81.0<1;0>:f r71.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r82.0<1;0>:f r72.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r82.0<1;0>:f r72.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r82.0<1;0>:f r72.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r82.0<1;0>:f r72.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r82.0<1;0>:f r72.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r82.0<1;0>:f r72.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r82.0<1;0>:f r72.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r82.0<1;0>:f r72.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r83.0<1;0>:f r73.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r83.0<1;0>:f r73.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r83.0<1;0>:f r73.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r83.0<1;0>:f r73.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r83.0<1;0>:f r73.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r83.0<1;0>:f r73.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r83.0<1;0>:f r73.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r83.0<1;0>:f r73.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r84.0<1;0>:f r74.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r84.0<1;0>:f r74.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r84.0<1;0>:f r74.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r84.0<1;0>:f r74.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r84.0<1;0>:f r74.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r84.0<1;0>:f r74.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r84.0<1;0>:f r74.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r84.0<1;0>:f r74.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r85.0<1;0>:f r75.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r85.0<1;0>:f r75.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r85.0<1;0>:f r75.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r85.0<1;0>:f r75.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r85.0<1;0>:f r75.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r85.0<1;0>:f r75.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r85.0<1;0>:f r75.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r85.0<1;0>:f r75.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r86.0<1;0>:f r76.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r86.0<1;0>:f r76.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r86.0<1;0>:f r76.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r86.0<1;0>:f r76.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r86.0<1;0>:f r76.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r86.0<1;0>:f r76.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r86.0<1;0>:f r76.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r86.0<1;0>:f r76.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r77.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r87.0<1;0>:f r77.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r87.0<1;0>:f r77.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r87.0<1;0>:f r77.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r87.0<1;0>:f r77.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r87.0<1;0>:f r77.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r87.0<1;0>:f r77.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r87.0<1;0>:f r77.7<0>:f {Compacted}
        mad (8|M0) r152.0<1>:f r152.0<1;0>:f acc0.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r153.0<1>:f r153.0<1;0>:f acc1.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r154.0<1>:f r154.0<1;0>:f acc2.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r155.0<1>:f r155.0<1;0>:f acc3.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r156.0<1>:f r156.0<1;0>:f acc4.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r157.0<1>:f r157.0<1;0>:f acc5.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r158.0<1>:f r158.0<1;0>:f acc6.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r159.0<1>:f r159.0<1;0>:f acc7.0<1;0>:f r30.0<1>:f {Compacted}
Lpast_b23:
(W)     send.ugm (1|M0) r70 r10 null:0 a0.0 0x2280F500 {ExBSO,A@1,$3}
        mul (8|M0) acc0.0<1>:f r80.0<1;1,0>:f r110.0<0;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r80.0<1;1,0>:f r110.1<0;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r80.0<1;1,0>:f r110.2<0;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r80.0<1;1,0>:f r110.3<0;1,0>:f {Compacted}
        mul (8|M0) acc4.0<1>:f r80.0<1;1,0>:f r110.4<0;1,0>:f {Compacted}
        mul (8|M0) acc5.0<1>:f r80.0<1;1,0>:f r110.5<0;1,0>:f {Compacted}
        mul (8|M0) acc6.0<1>:f r80.0<1;1,0>:f r110.6<0;1,0>:f {Compacted}
        mul (8|M0) acc7.0<1>:f r80.0<1;1,0>:f r110.7<0;1,0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r81.0<1;0>:f r111.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r81.0<1;0>:f r111.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r81.0<1;0>:f r111.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r81.0<1;0>:f r111.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r81.0<1;0>:f r111.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r81.0<1;0>:f r111.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r81.0<1;0>:f r111.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r81.0<1;0>:f r111.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r82.0<1;0>:f r112.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r82.0<1;0>:f r112.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r82.0<1;0>:f r112.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r82.0<1;0>:f r112.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r82.0<1;0>:f r112.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r82.0<1;0>:f r112.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r82.0<1;0>:f r112.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r82.0<1;0>:f r112.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r83.0<1;0>:f r113.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r83.0<1;0>:f r113.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r83.0<1;0>:f r113.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r83.0<1;0>:f r113.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r83.0<1;0>:f r113.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r83.0<1;0>:f r113.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r83.0<1;0>:f r113.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r83.0<1;0>:f r113.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r84.0<1;0>:f r114.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r84.0<1;0>:f r114.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r84.0<1;0>:f r114.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r84.0<1;0>:f r114.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r84.0<1;0>:f r114.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r84.0<1;0>:f r114.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r84.0<1;0>:f r114.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r84.0<1;0>:f r114.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r85.0<1;0>:f r115.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r85.0<1;0>:f r115.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r85.0<1;0>:f r115.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r85.0<1;0>:f r115.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r85.0<1;0>:f r115.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r85.0<1;0>:f r115.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r85.0<1;0>:f r115.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r85.0<1;0>:f r115.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r86.0<1;0>:f r116.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r86.0<1;0>:f r116.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r86.0<1;0>:f r116.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r86.0<1;0>:f r116.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r86.0<1;0>:f r116.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r86.0<1;0>:f r116.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r86.0<1;0>:f r116.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r86.0<1;0>:f r116.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r117.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r87.0<1;0>:f r117.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r87.0<1;0>:f r117.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r87.0<1;0>:f r117.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r87.0<1;0>:f r117.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r87.0<1;0>:f r117.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r87.0<1;0>:f r117.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r87.0<1;0>:f r117.7<0>:f {Compacted}
        mad (8|M0) r128.0<1>:f r128.0<1;0>:f acc0.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r129.0<1>:f r129.0<1;0>:f acc1.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r130.0<1>:f r130.0<1;0>:f acc2.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r131.0<1>:f r131.0<1;0>:f acc3.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r132.0<1>:f r132.0<1;0>:f acc4.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r133.0<1>:f r133.0<1;0>:f acc5.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r134.0<1>:f r134.0<1;0>:f acc6.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r135.0<1>:f r135.0<1;0>:f acc7.0<1;0>:f r30.0<1>:f {Compacted}
        mul (8|M0) acc0.0<1>:f r80.0<1;1,0>:f r118.0<0;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r80.0<1;1,0>:f r118.1<0;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r80.0<1;1,0>:f r118.2<0;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r80.0<1;1,0>:f r118.3<0;1,0>:f {Compacted}
        mul (8|M0) acc4.0<1>:f r80.0<1;1,0>:f r118.4<0;1,0>:f {Compacted}
        mul (8|M0) acc5.0<1>:f r80.0<1;1,0>:f r118.5<0;1,0>:f {Compacted}
        mul (8|M0) acc6.0<1>:f r80.0<1;1,0>:f r118.6<0;1,0>:f {Compacted}
        mul (8|M0) acc7.0<1>:f r80.0<1;1,0>:f r118.7<0;1,0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r81.0<1;0>:f r119.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r81.0<1;0>:f r119.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r81.0<1;0>:f r119.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r81.0<1;0>:f r119.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r81.0<1;0>:f r119.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r81.0<1;0>:f r119.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r81.0<1;0>:f r119.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r81.0<1;0>:f r119.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r82.0<1;0>:f r120.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r82.0<1;0>:f r120.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r82.0<1;0>:f r120.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r82.0<1;0>:f r120.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r82.0<1;0>:f r120.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r82.0<1;0>:f r120.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r82.0<1;0>:f r120.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r82.0<1;0>:f r120.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r83.0<1;0>:f r121.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r83.0<1;0>:f r121.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r83.0<1;0>:f r121.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r83.0<1;0>:f r121.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r83.0<1;0>:f r121.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r83.0<1;0>:f r121.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r83.0<1;0>:f r121.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r83.0<1;0>:f r121.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r84.0<1;0>:f r122.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r84.0<1;0>:f r122.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r84.0<1;0>:f r122.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r84.0<1;0>:f r122.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r84.0<1;0>:f r122.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r84.0<1;0>:f r122.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r84.0<1;0>:f r122.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r84.0<1;0>:f r122.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r85.0<1;0>:f r123.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r85.0<1;0>:f r123.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r85.0<1;0>:f r123.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r85.0<1;0>:f r123.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r85.0<1;0>:f r123.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r85.0<1;0>:f r123.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r85.0<1;0>:f r123.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r85.0<1;0>:f r123.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r86.0<1;0>:f r124.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r86.0<1;0>:f r124.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r86.0<1;0>:f r124.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r86.0<1;0>:f r124.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r86.0<1;0>:f r124.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r86.0<1;0>:f r124.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r86.0<1;0>:f r124.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r86.0<1;0>:f r124.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r125.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r87.0<1;0>:f r125.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r87.0<1;0>:f r125.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r87.0<1;0>:f r125.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r87.0<1;0>:f r125.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r87.0<1;0>:f r125.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r87.0<1;0>:f r125.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r87.0<1;0>:f r125.7<0>:f {Compacted}
        mad (8|M0) r136.0<1>:f r136.0<1;0>:f acc0.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r137.0<1>:f r137.0<1;0>:f acc1.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r138.0<1>:f r138.0<1;0>:f acc2.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r139.0<1>:f r139.0<1;0>:f acc3.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r140.0<1>:f r140.0<1;0>:f acc4.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r141.0<1>:f r141.0<1;0>:f acc5.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r142.0<1>:f r142.0<1;0>:f acc6.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r143.0<1>:f r143.0<1;0>:f acc7.0<1;0>:f r30.0<1>:f {Compacted}
// Quarter 2
        sync.nop null {$0.src}
        sync.nop null {$1.src}
        sync.nop null {$2.src}
        sync.nop null {$3.src}
        sync.nop null {A@1}
        shr (8|M0) r30.0<1>:ud r12.0<1;1,0>:ud r16.3<0;1,0>:ud
        shr (8|M0) r2.0<1>:ud r14.0<1;1,0>:ud 4:w
        shr (8|M0) r3.0<1>:ud r15.0<1;1,0>:ud 4:w
        and (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud 0x0F0F0F0F:ud {A@1}
        and (8|M0) r3.0<1>:ud r3.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r9.0<1>:ud r19.0<1;1,0>:ud 0x30303030:ud
        and (8|M0) r10.0<1>:ud r20.0<1;1,0>:ud 0x30303030:ud
        mov (8|M0) r30.0<1>:f r30.0<4;1,0>:b
        or (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud r9.0<1;1,0>:ud {I@2}
        or (8|M0) r3.0<1>:ud r3.0<1;1,0>:ud r10.0<1;1,0>:ud {I@2}
        add (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud 0x60606060:ud {I@2}
        add (8|M0) r3.0<1>:ud r3.0<1;1,0>:ud 0x60606060:ud {I@2}
        xor (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud 0x80808080:ud {I@2}
        xor (8|M0) r3.0<1>:ud r3.0<1;1,0>:ud 0x80808080:ud {I@2}
        mul (8|M0) r30.0<1>:f r21.0<1;1,0>:f r30.0<1;1,0>:f {F@1}
        mov (8|M0) r81.0<4>:ub r2.1<4;1,0>:ub {I@2}
        mov (8|M0) r85.0<4>:ub r3.1<4;1,0>:ub {I@2}
        mov (8|M0) r82.0<4>:ub r2.2<4;1,0>:ub
        mov (8|M0) r86.0<4>:ub r3.2<4;1,0>:ub
        mov (8|M0) r83.0<4>:ub r2.3<4;1,0>:ub
        mov (8|M0) r87.0<4>:ub r3.3<4;1,0>:ub
        mov (8|M0) r80.0<1>:f r2.0<4;1,0>:b
        mov (8|M0) r84.0<1>:f r3.0<4;1,0>:b
        mov (8|M0) r81.0<1>:f r81.0<4;1,0>:b {I@6}
        mov (8|M0) r85.0<1>:f r85.0<4;1,0>:b {I@5}
        mov (8|M0) r82.0<1>:f r82.0<4;1,0>:b {I@4}
        mov (8|M0) r86.0<1>:f r86.0<4;1,0>:b {I@3}
        mov (8|M0) r83.0<1>:f r83.0<4;1,0>:b {A@1}
        mov (8|M0) r87.0<1>:f r87.0<4;1,0>:b {I@1}
        sync.nop null {$0.dst}
        mul (8|M0) acc0.0<1>:f r80.0<1;1,0>:f r46.0<0;1,0>:f {F@1,Compacted}
        mul (8|M0) acc1.0<1>:f r80.0<1;1,0>:f r46.1<0;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r80.0<1;1,0>:f r46.2<0;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r80.0<1;1,0>:f r46.3<0;1,0>:f {Compacted}
        mul (8|M0) acc4.0<1>:f r80.0<1;1,0>:f r46.4<0;1,0>:f {Compacted}
        mul (8|M0) acc5.0<1>:f r80.0<1;1,0>:f r46.5<0;1,0>:f {Compacted}
        mul (8|M0) acc6.0<1>:f r80.0<1;1,0>:f r46.6<0;1,0>:f {Compacted}
        mul (8|M0) acc7.0<1>:f r80.0<1;1,0>:f r46.7<0;1,0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r81.0<1;0>:f r47.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r81.0<1;0>:f r47.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r81.0<1;0>:f r47.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r81.0<1;0>:f r47.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r81.0<1;0>:f r47.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r81.0<1;0>:f r47.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r81.0<1;0>:f r47.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r81.0<1;0>:f r47.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r82.0<1;0>:f r48.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r82.0<1;0>:f r48.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r82.0<1;0>:f r48.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r82.0<1;0>:f r48.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r82.0<1;0>:f r48.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r82.0<1;0>:f r48.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r82.0<1;0>:f r48.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r82.0<1;0>:f r48.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r83.0<1;0>:f r49.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r83.0<1;0>:f r49.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r83.0<1;0>:f r49.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r83.0<1;0>:f r49.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r83.0<1;0>:f r49.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r83.0<1;0>:f r49.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r83.0<1;0>:f r49.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r83.0<1;0>:f r49.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r84.0<1;0>:f r50.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r84.0<1;0>:f r50.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r84.0<1;0>:f r50.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r84.0<1;0>:f r50.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r84.0<1;0>:f r50.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r84.0<1;0>:f r50.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r84.0<1;0>:f r50.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r84.0<1;0>:f r50.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r85.0<1;0>:f r51.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r85.0<1;0>:f r51.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r85.0<1;0>:f r51.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r85.0<1;0>:f r51.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r85.0<1;0>:f r51.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r85.0<1;0>:f r51.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r85.0<1;0>:f r51.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r85.0<1;0>:f r51.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r86.0<1;0>:f r52.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r86.0<1;0>:f r52.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r86.0<1;0>:f r52.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r86.0<1;0>:f r52.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r86.0<1;0>:f r52.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r86.0<1;0>:f r52.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r86.0<1;0>:f r52.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r86.0<1;0>:f r52.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r53.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r87.0<1;0>:f r53.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r87.0<1;0>:f r53.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r87.0<1;0>:f r53.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r87.0<1;0>:f r53.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r87.0<1;0>:f r53.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r87.0<1;0>:f r53.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r87.0<1;0>:f r53.7<0>:f {Compacted}
        mad (8|M0) r160.0<1>:f r160.0<1;0>:f acc0.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r161.0<1>:f r161.0<1;0>:f acc1.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r162.0<1>:f r162.0<1;0>:f acc2.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r163.0<1>:f r163.0<1;0>:f acc3.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r164.0<1>:f r164.0<1;0>:f acc4.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r165.0<1>:f r165.0<1;0>:f acc5.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r166.0<1>:f r166.0<1;0>:f acc6.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r167.0<1>:f r167.0<1;0>:f acc7.0<1;0>:f r30.0<1>:f {Compacted}
        sync.nop null {$1.dst}
        mul (8|M0) acc0.0<1>:f r80.0<1;1,0>:f r54.0<0;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r80.0<1;1,0>:f r54.1<0;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r80.0<1;1,0>:f r54.2<0;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r80.0<1;1,0>:f r54.3<0;1,0>:f {Compacted}
        mul (8|M0) acc4.0<1>:f r80.0<1;1,0>:f r54.4<0;1,0>:f {Compacted}
        mul (8|M0) acc5.0<1>:f r80.0<1;1,0>:f r54.5<0;1,0>:f {Compacted}
        mul (8|M0) acc6.0<1>:f r80.0<1;1,0>:f r54.6<0;1,0>:f {Compacted}
        mul (8|M0) acc7.0<1>:f r80.0<1;1,0>:f r54.7<0;1,0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r81.0<1;0>:f r55.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r81.0<1;0>:f r55.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r81.0<1;0>:f r55.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r81.0<1;0>:f r55.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r81.0<1;0>:f r55.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r81.0<1;0>:f r55.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r81.0<1;0>:f r55.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r81.0<1;0>:f r55.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r82.0<1;0>:f r56.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r82.0<1;0>:f r56.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r82.0<1;0>:f r56.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r82.0<1;0>:f r56.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r82.0<1;0>:f r56.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r82.0<1;0>:f r56.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r82.0<1;0>:f r56.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r82.0<1;0>:f r56.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r83.0<1;0>:f r57.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r83.0<1;0>:f r57.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r83.0<1;0>:f r57.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r83.0<1;0>:f r57.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r83.0<1;0>:f r57.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r83.0<1;0>:f r57.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r83.0<1;0>:f r57.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r83.0<1;0>:f r57.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r84.0<1;0>:f r58.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r84.0<1;0>:f r58.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r84.0<1;0>:f r58.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r84.0<1;0>:f r58.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r84.0<1;0>:f r58.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r84.0<1;0>:f r58.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r84.0<1;0>:f r58.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r84.0<1;0>:f r58.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r85.0<1;0>:f r59.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r85.0<1;0>:f r59.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r85.0<1;0>:f r59.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r85.0<1;0>:f r59.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r85.0<1;0>:f r59.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r85.0<1;0>:f r59.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r85.0<1;0>:f r59.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r85.0<1;0>:f r59.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r86.0<1;0>:f r60.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r86.0<1;0>:f r60.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r86.0<1;0>:f r60.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r86.0<1;0>:f r60.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r86.0<1;0>:f r60.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r86.0<1;0>:f r60.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r86.0<1;0>:f r60.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r86.0<1;0>:f r60.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r61.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r87.0<1;0>:f r61.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r87.0<1;0>:f r61.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r87.0<1;0>:f r61.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r87.0<1;0>:f r61.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r87.0<1;0>:f r61.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r87.0<1;0>:f r61.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r87.0<1;0>:f r61.7<0>:f {Compacted}
        mad (8|M0) r168.0<1>:f r168.0<1;0>:f acc0.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r169.0<1>:f r169.0<1;0>:f acc1.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r170.0<1>:f r170.0<1;0>:f acc2.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r171.0<1>:f r171.0<1;0>:f acc3.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r172.0<1>:f r172.0<1;0>:f acc4.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r173.0<1>:f r173.0<1;0>:f acc5.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r174.0<1>:f r174.0<1;0>:f acc6.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r175.0<1>:f r175.0<1;0>:f acc7.0<1;0>:f r30.0<1>:f {Compacted}
        sync.nop null {$2.dst}
(W&f1.1) jmpi Lpast_a3
        mul (8|M0) acc0.0<1>:f r80.0<1;1,0>:f r62.0<0;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r80.0<1;1,0>:f r62.1<0;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r80.0<1;1,0>:f r62.2<0;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r80.0<1;1,0>:f r62.3<0;1,0>:f {Compacted}
        mul (8|M0) acc4.0<1>:f r80.0<1;1,0>:f r62.4<0;1,0>:f {Compacted}
        mul (8|M0) acc5.0<1>:f r80.0<1;1,0>:f r62.5<0;1,0>:f {Compacted}
        mul (8|M0) acc6.0<1>:f r80.0<1;1,0>:f r62.6<0;1,0>:f {Compacted}
        mul (8|M0) acc7.0<1>:f r80.0<1;1,0>:f r62.7<0;1,0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r81.0<1;0>:f r63.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r81.0<1;0>:f r63.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r81.0<1;0>:f r63.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r81.0<1;0>:f r63.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r81.0<1;0>:f r63.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r81.0<1;0>:f r63.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r81.0<1;0>:f r63.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r81.0<1;0>:f r63.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r82.0<1;0>:f r64.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r82.0<1;0>:f r64.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r82.0<1;0>:f r64.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r82.0<1;0>:f r64.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r82.0<1;0>:f r64.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r82.0<1;0>:f r64.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r82.0<1;0>:f r64.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r82.0<1;0>:f r64.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r83.0<1;0>:f r65.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r83.0<1;0>:f r65.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r83.0<1;0>:f r65.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r83.0<1;0>:f r65.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r83.0<1;0>:f r65.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r83.0<1;0>:f r65.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r83.0<1;0>:f r65.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r83.0<1;0>:f r65.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r84.0<1;0>:f r66.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r84.0<1;0>:f r66.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r84.0<1;0>:f r66.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r84.0<1;0>:f r66.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r84.0<1;0>:f r66.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r84.0<1;0>:f r66.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r84.0<1;0>:f r66.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r84.0<1;0>:f r66.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r85.0<1;0>:f r67.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r85.0<1;0>:f r67.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r85.0<1;0>:f r67.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r85.0<1;0>:f r67.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r85.0<1;0>:f r67.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r85.0<1;0>:f r67.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r85.0<1;0>:f r67.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r85.0<1;0>:f r67.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r86.0<1;0>:f r68.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r86.0<1;0>:f r68.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r86.0<1;0>:f r68.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r86.0<1;0>:f r68.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r86.0<1;0>:f r68.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r86.0<1;0>:f r68.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r86.0<1;0>:f r68.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r86.0<1;0>:f r68.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r69.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r87.0<1;0>:f r69.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r87.0<1;0>:f r69.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r87.0<1;0>:f r69.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r87.0<1;0>:f r69.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r87.0<1;0>:f r69.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r87.0<1;0>:f r69.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r87.0<1;0>:f r69.7<0>:f {Compacted}
        mad (8|M0) r176.0<1>:f r176.0<1;0>:f acc0.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r177.0<1>:f r177.0<1;0>:f acc1.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r178.0<1>:f r178.0<1;0>:f acc2.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r179.0<1>:f r179.0<1;0>:f acc3.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r180.0<1>:f r180.0<1;0>:f acc4.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r181.0<1>:f r181.0<1;0>:f acc5.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r182.0<1>:f r182.0<1;0>:f acc6.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r183.0<1>:f r183.0<1;0>:f acc7.0<1;0>:f r30.0<1>:f {Compacted}
        sync.nop null {$3.dst}
        mul (8|M0) acc0.0<1>:f r80.0<1;1,0>:f r70.0<0;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r80.0<1;1,0>:f r70.1<0;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r80.0<1;1,0>:f r70.2<0;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r80.0<1;1,0>:f r70.3<0;1,0>:f {Compacted}
        mul (8|M0) acc4.0<1>:f r80.0<1;1,0>:f r70.4<0;1,0>:f {Compacted}
        mul (8|M0) acc5.0<1>:f r80.0<1;1,0>:f r70.5<0;1,0>:f {Compacted}
        mul (8|M0) acc6.0<1>:f r80.0<1;1,0>:f r70.6<0;1,0>:f {Compacted}
        mul (8|M0) acc7.0<1>:f r80.0<1;1,0>:f r70.7<0;1,0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r81.0<1;0>:f r71.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r81.0<1;0>:f r71.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r81.0<1;0>:f r71.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r81.0<1;0>:f r71.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r81.0<1;0>:f r71.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r81.0<1;0>:f r71.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r81.0<1;0>:f r71.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r81.0<1;0>:f r71.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r82.0<1;0>:f r72.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r82.0<1;0>:f r72.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r82.0<1;0>:f r72.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r82.0<1;0>:f r72.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r82.0<1;0>:f r72.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r82.0<1;0>:f r72.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r82.0<1;0>:f r72.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r82.0<1;0>:f r72.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r83.0<1;0>:f r73.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r83.0<1;0>:f r73.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r83.0<1;0>:f r73.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r83.0<1;0>:f r73.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r83.0<1;0>:f r73.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r83.0<1;0>:f r73.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r83.0<1;0>:f r73.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r83.0<1;0>:f r73.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r84.0<1;0>:f r74.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r84.0<1;0>:f r74.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r84.0<1;0>:f r74.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r84.0<1;0>:f r74.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r84.0<1;0>:f r74.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r84.0<1;0>:f r74.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r84.0<1;0>:f r74.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r84.0<1;0>:f r74.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r85.0<1;0>:f r75.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r85.0<1;0>:f r75.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r85.0<1;0>:f r75.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r85.0<1;0>:f r75.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r85.0<1;0>:f r75.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r85.0<1;0>:f r75.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r85.0<1;0>:f r75.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r85.0<1;0>:f r75.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r86.0<1;0>:f r76.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r86.0<1;0>:f r76.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r86.0<1;0>:f r76.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r86.0<1;0>:f r76.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r86.0<1;0>:f r76.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r86.0<1;0>:f r76.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r86.0<1;0>:f r76.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r86.0<1;0>:f r76.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r77.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r87.0<1;0>:f r77.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r87.0<1;0>:f r77.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r87.0<1;0>:f r77.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r87.0<1;0>:f r77.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r87.0<1;0>:f r77.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r87.0<1;0>:f r77.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r87.0<1;0>:f r77.7<0>:f {Compacted}
        mad (8|M0) r184.0<1>:f r184.0<1;0>:f acc0.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r185.0<1>:f r185.0<1;0>:f acc1.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r186.0<1>:f r186.0<1;0>:f acc2.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r187.0<1>:f r187.0<1;0>:f acc3.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r188.0<1>:f r188.0<1;0>:f acc4.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r189.0<1>:f r189.0<1;0>:f acc5.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r190.0<1>:f r190.0<1;0>:f acc6.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r191.0<1>:f r191.0<1;0>:f acc7.0<1;0>:f r30.0<1>:f {Compacted}
Lpast_a3:
        sync.nop null {$3.dst}
        sync.nop null {A@1}
        shr (8|M0) r30.0<1>:ud r39.0<1;1,0>:ud r16.3<0;1,0>:ud
        shr (8|M0) r2.0<1>:ud r40.0<1;1,0>:ud 4:w
        shr (8|M0) r3.0<1>:ud r41.0<1;1,0>:ud 4:w
        and (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud 0x0F0F0F0F:ud {A@1}
        and (8|M0) r3.0<1>:ud r3.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r9.0<1>:ud r44.0<1;1,0>:ud 0x30303030:ud
        and (8|M0) r10.0<1>:ud r45.0<1;1,0>:ud 0x30303030:ud
        mov (8|M0) r30.0<1>:f r30.0<4;1,0>:b
        or (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud r9.0<1;1,0>:ud {I@2}
        or (8|M0) r3.0<1>:ud r3.0<1;1,0>:ud r10.0<1;1,0>:ud {I@2}
        add (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud 0x60606060:ud {I@2}
        add (8|M0) r3.0<1>:ud r3.0<1;1,0>:ud 0x60606060:ud {I@2}
        xor (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud 0x80808080:ud {I@2}
        xor (8|M0) r3.0<1>:ud r3.0<1;1,0>:ud 0x80808080:ud {I@2}
        mul (8|M0) r30.0<1>:f r37.0<1;1,0>:f r30.0<1;1,0>:f {F@1}
        mov (8|M0) r81.0<4>:ub r2.1<4;1,0>:ub {I@2}
        mov (8|M0) r85.0<4>:ub r3.1<4;1,0>:ub {I@2}
        mov (8|M0) r82.0<4>:ub r2.2<4;1,0>:ub
        mov (8|M0) r86.0<4>:ub r3.2<4;1,0>:ub
        mov (8|M0) r83.0<4>:ub r2.3<4;1,0>:ub
        mov (8|M0) r87.0<4>:ub r3.3<4;1,0>:ub
        mov (8|M0) r80.0<1>:f r2.0<4;1,0>:b
        mov (8|M0) r84.0<1>:f r3.0<4;1,0>:b
        mov (8|M0) r81.0<1>:f r81.0<4;1,0>:b {I@6}
        mov (8|M0) r85.0<1>:f r85.0<4;1,0>:b {I@5}
        mov (8|M0) r82.0<1>:f r82.0<4;1,0>:b {I@4}
        mov (8|M0) r86.0<1>:f r86.0<4;1,0>:b {I@3}
        mov (8|M0) r83.0<1>:f r83.0<4;1,0>:b {I@2}
        mov (8|M0) r87.0<1>:f r87.0<4;1,0>:b {I@1}
(W)     add (1|M0) r2.0<1>:d r32.0<0;1,0>:d r16.1<0;1,0>:d {F@7}
(W)     add (1|M0) r3.0<1>:d r33.0<0;1,0>:d r16.1<0;1,0>:d
(W)     add (1|M0) r9.0<1>:d r34.0<0;1,0>:d r16.1<0;1,0>:d
(W)     add (1|M0) r10.0<1>:d r35.0<0;1,0>:d r16.1<0;1,0>:d
(W)     send.ugm (1|M0) r110 r2 null:0 a0.0 0x2280F500 {ExBSO,A@1,$0}
(W)     send.ugm (1|M0) r118 r3 null:0 a0.0 0x2280F500 {ExBSO,A@1,$1}
(W&f1.1) jmpi Lpast_b32
        mul (8|M0) acc0.0<1>:f r80.0<1;1,0>:f r62.0<0;1,0>:f {F@1,Compacted}
        mul (8|M0) acc1.0<1>:f r80.0<1;1,0>:f r62.1<0;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r80.0<1;1,0>:f r62.2<0;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r80.0<1;1,0>:f r62.3<0;1,0>:f {Compacted}
        mul (8|M0) acc4.0<1>:f r80.0<1;1,0>:f r62.4<0;1,0>:f {Compacted}
        mul (8|M0) acc5.0<1>:f r80.0<1;1,0>:f r62.5<0;1,0>:f {Compacted}
        mul (8|M0) acc6.0<1>:f r80.0<1;1,0>:f r62.6<0;1,0>:f {Compacted}
        mul (8|M0) acc7.0<1>:f r80.0<1;1,0>:f r62.7<0;1,0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r81.0<1;0>:f r63.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r81.0<1;0>:f r63.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r81.0<1;0>:f r63.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r81.0<1;0>:f r63.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r81.0<1;0>:f r63.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r81.0<1;0>:f r63.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r81.0<1;0>:f r63.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r81.0<1;0>:f r63.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r82.0<1;0>:f r64.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r82.0<1;0>:f r64.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r82.0<1;0>:f r64.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r82.0<1;0>:f r64.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r82.0<1;0>:f r64.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r82.0<1;0>:f r64.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r82.0<1;0>:f r64.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r82.0<1;0>:f r64.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r83.0<1;0>:f r65.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r83.0<1;0>:f r65.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r83.0<1;0>:f r65.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r83.0<1;0>:f r65.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r83.0<1;0>:f r65.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r83.0<1;0>:f r65.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r83.0<1;0>:f r65.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r83.0<1;0>:f r65.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r84.0<1;0>:f r66.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r84.0<1;0>:f r66.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r84.0<1;0>:f r66.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r84.0<1;0>:f r66.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r84.0<1;0>:f r66.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r84.0<1;0>:f r66.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r84.0<1;0>:f r66.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r84.0<1;0>:f r66.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r85.0<1;0>:f r67.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r85.0<1;0>:f r67.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r85.0<1;0>:f r67.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r85.0<1;0>:f r67.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r85.0<1;0>:f r67.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r85.0<1;0>:f r67.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r85.0<1;0>:f r67.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r85.0<1;0>:f r67.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r86.0<1;0>:f r68.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r86.0<1;0>:f r68.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r86.0<1;0>:f r68.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r86.0<1;0>:f r68.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r86.0<1;0>:f r68.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r86.0<1;0>:f r68.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r86.0<1;0>:f r68.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r86.0<1;0>:f r68.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r69.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r87.0<1;0>:f r69.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r87.0<1;0>:f r69.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r87.0<1;0>:f r69.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r87.0<1;0>:f r69.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r87.0<1;0>:f r69.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r87.0<1;0>:f r69.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r87.0<1;0>:f r69.7<0>:f {Compacted}
        mad (8|M0) r144.0<1>:f r144.0<1;0>:f acc0.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r145.0<1>:f r145.0<1;0>:f acc1.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r146.0<1>:f r146.0<1;0>:f acc2.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r147.0<1>:f r147.0<1;0>:f acc3.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r148.0<1>:f r148.0<1;0>:f acc4.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r149.0<1>:f r149.0<1;0>:f acc5.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r150.0<1>:f r150.0<1;0>:f acc6.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r151.0<1>:f r151.0<1;0>:f acc7.0<1;0>:f r30.0<1>:f {Compacted}
Lpast_b32:
(W)     send.ugm (1|M0) r62 r9 null:0 a0.0 0x2280F500 {ExBSO,A@1,$2}
(W&f1.1) jmpi Lpast_b33
        mul (8|M0) acc0.0<1>:f r80.0<1;1,0>:f r70.0<0;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r80.0<1;1,0>:f r70.1<0;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r80.0<1;1,0>:f r70.2<0;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r80.0<1;1,0>:f r70.3<0;1,0>:f {Compacted}
        mul (8|M0) acc4.0<1>:f r80.0<1;1,0>:f r70.4<0;1,0>:f {Compacted}
        mul (8|M0) acc5.0<1>:f r80.0<1;1,0>:f r70.5<0;1,0>:f {Compacted}
        mul (8|M0) acc6.0<1>:f r80.0<1;1,0>:f r70.6<0;1,0>:f {Compacted}
        mul (8|M0) acc7.0<1>:f r80.0<1;1,0>:f r70.7<0;1,0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r81.0<1;0>:f r71.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r81.0<1;0>:f r71.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r81.0<1;0>:f r71.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r81.0<1;0>:f r71.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r81.0<1;0>:f r71.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r81.0<1;0>:f r71.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r81.0<1;0>:f r71.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r81.0<1;0>:f r71.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r82.0<1;0>:f r72.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r82.0<1;0>:f r72.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r82.0<1;0>:f r72.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r82.0<1;0>:f r72.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r82.0<1;0>:f r72.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r82.0<1;0>:f r72.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r82.0<1;0>:f r72.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r82.0<1;0>:f r72.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r83.0<1;0>:f r73.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r83.0<1;0>:f r73.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r83.0<1;0>:f r73.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r83.0<1;0>:f r73.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r83.0<1;0>:f r73.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r83.0<1;0>:f r73.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r83.0<1;0>:f r73.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r83.0<1;0>:f r73.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r84.0<1;0>:f r74.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r84.0<1;0>:f r74.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r84.0<1;0>:f r74.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r84.0<1;0>:f r74.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r84.0<1;0>:f r74.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r84.0<1;0>:f r74.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r84.0<1;0>:f r74.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r84.0<1;0>:f r74.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r85.0<1;0>:f r75.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r85.0<1;0>:f r75.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r85.0<1;0>:f r75.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r85.0<1;0>:f r75.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r85.0<1;0>:f r75.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r85.0<1;0>:f r75.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r85.0<1;0>:f r75.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r85.0<1;0>:f r75.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r86.0<1;0>:f r76.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r86.0<1;0>:f r76.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r86.0<1;0>:f r76.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r86.0<1;0>:f r76.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r86.0<1;0>:f r76.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r86.0<1;0>:f r76.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r86.0<1;0>:f r76.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r86.0<1;0>:f r76.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r77.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r87.0<1;0>:f r77.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r87.0<1;0>:f r77.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r87.0<1;0>:f r77.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r87.0<1;0>:f r77.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r87.0<1;0>:f r77.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r87.0<1;0>:f r77.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r87.0<1;0>:f r77.7<0>:f {Compacted}
        mad (8|M0) r152.0<1>:f r152.0<1;0>:f acc0.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r153.0<1>:f r153.0<1;0>:f acc1.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r154.0<1>:f r154.0<1;0>:f acc2.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r155.0<1>:f r155.0<1;0>:f acc3.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r156.0<1>:f r156.0<1;0>:f acc4.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r157.0<1>:f r157.0<1;0>:f acc5.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r158.0<1>:f r158.0<1;0>:f acc6.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r159.0<1>:f r159.0<1;0>:f acc7.0<1;0>:f r30.0<1>:f {Compacted}
Lpast_b33:
(W)     send.ugm (1|M0) r70 r10 null:0 a0.0 0x2280F500 {ExBSO,A@1,$3}
        mul (8|M0) acc0.0<1>:f r80.0<1;1,0>:f r46.0<0;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r80.0<1;1,0>:f r46.1<0;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r80.0<1;1,0>:f r46.2<0;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r80.0<1;1,0>:f r46.3<0;1,0>:f {Compacted}
        mul (8|M0) acc4.0<1>:f r80.0<1;1,0>:f r46.4<0;1,0>:f {Compacted}
        mul (8|M0) acc5.0<1>:f r80.0<1;1,0>:f r46.5<0;1,0>:f {Compacted}
        mul (8|M0) acc6.0<1>:f r80.0<1;1,0>:f r46.6<0;1,0>:f {Compacted}
        mul (8|M0) acc7.0<1>:f r80.0<1;1,0>:f r46.7<0;1,0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r81.0<1;0>:f r47.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r81.0<1;0>:f r47.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r81.0<1;0>:f r47.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r81.0<1;0>:f r47.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r81.0<1;0>:f r47.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r81.0<1;0>:f r47.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r81.0<1;0>:f r47.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r81.0<1;0>:f r47.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r82.0<1;0>:f r48.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r82.0<1;0>:f r48.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r82.0<1;0>:f r48.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r82.0<1;0>:f r48.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r82.0<1;0>:f r48.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r82.0<1;0>:f r48.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r82.0<1;0>:f r48.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r82.0<1;0>:f r48.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r83.0<1;0>:f r49.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r83.0<1;0>:f r49.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r83.0<1;0>:f r49.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r83.0<1;0>:f r49.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r83.0<1;0>:f r49.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r83.0<1;0>:f r49.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r83.0<1;0>:f r49.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r83.0<1;0>:f r49.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r84.0<1;0>:f r50.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r84.0<1;0>:f r50.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r84.0<1;0>:f r50.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r84.0<1;0>:f r50.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r84.0<1;0>:f r50.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r84.0<1;0>:f r50.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r84.0<1;0>:f r50.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r84.0<1;0>:f r50.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r85.0<1;0>:f r51.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r85.0<1;0>:f r51.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r85.0<1;0>:f r51.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r85.0<1;0>:f r51.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r85.0<1;0>:f r51.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r85.0<1;0>:f r51.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r85.0<1;0>:f r51.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r85.0<1;0>:f r51.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r86.0<1;0>:f r52.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r86.0<1;0>:f r52.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r86.0<1;0>:f r52.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r86.0<1;0>:f r52.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r86.0<1;0>:f r52.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r86.0<1;0>:f r52.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r86.0<1;0>:f r52.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r86.0<1;0>:f r52.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r53.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r87.0<1;0>:f r53.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r87.0<1;0>:f r53.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r87.0<1;0>:f r53.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r87.0<1;0>:f r53.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r87.0<1;0>:f r53.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r87.0<1;0>:f r53.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r87.0<1;0>:f r53.7<0>:f {Compacted}
        mad (8|M0) r128.0<1>:f r128.0<1;0>:f acc0.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r129.0<1>:f r129.0<1;0>:f acc1.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r130.0<1>:f r130.0<1;0>:f acc2.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r131.0<1>:f r131.0<1;0>:f acc3.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r132.0<1>:f r132.0<1;0>:f acc4.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r133.0<1>:f r133.0<1;0>:f acc5.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r134.0<1>:f r134.0<1;0>:f acc6.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r135.0<1>:f r135.0<1;0>:f acc7.0<1;0>:f r30.0<1>:f {Compacted}
        mul (8|M0) acc0.0<1>:f r80.0<1;1,0>:f r54.0<0;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r80.0<1;1,0>:f r54.1<0;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r80.0<1;1,0>:f r54.2<0;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r80.0<1;1,0>:f r54.3<0;1,0>:f {Compacted}
        mul (8|M0) acc4.0<1>:f r80.0<1;1,0>:f r54.4<0;1,0>:f {Compacted}
        mul (8|M0) acc5.0<1>:f r80.0<1;1,0>:f r54.5<0;1,0>:f {Compacted}
        mul (8|M0) acc6.0<1>:f r80.0<1;1,0>:f r54.6<0;1,0>:f {Compacted}
        mul (8|M0) acc7.0<1>:f r80.0<1;1,0>:f r54.7<0;1,0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r81.0<1;0>:f r55.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r81.0<1;0>:f r55.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r81.0<1;0>:f r55.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r81.0<1;0>:f r55.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r81.0<1;0>:f r55.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r81.0<1;0>:f r55.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r81.0<1;0>:f r55.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r81.0<1;0>:f r55.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r82.0<1;0>:f r56.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r82.0<1;0>:f r56.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r82.0<1;0>:f r56.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r82.0<1;0>:f r56.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r82.0<1;0>:f r56.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r82.0<1;0>:f r56.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r82.0<1;0>:f r56.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r82.0<1;0>:f r56.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r83.0<1;0>:f r57.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r83.0<1;0>:f r57.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r83.0<1;0>:f r57.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r83.0<1;0>:f r57.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r83.0<1;0>:f r57.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r83.0<1;0>:f r57.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r83.0<1;0>:f r57.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r83.0<1;0>:f r57.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r84.0<1;0>:f r58.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r84.0<1;0>:f r58.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r84.0<1;0>:f r58.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r84.0<1;0>:f r58.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r84.0<1;0>:f r58.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r84.0<1;0>:f r58.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r84.0<1;0>:f r58.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r84.0<1;0>:f r58.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r85.0<1;0>:f r59.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r85.0<1;0>:f r59.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r85.0<1;0>:f r59.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r85.0<1;0>:f r59.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r85.0<1;0>:f r59.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r85.0<1;0>:f r59.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r85.0<1;0>:f r59.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r85.0<1;0>:f r59.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r86.0<1;0>:f r60.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r86.0<1;0>:f r60.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r86.0<1;0>:f r60.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r86.0<1;0>:f r60.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r86.0<1;0>:f r60.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r86.0<1;0>:f r60.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r86.0<1;0>:f r60.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r86.0<1;0>:f r60.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r61.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r87.0<1;0>:f r61.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r87.0<1;0>:f r61.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r87.0<1;0>:f r61.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r87.0<1;0>:f r61.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r87.0<1;0>:f r61.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r87.0<1;0>:f r61.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r87.0<1;0>:f r61.7<0>:f {Compacted}
        mad (8|M0) r136.0<1>:f r136.0<1;0>:f acc0.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r137.0<1>:f r137.0<1;0>:f acc1.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r138.0<1>:f r138.0<1;0>:f acc2.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r139.0<1>:f r139.0<1;0>:f acc3.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r140.0<1>:f r140.0<1;0>:f acc4.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r141.0<1>:f r141.0<1;0>:f acc5.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r142.0<1>:f r142.0<1;0>:f acc6.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r143.0<1>:f r143.0<1;0>:f acc7.0<1;0>:f r30.0<1>:f {Compacted}
// Quarter 3
        sync.nop null {$0.src}
        sync.nop null {$1.src}
        sync.nop null {$2.src}
        sync.nop null {$3.src}
        sync.nop null {A@1}
        shr (8|M0) r30.0<1>:ud r12.0<1;1,0>:ud r16.3<0;1,0>:ud
        shr (8|M0) r2.0<1>:ud r17.0<1;1,0>:ud 4:w
        shr (8|M0) r3.0<1>:ud r18.0<1;1,0>:ud 4:w
        shr (8|M0) r9.0<1>:ud r19.0<1;1,0>:ud 2:w
        shr (8|M0) r10.0<1>:ud r20.0<1;1,0>:ud 2:w
        mov (8|M0) r31.0<4>:ub r30.2<4;1,0>:ub {A@1}
        and (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r3.0<1>:ud r3.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 0x30303030:ud
        and (8|M0) r10.0<1>:ud r10.0<1;1,0>:ud 0x30303030:ud
        mov (8|M0) r30.0<1>:f r31.0<4;1,0>:b {I@5}
        or (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud r9.0<1;1,0>:ud {I@2}
        or (8|M0) r3.0<1>:ud r3.0<1;1,0>:ud r10.0<1;1,0>:ud {I@2}
        add (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud 0x60606060:ud {I@2}
        add (8|M0) r3.0<1>:ud r3.0<1;1,0>:ud 0x60606060:ud {I@2}
        xor (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud 0x80808080:ud {I@2}
        xor (8|M0) r3.0<1>:ud r3.0<1;1,0>:ud 0x80808080:ud {I@2}
        mul (8|M0) r30.0<1>:f r21.0<1;1,0>:f r30.0<1;1,0>:f {F@1}
        mov (8|M0) r81.0<4>:ub r2.1<4;1,0>:ub {I@2}
        mov (8|M0) r85.0<4>:ub r3.1<4;1,0>:ub {I@2}
        mov (8|M0) r82.0<4>:ub r2.2<4;1,0>:ub
        mov (8|M0) r86.0<4>:ub r3.2<4;1,0>:ub
        mov (8|M0) r83.0<4>:ub r2.3<4;1,0>:ub
        mov (8|M0) r87.0<4>:ub r3.3<4;1,0>:ub
        mov (8|M0) r80.0<1>:f r2.0<4;1,0>:b
        mov (8|M0) r84.0<1>:f r3.0<4;1,0>:b
        mov (8|M0) r81.0<1>:f r81.0<4;1,0>:b {I@6}
        mov (8|M0) r85.0<1>:f r85.0<4;1,0>:b {I@5}
        mov (8|M0) r82.0<1>:f r82.0<4;1,0>:b {I@4}
        mov (8|M0) r86.0<1>:f r86.0<4;1,0>:b {I@3}
        mov (8|M0) r83.0<1>:f r83.0<4;1,0>:b {A@1}
        mov (8|M0) r87.0<1>:f r87.0<4;1,0>:b {I@1}
        sync.nop null {$0.dst}
        mul (8|M0) acc0.0<1>:f r80.0<1;1,0>:f r110.0<0;1,0>:f {F@1,Compacted}
        mul (8|M0) acc1.0<1>:f r80.0<1;1,0>:f r110.1<0;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r80.0<1;1,0>:f r110.2<0;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r80.0<1;1,0>:f r110.3<0;1,0>:f {Compacted}
        mul (8|M0) acc4.0<1>:f r80.0<1;1,0>:f r110.4<0;1,0>:f {Compacted}
        mul (8|M0) acc5.0<1>:f r80.0<1;1,0>:f r110.5<0;1,0>:f {Compacted}
        mul (8|M0) acc6.0<1>:f r80.0<1;1,0>:f r110.6<0;1,0>:f {Compacted}
        mul (8|M0) acc7.0<1>:f r80.0<1;1,0>:f r110.7<0;1,0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r81.0<1;0>:f r111.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r81.0<1;0>:f r111.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r81.0<1;0>:f r111.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r81.0<1;0>:f r111.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r81.0<1;0>:f r111.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r81.0<1;0>:f r111.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r81.0<1;0>:f r111.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r81.0<1;0>:f r111.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r82.0<1;0>:f r112.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r82.0<1;0>:f r112.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r82.0<1;0>:f r112.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r82.0<1;0>:f r112.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r82.0<1;0>:f r112.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r82.0<1;0>:f r112.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r82.0<1;0>:f r112.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r82.0<1;0>:f r112.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r83.0<1;0>:f r113.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r83.0<1;0>:f r113.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r83.0<1;0>:f r113.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r83.0<1;0>:f r113.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r83.0<1;0>:f r113.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r83.0<1;0>:f r113.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r83.0<1;0>:f r113.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r83.0<1;0>:f r113.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r84.0<1;0>:f r114.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r84.0<1;0>:f r114.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r84.0<1;0>:f r114.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r84.0<1;0>:f r114.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r84.0<1;0>:f r114.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r84.0<1;0>:f r114.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r84.0<1;0>:f r114.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r84.0<1;0>:f r114.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r85.0<1;0>:f r115.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r85.0<1;0>:f r115.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r85.0<1;0>:f r115.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r85.0<1;0>:f r115.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r85.0<1;0>:f r115.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r85.0<1;0>:f r115.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r85.0<1;0>:f r115.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r85.0<1;0>:f r115.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r86.0<1;0>:f r116.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r86.0<1;0>:f r116.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r86.0<1;0>:f r116.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r86.0<1;0>:f r116.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r86.0<1;0>:f r116.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r86.0<1;0>:f r116.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r86.0<1;0>:f r116.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r86.0<1;0>:f r116.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r117.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r87.0<1;0>:f r117.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r87.0<1;0>:f r117.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r87.0<1;0>:f r117.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r87.0<1;0>:f r117.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r87.0<1;0>:f r117.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r87.0<1;0>:f r117.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r87.0<1;0>:f r117.7<0>:f {Compacted}
        mad (8|M0) r160.0<1>:f r160.0<1;0>:f acc0.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r161.0<1>:f r161.0<1;0>:f acc1.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r162.0<1>:f r162.0<1;0>:f acc2.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r163.0<1>:f r163.0<1;0>:f acc3.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r164.0<1>:f r164.0<1;0>:f acc4.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r165.0<1>:f r165.0<1;0>:f acc5.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r166.0<1>:f r166.0<1;0>:f acc6.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r167.0<1>:f r167.0<1;0>:f acc7.0<1;0>:f r30.0<1>:f {Compacted}
        sync.nop null {$1.dst}
        mul (8|M0) acc0.0<1>:f r80.0<1;1,0>:f r118.0<0;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r80.0<1;1,0>:f r118.1<0;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r80.0<1;1,0>:f r118.2<0;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r80.0<1;1,0>:f r118.3<0;1,0>:f {Compacted}
        mul (8|M0) acc4.0<1>:f r80.0<1;1,0>:f r118.4<0;1,0>:f {Compacted}
        mul (8|M0) acc5.0<1>:f r80.0<1;1,0>:f r118.5<0;1,0>:f {Compacted}
        mul (8|M0) acc6.0<1>:f r80.0<1;1,0>:f r118.6<0;1,0>:f {Compacted}
        mul (8|M0) acc7.0<1>:f r80.0<1;1,0>:f r118.7<0;1,0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r81.0<1;0>:f r119.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r81.0<1;0>:f r119.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r81.0<1;0>:f r119.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r81.0<1;0>:f r119.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r81.0<1;0>:f r119.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r81.0<1;0>:f r119.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r81.0<1;0>:f r119.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r81.0<1;0>:f r119.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r82.0<1;0>:f r120.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r82.0<1;0>:f r120.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r82.0<1;0>:f r120.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r82.0<1;0>:f r120.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r82.0<1;0>:f r120.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r82.0<1;0>:f r120.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r82.0<1;0>:f r120.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r82.0<1;0>:f r120.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r83.0<1;0>:f r121.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r83.0<1;0>:f r121.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r83.0<1;0>:f r121.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r83.0<1;0>:f r121.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r83.0<1;0>:f r121.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r83.0<1;0>:f r121.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r83.0<1;0>:f r121.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r83.0<1;0>:f r121.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r84.0<1;0>:f r122.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r84.0<1;0>:f r122.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r84.0<1;0>:f r122.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r84.0<1;0>:f r122.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r84.0<1;0>:f r122.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r84.0<1;0>:f r122.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r84.0<1;0>:f r122.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r84.0<1;0>:f r122.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r85.0<1;0>:f r123.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r85.0<1;0>:f r123.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r85.0<1;0>:f r123.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r85.0<1;0>:f r123.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r85.0<1;0>:f r123.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r85.0<1;0>:f r123.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r85.0<1;0>:f r123.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r85.0<1;0>:f r123.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r86.0<1;0>:f r124.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r86.0<1;0>:f r124.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r86.0<1;0>:f r124.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r86.0<1;0>:f r124.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r86.0<1;0>:f r124.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r86.0<1;0>:f r124.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r86.0<1;0>:f r124.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r86.0<1;0>:f r124.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r125.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r87.0<1;0>:f r125.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r87.0<1;0>:f r125.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r87.0<1;0>:f r125.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r87.0<1;0>:f r125.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r87.0<1;0>:f r125.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r87.0<1;0>:f r125.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r87.0<1;0>:f r125.7<0>:f {Compacted}
        mad (8|M0) r168.0<1>:f r168.0<1;0>:f acc0.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r169.0<1>:f r169.0<1;0>:f acc1.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r170.0<1>:f r170.0<1;0>:f acc2.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r171.0<1>:f r171.0<1;0>:f acc3.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r172.0<1>:f r172.0<1;0>:f acc4.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r173.0<1>:f r173.0<1;0>:f acc5.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r174.0<1>:f r174.0<1;0>:f acc6.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r175.0<1>:f r175.0<1;0>:f acc7.0<1;0>:f r30.0<1>:f {Compacted}
        sync.nop null {$2.dst}
(W&f1.1) jmpi Lpast_a4
        mul (8|M0) acc0.0<1>:f r80.0<1;1,0>:f r62.0<0;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r80.0<1;1,0>:f r62.1<0;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r80.0<1;1,0>:f r62.2<0;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r80.0<1;1,0>:f r62.3<0;1,0>:f {Compacted}
        mul (8|M0) acc4.0<1>:f r80.0<1;1,0>:f r62.4<0;1,0>:f {Compacted}
        mul (8|M0) acc5.0<1>:f r80.0<1;1,0>:f r62.5<0;1,0>:f {Compacted}
        mul (8|M0) acc6.0<1>:f r80.0<1;1,0>:f r62.6<0;1,0>:f {Compacted}
        mul (8|M0) acc7.0<1>:f r80.0<1;1,0>:f r62.7<0;1,0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r81.0<1;0>:f r63.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r81.0<1;0>:f r63.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r81.0<1;0>:f r63.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r81.0<1;0>:f r63.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r81.0<1;0>:f r63.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r81.0<1;0>:f r63.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r81.0<1;0>:f r63.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r81.0<1;0>:f r63.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r82.0<1;0>:f r64.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r82.0<1;0>:f r64.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r82.0<1;0>:f r64.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r82.0<1;0>:f r64.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r82.0<1;0>:f r64.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r82.0<1;0>:f r64.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r82.0<1;0>:f r64.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r82.0<1;0>:f r64.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r83.0<1;0>:f r65.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r83.0<1;0>:f r65.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r83.0<1;0>:f r65.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r83.0<1;0>:f r65.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r83.0<1;0>:f r65.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r83.0<1;0>:f r65.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r83.0<1;0>:f r65.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r83.0<1;0>:f r65.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r84.0<1;0>:f r66.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r84.0<1;0>:f r66.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r84.0<1;0>:f r66.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r84.0<1;0>:f r66.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r84.0<1;0>:f r66.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r84.0<1;0>:f r66.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r84.0<1;0>:f r66.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r84.0<1;0>:f r66.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r85.0<1;0>:f r67.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r85.0<1;0>:f r67.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r85.0<1;0>:f r67.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r85.0<1;0>:f r67.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r85.0<1;0>:f r67.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r85.0<1;0>:f r67.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r85.0<1;0>:f r67.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r85.0<1;0>:f r67.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r86.0<1;0>:f r68.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r86.0<1;0>:f r68.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r86.0<1;0>:f r68.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r86.0<1;0>:f r68.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r86.0<1;0>:f r68.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r86.0<1;0>:f r68.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r86.0<1;0>:f r68.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r86.0<1;0>:f r68.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r69.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r87.0<1;0>:f r69.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r87.0<1;0>:f r69.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r87.0<1;0>:f r69.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r87.0<1;0>:f r69.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r87.0<1;0>:f r69.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r87.0<1;0>:f r69.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r87.0<1;0>:f r69.7<0>:f {Compacted}
        mad (8|M0) r176.0<1>:f r176.0<1;0>:f acc0.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r177.0<1>:f r177.0<1;0>:f acc1.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r178.0<1>:f r178.0<1;0>:f acc2.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r179.0<1>:f r179.0<1;0>:f acc3.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r180.0<1>:f r180.0<1;0>:f acc4.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r181.0<1>:f r181.0<1;0>:f acc5.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r182.0<1>:f r182.0<1;0>:f acc6.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r183.0<1>:f r183.0<1;0>:f acc7.0<1;0>:f r30.0<1>:f {Compacted}
        sync.nop null {$3.dst}
        mul (8|M0) acc0.0<1>:f r80.0<1;1,0>:f r70.0<0;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r80.0<1;1,0>:f r70.1<0;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r80.0<1;1,0>:f r70.2<0;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r80.0<1;1,0>:f r70.3<0;1,0>:f {Compacted}
        mul (8|M0) acc4.0<1>:f r80.0<1;1,0>:f r70.4<0;1,0>:f {Compacted}
        mul (8|M0) acc5.0<1>:f r80.0<1;1,0>:f r70.5<0;1,0>:f {Compacted}
        mul (8|M0) acc6.0<1>:f r80.0<1;1,0>:f r70.6<0;1,0>:f {Compacted}
        mul (8|M0) acc7.0<1>:f r80.0<1;1,0>:f r70.7<0;1,0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r81.0<1;0>:f r71.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r81.0<1;0>:f r71.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r81.0<1;0>:f r71.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r81.0<1;0>:f r71.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r81.0<1;0>:f r71.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r81.0<1;0>:f r71.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r81.0<1;0>:f r71.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r81.0<1;0>:f r71.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r82.0<1;0>:f r72.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r82.0<1;0>:f r72.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r82.0<1;0>:f r72.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r82.0<1;0>:f r72.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r82.0<1;0>:f r72.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r82.0<1;0>:f r72.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r82.0<1;0>:f r72.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r82.0<1;0>:f r72.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r83.0<1;0>:f r73.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r83.0<1;0>:f r73.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r83.0<1;0>:f r73.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r83.0<1;0>:f r73.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r83.0<1;0>:f r73.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r83.0<1;0>:f r73.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r83.0<1;0>:f r73.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r83.0<1;0>:f r73.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r84.0<1;0>:f r74.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r84.0<1;0>:f r74.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r84.0<1;0>:f r74.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r84.0<1;0>:f r74.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r84.0<1;0>:f r74.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r84.0<1;0>:f r74.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r84.0<1;0>:f r74.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r84.0<1;0>:f r74.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r85.0<1;0>:f r75.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r85.0<1;0>:f r75.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r85.0<1;0>:f r75.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r85.0<1;0>:f r75.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r85.0<1;0>:f r75.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r85.0<1;0>:f r75.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r85.0<1;0>:f r75.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r85.0<1;0>:f r75.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r86.0<1;0>:f r76.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r86.0<1;0>:f r76.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r86.0<1;0>:f r76.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r86.0<1;0>:f r76.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r86.0<1;0>:f r76.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r86.0<1;0>:f r76.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r86.0<1;0>:f r76.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r86.0<1;0>:f r76.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r77.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r87.0<1;0>:f r77.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r87.0<1;0>:f r77.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r87.0<1;0>:f r77.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r87.0<1;0>:f r77.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r87.0<1;0>:f r77.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r87.0<1;0>:f r77.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r87.0<1;0>:f r77.7<0>:f {Compacted}
        mad (8|M0) r184.0<1>:f r184.0<1;0>:f acc0.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r185.0<1>:f r185.0<1;0>:f acc1.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r186.0<1>:f r186.0<1;0>:f acc2.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r187.0<1>:f r187.0<1;0>:f acc3.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r188.0<1>:f r188.0<1;0>:f acc4.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r189.0<1>:f r189.0<1;0>:f acc5.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r190.0<1>:f r190.0<1;0>:f acc6.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r191.0<1>:f r191.0<1;0>:f acc7.0<1;0>:f r30.0<1>:f {Compacted}
Lpast_a4:
        sync.nop null {$3.dst}
        sync.nop null {A@1}
        shr (8|M0) r30.0<1>:ud r39.0<1;1,0>:ud r16.3<0;1,0>:ud
        shr (8|M0) r2.0<1>:ud r42.0<1;1,0>:ud 4:w
        shr (8|M0) r3.0<1>:ud r43.0<1;1,0>:ud 4:w
        shr (8|M0) r9.0<1>:ud r44.0<1;1,0>:ud 2:w
        shr (8|M0) r10.0<1>:ud r45.0<1;1,0>:ud 2:w
        mov (8|M0) r31.0<4>:ub r30.2<4;1,0>:ub {A@1}
        and (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r3.0<1>:ud r3.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 0x30303030:ud
        and (8|M0) r10.0<1>:ud r10.0<1;1,0>:ud 0x30303030:ud
        mov (8|M0) r30.0<1>:f r31.0<4;1,0>:b {I@5}
        or (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud r9.0<1;1,0>:ud {I@2}
        or (8|M0) r3.0<1>:ud r3.0<1;1,0>:ud r10.0<1;1,0>:ud {I@2}
        add (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud 0x60606060:ud {I@2}
        add (8|M0) r3.0<1>:ud r3.0<1;1,0>:ud 0x60606060:ud {I@2}
        xor (8|M0) r2.0<1>:ud r2.0<1;1,0>:ud 0x80808080:ud {I@2}
        xor (8|M0) r3.0<1>:ud r3.0<1;1,0>:ud 0x80808080:ud {I@2}
        mul (8|M0) r30.0<1>:f r37.0<1;1,0>:f r30.0<1;1,0>:f {F@1}
        mov (8|M0) r81.0<4>:ub r2.1<4;1,0>:ub {I@2}
        mov (8|M0) r85.0<4>:ub r3.1<4;1,0>:ub {I@2}
        mov (8|M0) r82.0<4>:ub r2.2<4;1,0>:ub
        mov (8|M0) r86.0<4>:ub r3.2<4;1,0>:ub
        mov (8|M0) r83.0<4>:ub r2.3<4;1,0>:ub
        mov (8|M0) r87.0<4>:ub r3.3<4;1,0>:ub
        mov (8|M0) r80.0<1>:f r2.0<4;1,0>:b
        mov (8|M0) r84.0<1>:f r3.0<4;1,0>:b
        mov (8|M0) r81.0<1>:f r81.0<4;1,0>:b {I@6}
        mov (8|M0) r85.0<1>:f r85.0<4;1,0>:b {I@5}
        mov (8|M0) r82.0<1>:f r82.0<4;1,0>:b {I@4}
        mov (8|M0) r86.0<1>:f r86.0<4;1,0>:b {I@3}
        mov (8|M0) r83.0<1>:f r83.0<4;1,0>:b {I@2}
        mov (8|M0) r87.0<1>:f r87.0<4;1,0>:b {I@1}
// Both streams have decoded their last quarter. Fetch the next octet while
// the second stream finishes its dots, stopping at the end of each half.
(W) add (1|M0) r16.0<1>:d r16.0<0;1,0>:d 8:w {A@1}
(W) cmp (1|M0) (lt)f0.0 null<1>:d r16.0<0;1,0>:d 32:w {I@1}
(W&~f0.0) jmpi LfinishOctet
        add3 (8|M0) r46.0<1>:d r1.0<1;0>:d r13.4<0;0>:d r16.0<0>:d {A@1}
        add (8|M0) r47.0<1>:d r46.0<1;1,0>:d 32:w {I@1}
        add3 (8|M0) r48.0<1>:d r1.0<1;0>:d r13.5<0;0>:d r16.0<0>:d
        add (8|M0) r48.0<1>:d r48.0<1;1,0>:d 128:w {I@1}
        send.ugm (8|M0) r14 r46 null:0 a0.2 0x22201500 {ExBSO,A@4,$4}
        send.ugm (8|M0) r17 r47 null:0 a0.2 0x22201500 {ExBSO,A@3,$5}
        send.ugm (8|M0) r19 r48 null:0 a0.2 0x22201500 {ExBSO,A@1,$6}
        add3 (8|M0) r49.0<1>:d r36.0<1;0>:d r13.4<0;0>:d r16.0<0>:d {A@1}
        add (8|M0) r50.0<1>:d r49.0<1;1,0>:d 32:w {I@1}
        add3 (8|M0) r51.0<1>:d r36.0<1;0>:d r13.5<0;0>:d r16.0<0>:d
        add (8|M0) r51.0<1>:d r51.0<1;1,0>:d 128:w {I@1}
        send.ugm (8|M0) r40 r49 null:0 a0.2 0x22201500 {ExBSO,A@4,$7}
        send.ugm (8|M0) r42 r50 null:0 a0.2 0x22201500 {ExBSO,A@3,$8}
        send.ugm (8|M0) r44 r51 null:0 a0.2 0x22201500 {ExBSO,A@1,$9}
LfinishOctet:
        mul (8|M0) acc0.0<1>:f r80.0<1;1,0>:f r110.0<0;1,0>:f {F@1,Compacted}
        mul (8|M0) acc1.0<1>:f r80.0<1;1,0>:f r110.1<0;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r80.0<1;1,0>:f r110.2<0;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r80.0<1;1,0>:f r110.3<0;1,0>:f {Compacted}
        mul (8|M0) acc4.0<1>:f r80.0<1;1,0>:f r110.4<0;1,0>:f {Compacted}
        mul (8|M0) acc5.0<1>:f r80.0<1;1,0>:f r110.5<0;1,0>:f {Compacted}
        mul (8|M0) acc6.0<1>:f r80.0<1;1,0>:f r110.6<0;1,0>:f {Compacted}
        mul (8|M0) acc7.0<1>:f r80.0<1;1,0>:f r110.7<0;1,0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r81.0<1;0>:f r111.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r81.0<1;0>:f r111.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r81.0<1;0>:f r111.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r81.0<1;0>:f r111.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r81.0<1;0>:f r111.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r81.0<1;0>:f r111.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r81.0<1;0>:f r111.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r81.0<1;0>:f r111.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r82.0<1;0>:f r112.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r82.0<1;0>:f r112.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r82.0<1;0>:f r112.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r82.0<1;0>:f r112.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r82.0<1;0>:f r112.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r82.0<1;0>:f r112.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r82.0<1;0>:f r112.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r82.0<1;0>:f r112.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r83.0<1;0>:f r113.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r83.0<1;0>:f r113.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r83.0<1;0>:f r113.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r83.0<1;0>:f r113.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r83.0<1;0>:f r113.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r83.0<1;0>:f r113.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r83.0<1;0>:f r113.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r83.0<1;0>:f r113.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r84.0<1;0>:f r114.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r84.0<1;0>:f r114.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r84.0<1;0>:f r114.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r84.0<1;0>:f r114.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r84.0<1;0>:f r114.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r84.0<1;0>:f r114.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r84.0<1;0>:f r114.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r84.0<1;0>:f r114.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r85.0<1;0>:f r115.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r85.0<1;0>:f r115.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r85.0<1;0>:f r115.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r85.0<1;0>:f r115.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r85.0<1;0>:f r115.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r85.0<1;0>:f r115.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r85.0<1;0>:f r115.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r85.0<1;0>:f r115.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r86.0<1;0>:f r116.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r86.0<1;0>:f r116.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r86.0<1;0>:f r116.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r86.0<1;0>:f r116.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r86.0<1;0>:f r116.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r86.0<1;0>:f r116.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r86.0<1;0>:f r116.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r86.0<1;0>:f r116.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r117.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r87.0<1;0>:f r117.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r87.0<1;0>:f r117.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r87.0<1;0>:f r117.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r87.0<1;0>:f r117.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r87.0<1;0>:f r117.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r87.0<1;0>:f r117.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r87.0<1;0>:f r117.7<0>:f {Compacted}
        mad (8|M0) r128.0<1>:f r128.0<1;0>:f acc0.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r129.0<1>:f r129.0<1;0>:f acc1.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r130.0<1>:f r130.0<1;0>:f acc2.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r131.0<1>:f r131.0<1;0>:f acc3.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r132.0<1>:f r132.0<1;0>:f acc4.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r133.0<1>:f r133.0<1;0>:f acc5.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r134.0<1>:f r134.0<1;0>:f acc6.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r135.0<1>:f r135.0<1;0>:f acc7.0<1;0>:f r30.0<1>:f {Compacted}
        mul (8|M0) acc0.0<1>:f r80.0<1;1,0>:f r118.0<0;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r80.0<1;1,0>:f r118.1<0;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r80.0<1;1,0>:f r118.2<0;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r80.0<1;1,0>:f r118.3<0;1,0>:f {Compacted}
        mul (8|M0) acc4.0<1>:f r80.0<1;1,0>:f r118.4<0;1,0>:f {Compacted}
        mul (8|M0) acc5.0<1>:f r80.0<1;1,0>:f r118.5<0;1,0>:f {Compacted}
        mul (8|M0) acc6.0<1>:f r80.0<1;1,0>:f r118.6<0;1,0>:f {Compacted}
        mul (8|M0) acc7.0<1>:f r80.0<1;1,0>:f r118.7<0;1,0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r81.0<1;0>:f r119.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r81.0<1;0>:f r119.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r81.0<1;0>:f r119.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r81.0<1;0>:f r119.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r81.0<1;0>:f r119.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r81.0<1;0>:f r119.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r81.0<1;0>:f r119.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r81.0<1;0>:f r119.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r82.0<1;0>:f r120.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r82.0<1;0>:f r120.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r82.0<1;0>:f r120.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r82.0<1;0>:f r120.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r82.0<1;0>:f r120.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r82.0<1;0>:f r120.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r82.0<1;0>:f r120.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r82.0<1;0>:f r120.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r83.0<1;0>:f r121.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r83.0<1;0>:f r121.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r83.0<1;0>:f r121.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r83.0<1;0>:f r121.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r83.0<1;0>:f r121.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r83.0<1;0>:f r121.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r83.0<1;0>:f r121.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r83.0<1;0>:f r121.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r84.0<1;0>:f r122.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r84.0<1;0>:f r122.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r84.0<1;0>:f r122.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r84.0<1;0>:f r122.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r84.0<1;0>:f r122.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r84.0<1;0>:f r122.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r84.0<1;0>:f r122.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r84.0<1;0>:f r122.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r85.0<1;0>:f r123.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r85.0<1;0>:f r123.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r85.0<1;0>:f r123.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r85.0<1;0>:f r123.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r85.0<1;0>:f r123.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r85.0<1;0>:f r123.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r85.0<1;0>:f r123.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r85.0<1;0>:f r123.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r86.0<1;0>:f r124.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r86.0<1;0>:f r124.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r86.0<1;0>:f r124.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r86.0<1;0>:f r124.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r86.0<1;0>:f r124.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r86.0<1;0>:f r124.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r86.0<1;0>:f r124.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r86.0<1;0>:f r124.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r125.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r87.0<1;0>:f r125.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r87.0<1;0>:f r125.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r87.0<1;0>:f r125.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r87.0<1;0>:f r125.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r87.0<1;0>:f r125.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r87.0<1;0>:f r125.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r87.0<1;0>:f r125.7<0>:f {Compacted}
        mad (8|M0) r136.0<1>:f r136.0<1;0>:f acc0.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r137.0<1>:f r137.0<1;0>:f acc1.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r138.0<1>:f r138.0<1;0>:f acc2.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r139.0<1>:f r139.0<1;0>:f acc3.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r140.0<1>:f r140.0<1;0>:f acc4.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r141.0<1>:f r141.0<1;0>:f acc5.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r142.0<1>:f r142.0<1;0>:f acc6.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r143.0<1>:f r143.0<1;0>:f acc7.0<1;0>:f r30.0<1>:f {Compacted}
(W&f1.1) jmpi Lpast_b4
        mul (8|M0) acc0.0<1>:f r80.0<1;1,0>:f r62.0<0;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r80.0<1;1,0>:f r62.1<0;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r80.0<1;1,0>:f r62.2<0;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r80.0<1;1,0>:f r62.3<0;1,0>:f {Compacted}
        mul (8|M0) acc4.0<1>:f r80.0<1;1,0>:f r62.4<0;1,0>:f {Compacted}
        mul (8|M0) acc5.0<1>:f r80.0<1;1,0>:f r62.5<0;1,0>:f {Compacted}
        mul (8|M0) acc6.0<1>:f r80.0<1;1,0>:f r62.6<0;1,0>:f {Compacted}
        mul (8|M0) acc7.0<1>:f r80.0<1;1,0>:f r62.7<0;1,0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r81.0<1;0>:f r63.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r81.0<1;0>:f r63.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r81.0<1;0>:f r63.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r81.0<1;0>:f r63.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r81.0<1;0>:f r63.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r81.0<1;0>:f r63.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r81.0<1;0>:f r63.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r81.0<1;0>:f r63.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r82.0<1;0>:f r64.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r82.0<1;0>:f r64.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r82.0<1;0>:f r64.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r82.0<1;0>:f r64.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r82.0<1;0>:f r64.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r82.0<1;0>:f r64.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r82.0<1;0>:f r64.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r82.0<1;0>:f r64.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r83.0<1;0>:f r65.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r83.0<1;0>:f r65.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r83.0<1;0>:f r65.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r83.0<1;0>:f r65.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r83.0<1;0>:f r65.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r83.0<1;0>:f r65.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r83.0<1;0>:f r65.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r83.0<1;0>:f r65.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r84.0<1;0>:f r66.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r84.0<1;0>:f r66.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r84.0<1;0>:f r66.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r84.0<1;0>:f r66.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r84.0<1;0>:f r66.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r84.0<1;0>:f r66.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r84.0<1;0>:f r66.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r84.0<1;0>:f r66.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r85.0<1;0>:f r67.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r85.0<1;0>:f r67.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r85.0<1;0>:f r67.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r85.0<1;0>:f r67.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r85.0<1;0>:f r67.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r85.0<1;0>:f r67.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r85.0<1;0>:f r67.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r85.0<1;0>:f r67.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r86.0<1;0>:f r68.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r86.0<1;0>:f r68.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r86.0<1;0>:f r68.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r86.0<1;0>:f r68.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r86.0<1;0>:f r68.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r86.0<1;0>:f r68.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r86.0<1;0>:f r68.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r86.0<1;0>:f r68.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r69.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r87.0<1;0>:f r69.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r87.0<1;0>:f r69.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r87.0<1;0>:f r69.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r87.0<1;0>:f r69.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r87.0<1;0>:f r69.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r87.0<1;0>:f r69.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r87.0<1;0>:f r69.7<0>:f {Compacted}
        mad (8|M0) r144.0<1>:f r144.0<1;0>:f acc0.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r145.0<1>:f r145.0<1;0>:f acc1.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r146.0<1>:f r146.0<1;0>:f acc2.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r147.0<1>:f r147.0<1;0>:f acc3.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r148.0<1>:f r148.0<1;0>:f acc4.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r149.0<1>:f r149.0<1;0>:f acc5.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r150.0<1>:f r150.0<1;0>:f acc6.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r151.0<1>:f r151.0<1;0>:f acc7.0<1;0>:f r30.0<1>:f {Compacted}
        mul (8|M0) acc0.0<1>:f r80.0<1;1,0>:f r70.0<0;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r80.0<1;1,0>:f r70.1<0;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r80.0<1;1,0>:f r70.2<0;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r80.0<1;1,0>:f r70.3<0;1,0>:f {Compacted}
        mul (8|M0) acc4.0<1>:f r80.0<1;1,0>:f r70.4<0;1,0>:f {Compacted}
        mul (8|M0) acc5.0<1>:f r80.0<1;1,0>:f r70.5<0;1,0>:f {Compacted}
        mul (8|M0) acc6.0<1>:f r80.0<1;1,0>:f r70.6<0;1,0>:f {Compacted}
        mul (8|M0) acc7.0<1>:f r80.0<1;1,0>:f r70.7<0;1,0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r81.0<1;0>:f r71.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r81.0<1;0>:f r71.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r81.0<1;0>:f r71.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r81.0<1;0>:f r71.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r81.0<1;0>:f r71.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r81.0<1;0>:f r71.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r81.0<1;0>:f r71.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r81.0<1;0>:f r71.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r82.0<1;0>:f r72.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r82.0<1;0>:f r72.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r82.0<1;0>:f r72.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r82.0<1;0>:f r72.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r82.0<1;0>:f r72.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r82.0<1;0>:f r72.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r82.0<1;0>:f r72.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r82.0<1;0>:f r72.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r83.0<1;0>:f r73.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r83.0<1;0>:f r73.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r83.0<1;0>:f r73.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r83.0<1;0>:f r73.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r83.0<1;0>:f r73.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r83.0<1;0>:f r73.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r83.0<1;0>:f r73.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r83.0<1;0>:f r73.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r84.0<1;0>:f r74.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r84.0<1;0>:f r74.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r84.0<1;0>:f r74.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r84.0<1;0>:f r74.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r84.0<1;0>:f r74.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r84.0<1;0>:f r74.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r84.0<1;0>:f r74.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r84.0<1;0>:f r74.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r85.0<1;0>:f r75.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r85.0<1;0>:f r75.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r85.0<1;0>:f r75.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r85.0<1;0>:f r75.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r85.0<1;0>:f r75.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r85.0<1;0>:f r75.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r85.0<1;0>:f r75.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r85.0<1;0>:f r75.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r86.0<1;0>:f r76.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r86.0<1;0>:f r76.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r86.0<1;0>:f r76.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r86.0<1;0>:f r76.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r86.0<1;0>:f r76.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r86.0<1;0>:f r76.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r86.0<1;0>:f r76.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r86.0<1;0>:f r76.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r77.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r87.0<1;0>:f r77.1<0>:f {Compacted}
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r87.0<1;0>:f r77.2<0>:f {Compacted}
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r87.0<1;0>:f r77.3<0>:f {Compacted}
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r87.0<1;0>:f r77.4<0>:f {Compacted}
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r87.0<1;0>:f r77.5<0>:f {Compacted}
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r87.0<1;0>:f r77.6<0>:f {Compacted}
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r87.0<1;0>:f r77.7<0>:f {Compacted}
        mad (8|M0) r152.0<1>:f r152.0<1;0>:f acc0.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r153.0<1>:f r153.0<1;0>:f acc1.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r154.0<1>:f r154.0<1;0>:f acc2.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r155.0<1>:f r155.0<1;0>:f acc3.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r156.0<1>:f r156.0<1;0>:f acc4.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r157.0<1>:f r157.0<1;0>:f acc5.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r158.0<1>:f r158.0<1;0>:f acc6.0<1;0>:f r30.0<1>:f {Compacted}
        mad (8|M0) r159.0<1>:f r159.0<1;0>:f acc7.0<1;0>:f r30.0<1>:f {Compacted}
Lpast_b4:
(W&f0.0) jmpi Loctet
(W) add (1|M0) r13.2<1>:d r13.2<0;1,0>:d 1:w {A@1}
(W) cmp (1|M0) (lt)f0.0 null<1>:d r13.2<0;1,0>:d 2:w {I@1}
(W&f0.0) jmpi Lhalf
Lexchange:
// Exchange. Each thread holds its two streams' sums for all 32 tokens: the lower stream in r160..r191, the other in
// r128..r159, a register a token. Thread 0-3 (pair 0) mixes tokens 0-15 and thread 4-7 (pair 1) tokens 16-31, so each
// sends the other 16 registers a stream of the tokens it does not mix. The mix reads stream 0 at r224, 1 at r192,
// 2 at r160 and 3 at r128.
// SLM, 8 KB a group: channel eight (g & 3) * 2048 + writing pair * 1024 + the writer's lower or other stream * 512.
(W)     shl (1|M0) r26.0<1>:ud r5.2<0;1,0>:ud 8:w {A@1}
(W)     shl (1|M0) r26.1<1>:ud r23.0<0;1,0>:ud 10:w
(W)     add (1|M0) r26.0<1>:ud r26.0<0;1,0>:ud r26.1<0;1,0>:ud {I@1}
(W)     cmp (8|M0) (eq)f0.0 null<1>:ud r23.0<0;1,0>:ud 0x0:ud
(W)     add (1|M0) r91.0<1>:ud r26.0<0;1,0>:ud 0x0:ud {I@1}
(W)     add (1|M0) r92.0<1>:ud r26.0<0;1,0>:ud 0x80:ud
(W)     add (1|M0) r93.0<1>:ud r26.0<0;1,0>:ud 0x100:ud
(W)     add (1|M0) r94.0<1>:ud r26.0<0;1,0>:ud 0x180:ud
(W)     add (1|M0) r95.0<1>:ud r26.0<0;1,0>:ud 0x200:ud
(W)     add (1|M0) r96.0<1>:ud r26.0<0;1,0>:ud 0x280:ud
(W)     add (1|M0) r97.0<1>:ud r26.0<0;1,0>:ud 0x300:ud
(W)     add (1|M0) r98.0<1>:ud r26.0<0;1,0>:ud 0x380:ud
// Pair 0 sends tokens 16-31 of streams 0 and 1, pair 1 tokens 0-15 of streams 2 and 3.
(W&f0.0) send.slm (1|M0) null r91 r176:4 0x0 0x0200E504 {A@1,$0} // store.slm.d32x32t.a32
(W&f0.0) send.slm (1|M0) null r92 r180:4 0x0 0x0200E504 {A@1,$1} // store.slm.d32x32t.a32
(W&f0.0) send.slm (1|M0) null r93 r184:4 0x0 0x0200E504 {A@1,$2} // store.slm.d32x32t.a32
(W&f0.0) send.slm (1|M0) null r94 r188:4 0x0 0x0200E504 {A@1,$3} // store.slm.d32x32t.a32
(W&f0.0) send.slm (1|M0) null r95 r144:4 0x0 0x0200E504 {A@1,$4} // store.slm.d32x32t.a32
(W&f0.0) send.slm (1|M0) null r96 r148:4 0x0 0x0200E504 {A@1,$5} // store.slm.d32x32t.a32
(W&f0.0) send.slm (1|M0) null r97 r152:4 0x0 0x0200E504 {A@1,$6} // store.slm.d32x32t.a32
(W&f0.0) send.slm (1|M0) null r98 r156:4 0x0 0x0200E504 {A@1,$7} // store.slm.d32x32t.a32
(W&~f0.0) send.slm (1|M0) null r91 r160:4 0x0 0x0200E504 {A@1,$0} // store.slm.d32x32t.a32
(W&~f0.0) send.slm (1|M0) null r92 r164:4 0x0 0x0200E504 {A@1,$1} // store.slm.d32x32t.a32
(W&~f0.0) send.slm (1|M0) null r93 r168:4 0x0 0x0200E504 {A@1,$2} // store.slm.d32x32t.a32
(W&~f0.0) send.slm (1|M0) null r94 r172:4 0x0 0x0200E504 {A@1,$3} // store.slm.d32x32t.a32
(W&~f0.0) send.slm (1|M0) null r95 r128:4 0x0 0x0200E504 {A@1,$4} // store.slm.d32x32t.a32
(W&~f0.0) send.slm (1|M0) null r96 r132:4 0x0 0x0200E504 {A@1,$5} // store.slm.d32x32t.a32
(W&~f0.0) send.slm (1|M0) null r97 r136:4 0x0 0x0200E504 {A@1,$6} // store.slm.d32x32t.a32
(W&~f0.0) send.slm (1|M0) null r98 r140:4 0x0 0x0200E504 {A@1,$7} // store.slm.d32x32t.a32
        sync.allrd null
(W)     send.slm (1|M0) r27 r25 null:0 0x0 0x0210001F {A@1,$8} // fence.slm.none.group
(W)     mov (8|M0) null<1>:ud r27.0<1;1,0>:ud {$8.dst}
(W)     send.gtwy (1|M0) null r25 null:0 0x0 0x02000004 {A@1,$9} // signal barrier
(W)     sync.bar null
// The other pair's 16 registers a stream are at its half of the eight channels' 2 KB.
(W)     xor (1|M0) r26.2<1>:ud r26.0<0;1,0>:ud 0x400:uw
(W)     add (1|M0) r99.0<1>:ud r26.2<0;1,0>:ud 0x0:ud {I@1}
(W)     add (1|M0) r100.0<1>:ud r26.2<0;1,0>:ud 0x80:ud
(W)     add (1|M0) r101.0<1>:ud r26.2<0;1,0>:ud 0x100:ud
(W)     add (1|M0) r102.0<1>:ud r26.2<0;1,0>:ud 0x180:ud
(W)     add (1|M0) r103.0<1>:ud r26.2<0;1,0>:ud 0x200:ud
(W)     add (1|M0) r104.0<1>:ud r26.2<0;1,0>:ud 0x280:ud
(W)     add (1|M0) r105.0<1>:ud r26.2<0;1,0>:ud 0x300:ud
(W)     add (1|M0) r106.0<1>:ud r26.2<0;1,0>:ud 0x380:ud
// Pair 0 first moves its own tokens 0-15 up to where the mix reads streams 0 and 1.
(W&f0.0) mov (8|M0) r224.0<1>:f r160.0<1;1,0>:f
(W&f0.0) mov (8|M0) r225.0<1>:f r161.0<1;1,0>:f
(W&f0.0) mov (8|M0) r226.0<1>:f r162.0<1;1,0>:f
(W&f0.0) mov (8|M0) r227.0<1>:f r163.0<1;1,0>:f
(W&f0.0) mov (8|M0) r228.0<1>:f r164.0<1;1,0>:f
(W&f0.0) mov (8|M0) r229.0<1>:f r165.0<1;1,0>:f
(W&f0.0) mov (8|M0) r230.0<1>:f r166.0<1;1,0>:f
(W&f0.0) mov (8|M0) r231.0<1>:f r167.0<1;1,0>:f
(W&f0.0) mov (8|M0) r232.0<1>:f r168.0<1;1,0>:f
(W&f0.0) mov (8|M0) r233.0<1>:f r169.0<1;1,0>:f
(W&f0.0) mov (8|M0) r234.0<1>:f r170.0<1;1,0>:f
(W&f0.0) mov (8|M0) r235.0<1>:f r171.0<1;1,0>:f
(W&f0.0) mov (8|M0) r236.0<1>:f r172.0<1;1,0>:f
(W&f0.0) mov (8|M0) r237.0<1>:f r173.0<1;1,0>:f
(W&f0.0) mov (8|M0) r238.0<1>:f r174.0<1;1,0>:f
(W&f0.0) mov (8|M0) r239.0<1>:f r175.0<1;1,0>:f
(W&f0.0) mov (8|M0) r192.0<1>:f r128.0<1;1,0>:f
(W&f0.0) mov (8|M0) r193.0<1>:f r129.0<1;1,0>:f
(W&f0.0) mov (8|M0) r194.0<1>:f r130.0<1;1,0>:f
(W&f0.0) mov (8|M0) r195.0<1>:f r131.0<1;1,0>:f
(W&f0.0) mov (8|M0) r196.0<1>:f r132.0<1;1,0>:f
(W&f0.0) mov (8|M0) r197.0<1>:f r133.0<1;1,0>:f
(W&f0.0) mov (8|M0) r198.0<1>:f r134.0<1;1,0>:f
(W&f0.0) mov (8|M0) r199.0<1>:f r135.0<1;1,0>:f
(W&f0.0) mov (8|M0) r200.0<1>:f r136.0<1;1,0>:f
(W&f0.0) mov (8|M0) r201.0<1>:f r137.0<1;1,0>:f
(W&f0.0) mov (8|M0) r202.0<1>:f r138.0<1;1,0>:f
(W&f0.0) mov (8|M0) r203.0<1>:f r139.0<1;1,0>:f
(W&f0.0) mov (8|M0) r204.0<1>:f r140.0<1;1,0>:f
(W&f0.0) mov (8|M0) r205.0<1>:f r141.0<1;1,0>:f
(W&f0.0) mov (8|M0) r206.0<1>:f r142.0<1;1,0>:f
(W&f0.0) mov (8|M0) r207.0<1>:f r143.0<1;1,0>:f
        sync.nop null {A@1}
(W&f0.0) send.slm (1|M0) r160 r99 null:0 0x0 0x0240E500 {A@1,$10} // load.slm.d32x32t.a32
(W&f0.0) send.slm (1|M0) r164 r100 null:0 0x0 0x0240E500 {A@1,$11} // load.slm.d32x32t.a32
(W&f0.0) send.slm (1|M0) r168 r101 null:0 0x0 0x0240E500 {A@1,$12} // load.slm.d32x32t.a32
(W&f0.0) send.slm (1|M0) r172 r102 null:0 0x0 0x0240E500 {A@1,$13} // load.slm.d32x32t.a32
(W&f0.0) send.slm (1|M0) r128 r103 null:0 0x0 0x0240E500 {A@1,$14} // load.slm.d32x32t.a32
(W&f0.0) send.slm (1|M0) r132 r104 null:0 0x0 0x0240E500 {A@1,$0} // load.slm.d32x32t.a32
(W&f0.0) send.slm (1|M0) r136 r105 null:0 0x0 0x0240E500 {A@1,$1} // load.slm.d32x32t.a32
(W&f0.0) send.slm (1|M0) r140 r106 null:0 0x0 0x0240E500 {A@1,$2} // load.slm.d32x32t.a32
(W&~f0.0) send.slm (1|M0) r240 r99 null:0 0x0 0x0240E500 {A@1,$10} // load.slm.d32x32t.a32
(W&~f0.0) send.slm (1|M0) r244 r100 null:0 0x0 0x0240E500 {A@1,$11} // load.slm.d32x32t.a32
(W&~f0.0) send.slm (1|M0) r248 r101 null:0 0x0 0x0240E500 {A@1,$12} // load.slm.d32x32t.a32
(W&~f0.0) send.slm (1|M0) r252 r102 null:0 0x0 0x0240E500 {A@1,$13} // load.slm.d32x32t.a32
(W&~f0.0) send.slm (1|M0) r208 r103 null:0 0x0 0x0240E500 {A@1,$14} // load.slm.d32x32t.a32
(W&~f0.0) send.slm (1|M0) r212 r104 null:0 0x0 0x0240E500 {A@1,$0} // load.slm.d32x32t.a32
(W&~f0.0) send.slm (1|M0) r216 r105 null:0 0x0 0x0240E500 {A@1,$1} // load.slm.d32x32t.a32
(W&~f0.0) send.slm (1|M0) r220 r106 null:0 0x0 0x0240E500 {A@1,$2} // load.slm.d32x32t.a32
        sync.allwr null
// From here r16.2 and r16.7 are the thread's own first token and live count. Pair 1 has none with 16 or fewer in
// the group, and ends.
(W)     add (1|M0) r26.3<1>:d r16.7<0;1,0>:d -16:w {A@1}
(W)     sel (1|M0) (lt)f0.1 r26.4<1>:ud r16.7<0;1,0>:ud 16:uw
(W&f0.0) mov (1|M0) r16.7<1>:ud r26.4<0;1,0>:ud {I@1}
(W&~f0.0) mov (1|M0) r16.7<1>:d r26.3<0;1,0>:d
(W&~f0.0) add (1|M0) r16.2<1>:d r16.2<0;1,0>:d 16:w {A@1}
(W)     cmp (1|M0) (le)f0.1 null<1>:d r16.7<0;1,0>:d 0:w {I@1}
(W&f0.1) jmpi L24064
Lmix:
// Precompute the 16-channel group offset within an eight-token tile. Each
// native SIMD8 subgroup writes four packed words for the low or high eight.
(W)     and (1|M0) r88.0<1>:ud r5.0<0;1,0>:ud 0x7F0:ud
(W)     and (1|M0) r89.0<1>:ud r5.0<0;1,0>:ud 8:ud
(W)     shl (1|M0) r88.0<1>:ud r88.0<0;1,0>:ud 4:w {I@2}
(W)     shl (1|M0) r89.0<1>:ud r89.0<0;1,0>:ud 1:w {I@2}
(W)     add (1|M0) r90.0<1>:ud r88.0<0;1,0>:ud r89.0<0;1,0>:ud {I@1}
// Stream 0..3 gates start at r224, r192, r160 and r128. Advance the four
// byte offsets together, stopping after the last live token in the tile.
(W)     shl (1|M0)               r5.3<1>:d     r5.5<0;1,0>:d     3:w
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r5.1<1>:d     r5.0<0;1,0>:d     2:w {Compacted}
(W)     add (1|M0)               r5.2<1>:d     r5.0<0;1,0>:d     r5.5<0;1,0>:d
(W)     mov (1|M0)               r7.0<1>:ud    r5.1<0;1,0>:ud {I@2}
(W)     add (1|M0)               r2.0<1>:d     r5.1<0;1,0>:d     r5.3<0;1,0>:d    {$9.src}
(W)     mad (1|M0)               r6.0<1>:d     r5.1<0;0>:d       r5.5<0;0>:d       12:w
(W)     shl (1|M0)               r3.0<1>:d     r5.2<0;1,0>:d     2:w               {Compacted,A@1}
(W)     send.ugm (1|M0)          r12      r7      null:0  a0.0        0x2210C500           {ExBSO,A@4,$10} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r11      r3      null:0  a0.0        0x2210C500           {ExBSO,A@1,$11} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$11.src}
(W)     send.ugm (1|M0)          r3       r2      null:0  a0.0        0x2210C500           {ExBSO,$12} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$12.src}
(W)     send.ugm (1|M0)          r2       r6      null:0  a0.0        0x2210C500           {ExBSO,$13} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        mov (8|M0) r20.0<1>:d 0:w
// Form the first token addresses once. The residual advances by four rows,
// the mixed output by one row and the norms by four floats per token.
(W)     mul (1|M0) acc0.0<1>:d r16.2<0;1,0>:d r5.10<0;1,0>:uw {A@1}
(W)     mach (1|M0) r41.0<1>:d r16.2<0;1,0>:d r5.5<0;1,0>:d
(W)     shl (1|M0) r42.0<1>:d r5.5<0;1,0>:d 2:w
(W)     shl (1|M0) r42.1<1>:d r5.5<0;1,0>:d 4:w
(W)     shl (1|M0) r40.0<1>:d r16.2<0;1,0>:d 4:w
(W)     shl (1|M0) r36.0<1>:d r41.0<0;1,0>:d 4:w {I@4}
(W)     shl (1|M0) r41.0<1>:d r41.0<0;1,0>:d 2:w
(W)     add (1|M0) r36.0<1>:d r36.0<0;1,0>:d r5.1<0;1,0>:d {I@2}
(W)     add (1|M0) r41.0<1>:d r41.0<0;1,0>:d r5.1<0;1,0>:d {I@2}
(W)     add (1|M0) r37.0<1>:d r36.0<0;1,0>:d r42.0<0;1,0>:d {I@1}
(W)     add (1|M0) r38.0<1>:d r37.0<0;1,0>:d r42.0<0;1,0>:d {I@1}
(W)     add (1|M0) r39.0<1>:d r38.0<0;1,0>:d r42.0<0;1,0>:d {I@1}
(W)     mov (1|M0) r43.0<1>:uw 7168:uw
(W)     mov (1|M0) r43.1<1>:uw 6144:uw
(W)     mov (1|M0) r43.2<1>:uw 5120:uw
(W)     mov (1|M0) r43.3<1>:uw 4096:uw
// Pair 1's first token is 16 registers into each stream.
(W&~f0.0) add (4|M0) r43.0<1>:uw r43.0<1;1,0>:uw 512:uw {A@1}
(W)     mov (1|M0) a0.2<1>:ud r6.3<0;1,0>:d
(W)     mov (1|M0) a0.1<1>:ud r6.5<0;1,0>:d
(W)     mov (1|M0) a0.0<1>:ud r6.6<0;1,0>:d
(W)     mov (1|M0) a0.3<1>:ud r6.7<0;1,0>:ud {A@1}
(W)     mov (1|M0) r45.0<1>:f 0xBF317200:f
(W)     mov (1|M0) r45.1<1>:f 0xB5BFBE8E:f
        sync.nop null {$10.dst}
        sync.nop null {$11.dst}
        sync.nop null {$12.dst}
        sync.nop null {$13.dst}
// The first token's rows and norms. Each token loads the next one's as soon as it has read its own.
(W)     send.ugm (1|M0) r31 r36 null:0 a0.2 0x2210C500 {ExBSO,A@1,$14}
(W)     send.ugm (1|M0) r32 r37 null:0 a0.2 0x2210C500 {ExBSO,A@1,$0}
(W)     send.ugm (1|M0) r34 r38 null:0 a0.2 0x2210C500 {ExBSO,A@1,$3}
(W)     send.ugm (1|M0) r33 r39 null:0 a0.2 0x2210C500 {ExBSO,A@1,$1}
(W)     send.ugm (1|M0) r44 r40 null:0 a0.1 0x2210B500 {ExBSO,A@1,$15}
Ltoken:
(W)     mov (4|M0) a0.8<1>:uw r43.0<1;1,0>:uw
        mov (8|M0) r46.0<1>:f r[a0.8]<8;8,1>:f {A@1}
        mov (8|M0) r47.0<1>:f r[a0.9]<8;8,1>:f {A@1}
        mov (8|M0) r48.0<1>:f r[a0.10]<8;8,1>:f {A@1}
        mov (8|M0) r49.0<1>:f r[a0.11]<8;8,1>:f {A@1}
// Preserve the two-part range reduction and the separate exp2 products.
        mul (8|M0) r51.0<1>:f r46.0<1;1,0>:f -1.442695e+00:f {F@4}
        mul (8|M0) r50.0<1>:f r47.0<1;1,0>:f -1.442695e+00:f {F@4}
        mul (8|M0) r53.0<1>:f r48.0<1;1,0>:f -1.442695e+00:f {F@4}
        mul (8|M0) r52.0<1>:f r49.0<1;1,0>:f -1.442695e+00:f {F@4}
        rndz (8|M0) r51.0<1>:f r51.0<1;1,0>:f {Compacted,F@4}
        rndz (8|M0) r50.0<1>:f r50.0<1;1,0>:f {Compacted,F@4}
        rndz (8|M0) r53.0<1>:f r53.0<1;1,0>:f {Compacted,F@4}
        rndz (8|M0) r52.0<1>:f r52.0<1;1,0>:f {Compacted,F@4}
        mad (8|M0) r54.0<1>:f -r46.0<1;0>:f r51.0<1;0>:f r45.0<0>:f {Compacted,F@4}
        mad (8|M0) r55.0<1>:f -r47.0<1;0>:f r50.0<1;0>:f r45.0<0>:f {Compacted,F@4}
        mad (8|M0) r56.0<1>:f -r48.0<1;0>:f r53.0<1;0>:f r45.0<0>:f {Compacted,F@4}
        mad (8|M0) r57.0<1>:f -r49.0<1;0>:f r52.0<1;0>:f r45.0<0>:f {Compacted,F@4}
        mad (8|M0) r54.0<1>:f r54.0<1;0>:f r51.0<1;0>:f r45.1<0>:f {Compacted,F@4}
        mad (8|M0) r55.0<1>:f r55.0<1;0>:f r50.0<1;0>:f r45.1<0>:f {Compacted,F@4}
        mad (8|M0) r56.0<1>:f r56.0<1;0>:f r53.0<1;0>:f r45.1<0>:f {Compacted,F@4}
        mad (8|M0) r57.0<1>:f r57.0<1;0>:f r52.0<1;0>:f r45.1<0>:f {Compacted,F@4}
        mul (8|M0) r54.0<1>:f r54.0<1;1,0>:f 1.442695e+00:f {F@4}
        mul (8|M0) r55.0<1>:f r55.0<1;1,0>:f 1.442695e+00:f {F@4}
        mul (8|M0) r56.0<1>:f r56.0<1;1,0>:f 1.442695e+00:f {F@4}
        mul (8|M0) r57.0<1>:f r57.0<1;1,0>:f 1.442695e+00:f {F@4}
        math.exp (8|M0) r58.0<1>:f r51.0<1;1,0>:f {$4}
        math.exp (8|M0) r59.0<1>:f r50.0<1;1,0>:f {$5}
        math.exp (8|M0) r60.0<1>:f r53.0<1;1,0>:f {$6}
        math.exp (8|M0) r61.0<1>:f r52.0<1;1,0>:f {$7}
        math.exp (8|M0) r62.0<1>:f r54.0<1;1,0>:f {@1,$8}
        math.exp (8|M0) r63.0<1>:f r55.0<1;1,0>:f {@1,$9}
        math.exp (8|M0) r64.0<1>:f r56.0<1;1,0>:f {@1,$10}
        math.exp (8|M0) r65.0<1>:f r57.0<1;1,0>:f {@1,$11}
        sync.nop null {$15.dst}
        mul (8|M0) r66.0<1>:f r31.0<1;1,0>:f r44.0<0;1,0>:f {$14.dst}
        mul (8|M0) r67.0<1>:f r32.0<1;1,0>:f r44.1<0;1,0>:f {$0.dst}
        mul (8|M0) r68.0<1>:f r34.0<1;1,0>:f r44.2<0;1,0>:f {$3.dst}
        mul (8|M0) r69.0<1>:f r33.0<1;1,0>:f r44.3<0;1,0>:f {$1.dst}
(W)     add (1|M0) r42.2<1>:d r20.0<0;1,0>:d 1:w
(W)     add (1|M0) r36.0<1>:d r36.0<0;1,0>:d r42.1<0;1,0>:d
(W)     add (1|M0) r37.0<1>:d r37.0<0;1,0>:d r42.1<0;1,0>:d
(W)     add (1|M0) r38.0<1>:d r38.0<0;1,0>:d r42.1<0;1,0>:d
(W)     add (1|M0) r39.0<1>:d r39.0<0;1,0>:d r42.1<0;1,0>:d
(W)     add (1|M0) r40.0<1>:d r40.0<0;1,0>:d 16:w
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r42.2<0;1,0>:ud r16.7<0;1,0>:ud {I@6}
(W&f0.0) send.ugm (1|M0) r31 r36 null:0 a0.2 0x2210C500 {ExBSO,A@1,$14}
(W&f0.0) send.ugm (1|M0) r32 r37 null:0 a0.2 0x2210C500 {ExBSO,A@1,$0}
(W&f0.0) send.ugm (1|M0) r34 r38 null:0 a0.2 0x2210C500 {ExBSO,A@1,$3}
(W&f0.0) send.ugm (1|M0) r33 r39 null:0 a0.2 0x2210C500 {ExBSO,A@1,$1}
(W&f0.0) send.ugm (1|M0) r44 r40 null:0 a0.1 0x2210B500 {ExBSO,A@1,$15}
        mul (8|M0) r66.0<1>:f r66.0<1;1,0>:f r12.0<1;1,0>:f {Compacted,F@4}
        mul (8|M0) r67.0<1>:f r67.0<1;1,0>:f r11.0<1;1,0>:f {Compacted,F@4}
        mul (8|M0) r68.0<1>:f r68.0<1;1,0>:f r3.0<1;1,0>:f {Compacted,F@4}
        mul (8|M0) r69.0<1>:f r69.0<1;1,0>:f r2.0<1;1,0>:f {Compacted,F@4}
        sync.nop null {$8.dst}
        mul (8|M0) r58.0<1>:f r58.0<1;1,0>:f r62.0<1;1,0>:f {$4.dst}
        sync.nop null {$9.dst}
        mul (8|M0) r59.0<1>:f r59.0<1;1,0>:f r63.0<1;1,0>:f {$5.dst}
        sync.nop null {$10.dst}
        mul (8|M0) r60.0<1>:f r60.0<1;1,0>:f r64.0<1;1,0>:f {$6.dst}
        sync.nop null {$11.dst}
        mul (8|M0) r61.0<1>:f r61.0<1;1,0>:f r65.0<1;1,0>:f {$7.dst}
        add (8|M0) r58.0<1>:f r58.0<1;1,0>:f 1.0:f {Compacted,F@4}
        add (8|M0) r59.0<1>:f r59.0<1;1,0>:f 1.0:f {Compacted,F@4}
        add (8|M0) r60.0<1>:f r60.0<1;1,0>:f 1.0:f {Compacted,F@4}
        add (8|M0) r61.0<1>:f r61.0<1;1,0>:f 1.0:f {Compacted,F@4}
        cmp (8|M0) (gt)f0.0 null<1>:f r46.0<1;1,0>:f 105.0:f
        cmp (8|M0) (gt)f0.1 null<1>:f r47.0<1;1,0>:f 105.0:f
        cmp (8|M0) (gt)f1.0 null<1>:f r48.0<1;1,0>:f 105.0:f
        cmp (8|M0) (gt)f1.1 null<1>:f r49.0<1;1,0>:f 105.0:f
(f0.0) mov (8|M0) r58.0<1>:f 1.0:f
(f0.1) mov (8|M0) r59.0<1>:f 1.0:f
(f1.0) mov (8|M0) r60.0<1>:f 1.0:f
(f1.1) mov (8|M0) r61.0<1>:f 1.0:f
        cmp (8|M0) (lt)f0.0 null<1>:f r46.0<1;1,0>:f -105.0:f
        cmp (8|M0) (lt)f0.1 null<1>:f r47.0<1;1,0>:f -105.0:f
        cmp (8|M0) (lt)f1.0 null<1>:f r48.0<1;1,0>:f -105.0:f
        cmp (8|M0) (lt)f1.1 null<1>:f r49.0<1;1,0>:f -105.0:f
(f0.0) mov (8|M0) r58.0<1>:f inf:f
(f0.1) mov (8|M0) r59.0<1>:f inf:f
(f1.0) mov (8|M0) r60.0<1>:f inf:f
(f1.1) mov (8|M0) r61.0<1>:f inf:f
// 1 + exp(-gate) is at least one for finite gates. Keep the large-divisor
// rescale and the exact quotient for equal operands with a nonzero mantissa.
        sync.nop null {A@1}
        cmp (8|M0) (ge)f0.0 null<1>:ud r58.0<1;1,0>:ud 0x64000000:ud
        cmp (8|M0) (ge)f0.1 null<1>:ud r59.0<1;1,0>:ud 0x64000000:ud
        cmp (8|M0) (ge)f1.0 null<1>:ud r60.0<1;1,0>:ud 0x64000000:ud
        cmp (8|M0) (ge)f1.1 null<1>:ud r61.0<1;1,0>:ud 0x64000000:ud
        mov (8|M0) r70.0<1>:f 1.0:f
        mov (8|M0) r71.0<1>:f 1.0:f
        mov (8|M0) r72.0<1>:f 1.0:f
        mov (8|M0) r73.0<1>:f 1.0:f
(f0.0) mov (8|M0) r70.0<1>:f 0x2F800000:f
(f0.1) mov (8|M0) r71.0<1>:f 0x2F800000:f
(f1.0) mov (8|M0) r72.0<1>:f 0x2F800000:f
(f1.1) mov (8|M0) r73.0<1>:f 0x2F800000:f
        mul (8|M0) r74.0<1>:f r58.0<1;1,0>:f r70.0<1;1,0>:f {Compacted,F@4}
        mul (8|M0) r75.0<1>:f r59.0<1;1,0>:f r71.0<1;1,0>:f {Compacted,F@4}
        mul (8|M0) r76.0<1>:f r60.0<1;1,0>:f r72.0<1;1,0>:f {Compacted,F@4}
        mul (8|M0) r77.0<1>:f r61.0<1;1,0>:f r73.0<1;1,0>:f {Compacted,F@4}
        math.inv (8|M0) r74.0<1>:f r74.0<1;1,0>:f {@1,$4}
        math.inv (8|M0) r75.0<1>:f r75.0<1;1,0>:f {@1,$5}
        math.inv (8|M0) r76.0<1>:f r76.0<1;1,0>:f {@1,$6}
        math.inv (8|M0) r77.0<1>:f r77.0<1;1,0>:f {@1,$7}
        and (8|M0) (ne)f0.0 null<1>:ud r58.0<1;1,0>:ud 0x007FFFFF:ud
        and (8|M0) (ne)f0.1 null<1>:ud r59.0<1;1,0>:ud 0x007FFFFF:ud
        and (8|M0) (ne)f1.0 null<1>:ud r60.0<1;1,0>:ud 0x007FFFFF:ud
        and (8|M0) (ne)f1.1 null<1>:ud r61.0<1;1,0>:ud 0x007FFFFF:ud
(f0.0) cmp (8|M0) (eq)f0.0 null<1>:f r66.0<1;1,0>:f r58.0<1;1,0>:f
(f0.1) cmp (8|M0) (eq)f0.1 null<1>:f r67.0<1;1,0>:f r59.0<1;1,0>:f
(f1.0) cmp (8|M0) (eq)f1.0 null<1>:f r68.0<1;1,0>:f r60.0<1;1,0>:f
(f1.1) cmp (8|M0) (eq)f1.1 null<1>:f r69.0<1;1,0>:f r61.0<1;1,0>:f
        mul (8|M0) r78.0<1>:f r74.0<1;1,0>:f r66.0<1;1,0>:f {$4.dst}
        mul (8|M0) r79.0<1>:f r75.0<1;1,0>:f r67.0<1;1,0>:f {$5.dst}
        mul (8|M0) r80.0<1>:f r76.0<1;1,0>:f r68.0<1;1,0>:f {$6.dst}
        mul (8|M0) r81.0<1>:f r77.0<1;1,0>:f r69.0<1;1,0>:f {$7.dst}
        mul (8|M0) r78.0<1>:f r78.0<1;1,0>:f r70.0<1;1,0>:f {Compacted,F@4}
        mul (8|M0) r79.0<1>:f r79.0<1;1,0>:f r71.0<1;1,0>:f {Compacted,F@4}
        mul (8|M0) r80.0<1>:f r80.0<1;1,0>:f r72.0<1;1,0>:f {Compacted,F@4}
        mul (8|M0) r81.0<1>:f r81.0<1;1,0>:f r73.0<1;1,0>:f {Compacted,F@4}
(f0.0) mov (8|M0) r78.0<1>:f 1.0:f {F@4}
(f0.1) mov (8|M0) r79.0<1>:f 1.0:f {F@4}
(f1.0) mov (8|M0) r80.0<1>:f 1.0:f {F@4}
(f1.1) mov (8|M0) r81.0<1>:f 1.0:f {F@4}
        sync.nop null {A@1}
        add (8|M0) r7.0<1>:f r78.0<1;1,0>:f 0.0:f
        add (8|M0) r20.0<1>:d r20.0<1;1,0>:d 1:w
        add (8|M0) r7.0<1>:f r7.0<1;1,0>:f r79.0<1;1,0>:f {F@1}
        add (8|M0) r7.0<1>:f r7.0<1;1,0>:f r80.0<1;1,0>:f {F@1}
        add (8|M0) r7.0<1>:f r7.0<1;1,0>:f r81.0<1;1,0>:f {F@1}
        cmp (8|M0) (lt)f0.1 null<1>:ud r20.0<1;1,0>:ud r16.7<0;1,0>:ud {I@1}
        mul (8|M0) r7.0<1>:f r7.0<1;1,0>:f 0.25:f {F@1}
(W)     cmp (1|M0) (eq)f1.0 null<1>:ud r126.0<0;1,0>:ud 0x0:ud
(W&f1.0) jmpi LstorePlain {I@1}
// Each SIMD8 lane owns one adjacent channel. Eight FP16 halves form four
// consecutive words; channel/2 selects the word and channel&1 its half.
// Tokens share an eight-token tile with an eight-word per-token stride.
        mov (8|M0) r82.0<1>:hf r7.0<1;1,0>:f {F@1}
        mov (8|M0) r83.0<1>:f r82.0<1;1,0>:hf {F@1}
        add (8|M0) r84.0<1>:f r7.0<1;1,0>:f -r83.0<1;1,0>:f {F@1}
        mov (8|M0) r85.0<1>:hf r84.0<1;1,0>:f {F@1}
// r41 is the original mix destination byte offset, before its loop advance.
// Shift row bits 13..15 into bits 5..7 and higher row bits down by one.
// This advances 32 bytes per token, then starts the next 32 KiB tile.
(W)     shr (1|M0) r86.0<1>:ud r41.0<0;1,0>:ud 8:w
(W)     shr (1|M0) r88.0<1>:ud r41.0<0;1,0>:ud 1:w
(W)     and (1|M0) r86.0<1>:ud r86.0<0;1,0>:ud 0xE0:ud {I@2}
(W)     and (1|M0) r88.0<1>:ud r88.0<0;1,0>:ud 0xFFFF8000:ud {I@2}
(W)     add3 (1|M0) r87.0<1>:d r90.0<0;0>:d r86.0<0;0>:d r88.0<0>:d {I@1}
(W)     send.ugm (1|M0) null r87 r82:1 a0.0 0x2200B504 {ExBSO,A@1,$12}
(W)     send.ugm (1|M0) null r87 r85:1 a0.3 0x2200B504 {ExBSO,$13}
(W)     jmpi LstoreDone
LstorePlain:
// Eight channels of the token, 32 bytes of `mixed`, past the caches.
(W)     send.ugm (1|M0)          null     r41      r7:1    a0.0        0x2202B704           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
LstoreDone:
(W)     add (4|M0) r43.0<1>:uw r43.0<1;1,0>:uw 32:uw
        sync.nop null {$12.src}
        sync.nop null {$13.src}
(W)     add (1|M0) r41.0<1>:d r41.0<0;1,0>:d r42.0<0;1,0>:d
(W&f0.1) jmpi Ltoken
L24048:
        join (8|M0)                          L24064
L24064:
        sync.nop null {$16.dst}
(W)     mov (8|M0)               r240.0<1>:f   r4.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r240    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
