// gdn, 8 rows a thread: one SIMD8 subgroup shares the gates, K and Q over 8 adjacent rows. Grid (1, heads).
// r32..159 hold the state, r162..177 K, r178..193 Q: 16 registers a row, four a float4 word, one a component.
// A SIMD8 lane owns the float4 words lane + {0,8,16,24} of a row, as in every gdn kernel. 64-bit pointers.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r48.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop null {$0.dst}
(W)     addc (1|M0) r7.0<1>:ud r3.0<0;1,0>:ud 0x4:ud {AccWrEn,A@1}
(W)     mov (1|M0) r31.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r7.1<1>:ud r31.0<0;1,0>:ud r3.1<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r6 r7 null:0 0x0 0x02108580 {A@1,$2}
(W)     shl (1|M0) r5.0<1>:ud r0.1<0;1,0>:ud 4:w
(W)     mov (1|M0) r5.1<1>:ud r0.8<0;1,0>:ub
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.1<0;1,0>:ud {I@1}
(W)     mul (1|M0) r5.0<1>:d r5.0<0;1,0>:d 8:w {I@1}
(W)     shl (1|M0) r5.2<1>:ud r0.6<0;1,0>:ud 7:w
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r5.2<0;1,0>:ud {I@1}
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r6.0<0;1,0>:ud 0:w {$2.dst}
(W&f0.0) jmpi Ldone
// A token: x advances by (2 key_heads + heads) * 512 bytes, y and deltas by heads * 512, the gates by heads * 4.
(W)     shl (1|M0) r6.2<1>:ud r3.2<0;1,0>:ud 9:w
(W)     shl (1|M0) r6.3<1>:ud r3.2<0;1,0>:ud 2:w
(W)     shl (1|M0) r5.3<1>:ud r3.3<0;1,0>:ud 10:w
(W)     add (1|M0) r6.1<1>:ud r6.2<0;1,0>:ud r5.3<0;1,0>:ud {I@1}
(W)     shl (1|M0) r6.6<1>:ud r5.0<0;1,0>:ud 9:w
(W)     and (1|M0) (ne)f1.1 null<1>:ud r3.4<0;1,0>:ud 2:w
(W)     shl (1|M0) r24.0<1>:ud r5.0<0;1,0>:ud 2:w
(W)     add (1|M0) r25.0<1>:ud r24.0<0;1,0>:ud r5.3<0;1,0>:ud {I@1}
// key = head % key_heads: the quotient by a float reciprocal is at most one off, which the two compares repair.
(W)     mov (1|M0) r28.0<1>:f r0.6<0;1,0>:ud
(W)     mov (1|M0) r28.1<1>:f r3.3<0;1,0>:ud
(W)     math.inv (1|M0) r29.0<1>:f r28.1<0;1,0>:f {@1,$3}
(W)     mul (1|M0) r28.2<1>:f r28.0<0;1,0>:f r29.0<0;1,0>:f {$3.dst}
(W)     mov (1|M0) r28.3<1>:ud r28.2<0;1,0>:f {F@1}
(W)     mul (1|M0) r28.3<1>:d r28.3<0;1,0>:d r3.6<0;1,0>:uw {A@1}
(W)     add (1|M0) r28.3<1>:d r0.6<0;1,0>:d -r28.3<0;1,0>:d {I@1}
(W)     cmp (1|M0) (lt)f0.0 null<1>:d r28.3<0;1,0>:d 0:w {I@1}
(W&f0.0) add (1|M0) r28.3<1>:d r28.3<0;1,0>:d r3.3<0;1,0>:d {I@1}
(W)     cmp (1|M0) (ge)f0.0 null<1>:d r28.3<0;1,0>:d r3.3<0;1,0>:d {I@1}
(W&f0.0) add (1|M0) r28.3<1>:d r28.3<0;1,0>:d -r3.3<0;1,0>:d {I@1}
(W)     shl (1|M0) r28.3<1>:ud r28.3<0;1,0>:ud 9:w {I@1}
(W)     shl (1|M0) r28.4<1>:ud r3.3<0;1,0>:ud 9:w
        mov (8|M0) r27.0<1>:uw 0x76543210:v
        shl (8|M0) r3.0<1>:ud r27.0<1;1,0>:uw 4:w {I@1}
(W)     mov (1|M0) r26.3<1>:ud r28.3<0;1,0>:ud
(W)     add (1|M0) r26.4<1>:ud r28.3<0;1,0>:ud r28.4<0;1,0>:ud {I@1}
// Seven pointers advance together: r12 low halves, r14 high halves, r15 a token: alpha, beta, values, Q, K, y, deltas.
(W)     shl (1|M0) r26.0<1>:ud r0.6<0;1,0>:ud 2:w
(W)     mov (1|M0) r26.1<1>:ud r26.0<0;1,0>:ud {I@1}
(W)     mov (1|M0) r26.2<1>:ud r25.0<0;1,0>:ud
(W)     mov (1|M0) r26.5<1>:ud r24.0<0;1,0>:ud
(W)     mov (1|M0) r26.6<1>:ud r24.0<0;1,0>:ud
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
(W)     mov (1|M0) r12.6<1>:ud r2.6<0;1,0>:ud
(W)     mov (1|M0) r14.6<1>:ud r2.7<0;1,0>:ud
(W)     mov (1|M0) r15.6<1>:ud r6.2<0;1,0>:ud
(W)     mov (1|M0) r12.7<1>:ud 0:w
(W)     mov (1|M0) r14.7<1>:ud 0:w
(W)     mov (1|M0) r15.7<1>:ud 0:w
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
(W)     addc (1|M0) r6.4<1>:ud r2.0<0;1,0>:ud r6.6<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0) r31.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r6.5<1>:ud r31.0<0;1,0>:ud r2.1<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r5 r17 null:0 0x0 0x02108580 {A@1,$1}
        sync.allwr ($0,$1)
