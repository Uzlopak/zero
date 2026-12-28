L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:ud              {I@2}
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mad (1|M0)               r127.2<1>:ud  r127.2<0;0>:ud    r127.0<0;0>:uw    0x60:uw              {I@1}
(W)     mov (8|M0)               r4.0<1>:ud    r1.0<1;1,0>:ud
(W)     send.dc0 (8|M0)          r1       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:uw              {$0.src}
(W)     send.dc0 (8|M0)          r3       r127    null:0  0x0            0x021842FD           {A@1,$1} // wr:1h+0, rd:1; oword aligned block read x2
        nop
        nop
// expert_plan for layers that share a pool of slots: one group per layer's pass, a work-item per expert.
// state holds the pool's owner by slot, member*256+expert+1 (0 empty, ~0 disabled), then from members*256 on
// each member's 256 scores. Arguments after the inline pointers: r5.0 hit, r5.2 mail, r5.4 layer, r5.5 n,
// r5.6 used, r5.7 capacity (the pool's slots), r6.0 rows, r6.1 member, r6.2 members.
//
// Each thread holds the owners of 8*nreg slots in a row, from slot 8*nreg*thread, in r100 on, and after a miss
// their keys in r64 on: register g lane i is slot base+8g+i. Victims are chosen one a round, the lowest
// (key, slot) of every thread's lowest, so no thread ever scans another's slots.
//
// SLM: 0x000 where[256], 0x400 freq[256], 0x800 each thread's lowest key, 0x880 its slot << 16 | owner,
// 0x1000 rk[256] and then mapped[256], 0x1400 total, sum, off, 0x1420 held[32], 0x1800 the pool's scores.
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                              {$1.src}
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x022843FD           {A@1,$2} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r25.0<1>:ud   r0.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
        mov (8|M0)               r26.0<1>:d    r1.0<1;1,0>:uw                   {A@1}
// $1's words are not used, but r3 is: they must have landed.
        sync.allwr                           ($1,$2)
// r40: .0 thread, .1 nreg = ceil(capacity/256), .2 slots a thread, .3 first slot, .4 capacity, .5 member,
// .6 members, .7 loop counter.
(W)     shr (1|M0)               r40.0<1>:ud   r26.0<0;1,0>:ud   3:ud                {A@1}
(W)     add (1|M0)               r40.1<1>:ud   r5.7<0;1,0>:ud    255:uw              {A@1}
(W)     shr (1|M0)               r40.1<1>:ud   r40.1<0;1,0>:ud   8:ud                {I@1}
(W)     shl (1|M0)               r40.2<1>:ud   r40.1<0;1,0>:ud   3:ud                {I@1}
(W)     mul (1|M0)               r40.3<1>:ud   r40.0<0;1,0>:ud   r40.4<0;1,0>:uw     {A@1}
(W)     mov (1|M0)               r40.4<1>:ud   r5.7<0;1,0>:ud
(W)     mov (1|M0)               r40.5<1>:ud   r6.1<0;1,0>:ud
(W)     mov (1|M0)               r40.6<1>:ud   r6.2<0;1,0>:ud
// The owners, state[base ..]: 64 words a load, at most 160 (20 members of 256 slots over 32 threads).
(W)     shl (1|M0)               r40.7<1>:ud   r40.3<0;1,0>:ud   2:ud                {A@1}
(W)     add (1|M0)               r120.0<1>:ud  r4.2<0;1,0>:ud    r40.7<0;1,0>:ud     {A@1}
(W)     cmp (1|M0)    (lt)f0.0   null<1>:ud    r120.0<0;1,0>:ud  r40.7<0;1,0>:ud     {A@1}
(W)     mov (1|M0)               r120.1<1>:ud  r4.3<0;1,0>:ud
(W&f0.0) add (1|M0)              r120.1<1>:ud  r120.1<0;1,0>:ud  1:ud                {A@1}
(W)     send.ugm (1|M0)          r100     r120    null:0  0x0            0x0280F580           {A@1,$10} // load.ugm.d32x64t.a64
(W)     cmp (1|M0)    (le)f0.0   null<1>:ud    r40.1<0;1,0>:ud   8:ud                {A@1}
(W&f0.0) jmpi                                  OWNERS_DONE
(W)     add (1|M0)               r121.0<1>:ud  r120.0<0;1,0>:ud  256:ud              {A@1}
(W)     cmp (1|M0)    (lt)f0.0   null<1>:ud    r121.0<0;1,0>:ud  256:ud              {A@1}
(W)     mov (1|M0)               r121.1<1>:ud  r120.1<0;1,0>:ud                      {A@1}
(W&f0.0) add (1|M0)              r121.1<1>:ud  r121.1<0;1,0>:ud  1:ud                {A@1}
(W)     send.ugm (1|M0)          r108     r121    null:0  0x0            0x0280F580           {A@1,$11} // load.ugm.d32x64t.a64
(W)     cmp (1|M0)    (le)f0.0   null<1>:ud    r40.1<0;1,0>:ud   16:ud               {A@1}
(W&f0.0) jmpi                                  OWNERS_DONE
(W)     add (1|M0)               r122.0<1>:ud  r120.0<0;1,0>:ud  512:ud              {A@1}
(W)     cmp (1|M0)    (lt)f0.0   null<1>:ud    r122.0<0;1,0>:ud  512:ud              {A@1}
(W)     mov (1|M0)               r122.1<1>:ud  r120.1<0;1,0>:ud                      {A@1}
(W&f0.0) add (1|M0)              r122.1<1>:ud  r122.1<0;1,0>:ud  1:ud                {A@1}
(W)     send.ugm (1|M0)          r116     r122    null:0  0x0            0x0240E580           {A@1,$12} // load.ugm.d32x32t.a64
OWNERS_DONE:
// where[x] = 0 and freq[x]: the counts of a prompt piece (rows = 0), else 0.
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r5.5<0;1,0>:ud    r26.0<1;1,0>:ud     {A@1}
        shl (8|M0)               r28.0<1>:d    r26.0<1;1,0>:d    2:w               {Compacted,A@1}
        mov (8|M0)               r2.0<1>:d     0:w
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:d     r6.0<0;1,0>:d     0:w
        send.slm (8|M0)          null     r28     r2:1    0x0            0x02000504           {A@1,$4} // wr:1+1, rd:0; store.slm.d32.a32
(f1.0)  goto (8|M0)                          INIT_LOAD             INIT_LOAD
L592:
        mov (8|M0)               r29.0<1>:d    0:w
        goto (8|M0)                          INIT_LOAD             INIT_DONE
INIT_LOAD:
        join (8|M0)                          INIT_DONE
L640:
        sync.nop                             null                             {A@1}
        addc (8|M0)              r2.0<1>:ud    r4.0<0;1,0>:ud    r28.0<1;1,0>:ud  {AccWrEn,$4.src}
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {A@1}
        add (8|M0)               r7.1<2>:ud    r3.0<1;1,0>:ud    r4.1<0;1,0>:ud   {A@1}
        mov (8|M0)               r7.0<2>:d     r2.0<1;1,0>:d                    {A@1}
        send.ugm (8|M0)          r29      r7      null:0  0x0            0x04100580           {A@1,$5} // wr:2+0, rd:1; load.ugm.d32.a64
INIT_DONE:
        join (8|M0)                          INIT_END
INIT_END:
        cmp (8|M0)    (eq)f1.0   null<1>:w     r1.0<1;1,0>:w     0:w                {A@1}
        add (8|M0)               r30.0<1>:d    r28.0<1;1,0>:d    268436480:d
        send.slm (8|M0)          null     r30     r29:1   0x0            0x02000504           {A@1,$5} // wr:1+1, rd:0; store.slm.d32.a32
(W)     mov (1|M0)               r39.1<1>:uw   f1.0<0;1,0>:uw                   {A@1}
// The first thread zeroes total, sum, off and held[].
        sync.allrd                           ($4)
(W)     mov (1|M0)               r2.0<1>:ud    0x1400:ud                        {A@1}
(W)     mov (4|M0)               r3.0<1>:ud    0:ud                             {A@1}
(W)     mov (8|M0)               r12.0<1>:ud   0:ud                             {A@1}
(W)     mov (8|M0)               r13.0<1>:ud   0:ud                             {A@1}
(W)     mov (8|M0)               r14.0<1>:ud   0:ud                             {A@1}
(W)     mov (8|M0)               r15.0<1>:ud   0:ud                             {A@1}
(W)     mov (1|M0)               r10.0<1>:ud   0x1420:ud                        {A@1}
(~f1.0) goto (8|M0)                          ZERO_END             ZERO_END
ZERO:
(W)     send.slm (1|M0)          null     r2      r3:1    0x0            0x0200B504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32x4t.a32
(W)     send.slm (1|M0)          null     r10     r12:4   0x0            0x0200E504           {A@1,$6} // wr:1+4, rd:0; store.slm.d32x32t.a32
ZERO_END:
        join (8|M0)                          BARRIER_INIT
BARRIER_INIT:
        sync.allrd                           ($4,$5,$6,$7)
(W)     send.slm (1|M0)          r2       r25     null:0  0x0            0x0210001F           {$8} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {A@1}
(W)     mov (2|M0)               r3.10<1>:ub   r25.11<0;1,0>:ub                 {A@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$8.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$9} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
// where[e] = slot+1 for the slots this member's experts hold.
        sync.allwr                           ($10,$11,$12)
