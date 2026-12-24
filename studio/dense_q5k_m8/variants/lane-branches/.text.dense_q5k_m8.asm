// Q5_K split projection for up to eight tokens. One native SIMD8 subgroup
// per output row. Each lane owns four consecutive weights per 32 values.
// Read the sub-4 GiB input and weight views with their A32 byte offsets.
// Unpack once per 176-byte block, then overlap the next token with each dot product.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r74.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r75.1<1>:d     r74.1<0;1,0>:d    4:w               {A@1}
(W)     add (1|M0)               r75.1<1>:d    r74.8<0;1,0>:ub   r75.1<0;1,0>:d    {I@1}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r75.1<0;1,0>:ud   r2.1<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L15968                  L15968                
L176:
// MTP EH sets bit 31 of m. The first k/512 blocks share stream zero's input.
(W)     asr (1|M0) r122.0<1>:d r2.3<0;1,0>:d 31:w
(W)     shr (1|M0) r122.1<1>:ud r2.0<0;1,0>:ud 9:w
(W)     and (1|M0) r2.3<1>:ud r2.3<0;1,0>:ud 0x7FFFFFFF:ud
(W)     and (1|M0) r122.0<1>:ud r122.0<0;1,0>:ud r122.1<0;1,0>:ud {I@2}
(W)     shr (1|M0)               r75.0<1>:ud   r2.0<0;1,0>:ud    8:w              
(W)     mov (8|M0)               r76.0<1>:w    0x76543210:v                              
(W)     mul (1|M0) r9.0<1>:ud r75.1<0;1,0>:ud r75.0<0;1,0>:uw {I@2}
(W)     cmp (8|M0) (eq)f0.0 null<1>:ud r75.0<0;1,0>:ud 0:w
(W)     mul (1|M0) r9.0<1>:ud r9.0<0;1,0>:ud 0xB0:uw {I@2}
(W)     mov (1|M0) a0.2<1>:ud r2.7<0;1,0>:ud
(W)     add (1|M0) r76.4<1>:ud r9.0<0;1,0>:ud r2.6<0;1,0>:ud {I@2}
(~f0.0) goto (8|M0)                          L496                  L496                
L384:
        mov (8|M0)               r85.0<1>:ud   0x0:ud                             
        mov (8|M0)               r84.0<1>:ud   0x0:ud                             
        mov (8|M0)               r83.0<1>:ud   0x0:ud                             
        mov (8|M0)               r82.0<1>:ud   0x0:ud                             
        mov (8|M0)               r81.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r80.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r79.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r78.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L496                  L13520                
L496:
        join (8|M0)                          L13520                                
L512:
// Preserve the caller's unaligned activation offset.
// r122 holds the shared block count, current block offset and token stride.
(W)     mov (1|M0) a0.0<1>:ud r2.5<0;1,0>:ud
(W)     mov (1|M0) r122.1<1>:ud r2.4<0;1,0>:ud
(W)     shl (1|M0) r122.2<1>:ud r2.0<0;1,0>:ud 2:w
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r2.3<0;1,0>:ud    0x1:uw             
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.3<0;1,0>:ud    0x2:uw             
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r2.3<0;1,0>:ud    0x3:uw             
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r2.3<0;1,0>:ud    0x4:uw             
(W)     mov (1|M0)               r95.0<1>:ud   0x0F0F0F0F:ud
        mov (8|M0)               r85.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r84.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r83.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r82.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r81.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r80.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r79.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r78.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r76.5<1>:d    0:w                              
(W&~f1.1) mov (1|M0) r122.0<1>:ud 0xFFFFFFFF:ud
(W)     mov (1|M0)               r120.9<1>:uw  f1.0<0;1,0>:uw                  
(W)     mov (1|M0)               r120.10<1>:uw  f0.1<0;1,0>:uw                 
(W)     mov (1|M0)               r120.11<1>:uw  f0.0<0;1,0>:uw                 
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.3<0;1,0>:ud    0x5:uw             
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r2.3<0;1,0>:ud    0x6:uw             
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r2.3<0;1,0>:ud    0x7:uw
// Each SIMD8 lane loads four consecutive floats of every 32-column group.
// r42..73 and r10..41 alternate between even and odd tokens.
L1256:
(W)     mov (1|M0) r0.0<1>:ud r76.4<0;1,0>:ud {I@1}
(W)     add (1|M0) r1.0<1>:ud r76.4<0;1,0>:ud 16:uw
(W)     add (1|M0) r3.0<1>:ud r76.4<0;1,0>:ud 48:uw
(W)     send.ugm (1|M0) r4 r0 null:0 a0.2 0x2210B500 {ExBSO,A@1,$0}
(W)     send.ugm (1|M0) r5 r1 null:0 a0.2 0x2210C500 {ExBSO,$1}
(W)     send.ugm (1|M0) r6 r3 null:0 a0.2 0x2240E500 {ExBSO,$2}
        shl (8|M0) r77.0<1>:ud r76.0<1;1,0>:uw 4:w
        add (8|M0) r77.0<1>:ud r77.0<1;1,0>:ud r122.1<0;1,0>:ud {I@1}
        add (8|M0) r93.0<1>:ud r77.0<1;1,0>:ud 128:uw {I@1}
        add (8|M0) r94.0<1>:ud r77.0<1;1,0>:ud 256:uw
        add (8|M0) r123.0<1>:ud r77.0<1;1,0>:ud 384:uw
        add (8|M0) r124.0<1>:ud r77.0<1;1,0>:ud 512:uw
        add (8|M0) r125.0<1>:ud r77.0<1;1,0>:ud 640:uw
        add (8|M0) r126.0<1>:ud r77.0<1;1,0>:ud 768:uw
        add (8|M0) r127.0<1>:ud r77.0<1;1,0>:ud 896:uw
        send.ugm (8|M0) r42 r77 null:0 a0.0 0x22403500 {ExBSO,A@1,$8}
        send.ugm (8|M0) r46 r93 null:0 a0.0 0x22403500 {ExBSO,$9}
        send.ugm (8|M0) r50 r94 null:0 a0.0 0x22403500 {ExBSO,$10}
        send.ugm (8|M0) r54 r123 null:0 a0.0 0x22403500 {ExBSO,$11}
        send.ugm (8|M0) r58 r124 null:0 a0.0 0x22403500 {ExBSO,$12}
        send.ugm (8|M0) r62 r125 null:0 a0.0 0x22403500 {ExBSO,$13}
        send.ugm (8|M0) r66 r126 null:0 a0.0 0x22403500 {ExBSO,$14}
        send.ugm (8|M0) r70 r127 null:0 a0.0 0x22403500 {ExBSO,$15}
        sync.nop null {$0.dst}
// Bytes 0..3 hold d and dmin. Decode eight 6-bit scales and minima from the next three words.
// The last four use a nibble from word 3 and two high bits from the corresponding earlier byte.
(W)     mov (2|M0) r23.0<1>:f r4.0<1;1,0>:hf
(W)     and (1|M0) r22.0<1>:ud r4.1<0;1,0>:ud 0x3F3F3F3F:ud
(W)     and (1|M0) r22.2<1>:ud r4.2<0;1,0>:ud 0x3F3F3F3F:ud
(W)     shr (1|M0) r22.1<1>:ud r4.1<0;1,0>:ud 2:w
(W)     shr (1|M0) r22.3<1>:ud r4.2<0;1,0>:ud 2:w
(W)     shr (1|M0) r23.2<1>:ud r4.3<0;1,0>:ud 4:w
(W)     and (1|M0) r22.1<1>:ud r22.1<0;1,0>:ud 0x30303030:ud {A@1}
(W)     and (1|M0) r22.3<1>:ud r22.3<0;1,0>:ud 0x30303030:ud {A@1}
(W)     bfn.0xF8 (1|M0) r22.1<1>:ud r4.3<0;0>:ud r95.0<0;0>:ud r22.1<0>:ud {A@1}
(W)     bfn.0xF8 (1|M0) r22.3<1>:ud r23.2<0;0>:ud r95.0<0;0>:ud r22.3<0>:ud {A@1}
        mov (8|M0) r24.0<4>:ub r22.0<1;1,0>:ub {A@1}
        mov (8|M0) r25.0<4>:ub r22.8<1;1,0>:ub {A@1}
        mov (8|M0) r24.0<1>:f r24.0<4;1,0>:ub {A@1}
        mov (8|M0) r25.0<1>:f r25.0<4;1,0>:ub {A@1}
        mul (8|M0) r24.0<1>:f r23.0<0;1,0>:f r24.0<1;1,0>:f {A@1}
        mul (8|M0) r25.0<1>:f r23.1<0;1,0>:f -r25.0<1;1,0>:f {A@1}
