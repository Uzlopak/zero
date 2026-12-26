// opcodes_dpasw_macro: two `dpasw` as a macro with different src1, which the manual forbids; CPU values in ../tool/macro.cpp.
// One workgroup of 16: a fused pair of threads; rows count/2 and up of a result come from the partner's src2.
//   a (src1):  bytes 0-255 the first instruction's (r16..r23), 256-511 the second's (r24..r31), fp16
//   b (src2):  256 bytes a thread at 0 (r32..r39) for the first, at 512 (r40..r47) for the second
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

// a: 4 messages of 128 bytes into r16..r31.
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

// b: 128 bytes each at 0, 128, 512, 640 past r2, into r32..r47.
(W)     send.ugm (1|M0)          r32      r2      null:0  0x0            0x0240E580           {A@1,$4}
(W)     addc (1|M0)              r10.0<1>:ud   r2.0<0;1,0>:ud    0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r10.1<1>:ud   r2.1<0;1,0>:ud    r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          r36      r10     null:0  0x0            0x0240E580           {A@1,$5}
(W)     addc (1|M0)              r11.0<1>:ud   r10.0<0;1,0>:ud   0x180:ud             {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r11.1<1>:ud   r10.1<0;1,0>:ud   r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          r40      r11     null:0  0x0            0x0240E580           {A@1,$6}
(W)     addc (1|M0)              r12.0<1>:ud   r11.0<0;1,0>:ud   0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r12.1<1>:ud   r11.1<0;1,0>:ud   r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          r44      r12     null:0  0x0            0x0240E580           {A@1,$7}
(W)     sync.allwr null

// Each pair: src1 r16 and src2 r32, then src1 r24 and src2 r40. Atomic: as a macro. Plain: each with a token of its own.
// 8x1: slots 0-1 atomic, 2-3 plain.
        dpasw.8x1 (8|M0)         r64:f    null:f  r16:hf   r32.0:hf    {Atomic}
        dpasw.8x1 (8|M0)         r65:f    null:f  r24:hf   r40.0:hf    {$0}
(W)     sync.allwr null
        dpasw.8x1 (8|M0)         r66:f    null:f  r16:hf   r32.0:hf    {$0}
        dpasw.8x1 (8|M0)         r67:f    null:f  r24:hf   r40.0:hf    {$1}
(W)     sync.allwr null
// 8x2: slots 4-7 atomic, 8-11 plain.
        dpasw.8x2 (8|M0)         r68:f    null:f  r16:hf   r32.0:hf    {Atomic}
        dpasw.8x2 (8|M0)         r70:f    null:f  r24:hf   r40.0:hf    {$0}
(W)     sync.allwr null
        dpasw.8x2 (8|M0)         r72:f    null:f  r16:hf   r32.0:hf    {$0}
        dpasw.8x2 (8|M0)         r74:f    null:f  r24:hf   r40.0:hf    {$1}
(W)     sync.allwr null
// 8x4: slots 12-19 atomic, 20-27 plain.
        dpasw.8x4 (8|M0)         r76:f    null:f  r16:hf   r32.0:hf    {Atomic}
        dpasw.8x4 (8|M0)         r80:f    null:f  r24:hf   r40.0:hf    {$0}
(W)     sync.allwr null
        dpasw.8x4 (8|M0)         r84:f    null:f  r16:hf   r32.0:hf    {$0}
        dpasw.8x4 (8|M0)         r88:f    null:f  r24:hf   r40.0:hf    {$1}
(W)     sync.allwr null
// 8x8: slots 28-43 atomic, 44-59 plain.
        dpasw.8x8 (8|M0)         r92:f    null:f  r16:hf   r32.0:hf    {Atomic}
        dpasw.8x8 (8|M0)         r100:f   null:f  r24:hf   r40.0:hf    {$0}
(W)     sync.allwr null
        dpasw.8x8 (8|M0)         r108:f   null:f  r16:hf   r32.0:hf    {$0}
        dpasw.8x8 (8|M0)         r116:f   null:f  r24:hf   r40.0:hf    {$1}
(W)     sync.allwr null

// Results, 15 messages of 4 registers, r64..r123. The addresses go through r48..r61.
(W)     send.ugm (1|M0)          null     r3      r64:4   0x0            0x0200E584           {A@1,$0}
(W)     addc (1|M0)              r48.0<1>:ud   r3.0<0;1,0>:ud    0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r48.1<1>:ud   r3.1<0;1,0>:ud    r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r48     r68:4   0x0            0x0200E584           {A@1,$1}
(W)     addc (1|M0)              r49.0<1>:ud   r48.0<0;1,0>:ud   0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r49.1<1>:ud   r48.1<0;1,0>:ud   r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r49     r72:4   0x0            0x0200E584           {A@1,$2}
(W)     addc (1|M0)              r50.0<1>:ud   r49.0<0;1,0>:ud   0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r50.1<1>:ud   r49.1<0;1,0>:ud   r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r50     r76:4   0x0            0x0200E584           {A@1,$3}
(W)     addc (1|M0)              r51.0<1>:ud   r50.0<0;1,0>:ud   0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r51.1<1>:ud   r50.1<0;1,0>:ud   r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r51     r80:4   0x0            0x0200E584           {A@1,$4}
(W)     addc (1|M0)              r52.0<1>:ud   r51.0<0;1,0>:ud   0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r52.1<1>:ud   r51.1<0;1,0>:ud   r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r52     r84:4   0x0            0x0200E584           {A@1,$5}
(W)     addc (1|M0)              r53.0<1>:ud   r52.0<0;1,0>:ud   0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r53.1<1>:ud   r52.1<0;1,0>:ud   r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r53     r88:4   0x0            0x0200E584           {A@1,$6}
(W)     addc (1|M0)              r54.0<1>:ud   r53.0<0;1,0>:ud   0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r54.1<1>:ud   r53.1<0;1,0>:ud   r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r54     r92:4   0x0            0x0200E584           {A@1,$7}
(W)     addc (1|M0)              r55.0<1>:ud   r54.0<0;1,0>:ud   0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r55.1<1>:ud   r54.1<0;1,0>:ud   r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r55     r96:4   0x0            0x0200E584           {A@1,$8}
(W)     addc (1|M0)              r56.0<1>:ud   r55.0<0;1,0>:ud   0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r56.1<1>:ud   r55.1<0;1,0>:ud   r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r56     r100:4  0x0            0x0200E584           {A@1,$9}
(W)     addc (1|M0)              r57.0<1>:ud   r56.0<0;1,0>:ud   0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r57.1<1>:ud   r56.1<0;1,0>:ud   r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r57     r104:4  0x0            0x0200E584           {A@1,$10}
(W)     addc (1|M0)              r58.0<1>:ud   r57.0<0;1,0>:ud   0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r58.1<1>:ud   r57.1<0;1,0>:ud   r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r58     r108:4  0x0            0x0200E584           {A@1,$11}
(W)     addc (1|M0)              r59.0<1>:ud   r58.0<0;1,0>:ud   0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r59.1<1>:ud   r58.1<0;1,0>:ud   r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r59     r112:4  0x0            0x0200E584           {A@1,$12}
(W)     addc (1|M0)              r60.0<1>:ud   r59.0<0;1,0>:ud   0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r60.1<1>:ud   r59.1<0;1,0>:ud   r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r60     r116:4  0x0            0x0200E584           {A@1,$13}
(W)     addc (1|M0)              r61.0<1>:ud   r60.0<0;1,0>:ud   0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r61.1<1>:ud   r60.1<0;1,0>:ud   r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r61     r120:4  0x0            0x0200E584           {A@1,$14}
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
