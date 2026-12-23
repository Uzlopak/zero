// log1p-tree-a0 with K loaded a token ahead, in r162..177 and r194..209 by turns: the loop holds two tokens.
// GDN prefill for 16 key heads and 32 value heads, each 128 floats wide.
// Each native SIMD8 subgroup advances 8 adjacent rows and shares both gates, K and Q.
// r32..159 hold the recurrent state. r162..177 hold K and r178..193 hold Q.
// Offset K and Q by two registers to reduce bank conflicts with the state.
// Use byte offsets into the seven surfaces. The step pointer is stateless.
L0:
(W)     mov (8|M0)               r31.0<1>:ud  0x0:ud
(W)     and (1|M0)               r31.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     add (1|M0)               r31.2<1>:ud  r31.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r31    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (2|M0) r4.0<1>:ud r2.6<1;1,0>:ud {$0.dst}
(W)     send.ugm (1|M0) r4 r4 null:0 0x0 0x02109580 {A@1,$1}

// The output byte offset is head*512 + (group_x*16 + subgroup)*32.
// Each SIMD8 lane owns float4 words lane + {0,8,16,24} within a row.
(W)     shl (1|M0) r7.0<1>:ud r0.6<0;1,0>:ud 2:w
(W)     mov (1|M0) r31.0<1>:ud r0.8<0;1,0>:ub {$0.src}
(W)     shl (1|M0) r31.1<1>:ud r0.1<0;1,0>:ud 4:w
(W)     shl (1|M0) r31.2<1>:ud r0.6<0;1,0>:ud 9:w
(W)     add (1|M0) r31.0<1>:ud r31.0<0;1,0>:ud r31.1<0;1,0>:ud {I@2}
(W)     and (1|M0) r31.3<1>:ud r31.2<0;1,0>:ud 0x1e00:ud {I@2}
(W)     shl (1|M0) r31.0<1>:ud r31.0<0;1,0>:ud 5:w {I@2}
        mov (8|M0) r8.0<1>:uw 0x76543210:v
(W)     add (1|M0) r24.0<1>:ud r31.0<0;1,0>:ud r31.2<0;1,0>:ud {I@2}
        shl (8|M0) r9.0<1>:ud r8.0<1;1,0>:uw 4:w {I@2}
(W)     add (1|M0) r25.0<1>:ud r24.0<0;1,0>:ud 16384:w {I@2}
(W)     shl (1|M0) r31.4<1>:ud r24.0<0;1,0>:ud 7:w {I@3}
        add (8|M0) r12.0<1>:ud r9.0<1;1,0>:ud r31.3<0;1,0>:ud {I@3}
        add (8|M0) r16.0<1>:ud r9.0<1;1,0>:ud r31.4<0;1,0>:ud {I@2}
        add (8|M0) r8.0<1>:ud r12.0<1;1,0>:ud 8192:w {I@2}
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r4.1<0;1,0>:ud 0:w {$1.dst}
(W&f0.0) jmpi Ldone
(W)     mov (1|M0) a0.0<1>:ud r3.1<0;1,0>:ud
(W)     send.ugm (1|M0) r6 r7 null:0 a0.0 0x22108500 {ExBSO,A@1,$0}
(W)     mov (1|M0) a0.0<1>:ud r3.2<0;1,0>:ud {A@1}
(W)     send.ugm (1|M0) r5 r7 null:0 a0.0 0x22108500 {ExBSO,A@1,$1}
(W)     mov (1|M0) a0.0<1>:ud r3.4<0;1,0>:ud {A@1}
// Preserve all 32 state addresses in r16..23 and r194..217 for the final stores.
        add (8|M0) r17.0<1>:ud r16.0<1;1,0>:ud 128:w
        add (8|M0) r18.0<1>:ud r16.0<1;1,0>:ud 256:w
        add (8|M0) r19.0<1>:ud r16.0<1;1,0>:ud 384:w
        add (8|M0) r20.0<1>:ud r16.0<1;1,0>:ud 512:w
        add (8|M0) r21.0<1>:ud r16.0<1;1,0>:ud 640:w
        add (8|M0) r22.0<1>:ud r16.0<1;1,0>:ud 768:w
        add (8|M0) r23.0<1>:ud r16.0<1;1,0>:ud 896:w
        add (8|M0) r194.0<1>:ud r16.0<1;1,0>:ud 1024:w
        add (8|M0) r195.0<1>:ud r16.0<1;1,0>:ud 1152:w
        add (8|M0) r196.0<1>:ud r16.0<1;1,0>:ud 1280:w
        add (8|M0) r197.0<1>:ud r16.0<1;1,0>:ud 1408:w
        add (8|M0) r198.0<1>:ud r16.0<1;1,0>:ud 1536:w
        add (8|M0) r199.0<1>:ud r16.0<1;1,0>:ud 1664:w
        add (8|M0) r200.0<1>:ud r16.0<1;1,0>:ud 1792:w
        add (8|M0) r201.0<1>:ud r16.0<1;1,0>:ud 1920:w
        add (8|M0) r202.0<1>:ud r16.0<1;1,0>:ud 2048:w
        add (8|M0) r203.0<1>:ud r16.0<1;1,0>:ud 2176:w
        add (8|M0) r204.0<1>:ud r16.0<1;1,0>:ud 2304:w
        add (8|M0) r205.0<1>:ud r16.0<1;1,0>:ud 2432:w
        add (8|M0) r206.0<1>:ud r16.0<1;1,0>:ud 2560:w
        add (8|M0) r207.0<1>:ud r16.0<1;1,0>:ud 2688:w
        add (8|M0) r208.0<1>:ud r16.0<1;1,0>:ud 2816:w
        add (8|M0) r209.0<1>:ud r16.0<1;1,0>:ud 2944:w
        add (8|M0) r210.0<1>:ud r16.0<1;1,0>:ud 3072:w
        add (8|M0) r211.0<1>:ud r16.0<1;1,0>:ud 3200:w
        add (8|M0) r212.0<1>:ud r16.0<1;1,0>:ud 3328:w
        add (8|M0) r213.0<1>:ud r16.0<1;1,0>:ud 3456:w
        add (8|M0) r214.0<1>:ud r16.0<1;1,0>:ud 3584:w
        add (8|M0) r215.0<1>:ud r16.0<1;1,0>:ud 3712:w
        add (8|M0) r216.0<1>:ud r16.0<1;1,0>:ud 3840:w
        add (8|M0) r217.0<1>:ud r16.0<1;1,0>:ud 3968:w
        add (8|M0) r9.0<1>:ud r8.0<1;1,0>:ud 128:w
        add (8|M0) r10.0<1>:ud r8.0<1;1,0>:ud 256:w
        add (8|M0) r11.0<1>:ud r8.0<1;1,0>:ud 384:w
        add (8|M0) r13.0<1>:ud r12.0<1;1,0>:ud 128:w
        add (8|M0) r14.0<1>:ud r12.0<1;1,0>:ud 256:w
        add (8|M0) r15.0<1>:ud r12.0<1;1,0>:ud 384:w
        sync.nop null {I@1}
        send.ugm (8|M0) r32 r16 null:0 a0.0 0x22403500 {ExBSO,$2}
        send.ugm (8|M0) r36 r17 null:0 a0.0 0x22403500 {ExBSO,$3}
        send.ugm (8|M0) r40 r18 null:0 a0.0 0x22403500 {ExBSO,$4}
        send.ugm (8|M0) r44 r19 null:0 a0.0 0x22403500 {ExBSO,$5}
        send.ugm (8|M0) r48 r20 null:0 a0.0 0x22403500 {ExBSO,$6}
        send.ugm (8|M0) r52 r21 null:0 a0.0 0x22403500 {ExBSO,$7}
        send.ugm (8|M0) r56 r22 null:0 a0.0 0x22403500 {ExBSO,$8}
        send.ugm (8|M0) r60 r23 null:0 a0.0 0x22403500 {ExBSO,$9}
        send.ugm (8|M0) r64 r194 null:0 a0.0 0x22403500 {ExBSO,$10}
        send.ugm (8|M0) r68 r195 null:0 a0.0 0x22403500 {ExBSO,$11}
        send.ugm (8|M0) r72 r196 null:0 a0.0 0x22403500 {ExBSO,$12}
        send.ugm (8|M0) r76 r197 null:0 a0.0 0x22403500 {ExBSO,$13}
        send.ugm (8|M0) r80 r198 null:0 a0.0 0x22403500 {ExBSO,$14}
        send.ugm (8|M0) r84 r199 null:0 a0.0 0x22403500 {ExBSO,$15}
        sync.allwr ($0,$1)
        send.ugm (8|M0) r88 r200 null:0 a0.0 0x22403500 {ExBSO,$0}
        send.ugm (8|M0) r92 r201 null:0 a0.0 0x22403500 {ExBSO,$1}
        sync.allwr ($2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15,$0,$1)
        send.ugm (8|M0) r96 r202 null:0 a0.0 0x22403500 {ExBSO,$2}
        send.ugm (8|M0) r100 r203 null:0 a0.0 0x22403500 {ExBSO,$3}
        send.ugm (8|M0) r104 r204 null:0 a0.0 0x22403500 {ExBSO,$4}
        send.ugm (8|M0) r108 r205 null:0 a0.0 0x22403500 {ExBSO,$5}
        send.ugm (8|M0) r112 r206 null:0 a0.0 0x22403500 {ExBSO,$6}
        send.ugm (8|M0) r116 r207 null:0 a0.0 0x22403500 {ExBSO,$7}
        send.ugm (8|M0) r120 r208 null:0 a0.0 0x22403500 {ExBSO,$8}
        send.ugm (8|M0) r124 r209 null:0 a0.0 0x22403500 {ExBSO,$9}
        send.ugm (8|M0) r128 r210 null:0 a0.0 0x22403500 {ExBSO,$10}
        send.ugm (8|M0) r132 r211 null:0 a0.0 0x22403500 {ExBSO,$11}
        send.ugm (8|M0) r136 r212 null:0 a0.0 0x22403500 {ExBSO,$12}
        send.ugm (8|M0) r140 r213 null:0 a0.0 0x22403500 {ExBSO,$13}
        send.ugm (8|M0) r144 r214 null:0 a0.0 0x22403500 {ExBSO,$14}
        send.ugm (8|M0) r148 r215 null:0 a0.0 0x22403500 {ExBSO,$15}
        send.ugm (8|M0) r152 r216 null:0 a0.0 0x22403500 {ExBSO,$0}
        send.ugm (8|M0) r156 r217 null:0 a0.0 0x22403500 {ExBSO,$1}
        sync.allwr ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)
// Every surface of the loop keeps its own address register.
(W)     mov (1|M0) a0.1<1>:ud r3.5<0;1,0>:ud
(W)     mov (1|M0) a0.2<1>:ud r3.6<0;1,0>:ud
(W)     mov (1|M0) a0.3<1>:ud r3.0<0;1,0>:ud
(W)     mov (1|M0) a0.4<1>:ud r3.3<0;1,0>:ud
        sync.nop null {A@1}

// Fetch the contiguous values together. QKV advances by 8192 floats per token.
// Token 0's K. Each later K loads at the top of the token before it.
        send.ugm (8|M0) r162 r8 null:0 a0.3 0x22403500 {ExBSO,$3}
        send.ugm (8|M0) r166 r9 null:0 a0.3 0x22403500 {ExBSO,$4}
        send.ugm (8|M0) r170 r10 null:0 a0.3 0x22403500 {ExBSO,$5}
        send.ugm (8|M0) r174 r11 null:0 a0.3 0x22403500 {ExBSO,$6}
        sync.allrd ($3,$4,$5,$6)
        add (8|M0) r8.0<1>:ud r8.0<1;1,0>:ud 32768:ud
        add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 32768:ud
        add (8|M0) r10.0<1>:ud r10.0<1;1,0>:ud 32768:ud
        add (8|M0) r11.0<1>:ud r11.0<1;1,0>:ud 32768:ud