// In each byte, insert the fifth bit at bit 4 before converting to FP32.
// The four words per lane starting at byte 48 supply alternating low and high nibbles.
        sync.nop null {$1.dst}
        shl (8|M0) r26.0<1>:ud r5.0<1;1,0>:ud 4:w
        shl (8|M0) r27.0<1>:ud r5.0<1;1,0>:ud 3:w
        shl (8|M0) r28.0<1>:ud r5.0<1;1,0>:ud 2:w
        shl (8|M0) r29.0<1>:ud r5.0<1;1,0>:ud 1:w
        shl (8|M0) r30.0<1>:ud r5.0<1;1,0>:ud 0:w
        shr (8|M0) r31.0<1>:ud r5.0<1;1,0>:ud 1:w
        shr (8|M0) r32.0<1>:ud r5.0<1;1,0>:ud 2:w
        shr (8|M0) r33.0<1>:ud r5.0<1;1,0>:ud 3:w
        sync.nop null {$2.dst}
        shr (8|M0) r11.0<1>:ud r6.0<1;1,0>:ud 4:w
        shr (8|M0) r13.0<1>:ud r7.0<1;1,0>:ud 4:w
        shr (8|M0) r15.0<1>:ud r8.0<1;1,0>:ud 4:w
        shr (8|M0) r17.0<1>:ud r9.0<1;1,0>:ud 4:w
        and (8|M0) r26.0<1>:ud r26.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r27.0<1>:ud r27.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r28.0<1>:ud r28.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r29.0<1>:ud r29.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r30.0<1>:ud r30.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r31.0<1>:ud r31.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r32.0<1>:ud r32.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r33.0<1>:ud r33.0<1;1,0>:ud 0x10101010:ud
        bfn.0xF8 (8|M0) r10.0<1>:ud r6.0<1;0>:ud r95.0<0;0>:ud r26.0<1>:ud
        bfn.0xF8 (8|M0) r11.0<1>:ud r11.0<1;0>:ud r95.0<0;0>:ud r27.0<1>:ud
        bfn.0xF8 (8|M0) r12.0<1>:ud r7.0<1;0>:ud r95.0<0;0>:ud r28.0<1>:ud
        bfn.0xF8 (8|M0) r13.0<1>:ud r13.0<1;0>:ud r95.0<0;0>:ud r29.0<1>:ud
        bfn.0xF8 (8|M0) r14.0<1>:ud r8.0<1;0>:ud r95.0<0;0>:ud r30.0<1>:ud
        bfn.0xF8 (8|M0) r15.0<1>:ud r15.0<1;0>:ud r95.0<0;0>:ud r31.0<1>:ud
        bfn.0xF8 (8|M0) r16.0<1>:ud r9.0<1;0>:ud r95.0<0;0>:ud r32.0<1>:ud
        bfn.0xF8 (8|M0) r17.0<1>:ud r17.0<1;0>:ud r95.0<0;0>:ud r33.0<1>:ud
        sync.nop null {A@1}
        mov (8|M0) r89.0<4>:ub r10.3<4;1,0>:ub
        mov (8|M0) r87.0<4>:ub r11.3<4;1,0>:ub
        mov (8|M0) r86.0<4>:ub r12.3<4;1,0>:ub
        mov (8|M0) r97.0<4>:ub r13.3<4;1,0>:ub
        mov (8|M0) r107.0<4>:ub r14.3<4;1,0>:ub
        mov (8|M0) r104.0<4>:ub r15.3<4;1,0>:ub
        mov (8|M0) r102.0<4>:ub r16.3<4;1,0>:ub
        mov (8|M0) r101.0<4>:ub r17.3<4;1,0>:ub
        mov (8|M0) r90.0<4>:ub r10.2<4;1,0>:ub
        mov (8|M0) r88.0<4>:ub r11.2<4;1,0>:ub
        mov (8|M0) r98.0<4>:ub r12.2<4;1,0>:ub
        mov (8|M0) r111.0<4>:ub r13.2<4;1,0>:ub
        mov (8|M0) r108.0<4>:ub r14.2<4;1,0>:ub
        mov (8|M0) r105.0<4>:ub r15.2<4;1,0>:ub
        mov (8|M0) r103.0<4>:ub r16.2<4;1,0>:ub
        mov (8|M0) r115.0<4>:ub r17.2<4;1,0>:ub
        mov (8|M0) r91.0<4>:ub r10.1<4;1,0>:ub
        mov (8|M0) r96.0<4>:ub r11.1<4;1,0>:ub
        mov (8|M0) r100.0<4>:ub r12.1<4;1,0>:ub
        mov (8|M0) r112.0<4>:ub r13.1<4;1,0>:ub
        mov (8|M0) r109.0<4>:ub r14.1<4;1,0>:ub
        mov (8|M0) r106.0<4>:ub r15.1<4;1,0>:ub
        mov (8|M0) r116.0<4>:ub r16.1<4;1,0>:ub
        mov (8|M0) r118.0<4>:ub r17.1<4;1,0>:ub
        mov (8|M0) r89.0<1>:f r89.0<4;1,0>:ub
        mov (8|M0) r87.0<1>:f r87.0<4;1,0>:ub
        mov (8|M0) r86.0<1>:f r86.0<4;1,0>:ub
        mov (8|M0) r97.0<1>:f r97.0<4;1,0>:ub
        mov (8|M0) r107.0<1>:f r107.0<4;1,0>:ub
        mov (8|M0) r104.0<1>:f r104.0<4;1,0>:ub
        mov (8|M0) r102.0<1>:f r102.0<4;1,0>:ub
        mov (8|M0) r101.0<1>:f r101.0<4;1,0>:ub
        mov (8|M0) r90.0<1>:f r90.0<4;1,0>:ub
        mov (8|M0) r88.0<1>:f r88.0<4;1,0>:ub
        mov (8|M0) r98.0<1>:f r98.0<4;1,0>:ub
        mov (8|M0) r111.0<1>:f r111.0<4;1,0>:ub
        mov (8|M0) r108.0<1>:f r108.0<4;1,0>:ub
        mov (8|M0) r105.0<1>:f r105.0<4;1,0>:ub
        mov (8|M0) r103.0<1>:f r103.0<4;1,0>:ub
        mov (8|M0) r115.0<1>:f r115.0<4;1,0>:ub
        mov (8|M0) r91.0<1>:f r91.0<4;1,0>:ub
        mov (8|M0) r96.0<1>:f r96.0<4;1,0>:ub
        mov (8|M0) r100.0<1>:f r100.0<4;1,0>:ub
        mov (8|M0) r112.0<1>:f r112.0<4;1,0>:ub
        mov (8|M0) r109.0<1>:f r109.0<4;1,0>:ub
        mov (8|M0) r106.0<1>:f r106.0<4;1,0>:ub
        mov (8|M0) r116.0<1>:f r116.0<4;1,0>:ub
        mov (8|M0) r118.0<1>:f r118.0<4;1,0>:ub
        mov (8|M0) r92.0<1>:f r10.0<4;1,0>:ub
        mov (8|M0) r99.0<1>:f r11.0<4;1,0>:ub
        mov (8|M0) r114.0<1>:f r12.0<4;1,0>:ub
        mov (8|M0) r113.0<1>:f r13.0<4;1,0>:ub
        mov (8|M0) r110.0<1>:f r14.0<4;1,0>:ub
        mov (8|M0) r117.0<1>:f r15.0<4;1,0>:ub
        mov (8|M0) r119.0<1>:f r16.0<4;1,0>:ub
        mov (8|M0) r121.0<1>:f r17.0<4;1,0>:ub
        mad (8|M0) r89.0<1>:f r25.0<0;0>:f r89.0<1;0>:f r24.0<0>:f
        mad (8|M0) r87.0<1>:f r25.1<0;0>:f r87.0<1;0>:f r24.1<0>:f
        mad (8|M0) r86.0<1>:f r25.2<0;0>:f r86.0<1;0>:f r24.2<0>:f
        mad (8|M0) r97.0<1>:f r25.3<0;0>:f r97.0<1;0>:f r24.3<0>:f
        mad (8|M0) r107.0<1>:f r25.4<0;0>:f r107.0<1;0>:f r24.4<0>:f
        mad (8|M0) r104.0<1>:f r25.5<0;0>:f r104.0<1;0>:f r24.5<0>:f
        mad (8|M0) r102.0<1>:f r25.6<0;0>:f r102.0<1;0>:f r24.6<0>:f
        mad (8|M0) r101.0<1>:f r25.7<0;0>:f r101.0<1;0>:f r24.7<0>:f
        mad (8|M0) r90.0<1>:f r25.0<0;0>:f r90.0<1;0>:f r24.0<0>:f
        mad (8|M0) r88.0<1>:f r25.1<0;0>:f r88.0<1;0>:f r24.1<0>:f
        mad (8|M0) r98.0<1>:f r25.2<0;0>:f r98.0<1;0>:f r24.2<0>:f
        mad (8|M0) r111.0<1>:f r25.3<0;0>:f r111.0<1;0>:f r24.3<0>:f
        mad (8|M0) r108.0<1>:f r25.4<0;0>:f r108.0<1;0>:f r24.4<0>:f
        mad (8|M0) r105.0<1>:f r25.5<0;0>:f r105.0<1;0>:f r24.5<0>:f
        mad (8|M0) r103.0<1>:f r25.6<0;0>:f r103.0<1;0>:f r24.6<0>:f
        mad (8|M0) r115.0<1>:f r25.7<0;0>:f r115.0<1;0>:f r24.7<0>:f
        mad (8|M0) r91.0<1>:f r25.0<0;0>:f r91.0<1;0>:f r24.0<0>:f
        mad (8|M0) r96.0<1>:f r25.1<0;0>:f r96.0<1;0>:f r24.1<0>:f
        mad (8|M0) r100.0<1>:f r25.2<0;0>:f r100.0<1;0>:f r24.2<0>:f
        mad (8|M0) r112.0<1>:f r25.3<0;0>:f r112.0<1;0>:f r24.3<0>:f
        mad (8|M0) r109.0<1>:f r25.4<0;0>:f r109.0<1;0>:f r24.4<0>:f
        mad (8|M0) r106.0<1>:f r25.5<0;0>:f r106.0<1;0>:f r24.5<0>:f
        mad (8|M0) r116.0<1>:f r25.6<0;0>:f r116.0<1;0>:f r24.6<0>:f
        mad (8|M0) r118.0<1>:f r25.7<0;0>:f r118.0<1;0>:f r24.7<0>:f
        mad (8|M0) r92.0<1>:f r25.0<0;0>:f r92.0<1;0>:f r24.0<0>:f
        mad (8|M0) r99.0<1>:f r25.1<0;0>:f r99.0<1;0>:f r24.1<0>:f
        mad (8|M0) r114.0<1>:f r25.2<0;0>:f r114.0<1;0>:f r24.2<0>:f
        mad (8|M0) r113.0<1>:f r25.3<0;0>:f r113.0<1;0>:f r24.3<0>:f
        mad (8|M0) r110.0<1>:f r25.4<0;0>:f r110.0<1;0>:f r24.4<0>:f
        mad (8|M0) r117.0<1>:f r25.5<0;0>:f r117.0<1;0>:f r24.5<0>:f
        mad (8|M0) r119.0<1>:f r25.6<0;0>:f r119.0<1;0>:f r24.6<0>:f
        mad (8|M0) r121.0<1>:f r25.7<0;0>:f r121.0<1;0>:f r24.7<0>:f
