// opcodes_dpas: which operand precisions `dpas` takes on this GPU, one instruction a combination, each into its own
// result register. Written by hand; the rows and their CPU values are in ../tool/matrix.cpp.
//   a (src1):  bytes 0-255 raw integer bits (r16..r23), 256-511 fp16 (r24..r31), 512-767 bf16 (r32..r39)
//   b (src2):  the same three blocks (r40, r48, r56)
//   c:         result register r64+slot at byte 32*slot
// A combination ocloc refuses stays here as a comment with its message.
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

// r1 = address of a, r2 = of b, r3 = of c (lo, hi), r127 = thread header for the end message.
(W)     sync.allwr null
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (8|M0)               r127.0<1>:ud  r0.0<1;1,0>:ud                        {A@1}
(W)     mov (2|M0)               r1.0<1>:ud    r4.6<1;1,0>:ud
(W)     mov (2|M0)               r2.0<1>:ud    r5.0<1;1,0>:ud
(W)     mov (2|M0)               r3.0<1>:ud    r5.2<1;1,0>:ud

// a: 6 blocks of 128 bytes into r16..r39.
(W)     send.ugm (1|M0)          r16      r1      null:0  0x0            0x0240E580           {A@1,$0}
(W)     addc (1|M0)              r6.0<1>:ud    r1.0<0;1,0>:ud    0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r6.1<1>:ud    r1.1<0;1,0>:ud    r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          r20      r6      null:0  0x0            0x0240E580           {A@1,$1}
(W)     addc (1|M0)              r8.0<1>:ud    r6.0<0;1,0>:ud    0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r8.1<1>:ud    r6.1<0;1,0>:ud    r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          r24      r8      null:0  0x0            0x0240E580           {A@1,$2}
(W)     addc (1|M0)              r9.0<1>:ud    r8.0<0;1,0>:ud    0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r9.1<1>:ud    r8.1<0;1,0>:ud    r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          r28      r9      null:0  0x0            0x0240E580           {A@1,$3}
(W)     addc (1|M0)              r10.0<1>:ud   r9.0<0;1,0>:ud    0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r10.1<1>:ud   r9.1<0;1,0>:ud    r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          r32      r10     null:0  0x0            0x0240E580           {A@1,$4}
(W)     addc (1|M0)              r11.0<1>:ud   r10.0<0;1,0>:ud   0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r11.1<1>:ud   r10.1<0;1,0>:ud   r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          r36      r11     null:0  0x0            0x0240E580           {A@1,$5}

// b: likewise into r40..r63.
(W)     send.ugm (1|M0)          r40      r2      null:0  0x0            0x0240E580           {A@1,$6}
(W)     addc (1|M0)              r12.0<1>:ud   r2.0<0;1,0>:ud    0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r12.1<1>:ud   r2.1<0;1,0>:ud    r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          r44      r12     null:0  0x0            0x0240E580           {A@1,$7}
(W)     addc (1|M0)              r13.0<1>:ud   r12.0<0;1,0>:ud   0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r13.1<1>:ud   r12.1<0;1,0>:ud   r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          r48      r13     null:0  0x0            0x0240E580           {A@1,$8}
(W)     addc (1|M0)              r14.0<1>:ud   r13.0<0;1,0>:ud   0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r14.1<1>:ud   r13.1<0;1,0>:ud   r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          r52      r14     null:0  0x0            0x0240E580           {A@1,$9}
(W)     addc (1|M0)              r15.0<1>:ud   r14.0<0;1,0>:ud   0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r15.1<1>:ud   r14.1<0;1,0>:ud   r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          r56      r15     null:0  0x0            0x0240E580           {A@1,$10}
(W)     addc (1|M0)              r124.0<1>:ud  r15.0<0;1,0>:ud   0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r124.1<1>:ud  r15.1<0;1,0>:ud   r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          r60      r124    null:0  0x0            0x0240E580           {A@1,$11}
(W)     sync.allwr null