(W)     mov (1|M0)               r40.7<1>:ud   0:ud                             {A@1}
(W)     mov (1|M0)               a0.0<1>:uw    3200:uw                          {A@1}
        and (8|M0)               r8.0<1>:ud    r26.0<1;1,0>:ud   7:ud             {A@1}
        add (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    r40.3<0;1,0>:ud  {A@1}
WHERE:
        sync.allrd                           ($13)
(W)     mov (8|M0)               r10.0<1>:ud   r[a0.0,0]<1;1,0>:ud                {A@1}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r8.0<1;1,0>:ud    r40.4<0;1,0>:ud  {A@1}
        add (8|M0)               r11.0<1>:ud   r10.0<1;1,0>:ud   0xFFFFFFFF:ud    {A@1}
(f0.0)  cmp (8|M0)    (ne)f0.0   null<1>:ud    r10.0<1;1,0>:ud   0:ud             {A@1}
(f0.0)  cmp (8|M0)    (ne)f0.0   null<1>:ud    r10.0<1;1,0>:ud   0xFFFFFFFF:ud    {A@1}
        shr (8|M0)               r12.0<1>:ud   r11.0<1;1,0>:ud   8:ud             {A@1}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:ud    r12.0<1;1,0>:ud   r40.5<0;1,0>:ud  {A@1}
        and (8|M0)               r13.0<1>:ud   r11.0<1;1,0>:ud   255:ud           {A@1}
        shl (8|M0)               r13.0<1>:ud   r13.0<1;1,0>:ud   2:ud             {A@1}
        add (8|M0)               r14.0<1>:ud   r8.0<1;1,0>:ud    1:ud             {A@1}
(f0.0)  send.slm (8|M0)          null     r13     r14:1   0x0            0x02000504           {A@1,$13} // wr:1+1, rd:0; store.slm.d32.a32
        add (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    8:ud             {A@1}
(W)     add (1|M0)               a0.0<1>:uw    a0.0<0;1,0>:uw    32:uw            {A@1}
(W)     add (1|M0)               r40.7<1>:ud   r40.7<0;1,0>:ud   1:ud             {A@1}
(W)     cmp (1|M0)    (lt)f1.1   null<1>:ud    r40.7<0;1,0>:ud   r40.1<0;1,0>:ud  {A@1}
(W&f1.1) jmpi                                WHERE
// The last round's store may not have read its data yet; r14 is taken below.
        sync.nop                             null                             {$13.src}
// Count the routes of rows 0 .. rows-1 into freq[] with atomics.
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r5.6<0;1,0>:ud    r26.0<1;1,0>:ud  {A@1}
(W)     not (1|M0)               f1.1<1>:uw    f0.1<0;1,0>:uw                   {A@1}
(~f1.1) cmp (8|M0)    (eq)f1.1   null<1>:d     r6.0<0;1,0>:d     0:w              {A@1}
(f1.1)  goto (8|M0)                          L2648                  L2648
L1160:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r6.0<0;1,0>:ud    0x4:uw           {A@1}
(W)     and (1|M0)               r31.0<1>:d    r6.0<0;1,0>:d     3:w               {Compacted,A@1}
(~f1.1) goto (8|M0)                          L1232                  L1232
L1200:
(W)     mov (1|M0)               r46.4<1>:d    0:w
        goto (8|M0)                          L1232                  L2280
L1232:
        join (8|M0)                          L2280
L1248:
(W)     and (1|M0)               r31.1<1>:d    r6.0<0;1,0>:d     -4:w               {Compacted,A@1}
(W)     mov (1|M0)               r31.2<1>:d    r4.0<0;1,0>:d
(W)     mov (1|M0)               r31.3<1>:d    r4.1<0;1,0>:d
(W)     mov (2|M0)               r46.4<1>:d    0:w
L1304:
(W)     shl (1|M0)               r31.4<1>:d    r46.4<0;1,0>:d    1:w               {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r31.4<0;1,0>:d    r5.12<0;1,0>:uw  {A@1}
        sync.nop                             null                             {Compacted,$11.src}
(W)     mach (1|M0)              r2.0<1>:d     r31.4<0;1,0>:d    r5.6<0;1,0>:d    {$10.src}
        add (8|M0)               r8.0<1>:d     r2.0<0;1,0>:d     r26.0<1;1,0>:d   {Compacted,A@1}
        shl (8|M0)               r9.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w
        addc (8|M0)              r10.0<1>:ud   r9.0<1;1,0>:ud    r31.2<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r15.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r31.3<0>:ud      {I@1}
        mov (8|M0)               r15.0<2>:d    r10.0<1;1,0>:d
        send.ugm (8|M0)          r32      r15     null:0  0x0            0x04100580           {A@1,$12} // wr:2+0, rd:1; load.ugm.d32.a64
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r32.0<1;1,0>:ud   r5.5<0;1,0>:ud   {$12.dst}
(~f0.1) goto (8|M0)                          L1528                  L1528
L1488:
        shl (8|M0)               r2.0<1>:d     r32.0<1;1,0>:d    2:w               {Compacted}
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     268436480:d               {I@1}
        send.slm (8|M0)          null     r2      null:0  0x0            0x02000508           {A@1,$13} // wr:1+0, rd:0; atomic_iinc.slm.d32.a32
L1528:
        join (8|M0)                          L2232
L1544:
(W)     or (1|M0)                r2.0<1>:d     r31.4<0;1,0>:d    2:w               {Compacted,$13.src}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@1}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.6<0;1,0>:d    {Compacted,$9.src}
        add (8|M0)               r8.0<1>:d     r3.0<0;1,0>:d     r26.0<1;1,0>:d   {Compacted,I@1}
        shl (8|M0)               r9.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w
        addc (8|M0)              r10.0<1>:ud   r9.0<1;1,0>:ud    r31.2<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r15.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r31.3<0>:ud      {I@1}
        mov (8|M0)               r15.0<2>:d    r10.0<1;1,0>:d
        send.ugm (8|M0)          r33      r15     null:0  0x0            0x04100580           {A@1,$14} // wr:2+0, rd:1; load.ugm.d32.a64
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r33.0<1;1,0>:ud   r5.5<0;1,0>:ud   {$14.dst}
(~f1.1) goto (8|M0)                          L1736                  L1736
L1696:
        shl (8|M0)               r2.0<1>:d     r33.0<1;1,0>:d    2:w               {Compacted}
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     268436480:d               {I@1}
        send.slm (8|M0)          null     r2      null:0  0x0            0x02000508           {A@1,$15} // wr:1+0, rd:0; atomic_iinc.slm.d32.a32
L1736:
        join (8|M0)                          L2232
L1752:
(W)     or (1|M0)                r2.0<1>:d     r31.4<0;1,0>:d    4:w               {Compacted,$15.src}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@1}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.6<0;1,0>:d    {Compacted}
        add (8|M0)               r8.0<1>:d     r3.0<0;1,0>:d     r26.0<1;1,0>:d   {Compacted,I@1}
        shl (8|M0)               r9.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w
        addc (8|M0)              r10.0<1>:ud   r9.0<1;1,0>:ud    r31.2<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r15.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r31.3<0>:ud      {I@1}
        mov (8|M0)               r15.0<2>:d    r10.0<1;1,0>:d
        send.ugm (8|M0)          r34      r15     null:0  0x0            0x04100580           {A@1,$0} // wr:2+0, rd:1; load.ugm.d32.a64
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r34.0<1;1,0>:ud   r5.5<0;1,0>:ud   {$0.dst}
(~f0.1) goto (8|M0)                          L1944                  L1944
L1904:
        shl (8|M0)               r2.0<1>:d     r34.0<1;1,0>:d    2:w               {Compacted}
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     268436480:d               {I@1}
        send.slm (8|M0)          null     r2      null:0  0x0            0x02000508           {A@1,$1} // wr:1+0, rd:0; atomic_iinc.slm.d32.a32
L1944:
        join (8|M0)                          L2232
L1960:
(W)     or (1|M0)                r2.0<1>:d     r31.4<0;1,0>:d    6:w               {Compacted,$1.src}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@1}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.6<0;1,0>:d    {Compacted}
        add (8|M0)               r8.0<1>:d     r3.0<0;1,0>:d     r26.0<1;1,0>:d   {Compacted,I@1}
        shl (8|M0)               r9.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w
        addc (8|M0)              r10.0<1>:ud   r9.0<1;1,0>:ud    r31.2<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r15.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r31.3<0>:ud      {I@1}
        mov (8|M0)               r15.0<2>:d    r10.0<1;1,0>:d
        send.ugm (8|M0)          r35      r15     null:0  0x0            0x04100580           {A@1,$2} // wr:2+0, rd:1; load.ugm.d32.a64
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r35.0<1;1,0>:ud   r5.5<0;1,0>:ud   {$2.dst}
(~f1.1) goto (8|M0)                          L2152                  L2152
L2112:
        shl (8|M0)               r2.0<1>:d     r35.0<1;1,0>:d    2:w               {Compacted}
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     268436480:d               {I@1}
        send.slm (8|M0)          null     r2      null:0  0x0            0x02000508           {A@1,$11} // wr:1+0, rd:0; atomic_iinc.slm.d32.a32
L2152:
        join (8|M0)                          L2232
L2168:
(W)     add (1|M0)               r46.5<1>:d    r46.5<0;1,0>:d    4:w
(W)     add (1|M0)               r46.4<1>:d    r46.4<0;1,0>:d    4:w
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r46.5<0;1,0>:d    r31.1<0;1,0>:d   {I@2}
(~f0.1) goto.b (8|M0)                        L2232                  L1304
L2232:
        join (8|M0)                          L2280
L2248:
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r31.0<0;1,0>:d    0:w
(f1.1)  goto (8|M0)                          L2280                  L2648
L2280:
        join (8|M0)                          L2648
L2296:
(W)     mov (1|M0)               r31.5<1>:d    r4.0<0;1,0>:d
(W)     mov (1|M0)               r31.6<1>:d    r4.1<0;1,0>:d
(W)     mov (1|M0)               r31.7<1>:d    0:w
L2344:
        sync.allrd                           ($1,$3,$10,$11,$13,$15)
(W)     shl (1|M0)               r2.0<1>:d     r46.4<0;1,0>:d    1:w               {Compacted,A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@1}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.6<0;1,0>:d    {Compacted,$9.src}
        add (8|M0)               r8.0<1>:d     r3.0<0;1,0>:d     r26.0<1;1,0>:d   {Compacted,I@1}
        shl (8|M0)               r9.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w
        addc (8|M0)              r10.0<1>:ud   r9.0<1;1,0>:ud    r31.5<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r15.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r31.6<0>:ud      {I@1}
        mov (8|M0)               r15.0<2>:d    r10.0<1;1,0>:d
        send.ugm (8|M0)          r36      r15     null:0  0x0            0x04100580           {A@1,$4} // wr:2+0, rd:1; load.ugm.d32.a64
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r36.0<1;1,0>:ud   r5.5<0;1,0>:ud   {$4.dst}
(~f0.1) goto (8|M0)                          L2552                  L2552
L2512:
        shl (8|M0)               r2.0<1>:d     r36.0<1;1,0>:d    2:w               {Compacted}
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     268436480:d               {I@1}
        send.slm (8|M0)          null     r2      null:0  0x0            0x02000508           {A@1,$3} // wr:1+0, rd:0; atomic_iinc.slm.d32.a32
L2552:
        join (8|M0)                          L2648
