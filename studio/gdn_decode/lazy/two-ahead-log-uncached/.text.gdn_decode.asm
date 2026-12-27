// gdn_decode with lazy state writes: the shipped kernel, which stores the state only on some tokens.
// Two more arguments: log, as gdn_replay's ([half][8][head][272 floats]: 128 of K in register order, 128 deltas,
// the decay, padding), and pending = {owed, half, store}. The kernel applies records 0 .. owed-1 of `half` to the
// registers, in order, with the arithmetic of the token that made them, then does its token. With store != 0 the state
// goes to memory (and owes nothing after that); else the token's K, deltas and decay become record `owed`.
// Two records a pass: both are loaded together (the second only if two are left), K into r96..127 where the token's
// own K and Q go later, and applied in order. The log is written past the caches (setting 1).
// r13: pending {owed, half, store}, then r13.4 = part * 4 bytes (row in head), r13.6/.7 = address of the next record.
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
// log and pending, before r3 takes the lane offsets.
(W)     mov (2|M0) r29.0<1>:ud r3.0<1;1,0>:ud
(W)     mov (2|M0) r30.0<1>:ud r3.2<1;1,0>:ud
(W)     send.ugm (1|M0) r13 r30 null:0 0x0 0x0210B580 {A@1,$3}
(W)     addc (1|M0) r7.0<1>:ud r2.6<0;1,0>:ud 0x4:ud {AccWrEn,A@1}
(W)     mov (1|M0) r31.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r7.1<1>:ud r31.0<0;1,0>:ud r2.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r6 r7 null:0 0x0 0x02108580 {A@1,$2}
(W)     shl (1|M0) r5.0<1>:ud r0.1<0;1,0>:ud 4:w
(W)     mov (1|M0) r5.1<1>:ud r0.8<0;1,0>:ub
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud {I@1}
(W)     mul (1|M0) r5.0<1>:d r5.0<0;1,0>:d 4:w {I@1}
(W)     shl (1|M0) r5.2<1>:ud r0.6<0;1,0>:ud 7:w
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.2<0;1,0>:ud {I@1}
        sync.nop null {$3.dst}
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r6.0<0;1,0>:ud 0:w {$2.dst}
(W&f0.0) jmpi Ldone
// This thread's record: log + half * 278528 (8 records of 34816) + head * 1088.
(W)     and (1|M0) r13.4<1>:ud r5.0<0;1,0>:ud 127:w {A@1}
(W)     shl (1|M0) r13.4<1>:ud r13.4<0;1,0>:ud 2:w {I@1}
(W)     mul (1|M0) r13.5<1>:d r0.6<0;1,0>:d 1088:w
(W)     mul (1|M0) r13.6<1>:d r13.1<0;1,0>:d 17:w
(W)     shl (1|M0) r13.6<1>:ud r13.6<0;1,0>:ud 14:w {I@1}
(W)     add (1|M0) r13.5<1>:ud r13.5<0;1,0>:ud r13.6<0;1,0>:ud {I@1}
(W)     add (1|M0) r13.6<1>:ud r29.0<0;1,0>:ud r13.5<0;1,0>:ud {I@1}
(W)     cmp (1|M0) (lt)f0.0 r23.0<1>:ud r13.6<0;1,0>:ud r13.5<0;1,0>:ud {I@1}
(W)     and (1|M0) r23.0<1>:ud r23.0<0;1,0>:ud 1:w {I@1}
(W)     add (1|M0) r13.7<1>:ud r29.1<0;1,0>:ud r23.0<0;1,0>:ud {I@1}
// A token: x advances by (2 key_heads + heads) * 512 bytes, y and deltas by heads * 512, the gates by heads * 4.
(W)     mov (1|M0) r6.2<1>:ud 16384:w
(W)     mov (1|M0) r6.3<1>:ud 128:w
(W)     mov (1|M0) r5.3<1>:ud 16384:w
(W)     add (1|M0) r6.1<1>:ud r6.2<0;1,0>:ud r5.3<0;1,0>:ud {I@1}
(W)     shl (1|M0) r6.6<1>:ud r5.0<0;1,0>:ud 9:w
(W)     shl (1|M0) r24.0<1>:ud r5.0<0;1,0>:ud 2:w
(W)     add (1|M0) r25.0<1>:ud r24.0<0;1,0>:ud r5.3<0;1,0>:ud {I@1}
// key = head % 16.
(W)     and (1|M0) r28.3<1>:ud r0.6<0;1,0>:ud 15:w
(W)     shl (1|M0) r28.3<1>:ud r28.3<0;1,0>:ud 9:w {I@1}
(W)     mov (1|M0) r28.4<1>:ud 8192:w
        mov (8|M0) r27.0<1>:uw 0x76543210:v
        shl (8|M0) r3.0<1>:ud r27.0<1;1,0>:uw 4:w {I@1}