Ltoken:
(W)     send.ugm (1|M0) r26 r7 null:0 a0.1 0x22108500 {ExBSO,$0}
(W)     send.ugm (1|M0) r27 r7 null:0 a0.2 0x22108500 {ExBSO,$1}
(W)     send.ugm (1|M0) r28 r25 null:0 a0.3 0x2210C500 {ExBSO,$2}
        send.ugm (8|M0) r178 r12 null:0 a0.3 0x22403500 {ExBSO,$7}
        send.ugm (8|M0) r182 r13 null:0 a0.3 0x22403500 {ExBSO,$8}
        send.ugm (8|M0) r186 r14 null:0 a0.3 0x22403500 {ExBSO,$9}
        send.ugm (8|M0) r190 r15 null:0 a0.3 0x22403500 {ExBSO,$10}
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r4.1<0;1,0>:ud 1:w
(W&f0.0) jmpi Lk0
        send.ugm (8|M0) r194 r8 null:0 a0.3 0x22403500 {ExBSO,$11}
        send.ugm (8|M0) r198 r9 null:0 a0.3 0x22403500 {ExBSO,$12}
        send.ugm (8|M0) r202 r10 null:0 a0.3 0x22403500 {ExBSO,$14}
        send.ugm (8|M0) r206 r11 null:0 a0.3 0x22403500 {ExBSO,$15}
Lk0:
        sync.allrd ($0,$1,$2,$7,$8,$9,$10,$11,$12,$14,$15)
(W)     add (1|M0) r7.0<1>:ud r7.0<0;1,0>:ud 128:w
(W)     add (1|M0) r25.0<1>:ud r25.0<0;1,0>:ud 32768:ud
        add (8|M0) r8.0<1>:ud r8.0<1;1,0>:ud 32768:ud
        add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 32768:ud
        add (8|M0) r10.0<1>:ud r10.0<1;1,0>:ud 32768:ud
        add (8|M0) r11.0<1>:ud r11.0<1;1,0>:ud 32768:ud
        add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud 32768:ud
        add (8|M0) r13.0<1>:ud r13.0<1;1,0>:ud 32768:ud
        add (8|M0) r14.0<1>:ud r14.0<1;1,0>:ud 32768:ud
        add (8|M0) r15.0<1>:ud r15.0<1;1,0>:ud 32768:ud

// Share the sigmoid and decay across all rows, including the strict
// softplus threshold and the original log2/exp2 conversion constants.
(W)     add (1|M0) r31.0<1>:f r26.0<0;1,0>:f r6.0<0;1,0>:f {$0.dst}
(W)     mul (1|M0) r1.0<1>:f r27.0<0;1,0>:f -1.442695e+00:f {$1.dst}
(W)     cmp (1|M0) (gt)f0.0 null<1>:f r31.0<0;1,0>:f 20.0:f {F@2}
(W)     math.exp (1|M0) r2.0<1>:f r1.0<0;1,0>:f {@2,$0}
// Nothing reads the decay before the first dot product is reduced, so the rest of the gates runs between its
// instructions. Above 20 the softplus is the biased input: selected at the end instead of a jump.
(W)     mul (1|M0) r26.0<1>:f r31.0<0;1,0>:f 1.442695e+00:f
(W)     math.exp (1|M0) r27.0<1>:f r26.0<0;1,0>:f {@1,$1}

// acc0..7 each track one row in the original float4 order (1, 0, 2, 3 from w to x).
        sync.allwr ($3,$4,$5,$6)
        mul (8|M0) acc0.0<1>:f r39.0<1;1,0>:f r169.0<1;1,0>:f
        mul (8|M0) acc1.0<1>:f r55.0<1;1,0>:f r169.0<1;1,0>:f
        mul (8|M0) acc2.0<1>:f r71.0<1;1,0>:f r169.0<1;1,0>:f
        mul (8|M0) acc3.0<1>:f r87.0<1;1,0>:f r169.0<1;1,0>:f
        mul (8|M0) acc4.0<1>:f r103.0<1;1,0>:f r169.0<1;1,0>:f
        mul (8|M0) acc5.0<1>:f r119.0<1;1,0>:f r169.0<1;1,0>:f
        mul (8|M0) acc6.0<1>:f r135.0<1;1,0>:f r169.0<1;1,0>:f
        mul (8|M0) acc7.0<1>:f r151.0<1;1,0>:f r169.0<1;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r168.0<1;0>:f r38.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r168.0<1;0>:f r54.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r168.0<1;0>:f r70.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r168.0<1;0>:f r86.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r168.0<1;0>:f r102.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r168.0<1;0>:f r118.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r168.0<1;0>:f r134.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r168.0<1;0>:f r150.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r167.0<1;0>:f r37.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r167.0<1;0>:f r53.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r167.0<1;0>:f r69.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r167.0<1;0>:f r85.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r167.0<1;0>:f r101.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r167.0<1;0>:f r117.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r167.0<1;0>:f r133.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r167.0<1;0>:f r149.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r166.0<1;0>:f r36.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r166.0<1;0>:f r52.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r166.0<1;0>:f r68.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r166.0<1;0>:f r84.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r166.0<1;0>:f r100.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r166.0<1;0>:f r116.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r166.0<1;0>:f r132.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r166.0<1;0>:f r148.0<1>:f
// w = 1 + e, its log, and beside it 1 / (w - 1); the sigmoid's reciprocal.
(W)     add (1|M0) r160.0<1>:f r27.0<0;1,0>:f 1.0:f {$1.dst}
(W)     add (1|M0) r220.0<1>:f r2.0<0;1,0>:f 1.0:f {$0.dst}
(W)     add (1|M0) r218.0<1>:f r160.0<0;1,0>:f -1.0:f {F@2}
(W)     math.log (1|M0) r161.0<1>:f r160.0<0;1,0>:f {@3,$13}
(W)     math.inv (1|M0) r29.0<1>:f r220.0<0;1,0>:f {@2,$1}
(W)     cmp (1|M0) (eq)f1.0 null<1>:f r218.0<0;1,0>:f 0.0:f {F@1}
(W)     math.inv (1|M0) r219.0<1>:f r218.0<0;1,0>:f {@2,$0}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r165.0<1;0>:f r35.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r165.0<1;0>:f r51.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r165.0<1;0>:f r67.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r165.0<1;0>:f r83.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r165.0<1;0>:f r99.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r165.0<1;0>:f r115.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r165.0<1;0>:f r131.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r165.0<1;0>:f r147.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r164.0<1;0>:f r34.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r164.0<1;0>:f r50.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r164.0<1;0>:f r66.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r164.0<1;0>:f r82.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r164.0<1;0>:f r98.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r164.0<1;0>:f r114.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r164.0<1;0>:f r130.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r164.0<1;0>:f r146.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r163.0<1;0>:f r33.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r163.0<1;0>:f r49.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r163.0<1;0>:f r65.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r163.0<1;0>:f r81.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r163.0<1;0>:f r97.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r163.0<1;0>:f r113.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r163.0<1;0>:f r129.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r163.0<1;0>:f r145.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r162.0<1;0>:f r32.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r162.0<1;0>:f r48.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r162.0<1;0>:f r64.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r162.0<1;0>:f r80.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r162.0<1;0>:f r96.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r162.0<1;0>:f r112.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r162.0<1;0>:f r128.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r162.0<1;0>:f r144.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r173.0<1;0>:f r43.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r173.0<1;0>:f r59.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r173.0<1;0>:f r75.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r173.0<1;0>:f r91.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r173.0<1;0>:f r107.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r173.0<1;0>:f r123.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r173.0<1;0>:f r139.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r173.0<1;0>:f r155.0<1>:f
// log1p(e) = log(w) * e / (w - 1): the digits lost in 1 + e cancel. e itself where w is 1.
(W)     mul (1|M0) r221.0<1>:f r161.0<0;1,0>:f r27.0<0;1,0>:f {$13.dst}
        sync.nop null {$0.dst}
(W)     mul (1|M0) r221.0<1>:f r221.0<0;1,0>:f r219.0<0;1,0>:f {F@1}
(W&f1.0) mov (1|M0) r221.0<1>:f r27.0<0;1,0>:f {F@1}
(W)     mul (1|M0) r221.0<1>:f r221.0<0;1,0>:f 6.931472e-01:f {F@1}
(W&f0.0) mov (1|M0) r221.0<1>:f r31.0<0;1,0>:f {F@1}
(W)     mul (1|M0) r221.0<1>:f r221.0<0;1,0>:f 1.442695e+00:f {F@1}
(W)     mul (1|M0) r221.0<1>:f r221.0<0;1,0>:f r5.0<0;1,0>:f {F@1}
(W)     math.exp (1|M0) r30.0<1>:f r221.0<0;1,0>:f {@1,$13}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r172.0<1;0>:f r42.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r172.0<1;0>:f r58.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r172.0<1;0>:f r74.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r172.0<1;0>:f r90.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r172.0<1;0>:f r106.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r172.0<1;0>:f r122.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r172.0<1;0>:f r138.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r172.0<1;0>:f r154.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r171.0<1;0>:f r41.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r171.0<1;0>:f r57.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r171.0<1;0>:f r73.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r171.0<1;0>:f r89.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r171.0<1;0>:f r105.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r171.0<1;0>:f r121.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r171.0<1;0>:f r137.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r171.0<1;0>:f r153.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r170.0<1;0>:f r40.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r170.0<1;0>:f r56.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r170.0<1;0>:f r72.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r170.0<1;0>:f r88.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r170.0<1;0>:f r104.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r170.0<1;0>:f r120.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r170.0<1;0>:f r136.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r170.0<1;0>:f r152.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r177.0<1;0>:f r47.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r177.0<1;0>:f r63.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r177.0<1;0>:f r79.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r177.0<1;0>:f r95.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r177.0<1;0>:f r111.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r177.0<1;0>:f r127.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r177.0<1;0>:f r143.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r177.0<1;0>:f r159.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r176.0<1;0>:f r46.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r176.0<1;0>:f r62.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r176.0<1;0>:f r78.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r176.0<1;0>:f r94.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r176.0<1;0>:f r110.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r176.0<1;0>:f r126.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r176.0<1;0>:f r142.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r176.0<1;0>:f r158.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r175.0<1;0>:f r45.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r175.0<1;0>:f r61.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r175.0<1;0>:f r77.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r175.0<1;0>:f r93.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r175.0<1;0>:f r109.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r175.0<1;0>:f r125.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r175.0<1;0>:f r141.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r175.0<1;0>:f r157.0<1>:f
        mad (8|M0) r224.0<1>:f acc0.0<1;0>:f r174.0<1;0>:f r44.0<1>:f
        mad (8|M0) r225.0<1>:f acc1.0<1;0>:f r174.0<1;0>:f r60.0<1>:f
        mad (8|M0) r226.0<1>:f acc2.0<1;0>:f r174.0<1;0>:f r76.0<1>:f
        mad (8|M0) r227.0<1>:f acc3.0<1;0>:f r174.0<1;0>:f r92.0<1>:f
        mad (8|M0) r228.0<1>:f acc4.0<1;0>:f r174.0<1;0>:f r108.0<1>:f
        mad (8|M0) r229.0<1>:f acc5.0<1;0>:f r174.0<1;0>:f r124.0<1>:f
        mad (8|M0) r230.0<1>:f acc6.0<1;0>:f r174.0<1;0>:f r140.0<1>:f
        mad (8|M0) r231.0<1>:f acc7.0<1;0>:f r174.0<1;0>:f r156.0<1>:f
// Gather even and odd lanes as raw words before each FP32 pairwise add.
// The three stages reduce eight lane sums per row to one vector of eight results.
        mov (8|M0) r241.0<1>:ud r224.1<2;1,0>:ud {F@7}
        mov (8|M0) r242.0<1>:ud r224.0<2;1,0>:ud
        mov (8|M0) r243.0<1>:ud r226.1<2;1,0>:ud {F@5}
        mov (8|M0) r244.0<1>:ud r226.0<2;1,0>:ud
        mov (8|M0) r245.0<1>:ud r228.1<2;1,0>:ud {F@3}
        mov (8|M0) r246.0<1>:ud r228.0<2;1,0>:ud
        mov (8|M0) r247.0<1>:ud r230.1<2;1,0>:ud {F@1}
        mov (8|M0) r248.0<1>:ud r230.0<2;1,0>:ud
        add (8|M0) r232.0<1>:f r242.0<1;1,0>:f r241.0<1;1,0>:f {I@7}
        add (8|M0) r233.0<1>:f r244.0<1;1,0>:f r243.0<1;1,0>:f {I@5}
        add (8|M0) r234.0<1>:f r246.0<1;1,0>:f r245.0<1;1,0>:f {I@3}
        add (8|M0) r235.0<1>:f r248.0<1;1,0>:f r247.0<1;1,0>:f {I@1}
        mov (8|M0) r241.0<1>:ud r232.1<2;1,0>:ud {F@3}
        mov (8|M0) r242.0<1>:ud r232.0<2;1,0>:ud
        mov (8|M0) r243.0<1>:ud r234.1<2;1,0>:ud {F@1}
        mov (8|M0) r244.0<1>:ud r234.0<2;1,0>:ud
        add (8|M0) r236.0<1>:f r242.0<1;1,0>:f r241.0<1;1,0>:f {I@3}
        add (8|M0) r237.0<1>:f r244.0<1;1,0>:f r243.0<1;1,0>:f {I@1}
        mov (8|M0) r241.0<1>:ud r236.1<2;1,0>:ud {F@1}
        mov (8|M0) r242.0<1>:ud r236.0<2;1,0>:ud
        add (8|M0) r1.0<1>:f r242.0<1;1,0>:f r241.0<1;1,0>:f {I@1}

