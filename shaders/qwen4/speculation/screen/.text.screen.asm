L0:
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
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     3:w               {Compacted,A@1}
        shr (8|M0)               r6.0<1>:uw    r1.0<1;1,0>:uw    4:w              
        and (8|M0)               r8.0<1>:w     r1.0<1;1,0>:w     15:w              
        add (8|M0)               r7.0<1>:d     r3.0<0;1,0>:d     r6.0<1;1,0>:uw   {I@2}
        mov (8|M0)               r10.0<1>:d    r8.0<1;1,0>:uw                   {I@2}
        shl (8|M0)               r9.0<1>:d     r7.0<1;1,0>:d     4:w               {Compacted,I@2}
        or (8|M0)                r11.0<1>:d    r9.0<1;1,0>:d     r10.0<1;1,0>:d   {Compacted,I@1}
        sync.nop                             null                             {Compacted,$2.dst}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r11.0<1;1,0>:ud   r5.1<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L2152                  L2152                
L432:
(W)     shr (1|M0)               r3.1<1>:ud    r5.0<0;1,0>:ud    5:w              
(W)     mul (8|M0)               acc0.0<1>:d   r7.0<1;1,0>:d     r3.2<0;1,0>:uw   {Compacted,I@1}
        mach (8|M0)              r12.0<1>:d    r7.0<1;1,0>:d     r3.1<0;1,0>:d    {Compacted}
(W)     shl (1|M0)               r3.2<1>:d     r3.1<0;1,0>:d     2:w              
        shl (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    4:w               {Compacted,I@2}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r3.1<0;1,0>:d     0:w              
        or (8|M0)                r13.0<1>:d    r12.0<1;1,0>:d    r10.0<1;1,0>:d   {Compacted,I@2}
        shl (8|M0)               r14.0<1>:d    r13.0<1;1,0>:d    3:w               {Compacted,I@1}
        shr (8|M0)               r15.0<1>:ud   r13.0<1;1,0>:ud   29:w              
        shl (8|M0)               r18.0<1>:d    r13.0<1;1,0>:d    1:w               {Compacted}
        addc (8|M0)              r16.0<1>:ud   r14.0<1;1,0>:ud   r4.2<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        shr (8|M0)               acc2.0<1>:ud  r13.0<1;1,0>:ud   31:w              
        add3 (8|M0)              r17.0<1>:ud   acc0.0<1;0>:ud    r15.0<1;0>:ud     r4.3<0>:ud       {I@4}
        addc (8|M0)              r20.0<1>:ud   r18.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@4}
        add3 (8|M0)              r21.0<1>:ud   acc0.0<1;0>:ud    acc2.0<1;0>:ud    r4.5<0>:ud      
(W)     addc (1|M0)              r22.0<1>:ud   r4.0<0;1,0>:ud    r3.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r23.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r3.3<1>:ud    r23.0<0;1,0>:ud   r4.1<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L688                  L688                
L664:
        mov (8|M0)               r24.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L688                  L2048                
L688:
        join (8|M0)                          L2048                                
L704:
(W)     mov (1|M0)               r3.5<1>:d     0:w                              
        mov (8|M0)               r24.0<1>:f    0.0:f                               {Compacted}
        sync.nop null {A@1}
// SIMD8 processes half of a 16-row tile. The host pads both tables to whole tiles,
// so the last active subgroup can read its full half even with a masked output.
// r50:r51 hold the low and high halves of the A64 addresses for codes, packed
// activations, steps and activation scales. Lanes 4 and 6 start one block ahead.
// The SIMD8 addc handles a low-word wrap for each cursor independently.
(W)     mov (1|M0) r50.0<1>:ud r16.0<0;1,0>:ud
(W)     mov (1|M0) r51.0<1>:ud r17.0<0;1,0>:ud
(W)     mov (1|M0) r52.0<1>:ud 128:uw
(W)     mov (1|M0) r50.1<1>:ud r22.0<0;1,0>:ud
(W)     mov (1|M0) r51.1<1>:ud r3.3<0;1,0>:ud
(W)     mov (1|M0) r52.1<1>:ud 32:uw
(W)     mov (1|M0) r50.2<1>:ud r20.0<0;1,0>:ud
(W)     mov (1|M0) r51.2<1>:ud r21.0<0;1,0>:ud
(W)     mov (1|M0) r52.2<1>:ud 32:uw
(W)     mov (1|M0) r50.3<1>:ud r4.0<0;1,0>:ud
(W)     mov (1|M0) r51.3<1>:ud r4.1<0;1,0>:ud
(W)     mov (1|M0) r52.3<1>:ud 4:uw
        sync.nop null {I@1}
