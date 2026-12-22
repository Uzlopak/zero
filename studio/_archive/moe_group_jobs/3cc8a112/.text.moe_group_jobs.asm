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
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                              {$1.src}
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x022843FD           {A@1,$2} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r27.0<1>:ud   r0.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r6.5<0;1,0>:d     0:w               {A@1}
(~f0.0) goto (8|M0)                          L368                  L368
L336:
(W)     mov (1|M0)               r30.0<1>:d    8:w
        goto (8|M0)                          L368                  L768
L368:
        join (8|M0)                          L768
L384:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r8.0<1>:f     r6.5<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r3.3<1>:f     0xB4C00000:f                               {Compacted,$1.dst}
(W)     math.inv (1|M0)          r8.1<1>:f     r8.0<0;1,0>:f                    {@2,$3}
(W)     mov (1|M0)               r3.2<1>:f     0x800:uw
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mad (1|M0)               r7.0<1>:f     r8.1<0;0>:f       r3.3<0;0>:f       r8.1<0>:f        {F@2}
(W)     mov (1|M0)               r2.0<1>:ud    r8.0<0;1,0>:f                    {$0.dst}
(W)     mov (1|M0)               r7.2<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r7.1<1>:f     r3.2<0;1,0>:f     r7.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r6.5<0;1,0>:d     -r2.0<0;1,0>:d   {Compacted,I@2}
(W)     add (1|M0)               r3.1<1>:d     -r7.2<0;1,0>:d    2048:w               {I@2}
(W)     mov (1|M0)               r10.0<1>:ud   r7.1<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r9.0<1>:f     r3.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r9.1<1>:f     r3.1<0;1,0>:ud                   {Compacted,I@2}
(W)     mov (1|M0)               r10.1<1>:f    r10.0<0;1,0>:ud                  {Compacted,I@1}
(W)     mad (1|M0)               r2.0<1>:f     r3.2<0;0>:f       r10.1<0;0>:f      -r8.0<0>:f       {F@1}
(W)     mad (1|M0)               r2.1<1>:f     r9.1<0;0>:f       r10.1<0;0>:f      -r9.0<0>:f
(W)     add (1|M0)               r11.0<1>:f    r2.0<0;1,0>:f     r2.1<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r12.0<1>:f    r7.0<0;1,0>:f     r11.0<0;1,0>:f   {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r13.0<1>:ud   r12.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r13.1<1>:d    r13.0<0;1,0>:d    r10.0<0;1,0>:d   {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r13.1<0;1,0>:d    r6.10<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r14.0<1>:d    r13.1<0;1,0>:d    r6.5<0;1,0>:d
(W)     add (1|M0)               r15.0<1>:d    -r14.0<0;1,0>:d   2048:w               {I@1}
(W)     cmp (1|M0)    (ge)f0.0   r16.0<1>:ud   r15.0<0;1,0>:ud   r6.5<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r17.0<1>:d    r13.0<0;0>:d      r10.0<0;0>:d      -r16.0<0>:d      {I@1}
(W)     sel (1|M0)    (lt)f0.0   r30.0<1>:ud   r17.0<0;1,0>:ud   0x8:uw              {I@1}
L768:
        join (8|M0)                          L784
L784:
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r6.1<0;1,0>:ud    0x1:uw
(f0.1)  goto (8|M0)                          L848                  L848
L816:
(W)     mov (1|M0)               r30.1<1>:d    0:w
        goto (8|M0)                          L848                  L1248
L848:
        join (8|M0)                          L1248
L864:
(W)     mov (1|M0)               f1.1<1>:uw    0x0:uw
(f1.1)  goto (8|M0)                          L1248                  L1248
L896:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r8.0<1>:f     r6.1<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r3.3<1>:f     0xB4C00000:f                               {Compacted,$1.dst}
(W)     math.inv (1|M0)          r8.1<1>:f     r8.0<0;1,0>:f                    {@2,$4}
(W)     mov (1|M0)               r3.2<1>:f     0xFFFFFFFF:ud
        sync.nop                             null                             {Compacted,$4.dst}
(W)     mad (1|M0)               r7.0<1>:f     r8.1<0;0>:f       r3.3<0;0>:f       r8.1<0>:f        {F@2}
(W)     mov (1|M0)               r2.0<1>:ud    r8.0<0;1,0>:f                    {$0.dst}
(W)     mov (1|M0)               r7.2<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r7.1<1>:f     r3.2<0;1,0>:f     r7.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r6.1<0;1,0>:d     -r2.0<0;1,0>:d   {Compacted,I@2}
(W)     not (1|M0)               r3.1<1>:d     r7.2<0;1,0>:d                    {I@2}
(W)     mov (1|M0)               r9.0<1>:ud    r7.1<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r9.4<1>:f     r3.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r9.5<1>:f     r3.1<0;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r10.0<1>:f    r9.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r2.0<1>:f     r3.2<0;0>:f       r10.0<0;0>:f      -r8.0<0>:f       {Compacted,F@1}
(W)     mad (1|M0)               r2.1<1>:f     r9.5<0;0>:f       r10.0<0;0>:f      -r9.4<0>:f
(W)     add (1|M0)               r11.0<1>:f    r2.0<0;1,0>:f     r2.1<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r12.0<1>:f    r7.0<0;1,0>:f     r11.0<0;1,0>:f   {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r13.0<1>:ud   r12.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r14.0<1>:d    r13.0<0;1,0>:d    r9.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r14.0<0;1,0>:d    r6.2<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r15.0<1>:d    r14.0<0;1,0>:d    r6.1<0;1,0>:d    {Compacted}
(W)     not (1|M0)               r14.1<1>:d    r15.0<0;1,0>:d                   {I@1}
(W)     cmp (1|M0)    (le)f1.0   r16.0<1>:ud   r6.1<0;1,0>:ud    r14.1<0;1,0>:ud  {I@1}
(W)     add3 (1|M0)              r30.1<1>:d    r14.0<0;0>:d      -r16.0<0;0>:d     1:w               {I@1}
L1248:
        join (8|M0)                          L1264
L1264:
        mov (8|M0)               r31.0<1>:d    r1.0<1;1,0>:uw                   {$0.dst}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r6.0<0;1,0>:d     0:w
(W)     mul (8|M0)               acc0.0<1>:d   r6.2<0;1,0>:d     r31.0<2;1,0>:uw  {Compacted,I@2}
        mach (8|M0)              r2.0<1>:d     r6.2<0;1,0>:d     r31.0<1;1,0>:d   {Compacted}
        sync.nop                             null                             {Compacted,$1.dst}
        shl (8|M0)               r3.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r2.0<1>:ud    r2.0<1;1,0>:ud    30:w
        addc (8|M0)              r32.0<1>:ud   r3.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        add3 (8|M0)              r33.0<1>:ud   acc0.0<1;0>:ud    r2.0<1;0>:ud      r4.5<0>:ud       {I@2}
(~f1.0) goto (8|M0)                          L1424                  L1424
L1384:
        mov (8|M0)               r34.0<1>:f    r32.0<1;1,0>:f                   {Compacted,I@3}
        mov (8|M0)               r38.0<1>:d    r33.0<1;1,0>:d                   {I@2}
        goto (8|M0)                          L1424                  L3736
L1424:
        join (8|M0)                          L3736
L1440:
(W)     mul (1|M0)               acc0.0<1>:d   r6.5<0;1,0>:d     r30.0<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r35.0<1>:d    r6.5<0;1,0>:d     r30.0<0;1,0>:d   {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r30.0<0;1,0>:d    r31.0<2;1,0>:uw  {Compacted}
        mach (8|M0)              r39.0<1>:d    r30.0<0;1,0>:d    r31.0<1;1,0>:d   {Compacted}
(W)     shl (1|M0)               r30.2<1>:d    r30.0<0;1,0>:d    5:w               {Compacted}
        mov (8|M0)               r36.0<2>:d    r32.0<1;1,0>:d
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r6.5<0;1,0>:ud    0x800:uw
(W)     mov (1|M0)               r30.3<1>:d    r4.0<0;1,0>:d
(W)     mov (1|M0)               r30.4<1>:d    r4.1<0;1,0>:d
(W)     mov (1|M0)               r30.5<1>:d    0:w
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r35.0<0;1,0>:ud   r31.0<1;1,0>:ud  {I@7}
        shl (8|M0)               r44.0<1>:d    r39.0<1;1,0>:d    4:w               {Compacted,I@7}
        mov (8|M0)               r36.1<2>:d    r33.0<1;1,0>:d
L1600:
(W)     add (1|M0)               r2.0<1>:d     r6.0<0;1,0>:d     -r30.5<0;1,0>:d  {Compacted,I@4}
        sync.nop                             null                             {Compacted,$6.src}
(W)     sel (1|M0)    (lt)f0.0   r3.0<1>:ud    r30.2<0;1,0>:ud   r2.0<0;1,0>:ud   {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r6.2<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r40.0<1>:d    r3.0<0;1,0>:d     r6.1<0;1,0>:d    {Compacted}
(~f1.1) goto (8|M0)                          L2064                  L2064
L1664:
        mov (8|M0)               r41.0<1>:d    r31.0<1;1,0>:d
L1680:
        add (8|M0)               r42.0<1>:d    r41.0<1;1,0>:d    r6.5<0;1,0>:d    {Compacted,I@1}
        shl (8|M0)               r2.0<1>:d     r41.0<1;1,0>:d    2:w               {Compacted,$7.src}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r42.0<1;1,0>:ud   r35.0<0;1,0>:ud  {I@2}
        mov (8|M0)               r3.0<1>:d     0:w
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     268435456:d               {I@3}
        send.slm (8|M0)          null     r2      r3:1    0x0            0x02000504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32.a32
(~f0.0) goto (8|M0)                          L1808                  L1808
L1776:
        mov (8|M0)               r41.0<1>:d    r42.0<1;1,0>:d
(W)     jmpi                                 L1680
L1808:
        join (8|M0)                          L2064
L1824:
(W)     mov (1|M0)               f0.0<2>:uw    0xFFFFFFFF:ud
(~f0.0) goto (8|M0)                          L2064                  L2064
L1856:
        mov (8|M0)               r43.0<1>:d    r31.0<1;1,0>:d
L1872:
        add (8|M0)               r45.0<1>:d    r43.0<1;1,0>:d    r6.5<0;1,0>:d    {Compacted,I@1}
        sync.nop                             null                             {Compacted,$8.src}
        shl (8|M0)               r2.0<1>:d     r43.0<1;1,0>:d    4:w               {Compacted,$7.src}
(W)     mov (4|M0)               r3.0<1>:d     0:w
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r45.0<1;1,0>:ud   r35.0<0;1,0>:ud  {I@3}
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     268443648:d               {I@3}
        mov (8|M0)               r7.0<1>:f     r3.0<0;1,0>:f                    {Compacted,I@3}
        mov (8|M0)               r8.0<1>:d     r3.1<0;1,0>:d                    {$5.src}
        mov (8|M0)               r9.0<1>:d     r3.2<0;1,0>:d
        mov (8|M0)               r10.0<1>:d    r3.3<0;1,0>:d
        send.slm (8|M0)          null     r2      r7:4    0x0            0x02003504           {A@1,$8} // wr:1+4, rd:0; store.slm.d32x4.a32
(~f0.0) goto (8|M0)                          L2064                  L2064
L2032:
        mov (8|M0)               r43.0<1>:d    r45.0<1;1,0>:d
(W)     jmpi                                 L1872
L2064:
        join (8|M0)                          L3688
L2080:
        sync.allrd                           ($7,$8)
(W)     send.slm (1|M0)          r2       r27     null:0  0x0            0x0210001F           {$9} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r27.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$9.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$10} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r40.0<0;1,0>:ud   r31.0<1;1,0>:ud
(~f0.0) goto (8|M0)                          L2816                  L2816
L2216:
        mov (8|M0)               r46.0<1>:d    r31.0<1;1,0>:d
L2232:
(W)     mul (8|M0)               acc0.0<1>:ud  r30.1<0;1,0>:ud   r46.0<2;1,0>:uw  {I@1}
        mach (8|M0)              r2.0<1>:d     r30.1<0;1,0>:ud   r46.0<1;1,0>:ud  {AccWrEn}
(f0.1)  sel (8|M0)               r47.0<1>:d    r2.0<1;1,0>:d     r46.0<1;1,0>:d   {I@1}
        sync.nop                             null                             {Compacted,$5.src}
        add (8|M0)               r8.0<1>:d     r30.5<0;1,0>:d    r47.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r47.0<1;1,0>:d    r6.2<0;1,0>:uw   {Compacted}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     1:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$11.src}
        mach (8|M0)              r3.0<1>:d     r47.0<1;1,0>:d    r6.1<0;1,0>:d    {Compacted,$10.src}
(W)     mul (8|M0)               acc0.0<1>:d   r8.0<1;1,0>:d     r6.2<0;1,0>:uw   {Compacted,I@2}
        mach (8|M0)              r8.0<1>:d     r8.0<1;1,0>:d     r6.1<0;1,0>:d    {Compacted}
        add (8|M0)               r48.0<1>:d    r46.0<1;1,0>:d    -r3.0<1;1,0>:d   {Compacted,I@3}
        add3 (8|M0)              r8.0<1>:d     r8.0<1;0>:d       r46.0<1;0>:d      -r3.0<1>:d       {I@2}
        shl (8|M0)               r7.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w
        addc (8|M0)              r9.0<1>:ud    r7.0<1;1,0>:ud    r30.3<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r2.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r10.1<2>:ud   r2.0<1;0>:ud      r8.0<1;0>:ud      r30.4<0>:ud      {I@1}
        mov (8|M0)               r10.0<2>:d    r9.0<1;1,0>:d
        send.ugm (8|M0)          r49      r10     null:0  0x0            0x04100580           {A@1,$12} // wr:2+0, rd:1; load.ugm.d32.a64
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r49.0<1;1,0>:ud   r6.5<0;1,0>:ud   {$12.dst}
(~f0.0) goto (8|M0)                          L2728                  L2728
L2488:
(W)     mul (8|M0)               acc0.0<1>:d   r49.0<1;1,0>:d    r30.0<0;1,0>:uw  {Compacted}
        shr (8|M0)               r3.0<1>:ud    r47.0<1;1,0>:ud   5:w
        mach (8|M0)              r2.0<1>:d     r49.0<1;1,0>:d    r30.0<0;1,0>:d   {Compacted}
        shr (8|M0)               r7.0<1>:ud    r47.0<1;1,0>:ud   1:w
        shl (8|M0)               r8.0<1>:d     r47.0<1;1,0>:d    2:w               {Compacted}
        add (8|M0)               r3.0<1>:d     r2.0<1;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@3}
        and (8|M0)               r9.0<1>:d     r47.0<1;1,0>:d    31:w               {Compacted}
(W)     mov (1|M0)               r10.0<1>:hf   0x1:hf
(W)     mov (1|M0)               r12.0<1>:f    2.52682e-29:f
        and (8|M0)               acc0.0<1>:d   r7.0<1;1,0>:d     2147483644:d               {I@4}
        shl (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     4:w               {Compacted}
        and (8|M0)               acc2.0<1>:d   r8.0<1;1,0>:d     28:w               {Compacted,I@5}
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@5}
        shl (8|M0)               r9.0<1>:d     r10.0<0;1,0>:w    r9.0<1;1,0>:d    {A@2}
        add3 (8|M0)              r11.0<1>:d    r2.0<1;0>:d       acc0.0<1;0>:d     r12.0<0>:d       {A@1}
        shl (8|M0)               r8.0<1>:d     r48.0<1;1,0>:d    acc2.0<1;1,0>:d
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     268435456:d               {I@4}
        send.slm (8|M0)          null     r3      r9:1    0x0            0x02000519           {A@1,$11} // wr:1+1, rd:0; atomic_or.slm.d32.a32
        send.slm (8|M0)          null     r11     r8:1    0x0            0x02000519           {$5} // wr:1+1, rd:0; atomic_or.slm.d32.a32
L2728:
        join (8|M0)                          L2816
L2744:
        add (8|M0)               r50.0<1>:d    r46.0<1;1,0>:d    r6.5<0;1,0>:d    {Compacted}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r50.0<1;1,0>:ud   r40.0<0;1,0>:ud  {I@1}
(~f0.0) goto (8|M0)                          L2816                  L2816
L2784:
        mov (8|M0)               r46.0<1>:d    r50.0<1;1,0>:d
(W)     jmpi                                 L2232
L2816:
        join (8|M0)                          L3688
L2832:
(W)     send.slm (1|M0)          r2       r27     null:0  0x0            0x0210001F           {$13} // wr:1+0, rd:1; fence.slm.none.group
        sync.nop                             null                             {Compacted,$11.src}
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$10.src}
(W)     mov (2|M0)               r3.10<1>:ub   r27.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$13.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$14} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(f1.0)  goto (8|M0)                          L3536                  L3536
L2944:
(W)     mov (1|M0)               r30.6<1>:d    0:w
L2960:
        add (8|M0)               acc0.0<1>:d   r39.0<1;1,0>:d    r30.6<0;1,0>:d   {I@1}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     268435456:d               {I@1}
        send.slm (8|M0)          r51      r2      null:0  0x0            0x02100500           {A@1,$15} // wr:1+0, rd:1; load.slm.d32.a32
        cmp (8|M0)    (eq)f0.0   null<1>:d     r51.0<1;1,0>:d    0:w               {Compacted,$15.dst}
