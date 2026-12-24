// One SIMD8 subgroup per expert. The uniform loads use byte offsets.
// r2 holds the list stride, log2(experts used) and three surface handles.
L0:
(W)     mov (8|M0) r126.0<1>:ud 0x0:ud
(W)     and (1|M0) r126.2<1>:ud r0.0<0;1,0>:ud 0xFFFFFFC0:ud
(W)     add (1|M0) r126.2<1>:ud r126.2<0;1,0>:ud 0x0:ud {I@1}
(W)     send.dc0 (8|M0) r2 r126 null:0 0x0 0x021842FD {A@1,$0}
(W)     mov (8|M0) r1.0<1>:ud r0.0<1;1,0>:ud
(W)     shl (1|M0) r3.0<1>:ud r1.1<0;1,0>:ud 2:w {A@1}
        sync.nop null {$0.dst}
(W)     mov (1|M0) a0.0<1>:ud r2.2<0;1,0>:ud
(W)     mov (1|M0) a0.1<1>:ud r2.3<0;1,0>:ud
(W)     mov (1|M0) a0.2<1>:ud r2.4<0;1,0>:ud
(W)     send.ugm (1|M0) r4 r3 null:0 a0.0 0x22108500 {ExBSO,A@1,$0}
(W)     mul (1|M0) r5.0<1>:ud r1.1<0;1,0>:ud r2.0<0;1,0>:uw
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r4.0<0;1,0>:ud 0:ud {$0.dst}
// Neighbouring groups run as a pair, so an empty list skips its load and sum instead of jumping.
// The last route is token * used + slot. Discard the slot and leave
// eleven low bits for the exact count, including a full 1024-row list.
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r4.0<0;1,0>:ud {A@1}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud -1:w {I@1}
(W)     shl (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud 2:w {I@1}
(W&~f0.0) send.ugm (1|M0) r6 r5 null:0 a0.1 0x22108500 {ExBSO,A@1,$1}
(W)     shr (1|M0) r7.0<1>:ud r6.0<0;1,0>:ud r2.1<0;1,0>:ud {$1.dst}
(W)     shl (1|M0) r7.0<1>:ud r7.0<0;1,0>:ud 11:w {I@1}
(W&~f0.0)     add (1|M0) r4.0<1>:ud r7.0<0;1,0>:ud r4.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) null r3 r4:1 a0.2 0x22008504 {ExBSO,A@1,$2}
(W)     mov (8|M0) r127.0<1>:ud r1.0<1;1,0>:ud
(W)     send.gtwy (1|M0) null r127 null:0 0x0 0x02000010 {EOT,A@1}