L2568:
(W)     add (1|M0)               r31.7<1>:d    r31.7<0;1,0>:d    1:w
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r31.7<0;1,0>:d    r31.0<0;1,0>:d   {I@1}
(f1.1)  goto (8|M0)                          L2648                  L2648
L2616:
(W)     add (1|M0)               r46.4<1>:d    r46.4<0;1,0>:d    1:w
(W)     jmpi                                 L2344
L2648:
        join (8|M0)                          L2664
L2664:
        sync.allrd                           ($1,$3,$10,$11,$13,$15)
(W)     send.slm (1|M0)          r2       r25     null:0  0x0            0x0210001F           {$6} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$9.src}
(W)     mov (2|M0)               r3.10<1>:ub   r25.11<0;1,0>:ub                 {A@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$6.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$7} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
        send.slm (8|M0)          r38      r28     null:0  0x0            0x02100500           {$8} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r37      r30     null:0  0x0            0x02100500           {$9} // wr:1+0, rd:1; load.slm.d32.a32
        cmp (8|M0)    (ne)f0.1   null<1>:d     r38.0<1;1,0>:d    0:w               {$8.dst}
(~f0.1) cmp (8|M0)    (eq)f0.1   null<1>:d     r37.0<1;1,0>:d    0:w               {$9.dst}
(f0.1)  goto (8|M0)                          L2960                  L2960
L2848:
(W)     mov (1|M0)               f1.1<1>:uw    0x0:uw
        cmp (8|M0)    (eq)f1.1   null<1>:uw    r39.0<0;1,0>:uw   r39.0<0;1,0>:uw
(W)     mov (1|M0)               r3.0<1>:f     0x10001400:f                               {$7.src}
(W)     mov (1|M0)               r2.0<1>:f     0x10001400:f                               {A@1}
(W)     cbit (1|M0)              r39.2<1>:ud   f1.1<0;1,0>:uw
(W)     mov (1|M0)               r7.0<1>:d     r39.2<0;1,0>:ud                  {A@1}
(W)     send.slm (1|M0)          null     r3      r7:1    0x0            0x0200050C           {A@1,$10} // wr:1+1, rd:0; atomic_iadd.slm.d32.a32
L2960:
        join (8|M0)                          L2976
L2976:
// Sum the counts, for a prompt piece's shares (see the score update).
        mov (8|M0)               r56.0<1>:ud   0x10001404:ud                      {A@1}
        send.slm (8|M0)          null     r56     r37:1   0x0            0x0200050C           {A@1,$2} // wr:1+1, rd:0; atomic_iadd.slm.d32.a32
// rk for the search: the count if this expert is a miss, else 0. mapped[] (0x1000 on) is free until after it.
        mov (8|M0)               r98.0<1>:d    0:w                                {A@1}
(~f0.1) mov (8|M0)               r98.0<1>:d    r37.0<1;1,0>:d                     {A@1}
        add (8|M0)               r99.0<1>:d    r28.0<1;1,0>:d    4096:w             {A@1}
        send.slm (8|M0)          null     r99     r98:1   0x0            0x02000504           {A@1,$1} // wr:1+1, rd:0; store.slm.d32.a32
        sync.allrd                           ($1,$2,$10)
(W)     send.slm (1|M0)          r2       r25     null:0  0x0            0x0210001F           {$13} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,A@1}
(W)     mov (2|M0)               r3.10<1>:ub   r25.11<0;1,0>:ub                 {A@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$13.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$14} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
        sync.nop                             null                             {$2.dst}
(W)     mov (1|M0)               r7.0<1>:f     0x10001400:f                        {A@1}
(W)     send.slm (1|M0)          r8       r7      null:0  0x0            0x02108500           {A@1,$15} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r41.1<1>:ud   r8.0<0;1,0>:ud                     {$15.dst}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r41.1<0;1,0>:d    0:w               {A@1}
        mov (8|M0)               r42.0<1>:d    0:w
(W&f0.0) jmpi                                PUBLISH
// The search. rank (r42) counts the missed experts that come before this lane's: a higher count, or the same
// and a lower index. rk[i], at 0x1000 + 4i, is expert i's count if it is a miss and else 0. Lanes hold
// x = 8k .. 8k+7: eight values fill a register, one message and one loop round each. Below block k every i is
// lower than x, above it none is, so the threshold moves by one there; ties inside block k are added first.
        and (8|M0)               r82.0<1>:ud   r26.0<1;1,0>:ud   7:ud             {A@1}
(f0.1)  goto (8|M0)                          RANK_DONE              RANK_DONE
(W)     shr (1|M0)               r81.0<1>:ud   r26.0<0;1,0>:ud   3:ud             {A@1}
// r81: .0 = k, .1 = blocks of 8, .2 = block b
(W)     add (1|M0)               r81.1<1>:ud   r5.5<0;1,0>:ud    7:ud             {A@1}
(W)     shr (1|M0)               r81.1<1>:ud   r81.1<0;1,0>:ud   3:ud             {I@1}
(W)     mov (1|M0)               r81.2<1>:ud   0:ud
(W)     shl (1|M0)               r85.0<1>:ud   r81.0<0;1,0>:ud   5:ud             {A@1}
(W)     add (1|M0)               r85.0<1>:ud   r85.0<0;1,0>:ud   4096:ud          {I@1}
        add (8|M0)               r83.0<1>:d    r37.0<1;1,0>:d    -1:w             {A@1}
        mov (8|M0)               r84.0<1>:d    0:w
(W)     send.slm (1|M0)          r92      r85     null:0  0x0            0x0210C500           {A@1,$4} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     mov (1|M0)               r85.0<1>:ud   4096:ud                            {$4.src}
        sync.nop                             null                             {Compacted,$4.dst}
        cmp (8|M0)    (eq)f1.0   r90.0<1>:d    r92.0<0;1,0>:ud   r37.0<1;1,0>:ud  {A@1}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r82.0<1;1,0>:ud   0:ud
(f1.1)  add (8|M0)               r84.0<1>:d    r84.0<1;1,0>:d    r90.0<1;1,0>:d   {I@2}
        cmp (8|M0)    (eq)f1.0   r90.0<1>:d    r92.1<0;1,0>:ud   r37.0<1;1,0>:ud
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r82.0<1;1,0>:ud   1:ud
(f1.1)  add (8|M0)               r84.0<1>:d    r84.0<1;1,0>:d    r90.0<1;1,0>:d   {I@2}
        cmp (8|M0)    (eq)f1.0   r90.0<1>:d    r92.2<0;1,0>:ud   r37.0<1;1,0>:ud
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r82.0<1;1,0>:ud   2:ud
(f1.1)  add (8|M0)               r84.0<1>:d    r84.0<1;1,0>:d    r90.0<1;1,0>:d   {I@2}
        cmp (8|M0)    (eq)f1.0   r90.0<1>:d    r92.3<0;1,0>:ud   r37.0<1;1,0>:ud
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r82.0<1;1,0>:ud   3:ud
(f1.1)  add (8|M0)               r84.0<1>:d    r84.0<1;1,0>:d    r90.0<1;1,0>:d   {I@2}
        cmp (8|M0)    (eq)f1.0   r90.0<1>:d    r92.4<0;1,0>:ud   r37.0<1;1,0>:ud
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r82.0<1;1,0>:ud   4:ud
(f1.1)  add (8|M0)               r84.0<1>:d    r84.0<1;1,0>:d    r90.0<1;1,0>:d   {I@2}
        cmp (8|M0)    (eq)f1.0   r90.0<1>:d    r92.5<0;1,0>:ud   r37.0<1;1,0>:ud
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r82.0<1;1,0>:ud   5:ud
(f1.1)  add (8|M0)               r84.0<1>:d    r84.0<1;1,0>:d    r90.0<1;1,0>:d   {I@2}
        cmp (8|M0)    (eq)f1.0   r90.0<1>:d    r92.6<0;1,0>:ud   r37.0<1;1,0>:ud
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r82.0<1;1,0>:ud   6:ud
(f1.1)  add (8|M0)               r84.0<1>:d    r84.0<1;1,0>:d    r90.0<1;1,0>:d   {I@2}
RANK:
(W)     send.slm (1|M0)          r86      r85     null:0  0x0            0x0210C500           {A@1,$2} // wr:1+0, rd:1; load.slm.d32x8t.a32
        cmp (8|M0)    (eq)f1.1   null<1>:d     r81.2<0;1,0>:d    r81.0<0;1,0>:d   {A@1}
(f1.1)  add (8|M0)               r83.0<1>:d    r83.0<1;1,0>:d    1:w
        sync.nop                             null                             {Compacted,$2.dst}
        cmp (8|M0)    (gt)f1.0   r90.0<1>:d    r86.0<0;1,0>:ud   r83.0<1;1,0>:ud  {I@1}
        cmp (8|M0)    (gt)f1.0   r91.0<1>:d    r86.1<0;1,0>:ud   r83.0<1;1,0>:ud
        add3 (8|M0)              r84.0<1>:d    r84.0<1;0>:d      r90.0<1;0>:d      r91.0<1>:d       {I@1}
        cmp (8|M0)    (gt)f1.0   r90.0<1>:d    r86.2<0;1,0>:ud   r83.0<1;1,0>:ud
        cmp (8|M0)    (gt)f1.0   r91.0<1>:d    r86.3<0;1,0>:ud   r83.0<1;1,0>:ud
        add3 (8|M0)              r84.0<1>:d    r84.0<1;0>:d      r90.0<1;0>:d      r91.0<1>:d       {I@1}
        cmp (8|M0)    (gt)f1.0   r90.0<1>:d    r86.4<0;1,0>:ud   r83.0<1;1,0>:ud
        cmp (8|M0)    (gt)f1.0   r91.0<1>:d    r86.5<0;1,0>:ud   r83.0<1;1,0>:ud
        add3 (8|M0)              r84.0<1>:d    r84.0<1;0>:d      r90.0<1;0>:d      r91.0<1>:d       {I@1}
        cmp (8|M0)    (gt)f1.0   r90.0<1>:d    r86.6<0;1,0>:ud   r83.0<1;1,0>:ud
        cmp (8|M0)    (gt)f1.0   r91.0<1>:d    r86.7<0;1,0>:ud   r83.0<1;1,0>:ud
        add3 (8|M0)              r84.0<1>:d    r84.0<1;0>:d      r90.0<1;0>:d      r91.0<1>:d       {I@1}
