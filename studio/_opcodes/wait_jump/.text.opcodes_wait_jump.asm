// opcodes_wait_jump: does a taken jump give a register write time, or does the read behind it need the wait? Each slot runs
// 1,000 rounds with one wait left out. Slots 0 and 7 leave it out with no jump in between: they show whether this kernel can
// see a missing wait at all. Written by hand (tool/flow.cpp).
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
(W)     mov (2|M0)               r3.0<1>:ud    r5.2<1;1,0>:ud
(W)     mov (8|M0)               r40.0<1>:d    0:w                                     {A@1}
(W)     mov (8|M0)               r41.0<1>:d    0:w
(W)     mov (8|M0)               r42.0<1>:f    0.0:f
(W)     mov (8|M0)               r43.0<1>:d    0:w
(W)     mov (8|M0)               r44.0<1>:d    0:w
(W)     mov (8|M0)               r45.0<1>:d    0:w
(W)     mov (8|M0)               r46.0<1>:d    0:w
(W)     mov (8|M0)               r47.0<1>:d    0:w
(W)     mov (8|M0)               r48.0<1>:d    0:w
(W)     mov (8|M0)               r49.0<1>:d    0:w
(W)     mov (8|M0)               r50.0<1>:d    0:w
(W)     mov (8|M0)               r51.0<1>:d    0:w
(W)     mov (8|M0)               r52.0<1>:d    0:w
(W)     mov (8|M0)               r53.0<1>:d    0:w
(W)     mov (8|M0)               r54.0<1>:d    0:w
(W)     mov (8|M0)               r55.0<1>:d    0:w

// slot 0: control. The read is the next instruction after the write, with no wait and no jump. Right: 500500.
(W)     mov (8|M0)               r60.0<1>:d    0:w                                     {A@1}
(W)     mov (8|M0)               r61.0<1>:d    0:w
L10:
        sync.nop                             null                             {A@1}
(W)     add (8|M0)               r60.0<1>:d    r60.0<8;8,1>:d    1:w
(W)     mov (8|M0)               r62.0<1>:d    r60.0<8;8,1>:d
(W)     add (8|M0)               r40.0<1>:d    r40.0<8;8,1>:d    r62.0<8;8,1>:d        {I@1}
(W)     add (8|M0)               r61.0<1>:d    r61.0<8;8,1>:d    1:w                   {A@1}
(W)     cmp (8|M0) (lt)f0.0      null<1>:d     r61.0<8;8,1>:d    1000:w                {I@1}
(W&f0.0) jmpi                                  L10

// slot 1: an integer write last before a `jmpi` back, read first behind the label. Right: 499500.
(W)     mov (8|M0)               r60.0<1>:d    0:w                                     {A@1}
(W)     mov (8|M0)               r61.0<1>:d    0:w
        sync.nop                             null                             {A@1}
L11:
(W)     mov (8|M0)               r62.0<1>:d    r60.0<8;8,1>:d
(W)     add (8|M0)               r41.0<1>:d    r41.0<8;8,1>:d    r62.0<8;8,1>:d        {I@1}
(W)     add (8|M0)               r61.0<1>:d    r61.0<8;8,1>:d    1:w                   {A@1}
(W)     cmp (8|M0) (lt)f0.0      null<1>:d     r61.0<8;8,1>:d    1000:w                {I@1}
        sync.nop                             null                             {A@1}
(W)     add (8|M0)               r60.0<1>:d    r60.0<8;8,1>:d    1:w
(W&f0.0) jmpi                                  L11

// slot 2: the same with float instructions. Right: 499500.0 as bits.
(W)     mov (8|M0)               r64.0<1>:f    0.0:f                                   {A@1}
(W)     mov (8|M0)               r61.0<1>:d    0:w
        sync.nop                             null                             {A@1}
L12:
(W)     mov (8|M0)               r66.0<1>:f    r64.0<8;8,1>:f
(W)     add (8|M0)               r42.0<1>:f    r42.0<8;8,1>:f    r66.0<8;8,1>:f        {F@1}
(W)     add (8|M0)               r61.0<1>:d    r61.0<8;8,1>:d    1:w                   {A@1}
(W)     cmp (8|M0) (lt)f0.0      null<1>:d     r61.0<8;8,1>:d    1000:w                {I@1}
        sync.nop                             null                             {A@1}
