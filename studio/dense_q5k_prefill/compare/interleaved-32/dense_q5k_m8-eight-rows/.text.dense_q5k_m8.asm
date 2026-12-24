// Q5_K split projection for up to eight tokens. One native SIMD8 subgroup
// per output row. Each lane owns four consecutive weights per 32 values.
// Read the sub-4 GiB input and weight views with their A32 byte offsets.
// Unpack once per 176-byte block, then overlap the next token with each dot product.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r255.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0) r3.0<1>:ud r255.1<0;1,0>:ud 3:w
(W)     mov (1|M0) r3.2<1>:ud r255.8<0;1,0>:ub
        sync.nop null {A@1}
(W)     add (1|M0) r3.0<1>:ud r3.0<0;1,0>:ud r3.2<0;1,0>:ud
        sync.nop null {A@1}
(W)     shl (1|M0) r3.1<1>:ud r3.0<0;1,0>:ud 3:w
(W)     mul (1|M0) r5.0<1>:ud r3.0<0;1,0>:ud 11264:uw
        sync.nop null {A@1}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r2.6<0;1,0>:ud
(W)     mov (1|M0) r4.0<1>:ud r2.4<0;1,0>:ud
(W)     mov (1|M0) a0.0<1>:ud r2.5<0;1,0>:ud
(W)     mov (1|M0) a0.2<1>:ud r2.7<0;1,0>:ud
(W)     cmp (1|M0) (ge)f0.0 null<1>:ud r3.1<0;1,0>:ud r2.1<0;1,0>:ud
        sync.nop null {A@1}
(W&f0.0) jmpi Lend
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r2.3<0;1,0>:ud 1:ud
        sync.nop null {A@1}
(W&f0.0) jmpi Ltokens1
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r2.3<0;1,0>:ud 2:ud
        sync.nop null {A@1}
(W&f0.0) jmpi Ltokens2
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r2.3<0;1,0>:ud 3:ud
        sync.nop null {A@1}
(W&f0.0) jmpi Ltokens3
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r2.3<0;1,0>:ud 4:ud
        sync.nop null {A@1}
(W&f0.0) jmpi Ltokens4
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r2.3<0;1,0>:ud 5:ud
        sync.nop null {A@1}
(W&f0.0) jmpi Ltokens5
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r2.3<0;1,0>:ud 6:ud
        sync.nop null {A@1}
(W&f0.0) jmpi Ltokens6
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r2.3<0;1,0>:ud 7:ud
        sync.nop null {A@1}
(W&f0.0) jmpi Ltokens7
Ltokens8:
(W)     add (1|M0) r8.0<1>:ud r4.0<0;1,0>:ud 0:ud
(W)     add (1|M0) r9.0<1>:ud r4.0<0;1,0>:ud 8192:ud
(W)     add (1|M0) r10.0<1>:ud r4.0<0;1,0>:ud 16384:ud
(W)     add (1|M0) r11.0<1>:ud r4.0<0;1,0>:ud 24576:ud
(W)     add (1|M0) r12.0<1>:ud r4.0<0;1,0>:ud 32768:ud
(W)     add (1|M0) r13.0<1>:ud r4.0<0;1,0>:ud 40960:ud
(W)     add (1|M0) r14.0<1>:ud r4.0<0;1,0>:ud 49152:ud
(W)     add (1|M0) r15.0<1>:ud r4.0<0;1,0>:ud 57344:ud
(W)     mov (1|M0) r28.0<1>:ud 0x0F0F0F0F:ud
(W)     mov (1|M0) r3.4<1>:ud 0:ud
(W)     mov (1|M0) r3.6<1>:ud r5.0<0;1,0>:ud
(W)     mov (8|M0) r30.0<1>:uw 0x76543210:v
        sync.nop null {A@1}
(W)     shl (8|M0) r5.0<1>:ud r30.0<1;1,0>:uw 4:w
(W)     shl (8|M0) r6.0<1>:ud r30.0<1;1,0>:uw 5:w
        sync.nop null {A@1}
(W)     add (8|M0) r5.0<1>:ud r5.0<1;1,0>:ud r3.6<0;1,0>:ud
(W)     add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud r3.6<0;1,0>:ud
        sync.nop null {A@1}
(W)     add (8|M0) r7.0<1>:ud r6.0<1;1,0>:ud 384:ud
(W)     add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud 128:ud
        sync.nop null {A@1}
        send.ugm (8|M0) r64 r5 null:0 a0.2 0x22403500 {ExBSO,$8}
        send.ugm (8|M0) r56 r6 null:0 a0.2 0x22804500 {ExBSO,$9}
        send.ugm (8|M0) r80 r7 null:0 a0.2 0x22804500 {ExBSO,$10}
(W)     send.ugm (1|M0) r128 r8 null:0 a0.0 0x2240E500 {ExBSO,$0}
(W)     send.ugm (1|M0) r136 r9 null:0 a0.0 0x2240E500 {ExBSO,$1}
(W)     send.ugm (1|M0) r144 r10 null:0 a0.0 0x2240E500 {ExBSO,$2}
(W)     send.ugm (1|M0) r152 r11 null:0 a0.0 0x2240E500 {ExBSO,$3}
(W)     send.ugm (1|M0) r160 r12 null:0 a0.0 0x2240E500 {ExBSO,$4}
(W)     send.ugm (1|M0) r168 r13 null:0 a0.0 0x2240E500 {ExBSO,$5}
(W)     send.ugm (1|M0) r176 r14 null:0 a0.0 0x2240E500 {ExBSO,$6}
(W)     send.ugm (1|M0) r184 r15 null:0 a0.0 0x2240E500 {ExBSO,$7}
(W)     add (1|M0) r8.0<1>:ud r8.0<0;1,0>:ud 128:ud {$0.src}
(W)     add (1|M0) r9.0<1>:ud r9.0<0;1,0>:ud 128:ud {$1.src}
(W)     add (1|M0) r10.0<1>:ud r10.0<0;1,0>:ud 128:ud {$2.src}
(W)     add (1|M0) r11.0<1>:ud r11.0<0;1,0>:ud 128:ud {$3.src}
(W)     add (1|M0) r12.0<1>:ud r12.0<0;1,0>:ud 128:ud {$4.src}
(W)     add (1|M0) r13.0<1>:ud r13.0<0;1,0>:ud 128:ud {$5.src}
(W)     add (1|M0) r14.0<1>:ud r14.0<0;1,0>:ud 128:ud {$6.src}
(W)     add (1|M0) r15.0<1>:ud r15.0<0;1,0>:ud 128:ud {$7.src}
        sync.nop null {A@1}
        mov (8|M0) r96.0<1>:f 0.0:f
        mov (8|M0) r97.0<1>:f 0.0:f
        mov (8|M0) r98.0<1>:f 0.0:f
        mov (8|M0) r99.0<1>:f 0.0:f
        mov (8|M0) r100.0<1>:f 0.0:f
        mov (8|M0) r101.0<1>:f 0.0:f
        mov (8|M0) r102.0<1>:f 0.0:f
        mov (8|M0) r103.0<1>:f 0.0:f
        mov (8|M0) r104.0<1>:f 0.0:f
        mov (8|M0) r105.0<1>:f 0.0:f
        mov (8|M0) r106.0<1>:f 0.0:f
        mov (8|M0) r107.0<1>:f 0.0:f
        mov (8|M0) r108.0<1>:f 0.0:f
        mov (8|M0) r109.0<1>:f 0.0:f
        mov (8|M0) r110.0<1>:f 0.0:f
        mov (8|M0) r111.0<1>:f 0.0:f
        mov (8|M0) r112.0<1>:f 0.0:f
        mov (8|M0) r113.0<1>:f 0.0:f
        mov (8|M0) r114.0<1>:f 0.0:f
        mov (8|M0) r115.0<1>:f 0.0:f
        mov (8|M0) r116.0<1>:f 0.0:f
        mov (8|M0) r117.0<1>:f 0.0:f
        mov (8|M0) r118.0<1>:f 0.0:f
        mov (8|M0) r119.0<1>:f 0.0:f
        mov (8|M0) r120.0<1>:f 0.0:f
        mov (8|M0) r121.0<1>:f 0.0:f
        mov (8|M0) r122.0<1>:f 0.0:f
        mov (8|M0) r123.0<1>:f 0.0:f
        mov (8|M0) r124.0<1>:f 0.0:f
        mov (8|M0) r125.0<1>:f 0.0:f
        mov (8|M0) r126.0<1>:f 0.0:f
        mov (8|M0) r127.0<1>:f 0.0:f
        mov (8|M0) r192.0<1>:f 0.0:f
        mov (8|M0) r193.0<1>:f 0.0:f
        mov (8|M0) r194.0<1>:f 0.0:f
        mov (8|M0) r195.0<1>:f 0.0:f
        mov (8|M0) r196.0<1>:f 0.0:f
        mov (8|M0) r197.0<1>:f 0.0:f
        mov (8|M0) r198.0<1>:f 0.0:f
        mov (8|M0) r199.0<1>:f 0.0:f
        mov (8|M0) r200.0<1>:f 0.0:f
        mov (8|M0) r201.0<1>:f 0.0:f
        mov (8|M0) r202.0<1>:f 0.0:f
        mov (8|M0) r203.0<1>:f 0.0:f
        mov (8|M0) r204.0<1>:f 0.0:f
        mov (8|M0) r205.0<1>:f 0.0:f
        mov (8|M0) r206.0<1>:f 0.0:f
        mov (8|M0) r207.0<1>:f 0.0:f
        mov (8|M0) r208.0<1>:f 0.0:f
        mov (8|M0) r209.0<1>:f 0.0:f
        mov (8|M0) r210.0<1>:f 0.0:f
        mov (8|M0) r211.0<1>:f 0.0:f
        mov (8|M0) r212.0<1>:f 0.0:f
        mov (8|M0) r213.0<1>:f 0.0:f
        mov (8|M0) r214.0<1>:f 0.0:f
        mov (8|M0) r215.0<1>:f 0.0:f
        mov (8|M0) r216.0<1>:f 0.0:f
        mov (8|M0) r217.0<1>:f 0.0:f
        mov (8|M0) r218.0<1>:f 0.0:f
        mov (8|M0) r219.0<1>:f 0.0:f
        mov (8|M0) r220.0<1>:f 0.0:f
        mov (8|M0) r221.0<1>:f 0.0:f
        mov (8|M0) r222.0<1>:f 0.0:f
        mov (8|M0) r223.0<1>:f 0.0:f
        sync.allwr ($0,$1,$2,$3,$4,$5,$6,$7)
(W)     send.ugm (1|M0) r132 r8 null:0 a0.0 0x2240E500 {ExBSO,$0}
(W)     send.ugm (1|M0) r140 r9 null:0 a0.0 0x2240E500 {ExBSO,$1}
(W)     send.ugm (1|M0) r148 r10 null:0 a0.0 0x2240E500 {ExBSO,$2}
(W)     send.ugm (1|M0) r156 r11 null:0 a0.0 0x2240E500 {ExBSO,$3}
(W)     send.ugm (1|M0) r164 r12 null:0 a0.0 0x2240E500 {ExBSO,$4}
(W)     send.ugm (1|M0) r172 r13 null:0 a0.0 0x2240E500 {ExBSO,$5}
(W)     send.ugm (1|M0) r180 r14 null:0 a0.0 0x2240E500 {ExBSO,$6}
(W)     send.ugm (1|M0) r188 r15 null:0 a0.0 0x2240E500 {ExBSO,$7}
Lpanelt8:
(W)     and (1|M0) r3.5<1>:ud r3.4<0;1,0>:ud 3:ud
        sync.nop null {A@1}
(W)     cmp (1|M0) (ne)f0.0 null<1>:ud r3.5<0;1,0>:ud 0:ud
        sync.nop null {A@1}
(W&f0.0) jmpi Lscaledt8
        sync.allwr ($8,$9)
        mov (8|M0) r20.0<1>:f r64.0<2;1,0>:hf
        shr (8|M0) r21.0<1>:ud r64.0<1;1,0>:ud 16:uw
        sync.nop null {A@1}
        mov (8|M0) r21.0<1>:f -r21.0<2;1,0>:hf
        and (8|M0) r16.0<1>:ud r65.0<1;1,0>:ud 0x3F3F3F3F:ud
        and (8|M0) r18.0<1>:ud r66.0<1;1,0>:ud 0x3F3F3F3F:ud
        shr (8|M0) r17.0<1>:ud r65.0<1;1,0>:ud 2:w
        shr (8|M0) r19.0<1>:ud r66.0<1;1,0>:ud 2:w
        shr (8|M0) r24.0<1>:ud r67.0<1;1,0>:ud 4:w
        sync.nop null {A@1}
        and (8|M0) r17.0<1>:ud r17.0<1;1,0>:ud 0x30303030:ud
        and (8|M0) r19.0<1>:ud r19.0<1;1,0>:ud 0x30303030:ud
        sync.nop null {A@1}
        bfn.0xF8 (8|M0) r17.0<1>:ud r67.0<1;0>:ud r28.0<0;0>:ud r17.0<1>:ud
        bfn.0xF8 (8|M0) r19.0<1>:ud r24.0<1;0>:ud r28.0<0;0>:ud r19.0<1>:ud
        mov (8|M0) r48.0<1>:ud r56.0<1;1,0>:ud
        mov (8|M0) r49.0<1>:ud r57.0<1;1,0>:ud
        mov (8|M0) r50.0<1>:ud r58.0<1;1,0>:ud
        mov (8|M0) r51.0<1>:ud r59.0<1;1,0>:ud
        mov (8|M0) r52.0<1>:ud r60.0<1;1,0>:ud
        mov (8|M0) r53.0<1>:ud r61.0<1;1,0>:ud
        mov (8|M0) r54.0<1>:ud r62.0<1;1,0>:ud
        mov (8|M0) r55.0<1>:ud r63.0<1;1,0>:ud
(W)     cmp (1|M0) (ge)f0.0 null<1>:ud r3.4<0;1,0>:ud 28:ud
        sync.nop null {A@1}
(W&f0.0) jmpi Lscaledt8
(W)     add (8|M0) r5.0<1>:ud r5.0<1;1,0>:ud 1408:ud {$8.src}
(W)     add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud 1408:ud {$9.src}
        sync.nop null {A@1}
        send.ugm (8|M0) r64 r5 null:0 a0.2 0x22403500 {ExBSO,$8}
        send.ugm (8|M0) r56 r6 null:0 a0.2 0x22804500 {ExBSO,$9}
Lscaledt8:
        sync.nop null {A@1}
        sync.nop null {$10.dst}
        mov (8|M0) r72.0<1>:ud r80.0<1;1,0>:ud
        mov (8|M0) r73.0<1>:ud r81.0<1;1,0>:ud
        mov (8|M0) r74.0<1>:ud r82.0<1;1,0>:ud
        mov (8|M0) r75.0<1>:ud r83.0<1;1,0>:ud
        mov (8|M0) r76.0<1>:ud r84.0<1;1,0>:ud
        mov (8|M0) r77.0<1>:ud r85.0<1;1,0>:ud
        mov (8|M0) r78.0<1>:ud r86.0<1;1,0>:ud
        mov (8|M0) r79.0<1>:ud r87.0<1;1,0>:ud
(W)     cmp (1|M0) (lt)f1.0 null<1>:ud r3.4<0;1,0>:ud 31:ud
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r3.5<0;1,0>:ud 3:ud
        sync.nop null {A@1}
(W&~f1.0) jmpi Lloadedt8
(W)     add (8|M0) r7.0<1>:ud r7.0<1;1,0>:ud 256:ud
        sync.nop null {A@1}
(W)     mov (1|M0) r3.6<1>:ud 0:ud
        sync.nop null {A@1}
(W&f0.0) mov (1|M0) r3.6<1>:ud 384:ud
        sync.nop null {A@1}
(W)     add (8|M0) r7.0<1>:ud r7.0<1;1,0>:ud r3.6<0;1,0>:ud
        sync.nop null {A@1}
        send.ugm (8|M0) r80 r7 null:0 a0.2 0x22804500 {ExBSO,$10}
Lloadedt8:
        mov (8|M0) r22.0<4>:ub r16.0<4;1,0>:ub {A@1}
        mov (8|M0) r23.0<4>:ub r18.0<4;1,0>:ub
        sync.nop null {A@1}
        mov (8|M0) r22.0<1>:f r22.0<4;1,0>:ub
        mov (8|M0) r23.0<1>:f r23.0<4;1,0>:ub
        sync.nop null {A@1}
        mul (8|M0) r22.0<1>:f r20.0<1;1,0>:f r22.0<1;1,0>:f
        mul (8|M0) r23.0<1>:f r21.0<1;1,0>:f r23.0<1;1,0>:f
        ror (8|M0) r24.0<1>:ud r48.0<1;1,0>:ud 28:ud
        ror (8|M0) r25.0<1>:ud r49.0<1;1,0>:ud 28:ud
        ror (8|M0) r26.0<1>:ud r50.0<1;1,0>:ud 28:ud
        ror (8|M0) r27.0<1>:ud r51.0<1;1,0>:ud 28:ud
        and (8|M0) r24.0<1>:ud r24.0<1;1,0>:ud 0x10101010:ud {I@4}
        and (8|M0) r25.0<1>:ud r25.0<1;1,0>:ud 0x10101010:ud {I@4}
        and (8|M0) r26.0<1>:ud r26.0<1;1,0>:ud 0x10101010:ud {I@4}
        and (8|M0) r27.0<1>:ud r27.0<1;1,0>:ud 0x10101010:ud {I@4}
        bfn.0xF8 (8|M0) r24.0<1>:ud r72.0<1;0>:ud r28.0<0;0>:ud r24.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r25.0<1>:ud r73.0<1;0>:ud r28.0<0;0>:ud r25.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r26.0<1>:ud r74.0<1;0>:ud r28.0<0;0>:ud r26.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r27.0<1>:ud r75.0<1;0>:ud r28.0<0;0>:ud r27.0<1>:ud {I@4}
        sync.nop null {A@1}
        mov (8|M0) r35.0<4>:ub r24.3<4;1,0>:ub
        mov (8|M0) r39.0<4>:ub r25.3<4;1,0>:ub
        mov (8|M0) r43.0<4>:ub r26.3<4;1,0>:ub
        mov (8|M0) r47.0<4>:ub r27.3<4;1,0>:ub
        mov (8|M0) r34.0<4>:ub r24.2<4;1,0>:ub
        mov (8|M0) r38.0<4>:ub r25.2<4;1,0>:ub
        mov (8|M0) r42.0<4>:ub r26.2<4;1,0>:ub
        mov (8|M0) r46.0<4>:ub r27.2<4;1,0>:ub
        mov (8|M0) r33.0<4>:ub r24.1<4;1,0>:ub
        mov (8|M0) r37.0<4>:ub r25.1<4;1,0>:ub
        mov (8|M0) r41.0<4>:ub r26.1<4;1,0>:ub
        mov (8|M0) r45.0<4>:ub r27.1<4;1,0>:ub
        sync.nop null {A@1}
        mov (8|M0) r35.0<1>:f r35.0<4;1,0>:ub
        mov (8|M0) r39.0<1>:f r39.0<4;1,0>:ub
        mov (8|M0) r43.0<1>:f r43.0<4;1,0>:ub
        mov (8|M0) r47.0<1>:f r47.0<4;1,0>:ub
        mov (8|M0) r34.0<1>:f r34.0<4;1,0>:ub
        mov (8|M0) r38.0<1>:f r38.0<4;1,0>:ub
        mov (8|M0) r42.0<1>:f r42.0<4;1,0>:ub
        mov (8|M0) r46.0<1>:f r46.0<4;1,0>:ub
        mov (8|M0) r33.0<1>:f r33.0<4;1,0>:ub
        mov (8|M0) r37.0<1>:f r37.0<4;1,0>:ub
        mov (8|M0) r41.0<1>:f r41.0<4;1,0>:ub
        mov (8|M0) r45.0<1>:f r45.0<4;1,0>:ub
        mov (8|M0) r32.0<1>:f r24.0<4;1,0>:ub
        mov (8|M0) r36.0<1>:f r25.0<4;1,0>:ub
        mov (8|M0) r40.0<1>:f r26.0<4;1,0>:ub
        mov (8|M0) r44.0<1>:f r27.0<4;1,0>:ub
        mad (8|M0) r35.0<1>:f r23.0<1;0>:f r35.0<1;0>:f r22.0<1>:f {A@1}
        mad (8|M0) r39.0<1>:f r23.0<1;0>:f r39.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r43.0<1>:f r23.0<1;0>:f r43.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r47.0<1>:f r23.0<1;0>:f r47.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r34.0<1>:f r23.0<1;0>:f r34.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r38.0<1>:f r23.0<1;0>:f r38.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r42.0<1>:f r23.0<1;0>:f r42.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r46.0<1>:f r23.0<1;0>:f r46.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r33.0<1>:f r23.0<1;0>:f r33.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r37.0<1>:f r23.0<1;0>:f r37.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r41.0<1>:f r23.0<1;0>:f r41.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r45.0<1>:f r23.0<1;0>:f r45.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r32.0<1>:f r23.0<1;0>:f r32.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r36.0<1>:f r23.0<1;0>:f r36.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r40.0<1>:f r23.0<1;0>:f r40.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r44.0<1>:f r23.0<1;0>:f r44.0<1;0>:f r22.0<1>:f {F@7}
        sync.nop null {A@1}
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r128.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r128.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r129.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r129.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r136.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r136.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r137.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r137.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r128.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r128.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r129.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r129.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r136.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r136.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r137.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r137.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r128.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r128.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r129.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r129.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r136.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r136.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r137.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r137.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r128.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r128.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r129.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r129.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r136.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r136.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r137.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r137.4<0>:f
        add (8|M0) r96.0<1>:f r96.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r97.0<1>:f r97.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r98.0<1>:f r98.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r99.0<1>:f r99.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r104.0<1>:f r104.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r105.0<1>:f r105.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r106.0<1>:f r106.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r107.0<1>:f r107.0<1;1,0>:f acc7.0<1;1,0>:f
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r144.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r144.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r145.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r145.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r152.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r152.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r153.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r153.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r144.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r144.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r145.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r145.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r152.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r152.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r153.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r153.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r144.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r144.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r145.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r145.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r152.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r152.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r153.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r153.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r144.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r144.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r145.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r145.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r152.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r152.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r153.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r153.4<0>:f
        add (8|M0) r112.0<1>:f r112.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r113.0<1>:f r113.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r114.0<1>:f r114.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r115.0<1>:f r115.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r120.0<1>:f r120.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r121.0<1>:f r121.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r122.0<1>:f r122.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r123.0<1>:f r123.0<1;1,0>:f acc7.0<1;1,0>:f
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r160.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r160.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r161.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r161.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r168.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r168.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r169.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r169.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r160.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r160.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r161.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r161.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r168.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r168.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r169.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r169.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r160.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r160.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r161.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r161.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r168.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r168.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r169.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r169.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r160.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r160.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r161.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r161.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r168.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r168.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r169.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r169.4<0>:f
        add (8|M0) r192.0<1>:f r192.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r193.0<1>:f r193.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r194.0<1>:f r194.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r195.0<1>:f r195.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r200.0<1>:f r200.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r201.0<1>:f r201.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r202.0<1>:f r202.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r203.0<1>:f r203.0<1;1,0>:f acc7.0<1;1,0>:f
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r176.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r176.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r177.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r177.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r184.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r184.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r185.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r185.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r176.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r176.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r177.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r177.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r184.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r184.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r185.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r185.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r176.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r176.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r177.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r177.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r184.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r184.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r185.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r185.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r176.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r176.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r177.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r177.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r184.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r184.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r185.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r185.4<0>:f
        add (8|M0) r208.0<1>:f r208.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r209.0<1>:f r209.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r210.0<1>:f r210.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r211.0<1>:f r211.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r216.0<1>:f r216.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r217.0<1>:f r217.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r218.0<1>:f r218.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r219.0<1>:f r219.0<1;1,0>:f acc7.0<1;1,0>:f
        ror (8|M0) r24.0<1>:ud r52.0<1;1,0>:ud 28:ud
        ror (8|M0) r25.0<1>:ud r53.0<1;1,0>:ud 28:ud
        ror (8|M0) r26.0<1>:ud r54.0<1;1,0>:ud 28:ud
        ror (8|M0) r27.0<1>:ud r55.0<1;1,0>:ud 28:ud
        and (8|M0) r24.0<1>:ud r24.0<1;1,0>:ud 0x10101010:ud {I@4}
        and (8|M0) r25.0<1>:ud r25.0<1;1,0>:ud 0x10101010:ud {I@4}
        and (8|M0) r26.0<1>:ud r26.0<1;1,0>:ud 0x10101010:ud {I@4}
        and (8|M0) r27.0<1>:ud r27.0<1;1,0>:ud 0x10101010:ud {I@4}
        bfn.0xF8 (8|M0) r24.0<1>:ud r76.0<1;0>:ud r28.0<0;0>:ud r24.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r25.0<1>:ud r77.0<1;0>:ud r28.0<0;0>:ud r25.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r26.0<1>:ud r78.0<1;0>:ud r28.0<0;0>:ud r26.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r27.0<1>:ud r79.0<1;0>:ud r28.0<0;0>:ud r27.0<1>:ud {I@4}
        sync.nop null {A@1}
        mov (8|M0) r35.0<4>:ub r24.3<4;1,0>:ub
        mov (8|M0) r39.0<4>:ub r25.3<4;1,0>:ub
        mov (8|M0) r43.0<4>:ub r26.3<4;1,0>:ub
        mov (8|M0) r47.0<4>:ub r27.3<4;1,0>:ub
        mov (8|M0) r34.0<4>:ub r24.2<4;1,0>:ub
        mov (8|M0) r38.0<4>:ub r25.2<4;1,0>:ub
        mov (8|M0) r42.0<4>:ub r26.2<4;1,0>:ub
        mov (8|M0) r46.0<4>:ub r27.2<4;1,0>:ub
        mov (8|M0) r33.0<4>:ub r24.1<4;1,0>:ub
        mov (8|M0) r37.0<4>:ub r25.1<4;1,0>:ub
        mov (8|M0) r41.0<4>:ub r26.1<4;1,0>:ub
        mov (8|M0) r45.0<4>:ub r27.1<4;1,0>:ub
        sync.nop null {A@1}
        mov (8|M0) r35.0<1>:f r35.0<4;1,0>:ub
        mov (8|M0) r39.0<1>:f r39.0<4;1,0>:ub
        mov (8|M0) r43.0<1>:f r43.0<4;1,0>:ub
        mov (8|M0) r47.0<1>:f r47.0<4;1,0>:ub
        mov (8|M0) r34.0<1>:f r34.0<4;1,0>:ub
        mov (8|M0) r38.0<1>:f r38.0<4;1,0>:ub
        mov (8|M0) r42.0<1>:f r42.0<4;1,0>:ub
        mov (8|M0) r46.0<1>:f r46.0<4;1,0>:ub
        mov (8|M0) r33.0<1>:f r33.0<4;1,0>:ub
        mov (8|M0) r37.0<1>:f r37.0<4;1,0>:ub
        mov (8|M0) r41.0<1>:f r41.0<4;1,0>:ub
        mov (8|M0) r45.0<1>:f r45.0<4;1,0>:ub
        mov (8|M0) r32.0<1>:f r24.0<4;1,0>:ub
        mov (8|M0) r36.0<1>:f r25.0<4;1,0>:ub
        mov (8|M0) r40.0<1>:f r26.0<4;1,0>:ub
        mov (8|M0) r44.0<1>:f r27.0<4;1,0>:ub
        mad (8|M0) r35.0<1>:f r23.0<1;0>:f r35.0<1;0>:f r22.0<1>:f {A@1}
        mad (8|M0) r39.0<1>:f r23.0<1;0>:f r39.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r43.0<1>:f r23.0<1;0>:f r43.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r47.0<1>:f r23.0<1;0>:f r47.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r34.0<1>:f r23.0<1;0>:f r34.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r38.0<1>:f r23.0<1;0>:f r38.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r42.0<1>:f r23.0<1;0>:f r42.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r46.0<1>:f r23.0<1;0>:f r46.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r33.0<1>:f r23.0<1;0>:f r33.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r37.0<1>:f r23.0<1;0>:f r37.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r41.0<1>:f r23.0<1;0>:f r41.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r45.0<1>:f r23.0<1;0>:f r45.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r32.0<1>:f r23.0<1;0>:f r32.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r36.0<1>:f r23.0<1;0>:f r36.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r40.0<1>:f r23.0<1;0>:f r40.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r44.0<1>:f r23.0<1;0>:f r44.0<1;0>:f r22.0<1>:f {F@7}
        sync.nop null {A@1}
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r130.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r130.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r131.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r131.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r138.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r138.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r139.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r139.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r130.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r130.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r131.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r131.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r138.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r138.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r139.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r139.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r130.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r130.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r131.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r131.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r138.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r138.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r139.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r139.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r130.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r130.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r131.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r131.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r138.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r138.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r139.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r139.4<0>:f
        add (8|M0) r100.0<1>:f r100.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r101.0<1>:f r101.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r102.0<1>:f r102.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r103.0<1>:f r103.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r108.0<1>:f r108.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r109.0<1>:f r109.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r110.0<1>:f r110.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r111.0<1>:f r111.0<1;1,0>:f acc7.0<1;1,0>:f
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r146.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r146.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r147.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r147.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r154.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r154.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r155.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r155.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r146.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r146.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r147.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r147.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r154.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r154.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r155.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r155.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r146.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r146.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r147.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r147.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r154.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r154.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r155.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r155.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r146.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r146.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r147.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r147.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r154.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r154.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r155.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r155.4<0>:f
        add (8|M0) r116.0<1>:f r116.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r117.0<1>:f r117.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r118.0<1>:f r118.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r119.0<1>:f r119.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r124.0<1>:f r124.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r125.0<1>:f r125.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r126.0<1>:f r126.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r127.0<1>:f r127.0<1;1,0>:f acc7.0<1;1,0>:f
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r162.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r162.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r163.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r163.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r170.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r170.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r171.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r171.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r162.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r162.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r163.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r163.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r170.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r170.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r171.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r171.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r162.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r162.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r163.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r163.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r170.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r170.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r171.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r171.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r162.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r162.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r163.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r163.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r170.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r170.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r171.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r171.4<0>:f
        add (8|M0) r196.0<1>:f r196.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r197.0<1>:f r197.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r198.0<1>:f r198.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r199.0<1>:f r199.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r204.0<1>:f r204.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r205.0<1>:f r205.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r206.0<1>:f r206.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r207.0<1>:f r207.0<1;1,0>:f acc7.0<1;1,0>:f
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r178.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r178.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r179.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r179.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r186.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r186.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r187.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r187.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r178.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r178.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r179.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r179.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r186.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r186.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r187.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r187.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r178.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r178.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r179.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r179.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r186.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r186.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r187.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r187.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r178.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r178.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r179.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r179.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r186.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r186.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r187.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r187.4<0>:f
        add (8|M0) r212.0<1>:f r212.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r213.0<1>:f r213.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r214.0<1>:f r214.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r215.0<1>:f r215.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r220.0<1>:f r220.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r221.0<1>:f r221.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r222.0<1>:f r222.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r223.0<1>:f r223.0<1;1,0>:f acc7.0<1;1,0>:f
        sync.allwr ($0,$1,$2,$3,$4,$5,$6,$7)
        sync.nop null {A@1}
(W&~f1.0) jmpi Lhalf0t8
(W)     add (1|M0) r8.0<1>:ud r8.0<0;1,0>:ud 128:ud {$0.src}
(W)     add (1|M0) r9.0<1>:ud r9.0<0;1,0>:ud 128:ud {$1.src}
(W)     add (1|M0) r10.0<1>:ud r10.0<0;1,0>:ud 128:ud {$2.src}
(W)     add (1|M0) r11.0<1>:ud r11.0<0;1,0>:ud 128:ud {$3.src}
(W)     add (1|M0) r12.0<1>:ud r12.0<0;1,0>:ud 128:ud {$4.src}
(W)     add (1|M0) r13.0<1>:ud r13.0<0;1,0>:ud 128:ud {$5.src}
(W)     add (1|M0) r14.0<1>:ud r14.0<0;1,0>:ud 128:ud {$6.src}
(W)     add (1|M0) r15.0<1>:ud r15.0<0;1,0>:ud 128:ud {$7.src}
        sync.nop null {A@1}
(W)     send.ugm (1|M0) r128 r8 null:0 a0.0 0x2240E500 {ExBSO,$0}
(W)     send.ugm (1|M0) r136 r9 null:0 a0.0 0x2240E500 {ExBSO,$1}
(W)     send.ugm (1|M0) r144 r10 null:0 a0.0 0x2240E500 {ExBSO,$2}
(W)     send.ugm (1|M0) r152 r11 null:0 a0.0 0x2240E500 {ExBSO,$3}
(W)     send.ugm (1|M0) r160 r12 null:0 a0.0 0x2240E500 {ExBSO,$4}
(W)     send.ugm (1|M0) r168 r13 null:0 a0.0 0x2240E500 {ExBSO,$5}
(W)     send.ugm (1|M0) r176 r14 null:0 a0.0 0x2240E500 {ExBSO,$6}
(W)     send.ugm (1|M0) r184 r15 null:0 a0.0 0x2240E500 {ExBSO,$7}
Lhalf0t8:
        mov (8|M0) r22.0<4>:ub r16.1<4;1,0>:ub {A@1}
        mov (8|M0) r23.0<4>:ub r18.1<4;1,0>:ub
        sync.nop null {A@1}
        mov (8|M0) r22.0<1>:f r22.0<4;1,0>:ub
        mov (8|M0) r23.0<1>:f r23.0<4;1,0>:ub
        sync.nop null {A@1}
        mul (8|M0) r22.0<1>:f r20.0<1;1,0>:f r22.0<1;1,0>:f
        mul (8|M0) r23.0<1>:f r21.0<1;1,0>:f r23.0<1;1,0>:f
        ror (8|M0) r24.0<1>:ud r48.0<1;1,0>:ud 29:ud
        ror (8|M0) r25.0<1>:ud r49.0<1;1,0>:ud 29:ud
        ror (8|M0) r26.0<1>:ud r50.0<1;1,0>:ud 29:ud
        ror (8|M0) r27.0<1>:ud r51.0<1;1,0>:ud 29:ud
        shr (8|M0) r72.0<1>:ud r72.0<1;1,0>:ud 4:w
        shr (8|M0) r73.0<1>:ud r73.0<1;1,0>:ud 4:w
        shr (8|M0) r74.0<1>:ud r74.0<1;1,0>:ud 4:w
        shr (8|M0) r75.0<1>:ud r75.0<1;1,0>:ud 4:w
        and (8|M0) r24.0<1>:ud r24.0<1;1,0>:ud 0x10101010:ud {I@7}
        and (8|M0) r25.0<1>:ud r25.0<1;1,0>:ud 0x10101010:ud {I@7}
        and (8|M0) r26.0<1>:ud r26.0<1;1,0>:ud 0x10101010:ud {I@7}
        and (8|M0) r27.0<1>:ud r27.0<1;1,0>:ud 0x10101010:ud {I@7}
        bfn.0xF8 (8|M0) r24.0<1>:ud r72.0<1;0>:ud r28.0<0;0>:ud r24.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r25.0<1>:ud r73.0<1;0>:ud r28.0<0;0>:ud r25.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r26.0<1>:ud r74.0<1;0>:ud r28.0<0;0>:ud r26.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r27.0<1>:ud r75.0<1;0>:ud r28.0<0;0>:ud r27.0<1>:ud {I@4}
        sync.nop null {A@1}
        mov (8|M0) r35.0<4>:ub r24.3<4;1,0>:ub
        mov (8|M0) r39.0<4>:ub r25.3<4;1,0>:ub
        mov (8|M0) r43.0<4>:ub r26.3<4;1,0>:ub
        mov (8|M0) r47.0<4>:ub r27.3<4;1,0>:ub
        mov (8|M0) r34.0<4>:ub r24.2<4;1,0>:ub
        mov (8|M0) r38.0<4>:ub r25.2<4;1,0>:ub
        mov (8|M0) r42.0<4>:ub r26.2<4;1,0>:ub
        mov (8|M0) r46.0<4>:ub r27.2<4;1,0>:ub
        mov (8|M0) r33.0<4>:ub r24.1<4;1,0>:ub
        mov (8|M0) r37.0<4>:ub r25.1<4;1,0>:ub
        mov (8|M0) r41.0<4>:ub r26.1<4;1,0>:ub
        mov (8|M0) r45.0<4>:ub r27.1<4;1,0>:ub
        sync.nop null {A@1}
        mov (8|M0) r35.0<1>:f r35.0<4;1,0>:ub
        mov (8|M0) r39.0<1>:f r39.0<4;1,0>:ub
        mov (8|M0) r43.0<1>:f r43.0<4;1,0>:ub
        mov (8|M0) r47.0<1>:f r47.0<4;1,0>:ub
        mov (8|M0) r34.0<1>:f r34.0<4;1,0>:ub
        mov (8|M0) r38.0<1>:f r38.0<4;1,0>:ub
        mov (8|M0) r42.0<1>:f r42.0<4;1,0>:ub
        mov (8|M0) r46.0<1>:f r46.0<4;1,0>:ub
        mov (8|M0) r33.0<1>:f r33.0<4;1,0>:ub
        mov (8|M0) r37.0<1>:f r37.0<4;1,0>:ub
        mov (8|M0) r41.0<1>:f r41.0<4;1,0>:ub
        mov (8|M0) r45.0<1>:f r45.0<4;1,0>:ub
        mov (8|M0) r32.0<1>:f r24.0<4;1,0>:ub
        mov (8|M0) r36.0<1>:f r25.0<4;1,0>:ub
        mov (8|M0) r40.0<1>:f r26.0<4;1,0>:ub
        mov (8|M0) r44.0<1>:f r27.0<4;1,0>:ub
        mad (8|M0) r35.0<1>:f r23.0<1;0>:f r35.0<1;0>:f r22.0<1>:f {A@1}
        mad (8|M0) r39.0<1>:f r23.0<1;0>:f r39.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r43.0<1>:f r23.0<1;0>:f r43.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r47.0<1>:f r23.0<1;0>:f r47.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r34.0<1>:f r23.0<1;0>:f r34.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r38.0<1>:f r23.0<1;0>:f r38.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r42.0<1>:f r23.0<1;0>:f r42.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r46.0<1>:f r23.0<1;0>:f r46.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r33.0<1>:f r23.0<1;0>:f r33.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r37.0<1>:f r23.0<1;0>:f r37.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r41.0<1>:f r23.0<1;0>:f r41.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r45.0<1>:f r23.0<1;0>:f r45.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r32.0<1>:f r23.0<1;0>:f r32.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r36.0<1>:f r23.0<1;0>:f r36.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r40.0<1>:f r23.0<1;0>:f r40.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r44.0<1>:f r23.0<1;0>:f r44.0<1;0>:f r22.0<1>:f {F@7}
        sync.nop null {A@1}
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r132.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r132.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r133.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r133.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r140.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r140.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r141.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r141.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r132.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r132.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r133.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r133.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r140.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r140.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r141.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r141.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r132.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r132.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r133.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r133.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r140.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r140.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r141.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r141.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r132.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r132.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r133.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r133.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r140.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r140.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r141.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r141.4<0>:f
        add (8|M0) r96.0<1>:f r96.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r97.0<1>:f r97.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r98.0<1>:f r98.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r99.0<1>:f r99.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r104.0<1>:f r104.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r105.0<1>:f r105.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r106.0<1>:f r106.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r107.0<1>:f r107.0<1;1,0>:f acc7.0<1;1,0>:f
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r148.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r148.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r149.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r149.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r156.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r156.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r157.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r157.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r148.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r148.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r149.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r149.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r156.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r156.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r157.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r157.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r148.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r148.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r149.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r149.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r156.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r156.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r157.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r157.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r148.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r148.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r149.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r149.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r156.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r156.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r157.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r157.4<0>:f
        add (8|M0) r112.0<1>:f r112.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r113.0<1>:f r113.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r114.0<1>:f r114.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r115.0<1>:f r115.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r120.0<1>:f r120.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r121.0<1>:f r121.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r122.0<1>:f r122.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r123.0<1>:f r123.0<1;1,0>:f acc7.0<1;1,0>:f
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r164.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r164.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r165.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r165.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r172.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r172.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r173.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r173.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r164.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r164.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r165.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r165.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r172.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r172.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r173.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r173.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r164.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r164.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r165.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r165.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r172.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r172.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r173.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r173.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r164.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r164.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r165.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r165.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r172.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r172.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r173.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r173.4<0>:f
        add (8|M0) r192.0<1>:f r192.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r193.0<1>:f r193.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r194.0<1>:f r194.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r195.0<1>:f r195.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r200.0<1>:f r200.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r201.0<1>:f r201.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r202.0<1>:f r202.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r203.0<1>:f r203.0<1;1,0>:f acc7.0<1;1,0>:f
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r180.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r180.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r181.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r181.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r188.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r188.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r189.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r189.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r180.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r180.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r181.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r181.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r188.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r188.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r189.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r189.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r180.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r180.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r181.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r181.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r188.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r188.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r189.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r189.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r180.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r180.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r181.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r181.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r188.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r188.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r189.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r189.4<0>:f
        add (8|M0) r208.0<1>:f r208.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r209.0<1>:f r209.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r210.0<1>:f r210.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r211.0<1>:f r211.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r216.0<1>:f r216.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r217.0<1>:f r217.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r218.0<1>:f r218.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r219.0<1>:f r219.0<1;1,0>:f acc7.0<1;1,0>:f
        ror (8|M0) r24.0<1>:ud r52.0<1;1,0>:ud 29:ud
        ror (8|M0) r25.0<1>:ud r53.0<1;1,0>:ud 29:ud
        ror (8|M0) r26.0<1>:ud r54.0<1;1,0>:ud 29:ud
        ror (8|M0) r27.0<1>:ud r55.0<1;1,0>:ud 29:ud
        shr (8|M0) r76.0<1>:ud r76.0<1;1,0>:ud 4:w
        shr (8|M0) r77.0<1>:ud r77.0<1;1,0>:ud 4:w
        shr (8|M0) r78.0<1>:ud r78.0<1;1,0>:ud 4:w
        shr (8|M0) r79.0<1>:ud r79.0<1;1,0>:ud 4:w
        and (8|M0) r24.0<1>:ud r24.0<1;1,0>:ud 0x10101010:ud {I@7}
        and (8|M0) r25.0<1>:ud r25.0<1;1,0>:ud 0x10101010:ud {I@7}
        and (8|M0) r26.0<1>:ud r26.0<1;1,0>:ud 0x10101010:ud {I@7}
        and (8|M0) r27.0<1>:ud r27.0<1;1,0>:ud 0x10101010:ud {I@7}
        bfn.0xF8 (8|M0) r24.0<1>:ud r76.0<1;0>:ud r28.0<0;0>:ud r24.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r25.0<1>:ud r77.0<1;0>:ud r28.0<0;0>:ud r25.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r26.0<1>:ud r78.0<1;0>:ud r28.0<0;0>:ud r26.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r27.0<1>:ud r79.0<1;0>:ud r28.0<0;0>:ud r27.0<1>:ud {I@4}
        sync.nop null {A@1}
        mov (8|M0) r35.0<4>:ub r24.3<4;1,0>:ub
        mov (8|M0) r39.0<4>:ub r25.3<4;1,0>:ub
        mov (8|M0) r43.0<4>:ub r26.3<4;1,0>:ub
        mov (8|M0) r47.0<4>:ub r27.3<4;1,0>:ub
        mov (8|M0) r34.0<4>:ub r24.2<4;1,0>:ub
        mov (8|M0) r38.0<4>:ub r25.2<4;1,0>:ub
        mov (8|M0) r42.0<4>:ub r26.2<4;1,0>:ub
        mov (8|M0) r46.0<4>:ub r27.2<4;1,0>:ub
        mov (8|M0) r33.0<4>:ub r24.1<4;1,0>:ub
        mov (8|M0) r37.0<4>:ub r25.1<4;1,0>:ub
        mov (8|M0) r41.0<4>:ub r26.1<4;1,0>:ub
        mov (8|M0) r45.0<4>:ub r27.1<4;1,0>:ub
        sync.nop null {A@1}
        mov (8|M0) r35.0<1>:f r35.0<4;1,0>:ub
        mov (8|M0) r39.0<1>:f r39.0<4;1,0>:ub
        mov (8|M0) r43.0<1>:f r43.0<4;1,0>:ub
        mov (8|M0) r47.0<1>:f r47.0<4;1,0>:ub
        mov (8|M0) r34.0<1>:f r34.0<4;1,0>:ub
        mov (8|M0) r38.0<1>:f r38.0<4;1,0>:ub
        mov (8|M0) r42.0<1>:f r42.0<4;1,0>:ub
        mov (8|M0) r46.0<1>:f r46.0<4;1,0>:ub
        mov (8|M0) r33.0<1>:f r33.0<4;1,0>:ub
        mov (8|M0) r37.0<1>:f r37.0<4;1,0>:ub
        mov (8|M0) r41.0<1>:f r41.0<4;1,0>:ub
        mov (8|M0) r45.0<1>:f r45.0<4;1,0>:ub
        mov (8|M0) r32.0<1>:f r24.0<4;1,0>:ub
        mov (8|M0) r36.0<1>:f r25.0<4;1,0>:ub
        mov (8|M0) r40.0<1>:f r26.0<4;1,0>:ub
        mov (8|M0) r44.0<1>:f r27.0<4;1,0>:ub
        mad (8|M0) r35.0<1>:f r23.0<1;0>:f r35.0<1;0>:f r22.0<1>:f {A@1}
        mad (8|M0) r39.0<1>:f r23.0<1;0>:f r39.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r43.0<1>:f r23.0<1;0>:f r43.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r47.0<1>:f r23.0<1;0>:f r47.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r34.0<1>:f r23.0<1;0>:f r34.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r38.0<1>:f r23.0<1;0>:f r38.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r42.0<1>:f r23.0<1;0>:f r42.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r46.0<1>:f r23.0<1;0>:f r46.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r33.0<1>:f r23.0<1;0>:f r33.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r37.0<1>:f r23.0<1;0>:f r37.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r41.0<1>:f r23.0<1;0>:f r41.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r45.0<1>:f r23.0<1;0>:f r45.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r32.0<1>:f r23.0<1;0>:f r32.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r36.0<1>:f r23.0<1;0>:f r36.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r40.0<1>:f r23.0<1;0>:f r40.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r44.0<1>:f r23.0<1;0>:f r44.0<1;0>:f r22.0<1>:f {F@7}
        sync.nop null {A@1}
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r134.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r134.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r135.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r135.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r142.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r142.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r143.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r143.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r134.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r134.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r135.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r135.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r142.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r142.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r143.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r143.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r134.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r134.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r135.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r135.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r142.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r142.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r143.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r143.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r134.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r134.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r135.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r135.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r142.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r142.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r143.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r143.4<0>:f
        add (8|M0) r100.0<1>:f r100.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r101.0<1>:f r101.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r102.0<1>:f r102.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r103.0<1>:f r103.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r108.0<1>:f r108.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r109.0<1>:f r109.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r110.0<1>:f r110.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r111.0<1>:f r111.0<1;1,0>:f acc7.0<1;1,0>:f
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r150.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r150.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r151.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r151.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r158.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r158.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r159.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r159.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r150.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r150.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r151.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r151.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r158.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r158.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r159.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r159.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r150.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r150.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r151.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r151.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r158.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r158.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r159.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r159.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r150.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r150.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r151.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r151.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r158.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r158.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r159.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r159.4<0>:f
        add (8|M0) r116.0<1>:f r116.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r117.0<1>:f r117.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r118.0<1>:f r118.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r119.0<1>:f r119.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r124.0<1>:f r124.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r125.0<1>:f r125.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r126.0<1>:f r126.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r127.0<1>:f r127.0<1;1,0>:f acc7.0<1;1,0>:f
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r166.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r166.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r167.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r167.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r174.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r174.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r175.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r175.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r166.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r166.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r167.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r167.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r174.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r174.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r175.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r175.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r166.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r166.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r167.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r167.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r174.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r174.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r175.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r175.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r166.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r166.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r167.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r167.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r174.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r174.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r175.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r175.4<0>:f
        add (8|M0) r196.0<1>:f r196.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r197.0<1>:f r197.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r198.0<1>:f r198.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r199.0<1>:f r199.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r204.0<1>:f r204.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r205.0<1>:f r205.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r206.0<1>:f r206.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r207.0<1>:f r207.0<1;1,0>:f acc7.0<1;1,0>:f
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r182.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r182.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r183.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r183.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r190.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r190.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r191.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r191.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r182.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r182.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r183.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r183.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r190.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r190.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r191.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r191.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r182.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r182.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r183.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r183.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r190.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r190.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r191.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r191.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r182.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r182.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r183.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r183.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r190.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r190.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r191.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r191.4<0>:f
        add (8|M0) r212.0<1>:f r212.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r213.0<1>:f r213.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r214.0<1>:f r214.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r215.0<1>:f r215.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r220.0<1>:f r220.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r221.0<1>:f r221.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r222.0<1>:f r222.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r223.0<1>:f r223.0<1;1,0>:f acc7.0<1;1,0>:f
        sync.allwr ($0,$1,$2,$3,$4,$5,$6,$7)
        sync.nop null {A@1}
(W&~f1.0) jmpi Lhalf1t8
(W)     add (1|M0) r8.0<1>:ud r8.0<0;1,0>:ud 128:ud {$0.src}
(W)     add (1|M0) r9.0<1>:ud r9.0<0;1,0>:ud 128:ud {$1.src}
(W)     add (1|M0) r10.0<1>:ud r10.0<0;1,0>:ud 128:ud {$2.src}
(W)     add (1|M0) r11.0<1>:ud r11.0<0;1,0>:ud 128:ud {$3.src}
(W)     add (1|M0) r12.0<1>:ud r12.0<0;1,0>:ud 128:ud {$4.src}
(W)     add (1|M0) r13.0<1>:ud r13.0<0;1,0>:ud 128:ud {$5.src}
(W)     add (1|M0) r14.0<1>:ud r14.0<0;1,0>:ud 128:ud {$6.src}
(W)     add (1|M0) r15.0<1>:ud r15.0<0;1,0>:ud 128:ud {$7.src}
        sync.nop null {A@1}
(W)     send.ugm (1|M0) r132 r8 null:0 a0.0 0x2240E500 {ExBSO,$0}
(W)     send.ugm (1|M0) r140 r9 null:0 a0.0 0x2240E500 {ExBSO,$1}
(W)     send.ugm (1|M0) r148 r10 null:0 a0.0 0x2240E500 {ExBSO,$2}
(W)     send.ugm (1|M0) r156 r11 null:0 a0.0 0x2240E500 {ExBSO,$3}
(W)     send.ugm (1|M0) r164 r12 null:0 a0.0 0x2240E500 {ExBSO,$4}
(W)     send.ugm (1|M0) r172 r13 null:0 a0.0 0x2240E500 {ExBSO,$5}
(W)     send.ugm (1|M0) r180 r14 null:0 a0.0 0x2240E500 {ExBSO,$6}
(W)     send.ugm (1|M0) r188 r15 null:0 a0.0 0x2240E500 {ExBSO,$7}
Lhalf1t8:
        ror (8|M0) r48.0<1>:ud r48.0<1;1,0>:ud 2:ud {A@1}
        ror (8|M0) r49.0<1>:ud r49.0<1;1,0>:ud 2:ud
        ror (8|M0) r50.0<1>:ud r50.0<1;1,0>:ud 2:ud
        ror (8|M0) r51.0<1>:ud r51.0<1;1,0>:ud 2:ud
        ror (8|M0) r52.0<1>:ud r52.0<1;1,0>:ud 2:ud
        ror (8|M0) r53.0<1>:ud r53.0<1;1,0>:ud 2:ud
        ror (8|M0) r54.0<1>:ud r54.0<1;1,0>:ud 2:ud
        ror (8|M0) r55.0<1>:ud r55.0<1;1,0>:ud 2:ud
        shl (8|M0) r24.0<1>:ud r17.0<1;1,0>:ud 16:w
        shl (8|M0) r25.0<1>:ud r19.0<1;1,0>:ud 16:w
        shr (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud 16:w
        shr (8|M0) r17.0<1>:ud r17.0<1;1,0>:ud 16:w
        shr (8|M0) r18.0<1>:ud r18.0<1;1,0>:ud 16:w
        shr (8|M0) r19.0<1>:ud r19.0<1;1,0>:ud 16:w
        sync.nop null {A@1}
        or (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r24.0<1;1,0>:ud
        or (8|M0) r18.0<1>:ud r18.0<1;1,0>:ud r25.0<1;1,0>:ud
(W)     add (1|M0) r3.4<1>:ud r3.4<0;1,0>:ud 1:ud
        sync.nop null {A@1}
(W&f1.0) jmpi Lpanelt8
        add (8|M0) r32.0<1>:f r96.0<1;1,0>:f r100.0<1;1,0>:f
        add (8|M0) r33.0<1>:f r97.0<1;1,0>:f r101.0<1;1,0>:f
        add (8|M0) r34.0<1>:f r98.0<1;1,0>:f r102.0<1;1,0>:f
        add (8|M0) r35.0<1>:f r99.0<1;1,0>:f r103.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r36.0<1>:f r32.0<1;1,0>:f r34.0<1;1,0>:f
        add (8|M0) r37.0<1>:f r33.0<1;1,0>:f r35.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r40.0<1>:f r36.0<1;1,0>:f r37.0<1;1,0>:f
        add (8|M0) r32.0<1>:f r104.0<1;1,0>:f r108.0<1;1,0>:f
        add (8|M0) r33.0<1>:f r105.0<1;1,0>:f r109.0<1;1,0>:f
        add (8|M0) r34.0<1>:f r106.0<1;1,0>:f r110.0<1;1,0>:f
        add (8|M0) r35.0<1>:f r107.0<1;1,0>:f r111.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r36.0<1>:f r32.0<1;1,0>:f r34.0<1;1,0>:f
        add (8|M0) r37.0<1>:f r33.0<1;1,0>:f r35.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r41.0<1>:f r36.0<1;1,0>:f r37.0<1;1,0>:f
        add (8|M0) r32.0<1>:f r112.0<1;1,0>:f r116.0<1;1,0>:f
        add (8|M0) r33.0<1>:f r113.0<1;1,0>:f r117.0<1;1,0>:f
        add (8|M0) r34.0<1>:f r114.0<1;1,0>:f r118.0<1;1,0>:f
        add (8|M0) r35.0<1>:f r115.0<1;1,0>:f r119.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r36.0<1>:f r32.0<1;1,0>:f r34.0<1;1,0>:f
        add (8|M0) r37.0<1>:f r33.0<1;1,0>:f r35.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r42.0<1>:f r36.0<1;1,0>:f r37.0<1;1,0>:f
        add (8|M0) r32.0<1>:f r120.0<1;1,0>:f r124.0<1;1,0>:f
        add (8|M0) r33.0<1>:f r121.0<1;1,0>:f r125.0<1;1,0>:f
        add (8|M0) r34.0<1>:f r122.0<1;1,0>:f r126.0<1;1,0>:f
        add (8|M0) r35.0<1>:f r123.0<1;1,0>:f r127.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r36.0<1>:f r32.0<1;1,0>:f r34.0<1;1,0>:f
        add (8|M0) r37.0<1>:f r33.0<1;1,0>:f r35.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r43.0<1>:f r36.0<1;1,0>:f r37.0<1;1,0>:f
        add (8|M0) r32.0<1>:f r192.0<1;1,0>:f r196.0<1;1,0>:f
        add (8|M0) r33.0<1>:f r193.0<1;1,0>:f r197.0<1;1,0>:f
        add (8|M0) r34.0<1>:f r194.0<1;1,0>:f r198.0<1;1,0>:f
        add (8|M0) r35.0<1>:f r195.0<1;1,0>:f r199.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r36.0<1>:f r32.0<1;1,0>:f r34.0<1;1,0>:f
        add (8|M0) r37.0<1>:f r33.0<1;1,0>:f r35.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r44.0<1>:f r36.0<1;1,0>:f r37.0<1;1,0>:f
        add (8|M0) r32.0<1>:f r200.0<1;1,0>:f r204.0<1;1,0>:f
        add (8|M0) r33.0<1>:f r201.0<1;1,0>:f r205.0<1;1,0>:f
        add (8|M0) r34.0<1>:f r202.0<1;1,0>:f r206.0<1;1,0>:f
        add (8|M0) r35.0<1>:f r203.0<1;1,0>:f r207.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r36.0<1>:f r32.0<1;1,0>:f r34.0<1;1,0>:f
        add (8|M0) r37.0<1>:f r33.0<1;1,0>:f r35.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r45.0<1>:f r36.0<1;1,0>:f r37.0<1;1,0>:f
        add (8|M0) r32.0<1>:f r208.0<1;1,0>:f r212.0<1;1,0>:f
        add (8|M0) r33.0<1>:f r209.0<1;1,0>:f r213.0<1;1,0>:f
        add (8|M0) r34.0<1>:f r210.0<1;1,0>:f r214.0<1;1,0>:f
        add (8|M0) r35.0<1>:f r211.0<1;1,0>:f r215.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r36.0<1>:f r32.0<1;1,0>:f r34.0<1;1,0>:f
        add (8|M0) r37.0<1>:f r33.0<1;1,0>:f r35.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r46.0<1>:f r36.0<1;1,0>:f r37.0<1;1,0>:f
        add (8|M0) r32.0<1>:f r216.0<1;1,0>:f r220.0<1;1,0>:f
        add (8|M0) r33.0<1>:f r217.0<1;1,0>:f r221.0<1;1,0>:f
        add (8|M0) r34.0<1>:f r218.0<1;1,0>:f r222.0<1;1,0>:f
        add (8|M0) r35.0<1>:f r219.0<1;1,0>:f r223.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r36.0<1>:f r32.0<1;1,0>:f r34.0<1;1,0>:f
        add (8|M0) r37.0<1>:f r33.0<1;1,0>:f r35.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r47.0<1>:f r36.0<1;1,0>:f r37.0<1;1,0>:f
        sync.nop null {A@1}
// Rows below the split go to y, the others to z.
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r3.1<0;1,0>:ud r2.2<0;1,0>:ud
        sync.nop null {A@1}
(W&f0.0) sel (1|M0) r29.0<1>:ud r1.4<0;1,0>:ud r1.6<0;1,0>:ud
(W&f0.0) sel (1|M0) r29.1<1>:ud r1.5<0;1,0>:ud r1.7<0;1,0>:ud
(W)     mov (1|M0) r29.2<1>:ud r2.2<0;1,0>:ud
        sync.nop null {A@1}
(W&f0.0) mov (1|M0) r29.2<1>:ud 0:ud
(W)     add (1|M0) r29.3<1>:ud r2.1<0;1,0>:ud -r2.2<0;1,0>:ud
        sync.nop null {A@1}
(W&f0.0) mov (1|M0) r29.3<1>:ud r2.2<0;1,0>:ud
(W)     add (1|M0) r29.2<1>:ud r3.1<0;1,0>:ud -r29.2<0;1,0>:ud
        sync.nop null {A@1}
(W)     shl (1|M0) r29.2<1>:ud r29.2<0;1,0>:ud 2:w
(W)     shl (1|M0) r29.3<1>:ud r29.3<0;1,0>:ud 2:w
        sync.nop null {A@1}
(W)     addc (1|M0) r8.0<1>:ud r29.0<0;1,0>:ud r29.2<0;1,0>:ud {AccWrEn}
        sync.nop null {A@1}
(W)     mov (1|M0) r30.0<1>:ud acc0.0<0;1,0>:ud
        sync.nop null {A@1}
(W)     add (1|M0) r8.1<1>:ud r30.0<0;1,0>:ud r29.1<0;1,0>:ud
(W)     add (1|M0) r29.2<1>:ud r29.2<0;1,0>:ud r29.3<0;1,0>:ud
        sync.nop null {A@1}
(W)     send.ugm (1|M0) null r8 r40:1 0x0 0x0200C584 {$0}
(W)     addc (1|M0) r9.0<1>:ud r29.0<0;1,0>:ud r29.2<0;1,0>:ud {AccWrEn}
        sync.nop null {A@1}
(W)     mov (1|M0) r30.0<1>:ud acc0.0<0;1,0>:ud
        sync.nop null {A@1}
(W)     add (1|M0) r9.1<1>:ud r30.0<0;1,0>:ud r29.1<0;1,0>:ud
(W)     add (1|M0) r29.2<1>:ud r29.2<0;1,0>:ud r29.3<0;1,0>:ud
        sync.nop null {A@1}
(W)     send.ugm (1|M0) null r9 r41:1 0x0 0x0200C584 {$1}
(W)     addc (1|M0) r10.0<1>:ud r29.0<0;1,0>:ud r29.2<0;1,0>:ud {AccWrEn}
        sync.nop null {A@1}
(W)     mov (1|M0) r30.0<1>:ud acc0.0<0;1,0>:ud
        sync.nop null {A@1}
(W)     add (1|M0) r10.1<1>:ud r30.0<0;1,0>:ud r29.1<0;1,0>:ud
(W)     add (1|M0) r29.2<1>:ud r29.2<0;1,0>:ud r29.3<0;1,0>:ud
        sync.nop null {A@1}
(W)     send.ugm (1|M0) null r10 r42:1 0x0 0x0200C584 {$2}
(W)     addc (1|M0) r11.0<1>:ud r29.0<0;1,0>:ud r29.2<0;1,0>:ud {AccWrEn}
        sync.nop null {A@1}
(W)     mov (1|M0) r30.0<1>:ud acc0.0<0;1,0>:ud
        sync.nop null {A@1}
(W)     add (1|M0) r11.1<1>:ud r30.0<0;1,0>:ud r29.1<0;1,0>:ud
(W)     add (1|M0) r29.2<1>:ud r29.2<0;1,0>:ud r29.3<0;1,0>:ud
        sync.nop null {A@1}
(W)     send.ugm (1|M0) null r11 r43:1 0x0 0x0200C584 {$3}
(W)     addc (1|M0) r12.0<1>:ud r29.0<0;1,0>:ud r29.2<0;1,0>:ud {AccWrEn}
        sync.nop null {A@1}
(W)     mov (1|M0) r30.0<1>:ud acc0.0<0;1,0>:ud
        sync.nop null {A@1}
(W)     add (1|M0) r12.1<1>:ud r30.0<0;1,0>:ud r29.1<0;1,0>:ud
(W)     add (1|M0) r29.2<1>:ud r29.2<0;1,0>:ud r29.3<0;1,0>:ud
        sync.nop null {A@1}
(W)     send.ugm (1|M0) null r12 r44:1 0x0 0x0200C584 {$4}
(W)     addc (1|M0) r13.0<1>:ud r29.0<0;1,0>:ud r29.2<0;1,0>:ud {AccWrEn}
        sync.nop null {A@1}
(W)     mov (1|M0) r30.0<1>:ud acc0.0<0;1,0>:ud
        sync.nop null {A@1}
(W)     add (1|M0) r13.1<1>:ud r30.0<0;1,0>:ud r29.1<0;1,0>:ud
(W)     add (1|M0) r29.2<1>:ud r29.2<0;1,0>:ud r29.3<0;1,0>:ud
        sync.nop null {A@1}
(W)     send.ugm (1|M0) null r13 r45:1 0x0 0x0200C584 {$5}
(W)     addc (1|M0) r14.0<1>:ud r29.0<0;1,0>:ud r29.2<0;1,0>:ud {AccWrEn}
        sync.nop null {A@1}
(W)     mov (1|M0) r30.0<1>:ud acc0.0<0;1,0>:ud
        sync.nop null {A@1}
(W)     add (1|M0) r14.1<1>:ud r30.0<0;1,0>:ud r29.1<0;1,0>:ud
(W)     add (1|M0) r29.2<1>:ud r29.2<0;1,0>:ud r29.3<0;1,0>:ud
        sync.nop null {A@1}
(W)     send.ugm (1|M0) null r14 r46:1 0x0 0x0200C584 {$6}
(W)     addc (1|M0) r15.0<1>:ud r29.0<0;1,0>:ud r29.2<0;1,0>:ud {AccWrEn}
        sync.nop null {A@1}
(W)     mov (1|M0) r30.0<1>:ud acc0.0<0;1,0>:ud
        sync.nop null {A@1}
(W)     add (1|M0) r15.1<1>:ud r30.0<0;1,0>:ud r29.1<0;1,0>:ud
(W)     add (1|M0) r29.2<1>:ud r29.2<0;1,0>:ud r29.3<0;1,0>:ud
        sync.nop null {A@1}
(W)     send.ugm (1|M0) null r15 r47:1 0x0 0x0200C584 {$7}
(W)     jmpi Lend
Ltokens7:
(W)     add (1|M0) r8.0<1>:ud r4.0<0;1,0>:ud 0:ud
(W)     add (1|M0) r9.0<1>:ud r4.0<0;1,0>:ud 8192:ud
(W)     add (1|M0) r10.0<1>:ud r4.0<0;1,0>:ud 16384:ud
(W)     add (1|M0) r11.0<1>:ud r4.0<0;1,0>:ud 24576:ud
(W)     add (1|M0) r12.0<1>:ud r4.0<0;1,0>:ud 32768:ud
(W)     add (1|M0) r13.0<1>:ud r4.0<0;1,0>:ud 40960:ud
(W)     add (1|M0) r14.0<1>:ud r4.0<0;1,0>:ud 49152:ud
(W)     mov (1|M0) r28.0<1>:ud 0x0F0F0F0F:ud
(W)     mov (1|M0) r3.4<1>:ud 0:ud
(W)     mov (1|M0) r3.6<1>:ud r5.0<0;1,0>:ud
(W)     mov (8|M0) r30.0<1>:uw 0x76543210:v
        sync.nop null {A@1}
(W)     shl (8|M0) r5.0<1>:ud r30.0<1;1,0>:uw 4:w
(W)     shl (8|M0) r6.0<1>:ud r30.0<1;1,0>:uw 5:w
        sync.nop null {A@1}
(W)     add (8|M0) r5.0<1>:ud r5.0<1;1,0>:ud r3.6<0;1,0>:ud
(W)     add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud r3.6<0;1,0>:ud
        sync.nop null {A@1}
(W)     add (8|M0) r7.0<1>:ud r6.0<1;1,0>:ud 384:ud
(W)     add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud 128:ud
        sync.nop null {A@1}
        send.ugm (8|M0) r64 r5 null:0 a0.2 0x22403500 {ExBSO,$8}
        send.ugm (8|M0) r56 r6 null:0 a0.2 0x22804500 {ExBSO,$9}
        send.ugm (8|M0) r80 r7 null:0 a0.2 0x22804500 {ExBSO,$10}
(W)     send.ugm (1|M0) r128 r8 null:0 a0.0 0x2240E500 {ExBSO,$0}
(W)     send.ugm (1|M0) r136 r9 null:0 a0.0 0x2240E500 {ExBSO,$1}
(W)     send.ugm (1|M0) r144 r10 null:0 a0.0 0x2240E500 {ExBSO,$2}
(W)     send.ugm (1|M0) r152 r11 null:0 a0.0 0x2240E500 {ExBSO,$3}
(W)     send.ugm (1|M0) r160 r12 null:0 a0.0 0x2240E500 {ExBSO,$4}
(W)     send.ugm (1|M0) r168 r13 null:0 a0.0 0x2240E500 {ExBSO,$5}
(W)     send.ugm (1|M0) r176 r14 null:0 a0.0 0x2240E500 {ExBSO,$6}
(W)     add (1|M0) r8.0<1>:ud r8.0<0;1,0>:ud 128:ud {$0.src}
(W)     add (1|M0) r9.0<1>:ud r9.0<0;1,0>:ud 128:ud {$1.src}
(W)     add (1|M0) r10.0<1>:ud r10.0<0;1,0>:ud 128:ud {$2.src}
(W)     add (1|M0) r11.0<1>:ud r11.0<0;1,0>:ud 128:ud {$3.src}
(W)     add (1|M0) r12.0<1>:ud r12.0<0;1,0>:ud 128:ud {$4.src}
(W)     add (1|M0) r13.0<1>:ud r13.0<0;1,0>:ud 128:ud {$5.src}
(W)     add (1|M0) r14.0<1>:ud r14.0<0;1,0>:ud 128:ud {$6.src}
        sync.nop null {A@1}
        mov (8|M0) r96.0<1>:f 0.0:f
        mov (8|M0) r97.0<1>:f 0.0:f
        mov (8|M0) r98.0<1>:f 0.0:f
        mov (8|M0) r99.0<1>:f 0.0:f
        mov (8|M0) r100.0<1>:f 0.0:f
        mov (8|M0) r101.0<1>:f 0.0:f
        mov (8|M0) r102.0<1>:f 0.0:f
        mov (8|M0) r103.0<1>:f 0.0:f
        mov (8|M0) r104.0<1>:f 0.0:f
        mov (8|M0) r105.0<1>:f 0.0:f
        mov (8|M0) r106.0<1>:f 0.0:f
        mov (8|M0) r107.0<1>:f 0.0:f
        mov (8|M0) r108.0<1>:f 0.0:f
        mov (8|M0) r109.0<1>:f 0.0:f
        mov (8|M0) r110.0<1>:f 0.0:f
        mov (8|M0) r111.0<1>:f 0.0:f
        mov (8|M0) r112.0<1>:f 0.0:f
        mov (8|M0) r113.0<1>:f 0.0:f
        mov (8|M0) r114.0<1>:f 0.0:f
        mov (8|M0) r115.0<1>:f 0.0:f
        mov (8|M0) r116.0<1>:f 0.0:f
        mov (8|M0) r117.0<1>:f 0.0:f
        mov (8|M0) r118.0<1>:f 0.0:f
        mov (8|M0) r119.0<1>:f 0.0:f
        mov (8|M0) r120.0<1>:f 0.0:f
        mov (8|M0) r121.0<1>:f 0.0:f
        mov (8|M0) r122.0<1>:f 0.0:f
        mov (8|M0) r123.0<1>:f 0.0:f
        mov (8|M0) r124.0<1>:f 0.0:f
        mov (8|M0) r125.0<1>:f 0.0:f
        mov (8|M0) r126.0<1>:f 0.0:f
        mov (8|M0) r127.0<1>:f 0.0:f
        mov (8|M0) r192.0<1>:f 0.0:f
        mov (8|M0) r193.0<1>:f 0.0:f
        mov (8|M0) r194.0<1>:f 0.0:f
        mov (8|M0) r195.0<1>:f 0.0:f
        mov (8|M0) r196.0<1>:f 0.0:f
        mov (8|M0) r197.0<1>:f 0.0:f
        mov (8|M0) r198.0<1>:f 0.0:f
        mov (8|M0) r199.0<1>:f 0.0:f
        mov (8|M0) r200.0<1>:f 0.0:f
        mov (8|M0) r201.0<1>:f 0.0:f
        mov (8|M0) r202.0<1>:f 0.0:f
        mov (8|M0) r203.0<1>:f 0.0:f
        mov (8|M0) r204.0<1>:f 0.0:f
        mov (8|M0) r205.0<1>:f 0.0:f
        mov (8|M0) r206.0<1>:f 0.0:f
        mov (8|M0) r207.0<1>:f 0.0:f
        mov (8|M0) r208.0<1>:f 0.0:f
        mov (8|M0) r209.0<1>:f 0.0:f
        mov (8|M0) r210.0<1>:f 0.0:f
        mov (8|M0) r211.0<1>:f 0.0:f
        mov (8|M0) r212.0<1>:f 0.0:f
        mov (8|M0) r213.0<1>:f 0.0:f
        mov (8|M0) r214.0<1>:f 0.0:f
        mov (8|M0) r215.0<1>:f 0.0:f
        sync.allwr ($0,$1,$2,$3,$4,$5,$6)
(W)     send.ugm (1|M0) r132 r8 null:0 a0.0 0x2240E500 {ExBSO,$0}
(W)     send.ugm (1|M0) r140 r9 null:0 a0.0 0x2240E500 {ExBSO,$1}
(W)     send.ugm (1|M0) r148 r10 null:0 a0.0 0x2240E500 {ExBSO,$2}
(W)     send.ugm (1|M0) r156 r11 null:0 a0.0 0x2240E500 {ExBSO,$3}
(W)     send.ugm (1|M0) r164 r12 null:0 a0.0 0x2240E500 {ExBSO,$4}
(W)     send.ugm (1|M0) r172 r13 null:0 a0.0 0x2240E500 {ExBSO,$5}
(W)     send.ugm (1|M0) r180 r14 null:0 a0.0 0x2240E500 {ExBSO,$6}
Lpanelt7:
(W)     and (1|M0) r3.5<1>:ud r3.4<0;1,0>:ud 3:ud
        sync.nop null {A@1}
(W)     cmp (1|M0) (ne)f0.0 null<1>:ud r3.5<0;1,0>:ud 0:ud
        sync.nop null {A@1}
(W&f0.0) jmpi Lscaledt7
        sync.allwr ($8,$9)
        mov (8|M0) r20.0<1>:f r64.0<2;1,0>:hf
        shr (8|M0) r21.0<1>:ud r64.0<1;1,0>:ud 16:uw
        sync.nop null {A@1}
        mov (8|M0) r21.0<1>:f -r21.0<2;1,0>:hf
        and (8|M0) r16.0<1>:ud r65.0<1;1,0>:ud 0x3F3F3F3F:ud
        and (8|M0) r18.0<1>:ud r66.0<1;1,0>:ud 0x3F3F3F3F:ud
        shr (8|M0) r17.0<1>:ud r65.0<1;1,0>:ud 2:w
        shr (8|M0) r19.0<1>:ud r66.0<1;1,0>:ud 2:w
        shr (8|M0) r24.0<1>:ud r67.0<1;1,0>:ud 4:w
        sync.nop null {A@1}
        and (8|M0) r17.0<1>:ud r17.0<1;1,0>:ud 0x30303030:ud
        and (8|M0) r19.0<1>:ud r19.0<1;1,0>:ud 0x30303030:ud
        sync.nop null {A@1}
        bfn.0xF8 (8|M0) r17.0<1>:ud r67.0<1;0>:ud r28.0<0;0>:ud r17.0<1>:ud
        bfn.0xF8 (8|M0) r19.0<1>:ud r24.0<1;0>:ud r28.0<0;0>:ud r19.0<1>:ud
        mov (8|M0) r48.0<1>:ud r56.0<1;1,0>:ud
        mov (8|M0) r49.0<1>:ud r57.0<1;1,0>:ud
        mov (8|M0) r50.0<1>:ud r58.0<1;1,0>:ud
        mov (8|M0) r51.0<1>:ud r59.0<1;1,0>:ud
        mov (8|M0) r52.0<1>:ud r60.0<1;1,0>:ud
        mov (8|M0) r53.0<1>:ud r61.0<1;1,0>:ud
        mov (8|M0) r54.0<1>:ud r62.0<1;1,0>:ud
        mov (8|M0) r55.0<1>:ud r63.0<1;1,0>:ud
(W)     cmp (1|M0) (ge)f0.0 null<1>:ud r3.4<0;1,0>:ud 28:ud
        sync.nop null {A@1}
(W&f0.0) jmpi Lscaledt7
(W)     add (8|M0) r5.0<1>:ud r5.0<1;1,0>:ud 1408:ud {$8.src}
(W)     add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud 1408:ud {$9.src}
        sync.nop null {A@1}
        send.ugm (8|M0) r64 r5 null:0 a0.2 0x22403500 {ExBSO,$8}
        send.ugm (8|M0) r56 r6 null:0 a0.2 0x22804500 {ExBSO,$9}
Lscaledt7:
        sync.nop null {A@1}
        sync.nop null {$10.dst}
        mov (8|M0) r72.0<1>:ud r80.0<1;1,0>:ud
        mov (8|M0) r73.0<1>:ud r81.0<1;1,0>:ud
        mov (8|M0) r74.0<1>:ud r82.0<1;1,0>:ud
        mov (8|M0) r75.0<1>:ud r83.0<1;1,0>:ud
        mov (8|M0) r76.0<1>:ud r84.0<1;1,0>:ud
        mov (8|M0) r77.0<1>:ud r85.0<1;1,0>:ud
        mov (8|M0) r78.0<1>:ud r86.0<1;1,0>:ud
        mov (8|M0) r79.0<1>:ud r87.0<1;1,0>:ud
(W)     cmp (1|M0) (lt)f1.0 null<1>:ud r3.4<0;1,0>:ud 31:ud
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r3.5<0;1,0>:ud 3:ud
        sync.nop null {A@1}
(W&~f1.0) jmpi Lloadedt7
(W)     add (8|M0) r7.0<1>:ud r7.0<1;1,0>:ud 256:ud
        sync.nop null {A@1}
(W)     mov (1|M0) r3.6<1>:ud 0:ud
        sync.nop null {A@1}
(W&f0.0) mov (1|M0) r3.6<1>:ud 384:ud
        sync.nop null {A@1}
(W)     add (8|M0) r7.0<1>:ud r7.0<1;1,0>:ud r3.6<0;1,0>:ud
        sync.nop null {A@1}
        send.ugm (8|M0) r80 r7 null:0 a0.2 0x22804500 {ExBSO,$10}
Lloadedt7:
        mov (8|M0) r22.0<4>:ub r16.0<4;1,0>:ub {A@1}
        mov (8|M0) r23.0<4>:ub r18.0<4;1,0>:ub
        sync.nop null {A@1}
        mov (8|M0) r22.0<1>:f r22.0<4;1,0>:ub
        mov (8|M0) r23.0<1>:f r23.0<4;1,0>:ub
        sync.nop null {A@1}
        mul (8|M0) r22.0<1>:f r20.0<1;1,0>:f r22.0<1;1,0>:f
        mul (8|M0) r23.0<1>:f r21.0<1;1,0>:f r23.0<1;1,0>:f
        ror (8|M0) r24.0<1>:ud r48.0<1;1,0>:ud 28:ud
        ror (8|M0) r25.0<1>:ud r49.0<1;1,0>:ud 28:ud
        ror (8|M0) r26.0<1>:ud r50.0<1;1,0>:ud 28:ud
        ror (8|M0) r27.0<1>:ud r51.0<1;1,0>:ud 28:ud
        and (8|M0) r24.0<1>:ud r24.0<1;1,0>:ud 0x10101010:ud {I@4}
        and (8|M0) r25.0<1>:ud r25.0<1;1,0>:ud 0x10101010:ud {I@4}
        and (8|M0) r26.0<1>:ud r26.0<1;1,0>:ud 0x10101010:ud {I@4}
        and (8|M0) r27.0<1>:ud r27.0<1;1,0>:ud 0x10101010:ud {I@4}
        bfn.0xF8 (8|M0) r24.0<1>:ud r72.0<1;0>:ud r28.0<0;0>:ud r24.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r25.0<1>:ud r73.0<1;0>:ud r28.0<0;0>:ud r25.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r26.0<1>:ud r74.0<1;0>:ud r28.0<0;0>:ud r26.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r27.0<1>:ud r75.0<1;0>:ud r28.0<0;0>:ud r27.0<1>:ud {I@4}
        sync.nop null {A@1}
        mov (8|M0) r35.0<4>:ub r24.3<4;1,0>:ub
        mov (8|M0) r39.0<4>:ub r25.3<4;1,0>:ub
        mov (8|M0) r43.0<4>:ub r26.3<4;1,0>:ub
        mov (8|M0) r47.0<4>:ub r27.3<4;1,0>:ub
        mov (8|M0) r34.0<4>:ub r24.2<4;1,0>:ub
        mov (8|M0) r38.0<4>:ub r25.2<4;1,0>:ub
        mov (8|M0) r42.0<4>:ub r26.2<4;1,0>:ub
        mov (8|M0) r46.0<4>:ub r27.2<4;1,0>:ub
        mov (8|M0) r33.0<4>:ub r24.1<4;1,0>:ub
        mov (8|M0) r37.0<4>:ub r25.1<4;1,0>:ub
        mov (8|M0) r41.0<4>:ub r26.1<4;1,0>:ub
        mov (8|M0) r45.0<4>:ub r27.1<4;1,0>:ub
        sync.nop null {A@1}
        mov (8|M0) r35.0<1>:f r35.0<4;1,0>:ub
        mov (8|M0) r39.0<1>:f r39.0<4;1,0>:ub
        mov (8|M0) r43.0<1>:f r43.0<4;1,0>:ub
        mov (8|M0) r47.0<1>:f r47.0<4;1,0>:ub
        mov (8|M0) r34.0<1>:f r34.0<4;1,0>:ub
        mov (8|M0) r38.0<1>:f r38.0<4;1,0>:ub
        mov (8|M0) r42.0<1>:f r42.0<4;1,0>:ub
        mov (8|M0) r46.0<1>:f r46.0<4;1,0>:ub
        mov (8|M0) r33.0<1>:f r33.0<4;1,0>:ub
        mov (8|M0) r37.0<1>:f r37.0<4;1,0>:ub
        mov (8|M0) r41.0<1>:f r41.0<4;1,0>:ub
        mov (8|M0) r45.0<1>:f r45.0<4;1,0>:ub
        mov (8|M0) r32.0<1>:f r24.0<4;1,0>:ub
        mov (8|M0) r36.0<1>:f r25.0<4;1,0>:ub
        mov (8|M0) r40.0<1>:f r26.0<4;1,0>:ub
        mov (8|M0) r44.0<1>:f r27.0<4;1,0>:ub
        mad (8|M0) r35.0<1>:f r23.0<1;0>:f r35.0<1;0>:f r22.0<1>:f {A@1}
        mad (8|M0) r39.0<1>:f r23.0<1;0>:f r39.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r43.0<1>:f r23.0<1;0>:f r43.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r47.0<1>:f r23.0<1;0>:f r47.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r34.0<1>:f r23.0<1;0>:f r34.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r38.0<1>:f r23.0<1;0>:f r38.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r42.0<1>:f r23.0<1;0>:f r42.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r46.0<1>:f r23.0<1;0>:f r46.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r33.0<1>:f r23.0<1;0>:f r33.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r37.0<1>:f r23.0<1;0>:f r37.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r41.0<1>:f r23.0<1;0>:f r41.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r45.0<1>:f r23.0<1;0>:f r45.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r32.0<1>:f r23.0<1;0>:f r32.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r36.0<1>:f r23.0<1;0>:f r36.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r40.0<1>:f r23.0<1;0>:f r40.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r44.0<1>:f r23.0<1;0>:f r44.0<1;0>:f r22.0<1>:f {F@7}
        sync.nop null {A@1}
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r128.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r128.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r129.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r129.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r136.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r136.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r137.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r137.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r128.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r128.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r129.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r129.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r136.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r136.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r137.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r137.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r128.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r128.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r129.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r129.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r136.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r136.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r137.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r137.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r128.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r128.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r129.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r129.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r136.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r136.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r137.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r137.4<0>:f
        add (8|M0) r96.0<1>:f r96.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r97.0<1>:f r97.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r98.0<1>:f r98.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r99.0<1>:f r99.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r104.0<1>:f r104.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r105.0<1>:f r105.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r106.0<1>:f r106.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r107.0<1>:f r107.0<1;1,0>:f acc7.0<1;1,0>:f
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r144.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r144.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r145.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r145.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r152.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r152.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r153.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r153.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r144.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r144.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r145.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r145.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r152.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r152.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r153.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r153.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r144.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r144.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r145.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r145.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r152.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r152.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r153.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r153.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r144.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r144.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r145.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r145.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r152.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r152.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r153.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r153.4<0>:f
        add (8|M0) r112.0<1>:f r112.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r113.0<1>:f r113.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r114.0<1>:f r114.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r115.0<1>:f r115.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r120.0<1>:f r120.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r121.0<1>:f r121.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r122.0<1>:f r122.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r123.0<1>:f r123.0<1;1,0>:f acc7.0<1;1,0>:f
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r160.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r160.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r161.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r161.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r168.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r168.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r169.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r169.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r160.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r160.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r161.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r161.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r168.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r168.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r169.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r169.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r160.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r160.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r161.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r161.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r168.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r168.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r169.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r169.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r160.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r160.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r161.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r161.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r168.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r168.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r169.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r169.4<0>:f
        add (8|M0) r192.0<1>:f r192.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r193.0<1>:f r193.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r194.0<1>:f r194.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r195.0<1>:f r195.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r200.0<1>:f r200.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r201.0<1>:f r201.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r202.0<1>:f r202.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r203.0<1>:f r203.0<1;1,0>:f acc7.0<1;1,0>:f
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r176.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r176.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r177.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r177.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r176.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r176.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r177.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r177.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r176.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r176.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r177.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r177.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r176.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r176.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r177.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r177.4<0>:f
        add (8|M0) r208.0<1>:f r208.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r209.0<1>:f r209.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r210.0<1>:f r210.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r211.0<1>:f r211.0<1;1,0>:f acc3.0<1;1,0>:f
        ror (8|M0) r24.0<1>:ud r52.0<1;1,0>:ud 28:ud
        ror (8|M0) r25.0<1>:ud r53.0<1;1,0>:ud 28:ud
        ror (8|M0) r26.0<1>:ud r54.0<1;1,0>:ud 28:ud
        ror (8|M0) r27.0<1>:ud r55.0<1;1,0>:ud 28:ud
        and (8|M0) r24.0<1>:ud r24.0<1;1,0>:ud 0x10101010:ud {I@4}
        and (8|M0) r25.0<1>:ud r25.0<1;1,0>:ud 0x10101010:ud {I@4}
        and (8|M0) r26.0<1>:ud r26.0<1;1,0>:ud 0x10101010:ud {I@4}
        and (8|M0) r27.0<1>:ud r27.0<1;1,0>:ud 0x10101010:ud {I@4}
        bfn.0xF8 (8|M0) r24.0<1>:ud r76.0<1;0>:ud r28.0<0;0>:ud r24.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r25.0<1>:ud r77.0<1;0>:ud r28.0<0;0>:ud r25.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r26.0<1>:ud r78.0<1;0>:ud r28.0<0;0>:ud r26.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r27.0<1>:ud r79.0<1;0>:ud r28.0<0;0>:ud r27.0<1>:ud {I@4}
        sync.nop null {A@1}
        mov (8|M0) r35.0<4>:ub r24.3<4;1,0>:ub
        mov (8|M0) r39.0<4>:ub r25.3<4;1,0>:ub
        mov (8|M0) r43.0<4>:ub r26.3<4;1,0>:ub
        mov (8|M0) r47.0<4>:ub r27.3<4;1,0>:ub
        mov (8|M0) r34.0<4>:ub r24.2<4;1,0>:ub
        mov (8|M0) r38.0<4>:ub r25.2<4;1,0>:ub
        mov (8|M0) r42.0<4>:ub r26.2<4;1,0>:ub
        mov (8|M0) r46.0<4>:ub r27.2<4;1,0>:ub
        mov (8|M0) r33.0<4>:ub r24.1<4;1,0>:ub
        mov (8|M0) r37.0<4>:ub r25.1<4;1,0>:ub
        mov (8|M0) r41.0<4>:ub r26.1<4;1,0>:ub
        mov (8|M0) r45.0<4>:ub r27.1<4;1,0>:ub
        sync.nop null {A@1}
        mov (8|M0) r35.0<1>:f r35.0<4;1,0>:ub
        mov (8|M0) r39.0<1>:f r39.0<4;1,0>:ub
        mov (8|M0) r43.0<1>:f r43.0<4;1,0>:ub
        mov (8|M0) r47.0<1>:f r47.0<4;1,0>:ub
        mov (8|M0) r34.0<1>:f r34.0<4;1,0>:ub
        mov (8|M0) r38.0<1>:f r38.0<4;1,0>:ub
        mov (8|M0) r42.0<1>:f r42.0<4;1,0>:ub
        mov (8|M0) r46.0<1>:f r46.0<4;1,0>:ub
        mov (8|M0) r33.0<1>:f r33.0<4;1,0>:ub
        mov (8|M0) r37.0<1>:f r37.0<4;1,0>:ub
        mov (8|M0) r41.0<1>:f r41.0<4;1,0>:ub
        mov (8|M0) r45.0<1>:f r45.0<4;1,0>:ub
        mov (8|M0) r32.0<1>:f r24.0<4;1,0>:ub
        mov (8|M0) r36.0<1>:f r25.0<4;1,0>:ub
        mov (8|M0) r40.0<1>:f r26.0<4;1,0>:ub
        mov (8|M0) r44.0<1>:f r27.0<4;1,0>:ub
        mad (8|M0) r35.0<1>:f r23.0<1;0>:f r35.0<1;0>:f r22.0<1>:f {A@1}
        mad (8|M0) r39.0<1>:f r23.0<1;0>:f r39.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r43.0<1>:f r23.0<1;0>:f r43.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r47.0<1>:f r23.0<1;0>:f r47.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r34.0<1>:f r23.0<1;0>:f r34.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r38.0<1>:f r23.0<1;0>:f r38.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r42.0<1>:f r23.0<1;0>:f r42.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r46.0<1>:f r23.0<1;0>:f r46.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r33.0<1>:f r23.0<1;0>:f r33.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r37.0<1>:f r23.0<1;0>:f r37.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r41.0<1>:f r23.0<1;0>:f r41.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r45.0<1>:f r23.0<1;0>:f r45.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r32.0<1>:f r23.0<1;0>:f r32.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r36.0<1>:f r23.0<1;0>:f r36.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r40.0<1>:f r23.0<1;0>:f r40.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r44.0<1>:f r23.0<1;0>:f r44.0<1;0>:f r22.0<1>:f {F@7}
        sync.nop null {A@1}
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r130.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r130.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r131.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r131.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r138.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r138.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r139.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r139.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r130.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r130.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r131.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r131.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r138.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r138.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r139.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r139.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r130.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r130.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r131.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r131.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r138.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r138.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r139.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r139.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r130.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r130.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r131.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r131.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r138.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r138.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r139.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r139.4<0>:f
        add (8|M0) r100.0<1>:f r100.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r101.0<1>:f r101.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r102.0<1>:f r102.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r103.0<1>:f r103.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r108.0<1>:f r108.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r109.0<1>:f r109.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r110.0<1>:f r110.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r111.0<1>:f r111.0<1;1,0>:f acc7.0<1;1,0>:f
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r146.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r146.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r147.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r147.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r154.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r154.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r155.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r155.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r146.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r146.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r147.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r147.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r154.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r154.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r155.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r155.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r146.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r146.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r147.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r147.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r154.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r154.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r155.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r155.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r146.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r146.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r147.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r147.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r154.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r154.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r155.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r155.4<0>:f
        add (8|M0) r116.0<1>:f r116.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r117.0<1>:f r117.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r118.0<1>:f r118.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r119.0<1>:f r119.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r124.0<1>:f r124.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r125.0<1>:f r125.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r126.0<1>:f r126.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r127.0<1>:f r127.0<1;1,0>:f acc7.0<1;1,0>:f
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r162.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r162.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r163.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r163.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r170.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r170.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r171.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r171.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r162.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r162.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r163.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r163.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r170.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r170.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r171.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r171.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r162.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r162.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r163.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r163.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r170.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r170.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r171.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r171.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r162.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r162.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r163.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r163.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r170.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r170.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r171.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r171.4<0>:f
        add (8|M0) r196.0<1>:f r196.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r197.0<1>:f r197.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r198.0<1>:f r198.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r199.0<1>:f r199.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r204.0<1>:f r204.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r205.0<1>:f r205.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r206.0<1>:f r206.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r207.0<1>:f r207.0<1;1,0>:f acc7.0<1;1,0>:f
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r178.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r178.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r179.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r179.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r178.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r178.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r179.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r179.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r178.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r178.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r179.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r179.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r178.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r178.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r179.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r179.4<0>:f
        add (8|M0) r212.0<1>:f r212.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r213.0<1>:f r213.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r214.0<1>:f r214.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r215.0<1>:f r215.0<1;1,0>:f acc3.0<1;1,0>:f
        sync.allwr ($0,$1,$2,$3,$4,$5,$6)
        sync.nop null {A@1}
(W&~f1.0) jmpi Lhalf0t7
(W)     add (1|M0) r8.0<1>:ud r8.0<0;1,0>:ud 128:ud {$0.src}
(W)     add (1|M0) r9.0<1>:ud r9.0<0;1,0>:ud 128:ud {$1.src}
(W)     add (1|M0) r10.0<1>:ud r10.0<0;1,0>:ud 128:ud {$2.src}
(W)     add (1|M0) r11.0<1>:ud r11.0<0;1,0>:ud 128:ud {$3.src}
(W)     add (1|M0) r12.0<1>:ud r12.0<0;1,0>:ud 128:ud {$4.src}
(W)     add (1|M0) r13.0<1>:ud r13.0<0;1,0>:ud 128:ud {$5.src}
(W)     add (1|M0) r14.0<1>:ud r14.0<0;1,0>:ud 128:ud {$6.src}
        sync.nop null {A@1}
(W)     send.ugm (1|M0) r128 r8 null:0 a0.0 0x2240E500 {ExBSO,$0}
(W)     send.ugm (1|M0) r136 r9 null:0 a0.0 0x2240E500 {ExBSO,$1}
(W)     send.ugm (1|M0) r144 r10 null:0 a0.0 0x2240E500 {ExBSO,$2}
(W)     send.ugm (1|M0) r152 r11 null:0 a0.0 0x2240E500 {ExBSO,$3}
(W)     send.ugm (1|M0) r160 r12 null:0 a0.0 0x2240E500 {ExBSO,$4}
(W)     send.ugm (1|M0) r168 r13 null:0 a0.0 0x2240E500 {ExBSO,$5}
(W)     send.ugm (1|M0) r176 r14 null:0 a0.0 0x2240E500 {ExBSO,$6}
Lhalf0t7:
        mov (8|M0) r22.0<4>:ub r16.1<4;1,0>:ub {A@1}
        mov (8|M0) r23.0<4>:ub r18.1<4;1,0>:ub
        sync.nop null {A@1}
        mov (8|M0) r22.0<1>:f r22.0<4;1,0>:ub
        mov (8|M0) r23.0<1>:f r23.0<4;1,0>:ub
        sync.nop null {A@1}
        mul (8|M0) r22.0<1>:f r20.0<1;1,0>:f r22.0<1;1,0>:f
        mul (8|M0) r23.0<1>:f r21.0<1;1,0>:f r23.0<1;1,0>:f
        ror (8|M0) r24.0<1>:ud r48.0<1;1,0>:ud 29:ud
        ror (8|M0) r25.0<1>:ud r49.0<1;1,0>:ud 29:ud
        ror (8|M0) r26.0<1>:ud r50.0<1;1,0>:ud 29:ud
        ror (8|M0) r27.0<1>:ud r51.0<1;1,0>:ud 29:ud
        shr (8|M0) r72.0<1>:ud r72.0<1;1,0>:ud 4:w
        shr (8|M0) r73.0<1>:ud r73.0<1;1,0>:ud 4:w
        shr (8|M0) r74.0<1>:ud r74.0<1;1,0>:ud 4:w
        shr (8|M0) r75.0<1>:ud r75.0<1;1,0>:ud 4:w
        and (8|M0) r24.0<1>:ud r24.0<1;1,0>:ud 0x10101010:ud {I@7}
        and (8|M0) r25.0<1>:ud r25.0<1;1,0>:ud 0x10101010:ud {I@7}
        and (8|M0) r26.0<1>:ud r26.0<1;1,0>:ud 0x10101010:ud {I@7}
        and (8|M0) r27.0<1>:ud r27.0<1;1,0>:ud 0x10101010:ud {I@7}
        bfn.0xF8 (8|M0) r24.0<1>:ud r72.0<1;0>:ud r28.0<0;0>:ud r24.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r25.0<1>:ud r73.0<1;0>:ud r28.0<0;0>:ud r25.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r26.0<1>:ud r74.0<1;0>:ud r28.0<0;0>:ud r26.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r27.0<1>:ud r75.0<1;0>:ud r28.0<0;0>:ud r27.0<1>:ud {I@4}
        sync.nop null {A@1}
        mov (8|M0) r35.0<4>:ub r24.3<4;1,0>:ub
        mov (8|M0) r39.0<4>:ub r25.3<4;1,0>:ub
        mov (8|M0) r43.0<4>:ub r26.3<4;1,0>:ub
        mov (8|M0) r47.0<4>:ub r27.3<4;1,0>:ub
        mov (8|M0) r34.0<4>:ub r24.2<4;1,0>:ub
        mov (8|M0) r38.0<4>:ub r25.2<4;1,0>:ub
        mov (8|M0) r42.0<4>:ub r26.2<4;1,0>:ub
        mov (8|M0) r46.0<4>:ub r27.2<4;1,0>:ub
        mov (8|M0) r33.0<4>:ub r24.1<4;1,0>:ub
        mov (8|M0) r37.0<4>:ub r25.1<4;1,0>:ub
        mov (8|M0) r41.0<4>:ub r26.1<4;1,0>:ub
        mov (8|M0) r45.0<4>:ub r27.1<4;1,0>:ub
        sync.nop null {A@1}
        mov (8|M0) r35.0<1>:f r35.0<4;1,0>:ub
        mov (8|M0) r39.0<1>:f r39.0<4;1,0>:ub
        mov (8|M0) r43.0<1>:f r43.0<4;1,0>:ub
        mov (8|M0) r47.0<1>:f r47.0<4;1,0>:ub
        mov (8|M0) r34.0<1>:f r34.0<4;1,0>:ub
        mov (8|M0) r38.0<1>:f r38.0<4;1,0>:ub
        mov (8|M0) r42.0<1>:f r42.0<4;1,0>:ub
        mov (8|M0) r46.0<1>:f r46.0<4;1,0>:ub
        mov (8|M0) r33.0<1>:f r33.0<4;1,0>:ub
        mov (8|M0) r37.0<1>:f r37.0<4;1,0>:ub
        mov (8|M0) r41.0<1>:f r41.0<4;1,0>:ub
        mov (8|M0) r45.0<1>:f r45.0<4;1,0>:ub
        mov (8|M0) r32.0<1>:f r24.0<4;1,0>:ub
        mov (8|M0) r36.0<1>:f r25.0<4;1,0>:ub
        mov (8|M0) r40.0<1>:f r26.0<4;1,0>:ub
        mov (8|M0) r44.0<1>:f r27.0<4;1,0>:ub
        mad (8|M0) r35.0<1>:f r23.0<1;0>:f r35.0<1;0>:f r22.0<1>:f {A@1}
        mad (8|M0) r39.0<1>:f r23.0<1;0>:f r39.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r43.0<1>:f r23.0<1;0>:f r43.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r47.0<1>:f r23.0<1;0>:f r47.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r34.0<1>:f r23.0<1;0>:f r34.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r38.0<1>:f r23.0<1;0>:f r38.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r42.0<1>:f r23.0<1;0>:f r42.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r46.0<1>:f r23.0<1;0>:f r46.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r33.0<1>:f r23.0<1;0>:f r33.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r37.0<1>:f r23.0<1;0>:f r37.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r41.0<1>:f r23.0<1;0>:f r41.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r45.0<1>:f r23.0<1;0>:f r45.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r32.0<1>:f r23.0<1;0>:f r32.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r36.0<1>:f r23.0<1;0>:f r36.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r40.0<1>:f r23.0<1;0>:f r40.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r44.0<1>:f r23.0<1;0>:f r44.0<1;0>:f r22.0<1>:f {F@7}
        sync.nop null {A@1}
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r132.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r132.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r133.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r133.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r140.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r140.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r141.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r141.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r132.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r132.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r133.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r133.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r140.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r140.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r141.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r141.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r132.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r132.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r133.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r133.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r140.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r140.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r141.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r141.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r132.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r132.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r133.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r133.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r140.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r140.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r141.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r141.4<0>:f
        add (8|M0) r96.0<1>:f r96.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r97.0<1>:f r97.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r98.0<1>:f r98.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r99.0<1>:f r99.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r104.0<1>:f r104.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r105.0<1>:f r105.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r106.0<1>:f r106.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r107.0<1>:f r107.0<1;1,0>:f acc7.0<1;1,0>:f
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r148.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r148.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r149.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r149.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r156.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r156.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r157.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r157.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r148.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r148.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r149.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r149.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r156.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r156.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r157.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r157.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r148.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r148.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r149.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r149.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r156.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r156.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r157.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r157.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r148.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r148.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r149.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r149.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r156.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r156.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r157.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r157.4<0>:f
        add (8|M0) r112.0<1>:f r112.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r113.0<1>:f r113.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r114.0<1>:f r114.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r115.0<1>:f r115.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r120.0<1>:f r120.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r121.0<1>:f r121.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r122.0<1>:f r122.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r123.0<1>:f r123.0<1;1,0>:f acc7.0<1;1,0>:f
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r164.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r164.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r165.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r165.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r172.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r172.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r173.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r173.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r164.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r164.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r165.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r165.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r172.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r172.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r173.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r173.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r164.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r164.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r165.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r165.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r172.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r172.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r173.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r173.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r164.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r164.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r165.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r165.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r172.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r172.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r173.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r173.4<0>:f
        add (8|M0) r192.0<1>:f r192.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r193.0<1>:f r193.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r194.0<1>:f r194.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r195.0<1>:f r195.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r200.0<1>:f r200.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r201.0<1>:f r201.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r202.0<1>:f r202.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r203.0<1>:f r203.0<1;1,0>:f acc7.0<1;1,0>:f
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r180.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r180.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r181.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r181.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r180.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r180.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r181.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r181.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r180.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r180.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r181.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r181.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r180.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r180.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r181.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r181.4<0>:f
        add (8|M0) r208.0<1>:f r208.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r209.0<1>:f r209.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r210.0<1>:f r210.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r211.0<1>:f r211.0<1;1,0>:f acc3.0<1;1,0>:f
        ror (8|M0) r24.0<1>:ud r52.0<1;1,0>:ud 29:ud
        ror (8|M0) r25.0<1>:ud r53.0<1;1,0>:ud 29:ud
        ror (8|M0) r26.0<1>:ud r54.0<1;1,0>:ud 29:ud
        ror (8|M0) r27.0<1>:ud r55.0<1;1,0>:ud 29:ud
        shr (8|M0) r76.0<1>:ud r76.0<1;1,0>:ud 4:w
        shr (8|M0) r77.0<1>:ud r77.0<1;1,0>:ud 4:w
        shr (8|M0) r78.0<1>:ud r78.0<1;1,0>:ud 4:w
        shr (8|M0) r79.0<1>:ud r79.0<1;1,0>:ud 4:w
        and (8|M0) r24.0<1>:ud r24.0<1;1,0>:ud 0x10101010:ud {I@7}
        and (8|M0) r25.0<1>:ud r25.0<1;1,0>:ud 0x10101010:ud {I@7}
        and (8|M0) r26.0<1>:ud r26.0<1;1,0>:ud 0x10101010:ud {I@7}
        and (8|M0) r27.0<1>:ud r27.0<1;1,0>:ud 0x10101010:ud {I@7}
        bfn.0xF8 (8|M0) r24.0<1>:ud r76.0<1;0>:ud r28.0<0;0>:ud r24.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r25.0<1>:ud r77.0<1;0>:ud r28.0<0;0>:ud r25.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r26.0<1>:ud r78.0<1;0>:ud r28.0<0;0>:ud r26.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r27.0<1>:ud r79.0<1;0>:ud r28.0<0;0>:ud r27.0<1>:ud {I@4}
        sync.nop null {A@1}
        mov (8|M0) r35.0<4>:ub r24.3<4;1,0>:ub
        mov (8|M0) r39.0<4>:ub r25.3<4;1,0>:ub
        mov (8|M0) r43.0<4>:ub r26.3<4;1,0>:ub
        mov (8|M0) r47.0<4>:ub r27.3<4;1,0>:ub
        mov (8|M0) r34.0<4>:ub r24.2<4;1,0>:ub
        mov (8|M0) r38.0<4>:ub r25.2<4;1,0>:ub
        mov (8|M0) r42.0<4>:ub r26.2<4;1,0>:ub
        mov (8|M0) r46.0<4>:ub r27.2<4;1,0>:ub
        mov (8|M0) r33.0<4>:ub r24.1<4;1,0>:ub
        mov (8|M0) r37.0<4>:ub r25.1<4;1,0>:ub
        mov (8|M0) r41.0<4>:ub r26.1<4;1,0>:ub
        mov (8|M0) r45.0<4>:ub r27.1<4;1,0>:ub
        sync.nop null {A@1}
        mov (8|M0) r35.0<1>:f r35.0<4;1,0>:ub
        mov (8|M0) r39.0<1>:f r39.0<4;1,0>:ub
        mov (8|M0) r43.0<1>:f r43.0<4;1,0>:ub
        mov (8|M0) r47.0<1>:f r47.0<4;1,0>:ub
        mov (8|M0) r34.0<1>:f r34.0<4;1,0>:ub
        mov (8|M0) r38.0<1>:f r38.0<4;1,0>:ub
        mov (8|M0) r42.0<1>:f r42.0<4;1,0>:ub
        mov (8|M0) r46.0<1>:f r46.0<4;1,0>:ub
        mov (8|M0) r33.0<1>:f r33.0<4;1,0>:ub
        mov (8|M0) r37.0<1>:f r37.0<4;1,0>:ub
        mov (8|M0) r41.0<1>:f r41.0<4;1,0>:ub
        mov (8|M0) r45.0<1>:f r45.0<4;1,0>:ub
        mov (8|M0) r32.0<1>:f r24.0<4;1,0>:ub
        mov (8|M0) r36.0<1>:f r25.0<4;1,0>:ub
        mov (8|M0) r40.0<1>:f r26.0<4;1,0>:ub
        mov (8|M0) r44.0<1>:f r27.0<4;1,0>:ub
        mad (8|M0) r35.0<1>:f r23.0<1;0>:f r35.0<1;0>:f r22.0<1>:f {A@1}
        mad (8|M0) r39.0<1>:f r23.0<1;0>:f r39.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r43.0<1>:f r23.0<1;0>:f r43.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r47.0<1>:f r23.0<1;0>:f r47.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r34.0<1>:f r23.0<1;0>:f r34.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r38.0<1>:f r23.0<1;0>:f r38.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r42.0<1>:f r23.0<1;0>:f r42.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r46.0<1>:f r23.0<1;0>:f r46.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r33.0<1>:f r23.0<1;0>:f r33.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r37.0<1>:f r23.0<1;0>:f r37.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r41.0<1>:f r23.0<1;0>:f r41.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r45.0<1>:f r23.0<1;0>:f r45.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r32.0<1>:f r23.0<1;0>:f r32.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r36.0<1>:f r23.0<1;0>:f r36.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r40.0<1>:f r23.0<1;0>:f r40.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r44.0<1>:f r23.0<1;0>:f r44.0<1;0>:f r22.0<1>:f {F@7}
        sync.nop null {A@1}
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r134.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r134.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r135.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r135.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r142.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r142.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r143.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r143.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r134.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r134.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r135.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r135.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r142.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r142.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r143.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r143.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r134.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r134.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r135.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r135.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r142.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r142.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r143.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r143.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r134.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r134.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r135.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r135.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r142.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r142.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r143.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r143.4<0>:f
        add (8|M0) r100.0<1>:f r100.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r101.0<1>:f r101.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r102.0<1>:f r102.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r103.0<1>:f r103.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r108.0<1>:f r108.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r109.0<1>:f r109.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r110.0<1>:f r110.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r111.0<1>:f r111.0<1;1,0>:f acc7.0<1;1,0>:f
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r150.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r150.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r151.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r151.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r158.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r158.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r159.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r159.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r150.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r150.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r151.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r151.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r158.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r158.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r159.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r159.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r150.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r150.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r151.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r151.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r158.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r158.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r159.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r159.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r150.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r150.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r151.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r151.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r158.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r158.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r159.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r159.4<0>:f
        add (8|M0) r116.0<1>:f r116.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r117.0<1>:f r117.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r118.0<1>:f r118.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r119.0<1>:f r119.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r124.0<1>:f r124.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r125.0<1>:f r125.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r126.0<1>:f r126.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r127.0<1>:f r127.0<1;1,0>:f acc7.0<1;1,0>:f
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r166.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r166.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r167.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r167.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r174.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r174.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r175.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r175.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r166.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r166.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r167.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r167.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r174.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r174.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r175.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r175.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r166.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r166.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r167.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r167.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r174.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r174.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r175.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r175.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r166.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r166.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r167.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r167.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r174.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r174.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r175.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r175.4<0>:f
        add (8|M0) r196.0<1>:f r196.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r197.0<1>:f r197.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r198.0<1>:f r198.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r199.0<1>:f r199.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r204.0<1>:f r204.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r205.0<1>:f r205.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r206.0<1>:f r206.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r207.0<1>:f r207.0<1;1,0>:f acc7.0<1;1,0>:f
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r182.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r182.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r183.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r183.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r182.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r182.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r183.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r183.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r182.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r182.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r183.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r183.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r182.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r182.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r183.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r183.4<0>:f
        add (8|M0) r212.0<1>:f r212.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r213.0<1>:f r213.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r214.0<1>:f r214.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r215.0<1>:f r215.0<1;1,0>:f acc3.0<1;1,0>:f
        sync.allwr ($0,$1,$2,$3,$4,$5,$6)
        sync.nop null {A@1}
(W&~f1.0) jmpi Lhalf1t7
(W)     add (1|M0) r8.0<1>:ud r8.0<0;1,0>:ud 128:ud {$0.src}
(W)     add (1|M0) r9.0<1>:ud r9.0<0;1,0>:ud 128:ud {$1.src}
(W)     add (1|M0) r10.0<1>:ud r10.0<0;1,0>:ud 128:ud {$2.src}
(W)     add (1|M0) r11.0<1>:ud r11.0<0;1,0>:ud 128:ud {$3.src}
(W)     add (1|M0) r12.0<1>:ud r12.0<0;1,0>:ud 128:ud {$4.src}
(W)     add (1|M0) r13.0<1>:ud r13.0<0;1,0>:ud 128:ud {$5.src}
(W)     add (1|M0) r14.0<1>:ud r14.0<0;1,0>:ud 128:ud {$6.src}
        sync.nop null {A@1}
(W)     send.ugm (1|M0) r132 r8 null:0 a0.0 0x2240E500 {ExBSO,$0}
(W)     send.ugm (1|M0) r140 r9 null:0 a0.0 0x2240E500 {ExBSO,$1}
(W)     send.ugm (1|M0) r148 r10 null:0 a0.0 0x2240E500 {ExBSO,$2}
(W)     send.ugm (1|M0) r156 r11 null:0 a0.0 0x2240E500 {ExBSO,$3}
(W)     send.ugm (1|M0) r164 r12 null:0 a0.0 0x2240E500 {ExBSO,$4}
(W)     send.ugm (1|M0) r172 r13 null:0 a0.0 0x2240E500 {ExBSO,$5}
(W)     send.ugm (1|M0) r180 r14 null:0 a0.0 0x2240E500 {ExBSO,$6}
Lhalf1t7:
        ror (8|M0) r48.0<1>:ud r48.0<1;1,0>:ud 2:ud {A@1}
        ror (8|M0) r49.0<1>:ud r49.0<1;1,0>:ud 2:ud
        ror (8|M0) r50.0<1>:ud r50.0<1;1,0>:ud 2:ud
        ror (8|M0) r51.0<1>:ud r51.0<1;1,0>:ud 2:ud
        ror (8|M0) r52.0<1>:ud r52.0<1;1,0>:ud 2:ud
        ror (8|M0) r53.0<1>:ud r53.0<1;1,0>:ud 2:ud
        ror (8|M0) r54.0<1>:ud r54.0<1;1,0>:ud 2:ud
        ror (8|M0) r55.0<1>:ud r55.0<1;1,0>:ud 2:ud
        shl (8|M0) r24.0<1>:ud r17.0<1;1,0>:ud 16:w
        shl (8|M0) r25.0<1>:ud r19.0<1;1,0>:ud 16:w
        shr (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud 16:w
        shr (8|M0) r17.0<1>:ud r17.0<1;1,0>:ud 16:w
        shr (8|M0) r18.0<1>:ud r18.0<1;1,0>:ud 16:w
        shr (8|M0) r19.0<1>:ud r19.0<1;1,0>:ud 16:w
        sync.nop null {A@1}
        or (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r24.0<1;1,0>:ud
        or (8|M0) r18.0<1>:ud r18.0<1;1,0>:ud r25.0<1;1,0>:ud
(W)     add (1|M0) r3.4<1>:ud r3.4<0;1,0>:ud 1:ud
        sync.nop null {A@1}
(W&f1.0) jmpi Lpanelt7
        add (8|M0) r32.0<1>:f r96.0<1;1,0>:f r100.0<1;1,0>:f
        add (8|M0) r33.0<1>:f r97.0<1;1,0>:f r101.0<1;1,0>:f
        add (8|M0) r34.0<1>:f r98.0<1;1,0>:f r102.0<1;1,0>:f
        add (8|M0) r35.0<1>:f r99.0<1;1,0>:f r103.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r36.0<1>:f r32.0<1;1,0>:f r34.0<1;1,0>:f
        add (8|M0) r37.0<1>:f r33.0<1;1,0>:f r35.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r40.0<1>:f r36.0<1;1,0>:f r37.0<1;1,0>:f
        add (8|M0) r32.0<1>:f r104.0<1;1,0>:f r108.0<1;1,0>:f
        add (8|M0) r33.0<1>:f r105.0<1;1,0>:f r109.0<1;1,0>:f
        add (8|M0) r34.0<1>:f r106.0<1;1,0>:f r110.0<1;1,0>:f
        add (8|M0) r35.0<1>:f r107.0<1;1,0>:f r111.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r36.0<1>:f r32.0<1;1,0>:f r34.0<1;1,0>:f
        add (8|M0) r37.0<1>:f r33.0<1;1,0>:f r35.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r41.0<1>:f r36.0<1;1,0>:f r37.0<1;1,0>:f
        add (8|M0) r32.0<1>:f r112.0<1;1,0>:f r116.0<1;1,0>:f
        add (8|M0) r33.0<1>:f r113.0<1;1,0>:f r117.0<1;1,0>:f
        add (8|M0) r34.0<1>:f r114.0<1;1,0>:f r118.0<1;1,0>:f
        add (8|M0) r35.0<1>:f r115.0<1;1,0>:f r119.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r36.0<1>:f r32.0<1;1,0>:f r34.0<1;1,0>:f
        add (8|M0) r37.0<1>:f r33.0<1;1,0>:f r35.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r42.0<1>:f r36.0<1;1,0>:f r37.0<1;1,0>:f
        add (8|M0) r32.0<1>:f r120.0<1;1,0>:f r124.0<1;1,0>:f
        add (8|M0) r33.0<1>:f r121.0<1;1,0>:f r125.0<1;1,0>:f
        add (8|M0) r34.0<1>:f r122.0<1;1,0>:f r126.0<1;1,0>:f
        add (8|M0) r35.0<1>:f r123.0<1;1,0>:f r127.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r36.0<1>:f r32.0<1;1,0>:f r34.0<1;1,0>:f
        add (8|M0) r37.0<1>:f r33.0<1;1,0>:f r35.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r43.0<1>:f r36.0<1;1,0>:f r37.0<1;1,0>:f
        add (8|M0) r32.0<1>:f r192.0<1;1,0>:f r196.0<1;1,0>:f
        add (8|M0) r33.0<1>:f r193.0<1;1,0>:f r197.0<1;1,0>:f
        add (8|M0) r34.0<1>:f r194.0<1;1,0>:f r198.0<1;1,0>:f
        add (8|M0) r35.0<1>:f r195.0<1;1,0>:f r199.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r36.0<1>:f r32.0<1;1,0>:f r34.0<1;1,0>:f
        add (8|M0) r37.0<1>:f r33.0<1;1,0>:f r35.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r44.0<1>:f r36.0<1;1,0>:f r37.0<1;1,0>:f
        add (8|M0) r32.0<1>:f r200.0<1;1,0>:f r204.0<1;1,0>:f
        add (8|M0) r33.0<1>:f r201.0<1;1,0>:f r205.0<1;1,0>:f
        add (8|M0) r34.0<1>:f r202.0<1;1,0>:f r206.0<1;1,0>:f
        add (8|M0) r35.0<1>:f r203.0<1;1,0>:f r207.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r36.0<1>:f r32.0<1;1,0>:f r34.0<1;1,0>:f
        add (8|M0) r37.0<1>:f r33.0<1;1,0>:f r35.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r45.0<1>:f r36.0<1;1,0>:f r37.0<1;1,0>:f
        add (8|M0) r32.0<1>:f r208.0<1;1,0>:f r212.0<1;1,0>:f
        add (8|M0) r33.0<1>:f r209.0<1;1,0>:f r213.0<1;1,0>:f
        add (8|M0) r34.0<1>:f r210.0<1;1,0>:f r214.0<1;1,0>:f
        add (8|M0) r35.0<1>:f r211.0<1;1,0>:f r215.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r36.0<1>:f r32.0<1;1,0>:f r34.0<1;1,0>:f
        add (8|M0) r37.0<1>:f r33.0<1;1,0>:f r35.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r46.0<1>:f r36.0<1;1,0>:f r37.0<1;1,0>:f
        sync.nop null {A@1}
// Rows below the split go to y, the others to z.
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r3.1<0;1,0>:ud r2.2<0;1,0>:ud
        sync.nop null {A@1}
(W&f0.0) sel (1|M0) r29.0<1>:ud r1.4<0;1,0>:ud r1.6<0;1,0>:ud
(W&f0.0) sel (1|M0) r29.1<1>:ud r1.5<0;1,0>:ud r1.7<0;1,0>:ud
(W)     mov (1|M0) r29.2<1>:ud r2.2<0;1,0>:ud
        sync.nop null {A@1}
(W&f0.0) mov (1|M0) r29.2<1>:ud 0:ud
(W)     add (1|M0) r29.3<1>:ud r2.1<0;1,0>:ud -r2.2<0;1,0>:ud
        sync.nop null {A@1}
(W&f0.0) mov (1|M0) r29.3<1>:ud r2.2<0;1,0>:ud
(W)     add (1|M0) r29.2<1>:ud r3.1<0;1,0>:ud -r29.2<0;1,0>:ud
        sync.nop null {A@1}
(W)     shl (1|M0) r29.2<1>:ud r29.2<0;1,0>:ud 2:w
(W)     shl (1|M0) r29.3<1>:ud r29.3<0;1,0>:ud 2:w
        sync.nop null {A@1}
(W)     addc (1|M0) r8.0<1>:ud r29.0<0;1,0>:ud r29.2<0;1,0>:ud {AccWrEn}
        sync.nop null {A@1}
(W)     mov (1|M0) r30.0<1>:ud acc0.0<0;1,0>:ud
        sync.nop null {A@1}
(W)     add (1|M0) r8.1<1>:ud r30.0<0;1,0>:ud r29.1<0;1,0>:ud
(W)     add (1|M0) r29.2<1>:ud r29.2<0;1,0>:ud r29.3<0;1,0>:ud
        sync.nop null {A@1}
(W)     send.ugm (1|M0) null r8 r40:1 0x0 0x0200C584 {$0}
(W)     addc (1|M0) r9.0<1>:ud r29.0<0;1,0>:ud r29.2<0;1,0>:ud {AccWrEn}
        sync.nop null {A@1}
(W)     mov (1|M0) r30.0<1>:ud acc0.0<0;1,0>:ud
        sync.nop null {A@1}
(W)     add (1|M0) r9.1<1>:ud r30.0<0;1,0>:ud r29.1<0;1,0>:ud
(W)     add (1|M0) r29.2<1>:ud r29.2<0;1,0>:ud r29.3<0;1,0>:ud
        sync.nop null {A@1}
(W)     send.ugm (1|M0) null r9 r41:1 0x0 0x0200C584 {$1}
(W)     addc (1|M0) r10.0<1>:ud r29.0<0;1,0>:ud r29.2<0;1,0>:ud {AccWrEn}
        sync.nop null {A@1}
(W)     mov (1|M0) r30.0<1>:ud acc0.0<0;1,0>:ud
        sync.nop null {A@1}
(W)     add (1|M0) r10.1<1>:ud r30.0<0;1,0>:ud r29.1<0;1,0>:ud
(W)     add (1|M0) r29.2<1>:ud r29.2<0;1,0>:ud r29.3<0;1,0>:ud
        sync.nop null {A@1}
(W)     send.ugm (1|M0) null r10 r42:1 0x0 0x0200C584 {$2}
(W)     addc (1|M0) r11.0<1>:ud r29.0<0;1,0>:ud r29.2<0;1,0>:ud {AccWrEn}
        sync.nop null {A@1}
(W)     mov (1|M0) r30.0<1>:ud acc0.0<0;1,0>:ud
        sync.nop null {A@1}
(W)     add (1|M0) r11.1<1>:ud r30.0<0;1,0>:ud r29.1<0;1,0>:ud
(W)     add (1|M0) r29.2<1>:ud r29.2<0;1,0>:ud r29.3<0;1,0>:ud
        sync.nop null {A@1}
(W)     send.ugm (1|M0) null r11 r43:1 0x0 0x0200C584 {$3}
(W)     addc (1|M0) r12.0<1>:ud r29.0<0;1,0>:ud r29.2<0;1,0>:ud {AccWrEn}
        sync.nop null {A@1}
(W)     mov (1|M0) r30.0<1>:ud acc0.0<0;1,0>:ud
        sync.nop null {A@1}
(W)     add (1|M0) r12.1<1>:ud r30.0<0;1,0>:ud r29.1<0;1,0>:ud
(W)     add (1|M0) r29.2<1>:ud r29.2<0;1,0>:ud r29.3<0;1,0>:ud
        sync.nop null {A@1}
(W)     send.ugm (1|M0) null r12 r44:1 0x0 0x0200C584 {$4}
(W)     addc (1|M0) r13.0<1>:ud r29.0<0;1,0>:ud r29.2<0;1,0>:ud {AccWrEn}
        sync.nop null {A@1}
(W)     mov (1|M0) r30.0<1>:ud acc0.0<0;1,0>:ud
        sync.nop null {A@1}
(W)     add (1|M0) r13.1<1>:ud r30.0<0;1,0>:ud r29.1<0;1,0>:ud
(W)     add (1|M0) r29.2<1>:ud r29.2<0;1,0>:ud r29.3<0;1,0>:ud
        sync.nop null {A@1}
(W)     send.ugm (1|M0) null r13 r45:1 0x0 0x0200C584 {$5}
(W)     addc (1|M0) r14.0<1>:ud r29.0<0;1,0>:ud r29.2<0;1,0>:ud {AccWrEn}
        sync.nop null {A@1}
(W)     mov (1|M0) r30.0<1>:ud acc0.0<0;1,0>:ud
        sync.nop null {A@1}
(W)     add (1|M0) r14.1<1>:ud r30.0<0;1,0>:ud r29.1<0;1,0>:ud
(W)     add (1|M0) r29.2<1>:ud r29.2<0;1,0>:ud r29.3<0;1,0>:ud
        sync.nop null {A@1}
(W)     send.ugm (1|M0) null r14 r46:1 0x0 0x0200C584 {$6}
(W)     jmpi Lend
Ltokens6:
(W)     add (1|M0) r8.0<1>:ud r4.0<0;1,0>:ud 0:ud
(W)     add (1|M0) r9.0<1>:ud r4.0<0;1,0>:ud 8192:ud
(W)     add (1|M0) r10.0<1>:ud r4.0<0;1,0>:ud 16384:ud
(W)     add (1|M0) r11.0<1>:ud r4.0<0;1,0>:ud 24576:ud
(W)     add (1|M0) r12.0<1>:ud r4.0<0;1,0>:ud 32768:ud
(W)     add (1|M0) r13.0<1>:ud r4.0<0;1,0>:ud 40960:ud
(W)     mov (1|M0) r28.0<1>:ud 0x0F0F0F0F:ud
(W)     mov (1|M0) r3.4<1>:ud 0:ud
(W)     mov (1|M0) r3.6<1>:ud r5.0<0;1,0>:ud
(W)     mov (8|M0) r30.0<1>:uw 0x76543210:v
        sync.nop null {A@1}
(W)     shl (8|M0) r5.0<1>:ud r30.0<1;1,0>:uw 4:w
(W)     shl (8|M0) r6.0<1>:ud r30.0<1;1,0>:uw 5:w
        sync.nop null {A@1}
(W)     add (8|M0) r5.0<1>:ud r5.0<1;1,0>:ud r3.6<0;1,0>:ud
(W)     add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud r3.6<0;1,0>:ud
        sync.nop null {A@1}
(W)     add (8|M0) r7.0<1>:ud r6.0<1;1,0>:ud 384:ud
(W)     add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud 128:ud
        sync.nop null {A@1}
        send.ugm (8|M0) r64 r5 null:0 a0.2 0x22403500 {ExBSO,$8}
        send.ugm (8|M0) r56 r6 null:0 a0.2 0x22804500 {ExBSO,$9}
        send.ugm (8|M0) r80 r7 null:0 a0.2 0x22804500 {ExBSO,$10}
(W)     send.ugm (1|M0) r128 r8 null:0 a0.0 0x2240E500 {ExBSO,$0}
(W)     send.ugm (1|M0) r136 r9 null:0 a0.0 0x2240E500 {ExBSO,$1}
(W)     send.ugm (1|M0) r144 r10 null:0 a0.0 0x2240E500 {ExBSO,$2}
(W)     send.ugm (1|M0) r152 r11 null:0 a0.0 0x2240E500 {ExBSO,$3}
(W)     send.ugm (1|M0) r160 r12 null:0 a0.0 0x2240E500 {ExBSO,$4}
(W)     send.ugm (1|M0) r168 r13 null:0 a0.0 0x2240E500 {ExBSO,$5}
(W)     add (1|M0) r8.0<1>:ud r8.0<0;1,0>:ud 128:ud {$0.src}
(W)     add (1|M0) r9.0<1>:ud r9.0<0;1,0>:ud 128:ud {$1.src}
(W)     add (1|M0) r10.0<1>:ud r10.0<0;1,0>:ud 128:ud {$2.src}
(W)     add (1|M0) r11.0<1>:ud r11.0<0;1,0>:ud 128:ud {$3.src}
(W)     add (1|M0) r12.0<1>:ud r12.0<0;1,0>:ud 128:ud {$4.src}
(W)     add (1|M0) r13.0<1>:ud r13.0<0;1,0>:ud 128:ud {$5.src}
        sync.nop null {A@1}
        mov (8|M0) r96.0<1>:f 0.0:f
        mov (8|M0) r97.0<1>:f 0.0:f
        mov (8|M0) r98.0<1>:f 0.0:f
        mov (8|M0) r99.0<1>:f 0.0:f
        mov (8|M0) r100.0<1>:f 0.0:f
        mov (8|M0) r101.0<1>:f 0.0:f
        mov (8|M0) r102.0<1>:f 0.0:f
        mov (8|M0) r103.0<1>:f 0.0:f
        mov (8|M0) r104.0<1>:f 0.0:f
        mov (8|M0) r105.0<1>:f 0.0:f
        mov (8|M0) r106.0<1>:f 0.0:f
        mov (8|M0) r107.0<1>:f 0.0:f
        mov (8|M0) r108.0<1>:f 0.0:f
        mov (8|M0) r109.0<1>:f 0.0:f
        mov (8|M0) r110.0<1>:f 0.0:f
        mov (8|M0) r111.0<1>:f 0.0:f
        mov (8|M0) r112.0<1>:f 0.0:f
        mov (8|M0) r113.0<1>:f 0.0:f
        mov (8|M0) r114.0<1>:f 0.0:f
        mov (8|M0) r115.0<1>:f 0.0:f
        mov (8|M0) r116.0<1>:f 0.0:f
        mov (8|M0) r117.0<1>:f 0.0:f
        mov (8|M0) r118.0<1>:f 0.0:f
        mov (8|M0) r119.0<1>:f 0.0:f
        mov (8|M0) r120.0<1>:f 0.0:f
        mov (8|M0) r121.0<1>:f 0.0:f
        mov (8|M0) r122.0<1>:f 0.0:f
        mov (8|M0) r123.0<1>:f 0.0:f
        mov (8|M0) r124.0<1>:f 0.0:f
        mov (8|M0) r125.0<1>:f 0.0:f
        mov (8|M0) r126.0<1>:f 0.0:f
        mov (8|M0) r127.0<1>:f 0.0:f
        mov (8|M0) r192.0<1>:f 0.0:f
        mov (8|M0) r193.0<1>:f 0.0:f
        mov (8|M0) r194.0<1>:f 0.0:f
        mov (8|M0) r195.0<1>:f 0.0:f
        mov (8|M0) r196.0<1>:f 0.0:f
        mov (8|M0) r197.0<1>:f 0.0:f
        mov (8|M0) r198.0<1>:f 0.0:f
        mov (8|M0) r199.0<1>:f 0.0:f
        mov (8|M0) r200.0<1>:f 0.0:f
        mov (8|M0) r201.0<1>:f 0.0:f
        mov (8|M0) r202.0<1>:f 0.0:f
        mov (8|M0) r203.0<1>:f 0.0:f
        mov (8|M0) r204.0<1>:f 0.0:f
        mov (8|M0) r205.0<1>:f 0.0:f
        mov (8|M0) r206.0<1>:f 0.0:f
        mov (8|M0) r207.0<1>:f 0.0:f
        sync.allwr ($0,$1,$2,$3,$4,$5)
(W)     send.ugm (1|M0) r132 r8 null:0 a0.0 0x2240E500 {ExBSO,$0}
(W)     send.ugm (1|M0) r140 r9 null:0 a0.0 0x2240E500 {ExBSO,$1}
(W)     send.ugm (1|M0) r148 r10 null:0 a0.0 0x2240E500 {ExBSO,$2}
(W)     send.ugm (1|M0) r156 r11 null:0 a0.0 0x2240E500 {ExBSO,$3}
(W)     send.ugm (1|M0) r164 r12 null:0 a0.0 0x2240E500 {ExBSO,$4}
(W)     send.ugm (1|M0) r172 r13 null:0 a0.0 0x2240E500 {ExBSO,$5}
Lpanelt6:
(W)     and (1|M0) r3.5<1>:ud r3.4<0;1,0>:ud 3:ud
        sync.nop null {A@1}
(W)     cmp (1|M0) (ne)f0.0 null<1>:ud r3.5<0;1,0>:ud 0:ud
        sync.nop null {A@1}
(W&f0.0) jmpi Lscaledt6
        sync.allwr ($8,$9)
        mov (8|M0) r20.0<1>:f r64.0<2;1,0>:hf
        shr (8|M0) r21.0<1>:ud r64.0<1;1,0>:ud 16:uw
        sync.nop null {A@1}
        mov (8|M0) r21.0<1>:f -r21.0<2;1,0>:hf
        and (8|M0) r16.0<1>:ud r65.0<1;1,0>:ud 0x3F3F3F3F:ud
        and (8|M0) r18.0<1>:ud r66.0<1;1,0>:ud 0x3F3F3F3F:ud
        shr (8|M0) r17.0<1>:ud r65.0<1;1,0>:ud 2:w
        shr (8|M0) r19.0<1>:ud r66.0<1;1,0>:ud 2:w
        shr (8|M0) r24.0<1>:ud r67.0<1;1,0>:ud 4:w
        sync.nop null {A@1}
        and (8|M0) r17.0<1>:ud r17.0<1;1,0>:ud 0x30303030:ud
        and (8|M0) r19.0<1>:ud r19.0<1;1,0>:ud 0x30303030:ud
        sync.nop null {A@1}
        bfn.0xF8 (8|M0) r17.0<1>:ud r67.0<1;0>:ud r28.0<0;0>:ud r17.0<1>:ud
        bfn.0xF8 (8|M0) r19.0<1>:ud r24.0<1;0>:ud r28.0<0;0>:ud r19.0<1>:ud
        mov (8|M0) r48.0<1>:ud r56.0<1;1,0>:ud
        mov (8|M0) r49.0<1>:ud r57.0<1;1,0>:ud
        mov (8|M0) r50.0<1>:ud r58.0<1;1,0>:ud
        mov (8|M0) r51.0<1>:ud r59.0<1;1,0>:ud
        mov (8|M0) r52.0<1>:ud r60.0<1;1,0>:ud
        mov (8|M0) r53.0<1>:ud r61.0<1;1,0>:ud
        mov (8|M0) r54.0<1>:ud r62.0<1;1,0>:ud
        mov (8|M0) r55.0<1>:ud r63.0<1;1,0>:ud
(W)     cmp (1|M0) (ge)f0.0 null<1>:ud r3.4<0;1,0>:ud 28:ud
        sync.nop null {A@1}
(W&f0.0) jmpi Lscaledt6
(W)     add (8|M0) r5.0<1>:ud r5.0<1;1,0>:ud 1408:ud {$8.src}
(W)     add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud 1408:ud {$9.src}
        sync.nop null {A@1}
        send.ugm (8|M0) r64 r5 null:0 a0.2 0x22403500 {ExBSO,$8}
        send.ugm (8|M0) r56 r6 null:0 a0.2 0x22804500 {ExBSO,$9}
Lscaledt6:
        sync.nop null {A@1}
        sync.nop null {$10.dst}
        mov (8|M0) r72.0<1>:ud r80.0<1;1,0>:ud
        mov (8|M0) r73.0<1>:ud r81.0<1;1,0>:ud
        mov (8|M0) r74.0<1>:ud r82.0<1;1,0>:ud
        mov (8|M0) r75.0<1>:ud r83.0<1;1,0>:ud
        mov (8|M0) r76.0<1>:ud r84.0<1;1,0>:ud
        mov (8|M0) r77.0<1>:ud r85.0<1;1,0>:ud
        mov (8|M0) r78.0<1>:ud r86.0<1;1,0>:ud
        mov (8|M0) r79.0<1>:ud r87.0<1;1,0>:ud
(W)     cmp (1|M0) (lt)f1.0 null<1>:ud r3.4<0;1,0>:ud 31:ud
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r3.5<0;1,0>:ud 3:ud
        sync.nop null {A@1}
(W&~f1.0) jmpi Lloadedt6
(W)     add (8|M0) r7.0<1>:ud r7.0<1;1,0>:ud 256:ud
        sync.nop null {A@1}
(W)     mov (1|M0) r3.6<1>:ud 0:ud
        sync.nop null {A@1}
(W&f0.0) mov (1|M0) r3.6<1>:ud 384:ud
        sync.nop null {A@1}
(W)     add (8|M0) r7.0<1>:ud r7.0<1;1,0>:ud r3.6<0;1,0>:ud
        sync.nop null {A@1}
        send.ugm (8|M0) r80 r7 null:0 a0.2 0x22804500 {ExBSO,$10}
Lloadedt6:
        mov (8|M0) r22.0<4>:ub r16.0<4;1,0>:ub {A@1}
        mov (8|M0) r23.0<4>:ub r18.0<4;1,0>:ub
        sync.nop null {A@1}
        mov (8|M0) r22.0<1>:f r22.0<4;1,0>:ub
        mov (8|M0) r23.0<1>:f r23.0<4;1,0>:ub
        sync.nop null {A@1}
        mul (8|M0) r22.0<1>:f r20.0<1;1,0>:f r22.0<1;1,0>:f
        mul (8|M0) r23.0<1>:f r21.0<1;1,0>:f r23.0<1;1,0>:f
        ror (8|M0) r24.0<1>:ud r48.0<1;1,0>:ud 28:ud
        ror (8|M0) r25.0<1>:ud r49.0<1;1,0>:ud 28:ud
        ror (8|M0) r26.0<1>:ud r50.0<1;1,0>:ud 28:ud
        ror (8|M0) r27.0<1>:ud r51.0<1;1,0>:ud 28:ud
        and (8|M0) r24.0<1>:ud r24.0<1;1,0>:ud 0x10101010:ud {I@4}
        and (8|M0) r25.0<1>:ud r25.0<1;1,0>:ud 0x10101010:ud {I@4}
        and (8|M0) r26.0<1>:ud r26.0<1;1,0>:ud 0x10101010:ud {I@4}
        and (8|M0) r27.0<1>:ud r27.0<1;1,0>:ud 0x10101010:ud {I@4}
        bfn.0xF8 (8|M0) r24.0<1>:ud r72.0<1;0>:ud r28.0<0;0>:ud r24.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r25.0<1>:ud r73.0<1;0>:ud r28.0<0;0>:ud r25.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r26.0<1>:ud r74.0<1;0>:ud r28.0<0;0>:ud r26.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r27.0<1>:ud r75.0<1;0>:ud r28.0<0;0>:ud r27.0<1>:ud {I@4}
        sync.nop null {A@1}
        mov (8|M0) r35.0<4>:ub r24.3<4;1,0>:ub
        mov (8|M0) r39.0<4>:ub r25.3<4;1,0>:ub
        mov (8|M0) r43.0<4>:ub r26.3<4;1,0>:ub
        mov (8|M0) r47.0<4>:ub r27.3<4;1,0>:ub
        mov (8|M0) r34.0<4>:ub r24.2<4;1,0>:ub
        mov (8|M0) r38.0<4>:ub r25.2<4;1,0>:ub
        mov (8|M0) r42.0<4>:ub r26.2<4;1,0>:ub
        mov (8|M0) r46.0<4>:ub r27.2<4;1,0>:ub
        mov (8|M0) r33.0<4>:ub r24.1<4;1,0>:ub
        mov (8|M0) r37.0<4>:ub r25.1<4;1,0>:ub
        mov (8|M0) r41.0<4>:ub r26.1<4;1,0>:ub
        mov (8|M0) r45.0<4>:ub r27.1<4;1,0>:ub
        sync.nop null {A@1}
        mov (8|M0) r35.0<1>:f r35.0<4;1,0>:ub
        mov (8|M0) r39.0<1>:f r39.0<4;1,0>:ub
        mov (8|M0) r43.0<1>:f r43.0<4;1,0>:ub
        mov (8|M0) r47.0<1>:f r47.0<4;1,0>:ub
        mov (8|M0) r34.0<1>:f r34.0<4;1,0>:ub
        mov (8|M0) r38.0<1>:f r38.0<4;1,0>:ub
        mov (8|M0) r42.0<1>:f r42.0<4;1,0>:ub
        mov (8|M0) r46.0<1>:f r46.0<4;1,0>:ub
        mov (8|M0) r33.0<1>:f r33.0<4;1,0>:ub
        mov (8|M0) r37.0<1>:f r37.0<4;1,0>:ub
        mov (8|M0) r41.0<1>:f r41.0<4;1,0>:ub
        mov (8|M0) r45.0<1>:f r45.0<4;1,0>:ub
        mov (8|M0) r32.0<1>:f r24.0<4;1,0>:ub
        mov (8|M0) r36.0<1>:f r25.0<4;1,0>:ub
        mov (8|M0) r40.0<1>:f r26.0<4;1,0>:ub
        mov (8|M0) r44.0<1>:f r27.0<4;1,0>:ub
        mad (8|M0) r35.0<1>:f r23.0<1;0>:f r35.0<1;0>:f r22.0<1>:f {A@1}
        mad (8|M0) r39.0<1>:f r23.0<1;0>:f r39.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r43.0<1>:f r23.0<1;0>:f r43.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r47.0<1>:f r23.0<1;0>:f r47.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r34.0<1>:f r23.0<1;0>:f r34.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r38.0<1>:f r23.0<1;0>:f r38.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r42.0<1>:f r23.0<1;0>:f r42.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r46.0<1>:f r23.0<1;0>:f r46.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r33.0<1>:f r23.0<1;0>:f r33.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r37.0<1>:f r23.0<1;0>:f r37.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r41.0<1>:f r23.0<1;0>:f r41.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r45.0<1>:f r23.0<1;0>:f r45.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r32.0<1>:f r23.0<1;0>:f r32.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r36.0<1>:f r23.0<1;0>:f r36.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r40.0<1>:f r23.0<1;0>:f r40.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r44.0<1>:f r23.0<1;0>:f r44.0<1;0>:f r22.0<1>:f {F@7}
        sync.nop null {A@1}
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r128.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r128.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r129.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r129.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r136.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r136.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r137.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r137.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r128.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r128.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r129.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r129.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r136.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r136.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r137.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r137.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r128.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r128.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r129.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r129.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r136.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r136.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r137.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r137.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r128.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r128.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r129.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r129.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r136.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r136.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r137.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r137.4<0>:f
        add (8|M0) r96.0<1>:f r96.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r97.0<1>:f r97.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r98.0<1>:f r98.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r99.0<1>:f r99.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r104.0<1>:f r104.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r105.0<1>:f r105.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r106.0<1>:f r106.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r107.0<1>:f r107.0<1;1,0>:f acc7.0<1;1,0>:f
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r144.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r144.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r145.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r145.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r152.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r152.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r153.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r153.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r144.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r144.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r145.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r145.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r152.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r152.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r153.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r153.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r144.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r144.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r145.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r145.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r152.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r152.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r153.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r153.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r144.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r144.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r145.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r145.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r152.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r152.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r153.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r153.4<0>:f
        add (8|M0) r112.0<1>:f r112.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r113.0<1>:f r113.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r114.0<1>:f r114.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r115.0<1>:f r115.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r120.0<1>:f r120.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r121.0<1>:f r121.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r122.0<1>:f r122.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r123.0<1>:f r123.0<1;1,0>:f acc7.0<1;1,0>:f
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r160.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r160.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r161.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r161.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r168.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r168.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r169.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r169.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r160.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r160.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r161.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r161.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r168.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r168.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r169.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r169.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r160.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r160.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r161.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r161.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r168.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r168.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r169.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r169.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r160.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r160.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r161.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r161.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r168.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r168.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r169.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r169.4<0>:f
        add (8|M0) r192.0<1>:f r192.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r193.0<1>:f r193.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r194.0<1>:f r194.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r195.0<1>:f r195.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r200.0<1>:f r200.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r201.0<1>:f r201.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r202.0<1>:f r202.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r203.0<1>:f r203.0<1;1,0>:f acc7.0<1;1,0>:f
        ror (8|M0) r24.0<1>:ud r52.0<1;1,0>:ud 28:ud
        ror (8|M0) r25.0<1>:ud r53.0<1;1,0>:ud 28:ud
        ror (8|M0) r26.0<1>:ud r54.0<1;1,0>:ud 28:ud
        ror (8|M0) r27.0<1>:ud r55.0<1;1,0>:ud 28:ud
        and (8|M0) r24.0<1>:ud r24.0<1;1,0>:ud 0x10101010:ud {I@4}
        and (8|M0) r25.0<1>:ud r25.0<1;1,0>:ud 0x10101010:ud {I@4}
        and (8|M0) r26.0<1>:ud r26.0<1;1,0>:ud 0x10101010:ud {I@4}
        and (8|M0) r27.0<1>:ud r27.0<1;1,0>:ud 0x10101010:ud {I@4}
        bfn.0xF8 (8|M0) r24.0<1>:ud r76.0<1;0>:ud r28.0<0;0>:ud r24.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r25.0<1>:ud r77.0<1;0>:ud r28.0<0;0>:ud r25.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r26.0<1>:ud r78.0<1;0>:ud r28.0<0;0>:ud r26.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r27.0<1>:ud r79.0<1;0>:ud r28.0<0;0>:ud r27.0<1>:ud {I@4}
        sync.nop null {A@1}
        mov (8|M0) r35.0<4>:ub r24.3<4;1,0>:ub
        mov (8|M0) r39.0<4>:ub r25.3<4;1,0>:ub
        mov (8|M0) r43.0<4>:ub r26.3<4;1,0>:ub
        mov (8|M0) r47.0<4>:ub r27.3<4;1,0>:ub
        mov (8|M0) r34.0<4>:ub r24.2<4;1,0>:ub
        mov (8|M0) r38.0<4>:ub r25.2<4;1,0>:ub
        mov (8|M0) r42.0<4>:ub r26.2<4;1,0>:ub
        mov (8|M0) r46.0<4>:ub r27.2<4;1,0>:ub
        mov (8|M0) r33.0<4>:ub r24.1<4;1,0>:ub
        mov (8|M0) r37.0<4>:ub r25.1<4;1,0>:ub
        mov (8|M0) r41.0<4>:ub r26.1<4;1,0>:ub
        mov (8|M0) r45.0<4>:ub r27.1<4;1,0>:ub
        sync.nop null {A@1}
        mov (8|M0) r35.0<1>:f r35.0<4;1,0>:ub
        mov (8|M0) r39.0<1>:f r39.0<4;1,0>:ub
        mov (8|M0) r43.0<1>:f r43.0<4;1,0>:ub
        mov (8|M0) r47.0<1>:f r47.0<4;1,0>:ub
        mov (8|M0) r34.0<1>:f r34.0<4;1,0>:ub
        mov (8|M0) r38.0<1>:f r38.0<4;1,0>:ub
        mov (8|M0) r42.0<1>:f r42.0<4;1,0>:ub
        mov (8|M0) r46.0<1>:f r46.0<4;1,0>:ub
        mov (8|M0) r33.0<1>:f r33.0<4;1,0>:ub
        mov (8|M0) r37.0<1>:f r37.0<4;1,0>:ub
        mov (8|M0) r41.0<1>:f r41.0<4;1,0>:ub
        mov (8|M0) r45.0<1>:f r45.0<4;1,0>:ub
        mov (8|M0) r32.0<1>:f r24.0<4;1,0>:ub
        mov (8|M0) r36.0<1>:f r25.0<4;1,0>:ub
        mov (8|M0) r40.0<1>:f r26.0<4;1,0>:ub
        mov (8|M0) r44.0<1>:f r27.0<4;1,0>:ub
        mad (8|M0) r35.0<1>:f r23.0<1;0>:f r35.0<1;0>:f r22.0<1>:f {A@1}
        mad (8|M0) r39.0<1>:f r23.0<1;0>:f r39.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r43.0<1>:f r23.0<1;0>:f r43.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r47.0<1>:f r23.0<1;0>:f r47.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r34.0<1>:f r23.0<1;0>:f r34.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r38.0<1>:f r23.0<1;0>:f r38.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r42.0<1>:f r23.0<1;0>:f r42.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r46.0<1>:f r23.0<1;0>:f r46.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r33.0<1>:f r23.0<1;0>:f r33.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r37.0<1>:f r23.0<1;0>:f r37.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r41.0<1>:f r23.0<1;0>:f r41.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r45.0<1>:f r23.0<1;0>:f r45.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r32.0<1>:f r23.0<1;0>:f r32.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r36.0<1>:f r23.0<1;0>:f r36.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r40.0<1>:f r23.0<1;0>:f r40.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r44.0<1>:f r23.0<1;0>:f r44.0<1;0>:f r22.0<1>:f {F@7}
        sync.nop null {A@1}
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r130.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r130.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r131.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r131.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r138.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r138.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r139.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r139.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r130.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r130.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r131.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r131.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r138.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r138.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r139.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r139.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r130.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r130.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r131.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r131.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r138.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r138.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r139.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r139.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r130.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r130.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r131.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r131.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r138.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r138.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r139.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r139.4<0>:f
        add (8|M0) r100.0<1>:f r100.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r101.0<1>:f r101.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r102.0<1>:f r102.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r103.0<1>:f r103.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r108.0<1>:f r108.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r109.0<1>:f r109.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r110.0<1>:f r110.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r111.0<1>:f r111.0<1;1,0>:f acc7.0<1;1,0>:f
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r146.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r146.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r147.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r147.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r154.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r154.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r155.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r155.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r146.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r146.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r147.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r147.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r154.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r154.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r155.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r155.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r146.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r146.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r147.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r147.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r154.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r154.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r155.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r155.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r146.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r146.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r147.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r147.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r154.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r154.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r155.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r155.4<0>:f
        add (8|M0) r116.0<1>:f r116.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r117.0<1>:f r117.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r118.0<1>:f r118.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r119.0<1>:f r119.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r124.0<1>:f r124.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r125.0<1>:f r125.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r126.0<1>:f r126.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r127.0<1>:f r127.0<1;1,0>:f acc7.0<1;1,0>:f
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r162.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r162.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r163.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r163.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r170.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r170.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r171.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r171.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r162.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r162.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r163.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r163.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r170.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r170.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r171.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r171.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r162.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r162.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r163.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r163.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r170.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r170.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r171.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r171.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r162.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r162.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r163.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r163.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r170.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r170.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r171.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r171.4<0>:f
        add (8|M0) r196.0<1>:f r196.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r197.0<1>:f r197.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r198.0<1>:f r198.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r199.0<1>:f r199.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r204.0<1>:f r204.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r205.0<1>:f r205.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r206.0<1>:f r206.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r207.0<1>:f r207.0<1;1,0>:f acc7.0<1;1,0>:f
        sync.allwr ($0,$1,$2,$3,$4,$5)
        sync.nop null {A@1}
(W&~f1.0) jmpi Lhalf0t6
(W)     add (1|M0) r8.0<1>:ud r8.0<0;1,0>:ud 128:ud {$0.src}
(W)     add (1|M0) r9.0<1>:ud r9.0<0;1,0>:ud 128:ud {$1.src}
(W)     add (1|M0) r10.0<1>:ud r10.0<0;1,0>:ud 128:ud {$2.src}
(W)     add (1|M0) r11.0<1>:ud r11.0<0;1,0>:ud 128:ud {$3.src}
(W)     add (1|M0) r12.0<1>:ud r12.0<0;1,0>:ud 128:ud {$4.src}
(W)     add (1|M0) r13.0<1>:ud r13.0<0;1,0>:ud 128:ud {$5.src}
        sync.nop null {A@1}
(W)     send.ugm (1|M0) r128 r8 null:0 a0.0 0x2240E500 {ExBSO,$0}
(W)     send.ugm (1|M0) r136 r9 null:0 a0.0 0x2240E500 {ExBSO,$1}
(W)     send.ugm (1|M0) r144 r10 null:0 a0.0 0x2240E500 {ExBSO,$2}
(W)     send.ugm (1|M0) r152 r11 null:0 a0.0 0x2240E500 {ExBSO,$3}
(W)     send.ugm (1|M0) r160 r12 null:0 a0.0 0x2240E500 {ExBSO,$4}
(W)     send.ugm (1|M0) r168 r13 null:0 a0.0 0x2240E500 {ExBSO,$5}
Lhalf0t6:
        mov (8|M0) r22.0<4>:ub r16.1<4;1,0>:ub {A@1}
        mov (8|M0) r23.0<4>:ub r18.1<4;1,0>:ub
        sync.nop null {A@1}
        mov (8|M0) r22.0<1>:f r22.0<4;1,0>:ub
        mov (8|M0) r23.0<1>:f r23.0<4;1,0>:ub
        sync.nop null {A@1}
        mul (8|M0) r22.0<1>:f r20.0<1;1,0>:f r22.0<1;1,0>:f
        mul (8|M0) r23.0<1>:f r21.0<1;1,0>:f r23.0<1;1,0>:f
        ror (8|M0) r24.0<1>:ud r48.0<1;1,0>:ud 29:ud
        ror (8|M0) r25.0<1>:ud r49.0<1;1,0>:ud 29:ud
        ror (8|M0) r26.0<1>:ud r50.0<1;1,0>:ud 29:ud
        ror (8|M0) r27.0<1>:ud r51.0<1;1,0>:ud 29:ud
        shr (8|M0) r72.0<1>:ud r72.0<1;1,0>:ud 4:w
        shr (8|M0) r73.0<1>:ud r73.0<1;1,0>:ud 4:w
        shr (8|M0) r74.0<1>:ud r74.0<1;1,0>:ud 4:w
        shr (8|M0) r75.0<1>:ud r75.0<1;1,0>:ud 4:w
        and (8|M0) r24.0<1>:ud r24.0<1;1,0>:ud 0x10101010:ud {I@7}
        and (8|M0) r25.0<1>:ud r25.0<1;1,0>:ud 0x10101010:ud {I@7}
        and (8|M0) r26.0<1>:ud r26.0<1;1,0>:ud 0x10101010:ud {I@7}
        and (8|M0) r27.0<1>:ud r27.0<1;1,0>:ud 0x10101010:ud {I@7}
        bfn.0xF8 (8|M0) r24.0<1>:ud r72.0<1;0>:ud r28.0<0;0>:ud r24.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r25.0<1>:ud r73.0<1;0>:ud r28.0<0;0>:ud r25.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r26.0<1>:ud r74.0<1;0>:ud r28.0<0;0>:ud r26.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r27.0<1>:ud r75.0<1;0>:ud r28.0<0;0>:ud r27.0<1>:ud {I@4}
        sync.nop null {A@1}
        mov (8|M0) r35.0<4>:ub r24.3<4;1,0>:ub
        mov (8|M0) r39.0<4>:ub r25.3<4;1,0>:ub
        mov (8|M0) r43.0<4>:ub r26.3<4;1,0>:ub
        mov (8|M0) r47.0<4>:ub r27.3<4;1,0>:ub
        mov (8|M0) r34.0<4>:ub r24.2<4;1,0>:ub
        mov (8|M0) r38.0<4>:ub r25.2<4;1,0>:ub
        mov (8|M0) r42.0<4>:ub r26.2<4;1,0>:ub
        mov (8|M0) r46.0<4>:ub r27.2<4;1,0>:ub
        mov (8|M0) r33.0<4>:ub r24.1<4;1,0>:ub
        mov (8|M0) r37.0<4>:ub r25.1<4;1,0>:ub
        mov (8|M0) r41.0<4>:ub r26.1<4;1,0>:ub
        mov (8|M0) r45.0<4>:ub r27.1<4;1,0>:ub
        sync.nop null {A@1}
        mov (8|M0) r35.0<1>:f r35.0<4;1,0>:ub
        mov (8|M0) r39.0<1>:f r39.0<4;1,0>:ub
        mov (8|M0) r43.0<1>:f r43.0<4;1,0>:ub
        mov (8|M0) r47.0<1>:f r47.0<4;1,0>:ub
        mov (8|M0) r34.0<1>:f r34.0<4;1,0>:ub
        mov (8|M0) r38.0<1>:f r38.0<4;1,0>:ub
        mov (8|M0) r42.0<1>:f r42.0<4;1,0>:ub
        mov (8|M0) r46.0<1>:f r46.0<4;1,0>:ub
        mov (8|M0) r33.0<1>:f r33.0<4;1,0>:ub
        mov (8|M0) r37.0<1>:f r37.0<4;1,0>:ub
        mov (8|M0) r41.0<1>:f r41.0<4;1,0>:ub
        mov (8|M0) r45.0<1>:f r45.0<4;1,0>:ub
        mov (8|M0) r32.0<1>:f r24.0<4;1,0>:ub
        mov (8|M0) r36.0<1>:f r25.0<4;1,0>:ub
        mov (8|M0) r40.0<1>:f r26.0<4;1,0>:ub
        mov (8|M0) r44.0<1>:f r27.0<4;1,0>:ub
        mad (8|M0) r35.0<1>:f r23.0<1;0>:f r35.0<1;0>:f r22.0<1>:f {A@1}
        mad (8|M0) r39.0<1>:f r23.0<1;0>:f r39.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r43.0<1>:f r23.0<1;0>:f r43.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r47.0<1>:f r23.0<1;0>:f r47.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r34.0<1>:f r23.0<1;0>:f r34.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r38.0<1>:f r23.0<1;0>:f r38.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r42.0<1>:f r23.0<1;0>:f r42.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r46.0<1>:f r23.0<1;0>:f r46.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r33.0<1>:f r23.0<1;0>:f r33.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r37.0<1>:f r23.0<1;0>:f r37.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r41.0<1>:f r23.0<1;0>:f r41.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r45.0<1>:f r23.0<1;0>:f r45.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r32.0<1>:f r23.0<1;0>:f r32.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r36.0<1>:f r23.0<1;0>:f r36.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r40.0<1>:f r23.0<1;0>:f r40.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r44.0<1>:f r23.0<1;0>:f r44.0<1;0>:f r22.0<1>:f {F@7}
        sync.nop null {A@1}
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r132.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r132.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r133.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r133.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r140.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r140.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r141.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r141.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r132.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r132.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r133.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r133.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r140.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r140.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r141.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r141.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r132.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r132.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r133.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r133.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r140.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r140.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r141.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r141.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r132.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r132.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r133.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r133.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r140.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r140.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r141.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r141.4<0>:f
        add (8|M0) r96.0<1>:f r96.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r97.0<1>:f r97.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r98.0<1>:f r98.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r99.0<1>:f r99.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r104.0<1>:f r104.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r105.0<1>:f r105.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r106.0<1>:f r106.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r107.0<1>:f r107.0<1;1,0>:f acc7.0<1;1,0>:f
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r148.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r148.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r149.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r149.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r156.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r156.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r157.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r157.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r148.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r148.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r149.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r149.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r156.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r156.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r157.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r157.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r148.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r148.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r149.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r149.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r156.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r156.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r157.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r157.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r148.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r148.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r149.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r149.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r156.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r156.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r157.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r157.4<0>:f
        add (8|M0) r112.0<1>:f r112.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r113.0<1>:f r113.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r114.0<1>:f r114.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r115.0<1>:f r115.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r120.0<1>:f r120.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r121.0<1>:f r121.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r122.0<1>:f r122.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r123.0<1>:f r123.0<1;1,0>:f acc7.0<1;1,0>:f
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r164.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r164.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r165.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r165.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r172.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r172.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r173.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r173.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r164.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r164.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r165.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r165.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r172.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r172.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r173.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r173.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r164.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r164.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r165.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r165.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r172.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r172.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r173.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r173.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r164.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r164.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r165.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r165.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r172.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r172.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r173.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r173.4<0>:f
        add (8|M0) r192.0<1>:f r192.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r193.0<1>:f r193.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r194.0<1>:f r194.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r195.0<1>:f r195.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r200.0<1>:f r200.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r201.0<1>:f r201.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r202.0<1>:f r202.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r203.0<1>:f r203.0<1;1,0>:f acc7.0<1;1,0>:f
        ror (8|M0) r24.0<1>:ud r52.0<1;1,0>:ud 29:ud
        ror (8|M0) r25.0<1>:ud r53.0<1;1,0>:ud 29:ud
        ror (8|M0) r26.0<1>:ud r54.0<1;1,0>:ud 29:ud
        ror (8|M0) r27.0<1>:ud r55.0<1;1,0>:ud 29:ud
        shr (8|M0) r76.0<1>:ud r76.0<1;1,0>:ud 4:w
        shr (8|M0) r77.0<1>:ud r77.0<1;1,0>:ud 4:w
        shr (8|M0) r78.0<1>:ud r78.0<1;1,0>:ud 4:w
        shr (8|M0) r79.0<1>:ud r79.0<1;1,0>:ud 4:w
        and (8|M0) r24.0<1>:ud r24.0<1;1,0>:ud 0x10101010:ud {I@7}
        and (8|M0) r25.0<1>:ud r25.0<1;1,0>:ud 0x10101010:ud {I@7}
        and (8|M0) r26.0<1>:ud r26.0<1;1,0>:ud 0x10101010:ud {I@7}
        and (8|M0) r27.0<1>:ud r27.0<1;1,0>:ud 0x10101010:ud {I@7}
        bfn.0xF8 (8|M0) r24.0<1>:ud r76.0<1;0>:ud r28.0<0;0>:ud r24.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r25.0<1>:ud r77.0<1;0>:ud r28.0<0;0>:ud r25.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r26.0<1>:ud r78.0<1;0>:ud r28.0<0;0>:ud r26.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r27.0<1>:ud r79.0<1;0>:ud r28.0<0;0>:ud r27.0<1>:ud {I@4}
        sync.nop null {A@1}
        mov (8|M0) r35.0<4>:ub r24.3<4;1,0>:ub
        mov (8|M0) r39.0<4>:ub r25.3<4;1,0>:ub
        mov (8|M0) r43.0<4>:ub r26.3<4;1,0>:ub
        mov (8|M0) r47.0<4>:ub r27.3<4;1,0>:ub
        mov (8|M0) r34.0<4>:ub r24.2<4;1,0>:ub
        mov (8|M0) r38.0<4>:ub r25.2<4;1,0>:ub
        mov (8|M0) r42.0<4>:ub r26.2<4;1,0>:ub
        mov (8|M0) r46.0<4>:ub r27.2<4;1,0>:ub
        mov (8|M0) r33.0<4>:ub r24.1<4;1,0>:ub
        mov (8|M0) r37.0<4>:ub r25.1<4;1,0>:ub
        mov (8|M0) r41.0<4>:ub r26.1<4;1,0>:ub
        mov (8|M0) r45.0<4>:ub r27.1<4;1,0>:ub
        sync.nop null {A@1}
        mov (8|M0) r35.0<1>:f r35.0<4;1,0>:ub
        mov (8|M0) r39.0<1>:f r39.0<4;1,0>:ub
        mov (8|M0) r43.0<1>:f r43.0<4;1,0>:ub
        mov (8|M0) r47.0<1>:f r47.0<4;1,0>:ub
        mov (8|M0) r34.0<1>:f r34.0<4;1,0>:ub
        mov (8|M0) r38.0<1>:f r38.0<4;1,0>:ub
        mov (8|M0) r42.0<1>:f r42.0<4;1,0>:ub
        mov (8|M0) r46.0<1>:f r46.0<4;1,0>:ub
        mov (8|M0) r33.0<1>:f r33.0<4;1,0>:ub
        mov (8|M0) r37.0<1>:f r37.0<4;1,0>:ub
        mov (8|M0) r41.0<1>:f r41.0<4;1,0>:ub
        mov (8|M0) r45.0<1>:f r45.0<4;1,0>:ub
        mov (8|M0) r32.0<1>:f r24.0<4;1,0>:ub
        mov (8|M0) r36.0<1>:f r25.0<4;1,0>:ub
        mov (8|M0) r40.0<1>:f r26.0<4;1,0>:ub
        mov (8|M0) r44.0<1>:f r27.0<4;1,0>:ub
        mad (8|M0) r35.0<1>:f r23.0<1;0>:f r35.0<1;0>:f r22.0<1>:f {A@1}
        mad (8|M0) r39.0<1>:f r23.0<1;0>:f r39.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r43.0<1>:f r23.0<1;0>:f r43.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r47.0<1>:f r23.0<1;0>:f r47.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r34.0<1>:f r23.0<1;0>:f r34.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r38.0<1>:f r23.0<1;0>:f r38.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r42.0<1>:f r23.0<1;0>:f r42.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r46.0<1>:f r23.0<1;0>:f r46.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r33.0<1>:f r23.0<1;0>:f r33.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r37.0<1>:f r23.0<1;0>:f r37.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r41.0<1>:f r23.0<1;0>:f r41.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r45.0<1>:f r23.0<1;0>:f r45.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r32.0<1>:f r23.0<1;0>:f r32.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r36.0<1>:f r23.0<1;0>:f r36.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r40.0<1>:f r23.0<1;0>:f r40.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r44.0<1>:f r23.0<1;0>:f r44.0<1;0>:f r22.0<1>:f {F@7}
        sync.nop null {A@1}
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r134.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r134.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r135.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r135.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r142.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r142.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r143.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r143.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r134.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r134.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r135.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r135.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r142.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r142.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r143.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r143.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r134.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r134.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r135.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r135.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r142.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r142.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r143.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r143.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r134.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r134.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r135.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r135.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r142.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r142.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r143.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r143.4<0>:f
        add (8|M0) r100.0<1>:f r100.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r101.0<1>:f r101.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r102.0<1>:f r102.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r103.0<1>:f r103.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r108.0<1>:f r108.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r109.0<1>:f r109.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r110.0<1>:f r110.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r111.0<1>:f r111.0<1;1,0>:f acc7.0<1;1,0>:f
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r150.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r150.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r151.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r151.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r158.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r158.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r159.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r159.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r150.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r150.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r151.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r151.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r158.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r158.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r159.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r159.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r150.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r150.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r151.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r151.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r158.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r158.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r159.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r159.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r150.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r150.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r151.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r151.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r158.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r158.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r159.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r159.4<0>:f
        add (8|M0) r116.0<1>:f r116.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r117.0<1>:f r117.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r118.0<1>:f r118.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r119.0<1>:f r119.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r124.0<1>:f r124.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r125.0<1>:f r125.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r126.0<1>:f r126.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r127.0<1>:f r127.0<1;1,0>:f acc7.0<1;1,0>:f
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r166.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r166.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r167.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r167.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r174.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r174.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r175.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r175.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r166.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r166.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r167.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r167.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r174.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r174.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r175.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r175.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r166.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r166.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r167.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r167.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r174.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r174.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r175.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r175.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r166.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r166.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r167.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r167.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r174.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r174.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r175.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r175.4<0>:f
        add (8|M0) r196.0<1>:f r196.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r197.0<1>:f r197.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r198.0<1>:f r198.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r199.0<1>:f r199.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r204.0<1>:f r204.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r205.0<1>:f r205.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r206.0<1>:f r206.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r207.0<1>:f r207.0<1;1,0>:f acc7.0<1;1,0>:f
        sync.allwr ($0,$1,$2,$3,$4,$5)
        sync.nop null {A@1}
(W&~f1.0) jmpi Lhalf1t6
(W)     add (1|M0) r8.0<1>:ud r8.0<0;1,0>:ud 128:ud {$0.src}
(W)     add (1|M0) r9.0<1>:ud r9.0<0;1,0>:ud 128:ud {$1.src}
(W)     add (1|M0) r10.0<1>:ud r10.0<0;1,0>:ud 128:ud {$2.src}
(W)     add (1|M0) r11.0<1>:ud r11.0<0;1,0>:ud 128:ud {$3.src}
(W)     add (1|M0) r12.0<1>:ud r12.0<0;1,0>:ud 128:ud {$4.src}
(W)     add (1|M0) r13.0<1>:ud r13.0<0;1,0>:ud 128:ud {$5.src}
        sync.nop null {A@1}
(W)     send.ugm (1|M0) r132 r8 null:0 a0.0 0x2240E500 {ExBSO,$0}
(W)     send.ugm (1|M0) r140 r9 null:0 a0.0 0x2240E500 {ExBSO,$1}
(W)     send.ugm (1|M0) r148 r10 null:0 a0.0 0x2240E500 {ExBSO,$2}
(W)     send.ugm (1|M0) r156 r11 null:0 a0.0 0x2240E500 {ExBSO,$3}
(W)     send.ugm (1|M0) r164 r12 null:0 a0.0 0x2240E500 {ExBSO,$4}
(W)     send.ugm (1|M0) r172 r13 null:0 a0.0 0x2240E500 {ExBSO,$5}
Lhalf1t6:
        ror (8|M0) r48.0<1>:ud r48.0<1;1,0>:ud 2:ud {A@1}
        ror (8|M0) r49.0<1>:ud r49.0<1;1,0>:ud 2:ud
        ror (8|M0) r50.0<1>:ud r50.0<1;1,0>:ud 2:ud
        ror (8|M0) r51.0<1>:ud r51.0<1;1,0>:ud 2:ud
        ror (8|M0) r52.0<1>:ud r52.0<1;1,0>:ud 2:ud
        ror (8|M0) r53.0<1>:ud r53.0<1;1,0>:ud 2:ud
        ror (8|M0) r54.0<1>:ud r54.0<1;1,0>:ud 2:ud
        ror (8|M0) r55.0<1>:ud r55.0<1;1,0>:ud 2:ud
        shl (8|M0) r24.0<1>:ud r17.0<1;1,0>:ud 16:w
        shl (8|M0) r25.0<1>:ud r19.0<1;1,0>:ud 16:w
        shr (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud 16:w
        shr (8|M0) r17.0<1>:ud r17.0<1;1,0>:ud 16:w
        shr (8|M0) r18.0<1>:ud r18.0<1;1,0>:ud 16:w
        shr (8|M0) r19.0<1>:ud r19.0<1;1,0>:ud 16:w
        sync.nop null {A@1}
        or (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r24.0<1;1,0>:ud
        or (8|M0) r18.0<1>:ud r18.0<1;1,0>:ud r25.0<1;1,0>:ud
(W)     add (1|M0) r3.4<1>:ud r3.4<0;1,0>:ud 1:ud
        sync.nop null {A@1}
(W&f1.0) jmpi Lpanelt6
        add (8|M0) r32.0<1>:f r96.0<1;1,0>:f r100.0<1;1,0>:f
        add (8|M0) r33.0<1>:f r97.0<1;1,0>:f r101.0<1;1,0>:f
        add (8|M0) r34.0<1>:f r98.0<1;1,0>:f r102.0<1;1,0>:f
        add (8|M0) r35.0<1>:f r99.0<1;1,0>:f r103.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r36.0<1>:f r32.0<1;1,0>:f r34.0<1;1,0>:f
        add (8|M0) r37.0<1>:f r33.0<1;1,0>:f r35.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r40.0<1>:f r36.0<1;1,0>:f r37.0<1;1,0>:f
        add (8|M0) r32.0<1>:f r104.0<1;1,0>:f r108.0<1;1,0>:f
        add (8|M0) r33.0<1>:f r105.0<1;1,0>:f r109.0<1;1,0>:f
        add (8|M0) r34.0<1>:f r106.0<1;1,0>:f r110.0<1;1,0>:f
        add (8|M0) r35.0<1>:f r107.0<1;1,0>:f r111.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r36.0<1>:f r32.0<1;1,0>:f r34.0<1;1,0>:f
        add (8|M0) r37.0<1>:f r33.0<1;1,0>:f r35.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r41.0<1>:f r36.0<1;1,0>:f r37.0<1;1,0>:f
        add (8|M0) r32.0<1>:f r112.0<1;1,0>:f r116.0<1;1,0>:f
        add (8|M0) r33.0<1>:f r113.0<1;1,0>:f r117.0<1;1,0>:f
        add (8|M0) r34.0<1>:f r114.0<1;1,0>:f r118.0<1;1,0>:f
        add (8|M0) r35.0<1>:f r115.0<1;1,0>:f r119.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r36.0<1>:f r32.0<1;1,0>:f r34.0<1;1,0>:f
        add (8|M0) r37.0<1>:f r33.0<1;1,0>:f r35.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r42.0<1>:f r36.0<1;1,0>:f r37.0<1;1,0>:f
        add (8|M0) r32.0<1>:f r120.0<1;1,0>:f r124.0<1;1,0>:f
        add (8|M0) r33.0<1>:f r121.0<1;1,0>:f r125.0<1;1,0>:f
        add (8|M0) r34.0<1>:f r122.0<1;1,0>:f r126.0<1;1,0>:f
        add (8|M0) r35.0<1>:f r123.0<1;1,0>:f r127.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r36.0<1>:f r32.0<1;1,0>:f r34.0<1;1,0>:f
        add (8|M0) r37.0<1>:f r33.0<1;1,0>:f r35.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r43.0<1>:f r36.0<1;1,0>:f r37.0<1;1,0>:f
        add (8|M0) r32.0<1>:f r192.0<1;1,0>:f r196.0<1;1,0>:f
        add (8|M0) r33.0<1>:f r193.0<1;1,0>:f r197.0<1;1,0>:f
        add (8|M0) r34.0<1>:f r194.0<1;1,0>:f r198.0<1;1,0>:f
        add (8|M0) r35.0<1>:f r195.0<1;1,0>:f r199.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r36.0<1>:f r32.0<1;1,0>:f r34.0<1;1,0>:f
        add (8|M0) r37.0<1>:f r33.0<1;1,0>:f r35.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r44.0<1>:f r36.0<1;1,0>:f r37.0<1;1,0>:f
        add (8|M0) r32.0<1>:f r200.0<1;1,0>:f r204.0<1;1,0>:f
        add (8|M0) r33.0<1>:f r201.0<1;1,0>:f r205.0<1;1,0>:f
        add (8|M0) r34.0<1>:f r202.0<1;1,0>:f r206.0<1;1,0>:f
        add (8|M0) r35.0<1>:f r203.0<1;1,0>:f r207.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r36.0<1>:f r32.0<1;1,0>:f r34.0<1;1,0>:f
        add (8|M0) r37.0<1>:f r33.0<1;1,0>:f r35.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r45.0<1>:f r36.0<1;1,0>:f r37.0<1;1,0>:f
        sync.nop null {A@1}
// Rows below the split go to y, the others to z.
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r3.1<0;1,0>:ud r2.2<0;1,0>:ud
        sync.nop null {A@1}
(W&f0.0) sel (1|M0) r29.0<1>:ud r1.4<0;1,0>:ud r1.6<0;1,0>:ud
(W&f0.0) sel (1|M0) r29.1<1>:ud r1.5<0;1,0>:ud r1.7<0;1,0>:ud
(W)     mov (1|M0) r29.2<1>:ud r2.2<0;1,0>:ud
        sync.nop null {A@1}
(W&f0.0) mov (1|M0) r29.2<1>:ud 0:ud
(W)     add (1|M0) r29.3<1>:ud r2.1<0;1,0>:ud -r2.2<0;1,0>:ud
        sync.nop null {A@1}
(W&f0.0) mov (1|M0) r29.3<1>:ud r2.2<0;1,0>:ud
(W)     add (1|M0) r29.2<1>:ud r3.1<0;1,0>:ud -r29.2<0;1,0>:ud
        sync.nop null {A@1}
(W)     shl (1|M0) r29.2<1>:ud r29.2<0;1,0>:ud 2:w
(W)     shl (1|M0) r29.3<1>:ud r29.3<0;1,0>:ud 2:w
        sync.nop null {A@1}
(W)     addc (1|M0) r8.0<1>:ud r29.0<0;1,0>:ud r29.2<0;1,0>:ud {AccWrEn}
        sync.nop null {A@1}
(W)     mov (1|M0) r30.0<1>:ud acc0.0<0;1,0>:ud
        sync.nop null {A@1}
(W)     add (1|M0) r8.1<1>:ud r30.0<0;1,0>:ud r29.1<0;1,0>:ud
(W)     add (1|M0) r29.2<1>:ud r29.2<0;1,0>:ud r29.3<0;1,0>:ud
        sync.nop null {A@1}
(W)     send.ugm (1|M0) null r8 r40:1 0x0 0x0200C584 {$0}
(W)     addc (1|M0) r9.0<1>:ud r29.0<0;1,0>:ud r29.2<0;1,0>:ud {AccWrEn}
        sync.nop null {A@1}
(W)     mov (1|M0) r30.0<1>:ud acc0.0<0;1,0>:ud
        sync.nop null {A@1}
(W)     add (1|M0) r9.1<1>:ud r30.0<0;1,0>:ud r29.1<0;1,0>:ud
(W)     add (1|M0) r29.2<1>:ud r29.2<0;1,0>:ud r29.3<0;1,0>:ud
        sync.nop null {A@1}
(W)     send.ugm (1|M0) null r9 r41:1 0x0 0x0200C584 {$1}
(W)     addc (1|M0) r10.0<1>:ud r29.0<0;1,0>:ud r29.2<0;1,0>:ud {AccWrEn}
        sync.nop null {A@1}
(W)     mov (1|M0) r30.0<1>:ud acc0.0<0;1,0>:ud
        sync.nop null {A@1}
(W)     add (1|M0) r10.1<1>:ud r30.0<0;1,0>:ud r29.1<0;1,0>:ud
(W)     add (1|M0) r29.2<1>:ud r29.2<0;1,0>:ud r29.3<0;1,0>:ud
        sync.nop null {A@1}
(W)     send.ugm (1|M0) null r10 r42:1 0x0 0x0200C584 {$2}
(W)     addc (1|M0) r11.0<1>:ud r29.0<0;1,0>:ud r29.2<0;1,0>:ud {AccWrEn}
        sync.nop null {A@1}
(W)     mov (1|M0) r30.0<1>:ud acc0.0<0;1,0>:ud
        sync.nop null {A@1}
(W)     add (1|M0) r11.1<1>:ud r30.0<0;1,0>:ud r29.1<0;1,0>:ud
(W)     add (1|M0) r29.2<1>:ud r29.2<0;1,0>:ud r29.3<0;1,0>:ud
        sync.nop null {A@1}
(W)     send.ugm (1|M0) null r11 r43:1 0x0 0x0200C584 {$3}
(W)     addc (1|M0) r12.0<1>:ud r29.0<0;1,0>:ud r29.2<0;1,0>:ud {AccWrEn}
        sync.nop null {A@1}
(W)     mov (1|M0) r30.0<1>:ud acc0.0<0;1,0>:ud
        sync.nop null {A@1}
(W)     add (1|M0) r12.1<1>:ud r30.0<0;1,0>:ud r29.1<0;1,0>:ud
(W)     add (1|M0) r29.2<1>:ud r29.2<0;1,0>:ud r29.3<0;1,0>:ud
        sync.nop null {A@1}
(W)     send.ugm (1|M0) null r12 r44:1 0x0 0x0200C584 {$4}
(W)     addc (1|M0) r13.0<1>:ud r29.0<0;1,0>:ud r29.2<0;1,0>:ud {AccWrEn}
        sync.nop null {A@1}
(W)     mov (1|M0) r30.0<1>:ud acc0.0<0;1,0>:ud
        sync.nop null {A@1}
(W)     add (1|M0) r13.1<1>:ud r30.0<0;1,0>:ud r29.1<0;1,0>:ud
(W)     add (1|M0) r29.2<1>:ud r29.2<0;1,0>:ud r29.3<0;1,0>:ud
        sync.nop null {A@1}
(W)     send.ugm (1|M0) null r13 r45:1 0x0 0x0200C584 {$5}
(W)     jmpi Lend
Ltokens5:
(W)     add (1|M0) r8.0<1>:ud r4.0<0;1,0>:ud 0:ud
(W)     add (1|M0) r9.0<1>:ud r4.0<0;1,0>:ud 8192:ud
(W)     add (1|M0) r10.0<1>:ud r4.0<0;1,0>:ud 16384:ud
(W)     add (1|M0) r11.0<1>:ud r4.0<0;1,0>:ud 24576:ud
(W)     add (1|M0) r12.0<1>:ud r4.0<0;1,0>:ud 32768:ud
(W)     mov (1|M0) r28.0<1>:ud 0x0F0F0F0F:ud
(W)     mov (1|M0) r3.4<1>:ud 0:ud
(W)     mov (1|M0) r3.6<1>:ud r5.0<0;1,0>:ud
(W)     mov (8|M0) r30.0<1>:uw 0x76543210:v
        sync.nop null {A@1}
(W)     shl (8|M0) r5.0<1>:ud r30.0<1;1,0>:uw 4:w
(W)     shl (8|M0) r6.0<1>:ud r30.0<1;1,0>:uw 5:w
        sync.nop null {A@1}
(W)     add (8|M0) r5.0<1>:ud r5.0<1;1,0>:ud r3.6<0;1,0>:ud
(W)     add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud r3.6<0;1,0>:ud
        sync.nop null {A@1}
(W)     add (8|M0) r7.0<1>:ud r6.0<1;1,0>:ud 384:ud
(W)     add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud 128:ud
        sync.nop null {A@1}
        send.ugm (8|M0) r64 r5 null:0 a0.2 0x22403500 {ExBSO,$8}
        send.ugm (8|M0) r56 r6 null:0 a0.2 0x22804500 {ExBSO,$9}
        send.ugm (8|M0) r80 r7 null:0 a0.2 0x22804500 {ExBSO,$10}
(W)     send.ugm (1|M0) r128 r8 null:0 a0.0 0x2240E500 {ExBSO,$0}
(W)     send.ugm (1|M0) r136 r9 null:0 a0.0 0x2240E500 {ExBSO,$1}
(W)     send.ugm (1|M0) r144 r10 null:0 a0.0 0x2240E500 {ExBSO,$2}
(W)     send.ugm (1|M0) r152 r11 null:0 a0.0 0x2240E500 {ExBSO,$3}
(W)     send.ugm (1|M0) r160 r12 null:0 a0.0 0x2240E500 {ExBSO,$4}
(W)     add (1|M0) r8.0<1>:ud r8.0<0;1,0>:ud 128:ud {$0.src}
(W)     add (1|M0) r9.0<1>:ud r9.0<0;1,0>:ud 128:ud {$1.src}
(W)     add (1|M0) r10.0<1>:ud r10.0<0;1,0>:ud 128:ud {$2.src}
(W)     add (1|M0) r11.0<1>:ud r11.0<0;1,0>:ud 128:ud {$3.src}
(W)     add (1|M0) r12.0<1>:ud r12.0<0;1,0>:ud 128:ud {$4.src}
        sync.nop null {A@1}
        mov (8|M0) r96.0<1>:f 0.0:f
        mov (8|M0) r97.0<1>:f 0.0:f
        mov (8|M0) r98.0<1>:f 0.0:f
        mov (8|M0) r99.0<1>:f 0.0:f
        mov (8|M0) r100.0<1>:f 0.0:f
        mov (8|M0) r101.0<1>:f 0.0:f
        mov (8|M0) r102.0<1>:f 0.0:f
        mov (8|M0) r103.0<1>:f 0.0:f
        mov (8|M0) r104.0<1>:f 0.0:f
        mov (8|M0) r105.0<1>:f 0.0:f
        mov (8|M0) r106.0<1>:f 0.0:f
        mov (8|M0) r107.0<1>:f 0.0:f
        mov (8|M0) r108.0<1>:f 0.0:f
        mov (8|M0) r109.0<1>:f 0.0:f
        mov (8|M0) r110.0<1>:f 0.0:f
        mov (8|M0) r111.0<1>:f 0.0:f
        mov (8|M0) r112.0<1>:f 0.0:f
        mov (8|M0) r113.0<1>:f 0.0:f
        mov (8|M0) r114.0<1>:f 0.0:f
        mov (8|M0) r115.0<1>:f 0.0:f
        mov (8|M0) r116.0<1>:f 0.0:f
        mov (8|M0) r117.0<1>:f 0.0:f
        mov (8|M0) r118.0<1>:f 0.0:f
        mov (8|M0) r119.0<1>:f 0.0:f
        mov (8|M0) r120.0<1>:f 0.0:f
        mov (8|M0) r121.0<1>:f 0.0:f
        mov (8|M0) r122.0<1>:f 0.0:f
        mov (8|M0) r123.0<1>:f 0.0:f
        mov (8|M0) r124.0<1>:f 0.0:f
        mov (8|M0) r125.0<1>:f 0.0:f
        mov (8|M0) r126.0<1>:f 0.0:f
        mov (8|M0) r127.0<1>:f 0.0:f
        mov (8|M0) r192.0<1>:f 0.0:f
        mov (8|M0) r193.0<1>:f 0.0:f
        mov (8|M0) r194.0<1>:f 0.0:f
        mov (8|M0) r195.0<1>:f 0.0:f
        mov (8|M0) r196.0<1>:f 0.0:f
        mov (8|M0) r197.0<1>:f 0.0:f
        mov (8|M0) r198.0<1>:f 0.0:f
        mov (8|M0) r199.0<1>:f 0.0:f
        sync.allwr ($0,$1,$2,$3,$4)
(W)     send.ugm (1|M0) r132 r8 null:0 a0.0 0x2240E500 {ExBSO,$0}
(W)     send.ugm (1|M0) r140 r9 null:0 a0.0 0x2240E500 {ExBSO,$1}
(W)     send.ugm (1|M0) r148 r10 null:0 a0.0 0x2240E500 {ExBSO,$2}
(W)     send.ugm (1|M0) r156 r11 null:0 a0.0 0x2240E500 {ExBSO,$3}
(W)     send.ugm (1|M0) r164 r12 null:0 a0.0 0x2240E500 {ExBSO,$4}
Lpanelt5:
(W)     and (1|M0) r3.5<1>:ud r3.4<0;1,0>:ud 3:ud
        sync.nop null {A@1}
(W)     cmp (1|M0) (ne)f0.0 null<1>:ud r3.5<0;1,0>:ud 0:ud
        sync.nop null {A@1}
(W&f0.0) jmpi Lscaledt5
        sync.allwr ($8,$9)
        mov (8|M0) r20.0<1>:f r64.0<2;1,0>:hf
        shr (8|M0) r21.0<1>:ud r64.0<1;1,0>:ud 16:uw
        sync.nop null {A@1}
        mov (8|M0) r21.0<1>:f -r21.0<2;1,0>:hf
        and (8|M0) r16.0<1>:ud r65.0<1;1,0>:ud 0x3F3F3F3F:ud
        and (8|M0) r18.0<1>:ud r66.0<1;1,0>:ud 0x3F3F3F3F:ud
        shr (8|M0) r17.0<1>:ud r65.0<1;1,0>:ud 2:w
        shr (8|M0) r19.0<1>:ud r66.0<1;1,0>:ud 2:w
        shr (8|M0) r24.0<1>:ud r67.0<1;1,0>:ud 4:w
        sync.nop null {A@1}
        and (8|M0) r17.0<1>:ud r17.0<1;1,0>:ud 0x30303030:ud
        and (8|M0) r19.0<1>:ud r19.0<1;1,0>:ud 0x30303030:ud
        sync.nop null {A@1}
        bfn.0xF8 (8|M0) r17.0<1>:ud r67.0<1;0>:ud r28.0<0;0>:ud r17.0<1>:ud
        bfn.0xF8 (8|M0) r19.0<1>:ud r24.0<1;0>:ud r28.0<0;0>:ud r19.0<1>:ud
        mov (8|M0) r48.0<1>:ud r56.0<1;1,0>:ud
        mov (8|M0) r49.0<1>:ud r57.0<1;1,0>:ud
        mov (8|M0) r50.0<1>:ud r58.0<1;1,0>:ud
        mov (8|M0) r51.0<1>:ud r59.0<1;1,0>:ud
        mov (8|M0) r52.0<1>:ud r60.0<1;1,0>:ud
        mov (8|M0) r53.0<1>:ud r61.0<1;1,0>:ud
        mov (8|M0) r54.0<1>:ud r62.0<1;1,0>:ud
        mov (8|M0) r55.0<1>:ud r63.0<1;1,0>:ud
(W)     cmp (1|M0) (ge)f0.0 null<1>:ud r3.4<0;1,0>:ud 28:ud
        sync.nop null {A@1}
(W&f0.0) jmpi Lscaledt5
(W)     add (8|M0) r5.0<1>:ud r5.0<1;1,0>:ud 1408:ud {$8.src}
(W)     add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud 1408:ud {$9.src}
        sync.nop null {A@1}
        send.ugm (8|M0) r64 r5 null:0 a0.2 0x22403500 {ExBSO,$8}
        send.ugm (8|M0) r56 r6 null:0 a0.2 0x22804500 {ExBSO,$9}
Lscaledt5:
        sync.nop null {A@1}
        sync.nop null {$10.dst}
        mov (8|M0) r72.0<1>:ud r80.0<1;1,0>:ud
        mov (8|M0) r73.0<1>:ud r81.0<1;1,0>:ud
        mov (8|M0) r74.0<1>:ud r82.0<1;1,0>:ud
        mov (8|M0) r75.0<1>:ud r83.0<1;1,0>:ud
        mov (8|M0) r76.0<1>:ud r84.0<1;1,0>:ud
        mov (8|M0) r77.0<1>:ud r85.0<1;1,0>:ud
        mov (8|M0) r78.0<1>:ud r86.0<1;1,0>:ud
        mov (8|M0) r79.0<1>:ud r87.0<1;1,0>:ud
(W)     cmp (1|M0) (lt)f1.0 null<1>:ud r3.4<0;1,0>:ud 31:ud
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r3.5<0;1,0>:ud 3:ud
        sync.nop null {A@1}
(W&~f1.0) jmpi Lloadedt5
(W)     add (8|M0) r7.0<1>:ud r7.0<1;1,0>:ud 256:ud
        sync.nop null {A@1}
(W)     mov (1|M0) r3.6<1>:ud 0:ud
        sync.nop null {A@1}
(W&f0.0) mov (1|M0) r3.6<1>:ud 384:ud
        sync.nop null {A@1}
(W)     add (8|M0) r7.0<1>:ud r7.0<1;1,0>:ud r3.6<0;1,0>:ud
        sync.nop null {A@1}
        send.ugm (8|M0) r80 r7 null:0 a0.2 0x22804500 {ExBSO,$10}
Lloadedt5:
        mov (8|M0) r22.0<4>:ub r16.0<4;1,0>:ub {A@1}
        mov (8|M0) r23.0<4>:ub r18.0<4;1,0>:ub
        sync.nop null {A@1}
        mov (8|M0) r22.0<1>:f r22.0<4;1,0>:ub
        mov (8|M0) r23.0<1>:f r23.0<4;1,0>:ub
        sync.nop null {A@1}
        mul (8|M0) r22.0<1>:f r20.0<1;1,0>:f r22.0<1;1,0>:f
        mul (8|M0) r23.0<1>:f r21.0<1;1,0>:f r23.0<1;1,0>:f
        ror (8|M0) r24.0<1>:ud r48.0<1;1,0>:ud 28:ud
        ror (8|M0) r25.0<1>:ud r49.0<1;1,0>:ud 28:ud
        ror (8|M0) r26.0<1>:ud r50.0<1;1,0>:ud 28:ud
        ror (8|M0) r27.0<1>:ud r51.0<1;1,0>:ud 28:ud
        and (8|M0) r24.0<1>:ud r24.0<1;1,0>:ud 0x10101010:ud {I@4}
        and (8|M0) r25.0<1>:ud r25.0<1;1,0>:ud 0x10101010:ud {I@4}
        and (8|M0) r26.0<1>:ud r26.0<1;1,0>:ud 0x10101010:ud {I@4}
        and (8|M0) r27.0<1>:ud r27.0<1;1,0>:ud 0x10101010:ud {I@4}
        bfn.0xF8 (8|M0) r24.0<1>:ud r72.0<1;0>:ud r28.0<0;0>:ud r24.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r25.0<1>:ud r73.0<1;0>:ud r28.0<0;0>:ud r25.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r26.0<1>:ud r74.0<1;0>:ud r28.0<0;0>:ud r26.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r27.0<1>:ud r75.0<1;0>:ud r28.0<0;0>:ud r27.0<1>:ud {I@4}
        sync.nop null {A@1}
        mov (8|M0) r35.0<4>:ub r24.3<4;1,0>:ub
        mov (8|M0) r39.0<4>:ub r25.3<4;1,0>:ub
        mov (8|M0) r43.0<4>:ub r26.3<4;1,0>:ub
        mov (8|M0) r47.0<4>:ub r27.3<4;1,0>:ub
        mov (8|M0) r34.0<4>:ub r24.2<4;1,0>:ub
        mov (8|M0) r38.0<4>:ub r25.2<4;1,0>:ub
        mov (8|M0) r42.0<4>:ub r26.2<4;1,0>:ub
        mov (8|M0) r46.0<4>:ub r27.2<4;1,0>:ub
        mov (8|M0) r33.0<4>:ub r24.1<4;1,0>:ub
        mov (8|M0) r37.0<4>:ub r25.1<4;1,0>:ub
        mov (8|M0) r41.0<4>:ub r26.1<4;1,0>:ub
        mov (8|M0) r45.0<4>:ub r27.1<4;1,0>:ub
        sync.nop null {A@1}
        mov (8|M0) r35.0<1>:f r35.0<4;1,0>:ub
        mov (8|M0) r39.0<1>:f r39.0<4;1,0>:ub
        mov (8|M0) r43.0<1>:f r43.0<4;1,0>:ub
        mov (8|M0) r47.0<1>:f r47.0<4;1,0>:ub
        mov (8|M0) r34.0<1>:f r34.0<4;1,0>:ub
        mov (8|M0) r38.0<1>:f r38.0<4;1,0>:ub
        mov (8|M0) r42.0<1>:f r42.0<4;1,0>:ub
        mov (8|M0) r46.0<1>:f r46.0<4;1,0>:ub
        mov (8|M0) r33.0<1>:f r33.0<4;1,0>:ub
        mov (8|M0) r37.0<1>:f r37.0<4;1,0>:ub
        mov (8|M0) r41.0<1>:f r41.0<4;1,0>:ub
        mov (8|M0) r45.0<1>:f r45.0<4;1,0>:ub
        mov (8|M0) r32.0<1>:f r24.0<4;1,0>:ub
        mov (8|M0) r36.0<1>:f r25.0<4;1,0>:ub
        mov (8|M0) r40.0<1>:f r26.0<4;1,0>:ub
        mov (8|M0) r44.0<1>:f r27.0<4;1,0>:ub
        mad (8|M0) r35.0<1>:f r23.0<1;0>:f r35.0<1;0>:f r22.0<1>:f {A@1}
        mad (8|M0) r39.0<1>:f r23.0<1;0>:f r39.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r43.0<1>:f r23.0<1;0>:f r43.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r47.0<1>:f r23.0<1;0>:f r47.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r34.0<1>:f r23.0<1;0>:f r34.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r38.0<1>:f r23.0<1;0>:f r38.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r42.0<1>:f r23.0<1;0>:f r42.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r46.0<1>:f r23.0<1;0>:f r46.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r33.0<1>:f r23.0<1;0>:f r33.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r37.0<1>:f r23.0<1;0>:f r37.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r41.0<1>:f r23.0<1;0>:f r41.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r45.0<1>:f r23.0<1;0>:f r45.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r32.0<1>:f r23.0<1;0>:f r32.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r36.0<1>:f r23.0<1;0>:f r36.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r40.0<1>:f r23.0<1;0>:f r40.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r44.0<1>:f r23.0<1;0>:f r44.0<1;0>:f r22.0<1>:f {F@7}
        sync.nop null {A@1}
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r128.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r128.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r129.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r129.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r136.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r136.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r137.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r137.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r128.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r128.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r129.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r129.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r136.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r136.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r137.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r137.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r128.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r128.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r129.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r129.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r136.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r136.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r137.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r137.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r128.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r128.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r129.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r129.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r136.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r136.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r137.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r137.4<0>:f
        add (8|M0) r96.0<1>:f r96.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r97.0<1>:f r97.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r98.0<1>:f r98.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r99.0<1>:f r99.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r104.0<1>:f r104.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r105.0<1>:f r105.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r106.0<1>:f r106.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r107.0<1>:f r107.0<1;1,0>:f acc7.0<1;1,0>:f
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r144.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r144.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r145.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r145.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r152.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r152.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r153.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r153.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r144.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r144.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r145.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r145.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r152.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r152.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r153.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r153.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r144.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r144.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r145.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r145.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r152.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r152.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r153.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r153.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r144.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r144.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r145.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r145.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r152.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r152.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r153.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r153.4<0>:f
        add (8|M0) r112.0<1>:f r112.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r113.0<1>:f r113.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r114.0<1>:f r114.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r115.0<1>:f r115.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r120.0<1>:f r120.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r121.0<1>:f r121.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r122.0<1>:f r122.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r123.0<1>:f r123.0<1;1,0>:f acc7.0<1;1,0>:f
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r160.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r160.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r161.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r161.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r160.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r160.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r161.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r161.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r160.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r160.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r161.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r161.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r160.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r160.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r161.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r161.4<0>:f
        add (8|M0) r192.0<1>:f r192.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r193.0<1>:f r193.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r194.0<1>:f r194.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r195.0<1>:f r195.0<1;1,0>:f acc3.0<1;1,0>:f
        ror (8|M0) r24.0<1>:ud r52.0<1;1,0>:ud 28:ud
        ror (8|M0) r25.0<1>:ud r53.0<1;1,0>:ud 28:ud
        ror (8|M0) r26.0<1>:ud r54.0<1;1,0>:ud 28:ud
        ror (8|M0) r27.0<1>:ud r55.0<1;1,0>:ud 28:ud
        and (8|M0) r24.0<1>:ud r24.0<1;1,0>:ud 0x10101010:ud {I@4}
        and (8|M0) r25.0<1>:ud r25.0<1;1,0>:ud 0x10101010:ud {I@4}
        and (8|M0) r26.0<1>:ud r26.0<1;1,0>:ud 0x10101010:ud {I@4}
        and (8|M0) r27.0<1>:ud r27.0<1;1,0>:ud 0x10101010:ud {I@4}
        bfn.0xF8 (8|M0) r24.0<1>:ud r76.0<1;0>:ud r28.0<0;0>:ud r24.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r25.0<1>:ud r77.0<1;0>:ud r28.0<0;0>:ud r25.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r26.0<1>:ud r78.0<1;0>:ud r28.0<0;0>:ud r26.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r27.0<1>:ud r79.0<1;0>:ud r28.0<0;0>:ud r27.0<1>:ud {I@4}
        sync.nop null {A@1}
        mov (8|M0) r35.0<4>:ub r24.3<4;1,0>:ub
        mov (8|M0) r39.0<4>:ub r25.3<4;1,0>:ub
        mov (8|M0) r43.0<4>:ub r26.3<4;1,0>:ub
        mov (8|M0) r47.0<4>:ub r27.3<4;1,0>:ub
        mov (8|M0) r34.0<4>:ub r24.2<4;1,0>:ub
        mov (8|M0) r38.0<4>:ub r25.2<4;1,0>:ub
        mov (8|M0) r42.0<4>:ub r26.2<4;1,0>:ub
        mov (8|M0) r46.0<4>:ub r27.2<4;1,0>:ub
        mov (8|M0) r33.0<4>:ub r24.1<4;1,0>:ub
        mov (8|M0) r37.0<4>:ub r25.1<4;1,0>:ub
        mov (8|M0) r41.0<4>:ub r26.1<4;1,0>:ub
        mov (8|M0) r45.0<4>:ub r27.1<4;1,0>:ub
        sync.nop null {A@1}
        mov (8|M0) r35.0<1>:f r35.0<4;1,0>:ub
        mov (8|M0) r39.0<1>:f r39.0<4;1,0>:ub
        mov (8|M0) r43.0<1>:f r43.0<4;1,0>:ub
        mov (8|M0) r47.0<1>:f r47.0<4;1,0>:ub
        mov (8|M0) r34.0<1>:f r34.0<4;1,0>:ub
        mov (8|M0) r38.0<1>:f r38.0<4;1,0>:ub
        mov (8|M0) r42.0<1>:f r42.0<4;1,0>:ub
        mov (8|M0) r46.0<1>:f r46.0<4;1,0>:ub
        mov (8|M0) r33.0<1>:f r33.0<4;1,0>:ub
        mov (8|M0) r37.0<1>:f r37.0<4;1,0>:ub
        mov (8|M0) r41.0<1>:f r41.0<4;1,0>:ub
        mov (8|M0) r45.0<1>:f r45.0<4;1,0>:ub
        mov (8|M0) r32.0<1>:f r24.0<4;1,0>:ub
        mov (8|M0) r36.0<1>:f r25.0<4;1,0>:ub
        mov (8|M0) r40.0<1>:f r26.0<4;1,0>:ub
        mov (8|M0) r44.0<1>:f r27.0<4;1,0>:ub
        mad (8|M0) r35.0<1>:f r23.0<1;0>:f r35.0<1;0>:f r22.0<1>:f {A@1}
        mad (8|M0) r39.0<1>:f r23.0<1;0>:f r39.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r43.0<1>:f r23.0<1;0>:f r43.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r47.0<1>:f r23.0<1;0>:f r47.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r34.0<1>:f r23.0<1;0>:f r34.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r38.0<1>:f r23.0<1;0>:f r38.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r42.0<1>:f r23.0<1;0>:f r42.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r46.0<1>:f r23.0<1;0>:f r46.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r33.0<1>:f r23.0<1;0>:f r33.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r37.0<1>:f r23.0<1;0>:f r37.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r41.0<1>:f r23.0<1;0>:f r41.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r45.0<1>:f r23.0<1;0>:f r45.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r32.0<1>:f r23.0<1;0>:f r32.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r36.0<1>:f r23.0<1;0>:f r36.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r40.0<1>:f r23.0<1;0>:f r40.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r44.0<1>:f r23.0<1;0>:f r44.0<1;0>:f r22.0<1>:f {F@7}
        sync.nop null {A@1}
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r130.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r130.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r131.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r131.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r138.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r138.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r139.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r139.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r130.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r130.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r131.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r131.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r138.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r138.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r139.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r139.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r130.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r130.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r131.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r131.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r138.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r138.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r139.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r139.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r130.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r130.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r131.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r131.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r138.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r138.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r139.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r139.4<0>:f
        add (8|M0) r100.0<1>:f r100.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r101.0<1>:f r101.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r102.0<1>:f r102.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r103.0<1>:f r103.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r108.0<1>:f r108.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r109.0<1>:f r109.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r110.0<1>:f r110.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r111.0<1>:f r111.0<1;1,0>:f acc7.0<1;1,0>:f
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r146.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r146.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r147.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r147.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r154.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r154.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r155.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r155.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r146.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r146.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r147.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r147.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r154.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r154.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r155.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r155.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r146.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r146.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r147.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r147.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r154.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r154.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r155.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r155.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r146.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r146.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r147.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r147.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r154.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r154.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r155.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r155.4<0>:f
        add (8|M0) r116.0<1>:f r116.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r117.0<1>:f r117.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r118.0<1>:f r118.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r119.0<1>:f r119.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r124.0<1>:f r124.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r125.0<1>:f r125.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r126.0<1>:f r126.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r127.0<1>:f r127.0<1;1,0>:f acc7.0<1;1,0>:f
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r162.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r162.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r163.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r163.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r162.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r162.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r163.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r163.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r162.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r162.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r163.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r163.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r162.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r162.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r163.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r163.4<0>:f
        add (8|M0) r196.0<1>:f r196.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r197.0<1>:f r197.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r198.0<1>:f r198.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r199.0<1>:f r199.0<1;1,0>:f acc3.0<1;1,0>:f
        sync.allwr ($0,$1,$2,$3,$4)
        sync.nop null {A@1}
(W&~f1.0) jmpi Lhalf0t5
(W)     add (1|M0) r8.0<1>:ud r8.0<0;1,0>:ud 128:ud {$0.src}
(W)     add (1|M0) r9.0<1>:ud r9.0<0;1,0>:ud 128:ud {$1.src}
(W)     add (1|M0) r10.0<1>:ud r10.0<0;1,0>:ud 128:ud {$2.src}
(W)     add (1|M0) r11.0<1>:ud r11.0<0;1,0>:ud 128:ud {$3.src}
(W)     add (1|M0) r12.0<1>:ud r12.0<0;1,0>:ud 128:ud {$4.src}
        sync.nop null {A@1}
(W)     send.ugm (1|M0) r128 r8 null:0 a0.0 0x2240E500 {ExBSO,$0}
(W)     send.ugm (1|M0) r136 r9 null:0 a0.0 0x2240E500 {ExBSO,$1}
(W)     send.ugm (1|M0) r144 r10 null:0 a0.0 0x2240E500 {ExBSO,$2}
(W)     send.ugm (1|M0) r152 r11 null:0 a0.0 0x2240E500 {ExBSO,$3}
(W)     send.ugm (1|M0) r160 r12 null:0 a0.0 0x2240E500 {ExBSO,$4}
Lhalf0t5:
        mov (8|M0) r22.0<4>:ub r16.1<4;1,0>:ub {A@1}
        mov (8|M0) r23.0<4>:ub r18.1<4;1,0>:ub
        sync.nop null {A@1}
        mov (8|M0) r22.0<1>:f r22.0<4;1,0>:ub
        mov (8|M0) r23.0<1>:f r23.0<4;1,0>:ub
        sync.nop null {A@1}
        mul (8|M0) r22.0<1>:f r20.0<1;1,0>:f r22.0<1;1,0>:f
        mul (8|M0) r23.0<1>:f r21.0<1;1,0>:f r23.0<1;1,0>:f
        ror (8|M0) r24.0<1>:ud r48.0<1;1,0>:ud 29:ud
        ror (8|M0) r25.0<1>:ud r49.0<1;1,0>:ud 29:ud
        ror (8|M0) r26.0<1>:ud r50.0<1;1,0>:ud 29:ud
        ror (8|M0) r27.0<1>:ud r51.0<1;1,0>:ud 29:ud
        shr (8|M0) r72.0<1>:ud r72.0<1;1,0>:ud 4:w
        shr (8|M0) r73.0<1>:ud r73.0<1;1,0>:ud 4:w
        shr (8|M0) r74.0<1>:ud r74.0<1;1,0>:ud 4:w
        shr (8|M0) r75.0<1>:ud r75.0<1;1,0>:ud 4:w
        and (8|M0) r24.0<1>:ud r24.0<1;1,0>:ud 0x10101010:ud {I@7}
        and (8|M0) r25.0<1>:ud r25.0<1;1,0>:ud 0x10101010:ud {I@7}
        and (8|M0) r26.0<1>:ud r26.0<1;1,0>:ud 0x10101010:ud {I@7}
        and (8|M0) r27.0<1>:ud r27.0<1;1,0>:ud 0x10101010:ud {I@7}
        bfn.0xF8 (8|M0) r24.0<1>:ud r72.0<1;0>:ud r28.0<0;0>:ud r24.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r25.0<1>:ud r73.0<1;0>:ud r28.0<0;0>:ud r25.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r26.0<1>:ud r74.0<1;0>:ud r28.0<0;0>:ud r26.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r27.0<1>:ud r75.0<1;0>:ud r28.0<0;0>:ud r27.0<1>:ud {I@4}
        sync.nop null {A@1}
        mov (8|M0) r35.0<4>:ub r24.3<4;1,0>:ub
        mov (8|M0) r39.0<4>:ub r25.3<4;1,0>:ub
        mov (8|M0) r43.0<4>:ub r26.3<4;1,0>:ub
        mov (8|M0) r47.0<4>:ub r27.3<4;1,0>:ub
        mov (8|M0) r34.0<4>:ub r24.2<4;1,0>:ub
        mov (8|M0) r38.0<4>:ub r25.2<4;1,0>:ub
        mov (8|M0) r42.0<4>:ub r26.2<4;1,0>:ub
        mov (8|M0) r46.0<4>:ub r27.2<4;1,0>:ub
        mov (8|M0) r33.0<4>:ub r24.1<4;1,0>:ub
        mov (8|M0) r37.0<4>:ub r25.1<4;1,0>:ub
        mov (8|M0) r41.0<4>:ub r26.1<4;1,0>:ub
        mov (8|M0) r45.0<4>:ub r27.1<4;1,0>:ub
        sync.nop null {A@1}
        mov (8|M0) r35.0<1>:f r35.0<4;1,0>:ub
        mov (8|M0) r39.0<1>:f r39.0<4;1,0>:ub
        mov (8|M0) r43.0<1>:f r43.0<4;1,0>:ub
        mov (8|M0) r47.0<1>:f r47.0<4;1,0>:ub
        mov (8|M0) r34.0<1>:f r34.0<4;1,0>:ub
        mov (8|M0) r38.0<1>:f r38.0<4;1,0>:ub
        mov (8|M0) r42.0<1>:f r42.0<4;1,0>:ub
        mov (8|M0) r46.0<1>:f r46.0<4;1,0>:ub
        mov (8|M0) r33.0<1>:f r33.0<4;1,0>:ub
        mov (8|M0) r37.0<1>:f r37.0<4;1,0>:ub
        mov (8|M0) r41.0<1>:f r41.0<4;1,0>:ub
        mov (8|M0) r45.0<1>:f r45.0<4;1,0>:ub
        mov (8|M0) r32.0<1>:f r24.0<4;1,0>:ub
        mov (8|M0) r36.0<1>:f r25.0<4;1,0>:ub
        mov (8|M0) r40.0<1>:f r26.0<4;1,0>:ub
        mov (8|M0) r44.0<1>:f r27.0<4;1,0>:ub
        mad (8|M0) r35.0<1>:f r23.0<1;0>:f r35.0<1;0>:f r22.0<1>:f {A@1}
        mad (8|M0) r39.0<1>:f r23.0<1;0>:f r39.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r43.0<1>:f r23.0<1;0>:f r43.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r47.0<1>:f r23.0<1;0>:f r47.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r34.0<1>:f r23.0<1;0>:f r34.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r38.0<1>:f r23.0<1;0>:f r38.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r42.0<1>:f r23.0<1;0>:f r42.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r46.0<1>:f r23.0<1;0>:f r46.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r33.0<1>:f r23.0<1;0>:f r33.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r37.0<1>:f r23.0<1;0>:f r37.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r41.0<1>:f r23.0<1;0>:f r41.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r45.0<1>:f r23.0<1;0>:f r45.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r32.0<1>:f r23.0<1;0>:f r32.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r36.0<1>:f r23.0<1;0>:f r36.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r40.0<1>:f r23.0<1;0>:f r40.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r44.0<1>:f r23.0<1;0>:f r44.0<1;0>:f r22.0<1>:f {F@7}
        sync.nop null {A@1}
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r132.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r132.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r133.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r133.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r140.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r140.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r141.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r141.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r132.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r132.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r133.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r133.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r140.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r140.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r141.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r141.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r132.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r132.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r133.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r133.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r140.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r140.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r141.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r141.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r132.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r132.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r133.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r133.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r140.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r140.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r141.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r141.4<0>:f
        add (8|M0) r96.0<1>:f r96.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r97.0<1>:f r97.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r98.0<1>:f r98.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r99.0<1>:f r99.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r104.0<1>:f r104.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r105.0<1>:f r105.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r106.0<1>:f r106.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r107.0<1>:f r107.0<1;1,0>:f acc7.0<1;1,0>:f
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r148.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r148.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r149.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r149.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r156.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r156.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r157.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r157.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r148.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r148.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r149.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r149.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r156.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r156.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r157.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r157.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r148.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r148.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r149.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r149.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r156.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r156.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r157.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r157.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r148.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r148.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r149.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r149.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r156.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r156.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r157.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r157.4<0>:f
        add (8|M0) r112.0<1>:f r112.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r113.0<1>:f r113.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r114.0<1>:f r114.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r115.0<1>:f r115.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r120.0<1>:f r120.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r121.0<1>:f r121.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r122.0<1>:f r122.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r123.0<1>:f r123.0<1;1,0>:f acc7.0<1;1,0>:f
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r164.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r164.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r165.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r165.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r164.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r164.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r165.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r165.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r164.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r164.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r165.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r165.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r164.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r164.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r165.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r165.4<0>:f
        add (8|M0) r192.0<1>:f r192.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r193.0<1>:f r193.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r194.0<1>:f r194.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r195.0<1>:f r195.0<1;1,0>:f acc3.0<1;1,0>:f
        ror (8|M0) r24.0<1>:ud r52.0<1;1,0>:ud 29:ud
        ror (8|M0) r25.0<1>:ud r53.0<1;1,0>:ud 29:ud
        ror (8|M0) r26.0<1>:ud r54.0<1;1,0>:ud 29:ud
        ror (8|M0) r27.0<1>:ud r55.0<1;1,0>:ud 29:ud
        shr (8|M0) r76.0<1>:ud r76.0<1;1,0>:ud 4:w
        shr (8|M0) r77.0<1>:ud r77.0<1;1,0>:ud 4:w
        shr (8|M0) r78.0<1>:ud r78.0<1;1,0>:ud 4:w
        shr (8|M0) r79.0<1>:ud r79.0<1;1,0>:ud 4:w
        and (8|M0) r24.0<1>:ud r24.0<1;1,0>:ud 0x10101010:ud {I@7}
        and (8|M0) r25.0<1>:ud r25.0<1;1,0>:ud 0x10101010:ud {I@7}
        and (8|M0) r26.0<1>:ud r26.0<1;1,0>:ud 0x10101010:ud {I@7}
        and (8|M0) r27.0<1>:ud r27.0<1;1,0>:ud 0x10101010:ud {I@7}
        bfn.0xF8 (8|M0) r24.0<1>:ud r76.0<1;0>:ud r28.0<0;0>:ud r24.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r25.0<1>:ud r77.0<1;0>:ud r28.0<0;0>:ud r25.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r26.0<1>:ud r78.0<1;0>:ud r28.0<0;0>:ud r26.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r27.0<1>:ud r79.0<1;0>:ud r28.0<0;0>:ud r27.0<1>:ud {I@4}
        sync.nop null {A@1}
        mov (8|M0) r35.0<4>:ub r24.3<4;1,0>:ub
        mov (8|M0) r39.0<4>:ub r25.3<4;1,0>:ub
        mov (8|M0) r43.0<4>:ub r26.3<4;1,0>:ub
        mov (8|M0) r47.0<4>:ub r27.3<4;1,0>:ub
        mov (8|M0) r34.0<4>:ub r24.2<4;1,0>:ub
        mov (8|M0) r38.0<4>:ub r25.2<4;1,0>:ub
        mov (8|M0) r42.0<4>:ub r26.2<4;1,0>:ub
        mov (8|M0) r46.0<4>:ub r27.2<4;1,0>:ub
        mov (8|M0) r33.0<4>:ub r24.1<4;1,0>:ub
        mov (8|M0) r37.0<4>:ub r25.1<4;1,0>:ub
        mov (8|M0) r41.0<4>:ub r26.1<4;1,0>:ub
        mov (8|M0) r45.0<4>:ub r27.1<4;1,0>:ub
        sync.nop null {A@1}
        mov (8|M0) r35.0<1>:f r35.0<4;1,0>:ub
        mov (8|M0) r39.0<1>:f r39.0<4;1,0>:ub
        mov (8|M0) r43.0<1>:f r43.0<4;1,0>:ub
        mov (8|M0) r47.0<1>:f r47.0<4;1,0>:ub
        mov (8|M0) r34.0<1>:f r34.0<4;1,0>:ub
        mov (8|M0) r38.0<1>:f r38.0<4;1,0>:ub
        mov (8|M0) r42.0<1>:f r42.0<4;1,0>:ub
        mov (8|M0) r46.0<1>:f r46.0<4;1,0>:ub
        mov (8|M0) r33.0<1>:f r33.0<4;1,0>:ub
        mov (8|M0) r37.0<1>:f r37.0<4;1,0>:ub
        mov (8|M0) r41.0<1>:f r41.0<4;1,0>:ub
        mov (8|M0) r45.0<1>:f r45.0<4;1,0>:ub
        mov (8|M0) r32.0<1>:f r24.0<4;1,0>:ub
        mov (8|M0) r36.0<1>:f r25.0<4;1,0>:ub
        mov (8|M0) r40.0<1>:f r26.0<4;1,0>:ub
        mov (8|M0) r44.0<1>:f r27.0<4;1,0>:ub
        mad (8|M0) r35.0<1>:f r23.0<1;0>:f r35.0<1;0>:f r22.0<1>:f {A@1}
        mad (8|M0) r39.0<1>:f r23.0<1;0>:f r39.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r43.0<1>:f r23.0<1;0>:f r43.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r47.0<1>:f r23.0<1;0>:f r47.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r34.0<1>:f r23.0<1;0>:f r34.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r38.0<1>:f r23.0<1;0>:f r38.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r42.0<1>:f r23.0<1;0>:f r42.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r46.0<1>:f r23.0<1;0>:f r46.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r33.0<1>:f r23.0<1;0>:f r33.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r37.0<1>:f r23.0<1;0>:f r37.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r41.0<1>:f r23.0<1;0>:f r41.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r45.0<1>:f r23.0<1;0>:f r45.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r32.0<1>:f r23.0<1;0>:f r32.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r36.0<1>:f r23.0<1;0>:f r36.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r40.0<1>:f r23.0<1;0>:f r40.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r44.0<1>:f r23.0<1;0>:f r44.0<1;0>:f r22.0<1>:f {F@7}
        sync.nop null {A@1}
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r134.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r134.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r135.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r135.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r142.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r142.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r143.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r143.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r134.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r134.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r135.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r135.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r142.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r142.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r143.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r143.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r134.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r134.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r135.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r135.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r142.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r142.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r143.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r143.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r134.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r134.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r135.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r135.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r142.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r142.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r143.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r143.4<0>:f
        add (8|M0) r100.0<1>:f r100.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r101.0<1>:f r101.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r102.0<1>:f r102.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r103.0<1>:f r103.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r108.0<1>:f r108.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r109.0<1>:f r109.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r110.0<1>:f r110.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r111.0<1>:f r111.0<1;1,0>:f acc7.0<1;1,0>:f
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r150.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r150.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r151.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r151.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r158.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r158.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r159.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r159.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r150.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r150.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r151.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r151.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r158.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r158.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r159.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r159.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r150.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r150.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r151.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r151.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r158.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r158.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r159.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r159.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r150.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r150.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r151.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r151.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r158.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r158.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r159.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r159.4<0>:f
        add (8|M0) r116.0<1>:f r116.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r117.0<1>:f r117.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r118.0<1>:f r118.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r119.0<1>:f r119.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r124.0<1>:f r124.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r125.0<1>:f r125.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r126.0<1>:f r126.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r127.0<1>:f r127.0<1;1,0>:f acc7.0<1;1,0>:f
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r166.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r166.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r167.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r167.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r166.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r166.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r167.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r167.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r166.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r166.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r167.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r167.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r166.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r166.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r167.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r167.4<0>:f
        add (8|M0) r196.0<1>:f r196.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r197.0<1>:f r197.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r198.0<1>:f r198.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r199.0<1>:f r199.0<1;1,0>:f acc3.0<1;1,0>:f
        sync.allwr ($0,$1,$2,$3,$4)
        sync.nop null {A@1}
(W&~f1.0) jmpi Lhalf1t5
(W)     add (1|M0) r8.0<1>:ud r8.0<0;1,0>:ud 128:ud {$0.src}
(W)     add (1|M0) r9.0<1>:ud r9.0<0;1,0>:ud 128:ud {$1.src}
(W)     add (1|M0) r10.0<1>:ud r10.0<0;1,0>:ud 128:ud {$2.src}
(W)     add (1|M0) r11.0<1>:ud r11.0<0;1,0>:ud 128:ud {$3.src}
(W)     add (1|M0) r12.0<1>:ud r12.0<0;1,0>:ud 128:ud {$4.src}
        sync.nop null {A@1}
(W)     send.ugm (1|M0) r132 r8 null:0 a0.0 0x2240E500 {ExBSO,$0}
(W)     send.ugm (1|M0) r140 r9 null:0 a0.0 0x2240E500 {ExBSO,$1}
(W)     send.ugm (1|M0) r148 r10 null:0 a0.0 0x2240E500 {ExBSO,$2}
(W)     send.ugm (1|M0) r156 r11 null:0 a0.0 0x2240E500 {ExBSO,$3}
(W)     send.ugm (1|M0) r164 r12 null:0 a0.0 0x2240E500 {ExBSO,$4}
Lhalf1t5:
        ror (8|M0) r48.0<1>:ud r48.0<1;1,0>:ud 2:ud {A@1}
        ror (8|M0) r49.0<1>:ud r49.0<1;1,0>:ud 2:ud
        ror (8|M0) r50.0<1>:ud r50.0<1;1,0>:ud 2:ud
        ror (8|M0) r51.0<1>:ud r51.0<1;1,0>:ud 2:ud
        ror (8|M0) r52.0<1>:ud r52.0<1;1,0>:ud 2:ud
        ror (8|M0) r53.0<1>:ud r53.0<1;1,0>:ud 2:ud
        ror (8|M0) r54.0<1>:ud r54.0<1;1,0>:ud 2:ud
        ror (8|M0) r55.0<1>:ud r55.0<1;1,0>:ud 2:ud
        shl (8|M0) r24.0<1>:ud r17.0<1;1,0>:ud 16:w
        shl (8|M0) r25.0<1>:ud r19.0<1;1,0>:ud 16:w
        shr (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud 16:w
        shr (8|M0) r17.0<1>:ud r17.0<1;1,0>:ud 16:w
        shr (8|M0) r18.0<1>:ud r18.0<1;1,0>:ud 16:w
        shr (8|M0) r19.0<1>:ud r19.0<1;1,0>:ud 16:w
        sync.nop null {A@1}
        or (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r24.0<1;1,0>:ud
        or (8|M0) r18.0<1>:ud r18.0<1;1,0>:ud r25.0<1;1,0>:ud
(W)     add (1|M0) r3.4<1>:ud r3.4<0;1,0>:ud 1:ud
        sync.nop null {A@1}
(W&f1.0) jmpi Lpanelt5
        add (8|M0) r32.0<1>:f r96.0<1;1,0>:f r100.0<1;1,0>:f
        add (8|M0) r33.0<1>:f r97.0<1;1,0>:f r101.0<1;1,0>:f
        add (8|M0) r34.0<1>:f r98.0<1;1,0>:f r102.0<1;1,0>:f
        add (8|M0) r35.0<1>:f r99.0<1;1,0>:f r103.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r36.0<1>:f r32.0<1;1,0>:f r34.0<1;1,0>:f
        add (8|M0) r37.0<1>:f r33.0<1;1,0>:f r35.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r40.0<1>:f r36.0<1;1,0>:f r37.0<1;1,0>:f
        add (8|M0) r32.0<1>:f r104.0<1;1,0>:f r108.0<1;1,0>:f
        add (8|M0) r33.0<1>:f r105.0<1;1,0>:f r109.0<1;1,0>:f
        add (8|M0) r34.0<1>:f r106.0<1;1,0>:f r110.0<1;1,0>:f
        add (8|M0) r35.0<1>:f r107.0<1;1,0>:f r111.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r36.0<1>:f r32.0<1;1,0>:f r34.0<1;1,0>:f
        add (8|M0) r37.0<1>:f r33.0<1;1,0>:f r35.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r41.0<1>:f r36.0<1;1,0>:f r37.0<1;1,0>:f
        add (8|M0) r32.0<1>:f r112.0<1;1,0>:f r116.0<1;1,0>:f
        add (8|M0) r33.0<1>:f r113.0<1;1,0>:f r117.0<1;1,0>:f
        add (8|M0) r34.0<1>:f r114.0<1;1,0>:f r118.0<1;1,0>:f
        add (8|M0) r35.0<1>:f r115.0<1;1,0>:f r119.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r36.0<1>:f r32.0<1;1,0>:f r34.0<1;1,0>:f
        add (8|M0) r37.0<1>:f r33.0<1;1,0>:f r35.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r42.0<1>:f r36.0<1;1,0>:f r37.0<1;1,0>:f
        add (8|M0) r32.0<1>:f r120.0<1;1,0>:f r124.0<1;1,0>:f
        add (8|M0) r33.0<1>:f r121.0<1;1,0>:f r125.0<1;1,0>:f
        add (8|M0) r34.0<1>:f r122.0<1;1,0>:f r126.0<1;1,0>:f
        add (8|M0) r35.0<1>:f r123.0<1;1,0>:f r127.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r36.0<1>:f r32.0<1;1,0>:f r34.0<1;1,0>:f
        add (8|M0) r37.0<1>:f r33.0<1;1,0>:f r35.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r43.0<1>:f r36.0<1;1,0>:f r37.0<1;1,0>:f
        add (8|M0) r32.0<1>:f r192.0<1;1,0>:f r196.0<1;1,0>:f
        add (8|M0) r33.0<1>:f r193.0<1;1,0>:f r197.0<1;1,0>:f
        add (8|M0) r34.0<1>:f r194.0<1;1,0>:f r198.0<1;1,0>:f
        add (8|M0) r35.0<1>:f r195.0<1;1,0>:f r199.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r36.0<1>:f r32.0<1;1,0>:f r34.0<1;1,0>:f
        add (8|M0) r37.0<1>:f r33.0<1;1,0>:f r35.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r44.0<1>:f r36.0<1;1,0>:f r37.0<1;1,0>:f
        sync.nop null {A@1}
// Rows below the split go to y, the others to z.
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r3.1<0;1,0>:ud r2.2<0;1,0>:ud
        sync.nop null {A@1}
(W&f0.0) sel (1|M0) r29.0<1>:ud r1.4<0;1,0>:ud r1.6<0;1,0>:ud
(W&f0.0) sel (1|M0) r29.1<1>:ud r1.5<0;1,0>:ud r1.7<0;1,0>:ud
(W)     mov (1|M0) r29.2<1>:ud r2.2<0;1,0>:ud
        sync.nop null {A@1}
(W&f0.0) mov (1|M0) r29.2<1>:ud 0:ud
(W)     add (1|M0) r29.3<1>:ud r2.1<0;1,0>:ud -r2.2<0;1,0>:ud
        sync.nop null {A@1}
(W&f0.0) mov (1|M0) r29.3<1>:ud r2.2<0;1,0>:ud
(W)     add (1|M0) r29.2<1>:ud r3.1<0;1,0>:ud -r29.2<0;1,0>:ud
        sync.nop null {A@1}
(W)     shl (1|M0) r29.2<1>:ud r29.2<0;1,0>:ud 2:w
(W)     shl (1|M0) r29.3<1>:ud r29.3<0;1,0>:ud 2:w
        sync.nop null {A@1}
(W)     addc (1|M0) r8.0<1>:ud r29.0<0;1,0>:ud r29.2<0;1,0>:ud {AccWrEn}
        sync.nop null {A@1}
(W)     mov (1|M0) r30.0<1>:ud acc0.0<0;1,0>:ud
        sync.nop null {A@1}
(W)     add (1|M0) r8.1<1>:ud r30.0<0;1,0>:ud r29.1<0;1,0>:ud
(W)     add (1|M0) r29.2<1>:ud r29.2<0;1,0>:ud r29.3<0;1,0>:ud
        sync.nop null {A@1}
(W)     send.ugm (1|M0) null r8 r40:1 0x0 0x0200C584 {$0}
(W)     addc (1|M0) r9.0<1>:ud r29.0<0;1,0>:ud r29.2<0;1,0>:ud {AccWrEn}
        sync.nop null {A@1}
(W)     mov (1|M0) r30.0<1>:ud acc0.0<0;1,0>:ud
        sync.nop null {A@1}
(W)     add (1|M0) r9.1<1>:ud r30.0<0;1,0>:ud r29.1<0;1,0>:ud
(W)     add (1|M0) r29.2<1>:ud r29.2<0;1,0>:ud r29.3<0;1,0>:ud
        sync.nop null {A@1}
(W)     send.ugm (1|M0) null r9 r41:1 0x0 0x0200C584 {$1}
(W)     addc (1|M0) r10.0<1>:ud r29.0<0;1,0>:ud r29.2<0;1,0>:ud {AccWrEn}
        sync.nop null {A@1}
(W)     mov (1|M0) r30.0<1>:ud acc0.0<0;1,0>:ud
        sync.nop null {A@1}
(W)     add (1|M0) r10.1<1>:ud r30.0<0;1,0>:ud r29.1<0;1,0>:ud
(W)     add (1|M0) r29.2<1>:ud r29.2<0;1,0>:ud r29.3<0;1,0>:ud
        sync.nop null {A@1}
(W)     send.ugm (1|M0) null r10 r42:1 0x0 0x0200C584 {$2}
(W)     addc (1|M0) r11.0<1>:ud r29.0<0;1,0>:ud r29.2<0;1,0>:ud {AccWrEn}
        sync.nop null {A@1}
(W)     mov (1|M0) r30.0<1>:ud acc0.0<0;1,0>:ud
        sync.nop null {A@1}
(W)     add (1|M0) r11.1<1>:ud r30.0<0;1,0>:ud r29.1<0;1,0>:ud
(W)     add (1|M0) r29.2<1>:ud r29.2<0;1,0>:ud r29.3<0;1,0>:ud
        sync.nop null {A@1}
(W)     send.ugm (1|M0) null r11 r43:1 0x0 0x0200C584 {$3}
(W)     addc (1|M0) r12.0<1>:ud r29.0<0;1,0>:ud r29.2<0;1,0>:ud {AccWrEn}
        sync.nop null {A@1}
(W)     mov (1|M0) r30.0<1>:ud acc0.0<0;1,0>:ud
        sync.nop null {A@1}
(W)     add (1|M0) r12.1<1>:ud r30.0<0;1,0>:ud r29.1<0;1,0>:ud
(W)     add (1|M0) r29.2<1>:ud r29.2<0;1,0>:ud r29.3<0;1,0>:ud
        sync.nop null {A@1}
(W)     send.ugm (1|M0) null r12 r44:1 0x0 0x0200C584 {$4}
(W)     jmpi Lend
Ltokens4:
(W)     add (1|M0) r8.0<1>:ud r4.0<0;1,0>:ud 0:ud
(W)     add (1|M0) r9.0<1>:ud r4.0<0;1,0>:ud 8192:ud
(W)     add (1|M0) r10.0<1>:ud r4.0<0;1,0>:ud 16384:ud
(W)     add (1|M0) r11.0<1>:ud r4.0<0;1,0>:ud 24576:ud
(W)     mov (1|M0) r28.0<1>:ud 0x0F0F0F0F:ud
(W)     mov (1|M0) r3.4<1>:ud 0:ud
(W)     mov (1|M0) r3.6<1>:ud r5.0<0;1,0>:ud
(W)     mov (8|M0) r30.0<1>:uw 0x76543210:v
        sync.nop null {A@1}
(W)     shl (8|M0) r5.0<1>:ud r30.0<1;1,0>:uw 4:w
(W)     shl (8|M0) r6.0<1>:ud r30.0<1;1,0>:uw 5:w
        sync.nop null {A@1}
(W)     add (8|M0) r5.0<1>:ud r5.0<1;1,0>:ud r3.6<0;1,0>:ud
(W)     add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud r3.6<0;1,0>:ud
        sync.nop null {A@1}
(W)     add (8|M0) r7.0<1>:ud r6.0<1;1,0>:ud 384:ud
(W)     add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud 128:ud
        sync.nop null {A@1}
        send.ugm (8|M0) r64 r5 null:0 a0.2 0x22403500 {ExBSO,$8}
        send.ugm (8|M0) r56 r6 null:0 a0.2 0x22804500 {ExBSO,$9}
        send.ugm (8|M0) r80 r7 null:0 a0.2 0x22804500 {ExBSO,$10}
(W)     send.ugm (1|M0) r128 r8 null:0 a0.0 0x2240E500 {ExBSO,$0}
(W)     send.ugm (1|M0) r136 r9 null:0 a0.0 0x2240E500 {ExBSO,$1}
(W)     send.ugm (1|M0) r144 r10 null:0 a0.0 0x2240E500 {ExBSO,$2}
(W)     send.ugm (1|M0) r152 r11 null:0 a0.0 0x2240E500 {ExBSO,$3}
(W)     add (1|M0) r8.0<1>:ud r8.0<0;1,0>:ud 128:ud {$0.src}
(W)     add (1|M0) r9.0<1>:ud r9.0<0;1,0>:ud 128:ud {$1.src}
(W)     add (1|M0) r10.0<1>:ud r10.0<0;1,0>:ud 128:ud {$2.src}
(W)     add (1|M0) r11.0<1>:ud r11.0<0;1,0>:ud 128:ud {$3.src}
        sync.nop null {A@1}
        mov (8|M0) r96.0<1>:f 0.0:f
        mov (8|M0) r97.0<1>:f 0.0:f
        mov (8|M0) r98.0<1>:f 0.0:f
        mov (8|M0) r99.0<1>:f 0.0:f
        mov (8|M0) r100.0<1>:f 0.0:f
        mov (8|M0) r101.0<1>:f 0.0:f
        mov (8|M0) r102.0<1>:f 0.0:f
        mov (8|M0) r103.0<1>:f 0.0:f
        mov (8|M0) r104.0<1>:f 0.0:f
        mov (8|M0) r105.0<1>:f 0.0:f
        mov (8|M0) r106.0<1>:f 0.0:f
        mov (8|M0) r107.0<1>:f 0.0:f
        mov (8|M0) r108.0<1>:f 0.0:f
        mov (8|M0) r109.0<1>:f 0.0:f
        mov (8|M0) r110.0<1>:f 0.0:f
        mov (8|M0) r111.0<1>:f 0.0:f
        mov (8|M0) r112.0<1>:f 0.0:f
        mov (8|M0) r113.0<1>:f 0.0:f
        mov (8|M0) r114.0<1>:f 0.0:f
        mov (8|M0) r115.0<1>:f 0.0:f
        mov (8|M0) r116.0<1>:f 0.0:f
        mov (8|M0) r117.0<1>:f 0.0:f
        mov (8|M0) r118.0<1>:f 0.0:f
        mov (8|M0) r119.0<1>:f 0.0:f
        mov (8|M0) r120.0<1>:f 0.0:f
        mov (8|M0) r121.0<1>:f 0.0:f
        mov (8|M0) r122.0<1>:f 0.0:f
        mov (8|M0) r123.0<1>:f 0.0:f
        mov (8|M0) r124.0<1>:f 0.0:f
        mov (8|M0) r125.0<1>:f 0.0:f
        mov (8|M0) r126.0<1>:f 0.0:f
        mov (8|M0) r127.0<1>:f 0.0:f
        sync.allwr ($0,$1,$2,$3)
(W)     send.ugm (1|M0) r132 r8 null:0 a0.0 0x2240E500 {ExBSO,$0}
(W)     send.ugm (1|M0) r140 r9 null:0 a0.0 0x2240E500 {ExBSO,$1}
(W)     send.ugm (1|M0) r148 r10 null:0 a0.0 0x2240E500 {ExBSO,$2}
(W)     send.ugm (1|M0) r156 r11 null:0 a0.0 0x2240E500 {ExBSO,$3}
Lpanelt4:
(W)     and (1|M0) r3.5<1>:ud r3.4<0;1,0>:ud 3:ud
        sync.nop null {A@1}
(W)     cmp (1|M0) (ne)f0.0 null<1>:ud r3.5<0;1,0>:ud 0:ud
        sync.nop null {A@1}
(W&f0.0) jmpi Lscaledt4
        sync.allwr ($8,$9)
        mov (8|M0) r20.0<1>:f r64.0<2;1,0>:hf
        shr (8|M0) r21.0<1>:ud r64.0<1;1,0>:ud 16:uw
        sync.nop null {A@1}
        mov (8|M0) r21.0<1>:f -r21.0<2;1,0>:hf
        and (8|M0) r16.0<1>:ud r65.0<1;1,0>:ud 0x3F3F3F3F:ud
        and (8|M0) r18.0<1>:ud r66.0<1;1,0>:ud 0x3F3F3F3F:ud
        shr (8|M0) r17.0<1>:ud r65.0<1;1,0>:ud 2:w
        shr (8|M0) r19.0<1>:ud r66.0<1;1,0>:ud 2:w
        shr (8|M0) r24.0<1>:ud r67.0<1;1,0>:ud 4:w
        sync.nop null {A@1}
        and (8|M0) r17.0<1>:ud r17.0<1;1,0>:ud 0x30303030:ud
        and (8|M0) r19.0<1>:ud r19.0<1;1,0>:ud 0x30303030:ud
        sync.nop null {A@1}
        bfn.0xF8 (8|M0) r17.0<1>:ud r67.0<1;0>:ud r28.0<0;0>:ud r17.0<1>:ud
        bfn.0xF8 (8|M0) r19.0<1>:ud r24.0<1;0>:ud r28.0<0;0>:ud r19.0<1>:ud
        mov (8|M0) r48.0<1>:ud r56.0<1;1,0>:ud
        mov (8|M0) r49.0<1>:ud r57.0<1;1,0>:ud
        mov (8|M0) r50.0<1>:ud r58.0<1;1,0>:ud
        mov (8|M0) r51.0<1>:ud r59.0<1;1,0>:ud
        mov (8|M0) r52.0<1>:ud r60.0<1;1,0>:ud
        mov (8|M0) r53.0<1>:ud r61.0<1;1,0>:ud
        mov (8|M0) r54.0<1>:ud r62.0<1;1,0>:ud
        mov (8|M0) r55.0<1>:ud r63.0<1;1,0>:ud
(W)     cmp (1|M0) (ge)f0.0 null<1>:ud r3.4<0;1,0>:ud 28:ud
        sync.nop null {A@1}
(W&f0.0) jmpi Lscaledt4
(W)     add (8|M0) r5.0<1>:ud r5.0<1;1,0>:ud 1408:ud {$8.src}
(W)     add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud 1408:ud {$9.src}
        sync.nop null {A@1}
        send.ugm (8|M0) r64 r5 null:0 a0.2 0x22403500 {ExBSO,$8}
        send.ugm (8|M0) r56 r6 null:0 a0.2 0x22804500 {ExBSO,$9}
Lscaledt4:
        sync.nop null {A@1}
        sync.nop null {$10.dst}
        mov (8|M0) r72.0<1>:ud r80.0<1;1,0>:ud
        mov (8|M0) r73.0<1>:ud r81.0<1;1,0>:ud
        mov (8|M0) r74.0<1>:ud r82.0<1;1,0>:ud
        mov (8|M0) r75.0<1>:ud r83.0<1;1,0>:ud
        mov (8|M0) r76.0<1>:ud r84.0<1;1,0>:ud
        mov (8|M0) r77.0<1>:ud r85.0<1;1,0>:ud
        mov (8|M0) r78.0<1>:ud r86.0<1;1,0>:ud
        mov (8|M0) r79.0<1>:ud r87.0<1;1,0>:ud
(W)     cmp (1|M0) (lt)f1.0 null<1>:ud r3.4<0;1,0>:ud 31:ud
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r3.5<0;1,0>:ud 3:ud
        sync.nop null {A@1}
(W&~f1.0) jmpi Lloadedt4
(W)     add (8|M0) r7.0<1>:ud r7.0<1;1,0>:ud 256:ud
        sync.nop null {A@1}
(W)     mov (1|M0) r3.6<1>:ud 0:ud
        sync.nop null {A@1}
(W&f0.0) mov (1|M0) r3.6<1>:ud 384:ud
        sync.nop null {A@1}
(W)     add (8|M0) r7.0<1>:ud r7.0<1;1,0>:ud r3.6<0;1,0>:ud
        sync.nop null {A@1}
        send.ugm (8|M0) r80 r7 null:0 a0.2 0x22804500 {ExBSO,$10}
Lloadedt4:
        mov (8|M0) r22.0<4>:ub r16.0<4;1,0>:ub {A@1}
        mov (8|M0) r23.0<4>:ub r18.0<4;1,0>:ub
        sync.nop null {A@1}
        mov (8|M0) r22.0<1>:f r22.0<4;1,0>:ub
        mov (8|M0) r23.0<1>:f r23.0<4;1,0>:ub
        sync.nop null {A@1}
        mul (8|M0) r22.0<1>:f r20.0<1;1,0>:f r22.0<1;1,0>:f
        mul (8|M0) r23.0<1>:f r21.0<1;1,0>:f r23.0<1;1,0>:f
        ror (8|M0) r24.0<1>:ud r48.0<1;1,0>:ud 28:ud
        ror (8|M0) r25.0<1>:ud r49.0<1;1,0>:ud 28:ud
        ror (8|M0) r26.0<1>:ud r50.0<1;1,0>:ud 28:ud
        ror (8|M0) r27.0<1>:ud r51.0<1;1,0>:ud 28:ud
        and (8|M0) r24.0<1>:ud r24.0<1;1,0>:ud 0x10101010:ud {I@4}
        and (8|M0) r25.0<1>:ud r25.0<1;1,0>:ud 0x10101010:ud {I@4}
        and (8|M0) r26.0<1>:ud r26.0<1;1,0>:ud 0x10101010:ud {I@4}
        and (8|M0) r27.0<1>:ud r27.0<1;1,0>:ud 0x10101010:ud {I@4}
        bfn.0xF8 (8|M0) r24.0<1>:ud r72.0<1;0>:ud r28.0<0;0>:ud r24.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r25.0<1>:ud r73.0<1;0>:ud r28.0<0;0>:ud r25.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r26.0<1>:ud r74.0<1;0>:ud r28.0<0;0>:ud r26.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r27.0<1>:ud r75.0<1;0>:ud r28.0<0;0>:ud r27.0<1>:ud {I@4}
        sync.nop null {A@1}
        mov (8|M0) r35.0<4>:ub r24.3<4;1,0>:ub
        mov (8|M0) r39.0<4>:ub r25.3<4;1,0>:ub
        mov (8|M0) r43.0<4>:ub r26.3<4;1,0>:ub
        mov (8|M0) r47.0<4>:ub r27.3<4;1,0>:ub
        mov (8|M0) r34.0<4>:ub r24.2<4;1,0>:ub
        mov (8|M0) r38.0<4>:ub r25.2<4;1,0>:ub
        mov (8|M0) r42.0<4>:ub r26.2<4;1,0>:ub
        mov (8|M0) r46.0<4>:ub r27.2<4;1,0>:ub
        mov (8|M0) r33.0<4>:ub r24.1<4;1,0>:ub
        mov (8|M0) r37.0<4>:ub r25.1<4;1,0>:ub
        mov (8|M0) r41.0<4>:ub r26.1<4;1,0>:ub
        mov (8|M0) r45.0<4>:ub r27.1<4;1,0>:ub
        sync.nop null {A@1}
        mov (8|M0) r35.0<1>:f r35.0<4;1,0>:ub
        mov (8|M0) r39.0<1>:f r39.0<4;1,0>:ub
        mov (8|M0) r43.0<1>:f r43.0<4;1,0>:ub
        mov (8|M0) r47.0<1>:f r47.0<4;1,0>:ub
        mov (8|M0) r34.0<1>:f r34.0<4;1,0>:ub
        mov (8|M0) r38.0<1>:f r38.0<4;1,0>:ub
        mov (8|M0) r42.0<1>:f r42.0<4;1,0>:ub
        mov (8|M0) r46.0<1>:f r46.0<4;1,0>:ub
        mov (8|M0) r33.0<1>:f r33.0<4;1,0>:ub
        mov (8|M0) r37.0<1>:f r37.0<4;1,0>:ub
        mov (8|M0) r41.0<1>:f r41.0<4;1,0>:ub
        mov (8|M0) r45.0<1>:f r45.0<4;1,0>:ub
        mov (8|M0) r32.0<1>:f r24.0<4;1,0>:ub
        mov (8|M0) r36.0<1>:f r25.0<4;1,0>:ub
        mov (8|M0) r40.0<1>:f r26.0<4;1,0>:ub
        mov (8|M0) r44.0<1>:f r27.0<4;1,0>:ub
        mad (8|M0) r35.0<1>:f r23.0<1;0>:f r35.0<1;0>:f r22.0<1>:f {A@1}
        mad (8|M0) r39.0<1>:f r23.0<1;0>:f r39.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r43.0<1>:f r23.0<1;0>:f r43.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r47.0<1>:f r23.0<1;0>:f r47.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r34.0<1>:f r23.0<1;0>:f r34.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r38.0<1>:f r23.0<1;0>:f r38.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r42.0<1>:f r23.0<1;0>:f r42.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r46.0<1>:f r23.0<1;0>:f r46.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r33.0<1>:f r23.0<1;0>:f r33.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r37.0<1>:f r23.0<1;0>:f r37.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r41.0<1>:f r23.0<1;0>:f r41.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r45.0<1>:f r23.0<1;0>:f r45.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r32.0<1>:f r23.0<1;0>:f r32.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r36.0<1>:f r23.0<1;0>:f r36.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r40.0<1>:f r23.0<1;0>:f r40.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r44.0<1>:f r23.0<1;0>:f r44.0<1;0>:f r22.0<1>:f {F@7}
        sync.nop null {A@1}
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r128.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r128.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r129.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r129.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r136.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r136.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r137.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r137.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r128.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r128.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r129.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r129.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r136.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r136.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r137.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r137.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r128.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r128.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r129.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r129.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r136.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r136.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r137.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r137.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r128.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r128.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r129.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r129.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r136.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r136.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r137.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r137.4<0>:f
        add (8|M0) r96.0<1>:f r96.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r97.0<1>:f r97.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r98.0<1>:f r98.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r99.0<1>:f r99.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r104.0<1>:f r104.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r105.0<1>:f r105.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r106.0<1>:f r106.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r107.0<1>:f r107.0<1;1,0>:f acc7.0<1;1,0>:f
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r144.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r144.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r145.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r145.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r152.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r152.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r153.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r153.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r144.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r144.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r145.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r145.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r152.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r152.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r153.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r153.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r144.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r144.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r145.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r145.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r152.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r152.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r153.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r153.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r144.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r144.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r145.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r145.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r152.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r152.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r153.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r153.4<0>:f
        add (8|M0) r112.0<1>:f r112.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r113.0<1>:f r113.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r114.0<1>:f r114.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r115.0<1>:f r115.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r120.0<1>:f r120.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r121.0<1>:f r121.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r122.0<1>:f r122.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r123.0<1>:f r123.0<1;1,0>:f acc7.0<1;1,0>:f
        ror (8|M0) r24.0<1>:ud r52.0<1;1,0>:ud 28:ud
        ror (8|M0) r25.0<1>:ud r53.0<1;1,0>:ud 28:ud
        ror (8|M0) r26.0<1>:ud r54.0<1;1,0>:ud 28:ud
        ror (8|M0) r27.0<1>:ud r55.0<1;1,0>:ud 28:ud
        and (8|M0) r24.0<1>:ud r24.0<1;1,0>:ud 0x10101010:ud {I@4}
        and (8|M0) r25.0<1>:ud r25.0<1;1,0>:ud 0x10101010:ud {I@4}
        and (8|M0) r26.0<1>:ud r26.0<1;1,0>:ud 0x10101010:ud {I@4}
        and (8|M0) r27.0<1>:ud r27.0<1;1,0>:ud 0x10101010:ud {I@4}
        bfn.0xF8 (8|M0) r24.0<1>:ud r76.0<1;0>:ud r28.0<0;0>:ud r24.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r25.0<1>:ud r77.0<1;0>:ud r28.0<0;0>:ud r25.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r26.0<1>:ud r78.0<1;0>:ud r28.0<0;0>:ud r26.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r27.0<1>:ud r79.0<1;0>:ud r28.0<0;0>:ud r27.0<1>:ud {I@4}
        sync.nop null {A@1}
        mov (8|M0) r35.0<4>:ub r24.3<4;1,0>:ub
        mov (8|M0) r39.0<4>:ub r25.3<4;1,0>:ub
        mov (8|M0) r43.0<4>:ub r26.3<4;1,0>:ub
        mov (8|M0) r47.0<4>:ub r27.3<4;1,0>:ub
        mov (8|M0) r34.0<4>:ub r24.2<4;1,0>:ub
        mov (8|M0) r38.0<4>:ub r25.2<4;1,0>:ub
        mov (8|M0) r42.0<4>:ub r26.2<4;1,0>:ub
        mov (8|M0) r46.0<4>:ub r27.2<4;1,0>:ub
        mov (8|M0) r33.0<4>:ub r24.1<4;1,0>:ub
        mov (8|M0) r37.0<4>:ub r25.1<4;1,0>:ub
        mov (8|M0) r41.0<4>:ub r26.1<4;1,0>:ub
        mov (8|M0) r45.0<4>:ub r27.1<4;1,0>:ub
        sync.nop null {A@1}
        mov (8|M0) r35.0<1>:f r35.0<4;1,0>:ub
        mov (8|M0) r39.0<1>:f r39.0<4;1,0>:ub
        mov (8|M0) r43.0<1>:f r43.0<4;1,0>:ub
        mov (8|M0) r47.0<1>:f r47.0<4;1,0>:ub
        mov (8|M0) r34.0<1>:f r34.0<4;1,0>:ub
        mov (8|M0) r38.0<1>:f r38.0<4;1,0>:ub
        mov (8|M0) r42.0<1>:f r42.0<4;1,0>:ub
        mov (8|M0) r46.0<1>:f r46.0<4;1,0>:ub
        mov (8|M0) r33.0<1>:f r33.0<4;1,0>:ub
        mov (8|M0) r37.0<1>:f r37.0<4;1,0>:ub
        mov (8|M0) r41.0<1>:f r41.0<4;1,0>:ub
        mov (8|M0) r45.0<1>:f r45.0<4;1,0>:ub
        mov (8|M0) r32.0<1>:f r24.0<4;1,0>:ub
        mov (8|M0) r36.0<1>:f r25.0<4;1,0>:ub
        mov (8|M0) r40.0<1>:f r26.0<4;1,0>:ub
        mov (8|M0) r44.0<1>:f r27.0<4;1,0>:ub
        mad (8|M0) r35.0<1>:f r23.0<1;0>:f r35.0<1;0>:f r22.0<1>:f {A@1}
        mad (8|M0) r39.0<1>:f r23.0<1;0>:f r39.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r43.0<1>:f r23.0<1;0>:f r43.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r47.0<1>:f r23.0<1;0>:f r47.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r34.0<1>:f r23.0<1;0>:f r34.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r38.0<1>:f r23.0<1;0>:f r38.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r42.0<1>:f r23.0<1;0>:f r42.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r46.0<1>:f r23.0<1;0>:f r46.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r33.0<1>:f r23.0<1;0>:f r33.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r37.0<1>:f r23.0<1;0>:f r37.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r41.0<1>:f r23.0<1;0>:f r41.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r45.0<1>:f r23.0<1;0>:f r45.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r32.0<1>:f r23.0<1;0>:f r32.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r36.0<1>:f r23.0<1;0>:f r36.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r40.0<1>:f r23.0<1;0>:f r40.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r44.0<1>:f r23.0<1;0>:f r44.0<1;0>:f r22.0<1>:f {F@7}
        sync.nop null {A@1}
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r130.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r130.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r131.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r131.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r138.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r138.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r139.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r139.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r130.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r130.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r131.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r131.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r138.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r138.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r139.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r139.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r130.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r130.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r131.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r131.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r138.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r138.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r139.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r139.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r130.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r130.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r131.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r131.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r138.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r138.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r139.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r139.4<0>:f
        add (8|M0) r100.0<1>:f r100.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r101.0<1>:f r101.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r102.0<1>:f r102.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r103.0<1>:f r103.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r108.0<1>:f r108.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r109.0<1>:f r109.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r110.0<1>:f r110.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r111.0<1>:f r111.0<1;1,0>:f acc7.0<1;1,0>:f
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r146.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r146.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r147.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r147.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r154.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r154.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r155.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r155.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r146.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r146.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r147.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r147.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r154.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r154.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r155.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r155.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r146.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r146.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r147.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r147.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r154.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r154.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r155.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r155.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r146.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r146.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r147.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r147.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r154.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r154.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r155.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r155.4<0>:f
        add (8|M0) r116.0<1>:f r116.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r117.0<1>:f r117.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r118.0<1>:f r118.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r119.0<1>:f r119.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r124.0<1>:f r124.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r125.0<1>:f r125.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r126.0<1>:f r126.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r127.0<1>:f r127.0<1;1,0>:f acc7.0<1;1,0>:f
        sync.allwr ($0,$1,$2,$3)
        sync.nop null {A@1}
(W&~f1.0) jmpi Lhalf0t4
(W)     add (1|M0) r8.0<1>:ud r8.0<0;1,0>:ud 128:ud {$0.src}
(W)     add (1|M0) r9.0<1>:ud r9.0<0;1,0>:ud 128:ud {$1.src}
(W)     add (1|M0) r10.0<1>:ud r10.0<0;1,0>:ud 128:ud {$2.src}
(W)     add (1|M0) r11.0<1>:ud r11.0<0;1,0>:ud 128:ud {$3.src}
        sync.nop null {A@1}
(W)     send.ugm (1|M0) r128 r8 null:0 a0.0 0x2240E500 {ExBSO,$0}
(W)     send.ugm (1|M0) r136 r9 null:0 a0.0 0x2240E500 {ExBSO,$1}
(W)     send.ugm (1|M0) r144 r10 null:0 a0.0 0x2240E500 {ExBSO,$2}
(W)     send.ugm (1|M0) r152 r11 null:0 a0.0 0x2240E500 {ExBSO,$3}
Lhalf0t4:
        mov (8|M0) r22.0<4>:ub r16.1<4;1,0>:ub {A@1}
        mov (8|M0) r23.0<4>:ub r18.1<4;1,0>:ub
        sync.nop null {A@1}
        mov (8|M0) r22.0<1>:f r22.0<4;1,0>:ub
        mov (8|M0) r23.0<1>:f r23.0<4;1,0>:ub
        sync.nop null {A@1}
        mul (8|M0) r22.0<1>:f r20.0<1;1,0>:f r22.0<1;1,0>:f
        mul (8|M0) r23.0<1>:f r21.0<1;1,0>:f r23.0<1;1,0>:f
        ror (8|M0) r24.0<1>:ud r48.0<1;1,0>:ud 29:ud
        ror (8|M0) r25.0<1>:ud r49.0<1;1,0>:ud 29:ud
        ror (8|M0) r26.0<1>:ud r50.0<1;1,0>:ud 29:ud
        ror (8|M0) r27.0<1>:ud r51.0<1;1,0>:ud 29:ud
        shr (8|M0) r72.0<1>:ud r72.0<1;1,0>:ud 4:w
        shr (8|M0) r73.0<1>:ud r73.0<1;1,0>:ud 4:w
        shr (8|M0) r74.0<1>:ud r74.0<1;1,0>:ud 4:w
        shr (8|M0) r75.0<1>:ud r75.0<1;1,0>:ud 4:w
        and (8|M0) r24.0<1>:ud r24.0<1;1,0>:ud 0x10101010:ud {I@7}
        and (8|M0) r25.0<1>:ud r25.0<1;1,0>:ud 0x10101010:ud {I@7}
        and (8|M0) r26.0<1>:ud r26.0<1;1,0>:ud 0x10101010:ud {I@7}
        and (8|M0) r27.0<1>:ud r27.0<1;1,0>:ud 0x10101010:ud {I@7}
        bfn.0xF8 (8|M0) r24.0<1>:ud r72.0<1;0>:ud r28.0<0;0>:ud r24.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r25.0<1>:ud r73.0<1;0>:ud r28.0<0;0>:ud r25.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r26.0<1>:ud r74.0<1;0>:ud r28.0<0;0>:ud r26.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r27.0<1>:ud r75.0<1;0>:ud r28.0<0;0>:ud r27.0<1>:ud {I@4}
        sync.nop null {A@1}
        mov (8|M0) r35.0<4>:ub r24.3<4;1,0>:ub
        mov (8|M0) r39.0<4>:ub r25.3<4;1,0>:ub
        mov (8|M0) r43.0<4>:ub r26.3<4;1,0>:ub
        mov (8|M0) r47.0<4>:ub r27.3<4;1,0>:ub
        mov (8|M0) r34.0<4>:ub r24.2<4;1,0>:ub
        mov (8|M0) r38.0<4>:ub r25.2<4;1,0>:ub
        mov (8|M0) r42.0<4>:ub r26.2<4;1,0>:ub
        mov (8|M0) r46.0<4>:ub r27.2<4;1,0>:ub
        mov (8|M0) r33.0<4>:ub r24.1<4;1,0>:ub
        mov (8|M0) r37.0<4>:ub r25.1<4;1,0>:ub
        mov (8|M0) r41.0<4>:ub r26.1<4;1,0>:ub
        mov (8|M0) r45.0<4>:ub r27.1<4;1,0>:ub
        sync.nop null {A@1}
        mov (8|M0) r35.0<1>:f r35.0<4;1,0>:ub
        mov (8|M0) r39.0<1>:f r39.0<4;1,0>:ub
        mov (8|M0) r43.0<1>:f r43.0<4;1,0>:ub
        mov (8|M0) r47.0<1>:f r47.0<4;1,0>:ub
        mov (8|M0) r34.0<1>:f r34.0<4;1,0>:ub
        mov (8|M0) r38.0<1>:f r38.0<4;1,0>:ub
        mov (8|M0) r42.0<1>:f r42.0<4;1,0>:ub
        mov (8|M0) r46.0<1>:f r46.0<4;1,0>:ub
        mov (8|M0) r33.0<1>:f r33.0<4;1,0>:ub
        mov (8|M0) r37.0<1>:f r37.0<4;1,0>:ub
        mov (8|M0) r41.0<1>:f r41.0<4;1,0>:ub
        mov (8|M0) r45.0<1>:f r45.0<4;1,0>:ub
        mov (8|M0) r32.0<1>:f r24.0<4;1,0>:ub
        mov (8|M0) r36.0<1>:f r25.0<4;1,0>:ub
        mov (8|M0) r40.0<1>:f r26.0<4;1,0>:ub
        mov (8|M0) r44.0<1>:f r27.0<4;1,0>:ub
        mad (8|M0) r35.0<1>:f r23.0<1;0>:f r35.0<1;0>:f r22.0<1>:f {A@1}
        mad (8|M0) r39.0<1>:f r23.0<1;0>:f r39.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r43.0<1>:f r23.0<1;0>:f r43.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r47.0<1>:f r23.0<1;0>:f r47.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r34.0<1>:f r23.0<1;0>:f r34.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r38.0<1>:f r23.0<1;0>:f r38.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r42.0<1>:f r23.0<1;0>:f r42.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r46.0<1>:f r23.0<1;0>:f r46.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r33.0<1>:f r23.0<1;0>:f r33.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r37.0<1>:f r23.0<1;0>:f r37.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r41.0<1>:f r23.0<1;0>:f r41.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r45.0<1>:f r23.0<1;0>:f r45.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r32.0<1>:f r23.0<1;0>:f r32.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r36.0<1>:f r23.0<1;0>:f r36.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r40.0<1>:f r23.0<1;0>:f r40.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r44.0<1>:f r23.0<1;0>:f r44.0<1;0>:f r22.0<1>:f {F@7}
        sync.nop null {A@1}
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r132.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r132.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r133.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r133.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r140.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r140.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r141.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r141.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r132.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r132.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r133.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r133.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r140.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r140.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r141.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r141.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r132.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r132.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r133.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r133.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r140.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r140.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r141.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r141.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r132.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r132.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r133.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r133.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r140.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r140.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r141.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r141.4<0>:f
        add (8|M0) r96.0<1>:f r96.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r97.0<1>:f r97.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r98.0<1>:f r98.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r99.0<1>:f r99.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r104.0<1>:f r104.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r105.0<1>:f r105.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r106.0<1>:f r106.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r107.0<1>:f r107.0<1;1,0>:f acc7.0<1;1,0>:f
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r148.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r148.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r149.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r149.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r156.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r156.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r157.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r157.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r148.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r148.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r149.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r149.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r156.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r156.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r157.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r157.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r148.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r148.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r149.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r149.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r156.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r156.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r157.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r157.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r148.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r148.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r149.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r149.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r156.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r156.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r157.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r157.4<0>:f
        add (8|M0) r112.0<1>:f r112.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r113.0<1>:f r113.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r114.0<1>:f r114.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r115.0<1>:f r115.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r120.0<1>:f r120.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r121.0<1>:f r121.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r122.0<1>:f r122.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r123.0<1>:f r123.0<1;1,0>:f acc7.0<1;1,0>:f
        ror (8|M0) r24.0<1>:ud r52.0<1;1,0>:ud 29:ud
        ror (8|M0) r25.0<1>:ud r53.0<1;1,0>:ud 29:ud
        ror (8|M0) r26.0<1>:ud r54.0<1;1,0>:ud 29:ud
        ror (8|M0) r27.0<1>:ud r55.0<1;1,0>:ud 29:ud
        shr (8|M0) r76.0<1>:ud r76.0<1;1,0>:ud 4:w
        shr (8|M0) r77.0<1>:ud r77.0<1;1,0>:ud 4:w
        shr (8|M0) r78.0<1>:ud r78.0<1;1,0>:ud 4:w
        shr (8|M0) r79.0<1>:ud r79.0<1;1,0>:ud 4:w
        and (8|M0) r24.0<1>:ud r24.0<1;1,0>:ud 0x10101010:ud {I@7}
        and (8|M0) r25.0<1>:ud r25.0<1;1,0>:ud 0x10101010:ud {I@7}
        and (8|M0) r26.0<1>:ud r26.0<1;1,0>:ud 0x10101010:ud {I@7}
        and (8|M0) r27.0<1>:ud r27.0<1;1,0>:ud 0x10101010:ud {I@7}
        bfn.0xF8 (8|M0) r24.0<1>:ud r76.0<1;0>:ud r28.0<0;0>:ud r24.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r25.0<1>:ud r77.0<1;0>:ud r28.0<0;0>:ud r25.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r26.0<1>:ud r78.0<1;0>:ud r28.0<0;0>:ud r26.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r27.0<1>:ud r79.0<1;0>:ud r28.0<0;0>:ud r27.0<1>:ud {I@4}
        sync.nop null {A@1}
        mov (8|M0) r35.0<4>:ub r24.3<4;1,0>:ub
        mov (8|M0) r39.0<4>:ub r25.3<4;1,0>:ub
        mov (8|M0) r43.0<4>:ub r26.3<4;1,0>:ub
        mov (8|M0) r47.0<4>:ub r27.3<4;1,0>:ub
        mov (8|M0) r34.0<4>:ub r24.2<4;1,0>:ub
        mov (8|M0) r38.0<4>:ub r25.2<4;1,0>:ub
        mov (8|M0) r42.0<4>:ub r26.2<4;1,0>:ub
        mov (8|M0) r46.0<4>:ub r27.2<4;1,0>:ub
        mov (8|M0) r33.0<4>:ub r24.1<4;1,0>:ub
        mov (8|M0) r37.0<4>:ub r25.1<4;1,0>:ub
        mov (8|M0) r41.0<4>:ub r26.1<4;1,0>:ub
        mov (8|M0) r45.0<4>:ub r27.1<4;1,0>:ub
        sync.nop null {A@1}
        mov (8|M0) r35.0<1>:f r35.0<4;1,0>:ub
        mov (8|M0) r39.0<1>:f r39.0<4;1,0>:ub
        mov (8|M0) r43.0<1>:f r43.0<4;1,0>:ub
        mov (8|M0) r47.0<1>:f r47.0<4;1,0>:ub
        mov (8|M0) r34.0<1>:f r34.0<4;1,0>:ub
        mov (8|M0) r38.0<1>:f r38.0<4;1,0>:ub
        mov (8|M0) r42.0<1>:f r42.0<4;1,0>:ub
        mov (8|M0) r46.0<1>:f r46.0<4;1,0>:ub
        mov (8|M0) r33.0<1>:f r33.0<4;1,0>:ub
        mov (8|M0) r37.0<1>:f r37.0<4;1,0>:ub
        mov (8|M0) r41.0<1>:f r41.0<4;1,0>:ub
        mov (8|M0) r45.0<1>:f r45.0<4;1,0>:ub
        mov (8|M0) r32.0<1>:f r24.0<4;1,0>:ub
        mov (8|M0) r36.0<1>:f r25.0<4;1,0>:ub
        mov (8|M0) r40.0<1>:f r26.0<4;1,0>:ub
        mov (8|M0) r44.0<1>:f r27.0<4;1,0>:ub
        mad (8|M0) r35.0<1>:f r23.0<1;0>:f r35.0<1;0>:f r22.0<1>:f {A@1}
        mad (8|M0) r39.0<1>:f r23.0<1;0>:f r39.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r43.0<1>:f r23.0<1;0>:f r43.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r47.0<1>:f r23.0<1;0>:f r47.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r34.0<1>:f r23.0<1;0>:f r34.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r38.0<1>:f r23.0<1;0>:f r38.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r42.0<1>:f r23.0<1;0>:f r42.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r46.0<1>:f r23.0<1;0>:f r46.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r33.0<1>:f r23.0<1;0>:f r33.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r37.0<1>:f r23.0<1;0>:f r37.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r41.0<1>:f r23.0<1;0>:f r41.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r45.0<1>:f r23.0<1;0>:f r45.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r32.0<1>:f r23.0<1;0>:f r32.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r36.0<1>:f r23.0<1;0>:f r36.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r40.0<1>:f r23.0<1;0>:f r40.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r44.0<1>:f r23.0<1;0>:f r44.0<1;0>:f r22.0<1>:f {F@7}
        sync.nop null {A@1}
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r134.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r134.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r135.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r135.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r142.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r142.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r143.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r143.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r134.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r134.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r135.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r135.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r142.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r142.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r143.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r143.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r134.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r134.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r135.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r135.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r142.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r142.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r143.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r143.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r134.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r134.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r135.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r135.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r142.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r142.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r143.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r143.4<0>:f
        add (8|M0) r100.0<1>:f r100.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r101.0<1>:f r101.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r102.0<1>:f r102.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r103.0<1>:f r103.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r108.0<1>:f r108.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r109.0<1>:f r109.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r110.0<1>:f r110.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r111.0<1>:f r111.0<1;1,0>:f acc7.0<1;1,0>:f
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r150.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r150.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r151.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r151.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r158.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r158.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r159.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r159.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r150.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r150.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r151.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r151.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r158.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r158.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r159.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r159.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r150.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r150.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r151.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r151.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r158.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r158.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r159.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r159.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r150.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r150.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r151.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r151.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r158.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r158.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r159.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r159.4<0>:f
        add (8|M0) r116.0<1>:f r116.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r117.0<1>:f r117.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r118.0<1>:f r118.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r119.0<1>:f r119.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r124.0<1>:f r124.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r125.0<1>:f r125.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r126.0<1>:f r126.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r127.0<1>:f r127.0<1;1,0>:f acc7.0<1;1,0>:f
        sync.allwr ($0,$1,$2,$3)
        sync.nop null {A@1}
(W&~f1.0) jmpi Lhalf1t4
(W)     add (1|M0) r8.0<1>:ud r8.0<0;1,0>:ud 128:ud {$0.src}
(W)     add (1|M0) r9.0<1>:ud r9.0<0;1,0>:ud 128:ud {$1.src}
(W)     add (1|M0) r10.0<1>:ud r10.0<0;1,0>:ud 128:ud {$2.src}
(W)     add (1|M0) r11.0<1>:ud r11.0<0;1,0>:ud 128:ud {$3.src}
        sync.nop null {A@1}
(W)     send.ugm (1|M0) r132 r8 null:0 a0.0 0x2240E500 {ExBSO,$0}
(W)     send.ugm (1|M0) r140 r9 null:0 a0.0 0x2240E500 {ExBSO,$1}
(W)     send.ugm (1|M0) r148 r10 null:0 a0.0 0x2240E500 {ExBSO,$2}
(W)     send.ugm (1|M0) r156 r11 null:0 a0.0 0x2240E500 {ExBSO,$3}
Lhalf1t4:
        ror (8|M0) r48.0<1>:ud r48.0<1;1,0>:ud 2:ud {A@1}
        ror (8|M0) r49.0<1>:ud r49.0<1;1,0>:ud 2:ud
        ror (8|M0) r50.0<1>:ud r50.0<1;1,0>:ud 2:ud
        ror (8|M0) r51.0<1>:ud r51.0<1;1,0>:ud 2:ud
        ror (8|M0) r52.0<1>:ud r52.0<1;1,0>:ud 2:ud
        ror (8|M0) r53.0<1>:ud r53.0<1;1,0>:ud 2:ud
        ror (8|M0) r54.0<1>:ud r54.0<1;1,0>:ud 2:ud
        ror (8|M0) r55.0<1>:ud r55.0<1;1,0>:ud 2:ud
        shl (8|M0) r24.0<1>:ud r17.0<1;1,0>:ud 16:w
        shl (8|M0) r25.0<1>:ud r19.0<1;1,0>:ud 16:w
        shr (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud 16:w
        shr (8|M0) r17.0<1>:ud r17.0<1;1,0>:ud 16:w
        shr (8|M0) r18.0<1>:ud r18.0<1;1,0>:ud 16:w
        shr (8|M0) r19.0<1>:ud r19.0<1;1,0>:ud 16:w
        sync.nop null {A@1}
        or (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r24.0<1;1,0>:ud
        or (8|M0) r18.0<1>:ud r18.0<1;1,0>:ud r25.0<1;1,0>:ud
(W)     add (1|M0) r3.4<1>:ud r3.4<0;1,0>:ud 1:ud
        sync.nop null {A@1}
(W&f1.0) jmpi Lpanelt4
        add (8|M0) r32.0<1>:f r96.0<1;1,0>:f r100.0<1;1,0>:f
        add (8|M0) r33.0<1>:f r97.0<1;1,0>:f r101.0<1;1,0>:f
        add (8|M0) r34.0<1>:f r98.0<1;1,0>:f r102.0<1;1,0>:f
        add (8|M0) r35.0<1>:f r99.0<1;1,0>:f r103.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r36.0<1>:f r32.0<1;1,0>:f r34.0<1;1,0>:f
        add (8|M0) r37.0<1>:f r33.0<1;1,0>:f r35.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r40.0<1>:f r36.0<1;1,0>:f r37.0<1;1,0>:f
        add (8|M0) r32.0<1>:f r104.0<1;1,0>:f r108.0<1;1,0>:f
        add (8|M0) r33.0<1>:f r105.0<1;1,0>:f r109.0<1;1,0>:f
        add (8|M0) r34.0<1>:f r106.0<1;1,0>:f r110.0<1;1,0>:f
        add (8|M0) r35.0<1>:f r107.0<1;1,0>:f r111.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r36.0<1>:f r32.0<1;1,0>:f r34.0<1;1,0>:f
        add (8|M0) r37.0<1>:f r33.0<1;1,0>:f r35.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r41.0<1>:f r36.0<1;1,0>:f r37.0<1;1,0>:f
        add (8|M0) r32.0<1>:f r112.0<1;1,0>:f r116.0<1;1,0>:f
        add (8|M0) r33.0<1>:f r113.0<1;1,0>:f r117.0<1;1,0>:f
        add (8|M0) r34.0<1>:f r114.0<1;1,0>:f r118.0<1;1,0>:f
        add (8|M0) r35.0<1>:f r115.0<1;1,0>:f r119.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r36.0<1>:f r32.0<1;1,0>:f r34.0<1;1,0>:f
        add (8|M0) r37.0<1>:f r33.0<1;1,0>:f r35.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r42.0<1>:f r36.0<1;1,0>:f r37.0<1;1,0>:f
        add (8|M0) r32.0<1>:f r120.0<1;1,0>:f r124.0<1;1,0>:f
        add (8|M0) r33.0<1>:f r121.0<1;1,0>:f r125.0<1;1,0>:f
        add (8|M0) r34.0<1>:f r122.0<1;1,0>:f r126.0<1;1,0>:f
        add (8|M0) r35.0<1>:f r123.0<1;1,0>:f r127.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r36.0<1>:f r32.0<1;1,0>:f r34.0<1;1,0>:f
        add (8|M0) r37.0<1>:f r33.0<1;1,0>:f r35.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r43.0<1>:f r36.0<1;1,0>:f r37.0<1;1,0>:f
        sync.nop null {A@1}
// Rows below the split go to y, the others to z.
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r3.1<0;1,0>:ud r2.2<0;1,0>:ud
        sync.nop null {A@1}
(W&f0.0) sel (1|M0) r29.0<1>:ud r1.4<0;1,0>:ud r1.6<0;1,0>:ud
(W&f0.0) sel (1|M0) r29.1<1>:ud r1.5<0;1,0>:ud r1.7<0;1,0>:ud
(W)     mov (1|M0) r29.2<1>:ud r2.2<0;1,0>:ud
        sync.nop null {A@1}
(W&f0.0) mov (1|M0) r29.2<1>:ud 0:ud
(W)     add (1|M0) r29.3<1>:ud r2.1<0;1,0>:ud -r2.2<0;1,0>:ud
        sync.nop null {A@1}
(W&f0.0) mov (1|M0) r29.3<1>:ud r2.2<0;1,0>:ud
(W)     add (1|M0) r29.2<1>:ud r3.1<0;1,0>:ud -r29.2<0;1,0>:ud
        sync.nop null {A@1}
(W)     shl (1|M0) r29.2<1>:ud r29.2<0;1,0>:ud 2:w
(W)     shl (1|M0) r29.3<1>:ud r29.3<0;1,0>:ud 2:w
        sync.nop null {A@1}
(W)     addc (1|M0) r8.0<1>:ud r29.0<0;1,0>:ud r29.2<0;1,0>:ud {AccWrEn}
        sync.nop null {A@1}
(W)     mov (1|M0) r30.0<1>:ud acc0.0<0;1,0>:ud
        sync.nop null {A@1}
(W)     add (1|M0) r8.1<1>:ud r30.0<0;1,0>:ud r29.1<0;1,0>:ud
(W)     add (1|M0) r29.2<1>:ud r29.2<0;1,0>:ud r29.3<0;1,0>:ud
        sync.nop null {A@1}
(W)     send.ugm (1|M0) null r8 r40:1 0x0 0x0200C584 {$0}
(W)     addc (1|M0) r9.0<1>:ud r29.0<0;1,0>:ud r29.2<0;1,0>:ud {AccWrEn}
        sync.nop null {A@1}
(W)     mov (1|M0) r30.0<1>:ud acc0.0<0;1,0>:ud
        sync.nop null {A@1}
(W)     add (1|M0) r9.1<1>:ud r30.0<0;1,0>:ud r29.1<0;1,0>:ud
(W)     add (1|M0) r29.2<1>:ud r29.2<0;1,0>:ud r29.3<0;1,0>:ud
        sync.nop null {A@1}
(W)     send.ugm (1|M0) null r9 r41:1 0x0 0x0200C584 {$1}
(W)     addc (1|M0) r10.0<1>:ud r29.0<0;1,0>:ud r29.2<0;1,0>:ud {AccWrEn}
        sync.nop null {A@1}
(W)     mov (1|M0) r30.0<1>:ud acc0.0<0;1,0>:ud
        sync.nop null {A@1}
(W)     add (1|M0) r10.1<1>:ud r30.0<0;1,0>:ud r29.1<0;1,0>:ud
(W)     add (1|M0) r29.2<1>:ud r29.2<0;1,0>:ud r29.3<0;1,0>:ud
        sync.nop null {A@1}
(W)     send.ugm (1|M0) null r10 r42:1 0x0 0x0200C584 {$2}
(W)     addc (1|M0) r11.0<1>:ud r29.0<0;1,0>:ud r29.2<0;1,0>:ud {AccWrEn}
        sync.nop null {A@1}
(W)     mov (1|M0) r30.0<1>:ud acc0.0<0;1,0>:ud
        sync.nop null {A@1}
(W)     add (1|M0) r11.1<1>:ud r30.0<0;1,0>:ud r29.1<0;1,0>:ud
(W)     add (1|M0) r29.2<1>:ud r29.2<0;1,0>:ud r29.3<0;1,0>:ud
        sync.nop null {A@1}
(W)     send.ugm (1|M0) null r11 r43:1 0x0 0x0200C584 {$3}
(W)     jmpi Lend
Ltokens3:
(W)     add (1|M0) r8.0<1>:ud r4.0<0;1,0>:ud 0:ud
(W)     add (1|M0) r9.0<1>:ud r4.0<0;1,0>:ud 8192:ud
(W)     add (1|M0) r10.0<1>:ud r4.0<0;1,0>:ud 16384:ud
(W)     mov (1|M0) r28.0<1>:ud 0x0F0F0F0F:ud
(W)     mov (1|M0) r3.4<1>:ud 0:ud
(W)     mov (1|M0) r3.6<1>:ud r5.0<0;1,0>:ud
(W)     mov (8|M0) r30.0<1>:uw 0x76543210:v
        sync.nop null {A@1}
(W)     shl (8|M0) r5.0<1>:ud r30.0<1;1,0>:uw 4:w
(W)     shl (8|M0) r6.0<1>:ud r30.0<1;1,0>:uw 5:w
        sync.nop null {A@1}
(W)     add (8|M0) r5.0<1>:ud r5.0<1;1,0>:ud r3.6<0;1,0>:ud
(W)     add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud r3.6<0;1,0>:ud
        sync.nop null {A@1}
(W)     add (8|M0) r7.0<1>:ud r6.0<1;1,0>:ud 384:ud
(W)     add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud 128:ud
        sync.nop null {A@1}
        send.ugm (8|M0) r64 r5 null:0 a0.2 0x22403500 {ExBSO,$8}
        send.ugm (8|M0) r56 r6 null:0 a0.2 0x22804500 {ExBSO,$9}
        send.ugm (8|M0) r80 r7 null:0 a0.2 0x22804500 {ExBSO,$10}
(W)     send.ugm (1|M0) r128 r8 null:0 a0.0 0x2240E500 {ExBSO,$0}
(W)     send.ugm (1|M0) r136 r9 null:0 a0.0 0x2240E500 {ExBSO,$1}
(W)     send.ugm (1|M0) r144 r10 null:0 a0.0 0x2240E500 {ExBSO,$2}
(W)     add (1|M0) r8.0<1>:ud r8.0<0;1,0>:ud 128:ud {$0.src}
(W)     add (1|M0) r9.0<1>:ud r9.0<0;1,0>:ud 128:ud {$1.src}
(W)     add (1|M0) r10.0<1>:ud r10.0<0;1,0>:ud 128:ud {$2.src}
        sync.nop null {A@1}
        mov (8|M0) r96.0<1>:f 0.0:f
        mov (8|M0) r97.0<1>:f 0.0:f
        mov (8|M0) r98.0<1>:f 0.0:f
        mov (8|M0) r99.0<1>:f 0.0:f
        mov (8|M0) r100.0<1>:f 0.0:f
        mov (8|M0) r101.0<1>:f 0.0:f
        mov (8|M0) r102.0<1>:f 0.0:f
        mov (8|M0) r103.0<1>:f 0.0:f
        mov (8|M0) r104.0<1>:f 0.0:f
        mov (8|M0) r105.0<1>:f 0.0:f
        mov (8|M0) r106.0<1>:f 0.0:f
        mov (8|M0) r107.0<1>:f 0.0:f
        mov (8|M0) r108.0<1>:f 0.0:f
        mov (8|M0) r109.0<1>:f 0.0:f
        mov (8|M0) r110.0<1>:f 0.0:f
        mov (8|M0) r111.0<1>:f 0.0:f
        mov (8|M0) r112.0<1>:f 0.0:f
        mov (8|M0) r113.0<1>:f 0.0:f
        mov (8|M0) r114.0<1>:f 0.0:f
        mov (8|M0) r115.0<1>:f 0.0:f
        mov (8|M0) r116.0<1>:f 0.0:f
        mov (8|M0) r117.0<1>:f 0.0:f
        mov (8|M0) r118.0<1>:f 0.0:f
        mov (8|M0) r119.0<1>:f 0.0:f
        sync.allwr ($0,$1,$2)
(W)     send.ugm (1|M0) r132 r8 null:0 a0.0 0x2240E500 {ExBSO,$0}
(W)     send.ugm (1|M0) r140 r9 null:0 a0.0 0x2240E500 {ExBSO,$1}
(W)     send.ugm (1|M0) r148 r10 null:0 a0.0 0x2240E500 {ExBSO,$2}
Lpanelt3:
(W)     and (1|M0) r3.5<1>:ud r3.4<0;1,0>:ud 3:ud
        sync.nop null {A@1}
(W)     cmp (1|M0) (ne)f0.0 null<1>:ud r3.5<0;1,0>:ud 0:ud
        sync.nop null {A@1}
(W&f0.0) jmpi Lscaledt3
        sync.allwr ($8,$9)
        mov (8|M0) r20.0<1>:f r64.0<2;1,0>:hf
        shr (8|M0) r21.0<1>:ud r64.0<1;1,0>:ud 16:uw
        sync.nop null {A@1}
        mov (8|M0) r21.0<1>:f -r21.0<2;1,0>:hf
        and (8|M0) r16.0<1>:ud r65.0<1;1,0>:ud 0x3F3F3F3F:ud
        and (8|M0) r18.0<1>:ud r66.0<1;1,0>:ud 0x3F3F3F3F:ud
        shr (8|M0) r17.0<1>:ud r65.0<1;1,0>:ud 2:w
        shr (8|M0) r19.0<1>:ud r66.0<1;1,0>:ud 2:w
        shr (8|M0) r24.0<1>:ud r67.0<1;1,0>:ud 4:w
        sync.nop null {A@1}
        and (8|M0) r17.0<1>:ud r17.0<1;1,0>:ud 0x30303030:ud
        and (8|M0) r19.0<1>:ud r19.0<1;1,0>:ud 0x30303030:ud
        sync.nop null {A@1}
        bfn.0xF8 (8|M0) r17.0<1>:ud r67.0<1;0>:ud r28.0<0;0>:ud r17.0<1>:ud
        bfn.0xF8 (8|M0) r19.0<1>:ud r24.0<1;0>:ud r28.0<0;0>:ud r19.0<1>:ud
        mov (8|M0) r48.0<1>:ud r56.0<1;1,0>:ud
        mov (8|M0) r49.0<1>:ud r57.0<1;1,0>:ud
        mov (8|M0) r50.0<1>:ud r58.0<1;1,0>:ud
        mov (8|M0) r51.0<1>:ud r59.0<1;1,0>:ud
        mov (8|M0) r52.0<1>:ud r60.0<1;1,0>:ud
        mov (8|M0) r53.0<1>:ud r61.0<1;1,0>:ud
        mov (8|M0) r54.0<1>:ud r62.0<1;1,0>:ud
        mov (8|M0) r55.0<1>:ud r63.0<1;1,0>:ud
(W)     cmp (1|M0) (ge)f0.0 null<1>:ud r3.4<0;1,0>:ud 28:ud
        sync.nop null {A@1}
(W&f0.0) jmpi Lscaledt3
(W)     add (8|M0) r5.0<1>:ud r5.0<1;1,0>:ud 1408:ud {$8.src}
(W)     add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud 1408:ud {$9.src}
        sync.nop null {A@1}
        send.ugm (8|M0) r64 r5 null:0 a0.2 0x22403500 {ExBSO,$8}
        send.ugm (8|M0) r56 r6 null:0 a0.2 0x22804500 {ExBSO,$9}
Lscaledt3:
        sync.nop null {A@1}
        sync.nop null {$10.dst}
        mov (8|M0) r72.0<1>:ud r80.0<1;1,0>:ud
        mov (8|M0) r73.0<1>:ud r81.0<1;1,0>:ud
        mov (8|M0) r74.0<1>:ud r82.0<1;1,0>:ud
        mov (8|M0) r75.0<1>:ud r83.0<1;1,0>:ud
        mov (8|M0) r76.0<1>:ud r84.0<1;1,0>:ud
        mov (8|M0) r77.0<1>:ud r85.0<1;1,0>:ud
        mov (8|M0) r78.0<1>:ud r86.0<1;1,0>:ud
        mov (8|M0) r79.0<1>:ud r87.0<1;1,0>:ud
(W)     cmp (1|M0) (lt)f1.0 null<1>:ud r3.4<0;1,0>:ud 31:ud
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r3.5<0;1,0>:ud 3:ud
        sync.nop null {A@1}
(W&~f1.0) jmpi Lloadedt3
(W)     add (8|M0) r7.0<1>:ud r7.0<1;1,0>:ud 256:ud
        sync.nop null {A@1}
(W)     mov (1|M0) r3.6<1>:ud 0:ud
        sync.nop null {A@1}
(W&f0.0) mov (1|M0) r3.6<1>:ud 384:ud
        sync.nop null {A@1}
(W)     add (8|M0) r7.0<1>:ud r7.0<1;1,0>:ud r3.6<0;1,0>:ud
        sync.nop null {A@1}
        send.ugm (8|M0) r80 r7 null:0 a0.2 0x22804500 {ExBSO,$10}
Lloadedt3:
        mov (8|M0) r22.0<4>:ub r16.0<4;1,0>:ub {A@1}
        mov (8|M0) r23.0<4>:ub r18.0<4;1,0>:ub
        sync.nop null {A@1}
        mov (8|M0) r22.0<1>:f r22.0<4;1,0>:ub
        mov (8|M0) r23.0<1>:f r23.0<4;1,0>:ub
        sync.nop null {A@1}
        mul (8|M0) r22.0<1>:f r20.0<1;1,0>:f r22.0<1;1,0>:f
        mul (8|M0) r23.0<1>:f r21.0<1;1,0>:f r23.0<1;1,0>:f
        ror (8|M0) r24.0<1>:ud r48.0<1;1,0>:ud 28:ud
        ror (8|M0) r25.0<1>:ud r49.0<1;1,0>:ud 28:ud
        ror (8|M0) r26.0<1>:ud r50.0<1;1,0>:ud 28:ud
        ror (8|M0) r27.0<1>:ud r51.0<1;1,0>:ud 28:ud
        and (8|M0) r24.0<1>:ud r24.0<1;1,0>:ud 0x10101010:ud {I@4}
        and (8|M0) r25.0<1>:ud r25.0<1;1,0>:ud 0x10101010:ud {I@4}
        and (8|M0) r26.0<1>:ud r26.0<1;1,0>:ud 0x10101010:ud {I@4}
        and (8|M0) r27.0<1>:ud r27.0<1;1,0>:ud 0x10101010:ud {I@4}
        bfn.0xF8 (8|M0) r24.0<1>:ud r72.0<1;0>:ud r28.0<0;0>:ud r24.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r25.0<1>:ud r73.0<1;0>:ud r28.0<0;0>:ud r25.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r26.0<1>:ud r74.0<1;0>:ud r28.0<0;0>:ud r26.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r27.0<1>:ud r75.0<1;0>:ud r28.0<0;0>:ud r27.0<1>:ud {I@4}
        sync.nop null {A@1}
        mov (8|M0) r35.0<4>:ub r24.3<4;1,0>:ub
        mov (8|M0) r39.0<4>:ub r25.3<4;1,0>:ub
        mov (8|M0) r43.0<4>:ub r26.3<4;1,0>:ub
        mov (8|M0) r47.0<4>:ub r27.3<4;1,0>:ub
        mov (8|M0) r34.0<4>:ub r24.2<4;1,0>:ub
        mov (8|M0) r38.0<4>:ub r25.2<4;1,0>:ub
        mov (8|M0) r42.0<4>:ub r26.2<4;1,0>:ub
        mov (8|M0) r46.0<4>:ub r27.2<4;1,0>:ub
        mov (8|M0) r33.0<4>:ub r24.1<4;1,0>:ub
        mov (8|M0) r37.0<4>:ub r25.1<4;1,0>:ub
        mov (8|M0) r41.0<4>:ub r26.1<4;1,0>:ub
        mov (8|M0) r45.0<4>:ub r27.1<4;1,0>:ub
        sync.nop null {A@1}
        mov (8|M0) r35.0<1>:f r35.0<4;1,0>:ub
        mov (8|M0) r39.0<1>:f r39.0<4;1,0>:ub
        mov (8|M0) r43.0<1>:f r43.0<4;1,0>:ub
        mov (8|M0) r47.0<1>:f r47.0<4;1,0>:ub
        mov (8|M0) r34.0<1>:f r34.0<4;1,0>:ub
        mov (8|M0) r38.0<1>:f r38.0<4;1,0>:ub
        mov (8|M0) r42.0<1>:f r42.0<4;1,0>:ub
        mov (8|M0) r46.0<1>:f r46.0<4;1,0>:ub
        mov (8|M0) r33.0<1>:f r33.0<4;1,0>:ub
        mov (8|M0) r37.0<1>:f r37.0<4;1,0>:ub
        mov (8|M0) r41.0<1>:f r41.0<4;1,0>:ub
        mov (8|M0) r45.0<1>:f r45.0<4;1,0>:ub
        mov (8|M0) r32.0<1>:f r24.0<4;1,0>:ub
        mov (8|M0) r36.0<1>:f r25.0<4;1,0>:ub
        mov (8|M0) r40.0<1>:f r26.0<4;1,0>:ub
        mov (8|M0) r44.0<1>:f r27.0<4;1,0>:ub
        mad (8|M0) r35.0<1>:f r23.0<1;0>:f r35.0<1;0>:f r22.0<1>:f {A@1}
        mad (8|M0) r39.0<1>:f r23.0<1;0>:f r39.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r43.0<1>:f r23.0<1;0>:f r43.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r47.0<1>:f r23.0<1;0>:f r47.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r34.0<1>:f r23.0<1;0>:f r34.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r38.0<1>:f r23.0<1;0>:f r38.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r42.0<1>:f r23.0<1;0>:f r42.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r46.0<1>:f r23.0<1;0>:f r46.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r33.0<1>:f r23.0<1;0>:f r33.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r37.0<1>:f r23.0<1;0>:f r37.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r41.0<1>:f r23.0<1;0>:f r41.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r45.0<1>:f r23.0<1;0>:f r45.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r32.0<1>:f r23.0<1;0>:f r32.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r36.0<1>:f r23.0<1;0>:f r36.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r40.0<1>:f r23.0<1;0>:f r40.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r44.0<1>:f r23.0<1;0>:f r44.0<1;0>:f r22.0<1>:f {F@7}
        sync.nop null {A@1}
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r128.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r128.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r129.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r129.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r136.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r136.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r137.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r137.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r128.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r128.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r129.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r129.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r136.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r136.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r137.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r137.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r128.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r128.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r129.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r129.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r136.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r136.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r137.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r137.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r128.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r128.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r129.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r129.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r136.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r136.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r137.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r137.4<0>:f
        add (8|M0) r96.0<1>:f r96.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r97.0<1>:f r97.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r98.0<1>:f r98.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r99.0<1>:f r99.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r104.0<1>:f r104.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r105.0<1>:f r105.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r106.0<1>:f r106.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r107.0<1>:f r107.0<1;1,0>:f acc7.0<1;1,0>:f
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r144.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r144.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r145.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r145.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r144.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r144.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r145.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r145.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r144.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r144.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r145.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r145.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r144.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r144.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r145.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r145.4<0>:f
        add (8|M0) r112.0<1>:f r112.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r113.0<1>:f r113.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r114.0<1>:f r114.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r115.0<1>:f r115.0<1;1,0>:f acc3.0<1;1,0>:f
        ror (8|M0) r24.0<1>:ud r52.0<1;1,0>:ud 28:ud
        ror (8|M0) r25.0<1>:ud r53.0<1;1,0>:ud 28:ud
        ror (8|M0) r26.0<1>:ud r54.0<1;1,0>:ud 28:ud
        ror (8|M0) r27.0<1>:ud r55.0<1;1,0>:ud 28:ud
        and (8|M0) r24.0<1>:ud r24.0<1;1,0>:ud 0x10101010:ud {I@4}
        and (8|M0) r25.0<1>:ud r25.0<1;1,0>:ud 0x10101010:ud {I@4}
        and (8|M0) r26.0<1>:ud r26.0<1;1,0>:ud 0x10101010:ud {I@4}
        and (8|M0) r27.0<1>:ud r27.0<1;1,0>:ud 0x10101010:ud {I@4}
        bfn.0xF8 (8|M0) r24.0<1>:ud r76.0<1;0>:ud r28.0<0;0>:ud r24.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r25.0<1>:ud r77.0<1;0>:ud r28.0<0;0>:ud r25.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r26.0<1>:ud r78.0<1;0>:ud r28.0<0;0>:ud r26.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r27.0<1>:ud r79.0<1;0>:ud r28.0<0;0>:ud r27.0<1>:ud {I@4}
        sync.nop null {A@1}
        mov (8|M0) r35.0<4>:ub r24.3<4;1,0>:ub
        mov (8|M0) r39.0<4>:ub r25.3<4;1,0>:ub
        mov (8|M0) r43.0<4>:ub r26.3<4;1,0>:ub
        mov (8|M0) r47.0<4>:ub r27.3<4;1,0>:ub
        mov (8|M0) r34.0<4>:ub r24.2<4;1,0>:ub
        mov (8|M0) r38.0<4>:ub r25.2<4;1,0>:ub
        mov (8|M0) r42.0<4>:ub r26.2<4;1,0>:ub
        mov (8|M0) r46.0<4>:ub r27.2<4;1,0>:ub
        mov (8|M0) r33.0<4>:ub r24.1<4;1,0>:ub
        mov (8|M0) r37.0<4>:ub r25.1<4;1,0>:ub
        mov (8|M0) r41.0<4>:ub r26.1<4;1,0>:ub
        mov (8|M0) r45.0<4>:ub r27.1<4;1,0>:ub
        sync.nop null {A@1}
        mov (8|M0) r35.0<1>:f r35.0<4;1,0>:ub
        mov (8|M0) r39.0<1>:f r39.0<4;1,0>:ub
        mov (8|M0) r43.0<1>:f r43.0<4;1,0>:ub
        mov (8|M0) r47.0<1>:f r47.0<4;1,0>:ub
        mov (8|M0) r34.0<1>:f r34.0<4;1,0>:ub
        mov (8|M0) r38.0<1>:f r38.0<4;1,0>:ub
        mov (8|M0) r42.0<1>:f r42.0<4;1,0>:ub
        mov (8|M0) r46.0<1>:f r46.0<4;1,0>:ub
        mov (8|M0) r33.0<1>:f r33.0<4;1,0>:ub
        mov (8|M0) r37.0<1>:f r37.0<4;1,0>:ub
        mov (8|M0) r41.0<1>:f r41.0<4;1,0>:ub
        mov (8|M0) r45.0<1>:f r45.0<4;1,0>:ub
        mov (8|M0) r32.0<1>:f r24.0<4;1,0>:ub
        mov (8|M0) r36.0<1>:f r25.0<4;1,0>:ub
        mov (8|M0) r40.0<1>:f r26.0<4;1,0>:ub
        mov (8|M0) r44.0<1>:f r27.0<4;1,0>:ub
        mad (8|M0) r35.0<1>:f r23.0<1;0>:f r35.0<1;0>:f r22.0<1>:f {A@1}
        mad (8|M0) r39.0<1>:f r23.0<1;0>:f r39.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r43.0<1>:f r23.0<1;0>:f r43.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r47.0<1>:f r23.0<1;0>:f r47.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r34.0<1>:f r23.0<1;0>:f r34.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r38.0<1>:f r23.0<1;0>:f r38.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r42.0<1>:f r23.0<1;0>:f r42.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r46.0<1>:f r23.0<1;0>:f r46.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r33.0<1>:f r23.0<1;0>:f r33.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r37.0<1>:f r23.0<1;0>:f r37.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r41.0<1>:f r23.0<1;0>:f r41.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r45.0<1>:f r23.0<1;0>:f r45.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r32.0<1>:f r23.0<1;0>:f r32.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r36.0<1>:f r23.0<1;0>:f r36.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r40.0<1>:f r23.0<1;0>:f r40.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r44.0<1>:f r23.0<1;0>:f r44.0<1;0>:f r22.0<1>:f {F@7}
        sync.nop null {A@1}
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r130.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r130.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r131.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r131.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r138.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r138.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r139.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r139.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r130.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r130.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r131.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r131.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r138.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r138.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r139.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r139.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r130.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r130.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r131.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r131.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r138.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r138.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r139.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r139.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r130.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r130.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r131.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r131.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r138.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r138.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r139.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r139.4<0>:f
        add (8|M0) r100.0<1>:f r100.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r101.0<1>:f r101.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r102.0<1>:f r102.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r103.0<1>:f r103.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r108.0<1>:f r108.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r109.0<1>:f r109.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r110.0<1>:f r110.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r111.0<1>:f r111.0<1;1,0>:f acc7.0<1;1,0>:f
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r146.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r146.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r147.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r147.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r146.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r146.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r147.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r147.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r146.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r146.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r147.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r147.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r146.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r146.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r147.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r147.4<0>:f
        add (8|M0) r116.0<1>:f r116.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r117.0<1>:f r117.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r118.0<1>:f r118.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r119.0<1>:f r119.0<1;1,0>:f acc3.0<1;1,0>:f
        sync.allwr ($0,$1,$2)
        sync.nop null {A@1}
(W&~f1.0) jmpi Lhalf0t3
(W)     add (1|M0) r8.0<1>:ud r8.0<0;1,0>:ud 128:ud {$0.src}
(W)     add (1|M0) r9.0<1>:ud r9.0<0;1,0>:ud 128:ud {$1.src}
(W)     add (1|M0) r10.0<1>:ud r10.0<0;1,0>:ud 128:ud {$2.src}
        sync.nop null {A@1}
(W)     send.ugm (1|M0) r128 r8 null:0 a0.0 0x2240E500 {ExBSO,$0}
(W)     send.ugm (1|M0) r136 r9 null:0 a0.0 0x2240E500 {ExBSO,$1}
(W)     send.ugm (1|M0) r144 r10 null:0 a0.0 0x2240E500 {ExBSO,$2}
Lhalf0t3:
        mov (8|M0) r22.0<4>:ub r16.1<4;1,0>:ub {A@1}
        mov (8|M0) r23.0<4>:ub r18.1<4;1,0>:ub
        sync.nop null {A@1}
        mov (8|M0) r22.0<1>:f r22.0<4;1,0>:ub
        mov (8|M0) r23.0<1>:f r23.0<4;1,0>:ub
        sync.nop null {A@1}
        mul (8|M0) r22.0<1>:f r20.0<1;1,0>:f r22.0<1;1,0>:f
        mul (8|M0) r23.0<1>:f r21.0<1;1,0>:f r23.0<1;1,0>:f
        ror (8|M0) r24.0<1>:ud r48.0<1;1,0>:ud 29:ud
        ror (8|M0) r25.0<1>:ud r49.0<1;1,0>:ud 29:ud
        ror (8|M0) r26.0<1>:ud r50.0<1;1,0>:ud 29:ud
        ror (8|M0) r27.0<1>:ud r51.0<1;1,0>:ud 29:ud
        shr (8|M0) r72.0<1>:ud r72.0<1;1,0>:ud 4:w
        shr (8|M0) r73.0<1>:ud r73.0<1;1,0>:ud 4:w
        shr (8|M0) r74.0<1>:ud r74.0<1;1,0>:ud 4:w
        shr (8|M0) r75.0<1>:ud r75.0<1;1,0>:ud 4:w
        and (8|M0) r24.0<1>:ud r24.0<1;1,0>:ud 0x10101010:ud {I@7}
        and (8|M0) r25.0<1>:ud r25.0<1;1,0>:ud 0x10101010:ud {I@7}
        and (8|M0) r26.0<1>:ud r26.0<1;1,0>:ud 0x10101010:ud {I@7}
        and (8|M0) r27.0<1>:ud r27.0<1;1,0>:ud 0x10101010:ud {I@7}
        bfn.0xF8 (8|M0) r24.0<1>:ud r72.0<1;0>:ud r28.0<0;0>:ud r24.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r25.0<1>:ud r73.0<1;0>:ud r28.0<0;0>:ud r25.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r26.0<1>:ud r74.0<1;0>:ud r28.0<0;0>:ud r26.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r27.0<1>:ud r75.0<1;0>:ud r28.0<0;0>:ud r27.0<1>:ud {I@4}
        sync.nop null {A@1}
        mov (8|M0) r35.0<4>:ub r24.3<4;1,0>:ub
        mov (8|M0) r39.0<4>:ub r25.3<4;1,0>:ub
        mov (8|M0) r43.0<4>:ub r26.3<4;1,0>:ub
        mov (8|M0) r47.0<4>:ub r27.3<4;1,0>:ub
        mov (8|M0) r34.0<4>:ub r24.2<4;1,0>:ub
        mov (8|M0) r38.0<4>:ub r25.2<4;1,0>:ub
        mov (8|M0) r42.0<4>:ub r26.2<4;1,0>:ub
        mov (8|M0) r46.0<4>:ub r27.2<4;1,0>:ub
        mov (8|M0) r33.0<4>:ub r24.1<4;1,0>:ub
        mov (8|M0) r37.0<4>:ub r25.1<4;1,0>:ub
        mov (8|M0) r41.0<4>:ub r26.1<4;1,0>:ub
        mov (8|M0) r45.0<4>:ub r27.1<4;1,0>:ub
        sync.nop null {A@1}
        mov (8|M0) r35.0<1>:f r35.0<4;1,0>:ub
        mov (8|M0) r39.0<1>:f r39.0<4;1,0>:ub
        mov (8|M0) r43.0<1>:f r43.0<4;1,0>:ub
        mov (8|M0) r47.0<1>:f r47.0<4;1,0>:ub
        mov (8|M0) r34.0<1>:f r34.0<4;1,0>:ub
        mov (8|M0) r38.0<1>:f r38.0<4;1,0>:ub
        mov (8|M0) r42.0<1>:f r42.0<4;1,0>:ub
        mov (8|M0) r46.0<1>:f r46.0<4;1,0>:ub
        mov (8|M0) r33.0<1>:f r33.0<4;1,0>:ub
        mov (8|M0) r37.0<1>:f r37.0<4;1,0>:ub
        mov (8|M0) r41.0<1>:f r41.0<4;1,0>:ub
        mov (8|M0) r45.0<1>:f r45.0<4;1,0>:ub
        mov (8|M0) r32.0<1>:f r24.0<4;1,0>:ub
        mov (8|M0) r36.0<1>:f r25.0<4;1,0>:ub
        mov (8|M0) r40.0<1>:f r26.0<4;1,0>:ub
        mov (8|M0) r44.0<1>:f r27.0<4;1,0>:ub
        mad (8|M0) r35.0<1>:f r23.0<1;0>:f r35.0<1;0>:f r22.0<1>:f {A@1}
        mad (8|M0) r39.0<1>:f r23.0<1;0>:f r39.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r43.0<1>:f r23.0<1;0>:f r43.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r47.0<1>:f r23.0<1;0>:f r47.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r34.0<1>:f r23.0<1;0>:f r34.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r38.0<1>:f r23.0<1;0>:f r38.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r42.0<1>:f r23.0<1;0>:f r42.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r46.0<1>:f r23.0<1;0>:f r46.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r33.0<1>:f r23.0<1;0>:f r33.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r37.0<1>:f r23.0<1;0>:f r37.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r41.0<1>:f r23.0<1;0>:f r41.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r45.0<1>:f r23.0<1;0>:f r45.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r32.0<1>:f r23.0<1;0>:f r32.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r36.0<1>:f r23.0<1;0>:f r36.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r40.0<1>:f r23.0<1;0>:f r40.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r44.0<1>:f r23.0<1;0>:f r44.0<1;0>:f r22.0<1>:f {F@7}
        sync.nop null {A@1}
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r132.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r132.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r133.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r133.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r140.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r140.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r141.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r141.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r132.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r132.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r133.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r133.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r140.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r140.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r141.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r141.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r132.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r132.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r133.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r133.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r140.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r140.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r141.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r141.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r132.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r132.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r133.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r133.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r140.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r140.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r141.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r141.4<0>:f
        add (8|M0) r96.0<1>:f r96.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r97.0<1>:f r97.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r98.0<1>:f r98.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r99.0<1>:f r99.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r104.0<1>:f r104.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r105.0<1>:f r105.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r106.0<1>:f r106.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r107.0<1>:f r107.0<1;1,0>:f acc7.0<1;1,0>:f
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r148.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r148.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r149.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r149.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r148.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r148.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r149.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r149.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r148.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r148.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r149.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r149.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r148.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r148.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r149.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r149.4<0>:f
        add (8|M0) r112.0<1>:f r112.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r113.0<1>:f r113.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r114.0<1>:f r114.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r115.0<1>:f r115.0<1;1,0>:f acc3.0<1;1,0>:f
        ror (8|M0) r24.0<1>:ud r52.0<1;1,0>:ud 29:ud
        ror (8|M0) r25.0<1>:ud r53.0<1;1,0>:ud 29:ud
        ror (8|M0) r26.0<1>:ud r54.0<1;1,0>:ud 29:ud
        ror (8|M0) r27.0<1>:ud r55.0<1;1,0>:ud 29:ud
        shr (8|M0) r76.0<1>:ud r76.0<1;1,0>:ud 4:w
        shr (8|M0) r77.0<1>:ud r77.0<1;1,0>:ud 4:w
        shr (8|M0) r78.0<1>:ud r78.0<1;1,0>:ud 4:w
        shr (8|M0) r79.0<1>:ud r79.0<1;1,0>:ud 4:w
        and (8|M0) r24.0<1>:ud r24.0<1;1,0>:ud 0x10101010:ud {I@7}
        and (8|M0) r25.0<1>:ud r25.0<1;1,0>:ud 0x10101010:ud {I@7}
        and (8|M0) r26.0<1>:ud r26.0<1;1,0>:ud 0x10101010:ud {I@7}
        and (8|M0) r27.0<1>:ud r27.0<1;1,0>:ud 0x10101010:ud {I@7}
        bfn.0xF8 (8|M0) r24.0<1>:ud r76.0<1;0>:ud r28.0<0;0>:ud r24.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r25.0<1>:ud r77.0<1;0>:ud r28.0<0;0>:ud r25.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r26.0<1>:ud r78.0<1;0>:ud r28.0<0;0>:ud r26.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r27.0<1>:ud r79.0<1;0>:ud r28.0<0;0>:ud r27.0<1>:ud {I@4}
        sync.nop null {A@1}
        mov (8|M0) r35.0<4>:ub r24.3<4;1,0>:ub
        mov (8|M0) r39.0<4>:ub r25.3<4;1,0>:ub
        mov (8|M0) r43.0<4>:ub r26.3<4;1,0>:ub
        mov (8|M0) r47.0<4>:ub r27.3<4;1,0>:ub
        mov (8|M0) r34.0<4>:ub r24.2<4;1,0>:ub
        mov (8|M0) r38.0<4>:ub r25.2<4;1,0>:ub
        mov (8|M0) r42.0<4>:ub r26.2<4;1,0>:ub
        mov (8|M0) r46.0<4>:ub r27.2<4;1,0>:ub
        mov (8|M0) r33.0<4>:ub r24.1<4;1,0>:ub
        mov (8|M0) r37.0<4>:ub r25.1<4;1,0>:ub
        mov (8|M0) r41.0<4>:ub r26.1<4;1,0>:ub
        mov (8|M0) r45.0<4>:ub r27.1<4;1,0>:ub
        sync.nop null {A@1}
        mov (8|M0) r35.0<1>:f r35.0<4;1,0>:ub
        mov (8|M0) r39.0<1>:f r39.0<4;1,0>:ub
        mov (8|M0) r43.0<1>:f r43.0<4;1,0>:ub
        mov (8|M0) r47.0<1>:f r47.0<4;1,0>:ub
        mov (8|M0) r34.0<1>:f r34.0<4;1,0>:ub
        mov (8|M0) r38.0<1>:f r38.0<4;1,0>:ub
        mov (8|M0) r42.0<1>:f r42.0<4;1,0>:ub
        mov (8|M0) r46.0<1>:f r46.0<4;1,0>:ub
        mov (8|M0) r33.0<1>:f r33.0<4;1,0>:ub
        mov (8|M0) r37.0<1>:f r37.0<4;1,0>:ub
        mov (8|M0) r41.0<1>:f r41.0<4;1,0>:ub
        mov (8|M0) r45.0<1>:f r45.0<4;1,0>:ub
        mov (8|M0) r32.0<1>:f r24.0<4;1,0>:ub
        mov (8|M0) r36.0<1>:f r25.0<4;1,0>:ub
        mov (8|M0) r40.0<1>:f r26.0<4;1,0>:ub
        mov (8|M0) r44.0<1>:f r27.0<4;1,0>:ub
        mad (8|M0) r35.0<1>:f r23.0<1;0>:f r35.0<1;0>:f r22.0<1>:f {A@1}
        mad (8|M0) r39.0<1>:f r23.0<1;0>:f r39.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r43.0<1>:f r23.0<1;0>:f r43.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r47.0<1>:f r23.0<1;0>:f r47.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r34.0<1>:f r23.0<1;0>:f r34.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r38.0<1>:f r23.0<1;0>:f r38.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r42.0<1>:f r23.0<1;0>:f r42.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r46.0<1>:f r23.0<1;0>:f r46.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r33.0<1>:f r23.0<1;0>:f r33.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r37.0<1>:f r23.0<1;0>:f r37.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r41.0<1>:f r23.0<1;0>:f r41.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r45.0<1>:f r23.0<1;0>:f r45.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r32.0<1>:f r23.0<1;0>:f r32.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r36.0<1>:f r23.0<1;0>:f r36.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r40.0<1>:f r23.0<1;0>:f r40.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r44.0<1>:f r23.0<1;0>:f r44.0<1;0>:f r22.0<1>:f {F@7}
        sync.nop null {A@1}
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r134.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r134.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r135.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r135.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r142.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r142.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r143.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r143.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r134.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r134.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r135.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r135.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r142.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r142.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r143.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r143.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r134.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r134.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r135.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r135.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r142.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r142.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r143.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r143.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r134.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r134.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r135.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r135.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r142.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r142.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r143.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r143.4<0>:f
        add (8|M0) r100.0<1>:f r100.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r101.0<1>:f r101.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r102.0<1>:f r102.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r103.0<1>:f r103.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r108.0<1>:f r108.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r109.0<1>:f r109.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r110.0<1>:f r110.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r111.0<1>:f r111.0<1;1,0>:f acc7.0<1;1,0>:f
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r150.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r150.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r151.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r151.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r150.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r150.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r151.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r151.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r150.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r150.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r151.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r151.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r150.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r150.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r151.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r151.4<0>:f
        add (8|M0) r116.0<1>:f r116.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r117.0<1>:f r117.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r118.0<1>:f r118.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r119.0<1>:f r119.0<1;1,0>:f acc3.0<1;1,0>:f
        sync.allwr ($0,$1,$2)
        sync.nop null {A@1}
(W&~f1.0) jmpi Lhalf1t3
(W)     add (1|M0) r8.0<1>:ud r8.0<0;1,0>:ud 128:ud {$0.src}
(W)     add (1|M0) r9.0<1>:ud r9.0<0;1,0>:ud 128:ud {$1.src}
(W)     add (1|M0) r10.0<1>:ud r10.0<0;1,0>:ud 128:ud {$2.src}
        sync.nop null {A@1}
(W)     send.ugm (1|M0) r132 r8 null:0 a0.0 0x2240E500 {ExBSO,$0}
(W)     send.ugm (1|M0) r140 r9 null:0 a0.0 0x2240E500 {ExBSO,$1}
(W)     send.ugm (1|M0) r148 r10 null:0 a0.0 0x2240E500 {ExBSO,$2}
Lhalf1t3:
        ror (8|M0) r48.0<1>:ud r48.0<1;1,0>:ud 2:ud {A@1}
        ror (8|M0) r49.0<1>:ud r49.0<1;1,0>:ud 2:ud
        ror (8|M0) r50.0<1>:ud r50.0<1;1,0>:ud 2:ud
        ror (8|M0) r51.0<1>:ud r51.0<1;1,0>:ud 2:ud
        ror (8|M0) r52.0<1>:ud r52.0<1;1,0>:ud 2:ud
        ror (8|M0) r53.0<1>:ud r53.0<1;1,0>:ud 2:ud
        ror (8|M0) r54.0<1>:ud r54.0<1;1,0>:ud 2:ud
        ror (8|M0) r55.0<1>:ud r55.0<1;1,0>:ud 2:ud
        shl (8|M0) r24.0<1>:ud r17.0<1;1,0>:ud 16:w
        shl (8|M0) r25.0<1>:ud r19.0<1;1,0>:ud 16:w
        shr (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud 16:w
        shr (8|M0) r17.0<1>:ud r17.0<1;1,0>:ud 16:w
        shr (8|M0) r18.0<1>:ud r18.0<1;1,0>:ud 16:w
        shr (8|M0) r19.0<1>:ud r19.0<1;1,0>:ud 16:w
        sync.nop null {A@1}
        or (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r24.0<1;1,0>:ud
        or (8|M0) r18.0<1>:ud r18.0<1;1,0>:ud r25.0<1;1,0>:ud
(W)     add (1|M0) r3.4<1>:ud r3.4<0;1,0>:ud 1:ud
        sync.nop null {A@1}
(W&f1.0) jmpi Lpanelt3
        add (8|M0) r32.0<1>:f r96.0<1;1,0>:f r100.0<1;1,0>:f
        add (8|M0) r33.0<1>:f r97.0<1;1,0>:f r101.0<1;1,0>:f
        add (8|M0) r34.0<1>:f r98.0<1;1,0>:f r102.0<1;1,0>:f
        add (8|M0) r35.0<1>:f r99.0<1;1,0>:f r103.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r36.0<1>:f r32.0<1;1,0>:f r34.0<1;1,0>:f
        add (8|M0) r37.0<1>:f r33.0<1;1,0>:f r35.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r40.0<1>:f r36.0<1;1,0>:f r37.0<1;1,0>:f
        add (8|M0) r32.0<1>:f r104.0<1;1,0>:f r108.0<1;1,0>:f
        add (8|M0) r33.0<1>:f r105.0<1;1,0>:f r109.0<1;1,0>:f
        add (8|M0) r34.0<1>:f r106.0<1;1,0>:f r110.0<1;1,0>:f
        add (8|M0) r35.0<1>:f r107.0<1;1,0>:f r111.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r36.0<1>:f r32.0<1;1,0>:f r34.0<1;1,0>:f
        add (8|M0) r37.0<1>:f r33.0<1;1,0>:f r35.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r41.0<1>:f r36.0<1;1,0>:f r37.0<1;1,0>:f
        add (8|M0) r32.0<1>:f r112.0<1;1,0>:f r116.0<1;1,0>:f
        add (8|M0) r33.0<1>:f r113.0<1;1,0>:f r117.0<1;1,0>:f
        add (8|M0) r34.0<1>:f r114.0<1;1,0>:f r118.0<1;1,0>:f
        add (8|M0) r35.0<1>:f r115.0<1;1,0>:f r119.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r36.0<1>:f r32.0<1;1,0>:f r34.0<1;1,0>:f
        add (8|M0) r37.0<1>:f r33.0<1;1,0>:f r35.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r42.0<1>:f r36.0<1;1,0>:f r37.0<1;1,0>:f
        sync.nop null {A@1}
// Rows below the split go to y, the others to z.
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r3.1<0;1,0>:ud r2.2<0;1,0>:ud
        sync.nop null {A@1}
(W&f0.0) sel (1|M0) r29.0<1>:ud r1.4<0;1,0>:ud r1.6<0;1,0>:ud
(W&f0.0) sel (1|M0) r29.1<1>:ud r1.5<0;1,0>:ud r1.7<0;1,0>:ud
(W)     mov (1|M0) r29.2<1>:ud r2.2<0;1,0>:ud
        sync.nop null {A@1}
(W&f0.0) mov (1|M0) r29.2<1>:ud 0:ud
(W)     add (1|M0) r29.3<1>:ud r2.1<0;1,0>:ud -r2.2<0;1,0>:ud
        sync.nop null {A@1}
(W&f0.0) mov (1|M0) r29.3<1>:ud r2.2<0;1,0>:ud
(W)     add (1|M0) r29.2<1>:ud r3.1<0;1,0>:ud -r29.2<0;1,0>:ud
        sync.nop null {A@1}
(W)     shl (1|M0) r29.2<1>:ud r29.2<0;1,0>:ud 2:w
(W)     shl (1|M0) r29.3<1>:ud r29.3<0;1,0>:ud 2:w
        sync.nop null {A@1}
(W)     addc (1|M0) r8.0<1>:ud r29.0<0;1,0>:ud r29.2<0;1,0>:ud {AccWrEn}
        sync.nop null {A@1}
(W)     mov (1|M0) r30.0<1>:ud acc0.0<0;1,0>:ud
        sync.nop null {A@1}
(W)     add (1|M0) r8.1<1>:ud r30.0<0;1,0>:ud r29.1<0;1,0>:ud
(W)     add (1|M0) r29.2<1>:ud r29.2<0;1,0>:ud r29.3<0;1,0>:ud
        sync.nop null {A@1}
(W)     send.ugm (1|M0) null r8 r40:1 0x0 0x0200C584 {$0}
(W)     addc (1|M0) r9.0<1>:ud r29.0<0;1,0>:ud r29.2<0;1,0>:ud {AccWrEn}
        sync.nop null {A@1}
(W)     mov (1|M0) r30.0<1>:ud acc0.0<0;1,0>:ud
        sync.nop null {A@1}
(W)     add (1|M0) r9.1<1>:ud r30.0<0;1,0>:ud r29.1<0;1,0>:ud
(W)     add (1|M0) r29.2<1>:ud r29.2<0;1,0>:ud r29.3<0;1,0>:ud
        sync.nop null {A@1}
(W)     send.ugm (1|M0) null r9 r41:1 0x0 0x0200C584 {$1}
(W)     addc (1|M0) r10.0<1>:ud r29.0<0;1,0>:ud r29.2<0;1,0>:ud {AccWrEn}
        sync.nop null {A@1}
(W)     mov (1|M0) r30.0<1>:ud acc0.0<0;1,0>:ud
        sync.nop null {A@1}
(W)     add (1|M0) r10.1<1>:ud r30.0<0;1,0>:ud r29.1<0;1,0>:ud
(W)     add (1|M0) r29.2<1>:ud r29.2<0;1,0>:ud r29.3<0;1,0>:ud
        sync.nop null {A@1}
(W)     send.ugm (1|M0) null r10 r42:1 0x0 0x0200C584 {$2}
(W)     jmpi Lend
Ltokens2:
(W)     add (1|M0) r8.0<1>:ud r4.0<0;1,0>:ud 0:ud
(W)     add (1|M0) r9.0<1>:ud r4.0<0;1,0>:ud 8192:ud
(W)     mov (1|M0) r28.0<1>:ud 0x0F0F0F0F:ud
(W)     mov (1|M0) r3.4<1>:ud 0:ud
(W)     mov (1|M0) r3.6<1>:ud r5.0<0;1,0>:ud
(W)     mov (8|M0) r30.0<1>:uw 0x76543210:v
        sync.nop null {A@1}
(W)     shl (8|M0) r5.0<1>:ud r30.0<1;1,0>:uw 4:w
(W)     shl (8|M0) r6.0<1>:ud r30.0<1;1,0>:uw 5:w
        sync.nop null {A@1}
(W)     add (8|M0) r5.0<1>:ud r5.0<1;1,0>:ud r3.6<0;1,0>:ud
(W)     add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud r3.6<0;1,0>:ud
        sync.nop null {A@1}
(W)     add (8|M0) r7.0<1>:ud r6.0<1;1,0>:ud 384:ud
(W)     add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud 128:ud
        sync.nop null {A@1}
        send.ugm (8|M0) r64 r5 null:0 a0.2 0x22403500 {ExBSO,$8}
        send.ugm (8|M0) r56 r6 null:0 a0.2 0x22804500 {ExBSO,$9}
        send.ugm (8|M0) r80 r7 null:0 a0.2 0x22804500 {ExBSO,$10}
(W)     send.ugm (1|M0) r128 r8 null:0 a0.0 0x2240E500 {ExBSO,$0}
(W)     send.ugm (1|M0) r136 r9 null:0 a0.0 0x2240E500 {ExBSO,$1}
(W)     add (1|M0) r8.0<1>:ud r8.0<0;1,0>:ud 128:ud {$0.src}
(W)     add (1|M0) r9.0<1>:ud r9.0<0;1,0>:ud 128:ud {$1.src}
        sync.nop null {A@1}
        mov (8|M0) r96.0<1>:f 0.0:f
        mov (8|M0) r97.0<1>:f 0.0:f
        mov (8|M0) r98.0<1>:f 0.0:f
        mov (8|M0) r99.0<1>:f 0.0:f
        mov (8|M0) r100.0<1>:f 0.0:f
        mov (8|M0) r101.0<1>:f 0.0:f
        mov (8|M0) r102.0<1>:f 0.0:f
        mov (8|M0) r103.0<1>:f 0.0:f
        mov (8|M0) r104.0<1>:f 0.0:f
        mov (8|M0) r105.0<1>:f 0.0:f
        mov (8|M0) r106.0<1>:f 0.0:f
        mov (8|M0) r107.0<1>:f 0.0:f
        mov (8|M0) r108.0<1>:f 0.0:f
        mov (8|M0) r109.0<1>:f 0.0:f
        mov (8|M0) r110.0<1>:f 0.0:f
        mov (8|M0) r111.0<1>:f 0.0:f
        sync.allwr ($0,$1)
(W)     send.ugm (1|M0) r132 r8 null:0 a0.0 0x2240E500 {ExBSO,$0}
(W)     send.ugm (1|M0) r140 r9 null:0 a0.0 0x2240E500 {ExBSO,$1}
Lpanelt2:
(W)     and (1|M0) r3.5<1>:ud r3.4<0;1,0>:ud 3:ud
        sync.nop null {A@1}
(W)     cmp (1|M0) (ne)f0.0 null<1>:ud r3.5<0;1,0>:ud 0:ud
        sync.nop null {A@1}
(W&f0.0) jmpi Lscaledt2
        sync.allwr ($8,$9)
        mov (8|M0) r20.0<1>:f r64.0<2;1,0>:hf
        shr (8|M0) r21.0<1>:ud r64.0<1;1,0>:ud 16:uw
        sync.nop null {A@1}
        mov (8|M0) r21.0<1>:f -r21.0<2;1,0>:hf
        and (8|M0) r16.0<1>:ud r65.0<1;1,0>:ud 0x3F3F3F3F:ud
        and (8|M0) r18.0<1>:ud r66.0<1;1,0>:ud 0x3F3F3F3F:ud
        shr (8|M0) r17.0<1>:ud r65.0<1;1,0>:ud 2:w
        shr (8|M0) r19.0<1>:ud r66.0<1;1,0>:ud 2:w
        shr (8|M0) r24.0<1>:ud r67.0<1;1,0>:ud 4:w
        sync.nop null {A@1}
        and (8|M0) r17.0<1>:ud r17.0<1;1,0>:ud 0x30303030:ud
        and (8|M0) r19.0<1>:ud r19.0<1;1,0>:ud 0x30303030:ud
        sync.nop null {A@1}
        bfn.0xF8 (8|M0) r17.0<1>:ud r67.0<1;0>:ud r28.0<0;0>:ud r17.0<1>:ud
        bfn.0xF8 (8|M0) r19.0<1>:ud r24.0<1;0>:ud r28.0<0;0>:ud r19.0<1>:ud
        mov (8|M0) r48.0<1>:ud r56.0<1;1,0>:ud
        mov (8|M0) r49.0<1>:ud r57.0<1;1,0>:ud
        mov (8|M0) r50.0<1>:ud r58.0<1;1,0>:ud
        mov (8|M0) r51.0<1>:ud r59.0<1;1,0>:ud
        mov (8|M0) r52.0<1>:ud r60.0<1;1,0>:ud
        mov (8|M0) r53.0<1>:ud r61.0<1;1,0>:ud
        mov (8|M0) r54.0<1>:ud r62.0<1;1,0>:ud
        mov (8|M0) r55.0<1>:ud r63.0<1;1,0>:ud
(W)     cmp (1|M0) (ge)f0.0 null<1>:ud r3.4<0;1,0>:ud 28:ud
        sync.nop null {A@1}
(W&f0.0) jmpi Lscaledt2
(W)     add (8|M0) r5.0<1>:ud r5.0<1;1,0>:ud 1408:ud {$8.src}
(W)     add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud 1408:ud {$9.src}
        sync.nop null {A@1}
        send.ugm (8|M0) r64 r5 null:0 a0.2 0x22403500 {ExBSO,$8}
        send.ugm (8|M0) r56 r6 null:0 a0.2 0x22804500 {ExBSO,$9}
Lscaledt2:
        sync.nop null {A@1}
        sync.nop null {$10.dst}
        mov (8|M0) r72.0<1>:ud r80.0<1;1,0>:ud
        mov (8|M0) r73.0<1>:ud r81.0<1;1,0>:ud
        mov (8|M0) r74.0<1>:ud r82.0<1;1,0>:ud
        mov (8|M0) r75.0<1>:ud r83.0<1;1,0>:ud
        mov (8|M0) r76.0<1>:ud r84.0<1;1,0>:ud
        mov (8|M0) r77.0<1>:ud r85.0<1;1,0>:ud
        mov (8|M0) r78.0<1>:ud r86.0<1;1,0>:ud
        mov (8|M0) r79.0<1>:ud r87.0<1;1,0>:ud
(W)     cmp (1|M0) (lt)f1.0 null<1>:ud r3.4<0;1,0>:ud 31:ud
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r3.5<0;1,0>:ud 3:ud
        sync.nop null {A@1}
(W&~f1.0) jmpi Lloadedt2
(W)     add (8|M0) r7.0<1>:ud r7.0<1;1,0>:ud 256:ud
        sync.nop null {A@1}
(W)     mov (1|M0) r3.6<1>:ud 0:ud
        sync.nop null {A@1}
(W&f0.0) mov (1|M0) r3.6<1>:ud 384:ud
        sync.nop null {A@1}
(W)     add (8|M0) r7.0<1>:ud r7.0<1;1,0>:ud r3.6<0;1,0>:ud
        sync.nop null {A@1}
        send.ugm (8|M0) r80 r7 null:0 a0.2 0x22804500 {ExBSO,$10}
Lloadedt2:
        mov (8|M0) r22.0<4>:ub r16.0<4;1,0>:ub {A@1}
        mov (8|M0) r23.0<4>:ub r18.0<4;1,0>:ub
        sync.nop null {A@1}
        mov (8|M0) r22.0<1>:f r22.0<4;1,0>:ub
        mov (8|M0) r23.0<1>:f r23.0<4;1,0>:ub
        sync.nop null {A@1}
        mul (8|M0) r22.0<1>:f r20.0<1;1,0>:f r22.0<1;1,0>:f
        mul (8|M0) r23.0<1>:f r21.0<1;1,0>:f r23.0<1;1,0>:f
        ror (8|M0) r24.0<1>:ud r48.0<1;1,0>:ud 28:ud
        ror (8|M0) r25.0<1>:ud r49.0<1;1,0>:ud 28:ud
        ror (8|M0) r26.0<1>:ud r50.0<1;1,0>:ud 28:ud
        ror (8|M0) r27.0<1>:ud r51.0<1;1,0>:ud 28:ud
        and (8|M0) r24.0<1>:ud r24.0<1;1,0>:ud 0x10101010:ud {I@4}
        and (8|M0) r25.0<1>:ud r25.0<1;1,0>:ud 0x10101010:ud {I@4}
        and (8|M0) r26.0<1>:ud r26.0<1;1,0>:ud 0x10101010:ud {I@4}
        and (8|M0) r27.0<1>:ud r27.0<1;1,0>:ud 0x10101010:ud {I@4}
        bfn.0xF8 (8|M0) r24.0<1>:ud r72.0<1;0>:ud r28.0<0;0>:ud r24.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r25.0<1>:ud r73.0<1;0>:ud r28.0<0;0>:ud r25.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r26.0<1>:ud r74.0<1;0>:ud r28.0<0;0>:ud r26.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r27.0<1>:ud r75.0<1;0>:ud r28.0<0;0>:ud r27.0<1>:ud {I@4}
        sync.nop null {A@1}
        mov (8|M0) r35.0<4>:ub r24.3<4;1,0>:ub
        mov (8|M0) r39.0<4>:ub r25.3<4;1,0>:ub
        mov (8|M0) r43.0<4>:ub r26.3<4;1,0>:ub
        mov (8|M0) r47.0<4>:ub r27.3<4;1,0>:ub
        mov (8|M0) r34.0<4>:ub r24.2<4;1,0>:ub
        mov (8|M0) r38.0<4>:ub r25.2<4;1,0>:ub
        mov (8|M0) r42.0<4>:ub r26.2<4;1,0>:ub
        mov (8|M0) r46.0<4>:ub r27.2<4;1,0>:ub
        mov (8|M0) r33.0<4>:ub r24.1<4;1,0>:ub
        mov (8|M0) r37.0<4>:ub r25.1<4;1,0>:ub
        mov (8|M0) r41.0<4>:ub r26.1<4;1,0>:ub
        mov (8|M0) r45.0<4>:ub r27.1<4;1,0>:ub
        sync.nop null {A@1}
        mov (8|M0) r35.0<1>:f r35.0<4;1,0>:ub
        mov (8|M0) r39.0<1>:f r39.0<4;1,0>:ub
        mov (8|M0) r43.0<1>:f r43.0<4;1,0>:ub
        mov (8|M0) r47.0<1>:f r47.0<4;1,0>:ub
        mov (8|M0) r34.0<1>:f r34.0<4;1,0>:ub
        mov (8|M0) r38.0<1>:f r38.0<4;1,0>:ub
        mov (8|M0) r42.0<1>:f r42.0<4;1,0>:ub
        mov (8|M0) r46.0<1>:f r46.0<4;1,0>:ub
        mov (8|M0) r33.0<1>:f r33.0<4;1,0>:ub
        mov (8|M0) r37.0<1>:f r37.0<4;1,0>:ub
        mov (8|M0) r41.0<1>:f r41.0<4;1,0>:ub
        mov (8|M0) r45.0<1>:f r45.0<4;1,0>:ub
        mov (8|M0) r32.0<1>:f r24.0<4;1,0>:ub
        mov (8|M0) r36.0<1>:f r25.0<4;1,0>:ub
        mov (8|M0) r40.0<1>:f r26.0<4;1,0>:ub
        mov (8|M0) r44.0<1>:f r27.0<4;1,0>:ub
        mad (8|M0) r35.0<1>:f r23.0<1;0>:f r35.0<1;0>:f r22.0<1>:f {A@1}
        mad (8|M0) r39.0<1>:f r23.0<1;0>:f r39.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r43.0<1>:f r23.0<1;0>:f r43.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r47.0<1>:f r23.0<1;0>:f r47.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r34.0<1>:f r23.0<1;0>:f r34.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r38.0<1>:f r23.0<1;0>:f r38.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r42.0<1>:f r23.0<1;0>:f r42.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r46.0<1>:f r23.0<1;0>:f r46.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r33.0<1>:f r23.0<1;0>:f r33.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r37.0<1>:f r23.0<1;0>:f r37.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r41.0<1>:f r23.0<1;0>:f r41.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r45.0<1>:f r23.0<1;0>:f r45.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r32.0<1>:f r23.0<1;0>:f r32.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r36.0<1>:f r23.0<1;0>:f r36.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r40.0<1>:f r23.0<1;0>:f r40.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r44.0<1>:f r23.0<1;0>:f r44.0<1;0>:f r22.0<1>:f {F@7}
        sync.nop null {A@1}
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r128.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r128.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r129.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r129.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r136.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r136.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r137.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r137.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r128.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r128.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r129.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r129.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r136.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r136.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r137.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r137.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r128.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r128.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r129.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r129.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r136.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r136.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r137.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r137.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r128.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r128.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r129.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r129.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r136.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r136.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r137.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r137.4<0>:f
        add (8|M0) r96.0<1>:f r96.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r97.0<1>:f r97.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r98.0<1>:f r98.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r99.0<1>:f r99.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r104.0<1>:f r104.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r105.0<1>:f r105.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r106.0<1>:f r106.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r107.0<1>:f r107.0<1;1,0>:f acc7.0<1;1,0>:f
        ror (8|M0) r24.0<1>:ud r52.0<1;1,0>:ud 28:ud
        ror (8|M0) r25.0<1>:ud r53.0<1;1,0>:ud 28:ud
        ror (8|M0) r26.0<1>:ud r54.0<1;1,0>:ud 28:ud
        ror (8|M0) r27.0<1>:ud r55.0<1;1,0>:ud 28:ud
        and (8|M0) r24.0<1>:ud r24.0<1;1,0>:ud 0x10101010:ud {I@4}
        and (8|M0) r25.0<1>:ud r25.0<1;1,0>:ud 0x10101010:ud {I@4}
        and (8|M0) r26.0<1>:ud r26.0<1;1,0>:ud 0x10101010:ud {I@4}
        and (8|M0) r27.0<1>:ud r27.0<1;1,0>:ud 0x10101010:ud {I@4}
        bfn.0xF8 (8|M0) r24.0<1>:ud r76.0<1;0>:ud r28.0<0;0>:ud r24.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r25.0<1>:ud r77.0<1;0>:ud r28.0<0;0>:ud r25.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r26.0<1>:ud r78.0<1;0>:ud r28.0<0;0>:ud r26.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r27.0<1>:ud r79.0<1;0>:ud r28.0<0;0>:ud r27.0<1>:ud {I@4}
        sync.nop null {A@1}
        mov (8|M0) r35.0<4>:ub r24.3<4;1,0>:ub
        mov (8|M0) r39.0<4>:ub r25.3<4;1,0>:ub
        mov (8|M0) r43.0<4>:ub r26.3<4;1,0>:ub
        mov (8|M0) r47.0<4>:ub r27.3<4;1,0>:ub
        mov (8|M0) r34.0<4>:ub r24.2<4;1,0>:ub
        mov (8|M0) r38.0<4>:ub r25.2<4;1,0>:ub
        mov (8|M0) r42.0<4>:ub r26.2<4;1,0>:ub
        mov (8|M0) r46.0<4>:ub r27.2<4;1,0>:ub
        mov (8|M0) r33.0<4>:ub r24.1<4;1,0>:ub
        mov (8|M0) r37.0<4>:ub r25.1<4;1,0>:ub
        mov (8|M0) r41.0<4>:ub r26.1<4;1,0>:ub
        mov (8|M0) r45.0<4>:ub r27.1<4;1,0>:ub
        sync.nop null {A@1}
        mov (8|M0) r35.0<1>:f r35.0<4;1,0>:ub
        mov (8|M0) r39.0<1>:f r39.0<4;1,0>:ub
        mov (8|M0) r43.0<1>:f r43.0<4;1,0>:ub
        mov (8|M0) r47.0<1>:f r47.0<4;1,0>:ub
        mov (8|M0) r34.0<1>:f r34.0<4;1,0>:ub
        mov (8|M0) r38.0<1>:f r38.0<4;1,0>:ub
        mov (8|M0) r42.0<1>:f r42.0<4;1,0>:ub
        mov (8|M0) r46.0<1>:f r46.0<4;1,0>:ub
        mov (8|M0) r33.0<1>:f r33.0<4;1,0>:ub
        mov (8|M0) r37.0<1>:f r37.0<4;1,0>:ub
        mov (8|M0) r41.0<1>:f r41.0<4;1,0>:ub
        mov (8|M0) r45.0<1>:f r45.0<4;1,0>:ub
        mov (8|M0) r32.0<1>:f r24.0<4;1,0>:ub
        mov (8|M0) r36.0<1>:f r25.0<4;1,0>:ub
        mov (8|M0) r40.0<1>:f r26.0<4;1,0>:ub
        mov (8|M0) r44.0<1>:f r27.0<4;1,0>:ub
        mad (8|M0) r35.0<1>:f r23.0<1;0>:f r35.0<1;0>:f r22.0<1>:f {A@1}
        mad (8|M0) r39.0<1>:f r23.0<1;0>:f r39.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r43.0<1>:f r23.0<1;0>:f r43.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r47.0<1>:f r23.0<1;0>:f r47.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r34.0<1>:f r23.0<1;0>:f r34.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r38.0<1>:f r23.0<1;0>:f r38.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r42.0<1>:f r23.0<1;0>:f r42.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r46.0<1>:f r23.0<1;0>:f r46.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r33.0<1>:f r23.0<1;0>:f r33.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r37.0<1>:f r23.0<1;0>:f r37.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r41.0<1>:f r23.0<1;0>:f r41.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r45.0<1>:f r23.0<1;0>:f r45.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r32.0<1>:f r23.0<1;0>:f r32.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r36.0<1>:f r23.0<1;0>:f r36.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r40.0<1>:f r23.0<1;0>:f r40.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r44.0<1>:f r23.0<1;0>:f r44.0<1;0>:f r22.0<1>:f {F@7}
        sync.nop null {A@1}
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r130.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r130.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r131.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r131.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r138.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r138.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r139.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r139.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r130.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r130.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r131.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r131.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r138.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r138.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r139.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r139.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r130.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r130.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r131.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r131.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r138.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r138.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r139.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r139.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r130.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r130.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r131.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r131.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r138.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r138.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r139.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r139.4<0>:f
        add (8|M0) r100.0<1>:f r100.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r101.0<1>:f r101.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r102.0<1>:f r102.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r103.0<1>:f r103.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r108.0<1>:f r108.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r109.0<1>:f r109.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r110.0<1>:f r110.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r111.0<1>:f r111.0<1;1,0>:f acc7.0<1;1,0>:f
        sync.allwr ($0,$1)
        sync.nop null {A@1}
(W&~f1.0) jmpi Lhalf0t2
(W)     add (1|M0) r8.0<1>:ud r8.0<0;1,0>:ud 128:ud {$0.src}
(W)     add (1|M0) r9.0<1>:ud r9.0<0;1,0>:ud 128:ud {$1.src}
        sync.nop null {A@1}
(W)     send.ugm (1|M0) r128 r8 null:0 a0.0 0x2240E500 {ExBSO,$0}
(W)     send.ugm (1|M0) r136 r9 null:0 a0.0 0x2240E500 {ExBSO,$1}
Lhalf0t2:
        mov (8|M0) r22.0<4>:ub r16.1<4;1,0>:ub {A@1}
        mov (8|M0) r23.0<4>:ub r18.1<4;1,0>:ub
        sync.nop null {A@1}
        mov (8|M0) r22.0<1>:f r22.0<4;1,0>:ub
        mov (8|M0) r23.0<1>:f r23.0<4;1,0>:ub
        sync.nop null {A@1}
        mul (8|M0) r22.0<1>:f r20.0<1;1,0>:f r22.0<1;1,0>:f
        mul (8|M0) r23.0<1>:f r21.0<1;1,0>:f r23.0<1;1,0>:f
        ror (8|M0) r24.0<1>:ud r48.0<1;1,0>:ud 29:ud
        ror (8|M0) r25.0<1>:ud r49.0<1;1,0>:ud 29:ud
        ror (8|M0) r26.0<1>:ud r50.0<1;1,0>:ud 29:ud
        ror (8|M0) r27.0<1>:ud r51.0<1;1,0>:ud 29:ud
        shr (8|M0) r72.0<1>:ud r72.0<1;1,0>:ud 4:w
        shr (8|M0) r73.0<1>:ud r73.0<1;1,0>:ud 4:w
        shr (8|M0) r74.0<1>:ud r74.0<1;1,0>:ud 4:w
        shr (8|M0) r75.0<1>:ud r75.0<1;1,0>:ud 4:w
        and (8|M0) r24.0<1>:ud r24.0<1;1,0>:ud 0x10101010:ud {I@7}
        and (8|M0) r25.0<1>:ud r25.0<1;1,0>:ud 0x10101010:ud {I@7}
        and (8|M0) r26.0<1>:ud r26.0<1;1,0>:ud 0x10101010:ud {I@7}
        and (8|M0) r27.0<1>:ud r27.0<1;1,0>:ud 0x10101010:ud {I@7}
        bfn.0xF8 (8|M0) r24.0<1>:ud r72.0<1;0>:ud r28.0<0;0>:ud r24.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r25.0<1>:ud r73.0<1;0>:ud r28.0<0;0>:ud r25.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r26.0<1>:ud r74.0<1;0>:ud r28.0<0;0>:ud r26.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r27.0<1>:ud r75.0<1;0>:ud r28.0<0;0>:ud r27.0<1>:ud {I@4}
        sync.nop null {A@1}
        mov (8|M0) r35.0<4>:ub r24.3<4;1,0>:ub
        mov (8|M0) r39.0<4>:ub r25.3<4;1,0>:ub
        mov (8|M0) r43.0<4>:ub r26.3<4;1,0>:ub
        mov (8|M0) r47.0<4>:ub r27.3<4;1,0>:ub
        mov (8|M0) r34.0<4>:ub r24.2<4;1,0>:ub
        mov (8|M0) r38.0<4>:ub r25.2<4;1,0>:ub
        mov (8|M0) r42.0<4>:ub r26.2<4;1,0>:ub
        mov (8|M0) r46.0<4>:ub r27.2<4;1,0>:ub
        mov (8|M0) r33.0<4>:ub r24.1<4;1,0>:ub
        mov (8|M0) r37.0<4>:ub r25.1<4;1,0>:ub
        mov (8|M0) r41.0<4>:ub r26.1<4;1,0>:ub
        mov (8|M0) r45.0<4>:ub r27.1<4;1,0>:ub
        sync.nop null {A@1}
        mov (8|M0) r35.0<1>:f r35.0<4;1,0>:ub
        mov (8|M0) r39.0<1>:f r39.0<4;1,0>:ub
        mov (8|M0) r43.0<1>:f r43.0<4;1,0>:ub
        mov (8|M0) r47.0<1>:f r47.0<4;1,0>:ub
        mov (8|M0) r34.0<1>:f r34.0<4;1,0>:ub
        mov (8|M0) r38.0<1>:f r38.0<4;1,0>:ub
        mov (8|M0) r42.0<1>:f r42.0<4;1,0>:ub
        mov (8|M0) r46.0<1>:f r46.0<4;1,0>:ub
        mov (8|M0) r33.0<1>:f r33.0<4;1,0>:ub
        mov (8|M0) r37.0<1>:f r37.0<4;1,0>:ub
        mov (8|M0) r41.0<1>:f r41.0<4;1,0>:ub
        mov (8|M0) r45.0<1>:f r45.0<4;1,0>:ub
        mov (8|M0) r32.0<1>:f r24.0<4;1,0>:ub
        mov (8|M0) r36.0<1>:f r25.0<4;1,0>:ub
        mov (8|M0) r40.0<1>:f r26.0<4;1,0>:ub
        mov (8|M0) r44.0<1>:f r27.0<4;1,0>:ub
        mad (8|M0) r35.0<1>:f r23.0<1;0>:f r35.0<1;0>:f r22.0<1>:f {A@1}
        mad (8|M0) r39.0<1>:f r23.0<1;0>:f r39.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r43.0<1>:f r23.0<1;0>:f r43.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r47.0<1>:f r23.0<1;0>:f r47.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r34.0<1>:f r23.0<1;0>:f r34.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r38.0<1>:f r23.0<1;0>:f r38.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r42.0<1>:f r23.0<1;0>:f r42.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r46.0<1>:f r23.0<1;0>:f r46.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r33.0<1>:f r23.0<1;0>:f r33.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r37.0<1>:f r23.0<1;0>:f r37.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r41.0<1>:f r23.0<1;0>:f r41.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r45.0<1>:f r23.0<1;0>:f r45.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r32.0<1>:f r23.0<1;0>:f r32.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r36.0<1>:f r23.0<1;0>:f r36.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r40.0<1>:f r23.0<1;0>:f r40.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r44.0<1>:f r23.0<1;0>:f r44.0<1;0>:f r22.0<1>:f {F@7}
        sync.nop null {A@1}
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r132.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r132.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r133.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r133.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r140.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r140.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r141.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r141.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r132.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r132.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r133.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r133.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r140.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r140.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r141.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r141.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r132.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r132.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r133.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r133.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r140.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r140.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r141.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r141.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r132.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r132.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r133.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r133.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r140.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r140.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r141.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r141.4<0>:f
        add (8|M0) r96.0<1>:f r96.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r97.0<1>:f r97.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r98.0<1>:f r98.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r99.0<1>:f r99.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r104.0<1>:f r104.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r105.0<1>:f r105.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r106.0<1>:f r106.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r107.0<1>:f r107.0<1;1,0>:f acc7.0<1;1,0>:f
        ror (8|M0) r24.0<1>:ud r52.0<1;1,0>:ud 29:ud
        ror (8|M0) r25.0<1>:ud r53.0<1;1,0>:ud 29:ud
        ror (8|M0) r26.0<1>:ud r54.0<1;1,0>:ud 29:ud
        ror (8|M0) r27.0<1>:ud r55.0<1;1,0>:ud 29:ud
        shr (8|M0) r76.0<1>:ud r76.0<1;1,0>:ud 4:w
        shr (8|M0) r77.0<1>:ud r77.0<1;1,0>:ud 4:w
        shr (8|M0) r78.0<1>:ud r78.0<1;1,0>:ud 4:w
        shr (8|M0) r79.0<1>:ud r79.0<1;1,0>:ud 4:w
        and (8|M0) r24.0<1>:ud r24.0<1;1,0>:ud 0x10101010:ud {I@7}
        and (8|M0) r25.0<1>:ud r25.0<1;1,0>:ud 0x10101010:ud {I@7}
        and (8|M0) r26.0<1>:ud r26.0<1;1,0>:ud 0x10101010:ud {I@7}
        and (8|M0) r27.0<1>:ud r27.0<1;1,0>:ud 0x10101010:ud {I@7}
        bfn.0xF8 (8|M0) r24.0<1>:ud r76.0<1;0>:ud r28.0<0;0>:ud r24.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r25.0<1>:ud r77.0<1;0>:ud r28.0<0;0>:ud r25.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r26.0<1>:ud r78.0<1;0>:ud r28.0<0;0>:ud r26.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r27.0<1>:ud r79.0<1;0>:ud r28.0<0;0>:ud r27.0<1>:ud {I@4}
        sync.nop null {A@1}
        mov (8|M0) r35.0<4>:ub r24.3<4;1,0>:ub
        mov (8|M0) r39.0<4>:ub r25.3<4;1,0>:ub
        mov (8|M0) r43.0<4>:ub r26.3<4;1,0>:ub
        mov (8|M0) r47.0<4>:ub r27.3<4;1,0>:ub
        mov (8|M0) r34.0<4>:ub r24.2<4;1,0>:ub
        mov (8|M0) r38.0<4>:ub r25.2<4;1,0>:ub
        mov (8|M0) r42.0<4>:ub r26.2<4;1,0>:ub
        mov (8|M0) r46.0<4>:ub r27.2<4;1,0>:ub
        mov (8|M0) r33.0<4>:ub r24.1<4;1,0>:ub
        mov (8|M0) r37.0<4>:ub r25.1<4;1,0>:ub
        mov (8|M0) r41.0<4>:ub r26.1<4;1,0>:ub
        mov (8|M0) r45.0<4>:ub r27.1<4;1,0>:ub
        sync.nop null {A@1}
        mov (8|M0) r35.0<1>:f r35.0<4;1,0>:ub
        mov (8|M0) r39.0<1>:f r39.0<4;1,0>:ub
        mov (8|M0) r43.0<1>:f r43.0<4;1,0>:ub
        mov (8|M0) r47.0<1>:f r47.0<4;1,0>:ub
        mov (8|M0) r34.0<1>:f r34.0<4;1,0>:ub
        mov (8|M0) r38.0<1>:f r38.0<4;1,0>:ub
        mov (8|M0) r42.0<1>:f r42.0<4;1,0>:ub
        mov (8|M0) r46.0<1>:f r46.0<4;1,0>:ub
        mov (8|M0) r33.0<1>:f r33.0<4;1,0>:ub
        mov (8|M0) r37.0<1>:f r37.0<4;1,0>:ub
        mov (8|M0) r41.0<1>:f r41.0<4;1,0>:ub
        mov (8|M0) r45.0<1>:f r45.0<4;1,0>:ub
        mov (8|M0) r32.0<1>:f r24.0<4;1,0>:ub
        mov (8|M0) r36.0<1>:f r25.0<4;1,0>:ub
        mov (8|M0) r40.0<1>:f r26.0<4;1,0>:ub
        mov (8|M0) r44.0<1>:f r27.0<4;1,0>:ub
        mad (8|M0) r35.0<1>:f r23.0<1;0>:f r35.0<1;0>:f r22.0<1>:f {A@1}
        mad (8|M0) r39.0<1>:f r23.0<1;0>:f r39.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r43.0<1>:f r23.0<1;0>:f r43.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r47.0<1>:f r23.0<1;0>:f r47.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r34.0<1>:f r23.0<1;0>:f r34.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r38.0<1>:f r23.0<1;0>:f r38.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r42.0<1>:f r23.0<1;0>:f r42.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r46.0<1>:f r23.0<1;0>:f r46.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r33.0<1>:f r23.0<1;0>:f r33.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r37.0<1>:f r23.0<1;0>:f r37.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r41.0<1>:f r23.0<1;0>:f r41.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r45.0<1>:f r23.0<1;0>:f r45.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r32.0<1>:f r23.0<1;0>:f r32.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r36.0<1>:f r23.0<1;0>:f r36.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r40.0<1>:f r23.0<1;0>:f r40.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r44.0<1>:f r23.0<1;0>:f r44.0<1;0>:f r22.0<1>:f {F@7}
        sync.nop null {A@1}
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r134.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r134.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r135.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r135.7<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r35.0<1;1,0>:f r142.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r39.0<1;1,0>:f r142.7<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r43.0<1;1,0>:f r143.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r143.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r134.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r134.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r135.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r135.6<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r34.0<1;0>:f r142.2<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r38.0<1;0>:f r142.6<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r42.0<1;0>:f r143.2<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r46.0<1;0>:f r143.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r134.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r134.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r135.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r135.5<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r33.0<1;0>:f r142.1<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r37.0<1;0>:f r142.5<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r41.0<1;0>:f r143.1<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r45.0<1;0>:f r143.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r134.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r134.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r135.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r135.4<0>:f
        mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r32.0<1;0>:f r142.0<0>:f
        mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r36.0<1;0>:f r142.4<0>:f
        mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r40.0<1;0>:f r143.0<0>:f
        mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r44.0<1;0>:f r143.4<0>:f
        add (8|M0) r100.0<1>:f r100.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r101.0<1>:f r101.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r102.0<1>:f r102.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r103.0<1>:f r103.0<1;1,0>:f acc3.0<1;1,0>:f
        add (8|M0) r108.0<1>:f r108.0<1;1,0>:f acc4.0<1;1,0>:f
        add (8|M0) r109.0<1>:f r109.0<1;1,0>:f acc5.0<1;1,0>:f
        add (8|M0) r110.0<1>:f r110.0<1;1,0>:f acc6.0<1;1,0>:f
        add (8|M0) r111.0<1>:f r111.0<1;1,0>:f acc7.0<1;1,0>:f
        sync.allwr ($0,$1)
        sync.nop null {A@1}
(W&~f1.0) jmpi Lhalf1t2
(W)     add (1|M0) r8.0<1>:ud r8.0<0;1,0>:ud 128:ud {$0.src}
(W)     add (1|M0) r9.0<1>:ud r9.0<0;1,0>:ud 128:ud {$1.src}
        sync.nop null {A@1}
(W)     send.ugm (1|M0) r132 r8 null:0 a0.0 0x2240E500 {ExBSO,$0}
(W)     send.ugm (1|M0) r140 r9 null:0 a0.0 0x2240E500 {ExBSO,$1}
Lhalf1t2:
        ror (8|M0) r48.0<1>:ud r48.0<1;1,0>:ud 2:ud {A@1}
        ror (8|M0) r49.0<1>:ud r49.0<1;1,0>:ud 2:ud
        ror (8|M0) r50.0<1>:ud r50.0<1;1,0>:ud 2:ud
        ror (8|M0) r51.0<1>:ud r51.0<1;1,0>:ud 2:ud
        ror (8|M0) r52.0<1>:ud r52.0<1;1,0>:ud 2:ud
        ror (8|M0) r53.0<1>:ud r53.0<1;1,0>:ud 2:ud
        ror (8|M0) r54.0<1>:ud r54.0<1;1,0>:ud 2:ud
        ror (8|M0) r55.0<1>:ud r55.0<1;1,0>:ud 2:ud
        shl (8|M0) r24.0<1>:ud r17.0<1;1,0>:ud 16:w
        shl (8|M0) r25.0<1>:ud r19.0<1;1,0>:ud 16:w
        shr (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud 16:w
        shr (8|M0) r17.0<1>:ud r17.0<1;1,0>:ud 16:w
        shr (8|M0) r18.0<1>:ud r18.0<1;1,0>:ud 16:w
        shr (8|M0) r19.0<1>:ud r19.0<1;1,0>:ud 16:w
        sync.nop null {A@1}
        or (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r24.0<1;1,0>:ud
        or (8|M0) r18.0<1>:ud r18.0<1;1,0>:ud r25.0<1;1,0>:ud
(W)     add (1|M0) r3.4<1>:ud r3.4<0;1,0>:ud 1:ud
        sync.nop null {A@1}
(W&f1.0) jmpi Lpanelt2
        add (8|M0) r32.0<1>:f r96.0<1;1,0>:f r100.0<1;1,0>:f
        add (8|M0) r33.0<1>:f r97.0<1;1,0>:f r101.0<1;1,0>:f
        add (8|M0) r34.0<1>:f r98.0<1;1,0>:f r102.0<1;1,0>:f
        add (8|M0) r35.0<1>:f r99.0<1;1,0>:f r103.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r36.0<1>:f r32.0<1;1,0>:f r34.0<1;1,0>:f
        add (8|M0) r37.0<1>:f r33.0<1;1,0>:f r35.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r40.0<1>:f r36.0<1;1,0>:f r37.0<1;1,0>:f
        add (8|M0) r32.0<1>:f r104.0<1;1,0>:f r108.0<1;1,0>:f
        add (8|M0) r33.0<1>:f r105.0<1;1,0>:f r109.0<1;1,0>:f
        add (8|M0) r34.0<1>:f r106.0<1;1,0>:f r110.0<1;1,0>:f
        add (8|M0) r35.0<1>:f r107.0<1;1,0>:f r111.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r36.0<1>:f r32.0<1;1,0>:f r34.0<1;1,0>:f
        add (8|M0) r37.0<1>:f r33.0<1;1,0>:f r35.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r41.0<1>:f r36.0<1;1,0>:f r37.0<1;1,0>:f
        sync.nop null {A@1}
// Rows below the split go to y, the others to z.
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r3.1<0;1,0>:ud r2.2<0;1,0>:ud
        sync.nop null {A@1}
(W&f0.0) sel (1|M0) r29.0<1>:ud r1.4<0;1,0>:ud r1.6<0;1,0>:ud
(W&f0.0) sel (1|M0) r29.1<1>:ud r1.5<0;1,0>:ud r1.7<0;1,0>:ud
(W)     mov (1|M0) r29.2<1>:ud r2.2<0;1,0>:ud
        sync.nop null {A@1}
(W&f0.0) mov (1|M0) r29.2<1>:ud 0:ud
(W)     add (1|M0) r29.3<1>:ud r2.1<0;1,0>:ud -r2.2<0;1,0>:ud
        sync.nop null {A@1}
(W&f0.0) mov (1|M0) r29.3<1>:ud r2.2<0;1,0>:ud
(W)     add (1|M0) r29.2<1>:ud r3.1<0;1,0>:ud -r29.2<0;1,0>:ud
        sync.nop null {A@1}
(W)     shl (1|M0) r29.2<1>:ud r29.2<0;1,0>:ud 2:w
(W)     shl (1|M0) r29.3<1>:ud r29.3<0;1,0>:ud 2:w
        sync.nop null {A@1}
(W)     addc (1|M0) r8.0<1>:ud r29.0<0;1,0>:ud r29.2<0;1,0>:ud {AccWrEn}
        sync.nop null {A@1}
(W)     mov (1|M0) r30.0<1>:ud acc0.0<0;1,0>:ud
        sync.nop null {A@1}
(W)     add (1|M0) r8.1<1>:ud r30.0<0;1,0>:ud r29.1<0;1,0>:ud
(W)     add (1|M0) r29.2<1>:ud r29.2<0;1,0>:ud r29.3<0;1,0>:ud
        sync.nop null {A@1}
(W)     send.ugm (1|M0) null r8 r40:1 0x0 0x0200C584 {$0}
(W)     addc (1|M0) r9.0<1>:ud r29.0<0;1,0>:ud r29.2<0;1,0>:ud {AccWrEn}
        sync.nop null {A@1}
(W)     mov (1|M0) r30.0<1>:ud acc0.0<0;1,0>:ud
        sync.nop null {A@1}
(W)     add (1|M0) r9.1<1>:ud r30.0<0;1,0>:ud r29.1<0;1,0>:ud
(W)     add (1|M0) r29.2<1>:ud r29.2<0;1,0>:ud r29.3<0;1,0>:ud
        sync.nop null {A@1}
(W)     send.ugm (1|M0) null r9 r41:1 0x0 0x0200C584 {$1}
(W)     jmpi Lend
Ltokens1:
(W)     add (1|M0) r8.0<1>:ud r4.0<0;1,0>:ud 0:ud
(W)     mov (1|M0) r28.0<1>:ud 0x0F0F0F0F:ud
(W)     mov (1|M0) r3.4<1>:ud 0:ud
(W)     mov (1|M0) r3.6<1>:ud r5.0<0;1,0>:ud
(W)     mov (8|M0) r30.0<1>:uw 0x76543210:v
        sync.nop null {A@1}
(W)     shl (8|M0) r5.0<1>:ud r30.0<1;1,0>:uw 4:w
(W)     shl (8|M0) r6.0<1>:ud r30.0<1;1,0>:uw 5:w
        sync.nop null {A@1}
(W)     add (8|M0) r5.0<1>:ud r5.0<1;1,0>:ud r3.6<0;1,0>:ud
(W)     add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud r3.6<0;1,0>:ud
        sync.nop null {A@1}
(W)     add (8|M0) r7.0<1>:ud r6.0<1;1,0>:ud 384:ud
(W)     add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud 128:ud
        sync.nop null {A@1}
        send.ugm (8|M0) r64 r5 null:0 a0.2 0x22403500 {ExBSO,$8}
        send.ugm (8|M0) r56 r6 null:0 a0.2 0x22804500 {ExBSO,$9}
        send.ugm (8|M0) r80 r7 null:0 a0.2 0x22804500 {ExBSO,$10}
(W)     send.ugm (1|M0) r128 r8 null:0 a0.0 0x2240E500 {ExBSO,$0}
(W)     add (1|M0) r8.0<1>:ud r8.0<0;1,0>:ud 128:ud {$0.src}
        sync.nop null {A@1}
        mov (8|M0) r96.0<1>:f 0.0:f
        mov (8|M0) r97.0<1>:f 0.0:f
        mov (8|M0) r98.0<1>:f 0.0:f
        mov (8|M0) r99.0<1>:f 0.0:f
        mov (8|M0) r100.0<1>:f 0.0:f
        mov (8|M0) r101.0<1>:f 0.0:f
        mov (8|M0) r102.0<1>:f 0.0:f
        mov (8|M0) r103.0<1>:f 0.0:f
        sync.allwr ($0)
(W)     send.ugm (1|M0) r132 r8 null:0 a0.0 0x2240E500 {ExBSO,$0}
Lpanelt1:
(W)     and (1|M0) r3.5<1>:ud r3.4<0;1,0>:ud 3:ud
        sync.nop null {A@1}
(W)     cmp (1|M0) (ne)f0.0 null<1>:ud r3.5<0;1,0>:ud 0:ud
        sync.nop null {A@1}
(W&f0.0) jmpi Lscaledt1
        sync.allwr ($8,$9)
        mov (8|M0) r20.0<1>:f r64.0<2;1,0>:hf
        shr (8|M0) r21.0<1>:ud r64.0<1;1,0>:ud 16:uw
        sync.nop null {A@1}
        mov (8|M0) r21.0<1>:f -r21.0<2;1,0>:hf
        and (8|M0) r16.0<1>:ud r65.0<1;1,0>:ud 0x3F3F3F3F:ud
        and (8|M0) r18.0<1>:ud r66.0<1;1,0>:ud 0x3F3F3F3F:ud
        shr (8|M0) r17.0<1>:ud r65.0<1;1,0>:ud 2:w
        shr (8|M0) r19.0<1>:ud r66.0<1;1,0>:ud 2:w
        shr (8|M0) r24.0<1>:ud r67.0<1;1,0>:ud 4:w
        sync.nop null {A@1}
        and (8|M0) r17.0<1>:ud r17.0<1;1,0>:ud 0x30303030:ud
        and (8|M0) r19.0<1>:ud r19.0<1;1,0>:ud 0x30303030:ud
        sync.nop null {A@1}
        bfn.0xF8 (8|M0) r17.0<1>:ud r67.0<1;0>:ud r28.0<0;0>:ud r17.0<1>:ud
        bfn.0xF8 (8|M0) r19.0<1>:ud r24.0<1;0>:ud r28.0<0;0>:ud r19.0<1>:ud
        mov (8|M0) r48.0<1>:ud r56.0<1;1,0>:ud
        mov (8|M0) r49.0<1>:ud r57.0<1;1,0>:ud
        mov (8|M0) r50.0<1>:ud r58.0<1;1,0>:ud
        mov (8|M0) r51.0<1>:ud r59.0<1;1,0>:ud
        mov (8|M0) r52.0<1>:ud r60.0<1;1,0>:ud
        mov (8|M0) r53.0<1>:ud r61.0<1;1,0>:ud
        mov (8|M0) r54.0<1>:ud r62.0<1;1,0>:ud
        mov (8|M0) r55.0<1>:ud r63.0<1;1,0>:ud
(W)     cmp (1|M0) (ge)f0.0 null<1>:ud r3.4<0;1,0>:ud 28:ud
        sync.nop null {A@1}
(W&f0.0) jmpi Lscaledt1
(W)     add (8|M0) r5.0<1>:ud r5.0<1;1,0>:ud 1408:ud {$8.src}
(W)     add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud 1408:ud {$9.src}
        sync.nop null {A@1}
        send.ugm (8|M0) r64 r5 null:0 a0.2 0x22403500 {ExBSO,$8}
        send.ugm (8|M0) r56 r6 null:0 a0.2 0x22804500 {ExBSO,$9}
Lscaledt1:
        sync.nop null {A@1}
        sync.nop null {$10.dst}
        mov (8|M0) r72.0<1>:ud r80.0<1;1,0>:ud
        mov (8|M0) r73.0<1>:ud r81.0<1;1,0>:ud
        mov (8|M0) r74.0<1>:ud r82.0<1;1,0>:ud
        mov (8|M0) r75.0<1>:ud r83.0<1;1,0>:ud
        mov (8|M0) r76.0<1>:ud r84.0<1;1,0>:ud
        mov (8|M0) r77.0<1>:ud r85.0<1;1,0>:ud
        mov (8|M0) r78.0<1>:ud r86.0<1;1,0>:ud
        mov (8|M0) r79.0<1>:ud r87.0<1;1,0>:ud
(W)     cmp (1|M0) (lt)f1.0 null<1>:ud r3.4<0;1,0>:ud 31:ud
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r3.5<0;1,0>:ud 3:ud
        sync.nop null {A@1}
(W&~f1.0) jmpi Lloadedt1
(W)     add (8|M0) r7.0<1>:ud r7.0<1;1,0>:ud 256:ud
        sync.nop null {A@1}
(W)     mov (1|M0) r3.6<1>:ud 0:ud
        sync.nop null {A@1}
(W&f0.0) mov (1|M0) r3.6<1>:ud 384:ud
        sync.nop null {A@1}
(W)     add (8|M0) r7.0<1>:ud r7.0<1;1,0>:ud r3.6<0;1,0>:ud
        sync.nop null {A@1}
        send.ugm (8|M0) r80 r7 null:0 a0.2 0x22804500 {ExBSO,$10}
Lloadedt1:
        mov (8|M0) r22.0<4>:ub r16.0<4;1,0>:ub {A@1}
        mov (8|M0) r23.0<4>:ub r18.0<4;1,0>:ub
        sync.nop null {A@1}
        mov (8|M0) r22.0<1>:f r22.0<4;1,0>:ub
        mov (8|M0) r23.0<1>:f r23.0<4;1,0>:ub
        sync.nop null {A@1}
        mul (8|M0) r22.0<1>:f r20.0<1;1,0>:f r22.0<1;1,0>:f
        mul (8|M0) r23.0<1>:f r21.0<1;1,0>:f r23.0<1;1,0>:f
        ror (8|M0) r24.0<1>:ud r48.0<1;1,0>:ud 28:ud
        ror (8|M0) r25.0<1>:ud r49.0<1;1,0>:ud 28:ud
        ror (8|M0) r26.0<1>:ud r50.0<1;1,0>:ud 28:ud
        ror (8|M0) r27.0<1>:ud r51.0<1;1,0>:ud 28:ud
        and (8|M0) r24.0<1>:ud r24.0<1;1,0>:ud 0x10101010:ud {I@4}
        and (8|M0) r25.0<1>:ud r25.0<1;1,0>:ud 0x10101010:ud {I@4}
        and (8|M0) r26.0<1>:ud r26.0<1;1,0>:ud 0x10101010:ud {I@4}
        and (8|M0) r27.0<1>:ud r27.0<1;1,0>:ud 0x10101010:ud {I@4}
        bfn.0xF8 (8|M0) r24.0<1>:ud r72.0<1;0>:ud r28.0<0;0>:ud r24.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r25.0<1>:ud r73.0<1;0>:ud r28.0<0;0>:ud r25.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r26.0<1>:ud r74.0<1;0>:ud r28.0<0;0>:ud r26.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r27.0<1>:ud r75.0<1;0>:ud r28.0<0;0>:ud r27.0<1>:ud {I@4}
        sync.nop null {A@1}
        mov (8|M0) r35.0<4>:ub r24.3<4;1,0>:ub
        mov (8|M0) r39.0<4>:ub r25.3<4;1,0>:ub
        mov (8|M0) r43.0<4>:ub r26.3<4;1,0>:ub
        mov (8|M0) r47.0<4>:ub r27.3<4;1,0>:ub
        mov (8|M0) r34.0<4>:ub r24.2<4;1,0>:ub
        mov (8|M0) r38.0<4>:ub r25.2<4;1,0>:ub
        mov (8|M0) r42.0<4>:ub r26.2<4;1,0>:ub
        mov (8|M0) r46.0<4>:ub r27.2<4;1,0>:ub
        mov (8|M0) r33.0<4>:ub r24.1<4;1,0>:ub
        mov (8|M0) r37.0<4>:ub r25.1<4;1,0>:ub
        mov (8|M0) r41.0<4>:ub r26.1<4;1,0>:ub
        mov (8|M0) r45.0<4>:ub r27.1<4;1,0>:ub
        sync.nop null {A@1}
        mov (8|M0) r35.0<1>:f r35.0<4;1,0>:ub
        mov (8|M0) r39.0<1>:f r39.0<4;1,0>:ub
        mov (8|M0) r43.0<1>:f r43.0<4;1,0>:ub
        mov (8|M0) r47.0<1>:f r47.0<4;1,0>:ub
        mov (8|M0) r34.0<1>:f r34.0<4;1,0>:ub
        mov (8|M0) r38.0<1>:f r38.0<4;1,0>:ub
        mov (8|M0) r42.0<1>:f r42.0<4;1,0>:ub
        mov (8|M0) r46.0<1>:f r46.0<4;1,0>:ub
        mov (8|M0) r33.0<1>:f r33.0<4;1,0>:ub
        mov (8|M0) r37.0<1>:f r37.0<4;1,0>:ub
        mov (8|M0) r41.0<1>:f r41.0<4;1,0>:ub
        mov (8|M0) r45.0<1>:f r45.0<4;1,0>:ub
        mov (8|M0) r32.0<1>:f r24.0<4;1,0>:ub
        mov (8|M0) r36.0<1>:f r25.0<4;1,0>:ub
        mov (8|M0) r40.0<1>:f r26.0<4;1,0>:ub
        mov (8|M0) r44.0<1>:f r27.0<4;1,0>:ub
        mad (8|M0) r35.0<1>:f r23.0<1;0>:f r35.0<1;0>:f r22.0<1>:f {A@1}
        mad (8|M0) r39.0<1>:f r23.0<1;0>:f r39.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r43.0<1>:f r23.0<1;0>:f r43.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r47.0<1>:f r23.0<1;0>:f r47.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r34.0<1>:f r23.0<1;0>:f r34.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r38.0<1>:f r23.0<1;0>:f r38.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r42.0<1>:f r23.0<1;0>:f r42.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r46.0<1>:f r23.0<1;0>:f r46.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r33.0<1>:f r23.0<1;0>:f r33.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r37.0<1>:f r23.0<1;0>:f r37.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r41.0<1>:f r23.0<1;0>:f r41.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r45.0<1>:f r23.0<1;0>:f r45.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r32.0<1>:f r23.0<1;0>:f r32.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r36.0<1>:f r23.0<1;0>:f r36.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r40.0<1>:f r23.0<1;0>:f r40.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r44.0<1>:f r23.0<1;0>:f r44.0<1;0>:f r22.0<1>:f {F@7}
        sync.nop null {A@1}
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r128.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r128.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r129.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r129.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r128.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r128.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r129.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r129.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r128.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r128.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r129.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r129.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r128.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r128.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r129.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r129.4<0>:f
        add (8|M0) r96.0<1>:f r96.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r97.0<1>:f r97.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r98.0<1>:f r98.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r99.0<1>:f r99.0<1;1,0>:f acc3.0<1;1,0>:f
        ror (8|M0) r24.0<1>:ud r52.0<1;1,0>:ud 28:ud
        ror (8|M0) r25.0<1>:ud r53.0<1;1,0>:ud 28:ud
        ror (8|M0) r26.0<1>:ud r54.0<1;1,0>:ud 28:ud
        ror (8|M0) r27.0<1>:ud r55.0<1;1,0>:ud 28:ud
        and (8|M0) r24.0<1>:ud r24.0<1;1,0>:ud 0x10101010:ud {I@4}
        and (8|M0) r25.0<1>:ud r25.0<1;1,0>:ud 0x10101010:ud {I@4}
        and (8|M0) r26.0<1>:ud r26.0<1;1,0>:ud 0x10101010:ud {I@4}
        and (8|M0) r27.0<1>:ud r27.0<1;1,0>:ud 0x10101010:ud {I@4}
        bfn.0xF8 (8|M0) r24.0<1>:ud r76.0<1;0>:ud r28.0<0;0>:ud r24.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r25.0<1>:ud r77.0<1;0>:ud r28.0<0;0>:ud r25.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r26.0<1>:ud r78.0<1;0>:ud r28.0<0;0>:ud r26.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r27.0<1>:ud r79.0<1;0>:ud r28.0<0;0>:ud r27.0<1>:ud {I@4}
        sync.nop null {A@1}
        mov (8|M0) r35.0<4>:ub r24.3<4;1,0>:ub
        mov (8|M0) r39.0<4>:ub r25.3<4;1,0>:ub
        mov (8|M0) r43.0<4>:ub r26.3<4;1,0>:ub
        mov (8|M0) r47.0<4>:ub r27.3<4;1,0>:ub
        mov (8|M0) r34.0<4>:ub r24.2<4;1,0>:ub
        mov (8|M0) r38.0<4>:ub r25.2<4;1,0>:ub
        mov (8|M0) r42.0<4>:ub r26.2<4;1,0>:ub
        mov (8|M0) r46.0<4>:ub r27.2<4;1,0>:ub
        mov (8|M0) r33.0<4>:ub r24.1<4;1,0>:ub
        mov (8|M0) r37.0<4>:ub r25.1<4;1,0>:ub
        mov (8|M0) r41.0<4>:ub r26.1<4;1,0>:ub
        mov (8|M0) r45.0<4>:ub r27.1<4;1,0>:ub
        sync.nop null {A@1}
        mov (8|M0) r35.0<1>:f r35.0<4;1,0>:ub
        mov (8|M0) r39.0<1>:f r39.0<4;1,0>:ub
        mov (8|M0) r43.0<1>:f r43.0<4;1,0>:ub
        mov (8|M0) r47.0<1>:f r47.0<4;1,0>:ub
        mov (8|M0) r34.0<1>:f r34.0<4;1,0>:ub
        mov (8|M0) r38.0<1>:f r38.0<4;1,0>:ub
        mov (8|M0) r42.0<1>:f r42.0<4;1,0>:ub
        mov (8|M0) r46.0<1>:f r46.0<4;1,0>:ub
        mov (8|M0) r33.0<1>:f r33.0<4;1,0>:ub
        mov (8|M0) r37.0<1>:f r37.0<4;1,0>:ub
        mov (8|M0) r41.0<1>:f r41.0<4;1,0>:ub
        mov (8|M0) r45.0<1>:f r45.0<4;1,0>:ub
        mov (8|M0) r32.0<1>:f r24.0<4;1,0>:ub
        mov (8|M0) r36.0<1>:f r25.0<4;1,0>:ub
        mov (8|M0) r40.0<1>:f r26.0<4;1,0>:ub
        mov (8|M0) r44.0<1>:f r27.0<4;1,0>:ub
        mad (8|M0) r35.0<1>:f r23.0<1;0>:f r35.0<1;0>:f r22.0<1>:f {A@1}
        mad (8|M0) r39.0<1>:f r23.0<1;0>:f r39.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r43.0<1>:f r23.0<1;0>:f r43.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r47.0<1>:f r23.0<1;0>:f r47.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r34.0<1>:f r23.0<1;0>:f r34.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r38.0<1>:f r23.0<1;0>:f r38.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r42.0<1>:f r23.0<1;0>:f r42.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r46.0<1>:f r23.0<1;0>:f r46.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r33.0<1>:f r23.0<1;0>:f r33.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r37.0<1>:f r23.0<1;0>:f r37.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r41.0<1>:f r23.0<1;0>:f r41.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r45.0<1>:f r23.0<1;0>:f r45.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r32.0<1>:f r23.0<1;0>:f r32.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r36.0<1>:f r23.0<1;0>:f r36.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r40.0<1>:f r23.0<1;0>:f r40.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r44.0<1>:f r23.0<1;0>:f r44.0<1;0>:f r22.0<1>:f {F@7}
        sync.nop null {A@1}
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r130.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r130.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r131.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r131.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r130.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r130.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r131.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r131.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r130.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r130.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r131.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r131.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r130.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r130.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r131.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r131.4<0>:f
        add (8|M0) r100.0<1>:f r100.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r101.0<1>:f r101.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r102.0<1>:f r102.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r103.0<1>:f r103.0<1;1,0>:f acc3.0<1;1,0>:f
        sync.allwr ($0)
        sync.nop null {A@1}
(W&~f1.0) jmpi Lhalf0t1
(W)     add (1|M0) r8.0<1>:ud r8.0<0;1,0>:ud 128:ud {$0.src}
        sync.nop null {A@1}
(W)     send.ugm (1|M0) r128 r8 null:0 a0.0 0x2240E500 {ExBSO,$0}
Lhalf0t1:
        mov (8|M0) r22.0<4>:ub r16.1<4;1,0>:ub {A@1}
        mov (8|M0) r23.0<4>:ub r18.1<4;1,0>:ub
        sync.nop null {A@1}
        mov (8|M0) r22.0<1>:f r22.0<4;1,0>:ub
        mov (8|M0) r23.0<1>:f r23.0<4;1,0>:ub
        sync.nop null {A@1}
        mul (8|M0) r22.0<1>:f r20.0<1;1,0>:f r22.0<1;1,0>:f
        mul (8|M0) r23.0<1>:f r21.0<1;1,0>:f r23.0<1;1,0>:f
        ror (8|M0) r24.0<1>:ud r48.0<1;1,0>:ud 29:ud
        ror (8|M0) r25.0<1>:ud r49.0<1;1,0>:ud 29:ud
        ror (8|M0) r26.0<1>:ud r50.0<1;1,0>:ud 29:ud
        ror (8|M0) r27.0<1>:ud r51.0<1;1,0>:ud 29:ud
        shr (8|M0) r72.0<1>:ud r72.0<1;1,0>:ud 4:w
        shr (8|M0) r73.0<1>:ud r73.0<1;1,0>:ud 4:w
        shr (8|M0) r74.0<1>:ud r74.0<1;1,0>:ud 4:w
        shr (8|M0) r75.0<1>:ud r75.0<1;1,0>:ud 4:w
        and (8|M0) r24.0<1>:ud r24.0<1;1,0>:ud 0x10101010:ud {I@7}
        and (8|M0) r25.0<1>:ud r25.0<1;1,0>:ud 0x10101010:ud {I@7}
        and (8|M0) r26.0<1>:ud r26.0<1;1,0>:ud 0x10101010:ud {I@7}
        and (8|M0) r27.0<1>:ud r27.0<1;1,0>:ud 0x10101010:ud {I@7}
        bfn.0xF8 (8|M0) r24.0<1>:ud r72.0<1;0>:ud r28.0<0;0>:ud r24.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r25.0<1>:ud r73.0<1;0>:ud r28.0<0;0>:ud r25.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r26.0<1>:ud r74.0<1;0>:ud r28.0<0;0>:ud r26.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r27.0<1>:ud r75.0<1;0>:ud r28.0<0;0>:ud r27.0<1>:ud {I@4}
        sync.nop null {A@1}
        mov (8|M0) r35.0<4>:ub r24.3<4;1,0>:ub
        mov (8|M0) r39.0<4>:ub r25.3<4;1,0>:ub
        mov (8|M0) r43.0<4>:ub r26.3<4;1,0>:ub
        mov (8|M0) r47.0<4>:ub r27.3<4;1,0>:ub
        mov (8|M0) r34.0<4>:ub r24.2<4;1,0>:ub
        mov (8|M0) r38.0<4>:ub r25.2<4;1,0>:ub
        mov (8|M0) r42.0<4>:ub r26.2<4;1,0>:ub
        mov (8|M0) r46.0<4>:ub r27.2<4;1,0>:ub
        mov (8|M0) r33.0<4>:ub r24.1<4;1,0>:ub
        mov (8|M0) r37.0<4>:ub r25.1<4;1,0>:ub
        mov (8|M0) r41.0<4>:ub r26.1<4;1,0>:ub
        mov (8|M0) r45.0<4>:ub r27.1<4;1,0>:ub
        sync.nop null {A@1}
        mov (8|M0) r35.0<1>:f r35.0<4;1,0>:ub
        mov (8|M0) r39.0<1>:f r39.0<4;1,0>:ub
        mov (8|M0) r43.0<1>:f r43.0<4;1,0>:ub
        mov (8|M0) r47.0<1>:f r47.0<4;1,0>:ub
        mov (8|M0) r34.0<1>:f r34.0<4;1,0>:ub
        mov (8|M0) r38.0<1>:f r38.0<4;1,0>:ub
        mov (8|M0) r42.0<1>:f r42.0<4;1,0>:ub
        mov (8|M0) r46.0<1>:f r46.0<4;1,0>:ub
        mov (8|M0) r33.0<1>:f r33.0<4;1,0>:ub
        mov (8|M0) r37.0<1>:f r37.0<4;1,0>:ub
        mov (8|M0) r41.0<1>:f r41.0<4;1,0>:ub
        mov (8|M0) r45.0<1>:f r45.0<4;1,0>:ub
        mov (8|M0) r32.0<1>:f r24.0<4;1,0>:ub
        mov (8|M0) r36.0<1>:f r25.0<4;1,0>:ub
        mov (8|M0) r40.0<1>:f r26.0<4;1,0>:ub
        mov (8|M0) r44.0<1>:f r27.0<4;1,0>:ub
        mad (8|M0) r35.0<1>:f r23.0<1;0>:f r35.0<1;0>:f r22.0<1>:f {A@1}
        mad (8|M0) r39.0<1>:f r23.0<1;0>:f r39.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r43.0<1>:f r23.0<1;0>:f r43.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r47.0<1>:f r23.0<1;0>:f r47.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r34.0<1>:f r23.0<1;0>:f r34.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r38.0<1>:f r23.0<1;0>:f r38.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r42.0<1>:f r23.0<1;0>:f r42.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r46.0<1>:f r23.0<1;0>:f r46.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r33.0<1>:f r23.0<1;0>:f r33.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r37.0<1>:f r23.0<1;0>:f r37.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r41.0<1>:f r23.0<1;0>:f r41.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r45.0<1>:f r23.0<1;0>:f r45.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r32.0<1>:f r23.0<1;0>:f r32.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r36.0<1>:f r23.0<1;0>:f r36.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r40.0<1>:f r23.0<1;0>:f r40.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r44.0<1>:f r23.0<1;0>:f r44.0<1;0>:f r22.0<1>:f {F@7}
        sync.nop null {A@1}
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r132.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r132.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r133.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r133.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r132.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r132.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r133.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r133.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r132.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r132.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r133.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r133.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r132.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r132.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r133.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r133.4<0>:f
        add (8|M0) r96.0<1>:f r96.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r97.0<1>:f r97.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r98.0<1>:f r98.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r99.0<1>:f r99.0<1;1,0>:f acc3.0<1;1,0>:f
        ror (8|M0) r24.0<1>:ud r52.0<1;1,0>:ud 29:ud
        ror (8|M0) r25.0<1>:ud r53.0<1;1,0>:ud 29:ud
        ror (8|M0) r26.0<1>:ud r54.0<1;1,0>:ud 29:ud
        ror (8|M0) r27.0<1>:ud r55.0<1;1,0>:ud 29:ud
        shr (8|M0) r76.0<1>:ud r76.0<1;1,0>:ud 4:w
        shr (8|M0) r77.0<1>:ud r77.0<1;1,0>:ud 4:w
        shr (8|M0) r78.0<1>:ud r78.0<1;1,0>:ud 4:w
        shr (8|M0) r79.0<1>:ud r79.0<1;1,0>:ud 4:w
        and (8|M0) r24.0<1>:ud r24.0<1;1,0>:ud 0x10101010:ud {I@7}
        and (8|M0) r25.0<1>:ud r25.0<1;1,0>:ud 0x10101010:ud {I@7}
        and (8|M0) r26.0<1>:ud r26.0<1;1,0>:ud 0x10101010:ud {I@7}
        and (8|M0) r27.0<1>:ud r27.0<1;1,0>:ud 0x10101010:ud {I@7}
        bfn.0xF8 (8|M0) r24.0<1>:ud r76.0<1;0>:ud r28.0<0;0>:ud r24.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r25.0<1>:ud r77.0<1;0>:ud r28.0<0;0>:ud r25.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r26.0<1>:ud r78.0<1;0>:ud r28.0<0;0>:ud r26.0<1>:ud {I@4}
        bfn.0xF8 (8|M0) r27.0<1>:ud r79.0<1;0>:ud r28.0<0;0>:ud r27.0<1>:ud {I@4}
        sync.nop null {A@1}
        mov (8|M0) r35.0<4>:ub r24.3<4;1,0>:ub
        mov (8|M0) r39.0<4>:ub r25.3<4;1,0>:ub
        mov (8|M0) r43.0<4>:ub r26.3<4;1,0>:ub
        mov (8|M0) r47.0<4>:ub r27.3<4;1,0>:ub
        mov (8|M0) r34.0<4>:ub r24.2<4;1,0>:ub
        mov (8|M0) r38.0<4>:ub r25.2<4;1,0>:ub
        mov (8|M0) r42.0<4>:ub r26.2<4;1,0>:ub
        mov (8|M0) r46.0<4>:ub r27.2<4;1,0>:ub
        mov (8|M0) r33.0<4>:ub r24.1<4;1,0>:ub
        mov (8|M0) r37.0<4>:ub r25.1<4;1,0>:ub
        mov (8|M0) r41.0<4>:ub r26.1<4;1,0>:ub
        mov (8|M0) r45.0<4>:ub r27.1<4;1,0>:ub
        sync.nop null {A@1}
        mov (8|M0) r35.0<1>:f r35.0<4;1,0>:ub
        mov (8|M0) r39.0<1>:f r39.0<4;1,0>:ub
        mov (8|M0) r43.0<1>:f r43.0<4;1,0>:ub
        mov (8|M0) r47.0<1>:f r47.0<4;1,0>:ub
        mov (8|M0) r34.0<1>:f r34.0<4;1,0>:ub
        mov (8|M0) r38.0<1>:f r38.0<4;1,0>:ub
        mov (8|M0) r42.0<1>:f r42.0<4;1,0>:ub
        mov (8|M0) r46.0<1>:f r46.0<4;1,0>:ub
        mov (8|M0) r33.0<1>:f r33.0<4;1,0>:ub
        mov (8|M0) r37.0<1>:f r37.0<4;1,0>:ub
        mov (8|M0) r41.0<1>:f r41.0<4;1,0>:ub
        mov (8|M0) r45.0<1>:f r45.0<4;1,0>:ub
        mov (8|M0) r32.0<1>:f r24.0<4;1,0>:ub
        mov (8|M0) r36.0<1>:f r25.0<4;1,0>:ub
        mov (8|M0) r40.0<1>:f r26.0<4;1,0>:ub
        mov (8|M0) r44.0<1>:f r27.0<4;1,0>:ub
        mad (8|M0) r35.0<1>:f r23.0<1;0>:f r35.0<1;0>:f r22.0<1>:f {A@1}
        mad (8|M0) r39.0<1>:f r23.0<1;0>:f r39.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r43.0<1>:f r23.0<1;0>:f r43.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r47.0<1>:f r23.0<1;0>:f r47.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r34.0<1>:f r23.0<1;0>:f r34.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r38.0<1>:f r23.0<1;0>:f r38.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r42.0<1>:f r23.0<1;0>:f r42.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r46.0<1>:f r23.0<1;0>:f r46.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r33.0<1>:f r23.0<1;0>:f r33.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r37.0<1>:f r23.0<1;0>:f r37.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r41.0<1>:f r23.0<1;0>:f r41.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r45.0<1>:f r23.0<1;0>:f r45.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r32.0<1>:f r23.0<1;0>:f r32.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r36.0<1>:f r23.0<1;0>:f r36.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r40.0<1>:f r23.0<1;0>:f r40.0<1;0>:f r22.0<1>:f {F@7}
        mad (8|M0) r44.0<1>:f r23.0<1;0>:f r44.0<1;0>:f r22.0<1>:f {F@7}
        sync.nop null {A@1}
        mul (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r134.3<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r39.0<1;1,0>:f r134.7<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r43.0<1;1,0>:f r135.3<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r135.7<0;1,0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r34.0<1;0>:f r134.2<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r38.0<1;0>:f r134.6<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r42.0<1;0>:f r135.2<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r46.0<1;0>:f r135.6<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r33.0<1;0>:f r134.1<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r37.0<1;0>:f r134.5<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r41.0<1;0>:f r135.1<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r45.0<1;0>:f r135.5<0>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r32.0<1;0>:f r134.0<0>:f
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r36.0<1;0>:f r134.4<0>:f
        mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r40.0<1;0>:f r135.0<0>:f
        mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r44.0<1;0>:f r135.4<0>:f
        add (8|M0) r100.0<1>:f r100.0<1;1,0>:f acc0.0<1;1,0>:f
        add (8|M0) r101.0<1>:f r101.0<1;1,0>:f acc1.0<1;1,0>:f
        add (8|M0) r102.0<1>:f r102.0<1;1,0>:f acc2.0<1;1,0>:f
        add (8|M0) r103.0<1>:f r103.0<1;1,0>:f acc3.0<1;1,0>:f
        sync.allwr ($0)
        sync.nop null {A@1}
(W&~f1.0) jmpi Lhalf1t1
(W)     add (1|M0) r8.0<1>:ud r8.0<0;1,0>:ud 128:ud {$0.src}
        sync.nop null {A@1}
(W)     send.ugm (1|M0) r132 r8 null:0 a0.0 0x2240E500 {ExBSO,$0}
Lhalf1t1:
        ror (8|M0) r48.0<1>:ud r48.0<1;1,0>:ud 2:ud {A@1}
        ror (8|M0) r49.0<1>:ud r49.0<1;1,0>:ud 2:ud
        ror (8|M0) r50.0<1>:ud r50.0<1;1,0>:ud 2:ud
        ror (8|M0) r51.0<1>:ud r51.0<1;1,0>:ud 2:ud
        ror (8|M0) r52.0<1>:ud r52.0<1;1,0>:ud 2:ud
        ror (8|M0) r53.0<1>:ud r53.0<1;1,0>:ud 2:ud
        ror (8|M0) r54.0<1>:ud r54.0<1;1,0>:ud 2:ud
        ror (8|M0) r55.0<1>:ud r55.0<1;1,0>:ud 2:ud
        shl (8|M0) r24.0<1>:ud r17.0<1;1,0>:ud 16:w
        shl (8|M0) r25.0<1>:ud r19.0<1;1,0>:ud 16:w
        shr (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud 16:w
        shr (8|M0) r17.0<1>:ud r17.0<1;1,0>:ud 16:w
        shr (8|M0) r18.0<1>:ud r18.0<1;1,0>:ud 16:w
        shr (8|M0) r19.0<1>:ud r19.0<1;1,0>:ud 16:w
        sync.nop null {A@1}
        or (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r24.0<1;1,0>:ud
        or (8|M0) r18.0<1>:ud r18.0<1;1,0>:ud r25.0<1;1,0>:ud
(W)     add (1|M0) r3.4<1>:ud r3.4<0;1,0>:ud 1:ud
        sync.nop null {A@1}
(W&f1.0) jmpi Lpanelt1
        add (8|M0) r32.0<1>:f r96.0<1;1,0>:f r100.0<1;1,0>:f
        add (8|M0) r33.0<1>:f r97.0<1;1,0>:f r101.0<1;1,0>:f
        add (8|M0) r34.0<1>:f r98.0<1;1,0>:f r102.0<1;1,0>:f
        add (8|M0) r35.0<1>:f r99.0<1;1,0>:f r103.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r36.0<1>:f r32.0<1;1,0>:f r34.0<1;1,0>:f
        add (8|M0) r37.0<1>:f r33.0<1;1,0>:f r35.0<1;1,0>:f
        sync.nop null {A@1}
        add (8|M0) r40.0<1>:f r36.0<1;1,0>:f r37.0<1;1,0>:f
        sync.nop null {A@1}
// Rows below the split go to y, the others to z.
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r3.1<0;1,0>:ud r2.2<0;1,0>:ud
        sync.nop null {A@1}
(W&f0.0) sel (1|M0) r29.0<1>:ud r1.4<0;1,0>:ud r1.6<0;1,0>:ud
(W&f0.0) sel (1|M0) r29.1<1>:ud r1.5<0;1,0>:ud r1.7<0;1,0>:ud
(W)     mov (1|M0) r29.2<1>:ud r2.2<0;1,0>:ud
        sync.nop null {A@1}
(W&f0.0) mov (1|M0) r29.2<1>:ud 0:ud
(W)     add (1|M0) r29.3<1>:ud r2.1<0;1,0>:ud -r2.2<0;1,0>:ud
        sync.nop null {A@1}
(W&f0.0) mov (1|M0) r29.3<1>:ud r2.2<0;1,0>:ud
(W)     add (1|M0) r29.2<1>:ud r3.1<0;1,0>:ud -r29.2<0;1,0>:ud
        sync.nop null {A@1}
(W)     shl (1|M0) r29.2<1>:ud r29.2<0;1,0>:ud 2:w
(W)     shl (1|M0) r29.3<1>:ud r29.3<0;1,0>:ud 2:w
        sync.nop null {A@1}
(W)     addc (1|M0) r8.0<1>:ud r29.0<0;1,0>:ud r29.2<0;1,0>:ud {AccWrEn}
        sync.nop null {A@1}
(W)     mov (1|M0) r30.0<1>:ud acc0.0<0;1,0>:ud
        sync.nop null {A@1}
(W)     add (1|M0) r8.1<1>:ud r30.0<0;1,0>:ud r29.1<0;1,0>:ud
(W)     add (1|M0) r29.2<1>:ud r29.2<0;1,0>:ud r29.3<0;1,0>:ud
        sync.nop null {A@1}
(W)     send.ugm (1|M0) null r8 r40:1 0x0 0x0200C584 {$0}
(W)     jmpi Lend
Lend:
        sync.nop null {A@1}
(W)     send.gtwy (1|M0) null r255 null:0 0x0 0x02000010 {EOT,A@1}
