// opcodes_alu: moves, selects, compares, logic, shifts and the remaining arithmetic. Written by hand; rows and CPU
// values in ../tool/alu.cpp.
//   a: r16 x, r17 y, r18 z (shift counts), r20 f, r21 g, r22 h (floats)
//   c: result register r40+slot at byte 32*slot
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
(W)     addc (1|M0)              r6.0<1>:ud    r1.0<0;1,0>:ud    0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r6.1<1>:ud    r1.1<0;1,0>:ud    r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          r20      r6      null:0  0x0            0x0240E580           {A@1,$1}
(W)     sync.allwr null

(W)     mov (8|M0)               r40.0<1>:ud   r16.0<1;1,0>:ud                                          {A@1}
(W)     sel (8|M0) (lt)f0.0      r41.0<1>:d    r16.0<8;8,1>:d    r17.0<8;8,1>:d                         {A@1}
// sel probe: chosen pairs in r20/r21 (set A) and r22/r23 (set B); r42 and r45 = sel.ge of A and B, r43 and r47 = sel.lt
(W)     mov (1|M0)               r20.0<1>:ud   0x7fc00001:ud                                          {A@1}
(W)     mov (1|M0)               r21.0<1>:ud   0x7fc00002:ud                                          {A@1}
(W)     mov (1|M0)               r20.1<1>:ud   0xffc00003:ud                                          {A@1}
(W)     mov (1|M0)               r21.1<1>:ud   0x7fc00004:ud                                          {A@1}
(W)     mov (1|M0)               r20.2<1>:ud   0x7f800005:ud                                          {A@1}
(W)     mov (1|M0)               r21.2<1>:ud   0x7fc00006:ud                                          {A@1}
(W)     mov (1|M0)               r20.3<1>:ud   0x7fc00007:ud                                          {A@1}
(W)     mov (1|M0)               r21.3<1>:ud   0x3f800000:ud                                          {A@1}
(W)     mov (1|M0)               r20.4<1>:ud   0x3f800000:ud                                          {A@1}
(W)     mov (1|M0)               r21.4<1>:ud   0x7fc00008:ud                                          {A@1}
(W)     mov (1|M0)               r20.5<1>:ud   0x80000000:ud                                          {A@1}
(W)     mov (1|M0)               r21.5<1>:ud   0x00000000:ud                                          {A@1}
(W)     mov (1|M0)               r20.6<1>:ud   0x00000000:ud                                          {A@1}
(W)     mov (1|M0)               r21.6<1>:ud   0x80000000:ud                                          {A@1}
(W)     mov (1|M0)               r20.7<1>:ud   0x00000001:ud                                          {A@1}
(W)     mov (1|M0)               r21.7<1>:ud   0x00000002:ud                                          {A@1}
(W)     mov (1|M0)               r22.0<1>:ud   0x7f800009:ud                                          {A@1}
(W)     mov (1|M0)               r23.0<1>:ud   0x7f80000a:ud                                          {A@1}
(W)     mov (1|M0)               r22.1<1>:ud   0x7fc0000b:ud                                          {A@1}
(W)     mov (1|M0)               r23.1<1>:ud   0x7f80000c:ud                                          {A@1}
(W)     mov (1|M0)               r22.2<1>:ud   0x00000002:ud                                          {A@1}
(W)     mov (1|M0)               r23.2<1>:ud   0x00000001:ud                                          {A@1}
(W)     mov (1|M0)               r22.3<1>:ud   0x00000001:ud                                          {A@1}
(W)     mov (1|M0)               r23.3<1>:ud   0x00000000:ud                                          {A@1}
(W)     mov (1|M0)               r22.4<1>:ud   0x00000000:ud                                          {A@1}
(W)     mov (1|M0)               r23.4<1>:ud   0x00000001:ud                                          {A@1}
(W)     mov (1|M0)               r22.5<1>:ud   0x80000001:ud                                          {A@1}
(W)     mov (1|M0)               r23.5<1>:ud   0x00000000:ud                                          {A@1}
(W)     mov (1|M0)               r22.6<1>:ud   0xff800000:ud                                          {A@1}
(W)     mov (1|M0)               r23.6<1>:ud   0x7fc0000d:ud                                          {A@1}
(W)     mov (1|M0)               r22.7<1>:ud   0x7fc0000e:ud                                          {A@1}
(W)     mov (1|M0)               r23.7<1>:ud   0xffc0000f:ud                                          {A@1}
(W)     sel (8|M0) (ge)f0.0      r42.0<1>:f    r20.0<8;8,1>:f    r21.0<8;8,1>:f                         {A@1}
(W)     sel (8|M0) (lt)f0.0      r43.0<1>:f    r20.0<8;8,1>:f    r21.0<8;8,1>:f                         {A@1}
(W)     sel (8|M0) (ge)f0.0      r45.0<1>:f    r22.0<8;8,1>:f    r23.0<8;8,1>:f                         {A@1}
(W)     sel (8|M0) (lt)f0.0      r47.0<1>:f    r22.0<8;8,1>:f    r23.0<8;8,1>:f                         {A@1}
(W)     rnde (8|M0)              r48.0<1>:f    r20.0<1;1,0>:f                                           {A@1}
(W)     mov (8|M0)               r49.0<1>:d    r48.0<1;1,0>:f                                           {A@1}
(W)     not (8|M0)               r50.0<1>:ud   r16.0<8;8,1>:ud                                          {A@1}
(W)     shl (8|M0)               r51.0<1>:ud   r16.0<8;8,1>:ud   r18.0<8;8,1>:ud                        {A@1}
(W)     shr (8|M0)               r52.0<1>:ud   r16.0<8;8,1>:ud   r18.0<8;8,1>:ud                        {A@1}
(W)     asr (8|M0)               r53.0<1>:d    r16.0<8;8,1>:d    r18.0<8;8,1>:ud                        {A@1}
(W)     add (8|M0)               r54.0<1>:d    r16.0<8;8,1>:d    r17.0<8;8,1>:d                         {A@1}
(W)     add (8|M0)               (sat)r55.0<1>:d r16.0<8;8,1>:d  r17.0<8;8,1>:d                         {A@1}
(W)     mul (8|M0)               r56.0<1>:d    r16.0<8;8,1>:d    r17.0<16;8,2>:w                        {A@1}

(W)     send.ugm (1|M0)          null     r3      r40:4   0x0            0x0200E584           {A@1,$0}
(W)     addc (1|M0)              r8.0<1>:ud    r3.0<0;1,0>:ud    0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r8.1<1>:ud    r3.1<0;1,0>:ud    r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r8      r44:4   0x0            0x0200E584           {A@1,$1}
(W)     addc (1|M0)              r9.0<1>:ud    r8.0<0;1,0>:ud    0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r9.1<1>:ud    r8.1<0;1,0>:ud    r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r9      r48:4   0x0            0x0200E584           {A@1,$2}
(W)     addc (1|M0)              r10.0<1>:ud   r9.0<0;1,0>:ud    0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r10.1<1>:ud   r9.1<0;1,0>:ud    r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r52:4   0x0            0x0200E584           {A@1,$3}
(W)     addc (1|M0)              r11.0<1>:ud   r10.0<0;1,0>:ud   0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r11.1<1>:ud   r10.1<0;1,0>:ud   r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r11     r56:4   0x0            0x0200E584           {A@1,$4}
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
