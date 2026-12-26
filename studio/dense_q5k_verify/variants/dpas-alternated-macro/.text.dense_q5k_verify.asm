// K=2048, eight packed tokens. Each native SIMD8 lane owns one output
// channel. Keep eight FP32 accumulators in token order, r160..167.
L0:
// Fetch the bindless surface handles into r2.
(W)      mov (8|M0) r126.0<1>:ud 0x0:ud
(W)      and (1|M0) r126.2<1>:ud r0.0<0;1,0>:ud 0xFFFFFFC0:ud
(W)      add (1|M0) r126.2<1>:ud r126.2<0;1,0>:ud 0x0:ud {I@1}
(W)      send.dc0 (8|M0) r2 r126 null:0 0x0 0x021842FD {A@1,$0}
(W)      mov (8|M0) r1.0<1>:ud r0.0<1;1,0>:ud
(W)      or (1|M0) cr0.0<1>:ud cr0.0<0;1,0>:ud 0x4C0:uw {A@1}
        sync.nop null {Compacted,A@1}
        sync.nop null {Compacted,$0.dst}

(W)      mov (1|M0) r3.2<1>:ud r1.8<0;1,0>:ub
(W)      shl (1|M0) r3.3<1>:ud r1.1<0;1,0>:ud 5:w
(W)      shl (1|M0) r3.2<1>:ud r3.2<0;1,0>:ud 3:w {A@1}
(W)      add (1|M0) r3.4<1>:d r3.3<0;1,0>:d r3.2<0;1,0>:d {A@1}
(W)     mov (1|M0) a0.0<1>:ud r2.0<0;1,0>:d
(W)     mov (1|M0) a0.1<1>:ud r2.1<0;1,0>:d
(W)     mov (1|M0) a0.2<1>:ud r2.2<0;1,0>:d
(W)     mov (1|M0) a0.3<1>:ud r2.3<0;1,0>:d
        mov (8|M0) r7.0<1>:w 0x76543210:v
        mov (8|M0) r160.0<1>:f 0.0:f
        mov (8|M0) r161.0<1>:f 0.0:f
        mov (8|M0) r162.0<1>:f 0.0:f
        mov (8|M0) r163.0<1>:f 0.0:f
        mov (8|M0) r164.0<1>:f 0.0:f
        mov (8|M0) r165.0<1>:f 0.0:f
        mov (8|M0) r166.0<1>:f 0.0:f
        mov (8|M0) r167.0<1>:f 0.0:f
        mov (8|M0) r6.0<1>:ud r7.0<1;1,0>:uw {A@1}
        add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud r3.4<0;1,0>:ud {A@1}
        and (8|M0) r7.0<1>:ud r6.0<1;1,0>:ud 7:ud {A@1}
        and (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud 0xFFFFFFF8:ud
        sync.nop null {A@1}
        mul (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud 1408:uw
        shl (8|M0) r7.0<1>:ud r7.0<1;1,0>:ud 5:w
        sync.nop null {A@1}
        add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud r7.0<1;1,0>:ud
        sync.nop null {A@1}
(W)     mov (1|M0) r3.5<1>:ud 8:ud
(W)     shl (1|M0) r3.6<1>:ud r3.4<0;1,0>:ud 2:w
(W)     mov (1|M0) r3.0<1>:ud 0x001F001F:ud
(W)     mov (1|M0) r3.1<1>:ud 0x64006400:ud
(W)     mov (1|M0) r3.7<1>:ud 0x0F0F0F0F:ud
(W)     mov (1|M0) r4.0<1>:ud 0:ud
        mov (8|M0) r8.0<1>:ud 0x3C003C00:ud
        mov (8|M0) r9.0<1>:ud 0x3C003C00:ud
        mov (8|M0) r10.0<1>:ud 0x3C003C00:ud
        mov (8|M0) r11.0<1>:ud 0x3C003C00:ud
        mov (8|M0) r12.0<1>:ud 0x3C003C00:ud
        mov (8|M0) r13.0<1>:ud 0x3C003C00:ud
        mov (8|M0) r14.0<1>:ud 0x3C003C00:ud
        mov (8|M0) r15.0<1>:ud 0x3C003C00:ud
// Each 176-byte block contains 16 header bytes, 32 fifth-bit bytes
// and four 32-byte panels of paired low and high nibbles.
        add (8|M0) r7.0<1>:ud r6.0<1;1,0>:ud 128:ud
        add (8|M0) r16.0<1>:ud r6.0<1;1,0>:ud 384:ud
        add (8|M0) r17.0<1>:ud r6.0<1;1,0>:ud 640:ud
        add (8|M0) r18.0<1>:ud r6.0<1;1,0>:ud 896:ud
        add (8|M0) r19.0<1>:ud r6.0<1;1,0>:ud 1152:ud
        sync.nop null {A@1}
        mov (8|M0) r20.0<1>:uw 0x76543210:v {A@1}
        sync.nop null {A@1}
        shl (8|M0) r20.0<1>:ud r20.0<1;1,0>:uw 4:w
        sync.nop null {A@1}
        add (8|M0) r20.0<1>:ud r6.0<1;1,0>:ud -r20.0<1;1,0>:ud
        sync.nop null {A@1}
        send.ugm (8|M0) r20 r20 null:0 a0.2 0x224A3500 {ExBSO,$0}
        send.ugm (8|M0) r24 r7 null:0 a0.2 0x228A4500 {ExBSO,$1}
        send.ugm (8|M0) r32 r16 null:0 a0.2 0x228A4500 {ExBSO,$2}
        send.ugm (8|M0) r40 r17 null:0 a0.2 0x228A4500 {ExBSO,$3}
        send.ugm (8|M0) r48 r18 null:0 a0.2 0x228A4500 {ExBSO,$4}
        send.ugm (8|M0) r56 r19 null:0 a0.2 0x228A4500 {ExBSO,$5}
        sync.allrd ($0,$1,$2,$3,$4,$5)
Lloop:
// Alternate r64..95 and r128..159. The two halves of each 32-channel
// input and its FP16 rounding error each occupy eight consecutive GRFs.
(W)     add (1|M0) r7.0<1>:ud r4.0<0;1,0>:ud 256:ud {A@1}
        sync.nop null {A@1}
(W)     send.ugm (1|M0) r64 r4 null:0 a0.0 0x2280F500 {ExBSO,$6}
(W)     send.ugm (1|M0) r72 r7 null:0 a0.0 0x2280F500 {ExBSO,$7}
(W)     send.ugm (1|M0) r80 r4 null:0 a0.1 0x2280F500 {ExBSO,$8}
(W)     send.ugm (1|M0) r88 r7 null:0 a0.1 0x2280F500 {ExBSO,$9}
        sync.allrd ($6,$7,$8,$9)
(W)     add (1|M0) r4.0<1>:ud r4.0<0;1,0>:ud 512:ud
// Channels 0..31
        sync.allwr ($6,$7,$8,$9)
        dpas.8x8 (8|M0) r112:f null:f r8:hf r64.0:hf {Atomic}
        dpas.8x8 (8|M0) r120:f null:f r8:hf r80.0:hf {$11}
        sync.nop null {$11.dst}
        dpas.8x8 (8|M0) r112:f r112:f r8:hf r72.0:hf {Atomic}
        dpas.8x8 (8|M0) r120:f r120:f r8:hf r88.0:hf {$10}
(W)     add (1|M0) r7.0<1>:ud r4.0<0;1,0>:ud 256:ud {A@1}
        sync.nop null {A@1}
(W)     send.ugm (1|M0) r128 r4 null:0 a0.0 0x2280F500 {ExBSO,$6}
(W)     send.ugm (1|M0) r136 r7 null:0 a0.0 0x2280F500 {ExBSO,$7}
(W)     send.ugm (1|M0) r144 r4 null:0 a0.1 0x2280F500 {ExBSO,$8}
(W)     send.ugm (1|M0) r152 r7 null:0 a0.1 0x2280F500 {ExBSO,$9}
        sync.allrd ($6,$7,$8,$9)
(W)     add (1|M0) r4.0<1>:ud r4.0<0;1,0>:ud 512:ud
        sync.allwr ($0,$1)
// Scale and minimum use six bits each. Groups 4..7 combine the
// top two bits of each earlier byte with a nibble from header word 3.
        shr (8|M0) r17.0<1>:ud r21.0<1;1,0>:ud 0:ud
        shr (8|M0) r18.0<1>:ud r22.0<1;1,0>:ud 0:ud
        sync.nop null {A@1}
        and (8|M0) r17.0<1>:ud r17.0<1;1,0>:ud 63:ud
        and (8|M0) r18.0<1>:ud r18.0<1;1,0>:ud 63:ud
        sync.nop null {A@1}
        mov (8|M0) r17.0<1>:f r17.0<1;1,0>:ud
        mov (8|M0) r18.0<1>:f r18.0<1;1,0>:ud
        mov (8|M0) r16.0<1>:f r20.0<2;1,0>:hf
        shr (8|M0) r19.0<1>:ud r20.0<1;1,0>:ud 16:uw
        mov (8|M0) r19.0<1>:f -r19.0<2;1,0>:hf {A@1}
        sync.nop null {A@1}
        mul (8|M0) r17.0<1>:f r17.0<1;1,0>:f r16.0<1;1,0>:f
        mul (8|M0) r18.0<1>:f r18.0<1;1,0>:f r19.0<1;1,0>:f
        sync.allwr ($10,$11)
        add (8|M0) r168.0<1>:f r112.0<1;1,0>:f r120.0<1;1,0>:f
        add (8|M0) r169.0<1>:f r113.0<1;1,0>:f r121.0<1;1,0>:f
        add (8|M0) r170.0<1>:f r114.0<1;1,0>:f r122.0<1;1,0>:f
        add (8|M0) r171.0<1>:f r115.0<1;1,0>:f r123.0<1;1,0>:f
        add (8|M0) r172.0<1>:f r116.0<1;1,0>:f r124.0<1;1,0>:f
        add (8|M0) r173.0<1>:f r117.0<1;1,0>:f r125.0<1;1,0>:f
        add (8|M0) r174.0<1>:f r118.0<1;1,0>:f r126.0<1;1,0>:f
        add (8|M0) r175.0<1>:f r119.0<1;1,0>:f r127.0<1;1,0>:f
        sync.nop null {A@1}
// Rotate bit j of each high-bit byte into bit 4, then merge the
// selected nibble. Multiplication by 257 separates adjacent bytes
// into FP16 mantissas. Subtract the exponent bias exactly.
        ror (8|M0) r120.0<1>:ud r24.0<1;1,0>:ud 28:ud
        ror (8|M0) r121.0<1>:ud r25.0<1;1,0>:ud 28:ud
        ror (8|M0) r122.0<1>:ud r26.0<1;1,0>:ud 28:ud
        ror (8|M0) r123.0<1>:ud r27.0<1;1,0>:ud 28:ud
        ror (8|M0) r124.0<1>:ud r28.0<1;1,0>:ud 28:ud
        ror (8|M0) r125.0<1>:ud r29.0<1;1,0>:ud 28:ud
        ror (8|M0) r126.0<1>:ud r30.0<1;1,0>:ud 28:ud
        ror (8|M0) r127.0<1>:ud r31.0<1;1,0>:ud 28:ud
        sync.nop null {A@1}
        and (8|M0) r120.0<1>:ud r120.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r121.0<1>:ud r121.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r122.0<1>:ud r122.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r123.0<1>:ud r123.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r124.0<1>:ud r124.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r125.0<1>:ud r125.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r126.0<1>:ud r126.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r127.0<1>:ud r127.0<1;1,0>:ud 0x10101010:ud
        sync.allwr ($2)
        sync.nop null {A@1}
        bfn.0xF8 (8|M0) r120.0<1>:ud r32.0<1;0>:ud r3.7<0;0>:ud r120.0<1>:ud
        bfn.0xF8 (8|M0) r121.0<1>:ud r33.0<1;0>:ud r3.7<0;0>:ud r121.0<1>:ud
        bfn.0xF8 (8|M0) r122.0<1>:ud r34.0<1;0>:ud r3.7<0;0>:ud r122.0<1>:ud
        bfn.0xF8 (8|M0) r123.0<1>:ud r35.0<1;0>:ud r3.7<0;0>:ud r123.0<1>:ud
        bfn.0xF8 (8|M0) r124.0<1>:ud r36.0<1;0>:ud r3.7<0;0>:ud r124.0<1>:ud
        bfn.0xF8 (8|M0) r125.0<1>:ud r37.0<1;0>:ud r3.7<0;0>:ud r125.0<1>:ud
        bfn.0xF8 (8|M0) r126.0<1>:ud r38.0<1;0>:ud r3.7<0;0>:ud r126.0<1>:ud
        bfn.0xF8 (8|M0) r127.0<1>:ud r39.0<1;0>:ud r3.7<0;0>:ud r127.0<1>:ud
        sync.nop null {A@1}
        mul (8|M0) r96.0<1>:ud r120.0<2;1,0>:uw 257:uw
        mul (8|M0) r97.0<1>:ud r120.1<2;1,0>:uw 257:uw
        mul (8|M0) r98.0<1>:ud r121.0<2;1,0>:uw 257:uw
        mul (8|M0) r99.0<1>:ud r121.1<2;1,0>:uw 257:uw
        mul (8|M0) r100.0<1>:ud r122.0<2;1,0>:uw 257:uw
        mul (8|M0) r101.0<1>:ud r122.1<2;1,0>:uw 257:uw
        mul (8|M0) r102.0<1>:ud r123.0<2;1,0>:uw 257:uw
        mul (8|M0) r103.0<1>:ud r123.1<2;1,0>:uw 257:uw
        mul (8|M0) r104.0<1>:ud r124.0<2;1,0>:uw 257:uw
        mul (8|M0) r105.0<1>:ud r124.1<2;1,0>:uw 257:uw
        mul (8|M0) r106.0<1>:ud r125.0<2;1,0>:uw 257:uw
        mul (8|M0) r107.0<1>:ud r125.1<2;1,0>:uw 257:uw
        mul (8|M0) r108.0<1>:ud r126.0<2;1,0>:uw 257:uw
        mul (8|M0) r109.0<1>:ud r126.1<2;1,0>:uw 257:uw
        mul (8|M0) r110.0<1>:ud r127.0<2;1,0>:uw 257:uw
        mul (8|M0) r111.0<1>:ud r127.1<2;1,0>:uw 257:uw
        sync.nop null {A@1}
        bfn.0xF8 (8|M0) r96.0<1>:ud r96.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r97.0<1>:ud r97.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r98.0<1>:ud r98.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r99.0<1>:ud r99.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r100.0<1>:ud r100.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r101.0<1>:ud r101.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r102.0<1>:ud r102.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r103.0<1>:ud r103.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r104.0<1>:ud r104.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r105.0<1>:ud r105.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r106.0<1>:ud r106.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r107.0<1>:ud r107.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r108.0<1>:ud r108.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r109.0<1>:ud r109.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r110.0<1>:ud r110.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r111.0<1>:ud r111.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        sync.nop null {A@1}
        add (8|M0) r96.0<1>:hf r96.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r96.8<1>:hf r96.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r97.0<1>:hf r97.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r97.8<1>:hf r97.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r98.0<1>:hf r98.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r98.8<1>:hf r98.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r99.0<1>:hf r99.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r99.8<1>:hf r99.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r100.0<1>:hf r100.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r100.8<1>:hf r100.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r101.0<1>:hf r101.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r101.8<1>:hf r101.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r102.0<1>:hf r102.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r102.8<1>:hf r102.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r103.0<1>:hf r103.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r103.8<1>:hf r103.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r104.0<1>:hf r104.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r104.8<1>:hf r104.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r105.0<1>:hf r105.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r105.8<1>:hf r105.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r106.0<1>:hf r106.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r106.8<1>:hf r106.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r107.0<1>:hf r107.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r107.8<1>:hf r107.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r108.0<1>:hf r108.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r108.8<1>:hf r108.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r109.0<1>:hf r109.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r109.8<1>:hf r109.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r110.0<1>:hf r110.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r110.8<1>:hf r110.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r111.0<1>:hf r111.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r111.8<1>:hf r111.8<1;1,0>:hf -1024.0:hf
        sync.nop null {A@1}
        dpas.8x8 (8|M0) r112:f null:f r96:hf r64.0:hf {$12}
        dpas.8x8 (8|M0) r112:f r112:f r104:hf r72.0:hf {$12}
        dpas.8x8 (8|M0) r112:f r112:f r96:hf r80.0:hf {$12}
        dpas.8x8 (8|M0) r112:f r112:f r104:hf r88.0:hf {$12}
        sync.nop null {$12.dst}
        mad (8|M0) r160.0<1>:f r160.0<1;0>:f r17.0<1;0>:f r112.0<1>:f
        mad (8|M0) r161.0<1>:f r161.0<1;0>:f r17.0<1;0>:f r113.0<1>:f
        mad (8|M0) r162.0<1>:f r162.0<1;0>:f r17.0<1;0>:f r114.0<1>:f
        mad (8|M0) r163.0<1>:f r163.0<1;0>:f r17.0<1;0>:f r115.0<1>:f
        mad (8|M0) r164.0<1>:f r164.0<1;0>:f r17.0<1;0>:f r116.0<1>:f
        mad (8|M0) r165.0<1>:f r165.0<1;0>:f r17.0<1;0>:f r117.0<1>:f
        mad (8|M0) r166.0<1>:f r166.0<1;0>:f r17.0<1;0>:f r118.0<1>:f
        mad (8|M0) r167.0<1>:f r167.0<1;0>:f r17.0<1;0>:f r119.0<1>:f
        sync.nop null {A@1}
        mad (8|M0) r160.0<1>:f r160.0<1;0>:f r18.0<1;0>:f r168.0<1>:f
        mad (8|M0) r161.0<1>:f r161.0<1;0>:f r18.0<1;0>:f r169.0<1>:f
        mad (8|M0) r162.0<1>:f r162.0<1;0>:f r18.0<1;0>:f r170.0<1>:f
        mad (8|M0) r163.0<1>:f r163.0<1;0>:f r18.0<1;0>:f r171.0<1>:f
        mad (8|M0) r164.0<1>:f r164.0<1;0>:f r18.0<1;0>:f r172.0<1>:f
        mad (8|M0) r165.0<1>:f r165.0<1;0>:f r18.0<1;0>:f r173.0<1>:f
        mad (8|M0) r166.0<1>:f r166.0<1;0>:f r18.0<1;0>:f r174.0<1>:f
        mad (8|M0) r167.0<1>:f r167.0<1;0>:f r18.0<1;0>:f r175.0<1>:f
        sync.nop null {A@1}
// Channels 32..63
        sync.allwr ($6,$7,$8,$9)
        dpas.8x8 (8|M0) r112:f null:f r8:hf r128.0:hf {Atomic}
        dpas.8x8 (8|M0) r120:f null:f r8:hf r144.0:hf {$11}
        sync.nop null {$11.dst}
        dpas.8x8 (8|M0) r112:f r112:f r8:hf r136.0:hf {Atomic}
        dpas.8x8 (8|M0) r120:f r120:f r8:hf r152.0:hf {$10}
(W)     add (1|M0) r7.0<1>:ud r4.0<0;1,0>:ud 256:ud {A@1}
        sync.nop null {A@1}
(W)     send.ugm (1|M0) r64 r4 null:0 a0.0 0x2280F500 {ExBSO,$6}
(W)     send.ugm (1|M0) r72 r7 null:0 a0.0 0x2280F500 {ExBSO,$7}
(W)     send.ugm (1|M0) r80 r4 null:0 a0.1 0x2280F500 {ExBSO,$8}
(W)     send.ugm (1|M0) r88 r7 null:0 a0.1 0x2280F500 {ExBSO,$9}
        sync.allrd ($6,$7,$8,$9)
(W)     add (1|M0) r4.0<1>:ud r4.0<0;1,0>:ud 512:ud
        shr (8|M0) r17.0<1>:ud r21.0<1;1,0>:ud 8:ud
        shr (8|M0) r18.0<1>:ud r22.0<1;1,0>:ud 8:ud
        sync.nop null {A@1}
        and (8|M0) r17.0<1>:ud r17.0<1;1,0>:ud 63:ud
        and (8|M0) r18.0<1>:ud r18.0<1;1,0>:ud 63:ud
        sync.nop null {A@1}
        mov (8|M0) r17.0<1>:f r17.0<1;1,0>:ud
        mov (8|M0) r18.0<1>:f r18.0<1;1,0>:ud
        mov (8|M0) r16.0<1>:f r20.0<2;1,0>:hf
        shr (8|M0) r19.0<1>:ud r20.0<1;1,0>:ud 16:uw
        mov (8|M0) r19.0<1>:f -r19.0<2;1,0>:hf {A@1}
        sync.nop null {A@1}
        mul (8|M0) r17.0<1>:f r17.0<1;1,0>:f r16.0<1;1,0>:f
        mul (8|M0) r18.0<1>:f r18.0<1;1,0>:f r19.0<1;1,0>:f
        sync.allwr ($10,$11)
        add (8|M0) r168.0<1>:f r112.0<1;1,0>:f r120.0<1;1,0>:f
        add (8|M0) r169.0<1>:f r113.0<1;1,0>:f r121.0<1;1,0>:f
        add (8|M0) r170.0<1>:f r114.0<1;1,0>:f r122.0<1;1,0>:f
        add (8|M0) r171.0<1>:f r115.0<1;1,0>:f r123.0<1;1,0>:f
        add (8|M0) r172.0<1>:f r116.0<1;1,0>:f r124.0<1;1,0>:f
        add (8|M0) r173.0<1>:f r117.0<1;1,0>:f r125.0<1;1,0>:f
        add (8|M0) r174.0<1>:f r118.0<1;1,0>:f r126.0<1;1,0>:f
        add (8|M0) r175.0<1>:f r119.0<1;1,0>:f r127.0<1;1,0>:f
        sync.nop null {A@1}
        ror (8|M0) r120.0<1>:ud r24.0<1;1,0>:ud 29:ud
        ror (8|M0) r121.0<1>:ud r25.0<1;1,0>:ud 29:ud
        ror (8|M0) r122.0<1>:ud r26.0<1;1,0>:ud 29:ud
        ror (8|M0) r123.0<1>:ud r27.0<1;1,0>:ud 29:ud
        ror (8|M0) r124.0<1>:ud r28.0<1;1,0>:ud 29:ud
        ror (8|M0) r125.0<1>:ud r29.0<1;1,0>:ud 29:ud
        ror (8|M0) r126.0<1>:ud r30.0<1;1,0>:ud 29:ud
        ror (8|M0) r127.0<1>:ud r31.0<1;1,0>:ud 29:ud
        sync.nop null {A@1}
        and (8|M0) r120.0<1>:ud r120.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r121.0<1>:ud r121.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r122.0<1>:ud r122.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r123.0<1>:ud r123.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r124.0<1>:ud r124.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r125.0<1>:ud r125.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r126.0<1>:ud r126.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r127.0<1>:ud r127.0<1;1,0>:ud 0x10101010:ud
        shr (8|M0) r112.0<1>:ud r32.0<1;1,0>:ud 4:ud
        shr (8|M0) r113.0<1>:ud r33.0<1;1,0>:ud 4:ud
        shr (8|M0) r114.0<1>:ud r34.0<1;1,0>:ud 4:ud
        shr (8|M0) r115.0<1>:ud r35.0<1;1,0>:ud 4:ud
        shr (8|M0) r116.0<1>:ud r36.0<1;1,0>:ud 4:ud
        shr (8|M0) r117.0<1>:ud r37.0<1;1,0>:ud 4:ud
        shr (8|M0) r118.0<1>:ud r38.0<1;1,0>:ud 4:ud
        shr (8|M0) r119.0<1>:ud r39.0<1;1,0>:ud 4:ud
        sync.nop null {A@1}
        bfn.0xF8 (8|M0) r120.0<1>:ud r112.0<1;0>:ud r3.7<0;0>:ud r120.0<1>:ud
        bfn.0xF8 (8|M0) r121.0<1>:ud r113.0<1;0>:ud r3.7<0;0>:ud r121.0<1>:ud
        bfn.0xF8 (8|M0) r122.0<1>:ud r114.0<1;0>:ud r3.7<0;0>:ud r122.0<1>:ud
        bfn.0xF8 (8|M0) r123.0<1>:ud r115.0<1;0>:ud r3.7<0;0>:ud r123.0<1>:ud
        bfn.0xF8 (8|M0) r124.0<1>:ud r116.0<1;0>:ud r3.7<0;0>:ud r124.0<1>:ud
        bfn.0xF8 (8|M0) r125.0<1>:ud r117.0<1;0>:ud r3.7<0;0>:ud r125.0<1>:ud
        bfn.0xF8 (8|M0) r126.0<1>:ud r118.0<1;0>:ud r3.7<0;0>:ud r126.0<1>:ud
        bfn.0xF8 (8|M0) r127.0<1>:ud r119.0<1;0>:ud r3.7<0;0>:ud r127.0<1>:ud
        sync.nop null {A@1}
        mul (8|M0) r96.0<1>:ud r120.0<2;1,0>:uw 257:uw
        mul (8|M0) r97.0<1>:ud r120.1<2;1,0>:uw 257:uw
        mul (8|M0) r98.0<1>:ud r121.0<2;1,0>:uw 257:uw
        mul (8|M0) r99.0<1>:ud r121.1<2;1,0>:uw 257:uw
        mul (8|M0) r100.0<1>:ud r122.0<2;1,0>:uw 257:uw
        mul (8|M0) r101.0<1>:ud r122.1<2;1,0>:uw 257:uw
        mul (8|M0) r102.0<1>:ud r123.0<2;1,0>:uw 257:uw
        mul (8|M0) r103.0<1>:ud r123.1<2;1,0>:uw 257:uw
        mul (8|M0) r104.0<1>:ud r124.0<2;1,0>:uw 257:uw
        mul (8|M0) r105.0<1>:ud r124.1<2;1,0>:uw 257:uw
        mul (8|M0) r106.0<1>:ud r125.0<2;1,0>:uw 257:uw
        mul (8|M0) r107.0<1>:ud r125.1<2;1,0>:uw 257:uw
        mul (8|M0) r108.0<1>:ud r126.0<2;1,0>:uw 257:uw
        mul (8|M0) r109.0<1>:ud r126.1<2;1,0>:uw 257:uw
        mul (8|M0) r110.0<1>:ud r127.0<2;1,0>:uw 257:uw
        mul (8|M0) r111.0<1>:ud r127.1<2;1,0>:uw 257:uw
        sync.nop null {A@1}
        bfn.0xF8 (8|M0) r96.0<1>:ud r96.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r97.0<1>:ud r97.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r98.0<1>:ud r98.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r99.0<1>:ud r99.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r100.0<1>:ud r100.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r101.0<1>:ud r101.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r102.0<1>:ud r102.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r103.0<1>:ud r103.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r104.0<1>:ud r104.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r105.0<1>:ud r105.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r106.0<1>:ud r106.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r107.0<1>:ud r107.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r108.0<1>:ud r108.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r109.0<1>:ud r109.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r110.0<1>:ud r110.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r111.0<1>:ud r111.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        sync.nop null {A@1}
        add (8|M0) r96.0<1>:hf r96.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r96.8<1>:hf r96.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r97.0<1>:hf r97.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r97.8<1>:hf r97.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r98.0<1>:hf r98.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r98.8<1>:hf r98.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r99.0<1>:hf r99.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r99.8<1>:hf r99.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r100.0<1>:hf r100.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r100.8<1>:hf r100.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r101.0<1>:hf r101.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r101.8<1>:hf r101.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r102.0<1>:hf r102.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r102.8<1>:hf r102.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r103.0<1>:hf r103.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r103.8<1>:hf r103.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r104.0<1>:hf r104.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r104.8<1>:hf r104.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r105.0<1>:hf r105.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r105.8<1>:hf r105.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r106.0<1>:hf r106.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r106.8<1>:hf r106.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r107.0<1>:hf r107.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r107.8<1>:hf r107.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r108.0<1>:hf r108.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r108.8<1>:hf r108.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r109.0<1>:hf r109.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r109.8<1>:hf r109.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r110.0<1>:hf r110.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r110.8<1>:hf r110.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r111.0<1>:hf r111.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r111.8<1>:hf r111.8<1;1,0>:hf -1024.0:hf
        sync.nop null {A@1}
        dpas.8x8 (8|M0) r112:f null:f r96:hf r128.0:hf {$12}
        dpas.8x8 (8|M0) r112:f r112:f r104:hf r136.0:hf {$12}
        dpas.8x8 (8|M0) r112:f r112:f r96:hf r144.0:hf {$12}
        dpas.8x8 (8|M0) r112:f r112:f r104:hf r152.0:hf {$12}
        sync.nop null {$12.dst}
        mad (8|M0) r160.0<1>:f r160.0<1;0>:f r17.0<1;0>:f r112.0<1>:f
        mad (8|M0) r161.0<1>:f r161.0<1;0>:f r17.0<1;0>:f r113.0<1>:f
        mad (8|M0) r162.0<1>:f r162.0<1;0>:f r17.0<1;0>:f r114.0<1>:f
        mad (8|M0) r163.0<1>:f r163.0<1;0>:f r17.0<1;0>:f r115.0<1>:f
        mad (8|M0) r164.0<1>:f r164.0<1;0>:f r17.0<1;0>:f r116.0<1>:f
        mad (8|M0) r165.0<1>:f r165.0<1;0>:f r17.0<1;0>:f r117.0<1>:f
        mad (8|M0) r166.0<1>:f r166.0<1;0>:f r17.0<1;0>:f r118.0<1>:f
        mad (8|M0) r167.0<1>:f r167.0<1;0>:f r17.0<1;0>:f r119.0<1>:f
        sync.nop null {A@1}
        mad (8|M0) r160.0<1>:f r160.0<1;0>:f r18.0<1;0>:f r168.0<1>:f
        mad (8|M0) r161.0<1>:f r161.0<1;0>:f r18.0<1;0>:f r169.0<1>:f
        mad (8|M0) r162.0<1>:f r162.0<1;0>:f r18.0<1;0>:f r170.0<1>:f
        mad (8|M0) r163.0<1>:f r163.0<1;0>:f r18.0<1;0>:f r171.0<1>:f
        mad (8|M0) r164.0<1>:f r164.0<1;0>:f r18.0<1;0>:f r172.0<1>:f
        mad (8|M0) r165.0<1>:f r165.0<1;0>:f r18.0<1;0>:f r173.0<1>:f
        mad (8|M0) r166.0<1>:f r166.0<1;0>:f r18.0<1;0>:f r174.0<1>:f
        mad (8|M0) r167.0<1>:f r167.0<1;0>:f r18.0<1;0>:f r175.0<1>:f
        sync.nop null {A@1}
// Channels 64..95
        sync.allwr ($6,$7,$8,$9)
        dpas.8x8 (8|M0) r112:f null:f r8:hf r64.0:hf {Atomic}
        dpas.8x8 (8|M0) r120:f null:f r8:hf r80.0:hf {$11}
        sync.nop null {$11.dst}
        dpas.8x8 (8|M0) r112:f r112:f r8:hf r72.0:hf {Atomic}
        dpas.8x8 (8|M0) r120:f r120:f r8:hf r88.0:hf {$10}
(W)     add (1|M0) r7.0<1>:ud r4.0<0;1,0>:ud 256:ud {A@1}
        sync.nop null {A@1}
(W)     send.ugm (1|M0) r128 r4 null:0 a0.0 0x2280F500 {ExBSO,$6}
(W)     send.ugm (1|M0) r136 r7 null:0 a0.0 0x2280F500 {ExBSO,$7}
(W)     send.ugm (1|M0) r144 r4 null:0 a0.1 0x2280F500 {ExBSO,$8}
(W)     send.ugm (1|M0) r152 r7 null:0 a0.1 0x2280F500 {ExBSO,$9}
        sync.allrd ($6,$7,$8,$9)
(W)     add (1|M0) r4.0<1>:ud r4.0<0;1,0>:ud 512:ud
        shr (8|M0) r17.0<1>:ud r21.0<1;1,0>:ud 16:ud
        shr (8|M0) r18.0<1>:ud r22.0<1;1,0>:ud 16:ud
        sync.nop null {A@1}
        and (8|M0) r17.0<1>:ud r17.0<1;1,0>:ud 63:ud
        and (8|M0) r18.0<1>:ud r18.0<1;1,0>:ud 63:ud
        sync.nop null {A@1}
        mov (8|M0) r17.0<1>:f r17.0<1;1,0>:ud
        mov (8|M0) r18.0<1>:f r18.0<1;1,0>:ud
        mov (8|M0) r16.0<1>:f r20.0<2;1,0>:hf
        shr (8|M0) r19.0<1>:ud r20.0<1;1,0>:ud 16:uw
        mov (8|M0) r19.0<1>:f -r19.0<2;1,0>:hf {A@1}
        sync.nop null {A@1}
        mul (8|M0) r17.0<1>:f r17.0<1;1,0>:f r16.0<1;1,0>:f
        mul (8|M0) r18.0<1>:f r18.0<1;1,0>:f r19.0<1;1,0>:f
        sync.allwr ($10,$11)
        add (8|M0) r168.0<1>:f r112.0<1;1,0>:f r120.0<1;1,0>:f
        add (8|M0) r169.0<1>:f r113.0<1;1,0>:f r121.0<1;1,0>:f
        add (8|M0) r170.0<1>:f r114.0<1;1,0>:f r122.0<1;1,0>:f
        add (8|M0) r171.0<1>:f r115.0<1;1,0>:f r123.0<1;1,0>:f
        add (8|M0) r172.0<1>:f r116.0<1;1,0>:f r124.0<1;1,0>:f
        add (8|M0) r173.0<1>:f r117.0<1;1,0>:f r125.0<1;1,0>:f
        add (8|M0) r174.0<1>:f r118.0<1;1,0>:f r126.0<1;1,0>:f
        add (8|M0) r175.0<1>:f r119.0<1;1,0>:f r127.0<1;1,0>:f
        sync.nop null {A@1}
        ror (8|M0) r120.0<1>:ud r24.0<1;1,0>:ud 30:ud
        ror (8|M0) r121.0<1>:ud r25.0<1;1,0>:ud 30:ud
        ror (8|M0) r122.0<1>:ud r26.0<1;1,0>:ud 30:ud
        ror (8|M0) r123.0<1>:ud r27.0<1;1,0>:ud 30:ud
        ror (8|M0) r124.0<1>:ud r28.0<1;1,0>:ud 30:ud
        ror (8|M0) r125.0<1>:ud r29.0<1;1,0>:ud 30:ud
        ror (8|M0) r126.0<1>:ud r30.0<1;1,0>:ud 30:ud
        ror (8|M0) r127.0<1>:ud r31.0<1;1,0>:ud 30:ud
        sync.nop null {A@1}
        and (8|M0) r120.0<1>:ud r120.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r121.0<1>:ud r121.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r122.0<1>:ud r122.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r123.0<1>:ud r123.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r124.0<1>:ud r124.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r125.0<1>:ud r125.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r126.0<1>:ud r126.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r127.0<1>:ud r127.0<1;1,0>:ud 0x10101010:ud
        sync.allwr ($3)
        sync.nop null {A@1}
        bfn.0xF8 (8|M0) r120.0<1>:ud r40.0<1;0>:ud r3.7<0;0>:ud r120.0<1>:ud
        bfn.0xF8 (8|M0) r121.0<1>:ud r41.0<1;0>:ud r3.7<0;0>:ud r121.0<1>:ud
        bfn.0xF8 (8|M0) r122.0<1>:ud r42.0<1;0>:ud r3.7<0;0>:ud r122.0<1>:ud
        bfn.0xF8 (8|M0) r123.0<1>:ud r43.0<1;0>:ud r3.7<0;0>:ud r123.0<1>:ud
        bfn.0xF8 (8|M0) r124.0<1>:ud r44.0<1;0>:ud r3.7<0;0>:ud r124.0<1>:ud
        bfn.0xF8 (8|M0) r125.0<1>:ud r45.0<1;0>:ud r3.7<0;0>:ud r125.0<1>:ud
        bfn.0xF8 (8|M0) r126.0<1>:ud r46.0<1;0>:ud r3.7<0;0>:ud r126.0<1>:ud
        bfn.0xF8 (8|M0) r127.0<1>:ud r47.0<1;0>:ud r3.7<0;0>:ud r127.0<1>:ud
        sync.nop null {A@1}
        mul (8|M0) r96.0<1>:ud r120.0<2;1,0>:uw 257:uw
        mul (8|M0) r97.0<1>:ud r120.1<2;1,0>:uw 257:uw
        mul (8|M0) r98.0<1>:ud r121.0<2;1,0>:uw 257:uw
        mul (8|M0) r99.0<1>:ud r121.1<2;1,0>:uw 257:uw
        mul (8|M0) r100.0<1>:ud r122.0<2;1,0>:uw 257:uw
        mul (8|M0) r101.0<1>:ud r122.1<2;1,0>:uw 257:uw
        mul (8|M0) r102.0<1>:ud r123.0<2;1,0>:uw 257:uw
        mul (8|M0) r103.0<1>:ud r123.1<2;1,0>:uw 257:uw
        mul (8|M0) r104.0<1>:ud r124.0<2;1,0>:uw 257:uw
        mul (8|M0) r105.0<1>:ud r124.1<2;1,0>:uw 257:uw
        mul (8|M0) r106.0<1>:ud r125.0<2;1,0>:uw 257:uw
        mul (8|M0) r107.0<1>:ud r125.1<2;1,0>:uw 257:uw
        mul (8|M0) r108.0<1>:ud r126.0<2;1,0>:uw 257:uw
        mul (8|M0) r109.0<1>:ud r126.1<2;1,0>:uw 257:uw
        mul (8|M0) r110.0<1>:ud r127.0<2;1,0>:uw 257:uw
        mul (8|M0) r111.0<1>:ud r127.1<2;1,0>:uw 257:uw
        sync.nop null {A@1}
        bfn.0xF8 (8|M0) r96.0<1>:ud r96.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r97.0<1>:ud r97.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r98.0<1>:ud r98.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r99.0<1>:ud r99.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r100.0<1>:ud r100.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r101.0<1>:ud r101.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r102.0<1>:ud r102.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r103.0<1>:ud r103.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r104.0<1>:ud r104.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r105.0<1>:ud r105.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r106.0<1>:ud r106.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r107.0<1>:ud r107.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r108.0<1>:ud r108.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r109.0<1>:ud r109.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r110.0<1>:ud r110.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r111.0<1>:ud r111.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        sync.nop null {A@1}
        add (8|M0) r96.0<1>:hf r96.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r96.8<1>:hf r96.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r97.0<1>:hf r97.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r97.8<1>:hf r97.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r98.0<1>:hf r98.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r98.8<1>:hf r98.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r99.0<1>:hf r99.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r99.8<1>:hf r99.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r100.0<1>:hf r100.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r100.8<1>:hf r100.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r101.0<1>:hf r101.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r101.8<1>:hf r101.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r102.0<1>:hf r102.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r102.8<1>:hf r102.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r103.0<1>:hf r103.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r103.8<1>:hf r103.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r104.0<1>:hf r104.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r104.8<1>:hf r104.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r105.0<1>:hf r105.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r105.8<1>:hf r105.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r106.0<1>:hf r106.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r106.8<1>:hf r106.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r107.0<1>:hf r107.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r107.8<1>:hf r107.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r108.0<1>:hf r108.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r108.8<1>:hf r108.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r109.0<1>:hf r109.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r109.8<1>:hf r109.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r110.0<1>:hf r110.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r110.8<1>:hf r110.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r111.0<1>:hf r111.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r111.8<1>:hf r111.8<1;1,0>:hf -1024.0:hf
        sync.nop null {A@1}
        dpas.8x8 (8|M0) r112:f null:f r96:hf r64.0:hf {$12}
        dpas.8x8 (8|M0) r112:f r112:f r104:hf r72.0:hf {$12}
        dpas.8x8 (8|M0) r112:f r112:f r96:hf r80.0:hf {$12}
        dpas.8x8 (8|M0) r112:f r112:f r104:hf r88.0:hf {$12}
        sync.nop null {$12.dst}
        mad (8|M0) r160.0<1>:f r160.0<1;0>:f r17.0<1;0>:f r112.0<1>:f
        mad (8|M0) r161.0<1>:f r161.0<1;0>:f r17.0<1;0>:f r113.0<1>:f
        mad (8|M0) r162.0<1>:f r162.0<1;0>:f r17.0<1;0>:f r114.0<1>:f
        mad (8|M0) r163.0<1>:f r163.0<1;0>:f r17.0<1;0>:f r115.0<1>:f
        mad (8|M0) r164.0<1>:f r164.0<1;0>:f r17.0<1;0>:f r116.0<1>:f
        mad (8|M0) r165.0<1>:f r165.0<1;0>:f r17.0<1;0>:f r117.0<1>:f
        mad (8|M0) r166.0<1>:f r166.0<1;0>:f r17.0<1;0>:f r118.0<1>:f
        mad (8|M0) r167.0<1>:f r167.0<1;0>:f r17.0<1;0>:f r119.0<1>:f
        sync.nop null {A@1}
        mad (8|M0) r160.0<1>:f r160.0<1;0>:f r18.0<1;0>:f r168.0<1>:f
        mad (8|M0) r161.0<1>:f r161.0<1;0>:f r18.0<1;0>:f r169.0<1>:f
        mad (8|M0) r162.0<1>:f r162.0<1;0>:f r18.0<1;0>:f r170.0<1>:f
        mad (8|M0) r163.0<1>:f r163.0<1;0>:f r18.0<1;0>:f r171.0<1>:f
        mad (8|M0) r164.0<1>:f r164.0<1;0>:f r18.0<1;0>:f r172.0<1>:f
        mad (8|M0) r165.0<1>:f r165.0<1;0>:f r18.0<1;0>:f r173.0<1>:f
        mad (8|M0) r166.0<1>:f r166.0<1;0>:f r18.0<1;0>:f r174.0<1>:f
        mad (8|M0) r167.0<1>:f r167.0<1;0>:f r18.0<1;0>:f r175.0<1>:f
        sync.nop null {A@1}
// Channels 96..127
        sync.allwr ($6,$7,$8,$9)
        dpas.8x8 (8|M0) r112:f null:f r8:hf r128.0:hf {Atomic}
        dpas.8x8 (8|M0) r120:f null:f r8:hf r144.0:hf {$11}
        sync.nop null {$11.dst}
        dpas.8x8 (8|M0) r112:f r112:f r8:hf r136.0:hf {Atomic}
        dpas.8x8 (8|M0) r120:f r120:f r8:hf r152.0:hf {$10}
(W)     add (1|M0) r7.0<1>:ud r4.0<0;1,0>:ud 256:ud {A@1}
        sync.nop null {A@1}
(W)     send.ugm (1|M0) r64 r4 null:0 a0.0 0x2280F500 {ExBSO,$6}
(W)     send.ugm (1|M0) r72 r7 null:0 a0.0 0x2280F500 {ExBSO,$7}
(W)     send.ugm (1|M0) r80 r4 null:0 a0.1 0x2280F500 {ExBSO,$8}
(W)     send.ugm (1|M0) r88 r7 null:0 a0.1 0x2280F500 {ExBSO,$9}
        sync.allrd ($6,$7,$8,$9)
(W)     add (1|M0) r4.0<1>:ud r4.0<0;1,0>:ud 512:ud
        shr (8|M0) r17.0<1>:ud r21.0<1;1,0>:ud 24:ud
        shr (8|M0) r18.0<1>:ud r22.0<1;1,0>:ud 24:ud
        sync.nop null {A@1}
        and (8|M0) r17.0<1>:ud r17.0<1;1,0>:ud 63:ud
        and (8|M0) r18.0<1>:ud r18.0<1;1,0>:ud 63:ud
        sync.nop null {A@1}
        mov (8|M0) r17.0<1>:f r17.0<1;1,0>:ud
        mov (8|M0) r18.0<1>:f r18.0<1;1,0>:ud
        mov (8|M0) r16.0<1>:f r20.0<2;1,0>:hf
        shr (8|M0) r19.0<1>:ud r20.0<1;1,0>:ud 16:uw
        mov (8|M0) r19.0<1>:f -r19.0<2;1,0>:hf {A@1}
        sync.nop null {A@1}
        mul (8|M0) r17.0<1>:f r17.0<1;1,0>:f r16.0<1;1,0>:f
        mul (8|M0) r18.0<1>:f r18.0<1;1,0>:f r19.0<1;1,0>:f
        sync.allwr ($10,$11)
        add (8|M0) r168.0<1>:f r112.0<1;1,0>:f r120.0<1;1,0>:f
        add (8|M0) r169.0<1>:f r113.0<1;1,0>:f r121.0<1;1,0>:f
        add (8|M0) r170.0<1>:f r114.0<1;1,0>:f r122.0<1;1,0>:f
        add (8|M0) r171.0<1>:f r115.0<1;1,0>:f r123.0<1;1,0>:f
        add (8|M0) r172.0<1>:f r116.0<1;1,0>:f r124.0<1;1,0>:f
        add (8|M0) r173.0<1>:f r117.0<1;1,0>:f r125.0<1;1,0>:f
        add (8|M0) r174.0<1>:f r118.0<1;1,0>:f r126.0<1;1,0>:f
        add (8|M0) r175.0<1>:f r119.0<1;1,0>:f r127.0<1;1,0>:f
        sync.nop null {A@1}
        ror (8|M0) r120.0<1>:ud r24.0<1;1,0>:ud 31:ud
        ror (8|M0) r121.0<1>:ud r25.0<1;1,0>:ud 31:ud
        ror (8|M0) r122.0<1>:ud r26.0<1;1,0>:ud 31:ud
        ror (8|M0) r123.0<1>:ud r27.0<1;1,0>:ud 31:ud
        ror (8|M0) r124.0<1>:ud r28.0<1;1,0>:ud 31:ud
        ror (8|M0) r125.0<1>:ud r29.0<1;1,0>:ud 31:ud
        ror (8|M0) r126.0<1>:ud r30.0<1;1,0>:ud 31:ud
        ror (8|M0) r127.0<1>:ud r31.0<1;1,0>:ud 31:ud
        sync.nop null {A@1}
        and (8|M0) r120.0<1>:ud r120.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r121.0<1>:ud r121.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r122.0<1>:ud r122.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r123.0<1>:ud r123.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r124.0<1>:ud r124.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r125.0<1>:ud r125.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r126.0<1>:ud r126.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r127.0<1>:ud r127.0<1;1,0>:ud 0x10101010:ud
        shr (8|M0) r112.0<1>:ud r40.0<1;1,0>:ud 4:ud
        shr (8|M0) r113.0<1>:ud r41.0<1;1,0>:ud 4:ud
        shr (8|M0) r114.0<1>:ud r42.0<1;1,0>:ud 4:ud
        shr (8|M0) r115.0<1>:ud r43.0<1;1,0>:ud 4:ud
        shr (8|M0) r116.0<1>:ud r44.0<1;1,0>:ud 4:ud
        shr (8|M0) r117.0<1>:ud r45.0<1;1,0>:ud 4:ud
        shr (8|M0) r118.0<1>:ud r46.0<1;1,0>:ud 4:ud
        shr (8|M0) r119.0<1>:ud r47.0<1;1,0>:ud 4:ud
        sync.nop null {A@1}
        bfn.0xF8 (8|M0) r120.0<1>:ud r112.0<1;0>:ud r3.7<0;0>:ud r120.0<1>:ud
        bfn.0xF8 (8|M0) r121.0<1>:ud r113.0<1;0>:ud r3.7<0;0>:ud r121.0<1>:ud
        bfn.0xF8 (8|M0) r122.0<1>:ud r114.0<1;0>:ud r3.7<0;0>:ud r122.0<1>:ud
        bfn.0xF8 (8|M0) r123.0<1>:ud r115.0<1;0>:ud r3.7<0;0>:ud r123.0<1>:ud
        bfn.0xF8 (8|M0) r124.0<1>:ud r116.0<1;0>:ud r3.7<0;0>:ud r124.0<1>:ud
        bfn.0xF8 (8|M0) r125.0<1>:ud r117.0<1;0>:ud r3.7<0;0>:ud r125.0<1>:ud
        bfn.0xF8 (8|M0) r126.0<1>:ud r118.0<1;0>:ud r3.7<0;0>:ud r126.0<1>:ud
        bfn.0xF8 (8|M0) r127.0<1>:ud r119.0<1;0>:ud r3.7<0;0>:ud r127.0<1>:ud
        sync.nop null {A@1}
        mul (8|M0) r96.0<1>:ud r120.0<2;1,0>:uw 257:uw
        mul (8|M0) r97.0<1>:ud r120.1<2;1,0>:uw 257:uw
        mul (8|M0) r98.0<1>:ud r121.0<2;1,0>:uw 257:uw
        mul (8|M0) r99.0<1>:ud r121.1<2;1,0>:uw 257:uw
        mul (8|M0) r100.0<1>:ud r122.0<2;1,0>:uw 257:uw
        mul (8|M0) r101.0<1>:ud r122.1<2;1,0>:uw 257:uw
        mul (8|M0) r102.0<1>:ud r123.0<2;1,0>:uw 257:uw
        mul (8|M0) r103.0<1>:ud r123.1<2;1,0>:uw 257:uw
        mul (8|M0) r104.0<1>:ud r124.0<2;1,0>:uw 257:uw
        mul (8|M0) r105.0<1>:ud r124.1<2;1,0>:uw 257:uw
        mul (8|M0) r106.0<1>:ud r125.0<2;1,0>:uw 257:uw
        mul (8|M0) r107.0<1>:ud r125.1<2;1,0>:uw 257:uw
        mul (8|M0) r108.0<1>:ud r126.0<2;1,0>:uw 257:uw
        mul (8|M0) r109.0<1>:ud r126.1<2;1,0>:uw 257:uw
        mul (8|M0) r110.0<1>:ud r127.0<2;1,0>:uw 257:uw
        mul (8|M0) r111.0<1>:ud r127.1<2;1,0>:uw 257:uw
        sync.nop null {A@1}
        bfn.0xF8 (8|M0) r96.0<1>:ud r96.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r97.0<1>:ud r97.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r98.0<1>:ud r98.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r99.0<1>:ud r99.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r100.0<1>:ud r100.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r101.0<1>:ud r101.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r102.0<1>:ud r102.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r103.0<1>:ud r103.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r104.0<1>:ud r104.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r105.0<1>:ud r105.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r106.0<1>:ud r106.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r107.0<1>:ud r107.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r108.0<1>:ud r108.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r109.0<1>:ud r109.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r110.0<1>:ud r110.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r111.0<1>:ud r111.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        sync.nop null {A@1}
        add (8|M0) r96.0<1>:hf r96.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r96.8<1>:hf r96.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r97.0<1>:hf r97.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r97.8<1>:hf r97.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r98.0<1>:hf r98.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r98.8<1>:hf r98.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r99.0<1>:hf r99.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r99.8<1>:hf r99.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r100.0<1>:hf r100.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r100.8<1>:hf r100.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r101.0<1>:hf r101.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r101.8<1>:hf r101.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r102.0<1>:hf r102.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r102.8<1>:hf r102.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r103.0<1>:hf r103.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r103.8<1>:hf r103.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r104.0<1>:hf r104.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r104.8<1>:hf r104.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r105.0<1>:hf r105.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r105.8<1>:hf r105.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r106.0<1>:hf r106.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r106.8<1>:hf r106.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r107.0<1>:hf r107.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r107.8<1>:hf r107.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r108.0<1>:hf r108.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r108.8<1>:hf r108.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r109.0<1>:hf r109.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r109.8<1>:hf r109.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r110.0<1>:hf r110.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r110.8<1>:hf r110.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r111.0<1>:hf r111.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r111.8<1>:hf r111.8<1;1,0>:hf -1024.0:hf
        sync.nop null {A@1}
        dpas.8x8 (8|M0) r112:f null:f r96:hf r128.0:hf {$12}
        dpas.8x8 (8|M0) r112:f r112:f r104:hf r136.0:hf {$12}
        dpas.8x8 (8|M0) r112:f r112:f r96:hf r144.0:hf {$12}
        dpas.8x8 (8|M0) r112:f r112:f r104:hf r152.0:hf {$12}
        sync.nop null {$12.dst}
        mad (8|M0) r160.0<1>:f r160.0<1;0>:f r17.0<1;0>:f r112.0<1>:f
        mad (8|M0) r161.0<1>:f r161.0<1;0>:f r17.0<1;0>:f r113.0<1>:f
        mad (8|M0) r162.0<1>:f r162.0<1;0>:f r17.0<1;0>:f r114.0<1>:f
        mad (8|M0) r163.0<1>:f r163.0<1;0>:f r17.0<1;0>:f r115.0<1>:f
        mad (8|M0) r164.0<1>:f r164.0<1;0>:f r17.0<1;0>:f r116.0<1>:f
        mad (8|M0) r165.0<1>:f r165.0<1;0>:f r17.0<1;0>:f r117.0<1>:f
        mad (8|M0) r166.0<1>:f r166.0<1;0>:f r17.0<1;0>:f r118.0<1>:f
        mad (8|M0) r167.0<1>:f r167.0<1;0>:f r17.0<1;0>:f r119.0<1>:f
        sync.nop null {A@1}
        mad (8|M0) r160.0<1>:f r160.0<1;0>:f r18.0<1;0>:f r168.0<1>:f
        mad (8|M0) r161.0<1>:f r161.0<1;0>:f r18.0<1;0>:f r169.0<1>:f
        mad (8|M0) r162.0<1>:f r162.0<1;0>:f r18.0<1;0>:f r170.0<1>:f
        mad (8|M0) r163.0<1>:f r163.0<1;0>:f r18.0<1;0>:f r171.0<1>:f
        mad (8|M0) r164.0<1>:f r164.0<1;0>:f r18.0<1;0>:f r172.0<1>:f
        mad (8|M0) r165.0<1>:f r165.0<1;0>:f r18.0<1;0>:f r173.0<1>:f
        mad (8|M0) r166.0<1>:f r166.0<1;0>:f r18.0<1;0>:f r174.0<1>:f
        mad (8|M0) r167.0<1>:f r167.0<1;0>:f r18.0<1;0>:f r175.0<1>:f
        sync.nop null {A@1}
// Channels 128..159
        sync.allwr ($6,$7,$8,$9)
        dpas.8x8 (8|M0) r112:f null:f r8:hf r64.0:hf {Atomic}
        dpas.8x8 (8|M0) r120:f null:f r8:hf r80.0:hf {$11}
        sync.nop null {$11.dst}
        dpas.8x8 (8|M0) r112:f r112:f r8:hf r72.0:hf {Atomic}
        dpas.8x8 (8|M0) r120:f r120:f r8:hf r88.0:hf {$10}
(W)     add (1|M0) r7.0<1>:ud r4.0<0;1,0>:ud 256:ud {A@1}
        sync.nop null {A@1}
(W)     send.ugm (1|M0) r128 r4 null:0 a0.0 0x2280F500 {ExBSO,$6}
(W)     send.ugm (1|M0) r136 r7 null:0 a0.0 0x2280F500 {ExBSO,$7}
(W)     send.ugm (1|M0) r144 r4 null:0 a0.1 0x2280F500 {ExBSO,$8}
(W)     send.ugm (1|M0) r152 r7 null:0 a0.1 0x2280F500 {ExBSO,$9}
        sync.allrd ($6,$7,$8,$9)
(W)     add (1|M0) r4.0<1>:ud r4.0<0;1,0>:ud 512:ud
        shr (8|M0) r17.0<1>:ud r21.0<1;1,0>:ud 2:ud
        shr (8|M0) r18.0<1>:ud r22.0<1;1,0>:ud 2:ud
        sync.nop null {A@1}
        and (8|M0) r17.0<1>:ud r17.0<1;1,0>:ud 48:ud
        and (8|M0) r18.0<1>:ud r18.0<1;1,0>:ud 48:ud
        shr (8|M0) r16.0<1>:ud r23.0<1;1,0>:ud 0:ud
        shr (8|M0) r19.0<1>:ud r23.0<1;1,0>:ud 4:ud
        sync.nop null {A@1}
        and (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud 15:ud
        and (8|M0) r19.0<1>:ud r19.0<1;1,0>:ud 15:ud
        sync.nop null {A@1}
        or (8|M0) r17.0<1>:ud r17.0<1;1,0>:ud r16.0<1;1,0>:ud
        or (8|M0) r18.0<1>:ud r18.0<1;1,0>:ud r19.0<1;1,0>:ud
        sync.nop null {A@1}
        mov (8|M0) r17.0<1>:f r17.0<1;1,0>:ud
        mov (8|M0) r18.0<1>:f r18.0<1;1,0>:ud
        mov (8|M0) r16.0<1>:f r20.0<2;1,0>:hf
        shr (8|M0) r19.0<1>:ud r20.0<1;1,0>:ud 16:uw
        mov (8|M0) r19.0<1>:f -r19.0<2;1,0>:hf {A@1}
        sync.nop null {A@1}
        mul (8|M0) r17.0<1>:f r17.0<1;1,0>:f r16.0<1;1,0>:f
        mul (8|M0) r18.0<1>:f r18.0<1;1,0>:f r19.0<1;1,0>:f
        sync.allwr ($10,$11)
        add (8|M0) r168.0<1>:f r112.0<1;1,0>:f r120.0<1;1,0>:f
        add (8|M0) r169.0<1>:f r113.0<1;1,0>:f r121.0<1;1,0>:f
        add (8|M0) r170.0<1>:f r114.0<1;1,0>:f r122.0<1;1,0>:f
        add (8|M0) r171.0<1>:f r115.0<1;1,0>:f r123.0<1;1,0>:f
        add (8|M0) r172.0<1>:f r116.0<1;1,0>:f r124.0<1;1,0>:f
        add (8|M0) r173.0<1>:f r117.0<1;1,0>:f r125.0<1;1,0>:f
        add (8|M0) r174.0<1>:f r118.0<1;1,0>:f r126.0<1;1,0>:f
        add (8|M0) r175.0<1>:f r119.0<1;1,0>:f r127.0<1;1,0>:f
        sync.nop null {A@1}
        ror (8|M0) r120.0<1>:ud r24.0<1;1,0>:ud 0:ud
        ror (8|M0) r121.0<1>:ud r25.0<1;1,0>:ud 0:ud
        ror (8|M0) r122.0<1>:ud r26.0<1;1,0>:ud 0:ud
        ror (8|M0) r123.0<1>:ud r27.0<1;1,0>:ud 0:ud
        ror (8|M0) r124.0<1>:ud r28.0<1;1,0>:ud 0:ud
        ror (8|M0) r125.0<1>:ud r29.0<1;1,0>:ud 0:ud
        ror (8|M0) r126.0<1>:ud r30.0<1;1,0>:ud 0:ud
        ror (8|M0) r127.0<1>:ud r31.0<1;1,0>:ud 0:ud
        sync.nop null {A@1}
        and (8|M0) r120.0<1>:ud r120.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r121.0<1>:ud r121.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r122.0<1>:ud r122.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r123.0<1>:ud r123.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r124.0<1>:ud r124.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r125.0<1>:ud r125.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r126.0<1>:ud r126.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r127.0<1>:ud r127.0<1;1,0>:ud 0x10101010:ud
        sync.allwr ($4)
        sync.nop null {A@1}
        bfn.0xF8 (8|M0) r120.0<1>:ud r48.0<1;0>:ud r3.7<0;0>:ud r120.0<1>:ud
        bfn.0xF8 (8|M0) r121.0<1>:ud r49.0<1;0>:ud r3.7<0;0>:ud r121.0<1>:ud
        bfn.0xF8 (8|M0) r122.0<1>:ud r50.0<1;0>:ud r3.7<0;0>:ud r122.0<1>:ud
        bfn.0xF8 (8|M0) r123.0<1>:ud r51.0<1;0>:ud r3.7<0;0>:ud r123.0<1>:ud
        bfn.0xF8 (8|M0) r124.0<1>:ud r52.0<1;0>:ud r3.7<0;0>:ud r124.0<1>:ud
        bfn.0xF8 (8|M0) r125.0<1>:ud r53.0<1;0>:ud r3.7<0;0>:ud r125.0<1>:ud
        bfn.0xF8 (8|M0) r126.0<1>:ud r54.0<1;0>:ud r3.7<0;0>:ud r126.0<1>:ud
        bfn.0xF8 (8|M0) r127.0<1>:ud r55.0<1;0>:ud r3.7<0;0>:ud r127.0<1>:ud
        sync.nop null {A@1}
        mul (8|M0) r96.0<1>:ud r120.0<2;1,0>:uw 257:uw
        mul (8|M0) r97.0<1>:ud r120.1<2;1,0>:uw 257:uw
        mul (8|M0) r98.0<1>:ud r121.0<2;1,0>:uw 257:uw
        mul (8|M0) r99.0<1>:ud r121.1<2;1,0>:uw 257:uw
        mul (8|M0) r100.0<1>:ud r122.0<2;1,0>:uw 257:uw
        mul (8|M0) r101.0<1>:ud r122.1<2;1,0>:uw 257:uw
        mul (8|M0) r102.0<1>:ud r123.0<2;1,0>:uw 257:uw
        mul (8|M0) r103.0<1>:ud r123.1<2;1,0>:uw 257:uw
        mul (8|M0) r104.0<1>:ud r124.0<2;1,0>:uw 257:uw
        mul (8|M0) r105.0<1>:ud r124.1<2;1,0>:uw 257:uw
        mul (8|M0) r106.0<1>:ud r125.0<2;1,0>:uw 257:uw
        mul (8|M0) r107.0<1>:ud r125.1<2;1,0>:uw 257:uw
        mul (8|M0) r108.0<1>:ud r126.0<2;1,0>:uw 257:uw
        mul (8|M0) r109.0<1>:ud r126.1<2;1,0>:uw 257:uw
        mul (8|M0) r110.0<1>:ud r127.0<2;1,0>:uw 257:uw
        mul (8|M0) r111.0<1>:ud r127.1<2;1,0>:uw 257:uw
        sync.nop null {A@1}
        bfn.0xF8 (8|M0) r96.0<1>:ud r96.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r97.0<1>:ud r97.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r98.0<1>:ud r98.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r99.0<1>:ud r99.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r100.0<1>:ud r100.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r101.0<1>:ud r101.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r102.0<1>:ud r102.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r103.0<1>:ud r103.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r104.0<1>:ud r104.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r105.0<1>:ud r105.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r106.0<1>:ud r106.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r107.0<1>:ud r107.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r108.0<1>:ud r108.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r109.0<1>:ud r109.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r110.0<1>:ud r110.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r111.0<1>:ud r111.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        sync.nop null {A@1}
        add (8|M0) r96.0<1>:hf r96.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r96.8<1>:hf r96.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r97.0<1>:hf r97.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r97.8<1>:hf r97.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r98.0<1>:hf r98.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r98.8<1>:hf r98.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r99.0<1>:hf r99.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r99.8<1>:hf r99.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r100.0<1>:hf r100.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r100.8<1>:hf r100.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r101.0<1>:hf r101.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r101.8<1>:hf r101.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r102.0<1>:hf r102.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r102.8<1>:hf r102.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r103.0<1>:hf r103.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r103.8<1>:hf r103.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r104.0<1>:hf r104.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r104.8<1>:hf r104.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r105.0<1>:hf r105.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r105.8<1>:hf r105.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r106.0<1>:hf r106.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r106.8<1>:hf r106.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r107.0<1>:hf r107.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r107.8<1>:hf r107.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r108.0<1>:hf r108.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r108.8<1>:hf r108.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r109.0<1>:hf r109.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r109.8<1>:hf r109.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r110.0<1>:hf r110.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r110.8<1>:hf r110.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r111.0<1>:hf r111.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r111.8<1>:hf r111.8<1;1,0>:hf -1024.0:hf
        sync.nop null {A@1}
        dpas.8x8 (8|M0) r112:f null:f r96:hf r64.0:hf {$12}
        dpas.8x8 (8|M0) r112:f r112:f r104:hf r72.0:hf {$12}
        dpas.8x8 (8|M0) r112:f r112:f r96:hf r80.0:hf {$12}
        dpas.8x8 (8|M0) r112:f r112:f r104:hf r88.0:hf {$12}
        sync.nop null {$12.dst}
        mad (8|M0) r160.0<1>:f r160.0<1;0>:f r17.0<1;0>:f r112.0<1>:f
        mad (8|M0) r161.0<1>:f r161.0<1;0>:f r17.0<1;0>:f r113.0<1>:f
        mad (8|M0) r162.0<1>:f r162.0<1;0>:f r17.0<1;0>:f r114.0<1>:f
        mad (8|M0) r163.0<1>:f r163.0<1;0>:f r17.0<1;0>:f r115.0<1>:f
        mad (8|M0) r164.0<1>:f r164.0<1;0>:f r17.0<1;0>:f r116.0<1>:f
        mad (8|M0) r165.0<1>:f r165.0<1;0>:f r17.0<1;0>:f r117.0<1>:f
        mad (8|M0) r166.0<1>:f r166.0<1;0>:f r17.0<1;0>:f r118.0<1>:f
        mad (8|M0) r167.0<1>:f r167.0<1;0>:f r17.0<1;0>:f r119.0<1>:f
        sync.nop null {A@1}
        mad (8|M0) r160.0<1>:f r160.0<1;0>:f r18.0<1;0>:f r168.0<1>:f
        mad (8|M0) r161.0<1>:f r161.0<1;0>:f r18.0<1;0>:f r169.0<1>:f
        mad (8|M0) r162.0<1>:f r162.0<1;0>:f r18.0<1;0>:f r170.0<1>:f
        mad (8|M0) r163.0<1>:f r163.0<1;0>:f r18.0<1;0>:f r171.0<1>:f
        mad (8|M0) r164.0<1>:f r164.0<1;0>:f r18.0<1;0>:f r172.0<1>:f
        mad (8|M0) r165.0<1>:f r165.0<1;0>:f r18.0<1;0>:f r173.0<1>:f
        mad (8|M0) r166.0<1>:f r166.0<1;0>:f r18.0<1;0>:f r174.0<1>:f
        mad (8|M0) r167.0<1>:f r167.0<1;0>:f r18.0<1;0>:f r175.0<1>:f
        sync.nop null {A@1}
// Channels 160..191
        sync.allwr ($6,$7,$8,$9)
        dpas.8x8 (8|M0) r112:f null:f r8:hf r128.0:hf {Atomic}
        dpas.8x8 (8|M0) r120:f null:f r8:hf r144.0:hf {$11}
        sync.nop null {$11.dst}
        dpas.8x8 (8|M0) r112:f r112:f r8:hf r136.0:hf {Atomic}
        dpas.8x8 (8|M0) r120:f r120:f r8:hf r152.0:hf {$10}
(W)     add (1|M0) r7.0<1>:ud r4.0<0;1,0>:ud 256:ud {A@1}
        sync.nop null {A@1}
(W)     send.ugm (1|M0) r64 r4 null:0 a0.0 0x2280F500 {ExBSO,$6}
(W)     send.ugm (1|M0) r72 r7 null:0 a0.0 0x2280F500 {ExBSO,$7}
(W)     send.ugm (1|M0) r80 r4 null:0 a0.1 0x2280F500 {ExBSO,$8}
(W)     send.ugm (1|M0) r88 r7 null:0 a0.1 0x2280F500 {ExBSO,$9}
        sync.allrd ($6,$7,$8,$9)
(W)     add (1|M0) r4.0<1>:ud r4.0<0;1,0>:ud 512:ud
        shr (8|M0) r17.0<1>:ud r21.0<1;1,0>:ud 10:ud
        shr (8|M0) r18.0<1>:ud r22.0<1;1,0>:ud 10:ud
        sync.nop null {A@1}
        and (8|M0) r17.0<1>:ud r17.0<1;1,0>:ud 48:ud
        and (8|M0) r18.0<1>:ud r18.0<1;1,0>:ud 48:ud
        shr (8|M0) r16.0<1>:ud r23.0<1;1,0>:ud 8:ud
        shr (8|M0) r19.0<1>:ud r23.0<1;1,0>:ud 12:ud
        sync.nop null {A@1}
        and (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud 15:ud
        and (8|M0) r19.0<1>:ud r19.0<1;1,0>:ud 15:ud
        sync.nop null {A@1}
        or (8|M0) r17.0<1>:ud r17.0<1;1,0>:ud r16.0<1;1,0>:ud
        or (8|M0) r18.0<1>:ud r18.0<1;1,0>:ud r19.0<1;1,0>:ud
        sync.nop null {A@1}
        mov (8|M0) r17.0<1>:f r17.0<1;1,0>:ud
        mov (8|M0) r18.0<1>:f r18.0<1;1,0>:ud
        mov (8|M0) r16.0<1>:f r20.0<2;1,0>:hf
        shr (8|M0) r19.0<1>:ud r20.0<1;1,0>:ud 16:uw
        mov (8|M0) r19.0<1>:f -r19.0<2;1,0>:hf {A@1}
        sync.nop null {A@1}
        mul (8|M0) r17.0<1>:f r17.0<1;1,0>:f r16.0<1;1,0>:f
        mul (8|M0) r18.0<1>:f r18.0<1;1,0>:f r19.0<1;1,0>:f
        sync.allwr ($10,$11)
        add (8|M0) r168.0<1>:f r112.0<1;1,0>:f r120.0<1;1,0>:f
        add (8|M0) r169.0<1>:f r113.0<1;1,0>:f r121.0<1;1,0>:f
        add (8|M0) r170.0<1>:f r114.0<1;1,0>:f r122.0<1;1,0>:f
        add (8|M0) r171.0<1>:f r115.0<1;1,0>:f r123.0<1;1,0>:f
        add (8|M0) r172.0<1>:f r116.0<1;1,0>:f r124.0<1;1,0>:f
        add (8|M0) r173.0<1>:f r117.0<1;1,0>:f r125.0<1;1,0>:f
        add (8|M0) r174.0<1>:f r118.0<1;1,0>:f r126.0<1;1,0>:f
        add (8|M0) r175.0<1>:f r119.0<1;1,0>:f r127.0<1;1,0>:f
        sync.nop null {A@1}
        ror (8|M0) r120.0<1>:ud r24.0<1;1,0>:ud 1:ud
        ror (8|M0) r121.0<1>:ud r25.0<1;1,0>:ud 1:ud
        ror (8|M0) r122.0<1>:ud r26.0<1;1,0>:ud 1:ud
        ror (8|M0) r123.0<1>:ud r27.0<1;1,0>:ud 1:ud
        ror (8|M0) r124.0<1>:ud r28.0<1;1,0>:ud 1:ud
        ror (8|M0) r125.0<1>:ud r29.0<1;1,0>:ud 1:ud
        ror (8|M0) r126.0<1>:ud r30.0<1;1,0>:ud 1:ud
        ror (8|M0) r127.0<1>:ud r31.0<1;1,0>:ud 1:ud
        sync.nop null {A@1}
        and (8|M0) r120.0<1>:ud r120.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r121.0<1>:ud r121.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r122.0<1>:ud r122.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r123.0<1>:ud r123.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r124.0<1>:ud r124.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r125.0<1>:ud r125.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r126.0<1>:ud r126.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r127.0<1>:ud r127.0<1;1,0>:ud 0x10101010:ud
        shr (8|M0) r112.0<1>:ud r48.0<1;1,0>:ud 4:ud
        shr (8|M0) r113.0<1>:ud r49.0<1;1,0>:ud 4:ud
        shr (8|M0) r114.0<1>:ud r50.0<1;1,0>:ud 4:ud
        shr (8|M0) r115.0<1>:ud r51.0<1;1,0>:ud 4:ud
        shr (8|M0) r116.0<1>:ud r52.0<1;1,0>:ud 4:ud
        shr (8|M0) r117.0<1>:ud r53.0<1;1,0>:ud 4:ud
        shr (8|M0) r118.0<1>:ud r54.0<1;1,0>:ud 4:ud
        shr (8|M0) r119.0<1>:ud r55.0<1;1,0>:ud 4:ud
        sync.nop null {A@1}
        bfn.0xF8 (8|M0) r120.0<1>:ud r112.0<1;0>:ud r3.7<0;0>:ud r120.0<1>:ud
        bfn.0xF8 (8|M0) r121.0<1>:ud r113.0<1;0>:ud r3.7<0;0>:ud r121.0<1>:ud
        bfn.0xF8 (8|M0) r122.0<1>:ud r114.0<1;0>:ud r3.7<0;0>:ud r122.0<1>:ud
        bfn.0xF8 (8|M0) r123.0<1>:ud r115.0<1;0>:ud r3.7<0;0>:ud r123.0<1>:ud
        bfn.0xF8 (8|M0) r124.0<1>:ud r116.0<1;0>:ud r3.7<0;0>:ud r124.0<1>:ud
        bfn.0xF8 (8|M0) r125.0<1>:ud r117.0<1;0>:ud r3.7<0;0>:ud r125.0<1>:ud
        bfn.0xF8 (8|M0) r126.0<1>:ud r118.0<1;0>:ud r3.7<0;0>:ud r126.0<1>:ud
        bfn.0xF8 (8|M0) r127.0<1>:ud r119.0<1;0>:ud r3.7<0;0>:ud r127.0<1>:ud
        sync.nop null {A@1}
        mul (8|M0) r96.0<1>:ud r120.0<2;1,0>:uw 257:uw
        mul (8|M0) r97.0<1>:ud r120.1<2;1,0>:uw 257:uw
        mul (8|M0) r98.0<1>:ud r121.0<2;1,0>:uw 257:uw
        mul (8|M0) r99.0<1>:ud r121.1<2;1,0>:uw 257:uw
        mul (8|M0) r100.0<1>:ud r122.0<2;1,0>:uw 257:uw
        mul (8|M0) r101.0<1>:ud r122.1<2;1,0>:uw 257:uw
        mul (8|M0) r102.0<1>:ud r123.0<2;1,0>:uw 257:uw
        mul (8|M0) r103.0<1>:ud r123.1<2;1,0>:uw 257:uw
        mul (8|M0) r104.0<1>:ud r124.0<2;1,0>:uw 257:uw
        mul (8|M0) r105.0<1>:ud r124.1<2;1,0>:uw 257:uw
        mul (8|M0) r106.0<1>:ud r125.0<2;1,0>:uw 257:uw
        mul (8|M0) r107.0<1>:ud r125.1<2;1,0>:uw 257:uw
        mul (8|M0) r108.0<1>:ud r126.0<2;1,0>:uw 257:uw
        mul (8|M0) r109.0<1>:ud r126.1<2;1,0>:uw 257:uw
        mul (8|M0) r110.0<1>:ud r127.0<2;1,0>:uw 257:uw
        mul (8|M0) r111.0<1>:ud r127.1<2;1,0>:uw 257:uw
        sync.nop null {A@1}
        bfn.0xF8 (8|M0) r96.0<1>:ud r96.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r97.0<1>:ud r97.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r98.0<1>:ud r98.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r99.0<1>:ud r99.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r100.0<1>:ud r100.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r101.0<1>:ud r101.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r102.0<1>:ud r102.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r103.0<1>:ud r103.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r104.0<1>:ud r104.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r105.0<1>:ud r105.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r106.0<1>:ud r106.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r107.0<1>:ud r107.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r108.0<1>:ud r108.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r109.0<1>:ud r109.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r110.0<1>:ud r110.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r111.0<1>:ud r111.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        sync.nop null {A@1}
        add (8|M0) r96.0<1>:hf r96.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r96.8<1>:hf r96.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r97.0<1>:hf r97.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r97.8<1>:hf r97.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r98.0<1>:hf r98.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r98.8<1>:hf r98.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r99.0<1>:hf r99.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r99.8<1>:hf r99.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r100.0<1>:hf r100.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r100.8<1>:hf r100.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r101.0<1>:hf r101.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r101.8<1>:hf r101.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r102.0<1>:hf r102.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r102.8<1>:hf r102.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r103.0<1>:hf r103.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r103.8<1>:hf r103.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r104.0<1>:hf r104.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r104.8<1>:hf r104.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r105.0<1>:hf r105.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r105.8<1>:hf r105.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r106.0<1>:hf r106.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r106.8<1>:hf r106.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r107.0<1>:hf r107.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r107.8<1>:hf r107.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r108.0<1>:hf r108.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r108.8<1>:hf r108.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r109.0<1>:hf r109.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r109.8<1>:hf r109.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r110.0<1>:hf r110.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r110.8<1>:hf r110.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r111.0<1>:hf r111.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r111.8<1>:hf r111.8<1;1,0>:hf -1024.0:hf
        sync.nop null {A@1}
        dpas.8x8 (8|M0) r112:f null:f r96:hf r128.0:hf {$12}
        dpas.8x8 (8|M0) r112:f r112:f r104:hf r136.0:hf {$12}
        dpas.8x8 (8|M0) r112:f r112:f r96:hf r144.0:hf {$12}
        dpas.8x8 (8|M0) r112:f r112:f r104:hf r152.0:hf {$12}
        sync.nop null {$12.dst}
        mad (8|M0) r160.0<1>:f r160.0<1;0>:f r17.0<1;0>:f r112.0<1>:f
        mad (8|M0) r161.0<1>:f r161.0<1;0>:f r17.0<1;0>:f r113.0<1>:f
        mad (8|M0) r162.0<1>:f r162.0<1;0>:f r17.0<1;0>:f r114.0<1>:f
        mad (8|M0) r163.0<1>:f r163.0<1;0>:f r17.0<1;0>:f r115.0<1>:f
        mad (8|M0) r164.0<1>:f r164.0<1;0>:f r17.0<1;0>:f r116.0<1>:f
        mad (8|M0) r165.0<1>:f r165.0<1;0>:f r17.0<1;0>:f r117.0<1>:f
        mad (8|M0) r166.0<1>:f r166.0<1;0>:f r17.0<1;0>:f r118.0<1>:f
        mad (8|M0) r167.0<1>:f r167.0<1;0>:f r17.0<1;0>:f r119.0<1>:f
        sync.nop null {A@1}
        mad (8|M0) r160.0<1>:f r160.0<1;0>:f r18.0<1;0>:f r168.0<1>:f
        mad (8|M0) r161.0<1>:f r161.0<1;0>:f r18.0<1;0>:f r169.0<1>:f
        mad (8|M0) r162.0<1>:f r162.0<1;0>:f r18.0<1;0>:f r170.0<1>:f
        mad (8|M0) r163.0<1>:f r163.0<1;0>:f r18.0<1;0>:f r171.0<1>:f
        mad (8|M0) r164.0<1>:f r164.0<1;0>:f r18.0<1;0>:f r172.0<1>:f
        mad (8|M0) r165.0<1>:f r165.0<1;0>:f r18.0<1;0>:f r173.0<1>:f
        mad (8|M0) r166.0<1>:f r166.0<1;0>:f r18.0<1;0>:f r174.0<1>:f
        mad (8|M0) r167.0<1>:f r167.0<1;0>:f r18.0<1;0>:f r175.0<1>:f
        sync.nop null {A@1}
// The last 64 channels only need r56..63. Load the next block's
// first three nibble panels while those channels are being projected.
        add (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud 1408:ud
(W)     add (1|M0) r3.5<1>:d r3.5<0;1,0>:d -1:w
(W)     cmp (8|M0) (gt)f0.1 null<1>:d r3.5<0;1,0>:d 0:w {A@1}
        sync.nop null {A@1}
(W&~f0.1) jmpi LfinalPanels
        add (8|M0) r16.0<1>:ud r6.0<1;1,0>:ud 384:ud
        add (8|M0) r17.0<1>:ud r6.0<1;1,0>:ud 640:ud
        add (8|M0) r18.0<1>:ud r6.0<1;1,0>:ud 896:ud
        sync.nop null {A@1}
        send.ugm (8|M0) r32 r16 null:0 a0.2 0x228A4500 {ExBSO,$2}
        send.ugm (8|M0) r40 r17 null:0 a0.2 0x228A4500 {ExBSO,$3}
        send.ugm (8|M0) r48 r18 null:0 a0.2 0x228A4500 {ExBSO,$4}
        sync.allrd ($2,$3,$4)
LfinalPanels:
// Channels 192..223
        sync.allwr ($6,$7,$8,$9)
        dpas.8x8 (8|M0) r112:f null:f r8:hf r64.0:hf {Atomic}
        dpas.8x8 (8|M0) r120:f null:f r8:hf r80.0:hf {$11}
        sync.nop null {$11.dst}
        dpas.8x8 (8|M0) r112:f r112:f r8:hf r72.0:hf {Atomic}
        dpas.8x8 (8|M0) r120:f r120:f r8:hf r88.0:hf {$10}
(W)     add (1|M0) r7.0<1>:ud r4.0<0;1,0>:ud 256:ud {A@1}
        sync.nop null {A@1}
(W)     send.ugm (1|M0) r128 r4 null:0 a0.0 0x2280F500 {ExBSO,$6}
(W)     send.ugm (1|M0) r136 r7 null:0 a0.0 0x2280F500 {ExBSO,$7}
(W)     send.ugm (1|M0) r144 r4 null:0 a0.1 0x2280F500 {ExBSO,$8}
(W)     send.ugm (1|M0) r152 r7 null:0 a0.1 0x2280F500 {ExBSO,$9}
        sync.allrd ($6,$7,$8,$9)
(W)     add (1|M0) r4.0<1>:ud r4.0<0;1,0>:ud 512:ud
        shr (8|M0) r17.0<1>:ud r21.0<1;1,0>:ud 18:ud
        shr (8|M0) r18.0<1>:ud r22.0<1;1,0>:ud 18:ud
        sync.nop null {A@1}
        and (8|M0) r17.0<1>:ud r17.0<1;1,0>:ud 48:ud
        and (8|M0) r18.0<1>:ud r18.0<1;1,0>:ud 48:ud
        shr (8|M0) r16.0<1>:ud r23.0<1;1,0>:ud 16:ud
        shr (8|M0) r19.0<1>:ud r23.0<1;1,0>:ud 20:ud
        sync.nop null {A@1}
        and (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud 15:ud
        and (8|M0) r19.0<1>:ud r19.0<1;1,0>:ud 15:ud
        sync.nop null {A@1}
        or (8|M0) r17.0<1>:ud r17.0<1;1,0>:ud r16.0<1;1,0>:ud
        or (8|M0) r18.0<1>:ud r18.0<1;1,0>:ud r19.0<1;1,0>:ud
        sync.nop null {A@1}
        mov (8|M0) r17.0<1>:f r17.0<1;1,0>:ud
        mov (8|M0) r18.0<1>:f r18.0<1;1,0>:ud
        mov (8|M0) r16.0<1>:f r20.0<2;1,0>:hf
        shr (8|M0) r19.0<1>:ud r20.0<1;1,0>:ud 16:uw
        mov (8|M0) r19.0<1>:f -r19.0<2;1,0>:hf {A@1}
        sync.nop null {A@1}
        mul (8|M0) r17.0<1>:f r17.0<1;1,0>:f r16.0<1;1,0>:f
        mul (8|M0) r18.0<1>:f r18.0<1;1,0>:f r19.0<1;1,0>:f
        sync.allwr ($10,$11)
        add (8|M0) r168.0<1>:f r112.0<1;1,0>:f r120.0<1;1,0>:f
        add (8|M0) r169.0<1>:f r113.0<1;1,0>:f r121.0<1;1,0>:f
        add (8|M0) r170.0<1>:f r114.0<1;1,0>:f r122.0<1;1,0>:f
        add (8|M0) r171.0<1>:f r115.0<1;1,0>:f r123.0<1;1,0>:f
        add (8|M0) r172.0<1>:f r116.0<1;1,0>:f r124.0<1;1,0>:f
        add (8|M0) r173.0<1>:f r117.0<1;1,0>:f r125.0<1;1,0>:f
        add (8|M0) r174.0<1>:f r118.0<1;1,0>:f r126.0<1;1,0>:f
        add (8|M0) r175.0<1>:f r119.0<1;1,0>:f r127.0<1;1,0>:f
        sync.nop null {A@1}
        ror (8|M0) r120.0<1>:ud r24.0<1;1,0>:ud 2:ud
        ror (8|M0) r121.0<1>:ud r25.0<1;1,0>:ud 2:ud
        ror (8|M0) r122.0<1>:ud r26.0<1;1,0>:ud 2:ud
        ror (8|M0) r123.0<1>:ud r27.0<1;1,0>:ud 2:ud
        ror (8|M0) r124.0<1>:ud r28.0<1;1,0>:ud 2:ud
        ror (8|M0) r125.0<1>:ud r29.0<1;1,0>:ud 2:ud
        ror (8|M0) r126.0<1>:ud r30.0<1;1,0>:ud 2:ud
        ror (8|M0) r127.0<1>:ud r31.0<1;1,0>:ud 2:ud
        sync.nop null {A@1}
        and (8|M0) r120.0<1>:ud r120.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r121.0<1>:ud r121.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r122.0<1>:ud r122.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r123.0<1>:ud r123.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r124.0<1>:ud r124.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r125.0<1>:ud r125.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r126.0<1>:ud r126.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r127.0<1>:ud r127.0<1;1,0>:ud 0x10101010:ud
        sync.allwr ($5)
        sync.nop null {A@1}
        bfn.0xF8 (8|M0) r120.0<1>:ud r56.0<1;0>:ud r3.7<0;0>:ud r120.0<1>:ud
        bfn.0xF8 (8|M0) r121.0<1>:ud r57.0<1;0>:ud r3.7<0;0>:ud r121.0<1>:ud
        bfn.0xF8 (8|M0) r122.0<1>:ud r58.0<1;0>:ud r3.7<0;0>:ud r122.0<1>:ud
        bfn.0xF8 (8|M0) r123.0<1>:ud r59.0<1;0>:ud r3.7<0;0>:ud r123.0<1>:ud
        bfn.0xF8 (8|M0) r124.0<1>:ud r60.0<1;0>:ud r3.7<0;0>:ud r124.0<1>:ud
        bfn.0xF8 (8|M0) r125.0<1>:ud r61.0<1;0>:ud r3.7<0;0>:ud r125.0<1>:ud
        bfn.0xF8 (8|M0) r126.0<1>:ud r62.0<1;0>:ud r3.7<0;0>:ud r126.0<1>:ud
        bfn.0xF8 (8|M0) r127.0<1>:ud r63.0<1;0>:ud r3.7<0;0>:ud r127.0<1>:ud
        sync.nop null {A@1}
        mul (8|M0) r96.0<1>:ud r120.0<2;1,0>:uw 257:uw
        mul (8|M0) r97.0<1>:ud r120.1<2;1,0>:uw 257:uw
        mul (8|M0) r98.0<1>:ud r121.0<2;1,0>:uw 257:uw
        mul (8|M0) r99.0<1>:ud r121.1<2;1,0>:uw 257:uw
        mul (8|M0) r100.0<1>:ud r122.0<2;1,0>:uw 257:uw
        mul (8|M0) r101.0<1>:ud r122.1<2;1,0>:uw 257:uw
        mul (8|M0) r102.0<1>:ud r123.0<2;1,0>:uw 257:uw
        mul (8|M0) r103.0<1>:ud r123.1<2;1,0>:uw 257:uw
        mul (8|M0) r104.0<1>:ud r124.0<2;1,0>:uw 257:uw
        mul (8|M0) r105.0<1>:ud r124.1<2;1,0>:uw 257:uw
        mul (8|M0) r106.0<1>:ud r125.0<2;1,0>:uw 257:uw
        mul (8|M0) r107.0<1>:ud r125.1<2;1,0>:uw 257:uw
        mul (8|M0) r108.0<1>:ud r126.0<2;1,0>:uw 257:uw
        mul (8|M0) r109.0<1>:ud r126.1<2;1,0>:uw 257:uw
        mul (8|M0) r110.0<1>:ud r127.0<2;1,0>:uw 257:uw
        mul (8|M0) r111.0<1>:ud r127.1<2;1,0>:uw 257:uw
        sync.nop null {A@1}
        bfn.0xF8 (8|M0) r96.0<1>:ud r96.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r97.0<1>:ud r97.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r98.0<1>:ud r98.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r99.0<1>:ud r99.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r100.0<1>:ud r100.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r101.0<1>:ud r101.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r102.0<1>:ud r102.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r103.0<1>:ud r103.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r104.0<1>:ud r104.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r105.0<1>:ud r105.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r106.0<1>:ud r106.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r107.0<1>:ud r107.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r108.0<1>:ud r108.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r109.0<1>:ud r109.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r110.0<1>:ud r110.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r111.0<1>:ud r111.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        sync.nop null {A@1}
        add (8|M0) r96.0<1>:hf r96.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r96.8<1>:hf r96.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r97.0<1>:hf r97.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r97.8<1>:hf r97.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r98.0<1>:hf r98.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r98.8<1>:hf r98.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r99.0<1>:hf r99.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r99.8<1>:hf r99.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r100.0<1>:hf r100.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r100.8<1>:hf r100.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r101.0<1>:hf r101.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r101.8<1>:hf r101.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r102.0<1>:hf r102.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r102.8<1>:hf r102.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r103.0<1>:hf r103.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r103.8<1>:hf r103.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r104.0<1>:hf r104.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r104.8<1>:hf r104.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r105.0<1>:hf r105.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r105.8<1>:hf r105.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r106.0<1>:hf r106.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r106.8<1>:hf r106.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r107.0<1>:hf r107.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r107.8<1>:hf r107.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r108.0<1>:hf r108.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r108.8<1>:hf r108.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r109.0<1>:hf r109.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r109.8<1>:hf r109.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r110.0<1>:hf r110.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r110.8<1>:hf r110.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r111.0<1>:hf r111.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r111.8<1>:hf r111.8<1;1,0>:hf -1024.0:hf
        sync.nop null {A@1}
        dpas.8x8 (8|M0) r112:f null:f r96:hf r64.0:hf {$12}
        dpas.8x8 (8|M0) r112:f r112:f r104:hf r72.0:hf {$12}
        dpas.8x8 (8|M0) r112:f r112:f r96:hf r80.0:hf {$12}
        dpas.8x8 (8|M0) r112:f r112:f r104:hf r88.0:hf {$12}
        sync.nop null {$12.dst}
        mad (8|M0) r160.0<1>:f r160.0<1;0>:f r17.0<1;0>:f r112.0<1>:f
        mad (8|M0) r161.0<1>:f r161.0<1;0>:f r17.0<1;0>:f r113.0<1>:f
        mad (8|M0) r162.0<1>:f r162.0<1;0>:f r17.0<1;0>:f r114.0<1>:f
        mad (8|M0) r163.0<1>:f r163.0<1;0>:f r17.0<1;0>:f r115.0<1>:f
        mad (8|M0) r164.0<1>:f r164.0<1;0>:f r17.0<1;0>:f r116.0<1>:f
        mad (8|M0) r165.0<1>:f r165.0<1;0>:f r17.0<1;0>:f r117.0<1>:f
        mad (8|M0) r166.0<1>:f r166.0<1;0>:f r17.0<1;0>:f r118.0<1>:f
        mad (8|M0) r167.0<1>:f r167.0<1;0>:f r17.0<1;0>:f r119.0<1>:f
        sync.nop null {A@1}
        mad (8|M0) r160.0<1>:f r160.0<1;0>:f r18.0<1;0>:f r168.0<1>:f
        mad (8|M0) r161.0<1>:f r161.0<1;0>:f r18.0<1;0>:f r169.0<1>:f
        mad (8|M0) r162.0<1>:f r162.0<1;0>:f r18.0<1;0>:f r170.0<1>:f
        mad (8|M0) r163.0<1>:f r163.0<1;0>:f r18.0<1;0>:f r171.0<1>:f
        mad (8|M0) r164.0<1>:f r164.0<1;0>:f r18.0<1;0>:f r172.0<1>:f
        mad (8|M0) r165.0<1>:f r165.0<1;0>:f r18.0<1;0>:f r173.0<1>:f
        mad (8|M0) r166.0<1>:f r166.0<1;0>:f r18.0<1;0>:f r174.0<1>:f
        mad (8|M0) r167.0<1>:f r167.0<1;0>:f r18.0<1;0>:f r175.0<1>:f
        sync.nop null {A@1}
// Channels 224..255
        sync.allwr ($6,$7,$8,$9)
        dpas.8x8 (8|M0) r112:f null:f r8:hf r128.0:hf {Atomic}
        dpas.8x8 (8|M0) r120:f null:f r8:hf r144.0:hf {$11}
        sync.nop null {$11.dst}
        dpas.8x8 (8|M0) r112:f r112:f r8:hf r136.0:hf {Atomic}
        dpas.8x8 (8|M0) r120:f r120:f r8:hf r152.0:hf {$10}
        shr (8|M0) r17.0<1>:ud r21.0<1;1,0>:ud 26:ud
        shr (8|M0) r18.0<1>:ud r22.0<1;1,0>:ud 26:ud
        sync.nop null {A@1}
        and (8|M0) r17.0<1>:ud r17.0<1;1,0>:ud 48:ud
        and (8|M0) r18.0<1>:ud r18.0<1;1,0>:ud 48:ud
        shr (8|M0) r16.0<1>:ud r23.0<1;1,0>:ud 24:ud
        shr (8|M0) r19.0<1>:ud r23.0<1;1,0>:ud 28:ud
        sync.nop null {A@1}
        and (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud 15:ud
        and (8|M0) r19.0<1>:ud r19.0<1;1,0>:ud 15:ud
        sync.nop null {A@1}
        or (8|M0) r17.0<1>:ud r17.0<1;1,0>:ud r16.0<1;1,0>:ud
        or (8|M0) r18.0<1>:ud r18.0<1;1,0>:ud r19.0<1;1,0>:ud
        sync.nop null {A@1}
        mov (8|M0) r17.0<1>:f r17.0<1;1,0>:ud
        mov (8|M0) r18.0<1>:f r18.0<1;1,0>:ud
        mov (8|M0) r16.0<1>:f r20.0<2;1,0>:hf
        shr (8|M0) r19.0<1>:ud r20.0<1;1,0>:ud 16:uw
        mov (8|M0) r19.0<1>:f -r19.0<2;1,0>:hf {A@1}
        sync.nop null {A@1}
        mul (8|M0) r17.0<1>:f r17.0<1;1,0>:f r16.0<1;1,0>:f
        mul (8|M0) r18.0<1>:f r18.0<1;1,0>:f r19.0<1;1,0>:f
        sync.allwr ($10,$11)
        add (8|M0) r168.0<1>:f r112.0<1;1,0>:f r120.0<1;1,0>:f
        add (8|M0) r169.0<1>:f r113.0<1;1,0>:f r121.0<1;1,0>:f
        add (8|M0) r170.0<1>:f r114.0<1;1,0>:f r122.0<1;1,0>:f
        add (8|M0) r171.0<1>:f r115.0<1;1,0>:f r123.0<1;1,0>:f
        add (8|M0) r172.0<1>:f r116.0<1;1,0>:f r124.0<1;1,0>:f
        add (8|M0) r173.0<1>:f r117.0<1;1,0>:f r125.0<1;1,0>:f
        add (8|M0) r174.0<1>:f r118.0<1;1,0>:f r126.0<1;1,0>:f
        add (8|M0) r175.0<1>:f r119.0<1;1,0>:f r127.0<1;1,0>:f
        sync.nop null {A@1}
        ror (8|M0) r120.0<1>:ud r24.0<1;1,0>:ud 3:ud
        ror (8|M0) r121.0<1>:ud r25.0<1;1,0>:ud 3:ud
        ror (8|M0) r122.0<1>:ud r26.0<1;1,0>:ud 3:ud
        ror (8|M0) r123.0<1>:ud r27.0<1;1,0>:ud 3:ud
        ror (8|M0) r124.0<1>:ud r28.0<1;1,0>:ud 3:ud
        ror (8|M0) r125.0<1>:ud r29.0<1;1,0>:ud 3:ud
        ror (8|M0) r126.0<1>:ud r30.0<1;1,0>:ud 3:ud
        ror (8|M0) r127.0<1>:ud r31.0<1;1,0>:ud 3:ud
        sync.nop null {A@1}
        and (8|M0) r120.0<1>:ud r120.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r121.0<1>:ud r121.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r122.0<1>:ud r122.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r123.0<1>:ud r123.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r124.0<1>:ud r124.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r125.0<1>:ud r125.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r126.0<1>:ud r126.0<1;1,0>:ud 0x10101010:ud
        and (8|M0) r127.0<1>:ud r127.0<1;1,0>:ud 0x10101010:ud
        shr (8|M0) r112.0<1>:ud r56.0<1;1,0>:ud 4:ud
        shr (8|M0) r113.0<1>:ud r57.0<1;1,0>:ud 4:ud
        shr (8|M0) r114.0<1>:ud r58.0<1;1,0>:ud 4:ud
        shr (8|M0) r115.0<1>:ud r59.0<1;1,0>:ud 4:ud
        shr (8|M0) r116.0<1>:ud r60.0<1;1,0>:ud 4:ud
        shr (8|M0) r117.0<1>:ud r61.0<1;1,0>:ud 4:ud
        shr (8|M0) r118.0<1>:ud r62.0<1;1,0>:ud 4:ud
        shr (8|M0) r119.0<1>:ud r63.0<1;1,0>:ud 4:ud
        sync.nop null {A@1}
        bfn.0xF8 (8|M0) r120.0<1>:ud r112.0<1;0>:ud r3.7<0;0>:ud r120.0<1>:ud
        bfn.0xF8 (8|M0) r121.0<1>:ud r113.0<1;0>:ud r3.7<0;0>:ud r121.0<1>:ud
        bfn.0xF8 (8|M0) r122.0<1>:ud r114.0<1;0>:ud r3.7<0;0>:ud r122.0<1>:ud
        bfn.0xF8 (8|M0) r123.0<1>:ud r115.0<1;0>:ud r3.7<0;0>:ud r123.0<1>:ud
        bfn.0xF8 (8|M0) r124.0<1>:ud r116.0<1;0>:ud r3.7<0;0>:ud r124.0<1>:ud
        bfn.0xF8 (8|M0) r125.0<1>:ud r117.0<1;0>:ud r3.7<0;0>:ud r125.0<1>:ud
        bfn.0xF8 (8|M0) r126.0<1>:ud r118.0<1;0>:ud r3.7<0;0>:ud r126.0<1>:ud
        bfn.0xF8 (8|M0) r127.0<1>:ud r119.0<1;0>:ud r3.7<0;0>:ud r127.0<1>:ud
        sync.nop null {A@1}
// The header, fifth bits and last panel are dead once the final
// group has its merged five-bit values. Never read past block eight.
(W&~f0.1) jmpi LfinalGroup
        add (8|M0) r7.0<1>:ud r6.0<1;1,0>:ud 128:ud
        add (8|M0) r176.0<1>:ud r6.0<1;1,0>:ud 1152:ud
        sync.nop null {A@1}
        mov (8|M0) r20.0<1>:uw 0x76543210:v {A@1}
        sync.nop null {A@1}
        shl (8|M0) r20.0<1>:ud r20.0<1;1,0>:uw 4:w
        sync.nop null {A@1}
        add (8|M0) r20.0<1>:ud r6.0<1;1,0>:ud -r20.0<1;1,0>:ud
        sync.nop null {A@1}
        send.ugm (8|M0) r20 r20 null:0 a0.2 0x224A3500 {ExBSO,$0}
        send.ugm (8|M0) r24 r7 null:0 a0.2 0x228A4500 {ExBSO,$1}
        send.ugm (8|M0) r56 r176 null:0 a0.2 0x228A4500 {ExBSO,$5}
        sync.allrd ($0,$1,$5)
LfinalGroup:
        mul (8|M0) r96.0<1>:ud r120.0<2;1,0>:uw 257:uw
        mul (8|M0) r97.0<1>:ud r120.1<2;1,0>:uw 257:uw
        mul (8|M0) r98.0<1>:ud r121.0<2;1,0>:uw 257:uw
        mul (8|M0) r99.0<1>:ud r121.1<2;1,0>:uw 257:uw
        mul (8|M0) r100.0<1>:ud r122.0<2;1,0>:uw 257:uw
        mul (8|M0) r101.0<1>:ud r122.1<2;1,0>:uw 257:uw
        mul (8|M0) r102.0<1>:ud r123.0<2;1,0>:uw 257:uw
        mul (8|M0) r103.0<1>:ud r123.1<2;1,0>:uw 257:uw
        mul (8|M0) r104.0<1>:ud r124.0<2;1,0>:uw 257:uw
        mul (8|M0) r105.0<1>:ud r124.1<2;1,0>:uw 257:uw
        mul (8|M0) r106.0<1>:ud r125.0<2;1,0>:uw 257:uw
        mul (8|M0) r107.0<1>:ud r125.1<2;1,0>:uw 257:uw
        mul (8|M0) r108.0<1>:ud r126.0<2;1,0>:uw 257:uw
        mul (8|M0) r109.0<1>:ud r126.1<2;1,0>:uw 257:uw
        mul (8|M0) r110.0<1>:ud r127.0<2;1,0>:uw 257:uw
        mul (8|M0) r111.0<1>:ud r127.1<2;1,0>:uw 257:uw
        sync.nop null {A@1}
        bfn.0xF8 (8|M0) r96.0<1>:ud r96.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r97.0<1>:ud r97.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r98.0<1>:ud r98.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r99.0<1>:ud r99.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r100.0<1>:ud r100.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r101.0<1>:ud r101.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r102.0<1>:ud r102.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r103.0<1>:ud r103.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r104.0<1>:ud r104.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r105.0<1>:ud r105.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r106.0<1>:ud r106.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r107.0<1>:ud r107.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r108.0<1>:ud r108.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r109.0<1>:ud r109.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r110.0<1>:ud r110.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        bfn.0xF8 (8|M0) r111.0<1>:ud r111.0<1;0>:ud r3.0<0;0>:ud r3.1<0>:ud
        sync.nop null {A@1}
        add (8|M0) r96.0<1>:hf r96.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r96.8<1>:hf r96.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r97.0<1>:hf r97.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r97.8<1>:hf r97.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r98.0<1>:hf r98.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r98.8<1>:hf r98.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r99.0<1>:hf r99.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r99.8<1>:hf r99.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r100.0<1>:hf r100.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r100.8<1>:hf r100.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r101.0<1>:hf r101.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r101.8<1>:hf r101.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r102.0<1>:hf r102.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r102.8<1>:hf r102.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r103.0<1>:hf r103.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r103.8<1>:hf r103.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r104.0<1>:hf r104.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r104.8<1>:hf r104.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r105.0<1>:hf r105.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r105.8<1>:hf r105.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r106.0<1>:hf r106.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r106.8<1>:hf r106.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r107.0<1>:hf r107.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r107.8<1>:hf r107.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r108.0<1>:hf r108.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r108.8<1>:hf r108.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r109.0<1>:hf r109.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r109.8<1>:hf r109.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r110.0<1>:hf r110.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r110.8<1>:hf r110.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r111.0<1>:hf r111.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r111.8<1>:hf r111.8<1;1,0>:hf -1024.0:hf
        sync.nop null {A@1}
        dpas.8x8 (8|M0) r112:f null:f r96:hf r128.0:hf {$12}
        dpas.8x8 (8|M0) r112:f r112:f r104:hf r136.0:hf {$12}
        dpas.8x8 (8|M0) r112:f r112:f r96:hf r144.0:hf {$12}
        dpas.8x8 (8|M0) r112:f r112:f r104:hf r152.0:hf {$12}
        sync.nop null {$12.dst}
        mad (8|M0) r160.0<1>:f r160.0<1;0>:f r17.0<1;0>:f r112.0<1>:f
        mad (8|M0) r161.0<1>:f r161.0<1;0>:f r17.0<1;0>:f r113.0<1>:f
        mad (8|M0) r162.0<1>:f r162.0<1;0>:f r17.0<1;0>:f r114.0<1>:f
        mad (8|M0) r163.0<1>:f r163.0<1;0>:f r17.0<1;0>:f r115.0<1>:f
        mad (8|M0) r164.0<1>:f r164.0<1;0>:f r17.0<1;0>:f r116.0<1>:f
        mad (8|M0) r165.0<1>:f r165.0<1;0>:f r17.0<1;0>:f r117.0<1>:f
        mad (8|M0) r166.0<1>:f r166.0<1;0>:f r17.0<1;0>:f r118.0<1>:f
        mad (8|M0) r167.0<1>:f r167.0<1;0>:f r17.0<1;0>:f r119.0<1>:f
        sync.nop null {A@1}
        mad (8|M0) r160.0<1>:f r160.0<1;0>:f r18.0<1;0>:f r168.0<1>:f
        mad (8|M0) r161.0<1>:f r161.0<1;0>:f r18.0<1;0>:f r169.0<1>:f
        mad (8|M0) r162.0<1>:f r162.0<1;0>:f r18.0<1;0>:f r170.0<1>:f
        mad (8|M0) r163.0<1>:f r163.0<1;0>:f r18.0<1;0>:f r171.0<1>:f
        mad (8|M0) r164.0<1>:f r164.0<1;0>:f r18.0<1;0>:f r172.0<1>:f
        mad (8|M0) r165.0<1>:f r165.0<1;0>:f r18.0<1;0>:f r173.0<1>:f
        mad (8|M0) r166.0<1>:f r166.0<1;0>:f r18.0<1;0>:f r174.0<1>:f
        mad (8|M0) r167.0<1>:f r167.0<1;0>:f r18.0<1;0>:f r175.0<1>:f
        sync.nop null {A@1}
(W&f0.1)jmpi Lloop
// Advance one full output row per live token. Never write the padding.
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r2.5<0;1,0>:ud 0:ud
(W)     shl (1|M0) r3.7<1>:ud r2.4<0;1,0>:ud 2:w
(W&f0.0) jmpi Lend
(W)     mov (1|M0) r40.0<1>:ud r3.6<0;1,0>:ud {A@1}
(W)     send.ugm (1|M0) null r40 r160:1 a0.3 0x2200C504 {ExBSO,A@1,$0}
(W)     add (1|M0) r3.6<1>:ud r3.6<0;1,0>:ud r3.7<0;1,0>:ud {A@1}
(W)     cmp (8|M0) (le)f0.0 null<1>:ud r2.5<0;1,0>:ud 1:ud
(W&f0.0) jmpi Lend
(W)     mov (1|M0) r41.0<1>:ud r3.6<0;1,0>:ud {A@1}
(W)     send.ugm (1|M0) null r41 r161:1 a0.3 0x2200C504 {ExBSO,A@1,$1}
(W)     add (1|M0) r3.6<1>:ud r3.6<0;1,0>:ud r3.7<0;1,0>:ud {A@1}
(W)     cmp (8|M0) (le)f0.0 null<1>:ud r2.5<0;1,0>:ud 2:ud
(W&f0.0) jmpi Lend
(W)     mov (1|M0) r42.0<1>:ud r3.6<0;1,0>:ud {A@1}
(W)     send.ugm (1|M0) null r42 r162:1 a0.3 0x2200C504 {ExBSO,A@1,$2}
(W)     add (1|M0) r3.6<1>:ud r3.6<0;1,0>:ud r3.7<0;1,0>:ud {A@1}
(W)     cmp (8|M0) (le)f0.0 null<1>:ud r2.5<0;1,0>:ud 3:ud
(W&f0.0) jmpi Lend
(W)     mov (1|M0) r43.0<1>:ud r3.6<0;1,0>:ud {A@1}
(W)     send.ugm (1|M0) null r43 r163:1 a0.3 0x2200C504 {ExBSO,A@1,$3}
(W)     add (1|M0) r3.6<1>:ud r3.6<0;1,0>:ud r3.7<0;1,0>:ud {A@1}
(W)     cmp (8|M0) (le)f0.0 null<1>:ud r2.5<0;1,0>:ud 4:ud
(W&f0.0) jmpi Lend
(W)     mov (1|M0) r44.0<1>:ud r3.6<0;1,0>:ud {A@1}
(W)     send.ugm (1|M0) null r44 r164:1 a0.3 0x2200C504 {ExBSO,A@1,$4}
(W)     add (1|M0) r3.6<1>:ud r3.6<0;1,0>:ud r3.7<0;1,0>:ud {A@1}
(W)     cmp (8|M0) (le)f0.0 null<1>:ud r2.5<0;1,0>:ud 5:ud
(W&f0.0) jmpi Lend
(W)     mov (1|M0) r45.0<1>:ud r3.6<0;1,0>:ud {A@1}
(W)     send.ugm (1|M0) null r45 r165:1 a0.3 0x2200C504 {ExBSO,A@1,$5}
(W)     add (1|M0) r3.6<1>:ud r3.6<0;1,0>:ud r3.7<0;1,0>:ud {A@1}
(W)     cmp (8|M0) (le)f0.0 null<1>:ud r2.5<0;1,0>:ud 6:ud
(W&f0.0) jmpi Lend
(W)     mov (1|M0) r46.0<1>:ud r3.6<0;1,0>:ud {A@1}
(W)     send.ugm (1|M0) null r46 r166:1 a0.3 0x2200C504 {ExBSO,A@1,$6}
(W)     add (1|M0) r3.6<1>:ud r3.6<0;1,0>:ud r3.7<0;1,0>:ud {A@1}
(W)     cmp (8|M0) (le)f0.0 null<1>:ud r2.5<0;1,0>:ud 7:ud
(W&f0.0) jmpi Lend
(W)     mov (1|M0) r47.0<1>:ud r3.6<0;1,0>:ud {A@1}
(W)     send.ugm (1|M0) null r47 r167:1 a0.3 0x2200C504 {ExBSO,A@1,$7}
Lend:
(W)      mov (8|M0) r127.0<1>:f r1.0<1;1,0>:f
(W)      send.gtwy (1|M0) null r127 null:0 0x0 0x02000010 {EOT,A@1}