// Round state * decay before the fused update.
        sync.allwr ($2,$1,$13)
        mad (8|M0) r2.0<1>:f r28.0<1;0>:f r1.0<1;0>:f -r30.0<0>:f {F@1}
(W)     mul (8|M0) r26.0<1>:f r2.0<1;1,0>:f r29.0<0;1,0>:f {F@1}
        mul (8|M0) acc0.0<1>:f r32.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r33.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r34.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r35.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r36.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r37.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r38.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r39.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r32.0<1>:f acc0.0<1;0>:f r162.0<1;0>:f r26.0<0>:f {F@1}
        mad (8|M0) r33.0<1>:f acc1.0<1;0>:f r163.0<1;0>:f r26.0<0>:f
        mad (8|M0) r34.0<1>:f acc2.0<1;0>:f r164.0<1;0>:f r26.0<0>:f
        mad (8|M0) r35.0<1>:f acc3.0<1;0>:f r165.0<1;0>:f r26.0<0>:f
        mad (8|M0) r36.0<1>:f acc4.0<1;0>:f r166.0<1;0>:f r26.0<0>:f
        mad (8|M0) r37.0<1>:f acc5.0<1;0>:f r167.0<1;0>:f r26.0<0>:f
        mad (8|M0) r38.0<1>:f acc6.0<1;0>:f r168.0<1;0>:f r26.0<0>:f
        mad (8|M0) r39.0<1>:f acc7.0<1;0>:f r169.0<1;0>:f r26.0<0>:f
        mul (8|M0) acc0.0<1>:f r40.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r41.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r42.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r43.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r44.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r45.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r46.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r40.0<1>:f acc0.0<1;0>:f r170.0<1;0>:f r26.0<0>:f
        mad (8|M0) r41.0<1>:f acc1.0<1;0>:f r171.0<1;0>:f r26.0<0>:f
        mad (8|M0) r42.0<1>:f acc2.0<1;0>:f r172.0<1;0>:f r26.0<0>:f
        mad (8|M0) r43.0<1>:f acc3.0<1;0>:f r173.0<1;0>:f r26.0<0>:f
        mad (8|M0) r44.0<1>:f acc4.0<1;0>:f r174.0<1;0>:f r26.0<0>:f
        mad (8|M0) r45.0<1>:f acc5.0<1;0>:f r175.0<1;0>:f r26.0<0>:f
        mad (8|M0) r46.0<1>:f acc6.0<1;0>:f r176.0<1;0>:f r26.0<0>:f
        mad (8|M0) r47.0<1>:f acc7.0<1;0>:f r177.0<1;0>:f r26.0<0>:f
        mul (8|M0) acc0.0<1>:f r48.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r49.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r50.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r51.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r52.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r53.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r54.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r55.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r48.0<1>:f acc0.0<1;0>:f r162.0<1;0>:f r26.1<0>:f
        mad (8|M0) r49.0<1>:f acc1.0<1;0>:f r163.0<1;0>:f r26.1<0>:f
        mad (8|M0) r50.0<1>:f acc2.0<1;0>:f r164.0<1;0>:f r26.1<0>:f
        mad (8|M0) r51.0<1>:f acc3.0<1;0>:f r165.0<1;0>:f r26.1<0>:f
        mad (8|M0) r52.0<1>:f acc4.0<1;0>:f r166.0<1;0>:f r26.1<0>:f
        mad (8|M0) r53.0<1>:f acc5.0<1;0>:f r167.0<1;0>:f r26.1<0>:f
        mad (8|M0) r54.0<1>:f acc6.0<1;0>:f r168.0<1;0>:f r26.1<0>:f
        mad (8|M0) r55.0<1>:f acc7.0<1;0>:f r169.0<1;0>:f r26.1<0>:f
        mul (8|M0) acc0.0<1>:f r56.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r57.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r58.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r59.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r60.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r61.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r62.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r63.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r56.0<1>:f acc0.0<1;0>:f r170.0<1;0>:f r26.1<0>:f
        mad (8|M0) r57.0<1>:f acc1.0<1;0>:f r171.0<1;0>:f r26.1<0>:f
        mad (8|M0) r58.0<1>:f acc2.0<1;0>:f r172.0<1;0>:f r26.1<0>:f
        mad (8|M0) r59.0<1>:f acc3.0<1;0>:f r173.0<1;0>:f r26.1<0>:f
        mad (8|M0) r60.0<1>:f acc4.0<1;0>:f r174.0<1;0>:f r26.1<0>:f
        mad (8|M0) r61.0<1>:f acc5.0<1;0>:f r175.0<1;0>:f r26.1<0>:f
        mad (8|M0) r62.0<1>:f acc6.0<1;0>:f r176.0<1;0>:f r26.1<0>:f
        mad (8|M0) r63.0<1>:f acc7.0<1;0>:f r177.0<1;0>:f r26.1<0>:f
        mul (8|M0) acc0.0<1>:f r64.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r65.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r66.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r67.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r68.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r69.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r70.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r71.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r64.0<1>:f acc0.0<1;0>:f r162.0<1;0>:f r26.2<0>:f
        mad (8|M0) r65.0<1>:f acc1.0<1;0>:f r163.0<1;0>:f r26.2<0>:f
        mad (8|M0) r66.0<1>:f acc2.0<1;0>:f r164.0<1;0>:f r26.2<0>:f
        mad (8|M0) r67.0<1>:f acc3.0<1;0>:f r165.0<1;0>:f r26.2<0>:f
        mad (8|M0) r68.0<1>:f acc4.0<1;0>:f r166.0<1;0>:f r26.2<0>:f
        mad (8|M0) r69.0<1>:f acc5.0<1;0>:f r167.0<1;0>:f r26.2<0>:f
        mad (8|M0) r70.0<1>:f acc6.0<1;0>:f r168.0<1;0>:f r26.2<0>:f
        mad (8|M0) r71.0<1>:f acc7.0<1;0>:f r169.0<1;0>:f r26.2<0>:f
        mul (8|M0) acc0.0<1>:f r72.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r73.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r74.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r75.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r76.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r77.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r78.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r79.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r72.0<1>:f acc0.0<1;0>:f r170.0<1;0>:f r26.2<0>:f
        mad (8|M0) r73.0<1>:f acc1.0<1;0>:f r171.0<1;0>:f r26.2<0>:f
        mad (8|M0) r74.0<1>:f acc2.0<1;0>:f r172.0<1;0>:f r26.2<0>:f
        mad (8|M0) r75.0<1>:f acc3.0<1;0>:f r173.0<1;0>:f r26.2<0>:f
        mad (8|M0) r76.0<1>:f acc4.0<1;0>:f r174.0<1;0>:f r26.2<0>:f
        mad (8|M0) r77.0<1>:f acc5.0<1;0>:f r175.0<1;0>:f r26.2<0>:f
        mad (8|M0) r78.0<1>:f acc6.0<1;0>:f r176.0<1;0>:f r26.2<0>:f
        mad (8|M0) r79.0<1>:f acc7.0<1;0>:f r177.0<1;0>:f r26.2<0>:f
        mul (8|M0) acc0.0<1>:f r80.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r81.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r82.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r83.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r84.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r85.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r86.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r87.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r80.0<1>:f acc0.0<1;0>:f r162.0<1;0>:f r26.3<0>:f
        mad (8|M0) r81.0<1>:f acc1.0<1;0>:f r163.0<1;0>:f r26.3<0>:f
        mad (8|M0) r82.0<1>:f acc2.0<1;0>:f r164.0<1;0>:f r26.3<0>:f
        mad (8|M0) r83.0<1>:f acc3.0<1;0>:f r165.0<1;0>:f r26.3<0>:f
        mad (8|M0) r84.0<1>:f acc4.0<1;0>:f r166.0<1;0>:f r26.3<0>:f
        mad (8|M0) r85.0<1>:f acc5.0<1;0>:f r167.0<1;0>:f r26.3<0>:f
        mad (8|M0) r86.0<1>:f acc6.0<1;0>:f r168.0<1;0>:f r26.3<0>:f
        mad (8|M0) r87.0<1>:f acc7.0<1;0>:f r169.0<1;0>:f r26.3<0>:f
        mul (8|M0) acc0.0<1>:f r88.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r89.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r90.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r91.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r92.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r93.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r94.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r95.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r88.0<1>:f acc0.0<1;0>:f r170.0<1;0>:f r26.3<0>:f
        mad (8|M0) r89.0<1>:f acc1.0<1;0>:f r171.0<1;0>:f r26.3<0>:f
        mad (8|M0) r90.0<1>:f acc2.0<1;0>:f r172.0<1;0>:f r26.3<0>:f
        mad (8|M0) r91.0<1>:f acc3.0<1;0>:f r173.0<1;0>:f r26.3<0>:f
        mad (8|M0) r92.0<1>:f acc4.0<1;0>:f r174.0<1;0>:f r26.3<0>:f
        mad (8|M0) r93.0<1>:f acc5.0<1;0>:f r175.0<1;0>:f r26.3<0>:f
        mad (8|M0) r94.0<1>:f acc6.0<1;0>:f r176.0<1;0>:f r26.3<0>:f
        mad (8|M0) r95.0<1>:f acc7.0<1;0>:f r177.0<1;0>:f r26.3<0>:f
        mul (8|M0) acc0.0<1>:f r96.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r97.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r98.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r99.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r100.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r101.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r102.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r103.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r96.0<1>:f acc0.0<1;0>:f r162.0<1;0>:f r26.4<0>:f
        mad (8|M0) r97.0<1>:f acc1.0<1;0>:f r163.0<1;0>:f r26.4<0>:f
        mad (8|M0) r98.0<1>:f acc2.0<1;0>:f r164.0<1;0>:f r26.4<0>:f
        mad (8|M0) r99.0<1>:f acc3.0<1;0>:f r165.0<1;0>:f r26.4<0>:f
        mad (8|M0) r100.0<1>:f acc4.0<1;0>:f r166.0<1;0>:f r26.4<0>:f
        mad (8|M0) r101.0<1>:f acc5.0<1;0>:f r167.0<1;0>:f r26.4<0>:f
        mad (8|M0) r102.0<1>:f acc6.0<1;0>:f r168.0<1;0>:f r26.4<0>:f
        mad (8|M0) r103.0<1>:f acc7.0<1;0>:f r169.0<1;0>:f r26.4<0>:f
        mul (8|M0) acc0.0<1>:f r104.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r105.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r106.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r107.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r108.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r109.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r110.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r111.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r104.0<1>:f acc0.0<1;0>:f r170.0<1;0>:f r26.4<0>:f
        mad (8|M0) r105.0<1>:f acc1.0<1;0>:f r171.0<1;0>:f r26.4<0>:f
        mad (8|M0) r106.0<1>:f acc2.0<1;0>:f r172.0<1;0>:f r26.4<0>:f
        mad (8|M0) r107.0<1>:f acc3.0<1;0>:f r173.0<1;0>:f r26.4<0>:f
        mad (8|M0) r108.0<1>:f acc4.0<1;0>:f r174.0<1;0>:f r26.4<0>:f
        mad (8|M0) r109.0<1>:f acc5.0<1;0>:f r175.0<1;0>:f r26.4<0>:f
        mad (8|M0) r110.0<1>:f acc6.0<1;0>:f r176.0<1;0>:f r26.4<0>:f
        mad (8|M0) r111.0<1>:f acc7.0<1;0>:f r177.0<1;0>:f r26.4<0>:f
        mul (8|M0) acc0.0<1>:f r112.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r113.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r114.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r115.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r116.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r117.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r118.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r119.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r112.0<1>:f acc0.0<1;0>:f r162.0<1;0>:f r26.5<0>:f
        mad (8|M0) r113.0<1>:f acc1.0<1;0>:f r163.0<1;0>:f r26.5<0>:f
        mad (8|M0) r114.0<1>:f acc2.0<1;0>:f r164.0<1;0>:f r26.5<0>:f
        mad (8|M0) r115.0<1>:f acc3.0<1;0>:f r165.0<1;0>:f r26.5<0>:f
        mad (8|M0) r116.0<1>:f acc4.0<1;0>:f r166.0<1;0>:f r26.5<0>:f
        mad (8|M0) r117.0<1>:f acc5.0<1;0>:f r167.0<1;0>:f r26.5<0>:f
        mad (8|M0) r118.0<1>:f acc6.0<1;0>:f r168.0<1;0>:f r26.5<0>:f
        mad (8|M0) r119.0<1>:f acc7.0<1;0>:f r169.0<1;0>:f r26.5<0>:f
        mul (8|M0) acc0.0<1>:f r120.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r121.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r122.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r123.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r124.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r125.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r126.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r127.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r120.0<1>:f acc0.0<1;0>:f r170.0<1;0>:f r26.5<0>:f
        mad (8|M0) r121.0<1>:f acc1.0<1;0>:f r171.0<1;0>:f r26.5<0>:f
        mad (8|M0) r122.0<1>:f acc2.0<1;0>:f r172.0<1;0>:f r26.5<0>:f
        mad (8|M0) r123.0<1>:f acc3.0<1;0>:f r173.0<1;0>:f r26.5<0>:f
        mad (8|M0) r124.0<1>:f acc4.0<1;0>:f r174.0<1;0>:f r26.5<0>:f
        mad (8|M0) r125.0<1>:f acc5.0<1;0>:f r175.0<1;0>:f r26.5<0>:f
        mad (8|M0) r126.0<1>:f acc6.0<1;0>:f r176.0<1;0>:f r26.5<0>:f
        mad (8|M0) r127.0<1>:f acc7.0<1;0>:f r177.0<1;0>:f r26.5<0>:f
        mul (8|M0) acc0.0<1>:f r128.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r129.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r130.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r131.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r132.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r133.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r134.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r135.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r128.0<1>:f acc0.0<1;0>:f r162.0<1;0>:f r26.6<0>:f
        mad (8|M0) r129.0<1>:f acc1.0<1;0>:f r163.0<1;0>:f r26.6<0>:f
        mad (8|M0) r130.0<1>:f acc2.0<1;0>:f r164.0<1;0>:f r26.6<0>:f
        mad (8|M0) r131.0<1>:f acc3.0<1;0>:f r165.0<1;0>:f r26.6<0>:f
        mad (8|M0) r132.0<1>:f acc4.0<1;0>:f r166.0<1;0>:f r26.6<0>:f
        mad (8|M0) r133.0<1>:f acc5.0<1;0>:f r167.0<1;0>:f r26.6<0>:f
        mad (8|M0) r134.0<1>:f acc6.0<1;0>:f r168.0<1;0>:f r26.6<0>:f
        mad (8|M0) r135.0<1>:f acc7.0<1;0>:f r169.0<1;0>:f r26.6<0>:f
        mul (8|M0) acc0.0<1>:f r136.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r137.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r138.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r139.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r140.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r141.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r142.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r143.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r136.0<1>:f acc0.0<1;0>:f r170.0<1;0>:f r26.6<0>:f
        mad (8|M0) r137.0<1>:f acc1.0<1;0>:f r171.0<1;0>:f r26.6<0>:f
        mad (8|M0) r138.0<1>:f acc2.0<1;0>:f r172.0<1;0>:f r26.6<0>:f
        mad (8|M0) r139.0<1>:f acc3.0<1;0>:f r173.0<1;0>:f r26.6<0>:f
        mad (8|M0) r140.0<1>:f acc4.0<1;0>:f r174.0<1;0>:f r26.6<0>:f
        mad (8|M0) r141.0<1>:f acc5.0<1;0>:f r175.0<1;0>:f r26.6<0>:f
        mad (8|M0) r142.0<1>:f acc6.0<1;0>:f r176.0<1;0>:f r26.6<0>:f
        mad (8|M0) r143.0<1>:f acc7.0<1;0>:f r177.0<1;0>:f r26.6<0>:f
        mul (8|M0) acc0.0<1>:f r144.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r145.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r146.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r147.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r148.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r149.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r150.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r151.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r144.0<1>:f acc0.0<1;0>:f r162.0<1;0>:f r26.7<0>:f
        mad (8|M0) r145.0<1>:f acc1.0<1;0>:f r163.0<1;0>:f r26.7<0>:f
        mad (8|M0) r146.0<1>:f acc2.0<1;0>:f r164.0<1;0>:f r26.7<0>:f
        mad (8|M0) r147.0<1>:f acc3.0<1;0>:f r165.0<1;0>:f r26.7<0>:f
        mad (8|M0) r148.0<1>:f acc4.0<1;0>:f r166.0<1;0>:f r26.7<0>:f
        mad (8|M0) r149.0<1>:f acc5.0<1;0>:f r167.0<1;0>:f r26.7<0>:f
        mad (8|M0) r150.0<1>:f acc6.0<1;0>:f r168.0<1;0>:f r26.7<0>:f
        mad (8|M0) r151.0<1>:f acc7.0<1;0>:f r169.0<1;0>:f r26.7<0>:f
        mul (8|M0) acc0.0<1>:f r152.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r153.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r154.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r155.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r156.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r157.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r158.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r159.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r152.0<1>:f acc0.0<1;0>:f r170.0<1;0>:f r26.7<0>:f
        mad (8|M0) r153.0<1>:f acc1.0<1;0>:f r171.0<1;0>:f r26.7<0>:f
        mad (8|M0) r154.0<1>:f acc2.0<1;0>:f r172.0<1;0>:f r26.7<0>:f
        mad (8|M0) r155.0<1>:f acc3.0<1;0>:f r173.0<1;0>:f r26.7<0>:f
        mad (8|M0) r156.0<1>:f acc4.0<1;0>:f r174.0<1;0>:f r26.7<0>:f
        mad (8|M0) r157.0<1>:f acc5.0<1;0>:f r175.0<1;0>:f r26.7<0>:f
        mad (8|M0) r158.0<1>:f acc6.0<1;0>:f r176.0<1;0>:f r26.7<0>:f
        mad (8|M0) r159.0<1>:f acc7.0<1;0>:f r177.0<1;0>:f r26.7<0>:f

