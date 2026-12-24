// Moves the first step.tokens inputs of a deferred conv run into the history [channel][3]. Only the last three can end
// up there: rows tokens - 3 .. tokens - 1 of x, and for one or two tokens the old history's last two or last one.
// One lane a channel, 8 threads a group; lanes from `channels` on stay off (f1.0). The branches depend on the token count alone.
// Arguments: global offset r4.0, x r4.4-5, history r4.6-7, step r5.0-1, channels r5.2. Offsets into x fit 32 bits.
// r12 channel, r60/62/64 the old history, r66/68/70 the new one.
L0:
(W)     mov (8|M0) r4.0<1>:ud r1.0<1;1,0>:ud
(W)     mov (8|M0) r127.0<1>:ud 0x0:ud
(W)     and (1|M0) r127.2<1>:ud r0.0<0;1,0>:ud 0xFFFFFFC0:ud {I@1}
(W)     send.dc0 (8|M0) r5 r127 null:0 0x0 0x021842FD {A@1,$2}
(W)     mov (8|M0) r2.0<1>:ud r0.0<1;1,0>:ud
(W)     and (1|M0) r3.0<1>:ud r0.2<0;1,0>:ud 0xFF:ud
(W)     shl (1|M0) r3.1<1>:ud r0.1<0;1,0>:ud 7:w
(W)     mov (8|M0) r6.0<1>:uw 0x76543210:uv
(W)     shl (1|M0) r3.0<1>:ud r3.0<0;1,0>:ud 4:w {I@3}
(W)     add (8|M0) r6.8<1>:uw r6.0<1;1,0>:uw 8:w {I@2}
(W)     add3 (1|M0) r3.2<1>:d r3.0<0;0>:d r3.1<0;0>:d r4.0<0>:d {I@2}
        add (16|M0) r12.0<1>:ud r3.2<0;1,0>:ud r6.0<1;1,0>:uw {I@1}
        mul (16|M0) r14.0<1>:d r12.0<1;1,0>:d 12:w {I@1}
        add (16|M0) r20.0<1>:ud r4.6<0;1,0>:ud r14.0<1;1,0>:ud {I@1}
        cmp (16|M0) (lt)f0.0 null<1>:ud r20.0<1;1,0>:ud r14.0<1;1,0>:ud {I@1}
        mov (16|M0) r22.0<1>:ud r4.7<0;1,0>:ud
(f0.0)  add (16|M0) r22.0<1>:ud r22.0<1;1,0>:ud 1:w {I@1}
        mov (8|M0) r40.0<2>:ud r20.0<1;1,0>:ud
        mov (8|M8) r42.0<2>:ud r21.0<1;1,0>:ud
        mov (8|M0) r40.1<2>:ud r22.0<1;1,0>:ud {I@3}
        mov (8|M8) r42.1<2>:ud r23.0<1;1,0>:ud {I@4}
        cmp (16|M0) (lt)f1.0 null<1>:ud r12.0<1;1,0>:ud r5.2<0;1,0>:ud {$2.dst}
// step.tokens -> r9.0
(W)     add (1|M0) r8.0<1>:ud r5.0<0;1,0>:ud 4:w
(W)     mov (1|M0) r8.1<1>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r8.0<0;1,0>:ud 4:w {I@2}
(W&f0.0) add (1|M0) r8.1<1>:ud r8.1<0;1,0>:ud 1:w {I@1}
(W)     send.ugm (1|M0) r9 r8 null:0 0x0 0x02108580 {A@1,$3}
(W)     shl (1|M0) r10.0<1>:ud r5.2<0;1,0>:ud 2:w
        shl (16|M0) r16.0<1>:ud r12.0<1;1,0>:ud 2:w
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r9.0<0;1,0>:ud 0:w {$3.dst}
(W&f0.0) jmpi Ldone
// Three or more tokens replace the whole history, so it is loaded only for one or two.
(W)     cmp (1|M0)    (ge)f0.0   null<1>:ud    r9.0<0;1,0>:ud    3:w
(W&f0.0) jmpi                                Lnew
(f1.0)  send.ugm (16|M0) r60 r40 null:0 0x0 0x08602580 {A@1,$4}
Lnew:
// Row tokens - 1 is the newest input.
(W)     add (1|M0) r11.0<1>:d r9.0<0;1,0>:d -1:w
(W)     mul (1|M0) r11.0<1>:d r10.0<0;1,0>:d r11.0<0;1,0>:uw {I@1}
        add (16|M0) r16.0<1>:ud r16.0<1;1,0>:ud r11.0<0;1,0>:ud {I@1}
        add (16|M0) r20.0<1>:ud r4.4<0;1,0>:ud r16.0<1;1,0>:ud {I@1}
        cmp (16|M0) (lt)f0.0 null<1>:ud r20.0<1;1,0>:ud r16.0<1;1,0>:ud {I@1}
        mov (16|M0) r22.0<1>:ud r4.5<0;1,0>:ud
