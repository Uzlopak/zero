// 16 rows by 2 tokens a thread, BF16 weights in the multiply-add, waits folded into it, groups of 128 rows by 2 tokens.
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
(W)     and (1|M0) r4.0<1>:ud r3.1<0;1,0>:ud 0x7:ud {I@1}
(W)     shr (1|M0) r4.1<1>:ud r3.1<0;1,0>:ud 3:w {I@1}
(W)     shl (1|M0) r4.0<1>:ud r4.0<0;1,0>:ud 4:w {I@1}
(W)     shl (1|M0) r4.1<1>:ud r4.1<0;1,0>:ud 1:w {I@1}
(W)     shl (1|M0) r3.2<1>:ud r0.6<0;1,0>:ud 7:w {I@5}
(W)     shl (1|M0) r3.3<1>:ud r0.1<0;1,0>:ud 1:w {I@1}
(W)     add (1|M0) r4.0<1>:ud r4.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}  // first row
(W)     add (1|M0) r4.1<1>:ud r4.1<0;1,0>:ud r3.3<0;1,0>:ud {I@1}  // first token
(W)     mov (8|M0) r63.0<1>:uw 0x76543210:uv
(W)     mov (8|M0) r64.0<1>:ud r63.0<1;1,0>:uw {I@1}
(W)     add (8|M0) r65.0<1>:ud r64.0<1;1,0>:ud r4.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r66.0<1>:ud r2.0<0;1,0>:ud -1:w
(W)     sel (8|M0) (lt)f0.0 r65.0<1>:ud r65.0<1;1,0>:ud r66.0<0;1,0>:ud {I@1}
(W)     mul (8|M0) r65.0<1>:ud r65.0<1;1,0>:ud r1.14<0;1,0>:uw {I@1}
(W)     shl (8|M0) r67.0<1>:ud r65.0<1;1,0>:ud 1:w {I@1}
(W)     shr (8|M0) r68.0<1>:ud r65.0<1;1,0>:ud 31:w {I@2}
(W)     addc (8|M0) r69.0<1>:ud r67.0<1;1,0>:ud r1.2<0;1,0>:ud {AccWrEn,I@2}
(W)     mov (8|M0) r70.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r70.0<1>:ud r70.0<1;1,0>:ud r68.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r70.0<1>:ud r70.0<1;1,0>:ud r1.3<0;1,0>:ud {I@1}
(W)     mov (1|M0) r5.0<1>:ud r69.0<0;1,0>:ud {I@4}
(W)     mov (1|M0) r5.1<1>:ud r70.0<0;1,0>:ud {I@1}
(W)     mov (1|M0) r6.0<1>:ud r69.1<0;1,0>:ud {I@6}
(W)     mov (1|M0) r6.1<1>:ud r70.1<0;1,0>:ud {I@1}
(W)     mov (1|M0) r7.0<1>:ud r69.2<0;1,0>:ud {I@7}
(W)     mov (1|M0) r7.1<1>:ud r70.2<0;1,0>:ud {I@1}
(W)     mov (1|M0) r8.0<1>:ud r69.3<0;1,0>:ud {I@7}
(W)     mov (1|M0) r8.1<1>:ud r70.3<0;1,0>:ud {I@1}
(W)     mov (1|M0) r9.0<1>:ud r69.4<0;1,0>:ud {I@7}
(W)     mov (1|M0) r9.1<1>:ud r70.4<0;1,0>:ud {I@1}
(W)     mov (1|M0) r10.0<1>:ud r69.5<0;1,0>:ud {I@7}
(W)     mov (1|M0) r10.1<1>:ud r70.5<0;1,0>:ud {I@1}
(W)     mov (1|M0) r11.0<1>:ud r69.6<0;1,0>:ud {I@7}
(W)     mov (1|M0) r11.1<1>:ud r70.6<0;1,0>:ud {I@1}
(W)     mov (1|M0) r12.0<1>:ud r69.7<0;1,0>:ud {I@7}
(W)     mov (1|M0) r12.1<1>:ud r70.7<0;1,0>:ud {I@1}
(W)     add (8|M0) r64.0<1>:ud r64.0<1;1,0>:ud 0x8:ud {I@7}
(W)     add (8|M0) r65.0<1>:ud r64.0<1;1,0>:ud r4.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r66.0<1>:ud r2.0<0;1,0>:ud -1:w {I@7}
(W)     sel (8|M0) (lt)f0.0 r65.0<1>:ud r65.0<1;1,0>:ud r66.0<0;1,0>:ud {I@1}
(W)     mul (8|M0) r65.0<1>:ud r65.0<1;1,0>:ud r1.14<0;1,0>:uw {I@1}
(W)     shl (8|M0) r67.0<1>:ud r65.0<1;1,0>:ud 1:w {I@1}
(W)     shr (8|M0) r68.0<1>:ud r65.0<1;1,0>:ud 31:w {I@2}
(W)     addc (8|M0) r69.0<1>:ud r67.0<1;1,0>:ud r1.2<0;1,0>:ud {AccWrEn,I@2}
(W)     mov (8|M0) r70.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r70.0<1>:ud r70.0<1;1,0>:ud r68.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r70.0<1>:ud r70.0<1;1,0>:ud r1.3<0;1,0>:ud {I@1}
(W)     mov (1|M0) r13.0<1>:ud r69.0<0;1,0>:ud {I@4}
(W)     mov (1|M0) r13.1<1>:ud r70.0<0;1,0>:ud {I@1}
(W)     mov (1|M0) r14.0<1>:ud r69.1<0;1,0>:ud {I@6}
(W)     mov (1|M0) r14.1<1>:ud r70.1<0;1,0>:ud {I@1}
(W)     mov (1|M0) r15.0<1>:ud r69.2<0;1,0>:ud {I@7}
(W)     mov (1|M0) r15.1<1>:ud r70.2<0;1,0>:ud {I@1}
(W)     mov (1|M0) r16.0<1>:ud r69.3<0;1,0>:ud {I@7}
(W)     mov (1|M0) r16.1<1>:ud r70.3<0;1,0>:ud {I@1}
(W)     mov (1|M0) r17.0<1>:ud r69.4<0;1,0>:ud {I@7}
(W)     mov (1|M0) r17.1<1>:ud r70.4<0;1,0>:ud {I@1}
(W)     mov (1|M0) r18.0<1>:ud r69.5<0;1,0>:ud {I@7}
(W)     mov (1|M0) r18.1<1>:ud r70.5<0;1,0>:ud {I@1}
(W)     mov (1|M0) r19.0<1>:ud r69.6<0;1,0>:ud {I@7}
(W)     mov (1|M0) r19.1<1>:ud r70.6<0;1,0>:ud {I@1}
(W)     mov (1|M0) r20.0<1>:ud r69.7<0;1,0>:ud {I@7}
(W)     mov (1|M0) r20.1<1>:ud r70.7<0;1,0>:ud {I@1}
(W)     mov (8|M0) r64.0<1>:ud r63.0<1;1,0>:uw {I@7}
(W)     add (8|M0) r65.0<1>:ud r64.0<1;1,0>:ud r4.1<0;1,0>:ud {I@1}
(W)     add (1|M0) r66.0<1>:ud r1.6<0;1,0>:ud -1:w {I@7}
(W)     sel (8|M0) (lt)f0.0 r65.0<1>:ud r65.0<1;1,0>:ud r66.0<0;1,0>:ud {I@1}
(W)     mul (8|M0) r65.0<1>:ud r65.0<1;1,0>:ud r1.14<0;1,0>:uw {I@1}
(W)     shl (8|M0) r67.0<1>:ud r65.0<1;1,0>:ud 2:w {I@1}
(W)     shr (8|M0) r68.0<1>:ud r65.0<1;1,0>:ud 30:w {I@2}
(W)     addc (8|M0) r69.0<1>:ud r67.0<1;1,0>:ud r1.0<0;1,0>:ud {AccWrEn,I@2}
(W)     mov (8|M0) r70.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r70.0<1>:ud r70.0<1;1,0>:ud r68.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r70.0<1>:ud r70.0<1;1,0>:ud r1.1<0;1,0>:ud {I@1}
(W)     mov (1|M0) r21.0<1>:ud r69.0<0;1,0>:ud {I@4}
(W)     mov (1|M0) r21.1<1>:ud r70.0<0;1,0>:ud {I@1}
(W)     mov (1|M0) r22.0<1>:ud r69.1<0;1,0>:ud {I@6}
(W)     mov (1|M0) r22.1<1>:ud r70.1<0;1,0>:ud {I@1}
(W)     mov (16|M0) r63.0<1>:f 0x0:f {I@7}
(W)     mov (16|M0) r65.0<1>:f 0x0:f {I@7}
(W)     mov (16|M0) r67.0<1>:f 0x0:f {I@6}
(W)     mov (16|M0) r69.0<1>:f 0x0:f {I@1}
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
(W)     shr (1|M0) r3.4<1>:ud r1.7<0;1,0>:ud 5:w  // steps of 32 values
LLoop:
(W)     sync.nop null {A@1}
(W)     send.ugm (1|M0) r23 r5 null:0 0x0 0x0220D580 {$0} // load.ugm.d32x16t.a64: weights 0
(W)     send.ugm (1|M0) r25 r6 null:0 0x0 0x0220D580 {$1} // load.ugm.d32x16t.a64: weights 1
(W)     send.ugm (1|M0) r27 r7 null:0 0x0 0x0220D580 {$2} // load.ugm.d32x16t.a64: weights 2
(W)     send.ugm (1|M0) r29 r8 null:0 0x0 0x0220D580 {$3} // load.ugm.d32x16t.a64: weights 3
(W)     send.ugm (1|M0) r31 r9 null:0 0x0 0x0220D580 {$4} // load.ugm.d32x16t.a64: weights 4
(W)     send.ugm (1|M0) r33 r10 null:0 0x0 0x0220D580 {$5} // load.ugm.d32x16t.a64: weights 5
(W)     send.ugm (1|M0) r35 r11 null:0 0x0 0x0220D580 {$6} // load.ugm.d32x16t.a64: weights 6
(W)     send.ugm (1|M0) r37 r12 null:0 0x0 0x0220D580 {$7} // load.ugm.d32x16t.a64: weights 7
(W)     send.ugm (1|M0) r39 r13 null:0 0x0 0x0220D580 {$8} // load.ugm.d32x16t.a64: weights 8
(W)     send.ugm (1|M0) r41 r14 null:0 0x0 0x0220D580 {$9} // load.ugm.d32x16t.a64: weights 9
(W)     send.ugm (1|M0) r43 r15 null:0 0x0 0x0220D580 {$10} // load.ugm.d32x16t.a64: weights 10
(W)     send.ugm (1|M0) r45 r16 null:0 0x0 0x0220D580 {$11} // load.ugm.d32x16t.a64: weights 11
(W)     send.ugm (1|M0) r47 r17 null:0 0x0 0x0220D580 {$12} // load.ugm.d32x16t.a64: weights 12
(W)     send.ugm (1|M0) r49 r18 null:0 0x0 0x0220D580 {$13} // load.ugm.d32x16t.a64: weights 13
(W)     send.ugm (1|M0) r51 r19 null:0 0x0 0x0220D580 {$14} // load.ugm.d32x16t.a64: weights 14
(W)     send.ugm (1|M0) r53 r20 null:0 0x0 0x0220D580 {$15} // load.ugm.d32x16t.a64: weights 15
(W)     send.ugm (1|M0) r55 r21 null:0 0x0 0x0240E580 {$0} // load.ugm.d32x32t.a64: values 0
(W)     send.ugm (1|M0) r59 r22 null:0 0x0 0x0240E580 {$1} // load.ugm.d32x32t.a64: values 1
(W)     sync.nop null {$0.dst}
(W)     mad (8|M0) r63.0<1>:f r63.0<1;0>:f r23.0<1;0>:bf r55.0<1>:f {$0.dst}
(W)     mad (8|M0) r64.0<1>:f r64.0<1;0>:f r23.8<1;0>:bf r56.0<1>:f
(W)     mad (8|M0) r65.0<1>:f r65.0<1;0>:f r25.0<1;0>:bf r55.0<1>:f {$1.dst}
(W)     mad (8|M0) r66.0<1>:f r66.0<1;0>:f r25.8<1;0>:bf r56.0<1>:f
(W)     mad (8|M0) r67.0<1>:f r67.0<1;0>:f r27.0<1;0>:bf r55.0<1>:f {$2.dst}
(W)     mad (8|M0) r68.0<1>:f r68.0<1;0>:f r27.8<1;0>:bf r56.0<1>:f
(W)     mad (8|M0) r69.0<1>:f r69.0<1;0>:f r29.0<1;0>:bf r55.0<1>:f {$3.dst}
(W)     mad (8|M0) r70.0<1>:f r70.0<1;0>:f r29.8<1;0>:bf r56.0<1>:f
(W)     mad (8|M0) r71.0<1>:f r71.0<1;0>:f r31.0<1;0>:bf r55.0<1>:f {$4.dst}
(W)     mad (8|M0) r72.0<1>:f r72.0<1;0>:f r31.8<1;0>:bf r56.0<1>:f
(W)     mad (8|M0) r73.0<1>:f r73.0<1;0>:f r33.0<1;0>:bf r55.0<1>:f {$5.dst}
(W)     mad (8|M0) r74.0<1>:f r74.0<1;0>:f r33.8<1;0>:bf r56.0<1>:f
(W)     mad (8|M0) r75.0<1>:f r75.0<1;0>:f r35.0<1;0>:bf r55.0<1>:f {$6.dst}
(W)     mad (8|M0) r76.0<1>:f r76.0<1;0>:f r35.8<1;0>:bf r56.0<1>:f
(W)     mad (8|M0) r77.0<1>:f r77.0<1;0>:f r37.0<1;0>:bf r55.0<1>:f {$7.dst}
(W)     mad (8|M0) r78.0<1>:f r78.0<1;0>:f r37.8<1;0>:bf r56.0<1>:f
(W)     mad (8|M0) r79.0<1>:f r79.0<1;0>:f r39.0<1;0>:bf r55.0<1>:f {$8.dst}
(W)     mad (8|M0) r80.0<1>:f r80.0<1;0>:f r39.8<1;0>:bf r56.0<1>:f
(W)     mad (8|M0) r81.0<1>:f r81.0<1;0>:f r41.0<1;0>:bf r55.0<1>:f {$9.dst}
(W)     mad (8|M0) r82.0<1>:f r82.0<1;0>:f r41.8<1;0>:bf r56.0<1>:f
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r43.0<1;0>:bf r55.0<1>:f {$10.dst}
(W)     mad (8|M0) r84.0<1>:f r84.0<1;0>:f r43.8<1;0>:bf r56.0<1>:f
(W)     mad (8|M0) r85.0<1>:f r85.0<1;0>:f r45.0<1;0>:bf r55.0<1>:f {$11.dst}
(W)     mad (8|M0) r86.0<1>:f r86.0<1;0>:f r45.8<1;0>:bf r56.0<1>:f
(W)     mad (8|M0) r87.0<1>:f r87.0<1;0>:f r47.0<1;0>:bf r55.0<1>:f {$12.dst}
(W)     mad (8|M0) r88.0<1>:f r88.0<1;0>:f r47.8<1;0>:bf r56.0<1>:f
(W)     mad (8|M0) r89.0<1>:f r89.0<1;0>:f r49.0<1;0>:bf r55.0<1>:f {$13.dst}
(W)     mad (8|M0) r90.0<1>:f r90.0<1;0>:f r49.8<1;0>:bf r56.0<1>:f
(W)     mad (8|M0) r91.0<1>:f r91.0<1;0>:f r51.0<1;0>:bf r55.0<1>:f {$14.dst}
(W)     mad (8|M0) r92.0<1>:f r92.0<1;0>:f r51.8<1;0>:bf r56.0<1>:f
(W)     mad (8|M0) r93.0<1>:f r93.0<1;0>:f r53.0<1;0>:bf r55.0<1>:f {$15.dst}
(W)     mad (8|M0) r94.0<1>:f r94.0<1;0>:f r53.8<1;0>:bf r56.0<1>:f
(W)     mad (8|M0) r63.0<1>:f r63.0<1;0>:f r24.0<1;0>:bf r57.0<1>:f {F@7}
(W)     mad (8|M0) r64.0<1>:f r64.0<1;0>:f r24.8<1;0>:bf r58.0<1>:f {F@7}
(W)     mad (8|M0) r65.0<1>:f r65.0<1;0>:f r26.0<1;0>:bf r57.0<1>:f {F@7}
(W)     mad (8|M0) r66.0<1>:f r66.0<1;0>:f r26.8<1;0>:bf r58.0<1>:f {F@7}
(W)     mad (8|M0) r67.0<1>:f r67.0<1;0>:f r28.0<1;0>:bf r57.0<1>:f {F@7}
(W)     mad (8|M0) r68.0<1>:f r68.0<1;0>:f r28.8<1;0>:bf r58.0<1>:f {F@7}
(W)     mad (8|M0) r69.0<1>:f r69.0<1;0>:f r30.0<1;0>:bf r57.0<1>:f {F@7}
(W)     mad (8|M0) r70.0<1>:f r70.0<1;0>:f r30.8<1;0>:bf r58.0<1>:f {F@7}
(W)     mad (8|M0) r71.0<1>:f r71.0<1;0>:f r32.0<1;0>:bf r57.0<1>:f {F@7}
(W)     mad (8|M0) r72.0<1>:f r72.0<1;0>:f r32.8<1;0>:bf r58.0<1>:f {F@7}
(W)     mad (8|M0) r73.0<1>:f r73.0<1;0>:f r34.0<1;0>:bf r57.0<1>:f {F@7}
(W)     mad (8|M0) r74.0<1>:f r74.0<1;0>:f r34.8<1;0>:bf r58.0<1>:f {F@7}
(W)     mad (8|M0) r75.0<1>:f r75.0<1;0>:f r36.0<1;0>:bf r57.0<1>:f {F@7}
(W)     mad (8|M0) r76.0<1>:f r76.0<1;0>:f r36.8<1;0>:bf r58.0<1>:f {F@7}
(W)     mad (8|M0) r77.0<1>:f r77.0<1;0>:f r38.0<1;0>:bf r57.0<1>:f {F@7}
(W)     mad (8|M0) r78.0<1>:f r78.0<1;0>:f r38.8<1;0>:bf r58.0<1>:f {F@7}
(W)     mad (8|M0) r79.0<1>:f r79.0<1;0>:f r40.0<1;0>:bf r57.0<1>:f {F@7}
(W)     mad (8|M0) r80.0<1>:f r80.0<1;0>:f r40.8<1;0>:bf r58.0<1>:f {F@7}
(W)     mad (8|M0) r81.0<1>:f r81.0<1;0>:f r42.0<1;0>:bf r57.0<1>:f {F@7}
(W)     mad (8|M0) r82.0<1>:f r82.0<1;0>:f r42.8<1;0>:bf r58.0<1>:f {F@7}
(W)     mad (8|M0) r83.0<1>:f r83.0<1;0>:f r44.0<1;0>:bf r57.0<1>:f {F@7}
(W)     mad (8|M0) r84.0<1>:f r84.0<1;0>:f r44.8<1;0>:bf r58.0<1>:f {F@7}
(W)     mad (8|M0) r85.0<1>:f r85.0<1;0>:f r46.0<1;0>:bf r57.0<1>:f {F@7}
(W)     mad (8|M0) r86.0<1>:f r86.0<1;0>:f r46.8<1;0>:bf r58.0<1>:f {F@7}
(W)     mad (8|M0) r87.0<1>:f r87.0<1;0>:f r48.0<1;0>:bf r57.0<1>:f {F@7}
(W)     mad (8|M0) r88.0<1>:f r88.0<1;0>:f r48.8<1;0>:bf r58.0<1>:f {F@7}
(W)     mad (8|M0) r89.0<1>:f r89.0<1;0>:f r50.0<1;0>:bf r57.0<1>:f {F@7}
(W)     mad (8|M0) r90.0<1>:f r90.0<1;0>:f r50.8<1;0>:bf r58.0<1>:f {F@7}
(W)     mad (8|M0) r91.0<1>:f r91.0<1;0>:f r52.0<1;0>:bf r57.0<1>:f {F@7}
(W)     mad (8|M0) r92.0<1>:f r92.0<1;0>:f r52.8<1;0>:bf r58.0<1>:f {F@7}
(W)     mad (8|M0) r93.0<1>:f r93.0<1;0>:f r54.0<1;0>:bf r57.0<1>:f {F@7}
(W)     mad (8|M0) r94.0<1>:f r94.0<1;0>:f r54.8<1;0>:bf r58.0<1>:f {F@7}
(W)     mad (8|M0) r95.0<1>:f r95.0<1;0>:f r23.0<1;0>:bf r59.0<1>:f {$1.dst}
(W)     mad (8|M0) r96.0<1>:f r96.0<1;0>:f r23.8<1;0>:bf r60.0<1>:f
(W)     mad (8|M0) r97.0<1>:f r97.0<1;0>:f r25.0<1;0>:bf r59.0<1>:f
(W)     mad (8|M0) r98.0<1>:f r98.0<1;0>:f r25.8<1;0>:bf r60.0<1>:f
(W)     mad (8|M0) r99.0<1>:f r99.0<1;0>:f r27.0<1;0>:bf r59.0<1>:f
(W)     mad (8|M0) r100.0<1>:f r100.0<1;0>:f r27.8<1;0>:bf r60.0<1>:f
(W)     mad (8|M0) r101.0<1>:f r101.0<1;0>:f r29.0<1;0>:bf r59.0<1>:f
(W)     mad (8|M0) r102.0<1>:f r102.0<1;0>:f r29.8<1;0>:bf r60.0<1>:f
(W)     mad (8|M0) r103.0<1>:f r103.0<1;0>:f r31.0<1;0>:bf r59.0<1>:f
(W)     mad (8|M0) r104.0<1>:f r104.0<1;0>:f r31.8<1;0>:bf r60.0<1>:f
(W)     mad (8|M0) r105.0<1>:f r105.0<1;0>:f r33.0<1;0>:bf r59.0<1>:f
(W)     mad (8|M0) r106.0<1>:f r106.0<1;0>:f r33.8<1;0>:bf r60.0<1>:f
(W)     mad (8|M0) r107.0<1>:f r107.0<1;0>:f r35.0<1;0>:bf r59.0<1>:f
(W)     mad (8|M0) r108.0<1>:f r108.0<1;0>:f r35.8<1;0>:bf r60.0<1>:f
(W)     mad (8|M0) r109.0<1>:f r109.0<1;0>:f r37.0<1;0>:bf r59.0<1>:f
(W)     mad (8|M0) r110.0<1>:f r110.0<1;0>:f r37.8<1;0>:bf r60.0<1>:f
(W)     mad (8|M0) r111.0<1>:f r111.0<1;0>:f r39.0<1;0>:bf r59.0<1>:f
(W)     mad (8|M0) r112.0<1>:f r112.0<1;0>:f r39.8<1;0>:bf r60.0<1>:f
(W)     mad (8|M0) r113.0<1>:f r113.0<1;0>:f r41.0<1;0>:bf r59.0<1>:f
(W)     mad (8|M0) r114.0<1>:f r114.0<1;0>:f r41.8<1;0>:bf r60.0<1>:f
(W)     mad (8|M0) r115.0<1>:f r115.0<1;0>:f r43.0<1;0>:bf r59.0<1>:f
(W)     mad (8|M0) r116.0<1>:f r116.0<1;0>:f r43.8<1;0>:bf r60.0<1>:f
(W)     mad (8|M0) r117.0<1>:f r117.0<1;0>:f r45.0<1;0>:bf r59.0<1>:f
(W)     mad (8|M0) r118.0<1>:f r118.0<1;0>:f r45.8<1;0>:bf r60.0<1>:f
(W)     mad (8|M0) r119.0<1>:f r119.0<1;0>:f r47.0<1;0>:bf r59.0<1>:f
(W)     mad (8|M0) r120.0<1>:f r120.0<1;0>:f r47.8<1;0>:bf r60.0<1>:f
(W)     mad (8|M0) r121.0<1>:f r121.0<1;0>:f r49.0<1;0>:bf r59.0<1>:f
(W)     mad (8|M0) r122.0<1>:f r122.0<1;0>:f r49.8<1;0>:bf r60.0<1>:f
(W)     mad (8|M0) r123.0<1>:f r123.0<1;0>:f r51.0<1;0>:bf r59.0<1>:f
(W)     mad (8|M0) r124.0<1>:f r124.0<1;0>:f r51.8<1;0>:bf r60.0<1>:f
(W)     mad (8|M0) r125.0<1>:f r125.0<1;0>:f r53.0<1;0>:bf r59.0<1>:f
(W)     mad (8|M0) r126.0<1>:f r126.0<1;0>:f r53.8<1;0>:bf r60.0<1>:f
(W)     mad (8|M0) r95.0<1>:f r95.0<1;0>:f r24.0<1;0>:bf r61.0<1>:f {F@7}
(W)     mad (8|M0) r96.0<1>:f r96.0<1;0>:f r24.8<1;0>:bf r62.0<1>:f {F@7}
(W)     mad (8|M0) r97.0<1>:f r97.0<1;0>:f r26.0<1;0>:bf r61.0<1>:f {F@7}
(W)     mad (8|M0) r98.0<1>:f r98.0<1;0>:f r26.8<1;0>:bf r62.0<1>:f {F@7}
(W)     mad (8|M0) r99.0<1>:f r99.0<1;0>:f r28.0<1;0>:bf r61.0<1>:f {F@7}
(W)     mad (8|M0) r100.0<1>:f r100.0<1;0>:f r28.8<1;0>:bf r62.0<1>:f {F@7}
(W)     mad (8|M0) r101.0<1>:f r101.0<1;0>:f r30.0<1;0>:bf r61.0<1>:f {F@7}
(W)     mad (8|M0) r102.0<1>:f r102.0<1;0>:f r30.8<1;0>:bf r62.0<1>:f {F@7}
(W)     mad (8|M0) r103.0<1>:f r103.0<1;0>:f r32.0<1;0>:bf r61.0<1>:f {F@7}
(W)     mad (8|M0) r104.0<1>:f r104.0<1;0>:f r32.8<1;0>:bf r62.0<1>:f {F@7}
(W)     mad (8|M0) r105.0<1>:f r105.0<1;0>:f r34.0<1;0>:bf r61.0<1>:f {F@7}
(W)     mad (8|M0) r106.0<1>:f r106.0<1;0>:f r34.8<1;0>:bf r62.0<1>:f {F@7}
(W)     mad (8|M0) r107.0<1>:f r107.0<1;0>:f r36.0<1;0>:bf r61.0<1>:f {F@7}
(W)     mad (8|M0) r108.0<1>:f r108.0<1;0>:f r36.8<1;0>:bf r62.0<1>:f {F@7}
(W)     mad (8|M0) r109.0<1>:f r109.0<1;0>:f r38.0<1;0>:bf r61.0<1>:f {F@7}
(W)     mad (8|M0) r110.0<1>:f r110.0<1;0>:f r38.8<1;0>:bf r62.0<1>:f {F@7}
(W)     mad (8|M0) r111.0<1>:f r111.0<1;0>:f r40.0<1;0>:bf r61.0<1>:f {F@7}
(W)     mad (8|M0) r112.0<1>:f r112.0<1;0>:f r40.8<1;0>:bf r62.0<1>:f {F@7}
(W)     mad (8|M0) r113.0<1>:f r113.0<1;0>:f r42.0<1;0>:bf r61.0<1>:f {F@7}
(W)     mad (8|M0) r114.0<1>:f r114.0<1;0>:f r42.8<1;0>:bf r62.0<1>:f {F@7}
(W)     mad (8|M0) r115.0<1>:f r115.0<1;0>:f r44.0<1;0>:bf r61.0<1>:f {F@7}
(W)     mad (8|M0) r116.0<1>:f r116.0<1;0>:f r44.8<1;0>:bf r62.0<1>:f {F@7}
(W)     mad (8|M0) r117.0<1>:f r117.0<1;0>:f r46.0<1;0>:bf r61.0<1>:f {F@7}
(W)     mad (8|M0) r118.0<1>:f r118.0<1;0>:f r46.8<1;0>:bf r62.0<1>:f {F@7}
(W)     mad (8|M0) r119.0<1>:f r119.0<1;0>:f r48.0<1;0>:bf r61.0<1>:f {F@7}
(W)     mad (8|M0) r120.0<1>:f r120.0<1;0>:f r48.8<1;0>:bf r62.0<1>:f {F@7}
(W)     mad (8|M0) r121.0<1>:f r121.0<1;0>:f r50.0<1;0>:bf r61.0<1>:f {F@7}
(W)     mad (8|M0) r122.0<1>:f r122.0<1;0>:f r50.8<1;0>:bf r62.0<1>:f {F@7}
(W)     mad (8|M0) r123.0<1>:f r123.0<1;0>:f r52.0<1;0>:bf r61.0<1>:f {F@7}
(W)     mad (8|M0) r124.0<1>:f r124.0<1;0>:f r52.8<1;0>:bf r62.0<1>:f {F@7}
(W)     mad (8|M0) r125.0<1>:f r125.0<1;0>:f r54.0<1;0>:bf r61.0<1>:f {F@7}
(W)     mad (8|M0) r126.0<1>:f r126.0<1;0>:f r54.8<1;0>:bf r62.0<1>:f {F@7}
(W)     addc (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud 0x40:ud {AccWrEn,$0.src}
(W)     mov (1|M0) r3.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r5.1<1>:ud r5.1<0;1,0>:ud r3.0<0;1,0>:ud {I@1}
(W)     sync.nop null {$1.src}
(W)     addc (1|M0) r6.0<1>:ud r6.0<0;1,0>:ud 0x40:ud {AccWrEn,I@3}
(W)     mov (1|M0) r3.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r6.1<1>:ud r6.1<0;1,0>:ud r3.0<0;1,0>:ud {I@1}
(W)     sync.nop null {$2.src}
(W)     addc (1|M0) r7.0<1>:ud r7.0<0;1,0>:ud 0x40:ud {AccWrEn,I@3}
(W)     mov (1|M0) r3.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r7.1<1>:ud r7.1<0;1,0>:ud r3.0<0;1,0>:ud {I@1}
(W)     sync.nop null {$3.src}
(W)     addc (1|M0) r8.0<1>:ud r8.0<0;1,0>:ud 0x40:ud {AccWrEn,I@3}
(W)     mov (1|M0) r3.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r8.1<1>:ud r8.1<0;1,0>:ud r3.0<0;1,0>:ud {I@1}
(W)     sync.nop null {$4.src}
(W)     addc (1|M0) r9.0<1>:ud r9.0<0;1,0>:ud 0x40:ud {AccWrEn,I@3}
(W)     mov (1|M0) r3.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r9.1<1>:ud r9.1<0;1,0>:ud r3.0<0;1,0>:ud {I@1}
(W)     sync.nop null {$5.src}
(W)     addc (1|M0) r10.0<1>:ud r10.0<0;1,0>:ud 0x40:ud {AccWrEn,I@3}
(W)     mov (1|M0) r3.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r10.1<1>:ud r10.1<0;1,0>:ud r3.0<0;1,0>:ud {I@1}
(W)     sync.nop null {$6.src}
(W)     addc (1|M0) r11.0<1>:ud r11.0<0;1,0>:ud 0x40:ud {AccWrEn,I@3}
(W)     mov (1|M0) r3.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r11.1<1>:ud r11.1<0;1,0>:ud r3.0<0;1,0>:ud {I@1}
(W)     sync.nop null {$7.src}
(W)     addc (1|M0) r12.0<1>:ud r12.0<0;1,0>:ud 0x40:ud {AccWrEn,I@3}
(W)     mov (1|M0) r3.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r12.1<1>:ud r12.1<0;1,0>:ud r3.0<0;1,0>:ud {I@1}
(W)     sync.nop null {$8.src}
(W)     addc (1|M0) r13.0<1>:ud r13.0<0;1,0>:ud 0x40:ud {AccWrEn,I@3}
(W)     mov (1|M0) r3.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r13.1<1>:ud r13.1<0;1,0>:ud r3.0<0;1,0>:ud {I@1}
(W)     sync.nop null {$9.src}
(W)     addc (1|M0) r14.0<1>:ud r14.0<0;1,0>:ud 0x40:ud {AccWrEn,I@3}
(W)     mov (1|M0) r3.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r14.1<1>:ud r14.1<0;1,0>:ud r3.0<0;1,0>:ud {I@1}
(W)     sync.nop null {$10.src}
(W)     addc (1|M0) r15.0<1>:ud r15.0<0;1,0>:ud 0x40:ud {AccWrEn,I@3}
(W)     mov (1|M0) r3.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r15.1<1>:ud r15.1<0;1,0>:ud r3.0<0;1,0>:ud {I@1}
(W)     sync.nop null {$11.src}
(W)     addc (1|M0) r16.0<1>:ud r16.0<0;1,0>:ud 0x40:ud {AccWrEn,I@3}
(W)     mov (1|M0) r3.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r16.1<1>:ud r16.1<0;1,0>:ud r3.0<0;1,0>:ud {I@1}
(W)     sync.nop null {$12.src}
(W)     addc (1|M0) r17.0<1>:ud r17.0<0;1,0>:ud 0x40:ud {AccWrEn,I@3}
(W)     mov (1|M0) r3.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r17.1<1>:ud r17.1<0;1,0>:ud r3.0<0;1,0>:ud {I@1}
(W)     sync.nop null {$13.src}
(W)     addc (1|M0) r18.0<1>:ud r18.0<0;1,0>:ud 0x40:ud {AccWrEn,I@3}
(W)     mov (1|M0) r3.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r18.1<1>:ud r18.1<0;1,0>:ud r3.0<0;1,0>:ud {I@1}
(W)     sync.nop null {$14.src}
(W)     addc (1|M0) r19.0<1>:ud r19.0<0;1,0>:ud 0x40:ud {AccWrEn,I@3}
(W)     mov (1|M0) r3.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r19.1<1>:ud r19.1<0;1,0>:ud r3.0<0;1,0>:ud {I@1}
(W)     sync.nop null {$15.src}
(W)     addc (1|M0) r20.0<1>:ud r20.0<0;1,0>:ud 0x40:ud {AccWrEn,I@3}
(W)     mov (1|M0) r3.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r20.1<1>:ud r20.1<0;1,0>:ud r3.0<0;1,0>:ud {I@1}
(W)     sync.nop null {$0.src}
(W)     addc (1|M0) r21.0<1>:ud r21.0<0;1,0>:ud 0x80:ud {AccWrEn,I@3}
(W)     mov (1|M0) r3.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r21.1<1>:ud r21.1<0;1,0>:ud r3.0<0;1,0>:ud {I@1}
(W)     sync.nop null {$1.src}
(W)     addc (1|M0) r22.0<1>:ud r22.0<0;1,0>:ud 0x80:ud {AccWrEn,I@3}
(W)     mov (1|M0) r3.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r22.1<1>:ud r22.1<0;1,0>:ud r3.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r3.4<1>:d r3.4<0;1,0>:d -1:w
(W)     cmp (8|M0) (ne)f0.0 null<1>:ud r3.4<0;1,0>:ud 0x0:ud {I@1}
(W&f0.0) jmpi LLoop {I@1}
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
(W)     sync.nop null {$0.src}
(W)     sync.nop null {$1.src}
(W)     add (8|M0) r63.0<1>:f r63.0<1;1,0>:f r64.0<1;1,0>:f
(W)     add (8|M0) r65.0<1>:f r65.0<1;1,0>:f r66.0<1;1,0>:f
(W)     add (8|M0) r67.0<1>:f r67.0<1;1,0>:f r68.0<1;1,0>:f
(W)     add (8|M0) r69.0<1>:f r69.0<1;1,0>:f r70.0<1;1,0>:f
(W)     add (8|M0) r71.0<1>:f r71.0<1;1,0>:f r72.0<1;1,0>:f
(W)     add (8|M0) r73.0<1>:f r73.0<1;1,0>:f r74.0<1;1,0>:f
(W)     add (8|M0) r75.0<1>:f r75.0<1;1,0>:f r76.0<1;1,0>:f
(W)     add (8|M0) r77.0<1>:f r77.0<1;1,0>:f r78.0<1;1,0>:f
(W)     mov (4|M0) r5.0<1>:ud r63.4<1;1,0>:ud {F@7}
(W)     mov (4|M0) r5.4<1>:ud r65.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r63.4<1>:ud r65.0<1;1,0>:ud {F@7}
(W)     add (8|M0) r63.0<1>:f r63.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r67.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r69.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r67.4<1>:ud r69.0<1;1,0>:ud {F@6}
(W)     add (8|M0) r67.0<1>:f r67.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r71.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r73.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r71.4<1>:ud r73.0<1;1,0>:ud {F@5}
(W)     add (8|M0) r71.0<1>:f r71.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r75.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r77.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r75.4<1>:ud r77.0<1;1,0>:ud {F@4}
(W)     add (8|M0) r75.0<1>:f r75.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r63.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r67.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r63.2<4;2,1>:ud {A@4}
(W)     mov (4|M0) r6.4<1>:ud r67.2<4;2,1>:ud {A@1}
(W)     add (8|M0) r63.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r71.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r75.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r71.2<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.4<1>:ud r75.2<4;2,1>:ud {A@1}
(W)     add (8|M0) r71.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r63.0<2;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r71.0<2;1,0>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r63.1<2;1,0>:ud {A@1}
(W)     mov (4|M0) r6.4<1>:ud r71.1<2;1,0>:ud {A@1}
(W)     add (8|M0) r9.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {I@1}
(W)     add (8|M0) r79.0<1>:f r79.0<1;1,0>:f r80.0<1;1,0>:f
(W)     add (8|M0) r81.0<1>:f r81.0<1;1,0>:f r82.0<1;1,0>:f
(W)     add (8|M0) r83.0<1>:f r83.0<1;1,0>:f r84.0<1;1,0>:f
(W)     add (8|M0) r85.0<1>:f r85.0<1;1,0>:f r86.0<1;1,0>:f
(W)     add (8|M0) r87.0<1>:f r87.0<1;1,0>:f r88.0<1;1,0>:f
(W)     add (8|M0) r89.0<1>:f r89.0<1;1,0>:f r90.0<1;1,0>:f
(W)     add (8|M0) r91.0<1>:f r91.0<1;1,0>:f r92.0<1;1,0>:f
(W)     add (8|M0) r93.0<1>:f r93.0<1;1,0>:f r94.0<1;1,0>:f
(W)     mov (4|M0) r5.0<1>:ud r79.4<1;1,0>:ud {A@3}
(W)     mov (4|M0) r5.4<1>:ud r81.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r79.4<1>:ud r81.0<1;1,0>:ud {F@7}
(W)     add (8|M0) r79.0<1>:f r79.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r83.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r85.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r83.4<1>:ud r85.0<1;1,0>:ud {F@6}
(W)     add (8|M0) r83.0<1>:f r83.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r87.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r89.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r87.4<1>:ud r89.0<1;1,0>:ud {F@5}
(W)     add (8|M0) r87.0<1>:f r87.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r91.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r93.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r91.4<1>:ud r93.0<1;1,0>:ud {F@4}
(W)     add (8|M0) r91.0<1>:f r91.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r79.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r83.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r79.2<4;2,1>:ud {A@4}
(W)     mov (4|M0) r6.4<1>:ud r83.2<4;2,1>:ud {A@1}
(W)     add (8|M0) r79.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r87.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r91.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r87.2<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.4<1>:ud r91.2<4;2,1>:ud {A@1}
(W)     add (8|M0) r87.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r79.0<2;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r87.0<2;1,0>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r79.1<2;1,0>:ud {A@1}
(W)     mov (4|M0) r6.4<1>:ud r87.1<2;1,0>:ud {A@1}
(W)     add (8|M0) r10.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {I@1}
(W)     add (8|M0) r95.0<1>:f r95.0<1;1,0>:f r96.0<1;1,0>:f
(W)     add (8|M0) r97.0<1>:f r97.0<1;1,0>:f r98.0<1;1,0>:f
(W)     add (8|M0) r99.0<1>:f r99.0<1;1,0>:f r100.0<1;1,0>:f
(W)     add (8|M0) r101.0<1>:f r101.0<1;1,0>:f r102.0<1;1,0>:f
(W)     add (8|M0) r103.0<1>:f r103.0<1;1,0>:f r104.0<1;1,0>:f
(W)     add (8|M0) r105.0<1>:f r105.0<1;1,0>:f r106.0<1;1,0>:f
(W)     add (8|M0) r107.0<1>:f r107.0<1;1,0>:f r108.0<1;1,0>:f
(W)     add (8|M0) r109.0<1>:f r109.0<1;1,0>:f r110.0<1;1,0>:f
(W)     mov (4|M0) r5.0<1>:ud r95.4<1;1,0>:ud {A@3}
(W)     mov (4|M0) r5.4<1>:ud r97.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r95.4<1>:ud r97.0<1;1,0>:ud {F@7}
(W)     add (8|M0) r95.0<1>:f r95.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r99.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r101.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r99.4<1>:ud r101.0<1;1,0>:ud {F@6}
(W)     add (8|M0) r99.0<1>:f r99.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r103.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r105.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r103.4<1>:ud r105.0<1;1,0>:ud {F@5}
(W)     add (8|M0) r103.0<1>:f r103.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r107.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r109.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r107.4<1>:ud r109.0<1;1,0>:ud {F@4}
(W)     add (8|M0) r107.0<1>:f r107.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r95.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r99.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r95.2<4;2,1>:ud {A@4}
(W)     mov (4|M0) r6.4<1>:ud r99.2<4;2,1>:ud {A@1}
(W)     add (8|M0) r95.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r103.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r107.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r103.2<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.4<1>:ud r107.2<4;2,1>:ud {A@1}
(W)     add (8|M0) r103.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r95.0<2;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r103.0<2;1,0>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r95.1<2;1,0>:ud {A@1}
(W)     mov (4|M0) r6.4<1>:ud r103.1<2;1,0>:ud {A@1}
(W)     add (8|M0) r11.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {I@1}
(W)     add (8|M0) r111.0<1>:f r111.0<1;1,0>:f r112.0<1;1,0>:f
(W)     add (8|M0) r113.0<1>:f r113.0<1;1,0>:f r114.0<1;1,0>:f
(W)     add (8|M0) r115.0<1>:f r115.0<1;1,0>:f r116.0<1;1,0>:f
(W)     add (8|M0) r117.0<1>:f r117.0<1;1,0>:f r118.0<1;1,0>:f
(W)     add (8|M0) r119.0<1>:f r119.0<1;1,0>:f r120.0<1;1,0>:f
(W)     add (8|M0) r121.0<1>:f r121.0<1;1,0>:f r122.0<1;1,0>:f
(W)     add (8|M0) r123.0<1>:f r123.0<1;1,0>:f r124.0<1;1,0>:f
(W)     add (8|M0) r125.0<1>:f r125.0<1;1,0>:f r126.0<1;1,0>:f
(W)     mov (4|M0) r5.0<1>:ud r111.4<1;1,0>:ud {A@3}
(W)     mov (4|M0) r5.4<1>:ud r113.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r111.4<1>:ud r113.0<1;1,0>:ud {F@7}
(W)     add (8|M0) r111.0<1>:f r111.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r115.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r117.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r115.4<1>:ud r117.0<1;1,0>:ud {F@6}
(W)     add (8|M0) r115.0<1>:f r115.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r119.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r121.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r119.4<1>:ud r121.0<1;1,0>:ud {F@5}
(W)     add (8|M0) r119.0<1>:f r119.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r123.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r125.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r123.4<1>:ud r125.0<1;1,0>:ud {F@4}
(W)     add (8|M0) r123.0<1>:f r123.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r111.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r115.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r111.2<4;2,1>:ud {A@4}
(W)     mov (4|M0) r6.4<1>:ud r115.2<4;2,1>:ud {A@1}
(W)     add (8|M0) r111.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r119.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r123.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r119.2<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.4<1>:ud r123.2<4;2,1>:ud {A@1}
(W)     add (8|M0) r119.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r111.0<2;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r119.0<2;1,0>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r111.1<2;1,0>:ud {A@1}
(W)     mov (4|M0) r6.4<1>:ud r119.1<2;1,0>:ud {A@1}
(W)     add (8|M0) r12.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {I@1}
(W)     mul (1|M0) r107.0<1>:ud r2.0<0;1,0>:ud r4.2<0;1,0>:uw
(W)     mul (1|M0) r107.1<1>:ud r2.0<0;1,0>:ud r4.3<0;1,0>:uw {I@1}
(W)     shl (1|M0) r107.1<1>:ud r107.1<0;1,0>:ud 16:w {I@1}
(W)     add (1|M0) r107.0<1>:ud r107.0<0;1,0>:ud r107.1<0;1,0>:ud {I@1}
(W)     add (1|M0) r107.0<1>:ud r107.0<0;1,0>:ud r4.0<0;1,0>:ud {I@1}
(W)     shl (1|M0) r107.2<1>:ud r107.0<0;1,0>:ud 2:w {I@1}
(W)     shr (1|M0) r107.3<1>:ud r107.0<0;1,0>:ud 30:w {I@1}
(W)     addc (1|M0) r108.0<1>:ud r107.2<0;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r109.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r109.0<1>:ud r109.0<0;1,0>:ud r107.3<0;1,0>:ud {I@1}
(W)     add (1|M0) r108.1<1>:ud r109.0<0;1,0>:ud r1.5<0;1,0>:ud {I@1}
(W)     shl (1|M0) r107.4<1>:ud r2.0<0;1,0>:ud 2:w {I@5}  // bytes from one token to the next
(W)     shr (1|M0) r107.5<1>:ud r2.0<0;1,0>:ud 30:w {I@1}
(W)     cmp (8|M0) (lt)f1.0 null<1>:ud r107.4<0;1,0>:ud 0x20:ud {I@1}
(W)     add (1|M0) r107.4<1>:d r107.4<0;1,0>:d -32:w {I@2}
(W&f1.0) add (1|M0) r107.5<1>:d r107.5<0;1,0>:d -1:w {I@1}
(W)     add (1|M0) r107.6<1>:d r1.6<0;1,0>:d -r4.1<0;1,0>:d {I@1}  // tokens left
(W)     add (1|M0) r107.7<1>:d r2.0<0;1,0>:d -r4.0<0;1,0>:d {I@1}  // rows left
(W)     mov (8|M0) r110.0<1>:uw 0x76543210:uv
(W)     mov (8|M0) r110.0<1>:ud r110.0<1;1,0>:uw {I@1}
(W)     shl (8|M0) r111.0<1>:ud r110.0<1;1,0>:ud 2:w {A@1}
(W)     sel (1|M0) (lt)f0.0 r109.7<1>:d r107.7<0;1,0>:d 0x8:w {I@4}
(W)     mov (2|M0) r119.0<1>:ud r108.0<1;1,0>:ud {A@2}
(W)     cmp (8|M0) (gt)f1.0 null<1>:d r107.6<0;1,0>:d 0x0:w {I@6}
(W&f1.0) cmp (8|M0) (ge)f1.0 null<1>:d r107.7<0;1,0>:d 0x8:w {I@1}
(W&f1.0) send.ugm (1|M0) null r119 r9:1 0x0 0x0204C584 {A@1,$0} // store.ugm.d32x8t.a64
(W)     cmp (8|M0) (gt)f1.0 null<1>:d r107.6<0;1,0>:d 0x0:w {I@1}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:d r107.7<0;1,0>:d 0x8:w {I@1}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:d r110.0<1;1,0>:d r109.7<0;1,0>:d {I@1}
(W)     addc (8|M0) r112.0<1>:ud r111.0<1;1,0>:ud r108.0<0;1,0>:ud {AccWrEn,A@3}
(W)     mov (8|M0) r113.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r113.0<1>:ud r113.0<1;1,0>:ud r108.1<0;1,0>:ud {I@1}
(W)     mov (4|M0) r115.0<2>:ud r112.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r115.1<2>:ud r113.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r116.0<2>:ud r112.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r116.1<2>:ud r113.4<1;1,0>:ud {I@1}
(W)     sync.nop null {$0.src}
(W&f1.0) send.ugm (8|M0) null r115 r9:1 0x0 0x04040584 {A@1,$0} // store.ugm.d32.a64
(W)     addc (1|M0) r108.0<1>:ud r108.0<0;1,0>:ud 0x20:ud {AccWrEn,I@7}
(W)     mov (1|M0) r109.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r108.1<1>:ud r108.1<0;1,0>:ud r109.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r107.7<1>:d r107.7<0;1,0>:d -8:w {I@7}  // rows left from this block on
(W)     sel (1|M0) (lt)f0.0 r109.7<1>:d r107.7<0;1,0>:d 0x8:w {I@1}
(W)     mov (2|M0) r120.0<1>:ud r108.0<1;1,0>:ud {I@3}
(W)     cmp (8|M0) (gt)f1.0 null<1>:d r107.6<0;1,0>:d 0x0:w {I@3}
(W&f1.0) cmp (8|M0) (ge)f1.0 null<1>:d r107.7<0;1,0>:d 0x8:w {I@1}
(W&f1.0) send.ugm (1|M0) null r120 r10:1 0x0 0x0204C584 {A@1,$1} // store.ugm.d32x8t.a64
(W)     cmp (8|M0) (gt)f1.0 null<1>:d r107.6<0;1,0>:d 0x0:w {I@1}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:d r107.7<0;1,0>:d 0x8:w {I@1}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:d r110.0<1;1,0>:d r109.7<0;1,0>:d {I@1}
(W)     addc (8|M0) r112.0<1>:ud r111.0<1;1,0>:ud r108.0<0;1,0>:ud {AccWrEn,I@7}
(W)     mov (8|M0) r113.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r113.0<1>:ud r113.0<1;1,0>:ud r108.1<0;1,0>:ud {I@1}
(W)     sync.nop null {$0.src}
(W)     mov (4|M0) r115.0<2>:ud r112.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r115.1<2>:ud r113.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r116.0<2>:ud r112.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r116.1<2>:ud r113.4<1;1,0>:ud {I@1}
(W)     sync.nop null {$1.src}
(W&f1.0) send.ugm (8|M0) null r115 r10:1 0x0 0x04040584 {A@1,$1} // store.ugm.d32.a64
(W)     addc (1|M0) r108.0<1>:ud r108.0<0;1,0>:ud r107.4<0;1,0>:ud {AccWrEn,I@7}
(W)     mov (1|M0) r109.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r109.0<1>:ud r109.0<0;1,0>:ud r107.5<0;1,0>:ud {I@1}
(W)     add (1|M0) r108.1<1>:ud r108.1<0;1,0>:ud r109.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r107.7<1>:d r107.7<0;1,0>:d 8:w {I@7}  // rows left from this block on
(W)     sel (1|M0) (lt)f0.0 r109.7<1>:d r107.7<0;1,0>:d 0x8:w {I@1}
(W)     mov (2|M0) r121.0<1>:ud r108.0<1;1,0>:ud {I@3}
(W)     cmp (8|M0) (gt)f1.0 null<1>:d r107.6<0;1,0>:d 0x1:w {I@3}
(W&f1.0) cmp (8|M0) (ge)f1.0 null<1>:d r107.7<0;1,0>:d 0x8:w {I@1}
(W&f1.0) send.ugm (1|M0) null r121 r11:1 0x0 0x0204C584 {A@1,$2} // store.ugm.d32x8t.a64
(W)     cmp (8|M0) (gt)f1.0 null<1>:d r107.6<0;1,0>:d 0x1:w {I@1}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:d r107.7<0;1,0>:d 0x8:w {I@1}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:d r110.0<1;1,0>:d r109.7<0;1,0>:d {I@1}
(W)     addc (8|M0) r112.0<1>:ud r111.0<1;1,0>:ud r108.0<0;1,0>:ud {AccWrEn,I@7}
(W)     mov (8|M0) r113.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r113.0<1>:ud r113.0<1;1,0>:ud r108.1<0;1,0>:ud {I@1}
(W)     sync.nop null {$1.src}
(W)     mov (4|M0) r115.0<2>:ud r112.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r115.1<2>:ud r113.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r116.0<2>:ud r112.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r116.1<2>:ud r113.4<1;1,0>:ud {I@1}
(W)     sync.nop null {$2.src}
(W&f1.0) send.ugm (8|M0) null r115 r11:1 0x0 0x04040584 {A@1,$2} // store.ugm.d32.a64
(W)     addc (1|M0) r108.0<1>:ud r108.0<0;1,0>:ud 0x20:ud {AccWrEn,I@7}
(W)     mov (1|M0) r109.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r108.1<1>:ud r108.1<0;1,0>:ud r109.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r107.7<1>:d r107.7<0;1,0>:d -8:w {I@7}  // rows left from this block on
(W)     sel (1|M0) (lt)f0.0 r109.7<1>:d r107.7<0;1,0>:d 0x8:w {I@1}
(W)     mov (2|M0) r122.0<1>:ud r108.0<1;1,0>:ud {I@3}
(W)     cmp (8|M0) (gt)f1.0 null<1>:d r107.6<0;1,0>:d 0x1:w {I@3}
(W&f1.0) cmp (8|M0) (ge)f1.0 null<1>:d r107.7<0;1,0>:d 0x8:w {I@1}
(W&f1.0) send.ugm (1|M0) null r122 r12:1 0x0 0x0204C584 {A@1,$3} // store.ugm.d32x8t.a64
(W)     cmp (8|M0) (gt)f1.0 null<1>:d r107.6<0;1,0>:d 0x1:w {I@1}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:d r107.7<0;1,0>:d 0x8:w {I@1}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:d r110.0<1;1,0>:d r109.7<0;1,0>:d {I@1}
(W)     addc (8|M0) r112.0<1>:ud r111.0<1;1,0>:ud r108.0<0;1,0>:ud {AccWrEn,I@7}
(W)     mov (8|M0) r113.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r113.0<1>:ud r113.0<1;1,0>:ud r108.1<0;1,0>:ud {I@1}
(W)     sync.nop null {$2.src}
(W)     mov (4|M0) r115.0<2>:ud r112.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r115.1<2>:ud r113.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r116.0<2>:ud r112.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r116.1<2>:ud r113.4<1;1,0>:ud {I@1}
(W)     sync.nop null {$3.src}
(W&f1.0) send.ugm (8|M0) null r115 r12:1 0x0 0x04040584 {A@1,$3} // store.ugm.d32.a64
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