// Apply the same dot product order to the updated rows and the query.
        sync.allwr ($7,$8,$9,$10)
        sync.nop null {F@1}
        mul (8|M0) acc0.0<1>:f r39.0<1;1,0>:f r185.0<1;1,0>:f
        mul (8|M0) acc1.0<1>:f r55.0<1;1,0>:f r185.0<1;1,0>:f
        mul (8|M0) acc2.0<1>:f r71.0<1;1,0>:f r185.0<1;1,0>:f
        mul (8|M0) acc3.0<1>:f r87.0<1;1,0>:f r185.0<1;1,0>:f
        mul (8|M0) acc4.0<1>:f r103.0<1;1,0>:f r185.0<1;1,0>:f
        mul (8|M0) acc5.0<1>:f r119.0<1;1,0>:f r185.0<1;1,0>:f
        mul (8|M0) acc6.0<1>:f r135.0<1;1,0>:f r185.0<1;1,0>:f
        mul (8|M0) acc7.0<1>:f r151.0<1;1,0>:f r185.0<1;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r184.0<1;0>:f r38.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r184.0<1;0>:f r54.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r184.0<1;0>:f r70.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r184.0<1;0>:f r86.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r184.0<1;0>:f r102.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r184.0<1;0>:f r118.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r184.0<1;0>:f r134.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r184.0<1;0>:f r150.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r183.0<1;0>:f r37.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r183.0<1;0>:f r53.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r183.0<1;0>:f r69.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r183.0<1;0>:f r85.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r183.0<1;0>:f r101.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r183.0<1;0>:f r117.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r183.0<1;0>:f r133.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r183.0<1;0>:f r149.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r182.0<1;0>:f r36.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r182.0<1;0>:f r52.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r182.0<1;0>:f r68.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r182.0<1;0>:f r84.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r182.0<1;0>:f r100.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r182.0<1;0>:f r116.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r182.0<1;0>:f r132.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r182.0<1;0>:f r148.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r181.0<1;0>:f r35.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r181.0<1;0>:f r51.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r181.0<1;0>:f r67.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r181.0<1;0>:f r83.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r181.0<1;0>:f r99.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r181.0<1;0>:f r115.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r181.0<1;0>:f r131.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r181.0<1;0>:f r147.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r180.0<1;0>:f r34.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r180.0<1;0>:f r50.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r180.0<1;0>:f r66.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r180.0<1;0>:f r82.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r180.0<1;0>:f r98.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r180.0<1;0>:f r114.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r180.0<1;0>:f r130.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r180.0<1;0>:f r146.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r179.0<1;0>:f r33.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r179.0<1;0>:f r49.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r179.0<1;0>:f r65.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r179.0<1;0>:f r81.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r179.0<1;0>:f r97.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r179.0<1;0>:f r113.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r179.0<1;0>:f r129.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r179.0<1;0>:f r145.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r178.0<1;0>:f r32.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r178.0<1;0>:f r48.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r178.0<1;0>:f r64.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r178.0<1;0>:f r80.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r178.0<1;0>:f r96.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r178.0<1;0>:f r112.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r178.0<1;0>:f r128.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r178.0<1;0>:f r144.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r189.0<1;0>:f r43.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r189.0<1;0>:f r59.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r189.0<1;0>:f r75.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r189.0<1;0>:f r91.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r189.0<1;0>:f r107.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r189.0<1;0>:f r123.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r189.0<1;0>:f r139.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r189.0<1;0>:f r155.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r188.0<1;0>:f r42.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r188.0<1;0>:f r58.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r188.0<1;0>:f r74.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r188.0<1;0>:f r90.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r188.0<1;0>:f r106.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r188.0<1;0>:f r122.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r188.0<1;0>:f r138.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r188.0<1;0>:f r154.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r187.0<1;0>:f r41.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r187.0<1;0>:f r57.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r187.0<1;0>:f r73.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r187.0<1;0>:f r89.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r187.0<1;0>:f r105.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r187.0<1;0>:f r121.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r187.0<1;0>:f r137.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r187.0<1;0>:f r153.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r186.0<1;0>:f r40.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r186.0<1;0>:f r56.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r186.0<1;0>:f r72.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r186.0<1;0>:f r88.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r186.0<1;0>:f r104.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r186.0<1;0>:f r120.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r186.0<1;0>:f r136.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r186.0<1;0>:f r152.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r193.0<1;0>:f r47.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r193.0<1;0>:f r63.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r193.0<1;0>:f r79.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r193.0<1;0>:f r95.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r193.0<1;0>:f r111.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r193.0<1;0>:f r127.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r193.0<1;0>:f r143.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r193.0<1;0>:f r159.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r192.0<1;0>:f r46.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r192.0<1;0>:f r62.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r192.0<1;0>:f r78.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r192.0<1;0>:f r94.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r192.0<1;0>:f r110.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r192.0<1;0>:f r126.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r192.0<1;0>:f r142.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r192.0<1;0>:f r158.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r191.0<1;0>:f r45.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r191.0<1;0>:f r61.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r191.0<1;0>:f r77.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r191.0<1;0>:f r93.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r191.0<1;0>:f r109.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r191.0<1;0>:f r125.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r191.0<1;0>:f r141.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r191.0<1;0>:f r157.0<1>:f
        mad (8|M0) r224.0<1>:f acc0.0<1;0>:f r190.0<1;0>:f r44.0<1>:f
        mad (8|M0) r225.0<1>:f acc1.0<1;0>:f r190.0<1;0>:f r60.0<1>:f
        mad (8|M0) r226.0<1>:f acc2.0<1;0>:f r190.0<1;0>:f r76.0<1>:f
        mad (8|M0) r227.0<1>:f acc3.0<1;0>:f r190.0<1;0>:f r92.0<1>:f
        mad (8|M0) r228.0<1>:f acc4.0<1;0>:f r190.0<1;0>:f r108.0<1>:f
        mad (8|M0) r229.0<1>:f acc5.0<1;0>:f r190.0<1;0>:f r124.0<1>:f
        mad (8|M0) r230.0<1>:f acc6.0<1;0>:f r190.0<1;0>:f r140.0<1>:f
        mad (8|M0) r231.0<1>:f acc7.0<1;0>:f r190.0<1;0>:f r156.0<1>:f
        mov (8|M0) r241.0<1>:ud r224.1<2;1,0>:ud {F@7}
        mov (8|M0) r242.0<1>:ud r224.0<2;1,0>:ud
        mov (8|M0) r243.0<1>:ud r226.1<2;1,0>:ud {F@5}
        mov (8|M0) r244.0<1>:ud r226.0<2;1,0>:ud
        mov (8|M0) r245.0<1>:ud r228.1<2;1,0>:ud {F@3}
        mov (8|M0) r246.0<1>:ud r228.0<2;1,0>:ud
        mov (8|M0) r247.0<1>:ud r230.1<2;1,0>:ud {F@1}
        mov (8|M0) r248.0<1>:ud r230.0<2;1,0>:ud
        add (8|M0) r232.0<1>:f r242.0<1;1,0>:f r241.0<1;1,0>:f {I@7}
        add (8|M0) r233.0<1>:f r244.0<1;1,0>:f r243.0<1;1,0>:f {I@5}
        add (8|M0) r234.0<1>:f r246.0<1;1,0>:f r245.0<1;1,0>:f {I@3}
        add (8|M0) r235.0<1>:f r248.0<1;1,0>:f r247.0<1;1,0>:f {I@1}
        mov (8|M0) r241.0<1>:ud r232.1<2;1,0>:ud {F@3}
        mov (8|M0) r242.0<1>:ud r232.0<2;1,0>:ud
        mov (8|M0) r243.0<1>:ud r234.1<2;1,0>:ud {F@1}
        mov (8|M0) r244.0<1>:ud r234.0<2;1,0>:ud
        add (8|M0) r236.0<1>:f r242.0<1;1,0>:f r241.0<1;1,0>:f {I@3}
        add (8|M0) r237.0<1>:f r244.0<1;1,0>:f r243.0<1;1,0>:f {I@1}
        mov (8|M0) r241.0<1>:ud r236.1<2;1,0>:ud {F@1}
        mov (8|M0) r242.0<1>:ud r236.0<2;1,0>:ud
        add (8|M0) r1.0<1>:f r242.0<1;1,0>:f r241.0<1;1,0>:f {I@1}
