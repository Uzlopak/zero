// gdn_decode with lazy state writes. group-bases-kq-replay-rows: group-bases-kq-replay16 rebuilt so that the replay runs
// while the state rows still load. All owed records are loaded at once into r128..255, and each row takes them as soon
// as it is in. Needs 256 registers (.ze_info: grf_count 256, 4 threads an EU).
// x (K and Q) must be at least 128-byte aligned, as the state.
// Two more arguments: log, as gdn_replay's ([half][8][head][272 floats]: 128 of K in register order, 128 deltas,
// the decay, padding), and pending = {owed, half, store}. The kernel applies records 0 .. owed-1 of `half` to the
// registers, in order, with the arithmetic of the token that made them, then does its token. With store != 0 the state
// goes to memory (and owes nothing after that); else the token's K, deltas and decay become record `owed`.
// Records are applied oldest first; the log is written past the caches (setting 1).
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
        sync.nop null {Compacted,$0.dst}
// log and pending, before r3 takes the lane offsets.
(W)     mov (2|M0) r29.0<1>:ud r3.0<1;1,0>:ud
(W)     mov (2|M0) r30.0<1>:ud r3.2<1;1,0>:ud
(W)     send.ugm (1|M0) r13 r30 null:0 0x0 0x0210B580 {A@1,$3}
(W)     addc (1|M0) r7.0<1>:ud r2.6<0;1,0>:ud 0x4:ud {AccWrEn,A@1}
(W)     mov (1|M0) r31.0<1>:ud acc0.0<0;1,0>:ud {Compacted}
(W)     add (1|M0) r7.1<1>:ud r31.0<0;1,0>:ud r2.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r6 r7 null:0 0x0 0x02108580 {A@1,$2}
(W)     shl (1|M0) r5.0<1>:ud r0.1<0;1,0>:ud 4:w
(W)     mov (1|M0) r5.1<1>:ud r0.8<0;1,0>:ub
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud {Compacted,I@1}
(W)     mul (1|M0) r5.0<1>:d r5.0<0;1,0>:d 4:w {Compacted,I@1}
(W)     shl (1|M0) r5.2<1>:ud r0.6<0;1,0>:ud 7:w
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.2<0;1,0>:ud {Compacted,I@1}
        sync.nop null {Compacted,$3.dst}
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
(W)     add (1|M0) r25.0<1>:ud r24.0<0;1,0>:ud r5.3<0;1,0>:ud {Compacted,I@1}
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
(W)     mov (8|M0) r17.0<1>:ud acc0.0<1;1,0>:ud {Compacted}
(W)     add (8|M0) r14.0<1>:ud r14.0<1;1,0>:ud r17.0<1;1,0>:ud {Compacted,I@1}
// r8: the byte offsets of a lane, kept for the store: r3 is taken by a pointer before that.
        add (8|M0) r8.0<1>:ud r3.0<1;1,0>:ud 0:w
// dt[head], a[head].
(W)     shl (1|M0) r5.4<1>:ud r0.6<0;1,0>:ud 2:w
(W)     addc (1|M0) r16.0<1>:ud r1.2<0;1,0>:ud r5.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r31.0<1>:ud acc0.0<0;1,0>:ud {Compacted}
(W)     add (1|M0) r16.1<1>:ud r31.0<0;1,0>:ud r1.3<0;1,0>:ud {I@1}
(W)     addc (1|M0) r17.0<1>:ud r1.4<0;1,0>:ud r5.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r31.0<1>:ud acc0.0<0;1,0>:ud {Compacted}
(W)     add (1|M0) r17.1<1>:ud r31.0<0;1,0>:ud r1.5<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r4 r16 null:0 0x0 0x02108580 {A@1,$0}
// state + row * 512.
(W)     addc (1|M0) r31.0<1>:ud r2.0<0;1,0>:ud r6.6<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0) r6.4<1>:ud r31.0<0;1,0>:ud {I@1}
(W)     mov (1|M0) r31.0<1>:ud acc0.0<0;1,0>:ud {Compacted,I@1}
(W)     add (1|M0) r6.5<1>:ud r31.0<0;1,0>:ud r2.1<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r5 r17 null:0 0x0 0x02108580 {A@1,$1}
        sync.allwr ($0,$1)
// The state. K and Q are free until the loop: the addresses go there. A load must not overwrite its own address.
// Message m (row m / 4 of the thread) reads 128 bytes, lane * 16 into them. The 64-bit bases of those 16 groups are
// made once: r16 (low) and r17 (high) for groups 0..7, r18 and r19 for 8..15. The state is at least 128-byte aligned
// (the arena gives 256), so adding a lane's offset to a group's base never carries.
        shl (8|M0) r7.0<1>:ud r3.0<1;1,0>:ud 3:w
        addc (8|M0) r16.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,Compacted,A@1}
        mov (8|M0) r17.0<1>:ud acc0.0<1;1,0>:ud {Compacted}
        add (8|M0) r17.0<1>:ud r17.0<1;1,0>:ud r6.5<0;1,0>:ud {Compacted,I@1}
        add (8|M0) r7.0<1>:ud r7.0<1;1,0>:ud 1024:w {A@1}
        addc (8|M0) r18.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,Compacted,I@1}
        mov (8|M0) r19.0<1>:ud acc0.0<1;1,0>:ud {Compacted}
        add (8|M0) r19.0<1>:ud r19.0<1;1,0>:ud r6.5<0;1,0>:ud {Compacted,I@1}
        add (8|M0) r96.0<2>:ud r3.0<1;1,0>:ud r16.0<0;1,0>:ud {Compacted,A@1}
        mov (8|M0) r96.1<2>:ud r17.0<0;1,0>:ud
        add (8|M0) r98.0<2>:ud r3.0<1;1,0>:ud r16.1<0;1,0>:ud {Compacted}
        mov (8|M0) r98.1<2>:ud r17.1<0;1,0>:ud
        add (8|M0) r100.0<2>:ud r3.0<1;1,0>:ud r16.2<0;1,0>:ud {Compacted}
        mov (8|M0) r100.1<2>:ud r17.2<0;1,0>:ud
        add (8|M0) r102.0<2>:ud r3.0<1;1,0>:ud r16.3<0;1,0>:ud {Compacted}
        mov (8|M0) r102.1<2>:ud r17.3<0;1,0>:ud
        add (8|M0) r104.0<2>:ud r3.0<1;1,0>:ud r16.4<0;1,0>:ud {Compacted}
        mov (8|M0) r104.1<2>:ud r17.4<0;1,0>:ud
        add (8|M0) r106.0<2>:ud r3.0<1;1,0>:ud r16.5<0;1,0>:ud {Compacted}
        mov (8|M0) r106.1<2>:ud r17.5<0;1,0>:ud
        add (8|M0) r108.0<2>:ud r3.0<1;1,0>:ud r16.6<0;1,0>:ud {Compacted}
        mov (8|M0) r108.1<2>:ud r17.6<0;1,0>:ud
        add (8|M0) r110.0<2>:ud r3.0<1;1,0>:ud r16.7<0;1,0>:ud {Compacted}
        mov (8|M0) r110.1<2>:ud r17.7<0;1,0>:ud
        add (8|M0) r112.0<2>:ud r3.0<1;1,0>:ud r18.0<0;1,0>:ud {Compacted}
        mov (8|M0) r112.1<2>:ud r19.0<0;1,0>:ud
        add (8|M0) r114.0<2>:ud r3.0<1;1,0>:ud r18.1<0;1,0>:ud {Compacted}
        mov (8|M0) r114.1<2>:ud r19.1<0;1,0>:ud
        add (8|M0) r116.0<2>:ud r3.0<1;1,0>:ud r18.2<0;1,0>:ud {Compacted}
        mov (8|M0) r116.1<2>:ud r19.2<0;1,0>:ud
        add (8|M0) r118.0<2>:ud r3.0<1;1,0>:ud r18.3<0;1,0>:ud {Compacted}
        mov (8|M0) r118.1<2>:ud r19.3<0;1,0>:ud
        add (8|M0) r120.0<2>:ud r3.0<1;1,0>:ud r18.4<0;1,0>:ud {Compacted}
        mov (8|M0) r120.1<2>:ud r19.4<0;1,0>:ud
        add (8|M0) r122.0<2>:ud r3.0<1;1,0>:ud r18.5<0;1,0>:ud {Compacted}
        mov (8|M0) r122.1<2>:ud r19.5<0;1,0>:ud
        add (8|M0) r124.0<2>:ud r3.0<1;1,0>:ud r18.6<0;1,0>:ud {Compacted}
        mov (8|M0) r124.1<2>:ud r19.6<0;1,0>:ud
        add (8|M0) r126.0<2>:ud r3.0<1;1,0>:ud r18.7<0;1,0>:ud {Compacted}
        mov (8|M0) r126.1<2>:ud r19.7<0;1,0>:ud
        sync.nop null {Compacted,A@1}
        send.ugm (8|M0) r32 r96 null:0 0x0 0x04403580 {$0}
        send.ugm (8|M0) r36 r98 null:0 0x0 0x04403580 {$1}
        send.ugm (8|M0) r40 r100 null:0 0x0 0x04403580 {$2}
        send.ugm (8|M0) r44 r102 null:0 0x0 0x04403580 {$3}
// Replay: the owed records onto the registers, oldest first, s = fma(k, delta, s * decay). All of them are loaded at
// once: K of record j into r(128+16j)..r(143+16j) (256 registers), the deltas of this thread's four rows into
// r16..r19 (lane j = record j), the decays into r20 (lane j). Then each state row takes all its records, in order, as
// soon as it is in, so the replay runs while the later rows still load. A 16-lane instruction takes two registers.
// The chip has 16 tokens: $0..$3 row 0, $4 deltas, $5 decays, $6..$13 K records, $14, $15 row 1 (first half). The
// second half of row 1, rows 2 and 3 take tokens again whose loads are waited for right before.
(W)     cmp (1|M0) (eq)f0.1 null<1>:ud r13.0<0;1,0>:ud 0:w {A@1}
(W&f0.1) jmpi Lplain
// Record j starts at r13.6 + j * 34816 (r27 still holds the lane numbers): r23 (low) and r11 (high), lane j.
        mul (8|M0) r23.0<1>:ud r27.0<1;1,0>:uw 0x8800:uw {A@1}
        addc (8|M0) r23.0<1>:ud r23.0<1;1,0>:ud r13.6<0;1,0>:ud {AccWrEn,I@1}
        mov (8|M0) r11.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r11.0<1>:ud r11.0<1;1,0>:ud r13.7<0;1,0>:ud {I@1}
// The decays, at record + 1024: addresses in r9:r10.
        addc (8|M0) r24.0<1>:ud r23.0<1;1,0>:ud 0x400:ud {AccWrEn,A@1}
        mov (8|M0) r25.0<1>:ud acc0.0<1;1,0>:ud
        mov (8|M0) r9.0<2>:ud r24.0<1;1,0>:ud {I@2}
        add (8|M0) r9.1<2>:ud r11.0<1;1,0>:ud r25.0<1;1,0>:ud {I@2}
// The deltas of rows part..part+3, at record + 512 + part * 4: addresses in r21:r22.
(W)     add (1|M0) r28.0<1>:ud r13.4<0;1,0>:ud 512:w
        addc (8|M0) r24.0<1>:ud r23.0<1;1,0>:ud r28.0<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r25.0<1>:ud acc0.0<1;1,0>:ud
        mov (8|M0) r21.0<2>:ud r24.0<1;1,0>:ud {I@2}
        add (8|M0) r21.1<2>:ud r11.0<1;1,0>:ud r25.0<1;1,0>:ud {I@2}
