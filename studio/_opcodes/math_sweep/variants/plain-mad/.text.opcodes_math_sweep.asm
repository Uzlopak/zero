// opcodes_math_sweep: every math form on eight inputs a group, for ../tool/sweep_main.cpp. The division and root at
// the end are the Xe2 compiler's (../xe2_divide), invm with the divisor first as this GPU wants it. Written by hand.
//   a: x, b: y, eight floats each a group
//   c: twelve registers a group: r40 exp, r41 log, r42 sqt, r43 rsqt, r44 inv, r45 sin, r46 cos, r47 rsqtm,
//      r48 invm(x,y), r49 its flag, r50 x/y, r51 sqrt(x)
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:ud              {I@2}
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mad (1|M0)               r127.2<1>:ud  r127.2<0;0>:ud    r127.0<0;0>:uw    0x60:uw              {I@1}
(W)     mov (8|M0)               r4.0<1>:ud    r1.0<1;1,0>:ud
(W)     send.dc0 (8|M0)          r1       r127    null:0  0x0            0x022843FD           {A@1,$0}
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:uw              {$0.src}
(W)     send.dc0 (8|M0)          r3       r127    null:0  0x0            0x021842FD           {A@1,$1}
        nop
        nop
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                              {$1.src}
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x022843FD           {A@1,$2}