(W)     add (1|M0) r4.1<1>:d r4.1<0;1,0>:d -1:w
(W)     mul (8|M0) r2.0<1>:f r1.0<1;1,0>:f 0x3DB504F3:f {F@1}
(W)     cmp (1|M0) (ne)f0.0 null<1>:ud r4.1<0;1,0>:ud 0:w {I@1}
(W)     send.ugm (1|M0) null r24 r2:1 a0.4 0x2200C504 {ExBSO,A@1,$13}
(W)     add (1|M0) r24.0<1>:ud r24.0<0;1,0>:ud 16384:w {$13.src}
(W&~f0.0) jmpi Lstore
// The same token with the two K buffers swapped.
(W)     send.ugm (1|M0) r26 r7 null:0 a0.1 0x22108500 {ExBSO,$0}
(W)     send.ugm (1|M0) r27 r7 null:0 a0.2 0x22108500 {ExBSO,$1}
(W)     send.ugm (1|M0) r28 r25 null:0 a0.3 0x2210C500 {ExBSO,$2}
        send.ugm (8|M0) r178 r12 null:0 a0.3 0x22403500 {ExBSO,$7}
        send.ugm (8|M0) r182 r13 null:0 a0.3 0x22403500 {ExBSO,$8}
        send.ugm (8|M0) r186 r14 null:0 a0.3 0x22403500 {ExBSO,$9}
        send.ugm (8|M0) r190 r15 null:0 a0.3 0x22403500 {ExBSO,$10}
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r4.1<0;1,0>:ud 1:w
(W&f0.0) jmpi Lk1
        send.ugm (8|M0) r162 r8 null:0 a0.3 0x22403500 {ExBSO,$3}
        send.ugm (8|M0) r166 r9 null:0 a0.3 0x22403500 {ExBSO,$4}
        send.ugm (8|M0) r170 r10 null:0 a0.3 0x22403500 {ExBSO,$5}
        send.ugm (8|M0) r174 r11 null:0 a0.3 0x22403500 {ExBSO,$6}
Lk1:
        sync.allrd ($0,$1,$2,$7,$8,$9,$10,$3,$4,$5,$6)
(W)     add (1|M0) r7.0<1>:ud r7.0<0;1,0>:ud 128:w
(W)     add (1|M0) r25.0<1>:ud r25.0<0;1,0>:ud 32768:ud
        add (8|M0) r8.0<1>:ud r8.0<1;1,0>:ud 32768:ud
        add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud 32768:ud
        add (8|M0) r10.0<1>:ud r10.0<1;1,0>:ud 32768:ud
        add (8|M0) r11.0<1>:ud r11.0<1;1,0>:ud 32768:ud
        add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud 32768:ud
        add (8|M0) r13.0<1>:ud r13.0<1;1,0>:ud 32768:ud
        add (8|M0) r14.0<1>:ud r14.0<1;1,0>:ud 32768:ud
        add (8|M0) r15.0<1>:ud r15.0<1;1,0>:ud 32768:ud

// Share the sigmoid and decay across all rows, including the strict
// softplus threshold and the original log2/exp2 conversion constants.
(W)     add (1|M0) r31.0<1>:f r26.0<0;1,0>:f r6.0<0;1,0>:f {$0.dst}
(W)     mul (1|M0) r1.0<1>:f r27.0<0;1,0>:f -1.442695e+00:f {$1.dst}
(W)     cmp (1|M0) (gt)f0.0 null<1>:f r31.0<0;1,0>:f 20.0:f {F@2}
(W)     math.exp (1|M0) r2.0<1>:f r1.0<0;1,0>:f {@2,$0}
// Nothing reads the decay before the first dot product is reduced, so the rest of the gates runs between its
// instructions. Above 20 the softplus is the biased input: selected at the end instead of a jump.
(W)     mul (1|M0) r26.0<1>:f r31.0<0;1,0>:f 1.442695e+00:f
(W)     math.exp (1|M0) r27.0<1>:f r26.0<0;1,0>:f {@1,$1}

// acc0..7 each track one row in the original float4 order (1, 0, 2, 3 from w to x).
        sync.allwr ($11,$12,$14,$15)
        mul (8|M0) acc0.0<1>:f r39.0<1;1,0>:f r201.0<1;1,0>:f
        mul (8|M0) acc1.0<1>:f r55.0<1;1,0>:f r201.0<1;1,0>:f
        mul (8|M0) acc2.0<1>:f r71.0<1;1,0>:f r201.0<1;1,0>:f
        mul (8|M0) acc3.0<1>:f r87.0<1;1,0>:f r201.0<1;1,0>:f
        mul (8|M0) acc4.0<1>:f r103.0<1;1,0>:f r201.0<1;1,0>:f
        mul (8|M0) acc5.0<1>:f r119.0<1;1,0>:f r201.0<1;1,0>:f
        mul (8|M0) acc6.0<1>:f r135.0<1;1,0>:f r201.0<1;1,0>:f
        mul (8|M0) acc7.0<1>:f r151.0<1;1,0>:f r201.0<1;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r200.0<1;0>:f r38.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r200.0<1;0>:f r54.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r200.0<1;0>:f r70.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r200.0<1;0>:f r86.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r200.0<1;0>:f r102.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r200.0<1;0>:f r118.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r200.0<1;0>:f r134.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r200.0<1;0>:f r150.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r199.0<1;0>:f r37.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r199.0<1;0>:f r53.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r199.0<1;0>:f r69.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r199.0<1;0>:f r85.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r199.0<1;0>:f r101.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r199.0<1;0>:f r117.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r199.0<1;0>:f r133.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r199.0<1;0>:f r149.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r198.0<1;0>:f r36.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r198.0<1;0>:f r52.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r198.0<1;0>:f r68.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r198.0<1;0>:f r84.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r198.0<1;0>:f r100.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r198.0<1;0>:f r116.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r198.0<1;0>:f r132.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r198.0<1;0>:f r148.0<1>:f
// w = 1 + e, its log, and beside it 1 / (w - 1); the sigmoid's reciprocal.
(W)     add (1|M0) r160.0<1>:f r27.0<0;1,0>:f 1.0:f {$1.dst}
(W)     add (1|M0) r220.0<1>:f r2.0<0;1,0>:f 1.0:f {$0.dst}
(W)     add (1|M0) r218.0<1>:f r160.0<0;1,0>:f -1.0:f {F@2}
(W)     math.log (1|M0) r161.0<1>:f r160.0<0;1,0>:f {@3,$13}
(W)     math.inv (1|M0) r29.0<1>:f r220.0<0;1,0>:f {@2,$1}
(W)     cmp (1|M0) (eq)f1.0 null<1>:f r218.0<0;1,0>:f 0.0:f {F@1}
(W)     math.inv (1|M0) r219.0<1>:f r218.0<0;1,0>:f {@2,$0}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r197.0<1;0>:f r35.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r197.0<1;0>:f r51.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r197.0<1;0>:f r67.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r197.0<1;0>:f r83.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r197.0<1;0>:f r99.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r197.0<1;0>:f r115.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r197.0<1;0>:f r131.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r197.0<1;0>:f r147.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r196.0<1;0>:f r34.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r196.0<1;0>:f r50.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r196.0<1;0>:f r66.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r196.0<1;0>:f r82.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r196.0<1;0>:f r98.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r196.0<1;0>:f r114.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r196.0<1;0>:f r130.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r196.0<1;0>:f r146.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r195.0<1;0>:f r33.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r195.0<1;0>:f r49.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r195.0<1;0>:f r65.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r195.0<1;0>:f r81.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r195.0<1;0>:f r97.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r195.0<1;0>:f r113.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r195.0<1;0>:f r129.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r195.0<1;0>:f r145.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r194.0<1;0>:f r32.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r194.0<1;0>:f r48.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r194.0<1;0>:f r64.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r194.0<1;0>:f r80.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r194.0<1;0>:f r96.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r194.0<1;0>:f r112.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r194.0<1;0>:f r128.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r194.0<1;0>:f r144.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r205.0<1;0>:f r43.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r205.0<1;0>:f r59.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r205.0<1;0>:f r75.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r205.0<1;0>:f r91.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r205.0<1;0>:f r107.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r205.0<1;0>:f r123.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r205.0<1;0>:f r139.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r205.0<1;0>:f r155.0<1>:f
// log1p(e) = log(w) * e / (w - 1): the digits lost in 1 + e cancel. e itself where w is 1.
(W)     mul (1|M0) r221.0<1>:f r161.0<0;1,0>:f r27.0<0;1,0>:f {$13.dst}
        sync.nop null {$0.dst}