(W)     mov (1|M0) r26.3<1>:ud r28.3<0;1,0>:ud
(W)     add (1|M0) r26.4<1>:ud r28.3<0;1,0>:ud r28.4<0;1,0>:ud {I@1}
// Six pointers advance together: r12 low halves, r14 high halves, r15 a token: alpha, beta, values, Q, K, y.
(W)     shl (1|M0) r26.0<1>:ud r0.6<0;1,0>:ud 2:w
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
(W)     shl (1|M0) r5.4<1>:ud r0.6<0;1,0>:ud 2:w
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
// Replay: the owed records onto the registers, oldest first, s = fma(k, delta, s * decay). Two records a pass:
// bank A = r96..111 (K), r18 (deltas), r20 (decay); bank B = r112..127, r19, r21. A pass asks for them when row 0 and
// half of row 1 of the state are in, so that the rest of the state arrives while the records do.
(W)     cmp (1|M0) (eq)f0.1 null<1>:ud r13.0<0;1,0>:ud 0:w {A@1}
(W&f0.1) jmpi Lreplayed
// The records go into r96..127, the addresses of state loads $6..$15: those must have read them ($0..$5 are waited for below).
        sync.allrd ($6,$7,$8,$9,$10,$11,$12,$13,$14,$15)
Lreplay:
        sync.allwr ($0,$1,$2,$3,$4,$5)
        sync.nop null {A@1}
