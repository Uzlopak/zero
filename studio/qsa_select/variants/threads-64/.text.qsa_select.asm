// qsa_select(scores, cells, steps, blocks, stride, width), hand-written: the same cell lists as ../qsa_select, one
// group of 64 SIMD8 threads a token (the count matrix is 64 x 16, read and summed 16 rows at a time). Thread t owns block keys [t * chunk, (t + 1) * chunk), chunk a multiple of 32.
// - Key = score bits & 0x7FFFFFFF, NaN as 0, compared signed; -1 marks a lane outside the thread's range.
// - Select: keep lo, hi with count(key >= lo) > blocks > count(key >= hi). A pass counts the keys >= 16 thresholds
//   lo + j * step; every thread publishes its 16 counts in SLM and reads all 16 threads' counts after one barrier, so
//   it knows each total and the total of the threads before it. It stops when a threshold has exactly blocks keys
//   above it, or at hi = lo + 1 (ties). No other barrier: the last pass's sums place each thread's kept blocks.
// - Keep: key >= hi, and the first blocks - count(key >= hi) keys in [lo, hi) in block order.
// Block loads never pass the row: a group of 32 starts at min(its first block, visible - 32).
// EU fusion is off: loop counts differ between threads.
// Registers: args r4 (scores r4.0-1, cells r4.2-3, steps r4.4-5, blocks r4.6, stride r4.7), width r5.0, r0 r16.
// r8: scores row r8.0-1, cells row r8.2-3, thread r8.5. r9: position .0, visible .1, position + 1 .2, groups .3,
// start .4, visible - 32 .5, windows .6, pass .7. r10: lo .0, hi .1, plo .2, phi .3, count(>= hi) .4, final .5,
// window .6, group .7. r14 0..15, r17-r18 thresholds, r19:w 0..15, r21-r22 thread counts (final pass: before r21.0,
// room r21.1, ties seen r21.2), r28-r29 (1 << i) - 1, r32-r63 key window, r64-r67 the group's keys, r72-r73 totals,
// r74-r75 totals of earlier threads, r76-r107 counts, then the 16 x 16 matrix.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x20:ud              {I@2}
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
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x021842FD           {A@1,$2}
(W)     mov (8|M0)               r16.0<1>:ud   r0.0<1;1,0>:ud
        sync.allwr                           ($0,$1,$2)
(W)     shr (1|M0)               r8.5<1>:ud    r1.0<0;1,0>:uw    3:w                 {A@1}
(W)     mov (8|M0)               r19.0<1>:w    0x76543210:v
(W)     add (8|M0)               r19.8<1>:w    r19.0<1;1,0>:w    8:w                 {I@1}
(W)     mov (16|M0)              r14.0<1>:d    r19.0<1;1,0>:w                        {I@1}
(W)     mov (16|M0)              r28.0<1>:ud   0x1:ud
(W)     shl (16|M0)              r28.0<1>:ud   r28.0<1;1,0>:ud   r19.0<1;1,0>:uw     {I@1}
(W)     add (16|M0)              r28.0<1>:d    r28.0<1;1,0>:d    -1:d                {I@1}
// Token = group x: scores row = scores + token * stride * 4, cells row = cells + token * width * 4.
(W)     mul (1|M0)               r11.1<1>:ud   r4.7<0;1,0>:ud    r16.2<0;1,0>:uw
(W)     mul (1|M0)               r11.2<1>:ud   r5.0<0;1,0>:ud    r16.2<0;1,0>:uw
(W)     shr (1|M0)               r11.3<1>:ud   r11.1<0;1,0>:ud   30:w                {I@2}
(W)     shr (1|M0)               r11.4<1>:ud   r11.2<0;1,0>:ud   30:w                {I@2}
(W)     shl (1|M0)               r11.1<1>:ud   r11.1<0;1,0>:ud   2:w                 {I@1}
(W)     shl (1|M0)               r11.2<1>:ud   r11.2<0;1,0>:ud   2:w                 {I@1}
(W)     addc (1|M0)              r12.0<1>:ud   r4.0<0;1,0>:ud    r11.1<0;1,0>:ud     {AccWrEn,I@2}
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                      {I@1}
(W)     add3 (1|M0)              r8.1<1>:ud    r13.0<0;0>:ud     r4.1<0;0>:ud      r11.3<0>:ud     {I@1}
(W)     mov (1|M0)               r8.0<1>:ud    r12.0<0;1,0>:ud
(W)     addc (1|M0)              r12.0<1>:ud   r4.2<0;1,0>:ud    r11.2<0;1,0>:ud     {AccWrEn,A@1}
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                      {I@1}
(W)     add3 (1|M0)              r8.3<1>:ud    r13.0<0;0>:ud     r4.3<0;0>:ud      r11.4<0>:ud     {I@1}
(W)     mov (1|M0)               r8.2<1>:ud    r12.0<0;1,0>:ud
// position = steps[token].position
(W)     shl (1|M0)               r11.0<1>:ud   r16.1<0;1,0>:ud   4:w
(W)     addc (1|M0)              r12.0<1>:ud   r4.4<0;1,0>:ud    r11.0<0;1,0>:ud     {AccWrEn,I@1}
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r12.1<1>:ud   r13.0<0;1,0>:ud   r4.5<0;1,0>:ud      {I@1}
(W)     send.ugm (1|M0)          r9       r12     null:0  0x0            0x02108580           {A@1,$3} // load.ugm.d32x1t.a64
        sync.nop                             null                             {$3.dst}
(W)     add (1|M0)               r9.2<1>:ud    r9.0<0;1,0>:ud    1:ud
(W)     shr (1|M0)               r9.1<1>:ud    r9.2<0;1,0>:ud    2:w                 {I@1}
(W)     cmp (1|M0)    (le)f0.0   null<1>:ud    r9.1<0;1,0>:ud    r4.6<0;1,0>:ud      {I@1}
(W&f0.0) jmpi                                  LFULL
(W)     add (1|M0)               r9.3<1>:ud    r9.1<0;1,0>:ud    2047:ud             {A@1}
(W)     shr (1|M0)               r9.3<1>:ud    r9.3<0;1,0>:ud    11:w                {I@1}
(W)     shl (1|M0)               r11.0<1>:ud   r9.3<0;1,0>:ud    5:w                 {I@1}
(W)     mul (1|M0)               r9.4<1>:ud    r11.0<0;1,0>:ud   r8.10<0;1,0>:uw     {I@1}
(W)     add (1|M0)               r9.5<1>:d     r9.1<0;1,0>:d     -32:d
(W)     sel (1|M0)    (ge)f0.0   r9.5<1>:d     r9.5<0;1,0>:d     0:d                 {I@1}
(W)     add (1|M0)               r9.6<1>:ud    r9.3<0;1,0>:ud    7:ud
(W)     shr (1|M0)               r9.6<1>:ud    r9.6<0;1,0>:ud    3:w                 {I@1}
(W)     mov (1|M0)               r9.7<1>:ud    0x0:ud
(W)     mov (8|M0)               r10.0<1>:ud   0x0:ud
(W)     mov (1|M0)               r10.1<1>:ud   0x80000000:ud                         {I@1}
(W)     mov (16|M0)              r17.0<1>:d    r19.0<1;1,0>:w
(W)     shl (16|M0)              r17.0<1>:d    r17.0<1;1,0>:d    24:w                {I@1}
// First pass: 0, 1, then 2^-12, 2^-10, ... 2^14 (the bits of 2^-16 plus j two-exponent steps).
(W)     add (16|M0)              r17.0<1>:d    r17.0<1;1,0>:d    0x37800000:d        {I@1}
(W)     mov (1|M0)               r17.0<1>:d    0x0:d                                 {I@1}
(W)     mov (1|M0)               r17.1<1>:d    0x1:d

// ---- pass loop ----
LPASS:
(W)     cmp (1|M0)    (ne)f0.0   null<1>:ud    r10.5<0;1,0>:ud   0x0:ud              {A@1}
(W&~f0.0) jmpi                                 LZERO
// Final pass: before = phi + min(plo - phi, r), room = r - min(plo - phi, r), r = blocks - count(>= hi).
(W)     add (1|M0)               r12.0<1>:d    r4.6<0;1,0>:d     -r10.4<0;1,0>:d     {A@1}
(W)     add (1|M0)               r12.1<1>:d    r10.2<0;1,0>:d    -r10.3<0;1,0>:d
(W)     sel (1|M0)    (lt)f0.1   r12.2<1>:d    r12.1<0;1,0>:d    r12.0<0;1,0>:d      {I@1}
(W)     add (1|M0)               r21.0<1>:d    r10.3<0;1,0>:d    r12.2<0;1,0>:d      {I@1}
(W)     add (1|M0)               r21.1<1>:d    r12.0<0;1,0>:d    -r12.2<0;1,0>:d     {I@2}
(W)     mov (1|M0)               r21.2<1>:d    0x0:d
(W)     jmpi                                   LWINS
LZERO:
(W)     mov (16|M0)              r76.0<1>:d    0x0:d                                 {A@1}
(W)     mov (16|M0)              r78.0<1>:d    0x0:d
(W)     mov (16|M0)              r80.0<1>:d    0x0:d
(W)     mov (16|M0)              r82.0<1>:d    0x0:d
(W)     mov (16|M0)              r84.0<1>:d    0x0:d
(W)     mov (16|M0)              r86.0<1>:d    0x0:d
(W)     mov (16|M0)              r88.0<1>:d    0x0:d
(W)     mov (16|M0)              r90.0<1>:d    0x0:d
(W)     mov (16|M0)              r92.0<1>:d    0x0:d
(W)     mov (16|M0)              r94.0<1>:d    0x0:d
(W)     mov (16|M0)              r96.0<1>:d    0x0:d
(W)     mov (16|M0)              r98.0<1>:d    0x0:d
(W)     mov (16|M0)              r100.0<1>:d   0x0:d
(W)     mov (16|M0)              r102.0<1>:d   0x0:d
(W)     mov (16|M0)              r104.0<1>:d   0x0:d
(W)     mov (16|M0)              r106.0<1>:d   0x0:d
LWINS:
(W)     mov (1|M0)               r10.6<1>:ud   0x0:ud
LWIN:
// The window stays in r32-r63 when the thread's range fits one.
(W)     cmp (1|M0)    (ne)f0.0   null<1>:ud    r9.7<0;1,0>:ud    0x0:ud              {A@1}
(W&f0.0) cmp (1|M0)   (eq)f0.0   null<1>:ud    r9.6<0;1,0>:ud    0x1:ud
(W&f0.0) jmpi                                  LLOADED
        sync.nop                             null                             {$10.src}
