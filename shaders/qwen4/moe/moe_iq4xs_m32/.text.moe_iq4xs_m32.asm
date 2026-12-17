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
(W)     mov (1|M0) a0.3<1>:ud r2.5<0;1,0>:ud {$0.dst}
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
(W)     mov (4|M0) a0.0<1>:ud r2.2<1;1,0>:ud {A@1}
(W)     mov (1|M0) a0.4<1>:ud r2.6<0;1,0>:ud
(W)     shl (1|M0) r3.2<1>:ud r0.1<0;1,0>:ud 2:w
(W)     add (1|M0) r3.2<1>:ud r0.8<0;1,0>:ub r3.2<0;1,0>:ud {A@1}
(W)     shl (1|M0) r3.3<1>:ud r3.2<0;1,0>:ud 5:w {A@1}
(W)     shr (8|M0) r6.0<1>:ud r4.0<1;1,0>:ud 3:w {A@1}
(W)     shl (8|M0) r6.0<1>:ud r6.0<1;1,0>:ud 13:w {A@1}
(W)     shl (8|M0) r8.0<1>:ud r4.0<1;1,0>:ud 11:w {A@1}
(W)     add (8|M0) r8.0<1>:ud r8.0<1;1,0>:ud r3.3<0;1,0>:ud {A@1}
(W)     shr (8|M0) r7.0<1>:ud r5.0<1;1,0>:ud 3:w {A@1}
(W)     shl (8|M0) r7.0<1>:ud r7.0<1;1,0>:ud 13:w {A@1}
(W)     shl (8|M0) r9.0<1>:ud r5.0<1;1,0>:ud 11:w {A@1}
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
// One 32-row strip per group. Logical SIMD8 lane l builds pair subgroup*8+l+32*j.
// Each pair occupies adjacent FP32 words at stride two across lanes in the SLM table.
(W)     shl (1|M0) r10.0<1>:ud r0.8<0;1,0>:ub 3:w
(W)     add (8|M0) r1.0<1>:uw r1.0<1;1,0>:uw r10.0<0;1,0>:uw {A@1}
(W)     mov (1|M0) r32.0<1>:ud 0xBFAD9881:ud
(W)     mov (1|M0) r32.1<1>:ud 0xF6EADDCF:ud
(W)     mov (1|M0) r32.2<1>:ud 0x26190D01:ud
(W)     mov (1|M0) r32.3<1>:ud 0x71594535:ud
(W)     mov (8|M0) r33.0<1>:d r32.0<1;1,0>:b {A@1}
(W)     mov (8|M0) r34.0<1>:d r32.8<1;1,0>:b {A@1}
(W)     mov (8|M0) r35.0<1>:f r33.0<1;1,0>:d {A@1}
(W)     mov (8|M0) r36.0<1>:f r34.0<1;1,0>:d {I@2}
(W)     shl (8|M0) r37.0<1>:ud r1.0<1;1,0>:uw 3:w
(W)     cmp (8|M0) (ge)f0.1 null<1>:uw r1.0<1;1,0>:uw 16:uw
(W)     and (8|M0) (ne)f0.0 null<1>:uw r1.0<1;1,0>:uw 8:uw
(f0.0)  sel (8|M0) r39.0<1>:f r36.0<1;1,0>:f r35.0<1;1,0>:f {A@1}
(W)     add (8|M0) r40.0<1>:ud r37.0<1;1,0>:ud 0:ud
(W)     mov (8|M0) r48.0<1>:f r39.0<1;1,0>:f {A@1}
(f0.1)  sel (8|M0) r49.0<1>:f r35.1<0;1,0>:f r35.0<0;1,0>:f {A@1}
(W)     send.slm (8|M0) null r40 r48:2 0x0 0x02001504 {A@1,$7} // store.slm.d32x2.a32
(W)     add (8|M0) r41.0<1>:ud r37.0<1;1,0>:ud 256:ud
(W)     mov (8|M0) r50.0<1>:f r39.0<1;1,0>:f {A@1}
(f0.1)  sel (8|M0) r51.0<1>:f r35.3<0;1,0>:f r35.2<0;1,0>:f {A@1}
(W)     send.slm (8|M0) null r41 r50:2 0x0 0x02001504 {A@1,$8} // store.slm.d32x2.a32
(W)     add (8|M0) r42.0<1>:ud r37.0<1;1,0>:ud 512:ud
(W)     mov (8|M0) r52.0<1>:f r39.0<1;1,0>:f {A@1}
(f0.1)  sel (8|M0) r53.0<1>:f r35.5<0;1,0>:f r35.4<0;1,0>:f {A@1}
(W)     send.slm (8|M0) null r42 r52:2 0x0 0x02001504 {A@1,$9} // store.slm.d32x2.a32
(W)     add (8|M0) r43.0<1>:ud r37.0<1;1,0>:ud 768:ud
(W)     mov (8|M0) r54.0<1>:f r39.0<1;1,0>:f {A@1}
(f0.1)  sel (8|M0) r55.0<1>:f r35.7<0;1,0>:f r35.6<0;1,0>:f {A@1}
(W)     send.slm (8|M0) null r43 r54:2 0x0 0x02001504 {A@1,$10} // store.slm.d32x2.a32
(W)     add (8|M0) r44.0<1>:ud r37.0<1;1,0>:ud 1024:ud
(W)     mov (8|M0) r56.0<1>:f r39.0<1;1,0>:f {A@1}
(f0.1)  sel (8|M0) r57.0<1>:f r36.1<0;1,0>:f r36.0<0;1,0>:f {A@1}
(W)     send.slm (8|M0) null r44 r56:2 0x0 0x02001504 {A@1,$11} // store.slm.d32x2.a32
(W)     add (8|M0) r45.0<1>:ud r37.0<1;1,0>:ud 1280:ud
(W)     mov (8|M0) r58.0<1>:f r39.0<1;1,0>:f {A@1}
(f0.1)  sel (8|M0) r59.0<1>:f r36.3<0;1,0>:f r36.2<0;1,0>:f {A@1}
(W)     send.slm (8|M0) null r45 r58:2 0x0 0x02001504 {A@1,$12} // store.slm.d32x2.a32
(W)     add (8|M0) r46.0<1>:ud r37.0<1;1,0>:ud 1536:ud
(W)     mov (8|M0) r60.0<1>:f r39.0<1;1,0>:f {A@1}
(f0.1)  sel (8|M0) r61.0<1>:f r36.5<0;1,0>:f r36.4<0;1,0>:f {A@1}
(W)     send.slm (8|M0) null r46 r60:2 0x0 0x02001504 {A@1,$13} // store.slm.d32x2.a32
(W)     add (8|M0) r47.0<1>:ud r37.0<1;1,0>:ud 1792:ud
(W)     mov (8|M0) r62.0<1>:f r39.0<1;1,0>:f {A@1}
(f0.1)  sel (8|M0) r63.0<1>:f r36.7<0;1,0>:f r36.6<0;1,0>:f {A@1}
(W)     send.slm (8|M0) null r47 r62:2 0x0 0x02001504 {A@1,$14} // store.slm.d32x2.a32
(W)     sync.allrd ($7,$8,$9,$10,$11,$12,$13,$14)
(W)     send.slm (1|M0)          r70       r240     null:0  0x0            0x0210001F           {$5} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r71.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r71.10<1>:ub   r240.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r70.0<1;1,0>:ud                   {$5.dst}
(W)     send.gtwy (1|M0)         null     r71      null:0  0x0            0x02000004           {A@2,$6} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
// Each strip has eight 4352-byte blocks. Four 64-byte headers precede the paired panels.
(W)     shl (1|M0) r10.0<1>:ud r3.0<0;1,0>:ud 4:w
(W)     add (1|M0) r10.0<1>:ud r10.0<0;1,0>:ud r0.1<0;1,0>:ud {A@1}
(W)     mul (1|M0) r10.0<1>:ud r10.0<0;1,0>:ud 34816:uw {A@1}
(W)     shl (1|M0) r3.4<1>:ud r0.8<0;1,0>:ub 6:w
(W)     add (1|M0) r10.0<1>:ud r10.0<0;1,0>:ud r3.4<0;1,0>:ud {A@1}
(W)     mul (1|M0) r3.4<1>:ud r3.4<0;1,0>:ud 3:uw {A@1}
(W)     add (1|M0) r3.4<1>:ud r3.4<0;1,0>:ud 256:uw {A@1}
(W)     mov (1|M0) r3.5<1>:ud 8:uw
(W)     mov (1|M0) r3.7<1>:f 0.0:f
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
        mov (8|M0) r48.0<1>:f 0.0:f
        mov (8|M0) r49.0<1>:f 0.0:f
        mov (8|M0) r50.0<1>:f 0.0:f
        mov (8|M0) r51.0<1>:f 0.0:f
        mov (8|M0) r52.0<1>:f 0.0:f
        mov (8|M0) r53.0<1>:f 0.0:f
        mov (8|M0) r54.0<1>:f 0.0:f
        mov (8|M0) r55.0<1>:f 0.0:f
        mov (8|M0) r56.0<1>:f 0.0:f
        mov (8|M0) r57.0<1>:f 0.0:f
        mov (8|M0) r58.0<1>:f 0.0:f
        mov (8|M0) r59.0<1>:f 0.0:f
        mov (8|M0) r60.0<1>:f 0.0:f
        mov (8|M0) r61.0<1>:f 0.0:f
        mov (8|M0) r62.0<1>:f 0.0:f
        mov (8|M0) r63.0<1>:f 0.0:f
Lblock:
(W)     send.ugm (1|M0) r196 r10 null:0 a0.1 0x2220D500 {ExBSO,A@1,$6}
(W)     send.ugm (1|M0) r198 r10 null:0 a0.2 0x2220D500 {ExBSO,A@1,$7}
(W)     add (1|M0) r11.0<1>:ud r10.0<0;1,0>:ud r3.4<0;1,0>:ud
(W)     mov (1|M0) r3.6<1>:ud 0:uw
(W)     send.ugm (1|M0) r200 r11 null:0 a0.1 0x2240E500 {ExBSO,A@1,$10}
(W)     send.ugm (1|M0) r204 r11 null:0 a0.2 0x2240E500 {ExBSO,A@1,$11}
        mov (8|M0) r192.0<1>:f r196.0<1;1,0>:hf {$6.dst}
        mov (8|M0) r12.0<1>:ud r196.8<1;1,0>:uw
        mov (8|M0) r193.0<1>:f r198.0<1;1,0>:hf {$7.dst}
        mov (8|M0) r13.0<1>:ud r198.8<1;1,0>:uw
