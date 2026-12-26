// opcodes_types: BF16 and FP16 conversions, and mad with a 16-bit float in each operand position. One instruction a
// form, each into its own result register. Written by hand; the rows and their CPU values are in ../tool/types.cpp.
//   a: r16 x, r17 y, r18 values to round, r19 range ends (f32); r20 bf16, r21 fp16 (16 whole numbers each);
//      r22 bf16, r23 fp16 special bit patterns; r24 denormal-range f32
//   c: result register r40+slot at byte 32*slot
// mad dst src0 src1 src2 is src0 + src1 * src2.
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

// r1 = address of a, r3 = of c (lo, hi), r127 = thread header for the end message.
(W)     sync.allwr null
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (8|M0)               r127.0<1>:ud  r0.0<1;1,0>:ud                        {A@1}
(W)     mov (2|M0)               r1.0<1>:ud    r4.6<1;1,0>:ud
(W)     mov (2|M0)               r3.0<1>:ud    r5.2<1;1,0>:ud

// a: 3 blocks of 128 bytes into r16..r27.
(W)     send.ugm (1|M0)          r16      r1      null:0  0x0            0x0240E580           {A@1,$0}
(W)     addc (1|M0)              r6.0<1>:ud    r1.0<0;1,0>:ud    0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r6.1<1>:ud    r1.1<0;1,0>:ud    r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          r20      r6      null:0  0x0            0x0240E580           {A@1,$1}
(W)     addc (1|M0)              r8.0<1>:ud    r6.0<0;1,0>:ud    0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r8.1<1>:ud    r6.1<0;1,0>:ud    r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          r24      r8      null:0  0x0            0x0240E580           {A@1,$2}
(W)     sync.allwr null

// The unpacked results fill every other half; the rest must be zero.
(W)     mov (8|M0)               r50.0<1>:ud   0x0:ud                                {A@1}
(W)     mov (8|M0)               r62.0<1>:ud   0x0:ud                                {A@1}

// slots 0-10: bf16.
(W)     mov (8|M0)               r40.0<1>:f    r20.0<1;1,0>:bf                       {A@1}
(W)     mov (8|M0)               r41.0<1>:f    r20.8<1;1,0>:bf                       {A@1}
(W)     mov (16|M0)              r42.0<1>:f    r20.0<1;1,0>:bf                       {A@1}
(W)     mov (8|M0)               r44.0<1>:f    r20.0<2;1,0>:bf                       {A@1}
(W)     mov (8|M0)               r45.0<1>:f    r22.0<1;1,0>:bf                       {A@1}
(W)     mov (8|M0)               r46.0<1>:bf   r18.0<1;1,0>:f                        {A@1}
(W)     mov (8|M0)               r47.0<1>:bf   r19.0<1;1,0>:f                        {A@1}
(W)     mov (8|M0)               r48.0<1>:bf   r24.0<1;1,0>:f                        {A@1}
(W)     mov (16|M0)              r49.0<1>:bf   r16.0<1;1,0>:f                        {A@1}
(W)     mov (8|M0)               r50.0<2>:bf   r18.0<1;1,0>:f                        {A@1}

// slots 12-22: fp16.
(W)     mov (8|M0)               r52.0<1>:f    r21.0<1;1,0>:hf                       {A@1}
(W)     mov (8|M0)               r53.0<1>:f    r21.8<1;1,0>:hf                       {A@1}
(W)     mov (16|M0)              r54.0<1>:f    r21.0<1;1,0>:hf                       {A@1}
(W)     mov (8|M0)               r56.0<1>:f    r21.0<2;1,0>:hf                       {A@1}
(W)     mov (8|M0)               r57.0<1>:f    r23.0<1;1,0>:hf                       {A@1}
(W)     mov (8|M0)               r58.0<1>:hf   r18.0<1;1,0>:f                        {A@1}
(W)     mov (8|M0)               r59.0<1>:hf   r19.0<1;1,0>:f                        {A@1}
(W)     mov (8|M0)               r60.0<1>:hf   r24.0<1;1,0>:f                        {A@1}
(W)     mov (16|M0)              r61.0<1>:hf   r16.0<1;1,0>:f                        {A@1}
(W)     mov (8|M0)               r62.0<2>:hf   r18.0<1;1,0>:f                        {A@1}

