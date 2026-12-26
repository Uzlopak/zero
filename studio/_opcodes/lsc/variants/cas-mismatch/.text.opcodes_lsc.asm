// opcodes_lsc: the LSC load, store and atomic forms of one SIMD8 thread. Written by hand; values in ../tool/messages.cpp.
//   a: r16..r19 (32 words, floats at 24..31), b: r20 places, r21 integer operands, r22 float operands
//   c: r40..r71 as slots 0..31 (gathers, atomics), then the scatters written directly from byte 1024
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
(W)     mov (2|M0)               r1.0<1>:ud    r4.6<1;1,0>:ud                        {A@1}
(W)     mov (2|M0)               r2.0<1>:ud    r5.0<1;1,0>:ud                        {A@1}
(W)     mov (2|M0)               r3.0<1>:ud    r5.2<1;1,0>:ud                        {A@1}
(W)     send.ugm (1|M0)          r16      r1      null:0  0x0            0x0240E580           {A@1,$0}
(W)     send.ugm (1|M0)          r20      r2      null:0  0x0            0x0240E580           {A@1,$1}
(W)     sync.allwr null

// Zero the result registers, so that a message that does nothing shows.
(W)     mov (16|M0)              r40.0<1>:ud   0x0:ud                                {A@1}
(W)     mov (16|M0)              r42.0<1>:ud   0x0:ud                                {A@1}
(W)     mov (16|M0)              r44.0<1>:ud   0x0:ud                                {A@1}
(W)     mov (16|M0)              r46.0<1>:ud   0x0:ud                                {A@1}
(W)     mov (16|M0)              r48.0<1>:ud   0x0:ud                                {A@1}
(W)     mov (16|M0)              r50.0<1>:ud   0x0:ud                                {A@1}
(W)     mov (16|M0)              r52.0<1>:ud   0x0:ud                                {A@1}
(W)     mov (16|M0)              r54.0<1>:ud   0x0:ud                                {A@1}
(W)     mov (16|M0)              r56.0<1>:ud   0x0:ud                                {A@1}
(W)     mov (16|M0)              r58.0<1>:ud   0x0:ud                                {A@1}
(W)     mov (16|M0)              r60.0<1>:ud   0x0:ud                                {A@1}
(W)     mov (16|M0)              r62.0<1>:ud   0x0:ud                                {A@1}
(W)     mov (16|M0)              r64.0<1>:ud   0x0:ud                                {A@1}
(W)     mov (16|M0)              r66.0<1>:ud   0x0:ud                                {A@1}
(W)     mov (16|M0)              r68.0<1>:ud   0x0:ud                                {A@1}
(W)     mov (16|M0)              r70.0<1>:ud   0x0:ud                                {A@1}

