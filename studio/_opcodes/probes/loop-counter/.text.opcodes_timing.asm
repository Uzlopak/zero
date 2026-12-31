// opcodes_timing, probe: does the register of a loop counter or bound cost a mad chain clocks on the Arc 140T? (Intel's compiler
// pull request 495 says it does on Xe2.) Each slot times 16384 turns of a loop of dependent mads, r54 = r16 + r54 * r19.3<0>,
// with the three operands on three bank groups and of mixed parity: r16 (group 8, even), r54 (group 11, even), r19 (group 9, odd).
// Only the register of the counter or of the bound differs between slots. Written by hand.
//   Slot 0 empty. 1..8: two mads a turn, counter in r60, r61, r48, r17, r51, r18, r22, r23. 9..16: the same with eight mads.
//   17..22: two mads, counter r60, bound in r62, r63, r48, r17, r51, r18 instead of an immediate.
//   Controls, with a bank collision inside the mad (src2 r48 on r16's group): 23 is 9 with it; 24 and 25 are eight independent
//   sums without and with it. 26..32 unused (read as 0).
//   c: 64 words a thread (thread = group * 128 + thread in group), the clocks of slot s in word s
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
(W)     mov (2|M0)               r3.0<1>:ud    r5.2<1;1,0>:ud                        {A@1}
// r85 = the barrier's header: every loop starts with all threads of the group (one Xe core) together.
(W)     mov (8|M0)               r85.0<1>:ud   0x0:ud                                {A@1}
(W)     mov (2|M0)               r85.10<1>:ub  r127.11<0;1,0>:ub                     {A@1}
// The operands: r16 = 1.5, r19 = 0.25. The words of unused slots read as one tick.
(W)     mov (8|M0)               r16.0<1>:f    1.5:f                                 {A@1}
(W)     mov (8|M0)               r19.0<1>:f    0.25:f                                {A@1}
(W)     mov (8|M0)               r112.0<1>:d   0x1:d                                 {A@1}
(W)     mov (8|M0)               r113.0<1>:d   0x1:d                                 {A@1}
(W)     mov (8|M0)               r114.0<1>:d   0x1:d                                 {A@1}