// Integer pairs, one row of depth 8: slot = 6 * (src1 type) + (src2 type), types in the order s8 u8 s4 u4 s2 u2.
(W)     dpas.8x1 (8|M0)          r64:d    null:d  r16:b    r40.0:b     {$0}
(W)     dpas.8x1 (8|M0)          r65:d    null:d  r16:b    r40.0:ub    {$1}
(W)     dpas.8x1 (8|M0)          r66:d    null:d  r16:b    r40.0:s4    {$2}
(W)     dpas.8x1 (8|M0)          r67:d    null:d  r16:b    r40.0:u4    {$3}
(W)     dpas.8x1 (8|M0)          r68:d    null:d  r16:b    r40.0:s2    {$4}
(W)     dpas.8x1 (8|M0)          r69:d    null:d  r16:b    r40.0:u2    {$5}
(W)     dpas.8x1 (8|M0)          r70:d    null:d  r16:ub   r40.0:b     {$6}
(W)     dpas.8x1 (8|M0)          r71:d    null:d  r16:ub   r40.0:ub    {$7}
(W)     dpas.8x1 (8|M0)          r72:d    null:d  r16:ub   r40.0:s4    {$8}
(W)     dpas.8x1 (8|M0)          r73:d    null:d  r16:ub   r40.0:u4    {$9}
(W)     dpas.8x1 (8|M0)          r74:d    null:d  r16:ub   r40.0:s2    {$10}
(W)     dpas.8x1 (8|M0)          r75:d    null:d  r16:ub   r40.0:u2    {$11}
(W)     dpas.8x1 (8|M0)          r76:d    null:d  r16:s4   r40.0:b     {$12}
(W)     dpas.8x1 (8|M0)          r77:d    null:d  r16:s4   r40.0:ub    {$13}
(W)     dpas.8x1 (8|M0)          r78:d    null:d  r16:s4   r40.0:s4    {$14}
(W)     dpas.8x1 (8|M0)          r79:d    null:d  r16:s4   r40.0:u4    {$15}
(W)     sync.allwr null
(W)     dpas.8x1 (8|M0)          r80:d    null:d  r16:s4   r40.0:s2    {$0}
(W)     dpas.8x1 (8|M0)          r81:d    null:d  r16:s4   r40.0:u2    {$1}
(W)     dpas.8x1 (8|M0)          r82:d    null:d  r16:u4   r40.0:b     {$2}
(W)     dpas.8x1 (8|M0)          r83:d    null:d  r16:u4   r40.0:ub    {$3}
(W)     dpas.8x1 (8|M0)          r84:d    null:d  r16:u4   r40.0:s4    {$4}
(W)     dpas.8x1 (8|M0)          r85:d    null:d  r16:u4   r40.0:u4    {$5}
(W)     dpas.8x1 (8|M0)          r86:d    null:d  r16:u4   r40.0:s2    {$6}
(W)     dpas.8x1 (8|M0)          r87:d    null:d  r16:u4   r40.0:u2    {$7}
(W)     dpas.8x1 (8|M0)          r88:d    null:d  r16:s2   r40.0:b     {$8}
(W)     dpas.8x1 (8|M0)          r89:d    null:d  r16:s2   r40.0:ub    {$9}
(W)     dpas.8x1 (8|M0)          r90:d    null:d  r16:s2   r40.0:s4    {$10}
(W)     dpas.8x1 (8|M0)          r91:d    null:d  r16:s2   r40.0:u4    {$11}
(W)     dpas.8x1 (8|M0)          r92:d    null:d  r16:s2   r40.0:s2    {$12}
(W)     dpas.8x1 (8|M0)          r93:d    null:d  r16:s2   r40.0:u2    {$13}
(W)     dpas.8x1 (8|M0)          r94:d    null:d  r16:u2   r40.0:b     {$14}
(W)     dpas.8x1 (8|M0)          r95:d    null:d  r16:u2   r40.0:ub    {$15}
(W)     sync.allwr null
(W)     dpas.8x1 (8|M0)          r96:d    null:d  r16:u2   r40.0:s4    {$0}
(W)     dpas.8x1 (8|M0)          r97:d    null:d  r16:u2   r40.0:u4    {$1}
(W)     dpas.8x1 (8|M0)          r98:d    null:d  r16:u2   r40.0:s2    {$2}
(W)     dpas.8x1 (8|M0)          r99:d    null:d  r16:u2   r40.0:u2    {$3}
// Float pairs: slot 36 hf x hf, 37 bf x bf, 38 hf x bf, 39 bf x hf (src1 x src2).
(W)     dpas.8x1 (8|M0)          r100:f   null:f  r24:hf   r48.0:hf    {$4}
(W)     dpas.8x1 (8|M0)          r101:f   null:f  r32:bf   r56.0:bf    {$5}
(W)     dpas.8x1 (8|M0)          r102:f   null:f  r24:hf   r56.0:bf    {$6}
(W)     dpas.8x1 (8|M0)          r103:f   null:f  r32:bf   r48.0:hf    {$7}
// Eight rows of depth 8: slots 40-47 s8 x s8, 48-55 bf x bf.
(W)     dpas.8x8 (8|M0)          r104:d   null:d  r16:b    r40.0:b     {$8}
(W)     dpas.8x8 (8|M0)          r112:f   null:f  r32:bf   r56.0:bf    {$9}
(W)     sync.allwr null

