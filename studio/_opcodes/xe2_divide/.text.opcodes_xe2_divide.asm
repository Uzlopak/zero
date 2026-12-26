// opcodes_xe2_divide: the FP32 division and square root Intel's compiler emits for Xe2 with
// -cl-fp32-correctly-rounded-divide-sqrt (bmg-g21), transcribed to SIMD8 for the Arc 140T, where it emits math.inv and
// integer work instead. invm or rsqtm gives a first approximation in an mme accumulator, madm steps refine it. A lane
// whose flag is set (a special result) keeps what invm or rsqtm wrote. On this GPU the flag is never set, so zeros,
// infinities, negative roots and parts of the extreme exponents come out wrong (math_sweep). Written by hand; values in
// ../tool/forced.cpp.
//   a: r16 x, r17 y
//   c: r40 invm(x,y), r41 invm(y,x), r42 flag, r43 x/y, r44 y/x, r45 x/y with invm's operands swapped, r46 sqrt(x)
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
(W)     send.ugm (1|M0)          r16      r1      null:0  0x0            0x0240E580           {A@1,$0}
(W)     sync.allwr null
(W)     mov (8|M0)               r60.0<1>:f    0.0:f                                 {A@1}
(W)     mov (8|M0)               r61.0<1>:f    1.0:f                                 {A@1}
(W)     mov (8|M0)               r62.0<1>:f    0.5:f                                 {A@1}
// The control: a flag that is set must read as 1 by the idiom used below.
(W)     mov (8|M0)               r47.0<1>:ud   0x0:ud                                {A@1}
(W)     mov (1|M0)               f0.0<1>:uw    0xFFFF:uw                             {A@1}
(W)     sync.nop null                                                                {A@1}
(W&f0.0) mov (8|M0)              r47.0<1>:ud   0x1:ud                                {A@1}

// The raw approximations, both operand orders, and the flag of the first. It starts set, so that a lane reads clear
// only if invm wrote it.
(W)     sync.nop null                                                                {A@1}
(W)     math.invm (8|M0) (eo)f0.0 r50.mme0<1>:f r16.nomme<8;8,1>:f r17.nomme<8;8,1>:f    {$1}
(W)     sync.allwr null
(W)     mov (8|M0)               r40.0<1>:ud   r50.0<1;1,0>:ud                       {A@1}
(W)     mov (8|M0)               r42.0<1>:ud   0x0:ud                                {A@1}
(W&f0.0) mov (8|M0)              r42.0<1>:ud   0x1:ud                                {A@1}
(W)     sync.nop null                                                                {A@1}
(W)     math.invm (8|M0) (eo)f0.0 r50.mme0<1>:f r17.nomme<8;8,1>:f r16.nomme<8;8,1>:f    {$2}
(W)     sync.allwr null
(W)     mov (8|M0)               r41.0<1>:ud   r50.0<1;1,0>:ud                       {A@1}

// x / y as the Xe2 compiler writes it: invm(x, y).
(W)     sync.nop null                                                                {A@1}
(W)     math.invm (8|M0) (eo)f0.0 r50.mme0<1>:f r16.nomme<8;8,1>:f r17.nomme<8;8,1>:f    {$3}
(W)     sync.allwr null
(W)     madm (8|M0)              r51.mme1<1>:f r60.nomme<1;0>:f  r16.nomme<1;0>:f   r50.mme0<1>:f   {A@1}
(W)     madm (8|M0)              r52.mme2<1>:f r61.nomme<1;0>:f  -r17.nomme<1;0>:f  r50.mme0<1>:f   {A@1}
(W)     madm (8|M0)              r53.mme3<1>:f r50.mme0<1;0>:f   r52.mme2<1;0>:f    r50.mme0<1>:f   {A@1}
(W)     madm (8|M0)              r54.mme4<1>:f r16.nomme<1;0>:f  -r17.nomme<1;0>:f  r51.mme1<1>:f   {A@1}
(W)     madm (8|M0)              r55.mme5<1>:f r51.mme1<1;0>:f   r54.mme4<1;0>:f    r53.mme3<1>:f   {A@1}
(W)     madm (8|M0)              r56.mme6<1>:f r16.nomme<1;0>:f  -r17.nomme<1;0>:f  r55.mme5<1>:f   {A@1}
(W)     madm (8|M0)              r43.nomme<1>:f r55.mme5<1;0>:f  r56.mme6<1;0>:f    r53.mme3<1>:f   {A@1}
(W&f0.0) mov (8|M0)              r43.0<1>:ud   r50.0<1;1,0>:ud                       {A@1}