// 64-bit addresses, one a lane: base + offset (r80), the carry from addc. Sources of a: r84 (1 x b), r86 (2 x),
// r88 (4 x), r90 (8 x), r92 (16 x). Targets in c: r94 (1024 + b), r96 (1056 + 8 b), r98 (1120 + 16 b), r100 (1248 + 16 b).
(W)     mov (8|M0)               r80.0<1>:ud   r20.0<1;1,0>:ud                       {A@1}
(W)     addc (8|M0)              r81.0<1>:ud   r1.0<0;1,0>:ud    r80.0<1;1,0>:ud    {AccWrEn,A@1}
(W)     mov (8|M0)               r82.0<1>:ud   acc0.0<1;1,0>:ud                      {A@1}
(W)     add (8|M0)               r82.0<1>:ud   r82.0<1;1,0>:ud   r1.1<0;1,0>:ud     {A@1}
(W)     mov (8|M0)               r84.0<2>:ud   r81.0<1;1,0>:ud                       {A@1}
(W)     mov (8|M0)               r84.1<2>:ud   r82.0<1;1,0>:ud                       {A@1}
(W)     shl (8|M0)               r80.0<1>:ud   r20.0<1;1,0>:ud   0x1:uw             {A@1}
(W)     addc (8|M0)              r81.0<1>:ud   r1.0<0;1,0>:ud    r80.0<1;1,0>:ud    {AccWrEn,A@1}
(W)     mov (8|M0)               r82.0<1>:ud   acc0.0<1;1,0>:ud                      {A@1}
(W)     add (8|M0)               r82.0<1>:ud   r82.0<1;1,0>:ud   r1.1<0;1,0>:ud     {A@1}
(W)     mov (8|M0)               r86.0<2>:ud   r81.0<1;1,0>:ud                       {A@1}
(W)     mov (8|M0)               r86.1<2>:ud   r82.0<1;1,0>:ud                       {A@1}
(W)     shl (8|M0)               r80.0<1>:ud   r20.0<1;1,0>:ud   0x2:uw             {A@1}
(W)     addc (8|M0)              r81.0<1>:ud   r1.0<0;1,0>:ud    r80.0<1;1,0>:ud    {AccWrEn,A@1}
(W)     mov (8|M0)               r82.0<1>:ud   acc0.0<1;1,0>:ud                      {A@1}
(W)     add (8|M0)               r82.0<1>:ud   r82.0<1;1,0>:ud   r1.1<0;1,0>:ud     {A@1}
(W)     mov (8|M0)               r88.0<2>:ud   r81.0<1;1,0>:ud                       {A@1}
(W)     mov (8|M0)               r88.1<2>:ud   r82.0<1;1,0>:ud                       {A@1}
(W)     shl (8|M0)               r80.0<1>:ud   r20.0<1;1,0>:ud   0x3:uw             {A@1}
(W)     addc (8|M0)              r81.0<1>:ud   r1.0<0;1,0>:ud    r80.0<1;1,0>:ud    {AccWrEn,A@1}
(W)     mov (8|M0)               r82.0<1>:ud   acc0.0<1;1,0>:ud                      {A@1}
(W)     add (8|M0)               r82.0<1>:ud   r82.0<1;1,0>:ud   r1.1<0;1,0>:ud     {A@1}
(W)     mov (8|M0)               r90.0<2>:ud   r81.0<1;1,0>:ud                       {A@1}
(W)     mov (8|M0)               r90.1<2>:ud   r82.0<1;1,0>:ud                       {A@1}
(W)     shl (8|M0)               r80.0<1>:ud   r20.0<1;1,0>:ud   0x4:uw             {A@1}
(W)     addc (8|M0)              r81.0<1>:ud   r1.0<0;1,0>:ud    r80.0<1;1,0>:ud    {AccWrEn,A@1}
(W)     mov (8|M0)               r82.0<1>:ud   acc0.0<1;1,0>:ud                      {A@1}
(W)     add (8|M0)               r82.0<1>:ud   r82.0<1;1,0>:ud   r1.1<0;1,0>:ud     {A@1}
(W)     mov (8|M0)               r92.0<2>:ud   r81.0<1;1,0>:ud                       {A@1}
(W)     mov (8|M0)               r92.1<2>:ud   r82.0<1;1,0>:ud                       {A@1}
(W)     add (8|M0)               r80.0<1>:ud   r20.0<1;1,0>:ud   0x400:uw           {A@1}
(W)     addc (8|M0)              r81.0<1>:ud   r3.0<0;1,0>:ud    r80.0<1;1,0>:ud    {AccWrEn,A@1}
(W)     mov (8|M0)               r82.0<1>:ud   acc0.0<1;1,0>:ud                      {A@1}
(W)     add (8|M0)               r82.0<1>:ud   r82.0<1;1,0>:ud   r3.1<0;1,0>:ud     {A@1}
(W)     mov (8|M0)               r94.0<2>:ud   r81.0<1;1,0>:ud                       {A@1}
(W)     mov (8|M0)               r94.1<2>:ud   r82.0<1;1,0>:ud                       {A@1}
(W)     shl (8|M0)               r80.0<1>:ud   r20.0<1;1,0>:ud   0x3:uw             {A@1}
(W)     add (8|M0)               r80.0<1>:ud   r80.0<1;1,0>:ud   0x420:uw           {A@1}
(W)     addc (8|M0)              r81.0<1>:ud   r3.0<0;1,0>:ud    r80.0<1;1,0>:ud    {AccWrEn,A@1}
(W)     mov (8|M0)               r82.0<1>:ud   acc0.0<1;1,0>:ud                      {A@1}
(W)     add (8|M0)               r82.0<1>:ud   r82.0<1;1,0>:ud   r3.1<0;1,0>:ud     {A@1}
(W)     mov (8|M0)               r96.0<2>:ud   r81.0<1;1,0>:ud                       {A@1}
(W)     mov (8|M0)               r96.1<2>:ud   r82.0<1;1,0>:ud                       {A@1}
(W)     shl (8|M0)               r80.0<1>:ud   r20.0<1;1,0>:ud   0x4:uw             {A@1}
(W)     add (8|M0)               r80.0<1>:ud   r80.0<1;1,0>:ud   0x460:uw           {A@1}
(W)     addc (8|M0)              r81.0<1>:ud   r3.0<0;1,0>:ud    r80.0<1;1,0>:ud    {AccWrEn,A@1}
(W)     mov (8|M0)               r82.0<1>:ud   acc0.0<1;1,0>:ud                      {A@1}
(W)     add (8|M0)               r82.0<1>:ud   r82.0<1;1,0>:ud   r3.1<0;1,0>:ud     {A@1}
(W)     mov (8|M0)               r98.0<2>:ud   r81.0<1;1,0>:ud                       {A@1}
(W)     mov (8|M0)               r98.1<2>:ud   r82.0<1;1,0>:ud                       {A@1}
(W)     shl (8|M0)               r80.0<1>:ud   r20.0<1;1,0>:ud   0x4:uw             {A@1}
(W)     add (8|M0)               r80.0<1>:ud   r80.0<1;1,0>:ud   0x4E0:uw           {A@1}
(W)     addc (8|M0)              r81.0<1>:ud   r3.0<0;1,0>:ud    r80.0<1;1,0>:ud    {AccWrEn,A@1}
(W)     mov (8|M0)               r82.0<1>:ud   acc0.0<1;1,0>:ud                      {A@1}
(W)     add (8|M0)               r82.0<1>:ud   r82.0<1;1,0>:ud   r3.1<0;1,0>:ud     {A@1}
(W)     mov (8|M0)               r100.0<2>:ud  r81.0<1;1,0>:ud                       {A@1}
(W)     mov (8|M0)               r100.1<2>:ud  r82.0<1;1,0>:ud                       {A@1}