// The state. K and Q are free until the loop: the addresses go there. A load must not overwrite its own address.
        add (8|M0) r7.0<1>:ud r8.0<1;1,0>:ud 0:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r162.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r162.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r9.0<1;1,0>:ud 0:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r164.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r164.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r10.0<1;1,0>:ud 0:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r166.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r166.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r11.0<1;1,0>:ud 0:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r168.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r168.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r8.0<1;1,0>:ud 512:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r170.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r170.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r9.0<1;1,0>:ud 512:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r172.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r172.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r10.0<1;1,0>:ud 512:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r174.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r174.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r11.0<1;1,0>:ud 512:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r176.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r176.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r8.0<1;1,0>:ud 1024:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r178.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r178.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r9.0<1;1,0>:ud 1024:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r180.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r180.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r10.0<1;1,0>:ud 1024:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r182.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r182.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r11.0<1;1,0>:ud 1024:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r184.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r184.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r8.0<1;1,0>:ud 1536:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r186.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r186.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r9.0<1;1,0>:ud 1536:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r188.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r188.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r10.0<1;1,0>:ud 1536:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r190.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r190.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r11.0<1;1,0>:ud 1536:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r192.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r192.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r8.0<1;1,0>:ud 2048:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r194.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r194.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r9.0<1;1,0>:ud 2048:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r196.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r196.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r10.0<1;1,0>:ud 2048:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r198.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r198.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r11.0<1;1,0>:ud 2048:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r200.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r200.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r8.0<1;1,0>:ud 2560:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r202.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r202.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r9.0<1;1,0>:ud 2560:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r204.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r204.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r10.0<1;1,0>:ud 2560:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r206.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r206.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r11.0<1;1,0>:ud 2560:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r208.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r208.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r8.0<1;1,0>:ud 3072:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r210.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r210.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r9.0<1;1,0>:ud 3072:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r212.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r212.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r10.0<1;1,0>:ud 3072:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r214.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r214.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r11.0<1;1,0>:ud 3072:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r216.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r216.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r8.0<1;1,0>:ud 3584:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r218.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r218.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r9.0<1;1,0>:ud 3584:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r220.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r220.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r10.0<1;1,0>:ud 3584:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r222.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r222.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r11.0<1;1,0>:ud 3584:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r224.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r224.1<2>:ud r16.0<1;1,0>:ud {I@2}
        sync.nop null {A@1}
        send.ugm (8|M0) r32 r162 null:0 0x0 0x04403580 {$0}
        send.ugm (8|M0) r36 r164 null:0 0x0 0x04403580 {$1}
        send.ugm (8|M0) r40 r166 null:0 0x0 0x04403580 {$2}
        send.ugm (8|M0) r44 r168 null:0 0x0 0x04403580 {$3}
        send.ugm (8|M0) r48 r170 null:0 0x0 0x04403580 {$4}
        send.ugm (8|M0) r52 r172 null:0 0x0 0x04403580 {$5}
        send.ugm (8|M0) r56 r174 null:0 0x0 0x04403580 {$6}
        send.ugm (8|M0) r60 r176 null:0 0x0 0x04403580 {$7}
        send.ugm (8|M0) r64 r178 null:0 0x0 0x04403580 {$8}
        send.ugm (8|M0) r68 r180 null:0 0x0 0x04403580 {$9}
        send.ugm (8|M0) r72 r182 null:0 0x0 0x04403580 {$10}
        send.ugm (8|M0) r76 r184 null:0 0x0 0x04403580 {$11}
        send.ugm (8|M0) r80 r186 null:0 0x0 0x04403580 {$12}
        send.ugm (8|M0) r84 r188 null:0 0x0 0x04403580 {$13}
        send.ugm (8|M0) r88 r190 null:0 0x0 0x04403580 {$14}
        send.ugm (8|M0) r92 r192 null:0 0x0 0x04403580 {$15}
        sync.allwr ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)
        send.ugm (8|M0) r96 r194 null:0 0x0 0x04403580 {$0}
        send.ugm (8|M0) r100 r196 null:0 0x0 0x04403580 {$1}
        send.ugm (8|M0) r104 r198 null:0 0x0 0x04403580 {$2}
        send.ugm (8|M0) r108 r200 null:0 0x0 0x04403580 {$3}
        send.ugm (8|M0) r112 r202 null:0 0x0 0x04403580 {$4}
        send.ugm (8|M0) r116 r204 null:0 0x0 0x04403580 {$5}
        send.ugm (8|M0) r120 r206 null:0 0x0 0x04403580 {$6}
        send.ugm (8|M0) r124 r208 null:0 0x0 0x04403580 {$7}
        send.ugm (8|M0) r128 r210 null:0 0x0 0x04403580 {$8}
        send.ugm (8|M0) r132 r212 null:0 0x0 0x04403580 {$9}
        send.ugm (8|M0) r136 r214 null:0 0x0 0x04403580 {$10}
        send.ugm (8|M0) r140 r216 null:0 0x0 0x04403580 {$11}
        send.ugm (8|M0) r144 r218 null:0 0x0 0x04403580 {$12}
        send.ugm (8|M0) r148 r220 null:0 0x0 0x04403580 {$13}
        send.ugm (8|M0) r152 r222 null:0 0x0 0x04403580 {$14}
        send.ugm (8|M0) r156 r224 null:0 0x0 0x04403580 {$15}
        sync.allwr ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)
Ltoken:
// K is addressed from the registers of Q, Q from those of the lane sums.
        addc (8|M0) r17.0<1>:ud r8.0<1;1,0>:ud r12.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r14.4<0;1,0>:ud {I@1}
        mov (8|M0) r178.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r178.1<2>:ud r16.0<1;1,0>:ud {I@2}
        addc (8|M0) r17.0<1>:ud r9.0<1;1,0>:ud r12.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r14.4<0;1,0>:ud {I@1}
        mov (8|M0) r180.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r180.1<2>:ud r16.0<1;1,0>:ud {I@2}
        addc (8|M0) r17.0<1>:ud r10.0<1;1,0>:ud r12.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r14.4<0;1,0>:ud {I@1}
        mov (8|M0) r182.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r182.1<2>:ud r16.0<1;1,0>:ud {I@2}
        addc (8|M0) r17.0<1>:ud r11.0<1;1,0>:ud r12.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r14.4<0;1,0>:ud {I@1}
        mov (8|M0) r184.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r184.1<2>:ud r16.0<1;1,0>:ud {I@2}
        addc (8|M0) r17.0<1>:ud r8.0<1;1,0>:ud r12.3<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r14.3<0;1,0>:ud {I@1}
        mov (8|M0) r224.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r224.1<2>:ud r16.0<1;1,0>:ud {I@2}
        addc (8|M0) r17.0<1>:ud r9.0<1;1,0>:ud r12.3<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r14.3<0;1,0>:ud {I@1}
        mov (8|M0) r226.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r226.1<2>:ud r16.0<1;1,0>:ud {I@2}
        addc (8|M0) r17.0<1>:ud r10.0<1;1,0>:ud r12.3<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r14.3<0;1,0>:ud {I@1}
        mov (8|M0) r228.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r228.1<2>:ud r16.0<1;1,0>:ud {I@2}
        addc (8|M0) r17.0<1>:ud r11.0<1;1,0>:ud r12.3<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r14.3<0;1,0>:ud {I@1}
        mov (8|M0) r230.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r230.1<2>:ud r16.0<1;1,0>:ud {I@2}