// K of record j, at the record's start: its address in r(24+j).
(W)     mov (1|M0) r24.0<1>:ud r23.0<0;1,0>:ud {A@1}
(W)     mov (1|M0) r24.1<1>:ud r11.0<0;1,0>:ud
(W)     mov (1|M0) r25.0<1>:ud r23.1<0;1,0>:ud
(W)     mov (1|M0) r25.1<1>:ud r11.1<0;1,0>:ud
(W)     mov (1|M0) r26.0<1>:ud r23.2<0;1,0>:ud
(W)     mov (1|M0) r26.1<1>:ud r11.2<0;1,0>:ud
(W)     mov (1|M0) r27.0<1>:ud r23.3<0;1,0>:ud
(W)     mov (1|M0) r27.1<1>:ud r11.3<0;1,0>:ud
(W)     mov (1|M0) r28.0<1>:ud r23.4<0;1,0>:ud
(W)     mov (1|M0) r28.1<1>:ud r11.4<0;1,0>:ud
(W)     mov (1|M0) r29.0<1>:ud r23.5<0;1,0>:ud
(W)     mov (1|M0) r29.1<1>:ud r11.5<0;1,0>:ud
(W)     mov (1|M0) r30.0<1>:ud r23.6<0;1,0>:ud
(W)     mov (1|M0) r30.1<1>:ud r11.6<0;1,0>:ud
(W)     mov (1|M0) r31.0<1>:ud r23.7<0;1,0>:ud
(W)     mov (1|M0) r31.1<1>:ud r11.7<0;1,0>:ud
        send.ugm (8|M0) r16 r21 null:0 0x0 0x04403580 {A@1,$4}
        send.ugm (8|M0) r20 r9 null:0 0x0 0x04100580 {$5}
(W)     send.ugm (1|M0) r128 r24 null:0 0x0 0x0300F780 {$6}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r13.0<0;1,0>:ud 1:w
(W&f1.0) send.ugm (1|M0) r144 r25 null:0 0x0 0x0300F780 {$7}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r13.0<0;1,0>:ud 2:w
(W&f1.0) send.ugm (1|M0) r160 r26 null:0 0x0 0x0300F780 {$8}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r13.0<0;1,0>:ud 3:w
(W&f1.0) send.ugm (1|M0) r176 r27 null:0 0x0 0x0300F780 {$9}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r13.0<0;1,0>:ud 4:w
(W&f1.0) send.ugm (1|M0) r192 r28 null:0 0x0 0x0300F780 {$10}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r13.0<0;1,0>:ud 5:w
(W&f1.0) send.ugm (1|M0) r208 r29 null:0 0x0 0x0300F780 {$11}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r13.0<0;1,0>:ud 6:w
(W&f1.0) send.ugm (1|M0) r224 r30 null:0 0x0 0x0300F780 {$12}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r13.0<0;1,0>:ud 7:w
(W&f1.0) send.ugm (1|M0) r240 r31 null:0 0x0 0x0300F780 {$13}
        send.ugm (8|M0) r48 r104 null:0 0x0 0x04403580 {$14}
        send.ugm (8|M0) r52 r106 null:0 0x0 0x04403580 {$15}
// Row 0 in: its tokens go to row 2.
        sync.allwr ($0,$1,$2,$3)
        send.ugm (8|M0) r64 r112 null:0 0x0 0x04403580 {$0}
        send.ugm (8|M0) r68 r114 null:0 0x0 0x04403580 {$1}
        send.ugm (8|M0) r72 r116 null:0 0x0 0x04403580 {$2}
        send.ugm (8|M0) r76 r118 null:0 0x0 0x04403580 {$3}
// Deltas and decays in: their tokens go to the second half of row 1.
        sync.allwr ($4,$5)
        send.ugm (8|M0) r56 r108 null:0 0x0 0x04403580 {$4}
        send.ugm (8|M0) r60 r110 null:0 0x0 0x04403580 {$5}
// Row 0 (r32..47, deltas r16): the first use of each record also waits for it.
        sync.allwr ($6)
        sync.nop null {A@1}
(W)     mul (16|M0) acc0.0<1>:f r32.0<1;1,0>:f r20.0<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r34.0<1;1,0>:f r20.0<0;1,0>:f
(W)     mad (16|M0) r32.0<1>:f acc0.0<1;0>:f r128.0<1;0>:f r16.0<0>:f
(W)     mad (16|M0) r34.0<1>:f acc2.0<1;0>:f r130.0<1;0>:f r16.0<0>:f
(W)     mul (16|M0) acc0.0<1>:f r36.0<1;1,0>:f r20.0<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r38.0<1;1,0>:f r20.0<0;1,0>:f
(W)     mad (16|M0) r36.0<1>:f acc0.0<1;0>:f r132.0<1;0>:f r16.0<0>:f
(W)     mad (16|M0) r38.0<1>:f acc2.0<1;0>:f r134.0<1;0>:f r16.0<0>:f
(W)     mul (16|M0) acc0.0<1>:f r40.0<1;1,0>:f r20.0<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r42.0<1;1,0>:f r20.0<0;1,0>:f
(W)     mad (16|M0) r40.0<1>:f acc0.0<1;0>:f r136.0<1;0>:f r16.0<0>:f
(W)     mad (16|M0) r42.0<1>:f acc2.0<1;0>:f r138.0<1;0>:f r16.0<0>:f
(W)     mul (16|M0) acc0.0<1>:f r44.0<1;1,0>:f r20.0<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r46.0<1;1,0>:f r20.0<0;1,0>:f
(W)     mad (16|M0) r44.0<1>:f acc0.0<1;0>:f r140.0<1;0>:f r16.0<0>:f
(W)     mad (16|M0) r46.0<1>:f acc2.0<1;0>:f r142.0<1;0>:f r16.0<0>:f
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r13.0<0;1,0>:ud 1:w
(W&~f0.0) jmpi Lrow0
        sync.allwr ($7)
        sync.nop null {A@1}
(W)     mul (16|M0) acc0.0<1>:f r32.0<1;1,0>:f r20.1<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r34.0<1;1,0>:f r20.1<0;1,0>:f
(W)     mad (16|M0) r32.0<1>:f acc0.0<1;0>:f r144.0<1;0>:f r16.1<0>:f
(W)     mad (16|M0) r34.0<1>:f acc2.0<1;0>:f r146.0<1;0>:f r16.1<0>:f
(W)     mul (16|M0) acc0.0<1>:f r36.0<1;1,0>:f r20.1<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r38.0<1;1,0>:f r20.1<0;1,0>:f
(W)     mad (16|M0) r36.0<1>:f acc0.0<1;0>:f r148.0<1;0>:f r16.1<0>:f
(W)     mad (16|M0) r38.0<1>:f acc2.0<1;0>:f r150.0<1;0>:f r16.1<0>:f
(W)     mul (16|M0) acc0.0<1>:f r40.0<1;1,0>:f r20.1<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r42.0<1;1,0>:f r20.1<0;1,0>:f
(W)     mad (16|M0) r40.0<1>:f acc0.0<1;0>:f r152.0<1;0>:f r16.1<0>:f
(W)     mad (16|M0) r42.0<1>:f acc2.0<1;0>:f r154.0<1;0>:f r16.1<0>:f
(W)     mul (16|M0) acc0.0<1>:f r44.0<1;1,0>:f r20.1<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r46.0<1;1,0>:f r20.1<0;1,0>:f
(W)     mad (16|M0) r44.0<1>:f acc0.0<1;0>:f r156.0<1;0>:f r16.1<0>:f
(W)     mad (16|M0) r46.0<1>:f acc2.0<1;0>:f r158.0<1;0>:f r16.1<0>:f
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r13.0<0;1,0>:ud 2:w
(W&~f0.0) jmpi Lrow0
        sync.allwr ($8)
        sync.nop null {A@1}
(W)     mul (16|M0) acc0.0<1>:f r32.0<1;1,0>:f r20.2<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r34.0<1;1,0>:f r20.2<0;1,0>:f
(W)     mad (16|M0) r32.0<1>:f acc0.0<1;0>:f r160.0<1;0>:f r16.2<0>:f
(W)     mad (16|M0) r34.0<1>:f acc2.0<1;0>:f r162.0<1;0>:f r16.2<0>:f
(W)     mul (16|M0) acc0.0<1>:f r36.0<1;1,0>:f r20.2<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r38.0<1;1,0>:f r20.2<0;1,0>:f
(W)     mad (16|M0) r36.0<1>:f acc0.0<1;0>:f r164.0<1;0>:f r16.2<0>:f
(W)     mad (16|M0) r38.0<1>:f acc2.0<1;0>:f r166.0<1;0>:f r16.2<0>:f
(W)     mul (16|M0) acc0.0<1>:f r40.0<1;1,0>:f r20.2<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r42.0<1;1,0>:f r20.2<0;1,0>:f
(W)     mad (16|M0) r40.0<1>:f acc0.0<1;0>:f r168.0<1;0>:f r16.2<0>:f
(W)     mad (16|M0) r42.0<1>:f acc2.0<1;0>:f r170.0<1;0>:f r16.2<0>:f
(W)     mul (16|M0) acc0.0<1>:f r44.0<1;1,0>:f r20.2<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r46.0<1;1,0>:f r20.2<0;1,0>:f
(W)     mad (16|M0) r44.0<1>:f acc0.0<1;0>:f r172.0<1;0>:f r16.2<0>:f
(W)     mad (16|M0) r46.0<1>:f acc2.0<1;0>:f r174.0<1;0>:f r16.2<0>:f
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r13.0<0;1,0>:ud 3:w
(W&~f0.0) jmpi Lrow0
        sync.allwr ($9)
        sync.nop null {A@1}
(W)     mul (16|M0) acc0.0<1>:f r32.0<1;1,0>:f r20.3<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r34.0<1;1,0>:f r20.3<0;1,0>:f
(W)     mad (16|M0) r32.0<1>:f acc0.0<1;0>:f r176.0<1;0>:f r16.3<0>:f
(W)     mad (16|M0) r34.0<1>:f acc2.0<1;0>:f r178.0<1;0>:f r16.3<0>:f
(W)     mul (16|M0) acc0.0<1>:f r36.0<1;1,0>:f r20.3<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r38.0<1;1,0>:f r20.3<0;1,0>:f
(W)     mad (16|M0) r36.0<1>:f acc0.0<1;0>:f r180.0<1;0>:f r16.3<0>:f
(W)     mad (16|M0) r38.0<1>:f acc2.0<1;0>:f r182.0<1;0>:f r16.3<0>:f
(W)     mul (16|M0) acc0.0<1>:f r40.0<1;1,0>:f r20.3<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r42.0<1;1,0>:f r20.3<0;1,0>:f
(W)     mad (16|M0) r40.0<1>:f acc0.0<1;0>:f r184.0<1;0>:f r16.3<0>:f
(W)     mad (16|M0) r42.0<1>:f acc2.0<1;0>:f r186.0<1;0>:f r16.3<0>:f
(W)     mul (16|M0) acc0.0<1>:f r44.0<1;1,0>:f r20.3<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r46.0<1;1,0>:f r20.3<0;1,0>:f
(W)     mad (16|M0) r44.0<1>:f acc0.0<1;0>:f r188.0<1;0>:f r16.3<0>:f
(W)     mad (16|M0) r46.0<1>:f acc2.0<1;0>:f r190.0<1;0>:f r16.3<0>:f
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r13.0<0;1,0>:ud 4:w
(W&~f0.0) jmpi Lrow0
        sync.allwr ($10)
        sync.nop null {A@1}
(W)     mul (16|M0) acc0.0<1>:f r32.0<1;1,0>:f r20.4<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r34.0<1;1,0>:f r20.4<0;1,0>:f
(W)     mad (16|M0) r32.0<1>:f acc0.0<1;0>:f r192.0<1;0>:f r16.4<0>:f
(W)     mad (16|M0) r34.0<1>:f acc2.0<1;0>:f r194.0<1;0>:f r16.4<0>:f
(W)     mul (16|M0) acc0.0<1>:f r36.0<1;1,0>:f r20.4<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r38.0<1;1,0>:f r20.4<0;1,0>:f
(W)     mad (16|M0) r36.0<1>:f acc0.0<1;0>:f r196.0<1;0>:f r16.4<0>:f
(W)     mad (16|M0) r38.0<1>:f acc2.0<1;0>:f r198.0<1;0>:f r16.4<0>:f
(W)     mul (16|M0) acc0.0<1>:f r40.0<1;1,0>:f r20.4<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r42.0<1;1,0>:f r20.4<0;1,0>:f
(W)     mad (16|M0) r40.0<1>:f acc0.0<1;0>:f r200.0<1;0>:f r16.4<0>:f
(W)     mad (16|M0) r42.0<1>:f acc2.0<1;0>:f r202.0<1;0>:f r16.4<0>:f
(W)     mul (16|M0) acc0.0<1>:f r44.0<1;1,0>:f r20.4<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r46.0<1;1,0>:f r20.4<0;1,0>:f
(W)     mad (16|M0) r44.0<1>:f acc0.0<1;0>:f r204.0<1;0>:f r16.4<0>:f
(W)     mad (16|M0) r46.0<1>:f acc2.0<1;0>:f r206.0<1;0>:f r16.4<0>:f
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r13.0<0;1,0>:ud 5:w
(W&~f0.0) jmpi Lrow0
        sync.allwr ($11)
        sync.nop null {A@1}