(W)     shl (1|M0)               r11.0<1>:ud   r10.6<0;1,0>:ud   8:w                 {A@1}
(W)     add (1|M0)               r11.0<1>:ud   r11.0<0;1,0>:ud   r9.4<0;1,0>:ud      {I@1}
(W)     shl (8|M0)               r24.0<1>:d    r14.0<1;1,0>:d    5:w                 {A@1}
(W)     add (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    r11.0<0;1,0>:d      {I@1}
(W)     sel (8|M0)    (lt)f0.0   r24.0<1>:d    r24.0<1;1,0>:d    r9.5<0;1,0>:d       {I@1}
(W)     shl (8|M0)               r25.0<1>:ud   r24.0<1;1,0>:ud   2:w                 {I@1}
(W)     addc (8|M0)              r26.0<1>:ud   r8.0<0;1,0>:ud    r25.0<1;1,0>:ud     {AccWrEn,I@1}
(W)     mov (8|M0)               r27.0<1>:ud   acc0.0<1;1,0>:ud                      {I@1}
(W)     add (8|M0)               r27.0<1>:ud   r27.0<1;1,0>:ud   r8.1<0;1,0>:ud      {I@1}
(W)     mov (1|M0)               r108.0<1>:ud  r26.0<0;1,0>:ud                       {I@1}
(W)     mov (1|M0)               r108.1<1>:ud  r27.0<0;1,0>:ud
(W)     mov (1|M0)               r109.0<1>:ud  r26.1<0;1,0>:ud
(W)     mov (1|M0)               r109.1<1>:ud  r27.1<0;1,0>:ud
(W)     mov (1|M0)               r110.0<1>:ud  r26.2<0;1,0>:ud
(W)     mov (1|M0)               r110.1<1>:ud  r27.2<0;1,0>:ud
(W)     mov (1|M0)               r111.0<1>:ud  r26.3<0;1,0>:ud
(W)     mov (1|M0)               r111.1<1>:ud  r27.3<0;1,0>:ud
(W)     mov (1|M0)               r112.0<1>:ud  r26.4<0;1,0>:ud
(W)     mov (1|M0)               r112.1<1>:ud  r27.4<0;1,0>:ud
(W)     mov (1|M0)               r113.0<1>:ud  r26.5<0;1,0>:ud
(W)     mov (1|M0)               r113.1<1>:ud  r27.5<0;1,0>:ud
(W)     mov (1|M0)               r114.0<1>:ud  r26.6<0;1,0>:ud
(W)     mov (1|M0)               r114.1<1>:ud  r27.6<0;1,0>:ud
(W)     mov (1|M0)               r115.0<1>:ud  r26.7<0;1,0>:ud
(W)     mov (1|M0)               r115.1<1>:ud  r27.7<0;1,0>:ud
(W)     send.ugm (1|M0)          r32      r108    null:0  0x0            0x0240E580           {A@1,$0} // load.ugm.d32x32t.a64
(W)     send.ugm (1|M0)          r36      r109    null:0  0x0            0x0240E580           {$1}
(W)     send.ugm (1|M0)          r40      r110    null:0  0x0            0x0240E580           {$2}
(W)     send.ugm (1|M0)          r44      r111    null:0  0x0            0x0240E580           {$3}
(W)     send.ugm (1|M0)          r48      r112    null:0  0x0            0x0240E580           {$4}
(W)     send.ugm (1|M0)          r52      r113    null:0  0x0            0x0240E580           {$5}
(W)     send.ugm (1|M0)          r56      r114    null:0  0x0            0x0240E580           {$6}
(W)     send.ugm (1|M0)          r60      r115    null:0  0x0            0x0240E580           {$7}
        sync.allwr                           ($0,$1,$2,$3,$4,$5,$6,$7)
LLOADED:
// Groups of this window: min(8, groups - 8 * window).
(W)     mov (1|M0)               r10.7<1>:ud   0x0:ud                                {A@1}
(W)     shl (1|M0)               r12.0<1>:d    r10.6<0;1,0>:d    3:w
(W)     add (1|M0)               r12.1<1>:d    r9.3<0;1,0>:d     -r12.0<0;1,0>:d     {I@1}
(W)     sel (1|M0)    (lt)f0.0   r12.5<1>:d    r12.1<0;1,0>:d    8:d                 {I@1}
LGRP:
(W)     shl (1|M0)               r11.0<1>:ud   r10.7<0;1,0>:ud   7:w                 {A@1}
(W)     add (1|M0)               a0.0<1>:uw    r11.0<0;1,0>:uw   0x400:uw            {I@1}
(W)     shl (1|M0)               r11.1<1>:ud   r10.6<0;1,0>:ud   8:w
(W)     shl (1|M0)               r11.2<1>:ud   r10.7<0;1,0>:ud   5:w
(W)     add3 (1|M0)              r11.3<1>:d    r9.4<0;0>:d       r11.1<0;0>:d      r11.2<0>:d      {I@1}
(W)     sel (1|M0)    (lt)f0.0   r12.6<1>:d    r11.3<0;1,0>:d    r9.5<0;1,0>:d       {I@1}
(W)     mov (8|M0)               r64.0<1>:ud   r[a0.0,0]<1;1,0>:ud                   {A@1}
(W)     mov (8|M0)               r65.0<1>:ud   r[a0.0,32]<1;1,0>:ud
(W)     mov (8|M0)               r66.0<1>:ud   r[a0.0,64]<1;1,0>:ud
(W)     mov (8|M0)               r67.0<1>:ud   r[a0.0,96]<1;1,0>:ud
(W)     and (16|M0)              r64.0<1>:ud   r64.0<1;1,0>:ud   0x7FFFFFFF:ud       {A@1}
(W)     and (16|M0)              r66.0<1>:ud   r66.0<1;1,0>:ud   0x7FFFFFFF:ud
(W)     cmp (16|M0)   (gt)f0.0   null<1>:ud    r64.0<1;1,0>:ud   0x7F800000:ud       {I@2}
(W)     cmp (16|M0)   (gt)f0.1   null<1>:ud    r66.0<1;1,0>:ud   0x7F800000:ud       {I@2}
(W&f0.0) mov (16|M0)             r64.0<1>:ud   0x0:ud                                {I@1}
(W&f0.1) mov (16|M0)             r66.0<1>:ud   0x0:ud                                {I@1}
// A group with start + 32 <= visible starts unclamped, so it is this thread's and visible in all 32 lanes.
(W)     add (1|M0)               r11.4<1>:d    r11.3<0;1,0>:d    32:d                {A@1}
(W)     cmp (1|M0)    (le)f0.0   null<1>:d     r11.4<0;1,0>:d    r9.1<0;1,0>:d       {I@1}
(W&f0.0) jmpi                                  LRANGE
(W)     add (1|M0)               r11.4<1>:d    r11.3<0;1,0>:d    -r12.6<0;1,0>:d     {A@1}
(W)     add (1|M0)               r11.5<1>:d    r11.4<0;1,0>:d    -16:d               {I@1}
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r14.0<1;1,0>:d    r11.4<0;1,0>:d      {I@2}
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r14.0<1;1,0>:d    r11.5<0;1,0>:d      {I@2}
(W&f0.0) mov (16|M0)             r64.0<1>:d    -1:d                                  {A@1}
(W&f0.1) mov (16|M0)             r66.0<1>:d    -1:d                                  {I@1}
// Lanes at or past visible (a row under 32 blocks).
(W)     add (1|M0)               r11.6<1>:d    r9.1<0;1,0>:d     -r12.6<0;1,0>:d     {A@1}
(W)     add (1|M0)               r11.7<1>:d    r11.6<0;1,0>:d    -16:d               {I@1}
(W)     cmp (16|M0)   (ge)f0.0   null<1>:d     r14.0<1;1,0>:d    r11.6<0;1,0>:d      {I@2}
(W)     cmp (16|M0)   (ge)f0.1   null<1>:d     r14.0<1;1,0>:d    r11.7<0;1,0>:d      {I@2}
(W&f0.0) mov (16|M0)             r64.0<1>:d    -1:d                                  {A@1}
(W&f0.1) mov (16|M0)             r66.0<1>:d    -1:d                                  {I@1}
LRANGE:
(W)     cmp (1|M0)    (ne)f1.0   null<1>:ud    r10.5<0;1,0>:ud   0x0:ud              {A@1}
(W&f1.0) jmpi                                  LCOMPACT
// Count the group's keys >= each threshold (a match adds -1).
(W)     cmp (16|M0)   (ge)f0.0   r68.0<1>:d    r64.0<1;1,0>:d    r17.0<0;1,0>:d      {A@1}
(W)     cmp (16|M0)   (ge)f0.1   r70.0<1>:d    r66.0<1;1,0>:d    r17.0<0;1,0>:d
(W)     cmp (16|M0)   (ge)f1.0   r116.0<1>:d   r64.0<1;1,0>:d    r17.1<0;1,0>:d
(W)     cmp (16|M0)   (ge)f1.1   r118.0<1>:d   r66.0<1;1,0>:d    r17.1<0;1,0>:d
(W)     add3 (16|M0)             r76.0<1>:d    r76.0<1;0>:d      r68.0<1;0>:d      r70.0<1>:d      {I@3}
(W)     add3 (16|M0)             r78.0<1>:d    r78.0<1;0>:d      r116.0<1;0>:d     r118.0<1>:d     {I@2}
(W)     cmp (16|M0)   (ge)f0.0   r68.0<1>:d    r64.0<1;1,0>:d    r17.2<0;1,0>:d
(W)     cmp (16|M0)   (ge)f0.1   r70.0<1>:d    r66.0<1;1,0>:d    r17.2<0;1,0>:d
(W)     cmp (16|M0)   (ge)f1.0   r116.0<1>:d   r64.0<1;1,0>:d    r17.3<0;1,0>:d
(W)     cmp (16|M0)   (ge)f1.1   r118.0<1>:d   r66.0<1;1,0>:d    r17.3<0;1,0>:d
(W)     add3 (16|M0)             r80.0<1>:d    r80.0<1;0>:d      r68.0<1;0>:d      r70.0<1>:d      {I@3}
(W)     add3 (16|M0)             r82.0<1>:d    r82.0<1;0>:d      r116.0<1;0>:d     r118.0<1>:d     {I@2}
(W)     cmp (16|M0)   (ge)f0.0   r68.0<1>:d    r64.0<1;1,0>:d    r17.4<0;1,0>:d
(W)     cmp (16|M0)   (ge)f0.1   r70.0<1>:d    r66.0<1;1,0>:d    r17.4<0;1,0>:d
(W)     cmp (16|M0)   (ge)f1.0   r116.0<1>:d   r64.0<1;1,0>:d    r17.5<0;1,0>:d
(W)     cmp (16|M0)   (ge)f1.1   r118.0<1>:d   r66.0<1;1,0>:d    r17.5<0;1,0>:d
(W)     add3 (16|M0)             r84.0<1>:d    r84.0<1;0>:d      r68.0<1;0>:d      r70.0<1>:d      {I@3}
(W)     add3 (16|M0)             r86.0<1>:d    r86.0<1;0>:d      r116.0<1;0>:d     r118.0<1>:d     {I@2}
(W)     cmp (16|M0)   (ge)f0.0   r68.0<1>:d    r64.0<1;1,0>:d    r17.6<0;1,0>:d
(W)     cmp (16|M0)   (ge)f0.1   r70.0<1>:d    r66.0<1;1,0>:d    r17.6<0;1,0>:d
(W)     cmp (16|M0)   (ge)f1.0   r116.0<1>:d   r64.0<1;1,0>:d    r17.7<0;1,0>:d
(W)     cmp (16|M0)   (ge)f1.1   r118.0<1>:d   r66.0<1;1,0>:d    r17.7<0;1,0>:d
(W)     add3 (16|M0)             r88.0<1>:d    r88.0<1;0>:d      r68.0<1;0>:d      r70.0<1>:d      {I@3}
(W)     add3 (16|M0)             r90.0<1>:d    r90.0<1;0>:d      r116.0<1;0>:d     r118.0<1>:d     {I@2}
(W)     cmp (16|M0)   (ge)f0.0   r68.0<1>:d    r64.0<1;1,0>:d    r18.0<0;1,0>:d
(W)     cmp (16|M0)   (ge)f0.1   r70.0<1>:d    r66.0<1;1,0>:d    r18.0<0;1,0>:d
(W)     cmp (16|M0)   (ge)f1.0   r116.0<1>:d   r64.0<1;1,0>:d    r18.1<0;1,0>:d
(W)     cmp (16|M0)   (ge)f1.1   r118.0<1>:d   r66.0<1;1,0>:d    r18.1<0;1,0>:d
(W)     add3 (16|M0)             r92.0<1>:d    r92.0<1;0>:d      r68.0<1;0>:d      r70.0<1>:d      {I@3}
(W)     add3 (16|M0)             r94.0<1>:d    r94.0<1;0>:d      r116.0<1;0>:d     r118.0<1>:d     {I@2}
(W)     cmp (16|M0)   (ge)f0.0   r68.0<1>:d    r64.0<1;1,0>:d    r18.2<0;1,0>:d
(W)     cmp (16|M0)   (ge)f0.1   r70.0<1>:d    r66.0<1;1,0>:d    r18.2<0;1,0>:d
(W)     cmp (16|M0)   (ge)f1.0   r116.0<1>:d   r64.0<1;1,0>:d    r18.3<0;1,0>:d
(W)     cmp (16|M0)   (ge)f1.1   r118.0<1>:d   r66.0<1;1,0>:d    r18.3<0;1,0>:d
(W)     add3 (16|M0)             r96.0<1>:d    r96.0<1;0>:d      r68.0<1;0>:d      r70.0<1>:d      {I@3}
(W)     add3 (16|M0)             r98.0<1>:d    r98.0<1;0>:d      r116.0<1;0>:d     r118.0<1>:d     {I@2}
(W)     cmp (16|M0)   (ge)f0.0   r68.0<1>:d    r64.0<1;1,0>:d    r18.4<0;1,0>:d
(W)     cmp (16|M0)   (ge)f0.1   r70.0<1>:d    r66.0<1;1,0>:d    r18.4<0;1,0>:d
(W)     cmp (16|M0)   (ge)f1.0   r116.0<1>:d   r64.0<1;1,0>:d    r18.5<0;1,0>:d
(W)     cmp (16|M0)   (ge)f1.1   r118.0<1>:d   r66.0<1;1,0>:d    r18.5<0;1,0>:d
(W)     add3 (16|M0)             r100.0<1>:d   r100.0<1;0>:d     r68.0<1;0>:d      r70.0<1>:d      {I@3}
(W)     add3 (16|M0)             r102.0<1>:d   r102.0<1;0>:d     r116.0<1;0>:d     r118.0<1>:d     {I@2}
(W)     cmp (16|M0)   (ge)f0.0   r68.0<1>:d    r64.0<1;1,0>:d    r18.6<0;1,0>:d
(W)     cmp (16|M0)   (ge)f0.1   r70.0<1>:d    r66.0<1;1,0>:d    r18.6<0;1,0>:d
(W)     cmp (16|M0)   (ge)f1.0   r116.0<1>:d   r64.0<1;1,0>:d    r18.7<0;1,0>:d
(W)     cmp (16|M0)   (ge)f1.1   r118.0<1>:d   r66.0<1;1,0>:d    r18.7<0;1,0>:d
(W)     add3 (16|M0)             r104.0<1>:d   r104.0<1;0>:d     r68.0<1;0>:d      r70.0<1>:d      {I@3}
(W)     add3 (16|M0)             r106.0<1>:d   r106.0<1;0>:d     r116.0<1;0>:d     r118.0<1>:d     {I@2}
(W)     jmpi                                   LNEXTGRP

// ---- final pass: place and store the group's kept blocks, 16 keys at a time ----
LCOMPACT:
(W)     add (16|M0)              r124.0<1>:d   r14.0<1;1,0>:d    r12.6<0;1,0>:d      {A@1}
(W)     cmp (16|M0)   (ge)f0.0   null<1>:d     r64.0<1;1,0>:d    r10.1<0;1,0>:d
(W)     cmp (16|M0)   (ge)f0.1   null<1>:d     r64.0<1;1,0>:d    r10.0<0;1,0>:d
(W)     mov (1|M0)               r11.0<1>:ud   f0.0<0;1,0>:uw                        {A@1}
(W)     mov (1|M0)               r11.1<1>:ud   f0.1<0;1,0>:uw
(W)     not (1|M0)               r11.2<1>:ud   r11.0<0;1,0>:ud                       {I@2}
(W)     and (1|M0)               r11.2<1>:ud   r11.1<0;1,0>:ud   r11.2<0;1,0>:ud     {I@1}
(W)     and (16|M0)              r68.0<1>:ud   r28.0<1;1,0>:ud   r11.2<0;1,0>:ud     {I@1}
(W)     cbit (16|M0)             r68.0<1>:ud   r68.0<1;1,0>:ud                       {I@1}
(W)     add (16|M0)              r68.0<1>:d    r68.0<1;1,0>:d    r21.2<0;1,0>:d      {I@1}
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r68.0<1;1,0>:d    r21.1<0;1,0>:d      {I@1}
(W)     mov (1|M0)               r11.3<1>:ud   f1.0<0;1,0>:uw                        {A@1}
(W)     and (1|M0)               r11.3<1>:ud   r11.3<0;1,0>:ud   r11.2<0;1,0>:ud     {I@1}
(W)     or (1|M0)                r11.4<1>:ud   r11.0<0;1,0>:ud   r11.3<0;1,0>:ud     {I@1}
(W)     cbit (1|M0)              r11.5<1>:ud   r11.2<0;1,0>:ud
(W)     add (1|M0)               r21.2<1>:d    r21.2<0;1,0>:d    r11.5<0;1,0>:d      {I@1}
(W)     and (16|M0)              r70.0<1>:ud   r28.0<1;1,0>:ud   r11.4<0;1,0>:ud     {I@3}
(W)     cbit (16|M0)             r70.0<1>:ud   r70.0<1;1,0>:ud                       {I@1}
(W)     add (16|M0)              r70.0<1>:d    r70.0<1;1,0>:d    r21.0<0;1,0>:d      {I@1}
(W)     cbit (1|M0)              r11.6<1>:ud   r11.4<0;1,0>:ud
(W)     add (1|M0)               r21.0<1>:d    r21.0<0;1,0>:d    r11.6<0;1,0>:d      {I@1}
(W)     cmp (1|M0)    (eq)f1.1   null<1>:ud    r11.4<0;1,0>:ud   0x0:ud
(W&f1.1) jmpi                                  LHALF1
        sync.nop                             null                             {$10.src}
// cells[1 + pos * 4 + m] = block * 4 + m
(W)     shl (16|M0)              r68.0<1>:ud   r70.0<1;1,0>:ud   4:w                 {A@1}
(W)     add (16|M0)              r68.0<1>:ud   r68.0<1;1,0>:ud   4:ud                {I@1}
(W)     addc (8|M0)              r70.0<1>:ud   r8.2<0;1,0>:ud    r68.0<1;1,0>:ud     {AccWrEn,I@1}
(W)     mov (8|M0)               r71.0<1>:ud   acc0.0<1;1,0>:ud                      {I@1}
(W)     addc (8|M0)              r122.0<1>:ud  r8.2<0;1,0>:ud    r69.0<1;1,0>:ud     {AccWrEn}
(W)     mov (8|M0)               r123.0<1>:ud  acc0.0<1;1,0>:ud                      {I@1}
(W)     add (8|M0)               r71.0<1>:ud   r71.0<1;1,0>:ud   r8.3<0;1,0>:ud      {I@3}
(W)     add (8|M0)               r123.0<1>:ud  r123.0<1;1,0>:ud  r8.3<0;1,0>:ud      {I@2}
(W)     mov (8|M0)               r108.0<2>:ud  r70.0<1;1,0>:ud
(W)     mov (8|M0)               r108.1<2>:ud  r71.0<1;1,0>:ud                       {I@3}
(W)     mov (8|M0)               r110.0<2>:ud  r122.0<1;1,0>:ud
(W)     mov (8|M0)               r110.1<2>:ud  r123.0<1;1,0>:ud                      {I@3}
(W)     shl (16|M0)              r112.0<1>:ud  r124.0<1;1,0>:ud  2:w                 {I@7}
(W)     add (16|M0)              r114.0<1>:ud  r112.0<1;1,0>:ud  1:ud                {I@1}
(W)     add (16|M0)              r116.0<1>:ud  r112.0<1;1,0>:ud  2:ud                {I@2}
(W)     add (16|M0)              r118.0<1>:ud  r112.0<1;1,0>:ud  3:ud                {I@3}
(W)     mov (1|M0)               f0.0<1>:uw    r11.8<0;1,0>:uw
(W&f0.0) send.ugm (16|M0)        null     r108    r112:8  0x0            0x08003584           {A@1,$10} // store.ugm.d32x4.a64
LHALF1:
(W)     add (16|M0)              r124.0<1>:d   r124.0<1;1,0>:d   16:d                {A@1}
(W)     cmp (16|M0)   (ge)f0.0   null<1>:d     r66.0<1;1,0>:d    r10.1<0;1,0>:d
(W)     cmp (16|M0)   (ge)f0.1   null<1>:d     r66.0<1;1,0>:d    r10.0<0;1,0>:d
(W)     mov (1|M0)               r11.0<1>:ud   f0.0<0;1,0>:uw                        {A@1}
(W)     mov (1|M0)               r11.1<1>:ud   f0.1<0;1,0>:uw
(W)     not (1|M0)               r11.2<1>:ud   r11.0<0;1,0>:ud                       {I@2}
(W)     and (1|M0)               r11.2<1>:ud   r11.1<0;1,0>:ud   r11.2<0;1,0>:ud     {I@1}
(W)     and (16|M0)              r68.0<1>:ud   r28.0<1;1,0>:ud   r11.2<0;1,0>:ud     {I@1}
(W)     cbit (16|M0)             r68.0<1>:ud   r68.0<1;1,0>:ud                       {I@1}
(W)     add (16|M0)              r68.0<1>:d    r68.0<1;1,0>:d    r21.2<0;1,0>:d      {I@1}
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r68.0<1;1,0>:d    r21.1<0;1,0>:d      {I@1}
(W)     mov (1|M0)               r11.3<1>:ud   f1.0<0;1,0>:uw                        {A@1}
(W)     and (1|M0)               r11.3<1>:ud   r11.3<0;1,0>:ud   r11.2<0;1,0>:ud     {I@1}
(W)     or (1|M0)                r11.4<1>:ud   r11.0<0;1,0>:ud   r11.3<0;1,0>:ud     {I@1}
(W)     cbit (1|M0)              r11.5<1>:ud   r11.2<0;1,0>:ud
(W)     add (1|M0)               r21.2<1>:d    r21.2<0;1,0>:d    r11.5<0;1,0>:d      {I@1}
(W)     and (16|M0)              r70.0<1>:ud   r28.0<1;1,0>:ud   r11.4<0;1,0>:ud     {I@3}
(W)     cbit (16|M0)             r70.0<1>:ud   r70.0<1;1,0>:ud                       {I@1}
(W)     add (16|M0)              r70.0<1>:d    r70.0<1;1,0>:d    r21.0<0;1,0>:d      {I@1}
(W)     cbit (1|M0)              r11.6<1>:ud   r11.4<0;1,0>:ud
(W)     add (1|M0)               r21.0<1>:d    r21.0<0;1,0>:d    r11.6<0;1,0>:d      {I@1}
(W)     cmp (1|M0)    (eq)f1.1   null<1>:ud    r11.4<0;1,0>:ud   0x0:ud
(W&f1.1) jmpi                                  LNEXTGRP
        sync.nop                             null                             {$10.src}
(W)     shl (16|M0)              r68.0<1>:ud   r70.0<1;1,0>:ud   4:w                 {A@1}
(W)     add (16|M0)              r68.0<1>:ud   r68.0<1;1,0>:ud   4:ud                {I@1}
(W)     addc (8|M0)              r70.0<1>:ud   r8.2<0;1,0>:ud    r68.0<1;1,0>:ud     {AccWrEn,I@1}
(W)     mov (8|M0)               r71.0<1>:ud   acc0.0<1;1,0>:ud                      {I@1}
(W)     addc (8|M0)              r122.0<1>:ud  r8.2<0;1,0>:ud    r69.0<1;1,0>:ud     {AccWrEn}
(W)     mov (8|M0)               r123.0<1>:ud  acc0.0<1;1,0>:ud                      {I@1}
(W)     add (8|M0)               r71.0<1>:ud   r71.0<1;1,0>:ud   r8.3<0;1,0>:ud      {I@3}
(W)     add (8|M0)               r123.0<1>:ud  r123.0<1;1,0>:ud  r8.3<0;1,0>:ud      {I@2}
(W)     mov (8|M0)               r108.0<2>:ud  r70.0<1;1,0>:ud
(W)     mov (8|M0)               r108.1<2>:ud  r71.0<1;1,0>:ud                       {I@3}
(W)     mov (8|M0)               r110.0<2>:ud  r122.0<1;1,0>:ud
(W)     mov (8|M0)               r110.1<2>:ud  r123.0<1;1,0>:ud                      {I@3}
(W)     shl (16|M0)              r112.0<1>:ud  r124.0<1;1,0>:ud  2:w                 {I@7}
(W)     add (16|M0)              r114.0<1>:ud  r112.0<1;1,0>:ud  1:ud                {I@1}
(W)     add (16|M0)              r116.0<1>:ud  r112.0<1;1,0>:ud  2:ud                {I@2}
(W)     add (16|M0)              r118.0<1>:ud  r112.0<1;1,0>:ud  3:ud                {I@3}
(W)     mov (1|M0)               f0.0<1>:uw    r11.8<0;1,0>:uw
(W&f0.0) send.ugm (16|M0)        null     r108    r112:8  0x0            0x08003584           {A@1,$10} // store.ugm.d32x4.a64

LNEXTGRP:
(W)     add (1|M0)               r10.7<1>:ud   r10.7<0;1,0>:ud   1:ud                {A@1}
(W)     cmp (1|M0)    (lt)f0.0   null<1>:d     r10.7<0;1,0>:d    r12.5<0;1,0>:d      {I@1}
(W&f0.0) jmpi                                  LGRP
(W)     add (1|M0)               r10.6<1>:ud   r10.6<0;1,0>:ud   1:ud                {A@1}
(W)     cmp (1|M0)    (lt)f0.0   null<1>:ud    r10.6<0;1,0>:ud   r9.6<0;1,0>:ud      {I@1}
(W&f0.0) jmpi                                  LWIN
(W)     cmp (1|M0)    (ne)f0.0   null<1>:ud    r10.5<0;1,0>:ud   0x0:ud
(W&f0.0) jmpi                                  LTAIL

// ---- the thread's 16 counts: the lanes of each count register summed ----
(W)     add (8|M0)               r108.0<1>:d   r76.0<1;1,0>:d    r77.0<1;1,0>:d      {A@1}
(W)     add (8|M0)               r109.0<1>:d   r78.0<1;1,0>:d    r79.0<1;1,0>:d
(W)     add (8|M0)               r110.0<1>:d   r80.0<1;1,0>:d    r81.0<1;1,0>:d
(W)     add (8|M0)               r111.0<1>:d   r82.0<1;1,0>:d    r83.0<1;1,0>:d
(W)     add (8|M0)               r112.0<1>:d   r84.0<1;1,0>:d    r85.0<1;1,0>:d
(W)     add (8|M0)               r113.0<1>:d   r86.0<1;1,0>:d    r87.0<1;1,0>:d
(W)     add (8|M0)               r114.0<1>:d   r88.0<1;1,0>:d    r89.0<1;1,0>:d
(W)     add (8|M0)               r115.0<1>:d   r90.0<1;1,0>:d    r91.0<1;1,0>:d
(W)     add (8|M0)               r116.0<1>:d   r92.0<1;1,0>:d    r93.0<1;1,0>:d
(W)     add (8|M0)               r117.0<1>:d   r94.0<1;1,0>:d    r95.0<1;1,0>:d
(W)     add (8|M0)               r118.0<1>:d   r96.0<1;1,0>:d    r97.0<1;1,0>:d
(W)     add (8|M0)               r119.0<1>:d   r98.0<1;1,0>:d    r99.0<1;1,0>:d
(W)     add (8|M0)               r120.0<1>:d   r100.0<1;1,0>:d   r101.0<1;1,0>:d
(W)     add (8|M0)               r121.0<1>:d   r102.0<1;1,0>:d   r103.0<1;1,0>:d
(W)     add (8|M0)               r122.0<1>:d   r104.0<1;1,0>:d   r105.0<1;1,0>:d
(W)     add (8|M0)               r123.0<1>:d   r106.0<1;1,0>:d   r107.0<1;1,0>:d
(W)     add (4|M0)               r108.0<1>:d   r108.0<1;1,0>:d   r108.4<1;1,0>:d     {I@7}
(W)     add (4|M0)               r109.0<1>:d   r109.0<1;1,0>:d   r109.4<1;1,0>:d     {I@7}
(W)     add (4|M0)               r110.0<1>:d   r110.0<1;1,0>:d   r110.4<1;1,0>:d     {I@7}
(W)     add (4|M0)               r111.0<1>:d   r111.0<1;1,0>:d   r111.4<1;1,0>:d     {I@7}
(W)     add (4|M0)               r112.0<1>:d   r112.0<1;1,0>:d   r112.4<1;1,0>:d     {I@7}
(W)     add (4|M0)               r113.0<1>:d   r113.0<1;1,0>:d   r113.4<1;1,0>:d     {I@7}
(W)     add (4|M0)               r114.0<1>:d   r114.0<1;1,0>:d   r114.4<1;1,0>:d     {I@7}
(W)     add (4|M0)               r115.0<1>:d   r115.0<1;1,0>:d   r115.4<1;1,0>:d     {I@7}
(W)     add (4|M0)               r116.0<1>:d   r116.0<1;1,0>:d   r116.4<1;1,0>:d     {I@7}
(W)     add (4|M0)               r117.0<1>:d   r117.0<1;1,0>:d   r117.4<1;1,0>:d     {I@7}
(W)     add (4|M0)               r118.0<1>:d   r118.0<1;1,0>:d   r118.4<1;1,0>:d     {I@7}
(W)     add (4|M0)               r119.0<1>:d   r119.0<1;1,0>:d   r119.4<1;1,0>:d     {I@7}
(W)     add (4|M0)               r120.0<1>:d   r120.0<1;1,0>:d   r120.4<1;1,0>:d     {I@7}
(W)     add (4|M0)               r121.0<1>:d   r121.0<1;1,0>:d   r121.4<1;1,0>:d     {I@7}
(W)     add (4|M0)               r122.0<1>:d   r122.0<1;1,0>:d   r122.4<1;1,0>:d     {I@7}
(W)     add (4|M0)               r123.0<1>:d   r123.0<1;1,0>:d   r123.4<1;1,0>:d     {I@7}
(W)     add (2|M0)               r108.0<1>:d   r108.0<1;1,0>:d   r108.2<1;1,0>:d     {I@7}
(W)     add (2|M0)               r109.0<1>:d   r109.0<1;1,0>:d   r109.2<1;1,0>:d     {I@7}
(W)     add (2|M0)               r110.0<1>:d   r110.0<1;1,0>:d   r110.2<1;1,0>:d     {I@7}
(W)     add (2|M0)               r111.0<1>:d   r111.0<1;1,0>:d   r111.2<1;1,0>:d     {I@7}
(W)     add (2|M0)               r112.0<1>:d   r112.0<1;1,0>:d   r112.2<1;1,0>:d     {I@7}
(W)     add (2|M0)               r113.0<1>:d   r113.0<1;1,0>:d   r113.2<1;1,0>:d     {I@7}
(W)     add (2|M0)               r114.0<1>:d   r114.0<1;1,0>:d   r114.2<1;1,0>:d     {I@7}
(W)     add (2|M0)               r115.0<1>:d   r115.0<1;1,0>:d   r115.2<1;1,0>:d     {I@7}
(W)     add (2|M0)               r116.0<1>:d   r116.0<1;1,0>:d   r116.2<1;1,0>:d     {I@7}
(W)     add (2|M0)               r117.0<1>:d   r117.0<1;1,0>:d   r117.2<1;1,0>:d     {I@7}
(W)     add (2|M0)               r118.0<1>:d   r118.0<1;1,0>:d   r118.2<1;1,0>:d     {I@7}
(W)     add (2|M0)               r119.0<1>:d   r119.0<1;1,0>:d   r119.2<1;1,0>:d     {I@7}
(W)     add (2|M0)               r120.0<1>:d   r120.0<1;1,0>:d   r120.2<1;1,0>:d     {I@7}
(W)     add (2|M0)               r121.0<1>:d   r121.0<1;1,0>:d   r121.2<1;1,0>:d     {I@7}
(W)     add (2|M0)               r122.0<1>:d   r122.0<1;1,0>:d   r122.2<1;1,0>:d     {I@7}
(W)     add (2|M0)               r123.0<1>:d   r123.0<1;1,0>:d   r123.2<1;1,0>:d     {I@7}
(W)     add (1|M0)               r21.0<1>:d    -r108.0<0;1,0>:d  -r108.1<0;1,0>:d    {I@7}
(W)     add (1|M0)               r21.1<1>:d    -r109.0<0;1,0>:d  -r109.1<0;1,0>:d    {I@7}
(W)     add (1|M0)               r21.2<1>:d    -r110.0<0;1,0>:d  -r110.1<0;1,0>:d    {I@7}
(W)     add (1|M0)               r21.3<1>:d    -r111.0<0;1,0>:d  -r111.1<0;1,0>:d    {I@7}
(W)     add (1|M0)               r21.4<1>:d    -r112.0<0;1,0>:d  -r112.1<0;1,0>:d    {I@7}
(W)     add (1|M0)               r21.5<1>:d    -r113.0<0;1,0>:d  -r113.1<0;1,0>:d    {I@7}
(W)     add (1|M0)               r21.6<1>:d    -r114.0<0;1,0>:d  -r114.1<0;1,0>:d    {I@7}
(W)     add (1|M0)               r21.7<1>:d    -r115.0<0;1,0>:d  -r115.1<0;1,0>:d    {I@7}
(W)     add (1|M0)               r22.0<1>:d    -r116.0<0;1,0>:d  -r116.1<0;1,0>:d    {I@7}
(W)     add (1|M0)               r22.1<1>:d    -r117.0<0;1,0>:d  -r117.1<0;1,0>:d    {I@7}
(W)     add (1|M0)               r22.2<1>:d    -r118.0<0;1,0>:d  -r118.1<0;1,0>:d    {I@7}
(W)     add (1|M0)               r22.3<1>:d    -r119.0<0;1,0>:d  -r119.1<0;1,0>:d    {I@7}
(W)     add (1|M0)               r22.4<1>:d    -r120.0<0;1,0>:d  -r120.1<0;1,0>:d    {I@7}
(W)     add (1|M0)               r22.5<1>:d    -r121.0<0;1,0>:d  -r121.1<0;1,0>:d    {I@7}
(W)     add (1|M0)               r22.6<1>:d    -r122.0<0;1,0>:d  -r122.1<0;1,0>:d    {I@7}
(W)     add (1|M0)               r22.7<1>:d    -r123.0<0;1,0>:d  -r123.1<0;1,0>:d    {I@7}
// Publish them at this pass's buffer (pass & 1), row = thread; barrier; read all 16 rows.
(W)     and (1|M0)               r11.0<1>:ud   r9.7<0;1,0>:ud    0x1:ud              {A@1}
(W)     shl (1|M0)               r11.1<1>:ud   r8.5<0;1,0>:ud    6:w
(W)     shl (1|M0)               r11.0<1>:ud   r11.0<0;1,0>:ud   12:w                {I@2}
(W)     add (1|M0)               r23.0<1>:ud   r11.0<0;1,0>:ud   r11.1<0;1,0>:ud     {I@1}
(W)     send.slm (1|M0)          null     r23     r21:2   0x0            0x0200D504           {A@1,$8} // store.slm.d32x16t.a32
(W)     send.slm (1|M0)          r6       r16     null:0  0x0            0x0210001F           {$9} // fence.slm
(W)     mov (1|M0)               r7.2<1>:f     0.0:f
(W)     mov (2|M0)               r7.10<1>:ub   r16.11<0;1,0>:ub                      {F@1}
(W)     mov (8|M0)               null<1>:ud    r6.0<1;1,0>:ud                        {$9.dst}
(W)     send.gtwy (1|M0)         null     r7      null:0  0x0            0x02000004           {A@2,$12} // signal barrier
(W)     sync.bar                             null
(W)     mov (1|M0)               r108.0<1>:ud  r11.0<0;1,0>:ud
(W)     add (1|M0)               r109.0<1>:ud  r11.0<0;1,0>:ud   256:ud
(W)     add (1|M0)               r110.0<1>:ud  r11.0<0;1,0>:ud   512:ud
(W)     add (1|M0)               r111.0<1>:ud  r11.0<0;1,0>:ud   768:ud
(W)     send.slm (1|M0)          r76      r108    null:0  0x0            0x0280F500           {A@1,$0} // load.slm.d32x64t.a32
(W)     send.slm (1|M0)          r84      r109    null:0  0x0            0x0280F500           {$1}
(W)     send.slm (1|M0)          r92      r110    null:0  0x0            0x0280F500           {$2}
(W)     send.slm (1|M0)          r100     r111    null:0  0x0            0x0280F500           {$3}
        sync.allwr                           ($0,$1,$2,$3)
// Totals over the 16 rows (r76 + 2t, r77 + 2t).
(W)     add3 (8|M0)              r72.0<1>:d    r76.0<1;0>:d      r78.0<1;0>:d      r80.0<1>:d      {A@1}
(W)     add3 (8|M0)              r73.0<1>:d    r77.0<1;0>:d      r79.0<1;0>:d      r81.0<1>:d
(W)     add3 (8|M0)              r72.0<1>:d    r72.0<1;0>:d      r82.0<1;0>:d      r84.0<1>:d      {I@2}
(W)     add3 (8|M0)              r73.0<1>:d    r73.0<1;0>:d      r83.0<1;0>:d      r85.0<1>:d      {I@2}
(W)     add3 (8|M0)              r72.0<1>:d    r72.0<1;0>:d      r86.0<1;0>:d      r88.0<1>:d      {I@2}
(W)     add3 (8|M0)              r73.0<1>:d    r73.0<1;0>:d      r87.0<1;0>:d      r89.0<1>:d      {I@2}
(W)     add3 (8|M0)              r72.0<1>:d    r72.0<1;0>:d      r90.0<1;0>:d      r92.0<1>:d      {I@2}
(W)     add3 (8|M0)              r73.0<1>:d    r73.0<1;0>:d      r91.0<1;0>:d      r93.0<1>:d      {I@2}
(W)     add3 (8|M0)              r72.0<1>:d    r72.0<1;0>:d      r94.0<1;0>:d      r96.0<1>:d      {I@2}
(W)     add3 (8|M0)              r73.0<1>:d    r73.0<1;0>:d      r95.0<1;0>:d      r97.0<1>:d      {I@2}
(W)     add3 (8|M0)              r72.0<1>:d    r72.0<1;0>:d      r98.0<1;0>:d      r100.0<1>:d     {I@2}
(W)     add3 (8|M0)              r73.0<1>:d    r73.0<1;0>:d      r99.0<1;0>:d      r101.0<1>:d     {I@2}
(W)     add3 (8|M0)              r72.0<1>:d    r72.0<1;0>:d      r102.0<1;0>:d     r104.0<1>:d     {I@2}
(W)     add3 (8|M0)              r73.0<1>:d    r73.0<1;0>:d      r103.0<1;0>:d     r105.0<1>:d     {I@2}
(W)     add (8|M0)               r72.0<1>:d    r72.0<1;1,0>:d    r106.0<1;1,0>:d     {I@2}
(W)     add (8|M0)               r73.0<1>:d    r73.0<1;1,0>:d    r107.0<1;1,0>:d     {I@2}
// Totals of the threads before this one.
// The matrix is not read again this pass: clear the rows of this and the later threads (r30: -1 per earlier
// thread, 0 otherwise), then add all 16.
(W)     add (16|M0)              r30.0<1>:d    r14.0<1;1,0>:d    -r8.5<0;1,0>:d      {A@1}
(W)     asr (16|M0)              r30.0<1>:d    r30.0<1;1,0>:d    31:w                {I@1}
(W)     and (16|M0)              r76.0<1>:d    r76.0<1;1,0>:d    r30.0<0;1,0>:d      {I@1}
(W)     and (16|M0)              r78.0<1>:d    r78.0<1;1,0>:d    r30.1<0;1,0>:d
(W)     and (16|M0)              r80.0<1>:d    r80.0<1;1,0>:d    r30.2<0;1,0>:d
(W)     and (16|M0)              r82.0<1>:d    r82.0<1;1,0>:d    r30.3<0;1,0>:d
(W)     and (16|M0)              r84.0<1>:d    r84.0<1;1,0>:d    r30.4<0;1,0>:d
(W)     and (16|M0)              r86.0<1>:d    r86.0<1;1,0>:d    r30.5<0;1,0>:d
(W)     and (16|M0)              r88.0<1>:d    r88.0<1;1,0>:d    r30.6<0;1,0>:d
(W)     and (16|M0)              r90.0<1>:d    r90.0<1;1,0>:d    r30.7<0;1,0>:d
(W)     and (16|M0)              r92.0<1>:d    r92.0<1;1,0>:d    r31.0<0;1,0>:d
(W)     and (16|M0)              r94.0<1>:d    r94.0<1;1,0>:d    r31.1<0;1,0>:d
(W)     and (16|M0)              r96.0<1>:d    r96.0<1;1,0>:d    r31.2<0;1,0>:d
(W)     and (16|M0)              r98.0<1>:d    r98.0<1;1,0>:d    r31.3<0;1,0>:d
(W)     and (16|M0)              r100.0<1>:d   r100.0<1;1,0>:d   r31.4<0;1,0>:d
(W)     and (16|M0)              r102.0<1>:d   r102.0<1;1,0>:d   r31.5<0;1,0>:d
(W)     and (16|M0)              r104.0<1>:d   r104.0<1;1,0>:d   r31.6<0;1,0>:d
(W)     and (16|M0)              r106.0<1>:d   r106.0<1;1,0>:d   r31.7<0;1,0>:d
(W)     add3 (8|M0)              r74.0<1>:d    r76.0<1;0>:d      r78.0<1;0>:d      r80.0<1>:d      {A@1}
(W)     add3 (8|M0)              r75.0<1>:d    r77.0<1;0>:d      r79.0<1;0>:d      r81.0<1>:d
(W)     add3 (8|M0)              r74.0<1>:d    r74.0<1;0>:d      r82.0<1;0>:d      r84.0<1>:d      {I@2}
(W)     add3 (8|M0)              r75.0<1>:d    r75.0<1;0>:d      r83.0<1;0>:d      r85.0<1>:d      {I@2}
(W)     add3 (8|M0)              r74.0<1>:d    r74.0<1;0>:d      r86.0<1;0>:d      r88.0<1>:d      {I@2}
(W)     add3 (8|M0)              r75.0<1>:d    r75.0<1;0>:d      r87.0<1;0>:d      r89.0<1>:d      {I@2}
(W)     add3 (8|M0)              r74.0<1>:d    r74.0<1;0>:d      r90.0<1;0>:d      r92.0<1>:d      {I@2}
(W)     add3 (8|M0)              r75.0<1>:d    r75.0<1;0>:d      r91.0<1;0>:d      r93.0<1>:d      {I@2}
(W)     add3 (8|M0)              r74.0<1>:d    r74.0<1;0>:d      r94.0<1;0>:d      r96.0<1>:d      {I@2}
(W)     add3 (8|M0)              r75.0<1>:d    r75.0<1;0>:d      r95.0<1;0>:d      r97.0<1>:d      {I@2}
(W)     add3 (8|M0)              r74.0<1>:d    r74.0<1;0>:d      r98.0<1;0>:d      r100.0<1>:d     {I@2}
(W)     add3 (8|M0)              r75.0<1>:d    r75.0<1;0>:d      r99.0<1;0>:d      r101.0<1>:d     {I@2}
(W)     add3 (8|M0)              r74.0<1>:d    r74.0<1;0>:d      r102.0<1;0>:d     r104.0<1>:d     {I@2}
(W)     add3 (8|M0)              r75.0<1>:d    r75.0<1;0>:d      r103.0<1;0>:d     r105.0<1>:d     {I@2}
(W)     add (8|M0)               r74.0<1>:d    r74.0<1;1,0>:d    r106.0<1;1,0>:d     {I@2}
(W)     add (8|M0)               r75.0<1>:d    r75.0<1;1,0>:d    r107.0<1;1,0>:d     {I@2}
// Rows 16-31.
(W)     add (1|M0)               r108.0<1>:ud  r11.0<0;1,0>:ud   1024:ud             {A@1}
(W)     add (1|M0)               r109.0<1>:ud  r11.0<0;1,0>:ud   1280:ud
(W)     add (1|M0)               r110.0<1>:ud  r11.0<0;1,0>:ud   1536:ud
(W)     add (1|M0)               r111.0<1>:ud  r11.0<0;1,0>:ud   1792:ud
(W)     send.slm (1|M0)          r76      r108    null:0  0x0            0x0280F500           {A@1,$0} // load.slm.d32x64t.a32
(W)     send.slm (1|M0)          r84      r109    null:0  0x0            0x0280F500           {$1}
(W)     send.slm (1|M0)          r92      r110    null:0  0x0            0x0280F500           {$2}
(W)     send.slm (1|M0)          r100     r111    null:0  0x0            0x0280F500           {$3}
        sync.allwr                           ($0,$1,$2,$3)
(W)     add3 (8|M0)              r72.0<1>:d    r72.0<1;0>:d      r76.0<1;0>:d      r78.0<1>:d      {A@1}
(W)     add3 (8|M0)              r73.0<1>:d    r73.0<1;0>:d      r77.0<1;0>:d      r79.0<1>:d      {A@1}
(W)     add3 (8|M0)              r72.0<1>:d    r72.0<1;0>:d      r80.0<1;0>:d      r82.0<1>:d      {I@2}
(W)     add3 (8|M0)              r73.0<1>:d    r73.0<1;0>:d      r81.0<1;0>:d      r83.0<1>:d      {I@2}
(W)     add3 (8|M0)              r72.0<1>:d    r72.0<1;0>:d      r84.0<1;0>:d      r86.0<1>:d      {I@2}
(W)     add3 (8|M0)              r73.0<1>:d    r73.0<1;0>:d      r85.0<1;0>:d      r87.0<1>:d      {I@2}
(W)     add3 (8|M0)              r72.0<1>:d    r72.0<1;0>:d      r88.0<1;0>:d      r90.0<1>:d      {I@2}
(W)     add3 (8|M0)              r73.0<1>:d    r73.0<1;0>:d      r89.0<1;0>:d      r91.0<1>:d      {I@2}
(W)     add3 (8|M0)              r72.0<1>:d    r72.0<1;0>:d      r92.0<1;0>:d      r94.0<1>:d      {I@2}
(W)     add3 (8|M0)              r73.0<1>:d    r73.0<1;0>:d      r93.0<1;0>:d      r95.0<1>:d      {I@2}
(W)     add3 (8|M0)              r72.0<1>:d    r72.0<1;0>:d      r96.0<1;0>:d      r98.0<1>:d      {I@2}
(W)     add3 (8|M0)              r73.0<1>:d    r73.0<1;0>:d      r97.0<1;0>:d      r99.0<1>:d      {I@2}
(W)     add3 (8|M0)              r72.0<1>:d    r72.0<1;0>:d      r100.0<1;0>:d     r102.0<1>:d     {I@2}
(W)     add3 (8|M0)              r73.0<1>:d    r73.0<1;0>:d      r101.0<1;0>:d     r103.0<1>:d     {I@2}
(W)     add3 (8|M0)              r72.0<1>:d    r72.0<1;0>:d      r104.0<1;0>:d     r106.0<1>:d     {I@2}
(W)     add3 (8|M0)              r73.0<1>:d    r73.0<1;0>:d      r105.0<1;0>:d     r107.0<1>:d     {I@2}
(W)     add (16|M0)              r30.0<1>:d    r14.0<1;1,0>:d    -r8.5<0;1,0>:d      {A@1}
(W)     add (16|M0)              r30.0<1>:d    r30.0<1;1,0>:d    16:d                {I@1}
(W)     asr (16|M0)              r30.0<1>:d    r30.0<1;1,0>:d    31:w                {I@1}
(W)     and (16|M0)              r76.0<1>:d    r76.0<1;1,0>:d    r30.0<0;1,0>:d      {I@1}
(W)     and (16|M0)              r78.0<1>:d    r78.0<1;1,0>:d    r30.1<0;1,0>:d
(W)     and (16|M0)              r80.0<1>:d    r80.0<1;1,0>:d    r30.2<0;1,0>:d
(W)     and (16|M0)              r82.0<1>:d    r82.0<1;1,0>:d    r30.3<0;1,0>:d
(W)     and (16|M0)              r84.0<1>:d    r84.0<1;1,0>:d    r30.4<0;1,0>:d
(W)     and (16|M0)              r86.0<1>:d    r86.0<1;1,0>:d    r30.5<0;1,0>:d
(W)     and (16|M0)              r88.0<1>:d    r88.0<1;1,0>:d    r30.6<0;1,0>:d
(W)     and (16|M0)              r90.0<1>:d    r90.0<1;1,0>:d    r30.7<0;1,0>:d
(W)     and (16|M0)              r92.0<1>:d    r92.0<1;1,0>:d    r31.0<0;1,0>:d
(W)     and (16|M0)              r94.0<1>:d    r94.0<1;1,0>:d    r31.1<0;1,0>:d
(W)     and (16|M0)              r96.0<1>:d    r96.0<1;1,0>:d    r31.2<0;1,0>:d
(W)     and (16|M0)              r98.0<1>:d    r98.0<1;1,0>:d    r31.3<0;1,0>:d
(W)     and (16|M0)              r100.0<1>:d   r100.0<1;1,0>:d   r31.4<0;1,0>:d
(W)     and (16|M0)              r102.0<1>:d   r102.0<1;1,0>:d   r31.5<0;1,0>:d
(W)     and (16|M0)              r104.0<1>:d   r104.0<1;1,0>:d   r31.6<0;1,0>:d
(W)     and (16|M0)              r106.0<1>:d   r106.0<1;1,0>:d   r31.7<0;1,0>:d
(W)     add3 (8|M0)              r74.0<1>:d    r74.0<1;0>:d      r76.0<1;0>:d      r78.0<1>:d      {A@1}
(W)     add3 (8|M0)              r75.0<1>:d    r75.0<1;0>:d      r77.0<1;0>:d      r79.0<1>:d      {A@1}
(W)     add3 (8|M0)              r74.0<1>:d    r74.0<1;0>:d      r80.0<1;0>:d      r82.0<1>:d      {I@2}
(W)     add3 (8|M0)              r75.0<1>:d    r75.0<1;0>:d      r81.0<1;0>:d      r83.0<1>:d      {I@2}
(W)     add3 (8|M0)              r74.0<1>:d    r74.0<1;0>:d      r84.0<1;0>:d      r86.0<1>:d      {I@2}
(W)     add3 (8|M0)              r75.0<1>:d    r75.0<1;0>:d      r85.0<1;0>:d      r87.0<1>:d      {I@2}
(W)     add3 (8|M0)              r74.0<1>:d    r74.0<1;0>:d      r88.0<1;0>:d      r90.0<1>:d      {I@2}
(W)     add3 (8|M0)              r75.0<1>:d    r75.0<1;0>:d      r89.0<1;0>:d      r91.0<1>:d      {I@2}
(W)     add3 (8|M0)              r74.0<1>:d    r74.0<1;0>:d      r92.0<1;0>:d      r94.0<1>:d      {I@2}
(W)     add3 (8|M0)              r75.0<1>:d    r75.0<1;0>:d      r93.0<1;0>:d      r95.0<1>:d      {I@2}
(W)     add3 (8|M0)              r74.0<1>:d    r74.0<1;0>:d      r96.0<1;0>:d      r98.0<1>:d      {I@2}
(W)     add3 (8|M0)              r75.0<1>:d    r75.0<1;0>:d      r97.0<1;0>:d      r99.0<1>:d      {I@2}
(W)     add3 (8|M0)              r74.0<1>:d    r74.0<1;0>:d      r100.0<1;0>:d     r102.0<1>:d     {I@2}
(W)     add3 (8|M0)              r75.0<1>:d    r75.0<1;0>:d      r101.0<1;0>:d     r103.0<1>:d     {I@2}
(W)     add3 (8|M0)              r74.0<1>:d    r74.0<1;0>:d      r104.0<1;0>:d     r106.0<1>:d     {I@2}
(W)     add3 (8|M0)              r75.0<1>:d    r75.0<1;0>:d      r105.0<1;0>:d     r107.0<1>:d     {I@2}
// Rows 32-47.
(W)     add (1|M0)               r108.0<1>:ud  r11.0<0;1,0>:ud   2048:ud             {A@1}
(W)     add (1|M0)               r109.0<1>:ud  r11.0<0;1,0>:ud   2304:ud
(W)     add (1|M0)               r110.0<1>:ud  r11.0<0;1,0>:ud   2560:ud
(W)     add (1|M0)               r111.0<1>:ud  r11.0<0;1,0>:ud   2816:ud
(W)     send.slm (1|M0)          r76      r108    null:0  0x0            0x0280F500           {A@1,$0} // load.slm.d32x64t.a32
(W)     send.slm (1|M0)          r84      r109    null:0  0x0            0x0280F500           {$1}
(W)     send.slm (1|M0)          r92      r110    null:0  0x0            0x0280F500           {$2}
(W)     send.slm (1|M0)          r100     r111    null:0  0x0            0x0280F500           {$3}
        sync.allwr                           ($0,$1,$2,$3)
(W)     add3 (8|M0)              r72.0<1>:d    r72.0<1;0>:d      r76.0<1;0>:d      r78.0<1>:d      {A@1}
(W)     add3 (8|M0)              r73.0<1>:d    r73.0<1;0>:d      r77.0<1;0>:d      r79.0<1>:d      {A@1}
(W)     add3 (8|M0)              r72.0<1>:d    r72.0<1;0>:d      r80.0<1;0>:d      r82.0<1>:d      {I@2}
(W)     add3 (8|M0)              r73.0<1>:d    r73.0<1;0>:d      r81.0<1;0>:d      r83.0<1>:d      {I@2}
(W)     add3 (8|M0)              r72.0<1>:d    r72.0<1;0>:d      r84.0<1;0>:d      r86.0<1>:d      {I@2}
(W)     add3 (8|M0)              r73.0<1>:d    r73.0<1;0>:d      r85.0<1;0>:d      r87.0<1>:d      {I@2}
(W)     add3 (8|M0)              r72.0<1>:d    r72.0<1;0>:d      r88.0<1;0>:d      r90.0<1>:d      {I@2}
(W)     add3 (8|M0)              r73.0<1>:d    r73.0<1;0>:d      r89.0<1;0>:d      r91.0<1>:d      {I@2}
(W)     add3 (8|M0)              r72.0<1>:d    r72.0<1;0>:d      r92.0<1;0>:d      r94.0<1>:d      {I@2}
(W)     add3 (8|M0)              r73.0<1>:d    r73.0<1;0>:d      r93.0<1;0>:d      r95.0<1>:d      {I@2}
(W)     add3 (8|M0)              r72.0<1>:d    r72.0<1;0>:d      r96.0<1;0>:d      r98.0<1>:d      {I@2}
(W)     add3 (8|M0)              r73.0<1>:d    r73.0<1;0>:d      r97.0<1;0>:d      r99.0<1>:d      {I@2}
(W)     add3 (8|M0)              r72.0<1>:d    r72.0<1;0>:d      r100.0<1;0>:d     r102.0<1>:d     {I@2}
(W)     add3 (8|M0)              r73.0<1>:d    r73.0<1;0>:d      r101.0<1;0>:d     r103.0<1>:d     {I@2}
(W)     add3 (8|M0)              r72.0<1>:d    r72.0<1;0>:d      r104.0<1;0>:d     r106.0<1>:d     {I@2}
(W)     add3 (8|M0)              r73.0<1>:d    r73.0<1;0>:d      r105.0<1;0>:d     r107.0<1>:d     {I@2}
(W)     add (16|M0)              r30.0<1>:d    r14.0<1;1,0>:d    -r8.5<0;1,0>:d      {A@1}
(W)     add (16|M0)              r30.0<1>:d    r30.0<1;1,0>:d    32:d                {I@1}
(W)     asr (16|M0)              r30.0<1>:d    r30.0<1;1,0>:d    31:w                {I@1}
(W)     and (16|M0)              r76.0<1>:d    r76.0<1;1,0>:d    r30.0<0;1,0>:d      {I@1}
(W)     and (16|M0)              r78.0<1>:d    r78.0<1;1,0>:d    r30.1<0;1,0>:d
(W)     and (16|M0)              r80.0<1>:d    r80.0<1;1,0>:d    r30.2<0;1,0>:d
(W)     and (16|M0)              r82.0<1>:d    r82.0<1;1,0>:d    r30.3<0;1,0>:d
(W)     and (16|M0)              r84.0<1>:d    r84.0<1;1,0>:d    r30.4<0;1,0>:d
(W)     and (16|M0)              r86.0<1>:d    r86.0<1;1,0>:d    r30.5<0;1,0>:d
(W)     and (16|M0)              r88.0<1>:d    r88.0<1;1,0>:d    r30.6<0;1,0>:d
(W)     and (16|M0)              r90.0<1>:d    r90.0<1;1,0>:d    r30.7<0;1,0>:d
(W)     and (16|M0)              r92.0<1>:d    r92.0<1;1,0>:d    r31.0<0;1,0>:d
(W)     and (16|M0)              r94.0<1>:d    r94.0<1;1,0>:d    r31.1<0;1,0>:d
(W)     and (16|M0)              r96.0<1>:d    r96.0<1;1,0>:d    r31.2<0;1,0>:d
(W)     and (16|M0)              r98.0<1>:d    r98.0<1;1,0>:d    r31.3<0;1,0>:d
(W)     and (16|M0)              r100.0<1>:d   r100.0<1;1,0>:d   r31.4<0;1,0>:d
(W)     and (16|M0)              r102.0<1>:d   r102.0<1;1,0>:d   r31.5<0;1,0>:d
(W)     and (16|M0)              r104.0<1>:d   r104.0<1;1,0>:d   r31.6<0;1,0>:d
(W)     and (16|M0)              r106.0<1>:d   r106.0<1;1,0>:d   r31.7<0;1,0>:d
(W)     add3 (8|M0)              r74.0<1>:d    r74.0<1;0>:d      r76.0<1;0>:d      r78.0<1>:d      {A@1}
(W)     add3 (8|M0)              r75.0<1>:d    r75.0<1;0>:d      r77.0<1;0>:d      r79.0<1>:d      {A@1}
(W)     add3 (8|M0)              r74.0<1>:d    r74.0<1;0>:d      r80.0<1;0>:d      r82.0<1>:d      {I@2}
(W)     add3 (8|M0)              r75.0<1>:d    r75.0<1;0>:d      r81.0<1;0>:d      r83.0<1>:d      {I@2}
(W)     add3 (8|M0)              r74.0<1>:d    r74.0<1;0>:d      r84.0<1;0>:d      r86.0<1>:d      {I@2}
(W)     add3 (8|M0)              r75.0<1>:d    r75.0<1;0>:d      r85.0<1;0>:d      r87.0<1>:d      {I@2}
(W)     add3 (8|M0)              r74.0<1>:d    r74.0<1;0>:d      r88.0<1;0>:d      r90.0<1>:d      {I@2}
(W)     add3 (8|M0)              r75.0<1>:d    r75.0<1;0>:d      r89.0<1;0>:d      r91.0<1>:d      {I@2}
(W)     add3 (8|M0)              r74.0<1>:d    r74.0<1;0>:d      r92.0<1;0>:d      r94.0<1>:d      {I@2}
(W)     add3 (8|M0)              r75.0<1>:d    r75.0<1;0>:d      r93.0<1;0>:d      r95.0<1>:d      {I@2}
(W)     add3 (8|M0)              r74.0<1>:d    r74.0<1;0>:d      r96.0<1;0>:d      r98.0<1>:d      {I@2}
(W)     add3 (8|M0)              r75.0<1>:d    r75.0<1;0>:d      r97.0<1;0>:d      r99.0<1>:d      {I@2}
(W)     add3 (8|M0)              r74.0<1>:d    r74.0<1;0>:d      r100.0<1;0>:d     r102.0<1>:d     {I@2}
(W)     add3 (8|M0)              r75.0<1>:d    r75.0<1;0>:d      r101.0<1;0>:d     r103.0<1>:d     {I@2}
(W)     add3 (8|M0)              r74.0<1>:d    r74.0<1;0>:d      r104.0<1;0>:d     r106.0<1>:d     {I@2}
(W)     add3 (8|M0)              r75.0<1>:d    r75.0<1;0>:d      r105.0<1;0>:d     r107.0<1>:d     {I@2}
// Rows 48-63.
(W)     add (1|M0)               r108.0<1>:ud  r11.0<0;1,0>:ud   3072:ud             {A@1}
(W)     add (1|M0)               r109.0<1>:ud  r11.0<0;1,0>:ud   3328:ud
(W)     add (1|M0)               r110.0<1>:ud  r11.0<0;1,0>:ud   3584:ud
(W)     add (1|M0)               r111.0<1>:ud  r11.0<0;1,0>:ud   3840:ud
(W)     send.slm (1|M0)          r76      r108    null:0  0x0            0x0280F500           {A@1,$0} // load.slm.d32x64t.a32
(W)     send.slm (1|M0)          r84      r109    null:0  0x0            0x0280F500           {$1}
(W)     send.slm (1|M0)          r92      r110    null:0  0x0            0x0280F500           {$2}
(W)     send.slm (1|M0)          r100     r111    null:0  0x0            0x0280F500           {$3}
        sync.allwr                           ($0,$1,$2,$3)
(W)     add3 (8|M0)              r72.0<1>:d    r72.0<1;0>:d      r76.0<1;0>:d      r78.0<1>:d      {A@1}
(W)     add3 (8|M0)              r73.0<1>:d    r73.0<1;0>:d      r77.0<1;0>:d      r79.0<1>:d      {A@1}
(W)     add3 (8|M0)              r72.0<1>:d    r72.0<1;0>:d      r80.0<1;0>:d      r82.0<1>:d      {I@2}
(W)     add3 (8|M0)              r73.0<1>:d    r73.0<1;0>:d      r81.0<1;0>:d      r83.0<1>:d      {I@2}
(W)     add3 (8|M0)              r72.0<1>:d    r72.0<1;0>:d      r84.0<1;0>:d      r86.0<1>:d      {I@2}
(W)     add3 (8|M0)              r73.0<1>:d    r73.0<1;0>:d      r85.0<1;0>:d      r87.0<1>:d      {I@2}
(W)     add3 (8|M0)              r72.0<1>:d    r72.0<1;0>:d      r88.0<1;0>:d      r90.0<1>:d      {I@2}
(W)     add3 (8|M0)              r73.0<1>:d    r73.0<1;0>:d      r89.0<1;0>:d      r91.0<1>:d      {I@2}
(W)     add3 (8|M0)              r72.0<1>:d    r72.0<1;0>:d      r92.0<1;0>:d      r94.0<1>:d      {I@2}
(W)     add3 (8|M0)              r73.0<1>:d    r73.0<1;0>:d      r93.0<1;0>:d      r95.0<1>:d      {I@2}
(W)     add3 (8|M0)              r72.0<1>:d    r72.0<1;0>:d      r96.0<1;0>:d      r98.0<1>:d      {I@2}
(W)     add3 (8|M0)              r73.0<1>:d    r73.0<1;0>:d      r97.0<1;0>:d      r99.0<1>:d      {I@2}
(W)     add3 (8|M0)              r72.0<1>:d    r72.0<1;0>:d      r100.0<1;0>:d     r102.0<1>:d     {I@2}
(W)     add3 (8|M0)              r73.0<1>:d    r73.0<1;0>:d      r101.0<1;0>:d     r103.0<1>:d     {I@2}
(W)     add3 (8|M0)              r72.0<1>:d    r72.0<1;0>:d      r104.0<1;0>:d     r106.0<1>:d     {I@2}
(W)     add3 (8|M0)              r73.0<1>:d    r73.0<1;0>:d      r105.0<1;0>:d     r107.0<1>:d     {I@2}
(W)     add (16|M0)              r30.0<1>:d    r14.0<1;1,0>:d    -r8.5<0;1,0>:d      {A@1}
(W)     add (16|M0)              r30.0<1>:d    r30.0<1;1,0>:d    48:d                {I@1}
(W)     asr (16|M0)              r30.0<1>:d    r30.0<1;1,0>:d    31:w                {I@1}
(W)     and (16|M0)              r76.0<1>:d    r76.0<1;1,0>:d    r30.0<0;1,0>:d      {I@1}
(W)     and (16|M0)              r78.0<1>:d    r78.0<1;1,0>:d    r30.1<0;1,0>:d
(W)     and (16|M0)              r80.0<1>:d    r80.0<1;1,0>:d    r30.2<0;1,0>:d
(W)     and (16|M0)              r82.0<1>:d    r82.0<1;1,0>:d    r30.3<0;1,0>:d
(W)     and (16|M0)              r84.0<1>:d    r84.0<1;1,0>:d    r30.4<0;1,0>:d
(W)     and (16|M0)              r86.0<1>:d    r86.0<1;1,0>:d    r30.5<0;1,0>:d
(W)     and (16|M0)              r88.0<1>:d    r88.0<1;1,0>:d    r30.6<0;1,0>:d
(W)     and (16|M0)              r90.0<1>:d    r90.0<1;1,0>:d    r30.7<0;1,0>:d
(W)     and (16|M0)              r92.0<1>:d    r92.0<1;1,0>:d    r31.0<0;1,0>:d
(W)     and (16|M0)              r94.0<1>:d    r94.0<1;1,0>:d    r31.1<0;1,0>:d
(W)     and (16|M0)              r96.0<1>:d    r96.0<1;1,0>:d    r31.2<0;1,0>:d
(W)     and (16|M0)              r98.0<1>:d    r98.0<1;1,0>:d    r31.3<0;1,0>:d
(W)     and (16|M0)              r100.0<1>:d   r100.0<1;1,0>:d   r31.4<0;1,0>:d
(W)     and (16|M0)              r102.0<1>:d   r102.0<1;1,0>:d   r31.5<0;1,0>:d
(W)     and (16|M0)              r104.0<1>:d   r104.0<1;1,0>:d   r31.6<0;1,0>:d
(W)     and (16|M0)              r106.0<1>:d   r106.0<1;1,0>:d   r31.7<0;1,0>:d
(W)     add3 (8|M0)              r74.0<1>:d    r74.0<1;0>:d      r76.0<1;0>:d      r78.0<1>:d      {A@1}
(W)     add3 (8|M0)              r75.0<1>:d    r75.0<1;0>:d      r77.0<1;0>:d      r79.0<1>:d      {A@1}
(W)     add3 (8|M0)              r74.0<1>:d    r74.0<1;0>:d      r80.0<1;0>:d      r82.0<1>:d      {I@2}
(W)     add3 (8|M0)              r75.0<1>:d    r75.0<1;0>:d      r81.0<1;0>:d      r83.0<1>:d      {I@2}
(W)     add3 (8|M0)              r74.0<1>:d    r74.0<1;0>:d      r84.0<1;0>:d      r86.0<1>:d      {I@2}
(W)     add3 (8|M0)              r75.0<1>:d    r75.0<1;0>:d      r85.0<1;0>:d      r87.0<1>:d      {I@2}
(W)     add3 (8|M0)              r74.0<1>:d    r74.0<1;0>:d      r88.0<1;0>:d      r90.0<1>:d      {I@2}
(W)     add3 (8|M0)              r75.0<1>:d    r75.0<1;0>:d      r89.0<1;0>:d      r91.0<1>:d      {I@2}
(W)     add3 (8|M0)              r74.0<1>:d    r74.0<1;0>:d      r92.0<1;0>:d      r94.0<1>:d      {I@2}
(W)     add3 (8|M0)              r75.0<1>:d    r75.0<1;0>:d      r93.0<1;0>:d      r95.0<1>:d      {I@2}
(W)     add3 (8|M0)              r74.0<1>:d    r74.0<1;0>:d      r96.0<1;0>:d      r98.0<1>:d      {I@2}
(W)     add3 (8|M0)              r75.0<1>:d    r75.0<1;0>:d      r97.0<1;0>:d      r99.0<1>:d      {I@2}
(W)     add3 (8|M0)              r74.0<1>:d    r74.0<1;0>:d      r100.0<1;0>:d     r102.0<1>:d     {I@2}
(W)     add3 (8|M0)              r75.0<1>:d    r75.0<1;0>:d      r101.0<1;0>:d     r103.0<1>:d     {I@2}
(W)     add3 (8|M0)              r74.0<1>:d    r74.0<1;0>:d      r104.0<1;0>:d     r106.0<1>:d     {I@2}
(W)     add3 (8|M0)              r75.0<1>:d    r75.0<1;0>:d      r105.0<1;0>:d     r107.0<1>:d     {I@2}
LSEARCH:
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r72.0<1;1,0>:d    r4.6<0;1,0>:d       {A@1}
(W)     cmp (16|M0)   (ge)f0.1   null<1>:d     r72.0<1;1,0>:d    r4.6<0;1,0>:d
(W)     mov (1|M0)               r11.0<1>:ud   f0.0<0;1,0>:uw                        {A@1}
(W)     mov (1|M0)               r11.1<1>:ud   f0.1<0;1,0>:uw
(W)     cmp (1|M0)    (eq)f1.0   null<1>:ud    r11.0<0;1,0>:ud   0x0:ud              {I@2}
(W&~f1.0) jmpi                                 LEXACT
// lo = the last threshold with more than blocks keys, hi = the next one.
(W)     cbit (1|M0)              r11.2<1>:ud   r11.1<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r11.2<1>:d    r11.2<0;1,0>:d    -1:d                {I@1}
(W)     shl (1|M0)               r11.3<1>:ud   r11.2<0;1,0>:ud   2:w                 {I@1}
(W)     add (1|M0)               a0.0<1>:uw    r11.6<0;1,0>:uw   0x220:uw            {I@1}
(W)     add (1|M0)               a0.1<1>:uw    r11.6<0;1,0>:uw   0x940:uw
(W)     add (1|M0)               a0.2<1>:uw    r11.6<0;1,0>:uw   0x900:uw
(W)     cmp (1|M0)    (lt)f1.1   null<1>:d     r11.2<0;1,0>:d    15:d
(W)     mov (1|M0)               r10.0<1>:d    r[a0.0,0]<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r10.2<1>:d    r[a0.1,0]<0;1,0>:d
(W&f1.1) mov (1|M0)              r10.1<1>:d    r[a0.0,4]<0;1,0>:d                    {A@1}
(W&f1.1) mov (1|M0)              r10.3<1>:d    r[a0.1,4]<0;1,0>:d
(W&f1.1) mov (1|M0)              r10.4<1>:d    r[a0.2,4]<0;1,0>:d
(W)     add (1|M0)               r12.0<1>:d    r10.1<0;1,0>:d    -r10.0<0;1,0>:d     {A@1}
(W)     cmp (1|M0)    (eq)f0.0   null<1>:ud    r12.0<0;1,0>:ud   0x1:ud              {I@1}
(W&f0.0) mov (1|M0)              r10.5<1>:ud   0x1:ud
(W&f0.0) jmpi                                  LNEXT
// thresholds lo + j * max((hi - lo) / 16, 1)
(W)     shr (1|M0)               r12.1<1>:ud   r12.0<0;1,0>:ud   4:w                 {A@1}
(W)     sel (1|M0)    (ge)f0.1   r12.1<1>:ud   r12.1<0;1,0>:ud   0x1:ud              {I@1}
(W)     mul (16|M0)              r17.0<1>:d    r12.1<0;1,0>:d    r19.0<1;1,0>:w      {I@1}
(W)     add (16|M0)              r17.0<1>:d    r17.0<1;1,0>:d    r10.0<0;1,0>:d      {I@1}
(W)     jmpi                                   LNEXT
// Exactly blocks keys at or above threshold j: lo = hi = it, no ties.
LEXACT:
(W)     fbl (1|M0)               r11.2<1>:ud   r11.0<0;1,0>:ud                       {A@1}
(W)     shl (1|M0)               r11.3<1>:ud   r11.2<0;1,0>:ud   2:w                 {I@1}
(W)     add (1|M0)               a0.0<1>:uw    r11.6<0;1,0>:uw   0x220:uw            {I@1}
(W)     add (1|M0)               a0.1<1>:uw    r11.6<0;1,0>:uw   0x940:uw
(W)     mov (1|M0)               r10.0<1>:d    r[a0.0,0]<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r10.1<1>:d    r[a0.0,0]<0;1,0>:d
(W)     mov (1|M0)               r10.2<1>:d    r[a0.1,0]<0;1,0>:d
(W)     mov (1|M0)               r10.3<1>:d    r[a0.1,0]<0;1,0>:d
(W)     mov (1|M0)               r10.4<1>:d    r4.6<0;1,0>:d
(W)     mov (1|M0)               r10.5<1>:ud   0x1:ud
LNEXT:
(W)     add (1|M0)               r9.7<1>:ud    r9.7<0;1,0>:ud    1:ud                {A@1}
(W)     jmpi                                   LPASS

// ---- thread 0: the unfinished tail and the count ----
LTAIL:
(W)     cmp (1|M0)    (ne)f0.0   null<1>:ud    r8.5<0;1,0>:ud    0x0:ud              {A@1}
(W&f0.0) jmpi                                  LEND
(W)     shl (1|M0)               r12.0<1>:d    r9.1<0;1,0>:d     2:w
(W)     add (1|M0)               r12.1<1>:d    r9.2<0;1,0>:d     -r12.0<0;1,0>:d     {I@1}
(W)     shl (1|M0)               r12.2<1>:d    r4.6<0;1,0>:d     4:w
(W)     add (1|M0)               r12.2<1>:d    r12.2<0;1,0>:d    4:d                 {I@1}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:d     r14.0<1;1,0>:d    r12.1<0;1,0>:d      {A@1}
        sync.nop                             null                             {$10.src}
(W)     add (8|M0)               r112.0<1>:d   r14.0<1;1,0>:d    r12.0<0;1,0>:d      {A@1}
(W)     shl (8|M0)               r70.0<1>:ud   r14.0<1;1,0>:ud   2:w
(W)     add (8|M0)               r70.0<1>:ud   r70.0<1;1,0>:ud   r12.2<0;1,0>:ud     {I@1}
(W)     addc (8|M0)              r68.0<1>:ud   r8.2<0;1,0>:ud    r70.0<1;1,0>:ud     {AccWrEn,I@1}
(W)     mov (8|M0)               r69.0<1>:ud   acc0.0<1;1,0>:ud                      {I@1}
(W)     add (8|M0)               r69.0<1>:ud   r69.0<1;1,0>:ud   r8.3<0;1,0>:ud      {I@1}
(W)     mov (8|M0)               r108.0<2>:ud  r68.0<1;1,0>:ud
(W)     mov (8|M0)               r108.1<2>:ud  r69.0<1;1,0>:ud                       {I@2}
(W&f0.0) send.ugm (8|M0)         null     r108    r112:1  0x0            0x04000584           {A@1,$10} // store.ugm.d32.a64
(W)     shl (1|M0)               r72.0<1>:d    r4.6<0;1,0>:d     2:w                 {A@1}
(W)     add (1|M0)               r72.0<1>:d    r72.0<0;1,0>:d    r12.1<0;1,0>:d      {I@1}
(W)     mov (1|M0)               r13.0<1>:ud   r8.2<0;1,0>:ud
(W)     mov (1|M0)               r13.1<1>:ud   r8.3<0;1,0>:ud
(W)     send.ugm (1|M0)          null     r13     r72:1   0x0            0x02008584           {A@1,$11} // store.ugm.d32x1t.a64
(W)     jmpi                                   LEND

// ---- visible <= blocks: every position 0..position, thread t the lanes t * 16 + 256 i ----
LFULL:
(W)     shl (1|M0)               r12.0<1>:d    r8.5<0;1,0>:d     4:w                 {A@1}
(W)     add (16|M0)              r124.0<1>:d   r14.0<1;1,0>:d    r12.0<0;1,0>:d      {I@1}
LFLOOP:
(W)     cmp (1|M0)    (ge)f1.0   null<1>:d     r124.0<0;1,0>:d   r9.2<0;1,0>:d       {A@1}
(W&f1.0) jmpi                                  LFDONE
        sync.nop                             null                             {$10.src}
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r124.0<1;1,0>:d   r9.2<0;1,0>:d       {A@1}
(W)     shl (16|M0)              r68.0<1>:ud   r124.0<1;1,0>:ud  2:w
(W)     add (16|M0)              r68.0<1>:ud   r68.0<1;1,0>:ud   4:ud                {I@1}
(W)     addc (8|M0)              r70.0<1>:ud   r8.2<0;1,0>:ud    r68.0<1;1,0>:ud     {AccWrEn,I@1}
(W)     mov (8|M0)               r71.0<1>:ud   acc0.0<1;1,0>:ud                      {I@1}
(W)     addc (8|M0)              r122.0<1>:ud  r8.2<0;1,0>:ud    r69.0<1;1,0>:ud     {AccWrEn}
(W)     mov (8|M0)               r123.0<1>:ud  acc0.0<1;1,0>:ud                      {I@1}
(W)     add (8|M0)               r71.0<1>:ud   r71.0<1;1,0>:ud   r8.3<0;1,0>:ud      {I@3}
(W)     add (8|M0)               r123.0<1>:ud  r123.0<1;1,0>:ud  r8.3<0;1,0>:ud      {I@2}
(W)     mov (8|M0)               r108.0<2>:ud  r70.0<1;1,0>:ud
(W)     mov (8|M0)               r108.1<2>:ud  r71.0<1;1,0>:ud                       {I@3}
(W)     mov (8|M0)               r110.0<2>:ud  r122.0<1;1,0>:ud
(W)     mov (8|M0)               r110.1<2>:ud  r123.0<1;1,0>:ud                      {I@3}
(W)     mov (16|M0)              r112.0<1>:d   r124.0<1;1,0>:d
(W&f0.0) send.ugm (16|M0)        null     r108    r112:2  0x0            0x08000584           {A@1,$10} // store.ugm.d32.a64
(W)     add (16|M0)              r124.0<1>:d   r124.0<1;1,0>:d   1024:d              {A@1}
(W)     jmpi                                   LFLOOP
LFDONE:
(W)     cmp (1|M0)    (ne)f0.0   null<1>:ud    r8.5<0;1,0>:ud    0x0:ud              {A@1}
(W&f0.0) jmpi                                  LEND
(W)     mov (1|M0)               r13.0<1>:ud   r8.2<0;1,0>:ud
(W)     mov (1|M0)               r13.1<1>:ud   r8.3<0;1,0>:ud
(W)     mov (1|M0)               r72.0<1>:ud   r9.2<0;1,0>:ud
(W)     send.ugm (1|M0)          null     r13     r72:1   0x0            0x02008584           {A@1,$11} // store.ugm.d32x1t.a64
LEND:
        sync.allrd                           ($10,$11)
(W)     mov (8|M0)               r127.0<1>:ud  r16.0<1;1,0>:ud                       {A@1}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1}
L1:
(W)     mov (16|M0)              null<1>:ud    0x324B7CCF:ud
(W)     mov (16|M0)              null<1>:ud    0xF73F8A53:ud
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