(W)     mov (1|M0) r1.0<1>:ud r12.0<0;1,0>:ud
(W)     mov (1|M0) r1.1<1>:ud r14.0<0;1,0>:ud
(W)     mov (1|M0) r2.0<1>:ud r12.1<0;1,0>:ud
(W)     mov (1|M0) r2.1<1>:ud r14.1<0;1,0>:ud
(W)     mov (1|M0) r3.0<1>:ud r12.2<0;1,0>:ud
(W)     mov (1|M0) r3.1<1>:ud r14.2<0;1,0>:ud
(W)     send.ugm (1|M0) r26 r1 null:0 0x0 0x02108580 {A@1,$0}
(W)     send.ugm (1|M0) r27 r2 null:0 0x0 0x02108580 {$1}
(W)     send.ugm (1|M0) r28 r3 null:0 0x0 0x0210C580 {$2}
        send.ugm (8|M0) r162 r178 null:0 0x0 0x04403580 {$3}
        send.ugm (8|M0) r166 r180 null:0 0x0 0x04403580 {$4}
        send.ugm (8|M0) r170 r182 null:0 0x0 0x04403580 {$5}
        send.ugm (8|M0) r174 r184 null:0 0x0 0x04403580 {$6}
        sync.allrd ($3,$4,$5,$6)
        send.ugm (8|M0) r178 r224 null:0 0x0 0x04403580 {$7}
        send.ugm (8|M0) r182 r226 null:0 0x0 0x04403580 {$8}
        send.ugm (8|M0) r186 r228 null:0 0x0 0x04403580 {$9}
        send.ugm (8|M0) r190 r230 null:0 0x0 0x04403580 {$10}
        sync.allrd ($0,$1,$2,$7,$8,$9,$10)
(W)     mov (1|M0) r7.0<1>:ud r12.5<0;1,0>:ud
(W)     mov (1|M0) r7.1<1>:ud r14.5<0;1,0>:ud
(W)     mov (1|M0) r16.0<1>:ud r12.6<0;1,0>:ud
(W)     mov (1|M0) r16.1<1>:ud r14.6<0;1,0>:ud
(W)     addc (8|M0) r12.0<1>:ud r12.0<1;1,0>:ud r15.0<1;1,0>:ud {AccWrEn}
(W)     mov (8|M0) r17.0<1>:ud acc0.0<1;1,0>:ud
(W)     add (8|M0) r14.0<1>:ud r14.0<1;1,0>:ud r17.0<1;1,0>:ud {I@1}
// The gates run between the instructions of the first product, which does not need them.
(W)     add (1|M0) r30.0<1>:f r26.0<0;1,0>:f r4.0<0;1,0>:f {$0.dst}
(W)     mul (1|M0) r30.1<1>:f r27.0<0;1,0>:f -1.442695e+00:f {$1.dst}
(W)     cmp (1|M0) (gt)f0.0 null<1>:f r30.0<0;1,0>:f 20.0:f {F@2}
(W)     math.exp (1|M0) r30.2<1>:f r30.1<0;1,0>:f {@2,$11}
(W)     mul (1|M0) r30.3<1>:f r30.0<0;1,0>:f 1.442695e+00:f
(W)     math.exp (1|M0) r30.4<1>:f r30.3<0;1,0>:f {@1,$12}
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
(W)     add (1|M0) r30.5<1>:f r30.4<0;1,0>:f 1.0:f {$12.dst}
(W)     add (1|M0) r30.6<1>:f r30.2<0;1,0>:f 1.0:f {$11.dst}
(W)     add (1|M0) r30.7<1>:f r30.5<0;1,0>:f -1.0:f {F@2}
(W)     math.log (1|M0) r29.0<1>:f r30.5<0;1,0>:f {@3,$13}
(W)     math.inv (1|M0) r29.1<1>:f r30.6<0;1,0>:f {@2,$12}
(W)     cmp (1|M0) (eq)f1.0 null<1>:f r30.7<0;1,0>:f 0.0:f {F@1}
(W)     math.inv (1|M0) r29.2<1>:f r30.7<0;1,0>:f {@2,$14}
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
(W)     mul (1|M0) r29.3<1>:f r29.0<0;1,0>:f r30.4<0;1,0>:f {$13.dst}
        sync.nop null {$14.dst}
