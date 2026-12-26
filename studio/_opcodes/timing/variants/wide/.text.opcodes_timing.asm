// Variant wide: every loop body twice, sixteen instructions a turn; the difference to the base is the instructions alone.
// opcodes_timing: how many clocks an instruction takes. Each thread times 16384 turns of a loop of eight on tm0.
// Slot 0 is the empty loop, slots 1..16 eight independent instructions (r50..r57, fixed sources), slots 17..32 eight
// that each wait for the one before. Written by hand; ../tool/timing.hpp and timing_main.cpp.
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
// The operands: r16 = 1.5, r17 = r18 = 1.0, r19 = 0.25, r20 = BF16 1.0, r21..r23 = 3, 5, 7.
(W)     mov (8|M0)               r16.0<1>:f    1.5:f                                 {A@1}
(W)     mov (8|M0)               r17.0<1>:f    1.0:f                                 {A@1}
(W)     mov (8|M0)               r18.0<1>:f    1.0:f                                 {A@1}
(W)     mov (8|M0)               r19.0<1>:f    0.25:f                                {A@1}
(W)     mov (16|M0)              r20.0<1>:uw   0x3F80:uw                             {A@1}
(W)     mov (8|M0)               r21.0<1>:d    0x3:d                                 {A@1}
(W)     mov (8|M0)               r22.0<1>:d    0x5:d                                 {A@1}
(W)     mov (8|M0)               r23.0<1>:d    0x7:d                                 {A@1}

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