// Addresses. A: K at r22, deltas r24, decay r26. B, one record on: r23, r25, r27. Scalar carries by compare.
(W)     mov (2|M0) r22.0<1>:ud r13.6<1;1,0>:ud
(W)     add (1|M0) r23.0<1>:ud r13.6<0;1,0>:ud 0x8800:uw
(W)     cmp (1|M0) (lt)f0.0 r30.0<1>:ud r23.0<0;1,0>:ud 0x8800:ud {I@1}
(W)     and (1|M0) r30.0<1>:ud r30.0<0;1,0>:ud 1:w {I@1}
(W)     add (1|M0) r23.1<1>:ud r13.7<0;1,0>:ud r30.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r28.0<1>:ud r13.4<0;1,0>:ud 512:w
(W)     add (1|M0) r24.0<1>:ud r22.0<0;1,0>:ud r28.0<0;1,0>:ud {I@1}
(W)     cmp (1|M0) (lt)f0.0 r30.0<1>:ud r24.0<0;1,0>:ud r28.0<0;1,0>:ud {I@1}
(W)     and (1|M0) r30.0<1>:ud r30.0<0;1,0>:ud 1:w {I@1}
(W)     add (1|M0) r24.1<1>:ud r22.1<0;1,0>:ud r30.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r25.0<1>:ud r23.0<0;1,0>:ud r28.0<0;1,0>:ud
(W)     cmp (1|M0) (lt)f0.0 r30.0<1>:ud r25.0<0;1,0>:ud r28.0<0;1,0>:ud {I@1}
(W)     and (1|M0) r30.0<1>:ud r30.0<0;1,0>:ud 1:w {I@1}
(W)     add (1|M0) r25.1<1>:ud r23.1<0;1,0>:ud r30.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r26.0<1>:ud r22.0<0;1,0>:ud 0x400:uw
(W)     cmp (1|M0) (lt)f0.0 r30.0<1>:ud r26.0<0;1,0>:ud 0x400:ud {I@1}
(W)     and (1|M0) r30.0<1>:ud r30.0<0;1,0>:ud 1:w {I@1}
(W)     add (1|M0) r26.1<1>:ud r22.1<0;1,0>:ud r30.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r27.0<1>:ud r23.0<0;1,0>:ud 0x400:uw
(W)     cmp (1|M0) (lt)f0.0 r30.0<1>:ud r27.0<0;1,0>:ud 0x400:ud {I@1}
(W)     and (1|M0) r30.0<1>:ud r30.0<0;1,0>:ud 1:w {I@1}
(W)     add (1|M0) r27.1<1>:ud r23.1<0;1,0>:ud r30.0<0;1,0>:ud {I@1}
// f0.1: there is a second record.
(W)     cmp (1|M0) (ge)f0.1 null<1>:ud r13.0<0;1,0>:ud 2:w
(W)     send.ugm (1|M0) r96 r22 null:0 0x0 0x0300F780 {A@1,$0}
(W)     send.ugm (1|M0) r18 r24 null:0 0x0 0x0210B580 {$1}
(W)     send.ugm (1|M0) r20 r26 null:0 0x0 0x02108580 {$2}
(W&f0.1) send.ugm (1|M0) r112 r23 null:0 0x0 0x0300F780 {$3}
(W&f0.1) send.ugm (1|M0) r19 r25 null:0 0x0 0x0210B580 {$4}
(W&f0.1) send.ugm (1|M0) r21 r27 null:0 0x0 0x02108580 {$5}
        sync.allwr ($0,$1,$2,$3,$4,$5)
        mul (8|M0) acc0.0<1>:f r32.0<1;1,0>:f r20.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r33.0<1;1,0>:f r20.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r34.0<1;1,0>:f r20.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r35.0<1;1,0>:f r20.0<0;1,0>:f
        mad (8|M0) r32.0<1>:f acc0.0<1;0>:f r96.0<1;0>:f r18.0<0>:f
        mad (8|M0) r33.0<1>:f acc1.0<1;0>:f r97.0<1;0>:f r18.0<0>:f
        mad (8|M0) r34.0<1>:f acc2.0<1;0>:f r98.0<1;0>:f r18.0<0>:f
        mad (8|M0) r35.0<1>:f acc3.0<1;0>:f r99.0<1;0>:f r18.0<0>:f
        mul (8|M0) acc0.0<1>:f r36.0<1;1,0>:f r20.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r37.0<1;1,0>:f r20.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r38.0<1;1,0>:f r20.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r39.0<1;1,0>:f r20.0<0;1,0>:f
        mad (8|M0) r36.0<1>:f acc0.0<1;0>:f r100.0<1;0>:f r18.0<0>:f
        mad (8|M0) r37.0<1>:f acc1.0<1;0>:f r101.0<1;0>:f r18.0<0>:f
        mad (8|M0) r38.0<1>:f acc2.0<1;0>:f r102.0<1;0>:f r18.0<0>:f
        mad (8|M0) r39.0<1>:f acc3.0<1;0>:f r103.0<1;0>:f r18.0<0>:f
        mul (8|M0) acc0.0<1>:f r40.0<1;1,0>:f r20.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r41.0<1;1,0>:f r20.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r42.0<1;1,0>:f r20.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r43.0<1;1,0>:f r20.0<0;1,0>:f
        mad (8|M0) r40.0<1>:f acc0.0<1;0>:f r104.0<1;0>:f r18.0<0>:f
        mad (8|M0) r41.0<1>:f acc1.0<1;0>:f r105.0<1;0>:f r18.0<0>:f
        mad (8|M0) r42.0<1>:f acc2.0<1;0>:f r106.0<1;0>:f r18.0<0>:f
        mad (8|M0) r43.0<1>:f acc3.0<1;0>:f r107.0<1;0>:f r18.0<0>:f
        mul (8|M0) acc0.0<1>:f r44.0<1;1,0>:f r20.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r45.0<1;1,0>:f r20.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r46.0<1;1,0>:f r20.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r20.0<0;1,0>:f
        mad (8|M0) r44.0<1>:f acc0.0<1;0>:f r108.0<1;0>:f r18.0<0>:f
        mad (8|M0) r45.0<1>:f acc1.0<1;0>:f r109.0<1;0>:f r18.0<0>:f
        mad (8|M0) r46.0<1>:f acc2.0<1;0>:f r110.0<1;0>:f r18.0<0>:f
        mad (8|M0) r47.0<1>:f acc3.0<1;0>:f r111.0<1;0>:f r18.0<0>:f
        sync.allwr ($6,$7)
        mul (8|M0) acc0.0<1>:f r48.0<1;1,0>:f r20.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r49.0<1;1,0>:f r20.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r50.0<1;1,0>:f r20.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r51.0<1;1,0>:f r20.0<0;1,0>:f
        mad (8|M0) r48.0<1>:f acc0.0<1;0>:f r96.0<1;0>:f r18.1<0>:f
        mad (8|M0) r49.0<1>:f acc1.0<1;0>:f r97.0<1;0>:f r18.1<0>:f
        mad (8|M0) r50.0<1>:f acc2.0<1;0>:f r98.0<1;0>:f r18.1<0>:f
        mad (8|M0) r51.0<1>:f acc3.0<1;0>:f r99.0<1;0>:f r18.1<0>:f
        mul (8|M0) acc0.0<1>:f r52.0<1;1,0>:f r20.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r53.0<1;1,0>:f r20.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r54.0<1;1,0>:f r20.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r55.0<1;1,0>:f r20.0<0;1,0>:f
        mad (8|M0) r52.0<1>:f acc0.0<1;0>:f r100.0<1;0>:f r18.1<0>:f
        mad (8|M0) r53.0<1>:f acc1.0<1;0>:f r101.0<1;0>:f r18.1<0>:f
        mad (8|M0) r54.0<1>:f acc2.0<1;0>:f r102.0<1;0>:f r18.1<0>:f
        mad (8|M0) r55.0<1>:f acc3.0<1;0>:f r103.0<1;0>:f r18.1<0>:f
        mul (8|M0) acc0.0<1>:f r56.0<1;1,0>:f r20.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r57.0<1;1,0>:f r20.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r58.0<1;1,0>:f r20.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r59.0<1;1,0>:f r20.0<0;1,0>:f
        mad (8|M0) r56.0<1>:f acc0.0<1;0>:f r104.0<1;0>:f r18.1<0>:f
        mad (8|M0) r57.0<1>:f acc1.0<1;0>:f r105.0<1;0>:f r18.1<0>:f
        mad (8|M0) r58.0<1>:f acc2.0<1;0>:f r106.0<1;0>:f r18.1<0>:f
        mad (8|M0) r59.0<1>:f acc3.0<1;0>:f r107.0<1;0>:f r18.1<0>:f
        mul (8|M0) acc0.0<1>:f r60.0<1;1,0>:f r20.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r61.0<1;1,0>:f r20.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r62.0<1;1,0>:f r20.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r63.0<1;1,0>:f r20.0<0;1,0>:f
        mad (8|M0) r60.0<1>:f acc0.0<1;0>:f r108.0<1;0>:f r18.1<0>:f
        mad (8|M0) r61.0<1>:f acc1.0<1;0>:f r109.0<1;0>:f r18.1<0>:f
        mad (8|M0) r62.0<1>:f acc2.0<1;0>:f r110.0<1;0>:f r18.1<0>:f
        mad (8|M0) r63.0<1>:f acc3.0<1;0>:f r111.0<1;0>:f r18.1<0>:f
        sync.allwr ($8,$9,$10,$11)
        mul (8|M0) acc0.0<1>:f r64.0<1;1,0>:f r20.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r65.0<1;1,0>:f r20.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r66.0<1;1,0>:f r20.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r67.0<1;1,0>:f r20.0<0;1,0>:f
        mad (8|M0) r64.0<1>:f acc0.0<1;0>:f r96.0<1;0>:f r18.2<0>:f
        mad (8|M0) r65.0<1>:f acc1.0<1;0>:f r97.0<1;0>:f r18.2<0>:f
        mad (8|M0) r66.0<1>:f acc2.0<1;0>:f r98.0<1;0>:f r18.2<0>:f
        mad (8|M0) r67.0<1>:f acc3.0<1;0>:f r99.0<1;0>:f r18.2<0>:f
        mul (8|M0) acc0.0<1>:f r68.0<1;1,0>:f r20.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r69.0<1;1,0>:f r20.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r70.0<1;1,0>:f r20.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r71.0<1;1,0>:f r20.0<0;1,0>:f
        mad (8|M0) r68.0<1>:f acc0.0<1;0>:f r100.0<1;0>:f r18.2<0>:f
        mad (8|M0) r69.0<1>:f acc1.0<1;0>:f r101.0<1;0>:f r18.2<0>:f
        mad (8|M0) r70.0<1>:f acc2.0<1;0>:f r102.0<1;0>:f r18.2<0>:f
        mad (8|M0) r71.0<1>:f acc3.0<1;0>:f r103.0<1;0>:f r18.2<0>:f
        mul (8|M0) acc0.0<1>:f r72.0<1;1,0>:f r20.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r73.0<1;1,0>:f r20.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r74.0<1;1,0>:f r20.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r75.0<1;1,0>:f r20.0<0;1,0>:f
        mad (8|M0) r72.0<1>:f acc0.0<1;0>:f r104.0<1;0>:f r18.2<0>:f
        mad (8|M0) r73.0<1>:f acc1.0<1;0>:f r105.0<1;0>:f r18.2<0>:f
        mad (8|M0) r74.0<1>:f acc2.0<1;0>:f r106.0<1;0>:f r18.2<0>:f
        mad (8|M0) r75.0<1>:f acc3.0<1;0>:f r107.0<1;0>:f r18.2<0>:f
        mul (8|M0) acc0.0<1>:f r76.0<1;1,0>:f r20.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r77.0<1;1,0>:f r20.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r78.0<1;1,0>:f r20.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r79.0<1;1,0>:f r20.0<0;1,0>:f
        mad (8|M0) r76.0<1>:f acc0.0<1;0>:f r108.0<1;0>:f r18.2<0>:f
        mad (8|M0) r77.0<1>:f acc1.0<1;0>:f r109.0<1;0>:f r18.2<0>:f
        mad (8|M0) r78.0<1>:f acc2.0<1;0>:f r110.0<1;0>:f r18.2<0>:f
        mad (8|M0) r79.0<1>:f acc3.0<1;0>:f r111.0<1;0>:f r18.2<0>:f
        sync.allwr ($12,$13,$14,$15)
        mul (8|M0) acc0.0<1>:f r80.0<1;1,0>:f r20.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r81.0<1;1,0>:f r20.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r82.0<1;1,0>:f r20.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r83.0<1;1,0>:f r20.0<0;1,0>:f
        mad (8|M0) r80.0<1>:f acc0.0<1;0>:f r96.0<1;0>:f r18.3<0>:f
        mad (8|M0) r81.0<1>:f acc1.0<1;0>:f r97.0<1;0>:f r18.3<0>:f
        mad (8|M0) r82.0<1>:f acc2.0<1;0>:f r98.0<1;0>:f r18.3<0>:f
        mad (8|M0) r83.0<1>:f acc3.0<1;0>:f r99.0<1;0>:f r18.3<0>:f
        mul (8|M0) acc0.0<1>:f r84.0<1;1,0>:f r20.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r85.0<1;1,0>:f r20.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r86.0<1;1,0>:f r20.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r87.0<1;1,0>:f r20.0<0;1,0>:f
        mad (8|M0) r84.0<1>:f acc0.0<1;0>:f r100.0<1;0>:f r18.3<0>:f
        mad (8|M0) r85.0<1>:f acc1.0<1;0>:f r101.0<1;0>:f r18.3<0>:f
        mad (8|M0) r86.0<1>:f acc2.0<1;0>:f r102.0<1;0>:f r18.3<0>:f
        mad (8|M0) r87.0<1>:f acc3.0<1;0>:f r103.0<1;0>:f r18.3<0>:f
        mul (8|M0) acc0.0<1>:f r88.0<1;1,0>:f r20.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r89.0<1;1,0>:f r20.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r90.0<1;1,0>:f r20.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r91.0<1;1,0>:f r20.0<0;1,0>:f
        mad (8|M0) r88.0<1>:f acc0.0<1;0>:f r104.0<1;0>:f r18.3<0>:f
        mad (8|M0) r89.0<1>:f acc1.0<1;0>:f r105.0<1;0>:f r18.3<0>:f
        mad (8|M0) r90.0<1>:f acc2.0<1;0>:f r106.0<1;0>:f r18.3<0>:f
        mad (8|M0) r91.0<1>:f acc3.0<1;0>:f r107.0<1;0>:f r18.3<0>:f
        mul (8|M0) acc0.0<1>:f r92.0<1;1,0>:f r20.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r93.0<1;1,0>:f r20.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r94.0<1;1,0>:f r20.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r95.0<1;1,0>:f r20.0<0;1,0>:f
        mad (8|M0) r92.0<1>:f acc0.0<1;0>:f r108.0<1;0>:f r18.3<0>:f
        mad (8|M0) r93.0<1>:f acc1.0<1;0>:f r109.0<1;0>:f r18.3<0>:f
        mad (8|M0) r94.0<1>:f acc2.0<1;0>:f r110.0<1;0>:f r18.3<0>:f
        mad (8|M0) r95.0<1>:f acc3.0<1;0>:f r111.0<1;0>:f r18.3<0>:f
