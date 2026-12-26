// opcodes_dpasw: `dpasw` on a fused pair of threads (group 16), written by hand; rows and CPU values in ../tool/matrix.cpp.
// Both threads load the same src1 and their own src2, and run the same instructions.
//   a (src1):  bytes 0-255 raw integer bits (r16..r23), 256-511 fp16 (r24..r31), 512-767 bf16 (r32..r39)
//   b (src2):  the same three kinds, each with thread 0's 256 bytes then thread 1's (r40, r48, r56)
//   c:         thread t's result register r64+n at byte 2048*t + 32*n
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

// r1 = address of a, r2 = of b + 256 * thread, r3 = of c + 2048 * thread.
(W)     sync.allwr null
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (8|M0)               r127.0<1>:ud  r0.0<1;1,0>:ud                        {A@1}
(W)     mov (2|M0)               r1.0<1>:ud    r4.6<1;1,0>:ud
(W)     mov (2|M0)               r2.0<1>:ud    r5.0<1;1,0>:ud
(W)     mov (2|M0)               r3.0<1>:ud    r5.2<1;1,0>:ud
(W)     and (1|M0)               r120.0<1>:ud  r0.2<0;1,0>:ud    0xFF:ud
(W)     shl (1|M0)               r121.0<1>:ud  r120.0<0;1,0>:ud  8:uw                  {I@1}
(W)     shl (1|M0)               r122.0<1>:ud  r120.0<0;1,0>:ud  11:uw                 {I@2}
(W)     addc (1|M0)              r2.0<1>:ud    r2.0<0;1,0>:ud    r121.0<0;1,0>:ud      {AccWrEn,I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r2.1<1>:ud    r2.1<0;1,0>:ud    r7.0<0;1,0>:ud       {I@1}
(W)     addc (1|M0)              r3.0<1>:ud    r3.0<0;1,0>:ud    r122.0<0;1,0>:ud      {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r3.1<1>:ud    r3.1<0;1,0>:ud    r7.0<0;1,0>:ud       {I@1}

// a: 6 messages of 128 bytes into r16..r39.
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

// b: 128 bytes each at 0, 128, 512, 640, 1024, 1152 past r2, into r40..r63.
(W)     send.ugm (1|M0)          r40      r2      null:0  0x0            0x0240E580           {A@1,$6}
(W)     addc (1|M0)              r12.0<1>:ud   r2.0<0;1,0>:ud    0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r12.1<1>:ud   r2.1<0;1,0>:ud    r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          r44      r12     null:0  0x0            0x0240E580           {A@1,$7}
(W)     addc (1|M0)              r13.0<1>:ud   r12.0<0;1,0>:ud   0x180:ud             {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r13.1<1>:ud   r12.1<0;1,0>:ud   r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          r48      r13     null:0  0x0            0x0240E580           {A@1,$8}
(W)     addc (1|M0)              r14.0<1>:ud   r13.0<0;1,0>:ud   0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r14.1<1>:ud   r13.1<0;1,0>:ud   r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          r52      r14     null:0  0x0            0x0240E580           {A@1,$9}
(W)     addc (1|M0)              r15.0<1>:ud   r14.0<0;1,0>:ud   0x180:ud             {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r15.1<1>:ud   r14.1<0;1,0>:ud   r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          r56      r15     null:0  0x0            0x0240E580           {A@1,$10}
(W)     addc (1|M0)              r124.0<1>:ud  r15.0<0;1,0>:ud   0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r124.1<1>:ud  r15.1<0;1,0>:ud   r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          r60      r124    null:0  0x0            0x0240E580           {A@1,$11}
(W)     sync.allwr null

// slot 0 hf*hf, 8 bf*bf, 16 b*b, 24 u4*b, 32 s4*b, 40 u2*b, 48 u4*u4 (src1*src2).
        dpasw.8x8 (8|M0)         r64:f    null:f  r24:hf   r48.0:hf    {$0}
        dpasw.8x8 (8|M0)         r72:f    null:f  r32:bf   r56.0:bf    {$1}
        dpasw.8x8 (8|M0)         r80:d    null:d  r16:b    r40.0:b     {$2}
        dpasw.8x8 (8|M0)         r88:d    null:d  r16:u4   r40.0:b     {$3}
        dpasw.8x8 (8|M0)         r96:d    null:d  r16:s4   r40.0:b     {$4}
        dpasw.8x8 (8|M0)         r104:d   null:d  r16:u2   r40.0:b     {$5}
        dpasw.8x8 (8|M0)         r112:d   null:d  r16:u4   r40.0:u4    {$6}
(W)     sync.allwr null

// Results, 14 messages of 4 registers. r3 walks through the thread's part of c.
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