(W)     mul (16|M0) acc0.0<1>:f r32.0<1;1,0>:f r20.5<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r34.0<1;1,0>:f r20.5<0;1,0>:f
(W)     mad (16|M0) r32.0<1>:f acc0.0<1;0>:f r208.0<1;0>:f r16.5<0>:f
(W)     mad (16|M0) r34.0<1>:f acc2.0<1;0>:f r210.0<1;0>:f r16.5<0>:f
(W)     mul (16|M0) acc0.0<1>:f r36.0<1;1,0>:f r20.5<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r38.0<1;1,0>:f r20.5<0;1,0>:f
(W)     mad (16|M0) r36.0<1>:f acc0.0<1;0>:f r212.0<1;0>:f r16.5<0>:f
(W)     mad (16|M0) r38.0<1>:f acc2.0<1;0>:f r214.0<1;0>:f r16.5<0>:f
(W)     mul (16|M0) acc0.0<1>:f r40.0<1;1,0>:f r20.5<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r42.0<1;1,0>:f r20.5<0;1,0>:f
(W)     mad (16|M0) r40.0<1>:f acc0.0<1;0>:f r216.0<1;0>:f r16.5<0>:f
(W)     mad (16|M0) r42.0<1>:f acc2.0<1;0>:f r218.0<1;0>:f r16.5<0>:f
(W)     mul (16|M0) acc0.0<1>:f r44.0<1;1,0>:f r20.5<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r46.0<1;1,0>:f r20.5<0;1,0>:f
(W)     mad (16|M0) r44.0<1>:f acc0.0<1;0>:f r220.0<1;0>:f r16.5<0>:f
(W)     mad (16|M0) r46.0<1>:f acc2.0<1;0>:f r222.0<1;0>:f r16.5<0>:f
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r13.0<0;1,0>:ud 6:w
(W&~f0.0) jmpi Lrow0
        sync.allwr ($12)
        sync.nop null {A@1}
(W)     mul (16|M0) acc0.0<1>:f r32.0<1;1,0>:f r20.6<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r34.0<1;1,0>:f r20.6<0;1,0>:f
(W)     mad (16|M0) r32.0<1>:f acc0.0<1;0>:f r224.0<1;0>:f r16.6<0>:f
(W)     mad (16|M0) r34.0<1>:f acc2.0<1;0>:f r226.0<1;0>:f r16.6<0>:f
(W)     mul (16|M0) acc0.0<1>:f r36.0<1;1,0>:f r20.6<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r38.0<1;1,0>:f r20.6<0;1,0>:f
(W)     mad (16|M0) r36.0<1>:f acc0.0<1;0>:f r228.0<1;0>:f r16.6<0>:f
(W)     mad (16|M0) r38.0<1>:f acc2.0<1;0>:f r230.0<1;0>:f r16.6<0>:f
(W)     mul (16|M0) acc0.0<1>:f r40.0<1;1,0>:f r20.6<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r42.0<1;1,0>:f r20.6<0;1,0>:f
(W)     mad (16|M0) r40.0<1>:f acc0.0<1;0>:f r232.0<1;0>:f r16.6<0>:f
(W)     mad (16|M0) r42.0<1>:f acc2.0<1;0>:f r234.0<1;0>:f r16.6<0>:f
(W)     mul (16|M0) acc0.0<1>:f r44.0<1;1,0>:f r20.6<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r46.0<1;1,0>:f r20.6<0;1,0>:f
(W)     mad (16|M0) r44.0<1>:f acc0.0<1;0>:f r236.0<1;0>:f r16.6<0>:f
(W)     mad (16|M0) r46.0<1>:f acc2.0<1;0>:f r238.0<1;0>:f r16.6<0>:f
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r13.0<0;1,0>:ud 7:w
(W&~f0.0) jmpi Lrow0
        sync.allwr ($13)
        sync.nop null {A@1}
(W)     mul (16|M0) acc0.0<1>:f r32.0<1;1,0>:f r20.7<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r34.0<1;1,0>:f r20.7<0;1,0>:f
(W)     mad (16|M0) r32.0<1>:f acc0.0<1;0>:f r240.0<1;0>:f r16.7<0>:f
(W)     mad (16|M0) r34.0<1>:f acc2.0<1;0>:f r242.0<1;0>:f r16.7<0>:f
(W)     mul (16|M0) acc0.0<1>:f r36.0<1;1,0>:f r20.7<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r38.0<1;1,0>:f r20.7<0;1,0>:f
(W)     mad (16|M0) r36.0<1>:f acc0.0<1;0>:f r244.0<1;0>:f r16.7<0>:f
(W)     mad (16|M0) r38.0<1>:f acc2.0<1;0>:f r246.0<1;0>:f r16.7<0>:f
(W)     mul (16|M0) acc0.0<1>:f r40.0<1;1,0>:f r20.7<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r42.0<1;1,0>:f r20.7<0;1,0>:f
(W)     mad (16|M0) r40.0<1>:f acc0.0<1;0>:f r248.0<1;0>:f r16.7<0>:f
(W)     mad (16|M0) r42.0<1>:f acc2.0<1;0>:f r250.0<1;0>:f r16.7<0>:f
(W)     mul (16|M0) acc0.0<1>:f r44.0<1;1,0>:f r20.7<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r46.0<1;1,0>:f r20.7<0;1,0>:f
(W)     mad (16|M0) r44.0<1>:f acc0.0<1;0>:f r252.0<1;0>:f r16.7<0>:f
(W)     mad (16|M0) r46.0<1>:f acc2.0<1;0>:f r254.0<1;0>:f r16.7<0>:f
Lrow0:
// Every record is in (those not owed were never asked for): the tokens of K records 0..3 go to row 3.
        sync.allwr ($6,$7,$8,$9)
        send.ugm (8|M0) r80 r120 null:0 0x0 0x04403580 {$6}
        send.ugm (8|M0) r84 r122 null:0 0x0 0x04403580 {$7}
        send.ugm (8|M0) r88 r124 null:0 0x0 0x04403580 {$8}
        send.ugm (8|M0) r92 r126 null:0 0x0 0x04403580 {$9}
// Row 1 (r48..63, deltas r17).
        sync.allwr ($4,$5,$14,$15)
        sync.nop null {A@1}