// Past record A. r13.6/.7 ends past the replayed ones, where this token's record goes.
(W)     add (1|M0) r13.6<1>:ud r13.6<0;1,0>:ud 0x8800:uw
(W)     cmp (1|M0) (lt)f0.0 r30.0<1>:ud r13.6<0;1,0>:ud 0x8800:ud {I@1}
(W)     and (1|M0) r30.0<1>:ud r30.0<0;1,0>:ud 1:w {I@1}
(W)     add (1|M0) r13.7<1>:ud r13.7<0;1,0>:ud r30.0<0;1,0>:ud {I@1}
(W&~f0.1) jmpi Lreplayed
        sync.nop null {A@1}
        mul (8|M0) acc0.0<1>:f r32.0<1;1,0>:f r21.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r33.0<1;1,0>:f r21.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r34.0<1;1,0>:f r21.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r35.0<1;1,0>:f r21.0<0;1,0>:f
        mad (8|M0) r32.0<1>:f acc0.0<1;0>:f r112.0<1;0>:f r19.0<0>:f
        mad (8|M0) r33.0<1>:f acc1.0<1;0>:f r113.0<1;0>:f r19.0<0>:f
        mad (8|M0) r34.0<1>:f acc2.0<1;0>:f r114.0<1;0>:f r19.0<0>:f
        mad (8|M0) r35.0<1>:f acc3.0<1;0>:f r115.0<1;0>:f r19.0<0>:f
        mul (8|M0) acc0.0<1>:f r36.0<1;1,0>:f r21.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r37.0<1;1,0>:f r21.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r38.0<1;1,0>:f r21.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r39.0<1;1,0>:f r21.0<0;1,0>:f
        mad (8|M0) r36.0<1>:f acc0.0<1;0>:f r116.0<1;0>:f r19.0<0>:f
        mad (8|M0) r37.0<1>:f acc1.0<1;0>:f r117.0<1;0>:f r19.0<0>:f
        mad (8|M0) r38.0<1>:f acc2.0<1;0>:f r118.0<1;0>:f r19.0<0>:f
        mad (8|M0) r39.0<1>:f acc3.0<1;0>:f r119.0<1;0>:f r19.0<0>:f
        mul (8|M0) acc0.0<1>:f r40.0<1;1,0>:f r21.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r41.0<1;1,0>:f r21.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r42.0<1;1,0>:f r21.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r43.0<1;1,0>:f r21.0<0;1,0>:f
        mad (8|M0) r40.0<1>:f acc0.0<1;0>:f r120.0<1;0>:f r19.0<0>:f
        mad (8|M0) r41.0<1>:f acc1.0<1;0>:f r121.0<1;0>:f r19.0<0>:f
        mad (8|M0) r42.0<1>:f acc2.0<1;0>:f r122.0<1;0>:f r19.0<0>:f
        mad (8|M0) r43.0<1>:f acc3.0<1;0>:f r123.0<1;0>:f r19.0<0>:f
        mul (8|M0) acc0.0<1>:f r44.0<1;1,0>:f r21.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r45.0<1;1,0>:f r21.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r46.0<1;1,0>:f r21.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r21.0<0;1,0>:f
        mad (8|M0) r44.0<1>:f acc0.0<1;0>:f r124.0<1;0>:f r19.0<0>:f
        mad (8|M0) r45.0<1>:f acc1.0<1;0>:f r125.0<1;0>:f r19.0<0>:f
        mad (8|M0) r46.0<1>:f acc2.0<1;0>:f r126.0<1;0>:f r19.0<0>:f
        mad (8|M0) r47.0<1>:f acc3.0<1;0>:f r127.0<1;0>:f r19.0<0>:f
        mul (8|M0) acc0.0<1>:f r48.0<1;1,0>:f r21.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r49.0<1;1,0>:f r21.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r50.0<1;1,0>:f r21.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r51.0<1;1,0>:f r21.0<0;1,0>:f
        mad (8|M0) r48.0<1>:f acc0.0<1;0>:f r112.0<1;0>:f r19.1<0>:f
        mad (8|M0) r49.0<1>:f acc1.0<1;0>:f r113.0<1;0>:f r19.1<0>:f
        mad (8|M0) r50.0<1>:f acc2.0<1;0>:f r114.0<1;0>:f r19.1<0>:f
        mad (8|M0) r51.0<1>:f acc3.0<1;0>:f r115.0<1;0>:f r19.1<0>:f
        mul (8|M0) acc0.0<1>:f r52.0<1;1,0>:f r21.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r53.0<1;1,0>:f r21.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r54.0<1;1,0>:f r21.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r55.0<1;1,0>:f r21.0<0;1,0>:f
        mad (8|M0) r52.0<1>:f acc0.0<1;0>:f r116.0<1;0>:f r19.1<0>:f
        mad (8|M0) r53.0<1>:f acc1.0<1;0>:f r117.0<1;0>:f r19.1<0>:f
        mad (8|M0) r54.0<1>:f acc2.0<1;0>:f r118.0<1;0>:f r19.1<0>:f
        mad (8|M0) r55.0<1>:f acc3.0<1;0>:f r119.0<1;0>:f r19.1<0>:f
        mul (8|M0) acc0.0<1>:f r56.0<1;1,0>:f r21.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r57.0<1;1,0>:f r21.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r58.0<1;1,0>:f r21.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r59.0<1;1,0>:f r21.0<0;1,0>:f
        mad (8|M0) r56.0<1>:f acc0.0<1;0>:f r120.0<1;0>:f r19.1<0>:f
        mad (8|M0) r57.0<1>:f acc1.0<1;0>:f r121.0<1;0>:f r19.1<0>:f
        mad (8|M0) r58.0<1>:f acc2.0<1;0>:f r122.0<1;0>:f r19.1<0>:f
        mad (8|M0) r59.0<1>:f acc3.0<1;0>:f r123.0<1;0>:f r19.1<0>:f
        mul (8|M0) acc0.0<1>:f r60.0<1;1,0>:f r21.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r61.0<1;1,0>:f r21.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r62.0<1;1,0>:f r21.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r63.0<1;1,0>:f r21.0<0;1,0>:f
        mad (8|M0) r60.0<1>:f acc0.0<1;0>:f r124.0<1;0>:f r19.1<0>:f
        mad (8|M0) r61.0<1>:f acc1.0<1;0>:f r125.0<1;0>:f r19.1<0>:f
        mad (8|M0) r62.0<1>:f acc2.0<1;0>:f r126.0<1;0>:f r19.1<0>:f
        mad (8|M0) r63.0<1>:f acc3.0<1;0>:f r127.0<1;0>:f r19.1<0>:f
        mul (8|M0) acc0.0<1>:f r64.0<1;1,0>:f r21.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r65.0<1;1,0>:f r21.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r66.0<1;1,0>:f r21.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r67.0<1;1,0>:f r21.0<0;1,0>:f
        mad (8|M0) r64.0<1>:f acc0.0<1;0>:f r112.0<1;0>:f r19.2<0>:f
        mad (8|M0) r65.0<1>:f acc1.0<1;0>:f r113.0<1;0>:f r19.2<0>:f
        mad (8|M0) r66.0<1>:f acc2.0<1;0>:f r114.0<1;0>:f r19.2<0>:f
        mad (8|M0) r67.0<1>:f acc3.0<1;0>:f r115.0<1;0>:f r19.2<0>:f
        mul (8|M0) acc0.0<1>:f r68.0<1;1,0>:f r21.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r69.0<1;1,0>:f r21.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r70.0<1;1,0>:f r21.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r71.0<1;1,0>:f r21.0<0;1,0>:f
        mad (8|M0) r68.0<1>:f acc0.0<1;0>:f r116.0<1;0>:f r19.2<0>:f
        mad (8|M0) r69.0<1>:f acc1.0<1;0>:f r117.0<1;0>:f r19.2<0>:f
        mad (8|M0) r70.0<1>:f acc2.0<1;0>:f r118.0<1;0>:f r19.2<0>:f
        mad (8|M0) r71.0<1>:f acc3.0<1;0>:f r119.0<1;0>:f r19.2<0>:f
        mul (8|M0) acc0.0<1>:f r72.0<1;1,0>:f r21.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r73.0<1;1,0>:f r21.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r74.0<1;1,0>:f r21.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r75.0<1;1,0>:f r21.0<0;1,0>:f
        mad (8|M0) r72.0<1>:f acc0.0<1;0>:f r120.0<1;0>:f r19.2<0>:f
        mad (8|M0) r73.0<1>:f acc1.0<1;0>:f r121.0<1;0>:f r19.2<0>:f
        mad (8|M0) r74.0<1>:f acc2.0<1;0>:f r122.0<1;0>:f r19.2<0>:f
        mad (8|M0) r75.0<1>:f acc3.0<1;0>:f r123.0<1;0>:f r19.2<0>:f
        mul (8|M0) acc0.0<1>:f r76.0<1;1,0>:f r21.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r77.0<1;1,0>:f r21.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r78.0<1;1,0>:f r21.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r79.0<1;1,0>:f r21.0<0;1,0>:f
        mad (8|M0) r76.0<1>:f acc0.0<1;0>:f r124.0<1;0>:f r19.2<0>:f
        mad (8|M0) r77.0<1>:f acc1.0<1;0>:f r125.0<1;0>:f r19.2<0>:f
        mad (8|M0) r78.0<1>:f acc2.0<1;0>:f r126.0<1;0>:f r19.2<0>:f
        mad (8|M0) r79.0<1>:f acc3.0<1;0>:f r127.0<1;0>:f r19.2<0>:f
        mul (8|M0) acc0.0<1>:f r80.0<1;1,0>:f r21.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r81.0<1;1,0>:f r21.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r82.0<1;1,0>:f r21.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r83.0<1;1,0>:f r21.0<0;1,0>:f
        mad (8|M0) r80.0<1>:f acc0.0<1;0>:f r112.0<1;0>:f r19.3<0>:f
        mad (8|M0) r81.0<1>:f acc1.0<1;0>:f r113.0<1;0>:f r19.3<0>:f
        mad (8|M0) r82.0<1>:f acc2.0<1;0>:f r114.0<1;0>:f r19.3<0>:f
        mad (8|M0) r83.0<1>:f acc3.0<1;0>:f r115.0<1;0>:f r19.3<0>:f
        mul (8|M0) acc0.0<1>:f r84.0<1;1,0>:f r21.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r85.0<1;1,0>:f r21.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r86.0<1;1,0>:f r21.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r87.0<1;1,0>:f r21.0<0;1,0>:f
        mad (8|M0) r84.0<1>:f acc0.0<1;0>:f r116.0<1;0>:f r19.3<0>:f
        mad (8|M0) r85.0<1>:f acc1.0<1;0>:f r117.0<1;0>:f r19.3<0>:f
        mad (8|M0) r86.0<1>:f acc2.0<1;0>:f r118.0<1;0>:f r19.3<0>:f
        mad (8|M0) r87.0<1>:f acc3.0<1;0>:f r119.0<1;0>:f r19.3<0>:f
        mul (8|M0) acc0.0<1>:f r88.0<1;1,0>:f r21.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r89.0<1;1,0>:f r21.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r90.0<1;1,0>:f r21.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r91.0<1;1,0>:f r21.0<0;1,0>:f
        mad (8|M0) r88.0<1>:f acc0.0<1;0>:f r120.0<1;0>:f r19.3<0>:f
        mad (8|M0) r89.0<1>:f acc1.0<1;0>:f r121.0<1;0>:f r19.3<0>:f
        mad (8|M0) r90.0<1>:f acc2.0<1;0>:f r122.0<1;0>:f r19.3<0>:f
        mad (8|M0) r91.0<1>:f acc3.0<1;0>:f r123.0<1;0>:f r19.3<0>:f
        mul (8|M0) acc0.0<1>:f r92.0<1;1,0>:f r21.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r93.0<1;1,0>:f r21.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r94.0<1;1,0>:f r21.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r95.0<1;1,0>:f r21.0<0;1,0>:f
        mad (8|M0) r92.0<1>:f acc0.0<1;0>:f r124.0<1;0>:f r19.3<0>:f
        mad (8|M0) r93.0<1>:f acc1.0<1;0>:f r125.0<1;0>:f r19.3<0>:f
        mad (8|M0) r94.0<1>:f acc2.0<1;0>:f r126.0<1;0>:f r19.3<0>:f
        mad (8|M0) r95.0<1>:f acc3.0<1;0>:f r127.0<1;0>:f r19.3<0>:f