(W)     mul (1|M0) r29.3<1>:f r29.3<0;1,0>:f r29.2<0;1,0>:f {F@1}
(W&f1.0) mov (1|M0) r29.3<1>:f r30.4<0;1,0>:f {F@1}
(W)     mul (1|M0) r29.3<1>:f r29.3<0;1,0>:f 6.931472e-01:f {F@1}
(W&f0.0) mov (1|M0) r29.3<1>:f r30.0<0;1,0>:f {F@1}
(W)     mul (1|M0) r29.3<1>:f r29.3<0;1,0>:f 1.442695e+00:f {F@1}
(W)     mul (1|M0) r29.3<1>:f r29.3<0;1,0>:f r5.0<0;1,0>:f {F@1}
(W)     math.exp (1|M0) r29.4<1>:f r29.3<0;1,0>:f {@1,$13}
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
// Gather even and odd lanes as raw words, then add: three stages leave one sum a row, in the pair order of gdn.
(W)     mov (8|M0) r241.0<1>:ud r224.1<2;1,0>:ud {F@7}
(W)     mov (8|M0) r242.0<1>:ud r224.0<2;1,0>:ud
(W)     mov (8|M0) r243.0<1>:ud r226.1<2;1,0>:ud {F@5}
(W)     mov (8|M0) r244.0<1>:ud r226.0<2;1,0>:ud
(W)     mov (8|M0) r245.0<1>:ud r228.1<2;1,0>:ud {F@3}
(W)     mov (8|M0) r246.0<1>:ud r228.0<2;1,0>:ud
(W)     mov (8|M0) r247.0<1>:ud r230.1<2;1,0>:ud {F@1}
(W)     mov (8|M0) r248.0<1>:ud r230.0<2;1,0>:ud
(W)     add (8|M0) r232.0<1>:f r242.0<1;1,0>:f r241.0<1;1,0>:f {I@7}
(W)     add (8|M0) r233.0<1>:f r244.0<1;1,0>:f r243.0<1;1,0>:f {I@5}
(W)     add (8|M0) r234.0<1>:f r246.0<1;1,0>:f r245.0<1;1,0>:f {I@3}
(W)     add (8|M0) r235.0<1>:f r248.0<1;1,0>:f r247.0<1;1,0>:f {I@1}
(W)     mov (8|M0) r241.0<1>:ud r232.1<2;1,0>:ud {F@3}
(W)     mov (8|M0) r242.0<1>:ud r232.0<2;1,0>:ud
(W)     mov (8|M0) r243.0<1>:ud r234.1<2;1,0>:ud {F@1}
(W)     mov (8|M0) r244.0<1>:ud r234.0<2;1,0>:ud
(W)     add (8|M0) r236.0<1>:f r242.0<1;1,0>:f r241.0<1;1,0>:f {I@3}
(W)     add (8|M0) r237.0<1>:f r244.0<1;1,0>:f r243.0<1;1,0>:f {I@1}
(W)     mov (8|M0) r241.0<1>:ud r236.1<2;1,0>:ud {F@1}
(W)     mov (8|M0) r242.0<1>:ud r236.0<2;1,0>:ud
(W)     add (8|M0) r26.0<1>:f r242.0<1;1,0>:f r241.0<1;1,0>:f {I@1}
// delta = (value - decay * product) * gate. A deferred run keeps the deltas for gdn_accept.
        sync.allwr ($2,$12,$13)
(W)     mad (8|M0) r27.0<1>:f r28.0<1;0>:f r26.0<1;0>:f -r29.4<0>:f {F@1}
        sync.nop null {$15.src}