Lpanel:
(W)     send.ugm (1|M0) r128 r16 null:0 a0.0 0x2240E500 {ExBSO,A@1,$0}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 1:uw {A@1}
(W&f0.0) send.ugm (1|M0) r132 r17 null:0 a0.0 0x2240E500 {ExBSO,A@1,$1}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 2:uw {A@1}
(W&f0.0) send.ugm (1|M0) r136 r18 null:0 a0.0 0x2240E500 {ExBSO,A@1,$2}
// Lane l looks up each packed byte b in words 2*b and 2*b+1. The stride in bytes is eight.
// The 32 independent SLM payloads leave r64..127 in gate, up order for all matching tokens.
        sync.nop null {$10.dst}
        shl (8|M0) r208.0<1>:ud r200.0<4;1,0>:ub 3:w
        shl (8|M0) r209.0<1>:ud r200.1<4;1,0>:ub 3:w
        shl (8|M0) r210.0<1>:ud r200.2<4;1,0>:ub 3:w
        shl (8|M0) r211.0<1>:ud r200.3<4;1,0>:ub 3:w
        shl (8|M0) r212.0<1>:ud r201.0<4;1,0>:ub 3:w
        shl (8|M0) r213.0<1>:ud r201.1<4;1,0>:ub 3:w
        shl (8|M0) r214.0<1>:ud r201.2<4;1,0>:ub 3:w
        shl (8|M0) r215.0<1>:ud r201.3<4;1,0>:ub 3:w
        shl (8|M0) r216.0<1>:ud r202.0<4;1,0>:ub 3:w
        shl (8|M0) r217.0<1>:ud r202.1<4;1,0>:ub 3:w
        shl (8|M0) r218.0<1>:ud r202.2<4;1,0>:ub 3:w
        shl (8|M0) r219.0<1>:ud r202.3<4;1,0>:ub 3:w
        shl (8|M0) r220.0<1>:ud r203.0<4;1,0>:ub 3:w
        shl (8|M0) r221.0<1>:ud r203.1<4;1,0>:ub 3:w
        shl (8|M0) r222.0<1>:ud r203.2<4;1,0>:ub 3:w
        shl (8|M0) r223.0<1>:ud r203.3<4;1,0>:ub 3:w
        sync.nop null {$11.dst}
        shl (8|M0) r224.0<1>:ud r204.0<4;1,0>:ub 3:w
        shl (8|M0) r225.0<1>:ud r204.1<4;1,0>:ub 3:w
        shl (8|M0) r226.0<1>:ud r204.2<4;1,0>:ub 3:w
        shl (8|M0) r227.0<1>:ud r204.3<4;1,0>:ub 3:w
        shl (8|M0) r228.0<1>:ud r205.0<4;1,0>:ub 3:w
        shl (8|M0) r229.0<1>:ud r205.1<4;1,0>:ub 3:w
        shl (8|M0) r230.0<1>:ud r205.2<4;1,0>:ub 3:w
        shl (8|M0) r231.0<1>:ud r205.3<4;1,0>:ub 3:w
        shl (8|M0) r232.0<1>:ud r206.0<4;1,0>:ub 3:w
        shl (8|M0) r233.0<1>:ud r206.1<4;1,0>:ub 3:w
        shl (8|M0) r234.0<1>:ud r206.2<4;1,0>:ub 3:w
        shl (8|M0) r235.0<1>:ud r206.3<4;1,0>:ub 3:w
        shl (8|M0) r236.0<1>:ud r207.0<4;1,0>:ub 3:w
        shl (8|M0) r237.0<1>:ud r207.1<4;1,0>:ub 3:w
        shl (8|M0) r238.0<1>:ud r207.2<4;1,0>:ub 3:w
        shl (8|M0) r239.0<1>:ud r207.3<4;1,0>:ub 3:w
        sync.nop null {$0.dst}
        send.slm (8|M0) r64 r208 null:0 0x0 0x02201500 {A@1,$0}
        send.slm (8|M0) r66 r209 null:0 0x0 0x02201500 {A@1,$1}
        send.slm (8|M0) r68 r210 null:0 0x0 0x02201500 {A@1,$2}
        send.slm (8|M0) r70 r211 null:0 0x0 0x02201500 {A@1,$3}
        send.slm (8|M0) r72 r212 null:0 0x0 0x02201500 {A@1,$4}
        send.slm (8|M0) r74 r213 null:0 0x0 0x02201500 {A@1,$5}
        send.slm (8|M0) r76 r214 null:0 0x0 0x02201500 {A@1,$6}
        send.slm (8|M0) r78 r215 null:0 0x0 0x02201500 {A@1,$7}
        send.slm (8|M0) r80 r216 null:0 0x0 0x02201500 {A@1,$8}
        send.slm (8|M0) r82 r217 null:0 0x0 0x02201500 {A@1,$9}
        send.slm (8|M0) r84 r218 null:0 0x0 0x02201500 {A@1,$10}
        send.slm (8|M0) r86 r219 null:0 0x0 0x02201500 {A@1,$11}
        send.slm (8|M0) r88 r220 null:0 0x0 0x02201500 {A@1,$12}
        send.slm (8|M0) r90 r221 null:0 0x0 0x02201500 {A@1,$13}
        send.slm (8|M0) r92 r222 null:0 0x0 0x02201500 {A@1,$14}
        send.slm (8|M0) r94 r223 null:0 0x0 0x02201500 {A@1,$15}
        send.slm (8|M0) r96 r224 null:0 0x0 0x02201500 {A@1,$0}
        send.slm (8|M0) r98 r225 null:0 0x0 0x02201500 {A@1,$1}
        send.slm (8|M0) r100 r226 null:0 0x0 0x02201500 {A@1,$2}
        send.slm (8|M0) r102 r227 null:0 0x0 0x02201500 {A@1,$3}
        send.slm (8|M0) r104 r228 null:0 0x0 0x02201500 {A@1,$4}
        send.slm (8|M0) r106 r229 null:0 0x0 0x02201500 {A@1,$5}
        send.slm (8|M0) r108 r230 null:0 0x0 0x02201500 {A@1,$6}
        send.slm (8|M0) r110 r231 null:0 0x0 0x02201500 {A@1,$7}
        send.slm (8|M0) r112 r232 null:0 0x0 0x02201500 {A@1,$8}
        send.slm (8|M0) r114 r233 null:0 0x0 0x02201500 {A@1,$9}
        send.slm (8|M0) r116 r234 null:0 0x0 0x02201500 {A@1,$10}
        send.slm (8|M0) r118 r235 null:0 0x0 0x02201500 {A@1,$11}
        send.slm (8|M0) r120 r236 null:0 0x0 0x02201500 {A@1,$12}
        send.slm (8|M0) r122 r237 null:0 0x0 0x02201500 {A@1,$13}
        send.slm (8|M0) r124 r238 null:0 0x0 0x02201500 {A@1,$14}
        send.slm (8|M0) r126 r239 null:0 0x0 0x02201500 {A@1,$15}
