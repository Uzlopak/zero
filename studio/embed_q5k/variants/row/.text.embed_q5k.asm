L0:
// One thread decodes a whole row, block after block. Grid: (1, tokens), group 8.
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
(W)     mov (1|M0) r6.0<1>:ud r2.1<0;1,0>:ud
(W)     mov (1|M0) r6.0<1>:ud 0x0:ud
(W)     shl (1|M0) r6.1<1>:ud r6.0<0;1,0>:ud 8:w {I@1}  // first channel of the block
(W)     cmp (8|M0) (lt)f1.0 null<1>:ud r6.1<0;1,0>:ud r5.2<0;1,0>:ud {I@1}  // f1.0: this thread writes
(W&f1.0) cmp (8|M0) (ne)f1.0 null<1>:ud r5.3<0;1,0>:ud 0x0:ud {I@1}
(W)     shl (1|M0) r3.1<1>:ud r2.6<0;1,0>:ud 2:w
(W)     addc (1|M0) r7.0<1>:ud r3.1<0;1,0>:ud r4.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r8.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     mov (1|M0) r10.0<1>:ud r7.0<0;1,0>:ud
(W)     add (1|M0) r10.1<1>:ud r8.0<0;1,0>:ud r4.5<0;1,0>:ud {I@2}
(W)     send.ugm (1|M0) r9 r10 null:0 0x0 0x02108580 {A@1,$3} // load.ugm.d32x1t.a64: token id
(W)     mul (1|M0) r18.0<1>:ud r2.6<0;1,0>:ud r5.6<0;1,0>:uw
(W)     mul (1|M0) r18.1<1>:ud r18.0<0;1,0>:ud r5.4<0;1,0>:uw {I@1}
(W)     add (1|M0) r18.1<1>:ud r18.1<0;1,0>:ud r6.1<0;1,0>:ud {I@1}
(W)     shl (1|M0) r19.0<1>:ud r18.1<0;1,0>:ud 2:w {I@1}
(W)     shr (1|M0) r19.1<1>:ud r18.1<0;1,0>:ud 30:w {I@2}
(W)     addc (1|M0) r26.0<1>:ud r19.0<0;1,0>:ud r5.0<0;1,0>:ud {AccWrEn,I@2}
(W)     mov (1|M0) r27.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r26.1<1>:ud r27.0<0;1,0>:ud r19.1<0;1,0>:ud {I@1}
(W)     add (1|M0) r26.1<1>:ud r26.1<0;1,0>:ud r5.1<0;1,0>:ud {I@1}
(W)     shl (1|M0) r3.5<1>:ud r5.2<0;1,0>:ud 2:w  // bytes from one stream to the next
(W)     shr (1|M0) r3.3<1>:ud r5.2<0;1,0>:ud 8:w  // blocks a row
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:ud r9.0<0;1,0>:ud r5.4<0;1,0>:ud {$3.dst}
(W)     mul (1|M0) r11.0<1>:ud r9.0<0;1,0>:ud r3.6<0;1,0>:uw {I@2}
(W)     add (1|M0) r11.0<1>:ud r11.0<0;1,0>:ud r6.0<0;1,0>:ud {I@1}
(W&~f1.0) mov (1|M0) r11.0<1>:ud 0x0:ud {I@1}  // read the first block instead
(W)     mul (1|M0) acc0.0<1>:ud r11.0<0;1,0>:ud 0xB0:uw {I@1}
(W)     mach (1|M0) r12.0<1>:ud r11.0<0;1,0>:ud 0xB0:ud {AccWrEn}
(W)     mov (1|M0) r13.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     addc (1|M0) r14.0<1>:ud r13.0<0;1,0>:ud r4.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r15.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r14.1<1>:ud r15.0<0;1,0>:ud r12.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r14.1<1>:ud r14.1<0;1,0>:ud r4.7<0;1,0>:ud {I@1}
LBlock:
(W)     addc (1|M0) r16.0<1>:ud r14.0<0;1,0>:ud 0x70:ud {AccWrEn,I@1}
(W)     mov (1|M0) r17.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r16.1<1>:ud r17.0<0;1,0>:ud r14.1<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r20 r14 null:0 0x0 0x0240E580 {A@1,$4} // load.ugm.d32x32t.a64: bytes 0-127
(W)     send.ugm (1|M0) r24 r16 null:0 0x0 0x0220D580 {$5} // load.ugm.d32x16t.a64: bytes 112-175
(W)     sync.nop null {$4.dst}
(W)     mov (4|M0) r31.0<1>:ud r20.4<1;1,0>:ub
(W)     mov (4|M0) r32.0<1>:ud r20.8<1;1,0>:ub
(W)     mov (4|M0) r33.0<1>:ud r20.12<1;1,0>:ub
(W)     and (4|M0) r34.0<1>:ud r31.0<1;1,0>:ud 0x3F:ud {I@3}
(W)     and (4|M0) r35.0<1>:ud r32.0<1;1,0>:ud 0x3F:ud {I@3}
(W)     shr (4|M0) r31.0<1>:ud r31.0<1;1,0>:ud 6:w
(W)     shr (4|M0) r32.0<1>:ud r32.0<1;1,0>:ud 6:w
(W)     shl (4|M0) r31.0<1>:ud r31.0<1;1,0>:ud 4:w {I@2}
(W)     shl (4|M0) r32.0<1>:ud r32.0<1;1,0>:ud 4:w {I@2}
(W)     and (4|M0) r28.0<1>:ud r33.0<1;1,0>:ud 0xF:ud
(W)     shr (4|M0) r33.0<1>:ud r33.0<1;1,0>:ud 4:w
(W)     or (4|M0) r34.4<1>:ud r31.0<1;1,0>:ud r28.0<1;1,0>:ud {I@2}
(W)     or (4|M0) r35.4<1>:ud r32.0<1;1,0>:ud r33.0<1;1,0>:ud {I@2}
(W)     mov (2|M0) r30.0<1>:f r20.0<1;1,0>:hf
(W)     mov (8|M0) r36.0<1>:f r34.0<1;1,0>:ud {I@2}
(W)     mov (8|M0) r37.0<1>:f r35.0<1;1,0>:ud {I@1}
(W)     mul (8|M0) r38.0<1>:f r36.0<1;1,0>:f r30.0<0;1,0>:f {F@2}  // d * scale
(W)     mul (8|M0) r39.0<1>:f r37.0<1;1,0>:f r30.1<0;1,0>:f {F@2}  // dmin * minimum
(W)     mov (8|M0) r40.0<1>:uw r20.16<1;1,0>:ub
(W)     mov (8|M0) r40.8<1>:uw r20.24<1;1,0>:ub
(W)     mov (8|M0) r41.0<1>:uw r21.0<1;1,0>:ub
(W)     mov (8|M0) r41.8<1>:uw r21.8<1;1,0>:ub
(W)     shl (8|M0) r40.0<1>:uw r40.0<1;1,0>:uw 4:w {I@4}
(W)     shl (8|M0) r40.8<1>:uw r40.8<1;1,0>:uw 4:w {I@4}
(W)     shl (8|M0) r41.0<1>:uw r41.0<1;1,0>:uw 4:w {I@4}
(W)     shl (8|M0) r41.8<1>:uw r41.8<1;1,0>:uw 4:w {I@4}
(W)     sync.nop null {$5.dst}
(W)     mov (8|M0) r42.0<1>:uw r21.16<1;1,0>:ub
(W)     mov (8|M0) r42.8<1>:uw r21.24<1;1,0>:ub
(W)     mov (8|M0) r43.0<1>:uw r22.0<1;1,0>:ub
(W)     mov (8|M0) r43.8<1>:uw r22.8<1;1,0>:ub
(W)     mov (8|M0) r44.0<1>:uw r22.16<1;1,0>:ub
(W)     mov (8|M0) r44.8<1>:uw r22.24<1;1,0>:ub
(W)     mov (8|M0) r45.0<1>:uw r23.0<1;1,0>:ub
(W)     mov (8|M0) r45.8<1>:uw r23.8<1;1,0>:ub
(W)     mov (8|M0) r46.0<1>:uw r24.0<1;1,0>:ub
(W)     mov (8|M0) r46.8<1>:uw r24.8<1;1,0>:ub
(W)     mov (8|M0) r47.0<1>:uw r24.16<1;1,0>:ub
(W)     mov (8|M0) r47.8<1>:uw r24.24<1;1,0>:ub
(W)     mov (8|M0) r48.0<1>:uw r25.0<1;1,0>:ub
(W)     mov (8|M0) r48.8<1>:uw r25.8<1;1,0>:ub
(W)     mov (8|M0) r49.0<1>:uw r25.16<1;1,0>:ub
(W)     mov (8|M0) r49.8<1>:uw r25.24<1;1,0>:ub
(W)     shr (8|M0) r108.0<1>:uw r40.0<1;1,0>:uw 0:w {I@7}
(W)     shr (8|M0) r108.8<1>:uw r40.8<1;1,0>:uw 0:w {I@7}
(W)     and (8|M0) r92.0<1>:uw r42.0<1;1,0>:uw 15:w {I@7}
(W)     and (8|M0) r92.8<1>:uw r42.8<1;1,0>:uw 15:w {I@7}
(W)     bfn.0xEA (8|M0) r92.0<1>:uw r92.0<1;0>:uw r108.0<1;0>:uw 16:w {I@2} // s0|s1&s2
(W)     bfn.0xEA (8|M0) r92.8<1>:uw r92.8<1;0>:uw r108.8<1;0>:uw 16:w {I@2}
(W)     shr (8|M0) r109.0<1>:uw r41.0<1;1,0>:uw 0:w {I@7}
(W)     shr (8|M0) r109.8<1>:uw r41.8<1;1,0>:uw 0:w {I@7}
(W)     and (8|M0) r93.0<1>:uw r43.0<1;1,0>:uw 15:w {I@7}
(W)     and (8|M0) r93.8<1>:uw r43.8<1;1,0>:uw 15:w {I@7}
(W)     bfn.0xEA (8|M0) r93.0<1>:uw r93.0<1;0>:uw r109.0<1;0>:uw 16:w {I@2} // s0|s1&s2
(W)     bfn.0xEA (8|M0) r93.8<1>:uw r93.8<1;0>:uw r109.8<1;0>:uw 16:w {I@2}
(W)     shr (8|M0) r108.0<1>:uw r40.0<1;1,0>:uw 1:w {I@7}
(W)     shr (8|M0) r108.8<1>:uw r40.8<1;1,0>:uw 1:w {I@7}
(W)     shr (8|M0) r94.0<1>:uw r42.0<1;1,0>:uw 4:w {I@7}
(W)     shr (8|M0) r94.8<1>:uw r42.8<1;1,0>:uw 4:w {I@7}
(W)     bfn.0xEA (8|M0) r94.0<1>:uw r94.0<1;0>:uw r108.0<1;0>:uw 16:w {I@2} // s0|s1&s2
(W)     bfn.0xEA (8|M0) r94.8<1>:uw r94.8<1;0>:uw r108.8<1;0>:uw 16:w {I@2}
(W)     shr (8|M0) r109.0<1>:uw r41.0<1;1,0>:uw 1:w {I@7}
(W)     shr (8|M0) r109.8<1>:uw r41.8<1;1,0>:uw 1:w {I@7}
(W)     shr (8|M0) r95.0<1>:uw r43.0<1;1,0>:uw 4:w {I@7}
(W)     shr (8|M0) r95.8<1>:uw r43.8<1;1,0>:uw 4:w {I@7}
(W)     bfn.0xEA (8|M0) r95.0<1>:uw r95.0<1;0>:uw r109.0<1;0>:uw 16:w {I@2} // s0|s1&s2
(W)     bfn.0xEA (8|M0) r95.8<1>:uw r95.8<1;0>:uw r109.8<1;0>:uw 16:w {I@2}
(W)     shr (8|M0) r108.0<1>:uw r40.0<1;1,0>:uw 2:w {I@7}
(W)     shr (8|M0) r108.8<1>:uw r40.8<1;1,0>:uw 2:w {I@7}
(W)     and (8|M0) r96.0<1>:uw r44.0<1;1,0>:uw 15:w {I@7}
(W)     and (8|M0) r96.8<1>:uw r44.8<1;1,0>:uw 15:w {I@7}
(W)     bfn.0xEA (8|M0) r96.0<1>:uw r96.0<1;0>:uw r108.0<1;0>:uw 16:w {I@2} // s0|s1&s2
(W)     bfn.0xEA (8|M0) r96.8<1>:uw r96.8<1;0>:uw r108.8<1;0>:uw 16:w {I@2}
(W)     shr (8|M0) r109.0<1>:uw r41.0<1;1,0>:uw 2:w {I@7}
(W)     shr (8|M0) r109.8<1>:uw r41.8<1;1,0>:uw 2:w {I@7}
(W)     and (8|M0) r97.0<1>:uw r45.0<1;1,0>:uw 15:w {I@7}
(W)     and (8|M0) r97.8<1>:uw r45.8<1;1,0>:uw 15:w {I@7}
(W)     bfn.0xEA (8|M0) r97.0<1>:uw r97.0<1;0>:uw r109.0<1;0>:uw 16:w {I@2} // s0|s1&s2
(W)     bfn.0xEA (8|M0) r97.8<1>:uw r97.8<1;0>:uw r109.8<1;0>:uw 16:w {I@2}
(W)     shr (8|M0) r108.0<1>:uw r40.0<1;1,0>:uw 3:w {I@7}
(W)     shr (8|M0) r108.8<1>:uw r40.8<1;1,0>:uw 3:w {I@7}
(W)     shr (8|M0) r98.0<1>:uw r44.0<1;1,0>:uw 4:w {I@7}
(W)     shr (8|M0) r98.8<1>:uw r44.8<1;1,0>:uw 4:w {I@7}
(W)     bfn.0xEA (8|M0) r98.0<1>:uw r98.0<1;0>:uw r108.0<1;0>:uw 16:w {I@2} // s0|s1&s2
(W)     bfn.0xEA (8|M0) r98.8<1>:uw r98.8<1;0>:uw r108.8<1;0>:uw 16:w {I@2}
(W)     shr (8|M0) r109.0<1>:uw r41.0<1;1,0>:uw 3:w {I@7}
(W)     shr (8|M0) r109.8<1>:uw r41.8<1;1,0>:uw 3:w {I@7}
(W)     shr (8|M0) r99.0<1>:uw r45.0<1;1,0>:uw 4:w {I@7}
(W)     shr (8|M0) r99.8<1>:uw r45.8<1;1,0>:uw 4:w {I@7}
(W)     bfn.0xEA (8|M0) r99.0<1>:uw r99.0<1;0>:uw r109.0<1;0>:uw 16:w {I@2} // s0|s1&s2
(W)     bfn.0xEA (8|M0) r99.8<1>:uw r99.8<1;0>:uw r109.8<1;0>:uw 16:w {I@2}
(W)     shr (8|M0) r108.0<1>:uw r40.0<1;1,0>:uw 4:w {I@7}
(W)     shr (8|M0) r108.8<1>:uw r40.8<1;1,0>:uw 4:w {I@7}
(W)     and (8|M0) r100.0<1>:uw r46.0<1;1,0>:uw 15:w {I@7}
(W)     and (8|M0) r100.8<1>:uw r46.8<1;1,0>:uw 15:w {I@7}
(W)     bfn.0xEA (8|M0) r100.0<1>:uw r100.0<1;0>:uw r108.0<1;0>:uw 16:w {I@2} // s0|s1&s2
(W)     bfn.0xEA (8|M0) r100.8<1>:uw r100.8<1;0>:uw r108.8<1;0>:uw 16:w {I@2}
(W)     shr (8|M0) r109.0<1>:uw r41.0<1;1,0>:uw 4:w {I@7}
(W)     shr (8|M0) r109.8<1>:uw r41.8<1;1,0>:uw 4:w {I@7}
(W)     and (8|M0) r101.0<1>:uw r47.0<1;1,0>:uw 15:w {I@7}
(W)     and (8|M0) r101.8<1>:uw r47.8<1;1,0>:uw 15:w {I@7}
(W)     bfn.0xEA (8|M0) r101.0<1>:uw r101.0<1;0>:uw r109.0<1;0>:uw 16:w {I@2} // s0|s1&s2
(W)     bfn.0xEA (8|M0) r101.8<1>:uw r101.8<1;0>:uw r109.8<1;0>:uw 16:w {I@2}
(W)     shr (8|M0) r108.0<1>:uw r40.0<1;1,0>:uw 5:w {I@7}
(W)     shr (8|M0) r108.8<1>:uw r40.8<1;1,0>:uw 5:w {I@7}
(W)     shr (8|M0) r102.0<1>:uw r46.0<1;1,0>:uw 4:w {I@7}
(W)     shr (8|M0) r102.8<1>:uw r46.8<1;1,0>:uw 4:w {I@7}
(W)     bfn.0xEA (8|M0) r102.0<1>:uw r102.0<1;0>:uw r108.0<1;0>:uw 16:w {I@2} // s0|s1&s2
(W)     bfn.0xEA (8|M0) r102.8<1>:uw r102.8<1;0>:uw r108.8<1;0>:uw 16:w {I@2}
(W)     shr (8|M0) r109.0<1>:uw r41.0<1;1,0>:uw 5:w {I@7}
(W)     shr (8|M0) r109.8<1>:uw r41.8<1;1,0>:uw 5:w {I@7}
(W)     shr (8|M0) r103.0<1>:uw r47.0<1;1,0>:uw 4:w {I@7}
(W)     shr (8|M0) r103.8<1>:uw r47.8<1;1,0>:uw 4:w {I@7}
(W)     bfn.0xEA (8|M0) r103.0<1>:uw r103.0<1;0>:uw r109.0<1;0>:uw 16:w {I@2} // s0|s1&s2
(W)     bfn.0xEA (8|M0) r103.8<1>:uw r103.8<1;0>:uw r109.8<1;0>:uw 16:w {I@2}
(W)     shr (8|M0) r108.0<1>:uw r40.0<1;1,0>:uw 6:w {I@7}
(W)     shr (8|M0) r108.8<1>:uw r40.8<1;1,0>:uw 6:w {I@7}
(W)     and (8|M0) r104.0<1>:uw r48.0<1;1,0>:uw 15:w {I@7}
(W)     and (8|M0) r104.8<1>:uw r48.8<1;1,0>:uw 15:w {I@7}
(W)     bfn.0xEA (8|M0) r104.0<1>:uw r104.0<1;0>:uw r108.0<1;0>:uw 16:w {I@2} // s0|s1&s2
(W)     bfn.0xEA (8|M0) r104.8<1>:uw r104.8<1;0>:uw r108.8<1;0>:uw 16:w {I@2}
(W)     shr (8|M0) r109.0<1>:uw r41.0<1;1,0>:uw 6:w {I@7}
(W)     shr (8|M0) r109.8<1>:uw r41.8<1;1,0>:uw 6:w {I@7}
(W)     and (8|M0) r105.0<1>:uw r49.0<1;1,0>:uw 15:w {I@7}
(W)     and (8|M0) r105.8<1>:uw r49.8<1;1,0>:uw 15:w {I@7}
(W)     bfn.0xEA (8|M0) r105.0<1>:uw r105.0<1;0>:uw r109.0<1;0>:uw 16:w {I@2} // s0|s1&s2
(W)     bfn.0xEA (8|M0) r105.8<1>:uw r105.8<1;0>:uw r109.8<1;0>:uw 16:w {I@2}
(W)     shr (8|M0) r108.0<1>:uw r40.0<1;1,0>:uw 7:w {I@7}
(W)     shr (8|M0) r108.8<1>:uw r40.8<1;1,0>:uw 7:w {I@7}
(W)     shr (8|M0) r106.0<1>:uw r48.0<1;1,0>:uw 4:w {I@7}
(W)     shr (8|M0) r106.8<1>:uw r48.8<1;1,0>:uw 4:w {I@7}
(W)     bfn.0xEA (8|M0) r106.0<1>:uw r106.0<1;0>:uw r108.0<1;0>:uw 16:w {I@2} // s0|s1&s2
(W)     bfn.0xEA (8|M0) r106.8<1>:uw r106.8<1;0>:uw r108.8<1;0>:uw 16:w {I@2}
(W)     shr (8|M0) r109.0<1>:uw r41.0<1;1,0>:uw 7:w {I@7}
(W)     shr (8|M0) r109.8<1>:uw r41.8<1;1,0>:uw 7:w {I@7}
(W)     shr (8|M0) r107.0<1>:uw r49.0<1;1,0>:uw 4:w {I@7}
(W)     shr (8|M0) r107.8<1>:uw r49.8<1;1,0>:uw 4:w {I@7}
(W)     bfn.0xEA (8|M0) r107.0<1>:uw r107.0<1;0>:uw r109.0<1;0>:uw 16:w {I@2} // s0|s1&s2
(W)     bfn.0xEA (8|M0) r107.8<1>:uw r107.8<1;0>:uw r109.8<1;0>:uw 16:w {I@2}
(W)     mov (8|M0) r60.0<1>:ud r92.0<1;1,0>:uw {I@1}
(W)     mov (8|M0) r61.0<1>:ud r92.8<1;1,0>:uw
(W)     mov (8|M0) r62.0<1>:ud r93.0<1;1,0>:uw
(W)     mov (8|M0) r63.0<1>:ud r93.8<1;1,0>:uw
(W)     mov (8|M0) r64.0<1>:ud r94.0<1;1,0>:uw
(W)     mov (8|M0) r65.0<1>:ud r94.8<1;1,0>:uw
(W)     mov (8|M0) r66.0<1>:ud r95.0<1;1,0>:uw
(W)     mov (8|M0) r67.0<1>:ud r95.8<1;1,0>:uw
(W)     mov (8|M0) r68.0<1>:ud r96.0<1;1,0>:uw
(W)     mov (8|M0) r69.0<1>:ud r96.8<1;1,0>:uw
(W)     mov (8|M0) r70.0<1>:ud r97.0<1;1,0>:uw
(W)     mov (8|M0) r71.0<1>:ud r97.8<1;1,0>:uw
(W)     mov (8|M0) r72.0<1>:ud r98.0<1;1,0>:uw
(W)     mov (8|M0) r73.0<1>:ud r98.8<1;1,0>:uw
(W)     mov (8|M0) r74.0<1>:ud r99.0<1;1,0>:uw
(W)     mov (8|M0) r75.0<1>:ud r99.8<1;1,0>:uw
(W)     mov (8|M0) r76.0<1>:ud r100.0<1;1,0>:uw
(W)     mov (8|M0) r77.0<1>:ud r100.8<1;1,0>:uw
(W)     mov (8|M0) r78.0<1>:ud r101.0<1;1,0>:uw
(W)     mov (8|M0) r79.0<1>:ud r101.8<1;1,0>:uw
(W)     mov (8|M0) r80.0<1>:ud r102.0<1;1,0>:uw
(W)     mov (8|M0) r81.0<1>:ud r102.8<1;1,0>:uw
(W)     mov (8|M0) r82.0<1>:ud r103.0<1;1,0>:uw
(W)     mov (8|M0) r83.0<1>:ud r103.8<1;1,0>:uw
(W)     mov (8|M0) r84.0<1>:ud r104.0<1;1,0>:uw
(W)     mov (8|M0) r85.0<1>:ud r104.8<1;1,0>:uw
(W)     mov (8|M0) r86.0<1>:ud r105.0<1;1,0>:uw
(W)     mov (8|M0) r87.0<1>:ud r105.8<1;1,0>:uw
(W)     mov (8|M0) r88.0<1>:ud r106.0<1;1,0>:uw
(W)     mov (8|M0) r89.0<1>:ud r106.8<1;1,0>:uw
(W)     mov (8|M0) r90.0<1>:ud r107.0<1;1,0>:uw
(W)     mov (8|M0) r91.0<1>:ud r107.8<1;1,0>:uw
(W)     mov (8|M0) r60.0<1>:f r60.0<1;1,0>:ud {I@1}
(W)     mov (8|M0) r61.0<1>:f r61.0<1;1,0>:ud {I@1}
(W)     mov (8|M0) r62.0<1>:f r62.0<1;1,0>:ud {I@1}
(W)     mov (8|M0) r63.0<1>:f r63.0<1;1,0>:ud {I@1}
(W)     mov (8|M0) r64.0<1>:f r64.0<1;1,0>:ud {I@1}
(W)     mov (8|M0) r65.0<1>:f r65.0<1;1,0>:ud {I@1}
(W)     mov (8|M0) r66.0<1>:f r66.0<1;1,0>:ud {I@1}
(W)     mov (8|M0) r67.0<1>:f r67.0<1;1,0>:ud {I@1}
(W)     mov (8|M0) r68.0<1>:f r68.0<1;1,0>:ud {I@1}
(W)     mov (8|M0) r69.0<1>:f r69.0<1;1,0>:ud {I@1}
(W)     mov (8|M0) r70.0<1>:f r70.0<1;1,0>:ud {I@1}
(W)     mov (8|M0) r71.0<1>:f r71.0<1;1,0>:ud {I@1}
(W)     mov (8|M0) r72.0<1>:f r72.0<1;1,0>:ud {I@1}
(W)     mov (8|M0) r73.0<1>:f r73.0<1;1,0>:ud {I@1}
(W)     mov (8|M0) r74.0<1>:f r74.0<1;1,0>:ud {I@1}
(W)     mov (8|M0) r75.0<1>:f r75.0<1;1,0>:ud {I@1}
(W)     mov (8|M0) r76.0<1>:f r76.0<1;1,0>:ud {I@1}
(W)     mov (8|M0) r77.0<1>:f r77.0<1;1,0>:ud {I@1}
(W)     mov (8|M0) r78.0<1>:f r78.0<1;1,0>:ud {I@1}
(W)     mov (8|M0) r79.0<1>:f r79.0<1;1,0>:ud {I@1}
(W)     mov (8|M0) r80.0<1>:f r80.0<1;1,0>:ud {I@1}
(W)     mov (8|M0) r81.0<1>:f r81.0<1;1,0>:ud {I@1}
(W)     mov (8|M0) r82.0<1>:f r82.0<1;1,0>:ud {I@1}
(W)     mov (8|M0) r83.0<1>:f r83.0<1;1,0>:ud {I@1}
(W)     mov (8|M0) r84.0<1>:f r84.0<1;1,0>:ud {I@1}
(W)     mov (8|M0) r85.0<1>:f r85.0<1;1,0>:ud {I@1}
(W)     mov (8|M0) r86.0<1>:f r86.0<1;1,0>:ud {I@1}
(W)     mov (8|M0) r87.0<1>:f r87.0<1;1,0>:ud {I@1}
(W)     mov (8|M0) r88.0<1>:f r88.0<1;1,0>:ud {I@1}
(W)     mov (8|M0) r89.0<1>:f r89.0<1;1,0>:ud {I@1}
(W)     mov (8|M0) r90.0<1>:f r90.0<1;1,0>:ud {I@1}
(W)     mov (8|M0) r91.0<1>:f r91.0<1;1,0>:ud {I@1}
(W)     mad (8|M0) r60.0<1>:f -r39.0<0;0>:f r60.0<1;0>:f r38.0<0>:f {F@7}
(W)     mad (8|M0) r61.0<1>:f -r39.0<0;0>:f r61.0<1;0>:f r38.0<0>:f {F@7}
(W)     mad (8|M0) r62.0<1>:f -r39.0<0;0>:f r62.0<1;0>:f r38.0<0>:f {F@7}
(W)     mad (8|M0) r63.0<1>:f -r39.0<0;0>:f r63.0<1;0>:f r38.0<0>:f {F@7}
(W)     mad (8|M0) r64.0<1>:f -r39.1<0;0>:f r64.0<1;0>:f r38.1<0>:f {F@7}
(W)     mad (8|M0) r65.0<1>:f -r39.1<0;0>:f r65.0<1;0>:f r38.1<0>:f {F@7}
(W)     mad (8|M0) r66.0<1>:f -r39.1<0;0>:f r66.0<1;0>:f r38.1<0>:f {F@7}
(W)     mad (8|M0) r67.0<1>:f -r39.1<0;0>:f r67.0<1;0>:f r38.1<0>:f {F@7}
(W)     mad (8|M0) r68.0<1>:f -r39.2<0;0>:f r68.0<1;0>:f r38.2<0>:f {F@7}
(W)     mad (8|M0) r69.0<1>:f -r39.2<0;0>:f r69.0<1;0>:f r38.2<0>:f {F@7}
(W)     mad (8|M0) r70.0<1>:f -r39.2<0;0>:f r70.0<1;0>:f r38.2<0>:f {F@7}
(W)     mad (8|M0) r71.0<1>:f -r39.2<0;0>:f r71.0<1;0>:f r38.2<0>:f {F@7}
(W)     mad (8|M0) r72.0<1>:f -r39.3<0;0>:f r72.0<1;0>:f r38.3<0>:f {F@7}
(W)     mad (8|M0) r73.0<1>:f -r39.3<0;0>:f r73.0<1;0>:f r38.3<0>:f {F@7}
(W)     mad (8|M0) r74.0<1>:f -r39.3<0;0>:f r74.0<1;0>:f r38.3<0>:f {F@7}
(W)     mad (8|M0) r75.0<1>:f -r39.3<0;0>:f r75.0<1;0>:f r38.3<0>:f {F@7}
(W)     mad (8|M0) r76.0<1>:f -r39.4<0;0>:f r76.0<1;0>:f r38.4<0>:f {F@7}
(W)     mad (8|M0) r77.0<1>:f -r39.4<0;0>:f r77.0<1;0>:f r38.4<0>:f {F@7}
(W)     mad (8|M0) r78.0<1>:f -r39.4<0;0>:f r78.0<1;0>:f r38.4<0>:f {F@7}
(W)     mad (8|M0) r79.0<1>:f -r39.4<0;0>:f r79.0<1;0>:f r38.4<0>:f {F@7}
(W)     mad (8|M0) r80.0<1>:f -r39.5<0;0>:f r80.0<1;0>:f r38.5<0>:f {F@7}
(W)     mad (8|M0) r81.0<1>:f -r39.5<0;0>:f r81.0<1;0>:f r38.5<0>:f {F@7}
(W)     mad (8|M0) r82.0<1>:f -r39.5<0;0>:f r82.0<1;0>:f r38.5<0>:f {F@7}
(W)     mad (8|M0) r83.0<1>:f -r39.5<0;0>:f r83.0<1;0>:f r38.5<0>:f {F@7}
(W)     mad (8|M0) r84.0<1>:f -r39.6<0;0>:f r84.0<1;0>:f r38.6<0>:f {F@7}
(W)     mad (8|M0) r85.0<1>:f -r39.6<0;0>:f r85.0<1;0>:f r38.6<0>:f {F@7}
(W)     mad (8|M0) r86.0<1>:f -r39.6<0;0>:f r86.0<1;0>:f r38.6<0>:f {F@7}
(W)     mad (8|M0) r87.0<1>:f -r39.6<0;0>:f r87.0<1;0>:f r38.6<0>:f {F@7}
(W)     mad (8|M0) r88.0<1>:f -r39.7<0;0>:f r88.0<1;0>:f r38.7<0>:f {F@7}
(W)     mad (8|M0) r89.0<1>:f -r39.7<0;0>:f r89.0<1;0>:f r38.7<0>:f {F@7}
(W)     mad (8|M0) r90.0<1>:f -r39.7<0;0>:f r90.0<1;0>:f r38.7<0>:f {F@7}
(W)     mad (8|M0) r91.0<1>:f -r39.7<0;0>:f r91.0<1;0>:f r38.7<0>:f {F@7}
(W)     sel (1|M0) (ge)f0.0 r6.4<1>:ud r5.3<0;1,0>:ud 0x1:ud
(W)     mov (2|M0) r29.0<1>:ud r26.0<1;1,0>:ud
LStream:
(W)     sync.allrd null
(W)     addc (1|M0) r110.0<1>:ud r29.0<0;1,0>:ud 0x0:ud {AccWrEn,I@1}
(W)     mov (1|M0) r114.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r110.1<1>:ud r114.0<0;1,0>:ud r29.1<0;1,0>:ud {I@1}
(W)     addc (1|M0) r111.0<1>:ud r29.0<0;1,0>:ud 0x100:ud {AccWrEn,I@1}
(W)     mov (1|M0) r115.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r111.1<1>:ud r115.0<0;1,0>:ud r29.1<0;1,0>:ud {I@1}
(W)     addc (1|M0) r112.0<1>:ud r29.0<0;1,0>:ud 0x200:ud {AccWrEn,I@1}
(W)     mov (1|M0) r116.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r112.1<1>:ud r116.0<0;1,0>:ud r29.1<0;1,0>:ud {I@1}
(W)     addc (1|M0) r113.0<1>:ud r29.0<0;1,0>:ud 0x300:ud {AccWrEn,I@1}
(W)     mov (1|M0) r117.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r113.1<1>:ud r117.0<0;1,0>:ud r29.1<0;1,0>:ud {I@1}
(W)     add (1|M0) r6.4<1>:d r6.4<0;1,0>:d -1:w
(W)     cmp (8|M0) (ne)f0.0 null<1>:ud r6.4<0;1,0>:ud 0x0:ud {I@1}
(W&f1.0) send.ugm (1|M0) null r110 r60:8 0x0 0x0204F584 {A@1,$6} // store.ugm.d32x64t.a64
(W&f1.0) send.ugm (1|M0) null r111 r68:8 0x0 0x0204F584 {A@1,$7} // store.ugm.d32x64t.a64
(W&f1.0) send.ugm (1|M0) null r112 r76:8 0x0 0x0204F584 {A@1,$8} // store.ugm.d32x64t.a64
(W&f1.0) send.ugm (1|M0) null r113 r84:8 0x0 0x0204F584 {A@1,$9} // store.ugm.d32x64t.a64
(W)     addc (1|M0) r29.0<1>:ud r29.0<0;1,0>:ud r3.5<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r28.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r29.1<1>:ud r28.0<0;1,0>:ud r29.1<0;1,0>:ud {I@1}
(W&f0.0) jmpi LStream
(W)     sync.allrd null
(W)     addc (1|M0) r26.0<1>:ud r26.0<0;1,0>:ud 0x400:ud {AccWrEn,I@1}
(W)     mov (1|M0) r28.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r26.1<1>:ud r28.0<0;1,0>:ud r26.1<0;1,0>:ud {I@1}
(W)     addc (1|M0) r14.0<1>:ud r14.0<0;1,0>:ud 0xB0:ud {AccWrEn,I@1}
(W)     mov (1|M0) r28.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r14.1<1>:ud r28.0<0;1,0>:ud r14.1<0;1,0>:ud {I@1}
(W)     add (1|M0) r6.1<1>:ud r6.1<0;1,0>:ud 0x100:ud
(W)     cmp (8|M0) (lt)f0.0 null<1>:ud r6.1<0;1,0>:ud r5.2<0;1,0>:ud {I@1}
(W&f0.0) jmpi LBlock
(W)     mov (8|M0) r127.0<1>:f r2.0<1;1,0>:f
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