// Past record B; two fewer owed.
(W)     add (1|M0) r13.6<1>:ud r13.6<0;1,0>:ud 0x8800:uw
(W)     cmp (1|M0) (lt)f0.0 r30.0<1>:ud r13.6<0;1,0>:ud 0x8800:ud {I@1}
(W)     and (1|M0) r30.0<1>:ud r30.0<0;1,0>:ud 1:w {I@1}
(W)     add (1|M0) r13.7<1>:ud r13.7<0;1,0>:ud r30.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r13.0<1>:ud r13.0<0;1,0>:ud -2:w
(W)     cmp (1|M0) (ne)f0.1 null<1>:ud r13.0<0;1,0>:ud 0:w {I@1}
(W&f0.1) jmpi Lreplay
Lreplayed:
        sync.allwr ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)
        sync.nop null {A@1}
// K is addressed from the registers of Q, Q from those of the lane sums.
        addc (8|M0) r17.0<1>:ud r8.0<1;1,0>:ud r12.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r14.4<0;1,0>:ud {I@1}
        mov (8|M0) r112.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r112.1<2>:ud r16.0<1;1,0>:ud {I@2}
        addc (8|M0) r17.0<1>:ud r9.0<1;1,0>:ud r12.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r14.4<0;1,0>:ud {I@1}
        mov (8|M0) r114.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r114.1<2>:ud r16.0<1;1,0>:ud {I@2}
        addc (8|M0) r17.0<1>:ud r10.0<1;1,0>:ud r12.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r14.4<0;1,0>:ud {I@1}
        mov (8|M0) r116.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r116.1<2>:ud r16.0<1;1,0>:ud {I@2}
        addc (8|M0) r17.0<1>:ud r11.0<1;1,0>:ud r12.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r14.4<0;1,0>:ud {I@1}
        mov (8|M0) r118.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r118.1<2>:ud r16.0<1;1,0>:ud {I@2}
        addc (8|M0) r17.0<1>:ud r8.0<1;1,0>:ud r12.3<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r14.3<0;1,0>:ud {I@1}
        mov (8|M0) r18.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r18.1<2>:ud r16.0<1;1,0>:ud {I@2}
        addc (8|M0) r17.0<1>:ud r9.0<1;1,0>:ud r12.3<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r14.3<0;1,0>:ud {I@1}
        mov (8|M0) r20.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r20.1<2>:ud r16.0<1;1,0>:ud {I@2}
        addc (8|M0) r17.0<1>:ud r10.0<1;1,0>:ud r12.3<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r14.3<0;1,0>:ud {I@1}
        mov (8|M0) r22.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r22.1<2>:ud r16.0<1;1,0>:ud {I@2}
        addc (8|M0) r17.0<1>:ud r11.0<1;1,0>:ud r12.3<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r14.3<0;1,0>:ud {I@1}
        mov (8|M0) r24.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r24.1<2>:ud r16.0<1;1,0>:ud {I@2}