// slot 1: add:f, independent
(W)     sync.allwr null
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r30.0<1>:ud   0x0:ud                                {A@1}
L1001:
(W)     add (8|M0)               r50.0<1>:f    r16.0<1;1,0>:f    r17.0<1;1,0>:f
(W)     add (8|M0)               r51.0<1>:f    r16.0<1;1,0>:f    r17.0<1;1,0>:f
(W)     add (8|M0)               r52.0<1>:f    r16.0<1;1,0>:f    r17.0<1;1,0>:f
(W)     add (8|M0)               r53.0<1>:f    r16.0<1;1,0>:f    r17.0<1;1,0>:f
(W)     add (8|M0)               r54.0<1>:f    r16.0<1;1,0>:f    r17.0<1;1,0>:f
(W)     add (8|M0)               r55.0<1>:f    r16.0<1;1,0>:f    r17.0<1;1,0>:f
(W)     add (8|M0)               r56.0<1>:f    r16.0<1;1,0>:f    r17.0<1;1,0>:f
(W)     add (8|M0)               r57.0<1>:f    r16.0<1;1,0>:f    r17.0<1;1,0>:f
(W)     add (8|M0)               r50.0<1>:f    r16.0<1;1,0>:f    r17.0<1;1,0>:f
(W)     add (8|M0)               r51.0<1>:f    r16.0<1;1,0>:f    r17.0<1;1,0>:f
(W)     add (8|M0)               r52.0<1>:f    r16.0<1;1,0>:f    r17.0<1;1,0>:f
(W)     add (8|M0)               r53.0<1>:f    r16.0<1;1,0>:f    r17.0<1;1,0>:f
(W)     add (8|M0)               r54.0<1>:f    r16.0<1;1,0>:f    r17.0<1;1,0>:f
(W)     add (8|M0)               r55.0<1>:f    r16.0<1;1,0>:f    r17.0<1;1,0>:f
(W)     add (8|M0)               r56.0<1>:f    r16.0<1;1,0>:f    r17.0<1;1,0>:f
(W)     add (8|M0)               r57.0<1>:f    r16.0<1;1,0>:f    r17.0<1;1,0>:f
(W)     add (1|M0)               r30.0<1>:ud   r30.0<0;1,0>:ud   0x1:uw              {A@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r30.0<0;1,0>:ud   0x4000:uw           {A@1}
(W&f1.0) while (1|M0)                          L1001
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r110.1<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// slot 2: mul:f, independent
(W)     sync.allwr null
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r30.0<1>:ud   0x0:ud                                {A@1}
L1002:
(W)     mul (8|M0)               r50.0<1>:f    r16.0<1;1,0>:f    r17.0<1;1,0>:f
(W)     mul (8|M0)               r51.0<1>:f    r16.0<1;1,0>:f    r17.0<1;1,0>:f
(W)     mul (8|M0)               r52.0<1>:f    r16.0<1;1,0>:f    r17.0<1;1,0>:f
(W)     mul (8|M0)               r53.0<1>:f    r16.0<1;1,0>:f    r17.0<1;1,0>:f
(W)     mul (8|M0)               r54.0<1>:f    r16.0<1;1,0>:f    r17.0<1;1,0>:f
(W)     mul (8|M0)               r55.0<1>:f    r16.0<1;1,0>:f    r17.0<1;1,0>:f
(W)     mul (8|M0)               r56.0<1>:f    r16.0<1;1,0>:f    r17.0<1;1,0>:f
(W)     mul (8|M0)               r57.0<1>:f    r16.0<1;1,0>:f    r17.0<1;1,0>:f
(W)     mul (8|M0)               r50.0<1>:f    r16.0<1;1,0>:f    r17.0<1;1,0>:f
(W)     mul (8|M0)               r51.0<1>:f    r16.0<1;1,0>:f    r17.0<1;1,0>:f
(W)     mul (8|M0)               r52.0<1>:f    r16.0<1;1,0>:f    r17.0<1;1,0>:f
(W)     mul (8|M0)               r53.0<1>:f    r16.0<1;1,0>:f    r17.0<1;1,0>:f
(W)     mul (8|M0)               r54.0<1>:f    r16.0<1;1,0>:f    r17.0<1;1,0>:f
(W)     mul (8|M0)               r55.0<1>:f    r16.0<1;1,0>:f    r17.0<1;1,0>:f
(W)     mul (8|M0)               r56.0<1>:f    r16.0<1;1,0>:f    r17.0<1;1,0>:f
(W)     mul (8|M0)               r57.0<1>:f    r16.0<1;1,0>:f    r17.0<1;1,0>:f
(W)     add (1|M0)               r30.0<1>:ud   r30.0<0;1,0>:ud   0x1:uw              {A@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r30.0<0;1,0>:ud   0x4000:uw           {A@1}
(W&f1.0) while (1|M0)                          L1002
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r110.2<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// slot 3: mad:f, independent
(W)     sync.allwr null
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r30.0<1>:ud   0x0:ud                                {A@1}
L1003:
(W)     mad (8|M0)               r50.0<1>:f    r16.0<1;0>:f      r19.0<1;0>:f      r18.0<1>:f
(W)     mad (8|M0)               r51.0<1>:f    r16.0<1;0>:f      r19.0<1;0>:f      r18.0<1>:f
(W)     mad (8|M0)               r52.0<1>:f    r16.0<1;0>:f      r19.0<1;0>:f      r18.0<1>:f
(W)     mad (8|M0)               r53.0<1>:f    r16.0<1;0>:f      r19.0<1;0>:f      r18.0<1>:f
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r19.0<1;0>:f      r18.0<1>:f
(W)     mad (8|M0)               r55.0<1>:f    r16.0<1;0>:f      r19.0<1;0>:f      r18.0<1>:f
(W)     mad (8|M0)               r56.0<1>:f    r16.0<1;0>:f      r19.0<1;0>:f      r18.0<1>:f
(W)     mad (8|M0)               r57.0<1>:f    r16.0<1;0>:f      r19.0<1;0>:f      r18.0<1>:f
(W)     mad (8|M0)               r50.0<1>:f    r16.0<1;0>:f      r19.0<1;0>:f      r18.0<1>:f
(W)     mad (8|M0)               r51.0<1>:f    r16.0<1;0>:f      r19.0<1;0>:f      r18.0<1>:f
(W)     mad (8|M0)               r52.0<1>:f    r16.0<1;0>:f      r19.0<1;0>:f      r18.0<1>:f
(W)     mad (8|M0)               r53.0<1>:f    r16.0<1;0>:f      r19.0<1;0>:f      r18.0<1>:f
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r19.0<1;0>:f      r18.0<1>:f
(W)     mad (8|M0)               r55.0<1>:f    r16.0<1;0>:f      r19.0<1;0>:f      r18.0<1>:f
(W)     mad (8|M0)               r56.0<1>:f    r16.0<1;0>:f      r19.0<1;0>:f      r18.0<1>:f
(W)     mad (8|M0)               r57.0<1>:f    r16.0<1;0>:f      r19.0<1;0>:f      r18.0<1>:f
(W)     add (1|M0)               r30.0<1>:ud   r30.0<0;1,0>:ud   0x1:uw              {A@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r30.0<0;1,0>:ud   0x4000:uw           {A@1}
(W&f1.0) while (1|M0)                          L1003
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r110.3<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// slot 4: mad:f with a BF16 src1, independent
(W)     sync.allwr null
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r30.0<1>:ud   0x0:ud                                {A@1}
L1004:
(W)     mad (8|M0)               r50.0<1>:f    r16.0<1;0>:f      r20.0<1;0>:bf     r18.0<1>:f
(W)     mad (8|M0)               r51.0<1>:f    r16.0<1;0>:f      r20.0<1;0>:bf     r18.0<1>:f
(W)     mad (8|M0)               r52.0<1>:f    r16.0<1;0>:f      r20.0<1;0>:bf     r18.0<1>:f
(W)     mad (8|M0)               r53.0<1>:f    r16.0<1;0>:f      r20.0<1;0>:bf     r18.0<1>:f
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r20.0<1;0>:bf     r18.0<1>:f
(W)     mad (8|M0)               r55.0<1>:f    r16.0<1;0>:f      r20.0<1;0>:bf     r18.0<1>:f
(W)     mad (8|M0)               r56.0<1>:f    r16.0<1;0>:f      r20.0<1;0>:bf     r18.0<1>:f
(W)     mad (8|M0)               r57.0<1>:f    r16.0<1;0>:f      r20.0<1;0>:bf     r18.0<1>:f
(W)     mad (8|M0)               r50.0<1>:f    r16.0<1;0>:f      r20.0<1;0>:bf     r18.0<1>:f
(W)     mad (8|M0)               r51.0<1>:f    r16.0<1;0>:f      r20.0<1;0>:bf     r18.0<1>:f
(W)     mad (8|M0)               r52.0<1>:f    r16.0<1;0>:f      r20.0<1;0>:bf     r18.0<1>:f
(W)     mad (8|M0)               r53.0<1>:f    r16.0<1;0>:f      r20.0<1;0>:bf     r18.0<1>:f
(W)     mad (8|M0)               r54.0<1>:f    r16.0<1;0>:f      r20.0<1;0>:bf     r18.0<1>:f
(W)     mad (8|M0)               r55.0<1>:f    r16.0<1;0>:f      r20.0<1;0>:bf     r18.0<1>:f
(W)     mad (8|M0)               r56.0<1>:f    r16.0<1;0>:f      r20.0<1;0>:bf     r18.0<1>:f
(W)     mad (8|M0)               r57.0<1>:f    r16.0<1;0>:f      r20.0<1;0>:bf     r18.0<1>:f
(W)     add (1|M0)               r30.0<1>:ud   r30.0<0;1,0>:ud   0x1:uw              {A@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r30.0<0;1,0>:ud   0x4000:uw           {A@1}
(W&f1.0) while (1|M0)                          L1004
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r110.4<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// slot 5: mov BF16 to FP32, independent
(W)     sync.allwr null
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r30.0<1>:ud   0x0:ud                                {A@1}
L1005:
(W)     mov (8|M0)               r50.0<1>:f    r20.0<1;1,0>:bf
(W)     mov (8|M0)               r51.0<1>:f    r20.0<1;1,0>:bf
(W)     mov (8|M0)               r52.0<1>:f    r20.0<1;1,0>:bf
(W)     mov (8|M0)               r53.0<1>:f    r20.0<1;1,0>:bf
(W)     mov (8|M0)               r54.0<1>:f    r20.0<1;1,0>:bf
(W)     mov (8|M0)               r55.0<1>:f    r20.0<1;1,0>:bf
(W)     mov (8|M0)               r56.0<1>:f    r20.0<1;1,0>:bf
(W)     mov (8|M0)               r57.0<1>:f    r20.0<1;1,0>:bf
(W)     mov (8|M0)               r50.0<1>:f    r20.0<1;1,0>:bf
(W)     mov (8|M0)               r51.0<1>:f    r20.0<1;1,0>:bf
(W)     mov (8|M0)               r52.0<1>:f    r20.0<1;1,0>:bf
(W)     mov (8|M0)               r53.0<1>:f    r20.0<1;1,0>:bf
(W)     mov (8|M0)               r54.0<1>:f    r20.0<1;1,0>:bf
(W)     mov (8|M0)               r55.0<1>:f    r20.0<1;1,0>:bf
(W)     mov (8|M0)               r56.0<1>:f    r20.0<1;1,0>:bf
(W)     mov (8|M0)               r57.0<1>:f    r20.0<1;1,0>:bf
(W)     add (1|M0)               r30.0<1>:ud   r30.0<0;1,0>:ud   0x1:uw              {A@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r30.0<0;1,0>:ud   0x4000:uw           {A@1}
(W&f1.0) while (1|M0)                          L1005
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r110.5<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// slot 6: add:d, independent
(W)     sync.allwr null
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r30.0<1>:ud   0x0:ud                                {A@1}
L1006:
(W)     add (8|M0)               r50.0<1>:d    r21.0<1;1,0>:d    r22.0<1;1,0>:d
(W)     add (8|M0)               r51.0<1>:d    r21.0<1;1,0>:d    r22.0<1;1,0>:d
(W)     add (8|M0)               r52.0<1>:d    r21.0<1;1,0>:d    r22.0<1;1,0>:d
(W)     add (8|M0)               r53.0<1>:d    r21.0<1;1,0>:d    r22.0<1;1,0>:d
(W)     add (8|M0)               r54.0<1>:d    r21.0<1;1,0>:d    r22.0<1;1,0>:d
(W)     add (8|M0)               r55.0<1>:d    r21.0<1;1,0>:d    r22.0<1;1,0>:d
(W)     add (8|M0)               r56.0<1>:d    r21.0<1;1,0>:d    r22.0<1;1,0>:d
(W)     add (8|M0)               r57.0<1>:d    r21.0<1;1,0>:d    r22.0<1;1,0>:d
(W)     add (8|M0)               r50.0<1>:d    r21.0<1;1,0>:d    r22.0<1;1,0>:d
(W)     add (8|M0)               r51.0<1>:d    r21.0<1;1,0>:d    r22.0<1;1,0>:d
(W)     add (8|M0)               r52.0<1>:d    r21.0<1;1,0>:d    r22.0<1;1,0>:d
(W)     add (8|M0)               r53.0<1>:d    r21.0<1;1,0>:d    r22.0<1;1,0>:d
(W)     add (8|M0)               r54.0<1>:d    r21.0<1;1,0>:d    r22.0<1;1,0>:d
(W)     add (8|M0)               r55.0<1>:d    r21.0<1;1,0>:d    r22.0<1;1,0>:d
(W)     add (8|M0)               r56.0<1>:d    r21.0<1;1,0>:d    r22.0<1;1,0>:d
(W)     add (8|M0)               r57.0<1>:d    r21.0<1;1,0>:d    r22.0<1;1,0>:d
(W)     add (1|M0)               r30.0<1>:ud   r30.0<0;1,0>:ud   0x1:uw              {A@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r30.0<0;1,0>:ud   0x4000:uw           {A@1}
(W&f1.0) while (1|M0)                          L1006
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r110.6<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// slot 7: add3:d, independent
(W)     sync.allwr null
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r30.0<1>:ud   0x0:ud                                {A@1}
L1007:
(W)     add3 (8|M0)              r50.0<1>:d    r21.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d
(W)     add3 (8|M0)              r51.0<1>:d    r21.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d
(W)     add3 (8|M0)              r52.0<1>:d    r21.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d
(W)     add3 (8|M0)              r53.0<1>:d    r21.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d
(W)     add3 (8|M0)              r54.0<1>:d    r21.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d
(W)     add3 (8|M0)              r55.0<1>:d    r21.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d
(W)     add3 (8|M0)              r56.0<1>:d    r21.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d
(W)     add3 (8|M0)              r57.0<1>:d    r21.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d
(W)     add3 (8|M0)              r50.0<1>:d    r21.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d
(W)     add3 (8|M0)              r51.0<1>:d    r21.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d
(W)     add3 (8|M0)              r52.0<1>:d    r21.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d
(W)     add3 (8|M0)              r53.0<1>:d    r21.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d
(W)     add3 (8|M0)              r54.0<1>:d    r21.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d
(W)     add3 (8|M0)              r55.0<1>:d    r21.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d
(W)     add3 (8|M0)              r56.0<1>:d    r21.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d
(W)     add3 (8|M0)              r57.0<1>:d    r21.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d
(W)     add (1|M0)               r30.0<1>:ud   r30.0<0;1,0>:ud   0x1:uw              {A@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r30.0<0;1,0>:ud   0x4000:uw           {A@1}
(W&f1.0) while (1|M0)                          L1007
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r110.7<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// slot 8: and:ud, independent
(W)     sync.allwr null
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r30.0<1>:ud   0x0:ud                                {A@1}
L1008:
(W)     and (8|M0)               r50.0<1>:ud   r21.0<1;1,0>:ud   r22.0<1;1,0>:ud
(W)     and (8|M0)               r51.0<1>:ud   r21.0<1;1,0>:ud   r22.0<1;1,0>:ud
(W)     and (8|M0)               r52.0<1>:ud   r21.0<1;1,0>:ud   r22.0<1;1,0>:ud
(W)     and (8|M0)               r53.0<1>:ud   r21.0<1;1,0>:ud   r22.0<1;1,0>:ud
(W)     and (8|M0)               r54.0<1>:ud   r21.0<1;1,0>:ud   r22.0<1;1,0>:ud
(W)     and (8|M0)               r55.0<1>:ud   r21.0<1;1,0>:ud   r22.0<1;1,0>:ud
(W)     and (8|M0)               r56.0<1>:ud   r21.0<1;1,0>:ud   r22.0<1;1,0>:ud
(W)     and (8|M0)               r57.0<1>:ud   r21.0<1;1,0>:ud   r22.0<1;1,0>:ud
(W)     and (8|M0)               r50.0<1>:ud   r21.0<1;1,0>:ud   r22.0<1;1,0>:ud
(W)     and (8|M0)               r51.0<1>:ud   r21.0<1;1,0>:ud   r22.0<1;1,0>:ud
(W)     and (8|M0)               r52.0<1>:ud   r21.0<1;1,0>:ud   r22.0<1;1,0>:ud
(W)     and (8|M0)               r53.0<1>:ud   r21.0<1;1,0>:ud   r22.0<1;1,0>:ud
(W)     and (8|M0)               r54.0<1>:ud   r21.0<1;1,0>:ud   r22.0<1;1,0>:ud
(W)     and (8|M0)               r55.0<1>:ud   r21.0<1;1,0>:ud   r22.0<1;1,0>:ud
(W)     and (8|M0)               r56.0<1>:ud   r21.0<1;1,0>:ud   r22.0<1;1,0>:ud
(W)     and (8|M0)               r57.0<1>:ud   r21.0<1;1,0>:ud   r22.0<1;1,0>:ud
(W)     add (1|M0)               r30.0<1>:ud   r30.0<0;1,0>:ud   0x1:uw              {A@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r30.0<0;1,0>:ud   0x4000:uw           {A@1}
(W&f1.0) while (1|M0)                          L1008
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r111.0<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// slot 9: bfn:ud, independent
(W)     sync.allwr null
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r30.0<1>:ud   0x0:ud                                {A@1}
L1009:
(W)     bfn.0x96 (8|M0)          r50.0<1>:ud   r21.0<1;0>:ud     r22.0<1;0>:ud     r23.0<1>:ud
(W)     bfn.0x96 (8|M0)          r51.0<1>:ud   r21.0<1;0>:ud     r22.0<1;0>:ud     r23.0<1>:ud
(W)     bfn.0x96 (8|M0)          r52.0<1>:ud   r21.0<1;0>:ud     r22.0<1;0>:ud     r23.0<1>:ud
(W)     bfn.0x96 (8|M0)          r53.0<1>:ud   r21.0<1;0>:ud     r22.0<1;0>:ud     r23.0<1>:ud
(W)     bfn.0x96 (8|M0)          r54.0<1>:ud   r21.0<1;0>:ud     r22.0<1;0>:ud     r23.0<1>:ud
(W)     bfn.0x96 (8|M0)          r55.0<1>:ud   r21.0<1;0>:ud     r22.0<1;0>:ud     r23.0<1>:ud
(W)     bfn.0x96 (8|M0)          r56.0<1>:ud   r21.0<1;0>:ud     r22.0<1;0>:ud     r23.0<1>:ud
(W)     bfn.0x96 (8|M0)          r57.0<1>:ud   r21.0<1;0>:ud     r22.0<1;0>:ud     r23.0<1>:ud
(W)     bfn.0x96 (8|M0)          r50.0<1>:ud   r21.0<1;0>:ud     r22.0<1;0>:ud     r23.0<1>:ud
(W)     bfn.0x96 (8|M0)          r51.0<1>:ud   r21.0<1;0>:ud     r22.0<1;0>:ud     r23.0<1>:ud
(W)     bfn.0x96 (8|M0)          r52.0<1>:ud   r21.0<1;0>:ud     r22.0<1;0>:ud     r23.0<1>:ud
(W)     bfn.0x96 (8|M0)          r53.0<1>:ud   r21.0<1;0>:ud     r22.0<1;0>:ud     r23.0<1>:ud
(W)     bfn.0x96 (8|M0)          r54.0<1>:ud   r21.0<1;0>:ud     r22.0<1;0>:ud     r23.0<1>:ud
(W)     bfn.0x96 (8|M0)          r55.0<1>:ud   r21.0<1;0>:ud     r22.0<1;0>:ud     r23.0<1>:ud
(W)     bfn.0x96 (8|M0)          r56.0<1>:ud   r21.0<1;0>:ud     r22.0<1;0>:ud     r23.0<1>:ud
(W)     bfn.0x96 (8|M0)          r57.0<1>:ud   r21.0<1;0>:ud     r22.0<1;0>:ud     r23.0<1>:ud
(W)     add (1|M0)               r30.0<1>:ud   r30.0<0;1,0>:ud   0x1:uw              {A@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r30.0<0;1,0>:ud   0x4000:uw           {A@1}
(W&f1.0) while (1|M0)                          L1009
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r111.1<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// slot 10: dp4a:d, independent
(W)     sync.allwr null
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r30.0<1>:ud   0x0:ud                                {A@1}
L1010:
(W)     dp4a (8|M0)              r50.0<1>:d    r21.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d
(W)     dp4a (8|M0)              r51.0<1>:d    r21.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d
(W)     dp4a (8|M0)              r52.0<1>:d    r21.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d
(W)     dp4a (8|M0)              r53.0<1>:d    r21.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d
(W)     dp4a (8|M0)              r54.0<1>:d    r21.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d
(W)     dp4a (8|M0)              r55.0<1>:d    r21.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d
(W)     dp4a (8|M0)              r56.0<1>:d    r21.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d
(W)     dp4a (8|M0)              r57.0<1>:d    r21.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d
(W)     dp4a (8|M0)              r50.0<1>:d    r21.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d
(W)     dp4a (8|M0)              r51.0<1>:d    r21.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d
(W)     dp4a (8|M0)              r52.0<1>:d    r21.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d
(W)     dp4a (8|M0)              r53.0<1>:d    r21.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d
(W)     dp4a (8|M0)              r54.0<1>:d    r21.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d
(W)     dp4a (8|M0)              r55.0<1>:d    r21.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d
(W)     dp4a (8|M0)              r56.0<1>:d    r21.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d
(W)     dp4a (8|M0)              r57.0<1>:d    r21.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d
(W)     add (1|M0)               r30.0<1>:ud   r30.0<0;1,0>:ud   0x1:uw              {A@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r30.0<0;1,0>:ud   0x4000:uw           {A@1}
(W&f1.0) while (1|M0)                          L1010
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r111.2<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// slot 11: math.inv, independent
(W)     sync.allwr null
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r30.0<1>:ud   0x0:ud                                {A@1}
L1011:
(W)     math.inv (8|M0)          r50.0<1>:f    r16.0<8;8,1>:f                        {$0}
(W)     math.inv (8|M0)          r51.0<1>:f    r16.0<8;8,1>:f                        {$1}
(W)     math.inv (8|M0)          r52.0<1>:f    r16.0<8;8,1>:f                        {$2}
(W)     math.inv (8|M0)          r53.0<1>:f    r16.0<8;8,1>:f                        {$3}
(W)     math.inv (8|M0)          r54.0<1>:f    r16.0<8;8,1>:f                        {$4}
(W)     math.inv (8|M0)          r55.0<1>:f    r16.0<8;8,1>:f                        {$5}
(W)     math.inv (8|M0)          r56.0<1>:f    r16.0<8;8,1>:f                        {$6}
(W)     math.inv (8|M0)          r57.0<1>:f    r16.0<8;8,1>:f                        {$7}
(W)     math.inv (8|M0)          r50.0<1>:f    r16.0<8;8,1>:f                        {$0}
(W)     math.inv (8|M0)          r51.0<1>:f    r16.0<8;8,1>:f                        {$1}
(W)     math.inv (8|M0)          r52.0<1>:f    r16.0<8;8,1>:f                        {$2}
(W)     math.inv (8|M0)          r53.0<1>:f    r16.0<8;8,1>:f                        {$3}
(W)     math.inv (8|M0)          r54.0<1>:f    r16.0<8;8,1>:f                        {$4}
(W)     math.inv (8|M0)          r55.0<1>:f    r16.0<8;8,1>:f                        {$5}
(W)     math.inv (8|M0)          r56.0<1>:f    r16.0<8;8,1>:f                        {$6}
(W)     math.inv (8|M0)          r57.0<1>:f    r16.0<8;8,1>:f                        {$7}
(W)     add (1|M0)               r30.0<1>:ud   r30.0<0;1,0>:ud   0x1:uw              {A@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r30.0<0;1,0>:ud   0x4000:uw           {A@1}
(W&f1.0) while (1|M0)                          L1011
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r111.3<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// slot 12: math.rsqt, independent
(W)     sync.allwr null
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r30.0<1>:ud   0x0:ud                                {A@1}
L1012:
(W)     math.rsqt (8|M0)         r50.0<1>:f    r16.0<8;8,1>:f                        {$0}
(W)     math.rsqt (8|M0)         r51.0<1>:f    r16.0<8;8,1>:f                        {$1}
(W)     math.rsqt (8|M0)         r52.0<1>:f    r16.0<8;8,1>:f                        {$2}
(W)     math.rsqt (8|M0)         r53.0<1>:f    r16.0<8;8,1>:f                        {$3}
(W)     math.rsqt (8|M0)         r54.0<1>:f    r16.0<8;8,1>:f                        {$4}
(W)     math.rsqt (8|M0)         r55.0<1>:f    r16.0<8;8,1>:f                        {$5}
(W)     math.rsqt (8|M0)         r56.0<1>:f    r16.0<8;8,1>:f                        {$6}
(W)     math.rsqt (8|M0)         r57.0<1>:f    r16.0<8;8,1>:f                        {$7}
(W)     math.rsqt (8|M0)         r50.0<1>:f    r16.0<8;8,1>:f                        {$0}
(W)     math.rsqt (8|M0)         r51.0<1>:f    r16.0<8;8,1>:f                        {$1}
(W)     math.rsqt (8|M0)         r52.0<1>:f    r16.0<8;8,1>:f                        {$2}
(W)     math.rsqt (8|M0)         r53.0<1>:f    r16.0<8;8,1>:f                        {$3}
(W)     math.rsqt (8|M0)         r54.0<1>:f    r16.0<8;8,1>:f                        {$4}
(W)     math.rsqt (8|M0)         r55.0<1>:f    r16.0<8;8,1>:f                        {$5}
(W)     math.rsqt (8|M0)         r56.0<1>:f    r16.0<8;8,1>:f                        {$6}
(W)     math.rsqt (8|M0)         r57.0<1>:f    r16.0<8;8,1>:f                        {$7}
(W)     add (1|M0)               r30.0<1>:ud   r30.0<0;1,0>:ud   0x1:uw              {A@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r30.0<0;1,0>:ud   0x4000:uw           {A@1}
(W&f1.0) while (1|M0)                          L1012
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r111.4<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// slot 13: math.exp, independent
(W)     sync.allwr null
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r30.0<1>:ud   0x0:ud                                {A@1}
L1013:
(W)     math.exp (8|M0)          r50.0<1>:f    r16.0<8;8,1>:f                        {$0}
(W)     math.exp (8|M0)          r51.0<1>:f    r16.0<8;8,1>:f                        {$1}
(W)     math.exp (8|M0)          r52.0<1>:f    r16.0<8;8,1>:f                        {$2}
(W)     math.exp (8|M0)          r53.0<1>:f    r16.0<8;8,1>:f                        {$3}
(W)     math.exp (8|M0)          r54.0<1>:f    r16.0<8;8,1>:f                        {$4}
(W)     math.exp (8|M0)          r55.0<1>:f    r16.0<8;8,1>:f                        {$5}
(W)     math.exp (8|M0)          r56.0<1>:f    r16.0<8;8,1>:f                        {$6}
(W)     math.exp (8|M0)          r57.0<1>:f    r16.0<8;8,1>:f                        {$7}
(W)     math.exp (8|M0)          r50.0<1>:f    r16.0<8;8,1>:f                        {$0}
(W)     math.exp (8|M0)          r51.0<1>:f    r16.0<8;8,1>:f                        {$1}
(W)     math.exp (8|M0)          r52.0<1>:f    r16.0<8;8,1>:f                        {$2}
(W)     math.exp (8|M0)          r53.0<1>:f    r16.0<8;8,1>:f                        {$3}
(W)     math.exp (8|M0)          r54.0<1>:f    r16.0<8;8,1>:f                        {$4}
(W)     math.exp (8|M0)          r55.0<1>:f    r16.0<8;8,1>:f                        {$5}
(W)     math.exp (8|M0)          r56.0<1>:f    r16.0<8;8,1>:f                        {$6}
(W)     math.exp (8|M0)          r57.0<1>:f    r16.0<8;8,1>:f                        {$7}
(W)     add (1|M0)               r30.0<1>:ud   r30.0<0;1,0>:ud   0x1:uw              {A@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r30.0<0;1,0>:ud   0x4000:uw           {A@1}
(W&f1.0) while (1|M0)                          L1013
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r111.5<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// slot 14: math.invm, independent
(W)     sync.allwr null
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r30.0<1>:ud   0x0:ud                                {A@1}
L1014:
(W)     math.invm (8|M0) (eo)f0.0 r50.mme0<1>:f r16.nomme<8;8,1>:f r17.nomme<8;8,1>:f {$0}
(W)     math.invm (8|M0) (eo)f0.0 r51.mme1<1>:f r16.nomme<8;8,1>:f r17.nomme<8;8,1>:f {$1}
(W)     math.invm (8|M0) (eo)f0.0 r52.mme2<1>:f r16.nomme<8;8,1>:f r17.nomme<8;8,1>:f {$2}
(W)     math.invm (8|M0) (eo)f0.0 r53.mme3<1>:f r16.nomme<8;8,1>:f r17.nomme<8;8,1>:f {$3}
(W)     math.invm (8|M0) (eo)f0.0 r54.mme4<1>:f r16.nomme<8;8,1>:f r17.nomme<8;8,1>:f {$4}
(W)     math.invm (8|M0) (eo)f0.0 r55.mme5<1>:f r16.nomme<8;8,1>:f r17.nomme<8;8,1>:f {$5}
(W)     math.invm (8|M0) (eo)f0.0 r56.mme6<1>:f r16.nomme<8;8,1>:f r17.nomme<8;8,1>:f {$6}
(W)     math.invm (8|M0) (eo)f0.0 r57.mme7<1>:f r16.nomme<8;8,1>:f r17.nomme<8;8,1>:f {$7}
(W)     math.invm (8|M0) (eo)f0.0 r50.mme0<1>:f r16.nomme<8;8,1>:f r17.nomme<8;8,1>:f {$0}
(W)     math.invm (8|M0) (eo)f0.0 r51.mme1<1>:f r16.nomme<8;8,1>:f r17.nomme<8;8,1>:f {$1}
(W)     math.invm (8|M0) (eo)f0.0 r52.mme2<1>:f r16.nomme<8;8,1>:f r17.nomme<8;8,1>:f {$2}
(W)     math.invm (8|M0) (eo)f0.0 r53.mme3<1>:f r16.nomme<8;8,1>:f r17.nomme<8;8,1>:f {$3}
(W)     math.invm (8|M0) (eo)f0.0 r54.mme4<1>:f r16.nomme<8;8,1>:f r17.nomme<8;8,1>:f {$4}
(W)     math.invm (8|M0) (eo)f0.0 r55.mme5<1>:f r16.nomme<8;8,1>:f r17.nomme<8;8,1>:f {$5}
(W)     math.invm (8|M0) (eo)f0.0 r56.mme6<1>:f r16.nomme<8;8,1>:f r17.nomme<8;8,1>:f {$6}
(W)     math.invm (8|M0) (eo)f0.0 r57.mme7<1>:f r16.nomme<8;8,1>:f r17.nomme<8;8,1>:f {$7}
(W)     add (1|M0)               r30.0<1>:ud   r30.0<0;1,0>:ud   0x1:uw              {A@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r30.0<0;1,0>:ud   0x4000:uw           {A@1}
(W&f1.0) while (1|M0)                          L1014
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r111.6<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// slot 15: math.rsqtm, independent
(W)     sync.allwr null
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r30.0<1>:ud   0x0:ud                                {A@1}
L1015:
(W)     math.rsqtm (8|M0) (eo)f0.0 r50.mme0<1>:f r16.nomme<8;8,1>:f                  {$0}
(W)     math.rsqtm (8|M0) (eo)f0.0 r51.mme1<1>:f r16.nomme<8;8,1>:f                  {$1}
(W)     math.rsqtm (8|M0) (eo)f0.0 r52.mme2<1>:f r16.nomme<8;8,1>:f                  {$2}
(W)     math.rsqtm (8|M0) (eo)f0.0 r53.mme3<1>:f r16.nomme<8;8,1>:f                  {$3}
(W)     math.rsqtm (8|M0) (eo)f0.0 r54.mme4<1>:f r16.nomme<8;8,1>:f                  {$4}
(W)     math.rsqtm (8|M0) (eo)f0.0 r55.mme5<1>:f r16.nomme<8;8,1>:f                  {$5}
(W)     math.rsqtm (8|M0) (eo)f0.0 r56.mme6<1>:f r16.nomme<8;8,1>:f                  {$6}
(W)     math.rsqtm (8|M0) (eo)f0.0 r57.mme7<1>:f r16.nomme<8;8,1>:f                  {$7}
(W)     math.rsqtm (8|M0) (eo)f0.0 r50.mme0<1>:f r16.nomme<8;8,1>:f                  {$0}
(W)     math.rsqtm (8|M0) (eo)f0.0 r51.mme1<1>:f r16.nomme<8;8,1>:f                  {$1}
(W)     math.rsqtm (8|M0) (eo)f0.0 r52.mme2<1>:f r16.nomme<8;8,1>:f                  {$2}
(W)     math.rsqtm (8|M0) (eo)f0.0 r53.mme3<1>:f r16.nomme<8;8,1>:f                  {$3}
(W)     math.rsqtm (8|M0) (eo)f0.0 r54.mme4<1>:f r16.nomme<8;8,1>:f                  {$4}
(W)     math.rsqtm (8|M0) (eo)f0.0 r55.mme5<1>:f r16.nomme<8;8,1>:f                  {$5}
(W)     math.rsqtm (8|M0) (eo)f0.0 r56.mme6<1>:f r16.nomme<8;8,1>:f                  {$6}
(W)     math.rsqtm (8|M0) (eo)f0.0 r57.mme7<1>:f r16.nomme<8;8,1>:f                  {$7}
(W)     add (1|M0)               r30.0<1>:ud   r30.0<0;1,0>:ud   0x1:uw              {A@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r30.0<0;1,0>:ud   0x4000:uw           {A@1}
(W&f1.0) while (1|M0)                          L1015
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r111.7<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// slot 16: madm, independent
(W)     sync.allwr null
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r30.0<1>:ud   0x0:ud                                {A@1}
L1016:
(W)     madm (8|M0)              r50.mme0<1>:f r16.nomme<1;0>:f  r19.nomme<1;0>:f  r18.nomme<1>:f
(W)     madm (8|M0)              r51.mme1<1>:f r16.nomme<1;0>:f  r19.nomme<1;0>:f  r18.nomme<1>:f
(W)     madm (8|M0)              r52.mme2<1>:f r16.nomme<1;0>:f  r19.nomme<1;0>:f  r18.nomme<1>:f
(W)     madm (8|M0)              r53.mme3<1>:f r16.nomme<1;0>:f  r19.nomme<1;0>:f  r18.nomme<1>:f
(W)     madm (8|M0)              r54.mme4<1>:f r16.nomme<1;0>:f  r19.nomme<1;0>:f  r18.nomme<1>:f
(W)     madm (8|M0)              r55.mme5<1>:f r16.nomme<1;0>:f  r19.nomme<1;0>:f  r18.nomme<1>:f
(W)     madm (8|M0)              r56.mme6<1>:f r16.nomme<1;0>:f  r19.nomme<1;0>:f  r18.nomme<1>:f
(W)     madm (8|M0)              r57.mme7<1>:f r16.nomme<1;0>:f  r19.nomme<1;0>:f  r18.nomme<1>:f
(W)     madm (8|M0)              r50.mme0<1>:f r16.nomme<1;0>:f  r19.nomme<1;0>:f  r18.nomme<1>:f
(W)     madm (8|M0)              r51.mme1<1>:f r16.nomme<1;0>:f  r19.nomme<1;0>:f  r18.nomme<1>:f
(W)     madm (8|M0)              r52.mme2<1>:f r16.nomme<1;0>:f  r19.nomme<1;0>:f  r18.nomme<1>:f
(W)     madm (8|M0)              r53.mme3<1>:f r16.nomme<1;0>:f  r19.nomme<1;0>:f  r18.nomme<1>:f
(W)     madm (8|M0)              r54.mme4<1>:f r16.nomme<1;0>:f  r19.nomme<1;0>:f  r18.nomme<1>:f
(W)     madm (8|M0)              r55.mme5<1>:f r16.nomme<1;0>:f  r19.nomme<1;0>:f  r18.nomme<1>:f
(W)     madm (8|M0)              r56.mme6<1>:f r16.nomme<1;0>:f  r19.nomme<1;0>:f  r18.nomme<1>:f
(W)     madm (8|M0)              r57.mme7<1>:f r16.nomme<1;0>:f  r19.nomme<1;0>:f  r18.nomme<1>:f
(W)     add (1|M0)               r30.0<1>:ud   r30.0<0;1,0>:ud   0x1:uw              {A@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r30.0<0;1,0>:ud   0x4000:uw           {A@1}
(W&f1.0) while (1|M0)                          L1016
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r112.0<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// slot 17: add:f, a chain
(W)     sync.allwr null
(W)     mov (8|M0)               r50.0<1>:f    r16.0<1;1,0>:f                        {A@1}
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r30.0<1>:ud   0x0:ud                                {A@1}
L1017:
(W)     add (8|M0)               r50.0<1>:f    r50.0<1;1,0>:f    r17.0<1;1,0>:f      {A@1}
(W)     add (8|M0)               r50.0<1>:f    r50.0<1;1,0>:f    r17.0<1;1,0>:f      {A@1}
(W)     add (8|M0)               r50.0<1>:f    r50.0<1;1,0>:f    r17.0<1;1,0>:f      {A@1}
(W)     add (8|M0)               r50.0<1>:f    r50.0<1;1,0>:f    r17.0<1;1,0>:f      {A@1}
(W)     add (8|M0)               r50.0<1>:f    r50.0<1;1,0>:f    r17.0<1;1,0>:f      {A@1}
(W)     add (8|M0)               r50.0<1>:f    r50.0<1;1,0>:f    r17.0<1;1,0>:f      {A@1}
(W)     add (8|M0)               r50.0<1>:f    r50.0<1;1,0>:f    r17.0<1;1,0>:f      {A@1}
(W)     add (8|M0)               r50.0<1>:f    r50.0<1;1,0>:f    r17.0<1;1,0>:f      {A@1}
(W)     add (8|M0)               r50.0<1>:f    r50.0<1;1,0>:f    r17.0<1;1,0>:f      {A@1}
(W)     add (8|M0)               r50.0<1>:f    r50.0<1;1,0>:f    r17.0<1;1,0>:f      {A@1}
(W)     add (8|M0)               r50.0<1>:f    r50.0<1;1,0>:f    r17.0<1;1,0>:f      {A@1}
(W)     add (8|M0)               r50.0<1>:f    r50.0<1;1,0>:f    r17.0<1;1,0>:f      {A@1}
(W)     add (8|M0)               r50.0<1>:f    r50.0<1;1,0>:f    r17.0<1;1,0>:f      {A@1}
(W)     add (8|M0)               r50.0<1>:f    r50.0<1;1,0>:f    r17.0<1;1,0>:f      {A@1}
(W)     add (8|M0)               r50.0<1>:f    r50.0<1;1,0>:f    r17.0<1;1,0>:f      {A@1}
(W)     add (8|M0)               r50.0<1>:f    r50.0<1;1,0>:f    r17.0<1;1,0>:f      {A@1}
(W)     add (1|M0)               r30.0<1>:ud   r30.0<0;1,0>:ud   0x1:uw              {A@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r30.0<0;1,0>:ud   0x4000:uw           {A@1}
(W&f1.0) while (1|M0)                          L1017
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r112.1<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// slot 18: mul:f, a chain
(W)     sync.allwr null
(W)     mov (8|M0)               r50.0<1>:f    r16.0<1;1,0>:f                        {A@1}
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r30.0<1>:ud   0x0:ud                                {A@1}
L1018:
(W)     mul (8|M0)               r50.0<1>:f    r50.0<1;1,0>:f    r17.0<1;1,0>:f      {A@1}
(W)     mul (8|M0)               r50.0<1>:f    r50.0<1;1,0>:f    r17.0<1;1,0>:f      {A@1}
(W)     mul (8|M0)               r50.0<1>:f    r50.0<1;1,0>:f    r17.0<1;1,0>:f      {A@1}
(W)     mul (8|M0)               r50.0<1>:f    r50.0<1;1,0>:f    r17.0<1;1,0>:f      {A@1}
(W)     mul (8|M0)               r50.0<1>:f    r50.0<1;1,0>:f    r17.0<1;1,0>:f      {A@1}
(W)     mul (8|M0)               r50.0<1>:f    r50.0<1;1,0>:f    r17.0<1;1,0>:f      {A@1}
(W)     mul (8|M0)               r50.0<1>:f    r50.0<1;1,0>:f    r17.0<1;1,0>:f      {A@1}
(W)     mul (8|M0)               r50.0<1>:f    r50.0<1;1,0>:f    r17.0<1;1,0>:f      {A@1}
(W)     mul (8|M0)               r50.0<1>:f    r50.0<1;1,0>:f    r17.0<1;1,0>:f      {A@1}
(W)     mul (8|M0)               r50.0<1>:f    r50.0<1;1,0>:f    r17.0<1;1,0>:f      {A@1}
(W)     mul (8|M0)               r50.0<1>:f    r50.0<1;1,0>:f    r17.0<1;1,0>:f      {A@1}
(W)     mul (8|M0)               r50.0<1>:f    r50.0<1;1,0>:f    r17.0<1;1,0>:f      {A@1}
(W)     mul (8|M0)               r50.0<1>:f    r50.0<1;1,0>:f    r17.0<1;1,0>:f      {A@1}
(W)     mul (8|M0)               r50.0<1>:f    r50.0<1;1,0>:f    r17.0<1;1,0>:f      {A@1}
(W)     mul (8|M0)               r50.0<1>:f    r50.0<1;1,0>:f    r17.0<1;1,0>:f      {A@1}
(W)     mul (8|M0)               r50.0<1>:f    r50.0<1;1,0>:f    r17.0<1;1,0>:f      {A@1}
(W)     add (1|M0)               r30.0<1>:ud   r30.0<0;1,0>:ud   0x1:uw              {A@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r30.0<0;1,0>:ud   0x4000:uw           {A@1}
(W&f1.0) while (1|M0)                          L1018
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r112.2<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// slot 19: mad:f, a chain
(W)     sync.allwr null
(W)     mov (8|M0)               r50.0<1>:f    r16.0<1;1,0>:f                        {A@1}
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r30.0<1>:ud   0x0:ud                                {A@1}
L1019:
(W)     mad (8|M0)               r50.0<1>:f    r50.0<1;0>:f      r19.0<1;0>:f      r18.0<1>:f   {A@1}
(W)     mad (8|M0)               r50.0<1>:f    r50.0<1;0>:f      r19.0<1;0>:f      r18.0<1>:f   {A@1}
(W)     mad (8|M0)               r50.0<1>:f    r50.0<1;0>:f      r19.0<1;0>:f      r18.0<1>:f   {A@1}
(W)     mad (8|M0)               r50.0<1>:f    r50.0<1;0>:f      r19.0<1;0>:f      r18.0<1>:f   {A@1}
(W)     mad (8|M0)               r50.0<1>:f    r50.0<1;0>:f      r19.0<1;0>:f      r18.0<1>:f   {A@1}
(W)     mad (8|M0)               r50.0<1>:f    r50.0<1;0>:f      r19.0<1;0>:f      r18.0<1>:f   {A@1}
(W)     mad (8|M0)               r50.0<1>:f    r50.0<1;0>:f      r19.0<1;0>:f      r18.0<1>:f   {A@1}
(W)     mad (8|M0)               r50.0<1>:f    r50.0<1;0>:f      r19.0<1;0>:f      r18.0<1>:f   {A@1}
(W)     mad (8|M0)               r50.0<1>:f    r50.0<1;0>:f      r19.0<1;0>:f      r18.0<1>:f   {A@1}
(W)     mad (8|M0)               r50.0<1>:f    r50.0<1;0>:f      r19.0<1;0>:f      r18.0<1>:f   {A@1}
(W)     mad (8|M0)               r50.0<1>:f    r50.0<1;0>:f      r19.0<1;0>:f      r18.0<1>:f   {A@1}
(W)     mad (8|M0)               r50.0<1>:f    r50.0<1;0>:f      r19.0<1;0>:f      r18.0<1>:f   {A@1}
(W)     mad (8|M0)               r50.0<1>:f    r50.0<1;0>:f      r19.0<1;0>:f      r18.0<1>:f   {A@1}
(W)     mad (8|M0)               r50.0<1>:f    r50.0<1;0>:f      r19.0<1;0>:f      r18.0<1>:f   {A@1}
(W)     mad (8|M0)               r50.0<1>:f    r50.0<1;0>:f      r19.0<1;0>:f      r18.0<1>:f   {A@1}
(W)     mad (8|M0)               r50.0<1>:f    r50.0<1;0>:f      r19.0<1;0>:f      r18.0<1>:f   {A@1}
(W)     add (1|M0)               r30.0<1>:ud   r30.0<0;1,0>:ud   0x1:uw              {A@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r30.0<0;1,0>:ud   0x4000:uw           {A@1}
(W&f1.0) while (1|M0)                          L1019
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r112.3<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// slot 20: mad:f with a BF16 src1, a chain through src0
(W)     sync.allwr null
(W)     mov (8|M0)               r50.0<1>:f    r16.0<1;1,0>:f                        {A@1}
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r30.0<1>:ud   0x0:ud                                {A@1}
L1020:
(W)     mad (8|M0)               r50.0<1>:f    r50.0<1;0>:f      r20.0<1;0>:bf     r18.0<1>:f   {A@1}
(W)     mad (8|M0)               r50.0<1>:f    r50.0<1;0>:f      r20.0<1;0>:bf     r18.0<1>:f   {A@1}
(W)     mad (8|M0)               r50.0<1>:f    r50.0<1;0>:f      r20.0<1;0>:bf     r18.0<1>:f   {A@1}
(W)     mad (8|M0)               r50.0<1>:f    r50.0<1;0>:f      r20.0<1;0>:bf     r18.0<1>:f   {A@1}
(W)     mad (8|M0)               r50.0<1>:f    r50.0<1;0>:f      r20.0<1;0>:bf     r18.0<1>:f   {A@1}
(W)     mad (8|M0)               r50.0<1>:f    r50.0<1;0>:f      r20.0<1;0>:bf     r18.0<1>:f   {A@1}
(W)     mad (8|M0)               r50.0<1>:f    r50.0<1;0>:f      r20.0<1;0>:bf     r18.0<1>:f   {A@1}
(W)     mad (8|M0)               r50.0<1>:f    r50.0<1;0>:f      r20.0<1;0>:bf     r18.0<1>:f   {A@1}
(W)     mad (8|M0)               r50.0<1>:f    r50.0<1;0>:f      r20.0<1;0>:bf     r18.0<1>:f   {A@1}
(W)     mad (8|M0)               r50.0<1>:f    r50.0<1;0>:f      r20.0<1;0>:bf     r18.0<1>:f   {A@1}
(W)     mad (8|M0)               r50.0<1>:f    r50.0<1;0>:f      r20.0<1;0>:bf     r18.0<1>:f   {A@1}
(W)     mad (8|M0)               r50.0<1>:f    r50.0<1;0>:f      r20.0<1;0>:bf     r18.0<1>:f   {A@1}
(W)     mad (8|M0)               r50.0<1>:f    r50.0<1;0>:f      r20.0<1;0>:bf     r18.0<1>:f   {A@1}
(W)     mad (8|M0)               r50.0<1>:f    r50.0<1;0>:f      r20.0<1;0>:bf     r18.0<1>:f   {A@1}
(W)     mad (8|M0)               r50.0<1>:f    r50.0<1;0>:f      r20.0<1;0>:bf     r18.0<1>:f   {A@1}
(W)     mad (8|M0)               r50.0<1>:f    r50.0<1;0>:f      r20.0<1;0>:bf     r18.0<1>:f   {A@1}
(W)     add (1|M0)               r30.0<1>:ud   r30.0<0;1,0>:ud   0x1:uw              {A@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r30.0<0;1,0>:ud   0x4000:uw           {A@1}
(W&f1.0) while (1|M0)                          L1020
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r112.4<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// slot 21: mov FP32 to BF16 and back, a chain
(W)     sync.allwr null
(W)     mov (8|M0)               r50.0<1>:f    r16.0<1;1,0>:f                        {A@1}
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r30.0<1>:ud   0x0:ud                                {A@1}
L1021:
(W)     mov (8|M0)               r51.0<1>:bf   r50.0<1;1,0>:f                        {A@1}
(W)     mov (8|M0)               r50.0<1>:f    r51.0<1;1,0>:bf                       {A@1}
(W)     mov (8|M0)               r51.0<1>:bf   r50.0<1;1,0>:f                        {A@1}
(W)     mov (8|M0)               r50.0<1>:f    r51.0<1;1,0>:bf                       {A@1}
(W)     mov (8|M0)               r51.0<1>:bf   r50.0<1;1,0>:f                        {A@1}
(W)     mov (8|M0)               r50.0<1>:f    r51.0<1;1,0>:bf                       {A@1}
(W)     mov (8|M0)               r51.0<1>:bf   r50.0<1;1,0>:f                        {A@1}
(W)     mov (8|M0)               r50.0<1>:f    r51.0<1;1,0>:bf                       {A@1}
(W)     mov (8|M0)               r51.0<1>:bf   r50.0<1;1,0>:f                        {A@1}
(W)     mov (8|M0)               r50.0<1>:f    r51.0<1;1,0>:bf                       {A@1}
(W)     mov (8|M0)               r51.0<1>:bf   r50.0<1;1,0>:f                        {A@1}
(W)     mov (8|M0)               r50.0<1>:f    r51.0<1;1,0>:bf                       {A@1}
(W)     mov (8|M0)               r51.0<1>:bf   r50.0<1;1,0>:f                        {A@1}
(W)     mov (8|M0)               r50.0<1>:f    r51.0<1;1,0>:bf                       {A@1}
(W)     mov (8|M0)               r51.0<1>:bf   r50.0<1;1,0>:f                        {A@1}
(W)     mov (8|M0)               r50.0<1>:f    r51.0<1;1,0>:bf                       {A@1}
(W)     add (1|M0)               r30.0<1>:ud   r30.0<0;1,0>:ud   0x1:uw              {A@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r30.0<0;1,0>:ud   0x4000:uw           {A@1}
(W&f1.0) while (1|M0)                          L1021
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r112.5<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// slot 22: add:d, a chain
(W)     sync.allwr null
(W)     mov (8|M0)               r50.0<1>:d    r21.0<1;1,0>:d                        {A@1}
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r30.0<1>:ud   0x0:ud                                {A@1}
L1022:
(W)     add (8|M0)               r50.0<1>:d    r50.0<1;1,0>:d    r22.0<1;1,0>:d      {A@1}
(W)     add (8|M0)               r50.0<1>:d    r50.0<1;1,0>:d    r22.0<1;1,0>:d      {A@1}
(W)     add (8|M0)               r50.0<1>:d    r50.0<1;1,0>:d    r22.0<1;1,0>:d      {A@1}
(W)     add (8|M0)               r50.0<1>:d    r50.0<1;1,0>:d    r22.0<1;1,0>:d      {A@1}
(W)     add (8|M0)               r50.0<1>:d    r50.0<1;1,0>:d    r22.0<1;1,0>:d      {A@1}
(W)     add (8|M0)               r50.0<1>:d    r50.0<1;1,0>:d    r22.0<1;1,0>:d      {A@1}
(W)     add (8|M0)               r50.0<1>:d    r50.0<1;1,0>:d    r22.0<1;1,0>:d      {A@1}
(W)     add (8|M0)               r50.0<1>:d    r50.0<1;1,0>:d    r22.0<1;1,0>:d      {A@1}
(W)     add (8|M0)               r50.0<1>:d    r50.0<1;1,0>:d    r22.0<1;1,0>:d      {A@1}
(W)     add (8|M0)               r50.0<1>:d    r50.0<1;1,0>:d    r22.0<1;1,0>:d      {A@1}
(W)     add (8|M0)               r50.0<1>:d    r50.0<1;1,0>:d    r22.0<1;1,0>:d      {A@1}
(W)     add (8|M0)               r50.0<1>:d    r50.0<1;1,0>:d    r22.0<1;1,0>:d      {A@1}
(W)     add (8|M0)               r50.0<1>:d    r50.0<1;1,0>:d    r22.0<1;1,0>:d      {A@1}
(W)     add (8|M0)               r50.0<1>:d    r50.0<1;1,0>:d    r22.0<1;1,0>:d      {A@1}
(W)     add (8|M0)               r50.0<1>:d    r50.0<1;1,0>:d    r22.0<1;1,0>:d      {A@1}
(W)     add (8|M0)               r50.0<1>:d    r50.0<1;1,0>:d    r22.0<1;1,0>:d      {A@1}
(W)     add (1|M0)               r30.0<1>:ud   r30.0<0;1,0>:ud   0x1:uw              {A@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r30.0<0;1,0>:ud   0x4000:uw           {A@1}
(W&f1.0) while (1|M0)                          L1022
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r112.6<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// slot 23: add3:d, a chain
(W)     sync.allwr null
(W)     mov (8|M0)               r50.0<1>:d    r21.0<1;1,0>:d                        {A@1}
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r30.0<1>:ud   0x0:ud                                {A@1}
L1023:
(W)     add3 (8|M0)              r50.0<1>:d    r50.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d   {A@1}
(W)     add3 (8|M0)              r50.0<1>:d    r50.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d   {A@1}
(W)     add3 (8|M0)              r50.0<1>:d    r50.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d   {A@1}
(W)     add3 (8|M0)              r50.0<1>:d    r50.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d   {A@1}
(W)     add3 (8|M0)              r50.0<1>:d    r50.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d   {A@1}
(W)     add3 (8|M0)              r50.0<1>:d    r50.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d   {A@1}
(W)     add3 (8|M0)              r50.0<1>:d    r50.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d   {A@1}
(W)     add3 (8|M0)              r50.0<1>:d    r50.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d   {A@1}
(W)     add3 (8|M0)              r50.0<1>:d    r50.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d   {A@1}
(W)     add3 (8|M0)              r50.0<1>:d    r50.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d   {A@1}
(W)     add3 (8|M0)              r50.0<1>:d    r50.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d   {A@1}
(W)     add3 (8|M0)              r50.0<1>:d    r50.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d   {A@1}
(W)     add3 (8|M0)              r50.0<1>:d    r50.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d   {A@1}
(W)     add3 (8|M0)              r50.0<1>:d    r50.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d   {A@1}
(W)     add3 (8|M0)              r50.0<1>:d    r50.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d   {A@1}
(W)     add3 (8|M0)              r50.0<1>:d    r50.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d   {A@1}
(W)     add (1|M0)               r30.0<1>:ud   r30.0<0;1,0>:ud   0x1:uw              {A@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r30.0<0;1,0>:ud   0x4000:uw           {A@1}
(W&f1.0) while (1|M0)                          L1023
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r112.7<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// slot 24: and:ud, a chain
(W)     sync.allwr null
(W)     mov (8|M0)               r50.0<1>:ud   r21.0<1;1,0>:ud                       {A@1}
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r30.0<1>:ud   0x0:ud                                {A@1}
L1024:
(W)     and (8|M0)               r50.0<1>:ud   r50.0<1;1,0>:ud   r22.0<1;1,0>:ud     {A@1}
(W)     and (8|M0)               r50.0<1>:ud   r50.0<1;1,0>:ud   r22.0<1;1,0>:ud     {A@1}
(W)     and (8|M0)               r50.0<1>:ud   r50.0<1;1,0>:ud   r22.0<1;1,0>:ud     {A@1}
(W)     and (8|M0)               r50.0<1>:ud   r50.0<1;1,0>:ud   r22.0<1;1,0>:ud     {A@1}
(W)     and (8|M0)               r50.0<1>:ud   r50.0<1;1,0>:ud   r22.0<1;1,0>:ud     {A@1}
(W)     and (8|M0)               r50.0<1>:ud   r50.0<1;1,0>:ud   r22.0<1;1,0>:ud     {A@1}
(W)     and (8|M0)               r50.0<1>:ud   r50.0<1;1,0>:ud   r22.0<1;1,0>:ud     {A@1}
(W)     and (8|M0)               r50.0<1>:ud   r50.0<1;1,0>:ud   r22.0<1;1,0>:ud     {A@1}
(W)     and (8|M0)               r50.0<1>:ud   r50.0<1;1,0>:ud   r22.0<1;1,0>:ud     {A@1}
(W)     and (8|M0)               r50.0<1>:ud   r50.0<1;1,0>:ud   r22.0<1;1,0>:ud     {A@1}
(W)     and (8|M0)               r50.0<1>:ud   r50.0<1;1,0>:ud   r22.0<1;1,0>:ud     {A@1}
(W)     and (8|M0)               r50.0<1>:ud   r50.0<1;1,0>:ud   r22.0<1;1,0>:ud     {A@1}
(W)     and (8|M0)               r50.0<1>:ud   r50.0<1;1,0>:ud   r22.0<1;1,0>:ud     {A@1}
(W)     and (8|M0)               r50.0<1>:ud   r50.0<1;1,0>:ud   r22.0<1;1,0>:ud     {A@1}
(W)     and (8|M0)               r50.0<1>:ud   r50.0<1;1,0>:ud   r22.0<1;1,0>:ud     {A@1}
(W)     and (8|M0)               r50.0<1>:ud   r50.0<1;1,0>:ud   r22.0<1;1,0>:ud     {A@1}
(W)     add (1|M0)               r30.0<1>:ud   r30.0<0;1,0>:ud   0x1:uw              {A@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r30.0<0;1,0>:ud   0x4000:uw           {A@1}
(W&f1.0) while (1|M0)                          L1024
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r113.0<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// slot 25: bfn:ud, a chain
(W)     sync.allwr null
(W)     mov (8|M0)               r50.0<1>:ud   r21.0<1;1,0>:ud                       {A@1}
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r30.0<1>:ud   0x0:ud                                {A@1}
L1025:
(W)     bfn.0x96 (8|M0)          r50.0<1>:ud   r50.0<1;0>:ud     r22.0<1;0>:ud     r23.0<1>:ud  {A@1}
(W)     bfn.0x96 (8|M0)          r50.0<1>:ud   r50.0<1;0>:ud     r22.0<1;0>:ud     r23.0<1>:ud  {A@1}
(W)     bfn.0x96 (8|M0)          r50.0<1>:ud   r50.0<1;0>:ud     r22.0<1;0>:ud     r23.0<1>:ud  {A@1}
(W)     bfn.0x96 (8|M0)          r50.0<1>:ud   r50.0<1;0>:ud     r22.0<1;0>:ud     r23.0<1>:ud  {A@1}
(W)     bfn.0x96 (8|M0)          r50.0<1>:ud   r50.0<1;0>:ud     r22.0<1;0>:ud     r23.0<1>:ud  {A@1}
(W)     bfn.0x96 (8|M0)          r50.0<1>:ud   r50.0<1;0>:ud     r22.0<1;0>:ud     r23.0<1>:ud  {A@1}
(W)     bfn.0x96 (8|M0)          r50.0<1>:ud   r50.0<1;0>:ud     r22.0<1;0>:ud     r23.0<1>:ud  {A@1}
(W)     bfn.0x96 (8|M0)          r50.0<1>:ud   r50.0<1;0>:ud     r22.0<1;0>:ud     r23.0<1>:ud  {A@1}
(W)     bfn.0x96 (8|M0)          r50.0<1>:ud   r50.0<1;0>:ud     r22.0<1;0>:ud     r23.0<1>:ud  {A@1}
(W)     bfn.0x96 (8|M0)          r50.0<1>:ud   r50.0<1;0>:ud     r22.0<1;0>:ud     r23.0<1>:ud  {A@1}
(W)     bfn.0x96 (8|M0)          r50.0<1>:ud   r50.0<1;0>:ud     r22.0<1;0>:ud     r23.0<1>:ud  {A@1}
(W)     bfn.0x96 (8|M0)          r50.0<1>:ud   r50.0<1;0>:ud     r22.0<1;0>:ud     r23.0<1>:ud  {A@1}
(W)     bfn.0x96 (8|M0)          r50.0<1>:ud   r50.0<1;0>:ud     r22.0<1;0>:ud     r23.0<1>:ud  {A@1}
(W)     bfn.0x96 (8|M0)          r50.0<1>:ud   r50.0<1;0>:ud     r22.0<1;0>:ud     r23.0<1>:ud  {A@1}
(W)     bfn.0x96 (8|M0)          r50.0<1>:ud   r50.0<1;0>:ud     r22.0<1;0>:ud     r23.0<1>:ud  {A@1}
(W)     bfn.0x96 (8|M0)          r50.0<1>:ud   r50.0<1;0>:ud     r22.0<1;0>:ud     r23.0<1>:ud  {A@1}
(W)     add (1|M0)               r30.0<1>:ud   r30.0<0;1,0>:ud   0x1:uw              {A@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r30.0<0;1,0>:ud   0x4000:uw           {A@1}
(W&f1.0) while (1|M0)                          L1025
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r113.1<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// slot 26: dp4a:d, a chain through src0
(W)     sync.allwr null
(W)     mov (8|M0)               r50.0<1>:d    r21.0<1;1,0>:d                        {A@1}
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r30.0<1>:ud   0x0:ud                                {A@1}
L1026:
(W)     dp4a (8|M0)              r50.0<1>:d    r50.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d   {A@1}
(W)     dp4a (8|M0)              r50.0<1>:d    r50.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d   {A@1}
(W)     dp4a (8|M0)              r50.0<1>:d    r50.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d   {A@1}
(W)     dp4a (8|M0)              r50.0<1>:d    r50.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d   {A@1}
(W)     dp4a (8|M0)              r50.0<1>:d    r50.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d   {A@1}
(W)     dp4a (8|M0)              r50.0<1>:d    r50.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d   {A@1}
(W)     dp4a (8|M0)              r50.0<1>:d    r50.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d   {A@1}
(W)     dp4a (8|M0)              r50.0<1>:d    r50.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d   {A@1}
(W)     dp4a (8|M0)              r50.0<1>:d    r50.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d   {A@1}
(W)     dp4a (8|M0)              r50.0<1>:d    r50.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d   {A@1}
(W)     dp4a (8|M0)              r50.0<1>:d    r50.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d   {A@1}
(W)     dp4a (8|M0)              r50.0<1>:d    r50.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d   {A@1}
(W)     dp4a (8|M0)              r50.0<1>:d    r50.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d   {A@1}
(W)     dp4a (8|M0)              r50.0<1>:d    r50.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d   {A@1}
(W)     dp4a (8|M0)              r50.0<1>:d    r50.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d   {A@1}
(W)     dp4a (8|M0)              r50.0<1>:d    r50.0<1;0>:d      r22.0<1;0>:d      r23.0<1>:d   {A@1}
(W)     add (1|M0)               r30.0<1>:ud   r30.0<0;1,0>:ud   0x1:uw              {A@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r30.0<0;1,0>:ud   0x4000:uw           {A@1}
(W&f1.0) while (1|M0)                          L1026
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r113.2<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// slot 27: math.inv, a chain
(W)     sync.allwr null
(W)     mov (8|M0)               r50.0<1>:f    r16.0<1;1,0>:f                        {A@1}
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r30.0<1>:ud   0x0:ud                                {A@1}
L1027:
(W)     sync.nop null                                                                {$7.dst}
(W)     math.inv (8|M0)          r50.0<1>:f    r50.0<8;8,1>:f                        {$0}
(W)     sync.nop null                                                                {$0.dst}
(W)     math.inv (8|M0)          r50.0<1>:f    r50.0<8;8,1>:f                        {$1}
(W)     sync.nop null                                                                {$1.dst}
(W)     math.inv (8|M0)          r50.0<1>:f    r50.0<8;8,1>:f                        {$2}
(W)     sync.nop null                                                                {$2.dst}
(W)     math.inv (8|M0)          r50.0<1>:f    r50.0<8;8,1>:f                        {$3}
(W)     sync.nop null                                                                {$3.dst}
(W)     math.inv (8|M0)          r50.0<1>:f    r50.0<8;8,1>:f                        {$4}
(W)     sync.nop null                                                                {$4.dst}
(W)     math.inv (8|M0)          r50.0<1>:f    r50.0<8;8,1>:f                        {$5}
(W)     sync.nop null                                                                {$5.dst}
(W)     math.inv (8|M0)          r50.0<1>:f    r50.0<8;8,1>:f                        {$6}
(W)     sync.nop null                                                                {$6.dst}
(W)     math.inv (8|M0)          r50.0<1>:f    r50.0<8;8,1>:f                        {$7}
(W)     sync.nop null                                                                {$7.dst}
(W)     math.inv (8|M0)          r50.0<1>:f    r50.0<8;8,1>:f                        {$0}
(W)     sync.nop null                                                                {$0.dst}
(W)     math.inv (8|M0)          r50.0<1>:f    r50.0<8;8,1>:f                        {$1}
(W)     sync.nop null                                                                {$1.dst}
(W)     math.inv (8|M0)          r50.0<1>:f    r50.0<8;8,1>:f                        {$2}
(W)     sync.nop null                                                                {$2.dst}
(W)     math.inv (8|M0)          r50.0<1>:f    r50.0<8;8,1>:f                        {$3}
(W)     sync.nop null                                                                {$3.dst}
(W)     math.inv (8|M0)          r50.0<1>:f    r50.0<8;8,1>:f                        {$4}
(W)     sync.nop null                                                                {$4.dst}
(W)     math.inv (8|M0)          r50.0<1>:f    r50.0<8;8,1>:f                        {$5}
(W)     sync.nop null                                                                {$5.dst}
(W)     math.inv (8|M0)          r50.0<1>:f    r50.0<8;8,1>:f                        {$6}
(W)     sync.nop null                                                                {$6.dst}
(W)     math.inv (8|M0)          r50.0<1>:f    r50.0<8;8,1>:f                        {$7}
(W)     add (1|M0)               r30.0<1>:ud   r30.0<0;1,0>:ud   0x1:uw              {A@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r30.0<0;1,0>:ud   0x4000:uw           {A@1}
(W&f1.0) while (1|M0)                          L1027
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r113.3<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// slot 28: math.rsqt, a chain
(W)     sync.allwr null
(W)     mov (8|M0)               r50.0<1>:f    r16.0<1;1,0>:f                        {A@1}
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r30.0<1>:ud   0x0:ud                                {A@1}
L1028:
(W)     sync.nop null                                                                {$7.dst}
(W)     math.rsqt (8|M0)         r50.0<1>:f    r50.0<8;8,1>:f                        {$0}
(W)     sync.nop null                                                                {$0.dst}
(W)     math.rsqt (8|M0)         r50.0<1>:f    r50.0<8;8,1>:f                        {$1}
(W)     sync.nop null                                                                {$1.dst}
(W)     math.rsqt (8|M0)         r50.0<1>:f    r50.0<8;8,1>:f                        {$2}
(W)     sync.nop null                                                                {$2.dst}
(W)     math.rsqt (8|M0)         r50.0<1>:f    r50.0<8;8,1>:f                        {$3}
(W)     sync.nop null                                                                {$3.dst}
(W)     math.rsqt (8|M0)         r50.0<1>:f    r50.0<8;8,1>:f                        {$4}
(W)     sync.nop null                                                                {$4.dst}
(W)     math.rsqt (8|M0)         r50.0<1>:f    r50.0<8;8,1>:f                        {$5}
(W)     sync.nop null                                                                {$5.dst}
(W)     math.rsqt (8|M0)         r50.0<1>:f    r50.0<8;8,1>:f                        {$6}
(W)     sync.nop null                                                                {$6.dst}
(W)     math.rsqt (8|M0)         r50.0<1>:f    r50.0<8;8,1>:f                        {$7}
(W)     sync.nop null                                                                {$7.dst}
(W)     math.rsqt (8|M0)         r50.0<1>:f    r50.0<8;8,1>:f                        {$0}
(W)     sync.nop null                                                                {$0.dst}
(W)     math.rsqt (8|M0)         r50.0<1>:f    r50.0<8;8,1>:f                        {$1}
(W)     sync.nop null                                                                {$1.dst}
(W)     math.rsqt (8|M0)         r50.0<1>:f    r50.0<8;8,1>:f                        {$2}
(W)     sync.nop null                                                                {$2.dst}
(W)     math.rsqt (8|M0)         r50.0<1>:f    r50.0<8;8,1>:f                        {$3}
(W)     sync.nop null                                                                {$3.dst}
(W)     math.rsqt (8|M0)         r50.0<1>:f    r50.0<8;8,1>:f                        {$4}
(W)     sync.nop null                                                                {$4.dst}
(W)     math.rsqt (8|M0)         r50.0<1>:f    r50.0<8;8,1>:f                        {$5}
(W)     sync.nop null                                                                {$5.dst}
(W)     math.rsqt (8|M0)         r50.0<1>:f    r50.0<8;8,1>:f                        {$6}
(W)     sync.nop null                                                                {$6.dst}
(W)     math.rsqt (8|M0)         r50.0<1>:f    r50.0<8;8,1>:f                        {$7}
(W)     add (1|M0)               r30.0<1>:ud   r30.0<0;1,0>:ud   0x1:uw              {A@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r30.0<0;1,0>:ud   0x4000:uw           {A@1}
(W&f1.0) while (1|M0)                          L1028
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r113.4<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// slot 29: math.exp and math.log in turn, a chain
(W)     sync.allwr null
(W)     mov (8|M0)               r50.0<1>:f    r16.0<1;1,0>:f                        {A@1}
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r30.0<1>:ud   0x0:ud                                {A@1}
L1029:
(W)     sync.nop null                                                                {$7.dst}
(W)     math.exp (8|M0)          r50.0<1>:f    r50.0<8;8,1>:f                        {$0}
(W)     sync.nop null                                                                {$0.dst}
(W)     math.log (8|M0)          r50.0<1>:f    r50.0<8;8,1>:f                        {$1}
(W)     sync.nop null                                                                {$1.dst}
(W)     math.exp (8|M0)          r50.0<1>:f    r50.0<8;8,1>:f                        {$2}
(W)     sync.nop null                                                                {$2.dst}
(W)     math.log (8|M0)          r50.0<1>:f    r50.0<8;8,1>:f                        {$3}
(W)     sync.nop null                                                                {$3.dst}
(W)     math.exp (8|M0)          r50.0<1>:f    r50.0<8;8,1>:f                        {$4}
(W)     sync.nop null                                                                {$4.dst}
(W)     math.log (8|M0)          r50.0<1>:f    r50.0<8;8,1>:f                        {$5}
(W)     sync.nop null                                                                {$5.dst}
(W)     math.exp (8|M0)          r50.0<1>:f    r50.0<8;8,1>:f                        {$6}
(W)     sync.nop null                                                                {$6.dst}
(W)     math.log (8|M0)          r50.0<1>:f    r50.0<8;8,1>:f                        {$7}
(W)     sync.nop null                                                                {$7.dst}
(W)     math.exp (8|M0)          r50.0<1>:f    r50.0<8;8,1>:f                        {$0}
(W)     sync.nop null                                                                {$0.dst}
(W)     math.log (8|M0)          r50.0<1>:f    r50.0<8;8,1>:f                        {$1}
(W)     sync.nop null                                                                {$1.dst}
(W)     math.exp (8|M0)          r50.0<1>:f    r50.0<8;8,1>:f                        {$2}
(W)     sync.nop null                                                                {$2.dst}
(W)     math.log (8|M0)          r50.0<1>:f    r50.0<8;8,1>:f                        {$3}
(W)     sync.nop null                                                                {$3.dst}
(W)     math.exp (8|M0)          r50.0<1>:f    r50.0<8;8,1>:f                        {$4}
(W)     sync.nop null                                                                {$4.dst}
(W)     math.log (8|M0)          r50.0<1>:f    r50.0<8;8,1>:f                        {$5}
(W)     sync.nop null                                                                {$5.dst}
(W)     math.exp (8|M0)          r50.0<1>:f    r50.0<8;8,1>:f                        {$6}
(W)     sync.nop null                                                                {$6.dst}
(W)     math.log (8|M0)          r50.0<1>:f    r50.0<8;8,1>:f                        {$7}
(W)     add (1|M0)               r30.0<1>:ud   r30.0<0;1,0>:ud   0x1:uw              {A@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r30.0<0;1,0>:ud   0x4000:uw           {A@1}
(W&f1.0) while (1|M0)                          L1029
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r113.5<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// slot 30: math.invm, a chain
(W)     sync.allwr null
(W)     mov (8|M0)               r50.0<1>:f    r16.0<1;1,0>:f                        {A@1}
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r30.0<1>:ud   0x0:ud                                {A@1}
L1030:
(W)     sync.nop null                                                                {$7.dst}
(W)     math.invm (8|M0) (eo)f0.0 r50.mme0<1>:f r50.nomme<8;8,1>:f r17.nomme<8;8,1>:f {$0}
(W)     sync.nop null                                                                {$0.dst}
(W)     math.invm (8|M0) (eo)f0.0 r50.mme0<1>:f r50.nomme<8;8,1>:f r17.nomme<8;8,1>:f {$1}
(W)     sync.nop null                                                                {$1.dst}
(W)     math.invm (8|M0) (eo)f0.0 r50.mme0<1>:f r50.nomme<8;8,1>:f r17.nomme<8;8,1>:f {$2}
(W)     sync.nop null                                                                {$2.dst}
(W)     math.invm (8|M0) (eo)f0.0 r50.mme0<1>:f r50.nomme<8;8,1>:f r17.nomme<8;8,1>:f {$3}
(W)     sync.nop null                                                                {$3.dst}
(W)     math.invm (8|M0) (eo)f0.0 r50.mme0<1>:f r50.nomme<8;8,1>:f r17.nomme<8;8,1>:f {$4}
(W)     sync.nop null                                                                {$4.dst}
(W)     math.invm (8|M0) (eo)f0.0 r50.mme0<1>:f r50.nomme<8;8,1>:f r17.nomme<8;8,1>:f {$5}
(W)     sync.nop null                                                                {$5.dst}
(W)     math.invm (8|M0) (eo)f0.0 r50.mme0<1>:f r50.nomme<8;8,1>:f r17.nomme<8;8,1>:f {$6}
(W)     sync.nop null                                                                {$6.dst}
(W)     math.invm (8|M0) (eo)f0.0 r50.mme0<1>:f r50.nomme<8;8,1>:f r17.nomme<8;8,1>:f {$7}
(W)     sync.nop null                                                                {$7.dst}
(W)     math.invm (8|M0) (eo)f0.0 r50.mme0<1>:f r50.nomme<8;8,1>:f r17.nomme<8;8,1>:f {$0}
(W)     sync.nop null                                                                {$0.dst}
(W)     math.invm (8|M0) (eo)f0.0 r50.mme0<1>:f r50.nomme<8;8,1>:f r17.nomme<8;8,1>:f {$1}
(W)     sync.nop null                                                                {$1.dst}
(W)     math.invm (8|M0) (eo)f0.0 r50.mme0<1>:f r50.nomme<8;8,1>:f r17.nomme<8;8,1>:f {$2}
(W)     sync.nop null                                                                {$2.dst}
(W)     math.invm (8|M0) (eo)f0.0 r50.mme0<1>:f r50.nomme<8;8,1>:f r17.nomme<8;8,1>:f {$3}
(W)     sync.nop null                                                                {$3.dst}
(W)     math.invm (8|M0) (eo)f0.0 r50.mme0<1>:f r50.nomme<8;8,1>:f r17.nomme<8;8,1>:f {$4}
(W)     sync.nop null                                                                {$4.dst}
(W)     math.invm (8|M0) (eo)f0.0 r50.mme0<1>:f r50.nomme<8;8,1>:f r17.nomme<8;8,1>:f {$5}
(W)     sync.nop null                                                                {$5.dst}
(W)     math.invm (8|M0) (eo)f0.0 r50.mme0<1>:f r50.nomme<8;8,1>:f r17.nomme<8;8,1>:f {$6}
(W)     sync.nop null                                                                {$6.dst}
(W)     math.invm (8|M0) (eo)f0.0 r50.mme0<1>:f r50.nomme<8;8,1>:f r17.nomme<8;8,1>:f {$7}
(W)     add (1|M0)               r30.0<1>:ud   r30.0<0;1,0>:ud   0x1:uw              {A@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r30.0<0;1,0>:ud   0x4000:uw           {A@1}
(W&f1.0) while (1|M0)                          L1030
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r113.6<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// slot 31: math.rsqtm, a chain
(W)     sync.allwr null
(W)     mov (8|M0)               r50.0<1>:f    r16.0<1;1,0>:f                        {A@1}
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r30.0<1>:ud   0x0:ud                                {A@1}
L1031:
(W)     sync.nop null                                                                {$7.dst}
(W)     math.rsqtm (8|M0) (eo)f0.0 r50.mme0<1>:f r50.nomme<8;8,1>:f                  {$0}
(W)     sync.nop null                                                                {$0.dst}
(W)     math.rsqtm (8|M0) (eo)f0.0 r50.mme0<1>:f r50.nomme<8;8,1>:f                  {$1}
(W)     sync.nop null                                                                {$1.dst}
(W)     math.rsqtm (8|M0) (eo)f0.0 r50.mme0<1>:f r50.nomme<8;8,1>:f                  {$2}
(W)     sync.nop null                                                                {$2.dst}
(W)     math.rsqtm (8|M0) (eo)f0.0 r50.mme0<1>:f r50.nomme<8;8,1>:f                  {$3}
(W)     sync.nop null                                                                {$3.dst}
(W)     math.rsqtm (8|M0) (eo)f0.0 r50.mme0<1>:f r50.nomme<8;8,1>:f                  {$4}
(W)     sync.nop null                                                                {$4.dst}
(W)     math.rsqtm (8|M0) (eo)f0.0 r50.mme0<1>:f r50.nomme<8;8,1>:f                  {$5}
(W)     sync.nop null                                                                {$5.dst}
(W)     math.rsqtm (8|M0) (eo)f0.0 r50.mme0<1>:f r50.nomme<8;8,1>:f                  {$6}
(W)     sync.nop null                                                                {$6.dst}
(W)     math.rsqtm (8|M0) (eo)f0.0 r50.mme0<1>:f r50.nomme<8;8,1>:f                  {$7}
(W)     sync.nop null                                                                {$7.dst}
(W)     math.rsqtm (8|M0) (eo)f0.0 r50.mme0<1>:f r50.nomme<8;8,1>:f                  {$0}
(W)     sync.nop null                                                                {$0.dst}
(W)     math.rsqtm (8|M0) (eo)f0.0 r50.mme0<1>:f r50.nomme<8;8,1>:f                  {$1}
(W)     sync.nop null                                                                {$1.dst}
(W)     math.rsqtm (8|M0) (eo)f0.0 r50.mme0<1>:f r50.nomme<8;8,1>:f                  {$2}
(W)     sync.nop null                                                                {$2.dst}
(W)     math.rsqtm (8|M0) (eo)f0.0 r50.mme0<1>:f r50.nomme<8;8,1>:f                  {$3}
(W)     sync.nop null                                                                {$3.dst}
(W)     math.rsqtm (8|M0) (eo)f0.0 r50.mme0<1>:f r50.nomme<8;8,1>:f                  {$4}
(W)     sync.nop null                                                                {$4.dst}
(W)     math.rsqtm (8|M0) (eo)f0.0 r50.mme0<1>:f r50.nomme<8;8,1>:f                  {$5}
(W)     sync.nop null                                                                {$5.dst}
(W)     math.rsqtm (8|M0) (eo)f0.0 r50.mme0<1>:f r50.nomme<8;8,1>:f                  {$6}
(W)     sync.nop null                                                                {$6.dst}
(W)     math.rsqtm (8|M0) (eo)f0.0 r50.mme0<1>:f r50.nomme<8;8,1>:f                  {$7}
(W)     add (1|M0)               r30.0<1>:ud   r30.0<0;1,0>:ud   0x1:uw              {A@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r30.0<0;1,0>:ud   0x4000:uw           {A@1}
(W&f1.0) while (1|M0)                          L1031
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r113.7<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

// slot 32: madm, a chain through src0
(W)     sync.allwr null
(W)     mov (8|M0)               r50.0<1>:f    r16.0<1;1,0>:f                        {A@1}
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$10}
(W)     sync.bar null
(W)     mov (1|M0)               r100.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r30.0<1>:ud   0x0:ud                                {A@1}
L1032:
(W)     madm (8|M0)              r50.mme0<1>:f r50.nomme<1;0>:f  r19.nomme<1;0>:f  r18.nomme<1>:f {A@1}
(W)     madm (8|M0)              r50.mme0<1>:f r50.nomme<1;0>:f  r19.nomme<1;0>:f  r18.nomme<1>:f {A@1}
(W)     madm (8|M0)              r50.mme0<1>:f r50.nomme<1;0>:f  r19.nomme<1;0>:f  r18.nomme<1>:f {A@1}
(W)     madm (8|M0)              r50.mme0<1>:f r50.nomme<1;0>:f  r19.nomme<1;0>:f  r18.nomme<1>:f {A@1}
(W)     madm (8|M0)              r50.mme0<1>:f r50.nomme<1;0>:f  r19.nomme<1;0>:f  r18.nomme<1>:f {A@1}
(W)     madm (8|M0)              r50.mme0<1>:f r50.nomme<1;0>:f  r19.nomme<1;0>:f  r18.nomme<1>:f {A@1}
(W)     madm (8|M0)              r50.mme0<1>:f r50.nomme<1;0>:f  r19.nomme<1;0>:f  r18.nomme<1>:f {A@1}
(W)     madm (8|M0)              r50.mme0<1>:f r50.nomme<1;0>:f  r19.nomme<1;0>:f  r18.nomme<1>:f {A@1}
(W)     madm (8|M0)              r50.mme0<1>:f r50.nomme<1;0>:f  r19.nomme<1;0>:f  r18.nomme<1>:f {A@1}
(W)     madm (8|M0)              r50.mme0<1>:f r50.nomme<1;0>:f  r19.nomme<1;0>:f  r18.nomme<1>:f {A@1}
(W)     madm (8|M0)              r50.mme0<1>:f r50.nomme<1;0>:f  r19.nomme<1;0>:f  r18.nomme<1>:f {A@1}
(W)     madm (8|M0)              r50.mme0<1>:f r50.nomme<1;0>:f  r19.nomme<1;0>:f  r18.nomme<1>:f {A@1}
(W)     madm (8|M0)              r50.mme0<1>:f r50.nomme<1;0>:f  r19.nomme<1;0>:f  r18.nomme<1>:f {A@1}
(W)     madm (8|M0)              r50.mme0<1>:f r50.nomme<1;0>:f  r19.nomme<1;0>:f  r18.nomme<1>:f {A@1}
(W)     madm (8|M0)              r50.mme0<1>:f r50.nomme<1;0>:f  r19.nomme<1;0>:f  r18.nomme<1>:f {A@1}
(W)     madm (8|M0)              r50.mme0<1>:f r50.nomme<1;0>:f  r19.nomme<1;0>:f  r18.nomme<1>:f {A@1}
(W)     add (1|M0)               r30.0<1>:ud   r30.0<0;1,0>:ud   0x1:uw              {A@1}
(W)     cmp (1|M0)   (lt)f1.0    null<1>:ud    r30.0<0;1,0>:ud   0x4000:uw           {A@1}
(W&f1.0) while (1|M0)                          L1032
(W)     sync.allwr null
(W)     mov (1|M0)               r101.0<1>:ud  tm0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r114.0<1>:d   r101.0<0;1,0>:d   -r100.0<0;1,0>:d    {A@1}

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