(W)     mul (8|M0) r31.0<1>:f r27.0<1;1,0>:f r29.1<0;1,0>:f {F@1}
(W&f1.1) send.ugm (1|M0) null r16 r31:1 0x0 0x0200C584 {A@1,$15}
// state = state * decay, rounded, then + K * delta fused.
        mul (8|M0) acc0.0<1>:f r32.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r33.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r34.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r35.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r36.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r37.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r38.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r39.0<1;1,0>:f r29.4<0;1,0>:f
        mad (8|M0) r32.0<1>:f acc0.0<1;0>:f r162.0<1;0>:f r31.0<0>:f {F@7}
        mad (8|M0) r33.0<1>:f acc1.0<1;0>:f r163.0<1;0>:f r31.0<0>:f
        mad (8|M0) r34.0<1>:f acc2.0<1;0>:f r164.0<1;0>:f r31.0<0>:f
        mad (8|M0) r35.0<1>:f acc3.0<1;0>:f r165.0<1;0>:f r31.0<0>:f
        mad (8|M0) r36.0<1>:f acc4.0<1;0>:f r166.0<1;0>:f r31.0<0>:f
        mad (8|M0) r37.0<1>:f acc5.0<1;0>:f r167.0<1;0>:f r31.0<0>:f
        mad (8|M0) r38.0<1>:f acc6.0<1;0>:f r168.0<1;0>:f r31.0<0>:f
        mad (8|M0) r39.0<1>:f acc7.0<1;0>:f r169.0<1;0>:f r31.0<0>:f
        mul (8|M0) acc0.0<1>:f r40.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r41.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r42.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r43.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r44.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r45.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r46.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r47.0<1;1,0>:f r29.4<0;1,0>:f
        mad (8|M0) r40.0<1>:f acc0.0<1;0>:f r170.0<1;0>:f r31.0<0>:f
        mad (8|M0) r41.0<1>:f acc1.0<1;0>:f r171.0<1;0>:f r31.0<0>:f
        mad (8|M0) r42.0<1>:f acc2.0<1;0>:f r172.0<1;0>:f r31.0<0>:f
        mad (8|M0) r43.0<1>:f acc3.0<1;0>:f r173.0<1;0>:f r31.0<0>:f
        mad (8|M0) r44.0<1>:f acc4.0<1;0>:f r174.0<1;0>:f r31.0<0>:f
        mad (8|M0) r45.0<1>:f acc5.0<1;0>:f r175.0<1;0>:f r31.0<0>:f
        mad (8|M0) r46.0<1>:f acc6.0<1;0>:f r176.0<1;0>:f r31.0<0>:f
        mad (8|M0) r47.0<1>:f acc7.0<1;0>:f r177.0<1;0>:f r31.0<0>:f
        mul (8|M0) acc0.0<1>:f r48.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r49.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r50.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r51.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r52.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r53.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r54.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r55.0<1;1,0>:f r29.4<0;1,0>:f
        mad (8|M0) r48.0<1>:f acc0.0<1;0>:f r162.0<1;0>:f r31.1<0>:f
        mad (8|M0) r49.0<1>:f acc1.0<1;0>:f r163.0<1;0>:f r31.1<0>:f
        mad (8|M0) r50.0<1>:f acc2.0<1;0>:f r164.0<1;0>:f r31.1<0>:f
        mad (8|M0) r51.0<1>:f acc3.0<1;0>:f r165.0<1;0>:f r31.1<0>:f
        mad (8|M0) r52.0<1>:f acc4.0<1;0>:f r166.0<1;0>:f r31.1<0>:f
        mad (8|M0) r53.0<1>:f acc5.0<1;0>:f r167.0<1;0>:f r31.1<0>:f
        mad (8|M0) r54.0<1>:f acc6.0<1;0>:f r168.0<1;0>:f r31.1<0>:f
        mad (8|M0) r55.0<1>:f acc7.0<1;0>:f r169.0<1;0>:f r31.1<0>:f
        mul (8|M0) acc0.0<1>:f r56.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r57.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r58.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r59.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r60.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r61.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r62.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r63.0<1;1,0>:f r29.4<0;1,0>:f
        mad (8|M0) r56.0<1>:f acc0.0<1;0>:f r170.0<1;0>:f r31.1<0>:f
        mad (8|M0) r57.0<1>:f acc1.0<1;0>:f r171.0<1;0>:f r31.1<0>:f
        mad (8|M0) r58.0<1>:f acc2.0<1;0>:f r172.0<1;0>:f r31.1<0>:f
        mad (8|M0) r59.0<1>:f acc3.0<1;0>:f r173.0<1;0>:f r31.1<0>:f
        mad (8|M0) r60.0<1>:f acc4.0<1;0>:f r174.0<1;0>:f r31.1<0>:f
        mad (8|M0) r61.0<1>:f acc5.0<1;0>:f r175.0<1;0>:f r31.1<0>:f
        mad (8|M0) r62.0<1>:f acc6.0<1;0>:f r176.0<1;0>:f r31.1<0>:f
        mad (8|M0) r63.0<1>:f acc7.0<1;0>:f r177.0<1;0>:f r31.1<0>:f
        mul (8|M0) acc0.0<1>:f r64.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r65.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r66.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r67.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r68.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r69.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r70.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r71.0<1;1,0>:f r29.4<0;1,0>:f
        mad (8|M0) r64.0<1>:f acc0.0<1;0>:f r162.0<1;0>:f r31.2<0>:f
        mad (8|M0) r65.0<1>:f acc1.0<1;0>:f r163.0<1;0>:f r31.2<0>:f
        mad (8|M0) r66.0<1>:f acc2.0<1;0>:f r164.0<1;0>:f r31.2<0>:f
        mad (8|M0) r67.0<1>:f acc3.0<1;0>:f r165.0<1;0>:f r31.2<0>:f
        mad (8|M0) r68.0<1>:f acc4.0<1;0>:f r166.0<1;0>:f r31.2<0>:f
        mad (8|M0) r69.0<1>:f acc5.0<1;0>:f r167.0<1;0>:f r31.2<0>:f
        mad (8|M0) r70.0<1>:f acc6.0<1;0>:f r168.0<1;0>:f r31.2<0>:f
        mad (8|M0) r71.0<1>:f acc7.0<1;0>:f r169.0<1;0>:f r31.2<0>:f
        mul (8|M0) acc0.0<1>:f r72.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r73.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r74.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r75.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r76.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r77.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r78.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r79.0<1;1,0>:f r29.4<0;1,0>:f
        mad (8|M0) r72.0<1>:f acc0.0<1;0>:f r170.0<1;0>:f r31.2<0>:f
        mad (8|M0) r73.0<1>:f acc1.0<1;0>:f r171.0<1;0>:f r31.2<0>:f
        mad (8|M0) r74.0<1>:f acc2.0<1;0>:f r172.0<1;0>:f r31.2<0>:f
        mad (8|M0) r75.0<1>:f acc3.0<1;0>:f r173.0<1;0>:f r31.2<0>:f
        mad (8|M0) r76.0<1>:f acc4.0<1;0>:f r174.0<1;0>:f r31.2<0>:f
        mad (8|M0) r77.0<1>:f acc5.0<1;0>:f r175.0<1;0>:f r31.2<0>:f
        mad (8|M0) r78.0<1>:f acc6.0<1;0>:f r176.0<1;0>:f r31.2<0>:f
        mad (8|M0) r79.0<1>:f acc7.0<1;0>:f r177.0<1;0>:f r31.2<0>:f
        mul (8|M0) acc0.0<1>:f r80.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r81.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r82.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r83.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r84.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r85.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r86.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r87.0<1;1,0>:f r29.4<0;1,0>:f
        mad (8|M0) r80.0<1>:f acc0.0<1;0>:f r162.0<1;0>:f r31.3<0>:f
        mad (8|M0) r81.0<1>:f acc1.0<1;0>:f r163.0<1;0>:f r31.3<0>:f
        mad (8|M0) r82.0<1>:f acc2.0<1;0>:f r164.0<1;0>:f r31.3<0>:f
        mad (8|M0) r83.0<1>:f acc3.0<1;0>:f r165.0<1;0>:f r31.3<0>:f
        mad (8|M0) r84.0<1>:f acc4.0<1;0>:f r166.0<1;0>:f r31.3<0>:f
        mad (8|M0) r85.0<1>:f acc5.0<1;0>:f r167.0<1;0>:f r31.3<0>:f
        mad (8|M0) r86.0<1>:f acc6.0<1;0>:f r168.0<1;0>:f r31.3<0>:f
        mad (8|M0) r87.0<1>:f acc7.0<1;0>:f r169.0<1;0>:f r31.3<0>:f
        mul (8|M0) acc0.0<1>:f r88.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r89.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r90.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r91.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r92.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r93.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r94.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r95.0<1;1,0>:f r29.4<0;1,0>:f
        mad (8|M0) r88.0<1>:f acc0.0<1;0>:f r170.0<1;0>:f r31.3<0>:f
        mad (8|M0) r89.0<1>:f acc1.0<1;0>:f r171.0<1;0>:f r31.3<0>:f
        mad (8|M0) r90.0<1>:f acc2.0<1;0>:f r172.0<1;0>:f r31.3<0>:f
        mad (8|M0) r91.0<1>:f acc3.0<1;0>:f r173.0<1;0>:f r31.3<0>:f
        mad (8|M0) r92.0<1>:f acc4.0<1;0>:f r174.0<1;0>:f r31.3<0>:f
        mad (8|M0) r93.0<1>:f acc5.0<1;0>:f r175.0<1;0>:f r31.3<0>:f
        mad (8|M0) r94.0<1>:f acc6.0<1;0>:f r176.0<1;0>:f r31.3<0>:f
        mad (8|M0) r95.0<1>:f acc7.0<1;0>:f r177.0<1;0>:f r31.3<0>:f
        mul (8|M0) acc0.0<1>:f r96.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r97.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r98.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r99.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r100.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r101.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r102.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r103.0<1;1,0>:f r29.4<0;1,0>:f
        mad (8|M0) r96.0<1>:f acc0.0<1;0>:f r162.0<1;0>:f r31.4<0>:f
        mad (8|M0) r97.0<1>:f acc1.0<1;0>:f r163.0<1;0>:f r31.4<0>:f
        mad (8|M0) r98.0<1>:f acc2.0<1;0>:f r164.0<1;0>:f r31.4<0>:f
        mad (8|M0) r99.0<1>:f acc3.0<1;0>:f r165.0<1;0>:f r31.4<0>:f
        mad (8|M0) r100.0<1>:f acc4.0<1;0>:f r166.0<1;0>:f r31.4<0>:f
        mad (8|M0) r101.0<1>:f acc5.0<1;0>:f r167.0<1;0>:f r31.4<0>:f
        mad (8|M0) r102.0<1>:f acc6.0<1;0>:f r168.0<1;0>:f r31.4<0>:f
        mad (8|M0) r103.0<1>:f acc7.0<1;0>:f r169.0<1;0>:f r31.4<0>:f
        mul (8|M0) acc0.0<1>:f r104.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r105.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r106.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r107.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r108.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r109.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r110.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r111.0<1;1,0>:f r29.4<0;1,0>:f
        mad (8|M0) r104.0<1>:f acc0.0<1;0>:f r170.0<1;0>:f r31.4<0>:f
        mad (8|M0) r105.0<1>:f acc1.0<1;0>:f r171.0<1;0>:f r31.4<0>:f
        mad (8|M0) r106.0<1>:f acc2.0<1;0>:f r172.0<1;0>:f r31.4<0>:f
        mad (8|M0) r107.0<1>:f acc3.0<1;0>:f r173.0<1;0>:f r31.4<0>:f
        mad (8|M0) r108.0<1>:f acc4.0<1;0>:f r174.0<1;0>:f r31.4<0>:f
        mad (8|M0) r109.0<1>:f acc5.0<1;0>:f r175.0<1;0>:f r31.4<0>:f
        mad (8|M0) r110.0<1>:f acc6.0<1;0>:f r176.0<1;0>:f r31.4<0>:f
        mad (8|M0) r111.0<1>:f acc7.0<1;0>:f r177.0<1;0>:f r31.4<0>:f
        mul (8|M0) acc0.0<1>:f r112.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r113.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r114.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r115.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r116.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r117.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r118.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r119.0<1;1,0>:f r29.4<0;1,0>:f
        mad (8|M0) r112.0<1>:f acc0.0<1;0>:f r162.0<1;0>:f r31.5<0>:f
        mad (8|M0) r113.0<1>:f acc1.0<1;0>:f r163.0<1;0>:f r31.5<0>:f
        mad (8|M0) r114.0<1>:f acc2.0<1;0>:f r164.0<1;0>:f r31.5<0>:f
        mad (8|M0) r115.0<1>:f acc3.0<1;0>:f r165.0<1;0>:f r31.5<0>:f
        mad (8|M0) r116.0<1>:f acc4.0<1;0>:f r166.0<1;0>:f r31.5<0>:f
        mad (8|M0) r117.0<1>:f acc5.0<1;0>:f r167.0<1;0>:f r31.5<0>:f
        mad (8|M0) r118.0<1>:f acc6.0<1;0>:f r168.0<1;0>:f r31.5<0>:f
        mad (8|M0) r119.0<1>:f acc7.0<1;0>:f r169.0<1;0>:f r31.5<0>:f
        mul (8|M0) acc0.0<1>:f r120.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r121.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r122.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r123.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r124.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r125.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r126.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r127.0<1;1,0>:f r29.4<0;1,0>:f
        mad (8|M0) r120.0<1>:f acc0.0<1;0>:f r170.0<1;0>:f r31.5<0>:f
        mad (8|M0) r121.0<1>:f acc1.0<1;0>:f r171.0<1;0>:f r31.5<0>:f
        mad (8|M0) r122.0<1>:f acc2.0<1;0>:f r172.0<1;0>:f r31.5<0>:f
        mad (8|M0) r123.0<1>:f acc3.0<1;0>:f r173.0<1;0>:f r31.5<0>:f
        mad (8|M0) r124.0<1>:f acc4.0<1;0>:f r174.0<1;0>:f r31.5<0>:f
        mad (8|M0) r125.0<1>:f acc5.0<1;0>:f r175.0<1;0>:f r31.5<0>:f
        mad (8|M0) r126.0<1>:f acc6.0<1;0>:f r176.0<1;0>:f r31.5<0>:f
        mad (8|M0) r127.0<1>:f acc7.0<1;0>:f r177.0<1;0>:f r31.5<0>:f
        mul (8|M0) acc0.0<1>:f r128.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r129.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r130.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r131.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r132.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r133.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r134.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r135.0<1;1,0>:f r29.4<0;1,0>:f
        mad (8|M0) r128.0<1>:f acc0.0<1;0>:f r162.0<1;0>:f r31.6<0>:f
        mad (8|M0) r129.0<1>:f acc1.0<1;0>:f r163.0<1;0>:f r31.6<0>:f
        mad (8|M0) r130.0<1>:f acc2.0<1;0>:f r164.0<1;0>:f r31.6<0>:f
        mad (8|M0) r131.0<1>:f acc3.0<1;0>:f r165.0<1;0>:f r31.6<0>:f
        mad (8|M0) r132.0<1>:f acc4.0<1;0>:f r166.0<1;0>:f r31.6<0>:f
        mad (8|M0) r133.0<1>:f acc5.0<1;0>:f r167.0<1;0>:f r31.6<0>:f
        mad (8|M0) r134.0<1>:f acc6.0<1;0>:f r168.0<1;0>:f r31.6<0>:f
        mad (8|M0) r135.0<1>:f acc7.0<1;0>:f r169.0<1;0>:f r31.6<0>:f
        mul (8|M0) acc0.0<1>:f r136.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r137.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r138.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r139.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r140.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r141.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r142.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r143.0<1;1,0>:f r29.4<0;1,0>:f
        mad (8|M0) r136.0<1>:f acc0.0<1;0>:f r170.0<1;0>:f r31.6<0>:f
        mad (8|M0) r137.0<1>:f acc1.0<1;0>:f r171.0<1;0>:f r31.6<0>:f
        mad (8|M0) r138.0<1>:f acc2.0<1;0>:f r172.0<1;0>:f r31.6<0>:f
        mad (8|M0) r139.0<1>:f acc3.0<1;0>:f r173.0<1;0>:f r31.6<0>:f
        mad (8|M0) r140.0<1>:f acc4.0<1;0>:f r174.0<1;0>:f r31.6<0>:f
        mad (8|M0) r141.0<1>:f acc5.0<1;0>:f r175.0<1;0>:f r31.6<0>:f
        mad (8|M0) r142.0<1>:f acc6.0<1;0>:f r176.0<1;0>:f r31.6<0>:f
        mad (8|M0) r143.0<1>:f acc7.0<1;0>:f r177.0<1;0>:f r31.6<0>:f
        mul (8|M0) acc0.0<1>:f r144.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r145.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r146.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r147.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r148.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r149.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r150.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r151.0<1;1,0>:f r29.4<0;1,0>:f
        mad (8|M0) r144.0<1>:f acc0.0<1;0>:f r162.0<1;0>:f r31.7<0>:f
        mad (8|M0) r145.0<1>:f acc1.0<1;0>:f r163.0<1;0>:f r31.7<0>:f
        mad (8|M0) r146.0<1>:f acc2.0<1;0>:f r164.0<1;0>:f r31.7<0>:f
        mad (8|M0) r147.0<1>:f acc3.0<1;0>:f r165.0<1;0>:f r31.7<0>:f
        mad (8|M0) r148.0<1>:f acc4.0<1;0>:f r166.0<1;0>:f r31.7<0>:f
        mad (8|M0) r149.0<1>:f acc5.0<1;0>:f r167.0<1;0>:f r31.7<0>:f
        mad (8|M0) r150.0<1>:f acc6.0<1;0>:f r168.0<1;0>:f r31.7<0>:f
        mad (8|M0) r151.0<1>:f acc7.0<1;0>:f r169.0<1;0>:f r31.7<0>:f
        mul (8|M0) acc0.0<1>:f r152.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r153.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r154.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r155.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r156.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r157.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r158.0<1;1,0>:f r29.4<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r159.0<1;1,0>:f r29.4<0;1,0>:f
        mad (8|M0) r152.0<1>:f acc0.0<1;0>:f r170.0<1;0>:f r31.7<0>:f
        mad (8|M0) r153.0<1>:f acc1.0<1;0>:f r171.0<1;0>:f r31.7<0>:f
        mad (8|M0) r154.0<1>:f acc2.0<1;0>:f r172.0<1;0>:f r31.7<0>:f
        mad (8|M0) r155.0<1>:f acc3.0<1;0>:f r173.0<1;0>:f r31.7<0>:f
        mad (8|M0) r156.0<1>:f acc4.0<1;0>:f r174.0<1;0>:f r31.7<0>:f
        mad (8|M0) r157.0<1>:f acc5.0<1;0>:f r175.0<1;0>:f r31.7<0>:f
        mad (8|M0) r158.0<1>:f acc6.0<1;0>:f r176.0<1;0>:f r31.7<0>:f
        mad (8|M0) r159.0<1>:f acc7.0<1;0>:f r177.0<1;0>:f r31.7<0>:f
        sync.allwr ($7,$8,$9,$10)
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
(W)     mov (8|M0) r241.0<1>:ud r224.1<2;1,0>:ud {F@7}
(W)     mov (8|M0) r242.0<1>:ud r224.0<2;1,0>:ud
(W)     mov (8|M0) r243.0<1>:ud r226.1<2;1,0>:ud {F@5}
(W)     mov (8|M0) r244.0<1>:ud r226.0<2;1,0>:ud
(W)     mov (8|M0) r245.0<1>:ud r228.1<2;1,0>:ud {F@3}
(W)     mov (8|M0) r246.0<1>:ud r228.0<2;1,0>:ud
(W)     mov (8|M0) r247.0<1>:ud r230.1<2;1,0>:ud {F@1}
(W)     mov (8|M0) r248.0<1>:ud r230.0<2;1,0>:ud
(W)     add (8|M0) r232.0<1>:f r242.0<1;1,0>:f r241.0<1;1,0>:f {I@7}
(W)     add (8|M0) r233.0<1>:f r244.0<1;1,0>:f r243.0<1;1,0>:f {I@5}
(W)     add (8|M0) r234.0<1>:f r246.0<1;1,0>:f r245.0<1;1,0>:f {I@3}
(W)     add (8|M0) r235.0<1>:f r248.0<1;1,0>:f r247.0<1;1,0>:f {I@1}
(W)     mov (8|M0) r241.0<1>:ud r232.1<2;1,0>:ud {F@3}
(W)     mov (8|M0) r242.0<1>:ud r232.0<2;1,0>:ud
(W)     mov (8|M0) r243.0<1>:ud r234.1<2;1,0>:ud {F@1}
(W)     mov (8|M0) r244.0<1>:ud r234.0<2;1,0>:ud
(W)     add (8|M0) r236.0<1>:f r242.0<1;1,0>:f r241.0<1;1,0>:f {I@3}
(W)     add (8|M0) r237.0<1>:f r244.0<1;1,0>:f r243.0<1;1,0>:f {I@1}
(W)     mov (8|M0) r241.0<1>:ud r236.1<2;1,0>:ud {F@1}
(W)     mov (8|M0) r242.0<1>:ud r236.0<2;1,0>:ud
(W)     add (8|M0) r26.0<1>:f r242.0<1;1,0>:f r241.0<1;1,0>:f {I@1}
(W)     add (1|M0) r6.0<1>:d r6.0<0;1,0>:d -1:w
(W)     mul (8|M0) r241.0<1>:f r26.0<1;1,0>:f 0x3DB504F3:f {F@1}
(W)     cmp (1|M0) (ne)f0.0 null<1>:ud r6.0<0;1,0>:ud 0:w {I@1}
(W)     send.ugm (1|M0) null r7 r241:1 0x0 0x0200C584 {A@1,$14}
        sync.allrd ($14,$15)