(W)     mov (1|M0) r1.0<1>:ud r12.0<0;1,0>:ud
(W)     mov (1|M0) r1.1<1>:ud r14.0<0;1,0>:ud
(W)     mov (1|M0) r2.0<1>:ud r12.1<0;1,0>:ud
(W)     mov (1|M0) r2.1<1>:ud r14.1<0;1,0>:ud
(W)     mov (1|M0) r3.0<1>:ud r12.2<0;1,0>:ud
(W)     mov (1|M0) r3.1<1>:ud r14.2<0;1,0>:ud
(W)     send.ugm (1|M0) r26 r1 null:0 0x0 0x02108580 {A@1,$0}
(W)     send.ugm (1|M0) r27 r2 null:0 0x0 0x02108580 {$1}
(W)     send.ugm (1|M0) r28 r3 null:0 0x0 0x0210B580 {$2}
        send.ugm (8|M0) r96 r112 null:0 0x0 0x04403580 {$3}
        send.ugm (8|M0) r100 r114 null:0 0x0 0x04403580 {$4}
        send.ugm (8|M0) r104 r116 null:0 0x0 0x04403580 {$5}
        send.ugm (8|M0) r108 r118 null:0 0x0 0x04403580 {$6}
        sync.allrd ($3,$4,$5,$6)
        send.ugm (8|M0) r112 r18 null:0 0x0 0x04403580 {$7}
        send.ugm (8|M0) r116 r20 null:0 0x0 0x04403580 {$8}
        send.ugm (8|M0) r120 r22 null:0 0x0 0x04403580 {$9}
        send.ugm (8|M0) r124 r24 null:0 0x0 0x04403580 {$10}
        sync.allrd ($0,$1,$2,$7,$8,$9,$10)
