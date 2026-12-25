// probe: 8 dpas.8x8 in four chains and 32 float mads a loop (the shipped kernel's mix)
L0:
(W)     mov (8|M0) r126.0<1>:ud 0x0:ud
(W)     and (1|M0) r126.2<1>:ud r0.0<0;1,0>:ud 0xFFFFFFC0:ud
(W)     add (1|M0) r126.2<1>:ud r126.2<0;1,0>:ud 0x0:ud {I@1}
(W)     send.dc0 (8|M0) r2 r126 null:0 0x0 0x021842FD {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0) r255.0<1>:ud r0.0<1;1,0>:ud
(W)     or (1|M0) cr0.0<1>:ud cr0.0<0;1,0>:ud 0x4C0:uw {A@1}
(W)     mov (1|M0) r3.0<1>:ud r0.8<0;1,0>:ub
(W)     shl (1|M0) r3.1<1>:ud r0.1<0;1,0>:ud 4:ud
        sync.nop null {$0.dst}
        mov (8|M0) r10.0<1>:ud 0x3c003c00:ud
        mov (8|M0) r11.0<1>:ud 0x3c003c00:ud
        mov (8|M0) r12.0<1>:ud 0x3c003c00:ud
        mov (8|M0) r13.0<1>:ud 0x3c003c00:ud
        mov (8|M0) r14.0<1>:ud 0x3c003c00:ud
        mov (8|M0) r15.0<1>:ud 0x3c003c00:ud
        mov (8|M0) r16.0<1>:ud 0x3c003c00:ud
        mov (8|M0) r17.0<1>:ud 0x3c003c00:ud
        mov (8|M0) r20.0<1>:ud 0x3c003c00:ud
        mov (8|M0) r21.0<1>:ud 0x3c003c00:ud
        mov (8|M0) r22.0<1>:ud 0x3c003c00:ud
        mov (8|M0) r23.0<1>:ud 0x3c003c00:ud
        mov (8|M0) r24.0<1>:ud 0x3c003c00:ud
        mov (8|M0) r25.0<1>:ud 0x3c003c00:ud
        mov (8|M0) r26.0<1>:ud 0x3c003c00:ud
        mov (8|M0) r27.0<1>:ud 0x3c003c00:ud
        mov (8|M0) r100.0<1>:f 0.5:f
        mov (8|M0) r101.0<1>:f 0.5:f
(W)     mov (1|M0) r5.0<1>:ud r2.0<0;1,0>:ud
        sync.nop null {A@1}