(W&f0.0) jmpi Ltoken
// A deferred run leaves the state as it was.
        sync.allwr ($14,$15)
(W&f1.1) jmpi Ldone
        add (8|M0) r7.0<1>:ud r8.0<1;1,0>:ud 0:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r162.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r162.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r9.0<1;1,0>:ud 0:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r164.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r164.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r10.0<1;1,0>:ud 0:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r166.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r166.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r11.0<1;1,0>:ud 0:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r168.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r168.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r8.0<1;1,0>:ud 512:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r170.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r170.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r9.0<1;1,0>:ud 512:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r172.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r172.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r10.0<1;1,0>:ud 512:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r174.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r174.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r11.0<1;1,0>:ud 512:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r176.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r176.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r8.0<1;1,0>:ud 1024:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r178.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r178.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r9.0<1;1,0>:ud 1024:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r180.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r180.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r10.0<1;1,0>:ud 1024:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r182.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r182.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r11.0<1;1,0>:ud 1024:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r184.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r184.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r8.0<1;1,0>:ud 1536:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r186.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r186.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r9.0<1;1,0>:ud 1536:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r188.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r188.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r10.0<1;1,0>:ud 1536:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r190.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r190.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r11.0<1;1,0>:ud 1536:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r192.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r192.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r8.0<1;1,0>:ud 2048:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r194.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r194.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r9.0<1;1,0>:ud 2048:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r196.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r196.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r10.0<1;1,0>:ud 2048:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r198.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r198.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r11.0<1;1,0>:ud 2048:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r200.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r200.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r8.0<1;1,0>:ud 2560:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r202.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r202.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r9.0<1;1,0>:ud 2560:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r204.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r204.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r10.0<1;1,0>:ud 2560:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r206.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r206.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r11.0<1;1,0>:ud 2560:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r208.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r208.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r8.0<1;1,0>:ud 3072:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r210.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r210.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r9.0<1;1,0>:ud 3072:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r212.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r212.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r10.0<1;1,0>:ud 3072:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r214.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r214.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r11.0<1;1,0>:ud 3072:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r216.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r216.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r8.0<1;1,0>:ud 3584:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r218.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r218.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r9.0<1;1,0>:ud 3584:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r220.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r220.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r10.0<1;1,0>:ud 3584:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r222.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r222.1<2>:ud r16.0<1;1,0>:ud {I@2}
        add (8|M0) r7.0<1>:ud r11.0<1;1,0>:ud 3584:w
        addc (8|M0) r17.0<1>:ud r7.0<1;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,A@1}
        mov (8|M0) r16.0<1>:ud acc0.0<1;1,0>:ud
        add (8|M0) r16.0<1>:ud r16.0<1;1,0>:ud r6.5<0;1,0>:ud {I@1}
        mov (8|M0) r224.0<2>:ud r17.0<1;1,0>:ud {I@3}
        mov (8|M0) r224.1<2>:ud r16.0<1;1,0>:ud {I@2}
        sync.nop null {A@1}
        send.ugm (8|M0) null r162 r32:4 0x0 0x04003584 {$0}
        send.ugm (8|M0) null r164 r36:4 0x0 0x04003584 {$1}
        send.ugm (8|M0) null r166 r40:4 0x0 0x04003584 {$2}
        send.ugm (8|M0) null r168 r44:4 0x0 0x04003584 {$3}
        send.ugm (8|M0) null r170 r48:4 0x0 0x04003584 {$4}
        send.ugm (8|M0) null r172 r52:4 0x0 0x04003584 {$5}
        send.ugm (8|M0) null r174 r56:4 0x0 0x04003584 {$6}
        send.ugm (8|M0) null r176 r60:4 0x0 0x04003584 {$7}
        send.ugm (8|M0) null r178 r64:4 0x0 0x04003584 {$8}
        send.ugm (8|M0) null r180 r68:4 0x0 0x04003584 {$9}
        send.ugm (8|M0) null r182 r72:4 0x0 0x04003584 {$10}
        send.ugm (8|M0) null r184 r76:4 0x0 0x04003584 {$11}
        send.ugm (8|M0) null r186 r80:4 0x0 0x04003584 {$12}
        send.ugm (8|M0) null r188 r84:4 0x0 0x04003584 {$13}
        send.ugm (8|M0) null r190 r88:4 0x0 0x04003584 {$14}
        send.ugm (8|M0) null r192 r92:4 0x0 0x04003584 {$15}
        sync.allrd ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)
        send.ugm (8|M0) null r194 r96:4 0x0 0x04003584 {$0}
        send.ugm (8|M0) null r196 r100:4 0x0 0x04003584 {$1}
        send.ugm (8|M0) null r198 r104:4 0x0 0x04003584 {$2}
        send.ugm (8|M0) null r200 r108:4 0x0 0x04003584 {$3}
        send.ugm (8|M0) null r202 r112:4 0x0 0x04003584 {$4}
        send.ugm (8|M0) null r204 r116:4 0x0 0x04003584 {$5}
        send.ugm (8|M0) null r206 r120:4 0x0 0x04003584 {$6}
        send.ugm (8|M0) null r208 r124:4 0x0 0x04003584 {$7}
        send.ugm (8|M0) null r210 r128:4 0x0 0x04003584 {$8}
        send.ugm (8|M0) null r212 r132:4 0x0 0x04003584 {$9}
        send.ugm (8|M0) null r214 r136:4 0x0 0x04003584 {$10}
        send.ugm (8|M0) null r216 r140:4 0x0 0x04003584 {$11}
        send.ugm (8|M0) null r218 r144:4 0x0 0x04003584 {$12}
        send.ugm (8|M0) null r220 r148:4 0x0 0x04003584 {$13}
        send.ugm (8|M0) null r222 r152:4 0x0 0x04003584 {$14}
        send.ugm (8|M0) null r224 r156:4 0x0 0x04003584 {$15}
        sync.allrd ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)
Ldone:
(W)     mov (8|M0) r240.0<1>:ud r0.0<1;1,0>:ud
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