(W)     add (1|M0)               r81.2<1>:ud   r81.2<0;1,0>:ud   1:w
(W)     add (1|M0)               r85.0<1>:ud   r85.0<0;1,0>:ud   32:uw
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r81.2<0;1,0>:ud   r81.1<0;1,0>:ud  {I@2}
(f1.0)  goto.b (8|M0)                        RANK_END               RANK
RANK_END:
        join (8|M0)                          RANK_DONE
        mov (8|M0)               r42.0<1>:d    -r84.0<1;1,0>:d                    {A@1}
RANK_DONE:
        join (8|M0)                          SCORES
SCORES:
// Lanes without a miss never match a round.
(f0.1)  mov (8|M0)               r42.0<1>:d    -1:w                               {A@1}
// The pool's scores go to SLM, with this member's used experts' as ~0: their slots stay. members*256 words
// from state[members*256] on, in blocks of 64; each thread takes blocks t, t+32 and t+64, or the last one.
(W)     shl (1|M0)               r43.2<1>:ud   r40.6<0;1,0>:ud   2:ud                {A@1}
(W)     add (1|M0)               r43.2<1>:ud   r43.2<0;1,0>:ud   0xFFFFFFFF:ud       {A@1}
(W)     mov (1|M0)               r43.4<1>:ud   r40.0<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r43.7<1>:ud   0:ud
(W)     shl (1|M0)               r43.1<1>:ud   r40.6<0;1,0>:ud   10:ud               {A@1}
STAGE:
        sync.allrd                           ($3,$5)
(W)     sel (1|M0)    (lt)f1.0   r43.5<1>:ud   r43.4<0;1,0>:ud   r43.2<0;1,0>:ud     {A@1}
(W)     shl (1|M0)               r43.6<1>:ud   r43.5<0;1,0>:ud   8:ud                {A@1}
(W)     add (1|M0)               r43.6<1>:ud   r43.6<0;1,0>:ud   r43.1<0;1,0>:ud     {A@1}
(W)     add (1|M0)               r120.0<1>:ud  r4.2<0;1,0>:ud    r43.6<0;1,0>:ud     {A@1}
(W)     cmp (1|M0)    (lt)f1.0   null<1>:ud    r120.0<0;1,0>:ud  r43.6<0;1,0>:ud     {A@1}
(W)     mov (1|M0)               r120.1<1>:ud  r4.3<0;1,0>:ud
(W&f1.0) add (1|M0)              r120.1<1>:ud  r120.1<0;1,0>:ud  1:ud                {A@1}
(W)     send.ugm (1|M0)          r84      r120    null:0  0x0            0x0280F580           {A@1,$4} // load.ugm.d32x64t.a64
// freq of the block's experts, and ~0 to OR into the scores if the block is this member's.
(W)     and (1|M0)               r121.0<1>:ud  r43.5<0;1,0>:ud   3:ud                {A@1}
(W)     shl (1|M0)               r121.0<1>:ud  r121.0<0;1,0>:ud  8:ud                {A@1}
(W)     add (1|M0)               r121.0<1>:ud  r121.0<0;1,0>:ud  0x400:ud            {A@1}
(W)     shr (1|M0)               r43.3<1>:ud   r43.5<0;1,0>:ud   2:ud                {A@1}
(W)     cmp (1|M0)    (eq)f1.0   null<1>:ud    r43.3<0;1,0>:ud   r40.5<0;1,0>:ud     {A@1}
(W)     mov (1|M0)               r43.3<1>:ud   0:ud                                  {A@1}
(W&f1.0) mov (1|M0)              r43.3<1>:ud   0xFFFFFFFF:ud                         {A@1}
(W)     send.slm (1|M0)          r92      r121    null:0  0x0            0x0280F500           {A@1,$5} // load.slm.d32x64t.a32
        sync.allwr                           ($4,$5)
(W)     cmp (8|M0)    (ne)f1.0   null<1>:ud    r92.0<1;1,0>:ud   0:ud                {A@1}
(W&f1.0) or (8|M0)               r84.0<1>:ud   r84.0<1;1,0>:ud   r43.3<0;1,0>:ud     {A@1}
(W)     cmp (8|M0)    (ne)f1.0   null<1>:ud    r93.0<1;1,0>:ud   0:ud
(W&f1.0) or (8|M0)               r85.0<1>:ud   r85.0<1;1,0>:ud   r43.3<0;1,0>:ud     {A@1}
(W)     cmp (8|M0)    (ne)f1.0   null<1>:ud    r94.0<1;1,0>:ud   0:ud
(W&f1.0) or (8|M0)               r86.0<1>:ud   r86.0<1;1,0>:ud   r43.3<0;1,0>:ud     {A@1}
(W)     cmp (8|M0)    (ne)f1.0   null<1>:ud    r95.0<1;1,0>:ud   0:ud
(W&f1.0) or (8|M0)               r87.0<1>:ud   r87.0<1;1,0>:ud   r43.3<0;1,0>:ud     {A@1}
(W)     cmp (8|M0)    (ne)f1.0   null<1>:ud    r96.0<1;1,0>:ud   0:ud
(W&f1.0) or (8|M0)               r88.0<1>:ud   r88.0<1;1,0>:ud   r43.3<0;1,0>:ud     {A@1}
(W)     cmp (8|M0)    (ne)f1.0   null<1>:ud    r97.0<1;1,0>:ud   0:ud
(W&f1.0) or (8|M0)               r89.0<1>:ud   r89.0<1;1,0>:ud   r43.3<0;1,0>:ud     {A@1}
(W)     cmp (8|M0)    (ne)f1.0   null<1>:ud    r98.0<1;1,0>:ud   0:ud
(W&f1.0) or (8|M0)               r90.0<1>:ud   r90.0<1;1,0>:ud   r43.3<0;1,0>:ud     {A@1}
(W)     cmp (8|M0)    (ne)f1.0   null<1>:ud    r99.0<1;1,0>:ud   0:ud
(W&f1.0) or (8|M0)               r91.0<1>:ud   r91.0<1;1,0>:ud   r43.3<0;1,0>:ud     {A@1}
(W)     shl (1|M0)               r122.0<1>:ud  r43.5<0;1,0>:ud   8:ud                {A@1}
(W)     add (1|M0)               r122.0<1>:ud  r122.0<0;1,0>:ud  0x1800:ud           {A@1}
(W)     send.slm (1|M0)          null     r122    r84:8   0x0            0x0200F504           {A@1,$3} // store.slm.d32x64t.a32
(W)     add (1|M0)               r43.4<1>:ud   r43.4<0;1,0>:ud   32:ud               {A@1}
(W)     add (1|M0)               r43.7<1>:ud   r43.7<0;1,0>:ud   1:ud                {A@1}
(W)     cmp (1|M0)    (lt)f1.0   null<1>:ud    r43.7<0;1,0>:ud   3:ud                {A@1}
(W&f1.0) jmpi                                STAGE
        sync.allrd                           ($3)