(W)     add (8|M0)               r64.0<1>:f    r64.0<8;8,1>:f    1.0:f
(W&f0.0) jmpi                                  L12

// slot 3: written by the float pipe, read by the integer pipe behind the jump. Right: 499500.
(W)     mov (8|M0)               r64.0<1>:f    0.0:f                                   {A@1}
(W)     mov (8|M0)               r61.0<1>:d    0:w
        sync.nop                             null                             {A@1}
L13:
(W)     mov (8|M0)               r62.0<1>:d    r64.0<8;8,1>:f
(W)     add (8|M0)               r43.0<1>:d    r43.0<8;8,1>:d    r62.0<8;8,1>:d        {I@1}
(W)     add (8|M0)               r61.0<1>:d    r61.0<8;8,1>:d    1:w                   {A@1}
(W)     cmp (8|M0) (lt)f0.0      null<1>:d     r61.0<8;8,1>:d    1000:w                {I@1}
        sync.nop                             null                             {A@1}
(W)     add (8|M0)               r64.0<1>:f    r64.0<8;8,1>:f    1.0:f
(W&f0.0) jmpi                                  L13

// slot 4: as slot 1, back by `while`. Right: 499500.
(W)     mov (8|M0)               r60.0<1>:d    0:w                                     {A@1}
(W)     mov (8|M0)               r61.0<1>:d    0:w
        sync.nop                             null                             {A@1}
L14:
        mov (8|M0)               r62.0<1>:d    r60.0<8;8,1>:d
        add (8|M0)               r44.0<1>:d    r44.0<8;8,1>:d    r62.0<8;8,1>:d        {I@1}
        add (8|M0)               r61.0<1>:d    r61.0<8;8,1>:d    1:w                   {A@1}
        cmp (8|M0) (lt)f0.0      null<1>:d     r61.0<8;8,1>:d    1000:w                {I@1}
        sync.nop                             null                             {A@1}
        add (8|M0)               r60.0<1>:d    r60.0<8;8,1>:d    1:w
(f0.0)  while (8|M0)             L14

// slot 5: a taken `jmpi` forward between the write and the read, inside a loop whose jump back is waited for. Right: 500500.
(W)     mov (8|M0)               r60.0<1>:d    0:w                                     {A@1}
(W)     mov (8|M0)               r61.0<1>:d    0:w
L15:
        sync.nop                             null                             {A@1}
(W)     add (8|M0)               r60.0<1>:d    r60.0<8;8,1>:d    1:w
(W)     jmpi                                   L16
(W)     add (8|M0)               r63.0<1>:d    r63.0<8;8,1>:d    1:w                   {A@1}
L16:
(W)     mov (8|M0)               r62.0<1>:d    r60.0<8;8,1>:d
(W)     add (8|M0)               r45.0<1>:d    r45.0<8;8,1>:d    r62.0<8;8,1>:d        {I@1}
(W)     add (8|M0)               r61.0<1>:d    r61.0<8;8,1>:d    1:w                   {A@1}
(W)     cmp (8|M0) (lt)f0.0      null<1>:d     r61.0<8;8,1>:d    1000:w                {I@1}
(W&f0.0) jmpi                                  L15

// slot 6: the same with a `goto` that every lane takes. Right: 500500.
(W)     mov (8|M0)               r60.0<1>:d    0:w                                     {A@1}
(W)     mov (8|M0)               r61.0<1>:d    0:w
L17:
        sync.nop                             null                             {A@1}
        cmp (8|M0) (ge)f0.1      null<1>:d     r61.0<8;8,1>:d    0:w                   {I@1}
        add (8|M0)               r60.0<1>:d    r60.0<8;8,1>:d    1:w
(f0.1)  goto (8|M0)              L18           L18
        add (8|M0)               r63.0<1>:d    r63.0<8;8,1>:d    1:w                   {A@1}
