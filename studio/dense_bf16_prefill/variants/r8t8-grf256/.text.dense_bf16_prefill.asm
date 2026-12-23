// 8 rows by 8 tokens a thread, 256 registers.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     or (1|M0) cr0.0<1>:ud cr0.0<0;1,0>:ud 0x4C0:uw {A@1}
(W)     sync.nop null {A@1}
(W)     sync.nop null {$0.dst}
(W)     sel (1|M0) (lt)f0.0 r3.0<1>:ud r1.6<0;1,0>:ud r2.0<0;1,0>:ud
(W)     sel (1|M0) (lt)f0.0 r3.0<1>:ud r3.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     cmp (8|M0) (eq)f0.0 null<1>:ud r3.0<0;1,0>:ud 0x0:ud {I@1}
(W&f0.0) jmpi LEnd {I@1}
(W)     and (1|M0) r3.1<1>:ud r0.2<0;1,0>:ud 0xFF:ud {I@3}  // thread in the group
(W)     and (1|M0) r4.0<1>:ud r3.1<0;1,0>:ud 0x1:ud {I@1}
(W)     shr (1|M0) r4.1<1>:ud r3.1<0;1,0>:ud 1:w {I@1}
(W)     shl (1|M0) r4.0<1>:ud r4.0<0;1,0>:ud 3:w {I@1}
(W)     shl (1|M0) r4.1<1>:ud r4.1<0;1,0>:ud 3:w {I@1}
(W)     shl (1|M0) r3.2<1>:ud r0.6<0;1,0>:ud 4:w {I@5}
(W)     shl (1|M0) r3.3<1>:ud r0.1<0;1,0>:ud 4:w {I@1}
(W)     add (1|M0) r4.0<1>:ud r4.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}  // first row
(W)     add (1|M0) r4.1<1>:ud r4.1<0;1,0>:ud r3.3<0;1,0>:ud {I@1}  // first token
(W)     mov (8|M0) r61.0<1>:uw 0x76543210:uv
(W)     mov (8|M0) r62.0<1>:ud r61.0<1;1,0>:uw {I@1}
(W)     add (8|M0) r63.0<1>:ud r62.0<1;1,0>:ud r4.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r64.0<1>:ud r2.0<0;1,0>:ud -1:w
(W)     sel (8|M0) (lt)f0.0 r63.0<1>:ud r63.0<1;1,0>:ud r64.0<0;1,0>:ud {I@1}
(W)     mul (8|M0) r63.0<1>:ud r63.0<1;1,0>:ud r1.14<0;1,0>:uw {I@1}
(W)     shl (8|M0) r65.0<1>:ud r63.0<1;1,0>:ud 1:w {I@1}
(W)     shr (8|M0) r66.0<1>:ud r63.0<1;1,0>:ud 31:w {I@2}
(W)     addc (8|M0) r67.0<1>:ud r65.0<1;1,0>:ud r1.2<0;1,0>:ud {AccWrEn,I@2}
(W)     mov (8|M0) r68.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r68.0<1>:ud r68.0<1;1,0>:ud r66.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r68.0<1>:ud r68.0<1;1,0>:ud r1.3<0;1,0>:ud {I@1}
(W)     mov (1|M0) r5.0<1>:ud r67.0<0;1,0>:ud {I@4}
(W)     mov (1|M0) r5.1<1>:ud r68.0<0;1,0>:ud {I@1}
(W)     mov (1|M0) r6.0<1>:ud r67.1<0;1,0>:ud {I@6}
(W)     mov (1|M0) r6.1<1>:ud r68.1<0;1,0>:ud {I@1}
(W)     mov (1|M0) r7.0<1>:ud r67.2<0;1,0>:ud {I@7}
(W)     mov (1|M0) r7.1<1>:ud r68.2<0;1,0>:ud {I@1}
(W)     mov (1|M0) r8.0<1>:ud r67.3<0;1,0>:ud {I@7}
(W)     mov (1|M0) r8.1<1>:ud r68.3<0;1,0>:ud {I@1}
(W)     mov (1|M0) r9.0<1>:ud r67.4<0;1,0>:ud {I@7}
(W)     mov (1|M0) r9.1<1>:ud r68.4<0;1,0>:ud {I@1}
(W)     mov (1|M0) r10.0<1>:ud r67.5<0;1,0>:ud {I@7}
(W)     mov (1|M0) r10.1<1>:ud r68.5<0;1,0>:ud {I@1}
(W)     mov (1|M0) r11.0<1>:ud r67.6<0;1,0>:ud {I@7}
(W)     mov (1|M0) r11.1<1>:ud r68.6<0;1,0>:ud {I@1}
(W)     mov (1|M0) r12.0<1>:ud r67.7<0;1,0>:ud {I@7}
(W)     mov (1|M0) r12.1<1>:ud r68.7<0;1,0>:ud {I@1}
(W)     add (8|M0) r63.0<1>:ud r62.0<1;1,0>:ud r4.1<0;1,0>:ud {I@7}
(W)     add (1|M0) r64.0<1>:ud r1.6<0;1,0>:ud -1:w {I@7}
(W)     sel (8|M0) (lt)f0.0 r63.0<1>:ud r63.0<1;1,0>:ud r64.0<0;1,0>:ud {I@1}
(W)     mul (8|M0) r63.0<1>:ud r63.0<1;1,0>:ud r1.14<0;1,0>:uw {I@1}
(W)     shl (8|M0) r65.0<1>:ud r63.0<1;1,0>:ud 2:w {I@1}
(W)     shr (8|M0) r66.0<1>:ud r63.0<1;1,0>:ud 30:w {I@2}
(W)     addc (8|M0) r67.0<1>:ud r65.0<1;1,0>:ud r1.0<0;1,0>:ud {AccWrEn,I@2}
(W)     mov (8|M0) r68.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r68.0<1>:ud r68.0<1;1,0>:ud r66.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r68.0<1>:ud r68.0<1;1,0>:ud r1.1<0;1,0>:ud {I@1}
(W)     mov (1|M0) r13.0<1>:ud r67.0<0;1,0>:ud {I@4}
(W)     mov (1|M0) r13.1<1>:ud r68.0<0;1,0>:ud {I@1}
(W)     mov (1|M0) r14.0<1>:ud r67.1<0;1,0>:ud {I@6}
(W)     mov (1|M0) r14.1<1>:ud r68.1<0;1,0>:ud {I@1}
(W)     mov (1|M0) r15.0<1>:ud r67.2<0;1,0>:ud {I@7}
(W)     mov (1|M0) r15.1<1>:ud r68.2<0;1,0>:ud {I@1}
(W)     mov (1|M0) r16.0<1>:ud r67.3<0;1,0>:ud {I@7}
(W)     mov (1|M0) r16.1<1>:ud r68.3<0;1,0>:ud {I@1}
(W)     mov (1|M0) r17.0<1>:ud r67.4<0;1,0>:ud {I@7}
(W)     mov (1|M0) r17.1<1>:ud r68.4<0;1,0>:ud {I@1}
(W)     mov (1|M0) r18.0<1>:ud r67.5<0;1,0>:ud {I@7}
(W)     mov (1|M0) r18.1<1>:ud r68.5<0;1,0>:ud {I@1}
(W)     mov (1|M0) r19.0<1>:ud r67.6<0;1,0>:ud {I@7}
(W)     mov (1|M0) r19.1<1>:ud r68.6<0;1,0>:ud {I@1}
(W)     mov (1|M0) r20.0<1>:ud r67.7<0;1,0>:ud {I@7}
(W)     mov (1|M0) r20.1<1>:ud r68.7<0;1,0>:ud {I@1}
(W)     mov (16|M0) r61.0<1>:f 0x0:f {I@7}
(W)     mov (16|M0) r63.0<1>:f 0x0:f {I@7}
(W)     mov (16|M0) r65.0<1>:f 0x0:f {I@7}
(W)     mov (16|M0) r67.0<1>:f 0x0:f {I@1}
(W)     mov (16|M0) r69.0<1>:f 0x0:f
(W)     mov (16|M0) r71.0<1>:f 0x0:f
(W)     mov (16|M0) r73.0<1>:f 0x0:f
(W)     mov (16|M0) r75.0<1>:f 0x0:f
(W)     mov (16|M0) r77.0<1>:f 0x0:f
(W)     mov (16|M0) r79.0<1>:f 0x0:f
(W)     mov (16|M0) r81.0<1>:f 0x0:f
(W)     mov (16|M0) r83.0<1>:f 0x0:f
(W)     mov (16|M0) r85.0<1>:f 0x0:f
(W)     mov (16|M0) r87.0<1>:f 0x0:f
(W)     mov (16|M0) r89.0<1>:f 0x0:f
(W)     mov (16|M0) r91.0<1>:f 0x0:f
(W)     mov (16|M0) r93.0<1>:f 0x0:f
(W)     mov (16|M0) r95.0<1>:f 0x0:f
(W)     mov (16|M0) r97.0<1>:f 0x0:f
(W)     mov (16|M0) r99.0<1>:f 0x0:f
(W)     mov (16|M0) r101.0<1>:f 0x0:f
(W)     mov (16|M0) r103.0<1>:f 0x0:f
(W)     mov (16|M0) r105.0<1>:f 0x0:f
(W)     mov (16|M0) r107.0<1>:f 0x0:f
(W)     mov (16|M0) r109.0<1>:f 0x0:f
(W)     mov (16|M0) r111.0<1>:f 0x0:f
(W)     mov (16|M0) r113.0<1>:f 0x0:f
(W)     mov (16|M0) r115.0<1>:f 0x0:f
(W)     mov (16|M0) r117.0<1>:f 0x0:f
(W)     mov (16|M0) r119.0<1>:f 0x0:f
(W)     mov (16|M0) r121.0<1>:f 0x0:f
(W)     mov (16|M0) r123.0<1>:f 0x0:f
(W)     mov (16|M0) r125.0<1>:f 0x0:f
(W)     mov (16|M0) r127.0<1>:f 0x0:f
(W)     mov (16|M0) r129.0<1>:f 0x0:f
(W)     mov (16|M0) r131.0<1>:f 0x0:f
(W)     mov (16|M0) r133.0<1>:f 0x0:f
(W)     mov (16|M0) r135.0<1>:f 0x0:f
(W)     mov (16|M0) r137.0<1>:f 0x0:f
(W)     mov (16|M0) r139.0<1>:f 0x0:f
(W)     mov (16|M0) r141.0<1>:f 0x0:f
(W)     mov (16|M0) r143.0<1>:f 0x0:f
(W)     mov (16|M0) r145.0<1>:f 0x0:f
(W)     mov (16|M0) r147.0<1>:f 0x0:f
(W)     mov (16|M0) r149.0<1>:f 0x0:f
(W)     mov (16|M0) r151.0<1>:f 0x0:f
(W)     mov (16|M0) r153.0<1>:f 0x0:f
(W)     mov (16|M0) r155.0<1>:f 0x0:f
(W)     mov (16|M0) r157.0<1>:f 0x0:f
(W)     mov (16|M0) r159.0<1>:f 0x0:f
(W)     mov (16|M0) r161.0<1>:f 0x0:f
(W)     mov (16|M0) r163.0<1>:f 0x0:f
(W)     mov (16|M0) r165.0<1>:f 0x0:f
(W)     mov (16|M0) r167.0<1>:f 0x0:f
(W)     mov (16|M0) r169.0<1>:f 0x0:f
(W)     mov (16|M0) r171.0<1>:f 0x0:f
(W)     mov (16|M0) r173.0<1>:f 0x0:f
(W)     mov (16|M0) r175.0<1>:f 0x0:f
(W)     mov (16|M0) r177.0<1>:f 0x0:f
(W)     mov (16|M0) r179.0<1>:f 0x0:f
(W)     mov (16|M0) r181.0<1>:f 0x0:f
(W)     mov (16|M0) r183.0<1>:f 0x0:f
(W)     mov (16|M0) r185.0<1>:f 0x0:f
(W)     mov (16|M0) r187.0<1>:f 0x0:f
(W)     mov (8|M0) r21.0<1>:ud 0x0:ud
(W)     mov (8|M0) r22.0<1>:ud 0x0:ud
(W)     mov (8|M0) r23.0<1>:ud 0x0:ud
(W)     mov (8|M0) r24.0<1>:ud 0x0:ud
(W)     mov (8|M0) r25.0<1>:ud 0x0:ud
(W)     mov (8|M0) r26.0<1>:ud 0x0:ud
(W)     mov (8|M0) r27.0<1>:ud 0x0:ud
(W)     mov (8|M0) r28.0<1>:ud 0x0:ud
(W)     mov (8|M0) r29.0<1>:ud 0x0:ud
(W)     mov (8|M0) r30.0<1>:ud 0x0:ud
(W)     mov (8|M0) r31.0<1>:ud 0x0:ud
(W)     mov (8|M0) r32.0<1>:ud 0x0:ud
(W)     mov (8|M0) r33.0<1>:ud 0x0:ud
(W)     mov (8|M0) r34.0<1>:ud 0x0:ud
(W)     mov (8|M0) r35.0<1>:ud 0x0:ud
(W)     mov (8|M0) r36.0<1>:ud 0x0:ud
(W)     shr (1|M0) r3.4<1>:ud r1.7<0;1,0>:ud 4:w  // steps of 16 values
(W)     send.ugm (1|M0) r53 r5 null:0 0x0 0x0210C580 {$0} // load.ugm.d32x8t.a64: weights 0
(W)     send.ugm (1|M0) r54 r6 null:0 0x0 0x0210C580 {$1} // load.ugm.d32x8t.a64: weights 1
(W)     send.ugm (1|M0) r55 r7 null:0 0x0 0x0210C580 {$2} // load.ugm.d32x8t.a64: weights 2
(W)     send.ugm (1|M0) r56 r8 null:0 0x0 0x0210C580 {$3} // load.ugm.d32x8t.a64: weights 3
(W)     send.ugm (1|M0) r57 r9 null:0 0x0 0x0210C580 {$4} // load.ugm.d32x8t.a64: weights 4
(W)     send.ugm (1|M0) r58 r10 null:0 0x0 0x0210C580 {$5} // load.ugm.d32x8t.a64: weights 5
(W)     send.ugm (1|M0) r59 r11 null:0 0x0 0x0210C580 {$6} // load.ugm.d32x8t.a64: weights 6
(W)     send.ugm (1|M0) r60 r12 null:0 0x0 0x0210C580 {$7} // load.ugm.d32x8t.a64: weights 7
(W)     send.ugm (1|M0) r37 r13 null:0 0x0 0x0220D580 {$8} // load.ugm.d32x16t.a64: values 0
(W)     send.ugm (1|M0) r39 r14 null:0 0x0 0x0220D580 {$9} // load.ugm.d32x16t.a64: values 1
(W)     send.ugm (1|M0) r41 r15 null:0 0x0 0x0220D580 {$10} // load.ugm.d32x16t.a64: values 2
(W)     send.ugm (1|M0) r43 r16 null:0 0x0 0x0220D580 {$11} // load.ugm.d32x16t.a64: values 3
(W)     send.ugm (1|M0) r45 r17 null:0 0x0 0x0220D580 {$12} // load.ugm.d32x16t.a64: values 4
(W)     send.ugm (1|M0) r47 r18 null:0 0x0 0x0220D580 {$13} // load.ugm.d32x16t.a64: values 5
(W)     send.ugm (1|M0) r49 r19 null:0 0x0 0x0220D580 {$14} // load.ugm.d32x16t.a64: values 6
(W)     send.ugm (1|M0) r51 r20 null:0 0x0 0x0220D580 {$15} // load.ugm.d32x16t.a64: values 7
(W)     add (1|M0) r3.4<1>:d r3.4<0;1,0>:d -1:w {I@1}
(W)     cmp (8|M0) (eq)f0.0 null<1>:ud r3.4<0;1,0>:ud 0x0:ud {I@1}
(W&f0.0) jmpi LLast {I@1}
LLoop:
(W)     sync.nop null {A@1}
(W)     sync.nop null {$0.dst}
(W)     mov (8|M0) r21.1<2>:uw r53.0<1;1,0>:uw
(W)     mov (8|M0) r22.1<2>:uw r53.8<1;1,0>:uw
(W)     sync.nop null {$0.src}
(W)     addc (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud 0x20:ud {AccWrEn}
(W)     mov (1|M0) r3.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r5.1<1>:ud r5.1<0;1,0>:ud r3.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r53 r5 null:0 0x0 0x0210C580 {A@1,$0} // load.ugm.d32x8t.a64: weights 0
(W)     sync.nop null {$1.dst}
(W)     mov (8|M0) r23.1<2>:uw r54.0<1;1,0>:uw
(W)     mov (8|M0) r24.1<2>:uw r54.8<1;1,0>:uw
(W)     sync.nop null {$1.src}
(W)     addc (1|M0) r6.0<1>:ud r6.0<0;1,0>:ud 0x20:ud {AccWrEn,I@5}
(W)     mov (1|M0) r3.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r6.1<1>:ud r6.1<0;1,0>:ud r3.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r54 r6 null:0 0x0 0x0210C580 {A@1,$1} // load.ugm.d32x8t.a64: weights 1
(W)     sync.nop null {$2.dst}
(W)     mov (8|M0) r25.1<2>:uw r55.0<1;1,0>:uw
(W)     mov (8|M0) r26.1<2>:uw r55.8<1;1,0>:uw
(W)     sync.nop null {$2.src}
(W)     addc (1|M0) r7.0<1>:ud r7.0<0;1,0>:ud 0x20:ud {AccWrEn,I@5}
(W)     mov (1|M0) r3.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r7.1<1>:ud r7.1<0;1,0>:ud r3.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r55 r7 null:0 0x0 0x0210C580 {A@1,$2} // load.ugm.d32x8t.a64: weights 2
(W)     sync.nop null {$3.dst}
(W)     mov (8|M0) r27.1<2>:uw r56.0<1;1,0>:uw
(W)     mov (8|M0) r28.1<2>:uw r56.8<1;1,0>:uw
(W)     sync.nop null {$3.src}
(W)     addc (1|M0) r8.0<1>:ud r8.0<0;1,0>:ud 0x20:ud {AccWrEn,I@5}
(W)     mov (1|M0) r3.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r8.1<1>:ud r8.1<0;1,0>:ud r3.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r56 r8 null:0 0x0 0x0210C580 {A@1,$3} // load.ugm.d32x8t.a64: weights 3
(W)     sync.nop null {$4.dst}
(W)     mov (8|M0) r29.1<2>:uw r57.0<1;1,0>:uw
(W)     mov (8|M0) r30.1<2>:uw r57.8<1;1,0>:uw
(W)     sync.nop null {$4.src}
(W)     addc (1|M0) r9.0<1>:ud r9.0<0;1,0>:ud 0x20:ud {AccWrEn,I@5}
(W)     mov (1|M0) r3.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r9.1<1>:ud r9.1<0;1,0>:ud r3.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r57 r9 null:0 0x0 0x0210C580 {A@1,$4} // load.ugm.d32x8t.a64: weights 4
(W)     sync.nop null {$5.dst}
(W)     mov (8|M0) r31.1<2>:uw r58.0<1;1,0>:uw
(W)     mov (8|M0) r32.1<2>:uw r58.8<1;1,0>:uw
(W)     sync.nop null {$5.src}
(W)     addc (1|M0) r10.0<1>:ud r10.0<0;1,0>:ud 0x20:ud {AccWrEn,I@5}
(W)     mov (1|M0) r3.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r10.1<1>:ud r10.1<0;1,0>:ud r3.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r58 r10 null:0 0x0 0x0210C580 {A@1,$5} // load.ugm.d32x8t.a64: weights 5
(W)     sync.nop null {$6.dst}
(W)     mov (8|M0) r33.1<2>:uw r59.0<1;1,0>:uw
(W)     mov (8|M0) r34.1<2>:uw r59.8<1;1,0>:uw
(W)     sync.nop null {$6.src}
(W)     addc (1|M0) r11.0<1>:ud r11.0<0;1,0>:ud 0x20:ud {AccWrEn,I@5}
(W)     mov (1|M0) r3.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r11.1<1>:ud r11.1<0;1,0>:ud r3.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r59 r11 null:0 0x0 0x0210C580 {A@1,$6} // load.ugm.d32x8t.a64: weights 6
(W)     sync.nop null {$7.dst}
(W)     mov (8|M0) r35.1<2>:uw r60.0<1;1,0>:uw
(W)     mov (8|M0) r36.1<2>:uw r60.8<1;1,0>:uw
(W)     sync.nop null {$7.src}
(W)     addc (1|M0) r12.0<1>:ud r12.0<0;1,0>:ud 0x20:ud {AccWrEn,I@5}
(W)     mov (1|M0) r3.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r12.1<1>:ud r12.1<0;1,0>:ud r3.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r60 r12 null:0 0x0 0x0210C580 {A@1,$7} // load.ugm.d32x8t.a64: weights 7
(W)     sync.nop null {$8.dst}
(W)     mad (16|M0) r61.0<1>:f r61.0<1;0>:f r37.0<1;0>:f r21.0<1>:f {I@7}
(W)     mad (16|M0) r63.0<1>:f r63.0<1;0>:f r37.0<1;0>:f r23.0<1>:f {I@7}
(W)     mad (16|M0) r65.0<1>:f r65.0<1;0>:f r37.0<1;0>:f r25.0<1>:f {I@7}
(W)     mad (16|M0) r67.0<1>:f r67.0<1;0>:f r37.0<1;0>:f r27.0<1>:f {I@7}
(W)     mad (16|M0) r69.0<1>:f r69.0<1;0>:f r37.0<1;0>:f r29.0<1>:f {I@7}
(W)     mad (16|M0) r71.0<1>:f r71.0<1;0>:f r37.0<1;0>:f r31.0<1>:f {I@7}
(W)     mad (16|M0) r73.0<1>:f r73.0<1;0>:f r37.0<1;0>:f r33.0<1>:f {I@7}
(W)     mad (16|M0) r75.0<1>:f r75.0<1;0>:f r37.0<1;0>:f r35.0<1>:f {I@4}
(W)     sync.nop null {$8.src}
(W)     addc (1|M0) r13.0<1>:ud r13.0<0;1,0>:ud 0x40:ud {AccWrEn,I@3}
(W)     mov (1|M0) r3.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r13.1<1>:ud r13.1<0;1,0>:ud r3.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r37 r13 null:0 0x0 0x0220D580 {A@1,$8} // load.ugm.d32x16t.a64: values 0
(W)     sync.nop null {$9.dst}
(W)     mad (16|M0) r77.0<1>:f r77.0<1;0>:f r39.0<1;0>:f r21.0<1>:f
(W)     mad (16|M0) r79.0<1>:f r79.0<1;0>:f r39.0<1;0>:f r23.0<1>:f
(W)     mad (16|M0) r81.0<1>:f r81.0<1;0>:f r39.0<1;0>:f r25.0<1>:f
(W)     mad (16|M0) r83.0<1>:f r83.0<1;0>:f r39.0<1;0>:f r27.0<1>:f {I@7}
(W)     mad (16|M0) r85.0<1>:f r85.0<1;0>:f r39.0<1;0>:f r29.0<1>:f {I@7}
(W)     mad (16|M0) r87.0<1>:f r87.0<1;0>:f r39.0<1;0>:f r31.0<1>:f {I@7}
(W)     mad (16|M0) r89.0<1>:f r89.0<1;0>:f r39.0<1;0>:f r33.0<1>:f {I@7}
(W)     mad (16|M0) r91.0<1>:f r91.0<1;0>:f r39.0<1;0>:f r35.0<1>:f {I@7}
(W)     sync.nop null {$9.src}
(W)     addc (1|M0) r14.0<1>:ud r14.0<0;1,0>:ud 0x40:ud {AccWrEn,I@3}
(W)     mov (1|M0) r3.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r14.1<1>:ud r14.1<0;1,0>:ud r3.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r39 r14 null:0 0x0 0x0220D580 {A@1,$9} // load.ugm.d32x16t.a64: values 1
(W)     sync.nop null {$10.dst}
(W)     mad (16|M0) r93.0<1>:f r93.0<1;0>:f r41.0<1;0>:f r21.0<1>:f
(W)     mad (16|M0) r95.0<1>:f r95.0<1;0>:f r41.0<1;0>:f r23.0<1>:f
(W)     mad (16|M0) r97.0<1>:f r97.0<1;0>:f r41.0<1;0>:f r25.0<1>:f
(W)     mad (16|M0) r99.0<1>:f r99.0<1;0>:f r41.0<1;0>:f r27.0<1>:f
(W)     mad (16|M0) r101.0<1>:f r101.0<1;0>:f r41.0<1;0>:f r29.0<1>:f
(W)     mad (16|M0) r103.0<1>:f r103.0<1;0>:f r41.0<1;0>:f r31.0<1>:f
(W)     mad (16|M0) r105.0<1>:f r105.0<1;0>:f r41.0<1;0>:f r33.0<1>:f {I@7}
(W)     mad (16|M0) r107.0<1>:f r107.0<1;0>:f r41.0<1;0>:f r35.0<1>:f {I@7}
(W)     sync.nop null {$10.src}
(W)     addc (1|M0) r15.0<1>:ud r15.0<0;1,0>:ud 0x40:ud {AccWrEn,I@3}
(W)     mov (1|M0) r3.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r15.1<1>:ud r15.1<0;1,0>:ud r3.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r41 r15 null:0 0x0 0x0220D580 {A@1,$10} // load.ugm.d32x16t.a64: values 2
(W)     sync.nop null {$11.dst}
(W)     mad (16|M0) r109.0<1>:f r109.0<1;0>:f r43.0<1;0>:f r21.0<1>:f
(W)     mad (16|M0) r111.0<1>:f r111.0<1;0>:f r43.0<1;0>:f r23.0<1>:f
(W)     mad (16|M0) r113.0<1>:f r113.0<1;0>:f r43.0<1;0>:f r25.0<1>:f
(W)     mad (16|M0) r115.0<1>:f r115.0<1;0>:f r43.0<1;0>:f r27.0<1>:f
(W)     mad (16|M0) r117.0<1>:f r117.0<1;0>:f r43.0<1;0>:f r29.0<1>:f
(W)     mad (16|M0) r119.0<1>:f r119.0<1;0>:f r43.0<1;0>:f r31.0<1>:f
(W)     mad (16|M0) r121.0<1>:f r121.0<1;0>:f r43.0<1;0>:f r33.0<1>:f
(W)     mad (16|M0) r123.0<1>:f r123.0<1;0>:f r43.0<1;0>:f r35.0<1>:f
(W)     sync.nop null {$11.src}
(W)     addc (1|M0) r16.0<1>:ud r16.0<0;1,0>:ud 0x40:ud {AccWrEn,I@3}
(W)     mov (1|M0) r3.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r16.1<1>:ud r16.1<0;1,0>:ud r3.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r43 r16 null:0 0x0 0x0220D580 {A@1,$11} // load.ugm.d32x16t.a64: values 3
(W)     sync.nop null {$12.dst}
(W)     mad (16|M0) r125.0<1>:f r125.0<1;0>:f r45.0<1;0>:f r21.0<1>:f
(W)     mad (16|M0) r127.0<1>:f r127.0<1;0>:f r45.0<1;0>:f r23.0<1>:f
(W)     mad (16|M0) r129.0<1>:f r129.0<1;0>:f r45.0<1;0>:f r25.0<1>:f
(W)     mad (16|M0) r131.0<1>:f r131.0<1;0>:f r45.0<1;0>:f r27.0<1>:f
(W)     mad (16|M0) r133.0<1>:f r133.0<1;0>:f r45.0<1;0>:f r29.0<1>:f
(W)     mad (16|M0) r135.0<1>:f r135.0<1;0>:f r45.0<1;0>:f r31.0<1>:f
(W)     mad (16|M0) r137.0<1>:f r137.0<1;0>:f r45.0<1;0>:f r33.0<1>:f
(W)     mad (16|M0) r139.0<1>:f r139.0<1;0>:f r45.0<1;0>:f r35.0<1>:f
(W)     sync.nop null {$12.src}
(W)     addc (1|M0) r17.0<1>:ud r17.0<0;1,0>:ud 0x40:ud {AccWrEn,I@3}
(W)     mov (1|M0) r3.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r17.1<1>:ud r17.1<0;1,0>:ud r3.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r45 r17 null:0 0x0 0x0220D580 {A@1,$12} // load.ugm.d32x16t.a64: values 4
(W)     sync.nop null {$13.dst}
(W)     mad (16|M0) r141.0<1>:f r141.0<1;0>:f r47.0<1;0>:f r21.0<1>:f
(W)     mad (16|M0) r143.0<1>:f r143.0<1;0>:f r47.0<1;0>:f r23.0<1>:f
(W)     mad (16|M0) r145.0<1>:f r145.0<1;0>:f r47.0<1;0>:f r25.0<1>:f
(W)     mad (16|M0) r147.0<1>:f r147.0<1;0>:f r47.0<1;0>:f r27.0<1>:f
(W)     mad (16|M0) r149.0<1>:f r149.0<1;0>:f r47.0<1;0>:f r29.0<1>:f
(W)     mad (16|M0) r151.0<1>:f r151.0<1;0>:f r47.0<1;0>:f r31.0<1>:f
(W)     mad (16|M0) r153.0<1>:f r153.0<1;0>:f r47.0<1;0>:f r33.0<1>:f
(W)     mad (16|M0) r155.0<1>:f r155.0<1;0>:f r47.0<1;0>:f r35.0<1>:f
(W)     sync.nop null {$13.src}
(W)     addc (1|M0) r18.0<1>:ud r18.0<0;1,0>:ud 0x40:ud {AccWrEn,I@3}
(W)     mov (1|M0) r3.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r18.1<1>:ud r18.1<0;1,0>:ud r3.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r47 r18 null:0 0x0 0x0220D580 {A@1,$13} // load.ugm.d32x16t.a64: values 5
(W)     sync.nop null {$14.dst}
(W)     mad (16|M0) r157.0<1>:f r157.0<1;0>:f r49.0<1;0>:f r21.0<1>:f
(W)     mad (16|M0) r159.0<1>:f r159.0<1;0>:f r49.0<1;0>:f r23.0<1>:f
(W)     mad (16|M0) r161.0<1>:f r161.0<1;0>:f r49.0<1;0>:f r25.0<1>:f
(W)     mad (16|M0) r163.0<1>:f r163.0<1;0>:f r49.0<1;0>:f r27.0<1>:f
(W)     mad (16|M0) r165.0<1>:f r165.0<1;0>:f r49.0<1;0>:f r29.0<1>:f
(W)     mad (16|M0) r167.0<1>:f r167.0<1;0>:f r49.0<1;0>:f r31.0<1>:f
(W)     mad (16|M0) r169.0<1>:f r169.0<1;0>:f r49.0<1;0>:f r33.0<1>:f
(W)     mad (16|M0) r171.0<1>:f r171.0<1;0>:f r49.0<1;0>:f r35.0<1>:f
(W)     sync.nop null {$14.src}
(W)     addc (1|M0) r19.0<1>:ud r19.0<0;1,0>:ud 0x40:ud {AccWrEn,I@3}
(W)     mov (1|M0) r3.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r19.1<1>:ud r19.1<0;1,0>:ud r3.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r49 r19 null:0 0x0 0x0220D580 {A@1,$14} // load.ugm.d32x16t.a64: values 6
(W)     sync.nop null {$15.dst}
(W)     mad (16|M0) r173.0<1>:f r173.0<1;0>:f r51.0<1;0>:f r21.0<1>:f
(W)     mad (16|M0) r175.0<1>:f r175.0<1;0>:f r51.0<1;0>:f r23.0<1>:f
(W)     mad (16|M0) r177.0<1>:f r177.0<1;0>:f r51.0<1;0>:f r25.0<1>:f
(W)     mad (16|M0) r179.0<1>:f r179.0<1;0>:f r51.0<1;0>:f r27.0<1>:f
(W)     mad (16|M0) r181.0<1>:f r181.0<1;0>:f r51.0<1;0>:f r29.0<1>:f
(W)     mad (16|M0) r183.0<1>:f r183.0<1;0>:f r51.0<1;0>:f r31.0<1>:f
(W)     mad (16|M0) r185.0<1>:f r185.0<1;0>:f r51.0<1;0>:f r33.0<1>:f
(W)     mad (16|M0) r187.0<1>:f r187.0<1;0>:f r51.0<1;0>:f r35.0<1>:f
(W)     sync.nop null {$15.src}
(W)     addc (1|M0) r20.0<1>:ud r20.0<0;1,0>:ud 0x40:ud {AccWrEn,I@3}
(W)     mov (1|M0) r3.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r20.1<1>:ud r20.1<0;1,0>:ud r3.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r51 r20 null:0 0x0 0x0220D580 {A@1,$15} // load.ugm.d32x16t.a64: values 7
(W)     add (1|M0) r3.4<1>:d r3.4<0;1,0>:d -1:w
(W)     cmp (8|M0) (ne)f0.0 null<1>:ud r3.4<0;1,0>:ud 0x0:ud {I@1}
(W&f0.0) jmpi LLoop {I@1}
LLast:
(W)     sync.nop null {A@1}
(W)     sync.nop null {$0.dst}
(W)     mov (8|M0) r21.1<2>:uw r53.0<1;1,0>:uw
(W)     mov (8|M0) r22.1<2>:uw r53.8<1;1,0>:uw
(W)     sync.nop null {$1.dst}
(W)     mov (8|M0) r23.1<2>:uw r54.0<1;1,0>:uw
(W)     mov (8|M0) r24.1<2>:uw r54.8<1;1,0>:uw
(W)     sync.nop null {$2.dst}
(W)     mov (8|M0) r25.1<2>:uw r55.0<1;1,0>:uw
(W)     mov (8|M0) r26.1<2>:uw r55.8<1;1,0>:uw
(W)     sync.nop null {$3.dst}
(W)     mov (8|M0) r27.1<2>:uw r56.0<1;1,0>:uw
(W)     mov (8|M0) r28.1<2>:uw r56.8<1;1,0>:uw
(W)     sync.nop null {$4.dst}
(W)     mov (8|M0) r29.1<2>:uw r57.0<1;1,0>:uw
(W)     mov (8|M0) r30.1<2>:uw r57.8<1;1,0>:uw
(W)     sync.nop null {$5.dst}
(W)     mov (8|M0) r31.1<2>:uw r58.0<1;1,0>:uw
(W)     mov (8|M0) r32.1<2>:uw r58.8<1;1,0>:uw
(W)     sync.nop null {$6.dst}
(W)     mov (8|M0) r33.1<2>:uw r59.0<1;1,0>:uw
(W)     mov (8|M0) r34.1<2>:uw r59.8<1;1,0>:uw
(W)     sync.nop null {$7.dst}
(W)     mov (8|M0) r35.1<2>:uw r60.0<1;1,0>:uw
(W)     mov (8|M0) r36.1<2>:uw r60.8<1;1,0>:uw
(W)     sync.nop null {$8.dst}
(W)     mad (16|M0) r61.0<1>:f r61.0<1;0>:f r37.0<1;0>:f r21.0<1>:f {I@7}
(W)     mad (16|M0) r63.0<1>:f r63.0<1;0>:f r37.0<1;0>:f r23.0<1>:f {I@7}
(W)     mad (16|M0) r65.0<1>:f r65.0<1;0>:f r37.0<1;0>:f r25.0<1>:f {I@7}
(W)     mad (16|M0) r67.0<1>:f r67.0<1;0>:f r37.0<1;0>:f r27.0<1>:f {I@7}
(W)     mad (16|M0) r69.0<1>:f r69.0<1;0>:f r37.0<1;0>:f r29.0<1>:f {I@7}
(W)     mad (16|M0) r71.0<1>:f r71.0<1;0>:f r37.0<1;0>:f r31.0<1>:f {I@5}
(W)     mad (16|M0) r73.0<1>:f r73.0<1;0>:f r37.0<1;0>:f r33.0<1>:f {I@3}
(W)     mad (16|M0) r75.0<1>:f r75.0<1;0>:f r37.0<1;0>:f r35.0<1>:f {I@1}
(W)     sync.nop null {$9.dst}
(W)     mad (16|M0) r77.0<1>:f r77.0<1;0>:f r39.0<1;0>:f r21.0<1>:f {I@7}
(W)     mad (16|M0) r79.0<1>:f r79.0<1;0>:f r39.0<1;0>:f r23.0<1>:f {I@7}
(W)     mad (16|M0) r81.0<1>:f r81.0<1;0>:f r39.0<1;0>:f r25.0<1>:f {I@7}
(W)     mad (16|M0) r83.0<1>:f r83.0<1;0>:f r39.0<1;0>:f r27.0<1>:f {I@7}
(W)     mad (16|M0) r85.0<1>:f r85.0<1;0>:f r39.0<1;0>:f r29.0<1>:f {I@7}
(W)     mad (16|M0) r87.0<1>:f r87.0<1;0>:f r39.0<1;0>:f r31.0<1>:f {I@5}
(W)     mad (16|M0) r89.0<1>:f r89.0<1;0>:f r39.0<1;0>:f r33.0<1>:f {I@3}
(W)     mad (16|M0) r91.0<1>:f r91.0<1;0>:f r39.0<1;0>:f r35.0<1>:f {I@1}
(W)     sync.nop null {$10.dst}
(W)     mad (16|M0) r93.0<1>:f r93.0<1;0>:f r41.0<1;0>:f r21.0<1>:f {I@7}
(W)     mad (16|M0) r95.0<1>:f r95.0<1;0>:f r41.0<1;0>:f r23.0<1>:f {I@7}
(W)     mad (16|M0) r97.0<1>:f r97.0<1;0>:f r41.0<1;0>:f r25.0<1>:f {I@7}
(W)     mad (16|M0) r99.0<1>:f r99.0<1;0>:f r41.0<1;0>:f r27.0<1>:f {I@7}
(W)     mad (16|M0) r101.0<1>:f r101.0<1;0>:f r41.0<1;0>:f r29.0<1>:f {I@7}
(W)     mad (16|M0) r103.0<1>:f r103.0<1;0>:f r41.0<1;0>:f r31.0<1>:f {I@5}
(W)     mad (16|M0) r105.0<1>:f r105.0<1;0>:f r41.0<1;0>:f r33.0<1>:f {I@3}
(W)     mad (16|M0) r107.0<1>:f r107.0<1;0>:f r41.0<1;0>:f r35.0<1>:f {I@1}
(W)     sync.nop null {$11.dst}
(W)     mad (16|M0) r109.0<1>:f r109.0<1;0>:f r43.0<1;0>:f r21.0<1>:f {I@7}
(W)     mad (16|M0) r111.0<1>:f r111.0<1;0>:f r43.0<1;0>:f r23.0<1>:f {I@7}
(W)     mad (16|M0) r113.0<1>:f r113.0<1;0>:f r43.0<1;0>:f r25.0<1>:f {I@7}
(W)     mad (16|M0) r115.0<1>:f r115.0<1;0>:f r43.0<1;0>:f r27.0<1>:f {I@7}
(W)     mad (16|M0) r117.0<1>:f r117.0<1;0>:f r43.0<1;0>:f r29.0<1>:f {I@7}
(W)     mad (16|M0) r119.0<1>:f r119.0<1;0>:f r43.0<1;0>:f r31.0<1>:f {I@5}
(W)     mad (16|M0) r121.0<1>:f r121.0<1;0>:f r43.0<1;0>:f r33.0<1>:f {I@3}
(W)     mad (16|M0) r123.0<1>:f r123.0<1;0>:f r43.0<1;0>:f r35.0<1>:f {I@1}
(W)     sync.nop null {$12.dst}
(W)     mad (16|M0) r125.0<1>:f r125.0<1;0>:f r45.0<1;0>:f r21.0<1>:f
(W)     mad (16|M0) r127.0<1>:f r127.0<1;0>:f r45.0<1;0>:f r23.0<1>:f
(W)     mad (16|M0) r129.0<1>:f r129.0<1;0>:f r45.0<1;0>:f r25.0<1>:f
(W)     mad (16|M0) r131.0<1>:f r131.0<1;0>:f r45.0<1;0>:f r27.0<1>:f
(W)     mad (16|M0) r133.0<1>:f r133.0<1;0>:f r45.0<1;0>:f r29.0<1>:f
(W)     mad (16|M0) r135.0<1>:f r135.0<1;0>:f r45.0<1;0>:f r31.0<1>:f
(W)     mad (16|M0) r137.0<1>:f r137.0<1;0>:f r45.0<1;0>:f r33.0<1>:f
(W)     mad (16|M0) r139.0<1>:f r139.0<1;0>:f r45.0<1;0>:f r35.0<1>:f {I@1}
(W)     sync.nop null {$13.dst}
(W)     mad (16|M0) r141.0<1>:f r141.0<1;0>:f r47.0<1;0>:f r21.0<1>:f
(W)     mad (16|M0) r143.0<1>:f r143.0<1;0>:f r47.0<1;0>:f r23.0<1>:f
(W)     mad (16|M0) r145.0<1>:f r145.0<1;0>:f r47.0<1;0>:f r25.0<1>:f
(W)     mad (16|M0) r147.0<1>:f r147.0<1;0>:f r47.0<1;0>:f r27.0<1>:f
(W)     mad (16|M0) r149.0<1>:f r149.0<1;0>:f r47.0<1;0>:f r29.0<1>:f
(W)     mad (16|M0) r151.0<1>:f r151.0<1;0>:f r47.0<1;0>:f r31.0<1>:f
(W)     mad (16|M0) r153.0<1>:f r153.0<1;0>:f r47.0<1;0>:f r33.0<1>:f
(W)     mad (16|M0) r155.0<1>:f r155.0<1;0>:f r47.0<1;0>:f r35.0<1>:f
(W)     sync.nop null {$14.dst}
(W)     mad (16|M0) r157.0<1>:f r157.0<1;0>:f r49.0<1;0>:f r21.0<1>:f
(W)     mad (16|M0) r159.0<1>:f r159.0<1;0>:f r49.0<1;0>:f r23.0<1>:f
(W)     mad (16|M0) r161.0<1>:f r161.0<1;0>:f r49.0<1;0>:f r25.0<1>:f
(W)     mad (16|M0) r163.0<1>:f r163.0<1;0>:f r49.0<1;0>:f r27.0<1>:f
(W)     mad (16|M0) r165.0<1>:f r165.0<1;0>:f r49.0<1;0>:f r29.0<1>:f
(W)     mad (16|M0) r167.0<1>:f r167.0<1;0>:f r49.0<1;0>:f r31.0<1>:f
(W)     mad (16|M0) r169.0<1>:f r169.0<1;0>:f r49.0<1;0>:f r33.0<1>:f
(W)     mad (16|M0) r171.0<1>:f r171.0<1;0>:f r49.0<1;0>:f r35.0<1>:f
(W)     sync.nop null {$15.dst}
(W)     mad (16|M0) r173.0<1>:f r173.0<1;0>:f r51.0<1;0>:f r21.0<1>:f
(W)     mad (16|M0) r175.0<1>:f r175.0<1;0>:f r51.0<1;0>:f r23.0<1>:f
(W)     mad (16|M0) r177.0<1>:f r177.0<1;0>:f r51.0<1;0>:f r25.0<1>:f
(W)     mad (16|M0) r179.0<1>:f r179.0<1;0>:f r51.0<1;0>:f r27.0<1>:f
(W)     mad (16|M0) r181.0<1>:f r181.0<1;0>:f r51.0<1;0>:f r29.0<1>:f
(W)     mad (16|M0) r183.0<1>:f r183.0<1;0>:f r51.0<1;0>:f r31.0<1>:f
(W)     mad (16|M0) r185.0<1>:f r185.0<1;0>:f r51.0<1;0>:f r33.0<1>:f
(W)     mad (16|M0) r187.0<1>:f r187.0<1;0>:f r51.0<1;0>:f r35.0<1>:f
(W)     sync.nop null {$0.src}
(W)     sync.nop null {$1.src}
(W)     sync.nop null {$2.src}
(W)     sync.nop null {$3.src}
(W)     sync.nop null {$4.src}
(W)     sync.nop null {$5.src}
(W)     sync.nop null {$6.src}
(W)     sync.nop null {$7.src}
(W)     sync.nop null {$8.src}
(W)     sync.nop null {$9.src}
(W)     sync.nop null {$10.src}
(W)     sync.nop null {$11.src}
(W)     sync.nop null {$12.src}
(W)     sync.nop null {$13.src}
(W)     sync.nop null {$14.src}
(W)     sync.nop null {$15.src}
(W)     add (8|M0) r61.0<1>:f r61.0<1;1,0>:f r62.0<1;1,0>:f
(W)     add (8|M0) r63.0<1>:f r63.0<1;1,0>:f r64.0<1;1,0>:f
(W)     add (8|M0) r65.0<1>:f r65.0<1;1,0>:f r66.0<1;1,0>:f
(W)     add (8|M0) r67.0<1>:f r67.0<1;1,0>:f r68.0<1;1,0>:f
(W)     add (8|M0) r69.0<1>:f r69.0<1;1,0>:f r70.0<1;1,0>:f
(W)     add (8|M0) r71.0<1>:f r71.0<1;1,0>:f r72.0<1;1,0>:f
(W)     add (8|M0) r73.0<1>:f r73.0<1;1,0>:f r74.0<1;1,0>:f
(W)     add (8|M0) r75.0<1>:f r75.0<1;1,0>:f r76.0<1;1,0>:f
(W)     mov (4|M0) r5.0<1>:ud r61.4<1;1,0>:ud {F@7}
(W)     mov (4|M0) r5.4<1>:ud r63.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r61.4<1>:ud r63.0<1;1,0>:ud {F@7}
(W)     add (8|M0) r61.0<1>:f r61.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r65.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r67.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r65.4<1>:ud r67.0<1;1,0>:ud {F@6}
(W)     add (8|M0) r65.0<1>:f r65.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r69.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r71.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r69.4<1>:ud r71.0<1;1,0>:ud {F@5}
(W)     add (8|M0) r69.0<1>:f r69.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r73.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r75.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r73.4<1>:ud r75.0<1;1,0>:ud {F@4}
(W)     add (8|M0) r73.0<1>:f r73.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r61.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r65.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r61.2<4;2,1>:ud {A@4}
(W)     mov (4|M0) r6.4<1>:ud r65.2<4;2,1>:ud {A@1}
(W)     add (8|M0) r61.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r69.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r73.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r69.2<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.4<1>:ud r73.2<4;2,1>:ud {A@1}
(W)     add (8|M0) r69.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r61.0<2;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r69.0<2;1,0>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r61.1<2;1,0>:ud {A@1}
(W)     mov (4|M0) r6.4<1>:ud r69.1<2;1,0>:ud {A@1}
(W)     add (8|M0) r9.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {I@1}
(W)     add (8|M0) r77.0<1>:f r77.0<1;1,0>:f r78.0<1;1,0>:f
(W)     add (8|M0) r79.0<1>:f r79.0<1;1,0>:f r80.0<1;1,0>:f
(W)     add (8|M0) r81.0<1>:f r81.0<1;1,0>:f r82.0<1;1,0>:f
(W)     add (8|M0) r83.0<1>:f r83.0<1;1,0>:f r84.0<1;1,0>:f
(W)     add (8|M0) r85.0<1>:f r85.0<1;1,0>:f r86.0<1;1,0>:f
(W)     add (8|M0) r87.0<1>:f r87.0<1;1,0>:f r88.0<1;1,0>:f
(W)     add (8|M0) r89.0<1>:f r89.0<1;1,0>:f r90.0<1;1,0>:f
(W)     add (8|M0) r91.0<1>:f r91.0<1;1,0>:f r92.0<1;1,0>:f
(W)     mov (4|M0) r5.0<1>:ud r77.4<1;1,0>:ud {A@3}
(W)     mov (4|M0) r5.4<1>:ud r79.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r77.4<1>:ud r79.0<1;1,0>:ud {F@7}
(W)     add (8|M0) r77.0<1>:f r77.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r81.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r83.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r81.4<1>:ud r83.0<1;1,0>:ud {F@6}
(W)     add (8|M0) r81.0<1>:f r81.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r85.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r87.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r85.4<1>:ud r87.0<1;1,0>:ud {F@5}
(W)     add (8|M0) r85.0<1>:f r85.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r89.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r91.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r89.4<1>:ud r91.0<1;1,0>:ud {F@4}
(W)     add (8|M0) r89.0<1>:f r89.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r77.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r81.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r77.2<4;2,1>:ud {A@4}
(W)     mov (4|M0) r6.4<1>:ud r81.2<4;2,1>:ud {A@1}
(W)     add (8|M0) r77.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r85.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r89.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r85.2<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.4<1>:ud r89.2<4;2,1>:ud {A@1}
(W)     add (8|M0) r85.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r77.0<2;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r85.0<2;1,0>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r77.1<2;1,0>:ud {A@1}
(W)     mov (4|M0) r6.4<1>:ud r85.1<2;1,0>:ud {A@1}
(W)     add (8|M0) r10.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {I@1}
(W)     add (8|M0) r93.0<1>:f r93.0<1;1,0>:f r94.0<1;1,0>:f
(W)     add (8|M0) r95.0<1>:f r95.0<1;1,0>:f r96.0<1;1,0>:f
(W)     add (8|M0) r97.0<1>:f r97.0<1;1,0>:f r98.0<1;1,0>:f
(W)     add (8|M0) r99.0<1>:f r99.0<1;1,0>:f r100.0<1;1,0>:f
(W)     add (8|M0) r101.0<1>:f r101.0<1;1,0>:f r102.0<1;1,0>:f
(W)     add (8|M0) r103.0<1>:f r103.0<1;1,0>:f r104.0<1;1,0>:f
(W)     add (8|M0) r105.0<1>:f r105.0<1;1,0>:f r106.0<1;1,0>:f
(W)     add (8|M0) r107.0<1>:f r107.0<1;1,0>:f r108.0<1;1,0>:f
(W)     mov (4|M0) r5.0<1>:ud r93.4<1;1,0>:ud {A@3}
(W)     mov (4|M0) r5.4<1>:ud r95.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r93.4<1>:ud r95.0<1;1,0>:ud {F@7}
(W)     add (8|M0) r93.0<1>:f r93.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r97.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r99.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r97.4<1>:ud r99.0<1;1,0>:ud {F@6}
(W)     add (8|M0) r97.0<1>:f r97.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r101.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r103.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r101.4<1>:ud r103.0<1;1,0>:ud {F@5}
(W)     add (8|M0) r101.0<1>:f r101.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r105.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r107.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r105.4<1>:ud r107.0<1;1,0>:ud {F@4}
(W)     add (8|M0) r105.0<1>:f r105.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r93.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r97.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r93.2<4;2,1>:ud {A@4}
(W)     mov (4|M0) r6.4<1>:ud r97.2<4;2,1>:ud {A@1}
(W)     add (8|M0) r93.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r101.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r105.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r101.2<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.4<1>:ud r105.2<4;2,1>:ud {A@1}
(W)     add (8|M0) r101.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r93.0<2;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r101.0<2;1,0>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r93.1<2;1,0>:ud {A@1}
(W)     mov (4|M0) r6.4<1>:ud r101.1<2;1,0>:ud {A@1}
(W)     add (8|M0) r11.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {I@1}
(W)     add (8|M0) r109.0<1>:f r109.0<1;1,0>:f r110.0<1;1,0>:f
(W)     add (8|M0) r111.0<1>:f r111.0<1;1,0>:f r112.0<1;1,0>:f
(W)     add (8|M0) r113.0<1>:f r113.0<1;1,0>:f r114.0<1;1,0>:f
(W)     add (8|M0) r115.0<1>:f r115.0<1;1,0>:f r116.0<1;1,0>:f
(W)     add (8|M0) r117.0<1>:f r117.0<1;1,0>:f r118.0<1;1,0>:f
(W)     add (8|M0) r119.0<1>:f r119.0<1;1,0>:f r120.0<1;1,0>:f
(W)     add (8|M0) r121.0<1>:f r121.0<1;1,0>:f r122.0<1;1,0>:f
(W)     add (8|M0) r123.0<1>:f r123.0<1;1,0>:f r124.0<1;1,0>:f
(W)     mov (4|M0) r5.0<1>:ud r109.4<1;1,0>:ud {A@3}
(W)     mov (4|M0) r5.4<1>:ud r111.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r109.4<1>:ud r111.0<1;1,0>:ud {F@7}
(W)     add (8|M0) r109.0<1>:f r109.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r113.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r115.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r113.4<1>:ud r115.0<1;1,0>:ud {F@6}
(W)     add (8|M0) r113.0<1>:f r113.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r117.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r119.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r117.4<1>:ud r119.0<1;1,0>:ud {F@5}
(W)     add (8|M0) r117.0<1>:f r117.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r121.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r123.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r121.4<1>:ud r123.0<1;1,0>:ud {F@4}
(W)     add (8|M0) r121.0<1>:f r121.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r109.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r113.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r109.2<4;2,1>:ud {A@4}
(W)     mov (4|M0) r6.4<1>:ud r113.2<4;2,1>:ud {A@1}
(W)     add (8|M0) r109.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r117.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r121.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r117.2<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.4<1>:ud r121.2<4;2,1>:ud {A@1}
(W)     add (8|M0) r117.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r109.0<2;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r117.0<2;1,0>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r109.1<2;1,0>:ud {A@1}
(W)     mov (4|M0) r6.4<1>:ud r117.1<2;1,0>:ud {A@1}
(W)     add (8|M0) r12.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {I@1}
(W)     add (8|M0) r125.0<1>:f r125.0<1;1,0>:f r126.0<1;1,0>:f
(W)     add (8|M0) r127.0<1>:f r127.0<1;1,0>:f r128.0<1;1,0>:f
(W)     add (8|M0) r129.0<1>:f r129.0<1;1,0>:f r130.0<1;1,0>:f
(W)     add (8|M0) r131.0<1>:f r131.0<1;1,0>:f r132.0<1;1,0>:f
(W)     add (8|M0) r133.0<1>:f r133.0<1;1,0>:f r134.0<1;1,0>:f
(W)     add (8|M0) r135.0<1>:f r135.0<1;1,0>:f r136.0<1;1,0>:f
(W)     add (8|M0) r137.0<1>:f r137.0<1;1,0>:f r138.0<1;1,0>:f
(W)     add (8|M0) r139.0<1>:f r139.0<1;1,0>:f r140.0<1;1,0>:f
(W)     mov (4|M0) r5.0<1>:ud r125.4<1;1,0>:ud {A@3}
(W)     mov (4|M0) r5.4<1>:ud r127.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r125.4<1>:ud r127.0<1;1,0>:ud {F@7}
(W)     add (8|M0) r125.0<1>:f r125.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r129.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r131.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r129.4<1>:ud r131.0<1;1,0>:ud {F@6}
(W)     add (8|M0) r129.0<1>:f r129.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r133.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r135.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r133.4<1>:ud r135.0<1;1,0>:ud {F@5}
(W)     add (8|M0) r133.0<1>:f r133.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r137.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r139.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r137.4<1>:ud r139.0<1;1,0>:ud {F@4}
(W)     add (8|M0) r137.0<1>:f r137.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r125.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r129.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r125.2<4;2,1>:ud {A@4}
(W)     mov (4|M0) r6.4<1>:ud r129.2<4;2,1>:ud {A@1}
(W)     add (8|M0) r125.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r133.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r137.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r133.2<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.4<1>:ud r137.2<4;2,1>:ud {A@1}
(W)     add (8|M0) r133.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r125.0<2;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r133.0<2;1,0>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r125.1<2;1,0>:ud {A@1}
(W)     mov (4|M0) r6.4<1>:ud r133.1<2;1,0>:ud {A@1}
(W)     add (8|M0) r13.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {I@1}
(W)     add (8|M0) r141.0<1>:f r141.0<1;1,0>:f r142.0<1;1,0>:f
(W)     add (8|M0) r143.0<1>:f r143.0<1;1,0>:f r144.0<1;1,0>:f
(W)     add (8|M0) r145.0<1>:f r145.0<1;1,0>:f r146.0<1;1,0>:f
(W)     add (8|M0) r147.0<1>:f r147.0<1;1,0>:f r148.0<1;1,0>:f
(W)     add (8|M0) r149.0<1>:f r149.0<1;1,0>:f r150.0<1;1,0>:f
(W)     add (8|M0) r151.0<1>:f r151.0<1;1,0>:f r152.0<1;1,0>:f
(W)     add (8|M0) r153.0<1>:f r153.0<1;1,0>:f r154.0<1;1,0>:f
(W)     add (8|M0) r155.0<1>:f r155.0<1;1,0>:f r156.0<1;1,0>:f
(W)     mov (4|M0) r5.0<1>:ud r141.4<1;1,0>:ud {A@3}
(W)     mov (4|M0) r5.4<1>:ud r143.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r141.4<1>:ud r143.0<1;1,0>:ud {F@7}
(W)     add (8|M0) r141.0<1>:f r141.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r145.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r147.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r145.4<1>:ud r147.0<1;1,0>:ud {F@6}
(W)     add (8|M0) r145.0<1>:f r145.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r149.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r151.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r149.4<1>:ud r151.0<1;1,0>:ud {F@5}
(W)     add (8|M0) r149.0<1>:f r149.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r153.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r155.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r153.4<1>:ud r155.0<1;1,0>:ud {F@4}
(W)     add (8|M0) r153.0<1>:f r153.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r141.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r145.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r141.2<4;2,1>:ud {A@4}
(W)     mov (4|M0) r6.4<1>:ud r145.2<4;2,1>:ud {A@1}
(W)     add (8|M0) r141.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r149.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r153.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r149.2<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.4<1>:ud r153.2<4;2,1>:ud {A@1}
(W)     add (8|M0) r149.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r141.0<2;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r149.0<2;1,0>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r141.1<2;1,0>:ud {A@1}
(W)     mov (4|M0) r6.4<1>:ud r149.1<2;1,0>:ud {A@1}
(W)     add (8|M0) r14.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {I@1}
(W)     add (8|M0) r157.0<1>:f r157.0<1;1,0>:f r158.0<1;1,0>:f
(W)     add (8|M0) r159.0<1>:f r159.0<1;1,0>:f r160.0<1;1,0>:f
(W)     add (8|M0) r161.0<1>:f r161.0<1;1,0>:f r162.0<1;1,0>:f
(W)     add (8|M0) r163.0<1>:f r163.0<1;1,0>:f r164.0<1;1,0>:f
(W)     add (8|M0) r165.0<1>:f r165.0<1;1,0>:f r166.0<1;1,0>:f
(W)     add (8|M0) r167.0<1>:f r167.0<1;1,0>:f r168.0<1;1,0>:f
(W)     add (8|M0) r169.0<1>:f r169.0<1;1,0>:f r170.0<1;1,0>:f
(W)     add (8|M0) r171.0<1>:f r171.0<1;1,0>:f r172.0<1;1,0>:f
(W)     mov (4|M0) r5.0<1>:ud r157.4<1;1,0>:ud {A@3}
(W)     mov (4|M0) r5.4<1>:ud r159.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r157.4<1>:ud r159.0<1;1,0>:ud {F@7}
(W)     add (8|M0) r157.0<1>:f r157.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r161.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r163.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r161.4<1>:ud r163.0<1;1,0>:ud {F@6}
(W)     add (8|M0) r161.0<1>:f r161.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r165.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r167.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r165.4<1>:ud r167.0<1;1,0>:ud {F@5}
(W)     add (8|M0) r165.0<1>:f r165.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r169.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r171.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r169.4<1>:ud r171.0<1;1,0>:ud {F@4}
(W)     add (8|M0) r169.0<1>:f r169.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r157.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r161.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r157.2<4;2,1>:ud {A@4}
(W)     mov (4|M0) r6.4<1>:ud r161.2<4;2,1>:ud {A@1}
(W)     add (8|M0) r157.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r165.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r169.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r165.2<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.4<1>:ud r169.2<4;2,1>:ud {A@1}
(W)     add (8|M0) r165.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r157.0<2;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r165.0<2;1,0>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r157.1<2;1,0>:ud {A@1}
(W)     mov (4|M0) r6.4<1>:ud r165.1<2;1,0>:ud {A@1}
(W)     add (8|M0) r15.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {I@1}
(W)     add (8|M0) r173.0<1>:f r173.0<1;1,0>:f r174.0<1;1,0>:f
(W)     add (8|M0) r175.0<1>:f r175.0<1;1,0>:f r176.0<1;1,0>:f
(W)     add (8|M0) r177.0<1>:f r177.0<1;1,0>:f r178.0<1;1,0>:f
(W)     add (8|M0) r179.0<1>:f r179.0<1;1,0>:f r180.0<1;1,0>:f
(W)     add (8|M0) r181.0<1>:f r181.0<1;1,0>:f r182.0<1;1,0>:f
(W)     add (8|M0) r183.0<1>:f r183.0<1;1,0>:f r184.0<1;1,0>:f
(W)     add (8|M0) r185.0<1>:f r185.0<1;1,0>:f r186.0<1;1,0>:f
(W)     add (8|M0) r187.0<1>:f r187.0<1;1,0>:f r188.0<1;1,0>:f
(W)     mov (4|M0) r5.0<1>:ud r173.4<1;1,0>:ud {A@3}
(W)     mov (4|M0) r5.4<1>:ud r175.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r173.4<1>:ud r175.0<1;1,0>:ud {F@7}
(W)     add (8|M0) r173.0<1>:f r173.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r177.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r179.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r177.4<1>:ud r179.0<1;1,0>:ud {F@6}
(W)     add (8|M0) r177.0<1>:f r177.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r181.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r183.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r181.4<1>:ud r183.0<1;1,0>:ud {F@5}
(W)     add (8|M0) r181.0<1>:f r181.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r185.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r187.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r185.4<1>:ud r187.0<1;1,0>:ud {F@4}
(W)     add (8|M0) r185.0<1>:f r185.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r173.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r177.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r173.2<4;2,1>:ud {A@4}
(W)     mov (4|M0) r6.4<1>:ud r177.2<4;2,1>:ud {A@1}
(W)     add (8|M0) r173.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r181.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r185.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r181.2<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.4<1>:ud r185.2<4;2,1>:ud {A@1}
(W)     add (8|M0) r181.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r173.0<2;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r181.0<2;1,0>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r173.1<2;1,0>:ud {A@1}
(W)     mov (4|M0) r6.4<1>:ud r181.1<2;1,0>:ud {A@1}
(W)     add (8|M0) r16.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {I@1}
(W)     mul (1|M0) r161.0<1>:ud r2.0<0;1,0>:ud r4.2<0;1,0>:uw
(W)     mul (1|M0) r161.1<1>:ud r2.0<0;1,0>:ud r4.3<0;1,0>:uw {I@1}
(W)     shl (1|M0) r161.1<1>:ud r161.1<0;1,0>:ud 16:w {I@1}
(W)     add (1|M0) r161.0<1>:ud r161.0<0;1,0>:ud r161.1<0;1,0>:ud {I@1}
(W)     add (1|M0) r161.0<1>:ud r161.0<0;1,0>:ud r4.0<0;1,0>:ud {I@1}
(W)     shl (1|M0) r161.2<1>:ud r161.0<0;1,0>:ud 2:w {I@1}
(W)     shr (1|M0) r161.3<1>:ud r161.0<0;1,0>:ud 30:w {I@1}
(W)     addc (1|M0) r162.0<1>:ud r161.2<0;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r163.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r163.0<1>:ud r163.0<0;1,0>:ud r161.3<0;1,0>:ud {I@1}
(W)     add (1|M0) r162.1<1>:ud r163.0<0;1,0>:ud r1.5<0;1,0>:ud {I@1}
(W)     shl (1|M0) r161.4<1>:ud r2.0<0;1,0>:ud 2:w {I@5}  // bytes from one token to the next
(W)     shr (1|M0) r161.5<1>:ud r2.0<0;1,0>:ud 30:w {I@1}
(W)     add (1|M0) r161.6<1>:d r1.6<0;1,0>:d -r4.1<0;1,0>:d {I@1}  // tokens left
(W)     add (1|M0) r161.7<1>:d r2.0<0;1,0>:d -r4.0<0;1,0>:d {I@1}  // rows left
(W)     mov (8|M0) r164.0<1>:uw 0x76543210:uv
(W)     mov (8|M0) r164.0<1>:ud r164.0<1;1,0>:uw {I@1}
(W)     shl (8|M0) r165.0<1>:ud r164.0<1;1,0>:ud 2:w {I@1}
(W)     sel (1|M0) (lt)f0.0 r163.7<1>:d r161.7<0;1,0>:d 0x8:w {I@4}
(W)     mov (2|M0) r173.0<1>:ud r162.0<1;1,0>:ud {A@3}
(W)     cmp (8|M0) (gt)f1.0 null<1>:d r161.6<0;1,0>:d 0x0:w {I@6}
(W&f1.0) cmp (8|M0) (ge)f1.0 null<1>:d r161.7<0;1,0>:d 0x8:w {I@1}
(W&f1.0) send.ugm (1|M0) null r173 r9:1 0x0 0x0204C584 {A@1,$0} // store.ugm.d32x8t.a64
(W)     cmp (8|M0) (gt)f1.0 null<1>:d r161.6<0;1,0>:d 0x0:w {I@1}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:d r161.7<0;1,0>:d 0x8:w {I@1}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:d r164.0<1;1,0>:d r163.7<0;1,0>:d {I@1}
(W)     addc (8|M0) r166.0<1>:ud r165.0<1;1,0>:ud r162.0<0;1,0>:ud {AccWrEn,I@7}
(W)     mov (8|M0) r167.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r167.0<1>:ud r167.0<1;1,0>:ud r162.1<0;1,0>:ud {I@1}
(W)     mov (4|M0) r169.0<2>:ud r166.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r169.1<2>:ud r167.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r170.0<2>:ud r166.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r170.1<2>:ud r167.4<1;1,0>:ud {I@1}
(W)     sync.nop null {$0.src}
(W&f1.0) send.ugm (8|M0) null r169 r9:1 0x0 0x04040584 {A@1,$0} // store.ugm.d32.a64
(W)     addc (1|M0) r162.0<1>:ud r162.0<0;1,0>:ud r161.4<0;1,0>:ud {AccWrEn,I@7}
(W)     mov (1|M0) r163.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r163.0<1>:ud r163.0<0;1,0>:ud r161.5<0;1,0>:ud {I@1}
(W)     add (1|M0) r162.1<1>:ud r162.1<0;1,0>:ud r163.0<0;1,0>:ud {I@1}
(W)     mov (2|M0) r174.0<1>:ud r162.0<1;1,0>:ud {I@1}
(W)     cmp (8|M0) (gt)f1.0 null<1>:d r161.6<0;1,0>:d 0x1:w {I@7}
(W&f1.0) cmp (8|M0) (ge)f1.0 null<1>:d r161.7<0;1,0>:d 0x8:w {I@1}
(W&f1.0) send.ugm (1|M0) null r174 r10:1 0x0 0x0204C584 {A@1,$1} // store.ugm.d32x8t.a64
(W)     cmp (8|M0) (gt)f1.0 null<1>:d r161.6<0;1,0>:d 0x1:w {I@1}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:d r161.7<0;1,0>:d 0x8:w {I@1}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:d r164.0<1;1,0>:d r163.7<0;1,0>:d {I@1}
(W)     addc (8|M0) r166.0<1>:ud r165.0<1;1,0>:ud r162.0<0;1,0>:ud {AccWrEn,I@7}
(W)     mov (8|M0) r167.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r167.0<1>:ud r167.0<1;1,0>:ud r162.1<0;1,0>:ud {I@1}
(W)     sync.nop null {$0.src}
(W)     mov (4|M0) r169.0<2>:ud r166.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r169.1<2>:ud r167.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r170.0<2>:ud r166.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r170.1<2>:ud r167.4<1;1,0>:ud {I@1}
(W)     sync.nop null {$1.src}
(W&f1.0) send.ugm (8|M0) null r169 r10:1 0x0 0x04040584 {A@1,$1} // store.ugm.d32.a64
(W)     addc (1|M0) r162.0<1>:ud r162.0<0;1,0>:ud r161.4<0;1,0>:ud {AccWrEn,I@7}
(W)     mov (1|M0) r163.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r163.0<1>:ud r163.0<0;1,0>:ud r161.5<0;1,0>:ud {I@1}
(W)     add (1|M0) r162.1<1>:ud r162.1<0;1,0>:ud r163.0<0;1,0>:ud {I@1}
(W)     mov (2|M0) r175.0<1>:ud r162.0<1;1,0>:ud {I@1}
(W)     cmp (8|M0) (gt)f1.0 null<1>:d r161.6<0;1,0>:d 0x2:w {I@7}
(W&f1.0) cmp (8|M0) (ge)f1.0 null<1>:d r161.7<0;1,0>:d 0x8:w {I@1}
(W&f1.0) send.ugm (1|M0) null r175 r11:1 0x0 0x0204C584 {A@1,$2} // store.ugm.d32x8t.a64
(W)     cmp (8|M0) (gt)f1.0 null<1>:d r161.6<0;1,0>:d 0x2:w {I@1}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:d r161.7<0;1,0>:d 0x8:w {I@1}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:d r164.0<1;1,0>:d r163.7<0;1,0>:d {I@1}
(W)     addc (8|M0) r166.0<1>:ud r165.0<1;1,0>:ud r162.0<0;1,0>:ud {AccWrEn,I@7}
(W)     mov (8|M0) r167.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r167.0<1>:ud r167.0<1;1,0>:ud r162.1<0;1,0>:ud {I@1}
(W)     sync.nop null {$1.src}
(W)     mov (4|M0) r169.0<2>:ud r166.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r169.1<2>:ud r167.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r170.0<2>:ud r166.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r170.1<2>:ud r167.4<1;1,0>:ud {I@1}
(W)     sync.nop null {$2.src}
(W&f1.0) send.ugm (8|M0) null r169 r11:1 0x0 0x04040584 {A@1,$2} // store.ugm.d32.a64
(W)     addc (1|M0) r162.0<1>:ud r162.0<0;1,0>:ud r161.4<0;1,0>:ud {AccWrEn,I@7}
(W)     mov (1|M0) r163.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r163.0<1>:ud r163.0<0;1,0>:ud r161.5<0;1,0>:ud {I@1}
(W)     add (1|M0) r162.1<1>:ud r162.1<0;1,0>:ud r163.0<0;1,0>:ud {I@1}
(W)     mov (2|M0) r176.0<1>:ud r162.0<1;1,0>:ud {I@1}
(W)     cmp (8|M0) (gt)f1.0 null<1>:d r161.6<0;1,0>:d 0x3:w {I@7}
(W&f1.0) cmp (8|M0) (ge)f1.0 null<1>:d r161.7<0;1,0>:d 0x8:w {I@1}
(W&f1.0) send.ugm (1|M0) null r176 r12:1 0x0 0x0204C584 {A@1,$3} // store.ugm.d32x8t.a64
(W)     cmp (8|M0) (gt)f1.0 null<1>:d r161.6<0;1,0>:d 0x3:w {I@1}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:d r161.7<0;1,0>:d 0x8:w {I@1}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:d r164.0<1;1,0>:d r163.7<0;1,0>:d {I@1}
(W)     addc (8|M0) r166.0<1>:ud r165.0<1;1,0>:ud r162.0<0;1,0>:ud {AccWrEn,I@7}
(W)     mov (8|M0) r167.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r167.0<1>:ud r167.0<1;1,0>:ud r162.1<0;1,0>:ud {I@1}
(W)     sync.nop null {$2.src}
(W)     mov (4|M0) r169.0<2>:ud r166.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r169.1<2>:ud r167.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r170.0<2>:ud r166.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r170.1<2>:ud r167.4<1;1,0>:ud {I@1}
(W)     sync.nop null {$3.src}
(W&f1.0) send.ugm (8|M0) null r169 r12:1 0x0 0x04040584 {A@1,$3} // store.ugm.d32.a64
(W)     addc (1|M0) r162.0<1>:ud r162.0<0;1,0>:ud r161.4<0;1,0>:ud {AccWrEn,I@7}
(W)     mov (1|M0) r163.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r163.0<1>:ud r163.0<0;1,0>:ud r161.5<0;1,0>:ud {I@1}
(W)     add (1|M0) r162.1<1>:ud r162.1<0;1,0>:ud r163.0<0;1,0>:ud {I@1}
(W)     mov (2|M0) r177.0<1>:ud r162.0<1;1,0>:ud {I@1}
(W)     cmp (8|M0) (gt)f1.0 null<1>:d r161.6<0;1,0>:d 0x4:w {I@7}
(W&f1.0) cmp (8|M0) (ge)f1.0 null<1>:d r161.7<0;1,0>:d 0x8:w {I@1}
(W&f1.0) send.ugm (1|M0) null r177 r13:1 0x0 0x0204C584 {A@1,$4} // store.ugm.d32x8t.a64
(W)     cmp (8|M0) (gt)f1.0 null<1>:d r161.6<0;1,0>:d 0x4:w {I@1}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:d r161.7<0;1,0>:d 0x8:w {I@1}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:d r164.0<1;1,0>:d r163.7<0;1,0>:d {I@1}
(W)     addc (8|M0) r166.0<1>:ud r165.0<1;1,0>:ud r162.0<0;1,0>:ud {AccWrEn,I@7}
(W)     mov (8|M0) r167.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r167.0<1>:ud r167.0<1;1,0>:ud r162.1<0;1,0>:ud {I@1}
(W)     sync.nop null {$3.src}
(W)     mov (4|M0) r169.0<2>:ud r166.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r169.1<2>:ud r167.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r170.0<2>:ud r166.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r170.1<2>:ud r167.4<1;1,0>:ud {I@1}
(W)     sync.nop null {$4.src}
(W&f1.0) send.ugm (8|M0) null r169 r13:1 0x0 0x04040584 {A@1,$4} // store.ugm.d32.a64
(W)     addc (1|M0) r162.0<1>:ud r162.0<0;1,0>:ud r161.4<0;1,0>:ud {AccWrEn,I@7}
(W)     mov (1|M0) r163.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r163.0<1>:ud r163.0<0;1,0>:ud r161.5<0;1,0>:ud {I@1}
(W)     add (1|M0) r162.1<1>:ud r162.1<0;1,0>:ud r163.0<0;1,0>:ud {I@1}
(W)     mov (2|M0) r178.0<1>:ud r162.0<1;1,0>:ud {I@1}
(W)     cmp (8|M0) (gt)f1.0 null<1>:d r161.6<0;1,0>:d 0x5:w {I@7}
(W&f1.0) cmp (8|M0) (ge)f1.0 null<1>:d r161.7<0;1,0>:d 0x8:w {I@1}
(W&f1.0) send.ugm (1|M0) null r178 r14:1 0x0 0x0204C584 {A@1,$5} // store.ugm.d32x8t.a64
(W)     cmp (8|M0) (gt)f1.0 null<1>:d r161.6<0;1,0>:d 0x5:w {I@1}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:d r161.7<0;1,0>:d 0x8:w {I@1}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:d r164.0<1;1,0>:d r163.7<0;1,0>:d {I@1}
(W)     addc (8|M0) r166.0<1>:ud r165.0<1;1,0>:ud r162.0<0;1,0>:ud {AccWrEn,I@7}
(W)     mov (8|M0) r167.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r167.0<1>:ud r167.0<1;1,0>:ud r162.1<0;1,0>:ud {I@1}
(W)     sync.nop null {$4.src}
(W)     mov (4|M0) r169.0<2>:ud r166.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r169.1<2>:ud r167.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r170.0<2>:ud r166.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r170.1<2>:ud r167.4<1;1,0>:ud {I@1}
(W)     sync.nop null {$5.src}
(W&f1.0) send.ugm (8|M0) null r169 r14:1 0x0 0x04040584 {A@1,$5} // store.ugm.d32.a64
(W)     addc (1|M0) r162.0<1>:ud r162.0<0;1,0>:ud r161.4<0;1,0>:ud {AccWrEn,I@7}
(W)     mov (1|M0) r163.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r163.0<1>:ud r163.0<0;1,0>:ud r161.5<0;1,0>:ud {I@1}
(W)     add (1|M0) r162.1<1>:ud r162.1<0;1,0>:ud r163.0<0;1,0>:ud {I@1}
(W)     mov (2|M0) r179.0<1>:ud r162.0<1;1,0>:ud {I@1}
(W)     cmp (8|M0) (gt)f1.0 null<1>:d r161.6<0;1,0>:d 0x6:w {I@7}
(W&f1.0) cmp (8|M0) (ge)f1.0 null<1>:d r161.7<0;1,0>:d 0x8:w {I@1}
(W&f1.0) send.ugm (1|M0) null r179 r15:1 0x0 0x0204C584 {A@1,$6} // store.ugm.d32x8t.a64
(W)     cmp (8|M0) (gt)f1.0 null<1>:d r161.6<0;1,0>:d 0x6:w {I@1}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:d r161.7<0;1,0>:d 0x8:w {I@1}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:d r164.0<1;1,0>:d r163.7<0;1,0>:d {I@1}
(W)     addc (8|M0) r166.0<1>:ud r165.0<1;1,0>:ud r162.0<0;1,0>:ud {AccWrEn,I@7}
(W)     mov (8|M0) r167.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r167.0<1>:ud r167.0<1;1,0>:ud r162.1<0;1,0>:ud {I@1}
(W)     sync.nop null {$5.src}
(W)     mov (4|M0) r169.0<2>:ud r166.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r169.1<2>:ud r167.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r170.0<2>:ud r166.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r170.1<2>:ud r167.4<1;1,0>:ud {I@1}
(W)     sync.nop null {$6.src}
(W&f1.0) send.ugm (8|M0) null r169 r15:1 0x0 0x04040584 {A@1,$6} // store.ugm.d32.a64
(W)     addc (1|M0) r162.0<1>:ud r162.0<0;1,0>:ud r161.4<0;1,0>:ud {AccWrEn,I@7}
(W)     mov (1|M0) r163.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r163.0<1>:ud r163.0<0;1,0>:ud r161.5<0;1,0>:ud {I@1}
(W)     add (1|M0) r162.1<1>:ud r162.1<0;1,0>:ud r163.0<0;1,0>:ud {I@1}
(W)     mov (2|M0) r180.0<1>:ud r162.0<1;1,0>:ud {I@1}
(W)     cmp (8|M0) (gt)f1.0 null<1>:d r161.6<0;1,0>:d 0x7:w {I@7}
(W&f1.0) cmp (8|M0) (ge)f1.0 null<1>:d r161.7<0;1,0>:d 0x8:w {I@1}
(W&f1.0) send.ugm (1|M0) null r180 r16:1 0x0 0x0204C584 {A@1,$7} // store.ugm.d32x8t.a64
(W)     cmp (8|M0) (gt)f1.0 null<1>:d r161.6<0;1,0>:d 0x7:w {I@1}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:d r161.7<0;1,0>:d 0x8:w {I@1}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:d r164.0<1;1,0>:d r163.7<0;1,0>:d {I@1}
(W)     addc (8|M0) r166.0<1>:ud r165.0<1;1,0>:ud r162.0<0;1,0>:ud {AccWrEn,I@7}
(W)     mov (8|M0) r167.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r167.0<1>:ud r167.0<1;1,0>:ud r162.1<0;1,0>:ud {I@1}
(W)     sync.nop null {$6.src}
(W)     mov (4|M0) r169.0<2>:ud r166.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r169.1<2>:ud r167.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r170.0<2>:ud r166.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r170.1<2>:ud r167.4<1;1,0>:ud {I@1}
(W)     sync.nop null {$7.src}
(W&f1.0) send.ugm (8|M0) null r169 r16:1 0x0 0x04040584 {A@1,$7} // store.ugm.d32.a64
LEnd:
(W)     sync.nop null {A@1}
        sync.allwr                           null
(W)     mov (8|M0) r240.0<1>:ud r0.0<1;1,0>:ud
(W)     send.gtwy (1|M0) null r240 null:0 0x0 0x02000010 {EOT,A@1} // end of thread
L16648:
(W)     mov (16|M0)              null<1>:ud    0xECBF922A:ud                             
(W)     mov (16|M0)              null<1>:ud    0x2B104B4E:ud                             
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