(W)     send.slm (1|M0)          r2       r25     null:0  0x0            0x0210001F           {$6} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {A@1}
(W)     mov (2|M0)               r3.10<1>:ub   r25.11<0;1,0>:ub                 {A@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$6.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$7} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
// The keys. A slot's key is its owner's score, whose bits order like the floats as scores are never negative;
// an empty slot's is 0, and a slot that stays, is disabled or is past the capacity has ~0.
(W)     mov (1|M0)               r40.7<1>:ud   0:ud
(W)     mov (1|M0)               a0.0<1>:uw    3200:uw                          {A@1}
(W)     mov (1|M0)               a0.1<1>:uw    2048:uw                          {A@1}
        and (8|M0)               r8.0<1>:ud    r26.0<1;1,0>:ud   7:ud             {A@1}
        add (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    r40.3<0;1,0>:ud  {A@1}
KEYS:
(W)     mov (8|M0)               r10.0<1>:ud   r[a0.0,0]<1;1,0>:ud                {A@1}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r8.0<1;1,0>:ud    r40.4<0;1,0>:ud  {A@1}
        add (8|M0)               r11.0<1>:ud   r10.0<1;1,0>:ud   0xFFFFFFFF:ud    {A@1}
(W)     mov (8|M0)               r15.0<1>:ud   0xFFFFFFFF:ud                      {A@1}
// r9: the owner, ~0 past the capacity.
(W)     mov (8|M0)               r9.0<1>:ud    0xFFFFFFFF:ud                      {A@1}
(f0.0)  mov (8|M0)               r9.0<1>:ud    r10.0<1;1,0>:ud                    {A@1}
        cmp (8|M0)    (eq)f1.1   null<1>:ud    r9.0<1;1,0>:ud    0:ud             {A@1}
(f1.1)  mov (8|M0)               r15.0<1>:ud   0:ud                               {A@1}
        cmp (8|M0)    (ne)f1.0   null<1>:ud    r9.0<1;1,0>:ud    0:ud             {A@1}
(f1.0)  cmp (8|M0)    (ne)f1.0   null<1>:ud    r9.0<1;1,0>:ud    0xFFFFFFFF:ud    {A@1}
        shl (8|M0)               r12.0<1>:ud   r11.0<1;1,0>:ud   2:ud             {A@1}
        add (8|M0)               r12.0<1>:ud   r12.0<1;1,0>:ud   0x1800:ud        {A@1}
(f1.0)  send.slm (8|M0)          r13      r12     null:0  0x0            0x02100500           {A@1,$1} // wr:1+0, rd:1; load.slm.d32.a32
(f1.0)  mov (8|M0)               r15.0<1>:ud   r13.0<1;1,0>:ud                    {$1.dst}
(W)     mov (8|M0)               r[a0.1,0]<1>:ud r15.0<1;1,0>:ud                  {A@1}
// A prompt piece's shares need held[w], the slots of member w, and the disabled slots.
(W)     cmp (1|M0)    (ne)f1.1   null<1>:ud    r6.0<0;1,0>:ud    0:ud             {A@1}
(W&f1.1) jmpi                                KEY_NEXT
        shr (8|M0)               r14.0<1>:ud   r11.0<1;1,0>:ud   8:ud             {A@1}
        shl (8|M0)               r14.0<1>:ud   r14.0<1;1,0>:ud   2:ud             {A@1}
        add (8|M0)               r14.0<1>:ud   r14.0<1;1,0>:ud   0x1420:ud        {A@1}
(f1.0)  send.slm (8|M0)          null     r14     null:0  0x0            0x02000508           {A@1,$2} // atomic_iinc.slm.d32.a32
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:ud    r10.0<1;1,0>:ud   0xFFFFFFFF:ud    {A@1}
(W)     mov (8|M0)               r16.0<1>:ud   0x1408:ud                          {A@1}
(f0.0)  send.slm (8|M0)          null     r16     null:0  0x0            0x02000508           {A@1,$0} // atomic_iinc.slm.d32.a32
        sync.allrd                           ($0,$2)
KEY_NEXT:
        add (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    8:ud             {A@1}
(W)     add (1|M0)               a0.0<1>:uw    a0.0<0;1,0>:uw    32:uw            {A@1}
(W)     add (1|M0)               a0.1<1>:uw    a0.1<0;1,0>:uw    32:uw            {A@1}
(W)     add (1|M0)               r40.7<1>:ud   r40.7<0;1,0>:ud   1:ud             {A@1}
(W)     cmp (1|M0)    (lt)f1.1   null<1>:ud    r40.7<0;1,0>:ud   r40.1<0;1,0>:ud  {A@1}
(W&f1.1) jmpi                                KEYS
// r41: .0 round, .1 total, .2 blocked members, .3 share. r43: .0 the victim's owner, .7 blocks to apply.
(W)     mov (1|M0)               r41.0<1>:ud   0:ud
(W)     mov (1|M0)               r41.2<1>:ud   0:ud
(W)     mov (1|M0)               r43.7<1>:ud   0:ud
(W)     cmp (1|M0)    (ne)f1.0   null<1>:ud    r6.0<0;1,0>:ud    0:ud             {A@1}
(W&f1.0) jmpi                                ADDRESSES
        sync.allrd                           ($0,$2)
(W)     send.slm (1|M0)          r2       r25     null:0  0x0            0x0210001F           {$6} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {A@1}
(W)     mov (2|M0)               r3.10<1>:ub   r25.11<0;1,0>:ub                 {A@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$6.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$7} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     mov (1|M0)               r120.0<1>:ud  0x1420:ud                          {A@1}
(W)     mov (1|M0)               r121.0<1>:ud  0x1408:ud                          {A@1}
(W)     send.slm (1|M0)          r44      r120    null:0  0x0            0x0240E500           {A@1,$4} // load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r49      r121    null:0  0x0            0x02108500           {A@1,$5} // load.slm.d32x1t.a32
        sync.allwr                           ($4,$5)
// share = (capacity - off) / members by bisection; this GPU has no integer divide.
(W)     add (1|M0)               r43.6<1>:ud   r40.4<0;1,0>:ud   -r49.0<0;1,0>:d     {A@1}
(W)     mov (1|M0)               r41.3<1>:ud   0:ud
(W)     mov (1|M0)               r43.5<1>:ud   256:ud                              {A@1}
DIVIDE:
(W)     add (1|M0)               r43.4<1>:ud   r41.3<0;1,0>:ud   r43.5<0;1,0>:ud     {A@1}
(W)     mul (1|M0)               r43.1<1>:ud   r43.4<0;1,0>:ud   r40.12<0;1,0>:uw    {A@1}
(W)     cmp (1|M0)    (le)f1.0   null<1>:ud    r43.1<0;1,0>:ud   r43.6<0;1,0>:ud     {A@1}
(W&f1.0) mov (1|M0)              r41.3<1>:ud   r43.4<0;1,0>:ud                       {A@1}
(W)     shr (1|M0)               r43.5<1>:ud   r43.5<0;1,0>:ud   1:ud                {A@1}
(W)     cmp (1|M0)    (ne)f1.0   null<1>:ud    r43.5<0;1,0>:ud   0:ud                {A@1}
(W&f1.0) jmpi                                DIVIDE
// r43.2: every member but this one. Blocked: those with held <= share, and all of them once this member's
// held reaches the share.
(W)     mov (1|M0)               r43.6<1>:ud   1:ud
(W)     shl (1|M0)               r43.2<1>:ud   r43.6<0;1,0>:ud   r40.6<0;1,0>:ud     {A@1}
(W)     add (1|M0)               r43.2<1>:ud   r43.2<0;1,0>:ud   0xFFFFFFFF:ud       {A@1}
(W)     shl (1|M0)               r43.5<1>:ud   r43.6<0;1,0>:ud   r40.5<0;1,0>:ud     {A@1}
(W)     not (1|M0)               r43.5<1>:ud   r43.5<0;1,0>:ud                       {A@1}
(W)     and (1|M0)               r43.2<1>:ud   r43.2<0;1,0>:ud   r43.5<0;1,0>:ud     {A@1}
// held[] is r44 .. r46 (members <= 20). A member at or below its share gets bit 8 * register + lane.
(W)     cmp (8|M0)    (le)f1.0   r47.0<1>:ud   r44.0<1;1,0>:ud   r41.3<0;1,0>:ud     {A@1}
(W)     cmp (8|M0)    (le)f1.0   r48.0<1>:ud   r45.0<1;1,0>:ud   r41.3<0;1,0>:ud     {A@1}
(W)     cmp (8|M0)    (le)f1.0   r9.0<1>:ud    r46.0<1;1,0>:ud   r41.3<0;1,0>:ud     {A@1}
(W)     mov (8|M0)               r10.0<1>:uw   0x76543210:v                          {A@1}
(W)     mov (8|M0)               r11.0<1>:ud   1:ud                                  {A@1}
(W)     shl (8|M0)               r11.0<1>:ud   r11.0<1;1,0>:ud   r10.0<1;1,0>:uw     {A@1}
(W)     and (8|M0)               r47.0<1>:ud   r47.0<1;1,0>:ud   r11.0<1;1,0>:ud     {A@1}
(W)     shl (8|M0)               r11.0<1>:ud   r11.0<1;1,0>:ud   8:uw                {A@1}
(W)     and (8|M0)               r48.0<1>:ud   r48.0<1;1,0>:ud   r11.0<1;1,0>:ud     {A@1}
(W)     shl (8|M0)               r11.0<1>:ud   r11.0<1;1,0>:ud   8:uw                {A@1}
(W)     and (8|M0)               r9.0<1>:ud    r9.0<1;1,0>:ud    r11.0<1;1,0>:ud     {A@1}
(W)     or (8|M0)                r47.0<1>:ud   r47.0<1;1,0>:ud   r48.0<1;1,0>:ud     {A@1}
(W)     or (8|M0)                r47.0<1>:ud   r47.0<1;1,0>:ud   r9.0<1;1,0>:ud      {A@1}
(W)     mov (4|M0)               r48.0<1>:ud   r47.4<1;1,0>:ud                       {A@1}
(W)     or (4|M0)                r47.0<1>:ud   r47.0<1;1,0>:ud   r48.0<1;1,0>:ud     {A@1}
(W)     mov (2|M0)               r48.0<1>:ud   r47.2<1;1,0>:ud                       {A@1}
(W)     or (2|M0)                r47.0<1>:ud   r47.0<1;1,0>:ud   r48.0<1;1,0>:ud     {A@1}
(W)     mov (1|M0)               r48.0<1>:ud   r47.1<0;1,0>:ud                       {A@1}
(W)     or (1|M0)                r47.0<1>:ud   r47.0<0;1,0>:ud   r48.0<0;1,0>:ud     {A@1}
(W)     and (1|M0)               r41.2<1>:ud   r47.0<0;1,0>:ud   r43.2<0;1,0>:ud     {A@1}
(W)     shl (1|M0)               r43.6<1>:ud   r40.5<0;1,0>:ud   2:ud                {A@1}
(W)     add (1|M0)               a0.0<1>:uw    r43.12<0;1,0>:uw  1408:uw             {A@1}
(W)     mov (1|M0)               r43.6<1>:ud   r[a0.0,0]<0;1,0>:ud                   {A@1}
(W)     cmp (1|M0)    (ge)f1.0   null<1>:ud    r43.6<0;1,0>:ud   r41.3<0;1,0>:ud     {A@1}
(W&f1.0) mov (1|M0)              r41.2<1>:ud   r43.2<0;1,0>:ud                       {A@1}
(W)     mov (1|M0)               r43.7<1>:ud   r41.2<0;1,0>:ud                       {A@1}
ADDRESSES:
// Where this thread puts its lowest key, and that key's slot and owner.
(W)     shl (1|M0)               r120.0<1>:ud  r40.0<0;1,0>:ud   2:ud                {A@1}
(W)     add (1|M0)               r120.0<1>:ud  r120.0<0;1,0>:ud  0x800:ud            {A@1}
(W)     add (1|M0)               r121.0<1>:ud  r120.0<0;1,0>:ud  0x80:ud             {A@1}
(W)     mov (1|M0)               r123.0<1>:ud  0x800:ud
(W)     mov (1|M0)               r124.0<1>:ud  0x880:ud
ROUND:
(W)     cmp (1|M0)    (eq)f1.0   null<1>:ud    r43.7<0;1,0>:ud   0:ud             {A@1}
(W&f1.0) jmpi                                MIN
// Slots of blocked members: key = ~0. who = (owner-1)>>8 is past 31 for an empty or disabled slot.
(W)     mov (1|M0)               r40.7<1>:ud   0:ud
(W)     mov (1|M0)               a0.0<1>:uw    3200:uw                          {A@1}
(W)     mov (1|M0)               a0.1<1>:uw    2048:uw                          {A@1}
APPLY:
(W)     mov (8|M0)               r10.0<1>:ud   r[a0.0,0]<1;1,0>:ud                {A@1}
        add (8|M0)               r11.0<1>:ud   r10.0<1;1,0>:ud   0xFFFFFFFF:ud    {A@1}
        shr (8|M0)               r11.0<1>:ud   r11.0<1;1,0>:ud   8:ud             {A@1}
        mov (8|M0)               r12.0<1>:ud   1:ud                               {A@1}
        shl (8|M0)               r12.0<1>:ud   r12.0<1;1,0>:ud   r11.0<1;1,0>:ud  {A@1}
(W)     mov (1|M0)               f1.1<1>:uw    0x0:uw
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r11.0<1;1,0>:ud   32:ud            {A@1}
(f1.1)  and (8|M0)    (ne)f1.1   null<1>:ud    r12.0<1;1,0>:ud   r41.2<0;1,0>:ud  {A@1}
(f1.1)  mov (8|M0)               r[a0.1,0]<1>:ud 0xFFFFFFFF:ud                    {A@1}
(W)     add (1|M0)               a0.0<1>:uw    a0.0<0;1,0>:uw    32:uw            {A@1}
(W)     add (1|M0)               a0.1<1>:uw    a0.1<0;1,0>:uw    32:uw            {A@1}
(W)     add (1|M0)               r40.7<1>:ud   r40.7<0;1,0>:ud   1:ud             {A@1}
(W)     cmp (1|M0)    (lt)f1.1   null<1>:ud    r40.7<0;1,0>:ud   r40.1<0;1,0>:ud  {A@1}
(W&f1.1) jmpi                                APPLY
(W)     mov (1|M0)               r43.7<1>:ud   0:ud
MIN:
// This thread's lowest key in each lane (r84) and, in one word, its slot and owner (r85: slot << 16 | owner);
// ties go to the lower register. From here to NEXT no flag is read as a register: an `or` of two flags right
// after their `cmp`s read a stale bit. Minima are `sel`s.
        sync.allrd                           ($0,$1,$2)
(W)     mov (1|M0)               r40.7<1>:ud   1:ud
(W)     mov (1|M0)               a0.0<1>:uw    3200:uw                          {A@1}
(W)     mov (1|M0)               a0.1<1>:uw    2048:uw                          {A@1}
        and (8|M0)               r87.0<1>:ud   r26.0<1;1,0>:ud   7:ud             {A@1}
        add (8|M0)               r87.0<1>:ud   r87.0<1;1,0>:ud   r40.3<0;1,0>:ud  {A@1}
(W)     mov (8|M0)               r84.0<1>:ud   r[a0.1,0]<1;1,0>:ud                {A@1}
(W)     mov (8|M0)               r86.0<1>:ud   r[a0.0,0]<1;1,0>:ud                {A@1}
        shl (8|M0)               r85.0<1>:ud   r87.0<1;1,0>:ud   16:uw            {A@1}
        and (8|M0)               r86.0<1>:ud   r86.0<1;1,0>:ud   0xFFFF:ud        {A@1}
        or (8|M0)                r85.0<1>:ud   r85.0<1;1,0>:ud   r86.0<1;1,0>:ud  {A@1}
MIN_NEXT:
(W)     cmp (1|M0)    (ge)f1.1   null<1>:ud    r40.7<0;1,0>:ud   r40.1<0;1,0>:ud  {A@1}
(W&f1.1) jmpi                                MIN_LANES
(W)     add (1|M0)               a0.0<1>:uw    a0.0<0;1,0>:uw    32:uw            {A@1}
(W)     add (1|M0)               a0.1<1>:uw    a0.1<0;1,0>:uw    32:uw            {A@1}
        add (8|M0)               r87.0<1>:ud   r87.0<1;1,0>:ud   8:ud             {A@1}
(W)     mov (8|M0)               r88.0<1>:ud   r[a0.1,0]<1;1,0>:ud                {A@1}
(W)     mov (8|M0)               r89.0<1>:ud   r[a0.0,0]<1;1,0>:ud                {A@1}
        shl (8|M0)               r86.0<1>:ud   r87.0<1;1,0>:ud   16:uw            {A@1}
        and (8|M0)               r89.0<1>:ud   r89.0<1;1,0>:ud   0xFFFF:ud        {A@1}
        or (8|M0)                r86.0<1>:ud   r86.0<1;1,0>:ud   r89.0<1;1,0>:ud  {A@1}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r88.0<1;1,0>:ud   r84.0<1;1,0>:ud  {A@1}
(f1.0)  mov (8|M0)               r84.0<1>:ud   r88.0<1;1,0>:ud                    {A@1}
(f1.0)  mov (8|M0)               r85.0<1>:ud   r86.0<1;1,0>:ud                    {A@1}
(W)     add (1|M0)               r40.7<1>:ud   r40.7<0;1,0>:ud   1:ud             {A@1}
(W)     jmpi                                 MIN_NEXT
MIN_LANES:
// The lowest key of the lanes, then the lowest slot among the lanes that have it.
(W)     mov (4|M0)               r87.0<1>:ud   r84.4<1;1,0>:ud                    {A@1}
(W)     sel (4|M0)    (lt)f1.0   r87.0<1>:ud   r87.0<1;1,0>:ud   r84.0<1;1,0>:ud  {A@1}
(W)     mov (2|M0)               r88.0<1>:ud   r87.2<1;1,0>:ud                    {A@1}
(W)     sel (2|M0)    (lt)f1.0   r87.0<1>:ud   r87.0<1;1,0>:ud   r88.0<1;1,0>:ud  {A@1}
(W)     mov (1|M0)               r88.0<1>:ud   r87.1<0;1,0>:ud                    {A@1}
(W)     sel (1|M0)    (lt)f1.0   r87.0<1>:ud   r87.0<0;1,0>:ud   r88.0<0;1,0>:ud  {A@1}
        cmp (8|M0)    (ne)f1.0   null<1>:ud    r84.0<1;1,0>:ud   r87.0<0;1,0>:ud  {A@1}
(f1.0)  mov (8|M0)               r85.0<1>:ud   0xFFFFFFFF:ud                      {A@1}
(W)     mov (4|M0)               r88.0<1>:ud   r85.4<1;1,0>:ud                    {A@1}
(W)     sel (4|M0)    (lt)f1.0   r88.0<1>:ud   r88.0<1;1,0>:ud   r85.0<1;1,0>:ud  {A@1}
(W)     mov (2|M0)               r89.0<1>:ud   r88.2<1;1,0>:ud                    {A@1}
(W)     sel (2|M0)    (lt)f1.0   r88.0<1>:ud   r88.0<1;1,0>:ud   r89.0<1;1,0>:ud  {A@1}
(W)     mov (1|M0)               r89.0<1>:ud   r88.1<0;1,0>:ud                    {A@1}
(W)     sel (1|M0)    (lt)f1.0   r88.0<1>:ud   r88.0<0;1,0>:ud   r89.0<0;1,0>:ud  {A@1}
(W)     mov (1|M0)               r84.0<1>:ud   r87.0<0;1,0>:ud                    {A@1}
(W)     mov (1|M0)               r85.0<1>:ud   r88.0<0;1,0>:ud                    {A@1}
        sync.nop                             null                             {A@1}
(W)     send.slm (1|M0)          null     r120    r84:1   0x0            0x02008504           {A@1,$3} // store.slm.d32x1t.a32
(W)     send.slm (1|M0)          null     r121    r85:1   0x0            0x02008504           {A@1,$4} // store.slm.d32x1t.a32
        sync.allrd                           ($3,$4)
(W)     send.slm (1|M0)          r2       r25     null:0  0x0            0x0210001F           {$6} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {A@1}
(W)     mov (2|M0)               r3.10<1>:ub   r25.11<0;1,0>:ub                 {A@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$6.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$7} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     send.slm (1|M0)          r88      r123    null:0  0x0            0x0240E500           {A@1,$8} // load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r92      r124    null:0  0x0            0x0240E500           {A@1,$9} // load.slm.d32x32t.a32
        sync.allwr                           ($8,$9)
// M: the lowest of the 32 keys.
(W)     sel (8|M0)    (lt)f1.0   r84.0<1>:ud   r88.0<1;1,0>:ud   r89.0<1;1,0>:ud  {A@1}
(W)     sel (8|M0)    (lt)f1.0   r84.0<1>:ud   r84.0<1;1,0>:ud   r90.0<1;1,0>:ud  {A@1}
(W)     sel (8|M0)    (lt)f1.0   r84.0<1>:ud   r84.0<1;1,0>:ud   r91.0<1;1,0>:ud  {A@1}
(W)     mov (4|M0)               r85.0<1>:ud   r84.4<1;1,0>:ud                    {A@1}
(W)     sel (4|M0)    (lt)f1.0   r84.0<1>:ud   r84.0<1;1,0>:ud   r85.0<1;1,0>:ud  {A@1}
(W)     mov (2|M0)               r85.0<1>:ud   r84.2<1;1,0>:ud                    {A@1}
(W)     sel (2|M0)    (lt)f1.0   r84.0<1>:ud   r84.0<1;1,0>:ud   r85.0<1;1,0>:ud  {A@1}
(W)     mov (1|M0)               r85.0<1>:ud   r84.1<0;1,0>:ud                    {A@1}
(W)     sel (1|M0)    (lt)f1.0   r84.0<1>:ud   r84.0<0;1,0>:ud   r85.0<0;1,0>:ud  {A@1}
(W)     mov (1|M0)               r41.5<1>:ud   r84.0<0;1,0>:ud                    {A@1}
(W)     cmp (1|M0)    (eq)f1.0   null<1>:ud    r41.5<0;1,0>:ud   0xFFFFFFFF:ud    {A@1}
(W&f1.0) jmpi                                PUBLISH
// The victim: the lowest slot among the threads that have M. Its word carries the owner.
(W)     cmp (16|M0)   (ne)f1.0   null<1>:ud    r88.0<1;1,0>:ud   r41.5<0;1,0>:ud  {A@1}
(W)     cmp (16|M16)  (ne)f1.0   null<1>:ud    r90.0<1;1,0>:ud   r41.5<0;1,0>:ud  {A@1}
(W&f1.0) mov (16|M0)             r92.0<1>:ud   0xFFFFFFFF:ud                      {A@1}
(W&f1.0) mov (16|M16)            r94.0<1>:ud   0xFFFFFFFF:ud                      {A@1}
(W)     sel (16|M0)   (lt)f1.0   r92.0<1>:ud   r92.0<1;1,0>:ud   r94.0<1;1,0>:ud  {A@1}
(W)     sel (8|M0)    (lt)f1.0   r92.0<1>:ud   r92.0<1;1,0>:ud   r93.0<1;1,0>:ud  {A@1}
(W)     mov (4|M0)               r93.0<1>:ud   r92.4<1;1,0>:ud                    {A@1}
(W)     sel (4|M0)    (lt)f1.0   r92.0<1>:ud   r92.0<1;1,0>:ud   r93.0<1;1,0>:ud  {A@1}
(W)     mov (2|M0)               r93.0<1>:ud   r92.2<1;1,0>:ud                    {A@1}
(W)     sel (2|M0)    (lt)f1.0   r92.0<1>:ud   r92.0<1;1,0>:ud   r93.0<1;1,0>:ud  {A@1}
(W)     mov (1|M0)               r93.0<1>:ud   r92.1<0;1,0>:ud                    {A@1}
(W)     sel (1|M0)    (lt)f1.0   r92.0<1>:ud   r92.0<0;1,0>:ud   r93.0<0;1,0>:ud  {A@1}
(W)     shr (1|M0)               r41.7<1>:ud   r92.0<0;1,0>:ud   16:uw            {A@1}
(W)     and (1|M0)               r43.0<1>:ud   r92.0<0;1,0>:ud   0xFFFF:ud        {A@1}
// The thread that holds the victim takes it out of its keys.
(W)     add (1|M0)               r43.6<1>:ud   r41.7<0;1,0>:ud   -r40.3<0;1,0>:d  {A@1}
(W)     cmp (1|M0)    (lt)f1.0   null<1>:ud    r43.6<0;1,0>:ud   r40.2<0;1,0>:ud  {A@1}
(W)     and (1|M0)               r43.5<1>:ud   r43.6<0;1,0>:ud   255:ud           {A@1}
(W)     shl (1|M0)               r43.5<1>:ud   r43.5<0;1,0>:ud   2:ud             {A@1}
(W)     add (1|M0)               a0.1<1>:uw    r43.10<0;1,0>:uw  2048:uw          {A@1}
(W&f1.0) mov (1|M0)              r[a0.1,0]<1>:ud 0xFFFFFFFF:ud                    {A@1}
// The miss of this round's rank gets the slot, one-based.
        cmp (8|M0)    (eq)f1.0   null<1>:d     r42.0<1;1,0>:d    r41.0<0;1,0>:d   {A@1}
(f1.0)  add (8|M0)               r38.0<1>:d    r41.7<0;1,0>:d    1:w              {A@1}
// held[] and the blocked members change only when a prompt piece takes another's slot or an empty one.
(W)     cmp (1|M0)    (ne)f1.0   null<1>:ud    r6.0<0;1,0>:ud    0:ud             {A@1}
(W&f1.0) jmpi                                NEXT
(W)     add (1|M0)               r43.6<1>:ud   r43.0<0;1,0>:ud   0xFFFFFFFF:ud    {A@1}
(W)     shr (1|M0)               r43.6<1>:ud   r43.6<0;1,0>:ud   8:ud             {A@1}
(W)     cmp (1|M0)    (eq)f1.0   null<1>:ud    r43.6<0;1,0>:ud   r40.5<0;1,0>:ud  {A@1}
(W&f1.0) jmpi                                NEXT
(W)     mov (1|M0)               r43.4<1>:ud   r41.2<0;1,0>:ud                    {A@1}
(W)     cmp (1|M0)    (ge)f1.0   null<1>:ud    r43.6<0;1,0>:ud   r40.6<0;1,0>:ud  {A@1}
(W&f1.0) jmpi                                OWN
// held[who]--, and who is blocked once it is down to the share.
(W)     shl (1|M0)               r43.5<1>:ud   r43.6<0;1,0>:ud   2:ud             {A@1}
(W)     add (1|M0)               a0.0<1>:uw    r43.10<0;1,0>:uw  1408:uw          {A@1}
(W)     add (1|M0)               r43.5<1>:ud   r[a0.0,0]<0;1,0>:ud 0xFFFFFFFF:ud  {A@1}
(W)     mov (1|M0)               r[a0.0,0]<1>:ud r43.5<0;1,0>:ud                  {A@1}
(W)     cmp (1|M0)    (le)f1.0   null<1>:ud    r43.5<0;1,0>:ud   r41.3<0;1,0>:ud  {A@1}
(W)     mov (1|M0)               r43.5<1>:ud   1:ud
(W)     shl (1|M0)               r43.5<1>:ud   r43.5<0;1,0>:ud   r43.6<0;1,0>:ud  {A@1}
(W&f1.0) or (1|M0)               r41.2<1>:ud   r41.2<0;1,0>:ud   r43.5<0;1,0>:ud  {A@1}
OWN:
// held[member]++, and everyone else is blocked once it reaches the share.
(W)     shl (1|M0)               r43.5<1>:ud   r40.5<0;1,0>:ud   2:ud             {A@1}
(W)     add (1|M0)               a0.0<1>:uw    r43.10<0;1,0>:uw  1408:uw          {A@1}
(W)     add (1|M0)               r43.5<1>:ud   r[a0.0,0]<0;1,0>:ud 1:ud           {A@1}
(W)     mov (1|M0)               r[a0.0,0]<1>:ud r43.5<0;1,0>:ud                  {A@1}
(W)     cmp (1|M0)    (ge)f1.0   null<1>:ud    r43.5<0;1,0>:ud   r41.3<0;1,0>:ud  {A@1}
(W&f1.0) mov (1|M0)              r41.2<1>:ud   r43.2<0;1,0>:ud                    {A@1}
(W)     xor (1|M0)               r43.7<1>:ud   r41.2<0;1,0>:ud   r43.4<0;1,0>:ud  {A@1}
NEXT:
(W)     add (1|M0)               r41.0<1>:ud   r41.0<0;1,0>:ud   1:ud             {A@1}
(W)     cmp (1|M0)    (lt)f1.0   null<1>:ud    r41.0<0;1,0>:ud   r41.1<0;1,0>:ud  {A@1}
(W&f1.0) jmpi                                ROUND
PUBLISH:
        sync.allwr
        sync.allrd
(f0.1)  goto (8|M0)                          L4848                  L4848
L4616:
        add (8|M0)               r8.0<1>:d     r42.0<1;1,0>:d    2:w               {Compacted,A@1}
        add (8|M0)               r17.0<1>:d    r42.0<1;1,0>:d    512:w               {Compacted}
        shl (8|M0)               r9.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@2}
        shl (8|M0)               r18.0<1>:d    r17.0<1;1,0>:d    2:w               {Compacted,I@2}
        addc (8|M0)              r10.0<1>:ud   r9.0<1;1,0>:ud    r5.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,A@1}
        addc (8|M0)              r19.0<1>:ud   r18.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              {A@1}
        shr (8|M0)               r17.0<1>:ud   r17.0<1;1,0>:ud   30:w
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,A@1}
        add3 (8|M0)              r15.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r5.3<0>:ud       {A@1}
        add3 (8|M0)              r23.1<2>:ud   r22.0<1;0>:ud     r17.0<1;0>:ud     r4.5<0>:ud       {A@1}
        mov (8|M0)               r15.0<2>:d    r10.0<1;1,0>:d                   {A@1}
        mov (8|M0)               r23.0<2>:d    r19.0<1;1,0>:d                   {A@1}