(W)     addc (4|M0) r50.4<1>:ud r50.0<1;1,0>:ud r52.0<1;1,0>:ud {AccWrEn}
(W)     add (4|M0) r51.4<1>:ud acc0.0<1;1,0>:ud r51.0<1;1,0>:ud
(W)     shl (4|M0) r52.0<1>:ud r52.0<1;1,0>:ud 1:w
(W)     mov (4|M0) r52.4<1>:ud r52.0<1;1,0>:ud {I@1}
        sync.nop null {I@1}
// Consume two 32-element blocks per iteration. A standalone benchmark can pass an odd block count.
L760:
(W)     add (1|M0) r3.5<1>:ud r3.5<0;1,0>:ud 2:uw
(W)     cmp (8|M0) (gt)f0.0 null<1>:ud r3.5<0;1,0>:ud r3.1<0;1,0>:ud {I@1}
(W)     mov (8|M0) r25.0<2>:ud r50.0<1;1,0>:ud
(W)     mov (8|M0) r25.1<2>:ud r51.0<1;1,0>:ud
(W)     mov (2|M0) r27.0<1>:ud r25.2<1;1,0>:ud {I@1}
(W)     mov (2|M0) r28.0<1>:ud r25.4<1;1,0>:ud {I@2}
(W)     mov (2|M0) r30.0<1>:ud r25.6<1;1,0>:ud {I@3}
(W)     mov (2|M0) r56.0<1>:ud r26.4<1;1,0>:ud {I@4}
// Each code load returns interleaved pairs. Stride two selects the first or second
// dword for each lane. r33:r34 and r67 each cover both consecutive blocks.
(W)     send.ugm (1|M0) r31 r25 null:0 0x0 0x0220D580 {A@1,$3} // load.ugm.d32x16t.a64
(W)     send.ugm (1|M0) r29 r28 null:0 0x0 0x0210B580 {$5} // load.ugm.d32x4t.a64
(W&f0.0) jmpi Lsingle
(W)     send.ugm (1|M0) r35 r26 null:0 0x0 0x0220D580 {$7} // load.ugm.d32x16t.a64
(W)     send.ugm (1|M0) r38 r56 null:0 0x0 0x0210B580 {$9} // load.ugm.d32x4t.a64
(W)     send.ugm (1|M0) r33 r27 null:0 0x0 0x0220D580 {$4} // load.ugm.d32x16t.a64
(W)     send.ugm (1|M0) r67 r30 null:0 0x0 0x02109580 {$6} // load.ugm.d32x2t.a64
(W)     addc (8|M0) r50.0<1>:ud r50.0<1;1,0>:ud r52.0<1;1,0>:ud {AccWrEn}
(W)     add (8|M0) r51.0<1>:ud acc0.0<1;1,0>:ud r51.0<1;1,0>:ud
(W)     cmp (8|M0) (lt)f1.0 null<1>:ud r3.5<0;1,0>:ud r3.1<0;1,0>:ud
(W)     jmpi Ldot
Lsingle:
(W)     send.ugm (1|M0) r33 r27 null:0 0x0 0x0210C580 {$4} // load.ugm.d32x8t.a64
(W)     send.ugm (1|M0) r67 r30 null:0 0x0 0x02108580 {$6} // load.ugm.d32x1t.a64
Ldot:
// DPAS.8x1 scores eight rows against one activation. r40:r41 hold the two
// halves of each row in separate GRFs. Within each 16-element half the
// pack puts code 4*a+i in byte i, bits 2*a. screen_pack has already
// arranged r33:r34 in the matching byte order for the mixed U2 x S8 dot.
// A two-bit complement is 3-q, so dot(q,x)-dot(~q,x) is dot(2*q-3,x).
// Scale while XMX runs, then keep the original ordered FP32 FMAs.
(W)     mov (8|M0) r40.0<1>:ud r31.0<2;1,0>:ud {$3.dst}
(W)     mov (8|M0) r41.0<1>:ud r31.1<2;1,0>:ud {$4.dst}
(W)     not (8|M0) r42.0<1>:ud r40.0<1;1,0>:ud {I@2}
(W)     not (8|M0) r43.0<1>:ud r41.0<1;1,0>:ud {I@2}
        sync.nop null {A@1}