// Consume one low nibble and two high bits per scale, with a bias of 32.
        and (8|M0) r208.0<1>:ud r12.0<1;1,0>:ud 3:uw {A@1}
        and (8|M0) r210.0<1>:ud r197.0<1;1,0>:ud 15:uw
        shr (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud 2:w
        shr (8|M0) r197.0<1>:ud r197.0<1;1,0>:ud 4:w
        shl (8|M0) r208.0<1>:ud r208.0<1;1,0>:ud 4:w {A@1}
        or (8|M0) r210.0<1>:ud r210.0<1;1,0>:ud r208.0<1;1,0>:ud {A@1}
        add (8|M0) r210.0<1>:d r210.0<1;1,0>:ud -32:w {A@1}
        mov (8|M0) r210.0<1>:f r210.0<1;1,0>:d {A@1}
        mul (8|M0) r194.0<1>:f r192.0<1;1,0>:f r210.0<1;1,0>:f {A@1}
        and (8|M0) r209.0<1>:ud r13.0<1;1,0>:ud 3:uw {A@1}
        and (8|M0) r211.0<1>:ud r199.0<1;1,0>:ud 15:uw
        shr (8|M0) r13.0<1>:ud r13.0<1;1,0>:ud 2:w
        shr (8|M0) r199.0<1>:ud r199.0<1;1,0>:ud 4:w
        shl (8|M0) r209.0<1>:ud r209.0<1;1,0>:ud 4:w {A@1}
        or (8|M0) r211.0<1>:ud r211.0<1;1,0>:ud r209.0<1;1,0>:ud {A@1}
        add (8|M0) r211.0<1>:d r211.0<1;1,0>:ud -32:w {A@1}
        mov (8|M0) r211.0<1>:f r211.0<1;1,0>:d {A@1}
        mul (8|M0) r195.0<1>:f r193.0<1;1,0>:f r211.0<1;1,0>:f {A@1}
        sync.allwr null
(W)     and (1|M0) (eq)f0.0 null<1>:ud r3.6<0;1,0>:ud 1:uw
(W)     add (1|M0) r11.0<1>:ud r11.0<0;1,0>:ud 896:uw
(W&f0.0) add (1|M0) r11.0<1>:ud r11.0<0;1,0>:ud -768:w {I@1}
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r3.6<0;1,0>:ud 7:uw
(W&f0.0) send.ugm (1|M0) r200 r11 null:0 a0.1 0x2240E500 {ExBSO,A@1,$10}
(W&f0.0) send.ugm (1|M0) r204 r11 null:0 a0.2 0x2240E500 {ExBSO,A@1,$11}
// Accumulate x[i], x[16+i] in that order. Gate and up use separate accumulators.
// Each match keeps its own sums. Only fetch the next activation when that slot exists.
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 3:uw {A@1}
(W&f0.0) send.ugm (1|M0) r140 r19 null:0 a0.0 0x2240E500 {ExBSO,A@1,$3}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 1:uw {A@1}
(W)     add (1|M0) r16.0<1>:ud r16.0<0;1,0>:ud 128:uw
        mad (8|M0) acc0.0<1>:f r3.7<0;0>:f r64.0<1;0>:f r128.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f r3.7<0;0>:f r96.0<1;0>:f r128.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r66.0<1;0>:f r130.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r98.0<1;0>:f r130.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r65.0<1;0>:f r128.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r97.0<1;0>:f r128.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r67.0<1;0>:f r130.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r99.0<1;0>:f r130.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r68.0<1;0>:f r128.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r100.0<1;0>:f r128.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r70.0<1;0>:f r130.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r102.0<1;0>:f r130.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r69.0<1;0>:f r128.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r101.0<1;0>:f r128.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r71.0<1;0>:f r130.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r103.0<1;0>:f r130.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r72.0<1;0>:f r128.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r104.0<1;0>:f r128.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r74.0<1;0>:f r130.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r106.0<1;0>:f r130.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r73.0<1;0>:f r128.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r105.0<1;0>:f r128.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r75.0<1;0>:f r130.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r107.0<1;0>:f r130.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r76.0<1;0>:f r128.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r108.0<1;0>:f r128.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r78.0<1;0>:f r130.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r110.0<1;0>:f r130.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r77.0<1;0>:f r128.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r109.0<1;0>:f r128.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r79.0<1;0>:f r130.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r111.0<1;0>:f r130.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r80.0<1;0>:f r129.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r112.0<1;0>:f r129.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r82.0<1;0>:f r131.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r114.0<1;0>:f r131.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r81.0<1;0>:f r129.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r113.0<1;0>:f r129.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r83.0<1;0>:f r131.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r115.0<1;0>:f r131.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r84.0<1;0>:f r129.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r116.0<1;0>:f r129.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r86.0<1;0>:f r131.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r118.0<1;0>:f r131.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r85.0<1;0>:f r129.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r117.0<1;0>:f r129.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r131.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r119.0<1;0>:f r131.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r88.0<1;0>:f r129.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r120.0<1;0>:f r129.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r90.0<1;0>:f r131.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r122.0<1;0>:f r131.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r89.0<1;0>:f r129.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r121.0<1;0>:f r129.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r91.0<1;0>:f r131.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r123.0<1;0>:f r131.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r92.0<1;0>:f r129.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r124.0<1;0>:f r129.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r94.0<1;0>:f r131.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r126.0<1;0>:f r131.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r93.0<1;0>:f r129.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r125.0<1;0>:f r129.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r95.0<1;0>:f r131.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r127.0<1;0>:f r131.7<0>:f {Compacted}
        mad (8|M0) r32.0<1>:f r32.0<1;0>:f acc0.0<1;0>:f r194.0<1>:f {Compacted}
        mad (8|M0) r48.0<1>:f r48.0<1;0>:f acc1.0<1;0>:f r195.0<1>:f {Compacted}
(W&~f0.0) jmpi Ladvance
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 4:uw {A@1}
(W&f0.0) send.ugm (1|M0) r144 r20 null:0 a0.0 0x2240E500 {ExBSO,A@1,$0}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 2:uw {A@1}
(W)     add (1|M0) r17.0<1>:ud r17.0<0;1,0>:ud 128:uw
        mad (8|M0) acc0.0<1>:f r3.7<0;0>:f r64.0<1;0>:f r132.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f r3.7<0;0>:f r96.0<1;0>:f r132.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r66.0<1;0>:f r134.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r98.0<1;0>:f r134.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r65.0<1;0>:f r132.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r97.0<1;0>:f r132.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r67.0<1;0>:f r134.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r99.0<1;0>:f r134.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r68.0<1;0>:f r132.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r100.0<1;0>:f r132.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r70.0<1;0>:f r134.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r102.0<1;0>:f r134.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r69.0<1;0>:f r132.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r101.0<1;0>:f r132.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r71.0<1;0>:f r134.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r103.0<1;0>:f r134.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r72.0<1;0>:f r132.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r104.0<1;0>:f r132.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r74.0<1;0>:f r134.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r106.0<1;0>:f r134.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r73.0<1;0>:f r132.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r105.0<1;0>:f r132.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r75.0<1;0>:f r134.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r107.0<1;0>:f r134.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r76.0<1;0>:f r132.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r108.0<1;0>:f r132.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r78.0<1;0>:f r134.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r110.0<1;0>:f r134.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r77.0<1;0>:f r132.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r109.0<1;0>:f r132.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r79.0<1;0>:f r134.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r111.0<1;0>:f r134.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r80.0<1;0>:f r133.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r112.0<1;0>:f r133.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r82.0<1;0>:f r135.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r114.0<1;0>:f r135.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r81.0<1;0>:f r133.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r113.0<1;0>:f r133.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r83.0<1;0>:f r135.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r115.0<1;0>:f r135.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r84.0<1;0>:f r133.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r116.0<1;0>:f r133.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r86.0<1;0>:f r135.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r118.0<1;0>:f r135.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r85.0<1;0>:f r133.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r117.0<1;0>:f r133.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r135.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r119.0<1;0>:f r135.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r88.0<1;0>:f r133.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r120.0<1;0>:f r133.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r90.0<1;0>:f r135.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r122.0<1;0>:f r135.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r89.0<1;0>:f r133.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r121.0<1;0>:f r133.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r91.0<1;0>:f r135.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r123.0<1;0>:f r135.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r92.0<1;0>:f r133.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r124.0<1;0>:f r133.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r94.0<1;0>:f r135.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r126.0<1;0>:f r135.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r93.0<1;0>:f r133.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r125.0<1;0>:f r133.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r95.0<1;0>:f r135.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r127.0<1;0>:f r135.7<0>:f {Compacted}
        mad (8|M0) r33.0<1>:f r33.0<1;0>:f acc0.0<1;0>:f r194.0<1>:f {Compacted}
        mad (8|M0) r49.0<1>:f r49.0<1;0>:f acc1.0<1;0>:f r195.0<1>:f {Compacted}
(W&~f0.0) jmpi Ladvance
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 5:uw {A@1}
(W&f0.0) send.ugm (1|M0) r148 r21 null:0 a0.0 0x2240E500 {ExBSO,A@1,$1}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 3:uw {A@1}
(W)     add (1|M0) r18.0<1>:ud r18.0<0;1,0>:ud 128:uw
        mad (8|M0) acc0.0<1>:f r3.7<0;0>:f r64.0<1;0>:f r136.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f r3.7<0;0>:f r96.0<1;0>:f r136.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r66.0<1;0>:f r138.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r98.0<1;0>:f r138.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r65.0<1;0>:f r136.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r97.0<1;0>:f r136.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r67.0<1;0>:f r138.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r99.0<1;0>:f r138.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r68.0<1;0>:f r136.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r100.0<1;0>:f r136.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r70.0<1;0>:f r138.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r102.0<1;0>:f r138.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r69.0<1;0>:f r136.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r101.0<1;0>:f r136.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r71.0<1;0>:f r138.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r103.0<1;0>:f r138.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r72.0<1;0>:f r136.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r104.0<1;0>:f r136.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r74.0<1;0>:f r138.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r106.0<1;0>:f r138.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r73.0<1;0>:f r136.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r105.0<1;0>:f r136.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r75.0<1;0>:f r138.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r107.0<1;0>:f r138.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r76.0<1;0>:f r136.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r108.0<1;0>:f r136.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r78.0<1;0>:f r138.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r110.0<1;0>:f r138.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r77.0<1;0>:f r136.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r109.0<1;0>:f r136.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r79.0<1;0>:f r138.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r111.0<1;0>:f r138.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r80.0<1;0>:f r137.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r112.0<1;0>:f r137.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r82.0<1;0>:f r139.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r114.0<1;0>:f r139.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r81.0<1;0>:f r137.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r113.0<1;0>:f r137.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r83.0<1;0>:f r139.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r115.0<1;0>:f r139.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r84.0<1;0>:f r137.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r116.0<1;0>:f r137.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r86.0<1;0>:f r139.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r118.0<1;0>:f r139.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r85.0<1;0>:f r137.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r117.0<1;0>:f r137.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r139.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r119.0<1;0>:f r139.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r88.0<1;0>:f r137.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r120.0<1;0>:f r137.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r90.0<1;0>:f r139.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r122.0<1;0>:f r139.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r89.0<1;0>:f r137.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r121.0<1;0>:f r137.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r91.0<1;0>:f r139.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r123.0<1;0>:f r139.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r92.0<1;0>:f r137.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r124.0<1;0>:f r137.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r94.0<1;0>:f r139.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r126.0<1;0>:f r139.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r93.0<1;0>:f r137.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r125.0<1;0>:f r137.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r95.0<1;0>:f r139.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r127.0<1;0>:f r139.7<0>:f {Compacted}
        mad (8|M0) r34.0<1>:f r34.0<1;0>:f acc0.0<1;0>:f r194.0<1>:f {Compacted}
        mad (8|M0) r50.0<1>:f r50.0<1;0>:f acc1.0<1;0>:f r195.0<1>:f {Compacted}
(W&~f0.0) jmpi Ladvance
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 6:uw {A@1}
(W&f0.0) send.ugm (1|M0) r152 r22 null:0 a0.0 0x2240E500 {ExBSO,A@1,$2}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 4:uw {A@1}
        sync.nop null {$3.dst}
(W)     add (1|M0) r19.0<1>:ud r19.0<0;1,0>:ud 128:uw
        mad (8|M0) acc0.0<1>:f r3.7<0;0>:f r64.0<1;0>:f r140.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f r3.7<0;0>:f r96.0<1;0>:f r140.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r66.0<1;0>:f r142.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r98.0<1;0>:f r142.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r65.0<1;0>:f r140.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r97.0<1;0>:f r140.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r67.0<1;0>:f r142.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r99.0<1;0>:f r142.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r68.0<1;0>:f r140.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r100.0<1;0>:f r140.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r70.0<1;0>:f r142.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r102.0<1;0>:f r142.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r69.0<1;0>:f r140.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r101.0<1;0>:f r140.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r71.0<1;0>:f r142.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r103.0<1;0>:f r142.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r72.0<1;0>:f r140.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r104.0<1;0>:f r140.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r74.0<1;0>:f r142.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r106.0<1;0>:f r142.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r73.0<1;0>:f r140.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r105.0<1;0>:f r140.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r75.0<1;0>:f r142.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r107.0<1;0>:f r142.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r76.0<1;0>:f r140.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r108.0<1;0>:f r140.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r78.0<1;0>:f r142.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r110.0<1;0>:f r142.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r77.0<1;0>:f r140.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r109.0<1;0>:f r140.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r79.0<1;0>:f r142.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r111.0<1;0>:f r142.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r80.0<1;0>:f r141.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r112.0<1;0>:f r141.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r82.0<1;0>:f r143.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r114.0<1;0>:f r143.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r81.0<1;0>:f r141.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r113.0<1;0>:f r141.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r83.0<1;0>:f r143.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r115.0<1;0>:f r143.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r84.0<1;0>:f r141.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r116.0<1;0>:f r141.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r86.0<1;0>:f r143.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r118.0<1;0>:f r143.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r85.0<1;0>:f r141.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r117.0<1;0>:f r141.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r143.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r119.0<1;0>:f r143.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r88.0<1;0>:f r141.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r120.0<1;0>:f r141.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r90.0<1;0>:f r143.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r122.0<1;0>:f r143.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r89.0<1;0>:f r141.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r121.0<1;0>:f r141.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r91.0<1;0>:f r143.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r123.0<1;0>:f r143.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r92.0<1;0>:f r141.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r124.0<1;0>:f r141.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r94.0<1;0>:f r143.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r126.0<1;0>:f r143.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r93.0<1;0>:f r141.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r125.0<1;0>:f r141.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r95.0<1;0>:f r143.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r127.0<1;0>:f r143.7<0>:f {Compacted}
        mad (8|M0) r35.0<1>:f r35.0<1;0>:f acc0.0<1;0>:f r194.0<1>:f {Compacted}
        mad (8|M0) r51.0<1>:f r51.0<1;0>:f acc1.0<1;0>:f r195.0<1>:f {Compacted}
(W&~f0.0) jmpi Ladvance
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 7:uw {A@1}
(W&f0.0) send.ugm (1|M0) r156 r23 null:0 a0.0 0x2240E500 {ExBSO,A@1,$3}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 5:uw {A@1}
        sync.nop null {$0.dst}
(W)     add (1|M0) r20.0<1>:ud r20.0<0;1,0>:ud 128:uw
        mad (8|M0) acc0.0<1>:f r3.7<0;0>:f r64.0<1;0>:f r144.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f r3.7<0;0>:f r96.0<1;0>:f r144.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r66.0<1;0>:f r146.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r98.0<1;0>:f r146.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r65.0<1;0>:f r144.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r97.0<1;0>:f r144.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r67.0<1;0>:f r146.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r99.0<1;0>:f r146.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r68.0<1;0>:f r144.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r100.0<1;0>:f r144.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r70.0<1;0>:f r146.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r102.0<1;0>:f r146.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r69.0<1;0>:f r144.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r101.0<1;0>:f r144.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r71.0<1;0>:f r146.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r103.0<1;0>:f r146.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r72.0<1;0>:f r144.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r104.0<1;0>:f r144.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r74.0<1;0>:f r146.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r106.0<1;0>:f r146.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r73.0<1;0>:f r144.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r105.0<1;0>:f r144.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r75.0<1;0>:f r146.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r107.0<1;0>:f r146.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r76.0<1;0>:f r144.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r108.0<1;0>:f r144.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r78.0<1;0>:f r146.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r110.0<1;0>:f r146.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r77.0<1;0>:f r144.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r109.0<1;0>:f r144.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r79.0<1;0>:f r146.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r111.0<1;0>:f r146.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r80.0<1;0>:f r145.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r112.0<1;0>:f r145.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r82.0<1;0>:f r147.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r114.0<1;0>:f r147.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r81.0<1;0>:f r145.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r113.0<1;0>:f r145.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r83.0<1;0>:f r147.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r115.0<1;0>:f r147.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r84.0<1;0>:f r145.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r116.0<1;0>:f r145.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r86.0<1;0>:f r147.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r118.0<1;0>:f r147.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r85.0<1;0>:f r145.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r117.0<1;0>:f r145.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r147.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r119.0<1;0>:f r147.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r88.0<1;0>:f r145.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r120.0<1;0>:f r145.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r90.0<1;0>:f r147.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r122.0<1;0>:f r147.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r89.0<1;0>:f r145.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r121.0<1;0>:f r145.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r91.0<1;0>:f r147.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r123.0<1;0>:f r147.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r92.0<1;0>:f r145.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r124.0<1;0>:f r145.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r94.0<1;0>:f r147.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r126.0<1;0>:f r147.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r93.0<1;0>:f r145.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r125.0<1;0>:f r145.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r95.0<1;0>:f r147.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r127.0<1;0>:f r147.7<0>:f {Compacted}
        mad (8|M0) r36.0<1>:f r36.0<1;0>:f acc0.0<1;0>:f r194.0<1>:f {Compacted}
        mad (8|M0) r52.0<1>:f r52.0<1;0>:f acc1.0<1;0>:f r195.0<1>:f {Compacted}
(W&~f0.0) jmpi Ladvance
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 8:uw {A@1}
(W&f0.0) send.ugm (1|M0) r160 r24 null:0 a0.0 0x2240E500 {ExBSO,A@1,$0}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 6:uw {A@1}
        sync.nop null {$1.dst}
(W)     add (1|M0) r21.0<1>:ud r21.0<0;1,0>:ud 128:uw
        mad (8|M0) acc0.0<1>:f r3.7<0;0>:f r64.0<1;0>:f r148.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f r3.7<0;0>:f r96.0<1;0>:f r148.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r66.0<1;0>:f r150.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r98.0<1;0>:f r150.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r65.0<1;0>:f r148.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r97.0<1;0>:f r148.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r67.0<1;0>:f r150.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r99.0<1;0>:f r150.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r68.0<1;0>:f r148.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r100.0<1;0>:f r148.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r70.0<1;0>:f r150.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r102.0<1;0>:f r150.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r69.0<1;0>:f r148.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r101.0<1;0>:f r148.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r71.0<1;0>:f r150.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r103.0<1;0>:f r150.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r72.0<1;0>:f r148.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r104.0<1;0>:f r148.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r74.0<1;0>:f r150.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r106.0<1;0>:f r150.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r73.0<1;0>:f r148.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r105.0<1;0>:f r148.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r75.0<1;0>:f r150.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r107.0<1;0>:f r150.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r76.0<1;0>:f r148.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r108.0<1;0>:f r148.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r78.0<1;0>:f r150.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r110.0<1;0>:f r150.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r77.0<1;0>:f r148.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r109.0<1;0>:f r148.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r79.0<1;0>:f r150.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r111.0<1;0>:f r150.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r80.0<1;0>:f r149.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r112.0<1;0>:f r149.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r82.0<1;0>:f r151.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r114.0<1;0>:f r151.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r81.0<1;0>:f r149.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r113.0<1;0>:f r149.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r83.0<1;0>:f r151.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r115.0<1;0>:f r151.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r84.0<1;0>:f r149.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r116.0<1;0>:f r149.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r86.0<1;0>:f r151.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r118.0<1;0>:f r151.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r85.0<1;0>:f r149.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r117.0<1;0>:f r149.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r151.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r119.0<1;0>:f r151.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r88.0<1;0>:f r149.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r120.0<1;0>:f r149.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r90.0<1;0>:f r151.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r122.0<1;0>:f r151.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r89.0<1;0>:f r149.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r121.0<1;0>:f r149.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r91.0<1;0>:f r151.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r123.0<1;0>:f r151.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r92.0<1;0>:f r149.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r124.0<1;0>:f r149.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r94.0<1;0>:f r151.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r126.0<1;0>:f r151.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r93.0<1;0>:f r149.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r125.0<1;0>:f r149.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r95.0<1;0>:f r151.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r127.0<1;0>:f r151.7<0>:f {Compacted}
        mad (8|M0) r37.0<1>:f r37.0<1;0>:f acc0.0<1;0>:f r194.0<1>:f {Compacted}
        mad (8|M0) r53.0<1>:f r53.0<1;0>:f acc1.0<1;0>:f r195.0<1>:f {Compacted}
(W&~f0.0) jmpi Ladvance
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 9:uw {A@1}
(W&f0.0) send.ugm (1|M0) r164 r25 null:0 a0.0 0x2240E500 {ExBSO,A@1,$1}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 7:uw {A@1}
        sync.nop null {$2.dst}
(W)     add (1|M0) r22.0<1>:ud r22.0<0;1,0>:ud 128:uw
        mad (8|M0) acc0.0<1>:f r3.7<0;0>:f r64.0<1;0>:f r152.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f r3.7<0;0>:f r96.0<1;0>:f r152.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r66.0<1;0>:f r154.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r98.0<1;0>:f r154.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r65.0<1;0>:f r152.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r97.0<1;0>:f r152.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r67.0<1;0>:f r154.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r99.0<1;0>:f r154.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r68.0<1;0>:f r152.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r100.0<1;0>:f r152.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r70.0<1;0>:f r154.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r102.0<1;0>:f r154.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r69.0<1;0>:f r152.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r101.0<1;0>:f r152.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r71.0<1;0>:f r154.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r103.0<1;0>:f r154.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r72.0<1;0>:f r152.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r104.0<1;0>:f r152.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r74.0<1;0>:f r154.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r106.0<1;0>:f r154.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r73.0<1;0>:f r152.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r105.0<1;0>:f r152.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r75.0<1;0>:f r154.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r107.0<1;0>:f r154.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r76.0<1;0>:f r152.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r108.0<1;0>:f r152.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r78.0<1;0>:f r154.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r110.0<1;0>:f r154.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r77.0<1;0>:f r152.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r109.0<1;0>:f r152.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r79.0<1;0>:f r154.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r111.0<1;0>:f r154.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r80.0<1;0>:f r153.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r112.0<1;0>:f r153.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r82.0<1;0>:f r155.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r114.0<1;0>:f r155.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r81.0<1;0>:f r153.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r113.0<1;0>:f r153.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r83.0<1;0>:f r155.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r115.0<1;0>:f r155.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r84.0<1;0>:f r153.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r116.0<1;0>:f r153.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r86.0<1;0>:f r155.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r118.0<1;0>:f r155.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r85.0<1;0>:f r153.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r117.0<1;0>:f r153.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r155.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r119.0<1;0>:f r155.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r88.0<1;0>:f r153.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r120.0<1;0>:f r153.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r90.0<1;0>:f r155.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r122.0<1;0>:f r155.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r89.0<1;0>:f r153.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r121.0<1;0>:f r153.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r91.0<1;0>:f r155.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r123.0<1;0>:f r155.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r92.0<1;0>:f r153.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r124.0<1;0>:f r153.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r94.0<1;0>:f r155.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r126.0<1;0>:f r155.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r93.0<1;0>:f r153.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r125.0<1;0>:f r153.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r95.0<1;0>:f r155.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r127.0<1;0>:f r155.7<0>:f {Compacted}
        mad (8|M0) r38.0<1>:f r38.0<1;0>:f acc0.0<1;0>:f r194.0<1>:f {Compacted}
        mad (8|M0) r54.0<1>:f r54.0<1;0>:f acc1.0<1;0>:f r195.0<1>:f {Compacted}
(W&~f0.0) jmpi Ladvance
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 10:uw {A@1}
(W&f0.0) send.ugm (1|M0) r168 r26 null:0 a0.0 0x2240E500 {ExBSO,A@1,$2}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 8:uw {A@1}
        sync.nop null {$3.dst}
(W)     add (1|M0) r23.0<1>:ud r23.0<0;1,0>:ud 128:uw
        mad (8|M0) acc0.0<1>:f r3.7<0;0>:f r64.0<1;0>:f r156.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f r3.7<0;0>:f r96.0<1;0>:f r156.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r66.0<1;0>:f r158.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r98.0<1;0>:f r158.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r65.0<1;0>:f r156.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r97.0<1;0>:f r156.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r67.0<1;0>:f r158.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r99.0<1;0>:f r158.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r68.0<1;0>:f r156.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r100.0<1;0>:f r156.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r70.0<1;0>:f r158.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r102.0<1;0>:f r158.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r69.0<1;0>:f r156.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r101.0<1;0>:f r156.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r71.0<1;0>:f r158.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r103.0<1;0>:f r158.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r72.0<1;0>:f r156.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r104.0<1;0>:f r156.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r74.0<1;0>:f r158.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r106.0<1;0>:f r158.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r73.0<1;0>:f r156.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r105.0<1;0>:f r156.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r75.0<1;0>:f r158.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r107.0<1;0>:f r158.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r76.0<1;0>:f r156.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r108.0<1;0>:f r156.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r78.0<1;0>:f r158.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r110.0<1;0>:f r158.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r77.0<1;0>:f r156.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r109.0<1;0>:f r156.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r79.0<1;0>:f r158.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r111.0<1;0>:f r158.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r80.0<1;0>:f r157.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r112.0<1;0>:f r157.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r82.0<1;0>:f r159.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r114.0<1;0>:f r159.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r81.0<1;0>:f r157.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r113.0<1;0>:f r157.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r83.0<1;0>:f r159.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r115.0<1;0>:f r159.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r84.0<1;0>:f r157.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r116.0<1;0>:f r157.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r86.0<1;0>:f r159.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r118.0<1;0>:f r159.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r85.0<1;0>:f r157.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r117.0<1;0>:f r157.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r159.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r119.0<1;0>:f r159.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r88.0<1;0>:f r157.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r120.0<1;0>:f r157.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r90.0<1;0>:f r159.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r122.0<1;0>:f r159.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r89.0<1;0>:f r157.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r121.0<1;0>:f r157.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r91.0<1;0>:f r159.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r123.0<1;0>:f r159.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r92.0<1;0>:f r157.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r124.0<1;0>:f r157.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r94.0<1;0>:f r159.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r126.0<1;0>:f r159.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r93.0<1;0>:f r157.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r125.0<1;0>:f r157.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r95.0<1;0>:f r159.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r127.0<1;0>:f r159.7<0>:f {Compacted}
        mad (8|M0) r39.0<1>:f r39.0<1;0>:f acc0.0<1;0>:f r194.0<1>:f {Compacted}
        mad (8|M0) r55.0<1>:f r55.0<1;0>:f acc1.0<1;0>:f r195.0<1>:f {Compacted}
(W&~f0.0) jmpi Ladvance
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 11:uw {A@1}
(W&f0.0) send.ugm (1|M0) r172 r27 null:0 a0.0 0x2240E500 {ExBSO,A@1,$3}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 9:uw {A@1}
        sync.nop null {$0.dst}
(W)     add (1|M0) r24.0<1>:ud r24.0<0;1,0>:ud 128:uw
        mad (8|M0) acc0.0<1>:f r3.7<0;0>:f r64.0<1;0>:f r160.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f r3.7<0;0>:f r96.0<1;0>:f r160.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r66.0<1;0>:f r162.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r98.0<1;0>:f r162.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r65.0<1;0>:f r160.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r97.0<1;0>:f r160.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r67.0<1;0>:f r162.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r99.0<1;0>:f r162.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r68.0<1;0>:f r160.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r100.0<1;0>:f r160.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r70.0<1;0>:f r162.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r102.0<1;0>:f r162.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r69.0<1;0>:f r160.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r101.0<1;0>:f r160.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r71.0<1;0>:f r162.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r103.0<1;0>:f r162.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r72.0<1;0>:f r160.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r104.0<1;0>:f r160.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r74.0<1;0>:f r162.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r106.0<1;0>:f r162.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r73.0<1;0>:f r160.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r105.0<1;0>:f r160.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r75.0<1;0>:f r162.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r107.0<1;0>:f r162.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r76.0<1;0>:f r160.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r108.0<1;0>:f r160.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r78.0<1;0>:f r162.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r110.0<1;0>:f r162.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r77.0<1;0>:f r160.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r109.0<1;0>:f r160.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r79.0<1;0>:f r162.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r111.0<1;0>:f r162.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r80.0<1;0>:f r161.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r112.0<1;0>:f r161.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r82.0<1;0>:f r163.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r114.0<1;0>:f r163.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r81.0<1;0>:f r161.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r113.0<1;0>:f r161.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r83.0<1;0>:f r163.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r115.0<1;0>:f r163.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r84.0<1;0>:f r161.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r116.0<1;0>:f r161.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r86.0<1;0>:f r163.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r118.0<1;0>:f r163.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r85.0<1;0>:f r161.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r117.0<1;0>:f r161.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r163.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r119.0<1;0>:f r163.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r88.0<1;0>:f r161.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r120.0<1;0>:f r161.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r90.0<1;0>:f r163.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r122.0<1;0>:f r163.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r89.0<1;0>:f r161.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r121.0<1;0>:f r161.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r91.0<1;0>:f r163.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r123.0<1;0>:f r163.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r92.0<1;0>:f r161.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r124.0<1;0>:f r161.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r94.0<1;0>:f r163.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r126.0<1;0>:f r163.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r93.0<1;0>:f r161.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r125.0<1;0>:f r161.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r95.0<1;0>:f r163.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r127.0<1;0>:f r163.7<0>:f {Compacted}
        mad (8|M0) r40.0<1>:f r40.0<1;0>:f acc0.0<1;0>:f r194.0<1>:f {Compacted}
        mad (8|M0) r56.0<1>:f r56.0<1;0>:f acc1.0<1;0>:f r195.0<1>:f {Compacted}
(W&~f0.0) jmpi Ladvance
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 12:uw {A@1}
(W&f0.0) send.ugm (1|M0) r176 r28 null:0 a0.0 0x2240E500 {ExBSO,A@1,$0}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 10:uw {A@1}
        sync.nop null {$1.dst}
(W)     add (1|M0) r25.0<1>:ud r25.0<0;1,0>:ud 128:uw
        mad (8|M0) acc0.0<1>:f r3.7<0;0>:f r64.0<1;0>:f r164.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f r3.7<0;0>:f r96.0<1;0>:f r164.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r66.0<1;0>:f r166.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r98.0<1;0>:f r166.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r65.0<1;0>:f r164.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r97.0<1;0>:f r164.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r67.0<1;0>:f r166.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r99.0<1;0>:f r166.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r68.0<1;0>:f r164.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r100.0<1;0>:f r164.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r70.0<1;0>:f r166.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r102.0<1;0>:f r166.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r69.0<1;0>:f r164.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r101.0<1;0>:f r164.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r71.0<1;0>:f r166.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r103.0<1;0>:f r166.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r72.0<1;0>:f r164.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r104.0<1;0>:f r164.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r74.0<1;0>:f r166.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r106.0<1;0>:f r166.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r73.0<1;0>:f r164.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r105.0<1;0>:f r164.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r75.0<1;0>:f r166.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r107.0<1;0>:f r166.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r76.0<1;0>:f r164.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r108.0<1;0>:f r164.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r78.0<1;0>:f r166.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r110.0<1;0>:f r166.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r77.0<1;0>:f r164.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r109.0<1;0>:f r164.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r79.0<1;0>:f r166.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r111.0<1;0>:f r166.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r80.0<1;0>:f r165.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r112.0<1;0>:f r165.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r82.0<1;0>:f r167.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r114.0<1;0>:f r167.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r81.0<1;0>:f r165.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r113.0<1;0>:f r165.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r83.0<1;0>:f r167.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r115.0<1;0>:f r167.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r84.0<1;0>:f r165.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r116.0<1;0>:f r165.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r86.0<1;0>:f r167.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r118.0<1;0>:f r167.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r85.0<1;0>:f r165.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r117.0<1;0>:f r165.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r167.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r119.0<1;0>:f r167.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r88.0<1;0>:f r165.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r120.0<1;0>:f r165.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r90.0<1;0>:f r167.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r122.0<1;0>:f r167.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r89.0<1;0>:f r165.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r121.0<1;0>:f r165.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r91.0<1;0>:f r167.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r123.0<1;0>:f r167.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r92.0<1;0>:f r165.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r124.0<1;0>:f r165.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r94.0<1;0>:f r167.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r126.0<1;0>:f r167.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r93.0<1;0>:f r165.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r125.0<1;0>:f r165.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r95.0<1;0>:f r167.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r127.0<1;0>:f r167.7<0>:f {Compacted}
        mad (8|M0) r41.0<1>:f r41.0<1;0>:f acc0.0<1;0>:f r194.0<1>:f {Compacted}
        mad (8|M0) r57.0<1>:f r57.0<1;0>:f acc1.0<1;0>:f r195.0<1>:f {Compacted}
(W&~f0.0) jmpi Ladvance
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 13:uw {A@1}
(W&f0.0) send.ugm (1|M0) r180 r29 null:0 a0.0 0x2240E500 {ExBSO,A@1,$1}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 11:uw {A@1}
        sync.nop null {$2.dst}
(W)     add (1|M0) r26.0<1>:ud r26.0<0;1,0>:ud 128:uw
        mad (8|M0) acc0.0<1>:f r3.7<0;0>:f r64.0<1;0>:f r168.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f r3.7<0;0>:f r96.0<1;0>:f r168.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r66.0<1;0>:f r170.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r98.0<1;0>:f r170.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r65.0<1;0>:f r168.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r97.0<1;0>:f r168.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r67.0<1;0>:f r170.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r99.0<1;0>:f r170.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r68.0<1;0>:f r168.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r100.0<1;0>:f r168.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r70.0<1;0>:f r170.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r102.0<1;0>:f r170.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r69.0<1;0>:f r168.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r101.0<1;0>:f r168.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r71.0<1;0>:f r170.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r103.0<1;0>:f r170.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r72.0<1;0>:f r168.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r104.0<1;0>:f r168.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r74.0<1;0>:f r170.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r106.0<1;0>:f r170.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r73.0<1;0>:f r168.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r105.0<1;0>:f r168.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r75.0<1;0>:f r170.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r107.0<1;0>:f r170.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r76.0<1;0>:f r168.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r108.0<1;0>:f r168.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r78.0<1;0>:f r170.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r110.0<1;0>:f r170.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r77.0<1;0>:f r168.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r109.0<1;0>:f r168.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r79.0<1;0>:f r170.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r111.0<1;0>:f r170.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r80.0<1;0>:f r169.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r112.0<1;0>:f r169.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r82.0<1;0>:f r171.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r114.0<1;0>:f r171.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r81.0<1;0>:f r169.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r113.0<1;0>:f r169.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r83.0<1;0>:f r171.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r115.0<1;0>:f r171.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r84.0<1;0>:f r169.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r116.0<1;0>:f r169.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r86.0<1;0>:f r171.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r118.0<1;0>:f r171.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r85.0<1;0>:f r169.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r117.0<1;0>:f r169.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r171.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r119.0<1;0>:f r171.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r88.0<1;0>:f r169.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r120.0<1;0>:f r169.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r90.0<1;0>:f r171.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r122.0<1;0>:f r171.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r89.0<1;0>:f r169.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r121.0<1;0>:f r169.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r91.0<1;0>:f r171.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r123.0<1;0>:f r171.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r92.0<1;0>:f r169.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r124.0<1;0>:f r169.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r94.0<1;0>:f r171.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r126.0<1;0>:f r171.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r93.0<1;0>:f r169.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r125.0<1;0>:f r169.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r95.0<1;0>:f r171.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r127.0<1;0>:f r171.7<0>:f {Compacted}
        mad (8|M0) r42.0<1>:f r42.0<1;0>:f acc0.0<1;0>:f r194.0<1>:f {Compacted}
        mad (8|M0) r58.0<1>:f r58.0<1;0>:f acc1.0<1;0>:f r195.0<1>:f {Compacted}
(W&~f0.0) jmpi Ladvance
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 14:uw {A@1}
(W&f0.0) send.ugm (1|M0) r184 r30 null:0 a0.0 0x2240E500 {ExBSO,A@1,$2}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 12:uw {A@1}
        sync.nop null {$3.dst}
(W)     add (1|M0) r27.0<1>:ud r27.0<0;1,0>:ud 128:uw
        mad (8|M0) acc0.0<1>:f r3.7<0;0>:f r64.0<1;0>:f r172.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f r3.7<0;0>:f r96.0<1;0>:f r172.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r66.0<1;0>:f r174.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r98.0<1;0>:f r174.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r65.0<1;0>:f r172.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r97.0<1;0>:f r172.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r67.0<1;0>:f r174.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r99.0<1;0>:f r174.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r68.0<1;0>:f r172.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r100.0<1;0>:f r172.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r70.0<1;0>:f r174.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r102.0<1;0>:f r174.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r69.0<1;0>:f r172.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r101.0<1;0>:f r172.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r71.0<1;0>:f r174.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r103.0<1;0>:f r174.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r72.0<1;0>:f r172.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r104.0<1;0>:f r172.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r74.0<1;0>:f r174.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r106.0<1;0>:f r174.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r73.0<1;0>:f r172.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r105.0<1;0>:f r172.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r75.0<1;0>:f r174.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r107.0<1;0>:f r174.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r76.0<1;0>:f r172.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r108.0<1;0>:f r172.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r78.0<1;0>:f r174.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r110.0<1;0>:f r174.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r77.0<1;0>:f r172.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r109.0<1;0>:f r172.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r79.0<1;0>:f r174.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r111.0<1;0>:f r174.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r80.0<1;0>:f r173.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r112.0<1;0>:f r173.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r82.0<1;0>:f r175.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r114.0<1;0>:f r175.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r81.0<1;0>:f r173.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r113.0<1;0>:f r173.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r83.0<1;0>:f r175.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r115.0<1;0>:f r175.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r84.0<1;0>:f r173.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r116.0<1;0>:f r173.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r86.0<1;0>:f r175.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r118.0<1;0>:f r175.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r85.0<1;0>:f r173.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r117.0<1;0>:f r173.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r175.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r119.0<1;0>:f r175.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r88.0<1;0>:f r173.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r120.0<1;0>:f r173.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r90.0<1;0>:f r175.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r122.0<1;0>:f r175.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r89.0<1;0>:f r173.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r121.0<1;0>:f r173.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r91.0<1;0>:f r175.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r123.0<1;0>:f r175.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r92.0<1;0>:f r173.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r124.0<1;0>:f r173.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r94.0<1;0>:f r175.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r126.0<1;0>:f r175.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r93.0<1;0>:f r173.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r125.0<1;0>:f r173.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r95.0<1;0>:f r175.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r127.0<1;0>:f r175.7<0>:f {Compacted}
        mad (8|M0) r43.0<1>:f r43.0<1;0>:f acc0.0<1;0>:f r194.0<1>:f {Compacted}
        mad (8|M0) r59.0<1>:f r59.0<1;0>:f acc1.0<1;0>:f r195.0<1>:f {Compacted}
(W&~f0.0) jmpi Ladvance
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 15:uw {A@1}
(W&f0.0) send.ugm (1|M0) r188 r31 null:0 a0.0 0x2240E500 {ExBSO,A@1,$3}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 13:uw {A@1}
        sync.nop null {$0.dst}
(W)     add (1|M0) r28.0<1>:ud r28.0<0;1,0>:ud 128:uw
        mad (8|M0) acc0.0<1>:f r3.7<0;0>:f r64.0<1;0>:f r176.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f r3.7<0;0>:f r96.0<1;0>:f r176.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r66.0<1;0>:f r178.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r98.0<1;0>:f r178.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r65.0<1;0>:f r176.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r97.0<1;0>:f r176.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r67.0<1;0>:f r178.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r99.0<1;0>:f r178.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r68.0<1;0>:f r176.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r100.0<1;0>:f r176.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r70.0<1;0>:f r178.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r102.0<1;0>:f r178.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r69.0<1;0>:f r176.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r101.0<1;0>:f r176.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r71.0<1;0>:f r178.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r103.0<1;0>:f r178.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r72.0<1;0>:f r176.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r104.0<1;0>:f r176.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r74.0<1;0>:f r178.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r106.0<1;0>:f r178.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r73.0<1;0>:f r176.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r105.0<1;0>:f r176.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r75.0<1;0>:f r178.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r107.0<1;0>:f r178.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r76.0<1;0>:f r176.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r108.0<1;0>:f r176.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r78.0<1;0>:f r178.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r110.0<1;0>:f r178.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r77.0<1;0>:f r176.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r109.0<1;0>:f r176.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r79.0<1;0>:f r178.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r111.0<1;0>:f r178.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r80.0<1;0>:f r177.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r112.0<1;0>:f r177.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r82.0<1;0>:f r179.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r114.0<1;0>:f r179.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r81.0<1;0>:f r177.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r113.0<1;0>:f r177.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r83.0<1;0>:f r179.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r115.0<1;0>:f r179.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r84.0<1;0>:f r177.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r116.0<1;0>:f r177.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r86.0<1;0>:f r179.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r118.0<1;0>:f r179.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r85.0<1;0>:f r177.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r117.0<1;0>:f r177.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r179.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r119.0<1;0>:f r179.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r88.0<1;0>:f r177.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r120.0<1;0>:f r177.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r90.0<1;0>:f r179.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r122.0<1;0>:f r179.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r89.0<1;0>:f r177.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r121.0<1;0>:f r177.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r91.0<1;0>:f r179.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r123.0<1;0>:f r179.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r92.0<1;0>:f r177.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r124.0<1;0>:f r177.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r94.0<1;0>:f r179.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r126.0<1;0>:f r179.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r93.0<1;0>:f r177.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r125.0<1;0>:f r177.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r95.0<1;0>:f r179.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r127.0<1;0>:f r179.7<0>:f {Compacted}
        mad (8|M0) r44.0<1>:f r44.0<1;0>:f acc0.0<1;0>:f r194.0<1>:f {Compacted}
        mad (8|M0) r60.0<1>:f r60.0<1;0>:f acc1.0<1;0>:f r195.0<1>:f {Compacted}
(W&~f0.0) jmpi Ladvance
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 14:uw {A@1}
        sync.nop null {$1.dst}
(W)     add (1|M0) r29.0<1>:ud r29.0<0;1,0>:ud 128:uw
        mad (8|M0) acc0.0<1>:f r3.7<0;0>:f r64.0<1;0>:f r180.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f r3.7<0;0>:f r96.0<1;0>:f r180.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r66.0<1;0>:f r182.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r98.0<1;0>:f r182.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r65.0<1;0>:f r180.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r97.0<1;0>:f r180.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r67.0<1;0>:f r182.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r99.0<1;0>:f r182.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r68.0<1;0>:f r180.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r100.0<1;0>:f r180.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r70.0<1;0>:f r182.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r102.0<1;0>:f r182.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r69.0<1;0>:f r180.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r101.0<1;0>:f r180.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r71.0<1;0>:f r182.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r103.0<1;0>:f r182.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r72.0<1;0>:f r180.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r104.0<1;0>:f r180.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r74.0<1;0>:f r182.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r106.0<1;0>:f r182.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r73.0<1;0>:f r180.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r105.0<1;0>:f r180.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r75.0<1;0>:f r182.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r107.0<1;0>:f r182.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r76.0<1;0>:f r180.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r108.0<1;0>:f r180.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r78.0<1;0>:f r182.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r110.0<1;0>:f r182.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r77.0<1;0>:f r180.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r109.0<1;0>:f r180.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r79.0<1;0>:f r182.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r111.0<1;0>:f r182.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r80.0<1;0>:f r181.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r112.0<1;0>:f r181.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r82.0<1;0>:f r183.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r114.0<1;0>:f r183.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r81.0<1;0>:f r181.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r113.0<1;0>:f r181.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r83.0<1;0>:f r183.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r115.0<1;0>:f r183.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r84.0<1;0>:f r181.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r116.0<1;0>:f r181.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r86.0<1;0>:f r183.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r118.0<1;0>:f r183.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r85.0<1;0>:f r181.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r117.0<1;0>:f r181.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r183.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r119.0<1;0>:f r183.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r88.0<1;0>:f r181.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r120.0<1;0>:f r181.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r90.0<1;0>:f r183.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r122.0<1;0>:f r183.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r89.0<1;0>:f r181.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r121.0<1;0>:f r181.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r91.0<1;0>:f r183.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r123.0<1;0>:f r183.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r92.0<1;0>:f r181.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r124.0<1;0>:f r181.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r94.0<1;0>:f r183.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r126.0<1;0>:f r183.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r93.0<1;0>:f r181.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r125.0<1;0>:f r181.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r95.0<1;0>:f r183.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r127.0<1;0>:f r183.7<0>:f {Compacted}
        mad (8|M0) r45.0<1>:f r45.0<1;0>:f acc0.0<1;0>:f r194.0<1>:f {Compacted}
        mad (8|M0) r61.0<1>:f r61.0<1;0>:f acc1.0<1;0>:f r195.0<1>:f {Compacted}
(W&~f0.0) jmpi Ladvance
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 15:uw {A@1}
        sync.nop null {$2.dst}
(W)     add (1|M0) r30.0<1>:ud r30.0<0;1,0>:ud 128:uw
        mad (8|M0) acc0.0<1>:f r3.7<0;0>:f r64.0<1;0>:f r184.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f r3.7<0;0>:f r96.0<1;0>:f r184.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r66.0<1;0>:f r186.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r98.0<1;0>:f r186.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r65.0<1;0>:f r184.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r97.0<1;0>:f r184.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r67.0<1;0>:f r186.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r99.0<1;0>:f r186.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r68.0<1;0>:f r184.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r100.0<1;0>:f r184.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r70.0<1;0>:f r186.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r102.0<1;0>:f r186.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r69.0<1;0>:f r184.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r101.0<1;0>:f r184.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r71.0<1;0>:f r186.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r103.0<1;0>:f r186.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r72.0<1;0>:f r184.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r104.0<1;0>:f r184.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r74.0<1;0>:f r186.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r106.0<1;0>:f r186.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r73.0<1;0>:f r184.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r105.0<1;0>:f r184.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r75.0<1;0>:f r186.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r107.0<1;0>:f r186.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r76.0<1;0>:f r184.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r108.0<1;0>:f r184.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r78.0<1;0>:f r186.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r110.0<1;0>:f r186.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r77.0<1;0>:f r184.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r109.0<1;0>:f r184.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r79.0<1;0>:f r186.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r111.0<1;0>:f r186.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r80.0<1;0>:f r185.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r112.0<1;0>:f r185.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r82.0<1;0>:f r187.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r114.0<1;0>:f r187.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r81.0<1;0>:f r185.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r113.0<1;0>:f r185.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r83.0<1;0>:f r187.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r115.0<1;0>:f r187.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r84.0<1;0>:f r185.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r116.0<1;0>:f r185.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r86.0<1;0>:f r187.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r118.0<1;0>:f r187.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r85.0<1;0>:f r185.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r117.0<1;0>:f r185.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r187.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r119.0<1;0>:f r187.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r88.0<1;0>:f r185.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r120.0<1;0>:f r185.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r90.0<1;0>:f r187.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r122.0<1;0>:f r187.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r89.0<1;0>:f r185.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r121.0<1;0>:f r185.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r91.0<1;0>:f r187.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r123.0<1;0>:f r187.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r92.0<1;0>:f r185.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r124.0<1;0>:f r185.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r94.0<1;0>:f r187.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r126.0<1;0>:f r187.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r93.0<1;0>:f r185.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r125.0<1;0>:f r185.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r95.0<1;0>:f r187.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r127.0<1;0>:f r187.7<0>:f {Compacted}
        mad (8|M0) r46.0<1>:f r46.0<1;0>:f acc0.0<1;0>:f r194.0<1>:f {Compacted}
        mad (8|M0) r62.0<1>:f r62.0<1;0>:f acc1.0<1;0>:f r195.0<1>:f {Compacted}
(W&~f0.0) jmpi Ladvance
        sync.nop null {$3.dst}
(W)     add (1|M0) r31.0<1>:ud r31.0<0;1,0>:ud 128:uw
        mad (8|M0) acc0.0<1>:f r3.7<0;0>:f r64.0<1;0>:f r188.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f r3.7<0;0>:f r96.0<1;0>:f r188.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r66.0<1;0>:f r190.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r98.0<1;0>:f r190.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r65.0<1;0>:f r188.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r97.0<1;0>:f r188.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r67.0<1;0>:f r190.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r99.0<1;0>:f r190.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r68.0<1;0>:f r188.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r100.0<1;0>:f r188.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r70.0<1;0>:f r190.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r102.0<1;0>:f r190.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r69.0<1;0>:f r188.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r101.0<1;0>:f r188.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r71.0<1;0>:f r190.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r103.0<1;0>:f r190.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r72.0<1;0>:f r188.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r104.0<1;0>:f r188.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r74.0<1;0>:f r190.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r106.0<1;0>:f r190.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r73.0<1;0>:f r188.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r105.0<1;0>:f r188.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r75.0<1;0>:f r190.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r107.0<1;0>:f r190.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r76.0<1;0>:f r188.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r108.0<1;0>:f r188.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r78.0<1;0>:f r190.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r110.0<1;0>:f r190.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r77.0<1;0>:f r188.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r109.0<1;0>:f r188.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r79.0<1;0>:f r190.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r111.0<1;0>:f r190.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r80.0<1;0>:f r189.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r112.0<1;0>:f r189.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r82.0<1;0>:f r191.0<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r114.0<1;0>:f r191.0<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r81.0<1;0>:f r189.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r113.0<1;0>:f r189.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r83.0<1;0>:f r191.1<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r115.0<1;0>:f r191.1<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r84.0<1;0>:f r189.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r116.0<1;0>:f r189.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r86.0<1;0>:f r191.2<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r118.0<1;0>:f r191.2<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r85.0<1;0>:f r189.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r117.0<1;0>:f r189.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r87.0<1;0>:f r191.3<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r119.0<1;0>:f r191.3<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r88.0<1;0>:f r189.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r120.0<1;0>:f r189.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r90.0<1;0>:f r191.4<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r122.0<1;0>:f r191.4<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r89.0<1;0>:f r189.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r121.0<1;0>:f r189.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r91.0<1;0>:f r191.5<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r123.0<1;0>:f r191.5<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r92.0<1;0>:f r189.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r124.0<1;0>:f r189.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r94.0<1;0>:f r191.6<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r126.0<1;0>:f r191.6<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r93.0<1;0>:f r189.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r125.0<1;0>:f r189.7<0>:f {Compacted}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r95.0<1;0>:f r191.7<0>:f {Compacted}
        mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r127.0<1;0>:f r191.7<0>:f {Compacted}
        mad (8|M0) r47.0<1>:f r47.0<1;0>:f acc0.0<1;0>:f r194.0<1>:f {Compacted}
        mad (8|M0) r63.0<1>:f r63.0<1;0>:f acc1.0<1;0>:f r195.0<1>:f {Compacted}
Ladvance:
(W)     add (1|M0) r3.6<1>:ud r3.6<0;1,0>:ud 1:uw
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r3.6<0;1,0>:ud 8:uw {I@1}
(W&f0.0) jmpi Lpanel
(W)     add (1|M0) r10.0<1>:ud r10.0<0;1,0>:ud 4352:uw
(W)     add (1|M0) (ne)f0.0 r3.5<1>:d r3.5<0;1,0>:d -1:w {I@1}
(W&f0.0) jmpi Lblock
        sync.nop null {A@1}
// Each active slot receives the eight adjacent FP32 rows from this SIMD8 subgroup.
(W)     mov (1|M0) r16.0<1>:ud r8.0<0;1,0>:ud {A@1}
        mul (8|M0) r65.0<1>:f r32.0<1;1,0>:f -1.442695e+00:f
        sync.nop null {A@1}
        math.exp (8|M0) r66.0<1>:f r65.0<1;1,0>:f {$0}
        add (8|M0) r67.0<1>:f r66.0<1;1,0>:f 1.0:f {$0.dst}
        sync.nop null {A@1}
        math.inv (8|M0) r68.0<1>:f r67.0<1;1,0>:f {$1}
        mul (8|M0) r69.0<1>:f r32.0<1;1,0>:f r68.0<1;1,0>:f {$1.dst}
        mul (8|M0) r96.0<1>:f r69.0<1;1,0>:f r48.0<1;1,0>:f {F@1}
(W)     send.ugm (1|M0) null r16 r96:1 a0.4 0x2200C504 {ExBSO,A@1,$2}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 1:uw {A@1}
(W&~f0.0) jmpi Ldone
(W)     mov (1|M0) r17.0<1>:ud r8.1<0;1,0>:ud {A@1}
        mul (8|M0) r65.0<1>:f r33.0<1;1,0>:f -1.442695e+00:f
        sync.nop null {A@1}
        math.exp (8|M0) r66.0<1>:f r65.0<1;1,0>:f {$0}
        add (8|M0) r67.0<1>:f r66.0<1;1,0>:f 1.0:f {$0.dst}
        sync.nop null {A@1}
        math.inv (8|M0) r68.0<1>:f r67.0<1;1,0>:f {$1}
        mul (8|M0) r69.0<1>:f r33.0<1;1,0>:f r68.0<1;1,0>:f {$1.dst}
        mul (8|M0) r97.0<1>:f r69.0<1;1,0>:f r49.0<1;1,0>:f {F@1}
(W)     send.ugm (1|M0) null r17 r97:1 a0.4 0x2200C504 {ExBSO,A@1,$3}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 2:uw {A@1}
(W&~f0.0) jmpi Ldone
(W)     mov (1|M0) r18.0<1>:ud r8.2<0;1,0>:ud {A@1}
        mul (8|M0) r65.0<1>:f r34.0<1;1,0>:f -1.442695e+00:f
        sync.nop null {A@1}
        math.exp (8|M0) r66.0<1>:f r65.0<1;1,0>:f {$0}
        add (8|M0) r67.0<1>:f r66.0<1;1,0>:f 1.0:f {$0.dst}
        sync.nop null {A@1}
        math.inv (8|M0) r68.0<1>:f r67.0<1;1,0>:f {$1}
        mul (8|M0) r69.0<1>:f r34.0<1;1,0>:f r68.0<1;1,0>:f {$1.dst}
        mul (8|M0) r98.0<1>:f r69.0<1;1,0>:f r50.0<1;1,0>:f {F@1}
(W)     send.ugm (1|M0) null r18 r98:1 a0.4 0x2200C504 {ExBSO,A@1,$4}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 3:uw {A@1}
(W&~f0.0) jmpi Ldone
(W)     mov (1|M0) r19.0<1>:ud r8.3<0;1,0>:ud {A@1}
        mul (8|M0) r65.0<1>:f r35.0<1;1,0>:f -1.442695e+00:f
        sync.nop null {A@1}
        math.exp (8|M0) r66.0<1>:f r65.0<1;1,0>:f {$0}
        add (8|M0) r67.0<1>:f r66.0<1;1,0>:f 1.0:f {$0.dst}
        sync.nop null {A@1}
        math.inv (8|M0) r68.0<1>:f r67.0<1;1,0>:f {$1}
        mul (8|M0) r69.0<1>:f r35.0<1;1,0>:f r68.0<1;1,0>:f {$1.dst}
        mul (8|M0) r99.0<1>:f r69.0<1;1,0>:f r51.0<1;1,0>:f {F@1}
(W)     send.ugm (1|M0) null r19 r99:1 a0.4 0x2200C504 {ExBSO,A@1,$5}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 4:uw {A@1}
(W&~f0.0) jmpi Ldone
(W)     mov (1|M0) r20.0<1>:ud r8.4<0;1,0>:ud {A@1}
        mul (8|M0) r65.0<1>:f r36.0<1;1,0>:f -1.442695e+00:f
        sync.nop null {A@1}
        math.exp (8|M0) r66.0<1>:f r65.0<1;1,0>:f {$0}
        add (8|M0) r67.0<1>:f r66.0<1;1,0>:f 1.0:f {$0.dst}
        sync.nop null {A@1}
        math.inv (8|M0) r68.0<1>:f r67.0<1;1,0>:f {$1}
        mul (8|M0) r69.0<1>:f r36.0<1;1,0>:f r68.0<1;1,0>:f {$1.dst}
        mul (8|M0) r100.0<1>:f r69.0<1;1,0>:f r52.0<1;1,0>:f {F@1}
(W)     send.ugm (1|M0) null r20 r100:1 a0.4 0x2200C504 {ExBSO,A@1,$6}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 5:uw {A@1}
(W&~f0.0) jmpi Ldone
(W)     mov (1|M0) r21.0<1>:ud r8.5<0;1,0>:ud {A@1}
        mul (8|M0) r65.0<1>:f r37.0<1;1,0>:f -1.442695e+00:f
        sync.nop null {A@1}
        math.exp (8|M0) r66.0<1>:f r65.0<1;1,0>:f {$0}
        add (8|M0) r67.0<1>:f r66.0<1;1,0>:f 1.0:f {$0.dst}
        sync.nop null {A@1}
        math.inv (8|M0) r68.0<1>:f r67.0<1;1,0>:f {$1}
        mul (8|M0) r69.0<1>:f r37.0<1;1,0>:f r68.0<1;1,0>:f {$1.dst}
        mul (8|M0) r101.0<1>:f r69.0<1;1,0>:f r53.0<1;1,0>:f {F@1}
(W)     send.ugm (1|M0) null r21 r101:1 a0.4 0x2200C504 {ExBSO,A@1,$7}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 6:uw {A@1}
(W&~f0.0) jmpi Ldone
(W)     mov (1|M0) r22.0<1>:ud r8.6<0;1,0>:ud {A@1}
        mul (8|M0) r65.0<1>:f r38.0<1;1,0>:f -1.442695e+00:f
        sync.nop null {A@1}
        math.exp (8|M0) r66.0<1>:f r65.0<1;1,0>:f {$0}
        add (8|M0) r67.0<1>:f r66.0<1;1,0>:f 1.0:f {$0.dst}
        sync.nop null {A@1}
        math.inv (8|M0) r68.0<1>:f r67.0<1;1,0>:f {$1}
        mul (8|M0) r69.0<1>:f r38.0<1;1,0>:f r68.0<1;1,0>:f {$1.dst}
        mul (8|M0) r102.0<1>:f r69.0<1;1,0>:f r54.0<1;1,0>:f {F@1}
(W)     send.ugm (1|M0) null r22 r102:1 a0.4 0x2200C504 {ExBSO,A@1,$8}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 7:uw {A@1}
(W&~f0.0) jmpi Ldone
(W)     mov (1|M0) r23.0<1>:ud r8.7<0;1,0>:ud {A@1}
        mul (8|M0) r65.0<1>:f r39.0<1;1,0>:f -1.442695e+00:f
        sync.nop null {A@1}
        math.exp (8|M0) r66.0<1>:f r65.0<1;1,0>:f {$0}
        add (8|M0) r67.0<1>:f r66.0<1;1,0>:f 1.0:f {$0.dst}
        sync.nop null {A@1}
        math.inv (8|M0) r68.0<1>:f r67.0<1;1,0>:f {$1}
        mul (8|M0) r69.0<1>:f r39.0<1;1,0>:f r68.0<1;1,0>:f {$1.dst}
        mul (8|M0) r103.0<1>:f r69.0<1;1,0>:f r55.0<1;1,0>:f {F@1}
(W)     send.ugm (1|M0) null r23 r103:1 a0.4 0x2200C504 {ExBSO,A@1,$9}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 8:uw {A@1}
(W&~f0.0) jmpi Ldone
(W)     mov (1|M0) r24.0<1>:ud r9.0<0;1,0>:ud {A@1}
        mul (8|M0) r65.0<1>:f r40.0<1;1,0>:f -1.442695e+00:f
        sync.nop null {A@1}
        math.exp (8|M0) r66.0<1>:f r65.0<1;1,0>:f {$0}
        add (8|M0) r67.0<1>:f r66.0<1;1,0>:f 1.0:f {$0.dst}
        sync.nop null {A@1}
        math.inv (8|M0) r68.0<1>:f r67.0<1;1,0>:f {$1}
        mul (8|M0) r69.0<1>:f r40.0<1;1,0>:f r68.0<1;1,0>:f {$1.dst}
        mul (8|M0) r104.0<1>:f r69.0<1;1,0>:f r56.0<1;1,0>:f {F@1}
(W)     send.ugm (1|M0) null r24 r104:1 a0.4 0x2200C504 {ExBSO,A@1,$10}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 9:uw {A@1}
(W&~f0.0) jmpi Ldone
(W)     mov (1|M0) r25.0<1>:ud r9.1<0;1,0>:ud {A@1}
        mul (8|M0) r65.0<1>:f r41.0<1;1,0>:f -1.442695e+00:f
        sync.nop null {A@1}
        math.exp (8|M0) r66.0<1>:f r65.0<1;1,0>:f {$0}
        add (8|M0) r67.0<1>:f r66.0<1;1,0>:f 1.0:f {$0.dst}
        sync.nop null {A@1}
        math.inv (8|M0) r68.0<1>:f r67.0<1;1,0>:f {$1}
        mul (8|M0) r69.0<1>:f r41.0<1;1,0>:f r68.0<1;1,0>:f {$1.dst}
        mul (8|M0) r105.0<1>:f r69.0<1;1,0>:f r57.0<1;1,0>:f {F@1}
(W)     send.ugm (1|M0) null r25 r105:1 a0.4 0x2200C504 {ExBSO,A@1,$11}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 10:uw {A@1}
(W&~f0.0) jmpi Ldone
(W)     mov (1|M0) r26.0<1>:ud r9.2<0;1,0>:ud {A@1}
        mul (8|M0) r65.0<1>:f r42.0<1;1,0>:f -1.442695e+00:f
        sync.nop null {A@1}
        math.exp (8|M0) r66.0<1>:f r65.0<1;1,0>:f {$0}
        add (8|M0) r67.0<1>:f r66.0<1;1,0>:f 1.0:f {$0.dst}
        sync.nop null {A@1}
        math.inv (8|M0) r68.0<1>:f r67.0<1;1,0>:f {$1}
        mul (8|M0) r69.0<1>:f r42.0<1;1,0>:f r68.0<1;1,0>:f {$1.dst}
        mul (8|M0) r106.0<1>:f r69.0<1;1,0>:f r58.0<1;1,0>:f {F@1}
(W)     send.ugm (1|M0) null r26 r106:1 a0.4 0x2200C504 {ExBSO,A@1,$12}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 11:uw {A@1}
(W&~f0.0) jmpi Ldone
(W)     mov (1|M0) r27.0<1>:ud r9.3<0;1,0>:ud {A@1}
        mul (8|M0) r65.0<1>:f r43.0<1;1,0>:f -1.442695e+00:f
        sync.nop null {A@1}
        math.exp (8|M0) r66.0<1>:f r65.0<1;1,0>:f {$0}
        add (8|M0) r67.0<1>:f r66.0<1;1,0>:f 1.0:f {$0.dst}
        sync.nop null {A@1}
        math.inv (8|M0) r68.0<1>:f r67.0<1;1,0>:f {$1}
        mul (8|M0) r69.0<1>:f r43.0<1;1,0>:f r68.0<1;1,0>:f {$1.dst}
        mul (8|M0) r107.0<1>:f r69.0<1;1,0>:f r59.0<1;1,0>:f {F@1}
(W)     send.ugm (1|M0) null r27 r107:1 a0.4 0x2200C504 {ExBSO,A@1,$13}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 12:uw {A@1}
(W&~f0.0) jmpi Ldone
(W)     mov (1|M0) r28.0<1>:ud r9.4<0;1,0>:ud {A@1}
        mul (8|M0) r65.0<1>:f r44.0<1;1,0>:f -1.442695e+00:f
        sync.nop null {A@1}
        math.exp (8|M0) r66.0<1>:f r65.0<1;1,0>:f {$0}
        add (8|M0) r67.0<1>:f r66.0<1;1,0>:f 1.0:f {$0.dst}
        sync.nop null {A@1}
        math.inv (8|M0) r68.0<1>:f r67.0<1;1,0>:f {$1}
        mul (8|M0) r69.0<1>:f r44.0<1;1,0>:f r68.0<1;1,0>:f {$1.dst}
        mul (8|M0) r108.0<1>:f r69.0<1;1,0>:f r60.0<1;1,0>:f {F@1}
(W)     send.ugm (1|M0) null r28 r108:1 a0.4 0x2200C504 {ExBSO,A@1,$14}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 13:uw {A@1}
(W&~f0.0) jmpi Ldone
(W)     mov (1|M0) r29.0<1>:ud r9.5<0;1,0>:ud {A@1}
        mul (8|M0) r65.0<1>:f r45.0<1;1,0>:f -1.442695e+00:f
        sync.nop null {A@1}
        math.exp (8|M0) r66.0<1>:f r65.0<1;1,0>:f {$0}
        add (8|M0) r67.0<1>:f r66.0<1;1,0>:f 1.0:f {$0.dst}
        sync.nop null {A@1}
        math.inv (8|M0) r68.0<1>:f r67.0<1;1,0>:f {$1}
        mul (8|M0) r69.0<1>:f r45.0<1;1,0>:f r68.0<1;1,0>:f {$1.dst}
        mul (8|M0) r109.0<1>:f r69.0<1;1,0>:f r61.0<1;1,0>:f {F@1}
(W)     send.ugm (1|M0) null r29 r109:1 a0.4 0x2200C504 {ExBSO,A@1,$15}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 14:uw {A@1}
(W&~f0.0) jmpi Ldone
(W)     mov (1|M0) r30.0<1>:ud r9.6<0;1,0>:ud {A@1}
        mul (8|M0) r65.0<1>:f r46.0<1;1,0>:f -1.442695e+00:f
        sync.nop null {A@1}
        math.exp (8|M0) r66.0<1>:f r65.0<1;1,0>:f {$0}
        add (8|M0) r67.0<1>:f r66.0<1;1,0>:f 1.0:f {$0.dst}
        sync.nop null {A@1}
        math.inv (8|M0) r68.0<1>:f r67.0<1;1,0>:f {$1}
        mul (8|M0) r69.0<1>:f r46.0<1;1,0>:f r68.0<1;1,0>:f {$1.dst}
        mul (8|M0) r110.0<1>:f r69.0<1;1,0>:f r62.0<1;1,0>:f {F@1}
(W)     send.ugm (1|M0) null r30 r110:1 a0.4 0x2200C504 {ExBSO,A@1,$2}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.1<0;1,0>:ud 15:uw {A@1}
(W&~f0.0) jmpi Ldone
(W)     mov (1|M0) r31.0<1>:ud r9.7<0;1,0>:ud {A@1}
        mul (8|M0) r65.0<1>:f r47.0<1;1,0>:f -1.442695e+00:f
        sync.nop null {A@1}
        math.exp (8|M0) r66.0<1>:f r65.0<1;1,0>:f {$0}
        add (8|M0) r67.0<1>:f r66.0<1;1,0>:f 1.0:f {$0.dst}
        sync.nop null {A@1}
        math.inv (8|M0) r68.0<1>:f r67.0<1;1,0>:f {$1}
        mul (8|M0) r69.0<1>:f r47.0<1;1,0>:f r68.0<1;1,0>:f {$1.dst}
        mul (8|M0) r111.0<1>:f r69.0<1;1,0>:f r63.0<1;1,0>:f {F@1}
(W)     send.ugm (1|M0) null r31 r111:1 a0.4 0x2200C504 {ExBSO,A@1,$3}
Ldone:
(W)     send.gtwy (1|M0) null r240 null:0 0x0 0x02000010 {EOT,A@1}
