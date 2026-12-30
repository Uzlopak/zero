// The 16 best of a row's candidate lists: cand_ids / cand_scores hold, a row, groups lists of 16 (id, score) from
// dflash2_topk_ze, each list best first, equal scores by the lower id first. Out: ids / scores, 16 a row, in the same
// order. groups is at most 32. Grid (rows), group 8: one thread a row.
//
// A merge of the sorted lists: lane l holds the head of list l (its best entry not yet taken). 16 rounds take the best
// head, equal scores by the lower id. Each lane also holds the entry after its head, so that the load of a new one is
// not needed before the next round. No jump depends on the data, so the threads of a fused pair always agree. Lanes
// from groups up hold -inf with id 0xffffffff, the empty entry; a list's own lane is lower, so it wins ties with them.
//
// Payload: r4.4 ids, r4.6 scores (64 bits each), r5.0 groups, r5.1 / r5.2 surface offsets of cand_ids / cand_scores,
// r0.1 row. Registers: heads r40-43 scores, r44-47 ids; the entries after them r68-71, r72-75; r48-51 their byte
// offsets; outputs r64-65 scores, r66-67 ids. r7.0 round, r7.3 its bit, r7.4 best score, r7.5 its id, r8.0 the
// winner's lane bit (f1.0 lanes 0-15, f1.1 lanes 16-31).
L0:
(W)     mov (8|M0)               r4.0<1>:ud    r1.0<1;1,0>:ud
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
// Every head and every entry after it: empty.
(W)     mov (16|M0)              r40.0<1>:f    -inf:f                              {A@1}
(W)     mov (16|M0)              r42.0<1>:f    -inf:f
(W)     mov (16|M0)              r44.0<1>:ud   0xFFFFFFFF:ud
(W)     mov (16|M0)              r46.0<1>:ud   0xFFFFFFFF:ud
(W)     mov (8|M0)               r6.0<1>:uw    0x76543210:uv
(W)     add (8|M0)               r6.8<1>:uw    r6.0<1;1,0>:uw    8:uw                {A@1}
        sync.nop                             null                             {Compacted,$0.dst}
// f1.0 / f1.1: the lanes that have a list.
(W)     add (16|M0)              r30.0<1>:uw   r6.0<1;1,0>:uw    16:uw             {A@1}
(W)     cmp (16|M0)   (lt)f1.0   null<1>:ud    r6.0<1;1,0>:uw    r5.0<0;1,0>:uw
(W)     cmp (16|M0)   (lt)f1.1   null<1>:ud    r30.0<1;1,0>:uw   r5.0<0;1,0>:uw    {A@1}
// The byte offset of each lane's list in the surface: (row * groups + lane) * 64, and list 0 for a lane without one.
(W)     mul (1|M0)               r7.1<1>:ud    r0.1<0;1,0>:ud    r5.0<0;1,0>:uw
(W)     shl (1|M0)               r7.1<1>:ud    r7.1<0;1,0>:ud    6:w               {I@1}
(W)     shl (16|M0)              r48.0<1>:ud   r6.0<1;1,0>:uw    6:w
(W)     shl (16|M0)              r50.0<1>:ud   r30.0<1;1,0>:uw   6:w
(W&~f1.0) mov (16|M0)            r48.0<1>:ud   0x0:ud                              {A@1}
(W&~f1.1) mov (16|M0)            r50.0<1>:ud   0x0:ud                              {A@1}
(W)     add (16|M0)              r48.0<1>:ud   r48.0<1;1,0>:ud   r7.1<0;1,0>:ud    {A@1}
(W)     add (16|M0)              r50.0<1>:ud   r50.0<1;1,0>:ud   r7.1<0;1,0>:ud    {A@1}
// Entry 0 of every list, copied to the heads of the lanes that have one; then entry 1, the entry after the head.
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                       {A@1}
(W)     send.ugm (16|M0)         r68      r48     null:0  a0.0        0x24280500           {ExBSO,A@1,$4} // load.ugm.d32.a32.ca.ca.bss[a0.0]
(W)     send.ugm (16|M0)         r70      r50     null:0  a0.0        0x24280500           {ExBSO,A@1,$5} // load.ugm.d32.a32.ca.ca.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.1<0;1,0>:d                       {A@1}
(W)     send.ugm (16|M0)         r72      r48     null:0  a0.0        0x24280500           {ExBSO,A@1,$6} // load.ugm.d32.a32.ca.ca.bss[a0.0]
(W)     send.ugm (16|M0)         r74      r50     null:0  a0.0        0x24280500           {ExBSO,A@1,$7} // load.ugm.d32.a32.ca.ca.bss[a0.0]
        sync.allwr                           ($4,$5,$6,$7)