(f0.0)  goto (8|M0)                          L3472                  L3472
L3048:
(W)     shl (1|M0)               r30.7<1>:d    r30.6<0;1,0>:d    5:w
L3064:
        bfrev (8|M0)             r2.0<1>:d     r51.0<1;1,0>:d
(W)     mov (1|M0)               r9.0<1>:f     2.52682e-29:f
        sync.nop                             null                             {Compacted,$5.src}
        lzd (8|M0)               r8.0<1>:ud    r2.0<1;1,0>:ud                   {I@1}
        sync.nop                             null                             {Compacted,$14.src}
        add (8|M0)               r3.0<1>:d     r30.7<0;1,0>:d    r8.0<1;1,0>:d    {Compacted,I@1}
        add3 (8|M0)              r7.0<1>:d     r30.5<0;0>:d      r30.7<0;0>:d      r8.0<1>:d
        shr (8|M0)               r3.0<1>:ud    r3.0<1;1,0>:ud    1:w               {I@2}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted}
        and (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     2147483644:d               {I@2}
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     28:w               {Compacted,I@2}
        add3 (8|M0)              r3.0<1>:d     acc0.0<1;0>:d     r44.0<1;0>:d      r9.0<0>:d        {F@1}
(W)     mul (8|M0)               acc0.0<1>:d   r7.0<1;1,0>:d     r6.2<0;1,0>:uw   {Compacted}
        send.slm (8|M0)          r10      r3      null:0  0x0            0x02100500           {A@2,$0} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc2.0<1>:d   r51.0<1;1,0>:d    -1:w               {Compacted}
        mach (8|M0)              r7.0<1>:d     r7.0<1;1,0>:d     r6.1<0;1,0>:d    {Compacted}
        addc (8|M0)              r2.0<1>:ud    r36.0<2;1,0>:ud   0x4:ud              {AccWrEn,Compacted}
        and (8|M0)    (eq)f0.0   r51.0<1>:d    r51.0<1;1,0>:d    acc2.0<1;1,0>:d
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        shr (8|M0)               r10.0<1>:ud   r10.0<1;1,0>:ud   r8.0<1;1,0>:d    {$0.dst}
        add (8|M0)               r52.1<2>:ud   r11.0<1;1,0>:ud   r36.1<2;1,0>:ud  {I@2}
        and (8|M0)               acc0.0<1>:d   r10.0<1;1,0>:d    15:w               {Compacted,I@2}
        mov (8|M0)               r52.0<2>:d    r2.0<1;1,0>:d
        add (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     acc0.0<1;1,0>:d
        send.ugm (8|M0)          null     r36     r7:1    0x0            0x04000584           {A@1,$1} // wr:2+1, rd:0; store.ugm.d32.a64
        mov (8|M0)               r36.0<2>:ud   r52.0<2;1,0>:ud                  {$1.src}
        mov (8|M0)               r36.1<2>:ud   r52.1<2;1,0>:ud
(f0.0)  goto (8|M0)                          L3472                  L3472
L3424:
        mov (8|M0)               r36.0<2>:ud   r52.0<2;1,0>:ud
        mov (8|M0)               r36.1<2>:ud   r52.1<2;1,0>:ud
(W)     jmpi                                 L3064
L3472:
        join (8|M0)                          L3536
L3488:
(W)     add (1|M0)               r30.6<1>:d    r30.6<0;1,0>:d    1:w
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r30.6<0;1,0>:ud   r30.0<0;1,0>:ud  {I@1}
(f0.0)  goto.b (8|M0)                        L3536                  L2960
L3536:
        join (8|M0)                          L3688
L3552:
(W)     send.slm (1|M0)          r2       r27     null:0  0x0            0x0210001F           {$2} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$14.src}
(W)     mov (2|M0)               r3.10<1>:ub   r27.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$2.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$6} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     add (1|M0)               r30.5<1>:d    r30.5<0;1,0>:d    r30.2<0;1,0>:d
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r30.5<0;1,0>:ud   r6.0<0;1,0>:ud   {I@1}
(f0.0)  goto.b (8|M0)                        L3688                  L1600
L3688:
        join (8|M0)                          L3736