// slots 23-32: mad with bf16.
(W)     mad (8|M0)               r63.0<1>:f    r20.0<1;0>:bf     r16.0<1;0>:f      r17.0<1>:f           {A@1}
(W)     mad (8|M0)               r64.0<1>:f    r16.0<1;0>:f      r20.0<1;0>:bf     r17.0<1>:f           {A@1}
(W)     mad (8|M0)               r65.0<1>:f    r16.0<1;0>:f      r17.0<1;0>:f      r20.0<1>:bf          {A@1}
(W)     mad (8|M0)               r66.0<1>:f    r16.0<1;0>:f      r17.0<1;0>:f      r20.0<2>:bf          {A@1}
(W)     mad (8|M0)               r67.0<1>:f    r16.0<1;0>:f      r20.8<1;0>:bf     r17.0<1>:f           {A@1}
(W)     mad (8|M0)               r68.0<1>:f    r16.0<1;0>:f      r20.0<1;0>:bf     r20.8<1>:bf          {A@1}
(W)     mad (8|M0)               r69.0<1>:f    r20.0<1;0>:bf     r20.8<1;0>:bf     r20.0<1>:bf          {A@1}
(W)     mad (16|M0)              r70.0<1>:f    r16.0<1;0>:f      r20.0<1;0>:bf     r16.0<1>:f           {A@1}
(W)     mad (8|M0)               r72.0<1>:bf   r16.0<1;0>:f      r17.0<1;0>:f      r16.0<1>:f           {A@1}

// slots 33-36: mad with fp16.
(W)     mad (8|M0)               r73.0<1>:f    r21.0<1;0>:hf     r16.0<1;0>:f      r17.0<1>:f           {A@1}
(W)     mad (8|M0)               r74.0<1>:f    r16.0<1;0>:f      r21.0<1;0>:hf     r17.0<1>:f           {A@1}
(W)     mad (8|M0)               r75.0<1>:f    r16.0<1;0>:f      r17.0<1;0>:f      r21.0<1>:hf          {A@1}
(W)     mad (8|M0)               r76.0<1>:hf   r16.0<1;0>:f      r17.0<1;0>:f      r16.0<1>:f           {A@1}

// Results, 10 messages of 4 registers. r3 walks through c.
(W)     send.ugm (1|M0)          null     r3      r40:4   0x0            0x0200E584           {A@1,$0}
(W)     addc (1|M0)              r6.0<1>:ud    r3.0<0;1,0>:ud    0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r6.1<1>:ud    r3.1<0;1,0>:ud    r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r6      r44:4   0x0            0x0200E584           {A@1,$1}
(W)     addc (1|M0)              r8.0<1>:ud    r6.0<0;1,0>:ud    0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r8.1<1>:ud    r6.1<0;1,0>:ud    r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r8      r48:4   0x0            0x0200E584           {A@1,$2}
(W)     addc (1|M0)              r9.0<1>:ud    r8.0<0;1,0>:ud    0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r9.1<1>:ud    r8.1<0;1,0>:ud    r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r9      r52:4   0x0            0x0200E584           {A@1,$3}
(W)     addc (1|M0)              r10.0<1>:ud   r9.0<0;1,0>:ud    0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r10.1<1>:ud   r9.1<0;1,0>:ud    r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r56:4   0x0            0x0200E584           {A@1,$4}
(W)     addc (1|M0)              r11.0<1>:ud   r10.0<0;1,0>:ud   0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r11.1<1>:ud   r10.1<0;1,0>:ud   r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r11     r60:4   0x0            0x0200E584           {A@1,$5}
(W)     addc (1|M0)              r12.0<1>:ud   r11.0<0;1,0>:ud   0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r12.1<1>:ud   r11.1<0;1,0>:ud   r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r12     r64:4   0x0            0x0200E584           {A@1,$6}
(W)     addc (1|M0)              r13.0<1>:ud   r12.0<0;1,0>:ud   0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r13.1<1>:ud   r12.1<0;1,0>:ud   r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r13     r68:4   0x0            0x0200E584           {A@1,$7}
(W)     addc (1|M0)              r14.0<1>:ud   r13.0<0;1,0>:ud   0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r14.1<1>:ud   r13.1<0;1,0>:ud   r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r14     r72:4   0x0            0x0200E584           {A@1,$8}
(W)     addc (1|M0)              r15.0<1>:ud   r14.0<0;1,0>:ud   0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r15.1<1>:ud   r14.1<0;1,0>:ud   r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r15     r76:4   0x0            0x0200E584           {A@1,$9}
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
