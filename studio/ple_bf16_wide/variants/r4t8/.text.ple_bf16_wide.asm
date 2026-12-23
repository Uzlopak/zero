// 4 rows by 8 tokens a thread.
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
(W)     and (1|M0) r4.0<1>:ud r3.1<0;1,0>:ud 0x3:ud {I@1}
(W)     shr (1|M0) r4.1<1>:ud r3.1<0;1,0>:ud 2:w {I@1}
(W)     shl (1|M0) r4.0<1>:ud r4.0<0;1,0>:ud 2:w {I@1}
(W)     shl (1|M0) r4.1<1>:ud r4.1<0;1,0>:ud 3:w {I@1}
(W)     shl (1|M0) r3.2<1>:ud r0.6<0;1,0>:ud 4:w {I@5}
(W)     shl (1|M0) r3.3<1>:ud r0.1<0;1,0>:ud 4:w {I@1}
(W)     add (1|M0) r4.0<1>:ud r4.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}  // first row
(W)     add (1|M0) r4.1<1>:ud r4.1<0;1,0>:ud r3.3<0;1,0>:ud {I@1}  // first token
(W)     mov (8|M0) r45.0<1>:uw 0x76543210:uv
(W)     mov (8|M0) r46.0<1>:ud r45.0<1;1,0>:uw {I@1}
(W)     add (8|M0) r47.0<1>:ud r46.0<1;1,0>:ud r4.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r48.0<1>:ud r2.0<0;1,0>:ud -1:w
(W)     sel (8|M0) (lt)f0.0 r47.0<1>:ud r47.0<1;1,0>:ud r48.0<0;1,0>:ud {I@1}
(W)     mul (8|M0) r47.0<1>:ud r47.0<1;1,0>:ud r1.14<0;1,0>:uw {I@1}
(W)     shl (8|M0) r49.0<1>:ud r47.0<1;1,0>:ud 1:w {I@1}
(W)     shr (8|M0) r50.0<1>:ud r47.0<1;1,0>:ud 31:w {I@2}
(W)     addc (8|M0) r51.0<1>:ud r49.0<1;1,0>:ud r1.2<0;1,0>:ud {AccWrEn,I@2}
(W)     mov (8|M0) r52.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r52.0<1>:ud r52.0<1;1,0>:ud r50.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r52.0<1>:ud r52.0<1;1,0>:ud r1.3<0;1,0>:ud {I@1}
(W)     mov (1|M0) r5.0<1>:ud r51.0<0;1,0>:ud {I@4}
(W)     mov (1|M0) r5.1<1>:ud r52.0<0;1,0>:ud {I@1}
(W)     mov (1|M0) r6.0<1>:ud r51.1<0;1,0>:ud {I@6}
(W)     mov (1|M0) r6.1<1>:ud r52.1<0;1,0>:ud {I@1}
(W)     mov (1|M0) r7.0<1>:ud r51.2<0;1,0>:ud {I@7}
(W)     mov (1|M0) r7.1<1>:ud r52.2<0;1,0>:ud {I@1}
(W)     mov (1|M0) r8.0<1>:ud r51.3<0;1,0>:ud {I@7}
(W)     mov (1|M0) r8.1<1>:ud r52.3<0;1,0>:ud {I@1}
(W)     add (8|M0) r47.0<1>:ud r46.0<1;1,0>:ud r4.1<0;1,0>:ud {I@7}
(W)     add (1|M0) r48.0<1>:ud r1.6<0;1,0>:ud -1:w {I@7}
(W)     sel (8|M0) (lt)f0.0 r47.0<1>:ud r47.0<1;1,0>:ud r48.0<0;1,0>:ud {I@1}
(W)     mul (8|M0) r47.0<1>:ud r47.0<1;1,0>:ud r1.14<0;1,0>:uw {I@1}
(W)     shl (8|M0) r49.0<1>:ud r47.0<1;1,0>:ud 2:w {I@1}
(W)     shr (8|M0) r50.0<1>:ud r47.0<1;1,0>:ud 30:w {I@2}
(W)     addc (8|M0) r51.0<1>:ud r49.0<1;1,0>:ud r1.0<0;1,0>:ud {AccWrEn,I@2}
(W)     mov (8|M0) r52.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r52.0<1>:ud r52.0<1;1,0>:ud r50.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r52.0<1>:ud r52.0<1;1,0>:ud r1.1<0;1,0>:ud {I@1}
(W)     mov (1|M0) r9.0<1>:ud r51.0<0;1,0>:ud {I@4}
(W)     mov (1|M0) r9.1<1>:ud r52.0<0;1,0>:ud {I@1}
(W)     mov (1|M0) r10.0<1>:ud r51.1<0;1,0>:ud {I@6}
(W)     mov (1|M0) r10.1<1>:ud r52.1<0;1,0>:ud {I@1}
(W)     mov (1|M0) r11.0<1>:ud r51.2<0;1,0>:ud {I@7}
(W)     mov (1|M0) r11.1<1>:ud r52.2<0;1,0>:ud {I@1}
(W)     mov (1|M0) r12.0<1>:ud r51.3<0;1,0>:ud {I@7}
(W)     mov (1|M0) r12.1<1>:ud r52.3<0;1,0>:ud {I@1}
(W)     mov (1|M0) r13.0<1>:ud r51.4<0;1,0>:ud {I@7}
(W)     mov (1|M0) r13.1<1>:ud r52.4<0;1,0>:ud {I@1}
(W)     mov (1|M0) r14.0<1>:ud r51.5<0;1,0>:ud {I@7}
(W)     mov (1|M0) r14.1<1>:ud r52.5<0;1,0>:ud {I@1}
(W)     mov (1|M0) r15.0<1>:ud r51.6<0;1,0>:ud {I@7}
(W)     mov (1|M0) r15.1<1>:ud r52.6<0;1,0>:ud {I@1}
(W)     mov (1|M0) r16.0<1>:ud r51.7<0;1,0>:ud {I@7}
(W)     mov (1|M0) r16.1<1>:ud r52.7<0;1,0>:ud {I@1}
(W)     mov (16|M0) r45.0<1>:f 0x0:f {I@7}
(W)     mov (16|M0) r47.0<1>:f 0x0:f {I@7}
(W)     mov (16|M0) r49.0<1>:f 0x0:f {I@7}
(W)     mov (16|M0) r51.0<1>:f 0x0:f {I@1}
(W)     mov (16|M0) r53.0<1>:f 0x0:f
(W)     mov (16|M0) r55.0<1>:f 0x0:f
(W)     mov (16|M0) r57.0<1>:f 0x0:f
(W)     mov (16|M0) r59.0<1>:f 0x0:f
(W)     mov (16|M0) r61.0<1>:f 0x0:f
(W)     mov (16|M0) r63.0<1>:f 0x0:f
(W)     mov (16|M0) r65.0<1>:f 0x0:f
(W)     mov (16|M0) r67.0<1>:f 0x0:f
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
(W)     mov (8|M0) r17.0<1>:ud 0x0:ud
(W)     mov (8|M0) r18.0<1>:ud 0x0:ud
(W)     mov (8|M0) r19.0<1>:ud 0x0:ud
(W)     mov (8|M0) r20.0<1>:ud 0x0:ud
(W)     mov (8|M0) r21.0<1>:ud 0x0:ud
(W)     mov (8|M0) r22.0<1>:ud 0x0:ud
(W)     mov (8|M0) r23.0<1>:ud 0x0:ud
(W)     mov (8|M0) r24.0<1>:ud 0x0:ud
(W)     shr (1|M0) r3.4<1>:ud r1.7<0;1,0>:ud 4:w  // steps of 16 values
(W)     send.ugm (1|M0) r41 r5 null:0 0x0 0x0210C580 {$0} // load.ugm.d32x8t.a64: weights 0
(W)     send.ugm (1|M0) r42 r6 null:0 0x0 0x0210C580 {$1} // load.ugm.d32x8t.a64: weights 1
(W)     send.ugm (1|M0) r43 r7 null:0 0x0 0x0210C580 {$2} // load.ugm.d32x8t.a64: weights 2
(W)     send.ugm (1|M0) r44 r8 null:0 0x0 0x0210C580 {$3} // load.ugm.d32x8t.a64: weights 3
(W)     send.ugm (1|M0) r25 r9 null:0 0x0 0x0220D580 {$4} // load.ugm.d32x16t.a64: values 0
(W)     send.ugm (1|M0) r27 r10 null:0 0x0 0x0220D580 {$5} // load.ugm.d32x16t.a64: values 1
(W)     send.ugm (1|M0) r29 r11 null:0 0x0 0x0220D580 {$6} // load.ugm.d32x16t.a64: values 2
(W)     send.ugm (1|M0) r31 r12 null:0 0x0 0x0220D580 {$7} // load.ugm.d32x16t.a64: values 3
(W)     send.ugm (1|M0) r33 r13 null:0 0x0 0x0220D580 {$8} // load.ugm.d32x16t.a64: values 4
(W)     send.ugm (1|M0) r35 r14 null:0 0x0 0x0220D580 {$9} // load.ugm.d32x16t.a64: values 5
(W)     send.ugm (1|M0) r37 r15 null:0 0x0 0x0220D580 {$10} // load.ugm.d32x16t.a64: values 6
(W)     send.ugm (1|M0) r39 r16 null:0 0x0 0x0220D580 {$11} // load.ugm.d32x16t.a64: values 7
(W)     add (1|M0) r3.4<1>:d r3.4<0;1,0>:d -1:w {I@1}
(W)     cmp (8|M0) (eq)f0.0 null<1>:ud r3.4<0;1,0>:ud 0x0:ud {I@1}
(W&f0.0) jmpi LLast {I@1}
LLoop:
(W)     sync.nop null {A@1}
(W)     sync.nop null {$0.dst}
(W)     mov (8|M0) r17.1<2>:uw r41.0<1;1,0>:uw
(W)     mov (8|M0) r18.1<2>:uw r41.8<1;1,0>:uw
(W)     sync.nop null {$0.src}
(W)     addc (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud 0x20:ud {AccWrEn}
(W)     mov (1|M0) r3.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r5.1<1>:ud r5.1<0;1,0>:ud r3.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r41 r5 null:0 0x0 0x0210C580 {A@1,$0} // load.ugm.d32x8t.a64: weights 0
(W)     sync.nop null {$1.dst}
(W)     mov (8|M0) r19.1<2>:uw r42.0<1;1,0>:uw
(W)     mov (8|M0) r20.1<2>:uw r42.8<1;1,0>:uw
(W)     sync.nop null {$1.src}
(W)     addc (1|M0) r6.0<1>:ud r6.0<0;1,0>:ud 0x20:ud {AccWrEn,I@5}
(W)     mov (1|M0) r3.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r6.1<1>:ud r6.1<0;1,0>:ud r3.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r42 r6 null:0 0x0 0x0210C580 {A@1,$1} // load.ugm.d32x8t.a64: weights 1
(W)     sync.nop null {$2.dst}
(W)     mov (8|M0) r21.1<2>:uw r43.0<1;1,0>:uw
(W)     mov (8|M0) r22.1<2>:uw r43.8<1;1,0>:uw
(W)     sync.nop null {$2.src}
(W)     addc (1|M0) r7.0<1>:ud r7.0<0;1,0>:ud 0x20:ud {AccWrEn,I@5}
(W)     mov (1|M0) r3.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r7.1<1>:ud r7.1<0;1,0>:ud r3.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r43 r7 null:0 0x0 0x0210C580 {A@1,$2} // load.ugm.d32x8t.a64: weights 2
(W)     sync.nop null {$3.dst}
(W)     mov (8|M0) r23.1<2>:uw r44.0<1;1,0>:uw
(W)     mov (8|M0) r24.1<2>:uw r44.8<1;1,0>:uw
(W)     sync.nop null {$3.src}
(W)     addc (1|M0) r8.0<1>:ud r8.0<0;1,0>:ud 0x20:ud {AccWrEn,I@5}
(W)     mov (1|M0) r3.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r8.1<1>:ud r8.1<0;1,0>:ud r3.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r44 r8 null:0 0x0 0x0210C580 {A@1,$3} // load.ugm.d32x8t.a64: weights 3
(W)     sync.nop null {$4.dst}
(W)     mad (16|M0) r45.0<1>:f r45.0<1;0>:f r25.0<1;0>:f r17.0<1>:f {I@7}
(W)     mad (16|M0) r47.0<1>:f r47.0<1;0>:f r25.0<1;0>:f r19.0<1>:f {I@7}
(W)     mad (16|M0) r49.0<1>:f r49.0<1;0>:f r25.0<1;0>:f r21.0<1>:f {I@7}
(W)     mad (16|M0) r51.0<1>:f r51.0<1;0>:f r25.0<1;0>:f r23.0<1>:f {I@4}
(W)     sync.nop null {$4.src}
(W)     addc (1|M0) r9.0<1>:ud r9.0<0;1,0>:ud 0x40:ud {AccWrEn,I@3}
(W)     mov (1|M0) r3.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r9.1<1>:ud r9.1<0;1,0>:ud r3.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r25 r9 null:0 0x0 0x0220D580 {A@1,$4} // load.ugm.d32x16t.a64: values 0
(W)     sync.nop null {$5.dst}
(W)     mad (16|M0) r53.0<1>:f r53.0<1;0>:f r27.0<1;0>:f r17.0<1>:f {I@7}
(W)     mad (16|M0) r55.0<1>:f r55.0<1;0>:f r27.0<1;0>:f r19.0<1>:f {I@7}
(W)     mad (16|M0) r57.0<1>:f r57.0<1;0>:f r27.0<1;0>:f r21.0<1>:f {I@7}
(W)     mad (16|M0) r59.0<1>:f r59.0<1;0>:f r27.0<1;0>:f r23.0<1>:f {I@7}
(W)     sync.nop null {$5.src}
(W)     addc (1|M0) r10.0<1>:ud r10.0<0;1,0>:ud 0x40:ud {AccWrEn,I@3}
(W)     mov (1|M0) r3.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r10.1<1>:ud r10.1<0;1,0>:ud r3.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r27 r10 null:0 0x0 0x0220D580 {A@1,$5} // load.ugm.d32x16t.a64: values 1
(W)     sync.nop null {$6.dst}
(W)     mad (16|M0) r61.0<1>:f r61.0<1;0>:f r29.0<1;0>:f r17.0<1>:f {I@7}
(W)     mad (16|M0) r63.0<1>:f r63.0<1;0>:f r29.0<1;0>:f r19.0<1>:f {I@7}
(W)     mad (16|M0) r65.0<1>:f r65.0<1;0>:f r29.0<1;0>:f r21.0<1>:f {I@7}
(W)     mad (16|M0) r67.0<1>:f r67.0<1;0>:f r29.0<1;0>:f r23.0<1>:f {I@7}
(W)     sync.nop null {$6.src}
(W)     addc (1|M0) r11.0<1>:ud r11.0<0;1,0>:ud 0x40:ud {AccWrEn,I@3}
(W)     mov (1|M0) r3.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r11.1<1>:ud r11.1<0;1,0>:ud r3.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r29 r11 null:0 0x0 0x0220D580 {A@1,$6} // load.ugm.d32x16t.a64: values 2
(W)     sync.nop null {$7.dst}
(W)     mad (16|M0) r69.0<1>:f r69.0<1;0>:f r31.0<1;0>:f r17.0<1>:f {I@7}
(W)     mad (16|M0) r71.0<1>:f r71.0<1;0>:f r31.0<1;0>:f r19.0<1>:f {I@7}
(W)     mad (16|M0) r73.0<1>:f r73.0<1;0>:f r31.0<1;0>:f r21.0<1>:f {I@7}
(W)     mad (16|M0) r75.0<1>:f r75.0<1;0>:f r31.0<1;0>:f r23.0<1>:f {I@7}
(W)     sync.nop null {$7.src}
(W)     addc (1|M0) r12.0<1>:ud r12.0<0;1,0>:ud 0x40:ud {AccWrEn,I@3}
(W)     mov (1|M0) r3.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r12.1<1>:ud r12.1<0;1,0>:ud r3.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r31 r12 null:0 0x0 0x0220D580 {A@1,$7} // load.ugm.d32x16t.a64: values 3
(W)     sync.nop null {$8.dst}
(W)     mad (16|M0) r77.0<1>:f r77.0<1;0>:f r33.0<1;0>:f r17.0<1>:f
(W)     mad (16|M0) r79.0<1>:f r79.0<1;0>:f r33.0<1;0>:f r19.0<1>:f
(W)     mad (16|M0) r81.0<1>:f r81.0<1;0>:f r33.0<1;0>:f r21.0<1>:f {I@7}
(W)     mad (16|M0) r83.0<1>:f r83.0<1;0>:f r33.0<1;0>:f r23.0<1>:f {I@7}
(W)     sync.nop null {$8.src}
(W)     addc (1|M0) r13.0<1>:ud r13.0<0;1,0>:ud 0x40:ud {AccWrEn,I@3}
(W)     mov (1|M0) r3.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r13.1<1>:ud r13.1<0;1,0>:ud r3.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r33 r13 null:0 0x0 0x0220D580 {A@1,$8} // load.ugm.d32x16t.a64: values 4
(W)     sync.nop null {$9.dst}
(W)     mad (16|M0) r85.0<1>:f r85.0<1;0>:f r35.0<1;0>:f r17.0<1>:f
(W)     mad (16|M0) r87.0<1>:f r87.0<1;0>:f r35.0<1;0>:f r19.0<1>:f
(W)     mad (16|M0) r89.0<1>:f r89.0<1;0>:f r35.0<1;0>:f r21.0<1>:f
(W)     mad (16|M0) r91.0<1>:f r91.0<1;0>:f r35.0<1;0>:f r23.0<1>:f
(W)     sync.nop null {$9.src}
(W)     addc (1|M0) r14.0<1>:ud r14.0<0;1,0>:ud 0x40:ud {AccWrEn,I@3}
(W)     mov (1|M0) r3.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r14.1<1>:ud r14.1<0;1,0>:ud r3.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r35 r14 null:0 0x0 0x0220D580 {A@1,$9} // load.ugm.d32x16t.a64: values 5
(W)     sync.nop null {$10.dst}
(W)     mad (16|M0) r93.0<1>:f r93.0<1;0>:f r37.0<1;0>:f r17.0<1>:f
(W)     mad (16|M0) r95.0<1>:f r95.0<1;0>:f r37.0<1;0>:f r19.0<1>:f
(W)     mad (16|M0) r97.0<1>:f r97.0<1;0>:f r37.0<1;0>:f r21.0<1>:f
(W)     mad (16|M0) r99.0<1>:f r99.0<1;0>:f r37.0<1;0>:f r23.0<1>:f
(W)     sync.nop null {$10.src}
(W)     addc (1|M0) r15.0<1>:ud r15.0<0;1,0>:ud 0x40:ud {AccWrEn,I@3}
(W)     mov (1|M0) r3.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r15.1<1>:ud r15.1<0;1,0>:ud r3.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r37 r15 null:0 0x0 0x0220D580 {A@1,$10} // load.ugm.d32x16t.a64: values 6
(W)     sync.nop null {$11.dst}
(W)     mad (16|M0) r101.0<1>:f r101.0<1;0>:f r39.0<1;0>:f r17.0<1>:f
(W)     mad (16|M0) r103.0<1>:f r103.0<1;0>:f r39.0<1;0>:f r19.0<1>:f
(W)     mad (16|M0) r105.0<1>:f r105.0<1;0>:f r39.0<1;0>:f r21.0<1>:f
(W)     mad (16|M0) r107.0<1>:f r107.0<1;0>:f r39.0<1;0>:f r23.0<1>:f
(W)     sync.nop null {$11.src}
(W)     addc (1|M0) r16.0<1>:ud r16.0<0;1,0>:ud 0x40:ud {AccWrEn,I@3}
(W)     mov (1|M0) r3.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r16.1<1>:ud r16.1<0;1,0>:ud r3.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r39 r16 null:0 0x0 0x0220D580 {A@1,$11} // load.ugm.d32x16t.a64: values 7
(W)     add (1|M0) r3.4<1>:d r3.4<0;1,0>:d -1:w
(W)     cmp (8|M0) (ne)f0.0 null<1>:ud r3.4<0;1,0>:ud 0x0:ud {I@1}
(W&f0.0) jmpi LLoop {I@1}
LLast:
(W)     sync.nop null {A@1}
(W)     sync.nop null {$0.dst}
(W)     mov (8|M0) r17.1<2>:uw r41.0<1;1,0>:uw
(W)     mov (8|M0) r18.1<2>:uw r41.8<1;1,0>:uw
(W)     sync.nop null {$1.dst}
(W)     mov (8|M0) r19.1<2>:uw r42.0<1;1,0>:uw
(W)     mov (8|M0) r20.1<2>:uw r42.8<1;1,0>:uw
(W)     sync.nop null {$2.dst}
(W)     mov (8|M0) r21.1<2>:uw r43.0<1;1,0>:uw
(W)     mov (8|M0) r22.1<2>:uw r43.8<1;1,0>:uw
(W)     sync.nop null {$3.dst}
(W)     mov (8|M0) r23.1<2>:uw r44.0<1;1,0>:uw
(W)     mov (8|M0) r24.1<2>:uw r44.8<1;1,0>:uw
(W)     sync.nop null {$4.dst}
(W)     mad (16|M0) r45.0<1>:f r45.0<1;0>:f r25.0<1;0>:f r17.0<1>:f {I@7}
(W)     mad (16|M0) r47.0<1>:f r47.0<1;0>:f r25.0<1;0>:f r19.0<1>:f {I@5}
(W)     mad (16|M0) r49.0<1>:f r49.0<1;0>:f r25.0<1;0>:f r21.0<1>:f {I@3}
(W)     mad (16|M0) r51.0<1>:f r51.0<1;0>:f r25.0<1;0>:f r23.0<1>:f {I@1}
(W)     sync.nop null {$5.dst}
(W)     mad (16|M0) r53.0<1>:f r53.0<1;0>:f r27.0<1;0>:f r17.0<1>:f {I@7}
(W)     mad (16|M0) r55.0<1>:f r55.0<1;0>:f r27.0<1;0>:f r19.0<1>:f {I@5}
(W)     mad (16|M0) r57.0<1>:f r57.0<1;0>:f r27.0<1;0>:f r21.0<1>:f {I@3}
(W)     mad (16|M0) r59.0<1>:f r59.0<1;0>:f r27.0<1;0>:f r23.0<1>:f {I@1}
(W)     sync.nop null {$6.dst}
(W)     mad (16|M0) r61.0<1>:f r61.0<1;0>:f r29.0<1;0>:f r17.0<1>:f {I@7}
(W)     mad (16|M0) r63.0<1>:f r63.0<1;0>:f r29.0<1;0>:f r19.0<1>:f {I@5}
(W)     mad (16|M0) r65.0<1>:f r65.0<1;0>:f r29.0<1;0>:f r21.0<1>:f {I@3}
(W)     mad (16|M0) r67.0<1>:f r67.0<1;0>:f r29.0<1;0>:f r23.0<1>:f {I@1}
(W)     sync.nop null {$7.dst}
(W)     mad (16|M0) r69.0<1>:f r69.0<1;0>:f r31.0<1;0>:f r17.0<1>:f {I@7}
(W)     mad (16|M0) r71.0<1>:f r71.0<1;0>:f r31.0<1;0>:f r19.0<1>:f {I@5}
(W)     mad (16|M0) r73.0<1>:f r73.0<1;0>:f r31.0<1;0>:f r21.0<1>:f {I@3}
(W)     mad (16|M0) r75.0<1>:f r75.0<1;0>:f r31.0<1;0>:f r23.0<1>:f {I@1}
(W)     sync.nop null {$8.dst}
(W)     mad (16|M0) r77.0<1>:f r77.0<1;0>:f r33.0<1;0>:f r17.0<1>:f {I@7}
(W)     mad (16|M0) r79.0<1>:f r79.0<1;0>:f r33.0<1;0>:f r19.0<1>:f {I@5}
(W)     mad (16|M0) r81.0<1>:f r81.0<1;0>:f r33.0<1;0>:f r21.0<1>:f {I@3}
(W)     mad (16|M0) r83.0<1>:f r83.0<1;0>:f r33.0<1;0>:f r23.0<1>:f {I@1}
(W)     sync.nop null {$9.dst}
(W)     mad (16|M0) r85.0<1>:f r85.0<1;0>:f r35.0<1;0>:f r17.0<1>:f {I@7}
(W)     mad (16|M0) r87.0<1>:f r87.0<1;0>:f r35.0<1;0>:f r19.0<1>:f {I@5}
(W)     mad (16|M0) r89.0<1>:f r89.0<1;0>:f r35.0<1;0>:f r21.0<1>:f {I@3}
(W)     mad (16|M0) r91.0<1>:f r91.0<1;0>:f r35.0<1;0>:f r23.0<1>:f {I@1}
(W)     sync.nop null {$10.dst}
(W)     mad (16|M0) r93.0<1>:f r93.0<1;0>:f r37.0<1;0>:f r17.0<1>:f {I@7}
(W)     mad (16|M0) r95.0<1>:f r95.0<1;0>:f r37.0<1;0>:f r19.0<1>:f {I@5}
(W)     mad (16|M0) r97.0<1>:f r97.0<1;0>:f r37.0<1;0>:f r21.0<1>:f {I@3}
(W)     mad (16|M0) r99.0<1>:f r99.0<1;0>:f r37.0<1;0>:f r23.0<1>:f {I@1}
(W)     sync.nop null {$11.dst}
(W)     mad (16|M0) r101.0<1>:f r101.0<1;0>:f r39.0<1;0>:f r17.0<1>:f {I@7}
(W)     mad (16|M0) r103.0<1>:f r103.0<1;0>:f r39.0<1;0>:f r19.0<1>:f {I@5}
(W)     mad (16|M0) r105.0<1>:f r105.0<1;0>:f r39.0<1;0>:f r21.0<1>:f {I@3}
(W)     mad (16|M0) r107.0<1>:f r107.0<1;0>:f r39.0<1;0>:f r23.0<1>:f {I@1}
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
(W)     add (8|M0) r45.0<1>:f r45.0<1;1,0>:f r46.0<1;1,0>:f {F@7}
(W)     add (8|M0) r47.0<1>:f r47.0<1;1,0>:f r48.0<1;1,0>:f {F@7}
(W)     add (8|M0) r49.0<1>:f r49.0<1;1,0>:f r50.0<1;1,0>:f {F@7}
(W)     add (8|M0) r51.0<1>:f r51.0<1;1,0>:f r52.0<1;1,0>:f {F@7}
(W)     add (8|M0) r53.0<1>:f r53.0<1;1,0>:f r54.0<1;1,0>:f {F@7}
(W)     add (8|M0) r55.0<1>:f r55.0<1;1,0>:f r56.0<1;1,0>:f {F@7}
(W)     add (8|M0) r57.0<1>:f r57.0<1;1,0>:f r58.0<1;1,0>:f {F@7}
(W)     add (8|M0) r59.0<1>:f r59.0<1;1,0>:f r60.0<1;1,0>:f {F@7}
(W)     mov (4|M0) r5.0<1>:ud r45.4<1;1,0>:ud {F@7}
(W)     mov (4|M0) r5.4<1>:ud r47.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r45.4<1>:ud r47.0<1;1,0>:ud {F@7}
(W)     add (8|M0) r45.0<1>:f r45.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r49.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r51.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r49.4<1>:ud r51.0<1;1,0>:ud {F@6}
(W)     add (8|M0) r49.0<1>:f r49.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r53.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r55.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r53.4<1>:ud r55.0<1;1,0>:ud {F@5}
(W)     add (8|M0) r53.0<1>:f r53.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r57.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r59.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r57.4<1>:ud r59.0<1;1,0>:ud {F@4}
(W)     add (8|M0) r57.0<1>:f r57.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r45.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r49.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r45.2<4;2,1>:ud {A@4}
(W)     mov (4|M0) r6.4<1>:ud r49.2<4;2,1>:ud {A@1}
(W)     add (8|M0) r45.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r53.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r57.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r53.2<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.4<1>:ud r57.2<4;2,1>:ud {A@1}
(W)     add (8|M0) r53.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r45.0<2;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r53.0<2;1,0>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r45.1<2;1,0>:ud {A@1}
(W)     mov (4|M0) r6.4<1>:ud r53.1<2;1,0>:ud {A@1}
(W)     add (8|M0) r9.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {I@1}
(W)     add (8|M0) r61.0<1>:f r61.0<1;1,0>:f r62.0<1;1,0>:f
(W)     add (8|M0) r63.0<1>:f r63.0<1;1,0>:f r64.0<1;1,0>:f
(W)     add (8|M0) r65.0<1>:f r65.0<1;1,0>:f r66.0<1;1,0>:f
(W)     add (8|M0) r67.0<1>:f r67.0<1;1,0>:f r68.0<1;1,0>:f
(W)     add (8|M0) r69.0<1>:f r69.0<1;1,0>:f r70.0<1;1,0>:f
(W)     add (8|M0) r71.0<1>:f r71.0<1;1,0>:f r72.0<1;1,0>:f
(W)     add (8|M0) r73.0<1>:f r73.0<1;1,0>:f r74.0<1;1,0>:f
(W)     add (8|M0) r75.0<1>:f r75.0<1;1,0>:f r76.0<1;1,0>:f
(W)     mov (4|M0) r5.0<1>:ud r61.4<1;1,0>:ud {A@3}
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
(W)     add (8|M0) r10.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {I@1}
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
(W)     add (8|M0) r11.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {I@1}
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
(W)     add (8|M0) r12.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {I@1}
(W)     mul (1|M0) r81.0<1>:ud r2.0<0;1,0>:ud r4.2<0;1,0>:uw
(W)     mul (1|M0) r81.1<1>:ud r2.0<0;1,0>:ud r4.3<0;1,0>:uw {I@1}
(W)     shl (1|M0) r81.1<1>:ud r81.1<0;1,0>:ud 16:w {I@1}
(W)     add (1|M0) r81.0<1>:ud r81.0<0;1,0>:ud r81.1<0;1,0>:ud {I@1}
(W)     add (1|M0) r81.0<1>:ud r81.0<0;1,0>:ud r4.0<0;1,0>:ud {I@1}
(W)     shl (1|M0) r81.2<1>:ud r81.0<0;1,0>:ud 2:w {I@1}
(W)     shr (1|M0) r81.3<1>:ud r81.0<0;1,0>:ud 30:w {I@1}
(W)     addc (1|M0) r82.0<1>:ud r81.2<0;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r83.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r83.0<1>:ud r83.0<0;1,0>:ud r81.3<0;1,0>:ud {I@1}
(W)     add (1|M0) r82.1<1>:ud r83.0<0;1,0>:ud r1.5<0;1,0>:ud {I@1}
(W)     shl (1|M0) r81.4<1>:ud r2.0<0;1,0>:ud 2:w {I@5}  // bytes from one token to the next
(W)     shr (1|M0) r81.5<1>:ud r2.0<0;1,0>:ud 30:w {I@1}
(W)     add (1|M0) r81.6<1>:d r1.6<0;1,0>:d -r4.1<0;1,0>:d {I@1}  // tokens left
(W)     add (1|M0) r81.7<1>:d r2.0<0;1,0>:d -r4.0<0;1,0>:d {I@1}  // rows left
(W)     mov (8|M0) r84.0<1>:uw 0x76543210:uv
(W)     mov (8|M0) r84.0<1>:ud r84.0<1;1,0>:uw {I@1}
(W)     shl (8|M0) r85.0<1>:ud r84.0<1;1,0>:ud 2:w {I@1}
(W)     sel (1|M0) (lt)f0.0 r83.7<1>:d r81.7<0;1,0>:d 0x4:w {I@4}
(W)     mov (2|M0) r93.0<1>:ud r82.0<1;1,0>:ud {A@3}
(W)     cmp (8|M0) (gt)f1.0 null<1>:d r81.6<0;1,0>:d 0x0:w {I@6}
(W&f1.0) cmp (8|M0) (ge)f1.0 null<1>:d r81.7<0;1,0>:d 0x4:w {I@1}
(W&f1.0) send.ugm (1|M0) null r93 r9:1 0x0 0x0204B584 {A@1,$0} // store.ugm.d32x4t.a64
(W)     cmp (8|M0) (gt)f1.0 null<1>:d r81.6<0;1,0>:d 0x0:w {I@1}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:d r81.7<0;1,0>:d 0x4:w {I@1}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:d r84.0<1;1,0>:d r83.7<0;1,0>:d {I@1}
(W)     addc (8|M0) r86.0<1>:ud r85.0<1;1,0>:ud r82.0<0;1,0>:ud {AccWrEn,I@7}
(W)     mov (8|M0) r87.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r87.0<1>:ud r87.0<1;1,0>:ud r82.1<0;1,0>:ud {I@1}
(W)     mov (4|M0) r89.0<2>:ud r86.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r89.1<2>:ud r87.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r90.0<2>:ud r86.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r90.1<2>:ud r87.4<1;1,0>:ud {I@1}
(W)     sync.nop null {$0.src}
(W&f1.0) send.ugm (8|M0) null r89 r9:1 0x0 0x04040584 {A@1,$0} // store.ugm.d32.a64
(W)     addc (1|M0) r82.0<1>:ud r82.0<0;1,0>:ud r81.4<0;1,0>:ud {AccWrEn,I@7}
(W)     mov (1|M0) r83.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r83.0<1>:ud r83.0<0;1,0>:ud r81.5<0;1,0>:ud {I@1}
(W)     add (1|M0) r82.1<1>:ud r82.1<0;1,0>:ud r83.0<0;1,0>:ud {I@1}
(W)     mov (2|M0) r94.0<1>:ud r82.0<1;1,0>:ud {I@1}
(W)     cmp (8|M0) (gt)f1.0 null<1>:d r81.6<0;1,0>:d 0x1:w {I@7}
(W&f1.0) cmp (8|M0) (ge)f1.0 null<1>:d r81.7<0;1,0>:d 0x4:w {I@1}
(W)     mov (4|M0) r102.0<1>:ud r9.4<1;1,0>:ud
(W&f1.0) send.ugm (1|M0) null r94 r102:1 0x0 0x0204B584 {A@1,$1} // store.ugm.d32x4t.a64
(W)     cmp (8|M0) (gt)f1.0 null<1>:d r81.6<0;1,0>:d 0x1:w {I@2}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:d r81.7<0;1,0>:d 0x4:w {I@1}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:d r84.0<1;1,0>:d r83.7<0;1,0>:d {I@1}
(W)     addc (8|M0) r86.0<1>:ud r85.0<1;1,0>:ud r82.0<0;1,0>:ud {AccWrEn,I@7}
(W)     mov (8|M0) r87.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r87.0<1>:ud r87.0<1;1,0>:ud r82.1<0;1,0>:ud {I@1}
(W)     sync.nop null {$0.src}
(W)     mov (4|M0) r89.0<2>:ud r86.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r89.1<2>:ud r87.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r90.0<2>:ud r86.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r90.1<2>:ud r87.4<1;1,0>:ud {I@1}
(W)     sync.nop null {$1.src}
(W&f1.0) send.ugm (8|M0) null r89 r102:1 0x0 0x04040584 {A@1,$1} // store.ugm.d32.a64
(W)     addc (1|M0) r82.0<1>:ud r82.0<0;1,0>:ud r81.4<0;1,0>:ud {AccWrEn,I@7}
(W)     mov (1|M0) r83.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r83.0<1>:ud r83.0<0;1,0>:ud r81.5<0;1,0>:ud {I@1}
(W)     add (1|M0) r82.1<1>:ud r82.1<0;1,0>:ud r83.0<0;1,0>:ud {I@1}
(W)     mov (2|M0) r95.0<1>:ud r82.0<1;1,0>:ud {I@1}
(W)     cmp (8|M0) (gt)f1.0 null<1>:d r81.6<0;1,0>:d 0x2:w {I@7}
(W&f1.0) cmp (8|M0) (ge)f1.0 null<1>:d r81.7<0;1,0>:d 0x4:w {I@1}
(W&f1.0) send.ugm (1|M0) null r95 r10:1 0x0 0x0204B584 {A@1,$2} // store.ugm.d32x4t.a64
(W)     cmp (8|M0) (gt)f1.0 null<1>:d r81.6<0;1,0>:d 0x2:w {I@1}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:d r81.7<0;1,0>:d 0x4:w {I@1}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:d r84.0<1;1,0>:d r83.7<0;1,0>:d {I@1}
(W)     addc (8|M0) r86.0<1>:ud r85.0<1;1,0>:ud r82.0<0;1,0>:ud {AccWrEn,I@7}
(W)     mov (8|M0) r87.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r87.0<1>:ud r87.0<1;1,0>:ud r82.1<0;1,0>:ud {I@1}
(W)     sync.nop null {$1.src}
(W)     mov (4|M0) r89.0<2>:ud r86.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r89.1<2>:ud r87.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r90.0<2>:ud r86.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r90.1<2>:ud r87.4<1;1,0>:ud {I@1}
(W)     sync.nop null {$2.src}
(W&f1.0) send.ugm (8|M0) null r89 r10:1 0x0 0x04040584 {A@1,$2} // store.ugm.d32.a64
(W)     addc (1|M0) r82.0<1>:ud r82.0<0;1,0>:ud r81.4<0;1,0>:ud {AccWrEn,I@7}
(W)     mov (1|M0) r83.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r83.0<1>:ud r83.0<0;1,0>:ud r81.5<0;1,0>:ud {I@1}
(W)     add (1|M0) r82.1<1>:ud r82.1<0;1,0>:ud r83.0<0;1,0>:ud {I@1}
(W)     mov (2|M0) r96.0<1>:ud r82.0<1;1,0>:ud {I@1}
(W)     cmp (8|M0) (gt)f1.0 null<1>:d r81.6<0;1,0>:d 0x3:w {I@7}
(W&f1.0) cmp (8|M0) (ge)f1.0 null<1>:d r81.7<0;1,0>:d 0x4:w {I@1}
(W)     mov (4|M0) r104.0<1>:ud r10.4<1;1,0>:ud
(W&f1.0) send.ugm (1|M0) null r96 r104:1 0x0 0x0204B584 {A@1,$3} // store.ugm.d32x4t.a64
(W)     cmp (8|M0) (gt)f1.0 null<1>:d r81.6<0;1,0>:d 0x3:w {I@2}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:d r81.7<0;1,0>:d 0x4:w {I@1}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:d r84.0<1;1,0>:d r83.7<0;1,0>:d {I@1}
(W)     addc (8|M0) r86.0<1>:ud r85.0<1;1,0>:ud r82.0<0;1,0>:ud {AccWrEn,I@7}
(W)     mov (8|M0) r87.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r87.0<1>:ud r87.0<1;1,0>:ud r82.1<0;1,0>:ud {I@1}
(W)     sync.nop null {$2.src}
(W)     mov (4|M0) r89.0<2>:ud r86.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r89.1<2>:ud r87.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r90.0<2>:ud r86.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r90.1<2>:ud r87.4<1;1,0>:ud {I@1}
(W)     sync.nop null {$3.src}
(W&f1.0) send.ugm (8|M0) null r89 r104:1 0x0 0x04040584 {A@1,$3} // store.ugm.d32.a64
(W)     addc (1|M0) r82.0<1>:ud r82.0<0;1,0>:ud r81.4<0;1,0>:ud {AccWrEn,I@7}
(W)     mov (1|M0) r83.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r83.0<1>:ud r83.0<0;1,0>:ud r81.5<0;1,0>:ud {I@1}
(W)     add (1|M0) r82.1<1>:ud r82.1<0;1,0>:ud r83.0<0;1,0>:ud {I@1}
(W)     mov (2|M0) r97.0<1>:ud r82.0<1;1,0>:ud {I@1}
(W)     cmp (8|M0) (gt)f1.0 null<1>:d r81.6<0;1,0>:d 0x4:w {I@7}
(W&f1.0) cmp (8|M0) (ge)f1.0 null<1>:d r81.7<0;1,0>:d 0x4:w {I@1}
(W&f1.0) send.ugm (1|M0) null r97 r11:1 0x0 0x0204B584 {A@1,$4} // store.ugm.d32x4t.a64
(W)     cmp (8|M0) (gt)f1.0 null<1>:d r81.6<0;1,0>:d 0x4:w {I@1}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:d r81.7<0;1,0>:d 0x4:w {I@1}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:d r84.0<1;1,0>:d r83.7<0;1,0>:d {I@1}
(W)     addc (8|M0) r86.0<1>:ud r85.0<1;1,0>:ud r82.0<0;1,0>:ud {AccWrEn,I@7}
(W)     mov (8|M0) r87.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r87.0<1>:ud r87.0<1;1,0>:ud r82.1<0;1,0>:ud {I@1}
(W)     sync.nop null {$3.src}
(W)     mov (4|M0) r89.0<2>:ud r86.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r89.1<2>:ud r87.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r90.0<2>:ud r86.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r90.1<2>:ud r87.4<1;1,0>:ud {I@1}
(W)     sync.nop null {$4.src}
(W&f1.0) send.ugm (8|M0) null r89 r11:1 0x0 0x04040584 {A@1,$4} // store.ugm.d32.a64
(W)     addc (1|M0) r82.0<1>:ud r82.0<0;1,0>:ud r81.4<0;1,0>:ud {AccWrEn,I@7}
(W)     mov (1|M0) r83.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r83.0<1>:ud r83.0<0;1,0>:ud r81.5<0;1,0>:ud {I@1}
(W)     add (1|M0) r82.1<1>:ud r82.1<0;1,0>:ud r83.0<0;1,0>:ud {I@1}
(W)     mov (2|M0) r98.0<1>:ud r82.0<1;1,0>:ud {I@1}
(W)     cmp (8|M0) (gt)f1.0 null<1>:d r81.6<0;1,0>:d 0x5:w {I@7}
(W&f1.0) cmp (8|M0) (ge)f1.0 null<1>:d r81.7<0;1,0>:d 0x4:w {I@1}
(W)     mov (4|M0) r106.0<1>:ud r11.4<1;1,0>:ud
(W&f1.0) send.ugm (1|M0) null r98 r106:1 0x0 0x0204B584 {A@1,$5} // store.ugm.d32x4t.a64
(W)     cmp (8|M0) (gt)f1.0 null<1>:d r81.6<0;1,0>:d 0x5:w {I@2}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:d r81.7<0;1,0>:d 0x4:w {I@1}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:d r84.0<1;1,0>:d r83.7<0;1,0>:d {I@1}
(W)     addc (8|M0) r86.0<1>:ud r85.0<1;1,0>:ud r82.0<0;1,0>:ud {AccWrEn,I@7}
(W)     mov (8|M0) r87.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r87.0<1>:ud r87.0<1;1,0>:ud r82.1<0;1,0>:ud {I@1}
(W)     sync.nop null {$4.src}
(W)     mov (4|M0) r89.0<2>:ud r86.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r89.1<2>:ud r87.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r90.0<2>:ud r86.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r90.1<2>:ud r87.4<1;1,0>:ud {I@1}
(W)     sync.nop null {$5.src}
(W&f1.0) send.ugm (8|M0) null r89 r106:1 0x0 0x04040584 {A@1,$5} // store.ugm.d32.a64
(W)     addc (1|M0) r82.0<1>:ud r82.0<0;1,0>:ud r81.4<0;1,0>:ud {AccWrEn,I@7}
(W)     mov (1|M0) r83.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r83.0<1>:ud r83.0<0;1,0>:ud r81.5<0;1,0>:ud {I@1}
(W)     add (1|M0) r82.1<1>:ud r82.1<0;1,0>:ud r83.0<0;1,0>:ud {I@1}
(W)     mov (2|M0) r99.0<1>:ud r82.0<1;1,0>:ud {I@1}
(W)     cmp (8|M0) (gt)f1.0 null<1>:d r81.6<0;1,0>:d 0x6:w {I@7}
(W&f1.0) cmp (8|M0) (ge)f1.0 null<1>:d r81.7<0;1,0>:d 0x4:w {I@1}
(W&f1.0) send.ugm (1|M0) null r99 r12:1 0x0 0x0204B584 {A@1,$6} // store.ugm.d32x4t.a64
(W)     cmp (8|M0) (gt)f1.0 null<1>:d r81.6<0;1,0>:d 0x6:w {I@1}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:d r81.7<0;1,0>:d 0x4:w {I@1}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:d r84.0<1;1,0>:d r83.7<0;1,0>:d {I@1}
(W)     addc (8|M0) r86.0<1>:ud r85.0<1;1,0>:ud r82.0<0;1,0>:ud {AccWrEn,I@7}
(W)     mov (8|M0) r87.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r87.0<1>:ud r87.0<1;1,0>:ud r82.1<0;1,0>:ud {I@1}
(W)     sync.nop null {$5.src}
(W)     mov (4|M0) r89.0<2>:ud r86.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r89.1<2>:ud r87.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r90.0<2>:ud r86.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r90.1<2>:ud r87.4<1;1,0>:ud {I@1}
(W)     sync.nop null {$6.src}
(W&f1.0) send.ugm (8|M0) null r89 r12:1 0x0 0x04040584 {A@1,$6} // store.ugm.d32.a64
(W)     addc (1|M0) r82.0<1>:ud r82.0<0;1,0>:ud r81.4<0;1,0>:ud {AccWrEn,I@7}
(W)     mov (1|M0) r83.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r83.0<1>:ud r83.0<0;1,0>:ud r81.5<0;1,0>:ud {I@1}
(W)     add (1|M0) r82.1<1>:ud r82.1<0;1,0>:ud r83.0<0;1,0>:ud {I@1}
(W)     mov (2|M0) r100.0<1>:ud r82.0<1;1,0>:ud {I@1}
(W)     cmp (8|M0) (gt)f1.0 null<1>:d r81.6<0;1,0>:d 0x7:w {I@7}
(W&f1.0) cmp (8|M0) (ge)f1.0 null<1>:d r81.7<0;1,0>:d 0x4:w {I@1}
(W)     mov (4|M0) r108.0<1>:ud r12.4<1;1,0>:ud
(W&f1.0) send.ugm (1|M0) null r100 r108:1 0x0 0x0204B584 {A@1,$7} // store.ugm.d32x4t.a64
(W)     cmp (8|M0) (gt)f1.0 null<1>:d r81.6<0;1,0>:d 0x7:w {I@2}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:d r81.7<0;1,0>:d 0x4:w {I@1}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:d r84.0<1;1,0>:d r83.7<0;1,0>:d {I@1}
(W)     addc (8|M0) r86.0<1>:ud r85.0<1;1,0>:ud r82.0<0;1,0>:ud {AccWrEn,I@7}
(W)     mov (8|M0) r87.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r87.0<1>:ud r87.0<1;1,0>:ud r82.1<0;1,0>:ud {I@1}
(W)     sync.nop null {$6.src}
(W)     mov (4|M0) r89.0<2>:ud r86.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r89.1<2>:ud r87.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r90.0<2>:ud r86.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r90.1<2>:ud r87.4<1;1,0>:ud {I@1}
(W)     sync.nop null {$7.src}
(W&f1.0) send.ugm (8|M0) null r89 r108:1 0x0 0x04040584 {A@1,$7} // store.ugm.d32.a64
LEnd:
(W)     sync.nop null {A@1}
        sync.allwr                           null
(W)     mov (8|M0) r127.0<1>:ud r0.0<1;1,0>:ud
(W)     send.gtwy (1|M0) null r127 null:0 0x0 0x02000010 {EOT,A@1} // end of thread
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