L3704:
        mov (8|M0)               r34.0<1>:d    r36.0<2;1,0>:d
        mov (8|M0)               r38.0<1>:d    r36.1<2;1,0>:d
L3736:
        join (8|M0)                          L3752
L3752:
        subb (8|M0)              r54.0<1>:ud   r34.0<1;1,0>:ud   r32.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
        add3 (8|M0)              r55.0<1>:ud   -acc0.0<1;0>:ud   r38.0<1;0>:ud     -r33.0<1>:ud     {I@3}
        cmp (8|M0)    (lt)f0.1   null<1>:d     r55.0<1;1,0>:d    0:w               {I@1}
(f0.1)  goto (8|M0)                          L3880                  L3880
L3808:
        sync.nop                             null                             {Compacted,$8.src}
        shl (8|M0)               r2.0<1>:d     r55.0<1;1,0>:d    30:w               {Compacted,$7.src}
        sync.allrd                           ($6,$11,$14)
        shr (8|M0)               r3.0<1>:ud    r54.0<1;1,0>:ud   2:w               {$10.src}
        or (8|M0)                r56.0<1>:d    r3.0<1;1,0>:d     r2.0<1;1,0>:d    {Compacted,I@1}
        goto (8|M0)                          L3880                  L3976
L3880:
        join (8|M0)                          L3976