L18:
        join (8|M0)              L19
L19:
        mov (8|M0)               r62.0<1>:d    r60.0<8;8,1>:d
        add (8|M0)               r46.0<1>:d    r46.0<8;8,1>:d    r62.0<8;8,1>:d        {I@1}
        add (8|M0)               r61.0<1>:d    r61.0<8;8,1>:d    1:w                   {A@1}
        cmp (8|M0) (lt)f0.0      null<1>:d     r61.0<8;8,1>:d    1000:w                {I@1}
(W&f0.0) jmpi                                  L17

// slot 7: control for slot 3: float write, integer read next, no jump. Right: 500500.
(W)     mov (8|M0)               r64.0<1>:f    0.0:f                                   {A@1}
(W)     mov (8|M0)               r61.0<1>:d    0:w
L20:
        sync.nop                             null                             {A@1}
(W)     add (8|M0)               r64.0<1>:f    r64.0<8;8,1>:f    1.0:f
(W)     mov (8|M0)               r62.0<1>:d    r64.0<8;8,1>:f
(W)     add (8|M0)               r47.0<1>:d    r47.0<8;8,1>:d    r62.0<8;8,1>:d        {I@1}
(W)     add (8|M0)               r61.0<1>:d    r61.0<8;8,1>:d    1:w                   {A@1}
(W)     cmp (8|M0) (lt)f0.0      null<1>:d     r61.0<8;8,1>:d    1000:w                {I@1}
(W&f0.0) jmpi                                  L20

// slots 8-15: controls without a jump. As slot 0, with 1, 2, 3, 4, 5, 6, 8 and 10 instructions between the write and the
// read. The distance at which they turn right is what the hardware covers by itself. Right: 500500.

// slot 8: 1 between
(W)     mov (8|M0)               r60.0<1>:d    0:w                                     {A@1}
(W)     mov (8|M0)               r61.0<1>:d    0:w
L30:
        sync.nop                             null                             {A@1}
(W)     add (8|M0)               r60.0<1>:d    r60.0<8;8,1>:d    1:w
(W)     mov (8|M0)               r70.0<1>:d    0:w
(W)     mov (8|M0)               r62.0<1>:d    r60.0<8;8,1>:d
(W)     add (8|M0)               r48.0<1>:d    r48.0<8;8,1>:d    r62.0<8;8,1>:d        {I@1}
(W)     add (8|M0)               r61.0<1>:d    r61.0<8;8,1>:d    1:w                   {A@1}
(W)     cmp (8|M0) (lt)f0.0      null<1>:d     r61.0<8;8,1>:d    1000:w                {I@1}
(W&f0.0) jmpi                                  L30

// slot 9: 2 between
(W)     mov (8|M0)               r60.0<1>:d    0:w                                     {A@1}
(W)     mov (8|M0)               r61.0<1>:d    0:w
L31:
        sync.nop                             null                             {A@1}
(W)     add (8|M0)               r60.0<1>:d    r60.0<8;8,1>:d    1:w
(W)     mov (8|M0)               r70.0<1>:d    0:w
(W)     mov (8|M0)               r71.0<1>:d    0:w
(W)     mov (8|M0)               r62.0<1>:d    r60.0<8;8,1>:d
(W)     add (8|M0)               r49.0<1>:d    r49.0<8;8,1>:d    r62.0<8;8,1>:d        {I@1}
(W)     add (8|M0)               r61.0<1>:d    r61.0<8;8,1>:d    1:w                   {A@1}
(W)     cmp (8|M0) (lt)f0.0      null<1>:d     r61.0<8;8,1>:d    1000:w                {I@1}
(W&f0.0) jmpi                                  L31

// slot 10: 3 between
(W)     mov (8|M0)               r60.0<1>:d    0:w                                     {A@1}
(W)     mov (8|M0)               r61.0<1>:d    0:w
L32:
        sync.nop                             null                             {A@1}