// Gathers from a: d8u32, d16u32, d32, d64, d64x2, d32x4, load_quad.xz.
(W)     sync.nop null                                                                {A@1}
(W)     send.ugm (8|M0)          r40      r84     null:0  0x0            0x04100980           {$0}
(W)     send.ugm (8|M0)          r41      r86     null:0  0x0            0x04100B80           {$1}
(W)     send.ugm (8|M0)          r42      r88     null:0  0x0            0x04100580           {$2}
(W)     send.ugm (8|M0)          r43      r90     null:0  0x0            0x04200780           {$3}
(W)     send.ugm (8|M0)          r45      r92     null:0  0x0            0x04401780           {$4}
(W)     send.ugm (8|M0)          r49      r92     null:0  0x0            0x04403580           {$5}
(W)     send.ugm (8|M0)          r70      r92     null:0  0x0            0x04205582           {$6}
(W)     sync.allwr null

// SLM: bytes 0..127 = a. Atomic words at 256 (iadd), 288 (umax), 320 (icas), 352 (fadd), 384 (fmax), qwords at 448.
(W)     mov (8|M0)               r80.0<1>:ud   0x0:ud                                {A@1}
(W)     sync.nop null                                                                {A@1}
(W)     send.slm (1|M0)          null     r80     r16:4   0x0            0x0200E504           {$7}
(W)     shl (8|M0)               r80.0<1>:ud   r20.0<1;1,0>:ud   0x2:uw             {A@1}
(W)     add (8|M0)               r102.0<1>:ud  r80.0<1;1,0>:ud   0x100:uw           {A@1}
(W)     add (8|M0)               r103.0<1>:ud  r80.0<1;1,0>:ud   0x120:uw           {A@1}
(W)     add (8|M0)               r104.0<1>:ud  r80.0<1;1,0>:ud   0x140:uw           {A@1}
(W)     add (8|M0)               r105.0<1>:ud  r80.0<1;1,0>:ud   0x160:uw           {A@1}
(W)     add (8|M0)               r106.0<1>:ud  r80.0<1;1,0>:ud   0x180:uw           {A@1}
(W)     shl (8|M0)               r107.0<1>:ud  r20.0<1;1,0>:ud   0x3:uw             {A@1}
(W)     add (8|M0)               r107.0<1>:ud  r107.0<1;1,0>:ud  0x1C0:uw           {A@1}
(W)     sync.nop null                                                                {A@1}
(W)     send.slm (8|M0)          null     r102    r16:1   0x0            0x02000504           {$8}
(W)     send.slm (8|M0)          null     r103    r16:1   0x0            0x02000504           {$9}
(W)     send.slm (8|M0)          null     r104    r16:1   0x0            0x02000504           {$10}
(W)     send.slm (8|M0)          null     r105    r19:1   0x0            0x02000504           {$11}
(W)     send.slm (8|M0)          null     r106    r19:1   0x0            0x02000504           {$12}
(W)     send.slm (8|M0)          null     r107    r16:2   0x0            0x02000704           {$13}
(W)     sync.allrd null
(W)     send.slm (1|M0)          r83      r127    null:0  0x0            0x0210001F           {$14}
(W)     sync.allwr null

