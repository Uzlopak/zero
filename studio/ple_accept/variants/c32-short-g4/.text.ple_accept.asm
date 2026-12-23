// ple_accept c32-short-g4: a short loop, one row after the other.
// history[r] = row r + n of the history followed by the inputs, n = step[1]; rows = (taps - 1) * dilation. In place: a thread reads every row of
// its 32 channels before it writes one. SIMD8: grid (channels / 128), group 32. channels: a multiple of 128.
L0:
(W)     and (1|M0) r127.2<1>:ud r0.0<0;1,0>:ud 0xFFFFFFC0:ud
(W)     mov (1|M0) r127.0<1>:ud 0x0:ud
(W)     send.dc0 (8|M0) r2 r127 null:0 0x0 0x021842FD {A@1,$0} // dilation
(W)     and (1|M0) r3.1<1>:ud r0.2<0;1,0>:ud 0xFF:ud
(W)     mul (1|M0) r3.0<1>:ud r0.1<0;1,0>:ud 4:uw {I@1}
(W)     add (1|M0) r3.0<1>:ud r3.0<0;1,0>:ud r3.1<0;1,0>:ud {I@1}
(W)     shl (1|M0) r3.0<1>:ud r3.0<0;1,0>:ud 7:w {I@1}
(W)     shl (1|M0) r3.2<1>:ud r1.6<0;1,0>:ud 2:w {I@1}
(W)     addc (1|M0) r10.0<1>:ud r1.4<0;1,0>:ud 0x4:ud {AccWrEn}
(W)     mov (1|M0) r12.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r10.1<1>:ud r1.5<0;1,0>:ud r12.0<0;1,0>:ud {I@1}
(W)     send.ugm (1|M0) r11 r10 null:0 0x0 0x02108580 {A@1,$1} // load.ugm.d32x1t.a64
(W)     add (1|M0) r3.3<1>:d r1.7<0;1,0>:d -1:w {I@4}
(W)     sync.nop null {$0.dst}
(W)     mul (1|M0) r3.3<1>:d r3.3<0;1,0>:d r2.0<0;1,0>:uw {I@1}
(W)     sync.nop null {$1.dst}
(W)     add (1|M0) r3.4<1>:d r11.0<0;1,0>:d -r3.3<0;1,0>:d {I@1}
(W)     cmp (1|M0) (le)f0.0 null<1>:d r3.3<0;1,0>:d 0:w {I@1}
(W)     sync.nop null {A@1}
(W&f0.0) jmpi LEnd
(W)     cmp (1|M0) (eq)f0.0 null<1>:d r11.0<0;1,0>:d 0:w {I@1}
(W)     sync.nop null {A@1}
(W&f0.0) jmpi LEnd
(W)     cmp (1|M0) (ge)f0.0 null<1>:ud r3.0<0;1,0>:ud r3.2<0;1,0>:ud {I@1}
(W)     sync.nop null {A@1}
(W&f0.0) jmpi LEnd
(W)     addc (1|M0) r6.0<1>:ud r1.0<0;1,0>:ud r3.0<0;1,0>:ud {AccWrEn,I@4}
(W)     mov (1|M0) r12.0<1>:ud acc0.0<0;1,0>:ud {I@7}
(W)     add (1|M0) r6.1<1>:ud r1.1<0;1,0>:ud 0x0:ud {I@2}
(W)     add (1|M0) r6.1<1>:ud r6.1<0;1,0>:ud r12.0<0;1,0>:ud {I@1}
(W)     addc (1|M0) r5.0<1>:ud r1.2<0;1,0>:ud r3.0<0;1,0>:ud {AccWrEn,I@7}
(W)     mov (1|M0) r12.0<1>:ud acc0.0<0;1,0>:ud {I@4}
(W)     add (1|M0) r5.1<1>:ud r1.3<0;1,0>:ud 0x0:ud {I@2}
(W)     add (1|M0) r5.1<1>:ud r5.1<0;1,0>:ud r12.0<0;1,0>:ud {I@1}
(W)     cmp (1|M0) (ge)f0.1 null<1>:d r3.4<0;1,0>:d 0:w {I@7}
(W&f0.1) sel (1|M0) r7.0<1>:ud r3.4<0;1,0>:ud r11.0<0;1,0>:ud {I@1}
(W&f0.1) sel (1|M0) r4.0<1>:ud r6.0<0;1,0>:ud r5.0<0;1,0>:ud {I@2}
(W&f0.1) sel (1|M0) r4.1<1>:ud r6.1<0;1,0>:ud r5.1<0;1,0>:ud {I@1}
(W)     mul (1|M0) acc0.0<1>:ud r7.0<0;1,0>:ud r3.4<0;1,0>:uw {I@3}
(W)     mach (1|M0) r8.0<1>:ud r7.0<0;1,0>:ud r3.2<0;1,0>:ud {AccWrEn,I@4}
(W)     mov (1|M0) r9.0<1>:ud acc0.0<0;1,0>:ud
(W)     addc (1|M0) r4.0<1>:ud r4.0<0;1,0>:ud r9.0<0;1,0>:ud {AccWrEn,I@1}
(W)     mov (1|M0) r12.0<1>:ud acc0.0<0;1,0>:ud {I@7}
(W)     add (1|M0) r4.1<1>:ud r4.1<0;1,0>:ud r8.0<0;1,0>:ud {I@2}
(W)     add (1|M0) r4.1<1>:ud r4.1<0;1,0>:ud r12.0<0;1,0>:ud {I@1}
(W)     sync.nop null {A@1}
LRow:
(W)     send.ugm (1|M0) r16 r4 null:0 0x0 0x0240E580 {$2} // load.ugm.d32x32t.a64
(W)     sync.nop null {$2.dst}
(W)     send.ugm (1|M0) null r5 r16:4 0x0 0x0200E584 {$3} // store.ugm.d32x32t.a64
(W)     addc (1|M0) r4.0<1>:ud r4.0<0;1,0>:ud r3.2<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0) r12.0<1>:ud acc0.0<0;1,0>:ud
(W)     add (1|M0) r4.1<1>:ud r4.1<0;1,0>:ud r12.0<0;1,0>:ud {I@1}
(W)     sync.nop null {$3.src}
(W)     addc (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud r3.2<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0) r12.0<1>:ud acc0.0<0;1,0>:ud {I@3}
(W)     add (1|M0) r5.1<1>:ud r5.1<0;1,0>:ud r12.0<0;1,0>:ud {I@1}
(W)     add (1|M0) (eq)f0.1 r3.4<1>:d r3.4<0;1,0>:d 1:w
(W&f0.1) mov (1|M0) r4.0<1>:ud r6.0<0;1,0>:ud {I@1}
(W&f0.1) mov (1|M0) r4.1<1>:ud r6.1<0;1,0>:ud {I@1}
(W)     add (1|M0) (gt)f0.0 r3.3<1>:d r3.3<0;1,0>:d -1:w {I@3}
(W)     sync.nop null {A@1}
(W&f0.0) jmpi LRow
LEnd:
(W)     sync.nop null {A@1}
(W)     sync.allrd null
(W)     sync.allwr null
(W)     mov (8|M0) r127.0<1>:ud r0.0<1;1,0>:ud
(W)     send.gtwy (1|M0) null r127 null:0 0x0 0x02000010 {EOT,A@1} // end of thread
LTail:
(W)     mov (16|M0)              null<1>:ud    0xFE58AB41:ud                             
(W)     mov (16|M0)              null<1>:ud    0x7675865A:ud                             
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