(W)     dpas.8x1 (8|M0) r62:d null:d r40:u2 r33.0:b {$11}
(W)     dpas.8x1 (8|M0) r63:d null:d r42:u2 r33.0:b {$12}
        mov (8|M0) acc2.0<1>:f r29.0<1;1,0>:hf {$5.dst}
        mul (8|M0) acc2.0<1>:f acc2.0<1;1,0>:f 0.5:f {Compacted,F@1}
        sync.nop null {$6.dst}
        mul (8|M0) acc0.0<1>:f acc2.0<1;1,0>:f r67.0<0;1,0>:f {Compacted,F@1}
        sync.nop null {$11.dst}
        add (8|M0) r64.0<1>:d r62.0<1;1,0>:d -r63.0<1;1,0>:d {$12.dst}
        mov (8|M0) r65.0<1>:f r64.0<1;1,0>:d {Compacted,I@1}
        mad (8|M0) r24.0<1>:f r24.0<1;0>:f acc0.0<1;0>:f r65.0<1>:f {Compacted,F@1}
(W&f0.0) jmpi L2048
(W)     mov (8|M0) r40.0<1>:ud r35.0<2;1,0>:ud {$7.dst}
(W)     mov (8|M0) r41.0<1>:ud r35.1<2;1,0>:ud
(W)     not (8|M0) r42.0<1>:ud r40.0<1;1,0>:ud {I@2}
(W)     not (8|M0) r43.0<1>:ud r41.0<1;1,0>:ud {I@2}
        sync.nop null {A@1}
(W)     dpas.8x1 (8|M0) r62:d null:d r40:u2 r34.0:b {$11}
(W)     dpas.8x1 (8|M0) r63:d null:d r42:u2 r34.0:b {$12}
        mov (8|M0) acc2.0<1>:f r38.0<1;1,0>:hf {$9.dst}
        mul (8|M0) acc2.0<1>:f acc2.0<1;1,0>:f 0.5:f {Compacted,F@1}
        mul (8|M0) acc0.0<1>:f acc2.0<1;1,0>:f r67.1<0;1,0>:f {Compacted,F@1}
        sync.nop null {$11.dst}
        add (8|M0) r64.0<1>:d r62.0<1;1,0>:d -r63.0<1;1,0>:d {$12.dst}
        mov (8|M0) r65.0<1>:f r64.0<1;1,0>:d {Compacted,I@1}
        mad (8|M0) r24.0<1>:f r24.0<1;0>:f acc0.0<1;0>:f r65.0<1>:f {Compacted,F@1}
(W&f1.0) jmpi L760
L2048:
        join (8|M0)                          L2152                                
L2064:
        shl (8|M0)               r82.0<1>:d    r11.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r83.0<1>:ud   r11.0<1;1,0>:ud   30:w              
        addc (8|M0)              r84.0<1>:ud   r82.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,A@2}
        mov (8|M0)               r88.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r85.1<2>:ud   r88.0<1;0>:ud     r83.0<1;0>:ud     r4.7<0>:ud       {I@1}
        mov (8|M0)               r85.0<2>:d    r84.0<1;1,0>:d                  
        send.ugm (8|M0)          null     r85     r24:1   0x0            0x04000584           {A@1,$7} // wr:2+1, rd:0; store.ugm.d32.a64
// best = max(best, key << 32 | ~row) for the rows of all lanes, the order of dense_q6k_head. r46: ~row in the even words, the key in the odd.
        not (8|M0)               r46.0<2>:ud   r11.0<1;1,0>:ud
        or (8|M0)                r46.1<2>:ud   r24.0<1;1,0>:ud   0x80000000:ud
        cmp (8|M0)    (lt)f0.0   null<1>:d     r24.0<1;1,0>:d    0:w
        cmp (8|M0)    (le)f0.1   null<1>:f     r24.0<1;1,0>:f    0x7F7FFFFF:f
        mov (8|M0)               r48.0<2>:ud   r5.2<0;1,0>:ud
(f0.0)  mov (8|M0)               r46.1<2>:d    -r24.0<1;1,0>:d                         {I@3}
        mov (8|M0)               r48.1<2>:ud   r5.3<0;1,0>:ud
(~f0.1) mov (8|M0)               r46.1<2>:ud   0xFFFFFFFF:ud                           {F@1}
        send.ugm (8|M0)          null     r48     r46:2   0x0            0x04000791           {A@1,$13} // atomic_umax.ugm.d64.a64
L2152:
        join (8|M0)                          L2168                                
L2168:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L2192:
(W)     mov (16|M0)              null<1>:ud    0xDC765A20:ud                             
(W)     mov (16|M0)              null<1>:ud    0x1A0B6D62:ud                             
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