// The gates run between the instructions of the first product, which does not need them.
(W)     add (1|M0) r30.0<1>:f r26.0<0;1,0>:f r4.0<0;1,0>:f {$0.dst}
(W)     mul (1|M0) r30.1<1>:f r27.0<0;1,0>:f -1.442695e+00:f {$1.dst}
(W)     cmp (1|M0) (gt)f0.0 null<1>:f r30.0<0;1,0>:f 20.0:f {F@2}
(W)     math.exp (1|M0) r30.2<1>:f r30.1<0;1,0>:f {@2,$11}
(W)     mul (1|M0) r30.3<1>:f r30.0<0;1,0>:f 1.442695e+00:f
(W)     math.exp (1|M0) r30.4<1>:f r30.3<0;1,0>:f {@1,$12}
        sync.allwr ($3,$4,$5,$6)
        mul (8|M0) acc0.0<1>:f r39.0<1;1,0>:f r103.0<1;1,0>:f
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
// Unless pending says to store, the state stays as it is in memory and the token is logged instead.
(W)     cmp (1|M0) (eq)f0.1 null<1>:ud r13.2<0;1,0>:ud 0:w {A@1}
(W&f0.1) jmpi Llog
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
(W)     jmpi Lproduct
// Record `owed` for this head, at r13.6/.7: 128 of K (r96..111 as they are) and the decay by the thread of rows 0-3,
// the four deltas (r31) by every thread.
Llog:
        sync.nop null {A@1}