(W)     mul (16|M0) acc0.0<1>:f r48.0<1;1,0>:f r20.0<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r50.0<1;1,0>:f r20.0<0;1,0>:f
(W)     mad (16|M0) r48.0<1>:f acc0.0<1;0>:f r128.0<1;0>:f r17.0<0>:f
(W)     mad (16|M0) r50.0<1>:f acc2.0<1;0>:f r130.0<1;0>:f r17.0<0>:f
(W)     mul (16|M0) acc0.0<1>:f r52.0<1;1,0>:f r20.0<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r54.0<1;1,0>:f r20.0<0;1,0>:f
(W)     mad (16|M0) r52.0<1>:f acc0.0<1;0>:f r132.0<1;0>:f r17.0<0>:f
(W)     mad (16|M0) r54.0<1>:f acc2.0<1;0>:f r134.0<1;0>:f r17.0<0>:f
(W)     mul (16|M0) acc0.0<1>:f r56.0<1;1,0>:f r20.0<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r58.0<1;1,0>:f r20.0<0;1,0>:f
(W)     mad (16|M0) r56.0<1>:f acc0.0<1;0>:f r136.0<1;0>:f r17.0<0>:f
(W)     mad (16|M0) r58.0<1>:f acc2.0<1;0>:f r138.0<1;0>:f r17.0<0>:f
(W)     mul (16|M0) acc0.0<1>:f r60.0<1;1,0>:f r20.0<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r62.0<1;1,0>:f r20.0<0;1,0>:f
(W)     mad (16|M0) r60.0<1>:f acc0.0<1;0>:f r140.0<1;0>:f r17.0<0>:f
(W)     mad (16|M0) r62.0<1>:f acc2.0<1;0>:f r142.0<1;0>:f r17.0<0>:f
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r13.0<0;1,0>:ud 1:w
(W&~f0.0) jmpi Lrow1
(W)     mul (16|M0) acc0.0<1>:f r48.0<1;1,0>:f r20.1<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r50.0<1;1,0>:f r20.1<0;1,0>:f
(W)     mad (16|M0) r48.0<1>:f acc0.0<1;0>:f r144.0<1;0>:f r17.1<0>:f
(W)     mad (16|M0) r50.0<1>:f acc2.0<1;0>:f r146.0<1;0>:f r17.1<0>:f
(W)     mul (16|M0) acc0.0<1>:f r52.0<1;1,0>:f r20.1<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r54.0<1;1,0>:f r20.1<0;1,0>:f
(W)     mad (16|M0) r52.0<1>:f acc0.0<1;0>:f r148.0<1;0>:f r17.1<0>:f
(W)     mad (16|M0) r54.0<1>:f acc2.0<1;0>:f r150.0<1;0>:f r17.1<0>:f
(W)     mul (16|M0) acc0.0<1>:f r56.0<1;1,0>:f r20.1<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r58.0<1;1,0>:f r20.1<0;1,0>:f
(W)     mad (16|M0) r56.0<1>:f acc0.0<1;0>:f r152.0<1;0>:f r17.1<0>:f
(W)     mad (16|M0) r58.0<1>:f acc2.0<1;0>:f r154.0<1;0>:f r17.1<0>:f
(W)     mul (16|M0) acc0.0<1>:f r60.0<1;1,0>:f r20.1<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r62.0<1;1,0>:f r20.1<0;1,0>:f
(W)     mad (16|M0) r60.0<1>:f acc0.0<1;0>:f r156.0<1;0>:f r17.1<0>:f
(W)     mad (16|M0) r62.0<1>:f acc2.0<1;0>:f r158.0<1;0>:f r17.1<0>:f
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r13.0<0;1,0>:ud 2:w
(W&~f0.0) jmpi Lrow1
(W)     mul (16|M0) acc0.0<1>:f r48.0<1;1,0>:f r20.2<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r50.0<1;1,0>:f r20.2<0;1,0>:f
(W)     mad (16|M0) r48.0<1>:f acc0.0<1;0>:f r160.0<1;0>:f r17.2<0>:f
(W)     mad (16|M0) r50.0<1>:f acc2.0<1;0>:f r162.0<1;0>:f r17.2<0>:f
(W)     mul (16|M0) acc0.0<1>:f r52.0<1;1,0>:f r20.2<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r54.0<1;1,0>:f r20.2<0;1,0>:f
(W)     mad (16|M0) r52.0<1>:f acc0.0<1;0>:f r164.0<1;0>:f r17.2<0>:f
(W)     mad (16|M0) r54.0<1>:f acc2.0<1;0>:f r166.0<1;0>:f r17.2<0>:f
(W)     mul (16|M0) acc0.0<1>:f r56.0<1;1,0>:f r20.2<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r58.0<1;1,0>:f r20.2<0;1,0>:f
(W)     mad (16|M0) r56.0<1>:f acc0.0<1;0>:f r168.0<1;0>:f r17.2<0>:f
(W)     mad (16|M0) r58.0<1>:f acc2.0<1;0>:f r170.0<1;0>:f r17.2<0>:f
(W)     mul (16|M0) acc0.0<1>:f r60.0<1;1,0>:f r20.2<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r62.0<1;1,0>:f r20.2<0;1,0>:f
(W)     mad (16|M0) r60.0<1>:f acc0.0<1;0>:f r172.0<1;0>:f r17.2<0>:f
(W)     mad (16|M0) r62.0<1>:f acc2.0<1;0>:f r174.0<1;0>:f r17.2<0>:f
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r13.0<0;1,0>:ud 3:w
(W&~f0.0) jmpi Lrow1
(W)     mul (16|M0) acc0.0<1>:f r48.0<1;1,0>:f r20.3<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r50.0<1;1,0>:f r20.3<0;1,0>:f
(W)     mad (16|M0) r48.0<1>:f acc0.0<1;0>:f r176.0<1;0>:f r17.3<0>:f
(W)     mad (16|M0) r50.0<1>:f acc2.0<1;0>:f r178.0<1;0>:f r17.3<0>:f
(W)     mul (16|M0) acc0.0<1>:f r52.0<1;1,0>:f r20.3<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r54.0<1;1,0>:f r20.3<0;1,0>:f
(W)     mad (16|M0) r52.0<1>:f acc0.0<1;0>:f r180.0<1;0>:f r17.3<0>:f
(W)     mad (16|M0) r54.0<1>:f acc2.0<1;0>:f r182.0<1;0>:f r17.3<0>:f
(W)     mul (16|M0) acc0.0<1>:f r56.0<1;1,0>:f r20.3<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r58.0<1;1,0>:f r20.3<0;1,0>:f
(W)     mad (16|M0) r56.0<1>:f acc0.0<1;0>:f r184.0<1;0>:f r17.3<0>:f
(W)     mad (16|M0) r58.0<1>:f acc2.0<1;0>:f r186.0<1;0>:f r17.3<0>:f
(W)     mul (16|M0) acc0.0<1>:f r60.0<1;1,0>:f r20.3<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r62.0<1;1,0>:f r20.3<0;1,0>:f
(W)     mad (16|M0) r60.0<1>:f acc0.0<1;0>:f r188.0<1;0>:f r17.3<0>:f
(W)     mad (16|M0) r62.0<1>:f acc2.0<1;0>:f r190.0<1;0>:f r17.3<0>:f
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r13.0<0;1,0>:ud 4:w
(W&~f0.0) jmpi Lrow1
(W)     mul (16|M0) acc0.0<1>:f r48.0<1;1,0>:f r20.4<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r50.0<1;1,0>:f r20.4<0;1,0>:f
(W)     mad (16|M0) r48.0<1>:f acc0.0<1;0>:f r192.0<1;0>:f r17.4<0>:f
(W)     mad (16|M0) r50.0<1>:f acc2.0<1;0>:f r194.0<1;0>:f r17.4<0>:f
(W)     mul (16|M0) acc0.0<1>:f r52.0<1;1,0>:f r20.4<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r54.0<1;1,0>:f r20.4<0;1,0>:f
(W)     mad (16|M0) r52.0<1>:f acc0.0<1;0>:f r196.0<1;0>:f r17.4<0>:f
(W)     mad (16|M0) r54.0<1>:f acc2.0<1;0>:f r198.0<1;0>:f r17.4<0>:f
(W)     mul (16|M0) acc0.0<1>:f r56.0<1;1,0>:f r20.4<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r58.0<1;1,0>:f r20.4<0;1,0>:f
(W)     mad (16|M0) r56.0<1>:f acc0.0<1;0>:f r200.0<1;0>:f r17.4<0>:f
(W)     mad (16|M0) r58.0<1>:f acc2.0<1;0>:f r202.0<1;0>:f r17.4<0>:f
(W)     mul (16|M0) acc0.0<1>:f r60.0<1;1,0>:f r20.4<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r62.0<1;1,0>:f r20.4<0;1,0>:f
(W)     mad (16|M0) r60.0<1>:f acc0.0<1;0>:f r204.0<1;0>:f r17.4<0>:f
(W)     mad (16|M0) r62.0<1>:f acc2.0<1;0>:f r206.0<1;0>:f r17.4<0>:f
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r13.0<0;1,0>:ud 5:w
(W&~f0.0) jmpi Lrow1
(W)     mul (16|M0) acc0.0<1>:f r48.0<1;1,0>:f r20.5<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r50.0<1;1,0>:f r20.5<0;1,0>:f
(W)     mad (16|M0) r48.0<1>:f acc0.0<1;0>:f r208.0<1;0>:f r17.5<0>:f
(W)     mad (16|M0) r50.0<1>:f acc2.0<1;0>:f r210.0<1;0>:f r17.5<0>:f
(W)     mul (16|M0) acc0.0<1>:f r52.0<1;1,0>:f r20.5<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r54.0<1;1,0>:f r20.5<0;1,0>:f
(W)     mad (16|M0) r52.0<1>:f acc0.0<1;0>:f r212.0<1;0>:f r17.5<0>:f
(W)     mad (16|M0) r54.0<1>:f acc2.0<1;0>:f r214.0<1;0>:f r17.5<0>:f
(W)     mul (16|M0) acc0.0<1>:f r56.0<1;1,0>:f r20.5<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r58.0<1;1,0>:f r20.5<0;1,0>:f
(W)     mad (16|M0) r56.0<1>:f acc0.0<1;0>:f r216.0<1;0>:f r17.5<0>:f
(W)     mad (16|M0) r58.0<1>:f acc2.0<1;0>:f r218.0<1;0>:f r17.5<0>:f
(W)     mul (16|M0) acc0.0<1>:f r60.0<1;1,0>:f r20.5<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r62.0<1;1,0>:f r20.5<0;1,0>:f
(W)     mad (16|M0) r60.0<1>:f acc0.0<1;0>:f r220.0<1;0>:f r17.5<0>:f
(W)     mad (16|M0) r62.0<1>:f acc2.0<1;0>:f r222.0<1;0>:f r17.5<0>:f
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r13.0<0;1,0>:ud 6:w
(W&~f0.0) jmpi Lrow1
(W)     mul (16|M0) acc0.0<1>:f r48.0<1;1,0>:f r20.6<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r50.0<1;1,0>:f r20.6<0;1,0>:f
(W)     mad (16|M0) r48.0<1>:f acc0.0<1;0>:f r224.0<1;0>:f r17.6<0>:f
(W)     mad (16|M0) r50.0<1>:f acc2.0<1;0>:f r226.0<1;0>:f r17.6<0>:f
(W)     mul (16|M0) acc0.0<1>:f r52.0<1;1,0>:f r20.6<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r54.0<1;1,0>:f r20.6<0;1,0>:f
(W)     mad (16|M0) r52.0<1>:f acc0.0<1;0>:f r228.0<1;0>:f r17.6<0>:f
(W)     mad (16|M0) r54.0<1>:f acc2.0<1;0>:f r230.0<1;0>:f r17.6<0>:f
(W)     mul (16|M0) acc0.0<1>:f r56.0<1;1,0>:f r20.6<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r58.0<1;1,0>:f r20.6<0;1,0>:f
(W)     mad (16|M0) r56.0<1>:f acc0.0<1;0>:f r232.0<1;0>:f r17.6<0>:f
(W)     mad (16|M0) r58.0<1>:f acc2.0<1;0>:f r234.0<1;0>:f r17.6<0>:f
(W)     mul (16|M0) acc0.0<1>:f r60.0<1;1,0>:f r20.6<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r62.0<1;1,0>:f r20.6<0;1,0>:f
(W)     mad (16|M0) r60.0<1>:f acc0.0<1;0>:f r236.0<1;0>:f r17.6<0>:f
(W)     mad (16|M0) r62.0<1>:f acc2.0<1;0>:f r238.0<1;0>:f r17.6<0>:f
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r13.0<0;1,0>:ud 7:w
(W&~f0.0) jmpi Lrow1
(W)     mul (16|M0) acc0.0<1>:f r48.0<1;1,0>:f r20.7<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r50.0<1;1,0>:f r20.7<0;1,0>:f
(W)     mad (16|M0) r48.0<1>:f acc0.0<1;0>:f r240.0<1;0>:f r17.7<0>:f
(W)     mad (16|M0) r50.0<1>:f acc2.0<1;0>:f r242.0<1;0>:f r17.7<0>:f
(W)     mul (16|M0) acc0.0<1>:f r52.0<1;1,0>:f r20.7<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r54.0<1;1,0>:f r20.7<0;1,0>:f
(W)     mad (16|M0) r52.0<1>:f acc0.0<1;0>:f r244.0<1;0>:f r17.7<0>:f
(W)     mad (16|M0) r54.0<1>:f acc2.0<1;0>:f r246.0<1;0>:f r17.7<0>:f
(W)     mul (16|M0) acc0.0<1>:f r56.0<1;1,0>:f r20.7<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r58.0<1;1,0>:f r20.7<0;1,0>:f
(W)     mad (16|M0) r56.0<1>:f acc0.0<1;0>:f r248.0<1;0>:f r17.7<0>:f
(W)     mad (16|M0) r58.0<1>:f acc2.0<1;0>:f r250.0<1;0>:f r17.7<0>:f
(W)     mul (16|M0) acc0.0<1>:f r60.0<1;1,0>:f r20.7<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r62.0<1;1,0>:f r20.7<0;1,0>:f
(W)     mad (16|M0) r60.0<1>:f acc0.0<1;0>:f r252.0<1;0>:f r17.7<0>:f
(W)     mad (16|M0) r62.0<1>:f acc2.0<1;0>:f r254.0<1;0>:f r17.7<0>:f
Lrow1:
// Row 2 (r64..79, deltas r18).
        sync.allwr ($0,$1,$2,$3)
        sync.nop null {A@1}