// A shared embedding needs only token zero until the residual half.
// With a single token the same skip holds for all blocks.
(W)     cmp (8|M0) (lt)f1.1 null<1>:ud r76.5<0;1,0>:ud r122.0<0;1,0>:ud
(W&f1.1) jmpi Ldot0
L5960:
        add (8|M0) r77.0<1>:ud r77.0<1;1,0>:ud r122.2<0;1,0>:ud {$8.src}
        add (8|M0) r93.0<1>:ud r93.0<1;1,0>:ud r122.2<0;1,0>:ud {$9.src}
        add (8|M0) r94.0<1>:ud r94.0<1;1,0>:ud r122.2<0;1,0>:ud {$10.src}
        add (8|M0) r123.0<1>:ud r123.0<1;1,0>:ud r122.2<0;1,0>:ud {$11.src}
        add (8|M0) r124.0<1>:ud r124.0<1;1,0>:ud r122.2<0;1,0>:ud {$12.src}
        add (8|M0) r125.0<1>:ud r125.0<1;1,0>:ud r122.2<0;1,0>:ud {$13.src}
        add (8|M0) r126.0<1>:ud r126.0<1;1,0>:ud r122.2<0;1,0>:ud {$14.src}
        add (8|M0) r127.0<1>:ud r127.0<1;1,0>:ud r122.2<0;1,0>:ud {$15.src}
        send.ugm (8|M0) r10 r77 null:0 a0.0 0x22403500 {ExBSO,A@1,$0}
        send.ugm (8|M0) r14 r93 null:0 a0.0 0x22403500 {ExBSO,$1}
        send.ugm (8|M0) r18 r94 null:0 a0.0 0x22403500 {ExBSO,$2}
        send.ugm (8|M0) r22 r123 null:0 a0.0 0x22403500 {ExBSO,$3}
        send.ugm (8|M0) r26 r124 null:0 a0.0 0x22403500 {ExBSO,$4}
        send.ugm (8|M0) r30 r125 null:0 a0.0 0x22403500 {ExBSO,$5}
        send.ugm (8|M0) r34 r126 null:0 a0.0 0x22403500 {ExBSO,$6}
        send.ugm (8|M0) r38 r127 null:0 a0.0 0x22403500 {ExBSO,$7}