L3896:
        sync.nop                             null                             {Compacted,$8.src}
        addc (8|M0)              r2.0<1>:ud    r54.0<1;1,0>:ud   0x3:ud              {AccWrEn,Compacted,$7.src}
        sync.allrd                           ($6,$11,$14)
        add (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud  r55.0<1;1,0>:ud  {$10.src}
        shr (8|M0)               r2.0<1>:ud    r2.0<1;1,0>:ud    2:w               {I@2}
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     30:w               {Compacted,I@2}
        or (8|M0)                r56.0<1>:d    r2.0<1;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@1}
L3976:
        join (8|M0)                          L3992
L3992:
        shl (8|M0)               r57.0<1>:d    r31.0<1;1,0>:d    2:w               {Compacted}
        sync.nop                             null                             {Compacted,$8.src}
        add (8|M0)               r7.0<1>:d     r56.0<1;1,0>:d    7:w               {Compacted,I@3}
        sync.nop                             null                             {Compacted,$7.src}
        addc (8|M0)              r2.0<1>:ud    r4.2<0;1,0>:ud    r57.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
        shr (8|M0)               r58.0<1>:ud   r7.0<1;1,0>:ud    3:w               {I@2}
(W)     mov (8|M0)               r12.0<1>:d    0:w
        sync.allrd                           ($6,$11,$14)
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$10.src}
        mov (8|M0)               r12.0<1>:f    r58.0<1;1,0>:f                   {Compacted,A@2}
        sync.nop                             null                             {Compacted,$5.src}
        add (8|M0)               r8.1<2>:ud    r3.0<1;1,0>:ud    r4.3<0;1,0>:ud   {I@1}