Lloop:
        dpas.8x8 (8|M0) r40:f r40:f r20:hf r10.0:hf {$0}
        dpas.8x8 (8|M0) r48:f r48:f r20:hf r10.0:hf {$1}
        dpas.8x8 (8|M0) r56:f r56:f r20:hf r10.0:hf {$2}
        dpas.8x8 (8|M0) r64:f r64:f r20:hf r10.0:hf {$3}
        dpas.8x8 (8|M0) r40:f r40:f r20:hf r10.0:hf {$0}
        dpas.8x8 (8|M0) r48:f r48:f r20:hf r10.0:hf {$1}
        dpas.8x8 (8|M0) r56:f r56:f r20:hf r10.0:hf {$2}
        dpas.8x8 (8|M0) r64:f r64:f r20:hf r10.0:hf {$3}
        mad (8|M0) r120.0<1>:f r120.0<1;0>:f r100.0<1;0>:f r101.0<1>:f {A@1}
        mad (8|M0) r121.0<1>:f r121.0<1;0>:f r100.0<1;0>:f r101.0<1>:f
        mad (8|M0) r122.0<1>:f r122.0<1;0>:f r100.0<1;0>:f r101.0<1>:f
        mad (8|M0) r123.0<1>:f r123.0<1;0>:f r100.0<1;0>:f r101.0<1>:f
        mad (8|M0) r124.0<1>:f r124.0<1;0>:f r100.0<1;0>:f r101.0<1>:f
        mad (8|M0) r125.0<1>:f r125.0<1;0>:f r100.0<1;0>:f r101.0<1>:f
        mad (8|M0) r126.0<1>:f r126.0<1;0>:f r100.0<1;0>:f r101.0<1>:f
        mad (8|M0) r127.0<1>:f r127.0<1;0>:f r100.0<1;0>:f r101.0<1>:f
        mad (8|M0) r128.0<1>:f r128.0<1;0>:f r100.0<1;0>:f r101.0<1>:f
        mad (8|M0) r129.0<1>:f r129.0<1;0>:f r100.0<1;0>:f r101.0<1>:f
        mad (8|M0) r130.0<1>:f r130.0<1;0>:f r100.0<1;0>:f r101.0<1>:f
        mad (8|M0) r131.0<1>:f r131.0<1;0>:f r100.0<1;0>:f r101.0<1>:f
        mad (8|M0) r132.0<1>:f r132.0<1;0>:f r100.0<1;0>:f r101.0<1>:f
        mad (8|M0) r133.0<1>:f r133.0<1;0>:f r100.0<1;0>:f r101.0<1>:f
        mad (8|M0) r134.0<1>:f r134.0<1;0>:f r100.0<1;0>:f r101.0<1>:f
        mad (8|M0) r135.0<1>:f r135.0<1;0>:f r100.0<1;0>:f r101.0<1>:f
        mad (8|M0) r136.0<1>:f r136.0<1;0>:f r100.0<1;0>:f r101.0<1>:f
        mad (8|M0) r137.0<1>:f r137.0<1;0>:f r100.0<1;0>:f r101.0<1>:f
        mad (8|M0) r138.0<1>:f r138.0<1;0>:f r100.0<1;0>:f r101.0<1>:f
        mad (8|M0) r139.0<1>:f r139.0<1;0>:f r100.0<1;0>:f r101.0<1>:f
        mad (8|M0) r140.0<1>:f r140.0<1;0>:f r100.0<1;0>:f r101.0<1>:f
        mad (8|M0) r141.0<1>:f r141.0<1;0>:f r100.0<1;0>:f r101.0<1>:f
        mad (8|M0) r142.0<1>:f r142.0<1;0>:f r100.0<1;0>:f r101.0<1>:f
        mad (8|M0) r143.0<1>:f r143.0<1;0>:f r100.0<1;0>:f r101.0<1>:f
        mad (8|M0) r144.0<1>:f r144.0<1;0>:f r100.0<1;0>:f r101.0<1>:f
        mad (8|M0) r145.0<1>:f r145.0<1;0>:f r100.0<1;0>:f r101.0<1>:f
        mad (8|M0) r146.0<1>:f r146.0<1;0>:f r100.0<1;0>:f r101.0<1>:f
        mad (8|M0) r147.0<1>:f r147.0<1;0>:f r100.0<1;0>:f r101.0<1>:f
        mad (8|M0) r148.0<1>:f r148.0<1;0>:f r100.0<1;0>:f r101.0<1>:f
        mad (8|M0) r149.0<1>:f r149.0<1;0>:f r100.0<1;0>:f r101.0<1>:f
        mad (8|M0) r150.0<1>:f r150.0<1;0>:f r100.0<1;0>:f r101.0<1>:f
        mad (8|M0) r151.0<1>:f r151.0<1;0>:f r100.0<1;0>:f r101.0<1>:f
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud -1:d
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r5.0<0;1,0>:ud 0:ud {I@1}
(W&f0.0) jmpi Lloop
        sync.allwr
(W)     add (1|M0) r3.2<1>:ud r3.1<0;1,0>:ud r3.0<0;1,0>:ud
(W)     shl (1|M0) r3.2<1>:ud r3.2<0;1,0>:ud 6:ud {I@1}
(W)     addc (1|M0) r80.0<1>:ud r3.2<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r80.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r80 r10:2 0x0 0x020CC784 {A@1,$0}
        sync.allwr
        sync.allrd
(W)     send.gtwy (1|M0) null r255 null:0 0x0 0x02000010 {EOT,A@1}