// Pack the one-based destination slot above the expert ID for host paging.
// The second store still writes the unmodified ID to the device fill plan.
        shl (8|M0)               r52.0<1>:ud   r38.0<1;1,0>:ud   16:w              {A@1}
        or (8|M0)                r52.0<1>:ud   r52.0<1;1,0>:ud   r26.0<1;1,0>:ud   {A@1}
        send.ugm (8|M0)          null     r15     r52:1   0x0            0x04000584           {A@1,$8} // wr:2+1, rd:0; store.ugm.d32.a64
        send.ugm (8|M0)          null     r23     r26:1   0x0            0x04000584           {A@1,$9} // wr:2+1, rd:0; store.ugm.d32.a64
L4848:
        join (8|M0)                          L4864
L4864:
(W)     mov (1|M0)               r39.3<1>:d    r4.4<0;1,0>:d                    {A@1}
        cmp (8|M0)    (eq)f1.1   null<1>:d     r37.0<1;1,0>:d    0:w              {A@1}
        addc (8|M0)              r7.0<1>:ud    r39.3<0;1,0>:ud   r28.0<1;1,0>:ud  {AccWrEn,A@1}
(W)     mov (1|M0)               r39.4<1>:d    r4.5<0;1,0>:d
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {A@1}
(W)     addc (1|M0)              r12.0<1>:ud   r39.3<0;1,0>:ud   0x400:ud              {AccWrEn,A@1}
(~f1.1) sel (8|M0)               r3.0<1>:d     r38.0<1;1,0>:d    0:w               {A@1}
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {A@1}
// The first store above may not have read its addresses in r15-16 yet.
        sync.nop                             null                             {$8.src}
        addc (8|M0)              r15.0<1>:ud   r12.0<0;1,0>:ud   r28.0<1;1,0>:ud  {AccWrEn,A@1}