(W)     mul (16|M0) acc0.0<1>:f r64.0<1;1,0>:f r20.0<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r66.0<1;1,0>:f r20.0<0;1,0>:f
(W)     mad (16|M0) r64.0<1>:f acc0.0<1;0>:f r128.0<1;0>:f r18.0<0>:f
(W)     mad (16|M0) r66.0<1>:f acc2.0<1;0>:f r130.0<1;0>:f r18.0<0>:f
(W)     mul (16|M0) acc0.0<1>:f r68.0<1;1,0>:f r20.0<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r70.0<1;1,0>:f r20.0<0;1,0>:f
(W)     mad (16|M0) r68.0<1>:f acc0.0<1;0>:f r132.0<1;0>:f r18.0<0>:f
(W)     mad (16|M0) r70.0<1>:f acc2.0<1;0>:f r134.0<1;0>:f r18.0<0>:f
(W)     mul (16|M0) acc0.0<1>:f r72.0<1;1,0>:f r20.0<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r74.0<1;1,0>:f r20.0<0;1,0>:f
(W)     mad (16|M0) r72.0<1>:f acc0.0<1;0>:f r136.0<1;0>:f r18.0<0>:f
(W)     mad (16|M0) r74.0<1>:f acc2.0<1;0>:f r138.0<1;0>:f r18.0<0>:f
(W)     mul (16|M0) acc0.0<1>:f r76.0<1;1,0>:f r20.0<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r78.0<1;1,0>:f r20.0<0;1,0>:f
(W)     mad (16|M0) r76.0<1>:f acc0.0<1;0>:f r140.0<1;0>:f r18.0<0>:f
(W)     mad (16|M0) r78.0<1>:f acc2.0<1;0>:f r142.0<1;0>:f r18.0<0>:f
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r13.0<0;1,0>:ud 1:w
(W&~f0.0) jmpi Lrow2
(W)     mul (16|M0) acc0.0<1>:f r64.0<1;1,0>:f r20.1<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r66.0<1;1,0>:f r20.1<0;1,0>:f
(W)     mad (16|M0) r64.0<1>:f acc0.0<1;0>:f r144.0<1;0>:f r18.1<0>:f
(W)     mad (16|M0) r66.0<1>:f acc2.0<1;0>:f r146.0<1;0>:f r18.1<0>:f
(W)     mul (16|M0) acc0.0<1>:f r68.0<1;1,0>:f r20.1<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r70.0<1;1,0>:f r20.1<0;1,0>:f
(W)     mad (16|M0) r68.0<1>:f acc0.0<1;0>:f r148.0<1;0>:f r18.1<0>:f
(W)     mad (16|M0) r70.0<1>:f acc2.0<1;0>:f r150.0<1;0>:f r18.1<0>:f
(W)     mul (16|M0) acc0.0<1>:f r72.0<1;1,0>:f r20.1<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r74.0<1;1,0>:f r20.1<0;1,0>:f
(W)     mad (16|M0) r72.0<1>:f acc0.0<1;0>:f r152.0<1;0>:f r18.1<0>:f
(W)     mad (16|M0) r74.0<1>:f acc2.0<1;0>:f r154.0<1;0>:f r18.1<0>:f
(W)     mul (16|M0) acc0.0<1>:f r76.0<1;1,0>:f r20.1<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r78.0<1;1,0>:f r20.1<0;1,0>:f
(W)     mad (16|M0) r76.0<1>:f acc0.0<1;0>:f r156.0<1;0>:f r18.1<0>:f
(W)     mad (16|M0) r78.0<1>:f acc2.0<1;0>:f r158.0<1;0>:f r18.1<0>:f
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r13.0<0;1,0>:ud 2:w
(W&~f0.0) jmpi Lrow2
(W)     mul (16|M0) acc0.0<1>:f r64.0<1;1,0>:f r20.2<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r66.0<1;1,0>:f r20.2<0;1,0>:f
(W)     mad (16|M0) r64.0<1>:f acc0.0<1;0>:f r160.0<1;0>:f r18.2<0>:f
(W)     mad (16|M0) r66.0<1>:f acc2.0<1;0>:f r162.0<1;0>:f r18.2<0>:f
(W)     mul (16|M0) acc0.0<1>:f r68.0<1;1,0>:f r20.2<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r70.0<1;1,0>:f r20.2<0;1,0>:f
(W)     mad (16|M0) r68.0<1>:f acc0.0<1;0>:f r164.0<1;0>:f r18.2<0>:f
(W)     mad (16|M0) r70.0<1>:f acc2.0<1;0>:f r166.0<1;0>:f r18.2<0>:f
(W)     mul (16|M0) acc0.0<1>:f r72.0<1;1,0>:f r20.2<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r74.0<1;1,0>:f r20.2<0;1,0>:f
(W)     mad (16|M0) r72.0<1>:f acc0.0<1;0>:f r168.0<1;0>:f r18.2<0>:f
(W)     mad (16|M0) r74.0<1>:f acc2.0<1;0>:f r170.0<1;0>:f r18.2<0>:f
(W)     mul (16|M0) acc0.0<1>:f r76.0<1;1,0>:f r20.2<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r78.0<1;1,0>:f r20.2<0;1,0>:f
(W)     mad (16|M0) r76.0<1>:f acc0.0<1;0>:f r172.0<1;0>:f r18.2<0>:f
(W)     mad (16|M0) r78.0<1>:f acc2.0<1;0>:f r174.0<1;0>:f r18.2<0>:f
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r13.0<0;1,0>:ud 3:w
(W&~f0.0) jmpi Lrow2
(W)     mul (16|M0) acc0.0<1>:f r64.0<1;1,0>:f r20.3<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r66.0<1;1,0>:f r20.3<0;1,0>:f
(W)     mad (16|M0) r64.0<1>:f acc0.0<1;0>:f r176.0<1;0>:f r18.3<0>:f
(W)     mad (16|M0) r66.0<1>:f acc2.0<1;0>:f r178.0<1;0>:f r18.3<0>:f
(W)     mul (16|M0) acc0.0<1>:f r68.0<1;1,0>:f r20.3<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r70.0<1;1,0>:f r20.3<0;1,0>:f
(W)     mad (16|M0) r68.0<1>:f acc0.0<1;0>:f r180.0<1;0>:f r18.3<0>:f
(W)     mad (16|M0) r70.0<1>:f acc2.0<1;0>:f r182.0<1;0>:f r18.3<0>:f
(W)     mul (16|M0) acc0.0<1>:f r72.0<1;1,0>:f r20.3<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r74.0<1;1,0>:f r20.3<0;1,0>:f
(W)     mad (16|M0) r72.0<1>:f acc0.0<1;0>:f r184.0<1;0>:f r18.3<0>:f
(W)     mad (16|M0) r74.0<1>:f acc2.0<1;0>:f r186.0<1;0>:f r18.3<0>:f
(W)     mul (16|M0) acc0.0<1>:f r76.0<1;1,0>:f r20.3<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r78.0<1;1,0>:f r20.3<0;1,0>:f
(W)     mad (16|M0) r76.0<1>:f acc0.0<1;0>:f r188.0<1;0>:f r18.3<0>:f
(W)     mad (16|M0) r78.0<1>:f acc2.0<1;0>:f r190.0<1;0>:f r18.3<0>:f
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r13.0<0;1,0>:ud 4:w
(W&~f0.0) jmpi Lrow2
(W)     mul (16|M0) acc0.0<1>:f r64.0<1;1,0>:f r20.4<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r66.0<1;1,0>:f r20.4<0;1,0>:f
(W)     mad (16|M0) r64.0<1>:f acc0.0<1;0>:f r192.0<1;0>:f r18.4<0>:f
(W)     mad (16|M0) r66.0<1>:f acc2.0<1;0>:f r194.0<1;0>:f r18.4<0>:f
(W)     mul (16|M0) acc0.0<1>:f r68.0<1;1,0>:f r20.4<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r70.0<1;1,0>:f r20.4<0;1,0>:f
(W)     mad (16|M0) r68.0<1>:f acc0.0<1;0>:f r196.0<1;0>:f r18.4<0>:f
(W)     mad (16|M0) r70.0<1>:f acc2.0<1;0>:f r198.0<1;0>:f r18.4<0>:f
(W)     mul (16|M0) acc0.0<1>:f r72.0<1;1,0>:f r20.4<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r74.0<1;1,0>:f r20.4<0;1,0>:f
(W)     mad (16|M0) r72.0<1>:f acc0.0<1;0>:f r200.0<1;0>:f r18.4<0>:f
(W)     mad (16|M0) r74.0<1>:f acc2.0<1;0>:f r202.0<1;0>:f r18.4<0>:f
(W)     mul (16|M0) acc0.0<1>:f r76.0<1;1,0>:f r20.4<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r78.0<1;1,0>:f r20.4<0;1,0>:f
(W)     mad (16|M0) r76.0<1>:f acc0.0<1;0>:f r204.0<1;0>:f r18.4<0>:f
(W)     mad (16|M0) r78.0<1>:f acc2.0<1;0>:f r206.0<1;0>:f r18.4<0>:f
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r13.0<0;1,0>:ud 5:w
(W&~f0.0) jmpi Lrow2
(W)     mul (16|M0) acc0.0<1>:f r64.0<1;1,0>:f r20.5<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r66.0<1;1,0>:f r20.5<0;1,0>:f
(W)     mad (16|M0) r64.0<1>:f acc0.0<1;0>:f r208.0<1;0>:f r18.5<0>:f
(W)     mad (16|M0) r66.0<1>:f acc2.0<1;0>:f r210.0<1;0>:f r18.5<0>:f
(W)     mul (16|M0) acc0.0<1>:f r68.0<1;1,0>:f r20.5<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r70.0<1;1,0>:f r20.5<0;1,0>:f
(W)     mad (16|M0) r68.0<1>:f acc0.0<1;0>:f r212.0<1;0>:f r18.5<0>:f
(W)     mad (16|M0) r70.0<1>:f acc2.0<1;0>:f r214.0<1;0>:f r18.5<0>:f
(W)     mul (16|M0) acc0.0<1>:f r72.0<1;1,0>:f r20.5<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r74.0<1;1,0>:f r20.5<0;1,0>:f
(W)     mad (16|M0) r72.0<1>:f acc0.0<1;0>:f r216.0<1;0>:f r18.5<0>:f
(W)     mad (16|M0) r74.0<1>:f acc2.0<1;0>:f r218.0<1;0>:f r18.5<0>:f
(W)     mul (16|M0) acc0.0<1>:f r76.0<1;1,0>:f r20.5<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r78.0<1;1,0>:f r20.5<0;1,0>:f
(W)     mad (16|M0) r76.0<1>:f acc0.0<1;0>:f r220.0<1;0>:f r18.5<0>:f
(W)     mad (16|M0) r78.0<1>:f acc2.0<1;0>:f r222.0<1;0>:f r18.5<0>:f
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r13.0<0;1,0>:ud 6:w
(W&~f0.0) jmpi Lrow2
(W)     mul (16|M0) acc0.0<1>:f r64.0<1;1,0>:f r20.6<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r66.0<1;1,0>:f r20.6<0;1,0>:f
(W)     mad (16|M0) r64.0<1>:f acc0.0<1;0>:f r224.0<1;0>:f r18.6<0>:f
(W)     mad (16|M0) r66.0<1>:f acc2.0<1;0>:f r226.0<1;0>:f r18.6<0>:f
(W)     mul (16|M0) acc0.0<1>:f r68.0<1;1,0>:f r20.6<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r70.0<1;1,0>:f r20.6<0;1,0>:f
(W)     mad (16|M0) r68.0<1>:f acc0.0<1;0>:f r228.0<1;0>:f r18.6<0>:f
(W)     mad (16|M0) r70.0<1>:f acc2.0<1;0>:f r230.0<1;0>:f r18.6<0>:f
(W)     mul (16|M0) acc0.0<1>:f r72.0<1;1,0>:f r20.6<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r74.0<1;1,0>:f r20.6<0;1,0>:f
(W)     mad (16|M0) r72.0<1>:f acc0.0<1;0>:f r232.0<1;0>:f r18.6<0>:f
(W)     mad (16|M0) r74.0<1>:f acc2.0<1;0>:f r234.0<1;0>:f r18.6<0>:f
(W)     mul (16|M0) acc0.0<1>:f r76.0<1;1,0>:f r20.6<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r78.0<1;1,0>:f r20.6<0;1,0>:f
(W)     mad (16|M0) r76.0<1>:f acc0.0<1;0>:f r236.0<1;0>:f r18.6<0>:f
(W)     mad (16|M0) r78.0<1>:f acc2.0<1;0>:f r238.0<1;0>:f r18.6<0>:f
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r13.0<0;1,0>:ud 7:w
(W&~f0.0) jmpi Lrow2
(W)     mul (16|M0) acc0.0<1>:f r64.0<1;1,0>:f r20.7<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r66.0<1;1,0>:f r20.7<0;1,0>:f
(W)     mad (16|M0) r64.0<1>:f acc0.0<1;0>:f r240.0<1;0>:f r18.7<0>:f
(W)     mad (16|M0) r66.0<1>:f acc2.0<1;0>:f r242.0<1;0>:f r18.7<0>:f
(W)     mul (16|M0) acc0.0<1>:f r68.0<1;1,0>:f r20.7<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r70.0<1;1,0>:f r20.7<0;1,0>:f
(W)     mad (16|M0) r68.0<1>:f acc0.0<1;0>:f r244.0<1;0>:f r18.7<0>:f
(W)     mad (16|M0) r70.0<1>:f acc2.0<1;0>:f r246.0<1;0>:f r18.7<0>:f
(W)     mul (16|M0) acc0.0<1>:f r72.0<1;1,0>:f r20.7<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r74.0<1;1,0>:f r20.7<0;1,0>:f
(W)     mad (16|M0) r72.0<1>:f acc0.0<1;0>:f r248.0<1;0>:f r18.7<0>:f
(W)     mad (16|M0) r74.0<1>:f acc2.0<1;0>:f r250.0<1;0>:f r18.7<0>:f
(W)     mul (16|M0) acc0.0<1>:f r76.0<1;1,0>:f r20.7<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r78.0<1;1,0>:f r20.7<0;1,0>:f
(W)     mad (16|M0) r76.0<1>:f acc0.0<1;0>:f r252.0<1;0>:f r18.7<0>:f
(W)     mad (16|M0) r78.0<1>:f acc2.0<1;0>:f r254.0<1;0>:f r18.7<0>:f
Lrow2:
// Row 3 (r80..95, deltas r19).
        sync.allwr ($6,$7,$8,$9)
        sync.nop null {A@1}