(W)     mul (1|M0) r221.0<1>:f r221.0<0;1,0>:f r219.0<0;1,0>:f {F@1}
(W&f1.0) mov (1|M0) r221.0<1>:f r27.0<0;1,0>:f {F@1}
(W)     mul (1|M0) r221.0<1>:f r221.0<0;1,0>:f 6.931472e-01:f {F@1}
(W&f0.0) mov (1|M0) r221.0<1>:f r31.0<0;1,0>:f {F@1}
(W)     mul (1|M0) r221.0<1>:f r221.0<0;1,0>:f 1.442695e+00:f {F@1}
(W)     mul (1|M0) r221.0<1>:f r221.0<0;1,0>:f r5.0<0;1,0>:f {F@1}
(W)     math.exp (1|M0) r30.0<1>:f r221.0<0;1,0>:f {@1,$13}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r204.0<1;0>:f r42.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r204.0<1;0>:f r58.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r204.0<1;0>:f r74.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r204.0<1;0>:f r90.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r204.0<1;0>:f r106.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r204.0<1;0>:f r122.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r204.0<1;0>:f r138.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r204.0<1;0>:f r154.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r203.0<1;0>:f r41.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r203.0<1;0>:f r57.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r203.0<1;0>:f r73.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r203.0<1;0>:f r89.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r203.0<1;0>:f r105.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r203.0<1;0>:f r121.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r203.0<1;0>:f r137.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r203.0<1;0>:f r153.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r202.0<1;0>:f r40.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r202.0<1;0>:f r56.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r202.0<1;0>:f r72.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r202.0<1;0>:f r88.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r202.0<1;0>:f r104.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r202.0<1;0>:f r120.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r202.0<1;0>:f r136.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r202.0<1;0>:f r152.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r209.0<1;0>:f r47.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r209.0<1;0>:f r63.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r209.0<1;0>:f r79.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r209.0<1;0>:f r95.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r209.0<1;0>:f r111.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r209.0<1;0>:f r127.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r209.0<1;0>:f r143.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r209.0<1;0>:f r159.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r208.0<1;0>:f r46.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r208.0<1;0>:f r62.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r208.0<1;0>:f r78.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r208.0<1;0>:f r94.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r208.0<1;0>:f r110.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r208.0<1;0>:f r126.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r208.0<1;0>:f r142.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r208.0<1;0>:f r158.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r207.0<1;0>:f r45.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r207.0<1;0>:f r61.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r207.0<1;0>:f r77.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r207.0<1;0>:f r93.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r207.0<1;0>:f r109.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r207.0<1;0>:f r125.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r207.0<1;0>:f r141.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r207.0<1;0>:f r157.0<1>:f
        mad (8|M0) r224.0<1>:f acc0.0<1;0>:f r206.0<1;0>:f r44.0<1>:f
        mad (8|M0) r225.0<1>:f acc1.0<1;0>:f r206.0<1;0>:f r60.0<1>:f
        mad (8|M0) r226.0<1>:f acc2.0<1;0>:f r206.0<1;0>:f r76.0<1>:f
        mad (8|M0) r227.0<1>:f acc3.0<1;0>:f r206.0<1;0>:f r92.0<1>:f
        mad (8|M0) r228.0<1>:f acc4.0<1;0>:f r206.0<1;0>:f r108.0<1>:f
        mad (8|M0) r229.0<1>:f acc5.0<1;0>:f r206.0<1;0>:f r124.0<1>:f
        mad (8|M0) r230.0<1>:f acc6.0<1;0>:f r206.0<1;0>:f r140.0<1>:f
        mad (8|M0) r231.0<1>:f acc7.0<1;0>:f r206.0<1;0>:f r156.0<1>:f
// Gather even and odd lanes as raw words before each FP32 pairwise add.
// The three stages reduce eight lane sums per row to one vector of eight results.
        mov (8|M0) r241.0<1>:ud r224.1<2;1,0>:ud {F@7}
        mov (8|M0) r242.0<1>:ud r224.0<2;1,0>:ud
        mov (8|M0) r243.0<1>:ud r226.1<2;1,0>:ud {F@5}
        mov (8|M0) r244.0<1>:ud r226.0<2;1,0>:ud
        mov (8|M0) r245.0<1>:ud r228.1<2;1,0>:ud {F@3}
        mov (8|M0) r246.0<1>:ud r228.0<2;1,0>:ud
        mov (8|M0) r247.0<1>:ud r230.1<2;1,0>:ud {F@1}
        mov (8|M0) r248.0<1>:ud r230.0<2;1,0>:ud
        add (8|M0) r232.0<1>:f r242.0<1;1,0>:f r241.0<1;1,0>:f {I@7}
        add (8|M0) r233.0<1>:f r244.0<1;1,0>:f r243.0<1;1,0>:f {I@5}
        add (8|M0) r234.0<1>:f r246.0<1;1,0>:f r245.0<1;1,0>:f {I@3}
        add (8|M0) r235.0<1>:f r248.0<1;1,0>:f r247.0<1;1,0>:f {I@1}
        mov (8|M0) r241.0<1>:ud r232.1<2;1,0>:ud {F@3}
        mov (8|M0) r242.0<1>:ud r232.0<2;1,0>:ud
        mov (8|M0) r243.0<1>:ud r234.1<2;1,0>:ud {F@1}
        mov (8|M0) r244.0<1>:ud r234.0<2;1,0>:ud
        add (8|M0) r236.0<1>:f r242.0<1;1,0>:f r241.0<1;1,0>:f {I@3}
        add (8|M0) r237.0<1>:f r244.0<1;1,0>:f r243.0<1;1,0>:f {I@1}
        mov (8|M0) r241.0<1>:ud r236.1<2;1,0>:ud {F@1}
        mov (8|M0) r242.0<1>:ud r236.0<2;1,0>:ud
        add (8|M0) r1.0<1>:f r242.0<1;1,0>:f r241.0<1;1,0>:f {I@1}

// Round state * decay before the fused update.
        sync.allwr ($2,$1,$13)
        mad (8|M0) r2.0<1>:f r28.0<1;0>:f r1.0<1;0>:f -r30.0<0>:f {F@1}
