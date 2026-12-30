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
(W)     mov (8|M0)               r83.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.0<1>:d     r83.8<0;1,0>:ub   3:w               {A@1}
(W)     shr (1|M0)               r85.0<1>:ud   r83.8<0;1,0>:ub   2:w              
        mov (8|M0)               r4.0<1>:w     0x76543210:v                              
        sync.nop                             null                             {Compacted,$1.dst}
(W)     and (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     24:w               {Compacted,I@3}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mul (1|M0)               acc0.0<1>:d   r85.0<0;1,0>:d    r5.10<0;1,0>:uw  {Compacted,I@3}
(W)     shl (1|M0)               r86.0<1>:d    r83.6<0;1,0>:d    5:w               {Compacted}
        add (8|M0)               r91.0<1>:d    r3.0<0;1,0>:d     r4.0<1;1,0>:w    {I@3}
(W)     mach (1|M0)              r5.0<1>:d     r85.0<0;1,0>:d    r5.5<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
        add3 (8|M0)              r7.0<1>:d     r5.0<0;0>:d       r86.0<0;0>:d      r91.0<1>:d       {I@2}
(W)     shl (1|M0)               r86.1<1>:d    r83.1<0;1,0>:d    3:w               {Compacted}
        mul (8|M0)               r8.0<1>:ud    r7.0<1;1,0>:ud    0xD4:uw              {I@2}
(W)     add (1|M0)               r6.7<1>:d     r5.4<0;1,0>:d     -r86.1<0;1,0>:d  {I@2}
        add3 (8|M0)              r9.0<1>:d     r6.0<0;0>:d       r8.0<1;0>:d       208:w               {I@2}
(W)     sel (1|M0)    (lt)f0.0   r85.1<1>:ud   r6.7<0;1,0>:ud    0x8:uw              {I@2}
        send.ugm (8|M0)          r2       r9      null:0  a0.0        0x22100B00           {ExBSO,A@2,$3} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
(W)     add (1|M0)               r3.0<1>:d     r85.1<0;1,0>:d    -1:w               {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r86.1<0;1,0>:ud   r5.12<0;1,0>:uw 
(W)     cmp (1|M0)    (ne)f0.1   r3.1<1>:d     r3.0<0;1,0>:d     0:w               {I@2}
(W)     sel (1|M0)    (lt)f0.0   r6.7<1>:ud    r3.0<0;1,0>:ud    0x2:uw             
(W)     sel (1|M0)    (lt)f0.0   r9.0<1>:ud    r3.0<0;1,0>:ud    0x3:uw              {$3.src}
(W)     or (1|M0)                r7.0<1>:d     r86.1<0;1,0>:d    r6.7<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r4.0<1>:d     -r3.1<0;1,0>:d                  
(W)     mach (1|M0)              r88.0<1>:ud   r86.1<0;1,0>:ud   r5.6<0;1,0>:ud  
(W)     or (1|M0)                r5.0<1>:d     r4.0<0;1,0>:d     r86.1<0;1,0>:d   {Compacted,I@2}
(W)     or (1|M0)                r10.0<1>:d    r86.1<0;1,0>:d    r9.0<0;1,0>:d    {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r3.1<1>:ud    r3.0<0;1,0>:ud    0x4:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r5.0<0;1,0>:ud    r5.12<0;1,0>:uw  {I@3}
(W)     mach (1|M0)              r89.0<1>:ud   r5.0<0;1,0>:ud    r5.6<0;1,0>:ud   {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.12<0;1,0>:uw 
(W)     sel (1|M0)    (lt)f0.0   r5.0<1>:ud    r3.0<0;1,0>:ud    0x5:uw             
(W)     or (1|M0)                r4.0<1>:d     r86.1<0;1,0>:d    r3.1<0;1,0>:d    {I@5}
(W)     mach (1|M0)              r95.0<1>:ud   r7.0<0;1,0>:ud    r5.6<0;1,0>:ud   {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r10.0<0;1,0>:ud   r5.12<0;1,0>:uw 
(W)     sel (1|M0)    (lt)f0.0   r7.0<1>:ud    r3.0<0;1,0>:ud    0x6:uw             
(W)     or (1|M0)                r6.7<1>:d     r86.1<0;1,0>:d    r5.0<0;1,0>:d    {I@5}
(W)     mach (1|M0)              r96.0<1>:ud   r10.0<0;1,0>:ud   r5.6<0;1,0>:ud   {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r10.0<1>:ud   r3.0<0;1,0>:ud    0x7:uw             
(W)     or (1|M0)                r9.0<1>:d     r86.1<0;1,0>:d    r7.0<0;1,0>:d    {Compacted,I@4}
(W)     mul (1|M0)               acc0.0<1>:ud  r4.0<0;1,0>:ud    r5.12<0;1,0>:uw 
(W)     or (1|M0)                r11.0<1>:d    r86.1<0;1,0>:d    r10.0<0;1,0>:d   {Compacted,I@3}
(W)     mach (1|M0)              r97.0<1>:ud   r4.0<0;1,0>:ud    r5.6<0;1,0>:ud   {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r6.7<0;1,0>:ud    r5.12<0;1,0>:uw 
(W)     mach (1|M0)              r98.0<1>:ud   r6.7<0;1,0>:ud    r5.6<0;1,0>:ud  
(W)     mul (1|M0)               acc0.0<1>:ud  r9.0<0;1,0>:ud    r5.12<0;1,0>:uw  {I@6}
(W)     mach (1|M0)              r99.0<1>:ud   r9.0<0;1,0>:ud    r5.6<0;1,0>:ud   {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r11.0<0;1,0>:ud   r5.12<0;1,0>:uw  {I@6}
        mov (8|M0)               r104.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r105.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r107.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r108.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r109.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r110.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r111.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r112.0<1>:f   0.0:f                               {Compacted}
(W)     mov (1|M0)               r85.2<1>:d    0:w                              
        add (8|M0)               r87.0<1>:d    r6.0<0;1,0>:d     r8.0<1;1,0>:d    {Compacted}
        add3 (8|M0)              r103.0<1>:d   r6.0<0;0>:d       r8.0<1;0>:d       128:w              
(W)     mach (1|M0)              r100.0<1>:ud  r11.0<0;1,0>:ud   r5.6<0;1,0>:ud   {Compacted}
        mov (8|M0)               r4.0<1>:uw    r2.0<2;1,0>:uw                   {$3.dst}
        mov (8|M0)               r101.0<1>:f   r4.0<1;1,0>:hf                   {I@1}
// The weight loop, by hand. Each lane's half row comes in three gathers of 32 bytes a lane (ql low and high bits for
// quarters 0,2 and 1,3, and qh), instead of eight bytes a lane at a time: a quarter of the cache lines. The fused
// multiply-adds are the compiler's, in its order (k = 128h + 32q + 8o + j, per token h, o, q).
//   r87 lane's row, r101 d, r104-r112 sums of tokens 7..0 (r112 token 0), r88-r100 x rows (elements) of tokens 0..7.
//   r7 x byte base per token (lane), r8 that plus 512h + 32o. r2.0 zero, r125 nibble mask, r3 h, r4 o.
//   r24-r31 ql even, r32-r39 ql odd, r40-r47 qh (shifted two registers down after each o), r48-r49 scales,
//   r50-r57 d * scale by (q, o / 2), r58-r65 the eight weights of a quarter, x: r67-r74, r75-r82, r113-r120, r15-r22.
(W)     mov (1|M0)               r7.0<1>:d     r88.0<0;1,0>:d                   {A@1}
(W)     mov (1|M0)               r7.1<1>:d     r89.0<0;1,0>:d
(W)     mov (1|M0)               r7.2<1>:d     r95.0<0;1,0>:d
(W)     mov (1|M0)               r7.3<1>:d     r96.0<0;1,0>:d
(W)     mov (1|M0)               r7.4<1>:d     r97.0<0;1,0>:d
(W)     mov (1|M0)               r7.5<1>:d     r98.0<0;1,0>:d
(W)     mov (1|M0)               r7.6<1>:d     r99.0<0;1,0>:d
(W)     mov (1|M0)               r7.7<1>:d     r100.0<0;1,0>:d
(W)     shl (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     2:w            {I@1}
(W)     add (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     r5.7<0;1,0>:d  {I@1}
(W)     mov (1|M0)               r12.0<1>:f    0.0:f
(W)     mov (1|M0)               r125.0<1>:ud  0xF0F0F0F:ud
(W)     mov (1|M0)               r3.0<1>:d     0:w
LWH:
(W)     shl (1|M0)               r2.1<1>:d     r3.0<0;1,0>:d     6:w            {A@1}
(W)     shl (1|M0)               r2.2<1>:d     r3.0<0;1,0>:d     5:w
(W)     shl (1|M0)               r2.3<1>:d     r3.0<0;1,0>:d     3:w
(W)     shl (1|M0)               r2.4<1>:d     r3.0<0;1,0>:d     9:w
        add (8|M0)               r121.0<1>:d   r87.0<1;1,0>:d    r2.1<0;1,0>:d  {I@3}
        add (8|M0)               r122.0<1>:d   r121.0<1;1,0>:d   32:uw          {I@1}
        add (8|M0)               r123.0<1>:d   r87.0<1;1,0>:d    r2.2<0;1,0>:d  {I@4}
        add (8|M0)               r123.0<1>:d   r123.0<1;1,0>:d   128:uw         {I@1}
        add (8|M0)               r124.0<1>:d   r87.0<1;1,0>:d    r2.3<0;1,0>:d  {I@5}
        add (8|M0)               r124.0<1>:d   r124.0<1;1,0>:d   192:uw         {I@1}
(W)     add (8|M0)               r8.0<1>:d     r7.0<1;1,0>:d     r2.4<0;1,0>:d  {I@7}
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r24      r121    null:0  a0.0        0x22804500           {ExBSO,A@1,$8}
        send.ugm (8|M0)          r32      r122    null:0  a0.0        0x22804500           {ExBSO,$9}
        send.ugm (8|M0)          r40      r123    null:0  a0.0        0x22804500           {ExBSO,$10}
        send.ugm (8|M0)          r48      r124    null:0  a0.0        0x22201500           {ExBSO,$11}
// d * scale: byte 2q + o / 2 of the eight scales 8h..8h+7.
        mov (8|M0)               r50.0<1>:d    r48.0<4;1,0>:b                   {$11.dst}
        mov (8|M0)               r51.0<1>:d    r48.1<4;1,0>:b
        mov (8|M0)               r52.0<1>:d    r48.2<4;1,0>:b
        mov (8|M0)               r53.0<1>:d    r48.3<4;1,0>:b
        mov (8|M0)               r54.0<1>:d    r49.0<4;1,0>:b
        mov (8|M0)               r55.0<1>:d    r49.1<4;1,0>:b
        mov (8|M0)               r56.0<1>:d    r49.2<4;1,0>:b
        mov (8|M0)               r57.0<1>:d    r49.3<4;1,0>:b
        mov (8|M0)               r50.0<1>:f    r50.0<1;1,0>:d                   {A@1}
        mov (8|M0)               r51.0<1>:f    r51.0<1;1,0>:d                   {A@1}
        mov (8|M0)               r52.0<1>:f    r52.0<1;1,0>:d                   {A@1}
        mov (8|M0)               r53.0<1>:f    r53.0<1;1,0>:d                   {A@1}
        mov (8|M0)               r54.0<1>:f    r54.0<1;1,0>:d                   {A@1}
        mov (8|M0)               r55.0<1>:f    r55.0<1;1,0>:d                   {A@1}
        mov (8|M0)               r56.0<1>:f    r56.0<1;1,0>:d                   {A@1}
        mov (8|M0)               r57.0<1>:f    r57.0<1;1,0>:d                   {A@1}
        mul (8|M0)               r50.0<1>:f    r101.0<1;1,0>:f   r50.0<1;1,0>:f {F@7}
        mul (8|M0)               r51.0<1>:f    r101.0<1;1,0>:f   r51.0<1;1,0>:f {F@7}
        mul (8|M0)               r52.0<1>:f    r101.0<1;1,0>:f   r52.0<1;1,0>:f {F@7}
        mul (8|M0)               r53.0<1>:f    r101.0<1;1,0>:f   r53.0<1;1,0>:f {F@7}
        mul (8|M0)               r54.0<1>:f    r101.0<1;1,0>:f   r54.0<1;1,0>:f {F@7}
        mul (8|M0)               r55.0<1>:f    r101.0<1;1,0>:f   r55.0<1;1,0>:f {F@7}
        mul (8|M0)               r56.0<1>:f    r101.0<1;1,0>:f   r56.0<1;1,0>:f {F@7}
        mul (8|M0)               r57.0<1>:f    r101.0<1;1,0>:f   r57.0<1;1,0>:f {F@7}
(W)     mov (1|M0)               r4.0<1>:d     0:w
LWO:
// The activations of this o for all eight tokens: a lane a token, value j of the eight in register j.
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     add (8|M0)               r9.0<1>:d     r8.0<1;1,0>:d     128:uw         {A@1}
(W)     add (8|M0)               r10.0<1>:d    r8.0<1;1,0>:d     256:uw
(W)     add (8|M0)               r11.0<1>:d    r8.0<1;1,0>:d     384:uw
        send.ugm (8|M0)          r67      r8      null:0  a0.0        0x22804500           {ExBSO,A@1,$4}
        send.ugm (8|M0)          r75      r9      null:0  a0.0        0x22804500           {ExBSO,A@3,$5}
        send.ugm (8|M0)          r113     r10     null:0  a0.0        0x22804500           {ExBSO,A@2,$6}
        send.ugm (8|M0)          r15      r11     null:0  a0.0        0x22804500           {ExBSO,A@1,$7}
// Quarter 0: ql low nibbles of the even bytes, qh bits 0..1. Each byte becomes value - 32 as an int8.
        shl (8|M0)               r102.0<1>:ud  r40.0<1;1,0>:ud   4:w            {$10.dst}
        shl (8|M0)               r84.0<1>:ud   r41.0<1;1,0>:ud   4:w
        and (8|M0)               r102.0<1>:ud  r102.0<1;1,0>:ud  0x30303030:ud  {I@2}
        and (8|M0)               r84.0<1>:ud   r84.0<1;1,0>:ud   0x30303030:ud  {I@2}
        sync.nop                             null                             {$8.dst}
        bfn.0xF8 (8|M0)          r127.0<1>:ud  r24.0<1;0>:ud     r125.0<0;0>:ud    r102.0<1>:ud   {I@2}
        bfn.0xF8 (8|M0)          r106.0<1>:ud  r25.0<1;0>:ud     r125.0<0;0>:ud    r84.0<1>:ud    {I@2}
        add (8|M0)               r127.0<1>:ud  r127.0<1;1,0>:ud  0x60606060:ud  {I@2}
        add (8|M0)               r106.0<1>:ud  r106.0<1;1,0>:ud  0x60606060:ud  {I@2}
        xor (8|M0)               r127.0<1>:ud  r127.0<1;1,0>:ud  0x80808080:ud  {I@2}
        xor (8|M0)               r106.0<1>:ud  r106.0<1;1,0>:ud  0x80808080:ud  {I@2}
        mov (8|M0)               r58.0<1>:d    r127.0<4;1,0>:b                  {I@2}
        mov (8|M0)               r58.0<1>:f    r58.0<1;1,0>:d                   {A@1}
        mov (8|M0)               r59.0<1>:d    r127.1<4;1,0>:b
        mov (8|M0)               r59.0<1>:f    r59.0<1;1,0>:d                   {A@1}
        mov (8|M0)               r60.0<1>:d    r127.2<4;1,0>:b
        mov (8|M0)               r60.0<1>:f    r60.0<1;1,0>:d                   {A@1}
        mov (8|M0)               r61.0<1>:d    r127.3<4;1,0>:b
        mov (8|M0)               r61.0<1>:f    r61.0<1;1,0>:d                   {A@1}
        mov (8|M0)               r62.0<1>:d    r106.0<4;1,0>:b                  {I@3}
        mov (8|M0)               r62.0<1>:f    r62.0<1;1,0>:d                   {A@1}
        mov (8|M0)               r63.0<1>:d    r106.1<4;1,0>:b
        mov (8|M0)               r63.0<1>:f    r63.0<1;1,0>:d                   {A@1}
        mov (8|M0)               r64.0<1>:d    r106.2<4;1,0>:b
        mov (8|M0)               r64.0<1>:f    r64.0<1;1,0>:d                   {A@1}
        mov (8|M0)               r65.0<1>:d    r106.3<4;1,0>:b
        mov (8|M0)               r65.0<1>:f    r65.0<1;1,0>:d                   {A@1}
        sync.nop                             null                             {$4.dst}
        mad (8|M0)               acc0.0<1>:f   r12.0<0;0>:f       r58.0<1;0>:f      r67.0<0>:f     {F@7}
        mad (8|M0)               acc1.0<1>:f   r12.0<0;0>:f       r58.0<1;0>:f      r67.1<0>:f     {F@7}
        mad (8|M0)               acc2.0<1>:f   r12.0<0;0>:f       r58.0<1;0>:f      r67.2<0>:f     {F@7}
        mad (8|M0)               acc3.0<1>:f   r12.0<0;0>:f       r58.0<1;0>:f      r67.3<0>:f     {F@7}
        mad (8|M0)               acc4.0<1>:f    r12.0<0;0>:f       r58.0<1;0>:f      r67.4<0>:f     {F@7}
        mad (8|M0)               acc5.0<1>:f    r12.0<0;0>:f       r58.0<1;0>:f      r67.5<0>:f     {F@7}
        mad (8|M0)               acc6.0<1>:f    r12.0<0;0>:f       r58.0<1;0>:f      r67.6<0>:f     {F@7}
        mad (8|M0)               acc7.0<1>:f    r12.0<0;0>:f       r58.0<1;0>:f      r67.7<0>:f     {F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r59.0<1;0>:f      r68.0<0>:f     {F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r59.0<1;0>:f      r68.1<0>:f     {F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r59.0<1;0>:f      r68.2<0>:f     {F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r59.0<1;0>:f      r68.3<0>:f     {F@7}
        mad (8|M0)               acc4.0<1>:f    acc4.0<1;0>:f      r59.0<1;0>:f      r68.4<0>:f     {F@7}
        mad (8|M0)               acc5.0<1>:f    acc5.0<1;0>:f      r59.0<1;0>:f      r68.5<0>:f     {F@7}
        mad (8|M0)               acc6.0<1>:f    acc6.0<1;0>:f      r59.0<1;0>:f      r68.6<0>:f     {F@7}
        mad (8|M0)               acc7.0<1>:f    acc7.0<1;0>:f      r59.0<1;0>:f      r68.7<0>:f     {F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r60.0<1;0>:f      r69.0<0>:f     {F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r60.0<1;0>:f      r69.1<0>:f     {F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r60.0<1;0>:f      r69.2<0>:f     {F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r60.0<1;0>:f      r69.3<0>:f     {F@7}
        mad (8|M0)               acc4.0<1>:f    acc4.0<1;0>:f      r60.0<1;0>:f      r69.4<0>:f     {F@7}
        mad (8|M0)               acc5.0<1>:f    acc5.0<1;0>:f      r60.0<1;0>:f      r69.5<0>:f     {F@7}
        mad (8|M0)               acc6.0<1>:f    acc6.0<1;0>:f      r60.0<1;0>:f      r69.6<0>:f     {F@7}
        mad (8|M0)               acc7.0<1>:f    acc7.0<1;0>:f      r60.0<1;0>:f      r69.7<0>:f     {F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r61.0<1;0>:f      r70.0<0>:f     {F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r61.0<1;0>:f      r70.1<0>:f     {F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r61.0<1;0>:f      r70.2<0>:f     {F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r61.0<1;0>:f      r70.3<0>:f     {F@7}
        mad (8|M0)               acc4.0<1>:f    acc4.0<1;0>:f      r61.0<1;0>:f      r70.4<0>:f     {F@7}
        mad (8|M0)               acc5.0<1>:f    acc5.0<1;0>:f      r61.0<1;0>:f      r70.5<0>:f     {F@7}
        mad (8|M0)               acc6.0<1>:f    acc6.0<1;0>:f      r61.0<1;0>:f      r70.6<0>:f     {F@7}
        mad (8|M0)               acc7.0<1>:f    acc7.0<1;0>:f      r61.0<1;0>:f      r70.7<0>:f     {F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r62.0<1;0>:f      r71.0<0>:f     {F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r62.0<1;0>:f      r71.1<0>:f     {F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r62.0<1;0>:f      r71.2<0>:f     {F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r62.0<1;0>:f      r71.3<0>:f     {F@7}
        mad (8|M0)               acc4.0<1>:f    acc4.0<1;0>:f      r62.0<1;0>:f      r71.4<0>:f     {F@7}
        mad (8|M0)               acc5.0<1>:f    acc5.0<1;0>:f      r62.0<1;0>:f      r71.5<0>:f     {F@7}
        mad (8|M0)               acc6.0<1>:f    acc6.0<1;0>:f      r62.0<1;0>:f      r71.6<0>:f     {F@7}
        mad (8|M0)               acc7.0<1>:f    acc7.0<1;0>:f      r62.0<1;0>:f      r71.7<0>:f     {F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r63.0<1;0>:f      r72.0<0>:f     {F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r63.0<1;0>:f      r72.1<0>:f     {F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r63.0<1;0>:f      r72.2<0>:f     {F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r63.0<1;0>:f      r72.3<0>:f     {F@7}
        mad (8|M0)               acc4.0<1>:f    acc4.0<1;0>:f      r63.0<1;0>:f      r72.4<0>:f     {F@7}
        mad (8|M0)               acc5.0<1>:f    acc5.0<1;0>:f      r63.0<1;0>:f      r72.5<0>:f     {F@7}
        mad (8|M0)               acc6.0<1>:f    acc6.0<1;0>:f      r63.0<1;0>:f      r72.6<0>:f     {F@7}
        mad (8|M0)               acc7.0<1>:f    acc7.0<1;0>:f      r63.0<1;0>:f      r72.7<0>:f     {F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r64.0<1;0>:f      r73.0<0>:f     {F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r64.0<1;0>:f      r73.1<0>:f     {F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r64.0<1;0>:f      r73.2<0>:f     {F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r64.0<1;0>:f      r73.3<0>:f     {F@7}
        mad (8|M0)               acc4.0<1>:f    acc4.0<1;0>:f      r64.0<1;0>:f      r73.4<0>:f     {F@7}
        mad (8|M0)               acc5.0<1>:f    acc5.0<1;0>:f      r64.0<1;0>:f      r73.5<0>:f     {F@7}
        mad (8|M0)               acc6.0<1>:f    acc6.0<1;0>:f      r64.0<1;0>:f      r73.6<0>:f     {F@7}
        mad (8|M0)               acc7.0<1>:f    acc7.0<1;0>:f      r64.0<1;0>:f      r73.7<0>:f     {F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r65.0<1;0>:f      r74.0<0>:f     {F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r65.0<1;0>:f      r74.1<0>:f     {F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r65.0<1;0>:f      r74.2<0>:f     {F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r65.0<1;0>:f      r74.3<0>:f     {F@7}
        mad (8|M0)               acc4.0<1>:f    acc4.0<1;0>:f      r65.0<1;0>:f      r74.4<0>:f     {F@7}
        mad (8|M0)               acc5.0<1>:f    acc5.0<1;0>:f      r65.0<1;0>:f      r74.5<0>:f     {F@7}
        mad (8|M0)               acc6.0<1>:f    acc6.0<1;0>:f      r65.0<1;0>:f      r74.6<0>:f     {F@7}
        mad (8|M0)               acc7.0<1>:f    acc7.0<1;0>:f      r65.0<1;0>:f      r74.7<0>:f     {F@7}
        mad (8|M0)               r112.0<1>:f   r112.0<1;0>:f     acc0.0<1;0>:f     r50.0<1>:f     {F@7}
        mad (8|M0)               r111.0<1>:f   r111.0<1;0>:f     acc1.0<1;0>:f     r50.0<1>:f     {F@7}
        mad (8|M0)               r110.0<1>:f   r110.0<1;0>:f     acc2.0<1;0>:f     r50.0<1>:f     {F@7}
        mad (8|M0)               r109.0<1>:f   r109.0<1;0>:f     acc3.0<1;0>:f     r50.0<1>:f     {F@7}
        mad (8|M0)               r108.0<1>:f   r108.0<1;0>:f     acc4.0<1;0>:f      r50.0<1>:f     {F@7}
        mad (8|M0)               r107.0<1>:f   r107.0<1;0>:f     acc5.0<1;0>:f      r50.0<1>:f     {F@7}
        mad (8|M0)               r105.0<1>:f   r105.0<1;0>:f     acc6.0<1;0>:f      r50.0<1>:f     {F@7}
        mad (8|M0)               r104.0<1>:f   r104.0<1;0>:f     acc7.0<1;0>:f      r50.0<1>:f     {F@7}
// Quarter 1: ql low nibbles of the odd bytes, qh bits 2..3.
        shl (8|M0)               r102.0<1>:ud  r40.0<1;1,0>:ud   2:w
        shl (8|M0)               r84.0<1>:ud   r41.0<1;1,0>:ud   2:w
        and (8|M0)               r102.0<1>:ud  r102.0<1;1,0>:ud  0x30303030:ud  {I@2}
        and (8|M0)               r84.0<1>:ud   r84.0<1;1,0>:ud   0x30303030:ud  {I@2}
        sync.nop                             null                             {$9.dst}
        bfn.0xF8 (8|M0)          r127.0<1>:ud  r32.0<1;0>:ud     r125.0<0;0>:ud    r102.0<1>:ud   {I@2}
        bfn.0xF8 (8|M0)          r106.0<1>:ud  r33.0<1;0>:ud     r125.0<0;0>:ud    r84.0<1>:ud    {I@2}
        add (8|M0)               r127.0<1>:ud  r127.0<1;1,0>:ud  0x60606060:ud  {I@2}
        add (8|M0)               r106.0<1>:ud  r106.0<1;1,0>:ud  0x60606060:ud  {I@2}
        xor (8|M0)               r127.0<1>:ud  r127.0<1;1,0>:ud  0x80808080:ud  {I@2}
        xor (8|M0)               r106.0<1>:ud  r106.0<1;1,0>:ud  0x80808080:ud  {I@2}
        mov (8|M0)               r58.0<1>:d    r127.0<4;1,0>:b                  {I@2}
        mov (8|M0)               r58.0<1>:f    r58.0<1;1,0>:d                   {A@1}
        mov (8|M0)               r59.0<1>:d    r127.1<4;1,0>:b
        mov (8|M0)               r59.0<1>:f    r59.0<1;1,0>:d                   {A@1}
        mov (8|M0)               r60.0<1>:d    r127.2<4;1,0>:b
        mov (8|M0)               r60.0<1>:f    r60.0<1;1,0>:d                   {A@1}
        mov (8|M0)               r61.0<1>:d    r127.3<4;1,0>:b
        mov (8|M0)               r61.0<1>:f    r61.0<1;1,0>:d                   {A@1}
        mov (8|M0)               r62.0<1>:d    r106.0<4;1,0>:b                  {I@3}
        mov (8|M0)               r62.0<1>:f    r62.0<1;1,0>:d                   {A@1}
        mov (8|M0)               r63.0<1>:d    r106.1<4;1,0>:b
        mov (8|M0)               r63.0<1>:f    r63.0<1;1,0>:d                   {A@1}
        mov (8|M0)               r64.0<1>:d    r106.2<4;1,0>:b
        mov (8|M0)               r64.0<1>:f    r64.0<1;1,0>:d                   {A@1}
        mov (8|M0)               r65.0<1>:d    r106.3<4;1,0>:b
        mov (8|M0)               r65.0<1>:f    r65.0<1;1,0>:d                   {A@1}
        sync.nop                             null                             {$5.dst}
        mad (8|M0)               acc0.0<1>:f   r12.0<0;0>:f       r58.0<1;0>:f      r75.0<0>:f     {F@7}
        mad (8|M0)               acc1.0<1>:f   r12.0<0;0>:f       r58.0<1;0>:f      r75.1<0>:f     {F@7}
        mad (8|M0)               acc2.0<1>:f   r12.0<0;0>:f       r58.0<1;0>:f      r75.2<0>:f     {F@7}
        mad (8|M0)               acc3.0<1>:f   r12.0<0;0>:f       r58.0<1;0>:f      r75.3<0>:f     {F@7}
        mad (8|M0)               acc4.0<1>:f    r12.0<0;0>:f       r58.0<1;0>:f      r75.4<0>:f     {F@7}
        mad (8|M0)               acc5.0<1>:f    r12.0<0;0>:f       r58.0<1;0>:f      r75.5<0>:f     {F@7}
        mad (8|M0)               acc6.0<1>:f    r12.0<0;0>:f       r58.0<1;0>:f      r75.6<0>:f     {F@7}
        mad (8|M0)               acc7.0<1>:f    r12.0<0;0>:f       r58.0<1;0>:f      r75.7<0>:f     {F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r59.0<1;0>:f      r76.0<0>:f     {F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r59.0<1;0>:f      r76.1<0>:f     {F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r59.0<1;0>:f      r76.2<0>:f     {F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r59.0<1;0>:f      r76.3<0>:f     {F@7}
        mad (8|M0)               acc4.0<1>:f    acc4.0<1;0>:f      r59.0<1;0>:f      r76.4<0>:f     {F@7}
        mad (8|M0)               acc5.0<1>:f    acc5.0<1;0>:f      r59.0<1;0>:f      r76.5<0>:f     {F@7}
        mad (8|M0)               acc6.0<1>:f    acc6.0<1;0>:f      r59.0<1;0>:f      r76.6<0>:f     {F@7}
        mad (8|M0)               acc7.0<1>:f    acc7.0<1;0>:f      r59.0<1;0>:f      r76.7<0>:f     {F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r60.0<1;0>:f      r77.0<0>:f     {F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r60.0<1;0>:f      r77.1<0>:f     {F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r60.0<1;0>:f      r77.2<0>:f     {F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r60.0<1;0>:f      r77.3<0>:f     {F@7}
        mad (8|M0)               acc4.0<1>:f    acc4.0<1;0>:f      r60.0<1;0>:f      r77.4<0>:f     {F@7}
        mad (8|M0)               acc5.0<1>:f    acc5.0<1;0>:f      r60.0<1;0>:f      r77.5<0>:f     {F@7}
        mad (8|M0)               acc6.0<1>:f    acc6.0<1;0>:f      r60.0<1;0>:f      r77.6<0>:f     {F@7}
        mad (8|M0)               acc7.0<1>:f    acc7.0<1;0>:f      r60.0<1;0>:f      r77.7<0>:f     {F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r61.0<1;0>:f      r78.0<0>:f     {F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r61.0<1;0>:f      r78.1<0>:f     {F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r61.0<1;0>:f      r78.2<0>:f     {F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r61.0<1;0>:f      r78.3<0>:f     {F@7}
        mad (8|M0)               acc4.0<1>:f    acc4.0<1;0>:f      r61.0<1;0>:f      r78.4<0>:f     {F@7}
        mad (8|M0)               acc5.0<1>:f    acc5.0<1;0>:f      r61.0<1;0>:f      r78.5<0>:f     {F@7}
        mad (8|M0)               acc6.0<1>:f    acc6.0<1;0>:f      r61.0<1;0>:f      r78.6<0>:f     {F@7}
        mad (8|M0)               acc7.0<1>:f    acc7.0<1;0>:f      r61.0<1;0>:f      r78.7<0>:f     {F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r62.0<1;0>:f      r79.0<0>:f     {F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r62.0<1;0>:f      r79.1<0>:f     {F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r62.0<1;0>:f      r79.2<0>:f     {F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r62.0<1;0>:f      r79.3<0>:f     {F@7}
        mad (8|M0)               acc4.0<1>:f    acc4.0<1;0>:f      r62.0<1;0>:f      r79.4<0>:f     {F@7}
        mad (8|M0)               acc5.0<1>:f    acc5.0<1;0>:f      r62.0<1;0>:f      r79.5<0>:f     {F@7}
        mad (8|M0)               acc6.0<1>:f    acc6.0<1;0>:f      r62.0<1;0>:f      r79.6<0>:f     {F@7}
        mad (8|M0)               acc7.0<1>:f    acc7.0<1;0>:f      r62.0<1;0>:f      r79.7<0>:f     {F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r63.0<1;0>:f      r80.0<0>:f     {F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r63.0<1;0>:f      r80.1<0>:f     {F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r63.0<1;0>:f      r80.2<0>:f     {F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r63.0<1;0>:f      r80.3<0>:f     {F@7}
        mad (8|M0)               acc4.0<1>:f    acc4.0<1;0>:f      r63.0<1;0>:f      r80.4<0>:f     {F@7}
        mad (8|M0)               acc5.0<1>:f    acc5.0<1;0>:f      r63.0<1;0>:f      r80.5<0>:f     {F@7}
        mad (8|M0)               acc6.0<1>:f    acc6.0<1;0>:f      r63.0<1;0>:f      r80.6<0>:f     {F@7}
        mad (8|M0)               acc7.0<1>:f    acc7.0<1;0>:f      r63.0<1;0>:f      r80.7<0>:f     {F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r64.0<1;0>:f      r81.0<0>:f     {F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r64.0<1;0>:f      r81.1<0>:f     {F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r64.0<1;0>:f      r81.2<0>:f     {F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r64.0<1;0>:f      r81.3<0>:f     {F@7}
        mad (8|M0)               acc4.0<1>:f    acc4.0<1;0>:f      r64.0<1;0>:f      r81.4<0>:f     {F@7}
        mad (8|M0)               acc5.0<1>:f    acc5.0<1;0>:f      r64.0<1;0>:f      r81.5<0>:f     {F@7}
        mad (8|M0)               acc6.0<1>:f    acc6.0<1;0>:f      r64.0<1;0>:f      r81.6<0>:f     {F@7}
        mad (8|M0)               acc7.0<1>:f    acc7.0<1;0>:f      r64.0<1;0>:f      r81.7<0>:f     {F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r65.0<1;0>:f      r82.0<0>:f     {F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r65.0<1;0>:f      r82.1<0>:f     {F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r65.0<1;0>:f      r82.2<0>:f     {F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r65.0<1;0>:f      r82.3<0>:f     {F@7}
        mad (8|M0)               acc4.0<1>:f    acc4.0<1;0>:f      r65.0<1;0>:f      r82.4<0>:f     {F@7}
        mad (8|M0)               acc5.0<1>:f    acc5.0<1;0>:f      r65.0<1;0>:f      r82.5<0>:f     {F@7}
        mad (8|M0)               acc6.0<1>:f    acc6.0<1;0>:f      r65.0<1;0>:f      r82.6<0>:f     {F@7}
        mad (8|M0)               acc7.0<1>:f    acc7.0<1;0>:f      r65.0<1;0>:f      r82.7<0>:f     {F@7}
        mad (8|M0)               r112.0<1>:f   r112.0<1;0>:f     acc0.0<1;0>:f     r52.0<1>:f     {F@7}
        mad (8|M0)               r111.0<1>:f   r111.0<1;0>:f     acc1.0<1;0>:f     r52.0<1>:f     {F@7}
        mad (8|M0)               r110.0<1>:f   r110.0<1;0>:f     acc2.0<1;0>:f     r52.0<1>:f     {F@7}
        mad (8|M0)               r109.0<1>:f   r109.0<1;0>:f     acc3.0<1;0>:f     r52.0<1>:f     {F@7}
        mad (8|M0)               r108.0<1>:f   r108.0<1;0>:f     acc4.0<1;0>:f      r52.0<1>:f     {F@7}
        mad (8|M0)               r107.0<1>:f   r107.0<1;0>:f     acc5.0<1;0>:f      r52.0<1>:f     {F@7}
        mad (8|M0)               r105.0<1>:f   r105.0<1;0>:f     acc6.0<1;0>:f      r52.0<1>:f     {F@7}
        mad (8|M0)               r104.0<1>:f   r104.0<1;0>:f     acc7.0<1;0>:f      r52.0<1>:f     {F@7}
// Quarter 2: ql high nibbles of the even bytes, qh bits 4..5.
        shr (8|M0)               r127.0<1>:ud  r24.0<1;1,0>:ud   4:w
        shr (8|M0)               r106.0<1>:ud  r25.0<1;1,0>:ud   4:w
        and (8|M0)               r102.0<1>:ud  r40.0<1;1,0>:ud   0x30303030:ud
        and (8|M0)               r84.0<1>:ud   r41.0<1;1,0>:ud   0x30303030:ud
        bfn.0xF8 (8|M0)          r127.0<1>:ud  r127.0<1;0>:ud    r125.0<0;0>:ud    r102.0<1>:ud   {I@2}
        bfn.0xF8 (8|M0)          r106.0<1>:ud  r106.0<1;0>:ud    r125.0<0;0>:ud    r84.0<1>:ud    {I@2}
        add (8|M0)               r127.0<1>:ud  r127.0<1;1,0>:ud  0x60606060:ud  {I@2}
        add (8|M0)               r106.0<1>:ud  r106.0<1;1,0>:ud  0x60606060:ud  {I@2}
        xor (8|M0)               r127.0<1>:ud  r127.0<1;1,0>:ud  0x80808080:ud  {I@2}
        xor (8|M0)               r106.0<1>:ud  r106.0<1;1,0>:ud  0x80808080:ud  {I@2}
        mov (8|M0)               r58.0<1>:d    r127.0<4;1,0>:b                  {I@2}
        mov (8|M0)               r58.0<1>:f    r58.0<1;1,0>:d                   {A@1}
        mov (8|M0)               r59.0<1>:d    r127.1<4;1,0>:b
        mov (8|M0)               r59.0<1>:f    r59.0<1;1,0>:d                   {A@1}
        mov (8|M0)               r60.0<1>:d    r127.2<4;1,0>:b
        mov (8|M0)               r60.0<1>:f    r60.0<1;1,0>:d                   {A@1}
        mov (8|M0)               r61.0<1>:d    r127.3<4;1,0>:b
        mov (8|M0)               r61.0<1>:f    r61.0<1;1,0>:d                   {A@1}
        mov (8|M0)               r62.0<1>:d    r106.0<4;1,0>:b                  {I@3}
        mov (8|M0)               r62.0<1>:f    r62.0<1;1,0>:d                   {A@1}
        mov (8|M0)               r63.0<1>:d    r106.1<4;1,0>:b
        mov (8|M0)               r63.0<1>:f    r63.0<1;1,0>:d                   {A@1}
        mov (8|M0)               r64.0<1>:d    r106.2<4;1,0>:b
        mov (8|M0)               r64.0<1>:f    r64.0<1;1,0>:d                   {A@1}
        mov (8|M0)               r65.0<1>:d    r106.3<4;1,0>:b
        mov (8|M0)               r65.0<1>:f    r65.0<1;1,0>:d                   {A@1}
        sync.nop                             null                             {$6.dst}
        mad (8|M0)               acc0.0<1>:f   r12.0<0;0>:f       r58.0<1;0>:f      r113.0<0>:f    {F@7}
        mad (8|M0)               acc1.0<1>:f   r12.0<0;0>:f       r58.0<1;0>:f      r113.1<0>:f    {F@7}
        mad (8|M0)               acc2.0<1>:f   r12.0<0;0>:f       r58.0<1;0>:f      r113.2<0>:f    {F@7}
        mad (8|M0)               acc3.0<1>:f   r12.0<0;0>:f       r58.0<1;0>:f      r113.3<0>:f    {F@7}
        mad (8|M0)               acc4.0<1>:f    r12.0<0;0>:f       r58.0<1;0>:f      r113.4<0>:f    {F@7}
        mad (8|M0)               acc5.0<1>:f    r12.0<0;0>:f       r58.0<1;0>:f      r113.5<0>:f    {F@7}
        mad (8|M0)               acc6.0<1>:f    r12.0<0;0>:f       r58.0<1;0>:f      r113.6<0>:f    {F@7}
        mad (8|M0)               acc7.0<1>:f    r12.0<0;0>:f       r58.0<1;0>:f      r113.7<0>:f    {F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r59.0<1;0>:f      r114.0<0>:f    {F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r59.0<1;0>:f      r114.1<0>:f    {F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r59.0<1;0>:f      r114.2<0>:f    {F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r59.0<1;0>:f      r114.3<0>:f    {F@7}
        mad (8|M0)               acc4.0<1>:f    acc4.0<1;0>:f      r59.0<1;0>:f      r114.4<0>:f    {F@7}
        mad (8|M0)               acc5.0<1>:f    acc5.0<1;0>:f      r59.0<1;0>:f      r114.5<0>:f    {F@7}
        mad (8|M0)               acc6.0<1>:f    acc6.0<1;0>:f      r59.0<1;0>:f      r114.6<0>:f    {F@7}
        mad (8|M0)               acc7.0<1>:f    acc7.0<1;0>:f      r59.0<1;0>:f      r114.7<0>:f    {F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r60.0<1;0>:f      r115.0<0>:f    {F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r60.0<1;0>:f      r115.1<0>:f    {F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r60.0<1;0>:f      r115.2<0>:f    {F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r60.0<1;0>:f      r115.3<0>:f    {F@7}
        mad (8|M0)               acc4.0<1>:f    acc4.0<1;0>:f      r60.0<1;0>:f      r115.4<0>:f    {F@7}
        mad (8|M0)               acc5.0<1>:f    acc5.0<1;0>:f      r60.0<1;0>:f      r115.5<0>:f    {F@7}
        mad (8|M0)               acc6.0<1>:f    acc6.0<1;0>:f      r60.0<1;0>:f      r115.6<0>:f    {F@7}
        mad (8|M0)               acc7.0<1>:f    acc7.0<1;0>:f      r60.0<1;0>:f      r115.7<0>:f    {F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r61.0<1;0>:f      r116.0<0>:f    {F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r61.0<1;0>:f      r116.1<0>:f    {F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r61.0<1;0>:f      r116.2<0>:f    {F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r61.0<1;0>:f      r116.3<0>:f    {F@7}
        mad (8|M0)               acc4.0<1>:f    acc4.0<1;0>:f      r61.0<1;0>:f      r116.4<0>:f    {F@7}
        mad (8|M0)               acc5.0<1>:f    acc5.0<1;0>:f      r61.0<1;0>:f      r116.5<0>:f    {F@7}
        mad (8|M0)               acc6.0<1>:f    acc6.0<1;0>:f      r61.0<1;0>:f      r116.6<0>:f    {F@7}
        mad (8|M0)               acc7.0<1>:f    acc7.0<1;0>:f      r61.0<1;0>:f      r116.7<0>:f    {F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r62.0<1;0>:f      r117.0<0>:f    {F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r62.0<1;0>:f      r117.1<0>:f    {F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r62.0<1;0>:f      r117.2<0>:f    {F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r62.0<1;0>:f      r117.3<0>:f    {F@7}
        mad (8|M0)               acc4.0<1>:f    acc4.0<1;0>:f      r62.0<1;0>:f      r117.4<0>:f    {F@7}
        mad (8|M0)               acc5.0<1>:f    acc5.0<1;0>:f      r62.0<1;0>:f      r117.5<0>:f    {F@7}
        mad (8|M0)               acc6.0<1>:f    acc6.0<1;0>:f      r62.0<1;0>:f      r117.6<0>:f    {F@7}
        mad (8|M0)               acc7.0<1>:f    acc7.0<1;0>:f      r62.0<1;0>:f      r117.7<0>:f    {F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r63.0<1;0>:f      r118.0<0>:f    {F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r63.0<1;0>:f      r118.1<0>:f    {F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r63.0<1;0>:f      r118.2<0>:f    {F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r63.0<1;0>:f      r118.3<0>:f    {F@7}
        mad (8|M0)               acc4.0<1>:f    acc4.0<1;0>:f      r63.0<1;0>:f      r118.4<0>:f    {F@7}
        mad (8|M0)               acc5.0<1>:f    acc5.0<1;0>:f      r63.0<1;0>:f      r118.5<0>:f    {F@7}
        mad (8|M0)               acc6.0<1>:f    acc6.0<1;0>:f      r63.0<1;0>:f      r118.6<0>:f    {F@7}
        mad (8|M0)               acc7.0<1>:f    acc7.0<1;0>:f      r63.0<1;0>:f      r118.7<0>:f    {F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r64.0<1;0>:f      r119.0<0>:f    {F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r64.0<1;0>:f      r119.1<0>:f    {F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r64.0<1;0>:f      r119.2<0>:f    {F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r64.0<1;0>:f      r119.3<0>:f    {F@7}
        mad (8|M0)               acc4.0<1>:f    acc4.0<1;0>:f      r64.0<1;0>:f      r119.4<0>:f    {F@7}
        mad (8|M0)               acc5.0<1>:f    acc5.0<1;0>:f      r64.0<1;0>:f      r119.5<0>:f    {F@7}
        mad (8|M0)               acc6.0<1>:f    acc6.0<1;0>:f      r64.0<1;0>:f      r119.6<0>:f    {F@7}
        mad (8|M0)               acc7.0<1>:f    acc7.0<1;0>:f      r64.0<1;0>:f      r119.7<0>:f    {F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r65.0<1;0>:f      r120.0<0>:f    {F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r65.0<1;0>:f      r120.1<0>:f    {F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r65.0<1;0>:f      r120.2<0>:f    {F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r65.0<1;0>:f      r120.3<0>:f    {F@7}
        mad (8|M0)               acc4.0<1>:f    acc4.0<1;0>:f      r65.0<1;0>:f      r120.4<0>:f    {F@7}
        mad (8|M0)               acc5.0<1>:f    acc5.0<1;0>:f      r65.0<1;0>:f      r120.5<0>:f    {F@7}
        mad (8|M0)               acc6.0<1>:f    acc6.0<1;0>:f      r65.0<1;0>:f      r120.6<0>:f    {F@7}
        mad (8|M0)               acc7.0<1>:f    acc7.0<1;0>:f      r65.0<1;0>:f      r120.7<0>:f    {F@7}
        mad (8|M0)               r112.0<1>:f   r112.0<1;0>:f     acc0.0<1;0>:f     r54.0<1>:f     {F@7}
        mad (8|M0)               r111.0<1>:f   r111.0<1;0>:f     acc1.0<1;0>:f     r54.0<1>:f     {F@7}
        mad (8|M0)               r110.0<1>:f   r110.0<1;0>:f     acc2.0<1;0>:f     r54.0<1>:f     {F@7}
        mad (8|M0)               r109.0<1>:f   r109.0<1;0>:f     acc3.0<1;0>:f     r54.0<1>:f     {F@7}
        mad (8|M0)               r108.0<1>:f   r108.0<1;0>:f     acc4.0<1;0>:f      r54.0<1>:f     {F@7}
        mad (8|M0)               r107.0<1>:f   r107.0<1;0>:f     acc5.0<1;0>:f      r54.0<1>:f     {F@7}
        mad (8|M0)               r105.0<1>:f   r105.0<1;0>:f     acc6.0<1;0>:f      r54.0<1>:f     {F@7}
        mad (8|M0)               r104.0<1>:f   r104.0<1;0>:f     acc7.0<1;0>:f      r54.0<1>:f     {F@7}
// Quarter 3: ql high nibbles of the odd bytes, qh bits 6..7.
        shr (8|M0)               r127.0<1>:ud  r32.0<1;1,0>:ud   4:w
        shr (8|M0)               r106.0<1>:ud  r33.0<1;1,0>:ud   4:w
        shr (8|M0)               r102.0<1>:ud  r40.0<1;1,0>:ud   2:w
        shr (8|M0)               r84.0<1>:ud   r41.0<1;1,0>:ud   2:w
        and (8|M0)               r102.0<1>:ud  r102.0<1;1,0>:ud  0x30303030:ud  {I@2}
        and (8|M0)               r84.0<1>:ud   r84.0<1;1,0>:ud   0x30303030:ud  {I@2}
        bfn.0xF8 (8|M0)          r127.0<1>:ud  r127.0<1;0>:ud    r125.0<0;0>:ud    r102.0<1>:ud   {I@2}
        bfn.0xF8 (8|M0)          r106.0<1>:ud  r106.0<1;0>:ud    r125.0<0;0>:ud    r84.0<1>:ud    {I@2}
        add (8|M0)               r127.0<1>:ud  r127.0<1;1,0>:ud  0x60606060:ud  {I@2}
        add (8|M0)               r106.0<1>:ud  r106.0<1;1,0>:ud  0x60606060:ud  {I@2}
        xor (8|M0)               r127.0<1>:ud  r127.0<1;1,0>:ud  0x80808080:ud  {I@2}
        xor (8|M0)               r106.0<1>:ud  r106.0<1;1,0>:ud  0x80808080:ud  {I@2}
        mov (8|M0)               r58.0<1>:d    r127.0<4;1,0>:b                  {I@2}
        mov (8|M0)               r58.0<1>:f    r58.0<1;1,0>:d                   {A@1}
        mov (8|M0)               r59.0<1>:d    r127.1<4;1,0>:b
        mov (8|M0)               r59.0<1>:f    r59.0<1;1,0>:d                   {A@1}
        mov (8|M0)               r60.0<1>:d    r127.2<4;1,0>:b
        mov (8|M0)               r60.0<1>:f    r60.0<1;1,0>:d                   {A@1}
        mov (8|M0)               r61.0<1>:d    r127.3<4;1,0>:b
        mov (8|M0)               r61.0<1>:f    r61.0<1;1,0>:d                   {A@1}
        mov (8|M0)               r62.0<1>:d    r106.0<4;1,0>:b                  {I@3}
        mov (8|M0)               r62.0<1>:f    r62.0<1;1,0>:d                   {A@1}
        mov (8|M0)               r63.0<1>:d    r106.1<4;1,0>:b
        mov (8|M0)               r63.0<1>:f    r63.0<1;1,0>:d                   {A@1}
        mov (8|M0)               r64.0<1>:d    r106.2<4;1,0>:b
        mov (8|M0)               r64.0<1>:f    r64.0<1;1,0>:d                   {A@1}
        mov (8|M0)               r65.0<1>:d    r106.3<4;1,0>:b
        mov (8|M0)               r65.0<1>:f    r65.0<1;1,0>:d                   {A@1}
        sync.nop                             null                             {$7.dst}
        mad (8|M0)               acc0.0<1>:f   r12.0<0;0>:f       r58.0<1;0>:f      r15.0<0>:f     {F@7}
        mad (8|M0)               acc1.0<1>:f   r12.0<0;0>:f       r58.0<1;0>:f      r15.1<0>:f     {F@7}
        mad (8|M0)               acc2.0<1>:f   r12.0<0;0>:f       r58.0<1;0>:f      r15.2<0>:f     {F@7}
        mad (8|M0)               acc3.0<1>:f   r12.0<0;0>:f       r58.0<1;0>:f      r15.3<0>:f     {F@7}
        mad (8|M0)               acc4.0<1>:f    r12.0<0;0>:f       r58.0<1;0>:f      r15.4<0>:f     {F@7}
        mad (8|M0)               acc5.0<1>:f    r12.0<0;0>:f       r58.0<1;0>:f      r15.5<0>:f     {F@7}
        mad (8|M0)               acc6.0<1>:f    r12.0<0;0>:f       r58.0<1;0>:f      r15.6<0>:f     {F@7}
        mad (8|M0)               acc7.0<1>:f    r12.0<0;0>:f       r58.0<1;0>:f      r15.7<0>:f     {F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r59.0<1;0>:f      r16.0<0>:f     {F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r59.0<1;0>:f      r16.1<0>:f     {F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r59.0<1;0>:f      r16.2<0>:f     {F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r59.0<1;0>:f      r16.3<0>:f     {F@7}
        mad (8|M0)               acc4.0<1>:f    acc4.0<1;0>:f      r59.0<1;0>:f      r16.4<0>:f     {F@7}
        mad (8|M0)               acc5.0<1>:f    acc5.0<1;0>:f      r59.0<1;0>:f      r16.5<0>:f     {F@7}
        mad (8|M0)               acc6.0<1>:f    acc6.0<1;0>:f      r59.0<1;0>:f      r16.6<0>:f     {F@7}
        mad (8|M0)               acc7.0<1>:f    acc7.0<1;0>:f      r59.0<1;0>:f      r16.7<0>:f     {F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r60.0<1;0>:f      r17.0<0>:f     {F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r60.0<1;0>:f      r17.1<0>:f     {F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r60.0<1;0>:f      r17.2<0>:f     {F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r60.0<1;0>:f      r17.3<0>:f     {F@7}
        mad (8|M0)               acc4.0<1>:f    acc4.0<1;0>:f      r60.0<1;0>:f      r17.4<0>:f     {F@7}
        mad (8|M0)               acc5.0<1>:f    acc5.0<1;0>:f      r60.0<1;0>:f      r17.5<0>:f     {F@7}
        mad (8|M0)               acc6.0<1>:f    acc6.0<1;0>:f      r60.0<1;0>:f      r17.6<0>:f     {F@7}
        mad (8|M0)               acc7.0<1>:f    acc7.0<1;0>:f      r60.0<1;0>:f      r17.7<0>:f     {F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r61.0<1;0>:f      r18.0<0>:f     {F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r61.0<1;0>:f      r18.1<0>:f     {F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r61.0<1;0>:f      r18.2<0>:f     {F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r61.0<1;0>:f      r18.3<0>:f     {F@7}
        mad (8|M0)               acc4.0<1>:f    acc4.0<1;0>:f      r61.0<1;0>:f      r18.4<0>:f     {F@7}
        mad (8|M0)               acc5.0<1>:f    acc5.0<1;0>:f      r61.0<1;0>:f      r18.5<0>:f     {F@7}
        mad (8|M0)               acc6.0<1>:f    acc6.0<1;0>:f      r61.0<1;0>:f      r18.6<0>:f     {F@7}
        mad (8|M0)               acc7.0<1>:f    acc7.0<1;0>:f      r61.0<1;0>:f      r18.7<0>:f     {F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r62.0<1;0>:f      r19.0<0>:f     {F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r62.0<1;0>:f      r19.1<0>:f     {F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r62.0<1;0>:f      r19.2<0>:f     {F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r62.0<1;0>:f      r19.3<0>:f     {F@7}
        mad (8|M0)               acc4.0<1>:f    acc4.0<1;0>:f      r62.0<1;0>:f      r19.4<0>:f     {F@7}
        mad (8|M0)               acc5.0<1>:f    acc5.0<1;0>:f      r62.0<1;0>:f      r19.5<0>:f     {F@7}
        mad (8|M0)               acc6.0<1>:f    acc6.0<1;0>:f      r62.0<1;0>:f      r19.6<0>:f     {F@7}
        mad (8|M0)               acc7.0<1>:f    acc7.0<1;0>:f      r62.0<1;0>:f      r19.7<0>:f     {F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r63.0<1;0>:f      r20.0<0>:f     {F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r63.0<1;0>:f      r20.1<0>:f     {F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r63.0<1;0>:f      r20.2<0>:f     {F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r63.0<1;0>:f      r20.3<0>:f     {F@7}
        mad (8|M0)               acc4.0<1>:f    acc4.0<1;0>:f      r63.0<1;0>:f      r20.4<0>:f     {F@7}
        mad (8|M0)               acc5.0<1>:f    acc5.0<1;0>:f      r63.0<1;0>:f      r20.5<0>:f     {F@7}
        mad (8|M0)               acc6.0<1>:f    acc6.0<1;0>:f      r63.0<1;0>:f      r20.6<0>:f     {F@7}
        mad (8|M0)               acc7.0<1>:f    acc7.0<1;0>:f      r63.0<1;0>:f      r20.7<0>:f     {F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r64.0<1;0>:f      r21.0<0>:f     {F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r64.0<1;0>:f      r21.1<0>:f     {F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r64.0<1;0>:f      r21.2<0>:f     {F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r64.0<1;0>:f      r21.3<0>:f     {F@7}
        mad (8|M0)               acc4.0<1>:f    acc4.0<1;0>:f      r64.0<1;0>:f      r21.4<0>:f     {F@7}
        mad (8|M0)               acc5.0<1>:f    acc5.0<1;0>:f      r64.0<1;0>:f      r21.5<0>:f     {F@7}
        mad (8|M0)               acc6.0<1>:f    acc6.0<1;0>:f      r64.0<1;0>:f      r21.6<0>:f     {F@7}
        mad (8|M0)               acc7.0<1>:f    acc7.0<1;0>:f      r64.0<1;0>:f      r21.7<0>:f     {F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r65.0<1;0>:f      r22.0<0>:f     {F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r65.0<1;0>:f      r22.1<0>:f     {F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r65.0<1;0>:f      r22.2<0>:f     {F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r65.0<1;0>:f      r22.3<0>:f     {F@7}
        mad (8|M0)               acc4.0<1>:f    acc4.0<1;0>:f      r65.0<1;0>:f      r22.4<0>:f     {F@7}
        mad (8|M0)               acc5.0<1>:f    acc5.0<1;0>:f      r65.0<1;0>:f      r22.5<0>:f     {F@7}
        mad (8|M0)               acc6.0<1>:f    acc6.0<1;0>:f      r65.0<1;0>:f      r22.6<0>:f     {F@7}
        mad (8|M0)               acc7.0<1>:f    acc7.0<1;0>:f      r65.0<1;0>:f      r22.7<0>:f     {F@7}
        mad (8|M0)               r112.0<1>:f   r112.0<1;0>:f     acc0.0<1;0>:f     r56.0<1>:f     {F@7}
        mad (8|M0)               r111.0<1>:f   r111.0<1;0>:f     acc1.0<1;0>:f     r56.0<1>:f     {F@7}
        mad (8|M0)               r110.0<1>:f   r110.0<1;0>:f     acc2.0<1;0>:f     r56.0<1>:f     {F@7}
        mad (8|M0)               r109.0<1>:f   r109.0<1;0>:f     acc3.0<1;0>:f     r56.0<1>:f     {F@7}
        mad (8|M0)               r108.0<1>:f   r108.0<1;0>:f     acc4.0<1;0>:f      r56.0<1>:f     {F@7}
        mad (8|M0)               r107.0<1>:f   r107.0<1;0>:f     acc5.0<1;0>:f      r56.0<1>:f     {F@7}
        mad (8|M0)               r105.0<1>:f   r105.0<1;0>:f     acc6.0<1;0>:f      r56.0<1>:f     {F@7}
        mad (8|M0)               r104.0<1>:f   r104.0<1;0>:f     acc7.0<1;0>:f      r56.0<1>:f     {F@7}
// Next o: the weights move down two registers, the x address by 32 bytes; after o = 1 the scales of o / 2 = 1.
(W)     mov (16|M0)              r24.0<1>:ud   r26.0<1;1,0>:ud                  {A@1}
(W)     mov (16|M0)              r26.0<1>:ud   r28.0<1;1,0>:ud                  {A@1}
(W)     mov (16|M0)              r28.0<1>:ud   r30.0<1;1,0>:ud                  {A@1}
(W)     mov (16|M0)              r32.0<1>:ud   r34.0<1;1,0>:ud                  {A@1}
(W)     mov (16|M0)              r34.0<1>:ud   r36.0<1;1,0>:ud                  {A@1}
(W)     mov (16|M0)              r36.0<1>:ud   r38.0<1;1,0>:ud                  {A@1}
(W)     mov (16|M0)              r40.0<1>:ud   r42.0<1;1,0>:ud                  {A@1}
(W)     mov (16|M0)              r42.0<1>:ud   r44.0<1;1,0>:ud                  {A@1}
(W)     mov (16|M0)              r44.0<1>:ud   r46.0<1;1,0>:ud                  {A@1}
(W)     add (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     32:uw          {A@1}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r4.0<0;1,0>:d     1:w            {A@1}
(f0.0)  mov (8|M0)               r50.0<1>:f    r51.0<1;1,0>:f
(f0.0)  mov (8|M0)               r52.0<1>:f    r53.0<1;1,0>:f
(f0.0)  mov (8|M0)               r54.0<1>:f    r55.0<1;1,0>:f
(f0.0)  mov (8|M0)               r56.0<1>:f    r57.0<1;1,0>:f
(W)     add (1|M0)               r4.0<1>:d     r4.0<0;1,0>:d     1:w            {A@1}
(W)     cmp (1|M0)    (lt)f0.0   null<1>:d     r4.0<0;1,0>:d     4:w            {A@1}
(W&f0.0) jmpi                                 LWO
(W)     add (1|M0)               r3.0<1>:d     r3.0<0;1,0>:d     1:w            {A@1}
(W)     cmp (1|M0)    (lt)f0.0   null<1>:d     r3.0<0;1,0>:d     2:w            {A@1}
(W&f0.0) jmpi                                 LWH
(W)     jmpi                                  L8200
L1096:
(W)     shl (1|M0)               r4.0<1>:d     r85.2<0;1,0>:d    3:w               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r86.2<1>:d    r85.2<0;1,0>:d    6:w              
        add3 (8|M0)              r2.0<1>:d     r87.0<1;0>:d      r4.0<0;0>:d       192:w               {I@3}
(W)     shl (1|M0)               r86.3<1>:d    r85.2<0;1,0>:d    5:w              
        send.ugm (8|M0)          r113     r2      null:0  a0.0        0x22201500           {ExBSO,A@2,$4} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
(W)     shl (1|M0)               r85.3<1>:d    r85.2<0;1,0>:d    7:w              
(W)     mov (1|M0)               r85.4<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r85.5<1>:f    0xF0F0F0F:f                              
(W)     mov (1|M0)               r85.6<1>:d    8:w                              
(W)     mov (1|M0)               r86.4<1>:d    16:w                              
(W)     mov (1|M0)               r85.7<1>:d    0:w                              
        add (8|M0)               r115.0<1>:d   r87.0<1;1,0>:d    r86.2<0;1,0>:d   {Compacted}
L1280:
(W)     shl (1|M0)               r4.0<1>:d     r85.7<0;1,0>:d    3:w               {Compacted,I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$4.src}
        add3 (8|M0)              r2.0<1>:d     r103.0<1;0>:d     r86.3<0;0>:d      r4.0<0>:d        {I@2}
        add3 (8|M0)              r3.0<1>:d     r87.0<1;0>:d      r86.2<0;0>:d      r4.0<0>:d       
        add3 (8|M0)              r9.0<1>:d     r115.0<1;0>:d     r4.0<0;0>:d       32:w              
        send.ugm (8|M0)          r7       r2      null:0  a0.0        0x22201500           {ExBSO,A@3,$5} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        send.ugm (8|M0)          r10      r3      null:0  a0.0        0x22201500           {ExBSO,A@2,$6} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        send.ugm (8|M0)          r14      r9      null:0  a0.0        0x22201500           {ExBSO,A@1,$7} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
(W)     or (1|M0)                r5.0<1>:d     r85.3<0;1,0>:d    r4.0<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r5.1<1>:d     r5.0<0;1,0>:d     r88.0<0;1,0>:d   {Compacted,I@2}
(W)     add (1|M0)               r5.2<1>:d     r5.0<0;1,0>:d     r89.0<0;1,0>:d   {Compacted}
(W)     add (1|M0)               r5.3<1>:d     r5.0<0;1,0>:d     r95.0<0;1,0>:d   {Compacted}
(W)     add (1|M0)               r6.7<1>:d     r5.0<0;1,0>:d     r96.0<0;1,0>:d   {Compacted}
(W)     add (1|M0)               r12.0<1>:d    r5.0<0;1,0>:d     r97.0<0;1,0>:d   {Compacted}
(W)     add (1|M0)               r12.1<1>:d    r5.0<0;1,0>:d     r98.0<0;1,0>:d   {Compacted}
(W)     add (1|M0)               r12.2<1>:d    r5.0<0;1,0>:d     r99.0<0;1,0>:d   {Compacted}
(W)     add (1|M0)               r2.0<1>:d     r5.0<0;1,0>:d     r100.0<0;1,0>:d  {Compacted,$5.src}
(W)     or (1|M0)                r2.1<1>:d     r5.0<0;1,0>:d     32:w               {Compacted}
(W)     or (1|M0)                r4.2<1>:d     r5.0<0;1,0>:d     64:w               {Compacted}
(W)     shl (1|M0)               r2.2<1>:d     r5.1<0;1,0>:d     2:w               {I@7}
(W)     shl (1|M0)               r2.3<1>:d     r5.2<0;1,0>:d     2:w               {I@7}
(W)     shl (1|M0)               r2.4<1>:d     r5.3<0;1,0>:d     2:w               {I@7}
(W)     shl (1|M0)               r2.5<1>:d     r6.7<0;1,0>:d     2:w               {I@7}
(W)     shl (1|M0)               r2.6<1>:d     r12.0<0;1,0>:d    2:w               {Compacted,I@7}
(W)     shl (1|M0)               r2.7<1>:d     r12.1<0;1,0>:d    2:w               {I@7}
        sync.nop                             null                             {Compacted,$6.src}
(W)     shl (1|M0)               r3.0<1>:d     r12.2<0;1,0>:d    2:w               {Compacted,I@7}
(W)     shl (1|M0)               r3.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@7}
(W)     add (1|M0)               r3.2<1>:d     r2.1<0;1,0>:d     r88.0<0;1,0>:d   {I@7}
(W)     add (1|M0)               r3.3<1>:d     r2.1<0;1,0>:d     r89.0<0;1,0>:d  
(W)     add (1|M0)               r3.4<1>:d     r2.1<0;1,0>:d     r95.0<0;1,0>:d  
(W)     add (1|M0)               r3.5<1>:d     r2.1<0;1,0>:d     r96.0<0;1,0>:d  
(W)     add (1|M0)               r3.6<1>:d     r2.1<0;1,0>:d     r97.0<0;1,0>:d  
(W)     add (1|M0)               r3.7<1>:d     r2.1<0;1,0>:d     r98.0<0;1,0>:d  
(W)     add (1|M0)               r4.0<1>:d     r2.1<0;1,0>:d     r99.0<0;1,0>:d   {Compacted}
(W)     add (1|M0)               r4.1<1>:d     r2.1<0;1,0>:d     r100.0<0;1,0>:d  {Compacted}
(W)     add (1|M0)               r9.0<1>:d     r2.2<0;1,0>:d     r5.7<0;1,0>:d    {$7.src}
(W)     add (1|M0)               r13.0<1>:d    r2.4<0;1,0>:d     r5.7<0;1,0>:d   
(W)     add (1|M0)               r6.7<1>:d     r4.2<0;1,0>:d     r88.0<0;1,0>:d  
(W)     add (1|M0)               r12.0<1>:d    r2.3<0;1,0>:d     r5.7<0;1,0>:d   
(W)     add (1|M0)               r16.0<1>:d    r2.5<0;1,0>:d     r5.7<0;1,0>:d   
(W)     add (1|M0)               r17.0<1>:d    r2.6<0;1,0>:d     r5.7<0;1,0>:d   
(W)     add (1|M0)               r18.0<1>:d    r2.7<0;1,0>:d     r5.7<0;1,0>:d   
(W)     add (1|M0)               r19.0<1>:d    r3.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r2.0<1>:d     r4.2<0;1,0>:d     r89.0<0;1,0>:d   {Compacted}
(W)     add (1|M0)               r20.0<1>:d    r3.1<0;1,0>:d     r5.7<0;1,0>:d   
(W)     shl (1|M0)               r4.3<1>:d     r3.2<0;1,0>:d     2:w              
(W)     shl (1|M0)               r4.4<1>:d     r3.3<0;1,0>:d     2:w              
(W)     shl (1|M0)               r4.5<1>:d     r3.4<0;1,0>:d     2:w              
(W)     shl (1|M0)               r4.6<1>:d     r3.5<0;1,0>:d     2:w              
(W)     shl (1|M0)               r4.7<1>:d     r3.6<0;1,0>:d     2:w              
(W)     shl (1|M0)               r5.1<1>:d     r3.7<0;1,0>:d     2:w              
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted}
(W)     add (1|M0)               r2.1<1>:d     r4.2<0;1,0>:d     r95.0<0;1,0>:d  
(W)     shl (1|M0)               r5.3<1>:d     r4.1<0;1,0>:d     2:w              
(W)     add (1|M0)               r2.2<1>:d     r4.2<0;1,0>:d     r96.0<0;1,0>:d  
(W)     add (1|M0)               r2.4<1>:d     r4.2<0;1,0>:d     r98.0<0;1,0>:d  
(W)     add (1|M0)               r2.3<1>:d     r4.2<0;1,0>:d     r97.0<0;1,0>:d  
(W)     add (1|M0)               r2.5<1>:d     r4.2<0;1,0>:d     r99.0<0;1,0>:d  
(W)     add (1|M0)               r2.6<1>:d     r4.2<0;1,0>:d     r100.0<0;1,0>:d 
(W)     send.ugm (1|M0)          r21      r9      null:0  a0.0        0x2210C500           {ExBSO,$8} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r41      r13     null:0  a0.0        0x2210C500           {ExBSO,$9} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r40      r12     null:0  a0.0        0x2210C500           {ExBSO,$10} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r44      r16     null:0  a0.0        0x2210C500           {ExBSO,$11} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r45      r17     null:0  a0.0        0x2210C500           {ExBSO,$12} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r48      r18     null:0  a0.0        0x2210C500           {ExBSO,$13} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r49      r19     null:0  a0.0        0x2210C500           {ExBSO,$14} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r52      r20     null:0  a0.0        0x2210C500           {ExBSO,$15} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     shl (1|M0)               r2.7<1>:d     r6.7<0;1,0>:d     2:w              
(W)     shl (1|M0)               r3.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted}
(W)     add (1|M0)               r3.0<1>:d     r4.3<0;1,0>:d     r5.7<0;1,0>:d   
(W)     add (1|M0)               r22.0<1>:d    r4.4<0;1,0>:d     r5.7<0;1,0>:d   
(W)     add (1|M0)               r23.0<1>:d    r4.5<0;1,0>:d     r5.7<0;1,0>:d   
(W)     add (1|M0)               r24.0<1>:d    r4.6<0;1,0>:d     r5.7<0;1,0>:d   
(W)     add (1|M0)               r25.0<1>:d    r4.7<0;1,0>:d     r5.7<0;1,0>:d   
(W)     shl (1|M0)               r3.2<1>:d     r2.1<0;1,0>:d     2:w              
(W)     shl (1|M0)               r3.3<1>:d     r2.2<0;1,0>:d     2:w              
(W)     shl (1|M0)               r3.5<1>:d     r2.4<0;1,0>:d     2:w              
(W)     shl (1|M0)               r3.4<1>:d     r2.3<0;1,0>:d     2:w              
(W)     shl (1|M0)               r3.6<1>:d     r2.5<0;1,0>:d     2:w              
(W)     add (1|M0)               r9.0<1>:d     r5.1<0;1,0>:d     r5.7<0;1,0>:d    {$8.src}
(W)     shl (1|M0)               r3.7<1>:d     r2.6<0;1,0>:d     2:w              
(W)     add (1|M0)               r13.0<1>:d    r5.3<0;1,0>:d     r5.7<0;1,0>:d    {$9.src}
(W)     add (1|M0)               r12.0<1>:d    r5.2<0;1,0>:d     r5.7<0;1,0>:d    {$10.src}
        sync.nop                             null                             {Compacted,$11.src}
(W)     send.ugm (1|M0)          r16      r22     null:0  a0.0        0x2210C500           {ExBSO,$0} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$12.src}
(W)     send.ugm (1|M0)          r17      r23     null:0  a0.0        0x2210C500           {ExBSO,$1} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2210C500           {ExBSO,A@3,$2} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$15.src}
(W)     send.ugm (1|M0)          r20      r24     null:0  a0.0        0x2210C500           {ExBSO,$3} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r32      r25     null:0  a0.0        0x2210C500           {ExBSO,$4} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r33      r9      null:0  a0.0        0x2210C500           {ExBSO,$5} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r37      r13     null:0  a0.0        0x2210C500           {ExBSO,A@2,$6} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r36      r12     null:0  a0.0        0x2210C500           {ExBSO,A@1,$7} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     add (1|M0)               r18.0<1>:d    r2.7<0;1,0>:d     r5.7<0;1,0>:d    {$13.src}
(W)     add (1|M0)               r19.0<1>:d    r3.1<0;1,0>:d     r5.7<0;1,0>:d    {$14.src}
(W)     add (1|M0)               r26.0<1>:d    r3.2<0;1,0>:d     r5.7<0;1,0>:d   
(W)     add (1|M0)               r27.0<1>:d    r3.3<0;1,0>:d     r5.7<0;1,0>:d   
(W)     add (1|M0)               r29.0<1>:d    r3.5<0;1,0>:d     r5.7<0;1,0>:d   
(W)     add (1|M0)               r28.0<1>:d    r3.4<0;1,0>:d     r5.7<0;1,0>:d   
(W)     add (1|M0)               r22.0<1>:d    r3.6<0;1,0>:d     r5.7<0;1,0>:d    {$0.src}
(W)     add (1|M0)               r23.0<1>:d    r3.7<0;1,0>:d     r5.7<0;1,0>:d    {$1.src}
(W)     send.ugm (1|M0)          r60      r18     null:0  a0.0        0x2210C500           {ExBSO,A@7,$8} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r61      r19     null:0  a0.0        0x2210C500           {ExBSO,A@7,$9} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r64      r26     null:0  a0.0        0x2210C500           {ExBSO,A@6,$10} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r65      r27     null:0  a0.0        0x2210C500           {ExBSO,A@5,$11} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r69      r29     null:0  a0.0        0x2210C500           {ExBSO,A@4,$12} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r68      r28     null:0  a0.0        0x2210C500           {ExBSO,A@3,$13} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r92      r22     null:0  a0.0        0x2210C500           {ExBSO,A@2,$14} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r93      r23     null:0  a0.0        0x2210C500           {ExBSO,A@1,$15} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        shl (8|M0)               r9.0<1>:d     r7.0<1;1,0>:d     4:w               {Compacted,$5.dst}
        shl (8|M0)               r12.0<1>:d    r7.0<1;1,0>:d     2:w               {Compacted,$7.src}
        and (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     808464432:d               {I@2}
        and (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    808464432:d               {I@2}
        sync.nop                             null                             {Compacted,$6.dst}
        bfn.0xF8 (8|M0)          r9.0<1>:ud    r10.0<1;0>:ud     r85.5<0;0>:ud     r9.0<1>:ud       {A@1} // s0&s1|s2
        and (8|M0)               r13.0<1>:d    r7.0<1;1,0>:d     808464432:d              
        shr (8|M0)               acc0.0<1>:ud  r10.0<1;1,0>:ud   4:w              
        sync.nop                             null                             {Compacted,$7.dst}
        bfn.0xF8 (8|M0)          r12.0<1>:ud   r14.0<1;0>:ud     r85.5<0;0>:ud     r12.0<1>:ud      {I@4} // s0&s1|s2
        add (8|M0)               r2.0<1>:d     r9.0<1;1,0>:d     1616928864:d               {I@4}
        shl (8|M0)               r25.0<1>:d    r8.0<1;1,0>:d     4:w               {Compacted,$4.src}
        bfn.0xF8 (8|M0)          r13.0<1>:ud   acc0.0<1;0>:ud    r85.5<0;0>:ud     r13.0<1>:ud      {I@5} // s0&s1|s2
        sync.nop                             null                             {Compacted,$14.src}
        add (8|M0)               r22.0<1>:d    r12.0<1;1,0>:d    1616928864:d               {I@4}
        sync.nop                             null                             {Compacted,$9.src}
        xor (8|M0)               r19.0<2>:b    r2.0<4;1,0>:b     -128:w               {I@4}
        shr (8|M0)               r24.0<1>:ud   r7.0<1;1,0>:ud    2:w               {$3.src}
        shl (8|M0)               r28.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted,$13.src}
        xor (8|M0)               r9.0<2>:b     r2.1<4;1,0>:b     -128:w              
        and (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    808464432:d               {I@7}
        add (8|M0)               r30.0<1>:d    r13.0<1;1,0>:d    1616928864:d               {I@7}
        sync.nop                             null                             {Compacted,$12.src}
        xor (8|M0)               r29.0<2>:b    r22.0<4;1,0>:b    -128:w               {I@7}
        sync.nop                             null                             {Compacted,$11.src}
        mov (8|M0)               r27.0<4>:ub   r19.0<2;1,0>:ub                  {I@7}
        shr (8|M0)               acc0.0<1>:ud  r14.0<1;1,0>:ud   4:w              
        xor (8|M0)               r12.0<2>:b    r2.2<4;1,0>:b     -128:w              
        xor (8|M0)               r35.0<2>:b    r22.1<4;1,0>:b    -128:w              
        and (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    808464432:d               {I@7}
        and (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    808464432:d               {I@7}
        sync.nop                             null                             {Compacted,$8.src}
        mov (8|M0)               r18.0<4>:ub   r9.0<2;1,0>:ub                   {I@7}
        bfn.0xF8 (8|M0)          r25.0<1>:ud   r11.0<1;0>:ud     r85.5<0;0>:ud     r25.0<1>:ud      {I@7} // s0&s1|s2
        mov (8|M0)               r38.0<4>:ub   r29.0<2;1,0>:ub                  {I@7}
        xor (8|M0)               r19.0<2>:b    r30.0<4;1,0>:b    -128:w              
        mov (8|M0)               r34.0<1>:f    r27.0<4;1,0>:b                   {I@7}
        shr (8|M0)               r54.0<1>:ud   r11.0<1;1,0>:ud   4:w              
        xor (8|M0)               r39.0<2>:b    r2.3<4;1,0>:b     -128:w              
        bfn.0xF8 (8|M0)          r24.0<1>:ud   acc0.0<1;0>:ud    r85.5<0;0>:ud     r24.0<1>:ud      {I@7} // s0&s1|s2
        bfn.0xF8 (8|M0)          r28.0<1>:ud   r15.0<1;0>:ud     r85.5<0;0>:ud     r28.0<1>:ud      {I@7} // s0&s1|s2
        mov (8|M0)               r62.0<1>:f    r18.0<4;1,0>:b                   {I@7}
        add (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    1616928864:d               {I@7}
        xor (8|M0)               r29.0<2>:b    r30.1<4;1,0>:b    -128:w              
        mov (8|M0)               r58.0<1>:f    r38.0<4;1,0>:b                   {I@7}
        xor (8|M0)               r27.0<2>:b    r22.2<4;1,0>:b    -128:w               {F@3}
        mov (8|M0)               r53.0<4>:ub   r19.0<2;1,0>:ub                  {I@7}
        sync.nop                             null                             {Compacted,$8.dst}
        mad (8|M0)               acc0.0<1>:f   r85.4<0;0>:f      r34.0<1;0>:f      r21.0<0>:f       {Compacted,I@6}
        mad (8|M0)               acc1.0<1>:f   r85.4<0;0>:f      r34.0<1;0>:f      r40.0<0>:f       {Compacted,$10.dst}
        mad (8|M0)               acc2.0<1>:f   r85.4<0;0>:f      r34.0<1;0>:f      r41.0<0>:f       {Compacted,$9.dst}
        mad (8|M0)               acc3.0<1>:f   r85.4<0;0>:f      r34.0<1;0>:f      r44.0<0>:f       {Compacted,$11.dst}
        mad (8|M0)               r46.0<1>:f    r85.4<0;0>:f      r34.0<1;0>:f      r45.0<0>:f       {Compacted,$12.dst}
        mad (8|M0)               r47.0<1>:f    r85.4<0;0>:f      r34.0<1;0>:f      r48.0<0>:f       {Compacted,$13.dst}
        mad (8|M0)               r50.0<1>:f    r85.4<0;0>:f      r34.0<1;0>:f      r49.0<0>:f       {Compacted,$14.dst}
        mad (8|M0)               r51.0<1>:f    r85.4<0;0>:f      r34.0<1;0>:f      r52.0<0>:f       {Compacted,$15.dst}
        mov (8|M0)               r26.0<4>:ub   r12.0<2;1,0>:ub                  {$10.src}
        mov (8|M0)               r18.0<4>:ub   r35.0<2;1,0>:ub                  {F@7}
        and (8|M0)               r12.0<1>:d    r8.0<1;1,0>:d     808464432:d              
        shr (8|M0)               r56.0<1>:ud   r8.0<1;1,0>:ud    2:w              
        mov (8|M0)               r59.0<4>:ub   r39.0<2;1,0>:ub                 
        add (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    1616928864:d               {I@7}
        sync.nop                             null                             {Compacted,$2.src}
        mov (8|M0)               r3.0<1>:d     r25.0<1;1,0>:d                   {I@7}
        xor (8|M0)               r55.0<2>:b    r25.0<4;1,0>:b    -128:w              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r62.0<1;0>:f      r21.1<0>:f       {Compacted}
        mad (8|M0)               r38.0<1>:f    acc1.0<1;0>:f     r62.0<1;0>:f      r40.1<0>:f       {Compacted}
        mad (8|M0)               r70.0<1>:f    acc2.0<1;0>:f     r62.0<1;0>:f      r41.1<0>:f       {Compacted}
        mad (8|M0)               r10.0<1>:f    acc3.0<1;0>:f     r62.0<1;0>:f      r44.1<0>:f       {Compacted}
        mad (8|M0)               r11.0<1>:f    r46.0<1;0>:f      r62.0<1;0>:f      r45.1<0>:f       {Compacted,F@7}
        mad (8|M0)               r71.0<1>:f    r47.0<1;0>:f      r62.0<1;0>:f      r48.1<0>:f       {Compacted,F@7}
        mad (8|M0)               r19.0<1>:f    r50.0<1;0>:f      r62.0<1;0>:f      r49.1<0>:f       {Compacted,A@7}
        mad (8|M0)               r7.0<1>:f     r51.0<1;0>:f      r62.0<1;0>:f      r52.1<0>:f       {Compacted,F@7}
        mov (8|M0)               r34.0<1>:f    r26.0<4;1,0>:b                   {I@7}
        xor (8|M0)               r8.0<2>:b     r22.3<4;1,0>:b    -128:w              
        bfn.0xF8 (8|M0)          r12.0<1>:ud   r54.0<1;0>:ud     r85.5<0;0>:ud     r12.0<1>:ud      {I@7} // s0&s1|s2
        mov (8|M0)               r25.0<4>:ub   r27.0<2;1,0>:ub                 
        mad (8|M0)               acc1.0<1>:f   r85.4<0;0>:f      r58.0<1;0>:f      r4.0<0>:f        {Compacted,$2.dst}
        mad (8|M0)               acc2.0<1>:f   r85.4<0;0>:f      r58.0<1;0>:f      r16.0<0>:f       {Compacted,$0.dst}
        mad (8|M0)               acc3.0<1>:f   r85.4<0;0>:f      r58.0<1;0>:f      r17.0<0>:f       {Compacted,$1.dst}
        mad (8|M0)               r9.0<1>:f     r85.4<0;0>:f      r58.0<1;0>:f      r20.0<0>:f       {Compacted,$3.dst}
        mad (8|M0)               r42.0<1>:f    r85.4<0;0>:f      r58.0<1;0>:f      r32.0<0>:f       {Compacted,$4.dst}
        mad (8|M0)               r43.0<1>:f    r85.4<0;0>:f      r58.0<1;0>:f      r33.0<0>:f       {Compacted,$5.dst}
        mad (8|M0)               r46.0<1>:f    r85.4<0;0>:f      r58.0<1;0>:f      r36.0<0>:f       {Compacted}
        mad (8|M0)               r47.0<1>:f    r85.4<0;0>:f      r58.0<1;0>:f      r37.0<0>:f       {Compacted}
        xor (8|M0)               r50.0<2>:b    r30.2<4;1,0>:b    -128:w               {F@7}
        mov (8|M0)               r51.0<1>:f    r53.0<4;1,0>:b                  
        mov (8|M0)               r26.0<1>:f    r18.0<4;1,0>:b                  
        mov (8|M0)               r18.0<4>:ub   r29.0<2;1,0>:ub                  {F@1}
        and (8|M0)               r56.0<1>:d    r56.0<1;1,0>:d    808464432:d               {I@7}
        mov (8|M0)               r63.0<1>:f    r59.0<4;1,0>:b                   {I@7}
        sync.nop                             null                             {Compacted,$15.src}
        mov (8|M0)               r23.0<1>:d    r28.0<1;1,0>:d                   {I@7}
        mov (8|M0)               r66.0<4>:ub   r55.0<2;1,0>:ub                  {I@7}
        xor (8|M0)               r62.0<2>:b    r3.1<4;1,0>:b     -128:w              
        mad (8|M0)               r72.0<1>:f    acc0.0<1;0>:f     r34.0<1;0>:f      r21.2<0>:f       {Compacted}
        shr (8|M0)               r27.0<1>:ud   r15.0<1;1,0>:ud   4:w              
        add (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    1616928864:d               {I@7}
        mov (8|M0)               r78.0<1>:f    r25.0<4;1,0>:b                   {I@7}
        mad (8|M0)               r73.0<1>:f    r38.0<1;0>:f      r34.0<1;0>:f      r40.2<0>:f       {Compacted}
        mad (8|M0)               r58.0<1>:f    r70.0<1;0>:f      r34.0<1;0>:f      r41.2<0>:f       {Compacted}
        mad (8|M0)               r54.0<1>:f    r10.0<1;0>:f      r34.0<1;0>:f      r44.2<0>:f       {Compacted}
        mad (8|M0)               r74.0<1>:f    r11.0<1;0>:f      r34.0<1;0>:f      r45.2<0>:f       {Compacted}
        mad (8|M0)               r53.0<1>:f    r71.0<1;0>:f      r34.0<1;0>:f      r48.2<0>:f       {Compacted}
        mad (8|M0)               r75.0<1>:f    r19.0<1;0>:f      r34.0<1;0>:f      r49.2<0>:f       {Compacted}
        mad (8|M0)               r14.0<1>:f    r7.0<1;0>:f       r34.0<1;0>:f      r52.2<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r26.0<1;0>:f      r4.1<0>:f        {Compacted}
        mov (8|M0)               r82.0<1>:f    r18.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r55.0<4>:ub   r8.0<2;1,0>:ub                  
        xor (8|M0)               r15.0<2>:b    r28.0<4;1,0>:b    -128:w              
        mad (8|M0)               r38.0<1>:f    acc2.0<1;0>:f     r26.0<1;0>:f      r16.1<0>:f       {Compacted}
        mad (8|M0)               r57.0<1>:f    acc3.0<1;0>:f     r26.0<1;0>:f      r17.1<0>:f       {Compacted}
        mad (8|M0)               r10.0<1>:f    r9.0<1;0>:f       r26.0<1;0>:f      r20.1<0>:f       {Compacted}
        mad (8|M0)               r59.0<1>:f    r42.0<1;0>:f      r26.0<1;0>:f      r32.1<0>:f       {Compacted}
        mad (8|M0)               r67.0<1>:f    r43.0<1;0>:f      r26.0<1;0>:f      r33.1<0>:f       {Compacted}
        mad (8|M0)               r19.0<1>:f    r46.0<1;0>:f      r26.0<1;0>:f      r36.1<0>:f       {Compacted}
        mad (8|M0)               r7.0<1>:f     r47.0<1;0>:f      r26.0<1;0>:f      r37.1<0>:f       {Compacted}
        xor (8|M0)               r11.0<2>:b    r30.3<4;1,0>:b    -128:w              
        mad (8|M0)               acc0.0<1>:f   r85.4<0;0>:f      r51.0<1;0>:f      r60.0<0>:f       {Compacted}
        mov (8|M0)               r8.0<4>:ub    r50.0<2;1,0>:ub                 
        mad (8|M0)               r25.0<1>:f    r85.4<0;0>:f      r51.0<1;0>:f      r61.0<0>:f       {Compacted,$9.dst}
        sync.nop                             null                             {Compacted,$10.dst}
        mad (8|M0)               r28.0<1>:f    r85.4<0;0>:f      r51.0<1;0>:f      r64.0<0>:f       {Compacted,A@3}
        mad (8|M0)               r9.0<1>:f     r85.4<0;0>:f      r51.0<1;0>:f      r65.0<0>:f       {Compacted,$11.dst}
        mad (8|M0)               r34.0<1>:f    r85.4<0;0>:f      r51.0<1;0>:f      r68.0<0>:f       {Compacted,$13.dst}
        mad (8|M0)               r35.0<1>:f    r85.4<0;0>:f      r51.0<1;0>:f      r69.0<0>:f       {Compacted,$12.dst}
        mad (8|M0)               r39.0<1>:f    r85.4<0;0>:f      r51.0<1;0>:f      r92.0<0>:f       {Compacted,$14.dst}
        mad (8|M0)               r26.0<1>:f    r85.4<0;0>:f      r51.0<1;0>:f      r93.0<0>:f       {Compacted,$15.dst}
(W)     shl (1|M0)               r5.1<1>:d     r85.7<0;1,0>:d    2:w              
        bfn.0xF8 (8|M0)          r56.0<1>:ud   r27.0<1;0>:ud     r85.5<0;0>:ud     r56.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r31.0<1>:d    r12.0<1;1,0>:d                  
        mov (8|M0)               r70.0<1>:f    r66.0<4;1,0>:b                  
        xor (8|M0)               r71.0<2>:b    r23.1<4;1,0>:b    -128:w              
        mad (8|M0)               acc2.0<1>:f   r72.0<1;0>:f      r63.0<1;0>:f      r21.3<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r78.0<1;0>:f      r4.2<0>:f        {Compacted}
        mov (8|M0)               r90.0<1>:f    r55.0<4;1,0>:b
        xor (8|M0)               r42.0<2>:b    r3.2<4;1,0>:b     -128:w              
        mov (8|M0)               r43.0<4>:ub   r62.0<2;1,0>:ub                 
        mad (8|M0)               acc3.0<1>:f   r73.0<1;0>:f      r63.0<1;0>:f      r40.3<0>:f       {Compacted}
        mad (8|M0)               r47.0<1>:f    r58.0<1;0>:f      r63.0<1;0>:f      r41.3<0>:f       {Compacted}
        mad (8|M0)               r50.0<1>:f    r54.0<1;0>:f      r63.0<1;0>:f      r44.3<0>:f       {Compacted,I@7}
        mad (8|M0)               r76.0<1>:f    r74.0<1;0>:f      r63.0<1;0>:f      r45.3<0>:f       {Compacted}
        mad (8|M0)               r77.0<1>:f    r53.0<1;0>:f      r63.0<1;0>:f      r48.3<0>:f       {Compacted}
        mad (8|M0)               r51.0<1>:f    r75.0<1;0>:f      r63.0<1;0>:f      r49.3<0>:f       {Compacted}
        mad (8|M0)               r27.0<1>:f    r14.0<1;0>:f      r63.0<1;0>:f      r52.3<0>:f       {Compacted,I@5}
        mov (8|M0)               r66.0<4>:ub   r15.0<2;1,0>:ub                  {F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r82.0<1;0>:f      r60.1<0>:f       {Compacted}
        mov (8|M0)               r55.0<1>:f    r8.0<4;1,0>:b                   
        mad (8|M0)               r62.0<1>:f    r38.0<1;0>:f      r78.0<1;0>:f      r16.2<0>:f       {Compacted,I@2}
        mad (8|M0)               r72.0<1>:f    r57.0<1;0>:f      r78.0<1;0>:f      r17.2<0>:f       {Compacted}
        mad (8|M0)               r73.0<1>:f    r10.0<1;0>:f      r78.0<1;0>:f      r20.2<0>:f       {Compacted}
        mad (8|M0)               r54.0<1>:f    r59.0<1;0>:f      r78.0<1;0>:f      r32.2<0>:f       {Compacted}
        mad (8|M0)               r74.0<1>:f    r67.0<1;0>:f      r78.0<1;0>:f      r33.2<0>:f       {Compacted}
        mad (8|M0)               r53.0<1>:f    r19.0<1;0>:f      r78.0<1;0>:f      r36.2<0>:f       {Compacted}
        mad (8|M0)               r75.0<1>:f    r7.0<1;0>:f       r78.0<1;0>:f      r37.2<0>:f       {Compacted}
        xor (8|M0)               r14.0<2>:b    r12.0<4;1,0>:b    -128:w               {F@7}
        mov (8|M0)               r15.0<4>:ub   r11.0<2;1,0>:ub                 
        mad (8|M0)               r38.0<1>:f    r25.0<1;0>:f      r82.0<1;0>:f      r61.1<0>:f       {Compacted}
        mad (8|M0)               r63.0<1>:f    r28.0<1;0>:f      r82.0<1;0>:f      r64.1<0>:f       {Compacted}
        mad (8|M0)               r10.0<1>:f    r9.0<1;0>:f       r82.0<1;0>:f      r65.1<0>:f       {Compacted}
        mad (8|M0)               r80.0<1>:f    r34.0<1;0>:f      r82.0<1;0>:f      r68.1<0>:f       {Compacted}
        mad (8|M0)               r67.0<1>:f    r35.0<1;0>:f      r82.0<1;0>:f      r69.1<0>:f       {Compacted}
        mad (8|M0)               r81.0<1>:f    r39.0<1;0>:f      r82.0<1;0>:f      r92.1<0>:f       {Compacted}
        mad (8|M0)               r7.0<1>:f     r26.0<1;0>:f      r82.0<1;0>:f      r93.1<0>:f       {Compacted}
(W)     and (1|M0)               r5.2<1>:d     r5.1<0;1,0>:d     8:w              
        mad (8|M0)               r2.0<1>:f     acc1.0<1;0>:f     r90.0<1;0>:f      r4.3<0>:f        {Compacted}
        mov (8|M0)               r58.0<1>:f    r43.0<4;1,0>:b                  
        mad (8|M0)               r13.0<1>:f    acc2.0<1;0>:f     r70.0<1;0>:f      r21.4<0>:f       {Compacted}
        mov (8|M0)               r8.0<4>:ub    r42.0<2;1,0>:ub                 
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r55.0<1;0>:f      r60.2<0>:f       {Compacted}
        xor (8|M0)               r12.0<2>:b    r3.3<4;1,0>:b     -128:w              
        mov (8|M0)               r59.0<4>:ub   r14.0<2;1,0>:ub                  {I@5}
        mad (8|M0)               r11.0<1>:f    acc3.0<1;0>:f     r70.0<1;0>:f      r40.4<0>:f       {Compacted,I@5}
        mad (8|M0)               r19.0<1>:f    r47.0<1;0>:f      r70.0<1;0>:f      r41.4<0>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     r50.0<1;0>:f      r70.0<1;0>:f      r44.4<0>:f       {Compacted}
        mad (8|M0)               r28.0<1>:f    r76.0<1;0>:f      r70.0<1;0>:f      r45.4<0>:f       {Compacted}
        mad (8|M0)               r34.0<1>:f    r77.0<1;0>:f      r70.0<1;0>:f      r48.4<0>:f       {Compacted}
        mad (8|M0)               r35.0<1>:f    r51.0<1;0>:f      r70.0<1;0>:f      r49.4<0>:f       {Compacted}
        mad (8|M0)               r39.0<1>:f    r27.0<1;0>:f      r70.0<1;0>:f      r52.4<0>:f       {Compacted}
        xor (8|M0)               r25.0<2>:b    r23.2<4;1,0>:b    -128:w              
        mov (8|M0)               r26.0<1>:f    r66.0<4;1,0>:b                  
        mov (8|M0)               r78.0<1>:f    r15.0<4;1,0>:b                  
        mov (8|M0)               r3.0<4>:ub    r71.0<2;1,0>:ub                 
        mad (8|M0)               r18.0<1>:f    r62.0<1;0>:f      r90.0<1;0>:f      r16.3<0>:f       {Compacted}
        mad (8|M0)               r42.0<1>:f    r72.0<1;0>:f      r90.0<1;0>:f      r17.3<0>:f       {Compacted,I@5}
        mad (8|M0)               r43.0<1>:f    r73.0<1;0>:f      r90.0<1;0>:f      r20.3<0>:f       {Compacted}
        mad (8|M0)               r46.0<1>:f    r54.0<1;0>:f      r90.0<1;0>:f      r32.3<0>:f       {Compacted}
        mad (8|M0)               r47.0<1>:f    r74.0<1;0>:f      r90.0<1;0>:f      r33.3<0>:f       {Compacted}
        mad (8|M0)               r50.0<1>:f    r53.0<1;0>:f      r90.0<1;0>:f      r36.3<0>:f       {Compacted}
        mad (8|M0)               r51.0<1>:f    r75.0<1;0>:f      r90.0<1;0>:f      r37.3<0>:f       {Compacted}
        xor (8|M0)               r27.0<2>:b    r31.1<4;1,0>:b    -128:w               {F@7}
        mad (8|M0)               r66.0<1>:f    r38.0<1;0>:f      r55.0<1;0>:f      r61.2<0>:f       {Compacted}
        mad (8|M0)               r62.0<1>:f    r63.0<1;0>:f      r55.0<1;0>:f      r64.2<0>:f       {Compacted}
        mad (8|M0)               r70.0<1>:f    r10.0<1;0>:f      r55.0<1;0>:f      r65.2<0>:f       {Compacted}
        mad (8|M0)               r71.0<1>:f    r80.0<1;0>:f      r55.0<1;0>:f      r68.2<0>:f       {Compacted,I@2}
        mad (8|M0)               r54.0<1>:f    r67.0<1;0>:f      r55.0<1;0>:f      r69.2<0>:f       {Compacted}
        mad (8|M0)               r72.0<1>:f    r81.0<1;0>:f      r55.0<1;0>:f      r92.2<0>:f       {Compacted}
        mad (8|M0)               r53.0<1>:f    r7.0<1;0>:f       r55.0<1;0>:f      r93.2<0>:f       {Compacted}
(W)     bfn.0xF8 (1|M0)          r6.7<1>:ud    r5.1<0;0>:ud      r85.6<0;0>:ud     r86.4<0>:ud      // s0&s1|s2
        mov (8|M0)               r122.0<1>:f   r59.0<4;1,0>:b                  
        mov (8|M0)               r15.0<4>:ub   r12.0<2;1,0>:ub                 
        mad (8|M0)               r22.0<1>:f    acc0.0<1;0>:f     r78.0<1;0>:f      r60.3<0>:f       {Compacted}
        shr (8|M0)               r73.0<1>:ud   r113.0<1;1,0>:ud  r5.2<0;1,0>:d    {$4.dst}
        mad (8|M0)               r74.0<1>:f    r13.0<1;0>:f      r58.0<1;0>:f      r21.5<0>:f       {Compacted}
        mov (8|M0)               r90.0<1>:f    r8.0<4;1,0>:b
        mov (8|M0)               r106.0<1>:f   r3.0<4;1,0>:b                   
        mad (8|M0)               acc3.0<1>:f   r11.0<1;0>:f      r58.0<1;0>:f      r40.5<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r19.0<1;0>:f      r58.0<1;0>:f      r41.5<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r9.0<1;0>:f       r58.0<1;0>:f      r44.5<0>:f       {Compacted}
        mad (8|M0)               r10.0<1>:f    r28.0<1;0>:f      r58.0<1;0>:f      r45.5<0>:f       {Compacted}
        mad (8|M0)               r63.0<1>:f    r34.0<1;0>:f      r58.0<1;0>:f      r48.5<0>:f       {Compacted}
        mad (8|M0)               r67.0<1>:f    r35.0<1;0>:f      r58.0<1;0>:f      r49.5<0>:f       {Compacted}
        mad (8|M0)               r75.0<1>:f    r39.0<1;0>:f      r58.0<1;0>:f      r52.5<0>:f       {Compacted}
        xor (8|M0)               r7.0<2>:b     r23.3<4;1,0>:b    -128:w              
        mad (8|M0)               r13.0<1>:f    r2.0<1;0>:f       r26.0<1;0>:f      r4.4<0>:f        {Compacted}
        mov (8|M0)               r8.0<4>:ub    r25.0<2;1,0>:ub                  {F@7}
        mad (8|M0)               r12.0<1>:f    r18.0<1;0>:f      r26.0<1;0>:f      r16.4<0>:f       {Compacted,I@4}
        mad (8|M0)               r19.0<1>:f    r42.0<1;0>:f      r26.0<1;0>:f      r17.4<0>:f       {Compacted}
        mad (8|M0)               r55.0<1>:f    r43.0<1;0>:f      r26.0<1;0>:f      r20.4<0>:f       {Compacted}
        mad (8|M0)               r28.0<1>:f    r46.0<1;0>:f      r26.0<1;0>:f      r32.4<0>:f       {Compacted}
        mad (8|M0)               r34.0<1>:f    r47.0<1;0>:f      r26.0<1;0>:f      r33.4<0>:f       {Compacted}
        mad (8|M0)               r35.0<1>:f    r50.0<1;0>:f      r26.0<1;0>:f      r36.4<0>:f       {Compacted}
        mad (8|M0)               r58.0<1>:f    r51.0<1;0>:f      r26.0<1;0>:f      r37.4<0>:f       {Compacted}
        xor (8|M0)               r9.0<2>:b     r31.2<4;1,0>:b    -128:w              
        mov (8|M0)               r2.0<4>:ub    r27.0<2;1,0>:ub                  {F@7}
        mad (8|M0)               r3.0<1>:f     r66.0<1;0>:f      r78.0<1;0>:f      r61.3<0>:f       {Compacted}
        mad (8|M0)               r11.0<1>:f    r62.0<1;0>:f      r78.0<1;0>:f      r64.3<0>:f       {Compacted}
        mad (8|M0)               r18.0<1>:f    r70.0<1;0>:f      r78.0<1;0>:f      r65.3<0>:f       {Compacted}
        mad (8|M0)               r39.0<1>:f    r71.0<1;0>:f      r78.0<1;0>:f      r68.3<0>:f       {Compacted}
        mad (8|M0)               r42.0<1>:f    r54.0<1;0>:f      r78.0<1;0>:f      r69.3<0>:f       {Compacted}
        mad (8|M0)               r43.0<1>:f    r72.0<1;0>:f      r78.0<1;0>:f      r92.3<0>:f       {Compacted}
        mad (8|M0)               r46.0<1>:f    r53.0<1;0>:f      r78.0<1;0>:f      r93.3<0>:f       {Compacted}
        mov (8|M0)               r94.0<1>:f    r15.0<4;1,0>:b
        mov (8|M0)               r23.0<1>:f    r73.0<4;1,0>:b                   {A@4}
        mad (8|M0)               r25.0<1>:f    r74.0<1;0>:f      r90.0<1;0>:f      r21.6<0>:f       {Compacted,I@3}
        mov (8|M0)               r59.0<1>:f    r8.0<4;1,0>:b                   
        shr (8|M0)               r27.0<1>:ud   r113.0<1;1,0>:ud  r6.7<0;1,0>:d   
        mad (8|M0)               r26.0<1>:f    acc3.0<1;0>:f     r90.0<1;0>:f      r40.6<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r90.0<1;0>:f      r41.6<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r90.0<1;0>:f      r44.6<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r10.0<1;0>:f      r90.0<1;0>:f      r45.6<0>:f       {Compacted}
        mad (8|M0)               r57.0<1>:f    r63.0<1;0>:f      r90.0<1;0>:f      r48.6<0>:f       {Compacted}
        mad (8|M0)               r66.0<1>:f    r67.0<1;0>:f      r90.0<1;0>:f      r49.6<0>:f       {Compacted}
        mad (8|M0)               r54.0<1>:f    r75.0<1;0>:f      r90.0<1;0>:f      r52.6<0>:f       {Compacted}
        mad (8|M0)               r53.0<1>:f    r13.0<1;0>:f      r106.0<1;0>:f     r4.5<0>:f        {Compacted}
        mov (8|M0)               r62.0<4>:ub   r7.0<2;1,0>:ub                  
        mov (8|M0)               r74.0<1>:f    r2.0<4;1,0>:b                    {I@3}
        mov (8|M0)               r8.0<4>:ub    r9.0<2;1,0>:ub                   {F@7}
        mad (8|M0)               r15.0<1>:f    r12.0<1;0>:f      r106.0<1;0>:f     r16.5<0>:f       {Compacted}
        mad (8|M0)               r14.0<1>:f    r19.0<1;0>:f      r106.0<1;0>:f     r17.5<0>:f       {Compacted}
        mad (8|M0)               r70.0<1>:f    r55.0<1;0>:f      r106.0<1;0>:f     r20.5<0>:f       {Compacted}
        mad (8|M0)               r38.0<1>:f    r28.0<1;0>:f      r106.0<1;0>:f     r32.5<0>:f       {Compacted}
        mad (8|M0)               r10.0<1>:f    r34.0<1;0>:f      r106.0<1;0>:f     r33.5<0>:f       {Compacted}
        mad (8|M0)               r71.0<1>:f    r35.0<1;0>:f      r106.0<1;0>:f     r36.5<0>:f       {Compacted}
        mad (8|M0)               r67.0<1>:f    r58.0<1;0>:f      r106.0<1;0>:f     r37.5<0>:f       {Compacted}
        xor (8|M0)               r29.0<2>:b    r31.3<4;1,0>:b    -128:w              
        mad (8|M0)               acc3.0<1>:f   r22.0<1;0>:f      r122.0<1;0>:f     r60.4<0>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r3.0<1;0>:f       r122.0<1;0>:f     r61.4<0>:f       {Compacted}
        mad (8|M0)               r12.0<1>:f    r11.0<1;0>:f      r122.0<1;0>:f     r64.4<0>:f       {Compacted}
        mad (8|M0)               r19.0<1>:f    r18.0<1;0>:f      r122.0<1;0>:f     r65.4<0>:f       {Compacted}
        mad (8|M0)               r55.0<1>:f    r39.0<1;0>:f      r122.0<1;0>:f     r68.4<0>:f       {Compacted}
        mad (8|M0)               r28.0<1>:f    r42.0<1;0>:f      r122.0<1;0>:f     r69.4<0>:f       {Compacted}
        mad (8|M0)               r34.0<1>:f    r43.0<1;0>:f      r122.0<1;0>:f     r92.4<0>:f       {Compacted}
        mad (8|M0)               r35.0<1>:f    r46.0<1;0>:f      r122.0<1;0>:f     r93.4<0>:f       {Compacted}
        mov (8|M0)               r2.0<1>:f     r27.0<4;1,0>:b                   {I@4}
        mad (8|M0)               r72.0<1>:f    r25.0<1;0>:f      r94.0<1;0>:f      r21.7<0>:f       {Compacted}
        mad (8|M0)               r73.0<1>:f    r26.0<1;0>:f      r94.0<1;0>:f      r40.7<0>:f       {Compacted}
        mad (8|M0)               r76.0<1>:f    acc1.0<1;0>:f     r94.0<1;0>:f      r41.7<0>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     r94.0<1;0>:f      r44.7<0>:f       {Compacted,I@2}
        mad (8|M0)               r77.0<1>:f    acc0.0<1;0>:f     r94.0<1;0>:f      r45.7<0>:f       {Compacted}
        mad (8|M0)               r80.0<1>:f    r57.0<1;0>:f      r94.0<1;0>:f      r48.7<0>:f       {Compacted}
        mad (8|M0)               r81.0<1>:f    r66.0<1;0>:f      r94.0<1;0>:f      r49.7<0>:f       {Compacted}
        mad (8|M0)               r84.0<1>:f    r54.0<1;0>:f      r94.0<1;0>:f      r52.7<0>:f       {Compacted}
        mul (8|M0)               r58.0<1>:f    r101.0<1;1,0>:f   r23.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r3.0<1>:f     r53.0<1;0>:f      r59.0<1;0>:f      r4.6<0>:f        {Compacted}
        mov (8|M0)               r11.0<1>:f    r62.0<4;1,0>:b                  
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r74.0<1;0>:f      r60.5<0>:f       {Compacted}
        mov (8|M0)               r42.0<1>:f    r8.0<4;1,0>:b                   
        mov (8|M0)               r27.0<4>:ub   r29.0<2;1,0>:ub                  {I@1}
        mad (8|M0)               r18.0<1>:f    r15.0<1;0>:f      r59.0<1;0>:f      r16.6<0>:f       {Compacted}
        mad (8|M0)               r21.0<1>:f    r14.0<1;0>:f      r59.0<1;0>:f      r17.6<0>:f       {Compacted}
        mad (8|M0)               r22.0<1>:f    r70.0<1;0>:f      r59.0<1;0>:f      r20.6<0>:f       {Compacted}
        mad (8|M0)               r23.0<1>:f    r38.0<1;0>:f      r59.0<1;0>:f      r32.6<0>:f       {Compacted}
        mad (8|M0)               r25.0<1>:f    r10.0<1;0>:f      r59.0<1;0>:f      r33.6<0>:f       {Compacted}
        mad (8|M0)               r26.0<1>:f    r71.0<1;0>:f      r59.0<1;0>:f      r36.6<0>:f       {Compacted}
        mad (8|M0)               r30.0<1>:f    r67.0<1;0>:f      r59.0<1;0>:f      r37.6<0>:f       {Compacted}
        mad (8|M0)               r44.0<1>:f    r13.0<1;0>:f      r74.0<1;0>:f      r61.5<0>:f       {Compacted}
        mad (8|M0)               r15.0<1>:f    r12.0<1;0>:f      r74.0<1;0>:f      r64.5<0>:f       {Compacted}
        mad (8|M0)               r14.0<1>:f    r19.0<1;0>:f      r74.0<1;0>:f      r65.5<0>:f       {Compacted}
        mad (8|M0)               r45.0<1>:f    r55.0<1;0>:f      r74.0<1;0>:f      r68.5<0>:f       {Compacted}
        mad (8|M0)               r38.0<1>:f    r28.0<1;0>:f      r74.0<1;0>:f      r69.5<0>:f       {Compacted}
        mad (8|M0)               r46.0<1>:f    r34.0<1;0>:f      r74.0<1;0>:f      r92.5<0>:f       {Compacted}
        mad (8|M0)               r47.0<1>:f    r35.0<1;0>:f      r74.0<1;0>:f      r93.5<0>:f       {Compacted}
        mad (8|M0)               r29.0<1>:f    acc3.0<1;0>:f     r42.0<1;0>:f      r60.6<0>:f       {Compacted,I@1}
        mul (8|M0)               r59.0<1>:f    r101.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted}
        mov (8|M0)               r50.0<1>:f    r27.0<4;1,0>:b                  
        mad (8|M0)               r10.0<1>:f    r112.0<1;0>:f     r72.0<1;0>:f      r58.0<1>:f       {Compacted}
        mad (8|M0)               r39.0<1>:f    r111.0<1;0>:f     r73.0<1;0>:f      r58.0<1>:f       {Compacted}
        mad (8|M0)               r40.0<1>:f    r110.0<1;0>:f     r76.0<1;0>:f      r58.0<1>:f       {Compacted}
        mad (8|M0)               r8.0<1>:f     r109.0<1;0>:f     r9.0<1;0>:f       r58.0<1>:f       {Compacted}
        mad (8|M0)               r41.0<1>:f    r108.0<1;0>:f     r77.0<1;0>:f      r58.0<1>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r107.0<1;0>:f     r80.0<1;0>:f      r58.0<1>:f       {Compacted}
        mad (8|M0)               r12.0<1>:f    r105.0<1;0>:f     r81.0<1;0>:f      r58.0<1>:f       {Compacted}
        mad (8|M0)               r19.0<1>:f    r104.0<1;0>:f     r84.0<1;0>:f      r58.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r3.0<1;0>:f       r11.0<1;0>:f      r4.7<0>:f        {Compacted}
        mad (8|M0)               acc2.0<1>:f   r18.0<1;0>:f      r11.0<1;0>:f      r16.7<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r21.0<1;0>:f      r11.0<1;0>:f      r17.7<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r22.0<1;0>:f      r11.0<1;0>:f      r20.7<0>:f       {Compacted}
        mad (8|M0)               r72.0<1>:f    r23.0<1;0>:f      r11.0<1;0>:f      r32.7<0>:f       {Compacted}
        mad (8|M0)               r73.0<1>:f    r25.0<1;0>:f      r11.0<1;0>:f      r33.7<0>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     r26.0<1;0>:f      r11.0<1;0>:f      r36.7<0>:f       {Compacted}
        mad (8|M0)               r76.0<1>:f    r30.0<1;0>:f      r11.0<1;0>:f      r37.7<0>:f       {Compacted}
        mad (8|M0)               r2.0<1>:f     r44.0<1;0>:f      r42.0<1;0>:f      r61.6<0>:f       {Compacted}
        mad (8|M0)               r3.0<1>:f     r15.0<1;0>:f      r42.0<1;0>:f      r64.6<0>:f       {Compacted}
        mad (8|M0)               r4.0<1>:f     r14.0<1;0>:f      r42.0<1;0>:f      r65.6<0>:f       {Compacted}
        mad (8|M0)               r21.0<1>:f    r45.0<1;0>:f      r42.0<1;0>:f      r68.6<0>:f       {Compacted}
        mad (8|M0)               r20.0<1>:f    r38.0<1;0>:f      r42.0<1;0>:f      r69.6<0>:f       {Compacted}
        mad (8|M0)               r22.0<1>:f    r46.0<1;0>:f      r42.0<1;0>:f      r92.6<0>:f       {Compacted}
        mad (8|M0)               r23.0<1>:f    r47.0<1;0>:f      r42.0<1;0>:f      r93.6<0>:f       {Compacted}
        shr (8|M0)               r7.0<1>:ud    r114.0<1;1,0>:ud  r5.2<0;1,0>:d   
        mad (8|M0)               r16.0<1>:f    r10.0<1;0>:f      acc3.0<1;0>:f     r59.0<1>:f       {Compacted}
        mad (8|M0)               r17.0<1>:f    r39.0<1;0>:f      acc2.0<1;0>:f     r59.0<1>:f       {Compacted}
        mad (8|M0)               r18.0<1>:f    r40.0<1;0>:f      acc0.0<1;0>:f     r59.0<1>:f       {Compacted}
        mad (8|M0)               r25.0<1>:f    r8.0<1;0>:f       acc1.0<1;0>:f     r59.0<1>:f       {Compacted}
        mad (8|M0)               r26.0<1>:f    r41.0<1;0>:f      r72.0<1;0>:f      r59.0<1>:f       {Compacted}
        mad (8|M0)               r27.0<1>:f    r13.0<1;0>:f      r73.0<1;0>:f      r59.0<1>:f       {Compacted}
        mad (8|M0)               r15.0<1>:f    r12.0<1;0>:f      r9.0<1;0>:f       r59.0<1>:f       {Compacted}
        mad (8|M0)               r14.0<1>:f    r19.0<1;0>:f      r76.0<1;0>:f      r59.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r29.0<1;0>:f      r50.0<1;0>:f      r60.7<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r50.0<1;0>:f      r61.7<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r3.0<1;0>:f       r50.0<1;0>:f      r64.7<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r4.0<1;0>:f       r50.0<1;0>:f      r65.7<0>:f       {Compacted}
        mad (8|M0)               r48.0<1>:f    r21.0<1;0>:f      r50.0<1;0>:f      r68.7<0>:f       {Compacted}
        mad (8|M0)               r49.0<1>:f    r20.0<1;0>:f      r50.0<1;0>:f      r69.7<0>:f       {Compacted}
        mad (8|M0)               r52.0<1>:f    r22.0<1;0>:f      r50.0<1;0>:f      r92.7<0>:f       {Compacted}
        mad (8|M0)               r53.0<1>:f    r23.0<1;0>:f      r50.0<1;0>:f      r93.7<0>:f       {Compacted}
(W)     or (1|M0)                r3.0<1>:d     r5.0<0;1,0>:d     96:w               {Compacted,F@6}
        mov (8|M0)               r28.0<1>:f    r7.0<4;1,0>:b                    {I@2}
(W)     add (1|M0)               r3.1<1>:d     r3.0<0;1,0>:d     r88.0<0;1,0>:d   {Compacted,I@1}
(W)     add (1|M0)               r3.2<1>:d     r3.0<0;1,0>:d     r89.0<0;1,0>:d   {Compacted}
(W)     add (1|M0)               r3.3<1>:d     r3.0<0;1,0>:d     r95.0<0;1,0>:d   {Compacted}
(W)     add (1|M0)               r3.4<1>:d     r3.0<0;1,0>:d     r96.0<0;1,0>:d   {Compacted}
(W)     add (1|M0)               r3.5<1>:d     r3.0<0;1,0>:d     r97.0<0;1,0>:d   {Compacted}
(W)     add (1|M0)               r3.6<1>:d     r3.0<0;1,0>:d     r98.0<0;1,0>:d   {Compacted}
(W)     add (1|M0)               r3.7<1>:d     r3.0<0;1,0>:d     r99.0<0;1,0>:d   {Compacted}
(W)     add (1|M0)               r4.0<1>:d     r3.0<0;1,0>:d     r100.0<0;1,0>:d  {Compacted,F@6}
        mul (8|M0)               r7.0<1>:f     r101.0<1;1,0>:f   r28.0<1;1,0>:f   {Compacted,F@1}
(W)     shl (1|M0)               r4.1<1>:d     r3.1<0;1,0>:d     2:w               {Compacted,I@7}
(W)     shl (1|M0)               r4.2<1>:d     r3.2<0;1,0>:d     2:w               {I@7}
(W)     shl (1|M0)               r4.3<1>:d     r3.3<0;1,0>:d     2:w               {Compacted,I@7}
(W)     shl (1|M0)               r4.4<1>:d     r3.4<0;1,0>:d     2:w               {I@7}
(W)     shl (1|M0)               r4.5<1>:d     r3.5<0;1,0>:d     2:w               {I@7}
(W)     shl (1|M0)               r4.6<1>:d     r3.6<0;1,0>:d     2:w               {I@7}
(W)     shl (1|M0)               r4.7<1>:d     r3.7<0;1,0>:d     2:w               {I@7}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@7}
        mad (8|M0)               r8.0<1>:f     r16.0<1;0>:f      acc3.0<1;0>:f     r7.0<1>:f        {Compacted,F@1}
        mad (8|M0)               r9.0<1>:f     r17.0<1;0>:f      acc2.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               r10.0<1>:f    r18.0<1;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               r11.0<1>:f    r25.0<1;0>:f      acc1.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               r12.0<1>:f    r26.0<1;0>:f      r48.0<1;0>:f      r7.0<1>:f        {Compacted}
        mad (8|M0)               r2.0<1>:f     r27.0<1;0>:f      r49.0<1;0>:f      r7.0<1>:f        {Compacted}
        mad (8|M0)               r13.0<1>:f    r15.0<1;0>:f      r52.0<1;0>:f      r7.0<1>:f        {Compacted}
        mad (8|M0)               r19.0<1>:f    r14.0<1;0>:f      r53.0<1;0>:f      r7.0<1>:f        {Compacted}
(W)     add (1|M0)               r20.0<1>:d    r4.7<0;1,0>:d     r5.7<0;1,0>:d    {I@2}
(W)     add (1|M0)               r7.0<1>:d     r4.1<0;1,0>:d     r5.7<0;1,0>:d    {F@1}
(W)     add (1|M0)               r14.0<1>:d    r4.2<0;1,0>:d     r5.7<0;1,0>:d   
(W)     add (1|M0)               r15.0<1>:d    r4.3<0;1,0>:d     r5.7<0;1,0>:d   
(W)     add (1|M0)               r16.0<1>:d    r4.4<0;1,0>:d     r5.7<0;1,0>:d   
(W)     add (1|M0)               r17.0<1>:d    r4.5<0;1,0>:d     r5.7<0;1,0>:d   
(W)     add (1|M0)               r18.0<1>:d    r4.6<0;1,0>:d     r5.7<0;1,0>:d   
(W)     add (1|M0)               r21.0<1>:d    r5.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted,I@7}
(W)     send.ugm (1|M0)          r49      r20     null:0  a0.0        0x2210C500           {ExBSO,A@7,$2} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r25      r7      null:0  a0.0        0x2210C500           {ExBSO,A@7,$3} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r28      r14     null:0  a0.0        0x2210C500           {ExBSO,A@6,$4} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r29      r15     null:0  a0.0        0x2210C500           {ExBSO,A@5,$5} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r32      r16     null:0  a0.0        0x2210C500           {ExBSO,A@4,$6} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r33      r17     null:0  a0.0        0x2210C500           {ExBSO,A@3,$7} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r48      r18     null:0  a0.0        0x2210C500           {ExBSO,A@2,$8} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r52      r21     null:0  a0.0        0x2210C500           {ExBSO,A@1,$9} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        add (8|M0)               r22.0<1>:d    r24.0<1;1,0>:d    1616928864:d              
        add (8|M0)               r56.0<1>:d    r56.0<1;1,0>:d    1616928864:d              
        xor (8|M0)               r3.0<2>:b     r22.0<4;1,0>:b    -128:w               {I@2}
        xor (8|M0)               r4.0<2>:b     r22.1<4;1,0>:b    -128:w              
        mov (8|M0)               r26.0<4>:ub   r3.0<2;1,0>:ub                   {I@2}
        xor (8|M0)               r5.0<2>:b     r22.2<4;1,0>:b    -128:w              
        sync.nop                             null                             {Compacted,$4.src}
        mov (8|M0)               r14.0<4>:ub   r4.0<2;1,0>:ub                   {I@3}
        sync.nop                             null                             {Compacted,$3.src}
        mov (8|M0)               r7.0<1>:f     r26.0<4;1,0>:b                   {I@3}
        xor (8|M0)               r15.0<2>:b    r22.3<4;1,0>:b    -128:w               {$5.src}
        sync.nop                             null                             {Compacted,$7.src}
        mov (8|M0)               r17.0<4>:ub   r5.0<2;1,0>:ub                   {I@3}
        mov (8|M0)               r38.0<1>:f    r14.0<4;1,0>:b                   {I@3}
        mov (8|M0)               r23.0<1>:d    r56.0<1;1,0>:d                  
        xor (8|M0)               r3.0<2>:b     r56.0<4;1,0>:b    -128:w              
        mov (8|M0)               r4.0<4>:ub    r15.0<2;1,0>:ub                  {I@4}
        mov (8|M0)               r70.0<1>:f    r17.0<4;1,0>:b                   {I@4}
        xor (8|M0)               r5.0<2>:b     r23.1<4;1,0>:b    -128:w               {I@3}
        mov (8|M0)               r102.0<1>:f   r4.0<4;1,0>:b                    {I@2}
        mov (8|M0)               r4.0<4>:ub    r5.0<2;1,0>:ub                   {A@1}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r85.7<0;1,0>:ud   0x3:uw             
        mad (8|M0)               acc3.0<1>:f   r85.4<0;0>:f      r7.0<1;0>:f       r25.0<0>:f       {Compacted,$3.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r38.0<1;0>:f      r25.1<0>:f       {Compacted}
        mad (8|M0)               r45.0<1>:f    acc3.0<1;0>:f     r70.0<1;0>:f      r25.2<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r85.4<0;0>:f      r7.0<1;0>:f       r28.0<0>:f       {Compacted,$4.dst}
        mad (8|M0)               acc0.0<1>:f   r85.4<0;0>:f      r7.0<1;0>:f       r29.0<0>:f       {Compacted,$5.dst}
        mad (8|M0)               acc1.0<1>:f   r85.4<0;0>:f      r7.0<1;0>:f       r32.0<0>:f       {Compacted,$6.dst}
        mad (8|M0)               acc3.0<1>:f   r85.4<0;0>:f      r7.0<1;0>:f       r33.0<0>:f       {Compacted,$7.dst}
        mad (8|M0)               r27.0<1>:f    r85.4<0;0>:f      r7.0<1;0>:f       r48.0<0>:f       {Compacted,$8.dst}
        mad (8|M0)               r26.0<1>:f    r85.4<0;0>:f      r7.0<1;0>:f       r49.0<0>:f       {Compacted,$2.dst}
        mad (8|M0)               r30.0<1>:f    r85.4<0;0>:f      r7.0<1;0>:f       r52.0<0>:f       {Compacted,$9.dst}
        mov (8|M0)               r7.0<4>:ub    r3.0<2;1,0>:ub                   {F@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r38.0<1;0>:f      r28.1<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r38.0<1;0>:f      r29.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r32.1<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r38.0<1;0>:f      r33.1<0>:f       {Compacted}
        mad (8|M0)               r42.0<1>:f    r27.0<1;0>:f      r38.0<1;0>:f      r48.1<0>:f       {Compacted}
        mad (8|M0)               r43.0<1>:f    r26.0<1;0>:f      r38.0<1;0>:f      r49.1<0>:f       {Compacted}
        mad (8|M0)               r44.0<1>:f    r30.0<1;0>:f      r38.0<1;0>:f      r52.1<0>:f       {Compacted}
        xor (8|M0)               r26.0<2>:b    r23.2<4;1,0>:b    -128:w               {F@2}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r70.0<1;0>:f      r28.2<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r70.0<1;0>:f      r29.2<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r70.0<1;0>:f      r32.2<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r70.0<1;0>:f      r33.2<0>:f       {Compacted}
        mad (8|M0)               r20.0<1>:f    r42.0<1;0>:f      r70.0<1;0>:f      r48.2<0>:f       {Compacted}
        mad (8|M0)               r21.0<1>:f    r43.0<1;0>:f      r70.0<1;0>:f      r49.2<0>:f       {Compacted}
        mad (8|M0)               r24.0<1>:f    r44.0<1;0>:f      r70.0<1;0>:f      r52.2<0>:f       {Compacted,F@7}
        mad (8|M0)               r27.0<1>:f    r45.0<1;0>:f      r102.0<1;0>:f     r25.3<0>:f       {Compacted}
        mov (8|M0)               r38.0<1>:f    r7.0<4;1,0>:b                    {I@2}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r102.0<1;0>:f     r28.3<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r102.0<1;0>:f     r29.3<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r102.0<1;0>:f     r32.3<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r102.0<1;0>:f     r33.3<0>:f       {Compacted}
        mad (8|M0)               r40.0<1>:f    r20.0<1;0>:f      r102.0<1;0>:f     r48.3<0>:f       {Compacted,F@7}
        mad (8|M0)               r41.0<1>:f    r21.0<1;0>:f      r102.0<1;0>:f     r49.3<0>:f       {Compacted,F@7}
        mad (8|M0)               r42.0<1>:f    r24.0<1;0>:f      r102.0<1;0>:f     r52.3<0>:f       {Compacted,F@7}
        xor (8|M0)               r3.0<2>:b     r23.3<4;1,0>:b    -128:w              
        mov (8|M0)               r70.0<1>:f    r4.0<4;1,0>:b                   
        mov (8|M0)               r7.0<4>:ub    r26.0<2;1,0>:ub                  {A@2}
        mad (8|M0)               r43.0<1>:f    r27.0<1;0>:f      r38.0<1;0>:f      r25.4<0>:f       {Compacted}
        mad (8|M0)               r44.0<1>:f    acc2.0<1;0>:f     r38.0<1;0>:f      r28.4<0>:f       {Compacted}
        mad (8|M0)               r15.0<1>:f    acc0.0<1;0>:f     r38.0<1;0>:f      r29.4<0>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    acc1.0<1;0>:f     r38.0<1;0>:f      r32.4<0>:f       {Compacted}
        mad (8|M0)               r17.0<1>:f    acc3.0<1;0>:f     r38.0<1;0>:f      r33.4<0>:f       {Compacted}
        mad (8|M0)               r18.0<1>:f    r40.0<1;0>:f      r38.0<1;0>:f      r48.4<0>:f       {Compacted,F@7}
        mad (8|M0)               r20.0<1>:f    r41.0<1;0>:f      r38.0<1;0>:f      r49.4<0>:f       {Compacted,F@7}
        mad (8|M0)               r21.0<1>:f    r42.0<1;0>:f      r38.0<1;0>:f      r52.4<0>:f       {Compacted,F@7}
        shr (8|M0)               r24.0<1>:ud   r114.0<1;1,0>:ud  r6.7<0;1,0>:d   
        mov (8|M0)               r4.0<4>:ub    r3.0<2;1,0>:ub                   {A@3}
        mov (8|M0)               r102.0<1>:f   r7.0<4;1,0>:b                    {I@3}
        mad (8|M0)               acc2.0<1>:f   r43.0<1;0>:f      r70.0<1;0>:f      r25.5<0>:f       {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   r44.0<1;0>:f      r70.0<1;0>:f      r28.5<0>:f       {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   r15.0<1;0>:f      r70.0<1;0>:f      r29.5<0>:f       {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   r16.0<1;0>:f      r70.0<1;0>:f      r32.5<0>:f       {Compacted,F@7}
        mad (8|M0)               r27.0<1>:f    r17.0<1;0>:f      r70.0<1;0>:f      r33.5<0>:f       {Compacted,F@7}
        mad (8|M0)               r30.0<1>:f    r18.0<1;0>:f      r70.0<1;0>:f      r48.5<0>:f       {Compacted,F@7}
        mad (8|M0)               r31.0<1>:f    r20.0<1;0>:f      r70.0<1;0>:f      r49.5<0>:f       {Compacted,F@7}
        mad (8|M0)               r34.0<1>:f    r21.0<1;0>:f      r70.0<1;0>:f      r52.5<0>:f       {Compacted,F@7}
        mov (8|M0)               r35.0<1>:f    r24.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r42.0<1>:f    r4.0<4;1,0>:b                    {I@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r102.0<1;0>:f     r25.6<0>:f       {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r102.0<1;0>:f     r28.6<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r102.0<1;0>:f     r29.6<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r102.0<1;0>:f     r32.6<0>:f       {Compacted}
        mad (8|M0)               r15.0<1>:f    r27.0<1;0>:f      r102.0<1;0>:f     r33.6<0>:f       {Compacted,F@7}
        mad (8|M0)               r16.0<1>:f    r30.0<1;0>:f      r102.0<1;0>:f     r48.6<0>:f       {Compacted,F@7}
        mad (8|M0)               r17.0<1>:f    r31.0<1;0>:f      r102.0<1;0>:f     r49.6<0>:f       {Compacted,F@7}
        mad (8|M0)               r18.0<1>:f    r34.0<1;0>:f      r102.0<1;0>:f     r52.6<0>:f       {Compacted,F@7}
        mul (8|M0)               r58.0<1>:f    r101.0<1;1,0>:f   r35.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r42.0<1;0>:f      r25.7<0>:f       {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r42.0<1;0>:f      r28.7<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r42.0<1;0>:f      r29.7<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r42.0<1;0>:f      r32.7<0>:f       {Compacted}
        mad (8|M0)               r41.0<1>:f    r15.0<1;0>:f      r42.0<1;0>:f      r33.7<0>:f       {Compacted,F@7}
        mad (8|M0)               r44.0<1>:f    r16.0<1;0>:f      r42.0<1;0>:f      r48.7<0>:f       {Compacted,F@7}
        mad (8|M0)               r45.0<1>:f    r17.0<1;0>:f      r42.0<1;0>:f      r49.7<0>:f       {Compacted,F@7}
        mad (8|M0)               r53.0<1>:f    r18.0<1;0>:f      r42.0<1;0>:f      r52.7<0>:f       {Compacted,F@7}
        mad (8|M0)               r112.0<1>:f   r8.0<1;0>:f       acc2.0<1;0>:f     r58.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r111.0<1>:f   r9.0<1;0>:f       acc0.0<1;0>:f     r58.0<1>:f       {Compacted}
        mad (8|M0)               r110.0<1>:f   r10.0<1;0>:f      acc1.0<1;0>:f     r58.0<1>:f       {Compacted}
        mad (8|M0)               r109.0<1>:f   r11.0<1;0>:f      acc3.0<1;0>:f     r58.0<1>:f       {Compacted}
        mad (8|M0)               r108.0<1>:f   r12.0<1;0>:f      r41.0<1;0>:f      r58.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r107.0<1>:f   r2.0<1;0>:f       r44.0<1;0>:f      r58.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r105.0<1>:f   r13.0<1;0>:f      r45.0<1;0>:f      r58.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r104.0<1>:f   r19.0<1;0>:f      r53.0<1;0>:f      r58.0<1>:f       {Compacted,F@7}
(~f0.1) goto (8|M0)                          L8104                  L8104                
L8072:
(W)     add (1|M0)               r85.7<1>:d    r85.7<0;1,0>:d    1:w              
(W)     jmpi                                 L1280                                
L8104:
        join (8|M0)                          L8184                                
L8120:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r85.2<0;1,0>:d    0:w              
(~f0.0) goto (8|M0)                          L8184                  L8184                
L8152:
(W)     add (1|M0)               r85.2<1>:d    r85.2<0;1,0>:d    1:w              
(W)     jmpi                                 L1096                                
L8184:
        join (8|M0)                          L8200                                
L8200:
(W)     shl (1|M0)               r2.0<1>:d     r85.0<0;1,0>:d    7:w               {Compacted,F@3}
        shl (8|M0)               r4.0<1>:d     r91.0<1;1,0>:d    2:w               {Compacted}
        add (8|M0)               r3.0<1>:d     r2.0<0;1,0>:d     r4.0<1;1,0>:d    {Compacted,I@1}
        add3 (8|M0)              r7.0<1>:d     r2.0<0;0>:d       r4.0<1;0>:d       512:w              
        send.slm (8|M0)          null     r3      r112:1  0x0            0x02000504           {A@2,$10} // wr:1+1, rd:0; store.slm.d32.a32
        add3 (8|M0)              r8.0<1>:d     r2.0<0;0>:d       r4.0<1;0>:d       1024:w              
        add3 (8|M0)              r9.0<1>:d     r2.0<0;0>:d       r4.0<1;0>:d       1536:w              
        add3 (8|M0)              r10.0<1>:d    r2.0<0;0>:d       r4.0<1;0>:d       2048:w              
        add3 (8|M0)              r11.0<1>:d    r2.0<0;0>:d       r4.0<1;0>:d       2560:w              
        add3 (8|M0)              r12.0<1>:d    r2.0<0;0>:d       r4.0<1;0>:d       3072:w              
        add3 (8|M0)              r3.0<1>:d     r2.0<0;0>:d       r4.0<1;0>:d       3584:w               {$10.src}
        send.slm (8|M0)          null     r7      r111:1  0x0            0x02000504           {A@7,$11} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r8      r110:1  0x0            0x02000504           {A@6,$12} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r9      r109:1  0x0            0x02000504           {A@5,$13} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r10     r108:1  0x0            0x02000504           {A@4,$14} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r11     r107:1  0x0            0x02000504           {A@3,$15} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r12     r105:1  0x0            0x02000504           {A@2,$0} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r3      r104:1  0x0            0x02000504           {A@1,$1} // wr:1+1, rd:0; store.slm.d32.a32
        sync.nop                             null                             {Compacted,$11.src}
(W)     send.slm (1|M0)          r7       r83     null:0  0x0            0x0210001F           {$2} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r13.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r13.10<1>:ub  r83.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r7.0<1;1,0>:ud                   {$2.dst}
(W)     send.gtwy (1|M0)         null     r13     null:0  0x0            0x02000004           {A@2,$3} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        mov (8|M0)               r116.0<1>:d   r1.0<1;1,0>:uw                  
(W)     mov (1|M0)               r5.0<1>:d     24:w                              
(W)     shl (1|M0)               r2.1<1>:d     r5.5<0;1,0>:d     3:w              
(W)     bfn.0xF8 (1|M0)          r86.5<1>:ud   r116.0<0;0>:ud    r5.0<0;0>:ud      r86.0<0>:ud      {I@2} // s0&s1|s2
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$12.src}
(W)     shl (1|M0)               r8.0<1>:d     r86.5<0;1,0>:d    2:w               {Compacted,I@2}
(W)     add (1|M0)               r2.0<1>:d     r86.5<0;1,0>:d    r5.5<0;1,0>:d   
        sync.nop                             null                             {Compacted,$1.src}
(W)     mov (1|M0)               r3.0<1>:f     r8.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r7.0<1>:d     r8.0<0;1,0>:d     r2.1<0;1,0>:d    {Compacted}
(W)     mad (1|M0)               r9.0<1>:d     r8.0<0;0>:d       r5.5<0;0>:d       12:w               {$13.src}
(W)     shl (1|M0)               r4.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@3}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r117     r3      null:0  a0.0        0x2210C500           {ExBSO,$4} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r119     r7      null:0  a0.0        0x2210C500           {ExBSO,A@3,$5} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r120     r9      null:0  a0.0        0x2210C500           {ExBSO,A@2,$6} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r118     r4      null:0  a0.0        0x2210C500           {ExBSO,A@1,$7} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        shr (8|M0)               r121.0<1>:ud  r116.0<1;1,0>:ud  5:w              
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r121.0<1;1,0>:ud  r85.1<0;1,0>:ud  {I@1}
(~f1.0) goto (8|M0)                          L13904                  L13904                
L8840:
        add (8|M0)               r2.0<1>:d     r86.1<0;1,0>:d    r121.0<1;1,0>:d  {Compacted}
        shl (8|M0)               r123.0<1>:d   r116.0<1;1,0>:d   2:w               {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
        shl (8|M0)               r3.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@2}
        shl (8|M0)               r13.0<1>:d    r121.0<1;1,0>:d   9:w               {Compacted,$3.src}
        sync.nop                             null                             {Compacted,$7.src}
        add (8|M0)               r4.0<1>:d     r3.0<1;1,0>:d     1:w               {Compacted,I@2}
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted}
        add (8|M0)               r7.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,$5.src}
(W)     mov (1|M0)               r86.6<1>:d    124:w                              
(W)     mach (1|M0)              r5.0<1>:d     r3.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r4.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@5}
(W)     mach (1|M0)              r8.0<1>:d     r4.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r7.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@5}
(W)     mov (1|M0)               a0.2<1>:ud    r6.3<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r6.7<1>:d     r86.5<0;1,0>:d    r5.0<0;1,0>:d    {I@5}
(W)     mach (1|M0)              r12.0<1>:d    r7.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted,$0.src}
        bfn.0xEA (8|M0)          r7.0<1>:ud    r13.0<1;0>:ud     r123.0<1;0>:ud    r86.6<0>:ud      // s0|s1&s2
        sync.nop                             null                             {Compacted,$14.src}
(W)     add (1|M0)               r10.1<1>:d    r86.5<0;1,0>:d    r8.0<0;1,0>:d    {I@6}
        send.slm (8|M0)          r19      r7      null:0  0x0            0x02100500           {A@2,$8} // wr:1+0, rd:1; load.slm.d32.a32
(W)     shl (1|M0)               r10.0<1>:d    r6.7<0;1,0>:d     2:w               {Compacted}
        or (8|M0)                r20.0<1>:d    r7.0<1;1,0>:d     128:w               {Compacted}
(W)     send.ugm (1|M0)          r4       r10     null:0  a0.2        0x2210C500           {ExBSO,A@2,$9} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.2]
        send.slm (8|M0)          r26      r20     null:0  0x0            0x02100500           {A@1,$10} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r9.0<1>:d     r3.0<1;1,0>:d     3:w               {Compacted,$6.src}
(W)     shl (1|M0)               r3.0<1>:d     r10.1<0;1,0>:d    2:w               {Compacted}
        or (8|M0)                r10.0<1>:d    r7.0<1;1,0>:d     256:w               {Compacted,$9.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
        send.slm (8|M0)          r23      r10     null:0  0x0            0x02100500           {A@2,$11} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r11.0<1>:d    r2.0<1;1,0>:d     4:w               {Compacted,$15.src}
(W)     mul (1|M0)               acc0.0<1>:d   r9.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r9.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted}
        or (8|M0)                r9.0<1>:d     r7.0<1;1,0>:d     384:w               {Compacted}
        send.ugm (8|M0)          r14      r11     null:0  a0.0        0x22403500           {ExBSO,A@4,$12} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     add (1|M0)               r3.1<1>:d     r86.5<0;1,0>:d    r12.0<0;1,0>:d  
        sync.nop                             null                             {Compacted,$8.dst}
        mul (8|M0)               acc0.0<1>:f   r19.0<1;1,0>:f    -1.442695e+00:f               {A@3}
        send.slm (8|M0)          r27      r9      null:0  0x0            0x02100500           {A@2,$13} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r8       r3      null:0  a0.2        0x2210C500           {ExBSO,$14} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.2]
(W)     mov (1|M0)               r86.7<1>:f    0xBF317200:f                              
(W)     add (1|M0)               r6.7<1>:d     r86.5<0;1,0>:d    r5.0<0;1,0>:d   
(W)     shl (1|M0)               r18.0<1>:d    r3.1<0;1,0>:d     2:w               {Compacted}
        rndz (8|M0)              r13.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        mul (8|M0)               acc0.0<1>:f   r26.0<1;1,0>:f    -1.442695e+00:f               {$10.dst}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r21      r18     null:0  a0.2        0x2210C500           {ExBSO,$15} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.2]
(W)     mov (1|M0)               r88.1<1>:f    0xB5BFBE8E:f                              
(W)     shl (1|M0)               r22.0<1>:d    r6.7<0;1,0>:d     2:w               {Compacted}
        mad (8|M0)               acc1.0<1>:f   -r19.0<1;0>:f     r13.0<1;0>:f      r86.7<0>:f       {Compacted,F@3}
        rndz (8|M0)              r28.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        mul (8|M0)               acc0.0<1>:f   r23.0<1;1,0>:f    -1.442695e+00:f               {$11.dst}
        sync.nop                             null                             {Compacted,I@1}
        sync.nop                             null                             {Compacted,$12.src}
(W)     send.ugm (1|M0)          r11      r22     null:0  a0.2        0x2210C500           {ExBSO,$0} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.2]
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r13.0<1;0>:f      r88.1<0>:f       {Compacted,F@4}
        mad (8|M0)               acc2.0<1>:f   -r26.0<1;0>:f     r28.0<1;0>:f      r86.7<0>:f       {Compacted,F@3}
        rndz (8|M0)              r29.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        mul (8|M0)               acc0.0<1>:f   r27.0<1;1,0>:f    -1.442695e+00:f               {$13.dst}
        mul (8|M0)               r20.0<1>:f    acc1.0<1;1,0>:f   1.442695e+00:f              
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r88.1<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   -r23.0<1;0>:f     r29.0<1;0>:f      r86.7<0>:f       {Compacted,F@4}
        math.exp (8|M0)          r24.0<1>:f    r13.0<1;1,0>:f                   {$1}
        rndz (8|M0)              r12.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        math.exp (8|M0)          r25.0<1>:f    r20.0<1;1,0>:f                   {@4,$2}
        mul (8|M0)               r9.0<1>:f     acc1.0<1;1,0>:f   1.442695e+00:f              
        mad (8|M0)               acc0.0<1>:f   acc2.0<1;0>:f     r29.0<1;0>:f      r88.1<0>:f       {Compacted}
        cmp (8|M0)    (gt)f0.0   null<1>:f     r19.0<1;1,0>:f    105.0:f              
        math.exp (8|M0)          r31.0<1>:f    r28.0<1;1,0>:f                   {$3}
        mad (8|M0)               acc1.0<1>:f   -r27.0<1;0>:f     r12.0<1;0>:f      r86.7<0>:f       {Compacted,F@4}
        sync.nop                             null                             {Compacted,$15.src}
        math.exp (8|M0)          r18.0<1>:f    r9.0<1;1,0>:f                    {@4,$8}
        mul (8|M0)               r3.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f               {$14.src}
        cmp (8|M0)    (lt)f1.1   null<1>:f     r19.0<1;1,0>:f    -105.0:f              
        cmp (8|M0)    (gt)f1.0   null<1>:f     r26.0<1;1,0>:f    105.0:f              
        sync.nop                             null                             {Compacted,$0.src}
        math.exp (8|M0)          r22.0<1>:f    r29.0<1;1,0>:f                   {$10}
        sync.nop                             null                             {Compacted,$2.dst}
        mul (8|M0)               acc0.0<1>:f   r24.0<1;1,0>:f    r25.0<1;1,0>:f   {Compacted,$1.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r12.0<1;0>:f      r88.1<0>:f       {Compacted}
        math.exp (8|M0)          r7.0<1>:f     r3.0<1;1,0>:f                    {@5,$11}
        cmp (8|M0)    (gt)f0.1   null<1>:f     r23.0<1;1,0>:f    105.0:f              
        sync.nop                             null                             {Compacted,$8.dst}
        mul (8|M0)               acc2.0<1>:f   r31.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted,$3.dst}
        add (8|M0)               r24.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r32.0<1>:f    acc1.0<1;1,0>:f   1.442695e+00:f              
(f0.0)  mov (8|M0)               r24.0<1>:f    1.0:f                              
        cmp (8|M0)    (lt)f0.0   null<1>:f     r26.0<1;1,0>:f    -105.0:f              
        math.exp (8|M0)          r10.0<1>:f    r12.0<1;1,0>:f                   {$13}
        sync.nop                             null                             {Compacted,$11.dst}
        mul (8|M0)               acc0.0<1>:f   r22.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,$10.dst}
        add (8|M0)               r31.0<1>:f    acc2.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r13.0<1>:f    r32.0<1;1,0>:f                   {@5,$1}
(~f1.1) sel (8|M0)               r3.0<1>:f     r24.0<1;1,0>:f    inf:f               {F@4}
(f1.0)  mov (8|M0)               r31.0<1>:f    1.0:f                              
        cmp (8|M0)    (lt)f1.1   null<1>:f     r23.0<1;1,0>:f    -105.0:f              
        add (8|M0)               r22.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
        cmp (8|M0)    (gt)f1.0   null<1>:f     r27.0<1;1,0>:f    105.0:f              
(~f0.0) sel (8|M0)               r9.0<1>:f     r31.0<1;1,0>:f    inf:f               {F@4}
(f0.1)  mov (8|M0)               r22.0<1>:f    1.0:f                              
        sync.nop                             null                             {Compacted,$1.dst}
        mul (8|M0)               acc0.0<1>:f   r10.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$13.dst}
        and (8|M0)    (eq)f0.0   r12.0<1>:d    r3.0<1;1,0>:d     2139095040:d               {F@3}
        cmp (8|M0)    (lt)f0.1   null<1>:f     r27.0<1;1,0>:f    -105.0:f              
(~f1.1) sel (8|M0)               r7.0<1>:f     r22.0<1;1,0>:f    inf:f               {F@3}
        and (8|M0)    (eq)f1.1   r18.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@1}
        add (8|M0)               r10.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
(f1.0)  mov (8|M0)               r10.0<1>:f    1.0:f                              
        and (8|M0)    (eq)f1.0   null<1>:d     r3.0<1;1,0>:d     8388607:d               {F@1}
(W)     mov (1|M0)               r5.1<1>:hf    0x1:hf                             
(W)     mov (1|M0)               r5.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
(~f0.1) sel (8|M0)               r13.0<1>:f    r10.0<1;1,0>:f    inf:f              
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud              {A@1}
(W)     mov (1|M0)               r5.1<1>:f     0x4F800000:f                               {Compacted}
        cmp (8|M0)    (eq)f1.1   null<1>:d     r12.0<1;1,0>:d    0:w              
(f1.0)  sel (8|M0)               r23.0<1>:uw   r5.1<0;1,0>:uw    0x0:uw             
(W)     mov (1|M0)               f1.0<1>:uw    r5.0<0;1,0>:uw                   {I@4}
(f0.0)  sel (8|M0)               r19.0<1>:f    r5.1<0;1,0>:f     1.0:f               {F@1}
(f0.1)  mov (8|M0)               r19.0<1>:f    0x2F800000:f                              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r18.0<1;1,0>:d    0:w               {F@1}
(f1.1)  sel (8|M0)               r20.0<1>:uw   r5.1<0;1,0>:uw    0x0:uw             
(f1.0)  sel (8|M0)               r10.0<1>:f    r5.1<0;1,0>:f     1.0:f              
        and (8|M0)    (eq)f1.1   r22.0<1>:d    r7.0<1;1,0>:d     2139095040:d              
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r18.0<1;1,0>:ud   0x64000000:ud              {F@1}
        and (8|M0)    (eq)f0.0   null<1>:d     r9.0<1;1,0>:d     8388607:d              
(W)     mov (1|M0)               r5.4<1>:uw    f0.1<0;1,0>:uw                  
(f0.1)  sel (8|M0)               r12.0<1>:uw   r5.1<0;1,0>:uw    0x0:uw             
        and (8|M0)    (eq)f0.1   r24.0<1>:d    r13.0<1;1,0>:d    2139095040:d              
(f1.0)  mov (8|M0)               r10.0<1>:f    0x2F800000:f                              
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r22.0<1;1,0>:ud   0x64000000:ud              {A@1}
(f0.0)  sel (8|M0)               r25.0<1>:uw   r5.1<0;1,0>:uw    0x0:uw             
(W)     mov (1|M0)               r6.14<1>:uw   f0.1<0;1,0>:uw                   {Compacted}
        and (8|M0)    (eq)f0.0   null<1>:d     r7.0<1;1,0>:d     8388607:d              
(f1.1)  sel (8|M0)               r27.0<1>:f    r5.1<0;1,0>:f     1.0:f              
(f1.0)  mov (8|M0)               r27.0<1>:f    0x2F800000:f                              
(W)     mov (1|M0)               f1.0<1>:uw    r6.14<0;1,0>:uw                  {A@1}
        cmp (8|M0)    (eq)f0.1   null<1>:d     r22.0<1;1,0>:d    0:w              
(f0.0)  sel (8|M0)               r29.0<1>:uw   r5.1<0;1,0>:uw    0x0:uw             
        and (8|M0)    (eq)f0.0   null<1>:d     r13.0<1;1,0>:d    8388607:d              
        or (8|M0)     (ne)f1.1   null<1>:uw    r20.0<1;1,0>:uw   r23.0<1;1,0>:uw 
(f1.0)  sel (8|M0)               r20.0<1>:f    r5.1<0;1,0>:f     1.0:f               {I@1}
(W)     mov (1|M0)               f1.0<1>:uw    r5.4<0;1,0>:uw                   {F@1}
        or (8|M0)     (ne)f1.0   null<1>:uw    r12.0<1;1,0>:uw   r25.0<1;1,0>:uw 
(f0.1)  sel (8|M0)               r28.0<1>:uw   r5.1<0;1,0>:uw    0x0:uw             
(W)     mov (1|M0)               r5.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r24.0<1;1,0>:ud   0x64000000:ud             
(W)     mov (1|M0)               r5.4<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f1.0<1>:uw    r5.0<0;1,0>:uw                   {I@3}
        sync.nop                             null                             {Compacted,$12.dst}
        mul (8|M0)               acc0.0<1>:f   r4.0<1;1,0>:f     r14.0<1;1,0>:f   {Compacted,$9.dst}
        cmp (8|M0)    (eq)f0.0   null<1>:d     r24.0<1;1,0>:d    0:w               {Compacted}
(W)     mov (1|M0)               r4.0<1>:uw    f0.1<0;1,0>:uw                   {Compacted,F@1}
(f1.0)  sel (8|M0)               r24.0<1>:uw   r5.1<0;1,0>:uw    0x0:uw             
(W)     mov (1|M0)               f1.0<1>:uw    r4.0<0;1,0>:uw                   {I@2}
        mul (8|M0)               r26.0<1>:f    r3.0<1;1,0>:f     r19.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f1.1<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        or (8|M0)     (ne)f0.1   null<1>:uw    r28.0<1;1,0>:uw   r29.0<1;1,0>:uw 
(f0.0)  sel (8|M0)               r31.0<1>:uw   r5.1<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r30.0<1>:f    r9.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r8.0<1;1,0>:f     r15.0<1;1,0>:f   {Compacted,$14.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r117.0<1;1,0>:f  {Compacted,$4.dst}
        math.inv (8|M0)          r26.0<1>:f    r26.0<1;1,0>:f                   {@4,$2}
(f1.0)  mov (8|M0)               r20.0<1>:f    0x2F800000:f                              
        or (8|M0)     (ne)f0.0   null<1>:uw    r31.0<1;1,0>:uw   r24.0<1;1,0>:uw  {I@1}
(W)     not (1|M0)               f1.0<1>:uw    r5.4<0;1,0>:uw                   {F@1}
        mul (8|M0)               r32.0<1>:f    r7.0<1;1,0>:f     r27.0<1;1,0>:f   {Compacted}
        math.inv (8|M0)          r30.0<1>:f    r30.0<1;1,0>:f                   {$3}
        mul (8|M0)               acc2.0<1>:f   r21.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted,$15.dst}
(W)     not (1|M0)               f0.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r118.0<1;1,0>:f  {Compacted,$7.dst}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc0.0<1;1,0>:f   r3.0<1;1,0>:f   
        mul (8|M0)               acc3.0<1>:f   r11.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,$0.dst}
        mul (8|M0)               acc0.0<1>:f   r26.0<1;1,0>:f    acc0.0<1;1,0>:f  {$2.dst}
        mul (8|M0)               r18.0<1>:f    r13.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted}
        math.inv (8|M0)          r32.0<1>:f    r32.0<1;1,0>:f                   {@7,$4}
(W)     not (1|M0)               f0.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r119.0<1;1,0>:f  {Compacted,$5.dst}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc1.0<1;1,0>:f   r9.0<1;1,0>:f    {I@3}
        mul (8|M0)               acc1.0<1>:f   r30.0<1;1,0>:f    acc1.0<1;1,0>:f  {$3.dst}
        mul (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r120.0<1;1,0>:f  {Compacted,$6.dst}
        mul (8|M0)               r26.0<1>:f    acc0.0<1;1,0>:f   r19.0<1;1,0>:f   {Compacted}
        math.inv (8|M0)          r18.0<1>:f    r18.0<1;1,0>:f                   {@6,$7}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {I@2}
(f1.1)  mov (8|M0)               r26.0<1>:f    1.0:f                              
        mul (8|M0)               acc0.0<1>:f   r32.0<1;1,0>:f    acc2.0<1;1,0>:f  {$4.dst}
        mul (8|M0)               r30.0<1>:f    acc1.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc3.0<1;1,0>:f   r13.0<1;1,0>:f   {I@1}
        add (8|M0)               acc1.0<1>:f   r26.0<1;1,0>:f    0.0:f               {Compacted,F@4}
(f1.0)  mov (8|M0)               r30.0<1>:f    1.0:f                              
        mul (8|M0)               r18.0<1>:f    r18.0<1;1,0>:f    acc3.0<1;1,0>:f  {$7.dst}
        mul (8|M0)               r32.0<1>:f    acc0.0<1;1,0>:f   r27.0<1;1,0>:f   {Compacted}
        add (8|M0)               r8.0<1>:f     acc1.0<1;1,0>:f   r30.0<1;1,0>:f   {Compacted,F@3}
(f0.1)  mov (8|M0)               r32.0<1>:f    1.0:f                              
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted,A@2}
        add (8|M0)               r124.0<1>:d   r121.0<1;1,0>:d   4:w               {Compacted}
        mul (8|M0)               r18.0<1>:f    r18.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc2.0<1>:f   r8.0<1;1,0>:f     r32.0<1;1,0>:f   {Compacted,F@2}
(W)     mach (1|M0)              r4.0<1>:d     r2.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted}
(f0.0)  mov (8|M0)               r18.0<1>:f    1.0:f                              
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r124.0<1;1,0>:ud  r85.1<0;1,0>:ud  {I@3}
(W)     add (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     r86.5<0;1,0>:d   {Compacted,I@3}
        add (8|M0)               r18.0<1>:f    acc2.0<1;1,0>:f   r18.0<1;1,0>:f   {Compacted,F@1}
(W)     shl (1|M0)               r3.0<1>:d     r5.0<0;1,0>:d     2:w               {Compacted,I@1}
        mul (8|M0)               r18.0<1>:f    r18.0<1;1,0>:f    0.25:f               {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r3      r18:1   a0.0        0x2200B704           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.1) goto (8|M0)                          L13904                  L13904                
L11416:
        add3 (8|M0)              r2.0<1>:d     r86.1<0;0>:d      r121.0<1;0>:d     4:w              
        shl (8|M0)               r13.0<1>:d    r124.0<1;1,0>:d   9:w               {Compacted}
        sync.nop                             null                             {Compacted,$8.src}
        shl (8|M0)               r3.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@2}
(W)     mov (1|M0)               a0.2<1>:ud    r6.3<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@2}
        add (8|M0)               r4.0<1>:d     r3.0<1;1,0>:d     1:w               {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r3.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r4.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@3}
(W)     add (1|M0)               r6.7<1>:d     r86.5<0;1,0>:d    r5.0<0;1,0>:d    {I@3}
        bfn.0xEA (8|M0)          r19.0<1>:ud   r13.0<1;0>:ud     r123.0<1;0>:ud    r86.6<0>:ud      // s0|s1&s2
(W)     mach (1|M0)              r8.0<1>:d     r4.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted}
        shl (8|M0)               r11.0<1>:d    r2.0<1;1,0>:d     4:w               {Compacted}
(W)     shl (1|M0)               r10.0<1>:d    r6.7<0;1,0>:d     2:w               {Compacted,I@4}
        send.slm (8|M0)          r22      r19     null:0  0x0            0x02100500           {A@4,$9} // wr:1+0, rd:1; load.slm.d32.a32
        or (8|M0)                r20.0<1>:d    r19.0<1;1,0>:d    128:w               {Compacted}
(W)     add (1|M0)               r10.1<1>:d    r86.5<0;1,0>:d    r8.0<0;1,0>:d    {I@4}
        send.ugm (8|M0)          r15      r11     null:0  a0.0        0x22403500           {ExBSO,A@4,$10} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r14      r10     null:0  a0.2        0x2210C500           {ExBSO,A@1,$11} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.2]
        send.slm (8|M0)          r26      r20     null:0  0x0            0x02100500           {$12} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r7.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted}
(W)     shl (1|M0)               r4.0<1>:d     r10.1<0;1,0>:d    2:w               {Compacted}
        or (8|M0)                r10.0<1>:d    r19.0<1;1,0>:d    256:w               {Compacted,$11.src}
(W)     mul (1|M0)               acc0.0<1>:d   r7.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@3}
        send.slm (8|M0)          r34      r10     null:0  0x0            0x02100500           {A@2,$13} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r9.0<1>:d     r3.0<1;1,0>:d     3:w               {Compacted}
(W)     mach (1|M0)              r12.0<1>:d    r7.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r9.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@2}
(W)     add (1|M0)               r3.0<1>:d     r86.5<0;1,0>:d    r12.0<0;1,0>:d   {Compacted,I@2}
        mul (8|M0)               acc2.0<1>:f   r22.0<1;1,0>:f    -1.442695e+00:f               {$9.dst}
(W)     mach (1|M0)              r5.0<1>:d     r9.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted}
        or (8|M0)                r9.0<1>:d     r19.0<1;1,0>:d    384:w               {Compacted}
(W)     send.ugm (1|M0)          r8       r4      null:0  a0.2        0x2210C500           {ExBSO,$14} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.2]
(W)     shl (1|M0)               r7.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@3}
        rndz (8|M0)              r4.0<1>:f     acc2.0<1;1,0>:f                  {Compacted,$14.src}
        sync.nop                             null                             {Compacted,$12.dst}
        mul (8|M0)               acc0.0<1>:f   r26.0<1;1,0>:f    -1.442695e+00:f               {I@3}
        sync.nop                             null                             {Compacted,I@2}
        send.slm (8|M0)          r27      r9      null:0  0x0            0x02100500           {$15} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r21      r7      null:0  a0.2        0x2210C500           {ExBSO,$0} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.2]
        mad (8|M0)               acc1.0<1>:f   -r22.0<1;0>:f     r4.0<1;0>:f       r86.7<0>:f       {Compacted,F@2}
        rndz (8|M0)              r13.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        mul (8|M0)               acc0.0<1>:f   r34.0<1;1,0>:f    -1.442695e+00:f               {$13.dst}
(W)     add (1|M0)               r6.7<1>:d     r86.5<0;1,0>:d    r5.0<0;1,0>:d   
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r4.0<1;0>:f       r88.1<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   -r26.0<1;0>:f     r13.0<1;0>:f      r86.7<0>:f       {Compacted,F@3}
        rndz (8|M0)              r20.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
(W)     shl (1|M0)               r23.0<1>:d    r6.7<0;1,0>:d     2:w               {Compacted,I@1}
        mul (8|M0)               r24.0<1>:f    acc1.0<1;1,0>:f   1.442695e+00:f              
        mad (8|M0)               acc0.0<1>:f   acc2.0<1;0>:f     r13.0<1;0>:f      r88.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   -r34.0<1;0>:f     r20.0<1;0>:f      r86.7<0>:f       {Compacted,F@3}
        sync.nop                             null                             {Compacted,I@1}
        sync.nop                             null                             {Compacted,$10.src}
(W)     send.ugm (1|M0)          r11      r23     null:0  a0.2        0x2210C500           {ExBSO,$1} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.2]
        sync.nop                             null                             {Compacted,$15.src}
        math.exp (8|M0)          r9.0<1>:f     r4.0<1;1,0>:f                    {$2}
        mul (8|M0)               r10.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r19.0<1>:f    r24.0<1;1,0>:f                   {@4,$3}
        mul (8|M0)               acc0.0<1>:f   r27.0<1;1,0>:f    -1.442695e+00:f               {$15.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r88.1<0>:f       {Compacted}
        cmp (8|M0)    (gt)f1.1   null<1>:f     r22.0<1;1,0>:f    105.0:f              
        math.exp (8|M0)          r25.0<1>:f    r13.0<1;1,0>:f                   {$4}
        rndz (8|M0)              r12.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        sync.nop                             null                             {Compacted,$0.src}
        math.exp (8|M0)          r7.0<1>:f     r10.0<1;1,0>:f                   {@5,$5}
        mul (8|M0)               r3.0<1>:f     acc1.0<1;1,0>:f   1.442695e+00:f              
        cmp (8|M0)    (lt)f0.1   null<1>:f     r22.0<1;1,0>:f    -105.0:f              
        cmp (8|M0)    (gt)f0.0   null<1>:f     r26.0<1;1,0>:f    105.0:f              
        math.exp (8|M0)          r29.0<1>:f    r20.0<1;1,0>:f                   {$6}
        sync.nop                             null                             {Compacted,$3.dst}
        mul (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     r19.0<1;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               acc1.0<1>:f   -r27.0<1;0>:f     r12.0<1;0>:f      r86.7<0>:f       {Compacted,F@5}
        sync.nop                             null                             {Compacted,$1.src}
        math.exp (8|M0)          r23.0<1>:f    r3.0<1;1,0>:f                    {@5,$7}
        cmp (8|M0)    (lt)f1.0   null<1>:f     r26.0<1;1,0>:f    -105.0:f              
        sync.nop                             null                             {Compacted,$5.dst}
        mul (8|M0)               acc2.0<1>:f   r25.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,$4.dst}
        add (8|M0)               r9.0<1>:f     acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     r12.0<1;0>:f      r88.1<0>:f       {Compacted}
(f1.1)  mov (8|M0)               r9.0<1>:f     1.0:f                              
        cmp (8|M0)    (gt)f1.1   null<1>:f     r34.0<1;1,0>:f    105.0:f              
        sync.nop                             null                             {Compacted,$7.dst}
        mul (8|M0)               acc1.0<1>:f   r29.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted,$6.dst}
        add (8|M0)               r25.0<1>:f    acc2.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r28.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
(~f0.1) sel (8|M0)               r3.0<1>:f     r9.0<1;1,0>:f     inf:f               {F@5}
(f0.0)  mov (8|M0)               r25.0<1>:f    1.0:f                              
        cmp (8|M0)    (lt)f0.1   null<1>:f     r34.0<1;1,0>:f    -105.0:f              
        math.exp (8|M0)          r4.0<1>:f     r12.0<1;1,0>:f                   {$8}
        add (8|M0)               r29.0<1>:f    acc1.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r13.0<1>:f    r28.0<1;1,0>:f                   {@5,$9}
(~f1.0) sel (8|M0)               r7.0<1>:f     r25.0<1;1,0>:f    inf:f               {F@3}
(f1.1)  mov (8|M0)               r29.0<1>:f    1.0:f                              
        cmp (8|M0)    (gt)f0.0   null<1>:f     r27.0<1;1,0>:f    105.0:f              
        and (8|M0)    (eq)f1.0   r10.0<1>:d    r3.0<1;1,0>:d     2139095040:d               {F@3}
        sync.nop                             null                             {Compacted,$8.src}
(~f0.1) sel (8|M0)               r12.0<1>:f    r29.0<1;1,0>:f    inf:f               {F@2}
        and (8|M0)    (eq)f0.1   r9.0<1>:d     r7.0<1;1,0>:d     2139095040:d               {F@1}
(W)     mov (1|M0)               r5.1<1>:f     0x4F800000:f                               {Compacted}
        sync.nop                             null                             {Compacted,$9.dst}
        mul (8|M0)               acc0.0<1>:f   r4.0<1;1,0>:f     r13.0<1;1,0>:f   {Compacted,$8.dst}
        cmp (8|M0)    (lt)f1.1   null<1>:f     r27.0<1;1,0>:f    -105.0:f              
(f1.0)  sel (8|M0)               r19.0<1>:f    r5.1<0;1,0>:f     1.0:f               {F@3}
        add (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   1.0:f               {Compacted}
(W)     mov (1|M0)               r5.0<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud              {A@2}
(f0.0)  mov (8|M0)               r4.0<1>:f     1.0:f                              
        cmp (8|M0)    (eq)f0.0   null<1>:d     r10.0<1;1,0>:d    0:w               {Compacted,F@1}
(~f1.1) sel (8|M0)               r13.0<1>:f    r4.0<1;1,0>:f     inf:f              
(W)     mov (1|M0)               f1.1<1>:uw    r5.0<0;1,0>:uw                   {A@1}
(W)     mov (1|M0)               r5.1<1>:hf    0x1:hf                             
        and (8|M0)    (eq)f0.1   null<1>:d     r3.0<1;1,0>:d     8388607:d              
(f1.0)  mov (8|M0)               r19.0<1>:f    0x2F800000:f                              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r9.0<1;1,0>:d     0:w               {F@1}
(f0.0)  sel (8|M0)               r20.0<1>:uw   r5.1<0;1,0>:uw    0x0:uw             
(f1.1)  sel (8|M0)               r24.0<1>:f    r5.1<0;1,0>:f     1.0:f              
        and (8|M0)    (eq)f0.0   r22.0<1>:d    r12.0<1;1,0>:d    2139095040:d              
        cmp (8|M0)    (ge)f1.1   null<1>:ud    r9.0<1;1,0>:ud    0x64000000:ud              {F@1}
(f0.1)  sel (8|M0)               r23.0<1>:uw   r5.1<0;1,0>:uw    0x0:uw             
(W)     mov (1|M0)               r4.0<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
(f1.0)  sel (8|M0)               r10.0<1>:uw   r5.1<0;1,0>:uw    0x0:uw             
        and (8|M0)    (eq)f0.1   null<1>:d     r7.0<1;1,0>:d     8388607:d              
        and (8|M0)    (eq)f1.0   r25.0<1>:d    r13.0<1;1,0>:d    2139095040:d              
(f1.1)  mov (8|M0)               r24.0<1>:f    0x2F800000:f                              
        cmp (8|M0)    (ge)f1.1   null<1>:ud    r22.0<1;1,0>:ud   0x64000000:ud              {A@1}
(f0.1)  sel (8|M0)               r26.0<1>:uw   r5.1<0;1,0>:uw    0x0:uw             
(W)     mov (1|M0)               r4.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        and (8|M0)    (eq)f0.1   null<1>:d     r12.0<1;1,0>:d    8388607:d              
(f0.0)  sel (8|M0)               r28.0<1>:f    r5.1<0;1,0>:f     1.0:f              
(f1.1)  mov (8|M0)               r28.0<1>:f    0x2F800000:f                              
(W)     mov (1|M0)               f1.1<1>:uw    r4.1<0;1,0>:uw                   {A@1}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r22.0<1;1,0>:d    0:w              
(f0.1)  sel (8|M0)               r30.0<1>:uw   r5.1<0;1,0>:uw    0x0:uw             
        and (8|M0)    (eq)f0.1   null<1>:d     r13.0<1;1,0>:d    8388607:d              
        sync.nop                             null                             {Compacted,$11.dst}
        mul (8|M0)               acc0.0<1>:f   r14.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,$10.dst}
(f1.1)  sel (8|M0)               r14.0<1>:f    r5.1<0;1,0>:f     1.0:f              
(W)     mov (1|M0)               f1.1<1>:uw    r4.0<0;1,0>:uw                   {F@1}
        or (8|M0)     (ne)f1.1   null<1>:uw    r10.0<1;1,0>:uw   r26.0<1;1,0>:uw 
(f1.0)  sel (8|M0)               r29.0<1>:uw   r5.1<0;1,0>:uw    0x0:uw             
(W)     mov (1|M0)               r4.2<1>:uw    f0.1<0;1,0>:uw                  
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r25.0<1;1,0>:ud   0x64000000:ud             
(W)     mov (1|M0)               r4.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r4.2<0;1,0>:uw                   {I@3}
        or (8|M0)     (ne)f0.0   null<1>:uw    r20.0<1;1,0>:uw   r23.0<1;1,0>:uw 
        cmp (8|M0)    (eq)f0.1   null<1>:d     r25.0<1;1,0>:d    0:w              
(W)     mov (1|M0)               r4.3<1>:uw    f1.0<0;1,0>:uw                  
(f1.1)  sel (8|M0)               r25.0<1>:uw   r5.1<0;1,0>:uw    0x0:uw             
(W)     mov (1|M0)               f1.1<1>:uw    r4.3<0;1,0>:uw                   {I@2}
        mul (8|M0)               r27.0<1>:f    r3.0<1;1,0>:f     r19.0<1;1,0>:f   {Compacted}
        or (8|M0)     (ne)f1.0   null<1>:uw    r29.0<1;1,0>:uw   r30.0<1;1,0>:uw 
(W)     not (1|M0)               f0.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(f0.1)  sel (8|M0)               r23.0<1>:uw   r5.1<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r31.0<1>:f    r7.0<1;1,0>:f     r24.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r8.0<1;1,0>:f     r16.0<1;1,0>:f   {Compacted,$14.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r117.0<1;1,0>:f  {Compacted}
        math.inv (8|M0)          r27.0<1>:f    r27.0<1;1,0>:f                   {@4,$12}
(f1.1)  mov (8|M0)               r14.0<1>:f    0x2F800000:f                              
        or (8|M0)     (ne)f0.1   null<1>:uw    r23.0<1;1,0>:uw   r25.0<1;1,0>:uw  {I@1}
(W)     not (1|M0)               f1.1<1>:uw    r4.0<0;1,0>:uw                   {F@1}
        mul (8|M0)               r32.0<1>:f    r12.0<1;1,0>:f    r28.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f1.0<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        math.inv (8|M0)          r31.0<1>:f    r31.0<1;1,0>:f                   {$13}
        mul (8|M0)               acc2.0<1>:f   r21.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,$0.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r118.0<1;1,0>:f  {Compacted}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc0.0<1;1,0>:f   r3.0<1;1,0>:f   
        mul (8|M0)               acc0.0<1>:f   r27.0<1;1,0>:f    acc0.0<1;1,0>:f  {$12.dst}
        mul (8|M0)               r10.0<1>:f    r13.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r11.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted,$1.dst}
        math.inv (8|M0)          r32.0<1>:f    r32.0<1;1,0>:f                   {@7,$14}
(W)     not (1|M0)               f0.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r119.0<1;1,0>:f  {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {I@3}
        mul (8|M0)               acc1.0<1>:f   r31.0<1;1,0>:f    acc1.0<1;1,0>:f  {$13.dst}
        mul (8|M0)               r27.0<1>:f    acc0.0<1;1,0>:f   r19.0<1;1,0>:f   {Compacted}
        math.inv (8|M0)          r10.0<1>:f    r10.0<1;1,0>:f                   {@6,$15}
        mul (8|M0)               acc0.0<1>:f   acc3.0<1;1,0>:f   r120.0<1;1,0>:f  {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc2.0<1;1,0>:f   r12.0<1;1,0>:f   {I@2}
(f0.0)  mov (8|M0)               r27.0<1>:f    1.0:f                              
        mul (8|M0)               acc2.0<1>:f   r32.0<1;1,0>:f    acc2.0<1;1,0>:f  {$14.dst}
        mul (8|M0)               r31.0<1>:f    acc1.0<1;1,0>:f   r24.0<1;1,0>:f   {Compacted}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc0.0<1;1,0>:f   r13.0<1;1,0>:f   {I@1}
        add (8|M0)               acc1.0<1>:f   r27.0<1;1,0>:f    0.0:f               {Compacted,F@4}
(f1.1)  mov (8|M0)               r31.0<1>:f    1.0:f                              
        mul (8|M0)               r10.0<1>:f    r10.0<1;1,0>:f    acc0.0<1;1,0>:f  {$15.dst}
        mul (8|M0)               r32.0<1>:f    acc2.0<1;1,0>:f   r28.0<1;1,0>:f   {Compacted}
        add (8|M0)               r7.0<1>:f     acc1.0<1;1,0>:f   r31.0<1;1,0>:f   {Compacted,F@3}
(f1.0)  mov (8|M0)               r32.0<1>:f    1.0:f                              
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted,A@2}
        mul (8|M0)               r10.0<1>:f    r10.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc2.0<1>:f   r7.0<1;1,0>:f     r32.0<1;1,0>:f   {Compacted,F@2}
(W)     mach (1|M0)              r4.0<1>:d     r2.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted}
(f0.1)  mov (8|M0)               r10.0<1>:f    1.0:f                              
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     r86.5<0;1,0>:d   {Compacted,I@2}
        add (8|M0)               r10.0<1>:f    acc2.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted,F@1}
(W)     shl (1|M0)               r9.0<1>:d     r5.0<0;1,0>:d     2:w               {Compacted,I@1}
        mul (8|M0)               r10.0<1>:f    r10.0<1;1,0>:f    0.25:f               {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r9      r10:1   a0.0        0x2200B704           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
L13904:
        join (8|M0)                          L13920                                
L13920:
(W)     mov (8|M0)               r127.0<1>:f   r83.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L13944:
(W)     mov (16|M0)              null<1>:ud    0xCB9D9FC:ud                             
(W)     mov (16|M0)              null<1>:ud    0x4F97DCDB:ud                             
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