(W)     mul (16|M0) acc0.0<1>:f r80.0<1;1,0>:f r20.0<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r82.0<1;1,0>:f r20.0<0;1,0>:f
(W)     mad (16|M0) r80.0<1>:f acc0.0<1;0>:f r128.0<1;0>:f r19.0<0>:f
(W)     mad (16|M0) r82.0<1>:f acc2.0<1;0>:f r130.0<1;0>:f r19.0<0>:f
(W)     mul (16|M0) acc0.0<1>:f r84.0<1;1,0>:f r20.0<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r86.0<1;1,0>:f r20.0<0;1,0>:f
(W)     mad (16|M0) r84.0<1>:f acc0.0<1;0>:f r132.0<1;0>:f r19.0<0>:f
(W)     mad (16|M0) r86.0<1>:f acc2.0<1;0>:f r134.0<1;0>:f r19.0<0>:f
(W)     mul (16|M0) acc0.0<1>:f r88.0<1;1,0>:f r20.0<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r90.0<1;1,0>:f r20.0<0;1,0>:f
(W)     mad (16|M0) r88.0<1>:f acc0.0<1;0>:f r136.0<1;0>:f r19.0<0>:f
(W)     mad (16|M0) r90.0<1>:f acc2.0<1;0>:f r138.0<1;0>:f r19.0<0>:f
(W)     mul (16|M0) acc0.0<1>:f r92.0<1;1,0>:f r20.0<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r94.0<1;1,0>:f r20.0<0;1,0>:f
(W)     mad (16|M0) r92.0<1>:f acc0.0<1;0>:f r140.0<1;0>:f r19.0<0>:f
(W)     mad (16|M0) r94.0<1>:f acc2.0<1;0>:f r142.0<1;0>:f r19.0<0>:f
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r13.0<0;1,0>:ud 1:w
(W&~f0.0) jmpi Lrow3
(W)     mul (16|M0) acc0.0<1>:f r80.0<1;1,0>:f r20.1<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r82.0<1;1,0>:f r20.1<0;1,0>:f
(W)     mad (16|M0) r80.0<1>:f acc0.0<1;0>:f r144.0<1;0>:f r19.1<0>:f
(W)     mad (16|M0) r82.0<1>:f acc2.0<1;0>:f r146.0<1;0>:f r19.1<0>:f
(W)     mul (16|M0) acc0.0<1>:f r84.0<1;1,0>:f r20.1<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r86.0<1;1,0>:f r20.1<0;1,0>:f
(W)     mad (16|M0) r84.0<1>:f acc0.0<1;0>:f r148.0<1;0>:f r19.1<0>:f
(W)     mad (16|M0) r86.0<1>:f acc2.0<1;0>:f r150.0<1;0>:f r19.1<0>:f
(W)     mul (16|M0) acc0.0<1>:f r88.0<1;1,0>:f r20.1<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r90.0<1;1,0>:f r20.1<0;1,0>:f
(W)     mad (16|M0) r88.0<1>:f acc0.0<1;0>:f r152.0<1;0>:f r19.1<0>:f
(W)     mad (16|M0) r90.0<1>:f acc2.0<1;0>:f r154.0<1;0>:f r19.1<0>:f
(W)     mul (16|M0) acc0.0<1>:f r92.0<1;1,0>:f r20.1<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r94.0<1;1,0>:f r20.1<0;1,0>:f
(W)     mad (16|M0) r92.0<1>:f acc0.0<1;0>:f r156.0<1;0>:f r19.1<0>:f
(W)     mad (16|M0) r94.0<1>:f acc2.0<1;0>:f r158.0<1;0>:f r19.1<0>:f
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r13.0<0;1,0>:ud 2:w
(W&~f0.0) jmpi Lrow3
(W)     mul (16|M0) acc0.0<1>:f r80.0<1;1,0>:f r20.2<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r82.0<1;1,0>:f r20.2<0;1,0>:f
(W)     mad (16|M0) r80.0<1>:f acc0.0<1;0>:f r160.0<1;0>:f r19.2<0>:f
(W)     mad (16|M0) r82.0<1>:f acc2.0<1;0>:f r162.0<1;0>:f r19.2<0>:f
(W)     mul (16|M0) acc0.0<1>:f r84.0<1;1,0>:f r20.2<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r86.0<1;1,0>:f r20.2<0;1,0>:f
(W)     mad (16|M0) r84.0<1>:f acc0.0<1;0>:f r164.0<1;0>:f r19.2<0>:f
(W)     mad (16|M0) r86.0<1>:f acc2.0<1;0>:f r166.0<1;0>:f r19.2<0>:f
(W)     mul (16|M0) acc0.0<1>:f r88.0<1;1,0>:f r20.2<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r90.0<1;1,0>:f r20.2<0;1,0>:f
(W)     mad (16|M0) r88.0<1>:f acc0.0<1;0>:f r168.0<1;0>:f r19.2<0>:f
(W)     mad (16|M0) r90.0<1>:f acc2.0<1;0>:f r170.0<1;0>:f r19.2<0>:f
(W)     mul (16|M0) acc0.0<1>:f r92.0<1;1,0>:f r20.2<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r94.0<1;1,0>:f r20.2<0;1,0>:f
(W)     mad (16|M0) r92.0<1>:f acc0.0<1;0>:f r172.0<1;0>:f r19.2<0>:f
(W)     mad (16|M0) r94.0<1>:f acc2.0<1;0>:f r174.0<1;0>:f r19.2<0>:f
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r13.0<0;1,0>:ud 3:w
(W&~f0.0) jmpi Lrow3
(W)     mul (16|M0) acc0.0<1>:f r80.0<1;1,0>:f r20.3<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r82.0<1;1,0>:f r20.3<0;1,0>:f
(W)     mad (16|M0) r80.0<1>:f acc0.0<1;0>:f r176.0<1;0>:f r19.3<0>:f
(W)     mad (16|M0) r82.0<1>:f acc2.0<1;0>:f r178.0<1;0>:f r19.3<0>:f
(W)     mul (16|M0) acc0.0<1>:f r84.0<1;1,0>:f r20.3<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r86.0<1;1,0>:f r20.3<0;1,0>:f
(W)     mad (16|M0) r84.0<1>:f acc0.0<1;0>:f r180.0<1;0>:f r19.3<0>:f
(W)     mad (16|M0) r86.0<1>:f acc2.0<1;0>:f r182.0<1;0>:f r19.3<0>:f
(W)     mul (16|M0) acc0.0<1>:f r88.0<1;1,0>:f r20.3<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r90.0<1;1,0>:f r20.3<0;1,0>:f
(W)     mad (16|M0) r88.0<1>:f acc0.0<1;0>:f r184.0<1;0>:f r19.3<0>:f
(W)     mad (16|M0) r90.0<1>:f acc2.0<1;0>:f r186.0<1;0>:f r19.3<0>:f
(W)     mul (16|M0) acc0.0<1>:f r92.0<1;1,0>:f r20.3<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r94.0<1;1,0>:f r20.3<0;1,0>:f
(W)     mad (16|M0) r92.0<1>:f acc0.0<1;0>:f r188.0<1;0>:f r19.3<0>:f
(W)     mad (16|M0) r94.0<1>:f acc2.0<1;0>:f r190.0<1;0>:f r19.3<0>:f
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r13.0<0;1,0>:ud 4:w
(W&~f0.0) jmpi Lrow3
(W)     mul (16|M0) acc0.0<1>:f r80.0<1;1,0>:f r20.4<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r82.0<1;1,0>:f r20.4<0;1,0>:f
(W)     mad (16|M0) r80.0<1>:f acc0.0<1;0>:f r192.0<1;0>:f r19.4<0>:f
(W)     mad (16|M0) r82.0<1>:f acc2.0<1;0>:f r194.0<1;0>:f r19.4<0>:f
(W)     mul (16|M0) acc0.0<1>:f r84.0<1;1,0>:f r20.4<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r86.0<1;1,0>:f r20.4<0;1,0>:f
(W)     mad (16|M0) r84.0<1>:f acc0.0<1;0>:f r196.0<1;0>:f r19.4<0>:f
(W)     mad (16|M0) r86.0<1>:f acc2.0<1;0>:f r198.0<1;0>:f r19.4<0>:f
(W)     mul (16|M0) acc0.0<1>:f r88.0<1;1,0>:f r20.4<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r90.0<1;1,0>:f r20.4<0;1,0>:f
(W)     mad (16|M0) r88.0<1>:f acc0.0<1;0>:f r200.0<1;0>:f r19.4<0>:f
(W)     mad (16|M0) r90.0<1>:f acc2.0<1;0>:f r202.0<1;0>:f r19.4<0>:f
(W)     mul (16|M0) acc0.0<1>:f r92.0<1;1,0>:f r20.4<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r94.0<1;1,0>:f r20.4<0;1,0>:f
(W)     mad (16|M0) r92.0<1>:f acc0.0<1;0>:f r204.0<1;0>:f r19.4<0>:f
(W)     mad (16|M0) r94.0<1>:f acc2.0<1;0>:f r206.0<1;0>:f r19.4<0>:f
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r13.0<0;1,0>:ud 5:w
(W&~f0.0) jmpi Lrow3
(W)     mul (16|M0) acc0.0<1>:f r80.0<1;1,0>:f r20.5<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r82.0<1;1,0>:f r20.5<0;1,0>:f
(W)     mad (16|M0) r80.0<1>:f acc0.0<1;0>:f r208.0<1;0>:f r19.5<0>:f
(W)     mad (16|M0) r82.0<1>:f acc2.0<1;0>:f r210.0<1;0>:f r19.5<0>:f
(W)     mul (16|M0) acc0.0<1>:f r84.0<1;1,0>:f r20.5<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r86.0<1;1,0>:f r20.5<0;1,0>:f
(W)     mad (16|M0) r84.0<1>:f acc0.0<1;0>:f r212.0<1;0>:f r19.5<0>:f
(W)     mad (16|M0) r86.0<1>:f acc2.0<1;0>:f r214.0<1;0>:f r19.5<0>:f
(W)     mul (16|M0) acc0.0<1>:f r88.0<1;1,0>:f r20.5<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r90.0<1;1,0>:f r20.5<0;1,0>:f
(W)     mad (16|M0) r88.0<1>:f acc0.0<1;0>:f r216.0<1;0>:f r19.5<0>:f
(W)     mad (16|M0) r90.0<1>:f acc2.0<1;0>:f r218.0<1;0>:f r19.5<0>:f
(W)     mul (16|M0) acc0.0<1>:f r92.0<1;1,0>:f r20.5<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r94.0<1;1,0>:f r20.5<0;1,0>:f
(W)     mad (16|M0) r92.0<1>:f acc0.0<1;0>:f r220.0<1;0>:f r19.5<0>:f
(W)     mad (16|M0) r94.0<1>:f acc2.0<1;0>:f r222.0<1;0>:f r19.5<0>:f
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r13.0<0;1,0>:ud 6:w
(W&~f0.0) jmpi Lrow3
(W)     mul (16|M0) acc0.0<1>:f r80.0<1;1,0>:f r20.6<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r82.0<1;1,0>:f r20.6<0;1,0>:f
(W)     mad (16|M0) r80.0<1>:f acc0.0<1;0>:f r224.0<1;0>:f r19.6<0>:f
(W)     mad (16|M0) r82.0<1>:f acc2.0<1;0>:f r226.0<1;0>:f r19.6<0>:f
(W)     mul (16|M0) acc0.0<1>:f r84.0<1;1,0>:f r20.6<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r86.0<1;1,0>:f r20.6<0;1,0>:f
(W)     mad (16|M0) r84.0<1>:f acc0.0<1;0>:f r228.0<1;0>:f r19.6<0>:f
(W)     mad (16|M0) r86.0<1>:f acc2.0<1;0>:f r230.0<1;0>:f r19.6<0>:f
(W)     mul (16|M0) acc0.0<1>:f r88.0<1;1,0>:f r20.6<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r90.0<1;1,0>:f r20.6<0;1,0>:f
(W)     mad (16|M0) r88.0<1>:f acc0.0<1;0>:f r232.0<1;0>:f r19.6<0>:f
(W)     mad (16|M0) r90.0<1>:f acc2.0<1;0>:f r234.0<1;0>:f r19.6<0>:f
(W)     mul (16|M0) acc0.0<1>:f r92.0<1;1,0>:f r20.6<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r94.0<1;1,0>:f r20.6<0;1,0>:f
(W)     mad (16|M0) r92.0<1>:f acc0.0<1;0>:f r236.0<1;0>:f r19.6<0>:f
(W)     mad (16|M0) r94.0<1>:f acc2.0<1;0>:f r238.0<1;0>:f r19.6<0>:f
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r13.0<0;1,0>:ud 7:w
(W&~f0.0) jmpi Lrow3
(W)     mul (16|M0) acc0.0<1>:f r80.0<1;1,0>:f r20.7<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r82.0<1;1,0>:f r20.7<0;1,0>:f
(W)     mad (16|M0) r80.0<1>:f acc0.0<1;0>:f r240.0<1;0>:f r19.7<0>:f
(W)     mad (16|M0) r82.0<1>:f acc2.0<1;0>:f r242.0<1;0>:f r19.7<0>:f
(W)     mul (16|M0) acc0.0<1>:f r84.0<1;1,0>:f r20.7<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r86.0<1;1,0>:f r20.7<0;1,0>:f
(W)     mad (16|M0) r84.0<1>:f acc0.0<1;0>:f r244.0<1;0>:f r19.7<0>:f
(W)     mad (16|M0) r86.0<1>:f acc2.0<1;0>:f r246.0<1;0>:f r19.7<0>:f
(W)     mul (16|M0) acc0.0<1>:f r88.0<1;1,0>:f r20.7<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r90.0<1;1,0>:f r20.7<0;1,0>:f
(W)     mad (16|M0) r88.0<1>:f acc0.0<1;0>:f r248.0<1;0>:f r19.7<0>:f
(W)     mad (16|M0) r90.0<1>:f acc2.0<1;0>:f r250.0<1;0>:f r19.7<0>:f
(W)     mul (16|M0) acc0.0<1>:f r92.0<1;1,0>:f r20.7<0;1,0>:f
(W)     mul (16|M0) acc2.0<1>:f r94.0<1;1,0>:f r20.7<0;1,0>:f
(W)     mad (16|M0) r92.0<1>:f acc0.0<1;0>:f r252.0<1;0>:f r19.7<0>:f
(W)     mad (16|M0) r94.0<1>:f acc2.0<1;0>:f r254.0<1;0>:f r19.7<0>:f
Lrow3:
// r13.6/.7 ends past the replayed records, where this token's record goes. The carry by compare.
(W)     mul (1|M0) r23.0<1>:ud r13.0<0;1,0>:uw 0x8800:uw {A@1}
(W)     add (1|M0) r13.6<1>:ud r13.6<0;1,0>:ud r23.0<0;1,0>:ud {I@1}
(W)     cmp (1|M0) (lt)f0.0 r10.0<1>:ud r13.6<0;1,0>:ud r23.0<0;1,0>:ud {I@1}
(W)     and (1|M0) r10.0<1>:ud r10.0<0;1,0>:ud 1:w {I@1}
(W)     add (1|M0) r13.7<1>:ud r13.7<0;1,0>:ud r10.0<0;1,0>:ud {I@1}
(W)     jmpi Lreplayed
// Nothing owed: the rest of the state.
Lplain:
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
Lreplayed:
        sync.allwr ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)
        sync.nop null {Compacted,A@1}