(W)     sync.allwr null
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (8|M0)               r127.0<1>:ud  r0.0<1;1,0>:ud                        {A@1}
(W)     mov (2|M0)               r1.0<1>:ud    r4.6<1;1,0>:ud
(W)     mov (2|M0)               r3.0<1>:ud    r5.2<1;1,0>:ud
// This group's place: 32 bytes of x and of y, 384 bytes of results.
(W)     shl (1|M0)               r9.0<1>:ud    r0.1<0;1,0>:ud    5:uw                  {A@1}
(W)     mul (1|M0)               r9.1<1>:ud    r0.1<0;1,0>:ud    0x180:uw              {A@1}
(W)     addc (1|M0)              r8.0<1>:ud    r1.0<0;1,0>:ud    r9.0<0;1,0>:ud       {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r8.1<1>:ud    r1.1<0;1,0>:ud    r7.0<0;1,0>:ud       {I@1}
(W)     addc (1|M0)              r10.0<1>:ud   r5.0<0;1,0>:ud    r9.0<0;1,0>:ud       {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r10.1<1>:ud   r5.1<0;1,0>:ud    r7.0<0;1,0>:ud       {I@1}
(W)     addc (1|M0)              r11.0<1>:ud   r3.0<0;1,0>:ud    r9.1<0;1,0>:ud       {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r11.1<1>:ud   r3.1<0;1,0>:ud    r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          r16      r8      null:0  0x0            0x0210C580           {A@1,$0}
(W)     send.ugm (1|M0)          r17      r10     null:0  0x0            0x0210C580           {A@1,$1}
(W)     sync.allwr null
(W)     mov (8|M0)               r64.0<1>:f    0.0:f                                 {A@1}
(W)     mov (8|M0)               r65.0<1>:f    1.0:f                                 {A@1}
(W)     mov (8|M0)               r66.0<1>:f    0.5:f                                 {A@1}
(W)     sync.nop null                                                                {A@1}

(W)     math.exp (8|M0)          r40.0<1>:f    r16.0<8;8,1>:f                        {$2}
(W)     math.log (8|M0)          r41.0<1>:f    r16.0<8;8,1>:f                        {$3}
(W)     math.sqt (8|M0)          r42.0<1>:f    r16.0<8;8,1>:f                        {$4}
(W)     math.rsqt (8|M0)         r43.0<1>:f    r16.0<8;8,1>:f                        {$5}
(W)     math.inv (8|M0)          r44.0<1>:f    r16.0<8;8,1>:f                        {$6}
(W)     math.sin (8|M0)          r45.0<1>:f    r16.0<8;8,1>:f                        {$7}
(W)     math.cos (8|M0)          r46.0<1>:f    r16.0<8;8,1>:f                        {$8}
(W)     sync.allwr null

(W)     sync.nop null                                                                {A@1}
(W)     math.rsqtm (8|M0) (eo)f0.0 r70.mme0<1>:f r16.nomme<8;8,1>:f                  {$9}
(W)     sync.allwr null
(W)     mov (8|M0)               r47.0<1>:ud   r70.0<1;1,0>:ud                       {A@1}
// The flag starts set, as in the compiler's code: a lane reads clear only if invm wrote it.
(W)     mov (1|M0)               f0.0<1>:uw    0xFFFF:uw                             {A@1}
(W)     sync.nop null                                                                {A@1}
(W)     math.invm (8|M0) (eo)f0.0 r70.mme0<1>:f r16.nomme<8;8,1>:f r17.nomme<8;8,1>:f    {$10}
(W)     sync.allwr null
(W)     mov (8|M0)               r48.0<1>:ud   r70.0<1;1,0>:ud                       {A@1}
(W)     mov (8|M0)               r49.0<1>:ud   0x0:ud                                {A@1}
(W&f0.0) mov (8|M0)              r49.0<1>:ud   0x1:ud                                {A@1}

// x / y: the divisor goes first into invm.
(W)     sync.nop null                                                                {A@1}
(W)     math.invm (8|M0) (eo)f0.0 r70.mme0<1>:f r17.nomme<8;8,1>:f r16.nomme<8;8,1>:f    {$11}
(W)     sync.allwr null
// Variant, the control: the same steps with the ordinary mad, without the extra bits of the mme accumulators.
(W)     mad (8|M0)               r71.0<1>:f    r64.0<1;0>:f     r16.0<1;0>:f       r70.0<1>:f      {A@1}
(W)     mad (8|M0)               r72.0<1>:f    r65.0<1;0>:f     -r17.0<1;0>:f      r70.0<1>:f      {A@1}
(W)     mad (8|M0)               r73.0<1>:f    r70.0<1;0>:f     r72.0<1;0>:f       r70.0<1>:f      {A@1}
(W)     mad (8|M0)               r74.0<1>:f    r16.0<1;0>:f     -r17.0<1;0>:f      r71.0<1>:f      {A@1}
(W)     mad (8|M0)               r75.0<1>:f    r71.0<1;0>:f     r74.0<1;0>:f       r73.0<1>:f      {A@1}
(W)     mad (8|M0)               r76.0<1>:f    r16.0<1;0>:f     -r17.0<1;0>:f      r75.0<1>:f      {A@1}
(W)     mad (8|M0)               r50.0<1>:f    r75.0<1;0>:f     r76.0<1;0>:f       r73.0<1>:f      {A@1}
(W&f0.0) mov (8|M0)              r50.0<1>:ud   r70.0<1;1,0>:ud                       {A@1}

// sqrt(x).
(W)     sync.nop null                                                                {A@1}
(W)     math.rsqtm (8|M0) (eo)f0.0 r70.mme0<1>:f r16.nomme<8;8,1>:f                  {$12}
(W)     sync.allwr null
(W)     mad (8|M0)               r71.0<1>:f    r64.0<1;0>:f     r66.0<1;0>:f       r70.0<1>:f      {A@1}
(W)     mad (8|M0)               r72.0<1>:f    r64.0<1;0>:f     r16.0<1;0>:f       r70.0<1>:f      {A@1}
(W)     mad (8|M0)               r73.0<1>:f    r66.0<1;0>:f     -r72.0<1;0>:f      r71.0<1>:f      {A@1}
(W)     mad (8|M0)               r74.0<1>:f    r71.0<1;0>:f     r73.0<1;0>:f       r71.0<1>:f      {A@1}
(W)     mad (8|M0)               r75.0<1>:f    r72.0<1;0>:f     r73.0<1;0>:f       r72.0<1>:f      {A@1}
(W)     mad (8|M0)               r76.0<1>:f    r16.0<1;0>:f     -r75.0<1;0>:f      r75.0<1>:f      {A@1}
(W)     mad (8|M0)               r51.0<1>:f    r75.0<1;0>:f     r74.0<1;0>:f       r76.0<1>:f      {A@1}
(W&f0.0) mov (8|M0)              r51.0<1>:ud   r70.0<1;1,0>:ud                       {A@1}

(W)     send.ugm (1|M0)          null     r11     r40:4   0x0            0x0200E584           {A@1,$13}
(W)     addc (1|M0)              r12.0<1>:ud   r11.0<0;1,0>:ud   0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r12.1<1>:ud   r11.1<0;1,0>:ud   r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r12     r44:4   0x0            0x0200E584           {A@1,$14}
(W)     addc (1|M0)              r13.0<1>:ud   r12.0<0;1,0>:ud   0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r13.1<1>:ud   r12.1<0;1,0>:ud   r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r13     r48:4   0x0            0x0200E584           {A@1,$15}
(W)     sync.allwr null
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT}
L568:
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