(W)     cmp (1|M0) (eq)f1.1 null<1>:ud r13.4<0;1,0>:ud 0:w
(W)     mov (2|M0) r19.0<1>:ud r13.6<1;1,0>:ud
(W)     add (1|M0) r21.0<1>:ud r13.6<0;1,0>:ud 0x100:uw
(W)     cmp (1|M0) (lt)f0.0 r24.0<1>:ud r21.0<0;1,0>:ud 0x100:ud {I@1}
(W)     and (1|M0) r24.0<1>:ud r24.0<0;1,0>:ud 1:w {I@1}
(W)     add (1|M0) r21.1<1>:ud r13.7<0;1,0>:ud r24.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r23.0<1>:ud r13.4<0;1,0>:ud 512:w
(W)     add (1|M0) r22.0<1>:ud r13.6<0;1,0>:ud r23.0<0;1,0>:ud {I@1}
(W)     cmp (1|M0) (lt)f0.0 r24.0<1>:ud r22.0<0;1,0>:ud r23.0<0;1,0>:ud {I@1}
(W)     and (1|M0) r24.0<1>:ud r24.0<0;1,0>:ud 1:w {I@1}
(W)     add (1|M0) r22.1<1>:ud r13.7<0;1,0>:ud r24.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r23.0<1>:ud r13.6<0;1,0>:ud 0x400:uw
(W)     cmp (1|M0) (lt)f0.0 r24.0<1>:ud r23.0<0;1,0>:ud 0x400:ud {I@1}
(W)     and (1|M0) r24.0<1>:ud r24.0<0;1,0>:ud 1:w {I@1}
(W)     add (1|M0) r23.1<1>:ud r13.7<0;1,0>:ud r24.0<0;1,0>:ud {I@1}
(W)     mov (1|M0) r28.0<1>:ud r29.4<0;1,0>:ud
(W&f1.1) send.ugm (1|M0) null r19 r96:8 0x0 0x0202F584 {A@1,$0}
(W&f1.1) send.ugm (1|M0) null r21 r104:8 0x0 0x0202F584 {$1}
(W)     send.ugm (1|M0) null r22 r31:1 0x0 0x0202B584 {$2}
(W&f1.1) send.ugm (1|M0) null r23 r28:1 0x0 0x02028584 {$4}
        sync.allrd ($0,$1,$2,$4)
Lproduct:
        sync.nop null {A@1}
        sync.allwr ($7,$8,$9,$10)
        mul (8|M0) acc0.0<1>:f r39.0<1;1,0>:f r119.0<1;1,0>:f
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