// K and Q: 8 group bases, r16 (low) and r17 (high), words 0..3 for K (r12.4, r14.4) and 4..7 for Q (r12.3, r14.3),
// 128 bytes apart. r7 still holds 128 * lane + 1024 from the state loads, so r7 & 0x180 is 128 * (lane & 3). x is at
// least 128-byte aligned, so adding a lane's offset to a base never carries.
// K is addressed from the registers of Q, Q from those of the lane sums.
        and (8|M0) r7.0<1>:ud r7.0<1;1,0>:ud 0x180:uw
(W)     mov (4|M0) r16.0<1>:ud r12.4<0;1,0>:ud
(W)     mov (4|M0) r16.4<1>:ud r12.3<0;1,0>:ud
(W)     mov (4|M0) r17.0<1>:ud r14.4<0;1,0>:ud
(W)     mov (4|M0) r17.4<1>:ud r14.3<0;1,0>:ud
        addc (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r7.0<1;1,0>:ud {AccWrEn,Compacted,A@1}
        mov (8|M0) r9.0<1>:ud acc0.0<1;1,0>:ud {Compacted}
        add (8|M0) r17.0<1>:ud r17.0<1;1,0>:ud r9.0<1;1,0>:ud {Compacted,I@1}
        add (8|M0) r112.0<2>:ud r3.0<1;1,0>:ud r16.0<0;1,0>:ud {Compacted,A@1}
        mov (8|M0) r112.1<2>:ud r17.0<0;1,0>:ud
        add (8|M0) r114.0<2>:ud r3.0<1;1,0>:ud r16.1<0;1,0>:ud {Compacted}
        mov (8|M0) r114.1<2>:ud r17.1<0;1,0>:ud
        add (8|M0) r116.0<2>:ud r3.0<1;1,0>:ud r16.2<0;1,0>:ud {Compacted}
        mov (8|M0) r116.1<2>:ud r17.2<0;1,0>:ud
        add (8|M0) r118.0<2>:ud r3.0<1;1,0>:ud r16.3<0;1,0>:ud {Compacted}
        mov (8|M0) r118.1<2>:ud r17.3<0;1,0>:ud
        add (8|M0) r18.0<2>:ud r3.0<1;1,0>:ud r16.4<0;1,0>:ud {Compacted}
        mov (8|M0) r18.1<2>:ud r17.4<0;1,0>:ud
        add (8|M0) r20.0<2>:ud r3.0<1;1,0>:ud r16.5<0;1,0>:ud {Compacted}
        mov (8|M0) r20.1<2>:ud r17.5<0;1,0>:ud
        add (8|M0) r22.0<2>:ud r3.0<1;1,0>:ud r16.6<0;1,0>:ud {Compacted}
        mov (8|M0) r22.1<2>:ud r17.6<0;1,0>:ud
        add (8|M0) r24.0<2>:ud r3.0<1;1,0>:ud r16.7<0;1,0>:ud {Compacted}
        mov (8|M0) r24.1<2>:ud r17.7<0;1,0>:ud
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
(W)     add (1|M0) r30.0<1>:f r26.0<0;1,0>:f r4.0<0;1,0>:f {Compacted,$0.dst}
(W)     mul (1|M0) r30.1<1>:f r27.0<0;1,0>:f -1.442695e+00:f {$1.dst}
(W)     cmp (1|M0) (gt)f0.0 null<1>:f r30.0<0;1,0>:f 20.0:f {F@2}
(W)     math.exp (1|M0) r30.2<1>:f r30.1<0;1,0>:f {@2,$11}
(W)     mul (1|M0) r30.3<1>:f r30.0<0;1,0>:f 1.442695e+00:f
(W)     math.exp (1|M0) r30.4<1>:f r30.3<0;1,0>:f {@1,$12}
        sync.allwr ($3,$4,$5,$6)
        mul (8|M0) acc0.0<1>:f r39.0<1;1,0>:f r103.0<1;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r55.0<1;1,0>:f r103.0<1;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r71.0<1;1,0>:f r103.0<1;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r87.0<1;1,0>:f r103.0<1;1,0>:f {Compacted}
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
        sync.nop null {Compacted,$14.dst}
(W)     mul (1|M0) r29.3<1>:f r29.3<0;1,0>:f r29.2<0;1,0>:f {F@1}
(W&f1.0) mov (1|M0) r29.3<1>:f r30.4<0;1,0>:f {F@1}
(W)     mul (1|M0) r29.3<1>:f r29.3<0;1,0>:f 6.931472e-01:f {F@1}
(W&f0.0) mov (1|M0) r29.3<1>:f r30.0<0;1,0>:f {F@1}
(W)     mul (1|M0) r29.3<1>:f r29.3<0;1,0>:f 1.442695e+00:f {F@1}
(W)     mul (1|M0) r29.3<1>:f r29.3<0;1,0>:f r5.0<0;1,0>:f {Compacted,F@1}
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
(W)     add (8|M0) r1.0<1>:f r23.0<1;1,0>:f r22.0<1;1,0>:f {Compacted,I@3}
(W)     add (8|M0) r2.0<1>:f r25.0<1;1,0>:f r24.0<1;1,0>:f {Compacted,I@1}
(W)     mov (8|M0) r22.0<1>:ud r1.1<2;1,0>:ud {F@1}
(W)     mov (8|M0) r23.0<1>:ud r1.0<2;1,0>:ud
(W)     add (8|M0) r3.0<1>:f r23.0<1;1,0>:f r22.0<1;1,0>:f {Compacted,I@1}
(W)     mov (4|M0) r22.0<1>:ud r3.1<2;1,0>:ud {F@1}
(W)     mov (4|M0) r23.0<1>:ud r3.0<2;1,0>:ud
(W)     add (4|M0) r26.0<1>:f r23.0<1;1,0>:f r22.0<1;1,0>:f {I@1}
// delta = (value - decay * product) * gate.
        sync.allwr ($2,$12,$13)
(W)     mad (4|M0) r27.0<1>:f r28.0<1;0>:f r26.0<1;0>:f -r29.4<0>:f {F@1}
(W)     mul (4|M0) r31.0<1>:f r27.0<1;1,0>:f r29.1<0;1,0>:f {F@1}
// state = state * decay, rounded, then + K * delta fused.
        mul (8|M0) acc0.0<1>:f r32.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r33.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r34.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r35.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mad (8|M0) r32.0<1>:f acc0.0<1;0>:f r96.0<1;0>:f r31.0<0>:f {Compacted,F@5}
        mad (8|M0) r33.0<1>:f acc1.0<1;0>:f r97.0<1;0>:f r31.0<0>:f {Compacted}
        mad (8|M0) r34.0<1>:f acc2.0<1;0>:f r98.0<1;0>:f r31.0<0>:f {Compacted}
        mad (8|M0) r35.0<1>:f acc3.0<1;0>:f r99.0<1;0>:f r31.0<0>:f {Compacted}
        mul (8|M0) acc0.0<1>:f r36.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r37.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r38.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r39.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mad (8|M0) r36.0<1>:f acc0.0<1;0>:f r100.0<1;0>:f r31.0<0>:f {Compacted}
        mad (8|M0) r37.0<1>:f acc1.0<1;0>:f r101.0<1;0>:f r31.0<0>:f {Compacted}
        mad (8|M0) r38.0<1>:f acc2.0<1;0>:f r102.0<1;0>:f r31.0<0>:f {Compacted}
        mad (8|M0) r39.0<1>:f acc3.0<1;0>:f r103.0<1;0>:f r31.0<0>:f {Compacted}
        mul (8|M0) acc0.0<1>:f r40.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r41.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r42.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r43.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mad (8|M0) r40.0<1>:f acc0.0<1;0>:f r104.0<1;0>:f r31.0<0>:f {Compacted}
        mad (8|M0) r41.0<1>:f acc1.0<1;0>:f r105.0<1;0>:f r31.0<0>:f {Compacted}
        mad (8|M0) r42.0<1>:f acc2.0<1;0>:f r106.0<1;0>:f r31.0<0>:f {Compacted}
        mad (8|M0) r43.0<1>:f acc3.0<1;0>:f r107.0<1;0>:f r31.0<0>:f {Compacted}
        mul (8|M0) acc0.0<1>:f r44.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r45.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r46.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r47.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mad (8|M0) r44.0<1>:f acc0.0<1;0>:f r108.0<1;0>:f r31.0<0>:f {Compacted}
        mad (8|M0) r45.0<1>:f acc1.0<1;0>:f r109.0<1;0>:f r31.0<0>:f {Compacted}
        mad (8|M0) r46.0<1>:f acc2.0<1;0>:f r110.0<1;0>:f r31.0<0>:f {Compacted}
        mad (8|M0) r47.0<1>:f acc3.0<1;0>:f r111.0<1;0>:f r31.0<0>:f {Compacted}
        mul (8|M0) acc0.0<1>:f r48.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r49.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r50.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r51.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mad (8|M0) r48.0<1>:f acc0.0<1;0>:f r96.0<1;0>:f r31.1<0>:f {Compacted}
        mad (8|M0) r49.0<1>:f acc1.0<1;0>:f r97.0<1;0>:f r31.1<0>:f {Compacted}
        mad (8|M0) r50.0<1>:f acc2.0<1;0>:f r98.0<1;0>:f r31.1<0>:f {Compacted}
        mad (8|M0) r51.0<1>:f acc3.0<1;0>:f r99.0<1;0>:f r31.1<0>:f {Compacted}
        mul (8|M0) acc0.0<1>:f r52.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r53.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r54.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r55.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mad (8|M0) r52.0<1>:f acc0.0<1;0>:f r100.0<1;0>:f r31.1<0>:f {Compacted}
        mad (8|M0) r53.0<1>:f acc1.0<1;0>:f r101.0<1;0>:f r31.1<0>:f {Compacted}
        mad (8|M0) r54.0<1>:f acc2.0<1;0>:f r102.0<1;0>:f r31.1<0>:f {Compacted}
        mad (8|M0) r55.0<1>:f acc3.0<1;0>:f r103.0<1;0>:f r31.1<0>:f {Compacted}
        mul (8|M0) acc0.0<1>:f r56.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r57.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r58.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r59.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mad (8|M0) r56.0<1>:f acc0.0<1;0>:f r104.0<1;0>:f r31.1<0>:f {Compacted}
        mad (8|M0) r57.0<1>:f acc1.0<1;0>:f r105.0<1;0>:f r31.1<0>:f {Compacted}
        mad (8|M0) r58.0<1>:f acc2.0<1;0>:f r106.0<1;0>:f r31.1<0>:f {Compacted}
        mad (8|M0) r59.0<1>:f acc3.0<1;0>:f r107.0<1;0>:f r31.1<0>:f {Compacted}
        mul (8|M0) acc0.0<1>:f r60.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r61.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r62.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r63.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mad (8|M0) r60.0<1>:f acc0.0<1;0>:f r108.0<1;0>:f r31.1<0>:f {Compacted}
        mad (8|M0) r61.0<1>:f acc1.0<1;0>:f r109.0<1;0>:f r31.1<0>:f {Compacted}
        mad (8|M0) r62.0<1>:f acc2.0<1;0>:f r110.0<1;0>:f r31.1<0>:f {Compacted}
        mad (8|M0) r63.0<1>:f acc3.0<1;0>:f r111.0<1;0>:f r31.1<0>:f {Compacted}
        mul (8|M0) acc0.0<1>:f r64.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r65.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r66.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r67.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mad (8|M0) r64.0<1>:f acc0.0<1;0>:f r96.0<1;0>:f r31.2<0>:f {Compacted}
        mad (8|M0) r65.0<1>:f acc1.0<1;0>:f r97.0<1;0>:f r31.2<0>:f {Compacted}
        mad (8|M0) r66.0<1>:f acc2.0<1;0>:f r98.0<1;0>:f r31.2<0>:f {Compacted}
        mad (8|M0) r67.0<1>:f acc3.0<1;0>:f r99.0<1;0>:f r31.2<0>:f {Compacted}
        mul (8|M0) acc0.0<1>:f r68.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r69.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r70.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r71.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mad (8|M0) r68.0<1>:f acc0.0<1;0>:f r100.0<1;0>:f r31.2<0>:f {Compacted}
        mad (8|M0) r69.0<1>:f acc1.0<1;0>:f r101.0<1;0>:f r31.2<0>:f {Compacted}
        mad (8|M0) r70.0<1>:f acc2.0<1;0>:f r102.0<1;0>:f r31.2<0>:f {Compacted}
        mad (8|M0) r71.0<1>:f acc3.0<1;0>:f r103.0<1;0>:f r31.2<0>:f {Compacted}
        mul (8|M0) acc0.0<1>:f r72.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r73.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r74.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r75.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mad (8|M0) r72.0<1>:f acc0.0<1;0>:f r104.0<1;0>:f r31.2<0>:f {Compacted}
        mad (8|M0) r73.0<1>:f acc1.0<1;0>:f r105.0<1;0>:f r31.2<0>:f {Compacted}
        mad (8|M0) r74.0<1>:f acc2.0<1;0>:f r106.0<1;0>:f r31.2<0>:f {Compacted}
        mad (8|M0) r75.0<1>:f acc3.0<1;0>:f r107.0<1;0>:f r31.2<0>:f {Compacted}
        mul (8|M0) acc0.0<1>:f r76.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r77.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r78.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r79.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mad (8|M0) r76.0<1>:f acc0.0<1;0>:f r108.0<1;0>:f r31.2<0>:f {Compacted}
        mad (8|M0) r77.0<1>:f acc1.0<1;0>:f r109.0<1;0>:f r31.2<0>:f {Compacted}
        mad (8|M0) r78.0<1>:f acc2.0<1;0>:f r110.0<1;0>:f r31.2<0>:f {Compacted}
        mad (8|M0) r79.0<1>:f acc3.0<1;0>:f r111.0<1;0>:f r31.2<0>:f {Compacted}
        mul (8|M0) acc0.0<1>:f r80.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r81.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r82.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r83.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mad (8|M0) r80.0<1>:f acc0.0<1;0>:f r96.0<1;0>:f r31.3<0>:f {Compacted}
        mad (8|M0) r81.0<1>:f acc1.0<1;0>:f r97.0<1;0>:f r31.3<0>:f {Compacted}
        mad (8|M0) r82.0<1>:f acc2.0<1;0>:f r98.0<1;0>:f r31.3<0>:f {Compacted}
        mad (8|M0) r83.0<1>:f acc3.0<1;0>:f r99.0<1;0>:f r31.3<0>:f {Compacted}
        mul (8|M0) acc0.0<1>:f r84.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r85.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r86.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r87.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mad (8|M0) r84.0<1>:f acc0.0<1;0>:f r100.0<1;0>:f r31.3<0>:f {Compacted}
        mad (8|M0) r85.0<1>:f acc1.0<1;0>:f r101.0<1;0>:f r31.3<0>:f {Compacted}
        mad (8|M0) r86.0<1>:f acc2.0<1;0>:f r102.0<1;0>:f r31.3<0>:f {Compacted}
        mad (8|M0) r87.0<1>:f acc3.0<1;0>:f r103.0<1;0>:f r31.3<0>:f {Compacted}
        mul (8|M0) acc0.0<1>:f r88.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r89.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r90.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r91.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mad (8|M0) r88.0<1>:f acc0.0<1;0>:f r104.0<1;0>:f r31.3<0>:f {Compacted}
        mad (8|M0) r89.0<1>:f acc1.0<1;0>:f r105.0<1;0>:f r31.3<0>:f {Compacted}
        mad (8|M0) r90.0<1>:f acc2.0<1;0>:f r106.0<1;0>:f r31.3<0>:f {Compacted}
        mad (8|M0) r91.0<1>:f acc3.0<1;0>:f r107.0<1;0>:f r31.3<0>:f {Compacted}
        mul (8|M0) acc0.0<1>:f r92.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r93.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r94.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r95.0<1;1,0>:f r29.4<0;1,0>:f {Compacted}
        mad (8|M0) r92.0<1>:f acc0.0<1;0>:f r108.0<1;0>:f r31.3<0>:f {Compacted}
        mad (8|M0) r93.0<1>:f acc1.0<1;0>:f r109.0<1;0>:f r31.3<0>:f {Compacted}
        mad (8|M0) r94.0<1>:f acc2.0<1;0>:f r110.0<1;0>:f r31.3<0>:f {Compacted}
        mad (8|M0) r95.0<1>:f acc3.0<1;0>:f r111.0<1;0>:f r31.3<0>:f {Compacted}
// The state goes out while the second product runs; the registers of K hold the addresses, eight at a time.
// Unless pending says to store, the state stays as it is in memory and the token is logged instead.
(W)     cmp (1|M0) (eq)f0.1 null<1>:ud r13.2<0;1,0>:ud 0:w {A@1}
(W&f0.1) jmpi Llog
// The lanes' offsets are in r8 by now; the group bases come back as for the loads: r9 (low) and r10 (high) for
// groups 0..7, r11 and r16 for 8..15.
        shl (8|M0) r7.0<1>:ud r8.0<1;1,0>:ud 3:w {A@1}
        addc (8|M0) r9.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,Compacted,I@1}
        mov (8|M0) r10.0<1>:ud acc0.0<1;1,0>:ud {Compacted}
        add (8|M0) r10.0<1>:ud r10.0<1;1,0>:ud r6.5<0;1,0>:ud {Compacted,I@1}
        add (8|M0) r7.0<1>:ud r7.0<1;1,0>:ud 1024:w {A@1}
        addc (8|M0) r11.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,Compacted,I@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud {Compacted}
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {Compacted,I@1}
        add (8|M0) r96.0<2>:ud r8.0<1;1,0>:ud r9.0<0;1,0>:ud {Compacted,A@1}
        mov (8|M0) r96.1<2>:ud r10.0<0;1,0>:ud
        add (8|M0) r98.0<2>:ud r8.0<1;1,0>:ud r9.1<0;1,0>:ud {Compacted}
        mov (8|M0) r98.1<2>:ud r10.1<0;1,0>:ud
        add (8|M0) r100.0<2>:ud r8.0<1;1,0>:ud r9.2<0;1,0>:ud {Compacted}
        mov (8|M0) r100.1<2>:ud r10.2<0;1,0>:ud
        add (8|M0) r102.0<2>:ud r8.0<1;1,0>:ud r9.3<0;1,0>:ud {Compacted}
        mov (8|M0) r102.1<2>:ud r10.3<0;1,0>:ud
        add (8|M0) r104.0<2>:ud r8.0<1;1,0>:ud r9.4<0;1,0>:ud {Compacted}
        mov (8|M0) r104.1<2>:ud r10.4<0;1,0>:ud
        add (8|M0) r106.0<2>:ud r8.0<1;1,0>:ud r9.5<0;1,0>:ud {Compacted}
        mov (8|M0) r106.1<2>:ud r10.5<0;1,0>:ud
        add (8|M0) r108.0<2>:ud r8.0<1;1,0>:ud r9.6<0;1,0>:ud {Compacted}
        mov (8|M0) r108.1<2>:ud r10.6<0;1,0>:ud
        add (8|M0) r110.0<2>:ud r8.0<1;1,0>:ud r9.7<0;1,0>:ud {Compacted}
        mov (8|M0) r110.1<2>:ud r10.7<0;1,0>:ud
        sync.nop null {Compacted,A@1}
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
        add (8|M0) r96.0<2>:ud r8.0<1;1,0>:ud r11.0<0;1,0>:ud {Compacted,A@1}
        mov (8|M0) r96.1<2>:ud r16.0<0;1,0>:ud
        add (8|M0) r98.0<2>:ud r8.0<1;1,0>:ud r11.1<0;1,0>:ud {Compacted}
        mov (8|M0) r98.1<2>:ud r16.1<0;1,0>:ud
        add (8|M0) r100.0<2>:ud r8.0<1;1,0>:ud r11.2<0;1,0>:ud {Compacted}
        mov (8|M0) r100.1<2>:ud r16.2<0;1,0>:ud
        add (8|M0) r102.0<2>:ud r8.0<1;1,0>:ud r11.3<0;1,0>:ud {Compacted}
        mov (8|M0) r102.1<2>:ud r16.3<0;1,0>:ud
        add (8|M0) r104.0<2>:ud r8.0<1;1,0>:ud r11.4<0;1,0>:ud {Compacted}
        mov (8|M0) r104.1<2>:ud r16.4<0;1,0>:ud
        add (8|M0) r106.0<2>:ud r8.0<1;1,0>:ud r11.5<0;1,0>:ud {Compacted}
        mov (8|M0) r106.1<2>:ud r16.5<0;1,0>:ud
        add (8|M0) r108.0<2>:ud r8.0<1;1,0>:ud r11.6<0;1,0>:ud {Compacted}
        mov (8|M0) r108.1<2>:ud r16.6<0;1,0>:ud
        add (8|M0) r110.0<2>:ud r8.0<1;1,0>:ud r11.7<0;1,0>:ud {Compacted}
        mov (8|M0) r110.1<2>:ud r16.7<0;1,0>:ud
        sync.nop null {Compacted,A@1}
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
        sync.nop null {Compacted,A@1}