(W)     mov (1|M0)               r3.0<1>:d     0:w
(W)     mov (4|M0)               r3.1<1>:d     r12.0<1;1,0>:d                   {F@1}
(W)     mov (2|M0)               r3.5<1>:d     r12.4<1;1,0>:d
(W)     mov (1|M0)               r3.7<1>:d     r12.6<0;1,0>:d
        add (8|M0)               r59.0<1>:d    r56.0<1;1,0>:d    23:w               {Compacted}
(W)     add (4|M0)               r3.1<2>:d     r3.0<2;1,0>:d     r3.1<2;1,0>:d    {I@2}
        add (8|M0)               r10.0<1>:d    r56.0<1;1,0>:d    31:w               {Compacted}
(W)     add (2|M0)               r3.2<4>:d     r3.2<4;1,0>:d     r3.1<4;1,0>:d    {I@2}
(W)     mul (8|M0)               acc0.0<1>:ud  r59.0<1;1,0>:ud   0xAAAB:uw
        mach (8|M0)              r11.0<1>:ud   r59.0<1;1,0>:ud   0xAAAAAAAB:ud              {AccWrEn}
(W)     add (2|M0)               r3.3<4>:d     r3.3<4;1,0>:d     r3.1<4;1,0>:d    {I@3}
        shr (8|M0)               r60.0<1>:ud   r10.0<1;1,0>:ud   5:w
        shr (8|M0)               r61.0<1>:ud   r11.0<1;1,0>:ud   4:w               {I@3}
(W)     add (4|M0)               r3.4<1>:d     r3.3<0;1,0>:d     r3.4<1;1,0>:d    {I@3}
        mov (8|M0)               r8.0<2>:d     r2.0<1;1,0>:d
