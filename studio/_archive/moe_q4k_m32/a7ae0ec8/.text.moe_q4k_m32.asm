// Each SIMD8 lane searches four tokens spaced eight apart for the group expert.
L0:
(W)     mov (8|M0) r31.0<1>:ud 0x0:ud
(W)     and (1|M0) r31.2<1>:ud r0.0<0;1,0>:ud 0xFFFFFFC0:ud
(W)     add (1|M0) r31.2<1>:ud r31.2<0;1,0>:ud 0x0:ud {A@1}
(W)     send.dc0 (8|M0) r2 r31 null:0 0x0 0x021842FD {A@1,$0}
(W)     mov (8|M0) r240.0<1>:ud r0.0<1;1,0>:ud
(W)     or (1|M0) cr0.0<1>:ud cr0.0<0;1,0>:ud 0x4C0:uw {A@1}
(W)     mov (8|M0) r1.0<1>:uw 0x76543210:v
(W)     shl (8|M0) r4.0<1>:ud r1.0<1;1,0>:uw 6:w {A@1}
(W)     add (8|M0) r5.0<1>:ud r4.0<1;1,0>:ud 512:uw {A@1}
(W)     mov (1|M0) a0.3<1>:ud r2.2<0;1,0>:ud {$0.dst}
(W)     send.ugm (8|M0) r16 r4 null:0 a0.3 0x22804500 {ExBSO,A@1,$0}
(W)     send.ugm (8|M0) r24 r5 null:0 a0.3 0x22804500 {ExBSO,$1}
(W)     add (8|M0) r8.0<1>:ud r4.0<1;1,0>:ud 1024:uw
(W)     add (8|M0) r9.0<1>:ud r4.0<1;1,0>:ud 1536:uw
(W)     send.ugm (8|M0) r32 r8 null:0 a0.3 0x22804500 {ExBSO,A@1,$2}
(W)     send.ugm (8|M0) r40 r9 null:0 a0.3 0x22804500 {ExBSO,A@1,$3}
(W)     mov (8|M0) r14.0<1>:d -1:w
(W)     mov (8|M0) r15.0<1>:d -1:w
(W)     shr (1|M0) r10.0<1>:ud r0.6<0;1,0>:ud 3:w
(W)     and (1|M0) r10.1<1>:ud r0.6<0;1,0>:ud 7:uw
(W)     shl (1|M0) r10.2<1>:ud r10.0<0;1,0>:ud 2:w {A@1}
(W)     shl (1|M0) r10.3<1>:ud r10.1<0;1,0>:ud 5:w {A@1}
(W)     and (1|M0) r10.4<1>:ud r10.2<0;1,0>:ud 96:uw {A@1}
(W)     mul (1|M0) r10.4<1>:ud r10.4<0;1,0>:ud 7:uw {A@1}
(W)     add3 (1|M0) r10.5<1>:ud r10.2<0;0>:ud r10.3<0;0>:ud 512:uw {A@1}
(W)     add (1|M0) a0.0<1>:uw r10.10<0;1,0>:uw r10.8<0;1,0>:uw {A@1}
(W)     mov (8|M0) r12.0<1>:d -1:w
(W)     mov (8|M0) r13.0<1>:d -1:w
(W)     shl (8|M0) r6.0<1>:ud r1.0<1;1,0>:uw 3:w
(W)     add (8|M0) r7.0<1>:ud r6.0<1;1,0>:ud 64:uw {A@1}
        sync.allwr null