Ldot0:
        mul (8|M0)               acc0.0<1>:f   r89.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted,$8.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r44.0<1;0>:f      r90.0<1>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r43.0<1;0>:f      r91.0<1>:f
        mul (8|M0)               acc1.0<1>:f   r87.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted,$9.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r42.0<1;0>:f      r92.0<1>:f
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r48.0<1;0>:f      r88.0<1>:f
        add (8|M0)               acc0.0<1>:f   r78.0<1;1,0>:f    acc0.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r47.0<1;0>:f      r96.0<1>:f
        mul (8|M0)               acc2.0<1>:f   r86.0<1;1,0>:f    r53.0<1;1,0>:f   {Compacted,$10.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r46.0<1;0>:f      r99.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r52.0<1;0>:f      r98.0<1>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r51.0<1;0>:f      r100.0<1>:f
        mul (8|M0)               acc2.0<1>:f   r97.0<1;1,0>:f    r57.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r50.0<1;0>:f      r114.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r56.0<1;0>:f      r111.0<1>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r55.0<1;0>:f      r112.0<1>:f
        mul (8|M0)               acc2.0<1>:f   r107.0<1;1,0>:f   r61.0<1;1,0>:f   {Compacted,$12.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r54.0<1;0>:f      r113.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r60.0<1;0>:f      r108.0<1>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r59.0<1;0>:f      r109.0<1>:f
        mul (8|M0)               acc2.0<1>:f   r104.0<1;1,0>:f   r65.0<1;1,0>:f   {Compacted,$13.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r58.0<1;0>:f      r110.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r64.0<1;0>:f      r105.0<1>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r63.0<1;0>:f      r106.0<1>:f
        mul (8|M0)               acc2.0<1>:f   r102.0<1;1,0>:f   r69.0<1;1,0>:f   {Compacted,$14.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r62.0<1;0>:f      r117.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r68.0<1;0>:f      r103.0<1>:f
        mul (8|M0)               acc3.0<1>:f   r101.0<1;1,0>:f   r73.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r67.0<1;0>:f      r116.0<1>:f
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r72.0<1;0>:f      r115.0<1>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r66.0<1;0>:f      r119.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r71.0<1;0>:f      r118.0<1>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r70.0<1;0>:f      r121.0<1>:f
        add (8|M0)               r78.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
(W&f1.1) jmpi Lshared
(W)     mov (1|M0) f1.1<1>:uw r120.9<0;1,0>:uw
// Prefetch token 2 if present, then accumulate token 1.
(W&~f1.1) jmpi Ldot1
        add (8|M0) r77.0<1>:ud r77.0<1;1,0>:ud r122.2<0;1,0>:ud {$0.src}
        add (8|M0) r93.0<1>:ud r93.0<1;1,0>:ud r122.2<0;1,0>:ud {$1.src}
        add (8|M0) r94.0<1>:ud r94.0<1;1,0>:ud r122.2<0;1,0>:ud {$2.src}
        add (8|M0) r123.0<1>:ud r123.0<1;1,0>:ud r122.2<0;1,0>:ud {$3.src}
        add (8|M0) r124.0<1>:ud r124.0<1;1,0>:ud r122.2<0;1,0>:ud {$4.src}
        add (8|M0) r125.0<1>:ud r125.0<1;1,0>:ud r122.2<0;1,0>:ud {$5.src}
        add (8|M0) r126.0<1>:ud r126.0<1;1,0>:ud r122.2<0;1,0>:ud {$6.src}
        add (8|M0) r127.0<1>:ud r127.0<1;1,0>:ud r122.2<0;1,0>:ud {$7.src}
        send.ugm (8|M0) r42 r77 null:0 a0.0 0x22403500 {ExBSO,A@1,$8}
        send.ugm (8|M0) r46 r93 null:0 a0.0 0x22403500 {ExBSO,$9}
        send.ugm (8|M0) r50 r94 null:0 a0.0 0x22403500 {ExBSO,$10}
        send.ugm (8|M0) r54 r123 null:0 a0.0 0x22403500 {ExBSO,$11}
        send.ugm (8|M0) r58 r124 null:0 a0.0 0x22403500 {ExBSO,$12}
        send.ugm (8|M0) r62 r125 null:0 a0.0 0x22403500 {ExBSO,$13}
        send.ugm (8|M0) r66 r126 null:0 a0.0 0x22403500 {ExBSO,$14}
        send.ugm (8|M0) r70 r127 null:0 a0.0 0x22403500 {ExBSO,$15}
Ldot1:
        mul (8|M0)               acc0.0<1>:f   r89.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$0.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r90.0<1>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r11.0<1;0>:f      r91.0<1>:f
        mul (8|M0)               acc1.0<1>:f   r87.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,$1.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r92.0<1>:f
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r16.0<1;0>:f      r88.0<1>:f
        add (8|M0)               acc0.0<1>:f   r79.0<1;1,0>:f    acc0.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r15.0<1;0>:f      r96.0<1>:f
        mul (8|M0)               acc2.0<1>:f   r86.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r14.0<1;0>:f      r99.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r20.0<1;0>:f      r98.0<1>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r19.0<1;0>:f      r100.0<1>:f
        mul (8|M0)               acc2.0<1>:f   r97.0<1;1,0>:f    r25.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r18.0<1;0>:f      r114.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r24.0<1;0>:f      r111.0<1>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r23.0<1;0>:f      r112.0<1>:f
        mul (8|M0)               acc2.0<1>:f   r107.0<1;1,0>:f   r29.0<1;1,0>:f   {Compacted,$4.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r22.0<1;0>:f      r113.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r108.0<1>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r27.0<1;0>:f      r109.0<1>:f
        mul (8|M0)               acc2.0<1>:f   r104.0<1;1,0>:f   r33.0<1;1,0>:f   {Compacted,$5.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r26.0<1;0>:f      r110.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r105.0<1>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r31.0<1;0>:f      r106.0<1>:f
        mul (8|M0)               acc2.0<1>:f   r102.0<1;1,0>:f   r37.0<1;1,0>:f   {Compacted,$6.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r30.0<1;0>:f      r117.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r36.0<1;0>:f      r103.0<1>:f
        mul (8|M0)               acc3.0<1>:f   r101.0<1;1,0>:f   r41.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r35.0<1;0>:f      r116.0<1>:f
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r40.0<1;0>:f      r115.0<1>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r34.0<1;0>:f      r119.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r39.0<1;0>:f      r118.0<1>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r38.0<1;0>:f      r121.0<1>:f
        add (8|M0)               r79.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
(~f1.1) goto (8|M0)                          L13384                  L13384
(W)     mov (1|M0) f1.1<1>:uw r120.10<0;1,0>:uw
// Prefetch token 3 if present, then accumulate token 2.
(W&~f1.1) jmpi Ldot2
        add (8|M0) r77.0<1>:ud r77.0<1;1,0>:ud r122.2<0;1,0>:ud {$8.src}
        add (8|M0) r93.0<1>:ud r93.0<1;1,0>:ud r122.2<0;1,0>:ud {$9.src}
        add (8|M0) r94.0<1>:ud r94.0<1;1,0>:ud r122.2<0;1,0>:ud {$10.src}
        add (8|M0) r123.0<1>:ud r123.0<1;1,0>:ud r122.2<0;1,0>:ud {$11.src}
        add (8|M0) r124.0<1>:ud r124.0<1;1,0>:ud r122.2<0;1,0>:ud {$12.src}
        add (8|M0) r125.0<1>:ud r125.0<1;1,0>:ud r122.2<0;1,0>:ud {$13.src}
        add (8|M0) r126.0<1>:ud r126.0<1;1,0>:ud r122.2<0;1,0>:ud {$14.src}
        add (8|M0) r127.0<1>:ud r127.0<1;1,0>:ud r122.2<0;1,0>:ud {$15.src}
        send.ugm (8|M0) r10 r77 null:0 a0.0 0x22403500 {ExBSO,A@1,$0}
        send.ugm (8|M0) r14 r93 null:0 a0.0 0x22403500 {ExBSO,$1}
        send.ugm (8|M0) r18 r94 null:0 a0.0 0x22403500 {ExBSO,$2}
        send.ugm (8|M0) r22 r123 null:0 a0.0 0x22403500 {ExBSO,$3}
        send.ugm (8|M0) r26 r124 null:0 a0.0 0x22403500 {ExBSO,$4}
        send.ugm (8|M0) r30 r125 null:0 a0.0 0x22403500 {ExBSO,$5}
        send.ugm (8|M0) r34 r126 null:0 a0.0 0x22403500 {ExBSO,$6}
        send.ugm (8|M0) r38 r127 null:0 a0.0 0x22403500 {ExBSO,$7}
Ldot2:
        mul (8|M0)               acc0.0<1>:f   r89.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted,$8.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r44.0<1;0>:f      r90.0<1>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r43.0<1;0>:f      r91.0<1>:f
        mul (8|M0)               acc1.0<1>:f   r87.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted,$9.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r42.0<1;0>:f      r92.0<1>:f
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r48.0<1;0>:f      r88.0<1>:f
        add (8|M0)               acc0.0<1>:f   r80.0<1;1,0>:f    acc0.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r47.0<1;0>:f      r96.0<1>:f
        mul (8|M0)               acc2.0<1>:f   r86.0<1;1,0>:f    r53.0<1;1,0>:f   {Compacted,$10.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r46.0<1;0>:f      r99.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r52.0<1;0>:f      r98.0<1>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r51.0<1;0>:f      r100.0<1>:f
        mul (8|M0)               acc2.0<1>:f   r97.0<1;1,0>:f    r57.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r50.0<1;0>:f      r114.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r56.0<1;0>:f      r111.0<1>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r55.0<1;0>:f      r112.0<1>:f
        mul (8|M0)               acc2.0<1>:f   r107.0<1;1,0>:f   r61.0<1;1,0>:f   {Compacted,$12.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r54.0<1;0>:f      r113.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r60.0<1;0>:f      r108.0<1>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r59.0<1;0>:f      r109.0<1>:f
        mul (8|M0)               acc2.0<1>:f   r104.0<1;1,0>:f   r65.0<1;1,0>:f   {Compacted,$13.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r58.0<1;0>:f      r110.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r64.0<1;0>:f      r105.0<1>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r63.0<1;0>:f      r106.0<1>:f
        mul (8|M0)               acc2.0<1>:f   r102.0<1;1,0>:f   r69.0<1;1,0>:f   {Compacted,$14.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r62.0<1;0>:f      r117.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r68.0<1;0>:f      r103.0<1>:f
        mul (8|M0)               acc3.0<1>:f   r101.0<1;1,0>:f   r73.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r67.0<1;0>:f      r116.0<1>:f
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r72.0<1;0>:f      r115.0<1>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r66.0<1;0>:f      r119.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r71.0<1;0>:f      r118.0<1>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r70.0<1;0>:f      r121.0<1>:f
        add (8|M0)               r80.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
(~f1.1) goto (8|M0)                          L13384                  L13384
(W)     mov (1|M0) f1.1<1>:uw r120.11<0;1,0>:uw
// Prefetch token 4 if present, then accumulate token 3.
(W&~f1.1) jmpi Ldot3
        add (8|M0) r77.0<1>:ud r77.0<1;1,0>:ud r122.2<0;1,0>:ud {$0.src}
        add (8|M0) r93.0<1>:ud r93.0<1;1,0>:ud r122.2<0;1,0>:ud {$1.src}
        add (8|M0) r94.0<1>:ud r94.0<1;1,0>:ud r122.2<0;1,0>:ud {$2.src}
        add (8|M0) r123.0<1>:ud r123.0<1;1,0>:ud r122.2<0;1,0>:ud {$3.src}
        add (8|M0) r124.0<1>:ud r124.0<1;1,0>:ud r122.2<0;1,0>:ud {$4.src}
        add (8|M0) r125.0<1>:ud r125.0<1;1,0>:ud r122.2<0;1,0>:ud {$5.src}
        add (8|M0) r126.0<1>:ud r126.0<1;1,0>:ud r122.2<0;1,0>:ud {$6.src}
        add (8|M0) r127.0<1>:ud r127.0<1;1,0>:ud r122.2<0;1,0>:ud {$7.src}
        send.ugm (8|M0) r42 r77 null:0 a0.0 0x22403500 {ExBSO,A@1,$8}
        send.ugm (8|M0) r46 r93 null:0 a0.0 0x22403500 {ExBSO,$9}
        send.ugm (8|M0) r50 r94 null:0 a0.0 0x22403500 {ExBSO,$10}
        send.ugm (8|M0) r54 r123 null:0 a0.0 0x22403500 {ExBSO,$11}
        send.ugm (8|M0) r58 r124 null:0 a0.0 0x22403500 {ExBSO,$12}
        send.ugm (8|M0) r62 r125 null:0 a0.0 0x22403500 {ExBSO,$13}
        send.ugm (8|M0) r66 r126 null:0 a0.0 0x22403500 {ExBSO,$14}
        send.ugm (8|M0) r70 r127 null:0 a0.0 0x22403500 {ExBSO,$15}
Ldot3:
        mul (8|M0)               acc0.0<1>:f   r89.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$0.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r90.0<1>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r11.0<1;0>:f      r91.0<1>:f
        mul (8|M0)               acc1.0<1>:f   r87.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,$1.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r92.0<1>:f
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r16.0<1;0>:f      r88.0<1>:f
        add (8|M0)               acc0.0<1>:f   r81.0<1;1,0>:f    acc0.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r15.0<1;0>:f      r96.0<1>:f
        mul (8|M0)               acc2.0<1>:f   r86.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r14.0<1;0>:f      r99.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r20.0<1;0>:f      r98.0<1>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r19.0<1;0>:f      r100.0<1>:f
        mul (8|M0)               acc2.0<1>:f   r97.0<1;1,0>:f    r25.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r18.0<1;0>:f      r114.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r24.0<1;0>:f      r111.0<1>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r23.0<1;0>:f      r112.0<1>:f
        mul (8|M0)               acc2.0<1>:f   r107.0<1;1,0>:f   r29.0<1;1,0>:f   {Compacted,$4.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r22.0<1;0>:f      r113.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r108.0<1>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r27.0<1;0>:f      r109.0<1>:f
        mul (8|M0)               acc2.0<1>:f   r104.0<1;1,0>:f   r33.0<1;1,0>:f   {Compacted,$5.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r26.0<1;0>:f      r110.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r105.0<1>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r31.0<1;0>:f      r106.0<1>:f
        mul (8|M0)               acc2.0<1>:f   r102.0<1;1,0>:f   r37.0<1;1,0>:f   {Compacted,$6.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r30.0<1;0>:f      r117.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r36.0<1;0>:f      r103.0<1>:f
        mul (8|M0)               acc3.0<1>:f   r101.0<1;1,0>:f   r41.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r35.0<1;0>:f      r116.0<1>:f
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r40.0<1;0>:f      r115.0<1>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r34.0<1;0>:f      r119.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r39.0<1;0>:f      r118.0<1>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r38.0<1;0>:f      r121.0<1>:f
        add (8|M0)               r81.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
(~f1.1) goto (8|M0)                          L13384                  L13384
// Prefetch token 5 if present, then accumulate token 4.
(W&~f1.0) jmpi Ldot4
        add (8|M0) r77.0<1>:ud r77.0<1;1,0>:ud r122.2<0;1,0>:ud {$8.src}
        add (8|M0) r93.0<1>:ud r93.0<1;1,0>:ud r122.2<0;1,0>:ud {$9.src}
        add (8|M0) r94.0<1>:ud r94.0<1;1,0>:ud r122.2<0;1,0>:ud {$10.src}
        add (8|M0) r123.0<1>:ud r123.0<1;1,0>:ud r122.2<0;1,0>:ud {$11.src}
        add (8|M0) r124.0<1>:ud r124.0<1;1,0>:ud r122.2<0;1,0>:ud {$12.src}
        add (8|M0) r125.0<1>:ud r125.0<1;1,0>:ud r122.2<0;1,0>:ud {$13.src}
        add (8|M0) r126.0<1>:ud r126.0<1;1,0>:ud r122.2<0;1,0>:ud {$14.src}
        add (8|M0) r127.0<1>:ud r127.0<1;1,0>:ud r122.2<0;1,0>:ud {$15.src}
        send.ugm (8|M0) r10 r77 null:0 a0.0 0x22403500 {ExBSO,A@1,$0}
        send.ugm (8|M0) r14 r93 null:0 a0.0 0x22403500 {ExBSO,$1}
        send.ugm (8|M0) r18 r94 null:0 a0.0 0x22403500 {ExBSO,$2}
        send.ugm (8|M0) r22 r123 null:0 a0.0 0x22403500 {ExBSO,$3}
        send.ugm (8|M0) r26 r124 null:0 a0.0 0x22403500 {ExBSO,$4}
        send.ugm (8|M0) r30 r125 null:0 a0.0 0x22403500 {ExBSO,$5}
        send.ugm (8|M0) r34 r126 null:0 a0.0 0x22403500 {ExBSO,$6}
        send.ugm (8|M0) r38 r127 null:0 a0.0 0x22403500 {ExBSO,$7}
Ldot4:
        mul (8|M0)               acc0.0<1>:f   r89.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted,$8.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r44.0<1;0>:f      r90.0<1>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r43.0<1;0>:f      r91.0<1>:f
        mul (8|M0)               acc1.0<1>:f   r87.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted,$9.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r42.0<1;0>:f      r92.0<1>:f
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r48.0<1;0>:f      r88.0<1>:f
        add (8|M0)               acc0.0<1>:f   r82.0<1;1,0>:f    acc0.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r47.0<1;0>:f      r96.0<1>:f
        mul (8|M0)               acc2.0<1>:f   r86.0<1;1,0>:f    r53.0<1;1,0>:f   {Compacted,$10.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r46.0<1;0>:f      r99.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r52.0<1;0>:f      r98.0<1>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r51.0<1;0>:f      r100.0<1>:f
        mul (8|M0)               acc2.0<1>:f   r97.0<1;1,0>:f    r57.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r50.0<1;0>:f      r114.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r56.0<1;0>:f      r111.0<1>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r55.0<1;0>:f      r112.0<1>:f
        mul (8|M0)               acc2.0<1>:f   r107.0<1;1,0>:f   r61.0<1;1,0>:f   {Compacted,$12.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r54.0<1;0>:f      r113.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r60.0<1;0>:f      r108.0<1>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r59.0<1;0>:f      r109.0<1>:f
        mul (8|M0)               acc2.0<1>:f   r104.0<1;1,0>:f   r65.0<1;1,0>:f   {Compacted,$13.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r58.0<1;0>:f      r110.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r64.0<1;0>:f      r105.0<1>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r63.0<1;0>:f      r106.0<1>:f
        mul (8|M0)               acc2.0<1>:f   r102.0<1;1,0>:f   r69.0<1;1,0>:f   {Compacted,$14.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r62.0<1;0>:f      r117.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r68.0<1;0>:f      r103.0<1>:f
        mul (8|M0)               acc3.0<1>:f   r101.0<1;1,0>:f   r73.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r67.0<1;0>:f      r116.0<1>:f
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r72.0<1;0>:f      r115.0<1>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r66.0<1;0>:f      r119.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r71.0<1;0>:f      r118.0<1>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r70.0<1;0>:f      r121.0<1>:f
        add (8|M0)               r82.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
(~f1.0) goto (8|M0)                          L13384                  L13384
// Prefetch token 6 if present, then accumulate token 5.
(W&~f0.1) jmpi Ldot5
        add (8|M0) r77.0<1>:ud r77.0<1;1,0>:ud r122.2<0;1,0>:ud {$0.src}
        add (8|M0) r93.0<1>:ud r93.0<1;1,0>:ud r122.2<0;1,0>:ud {$1.src}
        add (8|M0) r94.0<1>:ud r94.0<1;1,0>:ud r122.2<0;1,0>:ud {$2.src}
        add (8|M0) r123.0<1>:ud r123.0<1;1,0>:ud r122.2<0;1,0>:ud {$3.src}
        add (8|M0) r124.0<1>:ud r124.0<1;1,0>:ud r122.2<0;1,0>:ud {$4.src}
        add (8|M0) r125.0<1>:ud r125.0<1;1,0>:ud r122.2<0;1,0>:ud {$5.src}
        add (8|M0) r126.0<1>:ud r126.0<1;1,0>:ud r122.2<0;1,0>:ud {$6.src}
        add (8|M0) r127.0<1>:ud r127.0<1;1,0>:ud r122.2<0;1,0>:ud {$7.src}
        send.ugm (8|M0) r42 r77 null:0 a0.0 0x22403500 {ExBSO,A@1,$8}
        send.ugm (8|M0) r46 r93 null:0 a0.0 0x22403500 {ExBSO,$9}
        send.ugm (8|M0) r50 r94 null:0 a0.0 0x22403500 {ExBSO,$10}
        send.ugm (8|M0) r54 r123 null:0 a0.0 0x22403500 {ExBSO,$11}
        send.ugm (8|M0) r58 r124 null:0 a0.0 0x22403500 {ExBSO,$12}
        send.ugm (8|M0) r62 r125 null:0 a0.0 0x22403500 {ExBSO,$13}
        send.ugm (8|M0) r66 r126 null:0 a0.0 0x22403500 {ExBSO,$14}
        send.ugm (8|M0) r70 r127 null:0 a0.0 0x22403500 {ExBSO,$15}
Ldot5:
        mul (8|M0)               acc0.0<1>:f   r89.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$0.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r90.0<1>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r11.0<1;0>:f      r91.0<1>:f
        mul (8|M0)               acc1.0<1>:f   r87.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,$1.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r92.0<1>:f
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r16.0<1;0>:f      r88.0<1>:f
        add (8|M0)               acc0.0<1>:f   r83.0<1;1,0>:f    acc0.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r15.0<1;0>:f      r96.0<1>:f
        mul (8|M0)               acc2.0<1>:f   r86.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r14.0<1;0>:f      r99.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r20.0<1;0>:f      r98.0<1>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r19.0<1;0>:f      r100.0<1>:f
        mul (8|M0)               acc2.0<1>:f   r97.0<1;1,0>:f    r25.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r18.0<1;0>:f      r114.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r24.0<1;0>:f      r111.0<1>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r23.0<1;0>:f      r112.0<1>:f
        mul (8|M0)               acc2.0<1>:f   r107.0<1;1,0>:f   r29.0<1;1,0>:f   {Compacted,$4.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r22.0<1;0>:f      r113.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r108.0<1>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r27.0<1;0>:f      r109.0<1>:f
        mul (8|M0)               acc2.0<1>:f   r104.0<1;1,0>:f   r33.0<1;1,0>:f   {Compacted,$5.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r26.0<1;0>:f      r110.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r105.0<1>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r31.0<1;0>:f      r106.0<1>:f
        mul (8|M0)               acc2.0<1>:f   r102.0<1;1,0>:f   r37.0<1;1,0>:f   {Compacted,$6.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r30.0<1;0>:f      r117.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r36.0<1;0>:f      r103.0<1>:f
        mul (8|M0)               acc3.0<1>:f   r101.0<1;1,0>:f   r41.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r35.0<1;0>:f      r116.0<1>:f
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r40.0<1;0>:f      r115.0<1>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r34.0<1;0>:f      r119.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r39.0<1;0>:f      r118.0<1>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r38.0<1;0>:f      r121.0<1>:f
        add (8|M0)               r83.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
(~f0.1) goto (8|M0)                          L13384                  L13384
// Prefetch token 7 if present, then accumulate token 6.
(W&~f0.0) jmpi Ldot6
        add (8|M0) r77.0<1>:ud r77.0<1;1,0>:ud r122.2<0;1,0>:ud {$8.src}
        add (8|M0) r93.0<1>:ud r93.0<1;1,0>:ud r122.2<0;1,0>:ud {$9.src}
        add (8|M0) r94.0<1>:ud r94.0<1;1,0>:ud r122.2<0;1,0>:ud {$10.src}
        add (8|M0) r123.0<1>:ud r123.0<1;1,0>:ud r122.2<0;1,0>:ud {$11.src}
        add (8|M0) r124.0<1>:ud r124.0<1;1,0>:ud r122.2<0;1,0>:ud {$12.src}
        add (8|M0) r125.0<1>:ud r125.0<1;1,0>:ud r122.2<0;1,0>:ud {$13.src}
        add (8|M0) r126.0<1>:ud r126.0<1;1,0>:ud r122.2<0;1,0>:ud {$14.src}
        add (8|M0) r127.0<1>:ud r127.0<1;1,0>:ud r122.2<0;1,0>:ud {$15.src}
        send.ugm (8|M0) r10 r77 null:0 a0.0 0x22403500 {ExBSO,A@1,$0}
        send.ugm (8|M0) r14 r93 null:0 a0.0 0x22403500 {ExBSO,$1}
        send.ugm (8|M0) r18 r94 null:0 a0.0 0x22403500 {ExBSO,$2}
        send.ugm (8|M0) r22 r123 null:0 a0.0 0x22403500 {ExBSO,$3}
        send.ugm (8|M0) r26 r124 null:0 a0.0 0x22403500 {ExBSO,$4}
        send.ugm (8|M0) r30 r125 null:0 a0.0 0x22403500 {ExBSO,$5}
        send.ugm (8|M0) r34 r126 null:0 a0.0 0x22403500 {ExBSO,$6}
        send.ugm (8|M0) r38 r127 null:0 a0.0 0x22403500 {ExBSO,$7}
Ldot6:
        mul (8|M0)               acc0.0<1>:f   r89.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted,$8.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r44.0<1;0>:f      r90.0<1>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r43.0<1;0>:f      r91.0<1>:f
        mul (8|M0)               acc1.0<1>:f   r87.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted,$9.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r42.0<1;0>:f      r92.0<1>:f
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r48.0<1;0>:f      r88.0<1>:f
        add (8|M0)               acc0.0<1>:f   r84.0<1;1,0>:f    acc0.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r47.0<1;0>:f      r96.0<1>:f
        mul (8|M0)               acc2.0<1>:f   r86.0<1;1,0>:f    r53.0<1;1,0>:f   {Compacted,$10.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r46.0<1;0>:f      r99.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r52.0<1;0>:f      r98.0<1>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r51.0<1;0>:f      r100.0<1>:f
        mul (8|M0)               acc2.0<1>:f   r97.0<1;1,0>:f    r57.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r50.0<1;0>:f      r114.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r56.0<1;0>:f      r111.0<1>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r55.0<1;0>:f      r112.0<1>:f
        mul (8|M0)               acc2.0<1>:f   r107.0<1;1,0>:f   r61.0<1;1,0>:f   {Compacted,$12.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r54.0<1;0>:f      r113.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r60.0<1;0>:f      r108.0<1>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r59.0<1;0>:f      r109.0<1>:f
        mul (8|M0)               acc2.0<1>:f   r104.0<1;1,0>:f   r65.0<1;1,0>:f   {Compacted,$13.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r58.0<1;0>:f      r110.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r64.0<1;0>:f      r105.0<1>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r63.0<1;0>:f      r106.0<1>:f
        mul (8|M0)               acc2.0<1>:f   r102.0<1;1,0>:f   r69.0<1;1,0>:f   {Compacted,$14.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r62.0<1;0>:f      r117.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r68.0<1;0>:f      r103.0<1>:f
        mul (8|M0)               acc3.0<1>:f   r101.0<1;1,0>:f   r73.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r67.0<1;0>:f      r116.0<1>:f
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r72.0<1;0>:f      r115.0<1>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r66.0<1;0>:f      r119.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r71.0<1;0>:f      r118.0<1>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r70.0<1;0>:f      r121.0<1>:f
        add (8|M0)               r84.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
(~f0.0) goto (8|M0)                          L13384                  L13384
Ldot7:
        mul (8|M0)               acc0.0<1>:f   r89.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$0.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r90.0<1>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r11.0<1;0>:f      r91.0<1>:f
        mul (8|M0)               acc1.0<1>:f   r87.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,$1.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r92.0<1>:f
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r16.0<1;0>:f      r88.0<1>:f
        add (8|M0)               acc0.0<1>:f   r85.0<1;1,0>:f    acc0.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r15.0<1;0>:f      r96.0<1>:f
        mul (8|M0)               acc2.0<1>:f   r86.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r14.0<1;0>:f      r99.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r20.0<1;0>:f      r98.0<1>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r19.0<1;0>:f      r100.0<1>:f
        mul (8|M0)               acc2.0<1>:f   r97.0<1;1,0>:f    r25.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r18.0<1;0>:f      r114.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r24.0<1;0>:f      r111.0<1>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r23.0<1;0>:f      r112.0<1>:f
        mul (8|M0)               acc2.0<1>:f   r107.0<1;1,0>:f   r29.0<1;1,0>:f   {Compacted,$4.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r22.0<1;0>:f      r113.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r108.0<1>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r27.0<1;0>:f      r109.0<1>:f
        mul (8|M0)               acc2.0<1>:f   r104.0<1;1,0>:f   r33.0<1;1,0>:f   {Compacted,$5.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r26.0<1;0>:f      r110.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r105.0<1>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r31.0<1;0>:f      r106.0<1>:f
        mul (8|M0)               acc2.0<1>:f   r102.0<1;1,0>:f   r37.0<1;1,0>:f   {Compacted,$6.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r30.0<1;0>:f      r117.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r36.0<1;0>:f      r103.0<1>:f
        mul (8|M0)               acc3.0<1>:f   r101.0<1;1,0>:f   r41.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r35.0<1;0>:f      r116.0<1>:f
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r40.0<1;0>:f      r115.0<1>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r34.0<1;0>:f      r119.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r39.0<1;0>:f      r118.0<1>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r38.0<1;0>:f      r121.0<1>:f
        add (8|M0)               r85.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
L13384:
        join (8|M0)                          L13520                                
L13400:
(W)     add (1|M0) r76.5<1>:d r76.5<0;1,0>:d 1:w
(W)     add (1|M0) r122.1<1>:ud r122.1<0;1,0>:ud 1024:uw
(W)     cmp (8|M0) (lt)f1.1 null<1>:ud r76.5<0;1,0>:ud r75.0<0;1,0>:ud {I@2}
(~f1.1) goto (8|M0) L13520 L13520
(W)     add (1|M0) r76.4<1>:ud r76.4<0;1,0>:ud 176:uw
(W)     jmpi L1256
Lshared:
// Preserve the FP32 partial sums before each stream starts its own residual.
        mov (8|M0) r79.0<1>:f r78.0<1;1,0>:f {F@1}
        mov (8|M0) r80.0<1>:f r78.0<1;1,0>:f
        mov (8|M0) r81.0<1>:f r78.0<1;1,0>:f
        mov (8|M0) r82.0<1>:f r78.0<1;1,0>:f
        mov (8|M0) r83.0<1>:f r78.0<1;1,0>:f
        mov (8|M0) r84.0<1>:f r78.0<1;1,0>:f
        mov (8|M0) r85.0<1>:f r78.0<1;1,0>:f
(W)     jmpi L13400
L13520:
        join (8|M0)                          L15968                                
L13536:
(W)     shl (1|M0)               r2.4<1>:d     r75.1<0;1,0>:d    2:w              
(W)     add (1|M0)               r4.0<1>:d     r75.1<0;1,0>:d    -r2.2<0;1,0>:d  
(W)     addc (1|M0)              r7.0<1>:ud    r2.4<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     shr (1|M0)               r2.5<1>:ud    r75.1<0;1,0>:ud   30:w              
(W)     shl (1|M0)               r4.1<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r2.3<0;1,0>:d     0:w              
(W)     add3 (1|M0)              r3.1<1>:ud    r3.0<0;0>:ud      r2.5<0;0>:ud      r1.5<0>:ud       {I@2}
(W)     addc (1|M0)              r3.0<1>:ud    r4.1<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn}
(W)     shr (1|M0)               r5.0<1>:ud    r4.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r75.0<1>:ud   r6.0<0;0>:ud      r5.0<0;0>:ud      r1.7<0>:ud       {I@1}
(f0.1)  goto (8|M0)                          L15968                  L15968                
L13720:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r75.1<0;1,0>:ud   r2.2<0;1,0>:ud  
        cmp (8|M0)    (eq)f1.1   null<1>:w     r76.0<1;1,0>:w    0:w              
(W)     add (1|M0)               r2.4<1>:d     r2.1<0;1,0>:d     -r2.2<0;1,0>:d  
(W&f1.0) sel (1|M0)              r76.6<1>:d    r7.0<0;1,0>:d     r3.0<0;1,0>:d   
(W&f1.0) sel (1|M0)              r76.5<1>:d    r3.1<0;1,0>:d     r75.0<0;1,0>:d   {I@6}
(W)     mov (8|M0)               r3.0<1>:f     0.0:f                               {Compacted,A@1}
        mov (8|M0)               r3.0<1>:f     r78.0<1;1,0>:f                   {Compacted}
(W&f1.0) sel (1|M0)              r76.4<1>:d    r2.2<0;1,0>:d     r2.4<0;1,0>:d   
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r5.4<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r5.5<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r5.4<0;1,0>:f     r5.5<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L13976                  L13976                
L13928:
(W)     mov (1|M0)               r4.0<2>:d     r76.6<0;1,0>:d                  
(W)     mov (1|M0)               r4.1<2>:d     r76.5<0;1,0>:d                  
(W)     send.ugm (1|M0)          null     r4      r2:1    0x0            0x02008584           {A@1,$4} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L13976:
        join (8|M0)                          L15968                                
L13992:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r2.3<0;1,0>:d     1:w              
(f0.0)  goto (8|M0)                          L15968                  L15968                
L14024:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r79.0<1;1,0>:ud                 
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.4<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.5<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r76.0<1>:f    r2.4<0;1,0>:f     r2.5<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L14256                  L14256                
L14160:
(W)     shl (1|M0)               r2.4<1>:d     r76.4<0;1,0>:d    2:w               {F@1}
(W)     shr (1|M0)               r2.5<1>:ud    r76.4<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r3.0<1>:ud    r76.6<0;1,0>:ud   r2.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r6.1<2>:ud    r4.0<0;0>:ud      r76.5<0;0>:ud     r2.5<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r6      r76:1   0x0            0x02008584           {A@1,$5} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L14256:
        join (8|M0)                          L15968                                
L14272:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.3<0;1,0>:ud    0x2:uw             
(~f1.0) goto (8|M0)                          L15968                  L15968                
L14304:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r80.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.4<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.5<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$5.src}
(W)     add (1|M0)               r76.0<1>:f    r2.4<0;1,0>:f     r2.5<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L14536                  L14536                
L14440:
(W)     shl (1|M0)               r2.4<1>:d     r76.4<0;1,0>:d    3:w               {F@1}
(W)     shr (1|M0)               r2.5<1>:ud    r76.4<0;1,0>:ud   29:w              
(W)     addc (1|M0)              r3.0<1>:ud    r76.6<0;1,0>:ud   r2.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r6.1<2>:ud    r4.0<0;0>:ud      r76.5<0;0>:ud     r2.5<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r6      r76:1   0x0            0x02008584           {A@1,$6} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L14536:
        join (8|M0)                          L15968                                
L14552:
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r2.3<0;1,0>:d     3:w              
(f0.1)  goto (8|M0)                          L15968                  L15968                
L14584:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r81.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.4<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.5<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.4<0;1,0>:f     r2.5<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L14816                  L14816                
L14712:
(W)     mul (1|M0)               acc0.0<1>:ud  r76.4<0;1,0>:ud   0xC:uw             
(W)     mach (1|M0)              r4.0<1>:ud    r76.4<0;1,0>:ud   0xC:ud              {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r5.0<1>:ud    r76.6<0;1,0>:ud   r3.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$6.src}
(W)     mov (1|M0)               r8.0<2>:f     r5.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r6.0<0;0>:ud      r76.5<0;0>:ud     r4.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r8      r2:1    0x0            0x02008584           {A@1,$7} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L14816:
        join (8|M0)                          L15968                                
L14832:
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r2.3<0;1,0>:ud    0x4:uw             
(~f0.0) goto (8|M0)                          L15968                  L15968                
L14864:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r82.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
        sync.nop                             null                             {Compacted,$7.src}
(W)     add (1|M0)               r2.4<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.5<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$6.src}
(W)     add (1|M0)               r76.0<1>:f    r2.4<0;1,0>:f     r2.5<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L15104                  L15104                
L15008:
(W)     shl (1|M0)               r2.4<1>:d     r76.4<0;1,0>:d    4:w               {F@1}
(W)     shr (1|M0)               r2.5<1>:ud    r76.4<0;1,0>:ud   28:w              
(W)     addc (1|M0)              r3.0<1>:ud    r76.6<0;1,0>:ud   r2.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r6.1<2>:ud    r4.0<0;0>:ud      r76.5<0;0>:ud     r2.5<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r6      r76:1   0x0            0x02008584           {A@1,$8} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L15104:
        join (8|M0)                          L15968                                
L15120:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r2.3<0;1,0>:d     5:w              
(f1.0)  goto (8|M0)                          L15968                  L15968                
L15152:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r83.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.4<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.5<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.4<0;1,0>:f     r2.5<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L15384                  L15384                
L15280:
(W)     mul (1|M0)               acc0.0<1>:ud  r76.4<0;1,0>:ud   0x14:uw             
(W)     mach (1|M0)              r4.0<1>:ud    r76.4<0;1,0>:ud   0x14:ud              {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r5.0<1>:ud    r76.6<0;1,0>:ud   r3.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$8.src}
(W)     mov (1|M0)               r8.0<2>:f     r5.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r6.0<0;0>:ud      r76.5<0;0>:ud     r4.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r8      r2:1    0x0            0x02008584           {A@1,$9} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L15384:
        join (8|M0)                          L15968                                
L15400:
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r2.3<0;1,0>:ud    0x6:uw             
(~f0.1) goto (8|M0)                          L15968                  L15968                
L15432:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r84.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
        sync.nop                             null                             {Compacted,$9.src}
(W)     add (1|M0)               r2.4<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.5<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.4<0;1,0>:f     r2.5<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L15672                  L15672                
L15568:
(W)     mul (1|M0)               acc0.0<1>:ud  r76.4<0;1,0>:ud   0x18:uw             
(W)     mach (1|M0)              r4.0<1>:ud    r76.4<0;1,0>:ud   0x18:ud              {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r5.0<1>:ud    r76.6<0;1,0>:ud   r3.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$8.src}
(W)     mov (1|M0)               r8.0<2>:f     r5.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r6.0<0;0>:ud      r76.5<0;0>:ud     r4.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r8      r2:1    0x0            0x02008584           {A@1,$10} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L15672:
        join (8|M0)                          L15968                                
L15688:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r2.3<0;1,0>:d     7:w              
(f0.0)  goto (8|M0)                          L15968                  L15968                
L15720:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r85.0<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
        sync.nop                             null                             {Compacted,$10.src}
(W)     add (1|M0)               r2.4<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.5<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
        sync.nop                             null                             {Compacted,$8.src}
(W)     add (1|M0)               r76.0<1>:f    r2.4<0;1,0>:f     r2.5<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L15968                  L15968                
L15864:
(W)     mul (1|M0)               acc0.0<1>:ud  r76.4<0;1,0>:ud   0x1C:uw             
(W)     mach (1|M0)              r4.0<1>:ud    r76.4<0;1,0>:ud   0x1C:ud              {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r5.0<1>:ud    r76.6<0;1,0>:ud   r3.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r5.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r6.0<0;0>:ud      r76.5<0;0>:ud     r4.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r8      r76:1   0x0            0x02008584           {A@1,$11} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L15968:
        join (8|M0)                          L15984                                
L15984:
(W)     mov (8|M0)               r127.0<1>:f   r74.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L16008:
(W)     mov (16|M0)              null<1>:ud    0xFA8D1F75:ud                             
(W)     mov (16|M0)              null<1>:ud    0x9773F801:ud                             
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
        illegal