(W)     mov (8|M0)               r2.0<1>:d     0:w
        mov (8|M0)               r2.0<1>:f     r60.0<1;1,0>:f                   {Compacted,A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r6.6<0;1,0>:d     r6.10<0;1,0>:uw
        mov (8|M0)               r62.0<1>:f    r3.0<1;1,0>:f                    {Compacted}
(W)     mov (8|M0)               r3.0<1>:d     0:w                               {F@1}
        mov (8|M0)               r3.0<1>:f     r61.0<1;1,0>:f                   {Compacted,I@1}
(W)     mov (4|M0)               r7.1<1>:d     r2.0<1;1,0>:d
(W)     mach (1|M0)              r2.0<1>:d     r6.6<0;1,0>:d     r6.5<0;1,0>:d
        send.ugm (8|M0)          null     r8      r56:1   0x0            0x04000584           {$3} // wr:2+1, rd:0; store.ugm.d32.a64
(W)     mov (1|M0)               r7.0<1>:d     0:w
(W)     mov (2|M0)               r7.5<1>:d     r2.4<1;1,0>:d
(W)     mov (1|M0)               r7.7<1>:d     r2.6<0;1,0>:d
(W)     mov (1|M0)               r8.0<1>:d     0:w                               {$3.src}
(W)     mov (4|M0)               r8.1<1>:d     r3.0<1;1,0>:d                    {F@1}
(W)     mov (2|M0)               r8.5<1>:d     r3.4<1;1,0>:d
(W)     mov (1|M0)               r8.7<1>:d     r3.6<0;1,0>:d
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r6.14<0;1,0>:uw  {Compacted,I@7}
(W)     add (4|M0)               r7.1<2>:d     r7.0<2;1,0>:d     r7.1<2;1,0>:d    {I@6}
(W)     add (4|M0)               r8.1<2>:d     r8.0<2;1,0>:d     r8.1<2;1,0>:d    {I@3}
(W)     mach (1|M0)              r64.0<1>:d    r2.0<0;1,0>:d     r6.7<0;1,0>:d    {Compacted}
(W)     add (2|M0)               r7.2<4>:d     r7.2<4;1,0>:d     r7.1<4;1,0>:d    {I@3}
(W)     add (2|M0)               r8.2<4>:d     r8.2<4;1,0>:d     r8.1<4;1,0>:d    {I@3}
(W)     and (1|M0)               r63.5<1>:d    r64.0<0;1,0>:d    7:w               {Compacted,I@3}
(W)     add (2|M0)               r7.3<4>:d     r7.3<4;1,0>:d     r7.1<4;1,0>:d    {I@3}
(W)     add (2|M0)               r8.3<4>:d     r8.3<4;1,0>:d     r8.1<4;1,0>:d    {I@3}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r63.5<0;1,0>:d    0:w               {I@3}
(W)     mov (1|M0)               r35.4<2>:b    r27.8<0;1,0>:b
(W)     add (4|M0)               r7.4<1>:d     r7.3<0;1,0>:d     r7.4<1;1,0>:d    {I@4}
(W)     add (4|M0)               r8.4<1>:d     r8.3<0;1,0>:d     r8.4<1;1,0>:d    {I@4}
(W)     mov (8|M0)               r63.0<1>:w    0x76543210:v
(W)     mov (1|M0)               r35.2<1>:d    r35.4<0;1,0>:ub                  {I@4}
        mov (8|M0)               r66.0<1>:f    r7.0<1;1,0>:f                    {Compacted,I@4}
        mov (8|M0)               r67.0<1>:f    r8.0<1;1,0>:f                    {Compacted,I@3}
(~f0.0) goto (8|M0)                          L4856                  L4856
L4824:
(W)     mov (1|M0)               r35.3<1>:d    7:w
        goto (8|M0)                          L4856                  L4936
L4856:
        join (8|M0)                          L4936
L4872:
(W)     add (1|M0)               r2.0<1>:d     r64.0<0;1,0>:d    7:w               {Compacted}
(W)     shr (1|M0)               r63.4<1>:ud   r2.0<0;1,0>:ud    3:w               {I@1}
(W)     add (2|M0)               r3.0<1>:d     r63.4<1;1,0>:d    -1:w               {Compacted,I@1}
(W)     cmp (1|M0)    (gt)f1.1   null<1>:ud    r3.0<0;1,0>:ud    r35.2<0;1,0>:ud  {I@1}
(W&~f1.1) sel (1|M0)             r35.3<1>:d    r3.1<0;1,0>:d     7:w
L4936:
        join (8|M0)                          L4952
L4952:
        cmp (8|M0)    (eq)f1.1   null<1>:d     r35.3<0;1,0>:d    r63.0<1;1,0>:uw  {I@2}
        add (8|M0)               r2.0<1>:d     r31.0<1;1,0>:d    1:w               {Compacted}
        cmp (8|M0)    (eq)f0.1   null<1>:d     r2.0<1;1,0>:d     r6.5<0;1,0>:d    {I@1}
(~f1.1) cmp (8|M0)    (eq)f1.1   null<1>:d     r2.0<1;1,0>:d     r6.5<0;1,0>:d
(~f1.1) goto (8|M0)                          L5112                  L5112
L5024:
(W)     shl (1|M0)               r2.0<1>:d     r35.2<0;1,0>:d    4:w               {Compacted}
        add (8|M0)               r7.0<1>:d     r62.0<1;1,0>:d    r58.0<1;1,0>:d   {Compacted,F@2}
(W)     or (1|M0)                r3.0<1>:d     r2.0<0;1,0>:d     0xA000:uw              {I@2}
        add (8|M0)               r8.0<1>:d     r66.0<1;1,0>:d    r60.0<1;1,0>:d   {Compacted,F@1}
        add (8|M0)               r9.0<1>:d     r67.0<1;1,0>:d    r61.0<1;1,0>:d   {Compacted}
        mov (8|M0)               r10.0<1>:d    0:w
        mov (8|M0)               r11.0<1>:f    r3.0<0;1,0>:f                    {Compacted,I@4}
        send.slm (8|M0)          null     r11     r7:4    0x0            0x02003504           {A@1,$4} // wr:1+4, rd:0; store.slm.d32x4.a32
L5112:
        join (8|M0)                          L5128
L5128:
(W)     send.slm (1|M0)          r2       r27     null:0  0x0            0x0210001F           {$5} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r27.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$5.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$6} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     cmp (8|M0)    (eq)f1.0   null<1>:w     r35.4<0;1,0>:b    0:w
(~f1.0) goto (8|M0)                          L5296                  L5296
L5248:
(W)     mov (2|M0)               r64.4<1>:d    0:w
(W)     mov (1|M0)               r35.4<1>:d    0:w
        goto (8|M0)                          L5296                  L5512
L5296:
        join (8|M0)                          L5512
L5312:
(W)     mov (4|M0)               r80.0<1>:d    0:w
L5328:
(W)     shl (1|M0)               r2.0<1>:d     r80.0<0;1,0>:d    4:w               {Compacted,I@1}
(W)     add (1|M0)               r80.0<1>:d    r80.0<0;1,0>:d    1:w               {Compacted}
        sync.nop                             null                             {Compacted,$6.src}
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     0xA000:uw              {I@2}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r80.0<0;1,0>:ud   r35.2<0;1,0>:ud  {I@2}
        sync.nop                             null                             {Compacted,$4.src}
(W)     send.slm (1|M0)          r7       r3      null:0  0x0            0x0210A500           {A@2,$7} // wr:1+0, rd:1; load.slm.d32x3t.a32
(W)     add (1|M0)               r80.3<1>:d    r80.3<0;1,0>:d    r7.0<0;1,0>:d    {Compacted,$7.dst}
(W)     add (1|M0)               r80.2<1>:d    r80.2<0;1,0>:d    r7.1<0;1,0>:d
(W)     add (1|M0)               r80.1<1>:d    r80.1<0;1,0>:d    r7.2<0;1,0>:d
(W)     mov (1|M0)               r64.4<1>:d    r80.3<0;1,0>:d                   {I@3}
(W)     mov (1|M0)               r64.5<1>:d    r80.2<0;1,0>:d                   {I@3}
(W)     mov (1|M0)               r35.4<1>:d    r80.1<0;1,0>:d                   {I@3}
(f1.0)  goto.b (8|M0)                        L5512                  L5328
L5512:
        join (8|M0)                          L5528
L5528:
        addc (8|M0)              r3.0<1>:ud    r4.6<0;1,0>:ud    r57.0<1;1,0>:ud  {AccWrEn,Compacted,$6.src}
        add (8|M0)               r65.0<1>:d    r64.4<0;1,0>:d    r62.0<1;1,0>:d   {Compacted,I@6}
        cmp (8|M0)    (eq)f0.0   null<1>:d     r58.0<1;1,0>:d    0:w               {Compacted}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$4.src}
        shl (8|M0)               r2.0<1>:d     r65.0<1;1,0>:d    3:w               {Compacted,I@3}
        add (8|M0)               r8.1<2>:ud    r7.0<1;1,0>:ud    r4.7<0;1,0>:ud   {I@2}
        mov (8|M0)               r8.0<2>:d     r3.0<1;1,0>:d
        send.ugm (8|M0)          null     r8      r2:1    0x0            0x04000584           {A@1,$8} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.0)  goto (8|M0)                          L5912                  L5912