// slot 0: the empty loop
(W)     sync.allwr null
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r30.0<1>:ud   0x0:ud                                {A@1}
L1000:
(W)     add (1|M0)               r30.0<1>:ud   r30.0<0;1,0>:ud   0x1:uw              {A@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r30.0<0;1,0>:ud   0x4000:uw           {A@1}
(W&f1.0) while (1|M0)                          L1000
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r110.0<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// slot 1: 2 mads, counter r60 (far from the operands, even)
(W)     sync.allwr null
(W)     mov (8|M0)               r54.0<1>:f    r16.0<1;1,0>:f                        {A@1}
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r60.0<1>:ud   0x0:ud                                {A@1}
(W)     sync.nop null                                                                {A@1}
L1001:
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     add (1|M0)               r60.0<1>:ud   r60.0<0;1,0>:ud   0x1:uw              {I@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r60.0<0;1,0>:ud   0x4000:uw           {I@1}
(W&f1.0) while (1|M0)                          L1001
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r110.1<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// slot 2: 2 mads, counter r61 (far, odd)
(W)     sync.allwr null
(W)     mov (8|M0)               r54.0<1>:f    r16.0<1;1,0>:f                        {A@1}
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r61.0<1>:ud   0x0:ud                                {A@1}
(W)     sync.nop null                                                                {A@1}
L1002:
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     add (1|M0)               r61.0<1>:ud   r61.0<0;1,0>:ud   0x1:uw              {I@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r61.0<0;1,0>:ud   0x4000:uw           {I@1}
(W&f1.0) while (1|M0)                          L1002
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r110.2<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// slot 3: 2 mads, counter r48 (r16's group, r16's parity)
(W)     sync.allwr null
(W)     mov (8|M0)               r54.0<1>:f    r16.0<1;1,0>:f                        {A@1}
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r48.0<1>:ud   0x0:ud                                {A@1}
(W)     sync.nop null                                                                {A@1}
L1003:
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     add (1|M0)               r48.0<1>:ud   r48.0<0;1,0>:ud   0x1:uw              {I@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r48.0<0;1,0>:ud   0x4000:uw           {I@1}
(W&f1.0) while (1|M0)                          L1003
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r110.3<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// slot 4: 2 mads, counter r17 (r16's group, the other parity)
(W)     sync.allwr null
(W)     mov (8|M0)               r54.0<1>:f    r16.0<1;1,0>:f                        {A@1}
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r17.0<1>:ud   0x0:ud                                {A@1}
(W)     sync.nop null                                                                {A@1}
L1004:
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     add (1|M0)               r17.0<1>:ud   r17.0<0;1,0>:ud   0x1:uw              {I@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r17.0<0;1,0>:ud   0x4000:uw           {I@1}
(W&f1.0) while (1|M0)                          L1004
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r110.4<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// slot 5: 2 mads, counter r51 (r19's group, r19's parity)
(W)     sync.allwr null
(W)     mov (8|M0)               r54.0<1>:f    r16.0<1;1,0>:f                        {A@1}
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r51.0<1>:ud   0x0:ud                                {A@1}
(W)     sync.nop null                                                                {A@1}
L1005:
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     add (1|M0)               r51.0<1>:ud   r51.0<0;1,0>:ud   0x1:uw              {I@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r51.0<0;1,0>:ud   0x4000:uw           {I@1}
(W&f1.0) while (1|M0)                          L1005
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r110.5<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// slot 6: 2 mads, counter r18 (r19's group, the other parity)
(W)     sync.allwr null
(W)     mov (8|M0)               r54.0<1>:f    r16.0<1;1,0>:f                        {A@1}
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r18.0<1>:ud   0x0:ud                                {A@1}
(W)     sync.nop null                                                                {A@1}
L1006:
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     add (1|M0)               r18.0<1>:ud   r18.0<0;1,0>:ud   0x1:uw              {I@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r18.0<0;1,0>:ud   0x4000:uw           {I@1}
(W&f1.0) while (1|M0)                          L1006
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r110.6<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// slot 7: 2 mads, counter r22 (r54's group, r54's parity)
(W)     sync.allwr null
(W)     mov (8|M0)               r54.0<1>:f    r16.0<1;1,0>:f                        {A@1}
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r22.0<1>:ud   0x0:ud                                {A@1}
(W)     sync.nop null                                                                {A@1}
L1007:
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     add (1|M0)               r22.0<1>:ud   r22.0<0;1,0>:ud   0x1:uw              {I@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r22.0<0;1,0>:ud   0x4000:uw           {I@1}
(W&f1.0) while (1|M0)                          L1007
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r110.7<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// slot 8: 2 mads, counter r23 (r54's group, the other parity)
(W)     sync.allwr null
(W)     mov (8|M0)               r54.0<1>:f    r16.0<1;1,0>:f                        {A@1}
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r23.0<1>:ud   0x0:ud                                {A@1}
(W)     sync.nop null                                                                {A@1}
L1008:
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     add (1|M0)               r23.0<1>:ud   r23.0<0;1,0>:ud   0x1:uw              {I@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r23.0<0;1,0>:ud   0x4000:uw           {I@1}
(W&f1.0) while (1|M0)                          L1008
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r111.0<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// slot 9: 8 mads, counter r60
(W)     sync.allwr null
(W)     mov (8|M0)               r54.0<1>:f    r16.0<1;1,0>:f                        {A@1}
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r60.0<1>:ud   0x0:ud                                {A@1}
(W)     sync.nop null                                                                {A@1}
L1009:
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     add (1|M0)               r60.0<1>:ud   r60.0<0;1,0>:ud   0x1:uw              {I@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r60.0<0;1,0>:ud   0x4000:uw           {I@1}
(W&f1.0) while (1|M0)                          L1009
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r111.1<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// slot 10: 8 mads, counter r61
(W)     sync.allwr null
(W)     mov (8|M0)               r54.0<1>:f    r16.0<1;1,0>:f                        {A@1}
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r61.0<1>:ud   0x0:ud                                {A@1}
(W)     sync.nop null                                                                {A@1}
L1010:
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     add (1|M0)               r61.0<1>:ud   r61.0<0;1,0>:ud   0x1:uw              {I@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r61.0<0;1,0>:ud   0x4000:uw           {I@1}
(W&f1.0) while (1|M0)                          L1010
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r111.2<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// slot 11: 8 mads, counter r48
(W)     sync.allwr null
(W)     mov (8|M0)               r54.0<1>:f    r16.0<1;1,0>:f                        {A@1}
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r48.0<1>:ud   0x0:ud                                {A@1}
(W)     sync.nop null                                                                {A@1}
L1011:
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     add (1|M0)               r48.0<1>:ud   r48.0<0;1,0>:ud   0x1:uw              {I@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r48.0<0;1,0>:ud   0x4000:uw           {I@1}
(W&f1.0) while (1|M0)                          L1011
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r111.3<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// slot 12: 8 mads, counter r17
(W)     sync.allwr null
(W)     mov (8|M0)               r54.0<1>:f    r16.0<1;1,0>:f                        {A@1}
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r17.0<1>:ud   0x0:ud                                {A@1}
(W)     sync.nop null                                                                {A@1}
L1012:
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     add (1|M0)               r17.0<1>:ud   r17.0<0;1,0>:ud   0x1:uw              {I@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r17.0<0;1,0>:ud   0x4000:uw           {I@1}
(W&f1.0) while (1|M0)                          L1012
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r111.4<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// slot 13: 8 mads, counter r51
(W)     sync.allwr null
(W)     mov (8|M0)               r54.0<1>:f    r16.0<1;1,0>:f                        {A@1}
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r51.0<1>:ud   0x0:ud                                {A@1}
(W)     sync.nop null                                                                {A@1}
L1013:
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     add (1|M0)               r51.0<1>:ud   r51.0<0;1,0>:ud   0x1:uw              {I@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r51.0<0;1,0>:ud   0x4000:uw           {I@1}
(W&f1.0) while (1|M0)                          L1013
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r111.5<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// slot 14: 8 mads, counter r18
(W)     sync.allwr null
(W)     mov (8|M0)               r54.0<1>:f    r16.0<1;1,0>:f                        {A@1}
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r18.0<1>:ud   0x0:ud                                {A@1}
(W)     sync.nop null                                                                {A@1}
L1014:
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     add (1|M0)               r18.0<1>:ud   r18.0<0;1,0>:ud   0x1:uw              {I@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r18.0<0;1,0>:ud   0x4000:uw           {I@1}
(W&f1.0) while (1|M0)                          L1014
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r111.6<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// slot 15: 8 mads, counter r22
(W)     sync.allwr null
(W)     mov (8|M0)               r54.0<1>:f    r16.0<1;1,0>:f                        {A@1}
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r22.0<1>:ud   0x0:ud                                {A@1}
(W)     sync.nop null                                                                {A@1}
L1015:
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     add (1|M0)               r22.0<1>:ud   r22.0<0;1,0>:ud   0x1:uw              {I@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r22.0<0;1,0>:ud   0x4000:uw           {I@1}
(W&f1.0) while (1|M0)                          L1015
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r111.7<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// slot 16: 8 mads, counter r23
(W)     sync.allwr null
(W)     mov (8|M0)               r54.0<1>:f    r16.0<1;1,0>:f                        {A@1}
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r23.0<1>:ud   0x0:ud                                {A@1}
(W)     sync.nop null                                                                {A@1}
L1016:
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     add (1|M0)               r23.0<1>:ud   r23.0<0;1,0>:ud   0x1:uw              {I@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r23.0<0;1,0>:ud   0x4000:uw           {I@1}
(W&f1.0) while (1|M0)                          L1016
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r112.0<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// slot 17: 2 mads, counter r60, bound in r62 (far, odd group 15, even)
(W)     sync.allwr null
(W)     mov (8|M0)               r54.0<1>:f    r16.0<1;1,0>:f                        {A@1}
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r62.0<1>:ud   0x4000:ud                             {A@1}
(W)     mov (1|M0)               r60.0<1>:ud   0x0:ud                                {A@1}
(W)     sync.nop null                                                                {A@1}
L1017:
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     add (1|M0)               r60.0<1>:ud   r60.0<0;1,0>:ud   0x1:uw              {I@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r60.0<0;1,0>:ud   r62.0<0;1,0>:ud     {I@1}
(W&f1.0) while (1|M0)                          L1017
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r112.1<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// slot 18: bound r63 (far, odd)
(W)     sync.allwr null
(W)     mov (8|M0)               r54.0<1>:f    r16.0<1;1,0>:f                        {A@1}
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r63.0<1>:ud   0x4000:ud                             {A@1}
(W)     mov (1|M0)               r60.0<1>:ud   0x0:ud                                {A@1}
(W)     sync.nop null                                                                {A@1}
L1018:
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     add (1|M0)               r60.0<1>:ud   r60.0<0;1,0>:ud   0x1:uw              {I@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r60.0<0;1,0>:ud   r63.0<0;1,0>:ud     {I@1}
(W&f1.0) while (1|M0)                          L1018
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r112.2<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// slot 19: bound r48 (r16's group, r16's parity)
(W)     sync.allwr null
(W)     mov (8|M0)               r54.0<1>:f    r16.0<1;1,0>:f                        {A@1}
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r48.0<1>:ud   0x4000:ud                             {A@1}
(W)     mov (1|M0)               r60.0<1>:ud   0x0:ud                                {A@1}
(W)     sync.nop null                                                                {A@1}
L1019:
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     add (1|M0)               r60.0<1>:ud   r60.0<0;1,0>:ud   0x1:uw              {I@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r60.0<0;1,0>:ud   r48.0<0;1,0>:ud     {I@1}
(W&f1.0) while (1|M0)                          L1019
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r112.3<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// slot 20: bound r17 (r16's group, the other parity)
(W)     sync.allwr null
(W)     mov (8|M0)               r54.0<1>:f    r16.0<1;1,0>:f                        {A@1}
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r17.0<1>:ud   0x4000:ud                             {A@1}
(W)     mov (1|M0)               r60.0<1>:ud   0x0:ud                                {A@1}
(W)     sync.nop null                                                                {A@1}
L1020:
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     add (1|M0)               r60.0<1>:ud   r60.0<0;1,0>:ud   0x1:uw              {I@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r60.0<0;1,0>:ud   r17.0<0;1,0>:ud     {I@1}
(W&f1.0) while (1|M0)                          L1020
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r112.4<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// slot 21: bound r51 (r19's group, r19's parity)
(W)     sync.allwr null
(W)     mov (8|M0)               r54.0<1>:f    r16.0<1;1,0>:f                        {A@1}
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r51.0<1>:ud   0x4000:ud                             {A@1}
(W)     mov (1|M0)               r60.0<1>:ud   0x0:ud                                {A@1}
(W)     sync.nop null                                                                {A@1}
L1021:
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     add (1|M0)               r60.0<1>:ud   r60.0<0;1,0>:ud   0x1:uw              {I@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r60.0<0;1,0>:ud   r51.0<0;1,0>:ud     {I@1}
(W&f1.0) while (1|M0)                          L1021
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r112.5<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// slot 22: bound r18 (r19's group, the other parity)
(W)     sync.allwr null
(W)     mov (8|M0)               r54.0<1>:f    r16.0<1;1,0>:f                        {A@1}
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r18.0<1>:ud   0x4000:ud                             {A@1}
(W)     mov (1|M0)               r60.0<1>:ud   0x0:ud                                {A@1}
(W)     sync.nop null                                                                {A@1}
L1022:
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@1}
(W)     add (1|M0)               r60.0<1>:ud   r60.0<0;1,0>:ud   0x1:uw              {I@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r60.0<0;1,0>:ud   r18.0<0;1,0>:ud     {I@1}
(W&f1.0) while (1|M0)                          L1022
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r112.6<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// slot 23: control, 8 mads in one chain with a collision: src2 r48 (0.25) is on r16's group
(W)     sync.allwr null
(W)     mov (8|M0)               r54.0<1>:f    r16.0<1;1,0>:f                        {A@1}
(W)     mov (8|M0)               r48.0<1>:f    0.25:f                                {A@1}
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r60.0<1>:ud   0x0:ud                                {A@1}
(W)     sync.nop null                                                                {A@1}
L1023:
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r48.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r48.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r48.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r48.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r48.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r48.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r48.0<0>:f    {F@1}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r48.0<0>:f    {F@1}
(W)     add (1|M0)               r60.0<1>:ud   r60.0<0;1,0>:ud   0x1:uw              {I@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r60.0<0;1,0>:ud   0x4000:uw           {I@1}
(W&f1.0) while (1|M0)                          L1023
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r112.7<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// slot 24: control, 8 independent sums r52..r59, no collision, counter r64
(W)     sync.allwr null
(W)     mov (16|M0)              r52.0<1>:f    1.5:f                                 {A@1}
(W)     mov (16|M0)              r54.0<1>:f    1.5:f                                 {A@1}
(W)     mov (16|M0)              r56.0<1>:f    1.5:f                                 {A@1}
(W)     mov (16|M0)              r58.0<1>:f    1.5:f                                 {A@1}
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r64.0<1>:ud   0x0:ud                                {A@1}
(W)     sync.nop null                                                                {A@1}
L1024:
(W)     mad (8|M0)               r52.0<1>:f    r16.0<1;0>:f      r52.0<1;0>:f      r19.0<0>:f    {F@7}
(W)     mad (8|M0)               r53.0<1>:f    r16.0<1;0>:f      r53.0<1;0>:f      r19.0<0>:f    {F@7}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r19.0<0>:f    {F@7}
(W)     mad (8|M0)               r55.0<1>:f    r16.0<1;0>:f      r55.0<1;0>:f      r19.0<0>:f    {F@7}
(W)     mad (8|M0)               r56.0<1>:f    r16.0<1;0>:f      r56.0<1;0>:f      r19.0<0>:f    {F@7}
(W)     mad (8|M0)               r57.0<1>:f    r16.0<1;0>:f      r57.0<1;0>:f      r19.0<0>:f    {F@7}
(W)     mad (8|M0)               r58.0<1>:f    r16.0<1;0>:f      r58.0<1;0>:f      r19.0<0>:f    {F@7}
(W)     mad (8|M0)               r59.0<1>:f    r16.0<1;0>:f      r59.0<1;0>:f      r19.0<0>:f    {F@7}
(W)     add (1|M0)               r64.0<1>:ud   r64.0<0;1,0>:ud   0x1:uw              {I@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r64.0<0;1,0>:ud   0x4000:uw           {I@1}
(W&f1.0) while (1|M0)                          L1024
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r113.0<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// slot 25: control, the same with a collision (src2 r48 on r16's group)
(W)     sync.allwr null
(W)     mov (16|M0)              r52.0<1>:f    1.5:f                                 {A@1}
(W)     mov (16|M0)              r54.0<1>:f    1.5:f                                 {A@1}
(W)     mov (16|M0)              r56.0<1>:f    1.5:f                                 {A@1}
(W)     mov (16|M0)              r58.0<1>:f    1.5:f                                 {A@1}
(W)     mov (8|M0)               r48.0<1>:f    0.25:f                                {A@1}
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r64.0<1>:ud   0x0:ud                                {A@1}
(W)     sync.nop null                                                                {A@1}
L1025:
(W)     mad (8|M0)               r52.0<1>:f    r16.0<1;0>:f      r52.0<1;0>:f      r48.0<0>:f    {F@7}
(W)     mad (8|M0)               r53.0<1>:f    r16.0<1;0>:f      r53.0<1;0>:f      r48.0<0>:f    {F@7}
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r54.0<1;0>:f      r48.0<0>:f    {F@7}
(W)     mad (8|M0)               r55.0<1>:f    r16.0<1;0>:f      r55.0<1;0>:f      r48.0<0>:f    {F@7}
(W)     mad (8|M0)               r56.0<1>:f    r16.0<1;0>:f      r56.0<1;0>:f      r48.0<0>:f    {F@7}
(W)     mad (8|M0)               r57.0<1>:f    r16.0<1;0>:f      r57.0<1;0>:f      r48.0<0>:f    {F@7}
(W)     mad (8|M0)               r58.0<1>:f    r16.0<1;0>:f      r58.0<1;0>:f      r48.0<0>:f    {F@7}
(W)     mad (8|M0)               r59.0<1>:f    r16.0<1;0>:f      r59.0<1;0>:f      r48.0<0>:f    {F@7}
(W)     add (1|M0)               r64.0<1>:ud   r64.0<0;1,0>:ud   0x1:uw              {I@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r64.0<0;1,0>:ud   0x4000:uw           {I@1}
(W&f1.0) while (1|M0)                          L1025
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r113.1<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// The thread's 64 words at c + 256 (group * 128 + thread).
(W)     shl (1|M0)               r120.0<1>:ud  r0.1<0;1,0>:ud    0x7:uw              {A@1}
(W)     and (1|M0)               r121.0<1>:ud  r0.2<0;1,0>:ud    0xFF:ud             {A@1}
(W)     add (1|M0)               r120.0<1>:ud  r120.0<0;1,0>:ud  r121.0<0;1,0>:ud    {A@1}
(W)     shl (1|M0)               r120.0<1>:ud  r120.0<0;1,0>:ud  0x8:uw              {A@1}
(W)     addc (1|M0)              r91.0<1>:ud   r3.0<0;1,0>:ud    r120.0<0;1,0>:ud    {AccWrEn,A@1}
(W)     mov (1|M0)               r92.0<1>:ud   acc0.0<0;1,0>:ud                      {A@1}
(W)     add (1|M0)               r91.1<1>:ud   r3.1<0;1,0>:ud    r92.0<0;1,0>:ud     {A@1}
(W)     add (1|M0)               r93.0<1>:ud   r91.0<0;1,0>:ud   0x80:uw             {A@1}
(W)     mov (1|M0)               r93.1<1>:ud   r91.1<0;1,0>:ud                       {A@1}
(W)     sync.nop null                                                                {A@1}
(W)     send.ugm (1|M0)          null     r91     r110:4  0x0            0x0200E584           {$8}
(W)     send.ugm (1|M0)          null     r93     r114:1  0x0            0x0200C584           {$9}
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