(W)     mov (1|M0)               f1.1<1>:uw    r39.1<0;1,0>:uw                  {A@1}
(W)     add (1|M0)               r14.0<1>:ud   r13.0<0;1,0>:ud   r39.4<0;1,0>:ud  {A@1}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {A@1}
        add (8|M0)               r2.0<1>:d     r28.0<1;1,0>:d    4096:w           {A@1}
        add (8|M0)               r11.0<1>:d    r42.0<1;1,0>:d    1:w               {A@1}
        add (8|M0)               r9.1<2>:ud    r8.0<1;1,0>:ud    r39.4<0;1,0>:ud  {A@1}
        add (8|M0)               r17.1<2>:ud   r16.0<1;1,0>:ud   r14.0<0;1,0>:ud  {A@1}
(f0.1)  mov (8|M0)               r11.0<1>:d    0:w                              {A@1}
        mov (8|M0)               r9.0<2>:d     r7.0<1;1,0>:d                    {A@1}
        mov (8|M0)               r17.0<2>:d    r15.0<1;1,0>:d                   {A@1}
        send.slm (8|M0)          null     r2      r38:1   0x0            0x02000504           {A@1,$10} // wr:1+1, rd:0; store.slm.d32.a32
        send.ugm (8|M0)          null     r9      r3:1    0x0            0x04000584           {A@1,$11} // wr:2+1, rd:0; store.ugm.d32.a64
        send.ugm (8|M0)          null     r17     r11:1   0x0            0x04000584           {A@1,$13} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L5616                  L5616
L5192:
(W)     mov (1|M0)               r2.0<1>:f     0x10001400:f                               {$10.src}
(W)     addc (1|M0)              r3.0<1>:ud    r39.3<0;1,0>:ud   0xC00:ud              {AccWrEn,$11.src}
        sync.nop                             null                             {Compacted,A@1}