(W)     cmp (1|M0) (eq)f1.1 null<1>:ud r13.4<0;1,0>:ud 0:w
(W)     mov (2|M0) r19.0<1>:ud r13.6<1;1,0>:ud
(W)     add (1|M0) r21.0<1>:ud r13.6<0;1,0>:ud 0x100:uw
(W)     cmp (1|M0) (lt)f0.0 r24.0<1>:ud r21.0<0;1,0>:ud 0x100:ud {I@1}
(W)     and (1|M0) r24.0<1>:ud r24.0<0;1,0>:ud 1:w {I@1}
(W)     add (1|M0) r21.1<1>:ud r13.7<0;1,0>:ud r24.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r23.0<1>:ud r13.4<0;1,0>:ud 512:w
(W)     add (1|M0) r22.0<1>:ud r13.6<0;1,0>:ud r23.0<0;1,0>:ud {Compacted,I@1}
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
        sync.nop null {Compacted,A@1}
        sync.allwr ($7,$8,$9,$10)
        mul (8|M0) acc0.0<1>:f r39.0<1;1,0>:f r119.0<1;1,0>:f {Compacted}
        mul (8|M0) acc1.0<1>:f r55.0<1;1,0>:f r119.0<1;1,0>:f {Compacted}
        mul (8|M0) acc2.0<1>:f r71.0<1;1,0>:f r119.0<1;1,0>:f {Compacted}
        mul (8|M0) acc3.0<1>:f r87.0<1;1,0>:f r119.0<1;1,0>:f {Compacted}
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
(W)     add (8|M0) r1.0<1>:f r23.0<1;1,0>:f r22.0<1;1,0>:f {Compacted,I@3}
(W)     add (8|M0) r2.0<1>:f r25.0<1;1,0>:f r24.0<1;1,0>:f {Compacted,I@1}
(W)     mov (8|M0) r22.0<1>:ud r1.1<2;1,0>:ud {F@1}
(W)     mov (8|M0) r23.0<1>:ud r1.0<2;1,0>:ud
(W)     add (8|M0) r3.0<1>:f r23.0<1;1,0>:f r22.0<1;1,0>:f {Compacted,I@1}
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