(W)     add (8|M0)               r60.0<1>:d    r60.0<8;8,1>:d    1:w
(W)     mov (8|M0)               r70.0<1>:d    0:w
(W)     mov (8|M0)               r71.0<1>:d    0:w
(W)     mov (8|M0)               r72.0<1>:d    0:w
(W)     mov (8|M0)               r62.0<1>:d    r60.0<8;8,1>:d
(W)     add (8|M0)               r50.0<1>:d    r50.0<8;8,1>:d    r62.0<8;8,1>:d        {I@1}
(W)     add (8|M0)               r61.0<1>:d    r61.0<8;8,1>:d    1:w                   {A@1}
(W)     cmp (8|M0) (lt)f0.0      null<1>:d     r61.0<8;8,1>:d    1000:w                {I@1}
(W&f0.0) jmpi                                  L32

// slot 11: 4 between
(W)     mov (8|M0)               r60.0<1>:d    0:w                                     {A@1}
(W)     mov (8|M0)               r61.0<1>:d    0:w
L33:
        sync.nop                             null                             {A@1}
(W)     add (8|M0)               r60.0<1>:d    r60.0<8;8,1>:d    1:w
(W)     mov (8|M0)               r70.0<1>:d    0:w
(W)     mov (8|M0)               r71.0<1>:d    0:w
(W)     mov (8|M0)               r72.0<1>:d    0:w
(W)     mov (8|M0)               r73.0<1>:d    0:w
(W)     mov (8|M0)               r62.0<1>:d    r60.0<8;8,1>:d
(W)     add (8|M0)               r51.0<1>:d    r51.0<8;8,1>:d    r62.0<8;8,1>:d        {I@1}
(W)     add (8|M0)               r61.0<1>:d    r61.0<8;8,1>:d    1:w                   {A@1}
(W)     cmp (8|M0) (lt)f0.0      null<1>:d     r61.0<8;8,1>:d    1000:w                {I@1}
(W&f0.0) jmpi                                  L33

// slot 12: 5 between
(W)     mov (8|M0)               r60.0<1>:d    0:w                                     {A@1}
(W)     mov (8|M0)               r61.0<1>:d    0:w
L34:
        sync.nop                             null                             {A@1}
(W)     add (8|M0)               r60.0<1>:d    r60.0<8;8,1>:d    1:w
(W)     mov (8|M0)               r70.0<1>:d    0:w
(W)     mov (8|M0)               r71.0<1>:d    0:w
(W)     mov (8|M0)               r72.0<1>:d    0:w
(W)     mov (8|M0)               r73.0<1>:d    0:w
(W)     mov (8|M0)               r74.0<1>:d    0:w
(W)     mov (8|M0)               r62.0<1>:d    r60.0<8;8,1>:d
(W)     add (8|M0)               r52.0<1>:d    r52.0<8;8,1>:d    r62.0<8;8,1>:d        {I@1}
(W)     add (8|M0)               r61.0<1>:d    r61.0<8;8,1>:d    1:w                   {A@1}
(W)     cmp (8|M0) (lt)f0.0      null<1>:d     r61.0<8;8,1>:d    1000:w                {I@1}
(W&f0.0) jmpi                                  L34

// slot 13: 6 between
(W)     mov (8|M0)               r60.0<1>:d    0:w                                     {A@1}
(W)     mov (8|M0)               r61.0<1>:d    0:w
L35:
        sync.nop                             null                             {A@1}
(W)     add (8|M0)               r60.0<1>:d    r60.0<8;8,1>:d    1:w
(W)     mov (8|M0)               r70.0<1>:d    0:w
(W)     mov (8|M0)               r71.0<1>:d    0:w
(W)     mov (8|M0)               r72.0<1>:d    0:w
(W)     mov (8|M0)               r73.0<1>:d    0:w
(W)     mov (8|M0)               r74.0<1>:d    0:w
(W)     mov (8|M0)               r75.0<1>:d    0:w
(W)     mov (8|M0)               r62.0<1>:d    r60.0<8;8,1>:d
(W)     add (8|M0)               r53.0<1>:d    r53.0<8;8,1>:d    r62.0<8;8,1>:d        {I@1}
(W)     add (8|M0)               r61.0<1>:d    r61.0<8;8,1>:d    1:w                   {A@1}
(W)     cmp (8|M0) (lt)f0.0      null<1>:d     r61.0<8;8,1>:d    1000:w                {I@1}
(W&f0.0) jmpi                                  L35