// SLM gathers: d64 at 8 b, d8u32 at b.
(W)     shl (8|M0)               r112.0<1>:ud  r20.0<1;1,0>:ud   0x3:uw             {A@1}
(W)     mov (8|M0)               r113.0<1>:ud  r20.0<1;1,0>:ud                       {A@1}
(W)     sync.nop null                                                                {A@1}
(W)     send.slm (8|M0)          r53      r112    null:0  0x0            0x02200700           {$0}
(W)     send.slm (8|M0)          r55      r113    null:0  0x0            0x02100900           {$1}
(W)     sync.allwr null

// Atomics. icas compares with a, plus 1 on odd lanes, and swaps in b's integer operand.
// Variant: the compare value is a + 1 on every lane, so a working compare-and-swap leaves every word alone and
// atomic_icas new reads a, which the harness reports against its expectation of the even lanes swapping.
(W)     add (8|M0)               r108.0<1>:ud  r16.0<1;1,0>:ud   0x1:uw             {A@1}
(W)     mov (8|M0)               r109.0<1>:ud  r21.0<1;1,0>:ud                       {A@1}
(W)     mov (8|M0)               r110.0<2>:ud  r21.0<1;1,0>:ud                       {A@1}
(W)     mov (8|M0)               r110.1<2>:ud  r22.0<1;1,0>:ud                       {A@1}
(W)     sync.nop null                                                                {A@1}
(W)     send.slm (8|M0)          r56      r102    r21:1   0x0            0x0210050C           {$2}
(W)     send.slm (8|M0)          r58      r103    r21:1   0x0            0x02100511           {$3}
(W)     send.slm (8|M0)          r60      r104    r108:2  0x0            0x02100512           {$4}
(W)     send.slm (8|M0)          r62      r105    r22:1   0x0            0x02100513           {$5}
(W)     send.slm (8|M0)          r64      r106    r22:1   0x0            0x02100516           {$6}
(W)     send.slm (8|M0)          r66      r107    r110:2  0x0            0x0220070C           {$7}
(W)     sync.allwr null
(W)     send.slm (1|M0)          r83      r127    null:0  0x0            0x0210001F           {$14}
(W)     sync.allwr null
(W)     send.slm (8|M0)          r57      r102    null:0  0x0            0x02100500           {$8}
(W)     send.slm (8|M0)          r59      r103    null:0  0x0            0x02100500           {$9}
(W)     send.slm (8|M0)          r61      r104    null:0  0x0            0x02100500           {$10}
(W)     send.slm (8|M0)          r63      r105    null:0  0x0            0x02100500           {$11}
(W)     send.slm (8|M0)          r65      r106    null:0  0x0            0x02100500           {$12}
(W)     send.slm (8|M0)          r68      r107    null:0  0x0            0x02200700           {$13}
(W)     sync.allwr null