(W)     mul (8|M0) r26.0<1>:f r2.0<1;1,0>:f r29.0<0;1,0>:f {F@1}
        mul (8|M0) acc0.0<1>:f r32.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r33.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r34.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r35.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r36.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r37.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r38.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r39.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r32.0<1>:f acc0.0<1;0>:f r194.0<1;0>:f r26.0<0>:f {F@1}
        mad (8|M0) r33.0<1>:f acc1.0<1;0>:f r195.0<1;0>:f r26.0<0>:f
        mad (8|M0) r34.0<1>:f acc2.0<1;0>:f r196.0<1;0>:f r26.0<0>:f
        mad (8|M0) r35.0<1>:f acc3.0<1;0>:f r197.0<1;0>:f r26.0<0>:f
        mad (8|M0) r36.0<1>:f acc4.0<1;0>:f r198.0<1;0>:f r26.0<0>:f
        mad (8|M0) r37.0<1>:f acc5.0<1;0>:f r199.0<1;0>:f r26.0<0>:f
        mad (8|M0) r38.0<1>:f acc6.0<1;0>:f r200.0<1;0>:f r26.0<0>:f
        mad (8|M0) r39.0<1>:f acc7.0<1;0>:f r201.0<1;0>:f r26.0<0>:f
        mul (8|M0) acc0.0<1>:f r40.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r41.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r42.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r43.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r44.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r45.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r46.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r40.0<1>:f acc0.0<1;0>:f r202.0<1;0>:f r26.0<0>:f
        mad (8|M0) r41.0<1>:f acc1.0<1;0>:f r203.0<1;0>:f r26.0<0>:f
        mad (8|M0) r42.0<1>:f acc2.0<1;0>:f r204.0<1;0>:f r26.0<0>:f
        mad (8|M0) r43.0<1>:f acc3.0<1;0>:f r205.0<1;0>:f r26.0<0>:f
        mad (8|M0) r44.0<1>:f acc4.0<1;0>:f r206.0<1;0>:f r26.0<0>:f
        mad (8|M0) r45.0<1>:f acc5.0<1;0>:f r207.0<1;0>:f r26.0<0>:f
        mad (8|M0) r46.0<1>:f acc6.0<1;0>:f r208.0<1;0>:f r26.0<0>:f
        mad (8|M0) r47.0<1>:f acc7.0<1;0>:f r209.0<1;0>:f r26.0<0>:f
        mul (8|M0) acc0.0<1>:f r48.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r49.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r50.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r51.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r52.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r53.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r54.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r55.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r48.0<1>:f acc0.0<1;0>:f r194.0<1;0>:f r26.1<0>:f
        mad (8|M0) r49.0<1>:f acc1.0<1;0>:f r195.0<1;0>:f r26.1<0>:f
        mad (8|M0) r50.0<1>:f acc2.0<1;0>:f r196.0<1;0>:f r26.1<0>:f
        mad (8|M0) r51.0<1>:f acc3.0<1;0>:f r197.0<1;0>:f r26.1<0>:f
        mad (8|M0) r52.0<1>:f acc4.0<1;0>:f r198.0<1;0>:f r26.1<0>:f
        mad (8|M0) r53.0<1>:f acc5.0<1;0>:f r199.0<1;0>:f r26.1<0>:f
        mad (8|M0) r54.0<1>:f acc6.0<1;0>:f r200.0<1;0>:f r26.1<0>:f
        mad (8|M0) r55.0<1>:f acc7.0<1;0>:f r201.0<1;0>:f r26.1<0>:f
        mul (8|M0) acc0.0<1>:f r56.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r57.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r58.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r59.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r60.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r61.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r62.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r63.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r56.0<1>:f acc0.0<1;0>:f r202.0<1;0>:f r26.1<0>:f
        mad (8|M0) r57.0<1>:f acc1.0<1;0>:f r203.0<1;0>:f r26.1<0>:f
        mad (8|M0) r58.0<1>:f acc2.0<1;0>:f r204.0<1;0>:f r26.1<0>:f
        mad (8|M0) r59.0<1>:f acc3.0<1;0>:f r205.0<1;0>:f r26.1<0>:f
        mad (8|M0) r60.0<1>:f acc4.0<1;0>:f r206.0<1;0>:f r26.1<0>:f
        mad (8|M0) r61.0<1>:f acc5.0<1;0>:f r207.0<1;0>:f r26.1<0>:f
        mad (8|M0) r62.0<1>:f acc6.0<1;0>:f r208.0<1;0>:f r26.1<0>:f
        mad (8|M0) r63.0<1>:f acc7.0<1;0>:f r209.0<1;0>:f r26.1<0>:f
        mul (8|M0) acc0.0<1>:f r64.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r65.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r66.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r67.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r68.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r69.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r70.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r71.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r64.0<1>:f acc0.0<1;0>:f r194.0<1;0>:f r26.2<0>:f
        mad (8|M0) r65.0<1>:f acc1.0<1;0>:f r195.0<1;0>:f r26.2<0>:f
        mad (8|M0) r66.0<1>:f acc2.0<1;0>:f r196.0<1;0>:f r26.2<0>:f
        mad (8|M0) r67.0<1>:f acc3.0<1;0>:f r197.0<1;0>:f r26.2<0>:f
        mad (8|M0) r68.0<1>:f acc4.0<1;0>:f r198.0<1;0>:f r26.2<0>:f
        mad (8|M0) r69.0<1>:f acc5.0<1;0>:f r199.0<1;0>:f r26.2<0>:f
        mad (8|M0) r70.0<1>:f acc6.0<1;0>:f r200.0<1;0>:f r26.2<0>:f
        mad (8|M0) r71.0<1>:f acc7.0<1;0>:f r201.0<1;0>:f r26.2<0>:f
        mul (8|M0) acc0.0<1>:f r72.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r73.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r74.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r75.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r76.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r77.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r78.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r79.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r72.0<1>:f acc0.0<1;0>:f r202.0<1;0>:f r26.2<0>:f
        mad (8|M0) r73.0<1>:f acc1.0<1;0>:f r203.0<1;0>:f r26.2<0>:f
        mad (8|M0) r74.0<1>:f acc2.0<1;0>:f r204.0<1;0>:f r26.2<0>:f
        mad (8|M0) r75.0<1>:f acc3.0<1;0>:f r205.0<1;0>:f r26.2<0>:f
        mad (8|M0) r76.0<1>:f acc4.0<1;0>:f r206.0<1;0>:f r26.2<0>:f
        mad (8|M0) r77.0<1>:f acc5.0<1;0>:f r207.0<1;0>:f r26.2<0>:f
        mad (8|M0) r78.0<1>:f acc6.0<1;0>:f r208.0<1;0>:f r26.2<0>:f
        mad (8|M0) r79.0<1>:f acc7.0<1;0>:f r209.0<1;0>:f r26.2<0>:f
        mul (8|M0) acc0.0<1>:f r80.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r81.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r82.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r83.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r84.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r85.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r86.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r87.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r80.0<1>:f acc0.0<1;0>:f r194.0<1;0>:f r26.3<0>:f
        mad (8|M0) r81.0<1>:f acc1.0<1;0>:f r195.0<1;0>:f r26.3<0>:f
        mad (8|M0) r82.0<1>:f acc2.0<1;0>:f r196.0<1;0>:f r26.3<0>:f
        mad (8|M0) r83.0<1>:f acc3.0<1;0>:f r197.0<1;0>:f r26.3<0>:f
        mad (8|M0) r84.0<1>:f acc4.0<1;0>:f r198.0<1;0>:f r26.3<0>:f
        mad (8|M0) r85.0<1>:f acc5.0<1;0>:f r199.0<1;0>:f r26.3<0>:f
        mad (8|M0) r86.0<1>:f acc6.0<1;0>:f r200.0<1;0>:f r26.3<0>:f
        mad (8|M0) r87.0<1>:f acc7.0<1;0>:f r201.0<1;0>:f r26.3<0>:f
        mul (8|M0) acc0.0<1>:f r88.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r89.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r90.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r91.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r92.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r93.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r94.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r95.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r88.0<1>:f acc0.0<1;0>:f r202.0<1;0>:f r26.3<0>:f
        mad (8|M0) r89.0<1>:f acc1.0<1;0>:f r203.0<1;0>:f r26.3<0>:f
        mad (8|M0) r90.0<1>:f acc2.0<1;0>:f r204.0<1;0>:f r26.3<0>:f
        mad (8|M0) r91.0<1>:f acc3.0<1;0>:f r205.0<1;0>:f r26.3<0>:f
        mad (8|M0) r92.0<1>:f acc4.0<1;0>:f r206.0<1;0>:f r26.3<0>:f
        mad (8|M0) r93.0<1>:f acc5.0<1;0>:f r207.0<1;0>:f r26.3<0>:f
        mad (8|M0) r94.0<1>:f acc6.0<1;0>:f r208.0<1;0>:f r26.3<0>:f
        mad (8|M0) r95.0<1>:f acc7.0<1;0>:f r209.0<1;0>:f r26.3<0>:f
        mul (8|M0) acc0.0<1>:f r96.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r97.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r98.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r99.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r100.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r101.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r102.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r103.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r96.0<1>:f acc0.0<1;0>:f r194.0<1;0>:f r26.4<0>:f
        mad (8|M0) r97.0<1>:f acc1.0<1;0>:f r195.0<1;0>:f r26.4<0>:f
        mad (8|M0) r98.0<1>:f acc2.0<1;0>:f r196.0<1;0>:f r26.4<0>:f
        mad (8|M0) r99.0<1>:f acc3.0<1;0>:f r197.0<1;0>:f r26.4<0>:f
        mad (8|M0) r100.0<1>:f acc4.0<1;0>:f r198.0<1;0>:f r26.4<0>:f
        mad (8|M0) r101.0<1>:f acc5.0<1;0>:f r199.0<1;0>:f r26.4<0>:f
        mad (8|M0) r102.0<1>:f acc6.0<1;0>:f r200.0<1;0>:f r26.4<0>:f
        mad (8|M0) r103.0<1>:f acc7.0<1;0>:f r201.0<1;0>:f r26.4<0>:f
        mul (8|M0) acc0.0<1>:f r104.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r105.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r106.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r107.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r108.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r109.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r110.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r111.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r104.0<1>:f acc0.0<1;0>:f r202.0<1;0>:f r26.4<0>:f
        mad (8|M0) r105.0<1>:f acc1.0<1;0>:f r203.0<1;0>:f r26.4<0>:f
        mad (8|M0) r106.0<1>:f acc2.0<1;0>:f r204.0<1;0>:f r26.4<0>:f
        mad (8|M0) r107.0<1>:f acc3.0<1;0>:f r205.0<1;0>:f r26.4<0>:f
        mad (8|M0) r108.0<1>:f acc4.0<1;0>:f r206.0<1;0>:f r26.4<0>:f
        mad (8|M0) r109.0<1>:f acc5.0<1;0>:f r207.0<1;0>:f r26.4<0>:f
        mad (8|M0) r110.0<1>:f acc6.0<1;0>:f r208.0<1;0>:f r26.4<0>:f
        mad (8|M0) r111.0<1>:f acc7.0<1;0>:f r209.0<1;0>:f r26.4<0>:f
        mul (8|M0) acc0.0<1>:f r112.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r113.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r114.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r115.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r116.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r117.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r118.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r119.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r112.0<1>:f acc0.0<1;0>:f r194.0<1;0>:f r26.5<0>:f
        mad (8|M0) r113.0<1>:f acc1.0<1;0>:f r195.0<1;0>:f r26.5<0>:f
        mad (8|M0) r114.0<1>:f acc2.0<1;0>:f r196.0<1;0>:f r26.5<0>:f
        mad (8|M0) r115.0<1>:f acc3.0<1;0>:f r197.0<1;0>:f r26.5<0>:f
        mad (8|M0) r116.0<1>:f acc4.0<1;0>:f r198.0<1;0>:f r26.5<0>:f
        mad (8|M0) r117.0<1>:f acc5.0<1;0>:f r199.0<1;0>:f r26.5<0>:f
        mad (8|M0) r118.0<1>:f acc6.0<1;0>:f r200.0<1;0>:f r26.5<0>:f
        mad (8|M0) r119.0<1>:f acc7.0<1;0>:f r201.0<1;0>:f r26.5<0>:f
        mul (8|M0) acc0.0<1>:f r120.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r121.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r122.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r123.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r124.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r125.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r126.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r127.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r120.0<1>:f acc0.0<1;0>:f r202.0<1;0>:f r26.5<0>:f
        mad (8|M0) r121.0<1>:f acc1.0<1;0>:f r203.0<1;0>:f r26.5<0>:f
        mad (8|M0) r122.0<1>:f acc2.0<1;0>:f r204.0<1;0>:f r26.5<0>:f
        mad (8|M0) r123.0<1>:f acc3.0<1;0>:f r205.0<1;0>:f r26.5<0>:f
        mad (8|M0) r124.0<1>:f acc4.0<1;0>:f r206.0<1;0>:f r26.5<0>:f
        mad (8|M0) r125.0<1>:f acc5.0<1;0>:f r207.0<1;0>:f r26.5<0>:f
        mad (8|M0) r126.0<1>:f acc6.0<1;0>:f r208.0<1;0>:f r26.5<0>:f
        mad (8|M0) r127.0<1>:f acc7.0<1;0>:f r209.0<1;0>:f r26.5<0>:f
        mul (8|M0) acc0.0<1>:f r128.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r129.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r130.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r131.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r132.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r133.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r134.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r135.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r128.0<1>:f acc0.0<1;0>:f r194.0<1;0>:f r26.6<0>:f
        mad (8|M0) r129.0<1>:f acc1.0<1;0>:f r195.0<1;0>:f r26.6<0>:f
        mad (8|M0) r130.0<1>:f acc2.0<1;0>:f r196.0<1;0>:f r26.6<0>:f
        mad (8|M0) r131.0<1>:f acc3.0<1;0>:f r197.0<1;0>:f r26.6<0>:f
        mad (8|M0) r132.0<1>:f acc4.0<1;0>:f r198.0<1;0>:f r26.6<0>:f
        mad (8|M0) r133.0<1>:f acc5.0<1;0>:f r199.0<1;0>:f r26.6<0>:f
        mad (8|M0) r134.0<1>:f acc6.0<1;0>:f r200.0<1;0>:f r26.6<0>:f
        mad (8|M0) r135.0<1>:f acc7.0<1;0>:f r201.0<1;0>:f r26.6<0>:f
        mul (8|M0) acc0.0<1>:f r136.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r137.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r138.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r139.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r140.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r141.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r142.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r143.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r136.0<1>:f acc0.0<1;0>:f r202.0<1;0>:f r26.6<0>:f
        mad (8|M0) r137.0<1>:f acc1.0<1;0>:f r203.0<1;0>:f r26.6<0>:f
        mad (8|M0) r138.0<1>:f acc2.0<1;0>:f r204.0<1;0>:f r26.6<0>:f
        mad (8|M0) r139.0<1>:f acc3.0<1;0>:f r205.0<1;0>:f r26.6<0>:f
        mad (8|M0) r140.0<1>:f acc4.0<1;0>:f r206.0<1;0>:f r26.6<0>:f
        mad (8|M0) r141.0<1>:f acc5.0<1;0>:f r207.0<1;0>:f r26.6<0>:f
        mad (8|M0) r142.0<1>:f acc6.0<1;0>:f r208.0<1;0>:f r26.6<0>:f
        mad (8|M0) r143.0<1>:f acc7.0<1;0>:f r209.0<1;0>:f r26.6<0>:f
        mul (8|M0) acc0.0<1>:f r144.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r145.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r146.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r147.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r148.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r149.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r150.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r151.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r144.0<1>:f acc0.0<1;0>:f r194.0<1;0>:f r26.7<0>:f
        mad (8|M0) r145.0<1>:f acc1.0<1;0>:f r195.0<1;0>:f r26.7<0>:f
        mad (8|M0) r146.0<1>:f acc2.0<1;0>:f r196.0<1;0>:f r26.7<0>:f
        mad (8|M0) r147.0<1>:f acc3.0<1;0>:f r197.0<1;0>:f r26.7<0>:f
        mad (8|M0) r148.0<1>:f acc4.0<1;0>:f r198.0<1;0>:f r26.7<0>:f
        mad (8|M0) r149.0<1>:f acc5.0<1;0>:f r199.0<1;0>:f r26.7<0>:f
        mad (8|M0) r150.0<1>:f acc6.0<1;0>:f r200.0<1;0>:f r26.7<0>:f
        mad (8|M0) r151.0<1>:f acc7.0<1;0>:f r201.0<1;0>:f r26.7<0>:f
        mul (8|M0) acc0.0<1>:f r152.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r153.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r154.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r155.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r156.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r157.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r158.0<1;1,0>:f r30.0<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r159.0<1;1,0>:f r30.0<0;1,0>:f
        mad (8|M0) r152.0<1>:f acc0.0<1;0>:f r202.0<1;0>:f r26.7<0>:f
        mad (8|M0) r153.0<1>:f acc1.0<1;0>:f r203.0<1;0>:f r26.7<0>:f
        mad (8|M0) r154.0<1>:f acc2.0<1;0>:f r204.0<1;0>:f r26.7<0>:f
        mad (8|M0) r155.0<1>:f acc3.0<1;0>:f r205.0<1;0>:f r26.7<0>:f
        mad (8|M0) r156.0<1>:f acc4.0<1;0>:f r206.0<1;0>:f r26.7<0>:f
        mad (8|M0) r157.0<1>:f acc5.0<1;0>:f r207.0<1;0>:f r26.7<0>:f
        mad (8|M0) r158.0<1>:f acc6.0<1;0>:f r208.0<1;0>:f r26.7<0>:f
        mad (8|M0) r159.0<1>:f acc7.0<1;0>:f r209.0<1;0>:f r26.7<0>:f

