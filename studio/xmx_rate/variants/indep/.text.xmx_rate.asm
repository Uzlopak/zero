// probe: 8 dpas.8x8 a loop, m loops; no dependencies (eight destinations)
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
(W)     mov (1|M0) r5.0<1>:ud r2.0<0;1,0>:ud
        sync.nop null {A@1}
Lloop:
        dpas.8x8 (8|M0) r40:f null:f r20:hf r10.0:hf {$0}
        dpas.8x8 (8|M0) r48:f null:f r20:hf r10.0:hf {$1}
        dpas.8x8 (8|M0) r56:f null:f r20:hf r10.0:hf {$2}
        dpas.8x8 (8|M0) r64:f null:f r20:hf r10.0:hf {$3}
        dpas.8x8 (8|M0) r72:f null:f r20:hf r10.0:hf {$4}
        dpas.8x8 (8|M0) r80:f null:f r20:hf r10.0:hf {$5}
        dpas.8x8 (8|M0) r88:f null:f r20:hf r10.0:hf {$6}
        dpas.8x8 (8|M0) r96:f null:f r20:hf r10.0:hf {$7}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud -1:d
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r5.0<0;1,0>:ud 0:ud {I@1}
(W&f0.0) jmpi Lloop
        sync.allwr
(W)     add (1|M0) r3.2<1>:ud r3.1<0;1,0>:ud r3.0<0;1,0>:ud
(W)     shl (1|M0) r3.2<1>:ud r3.2<0;1,0>:ud 6:ud {I@1}
(W)     addc (1|M0) r112.0<1>:ud r3.2<0;1,0>:ud r1.6<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r113.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r112.1<1>:ud r113.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r112 r10:2 0x0 0x020CC784 {A@1,$0}
        sync.allwr
        sync.allrd
(W)     send.gtwy (1|M0) null r255 null:0 0x0 0x02000010 {EOT,A@1}