// Scatters into c: store.d8u32, store.d64, store.d64x2, store_quad.xz.
(W)     send.ugm (8|M0)          null     r94     r16:1   0x0            0x04000984           {$0}
(W)     send.ugm (8|M0)          null     r96     r16:2   0x0            0x04000784           {$1}
(W)     send.ugm (8|M0)          null     r98     r16:4   0x0            0x04001784           {$2}
(W)     send.ugm (8|M0)          null     r100    r16:2   0x0            0x04005586           {$3}
(W)     sync.allrd null

// r40..r71 to the first 1024 bytes of c.
(W)     mov (2|M0)               r114.0<1>:ud  r3.0<1;1,0>:ud                        {A@1}
(W)     sync.nop null                                                                {A@1}
(W)     send.ugm (1|M0)          null     r114    r40:4   0x0            0x0200E584           {$4}
(W)     addc (1|M0)              r115.0<1>:ud  r3.0<0;1,0>:ud    0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {A@1}
(W)     add (1|M0)               r115.1<1>:ud  r3.1<0;1,0>:ud    r7.0<0;1,0>:ud     {A@1}
(W)     sync.nop null                                                                {A@1}
(W)     send.ugm (1|M0)          null     r115    r44:4   0x0            0x0200E584           {$5}
(W)     addc (1|M0)              r116.0<1>:ud  r3.0<0;1,0>:ud    0x100:ud             {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {A@1}
(W)     add (1|M0)               r116.1<1>:ud  r3.1<0;1,0>:ud    r7.0<0;1,0>:ud     {A@1}
(W)     sync.nop null                                                                {A@1}
(W)     send.ugm (1|M0)          null     r116    r48:4   0x0            0x0200E584           {$6}
(W)     addc (1|M0)              r117.0<1>:ud  r3.0<0;1,0>:ud    0x180:ud             {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {A@1}
(W)     add (1|M0)               r117.1<1>:ud  r3.1<0;1,0>:ud    r7.0<0;1,0>:ud     {A@1}
(W)     sync.nop null                                                                {A@1}
(W)     send.ugm (1|M0)          null     r117    r52:4   0x0            0x0200E584           {$7}
(W)     addc (1|M0)              r118.0<1>:ud  r3.0<0;1,0>:ud    0x200:ud             {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {A@1}
(W)     add (1|M0)               r118.1<1>:ud  r3.1<0;1,0>:ud    r7.0<0;1,0>:ud     {A@1}
(W)     sync.nop null                                                                {A@1}
(W)     send.ugm (1|M0)          null     r118    r56:4   0x0            0x0200E584           {$8}
(W)     addc (1|M0)              r119.0<1>:ud  r3.0<0;1,0>:ud    0x280:ud             {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {A@1}
(W)     add (1|M0)               r119.1<1>:ud  r3.1<0;1,0>:ud    r7.0<0;1,0>:ud     {A@1}
(W)     sync.nop null                                                                {A@1}
(W)     send.ugm (1|M0)          null     r119    r60:4   0x0            0x0200E584           {$9}
(W)     addc (1|M0)              r120.0<1>:ud  r3.0<0;1,0>:ud    0x300:ud             {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {A@1}
(W)     add (1|M0)               r120.1<1>:ud  r3.1<0;1,0>:ud    r7.0<0;1,0>:ud     {A@1}
(W)     sync.nop null                                                                {A@1}
(W)     send.ugm (1|M0)          null     r120    r64:4   0x0            0x0200E584           {$10}
(W)     addc (1|M0)              r121.0<1>:ud  r3.0<0;1,0>:ud    0x380:ud             {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {A@1}
(W)     add (1|M0)               r121.1<1>:ud  r3.1<0;1,0>:ud    r7.0<0;1,0>:ud     {A@1}
(W)     sync.nop null                                                                {A@1}
(W)     send.ugm (1|M0)          null     r121    r68:4   0x0            0x0200E584           {$11}
(W)     sync.allwr null
(W)     sync.allrd null
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT}
L4000:
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