// Apply the same dot product order to the updated rows and the query.
        sync.allwr ($7,$8,$9,$10)
        sync.nop null {F@1}
        mul (8|M0) acc0.0<1>:f r39.0<1;1,0>:f r185.0<1;1,0>:f
        mul (8|M0) acc1.0<1>:f r55.0<1;1,0>:f r185.0<1;1,0>:f
        mul (8|M0) acc2.0<1>:f r71.0<1;1,0>:f r185.0<1;1,0>:f
        mul (8|M0) acc3.0<1>:f r87.0<1;1,0>:f r185.0<1;1,0>:f
        mul (8|M0) acc4.0<1>:f r103.0<1;1,0>:f r185.0<1;1,0>:f
        mul (8|M0) acc5.0<1>:f r119.0<1;1,0>:f r185.0<1;1,0>:f
        mul (8|M0) acc6.0<1>:f r135.0<1;1,0>:f r185.0<1;1,0>:f
        mul (8|M0) acc7.0<1>:f r151.0<1;1,0>:f r185.0<1;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r184.0<1;0>:f r38.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r184.0<1;0>:f r54.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r184.0<1;0>:f r70.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r184.0<1;0>:f r86.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r184.0<1;0>:f r102.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r184.0<1;0>:f r118.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r184.0<1;0>:f r134.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r184.0<1;0>:f r150.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r183.0<1;0>:f r37.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r183.0<1;0>:f r53.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r183.0<1;0>:f r69.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r183.0<1;0>:f r85.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r183.0<1;0>:f r101.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r183.0<1;0>:f r117.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r183.0<1;0>:f r133.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r183.0<1;0>:f r149.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r182.0<1;0>:f r36.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r182.0<1;0>:f r52.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r182.0<1;0>:f r68.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r182.0<1;0>:f r84.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r182.0<1;0>:f r100.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r182.0<1;0>:f r116.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r182.0<1;0>:f r132.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r182.0<1;0>:f r148.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r181.0<1;0>:f r35.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r181.0<1;0>:f r51.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r181.0<1;0>:f r67.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r181.0<1;0>:f r83.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r181.0<1;0>:f r99.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r181.0<1;0>:f r115.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r181.0<1;0>:f r131.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r181.0<1;0>:f r147.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r180.0<1;0>:f r34.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r180.0<1;0>:f r50.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r180.0<1;0>:f r66.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r180.0<1;0>:f r82.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r180.0<1;0>:f r98.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r180.0<1;0>:f r114.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r180.0<1;0>:f r130.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r180.0<1;0>:f r146.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r179.0<1;0>:f r33.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r179.0<1;0>:f r49.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r179.0<1;0>:f r65.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r179.0<1;0>:f r81.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r179.0<1;0>:f r97.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r179.0<1;0>:f r113.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r179.0<1;0>:f r129.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r179.0<1;0>:f r145.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r178.0<1;0>:f r32.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r178.0<1;0>:f r48.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r178.0<1;0>:f r64.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r178.0<1;0>:f r80.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r178.0<1;0>:f r96.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r178.0<1;0>:f r112.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r178.0<1;0>:f r128.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r178.0<1;0>:f r144.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r189.0<1;0>:f r43.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r189.0<1;0>:f r59.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r189.0<1;0>:f r75.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r189.0<1;0>:f r91.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r189.0<1;0>:f r107.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r189.0<1;0>:f r123.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r189.0<1;0>:f r139.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r189.0<1;0>:f r155.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r188.0<1;0>:f r42.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r188.0<1;0>:f r58.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r188.0<1;0>:f r74.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r188.0<1;0>:f r90.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r188.0<1;0>:f r106.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r188.0<1;0>:f r122.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r188.0<1;0>:f r138.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r188.0<1;0>:f r154.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r187.0<1;0>:f r41.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r187.0<1;0>:f r57.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r187.0<1;0>:f r73.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r187.0<1;0>:f r89.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r187.0<1;0>:f r105.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r187.0<1;0>:f r121.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r187.0<1;0>:f r137.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r187.0<1;0>:f r153.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r186.0<1;0>:f r40.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r186.0<1;0>:f r56.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r186.0<1;0>:f r72.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r186.0<1;0>:f r88.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r186.0<1;0>:f r104.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r186.0<1;0>:f r120.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r186.0<1;0>:f r136.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r186.0<1;0>:f r152.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r193.0<1;0>:f r47.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r193.0<1;0>:f r63.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r193.0<1;0>:f r79.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r193.0<1;0>:f r95.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r193.0<1;0>:f r111.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r193.0<1;0>:f r127.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r193.0<1;0>:f r143.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r193.0<1;0>:f r159.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r192.0<1;0>:f r46.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r192.0<1;0>:f r62.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r192.0<1;0>:f r78.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r192.0<1;0>:f r94.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r192.0<1;0>:f r110.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r192.0<1;0>:f r126.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r192.0<1;0>:f r142.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r192.0<1;0>:f r158.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r191.0<1;0>:f r45.0<1>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r191.0<1;0>:f r61.0<1>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r191.0<1;0>:f r77.0<1>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r191.0<1;0>:f r93.0<1>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r191.0<1;0>:f r109.0<1>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r191.0<1;0>:f r125.0<1>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r191.0<1;0>:f r141.0<1>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r191.0<1;0>:f r157.0<1>:f
        mad (8|M0) r224.0<1>:f acc0.0<1;0>:f r190.0<1;0>:f r44.0<1>:f
        mad (8|M0) r225.0<1>:f acc1.0<1;0>:f r190.0<1;0>:f r60.0<1>:f
        mad (8|M0) r226.0<1>:f acc2.0<1;0>:f r190.0<1;0>:f r76.0<1>:f
        mad (8|M0) r227.0<1>:f acc3.0<1;0>:f r190.0<1;0>:f r92.0<1>:f
        mad (8|M0) r228.0<1>:f acc4.0<1;0>:f r190.0<1;0>:f r108.0<1>:f
        mad (8|M0) r229.0<1>:f acc5.0<1;0>:f r190.0<1;0>:f r124.0<1>:f
        mad (8|M0) r230.0<1>:f acc6.0<1;0>:f r190.0<1;0>:f r140.0<1>:f
        mad (8|M0) r231.0<1>:f acc7.0<1;0>:f r190.0<1;0>:f r156.0<1>:f
        mov (8|M0) r241.0<1>:ud r224.1<2;1,0>:ud {F@7}
        mov (8|M0) r242.0<1>:ud r224.0<2;1,0>:ud
        mov (8|M0) r243.0<1>:ud r226.1<2;1,0>:ud {F@5}
        mov (8|M0) r244.0<1>:ud r226.0<2;1,0>:ud
        mov (8|M0) r245.0<1>:ud r228.1<2;1,0>:ud {F@3}
        mov (8|M0) r246.0<1>:ud r228.0<2;1,0>:ud
        mov (8|M0) r247.0<1>:ud r230.1<2;1,0>:ud {F@1}
        mov (8|M0) r248.0<1>:ud r230.0<2;1,0>:ud
        add (8|M0) r232.0<1>:f r242.0<1;1,0>:f r241.0<1;1,0>:f {I@7}
        add (8|M0) r233.0<1>:f r244.0<1;1,0>:f r243.0<1;1,0>:f {I@5}
        add (8|M0) r234.0<1>:f r246.0<1;1,0>:f r245.0<1;1,0>:f {I@3}
        add (8|M0) r235.0<1>:f r248.0<1;1,0>:f r247.0<1;1,0>:f {I@1}
        mov (8|M0) r241.0<1>:ud r232.1<2;1,0>:ud {F@3}
        mov (8|M0) r242.0<1>:ud r232.0<2;1,0>:ud
        mov (8|M0) r243.0<1>:ud r234.1<2;1,0>:ud {F@1}
        mov (8|M0) r244.0<1>:ud r234.0<2;1,0>:ud
        add (8|M0) r236.0<1>:f r242.0<1;1,0>:f r241.0<1;1,0>:f {I@3}
        add (8|M0) r237.0<1>:f r244.0<1;1,0>:f r243.0<1;1,0>:f {I@1}
        mov (8|M0) r241.0<1>:ud r236.1<2;1,0>:ud {F@1}
        mov (8|M0) r242.0<1>:ud r236.0<2;1,0>:ud
        add (8|M0) r1.0<1>:f r242.0<1;1,0>:f r241.0<1;1,0>:f {I@1}
(W)     add (1|M0) r4.1<1>:d r4.1<0;1,0>:d -1:w
(W)     mul (8|M0) r2.0<1>:f r1.0<1;1,0>:f 0x3DB504F3:f {F@1}
(W)     cmp (1|M0) (ne)f0.0 null<1>:ud r4.1<0;1,0>:ud 0:w {I@1}
(W)     send.ugm (1|M0) null r24 r2:1 a0.4 0x2200C504 {ExBSO,A@1,$13}
(W)     add (1|M0) r24.0<1>:ud r24.0<0;1,0>:ud 16384:w {$13.src}
(W&f0.0) jmpi Ltoken
Lstore:
// r194..209 held K: their state addresses again.
        add (8|M0) r194.0<1>:ud r16.0<1;1,0>:ud 1024:w
        add (8|M0) r195.0<1>:ud r16.0<1;1,0>:ud 1152:w
        add (8|M0) r196.0<1>:ud r16.0<1;1,0>:ud 1280:w
        add (8|M0) r197.0<1>:ud r16.0<1;1,0>:ud 1408:w
        add (8|M0) r198.0<1>:ud r16.0<1;1,0>:ud 1536:w
        add (8|M0) r199.0<1>:ud r16.0<1;1,0>:ud 1664:w
        add (8|M0) r200.0<1>:ud r16.0<1;1,0>:ud 1792:w
        add (8|M0) r201.0<1>:ud r16.0<1;1,0>:ud 1920:w
        add (8|M0) r202.0<1>:ud r16.0<1;1,0>:ud 2048:w
        add (8|M0) r203.0<1>:ud r16.0<1;1,0>:ud 2176:w
        add (8|M0) r204.0<1>:ud r16.0<1;1,0>:ud 2304:w
        add (8|M0) r205.0<1>:ud r16.0<1;1,0>:ud 2432:w
        add (8|M0) r206.0<1>:ud r16.0<1;1,0>:ud 2560:w
        add (8|M0) r207.0<1>:ud r16.0<1;1,0>:ud 2688:w
        add (8|M0) r208.0<1>:ud r16.0<1;1,0>:ud 2816:w
        add (8|M0) r209.0<1>:ud r16.0<1;1,0>:ud 2944:w

(W)     mov (1|M0) a0.0<1>:ud r3.4<0;1,0>:ud {A@1}
        send.ugm (8|M0) null r16 r32:4 a0.0 0x22003504 {ExBSO,A@1,$0}
        send.ugm (8|M0) null r17 r36:4 a0.0 0x22003504 {ExBSO,$1}
        send.ugm (8|M0) null r18 r40:4 a0.0 0x22003504 {ExBSO,$2}
        send.ugm (8|M0) null r19 r44:4 a0.0 0x22003504 {ExBSO,$3}
        send.ugm (8|M0) null r20 r48:4 a0.0 0x22003504 {ExBSO,$4}
        send.ugm (8|M0) null r21 r52:4 a0.0 0x22003504 {ExBSO,$5}
        send.ugm (8|M0) null r22 r56:4 a0.0 0x22003504 {ExBSO,$6}
        send.ugm (8|M0) null r23 r60:4 a0.0 0x22003504 {ExBSO,$7}
        send.ugm (8|M0) null r194 r64:4 a0.0 0x22003504 {ExBSO,$8}
        send.ugm (8|M0) null r195 r68:4 a0.0 0x22003504 {ExBSO,$9}
        send.ugm (8|M0) null r196 r72:4 a0.0 0x22003504 {ExBSO,$10}
        send.ugm (8|M0) null r197 r76:4 a0.0 0x22003504 {ExBSO,$11}
        send.ugm (8|M0) null r198 r80:4 a0.0 0x22003504 {ExBSO,$12}
        send.ugm (8|M0) null r199 r84:4 a0.0 0x22003504 {ExBSO,$13}
        send.ugm (8|M0) null r200 r88:4 a0.0 0x22003504 {ExBSO,$14}
        send.ugm (8|M0) null r201 r92:4 a0.0 0x22003504 {ExBSO,$15}
        sync.allrd ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)
        send.ugm (8|M0) null r202 r96:4 a0.0 0x22003504 {ExBSO,$0}
        send.ugm (8|M0) null r203 r100:4 a0.0 0x22003504 {ExBSO,$1}
        send.ugm (8|M0) null r204 r104:4 a0.0 0x22003504 {ExBSO,$2}
        send.ugm (8|M0) null r205 r108:4 a0.0 0x22003504 {ExBSO,$3}
        send.ugm (8|M0) null r206 r112:4 a0.0 0x22003504 {ExBSO,$4}
        send.ugm (8|M0) null r207 r116:4 a0.0 0x22003504 {ExBSO,$5}
        send.ugm (8|M0) null r208 r120:4 a0.0 0x22003504 {ExBSO,$6}
        send.ugm (8|M0) null r209 r124:4 a0.0 0x22003504 {ExBSO,$7}
        send.ugm (8|M0) null r210 r128:4 a0.0 0x22003504 {ExBSO,$8}
        send.ugm (8|M0) null r211 r132:4 a0.0 0x22003504 {ExBSO,$9}
        send.ugm (8|M0) null r212 r136:4 a0.0 0x22003504 {ExBSO,$10}
        send.ugm (8|M0) null r213 r140:4 a0.0 0x22003504 {ExBSO,$11}
        send.ugm (8|M0) null r214 r144:4 a0.0 0x22003504 {ExBSO,$12}
        send.ugm (8|M0) null r215 r148:4 a0.0 0x22003504 {ExBSO,$13}
        send.ugm (8|M0) null r216 r152:4 a0.0 0x22003504 {ExBSO,$14}
        send.ugm (8|M0) null r217 r156:4 a0.0 0x22003504 {ExBSO,$15}
Ldone:
(W)     mov (8|M0)               r240.0<1>:ud   r0.0<1;1,0>:ud
(W)     send.gtwy (1|M0) null r240 null:0 0x0 0x02000010 {EOT,A@1}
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