L5632:
        mov (8|M0)               r71.0<1>:d    0:w
        mov (8|M0)               r68.0<1>:f    r31.0<1;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r35.5<1>:d    r5.0<0;1,0>:d
(W)     mov (1|M0)               r35.6<1>:d    r5.1<0;1,0>:d
(W)     mov (1|M0)               r35.7<1>:d    0:w
L5704:
        add (8|M0)               r12.0<1>:d    r65.0<1;1,0>:d    r35.7<0;1,0>:d   {Compacted,I@1}
        sync.nop                             null                             {Compacted,$9.src}
        mov (8|M0)               r8.0<1>:f     r69.0<1;1,0>:f                   {Compacted,$8.src}
        shl (8|M0)               r2.0<1>:d     r12.0<1;1,0>:d    4:w               {Compacted,I@1}
        mov (8|M0)               r8.0<1>:d     r35.7<0;1,0>:d                   {F@1}
        addc (8|M0)              r3.0<1>:ud    r2.0<1;1,0>:ud    r35.5<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     add (1|M0)               r35.7<1>:d    r35.7<0;1,0>:d    1:w
        shr (8|M0)               r12.0<1>:ud   r12.0<1;1,0>:ud   28:w
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r35.7<0;1,0>:ud   r58.0<1;1,0>:ud  {I@3}
        mov (8|M0)               r7.0<1>:f     r68.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r9.0<1>:f     r70.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r10.0<1>:f    r71.0<1;1,0>:f                   {Compacted}
        add3 (8|M0)              r14.1<2>:ud   r18.0<1;0>:ud     r12.0<1;0>:ud     r35.6<0>:ud      {I@2}
        mov (8|M0)               r9.0<1>:f     r56.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r14.0<2>:d    r3.0<1;1,0>:d
        send.ugm (8|M0)          null     r14     r7:4    0x0            0x04003584           {A@1,$9} // wr:2+4, rd:0; store.ugm.d32x4.a64
(f1.1)  goto.b (8|M0)                        L5912                  L5704
L5912:
        join (8|M0)                          L5928
L5928:
        cmp (8|M0)    (eq)f1.0   null<1>:d     r60.0<1;1,0>:d    0:w
(f1.0)  goto (8|M0)                          L6248                  L6248
L5960:
        mov (8|M0)               r75.0<1>:d    0:w
        mov (8|M0)               r72.0<1>:f    r31.0<1;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r40.1<1>:d    r5.2<0;1,0>:d
(W)     mov (1|M0)               r40.2<1>:d    r5.3<0;1,0>:d
(W)     mov (1|M0)               r40.3<1>:d    0:w
L6032:
        add3 (8|M0)              r12.0<1>:d    r64.5<0;0>:d      r66.0<1;0>:d      r40.3<0>:d       {I@1}
        sync.allrd                           ($9,$10)
        mov (8|M0)               r8.0<1>:f     r73.0<1;1,0>:f                   {Compacted,$8.src}
        shl (8|M0)               r2.0<1>:d     r12.0<1;1,0>:d    4:w               {Compacted,I@1}
        mov (8|M0)               r8.0<1>:d     r40.3<0;1,0>:d                   {F@1}
        addc (8|M0)              r3.0<1>:ud    r2.0<1;1,0>:ud    r40.1<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     add (1|M0)               r40.3<1>:d    r40.3<0;1,0>:d    1:w               {Compacted}
        shr (8|M0)               r12.0<1>:ud   r12.0<1;1,0>:ud   28:w
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r40.3<0;1,0>:ud   r60.0<1;1,0>:ud  {I@3}
        mov (8|M0)               r7.0<1>:f     r72.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r9.0<1>:f     r74.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r10.0<1>:f    r75.0<1;1,0>:f                   {Compacted}
        add3 (8|M0)              r14.1<2>:ud   r18.0<1;0>:ud     r12.0<1;0>:ud     r40.2<0>:ud      {I@2}
        mov (8|M0)               r9.0<1>:f     r56.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r14.0<2>:d    r3.0<1;1,0>:d
        send.ugm (8|M0)          null     r14     r7:4    0x0            0x04003584           {A@1,$10} // wr:2+4, rd:0; store.ugm.d32x4.a64
(f0.0)  goto.b (8|M0)                        L6248                  L6032
L6248:
        join (8|M0)                          L6264
L6264:
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r59.0<1;1,0>:ud   0x18:uw
(f1.1)  goto (8|M0)                          L6592                  L6592
L6296:
        mov (8|M0)               r79.0<1>:d    0:w
        mov (8|M0)               r76.0<1>:f    r31.0<1;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r40.4<1>:f    r5.4<0;1,0>:f
(W)     mov (1|M0)               r40.5<1>:d    r5.5<0;1,0>:d
(W)     mov (1|M0)               r40.6<1>:d    0:w
L6368:
        add3 (8|M0)              r12.0<1>:d    r35.4<0;0>:d      r67.0<1;0>:d      r40.6<0>:d       {I@1}
        sync.allrd                           ($9,$10,$11)
        mov (8|M0)               r8.0<1>:f     r77.0<1;1,0>:f                   {Compacted,$8.src}
        shl (8|M0)               r2.0<1>:d     r12.0<1;1,0>:d    4:w               {Compacted,I@1}
        mov (8|M0)               r8.0<1>:d     r40.6<0;1,0>:d                   {F@1}
        addc (8|M0)              r3.0<1>:ud    r2.0<1;1,0>:ud    r40.4<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     add (1|M0)               r40.6<1>:d    r40.6<0;1,0>:d    1:w
        shr (8|M0)               r12.0<1>:ud   r12.0<1;1,0>:ud   28:w
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r40.6<0;1,0>:ud   r61.0<1;1,0>:ud  {I@3}
        mov (8|M0)               r7.0<1>:f     r76.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r9.0<1>:f     r78.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r10.0<1>:f    r79.0<1;1,0>:f                   {Compacted}
        add3 (8|M0)              r14.1<2>:ud   r18.0<1;0>:ud     r12.0<1;0>:ud     r40.5<0>:ud      {I@2}
        mov (8|M0)               r9.0<1>:f     r56.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r14.0<2>:d    r3.0<1;1,0>:d
        send.ugm (8|M0)          null     r14     r7:4    0x0            0x04003584           {A@1,$11} // wr:2+4, rd:0; store.ugm.d32x4.a64
