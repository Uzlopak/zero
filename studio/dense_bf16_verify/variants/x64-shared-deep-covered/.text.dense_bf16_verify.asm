L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
// r2.0 = m. r3.0 = first row of the thread, r3.5 and r3.6 = its two rows, clamped to n - 1.
(W)     shl (1|M0)               r3.0<1>:d     r0.1<0;1,0>:d     5:w                 {A@1}
(W)     shl (1|M0)               r3.1<1>:d     r0.8<0;1,0>:ub    1:w
(W)     add (1|M0)               r3.0<1>:d     r3.0<0;1,0>:d     r3.1<0;1,0>:d       {I@1}
(W)     add (1|M0)               r3.3<1>:d     r1.7<0;1,0>:d     -1:w
(W)     add (1|M0)               r3.4<1>:d     r3.0<0;1,0>:d     1:w                 {I@2}
(W)     sel (1|M0)    (lt)f0.0   r3.5<1>:ud    r3.0<0;1,0>:ud    r3.3<0;1,0>:ud      {I@2}
(W)     sel (1|M0)    (lt)f0.0   r3.6<1>:ud    r3.4<0;1,0>:ud    r3.3<0;1,0>:ud      {I@2}
// Row addresses r10 and r11: w + row * k * 2.
(W)     mul (1|M0)               acc0.0<1>:ud  r3.5<0;1,0>:ud    r1.12<0;1,0>:uw     {I@2}
(W)     mach (1|M0)              r5.0<1>:ud    r3.5<0;1,0>:ud    r1.6<0;1,0>:ud      {AccWrEn}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud
(W)     shl (1|M0)               r5.2<1>:d     r5.0<0;1,0>:d     1:w                 {I@2}
(W)     shl (1|M0)               r5.3<1>:d     r6.0<0;1,0>:d     1:w                 {I@2}
(W)     shr (1|M0)               r5.4<1>:ud    r6.0<0;1,0>:ud    31:w                {I@3}
(W)     or (1|M0)                r5.5<1>:d     r5.2<0;1,0>:d     r5.4<0;1,0>:d       {I@1}
(W)     addc (1|M0)              r7.0<1>:ud    r5.3<0;1,0>:ud    r1.2<0;1,0>:ud      {AccWrEn,I@3}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud
(W)     add3 (1|M0)              r10.1<1>:ud   r6.0<0;0>:ud      r5.5<0;0>:ud        r1.3<0>:ud          {I@1}
(W)     mov (1|M0)               r10.0<1>:ud   r7.0<0;1,0>:ud                        {I@3}
(W)     mul (1|M0)               acc0.0<1>:ud  r3.6<0;1,0>:ud    r1.12<0;1,0>:uw     {I@2}
(W)     mach (1|M0)              r5.0<1>:ud    r3.6<0;1,0>:ud    r1.6<0;1,0>:ud      {AccWrEn}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud
(W)     shl (1|M0)               r5.2<1>:d     r5.0<0;1,0>:d     1:w                 {I@2}
(W)     shl (1|M0)               r5.3<1>:d     r6.0<0;1,0>:d     1:w                 {I@2}
(W)     shr (1|M0)               r5.4<1>:ud    r6.0<0;1,0>:ud    31:w                {I@3}
(W)     or (1|M0)                r5.5<1>:d     r5.2<0;1,0>:d     r5.4<0;1,0>:d       {I@1}
(W)     addc (1|M0)              r7.0<1>:ud    r5.3<0;1,0>:ud    r1.2<0;1,0>:ud      {AccWrEn,I@3}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud
(W)     add3 (1|M0)              r11.1<1>:ud   r6.0<0;0>:ud      r5.5<0;0>:ud        r1.3<0>:ud          {I@1}
(W)     mov (1|M0)               r11.0<1>:ud   r7.0<0;1,0>:ud                        {I@3}
// r8, r9: x + t * k * 4 for t = 0..7 (low and high halves); each step of the loop moves them on by 64 values.
(W)     shl (1|M0)               r3.2<1>:d     r1.6<0;1,0>:d     2:w
(W)     mov (8|M0)               r124.0<1>:w   0x76543210:v
(W)     mul (8|M0)               r7.0<1>:ud    r3.2<0;1,0>:ud    r124.0<1;1,0>:uw    {I@1}
(W)     addc (8|M0)              r8.0<1>:ud    r7.0<1;1,0>:ud    r1.0<0;1,0>:ud      {AccWrEn,I@1}
(W)     add (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud  r1.1<0;1,0>:ud      {I@1}
// r4.0 = steps (k / 64), r4.1 = step.
(W)     shr (1|M0)               r4.0<1>:ud    r1.6<0;1,0>:ud    6:w
(W)     mov (1|M0)               r4.1<1>:ud    0x0:ud
// All 16 threads of a group ask for the same new lines of x at once, and each would miss them. So thread sg also loads,
// two steps ahead, 128 bytes of them: token sg / 2 (r4.4), half sg & 1. Together the group brings each step's x into
// L1 before anyone asks. r7: its address one step behind; r4.5: steps, or 0 past the last token.
// m <= 4 (r4.7 = 1): x itself goes two steps ahead (into r68-r99 for odd steps), so this lead is three steps, and its
// first step, which the loop does not reach, is asked for before step 0.
(W)     cmp (8|M0)    (le)f0.0   null<1>:d     r2.0<0;1,0>:d     4:w                 {A@1}
(W)     mov (1|M0)               r4.7<1>:ud    0x0:ud
(W&f0.0) mov (1|M0)              r4.7<1>:ud    0x1:ud
(W)     mov (1|M0)               r4.4<1>:ud    r0.8<0;1,0>:ub
(W)     and (1|M0)               r4.6<1>:ud    r4.4<0;1,0>:ud    0x1:ud              {I@1}
(W)     shr (1|M0)               r4.4<1>:ud    r4.4<0;1,0>:ud    1:w                 {I@2}
(W)     shl (1|M0)               r4.6<1>:ud    r4.6<0;1,0>:ud    7:w                 {I@2}
(W)     mul (1|M0)               r7.0<1>:ud    r3.2<0;1,0>:ud    r4.8<0;1,0>:uw      {I@2}
(W)     add (1|M0)               r4.6<1>:ud    r4.6<0;1,0>:ud    0x100:ud            {I@2}
(W&f0.0) add (1|M0)              r4.6<1>:ud    r4.6<0;1,0>:ud    0x100:ud            {I@1}
(W)     add (1|M0)               r7.0<1>:ud    r7.0<0;1,0>:ud    r4.6<0;1,0>:ud      {I@1}
(W)     addc (1|M0)              r5.0<1>:ud    r1.0<0;1,0>:ud    r7.0<0;1,0>:ud      {AccWrEn,I@1}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud
(W)     mov (1|M0)               r7.0<1>:ud    r5.0<0;1,0>:ud                        {I@2}
(W)     add (1|M0)               r7.1<1>:ud    r1.1<0;1,0>:ud    r6.0<0;1,0>:ud      {I@2}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r4.4<0;1,0>:ud    r2.0<0;1,0>:ud
(W)     mov (1|M0)               r4.5<1>:ud    0x0:ud
(W&f0.1) mov (1|M0)              r4.5<1>:ud    r4.0<0;1,0>:ud
(W&f0.0) add (1|M0)              r4.5<1>:d     r4.5<0;1,0>:d     -1:w                {I@1}
// r6.1: x of step s + 1 (m > 4) or s + 2 (m <= 4) is asked for while r4.1 + 1 < r6.1.
(W)     mov (1|M0)               r6.1<1>:d     r4.0<0;1,0>:d
(W&f0.0) add (1|M0)              r6.1<1>:d     r6.1<0;1,0>:d     -1:w                {I@1}
// r12..r27: the sums, r(12 + 2t + row).
(W)     mov (8|M0)               r12.0<1>:f    0.0:f
(W)     mov (8|M0)               r13.0<1>:f    0.0:f
(W)     mov (8|M0)               r14.0<1>:f    0.0:f
(W)     mov (8|M0)               r15.0<1>:f    0.0:f
(W)     mov (8|M0)               r16.0<1>:f    0.0:f
(W)     mov (8|M0)               r17.0<1>:f    0.0:f
(W)     mov (8|M0)               r18.0<1>:f    0.0:f
(W)     mov (8|M0)               r19.0<1>:f    0.0:f
(W)     mov (8|M0)               r20.0<1>:f    0.0:f
(W)     mov (8|M0)               r21.0<1>:f    0.0:f
(W)     mov (8|M0)               r22.0<1>:f    0.0:f
(W)     mov (8|M0)               r23.0<1>:f    0.0:f
(W)     mov (8|M0)               r24.0<1>:f    0.0:f
(W)     mov (8|M0)               r25.0<1>:f    0.0:f
(W)     mov (8|M0)               r26.0<1>:f    0.0:f
(W)     mov (8|M0)               r27.0<1>:f    0.0:f
(W)     cmp (8|M0)    (eq)f0.0   null<1>:ud    r4.0<0;1,0>:ud    0x0:ud              {A@1}
(W&f0.0) jmpi                                LEpilogue
// The prefetch's first step (r7): step 2 for m <= 4, step 1 otherwise.
(W)     cmp (8|M0)    (gt)f0.0   null<1>:d     r4.5<0;1,0>:d     1:w                 {A@1}
(W&f0.0) send.ugm (1|M0)         r124     r7      null:0  0x0            0x0240E580           {A@1,$12} // load.ugm.d32x32t.a64
// Step 0: the weights of both rows ($8, $9) and x of each token (r(36 + 8t), 256 bytes, $t).
(W)     send.ugm (1|M0)          r100     r10     null:0  0x0            0x0240E580           {A@1,$8} // load.ugm.d32x32t.a64
(W)     send.ugm (1|M0)          r104     r11     null:0  0x0            0x0240E580           {A@1,$9} // load.ugm.d32x32t.a64
(W)     cmp (8|M0)    (le)f0.0   null<1>:d     r2.0<0;1,0>:d     0:w
(W&f0.0) jmpi                                LFirst
(W)     mov (1|M0)               r116.0<1>:ud  r8.0<0;1,0>:ud                        {A@1}
(W)     mov (1|M0)               r116.1<1>:ud  r9.0<0;1,0>:ud
(W)     send.ugm (1|M0)          r36      r116    null:0  0x0            0x0280F580           {A@1,$0} // load.ugm.d32x64t.a64
(W)     cmp (8|M0)    (le)f0.0   null<1>:d     r2.0<0;1,0>:d     1:w
(W&f0.0) jmpi                                LFirst
(W)     mov (1|M0)               r117.0<1>:ud  r8.1<0;1,0>:ud                        {A@1}
(W)     mov (1|M0)               r117.1<1>:ud  r9.1<0;1,0>:ud
(W)     send.ugm (1|M0)          r44      r117    null:0  0x0            0x0280F580           {A@1,$1} // load.ugm.d32x64t.a64
(W)     cmp (8|M0)    (le)f0.0   null<1>:d     r2.0<0;1,0>:d     2:w
(W&f0.0) jmpi                                LFirst
(W)     mov (1|M0)               r118.0<1>:ud  r8.2<0;1,0>:ud                        {A@1}
(W)     mov (1|M0)               r118.1<1>:ud  r9.2<0;1,0>:ud
(W)     send.ugm (1|M0)          r52      r118    null:0  0x0            0x0280F580           {A@1,$2} // load.ugm.d32x64t.a64
(W)     cmp (8|M0)    (le)f0.0   null<1>:d     r2.0<0;1,0>:d     3:w
(W&f0.0) jmpi                                LFirst
(W)     mov (1|M0)               r119.0<1>:ud  r8.3<0;1,0>:ud                        {A@1}
(W)     mov (1|M0)               r119.1<1>:ud  r9.3<0;1,0>:ud
(W)     send.ugm (1|M0)          r60      r119    null:0  0x0            0x0280F580           {A@1,$3} // load.ugm.d32x64t.a64
(W)     cmp (8|M0)    (le)f0.0   null<1>:d     r2.0<0;1,0>:d     4:w
(W&f0.0) jmpi                                LFirst
(W)     mov (1|M0)               r120.0<1>:ud  r8.4<0;1,0>:ud                        {A@1}
(W)     mov (1|M0)               r120.1<1>:ud  r9.4<0;1,0>:ud
(W)     send.ugm (1|M0)          r68      r120    null:0  0x0            0x0280F580           {A@1,$4} // load.ugm.d32x64t.a64
(W)     cmp (8|M0)    (le)f0.0   null<1>:d     r2.0<0;1,0>:d     5:w
(W&f0.0) jmpi                                LFirst
(W)     mov (1|M0)               r121.0<1>:ud  r8.5<0;1,0>:ud                        {A@1}
(W)     mov (1|M0)               r121.1<1>:ud  r9.5<0;1,0>:ud
(W)     send.ugm (1|M0)          r76      r121    null:0  0x0            0x0280F580           {A@1,$5} // load.ugm.d32x64t.a64
(W)     cmp (8|M0)    (le)f0.0   null<1>:d     r2.0<0;1,0>:d     6:w
(W&f0.0) jmpi                                LFirst
(W)     mov (1|M0)               r122.0<1>:ud  r8.6<0;1,0>:ud                        {A@1}
(W)     mov (1|M0)               r122.1<1>:ud  r9.6<0;1,0>:ud
(W)     send.ugm (1|M0)          r84      r122    null:0  0x0            0x0280F580           {A@1,$6} // load.ugm.d32x64t.a64
(W)     cmp (8|M0)    (le)f0.0   null<1>:d     r2.0<0;1,0>:d     7:w
(W&f0.0) jmpi                                LFirst
(W)     mov (1|M0)               r123.0<1>:ud  r8.7<0;1,0>:ud                        {A@1}
(W)     mov (1|M0)               r123.1<1>:ud  r9.7<0;1,0>:ud
(W)     send.ugm (1|M0)          r92      r123    null:0  0x0            0x0280F580           {A@1,$7} // load.ugm.d32x64t.a64
LFirst:
        sync.nop                             null                             {A@1}
// m <= 4: step 1's x into r(68 + 8t) ($(4 + t), addresses r(120 + t)), and r8, r9 one step further: two ahead.
(W)     cmp (8|M0)    (gt)f0.0   null<1>:d     r2.0<0;1,0>:d     4:w
(W&f0.0) jmpi                                LTrip
(W)     addc (8|M0)              r8.0<1>:ud    r8.0<1;1,0>:ud    0x100:ud            {AccWrEn}
(W)     add (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud  r9.0<1;1,0>:ud      {I@1}
(W)     cmp (8|M0)    (le)f0.0   null<1>:d     r4.0<0;1,0>:d     1:w
(W&f0.0) jmpi                                LTrip
(W)     mov (1|M0)               r120.0<1>:ud  r8.0<0;1,0>:ud                        {A@1}
(W)     mov (1|M0)               r120.1<1>:ud  r9.0<0;1,0>:ud
(W)     send.ugm (1|M0)          r68      r120    null:0  0x0            0x0280F580           {A@1,$4} // load.ugm.d32x64t.a64
(W)     cmp (8|M0)    (le)f0.0   null<1>:d     r2.0<0;1,0>:d     1:w
(W&f0.0) jmpi                                LTrip
(W)     mov (1|M0)               r121.0<1>:ud  r8.1<0;1,0>:ud                        {A@1}
(W)     mov (1|M0)               r121.1<1>:ud  r9.1<0;1,0>:ud
(W)     send.ugm (1|M0)          r76      r121    null:0  0x0            0x0280F580           {A@1,$5} // load.ugm.d32x64t.a64
(W)     cmp (8|M0)    (le)f0.0   null<1>:d     r2.0<0;1,0>:d     2:w
(W&f0.0) jmpi                                LTrip
(W)     mov (1|M0)               r122.0<1>:ud  r8.2<0;1,0>:ud                        {A@1}
(W)     mov (1|M0)               r122.1<1>:ud  r9.2<0;1,0>:ud
(W)     send.ugm (1|M0)          r84      r122    null:0  0x0            0x0280F580           {A@1,$6} // load.ugm.d32x64t.a64
(W)     cmp (8|M0)    (le)f0.0   null<1>:d     r2.0<0;1,0>:d     3:w
(W&f0.0) jmpi                                LTrip
(W)     mov (1|M0)               r123.0<1>:ud  r8.3<0;1,0>:ud                        {A@1}
(W)     mov (1|M0)               r123.1<1>:ud  r9.3<0;1,0>:ud
(W)     send.ugm (1|M0)          r92      r123    null:0  0x0            0x0280F580           {A@1,$7} // load.ugm.d32x64t.a64
// One step: 64 values of both rows against every token. Weights and x of the next step load while this one is summed.
LTrip:
        sync.nop                             null                             {A@1}
(W)     add (1|M0)               r4.2<1>:d     r4.1<0;1,0>:d     1:w
(W)     cmp (8|M0)    (lt)f1.0   null<1>:d     r4.2<0;1,0>:d     r4.0<0;1,0>:d       {I@1}
// f0.1: m <= 4 and an odd step, so tokens 0-3 read r(68 + 8t) this step.
(W)     and (8|M0)    (ne)f0.1   null<1>:ud    r4.1<0;1,0>:ud    r4.7<0;1,0>:ud
(W)     add (1|M0)               r4.3<1>:d     r4.1<0;1,0>:d     2:w
(W)     cmp (8|M0)    (lt)f1.1   null<1>:d     r4.3<0;1,0>:d     r4.5<0;1,0>:d       {I@1}
        sync.nop                             null                             {$12.dst}
(W)     addc (1|M0)              r5.0<1>:ud    r7.0<0;1,0>:ud    0x100:ud            {AccWrEn}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud
(W)     mov (1|M0)               r7.0<1>:ud    r5.0<0;1,0>:ud                        {I@2}
(W)     add (1|M0)               r7.1<1>:ud    r7.1<0;1,0>:ud    r6.0<0;1,0>:ud      {I@2}
(W&f1.1) send.ugm (1|M0)         r124     r7      null:0  0x0            0x0240E580           {A@1,$12} // load.ugm.d32x32t.a64
        sync.nop                             null                             {$8.dst}
        sync.nop                             null                             {$9.dst}
// BF16 words to lo halves in .0 and hi halves in .8, block i of 16 values in r(108 + 4 * row + i).
(W)     mov (16|M0)              r108.0<1>:uw  r100.0<1;8,2>:uw                      {A@1}
(W)     mov (16|M0)              r109.0<1>:uw  r101.0<1;8,2>:uw
(W)     mov (16|M0)              r110.0<1>:uw  r102.0<1;8,2>:uw
(W)     mov (16|M0)              r111.0<1>:uw  r103.0<1;8,2>:uw
(W)     mov (16|M0)              r112.0<1>:uw  r104.0<1;8,2>:uw
(W)     mov (16|M0)              r113.0<1>:uw  r105.0<1;8,2>:uw
(W)     mov (16|M0)              r114.0<1>:uw  r106.0<1;8,2>:uw
(W)     mov (16|M0)              r115.0<1>:uw  r107.0<1;8,2>:uw
(W)     addc (1|M0)              r5.0<1>:ud    r10.0<0;1,0>:ud   0x80:ud             {AccWrEn}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud
(W)     mov (1|M0)               r10.0<1>:ud   r5.0<0;1,0>:ud                        {I@2}
(W)     add (1|M0)               r10.1<1>:ud   r10.1<0;1,0>:ud   r6.0<0;1,0>:ud      {I@2}
(W)     addc (1|M0)              r5.0<1>:ud    r11.0<0;1,0>:ud   0x80:ud             {AccWrEn}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud
(W)     mov (1|M0)               r11.0<1>:ud   r5.0<0;1,0>:ud                        {I@2}
(W)     add (1|M0)               r11.1<1>:ud   r11.1<0;1,0>:ud   r6.0<0;1,0>:ud      {I@2}
(W&f1.0) send.ugm (1|M0)         r100     r10     null:0  0x0            0x0240E580           {A@1,$8} // load.ugm.d32x32t.a64
(W&f1.0) send.ugm (1|M0)         r104     r11     null:0  0x0            0x0240E580           {A@1,$9} // load.ugm.d32x32t.a64
(W)     addc (8|M0)              r8.0<1>:ud    r8.0<1;1,0>:ud    0x100:ud            {AccWrEn,I@1}
(W)     add (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud  r9.0<1;1,0>:ud      {I@1}
// token 0
(W)     cmp (8|M0)    (le)f0.0   null<1>:d     r2.0<0;1,0>:d     0:w
(W&f0.0) jmpi                                LTripEnd
(W&f0.1) jmpi                                LOdd0
        sync.nop                             null                             {$0.dst}
(W)     mov (8|M0)               r28.0<1>:ud   r36.0<2;1,0>:ud                       {A@1}
(W)     mov (8|M0)               r32.0<1>:ud   r36.1<2;1,0>:ud
(W)     mov (8|M0)               r29.0<1>:ud   r38.0<2;1,0>:ud
(W)     mov (8|M0)               r33.0<1>:ud   r38.1<2;1,0>:ud
(W)     mov (8|M0)               r30.0<1>:ud   r40.0<2;1,0>:ud
(W)     mov (8|M0)               r34.0<1>:ud   r40.1<2;1,0>:ud
(W)     mov (8|M0)               r31.0<1>:ud   r42.0<2;1,0>:ud
(W)     mov (8|M0)               r35.0<1>:ud   r42.1<2;1,0>:ud
(W)     mov (1|M0)               r116.0<1>:ud  r8.0<0;1,0>:ud
(W)     mov (1|M0)               r116.1<1>:ud  r9.0<0;1,0>:ud
(W)     cmp (8|M0)    (lt)f0.0   null<1>:d     r4.2<0;1,0>:d     r6.1<0;1,0>:d
(W&f0.0) send.ugm (1|M0)         r36      r116    null:0  0x0            0x0280F580           {A@1,$0} // load.ugm.d32x64t.a64
(W)     jmpi                                 LSum0
LOdd0:
        sync.nop                             null                             {$4.dst}
(W)     mov (8|M0)               r28.0<1>:ud   r68.0<2;1,0>:ud                       {A@1}
(W)     mov (8|M0)               r32.0<1>:ud   r68.1<2;1,0>:ud
(W)     mov (8|M0)               r29.0<1>:ud   r70.0<2;1,0>:ud
(W)     mov (8|M0)               r33.0<1>:ud   r70.1<2;1,0>:ud
(W)     mov (8|M0)               r30.0<1>:ud   r72.0<2;1,0>:ud
(W)     mov (8|M0)               r34.0<1>:ud   r72.1<2;1,0>:ud
(W)     mov (8|M0)               r31.0<1>:ud   r74.0<2;1,0>:ud
(W)     mov (8|M0)               r35.0<1>:ud   r74.1<2;1,0>:ud
(W)     mov (1|M0)               r120.0<1>:ud  r8.0<0;1,0>:ud
(W)     mov (1|M0)               r120.1<1>:ud  r9.0<0;1,0>:ud
(W)     cmp (8|M0)    (lt)f0.0   null<1>:d     r4.2<0;1,0>:d     r6.1<0;1,0>:d
(W&f0.0) send.ugm (1|M0)         r68      r120    null:0  0x0            0x0280F580           {A@1,$4} // load.ugm.d32x64t.a64
LSum0:
(W)     mad (8|M0)               acc0.0<1>:f   r12.0<1;0>:f     r108.0<1;0>:bf    r28.0<1>:f          {I@1}
(W)     mad (8|M0)               acc1.0<1>:f   r13.0<1;0>:f      r112.0<1;0>:bf    r28.0<1>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r108.8<1;0>:bf    r32.0<1>:f
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r112.8<1;0>:bf    r32.0<1>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r109.0<1;0>:bf    r29.0<1>:f
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r113.0<1;0>:bf    r29.0<1>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r109.8<1;0>:bf    r33.0<1>:f
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r113.8<1;0>:bf    r33.0<1>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r110.0<1;0>:bf    r30.0<1>:f
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r114.0<1;0>:bf    r30.0<1>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r110.8<1;0>:bf    r34.0<1>:f
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r114.8<1;0>:bf    r34.0<1>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r111.0<1;0>:bf    r31.0<1>:f
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r115.0<1;0>:bf    r31.0<1>:f
(W)     mad (8|M0)               r12.0<1>:f    acc0.0<1;0>:f     r111.8<1;0>:bf    r35.0<1>:f
(W)     mad (8|M0)               r13.0<1>:f    acc1.0<1;0>:f     r115.8<1;0>:bf    r35.0<1>:f
// token 1
(W)     cmp (8|M0)    (le)f0.0   null<1>:d     r2.0<0;1,0>:d     1:w
(W&f0.0) jmpi                                LTripEnd
(W&f0.1) jmpi                                LOdd1
        sync.nop                             null                             {$1.dst}
(W)     mov (8|M0)               r28.0<1>:ud   r44.0<2;1,0>:ud                       {A@1}
(W)     mov (8|M0)               r32.0<1>:ud   r44.1<2;1,0>:ud
(W)     mov (8|M0)               r29.0<1>:ud   r46.0<2;1,0>:ud
(W)     mov (8|M0)               r33.0<1>:ud   r46.1<2;1,0>:ud
(W)     mov (8|M0)               r30.0<1>:ud   r48.0<2;1,0>:ud
(W)     mov (8|M0)               r34.0<1>:ud   r48.1<2;1,0>:ud
(W)     mov (8|M0)               r31.0<1>:ud   r50.0<2;1,0>:ud
(W)     mov (8|M0)               r35.0<1>:ud   r50.1<2;1,0>:ud
(W)     mov (1|M0)               r117.0<1>:ud  r8.1<0;1,0>:ud
(W)     mov (1|M0)               r117.1<1>:ud  r9.1<0;1,0>:ud
(W)     cmp (8|M0)    (lt)f0.0   null<1>:d     r4.2<0;1,0>:d     r6.1<0;1,0>:d
(W&f0.0) send.ugm (1|M0)         r44      r117    null:0  0x0            0x0280F580           {A@1,$1} // load.ugm.d32x64t.a64
(W)     jmpi                                 LSum1
LOdd1:
        sync.nop                             null                             {$5.dst}
(W)     mov (8|M0)               r28.0<1>:ud   r76.0<2;1,0>:ud                       {A@1}
(W)     mov (8|M0)               r32.0<1>:ud   r76.1<2;1,0>:ud
(W)     mov (8|M0)               r29.0<1>:ud   r78.0<2;1,0>:ud
(W)     mov (8|M0)               r33.0<1>:ud   r78.1<2;1,0>:ud
(W)     mov (8|M0)               r30.0<1>:ud   r80.0<2;1,0>:ud
(W)     mov (8|M0)               r34.0<1>:ud   r80.1<2;1,0>:ud
(W)     mov (8|M0)               r31.0<1>:ud   r82.0<2;1,0>:ud
(W)     mov (8|M0)               r35.0<1>:ud   r82.1<2;1,0>:ud
(W)     mov (1|M0)               r121.0<1>:ud  r8.1<0;1,0>:ud
(W)     mov (1|M0)               r121.1<1>:ud  r9.1<0;1,0>:ud
(W)     cmp (8|M0)    (lt)f0.0   null<1>:d     r4.2<0;1,0>:d     r6.1<0;1,0>:d
(W&f0.0) send.ugm (1|M0)         r76      r121    null:0  0x0            0x0280F580           {A@1,$5} // load.ugm.d32x64t.a64
LSum1:
(W)     mad (8|M0)               acc0.0<1>:f   r14.0<1;0>:f     r108.0<1;0>:bf    r28.0<1>:f          {I@1}
(W)     mad (8|M0)               acc1.0<1>:f   r15.0<1;0>:f      r112.0<1;0>:bf    r28.0<1>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r108.8<1;0>:bf    r32.0<1>:f
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r112.8<1;0>:bf    r32.0<1>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r109.0<1;0>:bf    r29.0<1>:f
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r113.0<1;0>:bf    r29.0<1>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r109.8<1;0>:bf    r33.0<1>:f
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r113.8<1;0>:bf    r33.0<1>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r110.0<1;0>:bf    r30.0<1>:f
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r114.0<1;0>:bf    r30.0<1>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r110.8<1;0>:bf    r34.0<1>:f
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r114.8<1;0>:bf    r34.0<1>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r111.0<1;0>:bf    r31.0<1>:f
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r115.0<1;0>:bf    r31.0<1>:f
(W)     mad (8|M0)               r14.0<1>:f    acc0.0<1;0>:f     r111.8<1;0>:bf    r35.0<1>:f
(W)     mad (8|M0)               r15.0<1>:f    acc1.0<1;0>:f     r115.8<1;0>:bf    r35.0<1>:f
// token 2
(W)     cmp (8|M0)    (le)f0.0   null<1>:d     r2.0<0;1,0>:d     2:w
(W&f0.0) jmpi                                LTripEnd
(W&f0.1) jmpi                                LOdd2
        sync.nop                             null                             {$2.dst}
(W)     mov (8|M0)               r28.0<1>:ud   r52.0<2;1,0>:ud                       {A@1}
(W)     mov (8|M0)               r32.0<1>:ud   r52.1<2;1,0>:ud
(W)     mov (8|M0)               r29.0<1>:ud   r54.0<2;1,0>:ud
(W)     mov (8|M0)               r33.0<1>:ud   r54.1<2;1,0>:ud
(W)     mov (8|M0)               r30.0<1>:ud   r56.0<2;1,0>:ud
(W)     mov (8|M0)               r34.0<1>:ud   r56.1<2;1,0>:ud
(W)     mov (8|M0)               r31.0<1>:ud   r58.0<2;1,0>:ud
(W)     mov (8|M0)               r35.0<1>:ud   r58.1<2;1,0>:ud
(W)     mov (1|M0)               r118.0<1>:ud  r8.2<0;1,0>:ud
(W)     mov (1|M0)               r118.1<1>:ud  r9.2<0;1,0>:ud
(W)     cmp (8|M0)    (lt)f0.0   null<1>:d     r4.2<0;1,0>:d     r6.1<0;1,0>:d
(W&f0.0) send.ugm (1|M0)         r52      r118    null:0  0x0            0x0280F580           {A@1,$2} // load.ugm.d32x64t.a64
(W)     jmpi                                 LSum2
LOdd2:
        sync.nop                             null                             {$6.dst}
(W)     mov (8|M0)               r28.0<1>:ud   r84.0<2;1,0>:ud                       {A@1}
(W)     mov (8|M0)               r32.0<1>:ud   r84.1<2;1,0>:ud
(W)     mov (8|M0)               r29.0<1>:ud   r86.0<2;1,0>:ud
(W)     mov (8|M0)               r33.0<1>:ud   r86.1<2;1,0>:ud
(W)     mov (8|M0)               r30.0<1>:ud   r88.0<2;1,0>:ud
(W)     mov (8|M0)               r34.0<1>:ud   r88.1<2;1,0>:ud
(W)     mov (8|M0)               r31.0<1>:ud   r90.0<2;1,0>:ud
(W)     mov (8|M0)               r35.0<1>:ud   r90.1<2;1,0>:ud
(W)     mov (1|M0)               r122.0<1>:ud  r8.2<0;1,0>:ud
(W)     mov (1|M0)               r122.1<1>:ud  r9.2<0;1,0>:ud
(W)     cmp (8|M0)    (lt)f0.0   null<1>:d     r4.2<0;1,0>:d     r6.1<0;1,0>:d
(W&f0.0) send.ugm (1|M0)         r84      r122    null:0  0x0            0x0280F580           {A@1,$6} // load.ugm.d32x64t.a64
LSum2:
(W)     mad (8|M0)               acc0.0<1>:f   r16.0<1;0>:f     r108.0<1;0>:bf    r28.0<1>:f          {I@1}
(W)     mad (8|M0)               acc1.0<1>:f   r17.0<1;0>:f      r112.0<1;0>:bf    r28.0<1>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r108.8<1;0>:bf    r32.0<1>:f
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r112.8<1;0>:bf    r32.0<1>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r109.0<1;0>:bf    r29.0<1>:f
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r113.0<1;0>:bf    r29.0<1>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r109.8<1;0>:bf    r33.0<1>:f
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r113.8<1;0>:bf    r33.0<1>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r110.0<1;0>:bf    r30.0<1>:f
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r114.0<1;0>:bf    r30.0<1>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r110.8<1;0>:bf    r34.0<1>:f
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r114.8<1;0>:bf    r34.0<1>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r111.0<1;0>:bf    r31.0<1>:f
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r115.0<1;0>:bf    r31.0<1>:f
(W)     mad (8|M0)               r16.0<1>:f    acc0.0<1;0>:f     r111.8<1;0>:bf    r35.0<1>:f
(W)     mad (8|M0)               r17.0<1>:f    acc1.0<1;0>:f     r115.8<1;0>:bf    r35.0<1>:f
// token 3
(W)     cmp (8|M0)    (le)f0.0   null<1>:d     r2.0<0;1,0>:d     3:w
(W&f0.0) jmpi                                LTripEnd
(W&f0.1) jmpi                                LOdd3
        sync.nop                             null                             {$3.dst}
(W)     mov (8|M0)               r28.0<1>:ud   r60.0<2;1,0>:ud                       {A@1}
(W)     mov (8|M0)               r32.0<1>:ud   r60.1<2;1,0>:ud
(W)     mov (8|M0)               r29.0<1>:ud   r62.0<2;1,0>:ud
(W)     mov (8|M0)               r33.0<1>:ud   r62.1<2;1,0>:ud
(W)     mov (8|M0)               r30.0<1>:ud   r64.0<2;1,0>:ud
(W)     mov (8|M0)               r34.0<1>:ud   r64.1<2;1,0>:ud
(W)     mov (8|M0)               r31.0<1>:ud   r66.0<2;1,0>:ud
(W)     mov (8|M0)               r35.0<1>:ud   r66.1<2;1,0>:ud
(W)     mov (1|M0)               r119.0<1>:ud  r8.3<0;1,0>:ud
(W)     mov (1|M0)               r119.1<1>:ud  r9.3<0;1,0>:ud
(W)     cmp (8|M0)    (lt)f0.0   null<1>:d     r4.2<0;1,0>:d     r6.1<0;1,0>:d
(W&f0.0) send.ugm (1|M0)         r60      r119    null:0  0x0            0x0280F580           {A@1,$3} // load.ugm.d32x64t.a64
(W)     jmpi                                 LSum3
LOdd3:
        sync.nop                             null                             {$7.dst}
(W)     mov (8|M0)               r28.0<1>:ud   r92.0<2;1,0>:ud                       {A@1}
(W)     mov (8|M0)               r32.0<1>:ud   r92.1<2;1,0>:ud
(W)     mov (8|M0)               r29.0<1>:ud   r94.0<2;1,0>:ud
(W)     mov (8|M0)               r33.0<1>:ud   r94.1<2;1,0>:ud
(W)     mov (8|M0)               r30.0<1>:ud   r96.0<2;1,0>:ud
(W)     mov (8|M0)               r34.0<1>:ud   r96.1<2;1,0>:ud
(W)     mov (8|M0)               r31.0<1>:ud   r98.0<2;1,0>:ud
(W)     mov (8|M0)               r35.0<1>:ud   r98.1<2;1,0>:ud
(W)     mov (1|M0)               r123.0<1>:ud  r8.3<0;1,0>:ud
(W)     mov (1|M0)               r123.1<1>:ud  r9.3<0;1,0>:ud
(W)     cmp (8|M0)    (lt)f0.0   null<1>:d     r4.2<0;1,0>:d     r6.1<0;1,0>:d
(W&f0.0) send.ugm (1|M0)         r92      r123    null:0  0x0            0x0280F580           {A@1,$7} // load.ugm.d32x64t.a64
LSum3:
(W)     mad (8|M0)               acc0.0<1>:f   r18.0<1;0>:f     r108.0<1;0>:bf    r28.0<1>:f          {I@1}
(W)     mad (8|M0)               acc1.0<1>:f   r19.0<1;0>:f      r112.0<1;0>:bf    r28.0<1>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r108.8<1;0>:bf    r32.0<1>:f
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r112.8<1;0>:bf    r32.0<1>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r109.0<1;0>:bf    r29.0<1>:f
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r113.0<1;0>:bf    r29.0<1>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r109.8<1;0>:bf    r33.0<1>:f
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r113.8<1;0>:bf    r33.0<1>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r110.0<1;0>:bf    r30.0<1>:f
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r114.0<1;0>:bf    r30.0<1>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r110.8<1;0>:bf    r34.0<1>:f
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r114.8<1;0>:bf    r34.0<1>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r111.0<1;0>:bf    r31.0<1>:f
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r115.0<1;0>:bf    r31.0<1>:f
(W)     mad (8|M0)               r18.0<1>:f    acc0.0<1;0>:f     r111.8<1;0>:bf    r35.0<1>:f
(W)     mad (8|M0)               r19.0<1>:f    acc1.0<1;0>:f     r115.8<1;0>:bf    r35.0<1>:f
// token 4
(W)     cmp (8|M0)    (le)f0.0   null<1>:d     r2.0<0;1,0>:d     4:w
(W&f0.0) jmpi                                LTripEnd
        sync.nop                             null                             {$4.dst}
(W)     mov (8|M0)               r28.0<1>:ud   r68.0<2;1,0>:ud                       {A@1}
(W)     mov (8|M0)               r32.0<1>:ud   r68.1<2;1,0>:ud
(W)     mov (8|M0)               r29.0<1>:ud   r70.0<2;1,0>:ud
(W)     mov (8|M0)               r33.0<1>:ud   r70.1<2;1,0>:ud
(W)     mov (8|M0)               r30.0<1>:ud   r72.0<2;1,0>:ud
(W)     mov (8|M0)               r34.0<1>:ud   r72.1<2;1,0>:ud
(W)     mov (8|M0)               r31.0<1>:ud   r74.0<2;1,0>:ud
(W)     mov (8|M0)               r35.0<1>:ud   r74.1<2;1,0>:ud
(W)     mov (1|M0)               r120.0<1>:ud  r8.4<0;1,0>:ud
(W)     mov (1|M0)               r120.1<1>:ud  r9.4<0;1,0>:ud
(W&f1.0) send.ugm (1|M0)         r68      r120    null:0  0x0            0x0280F580           {A@1,$4} // load.ugm.d32x64t.a64
(W)     mad (8|M0)               acc0.0<1>:f   r20.0<1;0>:f      r108.0<1;0>:bf    r28.0<1>:f          {I@1}
(W)     mad (8|M0)               acc1.0<1>:f   r21.0<1;0>:f      r112.0<1;0>:bf    r28.0<1>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r108.8<1;0>:bf    r32.0<1>:f
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r112.8<1;0>:bf    r32.0<1>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r109.0<1;0>:bf    r29.0<1>:f
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r113.0<1;0>:bf    r29.0<1>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r109.8<1;0>:bf    r33.0<1>:f
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r113.8<1;0>:bf    r33.0<1>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r110.0<1;0>:bf    r30.0<1>:f
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r114.0<1;0>:bf    r30.0<1>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r110.8<1;0>:bf    r34.0<1>:f
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r114.8<1;0>:bf    r34.0<1>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r111.0<1;0>:bf    r31.0<1>:f
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r115.0<1;0>:bf    r31.0<1>:f
(W)     mad (8|M0)               r20.0<1>:f    acc0.0<1;0>:f     r111.8<1;0>:bf    r35.0<1>:f
(W)     mad (8|M0)               r21.0<1>:f    acc1.0<1;0>:f     r115.8<1;0>:bf    r35.0<1>:f
// token 5
(W)     cmp (8|M0)    (le)f0.0   null<1>:d     r2.0<0;1,0>:d     5:w
(W&f0.0) jmpi                                LTripEnd
        sync.nop                             null                             {$5.dst}
(W)     mov (8|M0)               r28.0<1>:ud   r76.0<2;1,0>:ud                       {A@1}
(W)     mov (8|M0)               r32.0<1>:ud   r76.1<2;1,0>:ud
(W)     mov (8|M0)               r29.0<1>:ud   r78.0<2;1,0>:ud
(W)     mov (8|M0)               r33.0<1>:ud   r78.1<2;1,0>:ud
(W)     mov (8|M0)               r30.0<1>:ud   r80.0<2;1,0>:ud
(W)     mov (8|M0)               r34.0<1>:ud   r80.1<2;1,0>:ud
(W)     mov (8|M0)               r31.0<1>:ud   r82.0<2;1,0>:ud
(W)     mov (8|M0)               r35.0<1>:ud   r82.1<2;1,0>:ud
(W)     mov (1|M0)               r121.0<1>:ud  r8.5<0;1,0>:ud
(W)     mov (1|M0)               r121.1<1>:ud  r9.5<0;1,0>:ud
(W&f1.0) send.ugm (1|M0)         r76      r121    null:0  0x0            0x0280F580           {A@1,$5} // load.ugm.d32x64t.a64
(W)     mad (8|M0)               acc0.0<1>:f   r22.0<1;0>:f      r108.0<1;0>:bf    r28.0<1>:f          {I@1}
(W)     mad (8|M0)               acc1.0<1>:f   r23.0<1;0>:f      r112.0<1;0>:bf    r28.0<1>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r108.8<1;0>:bf    r32.0<1>:f
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r112.8<1;0>:bf    r32.0<1>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r109.0<1;0>:bf    r29.0<1>:f
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r113.0<1;0>:bf    r29.0<1>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r109.8<1;0>:bf    r33.0<1>:f
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r113.8<1;0>:bf    r33.0<1>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r110.0<1;0>:bf    r30.0<1>:f
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r114.0<1;0>:bf    r30.0<1>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r110.8<1;0>:bf    r34.0<1>:f
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r114.8<1;0>:bf    r34.0<1>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r111.0<1;0>:bf    r31.0<1>:f
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r115.0<1;0>:bf    r31.0<1>:f
(W)     mad (8|M0)               r22.0<1>:f    acc0.0<1;0>:f     r111.8<1;0>:bf    r35.0<1>:f
(W)     mad (8|M0)               r23.0<1>:f    acc1.0<1;0>:f     r115.8<1;0>:bf    r35.0<1>:f
// token 6
(W)     cmp (8|M0)    (le)f0.0   null<1>:d     r2.0<0;1,0>:d     6:w
(W&f0.0) jmpi                                LTripEnd
        sync.nop                             null                             {$6.dst}
(W)     mov (8|M0)               r28.0<1>:ud   r84.0<2;1,0>:ud                       {A@1}
(W)     mov (8|M0)               r32.0<1>:ud   r84.1<2;1,0>:ud
(W)     mov (8|M0)               r29.0<1>:ud   r86.0<2;1,0>:ud
(W)     mov (8|M0)               r33.0<1>:ud   r86.1<2;1,0>:ud
(W)     mov (8|M0)               r30.0<1>:ud   r88.0<2;1,0>:ud
(W)     mov (8|M0)               r34.0<1>:ud   r88.1<2;1,0>:ud
(W)     mov (8|M0)               r31.0<1>:ud   r90.0<2;1,0>:ud
(W)     mov (8|M0)               r35.0<1>:ud   r90.1<2;1,0>:ud
(W)     mov (1|M0)               r122.0<1>:ud  r8.6<0;1,0>:ud
(W)     mov (1|M0)               r122.1<1>:ud  r9.6<0;1,0>:ud
(W&f1.0) send.ugm (1|M0)         r84      r122    null:0  0x0            0x0280F580           {A@1,$6} // load.ugm.d32x64t.a64
(W)     mad (8|M0)               acc0.0<1>:f   r24.0<1;0>:f      r108.0<1;0>:bf    r28.0<1>:f          {I@1}
(W)     mad (8|M0)               acc1.0<1>:f   r25.0<1;0>:f      r112.0<1;0>:bf    r28.0<1>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r108.8<1;0>:bf    r32.0<1>:f
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r112.8<1;0>:bf    r32.0<1>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r109.0<1;0>:bf    r29.0<1>:f
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r113.0<1;0>:bf    r29.0<1>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r109.8<1;0>:bf    r33.0<1>:f
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r113.8<1;0>:bf    r33.0<1>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r110.0<1;0>:bf    r30.0<1>:f
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r114.0<1;0>:bf    r30.0<1>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r110.8<1;0>:bf    r34.0<1>:f
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r114.8<1;0>:bf    r34.0<1>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r111.0<1;0>:bf    r31.0<1>:f
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r115.0<1;0>:bf    r31.0<1>:f
(W)     mad (8|M0)               r24.0<1>:f    acc0.0<1;0>:f     r111.8<1;0>:bf    r35.0<1>:f
(W)     mad (8|M0)               r25.0<1>:f    acc1.0<1;0>:f     r115.8<1;0>:bf    r35.0<1>:f
// token 7
(W)     cmp (8|M0)    (le)f0.0   null<1>:d     r2.0<0;1,0>:d     7:w
(W&f0.0) jmpi                                LTripEnd
        sync.nop                             null                             {$7.dst}
(W)     mov (8|M0)               r28.0<1>:ud   r92.0<2;1,0>:ud                       {A@1}
(W)     mov (8|M0)               r32.0<1>:ud   r92.1<2;1,0>:ud
(W)     mov (8|M0)               r29.0<1>:ud   r94.0<2;1,0>:ud
(W)     mov (8|M0)               r33.0<1>:ud   r94.1<2;1,0>:ud
(W)     mov (8|M0)               r30.0<1>:ud   r96.0<2;1,0>:ud
(W)     mov (8|M0)               r34.0<1>:ud   r96.1<2;1,0>:ud
(W)     mov (8|M0)               r31.0<1>:ud   r98.0<2;1,0>:ud
(W)     mov (8|M0)               r35.0<1>:ud   r98.1<2;1,0>:ud
(W)     mov (1|M0)               r123.0<1>:ud  r8.7<0;1,0>:ud
(W)     mov (1|M0)               r123.1<1>:ud  r9.7<0;1,0>:ud
(W&f1.0) send.ugm (1|M0)         r92      r123    null:0  0x0            0x0280F580           {A@1,$7} // load.ugm.d32x64t.a64
(W)     mad (8|M0)               acc0.0<1>:f   r26.0<1;0>:f      r108.0<1;0>:bf    r28.0<1>:f          {I@1}
(W)     mad (8|M0)               acc1.0<1>:f   r27.0<1;0>:f      r112.0<1;0>:bf    r28.0<1>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r108.8<1;0>:bf    r32.0<1>:f
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r112.8<1;0>:bf    r32.0<1>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r109.0<1;0>:bf    r29.0<1>:f
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r113.0<1;0>:bf    r29.0<1>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r109.8<1;0>:bf    r33.0<1>:f
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r113.8<1;0>:bf    r33.0<1>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r110.0<1;0>:bf    r30.0<1>:f
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r114.0<1;0>:bf    r30.0<1>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r110.8<1;0>:bf    r34.0<1>:f
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r114.8<1;0>:bf    r34.0<1>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r111.0<1;0>:bf    r31.0<1>:f
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r115.0<1;0>:bf    r31.0<1>:f
(W)     mad (8|M0)               r26.0<1>:f    acc0.0<1;0>:f     r111.8<1;0>:bf    r35.0<1>:f
(W)     mad (8|M0)               r27.0<1>:f    acc1.0<1;0>:f     r115.8<1;0>:bf    r35.0<1>:f
LTripEnd:
(W)     add (1|M0)               r4.1<1>:d     r4.1<0;1,0>:d     1:w                 {A@1}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:d     r4.1<0;1,0>:d     r4.0<0;1,0>:d       {I@1}
(W&f0.0) jmpi                                LTrip
// The sums of each row meet in a tree (l + l + 4, then + 2, then + 1) and go to y[t * n + row].
// r7: address of y[first]; f1.1: both rows below n; f0.1: only the first.
LEpilogue:
        sync.nop                             null                             {A@1}
        sync.nop                             null                             {$12.dst}
(W)     shl (1|M0)               r3.4<1>:d     r3.0<0;1,0>:d     2:w
(W)     addc (1|M0)              r5.0<1>:ud    r1.4<0;1,0>:ud    r3.4<0;1,0>:ud      {AccWrEn,I@1}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud
(W)     mov (1|M0)               r7.0<1>:ud    r5.0<0;1,0>:ud                        {I@2}
(W)     add (1|M0)               r7.1<1>:ud    r1.5<0;1,0>:ud    r6.0<0;1,0>:ud      {I@2}
(W)     shl (1|M0)               r3.5<1>:d     r1.7<0;1,0>:d     2:w
(W)     add (1|M0)               r3.4<1>:d     r3.0<0;1,0>:d     1:w
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r3.4<0;1,0>:ud    r1.7<0;1,0>:ud      {I@1}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:ud    r3.4<0;1,0>:ud    r1.7<0;1,0>:ud
// token 0
(W)     cmp (8|M0)    (le)f0.0   null<1>:d     r2.0<0;1,0>:d     0:w
(W&f0.0) jmpi                                LDone
(W)     mov (4|M0)               r28.0<1>:ud   r12.4<1;1,0>:ud
(W)     mov (4|M0)               r29.0<1>:ud   r13.4<1;1,0>:ud
(W)     add (4|M0)               r28.0<1>:f    r28.0<1;1,0>:f    r12.0<1;1,0>:f      {I@1}
(W)     add (4|M0)               r29.0<1>:f    r29.0<1;1,0>:f    r13.0<1;1,0>:f      {I@1}
(W)     add (1|M0)               r28.4<1>:f    r28.0<0;1,0>:f    r28.2<0;1,0>:f      {F@2}
(W)     add (1|M0)               r28.5<1>:f    r28.1<0;1,0>:f    r28.3<0;1,0>:f
(W)     add (1|M0)               r29.4<1>:f    r29.0<0;1,0>:f    r29.2<0;1,0>:f      {F@3}
(W)     add (1|M0)               r29.5<1>:f    r29.1<0;1,0>:f    r29.3<0;1,0>:f
(W)     add (1|M0)               r37.0<1>:f    r28.4<0;1,0>:f    r28.5<0;1,0>:f      {F@3}
(W)     add (1|M0)               r37.1<1>:f    r29.4<0;1,0>:f    r29.5<0;1,0>:f      {F@2}
(W)     mov (2|M0)               r36.0<1>:ud   r7.0<1;1,0>:ud
(W&f1.1) send.ugm (1|M0)         null     r36     r37:1   0x0            0x02009584           {A@1,$0} // store.ugm.d32x2t.a64
(W&f0.1) send.ugm (1|M0)         null     r36     r37:1   0x0            0x02008584           {A@1,$8} // store.ugm.d32x1t.a64
(W)     addc (1|M0)              r5.0<1>:ud    r7.0<0;1,0>:ud    r3.5<0;1,0>:ud      {AccWrEn}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud
(W)     mov (1|M0)               r7.0<1>:ud    r5.0<0;1,0>:ud                        {I@2}
(W)     add (1|M0)               r7.1<1>:ud    r7.1<0;1,0>:ud    r6.0<0;1,0>:ud      {I@2}
// token 1
(W)     cmp (8|M0)    (le)f0.0   null<1>:d     r2.0<0;1,0>:d     1:w
(W&f0.0) jmpi                                LDone
(W)     mov (4|M0)               r28.0<1>:ud   r14.4<1;1,0>:ud
(W)     mov (4|M0)               r29.0<1>:ud   r15.4<1;1,0>:ud
(W)     add (4|M0)               r28.0<1>:f    r28.0<1;1,0>:f    r14.0<1;1,0>:f      {I@1}
(W)     add (4|M0)               r29.0<1>:f    r29.0<1;1,0>:f    r15.0<1;1,0>:f      {I@1}
(W)     add (1|M0)               r28.4<1>:f    r28.0<0;1,0>:f    r28.2<0;1,0>:f      {F@2}
(W)     add (1|M0)               r28.5<1>:f    r28.1<0;1,0>:f    r28.3<0;1,0>:f
(W)     add (1|M0)               r29.4<1>:f    r29.0<0;1,0>:f    r29.2<0;1,0>:f      {F@3}
(W)     add (1|M0)               r29.5<1>:f    r29.1<0;1,0>:f    r29.3<0;1,0>:f
(W)     add (1|M0)               r45.0<1>:f    r28.4<0;1,0>:f    r28.5<0;1,0>:f      {F@3}
(W)     add (1|M0)               r45.1<1>:f    r29.4<0;1,0>:f    r29.5<0;1,0>:f      {F@2}
(W)     mov (2|M0)               r44.0<1>:ud   r7.0<1;1,0>:ud                        {I@1}
(W&f1.1) send.ugm (1|M0)         null     r44     r45:1   0x0            0x02009584           {A@1,$1} // store.ugm.d32x2t.a64
(W&f0.1) send.ugm (1|M0)         null     r44     r45:1   0x0            0x02008584           {A@1,$9} // store.ugm.d32x1t.a64
(W)     addc (1|M0)              r5.0<1>:ud    r7.0<0;1,0>:ud    r3.5<0;1,0>:ud      {AccWrEn}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud
(W)     mov (1|M0)               r7.0<1>:ud    r5.0<0;1,0>:ud                        {I@2}
(W)     add (1|M0)               r7.1<1>:ud    r7.1<0;1,0>:ud    r6.0<0;1,0>:ud      {I@2}
// token 2
(W)     cmp (8|M0)    (le)f0.0   null<1>:d     r2.0<0;1,0>:d     2:w
(W&f0.0) jmpi                                LDone
(W)     mov (4|M0)               r28.0<1>:ud   r16.4<1;1,0>:ud
(W)     mov (4|M0)               r29.0<1>:ud   r17.4<1;1,0>:ud
(W)     add (4|M0)               r28.0<1>:f    r28.0<1;1,0>:f    r16.0<1;1,0>:f      {I@1}
(W)     add (4|M0)               r29.0<1>:f    r29.0<1;1,0>:f    r17.0<1;1,0>:f      {I@1}
(W)     add (1|M0)               r28.4<1>:f    r28.0<0;1,0>:f    r28.2<0;1,0>:f      {F@2}
(W)     add (1|M0)               r28.5<1>:f    r28.1<0;1,0>:f    r28.3<0;1,0>:f
(W)     add (1|M0)               r29.4<1>:f    r29.0<0;1,0>:f    r29.2<0;1,0>:f      {F@3}
(W)     add (1|M0)               r29.5<1>:f    r29.1<0;1,0>:f    r29.3<0;1,0>:f
(W)     add (1|M0)               r53.0<1>:f    r28.4<0;1,0>:f    r28.5<0;1,0>:f      {F@3}
(W)     add (1|M0)               r53.1<1>:f    r29.4<0;1,0>:f    r29.5<0;1,0>:f      {F@2}
(W)     mov (2|M0)               r52.0<1>:ud   r7.0<1;1,0>:ud                        {I@1}
(W&f1.1) send.ugm (1|M0)         null     r52     r53:1   0x0            0x02009584           {A@1,$2} // store.ugm.d32x2t.a64
(W&f0.1) send.ugm (1|M0)         null     r52     r53:1   0x0            0x02008584           {A@1,$10} // store.ugm.d32x1t.a64
(W)     addc (1|M0)              r5.0<1>:ud    r7.0<0;1,0>:ud    r3.5<0;1,0>:ud      {AccWrEn}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud
(W)     mov (1|M0)               r7.0<1>:ud    r5.0<0;1,0>:ud                        {I@2}
(W)     add (1|M0)               r7.1<1>:ud    r7.1<0;1,0>:ud    r6.0<0;1,0>:ud      {I@2}
// token 3
(W)     cmp (8|M0)    (le)f0.0   null<1>:d     r2.0<0;1,0>:d     3:w
(W&f0.0) jmpi                                LDone
(W)     mov (4|M0)               r28.0<1>:ud   r18.4<1;1,0>:ud
(W)     mov (4|M0)               r29.0<1>:ud   r19.4<1;1,0>:ud
(W)     add (4|M0)               r28.0<1>:f    r28.0<1;1,0>:f    r18.0<1;1,0>:f      {I@1}
(W)     add (4|M0)               r29.0<1>:f    r29.0<1;1,0>:f    r19.0<1;1,0>:f      {I@1}
(W)     add (1|M0)               r28.4<1>:f    r28.0<0;1,0>:f    r28.2<0;1,0>:f      {F@2}
(W)     add (1|M0)               r28.5<1>:f    r28.1<0;1,0>:f    r28.3<0;1,0>:f
(W)     add (1|M0)               r29.4<1>:f    r29.0<0;1,0>:f    r29.2<0;1,0>:f      {F@3}
(W)     add (1|M0)               r29.5<1>:f    r29.1<0;1,0>:f    r29.3<0;1,0>:f
(W)     add (1|M0)               r61.0<1>:f    r28.4<0;1,0>:f    r28.5<0;1,0>:f      {F@3}
(W)     add (1|M0)               r61.1<1>:f    r29.4<0;1,0>:f    r29.5<0;1,0>:f      {F@2}
(W)     mov (2|M0)               r60.0<1>:ud   r7.0<1;1,0>:ud                        {I@1}
(W&f1.1) send.ugm (1|M0)         null     r60     r61:1   0x0            0x02009584           {A@1,$3} // store.ugm.d32x2t.a64
(W&f0.1) send.ugm (1|M0)         null     r60     r61:1   0x0            0x02008584           {A@1,$11} // store.ugm.d32x1t.a64
(W)     addc (1|M0)              r5.0<1>:ud    r7.0<0;1,0>:ud    r3.5<0;1,0>:ud      {AccWrEn}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud
(W)     mov (1|M0)               r7.0<1>:ud    r5.0<0;1,0>:ud                        {I@2}
(W)     add (1|M0)               r7.1<1>:ud    r7.1<0;1,0>:ud    r6.0<0;1,0>:ud      {I@2}
// token 4
(W)     cmp (8|M0)    (le)f0.0   null<1>:d     r2.0<0;1,0>:d     4:w
(W&f0.0) jmpi                                LDone
(W)     mov (4|M0)               r28.0<1>:ud   r20.4<1;1,0>:ud
(W)     mov (4|M0)               r29.0<1>:ud   r21.4<1;1,0>:ud
(W)     add (4|M0)               r28.0<1>:f    r28.0<1;1,0>:f    r20.0<1;1,0>:f      {I@1}
(W)     add (4|M0)               r29.0<1>:f    r29.0<1;1,0>:f    r21.0<1;1,0>:f      {I@1}
(W)     add (1|M0)               r28.4<1>:f    r28.0<0;1,0>:f    r28.2<0;1,0>:f      {F@2}
(W)     add (1|M0)               r28.5<1>:f    r28.1<0;1,0>:f    r28.3<0;1,0>:f
(W)     add (1|M0)               r29.4<1>:f    r29.0<0;1,0>:f    r29.2<0;1,0>:f      {F@3}
(W)     add (1|M0)               r29.5<1>:f    r29.1<0;1,0>:f    r29.3<0;1,0>:f
(W)     add (1|M0)               r69.0<1>:f    r28.4<0;1,0>:f    r28.5<0;1,0>:f      {F@3}
(W)     add (1|M0)               r69.1<1>:f    r29.4<0;1,0>:f    r29.5<0;1,0>:f      {F@2}
(W)     mov (2|M0)               r68.0<1>:ud   r7.0<1;1,0>:ud                        {I@1}
(W&f1.1) send.ugm (1|M0)         null     r68     r69:1   0x0            0x02009584           {A@1,$4} // store.ugm.d32x2t.a64
(W&f0.1) send.ugm (1|M0)         null     r68     r69:1   0x0            0x02008584           {A@1,$12} // store.ugm.d32x1t.a64
(W)     addc (1|M0)              r5.0<1>:ud    r7.0<0;1,0>:ud    r3.5<0;1,0>:ud      {AccWrEn}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud
(W)     mov (1|M0)               r7.0<1>:ud    r5.0<0;1,0>:ud                        {I@2}
(W)     add (1|M0)               r7.1<1>:ud    r7.1<0;1,0>:ud    r6.0<0;1,0>:ud      {I@2}
// token 5
(W)     cmp (8|M0)    (le)f0.0   null<1>:d     r2.0<0;1,0>:d     5:w
(W&f0.0) jmpi                                LDone
(W)     mov (4|M0)               r28.0<1>:ud   r22.4<1;1,0>:ud
(W)     mov (4|M0)               r29.0<1>:ud   r23.4<1;1,0>:ud
(W)     add (4|M0)               r28.0<1>:f    r28.0<1;1,0>:f    r22.0<1;1,0>:f      {I@1}
(W)     add (4|M0)               r29.0<1>:f    r29.0<1;1,0>:f    r23.0<1;1,0>:f      {I@1}
(W)     add (1|M0)               r28.4<1>:f    r28.0<0;1,0>:f    r28.2<0;1,0>:f      {F@2}
(W)     add (1|M0)               r28.5<1>:f    r28.1<0;1,0>:f    r28.3<0;1,0>:f
(W)     add (1|M0)               r29.4<1>:f    r29.0<0;1,0>:f    r29.2<0;1,0>:f      {F@3}
(W)     add (1|M0)               r29.5<1>:f    r29.1<0;1,0>:f    r29.3<0;1,0>:f
(W)     add (1|M0)               r77.0<1>:f    r28.4<0;1,0>:f    r28.5<0;1,0>:f      {F@3}
(W)     add (1|M0)               r77.1<1>:f    r29.4<0;1,0>:f    r29.5<0;1,0>:f      {F@2}
(W)     mov (2|M0)               r76.0<1>:ud   r7.0<1;1,0>:ud                        {I@1}
(W&f1.1) send.ugm (1|M0)         null     r76     r77:1   0x0            0x02009584           {A@1,$5} // store.ugm.d32x2t.a64
(W&f0.1) send.ugm (1|M0)         null     r76     r77:1   0x0            0x02008584           {A@1,$13} // store.ugm.d32x1t.a64
(W)     addc (1|M0)              r5.0<1>:ud    r7.0<0;1,0>:ud    r3.5<0;1,0>:ud      {AccWrEn}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud
(W)     mov (1|M0)               r7.0<1>:ud    r5.0<0;1,0>:ud                        {I@2}
(W)     add (1|M0)               r7.1<1>:ud    r7.1<0;1,0>:ud    r6.0<0;1,0>:ud      {I@2}
// token 6
(W)     cmp (8|M0)    (le)f0.0   null<1>:d     r2.0<0;1,0>:d     6:w
(W&f0.0) jmpi                                LDone
(W)     mov (4|M0)               r28.0<1>:ud   r24.4<1;1,0>:ud
(W)     mov (4|M0)               r29.0<1>:ud   r25.4<1;1,0>:ud
(W)     add (4|M0)               r28.0<1>:f    r28.0<1;1,0>:f    r24.0<1;1,0>:f      {I@1}
(W)     add (4|M0)               r29.0<1>:f    r29.0<1;1,0>:f    r25.0<1;1,0>:f      {I@1}
(W)     add (1|M0)               r28.4<1>:f    r28.0<0;1,0>:f    r28.2<0;1,0>:f      {F@2}
(W)     add (1|M0)               r28.5<1>:f    r28.1<0;1,0>:f    r28.3<0;1,0>:f
(W)     add (1|M0)               r29.4<1>:f    r29.0<0;1,0>:f    r29.2<0;1,0>:f      {F@3}
(W)     add (1|M0)               r29.5<1>:f    r29.1<0;1,0>:f    r29.3<0;1,0>:f
(W)     add (1|M0)               r85.0<1>:f    r28.4<0;1,0>:f    r28.5<0;1,0>:f      {F@3}
(W)     add (1|M0)               r85.1<1>:f    r29.4<0;1,0>:f    r29.5<0;1,0>:f      {F@2}
(W)     mov (2|M0)               r84.0<1>:ud   r7.0<1;1,0>:ud                        {I@1}
(W&f1.1) send.ugm (1|M0)         null     r84     r85:1   0x0            0x02009584           {A@1,$6} // store.ugm.d32x2t.a64
(W&f0.1) send.ugm (1|M0)         null     r84     r85:1   0x0            0x02008584           {A@1,$14} // store.ugm.d32x1t.a64
(W)     addc (1|M0)              r5.0<1>:ud    r7.0<0;1,0>:ud    r3.5<0;1,0>:ud      {AccWrEn}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud
(W)     mov (1|M0)               r7.0<1>:ud    r5.0<0;1,0>:ud                        {I@2}
(W)     add (1|M0)               r7.1<1>:ud    r7.1<0;1,0>:ud    r6.0<0;1,0>:ud      {I@2}
// token 7
(W)     cmp (8|M0)    (le)f0.0   null<1>:d     r2.0<0;1,0>:d     7:w
(W&f0.0) jmpi                                LDone
(W)     mov (4|M0)               r28.0<1>:ud   r26.4<1;1,0>:ud
(W)     mov (4|M0)               r29.0<1>:ud   r27.4<1;1,0>:ud
(W)     add (4|M0)               r28.0<1>:f    r28.0<1;1,0>:f    r26.0<1;1,0>:f      {I@1}
(W)     add (4|M0)               r29.0<1>:f    r29.0<1;1,0>:f    r27.0<1;1,0>:f      {I@1}
(W)     add (1|M0)               r28.4<1>:f    r28.0<0;1,0>:f    r28.2<0;1,0>:f      {F@2}
(W)     add (1|M0)               r28.5<1>:f    r28.1<0;1,0>:f    r28.3<0;1,0>:f
(W)     add (1|M0)               r29.4<1>:f    r29.0<0;1,0>:f    r29.2<0;1,0>:f      {F@3}
(W)     add (1|M0)               r29.5<1>:f    r29.1<0;1,0>:f    r29.3<0;1,0>:f
(W)     add (1|M0)               r93.0<1>:f    r28.4<0;1,0>:f    r28.5<0;1,0>:f      {F@3}
(W)     add (1|M0)               r93.1<1>:f    r29.4<0;1,0>:f    r29.5<0;1,0>:f      {F@2}
(W)     mov (2|M0)               r92.0<1>:ud   r7.0<1;1,0>:ud                        {I@1}
(W&f1.1) send.ugm (1|M0)         null     r92     r93:1   0x0            0x02009584           {A@1,$7} // store.ugm.d32x2t.a64
(W&f0.1) send.ugm (1|M0)         null     r92     r93:1   0x0            0x02008584           {A@1,$15} // store.ugm.d32x1t.a64
LDone:
        sync.nop                             null                             {A@1}
        sync.allrd                           null
(W)     mov (8|M0)               r127.0<1>:f   r0.0<1;1,0>:f                         {A@1}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L10400:
(W)     mov (16|M0)              null<1>:ud    0xCD48E740:ud
(W)     mov (16|M0)              null<1>:ud    0xC682C493:ud
(W)     mov (16|M0)              null<1>:ud    0x0:ud
(W)     mov (16|M0)              null<1>:ud    0x1:ud
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