(W)     send.slm (1|M0)          r49      r2      null:0  0x0            0x02108500           {$14} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (2|M0)               r11.0<1>:f    r5.0<1;1,0>:f                    {Compacted,$13.src}
(W)     mov (1|M0)               r8.0<2>:f     r3.0<0;1,0>:f                    {Compacted,A@1}
(W)     add (1|M0)               r8.1<2>:ud    r7.0<0;1,0>:ud    r39.4<0;1,0>:ud  {A@1}
(W)     cmp (1|M0)    (eq)f1.0   r9.0<1>:d     r49.0<0;1,0>:d    0:w               {$14.dst}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r49.0<0;1,0>:d    0:w              {A@1}
(W)     send.ugm (1|M0)          null     r8      r49:1   0x0            0x02008584           {A@1,$15} // wr:1+1, rd:0; store.ugm.d32x1t.a64
(W)     mov (1|M0)               r10.0<1>:d    -r9.0<0;1,0>:d                   {A@1}
(W)     send.ugm (1|M0)          null     r11     r10:1   0x0            0x02008584           {A@1,$1} // wr:1+1, rd:0; store.ugm.d32x1t.a64
(f0.0)  goto (8|M0)                          L5456                  L5456
L5384:
(W)     mov (1|M0)               r2.0<1>:d     r5.4<0;1,0>:d
(W)     mov (1|M0)               r2.1<1>:d     r49.0<0;1,0>:d
(W)     mov (2|M0)               r3.0<1>:ud    r5.2<1;1,0>:ud
(W)     mov (2|M0)               r7.0<1>:f     r2.0<1;1,0>:f                    {Compacted,A@1}
(W)     send.ugm (1|M0)          null     r3      r7:1    0x0            0x02009584           {A@1,$3} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L5456:
        join (8|M0)                          L5616
L5472:
L5616:
        join (8|M0)                          L5632
L5632:
        sync.allwr                           ($0,$2)
        sync.nop                             null                             {Compacted,$10.src}
(W)     send.slm (1|M0)          r2       r25     null:0  0x0            0x0210001F           {$7} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$7.dst}
        sync.allrd                           ($3,$11)
(W)     send.ugm (1|M0)          r3       r25     null:0  0x0            0x0210001F           {$8} // wr:1+0, rd:1; fence.ugm.none.group
(W)     mov (1|M0)               r7.2<1>:f     0.0:f                               {Compacted,A@1}
(W)     mov (2|M0)               r7.10<1>:ub   r25.11<0;1,0>:ub                 {A@1}
(W)     mov (8|M0)               null<1>:ud    r3.0<1;1,0>:ud                   {$8.dst}
(W)     send.gtwy (1|M0)         null     r7      null:0  0x0            0x02000004           {A@2,$10} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
// Every score of this layer decays by 2^(-1/16) on each call, so it halves in 16 calls, and an expert the call
// uses adds its weight: 1 for routes (rows set), and for counts the share of the piece's rows that picked it,
// count * used / sum of the counts, at most 1. state[(members+member)*256 + e] holds expert e's score.
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r5.5<0;1,0>:ud    r26.0<1;1,0>:ud  {A@1}
(~f0.1) goto (8|M0)                          L6024                  L6024
L5840:
        sync.allrd                           ($10,$15)
(W)     send.slm (1|M0)          r57      r56     null:0  0x0            0x02108500           {A@1,$0} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {$0.dst}
(W)     mov (1|M0)               r58.0<1>:f    r57.0<0;1,0>:ud                    {A@1}
        sync.nop                             null                             {A@1}
(W)     math.inv (1|M0)          r59.0<1>:f    r58.0<0;1,0>:f                     {$4}
// A float instruction reads from the lane positions it writes, so used moves to element 0 first.
(W)     mov (1|M0)               r60.0<1>:ud   r5.6<0;1,0>:ud                     {A@1}
(W)     mov (1|M0)               r60.0<1>:f    r60.0<0;1,0>:ud                    {A@1}
        sync.nop                             null                             {$4.dst}
(W)     mul (1|M0)               r60.0<1>:f    r60.0<0;1,0>:f    r59.0<0;1,0>:f   {A@1}
        mov (8|M0)               r61.0<1>:ud   r60.0<0;1,0>:ud                    {A@1}
        cmp (8|M0)    (ne)f1.0   null<1>:d     r6.0<0;1,0>:d     0:w              {A@1}
(f1.0)  mov (8|M0)               r61.0<1>:f    0x3F800000:f                       {A@1}
        mov (8|M0)               r55.0<1>:f    r37.0<1;1,0>:ud                    {A@1}
        mul (8|M0)               r55.0<1>:f    r55.0<1;1,0>:f    r61.0<1;1,0>:f   {A@1}
        sel (8|M0)    (lt)f1.0   r55.0<1>:f    r55.0<1;1,0>:f    0x3F800000:f     {A@1}
// &state[(members+member)*256 + x]
(W)     add (1|M0)               r49.1<1>:ud   r40.6<0;1,0>:ud   r40.5<0;1,0>:ud  {A@1}
(W)     shl (1|M0)               r49.1<1>:ud   r49.1<0;1,0>:ud   10:ud            {A@1}
(W)     addc (1|M0)              r2.0<1>:ud    r4.2<0;1,0>:ud    r49.1<0;1,0>:ud  {AccWrEn,A@1}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                   {A@1}
(W)     add (1|M0)               r50.0<1>:ud   r3.0<0;1,0>:ud    r4.3<0;1,0>:ud   {A@1}
        addc (8|M0)              r7.0<1>:ud    r2.0<0;1,0>:ud    r28.0<1;1,0>:ud  {AccWrEn,A@1}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                   {A@1}
        add (8|M0)               r19.1<2>:ud   r8.0<1;1,0>:ud    r50.0<0;1,0>:ud  {A@1}
        mov (8|M0)               r19.0<2>:d    r7.0<1;1,0>:d                      {A@1}
        send.ugm (8|M0)          r53      r19     null:0  0x0            0x04100580           {A@1,$1} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r54.0<1>:f    r53.0<1;1,0>:f    0x3F75257D:f     {A@1}
        cmp (8|M0)    (ne)f1.0   null<1>:d     r37.0<1;1,0>:d    0:w              {A@1}
(f1.0)  add (8|M0)               r54.0<1>:f    r54.0<1;1,0>:f    r55.0<1;1,0>:f   {A@1}
        send.ugm (8|M0)          null     r19     r54:1   0x0            0x04000584           {A@1,$3} // wr:2+1, rd:0; store.ugm.d32.a64
L6024:
        join (8|M0)                          L6040
L6040:
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r5.6<0;1,0>:ud    r26.0<1;1,0>:ud  {A@1}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:d     r6.0<0;1,0>:d     1:w
(~f0.0) goto (8|M0)                          L6288                  L6288
L6088:
        addc (8|M0)              r2.0<1>:ud    r4.0<0;1,0>:ud    r28.0<1;1,0>:ud  {AccWrEn,A@1}
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {A@1}
        sync.nop                             null                             {Compacted,$1.src}
        sync.allrd                           ($13)
        addc (8|M0)              r11.0<1>:ud   r4.6<0;1,0>:ud    r28.0<1;1,0>:ud  {AccWrEn,A@1}
        sync.allrd                           ($6,$10,$15)
        add (8|M0)               r7.1<2>:ud    r3.0<1;1,0>:ud    r4.1<0;1,0>:ud   {A@1}
        mov (8|M0)               r7.0<2>:d     r2.0<1;1,0>:d                    {A@1}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {A@1}
        send.ugm (8|M0)          r9       r7      null:0  0x0            0x04100580           {A@1,$4} // wr:2+0, rd:1; load.ugm.d32.a64
        add (8|M0)               r13.1<2>:ud   r12.0<1;1,0>:ud   r4.7<0;1,0>:ud   {A@1}
        mov (8|M0)               r13.0<2>:d    r11.0<1;1,0>:d                   {A@1}
        shl (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     2:w               {Compacted,$4.dst}
// where[e] (at e*4) is zero only for an expert being loaded. r64 on are used nowhere above.
        send.slm (8|M0)          r64      r9      null:0  0x0            0x02100500           {A@1,$5} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r65.0<1>:d    r9.0<1;1,0>:d     4096:w               {A@1}
        send.slm (8|M0)          r10      r65     null:0  0x0            0x02100500           {A@1,$7} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    -1:w               {Compacted,$7.dst}
        send.ugm (8|M0)          null     r13     r10:1   0x0            0x04000584           {A@1,$8} // wr:2+1, rd:0; store.ugm.d32.a64
// slots[16 + x] lists the cached routes, slots[32 + x] the loaded ones; ~0 is "not in this list".
        cmp (8|M0)    (ne)f0.0   null<1>:d     r64.0<1;1,0>:d    0:w               {$5.dst}
(f0.0)  sel (8|M0)               r66.0<1>:d    r10.0<1;1,0>:d    -1:w               {A@1}
(~f0.0) sel (8|M0)               r67.0<1>:d    r10.0<1;1,0>:d    -1:w               {A@1}
        add (8|M0)               r68.0<1>:d    r28.0<1;1,0>:d    64:w               {A@1}
        addc (8|M0)              r69.0<1>:ud   r4.6<0;1,0>:ud    r68.0<1;1,0>:ud    {AccWrEn,A@1}
        mov (8|M0)               r70.0<1>:ud   acc0.0<1;1,0>:ud                   {A@1}
        add (8|M0)               r72.1<2>:ud   r70.0<1;1,0>:ud   r4.7<0;1,0>:ud     {A@1}
        mov (8|M0)               r72.0<2>:d    r69.0<1;1,0>:d                       {A@1}
        send.ugm (8|M0)          null     r72     r66:1   0x0            0x04000584           {A@1,$9} // wr:2+1, rd:0; store.ugm.d32.a64
// A 64-bit address fills two registers (r72, r73), which the send above may still be reading.
        add (8|M0)               r76.0<1>:d    r28.0<1;1,0>:d    128:w              {A@1}
        addc (8|M0)              r77.0<1>:ud   r4.6<0;1,0>:ud    r76.0<1;1,0>:ud    {AccWrEn,A@1}
        mov (8|M0)               r78.0<1>:ud   acc0.0<1;1,0>:ud                   {A@1}
        add (8|M0)               r80.1<2>:ud   r78.0<1;1,0>:ud   r4.7<0;1,0>:ud     {A@1}
        mov (8|M0)               r80.0<2>:d    r77.0<1;1,0>:d                       {A@1}
        send.ugm (8|M0)          null     r80     r67:1   0x0            0x04000584           {A@1,$10} // wr:2+1, rd:0; store.ugm.d32.a64
L6288:
        join (8|M0)                          L6304
L6304:
(W)     mov (8|M0)               r127.0<1>:f   r25.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L6328:
(W)     mov (16|M0)              null<1>:ud    0x97804177:ud
(W)     mov (16|M0)              null<1>:ud    0xEB052FFB:ud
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