// slot 14: 8 between
(W)     mov (8|M0)               r60.0<1>:d    0:w                                     {A@1}
(W)     mov (8|M0)               r61.0<1>:d    0:w
L36:
        sync.nop                             null                             {A@1}
(W)     add (8|M0)               r60.0<1>:d    r60.0<8;8,1>:d    1:w
(W)     mov (8|M0)               r70.0<1>:d    0:w
(W)     mov (8|M0)               r71.0<1>:d    0:w
(W)     mov (8|M0)               r72.0<1>:d    0:w
(W)     mov (8|M0)               r73.0<1>:d    0:w
(W)     mov (8|M0)               r74.0<1>:d    0:w
(W)     mov (8|M0)               r75.0<1>:d    0:w
(W)     mov (8|M0)               r76.0<1>:d    0:w
(W)     mov (8|M0)               r77.0<1>:d    0:w
(W)     mov (8|M0)               r62.0<1>:d    r60.0<8;8,1>:d
(W)     add (8|M0)               r54.0<1>:d    r54.0<8;8,1>:d    r62.0<8;8,1>:d        {I@1}
(W)     add (8|M0)               r61.0<1>:d    r61.0<8;8,1>:d    1:w                   {A@1}
(W)     cmp (8|M0) (lt)f0.0      null<1>:d     r61.0<8;8,1>:d    1000:w                {I@1}
(W&f0.0) jmpi                                  L36

// slot 15: 10 between
(W)     mov (8|M0)               r60.0<1>:d    0:w                                     {A@1}
(W)     mov (8|M0)               r61.0<1>:d    0:w
L37:
        sync.nop                             null                             {A@1}
(W)     add (8|M0)               r60.0<1>:d    r60.0<8;8,1>:d    1:w
(W)     mov (8|M0)               r70.0<1>:d    0:w
(W)     mov (8|M0)               r71.0<1>:d    0:w
(W)     mov (8|M0)               r72.0<1>:d    0:w
(W)     mov (8|M0)               r73.0<1>:d    0:w
(W)     mov (8|M0)               r74.0<1>:d    0:w
(W)     mov (8|M0)               r75.0<1>:d    0:w
(W)     mov (8|M0)               r76.0<1>:d    0:w
(W)     mov (8|M0)               r77.0<1>:d    0:w
(W)     mov (8|M0)               r78.0<1>:d    0:w
(W)     mov (8|M0)               r79.0<1>:d    0:w
(W)     mov (8|M0)               r62.0<1>:d    r60.0<8;8,1>:d
(W)     add (8|M0)               r55.0<1>:d    r55.0<8;8,1>:d    r62.0<8;8,1>:d        {I@1}
(W)     add (8|M0)               r61.0<1>:d    r61.0<8;8,1>:d    1:w                   {A@1}
(W)     cmp (8|M0) (lt)f0.0      null<1>:d     r61.0<8;8,1>:d    1000:w                {I@1}
(W&f0.0) jmpi                                  L37

        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r3      r40:4   0x0            0x0200E584           {A@1,$0}
(W)     add (1|M0)               r3.0<1>:ud    r3.0<0;1,0>:ud    128:w                 {$0.src}
(W)     send.ugm (1|M0)          null     r3      r44:4   0x0            0x0200E584           {A@1,$1}
(W)     add (1|M0)               r3.0<1>:ud    r3.0<0;1,0>:ud    128:w                 {$1.src}
(W)     send.ugm (1|M0)          null     r3      r48:4   0x0            0x0200E584           {A@1,$2}
(W)     add (1|M0)               r3.0<1>:ud    r3.0<0;1,0>:ud    128:w                 {$2.src}
(W)     send.ugm (1|M0)          null     r3      r52:4   0x0            0x0200E584           {A@1,$3}
(W)     sync.allwr null
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT}
        illegal
        illegal
        illegal
        illegal
