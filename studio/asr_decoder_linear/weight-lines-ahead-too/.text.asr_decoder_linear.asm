L0:
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     and (1|M0)               r255.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x60:ud              {I@2}
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mad (1|M0)               r255.2<1>:ud  r255.2<0;0>:ud    r255.0<0;0>:uw    0x60:uw              {I@1}
(W)     mov (8|M0)               r4.0<1>:ud    r1.0<1;1,0>:ud
(W)     send.dc0 (8|M0)          r1       r255    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x40:uw              {$0.src}
(W)     send.dc0 (8|M0)          r3       r255    null:0  0x0            0x021842FD           {A@1,$1} // wr:1h+0, rd:1; oword aligned block read x2
        nop
        nop
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud                              {$1.src}
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r5       r255    null:0  0x0            0x022843FD           {A@1,$2} // wr:1h+0, rd:2; oword aligned block read x4
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x40:uw              {$2.src}
(W)     send.dc0 (8|M0)          r7       r255    null:0  0x0            0x021842FD           {A@1,$3} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r117.0<1>:ud  r0.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.allwr ($0,$1,$2,$3)
// r5: work, hidden, values pointers, first, rows. r6: mode, step, buffer offsets, surfaces input/weights/work.
// r7: surfaces hidden, values. r8.0 part, r8.1 part*8, r8.2 first output channel, r8.3 first row,
// r8.4 rows-1, r8.5 input pairs, r8.6 output channels, r8.7 weight byte address of the thread's channels.
(W)     mov (1|M0)               r8.0<1>:ud    r2.0<0;1,0>:uw                       {A@1}
(W)     shl (1|M0)               r8.1<1>:d     r8.0<0;1,0>:d     3:w                  {A@1}
(W)     cmp (1|M0)    (ne)f1.1   null<1>:ud    r6.1<0;1,0>:ud    0:w
        // Prompts take the row tiles on grid axis x and the channel tiles on z; steps have channel tiles on x.