(f1.0)  goto.b (8|M0)                        L6592                  L6368
L6592:
        join (8|M0)                          L6608
L6608:
(~f0.1) goto (8|M0)                          L7176                  L7176
L6624:
(W)     addc (1|M0)              r2.0<1>:ud    r5.6<0;1,0>:ud    0x30:ud              {AccWrEn,$8.src}
(W)     mov (2|M0)               r19.0<1>:ud   r5.6<1;1,0>:ud
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        mov (8|M0)               r24.0<2>:f    r19.0<0;1,0>:f                   {Compacted,I@2}
(W)     add (1|M0)               r20.1<2>:ud   r3.0<0;1,0>:ud    r5.7<0;1,0>:ud   {I@1}
(W)     addc (1|M0)              r3.0<1>:ud    r5.6<0;1,0>:ud    0x20:ud              {AccWrEn}
        sync.allrd                           ($10,$11)
        add (8|M0)               r7.0<1>:d     r65.0<1;1,0>:d    r58.0<1;1,0>:d   {Compacted,$9.src}
(W)     mov (1|M0)               r26.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r20.0<1>:ud   r5.6<0;1,0>:ud    0x10:ud              {AccWrEn}
        mov (8|M0)               r28.0<2>:f    r3.0<0;1,0>:f                    {Compacted,I@4}
(W)     mov (1|M0)               r19.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,F@2}
(W)     addc (1|M0)              r3.0<1>:ud    r5.6<0;1,0>:ud    0x40:ud              {AccWrEn,F@1}
        mov (8|M0)               r8.0<1>:d     1:w
        mov (8|M0)               r9.0<1>:d     1:w
        mov (8|M0)               r10.0<1>:d    0:w
        mov (8|M0)               r22.0<2>:f    r2.0<0;1,0>:f                    {Compacted}
        mov (8|M0)               r24.1<2>:f    r19.1<0;1,0>:f                   {Compacted}
        mov (8|M0)               r22.1<2>:f    r20.1<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,F@3}
        send.ugm (8|M0)          null     r22     r7:4    0x0            0x04003584           {A@1,$12} // wr:2+4, rd:0; store.ugm.d32x4.a64
        send.ugm (8|M0)          null     r24     r7:4    0x0            0x04003584           {$13} // wr:2+4, rd:0; store.ugm.d32x4.a64
(W)     shr (1|M0)               r21.0<1>:ud   r6.3<0;1,0>:ud    7:w
(W)     add (1|M0)               r2.1<2>:ud    r26.0<0;1,0>:ud   r5.7<0;1,0>:ud
(W)     add (1|M0)               r8.1<2>:ud    r19.0<0;1,0>:ud   r5.7<0;1,0>:ud   {$13.src}
(W)     shr (1|M0)               r7.0<1>:ud    r6.4<0;1,0>:ud    7:w
(W)     add (1|M0)               r10.1<2>:ud   r2.0<0;1,0>:ud    r5.7<0;1,0>:ud   {I@5}
// Product grids put row groups in X and compact jobs in Y for expert-local scheduling.
        add3 (8|M0)              r12.0<1>:d    r64.5<0;0>:d      r66.0<1;0>:d      r60.0<1>:d
        add3 (8|M0)              r16.0<1>:d    r35.4<0;0>:d      r67.0<1;0>:d      r61.0<1>:d
        mov (8|M0)               r13.0<1>:d    1:w
        mov (8|M0)               r14.0<1>:d    0:w
        mov (8|M0)               r17.0<1>:d    1:w
        mov (8|M0)               r18.0<1>:d    0:w
        mov (8|M0)               r22.0<2>:f    r20.0<0;1,0>:f                   {Compacted,$12.src}
        mov (8|M0)               r24.0<2>:f    r3.0<0;1,0>:f                    {Compacted}
        mov (8|M0)               r11.0<1>:f    r21.0<0;1,0>:f                   {Compacted,I@7}
        mov (8|M0)               r28.1<2>:f    r2.1<0;1,0>:f                    {Compacted,I@7}
        mov (8|M0)               r15.0<1>:f    r7.0<0;1,0>:f                    {Compacted,I@7}
        mov (8|M0)               r22.1<2>:f    r8.1<0;1,0>:f                    {Compacted}
        mov (8|M0)               r24.1<2>:f    r10.1<0;1,0>:f                   {Compacted,I@7}
        send.ugm (8|M0)          null     r28     r11:4   0x0            0x04003584           {A@3,$14} // wr:2+4, rd:0; store.ugm.d32x4.a64
        send.ugm (8|M0)          null     r22     r11:4   0x0            0x04003584           {A@2,$15} // wr:2+4, rd:0; store.ugm.d32x4.a64
        send.ugm (8|M0)          null     r24     r15:4   0x0            0x04003584           {A@1,$0} // wr:2+4, rd:0; store.ugm.d32x4.a64
L7176:
        join (8|M0)                          L7192
L7192:
(W)     mov (8|M0)               r127.0<1>:f   r27.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L7216:
(W)     mov (16|M0)              null<1>:ud    0x2951E0CB:ud
(W)     mov (16|M0)              null<1>:ud    0x947A9D8E:ud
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
