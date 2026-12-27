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
(W)     mov (8|M0)               r42.0<1>:ud   r0.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     add3 (1|M0)              r43.0<1>:d    r5.2<0;0>:d       r42.1<0;0>:d      1:w               {A@1}
        mov (8|M0)               r50.0<1>:d    r1.0<1;1,0>:uw                   {$0.dst}
(W)     shl (1|M0)               r3.1<1>:d     r42.1<0;1,0>:d    4:w               {Compacted,$1.dst}
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r43.0<0;1,0>:ud   r50.0<1;1,0>:ud  {I@2}
(W)     add (1|M0)               r3.0<1>:d     r5.2<0;1,0>:d     r5.3<0;1,0>:d
(W)     add (1|M0)               r4.0<1>:d     r3.1<0;1,0>:d     r42.6<0;1,0>:d   {I@3}
(W)     shl (1|M0)               r2.0<1>:d     r42.6<0;1,0>:d    6:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r4.0<0;1,0>:d     r3.0<0;1,0>:uw   {Compacted,I@2}
(W)     shl (1|M0)               r43.2<1>:d    r42.6<0;1,0>:d    7:w
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r3.0<0;1,0>:ud    0x201:uw
(W)     and (1|M0)               r43.1<1>:d    r2.0<0;1,0>:d     -128:w               {Compacted,I@4}
(W)     mach (1|M0)              r45.0<1>:d    r4.0<0;1,0>:d     r3.0<0;1,0>:d    {Compacted}
(f0.0)  goto (8|M0)                          L496                  L496
L472:
        mov (8|M0)               r46.0<1>:f    -inf:f                               {Compacted}
        goto (8|M0)                          L496                  L15656
L496:
        join (8|M0)                          L15656
L512:
(W)     mul (1|M0)               r2.0<1>:d     r42.1<0;1,0>:d    6144:w
(W)     shl (1|M0)               r4.0<1>:d     r42.6<0;1,0>:d    8:w               {Compacted}
(W)     shl (1|M0)               r43.4<1>:d    r43.1<0;1,0>:d    1:w               {I@7}
(W)     add (1|M0)               r2.1<1>:d     r5.4<0;1,0>:d     r2.0<0;1,0>:d    {I@3}
(W)     mov (1|M0)               r54.6<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r55.0<1>:f    r50.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r46.0<1>:f    -inf:f                               {Compacted}
(W)     add3 (1|M0)              r43.3<1>:d    r5.4<0;0>:d       r2.0<0;0>:d       r4.0<0>:d        {I@3}
(W)     add (1|M0)               r43.5<1>:d    r5.5<0;1,0>:d     r43.4<0;1,0>:d   {I@3}
(W)     add3 (1|M0)              r43.6<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       32:w               {I@3}
(W)     add3 (1|M0)              r43.7<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       64:w
(W)     add3 (1|M0)              r45.1<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       96:w
(W)     add3 (1|M0)              r45.2<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       128:w
(W)     add3 (1|M0)              r45.3<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       160:w
(W)     add3 (1|M0)              r45.4<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       192:w
(W)     add3 (1|M0)              r45.5<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       224:w
(W)     add3 (1|M0)              r45.6<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       4:w
(W)     add3 (1|M0)              r45.7<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       8:w
(W)     add3 (1|M0)              r47.0<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       12:w
(W)     add3 (1|M0)              r47.1<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       16:w
(W)     add3 (1|M0)              r47.2<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       20:w
(W)     add3 (1|M0)              r47.3<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       24:w
(W)     add3 (1|M0)              r47.4<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       28:w
(W)     add3 (1|M0)              r47.5<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       36:w
(W)     add3 (1|M0)              r47.6<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       40:w
(W)     add3 (1|M0)              r47.7<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       44:w
(W)     add3 (1|M0)              r48.0<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       48:w
(W)     add3 (1|M0)              r48.1<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       52:w
(W)     add3 (1|M0)              r48.2<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       56:w
(W)     add3 (1|M0)              r48.3<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       60:w
(W)     add3 (1|M0)              r48.4<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       68:w
(W)     add3 (1|M0)              r48.5<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       72:w
(W)     add3 (1|M0)              r48.6<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       76:w
(W)     add3 (1|M0)              r48.7<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       80:w
(W)     add3 (1|M0)              r49.0<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       84:w
(W)     add3 (1|M0)              r49.1<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       88:w
(W)     add3 (1|M0)              r49.2<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       92:w
(W)     add3 (1|M0)              r49.3<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       100:w
(W)     add3 (1|M0)              r49.4<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       104:w
(W)     add3 (1|M0)              r49.5<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       108:w
(W)     add3 (1|M0)              r49.6<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       112:w
(W)     add3 (1|M0)              r49.7<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       116:w
(W)     add3 (1|M0)              r51.0<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       120:w
(W)     add3 (1|M0)              r51.1<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       124:w
(W)     add3 (1|M0)              r51.2<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       132:w
(W)     add3 (1|M0)              r51.3<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       136:w
(W)     add3 (1|M0)              r51.4<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       140:w
(W)     add3 (1|M0)              r51.5<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       144:w
(W)     add3 (1|M0)              r51.6<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       148:w
(W)     add3 (1|M0)              r51.7<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       152:w
(W)     add3 (1|M0)              r52.0<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       156:w
(W)     add3 (1|M0)              r52.1<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       164:w
(W)     add3 (1|M0)              r52.2<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       168:w
(W)     add3 (1|M0)              r52.3<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       172:w
(W)     add3 (1|M0)              r52.4<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       176:w
(W)     add3 (1|M0)              r52.5<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       180:w
(W)     add3 (1|M0)              r52.6<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       184:w
(W)     add3 (1|M0)              r52.7<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       188:w
(W)     add3 (1|M0)              r53.0<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       196:w
(W)     add3 (1|M0)              r53.1<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       200:w
(W)     add3 (1|M0)              r53.2<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       204:w
(W)     add3 (1|M0)              r53.3<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       208:w
(W)     add3 (1|M0)              r53.4<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       212:w
(W)     add3 (1|M0)              r53.5<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       216:w
(W)     add3 (1|M0)              r53.6<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       220:w
(W)     add3 (1|M0)              r53.7<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       228:w
(W)     add3 (1|M0)              r54.0<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       232:w
(W)     add3 (1|M0)              r54.1<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       236:w
(W)     add3 (1|M0)              r54.2<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       240:w
(W)     add3 (1|M0)              r54.3<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       244:w
(W)     add3 (1|M0)              r54.4<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       248:w
(W)     add3 (1|M0)              r54.5<1>:d    r2.1<0;0>:d       r4.0<0;0>:d       252:w
// Key loop, eight keys a thread (lane = key k = 8 * thread + lane + 128n).
// Query: 128 BF16 once as a 64-dword block (r8-r15), then as floats: element 16m+2n in r(16+m).n, 16m+2n+1 in r(24+m).n.
// Keys: eight d32x8 gathers a key row (block m = bytes 32m..32m+31); register 8m+j holds elements 16m+2j (low word) and 16m+2j+1.
// The dot is one fma chain over elements 0..127 in order, as before. Gathers for the next 128 keys are sent under the loop condition.
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               a0.2<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r7.0<1>:ud    r43.3<0;1,0>:d                   {A@1}
        shl (8|M0)               r40.0<1>:d    r55.0<1;1,0>:d    11:w             {A@1}
(W)     send.ugm (1|M0)          r8       r7      null:0  a0.0        0x2280F500           {ExBSO,A@1,$0} // load.ugm.d32x64t.a32.bss
        add (8|M0)               r32.0<1>:d    r40.0<1;1,0>:d    r43.5<0;1,0>:d   {A@1}
        add (8|M0)               r33.0<1>:d    r32.0<1;1,0>:d    32:w             {A@1}
        add (8|M0)               r34.0<1>:d    r32.0<1;1,0>:d    64:w             {I@2}
        add (8|M0)               r35.0<1>:d    r32.0<1;1,0>:d    96:w             {I@3}
        add (8|M0)               r36.0<1>:d    r32.0<1;1,0>:d    128:w            {I@4}
        add (8|M0)               r37.0<1>:d    r32.0<1;1,0>:d    160:w            {I@5}
        add (8|M0)               r38.0<1>:d    r32.0<1;1,0>:d    192:w            {I@6}
        add (8|M0)               r39.0<1>:d    r32.0<1;1,0>:d    224:w            {I@7}
        send.ugm (8|M0)          r64      r32     null:0  a0.2        0x22804500           {ExBSO,A@1,$8} // load.ugm.d32x8.a32.bss
        send.ugm (8|M0)          r72      r33     null:0  a0.2        0x22804500           {ExBSO,A@1,$9}
        send.ugm (8|M0)          r80      r34     null:0  a0.2        0x22804500           {ExBSO,A@1,$10}
        send.ugm (8|M0)          r88      r35     null:0  a0.2        0x22804500           {ExBSO,A@1,$11}
        send.ugm (8|M0)          r96      r36     null:0  a0.2        0x22804500           {ExBSO,A@1,$12}
        send.ugm (8|M0)          r104     r37     null:0  a0.2        0x22804500           {ExBSO,A@1,$13}
        send.ugm (8|M0)          r112     r38     null:0  a0.2        0x22804500           {ExBSO,A@1,$14}
        send.ugm (8|M0)          r120     r39     null:0  a0.2        0x22804500           {ExBSO,A@1,$15}
(W)     shl (16|M0)              r16.0<1>:ud   r8.0<1;1,0>:ud    16:w             {$0.dst}
(W)     shl (16|M0)              r18.0<1>:ud   r10.0<1;1,0>:ud   16:w
(W)     shl (16|M0)              r20.0<1>:ud   r12.0<1;1,0>:ud   16:w
(W)     shl (16|M0)              r22.0<1>:ud   r14.0<1;1,0>:ud   16:w
(W)     and (16|M0)              r24.0<1>:ud   r8.0<1;1,0>:ud    0xFFFF0000:ud
(W)     and (16|M0)              r26.0<1>:ud   r10.0<1;1,0>:ud   0xFFFF0000:ud
(W)     and (16|M0)              r28.0<1>:ud   r12.0<1;1,0>:ud   0xFFFF0000:ud
(W)     and (16|M0)              r30.0<1>:ud   r14.0<1;1,0>:ud   0xFFFF0000:ud
L90500:
        sync.nop                             null                             {$3.src}
        sync.nop                             null                             {$4.src}
        add (8|M0)               r57.0<1>:d    r55.0<1;1,0>:d    128:w            {A@1}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r57.0<1;1,0>:ud   r43.0<0;1,0>:ud  {A@1}
// the key two rounds on, for the look-ahead below: it exists where f1.0 is set
        add (8|M0)               r41.0<1>:d    r57.0<1;1,0>:d    128:w            {A@1}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r41.0<1;1,0>:ud   r43.0<0;1,0>:ud  {I@1}
// block 0, elements 0..15
        sync.nop                             null                             {$8.dst}
(W)     mov (16|M0)              r64.0<1>:uw   r64.0<1;8,2>:uw                  {A@1}
        mad (8|M0)               acc0.0<1>:f   r54.6<0;0>:f      r64.0<1;0>:bf     r16.0<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r64.8<1;0>:bf     r24.0<0>:f        {A@1}