// y / x the same way.
(W)     sync.nop null                                                                {A@1}
(W)     math.invm (8|M0) (eo)f0.0 r50.mme0<1>:f r17.nomme<8;8,1>:f r16.nomme<8;8,1>:f    {$4}
(W)     sync.allwr null
(W)     madm (8|M0)              r51.mme1<1>:f r60.nomme<1;0>:f  r17.nomme<1;0>:f   r50.mme0<1>:f   {A@1}
(W)     madm (8|M0)              r52.mme2<1>:f r61.nomme<1;0>:f  -r16.nomme<1;0>:f  r50.mme0<1>:f   {A@1}
(W)     madm (8|M0)              r53.mme3<1>:f r50.mme0<1;0>:f   r52.mme2<1;0>:f    r50.mme0<1>:f   {A@1}
(W)     madm (8|M0)              r54.mme4<1>:f r17.nomme<1;0>:f  -r16.nomme<1;0>:f  r51.mme1<1>:f   {A@1}
(W)     madm (8|M0)              r55.mme5<1>:f r51.mme1<1;0>:f   r54.mme4<1;0>:f    r53.mme3<1>:f   {A@1}
(W)     madm (8|M0)              r56.mme6<1>:f r17.nomme<1;0>:f  -r16.nomme<1;0>:f  r55.mme5<1>:f   {A@1}
(W)     madm (8|M0)              r44.nomme<1>:f r55.mme5<1;0>:f  r56.mme6<1;0>:f    r53.mme3<1>:f   {A@1}
(W&f0.0) mov (8|M0)              r44.0<1>:ud   r50.0<1;1,0>:ud                       {A@1}

// x / y, but the approximation from invm(y, x).
(W)     sync.nop null                                                                {A@1}
(W)     math.invm (8|M0) (eo)f0.0 r50.mme0<1>:f r17.nomme<8;8,1>:f r16.nomme<8;8,1>:f    {$5}
(W)     sync.allwr null
(W)     madm (8|M0)              r51.mme1<1>:f r60.nomme<1;0>:f  r16.nomme<1;0>:f   r50.mme0<1>:f   {A@1}
(W)     madm (8|M0)              r52.mme2<1>:f r61.nomme<1;0>:f  -r17.nomme<1;0>:f  r50.mme0<1>:f   {A@1}
(W)     madm (8|M0)              r53.mme3<1>:f r50.mme0<1;0>:f   r52.mme2<1;0>:f    r50.mme0<1>:f   {A@1}
(W)     madm (8|M0)              r54.mme4<1>:f r16.nomme<1;0>:f  -r17.nomme<1;0>:f  r51.mme1<1>:f   {A@1}
(W)     madm (8|M0)              r55.mme5<1>:f r51.mme1<1;0>:f   r54.mme4<1;0>:f    r53.mme3<1>:f   {A@1}
(W)     madm (8|M0)              r56.mme6<1>:f r16.nomme<1;0>:f  -r17.nomme<1;0>:f  r55.mme5<1>:f   {A@1}
(W)     madm (8|M0)              r45.nomme<1>:f r55.mme5<1;0>:f  r56.mme6<1;0>:f    r53.mme3<1>:f   {A@1}
(W&f0.0) mov (8|M0)              r45.0<1>:ud   r50.0<1;1,0>:ud                       {A@1}

// sqrt(x) as the Xe2 compiler writes it.
(W)     sync.nop null                                                                {A@1}
(W)     math.rsqtm (8|M0) (eo)f0.0 r50.mme0<1>:f r16.nomme<8;8,1>:f                      {$6}
(W)     sync.allwr null
(W)     madm (8|M0)              r51.mme1<1>:f r60.nomme<1;0>:f  r62.nomme<1;0>:f   r50.mme0<1>:f   {A@1}
(W)     madm (8|M0)              r52.mme2<1>:f r60.nomme<1;0>:f  r16.nomme<1;0>:f   r50.mme0<1>:f   {A@1}
(W)     madm (8|M0)              r53.mme3<1>:f r62.nomme<1;0>:f  -r52.mme2<1;0>:f   r51.mme1<1>:f   {A@1}
(W)     madm (8|M0)              r54.mme4<1>:f r51.mme1<1;0>:f   r53.mme3<1;0>:f    r51.mme1<1>:f   {A@1}
(W)     madm (8|M0)              r55.mme5<1>:f r52.mme2<1;0>:f   r53.mme3<1;0>:f    r52.mme2<1>:f   {A@1}
(W)     madm (8|M0)              r56.mme6<1>:f r16.nomme<1;0>:f  -r55.mme5<1;0>:f   r55.mme5<1>:f   {A@1}
(W)     madm (8|M0)              r46.nomme<1>:f r55.mme5<1;0>:f  r54.mme4<1;0>:f    r56.mme6<1>:f   {A@1}
(W&f0.0) mov (8|M0)              r46.0<1>:ud   r50.0<1;1,0>:ud                       {A@1}

(W)     send.ugm (1|M0)          null     r3      r40:4   0x0            0x0200E584           {A@1,$0}
(W)     addc (1|M0)              r6.0<1>:ud    r3.0<0;1,0>:ud    0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r6.1<1>:ud    r3.1<0;1,0>:ud    r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r6      r44:4   0x0            0x0200E584           {A@1,$1}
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