(f0.0)  add (16|M0) r22.0<1>:ud r22.0<1;1,0>:ud 1:w {I@1}
        mov (8|M0) r44.0<2>:ud r20.0<1;1,0>:ud
        mov (8|M8) r46.0<2>:ud r21.0<1;1,0>:ud
        mov (8|M0) r44.1<2>:ud r22.0<1;1,0>:ud {I@3}
        mov (8|M8) r46.1<2>:ud r23.0<1;1,0>:ud {I@4}
(f1.0)  send.ugm (16|M0) r70 r44 null:0 0x0 0x08200580 {A@1,$5}
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r9.0<0;1,0>:ud 1:w
(W&f0.0) jmpi Lone
        add (16|M0) r16.0<1>:d r16.0<1;1,0>:d -r10.0<0;1,0>:d
        add (16|M0) r20.0<1>:ud r4.4<0;1,0>:ud r16.0<1;1,0>:ud {I@1}
        cmp (16|M0) (lt)f0.0 null<1>:ud r20.0<1;1,0>:ud r16.0<1;1,0>:ud {I@1}
        mov (16|M0) r22.0<1>:ud r4.5<0;1,0>:ud
(f0.0)  add (16|M0) r22.0<1>:ud r22.0<1;1,0>:ud 1:w {I@1}
        mov (8|M0) r48.0<2>:ud r20.0<1;1,0>:ud
        mov (8|M8) r50.0<2>:ud r21.0<1;1,0>:ud
        mov (8|M0) r48.1<2>:ud r22.0<1;1,0>:ud {I@3}
        mov (8|M8) r50.1<2>:ud r23.0<1;1,0>:ud {I@4}
(f1.0)  send.ugm (16|M0) r68 r48 null:0 0x0 0x08200580 {A@1,$6}
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r9.0<0;1,0>:ud 2:w
(W&f0.0) jmpi Ltwo
        add (16|M0) r16.0<1>:d r16.0<1;1,0>:d -r10.0<0;1,0>:d
        add (16|M0) r20.0<1>:ud r4.4<0;1,0>:ud r16.0<1;1,0>:ud {I@1}
        cmp (16|M0) (lt)f0.0 null<1>:ud r20.0<1;1,0>:ud r16.0<1;1,0>:ud {I@1}
        mov (16|M0) r22.0<1>:ud r4.5<0;1,0>:ud
(f0.0)  add (16|M0) r22.0<1>:ud r22.0<1;1,0>:ud 1:w {I@1}
        mov (8|M0) r52.0<2>:ud r20.0<1;1,0>:ud
        mov (8|M8) r54.0<2>:ud r21.0<1;1,0>:ud
        mov (8|M0) r52.1<2>:ud r22.0<1;1,0>:ud {I@3}
        mov (8|M8) r54.1<2>:ud r23.0<1;1,0>:ud {I@4}
(f1.0)  send.ugm (16|M0) r66 r52 null:0 0x0 0x08200580 {A@1,$7}
(W)     jmpi Lstore
Lone:
        sync.allwr                          ($4)
        mov (16|M0) r66.0<1>:ud r62.0<1;1,0>:ud
        mov (16|M0) r68.0<1>:ud r64.0<1;1,0>:ud
(W)     jmpi Lstore
Ltwo:
        sync.allwr                          ($4)
        mov (16|M0) r66.0<1>:ud r64.0<1;1,0>:ud
Lstore:
        sync.allwr ($5,$6,$7)
(f1.0)  send.ugm (16|M0) null r40 r66:6 0x0 0x08002584 {A@1,$8}
Ldone:
(W)     mov (8|M0) r127.0<1>:ud r2.0<1;1,0>:ud
(W)     send.gtwy (1|M0) null r127 null:0 0x0 0x02000010 {EOT,A@1}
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