(W&f1.0) mov (16|M0)             r40.0<1>:f    r68.0<1;1,0>:f                      {A@1}
(W&f1.1) mov (16|M0)             r42.0<1>:f    r70.0<1;1,0>:f                      {A@1}
(W&f1.0) mov (16|M0)             r44.0<1>:ud   r72.0<1;1,0>:ud                     {A@1}
(W&f1.1) mov (16|M0)             r46.0<1>:ud   r74.0<1;1,0>:ud                     {A@1}
(W&f1.0) add (16|M0)             r48.0<1>:ud   r48.0<1;1,0>:ud   4:uw              {A@1}
(W&f1.1) add (16|M0)             r50.0<1>:ud   r50.0<1;1,0>:ud   4:uw              {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                       {A@1}
(W)     send.ugm (16|M0)         r68      r48     null:0  a0.0        0x24280500           {ExBSO,A@1,$4} // load.ugm.d32.a32.ca.ca.bss[a0.0]
(W)     send.ugm (16|M0)         r70      r50     null:0  a0.0        0x24280500           {ExBSO,A@1,$5} // load.ugm.d32.a32.ca.ca.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.1<0;1,0>:d                       {A@1}
(W)     send.ugm (16|M0)         r72      r48     null:0  a0.0        0x24280500           {ExBSO,A@1,$6} // load.ugm.d32.a32.ca.ca.bss[a0.0]
(W)     send.ugm (16|M0)         r74      r50     null:0  a0.0        0x24280500           {ExBSO,A@1,$7} // load.ugm.d32.a32.ca.ca.bss[a0.0]
(W)     mov (1|M0)               r7.0<1>:ud    0:ud
// The bit starts one place before bit 0, as each round turns it first.
(W)     mov (1|M0)               r7.3<1>:ud    0x80000000:ud
LRound:
// The best score of the 32 heads. Between its steps, what later steps start from: the round's bit, the ids of no head
// (r24, r26) and the score bits of no head (r20, r22), so that the thread does not wait for one result at a time.
(W)     sel (8|M0)    (ge)f0.0   r30.0<1>:f    r40.0<1;1,0>:f    r42.0<1;1,0>:f   {A@1}
(W)     sel (8|M0)    (ge)f0.0   r38.0<1>:f    r41.0<1;1,0>:f    r43.0<1;1,0>:f   {A@1}
(W)     mov (16|M0)              r24.0<1>:ud   0xFFFFFFFF:ud
(W)     mov (16|M0)              r26.0<1>:ud   0xFFFFFFFF:ud
(W)     sel (8|M0)    (ge)f0.0   r32.0<1>:f    r30.0<1;1,0>:f    r38.0<1;1,0>:f   {A@1}
(W)     rol (1|M0)               r7.3<1>:ud    r7.3<0;1,0>:ud    1:uw
(W)     mov (4|M0)               r38.0<1>:ud   r32.4<1;1,0>:ud                     {A@1}
(W)     mov (16|M0)              r20.0<1>:ud   0x0:ud
(W)     sel (4|M0)    (ge)f0.0   r34.0<1>:f    r32.0<1;1,0>:f    r38.0<1;1,0>:f   {A@1}
(W)     mov (16|M0)              r22.0<1>:ud   0x0:ud
(W)     mov (2|M0)               r38.0<1>:ud   r34.2<1;1,0>:ud                     {A@1}
(W)     sel (2|M0)    (ge)f0.0   r35.0<1>:f    r34.0<1;1,0>:f    r38.0<1;1,0>:f   {A@1}
(W)     sel (1|M0)    (ge)f0.0   r7.4<1>:f     r35.0<0;1,0>:f    r35.1<0;1,0>:f   {A@1}
// The lowest id among the heads that hold it.
(W)     cmp (16|M0)   (eq)f0.0   null<1>:f     r40.0<1;1,0>:f    r7.4<0;1,0>:f    {A@1}
(W)     cmp (16|M0)   (eq)f0.1   null<1>:f     r42.0<1;1,0>:f    r7.4<0;1,0>:f    {A@1}
(W&f0.0) mov (16|M0)             r24.0<1>:ud   r44.0<1;1,0>:ud                     {A@1}
(W&f0.1) mov (16|M0)             r26.0<1>:ud   r46.0<1;1,0>:ud                     {A@1}
(W)     sel (8|M0)    (lt)f1.0   r30.0<1>:ud   r24.0<1;1,0>:ud   r26.0<1;1,0>:ud  {A@1}
(W)     sel (8|M0)    (lt)f1.0   r38.0<1>:ud   r25.0<1;1,0>:ud   r27.0<1;1,0>:ud  {A@1}
(W)     sel (8|M0)    (lt)f1.0   r32.0<1>:ud   r30.0<1;1,0>:ud   r38.0<1;1,0>:ud  {A@1}
(W)     sel (4|M0)    (lt)f1.0   r34.0<1>:ud   r32.0<1;1,0>:ud   r32.4<1;1,0>:ud  {A@1}
(W)     sel (2|M0)    (lt)f1.0   r35.0<1>:ud   r34.0<1;1,0>:ud   r34.2<1;1,0>:ud  {A@1}
(W)     sel (1|M0)    (lt)f1.0   r7.5<1>:ud    r35.0<0;1,0>:ud   r35.1<0;1,0>:ud  {A@1}
// One winner: the lowest lane with that score and id. f1.0 / f1.1 = its bit.
(W&f0.0) cmp (16|M0)  (eq)f0.0   null<1>:ud    r44.0<1;1,0>:ud   r7.5<0;1,0>:ud   {A@1}
(W&f0.1) cmp (16|M0)  (eq)f0.1   null<1>:ud    r46.0<1;1,0>:ud   r7.5<0;1,0>:ud   {A@1}
(W)     mov (1|M0)               r8.0<1>:uw    f0.0<0;1,0>:uw                      {A@1}
(W)     mov (1|M0)               r8.1<1>:uw    f0.1<0;1,0>:uw
(W)     mov (1|M0)               r8.1<1>:d     -r8.0<0;1,0>:d                      {A@1}
(W)     and (1|M0)               r8.0<1>:ud    r8.0<0;1,0>:ud    r8.1<0;1,0>:ud   {A@1}
(W)     mov (1|M0)               f1.0<1>:uw    r8.0<0;1,0>:uw                      {A@1}
(W)     mov (1|M0)               f1.1<1>:uw    r8.1<0;1,0>:uw                      {A@1}
// Its score's own bits (-0 and +0 compare equal), by an OR over the lanes with all others zero; its id is r7.5.
(W&f1.0) mov (16|M0)             r20.0<1>:ud   r40.0<1;1,0>:ud                     {A@1}
(W&f1.1) mov (16|M0)             r22.0<1>:ud   r42.0<1;1,0>:ud                     {A@1}
(W)     or (8|M0)                r30.0<1>:ud   r20.0<1;1,0>:ud   r22.0<1;1,0>:ud  {A@1}
(W)     or (8|M0)                r38.0<1>:ud   r21.0<1;1,0>:ud   r23.0<1;1,0>:ud  {A@1}
(W)     or (8|M0)                r32.0<1>:ud   r30.0<1;1,0>:ud   r38.0<1;1,0>:ud  {A@1}
(W)     or (4|M0)                r34.0<1>:ud   r32.0<1;1,0>:ud   r32.4<1;1,0>:ud  {A@1}
(W)     or (2|M0)                r35.0<1>:ud   r34.0<1;1,0>:ud   r34.2<1;1,0>:ud  {A@1}
(W)     or (1|M0)                r7.6<1>:ud    r35.0<0;1,0>:ud   r35.1<0;1,0>:ud  {A@1}
// :uw counts words, so r7.6:uw is the low half of r7.3, the round's bit.
(W)     mov (1|M0)               f0.1<1>:uw    r7.6<0;1,0>:uw
(W&f0.1) mov (16|M0)             r64.0<1>:ud   r7.6<0;1,0>:ud                      {A@1}
(W&f0.1) mov (16|M0)             r66.0<1>:ud   r7.5<0;1,0>:ud                      {A@1}
(W)     cmp (1|M0)    (lt)f0.0   null<1>:ud    r7.0<0;1,0>:ud    15:uw
(W&~f0.0) jmpi                                LDone
// The winner's lane takes the entry after its head, and asks for the one behind that.
        sync.allwr                           ($4,$5,$6,$7)
(W&f1.0) mov (16|M0)             r40.0<1>:f    r68.0<1;1,0>:f                      {A@1}
(W&f1.1) mov (16|M0)             r42.0<1>:f    r70.0<1;1,0>:f                      {A@1}
(W&f1.0) mov (16|M0)             r44.0<1>:ud   r72.0<1;1,0>:ud                     {A@1}
(W&f1.1) mov (16|M0)             r46.0<1>:ud   r74.0<1;1,0>:ud                     {A@1}
// The last round's new head is the last one looked at, and asking for more would pass the list's end.
(W)     cmp (1|M0)    (lt)f0.0   null<1>:ud    r7.0<0;1,0>:ud    14:uw
(W&~f0.0) jmpi                                LNext
(W&f1.0) add (16|M0)             r48.0<1>:ud   r48.0<1;1,0>:ud   4:uw              {A@1}
(W&f1.1) add (16|M0)             r50.0<1>:ud   r50.0<1;1,0>:ud   4:uw              {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                       {A@1}
(W)     send.ugm (16|M0)         r68      r48     null:0  a0.0        0x24280500           {ExBSO,A@1,$4} // load.ugm.d32.a32.ca.ca.bss[a0.0]
(W)     send.ugm (16|M0)         r70      r50     null:0  a0.0        0x24280500           {ExBSO,A@1,$5} // load.ugm.d32.a32.ca.ca.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.1<0;1,0>:d                       {A@1}
(W)     send.ugm (16|M0)         r72      r48     null:0  a0.0        0x24280500           {ExBSO,A@1,$6} // load.ugm.d32.a32.ca.ca.bss[a0.0]
(W)     send.ugm (16|M0)         r74      r50     null:0  a0.0        0x24280500           {ExBSO,A@1,$7} // load.ugm.d32.a32.ca.ca.bss[a0.0]
LNext:
(W)     add (1|M0)               r7.0<1>:ud    r7.0<0;1,0>:ud    1:uw
(W)     jmpi                                  LRound
LDone:
// The row's 16 ids and scores, 64 bytes each.
(W)     shl (1|M0)               r8.3<1>:ud    r0.1<0;1,0>:ud    6:w
(W)     addc (1|M0)              r14.0<1>:ud   r4.4<0;1,0>:ud    r8.3<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                    {A@1}
(W)     add (1|M0)               r14.1<1>:ud   r4.5<0;1,0>:ud    r9.0<0;1,0>:ud   {A@1}
(W)     addc (1|M0)              r16.0<1>:ud   r4.6<0;1,0>:ud    r8.3<0;1,0>:ud   {AccWrEn,A@1}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                    {A@1}
(W)     add (1|M0)               r16.1<1>:ud   r4.7<0;1,0>:ud    r9.0<0;1,0>:ud   {A@1}
(W)     send.ugm (1|M0)          null     r14     r66:2   0x0            0x020ED584           {A@1,$8} // store.ugm.d32x16t.a64.wb.wb
(W)     send.ugm (1|M0)          null     r16     r64:2   0x0            0x020ED584           {A@1,$9} // store.ugm.d32x16t.a64.wb.wb
        sync.allwr                           ($4,$5,$6,$7,$8,$9)
(W)     mov (8|M0)               r127.0<1>:f   r0.0<1;1,0>:f
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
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
        illegal
        illegal
