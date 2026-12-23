L0:
// 32 channels a thread with block loads and one block store a stream. Grid: (hidden/512 rounded up, tokens).
// ids are uint indices; Q5_K table and token-major residual pointers use byte addresses.
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x20:ud              {I@2}
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mad (1|M0)               r127.2<1>:ud  r127.2<0;0>:ud    r127.0<0;0>:uw    0x60:uw              {I@1}
(W)     mov (8|M0)               r4.0<1>:ud    r1.0<1;1,0>:ud
(W)     send.dc0 (8|M0)          r1       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:uw              {$0.src}
(W)     send.dc0 (8|M0)          r3       r127    null:0  0x0            0x021842FD           {A@1,$1} // wr:1h+0, rd:1; oword aligned block read x2
        nop
        nop
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                              {$1.src}
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x021842FD           {A@1,$2} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r2.0<1>:ud    r0.0<1;1,0>:ud                   {$0.dst}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     sync.nop null {A@1}
(W)     sync.nop null {$1.dst}
(W)     sync.nop null {$2.dst}
(W)     shl (1|M0) r6.0<1>:ud r2.1<0;1,0>:ud 4:w
(W)     shr (1|M0) r6.1<1>:ud r1.0<0;1,0>:uw 3:w
(W)     add (1|M0) r6.0<1>:ud r6.0<0;1,0>:ud r6.1<0;1,0>:ud {I@1}
(W)     shl (1|M0) r6.0<1>:ud r6.0<0;1,0>:ud 5:w {I@1}  // first channel
(W)     shl (1|M0) r7.0<1>:ud r2.6<0;1,0>:ud 2:w
(W)     addc (1|M0) r10.0<1>:ud r4.4<0;1,0>:ud r7.0<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r8.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r10.1<1>:ud r8.0<0;1,0>:ud r4.5<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r9 r10 null:0 0x0 0x02108580 {A@1,$3} // load.ugm.d32x1t.a64: token id
(W)     mul (1|M0) r18.0<1>:ud r2.6<0;1,0>:ud r5.6<0;1,0>:uw
(W)     mul (1|M0) r18.0<1>:ud r18.0<0;1,0>:ud r5.4<0;1,0>:uw {I@1}
(W)     add (1|M0) r18.0<1>:ud r18.0<0;1,0>:ud r6.0<0;1,0>:ud {I@1}
(W)     shl (1|M0) r19.0<1>:ud r18.0<0;1,0>:ud 2:w {I@1}
(W)     shr (1|M0) r19.1<1>:ud r18.0<0;1,0>:ud 30:w {I@2}
(W)     add (1|M0) r19.1<1>:ud r19.1<0;1,0>:ud r5.1<0;1,0>:ud {I@1}
(W)     addc (1|M0) r26.0<1>:ud r19.0<0;1,0>:ud r5.0<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r27.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r26.1<1>:ud r27.0<0;1,0>:ud r19.1<0;1,0>:ud {I@1}
(W)     shl (1|M0) r3.5<1>:ud r5.2<0;1,0>:ud 2:w  // bytes from one stream to the next
(W)     shr (1|M0) r3.3<1>:ud r5.2<0;1,0>:ud 8:w  // blocks a row
(W)     shr (1|M0) r6.1<1>:ud r6.0<0;1,0>:ud 8:w  // block
(W)     shr (1|M0) r6.2<1>:ud r6.0<0;1,0>:ud 5:w
(W)     and (1|M0) r6.2<1>:ud r6.2<0;1,0>:ud 0x7:ud {I@1}  // sub-block j
(W)     and (1|M0) r6.3<1>:ud r6.0<0;1,0>:ud 0x1F:ud  // first value in it
(W)     shr (1|M0) r6.4<1>:ud r6.2<0;1,0>:ud 1:w {I@2}
(W)     shl (1|M0) r6.4<1>:ud r6.4<0;1,0>:ud 5:w {I@1}
(W)     add3 (1|M0) r6.4<1>:ud r6.4<0;0>:ud r6.3<0;0>:ud 0x30:uw {I@1}  // nibble offset
(W)     add (1|M0) r6.3<1>:ud r6.3<0;1,0>:ud 0x10:ud {I@1}  // fifth-bit offset
(W)     and (1|M0) r6.5<1>:ud r6.2<0;1,0>:ud 0x1:ud
(W)     shl (1|M0) r6.5<1>:ud r6.5<0;1,0>:ud 2:w {I@1}  // nibble shift
(W)     and (1|M0) r6.6<1>:ud r6.2<0;1,0>:ud 0x3:ud
(W)     shl (1|M0) r6.6<1>:ud r6.6<0;1,0>:ud 3:w {I@1}  // scale byte shift
(W)     cmp (8|M0) (ge)f0.1 null<1>:ud r6.2<0;1,0>:ud 0x4:ud
(W)     cmp (8|M0) (lt)f1.0 null<1>:ud r6.0<0;1,0>:ud r5.2<0;1,0>:ud  // f1.0: this thread writes
(W&f1.0) cmp (8|M0) (ne)f1.0 null<1>:ud r5.3<0;1,0>:ud 0x0:ud {I@1}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:ud r9.0<0;1,0>:ud r5.4<0;1,0>:ud {$3.dst}
(W)     mul (1|M0) r11.0<1>:ud r9.0<0;1,0>:ud r3.6<0;1,0>:uw {I@1}
(W)     add (1|M0) r11.0<1>:ud r11.0<0;1,0>:ud r6.1<0;1,0>:ud {I@1}
(W&~f1.0) mov (1|M0) r11.0<1>:ud 0x0:ud {I@1}
(W)     mul (1|M0) acc0.0<1>:ud r11.0<0;1,0>:ud 0xB0:uw {I@1}
(W)     mach (1|M0) r13.0<1>:ud r11.0<0;1,0>:ud 0xB0:ud {AccWrEn}
(W)     mov (1|M0) r12.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r12.1<1>:ud r13.0<0;1,0>:ud r4.7<0;1,0>:ud {I@2}
(W)     addc (1|M0) r14.0<1>:ud r12.0<0;1,0>:ud r4.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r15.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r14.1<1>:ud r15.0<0;1,0>:ud r12.1<0;1,0>:ud {I@1}
(W)     addc (1|M0) r16.0<1>:ud r14.0<0;1,0>:ud r6.3<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r15.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r16.1<1>:ud r15.0<0;1,0>:ud r14.1<0;1,0>:ud {I@1}
(W)     addc (1|M0) r17.0<1>:ud r14.0<0;1,0>:ud r6.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r15.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r17.1<1>:ud r15.0<0;1,0>:ud r14.1<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r20 r14 null:0 0x0 0x0210B580 {A@1,$4} // load.ugm.d32x4t.a64: d, dmin, scales
(W)     send.ugm (1|M0) r21 r16 null:0 0x0 0x0210C580 {A@1,$5} // load.ugm.d32x8t.a64: fifth bits
(W)     send.ugm (1|M0) r22 r17 null:0 0x0 0x0210C580 {A@1,$6} // load.ugm.d32x8t.a64: nibbles
(W)     sync.nop null {$4.dst}
(W)     shr (1|M0) r31.0<1>:ud r20.1<0;1,0>:ud r6.6<0;1,0>:ud
(W)     shr (1|M0) r32.0<1>:ud r20.2<0;1,0>:ud r6.6<0;1,0>:ud
(W)     shr (1|M0) r33.0<1>:ud r20.3<0;1,0>:ud r6.6<0;1,0>:ud
(W)     and (1|M0) r31.0<1>:ud r31.0<0;1,0>:ud 0xFF:ud {I@3}
(W)     and (1|M0) r32.0<1>:ud r32.0<0;1,0>:ud 0xFF:ud {I@3}
(W)     and (1|M0) r33.0<1>:ud r33.0<0;1,0>:ud 0xFF:ud {I@3}
(W)     and (1|M0) r34.0<1>:ud r31.0<0;1,0>:ud 0x3F:ud {I@3}
(W)     and (1|M0) r34.1<1>:ud r32.0<0;1,0>:ud 0x3F:ud {I@3}
(W)     shr (1|M0) r31.0<1>:ud r31.0<0;1,0>:ud 6:w
(W)     shr (1|M0) r32.0<1>:ud r32.0<0;1,0>:ud 6:w
(W)     shl (1|M0) r31.0<1>:ud r31.0<0;1,0>:ud 4:w {I@2}
(W)     shl (1|M0) r32.0<1>:ud r32.0<0;1,0>:ud 4:w {I@2}
(W)     and (1|M0) r28.0<1>:ud r33.0<0;1,0>:ud 0xF:ud
(W)     shr (1|M0) r33.0<1>:ud r33.0<0;1,0>:ud 4:w
(W&f0.1) or (1|M0) r34.0<1>:ud r31.0<0;1,0>:ud r28.0<0;1,0>:ud {I@2}
(W&f0.1) or (1|M0) r34.1<1>:ud r32.0<0;1,0>:ud r33.0<0;1,0>:ud {I@2}
(W)     mov (2|M0) r30.0<1>:f r20.0<1;1,0>:hf
(W)     mov (2|M0) r36.0<1>:f r34.0<1;1,0>:ud {I@1}
(W)     mul (2|M0) r38.0<1>:f r36.0<1;1,0>:f r30.0<1;1,0>:f {F@1}  // d * scale, dmin * minimum
(W)     sync.nop null {$5.dst}
(W)     sync.nop null {$6.dst}
(W)     mov (8|M0) r40.0<1>:uw r21.0<1;1,0>:ub
(W)     mov (8|M0) r44.0<1>:uw r22.0<1;1,0>:ub
(W)     mov (8|M0) r41.0<1>:uw r21.8<1;1,0>:ub
(W)     mov (8|M0) r45.0<1>:uw r22.8<1;1,0>:ub
(W)     mov (8|M0) r42.0<1>:uw r21.16<1;1,0>:ub
(W)     mov (8|M0) r46.0<1>:uw r22.16<1;1,0>:ub
(W)     mov (8|M0) r43.0<1>:uw r21.24<1;1,0>:ub
(W)     mov (8|M0) r47.0<1>:uw r22.24<1;1,0>:ub
(W)     shl (8|M0) r40.0<1>:uw r40.0<1;1,0>:uw 4:w {I@1}
(W)     shl (8|M0) r41.0<1>:uw r41.0<1;1,0>:uw 4:w {I@1}
(W)     shl (8|M0) r42.0<1>:uw r42.0<1;1,0>:uw 4:w {I@1}
(W)     shl (8|M0) r43.0<1>:uw r43.0<1;1,0>:uw 4:w {I@1}
(W)     shr (8|M0) r40.0<1>:uw r40.0<1;1,0>:uw r6.4<0;1,0>:uw {I@1}
(W)     shr (8|M0) r44.0<1>:uw r44.0<1;1,0>:uw r6.10<0;1,0>:uw
(W)     shr (8|M0) r41.0<1>:uw r41.0<1;1,0>:uw r6.4<0;1,0>:uw {I@1}
(W)     shr (8|M0) r45.0<1>:uw r45.0<1;1,0>:uw r6.10<0;1,0>:uw
(W)     shr (8|M0) r42.0<1>:uw r42.0<1;1,0>:uw r6.4<0;1,0>:uw {I@1}
(W)     shr (8|M0) r46.0<1>:uw r46.0<1;1,0>:uw r6.10<0;1,0>:uw
(W)     shr (8|M0) r43.0<1>:uw r43.0<1;1,0>:uw r6.4<0;1,0>:uw {I@1}
(W)     shr (8|M0) r47.0<1>:uw r47.0<1;1,0>:uw r6.10<0;1,0>:uw
(W)     and (8|M0) r44.0<1>:uw r44.0<1;1,0>:uw 15:w {I@1}
(W)     and (8|M0) r45.0<1>:uw r45.0<1;1,0>:uw 15:w {I@1}
(W)     and (8|M0) r46.0<1>:uw r46.0<1;1,0>:uw 15:w {I@1}
(W)     and (8|M0) r47.0<1>:uw r47.0<1;1,0>:uw 15:w {I@1}
(W)     bfn.0xEA (8|M0) r44.0<1>:uw r44.0<1;0>:uw r40.0<1;0>:uw 16:w {I@1} // s0|s1&s2
(W)     bfn.0xEA (8|M0) r45.0<1>:uw r45.0<1;0>:uw r41.0<1;0>:uw 16:w {I@1} // s0|s1&s2
(W)     bfn.0xEA (8|M0) r46.0<1>:uw r46.0<1;0>:uw r42.0<1;0>:uw 16:w {I@1} // s0|s1&s2
(W)     bfn.0xEA (8|M0) r47.0<1>:uw r47.0<1;0>:uw r43.0<1;0>:uw 16:w {I@1} // s0|s1&s2
(W)     mov (8|M0) r60.0<1>:ud r44.0<1;1,0>:uw {I@1}
(W)     mov (8|M0) r61.0<1>:ud r45.0<1;1,0>:uw {I@1}
(W)     mov (8|M0) r62.0<1>:ud r46.0<1;1,0>:uw {I@1}
(W)     mov (8|M0) r63.0<1>:ud r47.0<1;1,0>:uw {I@1}
(W)     mov (8|M0) r60.0<1>:f r60.0<1;1,0>:ud {I@1}
(W)     mov (8|M0) r61.0<1>:f r61.0<1;1,0>:ud {I@1}
(W)     mov (8|M0) r62.0<1>:f r62.0<1;1,0>:ud {I@1}
(W)     mov (8|M0) r63.0<1>:f r63.0<1;1,0>:ud {I@1}
(W)     mad (8|M0) r60.0<1>:f -r38.1<0;0>:f r60.0<1;0>:f r38.0<0>:f {F@1}
(W)     mad (8|M0) r61.0<1>:f -r38.1<0;0>:f r61.0<1;0>:f r38.0<0>:f {F@1}
(W)     mad (8|M0) r62.0<1>:f -r38.1<0;0>:f r62.0<1;0>:f r38.0<0>:f {F@1}
(W)     mad (8|M0) r63.0<1>:f -r38.1<0;0>:f r63.0<1;0>:f r38.0<0>:f {F@1}
(W)     sel (1|M0) (ge)f0.0 r6.7<1>:ud r5.3<0;1,0>:ud 0x1:ud
LStream:
(W)     sync.nop null {$7.src}
(W)     mov (2|M0) r29.0<1>:ud r26.0<1;1,0>:ud {I@1}
(W)     add (1|M0) r6.7<1>:d r6.7<0;1,0>:d -1:w
(W&f1.0) send.ugm (1|M0) null r29 r60:4 0x0 0x0204E584 {A@1,$7} // store.ugm.d32x32t.a64
(W)     cmp (8|M0) (ne)f0.0 null<1>:ud r6.7<0;1,0>:ud 0x0:ud {I@1}
(W)     addc (1|M0) r26.0<1>:ud r26.0<0;1,0>:ud r3.5<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r28.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r26.1<1>:ud r28.0<0;1,0>:ud r26.1<0;1,0>:ud {I@1}
(W&f0.0) jmpi LStream
(W)     mov (8|M0) r127.0<1>:ud r2.0<1;1,0>:ud
(W)     send.gtwy (1|M0) null r127 null:0 0x0 0x02000010 {EOT,A@1} // end of thread
L2400:
(W)     mov (16|M0)              null<1>:ud    0x7616FC53:ud
(W)     mov (16|M0)              null<1>:ud    0x59609186:ud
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