// Results, 14 messages of 4 registers. r3 walks through c.
(W)     send.ugm (1|M0)          null     r3      r64:4   0x0            0x0200E584           {A@1,$0}
(W)     addc (1|M0)              r6.0<1>:ud    r3.0<0;1,0>:ud    0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r6.1<1>:ud    r3.1<0;1,0>:ud    r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r6      r68:4   0x0            0x0200E584           {A@1,$1}
(W)     addc (1|M0)              r8.0<1>:ud    r6.0<0;1,0>:ud    0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r8.1<1>:ud    r6.1<0;1,0>:ud    r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r8      r72:4   0x0            0x0200E584           {A@1,$2}
(W)     addc (1|M0)              r9.0<1>:ud    r8.0<0;1,0>:ud    0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r9.1<1>:ud    r8.1<0;1,0>:ud    r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r9      r76:4   0x0            0x0200E584           {A@1,$3}
(W)     addc (1|M0)              r10.0<1>:ud   r9.0<0;1,0>:ud    0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r10.1<1>:ud   r9.1<0;1,0>:ud    r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r80:4   0x0            0x0200E584           {A@1,$4}
(W)     addc (1|M0)              r11.0<1>:ud   r10.0<0;1,0>:ud   0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r11.1<1>:ud   r10.1<0;1,0>:ud   r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r11     r84:4   0x0            0x0200E584           {A@1,$5}
(W)     addc (1|M0)              r12.0<1>:ud   r11.0<0;1,0>:ud   0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r12.1<1>:ud   r11.1<0;1,0>:ud   r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r12     r88:4   0x0            0x0200E584           {A@1,$6}
(W)     addc (1|M0)              r13.0<1>:ud   r12.0<0;1,0>:ud   0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r13.1<1>:ud   r12.1<0;1,0>:ud   r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r13     r92:4   0x0            0x0200E584           {A@1,$7}
(W)     addc (1|M0)              r14.0<1>:ud   r13.0<0;1,0>:ud   0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r14.1<1>:ud   r13.1<0;1,0>:ud   r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r14     r96:4   0x0            0x0200E584           {A@1,$8}
(W)     addc (1|M0)              r15.0<1>:ud   r14.0<0;1,0>:ud   0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r15.1<1>:ud   r14.1<0;1,0>:ud   r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r15     r100:4  0x0            0x0200E584           {A@1,$9}
(W)     addc (1|M0)              r124.0<1>:ud  r15.0<0;1,0>:ud   0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r124.1<1>:ud  r15.1<0;1,0>:ud   r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r124    r104:4  0x0            0x0200E584           {A@1,$10}
(W)     addc (1|M0)              r125.0<1>:ud  r124.0<0;1,0>:ud  0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r125.1<1>:ud  r124.1<0;1,0>:ud  r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r125    r108:4  0x0            0x0200E584           {A@1,$11}
(W)     addc (1|M0)              r126.0<1>:ud  r125.0<0;1,0>:ud  0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r126.1<1>:ud  r125.1<0;1,0>:ud  r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r126    r112:4  0x0            0x0200E584           {A@1,$12}
(W)     addc (1|M0)              r123.0<1>:ud  r126.0<0;1,0>:ud  0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r123.1<1>:ud  r126.1<0;1,0>:ud  r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r123    r116:4  0x0            0x0200E584           {A@1,$13}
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