(W)     mov (16|M0)              r65.0<1>:uw   r65.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r65.0<1;0>:bf     r16.1<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r65.8<1;0>:bf     r24.1<0>:f        {A@1}
(W)     mov (16|M0)              r66.0<1>:uw   r66.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r66.0<1;0>:bf     r16.2<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r66.8<1;0>:bf     r24.2<0>:f        {A@1}
(W)     mov (16|M0)              r67.0<1>:uw   r67.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r67.0<1;0>:bf     r16.3<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r67.8<1;0>:bf     r24.3<0>:f        {A@1}
(W)     mov (16|M0)              r68.0<1>:uw   r68.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r68.0<1;0>:bf     r16.4<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r68.8<1;0>:bf     r24.4<0>:f        {A@1}
(W)     mov (16|M0)              r69.0<1>:uw   r69.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r69.0<1;0>:bf     r16.5<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r69.8<1;0>:bf     r24.5<0>:f        {A@1}
(W)     mov (16|M0)              r70.0<1>:uw   r70.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r70.0<1;0>:bf     r16.6<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r70.8<1;0>:bf     r24.6<0>:f        {A@1}
(W)     mov (16|M0)              r71.0<1>:uw   r71.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r71.0<1;0>:bf     r16.7<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r71.8<1;0>:bf     r24.7<0>:f        {A@1}
        add (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    262144:d         {A@1}
(f1.1)  send.ugm (8|M0)          r64      r32     null:0  a0.2        0x22804500           {ExBSO,A@1,$8}
// Look ahead: the four lines of each lane's key slice two rounds on (r32 is one round on), one dword a lane,
// unused, so that the next round's gathers find them in the caches.
        sync.allrd                           ($1,$2,$5,$6)
        add (8|M0)               r60.0<1>:d    r32.0<1;1,0>:d    262144:d         {A@1}
        add (8|M0)               r61.0<1>:d    r60.0<1;1,0>:d    64:w             {I@1}
        add (8|M0)               r62.0<1>:d    r60.0<1;1,0>:d    128:w            {I@2}
        add (8|M0)               r63.0<1>:d    r60.0<1;1,0>:d    192:w            {I@3}
(f1.0)  send.ugm (8|M0)          r9       r60     null:0  a0.2        0x22100500           {ExBSO,A@1,$1} // load.ugm.d32.a32.bss[a0.2]
(f1.0)  send.ugm (8|M0)          r13      r61     null:0  a0.2        0x22100500           {ExBSO,A@1,$2}
(f1.0)  send.ugm (8|M0)          r15      r62     null:0  a0.2        0x22100500           {ExBSO,A@1,$5}
(f1.0)  send.ugm (8|M0)          r59      r63     null:0  a0.2        0x22100500           {ExBSO,A@1,$6}
// block 1, elements 16..31
        sync.nop                             null                             {$9.dst}
(W)     mov (16|M0)              r72.0<1>:uw   r72.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r72.0<1;0>:bf     r17.0<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r72.8<1;0>:bf     r25.0<0>:f        {A@1}
(W)     mov (16|M0)              r73.0<1>:uw   r73.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r73.0<1;0>:bf     r17.1<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r73.8<1;0>:bf     r25.1<0>:f        {A@1}
(W)     mov (16|M0)              r74.0<1>:uw   r74.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r74.0<1;0>:bf     r17.2<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r74.8<1;0>:bf     r25.2<0>:f        {A@1}
(W)     mov (16|M0)              r75.0<1>:uw   r75.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r75.0<1;0>:bf     r17.3<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r75.8<1;0>:bf     r25.3<0>:f        {A@1}
(W)     mov (16|M0)              r76.0<1>:uw   r76.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r76.0<1;0>:bf     r17.4<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r76.8<1;0>:bf     r25.4<0>:f        {A@1}
(W)     mov (16|M0)              r77.0<1>:uw   r77.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r77.0<1;0>:bf     r17.5<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r77.8<1;0>:bf     r25.5<0>:f        {A@1}
(W)     mov (16|M0)              r78.0<1>:uw   r78.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r78.0<1;0>:bf     r17.6<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r78.8<1;0>:bf     r25.6<0>:f        {A@1}
(W)     mov (16|M0)              r79.0<1>:uw   r79.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r79.0<1;0>:bf     r17.7<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r79.8<1;0>:bf     r25.7<0>:f        {A@1}
        add (8|M0)               r33.0<1>:d    r33.0<1;1,0>:d    262144:d         {A@1}
(f1.1)  send.ugm (8|M0)          r72      r33     null:0  a0.2        0x22804500           {ExBSO,A@1,$9}
// block 2, elements 32..47
        sync.nop                             null                             {$10.dst}
(W)     mov (16|M0)              r80.0<1>:uw   r80.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r80.0<1;0>:bf     r18.0<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r80.8<1;0>:bf     r26.0<0>:f        {A@1}
(W)     mov (16|M0)              r81.0<1>:uw   r81.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r81.0<1;0>:bf     r18.1<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r81.8<1;0>:bf     r26.1<0>:f        {A@1}
(W)     mov (16|M0)              r82.0<1>:uw   r82.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r82.0<1;0>:bf     r18.2<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r82.8<1;0>:bf     r26.2<0>:f        {A@1}
(W)     mov (16|M0)              r83.0<1>:uw   r83.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r83.0<1;0>:bf     r18.3<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r83.8<1;0>:bf     r26.3<0>:f        {A@1}
(W)     mov (16|M0)              r84.0<1>:uw   r84.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r84.0<1;0>:bf     r18.4<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r84.8<1;0>:bf     r26.4<0>:f        {A@1}
(W)     mov (16|M0)              r85.0<1>:uw   r85.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r85.0<1;0>:bf     r18.5<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r85.8<1;0>:bf     r26.5<0>:f        {A@1}
(W)     mov (16|M0)              r86.0<1>:uw   r86.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r86.0<1;0>:bf     r18.6<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r86.8<1;0>:bf     r26.6<0>:f        {A@1}
(W)     mov (16|M0)              r87.0<1>:uw   r87.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r87.0<1;0>:bf     r18.7<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r87.8<1;0>:bf     r26.7<0>:f        {A@1}
        add (8|M0)               r34.0<1>:d    r34.0<1;1,0>:d    262144:d         {A@1}
(f1.1)  send.ugm (8|M0)          r80      r34     null:0  a0.2        0x22804500           {ExBSO,A@1,$10}
// block 3, elements 48..63
        sync.nop                             null                             {$11.dst}
(W)     mov (16|M0)              r88.0<1>:uw   r88.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r88.0<1;0>:bf     r19.0<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r88.8<1;0>:bf     r27.0<0>:f        {A@1}
(W)     mov (16|M0)              r89.0<1>:uw   r89.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r89.0<1;0>:bf     r19.1<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r89.8<1;0>:bf     r27.1<0>:f        {A@1}
(W)     mov (16|M0)              r90.0<1>:uw   r90.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r90.0<1;0>:bf     r19.2<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r90.8<1;0>:bf     r27.2<0>:f        {A@1}
(W)     mov (16|M0)              r91.0<1>:uw   r91.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r91.0<1;0>:bf     r19.3<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r91.8<1;0>:bf     r27.3<0>:f        {A@1}
(W)     mov (16|M0)              r92.0<1>:uw   r92.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r92.0<1;0>:bf     r19.4<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r92.8<1;0>:bf     r27.4<0>:f        {A@1}
(W)     mov (16|M0)              r93.0<1>:uw   r93.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r93.0<1;0>:bf     r19.5<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r93.8<1;0>:bf     r27.5<0>:f        {A@1}
(W)     mov (16|M0)              r94.0<1>:uw   r94.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r94.0<1;0>:bf     r19.6<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r94.8<1;0>:bf     r27.6<0>:f        {A@1}
(W)     mov (16|M0)              r95.0<1>:uw   r95.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r95.0<1;0>:bf     r19.7<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r95.8<1;0>:bf     r27.7<0>:f        {A@1}
        add (8|M0)               r35.0<1>:d    r35.0<1;1,0>:d    262144:d         {A@1}
(f1.1)  send.ugm (8|M0)          r88      r35     null:0  a0.2        0x22804500           {ExBSO,A@1,$11}
// block 4, elements 64..79
        sync.nop                             null                             {$12.dst}
(W)     mov (16|M0)              r96.0<1>:uw   r96.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r96.0<1;0>:bf     r20.0<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r96.8<1;0>:bf     r28.0<0>:f        {A@1}
(W)     mov (16|M0)              r97.0<1>:uw   r97.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r97.0<1;0>:bf     r20.1<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r97.8<1;0>:bf     r28.1<0>:f        {A@1}
(W)     mov (16|M0)              r98.0<1>:uw   r98.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r98.0<1;0>:bf     r20.2<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r98.8<1;0>:bf     r28.2<0>:f        {A@1}
(W)     mov (16|M0)              r99.0<1>:uw   r99.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r99.0<1;0>:bf     r20.3<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r99.8<1;0>:bf     r28.3<0>:f        {A@1}
(W)     mov (16|M0)              r100.0<1>:uw  r100.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r100.0<1;0>:bf    r20.4<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r100.8<1;0>:bf    r28.4<0>:f        {A@1}
(W)     mov (16|M0)              r101.0<1>:uw  r101.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r101.0<1;0>:bf    r20.5<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r101.8<1;0>:bf    r28.5<0>:f        {A@1}
(W)     mov (16|M0)              r102.0<1>:uw  r102.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r102.0<1;0>:bf    r20.6<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r102.8<1;0>:bf    r28.6<0>:f        {A@1}
(W)     mov (16|M0)              r103.0<1>:uw  r103.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r103.0<1;0>:bf    r20.7<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r103.8<1;0>:bf    r28.7<0>:f        {A@1}
        add (8|M0)               r36.0<1>:d    r36.0<1;1,0>:d    262144:d         {A@1}
(f1.1)  send.ugm (8|M0)          r96      r36     null:0  a0.2        0x22804500           {ExBSO,A@1,$12}
// block 5, elements 80..95
        sync.nop                             null                             {$13.dst}
(W)     mov (16|M0)              r104.0<1>:uw  r104.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r104.0<1;0>:bf    r21.0<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r104.8<1;0>:bf    r29.0<0>:f        {A@1}
(W)     mov (16|M0)              r105.0<1>:uw  r105.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r105.0<1;0>:bf    r21.1<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r105.8<1;0>:bf    r29.1<0>:f        {A@1}
(W)     mov (16|M0)              r106.0<1>:uw  r106.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r106.0<1;0>:bf    r21.2<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r106.8<1;0>:bf    r29.2<0>:f        {A@1}
(W)     mov (16|M0)              r107.0<1>:uw  r107.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r107.0<1;0>:bf    r21.3<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r107.8<1;0>:bf    r29.3<0>:f        {A@1}
(W)     mov (16|M0)              r108.0<1>:uw  r108.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r108.0<1;0>:bf    r21.4<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r108.8<1;0>:bf    r29.4<0>:f        {A@1}
(W)     mov (16|M0)              r109.0<1>:uw  r109.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r109.0<1;0>:bf    r21.5<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r109.8<1;0>:bf    r29.5<0>:f        {A@1}
(W)     mov (16|M0)              r110.0<1>:uw  r110.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r110.0<1;0>:bf    r21.6<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r110.8<1;0>:bf    r29.6<0>:f        {A@1}
(W)     mov (16|M0)              r111.0<1>:uw  r111.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r111.0<1;0>:bf    r21.7<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r111.8<1;0>:bf    r29.7<0>:f        {A@1}
        add (8|M0)               r37.0<1>:d    r37.0<1;1,0>:d    262144:d         {A@1}
(f1.1)  send.ugm (8|M0)          r104     r37     null:0  a0.2        0x22804500           {ExBSO,A@1,$13}
// block 6, elements 96..111
        sync.nop                             null                             {$14.dst}
(W)     mov (16|M0)              r112.0<1>:uw  r112.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r112.0<1;0>:bf    r22.0<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r112.8<1;0>:bf    r30.0<0>:f        {A@1}
(W)     mov (16|M0)              r113.0<1>:uw  r113.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r113.0<1;0>:bf    r22.1<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r113.8<1;0>:bf    r30.1<0>:f        {A@1}
(W)     mov (16|M0)              r114.0<1>:uw  r114.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r114.0<1;0>:bf    r22.2<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r114.8<1;0>:bf    r30.2<0>:f        {A@1}
(W)     mov (16|M0)              r115.0<1>:uw  r115.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r115.0<1;0>:bf    r22.3<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r115.8<1;0>:bf    r30.3<0>:f        {A@1}
(W)     mov (16|M0)              r116.0<1>:uw  r116.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r116.0<1;0>:bf    r22.4<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r116.8<1;0>:bf    r30.4<0>:f        {A@1}
(W)     mov (16|M0)              r117.0<1>:uw  r117.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r117.0<1;0>:bf    r22.5<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r117.8<1;0>:bf    r30.5<0>:f        {A@1}
(W)     mov (16|M0)              r118.0<1>:uw  r118.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r118.0<1;0>:bf    r22.6<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r118.8<1;0>:bf    r30.6<0>:f        {A@1}
(W)     mov (16|M0)              r119.0<1>:uw  r119.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r119.0<1;0>:bf    r22.7<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r119.8<1;0>:bf    r30.7<0>:f        {A@1}
        add (8|M0)               r38.0<1>:d    r38.0<1;1,0>:d    262144:d         {A@1}
(f1.1)  send.ugm (8|M0)          r112     r38     null:0  a0.2        0x22804500           {ExBSO,A@1,$14}
// block 7, elements 112..127; the sum ends in r12
        sync.nop                             null                             {$15.dst}
(W)     mov (16|M0)              r120.0<1>:uw  r120.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r120.0<1;0>:bf    r23.0<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r120.8<1;0>:bf    r31.0<0>:f        {A@1}
(W)     mov (16|M0)              r121.0<1>:uw  r121.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r121.0<1;0>:bf    r23.1<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r121.8<1;0>:bf    r31.1<0>:f        {A@1}
(W)     mov (16|M0)              r122.0<1>:uw  r122.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r122.0<1;0>:bf    r23.2<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r122.8<1;0>:bf    r31.2<0>:f        {A@1}
(W)     mov (16|M0)              r123.0<1>:uw  r123.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r123.0<1;0>:bf    r23.3<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r123.8<1;0>:bf    r31.3<0>:f        {A@1}
(W)     mov (16|M0)              r124.0<1>:uw  r124.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r124.0<1;0>:bf    r23.4<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r124.8<1;0>:bf    r31.4<0>:f        {A@1}
(W)     mov (16|M0)              r125.0<1>:uw  r125.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r125.0<1;0>:bf    r23.5<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r125.8<1;0>:bf    r31.5<0>:f        {A@1}
(W)     mov (16|M0)              r126.0<1>:uw  r126.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r126.0<1;0>:bf    r23.6<0>:f        {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r126.8<1;0>:bf    r31.6<0>:f        {A@1}
(W)     mov (16|M0)              r127.0<1>:uw  r127.0<1;8,2>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r127.0<1;0>:bf    r23.7<0>:f        {A@1}
        mad (8|M0)               r12.0<1>:f    acc0.0<1;0>:f     r127.8<1;0>:bf    r31.7<0>:f        {A@1}
        add (8|M0)               r39.0<1>:d    r39.0<1;1,0>:d    262144:d         {A@1}
(f1.1)  send.ugm (8|M0)          r120     r39     null:0  a0.2        0x22804500           {ExBSO,A@1,$15}
(W)     jmpi                                 L90600
L1632:
(W)     mov (1|M0)               a0.2<1>:ud    r6.0<0;1,0>:d                    {A@1}
        shl (8|M0)               r4.0<1>:d     r55.0<1;1,0>:d    11:w               {Compacted,F@2}
        sync.nop                             null                             {Compacted,$3.src}
(W)     mov (1|M0)               r2.0<1>:ud    r43.3<0;1,0>:d                   {$4.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     send.ugm (1|M0)          r5       r2      null:0  a0.2        0x22100500           {ExBSO,A@2,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        add3 (8|M0)              r3.0<1>:d     r5.5<0;0>:d       r43.4<0;0>:d      r4.0<1>:d        {$5.dst}
(W)     mov (1|M0)               r7.0<1>:ud    r45.6<0;1,0>:d
        send.ugm (8|M0)          r8       r3      null:0  a0.0        0x22100500           {ExBSO,A@2,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r9       r7      null:0  a0.2        0x22100500           {ExBSO,A@1,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        add3 (8|M0)              r10.0<1>:d    r43.5<0;0>:d      r4.0<1;0>:d       4:w
(W)     mov (1|M0)               r12.0<1>:ud   r45.7<0;1,0>:d
        send.ugm (8|M0)          r11      r10     null:0  a0.0        0x22100500           {ExBSO,A@2,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r13      r12     null:0  a0.2        0x22100500           {ExBSO,A@1,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        add3 (8|M0)              r14.0<1>:d    r43.5<0;0>:d      r4.0<1;0>:d       8:w
(W)     mov (1|M0)               r16.0<1>:f    r47.0<0;1,0>:f                   {Compacted}
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r15      r14     null:0  a0.0        0x22100500           {ExBSO,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r17      r16     null:0  a0.2        0x22100500           {ExBSO,A@1,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        add3 (8|M0)              r2.0<1>:d     r43.5<0;0>:d      r4.0<1;0>:d       12:w
(W)     mov (1|M0)               r19.0<1>:ud   r47.1<0;1,0>:d
        send.ugm (8|M0)          r18      r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$6.src}
(W)     send.ugm (1|M0)          r3       r19     null:0  a0.2        0x22100500           {ExBSO,A@1,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        add3 (8|M0)              r7.0<1>:d     r43.5<0;0>:d      r4.0<1;0>:d       16:w               {$7.src}
(W)     mov (1|M0)               r10.0<1>:ud   r47.2<0;1,0>:d                   {$8.src}
        send.ugm (8|M0)          r20      r7      null:0  a0.0        0x22100500           {ExBSO,A@2,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r21      r10     null:0  a0.2        0x22100500           {ExBSO,A@1,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        add3 (8|M0)              r12.0<1>:d    r43.5<0;0>:d      r4.0<1;0>:d       20:w               {$9.src}
(W)     mov (1|M0)               r14.0<1>:ud   r47.3<0;1,0>:d                   {$10.src}
        send.ugm (8|M0)          r22      r12     null:0  a0.0        0x22100500           {ExBSO,A@2,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r23      r14     null:0  a0.2        0x22100500           {ExBSO,A@1,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        add3 (8|M0)              r16.0<1>:d    r43.5<0;0>:d      r4.0<1;0>:d       24:w               {$11.src}
(W)     mov (1|M0)               r2.0<1>:ud    r47.4<0;1,0>:d                   {$12.src}
        send.ugm (8|M0)          r24      r16     null:0  a0.0        0x22100500           {ExBSO,A@2,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r25      r2      null:0  a0.2        0x22100500           {ExBSO,A@1,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        add3 (8|M0)              r19.0<1>:d    r43.5<0;0>:d      r4.0<1;0>:d       28:w               {$13.src}
(W)     mov (1|M0)               r7.0<1>:ud    r43.6<0;1,0>:d                   {$14.src}
        send.ugm (8|M0)          r26      r19     null:0  a0.0        0x22100500           {ExBSO,A@2,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r27      r7      null:0  a0.2        0x22100500           {ExBSO,A@1,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        add3 (8|M0)              r10.0<1>:d    r43.5<0;0>:d      r4.0<1;0>:d       32:w               {$15.src}
(W)     mov (1|M0)               r12.0<1>:ud   r47.5<0;1,0>:d                   {$0.src}
        send.ugm (8|M0)          r28      r10     null:0  a0.0        0x22100500           {ExBSO,A@2,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r29      r12     null:0  a0.2        0x22100500           {ExBSO,A@1,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        add3 (8|M0)              r14.0<1>:d    r43.5<0;0>:d      r4.0<1;0>:d       36:w               {$1.src}
(W)     mov (1|M0)               r16.0<1>:ud   r47.6<0;1,0>:d                   {$2.src}
        send.ugm (8|M0)          r30      r14     null:0  a0.0        0x22100500           {ExBSO,A@2,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r31      r16     null:0  a0.2        0x22100500           {ExBSO,A@1,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        add3 (8|M0)              r32.0<1>:d    r43.5<0;0>:d      r4.0<1;0>:d       40:w
(W)     mov (1|M0)               r33.0<1>:ud   r47.7<0;1,0>:d
        send.ugm (8|M0)          r19      r32     null:0  a0.0        0x22100500           {ExBSO,A@2,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$6.src}
(W)     send.ugm (1|M0)          r10      r33     null:0  a0.2        0x22100500           {ExBSO,A@1,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        add3 (8|M0)              r16.0<1>:d    r43.5<0;0>:d      r4.0<1;0>:d       44:w               {$9.src}
        send.ugm (8|M0)          r34      r16     null:0  a0.0        0x22100500           {ExBSO,A@1,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               r2.0<1>:f     r5.0<0;1,0>:f                    {Compacted,$5.src}
(W)     mov (1|M0)               r2.1<1>:d     r2.0<0;1,0>:uw                   {F@1}
        mov (8|M0)               acc0.0<1>:d   r8.0<2;1,0>:uw                   {$6.dst}
(W)     mov (1|M0)               r3.1<1>:d     r2.1<0;1,0>:uw                   {$13.dst}
        mov (8|M0)               acc2.0<1>:d   r8.1<2;1,0>:uw
(W)     mov (1|M0)               r2.2<1>:d     r9.0<0;1,0>:d                    {$7.dst}
        sync.nop                             null                             {Compacted,$7.src}
(W)     shl (1|M0)               r12.0<1>:d    r2.1<0;1,0>:d     16:w               {Compacted,I@5}
        shl (8|M0)               r7.0<1>:d     acc0.0<1;1,0>:d   16:w               {$3.src}
(W)     mov (1|M0)               r9.0<1>:f     r48.0<0;1,0>:f                   {Compacted,I@3}
(W)     shl (1|M0)               r5.0<1>:d     r3.1<0;1,0>:d     16:w               {Compacted}
        sync.nop                             null                             {Compacted,F@1}
        sync.nop                             null                             {Compacted,$10.src}
(W)     send.ugm (1|M0)          r32      r9      null:0  a0.2        0x22100500           {ExBSO,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        shl (8|M0)               r14.0<1>:d    acc2.0<1;1,0>:d   16:w               {$8.src}
        mov (8|M0)               acc0.0<1>:d   r11.0<2;1,0>:uw                  {$8.dst}
(W)     mov (1|M0)               r5.1<1>:d     r2.4<0;1,0>:uw
        mad (8|M0)               acc2.0<1>:f   r54.6<0;0>:f      r7.0<1;0>:f       r12.0<0>:f       {Compacted,A@3}
        add3 (8|M0)              r12.0<1>:d    r43.5<0;0>:d      r4.0<1;0>:d       48:w               {F@1}
(W)     mov (1|M0)               r6.5<1>:d     r13.0<0;1,0>:d                   {$9.dst}
        send.ugm (8|M0)          r16      r12     null:0  a0.0        0x22100500           {ExBSO,A@2,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               r6.6<1>:d     r2.5<0;1,0>:uw
(W)     mov (1|M0)               r9.0<1>:ud    r48.1<0;1,0>:d                   {$13.src}
        shl (8|M0)               r38.0<1>:d    acc0.0<1;1,0>:d   16:w
(W)     shl (1|M0)               r8.0<1>:d     r5.1<0;1,0>:d     16:w               {Compacted}
        mov (8|M0)               acc0.0<1>:d   r11.1<2;1,0>:uw
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r14.0<1;0>:f      r5.0<0>:f        {Compacted}
(W)     send.ugm (1|M0)          r5       r9      null:0  a0.2        0x22100500           {ExBSO,A@1,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        mov (8|M0)               r39.0<1>:d    r15.0<2;1,0>:uw                  {$10.dst}
(W)     mov (1|M0)               r3.1<1>:d     r6.10<0;1,0>:uw
(W)     shl (1|M0)               r17.1<1>:d    r6.6<0;1,0>:d     16:w               {$11.dst}
        shl (8|M0)               r7.0<1>:d     acc0.0<1;1,0>:d   16:w
        mad (8|M0)               acc0.0<1>:f   acc2.0<1;0>:f     r38.0<1;0>:f      r8.0<0>:f        {Compacted,A@1}
        add3 (8|M0)              r8.0<1>:d     r43.5<0;0>:d      r4.0<1;0>:d       52:w               {F@1}
(W)     mov (1|M0)               r3.2<1>:d     r17.0<0;1,0>:d
        send.ugm (8|M0)          r12      r8      null:0  a0.0        0x22100500           {ExBSO,A@2,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               r10.1<1>:d    r6.11<0;1,0>:uw                  {$11.dst}
        mov (8|M0)               acc2.0<1>:d   r15.1<2;1,0>:uw
        shl (8|M0)               r39.0<1>:d    r39.0<1;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r5.1<1>:d     r3.1<0;1,0>:d     16:w               {Compacted,$15.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r7.0<1;0>:f       r17.1<0>:f       {Compacted}
(W)     mov (1|M0)               r7.0<1>:ud    r48.2<0;1,0>:d                   {F@1}
        mov (8|M0)               r14.0<1>:d    r18.0<2;1,0>:uw                  {$12.dst}
(W)     send.ugm (1|M0)          r9       r7      null:0  a0.2        0x22100500           {ExBSO,A@2,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
(W)     mov (1|M0)               r13.1<1>:d    r3.4<0;1,0>:uw
        add3 (8|M0)              r8.0<1>:d     r43.5<0;0>:d      r4.0<1;0>:d       56:w               {$0.src}
(W)     shl (1|M0)               r13.0<1>:d    r10.1<0;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r11.0<1>:d    acc2.0<1;1,0>:d   16:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r39.0<1;0>:f      r5.1<0>:f        {Compacted}
        send.ugm (8|M0)          r15      r8      null:0  a0.0        0x22100500           {ExBSO,A@3,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               r9.1<1>:d     r3.0<0;1,0>:d                    {$11.dst}
(W)     mov (1|M0)               r6.5<1>:d     r3.5<0;1,0>:uw
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r9.2<1>:d     r13.1<0;1,0>:d    16:w
        mov (8|M0)               acc2.0<1>:d   r18.1<2;1,0>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r11.0<1;0>:f      r13.0<0>:f       {Compacted,I@6}
(W)     mov (1|M0)               r11.0<1>:ud   r48.3<0;1,0>:d                   {F@1}
        mov (8|M0)               r7.0<1>:d     r20.0<2;1,0>:uw                  {$14.dst}
(W)     send.ugm (1|M0)          r13      r11     null:0  a0.2        0x22100500           {ExBSO,A@2,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        add3 (8|M0)              r8.0<1>:d     r43.5<0;0>:d      r4.0<1;0>:d       60:w               {$1.src}
(W)     mov (1|M0)               r10.1<1>:d    r9.2<0;1,0>:uw
(W)     shl (1|M0)               r5.1<1>:d     r6.5<0;1,0>:d     16:w
        shl (8|M0)               r2.0<1>:d     acc2.0<1;1,0>:d   16:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r9.2<0>:f        {Compacted}
        send.ugm (8|M0)          r17      r8      null:0  a0.0        0x22100500           {ExBSO,A@4,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               r10.2<1>:d    r21.0<0;1,0>:d                   {$15.dst}
(W)     mov (1|M0)               r3.0<1>:d     r9.3<0;1,0>:uw
        shl (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     16:w               {Compacted}
        sync.nop                             null                             {Compacted,$11.dst}
(W)     shl (1|M0)               r13.1<1>:d    r10.1<0;1,0>:d    16:w               {Compacted,I@6}
        mov (8|M0)               acc2.0<1>:d   r20.1<2;1,0>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r2.0<1;0>:f       r5.1<0>:f        {Compacted,I@6}
(W)     mov (1|M0)               r2.0<1>:ud    r43.7<0;1,0>:d                   {F@1}
        mov (8|M0)               r11.0<1>:d    r22.0<2;1,0>:uw                  {$0.dst}
(W)     send.ugm (1|M0)          r21      r2      null:0  a0.2        0x22100500           {ExBSO,A@2,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
(W)     mov (1|M0)               r6.5<1>:d     r10.4<0;1,0>:uw
(W)     shl (1|M0)               r25.1<1>:d    r3.0<0;1,0>:d     16:w               {Compacted,$5.dst}
        shl (8|M0)               r14.0<1>:d    acc2.0<1;1,0>:d   16:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r7.0<1;0>:f       r13.1<0>:f       {Compacted}
        add3 (8|M0)              r3.0<1>:d     r43.5<0;0>:d      r4.0<1;0>:d       64:w
(W)     mov (1|M0)               r9.2<1>:d     r10.5<0;1,0>:uw
        send.ugm (8|M0)          r8       r3      null:0  a0.0        0x22100500           {ExBSO,A@2,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               r5.1<1>:d     r23.0<0;1,0>:d                   {$1.dst}
        shl (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r9.1<1>:d     r6.5<0;1,0>:d     16:w
        mov (8|M0)               acc2.0<1>:d   r22.1<2;1,0>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r25.1<0>:f       {Compacted}
(W)     mov (1|M0)               r14.0<1>:ud   r48.4<0;1,0>:d                   {F@1}
        sync.nop                             null                             {Compacted,$15.src}
        mov (8|M0)               r2.0<1>:d     r24.0<2;1,0>:uw                  {$2.dst}
(W)     send.ugm (1|M0)          r18      r14     null:0  a0.2        0x22100500           {ExBSO,A@2,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
(W)     shl (1|M0)               r13.1<1>:d    r9.2<0;1,0>:d     16:w
(W)     mov (1|M0)               r13.2<1>:d    r5.2<0;1,0>:uw
        shl (8|M0)               r7.0<1>:d     acc2.0<1;1,0>:d   16:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r11.0<1;0>:f      r9.1<0>:f        {Compacted}
        add3 (8|M0)              r11.0<1>:d    r43.5<0;0>:d      r4.0<1;0>:d       68:w               {F@1}
        mov (8|M0)               acc2.0<1>:d   r24.1<2;1,0>:uw
        send.ugm (8|M0)          r22      r11     null:0  a0.0        0x22100500           {ExBSO,A@2,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               r6.6<1>:d     r5.3<0;1,0>:uw
(W)     mov (1|M0)               r6.5<1>:d     r25.0<0;1,0>:d
        shl (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     16:w               {Compacted}
(W)     shl (1|M0)               r21.1<1>:d    r13.2<0;1,0>:d    16:w               {$15.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r7.0<1;0>:f       r13.1<0>:f       {Compacted}
(W)     mov (1|M0)               r7.0<1>:ud    r48.5<0;1,0>:d                   {F@1}
        sync.nop                             null                             {Compacted,$5.src}
        mov (8|M0)               r14.0<1>:d    r26.0<2;1,0>:uw                  {$4.dst}
(W)     send.ugm (1|M0)          r20      r7      null:0  a0.2        0x22100500           {ExBSO,A@2,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        shl (8|M0)               r3.0<1>:d     acc2.0<1;1,0>:d   16:w               {$11.src}
        add3 (8|M0)              r11.0<1>:d    r43.5<0;0>:d      r4.0<1;0>:d       72:w               {$4.src}
(W)     shl (1|M0)               r9.1<1>:d     r6.6<0;1,0>:d     16:w
(W)     mov (1|M0)               r9.2<1>:d     r6.10<0;1,0>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r2.0<1;0>:f       r21.1<0>:f       {Compacted}
        send.ugm (8|M0)          r23      r11     null:0  a0.0        0x22100500           {ExBSO,A@3,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mov (8|M0)               acc2.0<1>:d   r26.1<2;1,0>:uw
(W)     mov (1|M0)               r10.1<1>:d    r6.11<0;1,0>:uw
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    16:w               {Compacted}
(W)     mov (1|M0)               r7.0<1>:ud    r48.6<0;1,0>:d                   {$15.src}
(W)     shl (1|M0)               r5.1<1>:d     r9.2<0;1,0>:d     16:w               {I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r3.0<1;0>:f       r9.1<0>:f        {Compacted}
(W)     send.ugm (1|M0)          r33      r7      null:0  a0.2        0x22100500           {ExBSO,A@2,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
(W)     mov (1|M0)               r2.0<1>:f     r27.0<0;1,0>:f                   {Compacted,$3.dst}
        shl (8|M0)               r35.0<1>:d    acc2.0<1;1,0>:d   16:w
(W)     shl (1|M0)               r13.1<1>:d    r10.1<0;1,0>:d    16:w               {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r5.1<0>:f        {Compacted,I@3}
        add3 (8|M0)              r14.0<1>:d    r43.5<0;0>:d      r4.0<1;0>:d       76:w               {F@1}
        mov (8|M0)               acc2.0<1>:d   r28.0<2;1,0>:uw                  {$6.dst}
        send.ugm (8|M0)          r25      r14     null:0  a0.0        0x22100500           {ExBSO,A@2,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               r2.1<1>:d     r2.0<0;1,0>:uw
        mad (8|M0)               r40.0<1>:f    acc0.0<1;0>:f     r35.0<1;0>:f      r13.1<0>:f       {Compacted}
(W)     mov (1|M0)               r24.0<1>:ud   r48.7<0;1,0>:d
        mov (8|M0)               acc0.0<1>:d   r28.1<2;1,0>:uw                  {F@1}
(W)     send.ugm (1|M0)          r27      r24     null:0  a0.2        0x22100500           {ExBSO,A@2,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
(W)     mov (1|M0)               r6.5<1>:d     r2.1<0;1,0>:uw
        shl (8|M0)               r3.0<1>:d     acc2.0<1;1,0>:d   16:w
        add3 (8|M0)              r14.0<1>:d    r43.5<0;0>:d      r4.0<1;0>:d       80:w               {$7.src}
(W)     shl (1|M0)               r9.1<1>:d     r2.1<0;1,0>:d     16:w               {Compacted}
        send.ugm (8|M0)          r28      r14     null:0  a0.0        0x22100500           {ExBSO,A@2,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               r2.2<1>:d     r29.0<0;1,0>:d                   {$7.dst}
        shl (8|M0)               r11.0<1>:d    acc0.0<1;1,0>:d   16:w               {$3.src}
(W)     shl (1|M0)               r5.1<1>:d     r6.5<0;1,0>:d     16:w
        mad (8|M0)               acc0.0<1>:f   r40.0<1;0>:f      r3.0<1;0>:f       r9.1<0>:f        {Compacted,A@2}
        mov (8|M0)               acc2.0<1>:d   r30.0<2;1,0>:uw                  {$8.dst}
(W)     mov (1|M0)               r10.1<1>:d    r2.4<0;1,0>:uw
        mad (8|M0)               r29.0<1>:f    acc0.0<1;0>:f     r11.0<1;0>:f      r5.1<0>:f        {Compacted,I@3}
(W)     mov (1|M0)               r11.0<1>:f    r49.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r13.2<1>:d    r2.5<0;1,0>:uw
        sync.nop                             null                             {Compacted,F@1}
        sync.nop                             null                             {Compacted,$8.src}
(W)     send.ugm (1|M0)          r24      r11     null:0  a0.2        0x22100500           {ExBSO,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        mov (8|M0)               acc0.0<1>:d   r30.1<2;1,0>:uw
        shl (8|M0)               r7.0<1>:d     acc2.0<1;1,0>:d   16:w               {$6.src}
(W)     shl (1|M0)               r13.1<1>:d    r10.1<0;1,0>:d    16:w               {Compacted,I@4}
(W)     mov (1|M0)               r10.2<1>:d    r31.0<0;1,0>:d                   {$9.dst}
        add3 (8|M0)              r14.0<1>:d    r43.5<0;0>:d      r4.0<1;0>:d       84:w               {$9.src}
(W)     shl (1|M0)               r9.1<1>:d     r13.2<0;1,0>:d    16:w               {I@6}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   16:w
        mad (8|M0)               acc0.0<1>:f   r29.0<1;0>:f      r7.0<1;0>:f       r13.1<0>:f       {Compacted,A@1}
        send.ugm (8|M0)          r29      r14     null:0  a0.0        0x22100500           {ExBSO,A@1,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               r2.0<1>:d     r10.5<0;1,0>:uw
        mad (8|M0)               r26.0<1>:f    acc0.0<1;0>:f     r3.0<1;0>:f       r9.1<0>:f        {Compacted}
(W)     mov (1|M0)               r3.0<1>:ud    r49.1<0;1,0>:d                   {F@1}
        mov (8|M0)               acc2.0<1>:d   r19.0<2;1,0>:uw                  {$10.dst}
(W)     send.ugm (1|M0)          r35      r3      null:0  a0.2        0x22100500           {ExBSO,A@2,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
(W)     mov (1|M0)               r6.5<1>:d     r10.4<0;1,0>:uw
(W)     shl (1|M0)               r13.1<1>:d    r2.0<0;1,0>:d     16:w               {Compacted}
        add3 (8|M0)              r2.0<1>:d     r43.5<0;0>:d      r4.0<1;0>:d       88:w
(W)     mov (1|M0)               r5.1<1>:d     r10.0<0;1,0>:d
        send.ugm (8|M0)          r14      r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mov (8|M0)               acc0.0<1>:d   r19.1<2;1,0>:uw
        shl (8|M0)               r31.0<1>:d    acc2.0<1;1,0>:d   16:w
(W)     shl (1|M0)               r20.1<1>:d    r6.5<0;1,0>:d     16:w               {$15.dst}
        mov (8|M0)               acc2.0<1>:d   r34.0<2;1,0>:uw                  {$12.dst}
(W)     mov (1|M0)               r13.2<1>:d    r5.2<0;1,0>:uw                   {I@5}
        shl (8|M0)               r7.0<1>:d     acc0.0<1;1,0>:d   16:w
        mad (8|M0)               acc0.0<1>:f   r26.0<1;0>:f      r31.0<1;0>:f      r20.1<0>:f       {Compacted,A@1}
        mov (8|M0)               r10.0<1>:d    r34.1<2;1,0>:uw
(W)     mov (1|M0)               r6.6<1>:d     r5.3<0;1,0>:uw
(W)     mov (1|M0)               r6.5<1>:d     r32.0<0;1,0>:d                   {$13.dst}
        shl (8|M0)               r11.0<1>:d    acc2.0<1;1,0>:d   16:w               {$10.src}
(W)     shl (1|M0)               r9.1<1>:d     r13.2<0;1,0>:d    16:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r7.0<1;0>:f       r13.1<0>:f       {Compacted}
(W)     mov (1|M0)               r7.0<1>:ud    r49.2<0;1,0>:d                   {F@1}
        sync.nop                             null                             {Compacted,$13.src}
        mov (8|M0)               r3.0<1>:d     r16.0<2;1,0>:uw                  {$14.dst}
(W)     send.ugm (1|M0)          r26      r7      null:0  a0.2        0x22100500           {ExBSO,A@2,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        shl (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r20.1<1>:d    r6.6<0;1,0>:d     16:w
(W)     mov (1|M0)               r18.1<1>:d    r6.10<0;1,0>:uw                  {$5.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r11.0<1;0>:f      r9.1<0>:f        {Compacted}
        add3 (8|M0)              r11.0<1>:d    r43.5<0;0>:d      r4.0<1;0>:d       92:w               {F@1}
        mov (8|M0)               acc2.0<1>:d   r16.1<2;1,0>:uw
        send.ugm (8|M0)          r31      r11     null:0  a0.0        0x22100500           {ExBSO,A@2,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               r13.3<1>:d    r6.11<0;1,0>:uw
(W)     mov (1|M0)               r13.1<1>:d    r5.0<0;1,0>:d
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     16:w               {Compacted}
(W)     shl (1|M0)               r13.2<1>:d    r18.1<0;1,0>:d    16:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r20.1<0>:f       {Compacted}
(W)     mov (1|M0)               r5.0<1>:ud    r45.1<0;1,0>:d
        sync.nop                             null                             {Compacted,$15.src}
        mov (8|M0)               r7.0<1>:d     r12.0<2;1,0>:uw                  {$0.dst}
(W)     send.ugm (1|M0)          r10      r5      null:0  a0.2        0x22100500           {ExBSO,A@1,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        shl (8|M0)               r2.0<1>:d     acc2.0<1;1,0>:d   16:w               {$14.src}
        add3 (8|M0)              r11.0<1>:d    r43.5<0;0>:d      r4.0<1;0>:d       96:w               {$5.src}
(W)     shl (1|M0)               r9.1<1>:d     r13.3<0;1,0>:d    16:w
(W)     mov (1|M0)               r9.2<1>:d     r13.2<0;1,0>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r3.0<1;0>:f       r13.2<0>:f       {Compacted}
        send.ugm (8|M0)          r30      r11     null:0  a0.0        0x22100500           {ExBSO,A@3,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               r6.5<1>:d     r13.3<0;1,0>:uw
(W)     mov (1|M0)               r10.1<1>:d    r9.0<0;1,0>:d                    {$0.dst}
        shl (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     16:w               {Compacted}
(W)     shl (1|M0)               r16.0<1>:d    r9.2<0;1,0>:d     16:w               {Compacted,I@4}
        mov (8|M0)               acc2.0<1>:d   r12.1<2;1,0>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r2.0<1;0>:f       r9.1<0>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:ud    r49.3<0;1,0>:d                   {F@1}
        mov (8|M0)               r34.0<1>:d    r15.0<2;1,0>:uw                  {$1.dst}
(W)     send.ugm (1|M0)          r5       r2      null:0  a0.2        0x22100500           {ExBSO,A@2,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        add3 (8|M0)              r11.0<1>:d    r43.5<0;0>:d      r4.0<1;0>:d       100:w               {$1.src}
(W)     shl (1|M0)               r20.1<1>:d    r6.5<0;1,0>:d     16:w
(W)     mov (1|M0)               r10.2<1>:d    r10.2<0;1,0>:uw
        shl (8|M0)               r3.0<1>:d     acc2.0<1;1,0>:d   16:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r7.0<1;0>:f       r16.0<0>:f       {Compacted}
        send.ugm (8|M0)          r16      r11     null:0  a0.0        0x22100500           {ExBSO,A@1,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               r5.1<1>:d     r13.0<0;1,0>:d                   {$0.dst}
(W)     mov (1|M0)               r12.1<1>:d    r10.3<0;1,0>:uw
        shl (8|M0)               r34.0<1>:d    r34.0<1;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r12.0<1>:d    r10.2<0;1,0>:d    16:w               {Compacted,I@5}
        mov (8|M0)               acc2.0<1>:d   r15.1<2;1,0>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r3.0<1;0>:f       r20.1<0>:f       {Compacted,I@6}
(W)     mov (1|M0)               r3.0<1>:ud    r49.4<0;1,0>:d                   {F@1}
        mov (8|M0)               r2.0<1>:d     r17.0<2;1,0>:uw                  {$2.dst}
(W)     send.ugm (1|M0)          r13      r3      null:0  a0.2        0x22100500           {ExBSO,A@2,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        add3 (8|M0)              r11.0<1>:d    r43.5<0;0>:d      r4.0<1;0>:d       104:w               {$2.src}
(W)     mov (1|M0)               r6.5<1>:d     r5.2<0;1,0>:uw
(W)     shl (1|M0)               r21.1<1>:d    r12.1<0;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r7.0<1>:d     acc2.0<1;1,0>:d   16:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r34.0<1;0>:f      r12.0<0>:f       {Compacted}
        send.ugm (8|M0)          r12      r11     null:0  a0.0        0x22100500           {ExBSO,A@1,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               r10.1<1>:d    r5.3<0;1,0>:uw
        mov (8|M0)               acc2.0<1>:d   r17.1<2;1,0>:uw
        shl (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     16:w               {Compacted}
(W)     shl (1|M0)               r13.1<1>:d    r6.5<0;1,0>:d     16:w               {$0.dst}
(W)     mov (1|M0)               r9.0<1>:f     r21.0<0;1,0>:f                   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r7.0<1;0>:f       r21.1<0>:f       {Compacted,I@5}
(W)     mov (1|M0)               r7.0<1>:ud    r49.5<0;1,0>:d                   {F@1}
        mov (8|M0)               r3.0<1>:d     r8.0<2;1,0>:uw                   {$11.dst}
(W)     send.ugm (1|M0)          r19      r7      null:0  a0.2        0x22100500           {ExBSO,A@2,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        add3 (8|M0)              r11.0<1>:d    r43.5<0;0>:d      r4.0<1;0>:d       108:w               {$11.src}
(W)     shl (1|M0)               r9.1<1>:d     r10.1<0;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r15.0<1>:d    acc2.0<1;1,0>:d   16:w
(W)     mov (1|M0)               r9.2<1>:d     r9.0<0;1,0>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r2.0<1;0>:f       r13.1<0>:f       {Compacted}
        send.ugm (8|M0)          r21      r11     null:0  a0.0        0x22100500           {ExBSO,A@4,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               r5.1<1>:d     r18.0<0;1,0>:d
(W)     mov (1|M0)               r6.5<1>:d     r9.1<0;1,0>:uw
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     16:w               {Compacted}
(W)     shl (1|M0)               r17.0<1>:d    r9.2<0;1,0>:d     16:w               {Compacted,I@4}
        mov (8|M0)               acc2.0<1>:d   r8.1<2;1,0>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r15.0<1;0>:f      r9.1<0>:f        {Compacted}
(W)     mov (1|M0)               r15.0<1>:ud   r49.6<0;1,0>:d                   {F@1}
        sync.nop                             null                             {Compacted,$0.src}
        mov (8|M0)               r7.0<1>:d     r22.0<2;1,0>:uw                  {$4.dst}
(W)     send.ugm (1|M0)          r18      r15     null:0  a0.2        0x22100500           {ExBSO,A@2,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
(W)     mov (1|M0)               r10.1<1>:d    r5.2<0;1,0>:uw
(W)     shl (1|M0)               r13.1<1>:d    r6.5<0;1,0>:d     16:w
        shl (8|M0)               r2.0<1>:d     acc2.0<1;1,0>:d   16:w
        add3 (8|M0)              r9.0<1>:d     r43.5<0;0>:d      r4.0<1;0>:d       112:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r3.0<1;0>:f       r17.0<0>:f       {Compacted}
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r11      r9      null:0  a0.0        0x22100500           {ExBSO,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               r10.2<1>:d    r20.0<0;1,0>:d
(W)     mov (1|M0)               r8.1<1>:d     r5.3<0;1,0>:uw
        shl (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     16:w               {Compacted}
(W)     shl (1|M0)               r8.0<1>:d     r10.1<0;1,0>:d    16:w               {Compacted}
        mov (8|M0)               acc2.0<1>:d   r22.1<2;1,0>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r2.0<1;0>:f       r13.1<0>:f       {Compacted}
(W)     mov (1|M0)               r2.0<1>:ud    r49.7<0;1,0>:d                   {F@1}
        mov (8|M0)               r15.0<1>:d    r23.0<2;1,0>:uw                  {$3.dst}
(W)     send.ugm (1|M0)          r20      r2      null:0  a0.2        0x22100500           {ExBSO,A@2,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
(W)     mov (1|M0)               r6.5<1>:d     r10.4<0;1,0>:uw
(W)     shl (1|M0)               r24.1<1>:d    r8.1<0;1,0>:d     16:w               {Compacted,$10.dst}
        shl (8|M0)               r3.0<1>:d     acc2.0<1;1,0>:d   16:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r7.0<1;0>:f       r8.0<0>:f        {Compacted}
        add3 (8|M0)              r8.0<1>:d     r43.5<0;0>:d      r4.0<1;0>:d       116:w               {F@1}
(W)     mov (1|M0)               r6.6<1>:d     r33.0<0;1,0>:d                   {$6.dst}
        send.ugm (8|M0)          r9       r8      null:0  a0.0        0x22100500           {ExBSO,A@2,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               r13.1<1>:d    r10.5<0;1,0>:uw
        shl (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r5.1<1>:d     r6.5<0;1,0>:d     16:w
        mov (8|M0)               acc2.0<1>:d   r23.1<2;1,0>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r3.0<1;0>:f       r24.1<0>:f       {Compacted}
(W)     mov (1|M0)               r3.0<1>:f     r51.0<0;1,0>:f                   {Compacted}
        mov (8|M0)               r2.0<1>:d     r25.0<2;1,0>:uw                  {$7.dst}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r17      r3      null:0  a0.2        0x22100500           {ExBSO,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mov (1|M0)               r18.1<1>:d    r6.12<0;1,0>:uw                  {I@6}
        add3 (8|M0)              r8.0<1>:d     r43.5<0;0>:d      r4.0<1;0>:d       120:w               {$10.src}
        sync.nop                             null                             {Compacted,$7.dst}
(W)     shl (1|M0)               r20.1<1>:d    r13.1<0;1,0>:d    16:w               {Compacted,I@7}
        shl (8|M0)               r7.0<1>:d     acc2.0<1;1,0>:d   16:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r15.0<1;0>:f      r5.1<0>:f        {Compacted,A@7}
        send.ugm (8|M0)          r23      r8      null:0  a0.0        0x22100500           {ExBSO,A@3,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               r10.1<1>:d    r6.13<0;1,0>:uw
(W)     mov (1|M0)               r6.5<1>:d     r27.0<0;1,0>:d                   {$8.dst}
        shl (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     16:w               {Compacted}
(W)     shl (1|M0)               r17.1<1>:d    r18.1<0;1,0>:d    16:w               {Compacted,$8.dst}
        mov (8|M0)               acc2.0<1>:d   r25.1<2;1,0>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r7.0<1;0>:f       r20.1<0>:f       {Compacted,I@6}
(W)     mov (1|M0)               r7.0<1>:ud    r51.1<0;1,0>:d                   {F@1}
        mov (8|M0)               r3.0<1>:d     r28.0<2;1,0>:uw                  {$9.dst}
(W)     send.ugm (1|M0)          r22      r7      null:0  a0.2        0x22100500           {ExBSO,A@2,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        add3 (8|M0)              r8.0<1>:d     r43.5<0;0>:d      r4.0<1;0>:d       124:w               {$7.src}
(W)     shl (1|M0)               r5.1<1>:d     r10.1<0;1,0>:d    16:w               {Compacted}
(W)     mov (1|M0)               r13.1<1>:d    r6.10<0;1,0>:uw
        shl (8|M0)               r15.0<1>:d    acc2.0<1;1,0>:d   16:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r2.0<1;0>:f       r17.1<0>:f       {Compacted}
        send.ugm (8|M0)          r25      r8      null:0  a0.0        0x22100500           {ExBSO,A@4,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               r18.1<1>:d    r6.11<0;1,0>:uw
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     16:w               {Compacted}
(W)     shl (1|M0)               r20.1<1>:d    r13.1<0;1,0>:d    16:w               {Compacted,I@4}
        mov (8|M0)               acc2.0<1>:d   r28.1<2;1,0>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r15.0<1;0>:f      r5.1<0>:f        {Compacted,I@5}
(W)     mov (1|M0)               r15.0<1>:ud   r45.2<0;1,0>:d                   {F@1}
(W)     mov (1|M0)               r13.2<1>:d    r24.0<0;1,0>:d
(W)     send.ugm (1|M0)          r24      r15     null:0  a0.2        0x22100500           {ExBSO,A@1,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        add3 (8|M0)              r8.0<1>:d     r43.5<0;0>:d      r4.0<1;0>:d       128:w               {$9.src}
(W)     shl (1|M0)               r17.1<1>:d    r18.1<0;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r2.0<1>:d     acc2.0<1;1,0>:d   16:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r3.0<1;0>:f       r20.1<0>:f       {Compacted}
        send.ugm (8|M0)          r27      r8      null:0  a0.0        0x22100500           {ExBSO,A@3,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mad (8|M0)               r32.0<1>:f    acc0.0<1;0>:f     r2.0<1;0>:f       r17.1<0>:f       {Compacted,I@1}
(W)     mov (1|M0)               r2.0<1>:ud    r51.2<0;1,0>:d                   {F@1}
        mov (8|M0)               acc2.0<1>:d   r29.0<2;1,0>:uw                  {$12.dst}
(W)     send.ugm (1|M0)          r33      r2      null:0  a0.2        0x22100500           {ExBSO,A@2,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
(W)     mov (1|M0)               r10.1<1>:d    r13.4<0;1,0>:uw
        add3 (8|M0)              r8.0<1>:d     r43.5<0;0>:d      r4.0<1;0>:d       132:w               {$13.src}
(W)     mov (1|M0)               r5.1<1>:d     r35.0<0;1,0>:d                   {$13.dst}
(W)     mov (1|M0)               r6.5<1>:d     r13.5<0;1,0>:uw
        mov (8|M0)               acc0.0<1>:d   r29.1<2;1,0>:uw
        send.ugm (8|M0)          r29      r8      null:0  a0.0        0x22100500           {ExBSO,A@1,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        shl (8|M0)               r7.0<1>:d     acc2.0<1;1,0>:d   16:w               {$8.src}
(W)     shl (1|M0)               r13.1<1>:d    r10.1<0;1,0>:d    16:w               {Compacted}
        mov (8|M0)               acc2.0<1>:d   r14.0<2;1,0>:uw                  {$14.dst}
(W)     mov (1|M0)               r18.1<1>:d    r5.2<0;1,0>:uw
(W)     shl (1|M0)               r20.1<1>:d    r6.5<0;1,0>:d     16:w
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   16:w
        mad (8|M0)               acc0.0<1>:f   r32.0<1;0>:f      r7.0<1;0>:f       r13.1<0>:f       {Compacted,A@1}
(W)     mov (1|M0)               r10.2<1>:d    r5.3<0;1,0>:uw
        shl (8|M0)               r15.0<1>:d    acc2.0<1;1,0>:d   16:w               {$12.src}
(W)     shl (1|M0)               r17.1<1>:d    r18.1<0;1,0>:d    16:w               {Compacted}
        mov (8|M0)               acc2.0<1>:d   r14.1<2;1,0>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r3.0<1;0>:f       r20.1<0>:f       {Compacted}
(W)     shl (1|M0)               r13.1<1>:d    r10.2<0;1,0>:d    16:w               {A@2}
        shl (8|M0)               r7.0<1>:d     acc2.0<1;1,0>:d   16:w
(W)     mov (1|M0)               r3.0<1>:ud    r51.3<0;1,0>:d                   {F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r15.0<1;0>:f      r17.1<0>:f       {Compacted,A@5}
(W)     mov (1|M0)               r10.1<1>:d    r26.0<0;1,0>:d                   {$15.dst}
(W)     send.ugm (1|M0)          r26      r3      null:0  a0.2        0x22100500           {ExBSO,A@1,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        add3 (8|M0)              r15.0<1>:d    r43.5<0;0>:d      r4.0<1;0>:d       136:w               {F@1}
        mad (8|M0)               r28.0<1>:f    acc0.0<1;0>:f     r7.0<1;0>:f       r13.1<0>:f       {Compacted}
(W)     mov (1|M0)               r7.0<1>:ud    r51.4<0;1,0>:d                   {F@1}
        send.ugm (8|M0)          r34      r15     null:0  a0.0        0x22100500           {ExBSO,A@2,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r32      r7      null:0  a0.2        0x22100500           {ExBSO,A@1,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        mov (8|M0)               acc2.0<1>:d   r31.0<2;1,0>:uw                  {$5.dst}
(W)     mov (1|M0)               r6.5<1>:d     r10.2<0;1,0>:uw
        mov (8|M0)               acc0.0<1>:d   r31.1<2;1,0>:uw
(W)     mov (1|M0)               r8.0<1>:f     r10.0<0;1,0>:f                   {Compacted,$15.src}
(W)     mov (1|M0)               r14.0<1>:d    r10.3<0;1,0>:uw
        shl (8|M0)               r2.0<1>:d     acc2.0<1;1,0>:d   16:w               {$14.src}
(W)     shl (1|M0)               r5.1<1>:d     r6.5<0;1,0>:d     16:w               {I@4}
        mov (8|M0)               acc2.0<1>:d   r30.0<2;1,0>:uw                  {$1.dst}
        shl (8|M0)               r35.0<1>:d    acc0.0<1;1,0>:d   16:w
(W)     mov (1|M0)               r8.2<1>:d     r8.0<0;1,0>:uw                   {F@1}
        add3 (8|M0)              r10.0<1>:d    r43.5<0;0>:d      r4.0<1;0>:d       140:w
(W)     shl (1|M0)               r8.1<1>:d     r14.0<0;1,0>:d    16:w               {Compacted,I@7}
        mad (8|M0)               acc0.0<1>:f   r28.0<1;0>:f      r2.0<1;0>:f       r5.1<0>:f        {Compacted,A@4}
        send.ugm (8|M0)          r14      r10     null:0  a0.0        0x22100500           {ExBSO,A@1,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               r6.6<1>:d     r8.1<0;1,0>:uw
(W)     mov (1|M0)               r6.5<1>:d     r5.0<0;1,0>:d
        shl (8|M0)               r3.0<1>:d     acc2.0<1;1,0>:d   16:w               {$5.src}
(W)     shl (1|M0)               r13.1<1>:d    r8.2<0;1,0>:d     16:w
        mov (8|M0)               acc2.0<1>:d   r30.1<2;1,0>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r35.0<1;0>:f      r8.1<0>:f        {Compacted}
(W)     mov (1|M0)               r5.0<1>:ud    r51.5<0;1,0>:d
        mov (8|M0)               r7.0<1>:d     r16.0<2;1,0>:uw                  {$2.dst}
(W)     send.ugm (1|M0)          r28      r5      null:0  a0.2        0x22100500           {ExBSO,A@2,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        add3 (8|M0)              r10.0<1>:d    r43.5<0;0>:d      r4.0<1;0>:d       144:w               {$11.src}
(W)     shl (1|M0)               r17.1<1>:d    r6.6<0;1,0>:d     16:w
(W)     mov (1|M0)               r17.2<1>:d    r6.10<0;1,0>:uw
        shl (8|M0)               r2.0<1>:d     acc2.0<1;1,0>:d   16:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r3.0<1;0>:f       r13.1<0>:f       {Compacted}
        send.ugm (8|M0)          r30      r10     null:0  a0.0        0x22100500           {ExBSO,A@4,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               r17.3<1>:d    r13.0<0;1,0>:d
(W)     mov (1|M0)               r8.1<1>:d     r6.11<0;1,0>:uw                  {F@2}
        shl (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     16:w               {Compacted}
(W)     shl (1|M0)               r8.0<1>:d     r17.2<0;1,0>:d    16:w               {Compacted,I@5}
        mov (8|M0)               acc2.0<1>:d   r16.1<2;1,0>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r2.0<1;0>:f       r17.1<0>:f       {Compacted,I@6}
(W)     mov (1|M0)               r2.0<1>:ud    r51.6<0;1,0>:d                   {F@1}
        mov (8|M0)               r35.0<1>:d    r12.0<2;1,0>:uw                  {$11.dst}
        sync.nop                             null                             {Compacted,$0.src}
(W)     send.ugm (1|M0)          r5       r2      null:0  a0.2        0x22100500           {ExBSO,A@2,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
(W)     mov (1|M0)               r18.1<1>:d    r17.6<0;1,0>:uw
(W)     shl (1|M0)               r20.1<1>:d    r8.1<0;1,0>:d     16:w               {Compacted}
        shl (8|M0)               r3.0<1>:d     acc2.0<1;1,0>:d   16:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r7.0<1;0>:f       r8.0<0>:f        {Compacted}
        add3 (8|M0)              r8.0<1>:d     r43.5<0;0>:d      r4.0<1;0>:d       148:w               {F@1}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mov (1|M0)               r5.1<1>:d     r19.0<0;1,0>:d                   {$0.dst}
        send.ugm (8|M0)          r10      r8      null:0  a0.0        0x22100500           {ExBSO,A@2,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               r6.5<1>:d     r17.7<0;1,0>:uw
        shl (8|M0)               r35.0<1>:d    r35.0<1;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r16.0<1>:d    r18.1<0;1,0>:d    16:w               {Compacted}
        mov (8|M0)               acc2.0<1>:d   r12.1<2;1,0>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r3.0<1;0>:f       r20.1<0>:f       {Compacted}
(W)     mov (1|M0)               r3.0<1>:ud    r51.7<0;1,0>:d                   {F@1}
        mov (8|M0)               r2.0<1>:d     r21.0<2;1,0>:uw                  {$4.dst}
(W)     send.ugm (1|M0)          r19      r3      null:0  a0.2        0x22100500           {ExBSO,A@2,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
(W)     mov (1|M0)               r22.1<1>:d    r5.2<0;1,0>:uw                   {$8.dst}
        add3 (8|M0)              r8.0<1>:d     r43.5<0;0>:d      r4.0<1;0>:d       152:w               {$6.src}
(W)     shl (1|M0)               r24.1<1>:d    r6.5<0;1,0>:d     16:w               {$12.dst}
        shl (8|M0)               r7.0<1>:d     acc2.0<1;1,0>:d   16:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r35.0<1;0>:f      r16.0<0>:f       {Compacted}
        send.ugm (8|M0)          r13      r8      null:0  a0.0        0x22100500           {ExBSO,A@3,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               r19.1<1>:d    r18.0<0;1,0>:d                   {$10.dst}
        mov (8|M0)               acc2.0<1>:d   r21.1<2;1,0>:uw
(W)     mov (1|M0)               r12.1<1>:d    r5.3<0;1,0>:uw
        shl (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     16:w               {Compacted}
(W)     shl (1|M0)               r12.0<1>:d    r22.1<0;1,0>:d    16:w               {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r7.0<1;0>:f       r24.1<0>:f       {Compacted,I@6}
(W)     mov (1|M0)               r7.0<1>:f     r52.0<0;1,0>:f                   {Compacted}
        mov (8|M0)               r3.0<1>:d     r11.0<2;1,0>:uw                  {$6.dst}
        sync.nop                             null                             {Compacted,F@1}
        sync.nop                             null                             {Compacted,$1.src}
(W)     send.ugm (1|M0)          r15      r7      null:0  a0.2        0x22100500           {ExBSO,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        add3 (8|M0)              r8.0<1>:d     r43.5<0;0>:d      r4.0<1;0>:d       156:w               {$8.src}
(W)     mov (1|M0)               r6.5<1>:d     r19.2<0;1,0>:uw                  {I@7}
        shl (8|M0)               r31.0<1>:d    acc2.0<1;1,0>:d   16:w
(W)     shl (1|M0)               r17.1<1>:d    r12.1<0;1,0>:d    16:w               {Compacted,I@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r2.0<1;0>:f       r12.0<0>:f       {Compacted,A@6}
        send.ugm (8|M0)          r12      r8      null:0  a0.0        0x22100500           {ExBSO,A@1,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               r6.6<1>:d     r20.0<0;1,0>:d
(W)     mov (1|M0)               r15.1<1>:d    r19.3<0;1,0>:uw                  {$12.dst}
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     16:w               {Compacted}
(W)     shl (1|M0)               r5.1<1>:d     r6.5<0;1,0>:d     16:w
        mov (8|M0)               acc2.0<1>:d   r11.1<2;1,0>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r31.0<1;0>:f      r17.1<0>:f       {Compacted}
(W)     mov (1|M0)               r16.0<1>:ud   r45.3<0;1,0>:d
        mov (8|M0)               r7.0<1>:d     r9.0<2;1,0>:uw                   {$10.dst}
(W)     send.ugm (1|M0)          r20      r16     null:0  a0.2        0x22100500           {ExBSO,A@2,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        add3 (8|M0)              r8.0<1>:d     r43.5<0;0>:d      r4.0<1;0>:d       160:w               {$7.src}
(W)     mov (1|M0)               r22.1<1>:d    r6.12<0;1,0>:uw
(W)     shl (1|M0)               r24.1<1>:d    r15.1<0;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r2.0<1>:d     acc2.0<1;1,0>:d   16:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r3.0<1;0>:f       r5.1<0>:f        {Compacted}
        send.ugm (8|M0)          r18      r8      null:0  a0.0        0x22100500           {ExBSO,A@4,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               r6.5<1>:d     r17.0<0;1,0>:d
(W)     mov (1|M0)               r11.0<1>:d    r6.13<0;1,0>:uw
        shl (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     16:w               {Compacted}
        sync.nop                             null                             {Compacted,$12.dst}
(W)     shl (1|M0)               r20.1<1>:d    r22.1<0;1,0>:d    16:w               {Compacted,I@6}
        mov (8|M0)               acc2.0<1>:d   r9.1<2;1,0>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r2.0<1;0>:f       r24.1<0>:f       {Compacted,I@6}
(W)     mov (1|M0)               r2.0<1>:ud    r52.1<0;1,0>:d                   {F@1}
        mov (8|M0)               r35.0<1>:d    r23.0<2;1,0>:uw                  {$7.dst}
(W)     send.ugm (1|M0)          r16      r2      null:0  a0.2        0x22100500           {ExBSO,A@2,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        add3 (8|M0)              r8.0<1>:d     r43.5<0;0>:d      r4.0<1;0>:d       164:w               {$10.src}
(W)     mov (1|M0)               r15.1<1>:d    r6.10<0;1,0>:uw
(W)     shl (1|M0)               r5.1<1>:d     r11.0<0;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r3.0<1>:d     acc2.0<1;1,0>:d   16:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r7.0<1;0>:f       r20.1<0>:f       {Compacted}
        send.ugm (8|M0)          r11      r8      null:0  a0.0        0x22100500           {ExBSO,A@2,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               r15.2<1>:d    r22.0<0;1,0>:d
(W)     mov (1|M0)               r9.1<1>:d     r6.11<0;1,0>:uw
        shl (8|M0)               r35.0<1>:d    r35.0<1;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r9.0<1>:d     r15.1<0;1,0>:d    16:w               {Compacted}
        mov (8|M0)               acc2.0<1>:d   r23.1<2;1,0>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r3.0<1;0>:f       r5.1<0>:f        {Compacted,I@6}
(W)     mov (1|M0)               r3.0<1>:ud    r52.2<0;1,0>:d                   {F@1}
        sync.nop                             null                             {Compacted,$12.src}
        mov (8|M0)               r2.0<1>:d     r25.0<2;1,0>:uw                  {$9.dst}
(W)     send.ugm (1|M0)          r22      r3      null:0  a0.2        0x22100500           {ExBSO,A@2,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        add3 (8|M0)              r8.0<1>:d     r43.5<0;0>:d      r4.0<1;0>:d       168:w               {$9.src}
(W)     mov (1|M0)               r16.2<1>:d    r15.4<0;1,0>:uw                  {$12.dst}
(W)     shl (1|M0)               r16.1<1>:d    r9.1<0;1,0>:d     16:w               {Compacted}
        shl (8|M0)               r7.0<1>:d     acc2.0<1;1,0>:d   16:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r35.0<1;0>:f      r9.0<0>:f        {Compacted}
        send.ugm (8|M0)          r9       r8      null:0  a0.0        0x22100500           {ExBSO,A@1,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               r6.6<1>:d     r24.0<0;1,0>:d
(W)     mov (1|M0)               r6.5<1>:d     r15.5<0;1,0>:uw
        mov (8|M0)               acc2.0<1>:d   r25.1<2;1,0>:uw
        shl (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     16:w               {Compacted}
(W)     shl (1|M0)               r5.1<1>:d     r16.2<0;1,0>:d    16:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r7.0<1;0>:f       r16.1<0>:f       {Compacted,I@6}
(W)     mov (1|M0)               r7.0<1>:ud    r52.3<0;1,0>:d                   {F@1}
        mov (8|M0)               r3.0<1>:d     r27.0<2;1,0>:uw                  {$13.dst}
(W)     send.ugm (1|M0)          r21      r7      null:0  a0.2        0x22100500           {ExBSO,A@2,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        add3 (8|M0)              r8.0<1>:d     r43.5<0;0>:d      r4.0<1;0>:d       172:w               {$12.src}
(W)     mov (1|M0)               r19.1<1>:d    r6.12<0;1,0>:uw
(W)     shl (1|M0)               r20.1<1>:d    r6.5<0;1,0>:d     16:w
        shl (8|M0)               r23.0<1>:d    acc2.0<1;1,0>:d   16:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r2.0<1;0>:f       r5.1<0>:f        {Compacted}
        send.ugm (8|M0)          r24      r8      null:0  a0.0        0x22100500           {ExBSO,A@4,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               r15.1<1>:d    r33.0<0;1,0>:d                   {$14.dst}
(W)     mov (1|M0)               r15.2<1>:d    r6.13<0;1,0>:uw
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     16:w               {Compacted}
(W)     shl (1|M0)               r16.1<1>:d    r19.1<0;1,0>:d    16:w               {Compacted,I@6}
        mov (8|M0)               acc2.0<1>:d   r27.1<2;1,0>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r23.0<1;0>:f      r20.1<0>:f       {Compacted,I@6}
(W)     mov (1|M0)               r17.0<1>:ud   r52.4<0;1,0>:d
        sync.nop                             null                             {Compacted,$14.src}
        mov (8|M0)               r7.0<1>:d     r29.0<2;1,0>:uw                  {$15.dst}
(W)     send.ugm (1|M0)          r23      r17     null:0  a0.2        0x22100500           {ExBSO,A@1,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        add3 (8|M0)              r8.0<1>:d     r43.5<0;0>:d      r4.0<1;0>:d       176:w               {$15.src}
(W)     mov (1|M0)               r21.1<1>:d    r15.2<0;1,0>:uw                  {$14.dst}
(W)     shl (1|M0)               r5.1<1>:d     r15.2<0;1,0>:d    16:w
        shl (8|M0)               r2.0<1>:d     acc2.0<1;1,0>:d   16:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r3.0<1;0>:f       r16.1<0>:f       {Compacted}
        send.ugm (8|M0)          r27      r8      null:0  a0.0        0x22100500           {ExBSO,A@4,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               r6.5<1>:d     r15.3<0;1,0>:uw
        shl (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     16:w               {Compacted}
(W)     shl (1|M0)               r20.1<1>:d    r21.1<0;1,0>:d    16:w               {Compacted,I@5}
        mov (8|M0)               acc2.0<1>:d   r29.1<2;1,0>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r2.0<1;0>:f       r5.1<0>:f        {Compacted,I@5}
(W)     mov (1|M0)               r2.0<1>:ud    r52.5<0;1,0>:d                   {F@1}
        add3 (8|M0)              r8.0<1>:d     r43.5<0;0>:d      r4.0<1;0>:d       180:w               {$14.src}
        sync.nop                             null                             {Compacted,$5.src}
(W)     send.ugm (1|M0)          r17      r2      null:0  a0.2        0x22100500           {ExBSO,A@2,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
(W)     shl (1|M0)               r16.1<1>:d    r6.5<0;1,0>:d     16:w
        shl (8|M0)               r3.0<1>:d     acc2.0<1;1,0>:d   16:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r7.0<1;0>:f       r20.1<0>:f       {Compacted}
        send.ugm (8|M0)          r25      r8      null:0  a0.0        0x22100500           {ExBSO,A@3,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mad (8|M0)               r33.0<1>:f    acc0.0<1;0>:f     r3.0<1;0>:f       r16.1<0>:f       {Compacted,I@1}
(W)     mov (1|M0)               r3.0<1>:ud    r52.6<0;1,0>:d                   {F@1}
(W)     mov (1|M0)               r19.1<1>:d    r26.0<0;1,0>:d                   {$5.dst}
(W)     send.ugm (1|M0)          r31      r3      null:0  a0.2        0x22100500           {ExBSO,A@2,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        add3 (8|M0)              r8.0<1>:d     r43.5<0;0>:d      r4.0<1;0>:d       184:w               {$2.src}
(W)     mov (1|M0)               r5.1<1>:d     r32.0<0;1,0>:d                   {$2.dst}
        send.ugm (8|M0)          r32      r8      null:0  a0.0        0x22100500           {ExBSO,A@1,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mov (8|M0)               acc2.0<1>:d   r34.0<2;1,0>:uw                  {$1.dst}
(W)     mov (1|M0)               r16.2<1>:d    r19.2<0;1,0>:uw
        mov (8|M0)               acc0.0<1>:d   r34.1<2;1,0>:uw
(W)     mov (1|M0)               r15.1<1>:d    r19.3<0;1,0>:uw
        shl (8|M0)               r26.0<1>:d    acc2.0<1;1,0>:d   16:w
        sync.nop                             null                             {Compacted,$1.dst}
(W)     shl (1|M0)               r17.1<1>:d    r16.2<0;1,0>:d    16:w               {I@4}
        shl (8|M0)               r7.0<1>:d     acc0.0<1;1,0>:d   16:w
(W)     shl (1|M0)               r20.1<1>:d    r15.1<0;1,0>:d    16:w               {Compacted,I@4}
        mad (8|M0)               acc0.0<1>:f   r33.0<1;0>:f      r26.0<1;0>:f      r17.1<0>:f       {Compacted,A@2}
        mov (8|M0)               acc2.0<1>:d   r14.0<2;1,0>:uw                  {$11.dst}
(W)     mov (1|M0)               r6.5<1>:d     r5.2<0;1,0>:uw
        mad (8|M0)               r36.0<1>:f    acc0.0<1;0>:f     r7.0<1;0>:f       r20.1<0>:f       {Compacted,I@3}
(W)     mov (1|M0)               r7.0<1>:ud    r52.7<0;1,0>:d                   {F@1}
(W)     mov (1|M0)               r6.6<1>:d     r28.0<0;1,0>:d                   {$0.dst}
(W)     send.ugm (1|M0)          r28      r7      null:0  a0.2        0x22100500           {ExBSO,A@1,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        add3 (8|M0)              r8.0<1>:d     r43.5<0;0>:d      r4.0<1;0>:d       188:w               {$0.src}
(W)     mov (1|M0)               r16.2<1>:d    r5.3<0;1,0>:uw
        mov (8|M0)               acc0.0<1>:d   r14.1<2;1,0>:uw
        shl (8|M0)               r2.0<1>:d     acc2.0<1;1,0>:d   16:w
(W)     shl (1|M0)               r16.1<1>:d    r6.5<0;1,0>:d     16:w
        send.ugm (8|M0)          r34      r8      null:0  a0.0        0x22100500           {ExBSO,A@5,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mov (8|M0)               acc2.0<1>:d   r30.0<2;1,0>:uw                  {$4.dst}
(W)     mov (1|M0)               r15.1<1>:d    r6.12<0;1,0>:uw
(W)     shl (1|M0)               r17.1<1>:d    r16.2<0;1,0>:d    16:w               {I@6}
        shl (8|M0)               r26.0<1>:d    acc0.0<1;1,0>:d   16:w
        mad (8|M0)               acc0.0<1>:f   r36.0<1;0>:f      r2.0<1;0>:f       r16.1<0>:f       {Compacted,A@1}
(W)     mov (1|M0)               r14.0<1>:d    r6.13<0;1,0>:uw
(W)     mov (1|M0)               r6.5<1>:d     r5.0<0;1,0>:d
        shl (8|M0)               r3.0<1>:d     acc2.0<1;1,0>:d   16:w               {$11.src}
(W)     shl (1|M0)               r20.1<1>:d    r15.1<0;1,0>:d    16:w               {Compacted}
        mov (8|M0)               acc2.0<1>:d   r30.1<2;1,0>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r26.0<1;0>:f      r17.1<0>:f       {Compacted}
        sync.nop                             null                             {Compacted,$1.src}
        mov (8|M0)               r7.0<1>:d     r10.0<2;1,0>:uw                  {$6.dst}
(W)     shl (1|M0)               r16.1<1>:d    r14.0<0;1,0>:d    16:w               {Compacted,A@2}
(W)     mov (1|M0)               r16.2<1>:d    r6.10<0;1,0>:uw                  {I@6}
        shl (8|M0)               r2.0<1>:d     acc2.0<1;1,0>:d   16:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r3.0<1;0>:f       r20.1<0>:f       {Compacted,A@6}
(W)     mov (1|M0)               r15.2<1>:d    r6.11<0;1,0>:uw
(W)     mov (1|M0)               r15.1<1>:d    r19.0<0;1,0>:d
        shl (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     16:w               {Compacted,I@6}
(W)     shl (1|M0)               r17.1<1>:d    r16.2<0;1,0>:d    16:w               {A@2}
        mov (8|M0)               acc2.0<1>:d   r10.1<2;1,0>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r2.0<1;0>:f       r16.1<0>:f       {Compacted,I@6}
(W)     mov (1|M0)               r5.0<1>:ud    r45.4<0;1,0>:d
        mov (8|M0)               r30.0<1>:d    r13.0<2;1,0>:uw                  {$8.dst}
(W)     mov (1|M0)               r29.0<1>:f    r53.0<0;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r20.1<1>:d    r15.2<0;1,0>:d    16:w               {A@3}
(W)     mov (1|M0)               r14.0<1>:d    r15.2<0;1,0>:uw                  {I@7}
        shl (8|M0)               r3.0<1>:d     acc2.0<1;1,0>:d   16:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r7.0<1;0>:f       r17.1<0>:f       {Compacted,A@7}
(W)     send.ugm (1|M0)          r26      r5      null:0  a0.2        0x22100500           {ExBSO,A@5,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        sync.nop                             null                             {Compacted,F@2}
        sync.nop                             null                             {Compacted,$6.src}
(W)     send.ugm (1|M0)          r5       r29     null:0  a0.2        0x22100500           {ExBSO,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
(W)     mov (1|M0)               r2.0<1>:f     r15.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r2.1<1>:d     r15.3<0;1,0>:uw
        shl (8|M0)               r30.0<1>:d    r30.0<1;1,0>:d    16:w               {Compacted,I@5}
        sync.nop                             null                             {Compacted,$8.dst}
(W)     shl (1|M0)               r5.1<1>:d     r14.0<0;1,0>:d    16:w               {Compacted,I@4}
        mov (8|M0)               acc2.0<1>:d   r13.1<2;1,0>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r3.0<1;0>:f       r20.1<0>:f       {Compacted,I@5}
        mov (8|M0)               r10.0<1>:d    r12.0<2;1,0>:uw                  {$7.dst}
(W)     mov (1|M0)               r6.5<1>:d     r2.0<0;1,0>:uw                   {F@2}
(W)     shl (1|M0)               r16.1<1>:d    r2.1<0;1,0>:d     16:w               {Compacted,I@6}
        shl (8|M0)               r7.0<1>:d     acc2.0<1;1,0>:d   16:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r30.0<1;0>:f      r5.1<0>:f        {Compacted,A@6}
        mov (8|M0)               acc2.0<1>:d   r12.1<2;1,0>:uw
(W)     mov (1|M0)               r3.0<1>:d     r2.1<0;1,0>:uw                   {F@2}
(W)     mov (1|M0)               r3.1<1>:d     r20.0<0;1,0>:d
        shl (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    16:w               {Compacted,I@7}
(W)     shl (1|M0)               r17.1<1>:d    r6.5<0;1,0>:d     16:w               {I@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r7.0<1;0>:f       r16.1<0>:f       {Compacted,I@6}
        mov (8|M0)               r15.0<1>:d    r18.0<2;1,0>:uw                  {$10.dst}
        shl (8|M0)               r14.0<1>:d    acc2.0<1;1,0>:d   16:w
(W)     shl (1|M0)               r5.1<1>:d     r3.0<0;1,0>:d     16:w               {Compacted,A@2}
(W)     mov (1|M0)               r13.0<1>:d    r3.2<0;1,0>:uw                   {I@6}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r17.1<0>:f       {Compacted,A@5}
        mov (8|M0)               acc2.0<1>:d   r18.1<2;1,0>:uw
(W)     mov (1|M0)               r2.0<1>:d     r3.3<0;1,0>:uw
(W)     mov (1|M0)               r7.0<1>:f     r16.0<0;1,0>:f                   {Compacted}
        shl (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    16:w               {Compacted,I@6}
(W)     shl (1|M0)               r21.1<1>:d    r13.0<0;1,0>:d    16:w               {Compacted,I@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r5.1<0>:f        {Compacted}
        sync.nop                             null                             {Compacted,$9.dst}
        mov (8|M0)               r10.0<1>:d    r11.0<2;1,0>:uw                  {F@3}
        shl (8|M0)               r19.0<1>:d    acc2.0<1;1,0>:d   16:w
(W)     shl (1|M0)               r17.1<1>:d    r2.0<0;1,0>:d     16:w               {Compacted,I@5}
(W)     mov (1|M0)               r6.5<1>:d     r7.0<0;1,0>:uw                   {F@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r15.0<1;0>:f      r21.1<0>:f       {Compacted,A@5}
(W)     mov (1|M0)               r6.6<1>:d     r22.0<0;1,0>:d                   {$13.dst}
        mov (8|M0)               acc2.0<1>:d   r11.1<2;1,0>:uw
(W)     mov (1|M0)               r8.0<1>:d     r7.1<0;1,0>:uw                   {$4.src}
        shl (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    16:w               {Compacted,I@7}
(W)     shl (1|M0)               r5.1<1>:d     r6.5<0;1,0>:d     16:w               {A@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r19.0<1;0>:f      r17.1<0>:f       {Compacted}
        sync.nop                             null                             {Compacted,$12.dst}
        mov (8|M0)               r15.0<1>:d    r9.0<2;1,0>:uw                   {F@2}
(W)     mov (1|M0)               r2.0<1>:d     r6.12<0;1,0>:uw                  {I@6}
        shl (8|M0)               r3.0<1>:d     acc2.0<1;1,0>:d   16:w
(W)     shl (1|M0)               r16.0<1>:d    r8.0<0;1,0>:d     16:w               {Compacted,I@6}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r5.1<0>:f        {Compacted,A@5}
(W)     mov (1|M0)               r2.1<1>:d     r21.0<0;1,0>:d
        mov (8|M0)               acc2.0<1>:d   r9.1<2;1,0>:uw
(W)     mov (1|M0)               r12.1<1>:d    r6.13<0;1,0>:uw
        shl (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    16:w               {Compacted,I@7}
(W)     shl (1|M0)               r12.0<1>:d    r2.0<0;1,0>:d     16:w               {Compacted,I@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r3.0<1;0>:f       r16.0<0>:f       {Compacted,A@6}
        sync.nop                             null                             {Compacted,$15.dst}
        mov (8|M0)               r10.0<1>:d    r24.0<2;1,0>:uw                  {F@2}
(W)     mov (1|M0)               r8.0<1>:d     r2.2<0;1,0>:uw                   {I@6}
        shl (8|M0)               r7.0<1>:d     acc2.0<1;1,0>:d   16:w
(W)     shl (1|M0)               r5.1<1>:d     r12.1<0;1,0>:d    16:w               {Compacted,I@6}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r15.0<1;0>:f      r12.0<0>:f       {Compacted,A@5}
(W)     mov (1|M0)               r8.1<1>:d     r23.0<0;1,0>:d                   {$5.dst}
        mov (8|M0)               acc2.0<1>:d   r24.1<2;1,0>:uw
(W)     mov (1|M0)               r3.0<1>:d     r2.3<0;1,0>:uw                   {F@2}
        shl (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    16:w               {Compacted,I@7}
(W)     shl (1|M0)               r13.0<1>:d    r8.0<0;1,0>:d     16:w               {Compacted,I@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r7.0<1;0>:f       r5.1<0>:f        {Compacted,A@6}
        sync.nop                             null                             {Compacted,$14.dst}
        mov (8|M0)               r15.0<1>:d    r27.0<2;1,0>:uw                  {F@2}
(W)     mov (1|M0)               r6.5<1>:d     r8.2<0;1,0>:uw                   {I@6}
        shl (8|M0)               r11.0<1>:d    acc2.0<1;1,0>:d   16:w
(W)     shl (1|M0)               r9.0<1>:d     r3.0<0;1,0>:d     16:w               {Compacted,I@6}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r13.0<0>:f       {Compacted,A@5}
(W)     mov (1|M0)               r6.6<1>:d     r17.0<0;1,0>:d
        mov (8|M0)               acc2.0<1>:d   r27.1<2;1,0>:uw
(W)     mov (1|M0)               r7.0<1>:d     r8.3<0;1,0>:uw                   {F@2}
        shl (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    16:w               {Compacted,I@7}
(W)     shl (1|M0)               r5.1<1>:d     r6.5<0;1,0>:d     16:w               {I@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r11.0<1;0>:f      r9.0<0>:f        {Compacted,A@6}
        sync.nop                             null                             {Compacted,$2.dst}
        mov (8|M0)               r10.0<1>:d    r25.0<2;1,0>:uw                  {F@2}
(W)     mov (1|M0)               r3.0<1>:d     r6.12<0;1,0>:uw                  {I@6}
        shl (8|M0)               r2.0<1>:d     acc2.0<1;1,0>:d   16:w
(W)     shl (1|M0)               r13.0<1>:d    r7.0<0;1,0>:d     16:w               {Compacted,I@6}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r15.0<1;0>:f      r5.1<0>:f        {Compacted,A@5}
(W)     mov (1|M0)               r3.1<1>:d     r31.0<0;1,0>:d                   {$11.dst}
(W)     mov (1|M0)               r9.1<1>:d     r6.13<0;1,0>:uw
        mov (8|M0)               acc2.0<1>:d   r25.1<2;1,0>:uw
        shl (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    16:w               {Compacted,I@7}
(W)     shl (1|M0)               r9.0<1>:d     r3.0<0;1,0>:d     16:w               {Compacted,A@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r2.0<1;0>:f       r13.0<0>:f       {Compacted,A@6}
        sync.nop                             null                             {Compacted,$0.dst}
        mov (8|M0)               r15.0<1>:d    r32.0<2;1,0>:uw                  {F@2}
(W)     mov (1|M0)               r7.0<1>:d     r3.2<0;1,0>:uw                   {I@6}
(W)     shl (1|M0)               r5.1<1>:d     r9.1<0;1,0>:d     16:w               {Compacted,I@6}
        shl (8|M0)               r11.0<1>:d    acc2.0<1;1,0>:d   16:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r9.0<0>:f        {Compacted,A@5}
        mov (8|M0)               acc2.0<1>:d   r32.1<2;1,0>:uw
(W)     mov (1|M0)               r2.0<1>:d     r3.3<0;1,0>:uw                   {F@2}
        shl (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    16:w               {Compacted,I@6}
(W)     shl (1|M0)               r12.0<1>:d    r7.0<0;1,0>:d     16:w               {Compacted,I@6}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r11.0<1;0>:f      r5.1<0>:f        {Compacted,I@5}
        shl (8|M0)               r18.0<1>:d    acc2.0<1;1,0>:d   16:w
(W)     shl (1|M0)               r17.0<1>:d    r2.0<0;1,0>:d     16:w               {Compacted,I@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r15.0<1;0>:f      r12.0<0>:f       {Compacted,A@3}
        add3 (8|M0)              r12.0<1>:d    r43.5<0;0>:d      r4.0<1;0>:d       192:w               {F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r18.0<1;0>:f      r17.0<0>:f       {Compacted,A@2}
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r13      r12     null:0  a0.0        0x22100500           {ExBSO,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               r7.1<1>:d     r28.0<0;1,0>:d                   {$1.dst}
        add3 (8|M0)              r15.0<1>:d    r43.5<0;0>:d      r4.0<1;0>:d       196:w
        mov (8|M0)               acc2.0<1>:d   r34.0<2;1,0>:uw                  {$4.dst}
        send.ugm (8|M0)          r17      r15     null:0  a0.0        0x22100500           {ExBSO,A@1,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               r7.0<1>:ud    r53.1<0;1,0>:d
(W)     mov (1|M0)               r6.5<1>:d     r7.2<0;1,0>:uw
(W)     send.ugm (1|M0)          r18      r7      null:0  a0.2        0x22100500           {ExBSO,A@2,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        add3 (8|M0)              r19.0<1>:d    r43.5<0;0>:d      r4.0<1;0>:d       200:w
        shl (8|M0)               r10.0<1>:d    acc2.0<1;1,0>:d   16:w
(W)     shl (1|M0)               r9.0<1>:d     r6.5<0;1,0>:d     16:w               {Compacted,I@3}
        mov (8|M0)               acc2.0<1>:d   r34.1<2;1,0>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r9.0<0>:f        {Compacted,A@2}
        send.ugm (8|M0)          r9       r19     null:0  a0.0        0x22100500           {ExBSO,A@1,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               r10.0<1>:ud   r53.2<0;1,0>:d
(W)     mov (1|M0)               r5.1<1>:d     r7.3<0;1,0>:uw
(W)     send.ugm (1|M0)          r14      r10     null:0  a0.2        0x22100500           {ExBSO,A@2,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
(W)     mov (1|M0)               r3.1<1>:d     r5.0<0;1,0>:d
        shl (8|M0)               r11.0<1>:d    acc2.0<1;1,0>:d   16:w
(W)     shl (1|M0)               r8.0<1>:d     r5.1<0;1,0>:d     16:w               {Compacted,I@3}
(W)     mov (1|M0)               r5.0<1>:ud    r53.3<0;1,0>:d
        mad (8|M0)               r2.0<1>:f     acc0.0<1;0>:f     r11.0<1;0>:f      r8.0<0>:f        {Compacted,A@2}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r16      r5      null:0  a0.2        0x22100500           {ExBSO,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        add3 (8|M0)              r8.0<1>:d     r43.5<0;0>:d      r4.0<1;0>:d       204:w               {F@1}
        add3 (8|M0)              r12.0<1>:d    r43.5<0;0>:d      r4.0<1;0>:d       208:w               {$8.src}
        send.ugm (8|M0)          r11      r8      null:0  a0.0        0x22100500           {ExBSO,A@2,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r20      r12     null:0  a0.0        0x22100500           {ExBSO,A@1,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               r15.0<1>:ud   r53.4<0;1,0>:d                   {$9.src}
        add3 (8|M0)              r7.0<1>:d     r43.5<0;0>:d      r4.0<1;0>:d       212:w               {$10.src}
(W)     send.ugm (1|M0)          r21      r15     null:0  a0.2        0x22100500           {ExBSO,A@2,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r22      r7      null:0  a0.0        0x22100500           {ExBSO,A@1,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               r19.0<1>:ud   r53.5<0;1,0>:d                   {$11.src}
        add3 (8|M0)              r10.0<1>:d    r43.5<0;0>:d      r4.0<1;0>:d       216:w               {$12.src}
(W)     send.ugm (1|M0)          r23      r19     null:0  a0.2        0x22100500           {ExBSO,A@2,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r24      r10     null:0  a0.0        0x22100500           {ExBSO,A@1,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               r8.0<1>:ud    r53.6<0;1,0>:d                   {$14.src}
(W)     mov (1|M0)               r3.0<1>:f     r26.0<0;1,0>:f                   {Compacted,$6.dst}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r25      r8      null:0  a0.2        0x22100500           {ExBSO,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        add3 (8|M0)              r26.0<1>:d    r43.5<0;0>:d      r4.0<1;0>:d       220:w               {F@1}
(W)     mov (1|M0)               r5.0<1>:ud    r45.5<0;1,0>:d                   {$13.src}
        send.ugm (8|M0)          r27      r26     null:0  a0.0        0x22100500           {ExBSO,A@2,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$15.src}
(W)     send.ugm (1|M0)          r12      r5      null:0  a0.2        0x22100500           {ExBSO,A@1,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        add3 (8|M0)              r15.0<1>:d    r43.5<0;0>:d      r4.0<1;0>:d       224:w               {$0.src}
(W)     mov (1|M0)               r7.0<1>:ud    r53.7<0;1,0>:d                   {$1.src}
        send.ugm (8|M0)          r28      r15     null:0  a0.0        0x22100500           {ExBSO,A@2,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r29      r7      null:0  a0.2        0x22100500           {ExBSO,A@1,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        add3 (8|M0)              r19.0<1>:d    r43.5<0;0>:d      r4.0<1;0>:d       228:w               {$2.src}
(W)     mov (1|M0)               r10.0<1>:f    r54.0<0;1,0>:f                   {Compacted,$5.src}
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r30      r19     null:0  a0.0        0x22100500           {ExBSO,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r31      r10     null:0  a0.2        0x22100500           {ExBSO,A@1,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        add3 (8|M0)              r8.0<1>:d     r43.5<0;0>:d      r4.0<1;0>:d       232:w               {$7.src}
(W)     mov (1|M0)               r5.0<1>:ud    r54.1<0;1,0>:d                   {$3.src}
        send.ugm (8|M0)          r32      r8      null:0  a0.0        0x22100500           {ExBSO,A@2,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r33      r5      null:0  a0.2        0x22100500           {ExBSO,A@1,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
(W)     mov (1|M0)               r3.2<1>:d     r3.0<0;1,0>:uw
        add3 (8|M0)              r15.0<1>:d    r43.5<0;0>:d      r4.0<1;0>:d       236:w               {$4.src}
        mov (8|M0)               acc2.0<1>:d   r13.0<2;1,0>:uw                  {$8.dst}
        send.ugm (8|M0)          r19      r15     null:0  a0.0        0x22100500           {ExBSO,A@2,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               r35.0<1>:ud   r54.2<0;1,0>:d
(W)     mov (1|M0)               r6.5<1>:d     r3.1<0;1,0>:uw
        mov (8|M0)               acc0.0<1>:d   r13.1<2;1,0>:uw
(W)     shl (1|M0)               r12.1<1>:d    r3.2<0;1,0>:d     16:w               {$3.dst}
        shl (8|M0)               r26.0<1>:d    acc2.0<1;1,0>:d   16:w               {$6.src}
        sync.nop                             null                             {Compacted,$12.src}
(W)     send.ugm (1|M0)          r5       r35     null:0  a0.2        0x22100500           {ExBSO,A@5,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
(W)     mov (1|M0)               r8.0<1>:d     r3.2<0;1,0>:uw                   {$11.src}
        mov (8|M0)               acc2.0<1>:d   r17.0<2;1,0>:uw                  {$9.dst}
        add3 (8|M0)              r15.0<1>:d    r43.5<0;0>:d      r4.0<1;0>:d       240:w               {$13.src}
        sync.nop                             null                             {Compacted,$13.dst}
(W)     shl (1|M0)               r16.1<1>:d    r6.5<0;1,0>:d     16:w               {I@7}
        shl (8|M0)               r7.0<1>:d     acc0.0<1;1,0>:d   16:w               {$8.src}
        mad (8|M0)               acc0.0<1>:f   r2.0<1;0>:f       r26.0<1;0>:f      r12.1<0>:f       {Compacted,A@1}
        send.ugm (8|M0)          r26      r15     null:0  a0.0        0x22100500           {ExBSO,A@1,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$14.dst}
(W)     mov (1|M0)               r5.1<1>:d     r18.0<0;1,0>:d                   {$10.dst}
(W)     mov (1|M0)               r13.1<1>:d    r3.3<0;1,0>:uw
(W)     shl (1|M0)               r13.0<1>:d    r8.0<0;1,0>:d     16:w               {Compacted}
        shl (8|M0)               r10.0<1>:d    acc2.0<1;1,0>:d   16:w               {$10.src}
        mov (8|M0)               acc2.0<1>:d   r17.1<2;1,0>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r7.0<1;0>:f       r16.1<0>:f       {Compacted}
(W)     mov (1|M0)               r7.0<1>:ud    r54.3<0;1,0>:d                   {F@1}
        mov (8|M0)               r18.0<1>:d    r9.0<2;1,0>:uw                   {$11.dst}
(W)     send.ugm (1|M0)          r8       r7      null:0  a0.2        0x22100500           {ExBSO,A@2,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
(W)     mov (1|M0)               r6.5<1>:d     r5.2<0;1,0>:uw
(W)     shl (1|M0)               r12.1<1>:d    r13.1<0;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r2.0<1>:d     acc2.0<1;1,0>:d   16:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r13.0<0>:f       {Compacted}
        add3 (8|M0)              r13.0<1>:d    r43.5<0;0>:d      r4.0<1;0>:d       244:w               {F@1}
(W)     mov (1|M0)               r8.2<1>:d     r5.3<0;1,0>:uw                   {$1.dst}
        send.ugm (8|M0)          r15      r13     null:0  a0.0        0x22100500           {ExBSO,A@2,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        shl (8|M0)               r18.0<1>:d    r18.0<1;1,0>:d    16:w               {Compacted}
(W)     shl (1|M0)               r8.1<1>:d     r6.5<0;1,0>:d     16:w
        mov (8|M0)               acc2.0<1>:d   r9.1<2;1,0>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r2.0<1;0>:f       r12.1<0>:f       {Compacted}
(W)     mov (1|M0)               r2.0<1>:ud    r54.4<0;1,0>:d                   {F@1}
(W)     mov (1|M0)               r6.6<1>:d     r14.0<0;1,0>:d                   {$12.dst}
(W)     send.ugm (1|M0)          r14      r2      null:0  a0.2        0x22100500           {ExBSO,A@1,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
(W)     shl (1|M0)               r16.1<1>:d    r8.2<0;1,0>:d     16:w
        add3 (8|M0)              r13.0<1>:d    r43.5<0;0>:d      r4.0<1;0>:d       248:w               {$0.src}
        shl (8|M0)               r10.0<1>:d    acc2.0<1;1,0>:d   16:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r18.0<1;0>:f      r8.1<0>:f        {Compacted}
        send.ugm (8|M0)          r18      r13     null:0  a0.0        0x22100500           {ExBSO,A@1,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               r9.0<1>:d     r6.13<0;1,0>:uw
        mad (8|M0)               r34.0<1>:f    acc0.0<1;0>:f     r10.0<1;0>:f      r16.1<0>:f       {Compacted,I@2}
(W)     mov (1|M0)               r10.0<1>:ud   r54.5<0;1,0>:d                   {F@1}
(W)     mov (1|M0)               r6.5<1>:d     r16.0<0;1,0>:d
(W)     send.ugm (1|M0)          r16      r10     null:0  a0.2        0x22100500           {ExBSO,A@1,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
(W)     shl (1|M0)               r8.1<1>:d     r9.0<0;1,0>:d     16:w               {Compacted}
        add3 (8|M0)              r9.0<1>:d     r43.5<0;0>:d      r4.0<1;0>:d       252:w
        mov (8|M0)               acc2.0<1>:d   r11.0<2;1,0>:uw
        send.ugm (8|M0)          r13      r9      null:0  a0.0        0x22100500           {ExBSO,A@2,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               r16.2<1>:d    r6.12<0;1,0>:uw                  {$7.dst}
        mov (8|M0)               acc0.0<1>:d   r11.1<2;1,0>:uw
        shl (8|M0)               r7.0<1>:d     acc2.0<1;1,0>:d   16:w
(W)     shl (1|M0)               r5.1<1>:d     r16.2<0;1,0>:d    16:w               {I@3}
        mov (8|M0)               acc2.0<1>:d   r20.0<2;1,0>:uw                  {$15.dst}
(W)     mov (1|M0)               r8.2<1>:d     r6.10<0;1,0>:uw
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   16:w
        mad (8|M0)               acc0.0<1>:f   r34.0<1;0>:f      r7.0<1;0>:f       r5.1<0>:f        {Compacted,A@1}
(W)     mov (1|M0)               r8.3<1>:d     r21.0<0;1,0>:d                   {$0.dst}
(W)     mov (1|M0)               r11.0<1>:d    r6.11<0;1,0>:uw
        shl (8|M0)               r2.0<1>:d     acc2.0<1;1,0>:d   16:w               {$2.src}
(W)     shl (1|M0)               r12.1<1>:d    r8.2<0;1,0>:d     16:w
        mov (8|M0)               acc2.0<1>:d   r20.1<2;1,0>:uw
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r3.0<1;0>:f       r8.1<0>:f        {Compacted}
        mov (8|M0)               r10.0<1>:d    r22.0<2;1,0>:uw                  {$1.dst}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mov (1|M0)               r14.1<1>:d    r8.6<0;1,0>:uw                   {I@6}
(W)     shl (1|M0)               r5.1<1>:d     r11.0<0;1,0>:d    16:w               {Compacted,A@2}
        shl (8|M0)               r7.0<1>:d     acc2.0<1;1,0>:d   16:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r2.0<1;0>:f       r12.1<0>:f       {Compacted,A@6}
        mov (8|M0)               acc2.0<1>:d   r22.1<2;1,0>:uw
(W)     mov (1|M0)               r3.0<1>:f     r23.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r3.1<1>:d     r8.7<0;1,0>:uw                   {F@3}
        shl (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    16:w               {Compacted,I@6}
(W)     shl (1|M0)               r8.1<1>:d     r14.1<0;1,0>:d    16:w               {Compacted,I@6}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r7.0<1;0>:f       r5.1<0>:f        {Compacted,I@5}
        mov (8|M0)               r11.0<1>:d    r24.0<2;1,0>:uw                  {$5.dst}
        shl (8|M0)               r35.0<1>:d    acc2.0<1;1,0>:d   16:w
(W)     mov (1|M0)               r2.0<1>:d     r3.0<0;1,0>:uw                   {F@2}
(W)     shl (1|M0)               r4.0<1>:d     r3.1<0;1,0>:d     16:w               {Compacted,I@6}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r8.1<0>:f        {Compacted,A@5}
(W)     mov (1|M0)               r2.1<1>:d     r25.0<0;1,0>:d                   {$7.dst}
(W)     mov (1|M0)               r6.5<1>:d     r3.1<0;1,0>:uw
        mov (8|M0)               acc2.0<1>:d   r24.1<2;1,0>:uw
        shl (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    16:w               {Compacted,I@7}
(W)     shl (1|M0)               r5.1<1>:d     r2.0<0;1,0>:d     16:w               {Compacted,A@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r35.0<1;0>:f      r4.0<0>:f        {Compacted,I@6}
        sync.nop                             null                             {Compacted,$6.dst}
        mov (8|M0)               r10.0<1>:d    r27.0<2;1,0>:uw                  {F@2}
(W)     mov (1|M0)               r8.2<1>:d     r2.2<0;1,0>:uw                   {I@6}
(W)     shl (1|M0)               r8.1<1>:d     r6.5<0;1,0>:d     16:w               {I@6}
        shl (8|M0)               r7.0<1>:d     acc2.0<1;1,0>:d   16:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r11.0<1;0>:f      r5.1<0>:f        {Compacted,A@5}
        mov (8|M0)               acc2.0<1>:d   r27.1<2;1,0>:uw
(W)     mov (1|M0)               r3.0<1>:f     r12.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r4.0<1>:d     r2.3<0;1,0>:uw                   {F@3}
        shl (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    16:w               {Compacted,I@6}
        sync.nop                             null                             {Compacted,$14.src}
(W)     shl (1|M0)               r9.0<1>:d     r8.2<0;1,0>:d     16:w               {Compacted,I@6}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r7.0<1;0>:f       r8.1<0>:f        {Compacted,I@5}
        sync.nop                             null                             {Compacted,$4.dst}
        mov (8|M0)               r11.0<1>:d    r28.0<2;1,0>:uw                  {F@3}
        shl (8|M0)               r23.0<1>:d    acc2.0<1;1,0>:d   16:w
(W)     mov (1|M0)               r3.1<1>:d     r3.0<0;1,0>:uw                   {F@2}
(W)     shl (1|M0)               r5.1<1>:d     r4.0<0;1,0>:d     16:w               {Compacted,I@6}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r9.0<0>:f        {Compacted,A@5}
(W)     mov (1|M0)               r3.2<1>:d     r29.0<0;1,0>:d                   {$8.dst}
(W)     mov (1|M0)               r2.0<1>:d     r3.1<0;1,0>:uw
        mov (8|M0)               acc2.0<1>:d   r28.1<2;1,0>:uw
        shl (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    16:w               {Compacted,I@7}
(W)     shl (1|M0)               r8.1<1>:d     r3.1<0;1,0>:d     16:w               {Compacted,A@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r23.0<1;0>:f      r5.1<0>:f        {Compacted,I@6}
        sync.nop                             null                             {Compacted,$9.dst}
        mov (8|M0)               r10.0<1>:d    r30.0<2;1,0>:uw                  {F@2}
(W)     mov (1|M0)               r4.0<1>:d     r3.4<0;1,0>:uw                   {I@6}
(W)     shl (1|M0)               r9.0<1>:d     r2.0<0;1,0>:d     16:w               {Compacted,I@6}
        shl (8|M0)               r7.0<1>:d     acc2.0<1;1,0>:d   16:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r11.0<1;0>:f      r8.1<0>:f        {Compacted,A@5}
(W)     mov (1|M0)               r4.1<1>:d     r31.0<0;1,0>:d                   {$10.dst}
        mov (8|M0)               acc2.0<1>:d   r30.1<2;1,0>:uw
(W)     mov (1|M0)               r6.5<1>:d     r3.5<0;1,0>:uw
        shl (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    16:w               {Compacted,I@7}
(W)     shl (1|M0)               r5.1<1>:d     r4.0<0;1,0>:d     16:w               {Compacted,A@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r7.0<1;0>:f       r9.0<0>:f        {Compacted,I@6}
        sync.nop                             null                             {Compacted,$11.dst}
        mov (8|M0)               r11.0<1>:d    r32.0<2;1,0>:uw                  {F@2}
(W)     mov (1|M0)               r2.0<1>:d     r4.2<0;1,0>:uw                   {I@6}
        shl (8|M0)               r22.0<1>:d    acc2.0<1;1,0>:d   16:w
(W)     shl (1|M0)               r8.1<1>:d     r6.5<0;1,0>:d     16:w               {I@6}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r5.1<0>:f        {Compacted,A@5}
(W)     mov (1|M0)               r2.1<1>:d     r33.0<0;1,0>:d                   {$12.dst}
        mov (8|M0)               acc2.0<1>:d   r32.1<2;1,0>:uw
(W)     mov (1|M0)               r7.0<1>:d     r4.3<0;1,0>:uw                   {F@2}
        shl (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    16:w               {Compacted,I@7}
(W)     shl (1|M0)               r9.0<1>:d     r2.0<0;1,0>:d     16:w               {Compacted,I@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r8.1<0>:f        {Compacted,A@6}
        mov (8|M0)               r10.0<1>:d    r19.0<2;1,0>:uw                  {F@2}
(W)     mov (1|M0)               r6.5<1>:d     r2.2<0;1,0>:uw                   {I@6}
        shl (8|M0)               r3.0<1>:d     acc2.0<1;1,0>:d   16:w
(W)     shl (1|M0)               r5.1<1>:d     r7.0<0;1,0>:d     16:w               {Compacted,I@6}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r11.0<1;0>:f      r9.0<0>:f        {Compacted,A@5}
(W)     mov (1|M0)               r6.6<1>:d     r5.0<0;1,0>:d
(W)     mov (1|M0)               r8.2<1>:d     r2.3<0;1,0>:uw
        mov (8|M0)               acc2.0<1>:d   r19.1<2;1,0>:uw
        shl (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    16:w               {Compacted,I@7}
(W)     shl (1|M0)               r8.1<1>:d     r6.5<0;1,0>:d     16:w               {A@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r3.0<1;0>:f       r5.1<0>:f        {Compacted,A@6}
        sync.nop                             null                             {Compacted,$15.dst}
        mov (8|M0)               r11.0<1>:d    r26.0<2;1,0>:uw                  {F@2}
(W)     mov (1|M0)               r7.0<1>:d     r6.12<0;1,0>:uw                  {I@6}
(W)     shl (1|M0)               r9.0<1>:d     r8.2<0;1,0>:d     16:w               {Compacted,I@6}
        shl (8|M0)               r22.0<1>:d    acc2.0<1;1,0>:d   16:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r8.1<0>:f        {Compacted,A@5}
(W)     mov (1|M0)               r7.1<1>:d     r8.0<0;1,0>:d
        mov (8|M0)               acc2.0<1>:d   r26.1<2;1,0>:uw
(W)     mov (1|M0)               r3.0<1>:d     r6.13<0;1,0>:uw                  {F@2}
        shl (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    16:w               {Compacted,I@7}
(W)     shl (1|M0)               r5.0<1>:d     r7.0<0;1,0>:d     16:w               {Compacted,I@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r9.0<0>:f        {Compacted,I@6}
        mov (8|M0)               r19.0<1>:d    r15.0<2;1,0>:uw                  {$0.dst}
(W)     mov (1|M0)               r10.0<1>:d    r7.2<0;1,0>:uw                   {A@2}
        shl (8|M0)               r2.0<1>:d     acc2.0<1;1,0>:d   16:w
(W)     shl (1|M0)               r16.1<1>:d    r3.0<0;1,0>:d     16:w               {Compacted,I@6}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r11.0<1;0>:f      r5.0<0>:f        {Compacted,A@5}
(W)     mov (1|M0)               r10.1<1>:d    r14.0<0;1,0>:d
(W)     mov (1|M0)               r4.1<1>:d     r7.3<0;1,0>:uw
        mov (8|M0)               acc2.0<1>:d   r15.1<2;1,0>:uw
        shl (8|M0)               r19.0<1>:d    r19.0<1;1,0>:d    16:w               {Compacted,I@7}
(W)     shl (1|M0)               r4.0<1>:d     r10.0<0;1,0>:d    16:w               {Compacted,I@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r2.0<1;0>:f       r16.1<0>:f       {Compacted,A@6}
        sync.nop                             null                             {Compacted,$5.dst}
        mov (8|M0)               r11.0<1>:d    r18.0<2;1,0>:uw                  {F@2}
(W)     mov (1|M0)               r3.0<1>:d     r10.2<0;1,0>:uw                  {I@6}
(W)     shl (1|M0)               r5.0<1>:d     r4.1<0;1,0>:d     16:w               {Compacted,I@6}
        shl (8|M0)               r22.0<1>:d    acc2.0<1;1,0>:d   16:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r19.0<1;0>:f      r4.0<0>:f        {Compacted,A@5}
(W)     mov (1|M0)               r3.1<1>:d     r16.0<0;1,0>:d
        mov (8|M0)               acc2.0<1>:d   r18.1<2;1,0>:uw
(W)     mov (1|M0)               r2.0<1>:d     r10.3<0;1,0>:uw                  {F@2}
        shl (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    16:w               {Compacted,I@7}
(W)     shl (1|M0)               r12.0<1>:d    r3.0<0;1,0>:d     16:w               {Compacted,I@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r5.0<0>:f        {Compacted,I@6}
        mov (8|M0)               r15.0<1>:d    r13.0<2;1,0>:uw                  {$14.dst}
(W)     mov (1|M0)               r4.0<1>:d     r3.2<0;1,0>:uw                   {A@2}
        shl (8|M0)               r7.0<1>:d     acc2.0<1;1,0>:d   16:w
(W)     shl (1|M0)               r8.0<1>:d     r2.0<0;1,0>:d     16:w               {Compacted,I@6}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r11.0<1;0>:f      r12.0<0>:f       {Compacted,A@5}
        mov (8|M0)               acc2.0<1>:d   r13.1<2;1,0>:uw
(W)     mov (1|M0)               r5.0<1>:d     r3.3<0;1,0>:uw                   {F@2}
        shl (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    16:w               {Compacted,I@6}
(W)     shl (1|M0)               r16.0<1>:d    r4.0<0;1,0>:d     16:w               {Compacted,I@6}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r7.0<1;0>:f       r8.0<0>:f        {Compacted,A@5}
        shl (8|M0)               r19.0<1>:d    acc2.0<1;1,0>:d   16:w
(W)     shl (1|M0)               r21.0<1>:d    r5.0<0;1,0>:d     16:w               {Compacted,I@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r15.0<1;0>:f      r16.0<0>:f       {Compacted,A@3}
        mad (8|M0)               r12.0<1>:f    acc0.0<1;0>:f     r19.0<1;0>:f      r21.0<0>:f       {Compacted,A@1}
L90600:
        sync.nop                             null                             {A@1}
        shr (8|M0)               r2.0<1>:ud    r12.0<1;1,0>:ud   16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     1:w               {Compacted,I@1}
        add3 (8|M0)              acc0.0<1>:d   acc0.0<1;0>:d     r12.0<1;0>:d      32767:w
        and (8|M0)               r10.0<1>:d    acc0.0<1;1,0>:d   -65536:d
        mul (8|M0)               r4.0<1>:f     r10.0<1;1,0>:f    0x3DB504F3:f               {I@1}
        shr (8|M0)               r11.0<1>:ud   r4.0<1;1,0>:ud    16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r11.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              acc0.0<1>:d   acc0.0<1;0>:d     r4.0<1;0>:d       32767:w
        and (8|M0)               r56.0<1>:d    acc0.0<1;1,0>:d   -65536:d
        sel (8|M0)    (ge)f0.0   r46.0<1>:f    r46.0<1;1,0>:f    r56.0<1;1,0>:f   {Compacted,I@1}
(f0.1)  goto (8|M0)                          L15520                  L15520
L15440:
        add (8|M0)               acc0.0<1>:d   r45.0<0;1,0>:d    r55.0<1;1,0>:d
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w
        send.ugm (8|M0)          null     r2      r56:1   a0.0        0x22000504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        goto (8|M0)                          L15520                  L15568
L15520:
        join (8|M0)                          L15568
L15536:
        shl (8|M0)               r2.0<1>:d     r55.0<1;1,0>:d    2:w               {Compacted,$4.src}
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     64:w               {Compacted,I@1}
        send.slm (8|M0)          null     r2      r56:1   0x0            0x02000504           {A@1,$3} // wr:1+1, rd:0; store.slm.d32.a32
L15568:
        join (8|M0)                          L15656
L15584:
        add (8|M0)               r57.0<1>:d    r55.0<1;1,0>:d    128:w               {Compacted}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r57.0<1;1,0>:ud   r43.0<0;1,0>:ud  {I@1}
(~f1.1) goto (8|M0)                          L15656                  L15656
L15624:
        mov (8|M0)               r55.0<1>:d    r57.0<1;1,0>:d
(W)     jmpi                                 L90500
L15656:
        join (8|M0)                          L15672
L15672:
        sync.allwr                           null                             // the key loop's gathers that no lane took
        sync.nop                             null                             {Compacted,$3.src}
(W)     mov (8|M0)               r2.0<1>:ud    0xFF800000:ud                              {$4.src}
        mov (8|M0)               r2.0<1>:f     r46.0<1;1,0>:f                   {Compacted,A@1}
        and (8|M0)    (eq)f1.0   null<1>:d     r50.0<1;1,0>:d    7:w
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r5.0<1>:ud    r4.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r7.0<1>:f     r4.0<1;1,0>:f     r5.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r54.7<1>:f    r7.0<0;1,0>:f     r7.1<0;1,0>:f    {F@1}
(~f1.0) goto (8|M0)                          L15856                  L15856
L15816:
        shr (8|M0)               r2.0<1>:ud    r50.0<1;1,0>:ud   1:w
        mov (8|M0)               r3.0<1>:f     r54.7<0;1,0>:f                   {Compacted,F@1}
        send.slm (8|M0)          null     r2      r3:1    0x0            0x02000504           {A@1,$1} // wr:1+1, rd:0; store.slm.d32.a32
L15856:
        join (8|M0)                          L15872
L15872:
        sync.nop                             null                             {Compacted,$1.src}
(W)     send.slm (1|M0)          r2       r42     null:0  0x0            0x0210001F           {$2} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r42.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$2.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$3} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
        cmp (8|M0)    (eq)f1.0   null<1>:w     r1.0<1;1,0>:w     0:w
(W)     mov (1|M0)               r69.12<1>:uw  f1.0<0;1,0>:uw                   {Compacted}
(~f1.0) goto (8|M0)                          L16368                  L16368
L16008:
L16368:
        join (8|M0)                          L16384
L16384:
// scores written to the global buffer are read back by the thread that wrote them: order them without a barrier
(W&~f0.1) send.ugm (1|M0)        r3       r42     null:0  0x0            0x0210001F           {$8} // fence.ugm.none.group
(W&~f0.1) mov (8|M0)             null<1>:ud    r3.0<1;1,0>:ud                   {$8.dst}
(~f0.0) goto (8|M0)                          L17720                  L17720
L16528:
// each thread takes the maximum of the sixteen thread maxima itself (sel skips NaN, the sign of a zero maximum does not matter)
(W)     mov (1|M0)               r2.0<1>:ud    0x0:uw                           {A@1}
(W)     mov (1|M0)               r58.1<1>:ud   0x3F000000:ud
(W)     send.slm (1|M0)          r8       r2      null:0  0x0            0x0220D500           {A@1,$10} // wr:1+0, rd:2; load.slm.d32x16t.a32
(W)     sel (8|M0)    (ge)f0.0   r8.0<1>:f     r8.0<1;1,0>:f     r9.0<1;1,0>:f    {$10.dst}
(W)     mov (4|M0)               r10.0<1>:ud   r8.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r8.0<1>:f     r8.0<1;1,0>:f     r10.0<1;1,0>:f   {I@1}
(W)     mov (2|M0)               r10.0<1>:ud   r8.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r8.0<1>:f     r8.0<1;1,0>:f     r10.0<1;1,0>:f   {I@1}
(W)     sel (1|M0)    (ge)f0.0   r58.0<1>:f    r8.0<0;1,0>:f     r8.1<0;1,0>:f    {F@1}
(W)     mov (1|M0)               r58.2<1>:ud   0x3E2AAAAB:ud
(W)     mov (1|M0)               r58.3<1>:f    0x3D2AAA7A:f
(W)     mov (1|M0)               r58.4<1>:f    8.333361e-03:f
(W)     mov (1|M0)               r60.0<1>:f    0x39502BDA:f
(W)     mov (1|M0)               r58.5<1>:f    0x3AB696C9:f
(W)     mov (1|M0)               r58.6<1>:f    0xB5BFBE8E:f
(W)     mov (1|M0)               r58.7<1>:f    0xBF317200:f
        mov (8|M0)               r59.0<1>:d    r50.0<1;1,0>:d
L16704:
(f0.1)  goto (8|M0)                          L16808                  L16808
L16720:
        add (8|M0)               acc0.0<1>:d   r45.0<0;1,0>:d    r59.0<1;1,0>:d   {I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$12.src}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        send.ugm (8|M0)          r61      r2      null:0  a0.0        0x22100500           {ExBSO,A@1,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        goto (8|M0)                          L16808                  L16872
L16808:
        join (8|M0)                          L16872
L16824:
        sync.allrd                           ($11,$12)
        shl (8|M0)               r2.0<1>:d     r59.0<1;1,0>:d    2:w               {Compacted,$13.src}
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     64:w               {Compacted,I@1}
        send.slm (8|M0)          r61      r2      null:0  0x0            0x02100500           {A@1,$13} // wr:1+0, rd:1; load.slm.d32.a32
L16872:
        join (8|M0)                          L17720
L16888:
        add (8|M0)               r62.0<1>:f    r61.0<1;1,0>:f    -r58.0<0;1,0>:f  {Compacted,$13.dst}
        cmp (8|M0)    (lt)f1.1   null<1>:f     r62.0<1;1,0>:f    -104.0:f               {F@1}
(~f1.1) goto (8|M0)                          L16960                  L16960
L16928:
        sync.nop                             null                             {Compacted,$12.src}
        mov (8|M0)               r63.0<1>:f    0.0:f                               {Compacted,$11.src}
        goto (8|M0)                          L16960                  L17456
L16960:
        join (8|M0)                          L17456
L16976:
        mul (8|M0)               acc0.0<1>:f   r62.0<1;1,0>:f    1.442695e+00:f
        rnde (8|M0)              r4.0<1>:f     acc0.0<1;1,0>:f                  {Compacted,$9.src}
        sync.nop                             null                             {Compacted,$12.src}
(W)     mov (1|M0)               r2.2<1>:w     124:w                               {$11.src}
        mad (8|M0)               acc0.0<1>:f   r62.0<1;0>:f      r4.0<1;0>:f       r58.7<0>:f       {Compacted,F@1}
        mov (8|M0)               r15.0<1>:d    r4.0<1;1,0>:f                    {Compacted,$6.src}
        mad (8|M0)               r3.0<1>:f     acc0.0<1;0>:f     r4.0<1;0>:f       r58.6<0>:f       {Compacted}
        cmp (8|M0)    (lt)f1.1   null<1>:d     r15.0<1;1,0>:d    -124:w               {I@1}
        mad (8|M0)               acc0.0<1>:f   r58.5<0;0>:f      r3.0<1;0>:f       r60.0<0>:f       {Compacted,F@1}
        cmp (8|M0)    (gt)f1.0   null<1>:d     r15.0<1;1,0>:d    127:w
        mad (8|M0)               acc0.0<1>:f   r58.4<0;0>:f      acc0.0<1;0>:f     r3.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:ud    0x1800000:ud
        mad (8|M0)               acc0.0<1>:f   r58.3<0;0>:f      acc0.0<1;0>:f     r3.0<1>:f        {Compacted}
(f1.1)  sel (8|M0)               r9.0<2>:b     r2.2<0;1,0>:w     0:w
        mad (8|M0)               acc0.0<1>:f   r58.2<0;0>:f      acc0.0<1;0>:f     r3.0<1>:f        {Compacted}
(~f1.0) sel (8|M0)               acc2.0<1>:d   r9.0<2;1,0>:ub    -127:w               {I@1}
        mul (8|M0)               r16.0<1>:f    r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted}
        add (8|M0)               r12.0<1>:d    acc2.0<1;1,0>:d   r15.0<1;1,0>:d
(f1.1)  sel (8|M0)               acc1.0<1>:f   r2.0<0;1,0>:f     1.0:f
        mad (8|M0)               acc0.0<1>:f   r58.1<0;0>:f      acc0.0<1;0>:f     r3.0<1>:f        {Compacted}
        cmp (8|M0)    (lt)f1.1   null<1>:d     r12.0<1;1,0>:d    -124:w               {A@1}
(~f1.0) sel (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   0x7F000000:f
        mad (8|M0)               acc0.0<1>:f   r3.0<1;0>:f       acc0.0<1;0>:f     r16.0<1>:f       {Compacted}
        cmp (8|M0)    (gt)f1.0   null<1>:d     r12.0<1;1,0>:d    127:w               {F@2}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
(f1.1)  sel (8|M0)               r7.0<2>:b     r2.2<0;1,0>:w     0:w
(f1.1)  sel (8|M0)               acc2.0<1>:f   r2.0<0;1,0>:f     1.0:f
(~f1.0) sel (8|M0)               r11.0<1>:d    r7.0<2;1,0>:ub    -127:w               {I@1}
(~f1.0) sel (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   0x7F000000:f
        add (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    r12.0<1;1,0>:d   {Compacted,I@1}
        shl (8|M0)               r10.0<1>:d    r11.0<1;1,0>:d    23:w               {Compacted,I@1}
        cmp (8|M0)    (lt)f1.0   null<1>:d     r11.0<1;1,0>:d    -124:w               {F@1}
        cmp (8|M0)    (gt)f1.1   null<1>:d     r11.0<1;1,0>:d    127:w
        add (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    1065353216:d               {I@3}
(~f1.0) sel (8|M0)               r9.0<1>:f     r10.0<1;1,0>:f    0x1800000:f               {I@1}
(f1.1)  mov (8|M0)               r9.0<1>:ud    0x7F000000:ud                              {F@1}
        mul (8|M0)               r9.0<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,I@1}
        mul (8|M0)               r9.0<1>:f     acc1.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               r63.0<1>:f    acc2.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,F@1}
L17456:
        join (8|M0)                          L17720
L17472:
(f0.1)  goto (8|M0)                          L17576                  L17576
L17488:
        add (8|M0)               acc0.0<1>:d   r45.0<0;1,0>:d    r59.0<1;1,0>:d
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$12.src}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        send.ugm (8|M0)          null     r2      r63:1   a0.0        0x22000504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        goto (8|M0)                          L17576                  L17632
L17576:
        join (8|M0)                          L17632
L17592:
        sync.nop                             null                             {Compacted,$12.src}
        shl (8|M0)               r2.0<1>:d     r59.0<1;1,0>:d    2:w               {Compacted,$11.src}
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     64:w               {Compacted,I@1}
        send.slm (8|M0)          null     r2      r63:1   0x0            0x02000504           {A@1,$12} // wr:1+1, rd:0; store.slm.d32.a32
L17632:
        join (8|M0)                          L17720
L17648:
        add (8|M0)               r64.0<1>:d    r59.0<1;1,0>:d    128:w               {Compacted}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r64.0<1;1,0>:ud   r43.0<0;1,0>:ud  {I@1}
(~f1.0) goto (8|M0)                          L17720                  L17720
L17688:
        mov (8|M0)               r59.0<1>:d    r64.0<1;1,0>:d
(W)     jmpi                                 L16704
L17720:
        join (8|M0)                          L17736
L17736:
        sync.allrd                           ($11,$12)
(W)     send.slm (1|M0)          r2       r42     null:0  0x0            0x0210001F           {$13} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$13.dst}
(W)     send.ugm (1|M0)          r3       r42     null:0  0x0            0x0210001F           {$14} // wr:1+0, rd:1; fence.ugm.none.group
(W)     mov (1|M0)               r4.2<1>:f     0.0:f                               {Compacted,$9.src}
(W)     mov (2|M0)               r4.10<1>:ub   r42.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r3.0<1;1,0>:ud                   {$14.dst}
(W)     send.gtwy (1|M0)         null     r4      null:0  0x0            0x02000004           {A@2,$15} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0x8:uw
(~f1.1) goto (8|M0)                          L18296                  L18296
L17904:
(f0.0)  goto (8|M0)                          L17944                  L17944
L17920:
        mov (8|M0)               r65.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L17944                  L18232
L17944:
        join (8|M0)                          L18232
L17960:
// The stripe sum (lane = stripe) by blocks of 32 weights, four blocks in flight, then the last <32 keys a step at a time.
// Only thread 0 is in this region; its fused partner runs along with its lanes off, so every jump condition is group-uniform
// and every load is sent without (W).
(W)     shr (1|M0)               r8.0<1>:ud    r43.0<0;1,0>:ud   5:w               {A@1}
(W)     mov (1|M0)               r8.1<1>:ud    0x0:ud
(W)     shl (1|M0)               r7.0<1>:ud    r45.0<0;1,0>:ud   2:w
        mov (8|M0)               r65.0<1>:f    0.0:f                                       {A@1}
(W&f0.1) jmpi                                L92500
// scores in the global buffer
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                     {A@1}
(W)     add (1|M0)               r9.0<1>:ud    r7.0<0;1,0>:ud    0x0:ud            {A@1}
(W)     add (1|M0)               r10.0<1>:ud   r7.0<0;1,0>:ud    128:uw            {I@2}
(W)     add (1|M0)               r11.0<1>:ud   r7.0<0;1,0>:ud    256:uw            {I@3}
(W)     add (1|M0)               r12.0<1>:ud   r7.0<0;1,0>:ud    384:uw            {I@4}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r8.0<0;1,0>:ud    0:uw              {A@1}
(f1.0)  send.ugm (1|M0)          r80      r9      null:0  a0.0        0x2240E500           {ExBSO,A@1,$0} // load.ugm.d32x32t.a32.bss[a0.0]
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r8.0<0;1,0>:ud    1:uw              {A@1}
(f1.0)  send.ugm (1|M0)          r84      r10     null:0  a0.0        0x2240E500           {ExBSO,A@1,$1}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r8.0<0;1,0>:ud    2:uw              {A@1}
(f1.0)  send.ugm (1|M0)          r88      r11     null:0  a0.0        0x2240E500           {ExBSO,A@1,$2}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r8.0<0;1,0>:ud    3:uw              {A@1}
(f1.0)  send.ugm (1|M0)          r92      r12     null:0  a0.0        0x2240E500           {ExBSO,A@1,$3}
L92000:
(W)     cmp (8|M0)    (ge)f1.0   null<1>:ud    r8.1<0;1,0>:ud    r8.0<0;1,0>:ud    {A@1}
(W&f1.0) jmpi                                L92400
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r65.0<1>:f    r65.0<1;1,0>:f    r80.0<1;1,0>:f    {A@1}
        add (8|M0)               r65.0<1>:f    r65.0<1;1,0>:f    r81.0<1;1,0>:f    {F@1}
        add (8|M0)               r65.0<1>:f    r65.0<1;1,0>:f    r82.0<1;1,0>:f    {F@1}
        add (8|M0)               r65.0<1>:f    r65.0<1;1,0>:f    r83.0<1;1,0>:f    {F@1}
(W)     add (1|M0)               r8.2<1>:ud    r8.1<0;1,0>:ud    4:uw              {A@1}
(W)     add (1|M0)               r9.0<1>:ud    r9.0<0;1,0>:ud    512:uw            {A@1}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r8.2<0;1,0>:ud    r8.0<0;1,0>:ud    {A@1}
(f1.0)  send.ugm (1|M0)          r80      r9      null:0  a0.0        0x2240E500           {ExBSO,A@1,$0}
(W)     add (1|M0)               r8.1<1>:ud    r8.1<0;1,0>:ud    1:uw              {A@1}
(W)     cmp (8|M0)    (ge)f1.0   null<1>:ud    r8.1<0;1,0>:ud    r8.0<0;1,0>:ud    {A@1}
(W&f1.0) jmpi                                L92400
        sync.nop                             null                             {$1.dst}
        add (8|M0)               r65.0<1>:f    r65.0<1;1,0>:f    r84.0<1;1,0>:f    {A@1}
        add (8|M0)               r65.0<1>:f    r65.0<1;1,0>:f    r85.0<1;1,0>:f    {F@1}
        add (8|M0)               r65.0<1>:f    r65.0<1;1,0>:f    r86.0<1;1,0>:f    {F@1}
        add (8|M0)               r65.0<1>:f    r65.0<1;1,0>:f    r87.0<1;1,0>:f    {F@1}
(W)     add (1|M0)               r8.2<1>:ud    r8.1<0;1,0>:ud    4:uw              {A@1}
(W)     add (1|M0)               r10.0<1>:ud   r10.0<0;1,0>:ud   512:uw            {A@1}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r8.2<0;1,0>:ud    r8.0<0;1,0>:ud    {A@1}
(f1.0)  send.ugm (1|M0)          r84      r10     null:0  a0.0        0x2240E500           {ExBSO,A@1,$1}
(W)     add (1|M0)               r8.1<1>:ud    r8.1<0;1,0>:ud    1:uw              {A@1}
(W)     cmp (8|M0)    (ge)f1.0   null<1>:ud    r8.1<0;1,0>:ud    r8.0<0;1,0>:ud    {A@1}
(W&f1.0) jmpi                                L92400
        sync.nop                             null                             {$2.dst}
        add (8|M0)               r65.0<1>:f    r65.0<1;1,0>:f    r88.0<1;1,0>:f    {A@1}
        add (8|M0)               r65.0<1>:f    r65.0<1;1,0>:f    r89.0<1;1,0>:f    {F@1}
        add (8|M0)               r65.0<1>:f    r65.0<1;1,0>:f    r90.0<1;1,0>:f    {F@1}
        add (8|M0)               r65.0<1>:f    r65.0<1;1,0>:f    r91.0<1;1,0>:f    {F@1}
(W)     add (1|M0)               r8.2<1>:ud    r8.1<0;1,0>:ud    4:uw              {A@1}
(W)     add (1|M0)               r11.0<1>:ud   r11.0<0;1,0>:ud   512:uw            {A@1}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r8.2<0;1,0>:ud    r8.0<0;1,0>:ud    {A@1}
(f1.0)  send.ugm (1|M0)          r88      r11     null:0  a0.0        0x2240E500           {ExBSO,A@1,$2}
(W)     add (1|M0)               r8.1<1>:ud    r8.1<0;1,0>:ud    1:uw              {A@1}
(W)     cmp (8|M0)    (ge)f1.0   null<1>:ud    r8.1<0;1,0>:ud    r8.0<0;1,0>:ud    {A@1}
(W&f1.0) jmpi                                L92400
        sync.nop                             null                             {$3.dst}
        add (8|M0)               r65.0<1>:f    r65.0<1;1,0>:f    r92.0<1;1,0>:f    {A@1}
        add (8|M0)               r65.0<1>:f    r65.0<1;1,0>:f    r93.0<1;1,0>:f    {F@1}
        add (8|M0)               r65.0<1>:f    r65.0<1;1,0>:f    r94.0<1;1,0>:f    {F@1}
        add (8|M0)               r65.0<1>:f    r65.0<1;1,0>:f    r95.0<1;1,0>:f    {F@1}
(W)     add (1|M0)               r8.2<1>:ud    r8.1<0;1,0>:ud    4:uw              {A@1}
(W)     add (1|M0)               r12.0<1>:ud   r12.0<0;1,0>:ud   512:uw            {A@1}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r8.2<0;1,0>:ud    r8.0<0;1,0>:ud    {A@1}
(f1.0)  send.ugm (1|M0)          r92      r12     null:0  a0.0        0x2240E500           {ExBSO,A@1,$3}
(W)     add (1|M0)               r8.1<1>:ud    r8.1<0;1,0>:ud    1:uw              {A@1}
(W)     jmpi                                 L92000
L92400:
// the last <32 keys of the global buffer
(W)     shl (1|M0)               r8.2<1>:ud    r8.0<0;1,0>:ud    5:w               {A@1}
        add (8|M0)               r66.0<1>:d    r50.0<1;1,0>:d    r8.2<0;1,0>:d     {A@1}
        mov (8|M0)               r96.0<1>:f    0.0:f
        mov (8|M0)               r97.0<1>:f    0.0:f
        mov (8|M0)               r98.0<1>:f    0.0:f
        mov (8|M0)               r99.0<1>:f    0.0:f
        add (8|M0)               r100.0<1>:d   r45.0<0;1,0>:d    r66.0<1;1,0>:d    {A@1}
        shl (8|M0)               r100.0<1>:d   r100.0<1;1,0>:d   2:w               {I@1}
        add (8|M0)               r101.0<1>:d   r100.0<1;1,0>:d   32:w              {I@1}
        add (8|M0)               r102.0<1>:d   r100.0<1;1,0>:d   64:w              {I@2}
        add (8|M0)               r103.0<1>:d   r100.0<1;1,0>:d   96:w              {I@3}
        cmp (8|M0)    (lt)f1.0   null<1>:d     r66.0<1;1,0>:d    r43.0<0;1,0>:d    {A@1}
(f1.0)  send.ugm (8|M0)          r96      r100    null:0  a0.0        0x22100500           {ExBSO,A@1,$4} // load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r66.0<1>:d    r66.0<1;1,0>:d    8:w               {A@1}
        cmp (8|M0)    (lt)f1.0   null<1>:d     r66.0<1;1,0>:d    r43.0<0;1,0>:d    {A@1}
(f1.0)  send.ugm (8|M0)          r97      r101    null:0  a0.0        0x22100500           {ExBSO,A@1,$5}
        add (8|M0)               r66.0<1>:d    r66.0<1;1,0>:d    8:w               {A@1}
        cmp (8|M0)    (lt)f1.0   null<1>:d     r66.0<1;1,0>:d    r43.0<0;1,0>:d    {A@1}
(f1.0)  send.ugm (8|M0)          r98      r102    null:0  a0.0        0x22100500           {ExBSO,A@1,$6}
        add (8|M0)               r66.0<1>:d    r66.0<1;1,0>:d    8:w               {A@1}
        cmp (8|M0)    (lt)f1.0   null<1>:d     r66.0<1;1,0>:d    r43.0<0;1,0>:d    {A@1}
(f1.0)  send.ugm (8|M0)          r99      r103    null:0  a0.0        0x22100500           {ExBSO,A@1,$7}
(W)     jmpi                                 L92900
L92500:
// scores in SLM (end <= 512): the same loop on 64 + 4k
(W)     mov (1|M0)               r9.0<1>:ud    0x40:uw                             {A@1}
(W)     mov (1|M0)               r10.0<1>:ud   0xc0:uw
(W)     mov (1|M0)               r11.0<1>:ud   0x140:uw
(W)     mov (1|M0)               r12.0<1>:ud   0x1c0:uw
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r8.0<0;1,0>:ud    0:uw              {A@1}
(f1.0)  send.slm (1|M0)          r80      r9      null:0  0x0            0x0240E500           {A@1,$0} // load.slm.d32x32t.a32
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r8.0<0;1,0>:ud    1:uw              {A@1}
(f1.0)  send.slm (1|M0)          r84      r10     null:0  0x0            0x0240E500           {A@1,$1}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r8.0<0;1,0>:ud    2:uw              {A@1}
(f1.0)  send.slm (1|M0)          r88      r11     null:0  0x0            0x0240E500           {A@1,$2}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r8.0<0;1,0>:ud    3:uw              {A@1}
(f1.0)  send.slm (1|M0)          r92      r12     null:0  0x0            0x0240E500           {A@1,$3}
L92600:
(W)     cmp (8|M0)    (ge)f1.0   null<1>:ud    r8.1<0;1,0>:ud    r8.0<0;1,0>:ud    {A@1}
(W&f1.0) jmpi                                L92800
        sync.nop                             null                             {$0.dst}
        add (8|M0)               r65.0<1>:f    r65.0<1;1,0>:f    r80.0<1;1,0>:f    {A@1}
        add (8|M0)               r65.0<1>:f    r65.0<1;1,0>:f    r81.0<1;1,0>:f    {F@1}
        add (8|M0)               r65.0<1>:f    r65.0<1;1,0>:f    r82.0<1;1,0>:f    {F@1}
        add (8|M0)               r65.0<1>:f    r65.0<1;1,0>:f    r83.0<1;1,0>:f    {F@1}
(W)     add (1|M0)               r8.2<1>:ud    r8.1<0;1,0>:ud    4:uw              {A@1}
(W)     add (1|M0)               r9.0<1>:ud    r9.0<0;1,0>:ud    512:uw            {A@1}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r8.2<0;1,0>:ud    r8.0<0;1,0>:ud    {A@1}
(f1.0)  send.slm (1|M0)          r80      r9      null:0  0x0            0x0240E500           {A@1,$0}
(W)     add (1|M0)               r8.1<1>:ud    r8.1<0;1,0>:ud    1:uw              {A@1}
(W)     cmp (8|M0)    (ge)f1.0   null<1>:ud    r8.1<0;1,0>:ud    r8.0<0;1,0>:ud    {A@1}
(W&f1.0) jmpi                                L92800
        sync.nop                             null                             {$1.dst}
        add (8|M0)               r65.0<1>:f    r65.0<1;1,0>:f    r84.0<1;1,0>:f    {A@1}
        add (8|M0)               r65.0<1>:f    r65.0<1;1,0>:f    r85.0<1;1,0>:f    {F@1}
        add (8|M0)               r65.0<1>:f    r65.0<1;1,0>:f    r86.0<1;1,0>:f    {F@1}
        add (8|M0)               r65.0<1>:f    r65.0<1;1,0>:f    r87.0<1;1,0>:f    {F@1}
(W)     add (1|M0)               r8.2<1>:ud    r8.1<0;1,0>:ud    4:uw              {A@1}
(W)     add (1|M0)               r10.0<1>:ud   r10.0<0;1,0>:ud   512:uw            {A@1}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r8.2<0;1,0>:ud    r8.0<0;1,0>:ud    {A@1}
(f1.0)  send.slm (1|M0)          r84      r10     null:0  0x0            0x0240E500           {A@1,$1}
(W)     add (1|M0)               r8.1<1>:ud    r8.1<0;1,0>:ud    1:uw              {A@1}
(W)     cmp (8|M0)    (ge)f1.0   null<1>:ud    r8.1<0;1,0>:ud    r8.0<0;1,0>:ud    {A@1}
(W&f1.0) jmpi                                L92800
        sync.nop                             null                             {$2.dst}
        add (8|M0)               r65.0<1>:f    r65.0<1;1,0>:f    r88.0<1;1,0>:f    {A@1}
        add (8|M0)               r65.0<1>:f    r65.0<1;1,0>:f    r89.0<1;1,0>:f    {F@1}
        add (8|M0)               r65.0<1>:f    r65.0<1;1,0>:f    r90.0<1;1,0>:f    {F@1}
        add (8|M0)               r65.0<1>:f    r65.0<1;1,0>:f    r91.0<1;1,0>:f    {F@1}
(W)     add (1|M0)               r8.2<1>:ud    r8.1<0;1,0>:ud    4:uw              {A@1}
(W)     add (1|M0)               r11.0<1>:ud   r11.0<0;1,0>:ud   512:uw            {A@1}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r8.2<0;1,0>:ud    r8.0<0;1,0>:ud    {A@1}
(f1.0)  send.slm (1|M0)          r88      r11     null:0  0x0            0x0240E500           {A@1,$2}
(W)     add (1|M0)               r8.1<1>:ud    r8.1<0;1,0>:ud    1:uw              {A@1}
(W)     cmp (8|M0)    (ge)f1.0   null<1>:ud    r8.1<0;1,0>:ud    r8.0<0;1,0>:ud    {A@1}
(W&f1.0) jmpi                                L92800
        sync.nop                             null                             {$3.dst}
        add (8|M0)               r65.0<1>:f    r65.0<1;1,0>:f    r92.0<1;1,0>:f    {A@1}
        add (8|M0)               r65.0<1>:f    r65.0<1;1,0>:f    r93.0<1;1,0>:f    {F@1}
        add (8|M0)               r65.0<1>:f    r65.0<1;1,0>:f    r94.0<1;1,0>:f    {F@1}
        add (8|M0)               r65.0<1>:f    r65.0<1;1,0>:f    r95.0<1;1,0>:f    {F@1}
(W)     add (1|M0)               r8.2<1>:ud    r8.1<0;1,0>:ud    4:uw              {A@1}
(W)     add (1|M0)               r12.0<1>:ud   r12.0<0;1,0>:ud   512:uw            {A@1}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r8.2<0;1,0>:ud    r8.0<0;1,0>:ud    {A@1}
(f1.0)  send.slm (1|M0)          r92      r12     null:0  0x0            0x0240E500           {A@1,$3}
(W)     add (1|M0)               r8.1<1>:ud    r8.1<0;1,0>:ud    1:uw              {A@1}
(W)     jmpi                                 L92600
L92800:
// the last <32 keys in SLM
(W)     shl (1|M0)               r8.2<1>:ud    r8.0<0;1,0>:ud    5:w               {A@1}
        add (8|M0)               r66.0<1>:d    r50.0<1;1,0>:d    r8.2<0;1,0>:d     {A@1}
        mov (8|M0)               r96.0<1>:f    0.0:f
        mov (8|M0)               r97.0<1>:f    0.0:f
        mov (8|M0)               r98.0<1>:f    0.0:f
        mov (8|M0)               r99.0<1>:f    0.0:f
        shl (8|M0)               r100.0<1>:d   r66.0<1;1,0>:d    2:w               {A@1}
        add (8|M0)               r100.0<1>:d   r100.0<1;1,0>:d   64:w              {I@1}
        add (8|M0)               r101.0<1>:d   r100.0<1;1,0>:d   32:w              {I@1}
        add (8|M0)               r102.0<1>:d   r100.0<1;1,0>:d   64:w              {I@2}
        add (8|M0)               r103.0<1>:d   r100.0<1;1,0>:d   96:w              {I@3}
        cmp (8|M0)    (lt)f1.0   null<1>:d     r66.0<1;1,0>:d    r43.0<0;1,0>:d    {A@1}
(f1.0)  send.slm (8|M0)          r96      r100    null:0  0x0            0x02100500           {A@1,$4} // load.slm.d32.a32
        add (8|M0)               r66.0<1>:d    r66.0<1;1,0>:d    8:w               {A@1}
        cmp (8|M0)    (lt)f1.0   null<1>:d     r66.0<1;1,0>:d    r43.0<0;1,0>:d    {A@1}
(f1.0)  send.slm (8|M0)          r97      r101    null:0  0x0            0x02100500           {A@1,$5}
        add (8|M0)               r66.0<1>:d    r66.0<1;1,0>:d    8:w               {A@1}
        cmp (8|M0)    (lt)f1.0   null<1>:d     r66.0<1;1,0>:d    r43.0<0;1,0>:d    {A@1}
(f1.0)  send.slm (8|M0)          r98      r102    null:0  0x0            0x02100500           {A@1,$6}
        add (8|M0)               r66.0<1>:d    r66.0<1;1,0>:d    8:w               {A@1}
        cmp (8|M0)    (lt)f1.0   null<1>:d     r66.0<1;1,0>:d    r43.0<0;1,0>:d    {A@1}
(f1.0)  send.slm (8|M0)          r99      r103    null:0  0x0            0x02100500           {A@1,$7}
L92900:
        sync.nop                             null                             {$4.dst}
        add (8|M0)               r65.0<1>:f    r65.0<1;1,0>:f    r96.0<1;1,0>:f    {A@1}
        sync.nop                             null                             {$5.dst}
        add (8|M0)               r65.0<1>:f    r65.0<1;1,0>:f    r97.0<1;1,0>:f    {F@1}
        sync.nop                             null                             {$6.dst}
        add (8|M0)               r65.0<1>:f    r65.0<1;1,0>:f    r98.0<1;1,0>:f    {F@1}
        sync.nop                             null                             {$7.dst}
        add (8|M0)               r65.0<1>:f    r65.0<1;1,0>:f    r99.0<1;1,0>:f    {F@1}
(W)     jmpi                                 L18232
L17960_old:
        mov (8|M0)               r66.0<1>:d    r50.0<1;1,0>:d
        mov (8|M0)               r65.0<1>:f    0.0:f                               {Compacted}
L17984:
(f0.1)  goto (8|M0)                          L18080                  L18080
L18000:
        add (8|M0)               acc0.0<1>:d   r45.0<0;1,0>:d    r66.0<1;1,0>:d   {I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w
        send.ugm (8|M0)          r67      r2      null:0  a0.0        0x22100500           {ExBSO,A@1,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        goto (8|M0)                          L18080                  L18128
L18080:
        join (8|M0)                          L18128
L18096:
        shl (8|M0)               r2.0<1>:d     r66.0<1;1,0>:d    2:w               {Compacted,$0.src}
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     64:w               {Compacted,I@1}
        send.slm (8|M0)          r67      r2      null:0  0x0            0x02100500           {A@1,$0} // wr:1+0, rd:1; load.slm.d32.a32
L18128:
        join (8|M0)                          L18232
L18144:
        add (8|M0)               r68.0<1>:d    r66.0<1;1,0>:d    8:w               {Compacted}
        sync.nop                             null                             {Compacted,$0.dst}
        add (8|M0)               r65.0<1>:f    r65.0<1;1,0>:f    r67.0<1;1,0>:f   {Compacted,F@1}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r68.0<1;1,0>:ud   r43.0<0;1,0>:ud  {I@1}
(~f1.0) goto (8|M0)                          L18232                  L18232
L18200:
        mov (8|M0)               r66.0<1>:d    r68.0<1;1,0>:d
(W)     jmpi                                 L17984
L18232:
        join (8|M0)                          L18296
L18248:
L18296:
        join (8|M0)                          L18312
L18312:
        sync.nop                             null                             {Compacted,$0.dst}
(W)     mov (1|M0)               f1.0<1>:uw    r69.12<0;1,0>:uw                 {A@1}
(~f1.0) goto (8|M0)                          L20440                  L20440
L18440:
// thread 0 holds the eight stripe sums in r65 itself: no store, barrier and reload
(W)     mov (8|M0)               r3.0<1>:ud    r65.0<1;1,0>:ud                  {A@1}
(W)     mov (1|M0)               r60.2<1>:f    1.0:f                               {Compacted}
        sync.nop                             null                             {$15.src}
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
        sync.nop                             null                             {Compacted,$6.src}
(W)     add (4|M0)               r7.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r5.0<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r5.1<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f
(W)     add (1|M0)               r71.5<1>:f    r5.0<0;1,0>:f     r5.1<0;1,0>:f    {F@1}
(W)     shr (1|M0)               r6.5<1>:ud    r71.5<0;1,0>:ud   23:w               {F@1}
(W)     and (1|M0)               r60.1<1>:d    r6.5<0;1,0>:d     255:w               {I@1}
(W)     add (1|M0)               r8.0<1>:d     r60.1<0;1,0>:d    -191:w               {Compacted,I@1}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r8.0<0;1,0>:ud    0xFFFFFF81:ud              {I@1}
(f1.1)  goto (8|M0)                          L18752                  L18752
L18648:
(W)     math.inv (1|M0)          r2.0<1>:f     r71.5<0;1,0>:f                   {$4}
(W)     mad (1|M0)               r4.0<1>:f     r60.2<0;0>:f      r2.0<0;0>:f       -r71.5<0>:f      {$4.dst}
(W)     mad (1|M0)               r2.1<1>:f     r2.0<0;0>:f       r2.0<0;0>:f       r4.0<0>:f        {F@1}
(W)     mad (1|M0)               r5.0<1>:f     r2.0<0;0>:f       r2.1<0;0>:f       r4.0<0>:f        {Compacted,F@1}
(W)     mad (1|M0)               r5.1<1>:f     r60.2<0;0>:f      r5.0<0;0>:f       -r71.5<0>:f      {F@1}
(W)     mad (1|M0)               r69.0<1>:f    r5.0<0;0>:f       r2.1<0;0>:f       r5.1<0>:f        {F@1}
        goto (8|M0)                          L18752                  L20392
L18752:
        join (8|M0)                          L20392
L18768:
(W)     add (1|M0)               r2.0<1>:d     r60.1<0;1,0>:d    -255:w               {Compacted}
(W)     mov (1|M0)               r60.4<1>:f    -0.0:f                               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r2.0<0;1,0>:ud    0xFFFFFF02:ud              {I@1}
(f1.0)  goto (8|M0)                          L18880                  L18880
L18816:
(W)     mov (1|M0)               r2.0<1>:f     (abs)r71.5<0;1,0>:f              {Compacted,I@2}
(W)     mov (1|M0)               r60.6<1>:d    r71.5<0;1,0>:d
(W)     add (1|M0)               r3.0<1>:d     -r2.0<0;1,0>:d    1065353216:d               {F@1}
(W)     asr (1|M0)               r60.5<1>:d    r3.0<0;1,0>:d     23:w               {Compacted,I@1}
        goto (8|M0)                          L18880                  L19304
L18880:
        join (8|M0)                          L19304
L18896:
(W)     mov (1|M0)               r71.4<1>:f    (abs)r71.5<0;1,0>:f
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r71.4<0;1,0>:ud   0x7F800000:ud              {F@1}
(f1.1)  goto (8|M0)                          L19304                  L20360
L18944:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r60.1<0;1,0>:d    255:w
(f1.0)  goto (8|M0)                          L19304                  L20312
L18976:
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r71.4<0;1,0>:d    0:w
(f1.1)  goto (8|M0)                          L19304                  L20240
L19008:
(W)     and (1|M0)               r2.0<1>:d     r71.5<0;1,0>:d    2139095040:d
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r2.0<0;1,0>:d     0:w               {I@1}
(f1.0)  goto (8|M0)                          L19104                  L19104
L19056:
(W)     mov (2|M0)               r69.4<1>:f    r71.4<1;1,0>:f
(W)     mov (1|M0)               r60.28<2>:b   0:w
        goto (8|M0)                          L19104                  L19232
L19104:
        join (8|M0)                          L19232
L19120:
(W)     mul (1|M0)               r71.5<1>:f    r71.5<0;1,0>:f    0x4F800000:f
(W)     mov (1|M0)               r60.28<2>:b   32:w
(W)     shr (1|M0)               r2.0<1>:ud    r71.5<0;1,0>:ud   23:w               {F@1}
(W)     mov (1|M0)               r71.4<1>:f    (abs)r71.5<0;1,0>:f
(W)     and (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     255:w               {Compacted,I@1}
(W)     mov (1|M0)               r69.5<1>:f    r71.5<0;1,0>:f
(W)     mov (1|M0)               r69.4<1>:f    r71.4<0;1,0>:f                   {F@2}
(W)     add (1|M0)               r60.1<1>:d    r3.0<0;1,0>:d     -32:w               {Compacted,I@1}
L19232:
        join (8|M0)                          L19304
L19248:
(W)     add (1|M0)               r2.0<1>:d     -r69.4<0;1,0>:d   1065353216:d               {F@1}
(W)     mov (1|M0)               r60.6<1>:d    r69.5<0;1,0>:d
(W)     asr (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     23:w               {Compacted,I@2}
(W)     add (1|M0)               r60.5<1>:d    r60.28<0;1,0>:ub  r3.0<0;1,0>:d    {I@1}
L19304:
        join (8|M0)                          L20240
L19320:
(W)     mov (1|M0)               r2.0<1>:f     0x807FFFFF:f
(W)     mov (1|M0)               r4.0<1>:d     1065353216:d
(W)     add (1|M0)               r3.0<1>:d     r60.5<0;1,0>:d    126:w               {Compacted,I@3}
(W)     bfn.0xF8 (1|M0)          r5.0<1>:ud    r60.6<0;0>:ud     r2.0<0;0>:d       r4.0<0>:d        {A@1} // s0&s1|s2
(W)     add (1|M0)               r3.1<1>:d     -r60.5<0;1,0>:d   -152:w
        sync.nop                             null                             {Compacted,I@2}
(W)     math.inv (1|M0)          r3.2<1>:f     r5.0<0;1,0>:f                    {$5}
        sync.nop                             null                             {Compacted,$5.dst}
(W)     and (1|M0)               r6.5<1>:d     r3.0<0;1,0>:d     r3.1<0;1,0>:d    {I@1}
(W)     mad (1|M0)               r5.1<1>:f     r60.2<0;0>:f      r3.2<0;0>:f       -r5.0<0>:f
(W)     cmp (8|M0)    (lt)f1.1   null<1>:d     r6.5<0;1,0>:d     0:w               {I@1}
(W)     mad (1|M0)               r70.0<1>:f    r3.2<0;0>:f       r3.2<0;0>:f       r5.1<0>:f        {F@1}
(W)     mad (1|M0)               r70.1<1>:f    r3.2<0;0>:f       r70.0<0;0>:f      r5.1<0>:f        {F@1}
(W)     mad (1|M0)               r69.1<1>:f    r60.2<0;0>:f      r70.1<0;0>:f      -r5.0<0>:f       {F@1}
(f1.1)  goto (8|M0)                          L19744                  L19744
L19536:
(W)     add (1|M0)               r4.0<1>:d     -r60.1<0;1,0>:d   127:w               {Compacted}
(W)     add (1|M0)               r2.1<1>:d     r60.1<0;1,0>:d    -254:w               {Compacted}
(W)     asr (1|M0)               r2.2<1>:d     r4.0<0;1,0>:d     31:w               {Compacted,I@2}
(W)     cmp (1|M0)    (lt)f1.0   r3.1<1>:ud    r2.1<0;1,0>:ud    0xFFFFFE85:ud              {I@2}
(W)     add (1|M0)               r2.3<1>:d     r2.2<0;1,0>:d     248:w               {I@2}
(W)     mad (1|M0)               r2.0<1>:f     r70.1<0;0>:f      r70.0<0;0>:f      r69.1<0>:f       {F@1}
(W)     xor (1|M0)               r3.0<1>:d     r2.3<0;1,0>:d     r2.2<0;1,0>:d    {I@1}
(W)     bfn.0xD8 (1|M0)          r5.0<1>:ud    r3.1<0;0>:ud      r3.0<0;0>:ud      r4.0<0>:ud       {I@1} // s0&s1|~s0&s2
(W)     asr (1|M0)               r5.1<1>:d     r5.0<0;1,0>:d     1:w               {Compacted,I@1}
(W)     add (1|M0)               r6.5<1>:d     r5.0<0;1,0>:d     -r5.1<0;1,0>:d   {I@1}
(W)     shl (1|M0)               r6.6<1>:d     r5.1<0;1,0>:d     23:w
(W)     shl (1|M0)               r7.1<1>:d     r6.5<0;1,0>:d     23:w               {I@2}
(W)     add (1|M0)               r7.0<1>:d     r6.6<0;1,0>:d     r2.0<0;1,0>:d    {Compacted,A@1}
(W)     add (1|M0)               r8.0<1>:d     r7.1<0;1,0>:d     1065353216:d               {I@2}
(W)     mul (1|M0)               r69.0<1>:f    r7.0<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,A@1}
        goto (8|M0)                          L19744                  L20392
L19744:
        join (8|M0)                          L20240
L19760:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mad (1|M0)               r70.2<1>:f    r70.1<0;0>:f      r70.0<0;0>:f      r69.1<0>:f       {A@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     cmp (8|M0)    (ne)f1.0   null<1>:f     r69.1<0;1,0>:f    0.0:f               {A@1}
(W)     cmp (1|M0)    (ne)f1.1   r2.0<1>:f     r69.1<0;1,0>:f    0.0:f
(W)     mov (1|M0)               r70.3<1>:f    0x800000:f                               {Compacted}
(W&f1.0) cmp (8|M0)   (gt)f1.0   null<1>:d     r60.5<0;1,0>:d    -128:w               {F@3}
(W)     mov (1|M0)               r69.2<1>:d    -r2.0<0;1,0>:d                   {F@2}
(f1.0)  goto (8|M0)                          L19976                  L19976
L19896:
(W)     shl (1|M0)               r2.0<1>:d     r60.5<0;1,0>:d    23:w               {Compacted}
(W)     and (1|M0)               r4.0<1>:d     r70.2<0;1,0>:d    -2139095041:d
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2122317824:d               {I@2}
(W)     bfn.0xFE (1|M0)          r3.1<1>:ud    r4.0<0;0>:ud      r69.2<0;0>:ud     r70.3<0>:ud      {A@1} // s0|s1|s2
(W)     mul (1|M0)               r69.0<1>:f    r3.0<0;1,0>:f     r3.1<0;1,0>:f    {Compacted,A@1}
        goto (8|M0)                          L19976                  L20392
L19976:
        join (8|M0)                          L20240
L19992:
(W)     and (1|M0)    (eq)f1.1   null<1>:d     r70.2<0;1,0>:d    4194304:d
(W)     and (1|M0)               r4.0<1>:d     r70.2<0;1,0>:d    -2147483648:d
(W)     shl (1|M0)               r2.0<1>:d     r70.2<0;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               r2.1<1>:f     1.469368e-38:f                               {Compacted}
(W)     mov (1|M0)               r3.1<1>:f     0x7FFFFE:f
(W&f1.1) sel (1|M0)              r3.0<1>:d     r2.1<0;1,0>:d     12582912:d               {F@2}
(W)     bfn.0xF8 (1|M0)          r5.0<1>:ud    r2.0<0;0>:ud      r3.1<0;0>:d       r4.0<0>:ud       {A@1} // s0&s1|s2
(W)     mov (1|M0)               r6.6<1>:f     0.25:f                               {Compacted}
(W)     bfn.0xEA (1|M0)          r6.5<1>:ud    r3.0<0;0>:ud      r70.2<0;0>:ud     r60.4<0>:ud      {I@2} // s0|s1&s2
(W)     bfn.0xFE (1|M0)          r8.0<1>:ud    r5.0<0;0>:ud      r69.2<0;0>:ud     r70.3<0>:ud      {I@2} // s0|s1|s2
(W)     bfn.0xEA (1|M0)          r7.1<1>:ud    r70.3<0;0>:ud     r70.2<0;0>:ud     r60.4<0>:ud      // s0|s1&s2
(W)     mad (1|M0)               r7.0<1>:f     r6.5<0;0>:f       r6.6<0;0>:f       r8.0<0>:f        {A@1}
(W)     mov (1|M0)               r10.0<1>:f    qnan(0x3FFFFE):f
(W)     mul (1|M0)               r9.1<1>:f     r7.1<0;1,0>:f     r7.1<0;1,0>:f    {I@1}
(W)     add (1|M0)               r9.0<1>:f     r7.0<0;1,0>:f     -r7.1<0;1,0>:f   {Compacted,F@3}
(W)     bfn.0xF8 (1|M0)          r60.3<1>:ud   r9.1<0;0>:ud      r10.0<0;0>:d      r9.0<0>:ud       {A@1} // s0&s1|s2
(W)     mov (1|M0)               r69.0<1>:f    r60.3<0;1,0>:f                   {Compacted,I@1}
        goto (8|M0)                          L20240                  L20392
L20240:
        join (8|M0)                          L20312
L20256:
(W)     mov (1|M0)               r2.0<1>:d     2139095040:d
(W)     bfn.0xEA (1|M0)          r60.3<1>:ud   r2.0<0;0>:d       r71.5<0;0>:ud     r60.4<0>:ud      {A@1} // s0|s1&s2
(W)     mov (1|M0)               r69.0<1>:f    r60.3<0;1,0>:f                   {Compacted,I@1}
        goto (8|M0)                          L20312                  L20392
L20312:
        join (8|M0)                          L20360
L20328:
(W)     and (1|M0)               r69.0<1>:d    r71.5<0;1,0>:d    -2147483648:d               {F@1}
        goto (8|M0)                          L20360                  L20392
L20360:
        join (8|M0)                          L20392
L20376:
(W)     add (1|M0)               r69.0<1>:f    r71.5<0;1,0>:f    r71.5<0;1,0>:f   {I@3}
L20392:
        join (8|M0)                          L20440
L20408:
(W)     mov (1|M0)               r2.0<1>:ud    0x864:uw
(W)     send.slm (1|M0)          null     r2      r69:1   0x0            0x02008504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32x1t.a32
L20440:
        join (8|M0)                          L20456
L20456:
        sync.nop                             null                             {Compacted,$0.dst}
        sync.nop                             null                             {Compacted,$7.src}
(W)     send.slm (1|M0)          r2       r42     null:0  0x0            0x0210001F           {$13} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$2.src}
(W)     mov (2|M0)               r3.10<1>:ub   r42.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$13.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$8} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(~f0.0) goto (8|M0)                          L21088                  L21088
L20576:
(W)     mov (1|M0)               r2.0<1>:ud    0x864:uw
        mov (8|M0)               r72.0<1>:f    r50.0<1;1,0>:f                   {Compacted}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.slm (1|M0)          r71      r2      null:0  0x0            0x02108500           {$9} // wr:1+0, rd:1; load.slm.d32x1t.a32
L20624:
(f0.1)  goto (8|M0)                          L20840                  L20840
L20640:
        add (8|M0)               acc0.0<1>:d   r45.0<0;1,0>:d    r72.0<1;1,0>:d   {F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
        sync.allrd                           ($10,$11)
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
        sync.nop                             null                             {Compacted,$8.src}
        send.ugm (8|M0)          r3       r2      null:0  a0.0        0x22100500           {ExBSO,A@1,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($9,$12)
        mul (8|M0)               r4.0<1>:f     r3.0<1;1,0>:f     r71.0<0;1,0>:f   {Compacted,$15.src}
        shr (8|M0)               r10.0<1>:ud   r4.0<1;1,0>:ud    16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r10.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              acc0.0<1>:d   acc0.0<1;0>:d     r4.0<1;0>:d       32767:w
        and (8|M0)               r7.0<1>:d     acc0.0<1;1,0>:d   -65536:d               {$6.src}
        send.ugm (8|M0)          null     r2      r7:1    a0.0        0x22000504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        goto (8|M0)                          L20840                  L21000
L20840:
        join (8|M0)                          L21000
L20856:
        sync.allrd                           ($10,$11)
        shl (8|M0)               r2.0<1>:d     r72.0<1;1,0>:d    2:w               {Compacted,$9.src}
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     64:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$15.src}
        send.slm (8|M0)          r4       r2      null:0  0x0            0x02100500           {A@1,$14} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$14.dst}
        mul (8|M0)               r4.0<1>:f     r4.0<1;1,0>:f     r71.0<0;1,0>:f   {Compacted,$9.dst}
        shr (8|M0)               r10.0<1>:ud   r4.0<1;1,0>:ud    16:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r10.0<1;1,0>:d    1:w               {Compacted,I@1}
        add3 (8|M0)              acc0.0<1>:d   acc0.0<1;0>:d     r4.0<1;0>:d       32767:w
        and (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   -65536:d               {$8.src}
        send.slm (8|M0)          null     r2      r3:1    0x0            0x02000504           {A@1,$11} // wr:1+1, rd:0; store.slm.d32.a32
L21000:
        join (8|M0)                          L21088
L21016:
        add (8|M0)               r73.0<1>:d    r72.0<1;1,0>:d    128:w               {Compacted}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r73.0<1;1,0>:ud   r43.0<0;1,0>:ud  {I@1}
(~f1.0) goto (8|M0)                          L21088                  L21088
L21056:
        mov (8|M0)               r72.0<1>:d    r73.0<1;1,0>:d
(W)     jmpi                                 L20624
L21088:
        join (8|M0)                          L21104
L21104:
        sync.allwr                           ($9,$13)
        sync.allrd                           ($10,$11)
(W)     send.slm (1|M0)          r2       r42     null:0  0x0            0x0210001F           {$0} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$0.dst}
        sync.nop                             null                             {Compacted,$8.src}
(W)     send.ugm (1|M0)          r3       r42     null:0  0x0            0x0210001F           {$1} // wr:1+0, rd:1; fence.ugm.none.group
(W)     mov (1|M0)               r4.2<1>:f     0.0:f                               {Compacted,$15.src}
(W)     mov (2|M0)               r4.10<1>:ub   r42.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r3.0<1;1,0>:ud                   {$1.dst}
(W)     send.gtwy (1|M0)         null     r4      null:0  0x0            0x02000004           {A@2,$2} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r43.0<0;1,0>:d    0:w
(~f0.0) goto (8|M0)                          L21328                  L21328
L21296:
        mov (8|M0)               r78.0<1>:d    0:w
        goto (8|M0)                          L21328                  L21712
L21328:
        join (8|M0)                          L21712
L21344:
// The value sum by cache line: threads 0-3 take 32 elements each, one 64-byte block a key (d32x16t), lanes = elements,
// packed BF16 that mad reads directly; acc0-acc3 hold elements 32t+8a+lane. Threads 4-15 end here. Eight keys a batch,
// two batches in turn (A: r14-r29, B: r88-r103), each loaded while the other is added. Weights: one register, lane = key.
// The last batch may be partial: its value addresses are clamped to the last key, its chain leaves early.
// r80-r87: value address of key 8b+s; r8.0 base, r8.3 last key, r8.4 batches, r8.5 batch index, r8.6 keys in the last batch.
(W)     shr (1|M0)               r7.0<1>:ud    r50.0<0;1,0>:ud   4:w               {A@1}
(W)     cmp (8|M0)    (ge)f1.1   null<1>:ud    r7.0<0;1,0>:ud    2:uw             {I@1}
(W&f1.1) jmpi                                L90900
(W)     shl (1|M0)               r8.0<1>:d     r50.0<0;1,0>:d    2:w               {A@1}
(W)     add (1|M0)               r8.0<1>:d     r8.0<0;1,0>:d     r43.1<0;1,0>:d    {I@1}
(W)     add (1|M0)               r8.1<1>:d     r43.0<0;1,0>:d    -1:w
(W)     shl (1|M0)               r8.0<1>:d     r8.0<0;1,0>:d     1:w               {I@2}
(W)     shl (1|M0)               r8.2<1>:d     r8.1<0;1,0>:d     11:w              {I@2}
(W)     add (1|M0)               r80.0<1>:ud   r8.0<0;1,0>:ud    r5.6<0;1,0>:ud    {I@2}
(W)     add (1|M0)               r8.4<1>:d     r43.0<0;1,0>:d    7:w
(W)     add (1|M0)               r8.3<1>:ud    r80.0<0;1,0>:ud   r8.2<0;1,0>:ud    {I@2}
(W)     add (1|M0)               r81.0<1>:ud   r80.0<0;1,0>:ud   2048:uw           {I@3}
(W)     add (1|M0)               r82.0<1>:ud   r80.0<0;1,0>:ud   4096:uw           {I@4}
(W)     add (1|M0)               r83.0<1>:ud   r80.0<0;1,0>:ud   6144:uw           {I@5}
(W)     add (1|M0)               r84.0<1>:ud   r80.0<0;1,0>:ud   8192:uw           {I@6}
(W)     add (1|M0)               r85.0<1>:ud   r80.0<0;1,0>:ud   10240:uw          {I@7}
(W)     shr (1|M0)               r8.4<1>:ud    r8.4<0;1,0>:ud    3:w               {I@7}
(W)     add (1|M0)               r86.0<1>:ud   r80.0<0;1,0>:ud   12288:uw          {I@7}
(W)     add (1|M0)               r87.0<1>:ud   r80.0<0;1,0>:ud   14336:uw          {I@7}
(W)     shl (1|M0)               r8.6<1>:d     r8.4<0;1,0>:d     3:w               {I@3}
(W)     mov (1|M0)               r8.5<1>:d     0:w
// r9 lane 0-7, r10 key index of the next batch's weights, r11/r12 weight address of the next A/B batch.
        and (8|M0)               r9.0<1>:d     r50.0<1;1,0>:d    7:w
// r35: each lane's key offset for the look-ahead gather (keys are 2048 bytes apart)
        shl (8|M0)               r35.0<1>:d    r9.0<1;1,0>:d     11:w              {I@1}
(W)     add (1|M0)               r8.6<1>:d     r43.0<0;1,0>:d    -r8.6<0;1,0>:d    {I@3}
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:ud
        mov (8|M0)               r10.0<1>:d    r9.0<1;1,0>:d                       {I@3}
        shl (8|M0)               r11.0<1>:d    r9.0<1;1,0>:d     2:w               {I@4}
        add (8|M0)               r13.0<1>:d    r9.0<1;1,0>:d     r45.0<0;1,0>:d    {I@5}
(W)     add (1|M0)               r8.6<1>:d     r8.6<0;1,0>:d     8:w               {I@5}
(W)     mov (1|M0)               a0.2<1>:ud    r6.4<0;1,0>:ud
        add (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    64:w              {I@4}
        shl (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    2:w               {I@4}
(f0.1)  sel (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    r13.0<1;1,0>:d    {I@1}
        add (8|M0)               r12.0<1>:d    r11.0<1;1,0>:d    32:w              {I@1}
// load batch 0 into A
        cmp (8|M0)    (lt)f1.0   null<1>:d     r10.0<1;1,0>:d    r43.0<0;1,0>:d    {I@3}
        add (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    8:w
(W&f0.1) jmpi                                L91000
(f1.0)  send.ugm (8|M0)          r104     r11     null:0  a0.2        0x22100500           {ExBSO,A@1,$8} // load.ugm.d32.a32.bss[a0.2]
(W)     jmpi                                 L91016
L91000:
(f1.0)  send.slm (8|M0)          r104     r11     null:0  0x0            0x02100500           {A@1,$8} // load.slm.d32.a32
L91016:
(W)     sel (1|M0)    (lt)f0.0   r106.0<1>:ud  r80.0<0;1,0>:ud   r8.3<0;1,0>:ud    {A@1}
(W)     sel (1|M0)    (lt)f0.0   r107.0<1>:ud  r81.0<0;1,0>:ud   r8.3<0;1,0>:ud
(W)     sel (1|M0)    (lt)f0.0   r108.0<1>:ud  r82.0<0;1,0>:ud   r8.3<0;1,0>:ud
(W)     sel (1|M0)    (lt)f0.0   r109.0<1>:ud  r83.0<0;1,0>:ud   r8.3<0;1,0>:ud
(W)     sel (1|M0)    (lt)f0.0   r110.0<1>:ud  r84.0<0;1,0>:ud   r8.3<0;1,0>:ud
(W)     sel (1|M0)    (lt)f0.0   r111.0<1>:ud  r85.0<0;1,0>:ud   r8.3<0;1,0>:ud
(W)     sel (1|M0)    (lt)f0.0   r112.0<1>:ud  r86.0<0;1,0>:ud   r8.3<0;1,0>:ud
(W)     sel (1|M0)    (lt)f0.0   r113.0<1>:ud  r87.0<0;1,0>:ud   r8.3<0;1,0>:ud
(W)     add (1|M0)               r80.0<1>:ud   r80.0<0;1,0>:ud   16384:uw          {I@7}
(W)     add (1|M0)               r81.0<1>:ud   r81.0<0;1,0>:ud   16384:uw          {I@7}
(W)     send.ugm (1|M0)          r14      r106    null:0  a0.0        0x2220D500           {ExBSO,A@1,$0} // load.ugm.d32x16t.a32.bss[a0.0]
(W)     add (1|M0)               r82.0<1>:ud   r82.0<0;1,0>:ud   16384:uw          {I@7}
(W)     send.ugm (1|M0)          r16      r107    null:0  a0.0        0x2220D500           {ExBSO,A@1,$1}
(W)     add (1|M0)               r83.0<1>:ud   r83.0<0;1,0>:ud   16384:uw          {I@7}
(W)     send.ugm (1|M0)          r18      r108    null:0  a0.0        0x2220D500           {ExBSO,A@1,$2}
(W)     add (1|M0)               r84.0<1>:ud   r84.0<0;1,0>:ud   16384:uw          {I@7}
(W)     send.ugm (1|M0)          r20      r109    null:0  a0.0        0x2220D500           {ExBSO,A@1,$3}
(W)     add (1|M0)               r85.0<1>:ud   r85.0<0;1,0>:ud   16384:uw          {I@7}
(W)     send.ugm (1|M0)          r22      r110    null:0  a0.0        0x2220D500           {ExBSO,A@1,$4}
(W)     add (1|M0)               r86.0<1>:ud   r86.0<0;1,0>:ud   16384:uw          {I@7}
(W)     send.ugm (1|M0)          r24      r111    null:0  a0.0        0x2220D500           {ExBSO,A@1,$5}
(W)     add (1|M0)               r87.0<1>:ud   r87.0<0;1,0>:ud   16384:uw          {I@7}
(W)     send.ugm (1|M0)          r26      r112    null:0  a0.0        0x2220D500           {ExBSO,A@1,$6}
(W)     send.ugm (1|M0)          r28      r113    null:0  a0.0        0x2220D500           {ExBSO,A@1,$7}
        mov (8|M0)               acc0.0<1>:f   0.0:f
        mov (8|M0)               acc1.0<1>:f   0.0:f
        mov (8|M0)               acc2.0<1>:f   0.0:f
        mov (8|M0)               acc3.0<1>:f   0.0:f
        sync.nop                             null                             {$8.src}
        add (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    64:w
L91032:
// batch in A: load the next one into B, then add A
        sync.allwr                           ($0,$1,$2,$3,$4,$5,$6,$7,$8)
(W)     add (1|M0)               r8.5<1>:d     r8.5<0;1,0>:d     1:w               {A@1}
(W)     cmp (8|M0)    (ge)f1.1   null<1>:d     r8.5<0;1,0>:d     r8.4<0;1,0>:d     {I@1}
(W&f1.1) jmpi                                L91272
        cmp (8|M0)    (lt)f1.0   null<1>:d     r10.0<1;1,0>:d    r43.0<0;1,0>:d    {A@1}
        add (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    8:w
(W&f0.1) jmpi                                L91064
(f1.0)  send.ugm (8|M0)          r105     r12     null:0  a0.2        0x22100500           {ExBSO,A@1,$0} // load.ugm.d32.a32.bss[a0.2]
(W)     jmpi                                 L91080
L91064:
(f1.0)  send.slm (8|M0)          r105     r12     null:0  0x0            0x02100500           {A@1,$0} // load.slm.d32.a32
L91080:
(W)     sel (1|M0)    (lt)f0.0   r114.0<1>:ud  r80.0<0;1,0>:ud   r8.3<0;1,0>:ud    {A@1}
(W)     sel (1|M0)    (lt)f0.0   r115.0<1>:ud  r81.0<0;1,0>:ud   r8.3<0;1,0>:ud
(W)     sel (1|M0)    (lt)f0.0   r116.0<1>:ud  r82.0<0;1,0>:ud   r8.3<0;1,0>:ud
(W)     sel (1|M0)    (lt)f0.0   r117.0<1>:ud  r83.0<0;1,0>:ud   r8.3<0;1,0>:ud
(W)     sel (1|M0)    (lt)f0.0   r118.0<1>:ud  r84.0<0;1,0>:ud   r8.3<0;1,0>:ud
(W)     sel (1|M0)    (lt)f0.0   r119.0<1>:ud  r85.0<0;1,0>:ud   r8.3<0;1,0>:ud
(W)     sel (1|M0)    (lt)f0.0   r120.0<1>:ud  r86.0<0;1,0>:ud   r8.3<0;1,0>:ud
(W)     sel (1|M0)    (lt)f0.0   r121.0<1>:ud  r87.0<0;1,0>:ud   r8.3<0;1,0>:ud
(W)     add (1|M0)               r80.0<1>:ud   r80.0<0;1,0>:ud   16384:uw          {I@7}
(W)     add (1|M0)               r81.0<1>:ud   r81.0<0;1,0>:ud   16384:uw          {I@7}
(W)     send.ugm (1|M0)          r88      r114    null:0  a0.0        0x2220D500           {ExBSO,A@1,$8}
(W)     add (1|M0)               r82.0<1>:ud   r82.0<0;1,0>:ud   16384:uw          {I@7}
(W)     add (1|M0)               r83.0<1>:ud   r83.0<0;1,0>:ud   16384:uw          {I@7}
(W)     send.ugm (1|M0)          r92      r116    null:0  a0.0        0x2220D500           {ExBSO,A@1,$10}
(W)     add (1|M0)               r84.0<1>:ud   r84.0<0;1,0>:ud   16384:uw          {I@7}
(W)     send.ugm (1|M0)          r94      r117    null:0  a0.0        0x2220D500           {ExBSO,A@1,$11}
(W)     add (1|M0)               r85.0<1>:ud   r85.0<0;1,0>:ud   16384:uw          {I@7}
(W)     send.ugm (1|M0)          r96      r118    null:0  a0.0        0x2220D500           {ExBSO,A@1,$12}
(W)     add (1|M0)               r86.0<1>:ud   r86.0<0;1,0>:ud   16384:uw          {I@7}
(W)     send.ugm (1|M0)          r98      r119    null:0  a0.0        0x2220D500           {ExBSO,A@1,$13}
(W)     add (1|M0)               r87.0<1>:ud   r87.0<0;1,0>:ud   16384:uw          {I@7}
(W)     send.ugm (1|M0)          r100     r120    null:0  a0.0        0x2220D500           {ExBSO,A@1,$14}
(W)     send.ugm (1|M0)          r102     r121    null:0  a0.0        0x2220D500           {ExBSO,A@1,$15}
        sync.nop                             null                             {$0.src}
        add (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    64:w
// Look ahead: this thread's line of each key of the batch after the one just asked for, one dword a lane (unused),
// so the later block loads find the lines in the caches. Clamped to the last key. The other turn's look-ahead
// must have read r32 before it is written again.
        sync.nop                             null                             {$9.src}
        add3 (8|M0)              r32.0<1>:d    r35.0<1;0>:d      r80.0<0;0>:d      16384:uw     {A@1}
        sel (8|M0)    (lt)f0.0   r32.0<1>:ud   r32.0<1;1,0>:ud   r8.3<0;1,0>:ud    {I@1}
        send.ugm (8|M0)          r33      r32     null:0  a0.0        0x22100500           {ExBSO,A@1,$1} // load.ugm.d32.a32.bss[a0.0]
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:bf     r104.0<0>:f      {A@1}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r14.8<1;0>:bf     r104.0<0>:f      {A@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r15.0<1;0>:bf     r104.0<0>:f      {A@1}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r15.8<1;0>:bf     r104.0<0>:f      {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:bf     r104.1<0>:f      {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r16.8<1;0>:bf     r104.1<0>:f      {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r17.0<1;0>:bf     r104.1<0>:f      {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r17.8<1;0>:bf     r104.1<0>:f      {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r18.0<1;0>:bf     r104.2<0>:f      {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r18.8<1;0>:bf     r104.2<0>:f      {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r19.0<1;0>:bf     r104.2<0>:f      {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r19.8<1;0>:bf     r104.2<0>:f      {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:bf     r104.3<0>:f      {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.8<1;0>:bf     r104.3<0>:f      {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r21.0<1;0>:bf     r104.3<0>:f      {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r21.8<1;0>:bf     r104.3<0>:f      {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:bf     r104.4<0>:f      {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r22.8<1;0>:bf     r104.4<0>:f      {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r23.0<1;0>:bf     r104.4<0>:f      {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r23.8<1;0>:bf     r104.4<0>:f      {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:bf     r104.5<0>:f      {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r24.8<1;0>:bf     r104.5<0>:f      {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r25.0<1;0>:bf     r104.5<0>:f      {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r25.8<1;0>:bf     r104.5<0>:f      {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r26.0<1;0>:bf     r104.6<0>:f      {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r26.8<1;0>:bf     r104.6<0>:f      {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r27.0<1;0>:bf     r104.6<0>:f      {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r27.8<1;0>:bf     r104.6<0>:f      {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:bf     r104.7<0>:f      {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r28.8<1;0>:bf     r104.7<0>:f      {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r29.0<1;0>:bf     r104.7<0>:f      {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r29.8<1;0>:bf     r104.7<0>:f      {F@4}
// token $9 was the look-ahead's: it is asked for after the sums, so that waiting for the token costs nothing
(W)     send.ugm (1|M0)          r90      r115    null:0  a0.0        0x2220D500           {ExBSO,A@1,$9}
        sync.nop                             null                             {$8.src}
(W)     jmpi                                 L91144
L91272:
// A held the last batch
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:bf     r104.0<0>:f      {A@1}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r14.8<1;0>:bf     r104.0<0>:f      {A@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r15.0<1;0>:bf     r104.0<0>:f      {A@1}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r15.8<1;0>:bf     r104.0<0>:f      {A@1}
(W)     cmp (8|M0)    (le)f1.1   null<1>:d     r8.6<0;1,0>:d     1:w
(W&f1.1) jmpi                                L91400
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:bf     r104.1<0>:f      {A@1}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r16.8<1;0>:bf     r104.1<0>:f      {A@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r17.0<1;0>:bf     r104.1<0>:f      {A@1}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r17.8<1;0>:bf     r104.1<0>:f      {A@1}
(W)     cmp (8|M0)    (le)f1.1   null<1>:d     r8.6<0;1,0>:d     2:w
(W&f1.1) jmpi                                L91400
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r18.0<1;0>:bf     r104.2<0>:f      {A@1}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r18.8<1;0>:bf     r104.2<0>:f      {A@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r19.0<1;0>:bf     r104.2<0>:f      {A@1}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r19.8<1;0>:bf     r104.2<0>:f      {A@1}
(W)     cmp (8|M0)    (le)f1.1   null<1>:d     r8.6<0;1,0>:d     3:w
(W&f1.1) jmpi                                L91400
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:bf     r104.3<0>:f      {A@1}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.8<1;0>:bf     r104.3<0>:f      {A@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r21.0<1;0>:bf     r104.3<0>:f      {A@1}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r21.8<1;0>:bf     r104.3<0>:f      {A@1}
(W)     cmp (8|M0)    (le)f1.1   null<1>:d     r8.6<0;1,0>:d     4:w
(W&f1.1) jmpi                                L91400
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:bf     r104.4<0>:f      {A@1}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r22.8<1;0>:bf     r104.4<0>:f      {A@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r23.0<1;0>:bf     r104.4<0>:f      {A@1}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r23.8<1;0>:bf     r104.4<0>:f      {A@1}
(W)     cmp (8|M0)    (le)f1.1   null<1>:d     r8.6<0;1,0>:d     5:w
(W&f1.1) jmpi                                L91400
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:bf     r104.5<0>:f      {A@1}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r24.8<1;0>:bf     r104.5<0>:f      {A@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r25.0<1;0>:bf     r104.5<0>:f      {A@1}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r25.8<1;0>:bf     r104.5<0>:f      {A@1}
(W)     cmp (8|M0)    (le)f1.1   null<1>:d     r8.6<0;1,0>:d     6:w
(W&f1.1) jmpi                                L91400
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r26.0<1;0>:bf     r104.6<0>:f      {A@1}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r26.8<1;0>:bf     r104.6<0>:f      {A@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r27.0<1;0>:bf     r104.6<0>:f      {A@1}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r27.8<1;0>:bf     r104.6<0>:f      {A@1}
(W)     cmp (8|M0)    (le)f1.1   null<1>:d     r8.6<0;1,0>:d     7:w
(W&f1.1) jmpi                                L91400
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:bf     r104.7<0>:f      {A@1}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r28.8<1;0>:bf     r104.7<0>:f      {A@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r29.0<1;0>:bf     r104.7<0>:f      {A@1}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r29.8<1;0>:bf     r104.7<0>:f      {A@1}
(W)     jmpi                                 L91400
L91144:
// batch in B: load the next one into A, then add B
        sync.allwr                           ($0,$8,$9,$10,$11,$12,$13,$14,$15)
(W)     add (1|M0)               r8.5<1>:d     r8.5<0;1,0>:d     1:w               {A@1}
(W)     cmp (8|M0)    (ge)f1.1   null<1>:d     r8.5<0;1,0>:d     r8.4<0;1,0>:d     {I@1}
(W&f1.1) jmpi                                L91336
        cmp (8|M0)    (lt)f1.0   null<1>:d     r10.0<1;1,0>:d    r43.0<0;1,0>:d    {A@1}
        add (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    8:w
(W&f0.1) jmpi                                L91176
(f1.0)  send.ugm (8|M0)          r104     r11     null:0  a0.2        0x22100500           {ExBSO,A@1,$8} // load.ugm.d32.a32.bss[a0.2]
(W)     jmpi                                 L91192
L91176:
(f1.0)  send.slm (8|M0)          r104     r11     null:0  0x0            0x02100500           {A@1,$8} // load.slm.d32.a32
L91192:
(W)     sel (1|M0)    (lt)f0.0   r106.0<1>:ud  r80.0<0;1,0>:ud   r8.3<0;1,0>:ud    {A@1}
(W)     sel (1|M0)    (lt)f0.0   r107.0<1>:ud  r81.0<0;1,0>:ud   r8.3<0;1,0>:ud
(W)     sel (1|M0)    (lt)f0.0   r108.0<1>:ud  r82.0<0;1,0>:ud   r8.3<0;1,0>:ud
(W)     sel (1|M0)    (lt)f0.0   r109.0<1>:ud  r83.0<0;1,0>:ud   r8.3<0;1,0>:ud
(W)     sel (1|M0)    (lt)f0.0   r110.0<1>:ud  r84.0<0;1,0>:ud   r8.3<0;1,0>:ud
(W)     sel (1|M0)    (lt)f0.0   r111.0<1>:ud  r85.0<0;1,0>:ud   r8.3<0;1,0>:ud
(W)     sel (1|M0)    (lt)f0.0   r112.0<1>:ud  r86.0<0;1,0>:ud   r8.3<0;1,0>:ud
(W)     sel (1|M0)    (lt)f0.0   r113.0<1>:ud  r87.0<0;1,0>:ud   r8.3<0;1,0>:ud
(W)     add (1|M0)               r80.0<1>:ud   r80.0<0;1,0>:ud   16384:uw          {I@7}
(W)     add (1|M0)               r81.0<1>:ud   r81.0<0;1,0>:ud   16384:uw          {I@7}
(W)     send.ugm (1|M0)          r14      r106    null:0  a0.0        0x2220D500           {ExBSO,A@1,$0}
(W)     add (1|M0)               r82.0<1>:ud   r82.0<0;1,0>:ud   16384:uw          {I@7}
(W)     add (1|M0)               r83.0<1>:ud   r83.0<0;1,0>:ud   16384:uw          {I@7}
(W)     send.ugm (1|M0)          r18      r108    null:0  a0.0        0x2220D500           {ExBSO,A@1,$2}
(W)     add (1|M0)               r84.0<1>:ud   r84.0<0;1,0>:ud   16384:uw          {I@7}
(W)     send.ugm (1|M0)          r20      r109    null:0  a0.0        0x2220D500           {ExBSO,A@1,$3}
(W)     add (1|M0)               r85.0<1>:ud   r85.0<0;1,0>:ud   16384:uw          {I@7}
(W)     send.ugm (1|M0)          r22      r110    null:0  a0.0        0x2220D500           {ExBSO,A@1,$4}
(W)     add (1|M0)               r86.0<1>:ud   r86.0<0;1,0>:ud   16384:uw          {I@7}
(W)     send.ugm (1|M0)          r24      r111    null:0  a0.0        0x2220D500           {ExBSO,A@1,$5}
(W)     add (1|M0)               r87.0<1>:ud   r87.0<0;1,0>:ud   16384:uw          {I@7}
(W)     send.ugm (1|M0)          r26      r112    null:0  a0.0        0x2220D500           {ExBSO,A@1,$6}
(W)     send.ugm (1|M0)          r28      r113    null:0  a0.0        0x2220D500           {ExBSO,A@1,$7}
        sync.nop                             null                             {$8.src}
        add (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    64:w
        sync.nop                             null                             {$1.src}
        add3 (8|M0)              r32.0<1>:d    r35.0<1;0>:d      r80.0<0;0>:d      16384:uw     {A@1}
        sel (8|M0)    (lt)f0.0   r32.0<1>:ud   r32.0<1;1,0>:ud   r8.3<0;1,0>:ud    {I@1}
        send.ugm (8|M0)          r34      r32     null:0  a0.0        0x22100500           {ExBSO,A@1,$9} // load.ugm.d32.a32.bss[a0.0]
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r88.0<1;0>:bf     r105.0<0>:f      {A@1}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r88.8<1;0>:bf     r105.0<0>:f      {A@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r89.0<1;0>:bf     r105.0<0>:f      {A@1}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r89.8<1;0>:bf     r105.0<0>:f      {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r90.0<1;0>:bf     r105.1<0>:f      {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r90.8<1;0>:bf     r105.1<0>:f      {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r91.0<1;0>:bf     r105.1<0>:f      {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r91.8<1;0>:bf     r105.1<0>:f      {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r92.0<1;0>:bf     r105.2<0>:f      {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r92.8<1;0>:bf     r105.2<0>:f      {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r93.0<1;0>:bf     r105.2<0>:f      {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r93.8<1;0>:bf     r105.2<0>:f      {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r94.0<1;0>:bf     r105.3<0>:f      {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r94.8<1;0>:bf     r105.3<0>:f      {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r95.0<1;0>:bf     r105.3<0>:f      {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r95.8<1;0>:bf     r105.3<0>:f      {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r96.0<1;0>:bf     r105.4<0>:f      {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r96.8<1;0>:bf     r105.4<0>:f      {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r97.0<1;0>:bf     r105.4<0>:f      {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r97.8<1;0>:bf     r105.4<0>:f      {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r98.0<1;0>:bf     r105.5<0>:f      {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r98.8<1;0>:bf     r105.5<0>:f      {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r99.0<1;0>:bf     r105.5<0>:f      {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r99.8<1;0>:bf     r105.5<0>:f      {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r100.0<1;0>:bf    r105.6<0>:f      {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r100.8<1;0>:bf    r105.6<0>:f      {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r101.0<1;0>:bf    r105.6<0>:f      {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r101.8<1;0>:bf    r105.6<0>:f      {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r102.0<1;0>:bf    r105.7<0>:f      {F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r102.8<1;0>:bf    r105.7<0>:f      {F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r103.0<1;0>:bf    r105.7<0>:f      {F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r103.8<1;0>:bf    r105.7<0>:f      {F@4}
(W)     send.ugm (1|M0)          r16      r107    null:0  a0.0        0x2220D500           {ExBSO,A@1,$1}
        sync.nop                             null                             {$0.src}
(W)     jmpi                                 L91032
L91336:
// B held the last batch
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r88.0<1;0>:bf     r105.0<0>:f      {A@1}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r88.8<1;0>:bf     r105.0<0>:f      {A@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r89.0<1;0>:bf     r105.0<0>:f      {A@1}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r89.8<1;0>:bf     r105.0<0>:f      {A@1}
(W)     cmp (8|M0)    (le)f1.1   null<1>:d     r8.6<0;1,0>:d     1:w
(W&f1.1) jmpi                                L91400
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r90.0<1;0>:bf     r105.1<0>:f      {A@1}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r90.8<1;0>:bf     r105.1<0>:f      {A@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r91.0<1;0>:bf     r105.1<0>:f      {A@1}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r91.8<1;0>:bf     r105.1<0>:f      {A@1}
(W)     cmp (8|M0)    (le)f1.1   null<1>:d     r8.6<0;1,0>:d     2:w
(W&f1.1) jmpi                                L91400
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r92.0<1;0>:bf     r105.2<0>:f      {A@1}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r92.8<1;0>:bf     r105.2<0>:f      {A@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r93.0<1;0>:bf     r105.2<0>:f      {A@1}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r93.8<1;0>:bf     r105.2<0>:f      {A@1}
(W)     cmp (8|M0)    (le)f1.1   null<1>:d     r8.6<0;1,0>:d     3:w
(W&f1.1) jmpi                                L91400
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r94.0<1;0>:bf     r105.3<0>:f      {A@1}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r94.8<1;0>:bf     r105.3<0>:f      {A@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r95.0<1;0>:bf     r105.3<0>:f      {A@1}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r95.8<1;0>:bf     r105.3<0>:f      {A@1}
(W)     cmp (8|M0)    (le)f1.1   null<1>:d     r8.6<0;1,0>:d     4:w
(W&f1.1) jmpi                                L91400
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r96.0<1;0>:bf     r105.4<0>:f      {A@1}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r96.8<1;0>:bf     r105.4<0>:f      {A@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r97.0<1;0>:bf     r105.4<0>:f      {A@1}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r97.8<1;0>:bf     r105.4<0>:f      {A@1}
(W)     cmp (8|M0)    (le)f1.1   null<1>:d     r8.6<0;1,0>:d     5:w
(W&f1.1) jmpi                                L91400
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r98.0<1;0>:bf     r105.5<0>:f      {A@1}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r98.8<1;0>:bf     r105.5<0>:f      {A@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r99.0<1;0>:bf     r105.5<0>:f      {A@1}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r99.8<1;0>:bf     r105.5<0>:f      {A@1}
(W)     cmp (8|M0)    (le)f1.1   null<1>:d     r8.6<0;1,0>:d     6:w
(W&f1.1) jmpi                                L91400
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r100.0<1;0>:bf    r105.6<0>:f      {A@1}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r100.8<1;0>:bf    r105.6<0>:f      {A@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r101.0<1;0>:bf    r105.6<0>:f      {A@1}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r101.8<1;0>:bf    r105.6<0>:f      {A@1}
(W)     cmp (8|M0)    (le)f1.1   null<1>:d     r8.6<0;1,0>:d     7:w
(W&f1.1) jmpi                                L91400
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r102.0<1;0>:bf    r105.7<0>:f      {A@1}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r102.8<1;0>:bf    r105.7<0>:f      {A@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r103.0<1;0>:bf    r105.7<0>:f      {A@1}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r103.8<1;0>:bf    r105.7<0>:f      {A@1}
L91400:
// store: temp[row * 2048 + head * 128 + 32t + 8a + lane], rounded to BF16 as before
        sync.nop                             null                             {$1.dst}
        sync.nop                             null                             {$9.dst}
        mov (8|M0)               r60.0<1>:f    acc0.0<1;1,0>:f                     {A@1}
        mov (8|M0)               r61.0<1>:f    acc1.0<1;1,0>:f                     {A@1}
        mov (8|M0)               r62.0<1>:f    acc2.0<1;1,0>:f
        mov (8|M0)               r63.0<1>:f    acc3.0<1;1,0>:f
(W)     shl (1|M0)               r5.0<1>:d     r42.1<0;1,0>:d    11:w              {A@1}
(W)     shl (1|M0)               r5.1<1>:d     r50.0<0;1,0>:d    1:w
(W)     add (1|M0)               r5.1<1>:d     r5.1<0;1,0>:d     r50.0<0;1,0>:d    {I@1}
(W)     add (1|M0)               r5.0<1>:d     r5.0<0;1,0>:d     r43.2<0;1,0>:d    {I@3}
(W)     add (1|M0)               r5.0<1>:d     r5.0<0;1,0>:d     r5.1<0;1,0>:d     {I@1}
        add (8|M0)               r3.0<1>:d     r50.0<1;1,0>:d    r5.0<0;1,0>:d     {I@1}
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     1:w               {I@1}
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     r5.7<0;1,0>:d     {I@1}
        add (8|M0)               r64.0<1>:d    r3.0<1;1,0>:d     16:w              {I@1}
        add (8|M0)               r65.0<1>:d    r3.0<1;1,0>:d     32:w              {I@2}
        add (8|M0)               r66.0<1>:d    r3.0<1;1,0>:d     48:w              {I@3}
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                       {A@1}
        shr (8|M0)               r4.0<1>:ud    r60.0<1;1,0>:ud   16:w              {A@1}
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     1:w               {I@1}
        add3 (8|M0)              r2.0<1>:d     r4.0<1;0>:d       r60.0<1;0>:d      32767:w     {I@1}
        shr (8|M0)               r2.0<1>:ud    r2.0<1;1,0>:ud    16:w              {I@1}
        shr (8|M0)               r4.0<1>:ud    r61.0<1;1,0>:ud   16:w
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     1:w               {I@1}
        add3 (8|M0)              r68.0<1>:d    r4.0<1;0>:d       r61.0<1;0>:d      32767:w     {I@1}
        shr (8|M0)               r68.0<1>:ud   r68.0<1;1,0>:ud   16:w              {I@1}
        shr (8|M0)               r4.0<1>:ud    r62.0<1;1,0>:ud   16:w
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     1:w               {I@1}
        add3 (8|M0)              r69.0<1>:d    r4.0<1;0>:d       r62.0<1;0>:d      32767:w     {I@1}
        shr (8|M0)               r69.0<1>:ud   r69.0<1;1,0>:ud   16:w              {I@1}
        shr (8|M0)               r4.0<1>:ud    r63.0<1;1,0>:ud   16:w
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     1:w               {I@1}
        add3 (8|M0)              r70.0<1>:d    r4.0<1;0>:d       r63.0<1;0>:d      32767:w     {I@1}
        shr (8|M0)               r70.0<1>:ud   r70.0<1;1,0>:ud   16:w              {I@1}
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000B04           {ExBSO,A@1,$1} // store.ugm.d16u32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r64     r68:1   a0.0        0x22000B04           {ExBSO,A@1,$2}
        send.ugm (8|M0)          null     r65     r69:1   a0.0        0x22000B04           {ExBSO,A@1,$3}
        send.ugm (8|M0)          null     r66     r70:1   a0.0        0x22000B04           {ExBSO,A@1,$4}
L90900:
        sync.nop                             null                             {A@1}
(W)     mov (8|M0)               r127.0<1>:f   r42.0<1;1,0>:f
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L21344_old:
// The value sum takes eight keys a batch, two batches in turn (A: r88-r95, B: r96-r103), each loaded while the
// other is added. A value load is this thread's eight elements of one key, a block of 16 bytes: lane = element, packed
// bf16, which mad reads directly. The weights of a batch are one register: lane = key. mads run in key order.
// The last batch may be partial: its value addresses are clamped to the last key, its chain leaves early.
// r80-r87: value address of key 8b+s (one register each, the send reads dword 0); r8.0 base, r8.3 last key,
// r8.4 batches, r8.5 batch index, r8.6 keys in the last batch.
(W)     add (1|M0)               r8.0<1>:d     r43.1<0;1,0>:d    r50.0<0;1,0>:d
(W)     add (1|M0)               r8.1<1>:d     r43.0<0;1,0>:d    -1:w
(W)     shl (1|M0)               r8.0<1>:d     r8.0<0;1,0>:d     1:w               {I@2}
(W)     shl (1|M0)               r8.2<1>:d     r8.1<0;1,0>:d     11:w              {I@2}
(W)     add (1|M0)               r80.0<1>:ud   r8.0<0;1,0>:ud    r5.6<0;1,0>:ud    {I@2}
(W)     add (1|M0)               r8.4<1>:d     r43.0<0;1,0>:d    7:w
(W)     add (1|M0)               r8.3<1>:ud    r80.0<0;1,0>:ud   r8.2<0;1,0>:ud    {I@2}
(W)     add (1|M0)               r81.0<1>:ud   r80.0<0;1,0>:ud   2048:uw           {I@3}
(W)     add (1|M0)               r82.0<1>:ud   r80.0<0;1,0>:ud   4096:uw           {I@4}
(W)     add (1|M0)               r83.0<1>:ud   r80.0<0;1,0>:ud   6144:uw           {I@5}
(W)     add (1|M0)               r84.0<1>:ud   r80.0<0;1,0>:ud   8192:uw           {I@6}
(W)     add (1|M0)               r85.0<1>:ud   r80.0<0;1,0>:ud   10240:uw          {I@7}
(W)     shr (1|M0)               r8.4<1>:ud    r8.4<0;1,0>:ud    3:w               {I@7}
(W)     add (1|M0)               r86.0<1>:ud   r80.0<0;1,0>:ud   12288:uw          {I@7}
(W)     add (1|M0)               r87.0<1>:ud   r80.0<0;1,0>:ud   14336:uw          {I@7}
(W)     shl (1|M0)               r8.6<1>:d     r8.4<0;1,0>:d     3:w               {I@3}
(W)     mov (1|M0)               r8.5<1>:d     0:w
// r9 lane 0-7, r10 key index of the next batch's weights, r11/r12 weight address of the next A/B batch.
        and (8|M0)               r9.0<1>:d     r50.0<1;1,0>:d    7:w
// r35: each lane's key offset for the look-ahead gather (keys are 2048 bytes apart)
        shl (8|M0)               r35.0<1>:d    r9.0<1;1,0>:d     11:w              {I@1}
(W)     add (1|M0)               r8.6<1>:d     r43.0<0;1,0>:d    -r8.6<0;1,0>:d    {I@3}
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:ud
        mov (8|M0)               r10.0<1>:d    r9.0<1;1,0>:d                       {I@3}
        shl (8|M0)               r11.0<1>:d    r9.0<1;1,0>:d     2:w               {I@4}
        add (8|M0)               r13.0<1>:d    r9.0<1;1,0>:d     r45.0<0;1,0>:d    {I@5}
(W)     add (1|M0)               r8.6<1>:d     r8.6<0;1,0>:d     8:w               {I@5}
(W)     mov (1|M0)               a0.2<1>:ud    r6.4<0;1,0>:ud
        add (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    64:w              {I@4}
        shl (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    2:w               {I@4}
(f0.1)  sel (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    r13.0<1;1,0>:d    {I@1}
        add (8|M0)               r12.0<1>:d    r11.0<1;1,0>:d    32:w              {I@1}
// load batch 0 into A
        cmp (8|M0)    (lt)f1.0   null<1>:d     r10.0<1;1,0>:d    r43.0<0;1,0>:d    {I@3}
        add (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    8:w
(W&f0.1) jmpi                                L90000
(f1.0)  send.ugm (8|M0)          r104     r11     null:0  a0.2        0x22100500           {ExBSO,A@1,$8} // load.ugm.d32.a32.bss[a0.2]
(W)     jmpi                                 L90016
L90000:
(f1.0)  send.slm (8|M0)          r104     r11     null:0  0x0            0x02100500           {A@1,$8} // load.slm.d32.a32
L90016:
(W)     sel (1|M0)    (lt)f0.0   r106.0<1>:ud  r80.0<0;1,0>:ud   r8.3<0;1,0>:ud    {A@1}
(W)     sel (1|M0)    (lt)f0.0   r107.0<1>:ud  r81.0<0;1,0>:ud   r8.3<0;1,0>:ud
(W)     sel (1|M0)    (lt)f0.0   r108.0<1>:ud  r82.0<0;1,0>:ud   r8.3<0;1,0>:ud
(W)     sel (1|M0)    (lt)f0.0   r109.0<1>:ud  r83.0<0;1,0>:ud   r8.3<0;1,0>:ud
(W)     sel (1|M0)    (lt)f0.0   r110.0<1>:ud  r84.0<0;1,0>:ud   r8.3<0;1,0>:ud
(W)     sel (1|M0)    (lt)f0.0   r111.0<1>:ud  r85.0<0;1,0>:ud   r8.3<0;1,0>:ud
(W)     sel (1|M0)    (lt)f0.0   r112.0<1>:ud  r86.0<0;1,0>:ud   r8.3<0;1,0>:ud
(W)     sel (1|M0)    (lt)f0.0   r113.0<1>:ud  r87.0<0;1,0>:ud   r8.3<0;1,0>:ud
(W)     add (1|M0)               r80.0<1>:ud   r80.0<0;1,0>:ud   16384:uw          {I@7}
(W)     add (1|M0)               r81.0<1>:ud   r81.0<0;1,0>:ud   16384:uw          {I@7}
(W)     send.ugm (1|M0)          r88      r106    null:0  a0.0        0x2210B500           {ExBSO,A@1,$0} // load.ugm.d32x4t.a32.bss[a0.0]
(W)     add (1|M0)               r82.0<1>:ud   r82.0<0;1,0>:ud   16384:uw          {I@7}
(W)     send.ugm (1|M0)          r89      r107    null:0  a0.0        0x2210B500           {ExBSO,A@1,$1} // load.ugm.d32x4t.a32.bss[a0.0]
(W)     add (1|M0)               r83.0<1>:ud   r83.0<0;1,0>:ud   16384:uw          {I@7}
(W)     send.ugm (1|M0)          r90      r108    null:0  a0.0        0x2210B500           {ExBSO,A@1,$2} // load.ugm.d32x4t.a32.bss[a0.0]
(W)     add (1|M0)               r84.0<1>:ud   r84.0<0;1,0>:ud   16384:uw          {I@7}
(W)     send.ugm (1|M0)          r91      r109    null:0  a0.0        0x2210B500           {ExBSO,A@1,$3} // load.ugm.d32x4t.a32.bss[a0.0]
(W)     add (1|M0)               r85.0<1>:ud   r85.0<0;1,0>:ud   16384:uw          {I@7}
(W)     send.ugm (1|M0)          r92      r110    null:0  a0.0        0x2210B500           {ExBSO,A@1,$4} // load.ugm.d32x4t.a32.bss[a0.0]
(W)     add (1|M0)               r86.0<1>:ud   r86.0<0;1,0>:ud   16384:uw          {I@7}
(W)     send.ugm (1|M0)          r93      r111    null:0  a0.0        0x2210B500           {ExBSO,A@1,$5} // load.ugm.d32x4t.a32.bss[a0.0]
(W)     add (1|M0)               r87.0<1>:ud   r87.0<0;1,0>:ud   16384:uw          {I@7}
(W)     send.ugm (1|M0)          r94      r112    null:0  a0.0        0x2210B500           {ExBSO,A@1,$6} // load.ugm.d32x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r95      r113    null:0  a0.0        0x2210B500           {ExBSO,A@1,$7} // load.ugm.d32x4t.a32.bss[a0.0]
        mov (8|M0)               acc0.0<1>:f   0.0:f
        sync.nop                             null                             {$8.src}
        add (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    64:w
L90032:
// batch in A: load the next one into B, then add A
        sync.allwr                           ($0,$1,$2,$3,$4,$5,$6,$7,$8)
(W)     add (1|M0)               r8.5<1>:d     r8.5<0;1,0>:d     1:w               {A@1}
(W)     cmp (8|M0)    (ge)f1.1   null<1>:d     r8.5<0;1,0>:d     r8.4<0;1,0>:d     {I@1}
(W&f1.1) jmpi                                L90272
        cmp (8|M0)    (lt)f1.0   null<1>:d     r10.0<1;1,0>:d    r43.0<0;1,0>:d    {A@1}
        add (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    8:w
(W&f0.1) jmpi                                L90064
(f1.0)  send.ugm (8|M0)          r105     r12     null:0  a0.2        0x22100500           {ExBSO,A@1,$0} // load.ugm.d32.a32.bss[a0.2]
(W)     jmpi                                 L90080
L90064:
(f1.0)  send.slm (8|M0)          r105     r12     null:0  0x0            0x02100500           {A@1,$0} // load.slm.d32.a32
L90080:
(W)     sel (1|M0)    (lt)f0.0   r114.0<1>:ud  r80.0<0;1,0>:ud   r8.3<0;1,0>:ud    {A@1}
(W)     sel (1|M0)    (lt)f0.0   r115.0<1>:ud  r81.0<0;1,0>:ud   r8.3<0;1,0>:ud
(W)     sel (1|M0)    (lt)f0.0   r116.0<1>:ud  r82.0<0;1,0>:ud   r8.3<0;1,0>:ud
(W)     sel (1|M0)    (lt)f0.0   r117.0<1>:ud  r83.0<0;1,0>:ud   r8.3<0;1,0>:ud
(W)     sel (1|M0)    (lt)f0.0   r118.0<1>:ud  r84.0<0;1,0>:ud   r8.3<0;1,0>:ud
(W)     sel (1|M0)    (lt)f0.0   r119.0<1>:ud  r85.0<0;1,0>:ud   r8.3<0;1,0>:ud
(W)     sel (1|M0)    (lt)f0.0   r120.0<1>:ud  r86.0<0;1,0>:ud   r8.3<0;1,0>:ud
(W)     sel (1|M0)    (lt)f0.0   r121.0<1>:ud  r87.0<0;1,0>:ud   r8.3<0;1,0>:ud
(W)     add (1|M0)               r80.0<1>:ud   r80.0<0;1,0>:ud   16384:uw          {I@7}
(W)     add (1|M0)               r81.0<1>:ud   r81.0<0;1,0>:ud   16384:uw          {I@7}
(W)     send.ugm (1|M0)          r96      r114    null:0  a0.0        0x2210B500           {ExBSO,A@1,$8} // load.ugm.d32x4t.a32.bss[a0.0]
(W)     add (1|M0)               r82.0<1>:ud   r82.0<0;1,0>:ud   16384:uw          {I@7}
(W)     send.ugm (1|M0)          r97      r115    null:0  a0.0        0x2210B500           {ExBSO,A@1,$9} // load.ugm.d32x4t.a32.bss[a0.0]
(W)     add (1|M0)               r83.0<1>:ud   r83.0<0;1,0>:ud   16384:uw          {I@7}
(W)     send.ugm (1|M0)          r98      r116    null:0  a0.0        0x2210B500           {ExBSO,A@1,$10} // load.ugm.d32x4t.a32.bss[a0.0]
(W)     add (1|M0)               r84.0<1>:ud   r84.0<0;1,0>:ud   16384:uw          {I@7}
(W)     send.ugm (1|M0)          r99      r117    null:0  a0.0        0x2210B500           {ExBSO,A@1,$11} // load.ugm.d32x4t.a32.bss[a0.0]
(W)     add (1|M0)               r85.0<1>:ud   r85.0<0;1,0>:ud   16384:uw          {I@7}
(W)     send.ugm (1|M0)          r100     r118    null:0  a0.0        0x2210B500           {ExBSO,A@1,$12} // load.ugm.d32x4t.a32.bss[a0.0]
(W)     add (1|M0)               r86.0<1>:ud   r86.0<0;1,0>:ud   16384:uw          {I@7}
(W)     send.ugm (1|M0)          r101     r119    null:0  a0.0        0x2210B500           {ExBSO,A@1,$13} // load.ugm.d32x4t.a32.bss[a0.0]
(W)     add (1|M0)               r87.0<1>:ud   r87.0<0;1,0>:ud   16384:uw          {I@7}
(W)     send.ugm (1|M0)          r102     r120    null:0  a0.0        0x2210B500           {ExBSO,A@1,$14} // load.ugm.d32x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r103     r121    null:0  a0.0        0x2210B500           {ExBSO,A@1,$15} // load.ugm.d32x4t.a32.bss[a0.0]
        sync.nop                             null                             {$0.src}
        add (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    64:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r88.0<1;0>:bf     r104.0<0>:f      {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r89.0<1;0>:bf     r104.1<0>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r90.0<1;0>:bf     r104.2<0>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r91.0<1;0>:bf     r104.3<0>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r92.0<1;0>:bf     r104.4<0>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r93.0<1;0>:bf     r104.5<0>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r94.0<1;0>:bf     r104.6<0>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r95.0<1;0>:bf     r104.7<0>:f
        sync.nop                             null                             {$8.src}
(W)     jmpi                                 L90144
L90272:
// A held the last batch
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r88.0<1;0>:bf     r104.0<0>:f      {A@1}
(W)     cmp (8|M0)    (le)f1.1   null<1>:d     r8.6<0;1,0>:d     1:w
(W&f1.1) jmpi                                L91400
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r89.0<1;0>:bf     r104.1<0>:f
(W)     cmp (8|M0)    (le)f1.1   null<1>:d     r8.6<0;1,0>:d     2:w
(W&f1.1) jmpi                                L91400
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r90.0<1;0>:bf     r104.2<0>:f
(W)     cmp (8|M0)    (le)f1.1   null<1>:d     r8.6<0;1,0>:d     3:w
(W&f1.1) jmpi                                L91400
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r91.0<1;0>:bf     r104.3<0>:f
(W)     cmp (8|M0)    (le)f1.1   null<1>:d     r8.6<0;1,0>:d     4:w
(W&f1.1) jmpi                                L91400
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r92.0<1;0>:bf     r104.4<0>:f
(W)     cmp (8|M0)    (le)f1.1   null<1>:d     r8.6<0;1,0>:d     5:w
(W&f1.1) jmpi                                L91400
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r93.0<1;0>:bf     r104.5<0>:f
(W)     cmp (8|M0)    (le)f1.1   null<1>:d     r8.6<0;1,0>:d     6:w
(W&f1.1) jmpi                                L91400
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r94.0<1;0>:bf     r104.6<0>:f
(W)     cmp (8|M0)    (le)f1.1   null<1>:d     r8.6<0;1,0>:d     7:w
(W&f1.1) jmpi                                L91400
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r95.0<1;0>:bf     r104.7<0>:f
(W)     jmpi                                 L91400
L90144:
// batch in B: load the next one into A, then add B
        sync.allwr                           ($0,$8,$9,$10,$11,$12,$13,$14,$15)
(W)     add (1|M0)               r8.5<1>:d     r8.5<0;1,0>:d     1:w               {A@1}
(W)     cmp (8|M0)    (ge)f1.1   null<1>:d     r8.5<0;1,0>:d     r8.4<0;1,0>:d     {I@1}
(W&f1.1) jmpi                                L90336
        cmp (8|M0)    (lt)f1.0   null<1>:d     r10.0<1;1,0>:d    r43.0<0;1,0>:d    {A@1}
        add (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    8:w
(W&f0.1) jmpi                                L90176
(f1.0)  send.ugm (8|M0)          r104     r11     null:0  a0.2        0x22100500           {ExBSO,A@1,$8} // load.ugm.d32.a32.bss[a0.2]
(W)     jmpi                                 L90192
L90176:
(f1.0)  send.slm (8|M0)          r104     r11     null:0  0x0            0x02100500           {A@1,$8} // load.slm.d32.a32
L90192:
(W)     sel (1|M0)    (lt)f0.0   r106.0<1>:ud  r80.0<0;1,0>:ud   r8.3<0;1,0>:ud    {A@1}
(W)     sel (1|M0)    (lt)f0.0   r107.0<1>:ud  r81.0<0;1,0>:ud   r8.3<0;1,0>:ud
(W)     sel (1|M0)    (lt)f0.0   r108.0<1>:ud  r82.0<0;1,0>:ud   r8.3<0;1,0>:ud
(W)     sel (1|M0)    (lt)f0.0   r109.0<1>:ud  r83.0<0;1,0>:ud   r8.3<0;1,0>:ud
(W)     sel (1|M0)    (lt)f0.0   r110.0<1>:ud  r84.0<0;1,0>:ud   r8.3<0;1,0>:ud
(W)     sel (1|M0)    (lt)f0.0   r111.0<1>:ud  r85.0<0;1,0>:ud   r8.3<0;1,0>:ud
(W)     sel (1|M0)    (lt)f0.0   r112.0<1>:ud  r86.0<0;1,0>:ud   r8.3<0;1,0>:ud
(W)     sel (1|M0)    (lt)f0.0   r113.0<1>:ud  r87.0<0;1,0>:ud   r8.3<0;1,0>:ud
(W)     add (1|M0)               r80.0<1>:ud   r80.0<0;1,0>:ud   16384:uw          {I@7}
(W)     add (1|M0)               r81.0<1>:ud   r81.0<0;1,0>:ud   16384:uw          {I@7}
(W)     send.ugm (1|M0)          r88      r106    null:0  a0.0        0x2210B500           {ExBSO,A@1,$0} // load.ugm.d32x4t.a32.bss[a0.0]
(W)     add (1|M0)               r82.0<1>:ud   r82.0<0;1,0>:ud   16384:uw          {I@7}
(W)     send.ugm (1|M0)          r89      r107    null:0  a0.0        0x2210B500           {ExBSO,A@1,$1} // load.ugm.d32x4t.a32.bss[a0.0]
(W)     add (1|M0)               r83.0<1>:ud   r83.0<0;1,0>:ud   16384:uw          {I@7}
(W)     send.ugm (1|M0)          r90      r108    null:0  a0.0        0x2210B500           {ExBSO,A@1,$2} // load.ugm.d32x4t.a32.bss[a0.0]
(W)     add (1|M0)               r84.0<1>:ud   r84.0<0;1,0>:ud   16384:uw          {I@7}
(W)     send.ugm (1|M0)          r91      r109    null:0  a0.0        0x2210B500           {ExBSO,A@1,$3} // load.ugm.d32x4t.a32.bss[a0.0]
(W)     add (1|M0)               r85.0<1>:ud   r85.0<0;1,0>:ud   16384:uw          {I@7}
(W)     send.ugm (1|M0)          r92      r110    null:0  a0.0        0x2210B500           {ExBSO,A@1,$4} // load.ugm.d32x4t.a32.bss[a0.0]
(W)     add (1|M0)               r86.0<1>:ud   r86.0<0;1,0>:ud   16384:uw          {I@7}
(W)     send.ugm (1|M0)          r93      r111    null:0  a0.0        0x2210B500           {ExBSO,A@1,$5} // load.ugm.d32x4t.a32.bss[a0.0]
(W)     add (1|M0)               r87.0<1>:ud   r87.0<0;1,0>:ud   16384:uw          {I@7}
(W)     send.ugm (1|M0)          r94      r112    null:0  a0.0        0x2210B500           {ExBSO,A@1,$6} // load.ugm.d32x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r95      r113    null:0  a0.0        0x2210B500           {ExBSO,A@1,$7} // load.ugm.d32x4t.a32.bss[a0.0]
        sync.nop                             null                             {$8.src}
        add (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    64:w
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r96.0<1;0>:bf     r105.0<0>:f      {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r97.0<1;0>:bf     r105.1<0>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r98.0<1;0>:bf     r105.2<0>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r99.0<1;0>:bf     r105.3<0>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r100.0<1;0>:bf    r105.4<0>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r101.0<1;0>:bf    r105.5<0>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r102.0<1;0>:bf    r105.6<0>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r103.0<1;0>:bf    r105.7<0>:f
        sync.nop                             null                             {$0.src}
(W)     jmpi                                 L90032
L90336:
// B held the last batch
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r96.0<1;0>:bf     r105.0<0>:f      {A@1}
(W)     cmp (8|M0)    (le)f1.1   null<1>:d     r8.6<0;1,0>:d     1:w
(W&f1.1) jmpi                                L91400
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r97.0<1;0>:bf     r105.1<0>:f
(W)     cmp (8|M0)    (le)f1.1   null<1>:d     r8.6<0;1,0>:d     2:w
(W&f1.1) jmpi                                L91400
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r98.0<1;0>:bf     r105.2<0>:f
(W)     cmp (8|M0)    (le)f1.1   null<1>:d     r8.6<0;1,0>:d     3:w
(W&f1.1) jmpi                                L91400
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r99.0<1;0>:bf     r105.3<0>:f
(W)     cmp (8|M0)    (le)f1.1   null<1>:d     r8.6<0;1,0>:d     4:w
(W&f1.1) jmpi                                L91400
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r100.0<1;0>:bf    r105.4<0>:f
(W)     cmp (8|M0)    (le)f1.1   null<1>:d     r8.6<0;1,0>:d     5:w
(W&f1.1) jmpi                                L91400
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r101.0<1;0>:bf    r105.5<0>:f
(W)     cmp (8|M0)    (le)f1.1   null<1>:d     r8.6<0;1,0>:d     6:w
(W&f1.1) jmpi                                L91400
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r102.0<1;0>:bf    r105.6<0>:f
(W)     cmp (8|M0)    (le)f1.1   null<1>:d     r8.6<0;1,0>:d     7:w
(W&f1.1) jmpi                                L91400
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r103.0<1;0>:bf    r105.7<0>:f
L90401:
        mov (8|M0)               r78.0<1>:f    acc0.0<1;1,0>:f
L21712:
        join (8|M0)                          L21728
L21728:
        sync.nop                             null                             {Compacted,$2.src}
        shr (8|M0)               r4.0<1>:ud    r78.0<1;1,0>:ud   16:w               {F@1}
(W)     shl (1|M0)               r5.0<1>:d     r42.1<0;1,0>:d    11:w               {Compacted}
        and (8|M0)               acc0.0<1>:d   r4.0<1;1,0>:d     1:w               {Compacted,I@2}
        add3 (8|M0)              acc2.0<1>:d   r5.0<0;0>:d       r43.2<0;0>:d      r50.0<1>:d       {I@2}
        add3 (8|M0)              r2.0<1>:d     acc0.0<1;0>:d     r78.0<1;0>:d      32767:w
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
        shl (8|M0)               r3.0<1>:d     acc2.0<1;1,0>:d   1:w
        shr (8|M0)               r2.0<1>:ud    r2.0<1;1,0>:ud    16:w               {I@3}
(W)     mov (8|M0)               r127.0<1>:f   r42.0<1;1,0>:f                   {Compacted}
        add (8|M0)               r3.0<1>:d     r5.7<0;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@2}
        sync.nop                             null                             {Compacted,$6.src}
        mov (8|M0)               r7.0<1>:ud    r2.0<2;1,0>:uw                   {I@2}
        send.ugm (8|M0)          null     r3      r7:1    a0.0        0x22000B04           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,F@1}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT} // wr:1+0, rd:0; end of thread
L21928:
(W)     mov (16|M0)              null<1>:ud    0x328D0036:ud
(W)     mov (16|M0)              null<1>:ud    0x34AE48BC:ud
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