(W)     mov (1|M0)               r8.2<1>:d     r117.7<0;1,0>:d
(W&f1.1) mov (1|M0)              r8.2<1>:d     r117.1<0;1,0>:d
(W)     mov (1|M0)               r10.4<1>:d    r8.2<0;1,0>:d                        {A@1}
(W)     shl (1|M0)               r8.3<1>:d     r117.1<0;1,0>:d   4:w                  {A@1}
(W)     add (1|M0)               r8.4<1>:d     r5.7<0;1,0>:d     -1:w
(W)     shl (1|M0)               r8.7<1>:d     r8.2<0;1,0>:d     12:w                 {A@1}
(W)     shl (1|M0)               r10.0<1>:d    r8.0<0;1,0>:d     5:w                  {A@1}
(W)     add (1|M0)               r8.7<1>:d     r8.7<0;1,0>:d     r10.0<0;1,0>:d       {A@1}
(W)     shl (1|M0)               r8.2<1>:d     r8.2<0;1,0>:d     6:w                  {A@1}
(W)     add (1|M0)               r8.2<1>:d     r8.2<0;1,0>:d     r8.1<0;1,0>:d        {A@1}
(W)     mov (1|M0)               r8.5<1>:ud    512:uw
(W)     mov (1|M0)               r8.6<1>:ud    1024:uw
(W)     cmp (1|M0)    (eq)f0.0   null<1>:ud    r6.0<0;1,0>:ud    0:w
(W&f0.0) mov (1|M0)              r8.6<1>:ud    4096:uw                              {A@1}
(W)     cmp (1|M0)    (eq)f0.0   null<1>:ud    r6.0<0;1,0>:ud    1:w
(W&f0.0) mov (1|M0)              r8.5<1>:ud    1024:uw                              {A@1}
(W)     cmp (1|M0)    (eq)f0.0   null<1>:ud    r6.0<0;1,0>:ud    2:w
(W&f0.0) mov (1|M0)              r8.6<1>:ud    6144:uw                              {A@1}
(W)     cmp (1|M0)    (eq)f0.0   null<1>:ud    r6.0<0;1,0>:ud    3:w
(W&f0.0) mov (1|M0)              r8.5<1>:ud    1536:uw                              {A@1}
// r19.0 partial blocks, r19.1 load rounds left, r19.2 loop count, r19.3 bytes of weights per 16 input pairs,
// r19.4 bytes of one input row, r19.5 twice r19.3, r19.6 output surface, r19.7 output byte base.
(W)     shl (1|M0)               r19.3<1>:d    r8.6<0;1,0>:d     6:w                  {A@1}
(W)     shl (1|M0)               r19.4<1>:d    r8.5<0;1,0>:d     2:w
(W)     shl (1|M0)               r19.5<1>:d    r19.3<0;1,0>:d    1:w                  {A@1}
// Output surface, byte base and row stride (r10.0).
(W)     shl (1|M0)               r10.1<1>:d    r8.2<0;1,0>:d     1:w                  {A@1}
(W)     shl (1|M0)               r10.2<1>:d    r5.6<0;1,0>:d     11:w
(W)     add (1|M0)               r10.3<1>:d    r10.1<0;1,0>:d    r10.2<0;1,0>:d       {A@1}
(W)     mov (1|M0)               r19.6<1>:ud   r7.0<0;1,0>:ud
(W)     add (1|M0)               r19.7<1>:d    r6.3<0;1,0>:d     r10.3<0;1,0>:d       {A@1}
(W)     mov (1|M0)               r10.0<1>:ud   2048:uw
(W)     cmp (1|M0)    (eq)f0.0   null<1>:ud    r6.0<0;1,0>:ud    2:w
(W&f0.0) mov (1|M0)              r19.6<1>:ud   r6.7<0;1,0>:ud
(W&f0.0) add (1|M0)              r19.7<1>:d    r6.2<0;1,0>:d     r10.1<0;1,0>:d       {A@1}
(W&f0.0) mov (1|M0)              r10.0<1>:ud   12288:uw
(W)     cmp (1|M0)    (eq)f0.0   null<1>:ud    r6.0<0;1,0>:ud    0:w                  {A@1}
(W&~f0.0) jmpi                               Lsurf
(W)     mov (1|M0)               r19.6<1>:ud   r6.7<0;1,0>:ud
(W)     add (1|M0)               r19.7<1>:d    r6.2<0;1,0>:d     r10.1<0;1,0>:d       {A@1}
(W)     mov (1|M0)               r10.0<1>:ud   6144:uw
// Mode 0: channels from 3072 on are the values. The channel tile, not the thread, decides.
(W)     cmp (1|M0)    (ge)f1.0   null<1>:ud    r10.4<0;1,0>:ud   48:uw                {A@1}
(W&~f1.0) jmpi                               Lsurf
(W)     mov (1|M0)               r19.6<1>:ud   r7.1<0;1,0>:ud
(W)     add (1|M0)               r10.3<1>:d    r10.3<0;1,0>:d    -6144:w              {A@1}
(W)     add (1|M0)               r19.7<1>:d    r6.4<0;1,0>:d     r10.3<0;1,0>:d       {A@1}
(W)     mov (1|M0)               r10.0<1>:ud   2048:uw
Lsurf:
// r9: lane numbers.
(W)     mov (8|M0)               r18.0<1>:uw   0x76543210:v
(W)     mov (8|M0)               r9.0<1>:ud    r18.0<1;1,0>:uw                      {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               a0.1<1>:ud    r6.6<0;1,0>:ud                       {A@1}
(W&f1.1) jmpi                                Lstep

// Prompt: a thread takes 8 output channels of 16 rows. The lanes of a register are rows; the 8 channels are
// separate registers. Weight dwords hold input channels 2i and 2i+1; the gather's lanes are 8 of the 16 pairs.
// x addresses: r11 rows 0-7 and r12 rows 8-15 for pairs 0-7, r13 and r14 for pairs 8-15. Rows past the last repeat it.
(W)     add (8|M0)               r11.0<1>:d    r9.0<1;1,0>:d     r8.3<0;1,0>:d        {A@1}
(W)     add (8|M0)               r12.0<1>:d    r11.0<1;1,0>:d    8:w                  {A@1}
(W)     sel (8|M0)    (lt)f0.0   r11.0<1>:d    r11.0<1;1,0>:d    r8.4<0;1,0>:d        {A@1}
(W)     sel (8|M0)    (lt)f0.0   r12.0<1>:d    r12.0<1;1,0>:d    r8.4<0;1,0>:d        {A@1}
(W)     mul (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    r19.8<0;1,0>:uw      {A@1}
(W)     mul (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    r19.8<0;1,0>:uw      {A@1}
(W)     add (8|M0)               r13.0<1>:d    r11.0<1;1,0>:d    32:w                 {A@1}
(W)     add (8|M0)               r14.0<1>:d    r12.0<1;1,0>:d    32:w                 {A@1}
// weight addresses: r15 pairs 0-7, r16 pairs 8-15.
(W)     shl (8|M0)               r15.0<1>:d    r9.0<1;1,0>:d     8:w
(W)     add (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    r8.7<0;1,0>:d        {A@1}
(W)     add (8|M0)               r16.0<1>:d    r15.0<1;1,0>:d    2048:w               {A@1}
(W)     shr (1|M0)               r19.0<1>:ud   r8.5<0;1,0>:ud    9:w                  {A@1}
(W)     shr (1|M0)               r19.1<1>:ud   r8.5<0;1,0>:ud    4:w
(W)     add (1|M0)               r19.1<1>:d    r19.1<0;1,0>:d    -2:w                 {A@1}
// Lines read ahead, two rounds before they are gathered, so threads do not miss one line together. x: the eight
// threads of a group split the 16 rows, thread p takes the 64-byte pieces of rows 2p and 2p+1 (r248, clamped to the
// last row). Weights: threads p and p^1 share the lines (8 channels of 16 each); even p takes pairs 0-7, odd 8-15.
(W)     shl (1|M0)               r17.0<1>:d    r8.0<0;1,0>:d     1:w                  {A@1}
(W)     add (1|M0)               r17.0<1>:d    r17.0<0;1,0>:d    r8.3<0;1,0>:d        {A@1}
(W)     add (1|M0)               r18.0<1>:d    r17.0<0;1,0>:d    1:w                  {A@1}
(W)     sel (1|M0)    (lt)f1.0   r17.0<1>:d    r17.0<0;1,0>:d    r8.4<0;1,0>:d        {A@1}
(W)     sel (1|M0)    (lt)f1.0   r18.0<1>:d    r18.0<0;1,0>:d    r8.4<0;1,0>:d        {A@1}
(W)     mul (1|M0)               r17.0<1>:d    r17.0<0;1,0>:d    r19.8<0;1,0>:uw      {A@1}
(W)     mul (1|M0)               r18.0<1>:d    r18.0<0;1,0>:d    r19.8<0;1,0>:uw      {A@1}
(W)     add (1|M0)               r17.0<1>:d    r17.0<0;1,0>:d    192:w                {A@1}
(W)     add (1|M0)               r18.0<1>:d    r18.0<0;1,0>:d    192:w                {A@1}
(W)     mov (8|M0)               r248.0<1>:d   r18.0<0;1,0>:d                         {A@1}
(W)     mov (1|M0)               r248.0<1>:d   r17.0<0;1,0>:d                         {A@1}
(W)     and (1|M0)               r250.0<1>:ud  r8.0<0;1,0>:ud    1:uw
(W)     shl (1|M0)               r250.0<1>:ud  r250.0<0;1,0>:ud  11:w                 {A@1}
(W)     mul (1|M0)               r250.1<1>:d   r19.3<0;1,0>:d    3:w
(W)     add (1|M0)               r250.0<1>:d   r250.0<0;1,0>:d   r250.1<0;1,0>:d      {A@1}
(W)     add (8|M0)               r249.0<1>:d   r15.0<1;1,0>:d    r250.0<0;1,0>:d      {A@1}
(W)     mov (16|M0)              r180.0<1>:f   0.0:f
(W)     mov (16|M0)              r182.0<1>:f   0.0:f
(W)     mov (16|M0)              r184.0<1>:f   0.0:f
(W)     mov (16|M0)              r186.0<1>:f   0.0:f
(W)     mov (16|M0)              r188.0<1>:f   0.0:f
(W)     mov (16|M0)              r190.0<1>:f   0.0:f
(W)     mov (16|M0)              r192.0<1>:f   0.0:f
(W)     mov (16|M0)              r194.0<1>:f   0.0:f
(W)     send.ugm (8|M0)          r20      r11     null:0  a0.0        0x22804500           {ExBSO,A@1,$0} // load.ugm.d32x8.a32
(W)     send.ugm (8|M0)          r28      r12     null:0  a0.0        0x22804500           {ExBSO,$1}
(W)     send.ugm (8|M0)          r36      r13     null:0  a0.0        0x22804500           {ExBSO,$2}
(W)     send.ugm (8|M0)          r44      r14     null:0  a0.0        0x22804500           {ExBSO,$3}
(W)     send.ugm (8|M0)          r52      r15     null:0  a0.1        0x22804500           {ExBSO,$4}
(W)     send.ugm (8|M0)          r60      r16     null:0  a0.1        0x22804500           {ExBSO,$5}
// The second buffer (r196-r243) holds the round after: two rounds are always under way.
        sync.allrd
(W)     add (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    64:w                 {A@1}
(W)     add (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    64:w
(W)     add (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    64:w
(W)     add (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    64:w
(W)     add (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    r19.3<0;1,0>:d
(W)     add (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    r19.3<0;1,0>:d
(W)     send.ugm (8|M0)          r196     r11     null:0  a0.0        0x22804500           {ExBSO,A@1,$6}
(W)     send.ugm (8|M0)          r204     r12     null:0  a0.0        0x22804500           {ExBSO,$7}
(W)     send.ugm (8|M0)          r212     r13     null:0  a0.0        0x22804500           {ExBSO,$8}
(W)     send.ugm (8|M0)          r220     r14     null:0  a0.0        0x22804500           {ExBSO,$9}
(W)     send.ugm (8|M0)          r228     r15     null:0  a0.1        0x22804500           {ExBSO,$10}
(W)     send.ugm (8|M0)          r236     r16     null:0  a0.1        0x22804500           {ExBSO,$11}
// One partial block of 512 pairs: its sums r164-r179 are added to the totals r180-r195.
Louter:
(W)     mov (16|M0)              r164.0<1>:f   0.0:f
(W)     mov (16|M0)              r166.0<1>:f   0.0:f
(W)     mov (16|M0)              r168.0<1>:f   0.0:f
(W)     mov (16|M0)              r170.0<1>:f   0.0:f
(W)     mov (16|M0)              r172.0<1>:f   0.0:f
(W)     mov (16|M0)              r174.0<1>:f   0.0:f
(W)     mov (16|M0)              r176.0<1>:f   0.0:f
(W)     mov (16|M0)              r178.0<1>:f   0.0:f
(W)     mov (1|M0)               r19.2<1>:ud   16:uw
// Two rounds a pass: the first from r20-r67, the second from r196-r243; the mads after Lmads serve both (r10.6).
Linner:
        sync.allwr ($0,$1,$2,$3,$4,$5)
        sync.nop                             null                             {A@1}
// Split the BF16 pairs: x low halves r68+2t (rows 0-7) and r69+2t (rows 8-15), high halves 32 registers on.
(W)     shl (8|M0)               r68.0<1>:d    r20.0<1;1,0>:d    16:w
(W)     and (8|M0)               r100.0<1>:d   r20.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r69.0<1>:d    r28.0<1;1,0>:d    16:w
(W)     and (8|M0)               r101.0<1>:d   r28.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r70.0<1>:d    r21.0<1;1,0>:d    16:w
(W)     and (8|M0)               r102.0<1>:d   r21.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r71.0<1>:d    r29.0<1;1,0>:d    16:w
(W)     and (8|M0)               r103.0<1>:d   r29.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r72.0<1>:d    r22.0<1;1,0>:d    16:w
(W)     and (8|M0)               r104.0<1>:d   r22.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r73.0<1>:d    r30.0<1;1,0>:d    16:w
(W)     and (8|M0)               r105.0<1>:d   r30.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r74.0<1>:d    r23.0<1;1,0>:d    16:w
(W)     and (8|M0)               r106.0<1>:d   r23.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r75.0<1>:d    r31.0<1;1,0>:d    16:w
(W)     and (8|M0)               r107.0<1>:d   r31.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r76.0<1>:d    r24.0<1;1,0>:d    16:w
(W)     and (8|M0)               r108.0<1>:d   r24.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r77.0<1>:d    r32.0<1;1,0>:d    16:w
(W)     and (8|M0)               r109.0<1>:d   r32.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r78.0<1>:d    r25.0<1;1,0>:d    16:w
(W)     and (8|M0)               r110.0<1>:d   r25.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r79.0<1>:d    r33.0<1;1,0>:d    16:w
(W)     and (8|M0)               r111.0<1>:d   r33.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r80.0<1>:d    r26.0<1;1,0>:d    16:w
(W)     and (8|M0)               r112.0<1>:d   r26.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r81.0<1>:d    r34.0<1;1,0>:d    16:w
(W)     and (8|M0)               r113.0<1>:d   r34.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r82.0<1>:d    r27.0<1;1,0>:d    16:w
(W)     and (8|M0)               r114.0<1>:d   r27.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r83.0<1>:d    r35.0<1;1,0>:d    16:w
(W)     and (8|M0)               r115.0<1>:d   r35.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r84.0<1>:d    r36.0<1;1,0>:d    16:w
(W)     and (8|M0)               r116.0<1>:d   r36.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r85.0<1>:d    r44.0<1;1,0>:d    16:w
(W)     and (8|M0)               r117.0<1>:d   r44.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r86.0<1>:d    r37.0<1;1,0>:d    16:w
(W)     and (8|M0)               r118.0<1>:d   r37.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r87.0<1>:d    r45.0<1;1,0>:d    16:w
(W)     and (8|M0)               r119.0<1>:d   r45.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r88.0<1>:d    r38.0<1;1,0>:d    16:w
(W)     and (8|M0)               r120.0<1>:d   r38.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r89.0<1>:d    r46.0<1;1,0>:d    16:w
(W)     and (8|M0)               r121.0<1>:d   r46.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r90.0<1>:d    r39.0<1;1,0>:d    16:w
(W)     and (8|M0)               r122.0<1>:d   r39.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r91.0<1>:d    r47.0<1;1,0>:d    16:w
(W)     and (8|M0)               r123.0<1>:d   r47.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r92.0<1>:d    r40.0<1;1,0>:d    16:w
(W)     and (8|M0)               r124.0<1>:d   r40.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r93.0<1>:d    r48.0<1;1,0>:d    16:w
(W)     and (8|M0)               r125.0<1>:d   r48.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r94.0<1>:d    r41.0<1;1,0>:d    16:w
(W)     and (8|M0)               r126.0<1>:d   r41.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r95.0<1>:d    r49.0<1;1,0>:d    16:w
(W)     and (8|M0)               r127.0<1>:d   r49.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r96.0<1>:d    r42.0<1;1,0>:d    16:w
(W)     and (8|M0)               r128.0<1>:d   r42.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r97.0<1>:d    r50.0<1;1,0>:d    16:w
(W)     and (8|M0)               r129.0<1>:d   r50.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r98.0<1>:d    r43.0<1;1,0>:d    16:w
(W)     and (8|M0)               r130.0<1>:d   r43.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r99.0<1>:d    r51.0<1;1,0>:d    16:w
(W)     and (8|M0)               r131.0<1>:d   r51.0<1;1,0>:d    -65536:d
// weights: register c is channel c, lane t is pair t (0-7 in r132/r148 on, 8-15 in r140/r156 on).
(W)     shl (16|M0)              r132.0<1>:d   r52.0<1;1,0>:d    16:w
(W)     shl (16|M0)              r134.0<1>:d   r54.0<1;1,0>:d    16:w
(W)     shl (16|M0)              r136.0<1>:d   r56.0<1;1,0>:d    16:w
(W)     shl (16|M0)              r138.0<1>:d   r58.0<1;1,0>:d    16:w
(W)     shl (16|M0)              r140.0<1>:d   r60.0<1;1,0>:d    16:w
(W)     shl (16|M0)              r142.0<1>:d   r62.0<1;1,0>:d    16:w
(W)     shl (16|M0)              r144.0<1>:d   r64.0<1;1,0>:d    16:w
(W)     shl (16|M0)              r146.0<1>:d   r66.0<1;1,0>:d    16:w
(W)     and (16|M0)              r148.0<1>:d   r52.0<1;1,0>:d    -65536:d
(W)     and (16|M0)              r150.0<1>:d   r54.0<1;1,0>:d    -65536:d
(W)     and (16|M0)              r152.0<1>:d   r56.0<1;1,0>:d    -65536:d
(W)     and (16|M0)              r154.0<1>:d   r58.0<1;1,0>:d    -65536:d
(W)     and (16|M0)              r156.0<1>:d   r60.0<1;1,0>:d    -65536:d
(W)     and (16|M0)              r158.0<1>:d   r62.0<1;1,0>:d    -65536:d
(W)     and (16|M0)              r160.0<1>:d   r64.0<1;1,0>:d    -65536:d
(W)     and (16|M0)              r162.0<1>:d   r66.0<1;1,0>:d    -65536:d
(W)     cmp (1|M0)    (eq)f0.0   null<1>:ud    r19.1<0;1,0>:ud   0:w
(W&f0.0) jmpi                               Lnoload
        sync.allrd
(W)     add (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    64:w                 {A@1}
(W)     add (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    64:w
(W)     add (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    64:w
(W)     add (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    64:w
(W)     add (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    r19.3<0;1,0>:d
(W)     add (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    r19.3<0;1,0>:d
(W)     add (8|M0)               r248.0<1>:d   r248.0<1;1,0>:d   64:w
(W)     add (8|M0)               r249.0<1>:d   r249.0<1;1,0>:d   r19.3<0;1,0>:d
(W)     send.ugm (8|M0)          r20      r11     null:0  a0.0        0x22804500           {ExBSO,A@1,$0}
(W)     send.ugm (8|M0)          r28      r12     null:0  a0.0        0x22804500           {ExBSO,$1}
(W)     send.ugm (8|M0)          r36      r13     null:0  a0.0        0x22804500           {ExBSO,$2}
(W)     send.ugm (8|M0)          r44      r14     null:0  a0.0        0x22804500           {ExBSO,$3}
(W)     send.ugm (8|M0)          r52      r15     null:0  a0.1        0x22804500           {ExBSO,$4}
(W)     send.ugm (8|M0)          r60      r16     null:0  a0.1        0x22804500           {ExBSO,$5}
// The round two further on exists while more than two rounds are left to ask for.
(W)     cmp (1|M0)    (gt)f1.0   null<1>:d     r19.1<0;1,0>:d    2:w
        sync.allwr ($12,$13)
(W&f1.0) send.ugm (8|M0)         r244     r248    null:0  a0.0        0x22100500           {ExBSO,A@1,$12} // load.ugm.d32.a32
(W&f1.0) send.ugm (8|M0)         r246     r249    null:0  a0.1        0x22100500           {ExBSO,$13}
(W)     add (1|M0)               r19.1<1>:d    r19.1<0;1,0>:d    -1:w                 {A@1}
Lnoload:
(W)     mov (1|M0)               r10.6<1>:d    0:w
(W)     jmpi                                 Lmads
Lsecond:
        sync.allwr ($6,$7,$8,$9,$10,$11)
        sync.nop                             null                             {A@1}
(W)     shl (8|M0)               r68.0<1>:d    r196.0<1;1,0>:d    16:w
(W)     and (8|M0)               r100.0<1>:d   r196.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r69.0<1>:d    r204.0<1;1,0>:d    16:w
(W)     and (8|M0)               r101.0<1>:d   r204.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r70.0<1>:d    r197.0<1;1,0>:d    16:w
(W)     and (8|M0)               r102.0<1>:d   r197.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r71.0<1>:d    r205.0<1;1,0>:d    16:w
(W)     and (8|M0)               r103.0<1>:d   r205.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r72.0<1>:d    r198.0<1;1,0>:d    16:w
(W)     and (8|M0)               r104.0<1>:d   r198.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r73.0<1>:d    r206.0<1;1,0>:d    16:w
(W)     and (8|M0)               r105.0<1>:d   r206.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r74.0<1>:d    r199.0<1;1,0>:d    16:w
(W)     and (8|M0)               r106.0<1>:d   r199.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r75.0<1>:d    r207.0<1;1,0>:d    16:w
(W)     and (8|M0)               r107.0<1>:d   r207.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r76.0<1>:d    r200.0<1;1,0>:d    16:w
(W)     and (8|M0)               r108.0<1>:d   r200.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r77.0<1>:d    r208.0<1;1,0>:d    16:w
(W)     and (8|M0)               r109.0<1>:d   r208.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r78.0<1>:d    r201.0<1;1,0>:d    16:w
(W)     and (8|M0)               r110.0<1>:d   r201.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r79.0<1>:d    r209.0<1;1,0>:d    16:w
(W)     and (8|M0)               r111.0<1>:d   r209.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r80.0<1>:d    r202.0<1;1,0>:d    16:w
(W)     and (8|M0)               r112.0<1>:d   r202.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r81.0<1>:d    r210.0<1;1,0>:d    16:w
(W)     and (8|M0)               r113.0<1>:d   r210.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r82.0<1>:d    r203.0<1;1,0>:d    16:w
(W)     and (8|M0)               r114.0<1>:d   r203.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r83.0<1>:d    r211.0<1;1,0>:d    16:w
(W)     and (8|M0)               r115.0<1>:d   r211.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r84.0<1>:d    r212.0<1;1,0>:d    16:w
(W)     and (8|M0)               r116.0<1>:d   r212.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r85.0<1>:d    r220.0<1;1,0>:d    16:w
(W)     and (8|M0)               r117.0<1>:d   r220.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r86.0<1>:d    r213.0<1;1,0>:d    16:w
(W)     and (8|M0)               r118.0<1>:d   r213.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r87.0<1>:d    r221.0<1;1,0>:d    16:w
(W)     and (8|M0)               r119.0<1>:d   r221.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r88.0<1>:d    r214.0<1;1,0>:d    16:w
(W)     and (8|M0)               r120.0<1>:d   r214.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r89.0<1>:d    r222.0<1;1,0>:d    16:w
(W)     and (8|M0)               r121.0<1>:d   r222.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r90.0<1>:d    r215.0<1;1,0>:d    16:w
(W)     and (8|M0)               r122.0<1>:d   r215.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r91.0<1>:d    r223.0<1;1,0>:d    16:w
(W)     and (8|M0)               r123.0<1>:d   r223.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r92.0<1>:d    r216.0<1;1,0>:d    16:w
(W)     and (8|M0)               r124.0<1>:d   r216.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r93.0<1>:d    r224.0<1;1,0>:d    16:w
(W)     and (8|M0)               r125.0<1>:d   r224.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r94.0<1>:d    r217.0<1;1,0>:d    16:w
(W)     and (8|M0)               r126.0<1>:d   r217.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r95.0<1>:d    r225.0<1;1,0>:d    16:w
(W)     and (8|M0)               r127.0<1>:d   r225.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r96.0<1>:d    r218.0<1;1,0>:d    16:w
(W)     and (8|M0)               r128.0<1>:d   r218.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r97.0<1>:d    r226.0<1;1,0>:d    16:w
(W)     and (8|M0)               r129.0<1>:d   r226.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r98.0<1>:d    r219.0<1;1,0>:d    16:w
(W)     and (8|M0)               r130.0<1>:d   r219.0<1;1,0>:d    -65536:d
(W)     shl (8|M0)               r99.0<1>:d    r227.0<1;1,0>:d    16:w
(W)     and (8|M0)               r131.0<1>:d   r227.0<1;1,0>:d    -65536:d
(W)     shl (16|M0)              r132.0<1>:d   r228.0<1;1,0>:d    16:w
(W)     shl (16|M0)              r134.0<1>:d   r230.0<1;1,0>:d    16:w
(W)     shl (16|M0)              r136.0<1>:d   r232.0<1;1,0>:d    16:w
(W)     shl (16|M0)              r138.0<1>:d   r234.0<1;1,0>:d    16:w
(W)     shl (16|M0)              r140.0<1>:d   r236.0<1;1,0>:d    16:w
(W)     shl (16|M0)              r142.0<1>:d   r238.0<1;1,0>:d    16:w
(W)     shl (16|M0)              r144.0<1>:d   r240.0<1;1,0>:d    16:w
(W)     shl (16|M0)              r146.0<1>:d   r242.0<1;1,0>:d    16:w
(W)     and (16|M0)              r148.0<1>:d   r228.0<1;1,0>:d    -65536:d
(W)     and (16|M0)              r150.0<1>:d   r230.0<1;1,0>:d    -65536:d
(W)     and (16|M0)              r152.0<1>:d   r232.0<1;1,0>:d    -65536:d
(W)     and (16|M0)              r154.0<1>:d   r234.0<1;1,0>:d    -65536:d
(W)     and (16|M0)              r156.0<1>:d   r236.0<1;1,0>:d    -65536:d
(W)     and (16|M0)              r158.0<1>:d   r238.0<1;1,0>:d    -65536:d
(W)     and (16|M0)              r160.0<1>:d   r240.0<1;1,0>:d    -65536:d
(W)     and (16|M0)              r162.0<1>:d   r242.0<1;1,0>:d    -65536:d
(W)     cmp (1|M0)    (eq)f0.0   null<1>:ud    r19.1<0;1,0>:ud   0:w
(W&f0.0) jmpi                               Lnoload2
        sync.allrd
(W)     add (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    64:w                 {A@1}
(W)     add (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    64:w
(W)     add (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    64:w
(W)     add (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    64:w
(W)     add (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    r19.3<0;1,0>:d
(W)     add (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    r19.3<0;1,0>:d
(W)     add (8|M0)               r248.0<1>:d   r248.0<1;1,0>:d   64:w
(W)     add (8|M0)               r249.0<1>:d   r249.0<1;1,0>:d   r19.3<0;1,0>:d
(W)     send.ugm (8|M0)          r196     r11     null:0  a0.0        0x22804500           {ExBSO,A@1,$6}
(W)     send.ugm (8|M0)          r204     r12     null:0  a0.0        0x22804500           {ExBSO,$7}
(W)     send.ugm (8|M0)          r212     r13     null:0  a0.0        0x22804500           {ExBSO,$8}
(W)     send.ugm (8|M0)          r220     r14     null:0  a0.0        0x22804500           {ExBSO,$9}
(W)     send.ugm (8|M0)          r228     r15     null:0  a0.1        0x22804500           {ExBSO,$10}
(W)     send.ugm (8|M0)          r236     r16     null:0  a0.1        0x22804500           {ExBSO,$11}
(W)     cmp (1|M0)    (gt)f1.0   null<1>:d     r19.1<0;1,0>:d    2:w
        sync.allwr ($14,$15)
(W&f1.0) send.ugm (8|M0)         r245     r248    null:0  a0.0        0x22100500           {ExBSO,A@1,$14}
(W&f1.0) send.ugm (8|M0)         r247     r249    null:0  a0.1        0x22100500           {ExBSO,$15}
(W)     add (1|M0)               r19.1<1>:d    r19.1<0;1,0>:d    -1:w                 {A@1}
Lnoload2:
(W)     mov (1|M0)               r10.6<1>:d    1:w
Lmads:
// sum(c, row) += w(c, pair) * x(pair, row), low then high half, pairs in ascending order.
(W)     mad (16|M0)              r164.0<1>:f   r164.0<1;0>:f     r132.0<0;0>:f     r68.0<1>:f           {A@1}
(W)     mad (16|M0)              r166.0<1>:f   r166.0<1;0>:f     r133.0<0;0>:f     r68.0<1>:f
(W)     mad (16|M0)              r168.0<1>:f   r168.0<1;0>:f     r134.0<0;0>:f     r68.0<1>:f
(W)     mad (16|M0)              r170.0<1>:f   r170.0<1;0>:f     r135.0<0;0>:f     r68.0<1>:f
(W)     mad (16|M0)              r172.0<1>:f   r172.0<1;0>:f     r136.0<0;0>:f     r68.0<1>:f
(W)     mad (16|M0)              r174.0<1>:f   r174.0<1;0>:f     r137.0<0;0>:f     r68.0<1>:f
(W)     mad (16|M0)              r176.0<1>:f   r176.0<1;0>:f     r138.0<0;0>:f     r68.0<1>:f
(W)     mad (16|M0)              r178.0<1>:f   r178.0<1;0>:f     r139.0<0;0>:f     r68.0<1>:f
(W)     mad (16|M0)              r164.0<1>:f   r164.0<1;0>:f     r148.0<0;0>:f     r100.0<1>:f          {F@7}
(W)     mad (16|M0)              r166.0<1>:f   r166.0<1;0>:f     r149.0<0;0>:f     r100.0<1>:f          {F@7}
(W)     mad (16|M0)              r168.0<1>:f   r168.0<1;0>:f     r150.0<0;0>:f     r100.0<1>:f          {F@7}
(W)     mad (16|M0)              r170.0<1>:f   r170.0<1;0>:f     r151.0<0;0>:f     r100.0<1>:f          {F@7}
(W)     mad (16|M0)              r172.0<1>:f   r172.0<1;0>:f     r152.0<0;0>:f     r100.0<1>:f          {F@7}
(W)     mad (16|M0)              r174.0<1>:f   r174.0<1;0>:f     r153.0<0;0>:f     r100.0<1>:f          {F@7}
(W)     mad (16|M0)              r176.0<1>:f   r176.0<1;0>:f     r154.0<0;0>:f     r100.0<1>:f          {F@7}
(W)     mad (16|M0)              r178.0<1>:f   r178.0<1;0>:f     r155.0<0;0>:f     r100.0<1>:f          {F@7}
(W)     mad (16|M0)              r164.0<1>:f   r164.0<1;0>:f     r132.1<0;0>:f     r70.0<1>:f           {F@7}
(W)     mad (16|M0)              r166.0<1>:f   r166.0<1;0>:f     r133.1<0;0>:f     r70.0<1>:f           {F@7}
(W)     mad (16|M0)              r168.0<1>:f   r168.0<1;0>:f     r134.1<0;0>:f     r70.0<1>:f           {F@7}
(W)     mad (16|M0)              r170.0<1>:f   r170.0<1;0>:f     r135.1<0;0>:f     r70.0<1>:f           {F@7}
(W)     mad (16|M0)              r172.0<1>:f   r172.0<1;0>:f     r136.1<0;0>:f     r70.0<1>:f           {F@7}
(W)     mad (16|M0)              r174.0<1>:f   r174.0<1;0>:f     r137.1<0;0>:f     r70.0<1>:f           {F@7}
(W)     mad (16|M0)              r176.0<1>:f   r176.0<1;0>:f     r138.1<0;0>:f     r70.0<1>:f           {F@7}
(W)     mad (16|M0)              r178.0<1>:f   r178.0<1;0>:f     r139.1<0;0>:f     r70.0<1>:f           {F@7}
(W)     mad (16|M0)              r164.0<1>:f   r164.0<1;0>:f     r148.1<0;0>:f     r102.0<1>:f          {F@7}
(W)     mad (16|M0)              r166.0<1>:f   r166.0<1;0>:f     r149.1<0;0>:f     r102.0<1>:f          {F@7}
(W)     mad (16|M0)              r168.0<1>:f   r168.0<1;0>:f     r150.1<0;0>:f     r102.0<1>:f          {F@7}
(W)     mad (16|M0)              r170.0<1>:f   r170.0<1;0>:f     r151.1<0;0>:f     r102.0<1>:f          {F@7}
(W)     mad (16|M0)              r172.0<1>:f   r172.0<1;0>:f     r152.1<0;0>:f     r102.0<1>:f          {F@7}
(W)     mad (16|M0)              r174.0<1>:f   r174.0<1;0>:f     r153.1<0;0>:f     r102.0<1>:f          {F@7}
(W)     mad (16|M0)              r176.0<1>:f   r176.0<1;0>:f     r154.1<0;0>:f     r102.0<1>:f          {F@7}
(W)     mad (16|M0)              r178.0<1>:f   r178.0<1;0>:f     r155.1<0;0>:f     r102.0<1>:f          {F@7}
(W)     mad (16|M0)              r164.0<1>:f   r164.0<1;0>:f     r132.2<0;0>:f     r72.0<1>:f           {F@7}
(W)     mad (16|M0)              r166.0<1>:f   r166.0<1;0>:f     r133.2<0;0>:f     r72.0<1>:f           {F@7}
(W)     mad (16|M0)              r168.0<1>:f   r168.0<1;0>:f     r134.2<0;0>:f     r72.0<1>:f           {F@7}
(W)     mad (16|M0)              r170.0<1>:f   r170.0<1;0>:f     r135.2<0;0>:f     r72.0<1>:f           {F@7}
(W)     mad (16|M0)              r172.0<1>:f   r172.0<1;0>:f     r136.2<0;0>:f     r72.0<1>:f           {F@7}
(W)     mad (16|M0)              r174.0<1>:f   r174.0<1;0>:f     r137.2<0;0>:f     r72.0<1>:f           {F@7}
(W)     mad (16|M0)              r176.0<1>:f   r176.0<1;0>:f     r138.2<0;0>:f     r72.0<1>:f           {F@7}
(W)     mad (16|M0)              r178.0<1>:f   r178.0<1;0>:f     r139.2<0;0>:f     r72.0<1>:f           {F@7}
(W)     mad (16|M0)              r164.0<1>:f   r164.0<1;0>:f     r148.2<0;0>:f     r104.0<1>:f          {F@7}
(W)     mad (16|M0)              r166.0<1>:f   r166.0<1;0>:f     r149.2<0;0>:f     r104.0<1>:f          {F@7}
(W)     mad (16|M0)              r168.0<1>:f   r168.0<1;0>:f     r150.2<0;0>:f     r104.0<1>:f          {F@7}
(W)     mad (16|M0)              r170.0<1>:f   r170.0<1;0>:f     r151.2<0;0>:f     r104.0<1>:f          {F@7}
(W)     mad (16|M0)              r172.0<1>:f   r172.0<1;0>:f     r152.2<0;0>:f     r104.0<1>:f          {F@7}
(W)     mad (16|M0)              r174.0<1>:f   r174.0<1;0>:f     r153.2<0;0>:f     r104.0<1>:f          {F@7}
(W)     mad (16|M0)              r176.0<1>:f   r176.0<1;0>:f     r154.2<0;0>:f     r104.0<1>:f          {F@7}
(W)     mad (16|M0)              r178.0<1>:f   r178.0<1;0>:f     r155.2<0;0>:f     r104.0<1>:f          {F@7}
(W)     mad (16|M0)              r164.0<1>:f   r164.0<1;0>:f     r132.3<0;0>:f     r74.0<1>:f           {F@7}
(W)     mad (16|M0)              r166.0<1>:f   r166.0<1;0>:f     r133.3<0;0>:f     r74.0<1>:f           {F@7}
(W)     mad (16|M0)              r168.0<1>:f   r168.0<1;0>:f     r134.3<0;0>:f     r74.0<1>:f           {F@7}
(W)     mad (16|M0)              r170.0<1>:f   r170.0<1;0>:f     r135.3<0;0>:f     r74.0<1>:f           {F@7}
(W)     mad (16|M0)              r172.0<1>:f   r172.0<1;0>:f     r136.3<0;0>:f     r74.0<1>:f           {F@7}
(W)     mad (16|M0)              r174.0<1>:f   r174.0<1;0>:f     r137.3<0;0>:f     r74.0<1>:f           {F@7}
(W)     mad (16|M0)              r176.0<1>:f   r176.0<1;0>:f     r138.3<0;0>:f     r74.0<1>:f           {F@7}
(W)     mad (16|M0)              r178.0<1>:f   r178.0<1;0>:f     r139.3<0;0>:f     r74.0<1>:f           {F@7}
(W)     mad (16|M0)              r164.0<1>:f   r164.0<1;0>:f     r148.3<0;0>:f     r106.0<1>:f          {F@7}
(W)     mad (16|M0)              r166.0<1>:f   r166.0<1;0>:f     r149.3<0;0>:f     r106.0<1>:f          {F@7}
(W)     mad (16|M0)              r168.0<1>:f   r168.0<1;0>:f     r150.3<0;0>:f     r106.0<1>:f          {F@7}
(W)     mad (16|M0)              r170.0<1>:f   r170.0<1;0>:f     r151.3<0;0>:f     r106.0<1>:f          {F@7}
(W)     mad (16|M0)              r172.0<1>:f   r172.0<1;0>:f     r152.3<0;0>:f     r106.0<1>:f          {F@7}
(W)     mad (16|M0)              r174.0<1>:f   r174.0<1;0>:f     r153.3<0;0>:f     r106.0<1>:f          {F@7}
(W)     mad (16|M0)              r176.0<1>:f   r176.0<1;0>:f     r154.3<0;0>:f     r106.0<1>:f          {F@7}
(W)     mad (16|M0)              r178.0<1>:f   r178.0<1;0>:f     r155.3<0;0>:f     r106.0<1>:f          {F@7}
(W)     mad (16|M0)              r164.0<1>:f   r164.0<1;0>:f     r132.4<0;0>:f     r76.0<1>:f           {F@7}
(W)     mad (16|M0)              r166.0<1>:f   r166.0<1;0>:f     r133.4<0;0>:f     r76.0<1>:f           {F@7}
(W)     mad (16|M0)              r168.0<1>:f   r168.0<1;0>:f     r134.4<0;0>:f     r76.0<1>:f           {F@7}
(W)     mad (16|M0)              r170.0<1>:f   r170.0<1;0>:f     r135.4<0;0>:f     r76.0<1>:f           {F@7}
(W)     mad (16|M0)              r172.0<1>:f   r172.0<1;0>:f     r136.4<0;0>:f     r76.0<1>:f           {F@7}
(W)     mad (16|M0)              r174.0<1>:f   r174.0<1;0>:f     r137.4<0;0>:f     r76.0<1>:f           {F@7}
(W)     mad (16|M0)              r176.0<1>:f   r176.0<1;0>:f     r138.4<0;0>:f     r76.0<1>:f           {F@7}
(W)     mad (16|M0)              r178.0<1>:f   r178.0<1;0>:f     r139.4<0;0>:f     r76.0<1>:f           {F@7}
(W)     mad (16|M0)              r164.0<1>:f   r164.0<1;0>:f     r148.4<0;0>:f     r108.0<1>:f          {F@7}
(W)     mad (16|M0)              r166.0<1>:f   r166.0<1;0>:f     r149.4<0;0>:f     r108.0<1>:f          {F@7}
(W)     mad (16|M0)              r168.0<1>:f   r168.0<1;0>:f     r150.4<0;0>:f     r108.0<1>:f          {F@7}
(W)     mad (16|M0)              r170.0<1>:f   r170.0<1;0>:f     r151.4<0;0>:f     r108.0<1>:f          {F@7}
(W)     mad (16|M0)              r172.0<1>:f   r172.0<1;0>:f     r152.4<0;0>:f     r108.0<1>:f          {F@7}
(W)     mad (16|M0)              r174.0<1>:f   r174.0<1;0>:f     r153.4<0;0>:f     r108.0<1>:f          {F@7}
(W)     mad (16|M0)              r176.0<1>:f   r176.0<1;0>:f     r154.4<0;0>:f     r108.0<1>:f          {F@7}
(W)     mad (16|M0)              r178.0<1>:f   r178.0<1;0>:f     r155.4<0;0>:f     r108.0<1>:f          {F@7}
(W)     mad (16|M0)              r164.0<1>:f   r164.0<1;0>:f     r132.5<0;0>:f     r78.0<1>:f           {F@7}
(W)     mad (16|M0)              r166.0<1>:f   r166.0<1;0>:f     r133.5<0;0>:f     r78.0<1>:f           {F@7}
(W)     mad (16|M0)              r168.0<1>:f   r168.0<1;0>:f     r134.5<0;0>:f     r78.0<1>:f           {F@7}
(W)     mad (16|M0)              r170.0<1>:f   r170.0<1;0>:f     r135.5<0;0>:f     r78.0<1>:f           {F@7}
(W)     mad (16|M0)              r172.0<1>:f   r172.0<1;0>:f     r136.5<0;0>:f     r78.0<1>:f           {F@7}
(W)     mad (16|M0)              r174.0<1>:f   r174.0<1;0>:f     r137.5<0;0>:f     r78.0<1>:f           {F@7}
(W)     mad (16|M0)              r176.0<1>:f   r176.0<1;0>:f     r138.5<0;0>:f     r78.0<1>:f           {F@7}
(W)     mad (16|M0)              r178.0<1>:f   r178.0<1;0>:f     r139.5<0;0>:f     r78.0<1>:f           {F@7}
(W)     mad (16|M0)              r164.0<1>:f   r164.0<1;0>:f     r148.5<0;0>:f     r110.0<1>:f          {F@7}
(W)     mad (16|M0)              r166.0<1>:f   r166.0<1;0>:f     r149.5<0;0>:f     r110.0<1>:f          {F@7}
(W)     mad (16|M0)              r168.0<1>:f   r168.0<1;0>:f     r150.5<0;0>:f     r110.0<1>:f          {F@7}
(W)     mad (16|M0)              r170.0<1>:f   r170.0<1;0>:f     r151.5<0;0>:f     r110.0<1>:f          {F@7}
(W)     mad (16|M0)              r172.0<1>:f   r172.0<1;0>:f     r152.5<0;0>:f     r110.0<1>:f          {F@7}
(W)     mad (16|M0)              r174.0<1>:f   r174.0<1;0>:f     r153.5<0;0>:f     r110.0<1>:f          {F@7}
(W)     mad (16|M0)              r176.0<1>:f   r176.0<1;0>:f     r154.5<0;0>:f     r110.0<1>:f          {F@7}
(W)     mad (16|M0)              r178.0<1>:f   r178.0<1;0>:f     r155.5<0;0>:f     r110.0<1>:f          {F@7}
(W)     mad (16|M0)              r164.0<1>:f   r164.0<1;0>:f     r132.6<0;0>:f     r80.0<1>:f           {F@7}
(W)     mad (16|M0)              r166.0<1>:f   r166.0<1;0>:f     r133.6<0;0>:f     r80.0<1>:f           {F@7}
(W)     mad (16|M0)              r168.0<1>:f   r168.0<1;0>:f     r134.6<0;0>:f     r80.0<1>:f           {F@7}
(W)     mad (16|M0)              r170.0<1>:f   r170.0<1;0>:f     r135.6<0;0>:f     r80.0<1>:f           {F@7}
(W)     mad (16|M0)              r172.0<1>:f   r172.0<1;0>:f     r136.6<0;0>:f     r80.0<1>:f           {F@7}
(W)     mad (16|M0)              r174.0<1>:f   r174.0<1;0>:f     r137.6<0;0>:f     r80.0<1>:f           {F@7}
(W)     mad (16|M0)              r176.0<1>:f   r176.0<1;0>:f     r138.6<0;0>:f     r80.0<1>:f           {F@7}
(W)     mad (16|M0)              r178.0<1>:f   r178.0<1;0>:f     r139.6<0;0>:f     r80.0<1>:f           {F@7}
(W)     mad (16|M0)              r164.0<1>:f   r164.0<1;0>:f     r148.6<0;0>:f     r112.0<1>:f          {F@7}
(W)     mad (16|M0)              r166.0<1>:f   r166.0<1;0>:f     r149.6<0;0>:f     r112.0<1>:f          {F@7}
(W)     mad (16|M0)              r168.0<1>:f   r168.0<1;0>:f     r150.6<0;0>:f     r112.0<1>:f          {F@7}
(W)     mad (16|M0)              r170.0<1>:f   r170.0<1;0>:f     r151.6<0;0>:f     r112.0<1>:f          {F@7}
(W)     mad (16|M0)              r172.0<1>:f   r172.0<1;0>:f     r152.6<0;0>:f     r112.0<1>:f          {F@7}
(W)     mad (16|M0)              r174.0<1>:f   r174.0<1;0>:f     r153.6<0;0>:f     r112.0<1>:f          {F@7}
(W)     mad (16|M0)              r176.0<1>:f   r176.0<1;0>:f     r154.6<0;0>:f     r112.0<1>:f          {F@7}
(W)     mad (16|M0)              r178.0<1>:f   r178.0<1;0>:f     r155.6<0;0>:f     r112.0<1>:f          {F@7}
(W)     mad (16|M0)              r164.0<1>:f   r164.0<1;0>:f     r132.7<0;0>:f     r82.0<1>:f           {F@7}
(W)     mad (16|M0)              r166.0<1>:f   r166.0<1;0>:f     r133.7<0;0>:f     r82.0<1>:f           {F@7}
(W)     mad (16|M0)              r168.0<1>:f   r168.0<1;0>:f     r134.7<0;0>:f     r82.0<1>:f           {F@7}
(W)     mad (16|M0)              r170.0<1>:f   r170.0<1;0>:f     r135.7<0;0>:f     r82.0<1>:f           {F@7}
(W)     mad (16|M0)              r172.0<1>:f   r172.0<1;0>:f     r136.7<0;0>:f     r82.0<1>:f           {F@7}
(W)     mad (16|M0)              r174.0<1>:f   r174.0<1;0>:f     r137.7<0;0>:f     r82.0<1>:f           {F@7}
(W)     mad (16|M0)              r176.0<1>:f   r176.0<1;0>:f     r138.7<0;0>:f     r82.0<1>:f           {F@7}
(W)     mad (16|M0)              r178.0<1>:f   r178.0<1;0>:f     r139.7<0;0>:f     r82.0<1>:f           {F@7}
(W)     mad (16|M0)              r164.0<1>:f   r164.0<1;0>:f     r148.7<0;0>:f     r114.0<1>:f          {F@7}
(W)     mad (16|M0)              r166.0<1>:f   r166.0<1;0>:f     r149.7<0;0>:f     r114.0<1>:f          {F@7}
(W)     mad (16|M0)              r168.0<1>:f   r168.0<1;0>:f     r150.7<0;0>:f     r114.0<1>:f          {F@7}
(W)     mad (16|M0)              r170.0<1>:f   r170.0<1;0>:f     r151.7<0;0>:f     r114.0<1>:f          {F@7}
(W)     mad (16|M0)              r172.0<1>:f   r172.0<1;0>:f     r152.7<0;0>:f     r114.0<1>:f          {F@7}
(W)     mad (16|M0)              r174.0<1>:f   r174.0<1;0>:f     r153.7<0;0>:f     r114.0<1>:f          {F@7}
(W)     mad (16|M0)              r176.0<1>:f   r176.0<1;0>:f     r154.7<0;0>:f     r114.0<1>:f          {F@7}
(W)     mad (16|M0)              r178.0<1>:f   r178.0<1;0>:f     r155.7<0;0>:f     r114.0<1>:f          {F@7}
(W)     mad (16|M0)              r164.0<1>:f   r164.0<1;0>:f     r140.0<0;0>:f     r84.0<1>:f           {F@7}
(W)     mad (16|M0)              r166.0<1>:f   r166.0<1;0>:f     r141.0<0;0>:f     r84.0<1>:f           {F@7}
(W)     mad (16|M0)              r168.0<1>:f   r168.0<1;0>:f     r142.0<0;0>:f     r84.0<1>:f           {F@7}
(W)     mad (16|M0)              r170.0<1>:f   r170.0<1;0>:f     r143.0<0;0>:f     r84.0<1>:f           {F@7}
(W)     mad (16|M0)              r172.0<1>:f   r172.0<1;0>:f     r144.0<0;0>:f     r84.0<1>:f           {F@7}
(W)     mad (16|M0)              r174.0<1>:f   r174.0<1;0>:f     r145.0<0;0>:f     r84.0<1>:f           {F@7}
(W)     mad (16|M0)              r176.0<1>:f   r176.0<1;0>:f     r146.0<0;0>:f     r84.0<1>:f           {F@7}
(W)     mad (16|M0)              r178.0<1>:f   r178.0<1;0>:f     r147.0<0;0>:f     r84.0<1>:f           {F@7}
(W)     mad (16|M0)              r164.0<1>:f   r164.0<1;0>:f     r156.0<0;0>:f     r116.0<1>:f          {F@7}
(W)     mad (16|M0)              r166.0<1>:f   r166.0<1;0>:f     r157.0<0;0>:f     r116.0<1>:f          {F@7}
(W)     mad (16|M0)              r168.0<1>:f   r168.0<1;0>:f     r158.0<0;0>:f     r116.0<1>:f          {F@7}
(W)     mad (16|M0)              r170.0<1>:f   r170.0<1;0>:f     r159.0<0;0>:f     r116.0<1>:f          {F@7}
(W)     mad (16|M0)              r172.0<1>:f   r172.0<1;0>:f     r160.0<0;0>:f     r116.0<1>:f          {F@7}
(W)     mad (16|M0)              r174.0<1>:f   r174.0<1;0>:f     r161.0<0;0>:f     r116.0<1>:f          {F@7}
(W)     mad (16|M0)              r176.0<1>:f   r176.0<1;0>:f     r162.0<0;0>:f     r116.0<1>:f          {F@7}
(W)     mad (16|M0)              r178.0<1>:f   r178.0<1;0>:f     r163.0<0;0>:f     r116.0<1>:f          {F@7}
(W)     mad (16|M0)              r164.0<1>:f   r164.0<1;0>:f     r140.1<0;0>:f     r86.0<1>:f           {F@7}
(W)     mad (16|M0)              r166.0<1>:f   r166.0<1;0>:f     r141.1<0;0>:f     r86.0<1>:f           {F@7}
(W)     mad (16|M0)              r168.0<1>:f   r168.0<1;0>:f     r142.1<0;0>:f     r86.0<1>:f           {F@7}
(W)     mad (16|M0)              r170.0<1>:f   r170.0<1;0>:f     r143.1<0;0>:f     r86.0<1>:f           {F@7}
(W)     mad (16|M0)              r172.0<1>:f   r172.0<1;0>:f     r144.1<0;0>:f     r86.0<1>:f           {F@7}
(W)     mad (16|M0)              r174.0<1>:f   r174.0<1;0>:f     r145.1<0;0>:f     r86.0<1>:f           {F@7}
(W)     mad (16|M0)              r176.0<1>:f   r176.0<1;0>:f     r146.1<0;0>:f     r86.0<1>:f           {F@7}
(W)     mad (16|M0)              r178.0<1>:f   r178.0<1;0>:f     r147.1<0;0>:f     r86.0<1>:f           {F@7}
(W)     mad (16|M0)              r164.0<1>:f   r164.0<1;0>:f     r156.1<0;0>:f     r118.0<1>:f          {F@7}
(W)     mad (16|M0)              r166.0<1>:f   r166.0<1;0>:f     r157.1<0;0>:f     r118.0<1>:f          {F@7}
(W)     mad (16|M0)              r168.0<1>:f   r168.0<1;0>:f     r158.1<0;0>:f     r118.0<1>:f          {F@7}
(W)     mad (16|M0)              r170.0<1>:f   r170.0<1;0>:f     r159.1<0;0>:f     r118.0<1>:f          {F@7}
(W)     mad (16|M0)              r172.0<1>:f   r172.0<1;0>:f     r160.1<0;0>:f     r118.0<1>:f          {F@7}
(W)     mad (16|M0)              r174.0<1>:f   r174.0<1;0>:f     r161.1<0;0>:f     r118.0<1>:f          {F@7}
(W)     mad (16|M0)              r176.0<1>:f   r176.0<1;0>:f     r162.1<0;0>:f     r118.0<1>:f          {F@7}
(W)     mad (16|M0)              r178.0<1>:f   r178.0<1;0>:f     r163.1<0;0>:f     r118.0<1>:f          {F@7}
(W)     mad (16|M0)              r164.0<1>:f   r164.0<1;0>:f     r140.2<0;0>:f     r88.0<1>:f           {F@7}
(W)     mad (16|M0)              r166.0<1>:f   r166.0<1;0>:f     r141.2<0;0>:f     r88.0<1>:f           {F@7}
(W)     mad (16|M0)              r168.0<1>:f   r168.0<1;0>:f     r142.2<0;0>:f     r88.0<1>:f           {F@7}
(W)     mad (16|M0)              r170.0<1>:f   r170.0<1;0>:f     r143.2<0;0>:f     r88.0<1>:f           {F@7}
(W)     mad (16|M0)              r172.0<1>:f   r172.0<1;0>:f     r144.2<0;0>:f     r88.0<1>:f           {F@7}
(W)     mad (16|M0)              r174.0<1>:f   r174.0<1;0>:f     r145.2<0;0>:f     r88.0<1>:f           {F@7}
(W)     mad (16|M0)              r176.0<1>:f   r176.0<1;0>:f     r146.2<0;0>:f     r88.0<1>:f           {F@7}
(W)     mad (16|M0)              r178.0<1>:f   r178.0<1;0>:f     r147.2<0;0>:f     r88.0<1>:f           {F@7}
(W)     mad (16|M0)              r164.0<1>:f   r164.0<1;0>:f     r156.2<0;0>:f     r120.0<1>:f          {F@7}
(W)     mad (16|M0)              r166.0<1>:f   r166.0<1;0>:f     r157.2<0;0>:f     r120.0<1>:f          {F@7}
(W)     mad (16|M0)              r168.0<1>:f   r168.0<1;0>:f     r158.2<0;0>:f     r120.0<1>:f          {F@7}
(W)     mad (16|M0)              r170.0<1>:f   r170.0<1;0>:f     r159.2<0;0>:f     r120.0<1>:f          {F@7}
(W)     mad (16|M0)              r172.0<1>:f   r172.0<1;0>:f     r160.2<0;0>:f     r120.0<1>:f          {F@7}
(W)     mad (16|M0)              r174.0<1>:f   r174.0<1;0>:f     r161.2<0;0>:f     r120.0<1>:f          {F@7}
(W)     mad (16|M0)              r176.0<1>:f   r176.0<1;0>:f     r162.2<0;0>:f     r120.0<1>:f          {F@7}
(W)     mad (16|M0)              r178.0<1>:f   r178.0<1;0>:f     r163.2<0;0>:f     r120.0<1>:f          {F@7}
(W)     mad (16|M0)              r164.0<1>:f   r164.0<1;0>:f     r140.3<0;0>:f     r90.0<1>:f           {F@7}
(W)     mad (16|M0)              r166.0<1>:f   r166.0<1;0>:f     r141.3<0;0>:f     r90.0<1>:f           {F@7}
(W)     mad (16|M0)              r168.0<1>:f   r168.0<1;0>:f     r142.3<0;0>:f     r90.0<1>:f           {F@7}
(W)     mad (16|M0)              r170.0<1>:f   r170.0<1;0>:f     r143.3<0;0>:f     r90.0<1>:f           {F@7}
(W)     mad (16|M0)              r172.0<1>:f   r172.0<1;0>:f     r144.3<0;0>:f     r90.0<1>:f           {F@7}
(W)     mad (16|M0)              r174.0<1>:f   r174.0<1;0>:f     r145.3<0;0>:f     r90.0<1>:f           {F@7}
(W)     mad (16|M0)              r176.0<1>:f   r176.0<1;0>:f     r146.3<0;0>:f     r90.0<1>:f           {F@7}
(W)     mad (16|M0)              r178.0<1>:f   r178.0<1;0>:f     r147.3<0;0>:f     r90.0<1>:f           {F@7}
(W)     mad (16|M0)              r164.0<1>:f   r164.0<1;0>:f     r156.3<0;0>:f     r122.0<1>:f          {F@7}
(W)     mad (16|M0)              r166.0<1>:f   r166.0<1;0>:f     r157.3<0;0>:f     r122.0<1>:f          {F@7}
(W)     mad (16|M0)              r168.0<1>:f   r168.0<1;0>:f     r158.3<0;0>:f     r122.0<1>:f          {F@7}
(W)     mad (16|M0)              r170.0<1>:f   r170.0<1;0>:f     r159.3<0;0>:f     r122.0<1>:f          {F@7}
(W)     mad (16|M0)              r172.0<1>:f   r172.0<1;0>:f     r160.3<0;0>:f     r122.0<1>:f          {F@7}
(W)     mad (16|M0)              r174.0<1>:f   r174.0<1;0>:f     r161.3<0;0>:f     r122.0<1>:f          {F@7}
(W)     mad (16|M0)              r176.0<1>:f   r176.0<1;0>:f     r162.3<0;0>:f     r122.0<1>:f          {F@7}
(W)     mad (16|M0)              r178.0<1>:f   r178.0<1;0>:f     r163.3<0;0>:f     r122.0<1>:f          {F@7}
(W)     mad (16|M0)              r164.0<1>:f   r164.0<1;0>:f     r140.4<0;0>:f     r92.0<1>:f           {F@7}
(W)     mad (16|M0)              r166.0<1>:f   r166.0<1;0>:f     r141.4<0;0>:f     r92.0<1>:f           {F@7}
(W)     mad (16|M0)              r168.0<1>:f   r168.0<1;0>:f     r142.4<0;0>:f     r92.0<1>:f           {F@7}
(W)     mad (16|M0)              r170.0<1>:f   r170.0<1;0>:f     r143.4<0;0>:f     r92.0<1>:f           {F@7}
(W)     mad (16|M0)              r172.0<1>:f   r172.0<1;0>:f     r144.4<0;0>:f     r92.0<1>:f           {F@7}
(W)     mad (16|M0)              r174.0<1>:f   r174.0<1;0>:f     r145.4<0;0>:f     r92.0<1>:f           {F@7}
(W)     mad (16|M0)              r176.0<1>:f   r176.0<1;0>:f     r146.4<0;0>:f     r92.0<1>:f           {F@7}
(W)     mad (16|M0)              r178.0<1>:f   r178.0<1;0>:f     r147.4<0;0>:f     r92.0<1>:f           {F@7}
(W)     mad (16|M0)              r164.0<1>:f   r164.0<1;0>:f     r156.4<0;0>:f     r124.0<1>:f          {F@7}
(W)     mad (16|M0)              r166.0<1>:f   r166.0<1;0>:f     r157.4<0;0>:f     r124.0<1>:f          {F@7}
(W)     mad (16|M0)              r168.0<1>:f   r168.0<1;0>:f     r158.4<0;0>:f     r124.0<1>:f          {F@7}
(W)     mad (16|M0)              r170.0<1>:f   r170.0<1;0>:f     r159.4<0;0>:f     r124.0<1>:f          {F@7}
(W)     mad (16|M0)              r172.0<1>:f   r172.0<1;0>:f     r160.4<0;0>:f     r124.0<1>:f          {F@7}
(W)     mad (16|M0)              r174.0<1>:f   r174.0<1;0>:f     r161.4<0;0>:f     r124.0<1>:f          {F@7}
(W)     mad (16|M0)              r176.0<1>:f   r176.0<1;0>:f     r162.4<0;0>:f     r124.0<1>:f          {F@7}
(W)     mad (16|M0)              r178.0<1>:f   r178.0<1;0>:f     r163.4<0;0>:f     r124.0<1>:f          {F@7}
(W)     mad (16|M0)              r164.0<1>:f   r164.0<1;0>:f     r140.5<0;0>:f     r94.0<1>:f           {F@7}
(W)     mad (16|M0)              r166.0<1>:f   r166.0<1;0>:f     r141.5<0;0>:f     r94.0<1>:f           {F@7}
(W)     mad (16|M0)              r168.0<1>:f   r168.0<1;0>:f     r142.5<0;0>:f     r94.0<1>:f           {F@7}
(W)     mad (16|M0)              r170.0<1>:f   r170.0<1;0>:f     r143.5<0;0>:f     r94.0<1>:f           {F@7}
(W)     mad (16|M0)              r172.0<1>:f   r172.0<1;0>:f     r144.5<0;0>:f     r94.0<1>:f           {F@7}
(W)     mad (16|M0)              r174.0<1>:f   r174.0<1;0>:f     r145.5<0;0>:f     r94.0<1>:f           {F@7}
(W)     mad (16|M0)              r176.0<1>:f   r176.0<1;0>:f     r146.5<0;0>:f     r94.0<1>:f           {F@7}
(W)     mad (16|M0)              r178.0<1>:f   r178.0<1;0>:f     r147.5<0;0>:f     r94.0<1>:f           {F@7}
(W)     mad (16|M0)              r164.0<1>:f   r164.0<1;0>:f     r156.5<0;0>:f     r126.0<1>:f          {F@7}
(W)     mad (16|M0)              r166.0<1>:f   r166.0<1;0>:f     r157.5<0;0>:f     r126.0<1>:f          {F@7}
(W)     mad (16|M0)              r168.0<1>:f   r168.0<1;0>:f     r158.5<0;0>:f     r126.0<1>:f          {F@7}
(W)     mad (16|M0)              r170.0<1>:f   r170.0<1;0>:f     r159.5<0;0>:f     r126.0<1>:f          {F@7}
(W)     mad (16|M0)              r172.0<1>:f   r172.0<1;0>:f     r160.5<0;0>:f     r126.0<1>:f          {F@7}
(W)     mad (16|M0)              r174.0<1>:f   r174.0<1;0>:f     r161.5<0;0>:f     r126.0<1>:f          {F@7}
(W)     mad (16|M0)              r176.0<1>:f   r176.0<1;0>:f     r162.5<0;0>:f     r126.0<1>:f          {F@7}
(W)     mad (16|M0)              r178.0<1>:f   r178.0<1;0>:f     r163.5<0;0>:f     r126.0<1>:f          {F@7}
(W)     mad (16|M0)              r164.0<1>:f   r164.0<1;0>:f     r140.6<0;0>:f     r96.0<1>:f           {F@7}
(W)     mad (16|M0)              r166.0<1>:f   r166.0<1;0>:f     r141.6<0;0>:f     r96.0<1>:f           {F@7}
(W)     mad (16|M0)              r168.0<1>:f   r168.0<1;0>:f     r142.6<0;0>:f     r96.0<1>:f           {F@7}
(W)     mad (16|M0)              r170.0<1>:f   r170.0<1;0>:f     r143.6<0;0>:f     r96.0<1>:f           {F@7}
(W)     mad (16|M0)              r172.0<1>:f   r172.0<1;0>:f     r144.6<0;0>:f     r96.0<1>:f           {F@7}
(W)     mad (16|M0)              r174.0<1>:f   r174.0<1;0>:f     r145.6<0;0>:f     r96.0<1>:f           {F@7}
(W)     mad (16|M0)              r176.0<1>:f   r176.0<1;0>:f     r146.6<0;0>:f     r96.0<1>:f           {F@7}
(W)     mad (16|M0)              r178.0<1>:f   r178.0<1;0>:f     r147.6<0;0>:f     r96.0<1>:f           {F@7}
(W)     mad (16|M0)              r164.0<1>:f   r164.0<1;0>:f     r156.6<0;0>:f     r128.0<1>:f          {F@7}
(W)     mad (16|M0)              r166.0<1>:f   r166.0<1;0>:f     r157.6<0;0>:f     r128.0<1>:f          {F@7}
(W)     mad (16|M0)              r168.0<1>:f   r168.0<1;0>:f     r158.6<0;0>:f     r128.0<1>:f          {F@7}
(W)     mad (16|M0)              r170.0<1>:f   r170.0<1;0>:f     r159.6<0;0>:f     r128.0<1>:f          {F@7}
(W)     mad (16|M0)              r172.0<1>:f   r172.0<1;0>:f     r160.6<0;0>:f     r128.0<1>:f          {F@7}
(W)     mad (16|M0)              r174.0<1>:f   r174.0<1;0>:f     r161.6<0;0>:f     r128.0<1>:f          {F@7}
(W)     mad (16|M0)              r176.0<1>:f   r176.0<1;0>:f     r162.6<0;0>:f     r128.0<1>:f          {F@7}
(W)     mad (16|M0)              r178.0<1>:f   r178.0<1;0>:f     r163.6<0;0>:f     r128.0<1>:f          {F@7}
(W)     mad (16|M0)              r164.0<1>:f   r164.0<1;0>:f     r140.7<0;0>:f     r98.0<1>:f           {F@7}
(W)     mad (16|M0)              r166.0<1>:f   r166.0<1;0>:f     r141.7<0;0>:f     r98.0<1>:f           {F@7}
(W)     mad (16|M0)              r168.0<1>:f   r168.0<1;0>:f     r142.7<0;0>:f     r98.0<1>:f           {F@7}
(W)     mad (16|M0)              r170.0<1>:f   r170.0<1;0>:f     r143.7<0;0>:f     r98.0<1>:f           {F@7}
(W)     mad (16|M0)              r172.0<1>:f   r172.0<1;0>:f     r144.7<0;0>:f     r98.0<1>:f           {F@7}
(W)     mad (16|M0)              r174.0<1>:f   r174.0<1;0>:f     r145.7<0;0>:f     r98.0<1>:f           {F@7}
(W)     mad (16|M0)              r176.0<1>:f   r176.0<1;0>:f     r146.7<0;0>:f     r98.0<1>:f           {F@7}
(W)     mad (16|M0)              r178.0<1>:f   r178.0<1;0>:f     r147.7<0;0>:f     r98.0<1>:f           {F@7}
(W)     mad (16|M0)              r164.0<1>:f   r164.0<1;0>:f     r156.7<0;0>:f     r130.0<1>:f          {F@7}
(W)     mad (16|M0)              r166.0<1>:f   r166.0<1;0>:f     r157.7<0;0>:f     r130.0<1>:f          {F@7}
(W)     mad (16|M0)              r168.0<1>:f   r168.0<1;0>:f     r158.7<0;0>:f     r130.0<1>:f          {F@7}
(W)     mad (16|M0)              r170.0<1>:f   r170.0<1;0>:f     r159.7<0;0>:f     r130.0<1>:f          {F@7}
(W)     mad (16|M0)              r172.0<1>:f   r172.0<1;0>:f     r160.7<0;0>:f     r130.0<1>:f          {F@7}
(W)     mad (16|M0)              r174.0<1>:f   r174.0<1;0>:f     r161.7<0;0>:f     r130.0<1>:f          {F@7}
(W)     mad (16|M0)              r176.0<1>:f   r176.0<1;0>:f     r162.7<0;0>:f     r130.0<1>:f          {F@7}
(W)     mad (16|M0)              r178.0<1>:f   r178.0<1;0>:f     r163.7<0;0>:f     r130.0<1>:f          {F@7}
(W)     cmp (1|M0)    (eq)f0.0   null<1>:ud    r10.6<0;1,0>:ud   0:w
(W&f0.0) jmpi                                Lsecond
(W)     add (1|M0)               r19.2<1>:d    r19.2<0;1,0>:d    -1:w
(W)     cmp (1|M0)    (ne)f0.0   null<1>:ud    r19.2<0;1,0>:ud   0:w                  {I@1}
(W&f0.0) jmpi                                Linner
(W)     add (16|M0)              r180.0<1>:f   r180.0<1;1,0>:f   r164.0<1;1,0>:f      {A@1}
(W)     add (16|M0)              r182.0<1>:f   r182.0<1;1,0>:f   r166.0<1;1,0>:f
(W)     add (16|M0)              r184.0<1>:f   r184.0<1;1,0>:f   r168.0<1;1,0>:f
(W)     add (16|M0)              r186.0<1>:f   r186.0<1;1,0>:f   r170.0<1;1,0>:f
(W)     add (16|M0)              r188.0<1>:f   r188.0<1;1,0>:f   r172.0<1;1,0>:f
(W)     add (16|M0)              r190.0<1>:f   r190.0<1;1,0>:f   r174.0<1;1,0>:f
(W)     add (16|M0)              r192.0<1>:f   r192.0<1;1,0>:f   r176.0<1;1,0>:f
(W)     add (16|M0)              r194.0<1>:f   r194.0<1;1,0>:f   r178.0<1;1,0>:f
(W)     add (1|M0)               r19.0<1>:d    r19.0<0;1,0>:d    -1:w
(W)     cmp (1|M0)    (ne)f0.0   null<1>:ud    r19.0<0;1,0>:ud   0:w                  {I@1}
(W&f0.0) jmpi                                Louter
// The lines read ahead land in r244-r251, which the stores use.
        sync.allwr ($12,$13,$14,$15)
// Store: rows base..base+15 of channels r8.2.. . Row addresses r17/r18, a register per channel r100+2c / r101+2c.
(W)     mov (1|M0)               a0.0<1>:ud    r19.6<0;1,0>:ud                      {A@1}
(W)     add (8|M0)               r17.0<1>:d    r9.0<1;1,0>:d     r8.3<0;1,0>:d        {A@1}
(W)     add (8|M0)               r18.0<1>:d    r17.0<1;1,0>:d    8:w                  {A@1}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:d     r17.0<1;1,0>:d    r5.7<0;1,0>:d        {A@1}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:d     r18.0<1;1,0>:d    r5.7<0;1,0>:d        {A@1}
(W)     mul (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    r10.0<0;1,0>:uw      {A@1}
(W)     mul (8|M0)               r18.0<1>:d    r18.0<1;1,0>:d    r10.0<0;1,0>:uw      {A@1}
(W)     add (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    r19.7<0;1,0>:d       {A@1}
(W)     add (8|M0)               r18.0<1>:d    r18.0<1;1,0>:d    r19.7<0;1,0>:d       {A@1}
(W)     mov (8|M0)               r100.0<1>:d   r17.0<1;1,0>:d                        {A@1}
(W)     mov (8|M0)               r101.0<1>:d   r18.0<1;1,0>:d                        {A@1}
(W)     add (8|M0)               r102.0<1>:d   r17.0<1;1,0>:d    2:w                  {A@1}
(W)     add (8|M0)               r103.0<1>:d   r18.0<1;1,0>:d    2:w                  {A@1}
(W)     add (8|M0)               r104.0<1>:d   r17.0<1;1,0>:d    4:w                  {A@1}
(W)     add (8|M0)               r105.0<1>:d   r18.0<1;1,0>:d    4:w                  {A@1}
(W)     add (8|M0)               r106.0<1>:d   r17.0<1;1,0>:d    6:w                  {A@1}
(W)     add (8|M0)               r107.0<1>:d   r18.0<1;1,0>:d    6:w                  {A@1}
(W)     add (8|M0)               r108.0<1>:d   r17.0<1;1,0>:d    8:w                  {A@1}
(W)     add (8|M0)               r109.0<1>:d   r18.0<1;1,0>:d    8:w                  {A@1}
(W)     add (8|M0)               r110.0<1>:d   r17.0<1;1,0>:d    10:w                 {A@1}
(W)     add (8|M0)               r111.0<1>:d   r18.0<1;1,0>:d    10:w                 {A@1}
(W)     add (8|M0)               r112.0<1>:d   r17.0<1;1,0>:d    12:w                 {A@1}
(W)     add (8|M0)               r113.0<1>:d   r18.0<1;1,0>:d    12:w                 {A@1}
(W)     add (8|M0)               r114.0<1>:d   r17.0<1;1,0>:d    14:w                 {A@1}
(W)     add (8|M0)               r115.0<1>:d   r18.0<1;1,0>:d    14:w                 {A@1}
(W)     and (1|M0)    (ne)f0.1   null<1>:ud    r6.0<0;1,0>:ud    1:uw
(W&~f0.1) jmpi                               Lplain
// Modes 1 and 3 add the old hidden row (BF16) before rounding again.
(W&f0.0) send.ugm (8|M0)         r200     r100    null:0  a0.0        0x22100B00           {ExBSO,A@1,$0} // load.ugm.d16u32.a32
(W&f1.0) send.ugm (8|M0)         r201     r101    null:0  a0.0        0x22100B00           {ExBSO,$8}
(W&f0.0) send.ugm (8|M0)         r202     r102    null:0  a0.0        0x22100B00           {ExBSO,$1}
(W&f1.0) send.ugm (8|M0)         r203     r103    null:0  a0.0        0x22100B00           {ExBSO,$9}
(W&f0.0) send.ugm (8|M0)         r204     r104    null:0  a0.0        0x22100B00           {ExBSO,$2}
(W&f1.0) send.ugm (8|M0)         r205     r105    null:0  a0.0        0x22100B00           {ExBSO,$10}
(W&f0.0) send.ugm (8|M0)         r206     r106    null:0  a0.0        0x22100B00           {ExBSO,$3}
(W&f1.0) send.ugm (8|M0)         r207     r107    null:0  a0.0        0x22100B00           {ExBSO,$11}
(W&f0.0) send.ugm (8|M0)         r208     r108    null:0  a0.0        0x22100B00           {ExBSO,$4}
(W&f1.0) send.ugm (8|M0)         r209     r109    null:0  a0.0        0x22100B00           {ExBSO,$12}
(W&f0.0) send.ugm (8|M0)         r210     r110    null:0  a0.0        0x22100B00           {ExBSO,$5}
(W&f1.0) send.ugm (8|M0)         r211     r111    null:0  a0.0        0x22100B00           {ExBSO,$13}
(W&f0.0) send.ugm (8|M0)         r212     r112    null:0  a0.0        0x22100B00           {ExBSO,$6}
(W&f1.0) send.ugm (8|M0)         r213     r113    null:0  a0.0        0x22100B00           {ExBSO,$14}
(W&f0.0) send.ugm (8|M0)         r214     r114    null:0  a0.0        0x22100B00           {ExBSO,$7}
(W&f1.0) send.ugm (8|M0)         r215     r115    null:0  a0.0        0x22100B00           {ExBSO,$15}
        sync.allwr ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)
// channel 0: BF16 (ties to even) of the total, plus the old value, BF16 again.
(W)     shr (16|M0)              r230.0<1>:ud  r180.0<1;1,0>:ud  16:w                 {A@1}
(W)     and (16|M0)              r230.0<1>:ud  r230.0<1;1,0>:ud  1:uw                 {A@1}
(W)     add3 (16|M0)             r230.0<1>:ud  r230.0<1;0>:ud    r180.0<1;0>:ud    32767:uw             {A@1}
(W)     and (16|M0)              r232.0<1>:ud  r230.0<1;1,0>:ud  0xFFFF0000:ud        {A@1}
(W)     shl (16|M0)              r234.0<1>:ud  r200.0<1;1,0>:ud  16:w                 {A@1}
(W)     add (16|M0)              r234.0<1>:f   r234.0<1;1,0>:f   r232.0<1;1,0>:f      {A@1}
(W)     shr (16|M0)              r230.0<1>:ud  r234.0<1;1,0>:ud  16:w                 {A@1}
(W)     and (16|M0)              r230.0<1>:ud  r230.0<1;1,0>:ud  1:uw                 {A@1}
(W)     add3 (16|M0)             r230.0<1>:ud  r230.0<1;0>:ud    r234.0<1;0>:ud    32767:uw             {A@1}
(W)     shr (16|M0)              r236.0<1>:ud  r230.0<1;1,0>:ud  16:w                 {A@1}
(W&f0.0) send.ugm (8|M0)         null     r100    r236:1  a0.0        0x22000B04           {ExBSO,A@1,$0} // store.ugm.d16u32.a32
(W&f1.0) send.ugm (8|M0)         null     r101    r237:1  a0.0        0x22000B04           {ExBSO,$8}
(W)     shr (16|M0)              r230.0<1>:ud  r182.0<1;1,0>:ud  16:w                 {A@1}
(W)     and (16|M0)              r230.0<1>:ud  r230.0<1;1,0>:ud  1:uw                 {A@1}
(W)     add3 (16|M0)             r230.0<1>:ud  r230.0<1;0>:ud    r182.0<1;0>:ud    32767:uw             {A@1}
(W)     and (16|M0)              r232.0<1>:ud  r230.0<1;1,0>:ud  0xFFFF0000:ud        {A@1}
(W)     shl (16|M0)              r234.0<1>:ud  r202.0<1;1,0>:ud  16:w                 {A@1}
(W)     add (16|M0)              r234.0<1>:f   r234.0<1;1,0>:f   r232.0<1;1,0>:f      {A@1}
(W)     shr (16|M0)              r230.0<1>:ud  r234.0<1;1,0>:ud  16:w                 {A@1}
(W)     and (16|M0)              r230.0<1>:ud  r230.0<1;1,0>:ud  1:uw                 {A@1}
(W)     add3 (16|M0)             r230.0<1>:ud  r230.0<1;0>:ud    r234.0<1;0>:ud    32767:uw             {A@1}
(W)     shr (16|M0)              r238.0<1>:ud  r230.0<1;1,0>:ud  16:w                 {A@1}
(W&f0.0) send.ugm (8|M0)         null     r102    r238:1  a0.0        0x22000B04           {ExBSO,A@1,$1}
(W&f1.0) send.ugm (8|M0)         null     r103    r239:1  a0.0        0x22000B04           {ExBSO,$9}
(W)     shr (16|M0)              r230.0<1>:ud  r184.0<1;1,0>:ud  16:w                 {A@1}
(W)     and (16|M0)              r230.0<1>:ud  r230.0<1;1,0>:ud  1:uw                 {A@1}
(W)     add3 (16|M0)             r230.0<1>:ud  r230.0<1;0>:ud    r184.0<1;0>:ud    32767:uw             {A@1}
(W)     and (16|M0)              r232.0<1>:ud  r230.0<1;1,0>:ud  0xFFFF0000:ud        {A@1}
(W)     shl (16|M0)              r234.0<1>:ud  r204.0<1;1,0>:ud  16:w                 {A@1}
(W)     add (16|M0)              r234.0<1>:f   r234.0<1;1,0>:f   r232.0<1;1,0>:f      {A@1}
(W)     shr (16|M0)              r230.0<1>:ud  r234.0<1;1,0>:ud  16:w                 {A@1}
(W)     and (16|M0)              r230.0<1>:ud  r230.0<1;1,0>:ud  1:uw                 {A@1}
(W)     add3 (16|M0)             r230.0<1>:ud  r230.0<1;0>:ud    r234.0<1;0>:ud    32767:uw             {A@1}
(W)     shr (16|M0)              r240.0<1>:ud  r230.0<1;1,0>:ud  16:w                 {A@1}
(W&f0.0) send.ugm (8|M0)         null     r104    r240:1  a0.0        0x22000B04           {ExBSO,A@1,$2}
(W&f1.0) send.ugm (8|M0)         null     r105    r241:1  a0.0        0x22000B04           {ExBSO,$10}
(W)     shr (16|M0)              r230.0<1>:ud  r186.0<1;1,0>:ud  16:w                 {A@1}
(W)     and (16|M0)              r230.0<1>:ud  r230.0<1;1,0>:ud  1:uw                 {A@1}
(W)     add3 (16|M0)             r230.0<1>:ud  r230.0<1;0>:ud    r186.0<1;0>:ud    32767:uw             {A@1}
(W)     and (16|M0)              r232.0<1>:ud  r230.0<1;1,0>:ud  0xFFFF0000:ud        {A@1}
(W)     shl (16|M0)              r234.0<1>:ud  r206.0<1;1,0>:ud  16:w                 {A@1}
(W)     add (16|M0)              r234.0<1>:f   r234.0<1;1,0>:f   r232.0<1;1,0>:f      {A@1}
(W)     shr (16|M0)              r230.0<1>:ud  r234.0<1;1,0>:ud  16:w                 {A@1}
(W)     and (16|M0)              r230.0<1>:ud  r230.0<1;1,0>:ud  1:uw                 {A@1}
(W)     add3 (16|M0)             r230.0<1>:ud  r230.0<1;0>:ud    r234.0<1;0>:ud    32767:uw             {A@1}
(W)     shr (16|M0)              r242.0<1>:ud  r230.0<1;1,0>:ud  16:w                 {A@1}
(W&f0.0) send.ugm (8|M0)         null     r106    r242:1  a0.0        0x22000B04           {ExBSO,A@1,$3}
(W&f1.0) send.ugm (8|M0)         null     r107    r243:1  a0.0        0x22000B04           {ExBSO,$11}
(W)     shr (16|M0)              r230.0<1>:ud  r188.0<1;1,0>:ud  16:w                 {A@1}
(W)     and (16|M0)              r230.0<1>:ud  r230.0<1;1,0>:ud  1:uw                 {A@1}
(W)     add3 (16|M0)             r230.0<1>:ud  r230.0<1;0>:ud    r188.0<1;0>:ud    32767:uw             {A@1}
(W)     and (16|M0)              r232.0<1>:ud  r230.0<1;1,0>:ud  0xFFFF0000:ud        {A@1}
(W)     shl (16|M0)              r234.0<1>:ud  r208.0<1;1,0>:ud  16:w                 {A@1}
(W)     add (16|M0)              r234.0<1>:f   r234.0<1;1,0>:f   r232.0<1;1,0>:f      {A@1}
(W)     shr (16|M0)              r230.0<1>:ud  r234.0<1;1,0>:ud  16:w                 {A@1}
(W)     and (16|M0)              r230.0<1>:ud  r230.0<1;1,0>:ud  1:uw                 {A@1}
(W)     add3 (16|M0)             r230.0<1>:ud  r230.0<1;0>:ud    r234.0<1;0>:ud    32767:uw             {A@1}
(W)     shr (16|M0)              r244.0<1>:ud  r230.0<1;1,0>:ud  16:w                 {A@1}
(W&f0.0) send.ugm (8|M0)         null     r108    r244:1  a0.0        0x22000B04           {ExBSO,A@1,$4}
(W&f1.0) send.ugm (8|M0)         null     r109    r245:1  a0.0        0x22000B04           {ExBSO,$12}
(W)     shr (16|M0)              r230.0<1>:ud  r190.0<1;1,0>:ud  16:w                 {A@1}
(W)     and (16|M0)              r230.0<1>:ud  r230.0<1;1,0>:ud  1:uw                 {A@1}
(W)     add3 (16|M0)             r230.0<1>:ud  r230.0<1;0>:ud    r190.0<1;0>:ud    32767:uw             {A@1}
(W)     and (16|M0)              r232.0<1>:ud  r230.0<1;1,0>:ud  0xFFFF0000:ud        {A@1}
(W)     shl (16|M0)              r234.0<1>:ud  r210.0<1;1,0>:ud  16:w                 {A@1}
(W)     add (16|M0)              r234.0<1>:f   r234.0<1;1,0>:f   r232.0<1;1,0>:f      {A@1}
(W)     shr (16|M0)              r230.0<1>:ud  r234.0<1;1,0>:ud  16:w                 {A@1}
(W)     and (16|M0)              r230.0<1>:ud  r230.0<1;1,0>:ud  1:uw                 {A@1}
(W)     add3 (16|M0)             r230.0<1>:ud  r230.0<1;0>:ud    r234.0<1;0>:ud    32767:uw             {A@1}
(W)     shr (16|M0)              r246.0<1>:ud  r230.0<1;1,0>:ud  16:w                 {A@1}
(W&f0.0) send.ugm (8|M0)         null     r110    r246:1  a0.0        0x22000B04           {ExBSO,A@1,$5}
(W&f1.0) send.ugm (8|M0)         null     r111    r247:1  a0.0        0x22000B04           {ExBSO,$13}
(W)     shr (16|M0)              r230.0<1>:ud  r192.0<1;1,0>:ud  16:w                 {A@1}
(W)     and (16|M0)              r230.0<1>:ud  r230.0<1;1,0>:ud  1:uw                 {A@1}
(W)     add3 (16|M0)             r230.0<1>:ud  r230.0<1;0>:ud    r192.0<1;0>:ud    32767:uw             {A@1}
(W)     and (16|M0)              r232.0<1>:ud  r230.0<1;1,0>:ud  0xFFFF0000:ud        {A@1}
(W)     shl (16|M0)              r234.0<1>:ud  r212.0<1;1,0>:ud  16:w                 {A@1}
(W)     add (16|M0)              r234.0<1>:f   r234.0<1;1,0>:f   r232.0<1;1,0>:f      {A@1}
(W)     shr (16|M0)              r230.0<1>:ud  r234.0<1;1,0>:ud  16:w                 {A@1}
(W)     and (16|M0)              r230.0<1>:ud  r230.0<1;1,0>:ud  1:uw                 {A@1}
(W)     add3 (16|M0)             r230.0<1>:ud  r230.0<1;0>:ud    r234.0<1;0>:ud    32767:uw             {A@1}
(W)     shr (16|M0)              r248.0<1>:ud  r230.0<1;1,0>:ud  16:w                 {A@1}
(W&f0.0) send.ugm (8|M0)         null     r112    r248:1  a0.0        0x22000B04           {ExBSO,A@1,$6}
(W&f1.0) send.ugm (8|M0)         null     r113    r249:1  a0.0        0x22000B04           {ExBSO,$14}
(W)     shr (16|M0)              r230.0<1>:ud  r194.0<1;1,0>:ud  16:w                 {A@1}
(W)     and (16|M0)              r230.0<1>:ud  r230.0<1;1,0>:ud  1:uw                 {A@1}
(W)     add3 (16|M0)             r230.0<1>:ud  r230.0<1;0>:ud    r194.0<1;0>:ud    32767:uw             {A@1}
(W)     and (16|M0)              r232.0<1>:ud  r230.0<1;1,0>:ud  0xFFFF0000:ud        {A@1}
(W)     shl (16|M0)              r234.0<1>:ud  r214.0<1;1,0>:ud  16:w                 {A@1}
(W)     add (16|M0)              r234.0<1>:f   r234.0<1;1,0>:f   r232.0<1;1,0>:f      {A@1}
(W)     shr (16|M0)              r230.0<1>:ud  r234.0<1;1,0>:ud  16:w                 {A@1}
(W)     and (16|M0)              r230.0<1>:ud  r230.0<1;1,0>:ud  1:uw                 {A@1}
(W)     add3 (16|M0)             r230.0<1>:ud  r230.0<1;0>:ud    r234.0<1;0>:ud    32767:uw             {A@1}
(W)     shr (16|M0)              r250.0<1>:ud  r230.0<1;1,0>:ud  16:w                 {A@1}
(W&f0.0) send.ugm (8|M0)         null     r114    r250:1  a0.0        0x22000B04           {ExBSO,A@1,$7}
(W&f1.0) send.ugm (8|M0)         null     r115    r251:1  a0.0        0x22000B04           {ExBSO,$15}
(W)     jmpi                                 Lend
Lplain:
(W)     shr (16|M0)              r230.0<1>:ud  r180.0<1;1,0>:ud  16:w                 {A@1}
(W)     and (16|M0)              r230.0<1>:ud  r230.0<1;1,0>:ud  1:uw                 {A@1}
(W)     add3 (16|M0)             r230.0<1>:ud  r230.0<1;0>:ud    r180.0<1;0>:ud    32767:uw             {A@1}
(W)     shr (16|M0)              r236.0<1>:ud  r230.0<1;1,0>:ud  16:w                 {A@1}
(W&f0.0) send.ugm (8|M0)         null     r100    r236:1  a0.0        0x22000B04           {ExBSO,A@1,$0}
(W&f1.0) send.ugm (8|M0)         null     r101    r237:1  a0.0        0x22000B04           {ExBSO,$8}
(W)     shr (16|M0)              r230.0<1>:ud  r182.0<1;1,0>:ud  16:w                 {A@1}
(W)     and (16|M0)              r230.0<1>:ud  r230.0<1;1,0>:ud  1:uw                 {A@1}
(W)     add3 (16|M0)             r230.0<1>:ud  r230.0<1;0>:ud    r182.0<1;0>:ud    32767:uw             {A@1}
(W)     shr (16|M0)              r238.0<1>:ud  r230.0<1;1,0>:ud  16:w                 {A@1}
(W&f0.0) send.ugm (8|M0)         null     r102    r238:1  a0.0        0x22000B04           {ExBSO,A@1,$1}
(W&f1.0) send.ugm (8|M0)         null     r103    r239:1  a0.0        0x22000B04           {ExBSO,$9}
(W)     shr (16|M0)              r230.0<1>:ud  r184.0<1;1,0>:ud  16:w                 {A@1}
(W)     and (16|M0)              r230.0<1>:ud  r230.0<1;1,0>:ud  1:uw                 {A@1}
(W)     add3 (16|M0)             r230.0<1>:ud  r230.0<1;0>:ud    r184.0<1;0>:ud    32767:uw             {A@1}
(W)     shr (16|M0)              r240.0<1>:ud  r230.0<1;1,0>:ud  16:w                 {A@1}
(W&f0.0) send.ugm (8|M0)         null     r104    r240:1  a0.0        0x22000B04           {ExBSO,A@1,$2}
(W&f1.0) send.ugm (8|M0)         null     r105    r241:1  a0.0        0x22000B04           {ExBSO,$10}
(W)     shr (16|M0)              r230.0<1>:ud  r186.0<1;1,0>:ud  16:w                 {A@1}
(W)     and (16|M0)              r230.0<1>:ud  r230.0<1;1,0>:ud  1:uw                 {A@1}
(W)     add3 (16|M0)             r230.0<1>:ud  r230.0<1;0>:ud    r186.0<1;0>:ud    32767:uw             {A@1}
(W)     shr (16|M0)              r242.0<1>:ud  r230.0<1;1,0>:ud  16:w                 {A@1}
(W&f0.0) send.ugm (8|M0)         null     r106    r242:1  a0.0        0x22000B04           {ExBSO,A@1,$3}
(W&f1.0) send.ugm (8|M0)         null     r107    r243:1  a0.0        0x22000B04           {ExBSO,$11}
(W)     shr (16|M0)              r230.0<1>:ud  r188.0<1;1,0>:ud  16:w                 {A@1}
(W)     and (16|M0)              r230.0<1>:ud  r230.0<1;1,0>:ud  1:uw                 {A@1}
(W)     add3 (16|M0)             r230.0<1>:ud  r230.0<1;0>:ud    r188.0<1;0>:ud    32767:uw             {A@1}
(W)     shr (16|M0)              r244.0<1>:ud  r230.0<1;1,0>:ud  16:w                 {A@1}
(W&f0.0) send.ugm (8|M0)         null     r108    r244:1  a0.0        0x22000B04           {ExBSO,A@1,$4}
(W&f1.0) send.ugm (8|M0)         null     r109    r245:1  a0.0        0x22000B04           {ExBSO,$12}
(W)     shr (16|M0)              r230.0<1>:ud  r190.0<1;1,0>:ud  16:w                 {A@1}
(W)     and (16|M0)              r230.0<1>:ud  r230.0<1;1,0>:ud  1:uw                 {A@1}
(W)     add3 (16|M0)             r230.0<1>:ud  r230.0<1;0>:ud    r190.0<1;0>:ud    32767:uw             {A@1}
(W)     shr (16|M0)              r246.0<1>:ud  r230.0<1;1,0>:ud  16:w                 {A@1}
(W&f0.0) send.ugm (8|M0)         null     r110    r246:1  a0.0        0x22000B04           {ExBSO,A@1,$5}
(W&f1.0) send.ugm (8|M0)         null     r111    r247:1  a0.0        0x22000B04           {ExBSO,$13}
(W)     shr (16|M0)              r230.0<1>:ud  r192.0<1;1,0>:ud  16:w                 {A@1}
(W)     and (16|M0)              r230.0<1>:ud  r230.0<1;1,0>:ud  1:uw                 {A@1}
(W)     add3 (16|M0)             r230.0<1>:ud  r230.0<1;0>:ud    r192.0<1;0>:ud    32767:uw             {A@1}
(W)     shr (16|M0)              r248.0<1>:ud  r230.0<1;1,0>:ud  16:w                 {A@1}
(W&f0.0) send.ugm (8|M0)         null     r112    r248:1  a0.0        0x22000B04           {ExBSO,A@1,$6}
(W&f1.0) send.ugm (8|M0)         null     r113    r249:1  a0.0        0x22000B04           {ExBSO,$14}
(W)     shr (16|M0)              r230.0<1>:ud  r194.0<1;1,0>:ud  16:w                 {A@1}
(W)     and (16|M0)              r230.0<1>:ud  r230.0<1;1,0>:ud  1:uw                 {A@1}
(W)     add3 (16|M0)             r230.0<1>:ud  r230.0<1;0>:ud    r194.0<1;0>:ud    32767:uw             {A@1}
(W)     shr (16|M0)              r250.0<1>:ud  r230.0<1;1,0>:ud  16:w                 {A@1}
(W&f0.0) send.ugm (8|M0)         null     r114    r250:1  a0.0        0x22000B04           {ExBSO,A@1,$7}
(W&f1.0) send.ugm (8|M0)         null     r115    r251:1  a0.0        0x22000B04           {ExBSO,$15}
(W)     jmpi                                 Lend

// Step (one row): a thread takes 8 output channels and all input pairs. Lane p is the virtual part p of the
// shipped kernel: it takes input pairs p*4+32i..+3, so lanes are not channels and the channels are registers.
// Weight gather m returns register c = channel c, lanes p = pair p*4+32i+m: word index 4p+m of the pair block,
// lanes 4-7 one 16-pair block further. x gather: register m, lane p = pair 32i+4p+m.
Lstep:
(W)     and (8|M0)               r11.0<1>:d    r9.0<1;1,0>:d     3:uw                 {A@1}
(W)     shl (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    10:w                 {A@1}
(W)     add (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    r8.7<0;1,0>:d        {A@1}
(W)     cmp (8|M0)    (ge)f0.0   null<1>:d     r9.0<1;1,0>:d     4:w                  {A@1}
(W&f0.0) add (8|M0)              r11.0<1>:d    r11.0<1;1,0>:d    r19.3<0;1,0>:d       {A@1}
(W)     add (8|M0)               r12.0<1>:d    r11.0<1;1,0>:d    256:w                {A@1}
(W)     add (8|M0)               r13.0<1>:d    r11.0<1;1,0>:d    512:w                {A@1}
(W)     add (8|M0)               r14.0<1>:d    r11.0<1;1,0>:d    768:w                {A@1}
(W)     shl (8|M0)               r15.0<1>:d    r9.0<1;1,0>:d     4:w                  {A@1}
(W)     shr (1|M0)               r19.2<1>:ud   r8.5<0;1,0>:ud    5:w
(W)     add (1|M0)               r19.1<1>:d    r19.2<0;1,0>:d    -1:w                 {A@1}
(W)     mov (16|M0)              r128.0<1>:f   0.0:f
(W)     mov (16|M0)              r130.0<1>:f   0.0:f
(W)     mov (16|M0)              r132.0<1>:f   0.0:f
(W)     mov (16|M0)              r134.0<1>:f   0.0:f
(W)     mov (16|M0)              r136.0<1>:f   0.0:f
(W)     mov (16|M0)              r138.0<1>:f   0.0:f
(W)     mov (16|M0)              r140.0<1>:f   0.0:f
(W)     mov (16|M0)              r142.0<1>:f   0.0:f
(W)     mov (16|M0)              r144.0<1>:f   0.0:f
(W)     mov (16|M0)              r146.0<1>:f   0.0:f
(W)     mov (16|M0)              r148.0<1>:f   0.0:f
(W)     mov (16|M0)              r150.0<1>:f   0.0:f
(W)     mov (16|M0)              r152.0<1>:f   0.0:f
(W)     mov (16|M0)              r154.0<1>:f   0.0:f
(W)     mov (16|M0)              r156.0<1>:f   0.0:f
(W)     mov (16|M0)              r158.0<1>:f   0.0:f
(W)     mov (16|M0)              r160.0<1>:f   0.0:f
(W)     mov (16|M0)              r162.0<1>:f   0.0:f
(W)     mov (16|M0)              r164.0<1>:f   0.0:f
(W)     mov (16|M0)              r166.0<1>:f   0.0:f
(W)     mov (16|M0)              r168.0<1>:f   0.0:f
(W)     mov (16|M0)              r170.0<1>:f   0.0:f
(W)     mov (16|M0)              r172.0<1>:f   0.0:f
(W)     mov (16|M0)              r174.0<1>:f   0.0:f
(W)     mov (16|M0)              r176.0<1>:f   0.0:f
(W)     mov (16|M0)              r178.0<1>:f   0.0:f
(W)     mov (16|M0)              r180.0<1>:f   0.0:f
(W)     mov (16|M0)              r182.0<1>:f   0.0:f
(W)     mov (16|M0)              r184.0<1>:f   0.0:f
(W)     mov (16|M0)              r186.0<1>:f   0.0:f
(W)     mov (16|M0)              r188.0<1>:f   0.0:f
(W)     mov (16|M0)              r190.0<1>:f   0.0:f
(W)     send.ugm (8|M0)          r20      r11     null:0  a0.1        0x22804500           {ExBSO,A@1,$0} // load.ugm.d32x8.a32
(W)     send.ugm (8|M0)          r28      r12     null:0  a0.1        0x22804500           {ExBSO,$1}
(W)     send.ugm (8|M0)          r36      r13     null:0  a0.1        0x22804500           {ExBSO,$2}
(W)     send.ugm (8|M0)          r44      r14     null:0  a0.1        0x22804500           {ExBSO,$3}
(W)     send.ugm (8|M0)          r52      r15     null:0  a0.0        0x22403500           {ExBSO,$4} // load.ugm.d32x4.a32
Lsloop:
        sync.allwr ($0,$1,$2,$3,$4)
(W)     add (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    r19.5<0;1,0>:d       {A@1}
(W)     add (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    r19.5<0;1,0>:d
(W)     add (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    r19.5<0;1,0>:d
(W)     add (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    r19.5<0;1,0>:d
(W)     add (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    128:w
// weights low halves r56+8m+c, high halves r88+8m+c; x low r120+m, high r124+m.
(W)     shl (16|M0)              r56.0<1>:d    r20.0<1;1,0>:d    16:w
(W)     shl (16|M0)              r58.0<1>:d    r22.0<1;1,0>:d    16:w
(W)     shl (16|M0)              r60.0<1>:d    r24.0<1;1,0>:d    16:w
(W)     shl (16|M0)              r62.0<1>:d    r26.0<1;1,0>:d    16:w
(W)     shl (16|M0)              r64.0<1>:d    r28.0<1;1,0>:d    16:w
(W)     shl (16|M0)              r66.0<1>:d    r30.0<1;1,0>:d    16:w
(W)     shl (16|M0)              r68.0<1>:d    r32.0<1;1,0>:d    16:w
(W)     shl (16|M0)              r70.0<1>:d    r34.0<1;1,0>:d    16:w
(W)     shl (16|M0)              r72.0<1>:d    r36.0<1;1,0>:d    16:w
(W)     shl (16|M0)              r74.0<1>:d    r38.0<1;1,0>:d    16:w
(W)     shl (16|M0)              r76.0<1>:d    r40.0<1;1,0>:d    16:w
(W)     shl (16|M0)              r78.0<1>:d    r42.0<1;1,0>:d    16:w
(W)     shl (16|M0)              r80.0<1>:d    r44.0<1;1,0>:d    16:w
(W)     shl (16|M0)              r82.0<1>:d    r46.0<1;1,0>:d    16:w
(W)     shl (16|M0)              r84.0<1>:d    r48.0<1;1,0>:d    16:w
(W)     shl (16|M0)              r86.0<1>:d    r50.0<1;1,0>:d    16:w
(W)     and (16|M0)              r88.0<1>:d    r20.0<1;1,0>:d    -65536:d
(W)     and (16|M0)              r90.0<1>:d    r22.0<1;1,0>:d    -65536:d
(W)     and (16|M0)              r92.0<1>:d    r24.0<1;1,0>:d    -65536:d
(W)     and (16|M0)              r94.0<1>:d    r26.0<1;1,0>:d    -65536:d
(W)     and (16|M0)              r96.0<1>:d    r28.0<1;1,0>:d    -65536:d
(W)     and (16|M0)              r98.0<1>:d    r30.0<1;1,0>:d    -65536:d
(W)     and (16|M0)              r100.0<1>:d   r32.0<1;1,0>:d    -65536:d
(W)     and (16|M0)              r102.0<1>:d   r34.0<1;1,0>:d    -65536:d
(W)     and (16|M0)              r104.0<1>:d   r36.0<1;1,0>:d    -65536:d
(W)     and (16|M0)              r106.0<1>:d   r38.0<1;1,0>:d    -65536:d
(W)     and (16|M0)              r108.0<1>:d   r40.0<1;1,0>:d    -65536:d
(W)     and (16|M0)              r110.0<1>:d   r42.0<1;1,0>:d    -65536:d
(W)     and (16|M0)              r112.0<1>:d   r44.0<1;1,0>:d    -65536:d
(W)     and (16|M0)              r114.0<1>:d   r46.0<1;1,0>:d    -65536:d
(W)     and (16|M0)              r116.0<1>:d   r48.0<1;1,0>:d    -65536:d
(W)     and (16|M0)              r118.0<1>:d   r50.0<1;1,0>:d    -65536:d
(W)     shl (16|M0)              r120.0<1>:d   r52.0<1;1,0>:d    16:w
(W)     shl (16|M0)              r122.0<1>:d   r54.0<1;1,0>:d    16:w
(W)     and (16|M0)              r124.0<1>:d   r52.0<1;1,0>:d    -65536:d
(W)     and (16|M0)              r126.0<1>:d   r54.0<1;1,0>:d    -65536:d
(W)     cmp (1|M0)    (eq)f0.0   null<1>:ud    r19.1<0;1,0>:ud   0:w
(W&f0.0) jmpi                               Lsnoload
(W)     send.ugm (8|M0)          r20      r11     null:0  a0.1        0x22804500           {ExBSO,A@1,$0}
(W)     send.ugm (8|M0)          r28      r12     null:0  a0.1        0x22804500           {ExBSO,$1}
(W)     send.ugm (8|M0)          r36      r13     null:0  a0.1        0x22804500           {ExBSO,$2}
(W)     send.ugm (8|M0)          r44      r14     null:0  a0.1        0x22804500           {ExBSO,$3}
(W)     send.ugm (8|M0)          r52      r15     null:0  a0.0        0x22403500           {ExBSO,$4}
(W)     add (1|M0)               r19.1<1>:d    r19.1<0;1,0>:d    -1:w
Lsnoload:
// sum(c, j) in r128+8j+c, lanes p; j = 2m for the low half of pair m, 2m+1 for the high half.
(W)     mad (8|M0)               r128.0<1>:f   r128.0<1;0>:f     r56.0<1;0>:f      r120.0<1>:f          {A@1}
(W)     mad (8|M0)               r129.0<1>:f   r129.0<1;0>:f     r57.0<1;0>:f      r120.0<1>:f
(W)     mad (8|M0)               r130.0<1>:f   r130.0<1;0>:f     r58.0<1;0>:f      r120.0<1>:f
(W)     mad (8|M0)               r131.0<1>:f   r131.0<1;0>:f     r59.0<1;0>:f      r120.0<1>:f
(W)     mad (8|M0)               r132.0<1>:f   r132.0<1;0>:f     r60.0<1;0>:f      r120.0<1>:f
(W)     mad (8|M0)               r133.0<1>:f   r133.0<1;0>:f     r61.0<1;0>:f      r120.0<1>:f
(W)     mad (8|M0)               r134.0<1>:f   r134.0<1;0>:f     r62.0<1;0>:f      r120.0<1>:f
(W)     mad (8|M0)               r135.0<1>:f   r135.0<1;0>:f     r63.0<1;0>:f      r120.0<1>:f
(W)     mad (8|M0)               r136.0<1>:f   r136.0<1;0>:f     r88.0<1;0>:f      r124.0<1>:f
(W)     mad (8|M0)               r137.0<1>:f   r137.0<1;0>:f     r89.0<1;0>:f      r124.0<1>:f
(W)     mad (8|M0)               r138.0<1>:f   r138.0<1;0>:f     r90.0<1;0>:f      r124.0<1>:f
(W)     mad (8|M0)               r139.0<1>:f   r139.0<1;0>:f     r91.0<1;0>:f      r124.0<1>:f
(W)     mad (8|M0)               r140.0<1>:f   r140.0<1;0>:f     r92.0<1;0>:f      r124.0<1>:f
(W)     mad (8|M0)               r141.0<1>:f   r141.0<1;0>:f     r93.0<1;0>:f      r124.0<1>:f
(W)     mad (8|M0)               r142.0<1>:f   r142.0<1;0>:f     r94.0<1;0>:f      r124.0<1>:f
(W)     mad (8|M0)               r143.0<1>:f   r143.0<1;0>:f     r95.0<1;0>:f      r124.0<1>:f
(W)     mad (8|M0)               r144.0<1>:f   r144.0<1;0>:f     r64.0<1;0>:f      r121.0<1>:f
(W)     mad (8|M0)               r145.0<1>:f   r145.0<1;0>:f     r65.0<1;0>:f      r121.0<1>:f
(W)     mad (8|M0)               r146.0<1>:f   r146.0<1;0>:f     r66.0<1;0>:f      r121.0<1>:f
(W)     mad (8|M0)               r147.0<1>:f   r147.0<1;0>:f     r67.0<1;0>:f      r121.0<1>:f
(W)     mad (8|M0)               r148.0<1>:f   r148.0<1;0>:f     r68.0<1;0>:f      r121.0<1>:f
(W)     mad (8|M0)               r149.0<1>:f   r149.0<1;0>:f     r69.0<1;0>:f      r121.0<1>:f
(W)     mad (8|M0)               r150.0<1>:f   r150.0<1;0>:f     r70.0<1;0>:f      r121.0<1>:f
(W)     mad (8|M0)               r151.0<1>:f   r151.0<1;0>:f     r71.0<1;0>:f      r121.0<1>:f
(W)     mad (8|M0)               r152.0<1>:f   r152.0<1;0>:f     r96.0<1;0>:f      r125.0<1>:f
(W)     mad (8|M0)               r153.0<1>:f   r153.0<1;0>:f     r97.0<1;0>:f      r125.0<1>:f
(W)     mad (8|M0)               r154.0<1>:f   r154.0<1;0>:f     r98.0<1;0>:f      r125.0<1>:f
(W)     mad (8|M0)               r155.0<1>:f   r155.0<1;0>:f     r99.0<1;0>:f      r125.0<1>:f
(W)     mad (8|M0)               r156.0<1>:f   r156.0<1;0>:f     r100.0<1;0>:f     r125.0<1>:f
(W)     mad (8|M0)               r157.0<1>:f   r157.0<1;0>:f     r101.0<1;0>:f     r125.0<1>:f
(W)     mad (8|M0)               r158.0<1>:f   r158.0<1;0>:f     r102.0<1;0>:f     r125.0<1>:f
(W)     mad (8|M0)               r159.0<1>:f   r159.0<1;0>:f     r103.0<1;0>:f     r125.0<1>:f
(W)     mad (8|M0)               r160.0<1>:f   r160.0<1;0>:f     r72.0<1;0>:f      r122.0<1>:f
(W)     mad (8|M0)               r161.0<1>:f   r161.0<1;0>:f     r73.0<1;0>:f      r122.0<1>:f
(W)     mad (8|M0)               r162.0<1>:f   r162.0<1;0>:f     r74.0<1;0>:f      r122.0<1>:f
(W)     mad (8|M0)               r163.0<1>:f   r163.0<1;0>:f     r75.0<1;0>:f      r122.0<1>:f
(W)     mad (8|M0)               r164.0<1>:f   r164.0<1;0>:f     r76.0<1;0>:f      r122.0<1>:f
(W)     mad (8|M0)               r165.0<1>:f   r165.0<1;0>:f     r77.0<1;0>:f      r122.0<1>:f
(W)     mad (8|M0)               r166.0<1>:f   r166.0<1;0>:f     r78.0<1;0>:f      r122.0<1>:f
(W)     mad (8|M0)               r167.0<1>:f   r167.0<1;0>:f     r79.0<1;0>:f      r122.0<1>:f
(W)     mad (8|M0)               r168.0<1>:f   r168.0<1;0>:f     r104.0<1;0>:f     r126.0<1>:f
(W)     mad (8|M0)               r169.0<1>:f   r169.0<1;0>:f     r105.0<1;0>:f     r126.0<1>:f
(W)     mad (8|M0)               r170.0<1>:f   r170.0<1;0>:f     r106.0<1;0>:f     r126.0<1>:f
(W)     mad (8|M0)               r171.0<1>:f   r171.0<1;0>:f     r107.0<1;0>:f     r126.0<1>:f
(W)     mad (8|M0)               r172.0<1>:f   r172.0<1;0>:f     r108.0<1;0>:f     r126.0<1>:f
(W)     mad (8|M0)               r173.0<1>:f   r173.0<1;0>:f     r109.0<1;0>:f     r126.0<1>:f
(W)     mad (8|M0)               r174.0<1>:f   r174.0<1;0>:f     r110.0<1;0>:f     r126.0<1>:f
(W)     mad (8|M0)               r175.0<1>:f   r175.0<1;0>:f     r111.0<1;0>:f     r126.0<1>:f
(W)     mad (8|M0)               r176.0<1>:f   r176.0<1;0>:f     r80.0<1;0>:f      r123.0<1>:f
(W)     mad (8|M0)               r177.0<1>:f   r177.0<1;0>:f     r81.0<1;0>:f      r123.0<1>:f
(W)     mad (8|M0)               r178.0<1>:f   r178.0<1;0>:f     r82.0<1;0>:f      r123.0<1>:f
(W)     mad (8|M0)               r179.0<1>:f   r179.0<1;0>:f     r83.0<1;0>:f      r123.0<1>:f
(W)     mad (8|M0)               r180.0<1>:f   r180.0<1;0>:f     r84.0<1;0>:f      r123.0<1>:f
(W)     mad (8|M0)               r181.0<1>:f   r181.0<1;0>:f     r85.0<1;0>:f      r123.0<1>:f
(W)     mad (8|M0)               r182.0<1>:f   r182.0<1;0>:f     r86.0<1;0>:f      r123.0<1>:f
(W)     mad (8|M0)               r183.0<1>:f   r183.0<1;0>:f     r87.0<1;0>:f      r123.0<1>:f
(W)     mad (8|M0)               r184.0<1>:f   r184.0<1;0>:f     r112.0<1;0>:f     r127.0<1>:f
(W)     mad (8|M0)               r185.0<1>:f   r185.0<1;0>:f     r113.0<1;0>:f     r127.0<1>:f
(W)     mad (8|M0)               r186.0<1>:f   r186.0<1;0>:f     r114.0<1;0>:f     r127.0<1>:f
(W)     mad (8|M0)               r187.0<1>:f   r187.0<1;0>:f     r115.0<1;0>:f     r127.0<1>:f
(W)     mad (8|M0)               r188.0<1>:f   r188.0<1;0>:f     r116.0<1;0>:f     r127.0<1>:f
(W)     mad (8|M0)               r189.0<1>:f   r189.0<1;0>:f     r117.0<1;0>:f     r127.0<1>:f
(W)     mad (8|M0)               r190.0<1>:f   r190.0<1;0>:f     r118.0<1;0>:f     r127.0<1>:f
(W)     mad (8|M0)               r191.0<1>:f   r191.0<1;0>:f     r119.0<1;0>:f     r127.0<1>:f
(W)     add (1|M0)               r19.2<1>:d    r19.2<0;1,0>:d    -1:w
(W)     cmp (1|M0)    (ne)f0.0   null<1>:ud    r19.2<0;1,0>:ud   0:w                  {I@1}
(W&f0.0) jmpi                                Lsloop
// Sum over the parts p of each sum(c, j), as ((0+4)+(2+6))+((1+5)+(3+7)), two channels in one register pair at a
// time; the result of channel c goes to lane c of register 192+j.
(W)     mov (8|M0)               r200.0<1>:ud  r128.0<8;4,1>:ud                      {A@1}
(W)     mov (8|M0)               r201.0<1>:ud  r128.4<8;4,1>:ud                      {A@1}
(W)     add (8|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (4|M0)               r200.0<1>:ud  r202.0<4;2,1>:ud                      {A@1}
(W)     mov (4|M0)               r201.0<1>:ud  r202.2<4;2,1>:ud                      {A@1}
(W)     add (4|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r200.0<1>:ud  r202.0<2;1,0>:ud                      {A@1}
(W)     mov (2|M0)               r201.0<1>:ud  r202.1<2;1,0>:ud                      {A@1}
(W)     add (2|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r192.0<1>:ud  r202.0<1;1,0>:ud                      {A@1}
(W)     mov (8|M0)               r200.0<1>:ud  r130.0<8;4,1>:ud                      {A@1}
(W)     mov (8|M0)               r201.0<1>:ud  r130.4<8;4,1>:ud                      {A@1}
(W)     add (8|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (4|M0)               r200.0<1>:ud  r202.0<4;2,1>:ud                      {A@1}
(W)     mov (4|M0)               r201.0<1>:ud  r202.2<4;2,1>:ud                      {A@1}
(W)     add (4|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r200.0<1>:ud  r202.0<2;1,0>:ud                      {A@1}
(W)     mov (2|M0)               r201.0<1>:ud  r202.1<2;1,0>:ud                      {A@1}
(W)     add (2|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r192.2<1>:ud  r202.0<1;1,0>:ud                      {A@1}
(W)     mov (8|M0)               r200.0<1>:ud  r132.0<8;4,1>:ud                      {A@1}
(W)     mov (8|M0)               r201.0<1>:ud  r132.4<8;4,1>:ud                      {A@1}
(W)     add (8|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (4|M0)               r200.0<1>:ud  r202.0<4;2,1>:ud                      {A@1}
(W)     mov (4|M0)               r201.0<1>:ud  r202.2<4;2,1>:ud                      {A@1}
(W)     add (4|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r200.0<1>:ud  r202.0<2;1,0>:ud                      {A@1}
(W)     mov (2|M0)               r201.0<1>:ud  r202.1<2;1,0>:ud                      {A@1}
(W)     add (2|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r192.4<1>:ud  r202.0<1;1,0>:ud                      {A@1}
(W)     mov (8|M0)               r200.0<1>:ud  r134.0<8;4,1>:ud                      {A@1}
(W)     mov (8|M0)               r201.0<1>:ud  r134.4<8;4,1>:ud                      {A@1}
(W)     add (8|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (4|M0)               r200.0<1>:ud  r202.0<4;2,1>:ud                      {A@1}
(W)     mov (4|M0)               r201.0<1>:ud  r202.2<4;2,1>:ud                      {A@1}
(W)     add (4|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r200.0<1>:ud  r202.0<2;1,0>:ud                      {A@1}
(W)     mov (2|M0)               r201.0<1>:ud  r202.1<2;1,0>:ud                      {A@1}
(W)     add (2|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r192.6<1>:ud  r202.0<1;1,0>:ud                      {A@1}
(W)     mov (8|M0)               r200.0<1>:ud  r136.0<8;4,1>:ud                      {A@1}
(W)     mov (8|M0)               r201.0<1>:ud  r136.4<8;4,1>:ud                      {A@1}
(W)     add (8|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (4|M0)               r200.0<1>:ud  r202.0<4;2,1>:ud                      {A@1}
(W)     mov (4|M0)               r201.0<1>:ud  r202.2<4;2,1>:ud                      {A@1}
(W)     add (4|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r200.0<1>:ud  r202.0<2;1,0>:ud                      {A@1}
(W)     mov (2|M0)               r201.0<1>:ud  r202.1<2;1,0>:ud                      {A@1}
(W)     add (2|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r193.0<1>:ud  r202.0<1;1,0>:ud                      {A@1}
(W)     mov (8|M0)               r200.0<1>:ud  r138.0<8;4,1>:ud                      {A@1}
(W)     mov (8|M0)               r201.0<1>:ud  r138.4<8;4,1>:ud                      {A@1}
(W)     add (8|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (4|M0)               r200.0<1>:ud  r202.0<4;2,1>:ud                      {A@1}
(W)     mov (4|M0)               r201.0<1>:ud  r202.2<4;2,1>:ud                      {A@1}
(W)     add (4|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r200.0<1>:ud  r202.0<2;1,0>:ud                      {A@1}
(W)     mov (2|M0)               r201.0<1>:ud  r202.1<2;1,0>:ud                      {A@1}
(W)     add (2|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r193.2<1>:ud  r202.0<1;1,0>:ud                      {A@1}
(W)     mov (8|M0)               r200.0<1>:ud  r140.0<8;4,1>:ud                      {A@1}
(W)     mov (8|M0)               r201.0<1>:ud  r140.4<8;4,1>:ud                      {A@1}
(W)     add (8|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (4|M0)               r200.0<1>:ud  r202.0<4;2,1>:ud                      {A@1}
(W)     mov (4|M0)               r201.0<1>:ud  r202.2<4;2,1>:ud                      {A@1}
(W)     add (4|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r200.0<1>:ud  r202.0<2;1,0>:ud                      {A@1}
(W)     mov (2|M0)               r201.0<1>:ud  r202.1<2;1,0>:ud                      {A@1}
(W)     add (2|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r193.4<1>:ud  r202.0<1;1,0>:ud                      {A@1}
(W)     mov (8|M0)               r200.0<1>:ud  r142.0<8;4,1>:ud                      {A@1}
(W)     mov (8|M0)               r201.0<1>:ud  r142.4<8;4,1>:ud                      {A@1}
(W)     add (8|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (4|M0)               r200.0<1>:ud  r202.0<4;2,1>:ud                      {A@1}
(W)     mov (4|M0)               r201.0<1>:ud  r202.2<4;2,1>:ud                      {A@1}
(W)     add (4|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r200.0<1>:ud  r202.0<2;1,0>:ud                      {A@1}
(W)     mov (2|M0)               r201.0<1>:ud  r202.1<2;1,0>:ud                      {A@1}
(W)     add (2|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r193.6<1>:ud  r202.0<1;1,0>:ud                      {A@1}
(W)     mov (8|M0)               r200.0<1>:ud  r144.0<8;4,1>:ud                      {A@1}
(W)     mov (8|M0)               r201.0<1>:ud  r144.4<8;4,1>:ud                      {A@1}
(W)     add (8|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (4|M0)               r200.0<1>:ud  r202.0<4;2,1>:ud                      {A@1}
(W)     mov (4|M0)               r201.0<1>:ud  r202.2<4;2,1>:ud                      {A@1}
(W)     add (4|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r200.0<1>:ud  r202.0<2;1,0>:ud                      {A@1}
(W)     mov (2|M0)               r201.0<1>:ud  r202.1<2;1,0>:ud                      {A@1}
(W)     add (2|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r194.0<1>:ud  r202.0<1;1,0>:ud                      {A@1}
(W)     mov (8|M0)               r200.0<1>:ud  r146.0<8;4,1>:ud                      {A@1}
(W)     mov (8|M0)               r201.0<1>:ud  r146.4<8;4,1>:ud                      {A@1}
(W)     add (8|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (4|M0)               r200.0<1>:ud  r202.0<4;2,1>:ud                      {A@1}
(W)     mov (4|M0)               r201.0<1>:ud  r202.2<4;2,1>:ud                      {A@1}
(W)     add (4|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r200.0<1>:ud  r202.0<2;1,0>:ud                      {A@1}
(W)     mov (2|M0)               r201.0<1>:ud  r202.1<2;1,0>:ud                      {A@1}
(W)     add (2|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r194.2<1>:ud  r202.0<1;1,0>:ud                      {A@1}
(W)     mov (8|M0)               r200.0<1>:ud  r148.0<8;4,1>:ud                      {A@1}
(W)     mov (8|M0)               r201.0<1>:ud  r148.4<8;4,1>:ud                      {A@1}
(W)     add (8|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (4|M0)               r200.0<1>:ud  r202.0<4;2,1>:ud                      {A@1}
(W)     mov (4|M0)               r201.0<1>:ud  r202.2<4;2,1>:ud                      {A@1}
(W)     add (4|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r200.0<1>:ud  r202.0<2;1,0>:ud                      {A@1}
(W)     mov (2|M0)               r201.0<1>:ud  r202.1<2;1,0>:ud                      {A@1}
(W)     add (2|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r194.4<1>:ud  r202.0<1;1,0>:ud                      {A@1}
(W)     mov (8|M0)               r200.0<1>:ud  r150.0<8;4,1>:ud                      {A@1}
(W)     mov (8|M0)               r201.0<1>:ud  r150.4<8;4,1>:ud                      {A@1}
(W)     add (8|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (4|M0)               r200.0<1>:ud  r202.0<4;2,1>:ud                      {A@1}
(W)     mov (4|M0)               r201.0<1>:ud  r202.2<4;2,1>:ud                      {A@1}
(W)     add (4|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r200.0<1>:ud  r202.0<2;1,0>:ud                      {A@1}
(W)     mov (2|M0)               r201.0<1>:ud  r202.1<2;1,0>:ud                      {A@1}
(W)     add (2|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r194.6<1>:ud  r202.0<1;1,0>:ud                      {A@1}
(W)     mov (8|M0)               r200.0<1>:ud  r152.0<8;4,1>:ud                      {A@1}
(W)     mov (8|M0)               r201.0<1>:ud  r152.4<8;4,1>:ud                      {A@1}
(W)     add (8|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (4|M0)               r200.0<1>:ud  r202.0<4;2,1>:ud                      {A@1}
(W)     mov (4|M0)               r201.0<1>:ud  r202.2<4;2,1>:ud                      {A@1}
(W)     add (4|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r200.0<1>:ud  r202.0<2;1,0>:ud                      {A@1}
(W)     mov (2|M0)               r201.0<1>:ud  r202.1<2;1,0>:ud                      {A@1}
(W)     add (2|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r195.0<1>:ud  r202.0<1;1,0>:ud                      {A@1}
(W)     mov (8|M0)               r200.0<1>:ud  r154.0<8;4,1>:ud                      {A@1}
(W)     mov (8|M0)               r201.0<1>:ud  r154.4<8;4,1>:ud                      {A@1}
(W)     add (8|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (4|M0)               r200.0<1>:ud  r202.0<4;2,1>:ud                      {A@1}
(W)     mov (4|M0)               r201.0<1>:ud  r202.2<4;2,1>:ud                      {A@1}
(W)     add (4|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r200.0<1>:ud  r202.0<2;1,0>:ud                      {A@1}
(W)     mov (2|M0)               r201.0<1>:ud  r202.1<2;1,0>:ud                      {A@1}
(W)     add (2|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r195.2<1>:ud  r202.0<1;1,0>:ud                      {A@1}
(W)     mov (8|M0)               r200.0<1>:ud  r156.0<8;4,1>:ud                      {A@1}
(W)     mov (8|M0)               r201.0<1>:ud  r156.4<8;4,1>:ud                      {A@1}
(W)     add (8|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (4|M0)               r200.0<1>:ud  r202.0<4;2,1>:ud                      {A@1}
(W)     mov (4|M0)               r201.0<1>:ud  r202.2<4;2,1>:ud                      {A@1}
(W)     add (4|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r200.0<1>:ud  r202.0<2;1,0>:ud                      {A@1}
(W)     mov (2|M0)               r201.0<1>:ud  r202.1<2;1,0>:ud                      {A@1}
(W)     add (2|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r195.4<1>:ud  r202.0<1;1,0>:ud                      {A@1}
(W)     mov (8|M0)               r200.0<1>:ud  r158.0<8;4,1>:ud                      {A@1}
(W)     mov (8|M0)               r201.0<1>:ud  r158.4<8;4,1>:ud                      {A@1}
(W)     add (8|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (4|M0)               r200.0<1>:ud  r202.0<4;2,1>:ud                      {A@1}
(W)     mov (4|M0)               r201.0<1>:ud  r202.2<4;2,1>:ud                      {A@1}
(W)     add (4|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r200.0<1>:ud  r202.0<2;1,0>:ud                      {A@1}
(W)     mov (2|M0)               r201.0<1>:ud  r202.1<2;1,0>:ud                      {A@1}
(W)     add (2|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r195.6<1>:ud  r202.0<1;1,0>:ud                      {A@1}
(W)     mov (8|M0)               r200.0<1>:ud  r160.0<8;4,1>:ud                      {A@1}
(W)     mov (8|M0)               r201.0<1>:ud  r160.4<8;4,1>:ud                      {A@1}
(W)     add (8|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (4|M0)               r200.0<1>:ud  r202.0<4;2,1>:ud                      {A@1}
(W)     mov (4|M0)               r201.0<1>:ud  r202.2<4;2,1>:ud                      {A@1}
(W)     add (4|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r200.0<1>:ud  r202.0<2;1,0>:ud                      {A@1}
(W)     mov (2|M0)               r201.0<1>:ud  r202.1<2;1,0>:ud                      {A@1}
(W)     add (2|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r196.0<1>:ud  r202.0<1;1,0>:ud                      {A@1}
(W)     mov (8|M0)               r200.0<1>:ud  r162.0<8;4,1>:ud                      {A@1}
(W)     mov (8|M0)               r201.0<1>:ud  r162.4<8;4,1>:ud                      {A@1}
(W)     add (8|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (4|M0)               r200.0<1>:ud  r202.0<4;2,1>:ud                      {A@1}
(W)     mov (4|M0)               r201.0<1>:ud  r202.2<4;2,1>:ud                      {A@1}
(W)     add (4|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r200.0<1>:ud  r202.0<2;1,0>:ud                      {A@1}
(W)     mov (2|M0)               r201.0<1>:ud  r202.1<2;1,0>:ud                      {A@1}
(W)     add (2|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r196.2<1>:ud  r202.0<1;1,0>:ud                      {A@1}
(W)     mov (8|M0)               r200.0<1>:ud  r164.0<8;4,1>:ud                      {A@1}
(W)     mov (8|M0)               r201.0<1>:ud  r164.4<8;4,1>:ud                      {A@1}
(W)     add (8|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (4|M0)               r200.0<1>:ud  r202.0<4;2,1>:ud                      {A@1}
(W)     mov (4|M0)               r201.0<1>:ud  r202.2<4;2,1>:ud                      {A@1}
(W)     add (4|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r200.0<1>:ud  r202.0<2;1,0>:ud                      {A@1}
(W)     mov (2|M0)               r201.0<1>:ud  r202.1<2;1,0>:ud                      {A@1}
(W)     add (2|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r196.4<1>:ud  r202.0<1;1,0>:ud                      {A@1}
(W)     mov (8|M0)               r200.0<1>:ud  r166.0<8;4,1>:ud                      {A@1}
(W)     mov (8|M0)               r201.0<1>:ud  r166.4<8;4,1>:ud                      {A@1}
(W)     add (8|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (4|M0)               r200.0<1>:ud  r202.0<4;2,1>:ud                      {A@1}
(W)     mov (4|M0)               r201.0<1>:ud  r202.2<4;2,1>:ud                      {A@1}
(W)     add (4|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r200.0<1>:ud  r202.0<2;1,0>:ud                      {A@1}
(W)     mov (2|M0)               r201.0<1>:ud  r202.1<2;1,0>:ud                      {A@1}
(W)     add (2|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r196.6<1>:ud  r202.0<1;1,0>:ud                      {A@1}
(W)     mov (8|M0)               r200.0<1>:ud  r168.0<8;4,1>:ud                      {A@1}
(W)     mov (8|M0)               r201.0<1>:ud  r168.4<8;4,1>:ud                      {A@1}
(W)     add (8|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (4|M0)               r200.0<1>:ud  r202.0<4;2,1>:ud                      {A@1}
(W)     mov (4|M0)               r201.0<1>:ud  r202.2<4;2,1>:ud                      {A@1}
(W)     add (4|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r200.0<1>:ud  r202.0<2;1,0>:ud                      {A@1}
(W)     mov (2|M0)               r201.0<1>:ud  r202.1<2;1,0>:ud                      {A@1}
(W)     add (2|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r197.0<1>:ud  r202.0<1;1,0>:ud                      {A@1}
(W)     mov (8|M0)               r200.0<1>:ud  r170.0<8;4,1>:ud                      {A@1}
(W)     mov (8|M0)               r201.0<1>:ud  r170.4<8;4,1>:ud                      {A@1}
(W)     add (8|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (4|M0)               r200.0<1>:ud  r202.0<4;2,1>:ud                      {A@1}
(W)     mov (4|M0)               r201.0<1>:ud  r202.2<4;2,1>:ud                      {A@1}
(W)     add (4|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r200.0<1>:ud  r202.0<2;1,0>:ud                      {A@1}
(W)     mov (2|M0)               r201.0<1>:ud  r202.1<2;1,0>:ud                      {A@1}
(W)     add (2|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r197.2<1>:ud  r202.0<1;1,0>:ud                      {A@1}
(W)     mov (8|M0)               r200.0<1>:ud  r172.0<8;4,1>:ud                      {A@1}
(W)     mov (8|M0)               r201.0<1>:ud  r172.4<8;4,1>:ud                      {A@1}
(W)     add (8|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (4|M0)               r200.0<1>:ud  r202.0<4;2,1>:ud                      {A@1}
(W)     mov (4|M0)               r201.0<1>:ud  r202.2<4;2,1>:ud                      {A@1}
(W)     add (4|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r200.0<1>:ud  r202.0<2;1,0>:ud                      {A@1}
(W)     mov (2|M0)               r201.0<1>:ud  r202.1<2;1,0>:ud                      {A@1}
(W)     add (2|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r197.4<1>:ud  r202.0<1;1,0>:ud                      {A@1}
(W)     mov (8|M0)               r200.0<1>:ud  r174.0<8;4,1>:ud                      {A@1}
(W)     mov (8|M0)               r201.0<1>:ud  r174.4<8;4,1>:ud                      {A@1}
(W)     add (8|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (4|M0)               r200.0<1>:ud  r202.0<4;2,1>:ud                      {A@1}
(W)     mov (4|M0)               r201.0<1>:ud  r202.2<4;2,1>:ud                      {A@1}
(W)     add (4|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r200.0<1>:ud  r202.0<2;1,0>:ud                      {A@1}
(W)     mov (2|M0)               r201.0<1>:ud  r202.1<2;1,0>:ud                      {A@1}
(W)     add (2|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r197.6<1>:ud  r202.0<1;1,0>:ud                      {A@1}
(W)     mov (8|M0)               r200.0<1>:ud  r176.0<8;4,1>:ud                      {A@1}
(W)     mov (8|M0)               r201.0<1>:ud  r176.4<8;4,1>:ud                      {A@1}
(W)     add (8|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (4|M0)               r200.0<1>:ud  r202.0<4;2,1>:ud                      {A@1}
(W)     mov (4|M0)               r201.0<1>:ud  r202.2<4;2,1>:ud                      {A@1}
(W)     add (4|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r200.0<1>:ud  r202.0<2;1,0>:ud                      {A@1}
(W)     mov (2|M0)               r201.0<1>:ud  r202.1<2;1,0>:ud                      {A@1}
(W)     add (2|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r198.0<1>:ud  r202.0<1;1,0>:ud                      {A@1}
(W)     mov (8|M0)               r200.0<1>:ud  r178.0<8;4,1>:ud                      {A@1}
(W)     mov (8|M0)               r201.0<1>:ud  r178.4<8;4,1>:ud                      {A@1}
(W)     add (8|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (4|M0)               r200.0<1>:ud  r202.0<4;2,1>:ud                      {A@1}
(W)     mov (4|M0)               r201.0<1>:ud  r202.2<4;2,1>:ud                      {A@1}
(W)     add (4|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r200.0<1>:ud  r202.0<2;1,0>:ud                      {A@1}
(W)     mov (2|M0)               r201.0<1>:ud  r202.1<2;1,0>:ud                      {A@1}
(W)     add (2|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r198.2<1>:ud  r202.0<1;1,0>:ud                      {A@1}
(W)     mov (8|M0)               r200.0<1>:ud  r180.0<8;4,1>:ud                      {A@1}
(W)     mov (8|M0)               r201.0<1>:ud  r180.4<8;4,1>:ud                      {A@1}
(W)     add (8|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (4|M0)               r200.0<1>:ud  r202.0<4;2,1>:ud                      {A@1}
(W)     mov (4|M0)               r201.0<1>:ud  r202.2<4;2,1>:ud                      {A@1}
(W)     add (4|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r200.0<1>:ud  r202.0<2;1,0>:ud                      {A@1}
(W)     mov (2|M0)               r201.0<1>:ud  r202.1<2;1,0>:ud                      {A@1}
(W)     add (2|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r198.4<1>:ud  r202.0<1;1,0>:ud                      {A@1}
(W)     mov (8|M0)               r200.0<1>:ud  r182.0<8;4,1>:ud                      {A@1}
(W)     mov (8|M0)               r201.0<1>:ud  r182.4<8;4,1>:ud                      {A@1}
(W)     add (8|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (4|M0)               r200.0<1>:ud  r202.0<4;2,1>:ud                      {A@1}
(W)     mov (4|M0)               r201.0<1>:ud  r202.2<4;2,1>:ud                      {A@1}
(W)     add (4|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r200.0<1>:ud  r202.0<2;1,0>:ud                      {A@1}
(W)     mov (2|M0)               r201.0<1>:ud  r202.1<2;1,0>:ud                      {A@1}
(W)     add (2|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r198.6<1>:ud  r202.0<1;1,0>:ud                      {A@1}
(W)     mov (8|M0)               r200.0<1>:ud  r184.0<8;4,1>:ud                      {A@1}
(W)     mov (8|M0)               r201.0<1>:ud  r184.4<8;4,1>:ud                      {A@1}
(W)     add (8|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (4|M0)               r200.0<1>:ud  r202.0<4;2,1>:ud                      {A@1}
(W)     mov (4|M0)               r201.0<1>:ud  r202.2<4;2,1>:ud                      {A@1}
(W)     add (4|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r200.0<1>:ud  r202.0<2;1,0>:ud                      {A@1}
(W)     mov (2|M0)               r201.0<1>:ud  r202.1<2;1,0>:ud                      {A@1}
(W)     add (2|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r199.0<1>:ud  r202.0<1;1,0>:ud                      {A@1}
(W)     mov (8|M0)               r200.0<1>:ud  r186.0<8;4,1>:ud                      {A@1}
(W)     mov (8|M0)               r201.0<1>:ud  r186.4<8;4,1>:ud                      {A@1}
(W)     add (8|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (4|M0)               r200.0<1>:ud  r202.0<4;2,1>:ud                      {A@1}
(W)     mov (4|M0)               r201.0<1>:ud  r202.2<4;2,1>:ud                      {A@1}
(W)     add (4|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r200.0<1>:ud  r202.0<2;1,0>:ud                      {A@1}
(W)     mov (2|M0)               r201.0<1>:ud  r202.1<2;1,0>:ud                      {A@1}
(W)     add (2|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r199.2<1>:ud  r202.0<1;1,0>:ud                      {A@1}
(W)     mov (8|M0)               r200.0<1>:ud  r188.0<8;4,1>:ud                      {A@1}
(W)     mov (8|M0)               r201.0<1>:ud  r188.4<8;4,1>:ud                      {A@1}
(W)     add (8|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (4|M0)               r200.0<1>:ud  r202.0<4;2,1>:ud                      {A@1}
(W)     mov (4|M0)               r201.0<1>:ud  r202.2<4;2,1>:ud                      {A@1}
(W)     add (4|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r200.0<1>:ud  r202.0<2;1,0>:ud                      {A@1}
(W)     mov (2|M0)               r201.0<1>:ud  r202.1<2;1,0>:ud                      {A@1}
(W)     add (2|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r199.4<1>:ud  r202.0<1;1,0>:ud                      {A@1}
(W)     mov (8|M0)               r200.0<1>:ud  r190.0<8;4,1>:ud                      {A@1}
(W)     mov (8|M0)               r201.0<1>:ud  r190.4<8;4,1>:ud                      {A@1}
(W)     add (8|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (4|M0)               r200.0<1>:ud  r202.0<4;2,1>:ud                      {A@1}
(W)     mov (4|M0)               r201.0<1>:ud  r202.2<4;2,1>:ud                      {A@1}
(W)     add (4|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r200.0<1>:ud  r202.0<2;1,0>:ud                      {A@1}
(W)     mov (2|M0)               r201.0<1>:ud  r202.1<2;1,0>:ud                      {A@1}
(W)     add (2|M0)               r202.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
(W)     mov (2|M0)               r199.6<1>:ud  r202.0<1;1,0>:ud                      {A@1}
// Sum over the accumulators j of each channel, the same tree: ((0+4)+(2+6))+((1+5)+(3+7)).
(W)     add (8|M0)               r200.0<1>:f   r192.0<1;1,0>:f   r196.0<1;1,0>:f      {A@1}
(W)     add (8|M0)               r201.0<1>:f   r193.0<1;1,0>:f   r197.0<1;1,0>:f      {A@1}
(W)     add (8|M0)               r202.0<1>:f   r194.0<1;1,0>:f   r198.0<1;1,0>:f      {A@1}
(W)     add (8|M0)               r203.0<1>:f   r195.0<1;1,0>:f   r199.0<1;1,0>:f      {A@1}
(W)     add (8|M0)               r200.0<1>:f   r200.0<1;1,0>:f   r202.0<1;1,0>:f      {A@1}
(W)     add (8|M0)               r201.0<1>:f   r201.0<1;1,0>:f   r203.0<1;1,0>:f      {A@1}
(W)     add (8|M0)               r200.0<1>:f   r200.0<1;1,0>:f   r201.0<1;1,0>:f      {A@1}
// Store one row: lanes are the channels.
(W)     mov (1|M0)               a0.0<1>:ud    r19.6<0;1,0>:ud                      {A@1}
(W)     shl (8|M0)               r17.0<1>:d    r9.0<1;1,0>:d     1:w                  {A@1}
(W)     add (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    r19.7<0;1,0>:d       {A@1}
(W)     shr (8|M0)               r204.0<1>:ud  r200.0<1;1,0>:ud  16:w                 {A@1}
(W)     and (8|M0)               r204.0<1>:ud  r204.0<1;1,0>:ud  1:uw                 {A@1}
(W)     add3 (8|M0)              r204.0<1>:ud  r204.0<1;0>:ud    r200.0<1;0>:ud    32767:uw             {A@1}
(W)     and (1|M0)    (ne)f0.1   null<1>:ud    r6.0<0;1,0>:ud    1:uw
(W&~f0.1) jmpi                               Lsplain
(W)     send.ugm (8|M0)          r205     r17     null:0  a0.0        0x22100B00           {ExBSO,A@1,$5} // load.ugm.d16u32.a32
(W)     and (8|M0)               r206.0<1>:ud  r204.0<1;1,0>:ud  0xFFFF0000:ud
        sync.nop                             null                             {$5.dst}
(W)     shl (8|M0)               r207.0<1>:ud  r205.0<1;1,0>:ud  16:w                 {A@1}
(W)     add (8|M0)               r207.0<1>:f   r207.0<1;1,0>:f   r206.0<1;1,0>:f      {A@1}
(W)     shr (8|M0)               r204.0<1>:ud  r207.0<1;1,0>:ud  16:w                 {A@1}
(W)     and (8|M0)               r204.0<1>:ud  r204.0<1;1,0>:ud  1:uw                 {A@1}
(W)     add3 (8|M0)              r204.0<1>:ud  r204.0<1;0>:ud    r207.0<1;0>:ud    32767:uw             {A@1}
Lsplain:
(W)     shr (8|M0)               r208.0<1>:ud  r204.0<1;1,0>:ud  16:w                 {A@1}
(W)     send.ugm (8|M0)          null     r17     r208:1  a0.0        0x22000B04           {ExBSO,A@1,$6} // store.ugm.d16u32.a32
Lend:
        sync.allrd
// r117 is data by now: the end message takes r0.
(W)     mov (8|M0)               r255.0<1>:ud  r0.0<1;1,0>:ud                        {A@1}
(W)     send.gtwy (1|M0)         null     r255    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