(W)     mov (1|M0) r3.0<1>:ud r[a0.0]<0;1,0>:ud {A@1}
(W)     cmp (8|M0) (eq)f0.0 null<1>:ud r16.0<1;1,0>:ud r3.0<0;1,0>:ud {A@1}
(f0.0)  mov (8|M0) r12.0<1>:ud 0:uw {A@1}
(W)     cmp (8|M0) (eq)f0.1 null<1>:ud r24.0<1;1,0>:ud r3.0<0;1,0>:ud {A@1}
(f0.1)  mov (8|M0) r13.0<1>:ud 0:uw {A@1}
(W)     cmp (8|M0) (eq)f0.0 null<1>:ud r17.0<1;1,0>:ud r3.0<0;1,0>:ud {A@1}
(f0.0)  mov (8|M0) r12.0<1>:ud 1:uw {A@1}
(W)     cmp (8|M0) (eq)f0.1 null<1>:ud r25.0<1;1,0>:ud r3.0<0;1,0>:ud {A@1}
(f0.1)  mov (8|M0) r13.0<1>:ud 1:uw {A@1}
(W)     cmp (8|M0) (eq)f0.0 null<1>:ud r18.0<1;1,0>:ud r3.0<0;1,0>:ud {A@1}
(f0.0)  mov (8|M0) r12.0<1>:ud 2:uw {A@1}
(W)     cmp (8|M0) (eq)f0.1 null<1>:ud r26.0<1;1,0>:ud r3.0<0;1,0>:ud {A@1}
(f0.1)  mov (8|M0) r13.0<1>:ud 2:uw {A@1}
(W)     cmp (8|M0) (eq)f0.0 null<1>:ud r19.0<1;1,0>:ud r3.0<0;1,0>:ud {A@1}
(f0.0)  mov (8|M0) r12.0<1>:ud 3:uw {A@1}
(W)     cmp (8|M0) (eq)f0.1 null<1>:ud r27.0<1;1,0>:ud r3.0<0;1,0>:ud {A@1}
(f0.1)  mov (8|M0) r13.0<1>:ud 3:uw {A@1}
(W)     cmp (8|M0) (eq)f0.0 null<1>:ud r20.0<1;1,0>:ud r3.0<0;1,0>:ud {A@1}
(f0.0)  mov (8|M0) r12.0<1>:ud 4:uw {A@1}
(W)     cmp (8|M0) (eq)f0.1 null<1>:ud r28.0<1;1,0>:ud r3.0<0;1,0>:ud {A@1}
(f0.1)  mov (8|M0) r13.0<1>:ud 4:uw {A@1}
(W)     cmp (8|M0) (eq)f0.0 null<1>:ud r21.0<1;1,0>:ud r3.0<0;1,0>:ud {A@1}
(f0.0)  mov (8|M0) r12.0<1>:ud 5:uw {A@1}
(W)     cmp (8|M0) (eq)f0.1 null<1>:ud r29.0<1;1,0>:ud r3.0<0;1,0>:ud {A@1}
(f0.1)  mov (8|M0) r13.0<1>:ud 5:uw {A@1}
(W)     cmp (8|M0) (eq)f0.0 null<1>:ud r22.0<1;1,0>:ud r3.0<0;1,0>:ud {A@1}
(f0.0)  mov (8|M0) r12.0<1>:ud 6:uw {A@1}
(W)     cmp (8|M0) (eq)f0.1 null<1>:ud r30.0<1;1,0>:ud r3.0<0;1,0>:ud {A@1}
(f0.1)  mov (8|M0) r13.0<1>:ud 6:uw {A@1}
(W)     cmp (8|M0) (eq)f0.0 null<1>:ud r23.0<1;1,0>:ud r3.0<0;1,0>:ud {A@1}
(f0.0)  mov (8|M0) r12.0<1>:ud 7:uw {A@1}
(W)     cmp (8|M0) (eq)f0.1 null<1>:ud r31.0<1;1,0>:ud r3.0<0;1,0>:ud {A@1}
(f0.1)  mov (8|M0) r13.0<1>:ud 7:uw {A@1}
(W)     cmp (8|M0) (eq)f0.0 null<1>:ud r32.0<1;1,0>:ud r3.0<0;1,0>:ud {A@1}
(f0.0)  mov (8|M0) r14.0<1>:ud 0:uw {A@1}
(W)     cmp (8|M0) (eq)f0.1 null<1>:ud r40.0<1;1,0>:ud r3.0<0;1,0>:ud {A@1}
(f0.1)  mov (8|M0) r15.0<1>:ud 0:uw {A@1}
(W)     cmp (8|M0) (eq)f0.0 null<1>:ud r33.0<1;1,0>:ud r3.0<0;1,0>:ud {A@1}
(f0.0)  mov (8|M0) r14.0<1>:ud 1:uw {A@1}
(W)     cmp (8|M0) (eq)f0.1 null<1>:ud r41.0<1;1,0>:ud r3.0<0;1,0>:ud {A@1}
(f0.1)  mov (8|M0) r15.0<1>:ud 1:uw {A@1}
(W)     cmp (8|M0) (eq)f0.0 null<1>:ud r34.0<1;1,0>:ud r3.0<0;1,0>:ud {A@1}
(f0.0)  mov (8|M0) r14.0<1>:ud 2:uw {A@1}
(W)     cmp (8|M0) (eq)f0.1 null<1>:ud r42.0<1;1,0>:ud r3.0<0;1,0>:ud {A@1}
(f0.1)  mov (8|M0) r15.0<1>:ud 2:uw {A@1}
(W)     cmp (8|M0) (eq)f0.0 null<1>:ud r35.0<1;1,0>:ud r3.0<0;1,0>:ud {A@1}
(f0.0)  mov (8|M0) r14.0<1>:ud 3:uw {A@1}
(W)     cmp (8|M0) (eq)f0.1 null<1>:ud r43.0<1;1,0>:ud r3.0<0;1,0>:ud {A@1}
(f0.1)  mov (8|M0) r15.0<1>:ud 3:uw {A@1}
(W)     cmp (8|M0) (eq)f0.0 null<1>:ud r36.0<1;1,0>:ud r3.0<0;1,0>:ud {A@1}
(f0.0)  mov (8|M0) r14.0<1>:ud 4:uw {A@1}
(W)     cmp (8|M0) (eq)f0.1 null<1>:ud r44.0<1;1,0>:ud r3.0<0;1,0>:ud {A@1}
(f0.1)  mov (8|M0) r15.0<1>:ud 4:uw {A@1}
(W)     cmp (8|M0) (eq)f0.0 null<1>:ud r37.0<1;1,0>:ud r3.0<0;1,0>:ud {A@1}
(f0.0)  mov (8|M0) r14.0<1>:ud 5:uw {A@1}
(W)     cmp (8|M0) (eq)f0.1 null<1>:ud r45.0<1;1,0>:ud r3.0<0;1,0>:ud {A@1}
(f0.1)  mov (8|M0) r15.0<1>:ud 5:uw {A@1}
(W)     cmp (8|M0) (eq)f0.0 null<1>:ud r38.0<1;1,0>:ud r3.0<0;1,0>:ud {A@1}
(f0.0)  mov (8|M0) r14.0<1>:ud 6:uw {A@1}
(W)     cmp (8|M0) (eq)f0.1 null<1>:ud r46.0<1;1,0>:ud r3.0<0;1,0>:ud {A@1}
(f0.1)  mov (8|M0) r15.0<1>:ud 6:uw {A@1}
(W)     cmp (8|M0) (eq)f0.0 null<1>:ud r39.0<1;1,0>:ud r3.0<0;1,0>:ud {A@1}
(f0.0)  mov (8|M0) r14.0<1>:ud 7:uw {A@1}
(W)     cmp (8|M0) (eq)f0.1 null<1>:ud r47.0<1;1,0>:ud r3.0<0;1,0>:ud {A@1}
(f0.1)  mov (8|M0) r15.0<1>:ud 7:uw {A@1}
(W)     cmp (8|M0) (ne)f0.0 null<1>:d r12.0<1;1,0>:d -1:w {A@1}
(W)     and (1|M0) r10.1<1>:ud f0.0<0;1,0>:uw 255:uw {A@1}
(W)     cmp (8|M0) (ne)f0.1 null<1>:d r13.0<1;1,0>:d -1:w {A@1}
(W)     and (1|M0) r10.2<1>:ud f0.1<0;1,0>:uw 255:uw {A@1}
(W)     shl (1|M0) r10.2<1>:ud r10.2<0;1,0>:ud 8:w {A@1}
(W)     or (1|M0) r10.1<1>:ud r10.1<0;1,0>:ud r10.2<0;1,0>:ud {A@1}
(W)     cmp (8|M0) (ne)f0.1 null<1>:d r14.0<1;1,0>:d -1:w {A@1}
(W)     and (1|M0) r10.2<1>:ud f0.1<0;1,0>:uw 255:uw {A@1}
(W)     shl (1|M0) r10.2<1>:ud r10.2<0;1,0>:ud 16:w {A@1}
(W)     or (1|M0) r10.1<1>:ud r10.1<0;1,0>:ud r10.2<0;1,0>:ud {A@1}
(W)     cmp (8|M0) (ne)f0.1 null<1>:d r15.0<1;1,0>:d -1:w {A@1}
(W)     and (1|M0) r10.2<1>:ud f0.1<0;1,0>:uw 255:uw {A@1}
(W)     shl (1|M0) r10.2<1>:ud r10.2<0;1,0>:ud 24:w {A@1}
(W)     or (1|M0) r10.1<1>:ud r10.1<0;1,0>:ud r10.2<0;1,0>:ud {A@1}
// Up to 16 matches share one weight stream across the entire tile. For a hotter expert,
// elect an owner independently in each half to bound the number of live accumulators.
(W)     cbit (1|M0) r3.1<1>:ud r10.1<0;1,0>:ud {A@1}
(W)     cmp (1|M0) (le)f0.0 null<1>:ud r3.1<0;1,0>:ud 16:uw {A@1}
(W&f0.0) jmpi Lowner
(W)     and (1|M0) r10.3<1>:ud r10.0<0;1,0>:ud 16:uw
(W)     mov (1|M0) r10.4<1>:ud 0xFFFF:ud
(W)     shl (1|M0) r10.4<1>:ud r10.4<0;1,0>:ud r10.3<0;1,0>:ud {A@1}
(W)     and (1|M0) r10.1<1>:ud r10.1<0;1,0>:ud r10.4<0;1,0>:ud {A@1}
Lowner:
(W)     fbl (1|M0) r10.2<1>:ud r10.1<0;1,0>:ud {A@1}
(W)     cmp (1|M0) (ne)f0.0 null<1>:ud r10.2<0;1,0>:ud r10.0<0;1,0>:ud {A@1}
(W&f0.0) jmpi Ldone
(W)     cbit (1|M0) r3.1<1>:ud r10.1<0;1,0>:ud
(W)     add (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud r6.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r13.0<1>:ud r13.0<1;1,0>:ud r7.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r8.0<1>:ud r6.0<1;1,0>:ud 128:uw
(W)     add (8|M0) r9.0<1>:ud r6.0<1;1,0>:ud 192:uw
(W)     add (8|M0) r14.0<1>:ud r14.0<1;1,0>:ud r8.0<1;1,0>:ud {A@1}
(W)     add (8|M0) r15.0<1>:ud r15.0<1;1,0>:ud r9.0<1;1,0>:ud {A@1}
(W)     mov (8|M0) r4.0<1>:ud 0:uw
(W)     mov (8|M0) r5.0<1>:ud 0:uw
(W)     mov (1|M0) a0.1<1>:uw 128:uw
// r4..5 hold flattened slots in increasing token order. Clear one set bit per match.
Lcompact:
(W)     shl (1|M0) r10.3<1>:ud r10.2<0;1,0>:ud 2:w {A@1}
(W)     add (1|M0) a0.0<1>:uw r10.6<0;1,0>:uw 384:uw {A@1}
(W)     add (1|M0) r10.4<1>:ud r10.1<0;1,0>:ud -1:w
(W)     mov (1|M0) r11.0<1>:ud r[a0.0]<0;1,0>:ud {A@1}
(W)     and (1|M0) (ne)f0.0 r10.1<1>:ud r10.1<0;1,0>:ud r10.4<0;1,0>:ud {A@1}
(W)     mov (1|M0) r[a0.1]<1>:ud r11.0<0;1,0>:ud {A@1}
(W)     fbl (1|M0) r10.2<1>:ud r10.1<0;1,0>:ud {A@1}
(W)     add (1|M0) a0.1<1>:uw a0.1<0;1,0>:uw 4:uw {A@1}
(W&f0.0) jmpi Lcompact
(W)     mov (4|M0) a0.0<1>:ud r2.0<1;1,0>:ud {A@1}
(W)     shl (1|M0) r3.2<1>:ud r0.1<0;1,0>:ud 4:w
(W)     add (1|M0) r3.2<1>:ud r0.8<0;1,0>:ub r3.2<0;1,0>:ud {A@1}
(W)     shl (1|M0) r3.3<1>:ud r3.2<0;1,0>:ud 5:w {A@1}
(W)     shl (8|M0) r6.0<1>:ud r4.0<1;1,0>:ud 11:w {A@1}
(W)     shl (8|M0) r8.0<1>:ud r4.0<1;1,0>:ud 13:w {A@1}
(W)     add (8|M0) r8.0<1>:ud r8.0<1;1,0>:ud r3.3<0;1,0>:ud {A@1}
(W)     shl (8|M0) r7.0<1>:ud r5.0<1;1,0>:ud 11:w {A@1}
(W)     shl (8|M0) r9.0<1>:ud r5.0<1;1,0>:ud 13:w {A@1}
(W)     add (8|M0) r9.0<1>:ud r9.0<1;1,0>:ud r3.3<0;1,0>:ud {A@1}
        sync.nop null {A@1}
(W)     mov (1|M0) r16.0<1>:ud r6.0<0;1,0>:ud
(W)     mov (1|M0) r17.0<1>:ud r6.1<0;1,0>:ud
(W)     mov (1|M0) r18.0<1>:ud r6.2<0;1,0>:ud
(W)     mov (1|M0) r19.0<1>:ud r6.3<0;1,0>:ud
(W)     mov (1|M0) r20.0<1>:ud r6.4<0;1,0>:ud
(W)     mov (1|M0) r21.0<1>:ud r6.5<0;1,0>:ud
(W)     mov (1|M0) r22.0<1>:ud r6.6<0;1,0>:ud
(W)     mov (1|M0) r23.0<1>:ud r6.7<0;1,0>:ud
(W)     mov (1|M0) r24.0<1>:ud r7.0<0;1,0>:ud
(W)     mov (1|M0) r25.0<1>:ud r7.1<0;1,0>:ud
(W)     mov (1|M0) r26.0<1>:ud r7.2<0;1,0>:ud
(W)     mov (1|M0) r27.0<1>:ud r7.3<0;1,0>:ud
(W)     mov (1|M0) r28.0<1>:ud r7.4<0;1,0>:ud
(W)     mov (1|M0) r29.0<1>:ud r7.5<0;1,0>:ud
(W)     mov (1|M0) r30.0<1>:ud r7.6<0;1,0>:ud
(W)     mov (1|M0) r31.0<1>:ud r7.7<0;1,0>:ud
// 2048 output rows, 512 channels. A group of eight rows occupies two 1152-byte Q4_K blocks.
(W)     shl (1|M0) r10.0<1>:ud r3.0<0;1,0>:ud 8:w
(W)     add (1|M0) r10.0<1>:ud r10.0<0;1,0>:ud r3.2<0;1,0>:ud {A@1}
(W)     mul (1|M0) r10.0<1>:ud r10.0<0;1,0>:ud 2304:uw {A@1}
(W)     mov (1|M0) r3.4<1>:ud 2:uw
        mov (8|M0) r32.0<1>:f 0.0:f
        mov (8|M0) r33.0<1>:f 0.0:f
        mov (8|M0) r34.0<1>:f 0.0:f
        mov (8|M0) r35.0<1>:f 0.0:f
        mov (8|M0) r36.0<1>:f 0.0:f
        mov (8|M0) r37.0<1>:f 0.0:f
        mov (8|M0) r38.0<1>:f 0.0:f
        mov (8|M0) r39.0<1>:f 0.0:f
        mov (8|M0) r40.0<1>:f 0.0:f
        mov (8|M0) r41.0<1>:f 0.0:f
        mov (8|M0) r42.0<1>:f 0.0:f
        mov (8|M0) r43.0<1>:f 0.0:f
        mov (8|M0) r44.0<1>:f 0.0:f
        mov (8|M0) r45.0<1>:f 0.0:f
        mov (8|M0) r46.0<1>:f 0.0:f
        mov (8|M0) r47.0<1>:f 0.0:f
Lblock:
// Bytes 0..31 are d and dmin. Bytes 32..127 contain the three packed scale/min words.
(W)     send.ugm (1|M0) r48 r10 null:0 a0.1 0x2240E500 {ExBSO,A@1,$5}
(W)     add (1|M0) r11.0<1>:ud r10.0<0;1,0>:ud 128:uw {$5.src}
(W)     mov (1|M0) r3.5<1>:ud 0:uw
(W)     send.ugm (1|M0) r104 r11 null:0 a0.1 0x2280F500 {ExBSO,A@1,$6}
        sync.nop null {$5.dst}
        mov (8|M0) r52.0<1>:f r48.0<1;1,0>:hf
        mov (8|M0) r53.0<1>:f r48.8<1;1,0>:hf
Lhalf:
// Each 64-column activation load feeds both nibble planes. Keep up to 16 loads in r112..239.
(W)     and (1|M0) (ne)f0.0 null<1>:ud r3.5<0;1,0>:ud 1:uw
(W&f0.0) jmpi Lready
(W)     send.ugm (1|M0) r112 r16 null:0 a0.0 0x2280F500 {ExBSO,A@1,$0}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 1:uw {A@1}
(W&f0.0) send.ugm (1|M0) r120 r17 null:0 a0.0 0x2280F500 {ExBSO,A@1,$1}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 2:uw {A@1}
(W&f0.0) send.ugm (1|M0) r128 r18 null:0 a0.0 0x2280F500 {ExBSO,A@1,$2}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 3:uw {A@1}
(W&f0.0) send.ugm (1|M0) r136 r19 null:0 a0.0 0x2280F500 {ExBSO,A@1,$3}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 4:uw {A@1}
(W&f0.0) send.ugm (1|M0) r144 r20 null:0 a0.0 0x2280F500 {ExBSO,A@1,$4}
Lready:
(W)     and (1|M0) r3.6<1>:ud r3.5<0;1,0>:ud 3:uw
(W)     shl (1|M0) r3.6<1>:ud r3.6<0;1,0>:ud 3:w {A@1}
        shr (8|M0) r54.0<1>:ud r49.0<1;1,0>:ud r3.6<0;1,0>:ud {A@1}
        shr (8|M0) r55.0<1>:ud r50.0<1;1,0>:ud r3.6<0;1,0>:ud {A@1}
        shr (8|M0) r56.0<1>:ud r51.0<1;1,0>:ud r3.6<0;1,0>:ud {A@1}
// For j >= 4 the low four bits come from word 2, the high two from words 0 and 1.
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r3.5<0;1,0>:ud 4:uw
(W&f0.0) jmpi Lscale
        shr (8|M0) r54.0<1>:ud r54.0<1;1,0>:ud 2:w {A@1}
        shr (8|M0) r55.0<1>:ud r55.0<1;1,0>:ud 2:w {A@1}
        shr (8|M0) r57.0<1>:ud r56.0<1;1,0>:ud 4:w
        and (8|M0) r54.0<1>:ud r54.0<1;1,0>:ud 48:uw {A@1}
        and (8|M0) r55.0<1>:ud r55.0<1;1,0>:ud 48:uw {A@1}
        and (8|M0) r56.0<1>:ud r56.0<1;1,0>:ud 15:uw {A@1}
        and (8|M0) r57.0<1>:ud r57.0<1;1,0>:ud 15:uw {A@1}
        or (8|M0) r54.0<1>:ud r54.0<1;1,0>:ud r56.0<1;1,0>:ud {A@1}
        or (8|M0) r55.0<1>:ud r55.0<1;1,0>:ud r57.0<1;1,0>:ud {A@1}
Lscale:
        and (8|M0) r54.0<1>:ud r54.0<1;1,0>:ud 63:uw {A@1}
        and (8|M0) r55.0<1>:ud r55.0<1;1,0>:ud 63:uw {A@1}
        mov (8|M0) r56.0<1>:f r54.0<1;1,0>:ud {A@1}
        mov (8|M0) r57.0<1>:f r55.0<1;1,0>:ud {A@1}
        mul (8|M0) r58.0<1>:f r52.0<1;1,0>:f r56.0<1;1,0>:f {A@1}
        mul (8|M0) r59.0<1>:f r53.0<1;1,0>:f r57.0<1;1,0>:f {A@1}
// One 256-byte panel packs two groups of 32 columns. Low nibbles precede high nibbles.
        sync.nop null {$6.dst}
        and (8|M0) r96.0<1>:ud r104.0<1;1,0>:ud 0x0F0F0F0F:ud {A@1}
        and (8|M0) r97.0<1>:ud r105.0<1;1,0>:ud 0x0F0F0F0F:ud {A@1}
        and (8|M0) r98.0<1>:ud r106.0<1;1,0>:ud 0x0F0F0F0F:ud {A@1}
        and (8|M0) r99.0<1>:ud r107.0<1;1,0>:ud 0x0F0F0F0F:ud {A@1}
        and (8|M0) r100.0<1>:ud r108.0<1;1,0>:ud 0x0F0F0F0F:ud {A@1}
        and (8|M0) r101.0<1>:ud r109.0<1;1,0>:ud 0x0F0F0F0F:ud {A@1}
        and (8|M0) r102.0<1>:ud r110.0<1;1,0>:ud 0x0F0F0F0F:ud {A@1}
        and (8|M0) r103.0<1>:ud r111.0<1;1,0>:ud 0x0F0F0F0F:ud {A@1}
        shr (8|M0) r104.0<1>:ud r104.0<1;1,0>:ud 4:w
        shr (8|M0) r105.0<1>:ud r105.0<1;1,0>:ud 4:w
        shr (8|M0) r106.0<1>:ud r106.0<1;1,0>:ud 4:w
        shr (8|M0) r107.0<1>:ud r107.0<1;1,0>:ud 4:w
        shr (8|M0) r108.0<1>:ud r108.0<1;1,0>:ud 4:w
        shr (8|M0) r109.0<1>:ud r109.0<1;1,0>:ud 4:w
        shr (8|M0) r110.0<1>:ud r110.0<1;1,0>:ud 4:w
        shr (8|M0) r111.0<1>:ud r111.0<1;1,0>:ud 4:w
        sync.nop null {A@1}
        mov (8|M0) r64.0<4>:ub r96.0<4;1,0>:ub
        mov (8|M0) r65.0<4>:ub r96.1<4;1,0>:ub
        mov (8|M0) r66.0<4>:ub r96.2<4;1,0>:ub
        mov (8|M0) r67.0<4>:ub r96.3<4;1,0>:ub
        mov (8|M0) r68.0<4>:ub r97.0<4;1,0>:ub
        mov (8|M0) r69.0<4>:ub r97.1<4;1,0>:ub
        mov (8|M0) r70.0<4>:ub r97.2<4;1,0>:ub
        mov (8|M0) r71.0<4>:ub r97.3<4;1,0>:ub
        mov (8|M0) r72.0<4>:ub r98.0<4;1,0>:ub
        mov (8|M0) r73.0<4>:ub r98.1<4;1,0>:ub
        mov (8|M0) r74.0<4>:ub r98.2<4;1,0>:ub
        mov (8|M0) r75.0<4>:ub r98.3<4;1,0>:ub
        mov (8|M0) r76.0<4>:ub r99.0<4;1,0>:ub
        mov (8|M0) r77.0<4>:ub r99.1<4;1,0>:ub
        mov (8|M0) r78.0<4>:ub r99.2<4;1,0>:ub
        mov (8|M0) r79.0<4>:ub r99.3<4;1,0>:ub
        mov (8|M0) r80.0<4>:ub r100.0<4;1,0>:ub
        mov (8|M0) r81.0<4>:ub r100.1<4;1,0>:ub
        mov (8|M0) r82.0<4>:ub r100.2<4;1,0>:ub
        mov (8|M0) r83.0<4>:ub r100.3<4;1,0>:ub
        mov (8|M0) r84.0<4>:ub r101.0<4;1,0>:ub
        mov (8|M0) r85.0<4>:ub r101.1<4;1,0>:ub
        mov (8|M0) r86.0<4>:ub r101.2<4;1,0>:ub
        mov (8|M0) r87.0<4>:ub r101.3<4;1,0>:ub
        mov (8|M0) r88.0<4>:ub r102.0<4;1,0>:ub
        mov (8|M0) r89.0<4>:ub r102.1<4;1,0>:ub
        mov (8|M0) r90.0<4>:ub r102.2<4;1,0>:ub
        mov (8|M0) r91.0<4>:ub r102.3<4;1,0>:ub
        mov (8|M0) r92.0<4>:ub r103.0<4;1,0>:ub
        mov (8|M0) r93.0<4>:ub r103.1<4;1,0>:ub
        mov (8|M0) r94.0<4>:ub r103.2<4;1,0>:ub
        mov (8|M0) r95.0<4>:ub r103.3<4;1,0>:ub
        sync.nop null {A@1}
        mov (8|M0) r64.0<1>:f r64.0<4;1,0>:ub
        mov (8|M0) r65.0<1>:f r65.0<4;1,0>:ub
        mov (8|M0) r66.0<1>:f r66.0<4;1,0>:ub
        mov (8|M0) r67.0<1>:f r67.0<4;1,0>:ub
        mov (8|M0) r68.0<1>:f r68.0<4;1,0>:ub
        mov (8|M0) r69.0<1>:f r69.0<4;1,0>:ub
        mov (8|M0) r70.0<1>:f r70.0<4;1,0>:ub
        mov (8|M0) r71.0<1>:f r71.0<4;1,0>:ub
        mov (8|M0) r72.0<1>:f r72.0<4;1,0>:ub
        mov (8|M0) r73.0<1>:f r73.0<4;1,0>:ub
        mov (8|M0) r74.0<1>:f r74.0<4;1,0>:ub
        mov (8|M0) r75.0<1>:f r75.0<4;1,0>:ub
        mov (8|M0) r76.0<1>:f r76.0<4;1,0>:ub
        mov (8|M0) r77.0<1>:f r77.0<4;1,0>:ub
        mov (8|M0) r78.0<1>:f r78.0<4;1,0>:ub
        mov (8|M0) r79.0<1>:f r79.0<4;1,0>:ub
        mov (8|M0) r80.0<1>:f r80.0<4;1,0>:ub
        mov (8|M0) r81.0<1>:f r81.0<4;1,0>:ub
        mov (8|M0) r82.0<1>:f r82.0<4;1,0>:ub
        mov (8|M0) r83.0<1>:f r83.0<4;1,0>:ub
        mov (8|M0) r84.0<1>:f r84.0<4;1,0>:ub
        mov (8|M0) r85.0<1>:f r85.0<4;1,0>:ub
        mov (8|M0) r86.0<1>:f r86.0<4;1,0>:ub
        mov (8|M0) r87.0<1>:f r87.0<4;1,0>:ub
        mov (8|M0) r88.0<1>:f r88.0<4;1,0>:ub
        mov (8|M0) r89.0<1>:f r89.0<4;1,0>:ub
        mov (8|M0) r90.0<1>:f r90.0<4;1,0>:ub
        mov (8|M0) r91.0<1>:f r91.0<4;1,0>:ub
        mov (8|M0) r92.0<1>:f r92.0<4;1,0>:ub
        mov (8|M0) r93.0<1>:f r93.0<4;1,0>:ub
        mov (8|M0) r94.0<1>:f r94.0<4;1,0>:ub
        mov (8|M0) r95.0<1>:f r95.0<4;1,0>:ub
        sync.nop null {A@1}
        mad (8|M0) r64.0<1>:f -r59.0<1;0>:f r58.0<1;0>:f r64.0<1>:f {Compacted}
        mad (8|M0) r65.0<1>:f -r59.0<1;0>:f r58.0<1;0>:f r65.0<1>:f {Compacted}
        mad (8|M0) r66.0<1>:f -r59.0<1;0>:f r58.0<1;0>:f r66.0<1>:f {Compacted}
        mad (8|M0) r67.0<1>:f -r59.0<1;0>:f r58.0<1;0>:f r67.0<1>:f {Compacted}
        mad (8|M0) r68.0<1>:f -r59.0<1;0>:f r58.0<1;0>:f r68.0<1>:f {Compacted}
        mad (8|M0) r69.0<1>:f -r59.0<1;0>:f r58.0<1;0>:f r69.0<1>:f {Compacted}
        mad (8|M0) r70.0<1>:f -r59.0<1;0>:f r58.0<1;0>:f r70.0<1>:f {Compacted}
        mad (8|M0) r71.0<1>:f -r59.0<1;0>:f r58.0<1;0>:f r71.0<1>:f {Compacted}
        mad (8|M0) r72.0<1>:f -r59.0<1;0>:f r58.0<1;0>:f r72.0<1>:f {Compacted}
        mad (8|M0) r73.0<1>:f -r59.0<1;0>:f r58.0<1;0>:f r73.0<1>:f {Compacted}
        mad (8|M0) r74.0<1>:f -r59.0<1;0>:f r58.0<1;0>:f r74.0<1>:f {Compacted}
        mad (8|M0) r75.0<1>:f -r59.0<1;0>:f r58.0<1;0>:f r75.0<1>:f {Compacted}
        mad (8|M0) r76.0<1>:f -r59.0<1;0>:f r58.0<1;0>:f r76.0<1>:f {Compacted}
        mad (8|M0) r77.0<1>:f -r59.0<1;0>:f r58.0<1;0>:f r77.0<1>:f {Compacted}
        mad (8|M0) r78.0<1>:f -r59.0<1;0>:f r58.0<1;0>:f r78.0<1>:f {Compacted}
        mad (8|M0) r79.0<1>:f -r59.0<1;0>:f r58.0<1;0>:f r79.0<1>:f {Compacted}
        mad (8|M0) r80.0<1>:f -r59.0<1;0>:f r58.0<1;0>:f r80.0<1>:f {Compacted}
        mad (8|M0) r81.0<1>:f -r59.0<1;0>:f r58.0<1;0>:f r81.0<1>:f {Compacted}
        mad (8|M0) r82.0<1>:f -r59.0<1;0>:f r58.0<1;0>:f r82.0<1>:f {Compacted}
        mad (8|M0) r83.0<1>:f -r59.0<1;0>:f r58.0<1;0>:f r83.0<1>:f {Compacted}
        mad (8|M0) r84.0<1>:f -r59.0<1;0>:f r58.0<1;0>:f r84.0<1>:f {Compacted}
        mad (8|M0) r85.0<1>:f -r59.0<1;0>:f r58.0<1;0>:f r85.0<1>:f {Compacted}
        mad (8|M0) r86.0<1>:f -r59.0<1;0>:f r58.0<1;0>:f r86.0<1>:f {Compacted}
        mad (8|M0) r87.0<1>:f -r59.0<1;0>:f r58.0<1;0>:f r87.0<1>:f {Compacted}
        mad (8|M0) r88.0<1>:f -r59.0<1;0>:f r58.0<1;0>:f r88.0<1>:f {Compacted}
        mad (8|M0) r89.0<1>:f -r59.0<1;0>:f r58.0<1;0>:f r89.0<1>:f {Compacted}
        mad (8|M0) r90.0<1>:f -r59.0<1;0>:f r58.0<1;0>:f r90.0<1>:f {Compacted}
        mad (8|M0) r91.0<1>:f -r59.0<1;0>:f r58.0<1;0>:f r91.0<1>:f {Compacted}
        mad (8|M0) r92.0<1>:f -r59.0<1;0>:f r58.0<1;0>:f r92.0<1>:f {Compacted}
        mad (8|M0) r93.0<1>:f -r59.0<1;0>:f r58.0<1;0>:f r93.0<1>:f {Compacted}
        mad (8|M0) r94.0<1>:f -r59.0<1;0>:f r58.0<1;0>:f r94.0<1>:f {Compacted}
        mad (8|M0) r95.0<1>:f -r59.0<1;0>:f r58.0<1;0>:f r95.0<1>:f {Compacted}
        sync.nop null {A@1}
(W)     and (1|M0) (eq)f0.0 null<1>:ud r3.5<0;1,0>:ud 1:uw
(W&f0.0) jmpi Ldots
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r3.5<0;1,0>:ud 7:uw
(W)     add (1|M0) r11.0<1>:ud r11.0<0;1,0>:ud 256:uw
(W&f0.0) send.ugm (1|M0) r104 r11 null:0 a0.1 0x2280F500 {ExBSO,A@1,$6}
Ldots:
(W)     and (1|M0) (ne)f0.0 null<1>:ud r3.5<0;1,0>:ud 1:uw
(W&f0.0) jmpi Lhigh
// Each match keeps its own sums. Only fetch the next activation when that slot exists.
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 5:uw {A@1}
(W&f0.0) send.ugm (1|M0) r152 r21 null:0 a0.0 0x2280F500 {ExBSO,A@1,$5}
        sync.nop null {$0.dst}
(W)     add (1|M0) r16.0<1>:ud r16.0<0;1,0>:ud 256:uw
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 1:uw {A@1}
        mul (8|M0) r96.0<1>:f r67.0<1;1,0>:f r112.3<0;1,0>:f {Compacted}
        mul (8|M0) r97.0<1>:f r71.0<1;1,0>:f r112.7<0;1,0>:f {Compacted}
        mul (8|M0) r98.0<1>:f r75.0<1;1,0>:f r113.3<0;1,0>:f {Compacted}
        mul (8|M0) r99.0<1>:f r79.0<1;1,0>:f r113.7<0;1,0>:f {Compacted}
        mul (8|M0) r100.0<1>:f r83.0<1;1,0>:f r114.3<0;1,0>:f {Compacted}
        mul (8|M0) r101.0<1>:f r87.0<1;1,0>:f r114.7<0;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r91.0<1;1,0>:f r115.3<0;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r95.0<1;1,0>:f r115.7<0;1,0>:f {Compacted}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r66.0<1;0>:f r112.2<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r70.0<1;0>:f r112.6<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r74.0<1;0>:f r113.2<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r78.0<1;0>:f r113.6<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r82.0<1;0>:f r114.2<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r86.0<1;0>:f r114.6<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r90.0<1;0>:f r115.2<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r94.0<1;0>:f r115.6<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r65.0<1;0>:f r112.1<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r69.0<1;0>:f r112.5<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r73.0<1;0>:f r113.1<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r77.0<1;0>:f r113.5<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r81.0<1;0>:f r114.1<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r85.0<1;0>:f r114.5<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r89.0<1;0>:f r115.1<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r93.0<1;0>:f r115.5<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r64.0<1;0>:f r112.0<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r68.0<1;0>:f r112.4<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r72.0<1;0>:f r113.0<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r76.0<1;0>:f r113.4<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r80.0<1;0>:f r114.0<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r84.0<1;0>:f r114.4<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r88.0<1;0>:f r115.0<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r92.0<1;0>:f r115.4<0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f r32.0<1;1,0>:f r96.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r97.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r98.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r99.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r100.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r101.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r102.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r32.0<1>:f acc0.0<1;1,0>:f r103.0<1;1,0>:f {Compacted,F@7}
(W&~f0.0) jmpi LnextHalf
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 6:uw {A@1}
(W&f0.0) send.ugm (1|M0) r160 r22 null:0 a0.0 0x2280F500 {ExBSO,A@1,$7}
        sync.nop null {$1.dst}
(W)     add (1|M0) r17.0<1>:ud r17.0<0;1,0>:ud 256:uw
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 2:uw {A@1}
        mul (8|M0) r96.0<1>:f r67.0<1;1,0>:f r120.3<0;1,0>:f {Compacted}
        mul (8|M0) r97.0<1>:f r71.0<1;1,0>:f r120.7<0;1,0>:f {Compacted}
        mul (8|M0) r98.0<1>:f r75.0<1;1,0>:f r121.3<0;1,0>:f {Compacted}
        mul (8|M0) r99.0<1>:f r79.0<1;1,0>:f r121.7<0;1,0>:f {Compacted}
        mul (8|M0) r100.0<1>:f r83.0<1;1,0>:f r122.3<0;1,0>:f {Compacted}
        mul (8|M0) r101.0<1>:f r87.0<1;1,0>:f r122.7<0;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r91.0<1;1,0>:f r123.3<0;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r95.0<1;1,0>:f r123.7<0;1,0>:f {Compacted}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r66.0<1;0>:f r120.2<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r70.0<1;0>:f r120.6<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r74.0<1;0>:f r121.2<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r78.0<1;0>:f r121.6<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r82.0<1;0>:f r122.2<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r86.0<1;0>:f r122.6<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r90.0<1;0>:f r123.2<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r94.0<1;0>:f r123.6<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r65.0<1;0>:f r120.1<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r69.0<1;0>:f r120.5<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r73.0<1;0>:f r121.1<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r77.0<1;0>:f r121.5<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r81.0<1;0>:f r122.1<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r85.0<1;0>:f r122.5<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r89.0<1;0>:f r123.1<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r93.0<1;0>:f r123.5<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r64.0<1;0>:f r120.0<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r68.0<1;0>:f r120.4<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r72.0<1;0>:f r121.0<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r76.0<1;0>:f r121.4<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r80.0<1;0>:f r122.0<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r84.0<1;0>:f r122.4<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r88.0<1;0>:f r123.0<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r92.0<1;0>:f r123.4<0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f r33.0<1;1,0>:f r96.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r97.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r98.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r99.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r100.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r101.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r102.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r33.0<1>:f acc0.0<1;1,0>:f r103.0<1;1,0>:f {Compacted,F@7}
(W&~f0.0) jmpi LnextHalf
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 7:uw {A@1}
(W&f0.0) send.ugm (1|M0) r168 r23 null:0 a0.0 0x2280F500 {ExBSO,A@1,$8}
        sync.nop null {$2.dst}
(W)     add (1|M0) r18.0<1>:ud r18.0<0;1,0>:ud 256:uw
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 3:uw {A@1}
        mul (8|M0) r96.0<1>:f r67.0<1;1,0>:f r128.3<0;1,0>:f {Compacted}
        mul (8|M0) r97.0<1>:f r71.0<1;1,0>:f r128.7<0;1,0>:f {Compacted}
        mul (8|M0) r98.0<1>:f r75.0<1;1,0>:f r129.3<0;1,0>:f {Compacted}
        mul (8|M0) r99.0<1>:f r79.0<1;1,0>:f r129.7<0;1,0>:f {Compacted}
        mul (8|M0) r100.0<1>:f r83.0<1;1,0>:f r130.3<0;1,0>:f {Compacted}
        mul (8|M0) r101.0<1>:f r87.0<1;1,0>:f r130.7<0;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r91.0<1;1,0>:f r131.3<0;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r95.0<1;1,0>:f r131.7<0;1,0>:f {Compacted}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r66.0<1;0>:f r128.2<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r70.0<1;0>:f r128.6<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r74.0<1;0>:f r129.2<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r78.0<1;0>:f r129.6<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r82.0<1;0>:f r130.2<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r86.0<1;0>:f r130.6<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r90.0<1;0>:f r131.2<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r94.0<1;0>:f r131.6<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r65.0<1;0>:f r128.1<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r69.0<1;0>:f r128.5<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r73.0<1;0>:f r129.1<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r77.0<1;0>:f r129.5<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r81.0<1;0>:f r130.1<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r85.0<1;0>:f r130.5<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r89.0<1;0>:f r131.1<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r93.0<1;0>:f r131.5<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r64.0<1;0>:f r128.0<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r68.0<1;0>:f r128.4<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r72.0<1;0>:f r129.0<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r76.0<1;0>:f r129.4<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r80.0<1;0>:f r130.0<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r84.0<1;0>:f r130.4<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r88.0<1;0>:f r131.0<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r92.0<1;0>:f r131.4<0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f r34.0<1;1,0>:f r96.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r97.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r98.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r99.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r100.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r101.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r102.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r34.0<1>:f acc0.0<1;1,0>:f r103.0<1;1,0>:f {Compacted,F@7}
(W&~f0.0) jmpi LnextHalf
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 8:uw {A@1}
(W&f0.0) send.ugm (1|M0) r176 r24 null:0 a0.0 0x2280F500 {ExBSO,A@1,$9}
        sync.nop null {$3.dst}
(W)     add (1|M0) r19.0<1>:ud r19.0<0;1,0>:ud 256:uw
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 4:uw {A@1}
        mul (8|M0) r96.0<1>:f r67.0<1;1,0>:f r136.3<0;1,0>:f {Compacted}
        mul (8|M0) r97.0<1>:f r71.0<1;1,0>:f r136.7<0;1,0>:f {Compacted}
        mul (8|M0) r98.0<1>:f r75.0<1;1,0>:f r137.3<0;1,0>:f {Compacted}
        mul (8|M0) r99.0<1>:f r79.0<1;1,0>:f r137.7<0;1,0>:f {Compacted}
        mul (8|M0) r100.0<1>:f r83.0<1;1,0>:f r138.3<0;1,0>:f {Compacted}
        mul (8|M0) r101.0<1>:f r87.0<1;1,0>:f r138.7<0;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r91.0<1;1,0>:f r139.3<0;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r95.0<1;1,0>:f r139.7<0;1,0>:f {Compacted}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r66.0<1;0>:f r136.2<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r70.0<1;0>:f r136.6<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r74.0<1;0>:f r137.2<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r78.0<1;0>:f r137.6<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r82.0<1;0>:f r138.2<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r86.0<1;0>:f r138.6<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r90.0<1;0>:f r139.2<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r94.0<1;0>:f r139.6<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r65.0<1;0>:f r136.1<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r69.0<1;0>:f r136.5<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r73.0<1;0>:f r137.1<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r77.0<1;0>:f r137.5<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r81.0<1;0>:f r138.1<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r85.0<1;0>:f r138.5<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r89.0<1;0>:f r139.1<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r93.0<1;0>:f r139.5<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r64.0<1;0>:f r136.0<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r68.0<1;0>:f r136.4<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r72.0<1;0>:f r137.0<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r76.0<1;0>:f r137.4<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r80.0<1;0>:f r138.0<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r84.0<1;0>:f r138.4<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r88.0<1;0>:f r139.0<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r92.0<1;0>:f r139.4<0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r96.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r97.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r98.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r99.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r100.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r101.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r102.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r35.0<1>:f acc0.0<1;1,0>:f r103.0<1;1,0>:f {Compacted,F@7}
(W&~f0.0) jmpi LnextHalf
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 9:uw {A@1}
(W&f0.0) send.ugm (1|M0) r184 r25 null:0 a0.0 0x2280F500 {ExBSO,A@1,$10}
        sync.nop null {$4.dst}
(W)     add (1|M0) r20.0<1>:ud r20.0<0;1,0>:ud 256:uw
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 5:uw {A@1}
        mul (8|M0) r96.0<1>:f r67.0<1;1,0>:f r144.3<0;1,0>:f {Compacted}
        mul (8|M0) r97.0<1>:f r71.0<1;1,0>:f r144.7<0;1,0>:f {Compacted}
        mul (8|M0) r98.0<1>:f r75.0<1;1,0>:f r145.3<0;1,0>:f {Compacted}
        mul (8|M0) r99.0<1>:f r79.0<1;1,0>:f r145.7<0;1,0>:f {Compacted}
        mul (8|M0) r100.0<1>:f r83.0<1;1,0>:f r146.3<0;1,0>:f {Compacted}
        mul (8|M0) r101.0<1>:f r87.0<1;1,0>:f r146.7<0;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r91.0<1;1,0>:f r147.3<0;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r95.0<1;1,0>:f r147.7<0;1,0>:f {Compacted}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r66.0<1;0>:f r144.2<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r70.0<1;0>:f r144.6<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r74.0<1;0>:f r145.2<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r78.0<1;0>:f r145.6<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r82.0<1;0>:f r146.2<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r86.0<1;0>:f r146.6<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r90.0<1;0>:f r147.2<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r94.0<1;0>:f r147.6<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r65.0<1;0>:f r144.1<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r69.0<1;0>:f r144.5<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r73.0<1;0>:f r145.1<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r77.0<1;0>:f r145.5<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r81.0<1;0>:f r146.1<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r85.0<1;0>:f r146.5<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r89.0<1;0>:f r147.1<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r93.0<1;0>:f r147.5<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r64.0<1;0>:f r144.0<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r68.0<1;0>:f r144.4<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r72.0<1;0>:f r145.0<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r76.0<1;0>:f r145.4<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r80.0<1;0>:f r146.0<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r84.0<1;0>:f r146.4<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r88.0<1;0>:f r147.0<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r92.0<1;0>:f r147.4<0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f r36.0<1;1,0>:f r96.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r97.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r98.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r99.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r100.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r101.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r102.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r36.0<1>:f acc0.0<1;1,0>:f r103.0<1;1,0>:f {Compacted,F@7}
(W&~f0.0) jmpi LnextHalf
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 10:uw {A@1}
(W&f0.0) send.ugm (1|M0) r192 r26 null:0 a0.0 0x2280F500 {ExBSO,A@1,$11}
        sync.nop null {$5.dst}
(W)     add (1|M0) r21.0<1>:ud r21.0<0;1,0>:ud 256:uw
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 6:uw {A@1}
        mul (8|M0) r96.0<1>:f r67.0<1;1,0>:f r152.3<0;1,0>:f {Compacted}
        mul (8|M0) r97.0<1>:f r71.0<1;1,0>:f r152.7<0;1,0>:f {Compacted}
        mul (8|M0) r98.0<1>:f r75.0<1;1,0>:f r153.3<0;1,0>:f {Compacted}
        mul (8|M0) r99.0<1>:f r79.0<1;1,0>:f r153.7<0;1,0>:f {Compacted}
        mul (8|M0) r100.0<1>:f r83.0<1;1,0>:f r154.3<0;1,0>:f {Compacted}
        mul (8|M0) r101.0<1>:f r87.0<1;1,0>:f r154.7<0;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r91.0<1;1,0>:f r155.3<0;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r95.0<1;1,0>:f r155.7<0;1,0>:f {Compacted}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r66.0<1;0>:f r152.2<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r70.0<1;0>:f r152.6<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r74.0<1;0>:f r153.2<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r78.0<1;0>:f r153.6<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r82.0<1;0>:f r154.2<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r86.0<1;0>:f r154.6<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r90.0<1;0>:f r155.2<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r94.0<1;0>:f r155.6<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r65.0<1;0>:f r152.1<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r69.0<1;0>:f r152.5<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r73.0<1;0>:f r153.1<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r77.0<1;0>:f r153.5<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r81.0<1;0>:f r154.1<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r85.0<1;0>:f r154.5<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r89.0<1;0>:f r155.1<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r93.0<1;0>:f r155.5<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r64.0<1;0>:f r152.0<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r68.0<1;0>:f r152.4<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r72.0<1;0>:f r153.0<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r76.0<1;0>:f r153.4<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r80.0<1;0>:f r154.0<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r84.0<1;0>:f r154.4<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r88.0<1;0>:f r155.0<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r92.0<1;0>:f r155.4<0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f r37.0<1;1,0>:f r96.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r97.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r98.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r99.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r100.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r101.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r102.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r37.0<1>:f acc0.0<1;1,0>:f r103.0<1;1,0>:f {Compacted,F@7}
(W&~f0.0) jmpi LnextHalf
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 11:uw {A@1}
(W&f0.0) send.ugm (1|M0) r200 r27 null:0 a0.0 0x2280F500 {ExBSO,A@1,$12}
        sync.nop null {$7.dst}
(W)     add (1|M0) r22.0<1>:ud r22.0<0;1,0>:ud 256:uw
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 7:uw {A@1}
        mul (8|M0) r96.0<1>:f r67.0<1;1,0>:f r160.3<0;1,0>:f {Compacted}
        mul (8|M0) r97.0<1>:f r71.0<1;1,0>:f r160.7<0;1,0>:f {Compacted}
        mul (8|M0) r98.0<1>:f r75.0<1;1,0>:f r161.3<0;1,0>:f {Compacted}
        mul (8|M0) r99.0<1>:f r79.0<1;1,0>:f r161.7<0;1,0>:f {Compacted}
        mul (8|M0) r100.0<1>:f r83.0<1;1,0>:f r162.3<0;1,0>:f {Compacted}
        mul (8|M0) r101.0<1>:f r87.0<1;1,0>:f r162.7<0;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r91.0<1;1,0>:f r163.3<0;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r95.0<1;1,0>:f r163.7<0;1,0>:f {Compacted}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r66.0<1;0>:f r160.2<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r70.0<1;0>:f r160.6<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r74.0<1;0>:f r161.2<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r78.0<1;0>:f r161.6<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r82.0<1;0>:f r162.2<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r86.0<1;0>:f r162.6<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r90.0<1;0>:f r163.2<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r94.0<1;0>:f r163.6<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r65.0<1;0>:f r160.1<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r69.0<1;0>:f r160.5<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r73.0<1;0>:f r161.1<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r77.0<1;0>:f r161.5<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r81.0<1;0>:f r162.1<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r85.0<1;0>:f r162.5<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r89.0<1;0>:f r163.1<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r93.0<1;0>:f r163.5<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r64.0<1;0>:f r160.0<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r68.0<1;0>:f r160.4<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r72.0<1;0>:f r161.0<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r76.0<1;0>:f r161.4<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r80.0<1;0>:f r162.0<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r84.0<1;0>:f r162.4<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r88.0<1;0>:f r163.0<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r92.0<1;0>:f r163.4<0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f r38.0<1;1,0>:f r96.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r97.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r98.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r99.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r100.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r101.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r102.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r38.0<1>:f acc0.0<1;1,0>:f r103.0<1;1,0>:f {Compacted,F@7}
(W&~f0.0) jmpi LnextHalf
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 12:uw {A@1}
(W&f0.0) send.ugm (1|M0) r208 r28 null:0 a0.0 0x2280F500 {ExBSO,A@1,$13}
        sync.nop null {$8.dst}
(W)     add (1|M0) r23.0<1>:ud r23.0<0;1,0>:ud 256:uw
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 8:uw {A@1}
        mul (8|M0) r96.0<1>:f r67.0<1;1,0>:f r168.3<0;1,0>:f {Compacted}
        mul (8|M0) r97.0<1>:f r71.0<1;1,0>:f r168.7<0;1,0>:f {Compacted}
        mul (8|M0) r98.0<1>:f r75.0<1;1,0>:f r169.3<0;1,0>:f {Compacted}
        mul (8|M0) r99.0<1>:f r79.0<1;1,0>:f r169.7<0;1,0>:f {Compacted}
        mul (8|M0) r100.0<1>:f r83.0<1;1,0>:f r170.3<0;1,0>:f {Compacted}
        mul (8|M0) r101.0<1>:f r87.0<1;1,0>:f r170.7<0;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r91.0<1;1,0>:f r171.3<0;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r95.0<1;1,0>:f r171.7<0;1,0>:f {Compacted}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r66.0<1;0>:f r168.2<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r70.0<1;0>:f r168.6<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r74.0<1;0>:f r169.2<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r78.0<1;0>:f r169.6<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r82.0<1;0>:f r170.2<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r86.0<1;0>:f r170.6<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r90.0<1;0>:f r171.2<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r94.0<1;0>:f r171.6<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r65.0<1;0>:f r168.1<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r69.0<1;0>:f r168.5<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r73.0<1;0>:f r169.1<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r77.0<1;0>:f r169.5<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r81.0<1;0>:f r170.1<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r85.0<1;0>:f r170.5<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r89.0<1;0>:f r171.1<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r93.0<1;0>:f r171.5<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r64.0<1;0>:f r168.0<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r68.0<1;0>:f r168.4<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r72.0<1;0>:f r169.0<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r76.0<1;0>:f r169.4<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r80.0<1;0>:f r170.0<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r84.0<1;0>:f r170.4<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r88.0<1;0>:f r171.0<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r92.0<1;0>:f r171.4<0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f r39.0<1;1,0>:f r96.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r97.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r98.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r99.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r100.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r101.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r102.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r39.0<1>:f acc0.0<1;1,0>:f r103.0<1;1,0>:f {Compacted,F@7}
(W&~f0.0) jmpi LnextHalf
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 13:uw {A@1}
(W&f0.0) send.ugm (1|M0) r216 r29 null:0 a0.0 0x2280F500 {ExBSO,A@1,$14}
        sync.nop null {$9.dst}
(W)     add (1|M0) r24.0<1>:ud r24.0<0;1,0>:ud 256:uw
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 9:uw {A@1}
        mul (8|M0) r96.0<1>:f r67.0<1;1,0>:f r176.3<0;1,0>:f {Compacted}
        mul (8|M0) r97.0<1>:f r71.0<1;1,0>:f r176.7<0;1,0>:f {Compacted}
        mul (8|M0) r98.0<1>:f r75.0<1;1,0>:f r177.3<0;1,0>:f {Compacted}
        mul (8|M0) r99.0<1>:f r79.0<1;1,0>:f r177.7<0;1,0>:f {Compacted}
        mul (8|M0) r100.0<1>:f r83.0<1;1,0>:f r178.3<0;1,0>:f {Compacted}
        mul (8|M0) r101.0<1>:f r87.0<1;1,0>:f r178.7<0;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r91.0<1;1,0>:f r179.3<0;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r95.0<1;1,0>:f r179.7<0;1,0>:f {Compacted}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r66.0<1;0>:f r176.2<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r70.0<1;0>:f r176.6<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r74.0<1;0>:f r177.2<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r78.0<1;0>:f r177.6<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r82.0<1;0>:f r178.2<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r86.0<1;0>:f r178.6<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r90.0<1;0>:f r179.2<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r94.0<1;0>:f r179.6<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r65.0<1;0>:f r176.1<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r69.0<1;0>:f r176.5<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r73.0<1;0>:f r177.1<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r77.0<1;0>:f r177.5<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r81.0<1;0>:f r178.1<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r85.0<1;0>:f r178.5<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r89.0<1;0>:f r179.1<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r93.0<1;0>:f r179.5<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r64.0<1;0>:f r176.0<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r68.0<1;0>:f r176.4<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r72.0<1;0>:f r177.0<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r76.0<1;0>:f r177.4<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r80.0<1;0>:f r178.0<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r84.0<1;0>:f r178.4<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r88.0<1;0>:f r179.0<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r92.0<1;0>:f r179.4<0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f r40.0<1;1,0>:f r96.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r97.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r98.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r99.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r100.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r101.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r102.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r40.0<1>:f acc0.0<1;1,0>:f r103.0<1;1,0>:f {Compacted,F@7}
(W&~f0.0) jmpi LnextHalf
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 14:uw {A@1}
(W&f0.0) send.ugm (1|M0) r224 r30 null:0 a0.0 0x2280F500 {ExBSO,A@1,$15}
        sync.nop null {$10.dst}
(W)     add (1|M0) r25.0<1>:ud r25.0<0;1,0>:ud 256:uw
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 10:uw {A@1}
        mul (8|M0) r96.0<1>:f r67.0<1;1,0>:f r184.3<0;1,0>:f {Compacted}
        mul (8|M0) r97.0<1>:f r71.0<1;1,0>:f r184.7<0;1,0>:f {Compacted}
        mul (8|M0) r98.0<1>:f r75.0<1;1,0>:f r185.3<0;1,0>:f {Compacted}
        mul (8|M0) r99.0<1>:f r79.0<1;1,0>:f r185.7<0;1,0>:f {Compacted}
        mul (8|M0) r100.0<1>:f r83.0<1;1,0>:f r186.3<0;1,0>:f {Compacted}
        mul (8|M0) r101.0<1>:f r87.0<1;1,0>:f r186.7<0;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r91.0<1;1,0>:f r187.3<0;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r95.0<1;1,0>:f r187.7<0;1,0>:f {Compacted}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r66.0<1;0>:f r184.2<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r70.0<1;0>:f r184.6<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r74.0<1;0>:f r185.2<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r78.0<1;0>:f r185.6<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r82.0<1;0>:f r186.2<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r86.0<1;0>:f r186.6<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r90.0<1;0>:f r187.2<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r94.0<1;0>:f r187.6<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r65.0<1;0>:f r184.1<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r69.0<1;0>:f r184.5<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r73.0<1;0>:f r185.1<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r77.0<1;0>:f r185.5<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r81.0<1;0>:f r186.1<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r85.0<1;0>:f r186.5<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r89.0<1;0>:f r187.1<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r93.0<1;0>:f r187.5<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r64.0<1;0>:f r184.0<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r68.0<1;0>:f r184.4<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r72.0<1;0>:f r185.0<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r76.0<1;0>:f r185.4<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r80.0<1;0>:f r186.0<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r84.0<1;0>:f r186.4<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r88.0<1;0>:f r187.0<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r92.0<1;0>:f r187.4<0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f r41.0<1;1,0>:f r96.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r97.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r98.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r99.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r100.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r101.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r102.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r41.0<1>:f acc0.0<1;1,0>:f r103.0<1;1,0>:f {Compacted,F@7}
(W&~f0.0) jmpi LnextHalf
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 15:uw {A@1}
(W&f0.0) send.ugm (1|M0) r232 r31 null:0 a0.0 0x2280F500 {ExBSO,A@1,$6}
        sync.nop null {$11.dst}
(W)     add (1|M0) r26.0<1>:ud r26.0<0;1,0>:ud 256:uw
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 11:uw {A@1}
        mul (8|M0) r96.0<1>:f r67.0<1;1,0>:f r192.3<0;1,0>:f {Compacted}
        mul (8|M0) r97.0<1>:f r71.0<1;1,0>:f r192.7<0;1,0>:f {Compacted}
        mul (8|M0) r98.0<1>:f r75.0<1;1,0>:f r193.3<0;1,0>:f {Compacted}
        mul (8|M0) r99.0<1>:f r79.0<1;1,0>:f r193.7<0;1,0>:f {Compacted}
        mul (8|M0) r100.0<1>:f r83.0<1;1,0>:f r194.3<0;1,0>:f {Compacted}
        mul (8|M0) r101.0<1>:f r87.0<1;1,0>:f r194.7<0;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r91.0<1;1,0>:f r195.3<0;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r95.0<1;1,0>:f r195.7<0;1,0>:f {Compacted}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r66.0<1;0>:f r192.2<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r70.0<1;0>:f r192.6<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r74.0<1;0>:f r193.2<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r78.0<1;0>:f r193.6<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r82.0<1;0>:f r194.2<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r86.0<1;0>:f r194.6<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r90.0<1;0>:f r195.2<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r94.0<1;0>:f r195.6<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r65.0<1;0>:f r192.1<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r69.0<1;0>:f r192.5<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r73.0<1;0>:f r193.1<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r77.0<1;0>:f r193.5<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r81.0<1;0>:f r194.1<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r85.0<1;0>:f r194.5<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r89.0<1;0>:f r195.1<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r93.0<1;0>:f r195.5<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r64.0<1;0>:f r192.0<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r68.0<1;0>:f r192.4<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r72.0<1;0>:f r193.0<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r76.0<1;0>:f r193.4<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r80.0<1;0>:f r194.0<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r84.0<1;0>:f r194.4<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r88.0<1;0>:f r195.0<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r92.0<1;0>:f r195.4<0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f r42.0<1;1,0>:f r96.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r97.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r98.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r99.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r100.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r101.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r102.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r42.0<1>:f acc0.0<1;1,0>:f r103.0<1;1,0>:f {Compacted,F@7}
(W&~f0.0) jmpi LnextHalf
        sync.nop null {$12.dst}
(W)     add (1|M0) r27.0<1>:ud r27.0<0;1,0>:ud 256:uw
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 12:uw {A@1}
        mul (8|M0) r96.0<1>:f r67.0<1;1,0>:f r200.3<0;1,0>:f {Compacted}
        mul (8|M0) r97.0<1>:f r71.0<1;1,0>:f r200.7<0;1,0>:f {Compacted}
        mul (8|M0) r98.0<1>:f r75.0<1;1,0>:f r201.3<0;1,0>:f {Compacted}
        mul (8|M0) r99.0<1>:f r79.0<1;1,0>:f r201.7<0;1,0>:f {Compacted}
        mul (8|M0) r100.0<1>:f r83.0<1;1,0>:f r202.3<0;1,0>:f {Compacted}
        mul (8|M0) r101.0<1>:f r87.0<1;1,0>:f r202.7<0;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r91.0<1;1,0>:f r203.3<0;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r95.0<1;1,0>:f r203.7<0;1,0>:f {Compacted}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r66.0<1;0>:f r200.2<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r70.0<1;0>:f r200.6<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r74.0<1;0>:f r201.2<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r78.0<1;0>:f r201.6<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r82.0<1;0>:f r202.2<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r86.0<1;0>:f r202.6<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r90.0<1;0>:f r203.2<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r94.0<1;0>:f r203.6<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r65.0<1;0>:f r200.1<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r69.0<1;0>:f r200.5<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r73.0<1;0>:f r201.1<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r77.0<1;0>:f r201.5<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r81.0<1;0>:f r202.1<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r85.0<1;0>:f r202.5<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r89.0<1;0>:f r203.1<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r93.0<1;0>:f r203.5<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r64.0<1;0>:f r200.0<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r68.0<1;0>:f r200.4<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r72.0<1;0>:f r201.0<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r76.0<1;0>:f r201.4<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r80.0<1;0>:f r202.0<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r84.0<1;0>:f r202.4<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r88.0<1;0>:f r203.0<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r92.0<1;0>:f r203.4<0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f r43.0<1;1,0>:f r96.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r97.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r98.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r99.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r100.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r101.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r102.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r43.0<1>:f acc0.0<1;1,0>:f r103.0<1;1,0>:f {Compacted,F@7}
(W&~f0.0) jmpi LnextHalf
        sync.nop null {$13.dst}
(W)     add (1|M0) r28.0<1>:ud r28.0<0;1,0>:ud 256:uw
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 13:uw {A@1}
        mul (8|M0) r96.0<1>:f r67.0<1;1,0>:f r208.3<0;1,0>:f {Compacted}
        mul (8|M0) r97.0<1>:f r71.0<1;1,0>:f r208.7<0;1,0>:f {Compacted}
        mul (8|M0) r98.0<1>:f r75.0<1;1,0>:f r209.3<0;1,0>:f {Compacted}
        mul (8|M0) r99.0<1>:f r79.0<1;1,0>:f r209.7<0;1,0>:f {Compacted}
        mul (8|M0) r100.0<1>:f r83.0<1;1,0>:f r210.3<0;1,0>:f {Compacted}
        mul (8|M0) r101.0<1>:f r87.0<1;1,0>:f r210.7<0;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r91.0<1;1,0>:f r211.3<0;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r95.0<1;1,0>:f r211.7<0;1,0>:f {Compacted}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r66.0<1;0>:f r208.2<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r70.0<1;0>:f r208.6<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r74.0<1;0>:f r209.2<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r78.0<1;0>:f r209.6<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r82.0<1;0>:f r210.2<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r86.0<1;0>:f r210.6<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r90.0<1;0>:f r211.2<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r94.0<1;0>:f r211.6<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r65.0<1;0>:f r208.1<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r69.0<1;0>:f r208.5<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r73.0<1;0>:f r209.1<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r77.0<1;0>:f r209.5<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r81.0<1;0>:f r210.1<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r85.0<1;0>:f r210.5<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r89.0<1;0>:f r211.1<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r93.0<1;0>:f r211.5<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r64.0<1;0>:f r208.0<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r68.0<1;0>:f r208.4<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r72.0<1;0>:f r209.0<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r76.0<1;0>:f r209.4<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r80.0<1;0>:f r210.0<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r84.0<1;0>:f r210.4<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r88.0<1;0>:f r211.0<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r92.0<1;0>:f r211.4<0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f r44.0<1;1,0>:f r96.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r97.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r98.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r99.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r100.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r101.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r102.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r44.0<1>:f acc0.0<1;1,0>:f r103.0<1;1,0>:f {Compacted,F@7}
(W&~f0.0) jmpi LnextHalf
        sync.nop null {$14.dst}
(W)     add (1|M0) r29.0<1>:ud r29.0<0;1,0>:ud 256:uw
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 14:uw {A@1}
        mul (8|M0) r96.0<1>:f r67.0<1;1,0>:f r216.3<0;1,0>:f {Compacted}
        mul (8|M0) r97.0<1>:f r71.0<1;1,0>:f r216.7<0;1,0>:f {Compacted}
        mul (8|M0) r98.0<1>:f r75.0<1;1,0>:f r217.3<0;1,0>:f {Compacted}
        mul (8|M0) r99.0<1>:f r79.0<1;1,0>:f r217.7<0;1,0>:f {Compacted}
        mul (8|M0) r100.0<1>:f r83.0<1;1,0>:f r218.3<0;1,0>:f {Compacted}
        mul (8|M0) r101.0<1>:f r87.0<1;1,0>:f r218.7<0;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r91.0<1;1,0>:f r219.3<0;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r95.0<1;1,0>:f r219.7<0;1,0>:f {Compacted}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r66.0<1;0>:f r216.2<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r70.0<1;0>:f r216.6<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r74.0<1;0>:f r217.2<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r78.0<1;0>:f r217.6<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r82.0<1;0>:f r218.2<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r86.0<1;0>:f r218.6<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r90.0<1;0>:f r219.2<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r94.0<1;0>:f r219.6<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r65.0<1;0>:f r216.1<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r69.0<1;0>:f r216.5<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r73.0<1;0>:f r217.1<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r77.0<1;0>:f r217.5<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r81.0<1;0>:f r218.1<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r85.0<1;0>:f r218.5<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r89.0<1;0>:f r219.1<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r93.0<1;0>:f r219.5<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r64.0<1;0>:f r216.0<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r68.0<1;0>:f r216.4<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r72.0<1;0>:f r217.0<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r76.0<1;0>:f r217.4<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r80.0<1;0>:f r218.0<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r84.0<1;0>:f r218.4<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r88.0<1;0>:f r219.0<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r92.0<1;0>:f r219.4<0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f r45.0<1;1,0>:f r96.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r97.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r98.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r99.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r100.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r101.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r102.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r45.0<1>:f acc0.0<1;1,0>:f r103.0<1;1,0>:f {Compacted,F@7}
(W&~f0.0) jmpi LnextHalf
        sync.nop null {$15.dst}
(W)     add (1|M0) r30.0<1>:ud r30.0<0;1,0>:ud 256:uw
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 15:uw {A@1}
        mul (8|M0) r96.0<1>:f r67.0<1;1,0>:f r224.3<0;1,0>:f {Compacted}
        mul (8|M0) r97.0<1>:f r71.0<1;1,0>:f r224.7<0;1,0>:f {Compacted}
        mul (8|M0) r98.0<1>:f r75.0<1;1,0>:f r225.3<0;1,0>:f {Compacted}
        mul (8|M0) r99.0<1>:f r79.0<1;1,0>:f r225.7<0;1,0>:f {Compacted}
        mul (8|M0) r100.0<1>:f r83.0<1;1,0>:f r226.3<0;1,0>:f {Compacted}
        mul (8|M0) r101.0<1>:f r87.0<1;1,0>:f r226.7<0;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r91.0<1;1,0>:f r227.3<0;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r95.0<1;1,0>:f r227.7<0;1,0>:f {Compacted}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r66.0<1;0>:f r224.2<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r70.0<1;0>:f r224.6<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r74.0<1;0>:f r225.2<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r78.0<1;0>:f r225.6<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r82.0<1;0>:f r226.2<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r86.0<1;0>:f r226.6<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r90.0<1;0>:f r227.2<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r94.0<1;0>:f r227.6<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r65.0<1;0>:f r224.1<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r69.0<1;0>:f r224.5<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r73.0<1;0>:f r225.1<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r77.0<1;0>:f r225.5<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r81.0<1;0>:f r226.1<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r85.0<1;0>:f r226.5<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r89.0<1;0>:f r227.1<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r93.0<1;0>:f r227.5<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r64.0<1;0>:f r224.0<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r68.0<1;0>:f r224.4<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r72.0<1;0>:f r225.0<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r76.0<1;0>:f r225.4<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r80.0<1;0>:f r226.0<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r84.0<1;0>:f r226.4<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r88.0<1;0>:f r227.0<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r92.0<1;0>:f r227.4<0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f r46.0<1;1,0>:f r96.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r97.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r98.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r99.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r100.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r101.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r102.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r46.0<1>:f acc0.0<1;1,0>:f r103.0<1;1,0>:f {Compacted,F@7}
(W&~f0.0) jmpi LnextHalf
        sync.nop null {$6.dst}
(W)     add (1|M0) r31.0<1>:ud r31.0<0;1,0>:ud 256:uw
        mul (8|M0) r96.0<1>:f r67.0<1;1,0>:f r232.3<0;1,0>:f {Compacted}
        mul (8|M0) r97.0<1>:f r71.0<1;1,0>:f r232.7<0;1,0>:f {Compacted}
        mul (8|M0) r98.0<1>:f r75.0<1;1,0>:f r233.3<0;1,0>:f {Compacted}
        mul (8|M0) r99.0<1>:f r79.0<1;1,0>:f r233.7<0;1,0>:f {Compacted}
        mul (8|M0) r100.0<1>:f r83.0<1;1,0>:f r234.3<0;1,0>:f {Compacted}
        mul (8|M0) r101.0<1>:f r87.0<1;1,0>:f r234.7<0;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r91.0<1;1,0>:f r235.3<0;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r95.0<1;1,0>:f r235.7<0;1,0>:f {Compacted}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r66.0<1;0>:f r232.2<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r70.0<1;0>:f r232.6<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r74.0<1;0>:f r233.2<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r78.0<1;0>:f r233.6<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r82.0<1;0>:f r234.2<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r86.0<1;0>:f r234.6<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r90.0<1;0>:f r235.2<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r94.0<1;0>:f r235.6<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r65.0<1;0>:f r232.1<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r69.0<1;0>:f r232.5<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r73.0<1;0>:f r233.1<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r77.0<1;0>:f r233.5<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r81.0<1;0>:f r234.1<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r85.0<1;0>:f r234.5<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r89.0<1;0>:f r235.1<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r93.0<1;0>:f r235.5<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r64.0<1;0>:f r232.0<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r68.0<1;0>:f r232.4<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r72.0<1;0>:f r233.0<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r76.0<1;0>:f r233.4<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r80.0<1;0>:f r234.0<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r84.0<1;0>:f r234.4<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r88.0<1;0>:f r235.0<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r92.0<1;0>:f r235.4<0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f r47.0<1;1,0>:f r96.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r97.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r98.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r99.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r100.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r101.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r102.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r47.0<1>:f acc0.0<1;1,0>:f r103.0<1;1,0>:f {Compacted,F@7}
(W)     jmpi LnextHalf
Lhigh:
// Each match keeps its own sums. Only fetch the next activation when that slot exists.
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 1:uw {A@1}
        mul (8|M0) r96.0<1>:f r67.0<1;1,0>:f r116.3<0;1,0>:f {Compacted}
        mul (8|M0) r97.0<1>:f r71.0<1;1,0>:f r116.7<0;1,0>:f {Compacted}
        mul (8|M0) r98.0<1>:f r75.0<1;1,0>:f r117.3<0;1,0>:f {Compacted}
        mul (8|M0) r99.0<1>:f r79.0<1;1,0>:f r117.7<0;1,0>:f {Compacted}
        mul (8|M0) r100.0<1>:f r83.0<1;1,0>:f r118.3<0;1,0>:f {Compacted}
        mul (8|M0) r101.0<1>:f r87.0<1;1,0>:f r118.7<0;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r91.0<1;1,0>:f r119.3<0;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r95.0<1;1,0>:f r119.7<0;1,0>:f {Compacted}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r66.0<1;0>:f r116.2<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r70.0<1;0>:f r116.6<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r74.0<1;0>:f r117.2<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r78.0<1;0>:f r117.6<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r82.0<1;0>:f r118.2<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r86.0<1;0>:f r118.6<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r90.0<1;0>:f r119.2<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r94.0<1;0>:f r119.6<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r65.0<1;0>:f r116.1<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r69.0<1;0>:f r116.5<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r73.0<1;0>:f r117.1<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r77.0<1;0>:f r117.5<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r81.0<1;0>:f r118.1<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r85.0<1;0>:f r118.5<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r89.0<1;0>:f r119.1<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r93.0<1;0>:f r119.5<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r64.0<1;0>:f r116.0<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r68.0<1;0>:f r116.4<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r72.0<1;0>:f r117.0<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r76.0<1;0>:f r117.4<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r80.0<1;0>:f r118.0<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r84.0<1;0>:f r118.4<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r88.0<1;0>:f r119.0<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r92.0<1;0>:f r119.4<0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f r32.0<1;1,0>:f r96.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r97.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r98.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r99.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r100.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r101.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r102.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r32.0<1>:f acc0.0<1;1,0>:f r103.0<1;1,0>:f {Compacted,F@7}
(W&~f0.0) jmpi LnextHalf
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 2:uw {A@1}
        mul (8|M0) r96.0<1>:f r67.0<1;1,0>:f r124.3<0;1,0>:f {Compacted}
        mul (8|M0) r97.0<1>:f r71.0<1;1,0>:f r124.7<0;1,0>:f {Compacted}
        mul (8|M0) r98.0<1>:f r75.0<1;1,0>:f r125.3<0;1,0>:f {Compacted}
        mul (8|M0) r99.0<1>:f r79.0<1;1,0>:f r125.7<0;1,0>:f {Compacted}
        mul (8|M0) r100.0<1>:f r83.0<1;1,0>:f r126.3<0;1,0>:f {Compacted}
        mul (8|M0) r101.0<1>:f r87.0<1;1,0>:f r126.7<0;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r91.0<1;1,0>:f r127.3<0;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r95.0<1;1,0>:f r127.7<0;1,0>:f {Compacted}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r66.0<1;0>:f r124.2<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r70.0<1;0>:f r124.6<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r74.0<1;0>:f r125.2<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r78.0<1;0>:f r125.6<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r82.0<1;0>:f r126.2<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r86.0<1;0>:f r126.6<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r90.0<1;0>:f r127.2<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r94.0<1;0>:f r127.6<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r65.0<1;0>:f r124.1<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r69.0<1;0>:f r124.5<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r73.0<1;0>:f r125.1<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r77.0<1;0>:f r125.5<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r81.0<1;0>:f r126.1<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r85.0<1;0>:f r126.5<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r89.0<1;0>:f r127.1<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r93.0<1;0>:f r127.5<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r64.0<1;0>:f r124.0<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r68.0<1;0>:f r124.4<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r72.0<1;0>:f r125.0<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r76.0<1;0>:f r125.4<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r80.0<1;0>:f r126.0<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r84.0<1;0>:f r126.4<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r88.0<1;0>:f r127.0<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r92.0<1;0>:f r127.4<0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f r33.0<1;1,0>:f r96.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r97.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r98.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r99.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r100.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r101.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r102.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r33.0<1>:f acc0.0<1;1,0>:f r103.0<1;1,0>:f {Compacted,F@7}
(W&~f0.0) jmpi LnextHalf
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 3:uw {A@1}
        mul (8|M0) r96.0<1>:f r67.0<1;1,0>:f r132.3<0;1,0>:f {Compacted}
        mul (8|M0) r97.0<1>:f r71.0<1;1,0>:f r132.7<0;1,0>:f {Compacted}
        mul (8|M0) r98.0<1>:f r75.0<1;1,0>:f r133.3<0;1,0>:f {Compacted}
        mul (8|M0) r99.0<1>:f r79.0<1;1,0>:f r133.7<0;1,0>:f {Compacted}
        mul (8|M0) r100.0<1>:f r83.0<1;1,0>:f r134.3<0;1,0>:f {Compacted}
        mul (8|M0) r101.0<1>:f r87.0<1;1,0>:f r134.7<0;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r91.0<1;1,0>:f r135.3<0;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r95.0<1;1,0>:f r135.7<0;1,0>:f {Compacted}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r66.0<1;0>:f r132.2<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r70.0<1;0>:f r132.6<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r74.0<1;0>:f r133.2<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r78.0<1;0>:f r133.6<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r82.0<1;0>:f r134.2<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r86.0<1;0>:f r134.6<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r90.0<1;0>:f r135.2<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r94.0<1;0>:f r135.6<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r65.0<1;0>:f r132.1<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r69.0<1;0>:f r132.5<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r73.0<1;0>:f r133.1<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r77.0<1;0>:f r133.5<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r81.0<1;0>:f r134.1<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r85.0<1;0>:f r134.5<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r89.0<1;0>:f r135.1<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r93.0<1;0>:f r135.5<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r64.0<1;0>:f r132.0<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r68.0<1;0>:f r132.4<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r72.0<1;0>:f r133.0<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r76.0<1;0>:f r133.4<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r80.0<1;0>:f r134.0<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r84.0<1;0>:f r134.4<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r88.0<1;0>:f r135.0<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r92.0<1;0>:f r135.4<0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f r34.0<1;1,0>:f r96.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r97.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r98.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r99.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r100.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r101.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r102.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r34.0<1>:f acc0.0<1;1,0>:f r103.0<1;1,0>:f {Compacted,F@7}
(W&~f0.0) jmpi LnextHalf
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 4:uw {A@1}
        mul (8|M0) r96.0<1>:f r67.0<1;1,0>:f r140.3<0;1,0>:f {Compacted}
        mul (8|M0) r97.0<1>:f r71.0<1;1,0>:f r140.7<0;1,0>:f {Compacted}
        mul (8|M0) r98.0<1>:f r75.0<1;1,0>:f r141.3<0;1,0>:f {Compacted}
        mul (8|M0) r99.0<1>:f r79.0<1;1,0>:f r141.7<0;1,0>:f {Compacted}
        mul (8|M0) r100.0<1>:f r83.0<1;1,0>:f r142.3<0;1,0>:f {Compacted}
        mul (8|M0) r101.0<1>:f r87.0<1;1,0>:f r142.7<0;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r91.0<1;1,0>:f r143.3<0;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r95.0<1;1,0>:f r143.7<0;1,0>:f {Compacted}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r66.0<1;0>:f r140.2<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r70.0<1;0>:f r140.6<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r74.0<1;0>:f r141.2<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r78.0<1;0>:f r141.6<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r82.0<1;0>:f r142.2<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r86.0<1;0>:f r142.6<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r90.0<1;0>:f r143.2<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r94.0<1;0>:f r143.6<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r65.0<1;0>:f r140.1<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r69.0<1;0>:f r140.5<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r73.0<1;0>:f r141.1<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r77.0<1;0>:f r141.5<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r81.0<1;0>:f r142.1<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r85.0<1;0>:f r142.5<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r89.0<1;0>:f r143.1<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r93.0<1;0>:f r143.5<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r64.0<1;0>:f r140.0<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r68.0<1;0>:f r140.4<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r72.0<1;0>:f r141.0<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r76.0<1;0>:f r141.4<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r80.0<1;0>:f r142.0<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r84.0<1;0>:f r142.4<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r88.0<1;0>:f r143.0<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r92.0<1;0>:f r143.4<0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f r35.0<1;1,0>:f r96.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r97.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r98.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r99.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r100.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r101.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r102.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r35.0<1>:f acc0.0<1;1,0>:f r103.0<1;1,0>:f {Compacted,F@7}
(W&~f0.0) jmpi LnextHalf
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 5:uw {A@1}
        mul (8|M0) r96.0<1>:f r67.0<1;1,0>:f r148.3<0;1,0>:f {Compacted}
        mul (8|M0) r97.0<1>:f r71.0<1;1,0>:f r148.7<0;1,0>:f {Compacted}
        mul (8|M0) r98.0<1>:f r75.0<1;1,0>:f r149.3<0;1,0>:f {Compacted}
        mul (8|M0) r99.0<1>:f r79.0<1;1,0>:f r149.7<0;1,0>:f {Compacted}
        mul (8|M0) r100.0<1>:f r83.0<1;1,0>:f r150.3<0;1,0>:f {Compacted}
        mul (8|M0) r101.0<1>:f r87.0<1;1,0>:f r150.7<0;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r91.0<1;1,0>:f r151.3<0;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r95.0<1;1,0>:f r151.7<0;1,0>:f {Compacted}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r66.0<1;0>:f r148.2<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r70.0<1;0>:f r148.6<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r74.0<1;0>:f r149.2<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r78.0<1;0>:f r149.6<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r82.0<1;0>:f r150.2<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r86.0<1;0>:f r150.6<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r90.0<1;0>:f r151.2<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r94.0<1;0>:f r151.6<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r65.0<1;0>:f r148.1<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r69.0<1;0>:f r148.5<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r73.0<1;0>:f r149.1<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r77.0<1;0>:f r149.5<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r81.0<1;0>:f r150.1<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r85.0<1;0>:f r150.5<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r89.0<1;0>:f r151.1<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r93.0<1;0>:f r151.5<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r64.0<1;0>:f r148.0<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r68.0<1;0>:f r148.4<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r72.0<1;0>:f r149.0<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r76.0<1;0>:f r149.4<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r80.0<1;0>:f r150.0<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r84.0<1;0>:f r150.4<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r88.0<1;0>:f r151.0<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r92.0<1;0>:f r151.4<0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f r36.0<1;1,0>:f r96.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r97.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r98.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r99.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r100.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r101.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r102.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r36.0<1>:f acc0.0<1;1,0>:f r103.0<1;1,0>:f {Compacted,F@7}
(W&~f0.0) jmpi LnextHalf
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 6:uw {A@1}
        mul (8|M0) r96.0<1>:f r67.0<1;1,0>:f r156.3<0;1,0>:f {Compacted}
        mul (8|M0) r97.0<1>:f r71.0<1;1,0>:f r156.7<0;1,0>:f {Compacted}
        mul (8|M0) r98.0<1>:f r75.0<1;1,0>:f r157.3<0;1,0>:f {Compacted}
        mul (8|M0) r99.0<1>:f r79.0<1;1,0>:f r157.7<0;1,0>:f {Compacted}
        mul (8|M0) r100.0<1>:f r83.0<1;1,0>:f r158.3<0;1,0>:f {Compacted}
        mul (8|M0) r101.0<1>:f r87.0<1;1,0>:f r158.7<0;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r91.0<1;1,0>:f r159.3<0;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r95.0<1;1,0>:f r159.7<0;1,0>:f {Compacted}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r66.0<1;0>:f r156.2<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r70.0<1;0>:f r156.6<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r74.0<1;0>:f r157.2<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r78.0<1;0>:f r157.6<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r82.0<1;0>:f r158.2<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r86.0<1;0>:f r158.6<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r90.0<1;0>:f r159.2<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r94.0<1;0>:f r159.6<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r65.0<1;0>:f r156.1<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r69.0<1;0>:f r156.5<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r73.0<1;0>:f r157.1<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r77.0<1;0>:f r157.5<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r81.0<1;0>:f r158.1<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r85.0<1;0>:f r158.5<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r89.0<1;0>:f r159.1<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r93.0<1;0>:f r159.5<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r64.0<1;0>:f r156.0<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r68.0<1;0>:f r156.4<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r72.0<1;0>:f r157.0<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r76.0<1;0>:f r157.4<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r80.0<1;0>:f r158.0<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r84.0<1;0>:f r158.4<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r88.0<1;0>:f r159.0<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r92.0<1;0>:f r159.4<0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f r37.0<1;1,0>:f r96.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r97.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r98.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r99.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r100.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r101.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r102.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r37.0<1>:f acc0.0<1;1,0>:f r103.0<1;1,0>:f {Compacted,F@7}
(W&~f0.0) jmpi LnextHalf
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 7:uw {A@1}
        mul (8|M0) r96.0<1>:f r67.0<1;1,0>:f r164.3<0;1,0>:f {Compacted}
        mul (8|M0) r97.0<1>:f r71.0<1;1,0>:f r164.7<0;1,0>:f {Compacted}
        mul (8|M0) r98.0<1>:f r75.0<1;1,0>:f r165.3<0;1,0>:f {Compacted}
        mul (8|M0) r99.0<1>:f r79.0<1;1,0>:f r165.7<0;1,0>:f {Compacted}
        mul (8|M0) r100.0<1>:f r83.0<1;1,0>:f r166.3<0;1,0>:f {Compacted}
        mul (8|M0) r101.0<1>:f r87.0<1;1,0>:f r166.7<0;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r91.0<1;1,0>:f r167.3<0;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r95.0<1;1,0>:f r167.7<0;1,0>:f {Compacted}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r66.0<1;0>:f r164.2<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r70.0<1;0>:f r164.6<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r74.0<1;0>:f r165.2<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r78.0<1;0>:f r165.6<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r82.0<1;0>:f r166.2<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r86.0<1;0>:f r166.6<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r90.0<1;0>:f r167.2<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r94.0<1;0>:f r167.6<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r65.0<1;0>:f r164.1<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r69.0<1;0>:f r164.5<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r73.0<1;0>:f r165.1<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r77.0<1;0>:f r165.5<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r81.0<1;0>:f r166.1<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r85.0<1;0>:f r166.5<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r89.0<1;0>:f r167.1<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r93.0<1;0>:f r167.5<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r64.0<1;0>:f r164.0<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r68.0<1;0>:f r164.4<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r72.0<1;0>:f r165.0<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r76.0<1;0>:f r165.4<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r80.0<1;0>:f r166.0<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r84.0<1;0>:f r166.4<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r88.0<1;0>:f r167.0<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r92.0<1;0>:f r167.4<0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f r38.0<1;1,0>:f r96.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r97.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r98.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r99.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r100.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r101.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r102.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r38.0<1>:f acc0.0<1;1,0>:f r103.0<1;1,0>:f {Compacted,F@7}
(W&~f0.0) jmpi LnextHalf
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 8:uw {A@1}
        mul (8|M0) r96.0<1>:f r67.0<1;1,0>:f r172.3<0;1,0>:f {Compacted}
        mul (8|M0) r97.0<1>:f r71.0<1;1,0>:f r172.7<0;1,0>:f {Compacted}
        mul (8|M0) r98.0<1>:f r75.0<1;1,0>:f r173.3<0;1,0>:f {Compacted}
        mul (8|M0) r99.0<1>:f r79.0<1;1,0>:f r173.7<0;1,0>:f {Compacted}
        mul (8|M0) r100.0<1>:f r83.0<1;1,0>:f r174.3<0;1,0>:f {Compacted}
        mul (8|M0) r101.0<1>:f r87.0<1;1,0>:f r174.7<0;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r91.0<1;1,0>:f r175.3<0;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r95.0<1;1,0>:f r175.7<0;1,0>:f {Compacted}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r66.0<1;0>:f r172.2<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r70.0<1;0>:f r172.6<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r74.0<1;0>:f r173.2<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r78.0<1;0>:f r173.6<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r82.0<1;0>:f r174.2<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r86.0<1;0>:f r174.6<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r90.0<1;0>:f r175.2<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r94.0<1;0>:f r175.6<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r65.0<1;0>:f r172.1<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r69.0<1;0>:f r172.5<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r73.0<1;0>:f r173.1<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r77.0<1;0>:f r173.5<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r81.0<1;0>:f r174.1<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r85.0<1;0>:f r174.5<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r89.0<1;0>:f r175.1<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r93.0<1;0>:f r175.5<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r64.0<1;0>:f r172.0<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r68.0<1;0>:f r172.4<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r72.0<1;0>:f r173.0<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r76.0<1;0>:f r173.4<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r80.0<1;0>:f r174.0<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r84.0<1;0>:f r174.4<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r88.0<1;0>:f r175.0<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r92.0<1;0>:f r175.4<0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f r39.0<1;1,0>:f r96.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r97.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r98.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r99.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r100.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r101.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r102.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r39.0<1>:f acc0.0<1;1,0>:f r103.0<1;1,0>:f {Compacted,F@7}
(W&~f0.0) jmpi LnextHalf
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 9:uw {A@1}
        mul (8|M0) r96.0<1>:f r67.0<1;1,0>:f r180.3<0;1,0>:f {Compacted}
        mul (8|M0) r97.0<1>:f r71.0<1;1,0>:f r180.7<0;1,0>:f {Compacted}
        mul (8|M0) r98.0<1>:f r75.0<1;1,0>:f r181.3<0;1,0>:f {Compacted}
        mul (8|M0) r99.0<1>:f r79.0<1;1,0>:f r181.7<0;1,0>:f {Compacted}
        mul (8|M0) r100.0<1>:f r83.0<1;1,0>:f r182.3<0;1,0>:f {Compacted}
        mul (8|M0) r101.0<1>:f r87.0<1;1,0>:f r182.7<0;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r91.0<1;1,0>:f r183.3<0;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r95.0<1;1,0>:f r183.7<0;1,0>:f {Compacted}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r66.0<1;0>:f r180.2<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r70.0<1;0>:f r180.6<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r74.0<1;0>:f r181.2<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r78.0<1;0>:f r181.6<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r82.0<1;0>:f r182.2<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r86.0<1;0>:f r182.6<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r90.0<1;0>:f r183.2<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r94.0<1;0>:f r183.6<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r65.0<1;0>:f r180.1<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r69.0<1;0>:f r180.5<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r73.0<1;0>:f r181.1<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r77.0<1;0>:f r181.5<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r81.0<1;0>:f r182.1<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r85.0<1;0>:f r182.5<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r89.0<1;0>:f r183.1<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r93.0<1;0>:f r183.5<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r64.0<1;0>:f r180.0<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r68.0<1;0>:f r180.4<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r72.0<1;0>:f r181.0<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r76.0<1;0>:f r181.4<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r80.0<1;0>:f r182.0<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r84.0<1;0>:f r182.4<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r88.0<1;0>:f r183.0<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r92.0<1;0>:f r183.4<0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f r40.0<1;1,0>:f r96.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r97.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r98.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r99.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r100.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r101.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r102.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r40.0<1>:f acc0.0<1;1,0>:f r103.0<1;1,0>:f {Compacted,F@7}
(W&~f0.0) jmpi LnextHalf
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 10:uw {A@1}
        mul (8|M0) r96.0<1>:f r67.0<1;1,0>:f r188.3<0;1,0>:f {Compacted}
        mul (8|M0) r97.0<1>:f r71.0<1;1,0>:f r188.7<0;1,0>:f {Compacted}
        mul (8|M0) r98.0<1>:f r75.0<1;1,0>:f r189.3<0;1,0>:f {Compacted}
        mul (8|M0) r99.0<1>:f r79.0<1;1,0>:f r189.7<0;1,0>:f {Compacted}
        mul (8|M0) r100.0<1>:f r83.0<1;1,0>:f r190.3<0;1,0>:f {Compacted}
        mul (8|M0) r101.0<1>:f r87.0<1;1,0>:f r190.7<0;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r91.0<1;1,0>:f r191.3<0;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r95.0<1;1,0>:f r191.7<0;1,0>:f {Compacted}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r66.0<1;0>:f r188.2<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r70.0<1;0>:f r188.6<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r74.0<1;0>:f r189.2<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r78.0<1;0>:f r189.6<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r82.0<1;0>:f r190.2<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r86.0<1;0>:f r190.6<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r90.0<1;0>:f r191.2<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r94.0<1;0>:f r191.6<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r65.0<1;0>:f r188.1<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r69.0<1;0>:f r188.5<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r73.0<1;0>:f r189.1<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r77.0<1;0>:f r189.5<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r81.0<1;0>:f r190.1<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r85.0<1;0>:f r190.5<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r89.0<1;0>:f r191.1<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r93.0<1;0>:f r191.5<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r64.0<1;0>:f r188.0<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r68.0<1;0>:f r188.4<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r72.0<1;0>:f r189.0<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r76.0<1;0>:f r189.4<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r80.0<1;0>:f r190.0<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r84.0<1;0>:f r190.4<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r88.0<1;0>:f r191.0<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r92.0<1;0>:f r191.4<0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f r41.0<1;1,0>:f r96.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r97.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r98.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r99.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r100.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r101.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r102.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r41.0<1>:f acc0.0<1;1,0>:f r103.0<1;1,0>:f {Compacted,F@7}
(W&~f0.0) jmpi LnextHalf
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 11:uw {A@1}
        mul (8|M0) r96.0<1>:f r67.0<1;1,0>:f r196.3<0;1,0>:f {Compacted}
        mul (8|M0) r97.0<1>:f r71.0<1;1,0>:f r196.7<0;1,0>:f {Compacted}
        mul (8|M0) r98.0<1>:f r75.0<1;1,0>:f r197.3<0;1,0>:f {Compacted}
        mul (8|M0) r99.0<1>:f r79.0<1;1,0>:f r197.7<0;1,0>:f {Compacted}
        mul (8|M0) r100.0<1>:f r83.0<1;1,0>:f r198.3<0;1,0>:f {Compacted}
        mul (8|M0) r101.0<1>:f r87.0<1;1,0>:f r198.7<0;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r91.0<1;1,0>:f r199.3<0;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r95.0<1;1,0>:f r199.7<0;1,0>:f {Compacted}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r66.0<1;0>:f r196.2<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r70.0<1;0>:f r196.6<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r74.0<1;0>:f r197.2<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r78.0<1;0>:f r197.6<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r82.0<1;0>:f r198.2<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r86.0<1;0>:f r198.6<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r90.0<1;0>:f r199.2<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r94.0<1;0>:f r199.6<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r65.0<1;0>:f r196.1<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r69.0<1;0>:f r196.5<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r73.0<1;0>:f r197.1<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r77.0<1;0>:f r197.5<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r81.0<1;0>:f r198.1<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r85.0<1;0>:f r198.5<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r89.0<1;0>:f r199.1<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r93.0<1;0>:f r199.5<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r64.0<1;0>:f r196.0<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r68.0<1;0>:f r196.4<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r72.0<1;0>:f r197.0<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r76.0<1;0>:f r197.4<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r80.0<1;0>:f r198.0<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r84.0<1;0>:f r198.4<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r88.0<1;0>:f r199.0<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r92.0<1;0>:f r199.4<0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f r42.0<1;1,0>:f r96.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r97.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r98.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r99.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r100.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r101.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r102.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r42.0<1>:f acc0.0<1;1,0>:f r103.0<1;1,0>:f {Compacted,F@7}
(W&~f0.0) jmpi LnextHalf
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 12:uw {A@1}
        mul (8|M0) r96.0<1>:f r67.0<1;1,0>:f r204.3<0;1,0>:f {Compacted}
        mul (8|M0) r97.0<1>:f r71.0<1;1,0>:f r204.7<0;1,0>:f {Compacted}
        mul (8|M0) r98.0<1>:f r75.0<1;1,0>:f r205.3<0;1,0>:f {Compacted}
        mul (8|M0) r99.0<1>:f r79.0<1;1,0>:f r205.7<0;1,0>:f {Compacted}
        mul (8|M0) r100.0<1>:f r83.0<1;1,0>:f r206.3<0;1,0>:f {Compacted}
        mul (8|M0) r101.0<1>:f r87.0<1;1,0>:f r206.7<0;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r91.0<1;1,0>:f r207.3<0;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r95.0<1;1,0>:f r207.7<0;1,0>:f {Compacted}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r66.0<1;0>:f r204.2<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r70.0<1;0>:f r204.6<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r74.0<1;0>:f r205.2<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r78.0<1;0>:f r205.6<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r82.0<1;0>:f r206.2<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r86.0<1;0>:f r206.6<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r90.0<1;0>:f r207.2<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r94.0<1;0>:f r207.6<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r65.0<1;0>:f r204.1<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r69.0<1;0>:f r204.5<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r73.0<1;0>:f r205.1<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r77.0<1;0>:f r205.5<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r81.0<1;0>:f r206.1<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r85.0<1;0>:f r206.5<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r89.0<1;0>:f r207.1<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r93.0<1;0>:f r207.5<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r64.0<1;0>:f r204.0<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r68.0<1;0>:f r204.4<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r72.0<1;0>:f r205.0<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r76.0<1;0>:f r205.4<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r80.0<1;0>:f r206.0<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r84.0<1;0>:f r206.4<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r88.0<1;0>:f r207.0<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r92.0<1;0>:f r207.4<0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f r43.0<1;1,0>:f r96.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r97.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r98.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r99.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r100.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r101.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r102.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r43.0<1>:f acc0.0<1;1,0>:f r103.0<1;1,0>:f {Compacted,F@7}
(W&~f0.0) jmpi LnextHalf
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 13:uw {A@1}
        mul (8|M0) r96.0<1>:f r67.0<1;1,0>:f r212.3<0;1,0>:f {Compacted}
        mul (8|M0) r97.0<1>:f r71.0<1;1,0>:f r212.7<0;1,0>:f {Compacted}
        mul (8|M0) r98.0<1>:f r75.0<1;1,0>:f r213.3<0;1,0>:f {Compacted}
        mul (8|M0) r99.0<1>:f r79.0<1;1,0>:f r213.7<0;1,0>:f {Compacted}
        mul (8|M0) r100.0<1>:f r83.0<1;1,0>:f r214.3<0;1,0>:f {Compacted}
        mul (8|M0) r101.0<1>:f r87.0<1;1,0>:f r214.7<0;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r91.0<1;1,0>:f r215.3<0;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r95.0<1;1,0>:f r215.7<0;1,0>:f {Compacted}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r66.0<1;0>:f r212.2<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r70.0<1;0>:f r212.6<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r74.0<1;0>:f r213.2<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r78.0<1;0>:f r213.6<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r82.0<1;0>:f r214.2<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r86.0<1;0>:f r214.6<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r90.0<1;0>:f r215.2<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r94.0<1;0>:f r215.6<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r65.0<1;0>:f r212.1<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r69.0<1;0>:f r212.5<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r73.0<1;0>:f r213.1<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r77.0<1;0>:f r213.5<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r81.0<1;0>:f r214.1<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r85.0<1;0>:f r214.5<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r89.0<1;0>:f r215.1<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r93.0<1;0>:f r215.5<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r64.0<1;0>:f r212.0<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r68.0<1;0>:f r212.4<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r72.0<1;0>:f r213.0<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r76.0<1;0>:f r213.4<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r80.0<1;0>:f r214.0<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r84.0<1;0>:f r214.4<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r88.0<1;0>:f r215.0<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r92.0<1;0>:f r215.4<0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f r44.0<1;1,0>:f r96.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r97.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r98.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r99.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r100.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r101.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r102.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r44.0<1>:f acc0.0<1;1,0>:f r103.0<1;1,0>:f {Compacted,F@7}
(W&~f0.0) jmpi LnextHalf
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 14:uw {A@1}
        mul (8|M0) r96.0<1>:f r67.0<1;1,0>:f r220.3<0;1,0>:f {Compacted}
        mul (8|M0) r97.0<1>:f r71.0<1;1,0>:f r220.7<0;1,0>:f {Compacted}
        mul (8|M0) r98.0<1>:f r75.0<1;1,0>:f r221.3<0;1,0>:f {Compacted}
        mul (8|M0) r99.0<1>:f r79.0<1;1,0>:f r221.7<0;1,0>:f {Compacted}
        mul (8|M0) r100.0<1>:f r83.0<1;1,0>:f r222.3<0;1,0>:f {Compacted}
        mul (8|M0) r101.0<1>:f r87.0<1;1,0>:f r222.7<0;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r91.0<1;1,0>:f r223.3<0;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r95.0<1;1,0>:f r223.7<0;1,0>:f {Compacted}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r66.0<1;0>:f r220.2<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r70.0<1;0>:f r220.6<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r74.0<1;0>:f r221.2<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r78.0<1;0>:f r221.6<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r82.0<1;0>:f r222.2<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r86.0<1;0>:f r222.6<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r90.0<1;0>:f r223.2<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r94.0<1;0>:f r223.6<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r65.0<1;0>:f r220.1<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r69.0<1;0>:f r220.5<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r73.0<1;0>:f r221.1<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r77.0<1;0>:f r221.5<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r81.0<1;0>:f r222.1<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r85.0<1;0>:f r222.5<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r89.0<1;0>:f r223.1<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r93.0<1;0>:f r223.5<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r64.0<1;0>:f r220.0<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r68.0<1;0>:f r220.4<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r72.0<1;0>:f r221.0<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r76.0<1;0>:f r221.4<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r80.0<1;0>:f r222.0<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r84.0<1;0>:f r222.4<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r88.0<1;0>:f r223.0<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r92.0<1;0>:f r223.4<0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f r45.0<1;1,0>:f r96.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r97.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r98.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r99.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r100.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r101.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r102.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r45.0<1>:f acc0.0<1;1,0>:f r103.0<1;1,0>:f {Compacted,F@7}
(W&~f0.0) jmpi LnextHalf
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 15:uw {A@1}
        mul (8|M0) r96.0<1>:f r67.0<1;1,0>:f r228.3<0;1,0>:f {Compacted}
        mul (8|M0) r97.0<1>:f r71.0<1;1,0>:f r228.7<0;1,0>:f {Compacted}
        mul (8|M0) r98.0<1>:f r75.0<1;1,0>:f r229.3<0;1,0>:f {Compacted}
        mul (8|M0) r99.0<1>:f r79.0<1;1,0>:f r229.7<0;1,0>:f {Compacted}
        mul (8|M0) r100.0<1>:f r83.0<1;1,0>:f r230.3<0;1,0>:f {Compacted}
        mul (8|M0) r101.0<1>:f r87.0<1;1,0>:f r230.7<0;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r91.0<1;1,0>:f r231.3<0;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r95.0<1;1,0>:f r231.7<0;1,0>:f {Compacted}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r66.0<1;0>:f r228.2<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r70.0<1;0>:f r228.6<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r74.0<1;0>:f r229.2<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r78.0<1;0>:f r229.6<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r82.0<1;0>:f r230.2<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r86.0<1;0>:f r230.6<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r90.0<1;0>:f r231.2<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r94.0<1;0>:f r231.6<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r65.0<1;0>:f r228.1<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r69.0<1;0>:f r228.5<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r73.0<1;0>:f r229.1<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r77.0<1;0>:f r229.5<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r81.0<1;0>:f r230.1<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r85.0<1;0>:f r230.5<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r89.0<1;0>:f r231.1<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r93.0<1;0>:f r231.5<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r64.0<1;0>:f r228.0<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r68.0<1;0>:f r228.4<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r72.0<1;0>:f r229.0<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r76.0<1;0>:f r229.4<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r80.0<1;0>:f r230.0<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r84.0<1;0>:f r230.4<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r88.0<1;0>:f r231.0<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r92.0<1;0>:f r231.4<0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f r46.0<1;1,0>:f r96.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r97.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r98.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r99.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r100.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r101.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r102.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r46.0<1>:f acc0.0<1;1,0>:f r103.0<1;1,0>:f {Compacted,F@7}
(W&~f0.0) jmpi LnextHalf
        mul (8|M0) r96.0<1>:f r67.0<1;1,0>:f r236.3<0;1,0>:f {Compacted}
        mul (8|M0) r97.0<1>:f r71.0<1;1,0>:f r236.7<0;1,0>:f {Compacted}
        mul (8|M0) r98.0<1>:f r75.0<1;1,0>:f r237.3<0;1,0>:f {Compacted}
        mul (8|M0) r99.0<1>:f r79.0<1;1,0>:f r237.7<0;1,0>:f {Compacted}
        mul (8|M0) r100.0<1>:f r83.0<1;1,0>:f r238.3<0;1,0>:f {Compacted}
        mul (8|M0) r101.0<1>:f r87.0<1;1,0>:f r238.7<0;1,0>:f {Compacted}
        mul (8|M0) r102.0<1>:f r91.0<1;1,0>:f r239.3<0;1,0>:f {Compacted}
        mul (8|M0) r103.0<1>:f r95.0<1;1,0>:f r239.7<0;1,0>:f {Compacted}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r66.0<1;0>:f r236.2<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r70.0<1;0>:f r236.6<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r74.0<1;0>:f r237.2<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r78.0<1;0>:f r237.6<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r82.0<1;0>:f r238.2<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r86.0<1;0>:f r238.6<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r90.0<1;0>:f r239.2<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r94.0<1;0>:f r239.6<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r65.0<1;0>:f r236.1<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r69.0<1;0>:f r236.5<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r73.0<1;0>:f r237.1<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r77.0<1;0>:f r237.5<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r81.0<1;0>:f r238.1<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r85.0<1;0>:f r238.5<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r89.0<1;0>:f r239.1<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r93.0<1;0>:f r239.5<0>:f {Compacted,F@7}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r64.0<1;0>:f r236.0<0>:f {Compacted,F@7}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r68.0<1;0>:f r236.4<0>:f {Compacted,F@7}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r72.0<1;0>:f r237.0<0>:f {Compacted,F@7}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r76.0<1;0>:f r237.4<0>:f {Compacted,F@7}
        mad (8|M0) r100.0<1>:f r100.0<1;0>:f r80.0<1;0>:f r238.0<0>:f {Compacted,F@7}
        mad (8|M0) r101.0<1>:f r101.0<1;0>:f r84.0<1;0>:f r238.4<0>:f {Compacted,F@7}
        mad (8|M0) r102.0<1>:f r102.0<1;0>:f r88.0<1;0>:f r239.0<0>:f {Compacted,F@7}
        mad (8|M0) r103.0<1>:f r103.0<1;0>:f r92.0<1;0>:f r239.4<0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f r47.0<1;1,0>:f r96.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r97.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r98.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r99.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r100.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r101.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r102.0<1;1,0>:f {Compacted,F@7}
        add (8|M0) r47.0<1>:f acc0.0<1;1,0>:f r103.0<1;1,0>:f {Compacted,F@7}
LnextHalf:
(W)     add (1|M0) r3.5<1>:ud r3.5<0;1,0>:ud 1:uw
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r3.5<0;1,0>:ud 8:uw {I@1}
(W&f0.0) jmpi Lhalf
(W)     add (1|M0) r10.0<1>:ud r10.0<0;1,0>:ud 1152:uw
(W)     add (1|M0) (ne)f0.0 r3.4<1>:d r3.4<0;1,0>:d -1:w {I@1}
(W&f0.0) jmpi Lblock
        sync.nop null {A@1}
// Each active slot receives the eight adjacent FP32 rows from this SIMD8 subgroup.
(W)     mov (1|M0) r16.0<1>:ud r8.0<0;1,0>:ud {A@1}
(W)     send.ugm (1|M0) null r16 r32:1 a0.3 0x2200C504 {ExBSO,A@1,$2}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 1:uw {A@1}
(W&~f0.0) jmpi Ldone
(W)     mov (1|M0) r17.0<1>:ud r8.1<0;1,0>:ud {A@1}
(W)     send.ugm (1|M0) null r17 r33:1 a0.3 0x2200C504 {ExBSO,A@1,$3}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 2:uw {A@1}
(W&~f0.0) jmpi Ldone
(W)     mov (1|M0) r18.0<1>:ud r8.2<0;1,0>:ud {A@1}
(W)     send.ugm (1|M0) null r18 r34:1 a0.3 0x2200C504 {ExBSO,A@1,$4}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 3:uw {A@1}
(W&~f0.0) jmpi Ldone
(W)     mov (1|M0) r19.0<1>:ud r8.3<0;1,0>:ud {A@1}
(W)     send.ugm (1|M0) null r19 r35:1 a0.3 0x2200C504 {ExBSO,A@1,$5}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 4:uw {A@1}
(W&~f0.0) jmpi Ldone
(W)     mov (1|M0) r20.0<1>:ud r8.4<0;1,0>:ud {A@1}
(W)     send.ugm (1|M0) null r20 r36:1 a0.3 0x2200C504 {ExBSO,A@1,$6}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 5:uw {A@1}
(W&~f0.0) jmpi Ldone
(W)     mov (1|M0) r21.0<1>:ud r8.5<0;1,0>:ud {A@1}
(W)     send.ugm (1|M0) null r21 r37:1 a0.3 0x2200C504 {ExBSO,A@1,$7}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 6:uw {A@1}
(W&~f0.0) jmpi Ldone
(W)     mov (1|M0) r22.0<1>:ud r8.6<0;1,0>:ud {A@1}
(W)     send.ugm (1|M0) null r22 r38:1 a0.3 0x2200C504 {ExBSO,A@1,$8}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 7:uw {A@1}
(W&~f0.0) jmpi Ldone
(W)     mov (1|M0) r23.0<1>:ud r8.7<0;1,0>:ud {A@1}
(W)     send.ugm (1|M0) null r23 r39:1 a0.3 0x2200C504 {ExBSO,A@1,$9}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 8:uw {A@1}
(W&~f0.0) jmpi Ldone
(W)     mov (1|M0) r24.0<1>:ud r9.0<0;1,0>:ud {A@1}
(W)     send.ugm (1|M0) null r24 r40:1 a0.3 0x2200C504 {ExBSO,A@1,$10}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 9:uw {A@1}
(W&~f0.0) jmpi Ldone
(W)     mov (1|M0) r25.0<1>:ud r9.1<0;1,0>:ud {A@1}
(W)     send.ugm (1|M0) null r25 r41:1 a0.3 0x2200C504 {ExBSO,A@1,$11}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 10:uw {A@1}
(W&~f0.0) jmpi Ldone
(W)     mov (1|M0) r26.0<1>:ud r9.2<0;1,0>:ud {A@1}
(W)     send.ugm (1|M0) null r26 r42:1 a0.3 0x2200C504 {ExBSO,A@1,$12}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 11:uw {A@1}
(W&~f0.0) jmpi Ldone
(W)     mov (1|M0) r27.0<1>:ud r9.3<0;1,0>:ud {A@1}
(W)     send.ugm (1|M0) null r27 r43:1 a0.3 0x2200C504 {ExBSO,A@1,$13}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 12:uw {A@1}
(W&~f0.0) jmpi Ldone
(W)     mov (1|M0) r28.0<1>:ud r9.4<0;1,0>:ud {A@1}
(W)     send.ugm (1|M0) null r28 r44:1 a0.3 0x2200C504 {ExBSO,A@1,$14}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 13:uw {A@1}
(W&~f0.0) jmpi Ldone
(W)     mov (1|M0) r29.0<1>:ud r9.5<0;1,0>:ud {A@1}
(W)     send.ugm (1|M0) null r29 r45:1 a0.3 0x2200C504 {ExBSO,A@1,$15}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 14:uw {A@1}
(W&~f0.0) jmpi Ldone
(W)     mov (1|M0) r30.0<1>:ud r9.6<0;1,0>:ud {A@1}
(W)     send.ugm (1|M0) null r30 r46:1 a0.3 0x2200C504 {ExBSO,A@1,$2}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 15:uw {A@1}
(W&~f0.0) jmpi Ldone
(W)     mov (1|M0) r31.0<1>:ud r9.7<0;1,0>:ud {A@1}
(W)     send.ugm (1|M0) null r31 r47:1 a0.3 0x2200C504 {ExBSO,A@1,$3}
Ldone:
(W)     send.gtwy (1|M0) null r240 null:0 0x0 0x02000010 {EOT,A@1}
