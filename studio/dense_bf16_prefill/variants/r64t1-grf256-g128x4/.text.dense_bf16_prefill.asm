// 64 rows by 1 token a thread, 256 registers, packed row pointers, BF16 weights in the multiply-add, waits folded into it, groups of 128 rows by 4 tokens.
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
(W)     shl (1|M0) r4.0<1>:ud r4.0<0;1,0>:ud 6:w {I@1}
(W)     shl (1|M0) r4.1<1>:ud r4.1<0;1,0>:ud 0:w {I@1}
(W)     shl (1|M0) r3.2<1>:ud r0.6<0;1,0>:ud 7:w {I@5}
(W)     shl (1|M0) r3.3<1>:ud r0.1<0;1,0>:ud 2:w {I@1}
(W)     add (1|M0) r4.0<1>:ud r4.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}  // first row
(W)     add (1|M0) r4.1<1>:ud r4.1<0;1,0>:ud r3.3<0;1,0>:ud {I@1}  // first token
(W)     mov (8|M0) r104.0<1>:uw 0x76543210:uv
(W)     mov (8|M0) r105.0<1>:ud r104.0<1;1,0>:uw {I@1}
(W)     add (8|M0) r106.0<1>:ud r105.0<1;1,0>:ud r4.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r107.0<1>:ud r2.0<0;1,0>:ud -1:w
(W)     sel (8|M0) (lt)f0.0 r106.0<1>:ud r106.0<1;1,0>:ud r107.0<0;1,0>:ud {I@1}
(W)     mul (8|M0) r106.0<1>:ud r106.0<1;1,0>:ud r1.14<0;1,0>:uw {I@1}
(W)     shl (8|M0) r108.0<1>:ud r106.0<1;1,0>:ud 1:w {I@1}
(W)     shr (8|M0) r109.0<1>:ud r106.0<1;1,0>:ud 31:w {I@2}
(W)     addc (8|M0) r110.0<1>:ud r108.0<1;1,0>:ud r1.2<0;1,0>:ud {AccWrEn,I@2}
(W)     mov (8|M0) r111.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r111.0<1>:ud r111.0<1;1,0>:ud r109.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r111.0<1>:ud r111.0<1;1,0>:ud r1.3<0;1,0>:ud {I@1}
(W)     mov (8|M0) r21.0<1>:ud r110.0<1;1,0>:ud {I@4}
(W)     mov (8|M0) r29.0<1>:ud r111.0<1;1,0>:ud {I@2}
(W)     add (8|M0) r105.0<1>:ud r105.0<1;1,0>:ud 0x8:ud {I@7}
(W)     add (8|M0) r106.0<1>:ud r105.0<1;1,0>:ud r4.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r107.0<1>:ud r2.0<0;1,0>:ud -1:w {I@7}
(W)     sel (8|M0) (lt)f0.0 r106.0<1>:ud r106.0<1;1,0>:ud r107.0<0;1,0>:ud {I@1}
(W)     mul (8|M0) r106.0<1>:ud r106.0<1;1,0>:ud r1.14<0;1,0>:uw {I@1}
(W)     shl (8|M0) r108.0<1>:ud r106.0<1;1,0>:ud 1:w {I@1}
(W)     shr (8|M0) r109.0<1>:ud r106.0<1;1,0>:ud 31:w {I@2}
(W)     addc (8|M0) r110.0<1>:ud r108.0<1;1,0>:ud r1.2<0;1,0>:ud {AccWrEn,I@2}
(W)     mov (8|M0) r111.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r111.0<1>:ud r111.0<1;1,0>:ud r109.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r111.0<1>:ud r111.0<1;1,0>:ud r1.3<0;1,0>:ud {I@1}
(W)     mov (8|M0) r22.0<1>:ud r110.0<1;1,0>:ud {I@4}
(W)     mov (8|M0) r30.0<1>:ud r111.0<1;1,0>:ud {I@2}
(W)     add (8|M0) r105.0<1>:ud r105.0<1;1,0>:ud 0x8:ud {I@7}
(W)     add (8|M0) r106.0<1>:ud r105.0<1;1,0>:ud r4.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r107.0<1>:ud r2.0<0;1,0>:ud -1:w {I@7}
(W)     sel (8|M0) (lt)f0.0 r106.0<1>:ud r106.0<1;1,0>:ud r107.0<0;1,0>:ud {I@1}
(W)     mul (8|M0) r106.0<1>:ud r106.0<1;1,0>:ud r1.14<0;1,0>:uw {I@1}
(W)     shl (8|M0) r108.0<1>:ud r106.0<1;1,0>:ud 1:w {I@1}
(W)     shr (8|M0) r109.0<1>:ud r106.0<1;1,0>:ud 31:w {I@2}
(W)     addc (8|M0) r110.0<1>:ud r108.0<1;1,0>:ud r1.2<0;1,0>:ud {AccWrEn,I@2}
(W)     mov (8|M0) r111.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r111.0<1>:ud r111.0<1;1,0>:ud r109.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r111.0<1>:ud r111.0<1;1,0>:ud r1.3<0;1,0>:ud {I@1}
(W)     mov (8|M0) r23.0<1>:ud r110.0<1;1,0>:ud {I@4}
(W)     mov (8|M0) r31.0<1>:ud r111.0<1;1,0>:ud {I@2}
(W)     add (8|M0) r105.0<1>:ud r105.0<1;1,0>:ud 0x8:ud {I@7}
(W)     add (8|M0) r106.0<1>:ud r105.0<1;1,0>:ud r4.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r107.0<1>:ud r2.0<0;1,0>:ud -1:w {I@7}
(W)     sel (8|M0) (lt)f0.0 r106.0<1>:ud r106.0<1;1,0>:ud r107.0<0;1,0>:ud {I@1}
(W)     mul (8|M0) r106.0<1>:ud r106.0<1;1,0>:ud r1.14<0;1,0>:uw {I@1}
(W)     shl (8|M0) r108.0<1>:ud r106.0<1;1,0>:ud 1:w {I@1}
(W)     shr (8|M0) r109.0<1>:ud r106.0<1;1,0>:ud 31:w {I@2}
(W)     addc (8|M0) r110.0<1>:ud r108.0<1;1,0>:ud r1.2<0;1,0>:ud {AccWrEn,I@2}
(W)     mov (8|M0) r111.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r111.0<1>:ud r111.0<1;1,0>:ud r109.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r111.0<1>:ud r111.0<1;1,0>:ud r1.3<0;1,0>:ud {I@1}
(W)     mov (8|M0) r24.0<1>:ud r110.0<1;1,0>:ud {I@4}
(W)     mov (8|M0) r32.0<1>:ud r111.0<1;1,0>:ud {I@2}
(W)     add (8|M0) r105.0<1>:ud r105.0<1;1,0>:ud 0x8:ud {I@7}
(W)     add (8|M0) r106.0<1>:ud r105.0<1;1,0>:ud r4.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r107.0<1>:ud r2.0<0;1,0>:ud -1:w {I@7}
(W)     sel (8|M0) (lt)f0.0 r106.0<1>:ud r106.0<1;1,0>:ud r107.0<0;1,0>:ud {I@1}
(W)     mul (8|M0) r106.0<1>:ud r106.0<1;1,0>:ud r1.14<0;1,0>:uw {I@1}
(W)     shl (8|M0) r108.0<1>:ud r106.0<1;1,0>:ud 1:w {I@1}
(W)     shr (8|M0) r109.0<1>:ud r106.0<1;1,0>:ud 31:w {I@2}
(W)     addc (8|M0) r110.0<1>:ud r108.0<1;1,0>:ud r1.2<0;1,0>:ud {AccWrEn,I@2}
(W)     mov (8|M0) r111.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r111.0<1>:ud r111.0<1;1,0>:ud r109.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r111.0<1>:ud r111.0<1;1,0>:ud r1.3<0;1,0>:ud {I@1}
(W)     mov (8|M0) r25.0<1>:ud r110.0<1;1,0>:ud {I@4}
(W)     mov (8|M0) r33.0<1>:ud r111.0<1;1,0>:ud {I@2}
(W)     add (8|M0) r105.0<1>:ud r105.0<1;1,0>:ud 0x8:ud {I@7}
(W)     add (8|M0) r106.0<1>:ud r105.0<1;1,0>:ud r4.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r107.0<1>:ud r2.0<0;1,0>:ud -1:w {I@7}
(W)     sel (8|M0) (lt)f0.0 r106.0<1>:ud r106.0<1;1,0>:ud r107.0<0;1,0>:ud {I@1}
(W)     mul (8|M0) r106.0<1>:ud r106.0<1;1,0>:ud r1.14<0;1,0>:uw {I@1}
(W)     shl (8|M0) r108.0<1>:ud r106.0<1;1,0>:ud 1:w {I@1}
(W)     shr (8|M0) r109.0<1>:ud r106.0<1;1,0>:ud 31:w {I@2}
(W)     addc (8|M0) r110.0<1>:ud r108.0<1;1,0>:ud r1.2<0;1,0>:ud {AccWrEn,I@2}
(W)     mov (8|M0) r111.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r111.0<1>:ud r111.0<1;1,0>:ud r109.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r111.0<1>:ud r111.0<1;1,0>:ud r1.3<0;1,0>:ud {I@1}
(W)     mov (8|M0) r26.0<1>:ud r110.0<1;1,0>:ud {I@4}
(W)     mov (8|M0) r34.0<1>:ud r111.0<1;1,0>:ud {I@2}
(W)     add (8|M0) r105.0<1>:ud r105.0<1;1,0>:ud 0x8:ud {I@7}
(W)     add (8|M0) r106.0<1>:ud r105.0<1;1,0>:ud r4.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r107.0<1>:ud r2.0<0;1,0>:ud -1:w {I@7}
(W)     sel (8|M0) (lt)f0.0 r106.0<1>:ud r106.0<1;1,0>:ud r107.0<0;1,0>:ud {I@1}
(W)     mul (8|M0) r106.0<1>:ud r106.0<1;1,0>:ud r1.14<0;1,0>:uw {I@1}
(W)     shl (8|M0) r108.0<1>:ud r106.0<1;1,0>:ud 1:w {I@1}
(W)     shr (8|M0) r109.0<1>:ud r106.0<1;1,0>:ud 31:w {I@2}
(W)     addc (8|M0) r110.0<1>:ud r108.0<1;1,0>:ud r1.2<0;1,0>:ud {AccWrEn,I@2}
(W)     mov (8|M0) r111.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r111.0<1>:ud r111.0<1;1,0>:ud r109.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r111.0<1>:ud r111.0<1;1,0>:ud r1.3<0;1,0>:ud {I@1}
(W)     mov (8|M0) r27.0<1>:ud r110.0<1;1,0>:ud {I@4}
(W)     mov (8|M0) r35.0<1>:ud r111.0<1;1,0>:ud {I@2}
(W)     add (8|M0) r105.0<1>:ud r105.0<1;1,0>:ud 0x8:ud {I@7}
(W)     add (8|M0) r106.0<1>:ud r105.0<1;1,0>:ud r4.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r107.0<1>:ud r2.0<0;1,0>:ud -1:w {I@7}
(W)     sel (8|M0) (lt)f0.0 r106.0<1>:ud r106.0<1;1,0>:ud r107.0<0;1,0>:ud {I@1}
(W)     mul (8|M0) r106.0<1>:ud r106.0<1;1,0>:ud r1.14<0;1,0>:uw {I@1}
(W)     shl (8|M0) r108.0<1>:ud r106.0<1;1,0>:ud 1:w {I@1}
(W)     shr (8|M0) r109.0<1>:ud r106.0<1;1,0>:ud 31:w {I@2}
(W)     addc (8|M0) r110.0<1>:ud r108.0<1;1,0>:ud r1.2<0;1,0>:ud {AccWrEn,I@2}
(W)     mov (8|M0) r111.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r111.0<1>:ud r111.0<1;1,0>:ud r109.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r111.0<1>:ud r111.0<1;1,0>:ud r1.3<0;1,0>:ud {I@1}
(W)     mov (8|M0) r28.0<1>:ud r110.0<1;1,0>:ud {I@4}
(W)     mov (8|M0) r36.0<1>:ud r111.0<1;1,0>:ud {I@2}
(W)     mov (8|M0) r105.0<1>:ud r104.0<1;1,0>:uw {I@7}
(W)     add (8|M0) r106.0<1>:ud r105.0<1;1,0>:ud r4.1<0;1,0>:ud {I@1}
(W)     add (1|M0) r107.0<1>:ud r1.6<0;1,0>:ud -1:w {I@7}
(W)     sel (8|M0) (lt)f0.0 r106.0<1>:ud r106.0<1;1,0>:ud r107.0<0;1,0>:ud {I@1}
(W)     mul (8|M0) r106.0<1>:ud r106.0<1;1,0>:ud r1.14<0;1,0>:uw {I@1}
(W)     shl (8|M0) r108.0<1>:ud r106.0<1;1,0>:ud 2:w {I@1}
(W)     shr (8|M0) r109.0<1>:ud r106.0<1;1,0>:ud 30:w {I@2}
(W)     addc (8|M0) r110.0<1>:ud r108.0<1;1,0>:ud r1.0<0;1,0>:ud {AccWrEn,I@2}
(W)     mov (8|M0) r111.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r111.0<1>:ud r111.0<1;1,0>:ud r109.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r111.0<1>:ud r111.0<1;1,0>:ud r1.1<0;1,0>:ud {I@1}
(W)     mov (1|M0) r37.0<1>:ud r110.0<0;1,0>:ud {I@4}
(W)     mov (1|M0) r37.1<1>:ud r111.0<0;1,0>:ud {I@1}
(W)     mov (16|M0) r104.0<1>:f 0x0:f {I@7}
(W)     mov (16|M0) r106.0<1>:f 0x0:f {I@7}
(W)     mov (16|M0) r108.0<1>:f 0x0:f {I@4}
(W)     mov (16|M0) r110.0<1>:f 0x0:f {I@1}
(W)     mov (16|M0) r112.0<1>:f 0x0:f
(W)     mov (16|M0) r114.0<1>:f 0x0:f
(W)     mov (16|M0) r116.0<1>:f 0x0:f
(W)     mov (16|M0) r118.0<1>:f 0x0:f
(W)     mov (16|M0) r120.0<1>:f 0x0:f
(W)     mov (16|M0) r122.0<1>:f 0x0:f
(W)     mov (16|M0) r124.0<1>:f 0x0:f
(W)     mov (16|M0) r126.0<1>:f 0x0:f
(W)     mov (16|M0) r128.0<1>:f 0x0:f
(W)     mov (16|M0) r130.0<1>:f 0x0:f
(W)     mov (16|M0) r132.0<1>:f 0x0:f
(W)     mov (16|M0) r134.0<1>:f 0x0:f
(W)     mov (16|M0) r136.0<1>:f 0x0:f
(W)     mov (16|M0) r138.0<1>:f 0x0:f
(W)     mov (16|M0) r140.0<1>:f 0x0:f
(W)     mov (16|M0) r142.0<1>:f 0x0:f
(W)     mov (16|M0) r144.0<1>:f 0x0:f
(W)     mov (16|M0) r146.0<1>:f 0x0:f
(W)     mov (16|M0) r148.0<1>:f 0x0:f
(W)     mov (16|M0) r150.0<1>:f 0x0:f
(W)     mov (16|M0) r152.0<1>:f 0x0:f
(W)     mov (16|M0) r154.0<1>:f 0x0:f
(W)     mov (16|M0) r156.0<1>:f 0x0:f
(W)     mov (16|M0) r158.0<1>:f 0x0:f
(W)     mov (16|M0) r160.0<1>:f 0x0:f
(W)     mov (16|M0) r162.0<1>:f 0x0:f
(W)     mov (16|M0) r164.0<1>:f 0x0:f
(W)     mov (16|M0) r166.0<1>:f 0x0:f
(W)     mov (16|M0) r168.0<1>:f 0x0:f
(W)     mov (16|M0) r170.0<1>:f 0x0:f
(W)     mov (16|M0) r172.0<1>:f 0x0:f
(W)     mov (16|M0) r174.0<1>:f 0x0:f
(W)     mov (16|M0) r176.0<1>:f 0x0:f
(W)     mov (16|M0) r178.0<1>:f 0x0:f
(W)     mov (16|M0) r180.0<1>:f 0x0:f
(W)     mov (16|M0) r182.0<1>:f 0x0:f
(W)     mov (16|M0) r184.0<1>:f 0x0:f
(W)     mov (16|M0) r186.0<1>:f 0x0:f
(W)     mov (16|M0) r188.0<1>:f 0x0:f
(W)     mov (16|M0) r190.0<1>:f 0x0:f
(W)     mov (16|M0) r192.0<1>:f 0x0:f
(W)     mov (16|M0) r194.0<1>:f 0x0:f
(W)     mov (16|M0) r196.0<1>:f 0x0:f
(W)     mov (16|M0) r198.0<1>:f 0x0:f
(W)     mov (16|M0) r200.0<1>:f 0x0:f
(W)     mov (16|M0) r202.0<1>:f 0x0:f
(W)     mov (16|M0) r204.0<1>:f 0x0:f
(W)     mov (16|M0) r206.0<1>:f 0x0:f
(W)     mov (16|M0) r208.0<1>:f 0x0:f
(W)     mov (16|M0) r210.0<1>:f 0x0:f
(W)     mov (16|M0) r212.0<1>:f 0x0:f
(W)     mov (16|M0) r214.0<1>:f 0x0:f
(W)     mov (16|M0) r216.0<1>:f 0x0:f
(W)     mov (16|M0) r218.0<1>:f 0x0:f
(W)     mov (16|M0) r220.0<1>:f 0x0:f
(W)     mov (16|M0) r222.0<1>:f 0x0:f
(W)     mov (16|M0) r224.0<1>:f 0x0:f
(W)     mov (16|M0) r226.0<1>:f 0x0:f
(W)     mov (16|M0) r228.0<1>:f 0x0:f
(W)     mov (16|M0) r230.0<1>:f 0x0:f
(W)     shr (1|M0) r3.4<1>:ud r1.7<0;1,0>:ud 4:w  // steps of 16 values
LLoop:
(W)     sync.nop null {A@1}
(W)     mov (1|M0) r5.0<1>:ud r21.0<0;1,0>:ud {$0.src}
(W)     mov (1|M0) r5.1<1>:ud r29.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r38 r5 null:0 0x0 0x0210C580 {A@1,$0} // load.ugm.d32x8t.a64: weights 0
(W)     mov (1|M0) r6.0<1>:ud r21.1<0;1,0>:ud {$1.src}
(W)     mov (1|M0) r6.1<1>:ud r29.1<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r39 r6 null:0 0x0 0x0210C580 {A@1,$1} // load.ugm.d32x8t.a64: weights 1
(W)     mov (1|M0) r7.0<1>:ud r21.2<0;1,0>:ud {$2.src}
(W)     mov (1|M0) r7.1<1>:ud r29.2<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r40 r7 null:0 0x0 0x0210C580 {A@1,$2} // load.ugm.d32x8t.a64: weights 2
(W)     mov (1|M0) r8.0<1>:ud r21.3<0;1,0>:ud {$3.src}
(W)     mov (1|M0) r8.1<1>:ud r29.3<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r41 r8 null:0 0x0 0x0210C580 {A@1,$3} // load.ugm.d32x8t.a64: weights 3
(W)     mov (1|M0) r9.0<1>:ud r21.4<0;1,0>:ud {$4.src}
(W)     mov (1|M0) r9.1<1>:ud r29.4<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r42 r9 null:0 0x0 0x0210C580 {A@1,$4} // load.ugm.d32x8t.a64: weights 4
(W)     mov (1|M0) r10.0<1>:ud r21.5<0;1,0>:ud {$5.src}
(W)     mov (1|M0) r10.1<1>:ud r29.5<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r43 r10 null:0 0x0 0x0210C580 {A@1,$5} // load.ugm.d32x8t.a64: weights 5
(W)     mov (1|M0) r11.0<1>:ud r21.6<0;1,0>:ud {$6.src}
(W)     mov (1|M0) r11.1<1>:ud r29.6<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r44 r11 null:0 0x0 0x0210C580 {A@1,$6} // load.ugm.d32x8t.a64: weights 6
(W)     mov (1|M0) r12.0<1>:ud r21.7<0;1,0>:ud {$7.src}
(W)     mov (1|M0) r12.1<1>:ud r29.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r45 r12 null:0 0x0 0x0210C580 {A@1,$7} // load.ugm.d32x8t.a64: weights 7
(W)     mov (1|M0) r13.0<1>:ud r22.0<0;1,0>:ud {$8.src}
(W)     mov (1|M0) r13.1<1>:ud r30.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r46 r13 null:0 0x0 0x0210C580 {A@1,$8} // load.ugm.d32x8t.a64: weights 8
(W)     mov (1|M0) r14.0<1>:ud r22.1<0;1,0>:ud {$9.src}
(W)     mov (1|M0) r14.1<1>:ud r30.1<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r47 r14 null:0 0x0 0x0210C580 {A@1,$9} // load.ugm.d32x8t.a64: weights 9
(W)     mov (1|M0) r15.0<1>:ud r22.2<0;1,0>:ud {$10.src}
(W)     mov (1|M0) r15.1<1>:ud r30.2<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r48 r15 null:0 0x0 0x0210C580 {A@1,$10} // load.ugm.d32x8t.a64: weights 10
(W)     mov (1|M0) r16.0<1>:ud r22.3<0;1,0>:ud {$11.src}
(W)     mov (1|M0) r16.1<1>:ud r30.3<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r49 r16 null:0 0x0 0x0210C580 {A@1,$11} // load.ugm.d32x8t.a64: weights 11
(W)     mov (1|M0) r17.0<1>:ud r22.4<0;1,0>:ud {$12.src}
(W)     mov (1|M0) r17.1<1>:ud r30.4<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r50 r17 null:0 0x0 0x0210C580 {A@1,$12} // load.ugm.d32x8t.a64: weights 12
(W)     mov (1|M0) r18.0<1>:ud r22.5<0;1,0>:ud {$13.src}
(W)     mov (1|M0) r18.1<1>:ud r30.5<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r51 r18 null:0 0x0 0x0210C580 {A@1,$13} // load.ugm.d32x8t.a64: weights 13
(W)     mov (1|M0) r19.0<1>:ud r22.6<0;1,0>:ud {$14.src}
(W)     mov (1|M0) r19.1<1>:ud r30.6<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r52 r19 null:0 0x0 0x0210C580 {A@1,$14} // load.ugm.d32x8t.a64: weights 14
(W)     mov (1|M0) r20.0<1>:ud r22.7<0;1,0>:ud {$15.src}
(W)     mov (1|M0) r20.1<1>:ud r30.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r53 r20 null:0 0x0 0x0210C580 {A@1,$15} // load.ugm.d32x8t.a64: weights 15
(W)     sync.nop null {$0.src}
(W)     mov (1|M0) r5.0<1>:ud r23.0<0;1,0>:ud {I@7}
(W)     mov (1|M0) r5.1<1>:ud r31.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r54 r5 null:0 0x0 0x0210C580 {A@1,$0} // load.ugm.d32x8t.a64: weights 16
(W)     sync.nop null {$1.src}
(W)     mov (1|M0) r6.0<1>:ud r23.1<0;1,0>:ud {I@7}
(W)     mov (1|M0) r6.1<1>:ud r31.1<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r55 r6 null:0 0x0 0x0210C580 {A@1,$1} // load.ugm.d32x8t.a64: weights 17
(W)     sync.nop null {$2.src}
(W)     mov (1|M0) r7.0<1>:ud r23.2<0;1,0>:ud {I@7}
(W)     mov (1|M0) r7.1<1>:ud r31.2<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r56 r7 null:0 0x0 0x0210C580 {A@1,$2} // load.ugm.d32x8t.a64: weights 18
(W)     sync.nop null {$3.src}
(W)     mov (1|M0) r8.0<1>:ud r23.3<0;1,0>:ud {I@7}
(W)     mov (1|M0) r8.1<1>:ud r31.3<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r57 r8 null:0 0x0 0x0210C580 {A@1,$3} // load.ugm.d32x8t.a64: weights 19
(W)     sync.nop null {$4.src}
(W)     mov (1|M0) r9.0<1>:ud r23.4<0;1,0>:ud {I@7}
(W)     mov (1|M0) r9.1<1>:ud r31.4<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r58 r9 null:0 0x0 0x0210C580 {A@1,$4} // load.ugm.d32x8t.a64: weights 20
(W)     sync.nop null {$5.src}
(W)     mov (1|M0) r10.0<1>:ud r23.5<0;1,0>:ud {I@7}
(W)     mov (1|M0) r10.1<1>:ud r31.5<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r59 r10 null:0 0x0 0x0210C580 {A@1,$5} // load.ugm.d32x8t.a64: weights 21
(W)     sync.nop null {$6.src}
(W)     mov (1|M0) r11.0<1>:ud r23.6<0;1,0>:ud {I@7}
(W)     mov (1|M0) r11.1<1>:ud r31.6<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r60 r11 null:0 0x0 0x0210C580 {A@1,$6} // load.ugm.d32x8t.a64: weights 22
(W)     sync.nop null {$7.src}
(W)     mov (1|M0) r12.0<1>:ud r23.7<0;1,0>:ud {I@7}
(W)     mov (1|M0) r12.1<1>:ud r31.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r61 r12 null:0 0x0 0x0210C580 {A@1,$7} // load.ugm.d32x8t.a64: weights 23
(W)     sync.nop null {$8.src}
(W)     mov (1|M0) r13.0<1>:ud r24.0<0;1,0>:ud {I@7}
(W)     mov (1|M0) r13.1<1>:ud r32.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r62 r13 null:0 0x0 0x0210C580 {A@1,$8} // load.ugm.d32x8t.a64: weights 24
(W)     sync.nop null {$9.src}
(W)     mov (1|M0) r14.0<1>:ud r24.1<0;1,0>:ud {I@7}
(W)     mov (1|M0) r14.1<1>:ud r32.1<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r63 r14 null:0 0x0 0x0210C580 {A@1,$9} // load.ugm.d32x8t.a64: weights 25
(W)     sync.nop null {$10.src}
(W)     mov (1|M0) r15.0<1>:ud r24.2<0;1,0>:ud {I@7}
(W)     mov (1|M0) r15.1<1>:ud r32.2<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r64 r15 null:0 0x0 0x0210C580 {A@1,$10} // load.ugm.d32x8t.a64: weights 26
(W)     sync.nop null {$11.src}
(W)     mov (1|M0) r16.0<1>:ud r24.3<0;1,0>:ud {I@7}
(W)     mov (1|M0) r16.1<1>:ud r32.3<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r65 r16 null:0 0x0 0x0210C580 {A@1,$11} // load.ugm.d32x8t.a64: weights 27
(W)     sync.nop null {$12.src}
(W)     mov (1|M0) r17.0<1>:ud r24.4<0;1,0>:ud {I@7}
(W)     mov (1|M0) r17.1<1>:ud r32.4<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r66 r17 null:0 0x0 0x0210C580 {A@1,$12} // load.ugm.d32x8t.a64: weights 28
(W)     sync.nop null {$13.src}
(W)     mov (1|M0) r18.0<1>:ud r24.5<0;1,0>:ud {I@7}
(W)     mov (1|M0) r18.1<1>:ud r32.5<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r67 r18 null:0 0x0 0x0210C580 {A@1,$13} // load.ugm.d32x8t.a64: weights 29
(W)     sync.nop null {$14.src}
(W)     mov (1|M0) r19.0<1>:ud r24.6<0;1,0>:ud {I@7}
(W)     mov (1|M0) r19.1<1>:ud r32.6<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r68 r19 null:0 0x0 0x0210C580 {A@1,$14} // load.ugm.d32x8t.a64: weights 30
(W)     sync.nop null {$15.src}
(W)     mov (1|M0) r20.0<1>:ud r24.7<0;1,0>:ud {I@7}
(W)     mov (1|M0) r20.1<1>:ud r32.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r69 r20 null:0 0x0 0x0210C580 {A@1,$15} // load.ugm.d32x8t.a64: weights 31
(W)     sync.nop null {$0.src}
(W)     mov (1|M0) r5.0<1>:ud r25.0<0;1,0>:ud {I@7}
(W)     mov (1|M0) r5.1<1>:ud r33.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r70 r5 null:0 0x0 0x0210C580 {A@1,$0} // load.ugm.d32x8t.a64: weights 32
(W)     sync.nop null {$1.src}
(W)     mov (1|M0) r6.0<1>:ud r25.1<0;1,0>:ud {I@7}
(W)     mov (1|M0) r6.1<1>:ud r33.1<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r71 r6 null:0 0x0 0x0210C580 {A@1,$1} // load.ugm.d32x8t.a64: weights 33
(W)     sync.nop null {$2.src}
(W)     mov (1|M0) r7.0<1>:ud r25.2<0;1,0>:ud {I@7}
(W)     mov (1|M0) r7.1<1>:ud r33.2<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r72 r7 null:0 0x0 0x0210C580 {A@1,$2} // load.ugm.d32x8t.a64: weights 34
(W)     sync.nop null {$3.src}
(W)     mov (1|M0) r8.0<1>:ud r25.3<0;1,0>:ud {I@7}
(W)     mov (1|M0) r8.1<1>:ud r33.3<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r73 r8 null:0 0x0 0x0210C580 {A@1,$3} // load.ugm.d32x8t.a64: weights 35
(W)     sync.nop null {$4.src}
(W)     mov (1|M0) r9.0<1>:ud r25.4<0;1,0>:ud {I@7}
(W)     mov (1|M0) r9.1<1>:ud r33.4<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r74 r9 null:0 0x0 0x0210C580 {A@1,$4} // load.ugm.d32x8t.a64: weights 36
(W)     sync.nop null {$5.src}
(W)     mov (1|M0) r10.0<1>:ud r25.5<0;1,0>:ud {I@7}
(W)     mov (1|M0) r10.1<1>:ud r33.5<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r75 r10 null:0 0x0 0x0210C580 {A@1,$5} // load.ugm.d32x8t.a64: weights 37
(W)     sync.nop null {$6.src}
(W)     mov (1|M0) r11.0<1>:ud r25.6<0;1,0>:ud {I@7}
(W)     mov (1|M0) r11.1<1>:ud r33.6<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r76 r11 null:0 0x0 0x0210C580 {A@1,$6} // load.ugm.d32x8t.a64: weights 38
(W)     sync.nop null {$7.src}
(W)     mov (1|M0) r12.0<1>:ud r25.7<0;1,0>:ud {I@7}
(W)     mov (1|M0) r12.1<1>:ud r33.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r77 r12 null:0 0x0 0x0210C580 {A@1,$7} // load.ugm.d32x8t.a64: weights 39
(W)     sync.nop null {$8.src}
(W)     mov (1|M0) r13.0<1>:ud r26.0<0;1,0>:ud {I@7}
(W)     mov (1|M0) r13.1<1>:ud r34.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r78 r13 null:0 0x0 0x0210C580 {A@1,$8} // load.ugm.d32x8t.a64: weights 40
(W)     sync.nop null {$9.src}
(W)     mov (1|M0) r14.0<1>:ud r26.1<0;1,0>:ud {I@7}
(W)     mov (1|M0) r14.1<1>:ud r34.1<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r79 r14 null:0 0x0 0x0210C580 {A@1,$9} // load.ugm.d32x8t.a64: weights 41
(W)     sync.nop null {$10.src}
(W)     mov (1|M0) r15.0<1>:ud r26.2<0;1,0>:ud {I@7}
(W)     mov (1|M0) r15.1<1>:ud r34.2<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r80 r15 null:0 0x0 0x0210C580 {A@1,$10} // load.ugm.d32x8t.a64: weights 42
(W)     sync.nop null {$11.src}
(W)     mov (1|M0) r16.0<1>:ud r26.3<0;1,0>:ud {I@7}
(W)     mov (1|M0) r16.1<1>:ud r34.3<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r81 r16 null:0 0x0 0x0210C580 {A@1,$11} // load.ugm.d32x8t.a64: weights 43
(W)     sync.nop null {$12.src}
(W)     mov (1|M0) r17.0<1>:ud r26.4<0;1,0>:ud {I@7}
(W)     mov (1|M0) r17.1<1>:ud r34.4<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r82 r17 null:0 0x0 0x0210C580 {A@1,$12} // load.ugm.d32x8t.a64: weights 44
(W)     sync.nop null {$13.src}
(W)     mov (1|M0) r18.0<1>:ud r26.5<0;1,0>:ud {I@7}
(W)     mov (1|M0) r18.1<1>:ud r34.5<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r83 r18 null:0 0x0 0x0210C580 {A@1,$13} // load.ugm.d32x8t.a64: weights 45
(W)     sync.nop null {$14.src}
(W)     mov (1|M0) r19.0<1>:ud r26.6<0;1,0>:ud {I@7}
(W)     mov (1|M0) r19.1<1>:ud r34.6<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r84 r19 null:0 0x0 0x0210C580 {A@1,$14} // load.ugm.d32x8t.a64: weights 46
(W)     sync.nop null {$15.src}
(W)     mov (1|M0) r20.0<1>:ud r26.7<0;1,0>:ud {I@7}
(W)     mov (1|M0) r20.1<1>:ud r34.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r85 r20 null:0 0x0 0x0210C580 {A@1,$15} // load.ugm.d32x8t.a64: weights 47
(W)     sync.nop null {$0.src}
(W)     mov (1|M0) r5.0<1>:ud r27.0<0;1,0>:ud {I@7}
(W)     mov (1|M0) r5.1<1>:ud r35.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r86 r5 null:0 0x0 0x0210C580 {A@1,$0} // load.ugm.d32x8t.a64: weights 48
(W)     sync.nop null {$1.src}
(W)     mov (1|M0) r6.0<1>:ud r27.1<0;1,0>:ud {I@7}
(W)     mov (1|M0) r6.1<1>:ud r35.1<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r87 r6 null:0 0x0 0x0210C580 {A@1,$1} // load.ugm.d32x8t.a64: weights 49
(W)     sync.nop null {$2.src}
(W)     mov (1|M0) r7.0<1>:ud r27.2<0;1,0>:ud {I@7}
(W)     mov (1|M0) r7.1<1>:ud r35.2<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r88 r7 null:0 0x0 0x0210C580 {A@1,$2} // load.ugm.d32x8t.a64: weights 50
(W)     sync.nop null {$3.src}
(W)     mov (1|M0) r8.0<1>:ud r27.3<0;1,0>:ud {I@7}
(W)     mov (1|M0) r8.1<1>:ud r35.3<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r89 r8 null:0 0x0 0x0210C580 {A@1,$3} // load.ugm.d32x8t.a64: weights 51
(W)     sync.nop null {$4.src}
(W)     mov (1|M0) r9.0<1>:ud r27.4<0;1,0>:ud {I@7}
(W)     mov (1|M0) r9.1<1>:ud r35.4<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r90 r9 null:0 0x0 0x0210C580 {A@1,$4} // load.ugm.d32x8t.a64: weights 52
(W)     sync.nop null {$5.src}
(W)     mov (1|M0) r10.0<1>:ud r27.5<0;1,0>:ud {I@7}
(W)     mov (1|M0) r10.1<1>:ud r35.5<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r91 r10 null:0 0x0 0x0210C580 {A@1,$5} // load.ugm.d32x8t.a64: weights 53
(W)     sync.nop null {$6.src}
(W)     mov (1|M0) r11.0<1>:ud r27.6<0;1,0>:ud {I@7}
(W)     mov (1|M0) r11.1<1>:ud r35.6<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r92 r11 null:0 0x0 0x0210C580 {A@1,$6} // load.ugm.d32x8t.a64: weights 54
(W)     sync.nop null {$7.src}
(W)     mov (1|M0) r12.0<1>:ud r27.7<0;1,0>:ud {I@7}
(W)     mov (1|M0) r12.1<1>:ud r35.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r93 r12 null:0 0x0 0x0210C580 {A@1,$7} // load.ugm.d32x8t.a64: weights 55
(W)     sync.nop null {$8.src}
(W)     mov (1|M0) r13.0<1>:ud r28.0<0;1,0>:ud {I@7}
(W)     mov (1|M0) r13.1<1>:ud r36.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r94 r13 null:0 0x0 0x0210C580 {A@1,$8} // load.ugm.d32x8t.a64: weights 56
(W)     sync.nop null {$9.src}
(W)     mov (1|M0) r14.0<1>:ud r28.1<0;1,0>:ud {I@7}
(W)     mov (1|M0) r14.1<1>:ud r36.1<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r95 r14 null:0 0x0 0x0210C580 {A@1,$9} // load.ugm.d32x8t.a64: weights 57
(W)     sync.nop null {$10.src}
(W)     mov (1|M0) r15.0<1>:ud r28.2<0;1,0>:ud {I@7}
(W)     mov (1|M0) r15.1<1>:ud r36.2<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r96 r15 null:0 0x0 0x0210C580 {A@1,$10} // load.ugm.d32x8t.a64: weights 58
(W)     sync.nop null {$11.src}
(W)     mov (1|M0) r16.0<1>:ud r28.3<0;1,0>:ud {I@7}
(W)     mov (1|M0) r16.1<1>:ud r36.3<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r97 r16 null:0 0x0 0x0210C580 {A@1,$11} // load.ugm.d32x8t.a64: weights 59
(W)     sync.nop null {$12.src}
(W)     mov (1|M0) r17.0<1>:ud r28.4<0;1,0>:ud {I@7}
(W)     mov (1|M0) r17.1<1>:ud r36.4<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r98 r17 null:0 0x0 0x0210C580 {A@1,$12} // load.ugm.d32x8t.a64: weights 60
(W)     sync.nop null {$13.src}
(W)     mov (1|M0) r18.0<1>:ud r28.5<0;1,0>:ud {I@7}
(W)     mov (1|M0) r18.1<1>:ud r36.5<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r99 r18 null:0 0x0 0x0210C580 {A@1,$13} // load.ugm.d32x8t.a64: weights 61
(W)     sync.nop null {$14.src}
(W)     mov (1|M0) r19.0<1>:ud r28.6<0;1,0>:ud {I@7}
(W)     mov (1|M0) r19.1<1>:ud r36.6<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r100 r19 null:0 0x0 0x0210C580 {A@1,$14} // load.ugm.d32x8t.a64: weights 62
(W)     sync.nop null {$15.src}
(W)     mov (1|M0) r20.0<1>:ud r28.7<0;1,0>:ud {I@7}
(W)     mov (1|M0) r20.1<1>:ud r36.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r101 r20 null:0 0x0 0x0210C580 {A@1,$15} // load.ugm.d32x8t.a64: weights 63
(W)     send.ugm (1|M0) r102 r37 null:0 0x0 0x0220D580 {$0} // load.ugm.d32x16t.a64: values 0
(W)     sync.nop null {$0.dst}
(W)     mad (8|M0) r104.0<1>:f r104.0<1;0>:f r38.0<1;0>:bf r102.0<1>:f {$0.dst}
(W)     mad (8|M0) r105.0<1>:f r105.0<1;0>:f r38.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r106.0<1>:f r106.0<1;0>:f r39.0<1;0>:bf r102.0<1>:f {$1.dst}
(W)     mad (8|M0) r107.0<1>:f r107.0<1;0>:f r39.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r108.0<1>:f r108.0<1;0>:f r40.0<1;0>:bf r102.0<1>:f {$2.dst}
(W)     mad (8|M0) r109.0<1>:f r109.0<1;0>:f r40.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r110.0<1>:f r110.0<1;0>:f r41.0<1;0>:bf r102.0<1>:f {$3.dst}
(W)     mad (8|M0) r111.0<1>:f r111.0<1;0>:f r41.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r112.0<1>:f r112.0<1;0>:f r42.0<1;0>:bf r102.0<1>:f {$4.dst}
(W)     mad (8|M0) r113.0<1>:f r113.0<1;0>:f r42.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r114.0<1>:f r114.0<1;0>:f r43.0<1;0>:bf r102.0<1>:f {$5.dst}
(W)     mad (8|M0) r115.0<1>:f r115.0<1;0>:f r43.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r116.0<1>:f r116.0<1;0>:f r44.0<1;0>:bf r102.0<1>:f {$6.dst}
(W)     mad (8|M0) r117.0<1>:f r117.0<1;0>:f r44.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r118.0<1>:f r118.0<1;0>:f r45.0<1;0>:bf r102.0<1>:f {$7.dst}
(W)     mad (8|M0) r119.0<1>:f r119.0<1;0>:f r45.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r120.0<1>:f r120.0<1;0>:f r46.0<1;0>:bf r102.0<1>:f {$8.dst}
(W)     mad (8|M0) r121.0<1>:f r121.0<1;0>:f r46.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r122.0<1>:f r122.0<1;0>:f r47.0<1;0>:bf r102.0<1>:f {$9.dst}
(W)     mad (8|M0) r123.0<1>:f r123.0<1;0>:f r47.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r124.0<1>:f r124.0<1;0>:f r48.0<1;0>:bf r102.0<1>:f {$10.dst}
(W)     mad (8|M0) r125.0<1>:f r125.0<1;0>:f r48.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r126.0<1>:f r126.0<1;0>:f r49.0<1;0>:bf r102.0<1>:f {$11.dst}
(W)     mad (8|M0) r127.0<1>:f r127.0<1;0>:f r49.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r128.0<1>:f r128.0<1;0>:f r50.0<1;0>:bf r102.0<1>:f {$12.dst}
(W)     mad (8|M0) r129.0<1>:f r129.0<1;0>:f r50.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r130.0<1>:f r130.0<1;0>:f r51.0<1;0>:bf r102.0<1>:f {$13.dst}
(W)     mad (8|M0) r131.0<1>:f r131.0<1;0>:f r51.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r132.0<1>:f r132.0<1;0>:f r52.0<1;0>:bf r102.0<1>:f {$14.dst}
(W)     mad (8|M0) r133.0<1>:f r133.0<1;0>:f r52.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r134.0<1>:f r134.0<1;0>:f r53.0<1;0>:bf r102.0<1>:f {$15.dst}
(W)     mad (8|M0) r135.0<1>:f r135.0<1;0>:f r53.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r136.0<1>:f r136.0<1;0>:f r54.0<1;0>:bf r102.0<1>:f {$0.dst}
(W)     mad (8|M0) r137.0<1>:f r137.0<1;0>:f r54.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r138.0<1>:f r138.0<1;0>:f r55.0<1;0>:bf r102.0<1>:f {$1.dst}
(W)     mad (8|M0) r139.0<1>:f r139.0<1;0>:f r55.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r140.0<1>:f r140.0<1;0>:f r56.0<1;0>:bf r102.0<1>:f {$2.dst}
(W)     mad (8|M0) r141.0<1>:f r141.0<1;0>:f r56.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r142.0<1>:f r142.0<1;0>:f r57.0<1;0>:bf r102.0<1>:f {$3.dst}
(W)     mad (8|M0) r143.0<1>:f r143.0<1;0>:f r57.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r144.0<1>:f r144.0<1;0>:f r58.0<1;0>:bf r102.0<1>:f {$4.dst}
(W)     mad (8|M0) r145.0<1>:f r145.0<1;0>:f r58.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r146.0<1>:f r146.0<1;0>:f r59.0<1;0>:bf r102.0<1>:f {$5.dst}
(W)     mad (8|M0) r147.0<1>:f r147.0<1;0>:f r59.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r148.0<1>:f r148.0<1;0>:f r60.0<1;0>:bf r102.0<1>:f {$6.dst}
(W)     mad (8|M0) r149.0<1>:f r149.0<1;0>:f r60.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r150.0<1>:f r150.0<1;0>:f r61.0<1;0>:bf r102.0<1>:f {$7.dst}
(W)     mad (8|M0) r151.0<1>:f r151.0<1;0>:f r61.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r152.0<1>:f r152.0<1;0>:f r62.0<1;0>:bf r102.0<1>:f {$8.dst}
(W)     mad (8|M0) r153.0<1>:f r153.0<1;0>:f r62.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r154.0<1>:f r154.0<1;0>:f r63.0<1;0>:bf r102.0<1>:f {$9.dst}
(W)     mad (8|M0) r155.0<1>:f r155.0<1;0>:f r63.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r156.0<1>:f r156.0<1;0>:f r64.0<1;0>:bf r102.0<1>:f {$10.dst}
(W)     mad (8|M0) r157.0<1>:f r157.0<1;0>:f r64.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r158.0<1>:f r158.0<1;0>:f r65.0<1;0>:bf r102.0<1>:f {$11.dst}
(W)     mad (8|M0) r159.0<1>:f r159.0<1;0>:f r65.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r160.0<1>:f r160.0<1;0>:f r66.0<1;0>:bf r102.0<1>:f {$12.dst}
(W)     mad (8|M0) r161.0<1>:f r161.0<1;0>:f r66.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r162.0<1>:f r162.0<1;0>:f r67.0<1;0>:bf r102.0<1>:f {$13.dst}
(W)     mad (8|M0) r163.0<1>:f r163.0<1;0>:f r67.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r164.0<1>:f r164.0<1;0>:f r68.0<1;0>:bf r102.0<1>:f {$14.dst}
(W)     mad (8|M0) r165.0<1>:f r165.0<1;0>:f r68.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r166.0<1>:f r166.0<1;0>:f r69.0<1;0>:bf r102.0<1>:f {$15.dst}
(W)     mad (8|M0) r167.0<1>:f r167.0<1;0>:f r69.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r168.0<1>:f r168.0<1;0>:f r70.0<1;0>:bf r102.0<1>:f {$0.dst}
(W)     mad (8|M0) r169.0<1>:f r169.0<1;0>:f r70.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r170.0<1>:f r170.0<1;0>:f r71.0<1;0>:bf r102.0<1>:f {$1.dst}
(W)     mad (8|M0) r171.0<1>:f r171.0<1;0>:f r71.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r172.0<1>:f r172.0<1;0>:f r72.0<1;0>:bf r102.0<1>:f {$2.dst}
(W)     mad (8|M0) r173.0<1>:f r173.0<1;0>:f r72.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r174.0<1>:f r174.0<1;0>:f r73.0<1;0>:bf r102.0<1>:f {$3.dst}
(W)     mad (8|M0) r175.0<1>:f r175.0<1;0>:f r73.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r176.0<1>:f r176.0<1;0>:f r74.0<1;0>:bf r102.0<1>:f {$4.dst}
(W)     mad (8|M0) r177.0<1>:f r177.0<1;0>:f r74.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r178.0<1>:f r178.0<1;0>:f r75.0<1;0>:bf r102.0<1>:f {$5.dst}
(W)     mad (8|M0) r179.0<1>:f r179.0<1;0>:f r75.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r180.0<1>:f r180.0<1;0>:f r76.0<1;0>:bf r102.0<1>:f {$6.dst}
(W)     mad (8|M0) r181.0<1>:f r181.0<1;0>:f r76.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r182.0<1>:f r182.0<1;0>:f r77.0<1;0>:bf r102.0<1>:f {$7.dst}
(W)     mad (8|M0) r183.0<1>:f r183.0<1;0>:f r77.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r184.0<1>:f r184.0<1;0>:f r78.0<1;0>:bf r102.0<1>:f {$8.dst}
(W)     mad (8|M0) r185.0<1>:f r185.0<1;0>:f r78.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r186.0<1>:f r186.0<1;0>:f r79.0<1;0>:bf r102.0<1>:f {$9.dst}
(W)     mad (8|M0) r187.0<1>:f r187.0<1;0>:f r79.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r188.0<1>:f r188.0<1;0>:f r80.0<1;0>:bf r102.0<1>:f {$10.dst}
(W)     mad (8|M0) r189.0<1>:f r189.0<1;0>:f r80.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r190.0<1>:f r190.0<1;0>:f r81.0<1;0>:bf r102.0<1>:f {$11.dst}
(W)     mad (8|M0) r191.0<1>:f r191.0<1;0>:f r81.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r192.0<1>:f r192.0<1;0>:f r82.0<1;0>:bf r102.0<1>:f {$12.dst}
(W)     mad (8|M0) r193.0<1>:f r193.0<1;0>:f r82.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r194.0<1>:f r194.0<1;0>:f r83.0<1;0>:bf r102.0<1>:f {$13.dst}
(W)     mad (8|M0) r195.0<1>:f r195.0<1;0>:f r83.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r196.0<1>:f r196.0<1;0>:f r84.0<1;0>:bf r102.0<1>:f {$14.dst}
(W)     mad (8|M0) r197.0<1>:f r197.0<1;0>:f r84.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r198.0<1>:f r198.0<1;0>:f r85.0<1;0>:bf r102.0<1>:f {$15.dst}
(W)     mad (8|M0) r199.0<1>:f r199.0<1;0>:f r85.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r200.0<1>:f r200.0<1;0>:f r86.0<1;0>:bf r102.0<1>:f {$0.dst}
(W)     mad (8|M0) r201.0<1>:f r201.0<1;0>:f r86.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r202.0<1>:f r202.0<1;0>:f r87.0<1;0>:bf r102.0<1>:f {$1.dst}
(W)     mad (8|M0) r203.0<1>:f r203.0<1;0>:f r87.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r204.0<1>:f r204.0<1;0>:f r88.0<1;0>:bf r102.0<1>:f {$2.dst}
(W)     mad (8|M0) r205.0<1>:f r205.0<1;0>:f r88.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r206.0<1>:f r206.0<1;0>:f r89.0<1;0>:bf r102.0<1>:f {$3.dst}
(W)     mad (8|M0) r207.0<1>:f r207.0<1;0>:f r89.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r208.0<1>:f r208.0<1;0>:f r90.0<1;0>:bf r102.0<1>:f {$4.dst}
(W)     mad (8|M0) r209.0<1>:f r209.0<1;0>:f r90.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r210.0<1>:f r210.0<1;0>:f r91.0<1;0>:bf r102.0<1>:f {$5.dst}
(W)     mad (8|M0) r211.0<1>:f r211.0<1;0>:f r91.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r212.0<1>:f r212.0<1;0>:f r92.0<1;0>:bf r102.0<1>:f {$6.dst}
(W)     mad (8|M0) r213.0<1>:f r213.0<1;0>:f r92.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r214.0<1>:f r214.0<1;0>:f r93.0<1;0>:bf r102.0<1>:f {$7.dst}
(W)     mad (8|M0) r215.0<1>:f r215.0<1;0>:f r93.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r216.0<1>:f r216.0<1;0>:f r94.0<1;0>:bf r102.0<1>:f {$8.dst}
(W)     mad (8|M0) r217.0<1>:f r217.0<1;0>:f r94.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r218.0<1>:f r218.0<1;0>:f r95.0<1;0>:bf r102.0<1>:f {$9.dst}
(W)     mad (8|M0) r219.0<1>:f r219.0<1;0>:f r95.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r220.0<1>:f r220.0<1;0>:f r96.0<1;0>:bf r102.0<1>:f {$10.dst}
(W)     mad (8|M0) r221.0<1>:f r221.0<1;0>:f r96.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r222.0<1>:f r222.0<1;0>:f r97.0<1;0>:bf r102.0<1>:f {$11.dst}
(W)     mad (8|M0) r223.0<1>:f r223.0<1;0>:f r97.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r224.0<1>:f r224.0<1;0>:f r98.0<1;0>:bf r102.0<1>:f {$12.dst}
(W)     mad (8|M0) r225.0<1>:f r225.0<1;0>:f r98.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r226.0<1>:f r226.0<1;0>:f r99.0<1;0>:bf r102.0<1>:f {$13.dst}
(W)     mad (8|M0) r227.0<1>:f r227.0<1;0>:f r99.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r228.0<1>:f r228.0<1;0>:f r100.0<1;0>:bf r102.0<1>:f {$14.dst}
(W)     mad (8|M0) r229.0<1>:f r229.0<1;0>:f r100.8<1;0>:bf r103.0<1>:f
(W)     mad (8|M0) r230.0<1>:f r230.0<1;0>:f r101.0<1;0>:bf r102.0<1>:f {$15.dst}
(W)     mad (8|M0) r231.0<1>:f r231.0<1;0>:f r101.8<1;0>:bf r103.0<1>:f
(W)     addc (8|M0) r21.0<1>:ud r21.0<1;1,0>:ud 0x20:ud {AccWrEn}
(W)     mov (8|M0) r232.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r29.0<1>:ud r29.0<1;1,0>:ud r232.0<1;1,0>:ud {I@1}
(W)     addc (8|M0) r22.0<1>:ud r22.0<1;1,0>:ud 0x20:ud {AccWrEn,I@3}
(W)     mov (8|M0) r232.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r30.0<1>:ud r30.0<1;1,0>:ud r232.0<1;1,0>:ud {I@1}
(W)     addc (8|M0) r23.0<1>:ud r23.0<1;1,0>:ud 0x20:ud {AccWrEn,I@3}
(W)     mov (8|M0) r232.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r31.0<1>:ud r31.0<1;1,0>:ud r232.0<1;1,0>:ud {I@1}
(W)     addc (8|M0) r24.0<1>:ud r24.0<1;1,0>:ud 0x20:ud {AccWrEn,I@3}
(W)     mov (8|M0) r232.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r32.0<1>:ud r32.0<1;1,0>:ud r232.0<1;1,0>:ud {I@1}
(W)     addc (8|M0) r25.0<1>:ud r25.0<1;1,0>:ud 0x20:ud {AccWrEn,I@3}
(W)     mov (8|M0) r232.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r33.0<1>:ud r33.0<1;1,0>:ud r232.0<1;1,0>:ud {I@1}
(W)     addc (8|M0) r26.0<1>:ud r26.0<1;1,0>:ud 0x20:ud {AccWrEn,I@3}
(W)     mov (8|M0) r232.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r34.0<1>:ud r34.0<1;1,0>:ud r232.0<1;1,0>:ud {I@1}
(W)     addc (8|M0) r27.0<1>:ud r27.0<1;1,0>:ud 0x20:ud {AccWrEn,I@3}
(W)     mov (8|M0) r232.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r35.0<1>:ud r35.0<1;1,0>:ud r232.0<1;1,0>:ud {I@1}
(W)     addc (8|M0) r28.0<1>:ud r28.0<1;1,0>:ud 0x20:ud {AccWrEn,I@3}
(W)     mov (8|M0) r232.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r36.0<1>:ud r36.0<1;1,0>:ud r232.0<1;1,0>:ud {I@1}
(W)     sync.nop null {$0.src}
(W)     addc (1|M0) r37.0<1>:ud r37.0<0;1,0>:ud 0x40:ud {AccWrEn,I@3}
(W)     mov (1|M0) r3.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r37.1<1>:ud r37.1<0;1,0>:ud r3.0<0;1,0>:ud {I@1}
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
(W)     add (8|M0) r104.0<1>:f r104.0<1;1,0>:f r105.0<1;1,0>:f
(W)     add (8|M0) r106.0<1>:f r106.0<1;1,0>:f r107.0<1;1,0>:f
(W)     add (8|M0) r108.0<1>:f r108.0<1;1,0>:f r109.0<1;1,0>:f
(W)     add (8|M0) r110.0<1>:f r110.0<1;1,0>:f r111.0<1;1,0>:f
(W)     add (8|M0) r112.0<1>:f r112.0<1;1,0>:f r113.0<1;1,0>:f
(W)     add (8|M0) r114.0<1>:f r114.0<1;1,0>:f r115.0<1;1,0>:f
(W)     add (8|M0) r116.0<1>:f r116.0<1;1,0>:f r117.0<1;1,0>:f
(W)     add (8|M0) r118.0<1>:f r118.0<1;1,0>:f r119.0<1;1,0>:f
(W)     mov (4|M0) r5.0<1>:ud r104.4<1;1,0>:ud {F@7}
(W)     mov (4|M0) r5.4<1>:ud r106.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r104.4<1>:ud r106.0<1;1,0>:ud {F@7}
(W)     add (8|M0) r104.0<1>:f r104.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r108.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r110.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r108.4<1>:ud r110.0<1;1,0>:ud {F@6}
(W)     add (8|M0) r108.0<1>:f r108.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r112.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r114.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r112.4<1>:ud r114.0<1;1,0>:ud {F@5}
(W)     add (8|M0) r112.0<1>:f r112.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r116.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r118.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r116.4<1>:ud r118.0<1;1,0>:ud {F@4}
(W)     add (8|M0) r116.0<1>:f r116.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r104.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r108.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r104.2<4;2,1>:ud {A@4}
(W)     mov (4|M0) r6.4<1>:ud r108.2<4;2,1>:ud {A@1}
(W)     add (8|M0) r104.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r112.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r116.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r112.2<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.4<1>:ud r116.2<4;2,1>:ud {A@1}
(W)     add (8|M0) r112.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r104.0<2;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r112.0<2;1,0>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r104.1<2;1,0>:ud {A@1}
(W)     mov (4|M0) r6.4<1>:ud r112.1<2;1,0>:ud {A@1}
(W)     add (8|M0) r9.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {I@1}
(W)     add (8|M0) r120.0<1>:f r120.0<1;1,0>:f r121.0<1;1,0>:f
(W)     add (8|M0) r122.0<1>:f r122.0<1;1,0>:f r123.0<1;1,0>:f
(W)     add (8|M0) r124.0<1>:f r124.0<1;1,0>:f r125.0<1;1,0>:f
(W)     add (8|M0) r126.0<1>:f r126.0<1;1,0>:f r127.0<1;1,0>:f
(W)     add (8|M0) r128.0<1>:f r128.0<1;1,0>:f r129.0<1;1,0>:f
(W)     add (8|M0) r130.0<1>:f r130.0<1;1,0>:f r131.0<1;1,0>:f
(W)     add (8|M0) r132.0<1>:f r132.0<1;1,0>:f r133.0<1;1,0>:f
(W)     add (8|M0) r134.0<1>:f r134.0<1;1,0>:f r135.0<1;1,0>:f
(W)     mov (4|M0) r5.0<1>:ud r120.4<1;1,0>:ud {A@3}
(W)     mov (4|M0) r5.4<1>:ud r122.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r120.4<1>:ud r122.0<1;1,0>:ud {F@7}
(W)     add (8|M0) r120.0<1>:f r120.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r124.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r126.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r124.4<1>:ud r126.0<1;1,0>:ud {F@6}
(W)     add (8|M0) r124.0<1>:f r124.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r128.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r130.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r128.4<1>:ud r130.0<1;1,0>:ud {F@5}
(W)     add (8|M0) r128.0<1>:f r128.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r132.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r134.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r132.4<1>:ud r134.0<1;1,0>:ud {F@4}
(W)     add (8|M0) r132.0<1>:f r132.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r120.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r124.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r120.2<4;2,1>:ud {A@4}
(W)     mov (4|M0) r6.4<1>:ud r124.2<4;2,1>:ud {A@1}
(W)     add (8|M0) r120.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r128.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r132.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r128.2<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.4<1>:ud r132.2<4;2,1>:ud {A@1}
(W)     add (8|M0) r128.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r120.0<2;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r128.0<2;1,0>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r120.1<2;1,0>:ud {A@1}
(W)     mov (4|M0) r6.4<1>:ud r128.1<2;1,0>:ud {A@1}
(W)     add (8|M0) r10.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {I@1}
(W)     add (8|M0) r136.0<1>:f r136.0<1;1,0>:f r137.0<1;1,0>:f
(W)     add (8|M0) r138.0<1>:f r138.0<1;1,0>:f r139.0<1;1,0>:f
(W)     add (8|M0) r140.0<1>:f r140.0<1;1,0>:f r141.0<1;1,0>:f
(W)     add (8|M0) r142.0<1>:f r142.0<1;1,0>:f r143.0<1;1,0>:f
(W)     add (8|M0) r144.0<1>:f r144.0<1;1,0>:f r145.0<1;1,0>:f
(W)     add (8|M0) r146.0<1>:f r146.0<1;1,0>:f r147.0<1;1,0>:f
(W)     add (8|M0) r148.0<1>:f r148.0<1;1,0>:f r149.0<1;1,0>:f
(W)     add (8|M0) r150.0<1>:f r150.0<1;1,0>:f r151.0<1;1,0>:f
(W)     mov (4|M0) r5.0<1>:ud r136.4<1;1,0>:ud {A@3}
(W)     mov (4|M0) r5.4<1>:ud r138.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r136.4<1>:ud r138.0<1;1,0>:ud {F@7}
(W)     add (8|M0) r136.0<1>:f r136.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r140.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r142.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r140.4<1>:ud r142.0<1;1,0>:ud {F@6}
(W)     add (8|M0) r140.0<1>:f r140.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r144.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r146.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r144.4<1>:ud r146.0<1;1,0>:ud {F@5}
(W)     add (8|M0) r144.0<1>:f r144.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r148.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r150.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r148.4<1>:ud r150.0<1;1,0>:ud {F@4}
(W)     add (8|M0) r148.0<1>:f r148.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r136.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r140.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r136.2<4;2,1>:ud {A@4}
(W)     mov (4|M0) r6.4<1>:ud r140.2<4;2,1>:ud {A@1}
(W)     add (8|M0) r136.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r144.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r148.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r144.2<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.4<1>:ud r148.2<4;2,1>:ud {A@1}
(W)     add (8|M0) r144.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r136.0<2;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r144.0<2;1,0>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r136.1<2;1,0>:ud {A@1}
(W)     mov (4|M0) r6.4<1>:ud r144.1<2;1,0>:ud {A@1}
(W)     add (8|M0) r11.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {I@1}
(W)     add (8|M0) r152.0<1>:f r152.0<1;1,0>:f r153.0<1;1,0>:f
(W)     add (8|M0) r154.0<1>:f r154.0<1;1,0>:f r155.0<1;1,0>:f
(W)     add (8|M0) r156.0<1>:f r156.0<1;1,0>:f r157.0<1;1,0>:f
(W)     add (8|M0) r158.0<1>:f r158.0<1;1,0>:f r159.0<1;1,0>:f
(W)     add (8|M0) r160.0<1>:f r160.0<1;1,0>:f r161.0<1;1,0>:f
(W)     add (8|M0) r162.0<1>:f r162.0<1;1,0>:f r163.0<1;1,0>:f
(W)     add (8|M0) r164.0<1>:f r164.0<1;1,0>:f r165.0<1;1,0>:f
(W)     add (8|M0) r166.0<1>:f r166.0<1;1,0>:f r167.0<1;1,0>:f
(W)     mov (4|M0) r5.0<1>:ud r152.4<1;1,0>:ud {A@3}
(W)     mov (4|M0) r5.4<1>:ud r154.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r152.4<1>:ud r154.0<1;1,0>:ud {F@7}
(W)     add (8|M0) r152.0<1>:f r152.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r156.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r158.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r156.4<1>:ud r158.0<1;1,0>:ud {F@6}
(W)     add (8|M0) r156.0<1>:f r156.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r160.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r162.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r160.4<1>:ud r162.0<1;1,0>:ud {F@5}
(W)     add (8|M0) r160.0<1>:f r160.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r164.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r166.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r164.4<1>:ud r166.0<1;1,0>:ud {F@4}
(W)     add (8|M0) r164.0<1>:f r164.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r152.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r156.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r152.2<4;2,1>:ud {A@4}
(W)     mov (4|M0) r6.4<1>:ud r156.2<4;2,1>:ud {A@1}
(W)     add (8|M0) r152.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r160.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r164.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r160.2<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.4<1>:ud r164.2<4;2,1>:ud {A@1}
(W)     add (8|M0) r160.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r152.0<2;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r160.0<2;1,0>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r152.1<2;1,0>:ud {A@1}
(W)     mov (4|M0) r6.4<1>:ud r160.1<2;1,0>:ud {A@1}
(W)     add (8|M0) r12.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {I@1}
(W)     add (8|M0) r168.0<1>:f r168.0<1;1,0>:f r169.0<1;1,0>:f
(W)     add (8|M0) r170.0<1>:f r170.0<1;1,0>:f r171.0<1;1,0>:f
(W)     add (8|M0) r172.0<1>:f r172.0<1;1,0>:f r173.0<1;1,0>:f
(W)     add (8|M0) r174.0<1>:f r174.0<1;1,0>:f r175.0<1;1,0>:f
(W)     add (8|M0) r176.0<1>:f r176.0<1;1,0>:f r177.0<1;1,0>:f
(W)     add (8|M0) r178.0<1>:f r178.0<1;1,0>:f r179.0<1;1,0>:f
(W)     add (8|M0) r180.0<1>:f r180.0<1;1,0>:f r181.0<1;1,0>:f
(W)     add (8|M0) r182.0<1>:f r182.0<1;1,0>:f r183.0<1;1,0>:f
(W)     mov (4|M0) r5.0<1>:ud r168.4<1;1,0>:ud {A@3}
(W)     mov (4|M0) r5.4<1>:ud r170.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r168.4<1>:ud r170.0<1;1,0>:ud {F@7}
(W)     add (8|M0) r168.0<1>:f r168.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r172.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r174.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r172.4<1>:ud r174.0<1;1,0>:ud {F@6}
(W)     add (8|M0) r172.0<1>:f r172.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r176.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r178.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r176.4<1>:ud r178.0<1;1,0>:ud {F@5}
(W)     add (8|M0) r176.0<1>:f r176.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r180.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r182.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r180.4<1>:ud r182.0<1;1,0>:ud {F@4}
(W)     add (8|M0) r180.0<1>:f r180.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r168.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r172.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r168.2<4;2,1>:ud {A@4}
(W)     mov (4|M0) r6.4<1>:ud r172.2<4;2,1>:ud {A@1}
(W)     add (8|M0) r168.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r176.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r180.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r176.2<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.4<1>:ud r180.2<4;2,1>:ud {A@1}
(W)     add (8|M0) r176.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r168.0<2;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r176.0<2;1,0>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r168.1<2;1,0>:ud {A@1}
(W)     mov (4|M0) r6.4<1>:ud r176.1<2;1,0>:ud {A@1}
(W)     add (8|M0) r13.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {I@1}
(W)     add (8|M0) r184.0<1>:f r184.0<1;1,0>:f r185.0<1;1,0>:f
(W)     add (8|M0) r186.0<1>:f r186.0<1;1,0>:f r187.0<1;1,0>:f
(W)     add (8|M0) r188.0<1>:f r188.0<1;1,0>:f r189.0<1;1,0>:f
(W)     add (8|M0) r190.0<1>:f r190.0<1;1,0>:f r191.0<1;1,0>:f
(W)     add (8|M0) r192.0<1>:f r192.0<1;1,0>:f r193.0<1;1,0>:f
(W)     add (8|M0) r194.0<1>:f r194.0<1;1,0>:f r195.0<1;1,0>:f
(W)     add (8|M0) r196.0<1>:f r196.0<1;1,0>:f r197.0<1;1,0>:f
(W)     add (8|M0) r198.0<1>:f r198.0<1;1,0>:f r199.0<1;1,0>:f
(W)     mov (4|M0) r5.0<1>:ud r184.4<1;1,0>:ud {A@3}
(W)     mov (4|M0) r5.4<1>:ud r186.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r184.4<1>:ud r186.0<1;1,0>:ud {F@7}
(W)     add (8|M0) r184.0<1>:f r184.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r188.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r190.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r188.4<1>:ud r190.0<1;1,0>:ud {F@6}
(W)     add (8|M0) r188.0<1>:f r188.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r192.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r194.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r192.4<1>:ud r194.0<1;1,0>:ud {F@5}
(W)     add (8|M0) r192.0<1>:f r192.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r196.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r198.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r196.4<1>:ud r198.0<1;1,0>:ud {F@4}
(W)     add (8|M0) r196.0<1>:f r196.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r184.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r188.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r184.2<4;2,1>:ud {A@4}
(W)     mov (4|M0) r6.4<1>:ud r188.2<4;2,1>:ud {A@1}
(W)     add (8|M0) r184.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r192.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r196.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r192.2<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.4<1>:ud r196.2<4;2,1>:ud {A@1}
(W)     add (8|M0) r192.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r184.0<2;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r192.0<2;1,0>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r184.1<2;1,0>:ud {A@1}
(W)     mov (4|M0) r6.4<1>:ud r192.1<2;1,0>:ud {A@1}
(W)     add (8|M0) r14.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {I@1}
(W)     add (8|M0) r200.0<1>:f r200.0<1;1,0>:f r201.0<1;1,0>:f
(W)     add (8|M0) r202.0<1>:f r202.0<1;1,0>:f r203.0<1;1,0>:f
(W)     add (8|M0) r204.0<1>:f r204.0<1;1,0>:f r205.0<1;1,0>:f
(W)     add (8|M0) r206.0<1>:f r206.0<1;1,0>:f r207.0<1;1,0>:f
(W)     add (8|M0) r208.0<1>:f r208.0<1;1,0>:f r209.0<1;1,0>:f
(W)     add (8|M0) r210.0<1>:f r210.0<1;1,0>:f r211.0<1;1,0>:f
(W)     add (8|M0) r212.0<1>:f r212.0<1;1,0>:f r213.0<1;1,0>:f
(W)     add (8|M0) r214.0<1>:f r214.0<1;1,0>:f r215.0<1;1,0>:f
(W)     mov (4|M0) r5.0<1>:ud r200.4<1;1,0>:ud {A@3}
(W)     mov (4|M0) r5.4<1>:ud r202.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r200.4<1>:ud r202.0<1;1,0>:ud {F@7}
(W)     add (8|M0) r200.0<1>:f r200.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r204.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r206.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r204.4<1>:ud r206.0<1;1,0>:ud {F@6}
(W)     add (8|M0) r204.0<1>:f r204.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r208.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r210.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r208.4<1>:ud r210.0<1;1,0>:ud {F@5}
(W)     add (8|M0) r208.0<1>:f r208.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r212.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r214.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r212.4<1>:ud r214.0<1;1,0>:ud {F@4}
(W)     add (8|M0) r212.0<1>:f r212.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r200.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r204.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r200.2<4;2,1>:ud {A@4}
(W)     mov (4|M0) r6.4<1>:ud r204.2<4;2,1>:ud {A@1}
(W)     add (8|M0) r200.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r208.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r212.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r208.2<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.4<1>:ud r212.2<4;2,1>:ud {A@1}
(W)     add (8|M0) r208.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r200.0<2;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r208.0<2;1,0>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r200.1<2;1,0>:ud {A@1}
(W)     mov (4|M0) r6.4<1>:ud r208.1<2;1,0>:ud {A@1}
(W)     add (8|M0) r15.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {I@1}
(W)     add (8|M0) r216.0<1>:f r216.0<1;1,0>:f r217.0<1;1,0>:f
(W)     add (8|M0) r218.0<1>:f r218.0<1;1,0>:f r219.0<1;1,0>:f
(W)     add (8|M0) r220.0<1>:f r220.0<1;1,0>:f r221.0<1;1,0>:f
(W)     add (8|M0) r222.0<1>:f r222.0<1;1,0>:f r223.0<1;1,0>:f
(W)     add (8|M0) r224.0<1>:f r224.0<1;1,0>:f r225.0<1;1,0>:f
(W)     add (8|M0) r226.0<1>:f r226.0<1;1,0>:f r227.0<1;1,0>:f
(W)     add (8|M0) r228.0<1>:f r228.0<1;1,0>:f r229.0<1;1,0>:f
(W)     add (8|M0) r230.0<1>:f r230.0<1;1,0>:f r231.0<1;1,0>:f
(W)     mov (4|M0) r5.0<1>:ud r216.4<1;1,0>:ud {A@3}
(W)     mov (4|M0) r5.4<1>:ud r218.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r216.4<1>:ud r218.0<1;1,0>:ud {F@7}
(W)     add (8|M0) r216.0<1>:f r216.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r220.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r222.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r220.4<1>:ud r222.0<1;1,0>:ud {F@6}
(W)     add (8|M0) r220.0<1>:f r220.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r224.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r226.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r224.4<1>:ud r226.0<1;1,0>:ud {F@5}
(W)     add (8|M0) r224.0<1>:f r224.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r228.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r230.4<1;1,0>:ud {A@1}
(W)     mov (4|M0) r228.4<1>:ud r230.0<1;1,0>:ud {F@4}
(W)     add (8|M0) r228.0<1>:f r228.0<1;1,0>:f r5.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r216.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r220.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r216.2<4;2,1>:ud {A@4}
(W)     mov (4|M0) r6.4<1>:ud r220.2<4;2,1>:ud {A@1}
(W)     add (8|M0) r216.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r224.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r228.0<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r224.2<4;2,1>:ud {A@1}
(W)     mov (4|M0) r6.4<1>:ud r228.2<4;2,1>:ud {A@1}
(W)     add (8|M0) r224.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {A@1}
(W)     mov (4|M0) r5.0<1>:ud r216.0<2;1,0>:ud {A@1}
(W)     mov (4|M0) r5.4<1>:ud r224.0<2;1,0>:ud {A@1}
(W)     mov (4|M0) r6.0<1>:ud r216.1<2;1,0>:ud {A@1}
(W)     mov (4|M0) r6.4<1>:ud r224.1<2;1,0>:ud {A@1}
(W)     add (8|M0) r16.0<1>:f r5.0<1;1,0>:f r6.0<1;1,0>:f {I@1}
(W)     mul (1|M0) r204.0<1>:ud r2.0<0;1,0>:ud r4.2<0;1,0>:uw
(W)     mul (1|M0) r204.1<1>:ud r2.0<0;1,0>:ud r4.3<0;1,0>:uw {I@1}
(W)     shl (1|M0) r204.1<1>:ud r204.1<0;1,0>:ud 16:w {I@1}
(W)     add (1|M0) r204.0<1>:ud r204.0<0;1,0>:ud r204.1<0;1,0>:ud {I@1}
(W)     add (1|M0) r204.0<1>:ud r204.0<0;1,0>:ud r4.0<0;1,0>:ud {I@1}
(W)     shl (1|M0) r204.2<1>:ud r204.0<0;1,0>:ud 2:w {I@1}
(W)     shr (1|M0) r204.3<1>:ud r204.0<0;1,0>:ud 30:w {I@1}
(W)     addc (1|M0) r205.0<1>:ud r204.2<0;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r206.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r206.0<1>:ud r206.0<0;1,0>:ud r204.3<0;1,0>:ud {I@1}
(W)     add (1|M0) r205.1<1>:ud r206.0<0;1,0>:ud r1.5<0;1,0>:ud {I@1}
(W)     shl (1|M0) r204.4<1>:ud r2.0<0;1,0>:ud 2:w {I@5}  // bytes from one token to the next
(W)     shr (1|M0) r204.5<1>:ud r2.0<0;1,0>:ud 30:w {I@1}
(W)     cmp (8|M0) (lt)f1.0 null<1>:ud r204.4<0;1,0>:ud 0xe0:ud {I@1}
(W)     add (1|M0) r204.4<1>:d r204.4<0;1,0>:d -224:w {I@2}
(W&f1.0) add (1|M0) r204.5<1>:d r204.5<0;1,0>:d -1:w {I@1}
(W)     add (1|M0) r204.6<1>:d r1.6<0;1,0>:d -r4.1<0;1,0>:d {I@1}  // tokens left
(W)     add (1|M0) r204.7<1>:d r2.0<0;1,0>:d -r4.0<0;1,0>:d {I@1}  // rows left
(W)     mov (8|M0) r207.0<1>:uw 0x76543210:uv
(W)     mov (8|M0) r207.0<1>:ud r207.0<1;1,0>:uw {I@1}
(W)     shl (8|M0) r208.0<1>:ud r207.0<1;1,0>:ud 2:w {I@1}
(W)     sel (1|M0) (lt)f0.0 r206.7<1>:d r204.7<0;1,0>:d 0x8:w {I@4}
(W)     mov (2|M0) r216.0<1>:ud r205.0<1;1,0>:ud {A@3}
(W)     cmp (8|M0) (gt)f1.0 null<1>:d r204.6<0;1,0>:d 0x0:w {I@6}
(W&f1.0) cmp (8|M0) (ge)f1.0 null<1>:d r204.7<0;1,0>:d 0x8:w {I@1}
(W&f1.0) send.ugm (1|M0) null r216 r9:1 0x0 0x0204C584 {A@1,$0} // store.ugm.d32x8t.a64
(W)     cmp (8|M0) (gt)f1.0 null<1>:d r204.6<0;1,0>:d 0x0:w {I@1}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:d r204.7<0;1,0>:d 0x8:w {I@1}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:d r207.0<1;1,0>:d r206.7<0;1,0>:d {I@1}
(W)     addc (8|M0) r209.0<1>:ud r208.0<1;1,0>:ud r205.0<0;1,0>:ud {AccWrEn,I@7}
(W)     mov (8|M0) r210.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r210.0<1>:ud r210.0<1;1,0>:ud r205.1<0;1,0>:ud {I@1}
(W)     mov (4|M0) r212.0<2>:ud r209.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r212.1<2>:ud r210.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r213.0<2>:ud r209.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r213.1<2>:ud r210.4<1;1,0>:ud {I@1}
(W)     sync.nop null {$0.src}
(W&f1.0) send.ugm (8|M0) null r212 r9:1 0x0 0x04040584 {A@1,$0} // store.ugm.d32.a64
(W)     addc (1|M0) r205.0<1>:ud r205.0<0;1,0>:ud 0x20:ud {AccWrEn,I@7}
(W)     mov (1|M0) r206.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r205.1<1>:ud r205.1<0;1,0>:ud r206.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r204.7<1>:d r204.7<0;1,0>:d -8:w {I@7}  // rows left from this block on
(W)     sel (1|M0) (lt)f0.0 r206.7<1>:d r204.7<0;1,0>:d 0x8:w {I@1}
(W)     mov (2|M0) r217.0<1>:ud r205.0<1;1,0>:ud {I@3}
(W)     cmp (8|M0) (gt)f1.0 null<1>:d r204.6<0;1,0>:d 0x0:w {I@3}
(W&f1.0) cmp (8|M0) (ge)f1.0 null<1>:d r204.7<0;1,0>:d 0x8:w {I@1}
(W&f1.0) send.ugm (1|M0) null r217 r10:1 0x0 0x0204C584 {A@1,$1} // store.ugm.d32x8t.a64
(W)     cmp (8|M0) (gt)f1.0 null<1>:d r204.6<0;1,0>:d 0x0:w {I@1}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:d r204.7<0;1,0>:d 0x8:w {I@1}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:d r207.0<1;1,0>:d r206.7<0;1,0>:d {I@1}
(W)     addc (8|M0) r209.0<1>:ud r208.0<1;1,0>:ud r205.0<0;1,0>:ud {AccWrEn,I@7}
(W)     mov (8|M0) r210.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r210.0<1>:ud r210.0<1;1,0>:ud r205.1<0;1,0>:ud {I@1}
(W)     sync.nop null {$0.src}
(W)     mov (4|M0) r212.0<2>:ud r209.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r212.1<2>:ud r210.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r213.0<2>:ud r209.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r213.1<2>:ud r210.4<1;1,0>:ud {I@1}
(W)     sync.nop null {$1.src}
(W&f1.0) send.ugm (8|M0) null r212 r10:1 0x0 0x04040584 {A@1,$1} // store.ugm.d32.a64
(W)     addc (1|M0) r205.0<1>:ud r205.0<0;1,0>:ud 0x20:ud {AccWrEn,I@7}
(W)     mov (1|M0) r206.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r205.1<1>:ud r205.1<0;1,0>:ud r206.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r204.7<1>:d r204.7<0;1,0>:d -8:w {I@7}  // rows left from this block on
(W)     sel (1|M0) (lt)f0.0 r206.7<1>:d r204.7<0;1,0>:d 0x8:w {I@1}
(W)     mov (2|M0) r218.0<1>:ud r205.0<1;1,0>:ud {I@3}
(W)     cmp (8|M0) (gt)f1.0 null<1>:d r204.6<0;1,0>:d 0x0:w {I@3}
(W&f1.0) cmp (8|M0) (ge)f1.0 null<1>:d r204.7<0;1,0>:d 0x8:w {I@1}
(W&f1.0) send.ugm (1|M0) null r218 r11:1 0x0 0x0204C584 {A@1,$2} // store.ugm.d32x8t.a64
(W)     cmp (8|M0) (gt)f1.0 null<1>:d r204.6<0;1,0>:d 0x0:w {I@1}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:d r204.7<0;1,0>:d 0x8:w {I@1}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:d r207.0<1;1,0>:d r206.7<0;1,0>:d {I@1}
(W)     addc (8|M0) r209.0<1>:ud r208.0<1;1,0>:ud r205.0<0;1,0>:ud {AccWrEn,I@7}
(W)     mov (8|M0) r210.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r210.0<1>:ud r210.0<1;1,0>:ud r205.1<0;1,0>:ud {I@1}
(W)     sync.nop null {$1.src}
(W)     mov (4|M0) r212.0<2>:ud r209.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r212.1<2>:ud r210.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r213.0<2>:ud r209.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r213.1<2>:ud r210.4<1;1,0>:ud {I@1}
(W)     sync.nop null {$2.src}
(W&f1.0) send.ugm (8|M0) null r212 r11:1 0x0 0x04040584 {A@1,$2} // store.ugm.d32.a64
(W)     addc (1|M0) r205.0<1>:ud r205.0<0;1,0>:ud 0x20:ud {AccWrEn,I@7}
(W)     mov (1|M0) r206.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r205.1<1>:ud r205.1<0;1,0>:ud r206.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r204.7<1>:d r204.7<0;1,0>:d -8:w {I@7}  // rows left from this block on
(W)     sel (1|M0) (lt)f0.0 r206.7<1>:d r204.7<0;1,0>:d 0x8:w {I@1}
(W)     mov (2|M0) r219.0<1>:ud r205.0<1;1,0>:ud {I@3}
(W)     cmp (8|M0) (gt)f1.0 null<1>:d r204.6<0;1,0>:d 0x0:w {I@3}
(W&f1.0) cmp (8|M0) (ge)f1.0 null<1>:d r204.7<0;1,0>:d 0x8:w {I@1}
(W&f1.0) send.ugm (1|M0) null r219 r12:1 0x0 0x0204C584 {A@1,$3} // store.ugm.d32x8t.a64
(W)     cmp (8|M0) (gt)f1.0 null<1>:d r204.6<0;1,0>:d 0x0:w {I@1}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:d r204.7<0;1,0>:d 0x8:w {I@1}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:d r207.0<1;1,0>:d r206.7<0;1,0>:d {I@1}
(W)     addc (8|M0) r209.0<1>:ud r208.0<1;1,0>:ud r205.0<0;1,0>:ud {AccWrEn,I@7}
(W)     mov (8|M0) r210.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r210.0<1>:ud r210.0<1;1,0>:ud r205.1<0;1,0>:ud {I@1}
(W)     sync.nop null {$2.src}
(W)     mov (4|M0) r212.0<2>:ud r209.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r212.1<2>:ud r210.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r213.0<2>:ud r209.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r213.1<2>:ud r210.4<1;1,0>:ud {I@1}
(W)     sync.nop null {$3.src}
(W&f1.0) send.ugm (8|M0) null r212 r12:1 0x0 0x04040584 {A@1,$3} // store.ugm.d32.a64
(W)     addc (1|M0) r205.0<1>:ud r205.0<0;1,0>:ud 0x20:ud {AccWrEn,I@7}
(W)     mov (1|M0) r206.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r205.1<1>:ud r205.1<0;1,0>:ud r206.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r204.7<1>:d r204.7<0;1,0>:d -8:w {I@7}  // rows left from this block on
(W)     sel (1|M0) (lt)f0.0 r206.7<1>:d r204.7<0;1,0>:d 0x8:w {I@1}
(W)     mov (2|M0) r220.0<1>:ud r205.0<1;1,0>:ud {I@3}
(W)     cmp (8|M0) (gt)f1.0 null<1>:d r204.6<0;1,0>:d 0x0:w {I@3}
(W&f1.0) cmp (8|M0) (ge)f1.0 null<1>:d r204.7<0;1,0>:d 0x8:w {I@1}
(W&f1.0) send.ugm (1|M0) null r220 r13:1 0x0 0x0204C584 {A@1,$4} // store.ugm.d32x8t.a64
(W)     cmp (8|M0) (gt)f1.0 null<1>:d r204.6<0;1,0>:d 0x0:w {I@1}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:d r204.7<0;1,0>:d 0x8:w {I@1}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:d r207.0<1;1,0>:d r206.7<0;1,0>:d {I@1}
(W)     addc (8|M0) r209.0<1>:ud r208.0<1;1,0>:ud r205.0<0;1,0>:ud {AccWrEn,I@7}
(W)     mov (8|M0) r210.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r210.0<1>:ud r210.0<1;1,0>:ud r205.1<0;1,0>:ud {I@1}
(W)     sync.nop null {$3.src}
(W)     mov (4|M0) r212.0<2>:ud r209.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r212.1<2>:ud r210.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r213.0<2>:ud r209.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r213.1<2>:ud r210.4<1;1,0>:ud {I@1}
(W)     sync.nop null {$4.src}
(W&f1.0) send.ugm (8|M0) null r212 r13:1 0x0 0x04040584 {A@1,$4} // store.ugm.d32.a64
(W)     addc (1|M0) r205.0<1>:ud r205.0<0;1,0>:ud 0x20:ud {AccWrEn,I@7}
(W)     mov (1|M0) r206.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r205.1<1>:ud r205.1<0;1,0>:ud r206.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r204.7<1>:d r204.7<0;1,0>:d -8:w {I@7}  // rows left from this block on
(W)     sel (1|M0) (lt)f0.0 r206.7<1>:d r204.7<0;1,0>:d 0x8:w {I@1}
(W)     mov (2|M0) r221.0<1>:ud r205.0<1;1,0>:ud {I@3}
(W)     cmp (8|M0) (gt)f1.0 null<1>:d r204.6<0;1,0>:d 0x0:w {I@3}
(W&f1.0) cmp (8|M0) (ge)f1.0 null<1>:d r204.7<0;1,0>:d 0x8:w {I@1}
(W&f1.0) send.ugm (1|M0) null r221 r14:1 0x0 0x0204C584 {A@1,$5} // store.ugm.d32x8t.a64
(W)     cmp (8|M0) (gt)f1.0 null<1>:d r204.6<0;1,0>:d 0x0:w {I@1}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:d r204.7<0;1,0>:d 0x8:w {I@1}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:d r207.0<1;1,0>:d r206.7<0;1,0>:d {I@1}
(W)     addc (8|M0) r209.0<1>:ud r208.0<1;1,0>:ud r205.0<0;1,0>:ud {AccWrEn,I@7}
(W)     mov (8|M0) r210.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r210.0<1>:ud r210.0<1;1,0>:ud r205.1<0;1,0>:ud {I@1}
(W)     sync.nop null {$4.src}
(W)     mov (4|M0) r212.0<2>:ud r209.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r212.1<2>:ud r210.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r213.0<2>:ud r209.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r213.1<2>:ud r210.4<1;1,0>:ud {I@1}
(W)     sync.nop null {$5.src}
(W&f1.0) send.ugm (8|M0) null r212 r14:1 0x0 0x04040584 {A@1,$5} // store.ugm.d32.a64
(W)     addc (1|M0) r205.0<1>:ud r205.0<0;1,0>:ud 0x20:ud {AccWrEn,I@7}
(W)     mov (1|M0) r206.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r205.1<1>:ud r205.1<0;1,0>:ud r206.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r204.7<1>:d r204.7<0;1,0>:d -8:w {I@7}  // rows left from this block on
(W)     sel (1|M0) (lt)f0.0 r206.7<1>:d r204.7<0;1,0>:d 0x8:w {I@1}
(W)     mov (2|M0) r222.0<1>:ud r205.0<1;1,0>:ud {I@3}
(W)     cmp (8|M0) (gt)f1.0 null<1>:d r204.6<0;1,0>:d 0x0:w {I@3}
(W&f1.0) cmp (8|M0) (ge)f1.0 null<1>:d r204.7<0;1,0>:d 0x8:w {I@1}
(W&f1.0) send.ugm (1|M0) null r222 r15:1 0x0 0x0204C584 {A@1,$6} // store.ugm.d32x8t.a64
(W)     cmp (8|M0) (gt)f1.0 null<1>:d r204.6<0;1,0>:d 0x0:w {I@1}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:d r204.7<0;1,0>:d 0x8:w {I@1}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:d r207.0<1;1,0>:d r206.7<0;1,0>:d {I@1}
(W)     addc (8|M0) r209.0<1>:ud r208.0<1;1,0>:ud r205.0<0;1,0>:ud {AccWrEn,I@7}
(W)     mov (8|M0) r210.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r210.0<1>:ud r210.0<1;1,0>:ud r205.1<0;1,0>:ud {I@1}
(W)     sync.nop null {$5.src}
(W)     mov (4|M0) r212.0<2>:ud r209.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r212.1<2>:ud r210.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r213.0<2>:ud r209.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r213.1<2>:ud r210.4<1;1,0>:ud {I@1}
(W)     sync.nop null {$6.src}
(W&f1.0) send.ugm (8|M0) null r212 r15:1 0x0 0x04040584 {A@1,$6} // store.ugm.d32.a64
(W)     addc (1|M0) r205.0<1>:ud r205.0<0;1,0>:ud 0x20:ud {AccWrEn,I@7}
(W)     mov (1|M0) r206.0<1>:ud acc0.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r205.1<1>:ud r205.1<0;1,0>:ud r206.0<0;1,0>:ud {I@1}
(W)     add (1|M0) r204.7<1>:d r204.7<0;1,0>:d -8:w {I@7}  // rows left from this block on
(W)     sel (1|M0) (lt)f0.0 r206.7<1>:d r204.7<0;1,0>:d 0x8:w {I@1}
(W)     mov (2|M0) r223.0<1>:ud r205.0<1;1,0>:ud {I@3}
(W)     cmp (8|M0) (gt)f1.0 null<1>:d r204.6<0;1,0>:d 0x0:w {I@3}
(W&f1.0) cmp (8|M0) (ge)f1.0 null<1>:d r204.7<0;1,0>:d 0x8:w {I@1}
(W&f1.0) send.ugm (1|M0) null r223 r16:1 0x0 0x0204C584 {A@1,$7} // store.ugm.d32x8t.a64
(W)     cmp (8|M0) (gt)f1.0 null<1>:d r204.6<0;1,0>:d 0x0:w {I@1}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:d r204.7<0;1,0>:d 0x8:w {I@1}
(W&f1.0) cmp (8|M0) (lt)f1.0 null<1>:d r207.0<1;1,0>:d r206.7<0;1,0>:d {I@1}
(W)     addc (8|M0) r209.0<1>:ud r208.0<1;1,0>:ud r205.0<0;1,0>:ud {AccWrEn,I@7}
(W)     mov (8|M0) r210.0<1>:ud acc0.0<1;1,0>:ud {I@1}
(W)     add (8|M0) r210.0<1>:ud r210.0<1;1,0>:ud r205.1<0;1,0>:ud {I@1}
(W)     sync.nop null {$6.src}
(W)     mov (4|M0) r212.0<2>:ud r209.0<1;1,0>:ud {I@3}
(W)     mov (4|M0) r212.1<2>:ud r210.0<1;1,0>:ud {I@1}
(W)     mov (4|M0) r213.0<2>:ud r209.4<1;1,0>:ud {I@5}
(W)     mov (4|M0) r213.1<2>:ud r210.4<1;1,0>:ud {I@1}
(W)     sync.nop null {$7.src}
(W&f1.0) send.ugm (8|M0) null r212 r16:1 0x0 0x04040584 {A@1,$7} // store.ugm.d32.a64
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
